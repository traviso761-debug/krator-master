#!/usr/bin/env python3
"""The physicians' picture (2026-12-27; drawn anew 2026-12-29): somebody cut open like a house, or a house that stands like somebody. It hangs in the white room of the Wheel House,
over the drawers. Shell gold and washes on a sheet dyed with indigo, rolled up and unrolled for a few hundred years. Under the dome nobody has drawn anything; in the neck there are
stairs; in the breast two halls whose curtains fill and fall, and between them a red room with a drum; below, a kitchen with four cooks, a cellar and a granary, then a canal that
goes to and fro with boats on it, and two cisterns; the legs are towers in which people go down, and one, very small, goes up with a lamp. From every room a red line goes out to the
plant that helps it, and by each plant stand two words of the Song (the line from the dome ends at nothing, and there it says: in air).
    cd godot/citadel/tools && python3 make_body.py      writes godot/citadel/data/art/pi_body.jpg (2.28 m by 3.04 m on the wall)"""
import json
import math
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
OUT = os.path.join(DATA, 'art')
TAU = 2 * math.pi
W, H, S = 1536, 2048, 2          # the measure it is drawn in, and how much finer it is drawn
PW, PH = 1920, 2560              # the picture
U = 214.0                        # one head: the figure is eight of them high
CX, TOP = W / 2, 172.0           # its middle, and where its head begins
INK = (34, 24, 26)
GOLD = (206, 160, 62)            # (shell gold: cd_pic.gdshader makes metal of it)
DULL = (150, 122, 76)            # (the same, laid on thin)
RED = (168, 58, 42)
PALE = (206, 200, 184)
C = {'red': (122, 44, 38), 'rose': (178, 128, 110), 'orp': (186, 142, 84), 'ochre': (168, 118, 72), 'mal': (66, 112, 92), 'sage': (134, 146, 112), 'az': (44, 72, 122), 'sky': (128, 154, 164),
     'turq': (62, 122, 122), 'night': (24, 31, 56), 'plum': (76, 44, 66), 'white': (226, 219, 201), 'stone': (172, 161, 138), 'dark': (46, 34, 34), 'brick': (138, 78, 58), 'wood': (104, 70, 46), 'fire': (196, 84, 38),
     'soot': (62, 48, 44), 'lime': (238, 233, 219), 'straw': (176, 146, 92)}
SKIN = (160, 108, 78)


def P(x, y):
    """a place on the figure, in heads: x from its middle, y down from the crown"""
    return (CX + x * U, TOP + y * U)


def lerp(a, b, t):
    return a + (b - a) * t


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
    """a sheet one draws on: the paint on one layer, the pen's lines on another; all measures in pixels of W by H"""
    def __init__(s):
        s.im = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))
        s.pen = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))
        s.d, s.p = ImageDraw.Draw(s.im), ImageDraw.Draw(s.pen)

    def fill(s, pts, c, ink=1.3, ic=INK):
        q = [(x * S, y * S) for x, y in pts]
        if c is not None:
            s.d.polygon(q, fill=tuple(c) + (255,))
            s.p.polygon(q, fill=(0, 0, 0, 0))
        if ink > 0:
            s.line(list(pts) + [pts[0]], ink, ic)

    def line(s, pts, w=1.3, c=INK, a=255, to=None):
        """a line of the pen (to=s.d: of the brush)"""
        q = [(x * S, y * S) for x, y in pts]
        (to or s.p).line(q, fill=tuple(c) + (a,), width=max(1, round(w * S)), joint='curve')
        r = w * S / 2
        if r > 1.6:
            for x, y in (q[0], q[-1]):
                (to or s.p).ellipse((x - r, y - r, x + r, y + r), fill=tuple(c) + (a,))

    def limb(s, pts, w0, w1, c, ink=1.0, ic=INK):
        """something that tapers along a line: a sleeve, a stalk, a rope"""
        n = len(pts)
        l, r = [], []
        for i, (x, y) in enumerate(pts):
            a, b = pts[max(0, i - 1)], pts[min(n - 1, i + 1)]
            dx, dy = b[0] - a[0], b[1] - a[1]
            q = math.hypot(dx, dy) or 1.0
            w = lerp(w0, w1, i / (n - 1)) / 2
            l.append((x - dy / q * w, y + dx / q * w))
            r.append((x + dy / q * w, y - dx / q * w))
        s.fill(l + r[::-1], c, ink, ic)

    def disc(s, x, y, r, c, ink=0.0, ic=INK, ry=None):
        ry = ry or r
        s.fill([(x + r * math.cos(TAU * i / 36), y + ry * math.sin(TAU * i / 36)) for i in range(36)], c, ink, ic)

    def rect(s, x0, y0, x1, y1, c, ink=1.3):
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


def bent(a, c, l, way):
    """the elbow between shoulder and hand"""
    dx, dy = c[0] - a[0], c[1] - a[1]
    d = min(math.hypot(dx, dy), 2 * l * 0.985) or 1.0
    h = math.sqrt(max(0.0, l * l - d * d / 4))
    q = math.hypot(dx, dy) or 1.0
    return ((a[0] + c[0]) / 2 - dy / q * h * way, (a[1] + c[1]) / 2 + dx / q * h * way)


def person(s, x, y, h, coat, hat, near=(0.24, 0.52), far=(0.16, 0.48), what=None, way=1, sash=None, trim=None, lean=0.0):
    """somebody h high whose feet are at (x, y), turned a little to `way`; near, far: where the hands are (forward, up), in heights"""
    q = lambda u, v: (x + way * (u + lean * v) * h, y - v * h)
    f = 1.0 if h > 50 else 0.75
    dark = tuple(int(v * 0.80) for v in C[coat])
    a, b = q(-0.045, 0.765), q(far[0], far[1])
    s.limb([a, bent(a, b, h * 0.205, -way), b], h * 0.078, h * 0.052, dark, f)
    s.disc(*b, h * 0.022, SKIN, 0.6)
    for u in (-0.055, 0.075):
        s.fill([q(u - 0.045, 0.05), q(u + 0.045, 0.05), q(u + 0.085, 0.004), q(u - 0.04, 0.0)], C['dark'], 0.6)
    body = [q(-0.060, 0.800), q(-0.112, 0.760), q(-0.098, 0.560), q(-0.150, 0.250), q(-0.172, 0.055), q(-0.06, 0.030), q(0.06, 0.036), q(0.176, 0.050), q(0.140, 0.260), q(0.102, 0.560), q(0.104, 0.750), q(0.050, 0.800)]
    s.fill(curve(body, 5, True), C[coat], f)
    for u0, u1 in ((-0.050, -0.105), (0.006, -0.012), (0.060, 0.100)):      # how the coat falls
        s.line(curve([q(u0, 0.50), q(lerp(u0, u1, 0.4), 0.30), q(u1, 0.075)], 4), 0.7 * f, dark if coat != 'white' else (150, 138, 120))
    if trim:
        s.line([q(0.030, 0.79), q(0.022, 0.60), q(0.030, 0.06)], h * 0.020, C[trim], 255, s.d)
        s.line([q(-0.166, 0.070), q(0.168, 0.066)], h * 0.026, C[trim], 255, s.d)
    if sash:
        s.fill([q(-0.100, 0.575), q(0.104, 0.575), q(0.106, 0.525), q(-0.104, 0.525)], C[sash], 0.6)
        s.line([q(0.06, 0.53), q(0.085, 0.38)], h * 0.024, C[sash], 255, s.d)
    s.fill([q(-0.022, 0.84), q(0.024, 0.84), q(0.030, 0.79), q(-0.026, 0.79)], SKIN, 0)
    hx, hy = q(0.012, 0.880)
    s.disc(hx, hy, h * 0.047, SKIN, 0.7 * f, ry=h * 0.058)
    s.fill([q(0.000, 0.862), q(0.056, 0.868), q(0.048, 0.800), q(0.020, 0.812)], (52, 38, 34), 0)      # his beard
    if h > 50:
        s.line([q(0.026, 0.893), q(0.046, 0.893)], 0.8)
        s.line([q(0.026, 0.908), q(0.050, 0.912)], 0.7)
    s.disc(*q(0.000, 0.940), h * 0.072, C[hat], 0.7 * f, ry=h * 0.036)
    s.disc(*q(-0.012, 0.972), h * 0.046, C[hat], 0.7 * f, ry=h * 0.026)
    if h > 50:
        for k in (-0.03, 0.02):
            s.line([q(k - 0.03, 0.918), q(k + 0.03, 0.966)], 0.6)
    a, b = q(0.048, 0.765), q(near[0], near[1])
    hold = b
    e = bent(a, b, h * 0.205, way)
    if what == 'ladle':
        s.line([q(near[0] - 0.05, near[1] + 0.22), q(near[0] + 0.07, near[1] - 0.18)], 2.0, C['wood'], 255, s.d)
        s.line([q(near[0] - 0.05, near[1] + 0.22), q(near[0] + 0.07, near[1] - 0.18)], 0.6)
    elif what == 'stick':
        s.line([hold, q(near[0] + 0.15, near[1] + 0.10)], 2.0, C['wood'], 255, s.d)
        s.disc(*q(near[0] + 0.16, near[1] + 0.107), 3.6, C['white'], 0.8)
    elif what == 'rope':
        s.line([q(near[0] + 0.02, near[1] + 0.34), hold, q(near[0] - 0.02, 0.10)], 1.0, C['straw'])
    elif what == 'basket':
        s.fill([q(near[0] - 0.11, near[1] + 0.13), q(near[0] + 0.13, near[1] + 0.13), q(near[0] + 0.09, near[1] - 0.03), q(near[0] - 0.07, near[1] - 0.03)], C['straw'], 0.9)
        for k in range(5):
            s.line([q(near[0] - 0.09 + 0.045 * k, near[1] + 0.12), q(near[0] - 0.06 + 0.035 * k, near[1] - 0.02)], 0.6)
    elif what == 'broom':
        s.line([q(near[0] - 0.05, near[1] + 0.22), q(near[0] + 0.12, 0.10)], 1.6, C['wood'], 255, s.d)
        s.fill([q(near[0] + 0.10, 0.12), q(near[0] + 0.15, 0.12), q(near[0] + 0.25, 0.0), q(near[0] + 0.06, 0.0)], C['straw'], 0.8)
    elif what == 'oar':
        s.line([q(near[0] - 0.12, near[1] + 0.36), q(near[0] + 0.24, -0.20)], 1.8, C['wood'], 255, s.d)
    s.limb([a, e, b], h * 0.086, h * 0.058, C[coat], f)
    s.disc(*b, h * 0.024, SKIN, 0.6)
    if what == 'lamp':
        lx, ly = q(near[0] + 0.03, near[1] + 0.07)
        for i in range(18):      # (the only gold in the towers)
            t = TAU * i / 18
            s.line([(lx + 5.5 * math.cos(t), ly + 5.5 * math.sin(t)), (lx + (12.5 if i % 2 else 9.0) * math.cos(t), ly + (12.5 if i % 2 else 9.0) * math.sin(t))], 1.1, GOLD)
        s.disc(lx, ly, 4.2, GOLD, 0.8)
        s.disc(lx, ly, 1.8, C['lime'])
    elif what == 'jar':
        s.fill(curve([q(near[0] - 0.05, near[1] + 0.14), q(near[0] - 0.09, near[1] + 0.05), q(near[0] - 0.03, near[1] - 0.05), q(near[0] + 0.05, near[1] - 0.05), q(near[0] + 0.11, near[1] + 0.05), q(near[0] + 0.07, near[1] + 0.14)], 4, True), C['brick'], 0.8)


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


