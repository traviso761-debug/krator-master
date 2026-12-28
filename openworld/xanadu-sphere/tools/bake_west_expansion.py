#!/usr/bin/env python3
"""GREATER XANADU'S WEST EXPANSION (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md): the Rift, the rift rim (north and south),
the Labyrinth, the Copper Glacier and the Firebliss Range, baked as drawn tiles of Greater Xanadu's own drawn world and merged
into it. The SE expansion's bake (bake_se_expansion.py) run for other regions: the same frame, grid, land function
(XG.Land.raw at 160 m), one-level-a-lake rule, seams and notch relaxing; this file holds only what differs.

    python openworld/xanadu-sphere/tools/bake_west_expansion.py              real grid (cached), every new tile, stitch, merge
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --tiles=a:b  a slice of the tile list (a tile on disk is kept)
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --index-only pins or lakes changed: no tile touched
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --clim-only  the tiles' climate bytes rewritten (the lithology changed)
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --merge      only the merge into godot/data/xanadu-drawn/
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --check      the checks on the merged bake, each with its negative
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --plan       the tile list and the regions' drawn boxes, nothing baked

Writes godot/data/xanadu-drawn-west/ (git-ignored) and merges into godot/data/xanadu-drawn/ under the index key
"west_expansion" (ids "gxw."). WHAT DIFFERS FROM THE SE EXPANSION:
  - the tiles: every 16 km tile that one of the six regions' outlines covers and that neither Greater Xanadu nor another
    expansion has baked (the regions' bounding box would add eight empty corner tiles);
  - the fixed neighbours: Greater Xanadu's own tiles AND every other expansion's (the SE one's): none of them is moved, the
    seam is feathered into the new tile alone;
  - the lithology (WestLand): Greater Xanadu's one five-class palette, sorted by region: the Rift and its rims as Greater
    Xanadu's own Land.litho (the same volcanic country), the Labyrinth's canyon maze red rock walls over pale floors, the
    Firebliss Range dark lava and red scoria, the Copper Glacier's ground pale till under dark faces;
  - the land past the scale model's west edge (px 0, drawn x about -325 km) is made up here (EdgeLand): the model is not changed;
  - the real grid is cut at px 790 east (Greater Xanadu's own tiles start there; the margin of the easternmost new tiles
    is inside).
"""
import json
import math
import os
import shutil
import sys
import time
import zlib

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_se_expansion as SE          # noqa: E402
sys.argv = _argv
BD, BC, BS, XG = SE.BD, SE.BC, SE.BS, SE.XG
ROOT, GX, K, TILE, TCELL, CCELL = SE.ROOT, SE.GX, SE.K, SE.TILE, SE.TCELL, SE.CCELL

OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-west')
WORK = os.path.join(OUT, '_work')
REGIONS = {'rift': 'rift', 'rift-rim-n': 'rift rim N', 'rift-rim-s': 'rift rim S', 'labyrinth': 'Labyrinth',
           'copper-glacier': 'copper glacier', 'firebliss': 'Firebliss Range'}
NEIGHBOURS = {'the-rift': 'The Rift', 'w-rift-highland': 'w rift highland', 'fellgangs': 'Fellgangs',
              'tungang': 'Tungang Union', 'kimr': 'Kimr', 'xanadu': 'xanadu', 'lizardmen': 'Lizardmen',
              'trigemini': 'Trigemini Pass', 'sw-outer-wall': 'SW outer wall', 'dalab': 'Realm of Dalab',
              'godshearth': 'godshearth'}
PINS_JSON = os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'west-expansion-pins.json')
ID = 'gxw'
KEY = 'west_expansion'
REAL_EAST_PX = 790.0
LITHO_V = 'gxw v1'

# the SE bake's functions read these names from their own module
SE.OUT, SE.WORK, SE.REGIONS, SE.NEIGHBOURS, SE.PINS_JSON, SE.ID = OUT, WORK, REGIONS, NEIGHBOURS, PINS_JSON, ID
report = SE.report


def fixed_tiles(idx=None):
    """the tiles this bake never moves: every tile of the drawn index that is not this expansion's"""
    idx = idx or SE.gx_index()
    mine = {tuple(t) for t in (idx.get(KEY) or {}).get('tiles', [])}
    return {tuple(t) for t in idx['tile']['list']} - mine


SE.gx_own_tiles = fixed_tiles


def _real_box(P):
    x0, z0, x1, z1 = _real_box0(P)
    xe, _ = SE.px_to_real(REAL_EAST_PX, 0.0)
    return x0, z0, min(x1, float(xe)), z1


_real_box0 = SE.real_box
SE.real_box = _real_box


def region_tiles(W, P):
    """the tiles the regions' outlines cover: each polygon's px lattice points inside it, drawn"""
    from matplotlib.path import Path
    out = set()
    for k in REGIONS:
        poly = np.array(P[k], float)
        a, b = poly.min(0), poly.max(0)
        gx, gy = np.meshgrid(np.arange(math.floor(a[0]), math.ceil(b[0]) + 1, 2.0), np.arange(math.floor(a[1]), math.ceil(b[1]) + 1, 2.0))
        pts = np.c_[gx.ravel(), gy.ravel()]
        pts = pts[Path(poly).contains_points(pts)]
        x, z = SE.px_to_real(pts[:, 0], pts[:, 1])
        d = W.forward(x, z)
        out |= set(zip(np.floor(d[0] / TILE).astype(int).tolist(), np.floor(d[1] / TILE).astype(int).tolist()))
        ox, oz = SE.outline(W, P[k])
        out |= set(zip(np.floor(ox / TILE).astype(int).tolist(), np.floor(oz / TILE).astype(int).tolist()))
    return out


def new_tiles(W, P):
    fx = fixed_tiles()
    return sorted([t for t in region_tiles(W, P) if t not in fx], key=lambda t: (t[1], t[0]))


SE.new_tiles = new_tiles


# ------------------------------------------------------------------------------------------------------------ the lithology
_RM = {}


def region_masks():
    """each own region's polygon as a px raster (the model's canvas)"""
    if _RM:
        return _RM
    from PIL import Image, ImageDraw
    P = SE.polygons()
    L = XG.land()
    h, w = L.E.shape
    for k in REGIONS:
        im = Image.new('L', (w, h), 0)
        ImageDraw.Draw(im).polygon([tuple(p) for p in P[k]], fill=255)
        _RM[k] = ndimage.gaussian_filter(np.asarray(im, np.float32) / 255.0, 2.0)
    return _RM


def region_w(key, X, Z):
    m = region_masks()[key]
    return ndimage.map_coordinates(m, [XG.ORIGIN_PX[1] + np.asarray(Z) / XG.M, XG.ORIGIN_PX[0] + np.asarray(X) / XG.M], order=1, mode='nearest')


# ------------------------------------------------------------------------------------------------ the land past the map's edge
# The scale model's canvas stops at px 0 (drawn x about -325 km), and XG.Land clamps to its edge column: every column past it
# was the same one, 11 km of east-west streaks in (-21,-7) and (-21,-6) (found 2026-12-23). The model itself is not changed:
# this bake lengthens its own copy of the rasters by EDGE_PAD made-up columns, and the land past EDGE_PX (the real grid's
# west edge) is read off that copy with XG.Land's own relief. East of EDGE_PX every value is the model's, as before.
EDGE_PX = 8.0                   # the real grid starts here (38, Firebliss's west point, less REAL_PAD_PX)
EDGE_PAD = 260                  # px: the wide layer's west edge is at about px -213
EDGE_V = 'edge v1'
# the made-up relief's octaves (wavelength in px, amplitude in real metres): the model's own over its first 20 columns
EDGE_OCT = ((48.0, 950.0), (24.0, 620.0), (12.0, 360.0), (6.0, 90.0))


