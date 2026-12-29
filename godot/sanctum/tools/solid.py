#!/usr/bin/env python3
"""What of a cut is stone, and what is air: for the drawings, where a wall that nothing is drawn in is as black as the night beside it.

    python3 godot/sanctum/tools/solid.py <dump_tris dir> <zone[,zone...]> long|cross|plan <where> <from> <to> <lo> <hi> <pixels a metre> <out.png> [plan.json]

`long`: cut at x = <where>, seen from the east, from z <from> (south, on the left) to <to>, heights <lo> to <hi>; `cross`: cut at z = <where>, seen from the south, from x
<from> to <to>; `plan`: cut at y = <where>, north to the right, from z <from> to <to>, x from <lo> (above) to <hi>. All in the world's metres. Reads what
tools/dump_tris.gd wrote (no lane; two seconds for a whole house). The picture is grey: 255 stone, 128 air, 0 nobody knows.

A wall here has one face, and the face looks into the room. So the cut is a heap of lines that each know which side is air. Every row and every column of the picture is
walked from line to line: between two that look at each other there is air, between two that turn their backs on each other there is stone; where the row and the column
do not agree, or say nothing, the neighbours are asked. What is drawn from both sides (cloth, paper, glass) knows no side and is left out; the land's upper side is air.
With the plan's rooms, what is neither a room nor open to the sky is fill: nobody will ever stand in it, and the drawing has no reason to say that it is hollow.
"""
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from peep import frames, surfaces  # noqa: E402

AXIS = {'long': 0, 'plan': 1, 'cross': 2}
NICHE = 5.4


def _sheet(how, p):
    """world places (or directions) in the drawing's axes: across, and down the sheet"""
    if how == 'cross':
        return np.stack([p[..., 0], -p[..., 1]], -1)
    return np.stack([-p[..., 2], p[..., 0] if how == 'plan' else -p[..., 1]], -1)


def _box(how, a0, a1, lo, hi):
    return (a0, a1) + (-hi, -lo) if how == 'cross' else (-a0, -a1) + ((lo, hi) if how == 'plan' else (-hi, -lo))


def lines(d, zones, how, at, box):
    """the cut: (N, 4) its lines' ends in the drawing's axes, (N, 2) which way each looks"""
    fr = frames(d)
    fr['world'] = (np.eye(3), np.zeros(3))
    n = AXIS[how]
    E, W = [np.zeros((0, 4))], [np.zeros((0, 2))]
    for zone in zones:
        for row, v, ix, places in surfaces(d, zone, 'world', fr):
            land = str(row.get('key')).split('.')[0] == 'land'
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
                e = np.concatenate([_sheet(how, first), _sheet(how, last)], 1)
                m = _sheet(how, nn)
                far = (np.maximum(e[:, 0], e[:, 2]) < box[0]) | (np.minimum(e[:, 0], e[:, 2]) > box[1]) | (np.maximum(e[:, 1], e[:, 3]) < box[2]) | (np.minimum(e[:, 1], e[:, 3]) > box[3])
                E.append(e[~far])
                W.append(m[~far])
    return np.concatenate(E), np.concatenate(W)


def walk(E, N, w, h):
    """votes along the rows: +2 air, -2 stone (both ends say so), +1 and -1 at the sheet's edge, 0 nothing (E in pixels; N[:, 0] says left or right)"""
    y0, y1 = np.minimum(E[:, 1], E[:, 3]), np.maximum(E[:, 1], E[:, 3])
    a = np.ceil(y0 - 0.5).astype(int).clip(0, h)
    b = np.floor(y1 - 0.5).astype(int).clip(-1, h - 1)
    ok = (b >= a) & (np.abs(N[:, 0]) > 1e-9 * np.abs(N).sum(1))
    E, N, a, b = E[ok], N[ok], a[ok], b[ok]
    out = np.zeros((h, w + 1), int)
    if not len(E):
        return out[:, :w]
    c = b - a + 1
    i = np.repeat(np.arange(len(E)), c)
    r = np.arange(c.sum()) - np.repeat(np.cumsum(c) - c, c) + a[i]
    dy = E[:, 3] - E[:, 1]
    f = (r + 0.5 - E[i, 1]) / np.where(np.abs(dy[i]) < 1e-9, 1e-9, dy[i])
    x = E[i, 0] + (E[i, 2] - E[i, 0]) * f
    s = np.sign(N[i, 0]).astype(int)
    o = np.lexsort((x, r))
    r, x, s = r[o], x[o], s[o]
    # from each line to the next one of its row: what the left one says of its right, and the right one of its left; laid down as steps, and added up
    same = np.zeros(len(r), bool)
    same[:-1] = r[1:] == r[:-1]
    first = np.ones(len(r), bool)
    first[1:] = r[1:] != r[:-1]
    at = np.ceil(x - 0.5).astype(int).clip(0, w)
    np.add.at(out, (r[first], np.zeros(first.sum(), int)), -s[first])
    np.add.at(out, (r[first], at[first]), s[first])
    val = np.where(same, s - np.roll(s, -1), s)
    np.add.at(out, (r, at), val)
    np.add.at(out, (r, np.where(same, np.roll(at, -1), w)), -val)
    return np.cumsum(out, 1)[:, :w]