# ------------------------------------------------------------------ the rooms, from the top
def head(s):
    # under the dome: nothing. A floor, and the lime left as it is
    x0, y0 = P(-0.5, -0.1)
    x1, y1 = P(0.5, 0.80)
    s.rect(x0, y0, x1, y1, C['lime'], 0)
    s.rect(x0, P(0, 0.772)[1], x1, y1, C['stone'], 1.0)


def neck(s):
    s.rect(P(-1.2, 0)[0], P(0, 1.10)[1], P(1.2, 0)[0], P(0, 1.565)[1], C['red'], 0)      # (under the roof of the shoulders: rafters)
    for q in (-1, 1):
        for i in range(11):
            a, b = P(q * (0.24 + 0.085 * i), 1.565), P(q * (0.20 + 0.055 * i), 1.10)
            s.line([a, b], 3.0, C['wood'], 255, s.d)
            s.line([(a[0] + 1.6, a[1]), (b[0] + 1.6, b[1])], 0.7)
    s.rect(P(-1.2, 0)[0], P(0, 1.535)[1], P(1.2, 0)[0], P(0, 1.565)[1], C['wood'], 0.9)
    x0, y0 = P(-0.215, 0.80)
    x1, y1 = P(0.215, 1.62)
    s.rect(x0, y0, x1, y1, C['orp'], 1.3)
    l, r = P(-0.165, 0)[0], P(0.165, 0)[0]
    n, m = 7, 8
    dy = (y1 - y0 - 4) / n
    for back in (True, False):      # a stair round a post: what goes round behind it first
        for j in range(n):
            if (j % 2 == 1) != back:
                continue
            a, b = (r, l) if back else (l, r)
            y = y0 + 4 + j * dy
            top, low = [], []
            for i in range(m):
                xa, xb = lerp(a, b, i / m), lerp(a, b, (i + 1) / m)
                yy = y + dy * i / m
                top += [(xa, yy), (xb, yy)]
                low += [(xa, yy + 7.5), (xb, yy + 7.5 + dy / m)]
            s.fill(top + low[::-1], C['stone'] if back else C['white'], 0.9)
        if back:
            s.rect(CX - 4.0, y0, CX + 4.0, y1, C['red'], 0.9)
    person(s, P(0.055, 0)[0], y0 + 4 + dy * 4.62, 30, 'turq', 'white', (0.16, 0.5), (0.1, 0.45), None, 1)


def lungs(s):
    y0, y1 = P(0, 1.565)[1], P(0, 2.42)[1]
    for q in (-1, 1):
        a, b = sorted((P(q * 0.27, 0)[0], P(q * 1.12, 0)[0]))
        s.rect(a, y0, b, y1, C['sky'], 0)
        s.rect(a, y0, b, y0 + 9, C['mal'], 0.9)
        s.rect(a, P(0, 2.36)[1] - 26, b, P(0, 2.36)[1], C['turq'], 0.9)
        for j in range(22):
            s.line([(lerp(a, b, j / 21), P(0, 2.36)[1] - 26), (lerp(a, b, j / 21), P(0, 2.36)[1])], 0.6, (40, 84, 86))
        for j in range(3):      # three tall windows each, and before each a curtain that has just filled
            x = lerp(P(q * 0.29, 0)[0], P(q * 0.82, 0)[0], (j + 0.5) / 3)
            w = 0.078 * U
            top = P(0, 1.645)[1]
            s.fill(arch(x - w, x + w, P(0, 2.36)[1], top + 38, 32), C['night'], 1.2)
            swell = q * (21 + 8 * math.sin(j * 2.1 + q))
            f = lambda u, v: (x + lerp(-w, w, u) + swell * math.sin(math.pi * min(1.0, v * 0.92)) ** 1.3 * (0.45 + 0.55 * u if q > 0 else 1.0 - 0.55 * u) + 1.6 * math.sin(v * 9 + u * 7), lerp(top + 14, P(0, 2.33)[1] - 7 * abs(math.sin(u * 5 + j)), v))
            edge = [f(0, i / 14) for i in range(15)] + [f(i / 9, 1) for i in range(1, 10)] + [f(1, 1 - i / 14) for i in range(1, 15)]
            s.fill(edge, C['white'], 1.1)
            for u, tone in ((0.14, 190), (0.30, 160), (0.47, 196), (0.63, 158), (0.82, 184)):
                l = [f(u + 0.02 * math.sin(v * 0.7), v / 14) for v in range(15)]
                s.line(l, 3.4, (tone, tone - 4, tone - 14), 255, s.d)
                s.line([(x_ + 1.6, y_) for x_, y_ in l], 0.6, (118, 108, 98))
            s.line([(x - w - 6, top + 13), (x + w + 6, top + 13)], 2.2, C['wood'], 255, s.d)
            s.line([(x - w - 6, top + 12), (x + w + 6, top + 12)], 0.7)
        s.rect(a, P(0, 2.36)[1], b, y1, C['stone'], 1.0)
        person(s, P(q * 0.70, 0)[0], P(0, 2.372)[1], 72, 'mal', 'white', (0.20, 0.78), (0.17, 0.60), 'rope', -q, 'red', 'orp')


def heart(s):
    # a little to one side, as it is
    a, b = P(-0.265, 0)[0], P(0.265, 0)[0]
    y0, y1 = P(0, 1.60)[1], P(0, 2.42)[1]
    s.rect(a, y0, b, y1, C['red'], 1.5)
    s.fill(arch(a + 9, b - 9, P(0, 2.36)[1], P(0, 1.86)[1], 44), (88, 26, 28), 1.2)
    s.line(arch(a + 5, b - 5, P(0, 2.36)[1], P(0, 1.855)[1], 47), 1.4, GOLD)
    x, y = P(0.055, 2.07)
    s.line([(x - 6, y0 + 14), (x - 13, y - 36)], 1.2, C['straw'])
    s.line([(x + 6, y0 + 14), (x + 13, y - 36)], 1.2, C['straw'])
    s.disc(x, y, 41, C['wood'], 1.3)
    s.disc(x, y, 34, C['orp'], 1.0)
    s.disc(x, y, 21, None, 0.7)
    for i in range(24):
        t = TAU * i / 24
        s.disc(x + 37.5 * math.cos(t), y + 37.5 * math.sin(t), 1.7, GOLD)
        s.line([(x + 34 * math.cos(t), y + 34 * math.sin(t)), (x + 21 * math.cos(t + 0.13), y + 21 * math.sin(t + 0.13))], 0.6, (132, 92, 58))
    s.disc(x, y, 7, C['red'], 0.7)
    s.rect(a, P(0, 2.36)[1], b, y1, C['stone'], 1.0)
    person(s, P(-0.175, 0)[0], P(0, 2.372)[1], 72, 'az', 'white', (0.24, 0.70), (0.13, 0.52), 'stick', 1, 'orp', 'orp')


