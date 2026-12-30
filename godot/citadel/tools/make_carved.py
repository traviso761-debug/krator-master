"""CHAIRS CUT OUT OF ONE PIECE, WHAT OF OTHERS IS CARVED, AND A SHEET LET FALL OVER ONE (2026-12-28), for the room of what was given (cd_thrones.gd). They are solids that run into one
another, made as the stable's beasts are (make_glyptodont.py: the same net, the same thinning); the sheet is a cloth that was dropped, and what it lies on is not drawn anywhere.
Writes ../data/art/carved.bin, which cd_beast.gd reads.

    python3 make_carved.py [guari ria korona skull trunk saddle mepe log klismos stool drape]        (three minutes; those that are not named stay as they are)

Axes: they stand on the ground, whoever sits looks to +z. Metres.   u: how open a point lies (0 at the bottom of a cut, 1 on an edge); v: which stuff (0 or 1)."""
import os, sys
import numpy as np
import make_glyptodont as G
from make_glyptodont import A, ln, step, both, less, egg, block, rod, turned, ridged, noise

G.OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')


def leaning(p, y0, by):
    q = p.copy()
    q[:, 2] = q[:, 2] + np.maximum(q[:, 1] - y0, 0) * by
    return q


def lot(i, k):
    """a number between 0 and 1 for whoever is the i-th"""
    return np.mod(np.sin(i * 12.9898 + k * 78.233) * 43758.5453, 1)


def crowns(u, v, w):
    """trees from above, as one sees a wood from a mountain: how high the crown stands over a point, 0 to 1"""
    a, b = np.floor(u / w), np.floor(v / w)
    best = np.zeros_like(u)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            c = (a + i) * 57 + (b + j) * 131
            d = np.hypot(u / w - (a + i + .2 + .6 * lot(c, 1)), v / w - (b + j + .2 + .6 * lot(c, 2))) / (.52 + .24 * lot(c, 3))
            best = np.maximum(best, np.sqrt(np.maximum(0, 1 - d * d)) * (.6 + .4 * lot(c, 4)))
    return best


def guari(p, what=False):
    """a bench of stone under lime, built like their houses: a foot, a slab, three doors that are none, a back in steps, and a knob on every step. Lime has gone round its corners a hundred times"""
    m = p.copy()
    m[:, 0] = np.abs(m[:, 0])
    x, y, z = p.T
    ax = m[:, 0]
    r, s = .018, .014
    d = block(p, A(0, .045, .02), A(.835, .055, .375), r)
    d = both(d, block(p, A(0, .255, .02), A(.755, .215, .315), r), s)
    d = both(d, block(p, A(0, .478, .035), A(.785, .028, .335), .012), s)
    b = leaning(p, .50, .15)
    for w, t in ((.755, .930), (.535, 1.045), (.185, 1.160)):
        d = both(d, block(b, A(0, t * .5, -.245), A(w, t * .5, .100), r), s)
        d = both(d, block(b, A(0, t + .006, -.245), A(w + .018, .016, .118), .009), .008)
    # arms, in two steps
    d = both(d, block(m, A(.745, .35, -.02), A(.085, .345, .250), r), s)
    d = both(d, block(m, A(.745, .30, .06), A(.085, .285, .285), r), s)
    d = both(d, block(m, A(.745, .700, -.02), A(.100, .014, .262), .008), .008)
    d = both(d, block(m, A(.745, .590, .285), A(.100, .014, .072), .008), .008)
    # doors
    for c, w in ((0, .150), (.470, .115)):
        for g, dep in ((1.0, .030), (.74, .065)):
            q = m if c else p
            t = np.clip((y - .13) / .26, 0, 1)
            half = w * g * (1 - .22 * t)
            hole = np.maximum(np.maximum(np.abs(q[:, 0] - c) - half, np.abs(y - .13 - .115 * g - .008) - .130 * g), np.abs(z - .335) - dep)
            d = less(d, hole, .008)
    # a stair up and a stair down along the back, pressed in while it was wet
    u = np.abs(np.mod(x / .290 + .5, 1) - .5) * 2
    st = (np.floor(u * 3.999) + .5) / 4
    rise = .110 * (st - .5)
    face = step(-.03, .01, b[:, 2] + .150) * (ax < .585) * (y > .60)
    f1 = np.abs(np.mod(u * 4 + .5, 1) - .5) / 4 * .145      # (to the next riser)
    k = np.floor(u * 4 + .5) / 4
    tread = np.abs(y - .775 - rise)
    riser = np.maximum(f1, np.abs(y - .775 - .110 * (k - .5)) - .0138) + 9 * ((k < .1) | (k > .9))
    d = d + .012 * step(.0125, .0050, np.minimum(tread, riser)) * face
    # what two backs and two seats have done to it
    d = less(d, egg(m, A(.355, .640, .070), A(.300, .150, .250)), .040)
    # knobs: four of stone, and in the middle a stump that carries the gilt one
    q = leaning(m, .50, .15)
    for kx, ky, big in ((.360, 1.060, 1.0), (.665, .945, .92)):
        d = both(d, rod(q, A(kx, ky, -.245), A(kx, ky + .085, -.245), .056 * big, .040 * big), .014)
        d = both(d, ln((q - A(kx, ky + .135 * big, -.245)) * A(1, .94, 1)) - .072 * big, .010)
        d = both(d, ln(q - A(kx, ky + .215 * big, -.245)) - .018, .010)
    d = both(d, rod(q, A(0, 1.17, -.245), A(0, 1.215, -.245), .050, .040), .012)
    d = np.maximum(d, -y)
    d = d - .0042 * noise(p, 8, 3) - .0024 * noise(p, 21, 5) - .0010 * noise(p, 55, 2)
    if what:
        return np.zeros(len(p))
    return d


