"""The hero rim's land: the one set of functions every bake step reads.

Local frame: metres, x east, y up, z south; the origin is region oidong-highrift (-609984, 1500, -53200), the lip of the
Oidong Valley above the Vale of Xanadu. The shipped heights (godot/data/world-oidong-highrift, posts every 64 m) give the
plateau, the rift floor and where the scarp runs. Between those posts everything here is ours: the rim's bays and heads,
the wall's benches, joints, gullies and dykes, and the ground underfoot.

    python -c "import land; land.report()"        # prints the path, the rim's clearances and the departures from the posts
"""
import base64
import json
import os
import tempfile

import numba as nb
import numpy as np
from numba import njit, prange
from scipy import ndimage
from scipy.interpolate import CubicSpline, PchipInterpolator

nb.set_num_threads(int(os.environ.get('HERO_THREADS', '2')))
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
CASE = os.path.join(REPO, 'godot', 'data', 'world-oidong-highrift')
OUT = os.path.join(REPO, 'godot', 'data', 'hero', 'ground')
CACHE = os.environ.get('HERO_CACHE') or os.path.join(tempfile.gettempdir(), 'krator-hero-ground')   # never in the repo
os.makedirs(CACHE, exist_ok=True)
ORIGIN = np.array([-609984.0, 1500.0, -53200.0])
SITE_PX = (1306.0 - 609984.0 / 2000.0, 1634.0 - 53200.0 / 2000.0)
SEED = 53200


# ------------------------------------------------------------------------------------------------ noise (C2, integer hash)
@njit(inline='always')
def _h(x, y, z, s):
    h = (x * 374761393 + y * 668265263 + z * 1440662683 + s * 1274126177) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    h = ((h ^ (h >> 16)) * 2246822519) & 0xFFFFFFFF
    return (h ^ (h >> 13)) & 0xFFFFFFFF


@njit(cache=True)
def rnd(x, y, s):
    return _h(x, y, 7, s) / 4294967295.0


@njit(cache=True)
def _g(h, x, y, z):
    h &= 15
    u = x if h < 8 else y
    v = y if h < 4 else (x if h == 12 or h == 14 else z)
    return (u if (h & 1) == 0 else -u) + (v if (h & 2) == 0 else -v)


@njit(cache=True)
def noise(x, y, z, s):
    ix, iy, iz = int(np.floor(x)), int(np.floor(y)), int(np.floor(z))
    fx, fy, fz = x - ix, y - iy, z - iz
    u = fx * fx * fx * (fx * (fx * 6 - 15) + 10)
    v = fy * fy * fy * (fy * (fy * 6 - 15) + 10)
    w = fz * fz * fz * (fz * (fz * 6 - 15) + 10)
    a = _g(_h(ix, iy, iz, s), fx, fy, fz)
    b = _g(_h(ix + 1, iy, iz, s), fx - 1, fy, fz)
    c = _g(_h(ix, iy + 1, iz, s), fx, fy - 1, fz)
    d = _g(_h(ix + 1, iy + 1, iz, s), fx - 1, fy - 1, fz)
    e = _g(_h(ix, iy, iz + 1, s), fx, fy, fz - 1)
    f = _g(_h(ix + 1, iy, iz + 1, s), fx - 1, fy, fz - 1)
    g = _g(_h(ix, iy + 1, iz + 1, s), fx, fy - 1, fz - 1)
    h = _g(_h(ix + 1, iy + 1, iz + 1, s), fx - 1, fy - 1, fz - 1)
    x1 = a + u * (b - a)
    x2 = c + u * (d - c)
    x3 = e + u * (f - e)
    x4 = g + u * (h - g)
    y1 = x1 + v * (x2 - x1)
    y2 = x3 + v * (x4 - x3)
    return y1 + w * (y2 - y1)


@njit(cache=True)
def fbm(x, y, z, s, n):
    a, t = 0.5, 0.0
    for k in range(n):
        t += a * noise(x, y, z, s + k * 13)
        x, y, z, a = x * 2.03 + 11.3, y * 2.03 - 7.7, z * 2.03 + 3.1, a * 0.5
    return t


@njit(cache=True)
def ridged(x, y, z, s, n):
    a, t = 0.5, 0.0
    for k in range(n):
        v = 1.0 - abs(noise(x, y, z, s + k * 17)) * 1.7
        t += a * v * v
        x, y, z, a = x * 2.05 + 4.3, y * 2.05 + 9.1, z * 2.05 - 5.7, a * 0.5
    return t


@njit(cache=True)
def smooth(a, b, x):
    t = (x - a) / (b - a)
    t = 0.0 if t < 0 else (1.0 if t > 1 else t)
    return t * t * (3 - 2 * t)


@njit(cache=True)
def lerp(a, b, t):
    return a + (b - a) * t


