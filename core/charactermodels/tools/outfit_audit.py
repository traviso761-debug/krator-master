#!/usr/bin/env python3
"""The outfit geometry audit: every piece a figure wears, read from its GLB in the bind pose (the neutral body, no
morphs), and checked for geometry a shot shows as broken (the hero outfit audit, 2026-12-07):

  detached   an island (triangles joined by shared corners) touching nothing: more than --detach cm from the body
             and from every other island of the set (a buckle in mid air, a strap's lost end); an island wider than
             --panel cm is a panel of its own (a mitt, a veil, a skirt plate) and is left to `floating`
  floating   a whole piece more than --float cm off the skin and every other piece worn with it
  inside     an island of at least --min-tris triangles sunk into the body: most of its vertices more than --inside
             mm under skin that is drawn (skin a worn piece hides, or a head a mod replaces, does not count; a beard
             card's two-triangle root is tucked under the skin on purpose)
  degenerate zero-area triangles (area under --degen mm2, or a corner repeated): they draw nothing, but a tangent
             or normal made from them can speck; a piece of nothing else (a skin mask's carrier quad) is not reported
  empty      a GLB with no mesh in it (a zero-byte file, a pointer left by LFS)

The body is the base GLB's skin (Human.body, lips, ears, nails), less the triangles a worn item's `hide` mask takes,
plus the mods worn (a frog's head stands for the human one). Islands are welded at --weld mm so UV seams do not split
them. A location is the nearest joint of the bind pose (y up, +z the figure's front).

  python3 tools/outfit_audit.py --sets <sets.json> [--out <dir>]          # outfits as Godot resolves them
  python3 tools/outfit_audit.py --all [--body mpfb_male] [--match bwz_]   # each kit piece alone on its body
      [--data godot/data/characters] [--float 3] [--detach 1] [--panel 15] [--inside 5] [--min-tris 8]
      [--degen 0.001] [--weld 0.1]

<sets.json> comes from godot/tests/character/hero_outfit_sets.gd (every hero preset: its body, and the parts the figure
draws, with their hide masks). The report is <out>/outfit-audit.md (a table: set, piece, issue, size, location),
.csv and .json; the exit code is 1 when any set has an issue of a kind given to --fail (default none).
"""
import argparse, base64, csv, json, os, sys
import numpy as np
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glbio

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
BODY_MATS = ('Human.body', 'Human.nipple', 'Human.lips', 'Human.fingernails', 'Human.toenails', 'Human.ears')


def read_mesh(path):
    """every primitive of every mesh, merged: (positions Nx3, triangles Mx3), or None when there is no mesh"""
    data = open(path, 'rb').read() if os.path.exists(path) else b''
    if data[:4] != b'glTF':
        return None
    j, b = glbio.read_glb(data)
    if not j.get('meshes'):
        return None
    P, T, n = [], [], 0
    for m in j['meshes']:
        for p in m['primitives']:
            if p.get('mode', 4) != 4:
                continue
            v = glbio.accessor(j, b, p['attributes']['POSITION']).astype(np.float64)
            t = glbio.accessor(j, b, p['indices']).reshape(-1, 3).astype(np.int64) if 'indices' in p else \
                np.arange(len(v)).reshape(-1, 3)
            P.append(v)
            T.append(t + n)
            n += len(v)
    if not P:
        return None
    return np.concatenate(P), np.concatenate(T)


def read_base(path):
    """the base body by material: {material: (positions, triangles)}, and the joints of its bind pose"""
    j, b = glbio.read_glb(open(path, 'rb').read())
    out = {}
    for m in j['meshes']:
        for p in m['primitives']:
            name = j['materials'][p['material']]['name']
            v = glbio.accessor(j, b, p['attributes']['POSITION']).astype(np.float64)
            t = glbio.accessor(j, b, p['indices']).reshape(-1, 3).astype(np.int64)
            out[name] = (v, t)
    rig = glbio.read_rig(path)
    return out, rig.joints, rig.jpos


def unbits(b64, n):
    raw = np.frombuffer(base64.b64decode(b64), np.uint8)
    bits = np.unpackbits(raw, bitorder='little')
    out = np.zeros(n, bool)
    out[:min(n, len(bits))] = bits[:n].astype(bool)
    return out


def tri_area(P, T):
    return 0.5 * np.linalg.norm(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]), axis=1)


