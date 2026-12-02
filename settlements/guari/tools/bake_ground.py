#!/usr/bin/env python3
"""Guari's site ground, baked once as data for Godot (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1; kits/guari/PLAN.md).

    python settlements/guari/tools/bake_ground.py            # write godot/data/guari/ground.json and the grids
    python settlements/guari/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: metres east (x) and south (z) of Guari's seat, scale model px 1095,911 (about 3,500 m), y up in metres above sea
level. Esper's grids and helpers (settlements/esper/tools/bake_ground.py, imported, not copied), and a third ring:
  near  4 m cells, +-2,400 m   (1201 x 1201): the capital's basin, its platform's ground, the terraces' slope round it
  mid  32 m cells, +-9,600 m   (601 x 601):   the blocks round the basin, the streams and the lagunas
  wide 160 m cells, +-40 km    (501 x 501):   the plateau's block country to the horizon, the escarpment west
The far land past 40 km is the plateau region's own (biomes/ehighlands/tools/export_region.py, its float heights).

THE GROUND IS MEGABRECCIA (the owner, 2026-12-01: "these plateaus are really megabreccia crater walls so should have at least
some hilly and mountainous relief"). The scale model's 2 km cells smooth the plateau into a tilted plain; under them lies the
crater wall's slump-block breccia, so the bake puts it back, as plain functions of x, z:
  1. the scale model's heights, bicubic through its 2 km cells (Esper's `bicubic`);
  2. THE BLOCKS: two Voronoi fields of slump blocks (integer hashes of the cell, never a draw order) over coordinates warped by
     up to 580 m, so their edges wander: big blocks 2.3 km apart (most +-200 m, a fifth horsts standing 220-550 m proud, an
     eighth sunk 180-380 m: the hollows that hold the lagunas) and small ones 650 m apart among them (to 120 m); each a slab
     tilted 3-24 % toward a seeded bearing. Neighbours meet in a soft minimum whose width blends the near blocks' own, 60-240 m:
     a few edges stand as cliffs, most have worn to talus slopes. Ridged crests over both (2.2 km, 900 m, 380 m; to 170 m).
     The field's strength wanders (0.7-1.3) over 11 km;
  3. the rubble and hummocks on the blocks (25 m over 600 m, 5 m over 240 m, 1.2 m over 50 m, on turned lattices);
  4. HELD TO THE MODEL: the relief's own 2 km mean is taken off (a Gaussian low-pass over a 250 m grid), so at the model's scale
     the ground still reads the model's heights (checked over 4 km squares, two cells, within 60 m; a block is a cell's own size,
     so a single cell may stand a block's height off): the blocks are its sub-pixel truth, not a new map;
  5. the capital's basin: inside 0.6-1.6 x 700 m the blocks give way to half their field smoothed over 350 m, so no scarp
     crosses the ground the town is laid on (G6) and the blocks rise round it;
  5b. THE SEAMS: each finer ring's outer band (near 160 m, mid 640 m) eases into the coarser ring's own surface, so the rings
     agree where they meet and the ground module's skirts never show as walls;
  6. THE STREAMS: the ground's own drainage on the mid grid (priority flood, D8, over 1.5 km2), cut as swales;
  7. THE LAGUNAS: every closed hollow the priority flood fills is a basin; its water stands at the lower of its spill point and
     its floor plus a depth the rain allows (3 m on the dry puna, up to 12 m where it is wet: a puna laguna evaporates down); a
     hollow under 0.06 km2, or water under 0.05 km2, is a wet patch, not a laguna;
  8. THE WET FIELD (0..255): the bofedales along the streams and round the lagunas; and the bigger streams (over 4 km2) as
     polylines (ground.json streams_lines) for their water;
  8b. THE SPRING (the owner, 2026-12-01: "add the spring"): no stream and no wet ground stands above the basin, so the town
     had no water by gravity. The megabreccia gives one: where a permeable block rests on a tight one, its water comes out at
     the contact, at the foot of the block's face. Found on the ground (spring_site): the foot of the face north of the basin
     nearest the town; its seep is a bofedal round it with a tongue down the slope (the wet field), its record ground.json
     springs (the town's spring-house takes it: settlements/guari/PLAN.md, G6b);
  9. THE CLIMATE AND THE ROCK (10 bytes a cell): the model's rain (mm / 16), its mean temperature carried to the cell's own
     height by the lapse rate (6.5 C a km; (t + 40) x 4), the block's lithology (each block its own rock: basalt, limestone and
     evaporite, iron-stained breccia, the matrix) and its bedding (the gradient of its beds: each block came down rotated, 0-60
     degrees toward its own bearing) and its colour from the palette; the bedding and the colour blurred over ~60 m, so a block's
     edge on a cliff spreads over several cells (in one long cliff triangle it would draw a sawtooth); for the ground shader
     (the snow, the green, the rock's colour and strata) and the flora.
Read-only on the model; numpy, scipy and PIL.
"""
import heapq, json, math, os, sys
import numpy as np
from scipy import ndimage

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
WIDE = dict(cell=160.0, half=40000.0)
SEED = 20261130
ZONE_R = 700.0                    # the capital's basin
STREAM_KM2 = 1.5                  # the area a stream needs above it
BLOCK = 2300.0                    # the big blocks' spacing
LAPSE = 0.0065
# each block's rock, linear albedo (the owner's megabreccia references), by its lithology value's upper bound
PALETTE = [[0.28, 0.16, 0.19, 0.25, 'blue-grey basalt and andesite'], [0.45, 0.50, 0.48, 0.44, 'white limestone and evaporite'],
           [0.62, 0.44, 0.17, 0.065, 'rust: iron-stained breccia'], [0.86, 0.42, 0.32, 0.21, 'the tan matrix'],
           [1.01, 0.085, 0.085, 0.10, 'dark basalt']]
