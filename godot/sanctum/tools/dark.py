#!/usr/bin/env python3
"""HOW MUCH OF A PICTURE IS NOTHING. A black house is allowed to be black; it is not allowed to be a hole. A critic measured this one: in 19 of 109 pictures
thirty in a hundred of the picture had not one channel over 12 of 255, and in those one could not tell a wall from a doorway from a void. So:

  dark.py <picture or folder> …  [--under=12] [--most=0.20] [--hole=0.03] [--all] [--csv] [--before=<csv of an earlier round>]

For each picture: the share of it whose brightest channel lies under `--under`; its largest hole (the largest upright box with nothing in it, specks of light
under 2 pixels aside: its share of the picture, and where it lies, in the measures of a picture 800 wide); and the middle brightness. Lines over `--most`
(share) or `--hole` (largest box) are marked !!. Without `--all` only the marked ones are printed, and a count. `--csv` writes a table, `--before` reads one
and prints what each picture had then beside what it has now. It needs PIL and numpy, and no engine."""
import os, sys
import numpy as np
from PIL import Image

def largest(b):
    """the largest rectangle of True, by the old stack of heights: (area, x0, y0, x1, y1)"""
    h = np.zeros(b.shape[1] + 1, int); top = (0, 0, 0, 0, 0)
    for y in range(b.shape[0]):
        h[:-1] = np.where(b[y], h[:-1] + 1, 0)
        st = []
        for x in range(h.size):
            while st and h[st[-1]] >= h[x]:
                a = h[st.pop()]; x0 = st[-1] + 1 if st else 0
                if a * (x - x0) > top[0]: top = (a * (x - x0), x0, y - a + 1, x, y + 1)
            st.append(x)
    return top

def main():
    arg = [a for a in sys.argv[1:] if not a.startswith('--')]
    opt = dict(a[2:].split('=', 1) if '=' in a else (a[2:], '1') for a in sys.argv[1:] if a.startswith('--'))
    under = float(opt.get('under', 12)); most = float(opt.get('most', 0.20)); hole_ = float(opt.get('hole', 0.03))
    files = []
    for a in arg:
        files += sorted(os.path.join(a, f) for f in os.listdir(a) if f.lower().endswith(('.png', '.jpg'))) if os.path.isdir(a) else [a]
    if not files:
        print(__doc__); return 2
    then = {}
    if 'before' in opt:
        for row in open(opt['before'], encoding='utf-8').read().split('\n')[1:]:
            c = row.split(',')
            if len(c) > 6: then[os.path.splitext(c[0])[0]] = (float(c[1]), float(c[2]), float(c[7]))
    bad = 0
    if 'csv' in opt: print('picture,black,hole,x0,y0,x1,y1,mean')
    for f in files:
        im = np.asarray(Image.open(f).convert('RGB')).astype(float).max(2)
        b = im < under
        # a speck does not break a hole: what is lit must be so over 2 x 2
        lit = ~b
        q = lit.copy(); q[1:, :] &= lit[:-1, :]; q[:, 1:] &= lit[:, :-1]
        # the largest upright box of it, asked of a coarser picture
        k = max(1, im.shape[1] // 200)
        H, W = im.shape[0] // k, im.shape[1] // k
        c = (~q)[:H * k, :W * k].reshape(H, k, W, k).mean((1, 3)) > 0.93
        a = largest(c)
        share = b.mean(); size = a[0] / float(H * W)
        no = share > most or size > hole_
        bad += no
        box = [round(v * k * 800.0 / im.shape[1]) for v in a[1:]]
        nm = os.path.splitext(os.path.basename(f))[0]
        if 'csv' in opt:
            print('%s,%.3f,%.3f,%d,%d,%d,%d,%.1f' % ((nm, share, size) + tuple(box) + (im.mean(),)))
        elif no or 'all' in opt or nm in then:
            print('%s %-42s black %4.1f %%   largest hole %4.1f %% (%d-%d, %d-%d)   mean %.0f%s' % ('!!' if no else '  ', nm[:42], 100 * share, 100 * size, box[0], box[2], box[1], box[3], im.mean(),
                '      before: %.1f %%, %.1f %%, mean %.0f' % (100 * then[nm][0], 100 * then[nm][1], then[nm][2]) if nm in then else ''))
    if 'csv' not in opt:
        print('%d of %d pictures with a hole in them (over %.0f %% of the picture under %g of 255, or one black box over %.0f %% of it)' % (bad, len(files), 100 * most, under, 100 * hole_))
    return 0

if __name__ == '__main__':
    sys.exit(main())
