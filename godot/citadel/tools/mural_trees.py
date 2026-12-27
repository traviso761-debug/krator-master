"""The trees and the plants of the painted river (make_mural.py)."""
import math
from mural_pen import Fig, mix, smooth, INK, GOLD, SILVER

PI = math.pi
UP = PI / 2


def limbs(f, x, y, a, l, w, deep, spread=0.55, wander=0.30, droop=0.0, out=None, tips=None, split=2):
    """a tree without its leaves: every limb goes on where the last left off, thinner, and never straight"""
    out = [] if out is None else out
    tips = [] if tips is None else tips
    r = f.r
    pts = [(x, y)]
    b = a
    for i in range(5):
        b += r.uniform(-wander, wander) - droop * math.cos(b) * 0.12
        x += math.cos(b) * l / 5
        y += math.sin(b) * l / 5
        pts.append((x, y))
    w1 = w * 0.62
    out.append((smooth(pts, 5), w, w1))
    if deep <= 0:
        tips.append((x, y, b))
        return out, tips
    if r.random() < 0.7:      # (a twig on the way)
        p = pts[r.choice([2, 3])]
        limbs(f, p[0], p[1], b + r.choice([-1, 1]) * r.uniform(0.6, 1.0), l * 0.55, w * 0.42, max(0, deep - 2), spread, wander, droop, out, tips, split)
    s = r.choice([-1, 1])
    for j in range(split if r.random() < 0.85 else split + 1):
        limbs(f, x, y, b + s * (1 if j % 2 == 0 else -1) * r.uniform(0.35, 1.0) * spread * (1 if j < 2 else 0.2), l * r.uniform(0.68, 0.86), w1, deep - 1, spread, wander, droop, out, tips, split)
    return out, tips


def bark(f, segs, c, light, ink=0.006):
    dark = mix(c, INK, 0.72)
    for pts, w0, w1 in segs:
        f.line(pts, w0 + ink * 2, w1 + ink * 1.6, dark)
    for pts, w0, w1 in segs:
        f.line(pts, w0, w1, c)
        if w0 > 0.012:
            f.line([(p[0] - w0 * 0.20, p[1] + w0 * 0.06) for p in pts], w0 * 0.34, w1 * 0.30, mix(c, light, 0.60))
            n = int(len(pts) * 0.8)
            for j in range(n):      # knots and the grain
                p = pts[f.r.randrange(len(pts))]
                f.line([(p[0] - w0 * 0.2, p[1]), (p[0] + w0 * 0.05, p[1] + 0.006), (p[0] + w0 * 0.25, p[1] - 0.002)], 0.001, 0.001, dark, 0.0022)


def foot(f, x, y, w, c):
    """grass and a stone where it stands"""
    r = f.r
    for i in range(int(w / 0.012)):
        px = x + r.uniform(-w, w) * 0.5
        a = UP + r.uniform(-0.5, 0.5)
        l = r.uniform(0.018, 0.040)
        f.line([(px, y - 0.004), (px + math.cos(a) * l * 0.5, y + l * 0.55), (px + math.cos(a) * l * 1.3, y + math.sin(a) * l)], 0.0055, 0.001, mix(c, (20, 40, 30), r.uniform(0.1, 0.6)))


def cypress(f, x, h, w, c, light, edge=GOLD, y=0.03):
    """a dark flame; its foliage laid on in little strokes, row above row"""
    r = f.r
    f.line([(x, y - 0.02), (x + 0.003, y + h * 0.12)], w * 0.13, w * 0.10, (96, 66, 48))
    L = []
    for i in range(41):
        t = i / 40
        q = math.sin(PI * t ** 0.60) ** 0.80 * (1 - 0.10 * t) if 0 < t < 1 else 0
        L.append((q * w * 0.5 * (1 + 0.045 * math.sin(i * 1.9)), y + h * 0.055 + t * h * 0.945))
    o = [(x - a, b) for a, b in L] + [(x + a, b) for a, b in L[::-1]]
    f.poly([(x + (p[0] - x) * 1.05, p[1] + (0.006 if p[1] > h * .5 else -0.004)) for p in o], mix(c, INK, 0.75))
    f.wash(o, mix(c, INK, 0.30), c, UP, w=0.0025)
    rows = int(h / 0.0165)
    for i in range(rows):
        t = 1 - (i + 0.5) / rows
        q = math.sin(PI * t ** 0.60) ** 0.80 * w * 0.5
        yy = y + h * 0.055 + t * h * 0.945
        n = max(1, int(q * 2 / 0.0135))
        for j in range(n):
            u = (j + 0.5 + r.uniform(-.25, .25)) / n * 2 - 1
            px = x + u * q * 0.94
            a = UP - u * 0.62 + r.uniform(-0.12, 0.12)
            k = 0.5 + 0.5 * (-u * 0.55 + 0.35 * r.random())
            f.leaf(px, yy - 0.010, a, 0.026, 0.0085, mix(c, light, max(0, min(1, k * 0.80))), mix(c, INK, 0.55), 0.0, False)
    for i in range(3, 38):      # (a few touches of gold along the side the light comes from)
        if r.random() < 0.55:
            f.disc(x - L[i][0] * 0.96, L[i][1], 0.0026, edge)


