#!/usr/bin/env python3
"""The sprays of the plane tree (cd_plants.gd `_plane`; shaders/cd_leaf.gdshader): four twigs, each 1.25 m long, with their leaves: broad, five-pointed, as large as a hand. No card of the
material library has them. The leaves are the maple leaves of `card.lobed` (it has four of them, red and orange, photographed), brought to grey and dyed again: most of them the deep green
of a tree by the water, some yellow at the edge, some already red, as a plane is in the week in which it begins to turn. The four sprays are not alike in this: one is all green, one half red.

    cd godot/citadel/tools && python3 make_plane.py            -> ../data/art/lf_plane.webp (1024 x 1024, the ground clear)
"""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, label

HERE = os.path.dirname(os.path.abspath(__file__))
SET = os.path.join(HERE, '..', '..', '..', 'core', 'materials', 'library', 'card.lobed', 'albedo.png')
N = 512                    # one spray
S = 2                      # drawn twice as large and brought down
GREEN = [(58, 88, 34), (70, 102, 38), (46, 76, 36), (84, 112, 44)]
TURN = [(188, 142, 40), (170, 98, 28), (142, 40, 22), (160, 62, 24)]


def leaves():
    """the four large leaves by themselves, each with its stalk downwards: (grey 0..1, how clear)"""
    im = np.asarray(Image.open(SET).convert('RGBA')).astype(float) / 255
    q = im.shape[0] // 3
    out = []
    for c in (1, 3, 5, 7):
        cell = im[(c // 3) * q:(c // 3 + 1) * q, (c % 3) * q:(c % 3 + 1) * q]
        a = cell[..., 3] > .5
        # what is thicker than a stalk falls into two leaves: the larger one is wanted
        thick = distance_transform_edt(a) > 5
        lab, n = label(thick)
        big = 1 + int(np.argmax([(lab == i + 1).sum() for i in range(n)]))
        near = distance_transform_edt(lab == 0, return_distances=False, return_indices=True)
        mine = a & (lab[near[0], near[1]] == big)
        ys, xs = np.nonzero(mine)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        g = (cell[..., :3] @ np.array([.35, .5, .15]))[y0:y1, x0:x1]
        al = (cell[..., 3] * mine)[y0:y1, x0:x1]
        g = g / max(1e-3, float((g * al).sum() / al.sum()))
        out.append((g, al))
    return out


def dyed(leaf, col, edge, turned, size, ang):
    g, a = leaf
    h, w = a.shape
    rim = np.clip(distance_transform_edt(a > .5) / (.13 * w), 0, 1)[..., None]
    base = np.array(edge, float) * (1 - rim) + np.array(col, float) * rim if turned else np.array(col, float)[None, None] * np.ones((h, w, 1))
    rgb = np.clip(base * (np.clip(g, .35, 1.9) ** 1.15)[..., None], 0, 255)
    im = Image.fromarray(np.concatenate([rgb, a[..., None] * 255], -1).astype('u1'), 'RGBA')
    k = size / w
    im = im.resize((max(2, int(w * k)), max(2, int(h * k))), Image.LANCZOS)
    pad = Image.new('RGBA', (im.width * 2, im.height * 2), (0, 0, 0, 0))      # (turned about where its stalk begins: the middle of its lower edge)
    pad.paste(im, (im.width // 2, 0))
    return pad.rotate(ang, Image.BICUBIC, center=(im.width, im.height))


def spray(seed, share, L):
    r = random.Random(seed)
    P = N * S
    im = Image.new('RGBA', (P, P), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # the twig: up from the foot, a little to and fro, with four or five side twigs
    way = [(P * .5, P * .995)]
    a = r.uniform(-.10, .10)
    for i in range(12):
        a += r.uniform(-.13, .13) - a * .12
        way.append((way[-1][0] + math.sin(a) * P * .062, way[-1][1] - math.cos(a) * P * .062))
    twigs = [(way, 1.0)]
    for i in range(6):
        k = 1 + int(i * 1.55)
        x, y = way[k]
        side = 1 if i % 2 else -1
        b = side * r.uniform(.75, 1.10)
        t = [(x, y)]
        n = r.choice((4, 5, 5)) - (1 if i > 3 else 0)
        for j in range(n):
            b += -side * .10 + r.uniform(-.10, .10)
            t.append((t[-1][0] + math.sin(b) * P * .062, t[-1][1] - math.cos(b) * P * .062))
        twigs.append((t, .55))
    for t, w in twigs:
        for j in range(len(t) - 1):
            q = j / (len(t) - 1)
            d.line([t[j], t[j + 1]], fill=(112, 100, 74, 255), width=max(3, int(P * .0105 * w * (1 - .62 * q))))
    # the leaves: from both sides of every twig, those behind first and darker
    at = []
    for t, w in twigs:
        for j in range(1, len(t)):
            for side in (-1, 1):
                if r.random() < (.52 if w == 1.0 and j < 5 else .86):
                    dx, dy = t[j][0] - t[j - 1][0], t[j][1] - t[j - 1][1]
                    at.append((t[j], math.atan2(dx, -dy) + side * r.uniform(.45, 1.25)))
        dx, dy = t[-1][0] - t[-2][0], t[-1][1] - t[-2][1]
        at.append((t[-1], math.atan2(dx, -dy) + r.uniform(-.2, .2)))
    r.shuffle(at)
    for n, ((x, y), b) in enumerate(at):
        z = n / len(at)
        size = P * r.uniform(.135, .200)
        stalk = P * r.uniform(.018, .040)
        x2, y2 = x + math.sin(b) * stalk, y - math.cos(b) * stalk
        turned = r.random() < share
        col = r.choice(GREEN)
        edge = r.choice(TURN)
        if turned and r.random() < .55:
            col = r.choice(TURN)
        lit = (.62 + .38 * z) * r.uniform(.92, 1.10)
        lf = dyed(r.choice(L), [c * lit for c in col], [c * lit for c in edge], turned, size, -math.degrees(b))
        ImageDraw.Draw(im).line([(x, y), (x2, y2)], fill=(124, 104, 62, 255), width=max(2, int(P * .0036)))
        im.alpha_composite(lf, (int(x2 - lf.width / 2), int(y2 - lf.height / 2))) if 0 <= int(x2 - lf.width / 2) and 0 <= int(y2 - lf.height / 2) and int(x2 + lf.width / 2) < P and int(y2 + lf.height / 2) < P else _over(im, lf, x2, y2)
    return im.resize((N, N), Image.LANCZOS)


def _over(im, lf, x, y):
    """as alpha_composite, where a leaf reaches over the picture's edge"""
    big = Image.new('RGBA', im.size, (0, 0, 0, 0))
    big.paste(lf, (int(x - lf.width / 2), int(y - lf.height / 2)))
    im.alpha_composite(big)


if __name__ == '__main__':
    L = leaves()
    out = Image.new('RGBA', (N * 2, N * 2), (0, 0, 0, 0))
    for i, share in enumerate((.04, .16, .34, .62)):
        out.paste(spray(41 + i * 7, share, L), ((i % 2) * N, (i // 2) * N))
    a = np.asarray(out).astype(float)
    al = a[..., 3:4] / 255
    near = distance_transform_edt(al[..., 0] < .5, return_distances=False, return_indices=True)
    rgb = np.where(al > .5, a[..., :3], a[near[0], near[1], :3])      # (a clear point has the colour of the leaf nearest to it, or every leaf has a dark hem from afar)
    res = Image.fromarray(np.concatenate([np.clip(rgb, 0, 255), a[..., 3:4]], -1).astype('u1'), 'RGBA')
    to = os.path.join(HERE, '..', 'data', 'art', 'lf_plane.webp')
    res.save(to, quality=80, alpha_quality=90, method=6, exact=True)
    print('lf_plane.webp', res.size, os.path.getsize(to) // 1024, 'KB; covered', round(float((al > .4).mean()), 3))
