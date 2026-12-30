"""THE VALE'S OWN SILKS (2026-12-26): ikat (the "cloud silk" of the bazaar) and watered stripes, drawn thread by thread; no picture is copied.
   cd tools && python make_silk.py        writes data/art/ab_<hue>/ and rd_<hue>/, for the rooms (cd_mats.gd: ab.*, rd.*)
tools/make_folk.py takes woven() for what the court wears."""
import math
import os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

HUES = {'cloud': ('red', 'gold', 'blue', 'green'), 'reed': ('plum', 'madder', 'sea')}


def linear(x):
    x = np.asarray(x, float)
    return np.where(x <= .04045, x / 12.92, ((x + .055) / 1.055) ** 2.4)


def srgb(x):
    return np.where(x <= .0031308, x * 12.92, 1.055 * np.clip(x, 0, None) ** (1 / 2.4) - .055)


def woven(name, px=512):
    """cloths of the vale's own looms, drawn thread by thread; linear light. `cloud.*`: the warp is tied and dyed before it is woven, and no two threads come to lie
    quite level: that is why everything in it is feathered up and down and clean from side to side. `reed.*`: striped silk, watered with a stone"""
    kind, hue = name.split('.')
    g = np.random.default_rng(sum(map(ord, name)))
    hx = lambda s: linear(np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float) / 255)
    v, u = np.mgrid[0:px, 0:px] / px
    if kind == 'cloud':
        P = {'red': ('7c1a1e', 'd9a23a', 'e6d6b4', '1f2f5e', '1f6a5c'), 'gold': ('c08a26', '6a2348', 'eadcb8', '1f5a62', '8c2a1c'), 'blue': ('1d3f74', 'd8c9a0', 'b0442a', 'd09a34', '10243f'),
             'green': ('1c5648', 'e2d2a8', '96264a', 'd6a236', '16283f')}[hue]
        ground, a, b, c, d = (hx(q) for q in P)
        # threads are tied in small bundles, and a bundle slips as one; then each thread by a hair
        n = px // 4
        slip = np.repeat(g.normal(0, .0085, n), 4) + g.normal(0, .0022, px)
        vv = (v + slip[None, :]) % 1
        im = np.broadcast_to(ground, (px, px, 3)).copy()

        def lay(mask, col):
            m = np.clip(mask, 0, 1)[..., None]
            im[:] = im * (1 - m) + col * m
        soft = lambda q: q * px / 5
        near = lambda q, at, per: (q - at + per / 2) % per - per / 2
        # down the middle, lozenges with toothed edges, one inside another
        for at, up in ((.25, 0.0), (.75, .5)):
            x = np.abs(near(u, at, 1.0))
            y = near(vv, up + .25, 1.0)
            tooth = .012 * np.abs(near(np.abs(y), 0, .062)) / .031
            e = lambda w, h: (1 - x / w - np.abs(y) / h) * min(w, h) - tooth
            for w, h, col in ((.215, .30, b), (.180, .25, d), (.135, .19, a), (.090, .125, ground), (.045, .065, b)):
                lay(soft(e(w, h)), col)
            # and between two of them a tree: a stem, and boughs that go up from it by pairs
            y = near(vv, up + .75, 1.0)
            tall = np.abs(y) < .185
            lay(soft(.010 - x) * tall, a)
            bough = np.abs(near(y - x * 1.15, 0, .074)) - .0135
            lay(soft(-bough) * (x < .150 - .30 * np.abs(y + .04)) * tall * (x > .008), c)
            lay(soft(-(np.abs(near(y - x * 1.15, .037, .074)) - .0075)) * (x < .120 - .30 * np.abs(y + .04)) * tall * (x > .008), b)
        # a ladder of bars where the two rows meet
        for at in (0.0, .5):
            x = np.abs(near(u, at, 1.0))
            lay(soft(.021 - x), d)
            lay(soft(.012 - x) * (np.abs(near(vv, 0, .05)) < .014), a)
        im = gaussian_filter(im, (1.6, .25, 0), mode='wrap')
        # the weft: a fine rib across, and threads that took a little more or less of the dye
        im = im * (1 + .10 * np.sin(v * px * math.pi / 2))[..., None] * (1 + g.normal(0, .07, px))[None, :, None]
    else:
        P = {'plum': ['4a1f58', 'c89a34', '1f6a5a', '4a1f58', 'e2d4b2', '8a2030', '1d3a6a'], 'madder': ['8a2a1c', 'b8662a', '1f3f6e', '7a2420', 'cdb88c', '2a6458', '5a2430'],
             'sea': ['175a66', 'e2d4b2', '1d3a6a', '175a66', 'c8892c', '7a2446', '2f7a6a']}[hue]
        x, im, i = 0, np.zeros((px, px, 3)), 0
        while x < px:
            w = int(g.choice([4, 6, 8, 14, 22, 30], p=[.24, .20, .20, .16, .12, .08]))
            if px - x - w < 6:
                w = px - x
            im[:, x:x + w] = hx(P[(i * 3 + int(g.integers(0, 3))) % len(P)])
            x, i = x + w, i + 1
        im = gaussian_filter(im, (0, .5, 0), mode='wrap')
        q = lambda k: gaussian_filter(np.random.default_rng(k).normal(size=(px, px)), (9, 26), mode='wrap')
        a = q(5)
        a = a / np.abs(a).max()
        water = np.sin((v * 34 + a * 3.2) * 2 * math.pi)
        im = im * (1 + .13 * water)[..., None] * (1 + .06 * np.sin(v * px * math.pi / 1.5))[..., None]
    return np.clip(im, 0, 1)


if __name__ == '__main__':
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
    for kind, short in (('cloud', 'ab'), ('reed', 'rd')):
        for hue in HUES[kind]:
            d = os.path.join(out, '%s_%s' % (short, hue))
            os.makedirs(d, exist_ok=True)
            im = woven(kind + '.' + hue, 1024)
            Image.fromarray((srgb(im) * 255 + .5).astype(np.uint8)).save(os.path.join(d, 'albedo.jpg'), quality=86, subsampling=0)
            # its rib, and how it lies: a little uneven, as silk does that has been sat on
            v, u = np.mgrid[0:512, 0:512] / 512
            h = gaussian_filter(np.random.default_rng(3).normal(size=(512, 512)), (5, 11), mode='wrap')
            h = h / h.std() * .5 + .16 * np.sin(v * 512 * math.pi / 2)
            n = np.stack([np.roll(h, 1, 1) - np.roll(h, -1, 1), np.roll(h, 1, 0) - np.roll(h, -1, 0), np.full_like(h, 3.2)], -1)
            n /= np.linalg.norm(n, axis=-1, keepdims=True)
            Image.fromarray(((n * .5 + .5) * 255 + .5).astype(np.uint8)).save(os.path.join(d, 'normal.jpg'), quality=80)
