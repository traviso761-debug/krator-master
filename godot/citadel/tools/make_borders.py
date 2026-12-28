#!/usr/bin/env python3
"""The borders of the citadel's tiled walls (2026-12-27). A dado of tile is a carpet on a wall: it has a border and four corners, and it ends where a door begins. Four strips, each
of square tiles of 16 cm, glazed and painted, with the scroll of the enamelled lamps (tools/make_lamps.py) run along them; the picture is one strip .64 m long and .16 m high and
above it the corner's tile. As a man at a kiln gets them: no two tiles of quite one blue, a crack here and there, the joint a hair of grey lime.
python3 godot/citadel/tools/make_borders.py [name...]     writes godot/citadel/data/art/bo_<name>.jpg (1024 x 512: the strip below, corner tiles above)
python3 godot/citadel/tools/make_borders.py steps         the risers of the steps up from the town (cd_steps.gd), eight strips one under the other: rs_steps.jpg (1024 x 2048)"""
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
TAU = 2 * math.pi
W, H, S = 1024, 256, 3
WHITE, OCHRE, TURQ, COBALT, NIGHT = (232, 226, 206), (196, 138, 44), (34, 134, 140), (24, 52, 134), (17, 28, 74)
GREEN, RED, PLUM, BLACK, CREAM = (30, 96, 66), (134, 36, 28), (74, 26, 50), (24, 22, 26), (222, 206, 164)
# ground, the stem, its leaves, the flower's petals and heart, the lines along the edges
KIND = {
    'blue': (COBALT, WHITE, (TURQ, WHITE, TURQ), (OCHRE, RED), (WHITE, NIGHT, OCHRE)),
    'turq': (TURQ, WHITE, (NIGHT, WHITE, NIGHT), (WHITE, OCHRE), (WHITE, NIGHT, OCHRE)),
    'white': (WHITE, COBALT, (TURQ, COBALT, GREEN), (RED, OCHRE), (COBALT, WHITE, TURQ)),
    'plum': (PLUM, CREAM, (OCHRE, CREAM, TURQ), (CREAM, OCHRE), (CREAM, BLACK, OCHRE)),
}
# the seven waters from the top, and the white of the eighth
STEPS = {
    'violet': ((66, 38, 100), CREAM, (OCHRE, CREAM, TURQ), (WHITE, OCHRE), (CREAM, (34, 20, 58), OCHRE)),
    'azure': (COBALT, WHITE, (TURQ, WHITE, TURQ), (OCHRE, RED), (WHITE, NIGHT, OCHRE)),
    'teal': ((20, 104, 112), WHITE, (NIGHT, WHITE, NIGHT), (WHITE, OCHRE), (WHITE, NIGHT, OCHRE)),
    'leaf': ((28, 84, 58), CREAM, (OCHRE, WHITE, OCHRE), (WHITE, RED), (CREAM, (14, 44, 34), OCHRE)),
    'gold': ((172, 124, 40), (70, 30, 22), (GREEN, WHITE, GREEN), (WHITE, RED), (WHITE, (70, 30, 22), GREEN)),
    'saffron': ((158, 82, 28), CREAM, (NIGHT, CREAM, TURQ), (WHITE, RED), (CREAM, (64, 26, 20), TURQ)),
    'crimson': ((122, 28, 30), CREAM, (OCHRE, CREAM, TURQ), (WHITE, OCHRE), (CREAM, (52, 12, 18), OCHRE)),
    'pearl': (WHITE, COBALT, (TURQ, COBALT, GREEN), (RED, OCHRE), (COBALT, WHITE, TURQ)),
}


class Sheet:
    def __init__(s, w, h, ground):
        s.w, s.h = w, h
        s.im = Image.new('RGB', (w * S, h * S), ground)
        s.d = ImageDraw.Draw(s.im)

    def poly(s, pts, c):
        for o in (-s.w, 0, s.w):
            s.d.polygon([((x + o) * S, y * S) for x, y in pts], fill=c)

    def line(s, pts, c, w):
        for o in (-s.w, 0, s.w):
            q = [((x + o) * S, y * S) for x, y in pts]
            s.d.line(q, fill=c, width=max(1, round(w * S)), joint='curve')
            for x, y in (q[0], q[-1]):
                r = w * S / 2
                s.d.ellipse((x - r, y - r, x + r, y + r), fill=c)

    def disc(s, x, y, r, c):
        for o in (-s.w, 0, s.w):
            s.d.ellipse(((x + o - r) * S, (y - r) * S, (x + o + r) * S, (y + r) * S), fill=c)