def kitchen(s):
    y0, y1 = P(0, 2.42)[1], P(0, 3.06)[1]
    a, b = P(-0.86, 0)[0], P(0.86, 0)[0]
    s.rect(a, y0, b, y1, C['ochre'], 1.5)
    foot = P(0, 3.01)[1]
    s.rect(a, y0, b, y0 + 15, C['soot'], 0.9)
    for i in range(21):      # what hangs under the beam
        x = lerp(a + 20, b - 20, i / 20)
        l = 9 + 7 * ((i * 7) % 5) / 4
        s.line([(x, y0 + 15), (x, y0 + 15 + l)], 0.8)
        if i % 3 == 0:
            s.disc(x, y0 + 18 + l, 4.6, C['brick'], 0.7, ry=3.2)
        elif i % 3 == 1:
            s.fill([(x - 2, y0 + 15 + l), (x + 2, y0 + 15 + l), (x + 4, y0 + 27 + l), (x - 4, y0 + 27 + l)], C['sage'], 0.6)
    for j in range(3):
        x = P(-0.40 + 0.40 * j, 0)[0]
        s.fill(arch(x - 37, x + 37, foot, foot - 58, 38), C['stone'], 1.1)
        s.fill(arch(x - 30, x + 30, foot, foot - 57, 32), C['dark'], 1.0)
        for dx, h, c in ((-17, 26, 'fire'), (-9, 36, 'fire'), (0, 42, 'fire'), (9, 34, 'fire'), (16, 25, 'fire'), (-12, 21, 'straw'), (-3, 25, 'straw'), (6, 23, 'straw'), (13, 17, 'straw')):
            w = 4.4 if c == 'fire' else 2.6
            s.fill(curve([(x + dx - w, foot - 3), (x + dx - w * 0.9, foot - h * 0.40), (x + dx + 2.0, foot - h), (x + dx + w * 0.8, foot - h * 0.45), (x + dx + w, foot - 3)], 4), C[c], 0.5, (88, 26, 20))
        s.fill(curve([(x - 25, foot - 56), (x - 21, foot - 40), (x, foot - 32), (x + 21, foot - 40), (x + 25, foot - 56)], 5), C['soot'] if j != 1 else C['brick'], 1.0)
        s.line([(x - 28, foot - 56), (x + 28, foot - 56)], 2.4, C['orp'] if j != 1 else C['straw'], 255, s.d)
        s.line([(x - 28, foot - 57.5), (x + 28, foot - 57.5)], 0.8)
        for g in range(3):      # what goes up from it
            s.line(curve([(x - 10 + 10 * g, foot - 61), (x - 14 + 10 * g, foot - 68), (x - 7 + 10 * g, foot - 75), (x - 11 + 10 * g, foot - 82)], 4), 0.8, (216, 206, 190))
    for x, way, w, near in ((-0.612, 1, 'ladle', (0.27, 0.62)), (-0.200, -1, 'ladle', (0.27, 0.62)), (0.200, 1, 'ladle', (0.27, 0.60)), (0.612, -1, 'basket', (0.24, 0.50))):
        person(s, P(x, 0)[0], foot + 1, 80, 'white', 'white', near, (0.17, 0.50), w, way, 'red')
    s.rect(a, foot, b, y1, C['stone'], 1.0)


def stores(s):
    y0, y1 = P(0, 3.06)[1], P(0, 3.42)[1]
    a, m, b = P(-0.86, 0)[0], P(0.04, 0)[0], P(0.86, 0)[0]
    s.rect(a, y0, m, y1, C['plum'], 1.5)      # the cellar: that is the liver
    s.rect(m, y0, b, y1, C['sage'], 1.5)      # and the granary
    foot = P(0, 3.38)[1]
    s.rect(a, foot - 21, m - 3, foot - 17, C['wood'], 0.7)
    for j in range(8):
        x = lerp(P(-0.635, 0)[0], P(-0.035, 0)[0], j / 7)
        s.fill(curve([(x - 2.5, foot), (x - 9, foot - 26), (x - 5, foot - 43), (x + 5, foot - 43), (x + 9, foot - 26), (x + 2.5, foot)], 5, True), C['orp'] if (j * 5) % 3 else C['brick'], 1.0)
        s.rect(x - 4, foot - 50, x + 4, foot - 41, C['white'], 0.8)
        s.line([(x - 8, foot - 29), (x + 8, foot - 29)], 0.7)
    for j in range(4):
        x = lerp(P(0.32, 0)[0], P(0.60, 0)[0], j / 3)
        s.fill(curve([(x - 13, foot), (x - 15, foot - 17), (x - 5, foot - 30), (x + 5, foot - 30), (x + 15, foot - 17), (x + 13, foot)], 5, True), C['white'], 1.0)
        s.line(curve([(x - 6, foot - 5), (x - 8, foot - 16), (x - 1, foot - 29)], 4), 0.6, (140, 128, 110))
        s.line([(x - 5, foot - 30), (x - 8, foot - 37), (x, foot - 31), (x + 8, foot - 37), (x + 5, foot - 30)], 0.8)
    s.fill(curve([(P(0.07, 0)[0], foot), (P(0.13, 0)[0], foot - 24), (P(0.17, 0)[0], foot - 31), (P(0.21, 0)[0], foot - 23), (P(0.265, 0)[0], foot)], 6), C['straw'], 1.0)
    rng = np.random.default_rng(3)
    for i in range(70):
        u, v = rng.random(), rng.random()
        s.line([(lerp(P(0.10, 0)[0], P(0.24, 0)[0], u), foot - 1 - 25 * v * (1 - abs(2 * u - 1)))] * 2, 1.0, (112, 84, 46))
    s.rect(a, foot, b, y1, C['stone'], 1.0)


def canal(s):
    y0, y1 = P(0, 3.42)[1], P(0, 4.16)[1]
    a, b = P(-0.95, 0)[0], P(0.95, 0)[0]
    s.rect(a, y0, b, y1, C['ochre'], 1.5)
    rng = np.random.default_rng(8)
    n = 5
    ys = [lerp(y0 + 20, y1 - 20, i / (n - 1)) for i in range(n)]
    x0, x1 = P(-0.50, 0)[0], P(0.50, 0)[0]
    r = (ys[1] - ys[0]) / 2
    line = [(P(-0.66, 0)[0], ys[0])]
    for i in range(n):
        e0, e1 = (x0, x1) if i % 2 == 0 else (x1, x0)
        line += [(e0, ys[i]), (e1, ys[i])]
        if i < n - 1:
            for q in range(1, 12):
                t = math.pi * q / 12
                line.append((e1 + (1 if i % 2 == 0 else -1) * r * math.sin(t), ys[i] + r - r * math.cos(t)))
    for w, c in ((26.0, INK), (24.0, C['white']), (18.6, INK), (17.0, C['turq'])):
        s.line(line, w, c, 255, s.d)
    for k in (-5.0, -1.4, 2.4, 5.8):      # the water, line by line
        s.line([(x, y + k) for x, y in line], 0.7, (142, 184, 180) if k != 2.4 else (34, 82, 88), 190)
    for i in range(n - 1):      # trees along it
        for j in range(9):
            x = lerp(x0 + 6, x1 - 6, (j + 0.5) / 9) + rng.uniform(-5, 5)
            y = ys[i] + r + 7
            s.line([(x, y), (x, y - 6)], 1.0)
            s.fill(curve([(x, y - 16), (x + 3.6, y - 9), (x, y - 4), (x - 3.6, y - 9)], 4, True), C['mal'], 0.7)
    for i, t, c in ((0, 0.30, 'red'), (1, 0.62, 'plum'), (2, 0.22, 'red'), (3, 0.74, 'az'), (4, 0.44, 'red')):
        x, y = lerp(x0, x1, t), ys[i] + 3
        w = 1 if i % 2 == 0 else -1
        person(s, x, y - 1, 36, 'white', 'red', (0.26, 0.56), (0.20, 0.50), 'oar', -w)
        s.fill(curve([(x - 25, y - 9), (x - 15, y + 3), (x, y + 6), (x + 15, y + 3), (x + 25, y - 9), (x + 12, y - 3), (x - 12, y - 3)], 4, True), C[c], 1.0)
        s.line([(x - 13, y + 0.5), (x + 13, y + 0.5)], 0.8, C['orp'])


