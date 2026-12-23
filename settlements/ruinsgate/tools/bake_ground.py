#!/usr/bin/env python3
"""Ruinsgate's site ground, baked once as data for the site's records (node) and Godot (settlements/ruinsgate/PLAN.md section 5).

    python settlements/ruinsgate/tools/bake_ground.py            # write godot/data/ruinsgate/ground.json and the grids
    python settlements/ruinsgate/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: the map's axes (x east, z south), metres from the severed Arckibuz's centre at scale model px 970,1186 (Parabola's pin,
`scyeauyek7`); y up in metres above sea level. Esper's grids and helpers (settlements/esper/tools/bake_ground.py, imported):
  near  4 m cells, +-2,400 m  (1201 x 1201): the bench, the pit, the cisterns, the divers' camp, the highway's start
  mid  32 m cells, +-9,600 m  (601 x 601):   the SE outer wall's north flank and the roads E and ENE
The far land is the region's own godot/data/catch-bowl/height.png (2 km samples).

What makes the ground (each step a plain function of x, z):
  1. the scale model's heights, bicubic through its 2 km cells: the flank falling north at ~181 m/km; seeded relief;
  2. THE BENCH (the blueprint's `bench`, PLAN-BLUEPRINTS.md section 7): a level terrace 700 x 520 m (rounded corners; x -280..+420: the arcology's 480 m and the divers' camp east of it) at the
     datum (the level at which the cut's spoil makes the fill, found by bisection near the model's height at the pin), cut into the flank: uphill (south) the cut face rises at 2:1 (rock) to meet the
     slope, downhill (north) the fill falls at 1:1.5 to its toe; the cut and the fill are measured and must balance within
     10 % (the spoil of the cut is the fill);
  3. THE PIT: Arckibuz's ground (8aw0-arckibuz-plan.js groundAt's levels), its rim (28 m in the kit's frame) on the datum;
     0.15 m under the kit's own ground. The rain lake (ground.json lake) fills it wall to wall, its four rock-cut cliffs the
     banks: 1.2 m over the moat shelf, 3 m over the pod floor (Parabola's 6 m of held rain is in the silted moat's depth too);
  4. THE CISTERN TERRACES: on the flank above the cut, x -220..+60, the slope stepped into shelves 6 m high (the water
     board's catchments: terraced, the covered tanks at each shelf's foot);
  5. THE ROADS: least-cost tracks on the mid grid from the bench's east end: the Trans-Bowl highway ENE toward Eidolon
     (bearing 63), the Izani road E toward Mantis (bearing 90).
Read-only on the model; numpy only.
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey  # noqa: E402
import bake_ground as EB  # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'ruinsgate')
PX, PY = 970.0, 1186.0
M = 2000.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
SEED = 20261223

BENCH = dict(x0=-280.0, x1=420.0, hz=260.0, r=60.0, cut=2.0, fill=1.0 / 1.5)
AK = dict(PIT_Y=0.2, MOAT_Y=2.0, RIM_Y=28.0, PIT_HALF=114.0, POD_HX=84.0, POD_HZ=78.0)
LAKE = dict(over_moat=1.2)           # the rain lake fills the pit wall to wall: 1.2 m over the moat shelf, 3 m over the pod
CISTERNS = dict(x0=-220.0, x1=60.0, step=6.0, from_cut=14.0, to=200.0)
# the roads' far ends, in metres from the pin (north -z): the highway toward Eidolon (bearing 63), the Izani road E (90)
FAR = {'highway': (9000.0 * math.sin(math.radians(63)), -9000.0 * math.cos(math.radians(63))), 'izani': (9000.0, 0.0)}
START = {'highway': (BENCH['x1'], -120.0), 'izani': (BENCH['x1'], 60.0)}


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


def ak_ground(X, Z):
    ax, az = np.abs(X), np.abs(Z)
    pit = (ax < AK['PIT_HALF']) & (az < AK['PIT_HALF'])
    pod = (ax <= AK['POD_HX'] + 2) & (az <= AK['POD_HZ'] + 2)
    piers = ((X < -AK['POD_HX']) & (np.abs(Z) < 11)) | ((Z > AK['POD_HZ']) & (np.abs(X - 6) < 11)) | ((X > AK['POD_HX']) & (np.abs(Z) < 12))
    h = np.full(np.shape(X), np.nan)
    return np.where(pit, np.where(pod | piers, AK['PIT_Y'], AK['MOAT_Y']), h)


def bench_out(X, Z):
    """metres outside the bench's rounded rectangle (<= 0 inside)"""
    cx, hx = (BENCH['x0'] + BENCH['x1']) / 2, (BENCH['x1'] - BENCH['x0']) / 2
    qx = np.abs(X - cx) - (hx - BENCH['r'])
    qz = np.abs(Z) - (BENCH['hz'] - BENCH['r'])
    return np.hypot(np.maximum(qx, 0), np.maximum(qz, 0)) + np.minimum(np.maximum(qx, qz), 0) - BENCH['r']


