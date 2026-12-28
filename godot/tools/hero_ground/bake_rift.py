"""The rift's floor below the rim: 25 km of it cut by water. The shipped floor is a plane there that falls to Xanadu's lake;
this lays benches of hard and soft rock on it, lets streams cut back into them (stream power, solved down each stream from
its mouth) and slopes fail to the angle their rock holds, and keeps the broad shape the posts gave.

    python bake_rift.py [preview.png]      # writes w/rift.npz (heights, for bake_far.py) and tex/rift_{n,h,w}.webp
"""
import heapq
import os
import sys
import time

import numpy as np
from numba import njit, prange
from PIL import Image
from scipy import ndimage

import land
from bake_far import LAKE, RIFT, height
from bake_tex import TEX
from land import fbm, noise, ridged, smooth

X0, Z0, SPAN, N = RIFT[0], RIFT[1], RIFT[2], 2048
AZ = (225.0, 255.0, 285.0, 315.0)               # trace.py's bearings: hero_light.gd mixes them for the sun's own
FAST = bool(os.environ.get('RIFT_FAST'))        # a look at half the size
DEEP = 230.0                                    # metres a valley may lie under the shipped plane


@njit(cache=True)
def fill(z, base):
    """no hollow without a way out: each cell at least a hair above the one it drains to"""
    n, m = z.shape
    done = np.zeros((n, m), np.bool_)
    q = [(0.0, 0, 0)]
    q.clear()
    for j in range(n):
        for i in range(m):
            if base[j, i]:
                heapq.heappush(q, (z[j, i], j, i))
                done[j, i] = True
    while q:
        h, j, i = heapq.heappop(q)
        for a in range(-1, 2):
            for b in range(-1, 2):
                u, v = j + a, i + b
                if 0 <= u < n and 0 <= v < m and not done[u, v]:
                    done[u, v] = True
                    if z[u, v] <= h:
                        z[u, v] = h + 0.01
                    heapq.heappush(q, (z[u, v], u, v))


@njit(parallel=True, cache=True)
def receivers(z, base, st, seed):
    """where each cell drains: the steepest way down, the steps weighed a little by chance so streams do not run by the grid"""
    n, m = z.shape
    r = np.empty(n * m, np.int64)
    d = np.empty(n * m)
    for j in prange(n):
        for i in range(m):
            k = j * m + i
            r[k], d[k] = k, st
            if base[j, i]:
                continue
            best = 0.0
            for a in range(-1, 2):
                for b in range(-1, 2):
                    u, v = j + a, i + b
                    if (a or b) and 0 <= u < n and 0 <= v < m:
                        l = st * (1.41421356 if a and b else 1.0)
                        s = (z[j, i] - z[u, v]) / l * (0.72 + 0.56 * land.rnd(k, u * 3 + v + 7 * (a + 1) + b, seed))
                        if s > best:
                            best = s
                            r[k], d[k] = u * m + v, l
    return r, d


@njit(cache=True)
def area(r, order, cell):
    A = np.full(r.size, cell)
    for q in range(order.size - 1, -1, -1):
        k = order[q]
        if r[k] != k:
            A[r[k]] += A[k]
    return A


@njit(parallel=True, cache=True)
def rock(z, X, Z, w):
    """how soft the rock is at a height: thin hard caps between thick soft beds, dipping a little and warped. 0.12 .. 1.5"""
    n, m = z.shape
    K = np.empty((n, m))
    for j in prange(n):
        for i in range(m):
            s = z[j, i] - 0.052 * X[j, i] + 0.014 * Z[j, i] + w[j, i]          # the beds dip with the floor
            t = s / 118.0
            f = t - np.floor(t)
            b = land.rnd(int(np.floor(t)), 3, 71)
            cap = smooth(0.62 - 0.12 * b, 0.70 - 0.12 * b, f) * (1 - smooth(0.93, 0.99, f))
            thin = smooth(0.24, 0.28, f) * (1 - smooth(0.33, 0.37, f)) * (0.3 + 0.7 * b)
            K[j, i] = (1.45 - 1.33 * max(cap, 0.75 * thin)) * (0.62 + 0.76 * land.rnd(i >> 1, j >> 1, 77))
    return K


@njit(cache=True)
def cut(z, r, d, A, order, K, kdt, floor):
    zz, kk, fl = z.reshape(-1), K.reshape(-1), floor.reshape(-1)
    for q in range(order.size):
        k = order[q]
        if r[k] == k:
            continue
        f = kdt * kk[k] * A[k] ** 0.45 / d[k]
        h = (zz[k] + f * zz[r[k]]) / (1 + f)
        zz[k] = max(h, min(fl[k], zz[k]), zz[r[k]] + 1e-4)


