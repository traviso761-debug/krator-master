"""The noise the hero rim's clouds are cut from (shaders/hero/sky_rim.gdshader): a tiling block of billows, a finer tiling
block that frays their edges, and a tiling weather map (where cloud stands, how high it rises, where the high veil lies).

    python bake_sky.py [preview.png]        # writes sky.bin
"""
import os
import sys
import time

import numpy as np
from numba import njit, prange
from scipy import ndimage

import land
import pack
from land import _g, _h, smooth


@njit(cache=True)
def pnoise(x, y, z, per, s):
    """gradient noise that repeats every `per` cells"""
    ix, iy, iz = int(np.floor(x)), int(np.floor(y)), int(np.floor(z))
    fx, fy, fz = x - ix, y - iy, z - iz
    u = fx * fx * fx * (fx * (fx * 6 - 15) + 10)
    v = fy * fy * fy * (fy * (fy * 6 - 15) + 10)
    w = fz * fz * fz * (fz * (fz * 6 - 15) + 10)
    t = 0.0
    for a in range(2):
        for b in range(2):
            for c in range(2):
                g = _g(_h((ix + a) % per, (iy + b) % per, (iz + c) % per, s), fx - a, fy - b, fz - c)
                t += g * (u if a else 1 - u) * (v if b else 1 - v) * (w if c else 1 - w)
    return t


@njit(cache=True)
def worley(x, y, z, per, s):
    """1 at a cell's heart, 0 far from any: billows, repeating every `per` cells"""
    ix, iy, iz = int(np.floor(x)), int(np.floor(y)), int(np.floor(z))
    b = 9.0
    for a in range(-1, 2):
        for c in range(-1, 2):
            for d in range(-1, 2):
                i, j, k = (ix + a) % per, (iy + c) % per, (iz + d) % per
                px = ix + a + _h(i, j, k, s) / 4294967295.0 - x
                py = iy + c + _h(i, j, k, s + 1) / 4294967295.0 - y
                pz = iz + d + _h(i, j, k, s + 2) / 4294967295.0 - z
                b = min(b, px * px + py * py + pz * pz)
    return max(0.0, 1.0 - np.sqrt(b))


@njit(parallel=True, cache=True)
def shape(n):
    o = np.empty((n, n, n))
    for k in prange(n):
        for j in range(n):
            for i in range(n):
                x, y, z = i / n, j / n, k / n
                p, a = 0.0, 0.55
                for q in range(4):
                    f = 4 << q
                    p += a * pnoise(x * f, y * f, z * f, f, 501 + q)
                    a *= 0.5
                p = min(max(0.5 + 0.62 * p, 0.0), 1.0)
                w = 0.55 * worley(x * 5, y * 5, z * 5, 5, 521) + 0.29 * worley(x * 11, y * 11, z * 11, 11, 531) + 0.16 * worley(x * 23, y * 23, z * 23, 23, 541)
                # soft masses whose outsides swell like billows
                o[k, j, i] = 0.42 * p + 0.72 * w
    return o


@njit(parallel=True, cache=True)
def detail(n):
    o = np.empty((n, n, n))
    for k in prange(n):
        for j in range(n):
            for i in range(n):
                x, y, z = i / n, j / n, k / n
                o[k, j, i] = 0.56 * worley(x * 5, y * 5, z * 5, 5, 551) + 0.29 * worley(x * 11, y * 11, z * 11, 11, 561) + 0.15 * worley(x * 23, y * 23, z * 23, 23, 571)
    return o


@njit(parallel=True, cache=True)
def weather(n):
    o = np.empty((n, n, 3))
    for j in prange(n):
        for i in range(n):
            x, y = i / n, j / n
            big = 0.62 * pnoise(x * 3, y * 3, 0.5, 3, 601) + 0.38 * pnoise(x * 7, y * 7, 0.5, 7, 602)
            cell = 0.70 * worley(x * 11, y * 11, 0.31, 11, 603) + 0.30 * worley(x * 23, y * 23, 0.73, 23, 606)
            o[j, i, 0] = 0.5 + 0.50 * big + 0.80 * (cell - 0.42)
            o[j, i, 1] = 0.40 + 0.6 * pnoise(x * 5, y * 5, 0.5, 5, 611) + 0.85 * (cell - 0.35) + 0.3 * big
            # the veil: long combed streaks, warped
            wx, wy = 0.05 * pnoise(x * 4, y * 4, 0.5, 4, 621), 0.05 * pnoise(x * 4, y * 4, 0.5, 4, 622)
            v, a = 0.0, 0.5
            for q in range(5):
                f = 1 << q
                v += a * pnoise((x + wx) * 4 * f, (y + wy) * 14 * f, 0.5, (4 * f) * (14 * f), 631 + q)
                a *= 0.55
            o[j, i, 2] = 0.5 + 0.9 * v
    return o


def u8(a, lo=0.5, hi=99.5):
    p, q = np.percentile(a, (lo, hi))
    return np.round(np.clip((a - p) / (q - p), 0, 1) * 255).astype(np.uint8)


if __name__ == '__main__':
    t = time.time()
    S, D, W = u8(shape(128)), u8(detail(64)), weather(512)
    # the veil's cells do not wrap on their own: lay it over itself, half a tile off, where it meets its edge
    v = W[..., 2]
    n = v.shape[0]
    e = np.abs(np.linspace(-1, 1, n))
    k = np.clip((e - 0.6) / 0.4, 0, 1)
    k = k * k * (3 - 2 * k)
    v = v * (1 - k)[None, :] + np.roll(v, n // 2, 1) * k[None, :]
    W[..., 2] = v * (1 - k)[:, None] + np.roll(v, n // 2, 0) * k[:, None]
    W8 = [u8(W[..., q], 0.2, 99.8) for q in range(3)]
    # alpha: how much cloud stands within a couple of kilometres (at half cover), so that a lone puff can be told from a bank
    c = np.clip((W8[0] / 255 - 0.5) * 2.5, 0, 1)
    c = c * np.clip((c - 0.16) / 0.32, 0, 1)
    W8 = np.dstack(W8 + [np.round(255 * ndimage.gaussian_filter(c, n * 0.0235, mode='wrap')).astype(np.uint8)])
    b = pack.write(os.path.join(land.OUT, 'sky.bin'), dict(format='krator-hero-sky', shape=128, detail=64, weather=512), dict(shape=S, detail=D, weather=W8))
    print('sky.bin', b, 'means', S.mean().round(1), D.mean().round(1), W8.mean((0, 1)).round(1), round(time.time() - t, 1), 's')
    if len(sys.argv) > 1:
        from PIL import Image
        Image.fromarray(np.concatenate([np.kron(S[::32, :, :].reshape(4 * 128, 128)[:512], np.ones((1, 1), np.uint8)), np.kron(D[0], np.ones((8, 8), np.uint8)), W8[..., 0], W8[..., 1], W8[..., 2]], 1)).save(sys.argv[1])
