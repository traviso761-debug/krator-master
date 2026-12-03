#!/usr/bin/env python3
"""The Eastern Highlands' ground for the open world, baked at the settlements' own quality everywhere (the owner, 2026-12-03:
"make sure the terrain is as good everywhere as that surrounding the settlements").

    python biomes/ehighlands/tools/bake_region_ground.py                 # the wide layer, the hydrology and every tile
    python biomes/ehighlands/tools/bake_region_ground.py --wide-only     # just the 128 m layer over the whole region
    python biomes/ehighlands/tools/bake_region_ground.py --tiles=a:b     # a slice of the tile list (resume / test)
    python biomes/ehighlands/tools/bake_region_ground.py --workers=14
    python biomes/ehighlands/tools/bake_region_ground.py --box=talei   # the Hill Talei cluster and the road to it

Writes godot/data/ehighlands-ground/ (generated, not committed; like godot/data/world-oidong-highrift):
  index.json          the frame, the tile grid, the lagunas and the bigger streams, the settlements' own bakes to blend in
  wide_h.u16          128 m heights over the whole region box (uint16, lo + v * (hi - lo) / 65535), the horizon's ground
  wide_clim.bin       256 m climate and rock, ten bytes a cell (the settlements' layout)
  tiles/t_I_J_h.z     a 16 km tile's heights at 16 m (1001 x 1001, shared edges, uint16 as wide, zlib)
  tiles/t_I_J_c.z     its climate and rock at 32 m (501 x 501 x 10 bytes, zlib)
  tiles/t_I_J_w.z     its wet field at 32 m (501 x 501 u8: the bofedales, the streams' banks, the lagunas' shores; zlib)

THE GROUND IS THE SETTLEMENTS' GROUND. Every Eastern Highlands settlement bakes its site with settlements/guari/tools/bake_ground.py
(the megabreccia: two warped Voronoi fields of slump blocks, ridged crests, rubble, the relief's 2 km mean held to the scale
model, the streams by priority flood, the lagunas, the wet field, the climate and the rock of each block). Here the same functions
run in ONE absolute frame (metres east and south of scale-model px 1074,888, the open world's own origin), so the blocks are one
field across the plateau and a settlement's bake, made in its own frame, is blended in round its seat by the Godot ground.
What differs from a site bake, and why:
  - the relief's 2 km mean is taken off over one 250 m grid for the whole bake box (not +-46 km round a seat);
  - the streams and the lagunas come from ONE priority flood over the tile box at 64 m (a site floods its 19 km mid grid; tiles
    flooded alone would break their streams at their edges); the model's own water cells are the flood's outlets too;
  - no town basin (the towns bring their own ground);
  - the tiles carry 16 m heights (a site's mid ring is 32 m, its near ring 4 m: the Godot ground adds the 4 m rubble and
    hummocks back at run time from the same noise, so the near ground round the walker is a site's near ring anywhere).
"""
import heapq, importlib.util, json, math, os, sys, time, zlib
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(ROOT, 'godot', 'data', 'ehighlands-ground')

ORIGIN_PX = (1074.0, 888.0)          # godot/data/ehighlands-world/meta.json origin_px: the open world's frame
M = 2000.0                           # metres a scale-model pixel
BOX_PX = (936, 681, 1212, 1096)      # the open world's box on the model (ehighlands-world meta box_px)
TILE = 16000.0                       # metres a tile side
TCELL = 16.0                         # the tile's height grid
CCELL = 32.0                         # the tile's climate and wet grid
HCELL = 64.0                         # the hydrology's grid
WCELL = 128.0                        # the wide layer's heights
WCCELL = 256.0                       # the wide layer's climate
LP_CELL = 250.0                      # the relief's low-pass grid (as a site's)
MARGIN = 8000.0                      # the hydrology's and the low-pass's reach past the tile box
H_LO, H_HI = -3000.0, 7500.0         # the uint16 height range
# The baked boxes, each with its own hydrology (one priority flood a box): A, the Guari cluster (Guari, Qoripata, Tiguantin
# Viejo, Kallpamarca, Umapampa, Chakipunku, the Apu's clay pits); B, the Hill Talei cluster and the road between (Nurzkeita,
# Samarfera, Furtxa, Tumak, Airuna, Uintarfera, the Catch-rim and Jimjam gates). Where B overlaps A, A's tiles stand (B skips
# a tile already baked) and A's streams and lagunas are kept (B's are taken from z >= 80 km)
BOXES = {'guari': {'i': (-1, 12), 'j': (-9, 4), 'hydro': 'hydro', 'z_from': -1e18},
         'talei': {'i': (-8, 4), 'j': (4, 24), 'hydro': 'hydro_talei', 'z_from': 80000.0}}
