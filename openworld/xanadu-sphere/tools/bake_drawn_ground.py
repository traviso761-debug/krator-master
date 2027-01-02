"""THE DRAWN WORLD'S GROUND (X1-C steps 3 and 4: openworld/xanadu-sphere/handoffs/01-TERRAIN-WORLD.md, "Next step").

    python openworld/xanadu-sphere/tools/bake_drawn_ground.py [--k=20]     bake -> godot/data/xanadu-drawn/ (git-ignored)
    python openworld/xanadu-sphere/tools/bake_drawn_ground.py --k=30 --out=xanadu-drawn-k30    another scale, beside it
    python openworld/xanadu-sphere/tools/bake_drawn_ground.py --check      the checks on the bake, each with its negative
    python openworld/xanadu-sphere/tools/bake_drawn_ground.py --terraces   only the terrace weights again, on the cached stages

The bake runs in three cached stages (stage_cache.py; openworld/xanadu-sphere/.cache, git-ignored): the drawn ground (about
15 minutes), the far data (each tile's climate and wet field, the wide layer: about 4), the trails and shores (about 1.5).
Each reruns only when a function it called, a constant those read, a file it opened or the stage before it changed, so an
edit to the trails reruns the last stage alone, and the tiles and index are written from them in seconds.
KRATOR_STAGE_CACHE=0 bakes without the cache.

The adopted world (world_map: 1:30 everywhere, Abora's lens k30L95k4, no held place, Erehwon's point drawn where it really is)
baked whole, in the region format krator/eh_region_ground.gd streams (bake_xanadu_ground.py's: index.json, wide_h.u16,
wide_clim.bin, tiles/t_I_J_{h,c,w}.z), so xanadu_open walks it (--drawn). At 1:30 the sphere's X1 box (800 x 680 km real)
draws as 32 x 28 km: six 16 km tiles at 16 m.

THE GROUND is the corridor's (bake_corridor.Drawn), over the whole box: each drawn cell's real ground averaged under it, drawn
by height version c about Lake Erehwon's level, its crests rounded; the lakes from the scale model's pixels, rounded and
wavered, their shores held just above the water; the rivers carved to their drawn beds. The real ground it averages is the X1
bake read once at 64 m (a 16 m drawn cell stands on 480 m of real ground: the 16 m tiles would alias, and reading them per
sample took the corridor minutes), the 128 m wide layer where no tile is baked, the scale model where the wide layer stops or
stands at its 9,000 m cap (bake_strip.far_land's rule).
THE CLIMATE AND THE WET FIELD are the real point's (the X1 wide layer's climate, the tiles' wet field).
THE WATER: the drawn lakes as rows of boxes (64 m deep, a box a run of wet cells) at their drawn levels, so the region's
lake_at and its water planes follow the drawn shore; the rivers as streams at their drawn beds, numbered by their ids in the
scale model (bake_corridor.RIVER_NUMBERS), never by their place in its list. The X1 lagunas and becks are left out: at 1:30 a
laguna draws a metre across.
THE TOWNS: each place's drawn point and the drawn ground there (index.json "towns"), so the open scene seats them on it.
THE TRAILS run on lines of their own (openworld/xanadu-sphere/trails.json, tools/lay_trail_lines.py), clear of what the game cuts
into this land later. The rim of Lake Erehwon is shaped round them: no valley is cut across one, no spur raised under it. And it
is shaped, as it always was, round the corridor's own routes between the towns, which the trails ran on until 2026-12-27
(index.json "routes"): every town and village was placed on what came of those. No bench is cut for a trail here: the game
cuts the ledges, after all else it cuts (godot/krator/trail_bench.gd).
"""
import json
import math
import os
import re
import sys
import time
import unicodedata
import zlib

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_corridor as BC              # noqa: E402  (bake_xanadu_ground reads --box= at import)
sys.argv = _argv
BS, XG, HS, WM = BC.BS, BC.XG, BC.HS, BC.WM

OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn')
REAL64 = os.path.join(XG.OUT, 'real64.npz')        # the X1 tiles read once at 64 m (a cache beside the X1 bake)
TILE, TCELL, CCELL = 16000.0, 16.0, 32.0
WCELL, WCCELL = 128.0, 256.0
WIDE_MARGIN = 60000.0                   # drawn metres of far land round the drawn X1 box (the rings reach out to 262 km)
LAKE_BAND = 64.0                        # drawn metres: a lake row's depth
LAKE_GAP = 2                            # cells: wet runs this close are one box
RIVER_W = 6.0                           # drawn metres (the strip's and the corridor's river ribbons)
RIVER_HALF = 16.0                       # drawn metres: the river's flat bed either side of its line, a cell (at 4 m the cells
                                        # beside the line stood 5 m up, and the ground interpolated between cells over the bed:
                                        # xanadu_open_test's rivers, 2026-12-05)
BANK_GRADE = 0.45                       # a river's bank rises this steeply off its bed (24 degrees)
SHORE_NEAR = 48.0                       # drawn metres of beach at BANK_GRADE round a lake
SHORE_RUN = 400.0                       # drawn metres: the longest stretch of steep shore kept (a lakeside hill; the owner, 2026-12-06)
SHORE_GENTLE = 0.5                      # the grade a longer stretch takes past its beach (27 degrees)
CALDERA_LEVEL = -520.0                  # Lake Erehwon's level: its rim is cut by valleys (the owner, 2026-12-06: Atitlan)
RIM_SLOPE = 0.9                         # the steepest ground on Lake Erehwon's rim near the water (42 degrees; the owner, 2026-12-07:
                                        # "this peak sticks out a bit too much and this cliff looks too steep")
ABORA_CRATER_R = 320.0                  # drawn metres: Mount Abora's crater, the rim's radius from the summit (the owner, 2026-12-07)
ABORA_CRATER_DEPTH = 170.0              # drawn metres: the crater's floor under the rim's mean
ABORA_BOWL = 1.8                        # the bowl's profile, (r / R) ** this: its wall at the rim about 1 (at 2.5 it stood at 2)
ABORA_FLANK = 1.0                       # the cone's steepest side (45 degrees), within ABORA_FLANK_R of the summit
ABORA_FLANK_R = 2400.0                  # drawn metres
ABORA_NOTCH = 130.0                     # drawn metres: the crater's floor at least this far under the rim's lowest notch
ABORA_LAKE_FREE = 8.0                   # drawn metres: the crater lake's level under the rim's lowest notch
ABORA_LAKE_MIN = 15.0                   # drawn metres: the least depth a crater lake is drawn at
ABORA_LAKE_FILL = 0.45                  # the share of the crater's depth to its lowest notch the lake fills (the owner, 2026-12-08:
                                        # "reduce fill of Abora's summit caldera, idk if this lake would be this full"; was full to 8 m under the notch)
POND_SPILL = 2.0                        # drawn metres: a pond whose level stands this far over its lowest bank is breached
POND_COLUMN = 10.0                      # drawn metres: check 12e, a pond this far over its lowest bank on the tiles stands as a column
POND_DRAIN = 50                         # cells: a breached pond this small is drained (the bigger ones are reported)
RIM_SLOPE_REACH = 1200.0                # drawn metres from the water the cap holds, fading out over the next 400 m

# LAKE EREHWON'S SOUTH RIM (the owner, 2026-12-08: "make the south shore of lake erewhon have some taller perpendicular ridges
# rising toward a parallel one forming the south caldera rim"): the ground between the rim's valleys raised into spurs that run
# up from the water, rising to a crest along the shore SOUTH_CREST_D back; past it the outer flank falls away
SOUTH_CREST_D = 2600.0                  # drawn metres from the water to the crest (it wavers 15% along the shore)
SOUTH_CREST_H = 520.0                   # drawn metres the crest is raised (it wavers: saddles and summits)
SOUTH_OUT = 1500.0                      # drawn metres over which the crest's outer flank falls back to the ground
SOUTH_ARC = 75.0                        # degrees either side of due south (+z) of the lake's centre, fading over 15 more
SPUR_L = 850.0                          # drawn metres of shoreline from one spur to the next
SPUR_SMOOTH = 500.0                     # drawn metres over which the nearest shore point's bearing is smoothed
SPUR_FLOOR = 0.3                        # the ground between two spurs, as a share of the crest profile's rise there
SPUR_CLEAR = (900.0, 1600.0)            # drawn metres round Erehwon's seat: its bench keeps its ground, the spurs rising past it
RIM_POND_TILT = 6.0     # metres: a rim pond whose banks rise more unevenly than this is drained, not raised whole (_south_rim)
VALLEY_GAP = 700.0                      # drawn metres: every stretch of the rim this near a valley's mouth (valleys 0.7-1.4 km apart)
VALLEY_LEN = (1300.0, 2400.0)           # drawn metres up from the mouth to the valley's head, by the valley's hash
VALLEY_HALF = (70.0, 140.0)             # drawn metres: the floor's half-width at the mouth (the fan a lake town sits on)
VALLEY_WALL = (0.55, 0.85)              # the valley's sides (29 to 40 degrees: the ridges between stand rough over them)
TRAIL_KEEP = 120.0                      # drawn metres: a rim valley ends this near a trail (the road runs above the towns)
VALLEY_FAN = 0.04                       # the floor's grade over the fan (its first 300 m), rising to 0.3 at the head
SHORE_STEEP = 1.0                     # a shore is steep where its land within 300 m holds a face over this slope (p75, 45 degrees)
BANK_NEAR, BANK_FAR = 64.0, 1.5         # drawn metres from the line, and the grade past it
RIVER_CUT = 8.0                         # drawn metres: the most a river's bed lies under the drawn ground along it
BANK_REACH = 600.0                      # drawn metres: the first banks' cap (a cliff where the cut ran past it; now the cones run to the ground)


# ------------------------------------------------------------------------------------------------------- the real ground
_R = {}


def _real64():
    """the X1 tiles at 64 m (each tile's 16 m heights averaged 4 x 4, its 32 m wet field 2 x 2): one array over the tiles' box"""
    if 'h' in _R:
        return _R
    idx = json.load(open(os.path.join(XG.OUT, 'index.json'), encoding='utf-8'))
    T = idx['tile']
    i0, i1 = T['i']
    j0, j1 = T['j']
    per = int(round(T['size'] / 64.0))
    src = os.path.join(XG.OUT, 'tiles')
    stamp = [os.path.getmtime(os.path.join(XG.OUT, 'index.json'))]
    if os.path.exists(REAL64):
        z = np.load(REAL64)
        if float(z['stamp'][0]) == stamp[0]:
            _R.update(h=z['h'], w=z['w'], x0=float(z['x0']), z0=float(z['z0']))
            return _R
    nx, nz = (i1 - i0 + 1) * per, (j1 - j0 + 1) * per
    H = np.full((nz, nx), np.nan, np.float32)
    Wt = np.zeros((nz, nx), np.float32)
    n, nc = int(T['n']), int(T['clim_n'])
    t0 = time.time()
    for k, (i, j) in enumerate(T['list']):
        base = os.path.join(src, 't_%d_%d_' % (i, j))
        q = np.frombuffer(zlib.decompress(open(base + 'h.z', 'rb').read()), '<u2').reshape(n, n)[:n - 1, :n - 1]
        h = q.astype(np.float32) / 65535.0 * (XG.H_HI - XG.H_LO) + XG.H_LO
        w = np.frombuffer(zlib.decompress(open(base + 'w.z', 'rb').read()), np.uint8).reshape(nc, nc)[:nc - 1, :nc - 1]
        a, b = (i - i0) * per, (j - j0) * per
        H[b:b + per, a:a + per] = h.reshape(per, 4, per, 4).mean(axis=(1, 3))
        Wt[b:b + per, a:a + per] = w.astype(np.float32).reshape(per, 2, per, 2).mean(axis=(1, 3))
        if k % 400 == 0:
            print('    real64 %d/%d (%.0f s)' % (k, len(T['list']), time.time() - t0), flush=True)
    # a block's centre: 1.5 samples of 16 m in from its corner
    x0, z0 = i0 * T['size'] + 24.0, j0 * T['size'] + 24.0
    np.savez(REAL64, h=H, w=Wt, x0=x0, z0=z0, stamp=np.array(stamp))
    _R.update(h=H, w=Wt, x0=x0, z0=z0)
    return _R


def _in_wide(xs, zs):
    b = json.load(open(os.path.join(XG.OUT, 'wide.json'), encoding='utf-8'))['box'] if 'wb' not in _R else _R['wb']
    _R['wb'] = b
    return (xs >= b[0]) & (xs <= b[2]) & (zs >= b[1]) & (zs <= b[3])


def real_h(xs, zs):
    """the real ground: the tiles at 64 m; the wide layer where no tile is; the scale model past the wide layer and over its cap"""
    xs, zs = np.asarray(xs, float).ravel(), np.asarray(zs, float).ravel()
    R = _real64()
    fi, fj = (xs - R['x0']) / 64.0, (zs - R['z0']) / 64.0
    ny, nx = R['h'].shape
    h = np.full(xs.shape, np.nan)
    m = (fi >= 0) & (fj >= 0) & (fi <= nx - 1) & (fj <= ny - 1)
    if m.any():
        H = R['h']
        fim, fjm = fi[m], fj[m]
        i0 = np.minimum(fim.astype(np.int32), nx - 2)
        j0 = np.minimum(fjm.astype(np.int32), ny - 2)
        fx, fz = fim - i0, fjm - j0
        h[m] = (H[j0, i0] * (1.0 - fx) + H[j0, i0 + 1] * fx) * (1.0 - fz) + (H[j0 + 1, i0] * (1.0 - fx) + H[j0 + 1, i0 + 1] * fx) * fz
    m = np.isnan(h)
    if m.any():
        h[m] = BS.wide_h(xs[m], zs[m])
    out = ~_in_wide(xs, zs)
    BS.wide_h(np.zeros(1), np.zeros(1))
    # each source at its own top: the tiles stop at XG.H_HI, the wide layer at its own range's (XG.H_HI until 2026-12-06).
    # Tested at the wide layer's top alone, the tiles' capped massif went through as a flat (1,218 m drawn, walls 700 m
    # tall round it: check 12 at 14.35)
    top = out | (~m & (h >= XG.H_HI - 1.0)) | (m & (h >= BS._WIDE['hi'] - 1.0))
    if top.any():
        mb = BS.model_base(xs[top], zs[top])
        h[top] = np.where(out[top], mb, np.maximum(h[top], mb))
    if out.any():
        h[out] = off_map(xs[out], zs[out], h[out])
    return h


OFF_MAP_BLUR = (0.0, 3.0, 6.0, 12.0, 24.0, 48.0)   # scale-model pixels: the blur at 0, 3, 6 ... px past the map's edge


def off_map(xs, zs, h):
    """past the scale model's own edge (its south edge at z 364 km real lies under the drawn tiles' last 3 km) the model's
    clamped sample repeats its edge row or column, drawn as straight ridges and plateaus running off the edge (the box's edge,
    2026-12-06): there the ground is the model at the clamped point blurred as far as the point lies past the edge (a pixel's
    blur a pixel out), a smooth slope off the edge in place of the edge's profile extruded"""
    if 'Eb' not in _R:
        BS.model_base(np.zeros(1), np.zeros(1))
        _R['Eb'] = [ndimage.gaussian_filter(BS._MODEL['E'], s, mode='nearest') for s in OFF_MAP_BLUR[1:]]
    ny, nx = _R['Eb'][0].shape
    px, py = XG.ORIGIN_PX[0] + xs / XG.M, XG.ORIGIN_PX[1] + zs / XG.M
    cx, cy = np.clip(px, 2, nx - 3), np.clip(py, 2, ny - 3)
    d = np.hypot(px - cx, py - cy)
    if not (d > 0).any():
        return h
    levels = [h] + [ndimage.map_coordinates(E, [cy, cx], order=1, mode='nearest') for E in _R['Eb']]
    lv = np.interp(d, OFF_MAP_BLUR, np.arange(len(OFF_MAP_BLUR), dtype=float))
    k = np.minimum(np.floor(lv).astype(int), len(levels) - 2)
    f = lv - k
    L = np.stack(levels)
    n = np.arange(d.size)
    return L[k, n] * (1.0 - f) + L[k + 1, n] * f


def real_w(xs, zs):
    R = _real64()
    return ndimage.map_coordinates(R['w'], [(np.asarray(zs) - R['z0']) / 64.0, (np.asarray(xs) - R['x0']) / 64.0], order=1,
                                   mode='constant', cval=0.0)


def real_clim(xs, zs):
    """the X1 wide layer's climate bytes at real points (rain, temperature, rock and its colour; the rock's class nearest)"""
    if 'c' not in _R:
        W = json.load(open(os.path.join(XG.OUT, 'wide.json'), encoding='utf-8'))
        nx, nz = W['c']['n']
        _R['c'] = np.fromfile(os.path.join(XG.OUT, 'wide_clim.bin'), np.uint8).reshape(nz, nx, 10)
        _R['cb'], _R['cc'] = W['box'], W['c']['cell']
    b, c = _R['cb'], _R['cc']
    fj, fi = (np.asarray(zs) - b[1]) / c, (np.asarray(xs) - b[0]) / c
    out = np.zeros(np.shape(xs) + (10,), np.uint8)
    for q in range(10):
        o = 0 if q == 2 else 1
        out[..., q] = np.clip(np.round(ndimage.map_coordinates(_R['c'][..., q].astype(np.float32), [fj, fi], order=o,
                                                                 mode='nearest')), 0, 255)
    return out


BS.real_h = real_h                      # drawn_real_h averages this ground
ROWS = 200                              # rows a block: the inverse map's Newton temporaries on 6 M cells took gigabytes, and the
                                        # bake ran out of memory beside other sessions' jobs (a 15 GB machine, 2026-12-05)
_drawn_real_h = BS.drawn_real_h


_POOL_ARG = None


def _aa_worker(r):
    S, Tt, W, offs, has_xz, MX, MZ, n_aa = _POOL_ARG
    Sr, Tr = S[r:r + ROWS], Tt[r:r + ROWS]
    sr, tr = Sr.ravel(), Tr.ravel()
    xc, zc = (MX[r:r + ROWS].ravel(), MZ[r:r + ROWS].ravel()) if has_xz else W.inverse(sr, tr)
    ja, jb, jc, jd = W.jacobian(xc, zc)
    det = ja * jd - jb * jc
    ix_u, ix_v, iz_u, iz_v = jd / det, -jb / det, -jc / det, ja / det
    acc = np.zeros(Sr.shape)
    for du in offs:
        for dv in offs:
            u, v = sr + du, tr + dv
            x, z = xc + ix_u * du + ix_v * dv, zc + iz_u * du + iz_v * dv
            f = W._F(x, z)
            bad = ((f[0] - u) ** 2 + (f[1] - v) ** 2) >= 1e-8
            if bad.any():
                x, z = x.copy(), z.copy()
                x[bad], z[bad] = W.inverse(u[bad], v[bad], x0=x[bad], z0=z[bad])
            acc += real_h(x, z).reshape(Sr.shape)
    return r, acc / float(n_aa * n_aa)


def _inv_worker(a):
    s, t, W, step = _POOL_ARG
    return a, W.inverse(s[a:a + step], t[a:a + step])


def _run_parallel(fn, items, arg):
    global _POOL_ARG
    import multiprocessing as mp
    from concurrent.futures import ThreadPoolExecutor
    if not items:
        return []
    workers = min(4, os.cpu_count() or 1)
    _POOL_ARG = arg
    try:
        if workers > 1 and len(items) > 1 and 'fork' in mp.get_all_start_methods():
            first = [fn(items[0])]
            with mp.get_context('fork').Pool(processes=workers) as pool:
                return first + pool.map(fn, items[1:])
        with ThreadPoolExecutor(max_workers=workers) as ex:
            return list(ex.map(fn, items))
    finally:
        _POOL_ARG = None


def drawn_real_h_blocks(M, S, Tt, n=None, wcells=None):
    n_aa = BS.AA_N if n is None else n
    wc = BS.AA_W if wcells is None else wcells
    W = getattr(M, 'W', None)
    if W is None or n_aa <= 1 or '--no-aa' in sys.argv:
        out = np.empty(S.shape)
        for r in range(0, S.shape[0], ROWS):
            out[r:r + ROWS] = _drawn_real_h(M, S[r:r + ROWS], Tt[r:r + ROWS], n, wc)
        return out
    _real64()
    BS.wide_h(np.zeros(1), np.zeros(1))
    off_map(np.array([-1e9]), np.array([-1e9]), np.zeros(1))
    W._start(np.zeros(1), np.zeros(1))
    offs = ((np.arange(n_aa) + 0.5) / n_aa - 0.5) * wc * BS.CELL
    has_xz = getattr(M, 'X', None) is not None and M.X.shape == S.shape
    out = np.empty(S.shape)
    arg = (S, Tt, W, offs, has_xz, getattr(M, 'X', None), getattr(M, 'Z', None), n_aa)
    for r, blk in _run_parallel(_aa_worker, list(range(0, S.shape[0], ROWS)), arg):
        out[r:r + ROWS] = blk
    return out


BS.drawn_real_h = drawn_real_h_blocks


