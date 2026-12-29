#!/usr/bin/env python3
"""What of a cut is stone, and what is air: for the drawings, where a wall that nothing is drawn in is as black as the night beside it.

    python3 godot/sanctum/tools/solid.py <dump_tris dir> <zone[,zone...]> long|plan <where> <z from> <z to> <lo> <hi> <pixels a metre> <out.png>

`long`: cut at x = <where>, seen from the east, north to the right, heights from <lo> to <hi>; `plan`: cut at y = <where>, north to the right, x from <lo> (above) to
<hi>. All in the world's metres. Reads what tools/dump_tris.gd wrote (no lane; half a minute for a whole house). The picture is grey: 255 stone, 128 air, 0 nobody knows.

A wall here has one face, and the face looks into the room. So the cut is a heap of lines that each know which side is air. Every row and every column of the picture is
walked from line to line: between two that look at each other there is air, between two that turn their backs on each other there is stone; where the row and the column
do not agree, or say nothing, the neighbours are asked. What is drawn from both sides (cloth, paper, glass) knows no side and is left out; the land's upper side is air.
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from peep import frames, surfaces  # noqa: E402


def lines(d, zones, plan, at, box):
    """the cut: (N, 4) its lines' ends in the drawing's axes (across: how far north; up or down the sheet), (N, 2) which way each looks"""
    fr = frames(d)
    fr['world'] = (np.eye(3), np.zeros(3))
    n = 1 if plan else 0
    E, W = [], []
    for zone in zones:
        for row, v, ix, places in surfaces(d, zone, 'world', fr):
            land = row.get('key') == 'land'
            if row.get('sides', 0) != 0 and not land:
                continue
            for M3, o in places:
                q = v @ M3 + o
                if q[:, n].min() > at or q[:, n].max() < at:
                    continue
                t = q[ix]
                h = t[:, :, n] - at
                h = np.where(np.abs(h) < 1e-6, 1e-6, h)
                k = (h.min(1) < 0) & (h.max(1) > 0)
                if not k.any():
                    continue
                t, h = t[k], h[k]
                nn = -np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
                if land:
                    nn *= np.sign(nn[:, 1:2]) + (nn[:, 1:2] == 0)
                p = []
                for a, b in ((0, 1), (1, 2), (2, 0)):
                    c = h[:, a] * h[:, b] < 0
                    f = np.where(c, h[:, a] / np.where(c, h[:, a] - h[:, b], 1), 0)[:, None]
                    p.append((c, t[:, a] + (t[:, b] - t[:, a]) * f))
                first = np.where(p[0][0][:, None], p[0][1], p[1][1])
                last = np.where(p[2][0][:, None], p[2][1], p[1][1])
                # the drawing: across = -z, down the sheet = -y (long) or x (plan)
                ax = (lambda s: np.stack([-s[:, 2], s[:, 0] if plan else -s[:, 1]], 1))
                e = np.concatenate([ax(first), ax(last)], 1)
                m = ax(nn)
                far = (np.maximum(e[:, 0], e[:, 2]) < box[0]) | (np.minimum(e[:, 0], e[:, 2]) > box[1]) | (np.maximum(e[:, 1], e[:, 3]) < box[2]) | (np.minimum(e[:, 1], e[:, 3]) > box[3])
                E.append(e[~far])
                W.append(m[~far])
    return np.concatenate(E), np.concatenate(W)


def walk(E, N, w, h):
    """votes along the rows: +1 air, -1 stone, 0 nothing (E in pixels; N[:, 0] says left or right)"""
    y0, y1 = np.minimum(E[:, 1], E[:, 3]), np.maximum(E[:, 1], E[:, 3])
    a = np.ceil(y0 - 0.5).astype(int).clip(0, h)
    b = np.floor(y1 - 0.5).astype(int).clip(-1, h - 1)
    ok = (b >= a) & (np.abs(N[:, 0]) > 1e-9 * np.abs(N).sum(1))
    E, N, a, b = E[ok], N[ok], a[ok], b[ok]
    c = b - a + 1
    i = np.repeat(np.arange(len(E)), c)
    r = np.arange(c.sum()) - np.repeat(np.cumsum(c) - c, c) + a[i]
    dy = E[:, 3] - E[:, 1]
    f = (r + 0.5 - E[i, 1]) / np.where(np.abs(dy[i]) < 1e-9, 1e-9, dy[i])
    x = E[i, 0] + (E[i, 2] - E[i, 0]) * f
    s = np.sign(N[i, 0])
    o = np.lexsort((x, r))
    r, x, s = r[o], x[o], s[o]
    out = np.zeros((h, w + 1), int)
    # from each line to the next one of its row: what the left one says of its right, and the right one of its left
    same = np.zeros(len(r), bool)
    same[:-1] = r[1:] == r[:-1]
    first = np.ones(len(r), bool)
    first[1:] = r[1:] != r[:-1]
    s = s.astype(int)
    X0 = np.ceil(x - 0.5).astype(int).clip(0, w)
    np.add.at(out, (r[first], np.zeros(first.sum(), int)), -s[first])
    np.add.at(out, (r[first], X0[first]), s[first])
    nxt = np.roll(X0, -1)
    val = np.where(same, s - np.roll(s, -1), s)
    end = np.where(same, nxt, w)
    np.add.at(out, (r, X0), val)
    np.add.at(out, (r, end), -val)
    return np.cumsum(out, 1)[:, :w]


def solid(d, zones, how, at, z0, z1, lo, hi, s):
    """255 stone, 128 air, 0 nobody knows; rows down the sheet, columns to the north"""
    plan = how == 'plan'
    w, h = round((z0 - z1) * s), round((hi - lo) * s)
    box = (-z0, -z1, lo if plan else -hi, hi if plan else -lo)
    E, N = lines(d, zones, plan, at, box)
    P = (E - np.array([box[0], box[2], box[0], box[2]])) * s
    votes = walk(P, N, w, h).astype(int) + walk(P[:, [1, 0, 3, 2]], N[:, ::-1], h, w).T.astype(int)
    out = np.where(votes > 0, 128, np.where(votes < 0, 255, 0)).astype(np.uint8)
    # nobody knows: what most of the neighbours are, nearer ones first
    for _ in range(6):
        un = out == 0
        if not un.any():
            break
        g = np.zeros(out.shape, int)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            q = np.roll(out, (dy, dx), (0, 1)).astype(int)
            g += np.where(q == 255, 1, np.where(q == 128, -1, 0))
        out = np.where(un & (g > 0), 255, np.where(un & (g < 0), 128, out)).astype(np.uint8)
    return out


def land(d, zone, z0, z1, x0, x1, s, key='land'):
    """how high the ground lies at every pixel of a plan (nan where there is none): the land's sheet, seen from above"""
    fr = frames(d)
    fr['world'] = (np.eye(3), np.zeros(3))
    w, h = round((z0 - z1) * s), round((x1 - x0) * s)
    out = np.full((h, w), np.nan)
    for row, v, ix, places in surfaces(d, zone, 'world', fr):
        if row.get('key') != key:
            continue
        for M3, o in places:
            q = v @ M3 + o
            p = np.stack([(z0 - q[:, 2]) * s, (q[:, 0] - x0) * s], 1)
            t, y = p[ix], q[:, 1][ix]
            lo, hi = np.floor(t.min(1)).astype(int), np.ceil(t.max(1)).astype(int)
            for j in np.nonzero((hi[:, 0] > 0) & (lo[:, 0] < w) & (hi[:, 1] > 0) & (lo[:, 1] < h))[0]:
                a, b, c = t[j]
                X, Y = np.meshgrid(np.arange(max(lo[j, 0], 0), min(hi[j, 0] + 1, w)) + 0.5, np.arange(max(lo[j, 1], 0), min(hi[j, 1] + 1, h)) + 0.5)
                e = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
                if abs(e) < 1e-9 or not X.size:
                    continue
                u = ((X - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y - a[1])) / e
                k = ((b[0] - a[0]) * (Y - a[1]) - (X - a[0]) * (b[1] - a[1])) / e
                g = (u >= -1e-6) & (k >= -1e-6) & (u + k <= 1 + 1e-6)
                r, i = (Y[g] - 0.5).astype(int), (X[g] - 0.5).astype(int)
                f = (y[j, 0] + (y[j, 1] - y[j, 0]) * u + (y[j, 2] - y[j, 0]) * k)[g]
                out[r, i] = np.fmax(out[r, i], f)
    return out


if __name__ == '__main__':
    if len(sys.argv) < 11:
        sys.exit(__doc__)
    from PIL import Image
    a = sys.argv
    Image.fromarray(solid(a[1], a[2].split(','), a[3], *[float(q) for q in a[4:10]])).save(a[10])
