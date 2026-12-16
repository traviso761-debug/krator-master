#!/usr/bin/env python3
"""tools/check_coplanar.py: coplanar overlaps across a kit piece's parts and against its ground (ASSET-PACK-QUALITY-PLAN.md,
idea 4), ratcheted.

  python tools/check_coplanar.py [kit ...] [--root=<checkout>] [--sidecar]
  python tools/check_coplanar.py --list | --write-baseline

A piece is the node `<key>__v0` of `godot/data/kits/<kit>.glb` (variant 0 stands for the piece, as in check_pivots). Its
triangles are read from the file into the piece's own frame. Two faults, each a key:

  parts    two triangles of different materials facing the same way (normals within
           2.6 degrees), in one plane (within 2 mm) and overlapping. The count is the overlapping area in dm2.
  ground   an upward face (normal within 2.6 degrees of +y) lying within 1.2 cm of y = 0, where the town's ground is
           drawn under the piece. The count is its area in dm2. The seating rule (core/engine, core/modhouse): a piece's
           floor stands 1.2 cm or more above its ground, or goes into it; a wall goes 1.2 cm into its floor, it does not
           rest on it.

Faces of one material are one part, wherever they are drawn: one material over itself draws alike and cannot flicker
(kit_pack.py drops a part's own coplanar duplicates, _dedupePartCoplanar).
Overlaps under 1 dm2 are not counted. `--sidecar` writes each piece's result into its `<kit>.glb.json` prototype as
`export.coplanar` (`kit_pack.py --export-glb` passes it): {"parts": m2, "ground": m2, "pairs": [[material, material, m2]]}.
The baseline is tools/check_coplanar_baseline.json.
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'pack'))
import glb  # noqa: E402
import ratchet  # noqa: E402
from check_pivots import PIECE  # noqa: E402

NAME = 'check_coplanar'
KITS_DIR = os.path.join(ROOT, 'godot', 'data', 'kits')
PLANE_TOL = 0.002      # m: one plane
NORMAL_BINS = 22.0     # normals binned to 1/22 of a unit (about 2.6 degrees)
NORMAL_DOT = 0.999     # same facing
GROUND_TOL = 0.012     # m: the seating rule
MIN_TRI = 1e-4         # m2: a triangle smaller than 1 cm2 is not read
MIN_AREA = 0.01        # m2: an overlap under 1 dm2 is not counted
MAX_PAIRS = 4_000_000  # bounding-box tests a bucket may make before it is sampled down

DTYPE = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDTH = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def accessor(js, binc, i):
    a = js['accessors'][i]
    if 'bufferView' not in a or 'sparse' in a:
        return None
    dt = np.dtype(DTYPE[a['componentType']]).newbyteorder('<')
    w = WIDTH[a['type']]
    bv = js['bufferViews'][a['bufferView']]
    start = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    stride = bv.get('byteStride') or dt.itemsize * w
    n = a['count']
    if n == 0:
        return np.zeros((0, w), dt)
    if stride == dt.itemsize * w:
        return np.frombuffer(binc, dt, n * w, start).reshape(n, w)
    raw = np.frombuffer(binc, np.uint8, (n - 1) * stride + dt.itemsize * w, start)
    rows = np.lib.stride_tricks.as_strided(raw, (n, dt.itemsize * w), (stride, 1))
    return np.ascontiguousarray(rows).view(dt).reshape(n, w)


def piece_triangles(js, binc, i):
    """(tris (T, 3, 3) in node i's frame, part per triangle (its material: one material is one part, wherever it is drawn),
    material name per part, whether each part blends)."""
    nodes = js['nodes']
    ident = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
    stack = [(i, ident)]
    mats = js.get('materials') or []
    names = [m.get('name', '#%d' % k) for k, m in enumerate(mats)] + ['(none)']
    blend = [m.get('alphaMode') == 'BLEND' for m in mats] + [False]
    # a byte-identical copy of a material (kit_pack.py writes one a piece: the read-back's "written N times identically")
    # draws alike, so it is the same part
    canon, first = [], {}
    for k, m in enumerate(mats):
        canon.append(first.setdefault(json.dumps(m, sort_keys=True), k))
    canon.append(len(mats))
    tris, parts = [], []
    while stack:
        n, m = stack.pop()
        nd = nodes[n]
        if n != i:
            m = glb._mat_mul(m, glb.node_matrix(nd))
        if 'mesh' in nd:
            M = np.array(m, dtype=np.float64).reshape(4, 4)
            for p in js['meshes'][nd['mesh']]['primitives']:
                if p.get('mode', 4) != 4:
                    continue
                pos = accessor(js, binc, p['attributes']['POSITION'])
                if pos is None or not len(pos):
                    continue
                pos = pos.astype(np.float64) @ M[:3, :3].T + M[:3, 3]
                idx = accessor(js, binc, p['indices']).reshape(-1) if 'indices' in p else np.arange(len(pos))
                idx = idx[:len(idx) // 3 * 3].astype(np.int64).reshape(-1, 3)
                if not len(idx):
                    continue
                tris.append(pos[idx])
                mat = p.get('material')
                parts.append(np.full(len(idx), canon[len(mats) if mat is None else mat], np.int32))
        for c in nd.get('children', []):
            stack.append((c, m))
    if not tris:
        return np.zeros((0, 3, 3)), np.zeros(0, np.int32), names, np.zeros(0, bool)
    return np.concatenate(tris), np.concatenate(parts), names, np.array(blend, bool)


def _clip(poly, a, b):
    """The part of convex poly left of the edge a->b (2D)."""
    out = []
    n = len(poly)
    for k in range(n):
        p, q = poly[k], poly[(k + 1) % n]
        sp = (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        sq = (b[0] - a[0]) * (q[1] - a[1]) - (b[1] - a[1]) * (q[0] - a[0])
        if sp >= 0:
            out.append(p)
        if (sp >= 0) != (sq >= 0):
            t = sp / (sp - sq)
            out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
    return out


def _area(poly):
    s = 0.0
    for k in range(len(poly)):
        p, q = poly[k], poly[(k + 1) % len(poly)]
        s += p[0] * q[1] - q[0] * p[1]
    return s * 0.5


def tri_overlap(t1, t2):
    """Overlapping area of two 2D triangles."""
    a = [tuple(p) for p in t1]
    if _area(a) < 0:
        a.reverse()
    b = [tuple(p) for p in t2]
    if _area(b) < 0:
        b.reverse()
    poly = a
    for k in range(3):
        poly = _clip(poly, b[k], b[(k + 1) % 3])
        if len(poly) < 3:
            return 0.0
    return abs(_area(poly))


def audit(tris, parts, blend=None):
    """({(part, part): m2} of coplanar overlaps between parts, m2 of up faces on the ground). Two parts that both blend
    write no depth, so they cannot fight: their pairs are skipped (Dalab's day and night panes of the God's light)."""
    if not len(tris):
        return {}, 0.0
    e1 = tris[:, 1] - tris[:, 0]
    e2 = tris[:, 2] - tris[:, 0]
    cr = np.cross(e1, e2)
    ln = np.linalg.norm(cr, axis=1)
    keep = ln * 0.5 > MIN_TRI
    tris, parts, cr, ln = tris[keep], parts[keep], cr[keep], ln[keep]
    nrm = cr / ln[:, None]
    area = ln * 0.5
    d = np.einsum('ij,ij->i', nrm, tris[:, 0])

    up = (nrm[:, 1] > NORMAL_DOT) & (np.abs(tris[:, :, 1]).max(axis=1) < GROUND_TOL)
    ground = float(area[up].sum())

    nq = np.round(nrm * NORMAL_BINS).astype(np.int64)
    db = np.floor(d / PLANE_TOL).astype(np.int64)
    key = np.stack([nq[:, 0], nq[:, 1], nq[:, 2], db], axis=1)
    uniq, inv, counts = np.unique(key, axis=0, return_inverse=True, return_counts=True)
    inv = inv.reshape(-1)
    order = np.argsort(inv, kind='stable')
    starts = np.concatenate([[0], np.cumsum(counts)])
    lookup = {tuple(u): g for g, u in enumerate(uniq.tolist())}
    pairs = {}
    for g, u in enumerate(uniq.tolist()):
        mine = order[starts[g]:starts[g + 1]]
        nb = lookup.get((u[0], u[1], u[2], u[3] + 1))
        other = order[starts[nb]:starts[nb + 1]] if nb is not None else mine[:0]
        cand = np.concatenate([mine, other])
        if len(cand) < 2 or len(np.unique(parts[cand])) < 2:
            continue
        n0 = nrm[cand[0]]
        drop = int(np.argmax(np.abs(n0)))
        axes = [k for k in range(3) if k != drop]
        P = tris[cand][:, :, axes]
        lo, hi = P.min(axis=1), P.max(axis=1)
        # every pair inside `mine`, and every pair of mine against the next plane bin
        ii, jj = np.triu_indices(len(cand), 1)
        if nb is not None:
            sel = ii < len(mine)
            ii, jj = ii[sel], jj[sel]
        if len(ii) > MAX_PAIRS:
            pick = np.random.default_rng(0).choice(len(ii), MAX_PAIRS, replace=False)
            ii, jj = ii[pick], jj[pick]
        m = parts[cand][ii] != parts[cand][jj]
        if blend is not None and len(blend):
            m &= ~(blend[parts[cand][ii]] & blend[parts[cand][jj]])
        m &= np.abs(d[cand][ii] - d[cand][jj]) < PLANE_TOL
        m &= np.einsum('ij,ij->i', nrm[cand][ii], nrm[cand][jj]) > NORMAL_DOT
        m &= (lo[ii] < hi[jj] - 1e-4).all(axis=1) & (lo[jj] < hi[ii] - 1e-4).all(axis=1)
        for a, b in zip(ii[m].tolist(), jj[m].tolist()):
            ov = tri_overlap(P[a], P[b])
            if ov > 1e-6:
                pa, pb = int(parts[cand[a]]), int(parts[cand[b]])
                k = (min(pa, pb), max(pa, pb))
                pairs[k] = pairs.get(k, 0.0) + ov
    return pairs, ground


def piece_result(js, binc, i):
    tris, parts, names, blend = piece_triangles(js, binc, i)
    pairs, ground = audit(tris, parts, blend)
    total = sum(pairs.values())
    top = sorted(pairs.items(), key=lambda kv: -kv[1])[:5]
    return {'parts': round(total, 4), 'ground': round(ground, 4),
            'pairs': [[names[a], names[b], round(v, 4)] for (a, b), v in top]}


def kit_results(path):
    """{key: result} for variant 0 of each piece."""
    data = glb.view(path)
    js, binc = _split(data)
    out = {}
    for i, nd in enumerate(js.get('nodes', [])):
        mm = PIECE.match(nd.get('name', ''))
        if mm and mm.group(2) == '0' and mm.group(1) not in out:
            out[mm.group(1)] = (nd['name'], piece_result(js, binc, i))
    return out


def _split(data):
    import struct
    off, js, binc = 12, None, memoryview(b'')
    length = struct.unpack_from('<I', data, 8)[0]
    while off + 8 <= length:
        clen, ctype = struct.unpack_from('<II', data, off)
        off += 8
        if ctype == glb.JSON_CHUNK:
            js = json.loads(bytes(data[off:off + clen]).decode('utf-8'))
        elif ctype == glb.BIN_CHUNK:
            binc = data[off:off + clen]
        off += clen
    return js, binc


def to_dm2(m2):
    return int(math.ceil(m2 * 100 - 1e-9))


def kit_findings(kid, path, sidecar=False):
    res = kit_results(path)
    findings, detail = {}, {}
    for key, (node, r) in res.items():
        if r['parts'] >= MIN_AREA:
            k = 'kits/%s/%s: parts' % (kid, key)
            findings[k] = to_dm2(r['parts'])
            detail[k] = ['%s against %s: %.2f m2' % (a, b, v) for a, b, v in r['pairs']]
        if r['ground'] >= MIN_AREA:
            k = 'kits/%s/%s: ground' % (kid, key)
            findings[k] = to_dm2(r['ground'])
            detail[k] = ['%.2f m2 of upward faces within 1.2 cm of y = 0' % r['ground']]
    if sidecar and os.path.isfile(path + '.json'):
        with open(path + '.json', encoding='utf-8') as fh:
            meta = json.load(fh)
        by_node = {n: r for n, r in res.values()}
        for p in (meta.get('prototypes') or {}).values():
            if p.get('node') in by_node:
                p.setdefault('export', {})['coplanar'] = by_node[p['node']]
        with open(path + '.json', 'w', encoding='utf-8', newline='\n') as fh:
            json.dump(meta, fh, separators=(',', ':'), ensure_ascii=False, allow_nan=False)
    return findings, detail


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    roots = [a[7:] for a in argv if a.startswith('--root=')]
    root = roots[-1] if roots else ROOT
    kdir = os.path.join(root, 'godot', 'data', 'kits')
    sidecar = '--sidecar' in argv
    flags = [a for a in argv if a in ('--list', '--write-baseline')]
    kits = [a for a in argv if not a.startswith('--')]
    if not kits:
        kits = sorted(f[:-4] for f in os.listdir(kdir) if f.endswith('.glb')) if os.path.isdir(kdir) else []
    findings, detail, done = {}, {}, []
    for kid in kits:
        p = os.path.join(kdir, kid + '.glb')
        if not os.path.isfile(p) or os.path.getsize(p) < 400:
            continue
        try:
            f, d = kit_findings(kid, p, sidecar)
        except MemoryError:   # not checked, never a finding: its baseline keys are kept
            print('check_coplanar: %s not checked, out of memory' % kid)
            continue
        findings.update(f)
        detail.update(d)
        done.append(kid)
    pres = set('kits/%s/' % k for k in done)
    print('check_coplanar: %d kits read' % len(done))
    return ratchet.main(NAME, findings, flags, detail, what='dm2', scope=lambda k: k[:k.find('/', 5) + 1] in pres)


if __name__ == '__main__':
    sys.exit(main())
