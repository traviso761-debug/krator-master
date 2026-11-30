#!/usr/bin/env python3
"""Esper's site ground, baked once as data for core/city (node) and Godot (settlements/esper/PLAN.md, stage E0).

    python settlements/esper/tools/bake_ground.py            # write godot/data/esper/ground.json, near.bin, mid.bin
    python settlements/esper/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: metres east (x) and south (z) of Esper's pin, scale model px 1037,1085 (edit 41), y up in metres above sea
level. Two grids of float32 heights, row-major, z rows from north to south, x columns from west to east:
  near  4 m cells, +-1,200 m  (601 x 601): the town, the leat's last reach, the river at the town
  mid  32 m cells, +-6,400 m  (401 x 401): the valley round it, the weir, the tracks out
The far land is the region's own godot/data/catch-bowl/height.png (2 km samples).

What makes the ground (each step a plain function of x, z; no draw order):
  1. the scale model's heights, bicubic (Catch-Rom) through its 2 km cells, so the pin reads its own 763 m;
  2. the Bruk cedra's valley and channel along its rivers.json line (r271), smoothed: a floor rising gently from the
     bed, a 16 m channel 2.5 m deep, its bed falling with the model's own bed heights;
  3. seeded relief (two octaves of value noise, ~6 m at 220 m and ~1.5 m at 45 m), damped on the valley floor;
  4. the leat: a contour channel from a weir on the river 5 km upstream (bed 805 m) to the town's tanks at about 772 m,
     traced where the ground stands at its falling water level, cut 1.2 m into a bench;
  5. the tracks: least-cost lines on the mid grid from the town's gates, north toward the Yuni road and down the valley.
Read-only on the model; numpy and PIL only.
"""
import heapq, json, math, os, struct, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
import survey  # noqa: E402  (the model's loader)

OUT = os.path.join(ROOT, 'godot', 'data', 'esper')
PX, PY = 1037.0, 1085.0          # the pin (scale model edit 41)
M = 2000.0                        # metres a model pixel
NEAR = dict(cell=4.0, half=1200.0)
MID = dict(cell=32.0, half=6400.0)
WEIR = (1034.6, 1083.7)           # the river's bed at 805 m, 5 km WNW (PLAN-BLUEPRINTS.md section 8)
TANK = (-185.0, -182.0)           # the tanks just outside the wall's north-west corner (local metres)
NORTH_GATE = (11.82, -216.24)        # the gates the tracks leave from (settlements/esper/src/40-es-town.js ZONE and GATES)
RIVER_GATE = (-125.73, 146.5)
SEED = 20261129


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


def bicubic(E, px, py):
    """Catmull-Rom through the model's cells at fractional pixel coords (arrays)"""
    x0 = np.floor(px).astype(int)
    y0 = np.floor(py).astype(int)
    tx = px - x0
    ty = py - y0

    def w(t):
        return [((-t + 2) * t - 1) * t / 2, (((3 * t - 5) * t) * t + 2) / 2, ((-3 * t + 4) * t + 1) * t / 2, (t - 1) * t * t / 2]
    wx = w(tx)
    wy = w(ty)
    out = np.zeros_like(px, dtype=np.float64)
    for j in range(4):
        row = np.zeros_like(out)
        for i in range(4):
            row += wx[i] * E[y0 - 1 + j, x0 - 1 + i]
        out += wy[j] * row
    return out


def vnoise(x, z, seed):
    """value noise on an integer lattice, smoothstep-blended; the lattice hashed from (ix, iz, seed)"""
    ix = np.floor(x).astype(np.int64)
    iz = np.floor(z).astype(np.int64)
    fx = x - ix
    fz = z - iz

    def h(a, b):
        v = (a * 374761393 + b * 668265263 + seed * 2147483647) & 0xFFFFFFFF
        v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
        return ((v ^ (v >> 16)) & 0xFFFFFF) / float(0xFFFFFF)
    sx = fx * fx * (3 - 2 * fx)
    sz = fz * fz * (3 - 2 * fz)
    a = h(ix, iz)
    b = h(ix + 1, iz)
    c = h(ix, iz + 1)
    d = h(ix + 1, iz + 1)
    return (a + (b - a) * sx) * (1 - sz) + (c + (d - c) * sx) * sz