REGION = 'res://data/ehighlands/'
# THE SITE: what the bake says of the place and checks of it. Guari's here; another site on the plateau takes this bake and sets
# its own (settlements/tiguantin-viejo/tools/bake_ground.py: Viejo on the wet face) with PX, PY and ZONE_R
SITE = {'name': 'guari', 'label': "Guari's seat", 'out_rel': 'godot/data/guari', 'datum': (3300.0, 3800.0), 'zone_grade': 0.10,
        'spring': True, 'lakes': True,
        'zone_note': "the capital's basin: relief eased to 15 %, no stream cut (the town is laid in G6)"}
LAYERS = {'dir': 'res://data/ground_layers/ehighlands/',
          'slots': {'puna': 'tex_base', 'turf': 'tex_sand', 'ignimbrite': 'tex_rock', 'scree': 'tex_scree'}}


def hu(i, j, k):
    """a cell's k-th unit value: an integer hash of (i, j, seed, k), the same on every machine"""
    v = (np.asarray(i, np.int64) * 374761393 + np.asarray(j, np.int64) * 668265263 + (SEED + 7919 * k) * 2147483647) & 0xFFFFFFFF
    v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((v ^ (v >> 16)) & 0xFFFFFF) / float(0xFFFFFF)


def _field(X, Z, size, salt, amp, soft_lo, soft_hi):
    """one Voronoi field of slump blocks `size` apart: each a tilted slab raised or dropped by up to `amp` (a fifth of them
    horsts, an eighth sunk), neighbours meeting in a soft minimum whose width blends the near blocks' own (cliff to talus)"""
    ci = np.floor(X / size).astype(np.int64)
    cj = np.floor(Z / size).astype(np.int64)
    Fs, Hs, Ss = [], [], []
    for dj in (-1, 0, 1):
        for di in (-1, 0, 1):
            i, j = ci + di, cj + dj
            u = lambda k: hu(i * 7 + salt, j * 13 - salt, k)
            cx = (i + 0.08 + 0.84 * u(0)) * size
            cz = (j + 0.08 + 0.84 * u(1)) * size
            u2, u3 = u(2), u(3)
            off = amp * np.where(u2 < 0.12, -(0.33 + 0.37 * u3), np.where(u2 < 0.32, 0.40 + 0.60 * u3, (u3 - 0.5) * 0.75))
            slope = 0.03 + 0.21 * u(4)
            az = u(5) * 2 * math.pi
            dx, dz = X - cx, Z - cz
            Fs.append(np.hypot(dx, dz))
            Hs.append(off + slope * np.clip(dx * np.cos(az) + dz * np.sin(az), -size, size))
            Ss.append(soft_lo + (soft_hi - soft_lo) * u(6) ** 1.6)
    F = np.stack(Fs)
    H = np.stack(Hs)
    S = np.stack(Ss)
    F1 = F.min(axis=0)
    ws = np.exp(-(F - F1) / 160.0)                    # the edge's width blended over the near blocks: continuous, no crack
    soft = (ws * S).sum(axis=0) / ws.sum(axis=0)
    w = np.exp(-(F - F1) / soft)
    return (w * H).sum(axis=0) / w.sum(axis=0)


