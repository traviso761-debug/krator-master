"""Rock, water, air, and what people have built, for the painted river (make_mural.py)."""
import math
from mural_pen import Fig, mix, smooth, INK, GOLD, SILVER

PI = math.pi
UP = PI / 2


def crag(f, lobes, hue, pale, seed=0, w=0.0045):
    """rock as the miniaturists have it: it has grown like coral, lobe before lobe, deep in colour at the edge and pale below. lobes: (x, y of its head, half its breadth, how high)"""
    r = f.r
    for i, (x, y, b, h) in enumerate(lobes):
        n = 9
        o = [(x - b * r.uniform(1.0, 1.25), y - h)]
        for j in range(n + 1):
            a = PI - PI * j / n
            q = 1.0 + 0.16 * math.sin(j * 2.4 + i * 1.7 + seed) + r.uniform(-.05, .05)
            o.append((x + math.cos(a) * b * q, y - b * .55 + math.sin(a) * b * .75 * q))
        o.append((x + b * r.uniform(1.0, 1.25), y - h))
        o = smooth(o, 5)
        c = mix(hue[i % len(hue)], INK, 0.05 * (i % 3))
        f.wash(o, pale, c, UP + 0.25 * math.sin(i * 1.3 + seed), w=w, seed=i)
        # the lines that go along with its edge
        cx, cy = x, y - h * .5
        for k, t in ((0.86, .5), (0.74, .32), (0.60, .2)):
            q = [(cx + (p[0] - cx) * t0, cy + (p[1] - cy) * (t0 * .98)) for p in o[6:len(o) - 8] for t0 in (k,)]
            if len(q) > 3:
                f.line(q, .0008, .0008, mix(c, INK, .20 + t * .55), .0026)
        for j in range(int(b / .012)):      # moss and grit
            a = r.uniform(0.2, PI - .2)
            q = r.uniform(.55, .95)
            f.disc(x + math.cos(a) * b * q, y - b * .55 + math.sin(a) * b * .7 * q, r.uniform(.0015, .0034), mix(c, INK, .5) if r.random() < .6 else mix(pale, (250, 240, 210), .5))


def spring(f):
    """where it begins: a cleft, and out of it a thread no broader than a finger"""
    r = f.r
    M, S, T = (150, 112, 156), (92, 142, 170), (196, 140, 104)
    P = (232, 214, 186)
    crag(f, [(-.30, .66, .17, .7), (.02, .86, .19, .9), (.34, .62, .18, .7), (-.14, .56, .15, .6), (.20, .50, .16, .55), (-.40, .36, .14, .4), (.42, .32, .15, .36)], [M, S, M, T, M, S, T], P, 1)
    # the mouth
    o = smooth([(-.030, .02), (-.050, .20), (-.022, .37), (.012, .44), (.044, .36), (.062, .18), (.050, .02)], 6)
    f.shape(o, (30, 26, 44), INK, .005)
    crag(f, [(-.17, .26, .11, .3), (.18, .24, .11, .28), (-.06, .11, .07, .14), (.10, .10, .07, .13)], [T, M, S, T], P, 4)
    for q, c, w in ((0, (40, 70, 120), .034), (0, SILVER, .026), (.004, (236, 244, 250), .005), (-.007, (70, 110, 160), .003)):
        f.line(smooth([(.004 + q, .37), (.010 + q, .25), (-.004 + q, .16), (.016 + q, .07), (.05 + q, .012), (.15 + q, -.004)], 9), w * .55, w * 1.3, c)
    for i in range(7):
        x = r.uniform(-.46, .46)
        for j in range(5):
            a = UP + (j - 2) * .3
            f.leaf(x, .01, a, .06, .010, mix((84, 126, 74), (190, 200, 110), r.random()), (34, 54, 40), 0.0, False)


