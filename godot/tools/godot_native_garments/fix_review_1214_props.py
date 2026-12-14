"""The owner's outfit review of 2026-12-14, held props (Godot Character Lab):
- `relic_ornate_assault_rifle` (Qiblai Legate): "gun upside down". The Meshy import (import_arms.py, single_glbs) left it
  rolled 180 degrees about its barrel and pitched 23.7 degrees muzzle-up: the magazine, the foregrip and the pistol grip
  pointed at the sky and the stock hung under the wrist. Rolled and levelled here, its pistol grip moved to the grip origin,
  scaled 0.85 (1.00 m long to 0.85 m, about 0.36 m from the sights to the magazine's foot).
- `relic_futuristic_carbine` (Relic-Lancer): "gun is absurdly large". 0.92 m by 0.50 m, and its origin was at the magazine
  well, 15 cm ahead of the pistol grip, so the hand closed on the magazine. Its pistol grip moved to the origin, scaled 0.72
  (0.66 m by 0.36 m).
`support` (where the left hand goes on a two-handed hold) and `stock` (the segment kept clear of the upper arms) are set
for each from its new geometry, in godot/data/characters/props.json and core/charactermodels/data/props.json.

The trigger grip frame (references/arms-props-and-godot-native.md): barrel +Z, sights +Y, the hand's grip at the origin.

    python godot/tools/godot_native_garments/fix_review_1214_props.py [--check]

Idempotent: a fixed GLB carries asset.extras.krator_fix "review-1214" and is skipped. Pieces are git-ignored and shared
between checkouts by hard links, so each GLB is written to a temp file and os.replace'd over its name: the other links
keep their old bytes. Run it once in each checkout that serves the Lab (after a merge of this branch).
The steampunk pistol (Crimson Technomancer, "held upside down") is not here: its native builder already draws it upright
(iron_republic_props_native.py, rep_steampunk_pistol); the GLB on disk was the old Meshy import, drawn grip up and scope
down. rebuild_pistol() runs that builder into a temp folder and installs the pistol alone (the other 33 props untouched),
in godot/ only: the HTML labs are retired (owner, 2026-12-14).
"""
from __future__ import annotations

import json
import math
import os
import pathlib
import struct
import sys

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[3]
PROPS_DIRS = [ROOT / 'godot' / 'data' / 'characters' / 'pieces' / 'props', ROOT / 'core' / 'charactermodels' / 'pieces' / 'props']
PROPS_JSON = [ROOT / 'godot' / 'data' / 'characters' / 'props.json', ROOT / 'core' / 'charactermodels' / 'data' / 'props.json']
MARK = 'review-1214'


def _rx(deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]], float)


ROLL_Z = np.diag([-1.0, -1.0, 1.0])
# each fix: x' = s * (R @ x + t). R rotates, t moves the pistol grip's top to the origin, s scales about it.
FIXES = {
    'relic_ornate_assault_rifle': {
        'R': _rx(-23.72) @ ROLL_Z, 't': np.array([0.0, 0.03, -0.065]), 's': 0.85,
        'support': [0.0, -0.035, 0.31, 0.0, -0.035, 0.35],
        'stock': [0.0, 0.04, -0.06, 0.0, 0.04, -0.29, 0.024, 0.012, 0.042],
    },
    'relic_futuristic_carbine': {
        'R': np.eye(3), 't': np.array([0.0, 0.03, 0.155]), 's': 0.72,
        'support': [0.0, 0.0, 0.22, 0.0, 0.0, 0.33],
        'stock': [0.0, 0.03, -0.03, 0.0, 0.03, -0.09, 0.02, 0.01, 0.03],
    },
}


def _read(path):
    raw = path.read_bytes()
    magic, _ver, _tot = struct.unpack('<III', raw[:12])
    assert magic == 0x46546C67, path
    jl, jt = struct.unpack('<II', raw[12:20])
    j = json.loads(raw[20:20 + jl].decode('utf-8'))
    bo = 20 + jl
    bl, _bt = struct.unpack('<II', raw[bo:bo + 8])
    return j, bytearray(raw[bo + 8:bo + 8 + bl])


def _write(path, j, b):
    js = json.dumps(j, separators=(',', ':')).encode()
    js += b' ' * ((-len(js)) % 4)
    b = bytes(b) + b'\0' * ((-len(b)) % 4)
    tmp = path.with_name(path.name + '.~fix')
    with open(tmp, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(b)))
        f.write(struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(b), 0x004E4942) + b)
    os.replace(tmp, path)          # a new file under the name: a hard link elsewhere keeps the old bytes


