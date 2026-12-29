#!/usr/bin/env python3
"""THE RIVER ALPH, PAINTED ALONG THE LONG PASSAGE (2026-12-27, painted over on 2026-12-29; godot/citadel/cd_alph.gd puts it up, shaders/cd_alph.gdshader is the ground: sky, hills, meadow,
water and rock). Here is everything that stands on that ground: trees, beasts, houses, people, clouds; each once, on one sheet, and beside the sheet a list of where each is and how large
it is in metres.

What lives in the picture and what is built in it has sat for the painter: the trees and flowers of the gardens, the residents, the North Gate, the houses of the town, the Dome, the
pavilion. The game draws them itself, from straight before them; that takes a machine with a screen, once:
    python3 make_mural.py --ask <folder>          says the four commands, and writes <folder>/built_1.json and built_2.json for two of them
    python3 make_mural.py <folder> [--sheet <file>]     paints: ../data/art/tr_mural.webp and tr_mural.json
The hands: mural_sat.py (the brush), mural_pen.py (the pen), mural_rocks.py, mural_folk.py. Needs numpy, scipy and PIL; the beasts are read from kits/fauna/models."""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from mural_pen import Fig, mix, smooth, INK, GOLD, SILVER
from mural_rocks import *
from mural_folk import *
import mural_coral as coral
from mural_sat import Board, sat, brush, small, roughen, trees, step

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
WIDE = 4096
SIDE = PI / 2                                  # a beast that goes to the right
SAT = ''                                       # the folder with those who sat
FIG = {}                                       # name -> (picture, metres from its left edge to its foot's middle, metres from its lower edge to its foot, millimetres a point)

# ---------------------------------------------------------------- who was asked to sit
TREES = 'wisteria parrotia flame lantern willow.g prismgum amethyst agate haze arbutus cherry jade shangri mossball lattice cloud veil candelabra bliss cedar larch plane iron.l spire ginkgo birch'
FLOWERS = 'lupin poppy penst daisy aster salvia stipa fireweed treelily cornlily aloe snow'
PEOPLE = ['gardener.0:sweep@1:40', 'gardener.1:sweep@0.4:-30', 'lady.0:wait@1:20', 'lady.1:wait@1:-25', 'towns.0:walk@0.35:48', 'countrywoman.0:walk@0.7:50', 'towns.3:sack@0.4:46', 'countrywoman.4:basket@0.4:46',
          'towns.5:cross@1:24', 'petitioner.2:cross@1:-32', 'officer.0:behind@1:4', 'lady.2:cross@1:0', 'musician.0:folded@1:0', 'towns.2:cross@2:22', 'countrywoman.6:wait@1:0', 'towns.1:sit@1:62', 'envoy.0:sit@1:62',
          'merchant.0:sit@1:62', 'caller.0:sit@1:62', 'merchant.1:walk@0.5:46', 'envoy.yuni.0:walk@0.2:46', 'petitioner.4:talk@1:36', 'countrywoman.2:talk@1:-40', 'child.0:walk@0.4:46', 'lady.3:walk@0.5:-46', 'officer.1:walk@0.6:-46']
# what is built, as the scene's own drawing camera sees it: name -> [zones, which way, the picture's middle and plane, how high, how far behind the plane, at which hour]
BUILT = {'gate2': ['gate,walls,shells', 'cross', [0, 14.5, -20], 41, 50, 15.2], 'wallw': ['gate,walls,shells', 'cross', [-66, 13.0, -20], 40, 260, 15.2], 'walle': ['gate,walls,shells', 'cross', [66, 13.0, -20], 40, 260, 15.2],
         'dome': ['walls,land,shells', 'cross', [-126, 23, 34], 62, 74, 15.2], 'townw': ['walls,land', 'cross', [-74, -64, -232], 84, 190, 15.2], 'towne': ['walls,land', 'cross', [74, -64, -232], 84, 190, 15.2],
         'bara': ['walls,land', 'long', [-131.4, -153.3, -320.25], 12.5, 13.2, 16.2]}


