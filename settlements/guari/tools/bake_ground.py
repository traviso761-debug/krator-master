#!/usr/bin/env python3
"""Guari's site ground, baked once as data for Godot (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1; kits/guari/PLAN.md).

    python settlements/guari/tools/bake_ground.py            # write godot/data/guari/ground.json and the grids
    python settlements/guari/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: metres east (x) and south (z) of Guari's seat, scale model px 1095,911 (about 3,500 m), y up in metres above sea
level. Esper's grids and helpers (settlements/esper/tools/bake_ground.py, imported, not copied):
  near  4 m cells, +-2,400 m  (1201 x 1201): the capital, its platform's ground, the terraces' slope round it
  mid  32 m cells, +-9,600 m  (601 x 601):   the valley heads, the streams, the escarpment's lip west where the cloud forest starts
The far land is the plateau region's own godot/data/ehighlands/height.png (biomes/ehighlands/tools/export_region.py).

What makes the ground (each step a plain function of x, z, except the drainage, which is one pass over the mid grid):
  1. the scale model's heights, bicubic through its 2 km cells (Esper's `bicubic`); the plateau rises gently east (2 %) and
     falls west to the cloud forest;
  2. seeded relief (Esper's `vnoise`): a long swell and two finer octaves of the puna's hummocks and gullies, eased under the
     capital (its platform and plaza are laid on the slope as it is, G6);
  3. THE STREAMS: the relieved ground's own drainage on the mid grid (a priority flood fills the hollows, then each cell drains
     to its lowest neighbour and the area above it is summed); a stream where more than 1.5 km2 drains, its swale cut up to
     2.4 m deep by the area it carries;
  4. THE WET FIELD (0..255): the bofedales, the cushion bogs along the streams (the ground shader greens them, the flora puts
     its cushions and sedge there).
No model river, canal or road comes within 20 km: the capital's canals and roads are laid with the town (G6).
Read-only on the model; numpy and PIL only.
"""
import heapq, json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, vnoise, smoothstep, grid)
from smodel import page as P  # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'guari')
PX, PY = 1095.0, 911.0            # the seat (kits/guari/PLAN.md section 2)
M = 2000.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
SEED = 20261130
ZONE_R = 700.0                    # the capital's ground: relief eased inside, gone by 1.25x
STREAM_KM2 = 1.5                  # the area a stream needs above it
REGION = 'res://data/ehighlands/'
LAYERS = {'dir': 'res://data/ground_layers/ehighlands/',
          'slots': {'puna': 'tex_base', 'turf': 'tex_sand', 'ignimbrite': 'tex_rock', 'scree': 'tex_scree'}}


def soften(A):
    """a 3x3 max, then two passes of a 5-tap binomial blur along each axis (edges held)"""
    P_ = np.pad(A, 1, mode='edge')
    n0, n1 = A.shape
    B = np.max([P_[1 + dj:1 + dj + n0, 1 + di:1 + di + n1] for dj in (-1, 0, 1) for di in (-1, 0, 1)], axis=0)
    k = np.array([1, 4, 6, 4, 1], float) / 16.0
    for _ in range(2):
        for ax in (0, 1):
            Q = np.pad(B, [(2, 2) if a == ax else (0, 0) for a in (0, 1)], mode='edge')
            B = sum(k[t] * np.take(Q, range(t, t + B.shape[ax]), axis=ax) for t in range(5))
    return B


