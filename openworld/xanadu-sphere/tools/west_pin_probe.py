#!/usr/bin/env python3
"""THE WEST EXPANSION'S PINS ON THE BAKED GROUND (PLAN-WEST-EXPANSION.md section 4): for each pin of the merged drawn index
(west_expansion.pins) its tile, drawn height, slope, whether it stands in a lake, its region (the bake's mask) and the nearest
other station and Greater Xanadu town. Read-only; run after bake_west_expansion.py.

    python openworld/xanadu-sphere/tools/west_pin_probe.py [--md]      --md: the plan's pin table
    python openworld/xanadu-sphere/tools/west_pin_probe.py --near=PX,PY,R    dry, gentle ground near a px point (to move a pin)
"""
import base64
import json
import math
import os
import sys
import zlib

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
GX = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn')
SEAT = (-238000.0, -64200.0)          # Erehwon's seat, sphere frame: scene = drawn - SEAT


def main(argv):
    idx = json.load(open(os.path.join(GX, 'index.json'), encoding='utf-8'))
    we = idx['west_expansion']
    T, C, n = idx['tile']['size'], idx['tile']['cell'], idx['tile']['n']
    lo, hi = idx['h_range']
    have = {tuple(t) for t in idx['tile']['list']}
    mine = {tuple(t) for t in we['tiles']}
    cache = {}

    def tile(i, j):
        if (i, j) not in cache:
            p = os.path.join(GX, 'tiles', 't_%d_%d_h.z' % (i, j))
            cache[(i, j)] = (np.frombuffer(zlib.decompress(open(p, 'rb').read()), '<u2').reshape(n, n).astype(float) / 65535.0 * (hi - lo) + lo) if os.path.exists(p) else None
        return cache[(i, j)]

    def h(x, z):
        i, j = int(math.floor(x / T)), int(math.floor(z / T))
        A = tile(i, j) if (i, j) in have else None
        if A is None:
            return float('nan')
        fx, fz = (x - i * T) / C, (z - j * T) / C
        a, b = min(int(fx), n - 2), min(int(fz), n - 2)
        tx, tz = fx - a, fz - b
        return float((A[b, a] * (1 - tx) + A[b, a + 1] * tx) * (1 - tz) + (A[b + 1, a] * (1 - tx) + A[b + 1, a + 1] * tx) * tz)

    def slope(x, z, e=24.0):
        return math.degrees(math.atan(math.hypot((h(x + e, z) - h(x - e, z)) / (2 * e), (h(x, z + e) - h(x, z - e)) / (2 * e))))

    lakes = idx['lakes']
    LB = np.array([L['box'] for L in lakes], float)
    LV = np.array([L['level'] for L in lakes], float)

    def lake(x, z, pad=0.0):
        m = (LB[:, 0] - pad <= x) & (x <= LB[:, 2] + pad) & (LB[:, 1] - pad <= z) & (z <= LB[:, 3] + pad)
        k = np.nonzero(m)[0]
        return float(LV[k].max()) if k.size and LV[k].max() > h(x, z) - 0.5 else None

    M = we['region_mask']
    codes = np.frombuffer(zlib.decompress(base64.b64decode(M['z'])), np.uint8).reshape(M['nz'], M['nx'])

    def region(x, z):
        i, j = int((x - M['x0']) // M['cell']), int((z - M['z0']) // M['cell'])
        return M['codes'][codes[j, i]] if 0 <= i < M['nx'] and 0 <= j < M['nz'] else ''

    for a in argv:
        if a.startswith('--near='):
            sys.path.insert(0, HERE)
            import bake_west_expansion as BW
            W = BW.BC.world(BW.K)
            px, py, r = [float(v) for v in a.split('=')[1].split(',')]
            out = []
            for dy in np.arange(-r, r + 0.01, 0.5):
                for dx in np.arange(-r, r + 0.01, 0.5):
                    X, Z = BW.SE.px_to_real(px + dx, py + dy)
                    d = W.forward(np.array([float(X)]), np.array([float(Z)]))
                    x, z = float(d[0, 0]), float(d[1, 0])
                    worst = max(slope(x + ox, z + oz) for ox in (-200, 0, 200) for oz in (-200, 0, 200))
                    wet = any(lake(x + ox, z + oz, 60.0) is not None for ox in (-250, 0, 250) for oz in (-250, 0, 250))
                    out.append((worst + (1000 if wet else 0), px + dx, py + dy, h(x, z), region(x, z)))
            print('near %s:' % a.split('=')[1])
            for row in sorted(out)[:5]:
                print('  px %.1f,%.1f  worst slope %.0f deg  ground %.0f m  %s' % (row[1], row[2], row[0], row[3], row[4]))
    if any(a.startswith('--near=') for a in argv):
        return 0
    pins = we['pins']
    st = {k: v for k, v in pins.items() if v['kind'] == 'station'}
    towns = idx.get('towns', {})
    rows = []
    for pid, p in sorted(pins.items(), key=lambda kv: (kv[1]['kind'] != 'station', kv[1]['kind'], kv[0])):
        x, z = p['drawn']
        t = (int(math.floor(x / T)), int(math.floor(z / T)))
        near = min(((math.hypot(x - q['drawn'][0], z - q['drawn'][1]), k) for k, q in st.items() if k != pid), default=(9e9, ''))
        tn = min(((math.hypot(x - v[0], z - v[1]) - v[3], k) for k, v in towns.items()), default=(9e9, ''))
        rows.append((pid, p, x, z, t, h(x, z), slope(x, z), lake(x, z, 40.0), region(x, z), near, tn))
    if '--md' in argv:
        kind = None
        for pid, p, x, z, t, hh, sl, lk, rg, near, tn in rows:
            if p['kind'] != kind:
                kind = p['kind']
                print('\n#### %s\n\n| Pin | Name | 5.1 px | Scene x, z (m) | Drawn ground (m) | Region | Who places it |\n|---|---|---|---|---|---|---|' % kind)
            name = p.get('name') or '%s / %s' % (p['kit'], p['station'])
            print('| `%s` | %s | %g, %g | %.0f, %.0f | %.0f | %s | %s |' % (pid, name, p['px'][0], p['px'][1], x - SEAT[0], z - SEAT[1], hh, rg or ('Greater Xanadu\'s tile' if t in have else 'off the bake'), p.get('session', '')))
        return 0
    for pid, p, x, z, t, hh, sl, lk, rg, near, tn in rows:
        flags = []
        if t not in have:
            flags.append('OFF-BAKE')
        if lk is not None:
            flags.append('IN-LAKE %.0f' % lk)
        if p['kind'] == 'station' and sl > 22:
            flags.append('STEEP')
        if p['kind'] == 'station' and near[0] < 620:
            flags.append('NEAR %s %.0f m' % (near[1], near[0]))
        if p['kind'] == 'station' and tn[0] < 500:
            flags.append('TOWN %s %.0f m' % (tn[1], tn[0]))
        print('%-34s px %7.1f,%7.1f  tile %3d,%2d%s  h %6.0f  slope %4.1f  %-14s scene %7.0f,%7.0f  %s' % (
            pid, p['px'][0], p['px'][1], t[0], t[1], '*' if t in mine else ' ', hh, sl, rg, x - SEAT[0], z - SEAT[1], ' '.join(flags)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