def cisterns(s):
    # two halls under the ground, each with a row of columns, and water that stands half way up them
    y0, y1 = P(0, 4.16)[1], P(0, 4.62)[1]
    a, b = P(-0.95, 0)[0], P(0.95, 0)[0]
    s.rect(a, y0, b, y1, C['brick'], 1.5)
    for q in (-1, 1):
        x0, x1 = sorted((P(q * 0.075, 0)[0], P(q * 0.755, 0)[0]))
        n = 4
        level = y0 + 58
        s.rect(x0, y0 + 12, x1, y1 - 8, C['night'], 1.2)
        s.rect(x0, level, x1, y1 - 8, C['az'], 0)
        w = (x1 - x0) / n
        for j in range(n):
            u0, u1 = x0 + j * w, x0 + (j + 1) * w
            l = arch(u0 + 3, u1 - 3, level, y0 + 40, 21)
            s.line(l, 1.0, C['orp'])
            s.line([(x, 2 * level - y) for x, y in l if 2 * level - y < y1 - 10], 0.7, C['sky'], 150)      # (and once more in the water)
        for j in range(1, n):
            u = x0 + j * w
            s.rect(u - 2.6, y0 + 38, u + 2.6, level + 14, C['stone'], 0.8)
        for g in range(7):
            yy = level + 3 + g * 4.4
            for i in range(9):
                u = lerp(x0 + 6, x1 - 12, (i + 0.5 * (g % 2)) / 9)
                s.line([(u, yy), (u + 7, yy)], 0.6, C['sky'], 170)
        s.line([(x0, level), (x1, level)], 1.0, C['white'])


def legs(s):
    cs = ['rose', 'white', 'sage', 'orp', 'white', 'sky', 'rose']
    down = {(-1, 0): 'turq', (-1, 1): 'red', (-1, 3): 'orp', (1, 0): 'red', (1, 2): 'white', (1, 4): 'plum', (1, 5): 'turq'}
    for q in (-1, 1):
        a, b = sorted((P(q * 0.02, 0)[0], P(q * 0.95, 0)[0]))
        n = 7
        for j in range(n):
            y0, y1 = P(0, 4.62 + 0.415 * j)[1], P(0, 4.62 + 0.415 * (j + 1))[1]
            s.rect(a, y0, b, y1, C[cs[(j + (3 if q > 0 else 0)) % 7]], 1.3)
            s.rect(a, y1 - 5, b, y1, C['stone'], 0.9)
            for i in range(9):      # (a band of tiles, or of paint)
                s.line([(lerp(a, b, i / 8), y0 + 5), (lerp(a, b, (i + 0.5) / 8), y0 + 11), (lerp(a, b, (i + 1) / 8), y0 + 5)], 0.7, INK, 120)
            m = 9
            l, r = P(q * 0.155, 0)[0], P(q * lerp(0.67, 0.385, j / 6), 0)[0]
            if j % 2:
                l, r = r, l
            if j < 3 or j == 4:      # doors, dark
                x = lerp(l, r, 0.90)
                s.fill(arch(x - 9, x + 9, y0 + 50, y0 + 30, 13), C['night'], 0.9)
            top, low = [], []
            for i in range(m):      # a flight to each storey, to and fro
                xa, xb = lerp(l, r, i / m), lerp(l, r, (i + 1) / m)
                yy = lerp(y0 + 13, y1 - 5, i / m)
                top += [(xa, yy), (xb, yy)]
                low += [(xa, min(yy + 13, y1 - 5)), (xb, min(yy + 13 + (y1 - y0 - 18) / m, y1 - 5))]
            s.fill(top + [(r, y1 - 5)] + low[::-1], C['stone'], 0.9)
            way = 1 if r > l else -1
            s.line([(l, y0 - 6 + 13), (r, y1 - 5 - 21)], 0.9)      # its rail
            for i in range(0, m + 1, 2):
                s.line([(lerp(l, r, i / m), lerp(y0 + 13, y1 - 5, i / m) - 1), (lerp(l, r, i / m), lerp(y0 + 7, y1 - 26, i / m))], 0.7)
            if (q, j) in down:
                t = 0.42 if (j + q) % 2 else 0.66
                i = int(t * m)
                person(s, lerp(l, r, (i + 0.5) / m), lerp(y0 + 13, y1 - 5, i / m), 37, down[(q, j)], 'white' if down[(q, j)] != 'white' else 'red', (0.16, 0.52), (0.12, 0.46), ('jar', None, 'basket')[(j + q) % 3], way)
            if (q, j) == (-1, 5):      # and the one who goes up
                i = 4
                person(s, lerp(l, r, (i + 0.5) / m), lerp(y0 + 13, y1 - 5, i / m), 37, 'plum', 'white', (0.24, 0.66), (0.10, 0.44), 'lamp', -way)
        for off, c in ((0.0, 'turq'), (0.030, 'red')):
            l = curve([P(q * (0.795 - off), 4.60), P(q * (0.735 - off), 5.15), P(q * (0.620 - off), 5.62), P(q * (0.552 - off), 5.95), P(q * (0.570 - off), 6.32), P(q * (0.535 - off), 6.72), P(q * (0.412 - off), 7.20), P(q * (0.362 - off), 7.52)], 8)
            s.line(l, 4.2, INK, 255, s.d)
            s.line(l, 2.8, C[c], 255, s.d)
        # at the knee a wheel, which turns when one sits down
        x, y = P(q * 0.365, 5.93)
        s.disc(x, y, 39, C['night'], 1.3)
        for i in range(24):
            t = TAU * i / 24
            s.fill([(x + 27 * math.cos(t), y + 27 * math.sin(t)), (x + 36 * math.cos(t), y + 36 * math.sin(t)), (x + 36 * math.cos(t + 0.17), y + 36 * math.sin(t + 0.17)), (x + 27 * math.cos(t + 0.17), y + 27 * math.sin(t + 0.17))], C['wood'], 0.6)
        s.disc(x, y, 27, C['mal'], 0.9)
        s.disc(x, y, 23, C['night'], 0.7)
        for i in range(8):
            t = TAU * i / 8 + 0.1
            s.line([(x, y), (x + 24 * math.cos(t), y + 24 * math.sin(t))], 2.6, C['orp'], 255, s.d)
        s.disc(x, y, 5.5, GOLD, 0.8)
        # and at the bottom a gate
        s.rect(a, P(0, 7.525)[1], b, P(0, 8.0)[1], C['turq'], 1.3)
        x = P(q * 0.315, 0)[0]
        s.fill(arch(x - 28, x + 28, P(0, 7.99)[1], P(0, 7.785)[1], 30), C['orp'], 1.0)
        s.fill(arch(x - 22, x + 22, P(0, 7.99)[1], P(0, 7.79)[1], 25), C['night'], 1.0)
        for i in range(3):      # (tiles over it)
            s.line([(a, P(0, 7.555 + 0.045 * i)[1]), (b, P(0, 7.555 + 0.045 * i)[1])], 0.7, (38, 84, 86))
    person(s, P(0.500, 0)[0], P(0, 7.978)[1], 42, 'red', 'white', (0.22, 0.50), (0.16, 0.44), 'broom', -1)