def inverse_blocks(W, S, Tt):
    S, Tt = np.asarray(S, float), np.asarray(Tt, float)
    x, z = np.empty(S.size), np.empty(S.size)
    s, t = S.ravel(), Tt.ravel()
    if s.size <= 16384:
        return W.inverse(s, t)
    W._start(np.zeros(1), np.zeros(1))
    step = max(32768, (s.size + 7) // 8)
    for a, (xa, za) in _run_parallel(_inv_worker, list(range(0, s.size, step)), (s, t, W, step)):
        x[a:a + step], z[a:a + step] = xa, za
    return x, z


# ------------------------------------------------------------------------------------------------------- the drawn world
def _h01(*v):
    """a hash of integers in [0, 1) (splitmix64 steps): a valley's shape keyed by its mouth, not by draw order"""
    x = 0x9E3779B97F4A7C15
    for a in v:
        x = (x ^ (int(a) & 0xFFFFFFFFFFFFFFFF)) & 0xFFFFFFFFFFFFFFFF
        x = (x + 0x9E3779B97F4A7C15) & 0xFFFFFFFFFFFFFFFF
        x = ((x ^ (x >> 30)) * 0xBF58476D1CE4E5B9) & 0xFFFFFFFFFFFFFFFF
        x = ((x ^ (x >> 27)) * 0x94D049BB133111EB) & 0xFFFFFFFFFFFFFFFF
        x ^= x >> 31
    return (x >> 11) / float(1 << 53)


def drawn_towns(W):
    """every place's drawn point (s, t), by id"""
    out = []
    for tid, t in BC.towns().items():
        d = W.forward(np.array([t['x']]), np.array([t['z']]))[:, 0]
        out.append((tid, (float(d[0]), float(d[1]))))
    return out


VILLAGE_KINDS = ('lake-town', 'village', 'hamlet')
FARM_R = (250.0, 600.0)     # drawn metres: a village's farm ring, 200 m + 0.1 m a head, within these
FARM_RISE = 150.0           # drawn metres over the village's ground: the fields climb no higher
FARM_SLOPE = 0.7            # drawn slope: steeper ground round a village is left wild (a cliff, not a field)
FARM_PATCH = 160.0          # drawn metres: the hashed field-and-wild pattern's cell


def villages(W, seats=None):
    """the hamlets and villages (VILLAGE_KINDS) the terraces belong to: (id, (s, t), people), at SEATS (drawn_seats) when
    given"""
    out = []
    for tid, t in BC.towns().items():
        if t.get('kind') not in VILLAGE_KINDS:
            continue
        m = re.search(r'([\d,]+) people', t.get('note') or '')
        d = seats[tid] if seats is not None and tid in seats else W.forward(np.array([t['x']]), np.array([t['z']]))[:, 0]
        out.append((tid, (float(d[0]), float(d[1])), float(m.group(1).replace(',', '')) if m else 1000.0))
    return out


FARM_TRADES = ('xl.tea-terraces', 'xl.orchard', 'xl.saffron', 'xl.mulberry', 'xl.garden', 'xl.cocoa')   # 1.5x the ring


def farm_r(people, tid=''):
    """a village's farm ring: 200 m + 0.1 m a head within FARM_R, half as wide again for a village that lives by its crop"""
    return float(np.clip(200.0 + 0.1 * people, *FARM_R)) * (1.5 if tid in FARM_TRADES else 1.0)


# the drawn seats (the owner, 2026-12-07: "spread the towns"; "put one or two towns on the island, it's gotten huge"): the
# places round Lake Erehwon are built full size (world_map FOOT_R, HELD empty) on ground drawn at 1:30, and drawn where
# W.forward puts them their footprints overlapped in 25 pairs. The land is not too small (43.9 km of outer shore, 27 km
# wanted side by side): the towns crowd where the model's pins crowd. So the drawn layer seats them apart; their real
# positions (core/region/data/xan-tune.js, the sim's) stay
SEAT_SHORE = 400.0          # drawn metres: a place this near the water sits on the shore, kept in order along it
SEAT_GAP = 80.0             # drawn metres between two footprints
SEAT_ISLE = ('xl.stack', 'xl.lotus', 'xl.hot-bath', 'xl.pottery')   # seated on the island's coast, facing where they stood
                                        # (the west shore's crowd and the east's: the rim's 28.5 km of shore held 26 km of
                                        # footprints side by side, and more round its bends)
SEAT_FIXED = ('s57bkv9741',) + tuple(i for _n, i in BC.STOPS)   # Erehwon (the anchor) and the trails' stops stay put


def foot_r(tid, kind):
    """a place's footprint radius (world_map's, real metres: the places are built full size)"""
    import world_map as WM
    return WM.FOOT_R.get(tid, WM.FOOT_R_BY_KIND.get(kind, 500.0))


def _ring(mask, D, step=16.0):
    """the longest contour of MASK (smoothed over 64 m) in drawn metres, closed and resampled every STEP metres"""
    import contourpy
    g = contourpy.contour_generator(z=ndimage.gaussian_filter(mask.astype(np.float64), 4.0), line_type='Separate')
    L = max(g.lines(0.5), key=len)
    P = np.c_[D.s0 + L[:, 0] * D.cell, D.t0 + L[:, 1] * D.cell]
    if np.hypot(*(P[0] - P[-1])) > 1e-6:
        P = np.vstack([P, P[:1]])
    a = np.r_[0.0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    u = np.arange(0.0, a[-1], step)
    return np.c_[np.interp(u, a, P[:, 0]), np.interp(u, a, P[:, 1])], float(a[-1])


def _pava(y):
    """the nondecreasing sequence nearest Y (least squares: pool adjacent violators)"""
    v, w, n = [], [], []
    for x in y:
        v.append(float(x))
        w.append(1.0)
        n.append(1)
        while len(v) > 1 and v[-2] > v[-1]:
            tw = w[-2] + w[-1]
            v[-2] = (v[-2] * w[-2] + v[-1] * w[-1]) / tw
            w[-2] = tw
            n[-2] += n[-1]
            v.pop(), w.pop(), n.pop()
    return np.repeat(v, n)


def _relax(u0, g, fixed, Lr):
    """positions along a closed ring of length LR, in the order of U0 (sorted), each pair of neighbours at least G apart
    (G[a]: a to the next, round the ring), the FIXED ones held, the rest as near U0 as they can stand (least squares).
    The ring is cut at each fixed place (with none, opposite the widest gap) and each run between two cuts is a bounded
    isotonic fit of u - (the gaps before it)"""
    n = len(u0)
    u0 = np.asarray(u0, float)
    if n < 2:
        return u0.copy()
    fx = [a for a in range(n) if fixed[a]]
    if not fx:
        gaps = [(u0[(a + 1) % n] - u0[a]) % Lr for a in range(n)]
        a = int(np.argmax(gaps))
        order = [(a + 1 + q) % n for q in range(n)]
        base = u0[order[0]] - (gaps[a] - g[a]) / 2.0
        y = (u0[order] - base) % Lr
        G = np.r_[0.0, np.cumsum([g[order[q]] for q in range(n - 1)])]
        v = _pava(y - G)
        lo, hi = 0.0, Lr - g[a] - G[-1]
        v = np.clip(v - max(0.0, v[-1] - hi) + max(0.0, lo - v[0]), lo, hi) if hi >= lo else v
        out = np.empty(n)
        out[order] = (base + v + G) % Lr
        return out
    out = u0.copy()
    for q, f in enumerate(fx):
        f2 = fx[(q + 1) % len(fx)]
        run = []
        a = (f + 1) % n
        while a != f2:
            run.append(a)
            a = (a + 1) % n
        if not run:
            continue
        span = (u0[f2] - u0[f]) % Lr or Lr
        y = (u0[run] - u0[f]) % Lr
        G = np.r_[0.0, np.cumsum([g[run[k]] for k in range(len(run) - 1)])]
        lo, hi = g[f], span - g[run[-1]] - G[-1]
        v = np.clip(_pava(y - G), lo, max(lo, hi))
        out[run] = (u0[f] + v + G) % Lr
    return out


def drawn_seats(D, W):
    """every place's drawn seat (s, t), by id: W.forward's point, except on the drawn ground (D's box), where the places on
    Lake Erehwon's shore
    (their point within SEAT_SHORE of the water) keep their order along it and are pushed apart along it until no two
    footprints come within SEAT_GAP (the outer shore's places on its contour, SEAT_ISLE's on the island's, facing where they
    stood), each as far from the water as it stood; and the places inland of them pushed off any footprint they overlap.
    SEAT_FIXED stay. Returns (seats, report)"""
    seats = dict(drawn_towns(W))
    lake, rim = D.caldera_mask()
    if lake is None:
        return seats, {}
    T = BC.towns()
    c = D.cell
    ny, nx = D.H.shape
    dl = ndimage.distance_transform_edt(~lake) * c
    filled = ndimage.binary_fill_holes(lake)
    lab, n = ndimage.label(filled & ~lake)
    isle = lab == (1 + int(np.argmax(ndimage.sum(np.ones(lab.shape), lab, np.arange(1, n + 1))))) if n else np.zeros(lake.shape, bool)
    rings = {'rim': _ring(filled, D), 'isle': _ring(isle, D)}
    land_of = {'rim': ndimage.gaussian_filter((~filled).astype(np.float64), 6.0),
               'isle': ndimage.gaussian_filter(isle.astype(np.float64), 6.0)}

    def at(F, s, t):
        return float(ndimage.map_coordinates(F, [[(t - D.t0) / c], [(s - D.s0) / c]], order=1, mode='nearest')[0])

    _dw, (_wj, _wi) = ndimage.distance_transform_edt(D.wet, return_indices=True)

    def dry(v):
        """V, or the nearest dry cell's centre when V lies on water (an inland place pushed into a pond)"""
        i, j = int(round((v[0] - D.s0) / c)), int(round((v[1] - D.t0) / c))
        if not (0 <= i < nx and 0 <= j < ny) or not D.wet[j, i]:
            return tuple(float(x) for x in v)
        return (D.s0 + float(_wi[j, i]) * c, D.t0 + float(_wj[j, i]) * c)

    def landward(ring, s, t):
        F = land_of[ring]
        e = 8.0
        v = np.array([at(F, s + e, t) - at(F, s - e, t), at(F, s, t + e) - at(F, s, t - e)])
        return v / (np.hypot(*v) or 1.0)
    P = {}          # id: [ring or None, r, depth (from the water), fixed]
    for tid, (s, t) in seats.items():
        i, j = int(round((s - D.s0) / c)), int(round((t - D.t0) / c))
        if not (0 <= i < nx and 0 <= j < ny):
            continue
        r = foot_r(tid, T[tid].get('kind'))
        ring = None
        if tid in SEAT_ISLE:
            ring = 'isle'
        elif dl[j, i] <= SEAT_SHORE:
            ring = 'isle' if isle[j, i] else 'rim'
        P[tid] = [ring, r, max(float(dl[j, i]), 30.0) if tid not in SEAT_ISLE else 60.0, tid in SEAT_FIXED]
    # each shore place's arc position: its nearest point on its ring (the island's: the nearest to where it stood)
    u0 = {}
    for tid, (ring, _r, _d, _f) in P.items():
        if ring is None:
            continue
        R, _L = rings[ring]
        u0[tid] = float(np.argmin(np.hypot(R[:, 0] - seats[tid][0], R[:, 1] - seats[tid][1]))) * 16.0
    extra = {}      # (a, b): metres added to a pair's gap along its ring where their footprints still met
    report = {'rounds': 0, 'moved': {}}
    for rnd in range(40):
        new = dict(seats)
        for ring, (R, Lr) in rings.items():
            ids = sorted([k for k in u0 if P[k][0] == ring], key=lambda k: u0[k])
            if not ids:
                continue
            g = [P[a][1] + P[b][1] + SEAT_GAP + extra.get((a, b), 0.0) for a, b in zip(ids, ids[1:] + ids[:1])]
            if len(ids) == 1:
                g = [0.0]
            uu = _relax([u0[k] for k in ids], g, [P[k][3] for k in ids], Lr)
            for k, u in zip(ids, uu):
                if P[k][3]:
                    continue
                q = int(round(u / 16.0)) % len(R)
                s, t = R[q]
                nv = landward(ring, s, t)
                new[k] = (float(s + nv[0] * P[k][2]), float(t + nv[1] * P[k][2]))
        # inland places: kept where they were pushed, pushed again off any footprint they overlap
        for k, (ring, r, _d, fx) in P.items():
            if ring is None and k in report['moved']:
                new[k] = report['moved'][k]
        ids = list(P)
        bad = 0
        for qa in range(len(ids)):
            for qb in range(qa + 1, len(ids)):
                a, b = ids[qa], ids[qb]
                va, vb = np.array(new[a]), np.array(new[b])
                d = float(np.hypot(*(va - vb)))
                need = P[a][1] + P[b][1] + SEAT_GAP
                if d >= need - 0.5:
                    continue
                bad += 1
                deficit = need - d
                e = (vb - va) / (d or 1.0)
                ma = P[a][0] is None and not P[a][3]
                mb = P[b][0] is None and not P[b][3]
                if ma or mb:
                    # an inland place steps off (both: each half way)
                    if ma and mb:
                        new[a] = dry(va - e * deficit / 2.0)
                        new[b] = dry(vb + e * deficit / 2.0)
                    elif ma:
                        new[a] = dry(va - e * deficit)
                    else:
                        new[b] = dry(vb + e * deficit)
                    for k in (a, b):
                        if P[k][0] is None and not P[k][3]:
                            report['moved'][k] = new[k]
                elif P[a][0] is not None and P[b][0] is not None and P[a][0] == P[b][0]:
                    # two on one ring: the gap after the first of them (round the shorter way) widens by the deficit (the
                    # shore curves between them)
                    Lr = rings[P[a][0]][1]
                    ring_ids = sorted([k for k in u0 if P[k][0] == P[a][0]], key=lambda k: u0[k])
                    o = (a, b) if (u0[b] - u0[a]) % Lr <= Lr / 2.0 else (b, a)
                    nxt = ring_ids[(ring_ids.index(o[0]) + 1) % len(ring_ids)]
                    if P[o[0]][3] and not P[nxt][3]:
                        pass
                    extra[(o[0], nxt)] = extra.get((o[0], nxt), 0.0) + deficit + 5.0
                else:
                    # across the water (a rim place over the island's): the movable one slides along its ring, away
                    k = b if not P[b][3] and (P[b][0] == 'isle' or P[a][3]) else a
                    R, Lr = rings[P[k][0]]
                    q = int(round(u0[k] / 16.0)) % len(R)
                    tg = R[(q + 1) % len(R)] - R[q]
                    away = np.array(new[k]) - np.array(new[a if k == b else b])
                    u0[k] = (u0[k] + (deficit * 1.25 + 5.0) * (1.0 if np.dot(tg, away) >= 0 else -1.0)) % Lr
        report['rounds'] = rnd + 1
        seats_now = new
        if bad == 0:
            break
    report['overlaps'] = bad
    report['extra'] = extra
    report['moves'] = {k: [round(seats_now[k][0] - seats[k][0], 1), round(seats_now[k][1] - seats[k][1], 1)]
                       for k in P if math.hypot(seats_now[k][0] - seats[k][0], seats_now[k][1] - seats[k][1]) > 1.0}
    report['shore'] = {k: v[0] for k, v in P.items()}
    return seats_now, report


def slope_lower(G, slope, cell, passes=400):
    """G lowered to the highest surface of SLOPE under it (min-plus over the 8 neighbours until it settles): no cell stands
    more than SLOPE x the distance over any neighbour. Cells at +inf are no source (water); returns (G, passes)"""
    steps = [(dj, di, slope * cell * math.hypot(dj, di)) for dj in (-1, 0, 1) for di in (-1, 0, 1) if dj or di]
    it = 0
    for it in range(passes):
        G0 = G
        for dj, di, w in steps:
            Sh = np.full(G.shape, np.inf)
            a, b = G.shape
            Sh[max(dj, 0):a + min(dj, 0), max(di, 0):b + min(di, 0)] = G[max(-dj, 0):a + min(-dj, 0), max(-di, 0):b + min(-di, 0)]
            G = np.minimum(G, Sh + w)
        fin = np.isfinite(G0)
        if not fin.any() or float((G0[fin] - G[fin]).max()) < 0.01:
            break
    return G, it + 1


class World(BC.Drawn):
    """bake_corridor.Drawn over a given drawn box, with the lenses' own heights (Abora at 1:4 under version d) and graded
    river banks in place of the corridor's stamp"""
    lens = True
    stamp_rivers = False

    def terraces(self):
        """the terraced ground (the owner, 2026-12-06: "only terraces holding farms and orchards near hamlets and villages"):
        each village's farm ring (farm_r), its fields thinning outward on a hashed pattern of FARM_PATCH cells (field or
        wild ground), up to FARM_RISE over the village and on slopes under FARM_SLOPE. The corridor's mask (every gentle
        slope within 8 km real of a lake town, and Theodiga's terrace country) drew terraces over whole hillsides"""
        c = self.cell
        nz, nx = self.H.shape
        gz, gx = np.gradient(self.H, c)
        sl = np.hypot(gx, gz)
        f = max(1, int(round(FARM_PATCH / c)))
        cj, ci = nz // f + 2, nx // f + 2
        g0i, g0j = int(math.floor(self.s0 / FARM_PATCH)), int(math.floor(self.t0 / FARM_PATCH))
        N = np.array([[_h01(g0i + i, g0j + j, 0x7e44) for i in range(ci)] for j in range(cj)])
        jj, ii = np.mgrid[0:nz, 0:nx]
        noise = ndimage.map_coordinates(N, [jj / f, ii / f], order=1)
        del jj, ii
        out = np.zeros(self.H.shape)
        for tid, (s, t), people in villages(self.W, getattr(self, 'seats', None)):
            r = farm_r(people, tid)
            i, j = (s - self.s0) / c, (t - self.t0) / c
            if not (-r / c < i < nx + r / c and -r / c < j < nz + r / c):
                continue
            a0, a1 = max(int(i - r / c) - 1, 0), min(int(i + r / c) + 2, nx)
            b0, b1 = max(int(j - r / c) - 1, 0), min(int(j + r / c) + 2, nz)
            if a1 <= a0 or b1 <= b0:
                continue
            win = (slice(b0, b1), slice(a0, a1))
            d = np.hypot(self.S[win] - s, self.T[win] - t) / r
            h0 = float(ndimage.map_coordinates(self.H, [[min(max(j, 0), nz - 1)], [min(max(i, 0), nx - 1)]], order=1)[0])
            ring = 1.0 - _ss((d - 0.7) / 0.3)
            fields = _ss((0.8 - 0.6 * d - noise[win]) / 0.08)
            rise = 1.0 - _ss((self.H[win] - h0 - FARM_RISE * 0.8) / (FARM_RISE * 0.2))
            steep = 1.0 - _ss((sl[win] - FARM_SLOPE * 0.85) / (FARM_SLOPE * 0.15))
            out[win] = np.maximum(out[win], ring * fields * rise * steep)
        return np.where(self.wet, 0.0, out)
    defer_shores = False    # the bake grades the shores after the trails (bake(): a shore's cones are held under each trail)

    def __init__(self, k, cell, box):
        self.k, self.cell = k, cell
        self.W = BC.world(k)
        self.s0, self.t0 = box[0], box[1]
        s = np.arange(box[0], box[2] + cell * 0.5, cell)
        t = np.arange(box[1], box[3] + cell * 0.5, cell)
        self.S, self.T = np.meshgrid(s, t)

    def u_to_x(self, S, Tt):
        x, z = inverse_blocks(self.W, S, Tt)
        return x, z, np.ones(x.shape)

    def _water_v(self):
        """one level a lake (its water is a plane): the median of its cells' drawn levels, which a lens's weight varies"""
        lab, n = ndimage.label(self.wet)
        full = np.full(self.wet.shape, np.nan)
        full[self.wet] = self.v(self.level[self.wet], self.X[self.wet], self.Z[self.wet])
        med = np.asarray(ndimage.median(np.nan_to_num(full), lab, index=np.arange(1, n + 1)))
        return med[lab[self.wet] - 1]

    def bake(self):
        super().bake()
        # FLOOD_LAKES' basins taken into their water and their outlines rounded (Lake Qiblai's bite), before the banks
        fb_scale = max(1.0, 20.0 / float(self.k))
        for nm, na, nd, nf in flood_basins(self.H, self.wet, self.L, self.cell, self.s0, self.t0,
                                           lakes=flood_lakes_for(self.W), reach=FLOOD_REACH * fb_scale, round_m=FLOOD_ROUND * fb_scale):
            print('  %s: %d hollows flooded, %d cells of water added, %d dropped (the outline rounded)' % (nm, nf, na, nd))
        # the lake's bed under its one level (inside the lens a cell's own version could stand over the lake's median)
        w = self.wet
        self.H[w] = np.minimum(self.H[w], self.L[w] - 0.5)
        # the dry basins beside the lakes filled to a shore (dry_basins), before the shores, the beds and the trails
        if w.any():
            rm = np.zeros(w.shape, bool)
            for r in getattr(self, 'rivers', []) or []:
                p = np.array(r['pts'] if isinstance(r, dict) else r, float)
                if p.ndim != 2 or len(p) < 2:
                    continue
                n_ = max(2, int(np.hypot(*(p[-1, :2] - p[0, :2])) / self.cell) * 2 + len(p) * 2)
                t_ = np.linspace(0, len(p) - 1, n_)
                ps = np.stack([np.interp(t_, np.arange(len(p)), p[:, 0]), np.interp(t_, np.arange(len(p)), p[:, 1])], 1)
                jj = np.round((ps[:, 1] - self.t0) / self.cell).astype(int)
                ii = np.round((ps[:, 0] - self.s0) / self.cell).astype(int)
                k_ = (jj >= 0) & (jj < w.shape[0]) & (ii >= 0) & (ii < w.shape[1])
                rm[jj[k_], ii[k_]] = True
            up = dry_basins(self.H, w, self.L, self.cell, rm)
            if up.any():
                print('  the dry basins under a lake\'s level: %d cells lifted, up to %.1f m' % (int((up > 0.5).sum()), float(up.max())))
                self.H += up
        if not self.defer_shores:
            self._shores()
        self._seat_beds()
        self._banks()
        return self

    def _seat_beds(self):
        """each river's bed held to at most RIVER_CUT under the drawn ground along its line, then kept falling downstream
        (a running minimum: where the ground rises across its course the river still cuts through). The drawn ground is
        real ground averaged over a cell's 480 m, which fills a real gorge, while the bed is the gorge's own: beds hundreds of
        metres under the ground cut banks a kilometre wide, planar fans off the cascades (the 2026-12-06 hillshades)"""
        for r in self.rivers:
            p = np.array(r['pts'], float)
            fi, fj = (p[:, 0] - self.s0) / self.cell, (p[:, 1] - self.t0) / self.cell
            inside = (fi >= 0) & (fi <= self.H.shape[1] - 1) & (fj >= 0) & (fj <= self.H.shape[0] - 1)
            g = np.where(inside, ndimage.map_coordinates(self.H, [fj, fi], order=1, mode='nearest'), -np.inf)
            b = np.minimum.accumulate(np.maximum(p[:, 2], g - RIVER_CUT))
            r['pts'] = [[float(a), float(c), float(e)] for a, c, e in zip(p[:, 0], p[:, 1], b)]

    def _banks(self):
        """the rivers' valleys: a bed RIVER_HALF either side of the line at its drawn bed less 0.6 m, then a bank rising at
        BANK_GRADE, by the Euclidean distance to the line (only ever lowering the ground). The corridor's 3-cell stamp drew a
        toothed trench at 16 m cells, and where the drawn ground (480 m of real ground averaged) stands far over a river's real
        bed, a slot with walls (the first drawn-world shots, 2026-12-05)"""
        ny, nx = self.H.shape
        bed = np.full(self.H.shape, np.inf)
        for r in self.rivers:
            p = np.array(r['pts'], float)
            for a in range(len(p) - 1):
                n = max(2, int(math.hypot(p[a + 1, 0] - p[a, 0], p[a + 1, 1] - p[a, 1]) / (self.cell * 0.25)) + 1)
                f = np.linspace(0.0, 1.0, n)
                s = p[a, 0] + (p[a + 1, 0] - p[a, 0]) * f
                t = p[a, 1] + (p[a + 1, 1] - p[a, 1]) * f
                b = p[a, 2] + (p[a + 1, 2] - p[a, 2]) * f
                i = np.round((s - self.s0) / self.cell).astype(int)
                j = np.round((t - self.t0) / self.cell).astype(int)
                m = (i >= 0) & (i < nx) & (j >= 0) & (j < ny)
                np.minimum.at(bed, (j[m], i[m]), b[m])
        line = np.isfinite(bed)
        if not line.any():
            return
        # each line cell at the lowest bed within two cells along it: on a cascade (a river falling tens of metres in a few
        # cells, as into a lake) the ground interpolated between cells otherwise stands on the bed upstream
        bed = np.where(line, ndimage.minimum_filter(bed, size=5, mode='nearest'), np.inf)
        self.river_d = ndimage.distance_transform_edt(~line) * self.cell     # metres to the nearest line (bake: the benches)
        self.H = np.minimum(self.H, self.bank_envelope(bed, line))

    def bank_envelope(self, bed, line):
        """the lower envelope of the banks' cones: every line cell's bed less 0.6 m, flat RIVER_HALF either side, then rising
        at BANK_GRADE near the water and BANK_FAR past it, the lowest of them all at each cell until it meets the ground. The
        nearest line cell's bed alone creased the banks wherever the nearest cell changed along a falling river, fans of
        ridges and a toothed rim (the Theodiga shot, 2026-12-06)"""
        P = np.where(line, bed - 0.6, np.inf).astype(np.float32)
        r = max(1, int(round(RIVER_HALF / self.cell)))
        P = ndimage.minimum_filter(P, size=2 * r + 1, mode='nearest')
        return self.cone_envelope(P, self.river_d, BANK_NEAR)

    def _shores(self, floor=None):
        """the lakes' shores graded as the rivers' banks: the land held under the lower envelope of cones from every wet
        cell, 0.31 m over its lake's level, at BANK_GRADE for the first SHORE_NEAR (a beach) and BANK_FAR past it. Where the
        averaged ground stands far over a lake (a real steep shore, its heights at the world's x5.5) the lake sat in a pit
        with walls a hundred metres tall, their foot the wet mask's lumps: a row of teeth along the water (Girin and
        Barait's lake, 2026-12-06)"""
        if not self.wet.any():
            return
        P = np.where(self.wet, self.L + 0.31, np.inf).astype(np.float32)
        d = ndimage.distance_transform_edt(~self.wet) * self.cell
        E = self.cone_envelope(P, d, SHORE_NEAR)
        if floor is not None:
            E = np.maximum(E, floor)          # never under a trail's bench and its spur (FLOOR)
        land = ~self.wet
        self.H[land] = np.minimum(self.H[land], E[land])

    def _gentle_shores(self, floor=None):
        """no long stretch of steep shore (the owner, 2026-12-06: a lakeside hill or mountain may have a steep shore, a long
        stretch may not). Graded at 1.5 past its beach, a lake lying a hundred metres and more under its land stood in faces
        steeper than 45 degrees along 17% of its shore, for up to 1.6 km. Each steep stretch longer than SHORE_RUN is
        graded again from its water at SHORE_GENTLE, except SHORE_RUN of it round each summit within 300 m of the water
        (the hill keeps its face); the regrading fades out over 200 m toward a kept hill, and never cuts under FLOOR"""
        if not self.wet.any():
            return
        c = self.cell
        edge, steep, lab, length, near, d = steep_shores(self.H, self.wet, c)
        long_ = steep & (length[lab] > SHORE_RUN)
        if not long_.any():
            return
        nl = self.L[near[0], near[1]]
        r = int(round(200.0 / c))
        peak = (self.H >= ndimage.maximum_filter(self.H, size=2 * r + 1) - 1e-6) & ~self.wet & (d < 300.0) & (self.H - nl > 60.0)
        pj, pi = np.nonzero(peak)
        ej, ei = near[0][pj, pi], near[1][pj, pi]
        at = long_[ej, ei]
        keep = np.zeros(self.H.shape, bool)
        if at.any():
            seed = np.zeros(self.H.shape, bool)
            seed[ej[at], ei[at]] = True
            keep = long_ & (ndimage.distance_transform_edt(~seed) * c < SHORE_RUN * 0.4)
        gentle = long_ & ~keep
        if not gentle.any():
            return
        P = np.where(gentle, self.L + 0.31, np.inf).astype(np.float32)
        dg = ndimage.distance_transform_edt(~gentle) * c
        E = self.cone_envelope(P, dg, SHORE_NEAR, far=SHORE_GENTLE)
        if floor is not None:
            E = np.maximum(E, floor)
        dk = ndimage.distance_transform_edt(~keep) * c if keep.any() else np.full(self.H.shape, 1e9)
        w = np.clip((dk - dg) / 200.0 + 0.5, 0.0, 1.0)
        w = w * w * (3.0 - 2.0 * w)
        # the cut taken down from the ground, not the cone put in its place: the cone alone drew a plane faceted every 22.5
        # degrees through the hillside; smoothed over 48 m the cut keeps the hill's own small relief, and it fades out from
        # 300 m to 800 m from the water, so the hill above stands as it stood (the cone kept cutting a kilometre in)
        u = np.clip((dg - 300.0) / 500.0, 0.0, 1.0)
        cut = w * (1.0 - u * u * (3.0 - 2.0 * u)) * np.maximum(self.H - E, 0.0)
        cut = np.maximum(ndimage.gaussian_filter(cut, 48.0 / c), 0.0)
        Hn = self.H - cut
        if floor is not None:
            Hn = np.maximum(Hn, np.minimum(floor, self.H))
        land = ~self.wet
        self.H[land] = Hn[land]
        print('  the shores: %.0f m of steep shore in stretches over %.0f m graded at %.2f, %.0f m kept round %d summits' % (
            gentle.sum() * c * 1.1, SHORE_RUN, SHORE_GENTLE, keep.sum() * c * 1.1, int(at.sum())), flush=True)

    def _abora_caldera(self):
        """Mount Abora an extinct caldera cone (the owner, 2026-12-07: "can we make mt abora into an extinct caldera cone"):
        under its lens it stood a spire, 1,134 m on sides of 2 near its top. Its sides are held under ABORA_FLANK (lowering
        only, the island's own ground the source), then its top is taken off at ABORA_CRATER_R from the
        summit (the radius wavers by a hash, one crater, not a circle): inside, a bowl from the rim's own height at each
        bearing down to a floor ABORA_CRATER_DEPTH under the rim's mean (ABORA_NOTCH under its lowest notch), flat in the middle and steepening to the rim; the
        rim's crest rounded; the flanks as they were. A crater lake fills the bowl to ABORA_LAKE_FREE under the rim's lowest
        notch (it never spills), when that leaves it ABORA_LAKE_MIN deep. Records self.abora (centre, rim, floor, lake level)"""
        self.abora = None
        lake, _rim = self.caldera_mask()
        if lake is None:
            return
        lab, n = ndimage.label(ndimage.binary_fill_holes(lake) & ~lake)
        if not n:
            return
        isle = lab == (1 + int(np.argmax(ndimage.sum(np.ones(lab.shape), lab, np.arange(1, n + 1)))))
        c = self.cell
        ny, nx = self.H.shape
        j, i = np.unravel_index(int(np.argmax(np.where(isle & ~self.wet, self.H, -1e9))), self.H.shape)
        sc, tc = self.s0 + i * c, self.t0 + j * c
        h_top = float(self.H[j, i])
        # the cone: the island's ground round the summit held under ABORA_FLANK (lowering only; under the lens its top stood
        # on sides of 2), rounded where the cut met the slope
        kk = int(math.ceil(ABORA_FLANK_R / c))
        wf = (slice(max(j - kk, 0), min(j + kk + 1, ny)), slice(max(i - kk, 0), min(i + kk + 1, nx)))
        Hf = self.H[wf]
        Gf, _itf = slope_lower(np.where(self.wet[wf] | ~isle[wf], np.inf, Hf), ABORA_FLANK, c)
        cutf = np.where(np.isfinite(Gf) & isle[wf] & ~self.wet[wf], np.maximum(Hf - Gf, 0.0), 0.0)
        cutf = np.where(self.wet[wf] | ~isle[wf], 0.0, ndimage.gaussian_filter(cutf, 2.5))
        self.H[wf] = Hf - cutf
        # the crater round the cone's top as it now stands (the spire leaned: round the old summit the rim stood lopsided)
        j, i = np.unravel_index(int(np.argmax(np.where(isle & ~self.wet, self.H, -1e9))), self.H.shape)
        sc, tc = self.s0 + i * c, self.t0 + j * c
        k = int(math.ceil((ABORA_CRATER_R * 1.6) / c))
        win = (slice(max(j - k, 0), min(j + k + 1, ny)), slice(max(i - k, 0), min(i + k + 1, nx)))
        H = self.H[win]
        ds, dt = self.S[win] - sc, self.T[win] - tc
        r = np.hypot(ds, dt)
        th = np.arctan2(dt, ds)
        hs = [_h01(int(round(sc)), int(round(tc)), q) for q in range(4)]
        Rc = ABORA_CRATER_R * (1.0 + 0.08 * np.sin(3.0 * th + 2 * math.pi * hs[0]) + 0.05 * np.sin(5.0 * th + 2 * math.pi * hs[1]))
        # the rim's height at each cell's bearing: the ground (as it stood) where that bearing meets the rim
        rs, rt = sc + Rc * np.cos(th), tc + Rc * np.sin(th)
        Hr = ndimage.map_coordinates(self.H, [(rt - self.t0) / c, (rs - self.s0) / c], order=1, mode='nearest')
        bt = np.linspace(-math.pi, math.pi, 360, endpoint=False)
        Rb = ABORA_CRATER_R * (1.0 + 0.08 * np.sin(3.0 * bt + 2 * math.pi * hs[0]) + 0.05 * np.sin(5.0 * bt + 2 * math.pi * hs[1]))
        Hb = ndimage.map_coordinates(self.H, [(tc + Rb * np.sin(bt) - self.t0) / c, (sc + Rb * np.cos(bt) - self.s0) / c], order=1)
        rim_mean, rim_low = float(Hb.mean()), float(Hb.min())
        floor = min(rim_mean - ABORA_CRATER_DEPTH, rim_low - ABORA_NOTCH)
        u = np.clip(r / Rc, 0.0, 1.0)
        bowl = floor + (Hr - floor) * u ** ABORA_BOWL
        Hn = np.where(r < Rc, np.minimum(H, bowl), H)
        # the crest rounded over a band either side of the rim (the bowl met the flank in an edge)
        w = np.clip(1.0 - np.abs(r - Rc) / 90.0, 0.0, 1.0)
        Hn = (1.0 - w) * Hn + w * np.minimum(Hn, ndimage.gaussian_filter(Hn, 2.0))
        self.H[win] = np.where(self.wet[win], H, Hn)
        # the rim's lowest notch as it now stands (the crest's rounding lowers it): each of 72 bearings' highest ground
        G = self.H[win]
        for q in range(72):
            a = -math.pi + q * 2 * math.pi / 72
            m = (np.abs(np.angle(np.exp(1j * (th - a)))) < math.pi / 72) & (r <= 1.6 * ABORA_CRATER_R)
            if m.any():
                rim_low = min(rim_low, float(G[m].max()))
        level = min(rim_low - ABORA_LAKE_FREE, floor + ABORA_LAKE_FILL * (rim_low - floor))
        lake_cells = 0
        if level - floor >= ABORA_LAKE_MIN:
            inn = (r < Rc) & (self.H[win] < level)
            lab2, n2 = ndimage.label(inn)
            if n2:
                q = lab2[j - win[0].start, i - win[1].start] or (1 + int(np.argmax(ndimage.sum(np.ones(lab2.shape), lab2, np.arange(1, n2 + 1)))))
                inn = lab2 == q
                self.wet[win] |= inn
                Lw = self.L[win]
                Lw[inn] = level
                lake_cells = int(inn.sum())
        self.abora = {'centre': [round(sc, 1), round(tc, 1)], 'top_was': round(h_top, 1), 'rim_mean': round(rim_mean, 1),
                      'rim_low': round(rim_low, 1), 'floor': round(floor, 1), 'r': ABORA_CRATER_R,
                      'lake_level': round(level, 1) if lake_cells else None, 'lake_cells': lake_cells}
        print('  Mount Abora a caldera cone: the summit %.0f m taken off at %.0f m round (%.0f, %.0f); the rim %.0f m (lowest %.0f), '
              'the floor %.0f m; a crater lake of %d cells at %s m' % (h_top, ABORA_CRATER_R, sc, tc, rim_mean, rim_low, floor,
                                                                       lake_cells, ('%.0f' % level) if lake_cells else '-'), flush=True)

    def _drain_breached(self):
        """the ponds the cuts breached drained (the owner, 2026-12-07, on the RTX shots: "this peak sticks out"): a pond of
        POND_DRAIN cells or fewer whose level stands POND_SPILL over its lowest bank would spill, and drawn it stood as a pale
        column over its banks (two cells 55 m over the ground 500 m west of Sitaq, the valleys and shores cut round them and
        never under water). Its water goes and its ground comes down to its banks' median (never up). Lake Erehwon is never drained"""
        lake, _rim = self.caldera_mask()
        other = self.wet & ~lake if lake is not None else self.wet.copy()
        lab, n = ndimage.label(other)
        drained, big, cells = 0, 0, 0
        for q, sl_ in enumerate(ndimage.find_objects(lab), 1):
            s2 = tuple(slice(max(a.start - 1, 0), a.stop + 1) for a in sl_)
            comp = lab[s2] == q
            ring = ndimage.binary_dilation(comp, np.ones((3, 3), bool)) & ~self.wet[s2]
            if not ring.any():
                continue
            lv = float(np.nanmedian(self.L[s2][comp]))
            if lv - float(self.H[s2][ring].min()) <= POND_SPILL:
                continue
            if comp.sum() > POND_DRAIN:
                big += 1
                continue
            Hs, Ws, Ls = self.H[s2], self.wet[s2], self.L[s2]
            # (only ever down: a pond in a hollow under its banks, as in a trail's cutting, keeps its floor; raised to the banks'
            # median it filled the Erehwon-Theodiga trail's cutting 64 m deep for 250 m)
            Hs[comp] = np.minimum(Hs[comp], float(np.median(Hs[ring])))
            Ws[comp] = False
            Ls[comp] = np.nan
            drained += 1
            cells += int(comp.sum())
        print('  %d breached ponds drained (%d cells); %d bigger left' % (drained, cells, big), flush=True)

    def _south_rim(self, paths=()):
        """Lake Erehwon's south rim (SOUTH_CREST_D): on the rim within SOUTH_ARC of due south of the lake's centre (by each
        cell's nearest shore point), the ground raised by a crest profile, rising from the water to SOUTH_CREST_H at the crest
        and falling over SOUTH_OUT outside it, times a spur profile along the shore: ridges every SPUR_L metres of shoreline
        (each cell takes the arc length of its nearest shore point, so a ridge runs straight out from the water, perpendicular
        to the shore), their crests rounded, the ground between them held at SPUR_FLOOR of the crest profile, each ridge's
        height and line wavering; the spurs merge into the crest over its last 700 m. (The first pass took the spurs from the
        rim valleys' cut: those cuts are bowls, and the spurs came out as round pockmarks, 2026-12-09.) It only raises; it
        fades out round other water, rivers (their notches through the crest), the trails, and Erehwon's seat (SPUR_CLEAR),
        each over a wide ease, so no fade cuts a groove"""
        lake, rim = self.caldera_mask()
        if lake is None:
            return
        c = self.cell
        dl, (nj, ni) = ndimage.distance_transform_edt(~lake, return_indices=True)
        dl = dl * c
        lj, li = np.nonzero(lake)
        cj, ci = float(lj.mean()), float(li.mean())
        th = np.arctan2(ni - ci, nj - cj)               # the nearest shore point's bearing: 0 due south (+z), +-pi north
        del nj, ni
        # the nearest shore point jumps where the shore is jagged (a cove, a point): its bearing, smoothed over SPUR_SMOOTH,
        # so no spur is creased along the seams between two shore points' reaches
        sg = SPUR_SMOOTH / c
        th = np.arctan2(ndimage.gaussian_filter(np.sin(th), sg), ndimage.gaussian_filter(np.cos(th), sg))

        def ss(x):
            x = np.clip(x, 0.0, 1.0)
            return x * x * (3.0 - 2.0 * x)
        a = np.abs(np.degrees(th))
        other = self.wet & ~lake
        w = (1.0 - ss((a - SOUTH_ARC) / 15.0)) * ((rim & ~self.wet) | (other & ndimage.binary_dilation(rim, iterations=2)))
        if not (w > 0).any():
            return
        # the arc length along the south shore by bearing: on the shore's outline smoothed (each 1-degree bearing's median
        # radius from the lake's centre, averaged over 9 degrees), so the coves do not lengthen it
        edge = lake & ~ndimage.binary_erosion(lake)
        ej, ei = np.nonzero(edge)
        phi = np.arctan2(ei - ci, ej - cj)
        rad = np.hypot(ei - ci, ej - cj) * c
        bins = np.radians(np.arange(-(SOUTH_ARC + 20.0), SOUTH_ARC + 21.0, 1.0))
        k = np.searchsorted(bins, phi) - 1
        rb = np.array([np.median(rad[k == b]) if (k == b).any() else np.nan for b in range(len(bins) - 1)])
        bc = 0.5 * (bins[:-1] + bins[1:])
        ok = ~np.isnan(rb)
        rb = np.interp(bc, bc[ok], rb[ok])
        rb = np.convolve(np.pad(rb, 4, mode='edge'), np.ones(9) / 9.0, mode='valid')
        seg = np.hypot(rb[1:] * np.diff(bc), np.diff(rb))
        arc = np.concatenate([[0.0], np.cumsum(seg)])
        s_arc = np.interp(th, bc, arc)
        dc = SOUTH_CREST_D * (1.0 + 0.10 * np.sin(5.0 * th + 1.3) + 0.05 * np.sin(11.0 * th + 0.4))
        hc = SOUTH_CREST_H * (1.0 + 0.16 * np.sin(7.0 * th + 2.1) + 0.09 * np.sin(17.0 * th + 0.9))
        r = np.clip(dl / dc, 0.0, None)
        up = np.where(r <= 1.0, hc * np.power(np.minimum(r, 1.0), 1.15), hc * (1.0 - ss((dl - dc) / SOUTH_OUT)))
        # the spacing wanders (1.3 + 0.6 rad of phase over 1.1 and 0.53 km of shore: spurs from ~500 to ~1300 m apart), each
        # spur bends as it climbs, and its height varies from 0.55 to 1 of the profile, so the rim is not a comb
        ph = (2.0 * np.pi * s_arc / SPUR_L + 0.9 * np.sin(s_arc / 1700.0 + 0.6) + 1.3 * np.sin(s_arc / 1100.0 + 2.0)
              + 0.6 * np.sin(s_arc / 530.0 + 0.3) + 0.45 * np.sin(dl / 900.0 + s_arc / 2300.0) + 0.3 * np.sin(dl / 430.0 + s_arc / 800.0))
        g = np.power(0.5 + 0.5 * np.cos(ph), 0.7)       # rounded crests, narrower valleys between
        amp = 0.55 + 0.45 * (0.5 + 0.5 * np.sin(s_arc / SPUR_L * 2.3 + 1.1)) * (0.75 + 0.25 * np.sin(s_arc / 2900.0 + 0.4))
        mix = ss((dl - (dc - 700.0)) / 700.0)
        sp = SPUR_FLOOR + (1.0 - SPUR_FLOOR) * g * amp
        up = up * (sp + (1.0 - sp) * mix)
        del s_arc, ph, g, amp, sp, mix
        w = w * ss((self.river_d - RIVER_HALF - 150.0) / 700.0)
        tmask = np.zeros(self.H.shape, bool)
        ny, nx = self.H.shape
        for P_, _h in paths:
            tmask[np.clip(np.round((P_[:, 1] - self.t0) / c).astype(int), 0, ny - 1),
                  np.clip(np.round((P_[:, 0] - self.s0) / c).astype(int), 0, nx - 1)] = True
        if tmask.any():
            w = w * ss((ndimage.distance_transform_edt(~tmask) * c - 120.0) / 600.0)
        er = getattr(self, 'seats', {}).get('s57bkv9741')
        if er is not None:
            jj, ii = np.mgrid[0:ny, 0:nx]
            de = np.hypot(self.s0 + ii * c - er[0], self.t0 + jj * c - er[1])
            w = w * ss((de - SPUR_CLEAR[0]) / (SPUR_CLEAR[1] - SPUR_CLEAR[0]))
            del jj, ii, de
        lift = w * up
        # the ponds on the rim rise with it, whole: each pond's floor and level by the least lift on its banks, so its water
        # stays held and flat (a fade round each pond punched a hole in the spurs)
        lab, n_p = ndimage.label(other & (lift > 0.0))
        n_up, n_dry = 0, 0
        for k_p, sl in enumerate(ndimage.find_objects(lab), start=1):
            if sl is None:
                continue
            sl2 = tuple(slice(max(q.start - 2, 0), q.stop + 2) for q in sl)
            comp = lab[sl2] == k_p
            bank = ndimage.binary_dilation(comp, np.ones((3, 3), bool)) & ~self.wet[sl2]
            lk = float(lift[sl2][bank].min()) if bank.any() else 0.0
            if bank.any() and float(lift[sl2][bank].max()) - lk > RIM_POND_TILT:
                # a pond the rim tilts (its banks raised unevenly, onto a spur's flank) is drained and rises with the ground: raised
                # whole by its least bank it stood as a perched pool 10 to 78 m over its lowest bank (11 of them, the --check)
                self.wet[sl2][comp] = False
                self.L[sl2][comp] = np.nan
                n_dry += 1
                continue
            lw = lift[sl2]
            lw[comp] = lk
            self.L[sl2][comp] += lk
            n_up += 1 if lk > 1.0 else 0
        self.H = self.H + lift
        if os.environ.get('KRATOR_RIM_DUMP'):
            np.savez_compressed(os.environ['KRATOR_RIM_DUMP'], lift=lift.astype(np.float32), w=w.astype(np.float32),
                                s0=self.s0, t0=self.t0, c=c)
        print("  Lake Erehwon's south rim: spurs and a crest raised over %d cells, up to %.0f m (the crest %.0f m back, %.1f km "
              "of shore, a spur every %.0f m; %d ponds raised with it, %d tilted ones drained)" % (int((lift > 1.0).sum()), float(lift.max()),
              SOUTH_CREST_D, arc[-1] / 1000.0, SPUR_L, n_up, n_dry),
              flush=True)

    def _cap_rim_slopes(self, floor=None):
        """Lake Erehwon's rim near the water no steeper than RIM_SLOPE (the owner, 2026-12-07, on the RTX shots: a 185 m
        spire 500 m west of Sitaq, sides at 2.1, left standing between the valleys and the graded shore, and the lake's west
        tip walled at 1.1 to 1.7): the ground within RIM_SLOPE_REACH of the water lowered to the highest surface of slope
        RIM_SLOPE under it (min-plus over the 8 neighbours, the water no source), fading out over 400 m past the reach. It
        only lowers: no spire or wall stands, a valley's walls (0.55-0.85) and the shores' grades stay; never under FLOOR (the
        trails' benches); on the rim and the islets (the spire stood on one), never on the island"""
        lake, rim = self.caldera_mask()
        if lake is None:
            return
        c = self.cell
        ny, nx = self.H.shape
        dl = ndimage.distance_transform_edt(~lake) * c
        # the rim and the islets (the spire the shots showed stood on one, a cell of water off the shore), not the island
        lab, n = ndimage.label(ndimage.binary_fill_holes(lake) & ~lake)
        isle = lab == (1 + int(np.argmax(ndimage.sum(np.ones(lab.shape), lab, np.arange(1, n + 1))))) if n else np.zeros(lake.shape, bool)
        zone = ~isle & ~self.wet & (dl < RIM_SLOPE_REACH + 400.0)
        if not zone.any():
            return
        jj, ii = np.nonzero(zone)
        pad = 8
        j0, j1 = max(int(jj.min()) - pad, 0), min(int(jj.max()) + pad + 1, ny)
        i0, i1 = max(int(ii.min()) - pad, 0), min(int(ii.max()) + pad + 1, nx)
        win = (slice(j0, j1), slice(i0, i1))
        H = self.H[win]
        G, _it = slope_lower(np.where(self.wet[win], np.inf, H), RIM_SLOPE, c)
        # the crests rounded: the surface is the lower of the cap and its blur (the water filled from its nearest land), so
        # the cones' crests come down round and nothing rises over the cap (a blur alone filled the valleys' Vs back over the
        # cap and stood the shores at 1.07). Unrounded, the cones met the slopes in creases along the crests (the RTX shots)
        fin = np.isfinite(G)
        _d, (nj_, ni_) = ndimage.distance_transform_edt(~fin, return_indices=True)
        Gf = G[nj_, ni_] if fin.any() else H
        Gs = np.minimum(Gf, ndimage.gaussian_filter(Gf, 2.0))
        u = np.clip((dl[win] - RIM_SLOPE_REACH) / 400.0, 0.0, 1.0)
        wgt = np.where(zone[win], 1.0 - u * u * (3.0 - 2.0 * u), 0.0)
        cut = np.where(self.wet[win], 0.0, wgt * np.maximum(H - Gs, 0.0))
        Hn = np.maximum(H - cut, np.minimum(H, CALDERA_LEVEL + 0.5))
        if floor is not None:
            Hn = np.maximum(Hn, np.minimum(floor[win], H))
        cut = H - Hn
        self.H[win] = Hn
        print("  Lake Erehwon's rim held under slope %.2f within %.0f m of the water: %d cells lowered, up to %.0f m (%d passes)" % (
            RIM_SLOPE, RIM_SLOPE_REACH, int((cut > 0.5).sum()), float(cut.max()), _it), flush=True)

    def caldera_mask(self):
        """Lake Erehwon's water (the largest wet body near CALDERA_LEVEL) and the land outside it that is not an island: the
        rim. None when the box holds no such lake"""
        lab, n = ndimage.label(self.wet)
        if n == 0:
            return None, None
        sz = ndimage.sum(np.ones(lab.shape), lab, index=np.arange(1, n + 1))
        lv = ndimage.median(self.L, lab, index=np.arange(1, n + 1))
        ok_ = np.abs(np.asarray(lv) - CALDERA_LEVEL) < 2.0
        if not ok_.any():
            return None, None
        q = 1 + int(np.argmax(np.where(ok_, sz, -1)))
        lake = lab == q
        land, nl = ndimage.label(~lake)
        border = np.unique(np.concatenate([land[0], land[-1], land[:, 0], land[:, -1]]))
        rim = np.isin(land, border[border > 0])
        return lake, rim

    def _caldera_valleys(self, towns=(), floor=None, paths=(), extra=None):
        """Lake Erehwon's rim as Atitlan's (the owner, 2026-12-06): the caldera's volcanic flows cut by rain into valleys
        that come down to the water one beside another, the lake towns in their mouths, higher and rougher ground between
        them. A valley runs up from the shore through each lake town within 1.2 km of the water (TOWNS: drawn points), and
        others fill the rim until every stretch of it lies within VALLEY_GAP of a mouth (the farthest point first: the
        same rim draws the same valleys). Each valley's length, width, sides and wander come from a hash of its mouth; its
        floor rises from the water at VALLEY_FAN over the fan and steepens toward its head, never over the ground and never
        falling upstream; the cut only lowers the ground, fades out at the head, away from the rivers' banks (they are
        valleys already) and never under FLOOR. The island in the lake keeps its shore but for its towns' valleys (the towns
        drawn_seats sets on it; no others are drawn there). A valley ends where it comes within
        TRAIL_KEEP of a trail (PATHS, laid first on the rim as it stood), and the cut fades out off the trail's shoulders: cut
        first, the rim's valleys stood across the Erehwon-Theodiga trail, which crossed each on a 50 m fill (its cut and fill p95
        44 m); so the road runs above the towns, the valleys come down from under it to the water"""
        lake, rim = self.caldera_mask()
        if lake is None:
            return
        c = self.cell
        ny, nx = self.H.shape
        rim_edge = rim & ndimage.binary_dilation(lake, structure=np.ones((3, 3), bool))
        dl, nr = ndimage.distance_transform_edt(~lake, return_indices=True)
        dl = dl * c
        gl = ndimage.gaussian_filter(dl, 20.0)      # the fall line off the rim, smoothed over 320 m (at 96 m the NE rim's lines crossed)
        gz, gx = np.gradient(gl)
        ej, ei = np.nonzero(rim_edge)
        if ej.size == 0:
            return
        tmask = np.zeros(self.H.shape, bool)
        for P_, _h in paths:
            tmask[np.clip(np.round((P_[:, 1] - self.t0) / c).astype(int), 0, ny - 1),
                  np.clip(np.round((P_[:, 0] - self.s0) / c).astype(int), 0, nx - 1)] = True
        td = ndimage.distance_transform_edt(~tmask) * c if tmask.any() else np.full(self.H.shape, 1e9)
        # other water on the rim (ponds a kilometre up it): a valley ends at it, and the cut fades out round it (cut past a
        # pond, the valley left it perched over its floor in walls, slope 3.14 at -239.0, -63.3 km)
        other = self.wet & ~lake
        do = ndimage.distance_transform_edt(~other) * c if other.any() else np.full(self.H.shape, 1e9)
        # the mouths: each lake town's nearest shore (the rim's, or the island's for the towns seated on it: drawn_seats), then
        # the farthest rim edge from every mouth so far (EXTRA: these mouths alone, the second round's)
        mouths = [] if extra is None else [(int(a), int(b), None) for a, b in extra]
        isle_edge = ~rim & ~self.wet & ndimage.binary_dilation(lake, structure=np.ones((3, 3), bool))
        if extra is not None:
            towns = ()
        for tid, (ts, tt) in sorted(towns):
            fi, fj = (ts - self.s0) / c, (tt - self.t0) / c
            if not (0 <= fi < nx - 1 and 0 <= fj < ny - 1):
                continue
            ti, tj = int(round(fi)), int(round(fj))
            if dl[tj, ti] > 1200.0 or (self.wet[tj, ti] and not lake[tj, ti]):
                continue
            aj, ai = (ej, ei) if not (isle_edge.any() and not (rim[tj, ti] or lake[tj, ti])) else np.nonzero(isle_edge)
            k = int(np.argmin((ai - fi) ** 2 + (aj - fj) ** 2))
            mouths.append((aj[k], ai[k], (fj, fi) if not lake[tj, ti] else None))
        seed = np.ones(self.H.shape, bool)
        for mj, mi, _t in mouths:
            seed[mj, mi] = False
        for r in self.rivers:          # a river's mouth is a valley already
            p = np.array(r['pts'], float)
            fi, fj = np.round((p[:, 0] - self.s0) / c).astype(int), np.round((p[:, 1] - self.t0) / c).astype(int)
            m = (fi >= 0) & (fi < nx) & (fj >= 0) & (fj < ny)
            hit = np.zeros(m.shape, bool)
            hit[m] = rim_edge[fj[m], fi[m]] | (lake[fj[m], fi[m]] & (dl[fj[m], fi[m]] < 2 * c))
            if hit.any():
                q = int(np.argmax(hit))
                seed[fj[q], fi[q]] = False
        n_town, n_river = len(mouths), int((~seed).sum()) - len(mouths)
        while extra is None:
            dm = ndimage.distance_transform_edt(seed) * c if not seed.all() else np.full(seed.shape, 1e9)
            k = int(np.argmax(dm[ej, ei]))
            if dm[ej[k], ei[k]] < VALLEY_GAP:
                break
            mouths.append((ej[k], ei[k], None))
            seed[ej[k], ei[k]] = False
        # each valley's line, up the smoothed distance from the water (through its town), and its floor along it
        ps, pt, pf, ph, pw, pa = [], [], [], [], [], []
        occ = np.zeros(self.H.shape, bool)                 # within JOIN of a valley already drawn
        rj = int(round(150.0 / c))
        disk = np.hypot(*np.mgrid[-rj:rj + 1, -rj:rj + 1]) <= rj
        for mj, mi, town in mouths:
            hsh = [_h01(int(mi), int(mj), q) for q in range(7)]
            Lv = VALLEY_LEN[0] + (VALLEY_LEN[1] - VALLEY_LEN[0]) * hsh[0]
            hw0 = VALLEY_HALF[0] + (VALLEY_HALF[1] - VALLEY_HALF[0]) * hsh[1]
            wall = VALLEY_WALL[0] + (VALLEY_WALL[1] - VALLEY_WALL[0]) * hsh[2]
            # the wander: the heading turned off the fall line by two waves of their own lengths (one sine drew worms)
            amp = 0.2 + 0.3 * hsh[3]
            l1, l2 = 1100.0 + 700.0 * hsh[5], 420.0 + 300.0 * hsh[6]
            p1, p2 = 2.0 * math.pi * hsh[4], 2.0 * math.pi * hsh[6]
            fj, fi = float(mj), float(mi)
            pts = [(fj, fi)]
            s = 0.0
            step = 0.5
            while s < Lv:
                jj, ii = min(max(int(round(fj)), 0), ny - 1), min(max(int(round(fi)), 0), nx - 1)
                if td[jj, ii] < TRAIL_KEEP or do[jj, ii] < 60.0:
                    break                                  # the trail above: the valley's head
                if town is not None and math.hypot(town[0] - fj, town[1] - fi) > 2 * step:
                    dj, di = town[0] - fj, town[1] - fi
                else:
                    town = None
                    if s > 150.0 and occ[jj, ii]:
                        break                              # it joins the valley it ran into (one valley, two heads)
                    a = amp * (0.65 * math.sin(2 * math.pi * s / l1 + p1) + 0.35 * math.sin(2 * math.pi * s / l2 + p2))
                    a *= min(s / 400.0, 1.0)
                    g0, g1 = gz[jj, ii], gx[jj, ii]
                    dj, di = g0 * math.cos(a) - g1 * math.sin(a), g0 * math.sin(a) + g1 * math.cos(a)
                nn = math.hypot(dj, di)
                if nn < 1e-9:
                    break
                fj, fi = fj + step * dj / nn, fi + step * di / nn
                if not (0 <= fi <= nx - 1 and 0 <= fj <= ny - 1) or lake[int(round(fj)), int(round(fi))] and s > 100.0:
                    break
                pts.append((fj, fi))
                s += step * c
            P = np.array(pts)
            if len(P) < 8:
                continue
            sv = np.arange(len(P)) * step * c
            j0, j1 = max(int(P[:, 0].min()) - rj - 1, 0), min(int(P[:, 0].max()) + rj + 2, ny)
            i0, i1 = max(int(P[:, 1].min()) - rj - 1, 0), min(int(P[:, 1].max()) + rj + 2, nx)
            ln = np.zeros((j1 - j0, i1 - i0), bool)
            ln[np.round(P[:, 0]).astype(int) - j0, np.round(P[:, 1]).astype(int) - i0] = True
            occ[j0:j1, i0:i1] |= ndimage.binary_dilation(ln, structure=disk)
            gH = ndimage.map_coordinates(self.H, [P[:, 0], P[:, 1]], order=1, mode='nearest')
            u = np.clip((sv - 300.0) / max(Lv - 300.0, 1.0), 0.0, 1.0)
            grade = VALLEY_FAN + (0.3 - VALLEY_FAN) * u * u * (3.0 - 2.0 * u)
            lv = float(self.L[mj, mi]) if np.isfinite(self.L[mj, mi]) else CALDERA_LEVEL
            fl = lv + 1.0 + np.concatenate([[0.0], np.cumsum(grade[1:] * np.diff(sv))])
            fl = np.minimum(fl, gH - 0.5)
            fl = np.minimum.accumulate(fl[::-1])[::-1]         # never falling upstream: no pit in a valley's floor
            ps.append(P[:, 1]); pt.append(P[:, 0]); pf.append(fl)
            ph.append(hw0 * (1.0 - 0.7 * sv / Lv))
            pw.append(np.full(len(P), wall))
            Le = sv[-1]                                    # the traced length (a trail ends a valley short of LV: no wall at its head)
            v = np.clip((sv - 0.7 * Le) / (0.3 * Le), 0.0, 1.0)
            pa.append(1.0 - v * v * (3.0 - 2.0 * v))
        if not ps:
            return
        ps, pt, pf, ph, pw, pa = (np.concatenate(a) for a in (ps, pt, pf, ph, pw, pa))
        idx = np.full(self.H.shape, -1, np.int64)
        ii, jj = np.round(ps).astype(int), np.round(pt).astype(int)
        # the lowest floor wins a cell two lines share
        order = np.argsort(-pf)
        idx[jj[order], ii[order]] = order
        dv, near = ndimage.distance_transform_edt(idx < 0, return_indices=True)
        dv = dv * c
        q = idx[near[0], near[1]]
        T = pf[q] + pw[q] * np.maximum(dv - ph[q], 0.0)
        rv = getattr(self, 'river_d', None)
        fade = pa[q]
        if rv is not None:
            u = np.clip((rv - 60.0) / 90.0, 0.0, 1.0)
            fade = fade * u * u * (3.0 - 2.0 * u)
        u = np.clip((td - BC.BENCH_W - 20.0) / 80.0, 0.0, 1.0)
        fade = fade * u * u * (3.0 - 2.0 * u)
        u = np.clip((do - 24.0) / 120.0, 0.0, 1.0)
        fade = fade * u * u * (3.0 - 2.0 * u)
        cut = np.maximum(self.H - T, 0.0) * fade
        cut[lake] = 0.0
        cut = np.maximum(ndimage.gaussian_filter(cut, 3.0), 0.0)     # rounded rims (at 24 m a trench's crisp edge)
        # smoothed, a deep cut spread under its neighbours' floors (towns 15 m under the lake): never under the valley's
        # own section, never under the lake's level beside it
        lvl = np.where(np.isfinite(self.L), self.L, CALDERA_LEVEL)[nr[0], nr[1]]
        # the section smoothed first: each line point (8 m apart) owns a flat patch of floor at its own height, a staircase of
        # up to 2.4 m a step near the head, which the clamp put back as a row of teeth along the valley (the RTX shots)
        Ts = ndimage.gaussian_filter(np.minimum(T, self.H + 50.0), 3.0)
        Hn = np.maximum(self.H - cut, np.minimum(self.H, np.maximum(Ts, lvl + 0.5)))
        if floor is not None:
            Hn = np.maximum(Hn, np.minimum(floor, self.H))
        land = ~self.wet
        self.H[land] = Hn[land]
        self.valleys = len(mouths)
        if extra is not None:
            print('  Lake Erehwon\'s rim, the second round: %d valleys at steep stretches still over %.0f m, cut up to %.0f m' % (
                len(mouths), SHORE_RUN, float(cut.max())), flush=True)
        else:
            print('  Lake Erehwon\'s rim: %d valleys (%d through lake towns, %d more besides %d river mouths), cut up to %.0f m' % (
                len(mouths), n_town, len(mouths) - n_town, n_river, float(cut.max())), flush=True)

    def _caldera_second(self, floor=None, paths=()):
        """the second round of Lake Erehwon's valleys: a valley at the middle of each steep stretch of its rim still longer
        than SHORE_RUN after the gentle pass (the first round spaces its mouths by the straight distance, and one mouth served
        both sides of the narrow arm at the lake's west tip: 669 m of steep shore along it), then the shores graded again.
        The shore within 150 m of a trail is left out, as in check 12b"""
        lake, rim = self.caldera_mask()
        if lake is None:
            return
        c = self.cell
        tm = np.zeros(self.H.shape, bool)
        for P_, _h in paths:
            tm[np.clip(np.round((P_[:, 1] - self.t0) / c).astype(int), 0, self.H.shape[0] - 1),
               np.clip(np.round((P_[:, 0] - self.s0) / c).astype(int), 0, self.H.shape[1] - 1)] = True
        under = (ndimage.distance_transform_edt(~tm) * c < 150.0) if tm.any() else None
        _e, st, lab, ln, _n, _d = steep_shores(self.H, self.wet, c, exempt=under)
        rim_edge = rim & ndimage.binary_dilation(lake, structure=np.ones((3, 3), bool))
        extra = []
        for q in np.flatnonzero(ln > SHORE_RUN):
            jj, ii = np.nonzero(lab == q)
            if jj.size == 0 or not lake[jj, ii].any():
                continue
            k = int(np.argmin((jj - jj.mean()) ** 2 + (ii - ii.mean()) ** 2))
            # the water edge cell's land neighbour on the rim
            ring = np.zeros(self.H.shape, bool)
            ring[max(jj[k] - 2, 0):jj[k] + 3, max(ii[k] - 2, 0):ii[k] + 3] = True
            cand = np.argwhere(ring & rim_edge)
            if len(cand):
                extra.append(tuple(cand[np.argmin(((cand - [jj[k], ii[k]]) ** 2).sum(1))]))
        if not extra:
            return
        self._caldera_valleys(floor=floor, paths=paths, extra=extra)
        self._shores(floor=floor)

    def cone_envelope(self, P, dist, near, far=BANK_FAR):
        """a min-plus propagation over 16 neighbours (the cone's facets 22.5 degrees apart) from P (finite where the cones
        stand): the grade BANK_GRADE within NEAR metres of them (DIST), easing to BANK_FAR over the next NEAR (one switch
        drew a scallop where the two met), each cone stopped where it passes over the ground (it cuts nothing past it)"""
        steps = [(dj, di) for dj in (-2, -1, 0, 1, 2) for di in (-2, -1, 0, 1, 2)
                 if (dj, di) != (0, 0) and math.gcd(abs(dj), abs(di)) == 1]
        u = np.clip((dist - near) / near, 0.0, 1.0)
        gr = (BANK_GRADE + (far - BANK_GRADE) * u * u * (3.0 - 2.0 * u)).astype(np.float32) * np.float32(self.cell)
        ny, nx = P.shape
        G = self.H.astype(np.float32)
        seed = np.isfinite(P)     # the cones' own cells are never dropped (a deep lake's water stands far over its bed: its
                                  # cones were, and the shores drew as walls, 14.35 on check 12, 2026-12-06)
        for _ in range(400):
            before = P.copy()
            for (dj, di) in steps:
                dst = P[max(dj, 0):ny + min(dj, 0), max(di, 0):nx + min(di, 0)]
                src = P[max(-dj, 0):ny + min(-dj, 0), max(-di, 0):nx + min(-di, 0)]
                gd = gr[max(dj, 0):ny + min(dj, 0), max(di, 0):nx + min(di, 0)]
                np.minimum(dst, src + gd * np.float32(math.hypot(dj, di)), out=dst)
            P[(P > G + BANK_FAR * self.cell * 2.3) & ~seed] = np.inf
            if np.array_equal(before, P):
                break
        return P.astype(np.float64)
    def _levels(self, boxes=False):
        """the corridor's lakes (its docstring), the raster cut to the lakes near the box: the whole world's real extent at
        125 m is 90 M cells"""
        idx = json.load(open(os.path.join(XG.OUT, 'index.json'), encoding='utf-8'))
        X, Z = self.X, self.Z
        self.lakes_n = len(idx['lakes'])
        self.river_recs = idx['rivers']
        G, pad = BC.LAKE_G, BC.LAKE_REACH * 4
        xmin, xmax = float(X.min()), float(X.max())
        zmin, zmax = float(Z.min()), float(Z.max())
        lk_in = [lk for lk in idx['lakes'] if lk['box'][2] >= xmin and lk['box'][0] <= xmax
                 and lk['box'][3] >= zmin and lk['box'][1] <= zmax]
        if not lk_in:
            self.lake_raster = (np.zeros((1, 1), bool), 0.0, 0.0, G)
            return np.full(X.shape, -np.inf)
        bx = np.array([lk['box'] for lk in lk_in])
        x0, z0 = max(xmin, bx[:, 0].min()) - pad, max(zmin, bx[:, 1].min()) - pad
        x1, z1 = min(xmax, bx[:, 2].max()) + pad, min(zmax, bx[:, 3].max()) + pad
        nx, nz = int((x1 - x0) / G) + 1, int((z1 - z0) / G) + 1
        LV = np.full((nz, nx), -np.inf)
        for lk in lk_in:
            b = lk['box']
            a0, a1 = max(0, int(round((b[0] - x0) / G))), min(nx, int(round((b[2] - x0) / G)))
            c0, c1 = max(0, int(round((b[1] - z0) / G))), min(nz, int(round((b[3] - z0) / G)))
            if a0 < a1 and c0 < c1:
                LV[c0:c1, a0:a1] = np.maximum(LV[c0:c1, a0:a1], lk['level'])
        inside = np.isfinite(LV)
        self.lake_raster = (inside, x0, z0, G)
        _d, ij = ndimage.distance_transform_edt(~inside, return_indices=True)
        lev = LV[ij[0], ij[1]]
        del _d, ij
        if boxes:
            occ = inside.astype(np.float32)
        else:
            occ = ndimage.gaussian_filter(inside.astype(np.float32), BC.LAKE_ROUND / G)
            rng = np.random.default_rng(23)
            wob = ndimage.gaussian_filter(rng.standard_normal(occ.shape).astype(np.float32), 2000.0 / G * 0.5)
            occ = occ + BC.LAKE_WOBBLE * wob / max(float(np.abs(wob).max()), 1e-9)
        fi, fj = (X - x0) / G, (Z - z0) / G
        o = ndimage.map_coordinates(occ, [fj, fi], order=1, mode='constant', cval=0.0)
        L = ndimage.map_coordinates(lev, [fj, fi], order=0, mode='nearest')
        return np.where(o > 0.5, L, -np.inf)


def drawn_box(W):
    """the drawn image of the X1 wide layer's box (its edges forward-mapped)"""
    b = json.load(open(os.path.join(XG.OUT, 'wide.json'), encoding='utf-8'))['box']
    u = np.linspace(0.0, 1.0, 600)
    xs = np.concatenate([b[0] + (b[2] - b[0]) * u, b[0] + (b[2] - b[0]) * u, np.full(600, b[0]), np.full(600, b[2])])
    zs = np.concatenate([np.full(600, b[1]), np.full(600, b[3]), b[1] + (b[3] - b[1]) * u, b[1] + (b[3] - b[1]) * u])
    D = W.forward(xs, zs)
    return float(D[0].min()), float(D[1].min()), float(D[0].max()), float(D[1].max())


def lake_rows(D, first=None):
    """the drawn lakes as rows LAKE_BAND deep, a box a run of wet cells (runs LAKE_GAP apart joined), grown two cells (the
    water drawn reaches under the held shore), each at its lake's drawn level. first: the cell a lake's rows are counted from,
    given where it lies (bake_natural_land.py: where they were cut before); without it, its own first"""
    wet = D.wet
    ny, nx = wet.shape
    lab, nl = ndimage.label(wet)
    band = int(round(LAKE_BAND / D.cell))
    rows = []
    for k, sl in enumerate(ndimage.find_objects(lab), start=1):
        if sl is None:
            continue
        m = lab[sl] == k
        if m.sum() < 4:
            continue
        lv = float(np.median(D.L[sl][m]))        # the lake's one drawn level (World._water_v)
        for r0 in range(0 if first is None else -((sl[0].start - first(sl)) % band), m.shape[0], band):
            cols = m[max(r0, 0):r0 + band].any(axis=0)
            if not cols.any():
                continue
            c = np.nonzero(cols)[0]
            breaks = np.nonzero(np.diff(c) > LAKE_GAP + 1)[0]
            starts = np.concatenate([[c[0]], c[breaks + 1]])
            ends = np.concatenate([c[breaks], [c[-1]]])
            j0 = sl[0].start + max(r0, 0)
            j1 = min(sl[0].start + r0 + band, sl[0].stop)
            for a, e in zip(starts, ends):
                i0, i1 = sl[1].start + a, sl[1].start + e
                # the box grown two cells (the first and last rows two cells up and down too), each side stepped back while
                # its edge would draw water over dry ground under the level (the 2026-12-07 shots: a pond's box reaching
                # down a slope, or over a lower body LAKE_GAP off, drew a sheet of water standing 10-34 m over the ground)
                g = [i0 - 2, j0 - (2 if r0 <= 0 else 0), i1 + 2, j1 + (2 if j1 == sl[0].stop else 0)]
                g = [max(g[0], 0), max(g[1], 0), min(g[2], nx - 1), min(g[3], ny - 1)]

                def dry_under(ja, jb, ia, ib):
                    return bool(((~wet[ja:jb + 1, ia:ib + 1]) & (D.H[ja:jb + 1, ia:ib + 1] < lv - 0.5)).any())
                while g[0] < i0 and dry_under(g[1], g[3], g[0], g[0]):
                    g[0] += 1
                while g[2] > i1 and dry_under(g[1], g[3], g[2], g[2]):
                    g[2] -= 1
                while g[1] < j0 and dry_under(g[1], g[1], g[0], g[2]):
                    g[1] += 1
                while g[3] > j1 - 1 and dry_under(g[3], g[3], g[0], g[2]):
                    g[3] -= 1
                # a side stepped back to its run reaches half a cell past it (a one-cell run's box had no width)
                h = [0.5 if g[0] == i0 else 0.0, 0.5 if g[1] == j0 else 0.0, 0.5 if g[2] == i1 else 0.0, 0.5 if g[3] == j1 - 1 else 0.0]
                box = [D.s0 + (g[0] - h[0]) * D.cell, D.t0 + (g[1] - h[1]) * D.cell, D.s0 + (g[2] + h[2]) * D.cell,
                       D.t0 + (g[3] + h[3]) * D.cell]
                rows.append({'id': 'xd.lake.%d.%d' % (k, len(rows)), 'level': round(lv, 2), 'model_lake': True,
                             'box': [round(v, 1) for v in box], 'x': round((box[0] + box[2]) * 0.5, 1),
                             'z': round((box[1] + box[3]) * 0.5, 1)})
    return rows


def river_rows(D):
    """the index's 'rivers' and the same as its 'streams_lines', in the order of their numbers (bake_corridor.river_numbers): the
    game cuts the rivers' beds one after another, each on the ground the last one left, so their order is part of the bake"""
    rv = sorted(zip(BC.river_numbers(D.rivers), D.rivers), key=lambda v: v[0])
    rivers = [{'id': 'xd.river.%d' % q, 'name': r['name'], 'w': RIVER_W, 'pts': [[p[0], p[1]] for p in r['pts']],
               'bed': [p[2] for p in r['pts']]} for q, r in rv if len(r['pts']) >= 2]
    return rivers, [{'id': r['id'], 'name': r['name'], 'w': RIVER_W, 'km2': 1000.0, 'river': True, 'pts': r['pts']} for r in rivers]


TRAIL_CLEAR = 44.0      # drawn metres from a river's line: past the channel's re-cut (RIVER_HALF + a cell) by the bench's half-width
TRAIL_CROSS = 24.0      # drawn metres of trail either side of a crossing's middle, where it goes over from one bank to the other
TRAIL_END = 60.0        # drawn metres at each end held where the corridor put them (the towns stand by their rivers)


def river_samples(D, step=2.0):
    """every river line sampled STEP apart: points, unit tangents and the river's index"""
    P, T, I = [], [], []
    for q, rv in enumerate(D.rivers):
        p = np.array(rv['pts'], float)[:, :2]
        if len(p) < 2:
            continue
        L = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
        u = np.arange(0.0, L[-1] + 1e-6, step)
        s = np.c_[np.interp(u, L, p[:, 0]), np.interp(u, L, p[:, 1])]
        t = np.gradient(s, axis=0)
        t /= np.maximum(np.hypot(*t.T), 1e-9)[:, None]
        P.append(s)
        T.append(t)
        I.append(np.full(len(s), q))
    if not P:
        return None
    return np.vstack(P), np.vstack(T), np.concatenate(I)


def resample(P, step=5.0):
    L = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    u = np.concatenate([np.arange(0.0, L[-1], step), [L[-1]]])
    return np.c_[np.interp(u, L, P[:, 0]), np.interp(u, L, P[:, 1])]


def clear_rivers(D, P, passes=3):
    """the corridor routed its trails along the rivers' lines (at its 10 m cells a valley floor's best grade), and on this
    16 m ground they ran inside the channel, drawn as a boardwalk (the Theodiga-Qiblai trail 1.5 km along the Alph, over it
    five times). Each run of trail within TRAIL_CLEAR of a river is held TRAIL_CLEAR off its line on one bank: the bank it
    comes from and leaves to, or where those differ one crossing in the run's middle, made over 2 TRAIL_CROSS; each pass
    smooths the moved stretch and resamples the trail at 5 m. The ends stay (TRAIL_END)"""
    RS = river_samples(D)
    if RS is None:
        return P
    from scipy.spatial import cKDTree
    R, Tg, _I = RS
    tree = cKDTree(R)
    P = resample(P)
    for _ in range(passes):
        d, k = tree.query(P)
        off = P - R[k]
        side = np.sign(Tg[k, 0] * off[:, 1] - Tg[k, 1] * off[:, 0])
        side[side == 0] = 1.0
        near = d < TRAIL_CLEAR
        if not near.any():
            break
        arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        o = side * d
        moved = np.zeros(len(P), bool)
        edges = np.flatnonzero(np.diff(np.concatenate([[0], near.astype(int), [0]])))
        for a, b in zip(edges[::2], edges[1::2]):
            sb = side[a - 1] if a > 0 else None
            sa = side[b] if b < len(P) else None
            if sb is None and sa is None:
                sb = sa = 1.0 if side[a:b].sum() >= 0 else -1.0
            sb = sa if sb is None else sb
            sa = sb if sa is None else sa
            if sb == sa:
                o[a:b] = sb * TRAIL_CLEAR
            else:
                # the crossing: where the run's own line changes side nearest its middle (its middle if it never does)
                flips = a + np.flatnonzero(np.diff(side[a:b]) != 0)
                mid = 0.5 * (arc[a] + arc[b - 1])
                c = flips[np.argmin(np.abs(arc[flips] - mid))] if flips.size else (a + b) // 2
                f = np.clip((arc[a:b] - arc[c] + TRAIL_CROSS) / (2.0 * TRAIL_CROSS), 0.0, 1.0)
                o[a:b] = (sb + (sa - sb) * f) * TRAIL_CLEAR
            moved[a:b] = True
        n = np.c_[-Tg[k, 1], Tg[k, 0]]
        Q = R[k] + n * o[:, None]
        hold = np.clip(np.minimum(arc, arc[-1] - arc) / TRAIL_END, 0.0, 1.0)
        hold = hold * hold * (3.0 - 2.0 * hold)
        w = np.where(moved, hold, 0.0)[:, None]
        Pn = P + (Q - P) * w
        # smooth the moved stretch and its neighbours (a bend's inner bank folds the offset line)
        zone = ndimage.binary_dilation(moved, iterations=8) & (hold > 0)
        Ps = np.c_[ndimage.uniform_filter1d(Pn[:, 0], 9, mode='nearest'), ndimage.uniform_filter1d(Pn[:, 1], 9, mode='nearest')]
        Pn[zone] = Ps[zone]
        P = resample(Pn)
    return P


def trail_river_runs(D, P, r):
    """the longest stretch of trail (metres) within R of a river's line, and how many there are, the ends' TRAIL_END left out"""
    RS = river_samples(D)
    if RS is None:
        return 0.0, 0
    from scipy.spatial import cKDTree
    d, _k = cKDTree(RS[0]).query(P)
    arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    near = (d < r) & (arc > TRAIL_END) & (arc < arc[-1] - TRAIL_END)
    edges = np.flatnonzero(np.diff(np.concatenate([[0], near.astype(int), [0]])))
    runs = [arc[b - 1] - arc[a] for a, b in zip(edges[::2], edges[1::2])]
    return (max(runs) if runs else 0.0), len(runs)


WALL_R = 300.0          # drawn metres from Lake Erehwon's water: the caldera wall's face a trail keeps off
WALL_FACE = (0.6, 1.2)  # the ground's height over the lake over its distance from the water: a face from 0.6, a wall by 1.2
WALL_PEN = 8.0          # the search's cost factor on a wall (1 + WALL_PEN)
WALL_PAD = 900.0        # drawn metres of trail re-routed either side of a run on the wall


def wall_cost(D):
    """the search's cost factor (>= 1) on Lake Erehwon's wall: a cell within WALL_R of its water standing over it steeper than
    WALL_FACE on average down to the water. None when the box holds no caldera lake"""
    lake, _rim = D.caldera_mask()
    if not lake.any():
        return None
    dl = ndimage.distance_transform_edt(~lake) * D.cell
    r = (D.H - CALDERA_LEVEL) / np.maximum(dl, D.cell)
    f = _ss((r - WALL_FACE[0]) / (WALL_FACE[1] - WALL_FACE[0])) * (1.0 - _ss((dl - (WALL_R - 100.0)) / 100.0))
    return 1.0 + WALL_PEN * np.where(D.wet, 0.0, f)


def _ss(x):
    x = np.clip(x, 0.0, 1.0)
    return x * x * (3.0 - 2.0 * x)


def leave_wall(D, P, AV=None):
    """the corridor routed the Erehwon-Theodiga trail over a headland on Lake Erehwon's north-east shore, 170 m up and 70 m
    from the water for 700 m, and the bench under it held the shore steep (the owner, 2026-12-06: re-route it). Each run of
    trail on the wall (wall_cost over half its pen) is searched again from WALL_PAD before it to WALL_PAD after it (the ends'
    TRAIL_END kept) on the drawn ground with the wall's cost (bake_corridor.trail, AVOID), and spliced in smoothed. Returns
    the trail and the re-routed runs' (start, end) arcs"""
    AV = wall_cost(D) if AV is None else AV
    P = resample(P)
    if AV is None:
        return P, []
    c = D.cell
    nz, nx = D.H.shape
    on = ndimage.map_coordinates(AV, [(P[:, 1] - D.t0) / c, (P[:, 0] - D.s0) / c], order=1, mode='nearest') > 1.0 + 0.5 * WALL_PEN
    arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    ed = np.flatnonzero(np.diff(np.concatenate([[0], on.astype(int), [0]])))
    wins = []
    for a, b in zip(ed[::2], ed[1::2]):
        lo, hi = max(arc[a] - WALL_PAD, TRAIL_END), min(arc[b - 1] + WALL_PAD, arc[-1] - TRAIL_END)
        if wins and lo <= wins[-1][1]:
            wins[-1] = (wins[-1][0], hi)
        elif hi > lo:
            wins.append((lo, hi))
    for lo, hi in wins[::-1]:
        a, b = int(np.searchsorted(arc, lo)), int(np.searchsorted(arc, hi))
        seg = P[a:b + 1]
        m = 1500.0
        i0 = max(int((seg[:, 0].min() - m - D.s0) / c), 0)
        i1 = min(int((seg[:, 0].max() + m - D.s0) / c) + 1, nx)
        j0 = max(int((seg[:, 1].min() - m - D.t0) / c), 0)
        j1 = min(int((seg[:, 1].max() + m - D.t0) / c) + 1, nz)
        sub = type('Sub', (), {})()
        sub.H, sub.wet, sub.rivers, sub.cell = D.H[j0:j1, i0:i1], D.wet[j0:j1, i0:i1], D.rivers, c
        sub.s0, sub.t0 = D.s0 + i0 * c, D.t0 + j0 * c
        R = BC.trail(sub, P[a], P[b], coarse=1, avoid=AV[j0:j1, i0:i1])
        if R is None:
            print('  leave_wall: no route %.0f-%.0f m; kept' % (lo, hi))
            continue
        R = np.vstack([P[a], R[1:-1], P[b]])
        R = BC.smooth(R, step=5.0, passes=2)
        P = resample(np.vstack([P[:a], R, P[b + 1:]]))
        arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    return P, wins


STEEP_CUT = 6.0          # metres: a run of trail whose graded profile cuts or fills more than this on land is routed again
STEEP_PAD = 300.0       # metres of trail either side of such a run searched again with it
STEEP_CAP = 0.11        # the search's grade (bake_corridor.trail's cap: over it a move costs PEN), under the bench's 0.14
CROWD_R = 40.0          # metres: a trail's stretches nearer than this one another are crowded ...
CROWD_ARC = 120.0       # ... if this far apart along it ...
CROWD_DH = 3.0          # ... and their benches this far apart in height
STEEP_COARSE = 4        # the search's grid in the bake's cells (64 m): a switchback's legs stand four cells apart. On the 16 m
                        # cells they ran a cell or two apart, the cells between took whichever leg was nearer and the ground
                        # under each leg stood up to 5 m off its bench (bake_drawn_ground --check, p99 2.9 m, 2026-12-09)


def leave_steep(D, P, keep0=0.0, pinf=None, keepE=0.0):
    """the corridor routes its trails on its own ground; on the drawn ground the last 900 m into Theodiga climb at 0.18 to
    0.19, over the cap, and the bench (bake_corridor.bench, the cap's two envelopes averaged) stood the Erehwon leg 25 to 60 m
    in a cut and the Qiblai leg up to 40 m on a fill along the same line (bake_drawn_ground --check: the bench's p99 37 m).
    Each run of trail whose profile cuts or fills over STEEP_CUT off the rivers (a bridge is a fill) is searched again,
    STEEP_PAD either side of it and the trail's own ends included, on the drawn ground at STEEP_CAP, so it winds up the slope,
    and spliced in smoothed. KEEP0, KEEPE: metres at the start and the end left as they are (a town's ways) (a stretch shared with another trail); PINF(P): the
    bench's pinned heights on P ({index: height}, bake_corridor.bench). Returns the trail and the re-routed runs' (start,
    end) arcs"""
    P = resample(P)
    c = D.cell
    nz, nx = D.H.shape
    wins = []
    for _round in range(3):
        _h, cut = BC.bench(D, P, pin=None if pinf is None else pinf(P))
        arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        bad = (np.abs(cut) > STEEP_CUT) & ~BC.river_near(D, P)
        # crowded: another stretch of the trail (CROWD_ARC along it or more) within CROWD_R, its bench over CROWD_DH higher or
        # lower: two benches 24 m wide on 16 m cells leave no room for the bank between them (the corridor's own switchbacks
        # ran 13 to 20 m apart, 10 to 18 m apart in height: the ground under them stood up to 7 m off, 2026-12-09)
        from scipy.spatial import cKDTree
        for i, js in enumerate(cKDTree(P).query_ball_point(P, CROWD_R)):
            if not bad[i] and any(abs(arc[j] - arc[i]) > CROWD_ARC and abs(_h[j] - _h[i]) > CROWD_DH for j in js):
                bad[i] = True
        bad &= (arc > keep0 + STEEP_PAD) & (arc < arc[-1] - keepE - STEEP_PAD)
        if not bad.any():
            break
        ed = np.flatnonzero(np.diff(np.concatenate([[0], bad.astype(int), [0]])))
        ws = []
        for a, b in zip(ed[::2], ed[1::2]):
            lo, hi = max(arc[a] - STEEP_PAD, keep0), min(arc[b - 1] + STEEP_PAD, arc[-1] - keepE)
            if ws and lo <= ws[-1][1]:
                ws[-1] = (ws[-1][0], hi)
            else:
                ws.append((lo, hi))
        for lo, hi in ws[::-1]:
            a, b = int(np.searchsorted(arc, lo)), min(int(np.searchsorted(arc, hi)), len(P) - 1)
            seg = P[a:b + 1]
            m = 1500.0
            i0 = max(int((seg[:, 0].min() - m - D.s0) / c), 0)
            i1 = min(int((seg[:, 0].max() + m - D.s0) / c) + 1, nx)
            j0 = max(int((seg[:, 1].min() - m - D.t0) / c), 0)
            j1 = min(int((seg[:, 1].max() + m - D.t0) / c) + 1, nz)
            sub = type('Sub', (), {})()
            sub.H, sub.wet, sub.rivers, sub.cell = D.H[j0:j1, i0:i1], D.wet[j0:j1, i0:i1], D.rivers, c
            sub.s0, sub.t0 = D.s0 + i0 * c, D.t0 + j0 * c
            R = BC.trail(sub, P[a], P[b], coarse=STEEP_COARSE, cap=STEEP_CAP)
            if R is None:
                print('  leave_steep: no route %.0f-%.0f m; kept' % (lo, hi))
                continue
            R = np.vstack([P[a], R[1:-1], P[b]])
            R = BC.smooth(R, step=5.0, passes=2)
            P = resample(np.vstack([P[:a], R, P[b + 1:]]))
            arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
            wins.append((round(lo), round(hi)))
    return P, wins


TRAIL_LINES = os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'trails.json')


def trail_lines(k):
    """the lines the trails run on ({id: (n, 2) drawn metres}, lay_trail_lines.py), which are at one k; none at another"""
    e = json.load(open(TRAIL_LINES, encoding='utf-8'))
    return {t['id']: np.array(t['pts'], float) for t in e['trails']} if abs(float(e['k']) - k) < 1e-6 else {}


def lay_trails(D, k, kept=None):
    """the corridor's trails (bake_corridor's legs, Erehwon to Theodiga to Qiblai) on this world's ground, each graded to the cap
    along its length (bake_corridor.bench). KEPT: the lines they run on (trail_lines). Without it they are routed here, on the
    corridor's own routes (chosen for the views at the same k and in the same drawn frame), which know nothing of what the game
    cuts into this land later: its towns, the dam, the rivers' banks. Returns the index's records and the paths"""
    p = BC.corridor_json(k)
    if not os.path.exists(p):
        print('  no corridor bake (%s): no trails' % p)
        return [], []
    e = json.load(open(p, encoding='utf-8'))['entries'][0]
    if abs(float(e['k']) - k) > 1e-6:
        print('  the corridor is baked at k %g, not %g: no trails' % (e['k'], k))
        return [], []
    recs, paths = [], []
    AV = None if kept else wall_cost(D)
    gate = None if kept else (BC.theodiga_arrival(D.rivers, k=k) or BC.theodiga_arrival(D.rivers, BC.ARRIVE_FALLBACK, k=k))
    town = BC.theodiga_town(D.rivers, k=k)
    D.trail_skip = []
    if gate is None and not kept:
        print('  no Theodiga town record or no Ālph: the trails end at its seat', flush=True)
    shared = None           # the Erehwon leg's last ARRIVE_SHARE metres: (points, heights), the Qiblai leg starts on them
    for q, (leg, tr) in enumerate(zip(e['legs'], e['trails'])):
        if not tr:
            continue
        if kept:
            P = resample(kept['xd.trail.%d' % q])
        else:
            P, wins = leave_wall(D, np.array(tr, float)[:, :2], AV)
            for lo, hi in wins:
                print("  trail %s-%s: %.0f-%.0f m re-routed off Lake Erehwon's wall" % (leg['from'], leg['to'], lo, hi), flush=True)
            P = clear_rivers(D, P)
        keep0, pinf = 0.0, None
        if gate is not None and leg['to'] == 'Theodiga':
            A = None
            for g in (gate, BC.theodiga_arrival(D.rivers, BC.ARRIVE_FALLBACK, k=k)):
                A = None if g is None else BC.arrive(D, P, g, town=town)
                if A is not None:
                    gate = g
                    break
            if A is None:
                print('  trail %s-%s: no route into Theodiga; it ends at the seat' % (leg['from'], leg['to']), flush=True)
            else:
                P = resample(A)
                gy = gate['y']
                pinf = lambda P_, gy=gy: {len(P_) - 1: gy}
                print('  trail %s-%s: arrives at %s (u %.0f, w %.0f; %.0f, %.0f at %.1f m)' % (
                    leg['from'], leg['to'], gate['id'], gate['u'], gate['w'], gate['s'], gate['t'], gy), flush=True)
        elif shared is not None and leg['from'] == 'Theodiga':
            SP, SH = shared
            A = BC.arrive(D, P[::-1], {'s': SP[-1, 0], 't': SP[-1, 1]}, town=town)     # (SP runs from the square down to the junction)
            if A is None:
                print('  trail %s-%s: no route from the shared stretch; it starts at the seat' % (leg['from'], leg['to']), flush=True)
            else:
                P = resample(np.vstack([SP, A[::-1][1:]]))
                keep0 = BC.ARRIVE_SHARE
                # the shared stretch is the Erehwon leg's last metres reversed: its heights by distance from the square
                # (by the nearest point they skipped along it and stood a 0.17 grade, 2026-12-09)
                sarc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(SP, axis=0).T))])

                def pinf(P_, sarc=sarc, SH=SH):
                    arc_ = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P_, axis=0).T))])
                    ii = np.flatnonzero(arc_ <= min(BC.ARRIVE_SHARE, sarc[-1]))
                    return {int(i): float(np.interp(arc_[i], sarc, SH)) for i in ii}
                print("  trail %s-%s: starts on the Erehwon leg's last %.0f m" % (leg['from'], leg['to'], BC.ARRIVE_SHARE), flush=True)
        # by the town (within the bench's reach of a lot) the trail stands on the ground the lots were seated on: its profile
        # that ground, nothing cut under it (carve_bench's skip), and no re-route among the lots
        def town_pins(P_, base=pinf):
            pins = {} if base is None else dict(base(P_))
            it = BC.in_town(P_, town)
            if it.any():
                for i, v in zip(np.flatnonzero(it), BC.h_at(D, P_[it])):
                    if int(i) not in pins:
                        pins[int(i)] = float(v)
            return pins
        it0 = BC.in_town(P, town)
        arc0 = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        keepE = 0.0
        if it0.any() and it0[-1]:
            keepE = float(arc0[-1] - arc0[np.flatnonzero(~it0)[-1] + 1]) if (~it0).any() else float(arc0[-1])
        if it0.any() and it0[0]:
            keep0 = max(keep0, float(arc0[np.flatnonzero(~it0)[0]]) if (~it0).any() else float(arc0[-1]))
        pinf = town_pins if town is not None else pinf
        P, swins = (P, []) if kept else leave_steep(D, P, keep0, pinf, keepE)
        for lo, hi in swins:
            print('  trail %s-%s: %.0f-%.0f m re-routed up the slope (its bench cut or filled over %.0f m, or crowded its own)' % (
                leg['from'], leg['to'], lo, hi, STEEP_CUT), flush=True)
        if swins:
            P = clear_rivers(D, P)          # (a new run may lie along a channel)
        nums, h = BC.walk_numbers(D, P, pin=None if pinf is None else pinf(P))
        D.trail_skip.append(BC.in_town(P, town))
        if D.trail_skip[-1].any():
            print("  trail %s-%s: %d points (%.0f m) by Theodiga's lots, its ground left as the town was laid on it" % (
                leg['from'], leg['to'], int(D.trail_skip[-1].sum()), 5.0 * int(D.trail_skip[-1].sum())), flush=True)
        if gate is not None and leg['to'] == 'Theodiga' and pinf is not None:
            arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
            k0 = int(np.searchsorted(arc, arc[-1] - BC.ARRIVE_SHARE))
            shared = (P[k0:][::-1], h[k0:][::-1])     # from the square down the bench
        paths.append((P, h))
        recs.append({'id': 'xd.trail.%d' % q, 'from': leg['from'], 'to': leg['to'], 'w': 2.0 * BC.BENCH_W,
                     'pts': [[round(float(a), 1), round(float(b), 1), round(float(c), 2)] for (a, b), c in zip(P, h)],
                     'walk': nums})
        print('  trail %s-%s: %s' % (leg['from'], leg['to'], nums), flush=True)
        _h, cut = BC.bench(D, P, pin=None if pinf is None else pinf(P))
        big = np.flatnonzero(np.abs(cut) > 6.0)
        if big.size:
            arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
            parts = np.split(big, np.flatnonzero(np.diff(big) > 1) + 1)
            print('    cut or fill over 6 m: %s' % '; '.join('%.0f-%.0f m (%.0f m at %.0f, %.0f)' % (
                arc[g[0]], arc[g[-1]], cut[g][np.argmax(np.abs(cut[g]))], P[g[0], 0], P[g[0], 1]) for g in parts[:12]), flush=True)
    return recs, paths