# ------------------------------------------------------------------------------------- joints: rock parts along its planes
@njit(cache=True)
def joint(a, b, s, merge):
    """Unit cells of a jointed rock face: rows of uneven height along the foliation, blocks of uneven width in each row,
    a share of them running on into the row above. Returns (block hash, second hash, distance to the block's edge in cells,
    place across, place up)."""
    r = int(np.floor(b))
    j0 = (rnd(r, 3, s) - 0.5) * 0.7
    if b < r + j0:
        r -= 1
        j0 = (rnd(r, 3, s) - 0.5) * 0.7
    j1 = (rnd(r + 1, 3, s) - 0.5) * 0.7
    if b >= r + 1 + j1:
        r += 1
        j0 = j1
        j1 = (rnd(r + 1, 3, s) - 0.5) * 0.7
    hh = 1.0 + j1 - j0
    lb = (b - r - j0) / hh
    k = 0.62 + 0.85 * rnd(r, 5, s)
    aa = a * k + rnd(r, 9, s) * 57.0
    c = int(np.floor(aa))
    i0 = (rnd(c, r * 7 + 1, s + 1) - 0.5) * 0.75
    if aa < c + i0:
        c -= 1
        i0 = (rnd(c, r * 7 + 1, s + 1) - 0.5) * 0.75
    i1 = (rnd(c + 1, r * 7 + 1, s + 1) - 0.5) * 0.75
    if aa >= c + 1 + i1:
        c += 1
        i0 = i1
        i1 = (rnd(c + 1, r * 7 + 1, s + 1) - 0.5) * 0.75
    ww = 1.0 + i1 - i0
    la = (aa - c - i0) / ww
    h = rnd(c, r, s + 2)
    if rnd(c, r, s + 5) < merge:
        h = 0.35 * h + 0.65 * rnd(int(np.floor(a * 0.8)), r // 3, s + 6)
    ea = min(la, 1 - la) * ww / k
    eb = min(lb, 1 - lb) * hh
    return h, rnd(c, r, s + 3), min(ea, eb), la, lb


# ------------------------------------------------------------------------------------------------------ the shipped heights
def _cell(cx, cz):
    p = os.path.join(CASE, 'chunks', 'c%+04d%+04d' % (cx, cz), 'world.json')
    if not os.path.exists(p):
        return None
    g = json.load(open(p, encoding='utf-8'))['terrain']['grid']
    b = g['heights']['b64'] if isinstance(g['heights'], dict) else g['heights']
    return g, np.frombuffer(base64.b64decode(b), np.float32).reshape(g['nz'], g['nx'])


def posts():
    """The shipped 64 m posts round the rim: x0, z0 (local), step, heights (local y); nan where no chunk is shipped."""
    c = os.path.join(CACHE, 'posts.npz')
    if os.path.exists(c):
        d = np.load(c)
        return float(d['x0']), float(d['z0']), 64.0, d['h']
    x0, z0 = -624000, -96000
    A = np.full((1001, 751), np.nan, np.float32)
    for cx in (-39, -38, -37):
        for cz in (-6, -5, -4, -3):
            r = _cell(cx, cz)
            if r is None:
                continue
            g, h = r
            i, j = int((g['x0'] - x0) / 64), int((g['z0'] - z0) / 64)
            A[j:j + g['nz'], i:i + g['nx']] = h
    h = A - ORIGIN[1]
    lx, lz = x0 - ORIGIN[0], z0 - ORIGIN[2]
    np.savez_compressed(c, x0=lx, z0=lz, h=h)
    return lx, lz, 64.0, h


_plat = None


def plateau_grid():
    """The plateau alone, as if the scarp were not there: posts below the rim take their row's first plateau value."""
    global _plat
    if _plat is not None:
        return _plat
    x0, z0, st, h = posts()
    i0, i1 = int((-1280 - x0) / st), int((5120 - x0) / st)
    j0, j1 = int((-9000 - z0) / st), h.shape[0]
    a = h[j0:j1, i0:i1].copy()
    a = a[np.isfinite(a).all(1)]
    for r in a:
        k = int(np.argmax(r > -120.0))
        r[:k] = r[k:k + 3].mean()
    a = np.concatenate([a, np.repeat(a[-1:], 60, 0)])          # south of the last shipped chunk: the last row runs on
    a = ndimage.gaussian_filter(a.astype(np.float64), 0.8)
    f = ndimage.zoom(a, 4, order=3, grid_mode=False)            # 16 m posts, smooth
    X0, Z0 = x0 + i0 * st, z0 + j0 * st
    _plat = (X0, Z0, 64.0 * (a.shape[0] - 1) / (f.shape[0] - 1), f)
    return _plat


@njit(cache=True)
def bil(A, u, v):
    n, m = A.shape
    u = min(max(u, 0.0), m - 1.001)
    v = min(max(v, 0.0), n - 1.001)
    i, j = int(u), int(v)
    fu, fv = u - i, v - j
    return (A[j, i] * (1 - fu) + A[j, i + 1] * fu) * (1 - fv) + (A[j + 1, i] * (1 - fu) + A[j + 1, i + 1] * fu) * fv


# ------------------------------------------------------------------------------------------------------------ the rim's plan
# (z, x) from south to north: heads run west into the rift, bays bite back into the plateau
RIM = np.array([
    (2600, -60), (2300, 20), (2000, -70), (1700, -20), (1420, -95), (1180, 10), (960, -75), (760, -10), (600, -48),
    (450, 6), (340, -22), (250, -4), (170, 8), (110, 10), (62, 0), (26, -16), (4, -21), (-18, -12), (-48, 16), (-84, 40),
    (-122, 47), (-158, 26), (-192, -20), (-226, -68), (-262, -108), (-304, -136), (-350, -146), (-396, -126), (-442, -84),
    (-492, -46), (-550, -32),
    (-622, -60), (-700, -118), (-790, -170), (-872, -188), (-955, -166), (-1040, -108), (-1150, -62), (-1280, -92),
    (-1420, -160), (-1540, -222), (-1670, -236), (-1800, -190), (-1940, -112), (-2100, -66), (-2290, -130),
    (-2480, -206), (-2680, -214), (-2880, -140), (-3150, -64), (-3500, -132), (-3900, -206), (-4300, -158),
    (-4800, -66), (-5400, -140), (-6100, -96), (-7000, -66), (-8200, -64)], float)
# gullies: (z at the rim, width, depth at the lip, how it leans along z per metre of fall)
GULLIES = np.array([
    (-126, 7, 10.0, .10), (-206, 9, 9.0, -.06), (-262, 7, 6.0, .08), (-338, 10, 8, -.05), (-418, 11, 9, .06), (-538, 14, 13, .05),
    (-642, 10, 8, .12), (-752, 13, 11, -.08), (-1068, 16, 15, .10), (-1236, 12, 9, 0), (-1470, 18, 14, .08), (-1868, 22, 17, -.05),
    (-2170, 20, 13, .06), (-2790, 26, 16, .04), (52, 5, 5.0, .05), (128, 7, 6, -.07), (-62, 6, 5.0, .04), (268, 10, 9, -.07), (505, 13, 11, .06),
    (860, 15, 12, .05), (1290, 18, 14, -.05)], float)
Z0R, Z1R, DZR = -8200.0, 2600.0, 0.25
_rim = None


def rim():
    """rim lines every 0.25 m of z, south to north index 0 = -8200: (the smooth line, the true lip)."""
    global _rim
    if _rim is None:
        r = RIM[np.argsort(RIM[:, 0])]
        z = np.arange(Z0R, Z1R + DZR, DZR)
        sm = CubicSpline(r[:, 0], r[:, 1])(z)
        _rim = (z, sm, _lip(z, sm, GULLIES))
    return _rim


@njit(parallel=True, cache=True)
def _lip(z, sm, gul):
    o = np.empty_like(sm)
    for i in prange(z.size):
        zz = z[i]
        v = 5.5 * noise(zz / 61.0, 3.1, 0.5, 11) + 3.2 * noise(zz / 23.0, 1.7, 0.5, 12) + 1.5 * noise(zz / 8.3, 9.2, 0.5, 13)
        for g in gul:
            t = abs(zz - g[0]) / g[1]
            if t < 6:
                v += g[2] * np.exp(-(t ** 1.25))
        o[i] = sm[i] + v
    return o


# ------------------------------------------------------------------------------------------------------------------ the path
PATH_Z = (168.0, -455.0)
_path = None


def path():
    """The rim path: points every metre from south to north, (n, 2) x z; never nearer than 2.8 m to the lip."""
    global _path
    if _path is not None:
        return _path
    z, sm, lip = rim()
    zz = np.arange(PATH_Z[0], PATH_Z[1], -1.0)
    d = 5.2 + 1.8 * np.array([noise(q / 47.0, 5.0, 0.5, 21) for q in zz]) * 1.6 + 1.0 * np.sin(zz / 19.0 + .6)
    ix = lambda q: np.clip(((q - Z0R) / DZR).astype(int), 0, z.size - 1)
    x = sm[ix(zz)] + d
    pts = np.stack([x, zz], 1)
    # push inland off the true lip, then let the line relax: a walker cuts corners but keeps off the edge
    lz = np.arange(PATH_Z[1] - 60, PATH_Z[0] + 60, 0.5)
    lp = np.stack([lip[ix(lz)], lz], 1)
    from scipy.spatial import cKDTree
    T = cKDTree(lp)
    for _ in range(140):
        dd, k = T.query(pts)
        v = pts - lp[k]
        n = v / np.maximum(dd[:, None], 1e-6)
        n[:, 0] = np.abs(n[:, 0])
        push = np.maximum(0, 3.6 - dd)[:, None] * n * 0.5
        lap = np.zeros_like(pts)
        lap[1:-1] = (pts[2:] + pts[:-2]) / 2 - pts[1:-1]
        pts = pts + push + 0.45 * lap
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(pts, axis=0).T))])
    q = np.arange(0, s[-1], 1.0)
    f = CubicSpline(s, pts)
    _path = f(q)
    return _path