def _nearest_u(X, Z, size, salt, k):
    """the k-th unit value of the block nearest (x, z) in a field: its lithology"""
    ci = np.floor(X / size).astype(np.int64)
    cj = np.floor(Z / size).astype(np.int64)
    best = np.full(np.shape(X), 1e18)
    out = np.zeros(np.shape(X))
    for dj in (-1, 0, 1):
        for di in (-1, 0, 1):
            i, j = ci + di, cj + dj
            u = lambda q: hu(i * 7 + salt, j * 13 - salt, q)
            d = np.hypot(X - (i + 0.08 + 0.84 * u(0)) * size, Z - (j + 0.08 + 0.84 * u(1)) * size)
            m = d < best
            best = np.where(m, d, best)
            out = np.where(m, u(k), out)
    return out


def warp(X, Z):
    wx = X + 900.0 * (EB.vnoise(X / 3100.0, Z / 3100.0, SEED + 21) - 0.5) + 260.0 * (EB.vnoise(X / 800.0, Z / 800.0, SEED + 22) - 0.5)
    wz = Z + 900.0 * (EB.vnoise(X / 3100.0, Z / 3100.0, SEED + 23) - 0.5) + 260.0 * (EB.vnoise(X / 800.0, Z / 800.0, SEED + 24) - 0.5)
    return wx, wz


def litho(X, Z):
    """each block its own rock (the owner's megabreccia references, 2026-12-01: blue-grey basalt and andesite, white limestone
    and evaporite, rust iron-stained breccia, the tan matrix, dark basalt): the big block's, but a third of the small blocks
    are clasts of another rock; a unit value the ground shader maps to its palette"""
    wx, wz = warp(np.asarray(X, float), np.asarray(Z, float))
    big = _nearest_u(wx, wz, BLOCK, 0, 7)
    small = _nearest_u(wx, wz, 650.0, 11, 7)
    own = _nearest_u(wx, wz, 650.0, 11, 8) < 0.35
    return np.where(own, small, big)


def bedding(X, Z):
    """each block's bedding (the owner, 2026-12-01: "strata zigzagging will need work"): the beds of a slump block were laid
    flat and the block came down rotated, so each has its own dip (0-60 degrees, most gentle) toward its own bearing; the same
    block as its rock (litho). Returns the bedding's gradient (gx, gz): a bed is y + gx x + gz z = const"""
    wx, wz = warp(np.asarray(X, float), np.asarray(Z, float))
    own = _nearest_u(wx, wz, 650.0, 11, 8) < 0.35
    dip = np.where(own, _nearest_u(wx, wz, 650.0, 11, 9), _nearest_u(wx, wz, BLOCK, 0, 9)) ** 1.6 * math.radians(60.0)
    az = np.where(own, _nearest_u(wx, wz, 650.0, 11, 10), _nearest_u(wx, wz, BLOCK, 0, 10)) * 2 * math.pi
    t = np.tan(dip)
    return t * np.cos(az), t * np.sin(az)


def ridged(X, Z):
    """crests on the blocks: three octaves of ridged value noise (2.2 km, 900 m, 380 m), sharpened"""
    out = np.zeros(np.shape(X))
    for k, (sc, a, ang) in enumerate(((2200.0, 1.0, 23.0), (900.0, 0.5, 61.0), (380.0, 0.25, 103.0))):
        Xr, Zr = rot(X, Z, ang)
        r = 1.0 - np.abs(2.0 * EB.vnoise(Xr / sc, Zr / sc, SEED + 40 + k) - 1.0)
        out += a * r ** 1.8
    return out / 1.75


def blocks(X, Z):
    """the megabreccia: the coordinates warped (edges wander, no polygon net), big blocks 2.3 km apart (to 550 m proud), small
    blocks 650 m apart among them (to 120 m), and ridged crests over both (to 170 m)"""
    X = np.asarray(X, float)
    Z = np.asarray(Z, float)
    wx, wz = warp(X, Z)
    big = _field(wx, wz, BLOCK, 0, 550.0, 60.0, 240.0)
    small = _field(wx, wz, 650.0, 11, 120.0, 40.0, 120.0)
    return big + small + 170.0 * (ridged(X, Z) - 0.35)


