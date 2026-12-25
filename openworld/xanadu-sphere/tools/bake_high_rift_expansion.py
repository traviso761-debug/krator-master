#!/usr/bin/env python3
"""GREATER XANADU'S HIGH RIFT (openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md, step T4): the last tiles of the fifteen places the
terrain rules name. Baked as drawn tiles of Greater Xanadu's own drawn world and merged into it, as the SE and the west expansions are.

    python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py              the sheet, every new tile, stitch, merge (a few minutes)
    python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py --merge      only the merge into godot/data/xanadu-drawn/
    python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py --check      the checks on the merged bake, each with its negative
    python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py --plan       the tile list, nothing baked
    python openworld/xanadu-sphere/tools/bake_high_rift_expansion.py --resume     goes on with a stopped bake

WHY. Ground no tile covers is drawn from the wide layer, one height every 128 m: straight creases along its cells, saw teeth where a
wall crosses them, and the scale model's square pixels round every chasm (the owner, 2026-12-24: "i still see some linear and square
artifact on high rift"). The High Rift stood on it whole, with Oidong's last corner and one of the Godthrone's.

Run it AFTER the two others (it takes their tiles as they are, all but TAKEN: none is moved, the seam is feathered into the new tile alone). Writes
godot/data/xanadu-drawn-high-rift/ (git-ignored) and merges into godot/data/xanadu-drawn/ under the index key
"high_rift_expansion" (ids "gxhr."). bake_drawn_ground.py merges it again after a re-bake.

WHAT DIFFERS FROM bake_se_expansion.py, whose functions it runs:
- the tiles: what the regions' outlines cover and nobody has baked, EXTRA (the pit field's north half), and TAKEN, one the SE bake has:
  it lies in the rift's own view with the model's square pits in it, and no station, town or pin stands on it. The merge takes it off
  the SE's list and drops the SE's water there (its own copy stays in its own folder; its merge leaves a tile somebody else merged). The
  real ground is read for each connected group of them, not for the box round them all (the Godthrone's corner lies 50 km from the rest).
- NO PIXELS IN THE LAND (NaturalLand): the scale model has a pixel every 100 drawn metres, and a pit six pixels wide read off it is an
  octagon or a square, its stream a line with corners. Here the model's steps are rounded, its outlines wander as far as a pixel cannot
  tell (WANDER), and a wall stands as one does: a cliff over its talus (STAND). Its lakes and streams go with it. Next to a tile
  somebody else baked all of this fades out, so the seams meet.
- the lithology is Greater Xanadu's own (Land.litho: the same volcanic country).
- THE WALLS OVER THE LAKES STAND: the rift's lakes lie at the foot of walls up to 2,500 m high, and the two passes that grade a shore
  (made for hills) walked their cones back into them for a kilometre and a half: pits 1,900 m deep where the model has the rim. Here
  they shape a wall's foot, a beach and its talus, and are gone WALL_BY metres from the water.
- A GORGE HAS SPURS AND GULLIES (HighRiftWorld.bank_envelope): a river's banks are cones along its line, and one that falls 540 m into a
  siphon pit had cut its gorge like a round cutter pushed through clay.
- THE SHEET ROUND IT (sheet()): the wide layer stopped 640 m inside the easternmost tile, and what lies past its end is its last column run
  on: straight ridges to the horizon. It gets SHEET_EAST more columns, and the ground nobody has baked round the High Rift is read anew.
- THE MAP'S END: the scale model stops at drawn z -44 km and x -138 km, and its last row and column run on drew stripes there too. Past it
  (past_end()) the land's own long rises flatten out and a rolling upland takes over. From MAP_FADE before the end the tiles take it.
- THE OPEN EDGES: where no tile lies past a side, its edge is brought to the wide layer's own height, so no straight step shows where
  the baked ground ends (up to 924 m before).
- THE FAR LAND IS THE SAME LAND: the wide layer takes these tiles' heights and climate at its own posts, and the SE's.
- NO STRIPES OF CLIMATE (mend_climate()): each bake before this one read its rain, warmth and rock in a box of its own, and past that box
  one row or column of them ran on: over 60% of the wide layer, and in 23 of the tiles. Those cells are read from the model here, in the
  sheet and in the other bakes' merged tiles (their climate bytes alone, the old ones kept beside as *_c.z.hr0; no ground is moved).
"""
import contextlib
import hashlib
import io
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
BD, BC, XG, BS = SE.BD, SE.BC, SE.XG, SE.BS
ROOT, GX, K, TILE, TCELL = SE.ROOT, SE.GX, SE.K, SE.TILE, SE.TCELL

OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-high-rift')
WORK = os.path.join(OUT, '_work')
REGIONS = {'high-rift': 'High Rift', 'oidong': 'Oidong Valley', 'godthrone': 'godthrone'}
ID = 'gxhr'
KEY = 'high_rift_expansion'
FROM = 'openworld/xanadu-sphere/tools/bake_high_rift_expansion.py'
PLAN = 'openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md'
WIDE = 128.0                            # drawn metres: the wide layer's cell (what these tiles replace)
WALL_FROM, WALL_BY = 120.0, 360.0       # drawn metres from a lake: up to the first its shore is graded, past the second the wall stands
MAP_FADE = 16.0                         # scale-model px (100 m drawn): from here to the map's end the wide layer takes over
OPEN_KEEP = 512.0                       # drawn metres: the wide layer's posts this near an open edge stay as they are (the edge is brought to them)
RIVER_CLEAR = 40.0                      # drawn metres from a river's line: as far as its bed and its channel's own bank go
EXTRA = ((-10, -5),)                    # tiles past the outlines: the Siphon Pits' north half, in plain view of the High Rift's rims
TAKEN = ((-11, -5),)                    # tiles of the SE bake baked anew here: beside the rift, with the model's square pits in them and nothing built on them
SHEET_EAST = 512                        # the wide layer's new columns on its east side (65 km: 6 of map, then upland)
ZONE = (-196000.0, -92000.0)            # drawn metres: east and south of here the ground nobody has baked is read anew
ZONE_FADE = 6000.0
ROUND = 0.85                            # scale-model px (100 drawn metres each): the radius its steps are rounded by
WANDER = ((7.0, 1.10), (3.1, 0.45), (1.35, 0.17))      # px: the size of an outline's wander, and how far it goes at that size
STAND = ((0.0, 0.0), (0.30, 0.15), (0.50, 0.50), (0.64, 0.86), (0.80, 0.975), (1.0, 1.0))     # a wall's height by how far up it the model has it
LAND_V = 'v2'                           # raise it when what NaturalLand gives changes (the real ground is cached under it)
# where the other bakes read their climate, real metres (their _work/real_h.json says so too, where they were baked)
CLIM_BOX = {'se_expansion': (-154000.0, -1056000.0, 1248000.0, 10000.0), 'west_expansion': (-1904000.0, -898000.0, -340000.0, 344000.0)}

# the SE bake's functions read these names from their own module
SE_ID = SE.ID
SE.OUT, SE.WORK, SE.REGIONS, SE.NEIGHBOURS, SE.PINS_JSON, SE.ID = OUT, WORK, REGIONS, {}, os.path.join(OUT, 'no-pins.json'), ID
report = SE.report


def fixed_tiles(idx=None):
    """the tiles this bake never moves: every tile of the drawn index that is not its own, nor to be"""
    idx = idx or SE.gx_index()
    mine = {tuple(t) for t in (idx.get(KEY) or {}).get('tiles', [])} | set(TAKEN)
    return {tuple(t) for t in idx['tile']['list']} - mine


def se_tiles(idx=None):
    """the SE bake's tiles that stay its own"""
    return [tuple(q) for q in ((idx or SE.gx_index()).get('se_expansion') or {}).get('tiles', []) if tuple(q) not in TAKEN]


SE.gx_own_tiles = fixed_tiles


def region_tiles(W, P):
    """the tiles the regions' outlines cover: each polygon's px lattice points inside it, drawn"""
    from matplotlib.path import Path
    out = set()
    for k in REGIONS:
        poly = np.array(P[k], float)
        a, b = poly.min(0), poly.max(0)
        gx, gy = np.meshgrid(np.arange(math.floor(a[0]), math.ceil(b[0]) + 1, 2.0), np.arange(math.floor(a[1]), math.ceil(b[1]) + 1, 2.0))
        pts = np.c_[gx.ravel(), gy.ravel()]
        x, z = SE.px_to_real(*pts[Path(poly).contains_points(pts)].T)
        d = W.forward(x, z)
        out |= set(zip(np.floor(d[0] / TILE).astype(int).tolist(), np.floor(d[1] / TILE).astype(int).tolist()))
    return out | set(EXTRA) | set(TAKEN)