BEDS = np.concatenate([[-.2], np.cumsum([0., .055, .040, .075, .050, .070, .036, .090, .042, .060, .080, .044, .086, .040, .070, .052, .084, .046, .062, .074, .050, .066, .080, .050, .090, .060])])


def ria(p, what=False):
    """a chair for a coast where no floor is level: a block cut like that coast, bed upon bed as the sea has left them, with inlets that go down to the ground; and two steps of the same"""
    m = p.copy()
    m[:, 0] = np.abs(m[:, 0])
    x, y, z = p.T
    ax = m[:, 0]
    y2 = y + .014 * np.sin(x * 4.3 + 1) + .012 * np.sin(z * 5.1 + 2)
    i = np.clip(np.searchsorted(BEDS, y2) - 1, 0, len(BEDS) - 2)
    lo, hi = BEDS[i], BEDS[i + 1]
    # every bed ends where it likes
    s = i * 5.31
    off = .024 * np.sin(x * 6.1 + s + 1.3 * np.sin(z * 4.7 + s * .7)) * np.sin(z * 6.7 - s * 1.3 + 1.1 * np.sin(x * 5.3 + s)) + .011 * np.sin(x * 19 + s * 2.1 + 2 * np.sin(z * 13)) + .008 * np.sin(z * 23 - s * 1.7 + 2 * np.sin(x * 17))
    e = np.minimum(y2 - lo, hi - y2)
    bed = off + .016 * np.exp(-(e / .0075) ** 2) - .008
    wide = .045 * np.exp(-(y / .16) ** 2)
    d = block(p, A(0, .23, .0), A(.555, .26, .445), .03) - wide
    d = np.minimum(d, block(leaning(p, .5, .10), A(0, .70, -.36), A(.555, .72, .125), .03))
    # arms that fall from the back to the front, bed by bed
    arm = np.maximum(np.maximum(np.abs(ax - .460) - .098, np.abs(z + .02) - .425), y - (.70 + .30 * step(.22, -.30, z)))
    d = np.minimum(d, arm)
    top = 1.20 + .26 * np.exp(-(x / .175) ** 2) - .24 * np.exp(-((ax - .305) / .070) ** 2) + .05 * np.exp(-((ax - .45) / .07) ** 2)
    d = np.maximum(d, (y - top) * .6)
    # inlets, crooked, and forked at the end
    for q in ((.60, .12, .26, .034, .11), (.60, -.18, .62, .042, .15), (.28, .52, .22, .030, .10), (.12, .52, .37, .026, .12), (.60, .40, .60, .032, .10), (.20, -.52, 1.0, .040, .14), (.44, -.52, .80, .034, .12)):
        side = abs(q[1]) < .45
        for sg in (1, -1):
            long = q[4] * (1 if sg > 0 else .8)
            w = .022 * np.sin((x if not side else z) * 0 + (z if not side else x) * 31 + q[2] * 9 + sg) + .010 * np.sin(y * 9 + q[2] * 20)
            if side:
                t = np.clip((q[0] - sg * x) / long, 0, 1)
                c = np.maximum(np.abs(z - q[1] - w) - q[3] * (1.05 - .8 * t), (q[0] - long) - sg * x)
            else:
                t = np.clip((q[1] - z) / long, 0, 1) if q[1] > 0 else np.clip((z - q[1]) / long, 0, 1)
                c = np.maximum(np.abs(x - sg * q[0] - w) - q[3] * (1.05 - .8 * t), ((q[1] - long) - z) if q[1] > 0 else (z - (q[1] + long)))
            d = less(d, c, .012)
    # two steps
    st = np.minimum(block(p, A(0, .125, .585), A(.345, .145, .165), .02), block(p, A(0, .055, .845), A(.410, .080, .150), .02))
    d = np.minimum(d, st)
    d = np.minimum(d + bed, d + .030)
    # and where one sits, and puts one's back and feet, it is smooth
    d = less(d, egg(p, A(0, .93, -.115), A(.335, .46, .190)), .05)
    d = less(d, block(p, A(0, .705, .14), A(.352, .225, .400), .05), .03)
    d = np.maximum(d, -y)
    d = d - .0022 * noise(p, 34, 4)
    if what:
        return np.zeros(len(p))
    return d


FALLS = (1.24, 2.38, .22, -1.30, -2.55)