def _edge_noise(px, py, wl, seed):
    """value noise in -0.5..0.5 on a lattice turned off the map's axes (an unturned one draws its own rows and columns)"""
    a = 0.55 + 0.7 * seed
    u, v = px * math.cos(a) - py * math.sin(a), px * math.sin(a) + py * math.cos(a)
    return XG.EB.vnoise(u / wl + 7.3 * seed, v / wl - 3.1 * seed, XG.SEED + 900 + seed) - 0.5


def _lengthen(A, amp):
    """EDGE_PAD columns before A's first: the edge column's shape along the map, blurred more the further out it is carried,
    plus AMP (rows x EDGE_PAD, zero at the edge)"""
    e = A[:, :3].mean(1)
    d = np.arange(EDGE_PAD, 0, -1).astype(float)             # px past the edge, west to east
    sig = [0.0, 2.0, 5.0, 12.0, 28.0]
    B = np.stack([e] + [ndimage.gaussian_filter1d(e, q, mode='nearest') for q in sig[1:]], 1)
    t = np.interp(0.55 * d, sig, np.arange(len(sig)))
    k = np.clip(t.astype(int), 0, len(sig) - 2)
    base = B[:, k] * (1.0 - (t - k)) + B[:, k + 1] * (t - k)
    base += (A[:, :1] - e[:, None]) * np.exp(-d / 2.0)       # the edge column itself where they meet
    return np.concatenate([base + amp, A], 1)


class EdgeLand(XG.Land):
    """XG.Land on rasters lengthened west (in the sphere's frame, as XG.Land)"""

    def __init__(self):
        L = XG.land()
        self.__dict__.update(L.__dict__)
        self.__dict__.pop('_lvd', None)
        L.water_level(np.zeros(1), np.zeros(1))
        self._lvd = np.pad(L._lvd, ((0, 0), (EDGE_PAD, 0)), constant_values=-1e4)      # no lake past the edge
        E = np.asarray(L.E, float)
        d = np.arange(EDGE_PAD, 0, -1).astype(float)
        px, py = np.meshgrid(-d, np.arange(E.shape[0]).astype(float))
        n = np.zeros(px.shape)
        for q, (wl, a) in enumerate(EDGE_OCT):
            v = _edge_noise(px, py, wl, q + 1)
            n += a * (0.45 - 1.9 * np.abs(v) if q % 2 else 1.7 * v)                    # ridges on every other octave
        ease = 1.0 - np.exp(-(d / 9.0) ** 2)                      # flat at the edge: no crease there
        g = ndimage.gaussian_filter1d(E[:, 0] - E[:, 12], 10.0, mode='nearest') / 12.0  # the ground's rise toward the edge
        amp = n * ease + g[:, None] * 9.0 * (1.0 - np.exp(-d / 9.0))
        self.E = _lengthen(E, amp)
        over = self.E[:, :EDGE_PAD] - _lengthen(E, 0.0)[:, :EDGE_PAD]
        self.TM = _lengthen(np.asarray(L.TM, float), -XG.LAPSE * over)                 # the air cools as the ground rises
        wet = 1.0 + 0.5 * _edge_noise(px, py, 30.0, 7) * ease
        self.RAIN = _lengthen(np.asarray(L.RAIN, float), 0.0)
        self.RAIN[:, :EDGE_PAD] *= wet

    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [XG.ORIGIN_PX[1] + np.asarray(Z) / XG.M, XG.ORIGIN_PX[0] + EDGE_PAD + np.asarray(X) / XG.M],
                                       order=1, mode='nearest')

    def base(self, X, Z):
        px, py = XG.ORIGIN_PX[0] + EDGE_PAD + np.asarray(X) / XG.M, XG.ORIGIN_PX[1] + np.asarray(Z) / XG.M
        return XG.EB.bicubic(self.E, np.clip(px, 2, self.E.shape[1] - 3), np.clip(py, 2, self.E.shape[0] - 3))

    def water_level(self, X, Z):
        return ndimage.map_coordinates(self._lvd, [XG.ORIGIN_PX[1] + np.asarray(Z) / XG.M, XG.ORIGIN_PX[0] + EDGE_PAD + np.asarray(X) / XG.M],
                                       order=0, mode='nearest')


_E = {}


def edge_land():
    if 'L' not in _E:
        _E['L'] = EdgeLand()
    return _E['L']


def edge_grid():
    """the ground past EDGE_PX beside the real grid (its rows and cell), and its climate at CLIM_CELL: cached in
    _work/edge_*.npy by EDGE_V, the lithology's version and the model's own first columns"""
    if 'h' in _E:
        return _E
    import hashlib
    G = SE.real_grid()
    x1, z0, z1 = G['box'][0], G['box'][1], G['box'][3]
    nx = int((EDGE_PX + EDGE_PAD - 6) * XG.M / CLIM_CELL)
    x0 = x1 - nx * CLIM_CELL
    L = edge_land()
    want = {'v': EDGE_V, 'litho': LITHO_V, 'x0': x0, 'box': list(G['box']), 'cell': SE.REAL_CELL,
            'model': hashlib.sha1(np.round(XG.land().E[:, :16], 2).tobytes()).hexdigest()}
    ph, pc, pm = (os.path.join(WORK, q) for q in ('edge_h.npy', 'edge_clim.npy', 'edge.json'))
    if not (all(os.path.exists(q) for q in (ph, pc, pm)) and json.load(open(pm, encoding='utf-8')) == want):
        t0 = time.time()
        # the last column is the real grid's own first
        xs = x1 - np.arange(int(round((x1 - x0) / SE.REAL_CELL)), -1, -1) * SE.REAL_CELL
        zs = z0 + np.arange(G['h'].shape[0]) * SE.REAL_CELL
        H = np.empty((len(zs), len(xs)), np.float32)
        for r in range(0, len(zs), 64):
            X, Z = np.meshgrid(xs, zs[r:r + 64])
            H[r:r + 64] = XG.chunked(L.raw, X, Z)
        np.save(ph, H)
        X, Z = np.meshgrid(x0 + np.arange(nx + 1) * CLIM_CELL, z0 + np.arange(int(round((z1 - z0) / CLIM_CELL)) + 1) * CLIM_CELL)
        Hc = ndimage.map_coordinates(H, [(Z - z0) / SE.REAL_CELL, (X - xs[0]) / SE.REAL_CELL], order=1, mode='nearest')
        np.save(pc, XG.clim_bytes(WestLand(L), X, Z, Hc, 0.8))
        json.dump(want, open(pm, 'w', encoding='utf-8'))
        print('  the land past the map\'s edge: %d x %d cells (%.0f s)' % (len(xs), len(zs), time.time() - t0), flush=True)
    H = np.load(ph)
    _E.update(h=H, c=np.load(pc), hx0=x1 - (H.shape[1] - 1) * SE.REAL_CELL, x0=x0, x1=x1, z0=z0, z1=z1)
    return _E


CLIM_CELL = SE.CLIM_CELL
_real_h0, _real_clim0 = SE.real_h, SE.real_clim