def catmull(pts, n=8):
    """a smoothed polyline through pts (Catmull-Rom, n points a span)"""
    P = [pts[0]] + list(pts) + [pts[-1]]
    out = []
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = (np.array(P[k], float) for k in (i - 1, i, i + 1, i + 2))
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    out.append(np.array(pts[-1], float))
    return np.array(out)


def seg_dist(X, Z, A, B):
    """distance from every (X, Z) to segment AB, and the parameter t along it"""
    dx, dz = B[0] - A[0], B[1] - A[1]
    L2 = dx * dx + dz * dz or 1e-9
    t = np.clip(((X - A[0]) * dx + (Z - A[1]) * dz) / L2, 0, 1)
    return np.hypot(X - (A[0] + t * dx), Z - (A[1] + t * dz)), t


def poly_field(X, Z, line, vals):
    """nearest distance to a polyline, and the value interpolated at the nearest point"""
    best = np.full(X.shape, 1e12)
    val = np.zeros(X.shape)
    for i in range(len(line) - 1):
        d, t = seg_dist(X, Z, line[i], line[i + 1])
        m = d < best
        best[m] = d[m]
        val[m] = (vals[i] + (vals[i + 1] - vals[i]) * t)[m]
    return best, val


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


class Ground:
    def __init__(self):
        S = survey.load()
        self.E = S[1]
        rivers = json.load(open(os.path.join(survey.DATA, 'rivers.json'), encoding='utf-8'))
        r = {q['id']: q for q in rivers}['r271']
        pts = [((p[0] - PX) * M, (p[1] - PY) * M) for p in r['px']]
        beds = r['bed_m']
        sm = catmull(pts, 10)
        # the bed along the smoothed line: interpolate the model's bed heights by arc length, then force it to fall
        cum = np.concatenate([[0], np.cumsum(np.hypot(np.diff([p[0] for p in pts]), np.diff([p[1] for p in pts])))])
        scum = np.concatenate([[0], np.cumsum(np.hypot(np.diff(sm[:, 0]), np.diff(sm[:, 1])))])
        bed = np.interp(scum / scum[-1] * cum[-1], cum, beds)
        bed = np.minimum.accumulate(bed)
        self.river = sm
        self.river_bed = bed
        self.river_q = r.get('q_mouth_m3s')

    def base(self, X, Z):
        return bicubic(self.E, PX + X / M, PY + Z / M)

    def valley(self, X, Z, h):
        d, bed = poly_field(X, Z, self.river, self.river_bed)
        floor = bed + 2.6 + 0.045 * np.maximum(d - 9, 0)          # the valley floor rising gently from the banks
        w = 1 - smoothstep(60, 260, d)
        h = np.where(w > 0, h * (1 - w) + np.minimum(h, floor) * w, h)
        chan = bed + 2.6 * np.clip(d / 9.0, 0, 1) ** 2             # the channel: 18 m across, 2.6 m deep at its middle
        h = np.where(d < 9, np.minimum(h, chan), h)
        return h, d

    def relief(self, X, Z, dr):
        n = 6.0 * (vnoise(X / 220.0, Z / 220.0, SEED) - .5) + 1.6 * (vnoise(X / 45.0, Z / 45.0, SEED + 1) - .5)
        damp = smoothstep(30, 220, dr)                              # the valley floor stays smooth
        town = smoothstep(150, 420, np.hypot(X + 20, Z + 30))       # and the terrace the town stands on
        return n * damp * (0.35 + 0.65 * town)

    def height(self, X, Z, leat=None):
        h = self.base(X, Z)
        h, dr = self.valley(X, Z, h)
        h = h + self.relief(X, Z, dr)
        if leat is not None:
            d, lvl = poly_field(X, Z, leat[:, :2], leat[:, 2])
            bench = lvl + 0.9                                       # the bank's top
            wb = 1 - smoothstep(2.5, 9.0, d)                        # a bench 5 m wide either side, fading over 4 m
            h = h * (1 - wb) + bench * wb
            h = np.where(d < 1.4, lvl - 0.5, h)                     # the channel: 2.8 m wide, its bed 0.5 m under the water
        return h


