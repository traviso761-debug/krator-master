#!/usr/bin/env python3
"""python3 tools/add_expressions.py <male|female|giant> <dir of expressions.npz> [--pieces <dir> ...]

Adds the expression sliders that tools/bake_expressions.py baked (in Blender; giant takes the man's export, since
mpfb_giant shares mpfb_male's 1x base mesh and scales 2x at the figure root) to a body's kit, without a whole build:
- data/mpfb_<body>/kit.json and its Godot copy (godot/data/characters/mpfb_<body>/kit.json): each expression a target
  ('expr:<id>:positive', after the targets there are, or in its own place again on a rerun) and a slider in the group
  'Expression' (the page's editor shows it; neither runtime draws it for a stranger, so no crowd changes);
- the pieces (core/charactermodels/pieces/mpfb_<body> and godot/data/characters/pieces/mpfb_<body> by default):
  base.morph.bin and base.gshapes.bin take the skin's and the eyes', brows' and lashes' deltas as baked; every beard and
  moustache in the kit takes its deltas from the skin under it (each beard vertex moves as its four nearest skin
  vertices, by inverse squared distance: MPFB's refit fits a beard to the skin the same way, and most library beards
  are not installed in the Blender this runs on). Each file is rewritten whole (a new file, so a hard link to
  another checkout's pieces is left as it was); the targets it had keep their bytes.
Mods and non-human heads (their deltas are the base's: make_mpfb.py NpzAlias) take their own jaw / blink targets.
"""
import json
import os
import re
import struct
import sys

import numpy as np
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(HERE, 'tools'))
import glbio  # noqa: E402

REPO = os.path.dirname(os.path.dirname(HERE))
UNIT = 1e-4
LABELS = {'grin': 'Grin', 'talk_open': 'Mouth open', 'talk_round': 'Lips rounded', 'talk_wide': 'Lips wide',
          'talk_press': 'Lips pressed', 'talk_dent': 'Lip bite (f/v)', 'blink': 'Eyes closed', 'brow_up': 'Brows raised'}


def write_new(path, data):
    tmp = path + '.tmp'
    with open(tmp, 'wb') as f:
        f.write(data)
    if os.path.exists(path):
        os.remove(path)
    os.replace(tmp, path)


def kit_add(path, names):
    """the targets and sliders into one kit.json; returns {expression id: target index}"""
    kit = json.load(open(path, encoding='utf-8'))
    M = kit['morph']
    idx = {}
    for t in names:
        if t in M['targets']:
            i = M['targets'].index(t)
        else:
            M['targets'].append(t)
            i = len(M['targets']) - 1
        eid = t.split(':')[1]
        idx[eid] = i
        s = next((x for x in M['morphs'] if x['id'] == eid), None)
        if s is None:
            s = {'id': eid}
            M['morphs'].append(s)
        s.update({'label': LABELS.get(eid, eid.capitalize()), 'group': 'Expression', 'plus': i})
    write_kit_like(path, kit)
    return idx, kit


def write_kit_like(path, kit):
    """kit written over path"""
    # written as make_mpfb.write_kit does (one indent, LF), but every line that did not change kept as it was: the
    # file mixes escaped and raw non-ASCII names (its writers differ), and a whole rewrite would touch them all
    old = open(path, encoding='utf-8').read().split('\n')
    new = json.dumps(kit, indent=1, ensure_ascii=False).split('\n')
    unesc = lambda ln: re.sub(r'\\u([0-9a-fA-F]{4})', lambda m: chr(int(m.group(1), 16)), ln)
    ok, nk = [unesc(x) for x in old], [unesc(x) for x in new]
    out, i, j = [], 0, 0
    while j < len(new):
        if i < len(old) and ok[i] == nk[j]:
            out.append(old[i])
            i, j = i + 1, j + 1
            continue
        ins = next((k for k in range(1, 64) if j + k < len(nk) and i < len(ok) and ok[i] == nk[j + k]), None)
        dele = next((k for k in range(1, 64) if i + k < len(ok) and ok[i + k] == nk[j]), None)
        if ins is not None and (dele is None or ins <= dele):
            out += new[j:j + ins]
            j += ins
        elif dele is not None:
            i += dele
        else:
            out.append(new[j])
            i, j = i + 1, j + 1
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out) + ('\n' if old[-1] == '' and out[-1] != '' else ''))


def block(t, d, used):
    """one KMR1 target block (make_mpfb.pack_morphs) or None when nothing moves"""
    moved = np.abs(d).max(1) > 2e-4
    if not moved.any():
        return None
    q = lambda x: np.clip(np.rint(x / UNIT), -32767, 32767).astype(np.int16).tobytes()
    if moved.mean() > 0.6:
        return struct.pack('<HI', t, 0x80000000) + q(d)
    return struct.pack('<HI', t, int(moved.sum())) + used[moved].astype(np.uint32).tobytes() + q(d[moved])


