#!/usr/bin/env python3
"""Upsprings' site ground, baked once as data for the village's records (node) and Godot (settlements/upsprings/PLAN.md
section 4).

    python settlements/upsprings/tools/bake_ground.py            # write godot/data/upsprings/ground.json and the grids
    python settlements/upsprings/tools/bake_ground.py --check    # bake again and fail if the written files differ

THE SITE: the pin (supspring1, px 1280,1106) is on a 65 m/km fan below the Stalker Range's spring line, so the bake picks the
fan's gentlest bench within 3 km (candidates on a 250 m lattice, the relief over a 220 m radius the score, plus 20 m a km
from the pin: on a uniform fan the pin holds). The frame: metres east (x) and south (z) of that bench's centre, where the muster yard's gate will stand; the
pin's offset is ground.json pin_m. Esper's grids and helpers (settlements/esper/tools/bake_ground.py, imported).
What makes the ground: the model bicubic with seeded relief; THE BENCH: the village's and the yard's ground eased within 240 m
(feathered 160 m) onto a plane through the datum graded at 40 % of the fan's slope (the fan cut and filled by about 9 m, not
15, and the lanes fall gently down it); THE SPRING: the spring head 20 m up the fan past the bench's edge (260 m from its centre) from
the bench's centre (the fan's uphill direction), its pool a basin 1.4 m deep, its RUNNEL a channel 1.2 m wide and 0.5 m
deep falling down the fan past the bench's side (its water falls every point; the check holds it); THE ROADS: the valley
road from the yard's gate down the fan (through the village) toward Yuni, the range road up it toward the Stalker Gate (least-cost tracks on the mid grid).
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey  # noqa: E402
import bake_ground as EB  # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'upsprings')
PIN = (1280.0, 1106.0)
M = 2000.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
SEED = 20261225
BENCH = dict(r=240.0, feather=160.0)
SPRING = dict(up=60.0, pool_r=9.0, pool_d=1.4, runnel_w=1.2, runnel_d=0.5)


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


class Ground:
    def __init__(self):
        self.E = site_survey.load()['E']
        best = None
        for j in range(-12, 13):
            for i in range(-12, 13):
                c = (i * 250.0, j * 250.0)
                if math.hypot(*c) > 3000:
                    continue
                a = np.linspace(0, 2 * math.pi, 13)[:-1]
                X = np.concatenate([[c[0]], c[0] + 220 * np.cos(a), c[0] + 110 * np.cos(a)])
                Z = np.concatenate([[c[1]], c[1] + 220 * np.sin(a), c[1] + 110 * np.sin(a)])
                h = EB.bicubic(self.E, PIN[0] + X / M, PIN[1] + Z / M)
                score = float(h.max() - h.min()) + 20.0 * math.hypot(*c) / 1000.0   # 20 m of relief a km: the fan is uniform, so the pin holds
                if best is None or score < best[0]:
                    best = (score, c)
        c = best[1]
        self.px = (PIN[0] + c[0] / M, PIN[1] + c[1] / M)
        self.pin_m = (-c[0], -c[1])
        self.datum = float(self.base(np.array([0.0]), np.array([0.0]))[0])
        # the fan's uphill: the model's gradient at the bench, over 400 m
        e = 400.0
        gx = float(self.base(np.array([e]), np.array([0.0]))[0] - self.base(np.array([-e]), np.array([0.0]))[0])
        gz = float(self.base(np.array([0.0]), np.array([e]))[0] - self.base(np.array([0.0]), np.array([-e]))[0])
        g = math.hypot(gx, gz) or 1.0
        self.up = (gx / g, gz / g)
        self.fan = g / (2 * e)
        sx, sz = self.up[0] * (BENCH['r'] + SPRING['up'] - 40.0), self.up[1] * (BENCH['r'] + SPRING['up'] - 40.0)
        self.spring = (sx, sz)
        # the runnel: from the pool down the fan, passing the bench's side (offset 200 m across the fall), 1.4 km long
        ax, az = -self.up[1], self.up[0]
        pts = []
        for k in range(0, 36):
            t = k * 40.0
            side = 200.0 * EB.smoothstep(0.0, 300.0, t) * (1 - EB.smoothstep(900.0, 1400.0, t))
            x = sx - self.up[0] * t + ax * side
            z = sz - self.up[1] * t + az * side
            pts.append([x, z])
        P = np.array(pts)
        natural = self.natural(P[:, 0], P[:, 1])
        w = np.array([self.bench_w(np.array([p[0]]), np.array([p[1]]))[0] for p in pts])
        y = natural * (1 - w) + self.bench_y(P[:, 0], P[:, 1]) * w - SPRING['runnel_d'] * 0.4
        # the spring's level from the ground as the bench's feather leaves it (not the natural fan: the first shots showed the
        # pool 15 m in the air where the feather had lowered the ground)
        x0, z0 = np.array([sx]), np.array([sz])
        w0 = float(self.bench_w(x0, z0)[0])
        y[0] = float(self.natural(x0, z0)[0]) * (1 - w0) + float(self.bench_y(x0, z0)[0]) * w0 - 0.6
        y = np.minimum.accumulate(y - np.arange(len(y)) * 0.02)
        self.runnel = np.column_stack([P, y])

    def base(self, X, Z):
        return EB.bicubic(self.E, self.px[0] + X / M, self.px[1] + Z / M)

    def natural(self, X, Z):
        return self.base(X, Z) + 2.0 * (EB.vnoise(X / 220.0, Z / 220.0, SEED) - .5) + 0.6 * (EB.vnoise(X / 45.0, Z / 45.0, SEED + 1) - .5)

    def bench_y(self, X, Z):
        return self.datum + 0.4 * self.fan * (X * self.up[0] + Z * self.up[1])

    def bench_w(self, X, Z):
        return 1 - EB.smoothstep(BENCH['r'], BENCH['r'] + BENCH['feather'], np.hypot(X, Z))

    def height(self, X, Z):
        h = self.natural(X, Z)
        w = self.bench_w(X, Z)
        h = h * (1 - w) + (self.bench_y(X, Z) + 0.3 * (EB.vnoise(X / 60.0, Z / 60.0, SEED + 2) - .5)) * w
        dl, ly = EB.poly_field(X, Z, self.runnel[:, :2], self.runnel[:, 2])
        hw = SPRING['runnel_w'] / 2
        bed = ly - SPRING['runnel_d']
        h = np.where(dl < hw + 2.0, np.minimum(h, bed + (ly + 0.2 - bed) * np.clip((dl - hw + 0.5) / 2.5, 0, 1)), h)
        ds = np.hypot(X - self.spring[0], Z - self.spring[1])
        sy = self.runnel[0, 2]
        pool = sy - SPRING['pool_d'] * (1 - (ds / SPRING['pool_r']) ** 2)
        h = np.where(ds < SPRING['pool_r'] + 4.0, np.minimum(h, np.where(ds < SPRING['pool_r'], pool, sy + 0.3 * (ds - SPRING['pool_r']))), h)
        return h


def bake():
    G = Ground()
    _, MX, MZ = grid(MID)
    MH = G.height(MX, MZ)
    far = lambda d: (float(np.clip(d[0] * 9000, -9000, 9000)), float(np.clip(d[1] * 9000, -9000, 9000)))
    tracks = {'valley': EB.track(G, (-G.up[0] * 40.0, -G.up[1] * 40.0), far((-G.up[0], -G.up[1])), MID, MH),
              'range': EB.track(G, (G.up[0] * 60.0 - G.up[1] * 160.0, G.up[1] * 60.0 + G.up[0] * 160.0), far((G.up[0], G.up[1])), MID, MH)}
    out = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        out[name] = (spec, n, G.height(X, Z).astype(np.float32))
    nspec, nn, NH = out['near']
    _, mn, MH = out['mid']
    pool_y = round(float(G.runnel[0, 2]), 2)
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'upsprings', 'from': 'settlements/upsprings/tools/bake_ground.py',
            'px': [round(G.px[0], 3), round(G.px[1], 3)], 'm_per_px': M, 'datum_m': round(G.datum, 2),
            'pin_px': list(PIN), 'pin_m': [round(G.pin_m[0], 1), round(G.pin_m[1], 1)], 'fan_up': [round(G.up[0], 4), round(G.up[1], 4)],
            'fan_slope': round(G.fan, 4),
            'frame': 'metres east (x) and south (z) of the bench\'s centre on the fan (px %.3f,%.3f); y metres above sea level; Godot -Z is north' % G.px,
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2)},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': MID['cell'], 'half': MID['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2)},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            'bench': dict(BENCH, grade=round(0.4 * G.fan, 5)), 'spring': dict(SPRING, x=round(G.spring[0], 2), z=round(G.spring[1], 2), y=pool_y),
            'runnel': [[round(float(p[0]), 1), round(float(p[1]), 1), round(float(p[2]), 3)] for p in G.runnel],
            'streams_lines': [{'id': 'runnel', 'name': 'the spring\'s runnel', 'w': SPRING['runnel_w'], 'lift': 0.0, 'bed_y': True, 'q_m3s': 0.08,
                               'pts': [[round(float(p[0]), 1), round(float(p[1]), 1), round(float(p[2]) - SPRING['runnel_d'] * 0.5, 3)] for p in G.runnel]}],
            'tracks': tracks}
    return meta, NH, MH, G


def checks(meta, NH, MH, G):
    bad = []
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    D = meta['datum_m']
    h = lambda x, z: float(G.height(np.array([float(x)]), np.array([float(z)]))[0])
    for p in [(0, 0), (180, 0), (-180, 0), (0, 180), (0, -180)]:
        want = float(G.bench_y(np.array([float(p[0])]), np.array([float(p[1])]))[0])
        if abs(h(*p) - want) > 0.8:
            bad.append('the bench at %s is %.1f m off its graded plane' % (str(p), h(*p) - want))
    ys = [p[2] for p in meta['runnel']]
    if any(b >= a for a, b in zip(ys, ys[1:])):
        bad.append('the runnel does not fall every point')
    if math.hypot(meta['spring']['x'], meta['spring']['z']) > 450:
        bad.append('the spring is %.0f m from the bench' % math.hypot(meta['spring']['x'], meta['spring']['z']))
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
    print('wrote godot/data/upsprings: px %.2f,%.2f (the pin %.0f,%.0f m off); datum %.1f m; fan %.1f %% up %s; spring %.0f,%.0f at %.1f m; near %.0f..%.0f; tracks %s' % (
        meta['px'][0], meta['px'][1], meta['pin_m'][0], meta['pin_m'][1], meta['datum_m'], meta['fan_slope'] * 100, meta['fan_up'],
        meta['spring']['x'], meta['spring']['z'], meta['spring']['y'], meta['near']['min'], meta['near']['max'],
        ', '.join('%s %d' % (k, len(v)) for k, v in meta['tracks'].items())))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