for _a in sys.argv:
    if _a.startswith('--box='):
        os.environ['EH_BOX'] = _a.split('=', 1)[1]     # the workers (spawned) inherit it
BOX = os.environ.get('EH_BOX', 'guari')
TILES_I = BOXES[BOX]['i']
TILES_J = BOXES[BOX]['j']
SETTLEMENTS = ['guari', 'qoripata', 'tiguantin-viejo', 'kallpamarca', 'umapampa', 'chakipunku',
               'airuna', 'furtxa', 'samarfera', 'nurzkeita', 'uintarfera']


def _load_gb():
    spec = importlib.util.spec_from_file_location('gb_region', os.path.join(ROOT, 'settlements', 'guari', 'tools', 'bake_ground.py'))
    gb = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gb)
    gb.PX, gb.PY = ORIGIN_PX
    return gb


GB = _load_gb()
EB = GB.EB
P = GB.P


_W = {}   # a worker's own: the Region (the model loaded once), the low-pass and the hydrology read from OUT


def _worker_region():
    R = _W.get('R')
    if R is None:
        lp_path = os.path.join(OUT, 'lowpass.npy')
        lp, lp_box = None, None
        if os.path.exists(lp_path):
            lp = np.load(lp_path, mmap_mode='r')
            lp_box = tuple(json.load(open(os.path.join(OUT, 'lowpass.json')))['box'])
        R = Region(lp, lp_box)
        _W['R'] = R
    return R


def _worker_hydro():
    hy = _W.get('hy')
    if hy is None:
        base = os.path.join(OUT, BOXES[BOX]['hydro'])
        if os.path.exists(base + '_dep.npy'):
            # memory-mapped: the workers share the OS's pages (a box's grids are 150 MB; six private copies ran the machine out)
            box = tuple(float(v) for v in json.load(open(base + '_box.json'))['box'])
            hy = dict(dep=np.load(base + '_dep.npy', mmap_mode='r'), wet=np.load(base + '_wet.npy', mmap_mode='r'), box=box)
        else:
            z = np.load(base + '.npz')
            hy = dict(dep=z['dep'], wet=z['wet'], box=tuple(float(v) for v in z['box']))
        _W['hy'] = hy
    return hy


def q16(H):
    return np.clip(np.round((H - H_LO) / (H_HI - H_LO) * 65535.0), 0, 65535).astype('<u2')


def chunked(f, X, Z, n=60000):
    out = np.empty(X.shape)
    Xf, Zf, Of = X.reshape(-1), Z.reshape(-1), out.reshape(-1)
    for s in range(0, Xf.size, n):
        Of[s:s + n] = f(Xf[s:s + n], Zf[s:s + n])
    return out


class Region:
    """the scale model and the relief's low-pass over a box (metres, the open world's frame)"""

    def __init__(self, lp=None, lp_box=None):
        D = P.load()
        self.E, self.W = P.heights(D)
        self.RAIN = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
        self.TM = P.raster(D, 'tm', 'L').astype(float) - 90.0
        self.lp, self.lp_box = lp, lp_box

    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [ORIGIN_PX[1] + Z / M, ORIGIN_PX[0] + X / M], order=1, mode='nearest')

    def base(self, X, Z):
        return EB.bicubic(self.E, ORIGIN_PX[0] + X / M, ORIGIN_PX[1] + Z / M)

    def rough(self, X, Z):
        return GB.blocks(X, Z) * GB.strength(X, Z) + GB.rubble(X, Z)

    def lowpass_at(self, X, Z):
        x0, z0 = self.lp_box[0], self.lp_box[1]
        n0, n1 = self.lp.shape
        fx = np.clip((X - x0) / LP_CELL, 0, n1 - 1.001)
        fz = np.clip((Z - z0) / LP_CELL, 0, n0 - 1.001)
        return ndimage.map_coordinates(self.lp, [fz, fx], order=1, mode='nearest')

    def raw(self, X, Z):
        return chunked(lambda x, z: self.base(x, z) + self.rough(x, z) - self.lowpass_at(x, z), X, Z)

    def climate(self, X, Z, H):
        rain = self.model(self.RAIN, X, Z)
        tm = self.model(self.TM, X, Z) + GB.LAPSE * (self.model(self.E, X, Z) - H)
        return rain, tm


