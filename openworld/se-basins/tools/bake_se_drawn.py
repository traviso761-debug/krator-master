#!/usr/bin/env python3
"""THE SE BASINS AND RICOCHET PEAKS, DRAWN (openworld/se-basins/PLAN.md): the Loom Chasms, the Siphon Pits, the Slabfields
and Ricochet Peaks as one streamed region, drawn exactly as Greater Xanadu's drawn world draws its land, so its tiles join
that world later without a re-bake.

    python openworld/se-basins/tools/bake_se_drawn.py            real grid (cached), every tile, the wide layer, the index
    python openworld/se-basins/tools/bake_se_drawn.py --tiles=a:b  a slice of the tile list (resumes: a tile on disk is kept)
    python openworld/se-basins/tools/bake_se_drawn.py --index-only the wide layer and the index from the tiles on disk
    python openworld/se-basins/tools/bake_se_drawn.py --check      the checks on the bake, each with its negative

Writes godot/data/se-basins-drawn/ (git-ignored): index.json, wide_h.u16, wide_clim.bin, tiles/t_I_J_{h,c,w}.z, and its
working files under _work/ (the real grid, each tile's water records).

THE SAME WORLD AS GREATER XANADU'S DRAWN ONE (openworld/xanadu-sphere/tools/bake_drawn_ground.py):
  - the frame: drawn metres east (x) and south (z) of scale-model px 960,1540; world_map's adopted world (1:20, Abora's lens,
    no place held, Erehwon drawn where it is); BC.world(K) is the very map;
  - the grid: 16 km tiles of 16 m cells (32 m climate), the tile (i, j) covering [16000 i, 16000 (i + 1)) as theirs, so a tile
    of ours drops into godot/data/xanadu-drawn/tiles/ under its own name;
  - the ground: bake_drawn_ground.World (each drawn cell the real ground averaged under it, height version c about Lake
    Erehwon's level, crests rounded, shores and river banks graded as cones);
  - the real ground: XG.Land.raw, the X1 bake's one land function (the scale model bicubic with its relief), read here on a
    160 m grid (the X1 wide layer stops short of the SE; its 16 m tiles never reached it).
WHAT DIFFERS (each because the X1 bake never covered the SE): the lakes are the scale model's own water pixels (their levels
model.wlev), their shores rounded and wavered by a hashed field on the real ground (not a per-box random field), so two tiles
agree at their seam; the rivers are the model's (XG.rivers_in, beds XG.river_beds); the climate bytes are Land.climate's
with a lithology and palette of the SE's flood basalts, loess and salt (LITHO, PALETTE below); there is no wet field but the
lakes (no X1 hydrology ran here), no terraces and no trails yet (settlements come after the look: PLAN.md).
Each tile is baked as its own block with a MARGIN of ground round it (the cones and the crest filter reach no farther), one
at a time in one process: the machine is shared (2026-12-21: 0.6 GB free beside the other sessions).
"""
import json
import math
import os
import re
import sys
import time
import zlib

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'tools'))
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_drawn_ground as BD          # noqa: E402  (bake_xanadu_ground reads --box= at import)
sys.argv = _argv
BC, BS, XG, HS = BD.BC, BD.BS, BD.XG, BD.HS

OUT = os.path.join(ROOT, 'godot', 'data', 'se-basins-drawn')
WORK = os.path.join(OUT, '_work')
K = 20.0                                # world_map.K: Greater Xanadu's drawn world
TILE, TCELL, CCELL = BD.TILE, BD.TCELL, BD.CCELL
WCELL, WCCELL = BD.WCELL, BD.WCCELL
WIDE_MARGIN = 48000.0                   # drawn metres of far land round the tiles (the rings reach far: the rest is the sky's)
REAL_CELL = 160.0                       # real metres: the real grid (a 16 m drawn cell stands on 320 m of it at 1:20)
CLIM_CELL = 1000.0                      # real metres: the climate grid
MARGIN = 1536.0                         # drawn metres of ground baked round each tile and dropped
REAL_PAD_PX = 30                        # scale-model px round the four polygons' box in the real grid
INV_CELL = 256.0                        # drawn metres: the inverse map's lattice (the map is smooth this far from Abora's lens)
REGIONS = {'loom-chasms': 'Loom Chasms', 'siphon-pits': 'Siphon Pits', 'slabfields': 'The Slabfields',
           'ricochetpeaks': 'Ricochet Peaks'}
