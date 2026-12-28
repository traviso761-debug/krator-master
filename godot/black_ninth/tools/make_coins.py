#!/usr/bin/env python3
"""A heap of quds seen from above: some fourteen hundred coins thrown on one another by a seed, and what the light sees of them. Gilt leaf on a mound reads as sand from
four metres; what says "money" is the edge of each coin, its own slope, and the dark between.

    python3 godot/black_ninth/tools/make_coins.py [--sheet=<png>]

Writes tex/coins/{albedo.jpg, normal.jpg, roughness.png}: 1024 px for 0.42 m, without a seam (the coin is 33 mm across, as P.coins, S3's `_coin` and the bowls lay it).
A set like those of core/materials/library: a material names it by its path from there. Needs numpy and Pillow."""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "tex", "coins")
N, L, R = 1024, 0.42, 0.0165
PX = L / N


def blur(a, s):      # (round the edges of the sheet: it has none)
    f = np.fft.fftfreq(N) * N
    g = np.exp(-2.0 * (np.pi * s / N) ** 2 * (f[:, None] ** 2 + f[None, :] ** 2))
    return np.fft.ifft2(np.fft.fft2(a) * g).real


def heap(rng, n=1400):
    Z = np.full((N, N), -1.0)
    A = np.zeros((N, N, 3))                       # the normal: x to the right, y up the sheet, z out of it
    T = np.zeros((N, N, 3))                       # each coin's own colour, by its number
    w = int(np.ceil(R / PX)) + 2
    gy, gx = np.mgrid[-w:w + 1, -w:w + 1] * PX
    side = int(np.sqrt(n))
    for i in rng.permutation(side * side):
        cx, cy = ((i % side) + rng.random()) * L / side, ((i // side) + rng.random()) * L / side
        t = 0.62 * rng.beta(1.5, 3.0)
        a = rng.random() * 2 * np.pi
        nx, ny, nz = np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), np.cos(t)
        dz = -(nx * gx + ny * gy) / nz
        r = np.sqrt(gx ** 2 + gy ** 2 + dz ** 2) / R
        # in the coin's own plane: down its slope, and across it
        u = (gx * np.cos(a) + gy * np.sin(a)) / np.cos(t) / R
        v = (-gx * np.sin(a) + gy * np.cos(a)) / R
        th = np.arctan2(v, u) + rng.random() * 2 * np.pi
        rim = np.clip((r - 0.83) / 0.03, 0, 1) * np.clip((0.985 - r) / 0.045, 0, 1)
        if rng.random() < 0.55:                   # its face: the wheel, eight straight spokes that run through to the rim
            sp = np.abs(((th / (np.pi / 4.0)) % 1.0) - 0.5) * (np.pi / 4.0) * r      # (how far from the middle line between two spokes)
            mid = np.pi / 8.0 * r
            spoke = np.clip((0.050 - (mid - sp)) / 0.03, 0, 1)
            hub = np.clip((0.20 - r) / 0.03, 0, 1)
            fig = np.maximum(spoke, hub) * (r < 0.84)
        else:                                     # its back: a dome under a moon, worn to two bumps
            dome = np.clip((0.40 - np.hypot(u, v + 0.16)) / 0.10, 0, 1)
            moon = np.clip((0.17 - np.abs(np.hypot(u, v - 0.34) - 0.17)) / 0.10, 0, 1) * (v > 0.26)
            fig = np.maximum(dome * 0.8, moon * 0.6)
        worn = 0.45 + 0.55 * rng.random()
        h = 0.00042 * (0.9 * rim + 0.7 * worn * fig)
        hy, hx = np.gradient(h, PX)
        z = rng.random() * 0.020 + dz + h
        jx = (np.arange(-w, w + 1) + int(cx / PX)) % N
        jy = (np.arange(-w, w + 1) + int(cy / PX)) % N
        ix = np.ix_(jy, jx)
        k = (r < 1.0) & (z > Z[ix])
        q = np.stack([nx - hx * 1.4, ny - hy * 1.4, np.full_like(h, nz)], -1)
        q /= np.linalg.norm(q, axis=-1, keepdims=True)
        c = np.array([1.0, 1.0, 1.0]) * (0.80 + 0.30 * rng.random()) * np.array([1.0, 0.965 + 0.05 * rng.random(), 0.86 + 0.22 * rng.random()])
        c = c * (1.0 - 0.18 * np.clip((r - 0.70) / 0.13, 0, 1) * np.clip((0.86 - r) / 0.03, 0, 1))[..., None]      # (what no thumb gets at: along the foot of the rim)
        for dst, src in ((Z, z), (A, q), (T, c)):
            b = dst[ix]
            b[k] = src[k]
            dst[ix] = b
    return Z, A, T


def main():
    rng = np.random.default_rng(9)
    Z, A, T = heap(rng)
    low = Z < -0.5
    Z[low], A[low], T[low] = 0.0, (0, 0, 1), 0.5
    ao = np.clip(1.0 - (blur(Z, 0.0018 / PX) - Z) / 0.0019, 0.0, 1.0) * np.clip(1.10 - (blur(Z, 0.0065 / PX) - Z) / 0.0062, 0.10, 1.0)
    gold = np.array([0.905, 0.690, 0.235])
    alb = np.clip(gold * T * (0.16 + 0.84 * ao)[..., None] ** 0.9, 0, 1)
    rough = np.clip(0.30 + 0.30 * (1.0 - ao) + 0.06 * (T[..., 2] - 0.9), 0.05, 1.0)
    nrm = np.stack([A[..., 0], -A[..., 1], A[..., 2]], -1) * 0.5 + 0.5      # (rows run down the sheet)
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray((alb * 255 + 0.5).astype(np.uint8)).save(os.path.join(OUT, "albedo.jpg"), quality=92)
    Image.fromarray((nrm * 255 + 0.5).astype(np.uint8)).save(os.path.join(OUT, "normal.jpg"), quality=93)
    Image.fromarray((rough * 255 + 0.5).astype(np.uint8)).save(os.path.join(OUT, "roughness.png"))
    print("mean albedo %s, ao %.2f, roughness %.2f, %d bare pixels" % (np.round(alb.mean((0, 1)), 3), ao.mean(), rough.mean(), int(low.sum())))
    for a in sys.argv[1:]:
        if a.startswith("--sheet="):
            s = np.array([0.45, 0.55, 0.70])
            s = s / np.linalg.norm(s)
            lit = np.clip((A * s).sum(-1), 0, 1) * (0.3 + 0.7 * ao)
            Image.fromarray((np.clip(np.hstack([alb, alb * (0.25 + 1.0 * lit)[..., None], nrm]), 0, 1) * 255).astype(np.uint8)).save(a[8:])


main()