def islands(P, T, weld):
    """an island id per triangle: triangles sharing a corner (corners within `weld` metres are one)"""
    q = np.round(P / weld).astype(np.int64)
    _, vid = np.unique(q, axis=0, return_inverse=True)
    vid = vid.reshape(-1)
    nv = int(vid.max()) + 1 if len(vid) else 0
    tv = vid[T]
    nt = len(T)
    rows = np.repeat(np.arange(nt), 3)
    g = coo_matrix((np.ones(nt * 3), (rows, tv.reshape(-1))), shape=(nt, nv)).tocsr()
    n, lab = connected_components(g @ g.T, directed=False)
    return n, lab


def sample_tris(P, T, step=0.005):
    """points over the triangles no further than about `step` apart (a big flat face is not just its corners), and
    the triangle each came from"""
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    e = np.maximum(np.maximum(np.linalg.norm(b - a, axis=1), np.linalg.norm(c - b, axis=1)), np.linalg.norm(a - c, axis=1))
    k = np.clip(np.ceil(e / step).astype(np.int64), 1, 40)
    pts, src = [], []
    for kk in np.unique(k):
        sel = np.nonzero(k == kk)[0]
        uv = np.array([(i / kk, j / kk) for i in range(kk + 1) for j in range(kk + 1 - i)])
        w = np.stack([1.0 - uv[:, 0] - uv[:, 1], uv[:, 0], uv[:, 1]], 1)
        if kk == 1:
            w = np.vstack([w, [[1 / 3, 1 / 3, 1 / 3]]])
        s = (w[None, :, 0, None] * a[sel, None] + w[None, :, 1, None] * b[sel, None] + w[None, :, 2, None] * c[sel, None])
        pts.append(s.reshape(-1, 3))
        src.append(np.repeat(sel, len(w)))
    return np.concatenate(pts), np.concatenate(src)


class Body:
    """the drawn skin and its normals, sampled densely for nearest-point queries"""

    def __init__(self, parts):
        pts, nrm, vis = [], [], []
        for (P, T, shown) in parts:
            if not len(T):
                continue
            a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
            n = np.cross(b - a, c - a)
            n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
            s, src = sample_tris(P, T)
            pts.append(s)
            nrm.append(n[src])
            vis.append(shown[src])
        self.pts = np.concatenate(pts) if pts else np.zeros((1, 3))
        self.nrm = np.concatenate(nrm) if nrm else np.zeros((1, 3))
        self.vis = np.concatenate(vis) if vis else np.zeros(1, bool)
        self.tree = cKDTree(self.pts)

    def query(self, V):
        d, i = self.tree.query(V)
        signed = np.einsum('ij,ij->i', V - self.pts[i], self.nrm[i])
        return d, signed, self.vis[i]


def where(c, joints, jpos):
    k = int(np.argmin(np.linalg.norm(jpos - c, axis=1)))
    return joints[k]


