"""THE UNDERGROWTH'S LEAVES (godot/xanadu/xa_undergrowth.gd): the fronds, tussocks, sprigs and small plants its clusters are made of, cut out of the
library's own cards (core/materials/library/card.*) and laid in one picture, with where each lies in it. To 2026-12-26 the clusters were the web page's: a
mat of ovals for a fern's foot, a smooth sphere for a rock rose, a stone with stripes.

The picture's smaller copies are made here and not by the engine: averaged, a stalk of grass one texel wide fades out of them and a full tuft fills in to a
ball. Each piece's alpha in each copy is raised until as much of it stands over the shader's cut as in the large one.

Rerun:  python godot/tools/bake_undergrowth_leaves.py [--godot <Godot console exe>] [--png <look at it here>]
It writes godot/xanadu/undergrowth/leaves.res (BC7, through godot/tools/pack_leaf_atlas.gd) and leaves.json: a piece's place in the picture (u, v, w, h), its
shape (wide over tall) and where across it its foot is.
"""
import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image
from scipy import ndimage

from bake_ground_cells import GODOT_DIR, find_godot

LIB = os.path.join(os.path.dirname(GODOT_DIR), 'core', 'materials', 'library')
OUT = os.path.join(GODOT_DIR, 'xanadu', 'undergrowth')
WIDE = 2048
CUT = 0.38         # the shader's alpha cut
GAP = 8            # texels between pieces: no neighbour in the first three smaller copies