class Ground:
    def __init__(self):
        D = P.load()
        self.E, self.W = P.heights(D)
        self._streams = None

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    def zone_w(self, X, Z):
        return 1 - EB.smoothstep(ZONE_R * 0.6, ZONE_R * 1.6, np.hypot(X, Z))

    def relief(self, X, Z):
        """the puna's own relief: a 1.1 km swell (~14 m), 240 m hummocks and gullies (~5 m), 50 m knolls (~1.2 m); the finer
        octaves on lattices turned 37 and 71 degrees, so no octave's grid lines up with another's or with the frame"""
        def rot(a):
            c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
            return X * c - Z * s, X * s + Z * c
        X1, Z1 = rot(37.0)
        X2, Z2 = rot(71.0)
        n = (14.0 * (EB.vnoise(X / 1100.0, Z / 1100.0, SEED) - .5)
             + 5.0 * (EB.vnoise(X1 / 240.0, Z1 / 240.0, SEED + 1) - .5)
             + 1.2 * (EB.vnoise(X2 / 50.0, Z2 / 50.0, SEED + 2) - .5))
        return n * (1 - 0.7 * self.zone_w(X, Z))

    def raw(self, X, Z):
        return self.base(X, Z) + self.relief(X, Z)

    # --------------------------------------------------------------------------------------------------- the streams
    def streams(self):
        """(log10 of the area drained, km2) on the mid grid, from the raw ground: priority flood, then D8"""
        if self._streams is not None:
            return self._streams
        n, X, Z = EB.grid(MID)
        H = self.raw(X, Z)
        F = H.copy()
        done = np.zeros(H.shape, bool)
        pq = []
        for j in range(n):
            for i in (0, n - 1):
                heapq.heappush(pq, (F[j, i], j, i)); done[j, i] = True
        for i in range(1, n - 1):
            for j in (0, n - 1):
                heapq.heappush(pq, (F[j, i], j, i)); done[j, i] = True
        nb = ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1))
        while pq:
            h, j, i = heapq.heappop(pq)
            for dj, di in nb:
                jj, ii = j + dj, i + di
                if 0 <= jj < n and 0 <= ii < n and not done[jj, ii]:
                    done[jj, ii] = True
                    F[jj, ii] = max(F[jj, ii], h + 1e-3)
                    heapq.heappush(pq, (F[jj, ii], jj, ii))
        # D8: each cell to its steepest lower neighbour on the filled ground; area summed from the top down
        best = np.zeros(H.shape)
        rj = np.arange(n)[:, None].repeat(n, 1)
        ri = np.arange(n)[None, :].repeat(n, 0)
        to_j, to_i = rj.copy(), ri.copy()
        Fp = np.pad(F, 1, constant_values=np.inf)
        for dj, di in nb:
            d = math.hypot(dj, di) * MID['cell']
            s = (F - Fp[1 + dj:1 + dj + n, 1 + di:1 + di + n]) / d
            m = s > best
            best[m] = s[m]
            to_j[m] = rj[m] + dj
            to_i[m] = ri[m] + di
        A = np.full(H.shape, MID['cell'] ** 2 / 1e6)
        order = np.argsort(-F, axis=None)
        tj, ti = to_j.ravel(), to_i.ravel()
        Af = A.ravel()
        for k in order:
            t = tj[k] * n + ti[k]
            if t != k:
                Af[t] += Af[k]
        L = np.log10(Af.reshape(H.shape))
        # the stream's strength and its cut on the grid, widened off the D8 cells' stair-steps: a 3x3 max, then two passes of a
        # 5-tap binomial blur (a swale some 100 m across, the bofedal along it)
        lim = math.log10(STREAM_KM2)
        st = EB.smoothstep(lim - 0.3, lim + 1.0, L)
        dep = st * (1.0 + 0.6 * np.clip(L - lim, 0, 2.3))
        self._streams = (L, soften(st), soften(dep), n)
        return self._streams

    def _bilinear(self, A, X, Z):
        n = A.shape[0]
        fx = np.clip((X + MID['half']) / MID['cell'], 0, n - 1.001)
        fz = np.clip((Z + MID['half']) / MID['cell'], 0, n - 1.001)
        i, j = fx.astype(int), fz.astype(int)
        tx, tz = fx - i, fz - j
        return (A[j, i] * (1 - tx) + A[j, i + 1] * tx) * (1 - tz) + (A[j + 1, i] * (1 - tx) + A[j + 1, i + 1] * tx) * tz

    def height(self, X, Z):
        _, _, dep, _ = self.streams()
        return self.raw(X, Z) - 1.4 * self._bilinear(dep, X, Z) * (1 - self.zone_w(X, Z))

    def wet(self, X, Z):
        _, st, _, _ = self.streams()
        return np.clip(1.6 * self._bilinear(st, X, Z), 0, 1)


