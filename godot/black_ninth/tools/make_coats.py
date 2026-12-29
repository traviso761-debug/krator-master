#!/usr/bin/env python3
"""Where the floor of the ninth storey has been walked through: tex/coats9.wear, how deep (0 untouched, 1 down to the wood), every 25 mm.

    python3 make_coats.py [--sheet=<png>]

The floor is black lacquer over eight coats of colour (shaders/bn_coats.gdshader lays them bare in their order). Where somebody goes every day it is worn, and
so the floor says who lives here: from the pallet in the cell to the table, nine times nine round it against the hand, to the east window, to the panel in
the wall, and to a sweeper's stool by the door. Nobody has ever walked to the great seat, nor to the bed.
Zone axes of s9: x east, z south, metres. Needs numpy only.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "tex", "coats9.wear")
X0, Z0, X1, Z1, STEP = -7.2, -2.3, 7.2, 7.2, 0.025
RNG = np.random.default_rng(909)


def noise(shape, cell, seed):
    """smooth noise, about -1..1, one bump every `cell` metres"""
    g = np.random.default_rng(seed).uniform(-1, 1, (int(shape[0] * STEP / cell) + 4, int(shape[1] * STEP / cell) + 4))
    y = np.arange(shape[0]) * STEP / cell + 1
    x = np.arange(shape[1]) * STEP / cell + 1
    yi, xi = y.astype(int), x.astype(int)
    fy, fx = (y - yi)[:, None], (x - xi)[None, :]
    fy = fy * fy * fy * (fy * (fy * 6 - 15) + 10)
    fx = fx * fx * fx * (fx * (fx * 6 - 15) + 10)
    a, b = g[np.ix_(yi, xi)], g[np.ix_(yi, xi + 1)]
    c, d = g[np.ix_(yi + 1, xi)], g[np.ix_(yi + 1, xi + 1)]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def along(X, Z, pts, half, deep):
    """a path: how far from its middle line each place is, and how worn that makes it. `deep` and `half` may be one number for each point"""
    pts = np.asarray(pts, float)
    half = np.broadcast_to(np.asarray(half, float), len(pts))
    deep = np.broadcast_to(np.asarray(deep, float), len(pts))
    out = np.zeros_like(X)
    for a, b, h0, h1, d0, d1 in zip(pts[:-1], pts[1:], half[:-1], half[1:], deep[:-1], deep[1:]):
        ab = b - a
        t = np.clip(((X - a[0]) * ab[0] + (Z - a[1]) * ab[1]) / max(ab @ ab, 1e-9), 0, 1)
        d = np.hypot(X - a[0] - ab[0] * t, Z - a[1] - ab[1] * t)
        # (feet keep to the middle of a path: it is worn flat, and its edges are steep, so that the eight show there as eight lines a finger wide)
        w = (d0 + (d1 - d0) * t) * np.clip(1.40 * (1 - (d / (h0 + (h1 - h0) * t)) ** 2), 0, 1) ** 1.15
        out = np.maximum(out, w)
    return out


def spot(X, Z, x, z, rx, rz, deep):
    return deep * np.clip(1.6 * (1 - ((X - x) / rx) ** 2 - ((Z - z) / rz) ** 2), 0, 1)


def loop(cx, cz, hx, hz, r, n=12):
    p = []
    for sx, sz, a0 in [(1, 1, 0.0), (-1, 1, 0.5), (-1, -1, 1.0), (1, -1, 1.5)]:
        for j in range(n + 1):
            a = (a0 + 0.5 * j / n) * np.pi
            p.append((cx + sx * (hx - r) + r * np.cos(a), cz + sz * (hz - r) + r * np.sin(a)))
    return p + [p[0]]


def main(argv):
    nx, nz = int(round((X1 - X0) / STEP)) + 1, int(round((Z1 - Z0) / STEP)) + 1
    X, Z = np.meshgrid(np.linspace(X0, X1, nx), np.linspace(Z0, Z1, nz))
    # nobody walks a straight line twice
    s = X.shape
    Xw = X + 0.20 * noise(s, 1.30, 1) + 0.075 * noise(s, 0.42, 2) + 0.020 * noise(s, 0.13, 5)
    Zw = Z + 0.20 * noise(s, 1.30, 3) + 0.075 * noise(s, 0.42, 4) + 0.020 * noise(s, 0.13, 6)
    ring = loop(0.0, 2.65, 4.28, 3.46, 1.5)
    ring = [p for p in ring if not (p[0] < -3.2 and -0.2 < p[1] < 5.6)]      # (in the west it goes round behind the great seat and its silk)
    j = min(range(len(ring)), key=lambda i: ring[i][0] + (0 if ring[i][1] > 2.65 else 100))
    ring = ring[:j + 1] + [(-4.75, 5.75), (-5.45, 5.05), (-5.74, 4.20), (-5.78, 3.20), (-5.76, 2.20), (-5.60, 1.25), (-5.10, 0.40), (-4.45, -0.25)] + ring[j + 1:]
    at = np.arange(len(ring))
    layers = [
        # round the table: deepest at the corners, where one turns on one's heel, and on the side of the cell; the far side is hardly through
        along(Xw, Zw, ring, 0.62 + 0.12 * np.sin(at * 0.9) + 0.07 * np.sin(at * 2.3), 0.74 + 0.15 * np.sin(at * 0.7 + 1.0) + 0.11 * np.sin(at * 1.9)),
        along(Xw, Zw, [(4.60, -1.75), (4.62, -1.10), (4.45, -0.10), (4.28, 1.20)], 0.44, [1.0, 1.0, 1.0, 1.0]),      # out of the cell
        along(Xw, Zw, [(-5.60, 4.55), (-5.85, 4.80), (-6.02, 4.86)], [0.44, 0.42, 0.40], 0.98),            # to the stool by the door
        spot(Xw, Zw, -6.02, 4.86, 0.36, 0.44, 1.05),                                                     # where his feet are
        along(Xw, Zw, [(4.28, 2.65), (5.40, 2.62), (6.15, 2.65)], [0.40, 0.36, 0.36], [0.95, 0.80, 0.86]),  # to the east window
        spot(Xw, Zw, 6.18, 2.65, 0.42, 0.62, 0.92),
        along(Xw, Zw, [(4.45, -0.35), (5.40, -0.85), (6.80, -1.00)], 0.36, [0.8, 0.62, 0.62]),             # to the panel in the wall
        along(Xw, Zw, [(-7.10, 6.35), (-5.70, 6.20), (-4.55, 5.80), (-3.60, 6.05)], 0.34, [0.52, 0.44, 0.44, 0.44]),  # whoever comes by the cupboard
        along(Xw, Zw, [(-4.40, 6.42), (4.40, 6.42)], 0.34, 0.50),                                         # before the seven boards
        spot(Xw, Zw, 1.90, 5.05, 0.40, 0.30, 0.45), spot(Xw, Zw, 2.05, 0.10, 0.36, 0.30, 0.40),            # where people have knelt at the table
        spot(Xw, Zw, -1.05, 0.00, 0.34, 0.26, 0.36), spot(Xw, Zw, 0.60, 5.30, 0.32, 0.24, 0.40),
    ]
    keep = np.ones_like(X)
    for w in layers:
        keep *= 1 - 0.92 * np.clip(w, 0, 1)
    w = (1 - keep) / 0.92
    on = np.clip(w * 5, 0, 1)
    w = np.clip(w + on * (0.15 * noise(s, 0.85, 9) + 0.065 * noise(s, 0.30, 7) + 0.035 * noise(s, 0.09, 8)), 0, 1.15)
    w = np.where(w < 0.02, 0, w)
    with open(OUT, "wb") as f:
        np.array([nx, nz], "<f4").tofile(f)
        w.astype("<f2").tofile(f)
    print("coats9.wear %d x %d, %d bytes; worn through on %.1f %% of the floor" % (nx, nz, os.path.getsize(OUT), 100 * (w > 0.79).mean()))
    for a in argv:
        if a.startswith("--sheet="):
            from PIL import Image
            hexes = "e8e4da 55307f 22407f 1f8f8c 2f6b3c c9a136 d8961a 8e1620".split()
            pal = np.array([[14, 13, 14]] + [[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in hexes] + [[150, 118, 84]], "u1")
            board = np.floor(X / 0.30).astype(int)
            w = w + (np.random.default_rng(5).uniform(-0.5, 0.5, 100)[board % 100] * 0.13) * np.clip(w * 5, 0, 1)
            i = np.clip(np.floor((w - 0.15) / 0.08) + 1, 0, 9).astype(int)
            Image.fromarray(pal[i]).save(a[8:])


main(sys.argv[1:])
