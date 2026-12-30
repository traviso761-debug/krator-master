"""Rock, water, air, and what people have built, for the painted river (make_mural.py)."""
import math
from mural_pen import Fig, mix, smooth, INK, GOLD, SILVER

PI = math.pi
UP = PI / 2


def hanging(f, w, n, h, hue, up=False):
    """stone that hangs from a roof (or stands on a floor): it has run down as wax does, with a collar here and there, and thin ones between the thick"""
    r = f.r
    y0 = 0.0 if up else f.h - .01
    s = 1 if up else -1
    X = [((i + r.uniform(.15, .85)) / n - .5, r.uniform(.22, .62) + (.38 if i % 4 == 1 else 0)) for i in range(n)]
    X.sort(key=lambda q: -q[1])
    for i, (u, l) in enumerate(X):
        x = u * w
        b = (.018 + .046 * l) * r.uniform(.7, 1.25)
        H = h * l
        L, R_ = [], []
        m = 15
        for j in range(m + 1):
            t = j / m
            q = b * ((1 - t) ** 1.45 * .92 + .10 * (1 - t)) * (1 + .20 * math.sin(t * 13 + i * 2.1) * (1 - t)) + .0022 * (1 - t) + (b * 1.3 * max(0, .10 - t) * 6)
            d = .012 * math.sin(t * 4 + i)
            L.append((x - q + d, y0 + s * H * t))
            R_.append((x + q + d, y0 + s * H * t))
        c = hue[i % len(hue)]
        f.wash(L + R_[::-1], mix(c, INK, .55), mix(c, (232, 190, 150), .34), 0.25, w=.0036, seed=i)
        for k in (-.45, .05, .50):      # it is fluted
            f.line([(x + (a_[0] - x) * abs(k) * (1 if k < 0 else 0) + (b_[0] - x) * (k if k > 0 else 0), a_[1]) for a_, b_ in list(zip(L, R_))[:m - 2]], .0020, .0006, mix(c, INK, .55))
        if not up and l > .6:
            f.disc(x + .012 * math.sin(4 + i), y0 - H - .006, .0052, SILVER)


def cloud(f, w, c, edge, n=7, curl=GOLD):
    """a band of cloud, all curls, with a tail"""
    r = f.r
    y = f.h * .45
    B = []
    for i in range(n):
        t = i / (n - 1) * 2 - 1
        q = (.036 + .050 * (1 - t * t)) * r.uniform(.85, 1.15)
        B.append((t * w * .36, y + .022 * math.sin(i * 1.7), q))
    for s in (-1, 1):      # its tails
        pts = smooth([(s * w * .30, y - .010), (s * w * .40, y - .018), (s * w * .46, y + .004), (s * w * .495, y - .006)], 8)
        f.line(pts, .036, .001, edge, .020)
        f.line(pts, .027, .000, c, .013)
    for x, yy, q in B:
        f.poly(f.lobes(x, yy, q * 1.55 + .005, q + .005, 6, .16, x * 9), edge)
    for x, yy, q in B:
        f.poly(f.lobes(x, yy, q * 1.55, q, 6, .16, x * 9), c)
    for i, (x, yy, q) in enumerate(B):
        s = 1 if i % 2 else -1
        pts = [(x + s * math.cos(t * .62) * q * (1.05 - t * .105), yy + math.sin(t * .62) * q * (.78 - t * .080)) for t in [j * .5 for j in range(19)]]
        f.line(pts, .0055, .0012, edge)
        f.line([(p[0], p[1] + .004) for p in pts], .0022, .0008, curl)


def moon(f, s):
    """a waning one, in silver"""
    for q, c in ((1.06, (30, 28, 60)), (1.0, SILVER)):
        o = [(math.cos(a) * s * q, f.h * .5 + math.sin(a) * s * q) for a in [UP + PI * j / 40 for j in range(41)]]
        i_ = [(math.cos(a) * s * .62 * (2 - q), f.h * .5 + math.sin(a) * s * q * .985) for a in [UP + PI * j / 40 for j in range(41)]]
        f.poly(o + i_[::-1], c)


