#!/usr/bin/env python3
"""Which biome's ground is where on the drawn sphere, and how each pair of neighbours meets: the control map of the terrain rules
(godot/data/xanadu-sphere/terrain_rules.json), read by the ground's shader (godot/krator/biome_soils.gd).

    python openworld/xanadu-sphere/tools/bake_terrain_control.py            bake (about 45 s; needs numpy, scipy and Pillow)
    python openworld/xanadu-sphere/tools/bake_terrain_control.py --check    bake, write nothing, and hold the committed map to it
    --land=se-basins    the south-east tectonic basin's map instead (openworld/se-basins; its own drawn land, its own four biomes first)

Out: godot/data/xanadu-sphere/terrain_control.png, .json (the basin's: godot/data/se-basins/). RGBA, a cell of CELL drawn metres:
  R  the border: the row of "pairs" in the json (a and b, the two biomes nearest here). Read nearest
  G  the drawn metres to the line where they meet, signed: 128 + d / 8, below 128 on a's side. Read linear
  B  how dished the land is: 128 level, up to 255 in a hollow, down to 0 on a rib. Read linear
  A  the scale model's yearly rain, 16 mm a step
The json also holds "frost": over the same box, a byte a FROST_CELL, the real height where the warmest month of the year stays at 0 C.
Above it ice lies the year round (the west expansion's rule, handoffs/HANDOFF-TERRAIN-WEST.md section 4): a row's "ice_m": "climate".

THE LINE FOLLOWS THE LAND. The biomes are polygons on the scale model, so their borders are ruled lines. Each border is moved to
where its rule's carrier says the two grounds would really meet, on the drawn world's own relief:
  tongues  a's loose rock is let run down the fall lines from the border, tongue by tongue, as far as run_m (where a is not the
           upper side it has nowhere to run, and the line goes by the hollows)
  hollows  b goes up the hollows, a stays on the ribs
  scarp    the line goes to the middle of the steep ground between a (above) and b (below)
  mosaic   the line only wanders; its patches are finer than a cell and are the shader's
Two polygons with a gap between them meet in the middle of it; past gap_m it is outland. Where they overlap, a biome of the owner's
list has it before a neighbour, and of two on the list the one it lies deeper in. A station's own ground is never given away: its
builder dresses it (KEEP_M round each one the biome masks name).

The relief is the drawn ground's wide layer (bake_drawn_ground.py, git-ignored; the basin's: openworld/se-basins/tools/bake_se_drawn.py) with
the scale model's own heights past its edge. After either land is baked anew its map wants baking too.
"""
import base64
import hashlib
import json
import os
import sys
import zlib

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bake_biome_mask as BM              # noqa: E402

