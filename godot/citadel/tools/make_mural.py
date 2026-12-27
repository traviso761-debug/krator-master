#!/usr/bin/env python3
"""THE RIVER ALPH, PAINTED ALONG THE LONG PASSAGE (2026-12-27; godot/citadel/cd_alph.gd puts it up, shaders/cd_alph.gdshader is the ground: sky, hills, meadow, water and rock). Here is
everything that stands on that ground: trees, beasts, houses, people, clouds; each once, on one sheet, and beside the sheet a list of where each is and how large it is in metres.
    cd godot/citadel/tools && python3 make_mural.py [--sheet]          writes ../data/art/tr_mural.webp and ../data/art/tr_mural.json
The hands: mural_pen.py, mural_trees.py, mural_rocks.py, mural_folk.py. Needs numpy and PIL; the beasts are read from kits/fauna/models."""
import json, math, os, sys
from PIL import Image
from mural_pen import Fig, mix, INK, GOLD, SILVER
from mural_trees import *
from mural_rocks import *
from mural_folk import *

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
WIDE = 4096
SIDE = PI / 2                                  # a beast that goes to the right
FIG = {}                                       # name -> (picture, metres from its left edge to its foot's middle, metres from its lower edge to its foot, millimetres a point)


def fig(name, w, h, mm, seed, draw):
    f = Fig(w, h, mm, seed)
    draw(f)
    im, x, y = f.cut()
    FIG[name] = (im, x, -y, mm)


def put(name, im, mm, y=0.0):
    FIG[name] = (im, im.width * mm / 2000.0, y, mm)


def tree(w, l, deep, spread, wander, bark_, light, foliage, a=0.0, thick=.046, ground=(60, 100, 72)):
    def draw(f):
        s, t = limbs(f, 0, .02, UP + a, l, thick, deep, spread, wander)
        bark(f, s, bark_, light)
        foliage(f, t)
        foot(f, 0, .03, .17, ground)
    return draw