def arms(s):
    for q in (-1, 1):
        g = [P(q * x, y) for x, y in ((0.80, 1.38), (1.30, 1.60), (1.52, 3.0), (2.05, 4.16), (1.40, 4.20), (0.80, 2.20))]
        s.fill(g, C['rose'], 0)
        # an arcade that goes down with the arm: bays of piers, each a step lower
        top = [(0.98, 1.72), (1.10, 2.20), (1.24, 2.70), (1.41, 3.14), (1.58, 3.58), (1.73, 4.00)]
        for j in range(15):
            t = j / 14 * 5
            i = min(4, int(t))
            f = t - i
            c = (lerp(top[i][0], top[i + 1][0], f) - 0.012, lerp(top[i][1], top[i + 1][1], f))
            x, y = P(q * c[0], c[1])
            s.fill(arch(x - 17, x + 17, y + 17, y - 2, 16), C['white'], 0.8)
            s.fill(arch(x - 13, x + 13, y + 17, y - 1, 13), C['night' if j % 3 else 'red'], 0.9)
            s.rect(x - 22, y + 17, x + 22, y + 22, C['stone'], 0.9)
            s.line([(x - 20, y + 22), (x - 14, y + 28)], 0.8)
            s.line([(x + 20, y + 22), (x + 14, y + 28)], 0.8)
        # the hand is a garden seen from above: a basin in the palm, a rill to every finger, and at the end of each a lamp
        box = lambda v0, v1: [P(q * hand(p)[0], hand(p)[1]) for p in ((-0.5, v0), (0.5, v0), (0.5, v1), (-0.5, v1))]
        s.fill(box(0.03, 1.2), C['stone'], 0)
        at = lambda p: P(q * hand(p)[0], hand(p)[1])
        mid = (0.012, 0.235)
        for p in ((0.085, 0.13), (-0.075, 0.13), (0.10, 0.31), (-0.09, 0.31), (0.012, 0.345)):
            s.disc(*at(p), 5.6, C['mal'], 0.7)
        for p in TIPS + [(0.0, -0.02)]:
            u = (lerp(mid[0], p[0], 0.45), lerp(mid[1], p[1], 0.62))
            if p[1] > 0.4:
                u = (p[0], 0.40)
            l = curve([at(mid), at(u), at(p)], 6)
            s.line(l, 4.4, INK, 255, s.d)
            s.line(l, 3.0, C['turq'], 255, s.d)
        x, y = at(mid)
        s.fill([(x + 13 * math.cos(TAU * i / 8 + 0.4), y + 13 * math.sin(TAU * i / 8 + 0.4)) for i in range(8)], C['white'], 0.9)
        s.fill([(x + 9.6 * math.cos(TAU * i / 8 + 0.4), y + 9.6 * math.sin(TAU * i / 8 + 0.4)) for i in range(8)], C['turq'], 0.8)
        s.disc(x, y, 1.8, C['lime'])
        s.fill(box(-0.07, 0.03), C['turq'], 1.2)
        for p in TIPS:
            s.disc(*at(p), 4.0, GOLD, 0.8)
        for off, c in ((0.0, 'red'),):      # a bell rope, from the red room to the wrist
            l = curve([P(q * 0.27, 1.60), P(q * 0.80, 1.60), P(q * 1.02, 1.90), P(q * 1.135, 2.42), P(q * 1.30, 2.95), P(q * 1.49, 3.42), P(q * 1.66, 3.86), P(q * 1.72, 4.02)], 8)
            s.line(l, 3.4, INK, 255, s.d)
            s.line(l, 2.0, RED, 255, s.d)


# ------------------------------------------------------------------ what grows beside it
def leaf_(s, at, ang, l, w, c, lobes=0, ic=DULL, tip=1.0):
    """one leaf from its stalk; lobes: how often it is cut"""
    n = 26
    a, b = [], []
    for i in range(n + 1):
        t = i / n
        e = math.sin(math.pi * t ** 0.82) ** tip
        if lobes:
            e *= 0.46 + 0.54 * abs(math.sin(math.pi * lobes * t ** 0.9)) ** 0.7
        a.append((t * l, e * w / 2))
        b.append((t * l, -e * w / 2))
    ca, sa = math.cos(ang), math.sin(ang)
    bow = lambda p: (at[0] + p[0] * ca - (p[1] + 0.10 * p[0] * p[0] / l) * sa, at[1] + p[0] * sa + (p[1] + 0.10 * p[0] * p[0] / l) * ca)
    s.fill([bow(p) for p in a + b[::-1]], c, 0.9, ic)
    s.line([bow((t * l / 8, 0)) for t in range(9)], 0.8, ic)
    if w > 9:
        for i in range(1, 6):
            t = i / 6.5
            for q in (-1, 1):
                s.line([bow((t * l, 0)), bow((min(l, (t + 0.13) * l), q * w * 0.36 * math.sin(math.pi * (t + 0.05))))], 0.5, ic, 200)


def roots(s, x, y, h, rng, c=(148, 108, 72), n=5, tap=True):
    if tap:
        s.limb(curve([(x, y - 2), (x + rng.uniform(-4, 4), y + h * 0.4), (x + rng.uniform(-10, 10), y + h)], 6), 11, 1.0, c, 0.8, DULL)
    for i in range(n):
        q = -1 if i % 2 else 1
        t = (i + 1) / (n + 1)
        a = (x + q * 2, y + h * t * (0.75 if tap else 0.05))
        l = h * rng.uniform(0.45, 0.75) * (1 - 0.35 * t)
        s.line(curve([a, (a[0] + q * l * 0.45, a[1] + l * 0.22), (a[0] + q * l * 0.7, a[1] + l * 0.62), (a[0] + q * l * rng.uniform(0.75, 1.05), a[1] + l)], 5), 1.0, c)


GREENS = [(78, 116, 88), (96, 128, 92), (62, 102, 92), (112, 132, 84)]


def poppy(s, x, y, h, rng):
    roots(s, x, y, h * 0.20, rng)
    for i, (dx, up) in enumerate(((-0.16, 0.86), (0.03, 1.0), (0.20, 0.72))):
        l = curve([(x, y), (x + dx * h * 0.45, y - up * h * 0.45), (x + dx * h, y - up * h)], 8)
        s.limb(l, 3.4, 2.0, GREENS[1], 0.7, DULL)
        for t, q in ((0.22, -1), (0.38, 1), (0.55, -1)):
            p = l[int(t * (len(l) - 1))]
            leaf_(s, p, -math.pi / 2 + q * rng.uniform(0.75, 1.05), h * 0.20 * (1.2 - t), h * 0.075, GREENS[(i + int(t * 9)) % 4], 4)
        e = l[-1]
        if i == 0:      # one in bud, one in flower, one that is over
            s.fill(curve([(e[0] - 1, e[1]), (e[0] - 11, e[1] + 10), (e[0] - 8, e[1] + 27), (e[0] + 1, e[1] + 26), (e[0] + 4, e[1] + 9)], 5, True), GREENS[3], 0.9, DULL)
        elif i == 1:
            for a, w in ((-2.45, 27), (-0.70, 27), (-1.57, 32)):
                s.fill(curve([e, (e[0] + w * 1.0 * math.cos(a - 0.62), e[1] + w * math.sin(a - 0.62)), (e[0] + w * 1.35 * math.cos(a), e[1] + w * 1.25 * math.sin(a)), (e[0] + w * 1.0 * math.cos(a + 0.62), e[1] + w * math.sin(a + 0.62))], 6, True), (170, 58, 46) if w < 30 else (190, 78, 60), 0.9, (84, 26, 26))
            s.disc(e[0], e[1] - 9, 6.5, (54, 46, 40), 0.7)
            for k in range(11):
                t = math.pi + math.pi * k / 10
                s.line([(e[0], e[1] - 9), (e[0] + 13 * math.cos(t), e[1] - 9 + 13 * math.sin(t))], 0.7, DULL)
        else:
            s.disc(e[0], e[1] - 9, 11, GREENS[3], 0.9, DULL, ry=12)
            s.fill([(e[0] - 11, e[1] - 21), (e[0] + 11, e[1] - 21), (e[0] + 7, e[1] - 26), (e[0] - 7, e[1] - 26)], C['straw'], 0.8, DULL)
            for k in (-5, 0, 5):
                s.line(curve([(e[0] + k * 0.6, e[1] - 20), (e[0] + k, e[1] - 9), (e[0] + k * 0.5, e[1] + 2)], 4), 0.6, DULL)


def foxglove(s, x, y, h, rng):
    roots(s, x, y, h * 0.17, rng, n=7, tap=False)
    for i in range(7):
        a = -math.pi / 2 + (i - 3) * 0.42
        leaf_(s, (x, y - 2), a, h * (0.34 - 0.03 * abs(i - 3)), h * 0.10, GREENS[i % 4])
    l = curve([(x, y), (x + 5, y - h * 0.5), (x - 2, y - h)], 10)
    s.limb(l, 4.6, 1.4, GREENS[1], 0.7, DULL)
    for j in range(15):
        t = 0.38 + 0.58 * j / 14
        p = l[int(t * (len(l) - 1))]
        q = -1 if j % 2 else 1
        w = lerp(15, 5, j / 14)
        e = lambda u, v: (p[0] + q * (u * 0.80 + v * 0.25) * w, p[1] + (u * 0.62 - v * 0.62) * w)
        s.fill(curve([e(0.1, 0), e(0.7, 0.42), e(1.6, 0.48), e(2.05, 0.72), e(2.15, -0.1), e(2.0, -0.70), e(1.5, -0.46), e(0.7, -0.40)], 4, True), (150, 74, 96) if j % 3 else (170, 96, 112), 0.8, (74, 30, 48))
        s.disc(*e(2.02, 0.0), w * 0.26, (218, 196, 190), 0.5)