def trace_leat(G):
    """the leat from the weir to the tanks, its water falling evenly: points where the ground stands at that level"""
    wx, wz = (WEIR[0] - PX) * M, (WEIR[1] - PY) * M
    d_r, bed = poly_field(np.array([wx]), np.array([wz]), G.river, G.river_bed)
    lvl0 = float(bed[0]) + 1.5                                       # the weir holds the river 1.5 m up
    tx, tz = TANK
    hb = G.base(np.array([tx]), np.array([tz]))
    hb, _ = G.valley(np.array([tx]), np.array([tz]), hb)
    lvl1 = float(hb[0]) + 1.0                                        # the tanks' inlet a metre over their ground
    n = 60
    line = []
    for i in range(n + 1):
        t = i / n
        cx, cz = wx + (tx - wx) * t, wz + (tz - wz) * t
        dx, dz = tx - wx, tz - wz
        L = math.hypot(dx, dz)
        nx, nz = -dz / L, dx / L
        lvl = lvl0 + (lvl1 - lvl0) * t
        if 0 < i < n:
            offs = np.linspace(-700, 700, 281)
            X = cx + nx * offs
            Z = cz + nz * offs
            h = G.base(X, Z)
            h, _ = G.valley(X, Z, h)
            k = int(np.argmin(np.abs(h - lvl) + np.abs(offs) * 0.004))
            cx, cz = float(X[k]), float(Z[k])
        line.append((cx, cz, lvl))
    L = np.array(line)
    # smooth the plan (not the level) three passes, keeping the ends
    for _ in range(3):
        L[1:-1, :2] = (L[:-2, :2] + 2 * L[1:-1, :2] + L[2:, :2]) / 4
    sm = catmull([tuple(p) for p in L], 6)
    return sm


def track(G, start, goal, spec, H):
    """least-cost way on a grid between two local points (cost: distance x (1 + (grade / 6 %)^2), x10 over 14 %)"""
    n = H.shape[0]
    c, half = spec['cell'], spec['half']
    ij = lambda p: (int(round((p[1] + half) / c)), int(round((p[0] + half) / c)))
    s, g = ij(start), ij(goal)
    s = (min(max(s[0], 0), n - 1), min(max(s[1], 0), n - 1))
    g = (min(max(g[0], 0), n - 1), min(max(g[1], 0), n - 1))
    dist = {s: 0.0}
    prev = {}
    pq = [(0.0, s)]
    nb = [(a, b) for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
    while pq:
        cst, u = heapq.heappop(pq)
        if u == g:
            break
        if cst > dist.get(u, 1e18):
            continue
        for a, b in nb:
            v = (u[0] + a, u[1] + b)
            if not (0 <= v[0] < n and 0 <= v[1] < n):
                continue
            run = math.hypot(a, b) * c
            gr = abs(H[v] - H[u]) / run
            step = run * (1 + (gr / 0.06) ** 2) * (10 if gr > 0.14 else 1)
            nc = cst + step
            if nc < dist.get(v, 1e18):
                dist[v] = nc
                prev[v] = u
                heapq.heappush(pq, (nc, v))
    path = [g]
    while path[-1] != s:
        path.append(prev[path[-1]])
    path.reverse()
    pts = [(-half + q[1] * c, -half + q[0] * c) for q in path]
    pts = [pts[0]] + pts[1:-1:3] + [pts[-1]]
    return [[round(x, 1), round(z, 1), round(float(H[ij((x, z))]), 2)] for x, z in pts]


def bake():
    G = Ground()
    leat = trace_leat(G)
    out = {}
    wets = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        H = G.height(X, Z, leat).astype(np.float32)
        out[name] = (spec, n, H)
        # how wet the ground is (0..255): within 70 m of the river or 9 m of the leat, fading; Godot's ground shader tints by it
        dr, _ = poly_field(X, Z, G.river, G.river_bed)
        dl, _ = poly_field(X, Z, leat[:, :2], leat[:, 2])
        wets[name] = np.clip(255 * (1 - np.minimum(dr / 70.0, dl / 9.0)), 0, 255).astype(np.uint8)
    nspec, nn, NH = out['near']
    mspec, mn, MH = out['mid']
    # the tracks on the mid grid: north from the north gate toward the Yuni road (px 1042,1072), down the valley from the
    # river gate toward the Bowl (the river 6 km SE)
    north_goal = ((1042 - PX) * M * 0.24, -6300.0)
    tracks = {'north': [[NORTH_GATE[0], NORTH_GATE[1], round(float(G.height(np.array([NORTH_GATE[0]]), np.array([NORTH_GATE[1]]), leat)[0]), 2)]]
              + track(G, (14.0, -290.0), north_goal, mspec, MH),
              'valley': [[RIVER_GATE[0], RIVER_GATE[1], round(float(G.height(np.array([RIVER_GATE[0]]), np.array([RIVER_GATE[1]]), leat)[0]), 2)]]
              + track(G, (-165.0, 215.0), (5400.0, 4200.0), mspec, MH)}
    riv = [[round(float(p[0]), 1), round(float(p[1]), 1), round(float(b), 2)] for p, b in zip(G.river, G.river_bed)
           if abs(p[0]) < MID['half'] + 600 and abs(p[1]) < MID['half'] + 600]
    meta = {'format': 'krator-esper-ground', 'version': 1, 'from': 'settlements/esper/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'datum_m': round(float(G.base(np.array([0.0]), np.array([0.0]))[0]), 2),
            'frame': 'metres east (x) and south (z) of the pin; y metres above sea level; Godot -Z is north',
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2)},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': mspec['cell'], 'half': mspec['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2)},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            'river': {'id': 'r271', 'name': 'Bruk cedra', 'q_m3s': G.river_q, 'width_m': 18, 'pts': riv},
            'leat': {'weir': [round(float(leat[0, 0]), 1), round(float(leat[0, 1]), 1)], 'tank': list(TANK),
                     'width_m': 2.8, 'pts': [[round(float(p[0]), 1), round(float(p[1]), 1), round(float(p[2]), 2)] for p in leat]},
            'tracks': tracks,
            'rise': {'x': 1000.0 * math.sin(math.radians(27)) * 4.5, 'z': -1000.0 * math.cos(math.radians(27)) * 4.5,
                     'note': 'the +121 m rise 4.5 km NNE: the watch-tower; the raiders\' hills beyond'},
            'raiders_camp': {'x': 7800.0, 'z': -9200.0, 'note': 'the Bani Qaht in the broken hills NE, off the mid grid'}}
    meta['near']['wet'] = 'near_wet.bin'
    meta['mid']['wet'] = 'mid_wet.bin'
    meta['_wet'] = wets
    return meta, NH, MH