def ask(folder):
    F = os.path.abspath(folder)
    os.makedirs(os.path.join(F, 'built'), exist_ok=True)
    g = 'python3 tools/harness.py lock --priority --lane rtx -- godot --path godot '
    print(g + '--resolution 640x360 -s res://citadel/tools/mural_sit.gd -- %s/trees --px=900 %s' % (F, TREES))
    print(g + '--resolution 640x360 -s res://citadel/tools/mural_sit.gd -- %s/flowers --px=560 %s' % (F, FLOWERS))
    print(g + '--resolution 640x360 -s res://citadel/tools/sitters.gd -- %s/people --low=-0.12 --high=2.28 --wide=2.2 --mm=2.5 %s' % (F, ' '.join(PEOPLE)))
    runs = {}
    for n, (z, cut, c, size, deep, hour) in BUILT.items():
        d = [10, 0, 0] if cut == 'long' else [0, 0, -10]
        runs.setdefault(z, []).append({'zone': z.split(',')[0], 'cut': cut, 'c': c, 'size': size, 'deep': deep, 'hour': hour, 'day': 1, 'bright': 1.0, 'rest': 24, 'wait': 16, 'coarse': 80, 'hide_ui': True,
                                       'eye': [c[i] + d[i] for i in range(3)], 'at': c, 'out': '%s/built/%s.png' % (F, n)})
    for i, (z, L) in enumerate(runs.items()):
        q = os.path.join(F, 'built_%d.json' % (i + 1))
        json.dump(L, open(q, 'w', encoding='utf-8', newline='\n'))
        print(g + '--resolution 1920x1080 res://citadel.tscn -- --zones=%s --no-people --no-gi --shot-batch=%s' % (z, q))


# ---------------------------------------------------------------- how a figure comes to be
def fig(name, w, h, mm, seed, draw, keep=(), **how):
    f = Fig(w, h, mm, seed)
    draw(f)
    im, x, y = f.cut()
    FIG[name] = (roughen(im, seed, keep=keep, **how), x, -y, mm)


def put(name, im, mm, y=0.0, seed=1, keep=(), **how):
    FIG[name] = (roughen(im, seed, keep=keep, **how), im.width * mm / 2000.0, y, mm)


T, P, B = 2.3, 1.25, 1.35                      # millimetres a point: trees, people, beasts
_list = {}


def plant(of, high, seed, where='trees', mm=T, **how):
    """one of the garden's own, `high` metres tall on the wall"""
    if where not in _list:
        _list[where] = trees(os.path.join(SAT, where))
    n = of.replace('.', '')
    t = _list[where][n]
    how = dict({'dab': 3, 'inner': 0.30, 'light': 0.96, 'sat_': 0.94, 'edge': 0.8, 'rim': 0.26, 'tones': 7, 'much': 0.38}, **how)
    return sat(os.path.join(SAT, where, n), t['mm'], t['foot'], high / t['h'], mm, seed, **how)


def one(i, seed=None, high=0.195, mm=P, **how):
    """a resident; high: so much of a metre for every metre"""
    return sat(os.path.join(SAT, 'people', '%02d' % i), 2.5, 0.12, high, mm, 100 + i if seed is None else seed, **dict({'light': 0.96, 'sat_': 0.92}, **how))


def turf(x, w, seed, tall=0.070):
    """what grows round a foot: a little shade, and blades over it, no two alike"""
    def draw(f):
        r = f.r
        for i in range(14):
            t = r.uniform(-1, 1)
            f.poly(f.lobes(x + t * w * .60, .003 + .007 * r.random(), w * r.uniform(.07, .19), .006 + .006 * (1 - abs(t)), 5, .40, r.random() * 6), mix((36, 52, 38), (62, 80, 46), r.random()))
        for i in range(int(330 * w)):
            t = max(-1.0, min(1.0, r.gauss(0, .48)))
            h = tall * r.uniform(.35, 1.0) * (1 - .55 * abs(t))
            a = r.gauss(0, .34) + t * .30
            b = x + t * w
            c = mix(mix((36, 62, 44), (88, 104, 56), r.random()), (164, 146, 82), .55 * r.random() ** 3)
            f.line(smooth([(b, .002), (b + a * h * .30, h * .55), (b + a * h * .95, h)], 4), .0052, .0010, c)
    return draw


def bush(of, high, seed, where='flowers', mm=1.7):
    return plant(of, high, seed, where, mm, dab=2, inner=.45, edge=.7)


def tree(name, of, high, seed, w=.15, **how):
    q = plant(of, high, seed, **how)
    b = Board(q[0].width * T / 1000 + .5, q[0].height * T / 1000 + .16, T, seed)
    FIG[name] = b.lay(q).pen(turf(0, w, seed), much=.2).cut()


