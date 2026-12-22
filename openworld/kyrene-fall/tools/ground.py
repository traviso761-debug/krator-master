"""The ground under the wreck and the nine landmarks, for godot/kyrene_fall/kf_sites.gd: writes godot/kyrene_fall/ground.json.

    python3 openworld/kyrene-fall/tools/ground.py
Reads scale model 5.1 (2 km cells) and data/strewn.json; prints each site's slope, rain and nearest perennial water.
"""
import json, math, os

import numpy as np

import strewn
import water
from smodel import page

ROOT = os.path.join(water.HERE, '..', '..', '..')
HALF = 45                                         # px each way: 90 km
DARLING = (1582, 1341)
SEAT = {'kf-valley': (0, 900), 'kf-dock': (1200, 9999), 'kf-north-cap': (0, 700)}    # landed on a chasm wall: the ground heights it may rest at


def seat(E, x, y, lo, hi):
    """the flattest cell within 10 km at an allowed height; the nearest of equals"""
    best = None
    for j in range(int(y) - 5, int(y) + 6):
        for i in range(int(x) - 5, int(x) + 6):
            n = E[j - 1:j + 2, i - 1:i + 2].astype(float)
            d = math.hypot(i - x, j - y)
            if d <= 5 and lo <= E[j, i] <= hi:
                k = (float(n.max() - n.min()) + 20 * d, i, j)
                best = k if best is None or k < best else best
    return [float(best[1]), float(best[2])]


def main():
    D = page.load()
    E, _ = page.heights(D)
    P, T = water.grid(D, 'p') / 255 * 4000, water.grid(D, 'tm') - 90
    with open(os.path.join(water.HERE, '..', 'data', 'strewn.json'), encoding='utf-8') as f:
        S = json.load(f)
    wet = [(q[0], q[1], r['name']) for r in D['rivers'] if r.get('perennial') for q in r['px']]
    out = {'note': 'scale model 5.1 heights, m, row-major, one cell 2 km; openworld/kyrene-fall/tools/ground.py', 'half': HALF, 'sites': {}}
    for s in [S['wreck']] + S['landmarks']:
        x, y = s['px']
        if s['id'] in SEAT:
            q = seat(E, x, y, *SEAT[s['id']])
            print('   %s moved %.1f km off the wall' % (s['id'], 2 * math.hypot(q[0] - x, q[1] - y)))
            x, y = q
        ix, iy = int(x), int(y)
        n = E[iy - 2:iy + 4, ix - 2:ix + 4].astype(float)
        w = min((math.hypot(a - x, b - y) * 2, c) for a, b, c in wet)
        print('%-13s %5d m, within 4 km %5d..%5d, rain %4.0f mm, %3.0f C, river %3.0f km (%s), Darling %3.0f km, White Loom %3.0f km' % (
            s['id'], E[iy, ix], n.min(), n.max(), P[iy, ix], T[iy, ix], w[0], w[1],
            2 * math.hypot(x - DARLING[0], y - DARLING[1]), 2 * math.hypot(x - 1697, y - 1176)))
        xs = np.clip(np.arange(ix - HALF, ix + HALF + 1), 0, E.shape[1] - 1)
        ys = np.clip(np.arange(iy - HALF, iy + HALF + 1), 0, E.shape[0] - 1)
        out['sites'][s['id']] = {'px': [x, y], 'what': s['what'], 'size_m': s['size_m'], 'x0': ix - HALF, 'y0': iy - HALF,
                                 'm': [int(round(float(v))) for v in E[np.ix_(ys, xs)].ravel()]}
    p = os.path.join(ROOT, 'godot', 'kyrene_fall', 'ground.json')
    with open(p, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(out, f, separators=(',', ':'))
    print(os.path.getsize(p) // 1024, 'KB')


if __name__ == '__main__':
    main()