def korona(p, what=False):
    """a table mountain to sit on: a wood on the fallen rock at its foot, cliffs in pillars and ledges, five places where the rain comes off it, and flat on top"""
    x, y, z = p.T
    a = np.arctan2(z, x)
    r = ((np.abs(x) / .405) ** 3 + (np.abs(z) / .335) ** 3) ** (1 / 3.)
    lobe = .055 * np.sin(a * 3 + .7) + .030 * np.sin(a * 5 + 2)
    s = a / (2 * np.pi) * 46 + .8 * np.sin(a * 3 + .5) + .4 * np.sin(a * 7 + 1)
    i = np.mod(np.floor(s), 46)
    f = s - np.floor(s)
    out = .042 * (lot(i, 1) - .5) + .020 * lot(i, 2) * (y < .345 + .05 * lot(i, 5)) + .020 * lot(i, 3) * (y < .245 + .05 * lot(i, 6))
    side = (r - 1 - lobe) * .335 - out + .020 * np.exp(-(np.minimum(f, 1 - f) / .085) ** 2)
    side = side + .0045 * np.exp(-(np.mod(y / .031 + 3 * lot(i, 7), 1) - .5) ** 2 / .012) * (lot(i, 8) > .4)
    for q in FALLS:
        t = np.abs(np.mod(a - q + np.pi, 2 * np.pi) - np.pi)
        side = side + .060 * np.exp(-(t / .075) ** 2)
    cliff = np.maximum(side, y - .462 + .016 * lot(i, 4) * step(.80, 1.0, r - lobe))
    # the slope, and what grows on it
    foot = (r - 1.42 - lobe * .8 + y * 2.05) * .26 - .017 * crowns(x, z + y * .6, .040) * step(.0, .02, y + .02)
    foot = np.maximum(foot, y - .235)
    d = np.minimum(cliff, foot)
    d = np.maximum(d, -y)
    d = d - .0030 * noise(p, 40, 6)
    d = less(d, egg(p, A(0, .572, .02), A(.315, .140, .245)), .025)
    if what:
        return step(.004, -.002, foot - cliff)
    return d


def both_sides(p):
    m = p.copy()
    m[:, 0] = np.abs(m[:, 0])
    return m


def path(p, pts, rs):
    d = None
    for i in range(len(pts) - 1):
        q = rod(p, A(*pts[i]), A(*pts[i + 1]), rs[i], rs[i + 1])
        d = q if d is None else np.minimum(d, q)
    return d


def skull(p, what=False):
    """an ox as large as a shed: its face to +z, the nose down, the horns' cores to the sides"""
    m = both_sides(p)
    x, y, z = p.T
    ax = m[:, 0]
    d = block(p, A(0, .795, -.02), A(.205, .175, .125), .085)
    q = p * A(1, 1, 1.20)
    d = both(d, rod(q, A(0, .72, .02), A(0, .20, .045), .172, .092), .09)
    d = both(d, egg(p, A(0, .955, -.03), A(.225, .070, .100)), .05)
    # the bones of the nose, the cheek, the upper jaw
    d = both(d, rod(p, A(0, .56, .125), A(0, .27, .118), .052, .034), .045)
    d = both(d, rod(m, A(.215, .555, .010), A(.135, .345, .035), .048, .034), .035)
    d = both(d, rod(m, A(.110, .42, -.03), A(.080, .16, -.01), .060, .042), .04)
    d = both(d, rod(m, A(.055, .22, .055), A(.036, .015, .040), .038, .019), .025)
    # where the eye was, and its rim
    e = A(.200, .640, .040)
    n = A(.86, .02, .51)
    n = n / ln(n)
    q = turned(m, e, np.cross(A(0, 1, 0), n), A(0, 1, 0))
    r = np.hypot(q[:, 0] / .92, q[:, 1])
    d = both(d, np.hypot(r - .082, q[:, 2] - .008) - .020, .028)
    d = less(d, egg(q, A(0, 0, .010), A(.064, .068, .090)), .014)
    # the nose
    d = less(d, egg(m, A(.024, .175, .115), A(.040, .125, .075)), .022)
    d = both(d, rod(p, A(0, .30, .100), A(0, .115, .062), .012, .009), .012)
    # the cores of the horns
    d = both(d, path(m, [(.16, .885, -.02), (.30, .925, -.03), (.42, .955, -.03)], [.090, .080, .072]), .055)
    # a seam down the forehead, cracks, and what the weather did
    zz = .0035 * np.sin(y * 210) + .006 * np.sin(y * 47)
    d = d + .0050 * np.exp(-((x + zz) / .0036) ** 2) * step(.40, .5, y) * step(0, .05, z)
    d = d + .0040 * np.exp(-((y - .73 - .05 * ax + .004 * np.sin(x * 190)) / .0034) ** 2) * step(0, .05, z)
    d = d - .0050 * noise(p, 12, 3) - .0022 * noise(p, 37, 5)
    d = d + .0035 * np.maximum(0, noise(p * A(1.6, .5, 1.6), 60, 7) - .25)
    if what:
        return np.zeros(len(p))
    return d


