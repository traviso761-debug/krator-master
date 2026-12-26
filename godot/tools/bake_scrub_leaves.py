"""THE SHRUBS' LEAVES (godot/xanadu/xa_bushes.gd): eight clusters of real leaves for the cards that stand off a shrub's lumps and two close walls of them for
what is seen between those, cut and laid together from the library's own cards (core/materials/library/card.*). To 2026-12-26 they were forty-six ovals drawn by the script on a card a metre and a half wide, each a
hand's length and more: from ten metres off a shrub was a heap of straw.

A picture 1024 wide and 2560 high, ten cells of 512 (a bough is a metre across and one walks past it at three; pressed to BC7 it is as large on the card
as the 256 it had plain, soft from four metres on): the upper four a bough of juniper's scale leaves (the upright shrubs), the lower four the close
small leaves of saltbush, shelf oak and dwarf birch (the round and the low ones); the last two the walls, juniper's and the small leaves', which repeat
every WALL texels, with a margin about them.

What a texel holds: red the leaves' tone about its own mean (the shrub's colour comes from its MultiMesh), green and blue how the leaf there leans, across
the bough and up it (a half: not at all), alpha the leaf. Every leaf has a lean of its own and a little of a sprig's roundness, and a sprig lies in the
shade of those laid over it: lit all alike, as to 2026-12-26, a bough was a quilted sheet at arm's length and a thicket a mossed boulder. The smaller copies
are bake_undergrowth_leaves.py's: a bough keeps as much leaf in them, and its leaves' leans fade into the bough's own as they become too small to see.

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
from bake_undergrowth_leaves import copies, lin, srgb

LIB = os.path.join(os.path.dirname(GODOT_DIR), 'core', 'materials', 'library')
CELL = 512
WALL = 480
MEAN = 0.55       # what a leaf's tone comes to on the whole: room above it for the lightest
LEAN = 0.55       # how far a leaf leans out of its bough at most (a slope)
ROUND = 0.35      # and the roundness its own lights and darks show, by and large
DOME = 0.50       # how far the leaves at a bough's rim lean outward: flat, it was a board
UNDER = 0.60      # what the light loses under a sprig that lies close over another
LUM = np.array([0.2126, 0.7152, 0.0722])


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


def leaves(im, wide, rng):
    """a sprig as it lies in the cell (straight RGBA): its tone about its own mean and the lean of its leaves, across and up. wide: a leaf's width in texels"""
    a = np.asarray(im).astype(np.float64) / 255.0
    col, al = lin(a[..., :3] * 255.0), a[..., 3]
    lum = np.where(col[..., 2] > 1.15 * col[..., 1], 0.35, 1.0) * (col @ LUM)      # (juniper's blue berries: they were white dots)
    lum /= max((lum * al).sum() / max(al.sum(), 1e-6), 1e-6)
    whole = ndimage.binary_erosion(al > 0.6, iterations=1).astype(np.float64)
    soft = lambda f, s: ndimage.gaussian_filter(f * whole, s) / np.maximum(ndimage.gaussian_filter(whole, s), 1e-3)
    # (a leaf's rim has the leaf's own tone: in the cut-out pictures it is white here and black there)
    near = ndimage.distance_transform_edt(whole < 0.5, return_distances=False, return_indices=True)
    lum = np.where(whole > 0.5, lum, np.clip(lum[near[0], near[1]] if whole.any() else lum, 0.35, 1.15))
    fine, broad = soft(lum, 0.11 * wide), soft(lum, 1.1 * wide)
    high = np.clip(fine / np.maximum(broad, 1e-3), 0.3, 2.0) * (al > 0.02)
    # its roundness: a leaf is light where it bulges to the light of the picture
    dy, dx = np.gradient(ndimage.gaussian_filter(high, 0.10 * wide))
    k = ROUND / max(np.sqrt((dx * dx + dy * dy)[al > 0.5]).mean() if (al > 0.5).any() else 1.0, 1e-6)
    ln = np.stack([-dx, dy], -1) * k
    # leaf by leaf: what the edges in the picture part, about places a leaf apart
    gy, gx = np.gradient(ndimage.gaussian_filter(lum * whole, 0.04 * wide + 0.4))
    steep = np.sqrt(gx * gx + gy * gy)
    steep = np.clip(steep / max(np.percentile(steep[whole > 0.5], 90) if whole.any() else 1.0, 1e-6), 0.0, 1.0)
    calm = ndimage.gaussian_filter(1.0 - steep, 0.14 * wide) + 0.02 * ndimage.gaussian_filter(rng.standard_normal(al.shape), 1.0)
    peak = (ndimage.maximum_filter(calm, int(0.62 * wide) | 1) == calm) & (al > 0.4)
    mark, n = ndimage.label(peak)
    if n:
        lab = ndimage.watershed_ift((230.0 * steep + 20.0 * rng.random(al.shape)).astype(np.uint8), mark.astype(np.int32))
        way, far = rng.uniform(-np.pi, np.pi, n + 1), LEAN * rng.uniform(0.0, 1.0, n + 1) ** 0.6
        own = np.stack([np.cos(way) * far, np.sin(way) * far], -1)[np.clip(lab, 0, n)]
        ln += ndimage.gaussian_filter(own, (0.04 * wide, 0.04 * wide, 0.0))
        lum = lum * ndimage.gaussian_filter((1.0 + 0.22 * np.clip(rng.standard_normal(n + 1), -1.6, 1.6))[np.clip(lab, 0, n)], 0.6)
    much = np.sqrt((ln * ln).sum(-1, keepdims=True))
    return lum, ln / np.maximum(much, 1e-6) * (0.95 * np.tanh(much / 0.95)), al


