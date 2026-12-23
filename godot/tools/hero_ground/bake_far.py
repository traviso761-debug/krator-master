"""The far land seen from the rim: the rift floor stepping down to Xanadu's lake, the plateau behind, the ranges beyond.
A polar grid round the path. Heights are the shipped 64 m posts out to 14 km and the region raster past them; what lies
between the posts is ours (the shipped floor is a plane there): the rift's floor as bake_rift.py has cut it, and beyond its
25 km the fault blocks here.

    python bake_far.py        # writes far.bin (reads w/rift.npz when bake_rift.py has made it)
"""
import json
import os
import time

import numpy as np
from numba import njit, prange
from PIL import Image
from scipy import ndimage
from scipy.interpolate import PchipInterpolator

import land
import meshpack
import pack
import trace
from bake_wall import normals
from land import fbm, noise, ridged, smooth

CENTRE = (-40.0, -160.0)
LAKE = -1684.0 - land.ORIGIN[1]
RIFT = (-25800.0, -21700.0, 25600.0, 25600.0)       # the square bake_rift.py cuts: its corner and size
# past the wall's own patches the shipped scarp runs north and south as straight as a ruler for 35 km, and from the path one
# looks right along it. Heads and bays of ours: z, how far the edge stands off the shipped one (west is minus)
HEADS = np.array([(-46000, -6000), (-41000, -7600), (-36000, -2600), (-31000, -4800), (-27000, -900), (-23000, -1500), (-19500, -200),
                  (-16600, -1850), (-14200, -500), (-12000, 250), (-9700, -640), (-8300, -120), (-7500, 0), (-6500, 0),
                  (2600, 0), (3700, 150), (5400, -420), (7200, 240), (9800, -1150), (12800, -300), (16500, -1700), (20500, -700),
                  (26000, -3700), (32000, -1500), (39000, -4300), (46000, -3000)], float)


def rim():
    """the rim line every 2 m of z out to the last posts: z of the first, the step, the edge, and how far it stands off the shipped one"""
    zr, sm, lip = land.rim()
    z = np.arange(HEADS[0, 0], HEADS[-1, 0], 2.0)
    off = PchipInterpolator(HEADS[:, 0], HEADS[:, 1])(np.clip(z, HEADS[0, 0], HEADS[-1, 0]))
    g = np.clip((-7500 - z) / 4000, 0, 1) * (1 + np.clip((-12000 - z) / 20000, 0, 1.5))
    g += np.clip((z - 2600) / 3000, 0, 1) * (1 + np.clip((z - 12000) / 20000, 0, 1.5))
    off += g * np.array([260 * land.fbm(q / 2100.0, 0.3, 0.5, 221, 4) for q in z])
    return z[0], 2.0, np.interp(z, zr, lip) + off, off


def region():
    """the scale model's cut west and north of the rim, 500 m cells: x0, z0, step (local), heights, water"""
    D = os.path.join(land.REPO, 'openworld', 'xanadu-oidong-highrift', 'data')
    h = json.load(open(os.path.join(D, 'region.json'), encoding='utf-8'))['heights']
    im = np.array(Image.open(os.path.join(D, 'elev.png'))).astype(np.float64)
    e = h['lo'] + (h['hi'] - h['lo']) * (im[..., 0] * 65536 + im[..., 1] * 256 + im[..., 2]) / 16777215.0
    w = np.array(Image.open(os.path.join(D, 'wlev.png'))).sum(-1) > 0
    px, py = land.SITE_PX
    x0 = (h['origin_cell'][0] / h['su'] - px) * 2000.0
    z0 = (h['origin_cell'][1] / h['sv'] - py) * 2000.0
    return x0, z0, 2000.0 / h['su'], e - land.ORIGIN[1], w