def kmr_add(buf, deltas_for, tidx):
    """a KMR1 file with target tidx's blocks added (or replaced): deltas_for(material names) -> (deltas by Blender
    index, n x 3) or None; the other blocks are copied byte for byte"""
    assert buf[:4] == b'KMR1'
    o = 4
    n = struct.unpack_from('<H', buf, o)[0]; o += 2
    out = [b'KMR1', struct.pack('<H', n)]
    for _ in range(n):
        st = o
        nl = struct.unpack_from('<H', buf, o)[0]; o += 2
        mats = buf[o:o + nl].decode().split('\n'); o += nl
        nu = struct.unpack_from('<I', buf, o)[0]; o += 4
        used = np.frombuffer(buf, np.uint32, nu, o).astype(int); o += 4 * nu
        head = buf[st:o]
        nt = struct.unpack_from('<H', buf, o)[0]; o += 2
        blocks = []
        for _ in range(nt):
            b0 = o
            t, c = struct.unpack_from('<HI', buf, o); o += 6
            cnt = nu if c & 0x80000000 else c
            if not c & 0x80000000:
                o += 4 * cnt
            o += 6 * cnt
            if t != tidx:
                blocks.append(buf[b0:o])
        D = deltas_for(mats)
        if D is not None:
            nb = block(tidx, D[used], used)
            if nb is not None:
                blocks.append(nb)
        out.append(head + struct.pack('<H', len(blocks)) + b''.join(blocks))
    return b''.join(out)


def vnormals(P, T, vid):
    f = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    n = np.zeros((vid.max() + 1, 3))
    for k in range(3):
        for a in range(3):
            n[:, a] += np.bincount(vid[T[:, k]], f[:, a], minlength=len(n))
    n = n[vid]
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def gsh_add(buf, glb, deltas_for, tidx):
    """a GSH1 file (make_mpfb.godot_shapes) with target tidx's shape added to each mesh it moves, per surface as the
    file has them (the skin's regions by their own kept vertices): positions base + delta, normals the base's turned
    as the target turns the faces"""
    assert buf[:4] == b'GSH1'
    jl = struct.unpack_from('<I', buf, 4)[0]
    js = json.loads(buf[8:8 + jl].decode())
    blob = bytearray(buf[8 + jl:])
    j, b = glbio.read_glb(open(glb, 'rb').read())

    def put(arr, dt):
        while len(blob) % 4:
            blob.append(0)
        a = np.ascontiguousarray(arr, dt)
        off = len(blob)
        blob.extend(a.tobytes())
        return off
    for nd in j['nodes']:
        if 'mesh' not in nd:
            continue
        prims = []
        for p in j['meshes'][nd['mesh']]['primitives']:
            if 'material' not in p or '_VIDX' not in p['attributes']:
                continue
            prims.append((j['materials'][p['material']]['name'],
                          glbio.accessor(j, b, p['attributes']['POSITION']).astype(np.float32),
                          np.rint(glbio.accessor(j, b, p['attributes']['_VIDX']).reshape(-1)).astype(int),
                          glbio.accessor(j, b, p['indices']).reshape(-1, 3).astype(int),
                          glbio.accessor(j, b, p['attributes']['NORMAL']).astype(float)))
        if not prims:
            continue
        mesh = js['meshes'].get(prims[0][0])
        D = deltas_for([m for m, *_ in prims])
        if mesh is None or D is None:
            continue
        if not any(np.abs(D[vid]).max() > 2e-4 for _, _, vid, _, _ in prims):
            continue
        if tidx in mesh['shapes']:
            k_at = mesh['shapes'].index(tidx)
        else:
            mesh['shapes'].append(tidx)
            k_at = None
        for mat, P, vid, T, NG in prims:
            N0 = vnormals(P.astype(float), T, vid)
            sgn = np.where((N0 * NG).sum(1, keepdims=True) < 0, -1.0, 1.0)
            n = NG + sgn * (vnormals(P + D[vid], T, vid) - N0)
            NT = n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
            for sf in mesh['surfaces']:
                if sf['material'] != mat:
                    continue
                if 'keep' in sf:
                    sel = np.frombuffer(bytes(blob[sf['keep']:sf['keep'] + 4 * sf['n']]), np.uint32).astype(int)
                else:
                    sel = np.arange(len(P))
                assert len(sel) == sf['n'], (glb, mat)
                po, no = put(P[sel] + D[vid[sel]], np.float32), put(NT[sel], np.float32)
                if k_at is None:
                    sf['pos'].append(po)
                    sf['nrm'].append(no)
                else:
                    sf['pos'][k_at], sf['nrm'][k_at] = po, no
            # the skin (the surface split into regions) carries the ground: its 64 lowest vertices, as godot_shapes
            if 'ground' in js and any(sf['material'] == mat and sf.get('region') is not None for sf in mesh['surfaces']):
                low = np.argsort(P[:, 1])[:64]
                js['ground']['dy'][str(tidx)] = [round(float(x), 6) for x in D[vid[low], 1]]
    out = json.dumps(js, separators=(',', ':')).encode()
    out += b' ' * ((-len(out)) % 4)
    return b'GSH1' + struct.pack('<I', len(out)) + out + bytes(blob)