def clim_bytes(R, X, Z, H, blur_cells):
    """the settlements' ten bytes a cell: rain / 16, (tm + 40) x 4, lithology, bedding gx gz (int16 / 16000), rock rgb (blurred)"""
    rain, tm = R.climate(X, Z, H)
    c = np.zeros(H.shape + (10,), np.uint8)
    c[..., 0] = np.clip(np.round(rain / 16.0), 0, 255)
    c[..., 1] = np.clip(np.round((tm + 40.0) * 4.0), 0, 255)
    lu = chunked(GB.litho, X, Z)
    c[..., 2] = np.clip(np.round(lu * 255.0), 0, 255)
    rgb = np.zeros(H.shape + (3,))
    lo = 0.0
    for e in GB.PALETTE:
        m_ = (lu >= lo) & (lu < e[0])
        rgb[m_] = e[1:4]
        lo = e[0]
    gx = np.empty(H.shape)
    gz = np.empty(H.shape)
    Xf, Zf = X.reshape(-1), Z.reshape(-1)
    gxf, gzf = gx.reshape(-1), gz.reshape(-1)
    for s in range(0, Xf.size, 200000):
        a, b = GB.bedding(Xf[s:s + 200000], Zf[s:s + 200000])
        gxf[s:s + 200000], gzf[s:s + 200000] = a, b
    gx = ndimage.gaussian_filter(gx, blur_cells, mode='nearest')
    gz = ndimage.gaussian_filter(gz, blur_cells, mode='nearest')
    for off, gg in ((3, gx), (5, gz)):
        c[..., off:off + 2] = np.clip(np.round(gg * 16000.0), -32767, 32767).astype('<i2').view(np.uint8).reshape(H.shape + (2,))
    for q in range(3):
        c[..., 7 + q] = np.clip(np.round(ndimage.gaussian_filter(rgb[..., q], blur_cells, mode='nearest') * 255.0), 0, 255)
    return c


# ----------------------------------------------------------------------------------------------------------- the low-pass
def _rough_rows(args):
    x0, z0, nx, rows = args
    R = _worker_region()
    a = x0 + np.arange(nx) * LP_CELL
    out = []
    for j in rows:
        z = np.full(nx, z0 + j * LP_CELL)
        out.append(R.rough(a, z))
    return rows, np.array(out)


def lowpass(box, pool):
    x0, z0, x1, z1 = box
    nx = int(round((x1 - x0) / LP_CELL)) + 1
    nz = int(round((z1 - z0) / LP_CELL)) + 1
    R = np.zeros((nz, nx))
    chunks = [(x0, z0, nx, list(range(s, min(nz, s + 64)))) for s in range(0, nz, 64)]
    for rows, block in pool.imap_unordered(_rough_rows, chunks):
        R[rows[0]:rows[-1] + 1] = block
    return ndimage.gaussian_filter(R, sigma=900.0 / LP_CELL, mode='nearest')


# ------------------------------------------------------------------------------------------------------------ the wide layer
def _wide_rows(args):
    kind, x0, z0, nx, cell, rows = args
    R = _worker_region()
    a = x0 + np.arange(nx) * cell
    X, Z = np.meshgrid(a, z0 + np.array(rows) * cell)
    H = R.raw(X, Z)
    if kind == 'h':
        return rows, H
    return rows, clim_bytes(R, X, Z, H, 0.6)