def shelf(h, x0, z0):
    """the shipped posts with the scarp filled: each row's plateau runs on west at the height of its first posts. The edge is
    where the rim line has it, and that wanders up to 200 m off the posts' own; between the two they hold the drop. As far as
    the wall's patches go this is the ground they and the near land stand on (land.plateau_grid)"""
    f = h.astype(np.float64)
    i0, i1, i2, i3 = (int(round((q - x0) / 64)) for q in (-1408, 256, 512, 1216))
    for r in f:
        k = i0 + int(np.argmax(r[i0:i2] > np.median(r[i1:i3]) - 45.0))
        r[:k + 1] = r[k + 1:k + 4].mean()
    f = ndimage.gaussian_filter(f, 0.8)
    X0, Z0, st, P = land.plateau_grid()
    z, x = z0 + 64.0 * np.arange(f.shape[0]), x0 + 64.0 * np.arange(f.shape[1])
    near = ndimage.map_coordinates(P, np.meshgrid((z - Z0) / st, (np.maximum(x, X0) - X0) / st, indexing='ij'), order=1, mode='nearest')
    w = np.clip((z + 8800) / 1200, 0, 1)[:, None] * np.clip((5000 - x) / 600, 0, 1)[None]
    return f * (1 - w) + near * w


@njit(cache=True)
def cubic(A, u, v):
    """Catmull-Rom between the posts: straight lines between them crease every 64 m, and a low sun shows each crease"""
    n, m = A.shape
    u = min(max(u, 1.0), m - 2.001)
    v = min(max(v, 1.0), n - 2.001)
    i, j = int(u), int(v)
    s, t = u - i, v - j
    a = (((2 - s) * s - 1) * s / 2, ((3 * s - 5) * s * s + 2) / 2, ((4 - 3 * s) * s + 1) * s / 2, (s - 1) * s * s / 2)
    b = (((2 - t) * t - 1) * t / 2, ((3 * t - 5) * t * t + 2) / 2, ((4 - 3 * t) * t + 1) * t / 2, (t - 1) * t * t / 2)
    o = 0.0
    for q in range(4):
        for k in range(4):
            o += b[q] * a[k] * A[j - 1 + q, i - 1 + k]
    return o


