"""THE SHRUBS' LEAVES (godot/xanadu/xa_bushes.gd): eight clusters of real leaves for the cards that stand off a shrub's lumps, cut and laid together from the
library's own cards (core/materials/library/card.*). To 2026-12-26 they were forty-six ovals drawn by the script on a card a metre and a half wide, each a
hand's length and more: from ten metres off a shrub was a heap of straw.

A picture 1024 wide and 2048 high, eight cells of 512 (a bough is a metre across and one walks past it at three; pressed to BC7 it is as large on the card
as the 256 it had plain, soft from four metres on): the upper four a bough of juniper's scale leaves (the upright shrubs), the lower four the close
small leaves of saltbush, shelf oak and dwarf birch (the round and the low ones). Its colour is a tone about its own mean, with a quarter of the leaves' own
hue left in: the shrub's colour comes from its MultiMesh. The smaller copies are bake_undergrowth_leaves.py's: a bough keeps as much leaf in them.

Rerun:  python godot/tools/bake_scrub_leaves.py [--godot <Godot console exe>]     (it writes godot/xanadu/scrub/leaves.res)
"""
import argparse
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image
from scipy import ndimage

from bake_ground_cells import GODOT_DIR, find_godot
from bake_undergrowth_leaves import copies, lin

LIB = os.path.join(os.path.dirname(GODOT_DIR), 'core', 'materials', 'library')
CELL = 512
MEAN = 0.62       # what a leaf's tone comes to on the whole: room above it for the lightest
HUE = 0.25        # the share of its own hue that stays


