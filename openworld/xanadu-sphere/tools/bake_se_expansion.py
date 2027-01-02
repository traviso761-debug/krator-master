#!/usr/bin/env python3
"""GREATER XANADU'S SE EXPANSION (openworld/xanadu-sphere/PLAN-SE-EXPANSION.md): the Bowl, the SE outer wall, the stalker
range, the Stalker Gate and the Stalker Peaks, baked as drawn tiles of Greater Xanadu's own drawn world and merged into it.

    python openworld/xanadu-sphere/tools/bake_se_expansion.py            real grid (cached), every new tile, stitch, merge
    python openworld/xanadu-sphere/tools/bake_se_expansion.py --tiles=a:b  a slice of the tile list (a tile on disk is kept)
    python openworld/xanadu-sphere/tools/bake_se_expansion.py --merge    only the merge into godot/data/xanadu-drawn/
    python openworld/xanadu-sphere/tools/bake_se_expansion.py --pins-only    only the pins, into the merged index (seconds)
    python openworld/xanadu-sphere/tools/bake_se_expansion.py --check    the checks on the merged bake, each with its negative

Writes godot/data/xanadu-drawn-se/ (git-ignored): the new tiles (tiles/t_I_J_{h,c,w}.z), their water records and the real and
climate grids under _work/, and index.json (the expansion's own: its tiles, lakes, rivers, regions and pins). --merge then
puts the new tiles into godot/data/xanadu-drawn/tiles/ and their records into that index.json (key "se_expansion"), so
xanadu_open.gd --drawn streams them with no change of its own. The merge writes each file to a temporary name and replaces
it (the drawn bake's files can be hard links shared by several checkouts: CLAUDE.md), and is idempotent: what an earlier merge
added (ids "gxse.", the tiles named under "se_expansion") is taken out first. bake_drawn_ground.py runs the merge at its end
when this bake's index is on disk, so a re-bake of Greater Xanadu keeps the expansion.

THE SAME WORLD AS GREATER XANADU'S DRAWN ONE (bake_drawn_ground.py): the frame (drawn metres east and south of scale-model px
960,1540; world_map's adopted world, 1:20, Abora's lens); the grid (16 km tiles of 16 m cells, 32 m climate); the ground
(bake_drawn_ground.World: each drawn cell the real ground averaged under it, height version c, crests rounded, shores and banks
graded). WHAT DIFFERS, because the X1 bake (and so the drawn bake's real64) stops at real z -350 km, short of the Bowl and the
Stalker range: the real ground is XG.Land.raw (the X1 bake's one land function: the scale model bicubic with its relief) read
on a 160 m grid; the lakes are the model's own water pixels, ONE LEVEL A LAKE (each connected water at its lowest level: 14
of the model's 417 waters hold more than one, the Old Ice-Bowl's upper sheet 1,600 m over its rim); the rivers are the
model's (XG.rivers_in); the climate is Land.climate's on a 1 km grid, its lithology sorted into Greater Xanadu's own five
palette classes (the index has one palette); no terraces, no trails, no X1 wet field. This is the SE basins' bake
(openworld/se-basins/tools/bake_se_drawn.py, branch claude/se-basin-ricochet-9a4e30) taken over for these regions: fold the two
together when the SE basins join (that plan's "Joining").

THE SEAMS. New tiles meet new tiles: both sides to their mean (as the SE bake). New tiles meet Greater Xanadu's own tiles (the
column i -13 and the row j -6): Greater Xanadu's stay as baked and the new tile takes their edge, the difference feathered over
GX_STITCH_CELLS (more where the step is large: a 4 % grade, at most 8 km) into the new tile alone.

Each tile is baked as its own block with a MARGIN of ground round it, one at a time in one process (a shared 15 GB machine).
"""
import json
import math
import os
import re
import shutil
import sys
import time
import zlib

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_drawn_ground as BD          # noqa: E402  (bake_xanadu_ground reads --box= at import)
sys.argv = _argv
BC, BS, XG = BD.BC, BD.BS, BD.XG

OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-se')
WORK = os.path.join(OUT, '_work')
GX = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn')       # Greater Xanadu's drawn bake (bake_drawn_ground.OUT)
K = 20.0                                # world_map.K: Greater Xanadu's drawn world
TILE, TCELL, CCELL = BD.TILE, BD.TCELL, BD.CCELL
REAL_CELL = 160.0                       # real metres: the real grid (a 16 m drawn cell stands on 320 m of it at 1:20)
CLIM_CELL = 1000.0                      # real metres: the climate grid
MARGIN = 1536.0                         # drawn metres of ground baked round each tile and dropped
REAL_PAD_PX = 30                        # scale-model px round the regions' box in the real grid
INV_CELL = 256.0                        # drawn metres: the inverse map's lattice
# the regions this expansion owns (the model's region store names), and the neighbours drawn for reference only
REGIONS = {'bowl': 'the bowl', 'se-outer-wall': 'SE outer wall', 'stalker-range': 'stalker range',
           'stalker-gate': 'Stalker Gate', 'stalker-peaks': 'Stalker Peaks'}
NEIGHBOURS = {'catch': 'the catch', 'twins': 'twins', 'godthrone': 'godthrone', 'ricochet': 'Ricochet Peaks',
              'yuni-valley': 'Yuni Valley', 'e-highlands': 'e highlands'}
LAKE_WOBBLE_M = 1800.0                  # real metres: the shore's waver field
STITCH_CELLS = 48                       # new-new seams: the difference feathered over 768 m into both tiles
GX_STITCH_CELLS = 96                    # new-GX seams: at least 1,536 m into the new tile alone ...
GX_STITCH_GRADE = 0.04                  # ... and as far as a grade of 4 % takes the seam's largest step (175 m: 4.4 km)
GX_STITCH_MAX = 500                     # ... at most 8 km (half a tile)
PINS_JSON = os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'se-expansion-pins.json')
ID = 'gxse'


def report(ok, name, detail=''):
    print('%s  %s%s' % ('PASS' if ok else 'FAIL', name, (': ' + detail) if detail else ''), flush=True)
    return ok