def wide(pool):
    x0, z0 = (BOX_PX[0] - ORIGIN_PX[0]) * M, (BOX_PX[1] - ORIGIN_PX[1]) * M
    x1, z1 = (BOX_PX[2] - ORIGIN_PX[0]) * M, (BOX_PX[3] - ORIGIN_PX[1]) * M
    out = {}
    for kind, cell in (('h', WCELL), ('c', WCCELL)):
        nx = int(round((x1 - x0) / cell)) + 1
        nz = int(round((z1 - z0) / cell)) + 1
        A = np.zeros((nz, nx)) if kind == 'h' else np.zeros((nz, nx, 10), np.uint8)
        jobs = [(kind, x0, z0, nx, cell, list(range(s, min(nz, s + 48)))) for s in range(0, nz, 48)]
        for rows, block in pool.imap_unordered(_wide_rows, jobs):
            A[rows[0]:rows[-1] + 1] = block
        if kind == 'h':
            A = ndimage.gaussian_filter(A, sigma=0.85, mode='nearest')
        out[kind] = (A, nx, nz, cell)
    return (x0, z0, x1, z1), out


# ------------------------------------------------------------------------------------------------------------ the hydrology
def _hraw_rows(args):
    x0, z0, nx, rows = args
    R = _worker_region()
    a = x0 + np.arange(nx) * HCELL
    X, Z = np.meshgrid(a, z0 + np.array(rows) * HCELL)
    return rows, R.raw(X, Z), R.model(R.RAIN, X, Z), R.model(R.W.astype(float), X, Z)


