#!/usr/bin/env python3
"""What is painted in the great arches of the Hall of the Decree (cd_z_decree.gd _jambs; shaders/cd_fresco.gdshader): two flowering trees (tr_almond.png), and the scroll that runs
over the trees and round under the arch (tr_scroll.png, .64 x 1.12 m, joining itself on every side).

A cypress, which is always the same, and wound round it an almond in flower, which is not: the old pair of the plain's painters. Only the paint is drawn. What has none (alpha 0) is
the wall's ground, and that takes the hour of the vault over it: rose by the door, night by the throne. Two panels side by side in one picture, so that no arch has the same tree twice.
And the flowers that the walls of the Pleasure Dome had before it was done in black and white (tr_carn.png, .62 x .84 m, joining itself; cd_house.gd behind).

    cd godot/citadel/tools && python3 make_trees.py [almond] [scroll] [carn]
"""
import math, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from make_borders import leaf as curl

W, H = 1024, 1688          # one panel
S = 2                      # drawn twice as large and brought down


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def rgb(c, a=255):
    return tuple(int(max(0, min(255, v))) for v in c) + (a,)


class Panel:
    def __init__(self, seed):
        self.r = random.Random(seed)
        self.im = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, c):
        self.d.polygon([(x * S, y * S) for x, y in pts], fill=rgb(c))

    def line(self, pts, w, c):
        """a stroke that thins: a round brush set down along pts, w its breadth at the beginning and the end"""
        n = len(pts)
        for i in range(n - 1):
            (x0, y0), (x1, y1) = pts[i], pts[i + 1]
            m = max(1, int(math.hypot(x1 - x0, y1 - y0) / 1.5))
            for j in range(m):
                t = (i + j / m) / (n - 1)
                r = (w[0] + (w[1] - w[0]) * t) * 0.5
                x, y = x0 + (x1 - x0) * j / m, y0 + (y1 - y0) * j / m
                self.d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=rgb(c))

    def leaf(self, x, y, a, l, c, fat=0.34):
        """a lancet leaf from its foot, with the light on one half"""
        ux, uy = math.cos(a), math.sin(a)
        left, right = [], []
        for i in range(9):
            t = i / 8
            b = l * fat * 0.5 * math.sin(math.pi * t ** 0.8)
            left.append((x + ux * l * t - uy * b, y + uy * l * t + ux * b))
            right.append((x + ux * l * t + uy * b, y + uy * l * t - ux * b))
        mid = [(x, y), (x + ux * l, y + uy * l)]
        self.poly(left + right[::-1], c)
        self.poly(left + mid[::-1], mix(c, (235, 232, 170), 0.20))

    def flower(self, x, y, r, tone, turn=None, side=1.0):
        """five petals, each with a notch at its end, drawn as one sees them: some from in front, some leaning away (side < 1)"""
        turn = self.r.random() * 7 if turn is None else turn
        lean = self.r.random() * math.pi
        cl, sl = math.cos(lean), math.sin(lean)

        def put(px, py):
            u, v = px * cl + py * sl, (-px * sl + py * cl) * side
            return (x + u * cl - v * sl, y + u * sl + v * cl)
        for j in range(5):
            a = turn + math.tau * j / 5
            c = mix(tone, (255, 255, 255), 0.20 * self.r.random())
            pts = []
            for i in range(17):
                t = i / 16 * math.tau
                q = r * (0.52 + 0.46 * math.cos(t))
                b = r * 0.36 * math.sin(t) * (0.72 + 0.28 * math.cos(t))
                if i == 0:
                    q -= r * 0.10
                pts.append(put(math.cos(a) * q - math.sin(a) * b, math.sin(a) * q + math.cos(a) * b))
            self.poly(pts, mix(c, (120, 50, 66), 0.32))
            inner = []
            for (qx, qy) in pts:
                mx, my = put(math.cos(a) * r * 0.55, math.sin(a) * r * 0.55)
                inner.append((mx + (qx - mx) * 0.86, my + (qy - my) * 0.86))
            self.poly(inner, c)
            b0, b1 = put(math.cos(a) * r * 0.10, math.sin(a) * r * 0.10), put(math.cos(a) * r * 0.55, math.sin(a) * r * 0.55)
            self.line([b0, b1], (r * 0.13, r * 0.02), mix(tone, (176, 44, 74), 0.62))
        for j in range(9):
            a = turn + math.tau * j / 9
            e = put(math.cos(a) * r * 0.30, math.sin(a) * r * 0.30)
            self.line([put(0, 0), e], (r * 0.03, r * 0.03), (150, 62, 60))
            self.d.ellipse([(e[0] - r * 0.055) * S, (e[1] - r * 0.055) * S, (e[0] + r * 0.055) * S, (e[1] + r * 0.055) * S], fill=rgb((214, 166, 54)))

    def bud(self, x, y, a, r, tone):
        self.leaf(x, y, a, r * 1.5, mix(tone, (190, 60, 90), 0.4), 0.7)
        self.leaf(x, y, a + 0.4, r * 0.8, (96, 104, 52), 0.5)
        self.leaf(x, y, a - 0.4, r * 0.8, (96, 104, 52), 0.5)