# ------------------------------------------------------------------ what people have built
def box(f, x0, y0, x1, y1, c, w=.0036, ink=None, c1=None):
    f.wash([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c if c1 is None else c1, c, 0.0, ink, w)


def ogee(x, y, w, h, n=16):
    """a pointed arch's line from its left foot to its right one; the springing at .58 of its height"""
    o = [(x - w / 2, y), (x - w / 2, y + h * .58)]
    for i in range(1, n):
        t = i / n
        u = -math.cos(PI * t)
        q = (1 - abs(u) ** 1.75) ** .78
        o.append((x + u * w / 2, y + h * .58 + q * h * .42))
    return o + [(x + w / 2, y + h * .58), (x + w / 2, y)]


def bridge(f, w):
    """three arches over the water, and lions? no: lamps"""
    ST = (206, 186, 156)
    n = 3
    top = lambda x: .19 + .085 * math.cos(x / w * PI)
    X = [-w / 2 + w * i / 40 for i in range(41)]
    o = [(x, top(x)) for x in X]
    f.wash([(-w / 2, 0)] + o + [(w / 2, 0)], mix(ST, INK, .22), mix(ST, (250, 240, 214), .3), UP, w=.0045)
    for i in range(int(w / .034)):
        for j in range(8):
            x = -w / 2 + (i + .5 * (j % 2)) * .034
            y = .010 + j * .028
            if x + .03 < w / 2 and y < top(x) - .03:
                f.line([(x, y), (x + .026, y)], .0012, .0012, mix(ST, INK, .4))
    for i in range(n):
        x = w * (i - (n - 1) / 2) / n
        h = .155 if i == 1 else .118
        f.poly(ogee(x, -.004, w / n * .74, h + .016), (128, 60, 46))
        f.poly(ogee(x, -.006, w / n * .66, h), (24, 40, 74))
        f.poly(ogee(x, -.006, w / n * .66, h * .40), SILVER)
    f.line(o, .020, .020, mix(ST, INK, .35))
    f.line([(p[0], p[1] + .004) for p in o], .012, .012, mix(ST, (250, 240, 214), .4))
    for i in range(9):
        x = -w / 2 + w * (i + .5) / 9
        f.line([(x, top(x)), (x, top(x) + .038)], .008, .006, mix(ST, INK, .25))
        f.disc(x, top(x) + .044, .0075, GOLD)


def tent(f, c, trim, s=1.0, other=(232, 220, 190)):
    """a tent of state: a wall of lattice with a sewn cloth before it, over that a roof of gores turn about, a deep hem of points, and gilt on the pole; ropes to both sides"""
    w, h = .27 * s, .32 * s
    for q in (-1, 1):
        for d in (0.0, .16):
            f.line([(q * w * .92, h * .50), (q * w * (1.42 + d), 0)], .0020, .0020, (120, 92, 62))
    wall = [(-w * .84, 0), (-w * .88, h * .50), (w * .88, h * .50), (w * .84, 0)]
    f.wash(wall, mix(c, INK, .34), mix(c, INK, .06), PI * .5, w=.0040)
    for i in range(6):      # the wall in panels, a gilt arch and a sprig in each
        x = -w * .70 + w * 1.40 * i / 5
        if abs(x) < w * .30:
            continue
        f.shape(ogee(x, h * .05, w * .20, h * .36), mix(trim, INK, .18), GOLD, .0026)
        f.line([(x, h * .08), (x, h * .27)], .0024, .0012, GOLD)
        for k in range(3):
            for q in (-1, 1):
                f.line([(x, h * (.10 + .055 * k)), (x + q * w * .050, h * (.145 + .055 * k))], .0022, .0010, GOLD)
        f.disc(x, h * .29, .0052 * s, other)
    f.shape(ogee(0, 0, w * .40, h * .43), (34, 22, 34), GOLD, .0050)
    f.wash(smooth([(-w * .19, h * .30), (-w * .10, h * .20), (-w * .16, h * .02), (-w * .20, 0), (-w * .20, h * .30)], 5), mix(c, INK, .2), mix(c, (255, 226, 190), .3), 0, w=.0020)      # one side of the door cloth is tied back
    P = lambda t, u: (t * w * (.10 + .92 * (1 - u) ** .72), h * (.50 + .62 * u ** 1.25))      # the roof: t across, u from the hem to the top
    n = 8
    for i in range(n):      # one cloth, dark, its gores no more than a line of gold; low on every gore a pendant is sewn, above it sprigs, each smaller than the last
        a, b = -1 + 2 * i / n, -1 + 2 * (i + 1) / n
        o = [P(a, k / 9) for k in range(10)] + [P(b, k / 9) for k in range(9, -1, -1)]
        f.wash(o, mix(other, INK, .40 + .12 * (i % 2)), mix(other, (236, 214, 190), .10 - .06 * (i % 2)), PI * .5 + .5 * (a + b), w=.0016)
    for i in range(n + 1):
        t = -1 + 2 * i / n
        f.line([P(t, k / 9) for k in range(10)], .0020, .0010, GOLD, 0)
    for i in range(n):
        m = -1 + 2 * (i + .5) / n
        x, y = P(m, .10)
        X, Y = P(m, .42)
        q = w * .075 * (1.15 - abs(m) * .45)
        f.shape(smooth([(x, y), (x + q * .8, y + h * .030), (x + q, y + h * .075), (x + q * .45, y + h * .125), (x + (X - x) * .52, y + h * .185), (x - q * .45, y + h * .125), (x - q, y + h * .075), (x - q * .8, y + h * .030)], 4, True), mix(trim, INK, .1), GOLD, .0018)
        for k in range(3):
            an = PI * .5 + (k - 1) * .62
            f.line([(x, y + h * .040), (x + math.cos(an) * q * .85, y + h * .040 + math.sin(an) * q * 1.05)], .0022, .0009, GOLD, 0)
        for u in (.50, .64, .77):
            X, Y = P(m, u)
            e = .0070 * s * (1.3 - u)
            for k in range(3):
                an = PI * .5 + (k - 1) * .9
                f.line([(X, Y), (X + math.cos(an) * e * 1.9, Y + math.sin(an) * e * 1.9)], .0018, .0008, GOLD, 0)
    for i in range(18):      # the hem
        x = -w * 1.02 + w * 2.04 * (i + .5) / 18
        q = w * .062
        f.wash([(x - q, h * .53), (x + q, h * .53), (x + q * .9, h * .46), (x, h * .41), (x - q * .9, h * .46)], mix(trim, INK, .15), mix(trim, (240, 210, 150), .10 if i % 2 else .22), PI * .5, w=.0018)
        f.disc(x, h * .403, .0024 * s, GOLD)
    f.line([(-w * 1.03, h * .535), (w * 1.03, h * .535)], .0085 * s, .0085 * s, GOLD)
    f.line([(0, h * 1.10), (0, h * 1.40)], .0050, .0020, GOLD)
    f.disc(0, h * 1.17, .0100 * s, GOLD)
    f.disc(0, h * 1.235, .0062 * s, GOLD)
    for i in range(9):      # a standard: a horse's tail, dyed
        q = (i - 4) / 4
        f.line(smooth([(0, h * 1.36), (q * .012 * s, h * 1.33), (q * .020 * s + .004, h * 1.26), (q * .032 * s + .012 * s, h * 1.17 + abs(q) * .016)], 5), .0042, .0012, mix(trim, INK, .2 + .1 * (i % 3)), .0008)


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