def flower5(f, x, y, s, c, heart, a=None, ink=None):
    r = f.r
    a = r.uniform(0, 6.3) if a is None else a
    ink = mix(c, (110, 30, 50), 0.50) if ink is None else ink
    for j in range(5):
        b = a + j * 2 * PI / 5
        f.disc(x + math.cos(b) * s * 0.56, y + math.sin(b) * s * 0.56, s * 0.50, ink)
    for j in range(5):
        b = a + j * 2 * PI / 5
        f.disc(x + math.cos(b) * s * 0.56, y + math.sin(b) * s * 0.56, s * 0.42, mix(c, (255, 252, 244), 0.25 * r.random()))
    f.disc(x, y, s * 0.24, heart)


def blossom(f, h, c, heart, bark_=(104, 78, 70), leafy=0.25, spread=0.62, x=0.0, y=0.02, a=UP, w=0.030, deep=5, size=0.0125, segs=None):
    r = f.r
    if segs is None:
        segs = limbs(f, x, y, a, h * 0.27, w, deep, spread, 0.26)
    s, tips = segs
    bark(f, s, bark_, (214, 186, 160))
    spots = []
    for pts, w0, w1 in s:
        if w0 < w * 0.45:
            for p in pts:
                if r.random() < 0.40:
                    spots.append((p[0] + r.uniform(-.014, .014), p[1] + r.uniform(-.012, .016)))
    for x_, y_, b in tips:
        for j in range(3):
            spots.append((x_ + r.uniform(-.026, .026), y_ + r.uniform(-.022, .026)))
    r.shuffle(spots)
    for p in spots:
        if r.random() < leafy:
            f.leaf(p[0], p[1], r.uniform(0, 6.3), 0.030, 0.011, (96, 128, 62), (32, 52, 34))
    for p in spots:
        if r.random() < 0.22:
            f.disc(p[0], p[1], size * 0.50, mix(c, (150, 30, 60), 0.45))
        else:
            flower5(f, p[0], p[1], size * r.uniform(0.80, 1.15), c, heart)
    return s, tips


def crown(f, tips, R, cols, kind, dark, n=17, flat=1.0, fruit=None, fill=1, close=0.62):
    """leaves in heads, one head before the other: those behind first"""
    r = f.r
    T = list(tips)
    for j in range(fill):      # (and between the ends of the boughs)
        for t in tips:
            q = min((u for u in tips if u is not t), key=lambda u: math.hypot(u[0] - t[0], u[1] - t[1]) + r.uniform(0, R * 1.5))
            if math.hypot(q[0] - t[0], q[1] - t[1]) < R * 5.0:
                T.append(((t[0] + q[0]) / 2 + r.uniform(-R, R) * .4, (t[1] + q[1]) / 2 + r.uniform(-.2, .8) * R, 0))
    T.sort(key=lambda t: -t[1] + r.uniform(-.08, .08))
    # thin them out where many come together
    K = []
    for t in T:
        if all(math.hypot(t[0] - q[0], (t[1] - q[1]) / flat) > R * close for q in K):
            K.append(t)
    big = 0.80 if kind == 'hand' else 1.0
    for t in K:
        f.poly(f.lobes(t[0], t[1], R * 1.08 * big, R * 1.00 * flat * big, r.choice([5, 6, 7]), 0.20, r.uniform(0, 3), r.uniform(0, 3)), mix(dark, INK, 0.45))
    for t in K:
        x, y = t[0], t[1]
        f.poly(f.lobes(x, y, R * big, R * 0.92 * flat * big, r.choice([5, 6, 7]), 0.20, r.uniform(0, 3), r.uniform(0, 3)), dark)
        base = r.choice(cols)
        m = []
        for j in range(n):
            u = j / n
            a = -0.5 * PI + 2 * PI * u + r.uniform(-.12, .12)
            m.append((0.60 + 0.30 * r.random(), a))
        for j in range(int(n * 0.6)):
            m.append((0.30 * r.random() + 0.10, r.uniform(0, 2 * PI)))
        m.sort(key=lambda q: -q[0])
        for q, a in m:
            px, py = x + math.cos(a) * R * q * 0.72, y + math.sin(a) * R * q * 0.72 * flat
            lit = 0.5 + 0.5 * math.sin(a + 0.6) * q + r.uniform(-.15, .15)
            c = mix(mix(base, dark, 0.45), mix(base, (255, 236, 160), 0.30), max(0, min(1, lit)))
            b = a + r.uniform(-.25, .25)
            if kind == 'hand':
                hand(f, px, py, b, R * 0.78, c, mix(dark, INK, 0.65))
            elif kind == 'round':
                f.disc(px, py, R * 0.235, mix(dark, INK, 0.55))
                f.disc(px, py, R * 0.200, c)
                f.disc(px - R * .05, py + R * .05, R * 0.09, mix(c, (255, 244, 200), 0.35))
            else:
                f.leaf(px, py, b, R * 0.66, R * 0.24, c, mix(dark, INK, 0.65), r.uniform(-.4, .4))
        if fruit is not None and r.random() < fruit[2]:
            a = r.uniform(PI, 2 * PI)
            fx, fy = x + math.cos(a) * R * 0.55, y + math.sin(a) * R * 0.5
            f.disc(fx, fy, fruit[1] * 1.2, mix(fruit[0], INK, 0.7))
            f.disc(fx, fy, fruit[1], fruit[0])
            f.disc(fx - fruit[1] * .3, fy + fruit[1] * .3, fruit[1] * 0.38, mix(fruit[0], (255, 230, 190), 0.55))
    return K