def thread(f):
    """what comes out of the rock: no broader than a finger, silver leaf, and blue over it"""
    for q, c, w in ((0, (40, 62, 104), .028), (0, SILVER, .021), (.004, (232, 238, 242), .0035), (-.006, (74, 108, 150), .0025)):
        f.line(smooth([(.004 + q, .37), (.012 + q, .25), (-.004 + q, .16), (.016 + q, .07), (.05 + q, .012), (.15 + q, -.004)], 9), w * .5, w * 1.3, c)


def small_one(name, of, high, seed, **how):
    q = plant(of, high, seed, 'flowers', 1.7, **dict({'dab': 2, 'inner': 0.45, 'edge': 0.7}, **how))
    b = Board(q[0].width * 1.7 / 1000 + .3, q[0].height * 1.7 / 1000 + .10, 1.7, seed)
    FIG[name] = b.lay(q).pen(turf(0, .07, seed, .05), much=.2).cut()


# ---------------------------------------------------------------- what is built
def building(name, box=None, gone=None, dark=0.0):
    """an elevation; what is nothing round it is cut away. box: x0, y0, x1, y1 in points; gone: of what is left, more that goes: rectangles"""
    a = np.asarray(Image.open(os.path.join(SAT, 'built', name + '.png')).convert('RGB')).astype(np.float32) / 255
    if box is not None:
        a = a[box[1]:box[3], box[0]:box[2]]
    none = a.max(-1) < 0.004
    for g in gone or ():
        none[g[1]:g[3], g[0]:g[2]] = True
    lab, _ = nd.label(np.pad(none, 1, constant_values=True))
    A = 1.0 - (lab == lab[0, 0])[1:-1, 1:-1].astype(np.float32)
    a[none if dark == 0 else a.max(-1) < dark] = (0.085, 0.080, 0.135)      # (what is dark within is a painter's dark: indigo and a little black)
    return a, A


def painted(a, A, q, seed, mm, foot=0.0, mid=0.0, **how):
    """q: how many points at twice the wall's fineness one of the picture's points becomes"""
    size = (round(a.shape[1] * q), round(a.shape[0] * q))
    big = lambda z: np.asarray(Image.fromarray(np.uint8(np.clip(z, 0, 1) * 255 + 0.5)).resize(size, Image.BOX if q < 1 else Image.BICUBIC)).astype(np.float32) / 255
    A = big(A)
    p = brush(big(a) ** 0.90, A, None, seed, **dict({'much': 0.40, 'tones': 6, 'dab': 2, 'inner': 0.75}, **how))
    im = small(p, step(0.3, 0.7, A), 0.5)
    return im, im.width * mm / 2000 + mid, foot, mm


# where, in the elevations of the wall, the wall ends and what stands behind it begins (points): its battlements' foot, and its towers one by one
def _tower(x, l0, l1, r0, r1):
    """one of the wall's round towers with its tent of tiles; x: its middle; l0, l1, r0, r1: its sides at the picture's foot and under its collar"""
    return [(l0, 1080), (l1, 644), (l1 - 14, 640), (x - 162, 606), (x - 161, 556), (x - 112, 556), (x - 118, 540), (x - 40, 500), (x - 4, 480), (x - 2, 434), (x + 2, 434), (x + 4, 480), (x + 40, 500), (x + 118, 540),
            (x + 112, 556), (x + 161, 556), (x + 162, 590), (r1 + 10, 640), (r1, 644), (r0, 1080)]


FRONT = {'wallw': (646, [_tower(840, 683, 704, 998, 979)]), 'walle': (646, [_tower(1082, 922, 946, 1243, 1222)])}


