"""The ground under the whole track, the ten pieces' seats and the trail's densities, for godot/kyrene_fall/: writes ground.bin
(int16 heights, m, one cell 2 km) and fall.json.

    python3 openworld/kyrene-fall/tools/ground.py
Reads scale model 5.1 (2 km cells) and data/strewn.json; prints each site's slope, rain and nearest perennial water.
"""
import json, math, os

import numpy as np

import strewn
import water
from smodel import page

ROOT = os.path.join(water.HERE, '..', '..', '..')
BOX = (1400, 1010, 1821, 1560)                    # x0, y0, x1, y1, px
#        pieces a km2 on the centre line at the class's densest, sigma across km (strewn.py): a first proposal, judged by eye
TRAIL = {'sheet': (150, 1400.0), 'car': (600, 260.0), 'house': (2000, 30.0)}
STOPS = [('trail-pits', 820), ('trail-slabs', 520), ('trail-rim', 330), ('trail-chasms', 215)]    # km short of the wreck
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
    x0, y0, x1, y1 = BOX
    out = {'note': 'openworld/kyrene-fall/tools/ground.py; heights in ground.bin, scale model 5.1', 'x0': x0, 'y0': y0, 'w': x1 - x0, 'h': y1 - y0,
           'end': list(strewn.END), 'sites': {}}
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
        out['sites'][s['id']] = {'px': [x, y], 'what': s['what'], 'size_m': s['size_m']}
    out['sites']['kf-darling'] = {'px': list(DARLING), 'what': 'Darling, the scrap town, with the terrace and the sun tube', 'size_m': 1100}
    # the trail: how thick each class lies by km short of the wreck, from the re-entry (let go evenly between 28 and 70 km up)
    touch, prof = strewn.entry.main_touch(), {}
    for name, (beta, peak) in TRAIL.items():
        km = np.array([strewn.entry.land(beta, a, touch=touch)[0] for a in np.linspace(strewn.entry.LAST, strewn.entry.FIRST, 57)])
        d = 1 / np.gradient(km)
        bins = np.arange(0, 1001, 20)
        v = np.interp(bins, km, d / d.max(), left=0, right=0)
        v[(bins < km[0]) & (bins > km[0] - 60)] = np.linspace(0.05, 0.6, int(((bins < km[0]) & (bins > km[0] - 60)).sum()))
        sig = next(c[4] for c in strewn.CLASSES if c[0] == name)
        prof[name] = {'peak_km2': peak, 'sigma_km': sig, 'by_20km': [round(float(q), 3) for q in v]}
        print('%-6s about %6.0f pieces over the track' % (name, peak * sig * math.sqrt(2 * math.pi) * v.sum() * 20))
    L = math.hypot(strewn.END[0] - strewn.START[0], strewn.END[1] - strewn.START[1])
    u = ((strewn.END[0] - strewn.START[0]) / L, (strewn.END[1] - strewn.START[1]) / L)
    towers = [(t['px'][0], t['px'][1], t['size_m']) for t in S['towers']]
    for name, short in STOPS:
        near = lambda q: sum(math.hypot(q[0] - t[0], q[1] - t[1]) < 3.5 for t in towers)
        at = lambda t: (strewn.END[0] - t[0]) * u[0] * 2 + (strewn.END[1] - t[1]) * u[1] * 2
        c = [t for t in towers if abs(at(t) - short) < 45]
        p = max(c, key=near) if c else (strewn.END[0] - u[0] * short / 2, strewn.END[1] - u[1] * short / 2)
        out['sites'][name] = {'px': [round(p[0] - 0.7 * u[0], 2), round(p[1] - 0.7 * u[1], 2)], 'what': 'on the trail', 'size_m': 0}
        print(name, out['sites'][name]['px'], '%d towers within 7 km' % near(p))
    out['trail'] = {'classes': prof, 'towers': [list(t) for t in towers],
                    'keep': [[*q, strewn.KEEP_OFF] for q in [*strewn.PINS.values(), *strewn.STATIONS.values()]],
                    'picked': [[*q, 16.0] for q in strewn.PINS.values()]}
    d = os.path.join(ROOT, 'godot', 'kyrene_fall')
    with open(os.path.join(d, 'ground.bin'), 'wb') as f:
        f.write(np.round(E[y0:y1, x0:x1].astype(float)).astype('<i2').tobytes())
    with open(os.path.join(d, 'fall.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(out, f, separators=(',', ':'))
    print('%d KB, %d KB' % (os.path.getsize(os.path.join(d, 'ground.bin')) // 1024, os.path.getsize(os.path.join(d, 'fall.json')) // 1024))


if __name__ == '__main__':
    main()
