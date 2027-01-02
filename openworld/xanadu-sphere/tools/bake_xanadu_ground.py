#!/usr/bin/env python3
"""The Xanadu sphere's ground at settlement grade (milestone X1, step 2; sub-session 01). D10: the Eastern Highlands' native
ring lineage (biomes/ehighlands/tools/bake_region_ground.py's tile format, read by godot/krator/xa_region_ground.gd), with
Erehwon's station bake blended in as that town's own ground.

    python openworld/xanadu-sphere/tools/bake_xanadu_ground.py [--box=lake] [--workers=5]   # the wide layer, the box's flood, its tiles
    python openworld/xanadu-sphere/tools/bake_xanadu_ground.py --wide-only
    python openworld/xanadu-sphere/tools/bake_xanadu_ground.py --tiles=a:b                 # a slice of the box's tile list
    python openworld/xanadu-sphere/tools/bake_xanadu_ground.py --check [--box=lake]          # the checks on what is on disk

Writes godot/data/xanadu-ground/ (generated, git-ignored, about 5 MB a tile; it resumes: a tile on disk is skipped):
  index.json, wide_h.u16, wide_clim.bin, tiles/t_I_J_{h,c,w}.z   as the Eastern Highlands' (bake_region_ground.py's docstring)
  hydro_<box>.npz / .json                                          a box's flood: the streams' cut and wet field, its lagunas
The frame is the sphere's: metres east (x) and south (z) of scale-model px 960,1540 (godot/data/xanadu-sphere/meta.json and
towns.json use it too). Keep workers at 5 or fewer (this machine ran out of memory with more beside other agents).

THE LAND (one function everywhere, so the tiles, the wide layer and Erehwon's own bake agree):
  1. the base: the scale model (bicubic), overlaid by the regional rasters where they are cut (xanadu-oidong-highrift at 1 km,
     xanadu-north-shore and xanadu-lake-shore at 500 m, each eased in over its edge): the re-cuts of 2026-12-03 carry edits
     46-48 (Mount Abora);
  2. the relief the rasters cannot hold: the station's volcanic wrinkle (lava lobes and ash swales) on land, and ridges and
     gullies scaled by the base's own slope (steep ground gets 3.2 km, 1.1 km and 380 m ridged noise, the plains almost none),
     zero-mean so the model's heights hold on average;
  3. round Erehwon (within 60 km, eased out by 80 km) the station's own land, settlements/xanadu/tools/bake_erehwon_station.py
     ErehwonGround.raw (its cones, its wrinkle and the city's sculpted ground), so the city's bake blends in without a step;
  4. the model's rivers (tools/scale-model/model/data/rivers.json) carved in on beds that never rise downstream, their banks
     eased; the flood's own becks cut as the Eastern Highlands' are (1.4 x their strength);
  5. the water: the model's lakes (Erehwon's at -520 m, the Lower Lake, Opal's) as rows of level boxes, each box's priority
     flood seeded at them (so the caldera lake takes its becks and is never filled to its rim), its closed hollows the lagunas.
"""
import heapq, importlib.util, json, math, os, sys, time, zlib
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-ground')
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))

ORIGIN_PX = (960.0, 1540.0)          # the sphere's frame (godot/data/xanadu-sphere/meta.json origin_px)
M = 2000.0
TILE, TCELL, CCELL, HCELL, WCELL, WCCELL = 16000.0, 16.0, 32.0, 64.0, 128.0, 256.0
MARGIN = 8000.0
H_LO, H_HI = -3000.0, 9000.0         # the uint16 height range (the Rift floor near -2,300 m, the peaks of the Twins to 7,100)
WIDE_H = (-3000.0, 18000.0)          # the wide layer's own range (wide.json h_range): the model's north-west massif reaches
                                     # 17,715 m, and at H_HI it drew flat-topped (2026-12-06); 0.32 m a step at 128 m cells
WIDE_PX = (750, 1365, 1150, 1705)    # the wide layer's box on the model: D1's full-depth union and its rim
ER_PX = (841.0, 1507.9)              # Erehwon's seat (the station's frame)
ER_R = (60000.0, 80000.0)            # the station's land inside the first, eased out by the second (Chebyshev, metres)
SEED = 20261204
# THE BOXES (tile ranges in the sphere's frame; each its own flood). `lake`: the caldera of Erehwon, the lake towns, Phēr and
# Thalaba's shore, the march forts, Theodiga's terraces (px 792-896 x 1460-1564: the `xanadu` route's four stops)
BOXES = {'lake': {'i': (-21, -9), 'j': (-10, 1)},
         'vale': {'i': (-8, 2), 'j': (-10, 6)},            # Bhēl, the Cataracts, Qiblai, the Lower Lake, Gihon, Kirstabal
         'opal': {'i': (2, 13), 'j': (4, 11)},             # Strongbow's scarp, Lāitwāl, Rēnbō-Phāl, the Opal valley
         'north': {'i': (-20, -5), 'j': (-22, -11)},       # Godshearth, Thalaba's valley, the Twins' road
         'twins': {'i': (-4, 9), 'j': (-16, -3)}}          # the Twins and the rim toward the Catch
for _a in sys.argv:
    if _a.startswith('--box='):
        os.environ['XA_BOX'] = _a.split('=', 1)[1]
BOX = os.environ.get('XA_BOX', 'lake')
PALETTE = [[0.26, 0.105, 0.098, 0.100, 'dark andesite'], [0.46, 0.300, 0.265, 0.235, 'weathered tuff and ash'],
           [0.66, 0.430, 0.395, 0.340, 'pale pumice tuff'], [0.84, 0.330, 0.150, 0.100, 'red scoria'],
           [1.01, 0.500, 0.455, 0.390, 'lake sand and pumice']]
LAPSE = 0.0065
# each box's own model lake, for --check: (name, level)
BOX_LAKES = {'lake': ('Lake Erehwon (the caldera)', -520.0), 'vale': ('the Lower Lake (the Rift floor)', -1685.0)}


def _load(name, rel):
    s = importlib.util.spec_from_file_location(name, os.path.join(ROOT, *rel.split('/')))
    m = importlib.util.module_from_spec(s)
    s.loader.exec_module(m)
    return m


ST = _load('erehwon_station', 'settlements/xanadu/tools/bake_erehwon_station.py')
GB, EB, V1 = ST.GB, ST.EB, ST.V1
P = GB.P


def smooth(a, b, x):
    return EB.smoothstep(a, b, x)


def vn(X, Z, s, k):
    return EB.vnoise(X / s, Z / s, SEED + k) - 0.5


