#!/usr/bin/env python3
"""THE MAKERS ALONG THE GREAT STAIRS, CUT IN STONE (2026-12-28; godot/citadel/cd_relief.gd sets them into the walls, shaders/cd_relief.gdshader draws them).
tools/relief.gd has measured the citadel's own people from the side; here their depth is pressed flat, as a stonecutter does it: the outline stands up from the ground by two fingers,
within it only what lies before something else (an arm, a fold, the edge of a hat) keeps its step, and the roundness of a whole body is given up.
    godot -s res://citadel/tools/relief.gd -- <folder> 864 1056 1.85 <WHO ...>       (python3 make_relief.py --who prints the list)
    python3 make_relief.py <folder>                 writes ../data/art/rl_makers.png (slope across, slope up, height) and ../data/art/rl_makers_dye.webp (the paint)
On the stairs' outer walls is the day on which Samyu was made Sultan: nine companies, an usher to each, with what they bring, and a chair. The same way, with `--who nine` and
    python3 make_relief.py nine <folder>            writes rl_nine.webp and rl_nine_dye.webp; the beasts are measured here, from kits/fauna/models (mural_folk.py)
Needs numpy, scipy and PIL."""
import math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'data', 'art')
COLS, ROWS = 9, 4
W, H = 288, 352                    # one figure's field on the sheet
OVER = 3                           # measured so many times finer
WIDE = 1.85                        # metres of a person across it ...
CUT = 2.0 / 3.0                    # ... and of the wall: two treads
# who goes up: thirty-six, a maker to a riser. (who.number : movement @ seconds : thing : how far turned towards us)
WHO = """usher.0:spear@1.2:staff:14 monk.0:kora@0.5::18 bearer.0:sack@0.35::14 maid.0:basket@0.6::20 cook.0:tray@0.3::18 gardener.0:walk@0.25:jug:16
lampman.0:lamp@1.0::20 child.0:walk@0.5:-:18 laundress.1:basket@0.2::16 waterman.0:sack@0.8::16 physician.0:stroll@0.4::18 scullion.0:tray@0.7::16
astronomer.0:sight@1.0::10 guard.0:spear@0.6::16 dreamer.0:pace@0.3::18 stable.0:sack@0.1::14 musician.0:walk@0.75:-:18 countrywoman.1:basket@0.9::20
clerk.0:walk@0.15:book:20 groom.0:walk@0.6:-:16 maid.3:tray@0.1::20 monk.5:pace@0.7::16 cook.3:walk@0.35:ladle:16 keeper.0:walk@0.85:jug:18
gardener.3:sack@0.5::16 lady.1:stroll@0.8::20 historian.0:walk@0.45:book:18 child.2:walk@0.05:-:20 petitioner.3:pace@0.5::16 bearer.1:sack@0.7::12
laundress.2:sack@0.3::18 domeman.0:tray@0.5::16 towns.4:stroll@0.15::20 iceward.0:spear@0.2:staff:14 scullion.2:walk@0.2:broom:16 valet.0:lamp@0.4::22""".split()


def press(D, px, heal=0):
    """D: metres towards the eye (0: nobody), px points a metre -> how high the stone stands, in metres of the person. heal: close the seams of a body made of parts, so many points wide"""
    from scipy import ndimage as nd
    on = D > 0.0
    if heal:
        D = np.where(on, D, 0.0)
        D = nd.grey_closing(D, size=(heal, heal))
        on = D > 0.0
    on = nd.binary_opening(on, iterations=1)
    Z = np.where(on, D, 0.0)
    m = on.astype(np.float32)
    far = nd.distance_transform_edt(on) / px
    rim = np.clip(far / 0.034, 0, 1)
    rim = np.sqrt(1.0 - (1.0 - rim) ** 2)                       # (a quarter round)
    def mean(s):
        return nd.gaussian_filter(Z * m, s) / np.maximum(nd.gaussian_filter(m, s), 1e-3)
    wide, mid = mean(0.17 * px), mean(0.040 * px)
    soft = lambda x, s: s * np.tanh(x / s)
    whole = soft(wide - np.median(D[on]), 0.16) * 0.14
    parts = soft(mid - wide, 0.070) * 0.56
    small = soft(Z - mid, 0.022) * 1.25
    h = 0.060 * rim + (whole + parts + small) * np.clip(far / 0.020, 0, 1)
    h = np.where(on, np.maximum(h, 0.010 * rim), 0.0)
    return nd.gaussian_filter(h, 0.0022 * px)