def trunk(p, what=False):
    """a cedar as they found it, with a seat hewn in it for a giant, and in its shoulder another for whoever talks to him"""
    x, y, z = p.T
    a = np.arctan2(z / .80, x / .90)
    t = np.clip(y / 2.7, 0, 1)
    rx, rz = .80 - .14 * t, .66 - .08 * t
    r = np.hypot(x / rx, z / rz)
    out = (r - 1 - .050 * np.sin(a * 3 + 1 + y * .4) - .030 * np.sin(a * 5 + 2 - y * .3)) * .66
    top = 2.50 + .11 * np.sin(x * 5 + 1) + .07 * np.sin(x * 13 + z * 9) + .05 * np.sin(x * 31 - z * 23) - .30 * step(.0, .5, z + .35)
    for i, (w, l, h) in enumerate(((.35, .93, .55), (1.25, .80, .42), (2.35, .92, .60), (3.35, .95, .50), (4.3, .80, .62), (5.25, .82, .50), (6.1, .90, .40))):
        c, s = np.cos(w), np.sin(w) * .84
        out = both(out, path(p, [(c * .42, h * 1.2, s * .42), (c * .72, h * .34, s * .72), (c * l, .02, s * l)], [.22, .165, .085]), .13)
    d = np.maximum(np.maximum(out, y - top), -y)
    # bark: long plates with deep joints between them, that branch
    u = a * 7.2 + .55 * np.sin(y * 2.3 + a * 2) + .22 * np.sin(y * 7.1 + a * 5)
    crack = np.abs(np.mod(u, 1) - .5) * 2
    crack = np.minimum(crack, np.abs(np.mod(u * 1.0 + y * .55 + .3 * np.sin(y * 5), 1) - .5) * 2 + .25)
    bark = .030 * np.exp(-(crack / .22) ** 2) + .007 * np.sin(y * 31 + 3 * np.sin(u * 6)) * step(.2, .5, crack)
    # what the axe took
    cut = block(p, A(0, 2.03, .45), A(.545, 1.17, .66), .07)
    cut = np.minimum(cut, block(p, A(-.86, 2.12, .38), A(.44, .85, .62), .06))
    cut = np.minimum(cut, block(p, A(.86, 2.55, .30), A(.44, .85, .46), .06))
    cut = np.minimum(cut, block(p, A(0, .62, .98), A(.50, .50, .40), .08))
    # the seat is a little hollow, the back too
    cut = both(cut, egg(p, A(0, 1.02, .14), A(.44, .24, .38)), .05)
    cut = both(cut, egg(p, A(0, 1.75, -.12), A(.40, .62, .20)), .06)
    cut = both(cut, egg(p, A(.70, 1.79, .14), A(.20, .13, .26)), .04)
    adze = .0055 * np.minimum(1, 2.2 * np.abs(np.sin((x + z * .3) * 34 + 1.5 * np.sin(y * 17)) * np.sin(y * 26 + z * 31 + np.sin(x * 21)))) 
    raw = -(cut + adze - .0055)
    body = d + bark * (d > -.10)
    d = np.maximum(body, raw)
    if what:
        return step(-.012, .004, raw - body)
    return d


def saddle(p, what=False):
    """a saddle for somebody who is used to leaning: high behind, a horn before, and flaps that hang where the beast would be"""
    m = both_sides(p)
    ax, y, z = m[:, 0], p[:, 1], p[:, 2]
    rr = np.hypot(ax / .335, (y - .30) / .345)
    shell = np.abs(rr - 1) * .335 - .017
    low = .235 + .10 * np.cos(np.clip(z / .36, -1, 1) * np.pi) * -1
    long = .37 - .05 * step(.50, .25, y)
    d = np.maximum(np.maximum(shell, (low - y)), np.abs(z + .01) - long)
    d = both(d, egg(p, A(0, .640, .02), A(.205, .052, .30)), .055)
    # before
    d = both(d, egg(p * A(1, 1, 1), A(0, .705, .330), A(.135, .155, .052)), .055)
    d = both(d, path(p, [(0, .80, .335), (0, .90, .355), (0, .945, .385)], [.040, .030, .034]), .035)
    d = both(d, egg(p, A(0, .962, .400), A(.052, .022, .056)), .020)
    # behind
    q = p.copy()
    q[:, 2] = q[:, 2] + (q[:, 1] - .62) * .34 - .16 * ax ** 2
    d = both(d, egg(q, A(0, .735, -.335), A(.305, .345, .040)), .070)
    rim = np.abs(np.hypot(ax / .305, (q[:, 1] - .735) / .345) - 1) * .30
    d = both(d, np.maximum(np.hypot(rim, q[:, 2] + .335) - .021, .66 - y), .014)
    # two seams
    s = np.minimum(np.abs(np.abs(z + .01) - long + .030), np.abs(y - low - .030) + (y > .5))
    d = d + .0045 * np.exp(-(s / .0045) ** 2) * (rr > .94) + .0025 * np.exp(-(s / .010) ** 2) * (np.mod(z * 95 + y * 60, 1) < .5) * (rr > .94)
    d = d - .0040 * noise(p, 13, 4) - .0016 * noise(p, 41, 2)
    if what:
        return step(.012, .004, np.hypot(rim, q[:, 2] + .335) - .021) * step(.64, .68, y)
    return d


def rose(u, v, r):
    """six leaves drawn with a compass, and two rings round them: how deep"""
    q = np.hypot(u, v) / r
    a = np.arctan2(v, u)
    best = np.zeros_like(q)
    for i in range(6):
        c, s = np.cos(i * np.pi / 3 + np.pi / 6), np.sin(i * np.pi / 3 + np.pi / 6)
        l, w = (u * c + v * s) / r, (-u * s + v * c) / r
        half = np.maximum(0, .27 * np.sin(np.pi * np.clip(l, 0, 1)) ** .8)
        best = np.maximum(best, np.where((l > 0) & (l < 1), np.clip(1 - np.abs(w) / np.maximum(half, 1e-4), 0, 1), 0))
        l, w = (u * s + v * -c) / r, (u * c + v * s) / r
    ring = np.maximum(np.clip(1 - np.abs(q - 1.10) / .055, 0, 1), np.clip(1 - np.abs(q - 1.30) / .055, 0, 1) * .8)
    teeth = np.clip(1 - np.abs(np.mod(a / (np.pi / 12), 1) - .5) * 2 - np.abs(q - 1.20) / .07 * 1.2, 0, 1) * 1.1
    return np.maximum(np.maximum(best, ring), teeth)


