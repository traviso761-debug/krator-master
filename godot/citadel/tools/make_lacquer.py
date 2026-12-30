#!/usr/bin/env python3
"""What is painted on the doors of the house (cd_doors.gd; shaders/cd_fresco.gdshader with a gloss): flowering plants, each alone on its ground, as the painters of
the plain set them in a border: a bank with a little grass, one plant that has grown where it liked, a line of gold round it. Six of them side by side, each three
times: tall, for the long field of a leaf; square, a sprig of it in a ring of eight bows, for the field below; and lying, for the narrow one above. Only the paint is
drawn: what has none (alpha 0) is the lacquer, and its colour is that of the room behind the door.

    cd godot/citadel/tools && python3 make_lacquer.py          writes ../data/art/tr_lac.png (2304 x 1488)
"""
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from make_borders import leaf as curl
from make_trees import mix, rgb, smooth, save

U = 768                                      # a cell's breadth while it is drawn; two and a half times as high as broad, or square, or half as high
TALL, SQ, LOW = 1824, 768, 384
S = 2
GOLD = (200, 160, 84)
UP = -math.pi / 2


class Pen:
    def __init__(p, h, seed):
        p.h = h
        p.r = random.Random(seed)
        p.im = Image.new('RGBA', (U * S, h * S), (0, 0, 0, 0))
        p.d = ImageDraw.Draw(p.im)

    def poly(p, pts, c):
        p.d.polygon([(x * S, y * S) for x, y in pts], fill=rgb(c))

    def disc(p, x, y, r, c):
        p.d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=rgb(c))

    def line(p, pts, w0, w1, c):
        n = len(pts)
        for i in range(n - 1):
            m = max(1, int(math.dist(pts[i], pts[i + 1]) / 1.4))
            for j in range(m):
                p.disc(pts[i][0] + (pts[i + 1][0] - pts[i][0]) * j / m, pts[i][1] + (pts[i + 1][1] - pts[i][1]) * j / m, (w0 + (w1 - w0) * i / n) / 2, c)

    def leaf(p, x, y, a, l, w, bend, c, dark):
        """two halves, one in the light, a vein between them"""
        o = curl(x, y, a, l, w, bend)
        n = len(o) // 2
        a_, b_ = o[:n], o[n:][::-1]
        mid = [((u[0] + v[0]) / 2, (u[1] + v[1]) / 2) for u, v in zip(a_, b_)]
        p.poly(a_ + mid[::-1], c)
        p.poly(b_ + mid[::-1], mix(c, dark, 0.45))
        p.line(mid[1:-1], 2.6, 1.2, mix(c, dark, 0.75))

    def petal(p, x, y, a, l, w, c, dark, tip=1.0, bend=0.0, veins=3, cut=0.0):
        """from its foot: `tip` 1 pointed, 0 round; cut: a notch at its end"""
        left, right = [], []
        for i in range(15):
            t = i / 14
            b = a + bend * t
            q = math.sin(math.pi * t ** (0.78 if tip < 0.5 else 0.62)) ** (0.72 if tip < 0.5 else 1.0) if 0 < t < 1 else 0.0
            m = w * 0.5 * q
            e = l * t * (1.0 - (cut if t > 0.93 else 0.0))
            left.append((x + math.cos(b) * e - math.sin(b) * m, y + math.sin(b) * e + math.cos(b) * m))
            right.append((x + math.cos(b) * e + math.sin(b) * m, y + math.sin(b) * e - math.cos(b) * m))
        o = left + right[::-1]
        cx, cy = sum(q[0] for q in o) / len(o), sum(q[1] for q in o) / len(o)
        p.poly(o, mix(c, dark, 0.70))
        p.poly([(cx + (u - cx) * 0.90, cy + (v - cy) * 0.93) for u, v in o], c)
        half = [((u[0] + v[0]) / 2, (u[1] + v[1]) / 2) for u, v in zip(left, right)]
        p.poly([(cx + (u - cx) * 0.84, cy + (v - cy) * 0.90) for u, v in left + half[::-1]], mix(c, (255, 250, 236), 0.16))
        for k in range(veins):
            s = (k - (veins - 1) / 2) / max(1, veins - 1) * 1.2 if veins > 1 else 0.0
            pts = []
            for i in range(2, 11):
                m, u, v = half[i], left[i], right[i]
                q = u if s > 0 else v
                pts.append((m[0] + (q[0] - m[0]) * abs(s), m[1] + (q[1] - m[1]) * abs(s)))
            p.line(pts, 3.0, 1.0, mix(c, dark, 0.45))

    def stem(p, pts, w0, w1, c):
        q = smooth(pts, 16)
        p.line(q, w0 + 3, w1 + 2, mix(c, (30, 40, 20), 0.55))
        p.line(q, w0, w1, c)
        return q