# ------------------------------------------------------------------ the nine companies
SCALE = 0.43                       # how large a person is on that wall
PPM = 400                          # points to a metre of wall
PW, PH = 2.76, 1.0                 # a company's field
ACROSS = 2
# (as WHO)
NINE = """usher.1:spear@0.8:staff:12 monk.0:walk@0.3:-:16 guard.1:spear@0.3::14 groom.1:walk@0.6:-:18 bearer.2:sack@0.45::14 officer.0:stroll@0.2::18
usher.2:spear@1.6:staff:12 historian.0:walk@0.2:-:16 monk.1:kora@0.9::18 clerk.3:walk@0.7:-:14 monk.9:pace@0.2::16
usher.3:spear@2.4:staff:12 monk.2:walk@0.55:-:18 lampman.2:lamp@0.2::18 lampman.3:lamp@1.4::16 towns.2:stroll@0.6::18
usher.4:spear@0.5:staff:12 monk.3:pace@0.1::16 cook.1:tray@0.55::18 child.1:walk@0.3:-:16 gardener.2:sack@0.65::14
usher.5:spear@1.1:staff:12 monk.4:walk@0.8:-:18 waterman.2:walk@0.4:jug:16 laundress.3:basket@0.7::18 waterman.3:sack@0.2::14
usher.6:spear@1.9:staff:12 monk.5:pace@0.5::16 dreamer.1:walk@0.2:-:18 dreamer.2:stroll@0.7::16 lady.2:stroll@0.3::20
usher.7:spear@2.8:staff:12 monk.6:walk@0.1:-:18 guard.4:spear@1.1::14 astronomer.0:sight@1.5::12
usher.8:spear@0.2:staff:12 monk.7:walk@0.65:-:18 maid.5:basket@0.35::18 child.3:walk@0.6:-:16 countrywoman.3:basket@0.8::16
monk.8:walk@0.4:-:16 monk.10:pace@0.6::16 guard.6:spear@0.5::14 monk.12:kora@0.3::16
bearer.3:spear@0.4:staff:12 usher.9:spear@0.9:staff:12""".split()
# company by company: who stands where (metres of theirs from the left; -: behind the rest; +: before them), and the beasts [which, how high, where, when in its stride]
FIELD = [
    dict(who=[(0, 6.02), (1, 5.22), (2, 4.55), (3, 3.86, '+'), (4, 1.28), (5, .62)], beasts=[('horse', 2.12, 2.72, .30)]),
    dict(who=[(6, 6.02), (7, 5.24), (8, 4.52), (9, 1.46, '+'), (10, .70)], beasts=[('yak', 1.78, 2.92, .15)], bales=(2.72, 1.42)),
    dict(who=[(11, 6.02), (12, 5.26), (13, 4.44), (14, 1.30), (15, .62)], beasts=[('ox', 1.62, 2.86, .55)]),
    dict(who=[(16, 6.02), (17, 5.28), (18, 4.36), (19, 1.62), (20, .78)], beasts=[('goat', 1.28, 3.16, .10), ('goat', 1.18, 2.24, .62)]),
    dict(who=[(21, 6.02), (22, 5.24), (23, 4.60), (24, 1.02), (25, .50, '-')], beasts=[('staghorn-beetle', 1.02, 2.84, .35)]),
    dict(who=[(26, 6.02), (27, 5.26), (28, 4.62), (29, 3.46, '-'), (30, 2.06, '-')], beasts=[('draught-millipede', .53, 2.72, .20, '+')]),
    dict(who=[(31, 6.02), (32, 5.32), (33, 1.72), (34, .92)], beasts=[('elephant-bug', 2.02, 3.40, .40)]),
    dict(who=[(35, 6.02), (36, 5.24), (37, 4.52), (38, 1.86), (39, 1.08)], beasts=[('sheep', 1.02, 3.42, .15), ('sheep', .96, 2.62, .60)]),
    dict(who=[(40, 5.42), (41, 4.50), (42, 3.62), (43, 1.36)], beasts=[('dog', .80, 2.46, .25, '+')], gone=True),
    dict(who=[(44, 1.40), (45, 5.62, '+', True)], beasts=[], chair=3.42, bare=True),
]