VILLAGES = os.path.join(ROOT, 'godot', 'data', 'theodiga', 'villages-laid.json')
VILLAGE_LAND = os.path.join(ROOT, 'godot', 'data', 'theodiga', 'province-ground.json')
OVER_LAID = 2.0         # metres the land may stand over what a lot was laid on


def village_ledges(rivers, at, k=None):
    """the ledges that lots of Theodiga's villages were laid on. The trails ran by some of them then (VILLAGE_LAND keeps their points,
    with the ground those lots were seated on). Where the hillside (AT(s, t)) stands over that ground, the stretch of the trail by the
    lot stays as a ledge, though no trail runs there: the dock village's fish racks stand on one, high over the gorge, and its road
    ends on it. [(points, heights, whose)] for bake_corridor.carve_bench"""
    fr = BC._dam_frame(rivers, k=k)
    if fr is None or not (os.path.exists(VILLAGES) and os.path.exists(VILLAGE_LAND)):
        return []
    c, n, d, foot = fr
    to = lambda q: c + np.multiply.outer(q[:, 0], n) + np.multiply.outer(q[:, 1], d)
    trails = [np.array(t['pts'], float) for t in json.load(open(VILLAGE_LAND, encoding='utf-8'))['idx_trails']]
    out = []
    for L in json.load(open(VILLAGES, encoding='utf-8'))['lots']:
        ca, sa, hw, hd = math.cos(L['ry']), math.sin(L['ry']), 0.5 * L['w'], 0.5 * L['d']
        g = at(*to(np.array([(L['x'] + ca * x + sa * z, L['z'] - sa * x + ca * z) for x in (-hw, hw) for z in (-hd, hd)])).T) - foot
        if g.max() < L['ground']['hi'] + OVER_LAID:
            continue
        for a in trails:
            by = a[np.hypot(a[:, 0] - L['x'], a[:, 1] - L['z']) < BC.BENCH_W + BC.BENCH_EASE + math.hypot(hw, hd)]
            if len(by):
                out.append((to(by), foot + by[:, 2], '%s %s' % (L['village'], L['key'])))
    return out


