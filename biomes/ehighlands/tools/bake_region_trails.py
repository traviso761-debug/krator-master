#!/usr/bin/env python3
"""The Eastern Highlands' trails, highways and apachetas at 1:1, over the region's own ground (the owner, 2026-12-03: "it's
extremely lazy to ... not lay out any vegetation or trail pieces").

    python biomes/ehighlands/tools/bake_region_trails.py      # -> godot/data/ehighlands-ground/trails.json

The network's links (godot/data/ehighlands-world/meta.json routes: the 17 highland trails between the settlements, the Ancient
highways and the dirt roads, 2 km polylines on the scale model) are walked again over the region bake
(biomes/ehighlands/tools/bake_region_ground.py: the 16 m tiles, read at 64 m) as Guari's own trails are
(settlements/guari/tools/bake_trails.py): the least-cost walk inside a 4 km corridor round the link, a step costing its length
times (1 + 14 grade^2) for a trail (a highway's engineered grade: 1 + 40 grade^2, nothing over 0.18 without x40), a grade over
0.45 a climb no herder takes (x60), a laguna's water impassable. A link starts and ends at the settlements' seats it joins
(the nearest seat within 6 km of its ends), smoothed (Chaikin) and resampled every 8 m.
An APACHETA stands where a trail tops a crest (Guari's rule: a high point of the trail's own profile standing 18 m or more over
it 1.2 km either side, no nearer a seat than 600 m; crests within 60 m are one cairn). The MR-0 megaliths and Eye-Stones are
carried over in the open world's frame.
"""
import heapq, json, math, os, sys, zlib
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
GROUND = os.path.join(ROOT, 'godot', 'data', 'ehighlands-ground')
WORLD = os.path.join(ROOT, 'godot', 'data', 'ehighlands-world', 'meta.json')
OUT = os.path.join(GROUND, 'trails.json')
CELL = 64.0
CORRIDOR = 4000.0
STEP = 8.0
PROM_M, PROM_REACH, SEAT_CLEAR = 18.0, 1200.0, 600.0


def load_ground():
    idx = json.load(open(os.path.join(GROUND, 'index.json'), encoding='utf-8'))
    T = idx['tile']
    lo, hi = idx['h_range']
    k = (hi - lo) / 65535.0
    i0, i1 = T['i']
    j0, j1 = T['j']
    size, n = T['size'], T['n']
    per = int(round(size / CELL))
    sub = int(round(CELL / T['cell']))
    nx = (i1 - i0 + 1) * per + 1
    nz = (j1 - j0 + 1) * per + 1
    H = np.full((nz, nx), np.nan, np.float32)
    for (ti, tj) in T['list']:
        b = zlib.decompress(open(os.path.join(GROUND, 'tiles', 't_%d_%d_h.z' % (ti, tj)), 'rb').read())
        a = np.frombuffer(b, '<u2').reshape(n, n)[::sub, ::sub].astype(np.float32) * k + lo
        r0 = (tj - j0) * per
        c0 = (ti - i0) * per
        H[r0:r0 + per + 1, c0:c0 + per + 1] = a
    x0, z0 = i0 * size, j0 * size
    # the lagunas' water: impassable
    water = np.zeros(H.shape, bool)
    for L in idx['lakes']:
        bx = L['box']
        a0 = max(0, int((bx[0] - x0) / CELL)); a1 = min(nx - 1, int((bx[2] - x0) / CELL) + 1)
        b0 = max(0, int((bx[1] - z0) / CELL)); b1 = min(nz - 1, int((bx[3] - z0) / CELL) + 1)
        if a1 > a0 and b1 > b0:
            water[b0:b1, a0:a1] |= H[b0:b1, a0:a1] < L['level']
    return idx, H, water, x0, z0


def h_at(H, x0, z0, x, z):
    fx = (np.asarray(x) - x0) / CELL
    fz = (np.asarray(z) - z0) / CELL
    return ndimage.map_coordinates(np.nan_to_num(H, nan=0.0), [fz, fx], order=1, mode='nearest')