# ---------------------------------------------------------------- the flowers, from the side as one draws them; a: which way they look
def iris(p, x, y, a, s, C):
    c, d, pale = C['c'], C['d'], C['l']
    for b, bend in ((-1.95, -0.85), (1.95, 0.85)):
        p.petal(x, y, a + b * 0.62, 128 * s, 78 * s, c, d, 0.0, bend * 1.15)
    for b in (-0.42, 0.42, 0.0):
        p.petal(x, y, a + b, 138 * s, 74 * s, pale if b == 0 else mix(pale, c, 0.45), d, 0.0, -b * 0.7)
    p.petal(x, y - 4 * s * math.sin(-a), a + math.pi - 0.16, 120 * s, 84 * s, mix(c, d, 0.18), d, 0.0, 0.22)
    p.petal(x, y, a + math.pi - 0.14, 62 * s, 17 * s, C['h'], mix(C['h'], d, 0.4), 1.0, 0.12, 0)


def tulip(p, x, y, a, s, C):
    c, d = C['c'], C['d']
    for b in (-0.30, 0.30):
        p.petal(x, y, a + b, 146 * s, 70 * s, mix(c, d, 0.42), d, 1.0, -b * 0.8, 1)
    for b in (-0.52, 0.52):
        p.petal(x, y, a + b, 138 * s, 66 * s, mix(c, d, 0.12), d, 1.0, -b * 1.35, 1)
    p.petal(x, y, a, 142 * s, 88 * s, c, d, 1.0, 0.0, 3)
    p.petal(x, y, a, 60 * s, 30 * s, C['h'], mix(C['h'], d, 0.3), 1.0, 0.0, 0)


def lily(p, x, y, a, s, C):      # a white one that hangs its head to the side, its trumpet toward one
    c, d = C['c'], C['d']
    for b in (-1.02, 1.02, -0.58, 0.58):
        p.petal(x, y, a + b, 150 * s, 50 * s, mix(c, d, 0.10), d, 1.0, b * 0.85, 1)
    p.petal(x, y, a, 146 * s, 62 * s, c, d, 1.0, 0.10, 3)
    for b in (-0.34, -0.12, 0.10, 0.32):
        e = (x + math.cos(a + b) * 112 * s, y + math.sin(a + b) * 112 * s)
        p.line([(x + math.cos(a + b) * 30 * s, y + math.sin(a + b) * 30 * s), e], 3.4, 2.6, mix(C['h'], c, 0.35))
        p.leaf(e[0], e[1], a + b + 1.5, 15 * s, 10 * s, 0.0, C['h'], d)


def rose(p, x, y, a, s, C):
    c, d, l = C['c'], C['d'], C['l']
    t0 = p.r.random() * 7
    for n, r, w, q in ((7, 92, 86, 0.28), (6, 68, 70, 0.10), (5, 46, 54, 0.0)):
        for j in range(n):
            t = t0 + math.tau * j / n
            p.petal(x + math.cos(t) * 6 * s, y + math.sin(t) * 6 * s, t, r * s, w * s, mix(mix(c, l, 0.10 * (7 - n)), d, q), d, 0.0, 0.25, 1, 0.05)
        t0 += 0.55
    for j in range(4):      # its heart is shut: three petals wound over one another
        t = t0 + 1.7 * j
        p.petal(x - math.cos(t) * 15 * s, y - math.sin(t) * 15 * s, t, 40 * s, 32 * s, mix(l, c, 0.3 + 0.12 * j), d, 0.0, 0.9, 0)


