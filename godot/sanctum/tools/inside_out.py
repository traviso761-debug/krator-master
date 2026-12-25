#!/usr/bin/env python3
"""Which small things are drawn inside out?

    python3 godot/sanctum/tools/inside_out.py <dump_tris dir> [zone...] [--most=3.0] [--least=0.002]

Reads what tools/dump_tris.gd wrote. Every loose piece (triangles that share corners) no larger than `most` metres is asked for the
volume its faces enclose, measured from its own middle: a thing seen from outside has a positive one, a lining a negative one. Lists
the pieces that face inward and are not flat, with the part, the stuff and one place to stand and look. No lane, about a minute for the
whole building.

What it lists is not all wrong: a horn, a lamp's shade and a basin have a lining on purpose, and then the outside of the same thing
stands in the same place. Those are paired up and left out (a piece within 3 cm whose size is alike and which faces out). A niche, a
reveal or the fold between two walls faces inward too and is right. `open` tells them apart: the share of the piece's edges that only
one face has. A thing without open edges (marked !!) that faces inward is wrong, always; the others are looked at once.
"""
import sys
import numpy as np
import os
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import coplanar as C  # noqa: E402

args = [a for a in sys.argv[1:] if not a.startswith('--')]
opt = dict(a[2:].split('=') for a in sys.argv[1:] if a.startswith('--') and '=' in a)
MOST, LEAST = float(opt.get('most', 3.0)), float(opt.get('least', 0.002))
D = args[0]
zones = args[1:] or sorted(f[:-4] for f in os.listdir(D) if f.endswith('.bin'))


def pieces(T, W):
    """a number for every triangle, those that share a corner (to half a millimetre) and a part having the same; and its corners' numbers"""
    q = np.round(T.reshape(-1, 3) / 0.0005).astype(np.int64)
    key = np.column_stack([np.repeat(W.astype(np.int64), 3), q])
    _, v = np.unique(key, axis=0, return_inverse=True)
    v = v.reshape(-1, 3)
    lab = np.arange(v.max() + 1)
    while True:                       # (labels run along the edges until none changes)
        m = np.minimum(np.minimum(lab[v[:, 0]], lab[v[:, 1]]), lab[v[:, 2]])
        new = lab.copy()
        for i in range(3):
            np.minimum.at(new, v[:, i], m)
        new = new[new]
        if (new == lab).all():
            return lab[v[:, 0]], v
        lab = new


for z in zones:
    T, U, W, N = C.load(D, z)
    T = np.asarray(T, np.float64)
    W = np.asarray(W)
    ok = (T.max(1) - T.min(1)).max(1) < MOST
    T, W = T[ok], W[ok]
    if not len(T):
        continue
    L, V = pieces(T, W)
    _, L = np.unique(L, return_inverse=True)
    n = L.max() + 1
    lo = np.full((n, 3), np.inf)
    hi = np.full((n, 3), -np.inf)
    np.minimum.at(lo, L, T.min(1))
    np.maximum.at(hi, L, T.max(1))
    size = hi - lo
    mid = (lo + hi) * 0.5
    cr = -np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])       # (outward, twice the area)
    area = np.bincount(L, np.linalg.norm(cr, axis=1) * 0.5, n)
    e = np.sort(np.concatenate([V[:, [0, 1]], V[:, [1, 2]], V[:, [2, 0]]]), axis=1)
    e, first, times = np.unique(e, axis=0, return_index=True, return_counts=True)
    solid = e[:, 0] != e[:, 1]                                 # (the point of a cone is three corners in one place)
    of = np.tile(L, 3)[first]
    gap = np.bincount(of[solid & (times == 1)], minlength=n) / np.maximum(np.bincount(of[solid], minlength=n), 1)
    tris = np.bincount(L, minlength=n)
    vol = np.bincount(L, ((T.mean(1) - mid[L]) * cr).sum(1) / 6.0, n)
    thick = np.abs(vol) / np.maximum(area, 1e-9)               # (a flat thing or a cloth has next to none)
    who = np.zeros(n, np.int64)
    who[L] = W
    small = (size.max(1) < MOST) & (area > LEAST)
    bad = np.nonzero(small & (vol < 0) & (thick > 0.02 * np.sqrt(area)))[0]
    good = np.nonzero(small & (vol > 0))[0]
    out = {}
    for b in bad:
        near = good[(np.abs(mid[good] - mid[b]).max(1) < 0.03 + 0.1 * size[b].max()) & (size[good].max(1) > 0.8 * size[b].max()) & (size[good].max(1) < 1.6 * size[b].max())]
        if len(near):
            continue
        out.setdefault('/'.join(N[who[b]]), []).append(b)
    print('%s: %d pieces, %d kinds inside out' % (z, n, len(out)))
    for k, v in sorted(out.items(), key=lambda e: min(gap[e[1]])):
        b = min(v, key=lambda i: gap[i])
        print('  %s open %.2f  %-44s %4d of them, one %.3f m2 in %d faces, %.2f x %.2f x %.2f m at (%.2f, %.2f, %.2f)' % (
            '!!' if gap[b] < 0.03 else '  ', gap[b], k, len(v), area[b], tris[b], *size[b], *mid[b]))
