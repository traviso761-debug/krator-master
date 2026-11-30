"""5.1 edit 42 (2026-11-29): the coldest nights clamped to -89 C on seven of edit 37's crater-floor cells, given back.

test_smodel's "th and tl on every land cell" found 7 land cells (Ricochet Peaks, x 1132-1133 and 1462-1470, y 1542-1558,
4.85-5.98 km) whose coldest night `tl` sat at the raster's floor (-89 C, the airless value) under a cold month of
-17 to -25 C: edit 37 lapsed them from airless ground and left `tl` behind. Each takes the cold-night offset of its
valid land neighbours (the median of tc - tl within 6 px, at least 1 C), so tl = tc - offset. Nothing else changes.
Raster only, no reconcile key. Refuses to run when there is nothing to fix.
"""
import os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P   # noqa: E402


def main():
    D = P.load()
    whas, _ = P.water_levels(D)
    T = {k: P.raster(D, k, 'L').astype(int) - 90 for k in ('tm', 'th', 'tl', 'tw', 'tc')}
    codes = [c['code'] for c in D['climate']['classes']]
    land = ~whas & (P.raster(D, 'c', 'L') != codes.index('O')) & (T['tm'] > -89)
    bad = land & ((T['th'] <= -89) | (T['tl'] <= -89) | (T['th'] < T['tw']) | (T['tl'] > T['tc']))
    if not bad.any():
        sys.exit('nothing to fix')
    ok = land & ~bad
    sh = bad.shape
    for y, x in zip(*np.nonzero(bad)):
        ya, yb, xa, xb = max(0, y - 6), min(sh[0], y + 7), max(0, x - 6), min(sh[1], x + 7)
        m = ok[ya:yb, xa:xb]
        off_c = int(np.median((T['tc'] - T['tl'])[ya:yb, xa:xb][m])) if m.any() else 8
        off_w = int(np.median((T['th'] - T['tw'])[ya:yb, xa:xb][m])) if m.any() else 8
        if T['tl'][y, x] <= -89 or T['tl'][y, x] > T['tc'][y, x]:
            T['tl'][y, x] = T['tc'][y, x] - max(1, off_c)
        if T['th'][y, x] <= -89 or T['th'][y, x] < T['tw'][y, x]:
            T['th'][y, x] = T['tw'][y, x] + max(1, off_w)
        print('fixed', x, y, {k: int(T[k][y, x]) for k in T})
    for k in ('th', 'tl'):
        D[k] = P.b64(Image.fromarray(np.clip(T[k] + 90, 0, 255).astype(np.uint8), 'L'), optimize=True)
    P.save(D)
    print('saved')


if __name__ == '__main__':
    main()
