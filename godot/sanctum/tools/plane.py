#!/usr/bin/env python3
"""WHAT LIES IN THIS PLANE: every face within 4 mm of one plane, near one point, by part and stuff, with its extent.

    python3 godot/sanctum/tools/plane.py <dump_tris dir> <zone>[+<zone>] x y z nx ny nz [reach]

The point and the direction are as coplanar.py prints them (the zone's own axes). Two rows with one level are the two that flicker;
their extents say which edge to move, and three millimetres are enough. Two zones (coplanar.py --doors names such pairs): in the first one's axes.
"""
import os
import sys

import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import coplanar as C  # noqa: E402

if len(sys.argv) < 9:
    sys.exit(__doc__)
d, z = sys.argv[1:3]
P = np.array([float(v) for v in sys.argv[3:6]])
n = np.array([float(v) for v in sys.argv[6:9]])
n /= np.linalg.norm(n)
R = float(sys.argv[9]) if len(sys.argv) > 9 else 0.9
if "+" in z:
    T, U, W, N, _ = C.beside(d, *z.split("+"))
else:
    T, U, W, N = C.load(d, z)
nn = -np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
nn /= np.maximum(np.linalg.norm(nn, axis=1), 1e-12)[:, None]
near = (np.abs(((T - P) * n).sum(2)).max(1) < 0.004) & (T.min(1) <= P + R).all(1) & (T.max(1) >= P - R).all(1)
rows = {}
for i in np.nonzero(((nn * n).sum(1) > 0.999) & near)[0]:
    rows.setdefault(N[W[i]], []).append(i)
for name, v in rows.items():
    lo, hi, off = T[v].min((0, 1)), T[v].max((0, 1)), ((T[v] - P) * n).sum(2)
    print('  %-34s %3d faces from %s to %s level %+.4f..%+.4f' % (' '.join(name), len(v), np.round(lo, 3), np.round(hi, 3), off.min(), off.max()))