def corridor_walk(H, water, x0, z0, guide, a, b, highway):
    """the least-cost walk from a to b (region metres) on the 64 m grid, inside CORRIDOR of the guide polyline"""
    nz, nx = H.shape
    g = np.array(guide)
    xs0 = max(0, int((g[:, 0].min() - CORRIDOR - x0) / CELL)); xs1 = min(nx - 1, int((g[:, 0].max() + CORRIDOR - x0) / CELL) + 1)
    zs0 = max(0, int((g[:, 1].min() - CORRIDOR - z0) / CELL)); zs1 = min(nz - 1, int((g[:, 1].max() + CORRIDOR - z0) / CELL) + 1)
    sub = H[zs0:zs1 + 1, xs0:xs1 + 1]
    wsub = water[zs0:zs1 + 1, xs0:xs1 + 1] | np.isnan(sub)
    h, w = sub.shape
    # the corridor: within CORRIDOR of the guide
    gx = (g[:, 0] - x0) / CELL - xs0
    gz = (g[:, 1] - z0) / CELL - zs0
    mask = np.ones((h, w), bool)
    for k in range(len(g) - 1):
        n = max(2, int(math.hypot(gx[k + 1] - gx[k], gz[k + 1] - gz[k])))
        for t in np.linspace(0, 1, n):
            ci = int(round(gx[k] + (gx[k + 1] - gx[k]) * t))
            cj = int(round(gz[k] + (gz[k + 1] - gz[k]) * t))
            if 0 <= ci < w and 0 <= cj < h:
                mask[cj, ci] = False
    dist = ndimage.distance_transform_edt(mask) * CELL
    ok = (dist <= CORRIDOR) & ~wsub
    si = int(round((a[0] - x0) / CELL)) - xs0
    sj = int(round((a[1] - z0) / CELL)) - zs0
    ei = int(round((b[0] - x0) / CELL)) - xs0
    ej = int(round((b[1] - z0) / CELL)) - zs0
    si, ei = min(max(si, 0), w - 1), min(max(ei, 0), w - 1)
    sj, ej = min(max(sj, 0), h - 1), min(max(ej, 0), h - 1)
    ok[sj, si] = ok[ej, ei] = True
    hv = np.nan_to_num(sub, nan=1e5)
    INF = 1e30
    cost = np.full((h, w), INF)
    prev = np.full((h, w), -1, np.int64)
    cost[sj, si] = 0.0
    pq = [(0.0, sj, si)]
    nb = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
    k_g, cap, pen = (40.0, 0.18, 40.0) if highway else (14.0, 0.45, 60.0)
    while pq:
        c, j, i = heapq.heappop(pq)
        if c > cost[j, i]:
            continue
        if j == ej and i == ei:
            break
        for dj, di in nb:
            jj, ii = j + dj, i + di
            if 0 <= jj < h and 0 <= ii < w and ok[jj, ii]:
                d = CELL * (1.4142135 if dj and di else 1.0)
                gr = abs(hv[jj, ii] - hv[j, i]) / d
                step = d * (1.0 + k_g * gr * gr) * (pen if gr > cap else 1.0)
                nc = c + step
                if nc < cost[jj, ii]:
                    cost[jj, ii] = nc
                    prev[jj, ii] = j * w + i
                    heapq.heappush(pq, (nc, jj, ii))
    if cost[ej, ei] >= INF:
        return None
    path = []
    cur = ej * w + ei
    while cur >= 0:
        j, i = divmod(cur, w)
        path.append(((i + xs0) * CELL + x0, (j + zs0) * CELL + z0))
        cur = int(prev[j, i])
    path.reverse()
    return path


def smooth_resample(path, step=STEP):
    P = np.array(path, float)
    for _ in range(3):
        Q = [P[0]]
        for k in range(len(P) - 1):
            Q.append(0.75 * P[k] + 0.25 * P[k + 1])
            Q.append(0.25 * P[k] + 0.75 * P[k + 1])
        Q.append(P[-1])
        P = np.array(Q)
    seg = np.hypot(np.diff(P[:, 0]), np.diff(P[:, 1]))
    s = np.concatenate([[0.0], np.cumsum(seg)])
    t = np.arange(0.0, s[-1], step)
    return np.stack([np.interp(t, s, P[:, 0]), np.interp(t, s, P[:, 1])], axis=1), float(s[-1])


def crests(pts, prof, seats):
    out = []
    n = len(prof)
    reach = int(PROM_REACH / STEP)
    for k in range(1, n - 1):
        if prof[k] < prof[k - 1] or prof[k] < prof[k + 1]:
            continue
        a = max(0, k - reach)
        b = min(n, k + reach + 1)
        if prof[k] < prof[a:b].max():
            continue
        if prof[k] - prof[a:k].min() < PROM_M or prof[k] - prof[k + 1:b].min() < PROM_M:
            continue
        x, z = pts[k]
        if min(math.hypot(x - sx, z - sz) for sx, sz in seats) < SEAT_CLEAR:
            continue
        out.append(k)
    return out