def beast(name, high, t):
    from mural_folk import Beast
    z, col, n, g, L, k = Beast(name).seen('walk', t, math.pi / 2, 620)
    m = g >= 0
    P = (z.shape[0] - 9) / high                                  # (points to a metre of the size it is wanted in)
    from scipy import ndimage as nd
    z0, w = np.where(m, z - z[m].min(), 0.0), m.astype(np.float64)
    soft = nd.gaussian_filter(z0, 3.2) / np.maximum(nd.gaussian_filter(w, 3.2), 1e-6)      # (its body is made of facets; stone is rubbed round)
    step = np.abs(z0 - soft) > 0.030 * L                                                    # (but one leg stays before the other)
    z0 = np.where(step, z0, soft)
    D = np.where(m, z0 * (k / P) + 0.6, 0.0).astype(np.float32)
    c = (np.where(m[..., None], col, 0) / 255.0) ** 2.2
    return D, c.astype(np.float32), P


class Block:
    """a small thing modelled as heights: round bars, turned legs, cushions, cloth"""
    def __init__(b, w, h, px):
        b.px = px
        b.D = np.zeros((int(h * px), int(w * px)), np.float32)
        b.C = np.zeros(b.D.shape + (3,), np.float32)
        y, x = np.mgrid[0:b.D.shape[0], 0:b.D.shape[1]].astype(np.float32)
        b.x, b.y = (x + .5) / px - w / 2, (b.D.shape[0] - y - .5) / px

    def put(b, h, on, c):
        on = on & (h > b.D)
        b.D = np.where(on, h, b.D)
        b.C = np.where(on[..., None], np.asarray(c, np.float32) if np.ndim(c) == 1 else c, b.C)

    def bar(b, p, q, r0, r1, z, c):
        px, py, qx, qy = p[0], p[1], q[0], q[1]
        l = max((qx - px) ** 2 + (qy - py) ** 2, 1e-9)
        t = np.clip(((b.x - px) * (qx - px) + (b.y - py) * (qy - py)) / l, 0, 1)
        d = np.hypot(b.x - px - t * (qx - px), b.y - py - t * (qy - py))
        r = r0 + (r1 - r0) * t
        b.put(z + np.sqrt(np.maximum(r * r - d * d, 0)), d < r, c)

    def ball(b, x, y, rx, ry, z, c, deep=None):
        q = ((b.x - x) / rx) ** 2 + ((b.y - y) / ry) ** 2
        b.put(z + (deep or min(rx, ry)) * np.sqrt(np.maximum(1 - q, 0)), q < 1, c)

    def slab(b, x0, y0, x1, y1, z, deep, c, e=4.0):
        u, v = (b.x - (x0 + x1) / 2) / ((x1 - x0) / 2), (b.y - (y0 + y1) / 2) / ((y1 - y0) / 2)
        q = np.abs(u) ** (e * 3) + np.abs(v) ** e
        b.put(z + deep * np.maximum(1 - q, 0) ** .5, q < 1, c)

    def leg(b, x, y0, y1, r, z, c):
        """turned: a foot, three swellings, thin between them"""
        t = (b.y - y0) / (y1 - y0)
        w = r * (0.46 + 0.54 * np.abs(np.sin(np.pi * np.clip(t, 0, 1) * 3.0)) ** 1.5) * (1.0 + .20 * (1 - np.clip(t, 0, 1)))
        w = np.where((t > .965) | (t < .05), r * 1.12, w)
        d = np.abs(b.x - x)
        b.put(z + np.sqrt(np.maximum(w * w - d * d, 0)), (d < w) & (t >= 0) & (t <= 1), c)


GILT, MADDER, INDIGO, CREAM, SAFFRON, WALNUT = (.38, .215, .055), (.190, .022, .018), (.020, .045, .130), (.46, .37, .23), (.36, .175, .030), (.085, .042, .022)