def groups(tiles):
    """the tiles in connected groups (by edge or corner): each reads its own block of the real ground"""
    left, out = set(tiles), []
    while left:
        g, todo = set(), [min(left)]
        while todo:
            t = todo.pop()
            if t in left:
                left.discard(t)
                g.add(t)
                todo += [(t[0] + a, t[1] + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]
        out.append(sorted(g, key=lambda t: (t[1], t[0])))
    return out


def group_box(W, g):
    """the real box a group's blocks stand on, with room for the inverse lattice's own margin"""
    pad = 3.0 * SE.INV_CELL + SE.MARGIN
    s, t = [], []
    for i, j in g:
        x0, z0, x1, z1 = SE.tile_block(i, j)
        a, b = np.meshgrid(np.linspace(x0 - pad, x1 + pad, 41), np.linspace(z0 - pad, z1 + pad, 41))
        s.append(a.ravel())
        t.append(b.ravel())
    x, z = W.inverse(np.concatenate(s), np.concatenate(t))
    return tuple(float(v) for v in (math.floor(x.min() / 1e3) * 1e3, math.floor(z.min() / 1e3) * 1e3,
                                    math.ceil(x.max() / 1e3) * 1e3, math.ceil(z.max() / 1e3) * 1e3))


# ------------------------------------------------------------------------------------------------------ no pixels in the land
NQ = 6                                  # samples a scale-model pixel in the rasters below (17 drawn metres)


def beside_fixed(x, z, fx=None):
    """drawn metres from each point to the nearest tile somebody else baked (0 inside one)"""
    d = np.full(np.broadcast(x, z).shape, np.inf)
    for i, j in (fixed_tiles() if fx is None else fx):
        dx = np.maximum(np.maximum(i * TILE - x, x - (i + 1) * TILE), 0.0)
        dz = np.maximum(np.maximum(j * TILE - z, z - (j + 1) * TILE), 0.0)
        np.minimum(d, dx * dx + dz * dz, out=d)
    return np.sqrt(d)


def anew(x, z, near, fx=None):
    """how much of the ground at drawn points is read anew: all of it in the zone, none in or beside a tile somebody else baked"""
    s = XG.smooth
    return s(ZONE[0] - ZONE_FADE, ZONE[0], x) * s(ZONE[1] - ZONE_FADE, ZONE[1], z) * s(near[0], near[1], beside_fixed(x, z, fx))


class NaturalLand(XG.Land):
    """XG.Land with the scale model's pixels taken out of it, where this bake reads the ground anew (anew()). Three things, on a raster
    of NQ samples a pixel: its steps rounded (ROUND), its walls stood up (STAND: over a wall the model draws as one long ramp, the lower
    third is talus and the rest a cliff; a slope that goes on past the wall's own width is left as it is), and its outlines let wander
    (WANDER). Heights, water and rivers all read the model at the same wandered place."""

    def __init__(self):
        super().__init__()
        ny, nx = self.E.shape
        W = BC.world(K)
        a, b = W.inverse(np.array([ZONE[0] - ZONE_FADE - 2000.0] * 2), np.array([ZONE[1] - ZONE_FADE - 2000.0, -44000.0]))
        self.i0 = int(math.floor(XG.ORIGIN_PX[0] + a.min() / XG.M))
        self.j0 = int(math.floor(XG.ORIGIN_PX[1] + b.min() / XG.M))
        self.nw, self.nh = nx - 1 - self.i0, ny - 1 - self.j0
        gx, gy = np.meshgrid(self.i0 + np.arange(self.nw * NQ + 1) / NQ, self.j0 + np.arange(self.nh * NQ + 1) / NQ)
        # how much, by the drawn place of every other pixel
        X2, Z2 = np.meshgrid((self.i0 + np.arange(0, self.nw + 2, 2) - XG.ORIGIN_PX[0]) * XG.M, (self.j0 + np.arange(0, self.nh + 2, 2) - XG.ORIGIN_PX[1]) * XG.M)
        d = W.forward(X2.ravel(), Z2.ravel())
        w = anew(np.asarray(d[0]).reshape(X2.shape), np.asarray(d[1]).reshape(X2.shape), (600.0, 3000.0))
        w = ndimage.map_coordinates(w, [(gy - self.j0) * 0.5, (gx - self.i0) * 0.5], order=1, mode='nearest')
        base = XG.chunked(super().base, (gx - XG.ORIGIN_PX[0]) * XG.M, (gy - XG.ORIGIN_PX[1]) * XG.M)
        G = ndimage.gaussian_filter(base, ROUND * NQ, mode='nearest') if ROUND > 0.0 else base
        if STAND:
            r = 2 * int(round(2.2 * NQ)) + 1
            lo = ndimage.gaussian_filter(ndimage.minimum_filter(G, r, mode='nearest'), 0.6 * NQ, mode='nearest')
            hi = ndimage.gaussian_filter(ndimage.maximum_filter(G, r, mode='nearest'), 0.6 * NQ, mode='nearest')
            R = np.maximum(hi - lo, 1.0)
            p = np.array(STAND)
            t = np.clip((G - lo) / R, 0.0, 1.0)
            G = G + (lo + R * _pchip(p[:, 0], p[:, 1], t) - np.clip(G, lo, hi)) * XG.smooth(400.0, 1300.0, R)
        self.dx, self.dy = np.zeros(gx.shape, np.float32), np.zeros(gx.shape, np.float32)
        for n, (size, far) in enumerate(WANDER):
            c, s = math.cos(0.6 + 1.1 * n), math.sin(0.6 + 1.1 * n)          # (each size turned against the others: a noise is made on a grid)
            u, v = (gx * c - gy * s) / size, (gx * s + gy * c) / size
            self.dx += (2.0 * far * (XG.EB.vnoise(u + 13.7, v + 41.3, 9100 + 2 * n) - 0.5) * w).astype(np.float32)
            self.dy += (2.0 * far * (XG.EB.vnoise(u + 71.9, v + 5.1, 9101 + 2 * n) - 0.5) * w).astype(np.float32)
        jj, ii = np.indices(gx.shape)
        T = ndimage.map_coordinates(G, [jj + self.dy * NQ, ii + self.dx * NQ], order=1, mode='nearest')
        T = base + (T - base) * w
        gz_, gx_ = np.gradient(T, XG.M / NQ)
        self.slope = np.hypot(gx_, gz_).astype(np.float32)
        self.T = ndimage.spline_filter(T, order=3, mode='nearest').astype(np.float32)
        self.w = w.astype(np.float32)

    def _at(self, A, X, Z, order=1):
        px, py = XG.ORIGIN_PX[0] + np.asarray(X, float) / XG.M, XG.ORIGIN_PX[1] + np.asarray(Z, float) / XG.M
        return ndimage.map_coordinates(A, [(py - self.j0) * NQ, (px - self.i0) * NQ], order=order, mode='nearest', prefilter=False)

    def _in(self, X, Z):
        """how much of the ground at real points is read anew"""
        px, py = XG.ORIGIN_PX[0] + np.asarray(X, float) / XG.M, XG.ORIGIN_PX[1] + np.asarray(Z, float) / XG.M
        return np.where((px >= self.i0) & (py >= self.j0), self._at(self.w, X, Z), 0.0)

    def wandered(self, X, Z):
        """the real points the model is read at for the ground at X, Z"""
        X, Z = np.asarray(X, float), np.asarray(Z, float)
        k = np.where(self._in(X, Z) > 0.0, XG.M, 0.0)
        return X + self._at(self.dx, X, Z) * k, Z + self._at(self.dy, X, Z) * k

    def base(self, X, Z):
        X, Z = np.broadcast_arrays(np.asarray(X, float), np.asarray(Z, float))
        m = self._in(X, Z) > 0.0
        if not m.any():
            return super().base(X, Z)
        h = np.empty(X.shape)
        if not m.all():
            h[~m] = super().base(X[~m], Z[~m])
        h[m] = self._at(self.T, X[m], Z[m], 3)
        return h

    def water_level(self, X, Z):
        return super().water_level(*self.wandered(X, Z))

    def relief(self, X, Z, b):
        """XG.Land's, the slope off the raster instead of four more readings"""
        if not (self._in(X, Z) > 0.0).all():
            return super().relief(X, Z, b)
        amp = np.clip((self._at(self.slope, X, Z) - 0.03) / 0.35, 0.0, 1.0)
        ridge = 0.0
        for s, a, k in ((3200.0, 150.0, 31), (1100.0, 60.0, 32), (380.0, 18.0, 33)):
            ridge = ridge + a * ((1.0 - np.abs(2.0 * (XG.vn(X, Z, s, k) + 0.5) - 1.0)) - 0.5)
        return (XG.ST.ErehwonGround.relief(self.er, X, Z) + ridge * amp) * XG.smooth(-4.0, 30.0, b - self.water_level(X, Z))

    def line(self, pts):
        """a river's line (real points) where the ground it runs in has wandered to, its corners rounded"""
        p = np.asarray(pts, float)
        if len(p) < 3 or not (self._in(p[:, 0], p[:, 1]) > 0.0).any():
            return p
        for _ in range(3):              # (Chaikin's corners cut, where the ground is read anew)
            a, b = p[:-1], p[1:]
            q = np.empty((2 * len(a), 2))
            q[0::2], q[1::2] = 0.75 * a + 0.25 * b, 0.25 * a + 0.75 * b
            q = np.concatenate([p[:1], q, p[-1:]])
            s = np.concatenate([np.repeat(np.arange(len(a)), 2) + np.tile([0.25, 0.75], len(a))])
            o = np.stack([np.interp(np.concatenate([[0.0], s, [len(p) - 1.0]]), np.arange(len(p)), p[:, k]) for k in (0, 1)], 1)
            w = self._in(o[:, 0], o[:, 1])[:, None]
            p = o + (q - o) * w
        g = p.copy()
        for _ in range(12):             # (the place whose reading is this point: g + wander(g) = p)
            a, b = self.wandered(g[:, 0], g[:, 1])
            g += 0.8 * (p - np.stack([a, b], 1))
        return g


def _pchip(x, y, t):
    from scipy.interpolate import PchipInterpolator
    return PchipInterpolator(x, y)(t)


def natural():
    """the land every reader below takes: XG.land() itself, the SE bake's lakes and the model's rivers"""
    if isinstance(XG._W.get('L'), NaturalLand):
        return XG._W['L']
    t0 = time.time()
    L = XG._W['L'] = NaturalLand()
    level_at, rivers_in = SE.water_level_at, XG.rivers_in
    SE.water_level_at = lambda X, Z: level_at(*L.wandered(X, Z))
    XG.rivers_in = lambda box: [dict(r, pts=[tuple(q) for q in L.line(r['pts']).tolist()]) for r in rivers_in(box)]
    print('  the model read without its pixels: %d x %d samples (%.0f s)' % (L.T.shape[1], L.T.shape[0], time.time() - t0), flush=True)
    return L


# ------------------------------------------------------------------------------------------- the wide layer, and the map's end
_W = {}


def wide():
    """the drawn bake's wide layer: heights at its posts, its climate bytes, its box and cells"""
    if 'h' not in _W:
        idx = SE.gx_index()
        w = idx['wide']
        lo, hi = w.get('h_range') or idx['h_range']
        nx, nz = w['h']['n']
        cx, cz = w['c']['n']
        _W.update(lo=lo, k=(hi - lo) / 65535.0, x0=w['box'][0], z0=w['box'][1], cell=w['h']['cell'], ccell=w['c']['cell'],
                  h=np.fromfile(os.path.join(GX, 'wide_h.u16'), '<u2').reshape(nz, nx), c=np.fromfile(os.path.join(GX, 'wide_clim.bin'), np.uint8).reshape(cz, cx, 10))
    return _W


def wide_h(x, z):
    """the wide layer's height at drawn points as the scene reads it (eh_region_ground.gd _wide: a cubic B-spline through its posts)"""
    w = wide()
    x, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(z, float))
    nz, nx = w['h'].shape
    fx, fz = np.clip((x - w['x0']) / w['cell'], 0.0, nx - 1.001), np.clip((z - w['z0']) / w['cell'], 0.0, nz - 1.001)
    i, j = np.floor(fx).astype(int), np.floor(fz).astype(int)
    out = np.zeros(x.shape)
    for r, a in enumerate(_bspline(fz - j)):
        for q, b in enumerate(_bspline(fx - i)):
            out += a * b * w['h'][np.clip(j - 1 + r, 0, nz - 1), np.clip(i - 1 + q, 0, nx - 1)]
    return w['lo'] + out * w['k']