@njit(parallel=True, cache=True)
def _far(x, z, px0, pz0, P, PL, PV, rx0, rz0, rst, R, W, lipz0, lipdz, lip, off, own):
    """own: 1 with the relief that is ours between the posts of the rift's floor, 0 without (what bake_rift.py cuts into)"""
    n = x.size
    y, wat, veg = np.empty(n), np.zeros(n), np.empty(n)
    for i in prange(n):
        X, Z = x[i], z[i]
        k = min(max(int((Z - lipz0) / lipdz), 0), lip.size - 1)
        L = lip[k]
        Xs = X - off[k] * np.exp(-((X - L) / 9000.0) ** 2)      # the shipped land moves with its edge
        r = land.bil(R, (Xs - rx0) / rst, (Z - rz0) / rst)
        # the posts end at z 5200, where the region's raster stands a kilometre over the rift's floor and two hundred metres over
        # the plateau. In the rift that is an escarpment, whose edge wanders; up here the one leads into the other
        Zs = Z + smooth(3000, 4400, Z) * (1900.0 * noise(X / 2900.0, 0.4, 0.5, 226) + 700.0 * noise(X / 800.0, 0.8, 0.5, 227) - 300.0)
        ve = land.bil(PV, (Xs - px0) / 64.0, (Zs - pz0) / 64.0)
        if X < L:
            p = land.bil(P, (Xs - px0) / 64.0, (Zs - pz0) / 64.0)
        else:
            p = cubic(PL, (Xs - px0) / 64.0, (min(Z, 5000.0) - pz0) / 64.0)
            ve = land.bil(PV, (Xs - px0) / 64.0, (min(Z, 4800.0) - pz0) / 64.0) * (1 - smooth(1900, 7500, Z))
        west = L - X                      # metres out into the rift
        h = r * (1 - ve) + p * ve
        inside = 1.0 if west > 0 else 0.0
        if west > 0:
            # the posts climb the scarp in two steps; the floor below it is read from further out
            q = land.bil(P, (min(Xs, L - off[k] - 330.0) - px0) / 64.0, (min(Z, 5100.0) - pz0) / 64.0)
            arm = 2600.0 + smooth(3000, 6000, Z) * (2600.0 * noise(Z / 3700.0, 0.6, 0.5, 224) + 900.0 * noise(Z / 1000.0, 0.2, X / 2000.0, 225))
            if west < arm:
                h = min(h, q) if west > 330 else q
            if west < 1100 and (Z < -7500 or Z > 2600):
                # the far heads' feet: scree a third of the way up, a bench at the hard beds above it
                w2 = west + 70.0 * noise(X / 700.0, 0.3, Z / 700.0, 222)
                up = max(1.0 - w2 / 1100.0, 0.0)
                h += (smooth(-7500, -9000, Z) + smooth(2600, 4200, Z)) * (300.0 * up * up + 310.0 * (1.0 - smooth(150, 290, w2)))
            # fault blocks: long backslopes toward us, broken scarps toward the lake
            g = smooth(700, 2600, west) * (1 - smooth(14000, 26000, west))
            wv = 900.0 * noise(X / 5200.0, 0.2, Z / 5200.0, 201) + 260.0 * noise(X / 1500.0, 0.4, Z / 1500.0, 202)
            t = (west + wv) / 2600.0
            s = t - np.floor(t)
            blk = np.floor(t)
            amp = 210.0 * (0.35 + 0.9 * abs(noise(Z / 3100.0, blk * 5.3, 0.5, 203)) * 2.0)
            saw = s if s < 0.86 else (1 - s) / 0.14 * 0.86
            h += own * g * amp * (saw - 0.35)
            # streams off the wall and between the blocks
            rr = ridged(X / 2300.0 + 0.12 * noise(X / 400.0, 0.1, Z / 400.0, 206), 0.5, Z / 1700.0, 204, 5)
            h += own * (g * 130.0 * (rr - 0.55) + smooth(300, 1500, west) * 26.0 * (ridged(X / 420.0, 0.3, Z / 420.0, 205, 4) - 0.5))
        else:
            h += smooth(500, 2500, -west) * (22.0 * fbm(X / 900.0, 0.4, Z / 900.0, 207, 5) + 5.0 * fbm(X / 170.0, 0.2, Z / 170.0, 208, 3))
        # the ranges: the raster is smooth at 500 m; ridges and spurs in proportion to its own relief
        gx = land.bil(R, (X + 1500 - rx0) / rst, (Z - rz0) / rst) - land.bil(R, (X - 1500 - rx0) / rst, (Z - rz0) / rst)
        gz = land.bil(R, (X - rx0) / rst, (Z + 1500 - rz0) / rst) - land.bil(R, (X - rx0) / rst, (Z - 1500 - rz0) / rst)
        rel = np.sqrt(gx * gx + gz * gz)
        far = smooth(9000, 20000, np.sqrt(X * X + Z * Z))
        h += far * min(rel, 1500.0) * 0.55 * (ridged(X / 7600.0, 0.7, Z / 7600.0, 209, 6) - 0.5)
        lw = land.bil(W, (X - rx0) / rst, (Z - rz0) / rst) + 0.25 * noise(X / 1900.0, 0.1, Z / 1900.0, 210) + 0.12 * noise(X / 600.0, 0.1, Z / 600.0, 211)
        if west > 9000 and lw > 0.5:
            h = LAKE
            wat[i] = 1.0
        elif west > 9000:
            h = max(h, LAKE + 2.0 + 60.0 * (0.5 - lw))
        y[i] = h
        veg[i] = 0.5 + 0.9 * fbm(X / 1300.0, 0.6, Z / 1300.0, 212, 5)
    return y, wat, veg


def height(x, zq, own=1.0):
    x0, z0, st, h = land.posts()
    v = np.isfinite(h)
    v = v[:, :]
    f = h.copy()
    f[~v] = -850
    pv = ndimage.uniform_filter(v.astype(np.float64), 9)
    pv = np.clip((pv - 0.5) * 2, 0, 1)
    pv[~v] = 0
    # fade the posts out toward their own edges so the raster takes over smoothly
    rx0, rz0, rst, R, W = region()
    zl, dz, lip, off = rim()
    s = np.shape(x)
    a = _far(np.ravel(x).astype(float), np.ravel(zq).astype(float), x0, z0, f.astype(float), shelf(f, x0, z0), pv, rx0, rz0, rst, R, W.astype(float), zl, dz, lip, off, float(own))
    out = [q.reshape(s) for q in a]
    p = os.path.join(land.CACHE, 'rift.npz')
    if own and os.path.exists(p):
        with np.load(p) as d:
            z, x1, z1, st = d['z'].astype(float), float(d['x0']), float(d['z0']), float(d['st'])
        u, v = (np.asarray(x) - x1) / st - 0.5, (np.asarray(zq) - z1) / st - 0.5
        n = z.shape[0]
        e = np.minimum(np.minimum(u, v), np.minimum(n - 1 - u, n - 1 - v)) * st
        inner = np.minimum(np.minimum(u, v), n - 1 - v) * st              # its east side runs in under the wall
        k = np.clip(np.where(e > 0, inner, 0) / 1300, 0, 1)
        k = k * k * (3 - 2 * k)
        # a head stands out over the floor bake_rift.py cut: that starts at its foot
        west = np.interp(zq, zl + dz * np.arange(lip.size), lip) - x
        q = np.clip((west + 100) / 1100, 0, 1)
        k = k * (1 - np.clip((-7500 - zq) / 600, 0, 1) * (1 - q * q * (3 - 2 * q)))
        out[0] = out[0] * (1 - k) + k * ndimage.map_coordinates(z, [np.clip(v, 0, n - 1), np.clip(u, 0, n - 1)], order=1)
        out[1] = np.where(k > 0.5, out[0] <= LAKE + 0.4, out[1])
    return out