def chips(u, v, a, h):
    """a row of three-cornered cuts, points up and points down"""
    t = np.abs(np.mod(u / a, 1) - .5) * 2
    w = np.clip(v / h, -1, 1)
    up = np.clip(1 - np.abs(t * 1.0 - (1 - w) * .5) * 0 - np.maximum(0, t - (1 - w) * .5) * 6, 0, 1)
    d = np.minimum((1 - w) * .5 - t, (1 + w)) * 2.0
    return np.clip(d, 0, 1) * (np.abs(v) < h) * up


def mepe(p, what=False):
    """walnut, black with smoke, cut all over with the point of a knife"""
    m = both_sides(p)
    x, y, z = p.T
    ax = m[:, 0]
    dep = .017
    # the back: a board as high as a man's head, with a rounded top between two horns of wood
    q = p.copy()
    q[:, 2] = q[:, 2] + np.maximum(0, y - .44) * .13
    top = 1.52 + .16 * np.sqrt(np.maximum(0, 1 - (x / .235) ** 2)) - .0 * ax
    top = np.where(ax > .235, 1.52 - .10 * step(.235, .30, ax) + .22 * step(.32, .42, ax), top)
    back = np.maximum(block(q, A(0, .94, -.315), A(.425, .94, .034), .010), y - top)
    f = q[:, 2] + .315 - .034
    on = step(-.012, -.004, f)
    c = rose(x, y - 1.24, .150)
    for sx in (-1, 1):
        c = np.maximum(c, rose(x - sx * .285, y - .90, .062))
        c = np.maximum(c, rose(x - sx * .285, y - 1.40 + .02, .052))
    c = np.maximum(c, chips(x, y - .985, .050, .020) * (ax < .19))
    c = np.maximum(c, chips(x + .025, -(y - .940), .050, .020) * (ax < .19))
    c = np.maximum(c, chips(y, ax - .385, .046, .018) * (y > .56) * (y < 1.42))
    for k in range(6):      # a comb of upright cuts under the great rose
        c = np.maximum(c, np.clip(1 - np.abs(x - (-.15 + .06 * k)) / .014, 0, 1) * step(.60, .63, y) * step(.90, .87, y))
    back = back + dep * c * on
    # the sides: solid boards, cut out below, their top edge falling from the back to the hand
    ys = .74 - .14 * step(-.25, .12, z) + .035 * np.exp(-((z - .27) / .045) ** 2)
    side = np.maximum(block(m, A(.405, .40, -.01), A(.034, .42, .325), .010), y - ys)
    side = np.maximum(side, -(np.hypot(z * .92, (y - .0)) - .175))
    g = ax - .439
    c = rose(z, y - .40, .082)
    c = np.maximum(c, chips(z, y - .245, .046, .018) * (np.abs(z) < .27))
    c = np.maximum(c, chips(z + .02, -(y - .565), .046, .018) * (np.abs(z) < .27))
    side = side + dep * c * step(-.012, -.004, g)
    seat = block(p, A(0, .435, -.01), A(.395, .024, .315), .010)
    apron = block(p, A(0, .335, .268), A(.375, .085, .020), .006)
    c = chips(x, y - .345, .058, .026) * (ax < .33)
    c = np.maximum(c, np.clip(1 - np.abs(np.abs(y - .345) - .044) / .007, 0, 1) * (ax < .35))
    apron = apron + dep * .8 * c * step(.276, .284, z)
    d = np.minimum(np.minimum(back, side), np.minimum(seat, apron))
    # horns of the back, turned out
    d = both(d, path(m, [(.395, 1.60, -.455), (.415, 1.70, -.470), (.465, 1.765, -.478)], [.036, .034, .024]), .025)
    d = d - .0016 * noise(p, 17, 4)
    if what:
        return np.zeros(len(p))
    return d


def log(p, what=False):
    """the trunk of a cottonwood, flat on top from being sat on, on two forks"""
    m = both_sides(p)
    x, y, z = p.T
    a = np.arctan2(y - .36, z)
    r = np.hypot(z / .245, (y - .36) / .205)
    wob = .035 * np.sin(x * 4 + a * 2) + .022 * np.sin(x * 9 - a * 3 + 1)
    d = np.maximum((r - 1 - wob) * .21, np.abs(x + .012 * np.sin(z * 19)) - .765)
    d = d + .0060 * np.abs(np.sin(a * 11 + 1.3 * np.sin(x * 5) + .4 * np.sin(x * 23)))
    for q in ((.42, .47, .175, .050), (-.33, .30, .225, .060), (-.60, .43, .205, .040)):      # knots
        e = ln(p - A(*q[:3]))
        d = both(d, e - q[3], .04)
        d = d + .009 * (np.mod(e / .011, 1) - .5) * step(q[3] * 1.4, q[3] * .8, e)
    flat = y - .490 - .020 * np.cos(x * 1.8) * -1 + .012 * np.exp(-((ax_ := np.abs(m[:, 0] - .40)) / .16) ** 2)
    d = np.maximum(d, flat + .0025 * np.sin(x * 41 + 2 * np.sin(z * 17)))
    ring = np.hypot(z, y - .37)
    d = d + .0035 * (np.mod(ring / .016 + .15 * np.sin(a * 3), 1) < .3) * step(.735, .75, np.abs(x))
    for sx in (-1, 1):
        for s in (-1, 1):
            d = both(d, path(p, [(sx * .50, .26, s * .06), (sx * .52, .13, s * .20), (sx * .545, -.02, s * .285)], [.070, .062, .052]), .030)
    d = np.maximum(d, -y)
    d = d - .0035 * noise(p, 16, 3)
    if what:
        return np.maximum(step(-.010, .002, flat - .004), step(.738, .752, np.abs(x)))
    return d