def hydrology(pool, box):
    """one priority flood (D8) over the tile box at 64 m: the streams' strength and cut, the lagunas and the wet field"""
    x0, z0, x1, z1 = box
    nx = int(round((x1 - x0) / HCELL)) + 1
    nz = int(round((z1 - z0) / HCELL)) + 1
    H = np.zeros((nz, nx))
    RAIN = np.zeros((nz, nx))
    WM = np.zeros((nz, nx))
    jobs = [(x0, z0, nx, list(range(s, min(nz, s + 32)))) for s in range(0, nz, 32)]
    for rows, h, r, w in pool.imap_unordered(_hraw_rows, jobs):
        H[rows[0]:rows[-1] + 1] = h
        RAIN[rows[0]:rows[-1] + 1] = r
        WM[rows[0]:rows[-1] + 1] = w
    t0 = time.time()
    F = H.copy()
    done = np.zeros(H.shape, bool)
    pq = []
    seed = np.zeros(H.shape, bool)
    seed[0, :] = seed[-1, :] = seed[:, 0] = seed[:, -1] = True
    seed |= WM > 0.5                  # the model's own water: the plateau's big lakes take the streams
    for j, i in zip(*np.nonzero(seed)):
        pq.append((F[j, i], int(j), int(i)))
        done[j, i] = True
    heapq.heapify(pq)
    nb = ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1))
    Fl = F
    push, pop = heapq.heappush, heapq.heappop
    while pq:
        h, j, i = pop(pq)
        for dj, di in nb:
            jj, ii = j + dj, i + di
            if 0 <= jj < nz and 0 <= ii < nx and not done[jj, ii]:
                done[jj, ii] = True
                v = Fl[jj, ii]
                if v < h + 1e-3:
                    v = h + 1e-3
                    Fl[jj, ii] = v
                push(pq, (v, jj, ii))
    print('  flood %.0f s' % (time.time() - t0), flush=True)
    # D8 receivers on the filled surface, and the area each cell drains
    best = np.zeros(H.shape)
    rj = np.arange(nz)[:, None].repeat(nx, 1)
    ri = np.arange(nx)[None, :].repeat(nz, 0)
    to_j, to_i = rj.copy(), ri.copy()
    Fp = np.pad(F, 1, constant_values=np.inf)
    for dj, di in nb:
        d = math.hypot(dj, di) * HCELL
        s = (F - Fp[1 + dj:1 + dj + nz, 1 + di:1 + di + nx]) / d
        m = s > best
        best[m] = s[m]
        to_j[m] = rj[m] + dj
        to_i[m] = ri[m] + di
    tgt = (to_j * nx + to_i).ravel()
    A = np.full(nz * nx, HCELL ** 2 / 1e6)
    order = np.argsort(-F, axis=None)
    t0 = time.time()
    tl = tgt.tolist()
    Al = A.tolist()
    for k in order.tolist():
        t = tl[k]
        if t != k:
            Al[t] += Al[k]
    A = np.array(Al).reshape(H.shape)
    print('  accumulation %.0f s' % (time.time() - t0), flush=True)
    L = np.log10(A)
    lim = math.log10(GB.STREAM_KM2)
    st = EB.smoothstep(lim - 0.3, lim + 1.0, L)
    dep = st * (1.0 + 0.6 * np.clip(L - lim, 0, 2.3))
    # THE LAGUNAS: the hollows the flood filled, each to the lower of its spill and its floor + the rain's depth
    lab, nl = ndimage.label((F - H) > 0.3)
    level = np.full(H.shape, -1e9)
    lakes = []
    for k, sl in enumerate(ndimage.find_objects(lab), start=1):
        if sl is None:
            continue
        m = lab[sl] == k
        if m.sum() < 15:              # 0.06 km2 at 64 m
            continue
        Hs, Fs = H[sl], F[sl]
        floor = float(Hs[m].min())
        spill = float(Fs[m].max())
        cap = 3.0 + 9.0 * float(np.clip((RAIN[sl][m].mean() - 400.0) / 1500.0, 0, 1))
        lv = min(spill, floor + cap)
        wm = m & (Hs < lv)
        if wm.sum() < 12:
            continue
        lvl = level[sl]
        lvl[m] = lv
        jj, ii = np.nonzero(wm)
        xs = x0 + (ii + sl[1].start) * HCELL
        zs = z0 + (jj + sl[0].start) * HCELL
        lakes.append({'id': 'eh.laguna.%d' % len(lakes), 'level': round(lv, 2), 'depth': round(lv - floor, 1),
                      'x': round(float(xs.mean()), 1), 'z': round(float(zs.mean()), 1),
                      'box': [round(float(xs.min()) - 128, 1), round(float(zs.min()) - 128, 1), round(float(xs.max()) + 128, 1), round(float(zs.max()) + 128, 1)],
                      'km2': round(float(wm.sum()) * HCELL ** 2 / 1e6, 3)})
    water = H < level
    dist = ndimage.distance_transform_edt(~water) * HCELL
    shore = 1 - EB.smoothstep(0, 70, dist)
    st_s, dep_s = soften_lm(st), soften_lm(dep)
    wet = np.clip(np.maximum(1.6 * st_s, shore), 0, 1)
    lines = trace_streams(L, to_j, to_i, level, box)
    return dict(dep=dep_s, wet=wet, level=level, lakes=lakes, lines=lines, n=(nx, nz), box=box,
                streams_cells=int((L > lim).sum()), max_km2=float(10 ** L.max()))


def soften_lm(A):
    """bake_ground.py's soften (a 3x3 max, then two passes of a 5-tap binomial blur along each axis, edges held) without its
    nine stacked copies: the same numbers, a box's grids too big for them in memory"""
    B = ndimage.maximum_filter(A.astype(np.float32), size=3, mode='nearest')
    k = np.array([1, 4, 6, 4, 1], np.float32) / 16.0
    for _ in range(2):
        for ax in (0, 1):
            B = ndimage.convolve1d(B, k, axis=ax, mode='nearest')
    return B