def _bspline(t):
    return (1.0 - t) ** 3 / 6.0, (3.0 * t ** 3 - 6.0 * t * t + 4.0) / 6.0, (-3.0 * t ** 3 + 3.0 * t * t + 3.0 * t + 1.0) / 6.0, t ** 3 / 6.0


def map_left(x, z, node=2048.0, west=False):
    """the scale model's pixels left east (or west) and south of the drawn places x (one per column) by z (one per row): under 0 past its end"""
    gx, gz = np.arange(x[0], x[-1] + node, node), np.arange(z[0], z[-1] + node, node)
    a, b = BC.world(K).inverse(*[q.ravel() for q in np.meshgrid(gx, gz)])
    if 'px' not in _W:
        _W['px'] = np.asarray(XG.P.water_levels(XG.P.load())[0]).shape
    ny, nx = _W['px']
    at = np.meshgrid((z - gz[0]) / node, (x - gx[0]) / node, indexing='ij')
    e = (XG.ORIGIN_PX[0] + a / XG.M).reshape(len(gz), len(gx))
    return (ndimage.map_coordinates(e if west else nx - 1 - e, at, order=1, mode='nearest'),
            ndimage.map_coordinates(ny - 1 - (XG.ORIGIN_PX[1] + b / XG.M).reshape(len(gz), len(gx)), at, order=1, mode='nearest'))


def past_map(i, j, cell):
    """how far a tile's cells are past the scale model's map, 0..1: 1 within its last pixels and beyond"""
    g = np.arange(int(round(TILE / cell)) + 1) * cell
    u = np.clip((MAP_FADE - np.minimum(*map_left(i * TILE + g, j * TILE + g, 256.0))) / (MAP_FADE - 2.0), 0.0, 1.0)
    return u * u * (3.0 - 2.0 * u)


def ease_past_map(i, j):
    """a baked tile past the map's end given the wide layer's ground and climate"""
    w = past_map(i, j, TCELL)
    if w.max() <= 0.0:
        return 0.0
    g = np.arange(w.shape[0]) * TCELL
    H = SE.tile_h(i, j)
    SE._write_h(i, j, H + (wide_h(i * TILE + g[None, :], j * TILE + g[:, None]) - H) * w)
    p = os.path.join(OUT, 'tiles', 't_%d_%d_c.z' % (i, j))
    wc = past_map(i, j, SE.CCELL)
    n = wc.shape[0]
    C = np.frombuffer(zlib.decompress(open(p, 'rb').read()), np.uint8).reshape(n, n, 10).copy()
    L = wide()
    gc = np.arange(n) * SE.CCELL
    ci = np.clip(np.round((i * TILE + gc - L['x0']) / L['ccell']).astype(int), 0, L['c'].shape[1] - 1)
    cj = np.clip(np.round((j * TILE + gc - L['z0']) / L['ccell']).astype(int), 0, L['c'].shape[0] - 1)
    C[wc > 0.5] = L['c'][cj[:, None], ci[None, :]][wc > 0.5]
    SE._write(p, zlib.compress(np.ascontiguousarray(C).tobytes(), 6))
    return float((w > 0.5).mean())


def gnoise(x, z, seed):
    """gradient noise, about -1 to 1, from whole numbers alone (a value noise's ridges run along its grid, and turn square corners)"""
    i, j = np.floor(x), np.floor(z)
    fx, fz = x - i, z - j
    i, j = i.astype(np.int64), j.astype(np.int64)

    def corner(a, b):
        h = ((i + a) * 374761393 + (j + b) * 668265263 + seed * 1274126177) & 0xffffffff
        h = ((h ^ (h >> 13)) * 1103515245) & 0xffffffff
        t = (h ^ (h >> 16)).astype(np.float64) * (2.0 * math.pi / 4294967296.0)
        return np.cos(t) * (fx - a) + np.sin(t) * (fz - b)
    u, v = fx ** 3 * (fx * (fx * 6.0 - 15.0) + 10.0), fz ** 3 * (fz * (fz * 6.0 - 15.0) + 10.0)
    p, q = corner(0, 0), corner(0, 1)
    p, q = p + (corner(1, 0) - p) * u, q + (corner(1, 1) - q) * u
    return 1.5 * (p + (q - p) * v)


def upland(x, z):
    """the drawn metres a rolling upland stands over its base: long rises, and on them ridges that fork, the finer ones on the crests"""
    bx, bz = gnoise(x / 6100.0 + 3.1, z / 6100.0 + 8.7, 9301), gnoise(x / 6100.0 + 51.3, z / 6100.0 + 2.2, 9302)
    fx, fz = gnoise(x / 1700.0 + 9.4, z / 1700.0 + 1.8, 9303), gnoise(x / 1700.0 + 23.9, z / 1700.0 + 6.5, 9304)
    x, z = x + 1500.0 * bx + 260.0 * fx, z + 1500.0 * bz + 260.0 * fz
    out = 150.0 * gnoise(x / 11000.0, z / 11000.0, 9310) + 60.0 * gnoise(x / 5200.0 + 7.7, z / 5200.0 + 4.4, 9311)
    on = np.clip(0.55 + 0.9 * out / 150.0, 0.15, 1.0)
    for n, (size, tall) in enumerate(((4600.0, 150.0), (2150.0, 78.0), (1010.0, 38.0), (480.0, 16.0))):
        r = np.clip(1.0 - np.abs(gnoise(x / size + 13.0 * n, z / size + 29.0 * n, 9320 + n)), 0.0, 1.0) ** 2
        out = out + tall * on * (r - 0.45)
        on = np.clip(on * r * 1.5, 0.0, 1.0)
    return out