def leaf(x, y, a, l, w, bend=0.5):
    out = []
    for side in (1, -1):
        for i in (range(0, 13) if side > 0 else range(12, -1, -1)):
            t = i / 12
            b = a + bend * t
            m = side * w * math.sin(math.pi * t ** 0.8) * 0.5
            out.append((x + math.cos(b) * l * t - math.sin(b) * m, y + math.sin(b) * l * t + math.cos(b) * m))
    return out


def flower(s, x, y, r, petal, heart, n=8):
    for i in range(n):
        t = TAU * i / n
        for q in (1, -1):
            s.poly([(x, y)] + [(x + math.cos(t + q * 0.34 * math.sin(math.pi * i2 / 8) ** 0.8) * r * i2 / 8, y + math.sin(t + q * 0.34 * math.sin(math.pi * i2 / 8) ** 0.8) * r * i2 / 8) for i2 in range(1, 9)], petal)
    s.disc(x, y, r * 0.30, heart)
    s.disc(x, y, r * 0.13, petal)


def strip(kind):
    ground, stem, leaves, (petal, heart), (e1, e2, e3) = KIND[kind]
    s = Sheet(W, H, ground)
    y = H / 2
    high = H - 72.0
    n = 2
    amp = high * 0.36
    pts = [(W * i / 720, y + amp * math.sin(TAU * n * i / 720)) for i in range(721)]
    s.line(pts, stem, 6.5)
    way = lambda i: math.atan2(pts[min(i + 2, 720)][1] - pts[max(i - 2, 0)][1], pts[min(i + 2, 720)][0] - pts[max(i - 2, 0)][0])
    for j in range(2 * n):
        up = 1 if j % 2 else -1      # (the bow this coil fills opens upward or downward)
        # it leaves the stem before the bow and runs round it into its middle, where it flowers
        i0 = int(720 * (j + 0.06) / (2 * n))
        x0, y0 = pts[i0]
        cx, cy = W * (j + 0.52) / (2 * n), y + up * high * 0.045
        R = high * 0.37
        a0 = math.atan2(y0 - cy, x0 - cx)
        coil = [(x0, y0)]
        for i in range(1, 80):
            t = i / 79
            a = a0 + up * t * TAU * 0.86
            r = math.hypot(x0 - cx, y0 - cy) * (1 - min(1, t * 5)) + min(1, t * 5) * R * (1 - 0.30 * t)
            coil.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
        s.line(coil, stem, 5)
        for m, i in enumerate(range(14, 76, 8)):
            x, yy = coil[i]
            a = math.atan2(coil[i + 1][1] - coil[i - 1][1], coil[i + 1][0] - coil[i - 1][0])
            out = m % 3 != 2
            s.poly(leaf(x, yy, a + up * (-0.80 if out else 0.95), R * (0.50 if out else 0.34), R * (0.23 if out else 0.17), up * (0.45 if out else -0.4)), leaves[m % 3])
        flower(s, cx, cy, R * 0.50, petal if j % 2 else leaves[1], heart)
    for j in range(2 * n):      # leaves in pairs along the stem, and a bud where it crosses the middle
        for q in (0.30, 0.44, 0.58, 0.74, 0.90):
            i = int(720 * (j + q) / (2 * n))
            x, yy = pts[i]
            up = 1 if j % 2 else -1
            s.poly(leaf(x, yy, way(i) - up * 0.95, high * 0.16, high * 0.075, up * 0.3), leaves[(int(q * 10) + j) % 3])
        x = W * j / (2 * n)
        a = way(int(720 * j / (2 * n)))
        for q in (1, -1):
            for t in (-0.55, 0.0, 0.55):
                s.poly(leaf(x + q * high * 0.10, y - q * high * 0.27 * (1 if j % 2 else -1), math.atan2(-(1 if j % 2 else -1), 0.55) * q + (0 if q > 0 else math.pi) * 0 + t, high * 0.15, high * 0.07, 0.0), petal if t == 0 else leaves[0])
    three(s, ground, petal, 11)
    edges(s, W, (e1, e2, e3), False)
    return s.im.resize((W, H), Image.LANCZOS)


def three(s, ground, c, seed):
    """three small drops wherever the ground is still empty"""
    rng = np.random.default_rng(seed)
    px = s.im.load()
    for y in range(52, H - 44, 12):
        for x in range(8, W, 14):
            x1, y1 = x + rng.uniform(-3, 3), y + rng.uniform(-2, 2)
            if all(px[int((x1 + math.cos(TAU * k / 10) * q) % s.w * S), int(min(s.h - 1, max(0, y1 + math.sin(TAU * k / 10) * q)) * S)] == ground for k in range(10) for q in (5, 10, 14)):
                for k in range(3):
                    a = TAU * k / 3 - math.pi / 2
                    s.disc(x1 + math.cos(a) * 4.6, y1 + math.sin(a) * 4.6, 2.6, c)