NEIGHBOURS = {'stalker-gate': 'Stalker Gate', 'stalker-peaks': 'Stalker Peaks', 'bowl': 'The Bowl'}
LAKE_WOBBLE_M = 1800.0                  # real metres: the shore's waver field (BC.LAKE_WOBBLE of a rounded pixel)
SEED = 20261221
# the SE's rock: dark flood basalt on the faces, weathered basalt and grus on the benches, pale loess on the gentle floors,
# oxidised red basalt in drifts, salt and sand at the water (u: XG.clim_bytes's lithology, its colour the palette's)
PALETTE = [[0.26, 0.085, 0.082, 0.080, 'dark flood basalt'], [0.46, 0.255, 0.215, 0.170, 'weathered basalt and grus'],
           [0.66, 0.520, 0.455, 0.340, 'pale loess'], [0.84, 0.340, 0.170, 0.110, 'oxidised red basalt'],
           [1.01, 0.640, 0.600, 0.520, 'salt flat and shore sand']]
STATIONS_JSON = os.path.join(ROOT, 'openworld', 'se-basins', 'stations.json')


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
    pts = np.array([p for k in REGIONS for p in P[k]], float)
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
        a, b = outline(W, P[k])
        xs.append(a)
        zs.append(b)
    xs, zs = np.concatenate(xs), np.concatenate(zs)
    return (int(math.floor(xs.min() / TILE)), int(math.floor(xs.max() / TILE)),
            int(math.floor(zs.min() / TILE)), int(math.floor(zs.max() / TILE)))


def point_in(poly, x, y):
    p = np.asarray(poly, float)
    inside = np.zeros(np.shape(x), bool)
    j = len(p) - 1
    for i in range(len(p)):
        xi, yi, xj, yj = p[i, 0], p[i, 1], p[j, 0], p[j, 1]
        c = ((yi > y) != (yj > y)) & (x < (xj - xi) * (y - yi) / np.where(yj - yi == 0, 1e-9, yj - yi) + xi)
        inside ^= c
        j = i
    return inside


# ----------------------------------------------------------------------------------------------------------- the real grid
_G = {}


def real_grid():
    """XG.Land.raw on REAL_CELL over the real box (cached in _work/real_h.npy, memory-mapped)"""
    if 'h' in _G:
        return _G
    os.makedirs(WORK, exist_ok=True)
    P = polygons()
    box = real_box(P)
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


BS.real_h = real_h                      # drawn_real_h averages this ground


# ------------------------------------------------------------------------------------------------------- the climate grid
class SELand:
    """XG.Land's climate with the SE's lithology (XG.clim_bytes calls L.climate and L.litho)"""

    def __init__(self):
        self.L = XG.land()

    def climate(self, X, Z, H):
        return self.L.climate(X, Z, H)

    def litho(self, X, Z, H, slope):
        lvl = self.L.water_level(X, Z)
        v1, v2, v3 = XG.vn(X, Z, 900.0, 61), XG.vn(X, Z, 4200.0, 62), XG.vn(X, Z, 2600.0, 63)
        u = 0.36 + 0.10 * v1                                                    # weathered basalt and grus
        u = np.where((slope < 0.14) & (v2 > -0.12), 0.56 + 0.08 * v1, u)        # loess on the gentle floors and benches
        u = np.where((slope > 0.45), 0.13 + 0.08 * v1, u)                       # dark basalt on the faces
        u = np.where((slope > 0.18) & (slope < 0.45) & (v3 > 0.22), 0.75, u)    # oxidised red basalt in drifts
        u = np.where((H - lvl) < 14.0, 0.92, u)                                 # salt and sand at the water
        return np.clip(u, 0, 1)