def _run_on(last, far, cell):
    """a row of heights (or bytes) carried on past the map's end: FAR metres past it they are the row's own mean over about as many
    metres, so what ran on as stripes flattens out. last: one per column; far: rows by columns"""
    sig = np.array([0.0, 2.0, 4.0, 8.0, 16.0, 32.0, 64.0, 100.0]) * 128.0 / cell
    stack = np.stack([last if s == 0.0 else ndimage.gaussian_filter1d(last, s, axis=0, mode='nearest') for s in sig])
    f = np.interp(0.8 * np.maximum(far, 0.0) / cell, sig, np.arange(len(sig)))
    k = np.minimum(f.astype(int), len(sig) - 2)
    c = np.broadcast_to(np.arange(last.shape[0])[None, :], f.shape)
    f = (f - k).reshape(f.shape + (1,) * (last.ndim - 1))
    return stack[k, c] * (1.0 - f) + stack[k + 1, c] * f


def past_end(A, x, z, cell, hills):
    """the ground (or its climate, bytes last) past the scale model's end, in place: the last row and columns that have map flatten out
    as they run on, and with hills a rolling upland rises on them over 5 km. Ground beside a tile somebody else baked stays as it is
    (its own rows run on to its edge), and at the sheet's own far ends the hills are gone, for there its last column runs on for good."""
    e, s = map_left(x, z)
    o, _ = map_left(x, z, west=True)
    more = (1,) * (A.ndim - 2)
    rows = np.arange(len(z))
    G = A
    for left, last in ((e, np.maximum((e >= 2.0).sum(1) - 1, 0)), (o, np.minimum((o < 2.0).sum(1), len(x) - 1))):
        F = _run_on(G[rows, last], (2.0 - left.T) * 100.0, cell).swapaxes(0, 1)
        G = np.where((left < 2.0).reshape(left.shape + more), F, G)
    r0 = np.maximum((s >= 2.0).sum(0) - 1, 0)
    F = _run_on(G[r0, np.arange(len(x))], (2.0 - s) * 100.0, cell)
    G = np.where((s < 2.0).reshape(s.shape + more), F, G)
    far = 100.0 * np.maximum(2.0 - np.minimum(np.minimum(e, o), s), 0.0)
    X, Z = np.meshgrid(x, z)
    if hills:
        out = np.minimum(np.minimum(X - x[0], x[-1] - X), z[-1] - Z)
        G = G + upland(X, Z) * XG.smooth(0.0, 5000.0, far) * XG.smooth(2000.0, 14000.0, out)
    w = (XG.smooth(0.0, 3000.0, beside_fixed(X, Z)) * (far > 0.0)).reshape(X.shape + more)
    A[:] = A * (1.0 - w) + G * w


def model_clim(land, box, cell, name):
    """climate bytes read from the model over a real box, as a function of real points"""
    SE.WORK = os.path.join(WORK, name)
    os.makedirs(SE.WORK, exist_ok=True)
    SE._G.clear()
    SE._M.clear()
    keep = SE.REAL_CELL, SE.CLIM_CELL, SE.SELand, SE.real_box
    box = tuple(float(f(v / 4e3) * 4e3) for f, v in zip((math.floor, math.floor, math.ceil, math.ceil), box))
    SE.REAL_CELL, SE.CLIM_CELL, SE.SELand, SE.real_box = cell, cell, land, lambda _P: box
    C = SE.clim_grid()['c']
    SE.REAL_CELL, SE.CLIM_CELL, SE.SELand, SE.real_box = keep
    SE._G.clear()

    def at(x, z):
        c = [(np.asarray(z) - box[1]) / cell, (np.asarray(x) - box[0]) / cell]
        out = np.zeros(np.shape(x) + (10,), np.uint8)
        for q in range(10):
            if q not in (3, 4, 5, 6):           # (the lean of the beds: 0 in every bake so far)
                out[..., q] = np.clip(np.round(ndimage.map_coordinates(C[..., q].astype(np.float32), c, order=0 if q == 2 else 1, mode='nearest')), 0, 255)
        return out
    return at


def out_of(box, x, z):
    return (x < box[0] + 2000.0) | (x > box[2] - 2000.0) | (z < box[1] + 2000.0) | (z > box[3] - 2000.0)


def first_box():
    """the drawn bake's own: the first world's wide layer (800 by 680 real km)"""
    return json.load(open(os.path.join(XG.OUT, 'wide.json'), encoding='utf-8'))['box']


def mend_climate(idx):
    """the climate of the tiles other bakes wrote, where their own source had ended and one row or column of it ran on, and where the drawn
    bake's rock met the SE's along a tile's edge. Bytes only. A tile already mended is known by its sum (mended.json)"""
    rec_p = os.path.join(OUT, 'mended.json')
    rec = json.load(open(rec_p, encoding='utf-8')) if os.path.exists(rec_p) else {}
    of = {tuple(q): k for k in CLIM_BOX for q in (idx.get(k) or {}).get('tiles', [])}
    todo = []
    for (i, j) in sorted(fixed_tiles(idx)):
        p = os.path.join(GX, 'tiles', 't_%d_%d_c.z' % (i, j))
        if rec.get('%d,%d' % (i, j)) != [land_key(), hashlib.md5(open(p, 'rb').read()).hexdigest()]:
            todo.append((i, j, p))
    if not todo:
        return
    t0 = time.time()
    n = int(round(TILE / SE.CCELL)) + 1
    W = BC.world(K)
    natural()
    pts = {}
    for i, j, p in todo:
        a = np.linspace(0.0, TILE, 33)
        gx, gz = np.meshgrid(i * TILE + a, j * TILE + a)
        x, z = W.inverse(gx.ravel(), gz.ravel())
        at = np.meshgrid(np.linspace(0, 32, n), np.linspace(0, 32, n), indexing='ij')
        pts[i, j] = [ndimage.map_coordinates(np.asarray(v).reshape(33, 33), at, order=3, mode='nearest') for v in (x, z)]
    near, cells = HighRiftLand(), 0
    read = {}
    for i, j, p in todo:
        x, z = pts[i, j]
        k = of.get((i, j), 'own')
        m = out_of(CLIM_BOX.get(k) or first_box(), x, z)
        if k == 'own':
            m |= near.to_se(x, z) < 4000.0
        if m.any():
            read[i, j] = ('se' if k == 'se_expansion' else 'own', m)
    made = {}
    for kind, land in (('own', HighRiftLand), ('se', SELand0)):
        q = [t_ for t_ in read if read[t_][0] == kind]
        if q:
            b = [min(pts[t_][0][read[t_][1]].min() for t_ in q), min(pts[t_][1][read[t_][1]].min() for t_ in q),
                 max(pts[t_][0][read[t_][1]].max() for t_ in q), max(pts[t_][1][read[t_][1]].max() for t_ in q)]
            made[kind] = model_clim(land, b, SE.CLIM_CELL, 'mend-%s-%s' % (kind, land_key()))
    for i, j, p in todo:
        raw = open(p, 'rb').read()
        if hashlib.md5(raw).hexdigest() == (rec.get('%d,%d' % (i, j)) or ['', ''])[1] and os.path.exists(p + '.hr0'):
            raw = open(p + '.hr0', 'rb').read()             # (mended before, by another land: from what the other bake wrote)
        if (i, j) in read:
            kind, m = read[i, j]
            C = np.frombuffer(zlib.decompress(raw), np.uint8).reshape(n, n, 10).copy()
            C[m] = made[kind](pts[i, j][0][m], pts[i, j][1][m])
            cells += int(m.sum())
            SE._write(p + '.hr0', raw)
            raw = zlib.compress(np.ascontiguousarray(C).tobytes(), 6)
            SE._write(p, raw)
        rec['%d,%d' % (i, j)] = [land_key(), hashlib.md5(raw).hexdigest()]
    SE._write(rec_p, json.dumps(rec).encode('utf-8'))
    print('  the climate of %d tiles mended where it had run on in stripes: %d cells (%.0f s)' % (len(read), cells, time.time() - t0), flush=True)


