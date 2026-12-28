#!/usr/bin/env python3
"""Four prints of a hand, as they come off on a wall: tex/hands.png, 1024 by 320, one channel (white is dye).

    python3 godot/black_ninth/tools/make_hands.py

A hand is a union of capsules (the palm two of them, each finger three joints with a gap where a joint does not touch the wall); what it leaves is that shape,
heavier at its edge than in the hollow of the palm, with a run or two under it. Nothing is drawn by chance that a number does not say: the same picture
comes out every time."""
import os
import numpy as np
from PIL import Image

W, H = 256, 320
HERE = os.path.dirname(os.path.abspath(__file__))


def noise(seed, cells, w=W, h=H):
    g = np.random.default_rng(seed).random((cells * h // w + 3, cells + 3))
    x = np.linspace(0, cells, w, endpoint=False)
    y = np.linspace(0, cells * h / w, h, endpoint=False)
    xi, yi = x.astype(int), y.astype(int)
    fx, fy = x - xi, y - yi
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a = g[np.ix_(yi, xi)]
    b = g[np.ix_(yi, xi + 1)]
    c = g[np.ix_(yi + 1, xi)]
    d = g[np.ix_(yi + 1, xi + 1)]
    fx, fy = fx[None, :], fy[:, None]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def capsule(px, py, a, b, r0, r1):
    ax, ay = a
    bx, by = b
    dx, dy = bx - ax, by - ay
    t = np.clip(((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy + 1e-9), 0, 1)
    return np.hypot(px - ax - t * dx, py - ay - t * dy) - (r0 + (r1 - r0) * t)


def hand(seed, spread, lean, thumb):
    # in centimetres: the palm's middle at the origin, the fingers up
    x = (np.arange(W) + 0.5) / W * 20.0 - 10.0
    y = 13.5 - (np.arange(H) + 0.5) / H * 25.0
    px, py = np.meshgrid(x, y)
    rng = np.random.default_rng(seed)
    wob = (noise(seed + 50, 9) - 0.5) * 0.55
    d = capsule(px, py, (-2.0, -2.6), (-1.9, 2.6), 2.15, 2.0)
    d = np.minimum(d, capsule(px, py, (1.6, -3.1), (2.0, 2.0), 2.3, 1.9))
    d = np.minimum(d, capsule(px, py, (-2.3, 2.6), (2.4, 2.0), 1.5, 1.4))
    d = np.minimum(d, capsule(px, py, (-0.2, -2.2), (0.0, 1.6), 1.5, 1.5))
    hollow = np.exp(-(((px - 0.2) / 1.7) ** 2 + ((py + 0.2) / 2.0) ** 2))
    tips = []
    for i, (bx, by, a, l, r) in enumerate([(-2.7, 3.8, 11.0, 6.4, 0.92), (-0.75, 4.35, 2.5, 7.3, 0.96), (1.2, 4.0, -5.0, 6.7, 0.92), (2.95, 3.0, -16.0, 5.1, 0.80)]):
        th = np.radians(a * spread + lean)
        ux, uy = -np.sin(th), np.cos(th)
        at = 0.0
        for j, s in enumerate([0.44, 0.29, 0.27]):
            p0, p1 = at + (0.10 if j else -0.6), at + s * l - 0.12
            d = np.minimum(d, capsule(px, py, (bx + ux * p0, by + uy * p0), (bx + ux * p1, by + uy * p1), r * (1.02 - 0.06 * j), r * (0.96 - 0.06 * j)))
            at += s * l
        tips.append((bx + ux * at, by + uy * at))
    th = np.radians(48.0 * thumb)
    ux, uy = -np.sin(th), np.cos(th)
    d = np.minimum(d, capsule(px, py, (-2.6, -1.7), (-2.6 + ux * 3.0, -1.7 + uy * 3.0), 1.55, 1.15))
    d = np.minimum(d, capsule(px, py, (-2.6 + ux * 3.3, -1.7 + uy * 3.3), (-2.6 + ux * 6.0, -1.7 + uy * 6.0), 1.05, 0.95))
    ink = np.clip(0.5 - (d + wob) / 0.42, 0, 1)
    ink *= 1.0 - 0.62 * hollow * (0.6 + 0.8 * noise(seed + 9, 12))
    ink *= 0.80 + 0.45 * noise(seed + 3, 26)
    edge = np.exp(-((d + 0.22) / 0.20) ** 2)
    ink = np.maximum(ink, edge * 0.92 * (ink > 0.05))
    for i in range(2 if seed % 2 else 1):      # what ran
        x0 = rng.uniform(-2.6, 3.0)
        l = rng.uniform(2.0, 5.2)
        run = capsule(px + 0.10 * np.sin(py * 1.3 + i), py, (x0, -4.6), (x0, -4.6 - l), 0.20, 0.28)
        ink = np.maximum(ink, np.clip(0.5 - run / 0.20, 0, 1) * 0.9)
    fade = np.minimum(np.clip((np.arange(W) + 0.5) / 8.0, 0, 1), np.clip((W - np.arange(W) - 0.5) / 8.0, 0, 1))[None, :]
    fade = fade * np.minimum(np.clip((np.arange(H) + 0.5) / 8.0, 0, 1), np.clip((H - np.arange(H) - 0.5) / 8.0, 0, 1))[:, None]
    return np.clip(ink, 0, 1) * fade


if __name__ == '__main__':
    row = np.concatenate([hand(11, 1.0, 0.0, 1.0), hand(24, 1.35, -4.0, 1.15), hand(37, 0.55, 5.0, 0.62), hand(52, 1.15, 9.0, 0.95)], axis=1)
    out = os.path.join(HERE, '..', 'tex', 'hands.png')
    Image.fromarray((row * 255.0 + 0.5).astype(np.uint8), 'L').save(out, optimize=True)
    print(os.path.normpath(out), row.shape, 'mean', round(float(row.mean()), 3))
