#!/usr/bin/env python3
"""The approved picture beside the new one: what has moved since somebody last said "good"?

  python3 godot/sanctum/tools/beside.py <approved dir> <new dir>                          # every pair, the most changed first
  python3 godot/sanctum/tools/beside.py <approved dir> <new dir> <out.png> 05,12,22b ...  # these, left approved, right new

Pairs are found by the number before the first underscore of a file's name (tools/views.py names them so). Two numbers a pair: how far
the picture as a whole has moved, in steps of 255 (a lamp, a bounce, an exposure), and the share of it that has moved by more than 12
steps (a thing that is gone, or new). Looking is still the check: the list says where to look first.
"""
import os
import sys
import numpy as np
from PIL import Image


def shots(folder):
    return {f.split('_')[0]: os.path.join(folder, f) for f in sorted(os.listdir(folder)) if f.endswith('.png')}


def small(path):
    return np.asarray(Image.open(path).convert('RGB').resize((320, 180), Image.BOX)).astype(float)


def main():
    args = sys.argv[1:]
    if len(args) < 2:
        sys.exit(__doc__)
    a, b = shots(args[0]), shots(args[1])
    both = sorted(set(a) & set(b))
    print(f'{len(both)} pairs; only approved: {" ".join(sorted(set(a) - set(b))) or "none"}; only new: {" ".join(sorted(set(b) - set(a))) or "none"}')
    if len(args) == 2:
        rows = []
        for n in both:
            p, q = small(a[n]), small(b[n])
            rows.append((abs(q.mean() - p.mean()), (np.abs(q - p).max(axis=2) > 12).mean(), p.mean(), q.mean(), os.path.basename(b[n])[:-4]))
        for r in sorted(rows, key=lambda r: -(r[0] + 40 * r[1])):
            print(f'{r[4]:44s} mean {r[2]:5.1f} -> {r[3]:5.1f}   moved {100 * r[1]:4.1f}%')
        return
    want = [n for w in args[3:] for n in w.split(',') if n in both]
    if not want:
        sys.exit('none of those numbers is in both folders')
    w, h = 960, 540
    sheet = Image.new('RGB', (2 * w + 6, len(want) * (h + 6)))
    for i, n in enumerate(want):
        for j, f in enumerate((a[n], b[n])):
            sheet.paste(Image.open(f).convert('RGB').resize((w, h), Image.LANCZOS), (j * (w + 6), i * (h + 6)))
        print(os.path.basename(b[n])[:-4])
    sheet.save(args[2])


if __name__ == '__main__':
    main()