# name: (card, columns, rows, column, row, longest side in the picture)
PIECES = {
    'bracken': ('fern', 1, 1, 0, 0, 400),
    'dry0': ('grass.dry', 3, 3, 1, 0, 256), 'dry1': ('grass.dry', 3, 3, 0, 1, 256), 'dry2': ('grass.dry', 3, 3, 1, 2, 256),
    'themeda': ('grass.themeda', 1, 1, 0, 0, 440),
    'rank0': ('rankgrass', 3, 3, 1, 0, 240), 'rank1': ('rankgrass', 3, 3, 1, 1, 240), 'rank2': ('rankgrass', 3, 3, 2, 0, 240),
    'sedge0': ('sedge.fen', 4, 2, 0, 0, 256), 'sedge1': ('sedge.fen', 4, 2, 1, 1, 256),
    'stipa0': ('stipa', 3, 3, 1, 0, 240), 'stipa1': ('stipa', 3, 3, 0, 1, 240),
    'heath0': ('heath', 3, 3, 0, 0, 240), 'heath1': ('heath', 3, 3, 2, 0, 240), 'heath2': ('heath', 3, 3, 1, 1, 240),
    'sage0': ('sage', 3, 3, 0, 0, 230), 'sage1': ('sage', 3, 3, 1, 0, 230), 'sage2': ('sage', 3, 3, 1, 1, 230),
    'broom0': ('broom', 3, 3, 1, 0, 230), 'broom1': ('broom', 3, 3, 0, 2, 230), 'broom2': ('broom', 3, 3, 2, 1, 230),
    'lavender': ('flower.bloom.highland', 3, 3, 1, 1, 256), 'lupin': ('flower.bloom.highland', 3, 3, 0, 0, 240),
    'cistus0': ('flower.bloom.highland', 3, 3, 0, 2, 240), 'cistus1': ('flower.bloom.highland', 3, 3, 2, 2, 240),
    'needle0': ('heath.whorl', 3, 3, 0, 0, 220), 'needle1': ('heath.whorl', 3, 3, 1, 1, 220),
    'club0': ('clubmoss.sprig', 3, 3, 1, 1, 230), 'club1': ('clubmoss.sprig', 3, 3, 2, 0, 230), 'club2': ('clubmoss.sprig', 3, 3, 0, 2, 230),
    'moss': ('moss', 1, 1, 0, 0, 380),
    'cobra0': ('pitcher.cobra', 3, 3, 2, 0, 256), 'cobra1': ('pitcher.cobra', 3, 3, 1, 1, 256), 'cobra2': ('pitcher.cobra.b', 3, 3, 0, 1, 256),
    'cobra3': ('pitcher.cobra.b', 3, 3, 1, 1, 256),
    'garden0': ('epiphyte.garden', 3, 3, 0, 0, 256), 'garden1': ('epiphyte.garden', 3, 3, 2, 1, 256), 'garden2': ('epiphyte.garden', 3, 3, 0, 1, 256),
    'garden3': ('epiphyte.garden', 3, 3, 1, 2, 256),
    'lichen0': ('cladonia', 3, 3, 0, 0, 230), 'lichen1': ('cladonia', 3, 3, 1, 1, 230), 'lichen2': ('cladonia', 3, 3, 2, 1, 230),
    'reed0': ('reed', 3, 3, 0, 0, 240), 'reed1': ('reed', 3, 3, 1, 0, 240), 'reed2': ('reed', 3, 3, 2, 1, 240),
    'leaf0': ('ragleaf', 3, 3, 0, 1, 200), 'leaf1': ('ragleaf', 3, 3, 2, 1, 200),
    # Opal Valley's own
    'rush0': ('samphire', 3, 3, 0, 2, 230), 'rush1': ('samphire', 3, 3, 1, 1, 230),
    'cup0': ('mistcup', 3, 3, 0, 0, 230), 'cup1': ('mistcup', 3, 3, 0, 1, 230), 'cup2': ('mistcup', 3, 3, 1, 1, 230),
    'prism0': ('irisfern', 3, 3, 0, 0, 240), 'prism1': ('irisfern', 3, 3, 1, 0, 240), 'prism2': ('irisfern', 3, 3, 1, 2, 240),
    'nacre': ('leaf.photonic', 1, 1, 0, 0, 380),
    'sundew': ('flora.coral', 3, 3, 1, 0, 240), 'trumpet': ('flora.coral', 3, 3, 2, 0, 240), 'lobed': ('flora.coral', 3, 3, 2, 1, 240),
    'spiky': ('flora.coral', 3, 3, 1, 2, 240),
    'bracts': ('beads.bell', 1, 1, 0, 0, 420),
    'plume0': ('crop.plume', 3, 3, 0, 2, 240), 'plume1': ('crop.plume', 3, 3, 1, 0, 240), 'plume2': ('crop.plume', 3, 3, 1, 1, 240),
    'lantern0': ('lobelia.lantern', 3, 3, 1, 0, 240), 'lantern1': ('lobelia.lantern', 3, 3, 2, 2, 240),
    'lily': ('lily.iridescent', 1, 1, 0, 0, 256),
    'star0': ('edelweiss', 3, 3, 2, 0, 230), 'star1': ('edelweiss', 3, 3, 0, 2, 230),
    'crust0': ('lichen', 3, 3, 1, 0, 200), 'crust1': ('lichen', 3, 3, 2, 1, 200),
    # the garden's, God's Hearth's and the high passes'
    'snow0': ('snowball', 3, 3, 1, 0, 256), 'snow1': ('snowball', 3, 3, 0, 1, 256), 'snow2': ('snowball', 3, 3, 2, 1, 256), 'snow3': ('snowball', 3, 3, 1, 2, 256),
    'blade0': ('rosette.crownsilver', 3, 3, 1, 1, 230), 'blade1': ('rosette.crownsilver', 3, 3, 1, 2, 230),
    'strap': ('strap.pandan', 3, 3, 1, 1, 300),
    'ember': ('ember', 1, 1, 0, 0, 300), 'firelily': ('firelily', 3, 3, 1, 1, 240),
    'brim0': ('reed.brimstone', 3, 3, 0, 0, 250), 'brim1': ('reed.brimstone', 3, 3, 1, 1, 250), 'brim2': ('reed.brimstone', 3, 3, 2, 2, 250),
    'bell0': ('flower.bluebell', 3, 3, 1, 0, 250), 'bell1': ('flower.bluebell', 3, 3, 0, 1, 250), 'bell2': ('flower.bluebell', 3, 3, 0, 2, 250),
    'willow0': ('willow.woolly', 3, 3, 0, 0, 230), 'willow1': ('willow.woolly', 3, 3, 1, 0, 230), 'willow2': ('willow.woolly', 3, 3, 1, 1, 230),
    'poppy0': ('flower.bloom.highland', 3, 3, 0, 2, 250), 'sunny': ('flower.bloom.highland', 3, 3, 2, 1, 240), 'lotus': ('lotus.bloom', 3, 3, 1, 1, 230),
    'daisy0': ('cupflower', 3, 3, 1, 0, 150), 'daisy1': ('cupflower', 3, 3, 0, 1, 150),
    'coral0': ('samphire', 3, 3, 0, 0, 240), 'coral1': ('samphire', 3, 3, 1, 1, 240), 'coral2': ('samphire', 3, 3, 0, 2, 240),
}
# what a round body wears (xa_undergrowth.gd turned): a square of a library skin, whole: (set, left, top, right, bottom of the picture in shares, side)
SKINS = {
    'skin.pleat': ('organic.pleat.skin', 0.0, 0.0, 1.0, 1.0, 256), 'skin.wax': ('organic.tube.waxy', 0.0, 0.0, 0.5, 0.5, 192),
    'skin.nacre': ('shell.nacre.b', 0.0, 0.0, 1.0, 1.0, 256), 'skin.violet': ('organic.cap.violet', 0.0, 0.0, 1.0, 1.0, 256),
    'skin.gill': ('organic.fungus.gill', 0.28, 0.45, 0.72, 0.89, 192),
}
# a piece in other colours (sRGB): ('petals', their shade, their light) for what is flower in it, its leaves left; ('foot', ..., 'tip') for the whole of it, foot
# to tip, the picture giving the light and dark. The library has a white poppy and a white daisy; the page grew them sky blue, rose and cyan
PAINT = {
    'poppy0': ('petals', (24, 62, 142), (92, 150, 216)),
    'daisy0': ('petals', (134, 34, 84), (226, 116, 160)), 'daisy1': ('petals', (18, 88, 120), (92, 186, 200)),
    'coral0': ((44, 92, 62), (150, 92, 66), (214, 98, 68)), 'coral1': ((44, 92, 62), (166, 104, 58), (222, 162, 74)),
    'coral2': ((44, 92, 62), (122, 82, 96), (158, 84, 150)),
    'rainbow': ((40, 92, 44), (34, 86, 122), (92, 74, 150), (206, 124, 44)),
}
# the tree fern's frond is drawn bent: its midrib in the card, from the stalk's foot to the tip
RIB = [(115, 1005), (153, 960), (183, 900), (213, 840), (245, 780), (277, 720), (303, 660), (335, 600), (368, 540), (405, 480), (450, 420), (506, 360), (592, 300),
       (700, 252), (780, 238), (850, 236), (900, 245), (950, 275), (985, 320), (996, 348)]