# ------------------------------------------------------------------------------------------------------- the ground on top
# knolls: x, z, radius, height
KNOLLS = np.array([(74, -70, 34, 6.5), (92, -176, 40, 6.5), (52, 86, 34, 3.5), (150, -300, 85, 9.5), (185, 45, 95, 8.0),
                   (-92, -330, 44, 4.5), (60, -400, 70, 6.0), (260, -120, 110, 8.5), (300, -440, 95, 7.0), (-20, 150, 46, 3.0)], float)


@njit(cache=True)
def _macro(x, z, X0, Z0, st, P):
    y = bil(P, (x - X0) / st, (z - Z0) / st)
    y += 1.2 * fbm(x / 88.0, 0.3, z / 88.0, 31, 3) + 0.5 * fbm(x / 21.0, 0.7, z / 21.0, 33, 3)
    near = 1 - smooth(120, 420, abs(x))
    y += near * (9.5 * smooth(-95, 75, z) - 3.0 * np.exp(-((z + 125) / 62.0) ** 2))
    for i in range(KNOLLS.shape[0]):
        k = KNOLLS[i]
        wx, wz = 9.0 * noise(x / 37.0, 2.0, z / 37.0, 35 + i), 9.0 * noise(x / 37.0, 5.0, z / 37.0, 45 + i)
        t = ((x + wx - k[0]) ** 2 + (z + wz - k[1]) ** 2) / (k[2] * k[2])
        if t < 1:
            y += k[3] * (1 - t) ** 2 * (1 + 0.6 * t)
    return y