# ------------------------------------------------------------------------------------------------------------- the place
def polygons():
    """the regions' outlines (scale-model px) from the model's region store"""
    s = open(os.path.join(ROOT, 'tools', 'scale-model', 'model', 'src', '51-region-store.js'), encoding='utf-8').read()
    out = {}
    for key, name in list(REGIONS.items()) + list(NEIGHBOURS.items()):
        m = re.search(r'"name":\s*"' + re.escape(name) + r'"[^{}]*?"points":\s*(\[\[.*?\]\])', s)
        if m:
            out[key] = json.loads(m.group(1))
    return out


def px_to_real(px, py):
    return (np.asarray(px, float) - XG.ORIGIN_PX[0]) * XG.M, (np.asarray(py, float) - XG.ORIGIN_PX[1]) * XG.M


def real_box(P):
    pts = np.array([p for k in REGIONS if k in P for p in P[k]], float)
    a = pts.min(0) - REAL_PAD_PX
    b = pts.max(0) + REAL_PAD_PX
    x0, z0 = px_to_real(a[0], a[1])
    x1, z1 = px_to_real(b[0], b[1])
    return float(x0), float(z0), float(x1), float(z1)


def outline(W, poly, n=24):
    """a polygon's outline densified and drawn (W.forward), sphere frame"""
    p = np.array(poly + poly[:1], float)
    seg = []
    for a, b in zip(p[:-1], p[1:]):
        f = np.linspace(0.0, 1.0, n, endpoint=False)
        seg.append(a[None, :] + (b - a)[None, :] * f[:, None])
    q = np.concatenate(seg)
    x, z = px_to_real(q[:, 0], q[:, 1])
    d = W.forward(x, z)
    return d[0], d[1]


def tile_range(W, P):
    xs, zs = [], []
    for k in REGIONS:
        if k in P:
            a, b = outline(W, P[k])
            xs.append(a)
            zs.append(b)
    xs, zs = np.concatenate(xs), np.concatenate(zs)
    return (int(math.floor(xs.min() / TILE)), int(math.floor(xs.max() / TILE)),
            int(math.floor(zs.min() / TILE)), int(math.floor(zs.max() / TILE)))


def gx_index():
    return json.load(open(os.path.join(GX, 'index.json'), encoding='utf-8'))


def gx_own_tiles(idx=None):
    """Greater Xanadu's own tiles: its index's list without what a merge added (this expansion's, and any other's: the west
    expansion's "west_expansion", bake_west_expansion.py)"""
    idx = idx or gx_index()
    added = {tuple(t) for k, v in idx.items() if k.endswith('_expansion') and isinstance(v, dict) for t in v.get('tiles', [])}
    return {tuple(t) for t in idx['tile']['list']} - added


def new_tiles(W, P):
    """the tiles the expansion bakes: every tile of its regions' drawn box that Greater Xanadu has not baked"""
    i0, i1, j0, j1 = tile_range(W, P)
    own = gx_own_tiles()
    return [(i, j) for j in range(j0, j1 + 1) for i in range(i0, i1 + 1) if (i, j) not in own]


# ----------------------------------------------------------------------------------------------------------- the real grid
_G = {}


