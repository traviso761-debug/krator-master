#!/usr/bin/env python3
"""The wheel, as six people draw it from memory in charcoal, and the stroke that is put into it afterwards: tex/wheels.png, 2048 by 256, one channel (white is
charcoal), eight cells of 256. Cells 0 to 5 are wheels (eight spokes, each a line through the middle and out to the rim; some with an arrow to say which way it
turns: with the sun); cells 6 and 7 the ninth spoke, straight up from the middle and a little out over the rim, by somebody who has done it often.

    python3 godot/black_ninth/tools/make_wheels.py

Charcoal catches on what stands proud of the wall and leaves the rest: a stroke is a distance to a line, bitten by a noise as fine as plaster. The same picture
comes out every time."""
import os
import numpy as np
from PIL import Image

N = 256
HERE = os.path.dirname(os.path.abspath(__file__))
ax = (np.arange(N) + 0.5) / N * 2.0 - 1.0
X, Y = np.meshgrid(ax, -ax)


def noise(seed, cells):
    g = np.random.default_rng(seed).random((cells + 2, cells + 2))
    t = np.linspace(0, cells, N, endpoint=False)
    i = t.astype(int)
    f = t - i
    f = f * f * (3 - 2 * f)
    a, b, c, d = g[np.ix_(i, i)], g[np.ix_(i, i + 1)], g[np.ix_(i + 1, i)], g[np.ix_(i + 1, i + 1)]
    fx, fy = f[None, :], f[:, None]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def line(pts, w):
    """how black a stroke along pts makes every place: pts (n, 2), w its half width at each of them"""
    d = np.full((N, N), 9.0)
    for (a, b, wa, wb) in zip(pts[:-1], pts[1:], w[:-1], w[1:]):
        v = b - a
        t = np.clip(((X - a[0]) * v[0] + (Y - a[1]) * v[1]) / (v @ v + 1e-9), 0, 1)
        d = np.minimum(d, np.hypot(X - a[0] - t * v[0], Y - a[1] - t * v[1]) - (wa + (wb - wa) * t))
    return d


def stroke(ink, pts, w, rng, k=1.0):
    pts = np.asarray(pts, float)
    n = len(pts)
    press = 1.0 + 0.28 * np.interp(np.arange(n), np.linspace(0, n, 6), rng.uniform(-1, 1, 6))
    d = line(pts, w * press)
    return np.maximum(ink, np.clip(0.5 - d / 0.022, 0, 1) * k)


def far(rim, o, a):
    """how far it is from o to the rim in the direction a (to the outer of its two lines, where it was gone round twice)"""
    d = rim - o
    off = np.abs((np.arctan2(d[:, 1], d[:, 0]) - a + np.pi) % (2 * np.pi) - np.pi)
    return float(np.hypot(d[:, 0], d[:, 1])[off < 0.09].max())