@njit(cache=True)
def _lipdrop(e):
    """how far the ground sags toward the lip: e metres inland"""
    t = max(0.0, 1 - max(e, 0.0) / 7.5)
    return 1.15 * t * t


@njit(parallel=True, cache=True)
def _ground(xs, zs, e, dp, X0, Z0, st, P, micro):
    H = np.empty((zs.size, xs.size))
    for j in prange(zs.size):
        z = zs[j]
        for i in range(xs.size):
            x = xs[i]
            y = _macro(x, z, X0, Z0, st, P) - _lipdrop(e[j, i])
            d = dp[j, i]
            # the path: trodden down, its shoulders a little raised, the middle dished
            wob = 0.24 * noise(x / 2.3, 0.1, z / 2.3, 61) + 0.16 * noise(x / 0.9, 0.4, z / 0.9, 62)
            dd = d + wob
            on = 1 - smooth(0.45, 1.15, dd)
            y += -0.15 * on + 0.055 * np.exp(-((dd - 1.35) / 0.42) ** 2)
            if micro > 0:
                off = smooth(0.9, 1.9, dd)
                # hummocks of the turf; close by, tussock feet
                y += off * (0.085 * noise(x / 1.35, 0.2, z / 1.35, 63) + 0.05 * noise(x / 0.62, 0.8, z / 0.62, 64)
                            + 0.12 * max(0.0, noise(x / 3.1, 0.6, z / 3.1, 65)))
                # stones set in the path and its edge: only their tops show
                for k in range(2):
                    sc = 0.62 if k == 0 else 0.29
                    ux, uz = x / sc, z / sc
                    ix, iz = int(np.floor(ux)), int(np.floor(uz))
                    best = 0.0
                    for a in range(-1, 2):
                        for b in range(-1, 2):
                            q = rnd(ix + a, iz + b, 71 + k)
                            if q < (0.40 if k == 0 else 0.34):
                                cx = ix + a + 0.2 + 0.6 * rnd(ix + a, iz + b, 73 + k)
                                cz = iz + b + 0.2 + 0.6 * rnd(ix + a, iz + b, 75 + k)
                                th = rnd(ix + a, iz + b, 77 + k) * 3.1416
                                r = 0.24 + 0.22 * rnd(ix + a, iz + b, 79 + k)
                                gx, gz = ux - cx, uz - cz
                                px, pz = gx * np.cos(th) + gz * np.sin(th), -gx * np.sin(th) + gz * np.cos(th)
                                m = (abs(px) / r) ** 2.6 + (abs(pz) / (r * 0.68)) ** 2.6
                                if m < 1:
                                    best = max(best, (1 - m) ** 0.4 * r * sc * (0.42 if k == 0 else 0.5))
                    y += best * (1 - smooth(0.7, 2.6, dd))
            H[j, i] = y
    return H


def dist_maps(xs, zs, tol=0.0):
    """signed metres inland of the lip, and metres to the path's centre line, on a grid, both held at
    18 (kept in the cache folder)"""
    import hashlib
    from scipy.spatial import cKDTree
    z, sm, lip = rim()
    key = hashlib.md5(lip.tobytes() + path().tobytes() + np.array([xs[0], xs[-1], len(xs), zs[0], zs[-1], len(zs)], float).tobytes()).hexdigest()[:12]
    c = os.path.join(CACHE, 'dist-%s.npz' % key)
    if os.path.exists(c):
        q = np.load(c)
        return q['e'].astype(float), q['d'].astype(float)
    st = max(0.25, abs(xs[1] - xs[0]))
    q = np.arange(max(zs.min() - 80, Z0R), min(zs.max() + 80, Z1R), min(st, 1.0) * 0.5)
    L = np.stack([np.interp(q, z, lip), q], 1)
    X, Z = np.meshgrid(xs, zs)
    pt = np.stack([X.ravel(), Z.ravel()], 1)
    e = np.minimum(cKDTree(L).query(pt, workers=2, distance_upper_bound=18.0)[0], 18.0).reshape(X.shape)
    e = np.where(X > np.interp(Z, z, lip), e, -e)
    p = path()
    f = CubicSpline(np.arange(len(p)), p)(np.arange(0, len(p) - 1, 0.1))
    d = np.minimum(cKDTree(f).query(pt, workers=2, distance_upper_bound=18.0)[0], 18.0).reshape(X.shape)
    np.savez(c, e=e.astype(np.float32), d=d.astype(np.float32))
    return e, d


def ground(xs, zs, micro=1, maps=None):
    """the drawn ground: turf and path inland, and past the lip the rock shelf as far as edge_maps() says"""
    e, d = maps if maps is not None else dist_maps(xs, zs)
    X0, Z0, st, P = plateau_grid()
    H = _ground(np.asarray(xs, float), np.asarray(zs, float), e, d, X0, Z0, st, P, micro)
    q = shelf(xs, zs, H)
    return q[0]


WIN = dict(core=(-192.0, -544.0, 0.25, 1280, 3072), outer=(-512.0, -1536.0, 1.0, 1536, 2048))     # the baked maps' windows