def sheet():
    """THE WIDE LAYER ROUND THESE TILES, before any of them is baked (their open edges are brought to it): SHEET_EAST columns more on its
    east side, the ground nobody has baked in the zone read anew, and an upland past the map's end. It starts from the wide layer as the
    other bakes left it (kept beside as *.hr0, and in the index as wide.before_high_rift), so it can be run again."""
    idx = SE.gx_index()
    wd = idx['wide']
    ph, pc = os.path.join(GX, 'wide_h.u16'), os.path.join(GX, 'wide_clim.bin')
    mend_climate(idx)
    was = wd.get('before_high_rift')
    if not was or not os.path.exists(ph + '.hr0') or not os.path.exists(pc + '.hr0'):
        for p in (ph, pc):
            shutil.copyfile(p, p + '.tmp')
            os.replace(p + '.tmp', p + '.hr0')
        was = {k: wd[k] for k in ('h', 'c', 'box', 'min', 'max')}
    (nx, nz), cell = was['h']['n'], float(was['h']['cell'])
    (cx, cz), ccell = was['c']['n'], float(was['c']['cell'])
    x0, z0, x1 = was['box'][0], was['box'][1], was['box'][2]
    cadd = int(SHEET_EAST * cell / ccell)
    lo, hi = wd.get('h_range') or idx['h_range']
    raw = open(ph + '.hr0', 'rb').read()
    tiles = hashlib.md5()
    for i, j in sorted(fixed_tiles(idx)):
        for q in 'hc':
            tiles.update(open(os.path.join(GX, 'tiles', 't_%d_%d_%s.z' % (i, j, q)), 'rb').read())
    key = {'was': was, 'md5': hashlib.md5(raw).hexdigest(), 'tiles': tiles.hexdigest(), 'land': land_key(), 'east': SHEET_EAST, 'v': 3}
    p = os.path.join(OUT, 'sheet')
    if not (os.path.exists(p + '.json') and json.load(open(p + '.json', encoding='utf-8')) == key):
        t0 = time.time()
        H = np.frombuffer(raw, '<u2').reshape(nz, nx) / 65535.0 * (hi - lo) + lo
        C = np.fromfile(pc + '.hr0', np.uint8).reshape(cz, cx, 10)
        H = np.concatenate([H, np.repeat(H[:, -1:], SHEET_EAST, 1)], 1)
        C = np.concatenate([C, np.repeat(C[:, -1:], cadd, 1)], 1)
        x, z = x0 + np.arange(nx + SHEET_EAST) * cell, z0 + np.arange(nz) * cell
        xc, zc = x0 + np.arange(cx + cadd) * ccell, z0 + np.arange(cz) * ccell
        # the ground read anew: a strip as long as the sheet, from the zone's west side to the map's end
        natural()
        e, s = map_left(x, z)
        a = int(np.searchsorted(x, ZONE[0] - ZONE_FADE))
        b, r = int((e.max(0) >= 0.0).sum()), int((s.max(1) >= 0.0).sum())
        SE.WORK = os.path.join(WORK, 'sheet-' + land_key())
        os.makedirs(SE.WORK, exist_ok=True)
        SE._G.clear()
        SE._M.clear()
        q = 3.0 * SE.INV_CELL + SE.MARGIN
        gx, gz = np.meshgrid(np.linspace(x[a] - q, x[b - 1] + q, 61), np.linspace(z[0] - q, z[r - 1] + q, 91))
        rx, rz = BC.world(K).inverse(gx.ravel(), gz.ravel())
        box = tuple(float(f(v / 4e3) * 4e3) for f, v in ((math.floor, rx.min()), (math.floor, rz.min()), (math.ceil, rx.max()), (math.ceil, rz.max())))
        fine, SE.REAL_CELL, SE.real_box = SE.REAL_CELL, 4.0 * SE.REAL_CELL, lambda _P: box
        SE.real_grid()
        SE.clim_grid()
        SE.model_water()
        BS.real_h = SE.real_h
        D = SE.SEWorld(K, cell, (x[a], z[0], x[b - 1], z[r - 1]))
        with contextlib.redirect_stdout(io.StringIO()):
            D.bake()
        X, Z = np.meshgrid(x[a:b], z[:r])
        join = XG.smooth(x1 - 32.0 * cell, x1, X)                      # (past the old east end there is nothing else)
        w = np.where(X >= x1, 1.0, np.maximum(anew(X, Z, (0.0, 1500.0)), join * XG.smooth(0.0, 1500.0, beside_fixed(X, Z))))
        H[:r, a:b] += (np.asarray(D.H, float)[:r, :b - a] - H[:r, a:b]) * w
        # THE CLIMATE, of all the sheet: the drawn bake read it off the first world's box (800 by 680 km), and past that box one row or
        # column of rain, warmth and rock ran on, 60% of the sheet in stripes up to 80 km long
        X, Z = np.meshgrid(xc, zc)
        rx, rz = (np.asarray(v).reshape(X.shape) for v in BC.world(K).inverse(X.ravel(), Z.ravel()))
        me, ms = map_left(xc, zc)
        m = out_of(first_box(), rx, rz) & (me >= 0.0) & (ms >= 0.0) & (XG.ORIGIN_PX[0] + rx / XG.M >= 0.0)
        C[m] = model_clim(HighRiftLand, (rx[m].min(), rz[m].min(), rx[m].max(), rz[m].max()), 2000.0, 'sheet-%s-c' % land_key())(rx[m], rz[m])
        SE.REAL_CELL = fine
        SE._M.clear()
        # what other bakes have baked: their own ground (the SE's was never put in the sheet), every tile's own climate
        Q = {'x0': x0, 'z0': z0, 'cell': cell, 'ccell': ccell, 'lo': lo, 'k': (hi - lo) / 65535.0}
        U = np.clip(np.round((H - lo) / Q['k']), 0, 65535).astype('<u2')
        into_sheet(U, C, Q, se_tiles(idx), GX)
        into_sheet(U, C, Q, sorted(fixed_tiles(idx)), GX, heights=False)
        H = U * Q['k'] + lo
        past_end(H, x, z, cell, True)
        # the climate runs on the same way, its two leans of the beds as numbers of two bytes
        F = np.concatenate([C[..., :3], C[..., 7:]], 2).astype(np.float32)
        B = np.ascontiguousarray(C[..., 3:7]).view('<i2').astype(np.float32)
        past_end(F, xc, zc, ccell, False)
        past_end(B, xc, zc, ccell, False)
        C = np.concatenate([np.round(F[..., :3]).astype(np.uint8), np.ascontiguousarray(np.round(B).astype('<i2')).view(np.uint8).reshape(B.shape[:2] + (4,)),
                            np.round(F[..., 3:]).astype(np.uint8)], 2)
        np.savez(p + '.tmp.npz', h=np.clip(np.round((H - lo) / (hi - lo) * 65535.0), 0, 65535).astype('<u2'), c=C)
        os.replace(p + '.tmp.npz', p + '.npz')
        SE._write(p + '.json', json.dumps(key).encode('utf-8'))
        print('  the sheet: %d columns more on its east side, %d of its posts read anew (%.0f s)' % (SHEET_EAST, int((w > 0.0).sum()), time.time() - t0), flush=True)
    q = np.load(p + '.npz')
    H, C = q['h'], q['c']
    SE._write(ph, H.tobytes())
    SE._write(pc, C.tobytes())
    idx['wide'] = dict(wd, h={'n': [nx + SHEET_EAST, nz], 'cell': cell}, c={'n': [cx + cadd, cz], 'cell': ccell}, box=[x0, z0, x1 + SHEET_EAST * cell, was['box'][3]],
                       min=float(H.min()) / 65535.0 * (hi - lo) + lo, max=float(H.max()) / 65535.0 * (hi - lo) + lo, before_high_rift=was)
    SE._write(os.path.join(GX, 'index.json'), json.dumps(idx, ensure_ascii=False).encode('utf-8'))
    _W.clear()


def land_key():
    """what the ground read anew depends on, short: a change of it bakes everything again"""
    q = (LAND_V, ZONE, ZONE_FADE, ROUND, WANDER, STAND, GULLIES, sorted(fixed_tiles()))
    return hashlib.md5(json.dumps(q).encode('utf-8')).hexdigest()[:10]


def sheet_edge(i, j, side):
    """the wide layer along a side of a tile, at the tile's own cells"""
    g = np.arange(int(round(TILE / TCELL)) + 1) * TCELL
    return wide_h(i * TILE + (0.0 if side == 'W' else TILE if side == 'E' else g), j * TILE + (0.0 if side == 'N' else TILE if side == 'S' else g))


CORNER_CELLS = 48


def open_edge(i, j, side):
    """what a side of these tiles is brought to where no tile lies beyond it: the wide layer, and at a corner where a tile somebody else
    baked stands, that tile's own height there (the layer reads it smoothed, up to 10 m off), over 768 m along the side"""
    e = sheet_edge(i, j, side)
    fx = fixed_tiles()
    for end in (0, 1):
        ci, cj = (i + (side == 'E'), j + end) if side in 'WE' else (i + end, j + (side == 'S'))      # the corner, in tiles
        for di, dj in ((-1, -1), (0, -1), (-1, 0), (0, 0)):
            if (ci + di, cj + dj) in fx:
                if ('c', ci, cj) not in _W:
                    _W['c', ci, cj] = float(SE._read_h(GX, ci + di, cj + dj)[-1 if dj else 0, -1 if di else 0])
                k = np.arange(len(e))[::-1 if end else 1]
                e = e + (_W['c', ci, cj] - e[-1 if end else 0]) * XG.smooth(CORNER_CELLS, 0.0, k.astype(float))
                break
    return e


