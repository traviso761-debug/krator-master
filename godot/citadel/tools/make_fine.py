#!/usr/bin/env python3
"""The citadel's fine work (2026-12-24, after the owner's "I'd prefer to avoid it looking like a kid's show"): carpets knot by knot, coloured glass piece by
piece, scrollwork in gold. Nothing here is a picture of anything with a face. Everything follows from a construction a master would have used: a carpet from
a cartoon on squared paper, in eight or nine dyes that bleed from row to row; a window from families of straight lines (the lead) whose pieces take their
glass by their shape, so that like goes with like; scrollwork from a stem that divides.
python3 godot/citadel/tools/make_fine.py [names...]     writes godot/citadel/data/art/<name>.jpg"""
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
TAU = 2 * math.pi


def rgb(s):
    return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.float32)


def save(name, a, q=90):
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGB')
    p = os.path.join(OUT, name + '.jpg')
    im.save(p, quality=q, subsampling=0)
    print(name, im.size, os.path.getsize(p) // 1024, 'KB')


def soft(h, w, cell, rng, octaves=3):
    """smooth noise, -1..1"""
    out = np.zeros((h, w), np.float32)
    amp = 1.0
    tot = 0.0
    for o in range(octaves):
        c = max(2.0, cell / 2 ** o)
        g = rng.standard_normal((int(h / c) + 3, int(w / c) + 3)).astype(np.float32)
        im = Image.fromarray(g, 'F').resize((int((g.shape[1]) * c), int((g.shape[0]) * c)), Image.BICUBIC)
        out += np.asarray(im)[:h, :w] * amp
        tot += amp
        amp *= 0.55
    return np.clip(out / tot, -2, 2)


# ---------------------------------------------------------------- carpets: a cartoon on squared paper
# madder in three baths, indigo in three, walnut, ivory (undyed), weld, and the green that is weld over indigo
DYE = {'K': '1b1512', 'W': 'd8c8a6', 'M': '7c2620', 'D': '4e1714', 'R': 'a9584a', 'N': '17213f', 'B': '2f4a6e', 'C': '6f8f9c', 'G': '3d4b30', 'g': '66703f',
       'O': 'b1772f', 'Y': 'c29a4e', 'T': '7b5a3c', 'P': '5a2c40'}
KEY = {c: i for i, c in enumerate(DYE)}
PAL = np.stack([rgb(v) for v in DYE.values()])


class Rug:
    """a grid of knots, w by h, all of one ground"""
    def __init__(s, w, h, ground):
        s.w, s.h = w, h
        s.a = np.full((h, w), KEY[ground], np.uint8)
        s.y, s.x = np.mgrid[0:h, 0:w].astype(np.float32)

    def put(s, m, c):
        s.a[m] = KEY[c]

    def box(s, x0, y0, x1, y1, c):
        s.a[max(0, int(y0)):int(y1), max(0, int(x0)):int(x1)] = KEY[c]

    def local(s, cx, cy, r):
        """the knots near a place, as views: (slice, x, y)"""
        x0, x1 = max(0, int(cx - r - 1)), min(s.w, int(cx + r + 2))
        y0, y1 = max(0, int(cy - r - 1)), min(s.h, int(cy + r + 2))
        sl = (slice(y0, y1), slice(x0, x1))
        return sl, s.x[sl] - cx, s.y[sl] - cy

    def stamp(s, cx, cy, r, f):
        """f(x, y) -> list of (mask, colour), laid in order"""
        sl, x, y = s.local(cx, cy, r)
        v = s.a[sl]
        for m, c in f(x, y):
            v[m] = KEY[c]

    def rosette(s, cx, cy, r, cs, n=8, edge='K'):
        def f(x, y):
            d = np.hypot(x, y)
            t = np.arctan2(y, x)
            lob = 0.84 + 0.16 * np.abs(np.cos(t * n / 2))
            out = [(d <= r * lob + 1.0, edge), (d <= r * lob, cs[0])]
            if len(cs) > 1:
                out.append((d <= r * 0.58, edge))
                out.append((d <= r * 0.50, cs[1]))
            if len(cs) > 2:
                out.append((d <= r * 0.24, cs[2]))
            return out
        s.stamp(cx, cy, r + 2, f)

    def octagon(s, cx, cy, r, c):
        s.stamp(cx, cy, r + 1, lambda x, y: [((np.maximum(np.abs(x), np.abs(y)) <= r) & (np.abs(x) + np.abs(y) <= r * 1.4142), c)])

    def star(s, cx, cy, r, c, w=None):
        """two squares, one on its corner: the eight-pointed star; or only its outline w knots wide"""
        def f(x, y):
            a = np.maximum(np.abs(x), np.abs(y))
            b = (np.abs(x) + np.abs(y)) / 1.4142
            m = np.minimum(a, b)
            if w is None:
                return [(m <= r * 0.7071, c)]
            return [((np.abs(a - r * 0.7071) <= w * 0.5) & (b <= r * 1.02), c), ((np.abs(b - r * 0.7071) <= w * 0.5) & (a <= r * 1.02), c)]
        s.stamp(cx, cy, r + 2, f)

    def line(s, pts, w, c):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
            for i in range(n + 1):
                x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
                s.box(round(x - w / 2), round(y - w / 2), round(x + w / 2), round(y + w / 2), c)

    def frame(s, d0, d1, c):
        """a stripe that runs all round, between two distances from the edge"""
        m = np.minimum(np.minimum(s.x, s.w - 1 - s.x), np.minimum(s.y, s.h - 1 - s.y))
        s.put((m >= d0) & (m < d1), c)

    def around(s, d, step, f):
        """places on a line d from the edge, evenly spaced on every side: f(x, y, turn, j)"""
        for side in range(4):
            L = (s.w if side % 2 == 0 else s.h) - 2 * d
            n = max(2, round(L / step))
            for j in range(n):
                u = d + L * (j + (0.0 if True else 0.5)) / n
                x, y = [(u, d), (s.w - 1 - d, u), (s.w - 1 - u, s.h - 1 - d), (d, s.h - 1 - u)][side]
                f(x, y, side, j)

    def woven(s, up, seed, wear=0.10):
        """in wool: each knot a little different, each dye bath a little different from the last, and a path worn down the middle"""
        rng = np.random.default_rng(seed)
        # (abrash: a new batch of yarn every so often, a shade off)
        rows = np.zeros((len(PAL), s.h), np.float32)
        for c in range(len(PAL)):
            y = 0
            v = 0.0
            while y < s.h:
                n = int(rng.integers(12, 60))
                v = 0.55 * v + float(rng.normal(0, 0.075))
                rows[c, y:y + n] = v
                y += n
        col = PAL[s.a]
        k = 1.0 + rows[s.a, np.arange(s.h)[:, None]] + rng.normal(0, 0.055, (s.h, s.w)) + 0.05 * soft(s.h, s.w, 60, rng)
        a = col * k[..., None]
        # worn where people walk: the colour goes toward its own grey, and lighter
        u = 1.0 - np.hypot((s.x / s.w - 0.5) * 2.0, (s.y / s.h - 0.5) * 1.5)
        q = np.clip(u + 0.35 * soft(s.h, s.w, 45, rng), 0, 1) * wear
        g = a.mean(axis=2, keepdims=True)
        a = a * (1 - q[..., None]) + (g * 0.75 + 42) * q[..., None]
        # each knot as it is seen from above: a little shadow at its foot
        a = np.repeat(np.repeat(a, up, 0), up, 1)
        shade = np.ones((up, up), np.float32)
        shade[-1, :] = 0.80
        shade[:, -1] *= 0.90
        return a * np.tile(shade, (s.h, s.w))[..., None]


def step_border(r, d0, d1, a, b, c, step):
    """two colours that bite into one another in steps, so that neither is the ground"""
    n = d1 - d0
    m = np.minimum(np.minimum(r.x, r.w - 1 - r.x), np.minimum(r.y, r.h - 1 - r.y))
    along = np.where((np.minimum(r.y, r.h - 1 - r.y) <= np.minimum(r.x, r.w - 1 - r.x)), r.x - r.w / 2, r.y - r.h / 2)
    t = np.abs(((along / step) % 1.0) - 0.5) * 2.0          # 0 .. 1 .. 0
    lv = np.floor(t * (n // 3)) * 3
    inside = (m >= d0) & (m < d1)
    r.put(inside, a)
    r.put(inside & (m - d0 < lv), b)
    r.put(inside & (m - d0 >= lv) & (m - d0 < lv + 1), c)


def dots(r, d, step, c, rad=1.6):
    r.around(d, step, lambda x, y, s, j: r.stamp(x, y, rad + 1, lambda X, Y: [((np.abs(X) + np.abs(Y)) <= rad, c)]))


def rug_eye():
    """rows of octagons, each with a star knotted in it, small crosses between: the sort of carpet that lies under the princes in the old miniatures"""
    W, H = 336, 504
    r = Rug(W, H, 'M')
    B = 62
    P = 53
    nx, ny = 4, 7
    ox, oy = (W - (nx - 1) * P) / 2, (H - (ny - 1) * P) / 2 + 0.0
    for j in range(ny):
        for i in range(nx):
            x, y = ox + i * P, oy + j * P
            g = 'NDGN'[(i + 2 * j) % 4] if (i + j) % 2 == 0 else 'DNDG'[(i + j) % 4]
            r.octagon(x, y, 25.0, 'W')
            r.octagon(x, y, 23.4, 'K')
            r.octagon(x, y, 22.6, g)
            r.star(x, y, 21.0, 'O' if (i + j) % 2 == 0 else 'W', 2.6)
            r.star(x, y, 14.4, 'W' if (i + j) % 2 == 0 else 'Y', None)
            r.star(x, y, 12.6, 'M' if g != 'D' else 'N', None)
            r.rosette(x, y, 6.2, ['W', 'N', 'O'])
            for q in range(8):
                a = TAU * (q + 0.5) / 8
                r.stamp(x + 18.4 * math.cos(a), y + 18.4 * math.sin(a), 3, lambda X, Y: [((np.abs(X) + np.abs(Y)) <= 2.0, 'C' if g != 'G' else 'Y')])
    for j in range(ny + 1):
        for i in range(nx + 1):
            x, y = ox + (i - 0.5) * P, oy + (j - 0.5) * P
            r.stamp(x, y, 13, lambda X, Y: [((np.abs(X) + np.abs(Y)) <= 11.5, 'W'), ((np.abs(X) + np.abs(Y)) <= 9.8, 'N'), ((np.abs(X) + np.abs(Y)) <= 6.0, 'O'), ((np.abs(X) + np.abs(Y)) <= 4.2, 'D'), ((np.abs(X) + np.abs(Y)) <= 1.6, 'W')])
    # borders, from the field outward
    r.frame(0, B, 'N')
    r.frame(B - 2, B, 'W')
    r.frame(B - 12, B - 2, 'D')
    dots(r, B - 7, 7.0, 'Y', 2.0)
    r.frame(B - 14, B - 12, 'W')
    # the broad one: shafts that rise and turn in on themselves, white on indigo; as if it were writing, which it no longer is
    d0, d1 = 17, B - 14
    r.frame(d0, d1, 'N')
    m = np.minimum(np.minimum(r.x, W - 1 - r.x), np.minimum(r.y, H - 1 - r.y))
    long_ = np.minimum(r.y, H - 1 - r.y) <= np.minimum(r.x, W - 1 - r.x)
    al = np.where(long_, r.x - W / 2, r.y - H / 2)
    st = 28.0
    u = np.abs((al / st) % 1.0 - 0.5) * st          # 0 at a shaft pair's middle .. 14
    v = m - d0                                       # 0 .. 31 from the outside in
    inb = (m >= d0) & (m < d1)
    w = ((np.abs(u - 3.0) <= 1.3) & (v > 4) & (v < 24)) | ((np.abs(v - 24.5) <= 1.3) & (u < 9.4) & (u > 1.8)) | ((np.abs(u - 8.2) <= 1.3) & (v > 14) & (v < 25.5)) | ((np.abs(v - 14.5) <= 1.2) & (u > 6.9) & (u < 14.1)) | ((np.abs(v - 5.0) <= 1.3) & (u > 1.8))
    r.put(inb & w, 'W')
    e = ((np.abs(u - 12.2) + np.abs(v - 21.5)) <= 3.0) | ((np.abs(u - 12.4) + np.abs(v - 9.6)) <= 2.4)
    r.put(inb & e, 'O')
    r.frame(15, 17, 'W')
    step_border(r, 6, 15, 'D', 'O', 'K', 9.0)
    r.frame(4, 6, 'W')
    r.frame(0, 4, 'K')
    save('rg_eye', r.woven(4, 11), 88)


def cypress(r, x, y, h, up=1):
    w = h * 0.19
    def f(X, Y):
        t = -Y * up / h          # 0 foot .. 1 tip
        ww = w * np.where(t < 0.22, 0.45 + 2.5 * np.clip(t, 0, 1), np.sqrt(np.clip((1.0 - t) / 0.78, 0, 1)) ** 1.15)
        body = (t > 0.05) & (t < 1.0) & (np.abs(X) <= ww)
        inn = (t > 0.09) & (t < 0.96) & (np.abs(X) <= ww - 1.2)
        chev = inn & (((t * h * 0.36 + np.abs(X) * 0.42) % 2.0) < 0.62)
        trunk = (t >= -0.03) & (t <= 0.06) & (np.abs(X) <= 1.1)
        return [(body, 'Y'), (inn, 'G'), (chev, 'g'), (trunk, 'T')]
    r.stamp(x, y - up * h / 2, h, lambda X, Y: f(X, Y - up * h / 2))


def shrub(r, x, y, h, up, cs):
    r.line([(x, y), (x, y - up * h * 0.84)], 1.6, 'T')
    for t, s in [(0.22, 1.0), (0.42, 0.95), (0.62, 0.70)]:
        yb = y - up * h * t
        for q in (-1, 1):
            x1 = x + q * h * 0.32 * s
            y1 = yb - up * h * 0.17
            r.line([(x, yb), (x1, y1)], 1.2, 'g')
            r.rosette(x1, y1, 3.4, [cs[0], cs[1]], 6, 'K')
            r.stamp(x + q * h * 0.16 * s, yb - up * h * 0.13, 2, lambda X, Y: [((np.abs(X) + np.abs(Y)) <= 1.5, 'g')])
    r.rosette(x, y - up * h * 0.90, 4.4, [cs[0], cs[1], 'Y'], 6, 'K')


def rug_river():
    """a garden, as they are laid out: a river down it and two across, trees of two kinds on every bank. Whoever sits in winter sits in this"""
    W, H = 384, 576
    r = Rug(W, H, 'N')
    B = 58
    rng = np.random.default_rng(5)
    # the beds: a sprig to every place, no two rows alike
    x0, x1, y0, y1 = B, W - B, B, H - B
    cx = W / 2
    ws = 15
    arms = [H * 0.335, H * 0.665]
    beds = [(x0, cx - ws), (cx + ws, x1)]
    rows = [(y0, arms[0] - 12), (arms[0] + 12, H / 2), (H / 2, arms[1] - 12), (arms[1] + 12, y1)]
    for bi, (a, b) in enumerate(beds):
        for ri, (c, d) in enumerate(rows):
            g = 'NDDN'[ri]
            r.box(a, c, b, d, g)
            up = [1, -1, 1, -1][ri]
            foot = d if up == 1 else c
            n = 5
            for i in range(n):
                x = a + (b - a) * (i + 0.5) / n
                if i % 2 == 0:
                    shrub(r, x, foot - up * 4, 40, up, [['W', 'M'], ['R', 'W'], ['O', 'N']][(i // 2 + ri + bi) % 3])
                else:
                    cypress(r, x, foot - up * 4, 62)if up == 1 else cypress(r, x, foot - up * 4, 62, -1)
            hh = abs(d - c)
            if hh > 84:
                for i in range(n + 1):
                    x = a + (b - a) * i / n
                    if a + 4 < x < b - 4:
                        shrub(r, x, foot - up * 52, 30, up, [['Y', 'M'], ['W', 'N']][(i + ri) % 2])
                for i in range(n):
                    shrub(r, a + (b - a) * (i + 0.5) / n, foot - up * 88, 26, up, [['R', 'W'], ['C', 'Y'], ['W', 'M']][(i + ri) % 3])
            for i in range(26):          # and between them whatever has seeded itself
                x, y = rng.uniform(a + 5, b - 5), rng.uniform(min(c, d) + 5, max(c, d) - 5)
                sl, X, Y = r.local(x, y, 3)
                if (r.a[sl] == KEY[g]).all():
                    r.rosette(x, y, 1.9, ['RYWC'[i % 4]], 5, g)
    # the water: light on dark in broken lines; its banks
    def water(xa, ya, xb, yb, vert):
        r.box(xa - 5, ya - 5, xb + 5, yb + 5, 'K')
        r.box(xa - 4, ya - 4, xb + 4, yb + 4, 'W')
        r.box(xa - 2, ya - 2, xb + 2, yb + 2, 'M')
        r.box(xa, ya, xb, yb, 'B')
        sl = (slice(int(ya), int(yb)), slice(int(xa), int(xb)))
        X, Y = (r.x[sl], r.y[sl]) if vert else (r.y[sl], r.x[sl])
        zz = Y + 2.6 * np.abs(((X / 7.0) % 1.0) - 0.5) * 2
        v = r.a[sl]
        v[(zz % 7.0) < 1.7] = KEY['C']
        v[((zz + 3.4) % 14.0) < 1.0] = KEY['W']
    for y in arms:
        water(x0, y - 9, x1, y + 9, False)
    water(cx - 11, y0, cx + 11, y1, True)
    for y in arms:
        sl, X, Y = r.local(cx, y, 34)
        for rad, c in [(31, 'K'), (30, 'W'), (28, 'D'), (21, 'Y'), (20, 'N')]:
            r.octagon(cx, y, rad, c)
        r.star(cx, y, 24.5, 'O', 2.0)
        r.rosette(cx, y, 13, ['W', 'M', 'Y'], 12)
        for q in range(8):
            a = TAU * (q + 0.5) / 8
            r.rosette(cx + 23.4 * math.cos(a), y + 23.4 * math.sin(a), 2.6, ['W'], 5, 'D')
    r.rosette(cx, H / 2, 17, ['Y', 'M', 'W'], 10)
    # borders
    r.frame(0, B, 'M')
    r.frame(B - 2, B, 'W')
    r.frame(B - 13, B - 2, 'W')
    dots(r, B - 7.5, 9.0, 'M', 3.2)
    dots(r, B - 7.5, 9.0, 'Y', 1.2)
    r.frame(B - 15, B - 13, 'K')
    d0, d1 = 16, B - 15          # the broad one: palmettes on a stem that turns from side to side
    r.frame(d0, d1, 'D')
    mid = (d0 + d1) / 2
    def flower(x, y, s, j):
        nx, ny = [(0, 1), (-1, 0), (0, -1), (1, 0)][s]
        q = 1 if j % 2 == 0 else -1
        px, py = x + nx * q * 3.0, y + ny * q * 3.0
        def f(X, Y):
            u = (X * nx + Y * ny) * q
            v = X * -ny + Y * nx
            t = np.arctan2(v, u + 5.0)
            d = np.hypot(v, u + 5.0)
            lob = 0.86 + 0.14 * np.abs(np.cos(t * 4.5))
            on = (np.abs(t) < 1.25)
            return [(on & (d < 13.5 * lob + 1), 'K'), (on & (d < 13.5 * lob), ['W', 'Y'][(j // 2) % 2]), (on & (d < 9.5 * lob), ['M', 'N'][(j // 2) % 2]), (on & (d < 5.6 * lob), 'R')]
        r.stamp(px, py, 16, f)
    def stem(x, y, s, j):
        nx, ny = [(0, 1), (-1, 0), (0, -1), (1, 0)][s]
        tx, ty = [(1, 0), (0, 1), (-1, 0), (0, -1)][s]
        pts = []
        for i in range(13):
            u = (i / 12.0) * 21.0
            v = 9.0 * math.cos(math.pi * i / 12.0) * (1 if j % 2 == 0 else -1)
            pts.append((x + tx * u - nx * v, y + ty * u - ny * v))
        r.line(pts, 1.4, 'g')
        for i in (3, 9):
            r.stamp(pts[i][0] + nx * 3, pts[i][1] + ny * 3, 3, lambda X, Y: [((np.abs(X) + np.abs(Y)) <= 2.2, 'C')])
    r.around(mid, 21.0, stem)
    r.around(mid, 21.0, flower)
    r.frame(14, 16, 'K')
    step_border(r, 5, 14, 'N', 'O', 'W', 9.0)
    r.frame(3, 5, 'W')
    r.frame(0, 3, 'K')
    save('rg_river', r.woven(4, 7), 86)


def rug_andes():
    """from the high plain, in the way of the old lords: one figure, stairs and a returning line, over and over in a few browns, and toward the edges it is
    squeezed narrower and narrower, as if the cloth went on round the corner"""
    W, H = 280, 420
    r = Rug(W, H, 'T')
    B = 14
    widths = [9, 13, 19, 27, 38, 27, 19, 13, 9]
    tot = sum(widths)
    inner = W - 2 * B
    xs = [B]
    for w in widths:
        xs.append(xs[-1] + inner * w / tot)
    cell = 44.0
    pairs = [('O', 'D'), ('W', 'K'), ('M', 'Y'), ('T', 'W'), ('D', 'O'), ('N', 'W')]
    for i, w in enumerate(widths):
        a, b = xs[i], xs[i + 1]
        m = (r.x >= a) & (r.x < b) & (r.y >= B) & (r.y < H - B)
        u = (r.x - a) / (b - a)
        if i > 4 or (i == 4 and False):
            u = 1.0 - u
        v = ((r.y - B) / cell)
        j = np.floor(v).astype(int)
        v = v - j
        flip = (j + i) % 2 == 1
        u2 = np.where(flip, 1.0 - u, u)
        v2 = np.where(flip, 1.0 - v, v)
        g = 12
        U = np.floor(u2 * g)
        V = np.floor(v2 * g)
        stair = V >= g - 1 - np.floor((U) / 2) * 2 + 0          # the steps, rising to one side
        # the returning line, in the other half
        cu, cv = U, V
        sp = ((cv == 1) & (cu <= 8)) | ((cu == 1) & (cv <= 7)) | ((cv == 7) & (cu >= 1) & (cu <= 5)) | ((cu == 5) & (cv >= 4) & (cv <= 7)) | ((cv == 4) & (cu >= 3) & (cu <= 5))
        for k in range(len(pairs)):
            mk = m & (((j + 2 * abs(i - 4) + (i > 4) * 3) % len(pairs)) == k)
            r.put(mk, pairs[k][0])
            r.put(mk & (stair | sp), pairs[k][1])
        r.put(m & (r.x - a < 1.3), 'K')
        r.put((r.x >= a) & (r.x < b) & (np.abs(((r.y - B) / cell) - np.round((r.y - B) / cell)) * cell < 0.9), 'K')
    r.frame(0, B, 'D')
    r.frame(B - 2, B, 'W')
    step_border(r, 2, B - 2, 'D', 'Y', 'K', 8.0)
    r.frame(0, 2, 'K')
    save('rg_andes', r.woven(4, 3, 0.06), 88)


def rug_still():
    """black and white: rings of lozenges that grow from the middle, and nothing else. It is meant for a floor nobody sits on"""
    W, H = 336, 504
    r = Rug(W, H, 'K')
    B = 26
    X = r.x - (W - 1) / 2
    Y = r.y - (H - 1) / 2
    R = np.hypot(X, Y * 0.86)
    t = np.arctan2(Y * 0.86, X)
    n = 24
    lr = np.log(np.maximum(R, 3.0)) * n / TAU
    a = (t * n / TAU + lr) % 1.0
    b = (t * n / TAU - lr) % 1.0
    chk = (a < 0.5) ^ (b < 0.5)
    r.put(chk, 'W')
    edge = np.minimum(np.minimum(np.abs(a - 0.5), np.minimum(a, 1 - a)), np.minimum(np.abs(b - 0.5), np.minimum(b, 1 - b))) * R * TAU / n < 0.8
    r.put(edge & (R > 40), 'T')
    r.put(R < 7, 'O')
    r.frame(0, B, 'K')
    r.frame(B - 2, B, 'W')
    step_border(r, 6, B - 4, 'K', 'W', 'T', 14.0)
    r.frame(3, 5, 'W')
    save('rg_still', r.woven(4, 19, 0.05), 88)


# ---------------------------------------------------------------- glass: families of straight lines, and what lies between them
def band_tent():
    """a tent band, woven on a loom no wider than itself and as long as the tent is round: the poles are tied with it. Lozenges with horns that turn
    outward, saw teeth, a chain; undyed brown on undyed white, and madder. (across: the width; along: one repeat, which closes on itself)"""
    W, H = 56, 224
    r = Rug(W, H, 'W')
    cx = (W - 1) / 2.0
    for j in range(2):          # a repeat has two great lozenges: one dark, one red
        cy = H * (j + 0.5) / 2 - 0.5
        a, b = ('K', 'M') if j == 0 else ('M', 'N')
        st = 4.0
        X, Y = np.abs(np.floor((r.x - cx) / 2 + 0.5) * 2), np.abs(np.floor((r.y - cy) / st + 0.5) * st)
        d = X * 1.9 + Y
        here = np.abs(r.y - cy) < H / 4
        for lim, c in [(42, a), (35, 'W'), (31, b), (22, 'O' if j == 0 else 'W'), (17, a), (9, 'W'), (4, b)]:
            r.put(here & (d <= lim), c)
        # horns at both ends and both sides, in steps
        for g in (-1, 1):
            for q in (-1, 1):
                r.line([(cx + q * 2, cy + g * 41), (cx + q * 2, cy + g * 47), (cx + q * 9, cy + g * 47), (cx + q * 9, cy + g * 41), (cx + q * 14, cy + g * 41)], 2, a)
                r.line([(cx + q * 14, cy + g * 41), (cx + q * 14, cy + g * 34), (cx + q * 18, cy + g * 34)], 2, a)
        # between two lozenges a bar, with teeth to both sides
    for j in range(2):
        cy = (H * j / 2.0) % H
        for o in (-H, 0, H):
            Y = np.abs(r.y - (cy + o) + 0.5)
            r.put(Y < 5, 'K')
            r.put((Y < 5) & (np.abs(((r.x - cx) / 7.0) % 1.0 - 0.5) > 0.27) & (Y < 3), 'O' if j else 'W')
    # its selvedges: a stripe, saw teeth, a stripe, a chain
    m = np.minimum(r.x, W - 1 - r.x)
    r.put(m < 9, 'K')
    r.put((m >= 1) & (m < 3) & ((r.y % 8) < 4), 'W')
    t = np.abs(((r.y / 8.0) % 1.0) - 0.5) * 8.0
    r.put((m >= 4) & (m < 8) & ((m - 4) < t), 'M')
    r.put((m >= 8) & (m < 9), 'O')
    a = r.woven(6, 27, 0.0)
    save('bd_tent', a, 90)


def cells(fields):
    """fields: a list of (signed distance in pixels) or (index array, distance): -> label of each piece, distance to its nearest lead, area of each piece"""
    key = d = None
    for i, (idx, dist) in enumerate(fields):          # (they may come one at a time: a great window has a hundred and fifty)
        if key is None:
            key = np.zeros(dist.shape, np.int64)
            d = np.full(dist.shape, 1e9, np.float32)
        key = (key * 1000003 + idx.astype(np.int64) + 7919 * i) & 0x7FFFFFFFFFFF
        d = np.minimum(d, dist)
    h, w = key.shape
    u, lab = np.unique(key, return_inverse=True)
    lab = lab.reshape(h, w).astype(np.int32)
    return lab, d, np.bincount(lab.ravel(), minlength=len(u))


def lines(X, Y, a, step, off=0.0):
    u = (X * math.cos(a) + Y * math.sin(a)) / step + off
    f = np.floor(u)
    fr = u - f
    return f, np.minimum(fr, 1 - fr) * step


def side(v):
    return (v > 0).astype(np.int32), np.abs(v)


def glaze(lab, d, area, chord, rng, lead=5.0, by=None, leadc='0b0806', vary=0.16, which=None):
    """like pieces, like glass: `chord` = [(colour, share)...], dealt to the kinds of piece from the smallest up (or by `by`, a number for each piece)"""
    n = len(area)
    k = by if by is not None else np.round(np.log(np.maximum(area, 1)) * 14).astype(int)
    kinds, inv = np.unique(k, return_inverse=True)
    tot = np.zeros(len(kinds))
    np.add.at(tot, inv, area)
    cum = (np.cumsum(tot) - tot * 0.5) / tot.sum()
    def deal(ch):
        sh = np.cumsum([c[1] for c in ch])
        pick = np.searchsorted(sh / sh[-1], cum, side='left').clip(0, len(ch) - 1)
        return np.stack([rgb(c[0]) for c in ch])[pick][inv]
    if which is None:
        cols = deal(chord)
    else:          # (several chords, and for each piece which of them)
        cols = np.zeros((n, 3), np.float32)
        for q, ch in enumerate(chord):
            cols = np.where((which == q)[:, None], deal(ch), cols)
    tone = np.exp(rng.normal(0, vary, n))[:, None] * (1 + rng.normal(0, 0.05, (n, 3)))
    cols = cols * tone
    a = cols[lab]
    h, w = lab.shape
    st = soft(h, w, 26, rng) * 0.09 + soft(h, w, 9, rng, 2) * 0.05          # (seeds and streaks)
    a = a * (1 + st[..., None])
    # darker along the lead, where a century's dust lies; then the lead itself
    e = np.clip((d - lead * 0.5) / (lead * 1.6), 0, 1)
    a = a * (0.62 + 0.38 * e[..., None])
    m = np.clip(d - lead * 0.5 + 0.5, 0, 1)[..., None]
    return a * m + rgb(leadc) * (1 - m)


def smooth(a, f=2):
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGB')
    return np.asarray(im.resize((im.width // f, im.height // f), Image.LANCZOS)).astype(np.float32)


RUBY, WINE, AMBER, HONEY, CLEAR, SMOKE = '9c1420', '5c0f1e', 'c87418', 'dda650', 'dccfae', 'b9a98c'
COBALT, SKY, AQUA, TEAL, GREEN, OLIVE, VIOLET, ROSE = '14307e', '5f8fc0', '9ccfcf', '12706c', '1c6a3c', '7e8c34', '4a2468', 'c87478'


def girih(X, Y, unit, n=5, offs=(0.0, 0.382), turn=0.0):
    """n directions, two lines to each: stars of 2n points where they agree. For n = 5 it never repeats: the pattern of the old shrines at the desert's edge"""
    f = []
    for k in range(n):
        a = turn + math.pi * k / n
        for o in offs:
            f.append(lines(X, Y, a, unit, o + 0.0713 * k if n == 5 else o))
    return f


def window(name, chord_in, chord_out, seed, n=5, unit=0.47, W=1.6, H=3.2):
    """a tall light: a border of small panes, an arch within, one glass inside it and another without"""
    S = 1280
    h = int(S * H / W)
    yy, xx = np.mgrid[0:h, 0:S].astype(np.float32)
    px = S / W
    x = (xx + 0.5) / px - W / 2
    y = H - (yy + 0.5) / px
    rng = np.random.default_rng(seed)
    b = 0.125
    ins = np.minimum(np.minimum(W / 2 - np.abs(x), y), H - y) - b           # inside the border
    # the arch: two arcs from four centres, near enough
    aw = W / 2 - b - 0.10
    ys = H - b - 0.12 - aw * 1.28
    R = aw * 1.62
    arc = R - np.hypot(np.abs(x) + (R - aw), np.maximum(y - ys, 0) * 0.80)
    side_ = aw - np.abs(x)
    inn = np.where(y > ys, arc, np.minimum(side_, y - (b + 0.10)))
    gx = girih(x * px, (y - ys * 0.52) * px, unit * px, n)
    lab0, d0, ar0 = cells([(i, e) for i, e in gx] + [side(inn * px)])
    a_in = glaze(lab0, d0, ar0, chord_in, rng, 7.5)
    lab1, d1, ar1 = cells([lines(x * px, y * px, math.pi / 4, 0.115 * px), lines(x * px, y * px, -math.pi / 4, 0.115 * px), side(inn * px)])
    a_out = glaze(lab1, d1, ar1, chord_out, rng, 7.0, by=rng.integers(0, 40, len(ar1)))
    m = 0.20
    along = np.where(np.minimum(W / 2 - np.abs(x), 99) < np.minimum(y, H - y), y, x + W / 2)
    lab2, d2, ar2 = cells([lines(along * px, 0 * x, 0.0, m * px / 2, 0.0), side(ins * px)])
    q = np.abs((along / m) % 1.0 - 0.5) * m
    dia = (0.043 - (np.abs(((along / (m / 2)) % 1.0 - 0.5) * m / 2) + np.abs(ins + b / 2))) * px
    lab2, d2, ar2 = cells([lines(along * px, 0 * x, 0.0, m * px / 2, 0.0), side(ins * px), side(dia)])
    a_b = glaze(lab2, d2, ar2, [chord_in[0], chord_out[-1], chord_in[-1]], rng, 7.0)
    a = np.where((ins > 0)[..., None], np.where((inn > 0)[..., None], a_in, a_out), a_b)
    # the heavier bars: round the whole, round the arch
    for v, w_ in [(np.abs(ins) * px, 17.0), (np.abs(inn) * px + (ins < 0) * 1e6, 15.0), (np.minimum(np.minimum(W / 2 - np.abs(x), y), H - y) * px, 22.0)]:
        mm = np.clip(v - w_ * 0.5 + 0.5, 0, 1)[..., None]
        a = a * mm + rgb('0b0806') * (1 - mm)
    save(name, smooth(a), 90)


def rose(name, chord, seed, n=16, rs=(0.17, 0.36, 0.56, 0.75), size=2048, lead=7.0, rings=(0.955,), core=0.075, cut=2, sect=None):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    x = ((xx + 0.5) / size - 0.5) * 2
    y = (0.5 - (yy + 0.5) / size) * 2
    r = np.hypot(x, y)
    t = np.arctan2(y, x)
    px = size / 2.0
    rng = np.random.default_rng(seed)
    m = n * 3          # the outer ring: small round lights between two rims

    def fields():
        for i, q in enumerate(rs):
            for k in range(n):
                a = TAU * k / n + (math.pi / n if i % 2 else 0.0)
                yield side((x * math.cos(a) + y * math.sin(a) - q) * px)
        for q in [core] + list(rings):
            yield side((r - q) * px)
        u = (t / TAU * m) % 1.0
        yield np.where(r > rings[0], np.floor(t / TAU * m), 0), np.where(r > rings[0], np.minimum(u, 1 - u) * TAU * r / m * px, 1e6).astype(np.float32)
    lab, d, ar = cells(fields())
    # like with like: a piece's kind is its size and how far out it lies
    cnt = np.maximum(ar, 1)
    mr = np.bincount(lab.ravel(), weights=r.ravel().astype(np.float64)) / cnt
    kind = np.round(mr * 90).astype(int) * 1000 + np.round(np.log(cnt) * 5).astype(int)
    if sect is None:
        a = glaze(lab, d, ar, chord, rng, lead, by=(kind * 7919) % 1009)
    else:          # eight glasses in their order round the wheel, each with its own lights and darks
        mx = np.bincount(lab.ravel(), weights=np.cos(t).ravel().astype(np.float64)) / cnt
        my = np.bincount(lab.ravel(), weights=np.sin(t).ravel().astype(np.float64)) / cnt
        s = np.floor(((np.arctan2(my, mx) / TAU) * 8 + 0.5 + 2.1 * mr) % 8).astype(int)          # (it turns as it goes out)
        a = glaze(lab, d, ar, sect, rng, lead, by=(kind * 7919) % 1009, which=s)
    lim = np.clip((0.995 - r) * px, 0, 1)[..., None]
    a = a * lim
    for q in list(rings) + [core]:
        mm = np.clip(np.abs(r - q) * px - lead * 0.9 + 0.5, 0, 1)[..., None]
        a = a * mm + rgb('0b0806') * (1 - mm)
    save(name, smooth(a, cut), 90)


def orosi():
    """the sash one slides up: small lights in walnut, a good half of them clear; it repeats every nine tenths of a metre"""
    S = 1536
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    rng = np.random.default_rng(4)
    u = S / 3.0
    f = []
    for a, st in [(0, u), (math.pi / 2, u), (math.pi / 4, u / math.sqrt(2)), (-math.pi / 4, u / math.sqrt(2))]:
        for o in (0.146, -0.146):
            f.append(lines(xx, yy, a, st, o))
    lab, d, ar = cells(f)
    a = glaze(lab, d, ar, [(RUBY, 0.10), (AMBER, 0.12), (COBALT, 0.12), (GREEN, 0.08), (CLEAR, 0.58)], rng, 13.0, leadc='1a100a', vary=0.10)
    save('gl_orosi', smooth(a), 90)


def moss():
    """the pane over the beds of the guests from Dalab: bottle glass, hand blown, no two sheets of one green, broken to fit one another and leaded; three bars of
    iron carry it. Rain runs over it"""
    S = 2048
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    px = S / 2.0
    x = ((xx + 0.5) / S - 0.5) * 2
    y = (0.5 - (yy + 0.5) / S) * 2
    r = np.hypot(x, y)
    rng = np.random.default_rng(77)
    n = 58
    p = rng.uniform(-1.05, 1.05, (n, 2)).astype(np.float32)
    sm = 256
    gy, gx = np.mgrid[0:sm, 0:sm].astype(np.float32)
    g = np.stack([((gx + 0.5) / sm - 0.5) * 2.1, (0.5 - (gy + 0.5) / sm) * 2.1], -1).reshape(-1, 2)
    for _ in range(3):          # (each a little toward the middle of its own piece: slips and splinters go into the melt again)
        own = np.argmin(((g[:, None] - p[None]) ** 2).sum(-1), 1)
        for j in range(n):
            q = g[own == j]
            if len(q):
                p[j] = p[j] * 0.45 + q.mean(0) * 0.55
    wx = x + 0.012 * soft(S, S, 300, rng)
    wy = y + 0.012 * soft(S, S, 300, rng)
    d1 = np.full((S, S), 9.0, np.float32)
    d2 = np.full((S, S), 9.0, np.float32)
    lab = np.zeros((S, S), np.int32)
    for j in range(n):
        d = np.hypot(wx - p[j, 0], wy - p[j, 1])
        near = d < d1
        d2 = np.where(near, d1, np.minimum(d2, d))
        lab = np.where(near, j, lab)
        d1 = np.where(near, d, d1)
    gap = (d2 * d2 - d1 * d1) / 2.0
    far = np.zeros((S, S), np.float32)          # (from the line that halves the way between the two: half the difference of the squares over how far apart they are)
    second = np.full((S, S), 9.0, np.float32)
    who2 = np.zeros((S, S), np.int32)
    for j in range(n):
        d = np.where(lab == j, 9.0, np.hypot(wx - p[j, 0], wy - p[j, 1]))
        near = d < second
        who2 = np.where(near, j, who2)
        second = np.where(near, d, second)
    apart = np.hypot(p[lab, 0] - p[who2, 0], p[lab, 1] - p[who2, 1])
    far = gap / np.maximum(apart, 1e-3) * px
    greens = np.stack([rgb(c) for c in ('5f8250', '7f9c62', '46684a', 'a3b582', '6c8f6e', '8fa468', 'bcc79a', '3d5c40')])
    pick = rng.choice(len(greens), n, p=[.18, .18, .13, .14, .13, .11, .07, .06])
    a = greens[pick][lab] * np.exp(rng.normal(0, 0.10, n))[lab][..., None]
    th = rng.uniform(0, math.pi, n)[lab]          # (the way each sheet was swung: its cords and its long bubbles lie along that)
    u = x * np.cos(th) + y * np.sin(th)
    v = -x * np.sin(th) + y * np.cos(th)
    big = soft(S, S, 60, rng)
    cord = np.sin(v * 46 + 2.4 * big + 3.0 * np.sin(u * 3.1 + lab)) * 0.055 + 0.05 * np.sin(v * 118 + big * 5.0)
    a = a * (1.0 + cord + 0.10 * soft(S, S, 180, rng))[..., None]
    seeds = np.zeros((S, S), np.float32)
    for _ in range(900):
        cx, cy = rng.integers(8, S - 8, 2)
        t = th[cy, cx]
        L, W = rng.uniform(3, 13), rng.uniform(1.4, 3.2)
        k = 16
        x0, x1, y0, y1 = max(0, cx - k), min(S, cx + k), max(0, cy - k), min(S, cy + k)
        xx_, yy_ = xx[y0:y1, x0:x1] - cx, -(yy[y0:y1, x0:x1] - cy)
        q = np.hypot((xx_ * math.cos(t) + yy_ * math.sin(t)) / L, (-xx_ * math.sin(t) + yy_ * math.cos(t)) / W)
        seeds[y0:y1, x0:x1] = np.maximum(seeds[y0:y1, x0:x1], np.clip(1.3 - q, 0, 1) * (0.6 + 0.4 * (yy_ > 0)))
    a = a * (1.0 + 0.30 * seeds)[..., None]
    e = np.clip((far - 5.0) / 26.0, 0, 1)
    a = a * (0.55 + 0.45 * e[..., None])
    lead = np.clip(far - 4.6, 0, 1)
    for q in (-0.5, 0.0, 0.5):
        lead = np.minimum(lead, np.clip(np.abs(x - q) * px - 11.0, 0, 1))
    lead = np.minimum(lead, np.clip((0.985 - r) * px, 0, 1))
    a = a * lead[..., None] + rgb('0a0c08') * (1 - lead[..., None])
    a *= np.clip((0.999 - r) * px, 0, 1)[..., None]
    save('gl_moss', smooth(a), 90)
    print('mean', (np.asarray(smooth(a)) / 255.0).mean((0, 1)))


def bullseye():
    """a round light in the way of a peacock's feather: drops of glass one in the other, and round them the barbs in narrow slips of green and bronze"""
    S = 1024
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    px = S / 2.0
    x = ((xx + 0.5) / S - 0.5) * 2
    y = (0.5 - (yy + 0.5) / S) * 2
    r = np.hypot(x, y)
    t = np.arctan2(y, x)
    rng = np.random.default_rng(8)
    drops = [(0.66, -0.02), (0.50, -0.06), (0.35, -0.10), (0.18, -0.13)]
    f = [side((np.hypot(x, y - c) - q) * px) for q, c in drops]
    m = 44
    u = (t / TAU * m) % 1.0
    out = np.hypot(x, y - drops[0][1]) > drops[0][0]
    f.append((np.where(out, np.floor(t / TAU * m), 0), np.where(out, np.minimum(u, 1 - u) * TAU * np.maximum(r, 0.3) / m * px, 1e6)))
    m2 = 11          # (and the broad ring is in eleven pieces)
    u2 = (t / TAU * m2 + 0.25) % 1.0
    in2 = (~out) & (np.hypot(x, y - drops[1][1]) > drops[1][0])
    f.append((np.where(in2, np.floor(t / TAU * m2 + 0.25), 0), np.where(in2, np.minimum(u2, 1 - u2) * TAU * np.maximum(r, 0.3) / m2 * px, 1e6)))
    lab, d, ar = cells(f)
    cnt = np.maximum(ar, 1)
    mr = np.bincount(lab.ravel(), weights=np.hypot(x, y - 0.05).ravel().astype(np.float64)) / cnt
    a = np.zeros((S, S, 3), np.float32)
    sect = np.floor(t / TAU * m).astype(int)
    for sel, c in [(out & (sect % 2 == 0), '3c5422'), (out & (sect % 2 != 0), '7c5a1a'), (in2, 'a8741e'), ((~out) & ~in2 & (np.hypot(x, y - drops[2][1]) > drops[2][0]), '0d6a62'), ((np.hypot(x, y - drops[2][1]) <= drops[2][0]), '123a8a'), ((np.hypot(x, y - drops[3][1]) <= drops[3][0]), '1c0f40')]:
        a[sel] = rgb(c)
    tone = np.exp(rng.normal(0, 0.13, len(ar)))
    a = a * tone[lab][..., None] * (1.0 + 0.07 * np.sin(r * 120) + 0.09 * soft(S, S, 24, rng))[..., None]
    e = np.clip((d - 3) / 14.0, 0, 1)
    a = a * (0.6 + 0.4 * e[..., None]) * np.clip(d - 3.2, 0, 1)[..., None]
    a *= np.clip((0.985 - r) * px, 0, 1)[..., None]
    save('gl_peye', smooth(a), 90)


# ---------------------------------------------------------------- scrollwork: a stem that divides
def scroll(name, w, h, ground, gold, dark, leafc, seed, bloom, S=512, turns=1.32):
    """a panel w by h: a stem from which others spring to either side, each rolls up on itself, and from its back others spring that roll the other way,
    until there is no ground left to fill; blossoms where they end"""
    F = 4
    s = S * F / w
    W, H = int(w * s), int(h * s)
    im = Image.new('RGB', (W, H), ground)
    dr = ImageDraw.Draw(im)
    rng = np.random.default_rng(seed)
    fr = 0.075 * w

    def P(x, y):
        return (W / 2 + x * s, H - y * s)

    def disc(x, y, R, c):
        q = P(x, y)
        e = R * s
        dr.ellipse([q[0] - e, q[1] - e, q[0] + e, q[1] + e], fill=c)

    def stroke(pts, w0, w1, c):
        n = len(pts)
        for i in range(n - 1):
            ww = w0 + (w1 - w0) * i / n
            a, b = P(*pts[i]), P(*pts[i + 1])
            dr.line([a, b], fill=c, width=max(1, int(ww * s)))
            disc(pts[i + 1][0], pts[i + 1][1], ww / 2, c)

    def leaf(x, y, a, L, c, vein=None):
        up, lo, mid = [], [], []
        for i in range(13):
            t = i / 12.0
            b = 0.25 * math.sin(math.pi * t ** 0.7) * (1 - 0.15 * t)
            bend = 0.42 * t * t
            up.append((t, bend + b))
            lo.append((t, bend - b * 0.6))
            mid.append((t, bend))
        def at(q):
            X, Y = q[0] * L, q[1] * L
            return (x + X * math.cos(a) - Y * math.sin(a), y + X * math.sin(a) + Y * math.cos(a))
        dr.polygon([P(*at(q)) for q in up + lo[::-1]], fill=c)
        if vein:
            stroke([at(q) for q in mid[:10]], L * 0.045, L * 0.02, vein)

    def flower(x, y, R, a0):
        for j in range(9):
            a = a0 + TAU * j / 9
            disc(x + R * 0.64 * math.cos(a), y + R * 0.64 * math.sin(a), R * 0.37, dark)
        for j in range(9):
            a = a0 + TAU * j / 9
            disc(x + R * 0.64 * math.cos(a), y + R * 0.64 * math.sin(a), R * 0.31, bloom[0])
        disc(x, y, R * 0.60, dark)
        disc(x, y, R * 0.53, bloom[1])
        for j in range(6):
            a = a0 + TAU * j / 6
            disc(x + R * 0.33 * math.cos(a), y + R * 0.33 * math.sin(a), R * 0.10, gold)
        disc(x, y, R * 0.20, gold)

    jobs = []

    def tendril(x, y, a, R, hand, depth, ww):
        n = 90
        ds = R * TAU * turns * 0.56 / n
        pts = [(x, y)]
        kids = []
        for i in range(n):
            t = i / n
            a += hand * ds / (R * (1.0 - 0.80 * t ** 0.85))
            x += math.cos(a) * ds
            y += math.sin(a) * ds
            pts.append((x, y))
            if depth > 0 and i in (13, 29, 47):
                kids.append((x, y, a - hand * 0.95, R * (0.44 if i == 13 else 0.42 if i == 29 else 0.34), -hand, depth - 1, ww * 0.72))
        jobs.append((depth, pts, R, hand, ww))
        for k in kids:
            tendril(*k)

    # how many pairs a panel takes
    R = (w * 0.5 - fr) * 0.52
    n = max(1, int((h - 2.2 * fr) / (R * 1.40)))
    dy = (h - 2.0 * fr) / n
    for j in range(n):
        y0 = fr + dy * (j + 0.34)
        for g in (-1, 1):
            tendril(0.0, y0, math.pi / 2 - g * 0.75, R * 0.98, -g if False else g * -1, 2, 0.0145 * w)
    jobs.sort(key=lambda q: q[0])
    for depth, pts, R_, hand, ww in jobs:
        c = [leafc, leafc, gold][depth]
        for i in range(6, 84, 6 if depth else 9):
            p, q = pts[i], pts[i + 1]
            a = math.atan2(q[1] - p[1], q[0] - p[0])
            o = 1 if (i // 6) % 2 else -1
            leaf(p[0], p[1], a + o * 0.8, R_ * (0.40 - 0.0024 * i), [leafc, leafc, gold][depth] if (i // 6) % 3 else gold, dark if depth == 2 else None)
        stroke(pts, ww * 1.5, ww * 0.9, ground)          # (one goes under the other)
        stroke(pts, ww, ww * 0.42, c)
    for depth, pts, R_, hand, ww in jobs:
        flower(pts[-1][0], pts[-1][1], R_ * [0.26, 0.28, 0.27][depth], 0.2 * depth)
    stroke([(0, fr), (0, h - fr * 1.4)], 0.016 * w, 0.009 * w, gold)
    for j in range(n):
        y0 = fr + dy * (j + 1) - dy * 0.02
        for g in (-1, 1):
            leaf(0, y0 - dy * 0.10, math.pi / 2 - g * 0.55, R * 0.62, gold, dark)
        flower(0, y0, R * 0.20, 0.0)
    # its frame: lines, and between them a run of small lozenges
    m = Image.new('L', (W, H), 255)
    ImageDraw.Draw(m).rectangle([fr * s, fr * s, W - fr * s, H - fr * s], fill=0)
    im.paste(Image.new('RGB', (W, H), dark), (0, 0), m)
    dr = ImageDraw.Draw(im)
    for d, ww in [(0.10, 0.085), (0.30, 0.035), (0.86, 0.035), (0.98, 0.075)]:
        q = d * fr * s
        dr.rectangle([q, q, W - q, H - q], outline=gold, width=max(1, int(ww * fr * s)))
    for (L, vert) in [(w, 0), (h, 1)]:
        k = max(2, int(round((L - fr) / (fr * 0.62))))
        for i in range(k + 1):
            u = fr * 0.5 + (L - fr) * i / k
            for e in (fr * 0.58, (h if not vert else w) - fr * 0.58):
                X, Y = (u - w / 2, e) if not vert else (e - w / 2, u)
                q = P(X, Y)
                z = fr * (0.19 if i % 2 == 0 else 0.11) * s
                dr.polygon([(q[0] - z, q[1]), (q[0], q[1] - z * 1.2), (q[0] + z, q[1]), (q[0], q[1] + z * 1.2)], fill=leafc if i % 2 == 0 else bloom[1])
    im = im.resize((W // F, H // F), Image.LANCZOS)
    a = np.asarray(im).astype(np.float32)
    nz = soft(a.shape[0], a.shape[1], 90, rng) * 0.06 + soft(a.shape[0], a.shape[1], 7, rng, 2) * 0.05          # (the hand, and the years)
    save(name, a * (1 + nz[..., None]), 91)


def globe():
    """the giant as the princes have it over their beds (cd_harem_princes.gd): engraved, tinted by hand, printed on twelve gores and pasted on a ball"""
    H, W = 1024, 2048
    rng = np.random.default_rng(97)

    def turb(p, ax, lo=0.0, seed=0):      # a noise that closes on itself round the ball: long along it, short across
        r = np.random.default_rng(970 + seed)
        n = np.fft.rfft2(r.standard_normal((H * 2, W)))
        ky = np.fft.fftfreq(H * 2)[:, None] * H * 2
        kx = np.fft.rfftfreq(W)[None, :] * W
        k = np.sqrt((kx * ax) ** 2 + ky ** 2)
        k[0, 0] = 1
        a = np.fft.irfft2(n * k ** (-p) * (k > lo), (H * 2, W))[:H]
        return (a / a.std()).astype(np.float32)

    phi = (0.5 - (np.arange(H) + 0.5) / H)[:, None] * 180.0            # degrees
    lam = ((np.arange(W) + 0.5) / W * 360.0)[None, :]
    gore = np.floor(lam / 30.0).astype(int) % 12
    slip = rng.uniform(-0.45, 0.45, 12)[gore]                          # (no two were pasted quite level)
    f_ = phi + slip
    calm = np.clip(1 - (np.abs(f_) / 90.0) ** 4, 0.2, 1)
    f_ = f_ + (1.7 * turb(2.0, 3.2, 3, 1) + 0.55 * turb(1.7, 1.8, 14, 2)) * calm
    edges = np.array([-90, -71, -62, -50, -44, -33, -25, -14, -9, -2, 5, 9, 19, 27, 32, 45, 52, 66, 74, 90], float)
    tone = np.array([.78, .52, .30, .62, .18, .70, .34, .92, .55, .98, .86, .48, .72, .20, .60, .36, .66, .44, .80])
    t = np.full(f_.shape, tone[0], np.float32)
    for e, a, b in zip(edges[1:-1], tone[:-1], tone[1:]):
        t += (b - a) / (1 + np.exp(-(f_ - e) / 0.55))
    t = np.clip(t + 0.055 * turb(1.5, 4.5, 6, 3) + 0.03 * turb(1.2, 1.0, 40, 4), 0, 1)
    pal = np.array([[60, 78, 96], [96, 116, 131], [146, 160, 166], [190, 184, 164], [222, 209, 180], [236, 226, 203]], float)
    x = t * (len(pal) - 1)
    i = np.clip(x.astype(int), 0, len(pal) - 2)
    c = pal[i] + (pal[i + 1] - pal[i]) * (x - i)[..., None]
    gy, gx = np.gradient(t)
    c *= (1 - np.clip(np.hypot(gx, gy) * 5.5, 0, 0.22))[..., None]      # (the wash has dried darker at its edge)
    ink = np.array([44, 38, 34], float)
    ln = 0.5 + 0.5 * np.cos(2 * np.pi * f_ / 1.55)
    ln = np.clip((ln - 0.80) / 0.16, 0, 1) * np.clip(0.62 - 0.52 * t, 0.06, 0.6)
    ln = np.maximum(ln, np.clip((0.5 + 0.5 * np.cos(2 * np.pi * (f_ + 0.35 * lam) / 1.75) - 0.86) / 0.12, 0, 1) * np.clip(0.34 - t, 0, 1) * 1.2)
    raw = phi + slip
    for a in (-60.0, -30.0, 30.0, 60.0):
        ln = np.maximum(ln, 0.55 * np.clip(1.1 - np.abs(raw - a) / 0.10, 0, 1))
    m = np.abs((lam + 15.0) % 30.0 - 15.0) * np.cos(np.radians(phi))      # its seams
    ln = np.maximum(ln, 0.75 * np.clip(1.25 - m / 0.13, 0, 1))
    c = c * (1 - ln[..., None]) + ink * ln[..., None]
    band = np.abs(raw) < 1.15                                          # the equator, in degrees
    sc = ((np.floor(lam / 2.5).astype(int) % 2) == 0) & (np.abs(raw) < 0.55)
    c = np.where(band[..., None], np.array([226, 212, 180.0]), c)
    c = np.where(sc[..., None], ink * 1.2, c)
    for e in (0.62, 1.12):
        c = np.where((np.abs(np.abs(raw) - e) < 0.10)[..., None], ink * 1.1, c)
    c *= (1 + rng.uniform(-0.035, 0.035, 12)[gore])[..., None]
    old = 0.045 * turb(1.8, 1.0, 1, 5) + 0.03 * turb(0.7, 1.0, 60, 6)
    c = c * (1 + old)[..., None] * np.array([1.0, 0.965, 0.885])          # varnish
    fox = np.clip(turb(1.3, 1.0, 25, 7) - 2.3, 0, 1)
    c *= (1 - 0.35 * fox)[..., None]
    save('pi_giant', c, 92)


def lantern():
    """what the lantern on the temple's wheel is pierced with: the whole Song in seven rows, and over them holes for stars. A panorama, 360 by 180 degrees; white is a hole"""
    import json
    W, H = 4096, 2048
    d = json.load(open(os.path.join(OUT, '..', 'song.json'), encoding='utf-8'))['lines']
    sheet = Image.open(os.path.join(OUT, '..', 'song.png')).convert('L')
    sw, sh = sheet.size
    out = Image.new('L', (W, H), 0)
    ids = list(d)
    at = [27.4, 19.0, 10.6, 2.2, -6.2, -14.6, -23.0]       # (one begins at the top)
    high = 5.7                                             # degrees
    hp = high / 180.0 * H
    room = [W * np.cos(np.radians(e)) / hp for e in at]    # how many letter-heights go round
    run = np.concatenate([[0.0], np.cumsum([d[i]['long'] for i in ids])])
    best = {(0, 0): (0.0, [])}                             # where to break it, so that all rows are as full as each other
    for r in range(len(at)):
        for (q, a0), (cost, cut) in list(best.items()):
            if q != r:
                continue
            for a1 in range(a0 + 3, len(ids) + 1):
                g = (room[r] - (run[a1] - run[a0])) / (a1 - a0)
                c = cost + (g - 0.9) ** 2 * (30.0 if g < 0.35 else 1.0)
                if (r + 1, a1) not in best or best[(r + 1, a1)][0] > c:
                    best[(r + 1, a1)] = (c, cut + [a1])
    cuts = [0] + best[(len(at), len(ids))][1]
    for r, e in enumerate(at):
        row = ids[cuts[r]:cuts[r + 1]]
        used = run[cuts[r + 1]] - run[cuts[r]]
        sx = W / room[r]                                   # px of width to a letter's height, stretched as the row lies higher
        k = min(1.0, (room[r] - 0.35 * len(row)) / used)   # (a full row is set a little closer)
        gap = (room[r] - used * k) / len(row)
        x = r * 611.0
        y = int(round((90.0 - e - high * 0.5) / 180.0 * H))
        for i in row:
            c = d[i]
            crop = sheet.crop((int(c['x'] * sw), int(c['y'] * sh), int((c['x'] + c['w']) * sw), int((c['y'] + c['h']) * sh)))
            w = int(round(c['long'] * k * sx))
            im = crop.resize((w, int(round(hp))), Image.LANCZOS)
            for q in (0, -W):
                out.paste(im, (int(round(x)) % W + q, y))
            x += (c['long'] * k + gap) * sx
        print(round(e, 1), len(row), 'close %.2f' % k, 'gap %.2f' % gap)
    a = np.asarray(out, float) / 255.0
    a = np.clip((a - 0.30) / 0.30, 0, 1)
    rng = np.random.default_rng(108)
    yy, xx = np.mgrid[0:H, 0:W]
    for q in range(420):                                   # the holes: many small, few larger; evenly over the dome
        e = np.degrees(np.arcsin(rng.uniform(np.sin(np.radians(35.5)), np.sin(np.radians(84.0)))))
        r = 0.16 + 0.42 * rng.random() ** 5
        cx, cy = rng.uniform(0, W), (90.0 - e) / 180.0 * H
        ry = r / 180.0 * H
        rx = ry / np.cos(np.radians(e))
        y0, y1 = int(cy - ry - 2), int(cy + ry + 3)
        x0, x1 = int(cx - rx - 2), int(cx + rx + 3)
        ys = np.arange(max(0, y0), min(H, y1))
        xs = np.arange(x0, x1)
        v = np.clip((1.0 - np.hypot((xs[None, :] - cx) / rx, (ys[:, None] - cy) / ry)) * ry + 0.5, 0, 1)
        a[np.ix_(ys, xs % W)] = np.maximum(a[np.ix_(ys, xs % W)], v)
    save('pi_lantern', np.repeat((a * 255.0)[..., None], 3, axis=2), 88)


def peak():
    """the mountain one of the monks fell off, in ink, by himself. He has marked the place"""
    W, H = 1160, 800
    rng = np.random.default_rng(6)
    paper = np.array([214, 203, 180.0]) * (1 + 0.03 * soft(H, W, 160, rng)[..., None] + 0.05 * (rng.random((H, W, 1)) - 0.5))
    ink = np.array([38, 34, 32.0])
    c = paper.copy()
    yy = np.arange(H)[:, None] * 1.0

    def ridge(base, amp, seed, peak_=None):
        g = np.random.default_rng(seed)
        y = np.zeros(W)
        n, s = 5, 1.0
        x = np.linspace(0, 1, W)
        for o in range(7):
            p = g.uniform(-1, 1, n + 2)
            y += s * np.interp(x * n, np.arange(n + 2), p)
            n, s = n * 2 + 1, s * 0.50
        y = base - amp * y
        if peak_:
            px, ph, pw = peak_
            t = np.clip(1 - np.abs(x - px) / pw, 0, 1)
            y -= ph * (0.65 * t + 0.35 * t ** 3)
        return y
    for j, (base, amp, seed, pk, tone, fade) in enumerate([(430, 34, 61, None, 0.20, 90), (520, 30, 62, (0.58, 330, 0.36), 0.46, 210), (610, 38, 63, None, 0.30, 120), (690, 30, 64, (0.12, 120, 0.3), 0.62, 90)]):
        y = ridge(base, amp, seed, pk)[None, :]
        d = yy - y
        inside = np.clip(d + 0.5, 0, 1)
        c = c * (1 - inside[..., None]) + paper * inside[..., None] * 1.0      # (each lies before the last, in mist)
        wash = inside * tone * np.exp(-np.clip(d, 0, None) / fade)
        dry = np.clip(0.80 - 0.45 * soft(H, W, 26, np.random.default_rng(seed + 9)), 0, 1)
        shade = np.ones((H, W))
        if pk and pk[1] > 200:                             # (the great one has a lit side: a spur runs down from the top, wandering)
            g2 = np.random.default_rng(seed + 29)
            wand = np.cumsum(g2.normal(0, 1.5, H)) + 26 * np.sin(np.arange(H) / 47.0)
            top = base - pk[1]
            spur = pk[0] * W + (np.arange(H) - top) * 0.16 + (wand - wand[int(top)])
            shade = 0.16 + 1.10 / (1.0 + np.exp(-(np.arange(W)[None, :] - spur[:, None] + 26 * soft(H, W, 30, np.random.default_rng(seed + 39))) / 9.0))
        streak = 0.85 + 0.40 * soft(H, W, 11, np.random.default_rng(seed + 19))
        wash = np.clip(wash * dry * shade * streak * 1.35, 0, 1)
        line = np.clip(1.5 - np.abs(d) / 1.1, 0, 1) * (0.55 + 0.45 * tone) * np.clip(0.4 + dry * 0.7, 0, 1)
        a = np.maximum(wash, line)[..., None]
        c = c * (1 - a) + ink * a
    # the place: a small red cross-hatch, not a letter: three strokes
    y = ridge(520, 30, 62, (0.58, 330, 0.36))
    px = 742
    py = y[px] + 46
    for q in range(3):
        d = np.hypot((np.arange(W)[None, :] - px - 7 * (q - 1)) / 1.0, np.clip(np.abs(yy - py) - 9, 0, None))
        a = np.clip(2.0 - d, 0, 1)[..., None] * 0.85
        c = c * (1 - a) + np.array([134, 30, 22.0]) * a
    save('pi_peak', c, 90)


# ---------------------------------------------------------------- hands on a wall
def hands():
    """thirty-two hands as somebody laid them on a wall and blew colour round them: not a picture but a distance (128 is the edge of the hand, 0.8 mm a step, more is
    outside), so that shaders/cd_hands.gdshader can blow the colour itself. The last two are used once each: one has six fingers, one is the Sultan's"""
    CW, CH, PX = 192, 256, 800.0
    sheet = np.zeros((CH * 4, CW * 8), np.float32)
    yy, xx = np.mgrid[0:CH, 0:CW].astype(np.float32)
    X = (xx - CW / 2 + 0.5) / PX
    Y = (CH - 34 - yy) / PX                     # (0 at the wrist)

    def cone(ax, ay, bx, by, ra, rb):
        ux, uy = bx - ax, by - ay
        t = np.clip(((X - ax) * ux + (Y - ay) * uy) / (ux * ux + uy * uy), 0, 1)
        return np.hypot(X - ax - t * ux, Y - ay - t * uy) - (ra + (rb - ra) * t)

    def join(a, b, k):
        h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
        return b + (a - b) * h - k * h * (1 - h)
    for n in range(32):
        g = np.random.default_rng(900 + n)
        s = [0.86, 0.94, 1.0, 1.05][n % 4] * g.uniform(0.96, 1.04) * (0.72 if n % 11 == 5 else 1.0)
        fat = 1.0 + 0.10 * g.uniform(-1, 1)
        if n == 31:
            s, fat = 1.10, 1.42
        spread = g.uniform(0.75, 1.35)
        d = cone(0.0, 0.020 * s, 0.0, 0.066 * s, 0.027 * s * fat, 0.036 * s * fat)                       # the palm: heel, ball, the row of knuckles
        d = join(d, cone(-0.026 * s, 0.076 * s, 0.027 * s, 0.070 * s, 0.015 * s * fat, 0.013 * s * fat), 0.010)
        d = join(d, cone(0.004 * s, 0.004 * s, 0.002 * s, -0.060, 0.026 * s * fat, 0.027 * s * fat), 0.008)      # wrist and a hand's breadth of the arm
        lens = [(-0.0285, 0.073, 0.072, 0.115), (-0.0095, 0.081, 0.081, 0.022), (0.0100, 0.078, 0.074, -0.075), (0.0275, 0.069, 0.057, -0.20)]
        if n == 30:
            lens = [(-0.0320, 0.070, 0.066, 0.17), (-0.0155, 0.079, 0.078, 0.075), (0.0000, 0.082, 0.081, 0.0), (0.0150, 0.078, 0.072, -0.085), (0.0300, 0.068, 0.055, -0.20)]
        for j, (x, y, L, a) in enumerate(lens):
            a = -(a * spread + g.uniform(-0.035, 0.035))
            L = L * s * g.uniform(0.96, 1.04)
            if (n, j) in ((7, 2), (19, 3), (26, 3)):                        # (some had lost a joint, never the first two: with those gone it is a sign)
                L *= 0.55
            r0, r1 = 0.0098 * s * fat, 0.0074 * s * fat
            if j == len(lens) - 1:
                r0, r1 = r0 * 0.88, r1 * 0.86
            bx, by = x * s + math.sin(a) * L * 0.5, y * s + math.cos(a) * L * 0.5
            a2 = a + g.uniform(-0.04, 0.04)
            d = join(d, np.minimum(cone(x * s, y * s, bx, by, r0, r0 * 0.94), cone(bx, by, bx + math.sin(a2) * L * 0.5, by + math.cos(a2) * L * 0.5, r0 * 0.94, r1)), 0.0045)
        a = -(0.86 + 0.22 * g.uniform(-1, 1)) * (0.8 + 0.2 * spread)                                       # the thumb, from low on the side
        x, y = -0.024 * s * fat, 0.030 * s
        bx, by = x + math.sin(a) * 0.036 * s, y + math.cos(a) * 0.036 * s
        a2 = a + 0.30
        d = join(d, np.minimum(cone(x, y, bx, by, 0.0135 * s * fat, 0.0112 * s * fat), cone(bx, by, bx + math.sin(a2) * 0.031 * s, by + math.cos(a2) * 0.031 * s, 0.0112 * s * fat, 0.0086 * s * fat)), 0.010)
        d = d + 0.0007 * soft(CH, CW, 14, g)
        if n % 2:
            d = d[:, ::-1]
        r, c = divmod(n, 8)
        sheet[r * CH:(r + 1) * CH, c * CW:(c + 1) * CW] = d
    im = Image.fromarray(np.clip(128 + sheet / 0.0008, 0, 255).astype(np.uint8), 'L')
    p = os.path.join(OUT, 'sg_hands.png')
    im.save(p, optimize=True)
    print('sg_hands', im.size, os.path.getsize(p) // 1024, 'KB')


# ---------------------------------------------------------------- an earlier Sultan's paper money
def notes():
    """a sheet of paper money, eight notes by four, each .15 m by .30 and upright, pasted up edge over edge, a course to each of the four issues: each printed twice, in two inks,
    on a paper dyed beforehand, and nothing on it a hand could draw again: curves laid through curves. A tile: 1.2 m by 1.2 m"""
    import json
    S = 3                                                  # (drawn three times as large)
    NW, NH = 256, 512
    d = json.load(open(os.path.join(OUT, '..', 'song.json'), encoding='utf-8'))['lines']
    sheet = Image.open(os.path.join(OUT, '..', 'song.png')).convert('L')
    sw, sh = sheet.size

    def text(id_, high):                                   # one line of the Song, as a mask
        c = d[id_]
        crop = sheet.crop((int(c['x'] * sw), int(c['y'] * sh), int((c['x'] + c['w']) * sw), int((c['y'] + c['h']) * sh)))
        im = np.asarray(crop.resize((max(8, int(c['long'] * high)), int(high)), Image.LANCZOS), float) / 255.0
        return np.clip((im - 0.30) / 0.35, 0, 1)

    def master(kind, n):
        """five plates of one note: the lines of its wheel, the lines of its ground, the words, and two flat ones laid under them"""
        w, h = NW * S, NH * S
        im, im2 = Image.new('L', (w, h), 0), Image.new('L', (w, h), 0)
        g, g2 = ImageDraw.Draw(im), ImageDraw.Draw(im2)

        def curve(p, v=150, wd=3, on=None):
            (on or g).line([tuple(q) for q in p], fill=min(255, int(v * 1.6)), width=wd)
        t = np.linspace(0, 1, 700)
        for (x0, y0, x1, y1) in ((20, 34, w - 20, 34), (20, h - 34, w - 20, h - 34)):              # the border: ten waves through each other
            for k in range(10):
                ph = TAU * k / 10
                y = y0 + 19 * np.sin(TAU * t * 11 + ph) * (0.72 + 0.28 * np.sin(TAU * t * 22 + ph * 2))
                curve(np.stack([x0 + (x1 - x0) * t, y], 1), 130, 2, g2)
        for x0 in (34, w - 34):
            for k in range(10):
                ph = TAU * k / 10
                x = x0 + 19 * np.sin(TAU * t * 23 + ph) * (0.72 + 0.28 * np.sin(TAU * t * 46 + ph * 2))
                curve(np.stack([x, 20 + (h - 40) * t], 1), 130, 2, g2)
        for q in (62, 67, 74):
            g2.rectangle((q, q, w - q, h - q), outline=255 if q != 67 else 150, width=3)
        a = np.linspace(0, TAU, 1500)

        def rose_(cx, cy, r0, r1, n, m, lines, v=135, sq=1.0):
            for k in range(lines):
                ph = TAU * k / lines
                r = (r0 + r1) * 0.5 + (r1 - r0) * 0.5 * np.sin(n * a + ph) * (0.80 + 0.20 * np.cos(m * a - ph))
                curve(np.stack([cx + r * np.cos(a), cy + r * np.sin(a) * sq], 1), v)
        cx, big = w * 0.5, w * 0.335
        cy = h * (0.255, 0.5, 0.715)[kind]                                                         # the wheel: above, in the middle, below
        rose_(cx, cy, big * 0.60, big, 24, 8, 14)
        rose_(cx, cy, big * 0.62, big * 0.80, 40, 12, 8, 110)
        rose_(cx, cy, big * 0.10, big * 0.30, 9, 3, 7, 120)
        for q in (0.585, 0.565, 1.02):
            g.ellipse((cx - big * q, cy - big * q, cx + big * q, cy + big * q), outline=255, width=4)
        if kind == 1:
            for s in (-1, 1):
                rose_(cx, cy + s * h * 0.29, big * 0.30, big * 0.62, 16, 4, 10)
        a_ = np.asarray(im, float) / 255.0
        b_ = np.asarray(im2, float) / 255.0
        w_ = np.zeros((h, w))
        yy, xx = np.mgrid[0:h, 0:w]
        # a ground of lines as fine as they could be cut, thicker where it is darker: the mountain, and the sky over it
        fx, fy = (xx - w * 0.5) / w * 0.72, (yy - h * (0.60, 0.5, 0.30)[kind]) / (h * 0.42)
        hill = 0.30 - 0.56 * np.exp(-((fx - 0.07) / 0.13) ** 2) - 0.22 * np.exp(-((fx + 0.18) / 0.09) ** 2) - 0.05 * np.sin(fx * 31.0) - 0.03 * np.sin(fx * 67.0 + 1.0)
        under = np.clip((fy - hill) * 26.0, 0, 1)
        tone = 0.13 + under * (0.36 + 0.20 * np.sin(fx * 40.0 + fy * 21.0)) * np.exp(-np.clip(fy - hill, 0, 1) * 2.4)
        phase = yy + 5.0 * np.sin(xx / 61.0) + 18.0 * under * np.sin(xx / 83.0 + yy / 57.0)
        ln = np.clip((tone * 6.0 - np.abs((phase % 6.0) - 3.0)) * 0.9 + 0.3, 0, 1)
        inside = (np.minimum(np.minimum(xx, w - xx), np.minimum(yy, h - yy)) > 76).astype(float)
        away = np.clip((np.hypot(xx - cx, yy - cy) - big * 1.05) / 6.0, 0, 1)
        if kind == 1:
            for s in (-1, 1):
                away *= np.clip((np.hypot(xx - cx, yy - cy - s * h * 0.29) - big * 0.66) / 6.0, 0, 1)
        b_ = np.maximum(b_, ln * inside * away * 0.80)
        # the flat plates: the ring of the wheel (scalloped), its heart; the mountain and the frame
        th = np.arctan2(yy - cy, xx - cx)
        R = np.hypot(xx - cx, yy - cy) / big

        def step(v, wide=0.008):
            return np.clip(v / wide + 0.5, 0, 1)
        ring = step(0.985 - 0.045 * np.abs(np.sin(12 * th)) - R) * step(R - 0.62)
        petals = 0.5 + 0.5 * np.cos(24 * th + 9.0 * (R - 0.8))
        ring *= 0.60 + 0.40 * step(petals - 0.5, 0.3)
        heart = step(0.545 + 0.018 * np.cos(9 * th) - R) * step(R - 0.31)
        heart = np.maximum(heart, step(0.085 - R))
        if kind == 1:
            for s in (-1, 1):
                R2, t2 = np.hypot(xx - cx, yy - cy - s * h * 0.29) / big, np.arctan2(yy - cy - s * h * 0.29, xx - cx)
                ring = np.maximum(ring, step(0.605 - 0.03 * np.abs(np.sin(8 * t2)) - R2) * step(R2 - 0.33) * 0.9)
                heart = np.maximum(heart, step(0.285 - R2))
        rim = (np.minimum(np.minimum(xx, w - xx), np.minimum(yy, h - yy)) < 58).astype(float) * (np.minimum(np.minimum(xx, w - xx), np.minimum(yy, h - yy)) > 12)
        flat = np.maximum(rim * 0.72, under * inside * away * np.exp(-np.clip(fy - hill, 0, 1) * 1.1) * 0.70)

        def lay(m, x, y, v=1.0, clear=0.0):
            hh, ww = m.shape
            x, y = int(x), int(y)
            ww = min(ww, w - x)
            if clear > 0:                                      # (the words stand in a clearing of all the other plates)
                blur = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9)), float)[:, :ww] / 255.0
                for pl in (a_, b_, ring, heart, flat):
                    pl[y:y + hh, x:x + ww] *= 1 - np.clip(blur * clear, 0, 1)
            w_[y:y + hh, x:x + ww] = np.maximum(w_[y:y + hh, x:x + ww], m[:, :ww] * v)
        for id_, hi, at in ((('decree', 60, 0.445), ('sea', 40, 0.795), ('caves', 40, 0.845)), (('decree', 58, 0.345), ('xanadu', 44, 0.655)),
                            (('paradise', 50, 0.105), ('xanadu', 42, 0.480), ('circle', 38, 0.905)))[kind]:
            m = text(id_, hi)
            lay(m, (w - m.shape[1]) * 0.5, h * at, 0.95, 2.4)
        # how much it is: rings, as many as it is worth
        for j in range(n):
            x, y = w * 0.5 + 34 * (j - (n - 1) * 0.5), h * (0.925, 0.075, 0.455)[kind]
            q = np.hypot(xx - x, yy - y)
            w_ = np.maximum(w_, np.clip(4.2 - np.abs(q - 10.0), 0, 1))
            for pl in (a_, b_, ring, heart, flat):
                pl *= 1 - np.clip(2.4 - q / 10.0, 0, 1)
        return a_, b_, w_, ring, heart, flat

    # the four issues, as they came out: what they show, how many rings; the paper, the wheel's ink, the ground's ink, the ring's flat ink, the heart's, the words'
    ISSUES = [(0, 3, (164, 182, 194), (30, 40, 92), (44, 82, 122), (52, 78, 136), (206, 158, 82), (18, 24, 50)),
              (2, 5, (186, 96, 76), (32, 38, 50), (108, 30, 34), (40, 72, 78), (222, 172, 98), (40, 12, 16)),
              (1, 7, (172, 148, 184), (58, 26, 82), (94, 58, 124), (98, 56, 128), (226, 184, 100), (36, 16, 54)),
              (0, 9, (226, 170, 156), (18, 84, 82), (156, 52, 74), (56, 130, 120), (226, 182, 104), (58, 16, 34))]
    masters = [master(q[0], q[1]) for q in ISSUES]
    rng = np.random.default_rng(1741)
    W, H = NW * 8, NH * 4
    c = np.ones((H, W, 3)) * np.array([92, 84, 71.0])
    order = [(r, q) for r in range(4) for q in range(8)]
    rng.shuffle(order)
    for r, q in order:                                     # each laid over its neighbours by a finger's breadth
        k = ISSUES[r][0]
        paper, ink1, ink2, fl1, fl2, ink3 = [np.array(t, float) for t in ISSUES[r][2:]]
        ow, oh = NW + 10, NH + 12
        turn = rng.normal(0, 0.50) + (180 if rng.random() < 0.05 else 0)
        pad = 16
        plates = []
        for m, slip in zip(masters[r], (0, 1, 0, 1, 1, 2)):                             # (no plate ever came down twice in the same place)
            big = Image.new('L', (ow + pad * 2, oh + pad * 2), 0)
            big.paste(Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).resize((ow, oh), Image.LANCZOS), (pad + int(round(rng.normal(0, 0.5 * slip))), pad + int(round(rng.normal(0, 0.5 * slip)))))
            plates.append(np.asarray(big.rotate(turn, Image.BICUBIC), float) / 255.0)
        al = Image.new('L', big.size, 0)
        ImageDraw.Draw(al).rectangle((pad, pad, pad + ow - 1, pad + oh - 1), fill=255)
        al = al.rotate(turn, Image.BICUBIC)
        o = np.asarray(al, float) / 255.0
        hh, ww = o.shape
        g = np.random.default_rng(2000 + r * 8 + q)
        age = g.uniform(0.86, 1.05)
        st = soft(hh, ww, 90, g) * 0.10 + soft(hh, ww, 16, g) * 0.035
        pc = paper * age * (1 + st)[..., None] * (1.0 + np.array([0.02, 0.0, -0.05]) * g.uniform(-1, 2.2))
        edge = np.clip(1 - np.asarray(al.filter(ImageFilter.GaussianBlur(7)), float) / 255.0, 0, 1)
        pc = pc * (1 - np.array([0.20, 0.25, 0.33]) * edge[..., None])                     # (browner towards their edges)
        if g.random() < 0.6:                                                               # it was folded once
            fx = int(hh * g.uniform(0.40, 0.60))
            pc[fx:fx + 1] *= 0.86
            pc[fx + 1:fx + 2] *= 1.05
        fade = g.uniform(0.70, 1.0) * np.clip(0.95 + 0.30 * soft(hh, ww, 60, g), 0, 1.05)
        lines, ground, words, ring, heart, flat = plates
        for m, ink, much in ((flat, ink2, 0.72), (ring, fl1, 0.86), (heart, fl2, 0.86), (ground, ink2, 0.85), (lines, ink1, 0.92), (words, ink3, 1.0)):
            k_ = np.clip(m * fade * much, 0, 1)[..., None]
            pc = pc * (1 - k_) + ink * k_ * (1 + 0.6 * st)[..., None]
        sx, sy = ww * 0.70, hh * (0.62, 0.72, 0.40)[k]                                # the seal: red, one corner of it dry
        yy, xx = np.mgrid[0:hh, 0:ww]
        u, v = (xx - sx) / 19.0, (yy - sy) / 19.0
        box = np.clip((1 - np.maximum(np.abs(u), np.abs(v))) * 19, 0, 1)
        rr, th = np.hypot(u, v), np.arctan2(v, u)                                          # (a frame, a ring, and in it a flower of five leaves: nobody's letter)
        cutm = ((np.abs(np.maximum(np.abs(u), np.abs(v)) - 0.80) < 0.05) | (np.abs(rr - 0.60) < 0.05) | (np.abs(rr - 0.34 * (0.72 + 0.28 * np.cos(5 * th))) < 0.05)).astype(float)
        se = (box * (1 - cutm) * np.clip(0.75 + 0.9 * soft(hh, ww, 9, g), 0, 1) * 0.86)[..., None]
        pc = pc * (1 - se) + np.array([158, 34, 24.0]) * se
        x0 = q * NW - pad - 5 + int(round(rng.normal(0, 2.4)))
        y0 = r * NH - pad - 6 + int(round(rng.normal(0, 4.5)))
        sha = np.asarray(al.filter(ImageFilter.GaussianBlur(3)), float) / 255.0
        ys = (np.arange(hh) + y0) % H
        xs = (np.arange(ww) + x0) % W
        ys2 = (ys + 2) % H
        c[np.ix_(ys2, xs)] *= 1 - 0.34 * (sha * (1 - o))[..., None]                        # (its shadow on those under it)
        cur = c[np.ix_(ys, xs)]
        c[np.ix_(ys, xs)] = cur * (1 - o[..., None]) + pc * o[..., None]
    save('pi_notes', c, 86)


def pasted():
    """window panes with paper money pasted over them, as the day comes through: where two lie over one another it is darker, and where three do it is a deep colour"""
    src = np.asarray(Image.open(os.path.join(OUT, 'pi_notes.jpg')).convert('RGB'), float) / 255.0
    W, H = 1024, 1536                                      # 1.2 by 1.8 metres
    per = W / 1.2
    tone = [(0.98, 1.02, 1.10), (1.32, 1.02, 0.94), (1.08, 0.98, 1.10), (1.04, 0.80, 0.84)]
    big = [0.66, 0.84, 1.04, 1.40]
    rng = np.random.default_rng(1742)
    c = np.ones((H, W, 3)) * np.array([1.0, 0.95, 0.84])
    over = np.zeros((H, W))
    nh, nw = src.shape[0] / 4, src.shape[1] / 8
    for coat in range(3):
        gx, gy = (5, 4, 6)[coat], (4, 3, 4)[coat]
        for j in range(gy):
            for i in range(gx):
                k = rng.choice(4, p=[0.30, 0.34, 0.22, 0.14])
                q = rng.integers(8)
                t = src[int(k * nh) + 4:int((k + 1) * nh) - 4, int(q * nw) + 4:int((q + 1) * nw) - 4]
                w, h = int(0.15 * per * big[k] * 1.42), int(0.30 * per * big[k] * 1.42)
                im = Image.fromarray((np.clip(t * np.array(tone[k]), 0, 1) * 255).astype(np.uint8)).resize((w, h), Image.LANCZOS)
                al = Image.new('L', (w, h), 255)
                ImageDraw.Draw(al).rectangle((0, 0, w - 1, h - 1), outline=214, width=3)
                turn = rng.normal(0, 7) + (90 if rng.random() < 0.18 else 0)
                im = im.rotate(turn, Image.BICUBIC, expand=True, fillcolor=(255, 255, 255))
                al = al.rotate(turn, Image.BICUBIC, expand=True)
                a = np.asarray(al, float) / 255.0
                m = np.clip(np.asarray(im, float) / 255.0, 0.02, 1.0) ** 0.86 * 0.90
                x0 = int((i + rng.uniform(0.0, 0.9)) * W / gx) - im.size[0] // 2
                y0 = int((j + rng.uniform(0.0, 0.9)) * H / gy) - im.size[1] // 2
                ix = np.ix_((np.arange(im.size[1]) + y0) % H, (np.arange(im.size[0]) + x0) % W)
                c[ix] *= 1 - a[..., None] * (1 - m)
                over[ix] += a > 0.5
    c *= 1.0 + 0.05 * soft(H, W, 220, rng)[..., None]
    save('gl_notes', np.clip(c, 0, 1) ** 0.92 * 255, 88)


def halves():
    """the slit over the valets' room, 0.34 by 16.4 metres: blue glass on the one side of a bar, yellow on the other, with a lead to every pane"""
    W, H = 128, 2048
    rng = np.random.default_rng(94)
    a = np.zeros((H, W, 3))
    s = soft(H, W, 60, rng)[..., None]
    a[:, :W // 2] = np.array([0.24, 0.45, 0.98])
    a[:, W // 2:] = np.array([1.0, 0.70, 0.20])
    a *= 0.94 + 0.10 * s
    a[:, W // 2 - 4:W // 2 + 4] = 0.0
    a[:, :3] = 0.0
    a[:, -3:] = 0.0
    for j in range(21):
        y = int(j * (H - 4) / 20)
        a[y:y + 4] = 0.0
    save('gl_halves', np.clip(a, 0, 1) * 255, 92)


def fives():
    """the five windows of the antechamber, 1.5 by 2.7 metres each: what they have of the older panes (two of them out of the middle of a rose), and all five side by side, small,
    for the mirrors over them"""
    src = lambda nm: Image.open(os.path.join(OUT, nm + '.jpg')).convert('RGB')
    row = Image.new('RGB', (5 * 160, 288))
    for j, nm in enumerate(('gl_flame', 'gl_river', 'gl_rose_warm', 'gl_rose_cool', 'gl_tree')):
        im = src(nm)
        w, h = im.size
        if 'rose' in nm:
            hh = h / 1.15
            im = im.crop((int(w / 2 - hh * 5 / 18), int(h / 2 - hh / 2), int(w / 2 + hh * 5 / 18), int(h / 2 + hh / 2)))
        im = im.resize((640, 1152), Image.LANCZOS)
        save('gl_five%d' % j, np.asarray(im, np.float32), 90)
        row.paste(im.resize((160, 288), Image.LANCZOS), (160 * j, 0))
    save('gl_fives', np.asarray(row, np.float32), 92)


def thrown():
    """a laundry's wall, 10 m by 5 (it repeats sideways): white lime, and on it the blue that was left in the tub at the end of a week, thrown at it by the bucket. Each throw is a
    thin coat with a dark rim, tongues where it burst, drops flung further, and what ran down; where they lie over one another the blue is deeper"""
    W, H, PX = 2048, 1024, 204.8                              # (points a metre)
    g = np.random.default_rng(190)
    coats = np.zeros((H, W), np.float32)
    S = 2                                                      # (each throw drawn twice as large)
    for n in range(250):
        y0 = 0.25 + 3.75 * g.beta(1.35, 2.3)                    # (where it hits, metres over the floor)
        x0 = g.uniform(0, W / PX)
        r0 = g.uniform(0.13, 0.36) * (1.0 if y0 < 3.2 else 0.75)
        lean = g.uniform(-0.6, 0.6)
        w = r0 * 3.2
        down = min(y0 + 0.02, r0 + g.uniform(0.3, 1.7))
        cw, ch = int(2 * w * PX) * S, int((w + down) * PX) * S
        im = Image.new('L', (cw, ch), 0)
        d = ImageDraw.Draw(im)
        cx, cy, q = cw * 0.5, w * PX * S, PX * S
        a = np.linspace(0, TAU, 260, endpoint=False)
        r = np.ones_like(a) * r0 * 0.72
        for m in range(2, 7):
            r *= 1 + 0.10 * np.sin(m * a + g.uniform(0, TAU)) * g.uniform(0.3, 1)
        for m in range(int(g.integers(7, 16))):                # tongues, most of them upward
            t = -math.pi / 2 + lean + g.normal(0, 1.15)
            dd = np.abs((a - t + math.pi) % TAU - math.pi)
            r += r0 * g.uniform(0.15, 0.95) * np.exp(-(dd / g.uniform(0.035, 0.12)) ** 2)
        pts = [(cx + q * r[i] * math.cos(a[i]) * 1.05, cy + q * r[i] * math.sin(a[i])) for i in range(len(a))]
        d.polygon(pts, fill=255)
        for m in range(int(g.integers(16, 60))):               # drops
            t = -math.pi / 2 + lean + g.normal(0, 0.95)
            e = r0 * g.uniform(1.0, 2.7)
            z = max(1.2, 0.012 * q * g.random() ** 2.5)
            x, y = cx + q * e * math.cos(t), cy + q * e * math.sin(t)
            d.ellipse((x - z, y - z * 1.25, x + z, y + z * 1.25), fill=int(g.uniform(150, 255)))
        for m in range(int(g.integers(4, 13))):                # what ran down
            x = cx + q * r0 * 0.8 * g.uniform(-1, 1)
            y1 = cy + q * r0 * 0.35
            L = q * (down - r0 * 0.35) * g.random() ** 1.7
            z = 0.0042 * q * g.uniform(0.6, 1.5)
            wob = g.uniform(0, 9)
            line = [(x + 1.6 * math.sin(wob + i * 0.7), y1 + L * i / 14) for i in range(15)]
            d.line(line, fill=225, width=max(2, int(z * 1.5)))
            d.ellipse((line[-1][0] - z * 1.2, line[-1][1] - z * 1.7, line[-1][0] + z * 1.2, line[-1][1] + z * 1.7), fill=255)
        im = im.resize((cw // S, ch // S), Image.LANCZOS)
        m0 = np.asarray(im, float) / 255.0
        inner = np.asarray(im.filter(ImageFilter.GaussianBlur(5)), float) / 255.0
        hh, ww = m0.shape
        lay = m0 * (0.62 + 1.25 * np.clip(1 - inner, 0, 1)) * np.clip(0.95 + 0.55 * soft(hh, ww, 26, g), 0.35, 1.6) * g.uniform(0.45, 1.15)
        ox, oy = int((x0 - w) * PX), int((5.0 - y0 - w) * PX)
        ys = np.arange(hh) + oy
        ok = (ys >= 0) & (ys < H)
        coats[np.ix_(ys[ok], (np.arange(ww) + ox) % W)] += lay[ok]
    h = (H - np.arange(H)) / PX
    coats *= 1.35
    coats += (0.5 + 2.1 * np.clip((1.5 - h) / 1.5, 0, 1))[:, None] * np.clip((1.75 - h) / 0.5, 0, 1)[:, None] * np.clip(1 + 0.5 * soft(H, W, 70, g) + 0.2 * soft(H, W, 13, g), 0.3, 1.7)
    white = np.array([0.80, 0.785, 0.735]) * (1 + 0.05 * soft(H, W, 120, g) + 0.03 * soft(H, W, 9, g))[..., None]
    c = white * np.power(np.array([0.475, 0.625, 0.875]), np.clip(coats, 0, 5.4)[..., None])
    c = np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(np.clip(c, 1e-6, 1), 1 / 2.4) - 0.055) * 255
    save('pi_thrown', c, 86)


def calf():
    """a calf's skin on its frame with the day behind it, 1.24 m by 1.72: honey where it is thick along the back and the neck, paler down the flanks, and in it everything the
    animal had run through it: veins from the spine outward, dividing"""
    W, H = 1000, 1387
    g = np.random.default_rng(88)
    yy, xx = np.mgrid[0:H, 0:W]
    x, y = (xx / W - 0.5) * 1.24, (yy / H - 0.5) * 1.72                                     # (metres from its middle; y down)
    slow = soft(H, W, 210, g) * 0.8 + soft(H, W, 70, g) * 0.45 + soft(H, W, 22, g) * 0.2
    spine = np.exp(-((x + 0.012 * np.sin(y * 5.0)) / 0.075) ** 2)
    neck = np.clip((-y - 0.45) / 0.35, 0, 1)
    rump = np.clip((y - 0.42) / 0.35, 0, 1)
    legs = np.clip((np.abs(x) - 0.36) / 0.16, 0, 1)
    thick = 0.30 + 0.42 * spine * (0.7 + 0.3 * np.cos(y * 3.0)) + 0.34 * neck + 0.24 * rump + 0.30 * legs + 0.22 * slow
    ribs = 0.5 + 0.5 * np.sin((y + 0.35 * np.abs(x)) * 62.0 + 0.8 * slow)
    thick += 0.045 * ribs * np.exp(-((np.abs(x) - 0.17) / 0.10) ** 2) * np.exp(-((y + 0.02) / 0.26) ** 2)
    im = Image.new('L', (W * 2, H * 2), 0)
    d = ImageDraw.Draw(im)

    def vein(px, py, a, wd, n):                                                           # one that wanders, and divides
        pts = [(px, py)]
        for i in range(n):
            a += g.normal(0, 0.16)
            px += np.cos(a) * 13
            py += np.sin(a) * 13
            pts.append((px, py))
            if wd > 1.1 and g.random() < 0.085:
                vein(px, py, a + g.choice([-1, 1]) * g.uniform(0.35, 0.8), wd * 0.66, int(n * 0.6))
            wd *= 0.994
        d.line(pts, fill=int(np.clip(70 + wd * 34, 0, 235)), width=max(1, int(round(wd))))
    for s in (-1, 1):
        for i in range(15):
            y0 = -0.62 + 1.24 * i / 14 + g.normal(0, 0.02)
            vein(W + s * 26, (y0 / 1.72 + 0.5) * H * 2, (0 if s > 0 else np.pi) + s * (0.55 * np.sign(y0) * min(1, abs(y0) * 1.6)) + g.normal(0, 0.15), g.uniform(2.6, 5.2), int(g.uniform(34, 62)))
    v = np.asarray(im.filter(ImageFilter.GaussianBlur(1.6)).resize((W, H), Image.LANCZOS), float) / 255.0
    v = np.clip(v, 0, 1) * np.clip(1.15 - 0.4 * thick, 0.3, 1)
    grain = g.normal(0, 1, (H, W))
    grain = np.asarray(Image.fromarray(np.clip(grain * 40 + 128, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.9)), float) / 255.0 - 0.5
    thin_, fat = np.array([232, 205, 158.0]), np.array([142, 92, 46.0])
    t = np.clip(thick, 0, 1.15)[..., None]
    c = thin_ * (1 - t) + fat * t
    c *= 1 - 0.34 * v[..., None] * np.array([0.75, 1.0, 1.15])
    c *= 1 + 0.42 * grain[..., None]
    for (cx, cy, a, b, turn) in ((0.21, 0.13, 0.026, 0.0075, 0.9), (-0.30, -0.27, 0.012, 0.005, -0.5)):      # where the knife went through, it drew out long
        u = (x - cx) * np.cos(turn) + (y - cy) * np.sin(turn)
        w = -(x - cx) * np.sin(turn) + (y - cy) * np.cos(turn)
        q = np.sqrt((u / a) ** 2 + (w / b) ** 2)
        c *= 1 - 0.45 * np.exp(-((q - 1.25) / 0.28) ** 2)[..., None]
        k = np.clip((1.0 - q) * 6, 0, 1)[..., None]
        c = c * (1 - k) + np.array([252, 248, 240.0]) * k
    save('gl_hide', c, 88)


def orchard():
    """the shadows of an orchard, for a wall before which there is none: 32 m by 5.5 m, as the sun at two on the first day of the year would throw them. How dark:
    white is full shadow. Every tree stands a little nearer the wall or further off, so that it is sharper or softer; whatever is low in it falls on the ground and not here"""
    W, H, M, K = 4096, 704, 128.0, 2
    out = np.ones((H, W), np.float32)                                                      # (what light is left)
    rng = np.random.default_rng(1430)
    xs = [5.1, 6.9, 9.0, 10.7, 15.4, 17.9, 19.6, 21.6, 23.9, 25.4, 27.2, 29.3, 30.9, 0.7]
    for n, x0 in enumerate(xs):
        far = [1.3, 2.6, 1.8, 4.6, 2.2, 1.5, 3.6, 2.0, 1.4, 5.2, 2.4, 1.7, 3.4, 2.2][n]
        im = Image.new('L', (W * K, H * K), 0)
        d = ImageDraw.Draw(im)
        low = far * 0.445                                                                   # (so much of its foot is on the ground)

        def P(x, y):
            return ((x * M * K), (H - (y - low) * M) * K)

        def line(a, b, wa, wb):
            ax, ay = P(*a)
            bx, by = P(*b)
            q = math.hypot(bx - ax, by - ay) + 1e-6
            nx, ny = -(by - ay) / q, (bx - ax) / q
            wa, wb = wa * M * K * 0.5, wb * M * K * 0.5
            for s in (-W * K, 0, W * K):
                if -400 < ax + s < W * K + 400:
                    d.polygon([(ax + s + nx * wa, ay + ny * wa), (bx + s + nx * wb, by + ny * wb), (bx + s - nx * wb, by - ny * wb), (ax + s - nx * wa, ay - ny * wa)], fill=255)
                    d.ellipse([bx + s - wb, by - wb, bx + s + wb, by + wb], fill=255)

        def leaf(x, y, a, l, w):
            cx, cy = P(x, y)
            l, w = l * M * K, w * M * K
            c, s_ = math.cos(a), math.sin(a)
            pts = [(0, 0), (.25, .8), (.55, 1.0), (.8, .62), (1, 0), (.8, -.62), (.55, -1.0), (.25, -.8)]
            for s in (-W * K, 0, W * K):
                if -100 < cx + s < W * K + 100:
                    d.polygon([(cx + s + c * p * l - s_ * q * w, cy + s_ * p * l + c * q * w) for p, q in pts], fill=255)

        def grow(x, y, a, l, w, g):
            k = 5 if g < 2 else 3
            for i in range(k):
                a += rng.normal(0, 0.11 + 0.03 * g) + (math.pi / 2 - a) * 0.03
                nx, ny = x + math.cos(a) * l / k, y + math.sin(a) * l / k
                line((x, y), (nx, ny), w * (1 - 0.34 * i / k), w * (1 - 0.34 * (i + 1) / k))
                x, y = nx, ny
                if g >= 3:
                    for _ in range(rng.integers(3, 7)):
                        b = a + rng.choice([-1, 1]) * rng.uniform(0.3, 1.5)
                        r = rng.uniform(0.02, 0.17)
                        leaf(x + math.cos(b) * r, y + math.sin(b) * r, -b + rng.normal(0, 0.5), rng.uniform(0.055, 0.085), rng.uniform(0.013, 0.024))
            if g < 5:
                for i in range([3, 3, 3, 2, 2][g]):
                    b = a + [-0.62, 0.55, 0.05][i] * rng.uniform(0.7, 1.45) + rng.normal(0, 0.12)
                    grow(x, y, b, l * rng.uniform(0.60, 0.83), w * 0.60, g + 1)
        grow(x0, 0.0, math.pi / 2 + rng.normal(0, 0.10), rng.uniform(1.25, 1.6), rng.uniform(0.13, 0.19), 0)
        a = im.filter(ImageFilter.GaussianBlur((0.0093 * (far + 0.6) * M * 0.5 + 0.5) * K)).resize((W, H), Image.LANCZOS)
        out *= 1.0 - np.asarray(a, np.float32) / 255.0 * 0.97
    # and somebody who stands among them, a hand on a spade, and has stopped to listen
    im = Image.new('L', (W * K, H * K), 0)
    d = ImageDraw.Draw(im)
    gx, far = 13.35, 1.1
    low = far * 0.445
    body = [(-.25, 0), (-.235, .5), (-.20, .95), (-.225, 1.22), (-.205, 1.38), (-.13, 1.455), (-.062, 1.485), (-.056, 1.54), (-.088, 1.60), (-.098, 1.665), (-.082, 1.735), (-.035, 1.775),
            (.025, 1.77), (.066, 1.725), (.078, 1.66), (.090, 1.625), (.070, 1.60), (.066, 1.555), (.030, 1.53), (.036, 1.485), (.12, 1.452), (.19, 1.385), (.235, 1.26), (.30, 1.11), (.385, 1.02),
            (.392, .985), (.355, .965), (.262, 1.035), (.205, 1.10), (.20, .92), (.225, .5), (.235, 0)]
    d.polygon([((gx + p) * M * K, (H - (q - low) * M) * K) for p, q in body], fill=255)
    for (ax, ay), (bx, by), w in [((.375, 1.07), (.415, .0), .030), ((.315, 1.075), (.44, 1.068), .032)]:
        d.line([((gx + ax) * M * K, (H - (ay - low) * M) * K), ((gx + bx) * M * K, (H - (by - low) * M) * K)], fill=255, width=int(w * M * K))
    a = im.filter(ImageFilter.GaussianBlur(1.35 * K)).resize((W, H), Image.LANCZOS)
    out *= 1.0 - np.asarray(a, np.float32) / 255.0 * 0.94
    # it was done with a brush, in four greys, and has had a good many winters
    s = 1.0 - out
    s *= 0.93 + 0.10 * soft(H, W, 90, rng) + 0.05 * soft(H, W, 14, rng)
    s = np.clip(s, 0, 1)
    save('sh_orchard', np.repeat((s * 255)[..., None], 3, 2), 86)


def covers():
    """a table-cloth of white damask in which the covers are woven: one place, .60 m of the table's length by 1.60 across it (so two that face each other), and it repeats"""
    W, H = 640, 1706
    m = 0.60 / W
    yy, xx = np.mgrid[0:H, 0:W]
    x, y = (xx + 0.5) * m - 0.30, (yy + 0.5) * m - 0.80
    fig = np.zeros((H, W), np.float32)

    def edge(v, w=0.0011):
        return np.clip(0.5 - v / w, 0, 1)

    def add(v):
        np.maximum(fig, edge(v), out=fig)

    def cut(v):
        np.minimum(fig, 1 - edge(v), out=fig)
    for s in (1.0, -1.0):
        Y = 0.80 - y * s                                                                    # (from the table's edge inward)
        X = x * s
        r = np.hypot(X, Y - 0.205)
        a = np.arctan2(Y - 0.205, X)
        add(np.abs(r - 0.132) - 0.0022)                                                     # the plate: its rim, a wreath, its well
        add(np.abs(r - 0.090) - 0.0013)
        lf = np.abs(((a / TAU * 28) % 1) - 0.5) * 2                                          # (twenty-eight leaves)
        add(np.maximum(np.abs(r - 0.111 - 0.004 * np.cos(a * 14)) - 0.0135 * (1 - lf ** 1.7), 0.0885 - r))
        for k in range(4):                                                                  # in the well a rose of four rounds
            rk = 0.018 + 0.018 * k
            pt = np.abs(((a / TAU * (6 + 4 * k) + 0.5 * (k % 2)) % 1) - 0.5) * 2
            add(np.maximum(np.abs(r - rk) - 0.0072 * (1 - pt ** 2.2), 0.0))
        r2 = np.hypot(X + 0.168, Y - 0.375)                                                 # a cup, above it to the left
        add(np.abs(r2 - 0.040) - 0.0018)
        add(np.abs(r2 - 0.030) - 0.0010)
        # a spoon and a knife, on the right
        sp = np.hypot((X - 0.190) / 0.019, (Y - 0.300) / 0.033) - 1
        add(sp * 0.02)
        cut(np.abs(sp + 0.35) * 0.02 - 0.0010)
        add(np.maximum(np.abs(X - 0.190) - 0.0032 - 0.0035 * np.clip((0.15 - Y) / 0.08, 0, 1), np.maximum(0.085 - Y, Y - 0.272)))
        add(np.maximum(np.abs(X - 0.232) - np.where(Y > 0.205, 0.0095 * np.clip((0.335 - Y) / 0.05, 0, 1) ** 0.5, 0.0052), np.maximum(0.085 - Y, Y - 0.335)))
        # its own border, along the edge
        lz = np.abs((((X + 0.30) / 0.050) % 1) - 0.5) * 2
        add(np.abs(Y - 0.036 - 0.011 * (1 - lz * 2) * np.sign(0.5 - lz) * 0) - 0.0009)
        add(np.abs(np.abs(Y - 0.036) + 0.011 * lz - 0.011) - 0.0014)
    # down the middle a branch that never ends
    v = y + 0.060 * np.sin(x / 0.60 * TAU)
    add(np.abs(v) - 0.0026)
    for i in range(12):
        cx = -0.30 + 0.05 * (i + 0.5)
        for wrap in (-0.60, 0.0, 0.60):
            side_ = 1 if i % 2 else -1
            by = -0.060 * math.sin(cx / 0.60 * TAU)
            u = (x - cx - wrap) * 0.80 + (y - by) * side_ * 0.60
            w = -(x - cx - wrap) * 0.60 * side_ + (y - by) * 0.80
            t = np.clip(u / 0.075, 0, 1)
            add(np.maximum(np.abs(w - 0.004) - 0.0125 * np.sin(np.pi * t ** 0.8), np.maximum(-u, u - 0.075)))
            cut(np.maximum(np.abs(w - 0.004) - 0.0007, np.maximum(0.010 - u, u - 0.062)))
    rng = np.random.default_rng(30)
    th = 0.5 + 0.5 * np.sin((xx + yy * 0.5) * 2.1)                                          # (its threads, as far as one can see them)
    c = np.array([176, 169, 153.0]) + np.array([32, 33, 34.0]) * fig[..., None]
    c = c * (0.965 + 0.045 * th[..., None]) * (1.0 + 0.035 * soft(H, W, 120, rng)[..., None])
    save('pi_covers', c, 90)


def rolled():
    """the end of a roll of paper as it looks out of its hole: one sheet's edge, wound round and round, even and fine. (Rings of several tones and a dark rim make a sawn log of it.)"""
    N = 256
    yy, xx = np.mgrid[0:N, 0:N]
    x, y = (xx + 0.5) / N * 2 - 1, (yy + 0.5) / N * 2 - 1
    rng = np.random.default_rng(9)
    # (it has lain under others for a century and is not quite round)
    x, y = x + 0.030 * soft(N, N, 90, rng), y + 0.030 * soft(N, N, 90, rng)
    r = np.hypot(x, y * 1.05)
    a = np.arctan2(y, x) / TAU
    t = r * 26.0 + a + 0.05 * soft(N, N, 60, rng)
    gap = np.abs((t % 1) - 0.5) * 2                                            # (1 between two turns)
    loose = np.clip(0.25 + 1.1 * soft(N, N, 70, rng), 0, 1)                    # (here and there two turns stand apart)
    v = 0.94 + 0.035 * soft(N, N, 16, rng) + 0.03 * soft(N, N, 5, rng)
    v = v * (1 - (0.13 + 0.30 * loose) * np.clip((gap - 0.62) / 0.30, 0, 1))
    # where the sheet ends, on the outside: a step, and its shadow along the last quarter turn
    last = np.clip((r - 0.905) / 0.02, 0, 1) * np.clip((a + 0.12) / 0.02, 0, 1) * np.clip((0.30 - a) / 0.30, 0, 1)
    v = v * (1 - 0.55 * last)
    # where it began, folded over once and pressed flat
    c, s = np.cos(0.5), np.sin(0.5)
    u, w = x * c + y * s, -x * s + y * c
    v = v * (1 - 0.62 * np.exp(-(u / 0.115) ** 4 - (w / 0.020) ** 2))
    v = np.where(r > 1.04, 0.62, v)
    save('pi_roll', np.array([198, 192, 178.0]) * v[..., None], 92)


def debts():
    """how the paid and the unpaid lie in the nine hundred holes of the Ledger Hall: 248 rolls across by 60 up, in five ages of paper (0 the darkest). Read from a picture of the
    house they paid for: $DEBTS, a photograph, and $CROP, its left, top, right, bottom ($HIDE: so many of its columns on the left are taken from $FROM on)"""
    im = Image.open(os.environ['DEBTS']).convert('RGB').crop([int(v) for v in os.environ['CROP'].split(',')])
    c = np.asarray(im, np.float32) / 255.0
    g = c[..., 0] * 0.45 + c[..., 1] * 0.40 + c[..., 2] * 0.15                                # (as an old plate sees it: the sky dark, the stone light)
    k = int(os.environ.get('HIDE', 0))                                                       # (what stands before the picture on the left: the land goes on behind it)
    if k:
        q = int(os.environ.get('FROM', 2 * k))
        g[:, :k] = g[:, q:q + k]
    im = Image.fromarray((np.clip(g, 0, 1) * 255).astype(np.uint8), 'L')
    im = im.resize((248 * 2, 120), Image.LANCZOS).filter(ImageFilter.UnsharpMask(2.0, 130, 0)).resize((248, 60), Image.BOX)
    a = np.asarray(im, np.float32) / 255.0
    lo, hi = np.percentile(a, 4), np.percentile(a, 96)
    a = np.clip((a - lo) / (hi - lo), 0, 1)
    a = a ** 1.05
    out = np.zeros((60, 248), np.uint8)
    e = a * 4.0
    rng = np.random.default_rng(8)
    for y in range(60):
        for q in range(248):
            x = q if y % 2 == 0 else 247 - q
            v = np.clip(np.round(e[y, x] + rng.uniform(-0.18, 0.18)), 0, 4)
            out[y, x] = int(v)
            er = (e[y, x] - v) * 0.80
            s = 1 if y % 2 == 0 else -1
            for dx, dy, w in ((s, 0, 7 / 16), (-s, 1, 3 / 16), (0, 1, 5 / 16), (s, 1, 1 / 16)):
                if 0 <= x + dx < 248 and y + dy < 60:
                    e[y + dy, x + dx] += er * w
    Image.fromarray(out * 60, 'L').save(os.path.join(OUT, 'debts.png'))
    print('debts', np.bincount(out.ravel(), minlength=5))


DIM = ('2a2622', 1.2)          # what all eight have in common: smoked glass, and a little that has stayed clear
EIGHT = [[('8e1018', 4), ('5c0a14', 3.4), DIM, ('b0483a', 1.2), (CLEAR, .5)], [('a85410', 4), ('7a340c', 3.4), DIM, ('d09448', 1.3), (CLEAR, .5)], [('ae7e18', 4), ('7c5410', 3.4), DIM, ('dcb868', 1.3), (CLEAR, .5)],
         [('1a5434', 4), ('0e3626', 3.4), DIM, ('72905a', 1.2), (CLEAR, .5)], [('0e6064', 4), ('0a3c46', 3.4), DIM, ('74aca8', 1.2), (CLEAR, .5)], [('142c74', 4), ('0c1a4a', 3.4), DIM, ('6488ba', 1.2), (CLEAR, .5)],
         [('462066', 4), ('2a1242', 3.4), DIM, ('8e70a8', 1.2), (CLEAR, .5)], [('cbbfa4', 4), ('9c907a', 3.4), DIM, ('ece2ca', 1.4), ('6a6458', .8)]]
def fallen():
    """what has come down under a ginkgo, 60 cm of it a side and without a seam: one leaf at a time, each a fan on a stalk, the lower ones in the shade of the upper"""
    S = 1024
    rng = np.random.default_rng(16)
    PALE = [rgb(c) for c in ('d6a22c', 'deb03c', 'c6901f', 'b9831d', 'e2bd52', 'cfa034', 'd9aa3a', 'b4a044', '94641c', 'c48a24')]
    out = np.zeros((S, S, 3), np.float32) + rgb('2c1d0c')
    n = 1750
    for i in range(n):
        t = i / n
        R = rng.uniform(44, 62)
        H = int(R * 1.9)
        y, x = np.mgrid[-H:H, -H:H].astype(np.float32)
        a = rng.uniform(0, TAU)
        u = x * math.cos(a) + y * math.sin(a)
        v = -x * math.sin(a) + y * math.cos(a) + R * 0.55          # the stalk joins at v = 0, the fan opens toward +v
        th = np.arctan2(u, v)
        r = np.hypot(u, v)
        A = rng.uniform(0.92, 1.32)
        p1, p2 = rng.uniform(0, TAU, 2)
        edge = R * (0.95 + 0.035 * np.sin(th * 7 + p1) + 0.02 * np.sin(th * 17 + p2)) * (1 - 0.30 * np.exp(-(th / rng.uniform(0.03, 0.07)) ** 2) * rng.uniform(0.2, 1.0))
        edge = edge * np.clip((A - np.abs(th)) / 0.16, 0, 1) ** 0.32
        al = np.clip(edge - r + 0.5, 0, 1)
        bend = rng.uniform(-0.5, 0.5)
        back = rng.random() < 0.3
        c = PALE[rng.integers(len(PALE))] * rng.uniform(0.86, 1.10)
        q = r / R
        lum = 0.90 + 0.10 * q + bend * 0.30 * (th / A) * q + 0.050 * np.sin(th * 58 + p1) * np.clip(q * 1.6, 0, 1) + 0.03 * np.sin(th * 131 + p2) * q
        lum *= 1 - 0.20 * np.clip((r - edge + 4.0) / 4.0, 0, 1)          # its rim
        lum *= (1.06 if back else 1.0) * (0.36 + 0.64 * min(1.0, t * 1.35) ** 0.8)
        col = (c * 0.90 + 22 if back else c)[None, None, :] * lum[..., None]
        # its stalk
        s = np.clip(1.5 - np.abs(u - 0.004 * v * v * rng.uniform(-1, 1)), 0, 1) * (v < 2) * (v > -rng.uniform(26, 44))
        # and its shadow on those beneath
        sh = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3.2)), np.float32) / 255.0
        cx, cy = rng.integers(0, S, 2)
        iy = (np.arange(-H, H) + cy) % S
        ix = (np.arange(-H, H) + cx) % S
        jy = (iy + 4) % S
        jx = (ix + 3) % S
        out[np.ix_(jy, jx)] *= (1 - 0.46 * sh)[..., None]
        w = out[np.ix_(iy, ix)]
        w = w * (1 - s[..., None] * 0.9) + rgb('b08a3a') * (0.4 + 0.6 * t) * s[..., None] * 0.9
        out[np.ix_(iy, ix)] = w * (1 - al[..., None]) + col * al[..., None]
    save('pi_fallen', out, 91)


def pips():
    """nought to nine brass nails, one above the other, in a worn dark stone: how the place-stones of the court are numbered. Three such strips to a stone (hundreds, tens and
    ones), .12 x .36 m each. The stone is the same in all ten and runs on from its right edge into its left"""
    rng = np.random.default_rng(88)
    w, h = 256, 768
    lib = os.path.join(OUT, '..', '..', '..', '..', 'core', 'materials', 'library', 'stone.basalt.polished', 'albedo.jpg')
    g = np.asarray(Image.open(lib).convert('L').crop((100, 100, 100 + 384, 100 + 768)), np.float32)
    t = np.linspace(0, 1, 128)[None, :]
    g = np.concatenate([g[:, 256:384] * (1 - t) + g[:, 0:128] * t, g[:, 128:256]], 1)      # (its end is laid over its beginning)
    g = (g - g.mean()) / (g.std() + 1e-3)
    yy = np.linspace(-1, 1, h)[:, None]
    feet = np.exp(-(yy / 0.42) ** 2)                                                       # where a thousand people a week have stood
    lum = 1 + 0.10 * np.clip(g, -2.5, 2.5) + 0.34 * feet
    base = rgb('4c4943')[None, None, :] * lum[..., None]
    out = np.zeros((h, w * 10, 3), np.float32)
    Y, X = np.mgrid[0:h, 0:w].astype(np.float32)
    for n in range(10):
        c = base.copy()
        for j in range(n):
            cx, cy = w / 2 + rng.uniform(-3, 3), h - 62 - j * 80 + rng.uniform(-3, 3)
            d = np.hypot(X - cx, Y - cy)
            c *= (1 - 0.55 * np.clip((25 - d) / 8, 0, 1))[..., None]                         # the hole it was driven into
            a = np.clip(17.5 - d, 0, 1)[..., None]
            c = c * (1 - a) + np.array([217, 165, 32], np.float32) * a
        out[:, n * w:(n + 1) * w] = c
    save('pi_pips', out, 92)


def vale():
    """the vale as it lies round the town, out of the town's own heights and its own plan: brown ink on an old sheet that has been folded, and the colours the walls of the room
    are painted with, laid on in washes. The far shore in red, twice, and once more in pencil"""
    import json
    from scipy import ndimage
    here = os.path.join(OUT, '..', '..', '..', 'data', 'erehwon-city')
    N = 801
    H = np.fromfile(os.path.join(here, 'town-ground.bin'), np.int16).reshape(N, N).astype(np.float32) / 10.0
    rows = 577                                    # z -2004 .. 300
    H = H[:rows]
    z = -2004 + 4.0 * np.arange(rows)      # (between the quays and the plain the town's data has one step from end to end: here it goes up by itself)
    a0, a1 = np.searchsorted(z, (-520.0, -430.0))
    dry = H[a0] > -9.0
    t = np.linspace(0, 1, a1 - a0 + 1)[:, None]
    H[a0:a1 + 1] = np.where(dry[None, :] & (H[a0:a1 + 1] > -9.0), H[a0][None, :] * (1 - t) + H[a1][None, :] * t, H[a0:a1 + 1])
    K = 3
    W, L = N * K, rows * K
    im = Image.fromarray(H, 'F').resize((W, L), Image.BICUBIC)
    h = np.asarray(im.filter(ImageFilter.GaussianBlur(3)) if False else im, np.float32)
    rng = np.random.default_rng(5)
    dy, dx = np.gradient(h, 4.0 / K)
    sl = np.hypot(dx, dy) + 1e-4
    far = np.arange(N) * 0
    X = -1600 + (np.arange(W) + 0.5) * 4.0 / K
    Z = -2004 + (np.arange(L) + 0.5) * 4.0 / K
    # water is where the far shore ends and ours has not begun: level ground under the lake's own level
    lake = h < -8.4
    lake &= Z[:, None] < -300
    sheet = rgb('cdbd97')[None, None, :] * (1 + 0.05 * soft(L, W, 380, rng, 4) + 0.018 * rng.standard_normal((L, W)).astype(np.float32))[..., None]
    ink = np.zeros((L, W), np.float32)
    # the hills: a line every ten metres, and every fifty a heavier one
    for step, wide, strong in ((10.0, 0.85, 0.42), (50.0, 1.5, 0.72)):
        q = h / step
        d = np.abs(q - np.round(q)) * step / sl * (K / 4.0)
        ink = np.maximum(ink, np.clip(wide - d + 0.5, 0, 1) * strong * (~lake) * np.clip((sl - 0.012) / 0.03, 0, 1))
    # their dark sides, in strokes that run downhill
    light = np.clip((dx * 0.7 + dy * 0.7) / 0.55, 0, 1)
    ang = np.arctan2(dy, dx)
    u = -np.sin(ang) * np.arange(W)[None, :] + np.cos(ang) * np.arange(L)[:, None]
    ink = np.maximum(ink, (np.sin(u * 1.35) > 0.35) * light * 0.34 * (~lake) * np.clip((sl - 0.2) / 0.3, 0, 1))
    # the lake: lines that follow the shore, closer to one another the nearer they are to it
    m = Image.fromarray((lake * 255).astype(np.uint8))
    near = np.zeros((L, W), np.float32)
    for i, r in enumerate((3, 7, 12, 19, 28, 40, 56)):
        s = np.asarray(m.filter(ImageFilter.GaussianBlur(r)), np.float32) / 255.0
        e = np.abs(s - (0.5 + 0.36))
        gy, gx = np.gradient(s)
        near = np.maximum(near, np.clip(1.2 - e / (np.hypot(gx, gy) + 1e-5), 0, 1) * (0.66 - 0.075 * i))
    ink = np.maximum(ink, near * lake)
    shore = np.asarray(m.filter(ImageFilter.FIND_EDGES).filter(ImageFilter.MaxFilter(3)), np.float32) / 255.0
    ink = np.maximum(ink, shore * 0.85)
    # the washes: the land by its height, from the wet meadows to the bare tops; the lake by how far it is to the shore. Each goes on in pools, and stands a little darker where it ended
    land = ndimage.gaussian_filter(np.where(lake, np.nan_to_num(h[lake].max() if lake.any() else 0.0), h), 6.0)
    steps = [(-9.0, '8fa27c'), (4.0, 'a7ad78'), (26.0, 'c2a968'), (60.0, 'c98f5a'), (105.0, 'b26a54'), (160.0, '94576a'), (240.0, '7a5e7e')]
    ys = np.array([q[0] for q in steps])
    cols = np.stack([rgb(q[1]) for q in steps]) / 255.0
    pool = 0.10 * soft(L, W, 210, rng, 4) + 0.05 * soft(L, W, 46, rng, 3)
    band = np.floor(np.clip(np.interp(land, ys, np.arange(len(ys))) * 2.0, 0, 11.99)) / 2.0
    wash = np.stack([np.interp(band, np.arange(len(ys)), cols[:, c]) for c in range(3)], -1)
    end = np.abs(ndimage.sobel(band, 0)) + np.abs(ndimage.sobel(band, 1))
    end = np.clip(ndimage.gaussian_filter(end, 1.6) * 0.30, 0, 0.16)
    off = ndimage.distance_transform_edt(lake) * 4.0 / K
    # (the lake in six coats, each laid a little farther out than the last and let dry)
    coat = off * (1 + 0.30 * soft(L, W, 330, rng, 3)) + 9.0 * soft(L, W, 40, rng, 3)
    deep = np.ones((L, W, 3), np.float32) * np.array([0.60, 0.80, 0.75], np.float32)
    for at, hold in ((26.0, (0.80, 0.91, 0.94)), (66.0, (0.74, 0.88, 0.93)), (130.0, (0.66, 0.84, 0.91)), (230.0, (0.66, 0.82, 0.90)), (380.0, (0.70, 0.84, 0.92))):
        on = np.clip((coat - at) / 5.0, 0, 1)
        rim = np.exp(-((coat - at - 7.0) / 7.0) ** 2) * 0.10      # (where a coat ends it dries darker)
        deep *= 1 - on[..., None] * (1 - np.array(hold, np.float32)) * (1 + 0.35 * soft(L, W, 120, rng, 3)[..., None])
        deep *= 1 - rim[..., None]
    colour = np.where(lake[..., None], deep, wash) * (1 + pool[..., None]) * (1 - end[..., None])
    shade = np.clip(1.0 + 0.55 * np.clip(-(dx * 0.7 + dy * 0.7), -0.6, 0.35), 0.62, 1.16)
    a = sheet / rgb('cdbd97') * rgb('e6d9b8') * np.clip(colour * 1.16, 0.05, 1.0) * np.where(lake, 1.0, shade)[..., None]
    dark = np.where(lake[..., None], np.array([14.0, 34.0, 48.0]), rgb('3a281a'))
    a = a * (1 - 0.86 * ink[..., None]) + dark * (0.86 * ink[..., None])
    pic = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGB')
    g = ImageDraw.Draw(pic)
    P = lambda x, z: ((x + 1600) * K / 4.0, (z + 2004) * K / 4.0)
    d = json.load(open(os.path.join(here, 'town-laid.json'), encoding='utf-8'))
    for w in d['ways']:
        g.line([P(x, z - 404) for x, z in w['pts']], fill=(92, 62, 40), width=3 if w['cls'] == 'avenue' else 2)
    for q in d['lots']:
        if -1590 < q['x'] < 1590 and -190 < q['z'] - 404 + 200:
            x, y = P(q['x'], q['z'] - 404)
            if q['kind'] == 'garden':
                g.rectangle([x - q['w'] * K / 8.0, y - q['d'] * K / 8.0, x + q['w'] * K / 8.0, y + q['d'] * K / 8.0], fill=(58, 92, 54), outline=(38, 58, 34))
                continue
            r = max(1.0, min(q['w'], q['d']) * K / 8.0)
            g.rectangle([x - r, y - r, x + r, y + r], fill=(118, 44, 30), outline=(58, 26, 18))
    x0, y0 = P(-208, 0)
    x1, y1 = P(208, 244)
    g.rectangle([x0, y0, x1, y1], outline=(150, 34, 24), width=7)
    g.rectangle([x0 + 11, y0 + 11, x1 - 11, y1 - 11], outline=(196, 150, 60), width=3)
    # how far north it goes: in the third reign as far as the shore, in the eighth to the edge of the sheet; and back again, in pencil
    j = np.arange(0, W + 24, 24)
    line = []
    for x in j:
        col = lake[:900, min(int(x), W - 1)]
        line.append(float(np.argmax(col)))
    line = np.convolve(np.pad(line, 6, 'edge'), np.ones(13) / 13, 'valid')
    ln = lambda off, amp, k: [(float(x), float(y + off + amp * math.sin(x * 0.006 + k))) for x, y in zip(j, line)]
    third = ln(60, 5, 0.0)
    g.line(third, fill=(188, 40, 28), width=6)
    top = [(float(x), 34 + 6 * math.sin(x * 0.004)) for x in j]
    g.line(top, fill=(188, 40, 28), width=6)
    pen = ln(74, 7, 1.1)
    for i in range(len(pen) - 1):
        if i % 9 != 8:
            g.line([pen[i], pen[i + 1]], fill=(206, 204, 196), width=2)
    for n, (lx, ly) in ((3, third[14]), (8, top[14])):      # which reign it was: so many dots
        for i in range(n):
            g.ellipse([lx + i * 17 - 5, ly + 16, lx + i * 17 + 5, ly + 26], fill=(142, 34, 26))
    a = np.asarray(pic.filter(ImageFilter.GaussianBlur(0.6)), np.float32)
    # it has been folded in eight, and carried
    for x in (W // 4, W // 2, 3 * W // 4):
        e = np.abs(np.arange(W) - x)
        a *= (1 - 0.16 * np.exp(-(e / 5.0) ** 2) + 0.05 * np.exp(-((e - 12) / 9.0) ** 2))[None, :, None]
    e = np.abs(np.arange(L) - L // 2)
    a *= (1 - 0.18 * np.exp(-(e / 5.0) ** 2) + 0.05 * np.exp(-((e - 12) / 9.0) ** 2))[:, None, None]
    ey = np.minimum(np.arange(L), np.arange(L)[::-1])[:, None]
    ex = np.minimum(np.arange(W), np.arange(W)[::-1])[None, :]
    a *= (1 - 0.30 * np.exp(-np.minimum(ex, ey) / (26 + 18 * np.clip(soft(L, W, 90, rng), -1, 2))))[..., None]
    save('pi_vale', smooth(a, 2) if False else a, 88)


def chalk(name, W, H, px, strokes, seed):
    """what children draw: strokes (points in metres from the lower left corner, breadth in metres, colour), each gone over twice with a hand that is not sure of itself; the
    chalk stays only on what stands up in the ground, so a line is a row of crumbs. On black: how bright a point is, is how much chalk lies there"""
    g = np.random.default_rng(seed)
    w, h = int(W * px), int(H * px)
    S = 2
    grain = 0.5 + 0.30 * soft(h, w, 3, g) + 0.22 * soft(h, w, 8, g)
    worn = 0.5 + 0.5 * soft(h, w, 90, g)                       # (where many feet or sleeves went over it)
    out = np.zeros((h, w, 3), np.float32)
    for pts, wide, col in strokes:
        P = np.array(pts, float)
        d = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
        n = max(3, int(d[-1] / 0.012))
        t = np.linspace(0, d[-1], n)
        lay = np.zeros((h, w), np.float32)
        for again in range(2):
            x, y = np.interp(t, d, P[:, 0]), np.interp(t, d, P[:, 1])
            for amp, wave in ((0.0060, 0.21), (0.0026, 0.07)):
                x = x + amp * np.sin(TAU * t / wave + g.uniform(0, TAU)) * g.uniform(0.5, 1.2)
                y = y + amp * np.sin(TAU * t / wave * 0.87 + g.uniform(0, TAU)) * g.uniform(0.5, 1.2)
            x, y = x + g.normal(0, 0.0022), y + g.normal(0, 0.0022)
            im = Image.new('L', (w * S, h * S), 0)
            dr = ImageDraw.Draw(im)
            q = [(a * px * S, (H - b) * px * S) for a, b in zip(x, y)]
            z = wide * px * S * (1.0 if again == 0 else 0.62)
            for i in range(n - 1):
                f = 0.55 + 0.45 * math.sin(i * 0.11 + again * 2 + seed) ** 2
                dr.line([q[i], q[i + 1]], fill=int(255 * f), width=max(2, int(z)))
            lay = np.maximum(lay, np.asarray(im.resize((w, h), Image.LANCZOS), np.float32) / 255.0 * (1.0 if again == 0 else 0.8))
        a = np.clip((lay * (0.80 + 0.45 * worn) - np.maximum(grain, 0.10) * 0.62) / 0.30, 0, 1)
        a = np.maximum(a, 0.16 * lay)                          # (its dust)
        out = out * (1 - a[..., None]) + a[..., None] * rgb(col)[None, None, :]
    save(name, out, 90)


def _round(cx, cy, r, ry=None, a0=0.0, a1=TAU, n=48, tilt=0.0):
    a = np.linspace(a0, a1, n)
    x, y = r * np.cos(a), (r if ry is None else ry) * np.sin(a)
    return [(cx + p * math.cos(tilt) - q * math.sin(tilt), cy + p * math.sin(tilt) + q * math.cos(tilt)) for p, q in zip(x, y)]


def hop():
    """a hopping game, 1.5 m by 4.3: ten squares less one, and in each as many dots as its number"""
    L, c, w = [], 'ece7da', 0.020
    s, y, n = 0.44, 0.10, 0
    for row in (1, 1, 2, 1, 2, 1):
        for j in range(row):
            x = 0.75 - s * row * 0.5 + s * j
            n += 1
            L.append(([(x, y), (x + s, y), (x + s, y + s), (x, y + s), (x, y)], w, c))
            for i in range(n):
                L.append((_round(x + s * (0.30 + 0.20 * (i % 3)), y + s * (0.28 + 0.21 * (i // 3)), 0.008, n=6), 0.018, c))
        y += s + 0.004
    L.append((_round(0.75, y, 0.46, 0.50, 0.0, math.pi, 30), w, 'c98a76'))
    L.append(([(0.29, y), (1.21, y)], w, 'c98a76'))
    for i in range(9):
        L.append((_round(0.75 + 0.115 * (i % 3 - 1), y + 0.10 + 0.115 * (i // 3), 0.008, n=6), 0.018, 'c98a76'))
    chalk('pi_hop', 1.5, 4.3, 240, L, 41)


def kids():
    """a passage in the street of the families, 5.2 m by 1.15, as high as they reach: the palace; the oldest of the pack beasts, ridden; a stork; a family by size, with its cat;
    the giant in its ring over a boat; two hands"""
    wh, re, bl, oc = 'e9e4d6', 'b8604c', '6f8fb4', 'c9a05a'
    L = []
    # the palace, with more flags than it has
    L.append((_round(0.42, 0.46, 0.27, 0.30, 0.10, math.pi - 0.10, 40) + [(0.42 - 0.27, 0.46)], 0.012, wh))
    L.append(([(0.42 - 0.03, 0.755), (0.42, 0.90), (0.42 + 0.03, 0.755)], 0.011, wh))
    L += [([(0.10, 0.02), (0.10, 0.46), (0.75, 0.46), (0.75, 0.02)], 0.012, wh), (_round(0.42, 0.20, 0.085, 0.13, 0, math.pi, 20), 0.011, wh), ([(0.335, 0.02), (0.335, 0.20)], 0.011, wh), ([(0.505, 0.02), (0.505, 0.20)], 0.011, wh)]
    for x, y in ((0.42, 0.90), (0.12, 0.48), (0.73, 0.48), (0.25, 0.70), (0.60, 0.69)):
        L += [([(x, y), (x, y + 0.13)], 0.008, wh), ([(x, y + 0.13), (x + 0.085, y + 0.10), (x, y + 0.07)], 0.011, re)]
    for j in range(4):
        L.append(([(0.31 - 0.03 * j, 0.02 - 0.0 * j + 0.012 * (3 - j)), (0.53 + 0.03 * j, 0.012 * (3 - j) + 0.02)], 0.008, wh))
    # the beast
    bx, by = 1.52, 0.20
    L.append((_round(bx, by, 0.40, 0.42, 0.0, math.pi, 44), 0.013, wh))
    L.append(([(bx - 0.42, by), (bx + 0.42, by)], 0.012, wh))
    for ring, m in ((0.32, 9), (0.215, 6), (0.10, 3)):
        for i in range(m):
            a = math.pi * (i + 0.5) / m
            L.append((_round(bx + ring * math.cos(a), by + 0.035 + ring * math.sin(a) * 1.0, 0.037, n=14), 0.008, oc))
    for x in (-0.30, -0.17, 0.16, 0.29):
        L.append(([(bx + x, by), (bx + x - 0.01, 0.03), (bx + x + 0.075, 0.03), (bx + x + 0.07, by)], 0.011, wh))
    L.append((_round(bx + 0.47, by + 0.07, 0.085, 0.07, -1.9, 2.4, 20), 0.012, wh))
    L.append(([(bx - 0.41, by + 0.03), (bx - 0.55, by + 0.02), (bx - 0.64, by + 0.09)], 0.018, wh))
    L += [([(bx - 0.03, by + 0.43), (bx - 0.03, by + 0.60)], 0.012, bl), (_round(bx - 0.03, by + 0.655, 0.05, n=18), 0.010, bl), ([(bx - 0.15, by + 0.66), (bx - 0.03, by + 0.53), (bx + 0.10, by + 0.68)], 0.010, bl), ([(bx - 0.10, by + 0.38), (bx - 0.03, by + 0.44), (bx + 0.05, by + 0.38)], 0.010, bl)]
    # the stork
    sx = 2.34
    L += [(_round(sx, 0.52, 0.135, 0.075, tilt=0.25, n=26), 0.011, wh), ([(sx + 0.10, 0.57), (sx + 0.15, 0.72), (sx + 0.12, 0.84), (sx + 0.16, 0.88)], 0.011, wh), ([(sx + 0.16, 0.88), (sx + 0.34, 0.82), (sx + 0.16, 0.85)], 0.010, re), ([(sx - 0.02, 0.45), (sx - 0.01, 0.05), (sx + 0.05, 0.04)], 0.008, re), ([(sx + 0.05, 0.45), (sx + 0.13, 0.27), (sx + 0.03, 0.24)], 0.008, re), ([(sx - 0.13, 0.49), (sx - 0.22, 0.43), (sx - 0.12, 0.46)], 0.011, wh)]
    # the family
    x = 2.86
    hands = []
    for j, (tall, col) in enumerate(((0.62, wh), (0.55, re), (0.44, bl), (0.36, oc), (0.25, wh))):
        r = 0.045 + 0.035 * tall
        top = 0.03 + tall
        L += [(_round(x, top - r, r, n=20), 0.010, col), ([(x, top - 2 * r), (x, 0.03 + tall * 0.42)], 0.011, col), ([(x - 0.055, 0.03), (x, 0.03 + tall * 0.42), (x + 0.055, 0.03)], 0.011, col)]
        if j == 1:
            L.append(([(x - 0.085, 0.10), (x, top - 2 * r), (x + 0.085, 0.10), (x - 0.085, 0.10)], 0.010, col))
        if j == 0:
            L += [(_round(x, top + 0.012, 0.098, 0.052, n=26), 0.011, col), ([(x - 0.085, top + 0.03), (x - 0.01, top - 0.035)], 0.009, col), ([(x - 0.035, top + 0.060), (x + 0.050, top - 0.030)], 0.009, col)]      # (his turban)
        hands.append((x, 0.03 + tall * 0.66))
        x += 0.205 - 0.022 * j
    for a, b in zip(hands[:-1], hands[1:]):
        L.append(([a, ((a[0] + b[0]) / 2, min(a[1], b[1]) - 0.05), b], 0.009, wh))
    L += [(_round(x + 0.05, 0.115, 0.062, 0.085, n=24), 0.012, wh), (_round(x + 0.05, 0.235, 0.040, n=16), 0.011, wh), ([(x + 0.015, 0.262), (x + 0.022, 0.312), (x + 0.045, 0.278), (x + 0.066, 0.312), (x + 0.082, 0.258)], 0.009, wh), ([(x + 0.10, 0.05), (x + 0.20, 0.06), (x + 0.21, 0.17)], 0.011, wh)]
    # the giant, and a boat under it
    gx, gy = 4.20, 0.84
    L += [(_round(gx, gy, 0.215, n=50), 0.013, oc), (_round(gx, gy, 0.40, 0.095, 2.16, TAU + 0.98, 60, 0.22), 0.013, wh)]
    for q in (-0.10, 0.0, 0.10):
        m = math.sqrt(0.215 ** 2 - q * q) * 0.94
        L.append(([(gx - m, gy + q - 0.012), (gx, gy + q + 0.010), (gx + m, gy + q)], 0.010, oc))
    L += [([(3.98, 0.23), (4.06, 0.12), (4.36, 0.12), (4.46, 0.24), (3.98, 0.23)], 0.012, wh), ([(4.20, 0.23), (4.20, 0.53)], 0.010, wh), ([(4.22, 0.51), (4.40, 0.28), (4.22, 0.28)], 0.012, re)]
    L.append(([(3.80 + 0.05 * i, 0.075 + 0.028 * (i % 2)) for i in range(18)], 0.011, bl))
    # a kite, and who has hold of it
    kx, ky = 5.00, 0.93
    L += [([(kx - 0.02, ky + 0.17), (kx + 0.11, ky + 0.02), (kx + 0.02, ky - 0.17), (kx - 0.11, ky - 0.02), (kx - 0.02, ky + 0.17), (kx + 0.02, ky - 0.17)], 0.011, re), ([(kx - 0.11, ky - 0.02), (kx + 0.11, ky + 0.02)], 0.010, re)]
    L.append(([(kx + 0.02 + 0.030 * math.sin(i * 1.5), ky - 0.17 - 0.030 * i) for i in range(9)], 0.008, oc))
    L.append(([(kx, ky), (kx - 0.10, ky - 0.36), (4.79, 0.27)], 0.006, wh))
    L += [(_round(4.72, 0.335, 0.055, n=20), 0.010, bl), ([(4.72, 0.28), (4.72, 0.15)], 0.011, bl), ([(4.665, 0.03), (4.72, 0.15), (4.775, 0.03)], 0.011, bl), ([(4.79, 0.27), (4.72, 0.225), (4.655, 0.255)], 0.010, bl)]
    chalk('pi_kids', 5.2, 1.15, 300, L, 87)


def song_words():
    """every word of the Song in its own letters (data/song.png), one height each: a list of pictures, 0..1, 133 high"""
    import json
    d = json.load(open(os.path.join(OUT, '..', 'song.json'), encoding='utf-8'))['lines']
    im = np.asarray(Image.open(os.path.join(OUT, '..', 'song.png')).convert('L'), np.float32) / 255.0
    H, W = im.shape
    out = []
    for v in d.values():
        a = im[int(round(v['y'] * H)):int(round((v['y'] + v['h']) * H)), int(v['x'] * W):int((v['x'] + v['w']) * W)]
        on = np.flatnonzero(a.max(0) > 0.25)
        for r in np.split(on, np.flatnonzero(np.diff(on) > 42) + 1):      # (from syllable to syllable it is some 26, from word to word 50 and more)
            if len(r) > 20:
                out.append(a[:, r[0]:r[-1] + 1])
    return out


def written():
    """how the scribes of the house write: thirty-two lines of words, each word beginning on a mark (128 marks to a line), so that a page may begin anywhere and leave off
    behind a word (shaders/cd_page.gdshader). sg_words: for every mark the word's first mark and its last"""
    rng = np.random.default_rng(417)
    W = song_words()
    R, C, N = 64, 32, 128
    sheet = np.zeros((32 * R, N * C), np.float32)
    ends = np.zeros((32, N, 3), np.uint8)
    for row in range(32):
        at = 0
        while at < N:
            left = N - at
            pick = [w for w in W if math.ceil((w.shape[1] * R / 133.0 + 13) / C) <= left]
            if not pick:
                ends[row, at:, 0], ends[row, at:, 1] = at, N - 1
                break
            w = pick[rng.integers(len(pick))]
            k = rng.uniform(0.95, 1.05)                    # (a hand is no machine)
            ww, hh = max(2, int(w.shape[1] * R / 133.0 * k)), R
            m = np.asarray(Image.fromarray((w * 255).astype(np.uint8)).resize((ww, hh), Image.LANCZOS), np.float32) / 255.0
            m = np.roll(m, int(rng.integers(-1, 2)), 0)
            n = max(1, math.ceil((ww + 13) / C))
            if n > left:
                ends[row, at:, 0], ends[row, at:, 1] = at, N - 1
                break
            x0 = at * C + 2
            sheet[row * R:row * R + R, x0:x0 + ww] = np.maximum(sheet[row * R:row * R + R, x0:x0 + ww], m[:, :sheet.shape[1] - x0])
            ends[row, at:at + n, 0], ends[row, at:at + n, 1] = at, at + n - 1
            at += n
    for nm, a in (('sg_lines', (np.clip(sheet, 0, 1) * 255).astype(np.uint8)), ('fl_words', ends)):
        p = os.path.join(OUT, nm + '.png')
        Image.fromarray(a).save(p, optimize=True)
        print(nm, a.shape, os.path.getsize(p) // 1024, 'KB;', len(W), 'words')


def standard():
    """a standard's silk (cd_z_land.gd _standards): the temple's blocks printed on it from head to hem, eight lines of the Song to a block, between them a row of stepped crosses in gold
    thread; its two selvedges dark. Grey, for every Order dyes it for itself. Laid so that u runs up the pole and v away from it"""
    rng = np.random.default_rng(808)
    W = song_words()
    P = 500                                     # points to a metre
    w, h = int(0.62 * P), int(5.2 * P)
    c = np.full((h, w), 0.86, np.float32)
    ink = np.zeros((h, w), np.float32)
    au = Image.new('L', (w * 2, h * 2), 0)
    g = ImageDraw.Draw(au)
    x0, x1 = int(0.075 * P), w - int(0.075 * P)
    n, tall, gap = 5, 0.800, 0.190
    top = (5.2 - n * tall - (n - 1) * gap) / 2
    for b in range(n):
        y = int((top + b * (tall + gap)) * P)
        for l in range(8):
            yy = y + int((0.035 + l * 0.092) * P)
            x = x0 + int(rng.integers(4, 10))
            hh = int(0.074 * P)
            while True:
                q = W[rng.integers(len(W))]
                ww = int(q.shape[1] * hh / 133)
                if x + ww > x1 - 4:
                    break
                ink[yy:yy + hh, x:x + ww] = np.maximum(ink[yy:yy + hh, x:x + ww], np.asarray(Image.fromarray((q * 255).astype(np.uint8)).resize((ww, hh), Image.LANCZOS), np.float32) / 255)
                x += ww + int(0.018 * P)
        for q in (y, y + int(tall * P)):          # (the block's own edge, that prints along with it)
            ink[q - 2:q + 2, x0 - 6:x1 + 6] = 1.0
        for q in (x0 - 8, x1 + 5):
            ink[y:y + int(tall * P), q:q + 3] = 1.0
        if b < n - 1:
            m = y + (tall + gap / 2) * P
            for j in range(3):
                cx = w * (0.22 + 0.28 * j)
                s = 0.0165 * P
                pts = []
                for t in range(4):
                    for px, py in ((1, 3), (1, 2), (2, 2), (2, 1), (3, 1), (3, -1)):
                        a = math.pi / 2 * t
                        pts.append(((cx + (px * math.cos(a) + py * math.sin(a)) * s) * 2, (m + (-px * math.sin(a) + py * math.cos(a)) * s) * 2))
                g.polygon(pts, fill=255)
                g.ellipse(((cx - s * 0.85) * 2, (m - s * 0.85) * 2, (cx + s * 0.85) * 2, (m + s * 0.85) * 2), fill=0)
    for q, t in ((0.044, 0.005), (0.62 - 0.049, 0.005)):
        g.rectangle((q * P * 2, 0, (q + t) * P * 2, h * 2), fill=255)
    for q in (0.05, 5.2 - 0.075):
        g.rectangle((0, q * P * 2, w * 2, (q + 0.025) * P * 2), fill=255)
    worn = np.clip(0.80 + 0.22 * soft(h, w, 0.05 * P, rng) + 0.10 * soft(h, w, 0.012 * P, rng), 0.25, 1.0)      # (no block prints as black as the last)
    c = c * (1 - 0.66 * ink * worn)
    c[:, :int(0.036 * P)] *= 0.55
    c[:, w - int(0.036 * P):] *= 0.55
    c *= 1.0 + 0.035 * soft(h, w, 0.30 * P, rng)
    a = np.repeat((np.clip(c, 0, 1) * 255)[:, :, None], 3, 2)
    m = (np.asarray(au.resize((w, h), Image.LANCZOS), np.float32) / 255.0)[:, :, None]
    a = a * (1 - m) + np.array([218, 165, 32], np.float32) * m
    save('sd_silk', a[::-1].transpose(1, 0, 2), 92)


def thinned(b):
    """a drawn line down to the one row of points in its middle (Zhang and Suen)"""
    b = np.pad(b.astype(np.uint8), 1)
    while True:
        gone = 0
        for step in (0, 1):
            P = [np.roll(b, s, (0, 1)) for s in ((1, 0), (1, -1), (0, -1), (-1, -1), (-1, 0), (-1, 1), (0, 1), (1, 1))]      # north, then with the clock
            n = sum(p.astype(int) for p in P)
            turns = sum(((P[i] == 0) & (P[(i + 1) % 8] == 1)).astype(int) for i in range(8))
            c = (P[0] * P[2] * P[4] == 0) & (P[2] * P[4] * P[6] == 0) if step == 0 else (P[0] * P[2] * P[6] == 0) & (P[0] * P[4] * P[6] == 0)
            m = (b == 1) & (n >= 2) & (n <= 6) & (turns == 1) & c
            b[m] = 0
            gone += int(m.sum())
        if not gone:
            return b[1:-1, 1:-1].astype(bool)


def cry():
    """what the gate company cries, chalked up by twenty-four of them: one word, and no two write it alike (four to a row, six rows; shaders/cd_cry.gdshader). Every hand is the
    middle line of the letters, taken apart into its signs, bent, leaned on and gone over again with a piece of chalk that has its own thickness and gets worn"""
    from scipy import ndimage as nd
    rng = np.random.default_rng(23)
    im = np.asarray(Image.open(os.path.join(OUT, '..', 'song.png')).convert('L'), np.float32) / 255.0
    H, W = im.shape
    a = im[int(0.7008 * H) - 4:int((0.7008 + 0.0356) * H) + 4, int(0.8096 * W) - 4:int((0.8096 + 0.0722) * W) + 6]
    a = np.asarray(Image.fromarray((a * 255).astype(np.uint8)).resize((a.shape[1] * 3, a.shape[0] * 3), Image.LANCZOS), np.float32) / 255.0
    mid = thinned(a > 0.5)
    lab, n = nd.label(nd.binary_dilation(mid, iterations=3), np.ones((3, 3)))
    ys, xs = np.nonzero(mid)
    who = lab[ys, xs]
    keep = np.isin(who, [i for i in range(1, n + 1) if (who == i).sum() > 8])
    ys, xs, who = ys[keep].astype(float), xs[keep].astype(float), who[keep]
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    X, Y = (xs - x0) / (y1 - y0), (ys - y0) / (y1 - y0) - 0.5                    # in heights of the letters
    wide = (x1 - x0) / (y1 - y0)
    print('cry: %d points in %d strokes, %.2f times as wide as high' % (len(X), len(set(who)), wide))
    CW, CH, SS = 512, 256, 2
    sheet = np.zeros((6 * CH, 4 * CW), np.uint8)
    for h in range(24):
        x, y = X.copy(), Y.copy()
        for s in sorted(set(who)):                                                # every sign by itself: turned, moved, larger or smaller
            m = who == s
            cx, cy = x[m].mean(), y[m].mean()
            t, k = rng.normal(0, .075), rng.uniform(.86, 1.16)
            dx, dy = (x[m] - cx) * k, (y[m] - cy) * k * rng.uniform(.9, 1.12)
            x[m] = cx + dx * math.cos(t) - dy * math.sin(t) + rng.normal(0, .035)
            y[m] = cy + dx * math.sin(t) + dy * math.cos(t) + rng.normal(0, .035)
        for f, amp in ((1.1, .055), (2.7, .026), (6.5, .008)):                    # the arm is not steady
            p, q = rng.uniform(0, TAU, 2), rng.uniform(0, TAU, 2)
            x, y = x + amp * np.sin(f * TAU * y + p[0] + 2.1 * x) , y + amp * np.sin(f * 2.3 * x + q[0] + 1.7 * y)
        x = x + -y * rng.uniform(-.30, .42)                                       # it leans
        y = y + (x - wide / 2) * rng.normal(0, .035)                              # and climbs, or sinks
        x = (x - x.min()) / (x.max() - x.min())
        k = min((CH * .84) / (y.max() - y.min()), CW * .93 / wide * rng.uniform(.92, 1.0))
        px = CW * .035 + x * CW * .93
        py = CH * .5 + (y - (y.max() + y.min()) / 2) * k
        base = rng.choice([.022, .030, .038, .050, .064]) * CH
        worn = rng.uniform(.15, .45)
        ph = rng.uniform(0, TAU, 3)
        r = base * (1 - worn * (.5 + .5 * np.sin(px * .031 + py * .017 + ph[0])) - .16 * np.sin(px * .11 - py * .07 + ph[1]))
        L = [(px, py, r)]
        if h % 8 == 3:                                                            # a stroke under it
            t = np.linspace(0, 1, 900)
            L.append((CW * (.06 + .88 * t), CH * (.955 + .012 * np.sin(5 * t + ph[2])), base * (.9 - .4 * t)))
        if h == 13:                                                               # somebody has thought better of it
            t = np.linspace(0, 1, 900)
            L.append((CW * (.05 + .90 * t), CH * (.60 - .16 * t + .02 * np.sin(9 * t)), base * 1.1 * np.ones(900)))
        if h == 20:                                                               # and somebody has drawn a line over it and two under it
            t = np.linspace(0, 1, 900)
            for at, tilt in ((.045, .03), (.925, -.015), (.970, .008)):
                L.append((CW * (.05 + .90 * t), CH * (at + tilt * t + .006 * np.sin(6 * t + at * 40)), base * (.85 - .3 * t)))
        px, py, r = (np.concatenate([q[i] for q in L]) for i in range(3))
        B = np.ones((CH * SS, CW * SS), bool)
        R = np.zeros((CH * SS, CW * SS), np.float32)
        iy, ix = np.clip((py * SS).astype(int), 0, CH * SS - 1), np.clip((px * SS).astype(int), 0, CW * SS - 1)
        B[iy, ix], R[iy, ix] = False, r * SS
        d, (jy, jx) = nd.distance_transform_edt(B, return_indices=True)
        rag = soft(CH * SS, CW * SS, 14, rng, 2) * 1.6 + soft(CH * SS, CW * SS, 5, rng, 1) * .9      # (chalk on lime has no edge)
        ink = np.clip(R[jy, jx] - d + rag + .5, 0, 1)
        m = np.asarray(Image.fromarray((ink * 255).astype(np.uint8)).resize((CW, CH), Image.LANCZOS))
        m = m.copy()
        m[:3], m[-3:], m[:, :3], m[:, -3:] = 0, 0, 0, 0
        r0, c0 = divmod(h, 4)
        sheet[r0 * CH:(r0 + 1) * CH, c0 * CW:(c0 + 1) * CW] = m
    p = os.path.join(OUT, 'sg_cry.png')
    Image.fromarray(sheet).save(p, optimize=True)
    print('sg_cry', sheet.shape, os.path.getsize(p) // 1024, 'KB')


GILT = (218, 165, 32)


def leaves():
    """the great book in the library, open: two leaves of .62 by .84 m. Burnished paper with gold beaten into its margins; the lines stand in clouds that were left
    in a ground of gold; on the left a heading in lapis, on the right a picture (the caves of ice, after the hanging in the house's own store)"""
    from scipy.ndimage import gaussian_filter, distance_transform_edt, binary_dilation
    PX = 2000
    w, h = int(0.62 * PX), int(0.84 * PX)
    W = song_words()
    rng = np.random.default_rng(1212)
    lib = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'core', 'materials', 'patterns', 'xanadu')

    def paper(left):
        g = np.ones((h, w, 3), np.float32) * np.array([226, 208, 170], np.float32)
        g += soft(h, w, 260, rng)[..., None] * np.array([7, 8, 10], np.float32) + rng.normal(0, 2.0, (h, w, 1))
        y, x = np.mgrid[0:h, 0:w].astype(np.float32)
        out = (x if left else w - x) / PX                      # metres from the outer edge
        e = np.minimum(np.minimum(y, h - y) / PX, out)
        g -= (np.exp(-e / 0.012) * 26)[..., None] * np.array([.8, 1.0, 1.3], np.float32)
        inn = 0.62 - out
        g *= (1 - 0.30 * np.exp(-inn / 0.018))[..., None]        # the gutter
        thumb = np.exp(-(((out - 0.035) / 0.040) ** 2 + ((h - y) / PX - 0.090) ** 2 / 0.055 ** 2))
        g -= (thumb * (24 + 8 * soft(h, w, 60, rng)))[..., None] * np.array([.8, 1.0, 1.25], np.float32)
        return g

    def line(words, high, room):
        """words set side by side until the room is full, then spread to its width: a mask, 0..1"""
        k = high / 133.0
        best = None
        for _ in range(60):
            L, tot = [], 0
            for _ in range(24):
                q = W[rng.integers(len(W))]
                ww = int(q.shape[1] * k)
                if tot + ww + len(L) * 0.30 * high <= room:
                    L.append(q)
                    tot += ww
            s = (room - tot) / max(1, len(L) - 1)
            if len(L) > 1 and (best is None or abs(s - 0.38 * high) < abs(best[0] - 0.38 * high)):
                best = (s, L, tot)
        s, L, tot = best
        m = np.zeros((high, room), np.float32)
        x = 0.0
        for q in L:
            ww = int(q.shape[1] * k)
            a = np.asarray(Image.fromarray((q * 255).astype(np.uint8)).resize((ww, high), Image.LANCZOS), np.float32) / 255.0
            m[:, int(x):int(x) + ww] = np.maximum(m[:, int(x):int(x) + ww], a[:, :room - int(x)])
            x += ww + s
        return np.clip((m - 0.25) / 0.5, 0, 1)

    def over(g, m, c):
        m = m[..., None] if m.ndim == 2 else m
        return g * (1 - m) + np.asarray(c, np.float32) * m

    def flecks(g, keep, n):
        im = Image.new('L', (w, h), 0)
        d = ImageDraw.Draw(im)
        for _ in range(n):
            x, y, r = rng.uniform(0, w), rng.uniform(0, h), rng.uniform(1.0, 5.5) ** 1.15
            a = rng.uniform(0, TAU)
            d.polygon([(x + r * rng.uniform(.5, 1.2) * math.cos(a + TAU * j / 5), y + r * rng.uniform(.5, 1.2) * math.sin(a + TAU * j / 5)) for j in range(5)], fill=255)
        m = np.asarray(im, np.float32) / 255.0 * keep
        return over(g, m, GILT)

    def rules(g, x0, y0, x1, y1):
        """the frame round a page: from without a blue line, then gold between black hairs, green, gold"""
        y, x = np.mgrid[0:h, 0:w].astype(np.float32)
        d = np.maximum(np.maximum(x0 - x, x - x1), np.maximum(y0 - y, y - y1)) + 0.5      # (nought on the frame's inner edge, growing outward)
        for a, b, c in ((0, 5, GILT), (5, 7, (30, 22, 16)), (7, 12, (20, 98, 84)), (12, 14, (30, 22, 16)), (14, 27, GILT), (27, 29, (30, 22, 16)), (40, 45, (30, 58, 140))):
            g = over(g, np.clip(d - a, 0, 1) * np.clip(b - d, 0, 1), c)
        return g

    def flower(d, x, y, r, c, heart):
        for j in range(5):
            a = TAU * j / 5 + x
            d.ellipse([x + r * .62 * math.cos(a) - r * .46, y + r * .62 * math.sin(a) - r * .46, x + r * .62 * math.cos(a) + r * .46, y + r * .62 * math.sin(a) + r * .46], fill=c)
        d.ellipse([x - r * .26, y - r * .26, x + r * .26, y + r * .26], fill=heart)

    def scroll_(d, path, A, L, S):
        """along a line of points: a stem of waves L long and A high; in every half wave a tendril that rolls up, with leaves on it and a flower at its heart"""
        P_ = np.array(path, float)
        t = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P_, axis=0).T))])
        dirs = np.gradient(P_, axis=0)
        dirs /= np.hypot(dirs[:, 0], dirs[:, 1])[:, None]
        nrm_ = np.stack([-dirs[:, 1], dirs[:, 0]], 1)
        pts = P_ + nrm_ * (A * np.sin(TAU * t / L))[:, None]
        d.line([tuple(q * S) for q in pts], fill=255, width=3 * S, joint='curve')

        def leaf(x, y, a, r):
            c_, s_ = math.cos(a), math.sin(a)
            q = [(0, 0), (.35, .26), (.7, .24), (1.0, 0), (.7, -.12), (.35, -.16)]
            d.polygon([((x + (u * c_ - v * s_) * r) * S, (y + (u * s_ + v * c_) * r) * S) for u, v in q], fill=255)
        n = int(t[-1] / (L / 2))
        for i in range(n):
            j = int(np.searchsorted(t, (i + .5) * L / 2))
            if j >= len(P_):
                break
            sg = -1 if i % 2 == 0 else 1                         # (the hollow side of the wave)
            c = P_[j] + nrm_[j] * sg * A * 0.30
            R = min(A * 1.02, L * .24)
            j0 = int(np.searchsorted(t, i * L / 2))
            a0 = math.atan2(*(pts[min(j0, len(pts) - 1)] - c)[::-1])
            turn = 1.0 if (dirs[j][0] * nrm_[j][1] - dirs[j][1] * nrm_[j][0]) * sg > 0 else -1.0
            q = []
            for m in range(60):
                f = m / 59.0
                r = np.hypot(*(pts[min(j0, len(pts) - 1)] - c)) * (1 - f) + R * .30 * f
                r = min(r, R * (1.25 - .9 * f))
                an = a0 + turn * f * TAU * 1.12
                q.append((c[0] + r * math.cos(an), c[1] + r * math.sin(an)))
                if m % 9 == 5 and m < 52:
                    leaf(q[-1][0], q[-1][1], an + turn * .9, R * .42)
            d.line([(x * S, y * S) for x, y in q], fill=255, width=2 * S + 1, joint='curve')
            for p in range(7):
                an = TAU * p / 7
                x, y, r = c[0] + R * .20 * math.cos(an), c[1] + R * .20 * math.sin(an), R * .13
                d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=255)
            d.ellipse([(c[0] - R * .09) * S, (c[1] - R * .09) * S, (c[0] + R * .09) * S, (c[1] + R * .09) * S], fill=0)

    def clouds(g, x0, y0, x1, y1, mask):
        """gold between the lines, and round every word its cloud"""
        m = mask[y0:y1, x0:x1]
        dist = distance_transform_edt(m < 0.4)
        wob = soft(y1 - y0, x1 - x0, 40, rng) * 5.0
        lobes = gaussian_filter((dist < 15 + wob).astype(np.float32), 3.0)
        gold = np.clip((0.5 - lobes) * 6 + 0.5, 0, 1)
        edge = np.exp(-((lobes - 0.5) / 0.13) ** 2)
        a = g[y0:y1, x0:x1]
        a = over(a, gold, GILT)
        # small flowers on the gold, wherever there is room for one
        free = distance_transform_edt(lobes < 0.5)
        im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
        d = ImageDraw.Draw(im)
        taken = []
        for _ in range(9000):
            x, y = int(rng.integers(12, x1 - x0 - 12)), int(rng.integers(12, y1 - y0 - 12))
            if free[y, x] > 15 and all((x - p) ** 2 + (y - q) ** 2 > 46 ** 2 for p, q in taken):
                taken.append((x, y))
                flower(d, x, y, 9.5, [(158, 34, 40), (34, 66, 148), (232, 222, 200), (24, 104, 96)][len(taken) % 4], (232, 222, 200) if len(taken) % 4 != 2 else (158, 34, 40))
                a0 = rng.uniform(0, TAU)
                for s in (-1, 1):
                    q = (x + 17 * math.cos(a0 + s * .5), y + 17 * math.sin(a0 + s * .5))
                    d.ellipse([q[0] - 4.5, q[1] - 4.5, q[0] + 4.5, q[1] + 4.5], fill=(36, 84, 52))
        a = np.asarray(im, np.float32)
        a = over(a, edge * 0.75, (60, 42, 22))
        g[y0:y1, x0:x1] = a
        return g

    X0, X1 = int(0.090 * PX), int(0.550 * PX)                      # the frame, from the outer edge, on both leaves
    Y0, Y1 = int(0.085 * PX), int(0.740 * PX)
    for left in (True, False):
        g = paper(left)
        a, b = (X0, X1) if left else (w - X1, w - X0)
        keep = np.ones((h, w), np.float32)
        keep[Y0 - 50:Y1 + 50, a - 50:b + 50] = 0
        # in the margins a scroll in thin gold: a stem that swings, and out of every swing a tendril that rolls itself up round a flower
        S = 2
        im = Image.new('L', (w * S, h * S), 0)
        d = ImageDraw.Draw(im)
        mid = 40 if left else w - 40
        scroll_(d, [(mid, 30 + t * (h - 60)) for t in np.linspace(0, 1, 900)], 30, 236, S)
        scroll_(d, [(110 + t * (w - 220), h - 74) for t in np.linspace(0, 1, 800)], 42, 260, S)
        wash = np.asarray(im.resize((w, h), Image.LANCZOS), np.float32) / 255.0
        g = over(g, wash * keep * 0.80, (178, 132, 52))
        g = flecks(g, keep, 3000)
        mask = np.zeros((h, w), np.float32)
        red = np.zeros((h, w), np.float32)
        P, Hh = 88, 116
        if left:
            top = Y0 + 236                                         # beneath the heading
            col = (b - a - 34) // 2
            n = (Y1 - top) // P
            for r in range(n):
                for c in (0, 1):
                    x = a + 20 + c * (col + 34)
                    y = top + r * P - 6
                    m = line(W, Hh, col - 40)
                    part = mask if (r * 2 + c) % 9 != 4 else red
                    part[y:y + Hh, x:x + m.shape[1]] = np.maximum(part[y:y + Hh, x:x + m.shape[1]], m)
            g = clouds(g, a, top, a + col, Y1, np.maximum(mask, red))
            g = clouds(g, a + col + 34, top, b, Y1, np.maximum(mask, red))
            # between the two halves of each verse a strip of lapis
            g[top:Y1, a + col:a + col + 34] = (26, 48, 118)
            g[top:Y1, a + col:a + col + 5] = GILT
            g[top:Y1, a + col + 29:a + col + 34] = GILT
            im = Image.fromarray(np.clip(g, 0, 255).astype(np.uint8))
            d = ImageDraw.Draw(im)
            for r in range(n * 2):
                flower(d, a + col + 17, top + 22 + r * P // 2, 7, (232, 222, 200) if r % 2 else (170, 40, 44), GILT)
            # the heading: a field of lapis under a scroll, and in it a long shield of gold with one line
            hh = 220
            S = 2
            band = Image.new('L', ((b - a) * S, hh * S), 0)
            db = ImageDraw.Draw(band)
            for y in (36, hh - 36):
                scroll_(db, [(6 + t * (b - a - 12), y) for t in np.linspace(0, 1, 900)], 26, 150, S)
            bm = np.asarray(band.resize((b - a, hh), Image.LANCZOS), np.float32) / 255.0
            q = np.ones((hh, b - a, 3), np.float32) * np.array([24, 44, 116], np.float32) + soft(hh, b - a, 90, rng)[..., None] * 7
            im.paste(Image.fromarray(np.clip(over(q, bm, GILT), 0, 255).astype(np.uint8)), (a, Y0))
            d.line([(a, Y0 + hh), (b, Y0 + hh)], fill=GILT, width=9)
            cx, cy, rw, rh = (a + b) // 2, Y0 + hh // 2, (b - a) // 2 - 58, 66
            for out_, col_ in ((9, (232, 222, 200)), (5, (30, 22, 16)), (0, GILT)):      # (a shield with three lobes at either end)
                d.rectangle([cx - rw + 40 - out_, cy - rh - out_, cx + rw - 40 + out_, cy + rh + out_], fill=col_)
            for out_, col_ in ((9, (232, 222, 200)), (5, (30, 22, 16)), (0, GILT)):
                for s in (-1, 1):
                    for dx, dy, r_ in ((rw - 44, -34, 32), (rw - 44, 34, 32), (rw - 12, 0, 40)):
                        d.ellipse([cx + s * dx - r_ - out_, cy + dy - r_ - out_, cx + s * dx + r_ + out_, cy + dy + r_ + out_], fill=col_)
            d.rectangle([cx - rw + 40, cy - rh, cx + rw - 40, cy + rh], fill=GILT)
            g = np.asarray(im, np.float32).copy()
            m = line(W, 108, int(rw * 1.72))
            y, x = cy - 42, cx - m.shape[1] // 2
            halo = np.clip(gaussian_filter((binary_dilation(m > .4, iterations=4)).astype(np.float32), 1.2) * 1.4, 0, 1)
            sl = (slice(y, y + m.shape[0]), slice(x, x + m.shape[1]))
            g[sl] = over(over(g[sl], halo, (22, 34, 84)), m, (244, 236, 214))
            # and over it a crest of fine strokes that runs out into the margin
            yy = Y0 - 48
            im = Image.fromarray(np.clip(g, 0, 255).astype(np.uint8))
            d = ImageDraw.Draw(im)
            for j in range(33):
                x = a + 14 + j * (b - a - 28) / 32.0
                hgt = 34 + 40 * (1 - abs(j - 16) / 16.0) ** 1.4 + (16 if j % 4 == 0 else 0)
                d.line([(x, yy), (x, yy - hgt)], fill=(30, 58, 140), width=3)
                if j % 4 == 0:
                    flower(d, x, yy - hgt - 5, 6.5, (30, 58, 140), GILT)
                else:
                    d.ellipse([x - 3, yy - hgt * .6 - 3, x + 3, yy - hgt * .6 + 3], fill=(170, 40, 44) if j % 4 == 2 else GILT)
            g = np.asarray(im, np.float32).copy()
        else:
            pic = Image.open(os.path.join(lib, 'tapestry-caves-of-ice', 'albedo.jpg')).convert('RGB')
            pw, ph = pic.size
            pic = pic.crop((int(pw * .046), int(ph * .068), int(pw * .954), int(ph * .932)))
            pic = pic.filter(ImageFilter.MedianFilter(3)).resize((b - a, int((b - a) * pic.height / pic.width)), Image.LANCZOS)
            y0 = Y0 + 5 * P + 22                                    # five lines, the picture, and what is left for lines
            for r in range(5):
                y = Y0 + r * P + 4
                m = line(W, Hh, b - a - 44)
                part = mask if r != 2 else red
                part[y:y + Hh, a + 22:a + 22 + m.shape[1]] = np.maximum(part[y:y + Hh, a + 22:a + 22 + m.shape[1]], m)
            y1 = y0 + pic.height
            n = max(1, (Y1 - y1 - 24) // P)
            Y2 = y1 + 24 + n * P + 10
            for r in range(n):
                y = y1 + 22 + r * P
                m = line(W, Hh, b - a - 44)
                mask[y:y + Hh, a + 22:a + 22 + m.shape[1]] = np.maximum(mask[y:y + Hh, a + 22:a + 22 + m.shape[1]], m)
            g = clouds(g, a, Y0, b, y0 - 14, np.maximum(mask, red))
            g = clouds(g, a, y1 + 14, b, Y2, mask)
            a_ = np.asarray(pic, np.float32)
            l = a_.mean(2, keepdims=True)
            g[y0:y1, a:b] = np.clip((l + (a_ - l) * 1.18) * 1.06, 0, 255)
            for q in (y0 - 14, y1):
                g[q:q + 14, a:b] = GILT
                g[q + 5:q + 9, a:b] = (30, 58, 140)
            Yb = Y2
        g = over(g, mask * 0.94, (28, 20, 16))
        g = over(g, red * 0.94, (150, 30, 30))
        g = rules(g, a, Y0, b, Y1 if left else Yb)
        save('pi_leaf_a' if left else 'pi_leaf_b', g, 88)


def yard():
    """the great court's paving, 3.2 m from star to star: red = the pale lines, green = the crosses between the stars, blue = small stones at the hearts. The ground is the
    stars themselves. (Distances, not drawings: an edge is a slope two dots wide, which the shader finds again.)"""
    W, P = 1024, 3.2
    q = (np.arange(W) + 0.5) / W * P
    x, y = np.meshgrid((q + P / 2) % P - P / 2, (q + P / 2) % P - P / 2)      # (from the nearest star's middle)
    u, v = np.meshgrid(q - P / 2, q - P / 2)                                    # (from the cross's)
    star = lambda a, X, Y, t=0.0: np.minimum(np.maximum(abs(X), abs(Y)) - a, (abs(X) + abs(Y)) / math.sqrt(2) - a)
    A = P / (2 * math.sqrt(2))
    mm = P / W
    on = lambda d: np.clip(0.5 - d / (3.0 * mm), 0, 1)
    d = star(A, x, y)
    line = np.minimum(abs(d) - 0.030, abs(star(A * 0.80, x, y)) - 0.011)
    line = np.minimum(line, abs(star(0.235, x, y)) - 0.020)
    heart = star(0.165, x, y)
    # the cross's middle: a stepped square, and a small stone in it
    au, av = np.maximum(abs(u), abs(v)), np.minimum(abs(u), abs(v))
    step = np.minimum(np.maximum(au - 0.30, av - 0.10), np.maximum(au - 0.20, av - 0.20))
    line = np.minimum(line, abs(step) - 0.016)
    heart = np.minimum(heart, (abs(u) + abs(v)) / math.sqrt(2) - 0.075)
    r = on(line)
    b = on(heart) * (1 - r)
    g = on(-d) * (1 - r) * (1 - b)
    p = os.path.join(OUT, 'fl_yard.png')
    Image.fromarray((np.stack([r, g, b], -1) * 255 + 0.5).astype(np.uint8), 'RGB').save(p, optimize=True)
    print('fl_yard', W, os.path.getsize(p) // 1024, 'KB')


def sheet():
    """the pale window at the garden end of the Long Passage: alabaster in one piece, 2.9 by 4.2 metres, with the daylight behind it. In bands like the inside of a shell, honey and milk, and on it, soft, the shadow of
    the almond tree that stands before it in the garden: sharp where a twig touches the stone, and hardly there where it is a metre off"""
    from PIL import ImageFilter
    rng = np.random.default_rng(1907)
    H, W = 2100, 1450
    px = W / 2.9
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    x, y = xx / px, yy / px
    wob = .30 * soft(H, W, 520, rng, 4) + .075 * soft(H, W, 90, rng, 3)
    r = np.hypot((x - 2.15) * 1.05, (y - 3.55) * .80) + wob
    band = .5 + .5 * np.sin(r * 9.5 + 1.2 * np.sin(r * 3.1))
    fine = .5 + .5 * np.sin(r * 61 + 3 * soft(H, W, 200, rng))
    cloud = np.clip(.5 + .5 * soft(H, W, 260, rng, 4) + .10 * soft(H, W, 12, rng, 2), 0, 1)
    t = np.clip(.20 + .40 * band ** .6 + .10 * fine + .50 * cloud, 0, 1)[..., None]
    milk, honey, amber = rgb('fff4dc'), rgb('f1cd8c'), rgb('b9763a')
    a = np.where(t > .45, honey + (milk - honey) * np.clip((t - .45) / .45, 0, 1) ** .8, amber + (honey - amber) * np.clip(t / .45, 0, 1) ** 1.1)
    vein = np.abs(soft(H, W, 330, rng, 5) + .35 * soft(H, W, 60, rng, 3))
    a *= (1 - .20 * np.clip(1 - vein / .016, 0, 1) * np.clip(soft(H, W, 240, rng) + .1, 0, 1))[..., None]
    # the sky behind it: more from above and from the middle
    a *= (.74 + .30 * np.clip(1 - np.hypot((x - 1.45) / 2.1, (y - 1.3) / 3.4), 0, 1))[..., None]
    # the tree: three layers, each with its own softness
    shade = np.ones((H, W), np.float32)
    for layer, (blur, dark, n, wide) in enumerate(((26, .26, 2, 1.5), (11, .40, 2, 1.0), (4, .56, 1, .85))):
        im = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(im)
        twigs = []

        def bough(px_, py_, ang, rad, l, deep):
            m = max(5, int(l / 40))
            for q in range(m):
                ang += rng.normal(0, .11) + .018 * (1 if deep == 0 else 0)
                x1, y1 = px_ + math.cos(ang) * l / m, py_ + math.sin(ang) * l / m
                w = max(2.2, rad * (1 - .82 * q / m))
                d.line((px_, py_, x1, y1), fill=255, width=int(w * 2))
                d.ellipse((x1 - w, y1 - w, x1 + w, y1 + w), fill=255)
                if deep > 0 or q > m // 3:
                    twigs.append((px_, py_, x1, y1))
                px_, py_ = x1, y1
                if q > m // 5 and deep < 2 and rng.random() < (.46 if deep == 0 else .30):
                    bough(px_, py_, ang + (1 if rng.random() < .5 else -1) * rng.uniform(.45, .95), w * .62, l * rng.uniform(.30, .55), deep + 1)
        for k in range(n):
            bough(-40 if layer != 1 else W * (.12 + .5 * k), H * (.93 - .34 * k - .07 * layer) if layer != 1 else H + 60, -.70 - .12 * k + .16 * layer - (.45 if layer == 1 else 0), 26 * wide / (1 + .5 * k), W * (1.05 - .12 * k), 0)
        for _ in range(int(150 / wide)):
            x0, y0, x1, y1 = twigs[int(rng.integers(len(twigs)))]
            u = rng.random()
            cx, cy = x0 + (x1 - x0) * u, y0 + (y1 - y0) * u
            an = math.atan2(y1 - y0, x1 - x0) + (1 if rng.random() < .5 else -1) * rng.uniform(.3, 1.2)
            l, w = rng.uniform(34, 62) * wide, rng.uniform(7, 11) * wide
            pts = []
            for q in range(17):
                v = q / 16
                e = math.sin(math.pi * v) ** .8 * w
                pts.append((cx + math.cos(an) * l * v - math.sin(an) * e, cy + math.sin(an) * l * v + math.cos(an) * e))
            for q in range(16, -1, -1):
                v = q / 16
                e = -math.sin(math.pi * v) ** .8 * w
                pts.append((cx + math.cos(an) * l * v - math.sin(an) * e, cy + math.sin(an) * l * v + math.cos(an) * e))
            d.polygon(pts, fill=255)
        m = np.asarray(im.filter(ImageFilter.GaussianBlur(blur)), np.float32) / 255
        shade *= 1 - dark * m
    a = a * (np.array([1, 1, 1], np.float32) * shade[..., None] + np.array([.02, .05, .11], np.float32) * (1 - shade[..., None]))
    save('gl_sheet', a, 91)


MAKE = {
    'fl_yard': yard,
    'pi_pips': pips, 'pi_vale': vale, 'pi_hop': hop, 'pi_kids': kids, 'sg_lines': written, 'sg_cry': cry, 'pi_leaf': leaves,
    'pi_fallen': fallen,
    'rg_eye': rug_eye, 'rg_river': rug_river, 'rg_andes': rug_andes, 'rg_still': rug_still, 'bd_tent': band_tent,
    'gl_flame': lambda: window('gl_flame', [(WINE, 1.0), (RUBY, 1.4), (AMBER, 2.2), (HONEY, 2.6), (CLEAR, 1.1)], [(WINE, 2), (RUBY, 2), (AMBER, 1), ('3a0c14', 2)], 21),
    'gl_river': lambda: window('gl_river', [(AMBER, 0.5), (COBALT, 1.8), (TEAL, 1.6), (SKY, 1.4), (AQUA, 1.9), (CLEAR, 1.2)], [(COBALT, 3), ('0c1c50', 3), (TEAL, 1), (SKY, .6)], 22),
    'gl_tree': lambda: window('gl_tree', [(RUBY, 0.5), (GREEN, 1.8), (OLIVE, 1.9), (HONEY, 1.8), (CLEAR, 1.3)], [('0e3a26', 3), (GREEN, 2), (OLIVE, 1), (AMBER, .5)], 23),
    'gl_rose_warm': lambda: rose('gl_rose_warm', [(WINE, 1.6), (RUBY, 2.0), (AMBER, 2.2), (HONEY, 1.8), (CLEAR, 1.8)], 31),
    'gl_rose_cool': lambda: rose('gl_rose_cool', [('0c1c50', 1.6), (COBALT, 2.4), (TEAL, 1.6), (SKY, 1.4), (AQUA, 1.4), (CLEAR, 1.8)], 32),
    'gl_wheel': lambda: rose('gl_wheel', None, 41, 24, (0.13, 0.27, 0.42, 0.57, 0.71, 0.84), 3072, 7.5, (0.965, 0.60), 0.055, 2, EIGHT),
    'sd_silk': standard, 'gl_sheet': sheet, 'gl_orosi': orosi, 'gl_peye': bullseye, 'gl_moss': moss, 'sg_hands': hands, 'pi_giant': globe, 'pi_lantern': lantern, 'pi_peak': peak, 'pi_notes': notes, 'gl_notes': pasted, 'gl_halves': halves, 'gl_fives': fives, 'pi_thrown': thrown, 'gl_hide': calf, 'sh_orchard': orchard, 'pi_covers': covers, 'pi_roll': rolled,
    'pi_vase': lambda: scroll('pi_vase', 1.0, 2.0, (14, 32, 25), (184, 140, 66), (18, 24, 20), (112, 116, 66), 51, [(196, 178, 140), (122, 42, 32)], 768),
}

if __name__ == '__main__':
    for q in (sys.argv[1:] or MAKE):
        (debts if q == 'debts' else MAKE[q])()