def main():
    idx, H, water, x0, z0 = load_ground()
    W = json.load(open(WORLD, encoding='utf-8'))
    ox, oy = W['origin_px']
    M = float(W.get('m_per_sample', 2000.0))
    px2m = lambda p: ((float(p[0]) - ox) * M, (float(p[1]) - oy) * M)
    nz, nx = H.shape
    bx0, bz0, bx1, bz1 = x0, z0, x0 + (nx - 1) * CELL, z0 + (nz - 1) * CELL
    inside = lambda x, z: bx0 + 2000 < x < bx1 - 2000 and bz0 + 2000 < z < bz1 - 2000
    seats = [(float(s['x']), float(s['z'])) for s in W['sites']]
    seat_ids = [str(s['id']) for s in W['sites']]
    trails, cairns = [], []
    for r in W['routes']:
        if r.get('underground'):
            continue
        guide = [px2m(p) for p in r['px']]
        # clipped to the baked box (the part of a link the box holds; a link that leaves and comes back keeps its longest run)
        runs, cur = [], []
        for p in guide:
            if inside(*p):
                cur.append(p)
            elif cur:
                runs.append(cur); cur = []
        if cur:
            runs.append(cur)
        runs = [q for q in runs if len(q) >= 2 and sum(math.hypot(q[k + 1][0] - q[k][0], q[k + 1][1] - q[k][1]) for k in range(len(q) - 1)) > 3000]
        if not runs:
            continue
        g = max(runs, key=len)
        a, b = g[0], g[-1]
        # the ends to the seats they join (within 6 km)
        for end in (0, 1):
            p = g[0] if end == 0 else g[-1]
            d = [math.hypot(p[0] - sx, p[1] - sz) for sx, sz in seats]
            kk = int(np.argmin(d))
            if d[kk] < 6000.0:
                if end == 0:
                    a = seats[kk]
                else:
                    b = seats[kk]
        hw = r['kind'] in ('highway',)
        path = corridor_walk(H, water, x0, z0, [a] + g + [b], a, b, hw)
        if path is None or len(path) < 3:
            print('  no walk for', r['id'])
            continue
        pts, length = smooth_resample(path)
        prof = h_at(H, x0, z0, pts[:, 0], pts[:, 1])
        kind = 'highway' if hw else ('road' if r['kind'] == 'dirt_road' else 'trail')
        tid = 'eh.' + str(r['id'])
        trails.append({'id': tid, 'name': r.get('name', ''), 'kind': kind, 'cls': r.get('cls', ''), 'length_m': round(length),
                       'pts': [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in pts]})
        if kind != 'highway':
            for k in crests(pts, prof, seats):
                x, z = pts[k]
                if any(math.hypot(x - c['x'], z - c['z']) < 60.0 for c in cairns):
                    continue
                cairns.append({'id': 'eh.ap.%d' % len(cairns), 'trail': tid, 'x': round(float(x), 1), 'z': round(float(z), 1),
                               'y': round(float(prof[k]), 1), 'k': int(k)})
        print('  %-44s %-8s %6.1f km  %d cairns so far' % (r['id'][:44], kind, length / 1000.0, len(cairns)))
    megaliths = []
    for m in W.get('megaliths', []):
        x, z = px2m(m['px'])
        if inside(x, z):
            megaliths.append(dict(m, x=round(x, 1), z=round(z, 1)))
    eyes = []
    for e in W.get('eye_stones', []):
        x, z = px2m(e['px'])
        if inside(x, z):
            eyes.append(dict(e, x=round(x, 1), z=round(z, 1)))
    doc = {'format': 'krator-ehighlands-trails', 'version': 1, 'from': 'biomes/ehighlands/tools/bake_region_trails.py',
           'frame': idx['frame'], 'step_m': STEP, 'trails': trails, 'apachetas': cairns, 'megaliths': megaliths, 'eye_stones': eyes,
           'rule': 'least-cost walks in a 4 km corridor of each network link; apachetas on crests 18 m proud 1.2 km either side'}
    json.dump(doc, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False)
    print('wrote %s: %d trails (%.0f km), %d apachetas, %d megaliths, %d eye-stones' % (
        os.path.relpath(OUT, ROOT), len(trails), sum(t['length_m'] for t in trails) / 1000.0, len(cairns), len(megaliths), len(eyes)))


if __name__ == '__main__':
    main()