def paint():
    G = (60, 100, 72)
    T = 2.3
    # ---------------- trees
    fig('cypress', .7, 1.8, T, 1, lambda f: (cypress(f, 0, 1.70, .33, (36, 84, 66), (92, 146, 104)), foot(f, 0, .03, .10, G)))
    fig('cypress2', .7, 1.6, T, 31, lambda f: (cypress(f, 0, 1.38, .30, (30, 74, 74), (86, 136, 122)), foot(f, 0, .03, .10, G)))

    def wound(f):
        s = limbs(f, .10, .02, UP + .30, .40, .030, 5, .62, .30)
        cypress(f, .03, 1.66, .33, (28, 76, 72), (86, 140, 112))
        blossom(f, 1.3, (236, 196, 198), (198, 60, 70), segs=s)
        foot(f, .06, .03, .18, G)
    fig('wound', 1.7, 1.8, T, 2, wound)
    fig('almond', 2.0, 1.7, T, 3, lambda f: (blossom(f, 1.36, (238, 186, 190), (190, 50, 64), leafy=.10, w=.040, a=UP + .1), foot(f, 0, .03, .16, G)))
    fig('almond2', 2.0, 1.7, T, 14, lambda f: (blossom(f, 1.36, (242, 236, 222), (196, 120, 60), (92, 72, 70), .22, w=.040, a=UP - .12), foot(f, 0, .03, .16, G)))
    fig('peach', 1.6, 1.3, T, 35, lambda f: (blossom(f, 1.0, (206, 84, 104), (240, 196, 90), (92, 64, 60), .30, w=.032, a=UP + .22), foot(f, 0, .03, .14, G)))
    fig('plane', 2.4, 2.0, T, 5, tree(0, .40, 3, .62, .18, (196, 184, 164), (240, 232, 214), lambda f, t: crown(f, t, .098, [(214, 128, 38), (188, 62, 36), (226, 172, 52), (126, 142, 62)], 'hand', (92, 70, 34), 15, .92, None, 4, .58), .05, .062))
    fig('maple', 2.2, 1.9, T, 12, tree(0, .38, 3, .66, .22, (86, 62, 62), (176, 140, 126), lambda f, t: crown(f, t, .086, [(178, 36, 34), (206, 72, 40), (146, 24, 44)], 'hand', (76, 14, 26), 15, .92, None, 4, .58), .10))
    fig('willow', 1.9, 1.7, T, 6, lambda f: willow(f, 1.35, (108, 148, 76), (196, 206, 120)))
    fig('apple', 1.5, 1.3, T, 7, tree(0, .25, 3, .74, .24, (120, 92, 74), (206, 172, 132), lambda f, t: crown(f, t, .068, [(58, 112, 66), (76, 128, 72)], 'leaf', (28, 66, 48), 15, 1.0, ((186, 44, 34), .020, .60), 2, .80), 0, .036))
    fig('incense', 2.0, 1.6, T, 8, tree(0, .38, 3, .82, .18, (150, 96, 62), (230, 178, 120), lambda f, t: crown(f, t, .084, [(206, 168, 66), (226, 196, 110), (180, 150, 70)], 'round', (118, 92, 40), 17, .58, None, 1, .80), -.06))
    fig('azure', 2.0, 1.7, T, 13, tree(0, .37, 3, .74, .24, (96, 80, 92), (190, 176, 186), lambda f, t: crown(f, t, .086, [(48, 92, 140), (70, 128, 150), (110, 100, 156)], 'leaf', (24, 40, 78), 19, .95, None, 2, .78), -.1))
    fig('giant', 2.4, 2.2, 2.6, 9, lambda f: giant(f, 1.95, [(38, 96, 84), (56, 120, 92), (30, 82, 90), (98, 138, 74)], (18, 52, 54)))
    fig('giant2', 2.4, 2.2, 2.6, 19, lambda f: giant(f, 1.85, [(150, 104, 48), (112, 122, 60), (70, 104, 66), (178, 126, 58)], (56, 48, 30), (104, 76, 74)))
    fig('cedar', 1.6, 2.1, T, 10, lambda f: cedar(f, 1.85, (34, 82, 78), (110, 158, 128)))
    fig('cedar2', 1.5, 1.8, T, 40, lambda f: cedar(f, 1.45, (44, 78, 92), (128, 158, 148), -.06, .32, 10))
    fig('cedarb', 1.6, 1.8, T, 11, lambda f: cedar(f, 1.5, (40, 74, 82), (124, 152, 136), .24, .30, 11, (116, 70, 56), .02, .35))
    fig('fern', .7, .36, 1.7, 20, lambda f: fern(f, (44, 104, 70), (150, 180, 96)))
    fig('peony', .5, .42, 1.7, 21, lambda f: bush(f, .33, (52, 100, 66), (140, 170, 90), (190, 44, 60), (226, 178, 60)))
    fig('gentian', .5, .42, 1.7, 22, lambda f: bush(f, .30, (58, 104, 76), (150, 176, 100), (60, 70, 160), (226, 190, 90)))
    fig('narcissus', .5, .42, 1.7, 26, lambda f: bush(f, .27, (74, 116, 72), (166, 184, 104), (238, 226, 190), (222, 140, 40), 7))
    fig('reeds', .6, .62, 1.7, 23, lambda f: reeds(f, .50, (88, 120, 70), (190, 190, 110), (202, 176, 140)))
    fig('lotus', .6, .2, 1.5, 24, lambda f: lotus(f, (70, 124, 92), (222, 120, 150)))
    # ---------------- rock, water, air
    R3 = [(116, 48, 44), (74, 40, 66), (150, 82, 50)]
    fig('spring', 1.3, 1.1, T, 1, spring)
    fig('cliff', 1.5, 2.2, 2.7, 2, lambda f: cliff(f, 1, 1.95))
    fig('burst', 2.1, 1.9, 2.2, 3, lambda f: burst(f, 1.55))
    fig('hang', 1.8, .8, 2.2, 4, lambda f: hanging(f, 1.6, 17, .62, R3))
    fig('hang2', 1.5, .8, 2.2, 44, lambda f: hanging(f, 1.3, 11, .44, [(62, 40, 70), (118, 62, 46), (52, 44, 80)]))
    fig('stand', 1.4, .5, 2.2, 5, lambda f: hanging(f, 1.2, 12, .36, R3, True))
    fig('cloud', 1.4, .34, 1.9, 6, lambda f: cloud(f, 1.3, (236, 206, 196), (150, 92, 112)))
    fig('cloud2', 1.1, .30, 1.9, 46, lambda f: cloud(f, 1.0, (244, 232, 210), (96, 132, 160), 5))
    fig('cloud3', 1.5, .34, 1.9, 47, lambda f: cloud(f, 1.4, (120, 76, 120), (54, 32, 66), 8))
    fig('moon', .6, .6, 1.8, 7, lambda f: moon(f, .19))
    # ---------------- houses
    fig('gate', 1.9, 1.4, 1.8, 8, lambda f: town(f, 1.5, True))
    fig('wall', 1.9, 1.2, 1.8, 9, lambda f: town(f, 1.3, False))
    fig('wall2', 1.9, 1.2, 1.8, 59, lambda f: town(f, 1.1, False))
    fig('kiosk', 1.0, 1.2, 1.6, 10, kiosk)
    fig('dome', 1.3, 1.3, 1.7, 11, pleasure_dome)
    fig('bridge', 1.6, .5, 1.7, 12, lambda f: bridge(f, 1.4))
    fig('tent', 1.0, .5, 1.6, 13, lambda f: tent(f, (142, 36, 40), (150, 40, 44), 1.0, (34, 58, 112)))
    fig('tent2', 1.0, .5, 1.6, 53, lambda f: tent(f, (34, 92, 100), (190, 122, 52), .90, (112, 34, 56)))
    # ---------------- people
    P = 1.25
    fig('damsel', .7, .6, P, 14, damsel)
    fig('gardener', .6, .42, P, 15, gardener)
    fig('lady', .4, .42, P, 16, lady)
    fig('walkers', .6, .42, P, 17, walkers)
    fig('porter', .5, .42, P, 18, porter)
    fig('porter2', .5, .42, P, 58, lambda f: porter(f, (84, 98, 70)))
    fig('players', .7, .42, P, 19, players)
    fig('fisher', .9, .34, P, 20, fisher)
    fig('wailing', .9, .7, 1.35, 21, wailing)
    fig('boat', .8, .44, P, 22, boat)
    fig('boatd', .8, .44, P, 22, lambda f: boat(f, True, True))
    fig('dragonfly', .6, .4, P, 24, lambda f: dragonfly(f, (34, 116, 130), (150, 190, 196)))
    fig('dragonfly2', .6, .4, P, 25, lambda f: dragonfly(f, (168, 52, 44), (232, 190, 150)))
    # ---------------- beasts
    B = 1.35
    horse = lambda c, l, k=.33: beast('horse', 'graze', 0.0 if k is None else k, l, B, c, own=.12)
    put('grazing', beast('horse', 'graze', .5, .46, B, (206, 188, 160), yaw=-SIDE), B)
    put('grazing2', beast('horse', 'graze', .2, .44, B, (142, 84, 60)), B)
    ride = beast('horse', None, 0, .46, B, (150, 86, 58))
    put('rider', on(ride, B, lambda f, w, h: rider(f, w, h, (44, 84, 130), 'turban', (232, 220, 196), (176, 52, 46), GOLD)), B)
    ride = beast('horse', None, 0, .46, B, (74, 66, 76))
    put('rider2', on(ride, B, lambda f, w, h: rider(f, w, h, (196, 92, 52), 'felt', (60, 50, 66), (52, 104, 104), GOLD, (176, 50, 44)), 2, .42), B)
    ride = beast('horse', None, 0, .46, B, (46, 42, 58), dark=.45)
    put('riderd', on(ride, B, lambda f, w, h: rider(f, w, h, (40, 36, 54), 'felt', (30, 28, 40), (34, 28, 44), SILVER, (38, 30, 46), True), 3, .42), B)
    put('riderd2', on(ride, B, lambda f, w, h: rider(f, w, h, (52, 34, 46), 'turban', (44, 40, 56), (28, 32, 48), SILVER, None, True), 4, .30), B)
    put('yak', beast('yak', 'walk', .3, .46, B, (72, 58, 66)), B)
    m = beast('draught-millipede', 'walk', .1, 1.15, B, (122, 64, 46))
    put('caravan', on(m, B, lambda f, w, h: bales(f, w, h, 6), 5), B)
    e = beast('elephant-bug', 'walk', .2, .64, B, (62, 92, 98))
    put('howdah', on(e, B, lambda f, w, h: howdah(f, w, h, (170, 46, 48), GOLD), 6, .34), B)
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
    x = y = row = 0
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
        rec[n] = {'uv': [round(v, 6) for v in (X / WIDE, Y / high, p.width / WIDE, p.height / high)], 'w': round(p.width * mm / 1000, 4), 'h': round(p.height * mm / 1000, 4), 'x': round(fx, 4), 'y': round(fy, 4)}
    return im, rec


if __name__ == '__main__':
    paint()
    im, rec = pack()
    im.save(os.path.join(OUT, 'tr_mural.webp'), quality=91, method=6, exact=True, alpha_quality=96)
    with open(os.path.join(OUT, 'tr_mural.json'), 'w', encoding='utf-8', newline='\n') as f:
        f.write('{\n' + ',\n'.join('"%s": %s' % (n, json.dumps(rec[n])) for n in sorted(rec)) + '\n}\n')
    print(im.size, len(rec), os.path.getsize(os.path.join(OUT, 'tr_mural.webp')))
    if '--sheet' in sys.argv:
        s = Image.new('RGB', im.size, (150, 160, 134))
        s.paste(im, (0, 0), im)
        s.save(sys.argv[sys.argv.index('--sheet') + 1])
