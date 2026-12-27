"""PICTURES FOR THE PLANTS WITH A STEM OR A LEAF OF THEIR OWN SHAPE (godot/krator/lplant/lplant_xanadu.gd, FAT: the bottle palm, the desert rose, the dragon fruit,
the prickly pear, the silver fan palm, the tree ferns, the violet plantain and the frills), AND BOUGHS FOR THE BROAD-LEAVED TREES WHOSE LEAVES WERE TOO LARGE (BOUGH
there; TWIGS here). Sheets of leaves and flowers, three cells by three, and two skins that
tile, all laid together from the library's own cards and skins (core/materials/library): it has a strap leaf, a plume, a glossy sprig, a ruffled flower, a fan, a
frond, a banana's paddle, a curled frill and a ribbed cactus, but no bundle of thin hanging blades, no flower with the owner's black rim, no wing of a dragon fruit's
stem and no pad, and its paddles and fronds lie aslant in their cards and in other colours than the owner's.

A cell's foot is its lower edge, as the grower's cards read it (shaders/realistic_tree.gdshader, leaf_flip_v).

Rerun:  python godot/tools/bake_plant_sheets.py [<sheet> ...] [--out <another folder>] [--check]      (without a name, all sixteen)
It writes godot/data/xanadu-trees/tex/*.webp (Git LFS). After it: python godot/tools/lplant_leaf_cuts.py, and the printed means go into lplant_xanadu.gd's MEAN.
"""
import argparse
import io
import os
import sys
import zlib
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from PIL import Image
from scipy import ndimage

from bake_ground_cells import GODOT_DIR
from bake_undergrowth_leaves import card, cut_out, lin, skin, srgb, straight

OUT = os.path.join(GODOT_DIR, 'data', 'xanadu-trees', 'tex')
CELL = 512
CUT = 0.5


def rnd(seed):
    return np.random.Generator(np.random.PCG64(seed))


def over(rgb, al, piece, x, y):
    """a piece (sRGB 0..255 with its alpha) laid over the sheet, its corner at x, y; what falls outside is cut"""
    h, w = piece.shape[:2]
    H, W = al.shape
    x0, y0, x1, y1 = max(0, x), max(0, y), min(W, x + w), min(H, y + h)
    if x1 <= x0 or y1 <= y0:
        return
    p = piece[y0 - y:y1 - y, x0 - x:x1 - x]
    a = p[..., 3] / 255.0
    under = al[y0:y1, x0:x1]
    out = a + under * (1.0 - a)
    c = (lin(p[..., :3]) * a[..., None] + rgb[y0:y1, x0:x1] * (under * (1.0 - a))[..., None]) / np.maximum(out, 1e-6)[..., None]
    rgb[y0:y1, x0:x1] = np.where(out[..., None] > 1e-6, c, rgb[y0:y1, x0:x1])
    al[y0:y1, x0:x1] = out


def whole(name, x, y, neck=0):
    """the whole piece of a card that stands at a point of it (texels): the flowers' card keeps to no grid. neck: where it touches its neighbour over
    fewer than twice so many texels, the two are parted"""
    a = np.asarray(card(name)).copy()
    solid = a[..., 3] > 40
    lab, _ = ndimage.label(ndimage.binary_erosion(solid, iterations=neck) if neck else solid)
    own = lab == lab[y, x]
    if neck:
        own = ndimage.binary_dilation(own, iterations=neck + 2) & solid
    a[~own, 3] = 0
    ys, xs = np.nonzero(a[..., 3] > 40)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1].astype(np.float64)


def boxed(name, x0, y0, x1, y1):
    """what lies in a box of a card, trimmed"""
    a = np.asarray(card(name))[y0:y1, x0:x1].copy()
    ys, xs = np.nonzero(a[..., 3] > 40)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1].astype(np.float64)


def blade_strip():
    """a strap leaf unbent, foot at the bottom, its spiny rims cut away: rows are along it, columns across"""
    # (the middle one of the card's nine stands nearly straight up to its hook: only its straight part is read)
    a = cut_out('strap.pandan', 3, 3, 1, 1).astype(np.float64)
    a = a[int(a.shape[0] * 0.13):]
    solid = a[..., 3] > 128
    ys = np.nonzero(solid.sum(1) >= 6)[0]
    rims = np.array([(np.nonzero(solid[y])[0][0], np.nonzero(solid[y])[0][-1]) for y in ys], float)
    rims = ndimage.gaussian_filter1d(rims, 9, axis=0, mode='nearest')      # (its spines out of its rims)
    x0, x1 = rims[:, 0] + 0.20 * (rims[:, 1] - rims[:, 0]), rims[:, 1] - 0.20 * (rims[:, 1] - rims[:, 0])
    return np.array([np.stack([np.interp(np.linspace(p, q, 24), np.arange(a.shape[1]), a[y, :, k]) for k in range(3)], -1) for y, p, q in zip(ys, x0, x1)])


def bundle(strip, seed, count, droop):
    """thin blades fanning up out of one foot in a cell: each a bent ribbon of the strap, the far ones darker, a dark line of shade where one crosses another"""
    r = rnd(seed)
    big = 2      # (drawn at twice the size and averaged)
    n = CELL * big
    rgb, al = np.zeros((n, n, 3)), np.zeros((n, n))
    order = np.argsort(np.abs(np.linspace(-1, 1, count)) + r.uniform(0, 0.8, count))[::-1]
    fan = np.linspace(-1, 1, count) + r.uniform(-0.16, 0.16, count)
    Y, X = np.mgrid[0:n, 0:n].astype(np.float64)
    X, Y = (X + 0.5) / n, 1.0 - (Y + 0.5) / n
    bent = 0.20 * fan * r.uniform(0.6, 1.4, count) + r.uniform(-0.05, 0.05, count)
    # (no blade runs out of the cell's sides: the whole bundle opens as far as its widest may)
    far = max(np.abs(0.055 * f + (0.30 * f) * t + b * t * t * droop).max() for f, b in zip(fan, bent) for t in (np.linspace(0, 1, 33),))
    open_k = min(1.0, 0.455 / far)
    for rank, k in enumerate(order):
        f = fan[k] * open_k
        tall = r.uniform(0.80, 0.985) * (1.0 - 0.16 * abs(f))
        wide = r.uniform(0.034, 0.048)
        lean, bend, wave = 0.30 * f, bent[k] * open_k, r.uniform(-0.010, 0.010)
        t = np.clip(Y / tall, 0.0, 1.0)
        mid = 0.5 + 0.055 * f + lean * t + bend * t * t * droop + wave * np.sin(t * 7.0 + 3.0 * f)
        slope = (lean + 2.0 * bend * t * droop) / tall
        half = 0.5 * wide * np.clip(t / 0.03, 0.55, 1.0) * np.minimum(1.0, (1.0 - t) / 0.30) ** 0.75
        d = (X - mid) / np.sqrt(1.0 + slope * slope)
        u = d / np.maximum(half, 1e-5)
        cover = np.clip((half - np.abs(d)) * n + 0.5, 0.0, 1.0) * (Y < tall)
        y_at = (1.0 - (0.06 + 0.86 * t)) * (strip.shape[0] - 1)
        x_at = (0.5 + 0.5 * np.clip(u, -1, 1)) * (strip.shape[1] - 1)
        c = np.stack([ndimage.map_coordinates(strip[..., q], [y_at, x_at], order=1, mode='nearest') for q in range(3)], -1)
        c = lin(c)
        # a channel down its middle, a lit rim, its own chance shade, the ones behind darker, and a dry tip here and there
        c *= (0.80 + 0.30 * np.abs(u) ** 1.5)[..., None] * r.uniform(0.82, 1.18) * (0.62 + 0.38 * (rank + 1) / count)
        dry = np.clip((t - r.uniform(0.86, 1.02)) / 0.08, 0.0, 1.0)[..., None]
        c = c * (1.0 - dry) + np.array([0.30, 0.20, 0.09]) * dry
        shade = np.clip((half + 0.007 - np.abs(d - 0.003)) / 0.007, 0.0, 1.0) * (Y < tall) * 0.45
        rgb *= (1.0 - shade * (al > 0.02))[..., None]
        out = cover + al * (1.0 - cover)
        rgb = np.where(out[..., None] > 1e-6, (c * cover[..., None] + rgb * (al * (1.0 - cover))[..., None]) / np.maximum(out, 1e-6)[..., None], rgb)
        al = out
    q = (rgb * al[..., None]).reshape(CELL, big, CELL, big, 3).mean((1, 3))
    a = al.reshape(CELL, big, CELL, big).mean((1, 3))
    return q / np.maximum(a, 1e-4)[..., None], a