GULLIES = ((390.0, 120.0, 71), (170.0, 38.0, 72), (80.0, 10.0, 73))      # drawn metres from one to the next, metres deep at most, seed


class HighRiftWorld(SE.SEWorld):
    def bank_envelope(self, bed, line):
        """the rivers' banks as the other bakes cut them, a cone from every point of the line, and where such a cone goes up through a high
        wall no longer one: spurs, and gullies that run down between them to the water, the finer ones joining the larger. (The Westa Klira
        falls 540 m into a siphon pit: its gorge stood as if a round cutter had been pushed along the line)"""
        E, d = super().bank_envelope(bed, line), self.river_d
        x, z = np.meshgrid(self.s0 + np.arange(E.shape[1]) * self.cell, self.t0 + np.arange(E.shape[0]) * self.cell)
        k = XG.smooth(RIVER_CLEAR, 260.0, d) * anew(x, z, (600.0, 3000.0))
        there = np.isfinite(E)
        if not (there & (k > 0.0)).any():
            return E
        off, at = ndimage.distance_transform_edt(~there, return_indices=True)       # (the cones end a little over the ground: they go on here)
        E = E[at[0], at[1]] + BD.BANK_FAR * self.cell * off
        # the wall itself stands nearer here and farther there
        w = k * 0.42 * np.maximum(d - RIVER_CLEAR, 0.0) / self.cell
        jj, ii = np.indices(E.shape)
        E = ndimage.map_coordinates(E, [jj + w * gnoise(x / 430.0 + 3.3, z / 430.0 + 17.1, 9403), ii + w * gnoise(x / 430.0 + 61.9, z / 430.0 + 8.4, 9404)], order=1, mode='nearest')
        # the pattern is drawn out down the wall: a place reads it most of the way back to the water
        s = ndimage.gaussian_filter(d, 64.0 / self.cell, mode='nearest')
        gz, gx = np.gradient(s, self.cell)
        u, v = x - 0.62 * s * gx, z - 0.62 * s * gz
        a, b = u + 46.0 * gnoise(x / 190.0, z / 190.0, 9401), v + 46.0 * gnoise(x / 190.0 + 31.7, z / 190.0 + 5.9, 9402)
        for size, deep, seed in GULLIES:
            if size > 3.0 * self.cell:
                r = np.clip(1.0 - np.abs(gnoise(a / size, b / size, 9400 + seed)) * 1.5, 0.0, 1.0)      # 1 along a gully's bed
                E = E - np.minimum(0.45 * d, deep) * k * (r * r - 0.35)
        E = E + (ndimage.gaussian_filter(E, 1.0, mode='nearest') - E) * k      # (what is narrower than two cells drew their rims as combs)
        return np.where(off * self.cell < 160.0, E, np.inf)

    def _foot_only(self, grade, floor):
        """a pass that grades the shores, its cut kept to the wall's foot"""
        H0 = self.H.copy()
        grade(floor)
        u = np.clip((ndimage.distance_transform_edt(~self.wet) * self.cell - WALL_FROM) / (WALL_BY - WALL_FROM), 0.0, 1.0)
        self.H = H0 + (self.H - H0) * (1.0 - u * u * (3.0 - 2.0 * u))

    def _shores(self, floor=None):
        self._foot_only(super()._shores, floor)

    def _gentle_shores(self, floor=None):
        self._foot_only(super()._gentle_shores, floor)


SE.open_edge = open_edge
SE.SEWorld = HighRiftWorld


SELand0 = SE.SELand


class HighRiftLand:
    """XG.Land's climate and its lithology as they are; beside the SE bake's tiles its pale desert floors reach over in tongues, for
    along their edge two rocks met in a ruled line"""

    def __init__(self):
        self.L = XG.land()
        self.se = SELand0()
        n = 4
        ny, nx = self.L.E.shape
        X, Z = np.meshgrid((np.arange(0, nx + n, n) - XG.ORIGIN_PX[0]) * XG.M, (np.arange(0, ny + n, n) - XG.ORIGIN_PX[1]) * XG.M)
        d = BC.world(K).forward(X.ravel(), Z.ravel())
        self.n, self.d = n, beside_fixed(np.asarray(d[0]).reshape(X.shape), np.asarray(d[1]).reshape(X.shape),
                                         se_tiles() or [(9999, 9999)])

    def to_se(self, X, Z):
        """drawn metres to the nearest of the SE bake's tiles"""
        return ndimage.map_coordinates(self.d, [(XG.ORIGIN_PX[1] + Z / XG.M) / self.n, (XG.ORIGIN_PX[0] + X / XG.M) / self.n], order=1, mode='nearest')

    def climate(self, X, Z, H):
        return self.L.climate(X, Z, H)

    def litho(self, X, Z, H, slope):
        d = self.to_se(X, Z)
        d = d + 2600.0 * XG.vn(X, Z, 24000.0, 81) + 1500.0 * XG.vn(X, Z, 9000.0, 82) + 700.0 * XG.vn(X, Z, 3500.0, 83)
        u = np.clip(self.L.litho(X, Z, H, slope), 0, 1)
        m = d < 1500.0
        return np.where(m, self.se.litho(X, Z, H, slope), u) if m.any() else u


SE.SELand = HighRiftLand


# ---------------------------------------------------------------------------------------------------------------- the merge
def into_sheet(H, C, q, tiles, folder, have=None, heights=True):
    """the posts H (two-byte steps) and climate cells C of a sheet q inside these tiles take the tiles' own ground, so far land and near
    are one land. have: the tiles there are, where a tile's open edges were brought to the sheet: near those the sheet stays as it is"""
    for (i, j) in tiles:
        nc = int(round(TILE / SE.CCELL)) + 1
        cb = np.frombuffer(zlib.decompress(open(os.path.join(folder, 'tiles', 't_%d_%d_c.z' % (i, j)), 'rb').read()), np.uint8).reshape(nc, nc, 10)
        for A, fine, dst, cell in (((SE._read_h(folder, i, j), TCELL, H, q['cell']),) if heights else ()) + ((cb, SE.CCELL, C, q['ccell']),):
            # the sheet's posts in the tile (its climate cells need not start on the tile's corner), and where they are in it
            g = []
            for o, w0, n in ((i * TILE, q['x0'], dst.shape[1]), (j * TILE, q['z0'], dst.shape[0])):
                k = np.arange(max(0, math.ceil((o - w0) / cell - 1e-6)), min(n - 1, math.floor((o + TILE - w0) / cell + 1e-6)) + 1)
                m = w0 + k * cell - o
                f = np.round(m / fine).astype(int)
                if k.size and np.abs(f * fine - m).max() > 0.01:
                    raise SystemExit('the wide layer\'s posts do not lie on tile %d,%d\'s cells' % (i, j))
                g.append((k, m, f))
            (qi, mi, fi), (qj, mj, fj) = g
            ok = np.ones((qj.size, qi.size), bool)
            if have is not None:
                ok &= past_map(i, j, fine)[fj[:, None], fi[None, :]] <= 0.0
                for side, far in (((i - 1, j), mi[None, :] >= OPEN_KEEP), ((i + 1, j), mi[None, :] <= TILE - OPEN_KEEP),
                                  ((i, j - 1), mj[:, None] >= OPEN_KEEP), ((i, j + 1), mj[:, None] <= TILE - OPEN_KEEP)):
                    if side not in have:
                        ok &= far
            jj, ii = np.nonzero(ok)
            v = A[fj[jj], fi[ii]]
            dst[qj[jj], qi[ii]] = v if A is cb else np.clip(np.round((v - q['lo']) / q['k']), 0, 65535).astype(np.uint16)


def far_land(tiles, have):
    """the wide layer inside these tiles takes the tiles' own ground, but near an open edge, which is brought to the posts, and past the
    map's end, where the tiles take theirs from the posts. Idempotent."""
    w = wide()
    H, C = w['h'].copy(), w['c'].copy()
    into_sheet(H, C, w, tiles, OUT, have)
    print('  the wide layer: %d of its posts moved to these tiles\' ground' % int((H != w['h']).sum()), flush=True)
    w.update(h=H, c=C)
    SE._write(os.path.join(GX, 'wide_h.u16'), H.astype('<u2').tobytes())
    SE._write(os.path.join(GX, 'wide_clim.bin'), C.tobytes())


def on_taken(r):
    """is this a lake's row or a river's run that the SE bake laid on a tile this one has taken?"""
    q = str(r.get('id', '')).split('.')
    if q[0] != SE_ID:
        return False
    if q[1] == 'river':
        return (int(q[2]), int(q[3])) in TAKEN
    return q[1] == 'lake' and (int(math.floor(r['x'] / TILE)), int(math.floor(r['z'] / TILE))) in TAKEN


