#!/usr/bin/env python3
"""The enamel on the citadel's hanging lamps (2026-12-27): honey-coloured glass blown thin and painted, as the great mosque lamps are: lobes from the foot, a belly of cobalt with a
stem that divides left clear in it and rosettes of red, green and gold between, a shoulder of small leaves, and round the neck another stem on gold. Where there is no enamel the
flame comes through; the cobalt lets a little through and is blue; the gold lets nothing through. One turn of the lamp, its lip at the top:
python3 godot/citadel/tools/make_lamps.py     writes godot/citadel/data/art/la_mosque.png (RGB the colour, A how much of the light comes through),
and ja_blue.jpg, a white jar painted in one blue (the Room of Gifts)"""
import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
TAU = 2 * math.pi
W, H, S = 1024, 640, 3
# colour, and how much light it lets through
GLASS = ((238, 206, 150), 255)
BLUE = ((22, 40, 128), 120)
GOLD = ((206, 150, 58), 10)
RED = ((150, 30, 24), 130)
GREEN = ((38, 108, 74), 130)
WHITE = ((240, 234, 216), 175)
TURQ = ((40, 142, 150), 135)


class Sheet:
    def __init__(s):
        s.im = Image.new('RGBA', (W * S, H * S), GLASS[0] + (GLASS[1],))
        s.d = ImageDraw.Draw(s.im)

    def poly(s, pts, c, turn=True):
        """a shape, and again a whole turn to either side so that the seam closes"""
        for o in ((-W, 0, W) if turn else (0,)):
            s.d.polygon([((x + o) * S, y * S) for x, y in pts], fill=c[0] + (c[1],))

    def line(s, pts, c, w):
        for o in (-W, 0, W):
            q = [((x + o) * S, y * S) for x, y in pts]
            s.d.line(q, fill=c[0] + (c[1],), width=max(1, round(w * S)), joint='curve')
            for x, y in (q[0], q[-1]):
                r = w * S / 2
                s.d.ellipse((x - r, y - r, x + r, y + r), fill=c[0] + (c[1],))

    def band(s, y0, y1, c):
        s.d.rectangle((0, y0 * S, W * S, y1 * S), fill=c[0] + (c[1],))

    def disc(s, x, y, r, c):
        for o in (-W, 0, W):
            s.d.ellipse(((x + o - r) * S, (y - r) * S, (x + o + r) * S, (y + r) * S), fill=c[0] + (c[1],))


def leaf(x, y, a, l, w):
    """a pointed leaf from (x, y), its way a, a little bent"""
    out = []
    for side in (1, -1):
        r = range(0, 13) if side > 0 else range(12, -1, -1)
        for i in r:
            t = i / 12
            b = a + 0.5 * t
            m = side * w * math.sin(math.pi * t ** 0.8) * 0.5
            out.append((x + math.cos(b) * l * t - math.sin(b) * m, y + math.sin(b) * l * t + math.cos(b) * m))
    return out


