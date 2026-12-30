#!/usr/bin/env python3
"""The whips of the willow (cd_plants.gd `_willow`; shaders/cd_leaf.gdshader): four hangings side by side, each .40 m wide and 3.2 m long, of five to seven whips with their leaves,
long narrow ones that hang down along the whip, two sides in turn. No card of the material library has them. They end one after the other over the lowest third, so that a hanging has
no hem; a tree that wants a shorter one begins further down in the picture (its own end is the picture's end).

    cd godot/citadel/tools && python3 make_willow.py            -> ../data/art/lf_willow.webp (1024 x 2048, the ground clear)
"""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 256, 2048           # one hanging
PX = W / .40               # picture points a metre
S = 2                      # drawn twice as large and brought down


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def leaf(d, x, y, a, l, w, col, mid, bend):
    """a leaf from its stalk at (x, y), which goes off at `a` (0 straight down), bends towards straight down and ends in a long point"""
    L, R, M = [], [], []
    n = 9
    for i in range(n + 1):
        t = i / n
        b = a * (1 - bend * t)
        x += math.sin(b) * l / n if i else 0
        y += math.cos(b) * l / n if i else 0
        h = w * .5 * math.sin(math.pi * min(1, t * 1.02) ** .72) ** .9 if 0 < i < n else .3
        L.append((x - math.cos(b) * h, y + math.sin(b) * h))
        R.append((x + math.cos(b) * h, y - math.sin(b) * h))
        M.append((x, y))
    d.polygon(L + R[::-1], fill=tuple(int(c) for c in col) + (255,))
    # the half that lies away from the light, and the rib
    d.polygon(M + R[::-1], fill=tuple(int(c * .84) for c in col) + (255,))
    d.line(M[:-1], fill=tuple(int(c) for c in mid) + (255,), width=max(1, int(w * .10)))


def hanging(seed):
    r = random.Random(seed)
    im = Image.new('RGBA', (W * S, H * S), (0, 0, 0, 0))
    p = PX * S
    n = r.choice((5, 6, 6, 7))
    whips = []
    for i in range(n):
        x = (i + .5) / n * .30 - .15 + r.uniform(-.018, .018)
        whips.append((r.random(), .20 + x, 3.2 * r.uniform(.70, .985)))
    # (what hangs behind is darker)
    whips.sort()
    back = 0
    for z, x0, end in whips:
        lay = Image.new('RGBA', im.size, (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        k1, k2, a1, a2 = r.uniform(.7, 1.3), r.uniform(2.2, 3.6), r.uniform(0, 6.3), r.uniform(0, 6.3)
        way = lambda y: x0 + (.012 * math.sin(y * k1 * 2 + a1) + .006 * math.sin(y * k2 * 2 + a2)) * min(1, y * 2 + .3)
        lit = .70 + .30 * z
        # the whip itself: yellow bark, thinner and greener to its end
        P = [(way(q) * p, q * p) for q in np.linspace(0, end - .05, 90)]
        for q in range(89):
            t = q / 89
            d.line([P[q], P[q + 1]], fill=tuple(int(c * lit) for c in mix((146, 128, 62), (150, 158, 78), t)) + (255,), width=max(2, int((.0042 - .0026 * t) * p)))
        y, side, leaves = r.uniform(0, .03), 1, []
        while y < end - .02:
            t = y / end
            l = r.uniform(.085, .125) * (1 - .45 * max(0, t - .82) / .18)
            young = max(0, (t - .72) / .28)
            col = mix(mix((112, 134, 58), (132, 150, 66), r.random()), (166, 178, 88), young * .8)
            if r.random() < .20:                    # its underside: grey
                col = mix(col, (166, 176, 150), .65)
            if r.random() < .035:                   # one that has turned
                col = mix(col, (196, 170, 70), .75)
            leaves.append((y, side, l, tuple(c * lit * r.uniform(.90, 1.08) for c in col)))
            y += r.uniform(.017, .029) * (1 + .5 * (1 - t))
            side = -side if r.random() < .92 else side
        for y, side, l, col in leaves:
            a = side * r.uniform(.30, .72)
            leaf(d, way(y) * p, y * p, a, l * p, r.uniform(.0095, .0135) * p, col, mix(col, (214, 212, 150), .45), r.uniform(.45, .80))
        im.alpha_composite(lay)
    return im.resize((W, H), Image.LANCZOS)


if __name__ == '__main__':
    out = Image.new('RGBA', (W * 4, H), (0, 0, 0, 0))
    for i in range(4):
        out.paste(hanging(17 + i * 5), (i * W, 0))
    # a clear point has the colour of the leaf nearest to it, or every leaf has a dark hem from afar
    a = np.asarray(out).astype(float)
    al = a[..., 3:4] / 255
    near = distance_transform_edt(al[..., 0] < .5, return_distances=False, return_indices=True)
    rgb = np.where(al > .5, a[..., :3], a[near[0], near[1], :3])
    res = Image.fromarray(np.concatenate([np.clip(rgb, 0, 255), a[..., 3:4]], -1).astype('u1'), 'RGBA')
    to = os.path.join(HERE, '..', 'data', 'art', 'lf_willow.webp')
    res.save(to, quality=78, alpha_quality=88, method=6, exact=True)
    print('lf_willow.webp', res.size, os.path.getsize(to) // 1024, 'KB; covered', round(float((al > .4).mean()), 3))