def window(k):
    """a map window's ground, kept in the cache folder until this file changes: (xs, zs, {H, e, d, slab, crack}); e is
    metres to the outer edge of the shelf, d metres to the path"""
    import hashlib
    x0, z0, st, nx, nz = WIN[k]
    xs, zs = x0 + st * np.arange(nx), z0 + st * np.arange(nz)
    c = os.path.join(CACHE, 'ground-%s-%s.npz' % (k, hashlib.md5(open(__file__, 'rb').read()).hexdigest()[:12]))
    if not os.path.exists(c):
        e, d = dist_maps(xs, zs)
        X0, Z0, s, P = plateau_grid()
        H, E, slab, crack = shelf(xs, zs, _ground(xs, zs, e, d, X0, Z0, s, P, 1 if k == 'core' else 0))
        np.savez(c, **{n: v.astype(np.float32) for n, v in dict(H=H, e=E, d=d, slab=slab, crack=crack).items()})
    q = np.load(c)
    return xs, zs, {n: q[n].astype(float) for n in q.files}


def shelf(xs, zs, H=None):
    """on a grid: (height with the shelf laid in, metres to its outer edge, how much of it is bare rock, cracks).
    The shelf is the wall's own top (wall_base) with slabs on it; inland it goes under the turf, and here and there
    the turf wears through to the same rock."""
    xs, zs = np.asarray(xs, float), np.asarray(zs, float)
    t = wall_tables()
    zb = t['z0'] + t['dz'] * np.arange(len(t['lip']))
    X, Z = np.meshgrid(xs, zs)
    lx = np.interp(Z, zb, t['lip'])
    p = np.where(X < lx, 99.0, -99.0)
    m = np.abs(X - lx) < 60
    x, z = X[m], Z[m]
    q = z.copy()
    for _ in range(6):                                          # the point of the lip each cell lies straight out from
        lx, ax, az = (np.interp(q, zb, t[k]) for k in ('lip', 'nx', 'nz'))
        w = ax * (x - lx) + az * (z - q)
        q = q + 0.7 * (z - q - az * w)
    p[m] = w
    U = np.zeros(X.shape)
    U[m] = q
    ws = np.interp(U, zb, t['ws'])
    y0 = np.interp(U, zb, t['y0'])
    if H is None:
        H = np.zeros(X.shape)
    O = np.empty(X.shape + (3,))
    _shelf(X, Z, p, U, ws, y0, t['BY'], (U - t['z0']) / t['dz'], H, O)
    return O[..., 0], ws + 0.75 - p, O[..., 1], O[..., 2]


@njit(parallel=True, cache=True)
def _shelf(X, Z, p, U, ws, y0, BY, ku, H, O):
    for j in prange(X.shape[0]):
        for i in range(X.shape[1]):
            x, z, v, w = X[j, i], Z[j, i], p[j, i], ws[j, i]
            h = H[j, i]
            # bones of the rock wearing through the turf: long low backs along the foliation
            bone = fbm(x / 7.5 + z / 26.0, 0.3, z / 15.0 - x / 40.0, 331, 4)
            inl = max(-v, 0.0)
            show = smooth(0.20, 0.34, bone + 0.30 * np.exp(-inl / 5.0) - 0.0011 * min(inl, 60.0))
            u = U[j, i] + 0.18 * x
            sy, c = _slabs(u, v if v > -1.4 else -1.4, w)
            by, crack = 0.0, 0.0
            if v > -14.0:
                k = min(max(int(ku[j, i]), 0), BY.shape[0] - 2)
                f = ku[j, i] - k
                q = min(max(v, 0.0), w + 1.8)                    # held past the edge, where nothing is drawn
                g = int(q)
                by = lerp(lerp(BY[k, g], BY[k, g + 1], q - g), lerp(BY[k + 1, g], BY[k + 1, g + 1], q - g), f)
            on = smooth(-1.5, 0.7, v + 1.1 * noise(x / 2.1, 0.7, z / 2.1, 333))
            if v > -1.6:
                h = lerp(h, y0[j, i] - by + sy * (1 - smooth(w + 0.2, w + 2.2, v)), smooth(-1.5, 0.4, v))
                crack = c * on
            if show > 0 and v <= 0.5:
                wu = u + 0.7 * noise(u / 2.7, 0.3, x / 2.3, 345) + 0.2 * noise(u / 0.7, 0.1, x / 0.7, 346)
                a, a2, e, la, lb = _plates(wu / 3.3, (x + 0.4 * z + 0.6 * noise(x / 2.2, 0.4, z / 2.9, 347)) / 1.5, 185)
                c3 = np.exp(-(e * 1.5 / 0.10) ** 2)
                k3 = show * (1 - on)
                h += k3 * (0.10 + 0.20 * (a - 0.35) + lb * 1.5 * 0.16 * (a2 - 0.3) - 0.12 * c3)
                crack = max(crack, c3 * k3)
            O[j, i, 0] = h
            O[j, i, 1] = max(on, show)
            O[j, i, 2] = crack


@njit(parallel=True, cache=True)
def _macro_pts(x, z, X0, Z0, st, P):
    o = np.empty(x.size)
    for i in prange(x.size):
        o[i] = _macro(x[i], z[i], X0, Z0, st, P)
    return o


def macro(x, z):
    x, z = np.asarray(x, float), np.asarray(z, float)
    X0, Z0, st, P = plateau_grid()
    return _macro_pts(x.ravel(), z.ravel(), X0, Z0, st, P).reshape(x.shape)


# ------------------------------------------------------------------------------------------------------------------ the wall
SHELF = np.radians(17.0)
FLOOR = -850.0          # the rift floor at the wall's foot (the shipped posts: 648-651 m)
DIP = (0.0, 0.0)


