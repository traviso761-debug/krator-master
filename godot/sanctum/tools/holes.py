#!/usr/bin/env python3
"""Sorts what find_holes.gd kept: python3 godot/sanctum/tools/holes.py <dir> [<sheet.png>] [--backs]

A piece one can look through is a window (big, and it touches nothing thin) or a fault (a sliver, a crack along a joint, a corner nobody closed).
Prints the pieces under 1.2 per cent of a picture, the widest first, and draws them ringed on one sheet, sixteen a page.
--backs: the pictures are of find_holes.gd --backs; every magenta piece of twelve points or more counts, however large."""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw


def pieces(gone):
    """the connected pieces of a mask: [(points, x0, y0, x1, y1)]"""
    h, w = gone.shape
    label = np.zeros((h, w), np.int32)
    runs, parent = [], [0]

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a
    above = []
    for y in range(h):
        row = np.flatnonzero(np.diff(np.concatenate(([0], gone[y].view(np.int8), [0]))))
        now = []
        for x0, x1 in zip(row[::2], row[1::2]):
            me = 0
            for a0, a1, l in above:
                if a0 <= x1 and a1 >= x0:
                    r = find(l)
                    if me == 0:
                        me = r
                    else:
                        parent[r] = me = min(find(me), r)
            if me == 0:
                parent.append(len(parent))
                me = len(parent) - 1
            now.append((x0, x1, me))
            runs.append((y, x0, x1, me))
        above = now
    got = {}
    for y, x0, x1, l in runs:
        r = find(l)
        p = got.setdefault(r, [0, x0, y, x1, y])
        p[0] += int(x1 - x0)
        p[1], p[2], p[3], p[4] = min(p[1], x0), min(p[2], y), max(p[3], x1), max(p[4], y)
    return list(got.values())


def main():
    backs = "--backs" in sys.argv
    args = [a for a in sys.argv[1:] if a != "--backs"]
    d = args[0]
    rows = []
    for f in sorted(os.listdir(d)):
        if not f.endswith(".png") or f.startswith("sheet"):
            continue
        im = Image.open(os.path.join(d, f)).convert("RGBA")
        q = np.asarray(im)
        a = (q[..., 0] > 240) & (q[..., 1] < 12) & (q[..., 2] > 240) if backs else q[..., 3] < 8
        small = [p for p in pieces(a) if (p[0] >= 12 and p[0] >= 1.6 * max(p[3] - p[1], p[4] - p[2] + 1) if backs else 3 <= p[0] < a.size * 0.012)]      # (a back one point thin is the edge two faces share)
        if small:
            rows.append((max(p[0] for p in small), f, small, a.mean(), im))
    rows.sort(key=lambda r: -r[0])
    for _, f, small, share, _im in rows:
        small.sort(key=lambda p: -p[0])
        print("%-34s %5.1f%% %s; %3d %spieces: %s" % (f, share * 100, "backs" if backs else "open", len(small), "" if backs else "small ", "  ".join("%d at (%d,%d) %dx%d" % (p[0], (p[1] + p[3]) // 2, (p[2] + p[4]) // 2, p[3] - p[1], p[4] - p[2] + 1) for p in small[:5])))
    if len(args) > 1 and rows:
        n = min(len(rows), 16)
        w = rows[0][4].width
        s = Image.new("RGB", (4 * w, ((n + 3) // 4) * w), (255, 0, 255))
        g = ImageDraw.Draw(s)
        for i, (_, f, small, _s, im) in enumerate(rows[:n]):
            o = ((i % 4) * w, (i // 4) * w)
            s.paste(im, o, im.getchannel("A").point(lambda v: 255 if v >= 8 else 0))
            for p in small[:12]:
                g.ellipse((o[0] + p[1] - 14, o[1] + p[2] - 14, o[0] + p[3] + 14, o[1] + p[4] + 14), outline=(255, 255, 0), width=2)
            g.text((o[0] + 6, o[1] + 4), f, fill=(255, 255, 255))
        s.save(args[1])


if __name__ == "__main__":
    main()