def put(rgb, al, cell, piece, wide=0.96, tall=0.985, foot=True, fill=False):
    """a piece fitted into a cell, its foot on the cell's lower edge in the middle, or (foot False) itself in the cell's middle. fill: spread to the
    cell's whole breadth (a long leaf, that the grower lays on a strap of its own breadth)"""
    kx, ky = wide * CELL / piece.shape[1], tall * CELL / piece.shape[0]
    if not fill:
        kx = ky = min(kx, ky)
    p = np.asarray(Image.fromarray(np.clip(piece, 0, 255).astype(np.uint8)).resize((max(1, round(piece.shape[1] * kx)), max(1, round(piece.shape[0] * ky))), Image.LANCZOS)).astype(np.float64)
    h, w = p.shape[:2]
    x0, y0 = (cell % 3) * CELL, (cell // 3) * CELL
    if foot:
        low = p[int(h * 0.96):, :, 3]
        fx = (low * np.arange(w)).sum() / max(low.sum(), 1e-6) if low.any() else w / 2
        x = int(np.clip(round(CELL / 2 - fx), 2, CELL - w - 2)) if w < CELL - 4 else 2
        y = CELL - h
    else:
        x, y = (CELL - w) // 2, (CELL - h) // 2
    sub_c, sub_a = rgb[y0:y0 + CELL, x0:x0 + CELL], al[y0:y0 + CELL, x0:x0 + CELL]
    over(sub_c, sub_a, p, x, y)


def rimmed(p, rim, wide):
    """a flower's outer `wide` (of its own reach) in another colour, running ragged into the petals"""
    solid = ndimage.binary_fill_holes(p[..., 3] > 128)
    d = ndimage.distance_transform_edt(np.pad(solid, 1))[1:-1, 1:-1] / max(p.shape[:2])
    n = sum(ndimage.gaussian_filter(rnd(5 + s).standard_normal(d.shape), s) * s for s in (3, 7, 16))
    k = np.clip(1.15 - d / (wide * np.clip(1.0 + 0.45 * n / n.std(), 0.35, 2.2)), 0, 1)
    k = (k * k * (3 - 2 * k))[..., None]
    light = (lin(p[..., :3]) * (0.2126, 0.7152, 0.0722)).sum(-1)
    want = lin(np.array(rim, float)) * np.clip(light / light[solid].mean(), 0.5, 1.8)[..., None]
    out = p.copy()
    out[..., :3] = srgb(np.clip(lin(p[..., :3]) * (1 - k) + want * k, 0, 1))
    return out


def hued(p, deep, high, throat=1.0, heart=(0.10, 0.16), sunk=0.0):
    """a flower's petals in two colours, by how light its own picture is there. throat: how much of its own dark throat stays; its stamens (light, within
    `heart` of its middle) stay whole. sunk: how much darker its own shade makes the new throat"""
    solid = p[..., 3] > 128
    ys, xs = np.nonzero(solid)
    Y, X = np.mgrid[0:p.shape[0], 0:p.shape[1]]
    far = np.hypot(Y - ys.mean() - 0.04 * p.shape[0], X - xs.mean()) / max(p.shape[:2])
    c = lin(p[..., :3])
    light = c.max(-1)
    lo, hi = np.percentile(light[solid & (far > heart[1])], (3, 97))
    t = np.clip((light - lo) / (hi - lo), 0, 1)
    want = lin(np.array(deep, float)) * (1 - t[..., None]) + lin(np.array(high, float)) * t[..., None]
    want = want * (1.0 - sunk * (1.0 - np.clip(light / lo, 0, 1)))[..., None]
    red = np.clip((c[..., 0] - 1.6 * c[..., 1]) / np.maximum(c[..., 0], 1e-4) / 0.5, 0, 1)      # (the crimson that runs out of the throat)
    own = throat * np.maximum(red * np.clip((0.30 - far) / 0.16, 0, 1), np.clip((0.10 - light) / 0.06, 0, 1))
    own = np.maximum(own, np.clip((heart[1] - far) / (heart[1] - heart[0]), 0, 1) * np.clip((light - 0.22) / 0.10, 0, 1) * np.clip((0.55 - red) / 0.2, 0, 1))
    own = ndimage.gaussian_filter(own, 0.7)[..., None]
    out = p.copy()
    out[..., :3] = srgb(np.clip(c * own + want * (1 - own), 0, 1))
    return out


def filled(rgb, al):
    """round the leaves their own colour, or a smaller copy's rims go dark"""
    c, w = rgb * al[..., None], al.copy()
    out, done = rgb.copy(), al > 0.02
    for s in (2, 4, 8, 16, 32, 64):
        cc = np.stack([ndimage.uniform_filter(c[..., k], 2 * s + 1) for k in range(3)], -1)
        ww = ndimage.uniform_filter(w, 2 * s + 1)
        new = ~done & (ww > 1e-4)
        out[new] = (cc / np.maximum(ww, 1e-6)[..., None])[new]
        done |= new
    out[~done] = (c.sum((0, 1)) / max(w.sum(), 1e-6))
    return out


def sheet_palm():
    """cells 0-5 bundles of thin blades, 6-8 the pink plumes stood upright"""
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    strip = blade_strip()
    for i, (count, droop) in enumerate(((10, 1.0), (12, 0.6), (9, 1.5), (11, 1.2), (13, 0.8), (10, 0.4))):
        c, a = bundle(strip, 40 + i, count, droop)
        y, x = (i // 3) * CELL, (i % 3) * CELL
        rgb[y:y + CELL, x:x + CELL], al[y:y + CELL, x:x + CELL] = c, a
    for i, box in enumerate(((95, 4, 285, 328), (420, 331, 610, 645), (440, 650, 640, 990))):      # (hung from the top in a card of their own, one's tip on the next one's stalk)
        put(rgb, al, 6 + i, boxed('weeper', *box)[::-1])
    return rgb, al


def sheet_rose():
    """cells 0-3 glossy sprigs; flowers from the front: 4 red rimmed black, 5 hot pink on pale, 6 pale rimmed pink, 7 deep red to orange; 8 the dragon fruit's cream bloom"""
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    for i, (col, row) in enumerate(((1, 0), (0, 1), (2, 1), (1, 2))):
        put(rgb, al, i, cut_out('croptree.glossy', 3, 3, col, row).astype(np.float64))
    pink, cream, amber = whole('flower.bloom', 736, 205, 10), whole('flower.bloom', 275, 490), whole('flower.bloom', 750, 800)
    put(rgb, al, 4, rimmed(hued(cream, (0x8c, 0x0c, 0x16), (0xea, 0x34, 0x30)), (0x1a, 0x0a, 0x10), 0.075), foot=False)
    put(rgb, al, 5, pink, foot=False)
    put(rgb, al, 6, rimmed(hued(cream, (0xd0, 0x9c, 0xac), (0xff, 0xf2, 0xf6)), (0xff, 0x2a, 0x6a), 0.065), foot=False)
    put(rgb, al, 7, rimmed(hued(amber, (0x88, 0x0e, 0x1c), (0xd6, 0x34, 0x2c)), (0xff, 0x9a, 0x40), 0.06), foot=False)
    put(rgb, al, 8, hued(amber, (0xc4, 0xbc, 0x74), (0xff, 0xfa, 0xe6), 0.0, sunk=0.72), foot=False)
    return rgb, al


def main_piece(p, near=3):
    """the largest piece of a cut, trimmed: what a neighbour in the card left at its rims goes"""
    lab, _ = ndimage.label(ndimage.binary_dilation(p[..., 3] > 40, iterations=near))
    q = p.copy()
    q[lab != 1 + np.argmax(np.bincount(lab.ravel())[1:]), 3] = 0
    ys, xs = np.nonzero(q[..., 3] > 40)
    return q[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def light_of(c):
    return (c * (0.2126, 0.7152, 0.0722)).sum(-1)


def dry_of(c):
    """0 to 1: how far a texel (linear) of a green leaf has gone to straw or rust: as red as it is green, or redder"""
    return np.clip((c[..., 0] / np.maximum(c[..., 1], 1e-4) - 0.92) / 0.45, 0, 1)


def coloured(p, hexes, keep=1.0, rib=None, dry=None, tip=None, ribs=0.75):
    """a green leaf in other colours, its light and its shade its own. hexes: what it is on the whole; rib: its midrib and veins, which are the yellower and the
    lighter; dry: what is straw or rust in it; tip: [colour, from], what it goes to from so far up"""
    c = lin(p[..., :3])
    solid = p[..., 3] > 128
    l = light_of(c)
    d = ndimage.gaussian_filter(dry_of(c), 1.0)[..., None]
    fresh = solid & (d[..., 0] < 0.3)
    mean = l[fresh if fresh.sum() > 500 else solid].mean()
    want = np.mean([lin(np.array([(h >> 16) & 255, (h >> 8) & 255, h & 255], float)) for h in hexes], 0)
    if tip is not None:
        up = 1.0 - (np.arange(p.shape[0])[:, None] + 0.5) / p.shape[0]
        k = np.clip((up - tip[1]) / (1.0 - tip[1]), 0, 1) ** 1.3
        far = ndimage.gaussian_filter(rnd(7).standard_normal(l.shape), 14)
        k = np.clip(k + 0.16 * far / far.std() * (k > 0.02), 0, 1)[..., None]
        want = want * (1 - k) + lin(np.array([(tip[0] >> 16) & 255, (tip[0] >> 8) & 255, tip[0] & 255], float)) * k
    out = want * (np.clip(l / mean, 0.12, 3.2) ** keep)[..., None]
    if rib is not None:
        r = lin(np.array([(rib >> 16) & 255, (rib >> 8) & 255, rib & 255], float))
        # (a vein is lighter than the leaf beside it)
        v = np.clip((l / np.maximum(ndimage.gaussian_filter(l * solid, 7) / np.maximum(ndimage.gaussian_filter(solid.astype(float), 7), 1e-3), 1e-4) - 1.12) / 0.55, 0, 1)[..., None]
        out = out * (1 - ribs * v) + r * np.clip(l / mean / 1.6, 0.3, 1.5)[..., None] * ribs * v
    if dry is not None:
        r = lin(np.array([(dry >> 16) & 255, (dry >> 8) & 255, dry & 255], float))
        out = out * (1 - d) + r * np.clip(l / mean, 0.25, 1.8)[..., None] * d
    q = p.copy()
    q[..., :3] = srgb(np.clip(out, 0, 1))
    return q


def upright(p, foot, tip):
    """a piece turned so its foot (texels of the piece) stands under its tip, and trimmed"""
    from math import atan2, degrees
    a = p.copy()
    a[..., :3] *= a[..., 3:] / 255.0
    turn = degrees(atan2(tip[0] - foot[0], foot[1] - tip[1]))
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).rotate(turn, Image.BICUBIC, expand=True)
    a = np.asarray(im).astype(np.float64)
    a[..., :3] /= np.maximum(a[..., 3:] / 255.0, 1e-3)
    a = np.clip(a, 0, 255)
    ys, xs = np.nonzero(a[..., 3] > 40)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def feet_of(p):
    """a frond's foot (where its rachis comes out of the card's piece, lowest) and the middle of it"""
    ys, xs = np.nonzero(p[..., 3] > 128)
    low = ys > ys.max() - 6
    return (xs[low].mean(), ys[low].mean()), (xs.mean(), ys.mean())


def sheet_fan():
    """fans of the silver palm on their stalks, silver blue, straw where they have dried: 0-5 stiff wheels, 6-8 old ones whose blades hang"""
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    stiff = [whole('palm.fan', 168, 220), whole('palm.fan', 510, 560), whole('palm.fan', 848, 880)]
    old = [whole('palm.fan', 858, 220), whole('palm.fan', 176, 860), whole('palm.fan', 172, 560)]
    for i, p in enumerate(stiff + [q[:, ::-1] for q in stiff] + old):
        put(rgb, al, i, coloured(p, (0xa4b8b0, 0x96aca6, 0xb0c2ba), 0.80, rib=0xd2dcc8, dry=0xb09a78, ribs=0.45))
    return rgb, al


def bowed(p, far):
    """a frond that leans out to one side on its way up and comes back at its tip, `far` of its breadth"""
    side = int(far * p.shape[1]) + 2
    p = np.pad(p, ((0, 0), (side, side), (0, 0)))       # (its leaflets' tips go out over the picture's side)
    h, w = p.shape[:2]
    y, x = np.mgrid[0:h, 0:w].astype(np.float64)
    m = np.concatenate([p[..., :3] * p[..., 3:] / 255.0, p[..., 3:]], 2)
    x -= far * w * np.sin(np.pi * y / h) - far * w * 0.5
    out = np.stack([ndimage.map_coordinates(m[..., k], [y, x], order=1, mode='constant') for k in range(4)], 2)
    out[..., :3] *= 255.0 / np.maximum(out[..., 3:], 1.0)
    return out


def sheet_fern():
    """fronds of the tree ferns, unbent along their midrib: 0-2 the cloud fern's green, 3-5 the ember palm's orange to amber, 6 and 7 the same two dead and brown"""
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    a = main_piece(straight(1000, 620))
    b = a[:, ::-1]
    c = bowed(a, 0.075)
    looks = [(a, (0x5a9a44, 0x68aa4c), 0x8a9a50, 0x7a6a3a), (b, (0x63a24a, 0x72b254), 0x8a9a50, 0x7a6a3a), (c, (0x528f46, 0x5f9f56), 0x8a9a50, 0x7a6a3a),
        (a, (0xe86a18, 0xf07c1e), 0xb05018, 0x7a4a20), (b, (0xf08a24, 0xf49a30), 0xb05018, 0x7a4a20), (c, (0xd85a14, 0xe87020), 0x9a4214, 0x7a4a20),
        (b, (0x6e5436, 0x7c6040), 0x5a4028, 0x7a6040), (a, (0x74452a, 0x855232), 0x5a3420, 0x7a5030)]
    for i, (p, hexes, rib, dry) in enumerate(looks):
        put(rgb, al, i, coloured(p, hexes, 0.9, rib=rib, dry=dry, ribs=0.6, tip=[(0xffc050, 0.35), (0xffb848, 0.3), (0xffa83c, 0.4)][i - 3] if 3 <= i < 6 else None), fill=True)
    put(rgb, al, 8, coloured(c[:, ::-1], (0x86b85a, 0x94c466), 0.9, rib=0x9aa860, ribs=0.6), fill=True)
    return rgb, al


def sheet_paddle():
    """a banana's paddles on end: 0-3 the traveller's palm's green, 4-7 the plantain's violet, 8 the purple bract of its flower"""
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    a = np.asarray(card('paddle'))
    leaves = []
    for box, foot, tip in (((0, 0, 345, 345), (26, 25), (342, 318)), ((340, 325, 690, 675), (27, 329), (327, 16)), ((680, 0, 1024, 345), (312, 26), (5, 324))):
        x0, y0, x1, y1 = box
        p = a[y0:y1, x0:x1].copy()
        lab, n = ndimage.label(p[..., 3] > 40)
        own = lab == 1 + np.argmax(np.bincount(lab.ravel())[1:])
        p[~ndimage.binary_dilation(own, iterations=2), 3] = 0
        leaves.append(upright(p.astype(np.float64), foot, tip))
    order = [leaves[0], leaves[1], leaves[2], leaves[0][:, ::-1], leaves[1], leaves[2], leaves[0], leaves[1][:, ::-1]]
    for i, p in enumerate(order):
        if i < 4:
            put(rgb, al, i, coloured(p, (0x5a9a3a, 0x6aa844, 0x4a8a34), 0.95, rib=0xb8c060, dry=0x8a6a38, ribs=0.8), fill=True)
        else:
            put(rgb, al, i, coloured(p, (0x6a3a9a, 0x7a48b0, 0x5a2e8a), 0.95, rib=0xd890c8, dry=0x5a3428, ribs=0.8), fill=True)
    # (a bract is broad and cupped: the paddle at six tenths of its length, its own veins lying close)
    b = leaves[1]
    b = np.asarray(Image.fromarray(np.clip(b, 0, 255).astype(np.uint8)).resize((b.shape[1], int(b.shape[0] * 0.60)), Image.LANCZOS)).astype(np.float64)
    put(rgb, al, 8, coloured(b, (0x7a2478, 0x8c2e8a, 0x6a2a8a), 0.7, rib=0xb0508c, dry=0x5a2440, ribs=0.5))
    return rgb, al


def sheet_frill():
    """curled frills on end, 0-3 the barrel's (olive going to red-purple), 4-6 the chasm's (green going to a light green); 7 and 8 star flowers"""
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    cells = [(2, 0), (0, 1), (1, 2), (0, 2), (0, 0), (2, 2), (1, 1)]
    for i, (c, r) in enumerate(cells):
        p = cut_out('frond.frill', 3, 3, c, r).astype(np.float64)
        p = upright(p, *feet_of(p))
        hexes, tip = ((0x7a8a4a, 0x8a9a52, 0x6a7a44), (0xa8508c, 0.30)) if i < 4 else ((0x6aa850, 0x7ab858, 0x5a9a50), (0xc0e070, 0.35))
        put(rgb, al, i, coloured(p, hexes, 0.85, rib=0xc8c088, ribs=0.5, tip=tip), fill=True)
    put(rgb, al, 7, whole('flower.bloom', 736, 205, 10), foot=False)
    put(rgb, al, 8, whole('flower.bloom', 750, 800), foot=False)
    return rgb, al


def sheet_pine():
    """the ribbonpine's sprays: card.pine's, their needles gold green from end to end. (There the needles' tips are tan, and under a strong gold tint the tips of a
    whole crown shone like a line drawn round every spray.) The twigs and the cones are brown as they were. 0-2 the greener, 3-5 gold green, 6-8 gold"""
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    a = np.asarray(card('pine')).astype(np.float64)
    lab, _ = ndimage.label(a[..., 3] > 40)
    # where a spray's twig is cut and where it points, texels of the card; None: one that looks at the eye
    stands = [((43, 358), (290, 119)), None, ((726, 350), (973, 102)), ((51, 669), (290, 427)), ((353, 492), (657, 563)), None, ((43, 1024), (282, 751)), None, ((717, 1004), (973, 751))]
    for i in range(9):
        r, c = i // 3, i % 3
        cell = lab[round(r * 1024 / 3) + 40:round((r + 1) * 1024 / 3) - 40, round(c * 1024 / 3) + 40:round((c + 1) * 1024 / 3) - 40]
        own = lab == 1 + np.argmax(np.bincount(cell.ravel())[1:])
        ys, xs = np.nonzero(own)
        y0, x0 = ys.min(), xs.min()
        p = a[y0:ys.max() + 1, x0:xs.max() + 1].copy()
        p[~ndimage.binary_dilation(own, iterations=2)[y0:ys.max() + 1, x0:xs.max() + 1], 3] = 0
        k = lin(p[..., :3])
        l = light_of(k)
        solid = p[..., 3] > 100
        # what is wood is brown, broad and of a piece; a needle's dry tip is brown and thin, and a few of them side by side are small
        brown = (dry_of(k) > 0.30) & solid
        core, _ = ndimage.label(ndimage.binary_opening(brown, iterations=3))
        big = np.bincount(core.ravel()) > 700
        big[0] = False
        wood = ndimage.binary_dilation(big[core], iterations=6) & (brown | (l < 0.05)) & solid
        w = np.clip(ndimage.gaussian_filter(wood.astype(float), 1.0) * 1.6, 0, 1)[..., None]
        green = solid & ~brown
        mean = l[green].mean()
        want = np.mean([lin(np.array([(h >> 16) & 255, (h >> 8) & 255, h & 255], float)) for h in ((0x7a9438, 0x86a03e), (0x96a03a, 0xa2a63c), (0xb29c3c, 0xbca544))[i // 3]], 0)
        # (its own light and shade, held between a deep one and a clear one: the tips no lighter than the needles they end)
        # (and laid on hard: a needle lit and the next in its shade are what is seen of a spray, or it is a leaf with a toothed edge)
        tone = np.where(brown, 1.05 * np.clip(l / np.maximum(ndimage.uniform_filter(l, 9), 1e-4), 0.45, 1.25) ** 0.85, np.clip(l / mean, 0.22, 1.75) ** 1.55)
        tone = ndimage.gaussian_filter(tone, 0.6)
        # a spray is deep green round its twig, where its needles shade one another, and gold where they stand out in the light: what is left of it from
        # some way off, when a needle is no wider than a pixel. How far out: along the twig, the way from the nearest wood or the spray's middle
        if wood.sum() > 200:
            reach = ndimage.distance_transform_edt(~wood)
        else:
            my, mx = ndimage.center_of_mass(solid)
            yy, xx = np.indices(l.shape)
            reach = np.hypot(yy - my, xx - mx)
        out = np.clip(reach / np.quantile(reach[green], 0.93), 0, 1)[..., None]
        hue = np.array([0.70, 0.90, 0.80]) * (1 - out) + np.array([1.22, 1.10, 1.05]) * out
        needle = want * tone[..., None] * hue * (0.62 + 0.72 * out)
        p[..., :3] = srgb(np.clip(needle * (1 - w) + k * 1.25 * w, 0, 1))
        if stands[i] is not None:
            (fx, fy), (tx, ty) = stands[i]
            p = upright(p, (fx - x0, fy - y0), (tx - x0, ty - y0))
        put(rgb, al, i, p, foot=stands[i] is not None)
    return rgb, al


def looped(a, along, across):
    """a picture that meets itself: its last `along` rows (and `across` columns) faded into what stands before its first"""
    if along:
        k = np.linspace(0, 1, along)[:, None, None]
        a = np.concatenate([a[-along:] * (1 - k) + a[:along] * k, a[along:-along]], 0)
    if across:
        k = np.linspace(0, 1, across)[None, :, None]
        a = np.concatenate([a[:, -across:] * (1 - k) + a[:, :across] * k, a[:, across:-across]], 1)
    return a


def lit(c, hexes, keep):
    """a skin (linear) carried to the mean of some colours, its own variation kept `keep` times"""
    want = np.mean([lin(np.array([(h >> 16) & 255, (h >> 8) & 255, h & 255], float)) for h in hexes], 0)
    l = (c * (0.2126, 0.7152, 0.0722)).sum(-1, keepdims=True)
    own = c / np.maximum(l, 1e-4)
    own = own / own.mean((0, 1))
    return want * (l / l.mean()) ** keep * own ** 0.7


def skin_wing():
    """one wing of a dragon fruit's stem: across the picture from valley over the wing's edge (its middle) to valley, up it two or three scallops. The library's
    ribbed cactus has the areoles on its ribs; the kit's greens, a corky line along the edge"""
    im = skin('skin.cactus', 0.0, 0.0, 1.0, 1.0, 1024)
    x0, x1 = int(1024 * 0.413), int(1024 * 0.539)      # (one rib between its two valleys)
    a = lin(im[..., :3][:, x0:x1])
    a = np.stack([ndimage.zoom(a[..., k], (1.0, 256 / a.shape[1]), order=1) for k in range(3)], -1)
    # its areoles stand every 126 texels: eight of them, and the picture meets itself
    step = 126.0
    rows = np.arange(int(round(8 * step)) + 40)
    a = looped(a[rows % 1024] if rows[-1] < 1024 else a[:1024], 0, 0)
    a = a[: int(round(8 * step))] if a.shape[0] >= int(round(8 * step)) else a
    n = a.shape[0]
    fade = 48
    k = np.linspace(0, 1, fade)[:, None, None]
    a = np.concatenate([a[-fade:] * (1 - k) + a[:fade] * k, a[fade:n - fade]], 0)
    a = looped(a, 0, 24)
    g = lit(a, (0x5a9a50, 0x4a8a44, 0x6aa458), 0.9)
    x = np.abs(np.linspace(-1, 1, g.shape[1]))[None, :, None]
    g *= 0.86 + 0.24 * (1 - x)      # (the valley in its own shade; the wing's thin edge lets light through)
    cork = np.exp(-(x / 0.045) ** 2) * 0.45
    g = g * (1 - cork) + np.array([0.20, 0.13, 0.07]) * cork
    return np.stack([ndimage.zoom(g[..., q], (1024 / g.shape[0], 256 / g.shape[1]), order=1) for q in range(3)], -1)


def skin_pad():
    """a prickly pear's pad: a waxy skin with a tuft of spines at every crossing of a slanting lattice"""
    S = 512
    base = skin('organic.tube.waxy', 0.0, 0.0, 1.0, 1.0, S + 64)
    g = lit(lin(looped(base[..., :3], 64, 64)[:S, :S]), (0x6a9a58, 0x5a8a4c, 0x7aa864), 1.0)
    r = rnd(11)
    n = np.zeros((S, S))
    for s, w in ((70, 1.0), (24, 0.5), (8, 0.25)):
        q = ndimage.gaussian_filter(r.standard_normal((S, S)), s, mode='wrap')
        n += w * q / q.std()
    g *= np.exp(0.10 * n)[..., None]
    im = skin('skin.cactus', 0.0, 0.0, 1.0, 1.0, 1024)
    cx = [int(1024 * u) for u in (0.103, 0.343, 0.603)]
    tufts = []
    for x, y in ((cx[0], 0.149), (cx[0], 0.371), (cx[1], 0.149), (cx[1], 0.371), (cx[2], 0.372), (cx[2], 0.491)):
        y = int(1024 * y)
        t = lin(im[y - 46:y + 46, x - 46:x + 46, :3])
        l = (t * (0.2126, 0.7152, 0.0722)).sum(-1)
        ground = ndimage.gaussian_filter(np.minimum(l, np.percentile(l, 55)), 9)
        R = np.hypot(*np.mgrid[-46:46, -46:46])
        a = np.clip((l - ground * 1.18) / (ground * 0.75), 0, 1) * np.clip((44 - R) / 12, 0, 1)
        tufts.append((t, a))
    # the lattice: four across, four up, every other row half a step over; it meets itself round the picture's rim
    step = S // 4
    for j in range(8):
        for i in range(4):
            t, a = tufts[int(r.integers(len(tufts)))]
            k = r.uniform(0.62, 0.80)
            t2 = np.stack([ndimage.zoom(t[..., q], k, order=1) for q in range(3)], -1)
            a2 = ndimage.zoom(a, k, order=1)
            h, w = a2.shape
            y = int((j + 0.5) * step / 2 + r.integers(-5, 6)) - h // 2
            x = int((i + 0.25 + 0.5 * (j % 2)) * step + r.integers(-6, 7)) - w // 2
            ys, xs = np.arange(y, y + h) % S, np.arange(x, x + w) % S
            at = np.ix_(ys, xs)
            Y, X = np.mgrid[0:h, 0:w]
            pit = np.exp(-(np.hypot(Y - h / 2, X - w / 2) / (0.20 * w)) ** 2)[..., None]
            g[at] = g[at] * (1 - 0.35 * pit)
            g[at] = g[at] * (1 - a2[..., None]) + np.clip(t2 * (1.15, 1.02, 0.78), 0, 1) * a2[..., None]
    return g


# ---- LEAFY BOUGHS ------------------------------------------------------------------------------------------------------------------------------------
# The library's cards are twigs of two to twenty leaves, a hand's breadth or two of a real tree. The grower lays one card over 0.7 to 2.7 m of a crown, and
# over 1.2 to 4.5 m in the middle distance, so the ironwood's single leaves were 0.6 m across near by and a metre from afar, the agate tree's 1.2 and 2 m, a
# white tree's flowers 0.3 and 0.6 m, and the paper maple was hung with winged seeds a metre long: cut paper, not a crown. Here each cell is a bough: a
# branch with leafy plumes to either side, a dozen to sixty of the same twigs on it, those behind in the shade of those in front.
# (Tried and left out, 2026-12-26: the wingnut's, the gum's, the olive's, the lantern tree's and the sage's twigs. Their leaves are narrow or finely cut, or of
# a true size as they are, and by the dozen on a card they ran together into torn sheets from forty metres on. A bough that filled its cell from rim to rim
# was a lily pad there, whatever its leaves.)
TWIGS = {
    # card; feet: where a twig is cut off ('low': its lowest point; 'mid': the lowest in the cell's middle; or a corner a cell); size: a twig's length in cells;
    # plumes: how many, and how likely one more; off: how far they stand off the branch (degrees); step: a twig every so many cells; turn: how far it turns off
    # its plume; kin: the card's cells that may share a bough; deep: how dark the hindmost plume is; clean: the alpha its key ends at; plain: greyed so far, for
    # a species that tints it
    'lobed': dict(card='lobed', feet='low', size=0.150, off=54, step=0.060, turn=44, wood=(0x5a, 0x48, 0x40), kin=((0, 2, 4, 6, 8), (1, 3, 5, 7))),
    'ginkgo': dict(card='ginkgo', feet='low', size=0.150, off=54, step=0.062, turn=44, wood=(0x7a, 0x68, 0x58)),
    'blossom': dict(card='blossom', feet=('tl', 'bl', 'br', 'br', 'bl', 'br'), size=0.165, off=52, step=0.060, turn=42, wood=(0x5a, 0x4a, 0x42), clean=216),
    'maple': dict(card='lobed', feet='low', size=0.150, off=56, step=0.058, turn=46, wood=(0x8a, 0x76, 0x6c), kin=((1, 3, 5, 7),), plain=0.80),
    'oak': dict(card='lobed', feet='low', size=0.150, off=54, step=0.058, turn=44, wood=(0x5a, 0x4a, 0x42), kin=((0, 2, 4, 6, 8),), plain=0.70),
    # (rosettes of long glossy leaves: as fine as the others they melted into sheets of torn paper from forty metres on, so a bough of them has fewer, larger twigs)
    'cloud': dict(card='broadleaf.cloud', feet='low', size=0.330, plumes=(3, 0.60), off=50, step=0.150, turn=44, wood=(0x50, 0x44, 0x36), deep=0.34, kin=((0, 4), (1, 3, 5, 7), (0, 2, 4, 6, 8))),
    'glossy': dict(card='croptree.glossy', feet='mid', size=0.360, plumes=(3, 0.60), off=50, step=0.170, turn=42, wood=(0x4a, 0x3e, 0x2c), deep=0.34),
}
FINE = 2      # (laid at twice the size and drawn together)


def clean_twig(p, cut, spill):
    """a keyed twig without its rim: two texels off its outline, and the key's own colour (magenta) where it shines through"""
    a = p.copy()
    solid = ndimage.binary_erosion(np.pad(a[..., 3] > cut, 2), iterations=2)[2:-2, 2:-2]
    a[..., 3] = np.clip(ndimage.gaussian_filter(solid.astype(float), 0.7) * 1.25, 0, 1) * 255.0
    if spill:
        c = lin(a[..., :3])
        bad = (c[..., 2] > c[..., 1] * 1.05) & (c[..., 0] > c[..., 1] * 1.05) & solid
        if bad.any() and (solid & ~bad).sum() > 50:
            w = (solid & ~bad).astype(float)
            soft = np.stack([ndimage.gaussian_filter(c[..., k] * w, 5) for k in range(3)], -1) / np.maximum(ndimage.gaussian_filter(w, 5), 1e-4)[..., None]
            c[bad] = soft[bad]
            a[..., :3] = srgb(np.clip(c, 0, 1))
    return a


def foot_of(p, way):
    """where a twig is cut off: texels of its piece"""
    ys, xs = np.nonzero(p[..., 3] > 128)
    if way == 'mid':
        w = p.shape[1]
        near = np.abs(xs - 0.5 * w) < 0.09 * w
        ys, xs = ys[near], xs[near]
        way = 'low'
    score = {'low': ys, 'tl': -(xs + ys), 'br': xs + ys, 'bl': ys - xs}[way]
    far = score >= np.sort(score)[-max(8, len(score) // 900)]
    return xs[far].mean(), ys[far].mean()


def twigs_of(t):
    """the card's twigs, each stood up: [piece, its foot], the foot low, the tip high"""
    out = []
    for i in range(9):
        way = t['feet'] if isinstance(t['feet'], str) else (t['feet'][i] if i < len(t['feet']) else None)
        if way is None:
            continue
        p = clean_twig(cut_out(t['card'], 3, 3, i % 3, i // 3).astype(np.float64), t.get('clean', 128), t['card'] not in ('lobed', 'blossom'))
        foot = foot_of(p, way)
        ys, xs = np.nonzero(p[..., 3] > 128)
        far = np.hypot(xs - foot[0], ys - foot[1])
        reach = np.quantile(far, 0.98)
        turn = np.arctan2(xs.mean() - foot[0], foot[1] - ys.mean())      # (0: straight up; clockwise)
        out.append((p, foot, turn, reach))
    return out


def lay(rgb, al, twig, x, y, heading, length, shade, hue, mirror):
    """a twig on the sheet: its foot at x, y, its tip `length` texels off along `heading` (radians off straight up, clockwise)"""
    src, (fx, fy), turn, reach = twig
    k = length / reach
    a = -(heading - (-turn if mirror else turn))
    w, h = src[0].size
    m = -1.0 if mirror else 1.0
    c, s = np.cos(a), np.sin(a)
    # where its corners come to lie, so no more is drawn than the twig needs
    cor = [((px - fx) * m * k, (py - fy) * k) for px, py in ((0, 0), (w, 0), (0, h), (w, h))]
    xs, ys = [c * u + s * v for u, v in cor], [-s * u + c * v for u, v in cor]
    H, W = al.shape
    x0, y0 = max(0, int(x + min(xs)) - 2), max(0, int(y + min(ys)) - 2)
    x1, y1 = min(W, int(x + max(xs)) + 3), min(H, int(y + max(ys)) + 3)
    if x1 <= x0 or y1 <= y0:
        return
    # from the sheet's texel (u, v) of this box back to the twig's
    u0, v0 = x0 + 0.5 - x, y0 + 0.5 - y
    back = (m * c / k, -m * s / k, fx + m * (c * u0 - s * v0) / k, s / k, c / k, fy + (s * u0 + c * v0) / k)
    q = [np.asarray(im.transform((x1 - x0, y1 - y0), Image.AFFINE, back, Image.BILINEAR), np.float64) for im in src]
    a_q = np.clip(q[3], 0, 1)
    if not (a_q > 0.01).any():
        return
    col = np.stack(q[:3], -1) / np.maximum(a_q, 1e-4)[..., None] * shade * hue
    # what lies under it stands in its shade (drawn a quarter as fine)
    small = Image.fromarray(a_q.astype(np.float32)).resize((max(1, (x1 - x0) // 4), max(1, (y1 - y0) // 4)), Image.BOX)
    dark = ndimage.gaussian_filter(np.asarray(small), 0.013 * H / 4)
    dark = np.asarray(Image.fromarray(dark).resize((x1 - x0, y1 - y0), Image.BILINEAR), np.float64)[..., None]
    under_c, under_a = rgb[y0:y1, x0:x1] * (1.0 - 0.55 * dark), al[y0:y1, x0:x1]
    out = a_q + under_a * (1 - a_q)
    rgb[y0:y1, x0:x1] = np.where(out[..., None] > 1e-5, (col * a_q[..., None] + under_c * (under_a * (1 - a_q))[..., None]) / np.maximum(out, 1e-5)[..., None], rgb[y0:y1, x0:x1])
    al[y0:y1, x0:x1] = out


def ready(twig):
    """a twig's light and cover as four planes the picture library turns quickly"""
    p, *rest = twig
    a = p[..., 3:] / 255.0
    q = np.concatenate([lin(p[..., :3]) * a, a], -1).astype(np.float32)
    return ([Image.fromarray(q[..., i]) for i in range(4)], *rest)


def stick(rgb, al, pts, r0, r1, wood):
    """a shoot of wood along points, thinning, its left side in the light"""
    H, W = al.shape
    for i in range(len(pts) - 1):
        (xa, ya), (xb, yb) = pts[i], pts[i + 1]
        ra, rb = (r0 + (r1 - r0) * (i + e) / (len(pts) - 1) for e in (0, 1))
        m = max(ra, rb) + 2
        x0, x1 = int(max(0, min(xa, xb) - m)), int(min(W, max(xa, xb) + m + 1))
        y0, y1 = int(max(0, min(ya, yb) - m)), int(min(H, max(ya, yb) + m + 1))
        if x1 <= x0 or y1 <= y0:
            continue
        Y, X = np.mgrid[y0:y1, x0:x1].astype(np.float64)
        d = np.array([xb - xa, yb - ya])
        l = max(np.hypot(*d), 1e-6)
        t = np.clip(((X - xa) * d[0] + (Y - ya) * d[1]) / l ** 2, 0, 1)
        side = ((X - xa) * d[1] - (Y - ya) * d[0]) / l
        off = np.hypot(X - xa - t * d[0], Y - ya - t * d[1])
        r = ra + (rb - ra) * t
        a = np.clip(r - off + 0.5, 0, 1)
        c = lin(np.array(wood, float)) * np.clip(0.85 - 0.45 * side / np.maximum(r, 0.5) * np.sign(-d[1] if d[1] else 1), 0.35, 1.35)[..., None]
        ua = al[y0:y1, x0:x1]
        out = a + ua * (1 - a)
        rgb[y0:y1, x0:x1] = np.where(out[..., None] > 1e-5, (c * a[..., None] + rgb[y0:y1, x0:x1] * (ua * (1 - a))[..., None]) / np.maximum(out, 1e-5)[..., None], rgb[y0:y1, x0:x1])
        al[y0:y1, x0:x1] = out


def bough(t, twigs, seed):
    """one cell: the bough's foot at the middle of the lower edge. A spray of leafy plumes, five or six and the tip's own, some long and some short, with sky
    between them, one wholly in front of the next (from sixty metres off a leaf is a pixel or two, and it is the plumes one sees: a cell filled from rim to rim
    was a lily pad there). It covers about as much of its cell as the twig it stands in for, so a crown is as thick as it was"""
    N = CELL * FINE
    r = rnd(seed)
    rgb, al = np.zeros((N, N, 3)), np.zeros((N, N))
    size = t['size']
    tall = 0.985 - 0.92 * size                                       # (the twig at the tip still fits)
    bend = (r.random() - 0.5) * 0.22

    def shoot(x, y, h, l, curl, steps=8):
        pts = [(x, y)]
        for j in range(steps):
            a = h + curl * (j + 0.5) / steps
            x, y = x + np.sin(a) * l / steps, y - np.cos(a) * l / steps
            pts.append((x, y))
        return pts

    def along(pts, q):
        at = min(max(q, 0.0), 0.9999) * (len(pts) - 1)
        k = int(at)
        (xa, ya), (xb, yb) = pts[k], pts[k + 1]
        return xa + (xb - xa) * (at - k), ya + (yb - ya) * (at - k), np.arctan2(xb - xa, ya - yb)

    axis = [((0.5 + bend * np.sin(np.pi * q * 0.85)) * N, (1.0 - tall * q) * N) for q in np.linspace(0, 1, 15)]
    # the plumes: (points, thick at the foot, at the tip, where the leaves begin, how near it lies, how large its twigs are)
    ways = [(axis, 0.0080 * N, 0.0026 * N, 0.62, 0.30 + 0.5 * r.random(), 1.0)]
    n = t.get('plumes', (5, 0.45))
    n = n[0] + int(r.random() < n[1])
    near = r.permutation(n) / (n - 1)
    side = 1 if seed % 2 else -1
    for i in range(n):
        q = 0.10 + 0.68 * (i + 0.25 * r.random()) / n
        x, y, up = along(axis, q)
        h = up + side * np.radians(t['off'] * (1.12 - 0.42 * q) + 14 * (r.random() - 0.5))
        l = 0.52 * np.sqrt(max(1.0 - ((q - 0.24) / 0.80) ** 2, 0.06)) * (0.62 + 0.46 * r.random()) * N
        room = (0.5 - 0.72 * size) * N / max(abs(np.sin(h)), 0.25)
        l = max(min(l, room), 0.12 * N)
        pts = shoot(x, y, h, l, -side * (0.15 + 0.35 * r.random()))
        ways.append((pts, 0.0050 * N, 0.0018 * N, 0.24, near[i], 0.88 + 0.26 * r.random()))
        if l > 0.30 * N:
            x2, y2, h2 = along(pts, 0.44 + 0.14 * r.random())
            s2 = side if r.random() < 0.7 else -side
            ways.append((shoot(x2, y2, h2 + s2 * np.radians(36 + 14 * r.random()), l * (0.24 + 0.14 * r.random()), -s2 * 0.3, 5), 0.0032 * N, 0.0014 * N, 0.40, near[i], 0.85))
        side = -side
    seats = []
    for w, (pts, r0, r1, start, z, big) in enumerate(ways):
        stick(rgb, al, pts, r0, r1, t['wood'])
        leg = sum(np.hypot(pts[j + 1][0] - pts[j][0], pts[j + 1][1] - pts[j][1]) for j in range(len(pts) - 1))
        m = max(1, int(round((1 - start) * leg / (t['step'] * N))))
        for j in range(m + 1):
            x, y, h = along(pts, start + (1 - start) * j / m)
            h += 0.0 if j == m else (1 if (j + w) % 2 else -1) * np.radians(t['turn'] * (0.70 + 0.6 * r.random()))
            # (a plume is widest in its middle)
            l = size * N * big * (0.80 + 0.36 * r.random()) * (0.80 + 0.28 * np.sin(np.pi * j / max(m, 1)))
            seats.append((x, y, h + np.radians(16) * (r.random() - 0.5), l, 0.76 * z + 0.24 * r.random()))
    # a twig that would run over the cell's edge turns in, and if that is not enough it is a shorter one
    for i, (x, y, h, l, z) in enumerate(seats):
        for _ in range(24):
            tx, ty = x + np.sin(h) * l, y - np.cos(h) * l
            over_x = max(0.030 * N + 0.20 * l * abs(np.cos(h)) - tx, tx - (0.970 * N - 0.20 * l * abs(np.cos(h))))
            over_y = 0.012 * N - ty
            if over_x <= 0 and over_y <= 0:
                break
            if over_x > 0:
                h += np.radians(5) * (1 if tx < 0.5 * N else -1) * (1 if np.cos(h) > 0 else -1)
            else:
                h += np.radians(5) * (1 if x < 0.5 * N else -1)
            l *= 0.985
        seats[i] = (x, y, h, l, z)
    deep = t.get('deep', 0.22)
    for x, y, h, l, z in sorted(seats, key=lambda q: q[4]):
        warm = r.standard_normal() * 0.035
        hue = np.exp(0.09 * r.standard_normal()) * np.array([1.0 + warm, 1.0, 1.0 - 1.4 * warm])
        lay(rgb, al, twigs[int(r.random() * len(twigs))], x, y, h, l, deep + (1.24 - deep) * np.clip(z, 0, 1) ** 0.80, hue, r.random() < 0.5)
    a = al.reshape(CELL, FINE, CELL, FINE).mean((1, 3))
    c = (rgb * al[..., None]).reshape(CELL, FINE, CELL, FINE, 3).mean((1, 3)) / np.maximum(a, 1e-5)[..., None]
    # (no leaf runs into the next cell)
    edge = np.minimum.outer(np.minimum(np.arange(CELL), np.arange(CELL)[::-1]), np.full(CELL, CELL)).astype(float)
    edge = np.minimum(edge, edge.T)
    low = np.arange(CELL)[:, None] >= CELL - 3
    return c, a * np.where(low, 1.0, np.clip((edge - 1.0) / 2.0, 0, 1))


def sheet_boughs(name):
    t = TWIGS[name]
    twigs = twigs_of(t)
    if t.get('plain'):
        # in one tone, for a species that tints it: its own light and shade, and `plain` of its hue taken out
        for i, (p, *rest) in enumerate(twigs):
            c = lin(p[..., :3])
            solid = p[..., 3] > 128
            l = c @ np.array([0.45, 0.45, 0.10])
            l = (l / l[solid].mean())[..., None]
            c = (c / c[solid].mean(0)) * (1 - t['plain']) + l * t['plain']
            q = p.copy()
            q[..., :3] = srgb(np.clip(c * np.array([0.44, 0.36, 0.30]), 0, 1))
            twigs[i] = (q, *rest)
    twigs = [ready(w) for w in twigs]
    kin = t.get('kin', (tuple(range(len(twigs))),))
    rgb, al = np.zeros((3 * CELL, 3 * CELL, 3)), np.zeros((3 * CELL, 3 * CELL))
    # (as many cells of a kind as the card has of its twigs)
    of = [k for k in kin for _ in k] if len(kin) > 1 and sum(len(k) for k in kin) == 9 else [kin[i % len(kin)] for i in range(9)]
    for i in range(9):
        c, a = bough(t, [twigs[j] for j in of[i]], zlib.crc32(('%s %d' % (name, i)).encode()))
        y, x = (i // 3) * CELL, (i % 3) * CELL
        rgb[y:y + CELL, x:x + CELL], al[y:y + CELL, x:x + CELL] = c, a
    return rgb, al


def webp(rgb, al, quality):
    a = np.clip(srgb(np.clip(rgb, 0, 1)), 0, 255)
    a = np.concatenate([a, al[..., None] * 255.0], -1) if al is not None else a
    b = io.BytesIO()
    Image.fromarray((a + 0.5).astype(np.uint8)).save(b, 'WEBP', quality=quality, method=6, exact=True)
    return b.getvalue()


SHEETS = {'bottlepalm': sheet_palm, 'desertrose': sheet_rose, 'silverfan': sheet_fan, 'treefern': sheet_fern, 'paddle': sheet_paddle, 'frill': sheet_frill,
          'ribbonpine': sheet_pine, **{'bough_' + k: (lambda k=k: sheet_boughs(k)) for k in TWIGS}}
SKINS = {'dragonwing': skin_wing, 'pearpad': skin_pad}


def make(name):
    rgb, al = SHEETS[name]()
    on = al > CUT
    line = '%-14s %4d x %4d, %2.0f %% leaf, mean of what shows (linear) %s' % (name, al.shape[1], al.shape[0], 100 * on.mean(), np.round(rgb[on].mean(0), 4).tolist())
    return name, line, webp(filled(rgb, al), al, 90)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('sheet', nargs='*', choices=[[], *SHEETS, *SKINS], help='only these')
    ap.add_argument('--out', default=OUT)
    ap.add_argument('--check', action='store_true', help='nothing written: the files are what this script makes')
    a = ap.parse_args()
    made = {}
    want = a.sheet or [*SHEETS, *SKINS]
    with ProcessPoolExecutor(max_workers=int(os.environ.get('SHEETS_WORKERS', 2))) as pool:
        for name, line, b in pool.map(make, [n for n in SHEETS if n in want]):
            print(line, flush=True)
            made[name] = b
    for name in [n for n in SKINS if n in want]:
        rgb = SKINS[name]()
        print('%-12s %4d x %4d, mean (linear) %s' % (name, rgb.shape[1], rgb.shape[0], np.round(rgb.mean((0, 1)), 4).tolist()))
        made[name] = webp(rgb, None, 90)
    os.makedirs(a.out, exist_ok=True)
    bad = 0
    for name, b in made.items():
        p = os.path.join(a.out, name + '.webp')
        if a.check:
            same = os.path.exists(p) and open(p, 'rb').read() == b
            bad += not same
            print('%s  %s' % ('PASS' if same else 'FAIL', p))
            continue
        with open(p + '.tmp', 'wb') as f:
            f.write(b)
        os.replace(p + '.tmp', p)
        print('  %s, %d KB' % (p, len(b) // 1024))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