def klismos(p, what=False):
    """a chair in one line, from the front foot over the seat to a back that comes over like a wave"""
    m = both_sides(p)
    ax, y, z = m[:, 0], p[:, 1], p[:, 2]
    fore = path(m, [(.265, .475, .235), (.272, .36, .262), (.286, .22, .310), (.305, .10, .385), (.325, .0, .490)], [.040, .036, .032, .030, .032])
    hind = path(m, [(.255, .475, -.215), (.262, .36, -.245), (.276, .22, -.300), (.297, .10, -.385), (.320, .0, -.505)], [.040, .037, .033, .030, .032])
    up = path(m, [(.255, .475, -.215), (.262, .66, -.235), (.280, .86, -.285), (.305, 1.06, -.360), (.330, 1.20, -.430)], [.040, .034, .031, .030, .030])
    d = np.minimum(np.minimum(fore, hind), up)
    d = both(d, np.maximum(np.maximum(block(p, A(0, .470, .010), A(.300, .034, .262), .020), -block(p, A(0, .47, .010), A(.225, .09, .185), .02)), -9), .035)
    # the back: part of a drum, broad enough for two shoulders, and its upper edge rolls over
    c = z - .22 + (y - 1.18) * .22
    r = np.hypot(ax, c)
    ang = np.arctan2(ax, -c)
    ends = .81 + .05 * np.sin((y - 1.0) * 9)
    band = np.maximum(np.maximum(np.abs(r - .655) - .017, np.abs(y - 1.185) - .205), (ang - ends) * .62)
    d = both(d, band - .006, .030)
    roll = np.hypot(r - .698, y - 1.402)
    th = np.arctan2(y - 1.402, r - .698)
    d = both(d, np.maximum(roll - .056, (ang - ends - .025) * .66), .016)
    curl = np.abs(np.mod(roll / .019 - th / (2 * np.pi), 1) - .5) * .019
    d = d + .008 * step(.0045, .0015, curl) * (roll < .052) * step(-.012, .004, (ang - ends - .025) * .66)
    # reeds along the seat's edge
    d = d + .0030 * np.abs(np.sin(y * 300)) * (np.abs(y - .47) < .032) * step(.27, .30, np.maximum(ax, np.abs(z)))
    d = np.maximum(d, -y)
    if what:
        return np.zeros(len(p))
    return d


def stool(p, what=False):
    """one of two that are alike to a hair: cut out of a block, seat and feet and the lattice between them"""
    m = both_sides(p)
    m[:, 2] = np.abs(m[:, 2])
    x, y, z = p.T
    ax, az = m[:, 0], m[:, 2]
    ys = .40 + .52 * ax ** 2.1
    seat = np.maximum(np.maximum(np.abs(y - ys) * .88 - .024, ax - .335), az - .215 + .16 * ax ** 2)
    base = np.maximum(np.maximum(block(p, A(0, .030, 0), A(.290, .030, .195), .014), -9), -y)
    post = path(m, [(.215, .05, .135), (.170, .22, .115), (.225, .42, .135)], [.040, .032, .042])
    mid = np.hypot(x, z) - (.062 + .030 * np.cos((y - .23) * 13) ** 2)
    mid = np.maximum(mid + .008 * np.abs(np.sin(np.arctan2(z, x) * 6)), np.abs(y - .22) - .20)
    d = both(np.minimum(seat, base), np.minimum(post, mid), .030)
    # hoops round the posts and cuts along the seat's edge
    d = d - .006 * np.exp(-(np.mod(y / .040, 1) - .5) ** 2 / .02) * (np.abs(y - .22) < .13) * (post < .02)
    e = np.minimum(np.abs(az - .215 + .16 * ax ** 2), np.abs(ax - .335))
    d = d + .006 * np.abs(np.sin((x + z) * 95)) * (e < .03) * (np.abs(y - ys) < .022)
    d = d + .005 * np.exp(-((np.hypot(x, z * 1.2) - .10) / .006) ** 2) * (y > ys) + .005 * np.exp(-((np.hypot(x, z * 1.2) - .125) / .006) ** 2) * (y > ys)
    d = d - .0020 * noise(p, 19, 3)
    if what:
        return np.zeros(len(p))
    return d