ROOT = BM.ROOT
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
RULES = os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere', 'terrain_rules.json')
MODEL = os.path.join(ROOT, 'tools', 'scale-model', 'model', 'data')
CELL = 64.0
D_STEP = 8.0
MARGIN = 3000.0
# the drawn lands. drawn: its folder; map: its map's; own: the biomes that have their ground before a neighbour, the owner's list (none:
# the rules' rows that are not neighbours); reach: what the map covers at least, every baked tile and what is seen past the last one (a
# whole number of FROST_CELL cells); stands: whose stands.json (what the game itself lays on that land) the rules' `discs` are in
LANDS = {
    'xanadu': {'drawn': 'xanadu-drawn', 'map': 'xanadu-sphere', 'stands': 'xanadu-sphere', 'own': None, 'reach': (-337920.0, -130048.0, -135168.0, -34816.0)},
    'se-basins': {'drawn': 'se-basins-drawn', 'map': 'se-basins', 'stands': 'se-basins', 'own': ['loom_chasms', 'siphon_pits', 'slabfields', 'ricochet_peaks', 'maar_floor'],
                  'reach': (-225280.0, -129024.0, -126976.0, -47104.0)},
}
LAND = next((a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--land=')), 'xanadu')
if LAND not in LANDS:
    sys.exit('bake_terrain_control: no land %s; there are %s' % (LAND, ', '.join(LANDS)))
OUT = os.path.join(ROOT, 'godot', 'data', LANDS[LAND]['map'], 'terrain_control')
DRAWN = os.path.join(ROOT, 'godot', 'data', LANDS[LAND]['drawn'])
STANDS = os.path.join(ROOT, 'openworld', LANDS[LAND]['stands'], 'stands.json')
DISC_R = 1.05                         # a maar's floor, of its floor's radius: to the foot of the wall
RIM = 1500.0                            # the last metres of the map, where hollow and rib fade out: past it its last cells run on, and a hollow
                                        # there ran to the horizon as a stripe
KEEP_M = 420.0
FROST_CELL = 16                           # control cells: 1,024 m, the woods' and the snow's own map (krator/biome_soils.gd climate())
FROST_STEP = 50.0                         # real metres
LAPSE = 6.5e-3                            # C a metre, as the drawn ground's own climate has it
SEED = 8811                               # the flora's own border wander (godot/xanadu/xa_oh.gd), so the two lines move together


# ---- noise: godot/krator/eh_region_ground.gd vnoise, the same lattice and constants
def _vh(ix, iz, seed):
    M = np.uint64(0xFFFFFFFF)
    v = ((ix.astype(np.int64) * 374761393 + iz.astype(np.int64) * 668265263 + int(seed) * 2147483647) & 0xFFFFFFFF).astype(np.uint64)
    v = ((v ^ (v >> np.uint64(13))) * np.uint64(1274126177)) & M
    return ((v ^ (v >> np.uint64(16))) & np.uint64(16777215)).astype(np.float64) / 16777215.0


def vnoise(x, z, seed):
    x0, z0 = np.floor(x), np.floor(z)
    fx, fz = x - x0, z - z0
    sx, sz = fx * fx * (3 - 2 * fx), fz * fz * (3 - 2 * fz)
    a, b, c, d = _vh(x0, z0, seed), _vh(x0 + 1, z0, seed), _vh(x0, z0 + 1, seed), _vh(x0 + 1, z0 + 1, seed)
    return (a + (b - a) * sx) * (1 - sz) + (c + (d - c) * sx) * sz


def wander(X, Z):
    """-1 to 1: the flora's jitter field (460 m and 140 m)"""
    return (0.7 * vnoise(X / 460.0, Z / 460.0, SEED) + 0.3 * vnoise(X / 140.0, Z / 140.0, SEED + 2) - 0.5) * 2.0


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ---- the land
def model_fields(X, Z, W):
    """the scale model's height (real metres), rain (mm), frost line (real metres) and warmest month (C) under each cell, by the world
    map's inverse on a coarser grid"""
    import smodel.page as P
    D = P.load(MODEL)
    h = P.raster(D, 'h')
    E = D['lo'] + ((h[..., 0].astype(np.int32) << 8) | h[..., 1]) / 65535.0 * (D['hi'] - D['lo'])
    R = P.raster(D, 'p')[..., 0].astype(float) / 255.0 * 4000.0
    # where the warmest month is 0 C: read off the ground that is near it, carried the rest of the way by the lapse. (Not off all of
    # it: up the model's highest walls the air cools 15 to 20 C a kilometre, and carried down from there the line lay under the sea)
    tw = P.raster(D, 'tw', 'L').astype(float) - 90.0
    w = np.exp(-(tw / 12.0) ** 2)
    num, den = 0.0, 1.0e-12
    for s, k in ((2.0, 1.0), (8.0, 1.0e-2), (32.0, 1.0e-4)):      # the nearest such ground, or where there is none the next
        num = num + k * ndimage.gaussian_filter(w * (E + tw / LAPSE), s, mode='nearest')
        den = den + k * ndimage.gaussian_filter(w, s, mode='nearest')
    F = num / den
    n = 4                                 # the inverse on every 4th node, then between them (it bends over tens of km)
    xs, zs = X[0, ::n], Z[::n, 0]
    xs, zs = np.append(xs, xs[-1] + n * CELL), np.append(zs, zs[-1] + n * CELL)
    S, T = np.meshgrid(xs, zs)
    rx, rz = W.inverse(S.ravel(), T.ravel())
    px = BM.PX0[0] + np.asarray(rx, float).reshape(S.shape) / BM.M_PER_PX
    py = BM.PX0[1] + np.asarray(rz, float).reshape(S.shape) / BM.M_PER_PX
    j, i = np.indices(X.shape) / float(n)
    px, py = (ndimage.map_coordinates(q, [j, i], order=1, mode='nearest') for q in (px, py))
    fw, fh = D['fullW'], D['fullH']
    at = lambda A, o: ndimage.map_coordinates(A, [py * (A.shape[0] - 1) / (fh - 1), px * (A.shape[1] - 1) / (fw - 1)], order=o, mode='nearest')
    return at(E, 1), at(R, 1), at(F, 1), at(tw, 1)


def relief(X, Z, W, rules):
    real, rain, frost, warm = model_fields(X, Z, W)
    k, base = rules['draw']['k'], rules['draw']['base_m']
    H = base + (real - base) / np.sqrt(k)
    src = 'the scale model'
    f = os.path.join(DRAWN, 'index.json')
    if os.path.isfile(f):
        ix = json.load(open(f, encoding='utf-8'))
        w = ix['wide']
        nx, nz = w['h']['n']
        lo, hi = ix['h_range']
        A = np.fromfile(os.path.join(DRAWN, 'wide_h.u16'), '<u2').reshape(nz, nx).astype(np.float64) / 65535.0 * (hi - lo) + lo
        x0, z0, x1, z1 = w['box']
        c = float(w['h']['cell'])
        u, v = (X - x0) / c, (Z - z0) / c
        q = ndimage.map_coordinates(A, [v, u], order=1, mode='nearest')
        e = np.minimum(np.minimum(u, nx - 1 - u), np.minimum(v, nz - 1 - v))
        t = smooth(1.0, 16.0, e)          # over 2 km inside its edge
        H = H * (1 - t) + q * t
        src = 'the drawn wide layer (md5 %s) and the scale model past it' % hashlib.md5(open(os.path.join(DRAWN, 'wide_h.u16'), 'rb').read()).hexdigest()[:12]
    return H, rain, (frost, real, warm), src


def dished(H):
    """-1 on a rib to 1 in a hollow, by the land's own relief round about, so a plain has its hollows too"""
    out = np.zeros_like(H)
    for r, w in ((220.0, 0.6), (700.0, 0.4)):
        g = ndimage.gaussian_filter(H, r / CELL, mode='nearest')
        d = g - ndimage.gaussian_filter(H, 0.7, mode='nearest')
        s = np.sqrt(ndimage.gaussian_filter(d * d, 2600.0 / CELL, mode='nearest')) + 1.2
        out += w * np.clip(d / (1.6 * s), -1, 1)
    return np.clip(out, -1, 1)


# ---- the biomes
def partition(L, n):
    """each cell's own biome, the nearest other one, and the metres to it"""
    best = np.full(L.shape, np.inf, np.float32)
    other = np.full(L.shape, 255, np.uint8)
    for i in range(n):
        m = L == i
        if not m.any():
            continue
        d = ndimage.distance_transform_edt(~m).astype(np.float32) * CELL
        d[m] = np.inf
        t = d < best
        best[t] = d[t]
        other[t] = i
    return other, np.maximum(best - 0.5 * CELL, 0.0)


def outlines(rules):
    """the biomes' outlines, and any other region's the rules borrow ground from (the Kimr's country, by the Labyrinth)"""
    out = BM.polygons()
    for r in json.load(open(BM.REGIONS, encoding='utf-8')):
        if r['name'] in rules['borrow'] and r['name'] not in out:
            P = r['points']
            out[r['name']] = np.asarray(json.loads(P) if isinstance(P, str) else P, float)
    return out


def own_of(rules):
    """the biomes that have their ground before a neighbour, on this land"""
    return LANDS[LAND]['own'] or [k for k, b in rules['biomes'].items() if not b.get('neighbour')]


def discs(b):
    """[x, z, radius] in drawn metres of a biome that is no region's ground but lies where the game lays it (`discs`: their name in the
    land's stands.json: the maars' floors, cut by se_basins/sb_landforms.gd when the world loads)"""
    if not b.get('discs') or not os.path.isfile(STANDS):
        return []
    return [[float(v) for v in r[:3]] for r in json.load(open(STANDS, encoding='utf-8')).get(b['discs'], [])]


def circles(rules, X, Z, L, other, d):
    """the metres to the edge of a disc, from the circle itself: a pit's floor is a few cells across, and by its cells it was a stair"""
    for i, b in enumerate(rules['biomes'].values()):
        q = [np.hypot(X - x, Z - z) - DISC_R * r for x, z, r in discs(b)]
        if q:
            m = (L == i) | (other == i)
            d[m] = np.abs(np.min(q, 0))[m]


def labels(X, Z, W, rules):
    ids = list(rules['biomes'])
    polys = outlines(rules)
    own = own_of(rules)
    rows = [(b['polygon'], i, 0 if k in own else 1) for i, (k, b) in enumerate(rules['biomes'].items()) if b['polygon']]
    rows += [(p, ids.index(b), 1) for p, b in rules['borrow'].items()]
    x0, z0 = X[0, 0] - CELL / 2, Z[0, 0] - CELL / 2
    L = np.full(X.shape, 255, np.uint8)
    best = np.full(X.shape, np.inf, np.float32)
    for name, i, rank in rows:
        D = BM.to_drawn(W, BM.dense(polys[name], 0.5))
        im = Image.new('L', (X.shape[1], X.shape[0]), 0)
        ImageDraw.Draw(im).polygon([((x - x0) / CELL - 0.5, (z - z0) / CELL - 0.5) for x, z in D], fill=1)
        m = np.asarray(im, bool)
        if not m.any():
            continue
        # the owner's list first, then the one a cell lies deeper in
        s = np.where(m, rank * 1.0e6 - ndimage.distance_transform_edt(m).astype(np.float32) * CELL, np.inf)
        t = s < best
        best[t] = s[t]
        L[t] = i
    for i, b in enumerate(rules['biomes'].values()):      # and a ground made of discs lies in whatever it was cut into
        for x, z, r in discs(b):
            L[np.hypot(X - x, Z - z) < DISC_R * r] = i
    free = L == 255
    d, (j, k) = ndimage.distance_transform_edt(free, return_indices=True)
    L = L[j, k]
    L[free & (d * CELL > rules['gap_m'])] = ids.index('outland')
    return L


def runout(H, slope, D, a, S, src, run, steep):
    """how much run is left to a's loose rock at each cell: let go at the border with src metres to go, carried down the fall line
    (straight off the border where the land lies flat), a cell at a time; a hollow gathers it and takes it far, a rib sheds it"""
    gz, gx = np.gradient(H, CELL)
    sz, sx = np.gradient(S, CELL)
    g, s = np.hypot(gx, gz) + 1e-6, np.hypot(sx, sz) + 1e-6
    w = smooth(0.02, 0.10, g)
    dx, dz = -gx / g * w + sx / s * (1 - w), -gz / g * w + sz / s * (1 - w)
    n = np.hypot(dx, dz) + 1e-6
    dx, dz = dx / n, dz / n
    j, i = np.indices(H.shape, np.float32)
    back = [np.clip(j - dz, 0, H.shape[0] - 1), np.clip(i - dx, 0, H.shape[1] - 1)]
    rise = H - ndimage.map_coordinates(H, back, order=1)
    cost = CELL * (1.0 + 6.0 * smooth(0.0, 0.05, rise / CELL)) * np.clip(1.0 - 1.5 * D, 0.35, 2.8) + 4000.0 * (slope > steep)
    T = np.where(a, src, 0.0)
    for _ in range(int(np.ceil(1.3 * run / CELL))):
        T = np.where(a, src, np.maximum(T, ndimage.map_coordinates(T, back, order=1) - cost))
        T = np.maximum(T, 0.0)
    return T


MASK_BIOME = {'godshearth': 'gods_hearth', 'high_rift': 'high_rift', 'oidong_valley': 'oidong', 'opal_valley': 'opal', 'the_catch': 'catch', 'twins': 'twins'}
# the west and the south-east expansions' stations (tools/bake_west_expansion.py, bake_se_expansion.py), once their pins are in the tree
PINS = [os.path.join(HERE, '..', f) for f in ('west-expansion-pins.json', 'se-expansion-pins.json')]
KIT_BIOME = {'rift': ['rift'], 'riftrim': ['rift_rim_n', 'rift_rim_s', 'rift_rim_w'], 'labyrinth': ['labyrinth'], 'copperglacier': ['copper_glacier'],
             'firebliss': ['firebliss'], 'bowl-sedesert': ['bowl'], 'seouterwall': ['se_outer_wall'], 'stalker-gate': ['stalker_range']}


def stations(W, L, X, Z, ids):
    """[biome, name, x, z]: where the built biomes' stations are drawn. A kit with ground in several biomes (the rims) has a station's
    where L, the outlines as they are, puts it"""
    if LAND == 'se-basins':
        st = json.load(open(os.path.join(DRAWN, 'index.json'), encoding='utf-8'))['se']['stations']
        out = [[SE_BIOME[q['region']], k, float(q['drawn'][0]), float(q['drawn'][1])] for k, q in st.items() if q['region'] in SE_BIOME]
        for s in out:                     # (one that stands on a maar's floor stands on that)
            j, i = int((s[3] - Z[0, 0]) // CELL), int((s[2] - X[0, 0]) // CELL)
            s[0] = 'maar_floor' if ids[L[j, i]] == 'maar_floor' else s[0]
        return out
    out = []
    for f, b in MASK_BIOME.items():
        st = json.load(open(os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere', 'biomes', f + '.json'), encoding='utf-8'))['stations']
        out += [[b, k, float(q['drawn'][0]), float(q['drawn'][1])] for k, q in st.items()]
    for f in PINS:
        if not os.path.isfile(f):
            continue
        for k, p in json.load(open(f, encoding='utf-8'))['pins'].items():
            if p['kind'] != 'station' or p['kit'] not in KIT_BIOME:
                continue
            x, z = (float(v) for v in BM.to_drawn(W, np.array([p['px']], float))[0])
            j, i = int((z - Z[0, 0]) // CELL), int((x - X[0, 0]) // CELL)
            if 0 <= j < L.shape[0] and 0 <= i < L.shape[1]:
                own = ids[L[j, i]]
                out.append([own if own in KIT_BIOME[p['kit']] else KIT_BIOME[p['kit']][0], '%s.%s' % (p['kit'], p['station']), x, z])
    return out


SE_BIOME = {'loom-chasms': 'loom_chasms', 'siphon-pits': 'siphon_pits', 'slabfields': 'slabfields', 'ricochetpeaks': 'ricochet_peaks'}


def upper(H, A, B, d):
    """round each cell, how much higher a's side of the border stands than b's, within 500 m of the line"""
    g = lambda q: ndimage.uniform_filter(q.astype(np.float64), 17)
    a, b = A & (d < 500.0), B & (d < 500.0)
    na, nb = g(a), g(b)
    return np.where((na > 1e-4) & (nb > 1e-4), g(np.where(a, H, 0)) / np.maximum(na, 1e-4) - g(np.where(b, H, 0)) / np.maximum(nb, 1e-4), 0.0)


def shape(L, H, D, rules, X, Z, rows, held):
    """each border moved to where its carrier says; held: the stations, whose ground stays their own"""
    ids = list(rules['biomes'])
    n = len(ids)
    other, d = partition(L, n)
    hold = np.zeros(L.shape)              # metres a cell is held to the biome it has, round a station
    for b, _, x, z in held:
        j, k = int((z - Z[0, 0]) / CELL), int((x - X[0, 0]) / CELL)
        m = int(np.ceil(1.4 * KEEP_M / CELL))
        w = (slice(max(0, j - m), j + m + 1), slice(max(0, k - m), k + m + 1))
        r = np.hypot(X[w] - x, Z[w] - z) + 140.0 * wander(X[w] * 1.7, Z[w] * 1.7)
        hold[w] = np.maximum(hold[w], np.where(L[w] == ids.index(b), 4.0 * (KEEP_M - r), 0.0))
    slope = np.degrees(np.arctan(np.hypot(*np.gradient(ndimage.gaussian_filter(H, 0.7), CELL))))
    wn = wander(X, Z)
    out = L.copy()
    for r in rows:
        a, b = ids.index(r['a']), ids.index(r['b'])
        A, B = (L == a) & (other == b), (L == b) & (other == a)
        reach = max(r['band_m'] * 2.0, r.get('run_m', 0.0) * 1.3, r['wander_m'] * 2.0) + 6 * CELL
        near = (A | B) & (d < reach)
        if not near.any():
            continue
        j, k = np.where(near)
        p = 8
        w = (slice(max(0, j.min() - p), j.max() + p + 1), slice(max(0, k.min() - p), k.max() + p + 1))
        S = np.where(L[w] == a, -d[w], d[w]).astype(np.float64)         # the metres to the line, a's side negative
        t = S + r['wander_m'] * wn[w]
        how = r['carried_by']
        if how == 'foot':                 # (cut by the game to the metre: it stays where it is)
            continue
        if how == 'hollows':
            t = t + 1.7 * r['band_m'] * D[w]
        elif how == 'scarp':
            hs = ndimage.gaussian_filter(H[w], 0.7)
            up = hs - ndimage.gaussian_filter(H[w], 1.5 * r['band_m'] / CELL, mode='nearest')
            sd = np.sqrt(ndimage.gaussian_filter(up * up, 2000.0 / CELL, mode='nearest')) + 2.0
            t = t - 1.5 * r['band_m'] * np.clip(up / (1.3 * sd), -1, 1)
        elif how == 'tongues':
            sx, sz = X[w] / r['tongue_m'], Z[w] / r['tongue_m']
            seed = SEED + 100 + zlib.crc32(('%s|%s' % (r['a'], r['b'])).encode()) % 100000      # (by its name: another border in the table moves no other)
            q = smooth(0.30, 0.66, 0.75 * vnoise(sx / 1.9, sz / 1.9, seed) + 0.25 * vnoise(sx / 0.8, sz / 0.8, seed + 50))
            T = runout(H[w], slope[w], D[w], S < 0, S, r['run_m'] * q, r['run_m'], rules['biomes'][r['a']]['scree']['deg'][1])
            t = t + 1.7 * r['band_m'] * D[w] * smooth(-30.0, 30.0, -upper(H[w], A[w], B[w], d[w]))
            t = np.where(T > 0, np.minimum(t, -1.0), t)      # b comes in only between the tongues
        t = t + np.sign(S) * hold[w]
        flip = near[w] & (np.sign(t) != np.sign(S))
        v = out[w]
        v[flip & A[w]] = b
        v[flip & B[w]] = a
    return out


def pair_rows(L, rules):
    """the rules' borders, then any other pair of neighbours the map holds, on the default"""
    ids = list(rules['biomes'])
    rows = [dict(r) for r in rules['borders']]
    have = {frozenset((r['a'], r['b'])) for r in rows}
    other, d = partition(L, len(ids))
    q = d < 2000.0
    u, c = np.unique(np.stack([L[q], other[q]], 1).astype(np.int32) @ [256, 1], return_counts=True)
    for key, cnt in sorted(zip(u, c), key=lambda t: -t[1]):
        a, b = int(key) // 256, int(key) % 256
        if b == 255 or a == b:
            continue
        s = frozenset((ids[a], ids[b]))
        if s not in have:
            have.add(s)
            rows.append(dict(rules['border_default'], a=ids[a], b=ids[b], default=True))
    return rows


def rules_md5(rules):
    """of the rules the map is made from; the soils and colours can change without a new bake"""
    return hashlib.md5(json.dumps({'where': {b: [r['polygon'], bool(r.get('neighbour')), r['scree']['deg']] for b, r in rules['biomes'].items()},
                                   'borrow': rules['borrow'], 'gap_m': rules['gap_m'], 'default': rules['border_default'],
                                   'borders': [{k: v for k, v in r.items() if k not in ('between', 'why')} for r in rules['borders']]},
                                  sort_keys=True).encode()).hexdigest()


def only(rules, there):
    """the rules of the biomes that are there, with the borders between them and what is borrowed from them"""
    return dict(rules, biomes={k: b for k, b in rules['biomes'].items() if k in there}, borrow={p: b for p, b in rules['borrow'].items() if b in there},
                borders=[r for r in rules['borders'] if r['a'] in there and r['b'] in there])


def bake(write=True):
    rules = whole = json.load(open(RULES, encoding='utf-8'))
    W = BM.BC.world(BM.BC.WM.K)
    polys = BM.polygons()
    Dp = [BM.to_drawn(W, BM.dense(polys[rules['biomes'][k]['polygon']], 0.5)) for k in own_of(rules) if rules['biomes'][k]['polygon']]
    lo = np.floor((np.min([q.min(0) for q in Dp], 0) - MARGIN) / 1024) * 1024
    hi = np.ceil((np.max([q.max(0) for q in Dp], 0) + MARGIN) / 1024) * 1024
    reach = LANDS[LAND]['reach']
    lo, hi = np.minimum(lo, reach[:2]), np.maximum(hi, reach[2:])
    nx, nz = int((hi[0] - lo[0]) / CELL), int((hi[1] - lo[1]) / CELL)
    X, Z = np.meshgrid(lo[0] + (np.arange(nx) + 0.5) * CELL, lo[1] + (np.arange(nz) + 0.5) * CELL)
    H, rain, (frost, real, warm), src = relief(X, Z, W, rules)
    D = dished(H)
    D *= smooth(0.5 * CELL, RIM, np.minimum(np.minimum(X - lo[0], hi[0] - X), np.minimum(Z - lo[1], hi[1] - Z)))
    L0 = labels(X, Z, W, rules)
    u, c = np.unique(L0, return_counts=True)      # the table holds the biomes that are on this land, and this land's own
    names = list(rules['biomes'])
    there = {names[i] for i, q in zip(u, c) if q * CELL * CELL > 5.0e6} | set(own_of(rules))
    if len(there) < len(names):
        rules = only(rules, there)
        L0 = labels(X, Z, W, rules)
    ids = list(rules['biomes'])
    rows = pair_rows(L0, rules)
    held = stations(W, L0, X, Z, ids)
    L = shape(L0, H, D, rules, X, Z, rows, held)
    other, d = partition(L, len(ids))
    circles(rules, X, Z, L, other, d)
    # a shaped line can bring together two biomes the ruled one kept apart
    look = np.full((256, 256), 255, np.uint8)
    rows = rows + [r for r in pair_rows(L, dict(rules, borders=rows)) if r not in rows]
    if len(rows) > 254:
        sys.exit('bake_terrain_control: %d pairs do not fit a byte' % len(rows))
    side = np.zeros((256, 256), np.int8)
    for i, r in enumerate(rows):
        a, b = ids.index(r['a']), ids.index(r['b'])
        look[a, b] = look[b, a] = i
        side[a, b], side[b, a] = -1, 1
    pair, sgn = look[L, other], side[L, other]
    if (pair == 255).any():
        # a cell with no other biome near: any row of its own biome does (its line is far past the clamp)
        for i in range(len(ids)):
            m = (pair == 255) & (L == i)
            if m.any():
                k = next(q for q, r in enumerate(rows) if ids[i] in (r['a'], r['b']))
                pair[m], sgn[m] = k, -1 if rows[k]['a'] == ids[i] else 1
    enc = np.zeros((nz, nx, 4), np.uint8)
    enc[..., 0] = pair
    enc[..., 1] = np.clip(np.round(128 + sgn * d / D_STEP), 0, 255)
    enc[..., 2] = np.clip(np.round(128 + 127 * D), 0, 255)
    enc[..., 3] = np.clip(np.round(rain / 16.0), 0, 255)
    km2 = {b: round(float((L == i).sum()) * CELL * CELL / 1e6, 1) for i, b in enumerate(ids)}
    m = FROST_CELL
    ice = np.clip(np.round(frost.reshape(nz // m, m, nx // m, m).mean((1, 3)) / FROST_STEP), 0, 255).astype(np.uint8)
    doc = {'format': 'krator-terrain-control', 'frame': 'the sphere frame: drawn metres east and south of px 960,1540 (region scene_to_sphere)',
           'box': [float(lo[0]), float(lo[1]), float(hi[0]), float(hi[1])], 'cell': CELL, 'n': [nx, nz], 'd_step': D_STEP, 'rain_step': 16.0,
           'frost': {'says': 'the real height where the warmest month stays at 0 C: bytes of step_m, row by row, zlib in base64', 'cell': CELL * m,
                     'n': [nx // m, nz // m], 'step_m': FROST_STEP, 'zlib': base64.b64encode(zlib.compress(ice.tobytes(), 9)).decode()},
           'relief': src, 'rules_md5': rules_md5(whole),
           'biomes': ids, 'km2': km2, 'pairs': [[r['a'], r['b'], 'default' if r.get('default') else r['carried_by']] for r in rows],
           'tool': 'openworld/xanadu-sphere/tools/bake_terrain_control.py'}
    if write:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        Image.fromarray(enc, 'RGBA').save(OUT + '.png.tmp', 'PNG', optimize=True)
        os.replace(OUT + '.png.tmp', OUT + '.png')
        with open(OUT + '.json', 'w', encoding='utf-8', newline='\n') as f:
            json.dump(doc, f, indent=1, ensure_ascii=False)
            f.write('\n')
        print('%d x %d cells of %.0f m, %d borders (%d of them on the default), %.1f MB; relief: %s' % (
            nx, nz, CELL, len(rows), sum(bool(r.get('default')) for r in rows), os.path.getsize(OUT + '.png') / 1e6, src))
    return doc, enc, dict(X=X, Z=Z, H=H, D=D, rain=rain, L0=L0, L=L, rules=rules, rows=rows, ids=ids, held=held, frost=ice, real=real, warm=warm)


# ---- the check
def edge(rules, r):
    """the shader's own noise on a border's line: metres each way, its size, its softness (krator/biome_soils.gd table)"""
    c = rules['carriers'][r['carried_by']]
    band = r['band_m']
    return (c['edge_m'] if 'edge_m' in c else band * c['edge_of_band'], c['edge_size_m'] if 'edge_size_m' in c else r.get('size_m', 140.0),
            c['soft_m'] if 'soft_m' in c else band * c['soft_of_band'])


def change(share, S):
    """how b's share climbs across a border: the biggest step from one 60 m bin to the next, and how many bins hold both"""
    bins = np.floor(S / 60.0).astype(int)
    m = [share[bins == k].mean() for k in range(-40, 41) if (bins == k).sum() > 20]
    return max(abs(np.diff(m))) if len(m) > 1 else 1.0, sum(0.05 < v < 0.95 for v in m)


def check():
    doc, enc, g = bake(False)
    fails = []

    def ok(what, good, note=''):
        print('%s  %s%s' % ('PASS' if good else 'FAIL', what, '  (%s)' % note if note else ''))
        if not good:
            fails.append(what)
    rules, ids, rows, L0, L, H, D, X, Z = (g[k] for k in ('rules', 'ids', 'rows', 'L0', 'L', 'H', 'D', 'X', 'Z'))
    have = json.load(open(OUT + '.json', encoding='utf-8'))
    png = np.asarray(Image.open(OUT + '.png').convert('RGBA'))
    whole = json.load(open(RULES, encoding='utf-8'))
    ok('the committed map is baked from the rules as they stand', have['rules_md5'] == rules_md5(whole) and have['biomes'] == ids and have['pairs'] == doc['pairs'])
    other_rules = json.loads(json.dumps(whole))
    other_rules['borders'][0]['band_m'] += 10
    ok('  negative: with one border 10 m wider it is not', have['rules_md5'] != rules_md5(other_rules))
    if have['relief'] == doc['relief']:
        ok('and it is this bake, byte for byte', png.shape == enc.shape and np.array_equal(png, enc))
    else:
        print('note  the committed map was baked on another relief (%s): not compared cell by cell' % have['relief'])
    ok('every cell names a border the table holds', int(png[..., 0].max()) < len(have['pairs']), '%d borders' % len(have['pairs']))
    small = min((doc['km2'][b], b) for b in ids if not discs(rules['biomes'][b]))
    ok('every biome has ground of its own', small[0] > 5.0, 'least: %s, %.0f km2 drawn' % (small[1], small[0]))
    for b in ids:
        C = discs(rules['biomes'][b])
        if not C:
            continue
        i = ids.index(b)
        q = np.min([np.hypot(X - x, Z - z) - DISC_R * r for x, z, r in C], 0)
        m = (np.abs(q) < 700.0) & np.array([b in p[:2] for p in have['pairs']])[png[..., 0]]
        a_side = np.array([p[0] == b for p in have['pairs']])[png[..., 0]]
        got = (png[..., 1].astype(float) - 128.0) * D_STEP * np.where(a_side, 1.0, -1.0)
        off = np.abs(got - q)[m].max()
        ok('and the %d discs of %s lie where the game cut them, to a step of the map' % (len(C), b), off < 0.75 * D_STEP, '%.1f m at most; %.1f km2 in all' % (off, doc['km2'][b]))
        cells = partition(L, len(ids))[1]
        by_cells = float(np.abs(np.where(L == i, -cells, cells) - q)[m & (np.abs(q) < 200.0)].max())
        ok('  negative: told by their cells they do not', by_cells > 3 * D_STEP, '%.0f m' % by_cells)

    # the stations stand on their own biome's ground
    x0, z0 = doc['box'][:2]
    cell = lambda x, z: (int((z - z0) // CELL), int((x - x0) // CELL))
    ST = g['held']
    ruled = [q for q in ST if L0[cell(q[2], q[3])] == ids.index(q[0])]
    lost, near, away = 0, np.inf, 0
    for b in sorted({q[0] for q in ST}):
        i = ids.index(b)
        deep = ndimage.distance_transform_edt(L == i) * CELL
        far = ndimage.distance_transform_edt(L0 != i) * CELL
        for q in ruled:
            if q[0] == b:
                m = deep[cell(q[2], q[3])]
                lost += m == 0
                near = min(near, m)
                ring = np.argwhere((np.hypot(X - q[2], Z - q[3]) < 12000.0) & (far > 3000.0) & (far < 4000.0))
                if len(ring):
                    away += int(L[tuple(ring[len(ring) // 2])] == i)
    out = ['%s %s' % (q[0], q[1]) for q in ST if q not in ruled]
    ok("the built biomes' stations keep their own ground", lost == 0, '%d of them, the nearest border %.0f m off; %d more stand outside their own outline on the scale model: %s' % (
        len(ruled), near, len(out), ', '.join(out)))
    ok('  negative: 3 to 4 km outside their biome none does', away == 0)

    # a rule names the side that stands higher, on the land as it is
    other0, d0 = partition(L0, len(ids))

    def sides(rs):
        bad = []
        for r in rs:
            a, b = ids.index(r['a']), ids.index(r['b'])
            A, B = (L0 == a) & (other0 == b), (L0 == b) & (other0 == a)
            on = A & (d0 <= CELL)
            if r['carried_by'] == 'mosaic' or on.sum() < 60:
                continue
            up = float((upper(H, A, B, d0)[on] > 0).mean())
            wet = g['rain'][B & (d0 < 1000.0)].mean() > g['rain'][A & (d0 < 1000.0)].mean()
            if (up > 0.5 and not wet) if r['carried_by'] == 'hollows' else up < 0.5:
                bad.append('%s to %s (%s, a higher along %.0f%%)' % (r['a'], r['b'], r['carried_by'], 100 * up))
        return bad
    bad = sides(rules['borders'])
    ok('scree falls from the upper side, and hollows fill from the upper or the wetter side', not bad, '; '.join(bad))
    T = [r for r in rules['borders'] if r['carried_by'] in ('tongues', 'scarp')]
    turned = sides([dict(r, a=r['b'], b=r['a']) for r in T])
    ok('  negative: with a and b changed over they do not', len(turned) >= 0.8 * len(T), '%d of %d caught' % (len(turned), len(T)))

    # each border is a change, not a line
    _, d = partition(L, len(ids))
    worst, fewest, worst_hard, tested = (0.0, ''), (99, ''), 9.0, 0
    for r in rows:
        a, b = ids.index(r['a']), ids.index(r['b'])
        A, B = (L0 == a) & (other0 == b), (L0 == b) & (other0 == a)
        m = (A | B) & (d0 < 2400.0) & ((L == a) | (L == b))
        if (m & (d0 < 100.0)).sum() < 250 or r['carried_by'] == 'foot':      # under about 8 km of border; or the foot of a pit's wall, no region's border
            continue
        S = np.where(A, -d0, d0)[m]
        amp, size, soft = edge(rules, r)
        x, z = X[m] / size, Z[m] / size
        bn = np.clip((0.68 * vnoise(x + 5.1, z + 9.7, 3) + 0.32 * vnoise(x * 3.3 + 1.7, z * 3.3 + 4.9, 4) - 0.5) * 3.0, -1, 1)
        k = smooth(-soft, soft, np.where(L[m] == a, -d[m], d[m]) + amp * bn)
        step, mixed = change(k, S)
        hard, _ = change((L0[m] == b).astype(float), S)
        name = '%s to %s' % (r['a'], r['b'])
        worst, fewest, worst_hard, tested = max(worst, (step, name)), min(fewest, (mixed, name)), min(worst_hard, hard), tested + 1
    ok('no border changes by more than .30 in 60 m', worst[0] <= 0.30, '%d borders of over 8 km; the sharpest %s, %.2f' % (tested, worst[1], worst[0]))
    ok('and each has 3 or more mixed strips of 60 m', fewest[0] >= 3, 'fewest: %s, %d' % (fewest[1], fewest[0]))
    ok('  negative: the ruled lines as they are change all at once', worst_hard > 0.9, '%.2f at least' % worst_hard)

    # the carriers do what they say
    T = [r for r in rows if r['carried_by'] == 'tongues']

    def fans(Lx):
        """how much more dished the far ends of a's fans lie than the ground beside them, the same way out"""
        i, o = np.zeros(L.shape, bool), np.zeros(L.shape, bool)
        for r in T:
            a, b = ids.index(r['a']), ids.index(r['b'])
            m = (L0 == b) & (other0 == a) & (d0 > 300.0) & (d0 < r['run_m'])
            i |= m & (Lx == a)
            o |= m & (Lx == b) & (ndimage.uniform_filter((m & (Lx == a)).astype(float), 13) > 0.02)
        return float(D[i].mean() - D[o].mean()), i.sum() * CELL * CELL / 1e6
    down, km2 = fans(L)
    ok('the fans run down the hollows', down > 0.08, 'their ends dished by %.2f more than the ground beside, %.0f km2' % (down, km2))
    moved, _ = fans(shape(L0, H, np.roll(D, 41, 1), rules, X, Z, rows, ST))
    ok('  negative: with the hollows moved 2.6 km aside they do not', moved < 0.04, '%.2f' % moved)
    q = []
    rng = np.random.default_rng(5)
    for r in rows:
        if r['carried_by'] == 'hollows':
            a, b = ids.index(r['a']), ids.index(r['b'])
            band = (L0 == a) & (other0 == b) & (d0 < 1.5 * r['band_m'])
            took = band & (L == b)
            if took.sum() > 50 and (band & ~took).sum() > 50:
                v = D[band]
                pick = rng.permutation(v.size)[:int(took.sum())]
                q.append((float(D[took].mean() - D[band & ~took].mean()), float(v[pick].mean() - v.mean())))
    q = np.array(q)
    ok('what climbs by the hollows is in them', q[:, 0].min() > 0.25, '%d borders, dished by %.2f more at least' % (len(q), q[:, 0].min()))
    ok('  negative: as much ground taken at random is not', abs(q[:, 1]).max() < 0.1, '%.2f' % abs(q[:, 1]).max())

    # the year-round ice lies where the model has it
    ok('the committed frost line is this bake\'s', have.get('frost') == doc['frost'])
    ground = g['real']
    frozen = g['warm'] < 0.0
    up = np.repeat(np.repeat(g['frost'].astype(float) * FROST_STEP, FROST_CELL, 0), FROST_CELL, 1)
    wrong = frozen != (ground > up)
    ok('ground above the frost line is the ground the model keeps frozen', wrong.mean() < 0.03, '%.1f%% of the map' % (100 - 100 * wrong.mean()))
    off = max((float((wrong & (np.abs(g['warm']) > 4.0))[L == ids.index(k)].mean()), k) for k, b in rules['biomes'].items() if b['ice_m'] == 'climate')
    ok('and in no biome that takes it is more than a hundredth of the ground wrong by over 4 C', off[0] < 0.01, 'worst: %s, %.1f%%' % (off[1], 100 * off[0]))
    if 'copper_glacier' not in ids:
        print('%d failed' % len(fails))
        return 1 if fails else 0
    m = (L == ids.index('copper_glacier')) & frozen
    bare = float((ground[m] < up[m] + 1000.0).mean())
    ok('  negative: with the line 1,000 m higher, as first guessed for the Copper Glacier, a third of its ice would be missing', bare > 0.33,
       '%.0f%% of its %.0f km2' % (100 * bare, m.sum() * CELL * CELL / 1e6))
    print('%d failed' % len(fails))
    return 1 if fails else 0


if __name__ == '__main__':
    if '--check' in sys.argv:
        sys.exit(check())
    bake()