LEDGE = 12.0            # metres the game cuts or fills a trail's ledge at the most (godot/krator/trail_bench.gd MOST)


def ledges(trails, at, rivers):
    """how many metres the ground (AT(s, t)) lies off the height of each point of the index's TRAILS, those by a river left out (a
    bridge stands over it there): what the game will cut and fill for their ledges, before its own cuts"""
    class R:
        pass
    R.rivers = rivers
    out = [np.zeros(0)]
    for tr in trails:
        a = np.array(tr['pts'], float)
        g = at(a[:, 0], a[:, 1])
        out.append(np.abs(g - a[:, 2])[np.isfinite(g) & ~BC.river_near(R, a[:, :2])])
    return np.concatenate(out)


DRY_REACH = 1200.0      # drawn metres from a lake's water: the lift fades out by here
DRY_FULL = 400.0        # drawn metres: the lift whole this near the water
DRY_RISE = 0.015        # the lifted ground's rise off the water (a shore plain, not a step)
DRY_RIVER = 80.0        # drawn metres either side of a river's line kept as they are (the outlet's channel, cut again by the beds)
DRY_MIN = 102400.0      # square metres: the smallest lake dry_basins holds in a bank (400 cells of 16 m; the ponds are POND_SPILL's)
DRY_LIP = 3.0          # metres over a lake's level a lip may stand and the hollow behind it still count as the lake's (dry_reached)
# THE LAKES WHOSE BASINS ARE FLOODED, NOT BANKED (the owner, 2026-12-08: "Fix Lake Qiblai"): dry_basins lifted the bed south
# of Lake Qiblai (2.5 by 1 km, 20-30 m under its level behind a one-cell lip) to a shelf just over the water, which kept the
# scale model's straight pixel edges: the rectangle still bit the lake. The bed is the lake's own basin, so the water takes it:
# flood_basins adds to the lake every hollow under its level joined to it that closes within FLOOD_REACH (a valley that runs
# on past it, the outlet's, is left to the banks), the lip between them, and rounds the whole outline (FLOOD_ROUND)
# (the points below are in the 1:20 world since 2026-12-09, carried from 1:30 through the real ground: world_map.build(k=30)
# .inverse, then build(k=20).forward. At their 1:30 places Lake Qiblai's seed fell 4 km off its water and its bite stayed dry)
FLOOD_LAKES = [('Lake Qiblai', (-224096.0, -56475.0))]     # 1:30 -228000, -59400
FLOOD_REACH = 1600.0    # drawn metres from the lake: a hollow reaching past this is a valley falling away, not a basin
FLOOD_ROUND = 96.0      # drawn metres: the outline's smoothing (a Gaussian of the mask, cut at a half)
# THE ĀLPH BELOW THEODIGA'S DAM (scale model edit 52; side-session note xs01-edit-alph-theodiga.md): the half-scale ruin's axis
# across the gorge, its foot (Erehwon's level less the Notch's 137 m sill), and Qiblai's lakeside lookout that sees it
ALPH_AXIS = np.array([-228908.0, -62151.0])     # 1:30 -231127, -63303 (godot/xanadu/xa_dam.gd AXIS_SPHERE)
ALPH_FOOT = -657.0
ALPH_LOOKOUT = (-228261.0, -56891.0)     # 1:30 -230886, -59558
ALPH_FOOTING = 150.0     # metres round the lookout left out of its sightline: the ground the viewer stands on
_W20_REF = []