def grow(m, r):
    """m, and all that lies within r pixels of it"""
    k = 2 * r + 1
    a = np.pad(m.astype(np.int32), ((r + 1, r), (r + 1, r))).cumsum(0).cumsum(1)
    return (a[k:, k:] - a[:-k, k:] - a[k:, :-k] + a[:-k, :-k]) > 0


def flood(mask, seed):
    """all of the mask that hangs together with the seed: whole runs of a row, then of a column, until nothing more comes"""
    def runs(m):
        c = np.ones(m.shape, bool)
        c[:, 1:] = m[:, 1:] != m[:, :-1]
        return np.cumsum(c.ravel()).reshape(m.shape) - 1
    R, C = runs(mask), runs(mask.T)
    got = seed & mask
    n = -1
    while n != got.sum():
        n = got.sum()
        hit = np.zeros(R[-1, -1] + 1, bool)
        hit[R[got]] = True
        got = hit[R] & mask
        hit = np.zeros(C[-1, -1] + 1, bool)
        hit[C[got.T]] = True
        got = (hit[C] & mask.T).T
    return got


def rooms_in(rooms, how, at, box, s, w, h, clear=0.25):
    """where the plan's rooms lie in this cut, `clear` metres inside their walls"""
    from PIL import Image, ImageDraw
    im = Image.new('L', (w, h), 0)
    dr = ImageDraw.Draw(im)
    for q in rooms:
        y, p = q['y'], np.array(q['poly'], float)
        if how == 'plan':
            if y - 0.3 <= at <= y + q['h']:
                dr.polygon([((-z - box[0]) * s, (x - box[2]) * s) for x, z in p], fill=255)
            continue
        i, j = (0, 1) if how == 'long' else (1, 0)
        e = np.concatenate([p, np.roll(p, -1, 0)], 1)
        g = (e[:, i] - at) * (e[:, i + 2] - at) < 0
        c = np.sort(e[g, j] + (e[g, j + 2] - e[g, j]) * (at - e[g, i]) / (e[g, i + 2] - e[g, i]))
        for a, b in zip(c[::2], c[1::2]):
            u = sorted(((-1 if how == 'long' else 1) * v - box[0]) * s for v in (a, b))
            dr.rectangle([u[0], (-y - q['h'] - box[2]) * s, u[1], (-y - box[2]) * s], fill=255)
    return ~grow(np.asarray(im) == 0, max(1, round(clear * s)))


def solid(d, zones, how, at, a0, a1, lo, hi, s, rooms=None):
    """255 stone, 128 air, 0 nobody knows"""
    w, h = round(abs(a0 - a1) * s), round((hi - lo) * s)
    box = _box(how, a0, a1, lo, hi)
    E, N = lines(d, zones, how, at, box)
    P = (E - np.array([box[0], box[2], box[0], box[2]])) * s
    votes = walk(P, N, w, h) + walk(P[:, [1, 0, 3, 2]], N[:, ::-1], h, w).T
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
    if rooms is not None:
        seed = rooms_in(rooms, how, at, box, s, w, h)
        sky = np.zeros(seed.shape, bool)
        sky[0, :] = True
        if how == 'plan':
            sky[-1, :] = sky[:, 0] = sky[:, -1] = True
        # A crack between two walls that were drawn from two sides lets nobody through: the flood runs in what is wider than a hand and a half, and then fills its own edges.
        # And through a way that is only the beginning of one (a crawl one is hauled through) it does not run out into the hollow behind the walls: a niche or a cell may lie
        # `NICHE` metres off its room's own outline, and no more; nor does the sky come in by a door
        r = max(1, round(0.09 * s))
        free = out != 255
        wide = ~grow(~free, r)
        got = flood(wide & grow(seed, round(NICHE * s)), seed) | flood(wide & ~grow(seed, round(0.6 * s)), sky)
        out = np.where(grow(got, r + 1) & free, 128, 255).astype(np.uint8)
    return out


def land(d, zone, a0, a1, x0, x1, s, key='land'):
    """how high the ground lies at every pixel of a plan (nan where there is none): the land's sheet, seen from above"""
    fr = frames(d)
    fr['world'] = (np.eye(3), np.zeros(3))
    w, h = round((a0 - a1) * s), round((x1 - x0) * s)
    out = np.full((h, w), np.nan)
    for row, v, ix, places in surfaces(d, zone, 'world', fr):
        if row.get('key') != key:
            continue
        for M3, o in places:
            q = v @ M3 + o
            p = np.stack([(a0 - q[:, 2]) * s, (q[:, 0] - x0) * s], 1)
            t, y = p[ix], q[:, 1][ix]
            lo, hi = np.floor(t.min(1)).astype(int), np.ceil(t.max(1)).astype(int)
            for j in np.nonzero((hi[:, 0] > 0) & (lo[:, 0] < w) & (hi[:, 1] > 0) & (lo[:, 1] < h))[0]:
                a, b, c = t[j]
                e = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
                X, Y = np.meshgrid(np.arange(max(lo[j, 0], 0), min(hi[j, 0] + 1, w)) + 0.5, np.arange(max(lo[j, 1], 0), min(hi[j, 1] + 1, h)) + 0.5)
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
    A = sys.argv
    R = None
    if len(A) > 11:
        with open(A[11], encoding='utf-8') as fh:
            R = json.load(fh)['rooms']
    Image.fromarray(solid(A[1], A[2].split(','), A[3], *[float(q) for q in A[4:10]], rooms=R)).save(A[10])