def cliff(f, side, h):
    """one lip of the Chasm; side: where the drop is"""
    r = f.r
    R_, B, V, O = (132, 54, 48), (52, 62, 104), (90, 48, 84), (168, 92, 52)
    L = []
    for i in range(16):
        t = 1 - i / 15
        y = h * (.18 + .82 * t)
        x = side * (.06 - .42 * (1 - t) ** .8 + r.uniform(-.05, .05)) + (.0 if i % 2 else -side * .24)
        L.append((x, y, .15 + .05 * r.random(), y + .02))
    crag(f, L, [R_, V, B, O, V], (206, 158, 124), side, .005)
    # the rock's foot is not cut with a knife: ledges down both its sides
    for q, x0, x1 in ((side, .085 * side, .30 * side), (-side, -.52 * side, -.80 * side)):
        edge = []
        y = h * 1.1
        x = x0
        while y > -.02:
            edge.append((x0 + (x1 - x0) * 0 + q * r.uniform(-.055, .045), y))
            y -= r.uniform(.035, .11)
            edge.append((edge[-1][0] + q * r.uniform(-.015, .030), y + .012))
        edge = smooth(edge, 3)
        f.rub(edge + [(q * 2.0, -.1), (q * 2.0, h * 1.2)])
        f.line([p for p in edge if p[1] < h * .80], .0045, .0045, mix(V, INK, .6))


def burst(f, h):
    """the spring in the Chasm, at the moment when it comes"""
    r = f.r
    D, W = (34, 58, 104), (238, 244, 248)
    J = []
    for i in range(23):
        u = (i / 22.0) * 2 - 1
        J.append((u, h * (1.0 - .46 * abs(u) ** 1.5) * r.uniform(.82, 1.0)))
    r.shuffle(J)
    for u, top in J:
        out = u * h * .30
        pts = smooth([(u * .05, .0), (u * .10, top * .45), (u * .17 + out * .22, top * .84), (out * .62, top), (out * .92, top * .90), (out * 1.12, top * .64), (out * 1.20, top * .40)], 9)
        f.line(pts, .030, .010, D, .026)
        f.line(pts, .022, .005, SILVER, .018)
        f.line([(p[0] + .003, p[1]) for p in pts], .005, .001, W, .004)
        e = pts[int(len(pts) * r.uniform(.72, .98))]
        for j in range(5):      # it breaks into curls, as clouds do
            a = r.uniform(0, 2 * PI)
            q = r.uniform(.010, .020)
            f.disc(e[0] + math.cos(a) * .018, e[1] + math.sin(a) * .018, q + .003, D)
            f.disc(e[0] + math.cos(a) * .018, e[1] + math.sin(a) * .018, q, SILVER if j % 2 else W)
    for i in range(34):      # the water at its foot
        x = r.uniform(-.34, .34)
        q = r.uniform(.018, .040) * (1 - abs(x))
        f.disc(x, .012 + q * .5, q + .004, D)
        f.disc(x, .012 + q * .5, q, W if i % 3 == 0 else SILVER)
    for i in range(26):      # and the stones that it throws, "as if the earth had hiccups"
        a = UP + r.uniform(-.95, .95)
        q = h * r.uniform(.35, 1.02)
        s = r.uniform(.014, .044)
        x, y = math.cos(a) * q * .9, math.sin(a) * q
        o = [(x + math.cos(2 * PI * j / 7 + i) * s * r.uniform(.72, 1.1), y + math.sin(2 * PI * j / 7 + i) * s * r.uniform(.6, .95)) for j in range(7)]
        c = [(132, 60, 50), (60, 62, 100), (176, 108, 60), (92, 52, 86)][i % 4]
        f.wash(o, mix(c, INK, .3), mix(c, (230, 190, 150), .4), UP, w=.004)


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
def tiles(f, x0, y0, x1, y1, a, b, s=.014):
    n = max(1, round((x1 - x0) / s))
    m = max(1, round((y1 - y0) / s))
    for i in range(n):
        for j in range(m):
            f.poly([(x0 + (x1 - x0) * (i + u) / n, y0 + (y1 - y0) * (j + v) / m) for u, v in ((0, 0), (1, 0), (1, 1), (0, 1))], a if (i + j) % 2 else b)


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