def stem(s, y, high, n, c, w, leafc, seed):
    """a stem that runs round the lamp in waves, and in every bow a coil with leaves"""
    rng = np.random.default_rng(seed)
    pts = [(W * i / 720, y + high * 0.30 * math.sin(TAU * n * i / 720)) for i in range(721)]
    s.line(pts, c, w)
    for j in range(n * 14):      # leaves along it, now to one side and now to the other
        i = int(720 * (j + 0.35) / (n * 14))
        x, yy = pts[i]
        a = math.atan2(pts[min(i + 2, 720)][1] - pts[max(i - 2, 0)][1], pts[min(i + 2, 720)][0] - pts[max(i - 2, 0)][0]) + (0.95 if j % 2 else -1.25)
        s.poly(leaf(x, yy, a, high * (0.115 + 0.03 * rng.random()), high * 0.055), leafc[(j // 2) % len(leafc)])
    for j in range(2 * n):
        x0 = W * (j + 0.5) / (2 * n)
        up = 1 if j % 2 else -1
        cx, cy = x0, y - up * high * 0.02
        R = min(high * 0.34, W / (2 * n) * 0.40)
        coil = []
        for i in range(60):
            t = i / 59
            a = -up * math.pi * 0.5 + up * t * TAU * 1.35
            r = R * (1 - 0.72 * t)
            coil.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
        s.line(coil, c, w * 0.85)
        for i in (8, 18, 28, 40, 52):
            x, yy = coil[i]
            a = math.atan2(coil[i + 1][1] - coil[i - 1][1], coil[i + 1][0] - coil[i - 1][0]) - up * (0.9 + 0.3 * rng.random())
            s.poly(leaf(x, yy, a, R * (0.52 - 0.004 * i), R * 0.26), leafc[(i + j) % len(leafc)])
        s.disc(coil[-1][0], coil[-1][1], R * 0.13, leafc[j % len(leafc)])


def three(s, y0, y1, step, r, c, seed):
    """what is left of the ground: three small drops wherever there is room for them"""
    rng = np.random.default_rng(seed)
    px = s.im.load()
    n = round(W / step)
    m = max(1, round((y1 - y0) / (step * 0.8)))
    for j in range(m):
        for i in range(n):
            x = W * (i + 0.5 * (j % 2)) / n + rng.uniform(-3, 3)
            y = y0 + (y1 - y0) * (j + 0.5) / m
            ok = True
            for k in range(14):
                a = TAU * k / 7
                q = (r * 3.6 if k < 7 else r * 1.8)
                u = px[int((x + math.cos(a) * q) % W * S), min(H * S - 1, max(0, int((y + math.sin(a) * q) * S)))]
                ok = ok and u[:3] == BLUE[0]
            if ok:
                for k in range(3):
                    a = TAU * k / 3 - math.pi / 2
                    s.disc(x + math.cos(a) * r * 1.5, y + math.sin(a) * r * 1.5, r, c)


def rosette(s, x, y, r, a, b, c):
    s.disc(x, y, r, GOLD)
    s.disc(x, y, r * 0.90, a)
    for i in range(8):
        t = TAU * i / 8
        for q in (1, -1):      # (a petal of two halves, so that nothing turns)
            s.poly([(x, y)] + [(x + math.cos(t + q * 0.30 * math.sin(math.pi * i / 8) ** 0.8) * r * 0.80 * i / 8, y + math.sin(t + q * 0.30 * math.sin(math.pi * i / 8) ** 0.8) * r * 0.80 * i / 8) for i in range(1, 9)], b)
    for i in range(8):
        t = TAU * (i + 0.5) / 8
        s.disc(x + math.cos(t) * r * 0.70, y + math.sin(t) * r * 0.70, r * 0.075, GOLD)
    s.disc(x, y, r * 0.24, GOLD)
    s.disc(x, y, r * 0.15, c)


def main():
    s = Sheet()
    # (v = 0 at the foot and 1 at the lip: the neck from .70, the shoulder .53 to .68, the belly .18 to .52)
    Y = lambda v: H * (1.0 - v)
    # the neck: gold with the stem in blue on it, between lines of red
    s.band(Y(0.965), Y(0.715), BLUE)
    stem(s, (Y(0.965) + Y(0.715)) / 2, Y(0.715) - Y(0.965), 6, GLASS, 3.2, [GLASS, WHITE, TURQ], 5)
    three(s, Y(0.955), Y(0.725), 21, 1.9, GOLD, 1)
    for v0, v1, c in ((1.0, 0.982, GOLD), (0.982, 0.972, RED), (0.972, 0.962, GOLD), (0.722, 0.712, GOLD), (0.712, 0.700, RED), (0.700, 0.684, GOLD)):
        s.band(Y(v0), Y(v1), c)
    # the shoulder: left clear, with sprigs
    for j in range(18):
        x = W * (j + 0.5) / 18
        s.line([(x, Y(0.548)), (x, Y(0.655))], GOLD, 1.8)
        for i in range(3):
            y = Y(0.565 + 0.030 * i)
            for q in (1, -1):
                s.poly(leaf(x, y, -math.pi / 2 + q * 0.95 - 0.25, 17 - 3 * i, 7), (BLUE if (i + j) % 2 else RED))
        s.disc(x, Y(0.665), 3.6, RED)
    # the belly: cobalt, the stem clear in it, six rosettes
    s.band(Y(0.535), Y(0.195), BLUE)
    stem(s, (Y(0.535) + Y(0.195)) / 2, Y(0.195) - Y(0.535), 6, GLASS, 3.6, [GLASS, TURQ, WHITE, GREEN], 11)
    for j in range(6):
        rosette(s, W * (j + 0.25) / 6 + W / 24, (Y(0.535) + Y(0.195)) / 2, 43, RED if j % 2 else GREEN, GLASS, BLUE)
    three(s, Y(0.53), Y(0.20), 22, 2.1, WHITE, 2)
    for v0, v1, c in ((0.545, 0.533, GOLD), (0.207, 0.196, GOLD), (0.196, 0.186, RED), (0.186, 0.172, GOLD)):
        s.band(Y(v0), Y(v1), c)
    # from the foot: lobes, one in the other
    for j in range(12):
        x = W * (j + 0.5) / 12
        for g, c in ((1.0, GOLD), (0.90, BLUE), (0.62, GOLD), (0.52, GLASS), (0.24, RED)):
            w = W / 24 * g * 0.96
            top = Y(0.012 + 0.150 * (0.5 + 0.5 * g))
            pts = [(x - w, H)]
            for i in range(17):
                t = math.pi * i / 16
                pts.append((x - w * math.cos(t), Y(0.075 * g) - (Y(0.075 * g) - top) * math.sin(t) ** 0.8))
            pts.append((x + w, H))
            s.poly(pts, c)
    a = np.asarray(s.im.resize((W, H), Image.LANCZOS)).astype(np.float32)
    # painted by hand and fired: the enamel lies thicker here than there, the gold is rubbed
    rng = np.random.default_rng(3)
    def cloud(c, k):
        g = rng.standard_normal((H // c + 2, W // c)).astype(np.float32)
        g = np.concatenate([g, g[:, :2]], 1)
        im = Image.fromarray(g, 'F').resize((g.shape[1] * c, g.shape[0] * c), Image.BICUBIC)
        return np.clip(np.asarray(im)[:H, :W], -2, 2) * k
    m = 1.0 + cloud(26, 0.07) + cloud(7, 0.05)
    a[..., :3] *= m[..., None]
    a[..., 3] *= 1.0 + cloud(40, 0.10) + cloud(9, 0.06)
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')
    p = os.path.join(OUT, 'la_mosque.png')
    im.save(p, optimize=True)
    print('la_mosque', im.size, os.path.getsize(p) // 1024, 'KB')


def jar():
    """a jar from the coast, white, painted under its glaze in one blue: what two washes and a line can do. One turn of it, its lip at the top"""
    global GOLD
    glaze, ink, mid, wash = ((232, 236, 236), 255), ((20, 36, 112), 255), ((66, 92, 168), 255), ((158, 176, 214), 255)
    was = GOLD
    GOLD = ink      # (what the lamps have in gold is a line here)
    s = Sheet()
    s.band(0, H, glaze)
    Y = lambda v: H * (1.0 - v)
    stem(s, (Y(0.985) + Y(0.865)) / 2, Y(0.865) - Y(0.985), 10, ink, 2.2, [ink, mid, wash], 5)
    for j in range(24):      # a collar of long leaves on the shoulder
        x = W * (j + 0.5) / 24
        for g, c in ((1.0, ink), (0.80, wash), (0.40, mid)):
            w = W / 48 * g * 0.94
            pts = [(x - w, Y(0.842))] + [(x - w * math.cos(math.pi * i / 16) * (1 if i in (0, 16) else 0.96), Y(0.842) + (Y(0.742) - Y(0.842)) * g ** 0.5 * math.sin(math.pi * i / 16) ** 0.75) for i in range(17)] + [(x + w, Y(0.842))]
            s.poly(pts, c)
    for y, n, w, seed in ((0.645, 14, 2.6, 23), (0.490, 12, 3.0, 24), (0.335, 14, 2.6, 25)):      # three stems, one over the other, and nothing round in them that could look back at one
        stem(s, Y(y), Y(0.255) - Y(0.415), n, ink, w, [ink, mid, wash, mid], seed)
    three(s, Y(0.725), Y(0.262), 34, 1.8, wash, 4)
    for j in range(16):
        x = W * (j + 0.5) / 16
        for g, c in ((1.0, ink), (0.86, glaze), (0.70, wash), (0.34, ink)):
            w = W / 32 * g * 0.95
            top = Y(0.050 + 0.150 * (0.4 + 0.6 * g))
            s.poly([(x - w, Y(0.04))] + [(x - w * math.cos(math.pi * i / 16), Y(0.13 * g) - (Y(0.13 * g) - top) * math.sin(math.pi * i / 16) ** 0.8) for i in range(17)] + [(x + w, Y(0.04))], c)
    for v in (0.995, 0.856, 0.848, 0.735, 0.250, 0.240, 0.040, 0.028):
        s.band(Y(v), Y(v) + 3.2, ink)
    GOLD = was
    a = np.asarray(s.im.convert('RGB').resize((W, H), Image.LANCZOS)).astype(np.float32)
    # the blue runs a little in the glaze, and lies heaped and thin where the brush was full and empty
    rng = np.random.default_rng(8)
    g = np.asarray(Image.fromarray(rng.standard_normal((H // 9 + 2, W // 9 + 2)).astype(np.float32), 'F').resize((W, H), Image.BICUBIC))
    soft = np.asarray(Image.fromarray(a.astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6))).astype(np.float32)
    dark = 1.0 - soft.min(axis=2, keepdims=True) / 236.0
    a = a * 0.62 + soft * 0.38
    a = 236.0 - (236.0 - a) * (1.0 + 0.30 * np.clip(g, -2, 2)[..., None] * dark)
    p = os.path.join(OUT, 'ja_blue.jpg')
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(p, quality=90)
    print('ja_blue', (W, H), os.path.getsize(p) // 1024, 'KB')


if __name__ == '__main__':
    main()
    jar()