def city(mm=1.8, w=3.9, h=1.80):
    """the town as no eye could see it: the gate and the wall large before it, its houses in their rows behind and above, and over them the domes of the palace. All of it is taken from the
    thing itself; only how it is laid together is the painter's"""
    k = 1000 / mm * 2
    W, H = int(w * k), int(h * k)
    big = Image.new('RGBA', (W, H), (0, 0, 0, 0))

    def bring(name, high, keep=None, box=None):
        a, A = building(name)
        im = Image.fromarray(np.uint8(np.dstack([a, A if keep is None else A * keep(A.shape)]) * 255 + 0.5), 'RGBA')
        if box is not None:
            im = im.crop(box)
        q = BUILT[name][3] / 1080 * high * k
        return im.resize((max(1, round(im.width * q)), max(1, round(im.height * q))), Image.LANCZOS), q

    def lay(im, x, y):      # (its left edge, its lower edge: metres)
        o = Image.new('RGBA', big.size, (0, 0, 0, 0))
        o.paste(im, (round(x * k), round(H - y * k - im.height)))
        big.alpha_composite(o)
    # behind everything the palace: its own walls once more, smaller, and what looks over them. (In an elevation from the north the east is on the left)
    S1 = .0272
    e, q = bring('walle', S1)
    lay(e, .20, .30 - (1080 - 1000) * q / k)
    e, q = bring('wallw', S1, None, (0, 0, 1630, 1080))
    lay(e, w / 2 - .02, .30 - (1080 - 1000) * q / k)
    # the houses: a hill of them, its line above as uneven as they are
    S2 = .0150
    def hill(s):
        def f(shape):
            yy, xx = np.mgrid[0:shape[0], 0:shape[1]].astype(np.float32)
            return ((yy > 96) & (xx > 374 if s > 0 else xx < 1590)).astype(np.float32)      # (it ends on either side with a house's own corner)
        return f
    e, q = bring('towne', S2, hill(1.0), (232, 0, 1920, 1080))
    lay(e, .02, .26 - .52)
    e, q = bring('townw', S2, hill(-1.0), (0, 0, 1690, 1080))
    lay(e, w - .02 - e.width / k, .26 - .52)
    # the wall itself, and at either end a tower
    S3 = .0335

    def front(name):
        y, T = FRONT[name]

        def f(shape):
            m = Image.new('L', (shape[1], shape[0]), 0)
            d = ImageDraw.Draw(m)
            d.rectangle([0, y, shape[1], shape[0]], fill=255)
            for t in T:
                d.polygon(t, fill=255)
            return np.asarray(m).astype(np.float32) / 255
        return f
    low = lambda q: -(1080 - 992) * q / k      # (the foot of the wall's stone is at 992)
    e, q = bring('walle', S3, front('walle'), (916, 0, 1920, 1080))
    lay(e, .06, low(q))
    e, q = bring('wallw', S3, front('wallw'), (0, 0, 1004, 1080))
    lay(e, w - .06 - e.width / k, low(q))
    e, q = bring('gate2', S3, None, (300, 0, 1620, 1080))
    lay(e, w / 2 - e.width / k / 2, -(1080 - 962) * q / k)
    s = np.asarray(big).astype(np.float32) / 255
    A = s[..., 3]
    p = brush(s[..., :3] ** 0.88, A, None, 77, much=0.36, tones=6, dab=2, inner=0.75)
    im = small(p, step(0.3, 0.7, A), 0.5)
    b = Board(w + .1, h + .1, mm, 78, .04)
    b.lay((im, im.width * mm / 2000, 0.0, mm)).pen(lambda f: [turf(x, .16, 80 + i, .06)(f) for i, x in enumerate((-1.80, -1.42, -1.05, -.62, .60, .98, 1.40, 1.78))], much=.2)
    return b.cut()