def dome(f, x, y, r_, c, light, ribs=9, gold=True):
    """a bulb on its drum; ribbed"""
    f.wash([(x - r_ * .80, y), (x + r_ * .80, y), (x + r_ * .80, y + r_ * .42), (x - r_ * .80, y + r_ * .42)], mix(c, INK, .35), mix(c, light, .5), PI, w=.003)
    o = []
    for i in range(33):
        t = i / 32 * 2 - 1
        a = abs(t)
        o.append((x + math.sin(t * PI * .5) * r_ * (1.0 + .06 * math.sin(a * PI)), y + r_ * .42 + (1 - a ** 2.3) ** .62 * r_ * 1.16 + (.16 * r_ * max(0, 1 - a * 5.0))))
    f.wash(o, mix(c, INK, .32), mix(c, light, .45), PI, w=.0045)
    for i in range(1, ribs):
        t = i / ribs * 2 - 1
        pts = [(x + math.sin(t * PI * .5) * r_ * math.cos(u * PI * .5) ** .55 * (1.0), y + r_ * .43 + u * r_ * 1.17) for u in [j / 12 for j in range(13)]]
        f.line(pts, .0030, .0010, mix(c, INK, .5))
    if gold:
        f.line([(x, y + r_ * 1.70), (x, y + r_ * 2.08)], .0050, .0016, GOLD)
        for q, s in ((1.78, .034), (1.88, .026)):
            f.disc(x, y + r_ * q, max(.0035, r_ * s * 1.6), GOLD)


def window(f, x, y, w, h, frame, dark=(34, 28, 40), lit=None):
    f.poly(ogee(x, y - .003, w + .010, h + .010), frame)
    f.poly(ogee(x, y, w, h), dark if lit is None else lit)
    f.line([(x, y), (x, y + h * .94)], .0014, .0014, frame)
    f.line([(x - w / 2, y + h * .42), (x + w / 2, y + h * .42)], .0014, .0014, frame)


def crenels(f, x0, x1, y, c, s=.030):
    n = max(1, round((x1 - x0) / s))
    for i in range(n):
        x = x0 + (x1 - x0) * (i + .5) / n
        w = (x1 - x0) / n * .72
        o = [(x - w / 2, y - .002), (x - w / 2, y + s * .42), (x - w / 4, y + s * .42), (x - w / 4, y + s * .78), (x, y + s * 1.02), (x + w / 4, y + s * .78), (x + w / 4, y + s * .42), (x + w / 2, y + s * .42), (x + w / 2, y - .002)]
        f.shape(o, c, None, .0026)


def tower(f, x, w, h, brick, band, cap):
    a, b = w / 2, w / 2 * .82
    f.wash([(x - a, 0), (x + a, 0), (x + b, h), (x - b, h)], mix(brick, INK, .30), mix(brick, (246, 226, 180), .30), PI, w=.0045)
    for t in (.30, .62, .86):
        y = h * t
        q = a + (b - a) * t
        tiles(f, x - q * .98, y, x + q * .98, y + .034, band, (232, 224, 200), .0115)
    n = int(h / .013)
    for j in range(n):
        y = h * j / n
        q = a + (b - a) * j / n
        for i in range(3):
            u = f.r.uniform(-.8, .5)
            f.line([(x + u * q, y), (x + u * q + .013, y)], .0012, .0012, mix(brick, INK, .32))
    window(f, x, h * .45, w * .17, w * .30, band)
    f.wash([(x - b * 1.22, h), (x + b * 1.22, h), (x + b * 1.30, h + .055), (x - b * 1.30, h + .055)], mix(brick, INK, .2), brick, PI, w=.0045)
    crenels(f, x - b * 1.30, x + b * 1.30, h + .055, brick, .032)
    if cap:
        dome(f, x, h + .060, b * .70, cap, (190, 232, 226), 7)


def house(f, x, y, w, h, c, win, roof=None):
    box(f, x - w / 2, y, x + w / 2, y + h, mix(c, INK, .15), .0032, None, mix(c, (255, 246, 220), .25))
    n = max(1, int(w / .05))
    m = max(1, int(h / .075))
    for i in range(n):
        for j in range(m):
            if f.r.random() < .8:
                window(f, x - w / 2 + w * (i + .5) / n, y + h * (j + .28) / m, .017, .032, win)
    if roof:
        dome(f, x, y + h, w * .30, roof, (200, 236, 230), 7)
    else:
        f.line([(x - w * .54, y + h + .004), (x + w * .54, y + h + .004)], .010, .010, mix(c, INK, .5))