def _acc_view(j, b, ai):
    acc = j['accessors'][ai]
    assert acc['componentType'] == 5126 and acc['type'] in ('VEC3', 'VEC4'), acc
    bv = j['bufferViews'][acc['bufferView']]
    w = 3 if acc['type'] == 'VEC3' else 4
    stride = bv.get('byteStride', 4 * w)
    off = bv.get('byteOffset', 0) + acc.get('byteOffset', 0)
    return acc, off, stride, w


def _map(j, b, ai, fn):
    acc, off, stride, w = _acc_view(j, b, ai)
    n = acc['count']
    arr = np.ndarray((n, w), np.float32, buffer=b, offset=off, strides=(stride, 4)).astype(float)
    out = fn(arr)
    view = np.ndarray((n, w), np.float32, buffer=b, offset=off, strides=(stride, 4))
    view[:] = out.astype(np.float32)
    return out


def fix_glb(path, fx, check=False):
    j, b = _read(path)
    if j.get('asset', {}).get('extras', {}).get('krator_fix') == MARK:
        return 'already'
    if check:
        return 'stale'
    assert all(not any(k in n for k in ('matrix', 'rotation', 'scale', 'translation')) for n in j['nodes']), path
    R, t, s = fx['R'], fx['t'], fx['s']
    seen = set()
    for m in j['meshes']:
        for p in m['primitives']:
            A = p['attributes']
            if A['POSITION'] not in seen:
                seen.add(A['POSITION'])
                P = _map(j, b, A['POSITION'], lambda a: s * (a @ R.T + t))
                acc = j['accessors'][A['POSITION']]
                acc['min'] = [round(float(v), 6) for v in P.min(0)]
                acc['max'] = [round(float(v), 6) for v in P.max(0)]
            if 'NORMAL' in A and A['NORMAL'] not in seen:
                seen.add(A['NORMAL'])
                _map(j, b, A['NORMAL'], lambda a: a @ R.T)
            if 'TANGENT' in A and A['TANGENT'] not in seen:
                seen.add(A['TANGENT'])
                _map(j, b, A['TANGENT'], lambda a: np.concatenate([a[:, :3] @ R.T, a[:, 3:]], 1))
    j.setdefault('asset', {}).setdefault('extras', {})['krator_fix'] = MARK
    _write(path, j, b)
    return 'fixed'


def fix_props_json(path, check=False):
    if not path.exists():
        return 'absent'
    txt = path.read_text(encoding='utf-8')
    d = json.loads(txt)
    lst = d['props'] if isinstance(d, dict) else d
    changed = False
    for p in lst:
        fx = FIXES.get(p.get('id'))
        if fx is None:
            continue
        for k in ('support', 'stock'):
            if p.get(k) != fx[k]:
                p[k] = fx[k]
                changed = True
    if not changed:
        return 'current'
    if check:
        return 'stale'
    # the file's own layout (make_props.py writes indent 2, UTF-8, a closing newline): only the changed fields move
    path.write_text(json.dumps(d, indent=2, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')
    return 'fixed'


NATIVE_PISTOL = 'Krator Iron Republic 1K Prop Compiler v2'


def rebuild_pistol(check=False):
    dst = PROPS_DIRS[0] / 'rep_steampunk_pistol.glb'
    if dst.exists() and _read(dst)[0].get('asset', {}).get('generator') == NATIVE_PISTOL:
        return 'already'
    if check:
        return 'stale'
    import shutil
    import tempfile
    sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
    import iron_republic_props_native as irp
    with tempfile.TemporaryDirectory() as td:
        irp.OUT_PROPS_DIR = pathlib.Path(td)
        irp.build_all_34_props()
        tmp = dst.with_name(dst.name + '.~fix')
        shutil.copy2(pathlib.Path(td) / 'rep_steampunk_pistol.glb', tmp)
        os.replace(tmp, dst)
    return 'fixed'


def main(argv):
    check = '--check' in argv
    bad = 0
    r = rebuild_pistol(check)
    print('%-28s %s' % ('rep_steampunk_pistol', r))
    bad += r == 'stale'
    for pid, fx in FIXES.items():
        for d in PROPS_DIRS:
            g = d / (pid + '.glb')
            if g.exists():
                r = fix_glb(g, fx, check)
                print('%-28s %-60s %s' % (pid, str(g.relative_to(ROOT)), r))
                bad += r == 'stale'
    for pj in PROPS_JSON:
        r = fix_props_json(pj, check)
        print('%-28s %s' % (str(pj.relative_to(ROOT)), r))
        bad += r == 'stale'
    return 1 if (check and bad) else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