def load_raster(region):
    d = os.path.join(ROOT, 'openworld', region, 'data')
    if not os.path.exists(os.path.join(d, 'region.json')):
        return None
    from PIL import Image
    r = json.load(open(os.path.join(d, 'region.json'), encoding='utf-8'))
    h = r['heights']
    a = np.array(Image.open(os.path.join(d, 'elev.png')), dtype=np.int64)
    lo, hi = float(h['lo']), float(h['hi'])
    return dict(name=region, i0=int(h['origin_cell'][0]), j0=int(h['origin_cell'][1]), su=float(h['su']), sv=float(h['sv']),
                gw=int(h['grid'][0]), gh=int(h['grid'][1]),
                elev=((a[:, :, 0] * 256 + a[:, :, 1]) / 65535.0) * (hi - lo) + lo)


def sample_raster(ras, px, py, base):
    """the raster bilinear, eased into `base` over its outer 4 cells (as bake_erewhon_ground.sample_edit7)"""
    gx = px * ras['su'] - ras['i0']
    gy = py * ras['sv'] - ras['j0']
    ix = np.clip(np.floor(gx).astype(np.int64), 0, ras['gw'] - 2)
    iy = np.clip(np.floor(gy).astype(np.int64), 0, ras['gh'] - 2)
    tx = np.clip(gx - ix, 0, 1)
    ty = np.clip(gy - iy, 0, 1)
    E = ras['elev']
    e = (E[iy, ix] * (1 - tx) + E[iy, ix + 1] * tx) * (1 - ty) + (E[iy + 1, ix] * (1 - tx) + E[iy + 1, ix + 1] * tx) * ty
    w = smooth(-0.5, 4.0, gx) * (1 - smooth(ras['gw'] - 5.0, ras['gw'] - 0.5, gx)) * smooth(-0.5, 4.0, gy) * (1 - smooth(ras['gh'] - 5.0, ras['gh'] - 0.5, gy))
    return base + (e - base) * w


class Land:
    """the sphere's land: the base, the relief, Erehwon's station round its seat (metres, the sphere's frame)"""

    def __init__(self):
        D = P.load()
        self.E, self.W = P.heights(D)
        self.whas, self.wlev = P.water_levels(D)
        self.RAIN = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
        self.TM = P.raster(D, 'tm', 'L').astype(float) - 90.0
        self.rasters = [r for r in (load_raster('xanadu-oidong-highrift'), load_raster('xanadu-north-shore'),
                                    load_raster('xanadu-lake-shore')) if r is not None]
        self.er = ST.ErehwonGround()
        self.er_off = ((ER_PX[0] - ORIGIN_PX[0]) * M, (ER_PX[1] - ORIGIN_PX[1]) * M)

    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [ORIGIN_PX[1] + Z / M, ORIGIN_PX[0] + X / M], order=1, mode='nearest')

    def base(self, X, Z):
        px, py = ORIGIN_PX[0] + X / M, ORIGIN_PX[1] + Z / M
        h = EB.bicubic(self.E, np.clip(px, 2, self.E.shape[1] - 3), np.clip(py, 2, self.E.shape[0] - 3))
        for r in self.rasters:
            h = sample_raster(r, px, py, h)
        return h

    def relief(self, X, Z, b):
        """the volcanic wrinkle on land, and ridges scaled by the base's slope (zero-mean)"""
        d = 250.0
        sx = (self.base(X + d, Z) - self.base(X - d, Z)) / (2 * d)
        sz = (self.base(X, Z + d) - self.base(X, Z - d)) / (2 * d)
        slope = np.hypot(sx, sz)
        amp = np.clip((slope - 0.03) / 0.35, 0.0, 1.0)
        ridge = 0.0
        for s, a, k in ((3200.0, 150.0, 31), (1100.0, 60.0, 32), (380.0, 18.0, 33)):
            ridge = ridge + a * ((1.0 - np.abs(2.0 * (vn(X, Z, s, k) + 0.5) - 1.0)) - 0.5)
        wr = ST.ErehwonGround.relief(self.er, X, Z)
        land = smooth(-4.0, 30.0, b - self.water_level(X, Z))
        return (wr + ridge * amp) * land

    def water_level(self, X, Z):
        """the model's water level near (x, z): its own where it has water, else -1e4 (no lake)"""
        if not hasattr(self, '_lvd'):
            self._lvd = ndimage.grey_dilation(np.nan_to_num(self.wlev, nan=-1e4), size=3)
        return ndimage.map_coordinates(self._lvd,[ORIGIN_PX[1] + Z / M, ORIGIN_PX[0] + X / M], order=0, mode='nearest')

    def raw(self, X, Z):
        X = np.asarray(X, float)
        Z = np.asarray(Z, float)
        b = self.base(X, Z)
        h = b + self.relief(X, Z, b)
        ex, ez = X - self.er_off[0], Z - self.er_off[1]
        cheb = np.maximum(np.abs(ex), np.abs(ez))
        w = 1.0 - smooth(ER_R[0], ER_R[1], cheb)
        if np.any(w > 0):
            sel = w > 0
            h = h.copy()
            h[sel] = h[sel] * (1 - w[sel]) + self.er.raw(ex[sel], ez[sel]) * w[sel]
        return h

    def litho(self, X, Z, H, slope):
        lvl = self.water_level(X, Z)
        u = 0.36 + 0.10 * vn(X, Z, 900.0, 21)
        u = np.where((H - lvl) < 14.0, 0.92, u)
        u = np.where((slope > 0.55) & (u < 0.9), 0.14 + 0.08 * vn(X, Z, 500.0, 22), u)
        u = np.where((H > 3200.0) & (slope > 0.25) & (u < 0.9), 0.76, u)
        u = np.where((H - lvl > 60.0) & (slope < 0.35) & (vn(X, Z, 2600.0, 23) > 0.18) & (u < 0.9), 0.58, u)
        return np.clip(u, 0, 1)

    def climate(self, X, Z, H):
        rain = self.model(self.RAIN, X, Z)
        tm = self.model(self.TM, X, Z) + LAPSE * (self.model(self.E, X, Z) - H)
        return rain, tm


_W = {}


def land():
    if 'L' not in _W:
        _W['L'] = Land()
    return _W['L']


def chunked(f, X, Z, n=40000):
    out = np.empty(X.shape)
    Xf, Zf, Of = X.reshape(-1), Z.reshape(-1), out.reshape(-1)
    for s in range(0, Xf.size, n):
        Of[s:s + n] = f(Xf[s:s + n], Zf[s:s + n])
    return out


def q16(H, rng=(H_LO, H_HI)):
    return np.clip(np.round((H - rng[0]) / (rng[1] - rng[0]) * 65535.0), 0, 65535).astype('<u2')


def clim_bytes(L, X, Z, H, blur):
    rain, tm = L.climate(X, Z, H)
    gz, gx = np.gradient(H, X[0, 1] - X[0, 0] if X.shape[1] > 1 else 1.0)
    slope = np.hypot(gx, gz)
    c = np.zeros(H.shape + (10,), np.uint8)
    c[..., 0] = np.clip(np.round(rain / 16.0), 0, 255)
    c[..., 1] = np.clip(np.round((tm + 40.0) * 4.0), 0, 255)
    lu = L.litho(X, Z, H, slope)
    c[..., 2] = np.clip(np.round(lu * 255.0), 0, 255)
    rgb = np.zeros(H.shape + (3,))
    lo = 0.0
    for e in PALETTE:
        m_ = (lu >= lo) & (lu < e[0])
        rgb[m_] = e[1:4]
        lo = e[0]
    for q in range(3):
        c[..., 7 + q] = np.clip(np.round(ndimage.gaussian_filter(rgb[..., q], blur, mode='nearest') * 255.0), 0, 255)
    return c