def paint():
    # ---------------- trees: which of the garden's trees stands for which of the poem's
    tree('cypress', 'flame', 1.72, 1, .10, light=1.05)
    tree('cypress2', 'spire', 1.40, 31, .10, tint=(1.35, 1.10, .74), sat_=.8, light=1.25)
    tree('almond', 'cherry', 1.34, 3)
    tree('almond2', 'haze', 1.26, 14, tint=(1.12, 1.03, .92), light=1.10)
    tree('peach', 'veil', 1.12, 35, light=.92)
    tree('plane', 'plane', 1.24, 5, .20)
    tree('maple', 'iron.l', 1.24, 12)
    tree('willow', 'willow.g', 1.26, 6, .18)
    tree('apple', 'parrotia', .92, 7)
    tree('incense', 'arbutus', .96, 8, light=1.15)
    tree('azure', 'wisteria', 1.16, 13)
    tree('giant', 'prismgum', 1.70, 9, .22, light=.86)
    tree('giant2', 'mossball', 1.62, 19, .20, tint=(1.18, .94, .72), light=.92)
    tree('giant3', 'amethyst', 1.66, 29, .20, light=.86)
    tree('cedar', 'cedar', 1.80, 10, .16, light=1.25)
    tree('cedar2', 'cloud', 1.42, 40, .14)
    tree('cedarb', 'candelabra', 1.48, 11, .13)
    tree('larch', 'larch', 1.62, 41, .13)
    tree('birch', 'birch', 1.34, 42, .16)
    tree('ginkgo', 'ginkgo', 1.50, 43, .11, light=.90)
    tree('cane', 'jade', 1.30, 44, .14, light=.92)
    # a cypress in the arms of a tree in blossom, as every painter has it
    c, a = plant('flame', 1.68, 2, light=1.0), plant('shangri', .98, 22)
    FIG['wound'] = Board(2.0, 1.95, T, 2).lay(c, .05).lay(a, -.14).pen(turf(-.03, .20, 2), much=.2).cut()
    for n, of, high, s in (('lupin', 'lupin', .36, 20), ('penst', 'penst', .30, 21), ('aster', 'aster', .27, 22), ('daisy', 'daisy', .25, 26), ('poppy', 'poppy', .27, 27), ('salvia', 'salvia', .34, 28), ('treelily', 'treelily', .36, 25),
                           ('fireweed', 'fireweed', .42, 24), ('snow', 'snow', .32, 30)):
        small_one(n, of, high, s)
    small_one('reeds', 'stipa', .50, 23, tint=(.94, .88, .74), light=.90)
    fig('lotus', .6, .2, 1.5, 24, lambda f: lotus(f, (70, 124, 92), (222, 120, 150)))
    # ---------------- rock, water, air
    R3 = [(116, 48, 44), (74, 40, 66), (150, 82, 50)]
    K = (GOLD, SILVER)
    FIG['spring'] = Board(1.7, 1.2, T, 1).lay(coral.spring(T)).pen(thread, K).pen(turf(-.34, .16, 5), much=.2).pen(turf(.40, .14, 6), much=.2).cut()
    FIG['cliff'] = coral.cliff()
    FIG['burst'] = coral.burst()
    fig('hang', 1.8, .8, 2.2, 4, lambda f: hanging(f, 1.6, 17, .62, R3), K)
    fig('hang2', 1.5, .8, 2.2, 44, lambda f: hanging(f, 1.3, 11, .44, [(62, 40, 70), (118, 62, 46), (52, 44, 80)]), K)
    fig('stand', 1.4, .5, 2.2, 5, lambda f: hanging(f, 1.2, 12, .36, R3, True), K)
    fig('cloud', 1.4, .34, 1.9, 6, lambda f: cloud(f, 1.3, (236, 206, 196), (150, 92, 112)), K)
    fig('cloud2', 1.1, .30, 1.9, 46, lambda f: cloud(f, 1.0, (244, 232, 210), (96, 132, 160), 5), K)
    fig('cloud3', 1.5, .34, 1.9, 47, lambda f: cloud(f, 1.4, (120, 76, 120), (54, 32, 66), 8), K)
    fig('moon', .6, .6, 1.8, 7, lambda f: moon(f, .19), K)
    # ---------------- houses
    FIG['city'] = city()
    a, A = building('dome', (345, 40, 1545, 957))
    b = Board(1.62, 1.12, 1.7, 71, .04).lay(painted(a, A, 1.26, 71, 1.7), 0, .004)
    b.lay(bush('bodhi', .40, 90, 'trees'), .575).lay(bush('shangri', .33, 91, 'trees'), .395)      # (what stands before the garden wall)
    for i, (n, h, x) in enumerate((('blwh', .17, .645), ('blcr', .15, .52), ('blbl', .13, .455), ('blor', .15, .335), ('blwh', .10, .255), ('blcr', .085, .175), ('blbl', .075, .10), ('blwh', .085, .015), ('blor', .07, -.055), ('blcr', .075, -.44),
                                   ('blwh', .09, -.52), ('blbl', .10, -.60), ('blor', .12, -.665))):
        b.lay(bush(n, h, 92 + i), x, -.002 - .004 * (i % 3), i % 2 == 0)
    FIG['dome'] = b.pen(lambda f: [turf(x, .15, 110 + i, .05)(f) for i, x in enumerate((-.62, -.40, -.20, .02, .25, .47, .64))], much=.2).cut()
    a, A = building('bara', (498, 56, 1424, 1012), dark=.165)
    b = Board(1.10, 1.02, 1.6, 72, .04).lay(painted(a, A, .98, 72, 1.6), 0, .0)
    for i, (n, h, x) in enumerate((('blcr', .19, -.355), ('blwh', .15, -.29), ('blbl', .12, -.225), ('blor', .09, -.165), ('blor', .10, .165), ('blwh', .13, .235), ('blcr', .16, .30), ('blbl', .20, .365))):
        b.lay(bush(n, h, 130 + i, mm=1.6), x, -.004 * (i % 3), i % 2 == 0)
    FIG['kiosk'] = b.pen(lambda f: [turf(x, .13, 140 + i, .05)(f) for i, x in enumerate((-.33, -.20, .20, .33))], much=.2).cut()
    fig('bridge', 1.6, .5, 1.7, 12, lambda f: bridge(f, 1.4))
    fig('tent', 1.0, .5, 1.6, 13, lambda f: tent(f, (142, 36, 40), (150, 40, 44), 1.0, (34, 58, 112)), K)
    fig('tent2', 1.0, .5, 1.6, 53, lambda f: tent(f, (34, 92, 100), (190, 122, 52), .90, (112, 34, 56)), K)
    # ---------------- people
    FIG['gardener'], FIG['lady'], FIG['lady2'], FIG['porter'], FIG['porter2'] = one(1), one(3), one(2), one(6), one(7)
    FIG['walkers'] = Board(.7, .45, P, 17).lay(one(4), -.085, .006).lay(one(5), .075).cut()
    FIG['walkers2'] = Board(.7, .45, P, 18).lay(one(20), .085, .008).lay(one(19), -.080).cut()
    FIG['mother'] = Board(.7, .45, P, 19).lay(one(23, high=.185), -.115).lay(one(24), .05, .004).cut()
    FIG['damsel'] = Board(.8, .62, P, 14).pen(lambda f: damsel(f, 0), K).lay(one(11, high=.205), 0, .030).pen(lambda f: damsel(f, 1), K).cut()
    FIG['players'] = Board(.8, .46, P, 19).lay(one(10), .02, .062).pen(board).lay(one(8), -.165, .004).lay(one(9), .170).cut()
    FIG['fisher'] = Board(1.0, .42, P, 20).pen(lambda f: rod(f, 0)).lay(one(13), 0).pen(lambda f: rod(f, 1)).cut()
    # the woman under the moon, larger than anybody else on either wall: all one sees of her is where the moon comes over her shoulder
    FIG['wailing'] = one(2, 121, .345, 1.35, light=.62, sat_=.14, even=.30, tint=(.66, .52, 1.12), rim=0.0, rimc=(.67, .77, .86), much=.12, tones=8, moon=(1.0, -.42, 13.0))
    for n, d in (('boat', False), ('boatd', True)):
        dim = {'light': .34, 'sat_': .5, 'rim': 0.0} if d else {}
        FIG[n] = Board(.9, .50, P, 22, .03).pen(lambda f: boat(f, True, d, 0), K).lay(one(22, high=.168, **dim), -.085, .068).pen(lambda f: boat(f, True, d, 1), K).cut()
    fig('dragonfly', .6, .4, P, 24, lambda f: dragonfly(f, (34, 116, 130), (150, 190, 196)), K)
    fig('dragonfly2', .6, .4, P, 25, lambda f: dragonfly(f, (168, 52, 44), (232, 190, 150)), K)
    # ---------------- beasts
    put('grazing', beast('horse', 'graze', .5, .46, B, (206, 188, 160), yaw=-SIDE), B)
    put('grazing2', beast('horse', 'graze', .2, .44, B, (142, 84, 60)), B)
    for n, i, coat, cloth, flag, dark in (('rider', 15, (150, 86, 58), (176, 52, 46), None, 0), ('rider2', 16, (74, 66, 76), (52, 104, 104), (176, 50, 44), 0), ('riderd', 17, (46, 42, 58), (34, 28, 44), (38, 30, 46), 1), ('riderd2', 18, (46, 42, 58), (28, 32, 48), None, 1)):
        ride = beast('horse', None, 0, .46, B, coat, dark=.45 if dark else 0.0)
        w, h = ride.width * B / 1000, ride.height * B / 1000
        trim = (62, 54, 72) if dark else GOLD      # (on the far shore nothing is bright but the points of the spears)
        who = one(i, high=.190, mm=B, **({'light': .32, 'sat_': .5, 'rim': 0.0} if dark else {}))
        b = Board(w + .5, h + .52, B, 30 + i)
        b.lay((roughen(ride, 30 + i), w / 2, 0.0, B)).pen(lambda f: saddle(f, w, h, cloth, trim, 0), K).lay(who, -.012, h * .60 - .098).pen(lambda f: saddle(f, w, h, cloth, trim, 1, flag, dark), K)
        FIG[n] = b.cut()
    put('yak', beast('yak', 'walk', .3, .46, B, (72, 58, 66)), B)
    m = beast('draught-millipede', 'walk', .1, 1.15, B, (122, 64, 46))
    put('caravan', on(m, B, lambda f, w, h: bales(f, w, h, 6), 5), B)
    e = beast('elephant-bug', 'walk', .2, .64, B, (62, 92, 98))
    put('howdah', on(e, B, lambda f, w, h: howdah(f, w, h, (170, 46, 48), GOLD), 6, .34), B, keep=(GOLD,))
    put('duck', beast('duck', 'perch', 0, .15, B, (206, 172, 120)), B)
    put('goats', beast('goat', 'graze', .2, .23, B, (222, 210, 188)), B)
    put('stag', beast('staghorn-beetle', 'walk', .2, .46, B, (104, 40, 42)), B)
    put('great', beast('quetzalcoatlus', 'perch', 0, .40, B, (206, 160, 116)), B)
    put('gliding', beast('quetzalcoatlus', 'glide', .3, .80, B, (196, 146, 110), yaw=.35, pitch=-.95), B)
    fig('bats', 1.0, .7, B, 61, bats)
    fig('fish', .6, .24, B, 62, blind_fish)
    put('dog', beast('dog', 'walk', .3, .19, B, (206, 160, 96)), B)