def licorice(s, x, y, h, rng):
    s.limb(curve([(x - h * 0.27, y + h * 0.13), (x - h * 0.1, y + h * 0.05), (x, y), (x + h * 0.12, y + h * 0.08), (x + h * 0.28, y + h * 0.10)], 6), 4, 8, (156, 110, 62), 0.8, DULL)
    roots(s, x, y, h * 0.14, rng, n=4, tap=False)
    for i, (dx, up) in enumerate(((-0.20, 0.80), (0.02, 1.0), (0.23, 0.76))):
        l = curve([(x, y), (x + dx * h * 0.35, y - up * h * 0.55), (x + dx * h, y - up * h)], 10)
        s.limb(l, 3.0, 1.0, GREENS[0], 0.6, DULL)
        for j in range(4):
            p = l[int((0.34 + 0.19 * j) * (len(l) - 1))]
            q = -1 if (j + i) % 2 else 1
            m = curve([p, (p[0] + q * h * 0.08, p[1] - h * 0.030), (p[0] + q * h * 0.175, p[1] - h * 0.018)], 7)
            s.line(m, 0.9, DULL)
            for k in range(1, 7):
                e = m[int(k / 6 * (len(m) - 1))]
                for g in (-1, 1):
                    leaf_(s, e, (0 if q > 0 else math.pi) + g * 1.10 * q, h * 0.046, h * 0.020, GREENS[(j + k) % 4])
            for k in range(3):
                e = (p[0] - q * (4 + 4 * k), p[1] - 5 - 7 * k)
                s.fill(curve([e, (e[0] - q * 5, e[1] - 6), (e[0] - q * 1, e[1] - 11), (e[0] + q * 4, e[1] - 5)], 4, True), (112, 118, 164), 0.7, (44, 46, 86))


def rhubarb(s, x, y, h, rng):
    s.fill(curve([(x - 17, y - 6), (x - 22, y + 14), (x - 10, y + 40), (x + 1, y + 62), (x + 10, y + 38), (x + 22, y + 13), (x + 16, y - 6)], 6, True), (170, 104, 48), 1.0, DULL)
    for k in range(5):
        s.line(curve([(x - 18 + 3 * k, y + 4 + 9 * k), (x, y + 8 + 9 * k), (x + 18 - 3 * k, y + 3 + 9 * k)], 4), 0.7, (96, 52, 26))
    roots(s, x, y + 34, h * 0.13, rng, n=4, tap=False)
    l = curve([(x, y - 4), (x + 3, y - h * 0.5), (x - 3, y - h)], 10)
    s.limb(l, 5.5, 2.0, (150, 70, 56), 0.7, DULL)
    for j in range(17):      # a plume of small flowers
        t = 0.52 + 0.46 * j / 16
        p = l[int(t * (len(l) - 1))]
        q = -1 if j % 2 else 1
        r = lerp(0.115, 0.03, j / 16) * h
        m = curve([p, (p[0] + q * r * 0.6, p[1] - r * 0.6), (p[0] + q * r, p[1] - r * 1.25)], 6)
        s.line(m, 1.0, (150, 70, 56))
        for k in range(9):
            e = m[int((0.25 + 0.75 * k / 8) * (len(m) - 1))]
            s.disc(e[0] + rng.uniform(-3, 3), e[1] + rng.uniform(-3, 3), 2.6, (196, 172, 128) if k % 3 else (178, 104, 84), 0.5, (92, 50, 34))
    for i, (a, r) in enumerate(((-2.72, 0.33), (-0.42, 0.33), (-2.16, 0.42), (-0.98, 0.42))):
        e = (x + r * h * 0.62 * math.cos(a), y - 6 + r * h * 0.62 * math.sin(a))
        s.limb(curve([(x, y - 4), ((x + e[0]) / 2, (y + e[1]) / 2 - 8), e], 6), 5.0, 3.0, (150, 62, 52), 0.7, DULL)
        for g in (-1.15, -0.60, 0.0, 0.60, 1.15):      # five fingers to a leaf
            leaf_(s, e, a + g, h * (0.215 - 0.045 * abs(g)), h * 0.092, GREENS[i % 4], 3)


def iris(s, x, y, h, rng):
    s.limb(curve([(x - 44, y + 4), (x - 20, y + 10), (x + 6, y + 6), (x + 34, y + 12)], 6), 12, 15, (158, 122, 80), 0.9, DULL)
    roots(s, x, y + 9, h * 0.13, rng, n=8, tap=False)
    for i, (a, l) in enumerate(((-0.52, 0.60), (0.50, 0.58), (-0.30, 0.76), (0.30, 0.72), (-0.12, 0.84))):
        e = (x + math.sin(a) * h * l, y - math.cos(a) * h * l)
        n = (math.cos(a), math.sin(a))
        s.fill(curve([(x - 5 + 5 * i * 0.4, y), (lerp(x, e[0], 0.5) - n[0] * 8, lerp(y, e[1], 0.5) - n[1] * 8), e, (lerp(x, e[0], 0.5) + n[0] * 8, lerp(y, e[1], 0.5) + n[1] * 8), (x + 5 + 5 * i * 0.4, y)], 7), GREENS[i % 4], 0.9, DULL)
        s.line([(x + 2 * i * 0.4, y - 4), (lerp(x, e[0], 0.97), lerp(y, e[1], 0.97))], 0.6, DULL)
    l = curve([(x + 2, y), (x + 9, y - h * 0.5), (x + 5, y - h * 0.86)], 8)
    s.limb(l, 4.2, 3.0, GREENS[1], 0.7, DULL)
    ex, ey = l[-1]
    for pts, c in (([(0, 0), (-20, -20), (-13, -50), (0, -56), (8, -36)], (78, 88, 146)), ([(0, 0), (20, -20), (13, -50), (0, -56), (-8, -36)], (92, 102, 158)),
                   ([(0, 0), (-24, -10), (-46, 4), (-50, 30), (-34, 26), (-20, 8)], (62, 70, 132)), ([(0, 0), (24, -10), (46, 4), (50, 30), (34, 26), (20, 8)], (62, 70, 132)),
                   ([(-6, 0), (-13, 18), (-9, 42), (2, 50), (12, 40), (12, 18), (6, 0)], (74, 82, 146))):
        s.fill(curve([(ex + p[0], ey + p[1]) for p in pts], 6, True), c, 0.9, (168, 164, 190))
    for a, b in (((-10, -2), (-42, 20)), ((10, -2), (42, 20)), ((1, 6), (1, 40))):
        s.line([(ex + a[0], ey + a[1]), (ex + b[0], ey + b[1])], 2.2, C['orp'])


def aconite(s, x, y, h, rng):
    for q in (-1, 1):      # two roots, an old one and a young
        s.fill(curve([(x + q * 3, y), (x + q * 22, y + 8), (x + q * 21, y + 30), (x + q * 13, y + 58), (x + q * 5, y + 28)], 6, True), (104, 72, 52) if q < 0 else (150, 114, 82), 0.9, DULL)
        for k in range(3):
            s.line(curve([(x + q * 18, y + 18 + 10 * k), (x + q * 32, y + 26 + 11 * k), (x + q * 38, y + 40 + 12 * k)], 4), 0.8, (140, 104, 74))
    l = curve([(x, y + 2), (x - 6, y - h * 0.5), (x + 3, y - h)], 10)
    s.limb(l, 4.6, 1.2, GREENS[0], 0.7, DULL)
    for j in range(6):
        p = l[int((0.10 + 0.085 * j) * (len(l) - 1))]
        q = -1 if j % 2 else 1
        e = (p[0] + q * h * 0.075, p[1] - h * 0.018)
        s.line([p, e], 1.4, GREENS[1])
        for g in (-1.25, -0.65, 0.0, 0.65, 1.25):
            leaf_(s, e, (0 if q > 0 else math.pi) + g, h * (0.125 - 0.022 * abs(g)), h * 0.034, GREENS[(j + 1) % 4], 3)
    for j in range(13):
        t = 0.60 + 0.38 * j / 12
        p = l[int(t * (len(l) - 1))]
        q = -1 if j % 2 else 1
        w = lerp(15, 5, j / 12)
        b = (p[0] + q * w * 0.95, p[1])
        s.line([p, b], 1.0, GREENS[1])
        s.fill(curve([(b[0] - q * w * 0.5, b[1] + w * 0.2), (b[0] - q * w * 0.55, b[1] - w * 0.7), (b[0] + q * w * 0.1, b[1] - w * 1.25), (b[0] + q * w * 0.8, b[1] - w * 0.6), (b[0] + q * w * 0.95, b[1] + w * 0.2), (b[0] + q * w * 0.2, b[1] + w * 0.75)], 4, True), (92, 74, 142) if j % 3 else (110, 92, 156), 0.8, (190, 178, 206))