# ---------------------------------------------------------------------------------------------------------------- the rivers
def rivers_in(box_m):
    """the model's rivers through a box (metres): [{id, name, w, pts [[x, z]...]}] in the sphere's frame"""
    rv = json.load(open(os.path.join(ROOT, 'tools', 'scale-model', 'model', 'data', 'rivers.json'), encoding='utf-8'))
    out = []
    x0, z0, x1, z1 = box_m
    for r in rv:
        pts = json.loads(r['px']) if isinstance(r['px'], str) else r['px']
        P2 = [((p[0] - ORIGIN_PX[0]) * M, (p[1] - ORIGIN_PX[1]) * M) for p in pts]
        if not any(x0 <= x <= x1 and z0 <= z <= z1 for x, z in P2):
            continue
        w = float(r.get('width_m') or 20.0)
        out.append({'id': r['id'], 'name': r.get('name', r['id']), 'w': max(8.0, min(w, 400.0)),
                    'depth': float(r.get('depth_m') or 2.0), 'pts': P2})
    return out


def river_beds(L, rivers, step=64.0):
    """each river resampled every `step` m, its bed the running minimum of the raw ground downstream, less its depth"""
    beds = []
    for r in rivers:
        pts = np.array(r['pts'], float)
        seg = np.hypot(*np.diff(pts, axis=0).T)
        s = np.concatenate([[0.0], np.cumsum(seg)])
        if s[-1] < step * 2:
            continue
        ss = np.arange(0.0, s[-1], step)
        xs = np.interp(ss, s, pts[:, 0])
        zs = np.interp(ss, s, pts[:, 1])
        h = chunked(L.raw, xs.reshape(1, -1), zs.reshape(1, -1)).reshape(-1)
        bed = np.minimum.accumulate(h) - r['depth']
        beds.append({'id': r['id'], 'name': r['name'], 'w': r['w'], 'x': xs, 'z': zs, 'bed': bed})
    return beds


def carve_rivers(H, X0, Z0, cell, beds, bank=60.0):
    """the river beds pressed into a grid (corner X0, Z0): inside half the width the bed, eased up to the ground over `bank`"""
    nz, nx = H.shape
    best = np.full(H.shape, np.inf)
    for b in beds:
        half = b['w'] * 0.5 + bank
        m = (b['x'] > X0 - half - cell) & (b['x'] < X0 + nx * cell + half + cell) & (b['z'] > Z0 - half - cell) & (b['z'] < Z0 + nz * cell + half + cell)
        if not m.any():
            continue
        # dense points along the in-box part (every cell / 2)
        idx = np.nonzero(m)[0]
        a, e = max(0, idx[0] - 1), min(len(b['x']) - 1, idx[-1] + 1)
        xs, zs, bd = b['x'][a:e + 1], b['z'][a:e + 1], b['bed'][a:e + 1]
        seg = np.hypot(np.diff(xs), np.diff(zs))
        s = np.concatenate([[0.0], np.cumsum(seg)])
        ss = np.arange(0.0, s[-1] + 1e-6, cell * 0.5)
        px, pz, pb = np.interp(ss, s, xs), np.interp(ss, s, zs), np.interp(ss, s, bd)
        r = int(math.ceil(half / cell)) + 1
        offs = np.arange(-r, r + 1)
        for x, z, hb in zip(px, pz, pb):
            ci, cj = int(round((x - X0) / cell)), int(round((z - Z0) / cell))
            i0, i1 = max(0, ci - r), min(nx, ci + r + 1)
            j0, j1 = max(0, cj - r), min(nz, cj + r + 1)
            if i0 >= i1 or j0 >= j1:
                continue
            gx = X0 + np.arange(i0, i1) * cell - x
            gz = Z0 + np.arange(j0, j1) * cell - z
            d = np.hypot(gx[None, :], gz[:, None])
            t = np.clip((d - b['w'] * 0.5) / bank, 0.0, 1.0)
            prof = np.where(d <= b['w'] * 0.5, hb, hb + (t * t * (3 - 2 * t)) * np.maximum(0.0, H[j0:j1, i0:i1] - hb) + (d > half) * 1e6)
            sub = best[j0:j1, i0:i1]
            np.minimum(sub, prof, out=sub)
    return np.minimum(H, best)


# --------------------------------------------------------------------------------------------------------------- the flood
def _rows(args):
    x0, z0, nx, cell, rows = args
    L = land()
    a = x0 + np.arange(nx) * cell
    X, Z = np.meshgrid(a, z0 + np.array(rows) * cell)
    return rows, chunked(L.raw, X, Z), L.model(L.RAIN, X, Z), L.water_level(X, Z)


def flood(H, seed):
    """the priority flood (D8) seeded at `seed`: the filled surface"""
    nz, nx = H.shape
    F = H.copy()
    done = np.zeros(H.shape, bool)
    pq = [(F[j, i], int(j), int(i)) for j, i in zip(*np.nonzero(seed))]
    done[seed] = True
    heapq.heapify(pq)
    nb = ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1))
    push, pop = heapq.heappush, heapq.heappop
    while pq:
        h, j, i = pop(pq)
        for dj, di in nb:
            jj, ii = j + dj, i + di
            if 0 <= jj < nz and 0 <= ii < nx and not done[jj, ii]:
                done[jj, ii] = True
                v = F[jj, ii]
                if v < h + 1e-3:
                    v = h + 1e-3
                    F[jj, ii] = v
                push(pq, (v, jj, ii))
    return F


def edge_seed(shape):
    s = np.zeros(shape, bool)
    s[0, :] = s[-1, :] = s[:, 0] = s[:, -1] = True
    return s