def smooth(pts, n=10):
    out = []
    for i in range(len(pts) - 1):
        p0, p1, p2, p3 = pts[max(0, i - 1)], pts[i], pts[i + 1], pts[min(len(pts) - 1, i + 2)]
        for j in range(n):
            t = j / n
            out.append(tuple(0.5 * (2 * p1[k] + (p2[k] - p0[k]) * t + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t * t + (3 * p1[k] - p0[k] - 3 * p2[k] + p3[k]) * t ** 3) for k in (0, 1)))
    return out + [pts[-1]]


def cypress(p, cx, foot, top, half):
    """a flame of overlapping sprays, darker at the edge, lighter to the left of the middle"""
    r = p.r
    p.line([(cx, foot + 6), (cx, foot - 70)], (20, 14), (74, 52, 36))
    f = foot - 44

    def breadth(t):      # widest at a third of its height, and from there a long point: a flame that stands quite still
        return half * min(1.0, 0.20 + 5.2 * t) ** 0.8 * (1.0 - max(0.0, (t - 0.26) / 0.74) ** 1.55) + 1.5

    def lean(t):
        return cx + 9.0 * math.sin(math.pi * 1.3 * t) * t
    edge = [(lean(i / 60) - breadth(i / 60), f + (top - f) * i / 60) for i in range(61)] + [(lean(i / 60) + breadth(i / 60), f + (top - f) * i / 60) for i in range(60, -1, -1)]
    p.poly(edge, (18, 46, 36))
    rows = 74
    for i in range(rows):
        t = (i + 0.5) / rows
        y = f + (top - f) * t
        b = breadth(t)
        m = max(2, int(b / 9))
        for j in range(-m, m + 1):
            x = lean(t) + b * 0.94 * j / m + r.uniform(-3, 3)
            u = j / m
            light = max(0.0, 1.0 - abs(u + 0.34) * 1.5)
            c = mix((22, 54, 40), (92, 128, 70), 0.75 * light * (0.6 + 0.4 * r.random()))
            p.leaf(x, y + r.uniform(-3, 3), -math.pi / 2 + u * 0.55 + r.uniform(-0.1, 0.1), 25 + 9 * r.random(), c, 0.36)