class Ground:
    def __init__(self):
        S = site_survey.load()
        self.E = S['E']
        self.pin = float(self.base(np.array([0.0]), np.array([0.0]))[0])
        # the datum where the cut fills the fill (bisection on the offset from the model's height at the pin; whole decimetres)
        lo, hi = -25.0, 25.0
        for _ in range(24):
            self.datum = self.pin + (lo + hi) / 2
            c, f = self.earthworks()
            lo, hi = (lo, (lo + hi) / 2) if f > c else ((lo + hi) / 2, hi)
        self.datum = round(self.pin + (lo + hi) / 2, 1)

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    def natural(self, X, Z):
        h = self.base(X, Z)
        return h + 3.0 * (EB.vnoise(X / 260.0, Z / 260.0, SEED) - .5) + 0.8 * (EB.vnoise(X / 45.0, Z / 45.0, SEED + 1) - .5)

    def terraced(self, X, Z, h):
        """the cistern shelves: on the flank above the cut, the slope stepped 6 m a shelf (a smooth riser)"""
        C = CISTERNS
        inx = EB.smoothstep(C['x0'] - 20, C['x0'], X) * (1 - EB.smoothstep(C['x1'], C['x1'] + 20, X))
        d = bench_out(X, Z)
        inz = (Z > 0) & (d > C['from_cut']) & (d < C['to'])
        s = C['step']
        q = (h - self.datum) / s
        f = q - np.floor(q)
        step = (np.floor(q) + EB.smoothstep(0.8, 1.0, f)) * s + self.datum
        return np.where(inz, h * (1 - inx) + step * inx, h)

    def shaped(self, X, Z):
        D = self.datum
        h = self.natural(X, Z)
        d = np.maximum(bench_out(X, Z), 0.0)
        cut = np.minimum(h, D + d * BENCH['cut'])
        fill = np.maximum(h, D - d * BENCH['fill'])
        h2 = np.where(h > D, cut, fill)
        h2 = self.terraced(X, Z, h2)
        return h2, h

    def height(self, X, Z):
        h, _ = self.shaped(X, Z)
        ak = ak_ground(X, Z)
        return np.where(np.isnan(ak), h, self.datum - AK['RIM_Y'] + np.nan_to_num(ak) - 0.15)

    def earthworks(self):
        """the bench's cut and fill (m3, the pit left out: the pit is the Ancients' own), on a 2 m grid over the works"""
        a = np.arange(BENCH['x0'] - 160, BENCH['x1'] + 161, 2.0)
        b = np.arange(-BENCH['hz'] - 260, BENCH['hz'] + 261, 2.0)
        X, Z = np.meshgrid(a, b)
        D = self.datum
        h = self.natural(X, Z)
        d = np.maximum(bench_out(X, Z), 0.0)
        new = np.where(h > D, np.minimum(h, D + d * BENCH['cut']), np.maximum(h, D - d * BENCH['fill']))
        dv = (new - h) * 4.0
        return float(-dv[dv < 0].sum()), float(dv[dv > 0].sum())