def crocus(s, x, y, h, rng):
    # it flowers when it has no leaves: for the feet one has to stoop
    s.fill(curve([(x - 6, y - 4), (x - 30, y + 14), (x - 33, y + 40), (x - 14, y + 60), (x + 12, y + 60), (x + 30, y + 40), (x + 28, y + 14), (x + 6, y - 4)], 6, True), (118, 74, 46), 1.0, DULL)
    for k in range(6):
        s.line(curve([(x - 3 + k * 1.2, y), (x - 24 + 9.6 * k, y + 26), (x - 12 + 5 * k, y + 57)], 5), 0.6, (74, 42, 28))
    roots(s, x, y + 56, h * 0.12, rng, n=8, tap=False)
    for i, (dx, up, w) in enumerate(((-0.20, 0.78, 22), (0.22, 0.70, 21), (0.0, 0.98, 25), (-0.36, 0.52, 17), (0.37, 0.46, 16))):
        e = (x + dx * h, y - up * h)
        s.limb(curve([(x + dx * 22, y - 2), (x + dx * h * 0.62, y - up * h * 0.5), e], 7), 4.4, 5.4, (206, 190, 200), 0.7, (140, 104, 128))
        for pts, c in (([(-0.9, -1.5), (-0.55, -2.5), (-0.10, -1.6)], (150, 104, 142)), ([(0.9, -1.5), (0.55, -2.5), (0.10, -1.6)], (150, 104, 142)), ([(-0.75, -1.0), (-1.45, -2.1), (-0.55, -1.7)], (172, 130, 160)), ([(0.75, -1.0), (1.45, -2.1), (0.55, -1.7)], (172, 130, 160)), ([(-0.55, -1.0), (0.0, -2.35), (0.55, -1.0)], (184, 144, 172))):
            s.fill(curve([e] + [(e[0] + p[0] * w, e[1] + p[1] * w) for p in pts], 6, True), c, 0.8, (92, 52, 86))
        for k in (-1, 0, 1):
            s.line([(e[0], e[1] - w * 0.6), (e[0] + k * w * 0.26, e[1] - w * 1.65)], 1.3, C['orp'])