def cut(Y):
    """a grid's faces, each square cut along the diagonal that climbs the less, so that none bridges an edge"""
    i = np.arange(Y.size).reshape(Y.shape)
    y = Y.ravel()
    a, b, c, d = (q.ravel() for q in (i[:-1, :-1], i[:-1, 1:], i[1:, :-1], i[1:, 1:]))
    k = np.abs(y[b] - y[c]) <= np.abs(y[a] - y[d]) + 2.0
    f = np.concatenate([np.stack([a, b, np.where(k, c, d)], -1), np.stack([np.where(k, b, a), d, c], -1)])
    return f[:, [0, 2, 1]]


def edge(x, z):
    """metres inland of the rim line"""
    zl, dz, lip, _ = rim()
    return x - np.interp(z, zl + dz * np.arange(lip.size), lip)


def grid():
    # finer toward the west and north, where the path looks
    az = np.concatenate([np.arange(168, 215, .45), np.arange(215, 362, .17), np.arange(362, 528.01, .8)])
    r = [240.0]
    while r[-1] < 150000:
        r.append(r[-1] * (1.0125 if 700 < r[-1] < 46000 else 1.0195))
    r = np.array(r)
    A, Rr = np.meshgrid(np.radians(az), r, indexing='ij')
    # where a ring crosses the rim, its two posts there move to the edge itself: the last of the turf two metres in, the foot
    # of the cliff a metre out. The face between them then stands upright and runs along the rim, not in stairs beside it.
    # Where the wall's patches stand it goes in behind them, under the nine metres of turf they carry
    zl, dz, lip, _ = rim()
    zz = zl + dz * np.arange(lip.size)
    at = lambda a, q: CENTRE[0] + q * np.sin(a) - np.interp(CENTRE[1] - q * np.cos(a), zz, lip)
    for j, q in enumerate(r):
        if not 1300 < q < 45000:
            continue
        inn, out = (8.0, -5.0) if q < 7200 else (2.0, 1.0)
        e = at(A[:, j], q) > 0
        last = -9
        for i in np.nonzero(e[:-1] != e[1:])[0]:
            if i < last + 2:
                continue
            last, lo, hi = i, A[i, j], A[i + 1, j]
            for _ in range(36):
                m = 0.5 * (lo + hi)
                lo, hi = (m, hi) if (at(m, q) > 0) == e[i] else (lo, m)
            A[i, j], A[i + 1, j] = m - (inn if e[i] else out) / q, m + (out if e[i] else inn) / q
    return az, r, CENTRE[0] + Rr * np.sin(A), CENTRE[1] - Rr * np.cos(A)