def audit_set(name, body_id, parts, data, base_cache, opt):
    """parts: [{key, role, slot, hide (b64 or None), hide_parts []}]; returns the rows of issues"""
    if body_id not in base_cache:
        kit = json.load(open(os.path.join(data, body_id, 'kit.json'), encoding='utf-8'))
        base_cache[body_id] = (read_base(os.path.join(data, kit['base_glb'])), int(kit['base_tris']))
    (base, joints, jpos), base_tris = base_cache[body_id]
    rows = []
    hidden = np.zeros(base_tris, bool)
    hide_mats = set()
    for p in parts:
        if p.get('hide'):
            hidden |= unbits(p['hide'], base_tris)
        hide_mats.update(p.get('hide_parts') or [])
    meshes = {}
    for p in parts:
        if p['role'] == 'base':
            continue
        m = read_mesh(os.path.join(data, 'pieces', p['key'] + '.glb'))
        if m is None:
            rows.append(dict(set=name, piece=p['key'], slot=p['slot'], issue='empty', size='', location='',
                             detail='no mesh in the GLB (empty file or LFS pointer)'))
            continue
        meshes[p['key']] = (p, m)
    # the body: the base skin by material, the hidden triangles kept for the inside test but marked not drawn; mods
    body_parts = []
    for mat in BODY_MATS:
        if mat not in base:
            continue
        P, T = base[mat]
        shown = np.ones(len(T), bool)
        if mat == 'Human.body':
            shown = ~hidden[:len(T)]
        if mat in hide_mats:
            shown[:] = False
        body_parts.append((P, T, shown))
    for key, (p, (P, T)) in meshes.items():
        if p['role'] == 'mod':
            body_parts.append((P, T, np.ones(len(T), bool)))
    body = Body(body_parts)
    # every piece's vertices, labelled by (piece, island), for the island-to-island test
    info = {}
    allV, allL = [], []
    lid = 0
    for key, (p, (P, T)) in meshes.items():
        n, lab = islands(P, T, opt.weld / 1000.0)
        vlab = np.full(len(P), -1, np.int64)
        for t in range(3):
            vlab[T[:, t]] = lab
        used = vlab >= 0
        info[key] = (p, P, T, n, lab, vlab, lid)
        s, src = sample_tris(P, T)
        allV.append(s)
        allL.append(lab[src] + lid)
        lid += n
    allV = np.concatenate(allV) if allV else np.zeros((0, 3))
    allL = np.concatenate(allL) if allL else np.zeros(0, np.int64)
    for key, (p, P, T, n, lab, vlab, l0) in info.items():
        is_mod = p['role'] == 'mod'
        # degenerate triangles
        area = tri_area(P, T)
        rep = (T[:, 0] == T[:, 1]) | (T[:, 1] == T[:, 2]) | (T[:, 0] == T[:, 2])
        bad = (area < opt.degen * 1e-6) | rep
        if bad.any() and not bad.all():
            c = P[T[bad]].reshape(-1, 3)
            rows.append(dict(set=name, piece=key, slot=p['slot'], issue='degenerate',
                             size='%d tris (%.2f%%)' % (bad.sum(), 100.0 * bad.mean()),
                             location=where(c.mean(0), joints, jpos),
                             detail='%d repeated corners, %d under %.3g mm2' % (rep.sum(), (bad & ~rep).sum(), opt.degen)))
        if is_mod:
            continue
        used = vlab >= 0
        d, sgn, vis = body.query(P)
        # the whole piece off the skin and off everything else worn (one tree of the other pieces, kept for its islands)
        others = (allL < l0) | (allL >= l0 + n)
        o_tree = cKDTree(allV[others]) if others.any() else None
        own = ~others
        ownV, ownL = allV[own], allL[own] - l0
        gap_other = float(o_tree.query(P[used])[0].min()) if o_tree is not None else np.inf
        gap_body = float(d[used].min())
        if min(gap_body, gap_other) > opt.float / 100.0:
            c = P[used].mean(0)
            rows.append(dict(set=name, piece=key, slot=p['slot'], issue='floating',
                             size='%.1f cm off' % (100 * min(gap_body, gap_other)),
                             location=where(c, joints, jpos),
                             detail='%.1f cm from the skin, %.1f cm from the other pieces' % (100 * gap_body, 100 * gap_other)))
        for k in range(n):
            vk = np.nonzero(vlab == k)[0]
            ntri = int((lab == k).sum())
            V = P[vk]
            lo, hi = V.min(0), V.max(0)
            ext = 100 * (hi - lo)
            size = '%d tris, %.1f x %.1f x %.1f cm' % (ntri, ext[0], ext[1], ext[2])
            loc = where((lo + hi) / 2, joints, jpos)
            # sunk into drawn skin
            deep = (sgn[vk] < -opt.inside / 1000.0) & vis[vk]
            if deep.mean() >= 0.6 and ntri >= opt.min_tris:
                rows.append(dict(set=name, piece=key, slot=p['slot'], issue='inside', size=size, location=loc,
                                 detail='%d%% of its vertices under the skin, median %.1f cm deep' %
                                        (round(100 * deep.mean()), -100 * float(np.median(sgn[vk][deep])))))
            # touching nothing
            gb = float(d[vk].min())
            if gb <= opt.detach / 100.0 or n == 1:      # (a piece of one island off everything is `floating`)
                continue
            if ext.max() > opt.panel:                   # a panel of its own: a mitt, a veil (whole-piece `floating`)
                continue
            go = float(o_tree.query(V)[0].min()) if o_tree is not None else np.inf
            if go > opt.detach / 100.0:
                mask = ownL != k
                go = min(go, float(cKDTree(ownV[mask]).query(V)[0].min()) if mask.any() else np.inf)
            if min(gb, go) > opt.detach / 100.0:
                rows.append(dict(set=name, piece=key, slot=p['slot'], issue='detached', size=size, location=loc,
                                 detail='%.1f cm from the skin, %.1f cm from any other island; centre (%.3f, %.3f, %.3f) m' %
                                        (100 * gb, 100 * go, *((lo + hi) / 2))))
    return rows