def almond(p, cx, foot, top, half, tone, hand, between):
    """the trunk goes round the cypress nearly twice. What springs from it where it is behind is drawn first, then the cypress (`between`), then what is before it"""
    r = p.r
    turns = 1.85
    trunk = []
    for i in range(121):
        t = i / 120
        a = hand * (math.tau * turns * t) + (0.35 if hand > 0 else math.pi - 0.35)
        rad = half * (0.50 + 0.78 * math.sin(math.pi * min(1, t * 1.02)) ** 0.8) * (1.0 - 0.52 * t) + 8
        trunk.append((cx + math.cos(a) * rad + 90 * hand * (1 - t) ** 6, foot + (top - foot) * (t ** 0.94), math.sin(a), t))
    runs, run = [], []
    for q in trunk:
        if q[2] > -0.30 or q[3] < 0.06:
            run.append(q)
        elif run:
            runs.append(run)
            run = []
    if run:
        runs.append(run)
    bark, lit = (86, 58, 44), (150, 112, 84)
    kept = []
    boughs = [[], []]
    want = {-1: [], 1: []}      # (what is wanted is a crown on both sides, from the knee to the top)
    n = 11
    for s in (-1, 1):
        for j in range(n):
            want[s].append((j + 0.5 + r.uniform(-0.22, 0.22) + (0.25 if s > 0 else 0.0)) / n)
    for s in (-1, 1):
        for v in want[s]:
            i = min(range(121), key=lambda q: abs(trunk[q][3] - (0.10 + 0.86 * v)) * 6 + (0.0 if (trunk[q][0] - cx) * s > -half * 0.25 else 0.5))
            x, y, dep, t = trunk[i]
            boughs[0 if dep < 0.0 else 1].append((x, y, t, s))

    def flowers(group):
        twigs = []
        for x, y, t, side in group:
            reach = 372 * (0.50 + 0.50 * math.sin(math.pi * (0.12 + 0.80 * t))) * r.uniform(0.80, 1.0)
            lim = W * 0.5 - 104
            ex = max(cx - lim, min(cx + lim, x + side * reach))
            ey = max(100, y - reach * r.uniform(0.16, 0.50) + 40 * t)
            mid = (x + (ex - x) * 0.5, y + (ey - y) * 0.30 + 22)
            b = smooth([(x, y), mid, (ex, ey)], 18)
            p.line(b, (12 * (1 - t) + 6, 2.5), bark)
            twigs.append(b)
            grow(b, twigs, 5)
        dress(twigs)

    def grow(b, twigs, every):
        lim = W * 0.5 - 104
        up = -1
        for j in range(4, len(b) - 3, every):
            ax, ay = b[j]
            up = -up
            a = math.atan2(b[j + 1][1] - ay, b[j + 1][0] - ax) + up * r.uniform(0.6, 1.15)
            l = r.uniform(46, 98)
            tx, ty = max(cx - lim, min(cx + lim, ax + math.cos(a) * l)), max(98, min(foot - 60, ay + math.sin(a) * l - 12))
            tw = smooth([(ax, ay), ((ax + tx) / 2 + 6, (ay + ty) / 2 + 6), (tx, ty)], 8)
            p.line(tw, (5, 2), bark)
            twigs.append(tw)

    def dress(twigs):
        spots = []
        for tw in twigs:
            for j in range(3, len(tw), 3):
                x, y = tw[j]
                a = math.atan2(tw[j][1] - tw[j - 1][1], tw[j][0] - tw[j - 1][0])
                for s in (-1, 1):
                    if r.random() < 0.46:
                        g = mix((74, 100, 46), (150, 162, 82), r.random())
                        p.leaf(x, y, a + s * r.uniform(0.5, 1.1), r.uniform(20, 36), g, 0.30)
                if r.random() < 0.52:
                    spots.append((x + r.uniform(-9, 9), y + r.uniform(-9, 9)))
            x, y = tw[-1]
            a = math.atan2(tw[-1][1] - tw[-2][1], tw[-1][0] - tw[-2][0])
            p.bud(x, y, a, 12, tone)
            if r.random() < 0.7:
                spots.append((x, y))
        r.shuffle(spots)
        mine = []
        for x, y in spots:
            if all(math.hypot(x - q[0], y - q[1]) > 31 for q in kept + mine):
                mine.append((x, y))
        for x, y in mine:
            p.flower(x, y, r.uniform(17, 27), tone, side=r.choice([1.0, 1.0, 0.8, 0.55]))
        kept.extend(mine)

    flowers(boughs[0])
    between()
    for run in runs:
        t0, t1 = run[0][3], run[-1][3]
        w = (34 * (1 - t0) ** 0.9 + 6, 34 * (1 - t1) ** 0.9 + 6)
        p.line([(q[0], q[1]) for q in run], w, bark)
        p.line([(q[0] - w[0] * 0.17, q[1] - 1) for q in run], (w[0] * 0.30, w[1] * 0.30), lit)
    flowers(boughs[1])
    return kept


