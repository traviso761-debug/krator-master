#!/usr/bin/env python3
"""Guari's trails out of the seat and the apachetas where they cross crests (biomes/ehighlands/PLAN-PLATEAU.md sections 3-4).

  python3 settlements/guari/tools/bake_trails.py      # -> godot/data/guari/trails.json

The puna's foot and llama trails from the capital toward its neighbours, by the bearings of their pins on the scale model
(px from ground.json; the places themselves lie 100-350 km off, past the baked rings, so a trail runs to the mid ring's edge
on its bearing):
  north      the Apu's Pasture and the Double Dark pilgrimage, Tiguantin Viejo's road (~1093,860)
  northeast  the Apu's white-clay pits (~1139,858)
  south      the drove road to the Hill Talei: Nurzkeita, the north gate on the road from Talia (~1084,954), the fairs beyond
  southwest  Furtxa's iron (~1038,1024) and Airuna (~1032,1050), the smugglers' road
  west       down to the escarpment's lip over the cloud sea (the wet face, the Tiguantin cloud terraces)
Each is the least-cost walk over the mid grid (32 m, +-9.6 km): a step costs its length times (1 + 14 grade^2), a grade over
0.45 is a climb no herder takes (x60), a laguna's water is impassable. One search from the seat finds them all, so they share
their first steps out of the basin, as trails do.

An APACHETA (the travellers' cairn, each passer adding a stone) stands where a trail tops a crest: a high point of the
trail's own profile (sampled every 8 m on the finest grid there) standing 18 m or more over the trail 1.2 km either side,
no nearer the seat than 600 m (the capital's basin). Crests on two trails within 60 m are one cairn.
"""
import heapq, json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
DATA = os.path.join(ROOT, 'godot', 'data', 'guari')
OUT = os.path.join(DATA, 'trails.json')

TRAILS = [
    ('north', 'the Apu\'s Pasture and the pilgrims\' road', (1093, 860)),
    ('northeast', 'the Apu\'s white-clay pits', (1139, 858)),
    ('south', 'the drove road to the Hill Talei (Nurzkeita)', (1084, 954)),
    ('southwest', 'Furtxa\'s iron and Airuna', (1036, 1037)),
    ('west', 'the escarpment\'s lip over the cloud sea', None),
]
EXIT_R = 9000.0
PROM_M = 18.0
PROM_REACH = 1200.0
SEAT_CLEAR = 600.0


def load():
    G = json.load(open(os.path.join(DATA, 'ground.json'), encoding='utf-8'))
    grids = {}
    for k in ('near', 'mid'):
        m = G[k]
        a = np.fromfile(os.path.join(DATA, m['file']), dtype='<f4').reshape(m['n'], m['n'])
        grids[k] = (a, m['n'], m['cell'], m['half'])
    return G, grids


def grid_at(g, x, z):
    a, n, cell, half = g
    fx = (x + half) / cell
    fz = (z + half) / cell
    i0 = int(math.floor(fx)); j0 = int(math.floor(fz))
    i0 = min(max(i0, 0), n - 2); j0 = min(max(j0, 0), n - 2)
    tx = min(max(fx - i0, 0.0), 1.0); tz = min(max(fz - j0, 0.0), 1.0)
    h00 = a[j0, i0]; h10 = a[j0, i0 + 1]; h01 = a[j0 + 1, i0]; h11 = a[j0 + 1, i0 + 1]
    return float((h00 * (1 - tx) + h10 * tx) * (1 - tz) + (h01 * (1 - tx) + h11 * tx) * tz)


def height_at(grids, x, z):
    a, n, cell, half = grids['near']
    if abs(x) < half - cell and abs(z) < half - cell:
        return grid_at(grids['near'], x, z)
    return grid_at(grids['mid'], x, z)