def kit_items(data, body):
    items = {}
    for fn in ('kit.json', 'kit_godot_native.json'):
        p = os.path.join(data, body, fn)
        if os.path.exists(p):
            for it in json.load(open(p, encoding='utf-8')).get('items', []):
                items[it['id']] = it
    return list(items.values())


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--sets')
    ap.add_argument('--all', action='store_true')
    ap.add_argument('--body', default='mpfb_male,mpfb_female')
    ap.add_argument('--match', default='')
    ap.add_argument('--data', default=os.path.join(ROOT, 'godot', 'data', 'characters'))
    ap.add_argument('--out', default='.')
    ap.add_argument('--float', type=float, default=3.0, help='cm')
    ap.add_argument('--detach', type=float, default=1.0, help='cm')
    ap.add_argument('--panel', type=float, default=15.0, help='cm: an island wider is a panel, not detached')
    ap.add_argument('--inside', type=float, default=5.0, help='mm')
    ap.add_argument('--min-tris', type=int, default=8, help='an island smaller is not reported inside')
    ap.add_argument('--degen', type=float, default=0.001, help='mm2')
    ap.add_argument('--weld', type=float, default=0.1, help='mm')
    ap.add_argument('--fail', default='', help='issue kinds that fail the run, comma separated')
    opt = ap.parse_args(argv)
    sets = []
    if opt.sets:
        for s in json.load(open(opt.sets, encoding='utf-8'))['sets']:
            sets.append((s['name'], s['body'], s['parts']))
    if opt.all:
        for body in opt.body.split(','):
            for it in kit_items(opt.data, body):
                g = it.get('glb') or ''
                if not g or opt.match not in it['id']:
                    continue
                key = g[len('pieces/'):-len('.glb')]
                sets.append(('%s:%s' % (body, it['id']), body,
                             [{'key': key, 'role': 'mod' if it['slot'] == 'mods' else 'armour', 'slot': it['slot'],
                               'hide': it.get('hide'), 'hide_parts': it.get('hide_parts')}]))
    if not sets:
        ap.error('give --sets or --all')
    rows, cache = [], {}
    for i, (name, body, parts) in enumerate(sets):
        try:
            rows += audit_set(name, body, parts, opt.data, cache, opt)
        except Exception as e:      # one broken piece must not stop a sweep of thousands
            rows.append(dict(set=name, piece='', slot='', issue='error', size='', location='', detail=repr(e)))
        if opt.all and i % 200 == 0:
            print('%d / %d sets' % (i, len(sets)), file=sys.stderr)
    os.makedirs(opt.out, exist_ok=True)
    cols = ['set', 'piece', 'slot', 'issue', 'size', 'location', 'detail']
    with open(os.path.join(opt.out, 'outfit-audit.csv'), 'w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, cols)
        w.writeheader()
        w.writerows(rows)
    with open(os.path.join(opt.out, 'outfit-audit.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'sets': len(sets), 'rows': rows}, f, indent=1)
    by = {}
    for r in rows:
        by[r['issue']] = by.get(r['issue'], 0) + 1
    with open(os.path.join(opt.out, 'outfit-audit.md'), 'w', encoding='utf-8', newline='\n') as f:
        f.write('# Outfit geometry audit\n\n%d sets; %s\n\n' % (len(sets), ', '.join('%s %d' % kv for kv in sorted(by.items())) or 'no issues'))
        f.write('| ' + ' | '.join(cols) + ' |\n|' + '---|' * len(cols) + '\n')
        for r in rows:
            f.write('| ' + ' | '.join(str(r[c]).replace('|', '/') for c in cols) + ' |\n')
    print('%d sets, %d issues: %s -> %s' % (len(sets), len(rows), by, os.path.join(opt.out, 'outfit-audit.md')))
    fail = [k for k in opt.fail.split(',') if k]
    return 1 if any(r['issue'] in fail for r in rows) else 0


if __name__ == '__main__':
    sys.exit(main())