def merge():
    """this bake's tiles and records into Greater Xanadu's drawn bake. Idempotent; the other expansions are left as they are."""
    own_p = os.path.join(OUT, 'index.json')
    if not os.path.exists(own_p) or not os.path.exists(os.path.join(GX, 'index.json')):
        print('merge: nothing to merge (%s or %s missing)' % (own_p, os.path.join(GX, 'index.json')))
        return 1
    me = json.load(open(own_p, encoding='utf-8'))
    sheet()
    idx = SE.gx_index()
    fx = fixed_tiles(idx)
    idx['tile']['list'] = [t for t in idx['tile']['list'] if tuple(t) in fx]
    for key in ('lakes', 'rivers', 'streams_lines'):
        idx[key] = [r for r in idx[key] if not str(r.get('id', '')).startswith(ID + '.') and not on_taken(r)]
    if idx.get('se_expansion'):
        idx['se_expansion']['tiles'] = [list(t) for t in se_tiles(idx)]
    os.makedirs(os.path.join(GX, 'tiles'), exist_ok=True)
    added = []
    for i, j in me['tiles']:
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
    far_land([(i, j) for i, j in added], {tuple(t) for t in allt})
    idx['lakes'] += me['lakes']
    idx['rivers'] += me['rivers']
    idx['streams_lines'] += [{'id': r['id'], 'name': r['name'], 'w': r['w'], 'km2': 1000.0, 'river': True, 'pts': r['pts']}
                             for r in me['rivers']]
    idx[KEY] = {'from': FROM, 'plan': PLAN, 'tiles': added, 'regions': me['regions'], 'water_rule': me['water_rule']}
    SE._write(os.path.join(GX, 'index.json'), json.dumps(idx, ensure_ascii=False).encode('utf-8'))
    print('merged into godot/data/xanadu-drawn: %d tiles added (%d in all), %d lake rows, %d river runs' % (
        len(added), len(allt), len(me['lakes']), len(me['rivers'])), flush=True)
    return 0


# ---------------------------------------------------------------------------------------------------------------- the checks
def eight_ways(A, cell):
    """how much of a height field's steep ground faces within 7 degrees of the raster's eight ways: 0.31 where it knows nothing of them,
    more where the scale model's pixels stand in it as squares and octagons"""
    A = ndimage.gaussian_filter(A, 100.0 / cell)
    gz, gx = np.gradient(A, cell)
    m = np.hypot(gx, gz) > 0.35
    a = np.degrees(np.arctan2(gz[m], gx[m])) % 45.0
    return float((np.minimum(a, 45.0 - a) < 7.0).mean()), float(m.mean())


def run_on(C):
    """how much of a grid of climate bytes is one row or column run on: the same ten bytes as the cell two before it, for eight cells"""
    out = np.zeros(C.shape[:2], bool)
    for ax in (0, 1):
        same = np.zeros(C.shape[:2], bool)
        same[(slice(None),) * ax + (slice(2, None),)] = (np.take(C, range(2, C.shape[ax]), ax) == np.take(C, range(C.shape[ax] - 2), ax)).all(-1)
        out |= ndimage.uniform_filter1d(same.astype(np.float32), 9, axis=ax) > 0.99
    return out


def crease(A, step):
    """how much of a tile's bending falls on the lines of a `step`-cell grid, over its share of the lines: 1 where the ground knows
    nothing of that grid, about `step` where it is straight between the grid's lines (what the wide layer draws)"""
    d2 = np.abs(A[:, 2:] - 2.0 * A[:, 1:-1] + A[:, :-2]).mean(axis=0)       # by column 1..n-2
    on = (np.arange(1, A.shape[1] - 1) % step) == 0
    return float(d2[on].mean() / max(d2.mean(), 1e-9))