@njit(parallel=True, cache=True)
def slump(z, K, st, base):
    """slopes steeper than their rock holds shed downhill; soft ground creeps"""
    n, m = z.shape
    o = z.copy()
    for j in prange(1, n - 1):
        for i in range(1, m - 1):
            if base[j, i]:
                continue
            t = 0.0
            for a, b in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                hk = 0.5 * (K[j, i] + K[j + a, i + b])
                lim = (1.9 if hk < 0.5 else 0.66) * st
                e = z[j + a, i + b] - z[j, i]
                if e > lim:
                    t += 0.22 * (e - lim)
                elif e < -lim:
                    t += 0.22 * (e + lim)
                t += 0.010 * e * min(hk, 1.0) * min(25.0 / st, 1.0)
            o[j, i] += t
    return o


@njit(parallel=True, cache=True)
def horizon(z, st, az):
    """the angle the land rises to at a bearing, degrees"""
    n, m = z.shape
    o = np.empty((n, m), np.float32)
    dx, dz = np.sin(np.radians(az)), -np.cos(np.radians(az))
    for j in prange(n):
        for i in range(m):
            t, best = 1.0, 0.0
            while t < 900:
                u, v = j + dz * t, i + dx * t
                if u < 0 or v < 0 or u >= n - 1 or v >= m - 1:
                    break
                a, b = int(u), int(v)
                f, g = u - a, v - b
                h = (z[a, b] * (1 - g) + z[a, b + 1] * g) * (1 - f) + (z[a + 1, b] * (1 - g) + z[a + 1, b + 1] * g) * f
                best = max(best, (h - z[j, i] - 1.0) / (t * st))
                t += max(1.0, t * 0.09)
            o[j, i] = np.degrees(np.arctan(best))
    return o


@njit(parallel=True, cache=True)
def _near_stream(d, ix, iz, z, n, m):
    o = np.empty((n, m), np.float32)
    for j in prange(n):
        for i in range(m):
            o[j, i] = z[j, i] - z[iz[j, i], ix[j, i]]
    return o


@njit(parallel=True, cache=True)
def _fields(xs, zs):
    """the uplands left to cut (metres over the plane), the warp of the beds, and how far the great scarp's line wanders"""
    n, m = zs.size, xs.size
    U, W, E = np.empty((n, m)), np.empty((n, m)), np.empty((n, m))
    for j in prange(n):
        for i in range(m):
            X, Z = xs[i], zs[j]
            U[j, i] = 215.0 + 230.0 * fbm(X / 6200.0, 0.2, Z / 6200.0, 951, 3) + 90.0 * (ridged(X / 2600.0, 0.6, Z / 2600.0, 952, 3) - 0.5) + 34.0 * fbm(X / 800.0, 0.4, Z / 800.0, 953, 5)
            E[j, i] = 1900.0 * fbm(X / 6800.0, 0.3, Z / 5200.0, 956, 2) + 900.0 * fbm(X / 1900.0, 0.3, Z / 1700.0, 957, 3)
            W[j, i] = 210.0 * noise(X / 4600.0, 0.1, Z / 5200.0, 954) + 60.0 * noise(X / 1700.0, 0.3, Z / 1700.0, 955)
    return U, W, E


def level(n):
    st = SPAN / n
    xs, zs = X0 + (np.arange(n) + 0.5) * st, Z0 + (np.arange(n) + 0.5) * st
    X, Z = np.meshgrid(xs, zs)
    _, wat, _ = height(X, Z, 0.0)
    zr, sm, lip = land.rim()
    west = np.interp(zs, zr, lip)[:, None] - X
    U, W, E = _fields(xs, zs)
    g = smooth_(600, 3400, west + 0.42 * E * smooth_(300, 1500, west))
    B = height(X + E * smooth_(2500, 7000, west) * smooth_(400, 3200, X - X0), Z, 0.0)[0]
    s = 520 / st
    B = np.where(west > 900, ndimage.gaussian_filter(B, s, mode='nearest'), B)
    base = (wat > 0.5)
    base[:, 0] = True
    return st, X, Z, B, base, west, U, W, g