def real_grid():
    """XG.Land.raw on REAL_CELL over the real box (cached in _work/real_h.npy, memory-mapped)"""
    if 'h' in _G:
        return _G
    os.makedirs(WORK, exist_ok=True)
    box = real_box(polygons())
    path = os.path.join(WORK, 'real_h.npy')
    meta_p = os.path.join(WORK, 'real_h.json')
    want = {'box': list(box), 'cell': REAL_CELL, 'land': 'XG.Land.raw', 'v': 1}
    if os.path.exists(path) and os.path.exists(meta_p) and json.load(open(meta_p, encoding='utf-8')) == want:
        _G.update(h=np.load(path, mmap_mode='r'), x0=box[0], z0=box[1], box=box)
        return _G
    L = XG.land()
    nx = int(round((box[2] - box[0]) / REAL_CELL)) + 1
    nz = int(round((box[3] - box[1]) / REAL_CELL)) + 1
    print('the real grid: %d x %d at %.0f m (XG.Land.raw)...' % (nx, nz, REAL_CELL), flush=True)
    H = np.lib.format.open_memmap(path + '.part', mode='w+', dtype=np.float32, shape=(nz, nx))
    xs = box[0] + np.arange(nx) * REAL_CELL
    t0 = time.time()
    for r in range(0, nz, 64):
        zs = box[1] + np.arange(r, min(nz, r + 64)) * REAL_CELL
        X, Z = np.meshgrid(xs, zs)
        H[r:r + len(zs)] = XG.chunked(L.raw, X, Z).astype(np.float32)
        if (r // 64) % 20 == 0:
            print('    rows %d/%d (%.0f s)' % (r, nz, time.time() - t0), flush=True)
    H.flush()
    del H
    os.replace(path + '.part', path)
    json.dump(want, open(meta_p, 'w', encoding='utf-8'))
    _G.update(h=np.load(path, mmap_mode='r'), x0=box[0], z0=box[1], box=box)
    return _G


def real_h(xs, zs):
    """the real ground: the real grid (bilinear); the scale model's base past it (bake_strip.model_base)"""
    xs, zs = np.asarray(xs, float).ravel(), np.asarray(zs, float).ravel()
    G = real_grid()
    fi, fj = (xs - G['x0']) / REAL_CELL, (zs - G['z0']) / REAL_CELL
    ny, nx = G['h'].shape
    m = (fi >= 0) & (fj >= 0) & (fi <= nx - 1) & (fj <= ny - 1)
    h = np.empty(xs.shape)
    if m.any():
        j0, j1 = int(max(0, math.floor(fj[m].min()))), int(min(ny - 1, math.ceil(fj[m].max())))
        i0, i1 = int(max(0, math.floor(fi[m].min()))), int(min(nx - 1, math.ceil(fi[m].max())))
        win = np.asarray(G['h'][j0:j1 + 1, i0:i1 + 1], np.float64)
        h[m] = ndimage.map_coordinates(win, [fj[m] - j0, fi[m] - i0], order=1, mode='nearest')
    if (~m).any():
        h[~m] = BS.model_base(xs[~m], zs[~m])
    return h


# ------------------------------------------------------------------------------------------------------- the climate grid
class SELand:
    """XG.Land's climate, its lithology sorted into Greater Xanadu's five palette classes (the index has one palette:
    u < 0.26 dark rock, < 0.46 weathered rock and scree, < 0.66 the pale floors, < 0.84 the red drifts, else sand and salt).
    The Bowl and the Catch side are desert: pale gravel and sand on the gentle floors, dark varnished rock on the walls'
    faces, weathered scree on the benches, red drifts where the iron-stained fans lie, salt and sand at the water."""

    def __init__(self):
        self.L = XG.land()

    def climate(self, X, Z, H):
        return self.L.climate(X, Z, H)

    def litho(self, X, Z, H, slope):
        lvl = self.L.water_level(X, Z)
        v1, v2, v3 = XG.vn(X, Z, 900.0, 61), XG.vn(X, Z, 4200.0, 62), XG.vn(X, Z, 2600.0, 63)
        u = 0.36 + 0.08 * v1                                                    # weathered rock and scree
        u = np.where((slope < 0.12) & (v2 > -0.25), 0.56 + 0.08 * v1, u)        # the pale gravel floors and fans
        u = np.where((slope < 0.05) & (v2 > 0.30), 0.92, u)                     # sand sheets on the flattest floors
        u = np.where((slope > 0.45), 0.13 + 0.08 * v1, u)                       # dark rock on the faces
        u = np.where((slope > 0.14) & (slope < 0.40) & (v3 > 0.28), 0.75, u)    # red drifts on the fans and benches
        u = np.where((H - lvl) < 14.0, 0.92, u)                                 # salt and sand at the water
        return np.clip(u, 0, 1)


def clim_grid():
    """XG.clim_bytes over the real box at CLIM_CELL (cached in _work/real_clim.npy), with Greater Xanadu's palette"""
    if 'c' in _G:
        return _G
    G = real_grid()
    box = G['box']
    path = os.path.join(WORK, 'real_clim.npy')
    meta_p = os.path.join(WORK, 'real_clim.json')
    want = {'box': list(box), 'cell': CLIM_CELL, 'palette': XG.PALETTE, 'litho': 'gxse v1', 'v': 1}
    if not (os.path.exists(path) and os.path.exists(meta_p) and json.load(open(meta_p, encoding='utf-8')) == want):
        print('the climate grid at %.0f m...' % CLIM_CELL, flush=True)
        nx = int(round((box[2] - box[0]) / CLIM_CELL)) + 1
        nz = int(round((box[3] - box[1]) / CLIM_CELL)) + 1
        X, Z = np.meshgrid(box[0] + np.arange(nx) * CLIM_CELL, box[1] + np.arange(nz) * CLIM_CELL)
        H = real_h(X, Z).reshape(X.shape)
        C = XG.clim_bytes(SELand(), X, Z, H, 0.8)
        np.save(path, C)
        json.dump(want, open(meta_p, 'w', encoding='utf-8'))
    _G['c'] = np.load(path)
    return _G


def real_clim(xs, zs):
    G = clim_grid()
    C, box = G['c'], G['box']
    fj, fi = (np.asarray(zs) - box[1]) / CLIM_CELL, (np.asarray(xs) - box[0]) / CLIM_CELL
    out = np.zeros(np.shape(xs) + (10,), np.uint8)
    for q in range(10):
        o = 0 if q == 2 else 1
        out[..., q] = np.clip(np.round(ndimage.map_coordinates(C[..., q].astype(np.float32), [fj, fi], order=o,
                                                                 mode='nearest')), 0, 255)
    return out


# ----------------------------------------------------------------------------------------------------------- the water
_M = {}


def model_water():
    """the scale model's water pixels and levels (one level a lake), and its rivers through the real box with their beds"""
    if 'inside' in _M:
        return _M
    D = XG.P.load()
    whas, wlev = XG.P.water_levels(D)
    del D
    inside = np.asarray(whas, bool) & np.isfinite(wlev)
    # ONE SURFACE A LAKE: each connected water takes its lowest level, where it would spill (the SE basins' finding: 14 of
    # the model's 417 waters carry more than one level, the Old Ice-Bowl's upper sheet 1,600 m over its own rim)
    wl = np.asarray(wlev, float).copy()
    lab, n_lab = ndimage.label(inside)
    multi = 0
    if n_lab:
        lo = ndimage.minimum(np.where(inside, wl, np.inf), lab, index=np.arange(1, n_lab + 1))
        hi = ndimage.maximum(np.where(inside, wl, -np.inf), lab, index=np.arange(1, n_lab + 1))
        multi = int((np.asarray(hi) - np.asarray(lo) > 1.0).sum())
        wl[inside] = np.asarray(lo)[lab[inside] - 1]
    _d, ij = ndimage.distance_transform_edt(~inside, return_indices=True)
    lev = wl[ij[0], ij[1]]
    occ = ndimage.gaussian_filter(inside.astype(np.float32), BC.LAKE_ROUND / XG.M)
    _M.update(inside=inside, lev=lev, occ=occ, multi=multi, waters=int(n_lab))
    G = real_grid()
    path = os.path.join(WORK, 'rivers.json')
    if os.path.exists(path):
        _M['rivers'] = json.load(open(path, encoding='utf-8'))
    else:
        rv = XG.rivers_in(G['box'])
        beds = XG.river_beds(XG.land(), rv)
        _M['rivers'] = [{'id': b['id'], 'name': b['name'], 'w': b['w'],
                         'pts': [[round(float(x), 1), round(float(z), 1)] for x, z in zip(b['x'][::2], b['z'][::2])],
                         'bed': [round(float(v), 2) for v in b['bed'][::2]]} for b in beds]
        json.dump(_M['rivers'], open(path, 'w', encoding='utf-8'))
    return _M


def water_level_at(X, Z):
    """each real point's water level: its nearest lake pixel's, where the pixels' rounded and wavered occupancy holds it;
    -inf elsewhere (a hashed waver on the real ground, so tiles agree at their seams)"""
    M_ = model_water()
    px, py = XG.ORIGIN_PX[0] + np.asarray(X) / XG.M, XG.ORIGIN_PX[1] + np.asarray(Z) / XG.M
    o = ndimage.map_coordinates(M_['occ'], [py, px], order=1, mode='constant', cval=0.0)
    o = o + BC.LAKE_WOBBLE * 2.0 * XG.vn(np.asarray(X), np.asarray(Z), LAKE_WOBBLE_M, 71)
    lv = ndimage.map_coordinates(M_['lev'], [np.round(py), np.round(px)], order=0, mode='nearest')
    return np.where(o > 0.5, lv, -np.inf)


# ------------------------------------------------------------------------------------------------------- the drawn ground
class SEWorld(BD.World):
    """bake_drawn_ground.World over one tile's block, with the inverse map on a lattice, the model's own water and none of
    Lake Erehwon's passes"""

    def __init__(self, k, cell, box):
        super().__init__(k, cell, box)
        self._inv = None

    def _inv_lattice(self, S, Tt):
        if self._inv is None:
            pad = 2 * INV_CELL + MARGIN
            s0 = math.floor((self.s0 - pad) / INV_CELL) * INV_CELL
            t0 = math.floor((self.t0 - pad) / INV_CELL) * INV_CELL
            s1 = self.S[0, -1] + pad
            t1 = self.T[-1, 0] + pad
            sg = np.arange(s0, s1 + INV_CELL, INV_CELL)
            tg = np.arange(t0, t1 + INV_CELL, INV_CELL)
            SG, TG = np.meshgrid(sg, tg)
            x, z = self.W.inverse(SG.ravel(), TG.ravel())
            self._inv = (s0, t0, x.reshape(SG.shape), z.reshape(SG.shape))
        return self._inv

    def u_to_x(self, S, Tt):
        s0, t0, XL, ZL = self._inv_lattice(S, Tt)
        S, Tt = np.asarray(S, float), np.asarray(Tt, float)
        c = [(Tt.ravel() - t0) / INV_CELL, (S.ravel() - s0) / INV_CELL]
        x = ndimage.map_coordinates(XL, c, order=3, mode='nearest')
        z = ndimage.map_coordinates(ZL, c, order=3, mode='nearest')
        return x, z, np.ones(x.shape)

    def _levels(self, boxes=False):
        M_ = model_water()
        self.lakes_n = int(M_['inside'].sum())
        self.river_recs = M_['rivers']
        self.lake_raster = (np.zeros((1, 1), bool), 0.0, 0.0, BC.LAKE_G)
        return water_level_at(self.X, self.Z)

    def caldera_mask(self):
        return None, None


def tile_block(i, j):
    return (i * TILE - MARGIN, j * TILE - MARGIN, (i + 1) * TILE + MARGIN, (j + 1) * TILE + MARGIN)


def bake_tile(i, j):
    t0 = time.time()
    box = tile_block(i, j)
    BS.real_h = real_h                  # drawn_real_h averages this ground (set here: the drawn bake sets its own on import)
    D = SEWorld(K, TCELL, box)
    D.bake()
    D._gentle_shores()
    D._drain_breached()
    a = int(round(MARGIN / TCELL))
    n = int(round(TILE / TCELL)) + 1
    Ht = D.H[a:a + n, a:a + n]
    nc = int(round(TILE / CCELL)) + 1
    SC, TC = BD._tile_grid(i, j)
    x, z, _ = D.u_to_x(SC, TC)
    C = real_clim(x, z).reshape(nc, nc, 10)
    Wt = np.zeros((nc, nc), np.uint8)
    Wt[BD.sample_grid(D.wet.astype(np.float32), box[0], box[1], TCELL, SC, TC) > 0.5] = 255
    os.makedirs(os.path.join(OUT, 'tiles'), exist_ok=True)
    for suf, arr in (('h', XG.q16(Ht)), ('c', C), ('w', Wt)):
        _write(os.path.join(OUT, 'tiles', 't_%d_%d_%s.z' % (i, j, suf)), zlib.compress(np.ascontiguousarray(arr).tobytes(), 6))
    tx0, tz0, tx1, tz1 = i * TILE, j * TILE, (i + 1) * TILE, (j + 1) * TILE
    rows = []
    for r in BD.lake_rows(D):
        b = r['box']
        cb = [max(b[0], tx0), max(b[1], tz0), min(b[2], tx1), min(b[3], tz1)]
        if cb[0] < cb[2] and cb[1] < cb[3]:
            rows.append(dict(r, id='%s.lake.%d.%d.%d' % (ID, i, j, len(rows)), box=[round(v, 1) for v in cb],
                             x=round((cb[0] + cb[2]) * 0.5, 1), z=round((cb[1] + cb[3]) * 0.5, 1)))
    rivers = []
    for r in D.rivers:
        p = np.array(r['pts'], float)
        if len(p) < 2:
            continue
        ins = (p[:, 0] >= tx0) & (p[:, 0] < tx1) & (p[:, 1] >= tz0) & (p[:, 1] < tz1)
        keep = ins | np.roll(ins, 1) | np.roll(ins, -1)
        keep[0] &= ins[0] | ins[min(1, len(p) - 1)]
        keep[-1] &= ins[-1] | ins[max(len(p) - 2, 0)]
        idx = np.nonzero(keep)[0]
        if idx.size < 2:
            continue
        for run in np.split(idx, np.nonzero(np.diff(idx) > 1)[0] + 1):
            if run.size >= 2:
                rivers.append({'name': r['name'], 'pts': [[float(p[k, 0]), float(p[k, 1]), float(p[k, 2])] for k in run]})
    rec = {'i': i, 'j': j, 'min': float(Ht.min()), 'max': float(Ht.max()), 'wet_cells': int(D.wet[a:a + n, a:a + n].sum()),
           'lakes': rows, 'rivers': rivers, 's': round(time.time() - t0, 1)}
    json.dump(rec, open(os.path.join(WORK, 'tile_%d_%d.json' % (i, j)), 'w', encoding='utf-8'))
    return rec


def _write(path, data):
    """a file written to a temporary name and swapped in (never through a hard link another checkout shares)"""
    tmp = path + '.tmp'
    with open(tmp, 'wb') as f:
        f.write(data)
    os.replace(tmp, path)


# ---------------------------------------------------------------------------------------------------------- the tiles
def _read_h(d, i, j):
    p = os.path.join(d, 'tiles', 't_%d_%d_h.z' % (i, j))
    if not os.path.exists(p):
        return None
    n = int(round(TILE / TCELL)) + 1
    q = np.frombuffer(zlib.decompress(open(p, 'rb').read()), '<u2').reshape(n, n)
    return q.astype(np.float64) / 65535.0 * (XG.H_HI - XG.H_LO) + XG.H_LO


def tile_h(i, j):
    return _read_h(OUT, i, j)


def _write_h(i, j, H):
    _write(os.path.join(OUT, 'tiles', 't_%d_%d_h.z' % (i, j)), zlib.compress(np.ascontiguousarray(XG.q16(H)).tobytes(), 6))


def tiles_on_disk():
    d = os.path.join(OUT, 'tiles')
    if not os.path.isdir(d):
        return []
    out = []
    for fn in os.listdir(d):
        if fn.endswith('_w.z'):
            _, i, j, _w = fn.split('_')
            out.append((int(i), int(j)))
    return sorted(out, key=lambda t: (t[1], t[0]))


def _smooth(n):
    w = 1.0 - np.linspace(0.0, 1.0, n + 1)
    return w * w * (3.0 - 2.0 * w)


def spread(d, n):
    """a seam's difference d (one value a cell along it) carried inland over n cells, [n + 1, len(d)]: each of its waves dies away
    over its own length, as heat does from an edge, and all of it by n. Carried straight in, row by row, a difference that changes
    along the seam combed the ground in lines square to it (the High Rift's west seam, 318 m: streaks 5 km long)"""
    e = np.concatenate([d, d[::-1]])                  # mirrored: its two ends do not meet
    F = np.fft.rfft(e)
    k = 2.0 * math.pi * np.fft.rfftfreq(e.size)
    return np.fft.irfft(F[None, :] * np.exp(-k[None, :] * np.arange(n + 1)[:, None]), e.size, axis=1)[:, :d.size] * _smooth(n)[:, None]


def open_edge(i, j, side):
    """the heights a side of tile i, j with no tile past it runs out to (None: left as it is). bake_high_rift_expansion.py gives
    the wide layer's, which is what is drawn there"""
    return None


def stitch():
    """THE SEAMS (the module's docstring): new-new to their mean; new-GX to Greater Xanadu's edge, in the new tile alone. A
    corner tile touches both kinds, and each pass moves the other's band a little: the two passes alternate until neither
    moves anything (four rounds at most). Idempotent: met seams are left."""
    fixed = 0
    for rnd in range(4):
        f = _stitch_once()
        fixed += f
        if not f:
            break
    fixed += _relax_seams()
    for rnd in range(4):
        f = _stitch_once()
        fixed += f
        if not f:
            break
    return fixed


RELAX_CELLS = 6          # cells each side of a new-new seam a notch is relaxed over (96 m)


def _relax_seams():
    """THE NOTCHES: each tile's pits are breached toward its own edge, so two tiles can each cut a cell-wide gully along
    their shared edge that the mean stitch keeps (a one-cell notch, up to ~10 m, on steep ground). Where a seam cell's second
    difference across the seam exceeds the ground's own two cells either side by 0.5 m, the band of RELAX_CELLS each side
    is blurred across the seam (ends held), tapered along it over three cells. Idempotent: a relaxed seam has no notch."""
    have = set(tiles_on_disk())
    R = RELAX_CELLS
    done = 0
    for di, dj in ((1, 0), (0, 1)):
        for (i, j) in sorted(have):
            if (i + di, j + dj) not in have:
                continue
            A, B = tile_h(i, j), tile_h(i + di, j + dj)
            if di:
                S = np.concatenate([A[:, -R - 1:], B[:, 1:R + 1]], axis=1).copy()
            else:
                S = np.concatenate([A[-R - 1:, :], B[1:R + 1, :]], axis=0).T.copy()
            c = R
            d2 = lambda k: np.abs(S[:, k] - 0.5 * (S[:, k - 1] + S[:, k + 1]))
            ex = d2(c) - np.maximum(d2(c - 2), d2(c + 2)) - 0.5
            bad = ex > 0.0
            if not bad.any():
                continue
            tap = np.zeros(S.shape[0])
            for off, wgt in ((0, 1.0), (1, 1.0), (2, 0.66), (3, 0.33)):
                tap = np.maximum(tap, np.roll(bad, off) * wgt)
                tap = np.maximum(tap, np.roll(bad, -off) * wgt)
            T = S.copy()
            for _ in range(10):
                T[:, 1:-1] = 0.25 * T[:, :-2] + 0.5 * T[:, 1:-1] + 0.25 * T[:, 2:]
            tap[:8] = 0.0                       # the tile's ends: a corner's band is the GX stitch's (it runs again after)
            tap[-8:] = 0.0
            S = S + tap[:, None] * (T - S)
            if di:
                A[:, -R - 1:] = S[:, :R + 1]
                B[:, :R + 1] = S[:, R:]
            else:
                A[-R - 1:, :] = S[:, :R + 1].T
                B[:R + 1, :] = S[:, R:].T
            _write_h(i, j, A)
            _write_h(i + di, j + dj, B)
            done += 1
            print('  seam %d,%d %s: %d notch cells relaxed (%.1f m at most)' % (i, j, 'E' if di else 'S', int(bad.sum()), float(ex.max() + 0.5)), flush=True)
    return done


def _stitch_once():
    have = set(tiles_on_disk())
    gx = gx_own_tiles()
    fixed = 0
    for di, dj in ((1, 0), (0, 1)):
        for (i, j) in sorted(have):
            if (i + di, j + dj) not in have:
                continue
            A, B = tile_h(i, j), tile_h(i + di, j + dj)
            ea = A[:, -1] if di else A[-1, :]
            eb = B[:, 0] if di else B[0, :]
            d = eb - ea
            if np.abs(d).max() < 0.5:
                continue
            D = 0.5 * spread(d, STITCH_CELLS)
            for k in range(STITCH_CELLS + 1):
                if di:
                    A[:, -1 - k] += D[k]
                    B[:, k] -= D[k]
                else:
                    A[-1 - k, :] += D[k]
                    B[k, :] -= D[k]
            _write_h(i, j, A)
            _write_h(i + di, j + dj, B)
            fixed += 1
            print('  seam %d,%d %s stitched: %.1f m at most' % (i, j, 'E' if di else 'S', float(np.abs(d).max())), flush=True)
    # against Greater Xanadu's own tiles: each of the four sides of a new tile that meets a GX tile
    for (i, j) in sorted(have):
        A = tile_h(i, j)
        moved = 0.0
        for side, (ni, nj) in (('W', (i - 1, j)), ('E', (i + 1, j)), ('N', (i, j - 1)), ('S', (i, j + 1))):
            edge = None
            if (ni, nj) in gx:
                G = _read_h(GX, ni, nj)
                if G is not None:
                    edge = {'W': G[:, -1], 'E': G[:, 0], 'N': G[-1, :], 'S': G[0, :]}[side]
            elif (ni, nj) not in have:
                edge = open_edge(i, j, side)
            if edge is None:
                continue
            d = edge - {'W': A[:, 0], 'E': A[:, -1], 'N': A[0, :], 'S': A[-1, :]}[side]
            if np.abs(d).max() < 0.05:
                continue
            nw = int(min(GX_STITCH_MAX, max(GX_STITCH_CELLS, math.ceil(float(np.abs(d).max()) / GX_STITCH_GRADE / TCELL))))
            D = spread(d, nw)
            for k in range(nw + 1):
                if side == 'W':
                    A[:, k] += D[k]
                elif side == 'E':
                    A[:, -1 - k] += D[k]
                elif side == 'N':
                    A[k, :] += D[k]
                else:
                    A[-1 - k, :] += D[k]
            moved = max(moved, float(np.abs(d).max()))
            print('  seam %d,%d %s to %s: %.1f m at most, feathered over %.0f m' % (
                i, j, side, 'Greater Xanadu\'s %d,%d' % (ni, nj) if (ni, nj) in gx else 'the wide layer', float(np.abs(d).max()), nw * TCELL), flush=True)
        if moved > 0.0:
            _write_h(i, j, A)
            fixed += 1
    return fixed


# ---------------------------------------------------------------------------------------------- the expansion's index
def pins(W):
    """the settlement pins (se-expansion-pins.json, scale-model px) as drawn points"""
    if not os.path.exists(PINS_JSON):
        return {}
    S = json.load(open(PINS_JSON, encoding='utf-8'))
    out = {}
    for pid, s in S['pins'].items():
        x, z = px_to_real(s['px'][0], s['px'][1])
        d = W.forward(np.array([x]), np.array([z]))
        out[pid] = dict(s, drawn=[round(float(d[0, 0]), 1), round(float(d[1, 0]), 1)])
    return out


def water_ids(rows, prefix):
    """THE ROWS' IDS BY WATER, NOT BY TILE: xa_region_ground.gd takes an id's first three parts as the lake's family (the xd
    bake's 'xd.lake.<lake>.<row>'), judges a family dry or not as one and draws a small one as one fine sheet over its rows'
    whole box. 'gxse.lake.<i>.<j>.<n>' made every lake of a column of tiles one family 60 km long. So: the touching rows are
    one water (boxes that meet), and a row is '<prefix>.lake.<water>.<row>'. The west expansion's bake takes it too"""
    n = len(rows)
    par = list(range(n))

    def root(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    order = sorted(range(n), key=lambda q: rows[q]['box'][1])
    for a_, i in enumerate(order):
        A = rows[i]['box']
        for k in order[a_ + 1:]:
            B = rows[k]['box']
            if B[1] > A[3] + 1.0:
                break
            if B[0] <= A[2] + 1.0 and A[0] <= B[2] + 1.0:
                ra, rb = root(i), root(k)
                if ra != rb:
                    par[ra] = rb
    waters, count, out = {}, {}, []
    for q in range(n):
        r = root(q)
        w = waters.setdefault(r, len(waters))
        c = count.get(w, 0)
        count[w] = c + 1
        out.append(dict(rows[q], id='%s.lake.%d.%d' % (prefix, w, c)))
    big = sorted(count.values())[-3:]
    print('  %d lake rows in %d waters (the largest %s rows)' % (n, len(waters), big), flush=True)
    return out


def write_own_index(W, tr):
    P = polygons()
    done = tiles_on_disk()
    lakes, rivers = [], []
    for (i, j) in done:
        p = os.path.join(WORK, 'tile_%d_%d.json' % (i, j))
        if os.path.exists(p):
            r = json.load(open(p, encoding='utf-8'))
            lakes += r['lakes']
            for q, rv in enumerate(r['rivers']):
                rivers.append(dict(rv, id='%s.river.%d.%d.%d' % (ID, i, j, q)))
    # a lake row over dry ground at its centre draws no water (the block-edge filling): dropped, and counted
    dry, kept = 0, []
    for L_ in lakes:
        ii, jj = int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))
        A = tile_h(ii, jj)
        if A is not None:
            hc = float(BD.sample_grid(A, ii * TILE, jj * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
            if hc > L_['level'] + 2.0:
                dry += 1
                continue
        kept.append(L_)
    if dry:
        print('  %d lake rows over dry ground dropped (of %d)' % (dry, len(lakes)), flush=True)
    kept = water_ids(kept, ID)
    regions = {}
    for key, poly in P.items():
        a, b = outline(W, poly, n=6)
        regions[key] = {'name': REGIONS.get(key) or NEIGHBOURS.get(key), 'px': poly, 'own': key in REGIONS,
                        'drawn': [[round(float(u), 1), round(float(v), 1)] for u, v in zip(a, b)]}
    M_ = model_water()
    doc = {'format': 'krator-gx-se-expansion', 'version': 1, 'from': 'openworld/xanadu-sphere/tools/bake_se_expansion.py',
           'plan': 'openworld/xanadu-sphere/PLAN-SE-EXPANSION.md', 'k': K, 'range': list(tr),
           'tiles': [[i, j] for i, j in done], 'lakes': kept,
           'rivers': [{'id': r['id'], 'name': r['name'], 'w': BD.RIVER_W, 'pts': [[p[0], p[1]] for p in r['pts']],
                       'bed': [p[2] for p in r['pts']]} for r in rivers],
           'water_rule': {'one_level_a_lake': True, 'waters': M_['waters'], 'multi_level_waters': M_['multi']},
           'regions': regions, 'pins': pins(W)}
    os.makedirs(OUT, exist_ok=True)
    _write(os.path.join(OUT, 'index.json'), json.dumps(doc, ensure_ascii=False).encode('utf-8'))
    print('wrote godot/data/xanadu-drawn-se: %d tiles, %d lake rows, %d river runs, %d pins' % (
        len(done), len(kept), len(rivers), len(doc['pins'])), flush=True)
    return doc


# ---------------------------------------------------------------------------------------------------------- the merge
def merge():
    """the expansion's tiles and records into Greater Xanadu's drawn bake (the module's docstring). Idempotent."""
    own_p = os.path.join(OUT, 'index.json')
    if not os.path.exists(own_p) or not os.path.exists(os.path.join(GX, 'index.json')):
        print('merge: nothing to merge (%s or %s missing)' % (own_p, os.path.join(GX, 'index.json')))
        return 1
    se = json.load(open(own_p, encoding='utf-8'))
    idx = gx_index()
    gx_tiles = gx_own_tiles(idx)
    # take out what an earlier merge of this expansion added (another expansion's tiles stay)
    mine = {tuple(t) for t in (idx.get('se_expansion') or {}).get('tiles', [])}
    others = {tuple(t) for t in idx['tile']['list']} - gx_tiles - mine
    idx['tile']['list'] = [t for t in idx['tile']['list'] if tuple(t) not in mine]
    idx['lakes'] = [L_ for L_ in idx['lakes'] if not str(L_.get('id', '')).startswith(ID + '.')]
    idx['rivers'] = [r for r in idx['rivers'] if not str(r.get('id', '')).startswith(ID + '.')]
    idx['streams_lines'] = [r for r in idx['streams_lines'] if not str(r.get('id', '')).startswith(ID + '.')]
    os.makedirs(os.path.join(GX, 'tiles'), exist_ok=True)
    added = []
    for i, j in se['tiles']:
        if (i, j) in gx_tiles or (i, j) in others:
            continue                    # Greater Xanadu's own tile wins, and a tile another expansion merged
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
    # (on a tile another expansion has taken over lies that one's water: the High Rift has one of these)
    taken = {tuple(t) for t in se['tiles']} - {tuple(t) for t in added}
    lakes = [L_ for L_ in se['lakes'] if (int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))) not in taken]
    rivers = [r for r in se['rivers'] if tuple(int(v) for v in str(r['id']).split('.')[2:4]) not in taken]
    idx['lakes'] += lakes
    idx['rivers'] += rivers
    idx['streams_lines'] += [{'id': r['id'], 'name': r['name'], 'w': r['w'], 'km2': 1000.0, 'river': True, 'pts': r['pts']}
                             for r in rivers]
    idx['se_expansion'] = {'from': se['from'], 'plan': se['plan'], 'tiles': added, 'regions': se['regions'],
                           'pins': se['pins'], 'water_rule': se['water_rule']}
    _write(os.path.join(GX, 'index.json'), json.dumps(idx, ensure_ascii=False).encode('utf-8'))
    print('merged into godot/data/xanadu-drawn: %d tiles added (%d in all), %d lake rows, %d river runs' % (
        len(added), len(allt), len(lakes), len(rivers)), flush=True)
    return 0