def wall_base(z, pmax=1150.0, dp=1.0):
    """The wall without its joints: for each z a profile every dp metres of arc from the lip down: (west offset, y).
    Cliffs stand at 80-88 degrees between two broken benches; talus from about 700 m down."""
    z = np.asarray(z, float)
    n = lambda s, k, o=0.5: np.array([noise(q / s, k, o, 81) for q in z])
    p = np.arange(0, pmax + dp, dp)
    zr, sm, lip = rim()
    y0 = macro(np.interp(z, zr, lip), z) - _lipdrop(0.0)
    D1 = 58 + 40 * n(190., 1.0) - 0.04 * np.clip(z, -900, 300)
    B1 = np.clip(0.52 + 1.5 * n(105., 2.0), 0, 1.15)            # how wide the upper bench is here: 0 where the cliff runs through
    D2 = 300 + 85 * n(330., 3.0)
    B2 = np.clip(0.60 + 1.35 * n(170., 4.0), 0, 1.2)
    D3 = 640 + 130 * n(290., 6.0) + 60 * n(120., 7.0)
    ws = np.clip(3.2 + 11.0 * n(29., 8.0) + 5.0 * n(9., 8.6), 0.0, 9.0)      # the shelf's width
    r0 = 1.1 + 0.8 * n(33., 8.0)
    a1 = np.radians(85.5 + 4.5 * n(140., 9.0))
    a2 = np.radians(83.0 + 6.0 * n(190., 10.0))
    a3 = np.radians(81.0 + 6.0 * n(240., 11.0))
    X, Y = np.zeros((z.size, p.size)), np.zeros((z.size, p.size))
    x, d = np.zeros(z.size), np.zeros(z.size)
    tal = np.radians(36.0)
    bench = np.radians(39.0)
    for i in range(1, p.size):
        s = p[i]
        th = a1.copy()
        h1, h2 = 6 + 20 * B1, 10 + 34 * B2
        w1 = (d > D1) & (d < D1 + h1) & (B1 > 0.12)
        w2 = (d > D2) & (d < D2 + h2) & (B2 > 0.12)
        th = np.where(d > D1 + h1, a2, th)
        th = np.where(d > D2 + h2, a3, th)
        th = np.where(w1 | w2, bench, th)
        t3 = np.clip((d - D3) / 60.0, 0, 1)
        th = th + (tal - th) * t3 * t3 * (3 - 2 * t3)
        ro = np.clip((s - ws) / np.maximum(r0, 0.5) / 1.45, 0, 1)
        th = SHELF + (th - SHELF) * (ro * (2 - ro))
        x = x + np.cos(th) * dp
        d = d + np.sin(th) * dp
        flat = np.clip((d - (-FLOOR + y0 - 14)) / 14.0, 0, 1)
        d = np.minimum(d, -FLOOR + y0 + 2)
        X[:, i], Y[:, i] = x, d
    return p, y0, X, Y, dict(D1=D1, B1=B1, D2=D2, B2=B2, D3=D3, ws=ws)


@njit(cache=True)
def _joints(x, y, z, near, massive):
    """The rock's own relief, outward metres, at a point of the smooth wall. Returns (relief, crack 0..1, foliation place)."""
    w1 = 7.0 * noise(x / 90.0, y / 70.0, z / 90.0, 101) + 2.4 * noise(x / 25.0, y / 21.0, z / 25.0, 102)
    w2 = 6.0 * noise(x / 80.0, y / 95.0, z / 80.0, 103) + 1.8 * noise(x / 19.0, y / 23.0, z / 19.0, 104)
    b = y + 0.21 * z - 0.12 * x + w1                             # the foliation dips gently north and east
    a = z - 0.10 * y + w2                                        # joints lean a little off the plumb
    # how broken the rock is here
    m = 0.30 + 1.15 * smooth(-0.32, 0.36, noise(x / 130.0, b / 62.0, z / 130.0, 105) + 0.35 * noise(x / 40.0, b / 26.0, z / 40.0, 106))
    m = lerp(m, 0.35, massive)
    crack = 0.0
    d = 7.0 * fbm(a / 120.0, b / 150.0, 0.5, 110, 3)
    # pillars: tall blocks between master joints, standing out from some depth down
    h, h2, e, la, lb = joint(a / 31.0, b / 88.0, 111, 0.5)
    d += 13.0 * (h ** 1.3) - 5.0 + (la - 0.5) * 31.0 * 0.62 * (h2 - 0.5) - (lb - 0.5) * 5.0 * rnd(int(h * 1e6), 1, 113)
    c = np.exp(-(e * 31.0 / 1.3) ** 2)
    d -= 3.2 * c
    crack = max(crack, 0.85 * c)
    h, h2, e, la, lb = joint(a / 11.0 + 3.3, b / 8.6 + 0.7, 121, 0.45)
    d += m * (4.4 * (h ** 1.6) + (la - 0.5) * 11.0 * 0.80 * (h2 - 0.5) + (lb - 0.5) * 8.6 * 0.30 * (rnd(int(h2 * 1e6), 1, 123) - 0.62) - 1.2)
    c = np.exp(-(e * 9.8 / 0.42) ** 2)
    d -= m * 0.9 * c
    crack = max(crack, 0.75 * c * min(m, 1.0))
    h, h2, e, la, lb = joint(a / 3.7 + 7.1, b / 2.5 + 0.2, 131, 0.4)
    d += m * (1.25 * (h ** 1.5) + (la - 0.5) * 3.7 * 0.75 * (h2 - 0.5) + (lb - 0.5) * 2.5 * 0.34 * (rnd(int(h2 * 1e6), 1, 133) - 0.6) - 0.35)
    c = np.exp(-(e * 3.1 / 0.15) ** 2)
    d -= m * 0.28 * c
    crack = max(crack, 0.6 * c * min(m, 1.0))
    if near > 0:
        h, h2, e, la, lb = joint(a / 1.25 + 1.9, b / 0.72 + 0.4, 141, 0.35)
        d += near * m * (0.36 * (h ** 1.4) + (la - 0.5) * 1.25 * 0.6 * (h2 - 0.5) + (lb - 0.5) * 0.72 * 0.4 * (rnd(int(h2 * 1e6), 1, 143) - 0.6) - 0.08)
        c = np.exp(-(e * 1.0 / 0.05) ** 2)
        d -= near * m * 0.08 * c
        crack = max(crack, 0.4 * c * near)
        d += near * 0.10 * fbm(x / 0.9, y / 0.7, z / 0.9, 145, 3)
    # hard and soft bands of the gneiss weather unevenly
    q = b / 5.6
    d += 0.95 * noise(q, 0.3, a / 260.0, 151) + 0.42 * noise(q * 2.9, 0.7, a / 90.0, 152) + 0.16 * noise(q * 8.0, 0.1, a / 40.0, 153)
    d += 0.7 * fbm(x / 8.0, y / 8.0, z / 8.0, 155, 3)
    return d, crack, b