def rot(X, Z, a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return X * c - Z * s, X * s + Z * c


def rubble(X, Z):
    X1, Z1 = rot(X, Z, 37.0)
    X2, Z2 = rot(X, Z, 71.0)
    X3, Z3 = rot(X, Z, 13.0)
    return (25.0 * (EB.vnoise(X3 / 600.0, Z3 / 600.0, SEED + 3) - .5)
            + 5.0 * (EB.vnoise(X1 / 240.0, Z1 / 240.0, SEED + 1) - .5)
            + 1.2 * (EB.vnoise(X2 / 50.0, Z2 / 50.0, SEED + 2) - .5))


def strength(X, Z):
    return 0.7 + 0.6 * EB.vnoise(X / 11000.0, Z / 11000.0, SEED + 9)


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


def sample(A, spec, X, Z):
    """bilinear from a grid laid as `spec` (cell, half)"""
    n = A.shape[0]
    fx = np.clip((X + spec['half']) / spec['cell'], 0, n - 1.001)
    fz = np.clip((Z + spec['half']) / spec['cell'], 0, n - 1.001)
    return ndimage.map_coordinates(A, [fz, fx], order=1, mode='nearest')


SPRING_FLOW_LS = 12.0              # a contact spring's flow on an ~860 mm puna: a dozen litres a second


def spring_site(G):
    """the spring: on rings 450-950 m out over the north arc (north-west round to north-east), the point whose ground stands 20-90 m
    over the seat, gentle under foot (under 12 %), with the block's face rising behind it (over 18 % between 20 and 60 m uphill);
    of those the steepest face, a little nearer the town preferred. Deterministic: a fixed lattice, no draws"""
    R, A = np.meshgrid(np.arange(450.0, 951.0, 10.0), np.arange(-2.4, -0.75, 0.01))
    X, Z = (R * np.cos(A)).ravel(), (R * np.sin(A)).ravel()
    h0 = float(G.height(np.array([0.0]), np.array([0.0]))[0])
    e = 4.0
    H = G.height(X, Z)
    gx = (G.height(X + e, Z) - G.height(X - e, Z)) / (2 * e)
    gz = (G.height(X, Z + e) - G.height(X, Z - e)) / (2 * e)
    sl = np.hypot(gx, gz)
    ux, uz = gx / np.maximum(sl, 1e-6), gz / np.maximum(sl, 1e-6)
    face = (G.height(X + ux * 60, Z + uz * 60) - G.height(X + ux * 20, Z + uz * 20)) / 40.0
    ok = (H - h0 > 20) & (H - h0 < 90) & (sl < 0.12) & (face > 0.18)
    if not ok.any():
        return None
    score = np.where(ok, face * 100.0 - R.ravel() / 60.0, -1e9)
    k = int(np.argmax(score))
    return {'id': 'gu.spring.0', 'x': round(float(X[k]), 1), 'z': round(float(Z[k]), 1), 'y': round(float(H[k]), 2),
            'down': [round(float(-ux[k]), 4), round(float(-uz[k]), 4)], 'face': round(float(face[k]), 3), 'flow_ls': SPRING_FLOW_LS,
            'note': "a contact spring at the foot of the block face north of the basin (bake_ground.py 8b): the water of the town"}


def spring_wet(sp, X, Z):
    """the spring's seep: a bofedal 12-55 m round it and a tongue 90 m down the slope from it"""
    if sp is None:
        return np.zeros(np.shape(X))
    sx, sz = sp['x'], sp['z']
    dx, dz = sp['down']
    d = np.hypot(X - sx, Z - sz)
    t = np.clip((X - sx) * dx + (Z - sz) * dz, 0.0, 90.0)
    dl = np.hypot(X - (sx + dx * t), Z - (sz + dz * t))
    return np.maximum(0.95 * (1 - EB.smoothstep(12.0, 55.0, d)), 0.8 * (1 - EB.smoothstep(6.0, 24.0, dl)) * (1 - t / 110.0))


class Ground:
    LP = dict(cell=250.0, half=46000.0)

    def __init__(self):
        D = P.load()
        self.E, self.W = P.heights(D)
        self.RAIN = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
        self.TM = P.raster(D, 'tm', 'L').astype(float) - 90.0
        self.TC = P.raster(D, 'tc', 'L').astype(float) - 90.0
        self._streams = None
        # the relief's 2 km mean on a 250 m grid, to take off (step 4)
        n = int(round(2 * self.LP['half'] / self.LP['cell'])) + 1
        a = -self.LP['half'] + np.arange(n) * self.LP['cell']
        X, Z = np.meshgrid(a, a)
        R = self._rough(X, Z)
        self.lowpass = ndimage.gaussian_filter(R, sigma=900.0 / self.LP['cell'], mode='nearest')
        # the basin's own relief: the same field smoothed over 350 m (no scarp survives it), so the capital sits in the blocks' hollow
        self.soft = ndimage.gaussian_filter(R, sigma=350.0 / self.LP['cell'], mode='nearest')
        self.TW = P.raster(D, 'tw', 'L').astype(float) - 90.0

    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [PY + Z / M, PX + X / M], order=1, mode='nearest')

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    def zone_w(self, X, Z):
        return 1 - EB.smoothstep(ZONE_R * 0.6, ZONE_R * 1.6, np.hypot(X, Z))

    def _rough(self, X, Z):
        return blocks(X, Z) * strength(X, Z) + rubble(X, Z)

    def relief(self, X, Z):
        out = np.empty(np.shape(X))
        Xf, Zf, Of = np.ravel(X), np.ravel(Z), out.reshape(-1)
        for s in range(0, Xf.size, 250000):
            x, z = Xf[s:s + 250000], Zf[s:s + 250000]
            lp = sample(self.lowpass, self.LP, x, z)
            zw = self.zone_w(x, z)
            Of[s:s + 250000] = (self._rough(x, z) - lp) * (1 - zw) + 0.5 * (sample(self.soft, self.LP, x, z) - lp) * zw
        return out

    def raw(self, X, Z):
        return self.base(X, Z) + self.relief(X, Z)

    # --------------------------------------------------------------------------------------- the streams and the lagunas
    def streams(self):
        """on the mid grid: log10 of the area drained (km2), the stream's strength and its cut, the lagunas (level grid and records)"""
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
        lim = math.log10(STREAM_KM2)
        st = EB.smoothstep(lim - 0.3, lim + 1.0, L)
        dep = st * (1.0 + 0.6 * np.clip(L - lim, 0, 2.3))
        # THE LAGUNAS: the hollows the flood filled, each to the lower of its spill and its floor + the rain's depth
        rain = self.model(self.RAIN, X, Z)
        lab, nl = ndimage.label((F - H) > 0.3)
        level = np.full(H.shape, -1e9)
        lakes = []
        for k in range(1, nl + 1):
            m = lab == k
            if m.sum() < 60:
                continue
            floor = float(H[m].min())
            spill = float(F[m].max())
            cap = 3.0 + 9.0 * float(np.clip((rain[m].mean() - 400.0) / 1500.0, 0, 1))
            lv = min(spill, floor + cap)
            wm = m & (H < lv)
            if wm.sum() < 50 or self.zone_w(X[wm], Z[wm]).max() > 0.05:
                continue
            level[m] = lv
            xs, zs = X[wm], Z[wm]
            lakes.append({'id': 'gu.laguna.%d' % len(lakes), 'level': round(lv, 2), 'depth': round(lv - floor, 1),
                          'x': round(float(xs.mean()), 1), 'z': round(float(zs.mean()), 1),
                          'box': [round(float(xs.min()) - 64, 1), round(float(zs.min()) - 64, 1), round(float(xs.max()) + 64, 1), round(float(zs.max()) + 64, 1)],
                          'km2': round(float(wm.sum()) * MID['cell'] ** 2 / 1e6, 3)})
        water = H < level
        dist = ndimage.distance_transform_edt(~water) * MID['cell']
        shore = np.where(level > -1e8, 1 - EB.smoothstep(0, 70, dist), 1 - EB.smoothstep(0, 70, dist))
        self._streams = dict(L=L, st=soften(st), dep=soften(dep), level=level, shore=shore, lakes=lakes, n=n, to_j=to_j, to_i=to_i)
        return self._streams

    def height(self, X, Z):
        S = self.streams()
        return self.raw(X, Z) - 1.4 * sample(S['dep'], MID, X, Z) * (1 - self.zone_w(X, Z))

    def wet(self, X, Z):
        S = self.streams()
        return np.clip(np.maximum(1.6 * sample(S['st'], MID, X, Z), sample(S['shore'], MID, X, Z)), 0, 1)

    def climate(self, X, Z, H):
        """(rain mm, mean temperature at the ground's own height)"""
        rain = self.model(self.RAIN, X, Z)
        tm = self.model(self.TM, X, Z) + LAPSE * (self.model(self.E, X, Z) - H)
        return rain, tm