def crown(p, x, y, a, s, C):      # a crown imperial: a tuft of leaves, and under it a ring of bells
    c, d = C['c'], C['d']
    for j in range(9):
        b = -1.15 + 2.3 * j / 8
        p.leaf(x, y, UP + b, (150 - 34 * abs(b)) * s, 20 * s, b * 0.5, mix(C['g'], (150, 170, 90), 0.25 * (j % 3) / 2), (30, 48, 26))
    for b in (-1.30, 1.30, -0.72, 0.72, 0.0):
        e = (x + math.sin(b) * 88 * s, y + (18 + 20 * math.cos(b)) * s)
        p.line(smooth([(x, y + 4 * s), ((x + e[0]) / 2, y - 10 * s), e], 8), 6 * s, 5 * s, C['g'])
        w = math.pi / 2 - b * 0.18
        for k in (-0.44, 0.44, 0.0):
            p.petal(e[0], e[1], w + k, 104 * s, 46 * s, mix(c, d, 0.30) if k else c, d, 0.6, k * 0.35, 1)
        p.line([(e[0] + math.cos(w) * 96 * s, e[1] + math.sin(w) * 96 * s), (e[0] + math.cos(w) * 124 * s, e[1] + math.sin(w) * 124 * s)], 5 * s, 7 * s, C['h'])


def peony(p, x, y, a, s, C):      # half open, from the side
    c, d, l = C['c'], C['d'], C['l']
    for n, r, w, sp, q in ((7, 118, 82, 1.45, 0.42), (6, 112, 78, 1.02, 0.24), (5, 100, 72, 0.66, 0.10), (3, 84, 62, 0.34, 0.0)):
        order = sorted(range(n), key=lambda i: -abs(i - (n - 1) / 2))
        for i in order:
            b = -sp + 2 * sp * i / (n - 1)
            p.petal(x, y, a + b, r * s * (1 - 0.10 * abs(b)), w * s, mix(mix(l, c, 0.4), d, q), d, 0.0, -b * 0.42, 1, 0.04)


def bud(p, x, y, a, s, C):
    for b in (-0.22, 0.22, 0.0):
        p.petal(x, y, a + b, 74 * s, 34 * s, mix(C['c'], C['d'], 0.35 if b else 0.1), C['d'], 1.0, -b, 0)
    for b in (-0.5, 0.5):
        p.leaf(x - math.cos(a) * 6 * s, y - math.sin(a) * 6 * s, a + b, 44 * s, 18 * s, -b, C['g'], (30, 48, 26))


G1, G2 = (74, 112, 62), (108, 134, 74)
PLANT = [
    dict(f=iris, c=(84, 82, 170), d=(28, 24, 78), l=(150, 142, 206), h=(214, 166, 54), g=G1, blade=1),
    dict(f=tulip, c=(186, 44, 36), d=(84, 14, 20), l=(220, 110, 80), h=(214, 166, 54), g=G2, blade=1),
    dict(f=lily, c=(240, 234, 218), d=(128, 120, 108), l=(250, 248, 240), h=(206, 128, 44), g=G1, blade=0),
    dict(f=rose, c=(206, 98, 116), d=(112, 26, 52), l=(240, 178, 176), h=(214, 166, 54), g=G1, blade=0),
    dict(f=crown, c=(212, 112, 38), d=(120, 40, 20), l=(236, 170, 90), h=(232, 206, 130), g=G2, blade=1),
    dict(f=peony, c=(214, 212, 206), d=(96, 98, 106), l=(238, 238, 234), h=(200, 160, 84), g=(150, 156, 158), blade=0),
]


def green(C, r):
    if C['g'][2] > 140:
        return mix(C['g'], (206, 208, 206), 0.6 * r.random()), (70, 74, 80)
    return mix(C['g'], (150, 166, 92), 0.55 * r.random()), (26, 46, 30)


def frame(p, e=26):
    w, h = U, p.h
    q = [(e, e), (w - e, e), (w - e, h - e), (e, h - e), (e, e)]
    for i in range(4):
        p.line([q[i], q[i + 1]], 7, 7, GOLD)
    for x, y, sx, sy in ((e, e, 1, 1), (w - e, e, -1, 1), (w - e, h - e, -1, -1), (e, h - e, 1, -1)):      # a quarter of a rosette in each corner
        b = math.atan2(sy, sx)
        for k in (-0.52, 0.52, 0.0):
            p.leaf(x + sx * 10, y + sy * 10, b + k, 74 if k == 0 else 60, 26, -k * 0.9, GOLD, (120, 84, 34))