@njit(cache=True)
def _gully(z, d, gul):
    """how far the wall is cut back at depth d (metres), and how much debris a gully lays at its foot"""
    cut, fan = 0.0, 0.0
    for i in range(gul.shape[0]):
        g = gul[i]
        zc = g[0] + g[3] * d + 7.0 * noise(d / 55.0, i * 3.7, 0.5, 161)
        deep = g[2] * (1.0 + 2.1 * smooth(0, 150, d)) * (1 - 0.75 * smooth(480, 760, d))
        w = g[1] * (1.0 + 1.6 * smooth(0, 240, d))
        t = abs(z - zc) / w
        if t < 7:
            cut += deep * np.exp(-(t ** 1.15))
        wf = 60.0 + 0.25 * d
        t = (z - zc) / wf
        if t * t < 9:
            fan += g[2] * 1.5 * np.exp(-t * t)
    return cut, fan


@njit(cache=True)
def _plates(u, v, sd):
    """irregular plates: (a number of its own, another, distance to the nearest joint, place in the plate u, v)"""
    iu, iv = int(np.floor(u)), int(np.floor(v))
    b1, q1, q2, cu, cv = 1e9, 0.0, 0.0, 0.0, 0.0
    for a in range(-1, 2):
        for b in range(-1, 2):
            x, y = iu + a + 0.08 + 0.84 * rnd(iu + a, iv + b, sd), iv + b + 0.08 + 0.84 * rnd(iu + a, iv + b, sd + 1)
            d = (x - u) ** 2 + (y - v) ** 2
            if d < b1:
                b1, cu, cv = d, x, y
                q1, q2 = rnd(iu + a, iv + b, sd + 2), rnd(iu + a, iv + b, sd + 3)
    e = 9.0
    for a in range(-2, 3):
        for b in range(-2, 3):
            x, y = iu + a + 0.08 + 0.84 * rnd(iu + a, iv + b, sd), iv + b + 0.08 + 0.84 * rnd(iu + a, iv + b, sd + 1)
            dx, dy = x - cu, y - cv
            l = np.sqrt(dx * dx + dy * dy)
            if l > 1e-5:
                e = min(e, (0.5 * (x + cu) - u) * dx / l + (0.5 * (y + cv) - v) * dy / l)
    return q1, q2, e, u - cu, v - cv


@njit(cache=True)
def _slabs(u, v, w):
    """The top of the shelf: broken plates of the foliated rock, each lying nearly flat a step below the one inland.
    u along the rim, v outward from the turf, w the shelf's width. Returns (height above the shelf's slope, crack)."""
    t = 0.3057                                                   # tan of SHELF
    uu = u + 0.9 * noise(u / 3.1, 0.2, v / 2.3, 341) + 0.30 * noise(u / 0.8, 0.5, v / 0.7, 342)
    vv = v + 0.8 * noise(u / 3.7, 0.9, v / 2.9, 343) + 0.24 * noise(u / 0.7, 0.8, v / 0.6, 344)
    q, q2, e, a, b = _plates(uu / 4.3 + 0.12 * vv, vv / 1.9 + 0.35, 181)
    y = t * b * 1.9 * 0.92 + 0.42 * (q - 0.55) + a * 4.3 * 0.05 * (q2 - 0.5) + b * 1.9 * 0.12 * (q2 - 0.62)     # the scans laid on it give the rest
    d = e * 1.9
    c = np.exp(-(d / 0.13) ** 2)
    y -= 0.20 * c * (0.4 + q2) + 0.06 * np.exp(-(d / 0.30) ** 2)
    g, g2, e2, a2, b2 = _plates(uu / 1.55 + 4.1, vv / 0.72 + 0.2, 183)
    y += (0.12 * (g - 0.5) + a2 * 1.55 * 0.08 * (g2 - 0.5)) * (0.35 + 0.65 * q2)
    c2 = np.exp(-(e2 * 0.72 / 0.06) ** 2) * smooth(0.25, 0.6, q2 * 0.6 + g * 0.5)
    y -= 0.12 * c2
    # it comes up from under the turf
    y = y * smooth(-1.4, 0.8, v) - 0.45 * (1 - smooth(-1.2, 0.6, v))
    return y, max(c, 0.7 * c2)