def lay(rng, parts, n, size, spread, lean):
    """n of these parts (each a picture and its leaves' width in it) laid over each other round the cell's middle, the outer ones first, each turned as it
    would grow out from there; each keeps the light off what it lies on. The cell's tone, leans and leaf, as the picture holds them"""
    tone, tilt, there = np.zeros((CELL, CELL)), np.zeros((CELL, CELL, 2)), np.zeros((CELL, CELL))
    for i in range(n):
        p, wide = parts[int(rng.integers(len(parts)))]
        s = CELL * size * rng.uniform(0.8, 1.15) / max(p.size)
        p = p.resize((max(1, int(p.width * s)), max(1, int(p.height * s))), Image.LANCZOS)
        if rng.random() < 0.5:
            p = p.transpose(Image.FLIP_LEFT_RIGHT)
        r = spread * CELL * (1.0 - i / n) ** 0.7
        a = rng.uniform(-np.pi, np.pi) if i % 3 else rng.uniform(-1.2, 1.2)
        x, y = r * np.sin(a), -r * np.cos(a)
        p = p.rotate(-np.degrees(np.arctan2(x, max(-y, 0.0) + 0.25 * CELL)) * lean + rng.uniform(-14, 14), expand=True, resample=Image.BICUBIC)
        im = Image.new('RGBA', (CELL, CELL), (0, 0, 0, 0))
        im.paste(p, (int(np.clip(CELL / 2 + x - p.width / 2, 0, CELL - p.width)), int(np.clip(CELL / 2 + y - p.height / 2, 0, CELL - p.height))))
        lum, ln, al = leaves(im, wide * s, rng)
        # what lies under it is in its shade, deepest close to it and below
        close = ndimage.shift(ndimage.gaussian_filter(al, 0.020 * CELL), (0.012 * CELL, 0.0), order=1)
        tone *= 1.0 - UNDER * np.clip(1.5 * close, 0.0, 1.0)
        # and its own foot in the others'
        ys = np.nonzero(al.max(1) > 0.4)[0]
        foot = np.clip((ys.max() - np.arange(CELL)) / max(ys.max() - ys.min(), 1), 0.0, 1.0) if len(ys) else np.ones(CELL)
        lum = lum * (0.62 + 0.38 * np.minimum(1.6 * foot, 1.0))[:, None]
        tone = tone * (1.0 - al) + lum * al
        tilt = tilt * (1.0 - al[..., None]) + ln * al[..., None]
        there = there + al * (1.0 - there)
    v, u = 1.0 - 2.0 * (np.indices((CELL, CELL)) + 0.5) / CELL
    tilt += DOME * np.stack([-u, v], -1) * there[..., None]
    m = (tone * there).sum() / there.sum()      # (both are weighed by the leaf there already)
    out = np.concatenate([np.clip(tone / m * MEAN, 0.0, 1.0)[..., None], 0.5 + 0.5 * np.clip(tilt, -1.0, 1.0)], -1)
    return np.where(there[..., None] > 0.02, out / np.maximum(np.where([True, False, False], there[..., None], 1.0), 1e-3), [0.8 * MEAN, 0.5, 0.5]), there