def chair(px):
    """a high seat from the side, looking the way the companies come from; a footstool, and a parasol over it. Nobody sits there"""
    b = Block(2.6, 2.26, px)
    # the parasol: a pole behind the seat, a flat dome in eight gores, a hem with tassels
    b.bar((.60, .02), (.60, 1.95), .020, .018, .40, WALNUT)
    X, Y, A, H = .34, 1.76, .92, .36
    u = (b.x - X) / A
    v = np.clip((b.y - Y) / H, 0, 1)
    top = np.sqrt(np.maximum(1 - np.abs(u) ** 2.2, 0))
    dome = (np.abs(u) < 1) & (b.y >= Y) & (b.y - Y < H * top)
    r = np.clip(u / np.maximum(np.sqrt(np.maximum(1 - v ** 2, 1e-4)), .05), -1, 1)
    a = np.arcsin(r) / (np.pi / 2) * 4.0
    rib = np.abs(((a + .5) % 1.0) - .5)
    b.put(.44 + .26 * np.sqrt(np.maximum(1 - r * r * .9, 0)) - .020 * np.cos(np.pi * np.clip(rib * 2, 0, 1)) * -1, dome, np.where((rib < .055)[..., None], np.asarray(GILT, np.float32), np.where((np.floor(a + 4) % 2 == 0)[..., None], np.asarray(MADDER, np.float32), np.asarray((.24, .035, .026), np.float32))))
    hem = (np.abs(u) < 1.0) & (b.y < Y) & (b.y > Y - .105 - .018 * np.cos(b.x * 2 * np.pi / .115))
    b.put(.60 + .012 * np.cos(b.x * 2 * np.pi / .0575), hem, np.where((np.floor((b.x + 5) / .115) % 2 == 0)[..., None], np.asarray(INDIGO, np.float32), np.asarray(SAFFRON, np.float32)))
    b.bar((X - A, Y), (X + A, Y), .017, .017, .62, GILT)
    for j in range(-8, 9):
        b.ball(X + j * .115, Y - .145, .013, .028, .62, MADDER)
    b.ball(X, Y + H + .035, .034, .045, .62, GILT)
    b.bar((X, Y + H + .06), (X, Y + H + .135), .016, .004, .62, GILT)
    b.bar((.60, 1.95), (X, Y + H * .55), .012, .012, .38, WALNUT)
    # the seat: broad, on turned legs, its back a cloth over two posts
    for x in (-.50, .46):
        b.leg(x, .02, .64, .052, .62, GILT)
    b.bar((-.50, .24), (.46, .24), .020, .020, .60, GILT)
    b.slab(-.60, .63, .56, .735, .60, .070, GILT)
    for j in range(9):
        b.ball(-.52 + j * .125, .683, .026, .026, .655, MADDER if j % 2 else INDIGO)
    b.bar((.46, .70), (.52, 1.60), .036, .026, .64, GILT)
    b.ball(.525, 1.645, .050, .060, .64, GILT)
    cloth = (b.y > .80) & (b.y < 1.54) & (np.abs(b.x - .415 - .06 * (b.y - .8)) < .055 + .012 * np.sin(b.y * 21.0))
    b.put(.66 + .010 * np.sin(b.y * 34.0 + b.x * 40.0), cloth, np.where(((b.y * 9.0) % 1.0 < .22)[..., None], np.asarray(SAFFRON, np.float32), np.asarray(MADDER, np.float32)))
    b.slab(-.56, .735, .34, .880, .60, .110, INDIGO, 2.4)                    # two cushions, one on the other, and a bolster
    b.slab(-.50, .870, .32, .985, .58, .100, (.26, .075, .035), 2.4)
    b.ball(.245, 1.115, .125, .125, .66, MADDER, .05)
    b.ball(.245, 1.115, .078, .078, .700, SAFFRON, .02)
    b.ball(.245, 1.115, .022, .022, .715, GILT)
    for x0, x1 in ((-.66, -.36),):                                           # a cloth over the front, with three folds in it
        f = np.sin((b.x - x0) / (x1 - x0) * np.pi * 3.0)
        b.put(.70 + .016 * f, (b.x > x0) & (b.x < x1) & (b.y < .74) & (b.y > .30 + .018 * f), np.where(((b.y > .33) & (b.y < .39))[..., None], np.asarray(GILT, np.float32), np.asarray(MADDER, np.float32)))
    # the footstool
    for x in (-1.10, -.80):
        b.leg(x, .02, .19, .032, .62, GILT)
    b.slab(-1.19, .185, -.71, .275, .60, .070, INDIGO, 2.6)
    return b.D, b.C


