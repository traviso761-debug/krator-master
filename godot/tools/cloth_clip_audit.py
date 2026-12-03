#!/usr/bin/env python3
"""Count where a leg shows through a robe in RGB layer audit pictures (godot/tests/character/duel_moves_shots.gd with
DUEL_RGB and DUEL_STEP: the trousers cyan, the top lime).

  python3 godot/tools/cloth_clip_audit.py <stem> [--sheet out.png]

A cyan pixel is a CLIP when the top's lime lies within REACH pixels of it in at least three of the four directions
(left, right, up, down): a patch of leg inside the cloth. A leg that comes out from under a hem has lime on one or two
sides and is not counted. Prints per picture the clip pixels and the share of the leg they are, the worst pictures, and
the total; --sheet writes the worst twelve with the clip pixels marked red.
"""
import glob, os, re, sys
import numpy as np
from PIL import Image

REACH = 70


def near(mask, axis, rev):
    """per pixel: is there a True in `mask` within REACH pixels on one side along `axis`"""
    m = np.flip(mask, axis) if rev else mask
    idx = np.arange(m.shape[axis])
    shape = [1, 1]
    shape[axis] = -1
    pos = np.where(m, idx.reshape(shape), -10 ** 6)
    last = np.maximum.accumulate(pos, axis=axis)            # the last True at or before each pixel
    out = (idx.reshape(shape) - last) <= REACH
    return np.flip(out, axis) if rev else out


def audit(path):
    a = np.asarray(Image.open(path).convert('RGB')).astype(float) / 255.0
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    cyan = (b > 0.62) & (g > 0.50) & (r < 0.30)
    lime = (g > 0.62) & (r < 0.40) & (b < 0.50)
    n = sum(near(lime, ax, rev).astype(int) for ax in (0, 1) for rev in (False, True))
    clip = cyan & (n >= 3)
    return cyan, lime, clip


if __name__ == '__main__':
    stem = sys.argv[1]
    files = sorted(glob.glob(stem + '-*-t*.png'))
    rows = []
    for f in files:
        cyan, lime, clip = audit(f)
        rows.append((int(clip.sum()), int(cyan.sum()), int(lime.sum()), f))
    tot = sum(r[0] for r in rows)
    for c, cy, li, f in rows:
        m = re.search(r'-(\d+)-t(\d+)\.png$', f)
        print('move %s  t %.2f s  clip %6d px  (%4.1f %% of the leg; top %d px)' % (m.group(1), int(m.group(2)) / 1000.0, c, 100.0 * c / max(1, cy), li))
    print('TOTAL clip pixels %d over %d pictures; worst %d' % (tot, len(rows), max([r[0] for r in rows] or [0])))
    if '--sheet' in sys.argv:
        out = sys.argv[sys.argv.index('--sheet') + 1]
        worst = sorted(rows, reverse=True)[:12]
        tiles = []
        for c, cy, li, f in worst:
            im = np.asarray(Image.open(f).convert('RGB')).copy()
            _, _, clip = audit(f)
            im[clip] = (255, 0, 0)
            ys, xs = np.where(clip | _)
            tiles.append(Image.fromarray(im).resize((480, 270)))
        if tiles:
            sheet = Image.new('RGB', (480 * 4, 270 * ((len(tiles) + 3) // 4)))
            for k, t in enumerate(tiles):
                sheet.paste(t, ((k % 4) * 480, (k // 4) * 270))
            sheet.save(out)