G.seen = lambda nm, c: c[:, 2] > -.13 if nm == 'carved.s' else np.ones(len(c), bool)      # (whole, the soles too: what is cut off at the ground frays when it is thinned)
G.PARTS.clear()
G.PARTS.update({
    'carved.g': (lambda p, w=False: guari(p, w), A(-.90, -.03, -.56), A(.90, 1.36, .46), .0088, 17000),
    'carved.r': (lambda p, w=False: ria(p, w), A(-.70, -.03, -.66), A(.70, 1.56, 1.06), .0092, 34000),
    'carved.k': (lambda p, w=False: korona(p, w), A(-.66, -.03, -.56), A(.66, .50, .56), .0068, 30000),
    'carved.s': (lambda p, w=False: skull(p, w), A(-.56, -.03, -.22), A(.56, 1.08, .26), .0070, 14000),
    'carved.t': (lambda p, w=False: trunk(p, w), A(-1.06, -.05, -.96), A(1.06, 2.80, .96), .0165, 26000),
    'carved.b': (lambda p, w=False: saddle(p, w), A(-.42, .10, -.56), A(.42, 1.12, .52), .0068, 13000),
    'carved.m': (lambda p, w=False: mepe(p, w), A(-.53, -.03, -.56), A(.53, 1.84, .36), .0062, 34000),
    'carved.l': (lambda p, w=False: log(p, w), A(-.82, -.03, -.40), A(.82, .60, .40), .0088, 13000),
    'carved.h': (lambda p, w=False: klismos(p, w), A(-.64, -.03, -.70), A(.64, 1.52, .58), .0085, 12000),
    'carved.n': (lambda p, w=False: stool(p, w), A(-.38, -.03, -.26), A(.38, .52, .26), .0060, 9000),
})
NAMES = {'guari': 'carved.g', 'ria': 'carved.r', 'korona': 'carved.k', 'skull': 'carved.s', 'trunk': 'carved.t', 'saddle': 'carved.b', 'mepe': 'carved.m', 'log': 'carved.l', 'klismos': 'carved.h', 'stool': 'carved.n', 'drape': 'drape'}


# ------------------------------------------------------------------ the sheet
def under(p):
    """what is under it: a broad seat, a back, and horns"""
    m = p.copy()
    m[:, 0] = np.abs(m[:, 0])
    d = block(p, A(0, .25, .02), A(.40, .25, .33), .05)
    d = np.minimum(d, block(p, A(0, .60, -.27), A(.36, .56, .085), .06))
    d = np.minimum(d, block(m, A(.40, .56, -.02), A(.05, .075, .30), .045))
    d = np.minimum(d, rod(m, A(.24, 1.08, -.27), A(.46, 1.30, -.25), .080, .066))
    d = np.minimum(d, rod(m, A(.46, 1.30, -.25), A(.50, 1.585, -.19), .072, .062))
    return d