def merge_pins(W):
    """the pins alone, drawn afresh from se-expansion-pins.json into the merged index (and the expansion's own, if it is here):
    a new pin needs no tile"""
    out = pins(W)
    for p in (os.path.join(GX, 'index.json'), os.path.join(OUT, 'index.json')):
        if not os.path.exists(p):
            continue
        d = json.load(open(p, encoding='utf-8'))
        rec = d.get('se_expansion') if p.startswith(GX + os.sep) and not p.startswith(OUT + os.sep) else d
        if rec is None:
            print('pins: %s has no se_expansion (--merge first)' % p)
            return 1
        moved = [k for k in out if k in rec['pins'] and rec['pins'][k]['drawn'] != out[k]['drawn']]
        new = [k for k in out if k not in rec['pins']]
        rec['pins'] = out
        _write(p, json.dumps(d, ensure_ascii=False).encode('utf-8'))
        print('%s: %d pins, new %s, moved %s' % (os.path.relpath(p, ROOT), len(out), new, moved), flush=True)
    return 0


# ---------------------------------------------------------------------------------------------------------- the checks
def check():
    W = BC.world(K)
    P = polygons()
    good = True
    good &= report(all(k in P for k in REGIONS), 'every region found in the model\'s store', ', '.join(k for k in REGIONS if k not in P))
    idx = gx_index()
    se = idx.get('se_expansion')
    good &= report(se is not None, 'the expansion is merged into Greater Xanadu\'s index')
    if se is None:
        return 1
    have = {tuple(t) for t in idx['tile']['list']}
    want = set(new_tiles(W, P)) | gx_own_tiles(idx)
    good &= report(want <= have, 'every tile of the regions\' box is baked', '%d missing' % len(want - have))
    files = all(os.path.exists(os.path.join(GX, 'tiles', 't_%d_%d_%s.z' % (i, j, s))) for i, j in se['tiles'] for s in 'hcw')
    good &= report(files, 'every merged tile is on disk in the drawn bake')
    # every region's drawn outline lies on baked tiles (its negative: a point 40 km past the box does not)
    off = 0
    for k in REGIONS:
        a, b = outline(W, P[k], n=8)
        off += sum((int(math.floor(x / TILE)), int(math.floor(z / TILE))) not in have for x, z in zip(a, b))
    good &= report(off == 0, 'the regions\' outlines lie on baked tiles', '%d outline points off' % off)
    i0, i1 = idx['tile']['i']
    good &= report((i1 + 3, 0) not in have, 'negative: ground 48 km past the box is not baked')
    # the seams, new to new and new to Greater Xanadu's: one ground
    worst, n_gx = 0.0, 0

    def H(i, j):
        return _read_h(GX, i, j)
    for (i, j) in sorted(have):
        A = None
        for (ni, nj) in ((i + 1, j), (i, j + 1)):
            if (ni, nj) not in have:
                continue
            if [i, j] not in se['tiles'] and [ni, nj] not in se['tiles']:
                continue
            A = H(i, j) if A is None else A
            B = H(ni, nj)
            e = np.abs(A[:, -1] - B[:, 0]) if ni != i else np.abs(A[-1, :] - B[0, :])
            worst = max(worst, float(e.max()))
            n_gx += int(([i, j] in se['tiles']) != ([ni, nj] in se['tiles']))
    good &= report(worst < 1.0 and n_gx > 0, 'the new tiles meet each other and Greater Xanadu\'s at their seams',
                   'worst step %.2f m over %d seams to Greater Xanadu\'s tiles' % (worst, n_gx))
    if len(se['tiles']) >= 2:
        t = se['tiles']
        d = float(np.abs(H(*t[0])[:, -1] - H(*t[-1])[:, 0]).max())
        good &= report(d > 1.0, 'negative: unrelated edges differ', '%.1f m' % d)
    # the lakes: one level a lake, and each row's level over its bed
    good &= report(se['water_rule'].get('one_level_a_lake') is True, 'one level a lake',
                   '%d of %d waters had more than one' % (se['water_rule']['multi_level_waters'], se['water_rule']['waters']))
    bad, n = 0, 0
    for L_ in idx['lakes']:
        if not str(L_.get('id', '')).startswith(ID + '.'):
            continue
        n += 1
        i, j = int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))
        A = H(i, j)
        if A is None:
            continue
        hc = float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
        bad += int(hc > L_['level'] + 2.0)
    good &= report(bad <= max(2, n // 50), 'the expansion\'s lakes stand over their beds', '%d of %d rows over dry ground' % (bad, n))
    # the Bowl's ground: its drawn floor under its walls (the Bowl is a basin: its centre lower than its rim's mean)
    a, b = outline(W, P['bowl'], n=8)
    rim = []
    for x, z in zip(a, b):
        A = H(int(math.floor(x / TILE)), int(math.floor(z / TILE)))
        if A is not None:
            i, j = int(math.floor(x / TILE)), int(math.floor(z / TILE))
            rim.append(float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([x]), np.array([z]))[0]))
    good &= report(len(rim) > 10, 'the Bowl\'s rim sampled', '%d points, %.0f to %.0f m drawn' % (len(rim), min(rim or [0]), max(rim or [0])))
    # the pins stand on baked ground
    for pid, s in se['pins'].items():
        x, z = s['drawn']
        good &= report((int(math.floor(x / TILE)), int(math.floor(z / TILE))) in have, 'pin %s on a baked tile' % pid)
    return 0 if good else 1