def glb_rest(glb):
    """per Blender index, the rest position (glTF space) of a GLB's meshes, and its material names"""
    j, b = glbio.read_glb(open(glb, 'rb').read())
    res = []
    for nd in j['nodes']:
        if 'mesh' not in nd:
            continue
        P, V, mats = [], [], []
        for p in j['meshes'][nd['mesh']]['primitives']:
            if '_VIDX' not in p['attributes']:
                continue
            mats.append(j['materials'][p['material']]['name'])
            P.append(glbio.accessor(j, b, p['attributes']['POSITION']).astype(float))
            V.append(np.rint(glbio.accessor(j, b, p['attributes']['_VIDX']).reshape(-1)).astype(int))
        if P:
            P, V = np.concatenate(P), np.concatenate(V)
            R = np.zeros((V.max() + 1, 3))
            R[V] = P
            res.append((nd.get('name', ''), mats, R, np.unique(V)))
    return res


def main():
    body, src = sys.argv[1], sys.argv[2]
    name = 'mpfb_' + body
    piece_dirs = [os.path.join(HERE, 'pieces', name), os.path.join(REPO, 'godot', 'data', 'characters', 'pieces', name)]
    if '--pieces' in sys.argv:
        piece_dirs = sys.argv[sys.argv.index('--pieces') + 1:]
    npz = np.load(os.path.join(src, 'expressions.npz'))
    meta = json.load(open(os.path.join(src, 'expressions.json'), encoding='utf-8'))
    names = [str(t) for t in npz['targets']]
    assert float(np.abs(npz['d_joints']).max()) < 1e-4, 'an expression moved a joint: kit morph_joints wants it'
    idx = None
    for kp in (os.path.join(HERE, 'data', name, 'kit.json'), os.path.join(REPO, 'godot', 'data', 'characters', name, 'kit.json')):
        if os.path.exists(kp):
            i2, kit = kit_add(kp, names)
            assert idx is None or idx == i2, 'the two kit.json copies disagree on target order'
            idx = i2
    always = meta['always']
    beards = [e['id'] for e in kit['items'] if e.get('slot') == 'beard']
    for pd in piece_dirs:
        if not os.path.isdir(pd):
            print('no pieces at', pd)
            continue
        base_glb = os.path.join(pd, 'base.glb')
        rest = glb_rest(base_glb)
        skin = next(r for r in rest if r[0] == 'Human')
        key_of = {}
        for nm, mats, R, used in rest:
            k = 'base' if nm == 'Human' else '_always%d' % always.index(nm) if nm in always else None
            if k is not None:
                key_of[tuple(mats)] = k
        skin_R, skin_used = skin[2], skin[3]
        tree = cKDTree(skin_R[skin_used])
        for t in names:
            eid = t.split(':')[1]
            ti = idx[eid]
            k_of = lambda mats: key_of.get(tuple(mats)) or next((v for kk, v in key_of.items() if kk[:len(mats)] == tuple(mats) or tuple(mats)[:len(kk)] == kk), None)

            def base_d(mats, eid=eid, ti=ti):
                k = k_of(mats)
                if k is None or 'd_' + k not in npz.files:
                    return None
                return npz['d_' + k][names.index('expr:%s:positive' % eid)].astype(float)
            for f in ('base.morph.bin',):
                p = os.path.join(pd, f)
                write_new(p, kmr_add(open(p, 'rb').read(), base_d, ti))
            p = os.path.join(pd, 'base.gshapes.bin')
            if os.path.exists(p):
                write_new(p, gsh_add(open(p, 'rb').read(), base_glb, base_d, ti))
            Db = npz['d_base'][names.index(t)].astype(float)
            nb = 0
            for bid in beards:
                g = os.path.join(pd, bid + '.glb')
                if not os.path.exists(g):
                    continue
                cache = {}

                def beard_d(mats, g=g, cache=cache):
                    if 'D' not in cache:
                        R_all = np.zeros((0, 3))
                        D = None
                        for nm, ms, R, used in glb_rest(g):
                            dd, ii = tree.query(R[used], k=4)
                            w = 1.0 / np.maximum(dd, 1e-4) ** 2
                            w /= w.sum(1, keepdims=True)
                            mv = (Db[skin_used[ii]] * w[..., None]).sum(1)
                            if D is None or len(D) < len(R):
                                D2 = np.zeros((len(R), 3))
                                if D is not None:
                                    D2[:len(D)] = D
                                D = D2
                            D[used] = mv
                        cache['D'] = D
                    return cache['D']
                mp = os.path.join(pd, bid + '.morph.bin')
                if os.path.exists(mp):
                    write_new(mp, kmr_add(open(mp, 'rb').read(), beard_d, ti))
                gp = os.path.join(pd, bid + '.gshapes.bin')
                if os.path.exists(gp):
                    write_new(gp, gsh_add(open(gp, 'rb').read(), g, beard_d, ti))
                nb += 1
            print(name, pd, t, '-> target', ti, '; the base and', nb, 'beards')


if __name__ == '__main__':
    main()