def trace_streams(L, tj, ti, level, box, min_km2=4.0):
    """the bigger streams as polylines (as a site's stream_lines, on the 64 m grid), heights added after the tiles"""
    x0, z0 = box[0], box[1]
    big = L > math.log10(min_km2)
    donors = np.zeros(L.shape, np.int32)
    js, is_ = np.nonzero(big)
    a, b = tj[js, is_], ti[js, is_]
    keep = ((a != js) | (b != is_)) & big[a, b]
    np.add.at(donors, (a[keep], b[keep]), 1)
    heads = [(int(j), int(i)) for j, i in zip(js, is_) if donors[j, i] == 0]
    heads.sort(key=lambda c: -L[c])
    drawn = np.zeros(L.shape, bool)
    out = []
    for j, i in heads:
        path = []
        while True:
            path.append((x0 + i * HCELL, z0 + j * HCELL, float(L[j, i])))
            if drawn[j, i] or level[j, i] > -1e8:
                break
            drawn[j, i] = True
            a_, b_ = int(tj[j, i]), int(ti[j, i])
            if (a_, b_) == (j, i):
                break
            j, i = a_, b_
        if len(path) < 6:
            continue
        Pp = np.array([[p[0], p[1]] for p in path])
        for _ in range(2):
            Q = [Pp[0]]
            for k in range(len(Pp) - 1):
                Q.append(0.75 * Pp[k] + 0.25 * Pp[k + 1])
                Q.append(0.25 * Pp[k] + 0.75 * Pp[k + 1])
            Q.append(Pp[-1])
            Pp = np.array(Q)
        Pp = Pp[::2]
        km2 = 10 ** path[-1][2]
        out.append({'id': 'eh.stream.%d' % len(out), 'km2': round(km2, 1), 'w': round(1.4 + 1.1 * math.log10(max(km2, 1.0)), 2),
                    'pts': [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in Pp]})
    return out


# -------------------------------------------------------------------------------------------------------------- the tiles
def _hsample(G, x0, z0, X, Z):
    fx = (X - x0) / HCELL
    fz = (Z - z0) / HCELL
    return ndimage.map_coordinates(G, [fz, fx], order=1, mode='nearest')


def _tile(args):
    ti, tj = args
    R = _worker_region()
    hy = _worker_hydro()
    x0, z0 = ti * TILE, tj * TILE
    n = int(round(TILE / TCELL)) + 1
    a = np.arange(n) * TCELL
    X, Z = np.meshgrid(x0 + a, z0 + a)
    hb = hy['box']
    H = R.raw(X, Z) - 1.4 * _hsample(hy['dep'], hb[0], hb[1], X, Z)
    nc = int(round(TILE / CCELL)) + 1
    # the climate on a padded grid, its blur made over the pad so neighbouring tiles agree at their edge
    pad = 6
    ac = (np.arange(nc + 2 * pad) - pad) * CCELL
    XC, ZC = np.meshgrid(x0 + ac, z0 + ac)
    HC = R.raw(XC, ZC) - 1.4 * _hsample(hy['dep'], hb[0], hb[1], XC, ZC)
    C = clim_bytes(R, XC, ZC, HC, max(0.6, 60.0 / CCELL))[pad:-pad, pad:-pad]
    XW, ZW = XC[pad:-pad, pad:-pad], ZC[pad:-pad, pad:-pad]
    Wt = np.clip(_hsample(hy['wet'], hb[0], hb[1], XW, ZW) * 255, 0, 255).astype(np.uint8)
    d = os.path.join(OUT, 'tiles')
    name = 't_%d_%d' % (ti, tj)
    for suf, arr in (('h', q16(H)), ('c', C), ('w', Wt)):
        with open(os.path.join(d, '%s_%s.z' % (name, suf)), 'wb') as f:
            f.write(zlib.compress(np.ascontiguousarray(arr).tobytes(), 6))
    return ti, tj, float(H.min()), float(H.max())


def site_bakes():
    """each settlement's own bake (godot/data/<site>/ground.json): its frame's origin in the open world's metres, its rings"""
    out = []
    for s in SETTLEMENTS:
        p = os.path.join(ROOT, 'godot', 'data', s, 'ground.json')
        if not os.path.exists(p):
            continue
        g = json.load(open(p, encoding='utf-8'))
        px = g.get('px') or [0, 0]
        out.append({'site': s, 'dir': 'res://data/%s/' % s, 'x': round((px[0] - ORIGIN_PX[0]) * M, 1), 'z': round((px[1] - ORIGIN_PX[1]) * M, 1),
                    'datum_m': g.get('datum_m'), 'near_half': g['near']['half'], 'mid_half': g['mid']['half'],
                    'blend_m': 1600.0, 'zone_r': (g.get('zone') or {}).get('r', 700.0)})
    return out