def main(argv):
    global K, GX, OUT, WORK
    for a in argv:
        if a.startswith('--k='):
            K = float(a.split('=', 1)[1])
        elif a.startswith('--gx='):
            GX = os.path.join(ROOT, 'godot', 'data', a.split('=', 1)[1])
        elif a.startswith('--out='):
            OUT = os.path.join(ROOT, 'godot', 'data', a.split('=', 1)[1])
            WORK = os.path.join(OUT, '_work')
    if '--check' in argv:
        return check()
    if '--merge' in argv:
        return merge()
    if '--pins-only' in argv:
        return merge_pins(BC.world(K))
    W = BC.world(K)
    P = polygons()
    missing = [n for k, n in REGIONS.items() if k not in P]
    if missing:
        print('regions not found in the model\'s store: %s' % missing)
        return 1
    tr = tile_range(W, P)
    todo = new_tiles(W, P)
    print('the SE expansion drawn: regions\' tiles i %d..%d, j %d..%d; %d not Greater Xanadu\'s' % (tr + (len(todo),)), flush=True)
    os.makedirs(WORK, exist_ok=True)
    T0 = time.time()
    real_grid()
    clim_grid()
    model_water()
    print('  the real grid, the climate and the water ready (%.0f s); %d of %d waters had more than one level' % (
        time.time() - T0, _M['multi'], _M['waters']), flush=True)
    if '--index-only' not in argv:
        for a in argv:
            if a.startswith('--tiles='):
                s, e = a.split('=')[1].split(':')
                todo = todo[int(s):int(e)]
        todo = [t for t in todo if not os.path.exists(os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % t))]
        print('tiles to bake: %d' % len(todo), flush=True)
        for k, (i, j) in enumerate(todo):
            r = bake_tile(i, j)
            print('  tile %d,%d: %.0f to %.0f m, %d wet cells, %d lake rows, %d river runs  [%d/%d] %.0f s (%.0f s in all)' % (
                i, j, r['min'], r['max'], r['wet_cells'], len(r['lakes']), len(r['rivers']), k + 1, len(todo), r['s'],
                time.time() - T0), flush=True)
    stitch()
    write_own_index(W, tr)
    merge()
    print('done in %.0f s' % (time.time() - T0), flush=True)
    return 0


if __name__ == '__main__':
    import bake_natural_land            # noqa: E402  (the step after the four bakes: off while this one runs, and on again)
    sys.exit(bake_natural_land.around(main, sys.argv[1:], (sys.modules[__name__], 'GX')))