def hydrology(pool, box, cell=HCELL, rows=32):
    x0, z0, x1, z1 = box
    nx = int(round((x1 - x0) / cell)) + 1
    nz = int(round((z1 - z0) / cell)) + 1
    H = np.zeros((nz, nx))
    RAIN = np.zeros((nz, nx))
    LV = np.zeros((nz, nx))
    jobs = [(x0, z0, nx, cell, list(range(s, min(nz, s + rows)))) for s in range(0, nz, rows)]
    for rr, h, r, lv in pool.imap_unordered(_rows, jobs):
        H[rr[0]:rr[-1] + 1] = h
        RAIN[rr[0]:rr[-1] + 1] = r
        LV[rr[0]:rr[-1] + 1] = lv
    t0 = time.time()
    lake = H < LV - 0.5                # the model's lakes: their own water at their own level
    F = flood(H, edge_seed(H.shape) | lake)
    print('  flood %.0f s' % (time.time() - t0), flush=True)
    nb = ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1))
    best = np.zeros(H.shape)
    rj = np.arange(nz)[:, None].repeat(nx, 1)
    ri = np.arange(nx)[None, :].repeat(nz, 0)
    to_j, to_i = rj.copy(), ri.copy()
    Fp = np.pad(F, 1, constant_values=np.inf)
    for dj, di in nb:
        s = (F - Fp[1 + dj:1 + dj + nz, 1 + di:1 + di + nx]) / (math.hypot(dj, di) * cell)
        m = s > best
        best[m] = s[m]
        to_j[m] = rj[m] + dj
        to_i[m] = ri[m] + di
    tgt = (to_j * nx + to_i).ravel().tolist()
    A = [cell * cell / 1e6] * (nz * nx)
    for k in np.argsort(-F, axis=None).tolist():
        t = tgt[k]
        if t != k:
            A[t] += A[k]
    Lg = np.log10(np.array(A).reshape(H.shape))
    lim = math.log10(GB.STREAM_KM2)
    st = EB.smoothstep(lim - 0.3, lim + 1.0, Lg) * ~lake
    dep = st * (1.0 + 0.6 * np.clip(Lg - lim, 0, 2.3))
    lab, _ = ndimage.label(((F - H) > 0.3) & ~lake)
    level = np.full(H.shape, -1e9)
    lagunas = []
    for k, sl in enumerate(ndimage.find_objects(lab), start=1):
        if sl is None:
            continue
        m = lab[sl] == k
        if m.sum() < 15:
            continue
        Hs, Fs = H[sl], F[sl]
        floor_, spill = float(Hs[m].min()), float(Fs[m].max())
        lv = min(spill, floor_ + 3.0 + 9.0 * float(np.clip((RAIN[sl][m].mean() - 400.0) / 1500.0, 0, 1)))
        wm = m & (Hs < lv)
        if wm.sum() < 12:
            continue
        level[sl][m] = lv
        jj, ii = np.nonzero(wm)
        xs, zs = x0 + (ii + sl[1].start) * cell, z0 + (jj + sl[0].start) * cell
        lagunas.append({'id': 'xa.%s.laguna.%d' % (BOX, len(lagunas)), 'level': round(lv, 2), 'depth': round(lv - floor_, 1),
                        'x': round(float(xs.mean()), 1), 'z': round(float(zs.mean()), 1),
                        'box': [round(float(xs.min()) - 128, 1), round(float(zs.min()) - 128, 1), round(float(xs.max()) + 128, 1), round(float(zs.max()) + 128, 1)],
                        'km2': round(float(wm.sum()) * cell * cell / 1e6, 3)})
    EHR = _W.get('EHR')
    if EHR is None:
        # (its module reads --box= from argv and EH_BOX at import: give it its own default while it loads)
        argv, env = sys.argv, os.environ.get('EH_BOX')
        sys.argv, os.environ['EH_BOX'] = [argv[0]], 'guari'
        try:
            EHR = _load('eh_region', 'biomes/ehighlands/tools/bake_region_ground.py')
        finally:
            sys.argv = argv
            if env is None:
                os.environ.pop('EH_BOX', None)
            else:
                os.environ['EH_BOX'] = env
        _W['EHR'] = EHR
    water = (H < level) | lake
    shore = 1 - EB.smoothstep(0, 70, ndimage.distance_transform_edt(~water) * cell)
    st_s, dep_s = EHR.soften_lm(st), EHR.soften_lm(dep)
    wet = np.clip(np.maximum(1.6 * st_s, shore), 0, 1)
    lines = EHR.trace_streams(Lg, to_j, to_i, np.where(lake, 0.0, level), box)
    for k, s in enumerate(lines):
        s['id'] = 'xa.%s.beck.%d' % (BOX, k)
    fill = np.where(lake, 0.0, F - H)
    return dict(dep=dep_s, wet=wet, lagunas=lagunas, lines=lines, box=box, fill_max=float(fill.max()),
                fill_p999=float(np.percentile(fill, 99.9)), lake_cells=int(lake.sum()), H=H, LV=LV)


def lake_rows(H, LV, box, cell, band=2000.0):
    """the model's lakes as rows of boxes 2 km deep, each at its level (lake_at: inside a box and under its level)"""
    x0, z0 = box[0], box[1]
    lake = H < LV - 0.5
    lab, _ = ndimage.label(lake)
    rows = []
    for k, sl in enumerate(ndimage.find_objects(lab), start=1):
        if sl is None:
            continue
        m = lab[sl] == k
        if m.sum() < 30:
            continue
        lv = float(np.median(LV[sl][m]))
        jj, ii = np.nonzero(m)
        xs, zs = x0 + (ii + sl[1].start) * cell, z0 + (jj + sl[0].start) * cell
        for zb in np.arange(math.floor(zs.min() / band) * band, zs.max() + 1, band):
            sel = (zs >= zb) & (zs < zb + band)
            if not sel.any():
                continue
            # the rows abut in z (the water is translucent: an overlap would draw a darker band)
            rows.append({'id': 'xa.lake.%d.%d' % (k, len(rows)), 'level': round(lv, 2), 'model_lake': True,
                         'box': [round(float(xs[sel].min()) - cell * 2, 1), round(float(zb), 1),
                                 round(float(xs[sel].max()) + cell * 2, 1), round(float(zb + band), 1)],
                         'x': round(float(xs[sel].mean()), 1), 'z': round(float(zs[sel].mean()), 1)})
    return rows


# ---------------------------------------------------------------------------------------------------------------- the tiles
def _hs(G, box, X, Z):
    return ndimage.map_coordinates(G, [(Z - box[1]) / HCELL, (X - box[0]) / HCELL], order=1, mode='nearest')


def _worker_hydro():
    if 'hy' not in _W:
        base = os.path.join(OUT, 'hydro_' + BOX)
        box = tuple(json.load(open(base + '_box.json'))['box'])
        _W['hy'] = dict(dep=np.load(base + '_dep.npy', mmap_mode='r'), wet=np.load(base + '_wet.npy', mmap_mode='r'), box=box)
        _W['beds'] = [dict(b, x=np.array(b['x']), z=np.array(b['z']), bed=np.array(b['bed']))
                      for b in json.load(open(base + '_beds.json', encoding='utf-8'))]
    return _W['hy'], _W['beds']