# ------------------------------------------------------------------ what it is on
def soft(h, w, cell, rng, oct_=1):
    out, k = np.zeros((h, w), np.float32), 1.0
    for _ in range(oct_):
        c = max(2, int(cell))
        g = rng.standard_normal((h // c + 4, w // c + 4)).astype(np.float32)
        out += k * np.asarray(Image.fromarray(g, 'F').resize((w, h), Image.BICUBIC))
        cell, k = cell / 2.1, k * 0.55
    return out


def said(line, a, b):
    """the words a to b of a line of the Song in its own letters (data/song.png), 0..1, 133 high"""
    d = json.load(open(os.path.join(DATA, 'song.json'), encoding='utf-8'))['lines'][line]
    im = np.asarray(Image.open(os.path.join(DATA, 'song.png')).convert('L'), np.float32) / 255.0
    h, w = im.shape
    q = im[int(round(d['y'] * h)):int(round((d['y'] + d['h']) * h)), int(d['x'] * w):int((d['x'] + d['w']) * w)]
    on = np.flatnonzero(q.max(0) > 0.25)
    runs = np.split(on, np.flatnonzero(np.diff(on) > 42) + 1)
    return q[:, runs[a][0]:runs[b - 1][-1] + 1]


def measure(s):
    """behind it: the lines it was measured by, eight heads and their halves"""
    m = 96
    for i in range(17):
        y = TOP + i * U / 2
        s.line([(m, y), (W - m, y)], 0.9 if i % 2 == 0 else 0.6, DULL, 105 if i % 2 == 0 else 58)
        if i % 2 == 0 and i > 0:      # which head it is: so many dots
            for k in range(i // 2):
                s.disc(m + 10 + 8 * k, y - 8, 1.9, DULL)
    for i in range(-3, 4):
        s.line([(CX + i * U, 96), (CX + i * U, H - 96)], 0.9 if i == 0 else 0.6, DULL, 105 if i == 0 else 58)
    for q in (-1, 1):
        s.line([P(q * 2.95, 0), P(-q * 2.95, 8)], 0.6, DULL, 60)


def lotus(s):
    """what it stands on"""
    y = P(0, 7.985)[1]
    n = 15
    for row, (k, c, h, w0) in enumerate(((0.5, 'plum', 46, 232), (0.0, 'mal', 40, 240))):
        for i in range(n):
            u = (i + k - (n - 1) / 2) / (n / 2)
            if abs(u) > 1.0:
                continue
            x = CX + math.sin(u * 1.40) / math.sin(1.40) * w0
            w = 19 * (0.42 + 0.58 * math.cos(u * 1.40))
            t = u * 9
            s.fill(curve([(x - w * 0.72, y + 6), (x - w, y + 6 + h * 0.45), (x + t, y + 6 + h), (x + w, y + 6 + h * 0.45), (x + w * 0.72, y + 6)], 7), C[c], 1.0, DULL)
            s.line(curve([(x - w * 0.45, y + 8), (x - w * 0.62, y + 6 + h * 0.42), (x + t, y + h * 0.80), (x + w * 0.62, y + 6 + h * 0.42), (x + w * 0.45, y + 8)], 6), 0.7, DULL)
    s.fill([(CX - 246, y - 1), (CX + 246, y - 1), (CX + 240, y + 9), (CX - 240, y + 9)], C['stone'], 1.0, DULL)


def threads(s, ends):
    """from every room a red line to what helps it"""
    for l in ends:
        q = curve(l, 9)
        s.line(q, 1.7, RED)
        s.disc(*q[0], 3.4, RED)
        s.disc(*q[-1], 5.0, None, 1.5, RED)


def main():
    rng = np.random.default_rng(12)
    back = Leaf()
    measure(back)
    lotus(back)
    # (the plant, the middle of its foot, how high, and the words that stand by it)
    rows = [(poppy, 236, 590, 330, ('sea', 0, 2)), (foxglove, 226, 1010, 330, ('loud', 2, 4)), (rhubarb, 318, 1518, 290, ('honey', 3, 6)), (aconite, 330, 1870, 262, ('mazy', 6, 8)),
            (None, W - 236, 590, 0, ('air', 5, 8)), (licorice, W - 226, 1010, 330, ('midway', 0, 2)), (iris, W - 318, 1518, 290, ('sea', 3, 5)), (crocus, W - 330, 1850, 230, ('xanadu', 0, 2))]
    for f, x, y, h, _ in rows:
        if f:
            f(back, x, y, h, rng)
    ins = Leaf()
    for f in (head, lungs, arms, neck, heart, kitchen, stores, canal, cisterns, legs):
        f(ins)
    line, of_hand = outline()
    mask = Image.new('L', back.im.size, 0)
    ImageDraw.Draw(mask).polygon([(x * S, y * S) for x, y in line], fill=255)
    back.im.paste(ins.im, (0, 0), mask)
    back.pen.paste(ins.pen, (0, 0), mask)
    del ins
    s = back
    s.d, s.p = ImageDraw.Draw(s.im), ImageDraw.Draw(s.pen)
    # the wall it is all in: cut through, brick laid along it, and gilt without
    runs, run = [], []
    for p, h in zip(line + [line[0]], of_hand + [of_hand[0]]):
        if h:
            if len(run) > 1:
                runs.append(run)
            run = []
        else:
            run.append(p)
    runs.append(run)
    s.line(line + [line[0]], 4.0, GOLD, 255, s.d)
    s.line(line + [line[0]], 1.6, INK)
    for w, c in ((15.6, GOLD), (12.4, INK), (10.6, C['brick'])):
        for r in runs:
            s.line(r, w, c, 255, s.d)
            s.line(r, w, (0, 0, 0), 0)      # (and no pen's line under it)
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
            s.line([(p[0] - n[0] * 4.8, p[1] - n[1] * 4.8), (p[0] + n[0] * 4.8, p[1] + n[1] * 4.8)], 0.9, (206, 178, 150))
            acc += 9.5
        acc -= d
    # the dome over it: ribbed, glazed; a moon of gilt
    dome = [P(*p) for p in curve(HALF[:7], 8)]
    rim = [(x, y) for x, y in dome if y < P(0, 0.60)[1]]
    inner = [(CX + (x - CX) * 0.82, P(0, 0.60)[1] + (y - P(0, 0.60)[1]) * 0.85) for x, y in rim]
    s.fill(rim + [(2 * CX - x, y) for x, y in reversed(rim)] + [(2 * CX - x, y) for x, y in inner] + list(reversed(inner)), C['turq'], 1.2)
    for i in range(1, len(rim), 2):
        for q in (1, -1):
            s.line([(CX + q * (rim[i][0] - CX), rim[i][1]), (CX + q * (inner[i][0] - CX), inner[i][1])], 1.1, C['white'] if i % 4 == 1 else INK)
    for q in (1, -1):
        s.line([(CX + q * (x - CX), y) for x, y in rim], 3.0, GOLD)
    x, y = P(0, 0)
    s.line([(x, y - 2), (x, y - 52)], 3.0, GOLD)
    for d, r in ((12, 8), (26, 6), (38, 4)):
        s.disc(x, y - d, r, GOLD, 0.8)
    threads(s, [[P(0.0, 1.30), P(-0.8, 1.10), P(-1.6, 1.02), (300, 430)], [P(0.0, 0.36), P(0.9, 0.30), P(1.8, 0.36), (W - 236, 262)],
                [P(0.055, 2.07), P(-0.6, 2.03), P(-1.5, 2.35), (268, 790)], [P(0.62, 2.0), P(1.1, 2.02), P(1.6, 2.30), (W - 262, 790)],
                [P(-0.40, 2.84), P(-0.80, 3.05), P(-1.06, 3.9), P(-1.05, 4.9), (420, 1290)], [P(0.42, 4.44), P(0.98, 4.5), P(1.08, 4.9), (W - 420, 1290)],
                [P(-0.365, 5.93), P(-0.9, 6.0), P(-1.4, 6.7), (400, 1660)], [P(0.315, 7.88), P(0.9, 7.55), (W - 450, 1700)]])

    # ---- the sheet
    small = lambda im: np.asarray(im.resize((PW, PH), Image.LANCZOS), np.float32) / 255.0
    def flat(im):      # (what is not painted has no colour, and must not darken the edges)
        a = np.asarray(im, np.float32) / 255.0
        a[..., :3] *= a[..., 3:]
        out = np.stack([np.asarray(Image.fromarray(a[..., c], 'F').resize((PW, PH), Image.BOX if c < 0 else Image.LANCZOS)) for c in range(4)], -1)
        return np.clip(out[..., :3] / np.maximum(out[..., 3:], 1e-3), 0, 1), np.clip(out[..., 3], 0, 1)
    paint, cover = flat(s.im)
    ink, line_ = flat(s.pen)
    wob = [2.0 * soft(PH, PW, 110, rng) + 0.8 * soft(PH, PW, 24, rng) for _ in range(2)]      # (a hand drew it)
    gy, gx = np.mgrid[0:PH, 0:PW].astype(np.float32)
    move = lambda a, k=1.0, dx=0.0, dy=0.0: ndimage.map_coordinates(a, [gy + wob[0] * k + dy, gx + wob[1] * k + dx], order=1, mode='nearest')
    paint = np.stack([move(paint[..., c], 1.0, 0.7, 0.5) for c in range(3)], -1)      # (and the colour does not quite come up to the line)
    cover = move(cover, 1.0, 0.7, 0.5)
    ink = np.stack([move(ink[..., c]) for c in range(3)], -1)
    line_ = move(line_)
    base = np.array((27, 38, 66), np.float32) / 255.0
    sheet = base[None, None, :] * (1 + 0.105 * soft(PH, PW, 520, rng, 2) + 0.045 * soft(PH, PW, 46, rng, 3) + 0.05 * rng.standard_normal((PH, PW)).astype(np.float32))[..., None]
    fibre = ndimage.gaussian_filter1d(rng.standard_normal((PH, PW)).astype(np.float32), 9, axis=1) * 3.2
    sheet *= (1 + 0.05 * fibre)[..., None]
    # its border: a scroll in shell gold on a band dyed twice, between ruled lines
    k = PW / W
    vine = np.asarray(Image.open(os.path.join(OUT, 'tr_vine.webp')).convert('RGB'), np.float32) / 255.0
    band, at, high = np.zeros((PH, PW, 2), np.float32), int(22 * k), int(44 * k)
    for sides, long_ in (((0, 1), PW), ((2, 3), PH)):
        tiles = round(long_ / (4 * high))
        one = [np.asarray(Image.fromarray(vine[..., c], 'F').resize((long_ // tiles + 1, high), Image.LANCZOS)) for c in (0, 1)]
        run = np.stack([np.tile(o, (1, tiles + 1))[:, :long_] for o in one], -1)
        run[:, :at + high] = 0
        run[:, long_ - at - high:] = 0
        for q in sides:
            r = run if q % 2 == 0 else run[::-1]
            if q < 2:
                y = at if q == 0 else PH - at - high
                band[y:y + high, :] = np.maximum(band[y:y + high, :], r)
            else:
                x = at if q == 2 else PW - at - high
                band[:, x:x + high] = np.maximum(band[:, x:x + high], r.transpose(1, 0, 2))
    e = np.minimum(np.minimum(gx, PW - 1 - gx), np.minimum(gy, PH - 1 - gy)) / k
    inside = (e > 18) & (e < 70)
    sheet[inside] *= np.array((0.62, 0.55, 0.60), np.float32)
    col = lambda c: np.array(c, np.float32) / 255.0
    def lay(img, c, a):
        return img * (1 - a[..., None]) + c * a[..., None]
    rub = np.clip(0.86 + 0.16 * soft(PH, PW, 30, rng, 3), 0.35, 1.0)
    img = sheet
    img = lay(img, col(DULL) * 1.08, band[..., 0] * 0.80 * rub)
    img = lay(img, col((186, 128, 104)), band[..., 1] * 0.85 * rub)
    for d, w, c in ((18, 1.6, RED), (13.5, 3.0, GOLD), (70, 3.0, GOLD), (74.5, 1.6, RED), (80, 1.2, DULL)):
        img = lay(img, col(c), np.clip(w / 2 + 0.6 - np.abs(e - d) * 1.0, 0, 1) * rub)
    # the washes: thick and thin, darker where a wash ended and in the corners of the rooms
    lum = paint @ np.array((0.3, 0.6, 0.1), np.float32) * cover
    rimmed = np.clip(ndimage.gaussian_gradient_magnitude(lum, 1.6) * 3.2, 0, 1)
    near = ndimage.gaussian_filter(line_ * cover, 7.0)
    tone = (1 + 0.085 * soft(PH, PW, 90, rng, 3) + 0.040 * soft(PH, PW, 13, rng, 2) + 0.030 * rng.standard_normal((PH, PW)).astype(np.float32)) * (1 - 0.16 * rimmed) * (1 - 0.52 * np.clip(near * 1.7, 0, 0.62))
    img = lay(img, np.clip(paint * tone[..., None], 0, 1), cover * np.clip(0.955 + 0.030 * soft(PH, PW, 20, rng, 2), 0.80, 1.0))
    img = lay(img, ink, line_ * np.clip(0.84 + 0.16 * soft(PH, PW, 26, rng, 2), 0.42, 1.0))
    # two words by every plant
    for f, x, y, h, (ln, a, b) in rows:
        w = said(ln, a, b)
        hh = int(27 * k)
        ww = max(4, int(w.shape[1] * hh / w.shape[0]))
        m = np.clip(np.asarray(Image.fromarray(w, 'F').resize((ww, hh), Image.LANCZOS)), 0, 1)
        cx, cy = (x, y + 92) if f else (x, 286)
        if f in (aconite, crocus):      # (there it stands at the side, towards the middle)
            cx, cy = (x + 118 if x < CX else x - 128), y + 4
        if f in (rhubarb, iris):        # (and here towards the edge)
            cx, cy = (x - 124 if x < CX else x + 124), y + 40
        x0, y0 = int(cx * k - ww / 2), int(cy * k)
        img[y0:y0 + hh, x0:x0 + ww] = lay(img[y0:y0 + hh, x0:x0 + ww], col(GOLD), m * 0.95 * rub[y0:y0 + hh, x0:x0 + ww])
    # it has been rolled up: the paint has cracked across, in broken lines, and come away along some of them; a tide where water once got in; the edges handled
    crack, y = np.zeros((PH, PW), np.float32), 30.0
    while y < PH - 20:
        way = y + 5.0 * soft(8, PW, 300, rng)[4] + 1.5 * soft(8, PW, 40, rng)[4]
        deep = rng.uniform(0.25, 1.0) ** 2
        here = np.clip(0.35 + 0.9 * soft(8, PW, 170, rng, 3)[4], 0, 1) * deep
        crack = np.maximum(crack, np.clip(1.15 - np.abs(gy - way[None, :]) / (0.7 + 0.9 * deep), 0, 1) * here[None, :])
        y += rng.uniform(26, 120)
    bare = col((96, 92, 92)) * (1 + 0.10 * soft(PH, PW, 6, rng, 2))[..., None]
    lost = np.clip((soft(PH, PW, 34, rng, 4) + 2.4 * ndimage.gaussian_filter(crack, 3.0) - 2.62) * 5.0, 0, 1) * 0.86
    img = lay(img, bare, np.clip(crack * 0.62, 0, 0.62))
    img = lay(img, bare, lost)
    far = np.hypot((gx - PW * 1.02) / PW, (gy - PH * 0.985) / PH * 1.2) + 0.012 * soft(PH, PW, 260, rng, 2)
    img *= (1 + 0.16 * np.clip((0.235 - far) / 0.02, 0, 1) - 0.30 * np.exp(-((far - 0.235) / 0.0055) ** 2))[..., None]
    img = img * (1 - 0.10 * np.exp(-e / 22.0)[..., None]) + 0.030 * np.exp(-e / 30.0)[..., None]
    p = os.path.join(OUT, 'pi_body.jpg')
    Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8)).save(p, quality=86)
    print('pi_body', (PW, PH), os.path.getsize(p) // 1024, 'KB')


if __name__ == '__main__':
    main()