def map_from_k20(W, pt):
    """carry a 1:20 drawn sphere point (s, t) through real ground into W's drawn frame (exact identity when W.k == 20 with LENSES)"""
    if abs(float(W.k) - 20.0) < 1e-6 and len(W.cent) == 1:
        return (float(pt[0]), float(pt[1]))
    if not _W20_REF:
        _W20_REF.append(WM.build(k=20.0, lenses=WM.LENSES))
    rx, rz = _W20_REF[0].inverse(np.array([float(pt[0])]), np.array([float(pt[1])]))
    d = W.forward(rx, rz)[:, 0]
    return (float(d[0]), float(d[1]))


def flood_lakes_for(W):
    return [(nm, map_from_k20(W, pt)) for nm, pt in FLOOD_LAKES]


def theodiga_record(W):
    """Theodiga's drawn frame points for W (axis_sphere in sphere frame; theo_c, fill_from, fill_box in scene frame about Erehwon)"""
    off = (-238000.0, -64200.0)
    ax = map_from_k20(W, ALPH_AXIS)
    tc = map_from_k20(W, (off[0] + 8071.0, off[1] + 629.0))
    ff = map_from_k20(W, (off[0] + 5757.0, off[1] - 1561.0))
    cs = [map_from_k20(W, (off[0] + bx, off[1] + bz)) for bx in (5110.0, 10740.0) for bz in (-2520.0, 2140.0)]
    return {
        'axis_sphere': [round(ax[0], 1), round(ax[1], 1)],
        'theo_c': [round(tc[0] - off[0], 1), round(tc[1] - off[1], 1)],
        'fill_from': [round(ff[0] - off[0], 1), round(ff[1] - off[1], 1)],
        'fill_box': [round(min(p[0] for p in cs) - off[0], 1), round(min(p[1] for p in cs) - off[1], 1),
                     round(max(p[0] for p in cs) - off[0], 1), round(max(p[1] for p in cs) - off[1], 1)],
    }


def dry_basins(H, wet, L, cell, river=None):
    """the lift (metres, >= 0) that holds every lake in a shore (the owner, 2026-12-08: "the big rectangle that invaded Lake
    Qiblai ... disrupted the lake's natural rounded shape"). The water follows the scale model's lake, whose edge on its
    pixels can run straight for twenty of them; the drawn ground averaged from the real one went on falling past it, so south
    of Lake Qiblai a 2.5 by 1 km stretch of bed lay dry 20-30 m under the water behind a lip one cell wide (the shore band),
    a flat square bite out of the lake. Every land cell the lake would flood (dry_reached: under the level of its nearest
    lake, L at the nearest wet cell, and joined to its water) is lifted to that level and DRY_RISE a metre off the water, whole within DRY_FULL of it and fading out by DRY_REACH, so the
    lake stands in a bank and the ground beyond keeps its own fall. A river's line and DRY_RIVER either side keep their ground:
    the lake's outlet (Lake Qiblai's west past Qiblai, Lake Erehwon's down the Theodiga cascades) leaves through a channel in
    the bank, which the beds and the banks cut after this. Never on the water"""
    out = np.zeros(H.shape)
    pond = wet                  # every lake's water, the ponds' too: never lifted (a pond beside a bigger lake dried under it)
    wet = dry_lakes(wet, cell)
    if not wet.any():
        return out
    d, (nj, ni) = ndimage.distance_transform_edt(~wet, return_indices=True)
    d = d * cell
    lv = np.where(wet, L, L[nj, ni])
    tgt = lv + 0.31 + DRY_RISE * d
    u = np.clip((d - DRY_FULL) / (DRY_REACH - DRY_FULL), 0.0, 1.0)
    fade = 1.0 - u * u * (3.0 - 2.0 * u)
    lift = np.where(dry_reached(H, wet, lv, d, cell, river), np.maximum(tgt - H, 0.0) * fade, 0.0)
    if river is not None and river.any():
        dr = ndimage.distance_transform_edt(~river) * cell
        v = np.clip((dr - DRY_RIVER) / DRY_RIVER, 0.0, 1.0)
        lift = lift * (v * v * (3.0 - 2.0 * v))
    return np.where(pond, 0.0, lift)


def dry_lakes(wet, cell):
    """the lakes dry_basins holds in banks: the wet field's 8-connected pieces of DRY_MIN square metres or more. A hillside pond (the
    one-row model lakes on Erehwon's slopes, -201 to -412 m) stands over the slope below it, which no bank holds: with the
    ponds in, the flood took those slopes for their basins and lifted them up to 386 m (the ponds are POND_SPILL's)"""
    lab, n = ndimage.label(wet, np.ones((3, 3), bool))
    if n == 0:
        return wet
    sz = ndimage.sum(np.ones(wet.shape), lab, np.arange(1, n + 1))
    return np.isin(lab, np.flatnonzero(np.asarray(sz) * cell * cell >= DRY_MIN) + 1)


def dry_reached(H, wet, lv, d, cell, river=None):
    """the land a lake would flood: cells within DRY_REACH of the water, under its level and DRY_LIP, joined to the water
    through such cells (8-connected), never across a river's channel (DRY_RIVER either side of its line). The first rule
    lifted every cell under a lake's level within DRY_REACH (225,097 cells, up to 386 m): the falling slopes outside the
    perched lakes (Abora's crater, the tarns), which their banks hold apart from the water, and a dam's gorge below its lake"""
    cand = (~wet) & (d < DRY_REACH) & (H < lv + DRY_LIP)
    if river is not None and river.any():
        cand &= ndimage.distance_transform_edt(~river) * cell > DRY_RIVER
    lab, _n = ndimage.label(cand | wet, np.ones((3, 3), bool))
    hit = np.unique(lab[wet])
    return cand & np.isin(lab, hit[hit > 0])


def flood_basins(H, wet, L, cell, s0, t0, lakes=None, reach=None, round_m=None):
    """FLOOD_LAKES' basins taken into their water (in place on wet, L, H): for each named lake (its point in the sphere frame,
    or the nearest water within 1 km), the land under its level less a half metre, 8-joined, in a window FLOOD_REACH round the
    lake; each such hollow joined to the lake within three cells (across its lip) and closing inside FLOOD_REACH of the water is
    flooded with the lip; then the lake's mask is rounded (a Gaussian of FLOOD_ROUND, cut at a half) where the ground is under
    the level plus DRY_LIP (never over a headland), the water's cells at the lake's level and its bed under it. Returns
    [(name, cells added, cells dropped, hollows flooded)]"""
    lakes = FLOOD_LAKES if lakes is None else lakes
    reach = FLOOD_REACH if reach is None else float(reach)
    round_m = FLOOD_ROUND if round_m is None else float(round_m)
    lab, _n = ndimage.label(wet, np.ones((3, 3), bool))
    ny, nx = wet.shape
    rep = []
    for name, (s, t) in lakes:
        i, j = int(round((s - s0) / cell)), int(round((t - t0) / cell))
        if not (0 <= i < nx and 0 <= j < ny):
            continue
        k = int(lab[j, i])
        if k == 0:
            r = int(1000.0 / cell)
            win = lab[max(0, j - r):j + r + 1, max(0, i - r):i + r + 1]
            ks = win[win > 0]
            if not ks.size:
                continue
            k = int(np.bincount(ks).argmax())
        m = lab == k
        lv = float(np.median(L[m]))
        sl = ndimage.find_objects(m.astype(int))[0]
        pad = int(reach / cell) + 4
        a0, a1 = max(0, sl[0].start - pad), min(ny, sl[0].stop + pad)
        b0, b1 = max(0, sl[1].start - pad), min(nx, sl[1].stop + pad)
        mw, Hw = m[a0:a1, b0:b1], H[a0:a1, b0:b1]
        d = ndimage.distance_transform_edt(~mw) * cell
        low = (~wet[a0:a1, b0:b1]) & (Hw < lv - 0.5)
        hl, nh = ndimage.label(low, np.ones((3, 3), bool))
        near = ndimage.binary_dilation(mw, np.ones((7, 7), bool))
        add = np.zeros(mw.shape, bool)
        nflood = 0
        for q, so in enumerate(ndimage.find_objects(hl), start=1):
            if so is None:
                continue
            hq = hl[so] == q
            if not (near[so] & hq).any():
                continue
            if float(d[so][hq].max()) >= reach or hq.sum() < 4:
                continue
            add[so] |= hq
            nflood += 1
        # the lip between a flooded hollow and the water: the land cells within three cells of both
        lip = ndimage.binary_dilation(add, np.ones((7, 7), bool)) & near & ~mw & (Hw < lv + DRY_LIP)
        new = mw | add | lip
        # the outline rounded, never onto ground over the level and DRY_LIP
        g = ndimage.gaussian_filter(new.astype(np.float64), round_m / cell, mode='nearest')
        rnd = (g >= 0.5) & ((Hw < lv + DRY_LIP) | new)
        rnd = ndimage.binary_fill_holes(rnd)
        # keep the lake's own piece (the rounding can strand a speck)
        rl, _rn = ndimage.label(rnd, np.ones((3, 3), bool))
        ks = rl[mw & rnd]
        if ks.size:
            rnd = rl == int(np.bincount(ks[ks > 0]).argmax())
        others = wet[a0:a1, b0:b1] & ~mw
        rnd &= ~others
        added, dropped = rnd & ~mw, mw & ~rnd
        W = wet[a0:a1, b0:b1]
        W[added] = True
        W[dropped] = False
        Lw = L[a0:a1, b0:b1]
        Lw[added] = lv
        Lw[dropped] = np.nan
        Hw[added] = np.minimum(Hw[added], lv - 0.5 - np.minimum(ndimage.distance_transform_edt(rnd)[added] * cell * 0.02, 6.0))
        rep.append((name, int(added.sum()), int(dropped.sum()), nflood))
    return rep


def steep_shores(H, wet, cell, exempt=None):
    """the steep stretches of the lakes' shores: each water-edge cell's land (the cells 24 to 300 m out that are nearest it),
    steep where its slope p75 passes SHORE_STEEP; stretches are 8-connected steep edge cells, LENGTH their metres along the
    shore (cells x cell x 1.1). Returns the edge, the steep edge, the stretches' labels, their lengths (by label), the
    nearest water cell's indices and the distance from the water. EXEMPT: edge cells left out of the stretches (12b: the shore
    under a trail, which the trail's route sets)"""
    d, near = ndimage.distance_transform_edt(~wet, return_indices=True)
    d = d * cell
    edge = wet & ndimage.binary_dilation(~wet)
    gz, gx = np.gradient(H, cell)
    g = np.hypot(gx, gz)
    band = (d > 24.0) & (d < 300.0) & ~wet
    kb = (near[0] * H.shape[1] + near[1])[band]
    vb = g[band]
    o = np.argsort(kb, kind='stable')
    kb, vb = kb[o], vb[o]
    u, st = np.unique(kb, return_index=True)
    G = np.full(H.size, -1.0)
    if u.size:
        G[u] = [np.percentile(p, 75) for p in np.split(vb, st[1:])]
    G = ndimage.maximum_filter(G.reshape(H.shape), size=5)
    steep = edge & (G > SHORE_STEEP)
    if exempt is not None:
        steep &= ~exempt
    lab, n = ndimage.label(steep, structure=np.ones((3, 3)))
    length = np.bincount(lab.ravel(), minlength=n + 1).astype(float) * cell * 1.1
    length[0] = 0.0
    return edge, steep, lab, length, near, d


def trail_floor(D, paths):
    """the ground a shore's grading may not cut under: each trail's bench (its profile, BENCH_W either side) and its spur, falling
    at BANK_FAR from the bench's edge. Graded before the trails, a lake's shore dug a hollow 100 m deep across the head of
    a bay where the Erehwon-Theodiga trail crossed a spur 80 m from the water, and the bench filled it (a 50 m embankment;
    the trail's cut and fill p95 34 m, 2026-12-06)"""
    if not paths:
        return None
    mask = np.zeros(D.H.shape, bool)
    hv = np.full(D.H.shape, -np.inf)
    for P, h in paths:
        ii = np.clip(np.round((P[:, 0] - D.s0) / D.cell).astype(int), 0, D.H.shape[1] - 1)
        jj = np.clip(np.round((P[:, 1] - D.t0) / D.cell).astype(int), 0, D.H.shape[0] - 1)
        mask[jj, ii] = True
        np.maximum.at(hv, (jj, ii), h)
    # the highest of every bench point's spur, not the nearest point's: between a switchback's two legs the nearest point
    # changed from one leg to the other, and the floor stepped by their difference (a wall 4 to 1 under the
    # Erehwon-Theodiga trail's switchback on Lake Erehwon's north-east shore). A max-plus walk over 8 neighbours in the
    # trails' box
    c = D.cell
    jj, ii = np.nonzero(mask)
    m = int(math.ceil((BC.BENCH_W + 600.0) / c))
    j0, j1 = max(jj.min() - m, 0), min(jj.max() + m + 1, D.H.shape[0])
    i0, i1 = max(ii.min() - m, 0), min(ii.max() + m + 1, D.H.shape[1])
    F = hv[j0:j1, i0:i1]
    # a shoulder: the spur falls at 0.3 for 16 m past the bench, easing to BANK_FAR over the next 32 m (a flat bench a cell and
    # a half wide breaking straight into 1.5 overshot 2 to 4 m under the scene's bicubic sampling, the trail sunk in its
    # ground: xanadu_open_test's bench check, p95 1.44 m, once the shores and valleys cut down to the spur beside it)
    dt = ndimage.distance_transform_edt(~mask[j0:j1, i0:i1]) * c
    # across the bench itself 0.15, just over the trails' grade (0.143), so each point's floor is its nearest stretch of trail:
    # the bench flattened to the highest point within BENCH_W stepped 1.7 m a cell along a climbing trail, and the shores
    # and valleys cut down to it drew a row of teeth beside the trail (the RTX shots, 2026-12-06)
    u = np.clip((dt - BC.BENCH_W - 16.0) / 32.0, 0.0, 1.0)
    gr = np.where(dt <= BC.BENCH_W, 0.15, 0.3 + (BANK_FAR - 0.3) * u * u * (3.0 - 2.0 * u)) * c
    steps = [(dj, di, math.hypot(dj, di)) for dj in (-1, 0, 1) for di in (-1, 0, 1) if (dj, di) != (0, 0)]
    for _ in range(4 * m):
        G = F.copy()
        for dj, di, ln_ in steps:
            src = F[max(-dj, 0):F.shape[0] - max(dj, 0), max(-di, 0):F.shape[1] - max(di, 0)]
            dst = G[max(dj, 0):G.shape[0] - max(-dj, 0), max(di, 0):G.shape[1] - max(-di, 0)]
            gd = gr[max(dj, 0):gr.shape[0] - max(-dj, 0), max(di, 0):gr.shape[1] - max(-di, 0)]
            np.maximum(dst, src - gd * ln_, out=dst)
        if np.array_equal(G, F):
            break
        F = G
    # the trails' heights held per cell step 2.2 m a cell along a climbing trail, and each step's cone rippled the spur beside it
    # (stripes a cell apart between the trail and the water): smoothed over a cell
    fin = np.isfinite(F)
    F = np.where(fin, ndimage.gaussian_filter(np.where(fin, F, -1.0e4), 1.0), -np.inf)
    out = np.full(D.H.shape, -np.inf)
    out[j0:j1, i0:i1] = F
    return out


def sample_grid(G, s0, t0, cell, S, Tt):
    return ndimage.map_coordinates(G, [(Tt - t0) / cell, (S - s0) / cell], order=1, mode='nearest')


def _stage_ground(k, box):
    """stage 1: the drawn ground (about 15 minutes), before the trails and the shores"""
    D = World(k, TCELL, box)
    D.defer_shores = True
    D.bake()
    return D


def _stage_far(k, box, db, W):
    """stage 2: what the trails and shores never touch (about 4 minutes): each tile's climate and real wet field, and the
    wide layer's far land and climate (the tiles' own heights are written over it afterwards)"""
    i0, i1 = int(round(box[0] / TILE)), int(round(box[2] / TILE)) - 1
    j0, j1 = int(round(box[1] / TILE)), int(round(box[3] / TILE)) - 1
    nc = int(round(TILE / CCELL)) + 1
    tiles = {}
    for j in range(j0, j1 + 1):
        for i in range(i0, i1 + 1):
            ac = np.arange(nc) * CCELL
            SC, TC = np.meshgrid(i * TILE + ac, j * TILE + ac)
            x, z = W.inverse(SC.ravel(), TC.ravel())
            tiles[(i, j)] = (real_clim(x, z).reshape(nc, nc, 10), np.clip(real_w(x, z) * 1.0, 0, 255).astype(np.uint8).reshape(nc, nc))
    wb = (math.floor((db[0] - WIDE_MARGIN) / WCCELL) * WCCELL, math.floor((db[1] - WIDE_MARGIN) / WCCELL) * WCCELL,
          math.ceil((db[2] + WIDE_MARGIN) / WCCELL) * WCCELL, math.ceil((db[3] + WIDE_MARGIN) / WCCELL) * WCCELL)
    sw = np.arange(wb[0], wb[2] + WCELL * 0.5, WCELL)
    tw = np.arange(wb[1], wb[3] + WCELL * 0.5, WCELL)
    SW, TW = np.meshgrid(sw, tw)
    Wd = World(k, WCELL, wb)
    cell0 = BS.CELL
    BS.CELL = WCELL
    try:
        HWr = BS.drawn_real_h(Wd, SW, TW)
    finally:
        BS.CELL = cell0
    xw, zw = inverse_blocks(W, SW, TW)
    HW = Wd.v(HWr, xw.reshape(SW.shape), zw.reshape(SW.shape))
    sc = np.arange(wb[0], wb[2] + WCCELL * 0.5, WCCELL)
    tc = np.arange(wb[1], wb[3] + WCCELL * 0.5, WCCELL)
    SCW, TCW = np.meshgrid(sc, tc)
    x, z = W.inverse(SCW.ravel(), TCW.ravel())
    CW = real_clim(x, z).reshape(SCW.shape + (10,))
    return {'tiles': tiles, 'wb': wb, 'sw': sw, 'tw': tw, 'HW': HW, 'sc': sc, 'tc': tc, 'CW': CW, 'Wd': Wd}


def _recarve_channels(D, passes=30):
    """re-cut only the river channels (river_d < RIVER_HALF + TCELL): same bed & cone rule as D._banks(), bounded to `passes`
    steps (~960 m along-channel reach) since bank cones outside RIVER_HALF + TCELL are discarded by the caller"""
    ny, nx = D.H.shape
    bed = np.full(D.H.shape, np.inf)
    for r in D.rivers:
        p = np.array(r['pts'], float)
        for a in range(len(p) - 1):
            n = max(2, int(math.hypot(p[a + 1, 0] - p[a, 0], p[a + 1, 1] - p[a, 1]) / (D.cell * 0.25)) + 1)
            f = np.linspace(0.0, 1.0, n)
            s = p[a, 0] + (p[a + 1, 0] - p[a, 0]) * f
            t = p[a, 1] + (p[a + 1, 1] - p[a, 1]) * f
            b = p[a, 2] + (p[a + 1, 2] - p[a, 2]) * f
            i = np.round((s - D.s0) / D.cell).astype(int)
            j = np.round((t - D.t0) / D.cell).astype(int)
            m = (i >= 0) & (i < nx) & (j >= 0) & (j < ny)
            np.minimum.at(bed, (j[m], i[m]), b[m])
    line = np.isfinite(bed)
    if not line.any():
        return D.H
    bed = np.where(line, ndimage.minimum_filter(bed, size=5, mode='nearest'), np.inf)
    if getattr(D, 'river_d', None) is None:
        D.river_d = ndimage.distance_transform_edt(~line) * D.cell
    P = np.where(line, bed - 0.6, np.inf).astype(np.float32)
    rad = max(1, int(round(RIVER_HALF / D.cell)))
    P = ndimage.minimum_filter(P, size=2 * rad + 1, mode='nearest')
    steps = [(dj, di) for dj in (-2, -1, 0, 1, 2) for di in (-2, -1, 0, 1, 2)
             if (dj, di) != (0, 0) and math.gcd(abs(dj), abs(di)) == 1]
    u = np.clip((D.river_d - BANK_NEAR) / BANK_NEAR, 0.0, 1.0)
    gr = (BANK_GRADE + (BANK_FAR - BANK_GRADE) * u * u * (3.0 - 2.0 * u)).astype(np.float32) * np.float32(D.cell)
    G = D.H.astype(np.float32)
    seed = np.isfinite(P)
    for _ in range(passes):
        before = P.copy()
        for (dj, di) in steps:
            dst = P[max(dj, 0):ny + min(dj, 0), max(di, 0):nx + min(di, 0)]
            src = P[max(-dj, 0):ny + min(-dj, 0), max(-di, 0):nx + min(-di, 0)]
            gd = gr[max(dj, 0):ny + min(dj, 0), max(di, 0):nx + min(di, 0)]
            np.minimum(dst, src + gd * np.float32(math.hypot(dj, di)), out=dst)
        P[(P > G + BANK_FAR * D.cell * 2.3) & ~seed] = np.inf
        if np.array_equal(before, P):
            break
    return np.minimum(D.H, P.astype(np.float64))