def bake():
    G = Ground()
    D = G.datum
    _, MX, MZ = grid(MID)
    MH = G.height(MX, MZ)
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    tracks = {}
    for k, g in START.items():
        tracks[k] = [[g[0], g[1], at(*g)]] + EB.track(G, (g[0] + 60.0, g[1]), FAR[k], MID, MH)
    out = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        out[name] = (spec, n, G.height(X, Z).astype(np.float32))
    nspec, nn, NH = out['near']
    _, mn, MH = out['mid']
    cut, fill = G.earthworks()
    pit_y = D - AK['RIM_Y'] + AK['PIT_Y']
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'ruinsgate', 'from': 'settlements/ruinsgate/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'yaw_deg': 0.0, 'datum_m': round(D, 2), 'pin_m': round(G.pin, 2),
            'frame': 'metres east (x) and south (z) of the severed Arckibuz\'s centre at px %.1f,%.1f; y metres above sea level; Godot -Z is north' % (PX, PY),
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2)},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': MID['cell'], 'half': MID['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2)},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            'bench': dict(BENCH, cut_m3=round(cut), fill_m3=round(fill)),
            'arcology': {'glb': 'res://data/catch-bowl/arcologies/arckibuz.glb', 'd': 2, 'origin_y': round(D - AK['RIM_Y'], 2),
                         'rim_y': round(D, 2), 'pit_y': round(pit_y - 0.15, 2), 'moat_y': round(D - AK['RIM_Y'] + AK['MOAT_Y'] - 0.15, 2),
                         'pit_half': AK['PIT_HALF']},
            'lake': {'half': AK['PIT_HALF'], 'y': round(D - AK['RIM_Y'] + AK['MOAT_Y'] - 0.15 + LAKE['over_moat'], 2),
                     'note': 'the rain lake: the blown pit flooded wall to wall, its four cliffs the banks: over the moat shelf by %g m, '
                             'over the pod floor by %g m' % (LAKE['over_moat'], LAKE['over_moat'] + AK['MOAT_Y'] - AK['PIT_Y'])},
            'cisterns': CISTERNS,
            'muster': {'px': [976.0, 1177.0], 'note': '18 km NNE at -662 m (the blueprint\'s proposal): a core/camp halt, Ruinsgate\'s second cluster; off these grids'},
            'tracks': tracks}
    return meta, NH, MH, G


def checks(meta, NH, MH, G):
    bad = []
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    D = meta['datum_m']
    h = lambda x, z: float(G.height(np.array([float(x)]), np.array([float(z)]))[0])
    for p in [(-240, -220), (380, -220), (-240, 220), (380, 220), (-200, 0), (340, 0), (0, -200), (0, 200)]:
        if abs(h(*p) - D) > 0.8:
            bad.append('the bench at %s is %.1f m off the datum' % (str(p), h(*p) - D))
    if abs(h(0, 0) - meta['arcology']['pit_y']) > 0.01:
        bad.append('the pit floor is %.2f, not %.2f' % (h(0, 0), meta['arcology']['pit_y']))
    c, f = meta['bench']['cut_m3'], meta['bench']['fill_m3']
    if abs(c - f) > 0.10 * max(c, f):
        bad.append('the cut (%d m3) and the fill (%d m3) do not balance within 10 %%' % (c, f))
    if not (h(0, BENCH['hz'] + 40) > D + 20):
        bad.append('no cut face south of the bench (%.1f)' % h(0, BENCH['hz'] + 40))
    if not (h(0, -BENCH['hz'] - 40) < D - 10):
        bad.append('no fill falling north of the bench (%.1f)' % h(0, -BENCH['hz'] - 40))
    return bad


def main(argv):
    meta, NH, MH, G = bake()
    bad = checks(meta, NH, MH, G)
    for b in bad:
        print('FAIL ' + b)
    blob = {'near.bin': NH.astype('<f4').tobytes(), 'mid.bin': MH.astype('<f4').tobytes(),
            'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)
    os.makedirs(OUT, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    print('wrote godot/data/ruinsgate: near %.0f..%.0f m, mid %.0f..%.0f m; datum %.1f m, pit %.1f m, lake %.1f m; cut %d m3, fill %d m3; tracks %s' % (
        meta['near']['min'], meta['near']['max'], meta['mid']['min'], meta['mid']['max'], meta['datum_m'], meta['arcology']['pit_y'],
        meta['lake']['y'], meta['bench']['cut_m3'], meta['bench']['fill_m3'], ', '.join('%s %d' % (k, len(v)) for k, v in meta['tracks'].items())))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