def fill(p, step):
    """wherever the ground is still empty, in rows as on a brocade, each row half a step along: a small plant in gold with one flower; and between them three drops"""
    a = np.asarray(p.im)[..., 3]

    def free(x, y, q):
        return all(a[min(p.h - 1, max(0, int(y + math.sin(math.tau * k / 16) * e))) * S, min(U - 1, max(0, int(x + math.cos(math.tau * k / 16) * e))) * S] == 0 for k in range(16) for e in q)
    n = max(2, round((U - 110) / step))
    dx = (U - 110) / n
    dy = dx * 0.92
    m = max(1, round((p.h - 120) / dy))
    dy = (p.h - 120) / m
    for big in (1, 0):
        for i in range(m + 1 if big else m * 2 + 1):
            for k in range(n + 1 if big else n * 2 + 1):
                x = 55 + dx * ((k + (0.5 if i % 2 else 0.0)) if big else k * 0.5 + 0.25)
                y = 60 + dy * (i if big else i * 0.5)
                if not (62 < x < U - 62 and 62 < y < p.h - 62) or not free(x, y, (4, 22, 40) if big else (3, 12, 21)):
                    continue
                if big:
                    p.line([(x, y + 27), (x + 1.5, y + 10), (x, y - 6)], 3.6, 2.8, GOLD)
                    for sd in (1, -1):
                        p.poly(curl(x, y + 23, UP + sd * 0.95, 26, 10, sd * 0.75), GOLD)
                    for b in (-0.62, 0.62, 0.0):
                        p.poly(curl(x, y - 4, UP + b, 23 if b else 27, 12, -b * 0.5), GOLD)
                else:
                    for q in range(3):
                        t = UP + math.tau * q / 3
                        p.disc(x + math.cos(t) * 5.6, y + math.sin(t) * 5.6, 3.4, GOLD)