def ground(p, foot):
    """a bank of small stones, and what flowers at the foot of trees in the painters' gardens: tulips, irises, a few of them"""
    r = p.r
    for i in range(26):
        x = 96 + (W - 192) * (i + 0.5) / 26 + r.uniform(-8, 8)
        q = r.uniform(18, 34)
        y = foot + 20 + r.uniform(-4, 10)
        c = mix((150, 134, 118), (92, 108, 122), r.random())
        pts = [(x + math.cos(math.tau * j / 9) * q * r.uniform(0.85, 1.1), y + math.sin(math.tau * j / 9) * q * 0.62 * r.uniform(0.85, 1.1)) for j in range(9)]
        p.poly(pts, mix(c, (30, 26, 30), 0.45))
        p.poly([(x + (u - x) * 0.86 - 2, y + (v - y) * 0.84 - 2) for u, v in pts], c)
    for i in range(15):
        x = 104 + (W - 208) * (i + 0.5) / 15 + r.uniform(-14, 14)
        if abs(x - W / 2) < 60:
            continue
        h = r.uniform(74, 138)
        y0 = foot + 14
        bend = r.uniform(-16, 16)
        st = smooth([(x, y0), (x + bend * 0.3, y0 - h * 0.5), (x + bend, y0 - h)], 10)
        p.line(st, (4, 3), (84, 108, 54))
        for s in (-1, 1):
            p.leaf(x, y0 - 4, -math.pi / 2 + s * r.uniform(0.25, 0.5), h * r.uniform(0.6, 0.85), mix((62, 96, 52), (118, 142, 72), r.random()), 0.16)
        ex, ey = st[-1]
        if i % 3:
            c = [(176, 40, 34), (206, 120, 34), (196, 72, 92)][i % 3]
            for a, l in ((-0.42, 34), (0.42, 34), (0.0, 38)):
                p.leaf(ex, ey + 6, -math.pi / 2 + a, l, mix(c, (250, 220, 150), 0.10 if a else 0.22), 0.55)
        else:
            c = (86, 82, 168)
            for a in (-1.9, 1.9, -0.9, 0.9, 0.0):
                p.leaf(ex, ey, -math.pi / 2 + a, 30, mix(c, (220, 214, 240), 0.35 if abs(a) < 1 else 0.05), 0.48)
            p.leaf(ex, ey, math.pi / 2, 14, (214, 170, 60), 0.4)


def bird(p, x, y, s, c):
    """a small bird on a bough, from the side"""
    p.poly([(x - 30 * s, y + 6), (x - 10 * s, y - 7), (x + 12 * s, y - 9), (x + 20 * s, y - 1), (x + 8 * s, y + 9), (x - 8 * s, y + 9)], c)
    p.poly([(x - 30 * s, y + 6), (x - 58 * s, y + 20), (x - 50 * s, y + 25), (x - 14 * s, y + 9)], mix(c, (20, 20, 30), 0.35))
    p.d.ellipse([(x + 13 * s - 9) * S, (y - 19) * S, (x + 13 * s + 9) * S, (y - 1) * S], fill=rgb(mix(c, (255, 240, 210), 0.15)))
    p.poly([(x + 20 * s, y - 13), (x + 31 * s, y - 9), (x + 20 * s, y - 7)], (206, 150, 50))
    p.leaf(x + 8 * s, y - 3, math.pi - 0.25 if s > 0 else 0.25, 34, mix(c, (24, 30, 60), 0.45), 0.36)


def border(p):
    """two lines and between them a stem with leaves, as round a page"""
    line = (232, 220, 190)
    for e, w in ((14, 3.0), (66, 3.0)):
        q = [(e, e), (W - e, e), (W - e, H - e), (e, H - e), (e, e)]
        for i in range(4):
            p.line([q[i], q[i + 1]], (w, w), line)
    m = 40
    runs = [((m, m), (W - m, m)), ((W - m, m), (W - m, H - m)), ((W - m, H - m), (m, H - m)), ((m, H - m), (m, m))]
    for a, b in runs:
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        n = round((L - 60) / 84)
        ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L
        pts = []
        for i in range(n * 12 + 1):
            t = 30 + (L - 60) * i / (n * 12)
            v = 10 * math.sin(math.pi * i / 12)
            pts.append((a[0] + ux * t - uy * v, a[1] + uy * t + ux * v))
        p.line(pts, (2.6, 2.6), line)
        for i in range(n):
            j = i * 12 + 6
            x, y = pts[j]
            s = 1 if i % 2 else -1
            dirn = math.atan2(ux * s, -uy * s)
            along = math.atan2(uy, ux)
            for da, l in ((0.0, 17), (0.75, 14), (-0.75, 14)):
                p.leaf(x, y, dirn + da + math.pi, l, line, 0.42)
            p.leaf(x, y, along + (2.4 if s > 0 else -2.4), 15, (200, 160, 84), 0.4)