def check():
    W = BC.world(K)
    P = SE.polygons()
    idx = SE.gx_index()
    me = idx.get(KEY)
    good = report(me is not None, 'the High Rift is merged into Greater Xanadu\'s index')
    if me is None:
        return 1
    have = {tuple(t) for t in idx['tile']['list']}
    mine = {tuple(t) for t in me['tiles']}
    want = region_tiles(W, P)
    good &= report(want <= have, 'every tile the regions cover is baked', '%d missing: %s' % (len(want - have), sorted(want - have)[:6]))
    good &= report(bool(mine) and not (mine & fixed_tiles(idx)), 'its tiles are its own', '%d tiles' % len(mine))
    files = all(os.path.exists(os.path.join(GX, 'tiles', 't_%d_%d_%s.z' % (i, j, s))) for i, j in mine for s in 'hcw')
    good &= report(files, 'every one is on disk in the drawn bake')
    left = [r['id'] for k in ('lakes', 'rivers', 'streams_lines') for r in idx[k] if on_taken(r)]
    good &= report(set(TAKEN) <= mine and not left, 'on the tiles it took from the SE bake lies its own land and water', '%d of the SE\'s rows left there' % len(left))
    se_own = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-se', 'index.json')
    if os.path.exists(se_own):
        q = json.load(open(se_own, encoding='utf-8'))
        good &= report(any(on_taken(r) for k in ('lakes', 'rivers') for r in q[k]), 'negative: the SE bake itself has rows there')
    for k in ('se_expansion', 'west_expansion'):
        t = (idx.get(k) or {}).get('tiles', [])
        good &= report(bool(t) and all(tuple(q) in have for q in t), 'the %s\'s tiles are still in the index' % k, '%d' % len(t))

    def H(i, j):
        return SE._read_h(GX, i, j)
    worst, n = 0.0, 0
    for (i, j) in sorted(mine):
        A = H(i, j)
        for (a, b, ni, nj) in ((A[:, -1], 0, i + 1, j), (A[:, 0], 1, i - 1, j), (A[-1, :], 2, i, j + 1), (A[0, :], 3, i, j - 1)):
            if (ni, nj) in have:
                B = H(ni, nj)
                worst = max(worst, float(np.abs(a - (B[:, 0], B[:, -1], B[0, :], B[-1, :])[b]).max()))
                n += 1
    good &= report(worst < 1.0 and n > 0, 'its tiles meet their neighbours at the seams', 'worst step %.2f m over %d seams' % (worst, n))
    t = sorted(mine)
    d = float(np.abs(H(*t[0])[:, -1] - H(*t[-1])[:, 0]).max())
    good &= report(d > 1.0, 'negative: unrelated edges differ', '%.1f m' % d)
    # no straight step where the baked ground ends, and the far land the same land as the near
    g = np.arange(int(round(TILE / TCELL)) + 1)
    step, neg, sides, corner = 0.0, [], 0, 0.0
    off, was, past = [], [], []
    for (i, j) in t:
        A = H(i, j)
        for side, (ni, nj) in (('W', (i - 1, j)), ('E', (i + 1, j)), ('N', (i, j - 1)), ('S', (i, j + 1))):
            if (ni, nj) not in have:
                e = {'W': A[:, 0], 'E': A[:, -1], 'N': A[0, :], 'S': A[-1, :]}[side]
                L = open_edge(i, j, side)
                step = max(step, float(np.abs(e - L).max()))
                S_ = np.abs(e - sheet_edge(i, j, side))
                corner = max(corner, float(S_.max()))
                step = max(step, float(S_[CORNER_CELLS:-CORNER_CELLS].max()))
                neg.append(float(np.abs(e[125:] - L[:-125]).max()))
                sides += 1
        q = g[::8]
        F = wide_h(i * TILE + q[None, :] * TCELL, j * TILE + q[:, None] * TCELL)
        off.append(float((np.abs(A[::8, ::8] - F) > 150.0).mean()))
        was.append(float((np.abs(A[::8, ::8][:, 16:] - F[:, :-16]) > 150.0).mean()))
        w = past_map(i, j, WIDE)
        if (w > 0.99).any():
            past.append((float(np.abs(A[::8, ::8] - F)[w > 0.99].max()), float(np.percentile(np.abs(A[::8, ::8] - F)[w <= 0.0], 95)) if (w <= 0.0).any() else 99.0))
    good &= report(sides > 0 and step < 1.0, 'no step where the baked ground ends', '%.2f m at most on %d open sides, %.1f m at a corner another bake\'s tile holds' % (step, sides, corner))
    good &= report(max(neg) > 20.0, 'negative: two kilometres along it is another height', '%.0f m' % max(neg))
    good &= report(max(off) < 0.02, 'the far land is the near land', 'over 150 m apart on %.2f%% of a tile at most' % (100.0 * max(off)))
    good &= report(max(was) > 0.02, 'negative: read two kilometres aside it is not', '%.1f%%' % (100.0 * max(was)))
    good &= report(bool(past) and max(p[0] for p in past) < 3.0, 'past the end of the map lies the wide layer\'s plain, no stripes', '%.1f m off it at most in %d tiles' % (max(p[0] for p in past) if past else -1, len(past)))
    good &= report(max(p[1] for p in past) > 3.0, 'negative: on the map the tiles have a relief of their own', '%.0f m' % max(p[1] for p in past))
    # no straight creases: the ground does not know the wide layer's grid; the wide layer, drawn at 16 m, does
    wb = idx['wide']
    nx, nz = wb['h']['n']
    wide = np.fromfile(os.path.join(GX, 'wide_h.u16'), '<u2').reshape(nz, nx).astype(float)
    lo, hi = wb.get('h_range') or idx['h_range']
    s = int(WIDE / TCELL)
    got, neg = [], []
    for (i, j) in t:
        got.append(crease(H(i, j), s))
        x = (i * TILE + np.arange(int(TILE / TCELL) + 1) * TCELL - wb['box'][0]) / wb['h']['cell']
        z = (j * TILE + np.arange(0, int(TILE / TCELL) + 1, s) * TCELL - wb['box'][1]) / wb['h']['cell']
        q = ndimage.map_coordinates(wide, np.meshgrid(z, x, indexing='ij'), order=1, mode='nearest')
        neg.append(crease(lo + q * (hi - lo) / 65535.0, s))
    good &= report(max(got) < 1.5, 'no creases along the wide layer\'s cells', 'bending on them %.2f times their share at most' % max(got))
    good &= report(min(neg) > 4.0, 'negative: the wide layer itself is creased along them', '%.1f times at least' % min(neg))
    # no pixels: the pits and their walls stand no more along the scale model's grid than across it; the model read as it is does
    plain = XG.Land()
    got, neg = [], []
    for (i, j) in t:
        if (i, j) == (-16, -7):
            continue                    # (one block among tiles others have baked: the model as it is)
        q = np.arange(0, 1001, 2) * TCELL
        sx, sz = np.meshgrid(i * TILE + q, j * TILE + q)
        rx, rz = W.inverse(sx.ravel(), sz.ravel())
        got.append(eight_ways(H(i, j)[::2, ::2], 2 * TCELL))
        neg.append(eight_ways(np.asarray(plain.base(np.asarray(rx).reshape(sx.shape), np.asarray(rz).reshape(sx.shape))) / math.sqrt(K), 2 * TCELL))
    share = [sum(a * b for a, b in q) / max(sum(b for _a, b in q), 1e-9) for q in (got, neg)]
    good &= report(share[0] < 0.345, 'its walls stand no more along the model\'s pixels than across them', '%.1f%% of them (31.1%% by chance)' % (100.0 * share[0]))
    good &= report(share[1] > 0.36, 'negative: read as it is, the model stands its walls along them', '%.1f%%' % (100.0 * share[1]))
    # the wide layer: land past the map's end that does not run on, and no stripes in its climate
    x, z = wb['box'][0] + np.arange(nx) * WIDE, wb['box'][1] + np.arange(nz) * WIDE
    e, s_ = map_left(x, z)
    far = [int(np.argmax(x > x[(e.min(0) >= 0.0).nonzero()[0].max()] + d)) for d in (10000.0, 30000.0)]
    col = [wide[:, c] - ndimage.gaussian_filter1d(wide[:, c], 40) for c in far]
    old = ndimage.gaussian_filter1d(wide[:, far[0]], 1)
    good &= report(abs(float(np.corrcoef(col[0], col[1])[0, 1])) < 0.35, 'past the map\'s east end the land goes on without straight ridges',
                   'columns 20 km apart agree %.2f' % float(np.corrcoef(col[0], col[1])[0, 1]))
    good &= report(float(np.corrcoef(old - ndimage.gaussian_filter1d(old, 40), col[0])[0, 1]) > 0.9, 'negative: a column run on agrees with itself')
    cx, cz = wb['c']['n']
    C = np.fromfile(os.path.join(GX, 'wide_clim.bin'), np.uint8).reshape(cz, cx, 10)
    me_, ms_ = map_left(wb['box'][0] + np.arange(cx) * wb['c']['cell'], wb['box'][1] + np.arange(cz) * wb['c']['cell'])
    on = (me_ >= 2.0) & (ms_ >= 2.0) & (map_left(wb['box'][0] + np.arange(cx) * wb['c']['cell'], wb['box'][1] + np.arange(cz) * wb['c']['cell'], west=True)[0] >= 2.0)
    now = float(run_on(C)[on].mean())
    good &= report(now < 0.02, 'no stripes in the wide layer\'s climate, as far as the map goes', '%.2f%% of it run on' % (100.0 * now))
    b0 = wb['before_high_rift']['c']['n']
    C0 = np.fromfile(os.path.join(GX, 'wide_clim.bin.hr0'), np.uint8).reshape(b0[1], b0[0], 10)
    was = float(run_on(C0)[on[:, :b0[0]]].mean())
    good &= report(was > 0.3, 'negative: as the other bakes left it, much of it is', '%.0f%%' % (100.0 * was))
    n_, mended = 0, []
    for (i, j) in sorted(fixed_tiles(idx)):
        p = os.path.join(GX, 'tiles', 't_%d_%d_c.z' % (i, j))
        if os.path.exists(p + '.hr0'):
            q = [float(run_on(np.frombuffer(zlib.decompress(open(f, 'rb').read()), np.uint8).reshape(501, 501, 10)[::4, ::4]).mean()) for f in (p, p + '.hr0')]
            mended.append(q)
    good &= report(bool(mended) and np.mean([q[0] for q in mended]) < 0.1 * np.mean([q[1] for q in mended]), 'nor in the tiles other bakes wrote',
                   '%d mended: %.1f%% run on, %.1f%% before' % (len(mended), 100.0 * np.mean([q[0] for q in mended]), 100.0 * np.mean([q[1] for q in mended])))
    bad, nl = 0, 0
    for L_ in idx['lakes']:
        if str(L_.get('id', '')).startswith(ID + '.'):
            nl += 1
            i, j = int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))
            hc = float(BD.sample_grid(H(i, j), i * TILE, j * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
            bad += int(hc > L_['level'] + 2.0)
    good &= report(bad <= max(2, nl // 50), 'its lakes stand over their beds', '%d of %d rows over dry ground' % (bad, nl))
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
    fx = fixed_tiles()
    gs = groups([t for t in region_tiles(W, P) if t not in fx])
    print('the High Rift drawn: %d tiles to bake in %d groups: %s' % (sum(len(g) for g in gs), len(gs), gs), flush=True)
    if '--plan' in argv or not gs:
        return 0
    T0 = time.time()
    os.makedirs(WORK, exist_ok=True)
    natural()
    sheet()
    if '--resume' not in argv:          # (a stopped bake goes on with --resume; otherwise every tile is baked anew)
        for i, j in SE.tiles_on_disk():
            for suf in 'hcw':
                os.remove(os.path.join(OUT, 'tiles', 't_%d_%d_%s.z' % (i, j, suf)))
    for n, g in enumerate(gs):
        SE.WORK = os.path.join(WORK, 'group-%d-%s' % (n, land_key()))
        os.makedirs(SE.WORK, exist_ok=True)
        SE._G.clear()
        SE._M.clear()
        box = group_box(W, g)
        SE.real_box = lambda _P, box=box: box
        SE.real_grid()
        SE.clim_grid()
        SE.model_water()
        print('  group %d: its real ground, climate and water ready (%.0f s)' % (n, time.time() - T0), flush=True)
        for (i, j) in g:
            if os.path.exists(os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % (i, j))):
                continue
            r = SE.bake_tile(i, j)
            shutil.copyfile(os.path.join(SE.WORK, 'tile_%d_%d.json' % (i, j)), os.path.join(WORK, 'tile_%d_%d.json' % (i, j)))
            print('  tile %d,%d: %.0f to %.0f m, %d wet cells, %d lake rows, %d river runs, %.0f s (%.0f s in all)' % (
                i, j, r['min'], r['max'], r['wet_cells'], len(r['lakes']), len(r['rivers']), r['s'], time.time() - T0), flush=True)
            e = ease_past_map(i, j)
            if e > 0.0:
                print('    past the map\'s end on %.0f%% of it: the wide layer\'s ground' % (100.0 * e), flush=True)
    SE.WORK = WORK
    for _ in range(6):                  # (a tile with two or three open sides and a neighbour halves its seams' last metres a round)
        if not SE.stitch():
            break
    with contextlib.redirect_stdout(io.StringIO()):          # (it names the SE expansion's own folder)
        doc = SE.write_own_index(W, SE.tile_range(W, P))
    doc.update(format='krator-gx-high-rift-expansion', **{'from': FROM, 'plan': PLAN})
    SE._write(os.path.join(OUT, 'index.json'), json.dumps(doc, ensure_ascii=False).encode('utf-8'))
    merge()
    print('done in %.0f s' % (time.time() - T0), flush=True)
    return 0


if __name__ == '__main__':
    import bake_natural_land            # noqa: E402  (the step after the four bakes: off while this one runs, and on again)
    sys.exit(bake_natural_land.around(main, sys.argv[1:], (sys.modules[__name__], 'GX'), (SE, 'GX')))