@njit(parallel=True, cache=True)
def _wall(zg, pg, bz0, bdz, bdp, BX, BY, y0s, lipx, nx, nz, D3, WS, gul, near, out, crk, fol, dep):
    """points of the wall at z = zg[i], arc p = pg[j] (p < 0 runs inland under the turf)"""
    for i in prange(zg.size):
        z = zg[i]
        u = (z - bz0) / bdz
        k = min(max(int(u), 0), BX.shape[0] - 2)
        f = u - k
        lx, ax, az = lerp(lipx[k], lipx[k + 1], f), lerp(nx[k], nx[k + 1], f), lerp(nz[k], nz[k + 1], f)
        y0 = lerp(y0s[k], y0s[k + 1], f)
        d3 = lerp(D3[k], D3[k + 1], f)
        for j in range(pg.size):
            p = pg[j]
            if p < 0:
                bx, by = p, 0.0
            else:
                v = min(p / bdp, BX.shape[1] - 1.001)
                m = int(v)
                g = v - m
                bx = lerp(lerp(BX[k, m], BX[k, m + 1], g), lerp(BX[k + 1, m], BX[k + 1, m + 1], g), f)
                by = lerp(lerp(BY[k, m], BY[k, m + 1], g), lerp(BY[k + 1, m], BY[k + 1, m + 1], g), f)
            cut, fan = _gully(z, by, gul)
            top = smooth(3, 40, by)
            # the bench and the talus are loose stuff: the joints fade there
            tl = smooth(d3, d3 + 70, by)
            wx, wz = lx + ax * bx, z + az * bx
            wy = y0 - by
            r, c, b = _joints(wx, wy, wz, near, 0.0)
            ws = lerp(WS[k], WS[k + 1], f)
            on = 1 - smooth(ws + 0.2, ws + 2.2, p)                 # 1 on the shelf, 0 on the face
            # just below the shelf the face may stand out but hardly falls back under it
            hang = 1 - smooth(4, 20, by - ws * 0.3)
            r = r * (0.45 + 0.55 * smooth(0, 24, max(p - ws, 0.0)))
            if r < 0:
                r = r * (1 - hang) - 0.35 * hang * min(-r, 1.2)
            r = r * (1 - tl) + tl * (1.1 * fbm(wx / 9.0, 0.2, wz / 9.0, 171, 4) + 3.5 * fbm(wx / 47.0, 0.6, wz / 47.0, 172, 3))
            hor = r - cut * top + fan * tl * 1.6
            sy, sc = 0.0, 0.0
            if on > 0:
                sy, sc = _slabs(wz + 0.18 * wx, p, ws)
            # outward is west along the plan's normal on the face, up on the shelf
            out[i, j, 0] = wx + ax * hor * (1 - on)
            out[i, j, 2] = wz + az * hor * (1 - on)
            out[i, j, 1] = wy + on * sy - 0.45 * (1 - smooth(ws + 0.1, ws + 1.1, p))      # the ground lies on it (shelf())
            c = c * (1 - on) + sc * on
            crk[i, j] = c * (1 - tl)
            fol[i, j] = b
            dep[i, j] = by


_wb = None


def wall_tables():
    global _wb
    if _wb is None:
        zb = np.arange(-7600.0, 2400.0, 2.0)
        p, y0, BX, BY, q = wall_base(zb)
        zr, sm, lip = rim()
        # the wall forgets the lip's small notches: it hangs from a line a little smoothed
        l = ndimage.gaussian_filter1d(lip, 9.0 / DZR)
        lx = np.interp(zb, zr, l)
        g = np.gradient(ndimage.gaussian_filter1d(lip, 30.0 / DZR), DZR)
        s = np.interp(zb, zr, g)
        n = np.hypot(1, s)
        _wb = dict(z0=zb[0], dz=2.0, dp=1.0, BX=BX, BY=BY, y0=y0, lip=lx, nx=-1 / n, nz=s / n, D3=q['D3'], ws=q['ws'], q=q)
    return _wb


def wall(zg, pg, near=0.0):
    t = wall_tables()
    zg, pg = np.asarray(zg, float), np.asarray(pg, float)
    out = np.empty((zg.size, pg.size, 3))
    crk, fol, dep = (np.empty((zg.size, pg.size)) for _ in range(3))
    _wall(zg, pg, t['z0'], t['dz'], t['dp'], t['BX'], t['BY'], t['y0'], t['lip'], t['nx'], t['nz'], t['D3'], t['ws'], GULLIES, near, out, crk, fol, dep)
    return out, crk, fol, dep


def report():
    p = path()
    z, sm, lip = rim()
    L = np.stack([lip, z], 1)
    from scipy.spatial import cKDTree
    d = cKDTree(L).query(p)[0]
    y = macro(p[:, 0], p[:, 1])
    g = np.abs(np.gradient(y))
    print('path %d m, nearest the lip %.2f m, steepest %.0f%%, y %.1f..%.1f' % (len(p), d.min(), g.max() * 100, y.min(), y.max()))
    x0, z0, st, h = posts()
    zz = np.arange(-7000, 2000, 64.0)
    far = []
    for q in zz:
        j = int(round((q - z0) / st))
        if 0 <= j < h.shape[0]:
            r = h[j]
            k = int(np.argmax(r > -120))
            far.append((q, x0 + k * st, np.interp(q, z, sm)))
    far = np.array(far)
    print('our rim against the shipped first plateau post: mean %.0f m west, most %.0f m' % ((far[:, 1] - far[:, 2]).mean(), np.abs(far[:, 1] - far[:, 2]).max()))


if __name__ == '__main__':
    report()