def panel(seed, hand, tone, birds):
    p = Panel(seed)
    foot = H - 176
    cx = W / 2
    ground(p, foot)
    kept = almond(p, cx, foot, 128, 112, tone, hand, lambda: cypress(p, cx, foot, 96, 112))
    p.r.shuffle(kept)
    for c, s in birds:
        for x, y in kept:
            if 200 < y < H * 0.62 and abs(x - cx) > 130 and 150 < x < W - 150:
                bird(p, x, y - 20, s, c)
                kept.remove((x, y))
                break
    border(p)
    return p.im.resize((W, H), Image.LANCZOS)


def scroll():
    """a vine that climbs in long bows, and in every bow a coil with a flower at its end. Every vine does the same at the same height: were one the other's reflection, two coils would
    look at one like two eyes. The picture is one vine wide (.64 m) and joins itself on every side"""
    TX, TY = 512, 896
    im = Image.new('RGBA', (TX * S, TY * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cream, pale, gold, rose, deep = (238, 227, 198), (214, 200, 166), (200, 160, 84), (226, 170, 148), (150, 116, 62)

    def poly(pts, c):
        for ox in (-TX, 0, TX):
            for oy in (-TY, 0, TY):
                d.polygon([((x + ox) * S, (y + oy) * S) for x, y in pts], fill=rgb(c))

    def disc(x, y, r, c):
        for ox in (-TX, 0, TX):
            for oy in (-TY, 0, TY):
                d.ellipse([(x + ox - r) * S, (y + oy - r) * S, (x + ox + r) * S, (y + oy + r) * S], fill=rgb(c))

    def line(pts, w0, w1, c):
        n = len(pts)
        for i in range(n - 1):
            m = max(1, int(math.dist(pts[i], pts[i + 1]) / 1.2))
            for j in range(m):
                disc(pts[i][0] + (pts[i + 1][0] - pts[i][0]) * j / m, pts[i][1] + (pts[i + 1][1] - pts[i][1]) * j / m, (w0 + (w1 - w0) * i / n) / 2, c)

    def two(x, y, a, l, w, bend, c):      # a leaf in two halves: the one in the light and the one in the shade, a thin vein of the wall between them
        out = curl(x, y, a, l, w, bend)
        n = len(out) // 2
        a_, b_ = out[:n], out[n:][::-1]
        mid = [((p[0] + q[0]) / 2, (p[1] + q[1]) / 2) for p, q in zip(a_, b_)]
        off = lambda side: [(m[0] + (q[0] - m[0]) * 0.10, m[1] + (q[1] - m[1]) * 0.10) for m, q in zip(mid, side)]
        poly(a_ + off(a_)[::-1], c)
        poly(b_ + off(b_)[::-1], mix(c, deep, 0.30))
    xc, amp, n = TX * 0.5, 84.0, 448
    stem = [(xc + amp * math.sin(math.tau * i / n), TY * (1 - i / n)) for i in range(n + 1)]
    line(stem[::3] + [stem[-1]], 9, 9, cream)
    way = lambda i: math.atan2(stem[(i + 1) % n][1] - stem[(i - 1) % n][1] - (TY if stem[(i + 1) % n][1] - stem[(i - 1) % n][1] > TY / 2 else 0), stem[(i + 1) % n][0] - stem[(i - 1) % n][0])
    for j in range(2):
        up = 1 if j == 0 else -1      # (first the stem leans to the right, and the coil lies on its left)
        cx, cy = xc - up * 72, TY * (1 - (0.25 + 0.5 * j)) - 10
        i0 = int(n * (0.25 + 0.5 * j - 0.205)) % n
        x0, y0 = stem[i0]
        while y0 < cy:
            y0 += TY
        a0 = math.atan2(y0 - cy, x0 - cx)
        R, d0 = 158.0, math.hypot(x0 - cx, y0 - cy)
        coil = []
        for i in range(150):
            t = i / 149
            a = a0 + up * t * math.tau * 1.55
            q = 1 - (1 - min(1, t * 3.4)) ** 2
            r = d0 * (1 - q) + q * R * (1 - 0.74 * max(0.0, t - 0.10) / 0.90)
            coil.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
        line(coil, 8, 5, cream)
        i, m = 16, 0
        while i < 138:
            x, y = coil[i]
            a = math.atan2(coil[i + 1][1] - coil[i - 1][1], coil[i + 1][0] - coil[i - 1][0])
            big = 1 - 0.50 * i / 150
            if m % 2 == 0:
                two(x, y, a - up * 1.12, 98 * big, 44 * big, up * 1.05, gold if m % 4 == 0 else cream)
            else:
                two(x, y, a + up * 1.02, 62 * big, 30 * big, -up * 0.85, cream if m % 4 == 1 else rose)
            i += 9 if i < 70 else 11
            m += 1
        fx, fy = coil[-1]
        for i in range(8):
            a = math.tau * (i + 0.5) / 8
            two(fx + math.cos(a) * 7, fy + math.sin(a) * 7, a, 34, 20, 0.0, cream if i % 2 else rose)
        disc(fx, fy, 9, gold)
        disc(fx, fy, 4, deep)
    for i in range(14, n, 28):      # up the stem, right and left
        x, y = stem[i]
        s_ = 1 if (i // 28) % 2 else -1
        two(x, y, way(i) + s_ * 1.02, 66, 28, -s_ * 0.80, (gold, cream, rose)[(i // 28) % 3])
    a = np.asarray(im)[..., 3]
    rng = random.Random(4)
    for y in range(20, TY, 47):      # three drops wherever the wall is still empty
        for x in range(20, TX, 47):
            x1, y1 = x + rng.uniform(-7, 7), y + rng.uniform(-7, 7)
            if all(a[int((y1 + math.sin(math.tau * k / 12) * q) % TY) * S, int((x1 + math.cos(math.tau * k / 12) * q) % TX) * S] == 0 for k in range(12) for q in (3, 13, 24)):
                for k in range(3):
                    b = math.tau * k / 3 - math.pi / 2
                    disc(x1 + math.cos(b) * 6.5, y1 + math.sin(b) * 6.5, 3.4, pale if (x + y) % 3 else gold)
    return im.resize((TX, TY), Image.LANCZOS)


def almonds():
    a = panel(5, 1, (232, 146, 160), [((58, 96, 150), 1), ((226, 210, 176), -1)])
    b = panel(12, -1, (250, 242, 232), [((214, 158, 52), -1), ((40, 118, 112), 1)])
    im = Image.new('RGBA', (W * 2, H), (0, 0, 0, 0))
    im.paste(a, (0, 0))
    im.paste(b, (W, 0))
    return im


def carn():
    """red flowers, each with a gold heart, standing in rows on their stems between long bent leaves, each row half a step along: the walls of a pleasure house"""
    TX, TY = 832, 1120
    im = Image.new('RGBA', (TX * S, TY * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    red, dark, light = (178, 40, 32), (104, 20, 22), (214, 92, 70)
    gold, leaf_, pale, white = (200, 160, 84), (46, 98, 66), (118, 150, 92), (238, 230, 212)
    rng = random.Random(9)

    def poly(pts, c):
        for ox in (-TX, 0, TX):
            for oy in (-TY, 0, TY):
                d.polygon([((x + ox) * S, (y + oy) * S) for x, y in pts], fill=rgb(c))

    def disc(x, y, r, c):
        for ox in (-TX, 0, TX):
            for oy in (-TY, 0, TY):
                d.ellipse([(x + ox - r) * S, (y + oy - r) * S, (x + ox + r) * S, (y + oy + r) * S], fill=rgb(c))

    def line(pts, w0, w1, c):
        n = len(pts)
        for i in range(n - 1):
            m = max(1, int(math.dist(pts[i], pts[i + 1]) / 1.5))
            for j in range(m):
                disc(pts[i][0] + (pts[i + 1][0] - pts[i][0]) * j / m, pts[i][1] + (pts[i + 1][1] - pts[i][1]) * j / m, (w0 + (w1 - w0) * i / n) / 2, c)

    def petal(x, y, a, l, w, c):      # narrow at its foot, its end broad and cut in teeth
        ux, uy = math.cos(a), math.sin(a)
        pts = []
        for i in range(8):
            t = i / 7
            pts.append((l * t * 0.88, -w * (0.10 + 0.90 * t ** 1.5) / 2))
        k = 5
        for i in range(k * 2 + 1):
            b = -0.5 + i / (k * 2)
            pts.append((l * (0.90 + 0.10 * math.cos(b * 2.4) - (0.055 if i % 2 else 0.0)), w * b))
        for i in range(8):
            t = 1 - i / 7
            pts.append((l * t * 0.88, w * (0.10 + 0.90 * t ** 1.5) / 2))
        at = lambda px, py: (x + ux * px - uy * py, y + uy * px + ux * py)
        poly([at(*q) for q in pts], dark)
        poly([at(q[0] * 0.965, q[1] * 0.90) for q in pts], c)
        for b in (-0.24, 0.0, 0.24):
            line([at(l * 0.34, w * b * 0.4), at(l * 0.80, w * b)], 1.6, 3.6, mix(c, dark, 0.45))

    def head(x, y, a, s):      # seen from the side, as one draws a carnation
        for n, l, w, sp, c in ((9, 150, 62, 1.42, mix(red, dark, 0.30)), (8, 122, 56, 1.16, red), (6, 92, 48, 0.84, mix(red, light, 0.45)), (4, 60, 34, 0.50, light)):
            order = sorted(range(n), key=lambda i: -abs(i - (n - 1) / 2))
            for i in order:
                b = -sp + 2 * sp * i / (n - 1)
                petal(x, y, a + b, l * s * (1 - 0.10 * abs(b)), w * s, c)
        ux, uy = math.cos(a), math.sin(a)
        drop = [(6, 0), (14, -11), (28, -15), (42, -9), (56, 0), (42, 9), (28, 15), (14, 11)]      # its heart, a drop of gold (a ring with a dot in it would be an eye)
        poly([(x + (ux * q[0] - uy * q[1]) * s, y + (uy * q[0] + ux * q[1]) * s) for q in drop], gold)
        for i in range(9):
            b = -1.1 + 2.2 * i / 8
            disc(x + ux * 27 * s + math.cos(a + b) * 30 * s, y + uy * 27 * s + math.sin(a + b) * 30 * s, 3.4 * s, gold)
        cup = [(-46, -7), (-30, -15), (-6, -19), (8, -17), (0, -8), (10, 0), (0, 8), (8, 17), (-6, 19), (-30, 15), (-46, 7)]
        poly([(x + (ux * q[0] - uy * q[1]) * s, y + (uy * q[0] + ux * q[1]) * s) for q in cup], leaf_)

    def long_leaf(x, y, a, l, w, bend):      # a reed's leaf, two-coloured, its point bent over
        o = curl(x, y, a, l, w, bend)
        n = len(o) // 2
        a_, b_ = o[:n], o[n:][::-1]
        mid = [((p[0] + q[0]) / 2, (p[1] + q[1]) / 2) for p, q in zip(a_, b_)]
        poly(a_ + mid[::-1], pale)
        poly(b_ + mid[::-1], leaf_)
        line(mid[1:-1], 2.4, 1.2, gold)

    for j in range(2):
        cx, foot = TX * (0.25 + 0.5 * j), TY * (0.985 if j == 0 else 0.485)
        hand = 1 if j == 0 else -1
        stem = smooth([(cx - hand * 6, foot), (cx + hand * 26, foot - 130), (cx - hand * 14, foot - 270), (cx + hand * 6, foot - 372)], 14)
        for q in ((0.10, -1, 330, 58, 1.25), (0.06, 1, 372, 64, -1.35), (0.40, 1, 200, 40, -1.5), (0.44, -1, 176, 36, 1.45)):
            x, y = stem[int(q[0] * (len(stem) - 1))]
            long_leaf(x, y, -math.pi / 2 + q[1] * hand * 0.62, q[2], q[3], q[4] * hand)
        line(stem, 9, 7, leaf_)
        for t, sd, l in ((0.30, -1, 128), (0.52, 1, 118)):      # two buds that have shown their colour
            x, y = stem[int(t * (len(stem) - 1))]
            a = -math.pi / 2 + sd * hand * 1.02
            e = (x + math.cos(a) * l, y + math.sin(a) * l)
            m = (x + math.cos(a + sd * hand * 0.35) * l * 0.55, y + math.sin(a + sd * hand * 0.35) * l * 0.55)
            way = smooth([(x, y), m, e], 10)
            line(way, 6, 5, leaf_)
            b = math.atan2(e[1] - m[1], e[0] - m[0]) - sd * hand * 0.5
            for k_ in (-0.34, 0.34, 0.0):
                petal(e[0], e[1], b + k_, 50, 26, red if k_ else light)
            poly([(e[0] + math.cos(b) * q[0] - math.sin(b) * q[1], e[1] + math.sin(b) * q[0] + math.cos(b) * q[1]) for q in ((-20, -5), (-4, -13), (24, -13), (14, 0), (24, 13), (-4, 13), (-20, 5))], leaf_)
        head(stem[-1][0], stem[-1][1], -math.pi / 2 + hand * 0.10, 1.0)
    a = np.asarray(im)[..., 3]
    n = 0
    for tall in (1, 0):      # sprigs with three white flowers wherever the wall is still empty, and between them three drops of gold
        for y in range(16, TY, 34):
            for x in range(16, TX, 34):
                x1, y1 = x + rng.uniform(-6, 6), y + rng.uniform(-6, 6)
                if not all(a[int((y1 + math.sin(math.tau * k / 14) * q) % TY) * S, int((x1 + math.cos(math.tau * k / 14) * q) % TX) * S] == 0 for k in range(14) for q in ((4, 20, 38, 52) if tall else (3, 13, 24))):
                    continue
                n += 1
                if tall:
                    lean = rng.uniform(-0.25, 0.25)
                    for k, (b, l) in enumerate(((-0.62, 34), (0.62, 34), (0.0, 46))):
                        e = (x1 + math.sin(b + lean) * l, y1 + 26 - math.cos(b + lean) * l)
                        line([(x1, y1 + 26), (x1 + math.sin(b * 0.4 + lean) * l * 0.5, y1 + 26 - l * 0.5), e], 3.4, 2.4, pale)
                        b0 = rng.random() * 7
                        for i in range(5):
                            disc(e[0] + math.cos(b0 + math.tau * i / 5) * 7.6, e[1] + math.sin(b0 + math.tau * i / 5) * 7.6, 5.0, white)
                        disc(e[0], e[1], 3.4, gold)
                    poly(curl(x1, y1 + 22, 0.15, 24, 11, -0.9), leaf_)
                    poly(curl(x1, y1 + 22, math.pi - 0.15, 24, 11, 0.9), leaf_)
                else:
                    for k in range(3):
                        b = math.tau * k / 3 - math.pi / 2
                        disc(x1 + math.cos(b) * 6.0, y1 + math.sin(b) * 6.0, 3.2, gold)
                a = np.asarray(im)[..., 3]
    return im.resize((TX, TY), Image.LANCZOS)


def save(im, out):
    # the colour of what is not painted runs on from what is, so that no dark seam shows where the picture is made small
    q = np.asarray(im).astype(np.float32) / 255.0
    al = q[..., 3:4]
    pre = q[..., :3] * al
    big, wt = pre.copy(), al.copy()
    for rad in (2, 4, 8, 16, 32):
        g = lambda m: np.stack([np.asarray(Image.fromarray((m[..., c] * 255).clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(rad)), np.float32) / 255 for c in range(m.shape[2])], -1)
        gp, gw = g(pre), g(al)
        need = wt < 0.02
        big = np.where(need, gp, big)
        wt = np.where(need, gw, wt)
    col = np.where(al > 0.02, q[..., :3], big / np.maximum(wt, 1e-3))
    col = np.where(wt < 1e-3, 0.5, col)
    Image.fromarray((np.concatenate([col.clip(0, 1), al], -1) * 255 + 0.5).astype(np.uint8), 'RGBA').save(out, optimize=True)
    print(out, im.size, 'painted %.2f' % al.mean())


if __name__ == '__main__':
    for name in sys.argv[1:] or ['almond', 'scroll', 'carn']:
        save({'almond': almonds, 'scroll': scroll, 'carn': carn}[name](), '../data/art/tr_%s.png' % name)