def smooth_(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def main():
    t0 = time.time()
    z = None
    for n, its, kt in ((512, 120, 16.0), (1024, 50, 2.4), (N, 26, 0.5))[:2 if FAST else 3]:
        st, X, Z, B, base, west, U, W, g = level(n)
        if z is None:
            z = B + U * g
        else:
            z = ndimage.zoom(z, 2, order=1, grid_mode=True, mode='nearest')
            rough = np.random.default_rng(5).normal(0, 0.35 * st / 12.5, z.shape)
            z = z + ndimage.gaussian_filter(rough, 1.0) * g
        z = np.where(base, B, z)
        floor = B - DEEP * g * (1 + 1.3 * smooth_(3500, 9000, west))
        for i in range(its):
            if i % 6 == 0:
                fill(z, base)
            r, d = receivers(z, base, st, i)
            order = np.argsort(z, axis=None, kind='stable')
            A = area(r, order, st * st)
            K = rock(z, X, Z, W)
            cut(z, r, d, A, order, K, kt / its, floor)
            for _ in range(2 if n < N else 1):
                z = slump(z, K, st, base)
        print(n, 'cut', np.percentile((z - B)[g > .5], (2, 50, 98)).round(), round(time.time() - t0, 1), 's', flush=True)
    # the broad shape stays the shipped one: what is left of the change over a few kilometres goes
    s = 2600 / st
    m = g * ~base
    slow = ndimage.gaussian_filter((z - B) * m, s) / np.maximum(ndimage.gaussian_filter(m.astype(float), s), 1e-3)
    z = np.where(base, B, z - slow * m * 0.85)
    z = B + (z - B) * smooth_(350, 1300, west)
    z = np.where(base, B, np.maximum(z, LAKE + 0.5) if LAKE is not None else z)
    fill(z, base)
    r, d = receivers(z, base, st, 999)
    order = np.argsort(z, axis=None, kind='stable')
    A = area(r, order, st * st).reshape(z.shape)
    A[base] = 0
    # what the shader reads. n: slope, sky seen, metres above the nearest stream. h: the horizons. w: streams (0.5 at the
    # bank), the lake's shore, how much water comes by, how hard the bed is
    gz, gx = np.gradient(z, st)
    l = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    hor = [horizon(z, st, a) for a in AZ]
    z2 = z[::2, ::2]
    sky = 1 - np.mean([np.sin(np.radians(horizon(z2, st * 2, a))) ** 1.0 for a in np.arange(0, 360, 45.0)], 0)
    sky = np.clip(ndimage.zoom(sky, 2, order=1, grid_mode=True, mode='nearest') - 0.35 * np.clip((ndimage.gaussian_filter(z, 4) - z) / 22, 0, 0.6), 0, 1)
    big = A > 2.6e6
    _, (iz, ix) = ndimage.distance_transform_edt(~(big | base), return_indices=True)
    hand = _near_stream(None, ix, iz, z, *z.shape)                  # metres above the nearest stream
    hand = ndimage.gaussian_filter(hand, 1.2)
    wide = np.clip(np.sqrt(np.maximum(A, 1)) / 1000 * 13.0, 0, 90)    # a stream's width, metres
    riv = np.zeros_like(z)
    ch = A > 1.1e6
    hard = 1 - rock(z, X, Z, W) / 1.45
    dst, (jz, jx) = ndimage.distance_transform_edt(~ch, return_indices=True)
    riv = np.clip(0.5 + (wide[jz, jx] * 0.5 - dst * st) / 50.0, 0, 1)       # 0.5 at the bank, over 50 m
    riv[base] = 1
    shore = np.clip(ndimage.distance_transform_edt(~(wat_mask(z, base))) * st / 1500, 0, 1)
    os.makedirs(TEX, exist_ok=True)
    q8 = lambda *a: np.dstack([np.round(np.clip(q, 0, 1) * 255) for q in a]).astype(np.uint8)
    # normals at an eighth of a second of slope finer near level ground: x / (1 + y)
    out = dict(n=q8(-gx * l / (1 + l) * 0.5 + 0.5, -gz * l / (1 + l) * 0.5 + 0.5, sky, np.clip(hand / 255, 0, 1)),
               h=q8(*[h / 48 for h in hor]), w=q8(riv, shore, np.clip(np.log10(np.maximum(A, 1e2)) / 8 - 0.25, 0, 1), ndimage.gaussian_filter(np.clip(hard * 1.25, 0, 1), 0.7)))
    size = 0
    for k, a in out.items():
        p = os.path.join(TEX, 'rift_%s.webp' % k)
        Image.fromarray(a, 'RGBA').save(p, quality=92, method=6, exact=True, alpha_quality=92)
        size += os.path.getsize(p)
    np.savez(os.path.join(land.CACHE, 'rift.npz'), z=z.astype(np.float32), x0=X0, z0=Z0, st=st)
    print('rift', z.shape, 'y', z.min().round(), z.max().round(), 'slope over 30:', round(float((l < .866).mean()), 3), 'streams', round(float((riv > .5).mean()), 4), 'maps', size, round(time.time() - t0, 1), 's')
    if len(sys.argv) > 1:
        az, al = np.radians(275), np.radians(18)
        L = np.array([np.sin(az) * np.cos(al), np.sin(al), -np.cos(az) * np.cos(al)])
        sh = np.clip((-gx * L[0] + L[1] - gz * L[2]) * l, 0, 1) * (hor[2] < 13)
        im = np.dstack([sh * 0.8 + 0.2 * sky] * 3)
        im = np.where((riv > .5)[..., None], [0.35, 0.55, 0.8], im)
        Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)).resize((1400, 1400), Image.LANCZOS).save(sys.argv[1])


def wat_mask(z, base):
    w = base.copy()
    w[:, 0] = w[:, 1]
    return w


if __name__ == '__main__':
    main()