def stream_lines(G, min_km2=4.0):
    """the bigger streams as polylines (x, z, the ground's height there), for the ground module's water ribbons: each traced down
    its D8 receivers on the mid grid from the cell where it first carries min_km2, ending where it joins a line already drawn
    (that point kept: the confluence), at a laguna's water, or at the grid's edge; Chaikin-smoothed twice, a point every ~32 m"""
    S = G.streams()
    L, n, tj, ti = S['L'], S['n'], S['to_j'], S['to_i']
    big = L > math.log10(min_km2)
    donors = np.zeros(L.shape, int)
    js, is_ = np.nonzero(big)
    for j, i in zip(js, is_):
        a, b = tj[j, i], ti[j, i]
        if (a, b) != (j, i) and big[a, b]:
            donors[a, b] += 1
    heads = [(j, i) for j, i in zip(js, is_) if donors[j, i] == 0]
    heads.sort(key=lambda c: -L[c])
    drawn = np.zeros(L.shape, bool)
    ax = -MID['half'] + np.arange(n) * MID['cell']
    out = []
    for j, i in heads:
        path = []
        while True:
            path.append((float(ax[i]), float(ax[j]), float(L[j, i])))
            if drawn[j, i] or S['level'][j, i] > -1e8:
                break
            drawn[j, i] = True
            a, b = tj[j, i], ti[j, i]
            if (a, b) == (j, i):
                break
            j, i = a, b
        if len(path) < 6:
            continue
        P = np.array([[p[0], p[1]] for p in path])
        for _ in range(2):
            Q = [P[0]]
            for k in range(len(P) - 1):
                Q.append(0.75 * P[k] + 0.25 * P[k + 1])
                Q.append(0.25 * P[k] + 0.75 * P[k + 1])
            Q.append(P[-1])
            P = np.array(Q)
        P = P[::2]
        hs = G.height(P[:, 0], P[:, 1])
        km2 = 10 ** path[-1][2]
        out.append({'id': 'gu.stream.%d' % len(out), 'km2': round(km2, 1), 'w': round(1.4 + 1.1 * math.log10(max(km2, 1.0)), 2),
                    'pts': [[round(float(P[k, 0]), 1), round(float(P[k, 1]), 1), round(float(hs[k]), 2)] for k in range(len(P))]})
    return out