def books(px):
    """a yak's load: long books, each in its cloth with a strap round it, six to a side, roped to a wooden frame; under them a rug"""
    b = Block(1.7, 1.2, px)
    rug = (np.abs(b.x) < .56) & (b.y > .04 + .02 * np.cos(b.x * 2 * np.pi / .07)) & (b.y < .62)
    w = b.y * 16.0
    b.put(.44 + .004 * np.sin(b.x * 60.0), rug, np.where(((w % 1.0) < .30)[..., None], np.asarray(SAFFRON, np.float32), np.where((np.floor(w) % 3 == 0)[..., None], np.asarray(INDIGO, np.float32), np.asarray((.150, .020, .016), np.float32))))
    b.slab(-.60, .150, .60, .195, .50, .050, WALNUT)
    y = .195
    for j, (t, l, o, c) in enumerate(((.112, .52, .010, (.200, .060, .020)), (.098, .50, -.020, (.300, .130, .024)), (.120, .53, .006, (.140, .018, .016)), (.090, .49, .024, (.230, .085, .022)), (.104, .51, -.012, (.120, .034, .020)), (.082, .46, .016, (.330, .160, .036)))):
        b.slab(o - l, y, o + l, y + t, .47, .105, c, 2.8)
        v = (b.y - y) / t
        fold = np.abs(v - .5 - (b.x - o) * .55) < .030                        # (the cloth's last corner, tucked in aslant)
        b.put(b.D + .006, fold & (np.abs(b.x - o) < l * .30) & (v > .12) & (v < .88), tuple(q * .8 for q in c))
        b.slab(o - .032, y + .004, o + .032, y + t - .004, .50, .092, CREAM, 2.8)
        y += t - .004
    for x in (-.36, .36):
        b.bar((x, .16), (x + (.03 if x < 0 else -.03), y), .013, .013, .575, (.20, .13, .06))
    b.bar((-.33, y - .01), (.33, y - .01), .013, .013, .55, (.20, .13, .06))
    return b.D, b.C


def lay(H_, C_, h, c, m, x, k, base):
    """one body on to the field: its middle at x (metres of theirs), feet on the lower edge, k: field points to its own"""
    from PIL import Image
    w, hh = max(1, round(h.shape[1] * k)), max(1, round(h.shape[0] * k))
    fit = lambda a: np.asarray(Image.fromarray(a.astype(np.float32)).resize((w, hh), Image.BOX if k < 0.6 else Image.BILINEAR))
    h2, m2 = fit(h), fit(m)
    c2 = np.dstack([fit(c[..., i] * m) for i in range(3)]) / np.maximum(m2, 1e-3)[..., None]
    x0 = round(x * SCALE * PPM - w / 2)
    y0 = H_.shape[0] - hh
    a0, a1, b0, b1 = max(0, x0), min(H_.shape[1], x0 + w), max(0, y0), H_.shape[0]
    s = (slice(b0 - y0, b1 - y0), slice(a0 - x0, a1 - x0))
    t = (slice(b0, b1), slice(a0, a1))
    from scipy import ndimage as nd
    e = nd.gaussian_filter(m2, 0.8) > 0.46
    lab, n = nd.label(e)
    if n > 1:
        big = np.bincount(lab.ravel())
        e = e & (big[lab] >= 60)
    on = e[s]
    H_[t] = np.where(on, np.maximum(h2[s] + base, 0), H_[t])
    C_[t] = np.where(on[..., None], c2[s], C_[t])


def cypress(w, h):
    """what stands between one company and the next"""
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    u = (x + .5 - w / 2) / (w / 2)
    v = 1.0 - (y + .5) / h
    wide = np.clip(np.where(v < .10, .10, .92 * np.sin(np.pi * np.clip((v - .07) / .93, 0, 1) ** .62) ** .72), 0, 1)
    r = np.abs(u) / np.maximum(wide, 1e-3)
    on = r < 1.0
    leaf = np.abs(((v * 34 - np.abs(u) * 5.0) % 1.0) - .5) * 2
    side = np.abs(((np.abs(u) * 5.5 + np.floor(v * 34 - np.abs(u) * 5.0) * .5) % 1.0) - .5) * 2
    H_ = .058 * np.sqrt(np.clip(1 - r * r, 0, 1)) + np.where(v > .10, .012 * leaf * (1 - .5 * side), 0)
    c = np.zeros((h, w, 3), np.float32) + np.array([.020, .068, .042], np.float32)
    return np.where(on, H_, 0), c, on