def drape(n=112, w=3.05, dp=2.75, say=False):
    """a net of springs without mass: it falls a little, is drawn together again, is pushed out of what is under it, and once more; what touches does not slide well"""
    rng = np.random.default_rng(12)
    u, v = np.meshgrid(np.linspace(-.5, .5, n), np.linspace(-.5, .5, n), indexing='ij')
    x0 = u * w      # (laid over the two points with a little to spare, so that it hangs down between them)
    x0 = np.where(np.abs(x0) < .62, x0 * .85, x0 - np.sign(x0) * .093)
    p = np.stack([x0 + .02, np.full(u.shape, 1.72), v * dp - .10], -1)
    p[..., 1] += .05 * np.sin(u * w * 26) * (np.abs(u * w) < .6)
    p[..., 1] += .006 * rng.standard_normal(u.shape) + .02 * np.cos(u * 3) * np.cos(v * 3)
    hx, hz = w / (n - 1), dp / (n - 1)
    links = []
    for di, dj, l, k in ((1, 0, hx, 1), (0, 1, hz, 1), (1, 1, np.hypot(hx, hz), .55), (1, -1, np.hypot(hx, hz), .55), (2, 0, 2 * hx, .10), (0, 2, 2 * hz, .10)):
        ii, jj = np.meshgrid(np.arange(n), np.arange(n), indexing='ij')
        ok = (ii + di < n) & (jj + dj < n) & (jj + dj >= 0)
        a = (ii * n + jj)[ok]
        b = ((ii + di) * n + jj + dj)[ok]
        links.append((a, b, l, k))
    P = p.reshape(-1, 3).copy()
    Q = P.copy()
    A_ = np.concatenate([a for a, *_ in links])
    B_ = np.concatenate([b for _, b, *_ in links])
    L_ = np.concatenate([np.full(len(a), l) for a, b, l, k in links])
    K_ = np.concatenate([np.full(len(a), k) for a, b, l, k in links])
    cnt = np.bincount(np.concatenate([A_, B_]), weights=np.concatenate([K_, K_]), minlength=len(P))
    dt = 1 / 120.
    steps, its = 560, 16
    # the two points of the horns have a hand's breadth of it each: that much sits on them like a cap
    pins, tips = [], []
    for sx in (-1, 1):
        du, dv = (u * w).ravel() - sx * .588, (v * dp - .10).ravel() + .19
        rho = np.maximum(np.hypot(du, dv), 1e-6)
        ix = np.flatnonzero(rho < .085)
        t = rho[ix] / .076
        pins.append(ix)
        tips.append(A(sx * .50, 1.585, -.19) + .076 * np.stack([np.sin(t) * du[ix] / rho[ix], np.cos(t), np.sin(t) * dv[ix] / rho[ix]], 1))
    pins, tips = np.concatenate(pins), np.concatenate(tips)
    for s in range(steps):
        # (never faster than a hand's breadth in five steps: it is let down, not thrown)
        vel = (P - Q) * (.985 if s < steps * .7 else .90)
        sp = ln(vel)
        vel *= np.minimum(1, .020 / np.maximum(sp, 1e-9))[:, None]
        Q = P.copy()
        P = P + vel
        P[:, 1] -= 9.8 * dt * dt
        for it in range(its):
            e = P[B_] - P[A_]
            le = np.maximum(ln(e), 1e-9)
            c = (e * ((le - L_) / le * .5 * K_)[:, None])
            M = np.stack([np.bincount(A_, weights=c[:, i], minlength=len(P)) - np.bincount(B_, weights=c[:, i], minlength=len(P)) for i in range(3)], 1)
            M = M / cnt[:, None] * 1.5
            P = P + M * np.minimum(1, .010 / np.maximum(ln(M), 1e-9))[:, None]
            near = np.flatnonzero((P[:, 1] < 1.72) & (np.abs(P[:, 0]) < .66) & (P[:, 2] > -.42) & (P[:, 2] < .42))
            if len(near):
                R = P[near]
                d = under(R) - .012
                hit = d < 0
                if hit.any():
                    g = G.grad(under, R[hit], .004)
                    g /= np.maximum(ln(g), 1e-6)[:, None]
                    ix = near[hit]
                    P[ix] = R[hit] - g * d[hit][:, None]
                    if it == its - 1:      # it does not slide well
                        Q[ix] += (P[ix] - Q[ix]) * np.where(P[ix, 1] > 1.52, 1.0, .72)[:, None]
            P[pins] = tips
            low = P[:, 1] < .006
            P[low, 1] = .006
            if it == its - 1:
                Q[pins] = tips
                Q[low] += (P[low] - Q[low]) * .6
        if say and s % 60 == 0:
            print(s, 'top', P[:, 1].max().round(3), 'fastest', ln(P - Q).max().round(4), 'inside', int((under(P) < 0).sum()))
    p = P.reshape(n, n, 3)
    # the net's faces, both sides
    ii, jj = np.meshgrid(np.arange(n - 1), np.arange(n - 1), indexing='ij')
    a = (ii * n + jj).ravel()
    t = np.concatenate([np.stack([a, a + n, a + 1], 1), np.stack([a + 1, a + n, a + n + 1], 1)])
    f = np.cross(P[t[:, 1]] - P[t[:, 0]], P[t[:, 2]] - P[t[:, 0]])
    nn = np.zeros_like(P)
    for i in range(3):
        np.add.at(nn, t[:, i], f)
    nn /= np.maximum(ln(nn), 1e-9)[:, None]
    if nn[len(nn) // 2, 1] < 0:      # (normals up; the front of a face goes round with the clock)
        nn = -nn
    else:
        t = t[:, [0, 2, 1]]
    # how open: against its own neighbours
    lap = p.copy()
    for _ in range(6):
        lap[1:-1, 1:-1] = (lap[:-2, 1:-1] + lap[2:, 1:-1] + lap[1:-1, :-2] + lap[1:-1, 2:]) * .25
    open_ = np.clip(.62 + ((P - lap.reshape(-1, 3)) * nn).sum(1) / .030, 0, 1)
    print('drape', len(t), 'faces', P.min(0).round(3), P.max(0).round(3))
    return P, nn, np.stack([open_, np.zeros(len(P))], 1), t


def one(nm):
    return nm, (drape() if nm == 'drape' else G.make(nm))


def read(path):
    """what is there already"""
    import struct
    out = {}
    if not os.path.exists(path):
        return out
    b = open(path, 'rb').read()
    n, o = struct.unpack_from('<I', b, 4)[0], 8
    for _ in range(n):
        nm = b[o:o + 8].rstrip(b'\0').decode()
        nv, nt = struct.unpack_from('<II', b, o + 8)
        e = o + 40 + nv * 12 + nt * 6
        e = (e + 3) & ~3
        out[nm] = b[o:e]
        o = e
    return out


if __name__ == '__main__':
    import multiprocessing, struct
    path_ = os.path.join(G.OUT, 'carved.bin')
    want = [NAMES[q] for q in sys.argv[1:]] or list(NAMES.values())
    have = {} if not sys.argv[1:] else read(path_)
    with multiprocessing.Pool(3) as pool:
        got = dict(pool.map(one, want, chunksize=1))
    for nm, (v, n, u, t) in got.items():
        lo, size = v.min(0), np.maximum(np.ptp(v, 0), 1e-6)
        b = nm.encode().ljust(8, b'\0')[:8] + struct.pack('<II6f', len(v), len(t), *lo, *size)
        b += np.round((v - lo) / size * 65535).astype('<u2').tobytes()
        b += np.concatenate([np.round(n * 127), np.zeros((len(n), 1))], 1).astype('i1').tobytes()
        b += np.round(np.clip(u, -1, 1) * 127).astype('i1').tobytes()
        b += t.astype('<u2').tobytes()
        have[nm] = b + b'\0' * (-len(b) % 4)
    b = b'KGLY' + struct.pack('<I', len(have)) + b''.join(have.values())
    open(path_, 'wb').write(b)
    print('carved.bin', len(b) // 1024, 'KB', *have)