def pack():
    """all on one sheet: the tallest first, in rows"""
    L = sorted(FIG, key=lambda n: -FIG[n][0].height)
    y = 0
    at = {}
    shelves = []                               # (y, height, how far it is full)
    for n in L:
        w, h = FIG[n][0].width + 8, FIG[n][0].height + 8
        for s in shelves:
            if s[1] >= h and s[2] + w <= WIDE:
                at[n] = (s[2], s[0])
                s[2] += w
                break
        else:
            shelves.append([y, h, w])
            at[n] = (0, y)
            y += h
    high = (y + 15) // 16 * 16
    im = Image.new('RGBA', (WIDE, high), (0, 0, 0, 0))
    rec = {}
    for n in L:
        p, fx, fy, mm = FIG[n]
        X, Y = at[n][0] + 4, at[n][1] + 4
        im.paste(p, (X, Y))
        if n == 'city':      # (on the other wall there is only the wall, once this end of it and once that)
            for q, a0, a1 in (('wall', 0.0, 0.292), ('wall2', 0.716, 1.0)):
                rec[q] = {'uv': [round(v, 6) for v in ((X + a0 * p.width) / WIDE, Y / high, (a1 - a0) * p.width / WIDE, p.height / high)], 'w': round((a1 - a0) * p.width * mm / 1000, 4), 'h': round(p.height * mm / 1000, 4),
                          'x': round((a1 - a0) * p.width * mm / 2000, 4), 'y': round(float(fy), 4)}
        rec[n] = {'uv': [round(v, 6) for v in (X / WIDE, Y / high, p.width / WIDE, p.height / high)], 'w': round(p.width * mm / 1000, 4), 'h': round(p.height * mm / 1000, 4), 'x': round(float(fx), 4), 'y': round(float(fy), 4)}
    return im, rec


if __name__ == '__main__':
    if sys.argv[1] == '--ask':
        ask(sys.argv[2])
        sys.exit()
    SAT = sys.argv[1]
    paint()
    im, rec = pack()
    if '--sheet' in sys.argv:      # (to look at, on the meadow's green; nothing else is written)
        s = Image.new('RGB', im.size, (74, 88, 62))
        s.paste(im, (0, 0), im)
        s.save(sys.argv[sys.argv.index('--sheet') + 1])
    im.save(os.path.join(OUT, 'tr_mural.webp'), quality=90, method=6, exact=True, alpha_quality=95)
    with open(os.path.join(OUT, 'tr_mural.json'), 'w', encoding='utf-8', newline='\n') as f:
        f.write('{\n' + ',\n'.join('"%s": %s' % (n, json.dumps(rec[n])) for n in sorted(rec)) + '\n}\n')
    print(im.size, len(rec), os.path.getsize(os.path.join(OUT, 'tr_mural.webp')))