def hand(f, x, y, a, s, c, ink):
    """a plane tree's leaf"""
    o = []
    for j in range(5):
        b = a + (j - 2) * 0.62
        l = s * (0.62 if j == 2 else (0.54 if j in (1, 3) else 0.38))
        o.append((x + math.cos(b - 0.31) * l * 0.66, y + math.sin(b - 0.31) * l * 0.66))
        o.append((x + math.cos(b - 0.17) * l * 0.88, y + math.sin(b - 0.17) * l * 0.88))
        o.append((x + math.cos(b) * l, y + math.sin(b) * l))
        o.append((x + math.cos(b + 0.17) * l * 0.88, y + math.sin(b + 0.17) * l * 0.88))
    o.append((x - math.cos(a) * s * 0.10, y - math.sin(a) * s * 0.10))
    cx, cy = x + math.cos(a) * s * .2, y + math.sin(a) * s * .2
    f.poly([(cx + (p[0] - cx) * 1.14, cy + (p[1] - cy) * 1.14) for p in o], ink)
    f.poly(o, c)
    for j in range(5):
        b = a + (j - 2) * 0.62
        f.line([(x, y), (x + math.cos(b) * s * .30, y + math.sin(b) * s * .30)], 0.0016, 0.0008, mix(c, ink, 0.45))


def cedar(f, h, c, light, lean=0.0, wide=0.30, tiers=12, trunk=(112, 70, 54), y=0.02, ragged=0.0):
    """tier over tier, each a tray of needles; the stem shows between"""
    r = f.r
    pts = [(lean * h * (t / 8) ** 1.7 + 0.012 * math.sin(t * 1.4), y + h * 0.97 * t / 8) for t in range(9)]
    bark(f, [(smooth(pts, 5), 0.052, 0.010)], trunk, (206, 150, 116))
    q = smooth(pts, 10)
    T = []
    for i in range(tiers):
        t = 0.20 + 0.80 * (i + 0.3) / tiers
        p = q[min(len(q) - 1, int(t * (len(q) - 1)))]
        for s in (-1, 1):
            if ragged and r.random() < ragged * (1 - t):
                continue
            l = wide * (1.0 - t) ** 0.62 * r.uniform(0.72, 1.08) * h + 0.02
            T.append((p[0], p[1] + r.uniform(-.02, .02), s, l * (1.0 + 0.5 * lean * s)))
    r.shuffle(T)
    T.sort(key=lambda a: a[1])
    for px, py, s, l in T:
        sag = l * r.uniform(.16, .30)
        end = (px + s * l, py - sag * .72)
        way = smooth([(px, py + 0.012), (px + s * l * .34, py - sag * .22), (px + s * l * .74, py - sag * .92), end], 8)
        f.line(way, 0.013, 0.004, mix(trunk, INK, 0.35))
        n = max(4, int(l / 0.024))
        for k in range(3):
            for j in range(n + 1):
                t = j / n
                q = way[min(len(way) - 1, int(t * (len(way) - 1)))]
                cx, cy = q[0] + r.uniform(-.006, .006), q[1] + 0.022 - 0.020 * k * (1 - .5 * t)
                R = 0.036 * (1.05 - 0.45 * t)
                col = mix(c, light, 0.62 - .24 * k + .25 * r.random())
                f.poly(f.lobes(cx, cy, R * 1.30, R * 0.62, 6, 0.2, r.uniform(0, 3)), mix(c, INK, 0.45 + .1 * k))
                for m in range(9):
                    a = PI * (0.04 + 0.92 * (m + r.random() * .6) / 9)
                    f.line([(cx, cy - R * .3), (cx + math.cos(a) * R * 1.35, cy - R * .2 + math.sin(a) * R * 0.95)], 0.0034, 0.0012, mix(col, light, 0.4 * math.sin(a)))
    foot(f, 0, y, 0.10, c)