def main():
    G, grids = load()
    px = G['px']
    a, n, cell, half = grids['mid']
    # the lagunas' water: impassable cells
    wet = np.zeros((n, n), dtype=bool)
    for L in G['lakes']:
        x0, z0, x1, z1 = L['box']
        i0 = max(0, int((x0 + half) / cell)); i1 = min(n - 1, int((x1 + half) / cell) + 1)
        j0 = max(0, int((z0 + half) / cell)); j1 = min(n - 1, int((z1 + half) / cell) + 1)
        sub = a[j0:j1 + 1, i0:i1 + 1]
        wet[j0:j1 + 1, i0:i1 + 1] |= sub < L['level']
    c0 = n // 2
    dist = np.full((n, n), np.inf)
    prev = np.full((n, n), -1, dtype=np.int64)
    dist[c0, c0] = 0.0
    pq = [(0.0, c0, c0)]
    steps = [(di, dj, math.hypot(di, dj) * cell) for di in (-1, 0, 1) for dj in (-1, 0, 1) if di or dj]
    while pq:
        d, j, i = heapq.heappop(pq)
        if d > dist[j, i]:
            continue
        h0 = a[j, i]
        for di, dj, L in steps:
            ii = i + di; jj = j + dj
            if ii < 0 or jj < 0 or ii >= n or jj >= n or wet[jj, ii]:
                continue
            gr = abs(a[jj, ii] - h0) / L
            c = L * (1.0 + 14.0 * gr * gr) * (60.0 if gr > 0.45 else 1.0)
            nd = d + c
            if nd < dist[jj, ii]:
                dist[jj, ii] = nd
                prev[jj, ii] = j * n + i
                heapq.heappush(pq, (nd, jj, ii))
    out_trails = []
    crests = []
    for tid, name, pin in TRAILS:
        if pin is None:
            bx, bz = -1.0, 0.0
        else:
            bx, bz = pin[0] - px[0], pin[1] - px[1]
        bl = math.hypot(bx, bz)
        bx /= bl; bz /= bl
        # the exit: the cheapest reachable cell within 600 m of the bearing's point on the exit ring
        ex, ez = bx * EXIT_R, bz * EXIT_R
        best = None
        for jj in range(n):
            z = -half + jj * cell
            if abs(z - ez) > 600:
                continue
            for ii in range(n):
                x = -half + ii * cell
                if abs(x - ex) > 600 or math.hypot(x - ex, z - ez) > 600:
                    continue
                if np.isfinite(dist[jj, ii]) and (best is None or dist[jj, ii] < best[0]):
                    best = (dist[jj, ii], jj, ii)
        j, i = best[1], best[2]
        cells = []
        while j * n + i != c0 * n + c0:
            cells.append((-half + i * cell, -half + j * cell))
            p = prev[j, i]
            j, i = int(p // n), int(p % n)
        cells.append((0.0, 0.0))
        cells.reverse()
        # every other node, then Chaikin twice: a walked line, not the grid's steps
        P = cells[::2] + ([cells[-1]] if len(cells) % 2 == 0 else [])
        for _ in range(2):
            Q = [P[0]]
            for k in range(len(P) - 1):
                (x0, z0), (x1, z1) = P[k], P[k + 1]
                Q.append((0.75 * x0 + 0.25 * x1, 0.75 * z0 + 0.25 * z1))
                Q.append((0.25 * x0 + 0.75 * x1, 0.25 * z0 + 0.75 * z1))
            Q.append(P[-1])
            P = Q
        # resampled every 8 m, on the finest grid's heights
        S = [P[0]]
        acc = 0.0
        for k in range(1, len(P)):
            (x0, z0), (x1, z1) = S[-1], P[k]
            seg = math.hypot(x1 - x0, z1 - z0)
            while seg >= 8.0:
                t = 8.0 / seg
                x0, z0 = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
                S.append((x0, z0))
                seg = math.hypot(x1 - x0, z1 - z0)
        pts = [(x, z, height_at(grids, x, z)) for x, z in S]
        out_trails.append({'id': 'gu.trail.' + tid, 'toward': name, 'pin': list(pin) if pin else None, 'step_m': 8.0,
                           'length_m': round(8.0 * (len(pts) - 1)), 'pts': [[round(x, 1), round(z, 1), round(y, 2)] for x, z, y in pts]})
        # the crests: the profile's high points standing PROM_M over the trail PROM_REACH either side
        H = np.array([p[2] for p in pts])
        w = int(PROM_REACH / 8.0)
        for k in range(1, len(pts) - 1):
            x, z, y = pts[k]
            if math.hypot(x, z) < SEAT_CLEAR:
                continue
            lo, hi = max(0, k - w), min(len(pts), k + w + 1)
            if y < H[lo:hi].max():
                continue
            before = y - H[lo:k].min()
            after = y - H[k + 1:hi].min()
            if min(before, after) < PROM_M:
                continue
            dx = pts[k + 1][0] - pts[k - 1][0]
            dz = pts[k + 1][1] - pts[k - 1][1]
            crests.append({'trail': 'gu.trail.' + tid, 'x': round(x, 1), 'z': round(z, 1), 'y': round(y, 2),
                           'rise': round(min(before, after), 1), 'heading': round(math.atan2(dx, dz), 3), 'at_m': 8 * k})
    # one cairn where two trails top the same crest (their shared first steps)
    cairns = []
    for c in sorted(crests, key=lambda c: -c['rise']):
        if any(math.hypot(c['x'] - o['x'], c['z'] - o['z']) < 60.0 for o in cairns):
            continue
        cairns.append(c)
    cairns.sort(key=lambda c: (c['trail'], c['at_m']))
    for k, c in enumerate(cairns):
        c['id'] = 'gu.apacheta.%d' % k
    doc = {'format': 'krator-guari-trails', 'version': 1, 'from': 'settlements/guari/tools/bake_trails.py',
           'frame': G['frame'], 'trails': out_trails, 'apachetas': cairns,
           'rule': 'a high point of a trail\'s profile %.0f m or more over the trail %.0f m either side, %.0f m or more from the seat'
                   % (PROM_M, PROM_REACH, SEAT_CLEAR)}
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(doc, f, indent=1)
        f.write('\n')
    for t in out_trails:
        print('%-22s %6d m' % (t['id'], t['length_m']))
    for c in cairns:
        print('%-16s %-20s at %5d m  (%7.1f, %7.1f) %7.1f m, %5.1f m over the trail' % (c['id'], c['trail'], c['at_m'], c['x'], c['z'], c['y'], c['rise']))


if __name__ == '__main__':
    main()