def bake():
    G = Ground()
    out, wets = {}, {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = EB.grid(spec)
        out[name] = (spec, n, G.height(X, Z).astype(np.float32))
        wets[name] = np.clip(G.wet(X, Z) * 255, 0, 255).astype(np.uint8)
    nspec, nn, NH = out['near']
    mspec, mn, MH = out['mid']
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    L = G.streams()[0]
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'guari', 'from': 'settlements/guari/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'datum_m': at(0.0, 0.0),
            'frame': 'metres east (x) and south (z) of Guari\'s seat (px %g,%g); y metres above sea level; Godot -Z is north' % (PX, PY),
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2), 'wet': 'near_wet.bin'},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': mspec['cell'], 'half': mspec['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2), 'wet': 'mid_wet.bin'},
            'region': REGION,
            'layers': LAYERS,
            'far': {'file': REGION + 'height.png', 'note': 'the plateau region\'s 2 km heights (biomes/ehighlands/tools/export_region.py)'},
            'zone': {'r': ZONE_R, 'note': 'the capital\'s ground: relief eased, no stream cut (the town is laid in G6)'},
            'streams': {'km2': STREAM_KM2, 'cells': int((L > math.log10(STREAM_KM2)).sum()), 'max_km2': round(float(10 ** L.max()), 1)},
            'tracks': {}}
    return meta, NH, MH, wets, G


def checks(meta, NH, MH, G):
    bad = []
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    if not (3300 < meta['datum_m'] < 3700):
        bad.append('the seat stands at %.0f m, not on the plateau near 3,500 m' % meta['datum_m'])
    # the capital's ground: a town can climb it (under 8 % along each axis through the seat)
    for ax in (0, 1):
        t = np.arange(-ZONE_R, ZONE_R, 40.0)
        X, Z = (t, np.zeros_like(t)) if ax == 0 else (np.zeros_like(t), t)
        gr = np.abs(np.diff(G.height(X, Z))) / 40.0
        if gr.max() > 0.08:
            bad.append('the capital\'s ground climbs at %.1f %% along %s' % (gr.max() * 100, 'x' if ax == 0 else 'z'))
    # no water lies in the capital (the model's water mask, and the wet field)
    if G.W[int(round(PY)), int(round(PX))]:
        bad.append('the model has water at the seat')
    if float(G.wet(np.array([0.0]), np.array([0.0]))[0]) > 0.3:
        bad.append('a stream runs through the seat')
    # streams exist round it, and the mid grid holds the function (under 0.4 m at an off-lattice point)
    if meta['streams']['cells'] < 200:
        bad.append('only %d stream cells on the mid grid' % meta['streams']['cells'])
    s = meta['mid']
    x, z = 3137.0, -2211.0
    fx, fz = (x + s['half']) / s['cell'], (z + s['half']) / s['cell']
    i, j = int(fx), int(fz)
    tx, tz = fx - i, fz - j
    bl = (MH[j, i] * (1 - tx) + MH[j, i + 1] * tx) * (1 - tz) + (MH[j + 1, i] * (1 - tx) + MH[j + 1, i + 1] * tx) * tz
    true = float(G.height(np.array([x]), np.array([z]))[0])
    if abs(bl - true) > 0.6:
        bad.append('the mid grid misses the ground by %.2f m' % abs(bl - true))
    # the near and mid grids agree where both cover (their seam)
    nn = meta['near']['n']
    k = int(round((NEAR['half'] - 400.0) / MID['cell']))
    c = (meta['mid']['n'] - 1) // 2
    xm = -MID['half'] + (c + k) * MID['cell']
    ni = int(round((xm + NEAR['half']) / NEAR['cell']))
    if abs(float(MH[c, c + k]) - float(NH[(nn - 1) // 2, ni])) > 0.05:
        bad.append('the near and mid grids disagree at their shared point')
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
    print('wrote godot/data/guari: near %dx%d (%.0f..%.0f m), mid %dx%d (%.0f..%.0f m); the seat %.1f m; streams %d cells (to %.0f km2)' % (
        meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'], meta['mid']['n'], meta['mid']['n'],
        meta['mid']['min'], meta['mid']['max'], meta['datum_m'], meta['streams']['cells'], meta['streams']['max_km2']))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