def tall(j):
    C = PLANT[j]
    p = Pen(TALL, 40 + j)
    r = p.r
    foot = TALL - 236
    hand = 1 if j % 2 == 0 else -1
    cx = U / 2 - hand * 14
    # the bank it stands on
    dark = (26, 46, 30) if C['g'][2] < 140 else (70, 74, 80)
    for i in range(34):
        x = 92 + (U - 184) * (i + 0.5) / 34 + r.uniform(-8, 8)
        t = (x - U / 2) / (U / 2 - 80)
        y = foot + 58 + 46 * t * t + r.uniform(-4, 6)
        g, dk = green(C, r)
        for k in range(3):
            p.leaf(x, y, UP + r.uniform(-0.55, 0.55), r.uniform(34, 78) * (1.1 - 0.5 * abs(t)), 11, r.uniform(-0.5, 0.5), g, dk)
    # its own leaves from the ground
    for i in range(8 if C['blade'] else 5):
        sd = 1 if i % 2 else -1
        g, dk = green(C, r)
        l = r.uniform(330, 560) if C['blade'] else r.uniform(150, 250)
        a, w, bend = UP + sd * (0.12 + 0.10 * i), 46 if C['blade'] else 74, sd * r.uniform(0.35, 0.95)
        while any(not 58 < q[0] < U - 58 for q in curl(cx + sd * (8 + 5 * i), foot + 56, a, l, w, bend)):      # (it stays within its frame)
            l *= 0.94
        p.leaf(cx + sd * (8 + 5 * i), foot + 56, a, l, w, bend, g, dk)
    main = p.stem([(cx, foot + 60), (cx + hand * 26, foot - 260), (cx - hand * 22, foot - 640), (cx + hand * 16, foot - 1010), (cx + hand * 6, 372)], 17, 10, green(C, r)[0])
    at = lambda t: main[int(t * (len(main) - 1))]
    for t, sd, l, up, s, kind in ((0.30, -1, 246, 0.90, 0.86, 1), (0.46, 1, 250, 0.98, 0.96, 1), (0.62, -1, 232, 0.86, 0.90, 1), (0.77, 1, 190, 0.70, 0.72, 0), (0.15, 1, 222, 0.92, 0.74, 0)):
        sd *= hand
        t += r.uniform(-0.045, 0.045)
        l *= r.uniform(0.84, 1.06)
        s *= r.uniform(0.86, 1.08)
        kind = kind if t > 0.55 or r.random() > 0.25 else 0
        x, y = at(t)
        a = UP + sd * up
        m = (x + math.cos(a + sd * 0.30) * l * 0.55, y + math.sin(a + sd * 0.30) * l * 0.55)
        e = (x + math.cos(a) * l, y + math.sin(a) * l - 40)
        w = p.stem([(x, y), m, e], 10, 7, green(C, r)[0])
        for q in (0.35, 0.68):
            g, dk = green(C, r)
            u = w[int(q * (len(w) - 1))]
            p.leaf(u[0], u[1], a + sd * (0.7 if q < 0.5 else -0.8), 84 * s, 32 * s, (0.4 if q < 0.5 else -0.4) * sd, g, dk)
        look = math.atan2(e[1] - m[1], e[0] - m[0]) - sd * 0.42
        if kind:
            C['f'](p, e[0], e[1], look, s, C)
        else:
            bud(p, e[0], e[1], look, s * 1.15, C)
    for i, t in enumerate((0.09, 0.22, 0.38, 0.54, 0.69, 0.84)):      # leaves up the stem, right and left
        x, y = at(t)
        sd = (1 if i % 2 else -1) * hand
        g, dk = green(C, r)
        l = (190 if C['blade'] else 150) * (1.05 - 0.45 * t)
        p.leaf(x, y, UP + sd * 0.72, l, (30 if C['blade'] else 58), sd * 0.7, g, dk)
    C['f'](p, main[-1][0], main[-1][1], UP + hand * 0.06, 1.16, C)
    frame(p)
    fill(p, 92)
    return p.im.resize((U // 2, TALL // 2), Image.LANCZOS)


def square(j):
    C = PLANT[j]
    p = Pen(SQ, 60 + j)
    r = p.r
    c = U / 2
    ring = []
    for i in range(241):      # eight bows
        t = math.tau * i / 240
        q = 284 + 26 * abs(math.sin(4 * t)) ** 0.7
        ring.append((c + math.cos(t + math.pi / 8) * q, c + math.sin(t + math.pi / 8) * q))
    p.line(ring, 7, 7, GOLD)
    st = p.stem([(c - 150, c + 196), (c - 70, c + 96), (c - 20, c + 40), (c + 6, c + 22)], 13, 9, green(C, r)[0])
    for q, sd, l in ((0.12, 1, 190), (0.30, -1, 170), (0.52, 1, 172), (0.70, -1, 132)):
        u = st[int(q * (len(st) - 1))]
        g, dk = green(C, r)
        p.leaf(u[0], u[1], -0.80 + sd * 1.02, l, 34 if C['blade'] else 60, sd * 0.85, g, dk)
    u = st[int(0.42 * (len(st) - 1))]
    w = p.stem([u, (u[0] + 96, u[1] + 30), (u[0] + 176, u[1] - 8)], 9, 7, green(C, r)[0])
    bud(p, w[-1][0], w[-1][1], -0.62, 1.05, C)
    y0 = c + (6 if C['f'] is not crown else -34)
    C['f'](p, c + 6, y0, -1.18 if C['f'] is not crown else UP, 1.12, C)
    frame(p)
    fill(p, 92)
    return p.im.resize((U // 2, SQ // 2), Image.LANCZOS)


def low(j):
    C = PLANT[j]
    p = Pen(LOW, 80 + j)
    r = p.r
    y = LOW / 2
    st = p.stem([(96, y + 60), (230, y - 26), (390, y + 28), (540, y - 24), (672, y - 52)], 11, 7, green(C, r)[0])
    for q, sd in ((0.10, -1), (0.24, 1), (0.40, -1), (0.60, 1), (0.76, -1), (0.88, 1)):
        u = st[int(q * (len(st) - 1))]
        g, dk = green(C, r)
        p.leaf(u[0], u[1], sd * 0.85, 108, 30 if C['blade'] else 44, -sd * 0.7, g, dk)
    bud(p, st[-1][0], st[-1][1], -0.35, 0.8, C)
    u = st[int(0.50 * (len(st) - 1))]
    C['f'](p, u[0] - 10, u[1] + (18 if C['f'] is not crown else -58), UP + 0.2 if C['f'] is not crown else UP, 0.86, C)
    frame(p)
    fill(p, 92)
    return p.im.resize((U // 2, LOW // 2), Image.LANCZOS)


if __name__ == '__main__':
    n = len(PLANT)
    im = Image.new('RGBA', (U // 2 * n, (TALL + SQ + LOW) // 2), (0, 0, 0, 0))
    for j in range(n):
        im.paste(tall(j), (U // 2 * j, 0))
        im.paste(square(j), (U // 2 * j, TALL // 2))
        im.paste(low(j), (U // 2 * j, (TALL + SQ) // 2))
    save(im, '../data/art/tr_lac.png')
