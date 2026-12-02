#!/usr/bin/env python3
"""Mantis's site ground, baked once as data for core/city and core/hamlet (node) and Godot (settlements/mantis/PLAN.md, M0).

    python settlements/mantis/tools/bake_ground.py            # write godot/data/mantis/ground.json and the grids
    python settlements/mantis/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: metres east (x) and south (z) of THE TOWN'S DATUM, scale model px 1112.425,1164 (1,150 m west of the pin, px
1113,1164: the pin is a 2 km cell's marker, and the town stands between it and its lake; the souq is at 90, 60), y up in metres above sea level. Esper's
grids and helpers (settlements/esper/tools/bake_ground.py, imported, not copied):
  near  4 m cells, +-2,400 m  (1201 x 1201): the town, the strand and the lake's edge, the gardens, the gates' roads
  mid  32 m cells, +-9,600 m  (601 x 601):   the highways' meeting, the slopes, the incense village and its groves
The far land is the region's own godot/data/catch-bowl/height.png (2 km samples).

What makes the ground (each step a plain function of x, z; no draw order):
  1. the scale model's heights, bicubic through its 2 km cells (Esper's `bicubic`);
  2. seeded relief (Esper's `vnoise`), eased under the town (a town levels its own streets), on the strand and under the
     incense village's pad, so the 32 m grid holds the village's ground exactly;
  3. THE LAKE: the model's fresh lake at -1,071 m. The shore is where the ground meets that level (a level set, not the
     model's 2 km mask), rolled into bays and points by a seeded field; the bed is cut 3 m under it so the water's edge is clean;
  4. THE SPRINGS at the terrace's foot north and south of the town: a pool each and a rill running down to the lake;
  5. THE WET FIELD (0..255): the strand and the reed shore, the springs and their rills (the ground shader and the flora read it);
  6. THE ROADS: Yuni's highway and the Izani highways from the model's own net51 lines; the gates' roads out to them and the
     incense village's lane, least-cost on the mid grid (Esper's `track`).
Read-only on the model; numpy and PIL only.
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey  # noqa: E402  (the model's loader)
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, vnoise, smoothstep, track)

OUT = os.path.join(ROOT, 'godot', 'data', 'mantis')
PIN_PX = (1113.0, 1164.0)
PIN_X = 1150.0                    # the pin stands this far east of the datum
M = 2000.0
PX, PY = PIN_PX[0] - PIN_X / M, PIN_PX[1]
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
LAKE = -1071.0                    # the fresh lake's level (basins.json kind `lake`; the model's WLEV there)
SEED = 20261201

# THE TOWN'S ZONE (the wall's line), the same formula as settlements/mantis/src/40-mn-town.js ZONE; the node test holds the
# two together (ground.json `gates` against the layout's gates)
ZONE = dict(cx=90.0, cz=60.0, rx=730.0, rzn=330.0, rzs=470.0, n=96)
GATES = (('caravan', -0.16), ('izani', 0.82), ('lake', math.pi), ('north', -1.42))
# RESINMONGER ESTATES (settlements/mantis/PLAN.md section 6): the estate village 7.8 km south-east of the souq on the dry
# slope over the Izani highway, and its upper hamlet 1 km further up among the groves
VILLAGE = (5550.0, 5600.0, 300.0)
UPPER = (6480.0, 5230.0, 180.0)
SPRINGS = ((-520.0, -430.0), (-380.0, -540.0), (-560.0, 580.0), (-400.0, 660.0))


def zone_pts():
    Z = ZONE
    out = []
    for i in range(Z['n']):
        a = i / Z['n'] * 2 * math.pi
        w = 1 + .045 * math.sin(3 * a + .7) + .03 * math.cos(5 * a + 1.9)
        rz = Z['rzn'] if math.sin(a) < 0 else Z['rzs']
        out.append((Z['cx'] + Z['rx'] * w * math.cos(a), Z['cz'] + rz * w * math.sin(a)))
    return out


def on_wall(ang):
    """the middle of the wall's run nearest that bearing from the zone's centre (40-mn-town.js onWall)"""
    P = zone_pts()
    best, bd = None, 1e9
    for i in range(len(P)):
        p, q = P[i], P[(i + 1) % len(P)]
        m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
        pa = math.atan2(m[1] - ZONE['cz'], m[0] - ZONE['cx'])
        d = abs(math.atan2(math.sin(pa - ang), math.cos(pa - ang)))
        if d < bd:
            bd, best = d, m
    return best


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


def seg_d(X, Z, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    l2 = dx * dx + dz * dz or 1e-9
    t = np.clip(((X - a[0]) * dx + (Z - a[1]) * dz) / l2, 0, 1)
    return np.hypot(X - a[0] - t * dx, Z - a[1] - t * dz)


class Ground:
    def __init__(self):
        S = site_survey.load()
        self.S = S
        self.E = S['E']

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    def town_w(self, X, Z):
        """1 inside the zone, falling to 0 a fifth of its radius outside"""
        zc = ZONE
        rz = np.where(Z < zc['cz'], zc['rzn'], zc['rzs'])
        r = np.hypot((X - zc['cx']) / zc['rx'], (Z - zc['cz']) / rz)
        return 1 - EB.smoothstep(0.95, 1.2, r)

    def village_w(self, X, Z):
        w = np.zeros(np.shape(X))
        for v in (VILLAGE, UPPER):
            d = np.hypot(X - v[0], Z - v[1])
            w = np.maximum(w, 1 - EB.smoothstep(v[2] * 0.75, v[2] * 1.25, d))
        return w

    def springs(self, X, Z, b):
        """(pool, rill) weights: a pool 7 m across at each spring and a rill 2 m wide due west (downhill) to the lake"""
        pool = np.zeros(X.shape)
        rill = np.zeros(X.shape)
        for sx, sz in SPRINGS:
            pool = np.maximum(pool, 1 - EB.smoothstep(4.0, 9.0, np.hypot(X - sx, Z - sz)))
            d = seg_d(X, Z, (sx, sz), (sx - 700.0, sz + 40.0))
            rill = np.maximum(rill, (1 - EB.smoothstep(1.0, 3.0, d)) * (b > LAKE - 1.0))
        return pool, rill

    def height(self, X, Z):
        b = self.base(X, Z)
        n = 4.0 * (EB.vnoise(X / 220.0, Z / 220.0, SEED) - .5) + 1.2 * (EB.vnoise(X / 45.0, Z / 45.0, SEED + 1) - .5)
        strand = EB.smoothstep(LAKE + 1.0, LAKE + 9.0, b)          # the shore is smooth: silt and reed
        k = strand * (1 - 0.8 * self.town_w(X, Z)) * (1 - self.village_w(X, Z))
        h = b + n * k
        # THE SHORE'S LINE: the model's contour is ruled straight through its 2 km cells, so the ground within 16 m of the lake's
        # level is rolled by a 380 m and a 90 m field (bays and points some 50 m deep on this slope), but not under the town
        sh = 3.2 * (EB.vnoise(X / 380.0, Z / 380.0, SEED + 5) - .5) + 1.2 * (EB.vnoise(X / 90.0, Z / 90.0, SEED + 6) - .5)
        h = h + sh * (1 - EB.smoothstep(6.0, 16.0, np.abs(b - LAKE))) * (1 - self.town_w(X, Z))
        pool, rill = self.springs(X, Z, b)
        h = h - 0.7 * pool - 0.35 * rill
        below = np.clip((LAKE + 0.5 - h) / 3.0, 0, 1)             # the bed: 3 m under the level a few metres out
        return h - 3.0 * below

    def wet(self, X, Z):
        b = self.base(X, Z)
        shore = 1 - EB.smoothstep(LAKE + 1.5, LAKE + 7.0, b)
        pool, rill = self.springs(X, Z, b)
        halo = np.zeros(X.shape)
        for sx, sz in SPRINGS:
            halo = np.maximum(halo, 0.7 * (1 - EB.smoothstep(10.0, 46.0, np.hypot(X - sx, Z - sz))))
            halo = np.maximum(halo, 0.55 * (1 - EB.smoothstep(3.0, 16.0, seg_d(X, Z, (sx, sz), (sx - 700.0, sz + 40.0)))))
        return np.clip(np.maximum(np.maximum(shore, halo), np.maximum(pool, rill)), 0, 1)


def lake_rect(S):
    """the fresh lake's box in the frame: the model's cells at its level joined to the cell west of the pin"""
    W = S['WHAS'] & np.isclose(np.nan_to_num(S['WLEV'], nan=0.0), LAKE, atol=2.0)
    seen = np.zeros(W.shape, bool)
    stack = [(int(PIN_PX[1]), int(PIN_PX[0]) - 1)]
    while stack:
        j, i = stack.pop()
        if j < 0 or i < 0 or j >= W.shape[0] or i >= W.shape[1] or seen[j, i] or not W[j, i]:
            continue
        seen[j, i] = True
        stack += [(j + 1, i), (j - 1, i), (j, i + 1), (j, i - 1)]
    js, is_ = np.nonzero(seen)
    return [float((is_.min() - 0.5 - PX) * M), float((js.min() - 0.5 - PY) * M), float((is_.max() + 0.5 - PX) * M), float((js.max() + 0.5 - PY) * M)], int(seen.sum())


def bake():
    G = Ground()
    out = {}
    wets = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        out[name] = (spec, n, G.height(X, Z).astype(np.float32))
        wets[name] = np.clip(G.wet(X, Z) * 255, 0, 255).astype(np.uint8)
    nspec, nn, NH = out['near']
    mspec, mn, MH = out['mid']
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    gates = {k: on_wall(a) for k, a in GATES}
    cx, cz = ZONE['cx'], ZONE['cz']
    out_of = lambda g, d: (g[0] + (g[0] - cx) / math.hypot(g[0] - cx, g[1] - cz) * d, g[1] + (g[1] - cz) / math.hypot(g[0] - cx, g[1] - cz) * d)
    # the model's highways in the frame (net51): Yuni's from the east, the Izani three leaving south together
    hw = {}
    for R in G.S['net']['routes']:
        if R.get('id') in ('yuni.mantis', 'izani.mantis-bowl', 'izani.0.6'):
            pts = [[round((p[0] - PX) * M, 1), round((p[1] - PY) * M, 1)] for p in (R.get('px') or [])]
            hw[R['id']] = [p for p in pts if abs(p[0]) < 30000 and abs(p[1]) < 30000 and p[0] > 1500]
    junction = (PIN_X + 2000.0, 0.0)                                  # where the four meet, 2 km east of the pin
    izani_at = (PIN_X + 2000.0, 4000.0)                               # the Izani line's next point south
    lane_at = (PIN_X + 2000.0, 5200.0)                                # where the village's lane comes down to the Izani highway
    g_car, g_izn, g_nor = gates['caravan'], gates['izani'], gates['north']
    tracks = {
        'caravan': [[round(g_car[0], 1), round(g_car[1], 1), at(*g_car)]] + EB.track(G, out_of(g_car, 40.0), junction, mspec, MH),
        'izani': [[round(g_izn[0], 1), round(g_izn[1], 1), at(*g_izn)]] + EB.track(G, out_of(g_izn, 40.0), izani_at, mspec, MH),
        'izani_south': EB.track(G, izani_at, (PIN_X + 2000.0, 8000.0), mspec, MH),
        'village': EB.track(G, lane_at, (VILLAGE[0] - 150.0, VILLAGE[1] - 20.0), mspec, MH),
        'estate_upper': EB.track(G, (VILLAGE[0] + 150.0, VILLAGE[1] - 40.0), (UPPER[0] - 90.0, UPPER[1] + 20.0), mspec, MH),
        'north': [[round(g_nor[0], 1), round(g_nor[1], 1), at(*g_nor)]] + EB.track(G, out_of(g_nor, 40.0), (40.0, -1500.0), nspec, NH)}
    rect, cells = lake_rect(G.S)
    # the shore along the datum's row: where the ground meets the lake's level
    xs = np.arange(-2400.0, 0.0, 4.0)
    hs = G.height(xs, np.zeros_like(xs))
    shore_x = float(xs[np.argmax(hs > LAKE)])
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'mantis', 'from': 'settlements/mantis/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'datum_m': at(0.0, 0.0),
            'frame': 'metres east (x) and south (z) of the town datum (px %.3f,%g: 1,150 m west of the pin); y metres above sea level; Godot -Z is north' % (PX, PY),
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2), 'wet': 'near_wet.bin'},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': mspec['cell'], 'half': mspec['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2), 'wet': 'mid_wet.bin'},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            'lake': {'level_m': LAKE, 'name': 'the fresh lake', 'rect': rect, 'cells': cells, 'shore_x': round(shore_x, 1),
                     'note': 'the model\'s fresh lake; the shore is the ground\'s own level set, the bed cut 3 m under'},
            'pin': [PIN_X, 0.0],
            'zone': ZONE,
            'gates': {k: {'x': round(v[0], 2), 'z': round(v[1], 2), 'y': at(*v)} for k, v in gates.items()},
            'springs': [{'id': 'mn.spring.%d' % i, 'x': s[0], 'z': s[1], 'y': at(*s), 'rill': [[s[0], s[1]], [s[0] - 700.0, s[1] + 40.0]]} for i, s in enumerate(SPRINGS)],
            'junction': {'x': junction[0], 'z': junction[1], 'y': at(*junction)},
            'village': {'x': VILLAGE[0], 'z': VILLAGE[1], 'r': VILLAGE[2], 'y': at(VILLAGE[0], VILLAGE[1]), 'lane_at': [lane_at[0], lane_at[1]],
                        'upper': {'x': UPPER[0], 'z': UPPER[1], 'r': UPPER[2], 'y': at(UPPER[0], UPPER[1])}},
            'highways': hw,
            'tracks': tracks}
    return meta, NH, MH, wets, G


def checks(meta, NH, MH, G):
    bad = []
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    # the town stands over its lake: every wall point above the level, the datum 30 m or more over it
    zs = zone_pts()
    hz = G.height(np.array([p[0] for p in zs]), np.array([p[1] for p in zs]))
    if hz.min() < LAKE + 2.0:
        bad.append('the wall dips to %.1f m, within 2 m of the lake' % hz.min())
    if meta['datum_m'] < LAKE + 30:
        bad.append('the datum stands only %.1f m over the lake' % (meta['datum_m'] - LAKE))
    sx = meta['lake']['shore_x']
    if not (-1100 < sx < -660):
        bad.append('the shore is at x %.0f on the souq\'s row, not on the strand west of the wall' % sx)
    # the slope under the town: a street can climb it (under 9 % along the souq's row)
    xs = np.arange(ZONE['cx'] - ZONE['rx'], ZONE['cx'] + ZONE['rx'], 40.0)
    hh = G.height(xs, np.full_like(xs, ZONE['cz']))
    gr = np.abs(np.diff(hh)) / 40.0
    if gr.max() > 0.09:
        bad.append('the town\'s row climbs at %.1f %%' % (gr.max() * 100))
    # each rill falls to the lake
    for s in meta['springs']:
        a, b = s['rill']
        t = np.linspace(0, 1, 60)
        hr = G.base(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
        if np.any(np.diff(hr) > 0.4):
            bad.append('%s\'s rill runs uphill' % s['id'])
    # the village's pad: gentle (under 6 %), dry, and the mid grid holds it (the grid against the function, under 0.4 m)
    v = meta['village']
    vx = np.array([v['x'] - 150, v['x'] + 150, v['x'], v['x']])
    vz = np.array([v['z'], v['z'], v['z'] - 150, v['z'] + 150])
    vh = G.height(vx, vz)
    if abs(vh[1] - vh[0]) / 300.0 > 0.06 or abs(vh[3] - vh[2]) / 300.0 > 0.06:
        bad.append('the village\'s pad is steeper than 6 %')
    if vh.min() < LAKE + 60:
        bad.append('the village is not on the dry slope')
    u = v['upper']
    uh = G.height(np.array([u['x'] - 100, u['x'] + 100, u['x'], u['x']]), np.array([u['z'], u['z'], u['z'] - 100, u['z'] + 100]))
    if abs(uh[1] - uh[0]) / 200.0 > 0.08 or abs(uh[3] - uh[2]) / 200.0 > 0.08:
        bad.append('the pad of the upper hamlet is steeper than 8 %')
    if u['y'] <= v['y']:
        bad.append('the upper hamlet is not above the village')
    s = meta['mid']
    fx, fz = (v['x'] + 37.0 + s['half']) / s['cell'], (v['z'] - 21.0 + s['half']) / s['cell']
    i, j = int(fx), int(fz)
    tx, tz = fx - i, fz - j
    bl = (MH[j, i] * (1 - tx) + MH[j, i + 1] * tx) * (1 - tz) + (MH[j + 1, i] * (1 - tx) + MH[j + 1, i + 1] * tx) * tz
    true = float(G.height(np.array([v['x'] + 37.0]), np.array([v['z'] - 21.0]))[0])
    if abs(bl - true) > 0.4:
        bad.append('the mid grid misses the village\'s ground by %.2f m' % abs(bl - true))
    return bad


def main(argv):
    meta, NH, MH, wets, G = bake()
    bad = checks(meta, NH, MH, G)
    for b in bad:
        print('FAIL ' + b)
    blob = {'near.bin': NH.astype('<f4').tobytes(), 'mid.bin': MH.astype('<f4').tobytes(),
            'near_wet.bin': wets['near'].tobytes(), 'mid_wet.bin': wets['mid'].tobytes(),
            'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)
    os.makedirs(OUT, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    print('wrote godot/data/mantis: near %dx%d (%.0f..%.0f m), mid %dx%d (%.0f..%.0f m); the datum %.1f m, the shore at x %.0f, the lake %d cells; '
          'the village %.1f m; tracks %s; highways %s' % (
              meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'], meta['mid']['n'], meta['mid']['n'],
              meta['mid']['min'], meta['mid']['max'], meta['datum_m'], meta['lake']['shore_x'], meta['lake']['cells'], meta['village']['y'],
              ', '.join('%s %d' % (k, len(v)) for k, v in meta['tracks'].items()), ', '.join('%s %d' % (k, len(v)) for k, v in meta['highways'].items())))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