def _tile(args):
    ti, tj = args
    L = land()
    hy, beds = _worker_hydro()
    x0, z0 = ti * TILE, tj * TILE
    n = int(round(TILE / TCELL)) + 1
    a = np.arange(n) * TCELL
    X, Z = np.meshgrid(x0 + a, z0 + a)
    H = chunked(L.raw, X, Z) - 1.4 * _hs(hy['dep'], hy['box'], X, Z)
    H = carve_rivers(H, x0, z0, TCELL, beds)
    nc = int(round(TILE / CCELL)) + 1
    pad = 6
    ac = (np.arange(nc + 2 * pad) - pad) * CCELL
    XC, ZC = np.meshgrid(x0 + ac, z0 + ac)
    HC = chunked(L.raw, XC, ZC) - 1.4 * _hs(hy['dep'], hy['box'], XC, ZC)
    HC = carve_rivers(HC, x0 - pad * CCELL, z0 - pad * CCELL, CCELL, beds)
    C = clim_bytes(L, XC, ZC, HC, max(0.6, 60.0 / CCELL))[pad:-pad, pad:-pad]
    XW, ZW = XC[pad:-pad, pad:-pad], ZC[pad:-pad, pad:-pad]
    Wt = np.clip(_hs(hy['wet'], hy['box'], XW, ZW) * 255, 0, 255).astype(np.uint8)
    name = 't_%d_%d' % (ti, tj)
    for suf, arr in (('h', q16(H)), ('c', C), ('w', Wt)):
        with open(os.path.join(OUT, 'tiles', '%s_%s.z' % (name, suf)), 'wb') as f:
            f.write(zlib.compress(np.ascontiguousarray(arr).tobytes(), 6))
    return ti, tj, float(H.min()), float(H.max())


def _wide_rows(args):
    kind, x0, z0, nx, cell, rows = args
    L = land()
    X, Z = np.meshgrid(x0 + np.arange(nx) * cell, z0 + np.array(rows) * cell)
    H = chunked(L.raw, X, Z)
    return rows, (H if kind == 'h' else clim_bytes(L, X, Z, H, 0.6))


def wide(pool):
    x0, z0 = (WIDE_PX[0] - ORIGIN_PX[0]) * M, (WIDE_PX[1] - ORIGIN_PX[1]) * M
    x1, z1 = (WIDE_PX[2] - ORIGIN_PX[0]) * M, (WIDE_PX[3] - ORIGIN_PX[1]) * M
    out = {}
    for kind, cell in (('h', WCELL), ('c', WCCELL)):
        nx = int(round((x1 - x0) / cell)) + 1
        nz = int(round((z1 - z0) / cell)) + 1
        A = np.zeros((nz, nx)) if kind == 'h' else np.zeros((nz, nx, 10), np.uint8)
        jobs = [(kind, x0, z0, nx, cell, list(range(s, min(nz, s + 24)))) for s in range(0, nz, 24)]
        k = 0
        for rows, block in pool.imap_unordered(_wide_rows, jobs):
            A[rows[0]:rows[-1] + 1] = block
            k += 1
            if k % 20 == 0:
                print('    wide %s %d/%d' % (kind, k, len(jobs)), flush=True)
        if kind == 'h':
            A = ndimage.gaussian_filter(A, sigma=0.85, mode='nearest')
        out[kind] = (A, nx, nz, cell)
    return (x0, z0, x1, z1), out


def box_tiles(name):
    B = BOXES[name]
    return [(i, j) for j in range(B['j'][0], B['j'][1] + 1) for i in range(B['i'][0], B['i'][1] + 1)]


def site_bakes():
    """the towns' own bakes to blend in (godot/data/<dir>/ground.json): Erehwon's station; Strongbow's cataract station"""
    out = []
    for site, rel in (('erehwon', 'erehwon-vale/erehwon'), ('strongbow', 'oidong-valley/cataract')):
        p = os.path.join(ROOT, 'godot', 'data', *rel.split('/'), 'ground.json')
        if not os.path.exists(p):
            continue
        g = json.load(open(p, encoding='utf-8'))
        px = g['px']
        out.append({'site': site, 'dir': 'res://data/%s/' % rel, 'x': round((px[0] - ORIGIN_PX[0]) * M, 1),
                    'z': round((px[1] - ORIGIN_PX[1]) * M, 1), 'datum_m': g.get('datum_m'), 'near_half': g['near']['half'],
                    'mid_half': g['mid']['half'], 'blend_m': 1600.0, 'zone_r': (g.get('zone') or {}).get('r', 700.0)})
    return out