def checks(meta, NH, MH):
    bad = []
    n = meta['near']['n']
    c = meta['near']['cell']
    at = lambda H, spec, x, z: float(H[int(round((z + spec['half']) / spec['cell'])), int(round((x + spec['half']) / spec['cell']))])
    pin = at(NH, meta['near'], 0, 0)
    if abs(pin - meta['datum_m']) > 6:
        bad.append('the pin stands %.1f m off its datum %.1f' % (pin, meta['datum_m']))
    lv = [p[2] for p in meta['leat']['pts']]
    if any(b > a + 1e-6 for a, b in zip(lv, lv[1:])):
        bad.append('the leat rises somewhere')
    if not (lv[-1] > pin + 3):
        bad.append('the leat reaches the tanks at %.1f m, not above the town (%.1f)' % (lv[-1], pin))
    for p in meta['river']['pts']:
        if abs(p[0]) < 1100 and abs(p[1]) < 1100 and at(NH, meta['near'], p[0], p[1]) > p[2] + 1.0:
            bad.append('the channel stands above its bed at %s' % p[:2])
            break
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    return bad


def main(argv):
    meta, NH, MH = bake()
    wets = meta.pop('_wet')
    bad = checks(meta, NH, MH)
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
    print('wrote godot/data/esper: near %dx%d (%.0f..%.0f m), mid %dx%d (%.0f..%.0f m), leat %.1f -> %.1f m over %d pts, '
          'tracks north %d pts, valley %d pts' % (meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'],
                                                 meta['mid']['n'], meta['mid']['n'], meta['mid']['min'], meta['mid']['max'],
                                                 meta['leat']['pts'][0][2], meta['leat']['pts'][-1][2], len(meta['leat']['pts']),
                                                 len(meta['tracks']['north']), len(meta['tracks']['valley'])))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
