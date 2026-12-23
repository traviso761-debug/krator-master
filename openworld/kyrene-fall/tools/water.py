"""What water reaches the wreck, from scale model 5.1: rain less Turc's yearly evaporation, routed downhill (D8, pits filled).

    python3 openworld/kyrene-fall/tools/water.py
2 km cells: a sum over the wall, not a stream survey. Reads the scale model, never writes it.
"""
import base64, heapq, io, os, sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, '..', '..', '..', 'tools', 'scale-model')]
import strewn                                     # noqa: E402
from smodel import page                           # noqa: E402

HULL_KM2 = 6.4 * 5.0                              # the wreck in plan


def grid(D, k):
    a = np.asarray(Image.open(io.BytesIO(base64.b64decode(D[k].split(',', 1)[-1])))).astype(float)
    return a if a.ndim == 2 else a[..., 0]


def runoff(P, T):
    """mm a year: P less Turc's actual evaporation; below freezing his L is held at its 0 degree value"""
    T = np.maximum(T, 0)
    L = 300 + 25 * T + 0.05 * T ** 3
    return np.where(P / L < 0.316, 0, np.maximum(0, P - P / np.sqrt(0.9 + (P / L) ** 2)))


def main():
    D = page.load()
    E, _ = page.heights(D)
    x0, x1, y0, y1 = 1600, 1821, 960, 1330
    e = E[y0:y1, x0:x1].astype(float)
    P, T = grid(D, 'p')[y0:y1, x0:x1] / 255 * 4000, grid(D, 'tm')[y0:y1, x0:x1] - 90
    q = runoff(P, T) * 4e6 / 1000                 # m3 a year a cell
    n, m = e.shape
    to, seen, order, heap = {}, np.zeros((n, m), bool), [], []
    for i in range(n):
        for j in range(m):
            if i in (0, n - 1) or j in (0, m - 1) or (e[i, j] < 245):
                heapq.heappush(heap, (e[i, j], i, j)); seen[i, j] = True
    while heap:
        z, i, j = heapq.heappop(heap); order.append((i, j))
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1):
                a, b = i + di, j + dj
                if 0 <= a < n and 0 <= b < m and not seen[a, b]:
                    seen[a, b] = True; to[(a, b)] = (i, j); heapq.heappush(heap, (max(z, e[a, b]), a, b))
    acc, area = q.copy(), np.full((n, m), 4.0)
    for c in reversed(order):
        if c in to:
            acc[to[c]] += acc[c]; area[to[c]] += area[c]
    cx, cy = int(strewn.END[0]) - x0, int(strewn.END[1]) - y0
    print('at the wreck: rain %.0f mm, mean %.0f C, runoff %.0f mm' % (P[cy, cx], T[cy, cx], runoff(P, T)[cy, cx]))
    J, I = np.meshgrid(np.arange(m), np.arange(n))
    d = np.hypot(I - cy, J - cx) * strewn.KM
    for r in (10, 20, 30):
        k = np.where(d <= r, acc, -1); i, j = np.unravel_index(k.argmax(), k.shape)
        print('largest wash within %d km: px %d,%d (%.0f m), %.0f km2, %.2f m3/s on the year' % (r, j + x0, i + y0, e[i, j], area[i, j], acc[i, j] / 3.156e7))
    w = (I >= cy - 25) & (I <= cy + 25) & (J + x0 >= 1755) & (e < 11000) & (e > 1700)
    for lo, hi in ((1700, 3000), (3000, 5000), (5000, 7000), (7000, 11000)):
        k = w & (e >= lo) & (e < hi)
        print('wall %5d-%5d m, 100 km of it: %5.0f km2, rain %3.0f mm, %4.0f C, runoff %3.0f mm' % (lo, hi, k.sum() * 4, P[k].mean(), T[k].mean(), runoff(P, T)[k].mean()))
    for share in (0.02, 0.1, 0.5):
        v = HULL_KM2 * share * 1e6 * P[cy, cx] / 1000 * 0.7 / 365
        print('hull roof, %2.0f%% of it drained to tanks at 70%%: %5.0f m3 a day, %6.0f people at 50 l' % (share * 100, v, v * 20))


if __name__ == '__main__':
    main()