def _stage_shores(D, k, W):
    """stage 3: the rim's valleys, its spurs and the shores graded (about 1.5 minutes), all of which keep off the trails: off the
    corridor's routes between the towns, and off the lines the trails run on where they have their own (trail_lines). The routes
    still count then, for the towns stand on the land as it was shaped round them (2026-12-27: shaped round the lines alone, a
    valley 250 m deep opened by Erehwon, and the ground went from under two thirds of her lots). They count without their benches,
    which are cut only where the trails run on them (and under a lot that was laid on one: village_ledges). Returns D, the routes' records, and the paths: the routes', then the lines'"""
    BC.BENCH_W = max(BC.BENCH_W, 0.75 * TCELL)
    D.seats, D.seat_report = drawn_seats(D, W)       # the places spread round Lake Erehwon (their real points stay)
    print('  the drawn seats: %d places moved (%d onto the island), %d footprints still overlapping' % (
        len(D.seat_report.get('moves', {})), len(SEAT_ISLE), D.seat_report.get('overlaps', 0)), flush=True)
    lines = trail_lines(k)
    routes, paths = lay_trails(D, k)
    if paths and lines:
        paths = paths + lay_trails(D, k, lines)[1]
    elif paths:
        H0 = D.H.copy()
        BC.carve_bench(D, paths, skip=getattr(D, 'trail_skip', None))
        # a bench's fill never dams a river: where it filled, the channel and its banks are cut again (the trail bridges
        # it) within a cell of the channel's bed, the bridge's span (wider, a trail running beside a river lost its fill for
        # hundreds of metres and stood on a deck), past which the fill stands as its abutment or a raised path; where it
        # cut, the bench stands (a second bank pass everywhere lowered the benches within the banks' 600 m reach)
        H1 = D.H.copy()
        Hc = _recarve_channels(D)
        D.H = np.where((H1 > H0 + 0.01) & (D.river_d < RIVER_HALF + TCELL), Hc, H1)
        del H0, H1, Hc
    TF = trail_floor(D, paths)
    D._caldera_valleys(sorted(D.seats.items()), floor=TF, paths=paths)     # after the trails: each valley ends under the road
    D._shores(floor=TF)
    D._gentle_shores(floor=TF)
    D._caldera_second(floor=TF, paths=paths)
    D._drain_breached()
    D._south_rim(paths=paths)
    D._cap_rim_slopes(floor=TF)
    # and the ponds drained again: the rim raised its ponds whole, by the least lift on their banks, and the cap (it only lowers)
    # then cut banks under them (11 ponds stood 10 to 78 m over their lowest banks between the lake and the crest)
    D._drain_breached()
    D._abora_caldera()          # last: no valley or shore pass reaches into the crater after it
    # the benches again: the passes after them cut down to the trail floor, a spur falling from the bench, and between a
    # bench's cells the floor's step stood the ground 3 to 4 m under the Erehwon-Theodiga trail for 900 m by Lake Erehwon
    # (bake_drawn_ground --check, the bench's p99 2.8 m, 2026-12-09); the channels are cut again below, after them
    # (the trails on lines of their own have no bench here, but what was laid on an old one keeps it)
    again, skip = paths, getattr(D, 'trail_skip', None)
    if lines:
        again, skip = village_ledges(D.rivers, lambda s, t: BC.h_at(D, np.stack([s, t], 1)), k=k), None
        print('  the old ledges kept: %s' % (', '.join(a[2] for a in again) or 'none'), flush=True)
    if again:
        Hb = D.H.copy()
        BC.carve_bench(D, again, skip=skip)
        print('  the benches again: %d cells moved, up to %.1f m' % (int((np.abs(D.H - Hb) > 0.01).sum()), float(np.abs(D.H - Hb).max())), flush=True)
        del Hb
    # the channels cut again, the channel only (river_d within a cell of the bed): the passes after _banks (the shores, the
    # rim, the drains) stood the ground up to 3 m over two rivers' recorded beds (Barāiṭ Ḍrāi's head, Keb Riwā's flats;
    # tests/xanadu_open_test.gd "water falls all the way down"); the banks' cones again everywhere would lower the benches
    H1 = D.H.copy()
    Hc = _recarve_channels(D)
    D.H = np.where(D.river_d < RIVER_HALF + TCELL, Hc, H1)
    print('  the channels cut again: %d cells lowered, up to %.1f m' % (int((D.H < H1 - 0.01).sum()), float((H1 - D.H).max())), flush=True)
    del H1, Hc, TF
    seats_dry(D)
    return D, routes, paths


def seats_dry(D):
    """the shore places on dry ground: drawn_seats seats them before the shores are graded, which lowered the flats under two
    (xl.hive and xl.mulberry stood 1 and 3 m under Lake Erehwon's level, bake_drawn_ground --check 4b). A seat within 2 km of
    the lake whose ground stands under its level + 1 m steps straight away from the water, 16 m at a time (at most 640 m),
    until it does not"""
    lake, _rim = D.caldera_mask()
    seats = getattr(D, 'seats', None)
    if lake is None or not seats:
        return
    c = D.cell
    dl = ndimage.distance_transform_edt(~lake) * c
    gz, gx = np.gradient(ndimage.gaussian_filter(dl, 3.0))

    def at(F, s, t):
        return float(ndimage.map_coordinates(F, [[(t - D.t0) / c], [(s - D.s0) / c]], order=1, mode='nearest')[0])
    moved = {}
    for tid, (s, t) in list(seats.items()):
        if at(dl, s, t) > 2000.0 or at(D.H, s, t) >= CALDERA_LEVEL + 1.0:
            continue
        s0_, t0_ = s, t
        for _k in range(40):
            v = np.array([at(gx, s, t), at(gz, s, t)])
            v /= (np.hypot(*v) or 1.0)
            s, t = s + v[0] * 16.0, t + v[1] * 16.0
            if at(D.H, s, t) >= CALDERA_LEVEL + 1.0:
                break
        seats[tid] = (float(s), float(t))
        moved[tid] = round(math.hypot(s - s0_, t - t0_))
        D.seat_report.setdefault('moves', {})[tid] = seats[tid]
    print('  the shore seats on dry ground: %s' % (moved or 'none moved'), flush=True)


def _tile_grid(i, j):
    nc = int(round(TILE / CCELL)) + 1
    ac = np.arange(nc) * CCELL
    return np.meshgrid(i * TILE + ac, j * TILE + ac)


def tile_wet(D, box, i, j):
    """the drawn lakes' cells on tile (i, j)'s 32 m samples"""
    SC, TC = _tile_grid(i, j)
    return sample_grid(D.wet.astype(np.float32), box[0], box[1], TCELL, SC, TC) > 0.5


def tile_terraces(TW, box, i, j, Wt):
    """tile (i, j)'s terrace weights (0-255) on its 32 m samples, none on water (the samples straddle a shore)"""
    SC, TC = _tile_grid(i, j)
    Tt = np.clip(np.round(sample_grid(TW.astype(np.float32), box[0], box[1], TCELL, SC, TC) * 255.0), 0, 255).astype(np.uint8)
    Tt[Wt == 255] = 0
    return Tt


def terraces_only(k):
    """--terraces: the terrace weights again on the cached shores stage, and only the tiles' _t files rewritten (seconds,
    not the 20 minute bake). Refuses when the stages are stale or the bake on disk was not made from them"""
    t0 = time.time()
    W = BC.world(k)
    db, (i0, i1, j0, j1), box = _box(W)
    sg, _sf, ss = _stages(k, box, db)
    why = sg.stale() or ss.stale()
    if why:
        print('--terraces: the cached stages are stale (%s): run the full bake' % why)
        return 1
    idx = json.load(open(os.path.join(OUT, 'index.json'), encoding='utf-8'))
    if idx.get('stages', {}).get('drawn-shores') != ss.digest:
        print('--terraces: the bake on disk was not made from the cached shores stage: run the full bake')
        return 1
    D, _routes, paths = ss.load()
    BC.BENCH_W = max(BC.BENCH_W, 0.75 * TCELL)
    lines = trail_lines(k)
    TW = BC.terrace_weight(D, lay_trails(D, k, lines)[1] if lines else paths)
    nc = int(round(TILE / CCELL)) + 1
    se_tiles = (idx.get('se_expansion') or {}).get('tiles', [])      # the SE expansion's tiles (bake_se_expansion.py): no terraces
    se_tiles = se_tiles + (idx.get('west_expansion') or {}).get('tiles', [])    # nor the west expansion's (bake_west_expansion.py)
    se_tiles = se_tiles + (idx.get('high_rift_expansion') or {}).get('tiles', [])    # nor the High Rift's (bake_high_rift_expansion.py)
    for i, j in [t for t in idx['tile']['list'] if list(t) not in se_tiles]:
        pw = os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % (i, j))
        Wt = np.frombuffer(zlib.decompress(open(pw, 'rb').read()), np.uint8).reshape(nc, nc)
        with open(os.path.join(OUT, 'tiles', 't_%d_%d_t.z' % (i, j)), 'wb') as f:
            f.write(zlib.compress(np.ascontiguousarray(tile_terraces(TW, box, i, j, Wt)).tobytes(), 6))
    print('--terraces: %d cells weighted over 0.5; %d tiles rewritten (%.0f s)' % (int((TW > 0.5).sum()), len(idx['tile']['list']), time.time() - t0))
    return 0


def _box(W):
    db = drawn_box(W)
    i0, i1 = int(math.floor(db[0] / TILE)), int(math.floor(db[2] / TILE))
    j0, j1 = int(math.floor(db[1] / TILE)), int(math.floor(db[3] / TILE))
    return db, (i0, i1, j0, j1), (i0 * TILE, j0 * TILE, (i1 + 1) * TILE, (j1 + 1) * TILE)


def _stages(k, box, db):
    """the bake's cached stages (stage_cache.py): each reruns only when something it read changed"""
    import stage_cache as SC
    key = {'k': k, 'box': [float(v) for v in box]}
    g = SC.Stage('drawn-ground', key)
    f = SC.Stage('drawn-far', dict(key, db=[float(v) for v in db]))
    s = SC.Stage('drawn-shores', key, parent=g)
    return g, f, s


def bake(k):
    t_start = time.time()
    W = BC.world(k)
    db, (i0, i1, j0, j1), box = _box(W)
    print('the drawn X1 box %.0f %.0f %.0f %.0f: tiles i %d..%d, j %d..%d' % (db + (i0, i1, j0, j1)), flush=True)
    _real64()
    print('  the real ground at 64 m (%.0f s)' % (time.time() - t_start), flush=True)
    sg, sf, ss = _stages(k, box, db)
    shores = ss.load() if not sg.stale() else None
    if shores is None:
        D = sg.load()
        if D is None:
            D = sg.run(_stage_ground, k, box)
        print('  the drawn ground: %d x %d cells, %d wet (%.0f s)' % (D.S.shape[1], D.S.shape[0], int(D.wet.sum()), time.time() - t_start), flush=True)
        shores = ss.run(_stage_shores, D, k, W)
    D, routes, paths = shores
    far = sf.load()
    if far is None:
        far = sf.run(_stage_far, k, box, db, W)
    BC.BENCH_W = max(BC.BENCH_W, 0.75 * TCELL)     # the bench a cell and a half wide: at 16 m cells a 6 m one falls between samples
    trails, lines = routes, trail_lines(k)
    if paths and lines:
        for r in routes:
            print('  the corridor\'s route %s-%s: %s' % (r['from'], r['to'], r['walk']), flush=True)
        trails, paths = lay_trails(D, k, lines)         # (on the land as it is now)
    elif paths:
        _hb = [BC.bench(D, P)[1] for P, _h in paths]
        print('  the shores graded under the trails: the benches\' cut and fill after them p95 %.1f m' % np.percentile(np.abs(np.concatenate(_hb)), 95), flush=True)
    TW = BC.terrace_weight(D, paths)        # on the ground as drawn: the villages sit in their valleys' mouths by now
    print('  %d trails; terraces: %d cells weighted over 0.5 (%.0f s)' % (
        len(paths), int((TW > 0.5).sum()), time.time() - t_start), flush=True)
    H = D.H
    os.makedirs(os.path.join(OUT, 'tiles'), exist_ok=True)
    for fn in os.listdir(os.path.join(OUT, 'tiles')):
        os.remove(os.path.join(OUT, 'tiles', fn))
    n, nc = int(round(TILE / TCELL)) + 1, int(round(TILE / CCELL)) + 1
    done = []
    for j in range(j0, j1 + 1):
        for i in range(i0, i1 + 1):
            a, b = int(round((i * TILE - box[0]) / TCELL)), int(round((j * TILE - box[1]) / TCELL))
            Ht = H[b:b + n, a:a + n]
            C, Wt = far['tiles'][(i, j)]
            Wt = Wt.copy()
            Wt[tile_wet(D, box, i, j)] = 255            # the drawn lakes' cells wet through
            Tt = tile_terraces(TW, box, i, j, Wt)
            for suf, arr in (('h', XG.q16(Ht)), ('c', C), ('w', Wt), ('t', Tt)):
                with open(os.path.join(OUT, 'tiles', 't_%d_%d_%s.z' % (i, j, suf)), 'wb') as f:
                    f.write(zlib.compress(np.ascontiguousarray(arr).tobytes(), 6))
            done.append([i, j])
            print('  tile %d,%d: %.0f to %.0f m' % (i, j, Ht.min(), Ht.max()), flush=True)
    # the wide layer: the far land round it (the far stage's), the tiles' own heights where they are
    wb, sw, tw, sc, tc, CW, Wd = far['wb'], far['sw'], far['tw'], far['sc'], far['tc'], far['CW'], far['Wd']
    SW, TW_ = np.meshgrid(sw, tw)
    HW = far['HW'].copy()
    inb = (SW >= box[0]) & (SW <= box[2]) & (TW_ >= box[1]) & (TW_ <= box[3])
    HW[inb] = sample_grid(H, box[0], box[1], TCELL, SW[inb], TW_[inb])
    BS.CELL = WCELL
    XG.q16(HW).tofile(os.path.join(OUT, 'wide_h.u16'))
    CW.tofile(os.path.join(OUT, 'wide_clim.bin'))
    wide = {'h': {'n': [len(sw), len(tw)], 'cell': WCELL}, 'c': {'n': [len(sc), len(tc)], 'cell': WCCELL},
            'box': [float(v) for v in wb], 'min': float(HW.min()), 'max': float(HW.max())}
    print('  the wide layer %d x %d (%.0f s)' % (len(sw), len(tw), time.time() - t_start), flush=True)
    # the water and the towns
    lakes = lake_rows(D)
    rivers, lines = river_rows(D)
    T = BC.towns()
    towns = {}
    seats = getattr(D, 'seats', None) or dict(drawn_towns(W))
    for tid, t in T.items():
        d = seats[tid]
        if box[0] <= d[0] <= box[2] and box[1] <= d[1] <= box[3]:
            hg = float(sample_grid(H, box[0], box[1], TCELL, np.array([d[0]]), np.array([d[1]]))[0])
        else:
            hg = float(Wd.v(real_h(np.array([t['x']]), np.array([t['z']])), np.array([t['x']]), np.array([t['z']]))[0])
        # [x, z, ground, footprint radius]: the radius for the flora's keep-out (Godot: xanadu/xa_flora.gd) and the like
        towns[tid] = [round(float(d[0]), 1), round(float(d[1]), 1), round(hg, 2), foot_r(tid, t['kind'])]
    index = {'format': 'krator-ehighlands-ground', 'version': 1, 'region': 'xanadu-sphere-drawn',
             'from': 'openworld/xanadu-sphere/tools/bake_drawn_ground.py',
             'frame': 'drawn metres east (x) and south (z) of scale-model px %g,%g (world_map: Erehwon drawn where it is); '
                      'y metres above sea level, drawn by height version c about Lake Erehwon' % XG.ORIGIN_PX,
             'world': {'k': k, 'lens': BS.ADOPTED_LENS, 'held': [], 'anchor': 'Erehwon'},
             'origin_px': list(XG.ORIGIN_PX), 'm_per_px': XG.M, 'h_range': [XG.H_LO, XG.H_HI],
             'tile': {'size': TILE, 'cell': TCELL, 'n': n, 'clim_cell': CCELL, 'clim_n': nc,
                      'i': [i0, i1], 'j': [j0, j1], 'list': done, 'terraces': True,
                      'terrace_rise': BC.TERR_RISE, 'terrace_riser': BC.TERR_RISER},
             'trails': trails,
             # the corridor's routes, where the trails do not run on them: the natural land holds the ground there (bake_natural_land.py)
             'routes': [] if trails is routes else [{'id': r['id'], 'pts': [p[:2] for p in r['pts']]} for r in routes],
             'wide': wide, 'litho_palette': XG.PALETTE, 'layers': XG.ST.LAYERS, 'seed': XG.SEED,
             'lakes': lakes, 'streams_lines': lines,
             'rivers': rivers, 'streams': {'km2': XG.GB.STREAM_KM2}, 'sites': [],
             'towns': towns,
             'abora': getattr(D, 'abora', None),
             'theodiga': theodiga_record(W),
             'seats': {'gap': SEAT_GAP, 'isle': list(SEAT_ISLE), 'fixed': list(SEAT_FIXED),
                       'moved': (getattr(D, 'seat_report', None) or {}).get('moves', {}),
                       'note': 'drawn_seats: the places round Lake Erehwon spread so no two footprints (world_map) meet; '
                               'moved = drawn metres off W.forward of the real point, which stays (xan-tune.js)'},
             'cascades': [[round(c[0], 1), round(c[1], 1), c[2]] for c in D.cascades],
             'climate': {'rain_mm': 1150.0, 'tm': 20.0},
             'stages': {st.name: st.digest for st in (sg, sf, ss)}}
    json.dump(index, open(os.path.join(OUT, 'index.json'), 'w', encoding='utf-8'), ensure_ascii=False)
    print('wrote godot/data/xanadu-drawn: %d tiles, wide %d x %d, %d lake rows, %d rivers, %d places (%.0f s)' % (
        len(done), len(sw), len(tw), len(lakes), len(lines), len(towns), time.time() - t_start))
    # GREATER XANADU'S SE EXPANSION (bake_se_expansion.py; PLAN-SE-EXPANSION.md): its tiles and records merged back into this bake
    # when they are on disk (the tiles were cleared above), so a re-bake of the drawn world keeps the Bowl, the SE outer wall and
    # the Stalker range
    if os.path.exists(os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-se', 'index.json')) and OUT == os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn'):
        import bake_se_expansion
        bake_se_expansion.merge()
    # and the west expansion (bake_west_expansion.py; PLAN-WEST-EXPANSION.md), the same way
    if os.path.exists(os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-west', 'index.json')) and OUT == os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn'):
        import bake_west_expansion
        bake_west_expansion.merge()
    # and the High Rift's last, for its own edges, the wide layer's east and the climate it mends read what the others have written
    if os.path.exists(os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-high-rift', 'index.json')) and OUT == os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn'):
        import bake_high_rift_expansion
        bake_high_rift_expansion.merge()


# ---------------------------------------------------------------------------------------------------------------- the checks
def tile_h(i, j):
    p = os.path.join(OUT, 'tiles', 't_%d_%d_h.z' % (i, j))
    if not os.path.exists(p):
        return None
    q = np.frombuffer(zlib.decompress(open(p, 'rb').read()), '<u2').reshape(1001, 1001)
    return q.astype(np.float64) / 65535.0 * (XG.H_HI - XG.H_LO) + XG.H_LO


def _plain(name):
    """a name without its diacritics: an X1 box baked before the model's names were typed (2026-12-05) spells some with others"""
    return ''.join(c for c in unicodedata.normalize('NFD', name) if not unicodedata.combining(c)).casefold()


def misnumbered(rivers):
    """the numbers the game goes by (bake_corridor.RIVER_NUMBERS) that are not their own river among an index's RIVERS, by name"""
    at = {r['id']: r['name'] for r in rivers}
    got = [(q, name, at.get('xd.river.%d' % q, 'not in the bake')) for q, _m, name in BC.RIVER_NUMBERS]
    return ['%d %s: %s' % g for g in got if _plain(g[2]) != _plain(g[1])]


def check_river_numbers(ok, idx):
    """5b. each number the game goes by is its own river in the bake, by name, among the rivers and among their lines; and the
    numbers go by the model's ids, not its list's order: the list shuffled, the index's rivers come out the same. The negative,
    the shuffled list numbered by place (the rule until 2026-12-25)"""
    bad = list(dict.fromkeys(misnumbered(idx['rivers']) + misnumbered(idx['streams_lines'])))
    ok('each river the game goes by is at its number, by name', not bad,
       '(%d rivers%s)' % (len(BC.RIVER_NUMBERS), '; wrong: ' + ', '.join(bad[:6]) if bad else ''))
    M = json.load(open(os.path.join(ROOT, 'tools', 'scale-model', 'model', 'data', 'rivers.json'), encoding='utf-8'))

    class _M:
        rivers = [{'name': r['name'], 'model_id': r['id'], 'pts': [[float(q), 0.0, 0.0]] * 2} for q, r in enumerate(M)]

    class _S:
        rivers = [_M.rivers[q] for q in np.random.default_rng(5).permutation(len(M))]
    rows = river_rows(_S)
    bad = misnumbered(rows[0])
    ok("the numbers go by the model's ids: its list shuffled, the index's rivers come out the same", not bad and rows == river_rows(_M),
       '(%d rivers%s)' % (len(M), '; wrong: ' + ', '.join(bad[:6]) if bad else ''))
    neg = misnumbered([dict(r, id='xd.river.%d' % q) for q, r in enumerate(_S.rivers)])
    ok('negative: the shuffled list numbered by place fails it (the check catches it)', len(neg) > 0,
       '(%d of %d wrong)' % (len(neg), len(BC.RIVER_NUMBERS)))


