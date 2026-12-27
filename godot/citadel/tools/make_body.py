#!/usr/bin/env python3
"""The physicians' picture (2026-12-27): somebody cut open like a house, or a house that stands like somebody. On the end wall of the white room of the Wheel House, over the
drawers. Under the dome nobody has drawn anything; in the neck there are stairs; in the breast two halls whose curtains fill and fall, and between them a red room with a drum;
below, a kitchen with four cooks, a cellar and a granary, then a canal that goes to and fro with boats on it, and two cisterns; the legs are towers, and in one of them somebody
very small is on the way up with a lamp. Drawn like a miniature: one ink line, flat pigments that lie unevenly, a little leaf (which cd_pic.gdshader turns to metal).
python3 godot/citadel/tools/make_body.py     writes godot/citadel/data/art/pi_body.jpg (3 m by 4 m on the wall)"""
import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
TAU = 2 * math.pi
W, H, S = 1536, 2048, 2
U = 214.0                # one head, in pixels: the figure is eight of them high
CX, TOP = W / 2, 172.0   # its middle, and where its head begins
INK = (46, 30, 26)
LIME = (232, 223, 203)
GOLD = (217, 165, 32)
C = {'red': (158, 48, 34), 'rose': (205, 138, 122), 'orp': (216, 166, 66), 'ochre': (186, 130, 76), 'mal': (60, 122, 92), 'sage': (142, 164, 126), 'az': (42, 78, 142), 'sky': (138, 178, 196),
     'turq': (56, 146, 148), 'night': (28, 36, 72), 'plum': (92, 50, 78), 'white': (242, 236, 222), 'stone': (196, 184, 162), 'dark': (62, 42, 38), 'brick': (164, 92, 66), 'wood': (120, 78, 48), 'fire': (214, 88, 34), 'lilac': (166, 124, 158)}
SKIN = (188, 132, 92)


def P(x, y):
    """a place on the figure, in heads: x from its middle, y down from the crown"""
    return (CX + x * U, TOP + y * U)


def curve(pts, n=10, closed=False):
    """a smooth line through the points"""
    out = []
    m = len(pts)
    for i in range(m if closed else m - 1):
        a = pts[(i - 1) % m] if closed or i > 0 else pts[0]
        b, c = pts[i], pts[(i + 1) % m]
        d = pts[(i + 2) % m] if closed or i + 2 < m else pts[-1]
        for q in range(n):
            t = q / n
            out.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    if not closed:
        out.append(pts[-1])
    return out