def real_h(xs, zs):
    """SE.real_h; past EDGE_PX the lengthened land: its grid beside the real grid's rows, its base north and south of them"""
    xs, zs = np.asarray(xs, float).ravel(), np.asarray(zs, float).ravel()
    x1 = SE.real_grid()['box'][0]
    past = xs < x1
    if not past.any():
        return _real_h0(xs, zs)
    G = edge_grid()
    h = np.empty(xs.shape)
    if (~past).any():
        h[~past] = _real_h0(xs[~past], zs[~past])
    m = past & (zs >= G['z0']) & (zs <= G['z1'])
    if m.any():
        h[m] = ndimage.map_coordinates(G['h'], [(zs[m] - G['z0']) / SE.REAL_CELL, (xs[m] - G['hx0']) / SE.REAL_CELL], order=1, mode='nearest')
    m = past & ~m
    if m.any():
        h[m] = edge_land().base(xs[m], zs[m])
    return h


def real_clim(xs, zs):
    out = _real_clim0(xs, zs)
    xs, zs = np.asarray(xs, float), np.asarray(zs, float)
    past = xs < SE.real_grid()['box'][0]
    if past.any():
        G = edge_grid()
        fj, fi = (zs[past] - G['z0']) / CLIM_CELL, (xs[past] - G['x0']) / CLIM_CELL
        for q in range(10):
            out[past, q] = np.clip(np.round(ndimage.map_coordinates(G['c'][..., q].astype(np.float32), [fj, fi], order=0 if q == 2 else 1,
                                                                    mode='nearest')), 0, 255)
    return out


SE.real_h, SE.real_clim = real_h, real_clim


class WestLand:
    """XG.Land's climate; the lithology in Greater Xanadu's five palette classes (u < 0.26 dark rock, < 0.46 weathered rock
    and scree, < 0.66 pale floors, < 0.84 red, else sand), by region (the module's docstring)"""

    def __init__(self, land=None):
        self.L = land or XG.land()

    def climate(self, X, Z, H):
        return self.L.climate(X, Z, H)

    def litho(self, X, Z, H, slope):
        L = self.L
        lvl = L.water_level(X, Z)
        v1, v2, v3 = XG.vn(X, Z, 900.0, 81), XG.vn(X, Z, 3800.0, 82), XG.vn(X, Z, 2400.0, 83)
        u = L.litho(X, Z, H, slope)                                             # the Rift and its rims: Greater Xanadu's own
        shore = (H - lvl) < 14.0
        # the Labyrinth: red rock walls and benches, pale wash floors, dark varnish on the sheerest faces
        lab = region_w('labyrinth', X, Z) > 0.5
        ul = 0.75 + 0.0 * v1
        ul = np.where(slope < 0.10, 0.56 + 0.08 * v1, ul)
        ul = np.where((slope < 0.04) & (v2 > 0.25), 0.92, ul)
        ul = np.where((slope > 0.20) & (slope < 0.45) & (v3 > 0.22), 0.36 + 0.08 * v1, ul)
        ul = np.where(slope > 0.80, 0.14 + 0.08 * v1, ul)
        u = np.where(lab & ~shore, ul, u)
        # the Firebliss Range: dark lava, red scoria on the cones' slopes, weathered ash on the gentle ground
        fb = region_w('firebliss', X, Z) > 0.5
        uf = 0.13 + 0.08 * v1
        uf = np.where((slope > 0.16) & (slope < 0.55) & (v3 > -0.05), 0.76, uf)
        uf = np.where((slope < 0.12) & (v2 > 0.05), 0.36 + 0.08 * v1, uf)
        u = np.where(fb & ~shore, uf, u)
        # the Copper Glacier: pale till and outwash on the gentle ground, dark faces, weathered scree between
        cg = region_w('copper-glacier', X, Z) > 0.5
        uc = 0.36 + 0.08 * v1
        uc = np.where(slope < 0.14, 0.58 + 0.06 * v1, uc)
        uc = np.where(slope > 0.50, 0.14 + 0.08 * v1, uc)
        u = np.where(cg & ~shore, uc, u)
        return np.clip(u, 0, 1)


SE.SELand = WestLand
_clim_grid0 = SE.clim_grid


def clim_grid():
    """SE.clim_grid, its cache keyed by this lithology's version"""
    p = os.path.join(WORK, 'real_clim.json')
    vp = os.path.join(WORK, 'real_clim.litho')
    if os.path.exists(p) and (not os.path.exists(vp) or open(vp).read().strip() != LITHO_V):
        os.remove(p)
        SE._G.pop('c', None)
    G = _clim_grid0()
    with open(vp, 'w') as f:
        f.write(LITHO_V)
    return G


SE.clim_grid = clim_grid


def rewrite_clim(tiles):
    """the tiles' climate bytes again (the lithology changed): no ground touched"""
    nc = int(round(TILE / CCELL)) + 1
    for (i, j) in tiles:
        D = SE.SEWorld(K, TCELL, SE.tile_block(i, j))
        SC, TC = BD._tile_grid(i, j)
        x, z, _ = D.u_to_x(SC, TC)
        C = SE.real_clim(x, z).reshape(nc, nc, 10)
        SE._write(os.path.join(OUT, 'tiles', 't_%d_%d_c.z' % (i, j)), zlib.compress(np.ascontiguousarray(C).tobytes(), 6))
        print('  tile %d,%d: climate rewritten' % (i, j), flush=True)


# ---------------------------------------------------------------------------------------------------------------- the index
MASK_CELL = 256.0
MASK_CODES = ['', 'rift-rim', 'rift', 'labyrinth', 'copper-glacier', 'firebliss']     # a later region wins where two overlap


def region_mask(W, P, tiles):
    """WHICH REGION A POINT IS IN (the flowers' and the stations' gate, Godot: xanadu/xa_west.gd): a byte a MASK_CELL of the
    expansion's own tiles' box, drawn frame: MASK_CODES' index, 0 outside every region and outside the expansion's tiles"""
    import base64
    from matplotlib.path import Path
    i0, i1 = min(t[0] for t in tiles), max(t[0] for t in tiles)
    j0, j1 = min(t[1] for t in tiles), max(t[1] for t in tiles)
    x0, z0 = i0 * TILE, j0 * TILE
    nx, nz = int((i1 - i0 + 1) * TILE / MASK_CELL), int((j1 - j0 + 1) * TILE / MASK_CELL)
    gx, gz = np.meshgrid(x0 + (np.arange(nx) + 0.5) * MASK_CELL, z0 + (np.arange(nz) + 0.5) * MASK_CELL)
    pts = np.c_[gx.ravel(), gz.ravel()]
    code = np.zeros(nx * nz, np.uint8)
    # the rim's own stations (the Ledge, the pass) stand on the model's "w rift highland", and the Labyrinth's gate in the
    # Kimr's polygon just east of the Labyrinth's: both are those biomes' country, under the regions proper
    for key, c in (('w-rift-highland', 1), ('rift-rim-n', 1), ('rift-rim-s', 1), ('kimr', 3), ('rift', 2), ('labyrinth', 3),
                   ('copper-glacier', 4), ('firebliss', 5)):
        a, b = SE.outline(W, P[key], n=6)
        code[Path(np.c_[a, b]).contains_points(pts)] = c
    own = np.zeros(nx * nz, bool)
    ti, tj = np.floor(pts[:, 0] / TILE).astype(int), np.floor(pts[:, 1] / TILE).astype(int)
    for (i, j) in tiles:
        own |= (ti == i) & (tj == j)
    code[~own] = 0
    return {'x0': x0, 'z0': z0, 'cell': MASK_CELL, 'nx': nx, 'nz': nz, 'codes': MASK_CODES,
            'cells': {MASK_CODES[c]: int((code == c).sum()) for c in range(1, len(MASK_CODES))},
            'z': base64.b64encode(zlib.compress(code.tobytes(), 9)).decode('ascii')}


