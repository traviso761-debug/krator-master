#!/usr/bin/env python3
"""THE WEST EXPANSION'S SHOT BATCH (PLAN-WEST-EXPANSION.md section 6): for each of the five areas an overview, a ground
view at one of its stations and (but the Copper Glacier, which has none) a wildflower close-up on gentle open ground of the
region, plus a second rim close-up (its drifts are of two kinds); then the vent (its cone, its flow, the flow at dusk), the
ice from above, a lake's shore and the far land past the west edge. `--only=<part>,<part>` keeps the shots so named. Writes a --shot-batch JSON for xanadu_open.tscn.

    python openworld/xanadu-sphere/tools/west_shot_jobs.py <out dir>      writes <out dir>/jobs.json, shots to <out dir>/*.png
    <godot> --path godot res://xanadu_open.tscn -- --drawn --start=-22243,-6921 --shot-batch=<out dir>/jobs.json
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
SEAT = (-238000.0, -64200.0)
AREAS = [('rift', 'station:rift:floor', 'rift'), ('riftrim', 'station:riftrim:gorge', 'rift-rim'),
         ('labyrinth', 'station:labyrinth:paddocks', 'labyrinth'), ('copperglacier', 'station:copperglacier:snout', 'copper-glacier'),
         ('firebliss', 'station:firebliss:vale', 'firebliss')]
HOUR = 14          # hour 10 is an eclipse here at day 30 (the new settlements' hand-over)


def main(argv):
    out = os.path.abspath(argv[0]).replace(os.sep, '/')
    os.makedirs(out, exist_ok=True)
    idx = json.load(open(os.path.join(GX, 'index.json'), encoding='utf-8'))
    we = idx['west_expansion']
    T, C, n = idx['tile']['size'], idx['tile']['cell'], idx['tile']['n']
    lo, hi = idx['h_range']
    have = {tuple(t) for t in idx['tile']['list']}
    cache = {}

    def h(x, z):
        i, j = int(math.floor(x / T)), int(math.floor(z / T))
        if (i, j) not in have:
            return float('nan')
        if (i, j) not in cache:
            cache[(i, j)] = np.frombuffer(zlib.decompress(open(os.path.join(GX, 'tiles', 't_%d_%d_h.z' % (i, j)), 'rb').read()), '<u2').reshape(n, n).astype(float) / 65535.0 * (hi - lo) + lo
        A = cache[(i, j)]
        fx, fz = (x - i * T) / C, (z - j * T) / C
        a, b = min(int(fx), n - 2), min(int(fz), n - 2)
        tx, tz = fx - a, fz - b
        return float((A[b, a] * (1 - tx) + A[b, a + 1] * tx) * (1 - tz) + (A[b + 1, a] * (1 - tx) + A[b + 1, a + 1] * tx) * tz)

    def slope(x, z, e=16.0):
        return math.degrees(math.atan(math.hypot((h(x + e, z) - h(x - e, z)) / (2 * e), (h(x, z + e) - h(x, z - e)) / (2 * e))))

    LB = np.array([L['box'] for L in idx['lakes']], float)

    def wet(x, z, pad=80.0):
        return bool(((LB[:, 0] - pad <= x) & (x <= LB[:, 2] + pad) & (LB[:, 1] - pad <= z) & (z <= LB[:, 3] + pad)).any())

    M = we['region_mask']
    codes = np.frombuffer(zlib.decompress(base64.b64decode(M['z'])), np.uint8).reshape(M['nz'], M['nx'])

    def region(x, z):
        i, j = int((x - M['x0']) // M['cell']), int((z - M['z0']) // M['cell'])
        return M['codes'][codes[j, i]] if 0 <= i < M['nx'] and 0 <= j < M['nz'] else ''

    st = [p['drawn'] for p in we['pins'].values() if p['kind'] == 'station']

    def meadow(x0, z0, name, skip=0):
        """the gentlest open ground of the region 0.7 to 3 km from a point (drawn frame), clear of every station and water"""
        best = []
        for dz in np.arange(-3000, 3001, 150.0):
            for dx in np.arange(-3000, 3001, 150.0):
                d = math.hypot(dx, dz)
                x, z = x0 + dx, z0 + dz
                if d < 700 or d > 3000 or region(x, z) != name or wet(x, z):
                    continue
                if min(math.hypot(x - s[0], z - s[1]) for s in st) < 600:
                    continue
                w = max(slope(x + ox, z + oz) for ox in (-60, 0, 60) for oz in (-60, 0, 60))
                best.append((w, x, z))
        best.sort()
        return best[min(skip, len(best) - 1)] if best else None

    def stand(x0, z0):
        """where a ground view of a station stands: the gentlest dry ground 120 to 420 m from it (the first batch stood at a
        fixed offset, and three of five views were taken from a lake's bed)"""
        best = None
        for r in (160.0, 220.0, 120.0, 300.0, 420.0):
            for k in range(16):
                a = math.tau * k / 16.0
                x, z = x0 + r * math.cos(a), z0 + r * math.sin(a)
                if wet(x, z, 30.0) or any(wet(x0 + (x - x0) * t, z0 + (z - z0) * t, 0.0) for t in (0.25, 0.5, 0.75)):
                    continue
                w = max(slope(x + ox, z + oz) for ox in (-20, 0, 20) for oz in (-20, 0, 20)) + abs(h(x, z) - h(x0, z0)) * 0.2
                if best is None or w < best[0]:
                    best = (w, x, z)
            if best is not None and best[0] < 14.0:
                break
        return (best[1], best[2]) if best else (x0 + 150.0, z0 + 190.0)

    jobs = []
    for area, pin, name in AREAS:
        x, z = we['pins'][pin]['drawn']
        sx, sz = x - SEAT[0], z - SEAT[1]
        jobs.append({'out': '%s/%s_1_overview.png' % (out, area), 'hour': HOUR, 'wait': 120,
                     'eye_agl': [sx + 1900.0, 620.0, sz + 2300.0], 'at_agl': [sx, 20.0, sz]})
        ex, ez = stand(x, z)
        print('%s: ground view from %.0f m off its station (%s)' % (area, math.hypot(ex - x, ez - z), 'dry' if not wet(ex, ez, 30.0) else 'NO DRY STAND'))
        jobs.append({'out': '%s/%s_2_ground.png' % (out, area), 'hour': HOUR, 'wait': 120,
                     'eye_agl': [ex - SEAT[0], 2.4, ez - SEAT[1]], 'at_agl': [sx, 3.0, sz]})
        if area == 'copperglacier':
            continue
        for q, skip in enumerate([0, 40] if area == 'riftrim' else [0]):
            m = meadow(x, z, name, skip)
            if m is None:
                print('no meadow found for', area)
                continue
            mx, mz = m[1] - SEAT[0], m[2] - SEAT[1]
            jobs.append({'out': '%s/%s_3_flowers%s.png' % (out, area, '_b' if q else ''), 'hour': HOUR, 'wait': 120, 'flowers_frame': True,
                         'eye_agl': [mx + 14.0, 1.6, mz + 10.0], 'at_agl': [mx, 0.4, mz]})
            jobs.append({'out': '%s/%s_4_meadow%s.png' % (out, area, '_b' if q else ''), 'hour': HOUR, 'wait': 120,
                         'eye_agl': [mx + 60.0, 9.0, mz + 45.0], 'at_agl': [mx, 0.5, mz]} if not (area == 'riftrim' and q == 0) else
                        {'out': '%s/%s_4_meadow.png' % (out, area), 'hour': HOUR, 'wait': 120,
                         'eye_agl': [mx - 45.0, 14.0, mz + 60.0], 'at_agl': [mx, 0.5, mz]})   # the first stood inside a fir
            print('%s: meadow at scene %.0f, %.0f (worst slope %.0f deg)' % (area, mx, mz, m[0]))
    # the Copper-Fissure Vent (the bake's lava record)
    V = we['lava']
    vx, vz = V['vent']
    ln = V['line']
    mx, mz = ln[len(ln) // 2]
    fx, fz = ln[-1]
    for nm, hour, ex, ez, up, ax, az in (
            ('vent_1_cone', HOUR, vx + (mx - vx) * 3.2, vz + (mz - vz) * 3.2 + 900.0, 520.0, vx, vz),
            ('vent_2_flow', HOUR, mx + 150.0, mz + 230.0, 60.0, mx, mz),
            ('vent_3_night', 21, vx + (mx - vx) * 2.4, vz + (mz - vz) * 2.4 + 700.0, 380.0, (vx + fx) / 2, (vz + fz) / 2),
            ('vent_4_lake', HOUR, vx + 170.0, vz + 170.0, 90.0, vx, vz)):
        jobs.append({'out': '%s/%s.png' % (out, nm), 'hour': hour, 'wait': 120,
                     'eye_agl': [ex - SEAT[0], up, ez - SEAT[1]], 'at_agl': [ax - SEAT[0], 4.0, az - SEAT[1]]})
    # the ice: the deepest of the mask on the Copper Glacier, from 700 m up
    S = we['surface_mask']
    ice = np.frombuffer(zlib.decompress(base64.b64decode(S['z'])), np.uint8).reshape(S['nz'], S['nx'], 3)[..., 1]
    gx, gz = we['pins']['station:copperglacier:icefield']['drawn']
    jobs.append({'out': out + '/ice_1_field.png', 'hour': HOUR, 'wait': 120,
                 'eye_agl': [gx - SEAT[0] + 2600.0, 900.0, gz - SEAT[1] + 2600.0], 'at_agl': [gx - SEAT[0], 20.0, gz - SEAT[1]]})
    # a lake's shore: a west water of 0.3 to 2 km2
    fam = {}
    for L in idx['lakes']:
        if str(L['id']).startswith('gxw.'):
            fam.setdefault('.'.join(L['id'].split('.')[:3]), []).append(L)
    size = {k: sum((L['box'][2] - L['box'][0]) * (L['box'][3] - L['box'][1]) for L in v) for k, v in fam.items()}
    for q, k in enumerate(sorted((k for k in fam if 3e5 < size[k] < 2e6), key=lambda k: -size[k])[:1] + [max(size, key=size.get)]):
        b = np.array([L['box'] for L in fam[k]])
        x0, z0, x1, z1 = b[:, 0].min(), b[:, 1].min(), b[:, 2].max(), b[:, 3].max()
        cx, cz, r = (x0 + x1) / 2, (z0 + z1) / 2, min(max(x1 - x0, z1 - z0), 3000.0)
        print('lake view %d: %s, %.2f km2' % (q + 1, k, size[k] / 1e6))
        jobs.append({'out': '%s/lake_%d.png' % (out, q + 1), 'hour': HOUR, 'wait': 120,
                     'eye_agl': [cx - SEAT[0], r * 0.55, cz + r * 0.8 - SEAT[1]], 'at_agl': [cx - SEAT[0], 0.0, cz - SEAT[1]]})
    # the far land from Firebliss's west tiles
    x, z = -334000.0, -100000.0
    jobs.append({'out': out + '/far_west.png', 'hour': HOUR, 'wait': 120,
                 'eye_agl': [x + 9000.0 - SEAT[0], 1200.0, z - SEAT[1]], 'at_agl': [x - 6000.0 - SEAT[0], 0.0, z - SEAT[1]]})
    only = [a[7:].split(',') for a in argv if a.startswith('--only=')]
    if only:
        jobs = [j for j in jobs if any(o in j['out'].rsplit('/', 1)[1] for o in only[0])]
    with open(out + '/jobs.json', 'w', encoding='utf-8', newline='\n') as f:
        json.dump(jobs, f, indent=1)
    print('wrote %s/jobs.json: %d shots' % (out, len(jobs)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
