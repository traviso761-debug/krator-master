"""The drawn world's ground round each lake town (settlements/xanadu-lake/ground-drawn/, written by
godot/tests/export/xs_lake_ground_dump.gd --drawn): what a town packed to fit its drawn point has to stand on.

    python settlements/xanadu-lake/tools/drawn_ground_report.py [--r 450] [--json out.json]

Per town, at its drawn point (the grid's middle):
  ground     the drawn ground at the point, against the lake's level
  water      the nearest water (under the level) from the point, and the bearing to it (degrees, 0 north, 90 east)
  open       the bearing to open water: the mean direction of the water cells within 1.5 km, weighted by nearness
  climb      the ground's rise over the level 100, 300 and 450 m inland of the shore, along the open water's opposite
  dry r      dry land (over the level + 0.5 m) within R of the point: its share of the disc, and of it, the share under
             slope 0.35 (buildable on terraces) and under 0.6 (any building)
  neighbour  the nearest other town's point, its distance and bearing
"""
import argparse, json, math, os, sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
DIR = os.path.join(HERE, '..', 'ground-drawn')
LEVEL = -520.0


def load(key):
    meta = json.load(open(os.path.join(DIR, key + '.json'), encoding='utf-8'))
    n = int(meta['n'])
    g = np.fromfile(os.path.join(DIR, key + '.f32'), dtype='<f4').reshape(n, n)
    return meta, g


def bearing(dx, dz):
    """degrees from north (-z) clockwise toward east (+x)"""
    return (math.degrees(math.atan2(dx, -dz)) + 360.0) % 360.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--r', type=float, default=450.0)
    ap.add_argument('--json', default='')
    a = ap.parse_args()
    keys = sorted(f[:-5] for f in os.listdir(DIR) if f.endswith('.json'))
    if not keys:
        sys.exit('no dumps in %s' % DIR)
    pins = {}
    out = {}
    for key in keys:
        meta, g = load(key)
        pins[key] = meta['pin']
    for key in keys:
        meta, g = load(key)
        n, cell, half = int(meta['n']), float(meta['cell']), float(meta['half'])
        c = n // 2
        ax = (np.arange(n) - c) * cell
        X, Z = np.meshgrid(ax, ax)
        D = np.hypot(X, Z)
        wet = g < LEVEL
        h0 = float(g[c, c])
        wd = D[wet]
        near = float(wd.min()) if wd.size else float('inf')
        k = np.argmin(np.where(wet, D, np.inf))
        wj, wi = divmod(int(k), n)
        b_near = bearing(X[wj, wi], Z[wj, wi]) if wd.size else None
        m = wet & (D < 1500.0) & (D > 1.0)
        if m.any():
            w = 1.0 / np.maximum(D[m], 50.0)
            ux = float((X[m] / D[m] * w).sum())
            uz = float((Z[m] / D[m] * w).sum())
            L = math.hypot(ux, uz) or 1.0
            ux, uz = ux / L, uz / L
            b_open = bearing(ux, uz)
        else:
            ux, uz, b_open = 0.0, 1.0, None
        # the climb inland: from the point away from the open water
        climb = {}
        for s in (100, 300, 450):
            x, z = -ux * s, -uz * s
            i, j = int(round(c + x / cell)), int(round(c + z / cell))
            climb[s] = round(float(g[j, i]) - LEVEL, 1) if 0 <= i < n and 0 <= j < n else None
        # slope (rise over run) on the grid
        gz, gx = np.gradient(g, cell)
        sl = np.hypot(gx, gz)
        disc = D <= a.r
        dry = disc & (g > LEVEL + 0.5)
        dshare = float(dry.sum()) / float(disc.sum())
        terr = float((dry & (sl < 0.35)).sum()) / max(1.0, float(dry.sum()))
        anyb = float((dry & (sl < 0.6)).sum()) / max(1.0, float(dry.sum()))
        nk, nd, nb = None, float('inf'), None
        for k2, p2 in pins.items():
            if k2 == key:
                continue
            dx, dz = p2[0] - meta['pin'][0], p2[1] - meta['pin'][1]
            d = math.hypot(dx, dz)
            if d < nd:
                nk, nd, nb = k2, d, bearing(dx, dz)
        out[key] = {'pin': meta['pin'], 'ground': round(h0, 2), 'water_m': round(near, 0), 'water_brg': b_near and round(b_near),
                    'open_brg': b_open and round(b_open), 'climb': climb, 'dry_share': round(dshare, 2),
                    'dry_terrace': round(terr, 2), 'dry_buildable': round(anyb, 2),
                    'neighbour': [nk, round(nd), nb and round(nb)]}
        o = out[key]
        print('%-13s ground %7.1f  water %5.0f m @%4s  open @%4s  climb 100/300/450 %s  dry %.2f (terrace %.2f, any %.2f)  next %s %d m @%s'
              % (key, h0, near, o['water_brg'], o['open_brg'], '/'.join(str(climb[s]) for s in (100, 300, 450)),
                 dshare, terr, anyb, nk, nd, o['neighbour'][2]))
    if a.json:
        json.dump(out, open(a.json, 'w', encoding='utf-8', newline='\n'), indent=1)


if __name__ == '__main__':
    main()