def write_own_index(W, tr):
    P = SE.polygons()
    done = SE.tiles_on_disk()
    lakes, rivers = [], []
    for (i, j) in done:
        p = os.path.join(WORK, 'tile_%d_%d.json' % (i, j))
        if os.path.exists(p):
            r = json.load(open(p, encoding='utf-8'))
            lakes += r['lakes']
            for q, rv in enumerate(r['rivers']):
                rivers.append(dict(rv, id='%s.river.%d.%d.%d' % (ID, i, j, q)))
    dry, kept = 0, []
    for L_ in lakes:
        ii, jj = int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))
        A = SE.tile_h(ii, jj)
        if A is not None:
            hc = float(BD.sample_grid(A, ii * TILE, jj * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
            if hc > L_['level'] + 2.0:
                dry += 1
                continue
        kept.append(L_)
    if dry:
        print('  %d lake rows over dry ground dropped (of %d)' % (dry, len(lakes)), flush=True)
    kept = SE.water_ids(kept, ID)
    regions = {}
    for key, poly in P.items():
        a, b = SE.outline(W, poly, n=6)
        regions[key] = {'name': REGIONS.get(key) or NEIGHBOURS.get(key), 'px': poly, 'own': key in REGIONS,
                        'drawn': [[round(float(u), 1), round(float(v), 1)] for u, v in zip(a, b)]}
    M_ = SE.model_water()
    doc = {'format': 'krator-gx-west-expansion', 'version': 1, 'from': 'openworld/xanadu-sphere/tools/bake_west_expansion.py',
           'plan': 'openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md', 'k': K, 'range': list(tr),
           'tiles': [[i, j] for i, j in done], 'lakes': kept,
           'rivers': [{'id': r['id'], 'name': r['name'], 'w': BD.RIVER_W, 'pts': [[p[0], p[1]] for p in r['pts']],
                       'bed': [p[2] for p in r['pts']]} for r in rivers],
           'water_rule': {'one_level_a_lake': True, 'waters': M_['waters'], 'multi_level_waters': M_['multi']},
           'regions': regions, 'pins': SE.pins(W), 'region_mask': region_mask(W, P, done)}
    doc['surface_mask'] = surface_mask(W, doc['region_mask'], done)
    doc['lava'] = lava_mask(W, done, kept)
    os.makedirs(OUT, exist_ok=True)
    SE._write(os.path.join(OUT, 'index.json'), json.dumps(doc, ensure_ascii=False).encode('utf-8'))
    print('wrote godot/data/xanadu-drawn-west: %d tiles, %d lake rows, %d river runs, %d pins' % (
        len(done), len(kept), len(rivers), len(doc['pins'])), flush=True)
    return doc


# ----------------------------------------------------------------------------------- the surface: rock, ice and the lava
SURF_CELL = 128.0
VENT_PX = (298.0, 1286.0)       # the Copper-Fissure Vent: the one open vent of the range (biomes/firebliss/PLAN.md sections 5
                                # and 7: the other cones only degas)
LAVA_CELL = 8.0
LAVA_N = 512
LAVA_RUN = 1700.0               # drawn metres of flow down the flank from the fissure


def _real_lattice(W, x0, z0, nx, nz, cell, step):
    """the real point of each node of a drawn grid: the inverse map on a coarse lattice, cubic between"""
    a = np.arange(0.0, nx * cell + step, step)
    b = np.arange(0.0, nz * cell + step, step)
    SG, TG = np.meshgrid(x0 + a, z0 + b)
    x, z = W.inverse(SG.ravel(), TG.ravel())
    jj, ii = np.meshgrid((np.arange(nz) + 0.5) * cell / step, (np.arange(nx) + 0.5) * cell / step, indexing='ij')
    return [ndimage.map_coordinates(np.asarray(q).reshape(SG.shape), [jj, ii], order=3, mode='nearest') for q in (x, z)]


def surface_mask(W, mask, tiles):
    """WHAT LIES ON THE GROUND (godot/esper/es_ground.gdshader west_*, xanadu/xa_west.gd): three bytes a SURF_CELL over the
    region mask's box. R: the bare-rock country (the Rift and its rims), feathered. G: the ice, by the climate: where the
    model's warm month, at the drawn ground's own height, stays under freezing (EF), in the Copper Glacier's and Firebliss's
    country; the warm calderas and the tarn's shore melt out by the same rule. B: the Copper Glacier's country (its ice is veined
    with malachite and azurite: biomes/copperglacier/PLAN.md)"""
    import base64
    x0, z0 = mask['x0'], mask['z0']
    code = np.frombuffer(zlib.decompress(base64.b64decode(mask['z'])), np.uint8).reshape(mask['nz'], mask['nx'])
    nx = int(round((max(t[0] for t in tiles) + 1) * TILE - x0) / SURF_CELL)
    nz = int(round((max(t[1] for t in tiles) + 1) * TILE - z0) / SURF_CELL)
    # the region code at each surface cell's centre (the region grid's last half cell is cut off: its edge cell stands in)
    big = code[np.minimum(((np.arange(nz) + 0.5) * SURF_CELL / MASK_CELL).astype(int), mask['nz'] - 1)][
        :, np.minimum(((np.arange(nx) + 0.5) * SURF_CELL / MASK_CELL).astype(int), mask['nx'] - 1)]

    def feather(m, cells):
        return ndimage.gaussian_filter(m.astype(np.float32), cells)
    rock = feather((big == 1) | (big == 2), 3.0)
    cold = feather((big == 4) | (big == 5), 2.0)
    copper = feather(big == 4, 4.0)
    X, Z = _real_lattice(W, x0, z0, nx, nz, SURF_CELL, 1024.0)
    L = XG.land()
    D = XG.P.load()
    tw = XG.P.raster(D, 'tw', 'L').astype(float) - 90.0
    warm = L.model(tw, X, Z) - L.model(L.TM, X, Z)          # the warm month over the year's mean
    tm = np.full((nz, nx), 99.0)
    k = int(round(TILE / SURF_CELL))
    st = int(round(SURF_CELL / CCELL))
    nc = int(round(TILE / CCELL)) + 1
    for (i, j) in tiles:
        c = np.frombuffer(zlib.decompress(open(os.path.join(OUT, 'tiles', 't_%d_%d_c.z' % (i, j)), 'rb').read()), np.uint8)
        t = ndimage.uniform_filter(c.reshape(nc, nc, 10)[..., 1].astype(np.float32) / 4.0 - 40.0, st)[st // 2::st, st // 2::st][:k, :k]
        a, b = int(round((j * TILE - z0) / SURF_CELL)), int(round((i * TILE - x0) / SURF_CELL))
        tm[a:a + k, b:b + k] = t
    tl = tm + warm
    ice = np.clip((0.75 - tl) / 1.5, 0.0, 1.0) * np.clip((cold - 0.15) / 0.5, 0.0, 1.0)
    ice[tm > 90.0] = 0.0
    # Firebliss's plateau is tundra and ash (ET): its ice caps stand over about 5.1 km of the model's ground (its plan, section 4)
    cap = np.clip((L.model(L.E, X, Z) - 4950.0) / 300.0, 0.0, 1.0)
    ice *= 1.0 - (1.0 - cap) * np.clip(feather(big == 5, 2.0) * 2.0 - 0.5, 0.0, 1.0)
    ice = ndimage.gaussian_filter(ice, 0.8)
    share = {MASK_CODES[c]: round(float((ice[big == c] > 0.5).mean()), 3) for c in range(1, 6)}
    print('  the ice\'s share by region: %s' % share, flush=True)
    b2 = np.stack([np.clip(np.round(q * 255), 0, 255) for q in (rock, ice, copper)], -1).astype(np.uint8)
    return {'x0': x0, 'z0': z0, 'cell': SURF_CELL, 'nx': nx, 'nz': nz, 'channels': ['rock', 'ice', 'copper'], 'ice_share': share,
            'z': base64.b64encode(zlib.compress(b2.tobytes(), 9)).decode('ascii')}


def lava_mask(W, tiles, lakes):
    """THE COPPER-FISSURE VENT'S LAVA (two bytes a LAVA_CELL round the vent, drawn frame): R the melt's cover, G how far it has
    crusted (0 the open vent, 1 the flow's toe). The crater's floor holds a small lake; a fissure low on the outer flank
    feeds one flow, which runs down the baked ground by its own drainage (a priority flood from the lowest ground, so the
    line never climbs), widening as it slows, and stops short of any water"""
    import base64
    import heapq
    x, z = SE.px_to_real(*VENT_PX)
    d = W.forward(np.array([float(x)]), np.array([float(z)]))
    vx, vz = float(d[0][0]), float(d[1][0])
    n = LAVA_N
    x0 = math.floor((vx - n * LAVA_CELL / 2) / TCELL) * TCELL
    z0 = math.floor((vz - n * LAVA_CELL / 2) / TCELL) * TCELL
    have = {tuple(t) for t in tiles}
    gx, gz = np.meshgrid(x0 + (np.arange(n) + 0.5) * LAVA_CELL, z0 + (np.arange(n) + 0.5) * LAVA_CELL)
    H = np.full((n, n), np.nan)
    ti, tj = np.floor(gx / TILE).astype(int), np.floor(gz / TILE).astype(int)
    for (i, j) in set(zip(ti.ravel().tolist(), tj.ravel().tolist())):
        if (i, j) not in have:
            continue
        m = (ti == i) & (tj == j)
        H[m] = BD.sample_grid(SE.tile_h(i, j), i * TILE, j * TILE, TCELL, gx[m], gz[m])
    if np.isnan(H).any():
        raise SystemExit('the vent\'s ground is not all on the west\'s tiles')
    # the crater: the lowest ground within 160 m of the vent, inside a rim
    rv = np.hypot(gx - vx, gz - vz)
    q = int(np.argmin(np.where(rv < 160.0, H, np.inf)))
    cj, ci = divmod(q, n)
    # the spill: the lowest level at which the crater's floor drains out of a 420 m disc
    lev = np.full((n, n), np.inf)
    prev = np.full((n, n, 2), -1, int)
    lev[cj, ci] = H[cj, ci]
    pq = [(H[cj, ci], cj, ci)]
    out = None
    while pq:
        lv, j, i = heapq.heappop(pq)
        if lv > lev[j, i]:
            continue
        if math.hypot(j - cj, i - ci) * LAVA_CELL > 420.0:
            out = (j, i)
            break
        for dj, di in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            a, b = j + dj, i + di
            if 0 <= a < n and 0 <= b < n and max(lv, H[a, b]) < lev[a, b]:
                lev[a, b] = max(lv, H[a, b])
                prev[a, b] = (j, i)
                heapq.heappush(pq, (lev[a, b], a, b))
    spill = float(lev[out])
    path = [out]
    while tuple(prev[path[-1]]) != (-1, -1):
        path.append(tuple(int(v) for v in prev[path[-1]]))
    path = path[::-1]
    top = max(range(len(path)), key=lambda k_: H[path[k_]])
    # the crater's lake: the floor flooded a third of the way to the spill, 9 m at most
    level = float(H[cj, ci]) + min(9.0, max(2.0, (spill - float(H[cj, ci])) / 3.0))
    lab, _ = ndimage.label(H < level)
    lake = (lab == lab[cj, ci]) & (rv < 420.0)
    # the fissure: on the spill's outer side, 60 m or more down the flank from its brink
    st = next((path[k_] for k_ in range(top, len(path)) if (k_ - top) * LAVA_CELL >= 60.0), path[-1])
    # the flow's line: from the fissure to the lowest ground in reach, by the least climb (max level first, then length)
    wet = np.zeros((n, n), bool)
    for L_ in lakes:
        b = L_['box']
        wet |= (gx > b[0] - 60) & (gx < b[2] + 60) & (gz > b[1] - 60) & (gz < b[3] + 60)
    line, seen, cur, run = [st], {st}, st, 0.0
    F = ndimage.gaussian_filter(H, 1.5)
    # drained: every cell's way down off the block, its pits filled (Barnes' priority flood), so a hollow never ends the flow
    Fd = F.copy()
    done = np.zeros((n, n), bool)
    to = np.full((n, n, 2), -1, int)
    pq = []
    for k_ in range(n):
        for e in ((0, k_), (n - 1, k_), (k_, 0), (k_, n - 1)):
            if not done[e]:
                done[e] = True
                heapq.heappush(pq, (Fd[e], e[0], e[1]))
    while pq:
        lv, j, i = heapq.heappop(pq)
        for dj, di in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            a, b = j + dj, i + di
            if 0 <= a < n and 0 <= b < n and not done[a, b]:
                done[a, b] = True
                to[a, b] = (j, i)
                Fd[a, b] = max(lv, F[a, b])
                heapq.heappush(pq, (Fd[a, b], a, b))
    while run < LAVA_RUN:
        nxt = tuple(int(v) for v in to[cur])
        if nxt == (-1, -1) or wet[nxt] or lake[nxt] or min(nxt) < 12 or max(nxt) > n - 13:
            break
        run += LAVA_CELL * math.hypot(nxt[0] - cur[0], nxt[1] - cur[1])
        line.append(nxt)
        cur = nxt
    P = np.array(line, float)
    P = np.c_[ndimage.gaussian_filter1d(P[:, 0], 3.0, mode='nearest'), ndimage.gaussian_filter1d(P[:, 1], 3.0, mode='nearest')]
    s = np.r_[0.0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))] * LAVA_CELL
    cover = np.where(lake, 1.0, 0.0)
    cool = np.where(lake, 0.12, 1.0)
    jj, ii = np.mgrid[0:n, 0:n]
    best = np.full((n, n), np.inf)
    for (pj, pi), sk in zip(P, s):
        f = sk / max(s[-1], 1.0)
        # a channel near the fissure, a lobe at the toe; the edge wanders by the run
        half = 13.0 + 20.0 * f + 5.0 * math.sin(sk / 47.0) + 3.0 * math.sin(sk / 19.0 + 1.0)
        dd = np.hypot(jj - pj, ii - pi) * LAVA_CELL / half
        near = dd < best
        best = np.where(near, dd, best)
        cool = np.where(near & (dd < 1.6) & ~lake, 0.10 + 0.90 * f ** 0.8, cool)
    cover = np.maximum(cover, np.clip((1.35 - best) / 0.7, 0.0, 1.0))
    cover = np.clip(ndimage.gaussian_filter(cover, 0.7), 0, 1)
    b2 = np.stack([np.round(cover * 255), np.round(np.clip(cool, 0, 1) * 255)], -1).astype(np.uint8)
    drop = float(H[line[0]] - H[line[-1]])
    climb = max([0.0] + [float(F[line[k_ + 1]] - F[line[k_]]) for k_ in range(len(line) - 1)])
    print('  the vent at drawn %.0f,%.0f: crater floor %.0f m, spill %.0f m, lake %.0f m2 at %.0f m; the flow %.0f m long, %.0f m down (worst step up %.1f m)' % (
        vx, vz, H[cj, ci], spill, lake.sum() * LAVA_CELL ** 2, level, s[-1], drop, climb), flush=True)
    return {'x0': x0, 'z0': z0, 'cell': LAVA_CELL, 'nx': n, 'nz': n, 'channels': ['cover', 'cooled'], 'vent_px': list(VENT_PX),
            'vent': [round(vx, 1), round(vz, 1)], 'level': round(level, 1), 'spill': round(spill, 1),
            'line': [[round(x0 + (p[1] + 0.5) * LAVA_CELL, 1), round(z0 + (p[0] + 0.5) * LAVA_CELL, 1)] for p in P[::4]],
            'run_m': round(float(s[-1]), 0), 'drop_m': round(drop, 1),
            'z': base64.b64encode(zlib.compress(b2.tobytes(), 9)).decode('ascii')}


# ------------------------------------------------------------------------------------------------ the far land to the west
WIDE_X0 = -345856.0             # the wide layer's new west edge: 280 cells of 128 m past the drawn bake's own (-310016)


def extend_wide(idx, W):
    """THE FAR LAND PAST THE DRAWN BAKE'S WIDE LAYER (its box stops at drawn x -310 km, 26 km short of the west's tiles): the
    same 128 m heights and 256 m climate over the columns west of it, off the scale model by the bake's own drawn heights,
    and the west's own tiles' heights and climate over the ground they cover, so a far ring and a near one are one ground.
    Idempotent: the first run keeps the bake's own box in the index (wide.own) and its files beside (wide_*.own)"""
    wd = idx['wide']
    own = wd.get('own') or {'h': wd['h'], 'c': wd['c'], 'box': wd['box'], 'min': wd['min'], 'max': wd['max']}
    ph, pc = os.path.join(GX, 'wide_h.u16'), os.path.join(GX, 'wide_clim.bin')
    for p in (ph, pc):
        if not wd.get('own') or not os.path.exists(p + '.own'):
            shutil.copyfile(p, p + '.own')
    (nx, nz), cell = own['h']['n'], own['h']['cell']
    (cx, cz), ccell = own['c']['n'], own['c']['cell']
    bx = own['box']
    H0 = np.fromfile(ph + '.own', '<u2').reshape(nz, nx)
    C0 = np.fromfile(pc + '.own', np.uint8).reshape(cz, cx, 10)
    add = int(round((bx[0] - WIDE_X0) / cell))
    cadd = int(round((bx[0] - WIDE_X0) / ccell))
    assert add * cell == cadd * ccell == bx[0] - WIDE_X0
    # the new strip and an overlap of 32 columns, eased into the bake's own over it
    ov = 32
    BS.real_h = SE.real_h               # as bake_tile: the averaged ground is this bake's own
    D = SE.SEWorld(K, cell, (WIDE_X0, bx[1], bx[0] + ov * cell, bx[1] + (nz - 1) * cell))
    D.bake()
    HN = np.asarray(D.H, float)[:nz, :add + ov]
    lo, hi = idx['h_range']
    H0f = H0.astype(float) / 65535.0 * (hi - lo) + lo
    w = np.clip((np.arange(ov) + 0.5) / ov, 0, 1)
    H = np.concatenate([HN[:, :add], HN[:, add:add + ov] * (1 - w) + H0f[:, :ov] * w, H0f[:, ov:]], 1)
    gx, gz = np.meshgrid(WIDE_X0 + np.arange(cadd) * ccell, bx[1] + np.arange(cz) * ccell)
    x, z, _ = D.u_to_x(gx, gz)
    CN = np.asarray(SE.real_clim(x, z), np.uint8).reshape(cz, cadd, 10)
    C = np.concatenate([CN, C0], 1)
    tile_c = {}
    for (i, j) in SE.tiles_on_disk():
        a0, b0 = int(math.ceil((j * TILE - bx[1]) / cell)), int(math.ceil((i * TILE - WIDE_X0) / cell))
        a1, b1 = int(math.floor(((j + 1) * TILE - bx[1]) / cell)), int(math.floor(((i + 1) * TILE - WIDE_X0) / cell))
        a0, b0, a1, b1 = max(a0, 0), max(b0, 0), min(a1, nz - 1), min(b1, nx + add - 1)
        gx, gz = np.meshgrid(WIDE_X0 + np.arange(b0, b1 + 1) * cell, bx[1] + np.arange(a0, a1 + 1) * cell)
        H[a0:a1 + 1, b0:b1 + 1] = BD.sample_grid(SE.tile_h(i, j), i * TILE, j * TILE, TCELL, gx, gz)
        nc = int(round(TILE / CCELL)) + 1
        c = np.frombuffer(zlib.decompress(open(os.path.join(OUT, 'tiles', 't_%d_%d_c.z' % (i, j)), 'rb').read()), np.uint8).reshape(nc, nc, 10)
        a0, b0 = max(int(math.ceil((j * TILE - bx[1]) / ccell)), 0), max(int(math.ceil((i * TILE - WIDE_X0) / ccell)), 0)
        a1, b1 = min(int(math.floor(((j + 1) * TILE - bx[1]) / ccell)), cz - 1), min(int(math.floor(((i + 1) * TILE - WIDE_X0) / ccell)), cx + cadd - 1)
        ja = np.round((bx[1] + np.arange(a0, a1 + 1) * ccell - j * TILE) / CCELL).astype(int)
        ia = np.round((WIDE_X0 + np.arange(b0, b1 + 1) * ccell - i * TILE) / CCELL).astype(int)
        C[a0:a1 + 1, b0:b1 + 1] = c[np.ix_(ja, ia)]
    dj = np.abs(HN[:, add:add + ov] - H0f[:, :ov])
    print('  the join: the two bakes differ by %.1f m (median) and %.0f m (p95) over the %d columns eased' % (np.median(dj), np.percentile(dj, 95), ov))
    print('  the steepest 128 m step of the bake\'s own next 100 columns: %.0f m' % np.abs(np.diff(H0f[:, ov:ov + 100], axis=1)).max())
    SE._write(ph, XG.q16(H).tobytes())
    SE._write(pc, C.tobytes())
    idx['wide'] = {'h': {'n': [nx + add, nz], 'cell': cell}, 'c': {'n': [cx + cadd, cz], 'cell': ccell},
                   'box': [WIDE_X0] + bx[1:], 'min': float(H.min()), 'max': float(H.max()), 'own': own}
    step = np.abs(np.diff(H[:, add - 2:add + ov + 2], axis=1)).max()
    print('  the wide layer: %d columns added west (now %d x %d from drawn x %.0f km; worst step across the join %.0f m in %.0f)' % (
        add, nx + add, nz, WIDE_X0 / 1e3, step, cell), flush=True)


# ---------------------------------------------------------------------------------------------------------------- the merge
def merge():
    """this expansion's tiles and records into Greater Xanadu's drawn bake. Idempotent; other expansions are left as they are."""
    own_p = os.path.join(OUT, 'index.json')
    if not os.path.exists(own_p) or not os.path.exists(os.path.join(GX, 'index.json')):
        print('merge: nothing to merge (%s or %s missing)' % (own_p, os.path.join(GX, 'index.json')))
        return 1
    we = json.load(open(own_p, encoding='utf-8'))
    idx = SE.gx_index()
    fx = fixed_tiles(idx)
    idx['tile']['list'] = [t for t in idx['tile']['list'] if tuple(t) in fx]
    for key in ('lakes', 'rivers', 'streams_lines'):
        idx[key] = [r for r in idx[key] if not str(r.get('id', '')).startswith(ID + '.')]
    os.makedirs(os.path.join(GX, 'tiles'), exist_ok=True)
    added = []
    for i, j in we['tiles']:
        if (i, j) in fx:
            continue                    # a tile Greater Xanadu or another expansion baked wins
        for suf in ('h', 'c', 'w'):
            src = os.path.join(OUT, 'tiles', 't_%d_%d_%s.z' % (i, j, suf))
            dst = os.path.join(GX, 'tiles', 't_%d_%d_%s.z' % (i, j, suf))
            shutil.copyfile(src, dst + '.tmp')
            os.replace(dst + '.tmp', dst)
        added.append([i, j])
    idx['tile']['list'] = idx['tile']['list'] + added
    allt = idx['tile']['list']
    idx['tile']['i'] = [min(t[0] for t in allt), max(t[0] for t in allt)]
    idx['tile']['j'] = [min(t[1] for t in allt), max(t[1] for t in allt)]
    # the SE expansion's rows by water too (an index merged before its bake named them so)
    se_rows = [r for r in idx['lakes'] if str(r.get('id', '')).startswith('gxse.')]
    if se_rows:
        idx['lakes'] = [r for r in idx['lakes'] if not str(r.get('id', '')).startswith('gxse.')] + SE.water_ids(se_rows, 'gxse')
    idx['lakes'] += we['lakes']
    idx['rivers'] += we['rivers']
    idx['streams_lines'] += [{'id': r['id'], 'name': r['name'], 'w': r['w'], 'km2': 1000.0, 'river': True, 'pts': r['pts']}
                             for r in we['rivers']]
    idx[KEY] = {'from': we['from'], 'plan': we['plan'], 'tiles': added, 'regions': we['regions'],
                'pins': we['pins'], 'water_rule': we['water_rule'], 'region_mask': we['region_mask'],
                'surface_mask': we['surface_mask'], 'lava': we['lava']}
    extend_wide(idx, BC.world(K))
    SE._write(os.path.join(GX, 'index.json'), json.dumps(idx, ensure_ascii=False).encode('utf-8'))
    print('merged into godot/data/xanadu-drawn: %d tiles added (%d in all), %d lake rows, %d river runs' % (
        len(added), len(allt), len(we['lakes']), len(we['rivers'])), flush=True)
    return 0


# ---------------------------------------------------------------------------------------------------------------- the checks
SMEAR_BLOCK = 64                # cells a side: 1 km of a tile, 8 km of the wide layer
SMEAR_RATIO = 0.08


def smeared(H):
    """the blocks of a height grid that repeat a column (or a row): the ground changes from cell to cell one way and hardly at
    all the other (the rasters' edge carried on: SMEAR_RATIO of it or less). Level ground and water change neither way and
    do not count. Returns (smeared, blocks that change)"""
    n = SMEAR_BLOCK
    H = np.asarray(H, float)[:H.shape[0] // n * n + 1, :H.shape[1] // n * n + 1]
    a = np.abs(np.diff(H, axis=1))[:-1].reshape(H.shape[0] // n, n, H.shape[1] // n, n).mean((1, 3))
    b = np.abs(np.diff(H, axis=0))[:, :-1].reshape(H.shape[0] // n, n, H.shape[1] // n, n).mean((1, 3))
    lo, hi = np.minimum(a, b), np.maximum(a, b)
    live = hi > 0.25
    return int((live & (lo < SMEAR_RATIO * hi)).sum()), int(live.sum())


def check():
    W = BC.world(K)
    P = SE.polygons()
    good = True
    good &= report(all(k in P for k in REGIONS), 'every region found in the model\'s store', ', '.join(k for k in REGIONS if k not in P))
    idx = SE.gx_index()
    we = idx.get(KEY)
    good &= report(we is not None, 'the expansion is merged into Greater Xanadu\'s index')
    if we is None:
        return 1
    have = {tuple(t) for t in idx['tile']['list']}
    mine = {tuple(t) for t in we['tiles']}
    want = region_tiles(W, P)
    good &= report(want <= have, 'every tile the regions cover is baked', '%d missing: %s' % (len(want - have), sorted(want - have)[:6]))
    good &= report(len(mine) >= 10 and not (mine & fixed_tiles(idx)), 'the expansion\'s tiles are its own (none of Greater Xanadu\'s or the SE expansion\'s)', '%d tiles' % len(mine))
    files = all(os.path.exists(os.path.join(GX, 'tiles', 't_%d_%d_%s.z' % (i, j, s))) for i, j in we['tiles'] for s in 'hcw')
    good &= report(files, 'every merged tile is on disk in the drawn bake')
    se = idx.get('se_expansion') or {}
    good &= report(all(tuple(t) in have for t in se.get('tiles', [])), 'the SE expansion\'s tiles are still in the index', '%d' % len(se.get('tiles', [])))
    i0 = idx['tile']['i'][0]
    good &= report((i0 - 3, -5) not in have, 'negative: ground 48 km west of the box is not baked')

    def H(i, j):
        return SE._read_h(GX, i, j)
    worst = {'fixed': 0.0, 'new': 0.0}
    n = {'fixed': 0, 'new': 0}
    for (i, j) in sorted(have):
        A = None
        for (ni, nj) in ((i + 1, j), (i, j + 1)):
            if (ni, nj) not in have or ((i, j) not in mine and (ni, nj) not in mine):
                continue
            A = H(i, j) if A is None else A
            B = H(ni, nj)
            e = np.abs(A[:, -1] - B[:, 0]) if ni != i else np.abs(A[-1, :] - B[0, :])
            kind = 'new' if ((i, j) in mine and (ni, nj) in mine) else 'fixed'
            worst[kind] = max(worst[kind], float(e.max()))
            n[kind] += 1
    good &= report(worst['fixed'] < 1.0 and n['fixed'] > 0, 'the new tiles meet Greater Xanadu\'s at their seams',
                   'worst step %.2f m over %d seams' % (worst['fixed'], n['fixed']))
    good &= report(worst['new'] < 1.0 and n['new'] > 0, 'the new tiles meet each other at their seams',
                   'worst step %.2f m over %d seams' % (worst['new'], n['new']))
    t = we['tiles']
    d = float(np.abs(H(*t[0])[:, -1] - H(*t[-1])[:, 0]).max())
    good &= report(d > 1.0, 'negative: unrelated edges differ', '%.1f m' % d)
    # the fixed tiles were not moved: each one's bytes equal the file the bake read (its SHA recorded at merge is not kept;
    # the seam feather is one-sided by construction, so this checks the SE tiles' and GX's edge rows against the new tiles')
    good &= report(we['water_rule'].get('one_level_a_lake') is True, 'one level a lake',
                   '%d of %d waters had more than one' % (we['water_rule']['multi_level_waters'], we['water_rule']['waters']))
    bad, nl = 0, 0
    for L_ in idx['lakes']:
        if not str(L_.get('id', '')).startswith(ID + '.'):
            continue
        nl += 1
        i, j = int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))
        A = H(i, j)
        if A is None:
            continue
        hc = float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
        bad += int(hc > L_['level'] + 2.0)
    fam = {}
    for L_ in idx['lakes']:
        p_ = str(L_.get('id', '')).split('.')
        if p_[0] in ('gxse', ID):
            fam.setdefault('.'.join(p_[:3]), set()).add(round(L_['level'], 2))
    many = [k for k, v in fam.items() if len(v) > 1]
    good &= report(fam and not many, 'a lake family (the id\'s first three parts) is one water at one level, the SE\'s too', '%d families, split %s' % (len(fam), many[:4]))
    S = we.get('surface_mask') or {}
    good &= report(bool(S) and 0.35 < S['ice_share']['copper-glacier'] < 0.7 and 0.1 < S['ice_share']['firebliss'] < 0.4
                   and S['ice_share']['rift'] == 0 and S['ice_share']['labyrinth'] == 0, 'the ice lies on the Copper Glacier and Firebliss\'s caps only', str(S.get('ice_share')))
    V = we.get('lava') or {}
    good &= report(bool(V) and V['drop_m'] > 50 and V['run_m'] > 800 and V['level'] < V['spill'], 'the one open vent\'s lake lies under its spill and its flow runs down',
                   '%s' % {k: V.get(k) for k in ('level', 'spill', 'run_m', 'drop_m')})
    wb = idx['wide']
    hn = np.fromfile(os.path.join(GX, 'wide_h.u16'), '<u2')
    west_edge = min(t[0] for t in we['tiles']) * TILE
    good &= report(wb['box'][0] < west_edge and hn.size == wb['h']['n'][0] * wb['h']['n'][1], 'the far land reaches past the west tiles', 'from %.0f, tiles from %.0f' % (wb['box'][0], west_edge))
    good &= report(not (wb.get('own') or wb)['box'][0] < west_edge, 'negative: the bake\'s own far land did not')
    # no ground made of one column repeated (the scale model's edge carried on: the smear of 2026-12-23)
    sm = {t: smeared(H(*t)) for t in sorted(mine)}
    good &= report(all(v[0] <= max(1, v[1] // 100) for v in sm.values()), 'no tile repeats a column or a row of the map', 'smeared blocks by tile: %s' % (
        {'%d,%d' % t: '%d of %d' % v for t, v in sm.items() if v[0]} or 'none'))
    hf = hn.reshape(wb['h']['n'][1], wb['h']['n'][0]).astype(float) / 65535.0 * (idx['h_range'][1] - idx['h_range'][0]) + idx['h_range'][0]
    far = hf[:, :int(round((west_edge + 2 * TILE - wb['box'][0]) / wb['h']['cell']))]
    # the model ends to the south as well (its last row, drawn z about -46 km here): the far layer past it repeats that row over
    # its whole width, and so do Greater Xanadu's four south tiles (j -3) from about -38 km. That is bake_drawn_ground.py's
    # ground, not this bake's: noted here, not failed
    zs = wb['box'][1] + np.arange(far.shape[0]) * wb['h']['cell']
    _x, rz = W.inverse(np.full(zs.size, west_edge), zs)
    south = int(np.searchsorted(XG.ORIGIN_PX[1] + np.asarray(rz) / XG.M, XG.land().E.shape[0] - 3.0))
    q = smeared(far[:south])
    good &= report(q[1] > 20 and q[0] <= q[1] // 50, 'nor does the far land past the west tiles', '%d of %d blocks north of drawn z %.0f km' % (q + (zs[min(south, zs.size - 1)] / 1e3,)))
    q = smeared(hf[south:])
    print('NOTE  the far layer past the model\'s south edge repeats its last row: %d of %d blocks (not this bake\'s; PLAN-WEST-EXPANSION.md section 5)' % q)
    t = H(*sorted(mine)[0]).copy()
    t[:, :500] = t[:, 500:501]
    q = smeared(t)
    good &= report(q[0] > 60, 'negative: a tile with its columns repeated is caught', '%d of %d blocks' % q)
    good &= report(bad <= max(2, nl // 50), 'the expansion\'s lakes stand over their beds', '%d of %d rows over dry ground' % (bad, nl))

    def h_at(x, z):
        i, j = int(math.floor(x / TILE)), int(math.floor(z / TILE))
        A = H(i, j) if (i, j) in have else None
        return float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([x]), np.array([z]))[0]) if A is not None else float('nan')
    # the Rift is a trench: its floor's lowest outline point far under its rims' highest
    def span(k):
        a, b = SE.outline(W, P[k], n=8)
        hs = [h_at(x, z) for x, z in zip(a, b)]
        hs = [v for v in hs if v == v]
        return (min(hs), max(hs)) if hs else (float('nan'), float('nan'))
    rf, rn, rs = span('rift'), span('rift-rim-n'), span('rift-rim-s')
    good &= report(max(rn[1], rs[1]) - rf[0] > 400.0, 'the Rift lies under its rims',
                   'the rift %.0f..%.0f, rim N %.0f..%.0f, rim S %.0f..%.0f m drawn' % (rf + rn + rs))
    good &= report(not (rf[0] - max(rn[1], rs[1]) > 400.0), 'negative: the same test with the two swapped fails')
    for pid, s in we['pins'].items():
        x, z = s['drawn']
        good &= report((int(math.floor(x / TILE)), int(math.floor(z / TILE))) in have, 'pin %s on a baked tile' % pid)
    return 0 if good else 1


def main(argv):
    if '--check' in argv:
        return check()
    if '--merge' in argv:
        return merge()
    W = BC.world(K)
    P = SE.polygons()
    missing = [n for k, n in REGIONS.items() if k not in P]
    if missing:
        print('regions not found in the model\'s store: %s' % missing)
        return 1
    tr = SE.tile_range(W, P)
    todo = new_tiles(W, P)
    print('the west expansion drawn: regions\' tiles i %d..%d, j %d..%d; %d to bake: %s' % (tr + (len(todo), todo)), flush=True)
    if '--plan' in argv:
        for k in REGIONS:
            x, z = SE.outline(W, P[k], n=6)
            print('  %-16s drawn x %.1f..%.1f km, z %.1f..%.1f km' % (k, x.min() / 1e3, x.max() / 1e3, z.min() / 1e3, z.max() / 1e3))
        return 0
    os.makedirs(WORK, exist_ok=True)
    T0 = time.time()
    SE.real_grid()
    clim_grid()
    SE.model_water()
    print('  the real grid, the climate and the water ready (%.0f s); %d of %d waters had more than one level' % (
        time.time() - T0, SE._M['multi'], SE._M['waters']), flush=True)
    if '--clim-only' in argv:
        rewrite_clim(SE.tiles_on_disk())
    elif '--index-only' not in argv:
        for a in argv:
            if a.startswith('--tiles='):
                s, e = a.split('=')[1].split(':')
                todo = todo[int(s):int(e)]
        todo = [t for t in todo if not os.path.exists(os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % t))]
        print('tiles to bake: %d' % len(todo), flush=True)
        for k, (i, j) in enumerate(todo):
            r = SE.bake_tile(i, j)
            print('  tile %d,%d: %.0f to %.0f m, %d wet cells, %d lake rows, %d river runs  [%d/%d] %.0f s (%.0f s in all)' % (
                i, j, r['min'], r['max'], r['wet_cells'], len(r['lakes']), len(r['rivers']), k + 1, len(todo), r['s'],
                time.time() - T0), flush=True)
    if '--clim-only' not in argv:
        SE.stitch()
    write_own_index(W, tr)
    merge()
    print('done in %.0f s' % (time.time() - T0), flush=True)
    return 0


if __name__ == '__main__':
    import bake_natural_land            # noqa: E402  (the step after the four bakes: off while this one runs, and on again)
    sys.exit(bake_natural_land.around(main, sys.argv[1:], (sys.modules[__name__], 'GX'), (SE, 'GX')))