def town(f, w, gate):
    """a piece of the wall, with what looks over it"""
    r = f.r
    BR, TQ, NV, OC, WH, RD = (196, 146, 92), (42, 146, 146), (30, 52, 112), (208, 150, 58), (232, 220, 194), (152, 60, 48)
    H = .46
    n = int(w / .15)
    for row, (y, s) in enumerate(((.42, 1.0), (.30, 1.1))):
        for i in range(n):
            x = -w / 2 + w * (i + .5 + .3 * (row % 2)) / n + r.uniform(-.02, .02)
            if abs(x) > w / 2 - .06:
                continue
            c = r.choice([WH, OC, (186, 112, 88), (206, 186, 150), RD, (98, 132, 140)])
            house(f, x, y, r.uniform(.10, .16) * s, r.uniform(.14, .34) - .06 * row, c, r.choice([NV, TQ, RD]), r.choice([None, None, TQ, OC, (54, 92, 150)]))
    box(f, -w / 2, 0, w / 2, H, BR, .0045, None, mix(BR, (248, 226, 176), .25))
    for j in range(int(H / .016)):
        y = .010 + j * .016
        for i in range(int(w / .05)):
            x = -w / 2 + w * (i + r.random()) / (w / .05)
            f.line([(x, y), (min(w / 2, x + .016), y)], .0012, .0012, mix(BR, INK, .30))
    tiles(f, -w / 2, H - .075, w / 2, H - .030, TQ, WH, .015)
    f.line([(-w / 2, H - .080), (w / 2, H - .080)], .004, .004, NV)
    f.line([(-w / 2, H - .025), (w / 2, H - .025)], .004, .004, NV)
    crenels(f, -w / 2, w / 2, H, BR, .034)
    if gate:
        # a gate as high as three storeys, tiled all over
        box(f, -.20, 0, .20, .74, NV, .0055, None, (44, 84, 150))
        f.line([(-.185, .0), (-.185, .725), (.185, .725), (.185, .0)], .0050, .0050, GOLD)
        for i in range(260):
            x, y = r.uniform(-.18, .18), r.uniform(.02, .72)
            f.disc(x, y, r.uniform(.0022, .0046), r.choice([TQ, WH, OC, WH]))
        o = ogee(0, 0, .245, .60)
        f.poly([(p[0] * 1.10, p[1] * 1.035) for p in o], WH)
        f.poly(o, (24, 36, 78))
        f.poly(ogee(0, 0, .225, .575), (52, 110, 138))
        for i in range(7):      # its honeycomb
            for j in range(5 - abs(i - 3)):
                f.shape(ogee((i - 3) * .030, .37 + j * .036, .028, .038, 8), mix(WH, OC, .12 * j), NV, .0024)
        f.shape(ogee(0, 0, .120, .29), (26, 20, 30), GOLD, .006)
        crenels(f, -.20, .20, .74, NV, .034)
        for s in (-1, 1):
            tower(f, s * .245, .10, .80, OC, NV, TQ)
    for s in (-1, 1):
        tower(f, s * (w / 2 - .07), .135, .60, BR, NV if gate else TQ, TQ if gate else OC)


