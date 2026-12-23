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

import land
import meshpack
import pack
import trace
from bake_wall import faces, normals
from land import fbm, noise, ridged, smooth

CENTRE = (-40.0, -160.0)
LAKE = -1684.0 - land.ORIGIN[1]
RIFT = (-25800.0, -21700.0, 25600.0, 25600.0)       # the square bake_rift.py cuts: its corner and size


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


@njit(parallel=True, cache=True)
def _far(x, z, px0, pz0, P, PV, rx0, rz0, rst, R, W, lipz0, lipdz, lip, own):
    """own: 1 with the relief that is ours between the posts of the rift's floor, 0 without (what bake_rift.py cuts into)"""
    n = x.size
    y, wat, veg = np.empty(n), np.zeros(n), np.empty(n)
    for i in prange(n):
        X, Z = x[i], z[i]
        r = land.bil(R, (X - rx0) / rst, (Z - rz0) / rst)
        k = min(max(int((Z - lipz0) / lipdz), 0), lip.size - 1)
        L = lip[k]
        ve = land.bil(PV, (X - px0) / 64.0, (Z - pz0) / 64.0)
        p = land.bil(P, (X - px0) / 64.0, (Z - pz0) / 64.0)
        west = L - X                      # metres out into the rift
        h = r * (1 - ve) + p * ve
        inside = 1.0 if west > 0 else 0.0
        if west > 0:
            # the posts climb the scarp in two steps; the floor below it is read from further out
            q = land.bil(P, (min(X, L - 330.0) - px0) / 64.0, (Z - pz0) / 64.0)
            if west < 2600:
                h = min(h, q) if west > 330 else q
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
    zr, sm, lip = land.rim()
    s = np.shape(x)
    a = _far(np.ravel(x).astype(float), np.ravel(zq).astype(float), x0, z0, f.astype(float), pv, rx0, rz0, rst, R, W.astype(float), zr[0], land.DZR, lip, float(own))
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
        out[0] = out[0] * (1 - k) + k * ndimage.map_coordinates(z, [np.clip(v, 0, n - 1), np.clip(u, 0, n - 1)], order=1)
        out[1] = np.where(k > 0.5, out[0] <= LAKE + 0.4, out[1])
    return out


def F_flip(f):
    return f[:, [0, 2, 1]]


def grid():
    # finer toward the west and north, where the path looks
    az = np.concatenate([np.arange(168, 215, .45), np.arange(215, 362, .17), np.arange(362, 528.01, .8)])
    r = [240.0]
    while r[-1] < 150000:
        r.append(r[-1] * (1.0125 if 700 < r[-1] < 15000 else 1.0195))
    r = np.array(r)
    A, Rr = np.meshgrid(np.radians(az), r, indexing='ij')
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
    wallz = (e <= 0) & (e > -430) & (Z > -7400) & (Z < 1700)
    Y2[wallz] = np.minimum(Y2[wallz], land.FLOOR - 6.0)
    V[..., 1] = Y2
    N = normals(np.stack([X, Y, Z], -1))
    N *= np.sign(N[..., 1:2] + 1e-9)
    F = faces(len(az), len(r))
    # the plateau's own edge beyond the wall's patches falls straight in one ring: keep it, it is 7 km off
    sc = trace.Scene([(np.stack([X, Y, Z], -1).reshape(-1, 3), F)])
    vp, vn = np.stack([X, Y, Z], -1).reshape(-1, 3), N.reshape(-1, 3)
    d = np.hypot(X - CENTRE[0], Z - CENTRE[1]).ravel()
    sky = np.ones(len(vp), np.float32)
    H = np.zeros((len(vp), 4), np.float32)
    o = vp + vn * (0.004 * d + 0.5)[:, None]
    s1, b1 = trace.light(sc, o, vn, rays=16)
    H = trace.horizons(sc, o, vn)
    print('verts', len(vp), 'tris', len(F), 'y', Y.min().round(), Y.max().round(), 'water', round(float(wat.mean()), 3), round(time.time() - t, 1), 's')
    col = np.stack([np.clip(s1, 0, 1), np.clip(veg.ravel(), 0, 1), wat.ravel(), np.clip(b1, 0, 1)], -1)
    np.savez(os.path.join(land.CACHE, 'far_raw.npz'), V=V, az=az, r=r)
    arr, meta = {}, []
    c8 = np.round(col * 255).astype(np.uint8).reshape(X.shape + (4,))
    h8 = np.round(H / 48 * 255).astype(np.uint8).reshape(X.shape + (4,))
    for rs, cs in meshpack.grid_chunks(X.shape[0], X.shape[1], 160, 110):
        f = lambda a: a[rs, cs].reshape(-1, a.shape[-1])
        m, bufs = meshpack.surface(f(V), f(N), F_flip(faces(rs.stop - rs.start, cs.stop - cs.start)), f(c8), None, f(h8), quant=16)
        for k, v in bufs.items():
            arr['%d%s' % (len(meta), k)] = v
        meta.append(m)
    n = pack.write(os.path.join(land.OUT, 'far.bin'), dict(format='krator-hero-mesh', kind='far', surfaces=meta, bearings=trace.AZ, lake=LAKE, rift=RIFT), arr)
    print('far.bin', n, len(meta), 'chunks')