def nine(src):
    w, h = round(PW * PPM), round(PH * PPM)
    rows = -(-len(FIELD) // ACROSS)
    form = np.zeros((rows * h, ACROSS * w), np.float32)
    dye = np.zeros((rows * h, ACROSS * w, 3), np.float32)
    from multiprocessing import Pool
    with Pool(3) as pool:
        for i, (H_, C_) in enumerate(pool.imap(company, [(src, i) for i in range(len(FIELD))])):
            y, x = (i // ACROSS) * h, (i % ACROSS) * w
            form[y:y + h, x:x + w] = H_
            dye[y:y + h, x:x + w] = C_
            print(i, '%.1f cm' % (H_.max() * 100), flush=True)
    write(form, dye, 1.0 / PPM, 'rl_nine')


def company(q):
    from PIL import Image, ImageDraw
    from scipy import ndimage as nd
    src, i = q
    F = FIELD[i]
    w, h = round(PW * PPM), round(PH * PPM)
    px = W * OVER / WIDE
    rng = np.random.default_rng(9 + i)
    foot = round(.06 * px)                                        # (the studio's floor lies so high over its lower edge)
    H_, C_ = np.zeros((h, w), np.float32), np.zeros((h, w, 3), np.float32)
    if not F.get('bare'):
        T, c, on = cypress(round(.19 * PPM), round(.93 * PPM))
        lay(H_, C_, T, c, on.astype(np.float32), .125 / SCALE, 1.0, 0.0)
    todo = []
    for q in F['who']:
        D = np.fromfile('%s/%02d.f32' % (src, q[0]), np.float32).reshape(H * OVER, W * OVER)
        C = np.fromfile('%s/%02d.rgb' % (src, q[0]), np.float16).reshape(H * OVER, W * OVER, 3).astype(np.float32)
        D, C = np.where(D > 0, D * 2.0, 0.0)[:-foot], np.clip(C, 0, 4)[:-foot]
        if len(q) > 3:
            D, C = D[:, ::-1], C[:, ::-1]
        z = {'-': -1, '+': 2}.get(q[2] if len(q) > 2 else '', 1)
        todo.append((z, q[1], D, C, px, 0))
    for q in F['beasts']:
        D, C, P = beast(q[0], q[1], q[3])
        todo.append((1.5 if len(q) > 4 else 0, q[2], D, C, P, 7))
    for z, x, D, C, P, heal in sorted(todo, key=lambda q: q[0]):
        m = (D > 0).astype(np.float32)
        if heal:
            m = (nd.grey_closing(D, size=(heal, heal)) > 0).astype(np.float32)
            C = np.dstack([nd.grey_closing(C[..., j], size=(heal, heal)) for j in range(3)])
        t = press(D, P, heal)
        gone = F.get('gone') and not heal
        if gone:
            t = t * .10
            C = C * 0
        lay(H_, C_, t, C, m, x, SCALE * PPM / P, 0.0 if gone else {-1: 0.0, 0: .004, 1: .012, 1.5: .020, 2: .026}[z])
    if 'bales' in F:
        bx, by = F['bales']
        D, C = books(420)
        up = np.zeros((round((by - .62) * 420), D.shape[1]), np.float32)      # (so far it hangs over the ground)
        D, C = np.vstack([D, up]), np.vstack([C, np.zeros(up.shape + (3,), np.float32)])
        lay(H_, C_, press(D, 420), C, (D > 0).astype(np.float32), bx, SCALE * PPM / 420, .030)
    if 'chair' in F:
        D, C = chair(420)
        lay(H_, C_, press(D, 420), C, (D > 0).astype(np.float32), F['chair'], SCALE * PPM / 420, .006)
    H_ *= SCALE * .78
    if F.get('gone'):                                         # it has been dressed flat again with a claw chisel, six teeth at a stroke, this way and that; whoever did it stopped at the dog
        keep = nd.binary_dilation(C_.sum(-1) > 0, iterations=6)
        im = Image.new('L', (w * 2, h * 2), 0)
        d = ImageDraw.Draw(im)
        for _ in range(1500):
            x, y = rng.uniform(-20, w * 2 + 20), rng.uniform(-20, h * 2 + 20)
            a = math.radians(58 + 22 * math.sin(x / 270.0 + 1.9 * math.sin(y / 310.0))) * (1 if math.sin(x / 210.0 + 2.0 * math.sin(y / 170.0)) > -.2 else -1) + rng.normal(0, .07)
            l, deep = rng.uniform(34, 74), rng.uniform(120, 255)
            for t in range(6):
                ox, oy = -math.sin(a) * (t - 2.5) * 6.2, math.cos(a) * (t - 2.5) * 6.2
                s0, s1 = rng.uniform(-5, 5), l + rng.uniform(-8, 8)
                d.line([x + ox + s0 * math.cos(a), y + oy + s0 * math.sin(a), x + ox + s1 * math.cos(a), y + oy + s1 * math.sin(a)], fill=int(deep * rng.uniform(.75, 1.0)), width=2)
        cut_ = nd.gaussian_filter(np.asarray(im.resize((w, h), Image.BOX), np.float32) / 255.0, .55)
        wavy = nd.gaussian_filter(rng.normal(0, 1, H_.shape), 22)
        wavy /= np.abs(wavy).max()
        edge = np.minimum(np.minimum(np.arange(w)[None, :], np.arange(w)[None, ::-1]), np.minimum(np.arange(h)[:, None], np.arange(h)[::-1, None])) / PPM
        H_ = np.where(keep, H_, H_ + (.0034 - .0024 * cut_ + .0016 * wavy) * np.clip((edge - .012 * (1 + wavy)) / .035, 0, 1))
    return H_, C_


def write(form, dye, step, name):
    from PIL import Image
    gy, gx = np.gradient(form, step)
    nx, ny = -gx, gy                                             # (up is towards smaller rows)
    l = np.sqrt(nx * nx + ny * ny + 1.0)
    rgb = np.stack([nx / l * 0.5 + 0.5, ny / l * 0.5 + 0.5, np.clip(form / 0.05, 0, 1)], -1)
    im = Image.fromarray((rgb * 255 + 0.5).astype(np.uint8))
    if name == 'rl_makers':
        im.save(os.path.join(OUT, name + '.png'), optimize=True)
    else:
        im.save(os.path.join(OUT, name + '.webp'), lossless=True, method=4)
    s = np.clip(dye, 0, 1)
    s = np.where(s <= 0.0031308, s * 12.92, 1.055 * np.power(np.maximum(s, 1e-6), 1 / 2.4) - 0.055)
    Image.fromarray((s * 255 + 0.5).astype(np.uint8)).save(os.path.join(OUT, name + '_dye.webp'), quality=84, method=6)
    print('height at most %.1f cm' % (form.max() * 100))


def main(src):
    from PIL import Image
    n = len(WHO)
    form = np.zeros((ROWS * H, COLS * W), np.float32)
    dye = np.zeros((ROWS * H, COLS * W, 3), np.float32)
    px = W * OVER / WIDE
    for i in range(n):
        D = np.fromfile('%s/%02d.f32' % (src, i), np.float32).reshape(H * OVER, W * OVER)
        D = np.where(D > 0.0, D * 2.0, 0.0)
        C = np.fromfile('%s/%02d.rgb' % (src, i), np.float16).reshape(H * OVER, W * OVER, 3).astype(np.float32)
        D[:OVER * 3] = D[-OVER * 2:] = 0.0
        D[:, :OVER * 3] = D[:, -OVER * 3:] = 0.0
        small = lambda a: a.reshape(H, OVER, W, OVER, *a.shape[2:]).mean((1, 3))
        x, y = (i % COLS) * W, (i // COLS) * H
        form[y:y + H, x:x + W] = small(press(D, px))
        m = (D > 0.0).astype(np.float32)
        c = small(np.clip(C, 0, 4) * m[..., None]) / np.maximum(small(m), 1e-3)[..., None]
        dye[y:y + H, x:x + W] = c
        print(i, WHO[i], '%.3f' % form[y:y + H, x:x + W].max(), flush=True)
    k = CUT / WIDE                                               # (from the person's metres to the wall's)
    form *= k
    write(form, dye, CUT / W, 'rl_makers')


if __name__ == '__main__':
    if '--who' in sys.argv:
        print(' '.join(NINE if 'nine' in sys.argv else WHO))
    elif sys.argv[1] == 'nine':
        nine(sys.argv[2])
    else:
        main(sys.argv[1])