def main(argv):
    import multiprocessing as mp
    workers = 14
    tsl = None
    for a in argv:
        if a.startswith('--box='):
            pass                      # read at import (EH_BOX): main() re-runs itself with it set
        elif a.startswith('--workers='):
            workers = int(a.split('=')[1])
        elif a.startswith('--tiles='):
            s, e = a.split('=')[1].split(':')
            tsl = (int(s), int(e))
    os.makedirs(os.path.join(OUT, 'tiles'), exist_ok=True)
    T0 = time.time()
    tbox = (TILES_I[0] * TILE, TILES_J[0] * TILE, (TILES_I[1] + 1) * TILE, (TILES_J[1] + 1) * TILE)
    wbox = ((BOX_PX[0] - ORIGIN_PX[0]) * M, (BOX_PX[1] - ORIGIN_PX[1]) * M, (BOX_PX[2] - ORIGIN_PX[0]) * M, (BOX_PX[3] - ORIGIN_PX[1]) * M)
    lp_box = (wbox[0] - MARGIN, wbox[1] - MARGIN, wbox[2] + MARGIN, wbox[3] + MARGIN)
    lp_path = os.path.join(OUT, 'lowpass.npy')
    if not os.path.exists(lp_path):
        print('low-pass over the region box (250 m)...', flush=True)
        with mp.Pool(workers) as pool:
            lp = lowpass(lp_box, pool)
        np.save(lp_path, lp.astype(np.float32))
        json.dump({'box': lp_box, 'cell': LP_CELL}, open(os.path.join(OUT, 'lowpass.json'), 'w'))
        print('  low-pass %s, %.0f s' % (lp.shape, time.time() - T0), flush=True)
    # (a fresh pool: its workers read the low-pass from OUT, and the hydrology once it is written)
    with mp.Pool(workers) as pool:
        if '--wide-only' in argv or not os.path.exists(os.path.join(OUT, 'wide_h.u16')):
            print('wide layer (128 m heights, 256 m climate) over the whole region...', flush=True)
            wb, W = wide(pool)
            Hh, nx, nz, _ = W['h']
            open(os.path.join(OUT, 'wide_h.u16'), 'wb').write(q16(Hh).tobytes())
            Cc, cnx, cnz, _ = W['c']
            open(os.path.join(OUT, 'wide_clim.bin'), 'wb').write(Cc.tobytes())
            json.dump({'h': {'n': [nx, nz], 'cell': WCELL}, 'c': {'n': [cnx, cnz], 'cell': WCCELL}, 'box': wb,
                       'min': float(Hh.min()), 'max': float(Hh.max())}, open(os.path.join(OUT, 'wide.json'), 'w'), indent=1)
            print('  wide %dx%d, %.0f..%.0f m, %.0f s' % (nx, nz, Hh.min(), Hh.max(), time.time() - T0), flush=True)
        if '--wide-only' in argv:
            return 0
        hbox = (tbox[0] - MARGIN, tbox[1] - MARGIN, tbox[2] + MARGIN, tbox[3] + MARGIN)
        hname = BOXES[BOX]['hydro']
        hy_path = os.path.join(OUT, hname + '.npz')
        if not os.path.exists(hy_path):
            print('hydrology over the %s box (64 m)...' % BOX, flush=True)
            hy_full = hydrology(pool, hbox)
            np.savez(hy_path, dep=hy_full['dep'].astype(np.float32), wet=hy_full['wet'].astype(np.float32), box=np.array(hbox))
            extra = {'lakes': hy_full['lakes'], 'streams_lines': hy_full['lines'], 'streams_cells': hy_full['streams_cells'],
                     'max_km2': hy_full['max_km2']}
            if BOX != 'guari':
                for L in extra['lakes']:
                    L['id'] = L['id'].replace('eh.', 'eh.%s.' % BOX)
                for S in extra['streams_lines']:
                    S['id'] = S['id'].replace('eh.', 'eh.%s.' % BOX)
            json.dump(extra, open(os.path.join(OUT, hname + '.json'), 'w'))
            print('  %d lagunas, %d stream lines, %.0f s' % (len(extra['lakes']), len(extra['streams_lines']), time.time() - T0), flush=True)
        tiles = [(i, j) for j in range(TILES_J[0], TILES_J[1] + 1) for i in range(TILES_I[0], TILES_I[1] + 1)]
        hb = os.path.join(OUT, hname)
        if not os.path.exists(hb + '_dep.npy'):
            z = np.load(hy_path)
            np.save(hb + '_dep.npy', z['dep'])
            np.save(hb + '_wet.npy', z['wet'])
            json.dump({'box': [float(v) for v in z['box']]}, open(hb + '_box.json', 'w'))
            del z
        todo = tiles if tsl is None else tiles[tsl[0]:tsl[1]]
        todo = [t for t in todo if not os.path.exists(os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % t))]
        print('tiles: %d to bake (of %d)...' % (len(todo), len(tiles)), flush=True)
        k = 0
        for ti, tj, lo, hi in pool.imap_unordered(_tile, todo):
            k += 1
            print('  tile %d,%d  %.0f..%.0f m  [%d/%d]  %.0f s' % (ti, tj, lo, hi, k, len(todo), time.time() - T0), flush=True)
    write_index()
    return 0