def bake():
    G = Ground()
    out, wets, clims = {}, {}, {}
    spring = spring_site(G) if SITE['spring'] else None
    # the rings from the coarsest in: each finer ring's outer band eased into the coarser ring's own surface (its bilinear
    # sample there), so at the seam the two agree exactly and no skirt stands as a wall (near: its last 160 m; mid: 640 m)
    coarser = None
    for name, spec in (('wide', WIDE), ('mid', MID), ('near', NEAR)):
        n, X, Z = EB.grid(spec)
        if name == 'wide':
            # past the mid ring the swales are under a cell: the raw ground, smoothed under its own 160 m cell (a cliff narrower
            # than a cell would draw as a heightfield's sawtooth)
            Hh = ndimage.gaussian_filter(G.raw(X, Z), sigma=0.85, mode='nearest')
        else:
            Hh = G.height(X, Z)
            cspec, cH = coarser
            band = 160.0 if name == 'near' else 640.0
            edge = np.maximum(np.abs(X), np.abs(Z))
            w = EB.smoothstep(spec['half'] - band, spec['half'] - cspec['cell'], edge)
            Hh = Hh * (1 - w) + sample(cH.astype(float), cspec, X, Z) * w
        coarser = (spec, Hh)
        out[name] = (spec, n, Hh.astype(np.float32))
        if name != 'wide':
            wets[name] = np.clip(np.maximum(G.wet(X, Z), spring_wet(spring, X, Z)) * 255, 0, 255).astype(np.uint8)
        rain, tm = G.climate(X, Z, Hh)
        c = np.zeros(Hh.shape + (10,), np.uint8)
        c[..., 0] = np.clip(np.round(rain / 16.0), 0, 255)
        c[..., 1] = np.clip(np.round((tm + 40.0) * 4.0), 0, 255)
        c[..., 2] = np.clip(np.round(litho(X, Z) * 255.0), 0, 255)
        # the rock's colour and its bedding, blurred over ~60 m on the ring: a block's edge often falls on a cliff, and a whole
        # change inside one long cliff triangle draws a sawtooth; spread over several cells it reads as the blocks' contact
        sig = max(0.6, 60.0 / spec['cell'])
        lu = litho(X, Z)
        rgb = np.zeros(Hh.shape + (3,))
        lo = 0.0
        for e in PALETTE:
            m_ = (lu >= lo) & (lu < e[0])
            rgb[m_] = e[1:4]
            lo = e[0]
        gx, gz = bedding(X, Z)
        gx = ndimage.gaussian_filter(gx, sig, mode='nearest')
        gz = ndimage.gaussian_filter(gz, sig, mode='nearest')
        # the bedding's gradient as int16 / 16000 (a bed's place is y + g . xz with xz to 40 km: 8 bits would step it by 28 m)
        for off, gg in ((3, gx), (5, gz)):
            q16 = np.clip(np.round(gg * 16000.0), -32767, 32767).astype('<i2').view(np.uint8).reshape(Hh.shape + (2,))
            c[..., off:off + 2] = q16
        for q in range(3):
            c[..., 7 + q] = np.clip(np.round(ndimage.gaussian_filter(rgb[..., q], sig, mode='nearest') * 255.0), 0, 255)
        clims[name] = c
    nspec, nn, NH = out['near']
    mspec, mn, MH = out['mid']
    wspec, wn, WH = out['wide']
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    S = G.streams()
    # the climate at the seat, and the snowline: where the cold month's mean falls to -7 C (the seasonal snow's lower edge;
    # the model's cold-month temperature carried up by the lapse rate)
    tc0 = float(G.model(G.TC, np.array([0.0]), np.array([0.0]))[0])
    tw0 = float(G.model(G.TW, np.array([0.0]), np.array([0.0]))[0])
    tm0 = float(G.model(G.TM, np.array([0.0]), np.array([0.0]))[0])
    e0 = float(G.model(G.E, np.array([0.0]), np.array([0.0]))[0])
    rain0 = float(G.model(G.RAIN, np.array([0.0]), np.array([0.0]))[0])
    snow = e0 + (tc0 + 9.0) / LAPSE   # the lingering snow (cold month -9 C); the winter's at -7 C, the permanent where the year's mean is -3 C
    grid = lambda name, nn_, spec, H: {'file': name + '.bin', 'n': nn_, 'cell': spec['cell'], 'half': spec['half'], 'dtype': 'float32le',
                                       'min': round(float(H.min()), 2), 'max': round(float(H.max()), 2), 'clim': name + '_clim.bin'}
    meta = {'format': 'krator-esper-ground', 'version': 2, 'site': SITE['name'], 'from': SITE.get('from', 'settlements/guari/tools/bake_ground.py'),
            'px': [PX, PY], 'm_per_px': M, 'datum_m': at(0.0, 0.0),
            'frame': 'metres east (x) and south (z) of %s (px %g,%g); y metres above sea level; Godot -Z is north' % (SITE['label'], PX, PY),
            'near': dict(grid('near', nn, nspec, NH), wet='near_wet.bin'),
            'mid': dict(grid('mid', mn, mspec, MH), wet='mid_wet.bin'),
            'wide': grid('wide', wn, wspec, WH),
            'region': REGION,
            'layers': LAYERS,
            'far': {'file': REGION + 'height.f32', 'note': 'the plateau region\'s 2 km heights (biomes/ehighlands/tools/export_region.py)'},
            'litho_palette': PALETTE,
            'mesh': {'diagonal': 'adaptive', 'note': 'each quad split along its flatter diagonal (es_ground.gd): the faces of the blocks without a sawtooth'},
            'ground': {'kind': 'megabreccia', 'block_m': BLOCK, 'small_block_m': 650.0,
                       'note': 'slump blocks under the model\'s 2 km cells, their 2 km mean taken off so the model\'s heights hold at its scale'},
            'climate': {'rain_mm': round(rain0), 'tm': round(tm0, 1), 'tc': round(tc0, 1), 'lapse_c_per_km': LAPSE * 1000,
                        'tw': round(tw0, 1), 'snowline_m': round(snow), 'snowline_winter_m': round(e0 + (tc0 + 7.0) / LAPSE),
                        'snowline_permanent_m': round(e0 + (tm0 + 3.0) / LAPSE), 'clim': 'ten bytes a cell: rain / 16 mm, (mean temperature at the cell + 40) x 4, the block lithology (0-255), its bedding gradient (gx, gz: int16 little-endian / 16000), its rock colour (linear rgb x 255, from litho_palette, blurred over ~60 m)'},
            'zone': {'r': ZONE_R, 'note': SITE['zone_note']},
            'streams': {'km2': STREAM_KM2, 'cells': int((S['L'] > math.log10(STREAM_KM2)).sum()), 'max_km2': round(float(10 ** S['L'].max()), 1)},
            'lakes': S['lakes'],
            'streams_lines': stream_lines(G),
            'springs': [spring] if spring else [],
            'tracks': {}}
    return meta, out, wets, clims, G