def wall(rng, parts, n, size):
    """a close wall of these parts, which goes on past each side into itself"""
    tone, tilt = np.full((WALL, WALL), 0.12), np.zeros((WALL, WALL, 2))
    ring = lambda f, s: ndimage.gaussian_filter(f, s, mode='wrap')
    for i in range(n):
        p, wide = parts[int(rng.integers(len(parts)))]
        s = CELL * size * rng.uniform(0.8, 1.15) / max(p.size)
        p = p.resize((max(1, int(p.width * s)), max(1, int(p.height * s))), Image.LANCZOS).rotate(rng.uniform(-75, 75), expand=True, resample=Image.BICUBIC)
        if max(p.size) > WALL:
            p = p.crop((0, 0, min(p.width, WALL), min(p.height, WALL)))
        lum, ln, al = leaves(p, wide * s, rng)
        x, y = int(((i * 0.7548777 + 0.5) % 1.0) * WALL), int(((i * 0.5698403 + 0.5) % 1.0) * WALL)
        at = np.ix_((y + np.arange(p.height)) % WALL, (x + np.arange(p.width)) % WALL)
        there = np.zeros((WALL, WALL))
        there[at] = al
        tone *= 1.0 - UNDER * np.clip(1.5 * ndimage.shift(ring(there, 0.020 * CELL), (0.012 * CELL, 0.0), order=1, mode='grid-wrap'), 0.0, 1.0)
        foot = np.clip(1.6 * (1.0 - np.arange(p.height) / p.height), 0.0, 1.0)
        tone[at] = tone[at] * (1.0 - al) + lum * (0.62 + 0.38 * foot)[:, None] * al
        tilt[at] = tilt[at] * (1.0 - al[..., None]) + ln * al[..., None]
    out = np.concatenate([np.clip(tone / tone.mean() * MEAN, 0.0, 1.0)[..., None], 0.5 + 0.5 * np.clip(tilt, -1.0, 1.0)], -1)
    m = (CELL - WALL) // 2
    return np.pad(out, ((m, m), (m, m), (0, 0)), mode='wrap'), np.ones((CELL, CELL))


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--godot')
    ap.add_argument('--png', help='and the picture itself, to look at')
    a = ap.parse_args()
    godot = find_godot(a.godot)
    if godot is None:
        sys.exit('bake_scrub_leaves: no Godot found (pass --godot or set KRATOR_GODOT)')
    rng = np.random.default_rng(20261226)
    fir = [(piece('card.juniper', c, r), 9.0) for r in range(3) for c in range(3)]
    small = [(piece('card.saltbush', c, r, 0.92), 13.0) for c, r in ((0, 0), (2, 0), (1, 1), (2, 2))], \
        [(piece('card.shelfoak', c, r, 0.90), 26.0) for r in range(3) for c in range(3)], \
        [(piece('card.dwarfbirch', c, r, 0.90), 20.0) for r in (1, 2) for c in range(3) if piece_there('card.dwarfbirch', c, r)]
    cells = [lay(rng, fir, 24, 0.36, 0.30, 1.0) for _ in range(4)]      # (a spray a hand and a half long on a bough a metre wide)
    cells += [lay(rng, small[0], 6, 0.60, 0.20, 0.7), lay(rng, small[1], 6, 0.62, 0.20, 0.7), lay(rng, small[0] + small[1], 7, 0.56, 0.22, 0.7), lay(rng, small[2] + small[1], 8, 0.58, 0.22, 0.7)]
    cells += [wall(rng, fir, 72, 0.36), wall(rng, small[0] + small[1] + small[2], 26, 0.60)]
    pic, there = np.zeros((5 * CELL, 2 * CELL, 3)), np.zeros((5 * CELL, 2 * CELL))
    for i, (c, al) in enumerate(cells):
        at = np.s_[(i // 2) * CELL:(i // 2 + 1) * CELL, (i % 2) * CELL:(i % 2 + 1) * CELL]
        pic[at], there[at] = c, al
        t = c[al > 0.5]
        print('bake_scrub_leaves: cell %d, %.0f %% leaf, tone %.2f (%.2f to %.2f), leans %.2f' % (i, 100.0 * (al > 0.5).mean(), t[:, 0].mean(), *np.percentile(t[:, 0], [5, 95]),
            np.sqrt(((2.0 * t[:, 1:] - 1.0) ** 2).sum(-1)).mean()))
    if a.png:
        Image.fromarray((np.concatenate([srgb(pic), 255.0 * there[..., None]], -1) + 0.5).astype(np.uint8)).save(a.png)
    out = os.path.join(GODOT_DIR, 'xanadu', 'scrub', 'leaves.res')
    os.makedirs(os.path.dirname(out), exist_ok=True)
    tmp = tempfile.mkdtemp(prefix='scrub_leaves_')
    raw, res = os.path.join(tmp, 'all.bin'), os.path.join(tmp, 'leaves.res')
    boxes = {str(i): (i % 2 * CELL, i // 2 * CELL, CELL, CELL) for i in range(10)}
    with open(raw, 'wb') as f:
        for p in copies(pic, there, boxes):
            f.write(p.tobytes())
    r = subprocess.run([godot, '--headless', '--path', GODOT_DIR, '--script', 'res://tools/pack_leaf_atlas.gd', '--', '--size=%dx%d' % (2 * CELL, 5 * CELL), '--in=' + raw,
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