def piece(name, col, row, cut=1.0):
    """one of a card's nine: its largest whole (what hangs in from its neighbours goes), its empty margin cut away. cut: how much of its height stays, from
    the top: below that the bare stems are taken out leaf by leaf, along no straight edge"""
    im = Image.open(os.path.join(LIB, name, 'albedo.png')).convert('RGBA')
    w, h = im.size
    a = np.asarray(im.crop((col * w // 3, row * h // 3, (col + 1) * w // 3, (row + 1) * h // 3))).copy()
    lab, n = ndimage.label(ndimage.binary_dilation(a[..., 3] > 40, iterations=2))
    if n > 1:
        a[lab != 1 + int(np.argmax(ndimage.sum(a[..., 3] > 40, lab, range(1, n + 1)))), 3] = 0
    ys, xs = np.nonzero(a[..., 3] > 40)
    a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    if cut < 1.0:
        y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]] / float(a.shape[0])
        rag = ndimage.gaussian_filter(np.random.default_rng(col * 7 + row).standard_normal(a.shape[:2]), a.shape[0] * 0.022)
        side = np.abs(x - 0.5 * a.shape[1] / a.shape[0]) * 0.45      # (rounder: the foot of a clump draws in)
        a[(y + side + 0.07 * rag / rag.std()) > cut, 3] = 0
        lab, n = ndimage.label(a[..., 3] > 40)      # (and the crumbs that leaves go too)
        if n > 1:
            size = ndimage.sum(a[..., 3] > 40, lab, range(1, n + 1))
            a[np.isin(lab, 1 + np.nonzero(size < 0.01 * size.max())[0]), 3] = 0
    return Image.fromarray(a)


def lay(rng, parts, n, size, spread, lean):
    """n of these parts laid over each other round the cell's middle, the outer ones first, each turned as it would grow out from there"""
    out = Image.new('RGBA', (CELL, CELL), (0, 0, 0, 0))
    for i in range(n):
        p = parts[int(rng.integers(len(parts)))]
        s = CELL * size * rng.uniform(0.8, 1.15) / max(p.size)
        p = p.resize((max(1, int(p.width * s)), max(1, int(p.height * s))), Image.LANCZOS)
        if rng.random() < 0.5:
            p = p.transpose(Image.FLIP_LEFT_RIGHT)
        r = spread * CELL * (1.0 - i / n) ** 0.7
        a = rng.uniform(-np.pi, np.pi) if i % 3 else rng.uniform(-1.2, 1.2)
        x, y = r * np.sin(a), -r * np.cos(a)
        p = p.rotate(-np.degrees(np.arctan2(x, max(-y, 0.0) + 0.25 * CELL)) * lean + rng.uniform(-14, 14), expand=True, resample=Image.BICUBIC)
        out.alpha_composite(p, (int(np.clip(CELL / 2 + x - p.width / 2, 0, CELL - p.width)), int(np.clip(CELL / 2 + y - p.height / 2, 0, CELL - p.height))))
    return out


def tone(im):
    a = np.asarray(im).astype(np.float64) / 255.0
    lin = np.where(a[..., :3] <= 0.04045, a[..., :3] / 12.92, ((a[..., :3] + 0.055) / 1.055) ** 2.4)
    al = a[..., 3]
    lum = lin @ np.array([0.2126, 0.7152, 0.0722])
    m = (lum * al).sum() / al.sum()
    t = np.clip(lum / m, 0.0, 1.0 / MEAN) * MEAN
    t = np.where(lin[..., 2] > 1.3 * lin[..., 1], 0.6 * t, t)      # (juniper's blue berries: grey, they were white dots)
    mean = (lin * al[..., None]).sum((0, 1)) / al.sum()
    own = np.clip((lin / np.maximum(lum, 1e-3)[..., None]) / (mean / m), 0.5, 1.8)
    c = np.clip(t[..., None] * (1.0 + HUE * (own - 1.0)), 0.0, 1.0)
    c = np.where(al[..., None] > 0.02, c, MEAN * 0.8)      # (round the leaves a leaf's own middle tone, or their rims go dark in the smaller copies)
    s = np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)
    return (np.concatenate([s, al[..., None]], -1) * 255.0 + 0.5).astype(np.uint8)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--godot')
    ap.add_argument('--png', help='and the picture itself, to look at')
    a = ap.parse_args()
    godot = find_godot(a.godot)
    if godot is None:
        sys.exit('bake_scrub_leaves: no Godot found (pass --godot or set KRATOR_GODOT)')
    rng = np.random.default_rng(20261226)
    fir = [piece('card.juniper', c, r) for r in range(3) for c in range(3)]
    small = [piece('card.saltbush', c, r, 0.92) for c, r in ((0, 0), (2, 0), (1, 1), (2, 2))], [piece('card.shelfoak', c, r, 0.90) for r in range(3) for c in range(3)], \
        [piece('card.dwarfbirch', c, r, 0.90) for r in (1, 2) for c in range(3) if piece_there('card.dwarfbirch', c, r)]
    cells = [lay(rng, fir, 13, 0.52, 0.27, 1.0) for _ in range(4)]
    cells += [lay(rng, small[0], 6, 0.60, 0.20, 0.7), lay(rng, small[1], 6, 0.62, 0.20, 0.7), lay(rng, small[0] + small[1], 7, 0.56, 0.22, 0.7), lay(rng, small[2] + small[1], 8, 0.58, 0.22, 0.7)]
    pic = np.zeros((4 * CELL, 2 * CELL, 4), np.uint8)
    for i, c in enumerate(cells):
        t = tone(c)
        pic[(i // 2) * CELL:(i // 2 + 1) * CELL, (i % 2) * CELL:(i % 2 + 1) * CELL] = t
        print('bake_scrub_leaves: cell %d, %.0f %% leaf' % (i, 100.0 * (t[..., 3] > 127).mean()))
    if a.png:
        Image.fromarray(pic).save(a.png)
    out = os.path.join(GODOT_DIR, 'xanadu', 'scrub', 'leaves.res')
    os.makedirs(os.path.dirname(out), exist_ok=True)
    tmp = tempfile.mkdtemp(prefix='scrub_leaves_')
    raw, res = os.path.join(tmp, 'all.bin'), os.path.join(tmp, 'leaves.res')
    boxes = {str(i): (i % 2 * CELL, i // 2 * CELL, CELL, CELL) for i in range(8)}
    with open(raw, 'wb') as f:
        for p in copies(lin(pic[..., :3]), pic[..., 3] / 255.0, boxes):
            f.write(p.tobytes())
    r = subprocess.run([godot, '--headless', '--path', GODOT_DIR, '--script', 'res://tools/pack_leaf_atlas.gd', '--', '--size=%dx%d' % (2 * CELL, 4 * CELL), '--in=' + raw,
                        '--out=' + res], capture_output=True, text=True)
    if r.returncode != 0 or not os.path.exists(res):
        sys.exit('bake_scrub_leaves: the Godot step failed\n' + r.stdout[-2000:] + r.stderr[-2000:])
    shutil.copyfile(res, out + '.tmp')
    os.replace(out + '.tmp', out)
    shutil.rmtree(tmp, ignore_errors=True)
    print('bake_scrub_leaves: wrote %s, %d KB' % (os.path.relpath(out, GODOT_DIR).replace(os.sep, '/'), os.path.getsize(out) // 1024))


def piece_there(name, col, row):
    im = Image.open(os.path.join(LIB, name, 'albedo.png')).convert('RGBA')
    w, h = im.size
    return im.crop((col * w // 3, row * h // 3, (col + 1) * w // 3, (row + 1) * h // 3)).getchannel('A').getextrema()[1] > 200


if __name__ == '__main__':
    main()