class Leaf:
    """a sheet one draws on; all measures in pixels of the finished picture"""
    def __init__(s, ground=None):
        s.im = Image.new('RGBA', (W * S, H * S), (ground + (255,)) if ground else (0, 0, 0, 0))
        s.d = ImageDraw.Draw(s.im)

    def fill(s, pts, c, ink=2.0, ic=INK):
        q = [(x * S, y * S) for x, y in pts]
        if c is not None:
            s.d.polygon(q, fill=c + (255,))
        if ink > 0:
            s.line(list(pts) + [pts[0]], ink, ic)

    def line(s, pts, w=2.0, c=INK):
        q = [(x * S, y * S) for x, y in pts]
        s.d.line(q, fill=c + (255,), width=max(1, round(w * S)), joint='curve')
        r = w * S / 2
        for x, y in (q[0], q[-1]):
            s.d.ellipse((x - r, y - r, x + r, y + r), fill=c + (255,))

    def disc(s, x, y, r, c, ink=0.0, ic=INK, ry=None):
        ry = ry or r
        if ink > 0:
            s.d.ellipse(((x - r - ink) * S, (y - ry - ink) * S, (x + r + ink) * S, (y + ry + ink) * S), fill=ic + (255,))
        s.d.ellipse(((x - r) * S, (y - ry) * S, (x + r) * S, (y + ry) * S), fill=c + (255,))

    def rect(s, x0, y0, x1, y1, c, ink=2.0):
        s.fill([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, ink)


def arch(x0, x1, foot, spring, rise, n=12):
    """a persian arch, its feet at `foot`"""
    m, w = (x0 + x1) / 2, (x1 - x0) / 2
    out = [(x0, foot), (x0, spring)]
    for i in range(1, n + 1):
        t = i / n
        out.append((x0 + w * (1 - math.cos(t * math.pi / 2)) ** 0.86, spring - rise * math.sin(t * math.pi / 2) ** 0.80))
    out += [(2 * m - x, y) for x, y in reversed(out[:-1])]
    return out


def person(s, x, y, h, coat, hat, arm=0.0, what=None, way=1, sash=None):
    """somebody h high whose feet are at (x, y); arm: how far the hand is lifted; what: in the hand"""
    w = h * 0.17
    body = [(x - w * 0.62, y - h * 0.78), (x - w * 0.95, y - h * 0.42), (x - w * 1.28, y - h * 0.04), (x + w * 1.28, y - h * 0.04), (x + w * 0.95, y - h * 0.42), (x + w * 0.62, y - h * 0.78)]
    for q in (-1, 1):
        s.fill([(x + q * w * 0.25, y - h * 0.06), (x + q * w * 0.95, y - h * 0.06), (x + q * w * 1.0, y), (x + q * w * 0.2, y)], C['dark'], 0)
    s.fill(curve(body, 5, True), C[coat], 1.5)
    if sash:
        s.line([(x - w * 0.98, y - h * 0.47), (x + w * 0.98, y - h * 0.45)], h * 0.045, C[sash])
    s.disc(x + way * w * 0.08, y - h * 0.865, h * 0.082, SKIN, 1.1)
    s.fill([(x - w * 0.62, y - h * 0.90), (x - w * 0.42, y - h * 1.02), (x + w * 0.42, y - h * 1.02), (x + w * 0.70, y - h * 0.90)], C[hat], 1.2)
    a = (x + way * w * 0.45, y - h * 0.70)
    e = (x + way * w * 1.35, y - h * (0.52 + 0.20 * arm))
    f = (x + way * w * 2.2, y - h * (0.50 + 0.46 * arm))
    s.line([a, e, f], h * 0.085 + 1.6, INK)
    s.line([a, e, f], h * 0.085, C[coat])
    s.disc(f[0], f[1], h * 0.030, SKIN, 0.8)
    if what == 'ladle':
        s.line([(f[0], f[1] - h * 0.12), (f[0] + way * h * 0.10, f[1] + h * 0.26)], 2.6, C['wood'])
    elif what == 'lamp':
        for r, k in ((h * 0.36, 0.18), (h * 0.22, 0.4)):
            g = Image.new('RGBA', s.im.size, (0, 0, 0, 0))
            ImageDraw.Draw(g).ellipse(((f[0] - r) * S, (f[1] - r) * S, (f[0] + r) * S, (f[1] + r) * S), fill=C['orp'] + (int(255 * k),))
            s.im.alpha_composite(g)
        s.d = ImageDraw.Draw(s.im)
        s.fill([(f[0] - 4, f[1] + 9), (f[0] + 4, f[1] + 9), (f[0] + 5, f[1] - 3), (f[0] - 5, f[1] - 3)], GOLD, 1.0)
        s.disc(f[0], f[1] - 6, 3.0, C['fire'])
    elif what == 'stick':
        s.line([f, (f[0] + way * h * 0.22, f[1] - h * 0.14)], 3.4, C['wood'])
        s.disc(f[0] + way * h * 0.23, f[1] - h * 0.15, 5.0, C['white'], 1.0)
    elif what == 'basket':
        s.fill([(f[0] - 13, f[1] - 14), (f[0] + 13, f[1] - 14), (f[0] + 9, f[1] + 5), (f[0] - 9, f[1] + 5)], C['orp'], 1.4)
    elif what == 'broom':
        s.line([(f[0] - way * 5, f[1] - h * 0.24), (f[0] + way * h * 0.12, y - 8)], 2.4, C['wood'])
        s.fill([(f[0] + way * h * 0.09, y - 14), (f[0] + way * h * 0.15, y - 14), (f[0] + way * h * 0.24, y), (f[0] + way * h * 0.05, y)], C['ochre'], 1.0)
    elif what == 'pole':
        s.line([(f[0] + way * 2, f[1] - h * 0.42), (f[0] + way * 9, y + h * 0.34)], 2.6, C['wood'])


# ------------------------------------------------------------------ whose house it is
HALF = [(0.0, 0.0), (0.17, 0.035), (0.31, 0.16), (0.375, 0.36), (0.365, 0.56), (0.30, 0.78), (0.205, 0.93), (0.180, 1.06), (0.195, 1.20), (0.36, 1.33), (0.70, 1.42), (0.93, 1.54), (1.045, 1.74),
        (1.13, 2.10), (1.235, 2.55), (1.375, 2.98), (1.545, 3.42), (1.715, 3.84), (1.836, 4.035)]
# (a hand in its own measure: across, outward, and along the fingers, from the middle of the wrist; its palm is shown)
HAND = [(0.115, 0.0), (0.175, 0.08), (0.268, 0.19), (0.350, 0.325), (0.330, 0.380), (0.272, 0.345), (0.198, 0.262), (0.172, 0.315), (0.176, 0.42), (0.180, 0.62), (0.142, 0.680), (0.104, 0.625), (0.098, 0.425), (0.090, 0.425), (0.086, 0.68), (0.047, 0.742), (0.009, 0.685),
        (0.008, 0.425), (0.000, 0.425), (-0.010, 0.655), (-0.049, 0.712), (-0.085, 0.65), (-0.076, 0.412), (-0.084, 0.41), (-0.102, 0.555), (-0.137, 0.608), (-0.168, 0.55), (-0.150, 0.37), (-0.160, 0.22), (-0.132, 0.08), (-0.115, 0.0)]
TIPS = [(0.300, 0.318), (0.142, 0.590), (0.047, 0.645), (-0.047, 0.615), (-0.134, 0.520)]
WRIST, ALONG, OUTWARD, BIG = (1.728, 4.075), (0.285, 0.9585), (0.9585, -0.285), 1.16
BACK = [(1.606, 4.110), (1.525, 3.90), (1.355, 3.50), (1.170, 3.06), (1.020, 2.62), (0.905, 2.18), (0.835, 1.97), (0.795, 2.20), (0.745, 2.56), (0.665, 2.98), (0.695, 3.30), (0.790, 3.72), (0.835, 4.15), (0.825, 4.60), (0.765, 5.15), (0.655, 5.66), (0.595, 5.95),
        (0.615, 6.30), (0.585, 6.72), (0.455, 7.22), (0.400, 7.56), (0.455, 7.74), (0.610, 7.90), (0.640, 7.985), (0.130, 7.985), (0.150, 7.70), (0.170, 7.40), (0.150, 6.75), (0.115, 6.25), (0.135, 5.92), (0.115, 5.40), (0.060, 4.70), (0.0, 4.36)]


def hand(p):
    u, v = p[0] * BIG, p[1] * BIG
    return (WRIST[0] + OUTWARD[0] * u + ALONG[0] * v, WRIST[1] + OUTWARD[1] * u + ALONG[1] * v)


def outline():
    """the whole line round, and of every point whether it is a hand's"""
    parts = [(curve(HALF, 8), False), (curve([hand(p) for p in HAND], 4), True), (curve(BACK, 8), False)]
    right = [(P(*p), h) for q, h in parts for p in q]
    both = right + [((2 * CX - p[0], p[1]), h) for p, h in reversed(right[:-1])]
    return [p for p, _ in both], [h for _, h in both]


def clouds(shape, cell, rng):
    h, w = shape
    g = rng.standard_normal((h // cell + 3, w // cell + 3)).astype(np.float32)
    return np.clip(np.asarray(Image.fromarray(g, 'F').resize((w, h), Image.BICUBIC)), -2.2, 2.2)


# ------------------------------------------------------------------ the rooms, from the top
def head(s):
    # under the dome: nothing. A floor, a door, and the lime left as it is
    x0, y0 = P(-0.5, -0.1)
    x1, y1 = P(0.5, 0.80)
    s.rect(x0, y0, x1, y1, C['white'], 0)
    s.rect(P(-0.4, 0)[0], P(0, 0.765)[1], P(0.4, 0)[0], P(0, 0.80)[1], C['wood'])


def neck(s):
    s.rect(P(-1.1, 0)[0], P(0, 1.10)[1], P(1.1, 0)[0], P(0, 1.565)[1], C['rose'], 0)      # (under the roof of the shoulders)
    s.line([P(-1.1, 1.565), P(1.1, 1.565)], 4.0, C['wood'])
    x0, y0 = P(-0.215, 0.80)
    x1, y1 = P(0.215, 1.62)
    s.rect(x0, y0, x1, y1, C['orp'], 2.0)
    n = 11
    for j in range(n):      # stairs, round and round
        y = lerp(P(0, 0.83)[1], P(0, 1.60)[1], j / n)
        a, b = P(-0.15, 0)[0], P(0.15, 0)[0]
        s.fill([(a, y + (0 if j % 2 else 15)), (b, y + (15 if j % 2 else 0)), (b, y + (21 if j % 2 else 6)), (a, y + (6 if j % 2 else 21))], C['white'], 1.4)
    s.line([P(0, 0.80), P(0, 1.62)], 4.0, C['red'])


def lerp(a, b, t):
    return a + (b - a) * t


def lungs(s):
    y0, y1 = P(0, 1.565)[1], P(0, 2.42)[1]
    for q in (-1, 1):
        a, b = sorted((P(q * 0.27, 0)[0], P(q * 1.12, 0)[0]))
        s.rect(a, y0, b, y1, C['sky'], 0)
        for j in range(3):      # three tall windows each, and before each a curtain that has just filled
            x = lerp(P(q * 0.29, 0)[0], P(q * 0.80, 0)[0], (j + 0.5) / 3)
            w = 0.074 * U
            top = P(0, 1.625 + 0.02 * j)[1]
            s.fill(arch(x - w, x + w, P(0, 2.36)[1], top + 40, 34), C['az'], 2.0)
            for g in range(5):
                gx = lerp(x - w * 0.9, x + w * 0.9, g / 4)
                bow = q * (17 + 7 * math.sin(j * 2.1)) * math.sin(math.pi * 0.62)
                l = curve([(gx, top + 16), (gx + bow * 0.35, top + 62), (gx + bow, top + 116), (gx + bow * 0.65, P(0, 2.33)[1])], 6)
                s.line(l, 8.4, INK)
                s.line(l, 6.2, C['white'])
        s.rect(a, P(0, 2.36)[1], b, y1, C['stone'])
        person(s, P(q * 0.70, 0)[0], P(0, 2.37)[1], 74, 'turq', 'white', 0.9, 'pole', -q)


def heart(s):
    # a little to one side, as it is
    a, b = P(-0.265, 0)[0], P(0.265, 0)[0]
    y0, y1 = P(0, 1.60)[1], P(0, 2.42)[1]
    s.rect(a, y0, b, y1, C['red'], 2.4)
    s.fill(arch(a + 9, b - 9, P(0, 2.36)[1], P(0, 1.86)[1], 44), C['plum'], 2.0)
    x, y = P(0.055, 2.07)
    s.line([(x, y0 + 12), (x, y - 40)], 2.6, GOLD)
    s.disc(x, y, 41, C['wood'], 2.4)
    s.disc(x, y, 33, C['rose'], 1.6)
    for i in range(16):
        s.disc(x + 37 * math.cos(TAU * i / 16), y + 37 * math.sin(TAU * i / 16), 2.2, GOLD)
    s.disc(x, y, 9, C['red'])
    s.rect(a, P(0, 2.36)[1], b, y1, C['stone'])
    person(s, P(-0.165, 0)[0], P(0, 2.37)[1], 72, 'orp', 'night', 0.55, 'stick', 1, 'red')


def kitchen(s):
    y0, y1 = P(0, 2.42)[1], P(0, 3.06)[1]
    a, b = P(-0.86, 0)[0], P(0.86, 0)[0]
    s.rect(a, y0, b, y1, C['ochre'], 2.4)
    foot = P(0, 3.01)[1]
    s.rect(a, y0, b, y0 + 17, C['dark'], 1.0)      # soot
    for j in range(3):
        x = P(-0.40 + 0.40 * j, 0)[0]
        s.fill(arch(x - 33, x + 33, foot, foot - 60, 36), C['dark'], 2.2)
        for g, (dx, h, c) in enumerate(((-15, 30, 'fire'), (0, 44, 'fire'), (14, 27, 'fire'), (-6, 24, 'orp'), (6, 19, 'orp'))):
            s.fill([(x + dx - 9, foot - 3), (x + dx - 6, foot - h * 0.5), (x + dx + 1, foot - h), (x + dx + 6, foot - h * 0.5), (x + dx + 9, foot - 3)], C[c], 0)
        s.fill([(x - 23, foot - 56), (x + 23, foot - 56), (x + 17, foot - 34), (x - 17, foot - 34)], C['brick'] if j != 1 else GOLD, 1.8)
    for x, coat, way, w in ((-0.605, 'white', 1, 'ladle'), (-0.200, 'white', -1, 'ladle'), (0.200, 'white', 1, 'ladle'), (0.605, 'white', -1, 'basket')):
        person(s, P(x, 0)[0], foot + 2, 82, coat, 'white', 0.50, w, way, 'red')
    s.rect(a, foot, b, y1, C['stone'])


def stores(s):
    y0, y1 = P(0, 3.06)[1], P(0, 3.42)[1]
    a, m, b = P(-0.86, 0)[0], P(0.04, 0)[0], P(0.86, 0)[0]
    s.rect(a, y0, m, y1, C['red'], 2.4)      # the cellar: that is the liver
    s.rect(m, y0, b, y1, C['sage'], 2.4)     # and the granary
    foot = P(0, 3.38)[1]
    for j in range(6):
        x = lerp(P(-0.62, 0)[0], P(-0.05, 0)[0], j / 5)
        s.fill(curve([(x - 9, foot), (x - 14, foot - 22), (x - 7, foot - 42), (x + 7, foot - 42), (x + 14, foot - 22), (x + 9, foot)], 5, True), C['turq' if j % 2 else 'orp'], 1.8)
        s.rect(x - 6, foot - 49, x + 6, foot - 40, C['white'], 1.2)
    for j in range(5):
        x = lerp(P(0.14, 0)[0], P(0.60, 0)[0], j / 4)
        s.fill(curve([(x - 17, foot), (x - 19, foot - 18), (x - 6, foot - 31), (x + 6, foot - 31), (x + 19, foot - 18), (x + 17, foot)], 5, True), C['white'], 1.6)
        s.line([(x - 6, foot - 31), (x - 9, foot - 39)], 2.0)
        s.line([(x + 6, foot - 31), (x + 9, foot - 39)], 2.0)
    s.rect(a, foot, b, y1, C['stone'])


def canal(s):
    y0, y1 = P(0, 3.42)[1], P(0, 4.16)[1]
    a, b = P(-0.95, 0)[0], P(0.95, 0)[0]
    s.rect(a, y0, b, y1, C['orp'], 2.4)
    n = 5
    ys = [lerp(y0 + 20, y1 - 20, i / (n - 1)) for i in range(n)]
    x0, x1 = P(-0.50, 0)[0], P(0.50, 0)[0]
    way = [(P(0.0, 0)[0], y0 - 20), (P(0.0, 0)[0], ys[0] - 14)]
    r = (ys[1] - ys[0]) / 2
    line = [(P(-0.62, 0)[0], ys[0])]
    for i in range(n):
        e0, e1 = (x0, x1) if i % 2 == 0 else (x1, x0)
        line += [(e0, ys[i]), (e1, ys[i])]
        if i < n - 1:
            for q in range(1, 8):
                t = math.pi * q / 8
                line.append((e1 + (1 if i % 2 == 0 else -1) * r * math.sin(t), ys[i] + r - r * math.cos(t)))
    s.line(line, 27.0, INK)
    s.line(line, 23.0, C['white'])
    s.line(line, 17.0, C['turq'])
    for i in range(n):      # small waves, and here and there a boat
        for j in range(17):
            x = lerp(x0, x1, j / 16)
            s.line(curve([(x - 5, ys[i] + 3), (x - 1, ys[i] - 1), (x + 4, ys[i] + 3)], 4), 1.2, C['white'])
    for i, t, c in ((0, 0.30, 'red'), (1, 0.62, 'plum'), (2, 0.22, 'red'), (3, 0.74, 'mal'), (4, 0.44, 'red')):
        x, y = lerp(x0, x1, t), ys[i] + 3
        s.fill([(x - 23, y - 7), (x - 14, y + 5), (x + 14, y + 5), (x + 23, y - 7), (x + 13, y - 2), (x - 13, y - 2)], C[c], 1.5)
        person(s, x, y - 1, 33, 'white', 'night', 0.4, None, 1 if i % 2 == 0 else -1)
        s.line([(x + (15 if i % 2 == 0 else -15), y - 26), (x + (25 if i % 2 == 0 else -25), y + 10)], 1.8, C['wood'])


def cisterns(s):
    y0, y1 = P(0, 4.16)[1], P(0, 4.62)[1]
    a, b = P(-0.95, 0)[0], P(0.95, 0)[0]
    s.rect(a, y0, b, y1, C['brick'], 2.4)
    for q in (-1, 1):
        x, y = P(q * 0.40, 4.385)
        s.disc(x, y, 38, C['white'], 2.4, ry=38)
        s.disc(x, y, 31, C['az'], 1.6)
        for g in range(3):
            s.line(curve([(x - 20 + 4 * g, y - 8 + 11 * g), (x - 6, y - 12 + 11 * g), (x + 8, y - 6 + 11 * g), (x + 21 - 4 * g, y - 10 + 11 * g)], 5), 1.6, C['sky'])
        s.line([(x, y + 38), (x, P(0, 7.4)[1])], 7.0, INK)      # (and a pipe from each, down the tower)
        s.line([(x, y + 38), (x, P(0, 7.4)[1])], 4.0, C['turq'])


def legs(s):
    cs = ['rose', 'white', 'sage', 'orp', 'white', 'sky', 'rose']
    for q in (-1, 1):
        a, b = sorted((P(q * 0.02, 0)[0], P(q * 0.95, 0)[0]))
        n = 7
        for j in range(n):
            y0, y1 = P(0, 4.62 + 0.415 * j)[1], P(0, 4.62 + 0.415 * (j + 1))[1]
            s.rect(a, y0, b, y1, C[cs[(j + (3 if q > 0 else 0)) % 7]], 2.0)
            m = 7
            l, r = P(q * 0.16, 0)[0], P(q * lerp(0.66, 0.37, j / 6), 0)[0]
            if j % 2:
                l, r = r, l
            for i in range(m):      # a flight to each storey, to and fro
                x0, x1 = lerp(l, r, i / m), lerp(l, r, (i + 1) / m)
                y = lerp(y0 + 8, y1 - 6, i / m)
                s.rect(min(x0, x1), y, max(x0, x1), y + 11, C['stone'], 1.3)
            x = P(q * lerp(0.115, 0.17, j / 6), 0)[0] if j % 2 else P(q * lerp(0.62, 0.42, j / 6), 0)[0]
            if j not in (3, 6):
                s.fill(arch(x - 9, x + 9, y1 - 14 if j % 2 else y0 + 46, (y1 - 34) if j % 2 else y0 + 26, 11), C['night'], 1.6)
        for off, c in ((0.0, 'turq'), (0.040, 'red')):
            l = curve([P(q * (0.795 - off), 4.60), P(q * (0.735 - off), 5.15), P(q * (0.620 - off), 5.62), P(q * (0.552 - off), 5.95), P(q * (0.570 - off), 6.32), P(q * (0.535 - off), 6.72), P(q * (0.412 - off), 7.20), P(q * (0.362 - off), 7.52)], 8)
            s.line(l, 6.4, INK)
            s.line(l, 4.0, C[c])
        # at the knee a wheel, which turns when one sits down
        x, y = P(q * 0.365, 5.93)
        s.disc(x, y, 40, C['white'], 2.4)
        s.disc(x, y, 33, C['mal'], 1.6)
        for i in range(8):
            s.line([(x, y), (x + 32 * math.cos(TAU * i / 8), y + 32 * math.sin(TAU * i / 8))], 4.0, C['white'])
        s.disc(x, y, 9, GOLD, 1.4)
        # and at the bottom a gate
        s.rect(a, P(0, 7.525)[1], b, P(0, 8.0)[1], C['turq'], 2.4)
        x = P(q * 0.315, 0)[0]
        s.fill(arch(x - 25, x + 25, P(0, 7.99)[1], P(0, 7.78)[1], 26), C['night'], 2.4)
    person(s, P(-0.330, 0)[0], P(0, 6.985)[1], 46, 'plum', 'dark', 0.8, 'lamp', 1)
    person(s, P(0.500, 0)[0], P(0, 7.975)[1], 44, 'red', 'white', 0.3, 'broom', -1)


def arms(s):
    for q in (-1, 1):
        g = [P(q * x, y) for x, y in ((0.80, 1.38), (1.30, 1.60), (1.52, 3.0), (2.05, 4.16), (1.40, 4.20), (0.80, 2.20))]
        s.fill(g, C['rose'], 0)
        # an arcade that goes down with the arm: bays of piers, each a step lower
        top = [(0.98, 1.72), (1.10, 2.20), (1.24, 2.70), (1.41, 3.14), (1.58, 3.58), (1.73, 4.00)]
        for j in range(13):
            t = j / 12 * 5
            i = min(4, int(t))
            f = t - i
            c = (lerp(top[i][0], top[i + 1][0], f) - 0.012, lerp(top[i][1], top[i + 1][1], f))
            x, y = P(q * c[0], c[1])
            w, h = 17, 38
            s.fill(arch(x - w, x + w, y + h * 0.5, y - h * 0.06, 17), C['night' if j % 2 else 'plum'], 1.6)
            s.rect(x - w - 7, y + h * 0.5, x + w + 7, y + h * 0.5 + 6, C['stone'], 1.3)
        # the wrist is a gate; in each finger one lamp
        box = lambda v0, v1: [P(q * hand(p)[0], hand(p)[1]) for p in ((-0.5, v0), (0.5, v0), (0.5, v1), (-0.5, v1))]
        s.fill(box(0.03, 1.2), C['white'], 0)
        s.fill(box(-0.07, 0.03), C['turq'], 2.0)
        for p in TIPS:
            fx, fy = hand(p)
            x, y = P(q * fx, fy)
            s.disc(x, y, 5.4, C['orp'], 1.2)
            s.disc(x, y, 2.2, C['fire'])


def ground(s):
    """behind it: morning on one side, the giant on the other, a garden at its feet, and a frame"""
    m = 78
    s.rect(m, m, W - m, H - m, (214, 214, 200), 0)
    s.d.rectangle((m * S, m * S, (W - m) * S, (H - m) * S), fill=GOLD + (255,))
    # the giant with its ring, thin as a hair
    x, y = 306, 360
    s.disc(x, y, 92, C['az'], 2.0)
    for g in range(6):
        yy = y - 62 + 25 * g
        w = math.sqrt(max(0, 91 ** 2 - (yy - y) ** 2))
        s.line([(x - w, yy), (x + w, yy + 3)], 7.0, C['sky'] if g % 2 else C['turq'])
    s.line([(x - 176, y + 20), (x + 176, y - 20)], 5.0, INK)
    s.line([(x - 176, y + 20), (x + 176, y - 20)], 3.0, C['white'])
    # the sun, gilt, in short rays
    x, y = W - 306, 344
    for i in range(32):
        a = TAU * i / 32
        r = 104 if i % 2 else 88
        s.line([(x + 62 * math.cos(a), y + 62 * math.sin(a)), (x + r * math.cos(a), y + r * math.sin(a))], 4.6, C['red'])
    s.disc(x, y, 58, C['red'], 2.0)
    s.disc(x, y, 50, C['fire'])
    # hills, one behind the other
    rng = np.random.default_rng(12)
    for j, (y, c, h) in enumerate(((1520, 'lilac', 74), (1640, 'turq', 80), (1762, 'mal', 52))):
        pts = [(m, H - m)]
        for i in range(13):
            pts.append((lerp(m, W - m, i / 12), y - h * (0.5 + 0.5 * math.sin(i * 1.7 + j * 2.0)) - 20 * rng.random()))
        pts.append((W - m, H - m))
        hill = [pts[0]] + curve(pts[1:-1], 8) + [pts[-1]]
        s.fill(hill, C[c], 2.0)
    # a garden: cypresses to either side, and flowers in tufts, no two rows alike
    for x, y, h in ((176, 1880, 300), (262, 1912, 380), (356, 1896, 260), (W - 176, 1884, 330), (W - 270, 1914, 390), (W - 362, 1898, 250)):
        s.line([(x, y), (x, y - h * 0.16)], 7.0, C['wood'])
        s.fill(curve([(x, y - h), (x + h * 0.082, y - h * 0.62), (x + h * 0.098, y - h * 0.32), (x, y - h * 0.09), (x - h * 0.098, y - h * 0.32), (x - h * 0.082, y - h * 0.62)], 8, True), (38, 78, 62), 2.0)
        for g in range(16):
            yy = y - h * lerp(0.14, 0.90, g / 15)
            w = h * 0.075 * math.sin(math.pi * min(1, (y - yy) / h * 1.05)) ** 0.7
            s.line(curve([(x - w, yy - 6), (x, yy + 5), (x + w, yy - 6)], 4), 1.6, (92, 134, 92))
    for i in range(330):
        x = lerp(m + 16, W - m - 16, rng.random())
        y = lerp(1840, H - m - 12, rng.random() ** 0.8)
        h = lerp(16, 34, (y - 1830) / 150)
        c = ['red', 'orp', 'white', 'plum', 'az', 'rose'][int(x / 88 + 1.4 * math.sin(y / 40)) % 6]
        for q in (-1, 0, 1):
            s.line([(x, y), (x + q * h * 0.30, y - h * (0.8 - 0.15 * abs(q)))], 1.7, (44, 84, 58))
        for q in (-1, 0, 1):
            fx, fy = x + q * h * 0.32, y - h * (0.88 - 0.17 * abs(q))
            for k in range(5):
                a = TAU * k / 5 - math.pi / 2
                s.disc(fx + 3.0 * math.cos(a), fy + 3.0 * math.sin(a), 2.5, C[c])
            s.disc(fx, fy, 1.8, C['orp'] if c != 'orp' else C['red'])
    frame(s, m)


def frame(s, m):
    for x0, y0, x1, y1 in ((0, 0, W, m), (0, H - m, W, H), (0, 0, m, H), (W - m, 0, W, H)):
        s.d.rectangle((x0 * S, y0 * S, x1 * S, y1 * S), fill=C['night'] + (255,))
    for d, w, c in ((6, 5, GOLD), (17, 3, C['red']), (m - 5, 6, GOLD), (m - 15, 3, C['red'])):
        s.line([(d, d), (W - d, d), (W - d, H - d), (d, H - d), (d, d)], w, c)
    # a stem with flowers all the way round, mirrored about the middle of every side
    mid = (17 + m - 15) / 2
    for (ax, ay), (dx, dy), (nx, ny), L in (((0, mid), (1, 0), (0, 1), W), ((0, H - mid), (1, 0), (0, -1), W), ((mid, 0), (0, 1), (1, 0), H), ((W - mid, 0), (0, 1), (-1, 0), H)):
        n = round((L - 2 * m) / 96)
        step = (L - 2 * m) / n
        at = lambda u, v: (ax + dx * u + nx * v, ay + dy * u + ny * v)
        s.line([at(m + step * n * t / 200, 11 * math.sin(math.pi * n * t / 200)) for t in range(201)], 2.4, C['sage'])
        for j in range(n):
            u = m + step * (j + 0.5)
            v = 11 * (1 if j % 2 == 0 else -1)
            c = ['rose', 'orp', 'turq', 'white'][min(j, n - 1 - j) % 4]
            for k in range(6):
                a = TAU * k / 6
                p = at(u + 6.6 * math.cos(a), v + 6.6 * math.sin(a))
                s.disc(p[0], p[1], 4.6, C[c])
            p = at(u, v)
            s.disc(p[0], p[1], 3.6, C['red'])
            for q in (-1, 1):
                a, b = at(u + q * 17, v * 0.55), at(u + q * 33, -v * 0.35)
                h1, h2 = at(u + q * 25, v * 0.95), at(u + q * 25, -v * 0.05)
                s.fill([a, h1, b, h2], C['mal'], 0)
    for x in (m / 2, W - m / 2):
        for y in (m / 2, H - m / 2):
            s.rect(x - m / 2 + 4, y - m / 2 + 4, x + m / 2 - 4, y + m / 2 - 4, C['red'], 0)
            for r, c in ((29, GOLD), (25, C['night'])):      # (a flower of eight straight petals)
                for i in range(8):
                    a = TAU * i / 8
                    e = (math.cos(a), math.sin(a))
                    s.fill([(x, y), (x + r * (0.62 * e[0] - 0.24 * e[1]), y + r * (0.62 * e[1] + 0.24 * e[0])), (x + r * e[0], y + r * e[1]), (x + r * (0.62 * e[0] + 0.24 * e[1]), y + r * (0.62 * e[1] - 0.24 * e[0]))], c, 0)


def main():
    back = Leaf(LIME)
    ground(back)
    ins = Leaf(C['white'])
    head(ins)
    lungs(ins)
    arms(ins)
    neck(ins)
    heart(ins)
    kitchen(ins)
    stores(ins)
    canal(ins)
    cisterns(ins)
    legs(ins)
    line, of_hand = outline()
    q = [(x * S, y * S) for x, y in line]
    mask = Image.new('L', back.im.size, 0)
    ImageDraw.Draw(mask).polygon(q, fill=255)
    back.im.paste(ins.im, (0, 0), mask)
    s = Leaf()
    s.im = back.im
    s.d = ImageDraw.Draw(s.im)
    # the wall it is all in: cut through, brick laid along it
    s.line(line + [line[0]], 6.0, INK)
    runs, run = [], []
    for p, h in zip(line + [line[0]], of_hand + [of_hand[0]]):
        if h:
            if len(run) > 1:
                runs.append(run)
            run = []
        else:
            run.append(p)
    runs.append(run)
    for w, c in ((19.0, INK), (14.5, C['brick'])):
        for r in runs:
            s.line(r, w, c)
    acc = 0.0
    for i in range(len(line)):
        a, b = line[i], line[(i + 1) % len(line)]
        d = math.hypot(b[0] - a[0], b[1] - a[1])
        if d < 1e-6 or of_hand[i] or of_hand[(i + 1) % len(line)]:
            continue
        while acc < d:
            t = acc / d
            p = (lerp(a[0], b[0], t), lerp(a[1], b[1], t))
            n = ((b[1] - a[1]) / d, -(b[0] - a[0]) / d)
            s.line([(p[0] - n[0] * 6.4, p[1] - n[1] * 6.4), (p[0] + n[0] * 6.4, p[1] + n[1] * 6.4)], 1.5, LIME)
            acc += 14.0
        acc -= d
    # the dome over it: ribbed, glazed, on a drum of lattice; a moon of gilt
    dome = [P(*p) for p in curve(HALF[:7], 8)]
    rim = [(x, y) for x, y in dome if y < P(0, 0.60)[1]]
    shell = rim + [(2 * CX - x, y) for x, y in reversed(rim)]
    inner = [(CX + (x - CX) * 0.80, P(0, 0.60)[1] + (y - P(0, 0.60)[1]) * 0.84) for x, y in rim]
    s.fill(rim + [(2 * CX - x, y) for x, y in reversed(rim)] + [(2 * CX - x, y) for x, y in inner] + list(reversed(inner)), C['turq'], 2.4)
    n = len(rim)
    for i in range(1, n, 3):
        for q in (1, -1):
            s.line([(CX + q * (rim[i][0] - CX), rim[i][1]), (CX + q * (inner[i][0] - CX), inner[i][1])], 2.6, C['white'])
    for q in (1, -1):
        s.line([(CX + q * (x - CX), y) for x, y in rim], 4.0, GOLD)
    x, y = P(0, 0)
    s.line([(x, y - 2), (x, y - 58)], 5.0, GOLD)
    for d, r in ((14, 11), (31, 8), (45, 5)):
        s.disc(x, y - d, r, GOLD, 1.2)
    a = np.asarray(s.im.convert('RGB').resize((W, H), Image.LANCZOS)).astype(np.float32)
    # a hundred years on a lime wall: pigment that lies thick and thin, a worn place where a sleeve has gone past, hair cracks
    rng = np.random.default_rng(6)
    g = np.abs(a - np.array(GOLD, np.float32)).max(axis=2) > 26
    gx, gy = np.meshgrid(np.arange(W), np.arange(H))
    row = gy // 47
    sq = (gx + 19 * (row % 3)) // 47
    tone = 1.0 + 0.050 * np.sin(sq * 127.1 + row * 311.7)
    near = np.minimum((gx + 19 * (row % 3)) % 47, gy % 47) < 1
    sky = ~g
    a[sky] *= tone[sky][:, None]
    a[sky & near] = a[sky & near] * 0.86 + np.array((150, 70, 34), np.float32) * 0.14
    m = 1.0 + 0.040 * clouds((H, W), 34, rng) + 0.034 * clouds((H, W), 9, rng) + 0.020 * clouds((H, W), 3, rng)
    a[g] *= m[g][:, None]
    worn = np.clip((clouds((H, W), 60, rng) + 0.8 * clouds((H, W), 14, rng) + 0.5 * clouds((H, W), 4, rng)) - 2.15, 0, 0.55)[..., None]
    a = a * (1 - worn) + np.array(LIME, np.float32) * worn
    p = os.path.join(OUT, 'pi_body.jpg')
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(p, quality=88)
    print('pi_body', (W, H), os.path.getsize(p) // 1024, 'KB')


if __name__ == '__main__':
    main()