def willow(f, h, c, light):
    r = f.r
    segs, tips = limbs(f, 0.02, 0.02, UP + 0.12, h * 0.30, 0.050, 3, 0.75, 0.22)
    top = [t for t in tips] + [(p[0][len(p[0]) // 2][0], p[0][len(p[0]) // 2][1], 0) for p in segs if p[1] < 0.03]
    S = []
    for x, y, a in top:
        for j in range(5):
            S.append((x + r.uniform(-.05, .05), y + r.uniform(-.02, .05)))
    S.sort(key=lambda p: -p[1])

    def strand(x, y, col, dark):
        side = 1 if x > 0 else -1
        l = r.uniform(0.32, 0.62) * h * min(1, max(.35, y / h))
        out = r.uniform(.02, .09) * side
        pts = smooth([(x, y), (x + out * .7, y + 0.03), (x + out * 1.25, y - l * .35), (x + out * 1.2 + r.uniform(-.02, .02), max(0.05, y - l))], 8)
        f.line(pts, 0.0028, 0.0012, dark)
        for i in range(3, len(pts) - 1, 1):
            p = pts[i]
            b = math.atan2(pts[i + 1][1] - p[1], pts[i + 1][0] - p[0])
            f.leaf(p[0], p[1], b + (0.42 if i % 2 else -0.42), 0.034, 0.0075, mix(col, light, r.random() * .7), dark, 0.0, False)
    d = mix(c, INK, 0.62)
    for p in S[:len(S) // 2]:
        strand(p[0], p[1], mix(c, d, 0.45), d)
    bark(f, segs, (118, 96, 72), (206, 184, 140))
    for p in S[len(S) // 2:]:
        strand(p[0], p[1], c, d)
    foot(f, 0.02, 0.02, 0.12, c)


def giant(f, h, cols, dark, trunk=(122, 84, 72)):
    """a tree of the old woods: its roots stand out like walls, its crown is a country of its own"""
    r = f.r
    y = 0.03
    for s, l in ((-1, .24), (1, .22), (-1, .13), (1, .12), (.12, .06)):
        o = smooth([(s * 0.03, y + h * .24), (s * 0.045, y + h * .12), (s * l * .62, y + 0.045), (s * l, y - 0.012), (s * l * .5, y - 0.016), (0, y - 0.01)], 6)
        f.wash(o, mix(trunk, INK, .25 + .2 * (s < 0)), mix(trunk, (214, 170, 140), .35), 0.6, w=0.004)
    segs = [(smooth([(0, y), (-0.006, y + h * .22), (0.01, y + h * .46)], 8), 0.115, 0.080)]
    tips = []
    for a, l in ((2.55, .24), (2.05, .26), (1.55, .24), (1.05, .27), (.62, .24)):
        s, t = limbs(f, 0.01 + math.cos(a) * .02, y + h * r.uniform(.36, .46), a, h * l * .62, 0.038, 2, 0.8, 0.24)
        segs += s
        tips += t
    bark(f, segs, trunk, (218, 176, 150), 0.005)
    for i in range(26):
        x0, y0 = r.uniform(-.045, .045), y + h * r.uniform(.03, .40)
        f.line([(x0, y0), (x0 + r.uniform(-.006, .006), y0 + .03), (x0 + r.uniform(-.01, .01), y0 + .07)], .001, .001, mix(trunk, INK, .6), .003)
    crown(f, tips, 0.088, cols, 'leaf', dark, 19, 0.86)
    # what hangs from it
    for i in range(9):
        t = r.choice(tips)
        l = r.uniform(.12, .34)
        pts = smooth([(t[0], t[1] - .05), (t[0] + r.uniform(-.02, .02), t[1] - .05 - l * .5), (t[0] + r.uniform(-.03, .03), t[1] - .05 - l)], 8)
        f.line(pts, .0030, .0012, mix(dark, INK, .4))
        for p in pts[2::3]:
            f.leaf(p[0], p[1], -UP + r.choice([-.7, .7]), .020, .008, r.choice(cols), mix(dark, INK, .5), 0.0, False)
    foot(f, 0, y, 0.42, dark)


def fern(f, c, light, s=1.0):
    r = f.r
    for i, a in enumerate([2.75, 0.40, 2.35, 0.80, 1.95, 1.18, 1.57]):
        l = 0.23 * s * r.uniform(.8, 1.1)
        bend = (UP - a) * -0.75
        pts = [(math.cos(a + bend * t) * l * t, 0.012 + math.sin(a + bend * t) * l * t) for t in [j / 12 for j in range(13)]]
        f.line(pts, .0040, .0014, mix(c, INK, .55))
        for j in range(2, 13):
            p = pts[j]
            b = math.atan2(pts[j][1] - pts[j - 1][1], pts[j][0] - pts[j - 1][0])
            m = .062 * s * math.sin(PI * (j / 13) ** .8)
            for q in (-1, 1):
                f.leaf(p[0], p[1], b + q * 1.05, m, m * .30, mix(c, light, .25 + .6 * r.random()), mix(c, INK, .55), -q * .3, False)


def bush(f, h, c, light, fl, heart, n=9):
    """a flowering plant with several stems"""
    r = f.r
    for i in range(n):
        a = UP + (i - (n - 1) / 2) / n * 1.7 + r.uniform(-.08, .08)
        l = h * r.uniform(.66, 1.0) * (1 - .22 * abs(a - UP))
        pts = smooth([(0, .012), (math.cos(a) * l * .5, math.sin(a) * l * .55), (math.cos(a) * l * 1.05, .012 + math.sin(a) * l)], 8)
        f.line(pts, .0046, .0018, mix(c, INK, .45))
        for j in range(3, len(pts) - 2, 2):
            for q in (-1, 1):
                b = a + q * r.uniform(.6, 1.0)
                f.leaf(pts[j][0], pts[j][1], b, h * .20, h * .062, mix(c, light, r.random()), mix(c, INK, .55), -q * .3)
        e = pts[-1]
        if fl is not None:
            s = h * .085
            for j in range(8):
                b = 2 * PI * j / 8 + .2
                f.leaf(e[0], e[1], b, s, s * .52, mix(fl, (255, 244, 230), .18 * (j % 2)), mix(fl, (60, 10, 30), .62), 0.0, False)
            f.disc(e[0], e[1], s * .30, heart)


def reeds(f, h, c, light, plume):
    r = f.r
    for i in range(17):
        x = r.uniform(-.13, .13)
        l = h * r.uniform(.55, 1.0)
        b = r.uniform(-.10, .10) + x * .5
        pts = smooth([(x, .0), (x + b * l * .4, l * .5), (x + b * l * 1.2, l)], 7)
        f.line(pts, .0060, .0014, mix(c, INK, .55))
        f.line(pts, .0040, .0008, mix(c, light, r.random()))
        if i % 3 == 0:
            e = pts[-1]
            for j in range(7):
                a = UP - b * 2 + (j - 3) * .13
                f.leaf(e[0], e[1] - .02, a, .072, .009, plume, mix(plume, INK, .55), .1 * (j - 3), False)
        else:
            for q in (-1, 1):
                p = pts[r.randrange(5, 11)]
                f.leaf(p[0], p[1], UP + q * r.uniform(.5, .9), .11, .010, mix(c, light, r.random()), mix(c, INK, .5), -q * .8, False)


def lotus(f, c, fl):
    """on the water: its leaves lie on it, two flowers stand out"""
    r = f.r
    for x, y, s in ((-.10, .030, .060), (.09, .024, .066), (-.01, .012, .054), (.17, .042, .046), (-.18, .016, .042)):
        f.disc(x, y, s * 1.05, mix(c, INK, .6), s * .30)
        f.disc(x, y, s, c, s * .27)
        for j in range(7):
            a = PI * 2 * j / 7 + .3
            f.line([(x, y), (x + math.cos(a) * s * .85, y + math.sin(a) * s * .23)], .0016, .0008, mix(c, (220, 230, 170), .4))
    for x, y, s in ((-.055, .034, .046), (.055, .040, .036)):
        for j in (-3, 3, -2, 2, -1, 1, 0):
            f.leaf(x, y, UP + j * .36, s * (1.05 - .05 * abs(j)), s * .40, mix(fl, (255, 250, 246), .10 + .08 * abs(j)), mix(fl, (110, 20, 60), .55), -j * .10)