def wheel(seed, wobble, w, arrow, sure):
    rng = np.random.default_rng(seed)
    ink = np.zeros((N, N))
    c = rng.normal(0, 0.012 * wobble, 2)
    # the rim, begun somewhere and not quite met again
    t0 = rng.uniform(0, 2 * np.pi)
    t = t0 - np.linspace(0, 2 * np.pi + rng.uniform(0.05, 0.5), 90)
    r = 0.70 + 0.022 * wobble * np.sin(2 * t + rng.uniform(0, 6)) + 0.012 * wobble * np.sin(5 * t + rng.uniform(0, 6)) + np.linspace(0, 0.030 * wobble, 90)
    rim = np.stack([c[0] + np.cos(t) * r, c[1] + np.sin(t) * r * rng.uniform(0.95, 1.03)], 1)
    ink = stroke(ink, rim, w, rng)
    if sure < 2:      # (gone round twice)
        ink = stroke(ink, np.stack([c[0] + np.cos(t) * (r + 0.016), c[1] + np.sin(t) * (r - 0.010)], 1), w * 0.7, rng, 0.8)
    t = np.linspace(0, 2 * np.pi + 0.4, 30) + rng.uniform(0, 6)
    ink = stroke(ink, np.stack([c[0] + np.cos(t) * 0.105, c[1] + np.sin(t) * 0.10], 1), w * 0.9, rng)
    for j in range(4):      # four lines through the middle: eight spokes, and between the two upper ones a gap that stands straight up
        a = np.radians(22.5 + 45.0 * j + rng.normal(0, 1.7 * wobble))
        o = rng.normal(0, 0.012 * wobble, 2) + c
        over = [rng.normal(0.01, 0.02 * wobble), rng.normal(0.01, 0.02 * wobble)]
        e0, e1 = [far(rim, o, a + b) + max(0.4 * w, q) for b, q in ((np.pi, over[0]), (0.0, over[1]))]      # (every one of them gets there: a spoke that stops short is another sign)
        s = np.linspace(-e0, e1, 9)
        bow = rng.normal(0, 0.012 * wobble) * (1 - (s / 0.7) ** 2)
        ink = stroke(ink, np.stack([o[0] + np.cos(a) * s - np.sin(a) * bow, o[1] + np.sin(a) * s + np.cos(a) * bow], 1), w * rng.uniform(0.85, 1.1), rng)
    if arrow:      # which way it turns
        t = np.radians(np.linspace(66, 14, 16))
        p = np.stack([np.cos(t) * 0.875, np.sin(t) * 0.875], 1)
        ink = stroke(ink, p, w * 0.8, rng)
        e, v = p[-1], (p[-1] - p[-4]) / np.linalg.norm(p[-1] - p[-4])
        for s in (-1, 1):
            b = np.radians(148) * s
            q = np.array([v[0] * np.cos(b) - v[1] * np.sin(b), v[0] * np.sin(b) + v[1] * np.cos(b)])
            ink = stroke(ink, [e, e + q * 0.15], w * 0.8, rng)
    grain = 0.55 * noise(seed + 7, 96) + 0.45 * noise(seed + 8, 42)
    ink = ink * np.clip((grain - 0.18) / 0.34, 0.46, 1.0)      # (thin in places, and nowhere broken)
    return np.maximum(ink, 0.10 * np.clip(noise(seed + 9, 7) * 1.6 - 0.7, 0, 1) * (np.hypot(X, Y) < 0.8))      # (and where the sleeve has been)


def ninth(seed):
    rng = np.random.default_rng(seed)
    s = np.linspace(0, 1, 40)
    w = 0.026 + 0.020 * np.sin(np.pi * np.clip(s * 1.15, 0, 1)) - 0.034 * np.clip((s - 0.80) / 0.20, 0, 1)
    d = line(np.stack([0.004 * np.sin(s * 5 + seed), -0.02 + 0.96 * s], 1), np.maximum(w, 0.002))
    ink = np.clip(0.5 - d / 0.016, 0, 1)
    dry = noise(seed + 4, 120)
    return ink * np.clip(1.25 - 0.9 * np.clip((Y - 0.55) / 0.4, 0, 1) * (dry > 0.55), 0, 1)      # (the brush runs dry towards the point)


if __name__ == '__main__':
    cells = [wheel(3, 1.0, 0.026, True, 2), wheel(14, 1.5, 0.030, False, 1), wheel(27, 0.7, 0.020, True, 2), wheel(31, 2.2, 0.034, False, 2), wheel(45, 1.2, 0.024, True, 1), wheel(58, 1.8, 0.028, False, 2), ninth(6), ninth(9)]
    edge = np.minimum(np.clip((1 - np.abs(X)) / 0.03, 0, 1), np.clip((1 - np.abs(Y)) / 0.03, 0, 1))
    row = np.concatenate([np.clip(c, 0, 1) * edge for c in cells], axis=1)
    out = os.path.normpath(os.path.join(HERE, '..', 'tex', 'wheels.png'))
    Image.fromarray((row * 255.0 + 0.5).astype(np.uint8), 'L').save(out, optimize=True)
    print(out, row.shape, 'mean', round(float(row.mean()), 3), os.path.getsize(out) // 1024, 'KB')