def kiosk(f):
    """a pavilion for sitting in, on a terrace by the water; a lamp hangs in it"""
    WH, NV, TQ, RD = (236, 226, 204), (30, 52, 112), (38, 142, 144), (156, 44, 40)
    box(f, -.42, 0, .42, .085, WH, .0045, None, (206, 190, 164))
    tiles(f, -.41, .022, .41, .062, TQ, (240, 232, 210), .0155)
    for i in range(3):
        box(f, -.10 - .02 * (2 - i), .028 * i, .10 + .02 * (2 - i), .028 * (i + 1), mix(WH, INK, .06 * (3 - i)), .003)
    box(f, -.33, .085, .33, .57, (182, 74, 58), .0045, None, (206, 106, 78))
    for i in range(150):
        f.disc(f.r.uniform(-.32, .32), f.r.uniform(.40, .56), .0030, f.r.choice([GOLD, (240, 226, 196), (70, 26, 40)]))
    for x, w in ((-.215, .15), (0, .19), (.215, .15)):
        f.poly(ogee(x, .085, w + .018, .40 + .02), GOLD)
        f.poly(ogee(x, .085, w, .40), (32, 40, 74))
        f.wash(ogee(x, .085, w - .012, .385), (62, 92, 122), (26, 34, 66), UP, w=.002)
    for x in (-.305, -.118, .118, .305):
        f.line([(x, .085), (x, .40)], .020, .016, INK)
        f.line([(x, .085), (x, .40)], .015, .012, (226, 206, 160))
        f.disc(x, .40, .013, GOLD)
    box(f, -.37, .57, .37, .615, NV, .0045)
    tiles(f, -.365, .580, .365, .606, GOLD, (226, 216, 190), .0125)
    f.wash([(-.41, .615), (.41, .615), (.30, .665), (-.30, .665)], (120, 60, 46), (176, 92, 62), UP, w=.0045)
    dome(f, 0, .660, .175, TQ, (196, 236, 228), 13)
    f.line([(0, .47), (0, .36)], .0022, .0022, GOLD)
    f.disc(0, .345, .018, GOLD)
    # a red carpet hangs over the edge, and cushions lie on it
    f.wash([(-.085, .125), (.085, .125), (.095, .060), (-.095, .060)], (128, 28, 34), (170, 44, 44), UP, w=.003)
    for i in range(9):
        f.line([(-.090 + i * .0225, .060), (-.090 + i * .0225, .048)], .003, .002, (236, 214, 160))
    for x, c in ((-.04, (44, 96, 120)), (.035, (208, 150, 50))):
        f.wash(f.lobes(x, .142, .034, .020, 4, .08), mix(c, INK, .2), mix(c, (255, 240, 200), .3), UP, w=.003)


def pleasure_dome(f):
    """the Dome as it once was drawn by somebody who had not been in it"""
    B, W_ = (30, 26, 34), (238, 232, 218)
    box(f, -.52, 0, .52, .10, W_, .0045, None, (196, 190, 184))
    for i in range(26):
        x = -.52 + 1.04 * (i + .5) / 26
        f.poly([(x - .010, .004), (x + .010, .004), (x + .010, .096), (x - .010, .096)], B if i % 2 else W_)
    box(f, -.42, .10, .42, .43, B, .0045, None, (62, 56, 68))
    for i in range(9):
        x = -.36 + .72 * i / 8
        f.poly(ogee(x, .12, .064, .22), GOLD)
        f.poly(ogee(x, .12, .054, .205), W_)
        f.poly(ogee(x, .12, .038, .17), B)
    f.line([(-.42, .385), (.42, .385)], .012, .012, GOLD)
    n = 16
    H = .60
    for i in range(n):
        t0, t1 = i / n * 2 - 1, (i + 1) / n * 2 - 1
        L = [(math.sin(t0 * PI * .5) * .43 * math.cos(u * PI * .5) ** .62, .43 + u * H) for u in [j / 16 for j in range(17)]]
        R = [(math.sin(t1 * PI * .5) * .43 * math.cos(u * PI * .5) ** .62, .43 + u * H) for u in [j / 16 for j in range(17)]]
        c = B if i % 2 else W_
        f.poly(L + R[::-1], mix(c, (120, 110, 130), .34 * max(0, (i + .5) / n - .45)))
        f.line(L, .0036, .0010, GOLD)
    o = [(math.sin(t * PI * .5) * .43, .43) for t in (-1, 1)]
    f.line([(0, 1.03), (0, 1.16)], .010, .003, GOLD)
    f.disc(0, 1.06, .014, GOLD)
    for s in (-1, 1):
        tower(f, s * .50, .085, .50, W_, B, B)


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