# and the porcelain fern's, in the middle of its card's top row
RIB_PORCELAIN = [(476.7, 332.9), (480.7, 291.0), (481.8, 246.2), (484.0, 207.0), (491.3, 173.5), (501.9, 139.9), (514.8, 109.1), (534.4, 78.3), (556.8, 53.2),
                 (581.9, 33.6), (616.6, 16.8)]


def card(name):
    p = os.path.join(LIB, 'card.' + name, 'albedo.png')
    if os.path.getsize(p) < 2000:
        sys.exit('bake_undergrowth_leaves: %s is a Git LFS pointer: git lfs pull --include="core/materials/library/card.%s/*"' % (p, name))
    return Image.open(p).convert('RGBA')


def cut_out(name, cols, rows, col, row):
    """one piece of a card, its largest whole and what stands within a few texels of it, trimmed"""
    im = card(name)
    w, h = im.size
    a = np.asarray(im.crop((col * w // cols, row * h // rows, (col + 1) * w // cols, (row + 1) * h // rows))).copy()
    if cols > 1:
        near = ndimage.binary_dilation(a[..., 3] > 40, iterations=5)
        lab, n = ndimage.label(near)
        if n > 1:
            size = ndimage.sum(a[..., 3] > 40, lab, range(1, n + 1))
            keep = np.isin(lab, 1 + np.nonzero(size > 0.10 * size.max())[0])      # (a loose head of the plant's own stays; a neighbour's tip goes)
            a[~keep, 3] = 0
    ys, xs = np.nonzero(a[..., 3] > 40)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def straight(tall, wide, name='treefern', rib=RIB, cell=None):
    """a fern's frond unbent along its midrib: `tall` texels from its foot (at the bottom) to its tip. cell: the box of the card it stands alone in"""
    a = np.asarray(card(name)).astype(np.float64)
    if cell is not None:
        a = np.where(np.pad(np.ones((cell[3] - cell[1], cell[2] - cell[0]), bool), ((cell[1], a.shape[0] - cell[3]), (cell[0], a.shape[1] - cell[2])))[..., None], a, 0.0)
    a[..., :3] *= a[..., 3:] / 255.0
    p = np.array(rib, float)
    s = np.r_[0.0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]
    t = np.linspace(0.0, s[-1], 400)
    c = np.stack([ndimage.gaussian_filter1d(np.interp(t, s, p[:, k]), 9, mode='nearest') for k in (0, 1)], -1)
    d = np.gradient(c, axis=0)
    d /= np.hypot(*d.T)[:, None]
    v = np.linspace(len(t) - 1.0, 0.0, tall)      # (the tip on top)
    cx, cy, dx, dy = (np.interp(v, np.arange(len(t)), q) for q in (c[:, 0], c[:, 1], d[:, 0], d[:, 1]))
    u = (np.arange(wide) - 0.5 * (wide - 1)) * (s[-1] / tall)
    X, Y = cx[:, None] - dy[:, None] * u, cy[:, None] + dx[:, None] * u
    out = np.stack([ndimage.map_coordinates(ndimage.gaussian_filter(a[..., k], 0.45 * s[-1] / tall), [Y, X], order=1, cval=0.0) for k in range(4)], -1)
    out[..., :3] /= np.maximum(out[..., 3:] / 255.0, 1e-3)
    out = np.clip(out, 0, 255)
    ys, xs = np.nonzero(out[..., 3] > 40)
    return out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def smaller(a, side):
    """a piece at `side` texels on its longest, its colours weighed by how much leaf there is"""
    h, w = a.shape[:2]
    k = min(1.0, side / float(max(h, w)))
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    return np.asarray(im.resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS)).astype(np.float64)


def lin(c):
    c = c / 255.0
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def srgb(c):
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.maximum(c, 0.0) ** (1 / 2.4) - 0.055) * 255.0


def painted(p, how):
    """a piece in other colours (PAINT)"""
    c, out = p[..., :3] / 255.0, p.copy()
    if how[0] == 'petals':
        # a flower is what is not leaf: red, or pale with hardly any colour of its own; its yellow heart stays
        r, g, b = c[..., 0], c[..., 1], c[..., 2]
        red = np.clip((r - 1.25 * np.maximum(g, b)) / 0.12, 0, 1)
        pale = np.clip((np.minimum(np.minimum(r, g), b) - 0.50) / 0.10, 0, 1) * np.clip((b - 0.62 * r) / 0.10, 0, 1)
        k = ndimage.gaussian_filter(np.maximum(red, pale) * (p[..., 3] > 8), 0.6)[..., None]
        light = 0.25 * r + 0.55 * g + 0.20 * b      # (a red petal's folds are in its green: its red is full all over)
        on = light[(k[..., 0] > 0.6) & (p[..., 3] > 128)]
        lo, hi = np.percentile(on, (4, 96))
        t = np.clip((light - lo) / max(hi - lo, 1e-3), 0, 1)[..., None]
        want = np.array(how[1], float) * (1 - t) + np.array(how[2], float) * t
        out[..., :3] = p[..., :3] * (1 - k) + want * k
        return out
    # the whole of it, from its foot (the lowest row) to its tip
    solid = p[..., 3] > 128
    t = np.clip(np.linspace(1.0, 0.0, p.shape[0]) * 1.06 - 0.03, 0, 1) * (len(how) - 1)
    stops = np.array(how, float)
    row = np.stack([np.interp(t, np.arange(len(how)), stops[:, k]) for k in range(3)], -1)
    l = (lin(p[..., :3]) * (0.2126, 0.7152, 0.0722)).sum(-1)
    k = np.clip((l / max(l[solid].mean(), 1e-4)) ** 0.8, 0.22, 2.0)[..., None]
    out[..., :3] = np.clip(srgb(np.clip(lin(row)[:, None, :] * k, 0, 1)), 0, 255)
    return out


def skin(name, x0, y0, x1, y1, side):
    """a square of a library skin"""
    p = os.path.join(LIB, name, 'albedo.jpg')
    if os.path.getsize(p) < 2000:
        sys.exit('bake_undergrowth_leaves: %s is a Git LFS pointer: git lfs pull --include="core/materials/library/%s/*"' % (p, name))
    im = Image.open(p).convert('RGBA')
    w, h = im.size
    return np.asarray(im.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h))).resize((side, side), Image.LANCZOS)).astype(np.float64)