def edges(s, w, e, all_round):
    for y0, y1, c in ((0, 10, e[1]), (10, 24, e[0]), (24, 31, e[1]), (31, 36, e[2])):
        s.d.rectangle((0, y0 * S, s.w * S, y1 * S), fill=c)
        s.d.rectangle((0, (s.h - y1) * S, s.w * S, (s.h - y0) * S), fill=c)
    if all_round:
        for i, (y0, y1, c) in enumerate(((0, 10, e[1]), (10, 24, e[0]), (24, 31, e[1]), (31, 36, e[2]))):
            s.d.rectangle((y0 * S, y0 * S, y1 * S, (s.h - y0) * S), fill=c)
            s.d.rectangle(((s.w - y1) * S, y0 * S, (s.w - y0) * S, (s.h - y0) * S), fill=c)


def corner(kind, j):
    ground, stem, leaves, (petal, heart), e = KIND[kind]
    s = Sheet(H, H, ground)
    c = H / 2
    for i in range(8):
        a = TAU * (i + 0.5) / 8
        s.poly(leaf(c + math.cos(a) * 20, c + math.sin(a) * 20, a, H * 0.37, H * 0.13, 0.0), leaves[i % 2])
    flower(s, c, c, H * 0.19, petal, heart, 8 if j % 2 else 12)
    for i in range(8):
        a = TAU * i / 8
        r = H * (0.31 if i % 2 == 0 else 0.42)
        s.disc(c + math.cos(a) * r, c + math.sin(a) * r, 7, stem)
    edges(s, H, e, True)
    return s.im.resize((H, H), Image.LANCZOS)


def fired(im, seed):
    """what the kiln does: each tile its own strength of colour, the glaze pooled and thin by turns, a crack, a chip; and the joints"""
    rng = np.random.default_rng(seed)
    a = np.asarray(im).astype(np.float32) / 255
    h, w = a.shape[:2]
    noise = np.zeros((h, w), np.float32)
    for n, k in ((6, 0.5), (14, 0.3), (50, 0.2)):
        q = Image.fromarray((rng.random((max(2, n * h // w), n)) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        noise += (np.asarray(q).astype(np.float32) / 255 - 0.5) * k
    a *= (1 + 0.24 * noise)[..., None]
    t = 256
    for y in range(0, h, t):
        for x in range(0, w, t):
            g = rng.uniform(-1, 1)
            tone = np.array([1 + 0.05 * g + rng.uniform(-0.04, 0.04), 1 + 0.05 * g, 1 + 0.05 * g + rng.uniform(-0.04, 0.04)], np.float32)
            a[y:y + t, x:x + t] *= tone
    m = Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(m)
    for y in range(0, h, t):
        for x in range(0, w, t):
            for q in ((x, y, x + t, y), (x, y, x, y + t)):
                d.line(q, fill=255, width=5)
            if rng.random() < 0.3:      # a crack from edge to edge
                p = [(x + rng.uniform(0, t), y)]
                for i in range(1, 7):
                    p.append((p[-1][0] + rng.uniform(-22, 22), y + t * i / 6))
                d.line(p, fill=120, width=1)
            if rng.random() < 0.45:      # a chip at a corner
                cx, cy = x + rng.choice([4, t - 4]), y + rng.choice([4, t - 4])
                r = rng.uniform(4, 11)
                d.ellipse((cx - r, cy - r * 0.7, cx + r, cy + r * 0.7), fill=255)
    m = np.asarray(m.filter(ImageFilter.GaussianBlur(0.8))).astype(np.float32)[..., None] / 255
    a = a * (1 - m) + np.array([0.52, 0.48, 0.41], np.float32) * m
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))


def steps():
    KIND.update(STEPS)
    im = Image.new('RGB', (W, len(STEPS) * H))
    for j, kind in enumerate(STEPS):
        im.paste(strip(kind), (0, j * H))
    fired(im, 91).save(os.path.join(OUT, 'rs_steps.jpg'), quality=93)
    print('rs_steps.jpg')


def main():
    if sys.argv[1:] == ['steps']:
        return steps()
    for i, kind in enumerate(sys.argv[1:] or list(KIND)):
        im = Image.new('RGB', (W, 2 * H))
        for j in range(4):
            im.paste(corner(kind, j), (j * H, 0))
        im.paste(strip(kind), (0, H))
        fired(im, 40 + list(KIND).index(kind)).save(os.path.join(OUT, 'bo_%s.jpg' % kind), quality=93)
        print('bo_%s.jpg' % kind)


if __name__ == '__main__':
    main()
