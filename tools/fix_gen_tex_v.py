#!/usr/bin/env python3
"""Turn the drawn pictures of already exported vehicle and catalogue packs the right way up.

    python tools/fix_gen_tex_v.py --check [GLB ...]    # exit 1 if a pack still holds upside-down pictures
    python tools/fix_gen_tex_v.py [GLB ...]            # turn them over in place (default: every pack in godot/data/vehicles and the towns' props folders)

Until 2026-12-22 tools/vehicles_pack.py copied three.js texture coordinates onto pictures it saved as PNG (`gen_tex/`), so
every sign, banner, tapestry and sail stood on its head (docs/PROP-AUDIT-2026-12-22.md, fix 1). The exporter now does this itself.
Only the V of parts whose material names a `genTex` is changed: v = 1 - v. The material is marked `genTexV: "down"`, so a second
run does nothing. A pack is written to a temporary file and put in place whole (packs can be hard links other checkouts share).
"""
import glob
import json
import os
import struct
import sys

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(path):
    raw = open(path, 'rb').read()
    if raw[:4] != b'glTF':
        return None, None      # an LFS pointer
    n = struct.unpack_from('<I', raw, 12)[0]
    return json.loads(raw[20:20 + n]), bytearray(raw[20 + n:])


def turn(doc, rest):
    """Turns the unmarked pictures over; returns how many parts. rest is the binary chunk with its 8-byte header."""
    todo = {i for i, m in enumerate(doc.get('materials', [])) if (m.get('extras') or {}).get('genTex') and m['extras'].get('genTexV') != 'down'}
    if not todo:
        return 0
    mine, others = {}, set()
    for me in doc['meshes']:
        for pr in me['primitives']:
            uv = pr['attributes'].get('TEXCOORD_0')
            if uv is None:
                continue
            if pr.get('material') in todo:
                mine[uv] = mine.get(uv, 0) + 1
            else:
                others.add(uv)
    if others & set(mine):
        raise SystemExit('texture coordinates shared with a part that wears no picture: export again instead')
    for uv in mine:
        a = doc['accessors'][uv]
        bv = doc['bufferViews'][a['bufferView']]
        if a['componentType'] != 5126 or a['type'] != 'VEC2' or bv.get('byteStride', 8) != 8:
            raise SystemExit('accessor %d is not packed float pairs' % uv)
        at = 8 + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        v = np.frombuffer(rest, '<f4', a['count'] * 2, at).reshape(-1, 2)
        v[:, 1] = 1.0 - v[:, 1]
        if 'min' in a:
            a['min'] = [float(x) for x in v.min(0)]
            a['max'] = [float(x) for x in v.max(0)]
    for i in todo:
        ex = doc['materials'][i]['extras']
        if ex.get('uvOffset'):
            ex['uvOffset'] = [ex['uvOffset'][0], round(1 - (ex.get('uvScale') or [1, 1])[1] - ex['uvOffset'][1], 3)]
        ex['genTexV'] = 'down'
    return sum(mine.values())


def write(path, doc, rest):
    j = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
    j += b' ' * (-len(j) % 4)
    tmp = path + '.tmp'
    with open(tmp, 'wb') as f:
        f.write(struct.pack('<4sIII4s', b'glTF', 2, 20 + len(j) + len(rest), len(j), b'JSON') + j)
        f.write(rest)
    os.replace(tmp, path)


def sidecar_bytes(path, old, new):
    """`bytes` in <collection>.glb.json is the size of the pack, or of all its shards."""
    base = path[:-4]
    p = base + '.glb.json'
    if not os.path.exists(p):
        head, _, tail = base.rpartition('-')
        p = head + '.glb.json'
        if not tail.isdigit() or not os.path.exists(p):
            return
    for q in (p, os.path.join(os.path.dirname(path), 'vehicles-manifest.json')):
        if not os.path.exists(q):
            continue
        s = open(q, encoding='utf-8', newline='').read()
        d = json.loads(s)
        rec = d['collections'].get(os.path.basename(p)[:-9]) if 'collections' in d else d
        n = rec.get('bytes') if rec else None
        if n and s.count('"bytes": %d' % n) == 1:
            open(q, 'w', encoding='utf-8', newline='').write(s.replace('"bytes": %d' % n, '"bytes": %d' % (n + new - old)))


def main():
    args = sys.argv[1:]
    check = '--check' in args
    paths = [a for a in args if a != '--check'] or sorted(set(
        glob.glob(os.path.join(ROOT, 'godot', 'data', 'vehicles', '*.glb')) +
        glob.glob(os.path.join(ROOT, 'godot', 'data', '**', 'props', '*.glb'), recursive=True)))
    bad = 0
    for p in paths:
        doc, rest = read(p)
        if doc is None:
            print('%-32s an LFS pointer, skipped' % os.path.basename(p))
            continue
        n = turn(doc, rest)
        bad += n
        if n:
            print('%-32s %d pictures %s' % (os.path.basename(p), n, 'upside down' if check else 'turned over'))
            if not check:
                old = os.path.getsize(p)
                write(p, doc, rest)
                sidecar_bytes(p, old, os.path.getsize(p))
    print('%d parts with a picture %s' % (bad, 'are upside down' if check else 'turned over'))
    return 1 if check and bad else 0


if __name__ == '__main__':
    sys.exit(main())