def checks(meta, out, G):
    bad = []
    sp = (meta.get('springs') or [None])[0]
    if not SITE['spring']:
        pass
    elif sp is None:
        bad.append('no spring above the basin (spring_site found no block foot)')
    elif not (15 < sp['y'] - meta['datum_m'] < 100) or not (400 < math.hypot(sp['x'], sp['z']) < 1000):
        bad.append('the spring stands %.0f m over the seat, %.0f m from it' % (sp['y'] - meta['datum_m'], math.hypot(sp['x'], sp['z'])))
    NH, MH, WH = out['near'][2], out['mid'][2], out['wide'][2]
    if not (np.isfinite(NH).all() and np.isfinite(MH).all() and np.isfinite(WH).all()):
        bad.append('non-finite heights')
    if not (SITE['datum'][0] < meta['datum_m'] < SITE['datum'][1]):
        bad.append('the seat stands at %.0f m, outside %.0f-%.0f m' % (meta['datum_m'], SITE['datum'][0], SITE['datum'][1]))
    for ax in (0, 1):
        t = np.arange(-ZONE_R * 0.6, ZONE_R * 0.6, 40.0)
        X, Z = (t, np.zeros_like(t)) if ax == 0 else (np.zeros_like(t), t)
        gr = np.abs(np.diff(G.height(X, Z))) / 40.0
        if gr.max() > SITE['zone_grade']:
            bad.append('the town\'s ground climbs at %.1f %% along %s' % (gr.max() * 100, 'x' if ax == 0 else 'z'))
    if G.W[int(round(PY)), int(round(PX))]:
        bad.append('the model has water at the seat')
    if float(G.wet(np.array([0.0]), np.array([0.0]))[0]) > 0.3:
        bad.append('a stream runs through the seat')
    # THE MEGABRECCIA: relief to read as mountains round the basin, and held to the model at its 2 km scale
    n, X, Z = EB.grid(MID)
    rel = MH - G.base(X, Z)
    if rel.std() < 90:
        bad.append('the blocks stand only %.0f m (std) off the model' % rel.std())
    if MH.max() - meta['datum_m'] < 350:
        bad.append('nothing within 9.6 km stands 350 m over the seat (%.0f m)' % (MH.max() - meta['datum_m']))
    # held at two model cells (4 km): a block is a cell's own size, so a single 2 km cell may stand a block's height off
    k = int(4000 / MID['cell'])
    means = [rel[j:j + k, i:i + k].mean() for j in range(0, n - k, k) for i in range(0, n - k, k)]
    meta['ground']['held_4km_m'] = round(max(abs(m) for m in means), 1)
    if max(abs(m) for m in means) > 60:
        bad.append('the blocks shift a 4 km square\'s mean by %.0f m (the model\'s heights must hold)' % max(abs(m) for m in means))
    if SITE['lakes'] and not meta['lakes']:
        bad.append('no laguna in the block hollows')
    # the grids agree with the function, and with each other where they share a point
    s = meta['mid']
    x, z = 3137.0, -2211.0
    bl = float(sample(MH, MID, np.array([x]), np.array([z]))[0])
    true = float(G.height(np.array([x]), np.array([z]))[0])
    if abs(bl - true) > 3.0:
        bad.append('the mid grid misses the ground by %.2f m' % abs(bl - true))
    nn = meta['near']['n']
    kk = int(round((NEAR['half'] - 400.0) / MID['cell']))
    c = (meta['mid']['n'] - 1) // 2
    xm = -MID['half'] + (c + kk) * MID['cell']
    ni = int(round((xm + NEAR['half']) / NEAR['cell']))
    if abs(float(MH[c, c + kk]) - float(NH[(nn - 1) // 2, ni])) > 0.05:
        bad.append('the near and mid grids disagree at their shared point')
    return bad


def main(argv):
    meta, out, wets, clims, G = bake()
    bad = checks(meta, out, G)
    for b in bad:
        print('FAIL ' + b)
    blob = {'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    for name in ('near', 'mid', 'wide'):
        blob[name + '.bin'] = out[name][2].astype('<f4').tobytes()
        blob[name + '_clim.bin'] = clims[name].tobytes()
        if name in wets:
            blob[name + '_wet.bin'] = wets[name].tobytes()
    out_dir = os.path.join(ROOT, *SITE['out_rel'].split('/'))
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(out_dir, k)) or open(os.path.join(out_dir, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)
    os.makedirs(out_dir, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(out_dir, k), 'wb') as f:
            f.write(v)
    print('wrote ' + SITE['out_rel'] + ': near %.0f..%.0f m, mid %.0f..%.0f m, wide %.0f..%.0f m; the seat %.1f m; streams %d cells; '
          '%d lagunas; rain %d mm, tm %.1f C, tc %.1f C, snowline %d m (winter %d, permanent %d); held at 4 km within %.0f m' % (
              meta['near']['min'], meta['near']['max'], meta['mid']['min'], meta['mid']['max'], meta['wide']['min'], meta['wide']['max'],
              meta['datum_m'], meta['streams']['cells'], len(meta['lakes']), meta['climate']['rain_mm'], meta['climate']['tm'],
              meta['climate']['tc'], meta['climate']['snowline_m'], meta['climate']['snowline_winter_m'],
              meta['climate']['snowline_permanent_m'], meta['ground'].get('held_4km_m', -1)))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