if __name__ == '__main__':
    t = time.time()
    az, r, X, Z = grid()
    Y, wat, veg = height(X, Z)
    V = np.stack([X, Y, Z], -1)
    # sink the part the wall and the near ground draw themselves
    zr, sm, lip = land.rim()
    e = X - np.interp(Z, zr, lip)
    Y2 = Y.copy()
    near = (e > -40) & (X > -520) & (X < 1010) & (Z > -1520) & (Z < 500)
    Y2[near] -= 40.0
    # (where the near ground lies on top, all of the edge's neighbourhood: nothing of it may look out through the rock)
    wallz = (e <= np.where((Z > -1520) & (Z < 500), 60.0, 6.5)) & (e > -430) & (Z > -7400) & (Z < 1700)
    Y2[wallz] = np.minimum(Y2[wallz], land.FLOOR - 6.0)
    V[..., 1] = Y2
    N = normals(np.stack([X, Y, Z], -1))
    N *= np.sign(N[..., 1:2] + 1e-9)
    # the turf at the edge is lit as the turf behind it and the foot as the scree before it: the face between them takes its
    # normal from its own triangles (ground_far.gdshader)
    D = np.hypot(X - CENTRE[0], Z - CENTRE[1])
    e = edge(X, Z)
    top, foot = np.maximum(160.0, 0.012 * D), np.maximum(70.0, 0.006 * D)
    by = (D > 1300) & (e < top) & (e > -foot)
    x1, z1 = np.where(e > 0, X + top - e, X - foot - e)[by], Z[by]
    s = lambda a, b: height(x1 + a, z1 + b)[0]
    n1 = np.stack([(s(-16, 0) - s(16, 0)) / 32, np.ones(len(x1)), (s(0, -16) - s(0, 16)) / 32], -1)
    N[by] = n1 / np.linalg.norm(n1, axis=-1, keepdims=True)
    # the lake's far shore and the ranges are cut into stairs by the polar grid, whose treads face the sun and whose risers do
    # not: past 14 km the light takes the land as it lies on the whole
    off = (np.clip((D - 14000) / 6000, 0, 1) * np.clip((np.abs(e) - 1500) / 2500, 0, 1))[..., None]
    whole = lambda a: ndimage.gaussian_filter(a, (3.0, 2.0), mode='nearest')
    Ns = normals(np.stack([X, whole(Y), Z], -1))
    Ns *= np.sign(Ns[..., 1:2] + 1e-9)
    N = N * (1 - off) + Ns * off
    N /= np.linalg.norm(N, axis=-1, keepdims=True)
    F = cut(Y)
    sc = trace.Scene([(np.stack([X, Y, Z], -1).reshape(-1, 3), F)])
    vp, vn = np.stack([X, Y, Z], -1).reshape(-1, 3), N.reshape(-1, 3)
    d = D.ravel()
    sky = np.ones(len(vp), np.float32)
    H = np.zeros((len(vp), 4), np.float32)
    o = vp + vn * (0.004 * d + 0.5)[:, None] - np.array([1.0, 0, 0]) * (0.004 * d * (by & (e < 0)).ravel())[:, None]
    s1, b1 = trace.light(sc, o, vn, rays=16)
    H = trace.horizons(sc, o, vn)
    soft = lambda a: (lambda g: (g * (1 - off[..., 0]) + whole(g) * off[..., 0]).ravel())(np.asarray(a, float).reshape(X.shape))
    s1, b1 = soft(s1), soft(b1)
    H = np.stack([soft(H[:, k]) for k in range(4)], -1)
    print('verts', len(vp), 'tris', len(F), 'y', Y.min().round(), Y.max().round(), 'water', round(float(wat.mean()), 3), round(time.time() - t, 1), 's')
    col = np.stack([np.clip(s1, 0, 1), np.clip(veg.ravel(), 0, 1), wat.ravel(), np.clip(b1, 0, 1)], -1)
    np.savez(os.path.join(land.CACHE, 'far_raw.npz'), V=V, az=az, r=r)
    arr, meta = {}, []
    c8 = np.round(col * 255).astype(np.uint8).reshape(X.shape + (4,))
    h8 = np.round(H / 48 * 255).astype(np.uint8).reshape(X.shape + (4,))
    for rs, cs in meshpack.grid_chunks(X.shape[0], X.shape[1], 160, 110):
        f = lambda a: a[rs, cs].reshape(-1, a.shape[-1])
        m, bufs = meshpack.surface(f(V), f(N), cut(Y2[rs, cs]), f(c8), None, f(h8), quant=16)
        for k, v in bufs.items():
            arr['%d%s' % (len(meta), k)] = v
        meta.append(m)
    from bake_wall import levels
    levels(meta, arr)
    n = pack.write(os.path.join(land.OUT, 'far.bin'), dict(format='krator-hero-mesh', kind='far', surfaces=meta, bearings=trace.AZ, lake=LAKE, rift=RIFT), arr)
    print('far.bin', n, len(meta), 'chunks')