def write_index(done_override=None):
    done = list(done_override) if done_override is not None else []
    if done_override is None:
        for fn in os.listdir(os.path.join(OUT, 'tiles')):
            if fn.endswith('_w.z'):
                _, i, j, _w = fn.split('_')
                done.append((int(i), int(j)))
    done.sort(key=lambda t: (t[1], t[0]))
    lakes, lines, rivers = [], [], []
    for name in BOXES:
        hj = os.path.join(OUT, 'hydro_%s.json' % name)
        if os.path.exists(hj):
            ex = json.load(open(hj, encoding='utf-8'))
            # each box's water clipped to its own tiles (the floods' 8 km margins overlap their neighbours': a lake row or a
            # beck from both would be drawn twice, and the translucent water darker where they overlap)
            B = BOXES[name]
            tx0, tz0, tx1, tz1 = B['i'][0] * TILE, B['j'][0] * TILE, (B['i'][1] + 1) * TILE, (B['j'][1] + 1) * TILE
            inside = lambda x, z: tx0 <= x < tx1 and tz0 <= z < tz1
            for r in ex['lake_rows']:
                b = r['box']
                cb = [max(b[0], tx0), max(b[1], tz0), min(b[2], tx1), min(b[3], tz1)]
                if cb[0] < cb[2] and cb[1] < cb[3]:
                    lakes.append(dict(r, id='xa.%s.%s' % (name, r['id'][3:]), box=cb, x=round((cb[0] + cb[2]) * 0.5, 1), z=round((cb[1] + cb[3]) * 0.5, 1)))
            lakes += [g for g in ex['lagunas'] if inside(g['x'], g['z'])]
            lines += [s for s in ex['streams_lines'] if inside(*s['pts'][len(s['pts']) // 2])]
            rivers += ex['rivers']
    seen = set()
    rivers = [r for r in rivers if not (r['id'] in seen or seen.add(r['id']))]
    index = {'format': 'krator-ehighlands-ground', 'version': 1, 'region': 'xanadu-sphere',
             'from': 'openworld/xanadu-sphere/tools/bake_xanadu_ground.py',
             'frame': 'metres east (x) and south (z) of scale-model px %g,%g; y metres above sea level' % ORIGIN_PX,
             'origin_px': list(ORIGIN_PX), 'm_per_px': M, 'h_range': [H_LO, H_HI],
             'tile': {'size': TILE, 'cell': TCELL, 'n': int(round(TILE / TCELL)) + 1, 'clim_cell': CCELL, 'clim_n': int(round(TILE / CCELL)) + 1,
                      'i': [min(t[0] for t in done), max(t[0] for t in done)], 'j': [min(t[1] for t in done), max(t[1] for t in done)],
                      'list': [[i, j] for i, j in done]},
             'boxes': {k: {'i': list(v['i']), 'j': list(v['j'])} for k, v in BOXES.items()},
             'wide': json.load(open(os.path.join(OUT, 'wide.json'), encoding='utf-8')),
             'litho_palette': PALETTE, 'layers': ST.LAYERS, 'seed': SEED,
             'lakes': lakes, 'streams_lines': lines + [{'id': 'xa.river.' + r['id'], 'name': r['name'], 'w': r['w'], 'km2': 1000.0,
                                                        'river': True, 'pts': r['pts']} for r in rivers],
             'rivers': [{'id': r['id'], 'name': r['name'], 'w': r['w'], 'pts': r['pts'], 'bed': r['bed']} for r in rivers],
             'streams': {'km2': GB.STREAM_KM2},
             'sites': site_bakes(),
             'climate': {'rain_mm': 1150.0, 'tm': 20.0}}
    json.dump(index, open(os.path.join(OUT, 'index.json'), 'w', encoding='utf-8'), ensure_ascii=False)
    print('wrote godot/data/xanadu-ground: %d tiles, %d lakes and lagunas, %d becks and rivers, %d town bakes' % (
        len(done), len(lakes), len(index['streams_lines']), len(index['sites'])))


# ---------------------------------------------------------------------------------------------------------------- the checks
def tile_h(i, j):
    """a baked tile's heights (16 m, 1001 x 1001), or None"""
    p = os.path.join(OUT, 'tiles', 't_%d_%d_h.z' % (i, j))
    if not os.path.exists(p):
        return None
    q = np.frombuffer(zlib.decompress(open(p, 'rb').read()), '<u2').reshape(1001, 1001)
    return q.astype(np.float64) / 65535.0 * (H_HI - H_LO) + H_LO


def baked_h(xs, zs):
    """the baked ground at points (bilinear on the 16 m tiles); nan where no tile is baked"""
    xs, zs = np.asarray(xs, float), np.asarray(zs, float)
    out = np.full(xs.shape, np.nan)
    ti, tj = np.floor(xs / TILE).astype(int), np.floor(zs / TILE).astype(int)
    for i, j in set(zip(ti.tolist(), tj.tolist())):
        G = tile_h(i, j)
        if G is None:
            continue
        m = (ti == i) & (tj == j)
        out[m] = ndimage.map_coordinates(G, [(zs[m] - j * TILE) / TCELL, (xs[m] - i * TILE) / TCELL], order=1, mode='nearest')
    return out


def baked_crop(x0, z0, x1, z1, cell=64.0):
    """the baked ground over a box at `cell` (nan where no tile is baked)"""
    X, Z = np.meshgrid(np.arange(x0, x1, cell), np.arange(z0, z1, cell))
    return X, Z, baked_h(X.ravel(), Z.ravel()).reshape(X.shape)


def caldera_fill(H, lake, seed_lake=True):
    """the most the flood raises the caldera lake's cells (0 when the lake is its own water: seeded at it)"""
    s = edge_seed(H.shape) | (lake if seed_lake else np.zeros_like(lake))
    F = flood(H, s)
    return float((F - H)[lake].max())


def river_faults(bed, ground, tol=1.0):
    """a river's faults: where its bed rises downstream, and where the ground stands above its bed (water would pond)"""
    rises = int((np.diff(bed) > 1e-6).sum())
    g = np.asarray(ground)
    ok = ~np.isnan(g)
    above = int((g[ok] > bed[ok] + tol).sum())
    return rises, above, int(ok.sum())


def check(argv):
    """the bake's checks on what is on disk, each with a negative (a fault put in on purpose that the check must catch).
    The caldera: Lake Erehwon is its own water at -520 m (the flood is seeded at it), its bed under its water, never filled to
    the rim; the Rift drop: the Ālph falls from the caldera lake to the Lower Lake (near -1,685 m) on a bed that never rises,
    the baked ground carved down to it; every river in the baked tiles likewise; the Rift's closed hollows are not drawn as deep
    lagunas; the heights are not clipped by the uint16 range."""
    fails, passes = [0], [0]

    def ok(name, good, detail=''):
        (passes if good else fails)[0] += 1
        print(('PASS  ' if good else 'FAIL  ') + name + ('  (%s)' % detail if detail else ''), flush=True)

    hj = os.path.join(OUT, 'hydro_%s.json' % BOX)
    if not os.path.exists(hj):
        ok('the %s box is baked' % BOX, False, 'no ' + hj)
        return 1
    hy = json.load(open(hj, encoding='utf-8'))
    # 1. the box's model lake (the lake box: the caldera, Lake Erehwon; the vale: the Lower Lake on the Rift floor): its rows at its
    # level, its bed under the water in the tiles, the flood leaving it its own water
    lname, llev = BOX_LAKES.get(BOX, ('', None))
    er = [r for r in hy['lake_rows'] if llev is not None and abs(r['level'] - llev) < 1.5]
    ok('%s is a model lake at its own level (%.0f m)' % (lname, llev or 0), len(er) > 0, '%d rows' % len(er))
    if er:
        bx = [min(r['box'][0] for r in er), min(r['box'][1] for r in er), max(r['box'][2] for r in er), max(r['box'][3] for r in er)]
        X, Z, H = baked_crop(bx[0] - 6000, bx[1] - 6000, bx[2] + 6000, bx[3] + 6000)
        have = ~np.isnan(H)
        lv = float(np.median([r['level'] for r in er]))
        inrow = np.zeros(H.shape, bool)
        for r in er:
            inrow |= (X >= r['box'][0]) & (X <= r['box'][2]) & (Z >= r['box'][1]) & (Z <= r['box'][3])
        lake = have & inrow & (H < lv - 0.5)
        depth = lv - H[lake]
        ok('%s keeps its bed under its water in the tiles (not filled)' % lname, lake.sum() > 1000 and np.median(depth) > 5.0,
           '%d cells at 64 m, median depth %.1f m, deepest %.0f m' % (lake.sum(), np.median(depth) if lake.any() else -1, depth.max() if lake.any() else -1))
        # the flood over the crop (the baked box only: unbaked cells walled off at the box's top)
        Hc = np.where(have, H, H_HI)
        f_ok = caldera_fill(Hc, lake, True)
        ok('the flood seeded at %s leaves it its own water' % lname, f_ok < 0.01, 'raised %.3f m' % f_ok)
        f_neg = caldera_fill(Hc, lake, False)
        ok('negative: a flood seeded only at the edges fills %s (the check catches it)' % lname, f_neg > 0.5, 'raised up to %.1f m' % f_neg)
    # 2. the Rift drop: the Ālph from the caldera lake to the Lower Lake
    beds = {b['id']: b for b in json.load(open(os.path.join(OUT, 'hydro_%s_beds.json' % BOX), encoding='utf-8'))}
    al = beds.get('r070')
    ok('the Ālph (the Rift drop) is among the box\'s rivers', al is not None)
    if al is not None:
        bed = np.array(al['bed'])
        ok('the Ālph falls from the caldera lake (-520 m) to the Lower Lake (near -1,685 m)',
           abs(bed[0] + 520.0) < 30.0 and abs(bed[-1] + 1685.0) < 30.0 and bed[0] - bed[-1] > 1000.0,
           'bed %.0f m to %.0f m over %.0f km' % (bed[0], bed[-1], 0.064 * len(bed)))
        r, _, _ = river_faults(bed, np.full(bed.shape, np.nan))
        ok('the Ālph\'s bed never rises downstream', r == 0, '%d rises' % r)
        rn, _, _ = river_faults(bed[::-1], np.full(bed.shape, np.nan))
        ok('negative: the Ālph run upstream rises (the check catches it)', rn > 0, '%d rises' % rn)
    # 3. every river in the baked tiles: the ground carved down to its bed, so water falls all the way
    L = None
    worst = []
    for b in beds.values():
        bed = np.array(b['bed'])
        g = baked_h(b['x'], b['z'])
        rises, above, n = river_faults(bed, g)
        if n == 0:
            continue
        worst.append((b['id'], b['name'], rises, above, n))
    bad = [w for w in worst if w[2] or w[3]]
    ok('every river in the baked tiles falls all the way: bed never rising, the ground never above it (1 m)', not bad and len(worst) > 0,
       '%d rivers checked; faults %s' % (len(worst), '; '.join('%s %s: %d rises, %d of %d above' % w for w in bad[:4]) or 'none'))
    if worst:
        L = land()
        b = max(beds.values(), key=lambda b: (~np.isnan(baked_h(b['x'], b['z']))).sum())
        raw = chunked(L.raw, np.array(b['x']).reshape(1, -1), np.array(b['z']).reshape(1, -1)).reshape(-1)
        g = baked_h(b['x'], b['z'])
        raw = np.where(np.isnan(g), np.nan, raw)
        _, above, n = river_faults(np.array(b['bed']), raw)
        ok('negative: the uncarved ground along %s stands above its bed (the check catches it)' % b['name'], above > 0, '%d of %d samples above' % (above, n))
    # 4. the Rift's closed hollows: lagunas stay shallow (a level at most 12 m over the floor), not the flood's fill
    deep = max((lg['depth'] for lg in hy['lagunas']), default=0.0)
    ok('no laguna deeper than 15 m (the Rift floor\'s closed hollows are not filled to their spill)', deep <= 15.0,
       '%d lagunas, deepest %.1f m; the flood filled up to %.0f m (p99.9 %.0f m)' % (len(hy['lagunas']), deep, hy['fill_max'], hy['fill_p999']))
    neg = dict(depth=round(hy['fill_max'], 1))
    ok('negative: a laguna at the flood\'s full fill is caught', neg['depth'] > 15.0, '%.0f m' % neg['depth'])
    # 5. the heights fit the uint16 range (nothing clipped at the Rift floor or the peaks)
    lo, hi = 1e9, -1e9
    for i, j in box_tiles(BOX):
        G = tile_h(i, j)
        if G is not None:
            lo, hi = min(lo, float(G.min())), max(hi, float(G.max()))
    step = (H_HI - H_LO) / 65535.0
    ok('no tile clipped by the height range', lo > H_LO + step and hi < H_HI - step, '%.0f..%.0f m' % (lo, hi))
    clip = q16(np.array([H_LO - 500.0]))[0] * step + H_LO
    ok('negative: a height under the range comes back clipped (the check catches it)', abs(clip - (H_LO - 500.0)) > 1.0, '%.0f m read back as %.0f m' % (H_LO - 500.0, clip))
    print('bake_xanadu_ground --check (%s): %d passed, %d failed' % (BOX, passes[0], fails[0]))
    return 1 if fails[0] else 0


def build_real64(pool):
    """build wide + 64 m hydrology over all 5 BOXES + index.json + real64.npz directly at 64 m (fresh-clone fast path for
    bake_drawn_ground.py without baking 827 16 m 1:1 tiles)"""
    T0 = time.time()
    for name, B in BOXES.items():
        tbox = (B['i'][0] * TILE, B['j'][0] * TILE, (B['i'][1] + 1) * TILE, (B['j'][1] + 1) * TILE)
        hbox = (tbox[0] - MARGIN, tbox[1] - MARGIN, tbox[2] + MARGIN, tbox[3] + MARGIN)
        base = os.path.join(OUT, 'hydro_' + name)
        if not os.path.exists(base + '.json'):
            print('hydrology over the %s box (64 m)...' % name, flush=True)
            hy = hydrology(pool, hbox)
            np.save(base + '_dep.npy', hy['dep'].astype(np.float32))
            np.save(base + '_wet.npy', hy['wet'].astype(np.float32))
            json.dump({'box': list(hbox)}, open(base + '_box.json', 'w'))
            rv = rivers_in(hbox)
            beds = river_beds(land(), rv)
            json.dump([{'id': b['id'], 'name': b['name'], 'w': b['w'], 'x': [round(v, 1) for v in b['x'].tolist()],
                        'z': [round(v, 1) for v in b['z'].tolist()], 'bed': [round(v, 2) for v in b['bed'].tolist()]} for b in beds],
                      open(base + '_beds.json', 'w', encoding='utf-8'))
            rows = lake_rows(hy['H'], hy['LV'], hbox, HCELL)
            json.dump({'lagunas': hy['lagunas'], 'lake_rows': rows, 'streams_lines': hy['lines'],
                       'rivers': [{'id': b['id'], 'name': b['name'], 'w': b['w'],
                                   'pts': [[round(float(x), 1), round(float(z), 1)] for x, z in zip(b['x'][::4], b['z'][::4])],
                                   'bed': [round(float(v), 2) for v in b['bed'][::4]]} for b in beds],
                       'fill_max': hy['fill_max'], 'fill_p999': hy['fill_p999'], 'lake_cells': hy['lake_cells']},
                      open(base + '.json', 'w', encoding='utf-8'), ensure_ascii=False)
            print('  %s: %d lagunas, %d lake rows, %d rivers (%.0f s)' % (name, len(hy['lagunas']), len(rows), len(beds), time.time() - T0), flush=True)
            del hy
    all_tiles = sorted({t for nm in BOXES for t in box_tiles(nm)}, key=lambda t: (t[1], t[0]))
    write_index(done_override=all_tiles)
    i0, i1 = min(t[0] for t in all_tiles), max(t[0] for t in all_tiles)
    j0, j1 = min(t[1] for t in all_tiles), max(t[1] for t in all_tiles)
    per = int(round(TILE / 64.0))
    nx, nz = (i1 - i0 + 1) * per, (j1 - j0 + 1) * per
    H64 = np.full((nz, nx), np.nan, np.float32)
    W64 = np.zeros((nz, nx), np.float32)
    x0, z0 = i0 * TILE + 24.0, j0 * TILE + 24.0
    L = land()
    for name, B in BOXES.items():
        base = os.path.join(OUT, 'hydro_' + name)
        box = tuple(json.load(open(base + '_box.json'))['box'])
        dep = np.load(base + '_dep.npy', mmap_mode='r')
        wet = np.load(base + '_wet.npy', mmap_mode='r')
        beds = [dict(b, x=np.array(b['x']), z=np.array(b['z']), bed=np.array(b['bed']))
                for b in json.load(open(base + '_beds.json', encoding='utf-8'))]
        a0, a1 = (B['i'][0] - i0) * per, (B['i'][1] + 1 - i0) * per
        b0, b1 = (B['j'][0] - j0) * per, (B['j'][1] + 1 - j0) * per
        xs = x0 + np.arange(a0, a1) * 64.0
        zs = z0 + np.arange(b0, b1) * 64.0
        XX, ZZ = np.meshgrid(xs, zs)
        Hb = chunked(L.raw, XX, ZZ) - 1.4 * _hs(dep, box, XX, ZZ)
        Hb = carve_rivers(Hb, float(xs[0]), float(zs[0]), 64.0, beds)
        Hb = np.clip(Hb, H_LO, H_HI).astype(np.float32)
        Wb = np.clip(_hs(wet, box, XX, ZZ) * 255.0, 0, 255).astype(np.float32)
        H64[b0:b1, a0:a1] = Hb
        W64[b0:b1, a0:a1] = Wb
        print('  real64 box %s (%dx%d, %.0f s)' % (name, a1 - a0, b1 - b0, time.time() - T0), flush=True)
    stamp = [os.path.getmtime(os.path.join(OUT, 'index.json'))]
    np.savez(os.path.join(OUT, 'real64.npz'), h=H64, w=W64, x0=x0, z0=z0, stamp=np.array(stamp))
    print('wrote real64.npz (%dx%d at 64 m) in %.0f s' % (nx, nz, time.time() - T0), flush=True)


def main(argv):
    if '--check' in argv:
        return check(argv)
    if '--index-only' in argv:
        # the boxes' hydro records brought to the current rules (model-lake rows abutting in z), then the index rewritten
        for name in BOXES:
            hj = os.path.join(OUT, 'hydro_%s.json' % name)
            if not os.path.exists(hj):
                continue
            ex = json.load(open(hj, encoding='utf-8'))
            for r in ex['lake_rows']:
                b = r['box']
                if round(b[1] % 2000.0, 1) != 0.0:
                    r['box'] = [b[0], round(b[1] + HCELL, 1), b[2], round(b[3] - HCELL, 1)]
            json.dump(ex, open(hj, 'w', encoding='utf-8'), ensure_ascii=False)
        write_index()
        return 0
    import multiprocessing as mp
    workers = 5
    tsl = None
    for a in argv:
        if a.startswith('--workers='):
            workers = min(5, int(a.split('=')[1]))
        elif a.startswith('--tiles='):
            s, e = a.split('=')[1].split(':')
            tsl = (int(s), int(e))
    os.makedirs(os.path.join(OUT, 'tiles'), exist_ok=True)
    T0 = time.time()
    with mp.Pool(workers) as pool:
        if '--wide-only' in argv or not os.path.exists(os.path.join(OUT, 'wide_h.u16')):
            print('wide layer (128 m heights, 256 m climate)...', flush=True)
            wb, Wd = wide(pool)
            Hh, nx, nz, _ = Wd['h']
            open(os.path.join(OUT, 'wide_h.u16'), 'wb').write(q16(Hh, WIDE_H).tobytes())
            Cc, cnx, cnz, _ = Wd['c']
            open(os.path.join(OUT, 'wide_clim.bin'), 'wb').write(Cc.tobytes())
            json.dump({'h': {'n': [nx, nz], 'cell': WCELL}, 'h_range': list(WIDE_H), 'c': {'n': [cnx, cnz], 'cell': WCCELL}, 'box': wb,
                       'min': float(Hh.min()), 'max': float(Hh.max())}, open(os.path.join(OUT, 'wide.json'), 'w'), indent=1)
            print('  wide %dx%d, %.0f..%.0f m, %.0f s' % (nx, nz, Hh.min(), Hh.max(), time.time() - T0), flush=True)
        if '--wide-only' in argv:
            return 0
        if '--real64-only' in argv:
            build_real64(pool)
            return 0
        B = BOXES[BOX]
        tbox = (B['i'][0] * TILE, B['j'][0] * TILE, (B['i'][1] + 1) * TILE, (B['j'][1] + 1) * TILE)
        hbox = (tbox[0] - MARGIN, tbox[1] - MARGIN, tbox[2] + MARGIN, tbox[3] + MARGIN)
        base = os.path.join(OUT, 'hydro_' + BOX)
        if not os.path.exists(base + '.json'):
            print('hydrology over the %s box (64 m)...' % BOX, flush=True)
            hy = hydrology(pool, hbox)
            np.save(base + '_dep.npy', hy['dep'].astype(np.float32))
            np.save(base + '_wet.npy', hy['wet'].astype(np.float32))
            json.dump({'box': list(hbox)}, open(base + '_box.json', 'w'))
            rv = rivers_in(hbox)
            beds = river_beds(land(), rv)
            json.dump([{'id': b['id'], 'name': b['name'], 'w': b['w'], 'x': [round(v, 1) for v in b['x'].tolist()],
                        'z': [round(v, 1) for v in b['z'].tolist()], 'bed': [round(v, 2) for v in b['bed'].tolist()]} for b in beds],
                      open(base + '_beds.json', 'w', encoding='utf-8'))
            rows = lake_rows(hy['H'], hy['LV'], hbox, HCELL)
            json.dump({'lagunas': hy['lagunas'], 'lake_rows': rows, 'streams_lines': hy['lines'],
                       'rivers': [{'id': b['id'], 'name': b['name'], 'w': b['w'],
                                   'pts': [[round(float(x), 1), round(float(z), 1)] for x, z in zip(b['x'][::4], b['z'][::4])],
                                   'bed': [round(float(v), 2) for v in b['bed'][::4]]} for b in beds],
                       'fill_max': hy['fill_max'], 'fill_p999': hy['fill_p999'], 'lake_cells': hy['lake_cells']},
                      open(base + '.json', 'w', encoding='utf-8'), ensure_ascii=False)
            print('  %d lagunas, %d lake rows, %d becks, %d rivers; fill max %.0f m (p99.9 %.1f), %.0f s' % (
                len(hy['lagunas']), len(rows), len(hy['lines']), len(beds), hy['fill_max'], hy['fill_p999'], time.time() - T0), flush=True)
            del hy
        tiles = box_tiles(BOX)
        todo = tiles if tsl is None else tiles[tsl[0]:tsl[1]]
        todo = [t for t in todo if not os.path.exists(os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % t))]
        print('tiles: %d to bake (of %d)...' % (len(todo), len(tiles)), flush=True)
        k = 0
        for ti, tj, lo, hi in pool.imap_unordered(_tile, todo):
            k += 1
            print('  tile %d,%d  %.0f..%.0f m  [%d/%d]  %.0f s' % (ti, tj, lo, hi, k, len(todo), time.time() - T0), flush=True)
    write_index()
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
