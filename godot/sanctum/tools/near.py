#!/usr/bin/env python3
"""WHAT STANDS HERE: every drawn face within reach of a point, nearest first: how far, part/stuff, which way it faces, from where to where.

    python3 godot/sanctum/tools/near.py <dump_tris dir> <zone> x y z reach [most=40]

The point is in the zone's own axes (that is how every other tool here prints places). Ask it when a test camera shows a floating slab or a hole:
half the time the camera stands inside something. And before a mend: it says which part to open, and to the millimetre where its neighbours end.
"""
import os
import sys

import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import coplanar as C  # noqa: E402


def to_triangle(p, a, b, c):
    """how far p is from the triangle a, b, c"""
    ab, ac, ap = b - a, c - a, p - a
    d1, d2 = ab @ ap, ac @ ap
    if d1 <= 0 and d2 <= 0:
        return np.linalg.norm(p - a)
    bp = p - b
    d3, d4 = ab @ bp, ac @ bp
    if d3 >= 0 and d4 <= d3:
        return np.linalg.norm(p - b)
    vc = d1 * d4 - d3 * d2
    if vc <= 0 <= d1 and d3 <= 0:
        return np.linalg.norm(p - (a + ab * d1 / (d1 - d3)))
    cp = p - c
    d5, d6 = ab @ cp, ac @ cp
    if d6 >= 0 and d5 <= d6:
        return np.linalg.norm(p - c)
    vb = d5 * d2 - d1 * d6
    if vb <= 0 <= d2 and d6 <= 0:
        return np.linalg.norm(p - (a + ac * d2 / (d2 - d6)))
    va = d3 * d6 - d5 * d4
    if va <= 0 and d4 - d3 >= 0 and d5 - d6 >= 0:
        return np.linalg.norm(p - (b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))))
    n = va + vb + vc
    return np.linalg.norm(p - (a + ab * vb / n + ac * vc / n)) if n else np.linalg.norm(p - a)


def main(a):
    if len(a) < 6:
        sys.exit(__doc__)
    p = np.array([float(v) for v in a[2:5]])
    reach, most = float(a[5]), int(a[6]) if len(a) > 6 else 40
    T, _, W, N = C.load(a[0], a[1])
    T = np.asarray(T)
    lo, hi = T.min(1), T.max(1)
    d = np.sqrt((np.maximum(lo - p, 0) ** 2 + np.maximum(p - hi, 0) ** 2).sum(1))
    got = sorted((q, i) for q, i in ((to_triangle(p, *T[i]), i) for i in np.nonzero(d < reach)[0]) if q < reach)
    told = set()
    for q, i in got:
        t = T[i]
        n = -np.cross(t[1] - t[0], t[2] - t[0])
        n /= np.linalg.norm(n) + 1e-12
        s = "%.3f  %-34s faces (%5.2f, %5.2f, %5.2f)  x %.3f..%.3f  y %.3f..%.3f  z %.3f..%.3f" % (
            q, "/".join(N[W[i]]), n[0] + 0.0, n[1] + 0.0, n[2] + 0.0, *[v for k in range(3) for v in (t[:, k].min(), t[:, k].max())])
        if s[7:] in told:
            continue
        told.add(s[7:])
        print(s)
        if len(told) >= most:
            break
    if not told:
        print("nothing within %.2f m" % reach)


main(sys.argv[1:])