def write_index():
    """the index over every box baked so far: the tiles on disk, each box's lagunas and streams (a later box's from its z_from)"""
    done = []
    for fn in os.listdir(os.path.join(OUT, 'tiles')):
        if fn.endswith('_w.z'):
            _, i, j, _w = fn.split('_')
            done.append((int(i), int(j)))
    done.sort(key=lambda t: (t[1], t[0]))
    lakes, lines, cells, mx = [], [], 0, 0.0
    for name, B in BOXES.items():
        hj = os.path.join(OUT, B['hydro'] + '.json')
        if not os.path.exists(hj):
            continue
        ex = json.load(open(hj, encoding='utf-8'))
        zf = B['z_from']
        lakes += [L for L in ex['lakes'] if L['z'] >= zf]
        lines += [S for S in ex['streams_lines'] if S['pts'][0][1] >= zf]
        cells += ex['streams_cells']
        mx = max(mx, ex['max_km2'])
    index = {'format': 'krator-ehighlands-ground', 'version': 1, 'from': 'biomes/ehighlands/tools/bake_region_ground.py',
             'frame': 'metres east (x) and south (z) of scale-model px %g,%g; y metres above sea level' % ORIGIN_PX,
             'origin_px': list(ORIGIN_PX), 'm_per_px': M, 'h_range': [H_LO, H_HI],
             'tile': {'size': TILE, 'cell': TCELL, 'n': int(round(TILE / TCELL)) + 1, 'clim_cell': CCELL, 'clim_n': int(round(TILE / CCELL)) + 1,
                      'i': [min(t[0] for t in done), max(t[0] for t in done)], 'j': [min(t[1] for t in done), max(t[1] for t in done)],
                      'list': [[i, j] for i, j in done]},
             'boxes': {k: {'i': list(v['i']), 'j': list(v['j'])} for k, v in BOXES.items()},
             'wide': json.load(open(os.path.join(OUT, 'wide.json'), encoding='utf-8')),
             'litho_palette': GB.PALETTE, 'layers': GB.LAYERS, 'seed': GB.SEED,
             'detail': {'note': 'the near ground adds the rubble the 16 m grid cannot hold (bake_ground.py rubble: 5 m over 240 m, 1.2 m over 50 m) at run time'},
             'lakes': lakes, 'streams_lines': lines,
             'streams': {'km2': GB.STREAM_KM2, 'cells': cells, 'max_km2': round(mx, 1)},
             'sites': site_bakes()}
    json.dump(index, open(os.path.join(OUT, 'index.json'), 'w', encoding='utf-8'), ensure_ascii=False)
    print('wrote godot/data/ehighlands-ground: %d tiles, %d lagunas, %d streams, %d settlement bakes' % (
        len(done), len(lakes), len(lines), len(index['sites'])))

if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