def lay_out(sizes):
    """shelves, the tallest first: name -> (x, y), and how high the picture comes to (a multiple of 64)"""
    at, x, y, tall = {}, GAP, GAP, 0
    for n in sorted(sizes, key=lambda k: (-sizes[k][1], k)):
        w, h = sizes[n]
        if x + w + GAP > WIDE:
            x, y, tall = GAP, y + tall + GAP, 0
        at[n] = (x, y)
        x, tall = x + w + GAP, max(tall, h)
    return at, -(-(y + tall + GAP) // 64) * 64


def copies(rgb, al, boxes):
    """the picture and its smaller copies, as bytes one after another down to 1 x 1: colour averaged by leaf, and each piece's alpha raised until as much of it
    passes the shader's cut as in the first"""
    out, p, q = [], rgb * al[..., None], al.copy()
    full = {n: (al[y:y + h, x:x + w] > CUT).mean() for n, (x, y, w, h) in boxes.items()}
    level = 0
    H, W = al.shape
    last = {n: 1.0 for n in boxes}
    while True:
        c = p / np.maximum(q, 1e-4)[..., None]
        fill, wt = p.copy(), q.copy()
        for _ in range(4):      # (round the leaves their own colour, or their rims go dark)
            fill = np.stack([ndimage.uniform_filter(fill[..., k], 5) for k in range(3)], -1)
            wt = ndimage.uniform_filter(wt, 5)
            c = np.where((q > 0.02)[..., None], c, np.where((wt > 1e-6)[..., None], fill / np.maximum(wt, 1e-6)[..., None], 0.05))
        a = q.copy()
        if level:
            for n, (x, y, w, h) in boxes.items():
                k = 0.5 ** level
                x0, y0, x1, y1 = int(x * k), int(y * k), int(np.ceil((x + w) * k)), int(np.ceil((y + h) * k))
                part = q[y0:y1, x0:x1]
                if part.size >= 48:
                    lo, hi = 1.0, 6.0
                    for _ in range(18):
                        m = 0.5 * (lo + hi)
                        lo, hi = (m, hi) if (part * m > CUT).mean() < full[n] else (lo, m)
                    last[n] = hi
                a[y0:y1, x0:x1] = np.clip(part * last[n], 0.0, 1.0)
        out.append((np.concatenate([np.clip(srgb(c), 0, 255), a[..., None] * 255.0], -1) + 0.5).astype(np.uint8))
        h, w = q.shape
        if h == 1 and w == 1:
            return out
        nh, nw = max(1, h // 2), max(1, w // 2)
        if h > 1:
            p, q = (p[0:2 * nh:2] + p[1:2 * nh:2]) / 2, (q[0:2 * nh:2] + q[1:2 * nh:2]) / 2
        if w > 1:
            p, q = (p[:, 0:2 * nw:2] + p[:, 1:2 * nw:2]) / 2, (q[:, 0:2 * nw:2] + q[:, 1:2 * nw:2]) / 2
        level += 1


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--godot')
    ap.add_argument('--png')
    a = ap.parse_args()
    godot = find_godot(a.godot)
    if godot is None:
        sys.exit('bake_undergrowth_leaves: no Godot found (pass --godot or set KRATOR_GODOT)')
    parts = {n: smaller(cut_out(*v[:5]), v[5]) for n, v in PIECES.items()}
    parts['frond'] = straight(500, 300)
    parts['rainbow'] = straight(460, 210, 'fern.porcelain', RIB_PORCELAIN, (346, 0, 677, 341))
    parts.update({n: skin(*v) for n, v in SKINS.items()})
    parts.update({n: painted(parts[n], v) for n, v in PAINT.items()})
    at, tall = lay_out({n: (p.shape[1], p.shape[0]) for n, p in parts.items()})
    rgb, al, boxes, note = np.zeros((tall, WIDE, 3)), np.zeros((tall, WIDE)), {}, {}
    for n, p in parts.items():
        (x, y), (h, w) = at[n], p.shape[:2]
        rgb[y:y + h, x:x + w], al[y:y + h, x:x + w] = lin(p[..., :3]), p[..., 3] / 255.0
        boxes[n] = (x, y, w, h)
        foot = p[int(h * 0.95):, :, 3] > 100
        fx = float((foot * np.arange(w)).sum() / max(foot.sum(), 1)) / w if foot.any() else 0.5
        note[n] = [round(x / WIDE, 6), round(y / tall, 6), round(w / WIDE, 6), round(h / tall, 6), round(w / h, 4), round(fx, 3)]
    pics = copies(rgb, al, boxes)
    if a.png:
        Image.fromarray(pics[0]).save(a.png)
        Image.fromarray(pics[3]).save(a.png.replace('.png', '_3.png'))
    os.makedirs(OUT, exist_ok=True)
    tmp = tempfile.mkdtemp(prefix='undergrowth_')
    raw, res = os.path.join(tmp, 'all.bin'), os.path.join(tmp, 'leaves.res')
    with open(raw, 'wb') as f:
        for p in pics:
            f.write(p.tobytes())
    r = subprocess.run([godot, '--headless', '--path', GODOT_DIR, '--script', 'res://tools/pack_leaf_atlas.gd', '--', '--size=%dx%d' % (WIDE, tall), '--in=' + raw, '--out=' + res],
                       capture_output=True, text=True)
    if r.returncode != 0 or not os.path.exists(res):
        sys.exit('bake_undergrowth_leaves: the Godot step failed\n' + r.stdout[-2000:] + r.stderr[-2000:])
    shutil.copyfile(res, os.path.join(OUT, 'leaves.res.tmp'))
    os.replace(os.path.join(OUT, 'leaves.res.tmp'), os.path.join(OUT, 'leaves.res'))
    shutil.rmtree(tmp, ignore_errors=True)
    with open(os.path.join(OUT, 'leaves.json'), 'w', encoding='utf-8', newline='\n') as f:
        f.write('{\n "about": "each piece in leaves.res: u, v, w, h of the picture, its width over its height, where across it its foot is '
                '(godot/tools/bake_undergrowth_leaves.py)",\n "size": [%d, %d],\n "pieces": {\n' % (WIDE, tall))
        f.write(',\n'.join('  "%s": %s' % (n, json.dumps(note[n])) for n in sorted(note)) + '\n }\n}\n')
    print('bake_undergrowth_leaves: %d pieces in %d x %d, %d KB' % (len(note), WIDE, tall, os.path.getsize(os.path.join(OUT, 'leaves.res')) // 1024))


if __name__ == '__main__':
    main()