def check():
    fails = []

    def ok(name, good, detail=''):
        print('%s  %s  %s' % ('PASS' if good else 'FAIL', name, detail))
        if not good:
            fails.append(name)

    idx = json.load(open(os.path.join(OUT, 'index.json'), encoding='utf-8'))
    W = BC.world(int(idx['world']['k']))
    T = BC.towns()
    tl = [tuple(t) for t in idx['tile']['list']]
    Hs = {t: tile_h(*t) for t in tl}
    # 1. the tiles meet: a shared edge's samples are the same ground (one grid cut into tiles); the negative, a tile shifted a cell
    worst = 0.0
    worst_neg = 0.0
    for (i, j), G in Hs.items():
        if (i + 1, j) in Hs:
            worst = max(worst, float(np.abs(G[:, -1] - Hs[(i + 1, j)][:, 0]).max()))
            worst_neg = max(worst_neg, float(np.abs(G[:, -2] - Hs[(i + 1, j)][:, 0]).max()))
        if (i, j + 1) in Hs:
            worst = max(worst, float(np.abs(G[-1, :] - Hs[(i, j + 1)][0, :]).max()))
    q = (XG.H_HI - XG.H_LO) / 65535.0
    ok('the tiles meet at their edges (one grid cut into tiles)', worst <= q * 1.01, '(worst %.3f m, a 16-bit step %.3f m)' % (worst, q))
    ok('negative: a tile shifted a cell steps at the seam (the check catches it)', worst_neg > q * 4, '(%.2f m)' % worst_neg)
    # 2. the drawn ground is the adopted world's: Erehwon's point drawn where it is, and the tiles' heights at the places match
    # the version of their real ground within the rounding the crests, the shore and the rivers make; the negative, the real
    # (undrawn) heights, which the version moves by tens of metres
    er = W.forward(np.array([T['s57bkv9741']['x']]), np.array([T['s57bkv9741']['z']]))[:, 0]
    ok('Erehwon\'s point is drawn where it is (the anchor)', abs(er[0] - T['s57bkv9741']['x']) < 0.5 and abs(er[1] - T['s57bkv9741']['z']) < 0.5,
       '(%.2f, %.2f)' % (er[0] - T['s57bkv9741']['x'], er[1] - T['s57bkv9741']['z']))

    def tiles_at(s, t):
        out = np.full(np.shape(s), np.nan)
        for (i, j), G in Hs.items():
            m = (s >= i * TILE) & (s < (i + 1) * TILE) & (t >= j * TILE) & (t < (j + 1) * TILE)
            if m.any():
                out[m] = ndimage.map_coordinates(G, [(t[m] - j * TILE) / TCELL, (s[m] - i * TILE) / TCELL], order=1)
        return out
    rng = np.random.default_rng(5)
    b0 = idx['tile']
    s = rng.uniform(b0['i'][0] * TILE + 800, (b0['i'][1] + 1) * TILE - 800, 3000)
    t = rng.uniform(b0['j'][0] * TILE + 800, (b0['j'][1] + 1) * TILE - 800, 3000)
    hb = tiles_at(s, t)
    Dp = World(int(idx['world']['k']), TCELL, (0, 0, 0, 0))
    x, z = W.inverse(s, t)
    hr = real_h(x, z)
    hv = Dp.v(hr, x, z)
    land = np.isfinite(hb) & (hr > BC.BASE + 50.0)
    e_v = np.abs(hb - hv)[land]
    e_r = np.abs(hb - hr)[land]
    ok('the drawn heights are the real ground\'s height version (median, 3000 points on the land)', float(np.median(e_v)) < 25.0,
       '(median %.1f m, p90 %.1f m)' % (np.median(e_v), np.percentile(e_v, 90)))
    ok('negative: the real heights undrawn are not (the check catches it)', float(np.median(e_r)) > 4 * float(np.median(e_v)),
       '(median %.1f m)' % np.median(e_r))
    # 3. the water: every lake row's box holds water (some ground in it under its level) and its border cells stand above it
    # (the held shore); the negative, the rows 20 m lower, which hold none
    def dry_rows(drop):
        n_dry, n_rows, n_bank = 0, 0, 0
        for L in idx['lakes']:
            b = L['box']
            # 4 m apart (a row a run of one or two wet cells holds its water between the 16 m samples), at most 400 a side
            ss, tt = np.meshgrid(np.arange(b[0], b[2], max(4.0, (b[2] - b[0]) / 400.0)),
                                 np.arange(b[1], b[3], max(4.0, (b[3] - b[1]) / 400.0)))
            h = tiles_at(ss.ravel(), tt.ravel())
            if not np.isfinite(h).all():
                continue
            n_rows += 1
            if not (h < L['level'] - drop).any():
                n_dry += 1
        return n_rows, n_dry
    n_rows, n_dry = dry_rows(0.0)
    ok('every drawn lake row holds water', n_rows > 0 and n_dry == 0, '(%d rows, %d dry)' % (n_rows, n_dry))
    _n, neg_dry = dry_rows(20.0)
    ok('negative: the rows 20 m lower hold none (the check catches it)', neg_dry > 0, '(%d of %d dry)' % (neg_dry, _n))
    # 4. every place is on the drawn ground: its drawn point inside the bake (tiles or wide layer) and its ground recorded
    tw = idx['towns']
    inside = 0
    for tid, v in tw.items():
        h = tiles_at(np.array([v[0]]), np.array([v[1]]))[0]
        if np.isfinite(h):
            inside += 1
            if abs(h - v[2]) > 0.5:
                ok('the place %s\'s recorded ground is the tiles\'' % tid, False, '(%.2f vs %.2f)' % (v[2], h))
    ok('every place in the table has its drawn point and ground', len(tw) == len(T), '(%d of %d; %d on the tiles)' % (len(tw), len(T), inside))
    # 4b. no two places' footprints meet on the drawn ground (the owner, 2026-12-07: "spread the towns"; drawn_seats), SEAT_ISLE
    # on the island, and every seat on dry land; the negative, the places at W.forward's points, where 25 pairs met
    def meets(pos):
        ids = [k for k in pos if np.isfinite(tiles_at(np.array([pos[k][0]]), np.array([pos[k][1]]))[0])]
        out = []
        for qa in range(len(ids)):
            for qb in range(qa + 1, len(ids)):
                a, b = ids[qa], ids[qb]
                d = math.hypot(pos[a][0] - pos[b][0], pos[a][1] - pos[b][1])
                if d < foot_r(a, T[a].get('kind')) + foot_r(b, T[b].get('kind')) - 1.0:
                    out.append((a, b, d))
        return out
    m_now = meets({k: (v[0], v[1]) for k, v in tw.items()})
    m_neg = meets(dict(drawn_towns(W)))
    wet_seat = [k for k, v in tw.items() if k.startswith('xl.') and np.isfinite(tiles_at(np.array([v[0]]), np.array([v[1]]))[0])
                and v[2] < CALDERA_LEVEL - 0.5]
    on_isle = [k for k in SEAT_ISLE if k in idx.get('seats', {}).get('moved', {})]
    ok("no two places' footprints meet on the drawn ground, the island's towns seated, none under the lake",
       not m_now and len(on_isle) == len(SEAT_ISLE) and not wet_seat,
       '(%d pairs meet%s; %d of %d moved to the island; %d under the lake)' % (
           len(m_now), (': ' + ', '.join('%s-%s %.0f m' % p for p in m_now[:4])) if m_now else '', len(on_isle), len(SEAT_ISLE), len(wet_seat)))
    min_neg_meet = 10 if float(idx['world']['k']) >= 20.0 else 2
    ok('negative: the places at their undrawn points meet (the check catches it)', len(m_neg) >= min_neg_meet, '(%d pairs)' % len(m_neg))
    # 5. the rivers fall: each drawn river's bed never rises downstream by more than the rounding
    worst_r, worst_neg = 0.0, 0.0
    for r in idx['rivers']:
        bed = np.array(r['bed'] if 'bed' in r else [p[2] for p in r['pts']])
        if len(bed) > 1:
            worst_r = max(worst_r, float(np.diff(bed).max()))
            worst_neg = max(worst_neg, float(np.diff(bed[::-1]).max()))
    ok('the drawn rivers\' beds never rise downstream', len(idx['rivers']) > 0 and worst_r <= 0.05,
       '(%d rivers, worst rise %.3f m)' % (len(idx['rivers']), worst_r))
    ok('negative: a river walked upstream rises (the check catches it)', worst_neg > 1.0, '(%.1f m)' % worst_neg)
    # 5b. the rivers' numbers (its docstring)
    check_river_numbers(ok, idx)
    # 7. Mount Abora an extinct caldera cone (the owner, 2026-12-07; until then the summit stood as the strip's adopted lens
    # drew it, 1,139 m): round the bake's crater centre, on the tiles, the rim (each of 72 bearings' highest ground out to
    # 1.6 radii) closed, its lowest notch 100 m over the crater's floor (the lowest ground within 0.4 radii), its mean still
    # 900 m over Lake Erehwon (the lake's landmark), and the crater lake's row at its level inside the rim; the negative, the
    # bowl filled to the rim's mean (a plain summit)
    ab = idx.get('abora') or {}
    if ab.get('centre'):
        sc_, tc_ = ab['centre']
        R_ = float(ab['r'])
        ss, tt = np.meshgrid(np.arange(-1.6 * R_, 1.6 * R_ + 1.0, 8.0) + sc_, np.arange(-1.6 * R_, 1.6 * R_ + 1.0, 8.0) + tc_)
        hs = tiles_at(ss.ravel(), tt.ravel()).reshape(ss.shape)
        rr = np.hypot(ss - sc_, tt - tc_)
        bb = np.arctan2(tt - tc_, ss - sc_)

        def crater(G):
            rims = []
            for q in range(72):
                a = -math.pi + q * 2 * math.pi / 72
                m = (np.abs(np.angle(np.exp(1j * (bb - a)))) < math.pi / 72) & (rr <= 1.6 * R_)
                rims.append(float(np.nanmax(G[m])))
            return min(rims), float(np.mean(rims)), float(np.nanmin(G[rr < 0.4 * R_]))
        rl, rm, fl = crater(hs)
        lk = [L for L in idx['lakes'] if math.hypot(L['x'] - sc_, L['z'] - tc_) < R_]
        lake_ok = ab.get('lake_level') is None or any(abs(L['level'] - ab['lake_level']) < 0.5 for L in lk)
        ok('Mount Abora an extinct caldera cone: a closed rim 100 m over its crater floor, 900 m over the lake, its crater lake',
           rl - fl >= 100.0 and rm - CALDERA_LEVEL >= 900.0 and lake_ok and (ab.get('lake_level') is None or bool(lk)),
           '(the rim %.0f m, lowest %.0f m; the floor %.0f m; %d crater lake rows at %s m)' % (rm, rl, fl, len(lk), ab.get('lake_level')))
        rl_n, _rm, fl_n = crater(np.where(rr < R_, np.maximum(hs, rm), hs))
        ok('negative: the crater filled to its rim is a plain summit (the check catches it)', rl_n - fl_n < 100.0,
           '(%.0f m)' % (rl_n - fl_n))
        # 7b. the crater lake fills the lower half of the crater at most (the owner, 2026-12-08: "reduce fill"): its level at
        # most ABORA_LAKE_FILL + 0.05 of the way from the floor to the lowest notch; the negative, the old level 8 m under it
        lv_ = ab.get('lake_level')
        fill = lambda v: (v - ab['floor']) / max(ab['rim_low'] - ab['floor'], 1.0)
        ok('Mount Abora\'s crater lake fills at most the lower half of its crater (ABORA_LAKE_FILL)',
           lv_ is not None and fill(lv_) <= ABORA_LAKE_FILL + 0.05,
           '(%s m: %.0f%% of the floor %.0f to the notch %.0f)' % (lv_, 100 * fill(lv_ or 0.0), ab['floor'], ab['rim_low']))
        ok('negative: the lake full to 8 m under the notch would fail it', fill(ab['rim_low'] - ABORA_LAKE_FREE) > ABORA_LAKE_FILL + 0.05,
           '(%.0f%%)' % (100 * fill(ab['rim_low'] - ABORA_LAKE_FREE)))
    else:
        ok("the bake records Mount Abora's crater (World._abora_caldera)", False)
    # 8. the river banks are smooth: the ground 12 m either side of each river, every 4 m along it, has no teeth (its second
    # difference along the river, p99); the negative, the corridor's 3-cell stamp put on the same ground, which draws them
    tb = idx['tile']
    s0, t0 = tb['i'][0] * TILE, tb['j'][0] * TILE
    ni, nj = tb['i'][1] - tb['i'][0] + 1, tb['j'][1] - tb['j'][0] + 1
    M = np.zeros((nj * 1000 + 1, ni * 1000 + 1))
    for (i, j), G in Hs.items():
        M[(j - tb['j'][0]) * 1000:(j - tb['j'][0]) * 1000 + 1001, (i - tb['i'][0]) * 1000:(i - tb['i'][0]) * 1000 + 1001] = G

    def walls(G):
        """each river's cross-sections every 8 m along it, 0 to 48 m out on both sides: the steepest 8 m step up off the
        river (a wall is a cell dropped to the bed beside one left standing), p95 over the sections"""
        st = []
        out = np.arange(0.0, 48.1, 8.0)
        for r in idx['rivers']:
            p = np.array(r['pts'], float)
            L = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
            if L[-1] < 200.0:
                continue
            u = np.arange(0.0, L[-1], 8.0)
            s, t = np.interp(u, L, p[:, 0]), np.interp(u, L, p[:, 1])
            ds, dt = np.gradient(s), np.gradient(t)
            n = np.hypot(ds, dt) + 1e-9
            for sg in (-1.0, 1.0):
                ss = s[:, None] - (dt / n)[:, None] * out[None, :] * sg
                tt = t[:, None] + (ds / n)[:, None] * out[None, :] * sg
                h = ndimage.map_coordinates(G, [((tt - t0) / TCELL).ravel(), ((ss - s0) / TCELL).ravel()], order=1,
                                            mode='nearest').reshape(ss.shape)
                st.append(np.max(np.diff(h, axis=1), axis=1) / 8.0)
        return float(np.percentile(np.concatenate(st), 95)) if st else float('nan')
    teeth = walls(M)
    Ms = M.copy()
    for r in idx['rivers']:
        p = np.array(r['pts'], float)
        b = np.array(r['bed'], float)
        L = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
        u = np.arange(0.0, L[-1], TCELL * 0.5)
        i = np.round((np.interp(u, L, p[:, 0]) - s0) / TCELL).astype(int)
        j = np.round((np.interp(u, L, p[:, 1]) - t0) / TCELL).astype(int)
        hb = np.interp(u, L, b) - 0.6
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1):
                ii, jj = np.clip(i + di, 0, M.shape[1] - 1), np.clip(j + dj, 0, M.shape[0] - 1)
                Ms[jj, ii] = np.minimum(Ms[jj, ii], hb - 6.0)
    teeth_neg = walls(Ms)
    lim = BANK_GRADE * 1.5
    ok('the rivers lie in graded banks, not slots: the steepest step off a river (p95) under 1.5x the bank grade', teeth < lim,
       '(grade %.2f; the bank %.2f)' % (teeth, BANK_GRADE))
    ok('negative: a 3-cell stamp on the same ground stands as walls (the check catches it)', teeth_neg > lim, '(grade %.2f)' % teeth_neg)
    # 8b. no cliff at a valley's rim: the cross-sections out to 400 m every 16 m (the beds sit at most RIVER_CUT under the
    # ground, so no bank reaches further; past it a section meets other ground: a mountain, a lake's shore, the box's edge),
    # the steepest 16 m step (p99) no steeper than 1.25x the world's own p99 slope; the negative, a 60 m step put 200 m from
    # every river (the first banks' 600 m cap stood as such a wall, p99 9.8 on this measure out to 1.2 km)
    def rims(G):
        st = []
        out = np.arange(0.0, 400.1, 16.0)
        for r in idx['rivers']:
            p = np.array(r['pts'], float)
            L = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
            if L[-1] < 200.0:
                continue
            u = np.arange(0.0, L[-1], 32.0)
            s, t = np.interp(u, L, p[:, 0]), np.interp(u, L, p[:, 1])
            ds, dt = np.gradient(s), np.gradient(t)
            n = np.hypot(ds, dt) + 1e-9
            for sg in (-1.0, 1.0):
                ss = s[:, None] - (dt / n)[:, None] * out[None, :] * sg
                tt = t[:, None] + (ds / n)[:, None] * out[None, :] * sg
                h = ndimage.map_coordinates(G, [((tt - t0) / TCELL).ravel(), ((ss - s0) / TCELL).ravel()], order=1,
                                            mode='nearest').reshape(ss.shape)
                st.append(np.max(np.abs(np.diff(h, axis=1)), axis=1) / 16.0)
        return float(np.percentile(np.concatenate(st), 99)) if st else float('nan')
    rim = rims(M)
    lc = np.zeros(M.shape, bool)
    for r in idx['rivers']:
        p = np.array(r['pts'], float)
        ii = np.clip(np.round((p[:, 0] - s0) / TCELL).astype(int), 0, M.shape[1] - 1)
        jj = np.clip(np.round((p[:, 1] - t0) / TCELL).astype(int), 0, M.shape[0] - 1)
        lc[jj, ii] = True
    rim_neg = rims(M + 60.0 * (ndimage.distance_transform_edt(~lc) * TCELL > 200.0))
    gz_, gx_ = np.gradient(M, TCELL)
    rim_lim = 1.25 * float(np.percentile(np.hypot(gx_, gz_), 99))
    del gz_, gx_
    ok('no cliff at a river valley\'s rim: the steepest 16 m step out to 400 m (p99) no steeper than the world\'s own ground (1.25x its p99 slope)', rim < rim_lim,
       '(grade %.2f; the limit %.2f)' % (rim, rim_lim))
    ok('negative: a 60 m step 200 m from the rivers stands as a cliff (the check catches it)', rim_neg > rim_lim, '(grade %.2f)' % rim_neg)
    # 9. no ground over a river: every river point on the tiles has its ground within a metre of its bed or under it (a
    # trail's fill is cut again for its bridge); the negative, the beds 3 m lower
    def over_bed(drop):
        n, bad = 0, 0
        for r in idx['rivers']:
            p = np.array(r['pts'], float)
            h = tiles_at(p[:, 0], p[:, 1])
            m = np.isfinite(h)
            n += int(m.sum())
            bad += int((h[m] > np.array(r['bed'], float)[m] - drop + 1.0).sum())
        return n, bad
    n_rp, n_over = over_bed(0.0)
    ok('no ground stands over a river\'s bed (1 m)', n_rp > 0 and n_over == 0, '(%d river points on the tiles, %d over)' % (n_rp, n_over))
    ok('negative: the beds 3 m lower lie under the ground (the check catches it)', over_bed(3.0)[1] > n_rp // 4, '(%d over)' % over_bed(3.0)[1])
    # 10. the trails: laid on this ground, graded under the cap (over 20 m of trail), and the ground under each near its profile
    # (its bench, where one was cut) off the rivers' bridges; the negatives, a 3 m zigzag put on a profile (over the cap) and the
    # line or the profile moved (off the ground)
    trs = idx.get('trails', [])

    def grade20(P, h):
        d = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        dd = np.arange(0.0, d[-1], 5.0)
        hh = np.interp(dd, d, h)
        return float((np.abs(hh[4:] - hh[:-4]) / 20.0).max())
    g_max, g_neg, off_neg, n_tp = 0.0, 0.0, 0.0, 0
    offs = []
    town_chk = BC.theodiga_town(idx.get('rivers', []), k=idx['world']['k'])
    for tr in trs:
        a = np.array(tr['pts'], float)
        P, h = a[:, :2], a[:, 2]
        g_max = max(g_max, grade20(P, h))
        zig = h + 3.0 * (np.arange(len(h)) // 4 % 2)
        g_neg = max(g_neg, grade20(P, zig))
        hg = tiles_at(P[:, 0], P[:, 1])
        land = np.isfinite(hg) & (hg > h - 1.0) & (~BC.in_town(P, town_chk))      # off a bridge (and outside Theodiga's lots, where carve_bench skips cutting)
        n_tp += int(land.sum())
        if land.any():
            offs.append(np.abs(hg[land] - h[land]))
            off_neg = max(off_neg, float(np.percentile(np.abs(hg[land] - h[land] - 3.0), 99)))
    ok('the trails are laid (the corridor\'s two legs)', len(trs) == 2, '(%d)' % len(trs))
    ok('every trail is graded under the cap over 20 m', len(trs) > 0 and g_max <= BC.GRADE_CAP + 0.005, '(worst %.3f; the cap %.2f)' % (g_max, BC.GRADE_CAP))
    ok('negative: a 3 m zigzag on a profile passes the cap (the check catches it)', g_neg > BC.GRADE_CAP, '(%.2f)' % g_neg)
    kept = trail_lines(idx['world']['k'])
    if kept:
        # on lines of their own no bench is cut for them here: the game cuts their ledges, none deeper than LEDGE
        off = ledges(trs, tiles_at, idx['rivers'])
        ok('each trail lies near the ground, no ledge deeper than the game cuts one (%.0f m, off the rivers)' % LEDGE, off.size > 0 and off.max() < LEDGE,
           '(%d points, %.1f m at 95 of 100, %.1f at most; else tools/lay_trail_lines.py)' % (off.size, np.percentile(off, 95) if off.size else 0.0, off.max() if off.size else 0.0))
        off = ledges([dict(tr, pts=[[p[0], p[1] + 400.0, p[2]] for p in tr['pts']]) for tr in trs], tiles_at, idx['rivers'])
        ok('negative: 400 m beside its line it does not', off.size > 0 and off.max() > LEDGE, '(%.0f m)' % (off.max() if off.size else 0.0))
        got = [village_ledges(idx['rivers'], lambda s, t, by=by: tiles_at(s + by, t), k=idx['world']['k']) for by in (0.0, 40.0)]
        ok("no hillside stands in a lot of Theodiga's villages that was laid on a trail's ledge", not got[0], '(%s)' % (', '.join(a[2] for a in got[0]) or 'none'))
        ok('negative: with the land 40 m aside one does', len(got[1]) > 0, '(%s)' % ', '.join(a[2] for a in got[1]))
    else:
        # a cell is 16 m: on a 0.14 grade the profile moves 2.2 m from one cell to the next, and the cells take the nearest point's
        # (a switchback's two legs share some): the tread is drawn on the ground, which holds the bench within a metre
        off = np.concatenate(offs) if offs else np.array([9.0])
        p95, p99 = float(np.percentile(off, 95)), float(np.percentile(off, 99))
        p99_lim = 1.6 * max(1.0, math.sqrt(20.0 / float(idx['world']['k'])))
        ok('the ground under each trail is its bench (p95 within 1 m, p99 within %.2f m, off the bridges)' % p99_lim, n_tp > 0 and p95 < 1.0 and p99 < p99_lim,
           '(%d points, p95 %.2f m, p99 %.2f m)' % (n_tp, p95, p99))
        ok('negative: the profile 3 m high is off the ground (the check catches it)', off_neg > 2.0, '(%.2f m)' % off_neg)
    # 10a2. the trails arrive in Theodiga (the owner, 2026-12-09: at Gate Square, the Silt Road's head where the square cannot be
    # reached in grade, never the Salvage Road's): the Erehwon leg ends and the Qiblai leg starts at one point there
    # (bake_corridor.theodiga_arrival, from the town's record by landmark id). The lines kept for them arrive at the Silt Road's
    # head, up on the plateau: the square has lain 300 m under its rim since the town was laid again (2026-12-17). Routed here
    # they arrive at the square, on the outer kora, sharing their last ARRIVE_SHARE metres
    wk = idx['world']['k']
    gate = (BC.theodiga_arrival(idx.get('rivers', []), BC.ARRIVE_FALLBACK, k=wk) if kept
            else (BC.theodiga_arrival(idx.get('rivers', []), BC.ARRIVE_ID, k=wk)
                  or BC.theodiga_arrival(idx.get('rivers', []), BC.ARRIVE_FALLBACK, k=wk)))
    at = "the Silt Road's head" if (kept or (gate and gate['id'] == BC.ARRIVE_FALLBACK)) else 'Gate Square'
    ends = {}
    for tr in trs:
        a = np.array(tr['pts'], float)
        if tr.get('to') == 'Theodiga':
            ends['in'] = a[-1]
            ends['in_pts'] = a
        elif tr.get('from') == 'Theodiga':
            ends['out'] = a[0]
            ends['out_pts'] = a
    if gate is None or 'in' not in ends or 'out' not in ends:
        ok("the trails arrive in Theodiga, at %s" % at, False, '(gate %s, ends %s)' % (gate is not None, sorted(ends)))
    else:
        g = np.array([gate['s'], gate['t'], gate['y']])
        di = [float(np.hypot(*(ends[k][:2] - g[:2]))) for k in ('in', 'out')]
        dy = [abs(float(ends[k][2] - g[2])) for k in ('in', 'out')]
        # (the lines kept end where the road of the village there comes up to them, 16 m from the head, and on this land: the game
        # cuts the head up to 2 m into it, and grades the trails again after that)
        rd, ry = (20.0, 3.0) if kept else (10.0, 1.0)
        ok("the trails arrive in Theodiga, at %s (%s; both legs' ends within %.0f m and %.0f m of its height)" % (at, gate['id'], rd, ry),
           max(di) < rd and max(dy) < ry, '(%.1f, %.1f m off; %.1f, %.1f m in height; at %.1f m)' % (di[0], di[1], dy[0], dy[1], g[2]))
        from scipy.spatial import cKDTree
        if not kept:
            tin = cKDTree(ends['in_pts'][:, :2])
            Po = ends['out_pts']
            arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(Po[:, :2], axis=0).T))])
            sh = arc <= BC.ARRIVE_SHARE - 20.0
            dd, jx = tin.query(Po[sh, :2])
            dh = np.abs(Po[sh, 2] - ends['in_pts'][jx, 2])
            ok('the two legs share their last %.0f m up to the square (on one line within 6 m, one profile within 0.5 m)' % BC.ARRIVE_SHARE,
               float(dd.max()) < 6.0 and float(dh.max()) < 0.5, '(%.1f m apart, %.2f m in height at most)' % (float(dd.max()), float(dh.max())))
        T_ = json.load(open(BC.THEO_TOWN, encoding='utf-8'))
        salv = [l for l in T_.get('landmarks', []) if 'salvage' in str(l.get('id', '')).lower()]
        neg = BC.theodiga_arrival(idx.get('rivers', []), salv[0]['id'], k=wk) if salv else None
        dn = float(np.hypot(*(ends['in'][:2] - np.array([neg['s'], neg['t']])))) if neg else 0.0
        ok("negative: the Salvage Road's head is not the arrival (the check tells the two apart)", neg is not None and dn > 10.0, '(%.0f m)' % dn)
        # no trail crosses the town's lots (bake_corridor.arrive round them; routed on the bare ground the arrival crossed 51
        # lots, one 0.5 m from its middle): no point on a lot grown by 2 m; the negative, the straight line from the point
        # 600 m before the square to the square, crosses some
        town = BC.theodiga_town(idx.get('rivers', []), k=wk)
        if town is None:
            ok("no trail crosses Theodiga's lots", False, '(no town record)')
        else:
            n_on = sum(int(BC.on_lots(np.array(tr['pts'], float)[:, :2], town, 2.0).sum()) for tr in trs)
            ok("no trail crosses Theodiga's lots (no point on a lot grown by 2 m)", n_on == 0, '(%d points on lots)' % n_on)
            a = ends['in_pts'][:, :2]
            arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(a, axis=0).T))])
            q0 = a[int(np.searchsorted(arc, arc[-1] - 600.0))]
            line = q0 + np.outer(np.linspace(0.0, 1.0, 240), a[-1] - q0)
            n_neg = int(BC.on_lots(line, town, 2.0).sum())
            # (a line may miss them: then a line across the town's middle stands in)
            if n_neg == 0:
                line = a[-1] + np.outer(np.linspace(0.0, 1.0, 240), town['lot_c'].mean(0) - a[-1]) * 2.0
                n_neg = int(BC.on_lots(line, town, 2.0).sum())
            ok('negative: a line from the trail into the town crosses lots (the check catches it)', n_neg > 0, '(%d points)' % n_neg)
    # 10b. no trail runs in a river's channel: its longest stretch within the re-cut (RIVER_HALF + a cell) of a river's line
    # under 80 m (a crossing, 2 TRAIL_CROSS and the bench's turn); the negative, the corridor's own routes (the Theodiga-Qiblai
    # leg 834 m along the Alph)
    class _R:
        rivers = [{'pts': r['pts']} for r in idx['rivers']]
    lr = max([trail_river_runs(_R, np.array(tr['pts'], float)[:, :2], RIVER_HALF + TCELL)[0] for tr in trs] or [0.0])
    ce = json.load(open(BC.corridor_json(idx['world']['k']), encoding='utf-8'))['entries'][0]
    lr_neg = max([trail_river_runs(_R, resample(np.array(tr, float)[:, :2]), RIVER_HALF + TCELL)[0] for tr in ce['trails'] if tr] or [0.0])
    ok('no trail runs in a river\'s channel (its longest stretch within %.0f m of a river under 80 m)' % (RIVER_HALF + TCELL),
       len(trs) > 0 and lr < 80.0, '(%.0f m)' % lr)
    ok('negative: the corridor\'s routes run along the rivers (the check catches it)', lr_neg > 80.0, '(%.0f m)' % lr_neg)
    # 11. the terraces: a weight tile beside every height tile, weights on the land only (none on a wet cell), some terraced
    # ground; the negative, the wet mask taken as the weights
    n_t, on_wet, terr, neg_wet = 0, 0, 0, 0
    for (i, j) in tl:
        pt = os.path.join(OUT, 'tiles', 't_%d_%d_t.z' % (i, j))
        pw = os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % (i, j))
        if not os.path.exists(pt):
            continue
        n_t += 1
        tw8 = np.frombuffer(zlib.decompress(open(pt, 'rb').read()), np.uint8)
        ww8 = np.frombuffer(zlib.decompress(open(pw, 'rb').read()), np.uint8)
        on_wet += int(((tw8 > 64) & (ww8 == 255)).sum())
        terr += int((tw8 > 128).sum())
        neg_wet += int(((ww8 > 64) & (ww8 == 255)).sum())
    ok('every tile has its terrace weights, on the land only, and some terraced ground', n_t == len(tl) and on_wet == 0 and terr > 0,
       '(%d of %d tiles, %d samples over 0.5, %d on water)' % (n_t, len(tl), terr, on_wet))
    ok('negative: the wet mask as weights lies on water (the check catches it)', neg_wet > 0, '(%d)' % neg_wet)
    # 11b. terraces only for the farms round hamlets and villages (the owner, 2026-12-06): every terraced sample within its
    # village's farm ring, and most villages farm some terraced ground; the negative, every slope the terraces could take
    # (drawn slope 0.12 to 0.9, off the water) as the weights, which the old mask drew
    vil = villages(W, {k: (v[0], v[1]) for k, v in idx['towns'].items()})
    VP = np.array([p for _i, p, _n in vil])
    VR = np.array([farm_r(n, tid) for tid, _p, n in vil])
    far_n, far_neg, n_ter, farmed = 0, 0, 0, set()
    for (i, j) in tl:
        pt = os.path.join(OUT, 'tiles', 't_%d_%d_t.z' % (i, j))
        if not os.path.exists(pt):
            continue
        nc = int(round(TILE / CCELL)) + 1
        tw8 = np.frombuffer(zlib.decompress(open(pt, 'rb').read()), np.uint8).reshape(nc, nc)
        ww8 = np.frombuffer(zlib.decompress(open(os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % (i, j)), 'rb').read()), np.uint8).reshape(nc, nc)
        SC, TC = np.meshgrid(i * TILE + np.arange(nc) * CCELL, j * TILE + np.arange(nc) * CCELL)
        dd = np.hypot(SC[..., None] - VP[:, 0], TC[..., None] - VP[:, 1]) / VR       # in farm radii
        inside = (dd <= 1.0 + 2.0 * TCELL / VR.min()).any(-1)
        on = tw8 > 128
        n_ter += int(on.sum())
        far_n += int((on & ~inside).sum())
        for q in np.unique(np.argmin(dd, -1)[on & inside]):
            farmed.add(int(q))
        G = ndimage.zoom(Hs[(i, j)], (nc / Hs[(i, j)].shape[0], nc / Hs[(i, j)].shape[1]), order=1)[:nc, :nc]
        gz, gx = np.gradient(G, CCELL)
        sl = np.hypot(gx, gz)
        far_neg += int(((sl > 0.12) & (sl < 0.9) & (ww8 < 255) & ~inside).sum())
    in_box = [q for q, (_i, (s, t), _n) in enumerate(vil) if np.isfinite(tiles_at(np.array([s]), np.array([t]))[0])]
    ok('terraces only in the farms round hamlets and villages (none past a farm ring; 3 in 4 villages farm some)',
       n_ter > 0 and far_n == 0 and len(farmed) >= 0.75 * len(in_box),
       '(%d samples over 0.5, %d past a ring; %d of %d villages farm terraces)' % (n_ter, far_n, len(farmed), len(in_box)))
    ok('negative: every slope the terraces could take lies past the rings (the check catches it)', far_neg > 1000, '(%d)' % far_neg)
    # 12. the lakes' shores are graded: the land within 100 m of the water (the wet tiles at 32 m), its slope p99 no steeper
    # than the world's own ground (1.25x its p99 slope, as 8b); the negative, the water held in a 60 m pit (every land cell
    # past 48 m of it raised 60 m: the walls the shores stood as before, Girin and Barait's lake)
    # the drawn lakes only: each lake row's cells whose ground lies under its level (the tiles' wet field also marks the X1
    # lagunas, single 32 m cells on mountain slopes with no water drawn, and their natural slopes were the worst "shores")
    wet16 = np.zeros(M.shape, bool)
    for L in idx['lakes']:
        b = L['box']
        a0, a1 = max(0, int(math.floor((b[0] - s0) / TCELL))), min(M.shape[1], int(math.ceil((b[2] - s0) / TCELL)) + 1)
        c0, c1 = max(0, int(math.floor((b[1] - t0) / TCELL))), min(M.shape[0], int(math.ceil((b[3] - t0) / TCELL)) + 1)
        if a1 > a0 and c1 > c0:
            wet16[c0:c1, a0:a1] |= M[c0:c1, a0:a1] < L['level']
    Wm = None
    lab, nlab = ndimage.label(wet16)
    dw, near = ndimage.distance_transform_edt(~wet16, return_indices=True)
    dw *= TCELL
    ring = (dw > TCELL * 1.5) & (dw < 100.0)    # the shore: past 100 m a pond's ring reached natural hillside under the cones
    rl = lab[near[0][ring], near[1][ring]]
    del Wm, near
    order = np.argsort(rl, kind='stable')
    cuts = np.flatnonzero(np.diff(rl[order])) + 1

    def shore(G):
        """each lake's own shore (the land nearest it, out to 100 m), its slope p99; the worst lake's and how many lakes
        (one lake's wall is lost in all of them: 1.71 over 800,000 cells with Girin and Barait's walls in it). Every lake with
        20 cells of shore counts: a one-cell pond's 100 m ring holds about 120, and at the 200-cell minimum the ponds fell
        out of the 100 m band (23 lakes measured of 351)"""
        gz, gx = np.gradient(G, TCELL)
        g = np.hypot(gx, gz)[ring][order]
        worst, nl = 0.0, 0
        for part in np.split(g, cuts):
            if part.size >= 20:
                worst = max(worst, float(np.percentile(part, 99)))
                nl += 1
        return worst, nl
    sh, n_sh = shore(M)
    sh_neg = shore(M + 60.0 * (dw > 48.0))[0]
    ok('the lakes\' shores are graded: the land within 100 m of the water (slope p99) no steeper than the world\'s own ground', ring.any() and sh < rim_lim,
       '(grade %.2f; the limit %.2f; %d lakes, %d cells)' % (sh, rim_lim, n_sh, int(ring.sum())))
    ok('negative: the water in a 60 m pit stands in walls (the check catches it)', sh_neg > rim_lim, '(grade %.2f)' % sh_neg)
    # 12b. no long stretch of steep shore (the owner, 2026-12-06: a lakeside hill may stand steep, a long stretch may not):
    # the longest stretch whose land within 300 m holds a face over SHORE_STEEP under SHORE_RUN and a quarter (the measure
    # is 8-connected edge cells, rough at a corner); the negative, the same lakes in walls 100 m tall from 60 m out
    # the shore within 150 m of a trail or a route (and 48 m of a river's line, below) is left out and reported: the shores keep off
    # the ground by it (the Erehwon-Theodiga trail stood 170 m over Lake Erehwon's north-east shore, 70 m back, until leave_wall
    # took it off the wall; a shore path between lake towns stays by the water)
    tm = np.zeros(M.shape, bool)
    for tr in idx.get('routes', []) + idx['trails']:
        Pt = np.array(tr['pts'], float)
        a_, b_ = np.round((Pt[:, 0] - s0) / TCELL).astype(int), np.round((Pt[:, 1] - t0) / TCELL).astype(int)
        k_ = (a_ >= 0) & (a_ < M.shape[1]) & (b_ >= 0) & (b_ < M.shape[0])
        tm[b_[k_], a_[k_]] = True
    under = (ndimage.distance_transform_edt(~tm) * TCELL < 150.0) if tm.any() else np.zeros(M.shape, bool)
    # and a river's channel where a lake's row reaches into it (the ground under the lake's level along an outlet): its banks
    # are a river's, graded as the banks (546 m of "shore" down the outlet of the lake at -224.9, -59.2 km)
    rm = np.zeros(M.shape, bool)
    for rv in idx['rivers']:
        Pr = resample(np.array(rv['pts'], float)[:, :2])
        a_, b_ = np.round((Pr[:, 0] - s0) / TCELL).astype(int), np.round((Pr[:, 1] - t0) / TCELL).astype(int)
        k_ = (a_ >= 0) & (a_ < M.shape[1]) & (b_ >= 0) & (b_ < M.shape[0])
        rm[b_[k_], a_[k_]] = True
    if rm.any():
        under |= ndimage.distance_transform_edt(~rm) * TCELL < 48.0
    del rm
    # and Mount Abora's crater lake: a caldera's wall stands round its water by design (the owner, 2026-12-07; its whole
    # 1.5 km shore was the one steep stretch left). Reported apart, as the trails' share
    ab = idx.get('abora') or {}
    crater = np.zeros(M.shape, bool)
    if ab.get('lake_level') is not None:
        a_, b_ = int(round((ab['centre'][0] - s0) / TCELL)), int(round((ab['centre'][1] - t0) / TCELL))
        jj_, ii_ = np.ogrid[:M.shape[0], :M.shape[1]]
        crater = np.hypot(ii_ - a_, jj_ - b_) * TCELL < 1.5 * ab['r']
        under = under | crater
    _e, st_, lab_, len_, _n, _d = steep_shores(M, wet16, TCELL, exempt=under)
    longest = float(len_.max()) if len_.size else 0.0
    share = 100.0 * st_.sum() / max(_e.sum(), 1)
    st_all = steep_shores(M, wet16, TCELL)[1]
    under_m = float((st_all & under).sum()) * TCELL * 1.1
    del _e, st_, lab_, _n, _d, st_all, tm
    len_neg = steep_shores(M + 100.0 * np.clip((dw - 60.0) / 40.0, 0.0, 1.0), wet16, TCELL)[3].max()
    ok('no long stretch of steep shore (the longest under %.0f m)' % (SHORE_RUN * 1.25), longest < SHORE_RUN * 1.25,
       '(%.0f m; %.1f%% of the shore steep; %.0f m more under the trails, down rivers and round Abora\'s crater lake, left out)' % (longest, share, under_m))
    ok('negative: the lakes in walls 100 m tall stand in long steep stretches (the check catches it)', len_neg > SHORE_RUN * 1.25, '(%.0f m)' % len_neg)
    # 12c. Lake Erehwon's towns nestle in valleys (the owner, 2026-12-06: Atitlan): each lake town on land within 60 m over
    # the lake, and 150 m up its fall line a ridge on either side (the highest land 100 to 400 m off it) 15 m over the
    # valley's floor there (the next valley lies 300 m off in a close row); four in five of them. The negative, the rim a plain ramp at 0.3 from the water: no valley anywhere
    def nestled(G):
        gl = ndimage.gaussian_filter(dw, 20.0)
        gz_, gx_ = np.gradient(gl)
        n_in, n_all, low = 0, 0, 0
        for tid, v in idx['towns'].items():
            if not tid.startswith('xl.'):
                continue
            fi, fj = (v[0] - s0) / TCELL, (v[1] - t0) / TCELL
            if not (0 <= fi < M.shape[1] - 1 and 0 <= fj < M.shape[0] - 1):
                continue
            j, i = int(round(fj)), int(round(fi))
            if wet16[j, i] or dw[j, i] > 1200.0:
                continue
            n_all += 1
            h = G[j, i] - CALDERA_LEVEL
            low += h <= 60.0
            a, b = gz_[j, i], gx_[j, i]
            nn = math.hypot(a, b) or 1.0
            a, b = a / nn, b / nn
            uj, ui = fj + a * 150.0 / TCELL, fi + b * 150.0 / TCELL
            fl = ndimage.map_coordinates(G, [[uj], [ui]], order=1)[0]
            sides = []
            rmax_v = 400.0 * max(1.0, 20.0 / float(idx['world']['k']))
            for sg in (-1.0, 1.0):
                ds = np.arange(100.0, rmax_v + 1.0, 25.0) / TCELL
                sj, si = uj + sg * b * ds, ui - sg * a * ds
                m = (sj >= 0) & (sj < M.shape[0] - 1) & (si >= 0) & (si < M.shape[1] - 1)
                m[m] = ~wet16[np.round(sj[m]).astype(int), np.round(si[m]).astype(int)]
                if m.any():
                    sides.append(float(ndimage.map_coordinates(G, [sj[m], si[m]], order=1).max()) - fl)
            n_in += (h <= 60.0) and bool(sides) and min(sides) >= 15.0
        return n_in, n_all, low
    n_in, n_all, n_low = nestled(M)
    ramp = np.where(wet16, M, CALDERA_LEVEL + 0.5 + 0.3 * dw)
    neg_in, _a, _l = nestled(ramp)
    ok('Lake Erehwon\'s towns nestle in valleys (within 60 m over the lake, ridges 15 m over the floor either side; 4 in 5)',
       n_all > 0 and n_in >= 0.8 * n_all, '(%d of %d; %d within 60 m)' % (n_in, n_all, n_low))
    ok('negative: on a plain ramp no town nestles (the check catches it)', neg_in < 0.8 * max(n_all, 1), '(%d of %d)' % (neg_in, n_all))
    del ramp
    # 12d. no spire or wall on Lake Erehwon's rim and islets near the water (the owner, 2026-12-07: "this peak sticks out a bit too much
    # and this cliff looks too steep"): the rim's land within RIM_SLOPE_REACH of the lake (out of the trails' and rivers'
    # reach, as 12b) no steeper than RIM_SLOPE (the 16 m samples' slope, p99.9 within 15%; the cap is on the 8 neighbours,
    # which a central difference reads up to 1.4x on a diagonal); the negative, the spire the shots showed (200 m on 120 m,
    # 500 m west of Sitaq) put back
    labw, nw = ndimage.label(wet16)
    if nw:
        szw = ndimage.sum(np.ones(labw.shape), labw, np.arange(1, nw + 1))
        lvw = ndimage.median(M, labw, np.arange(1, nw + 1))
        qw = 1 + int(np.argmax(np.where(np.asarray(lvw) < CALDERA_LEVEL + 2.0, szw, -1)))
        lakeC = labw == qw
        labI, nI = ndimage.label(ndimage.binary_fill_holes(lakeC) & ~lakeC)
        isleC = labI == (1 + int(np.argmax(ndimage.sum(np.ones(labI.shape), labI, np.arange(1, nI + 1))))) if nI else np.zeros(M.shape, bool)
        rimC = ~isleC & ~wet16          # the rim and the islets (the spire stood on one), not the island
        zoneC = rimC & ~under & (ndimage.distance_transform_edt(~lakeC) * TCELL < RIM_SLOPE_REACH)

        def rim_steep(G):
            gz_, gx_ = np.gradient(G, TCELL)
            return float(np.percentile(np.hypot(gx_, gz_)[zoneC], 99.9)) if zoneC.any() else 0.0
        st_now = rim_steep(M)
        SS, TT = np.meshgrid(s0 + np.arange(M.shape[1]) * TCELL, t0 + np.arange(M.shape[0]) * TCELL)
        spire = np.zeros(M.shape)
        for pt20 in ((-243376.0, -67424.0), (-240500.0, -70500.0), (-234300.0, -69000.0), (-236000.0, -63900.0)):
            ps_, pt_ = map_from_k20(W, pt20)
            spire = np.maximum(spire, 200.0 * np.clip(1.0 - np.hypot(SS - ps_, TT - pt_) / 120.0, 0.0, 1.0))
        st_neg = rim_steep(M + spire * zoneC)
        del SS, TT, spire
        ok("no spire or wall on Lake Erehwon's rim within %.0f m of the water (slope p99.9 under %.2f)" % (RIM_SLOPE_REACH, RIM_SLOPE * 1.15),
           zoneC.any() and st_now <= RIM_SLOPE * 1.15, '(%.2f over %d cells)' % (st_now, int(zoneC.sum())))
        ok('negative: the spire the shots showed put back stands out (the check catches it)', st_neg > RIM_SLOPE * 1.15, '(%.2f)' % st_neg)
    else:
        ok("Lake Erehwon is in the tiles for the rim's slope check", False)
    # 12e. no breached pond standing as a column (the spire the shots showed was one, its water 64 m over its lowest bank):
    # every drawn lake of POND_DRAIN cells or fewer holds its level within POND_COLUMN of its lowest bank on the tiles' 16 m
    # samples (a 1 m pond on a plain reads 2-3 m over a bank a sample off: the drain takes those at POND_SPILL in the bake);
    # the negative, one pond's bank cut 30 m
    # the samples whose centres lie in a row's box: where Godot draws its water (wet16 above takes a sample more each side)
    lev16 = np.full(M.shape, -1e9)
    wet16 = np.zeros(M.shape, bool)
    for L in idx['lakes']:
        b = L['box']
        a0, a1 = max(0, int(math.ceil((b[0] - s0) / TCELL - 1e-6))), min(M.shape[1], int(math.floor((b[2] - s0) / TCELL + 1e-6)) + 1)
        c0, c1 = max(0, int(math.ceil((b[1] - t0) / TCELL - 1e-6))), min(M.shape[0], int(math.floor((b[3] - t0) / TCELL + 1e-6)) + 1)
        if a1 > a0 and c1 > c0:
            wet16[c0:c1, a0:a1] |= M[c0:c1, a0:a1] < L['level']
            lev16[c0:c1, a0:a1] = np.where(M[c0:c1, a0:a1] < L['level'], np.maximum(lev16[c0:c1, a0:a1], L['level']), lev16[c0:c1, a0:a1])

    def breached(G):
        labp, npd = ndimage.label(wet16)
        out, first = 0, None
        breached.at = []
        for q, sl_ in enumerate(ndimage.find_objects(labp), 1):
            s2 = tuple(slice(max(a.start - 1, 0), a.stop + 1) for a in sl_)
            comp = labp[s2] == q
            if comp.sum() > POND_DRAIN or float((lev16[s2][comp] - G[s2][comp]).max()) < 1.0:
                continue        # a film over the held shore's flat (its samples a hair under the level), not a pond
            ring = ndimage.binary_dilation(comp, np.ones((3, 3), bool)) & ~wet16[s2]
            if ring.any() and float(lev16[s2][comp].max()) - float(G[s2][ring].min()) > POND_COLUMN:
                out += 1
                first = first or (s0 + sl_[1].start * TCELL, t0 + sl_[0].start * TCELL)
                breached.at.append((s0 + sl_[1].start * TCELL, t0 + sl_[0].start * TCELL,
                                    float(lev16[s2][comp].max()) - float(G[s2][ring].min()), int(comp.sum())))
        return out, first
    n_br, at_br = breached(M)
    if os.environ.get('KRATOR_CHECK_WHERE'):
        for a_ in breached.at:
            print('    breached pond at %.0f, %.0f: %.1f m over its lowest bank, %d cells' % a_)
    Mn = M.copy()
    labp, _np = ndimage.label(wet16)
    szp = ndimage.sum(np.ones(labp.shape), labp, np.arange(1, _np + 1))
    qs = int(np.argmax(np.where(np.asarray(szp) <= POND_DRAIN, szp, -1))) + 1
    Mn[ndimage.binary_dilation(labp == qs, np.ones((3, 3), bool)) & ~wet16] -= 30.0
    n_neg, _a = breached(Mn)
    del Mn, labp, lev16
    ok('no breached pond: every small lake holds its level within %.0f m of its lowest bank' % POND_COLUMN, n_br == 0,
       '(%d breached%s)' % (n_br, ' first at %.0f, %.0f' % at_br if at_br else ''))
    ok("negative: a pond's bank cut 30 m breaches it (the check catches it)", n_neg > n_br, '(%d)' % n_neg)
    # 12f. every lake stands in a bank (dry_basins; the owner, 2026-12-08: "the big rectangle that invaded lake qiblai"):
    # no land sample within DRY_FULL of a drawn lake's water (dry_lakes: the ponds are 12e's) that the lake would flood (dry_reached: joined to it under its
    # level and DRY_LIP, off a river's channel) lies over 2 m under its level (before the fix 2.5 by 1 km south of Lake Qiblai
    # lay 20-30 m under it behind a one-cell lip); the negative, a 20 m hollow dug from Lake Qiblai's shore 250 m out
    rv16 = np.zeros(M.shape, bool)
    for rv in idx['rivers']:
        Pr = resample(np.array(rv['pts'], float)[:, :2])
        a_, b_ = np.round((Pr[:, 0] - s0) / TCELL).astype(int), np.round((Pr[:, 1] - t0) / TCELL).astype(int)
        k_ = (a_ >= 0) & (a_ < M.shape[1]) & (b_ >= 0) & (b_ < M.shape[0])
        rv16[b_[k_], a_[k_]] = True
    wbig = dry_lakes(wet16, TCELL)
    dl, (nj_, ni_) = ndimage.distance_transform_edt(~wbig, return_indices=True)
    dl *= TCELL
    band = (~wet16) & (dl > TCELL * 1.5) & (dl < DRY_FULL)
    if rv16.any():
        band &= ndimage.distance_transform_edt(~rv16) * TCELL > 2.0 * DRY_RIVER     # the lift whole only past this (dry_basins)
    levn = np.full(M.shape, -1e9)
    for L in idx['lakes']:
        b = L['box']
        a0, a1 = max(0, int(math.ceil((b[0] - s0) / TCELL - 1e-6))), min(M.shape[1], int(math.floor((b[2] - s0) / TCELL + 1e-6)) + 1)
        c0, c1 = max(0, int(math.ceil((b[1] - t0) / TCELL - 1e-6))), min(M.shape[0], int(math.floor((b[3] - t0) / TCELL + 1e-6)) + 1)
        if a1 > a0 and c1 > c0:
            levn[c0:c1, a0:a1] = np.maximum(levn[c0:c1, a0:a1], L['level'])
    lvn = levn[nj_, ni_]

    def sunk(G):
        u = band & dry_reached(G, wbig, lvn, dl, TCELL, rv16) & (G < lvn - 2.0)
        # patches of 4 samples or more (64 m): a drained pond's bed is one sample (5 m at -238.0, -77.1 km), reported apart
        lab_, n_ = ndimage.label(u, np.ones((3, 3), bool))
        if n_:
            sz_ = np.asarray(ndimage.sum(u, lab_, np.arange(1, n_ + 1)))
            u = np.isin(lab_, np.flatnonzero(sz_ >= 4) + 1)
            sunk.pits = int((sz_ < 4).sum())
        return int(u.sum()), float((lvn - G)[u].max()) if u.any() else 0.0
    sunk.pits = 0
    n_sk, d_sk = sunk(M)
    pits = sunk.pits
    qb_pt = map_from_k20(W, (-226691.0, -56446.0))
    qb = (int(round((qb_pt[0] - s0) / TCELL)), int(round((qb_pt[1] - t0) / TCELL)))     # 1:30 -229800, -59300
    Mn = M.copy()
    if 0 <= qb[1] < M.shape[0] and 0 <= qb[0] < M.shape[1]:
        jj_, ii_ = np.ogrid[:M.shape[0], :M.shape[1]]
        nearq = np.hypot(ii_ - qb[0], jj_ - qb[1]) * TCELL < 2500.0
        pit = nearq & (~wet16) & (dl > TCELL * 1.5) & (dl < 250.0)
        Mn[pit] = lvn[pit] - 20.0
    n_skn = sunk(Mn)[0]
    del Mn, levn, lvn, dl, nj_, ni_, band, rv16, wbig
    ok('every lake stands in a bank: no land within %.0f m of the water (off the rivers) over 2 m under its level' % DRY_FULL,
       n_sk == 0, '(%d samples in patches, worst %.1f m; %d one-sample pits)' % (n_sk, d_sk, pits))
    ok("negative: a 20 m pit dug 200 m off Lake Qiblai's shore is sunk (the check catches it)", n_skn > n_sk, '(%d)' % n_skn)
    # 12h. Lake Qiblai's outline is rounded (flood_basins; the owner, 2026-12-08: "Fix Lake Qiblai"): its bite (the bed south of it
    # that dry_basins had lifted to a shelf, the scale model's straight pixel edges) is water, and no stretch of its shore runs
    # straight along a row or a column of the tiles for over STRAIGHT_MAX; the negative, a 1.6 by 0.4 km bite cut from its
    # south shore again, fails it
    STRAIGHT_MAX = 640.0 * (20.0 / min(float(idx['world']['k']), 20.0))
    labq, _nq = ndimage.label(wet16, np.ones((3, 3), bool))
    fl_q = flood_lakes_for(W)[0][1]
    qi, qj = int(round((fl_q[0] - s0) / TCELL)), int(round((fl_q[1] - t0) / TCELL))
    kq = int(labq[qj, qi]) if 0 <= qj < labq.shape[0] and 0 <= qi < labq.shape[1] else 0

    def longest_straight(Q):
        best = 0
        for ax, sh in ((0, 1), (0, -1), (1, 1), (1, -1)):
            E = Q & ~np.roll(Q, sh, axis=ax)
            Ev = E if ax == 0 else E.T
            for row in Ev:
                if not row.any():
                    continue
                r = np.diff(np.concatenate([[0], row.astype(np.int8), [0]]))
                st, en = np.flatnonzero(r == 1), np.flatnonzero(r == -1)
                best = max(best, int((en - st).max()))
        return best * TCELL
    if kq:
        Q = labq == kq
        bq = ndimage.find_objects(Q.astype(int))[0]
        Qw = Q[bq[0].start - 2:bq[0].stop + 2, bq[1].start - 2:bq[1].stop + 2]
        run = longest_straight(Qw)
        bite_pt = map_from_k20(W, (-224365.0, -55987.0))
        bj, bi = int(round((bite_pt[1] - t0) / TCELL)) - (bq[0].start - 2), int(round((bite_pt[0] - s0) / TCELL)) - (bq[1].start - 2)     # 1:30 -228200, -59050
        bite_wet = bool(Qw[bj, bi]) if 0 <= bj < Qw.shape[0] and 0 <= bi < Qw.shape[1] else False
        Qn = Qw.copy()
        cols = np.flatnonzero(Qn.any(axis=0))
        mid = int(cols.mean())
        half = int(round(800.0 * (20.0 / min(float(idx['world']['k']), 20.0)) / TCELL))
        # one straight line across the span: 400 m in from the shallowest of its columns' south shores
        sh_ = [int(np.flatnonzero(Qn[:, ci]).max()) for ci in range(max(0, mid - half), min(Qn.shape[1], mid + half)) if Qn[:, ci].any()]
        if sh_:
            Qn[max(min(sh_) - int(400.0 / TCELL), 0):, max(0, mid - half):min(Qn.shape[1], mid + half)] = False
        run_n = longest_straight(Qn)
    else:
        run, bite_wet, run_n = 1e9, False, 0.0
    ok("Lake Qiblai's bite is water and its shore never runs straight along the tiles' rows or columns for over %.0f m" % STRAIGHT_MAX,
       bite_wet and run <= STRAIGHT_MAX, '(bite %s; longest straight %.0f m)' % ('water' if bite_wet else 'DRY', run))
    ok("negative: a 1.6 km straight bite cut from its south shore fails it", run_n > STRAIGHT_MAX, '(%.0f m)' % run_n)
    # 12g. the Ālph's gorge below Theodiga's dam (scale model edit 52, 5.1e52; owner 2026-12-08, "the cascade ... near the
    # original theodiga position but ... distant sightline from qiblai"): the dam's axis on the drawn Ālph (its floor below is
    # xanadu_dam_test's, see below); the line from Qiblai's lookout (2 m over its ground) to the dam's mid-height clear of the
    # ground by 30 m. Negatives: the axis 2 km east is off the river, and the line swung 900 m west onto the gorge's wall is
    # blocked
    al = [r for r in idx['rivers'] if r.get('id') == 'xd.river.0']
    if al:
        P = np.array(al[0]['pts'], float)[:, :2]
        bed = np.array(al[0]['bed'], float)
        s_ = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        alph_ax = np.array(map_from_k20(W, ALPH_AXIS))
        alph_lk = map_from_k20(W, ALPH_LOOKOUT)
        ax = int(np.argmin(np.hypot(P[:, 0] - alph_ax[0], P[:, 1] - alph_ax[1])))
        ax_d = float(np.hypot(*(P[ax] - alph_ax)))
        # (the reach's floor at ALPH_FOOT was the 1:30 world's half-scale ruin; the dam stands at 0.7 since 2026-12-08 and its
        # canyon, cut at run time down to its own foot, replaces the drawn reach: godot/tests/xanadu_dam_test.gd owns that floor.
        # Here only what the bake owns: the dam's axis lies on the drawn Ālph; the negative, the axis 2 km east, does not)
        ax_neg = float(np.min(np.hypot(P[:, 0] - alph_ax[0] - 2000.0, P[:, 1] - alph_ax[1])))
        ok("the dam's axis (godot/xanadu/xa_dam.gd AXIS_SPHERE) lies on the drawn Ālph (within 300 m)", ax_d < 300.0, '(%.0f m)' % ax_d)
        ok('negative: the axis 2 km east is off it (the check catches it)', ax_neg > 300.0, '(%.0f m)' % ax_neg)
        dam = (P[ax, 0], P[ax, 1], ALPH_FOOT + 100.0)
        footing = ALPH_FOOTING * max(1.0, 20.0 / float(idx['world']['k']))

        def clear(eye_xz, tgt):
            e = (eye_xz[0], eye_xz[1], float(tiles_at(np.array([eye_xz[0]]), np.array([eye_xz[1]]))[0]) + 2.0)
            n = int(math.hypot(tgt[0] - e[0], tgt[1] - e[1]) / 8.0)
            t = np.linspace(0.0, 1.0, n)[1:-1]
            xs_, zs_ = e[0] + (tgt[0] - e[0]) * t, e[1] + (tgt[1] - e[1]) * t
            g = tiles_at(xs_, zs_)
            # the last 150 m before the dam are its own canyon (the line meets the walls by the ruin, which stands in them), and the
            # first ALPH_FOOTING the slope the viewer stands on (the lookout's ground falls into the gorge: 2 m under the eye at 4 m)
            far = (np.hypot(xs_ - tgt[0], zs_ - tgt[1]) > 150.0) & (np.hypot(xs_ - e[0], zs_ - e[1]) > footing)
            return float(np.nanmin((e[2] + (tgt[2] - e[2]) * t - g)[far]))
        c_now = clear(alph_lk, dam)
        c_neg = clear(alph_lk, (dam[0] - 900.0, dam[1], dam[2]))
        ok("Qiblai's lookout sees Theodiga's dam: the line to its mid-height clears the ground by 30 m past the lookout's own %.0f m" % footing, c_now >= 30.0, '(%.1f m)' % c_now)
        ok("negative: the line swung 900 m west onto the gorge's wall is blocked (the check catches it)", c_neg < 0.0, '(%.1f m)' % c_neg)
        # Lake Erehwon at its level: the dam holds it, the gorge took none of it
        ere = [L for L in idx['lakes'] if abs(L['level'] + 520.01) < 0.05]
        ok("Lake Erehwon keeps its level (-520.01) in its rows", len(ere) >= 150, '(%d rows)' % len(ere))
    else:
        ok("the Ālph (xd.river.0) is in the bake for the gorge's checks", False)
    del dw, ring, wet16
    # 13. past the scale model's edge no profile is extruded: the real ground under the tiles' last band (z past 364 km), its
    # roughness along the edge (the second difference every 2 km of x, p95) 76 km past the edge under a fifth of the edge
    # row's own; the negative, the model's clamped sample (the edge row extruded), which keeps it all
    xs = np.arange(150e3, 600e3, 2000.0)
    zedge = (BS._MODEL['E'].shape[0] - 3 - XG.ORIGIN_PX[1]) * XG.M if 'E' in BS._MODEL else None
    if zedge is None:
        BS.model_base(np.zeros(1), np.zeros(1))
        zedge = (BS._MODEL['E'].shape[0] - 3 - XG.ORIGIN_PX[1]) * XG.M

    def rough(f, z):
        return float(np.percentile(np.abs(np.diff(f(xs, np.full(xs.shape, z)), 2)), 95))
    r_edge = rough(real_h, zedge - 1000.0)
    r_far = rough(real_h, zedge + 76000.0)
    r_neg = rough(BS.model_base, zedge + 76000.0)
    ok('past the scale model\'s edge the ground is no extruded profile (roughness 76 km past it under a fifth of the edge\'s)',
       r_far < 0.2 * r_edge, '(%.1f m against %.1f m)' % (r_far, r_edge))
    ok('negative: the model\'s clamped sample extrudes its edge (the check catches it)', r_neg > 0.5 * r_edge, '(%.1f m)' % r_neg)
    # 6. the town table's real points are not the drawn ones (the negative of check 4): most fall off the drawn tiles
    off = sum(1 for t in T.values() if not np.isfinite(tiles_at(np.array([t['x']]), np.array([t['z']]))[0]))
    ok('negative: the real points taken as drawn fall off the bake (the check catches it)', off > len(T) // 2, '(%d of %d off)' % (off, len(T)))
    print('bake_drawn_ground --check: %s' % ('all pass' if not fails else '%d FAIL' % len(fails)))
    return 0 if not fails else 1


def main():
    global OUT
    k = int(BC.WM.K)               # the adopted world's (world_map.K: 1:20 since 2026-12-08)
    for a in sys.argv[1:]:
        if a.startswith('--k='):
            k = int(a.split('=')[1])
        # another world beside the adopted one (a scale to compare: xanadu_open.gd --drawn-dir=res://data/<dir>/)
        if a.startswith('--out='):
            OUT = os.path.join(ROOT, 'godot', 'data', a.split('=', 1)[1])
    if '--check' in sys.argv:
        return check()
    if '--terraces' in sys.argv:
        return terraces_only(k)
    bake(k)
    return 0


if __name__ == '__main__':
    # the cached stages pickle World by its module: name it bake_drawn_ground, not __main__, so any script loads them
    sys.modules.setdefault('bake_drawn_ground', sys.modules[__name__])
    World.__module__ = 'bake_drawn_ground'
    import bake_natural_land            # noqa: E402  (the step after the four bakes: off while this one runs, and on again)
    sys.exit(bake_natural_land.around(lambda _argv: main(), sys.argv[1:], (sys.modules[__name__], 'OUT')))