def clim_grid():
    """XG.clim_bytes over the real box at CLIM_CELL (cached in _work/real_clim.npy)"""
    if 'c' in _G:
        return _G
    G = real_grid()
    box = G['box']
    path = os.path.join(WORK, 'real_clim.npy')
    meta_p = os.path.join(WORK, 'real_clim.json')
    want = {'box': list(box), 'cell': CLIM_CELL, 'palette': PALETTE, 'v': 1}
    if not (os.path.exists(path) and os.path.exists(meta_p) and json.load(open(meta_p, encoding='utf-8')) == want):
        print('the climate grid at %.0f m...' % CLIM_CELL, flush=True)
        nx = int(round((box[2] - box[0]) / CLIM_CELL)) + 1
        nz = int(round((box[3] - box[1]) / CLIM_CELL)) + 1
        X, Z = np.meshgrid(box[0] + np.arange(nx) * CLIM_CELL, box[1] + np.arange(nz) * CLIM_CELL)
        H = real_h(X, Z).reshape(X.shape)
        pal = XG.PALETTE
        XG.PALETTE = PALETTE
        try:
            C = XG.clim_bytes(SELand(), X, Z, H, 0.8)
        finally:
            XG.PALETTE = pal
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
    """the scale model's water pixels and levels, and its rivers through the real box with their beds"""
    if 'inside' in _M:
        return _M
    D = XG.P.load()
    whas, wlev = XG.P.water_levels(D)
    del D
    inside = np.asarray(whas, bool) & np.isfinite(wlev)
    # ONE SURFACE A LAKE: the model's water pixels carry their own levels, and 14 of its 417 connected waters hold more than one
    # (the Old Ice-Bowl at Ricochet's High Bowl: 5,094 and 6,910 m over ground of 3,862-5,270 m, so the higher stands 1,600 m
    # over its own rim). Each connected water takes its lowest level, where it would spill
    wl = np.asarray(wlev, float).copy()
    lab, n_lab = ndimage.label(inside)
    if n_lab:
        lo = ndimage.minimum(np.where(inside, wl, np.inf), lab, index=np.arange(1, n_lab + 1))
        wl[inside] = np.asarray(lo)[lab[inside] - 1]
    _d, ij = ndimage.distance_transform_edt(~inside, return_indices=True)
    lev = wl[ij[0], ij[1]]
    occ = ndimage.gaussian_filter(inside.astype(np.float32), BC.LAKE_ROUND / XG.M)
    _M.update(inside=inside, lev=lev, occ=occ)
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
    -inf elsewhere (BC.Drawn._levels' rule, with a hashed waver on the real ground, so tiles agree at their seams)"""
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
    """tile (i, j)'s block: the tile and MARGIN round it, on the 16 m lattice"""
    return (i * TILE - MARGIN, j * TILE - MARGIN, (i + 1) * TILE + MARGIN, (j + 1) * TILE + MARGIN)


def bake_tile(i, j):
    t0 = time.time()
    box = tile_block(i, j)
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
        with open(os.path.join(OUT, 'tiles', 't_%d_%d_%s.z' % (i, j, suf)), 'wb') as f:
            f.write(zlib.compress(np.ascontiguousarray(arr).tobytes(), 6))
    # the tile's water records, cut to the tile (the block's margin is a neighbour's): lake rows and river lines
    tx0, tz0, tx1, tz1 = i * TILE, j * TILE, (i + 1) * TILE, (j + 1) * TILE
    rows = []
    for r in BD.lake_rows(D):
        b = r['box']
        cb = [max(b[0], tx0), max(b[1], tz0), min(b[2], tx1), min(b[3], tz1)]
        if cb[0] < cb[2] and cb[1] < cb[3]:
            rows.append(dict(r, id='se.lake.%d.%d.%d' % (i, j, len(rows)), box=[round(v, 1) for v in cb],
                             x=round((cb[0] + cb[2]) * 0.5, 1), z=round((cb[1] + cb[3]) * 0.5, 1)))
    rivers = []
    for q, r in enumerate(D.rivers):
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
        # one record a contiguous run (a river may leave the tile and come back)
        runs = np.split(idx, np.nonzero(np.diff(idx) > 1)[0] + 1)
        for run in runs:
            if run.size >= 2:
                rivers.append({'name': r['name'], 'pts': [[float(p[k, 0]), float(p[k, 1]), float(p[k, 2])] for k in run]})
    rec = {'i': i, 'j': j, 'min': float(Ht.min()), 'max': float(Ht.max()), 'wet_cells': int(D.wet[a:a + n, a:a + n].sum()),
           'lakes': rows, 'rivers': rivers, 's': round(time.time() - t0, 1)}
    json.dump(rec, open(os.path.join(WORK, 'tile_%d_%d.json' % (i, j)), 'w', encoding='utf-8'))
    return rec


# ---------------------------------------------------------------------------------------------- the wide layer and index
def wide_layer(W, tr):
    i0, i1, j0, j1 = tr
    tb = (i0 * TILE, j0 * TILE, (i1 + 1) * TILE, (j1 + 1) * TILE)
    wb = (math.floor((tb[0] - WIDE_MARGIN) / WCCELL) * WCCELL, math.floor((tb[1] - WIDE_MARGIN) / WCCELL) * WCCELL,
          math.ceil((tb[2] + WIDE_MARGIN) / WCCELL) * WCCELL, math.ceil((tb[3] + WIDE_MARGIN) / WCCELL) * WCCELL)
    Wd = SEWorld(K, WCELL, wb)
    sw = np.arange(wb[0], wb[2] + WCELL * 0.5, WCELL)
    tw = np.arange(wb[1], wb[3] + WCELL * 0.5, WCELL)
    SW, TW_ = np.meshgrid(sw, tw)
    cell0 = BS.CELL
    BS.CELL = WCELL
    try:
        HWr = BS.drawn_real_h(Wd, SW, TW_)
    finally:
        BS.CELL = cell0
    xw, zw, _ = Wd.u_to_x(SW, TW_)
    HW = Wd.v(HWr, xw.reshape(SW.shape), zw.reshape(SW.shape))
    # the tiles' own heights where they are (bilinear on their 16 m cells)
    n = int(round(TILE / TCELL)) + 1
    for (i, j) in tiles_on_disk():
        q = np.frombuffer(zlib.decompress(open(os.path.join(OUT, 'tiles', 't_%d_%d_h.z' % (i, j)), 'rb').read()), '<u2')
        Ht = q.reshape(n, n).astype(np.float64) / 65535.0 * (XG.H_HI - XG.H_LO) + XG.H_LO
        m = (SW >= i * TILE) & (SW <= (i + 1) * TILE) & (TW_ >= j * TILE) & (TW_ <= (j + 1) * TILE)
        if m.any():
            HW[m] = BD.sample_grid(Ht, i * TILE, j * TILE, TCELL, SW[m], TW_[m])
    sc = np.arange(wb[0], wb[2] + WCCELL * 0.5, WCCELL)
    tc = np.arange(wb[1], wb[3] + WCCELL * 0.5, WCCELL)
    SCW, TCW = np.meshgrid(sc, tc)
    x, z, _ = Wd.u_to_x(SCW, TCW)
    CW = real_clim(x, z).reshape(SCW.shape + (10,))
    XG.q16(HW).tofile(os.path.join(OUT, 'wide_h.u16'))
    CW.tofile(os.path.join(OUT, 'wide_clim.bin'))
    return {'h': {'n': [len(sw), len(tw)], 'cell': WCELL}, 'c': {'n': [len(sc), len(tc)], 'cell': WCCELL},
            'box': [float(v) for v in wb], 'min': float(HW.min()), 'max': float(HW.max())}


STITCH_CELLS = 48                      # how far in (16 m cells, 768 m) a seam's difference is feathered


def _write_h(i, j, H):
    with open(os.path.join(OUT, 'tiles', 't_%d_%d_h.z' % (i, j)), 'wb') as f:
        f.write(zlib.compress(np.ascontiguousarray(XG.q16(H)).tobytes(), 6))


def stitch():
    """THE SEAMS: each tile is baked from its own block (the tile and a 1,536 m margin), and a lake whose basin leaves the block
    can be filled or drained differently on either side (one seam of 49 in the first bake, 37 m where a lake bed was cut on
    one side only). Each seam is made one ground: both edges to their mean, the difference feathered into each tile over
    STITCH_CELLS (smoothstep). East seams first, then south; a corner is touched by both. Idempotent: met seams are left."""
    have = set(tiles_on_disk())
    w = 1.0 - np.linspace(0.0, 1.0, STITCH_CELLS + 1)
    w = w * w * (3.0 - 2.0 * w)
    fixed = 0
    for di, dj in ((1, 0), (0, 1)):
        for (i, j) in sorted(have):
            if (i + di, j + dj) not in have:
                continue
            A = tile_h(i, j)
            B = tile_h(i + di, j + dj)
            ea = A[:, -1] if di else A[-1, :]
            eb = B[:, 0] if di else B[0, :]
            d = eb - ea
            if np.abs(d).max() < 0.5:
                continue
            for k in range(STITCH_CELLS + 1):
                if di:
                    A[:, -1 - k] += 0.5 * d * w[k]
                    B[:, k] -= 0.5 * d * w[k]
                else:
                    A[-1 - k, :] += 0.5 * d * w[k]
                    B[k, :] -= 0.5 * d * w[k]
            _write_h(i, j, A)
            _write_h(i + di, j + dj, B)
            fixed += 1
            print('  seam %d,%d %s stitched: %.1f m at most, %d cells over 1 m' % (i, j, 'E' if di else 'S', float(np.abs(d).max()),
                  int((np.abs(d) > 1.0).sum())), flush=True)
    return fixed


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


def stations(W):
    """the stations' pins (stations.json, scale-model px) as drawn points with their drawn ground"""
    S = json.load(open(STATIONS_JSON, encoding='utf-8'))
    out = {}
    for sid, s in S['stations'].items():
        x, z = px_to_real(s['px'][0], s['px'][1])
        d = W.forward(np.array([x]), np.array([z]))
        out[sid] = dict(s, x=round(float(d[0, 0]), 1), z=round(float(d[1, 0]), 1),
                        drawn=[round(float(d[0, 0]), 1), round(float(d[1, 0]), 1)])
    return out


def write_index(W, tr):
    P = polygons()
    done = tiles_on_disk()
    lakes, rivers = [], []
    for (i, j) in done:
        p = os.path.join(WORK, 'tile_%d_%d.json' % (i, j))
        if os.path.exists(p):
            r = json.load(open(p, encoding='utf-8'))
            lakes += r['lakes']
            for q, rv in enumerate(r['rivers']):
                rivers.append(dict(rv, id='se.river.%d.%d.%d' % (i, j, q)))
    # a lake row over dry ground at its centre draws no water (the block-edge filling, stitch()): dropped, and counted
    dry = 0
    kept = []
    for L_ in lakes:
        b = L_['box']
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
    lakes = kept
    wide = wide_layer(W, tr)
    regions = {}
    for key, poly in P.items():
        a, b = outline(W, poly, n=6)
        regions[key] = {'name': (REGIONS.get(key) or NEIGHBOURS.get(key)), 'px': poly, 'own': key in REGIONS,
                        'drawn': [[round(float(u), 1), round(float(v), 1)] for u, v in zip(a, b)]}
    i0, i1, j0, j1 = tr
    index = {'format': 'krator-ehighlands-ground', 'version': 1, 'region': 'se-basins-drawn',
             'from': 'openworld/se-basins/tools/bake_se_drawn.py',
             'frame': 'drawn metres east (x) and south (z) of scale-model px %g,%g (world_map: Erehwon drawn where it is); '
                      'y metres above sea level, drawn by height version c about Lake Erehwon' % XG.ORIGIN_PX,
             'world': {'k': K, 'lens': BS.ADOPTED_LENS, 'held': [], 'anchor': 'Erehwon'},
             'origin_px': list(XG.ORIGIN_PX), 'm_per_px': XG.M, 'h_range': [XG.H_LO, XG.H_HI],
             'tile': {'size': TILE, 'cell': TCELL, 'n': int(round(TILE / TCELL)) + 1, 'clim_cell': CCELL,
                      'clim_n': int(round(TILE / CCELL)) + 1, 'i': [i0, i1], 'j': [j0, j1],
                      'list': [[i, j] for i, j in done], 'terraces': False},
             'trails': [], 'wide': wide, 'litho_palette': PALETTE,
             'layers': {'dir': 'res://data/ground_layers/se-basins/',
                        # the shader's four slots by the set's layer names (ground_layer_sets/se-basins.json): the floors'
                        # loess, the desert pavement in the macro field's patches (the slot is called sand), the flood
                        # basalt on the rock faces, the alpine fellfield on the scree slopes
                        'slots': {'valley_floor': 'tex_base', 'desert_pavement': 'tex_sand', 'flood_basalt': 'tex_rock',
                                  'alpine': 'tex_scree'}},
             'seed': XG.SEED, 'lakes': lakes,
             'streams_lines': [{'id': r['id'], 'name': r['name'], 'w': BD.RIVER_W, 'km2': 1000.0, 'river': True,
                                'pts': [[p[0], p[1]] for p in r['pts']]} for r in rivers],
             'rivers': [{'id': r['id'], 'name': r['name'], 'w': BD.RIVER_W, 'pts': [[p[0], p[1]] for p in r['pts']],
                         'bed': [p[2] for p in r['pts']]} for r in rivers],
             'streams': {'km2': XG.GB.STREAM_KM2}, 'sites': [], 'towns': {},
             'cascades': [],
             'climate': {'rain_mm': 420.0, 'tm': 9.0, 'lapse_c_per_km': 6.5},
             'se': {'regions': regions, 'stations': stations(W),
                    'drawn_lapse_c_per_km': 6.5 * math.sqrt(K), 'k': K, 'base_m': BC.BASE,
                    'height_version': {'base': BC.BASE, 'k': K, 'note': 'drawn = base + (real - base) / sqrt(k)'}}}
    json.dump(index, open(os.path.join(OUT, 'index.json'), 'w', encoding='utf-8'), ensure_ascii=False)
    print('wrote godot/data/se-basins-drawn: %d tiles, wide %d x %d, %d lake rows, %d river runs' % (
        len(done), wide['h']['n'][0], wide['h']['n'][1], len(lakes), len(rivers)), flush=True)


# ---------------------------------------------------------------------------------------------------------- the checks
def tile_h(i, j):
    p = os.path.join(OUT, 'tiles', 't_%d_%d_h.z' % (i, j))
    if not os.path.exists(p):
        return None
    n = int(round(TILE / TCELL)) + 1
    q = np.frombuffer(zlib.decompress(open(p, 'rb').read()), '<u2').reshape(n, n)
    return q.astype(np.float64) / 65535.0 * (XG.H_HI - XG.H_LO) + XG.H_LO


def check():
    W = BC.world(K)
    P = polygons()
    tr = tile_range(W, P)
    good = True
    idx = json.load(open(os.path.join(OUT, 'index.json'), encoding='utf-8'))
    want = [(i, j) for j in range(tr[2], tr[3] + 1) for i in range(tr[0], tr[1] + 1)]
    have = {tuple(t) for t in idx['tile']['list']}
    good &= report(set(want) <= have, 'every tile of the four regions baked', '%d of %d' % (len(have & set(want)), len(want)))
    # the seams: a tile's last column is its east neighbour's first (one ground on both sides)
    worst = 0.0
    for (i, j) in sorted(have):
        A = tile_h(i, j)
        if (i + 1, j) in have:
            worst = max(worst, float(np.abs(A[:, -1] - tile_h(i + 1, j)[:, 0]).max()))
        if (i, j + 1) in have:
            worst = max(worst, float(np.abs(A[-1, :] - tile_h(i, j + 1)[0, :]).max()))
    good &= report(worst < 1.0, 'the tiles meet at their seams', 'worst step %.2f m' % worst)
    # its negative: two different tiles' edges do differ (the check reads real data)
    if len(have) >= 2:
        t = sorted(have)
        d = float(np.abs(tile_h(*t[0])[:, -1] - tile_h(*t[-1])[:, 0]).max())
        good &= report(d > 1.0, 'negative: unrelated edges differ', '%.1f m' % d)
    # the frame: the drawn world's own map puts Erehwon where it really is
    er = W.forward(np.array([(841.0 - 960.0) * 2000.0]), np.array([(1507.9 - 1540.0) * 2000.0]))
    good &= report(abs(er[0, 0] + 238000.0) < 1.0 and abs(er[1, 0] + 64200.0) < 1.0, 'the frame is Greater Xanadu\'s drawn frame',
                   'Erehwon drawn at %.1f, %.1f' % (er[0, 0], er[1, 0]))
    # the stations stand on baked ground, on land (or at a shore), within the drawn range their real heights give
    for sid, s in idx['se']['stations'].items():
        i, j = int(math.floor(s['x'] / TILE)), int(math.floor(s['z'] / TILE))
        A = tile_h(i, j)
        if A is None:
            good &= report(False, 'station %s on a baked tile' % sid)
            continue
        hg = float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([s['x']]), np.array([s['z']]))[0])
        real = float(s['ground_m'])
        drawn = BC.BASE + (real - BC.BASE) / math.sqrt(K)
        good &= report(abs(hg - drawn) < 120.0, 'station %s on its ground' % sid, 'baked %.0f m, its real %.0f m draws %.0f m' % (hg, real, drawn))
    # the lakes: each row's level over its bed
    bad = 0
    for L_ in idx['lakes']:
        b = L_['box']
        i, j = int(math.floor((b[0] + b[2]) * 0.5 / TILE)), int(math.floor((b[1] + b[3]) * 0.5 / TILE))
        A = tile_h(i, j)
        if A is None:
            continue
        hc = float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
        bad += int(hc > L_['level'] + 2.0)
    good &= report(bad <= max(2, len(idx['lakes']) // 50), 'the lakes stand over their beds', '%d of %d rows over dry ground at their centre' % (bad, len(idx['lakes'])))
    return 0 if good else 1


def main(argv):
    if '--check' in argv:
        return check()
    W = BC.world(K)
    P = polygons()
    tr = tile_range(W, P)
    i0, i1, j0, j1 = tr
    print('the SE regions drawn: tiles i %d..%d, j %d..%d (%d)' % (i0, i1, j0, j1, (i1 - i0 + 1) * (j1 - j0 + 1)), flush=True)
    os.makedirs(WORK, exist_ok=True)
    T0 = time.time()
    real_grid()
    clim_grid()
    model_water()
    print('  the real grid, the climate and the water ready (%.0f s)' % (time.time() - T0), flush=True)
    if '--index-only' not in argv:
        todo = [(i, j) for j in range(j0, j1 + 1) for i in range(i0, i1 + 1)]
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
    write_index(W, tr)
    print('done in %.0f s' % (time.time() - T0), flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
