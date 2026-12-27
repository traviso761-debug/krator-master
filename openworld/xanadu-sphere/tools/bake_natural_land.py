#!/usr/bin/env python3
"""NATURAL LAND: the scale model's grid taken out of a drawn land, after its bakes: Greater Xanadu's, and the south-east tectonic basin's.

The scale model is a picture of 100 drawn metres a pixel, and the bakes drew its pixels: valley sides crossed by a weave of straight
lines, outlines in stairs, gorges cut in flat facets along a river's straight pieces, and past the picture's edge a flat sheet with ruled
edges. bake_high_rift_expansion.py read its own tiles anew without them; all the others have towns and stations on them, and a new
bake would move the ground those were set on. So this is a step on the finished land, the bakes left as they are:

  python openworld/xanadu-sphere/tools/bake_natural_land.py            the step (it bakes the High Rift first where that was never done)
  ... --land=se-basins   on the basin's land (openworld/se-basins/tools/bake_se_drawn.py), and so with each of these (LANDS)
  ... --undo     the land as the bakes left it          ... --check    its checks, on the land as it stands
  ... --jobs=N   worker processes (else the cores less one, 4 at most; each takes some 2 GB)
  ... --no-range   the regions of RANGES and TAKEN left as domes

WHAT STANDS STAYS (hold()): the ground under every town, station and pin, and round it, keeps its heights to the byte, its water
and climate too. What stands comes from the land's stands.json, which the game itself writes
(godot/tools/xanadu_stands.gd; run it again when a town or a station is placed or moved), and from the drawn index (the towns, the
stations' pins, Mount Abora, the vent's lava, and the corridor's routes between the towns, which the trails once ran on). It is let go over
FADE metres. The trails' own lines are not held: they are laid last, on the land as it is then (trails_on()).

THE REST, each tile with its neighbours' ground round it (natural()):
- past the scale model's end the flat run-on becomes the rolling upland the wide layer already has there (past_map_end())
- a river's corners come off, and its gorge goes with it (rivers(), carried()); a brook gets small bends of its own, and a channel with banks
  that wander round them (brooks())
- every contour is rounded by its own bend, so teeth and stairs go while a wall stays as steep and a pit as wide (rounded())
- the ground wanders by a pixel or two over kilometres, so nothing runs straight along the model's grid (bend_at(), WANDER)
- a gorge's walls get spurs, and gullies between them (gullied()), and the slopes the fine relief the rounding took (roughened())
- a lake whose water ended in the air, held by the model's pixels alone, gets a lip of rock, and where the land ends a shore (lips(), banked()).
  The game floods a lake from its rows over any ground under its level: they end on its rims (to_rim(); spills() is that flood, for --check)
- a region that is a range of peaks and was drawn as domes is worn into one (RANGES, worn_range.py: Ricochet Peaks), its warmth with it.
  It is worn once: another land whose tiles hold the region too takes its ground from there (TAKEN, taken()), so make that land first
The rivers, lakes, cascades, climate, wet ground and terraces go with the ground: a bed falls as it fell, a lake keeps its level and its
name, and no shore is let under its lake. The west's masks (bare rock, woods, flowers) go on past its tiles and give out (west_goes_on()).

THE FILES: godot/data/xanadu-drawn/ is rewritten (git-ignored, baked on each machine); the land as the bakes left it is kept in
godot/data/xanadu-drawn-natural/before/. A bake that writes the drawn land puts that back first and runs this again after
(around(), which all of them run in). The index says what was done under 'natural_land'."""
import base64
import contextlib
import hashlib
import io
import json
import math
import os
import shutil
import subprocess
import sys
import time
import zlib
from types import SimpleNamespace

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
LANDS = {'xanadu': ('xanadu-drawn', 'openworld/xanadu-sphere/stands.json'), 'se-basins': ('se-basins-drawn', 'openworld/se-basins/stands.json')}
RANGES = {'se-basins': ['Ricochet Peaks']}       # the scale model's regions that are worn into ranges of sharp peaks (worn_range.py)
TAKEN = {'xanadu': {'Ricochet Peaks': ('se-basins', 'openworld/se-basins/tools/bake_se_drawn.py')}}      # one that lies on this land's tiles
                                                 # too, whole: the land it is worn on, whose ground this one takes, and that land's bake.
                                                 # Worn here by itself it would be another range, its craters under other peaks
TAKEN_TO = (1300.0, 2200.0)                      # drawn metres past its outline: so far whole (a wall on its border is the range's), then by degrees
KEY = 'natural_land'
FROM = 'openworld/xanadu-sphere/tools/bake_natural_land.py'


def land(name):
    """which land the rest is about: its files, the land as its bakes left it, what stands on it"""
    global LAND, DRAWN, KEEP, BEFORE, WORK, STANDS
    LAND = name
    DRAWN, KEEP = (os.path.join(ROOT, 'godot', 'data', LANDS[name][0] + k) for k in ('', '-natural'))
    BEFORE, WORK = os.path.join(KEEP, 'before'), os.path.join(KEEP, '_work')
    STANDS = os.path.join(ROOT, *LANDS[name][1].split('/'))


land('xanadu')

C, TILE, N = 16.0, 16000.0, 1000         # drawn metres a cell and a tile; cells a tile
PAD = 128                                # cells of its neighbours' ground a tile is worked with
MEET = 32                                # cells either side of a border over which two tiles' grounds go over into each other
EDGE = 256                               # cells of the wide layer's ground round all of them
HOLD, FADE, FADE_NEAR = 48.0, 900.0, 170.0       # drawn metres round what stands: held so far, then let go: the wander over the second, what moves
                                         # the ground a few steps only (corners, stairs, gullies, relief) over the third
TRAIL_HALF = 72.0                        # drawn metres either side of a route's line: a trail's bench and the cut above it
PIN_R = 110.0                            # round a pin
RIVER_HALF = 120.0                       # either side of a river that is held whole
EASE = 90.0                              # drawn metres along a river its corners are taken off over
SWAY = ((720.0, 46.0, 61), (330.0, 15.0, 62))    # and what sways its straight reaches: size, how far at most, seed
SWAY_END = 320.0                         # from its ends, which stay where they are
SHORE_EASE = 85.0                        # drawn metres: the corner that comes off a lake's outline
SHORE_SWAY = ((1150.0, 58.0, 65), (540.0, 30.0, 63), (240.0, 10.0, 64))
SHORE_REACH = (150.0, 440.0)             # from a shore: the ground goes all the way with it, and not at all
REACH = (170.0, 560.0)                   # from its line: its gorge goes all the way with it as far as the first, not at all past the second
MEANDER = ((190.0, 17.0, 9811), (105.0, 8.0, 9813))      # a brook's own small bends: size, how far at most, seed
STEEP = (0.14, 0.28)                     # a reach that falls less than the first bends by itself and has its channel laid again, none past the second
CHANNEL = (14.0, 11.0, 0.42, 38.0)       # a brook's bed: flat so far either side of its line, here and there so much farther; its banks' grade on the
                                         # whole; no bank narrower than this, however low
CHANNEL_TO = (72.0, 112.0)               # from its line: laid again so far whole, not at all past the second
RIVER_CLEAR = (40.0, 170.0)              # from its line: nothing is rounded or roughened up to the first, all of it past the second
ROUND = 85.0                             # drawn metres: the corner that comes off a contour
OWN_BEND = 84.0                          # over about this far a contour's own bend is kept (a pit of 100 m stays one)
WANDER = ((4300.0, 190.0), (2100.0, 120.0), (1050.0, 85.0), (480.0, 42.0), (230.0, 17.0))    # drawn metres: the size of a bend, and how far it goes at that size
GULLIES = ((390.0, 0.095, 70.0, 71), (170.0, 0.04, 24.0, 72), (80.0, 0.016, 8.0, 73))   # from one to the next; how deep: a share of the drop, at most; seed
GULLY_WALL = 0.17                        # no deeper than this share of what lies from one to the next by there
FLOW = (26, 2.4, 0.8)                    # a cell's water course: so many steps of so many cells, and how much of the way to its end the pattern is read
ROUGH = ((205.0, 1.0, 81), (104.0, 0.46, 82), (57.0, 0.2, 83))                 # the fine relief: size, share, seed
LIP = (3.2, 2.0, 0.45, 1.5)              # a lake's lip where its water ended in the air: over the water, how much that varies, its slopes into the lake and out
OUT = (34.0, 22.0, 14.0)                 # drawn metres its crest is broad behind the water, and how much that varies, over 260 m and over 90
BEHIND = (8.0, 3.0, 6)                   # a wall one cell wide so near behind a rim, so high and so long goes under the rim's own slope
SILL = (0.8, 0.9, 48.0)                  # where a river leaves a lake: so far under the water its sill, the slope it falls away at, how far out it begins to
SHEET = {'': 1.0e7, 'gxw': 2.4e7}        # square metres of its rows up to which the game draws a lake as one sheet, that finds its own shore
RIM = 0.35                               # the ground beside a lake's water, where it falls away behind: at least so far over it
RUN_ON = (170.0, 8.0, 1200.0)            # held water that ended in a ruled line goes on to its hollow's own shore: no further than this, no deeper; up a
                                         # river's valley that comes in lower than the lake no further than the third
WEST_ON = (5000.0, 1500.0, ((9500.0, 3400.0), (3300.0, 1300.0), (1050.0, 450.0)))   # drawn metres: how far past the west's tiles its masks go on; further on a
                                         # rib and less in a hollow by so much; and how that wanders: size, how far
MAP_FADE = 16.0                          # scale-model pixels: from here to the map's end the wide layer takes over
SEAM = (96, 500, 0.04)                   # an open side brought to the wide layer over at least and at most so many cells, at this grade
V = 3                                    # raise it when the land this gives changes


def smooth(a, b, x):
    t = np.clip((np.asarray(x) - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


# ------------------------------------------------------------------------------------------------------------- the four tools
def noise(x, z, size, seed):
    """gradient noise, about -1 to 1, at drawn points (two arrays of one shape). Its lattice is turned by its seed: a noise is made on a
    grid too, and two of one turn show it"""
    t = 0.37 + 1.7 * (seed % 11)
    c, s = math.cos(t) / size, math.sin(t) / size
    u, v = x * c - z * s, x * s + z * c
    i, j = np.floor(u), np.floor(v)
    fx, fz = (u - i).astype(np.float32), (v - j).astype(np.float32)
    i0, j0 = int(i.min()), int(j.min())
    w, h = int(i.max()) - i0 + 2, int(j.max()) - j0 + 2
    at = (j - j0).astype(np.int64) * w + (i - i0).astype(np.int64)
    a, b = np.meshgrid(np.arange(i0, i0 + w, dtype=np.int64), np.arange(j0, j0 + h, dtype=np.int64))
    q = (a * 374761393 + b * 668265263 + seed * 1274126177) & 0xffffffff
    q = ((q ^ (q >> 13)) * 1103515245) & 0xffffffff
    q = (q ^ (q >> 16)).ravel() * (2.0 * math.pi / 4294967296.0)
    gx, gz = np.cos(q).astype(np.float32), np.sin(q).astype(np.float32)

    def corner(o, dx, dz):
        return gx.take(at + o) * dx + gz.take(at + o) * dz
    U, W = fx * fx * fx * (fx * (fx * 6 - 15) + 10), fz * fz * fz * (fz * (fz * 6 - 15) + 10)
    p, q = corner(0, fx, fz), corner(w, fx, fz - 1)
    p += (corner(1, fx - 1, fz) - p) * U
    q += (corner(w + 1, fx - 1, fz - 1) - q) * U
    return np.float32(1.5) * (p + (q - p) * W)


def sample(M, X, Z):
    """M read at cells X, Z by a cubic through its cells, never past the four about the place by more than a little (a cliff's edge would
    ring). At a whole cell it is that cell, to the bit"""
    nz, nx = M.shape
    i, j = np.floor(X).astype(np.int64), np.floor(Z).astype(np.int64)
    np.clip(i, 1, nx - 3, out=i)
    np.clip(j, 1, nz - 3, out=j)
    t, u = (X - i).astype(np.float32), (Z - j).astype(np.float32)

    def four(t):
        return ((-t + 2) * t - 1) * t * 0.5, ((3 * t - 5) * t * t + 2) * 0.5, ((-3 * t + 4) * t + 1) * t * 0.5, (t - 1) * t * t * 0.5
    A, at, wx, out = np.ascontiguousarray(M).ravel(), j * nx + i, four(t), 0.0
    for r, b in enumerate(four(u)):
        row = [A.take(at + (r - 1) * nx + q - 1) for q in range(4)]
        out = out + b * (row[0] * wx[0] + row[1] * wx[1] + row[2] * wx[2] + row[3] * wx[3])
        if r == 1:
            lo, hi = np.minimum(row[1], row[2]), np.maximum(row[1], row[2])
        elif r == 2:
            lo, hi = np.minimum(lo, np.minimum(row[1], row[2])), np.maximum(hi, np.maximum(row[1], row[2]))
    m = np.float32(0.15) * (hi - lo)
    return np.clip(out, lo - m, hi + m)


def rounded(H, W, radius):
    """every contour of H moved by its own bend less the bend of the ground about it, until corners of this radius are off it: teeth and
    stairs go, a wall stays as steep, and a round pit or a hill, which bend evenly, stay as wide. W: how much, a cell"""
    t = 0.5 * (radius / C) ** 2
    n = max(1, int(math.ceil(t / 0.22)))
    dt, k = np.float32(t / n), 2 * int(round(OWN_BEND / C)) + 1
    H = H.astype(np.float32)                 # (a copy)
    w = W[1:-1, 1:-1].astype(np.float32) * dt
    near = None
    for m in range(n):
        a, b, c2 = H[1:-1, 2:] - H[1:-1, :-2], H[2:, 1:-1] - H[:-2, 1:-1], 2 * H[1:-1, 1:-1]
        xx, zz = H[1:-1, 2:] + H[1:-1, :-2] - c2, H[2:, 1:-1] + H[:-2, 1:-1] - c2
        xz = H[2:, 2:] - H[2:, :-2] - H[:-2, 2:] + H[:-2, :-2]
        g = a * a + b * b
        K = (xx * b * b - np.float32(0.5) * xz * a * b + zz * a * a) / (g + np.float32(4e-2))
        s = np.sqrt(g)
        if m % 5 == 0:
            p, q = K, s
            for _ in range(2):
                p, q = ndimage.uniform_filter(p, k, mode='nearest'), ndimage.uniform_filter(q, k, mode='nearest')
            near = p / (q + np.float32(1e-2))
        H[1:-1, 1:-1] += w * (K - near * s)
    return H


def raster(shape, x0, z0, P, *what):
    """points P laid on a window's cells: how many, and the last value of each of `what` there"""
    i, j = np.round((P[:, 0] - x0) / C).astype(int), np.round((P[:, 1] - z0) / C).astype(int)
    ok = (i >= 0) & (j >= 0) & (i < shape[1]) & (j < shape[0])
    on = np.zeros(shape, bool)
    on[j[ok], i[ok]] = True
    out = [on]
    for v in what:
        A = np.zeros(shape, np.float32)
        A[j[ok], i[ok]] = v[ok]
        out.append(A)
    return out


# ------------------------------------------------------------------------------------------------------ a tile's natural ground
_J = {}


def _begin(work):
    for k in ('sheet', 'hold', 'near', 'bend', 'free', 'wet', 'wetness', 'clim', 'terrace', 'own'):
        _J[k] = np.load(os.path.join(work, k + '.npy'), mmap_mode='r')
    z = np.load(os.path.join(work, 'lines.npz'))
    _J.update({k: z[k] for k in z.files})
    _J.update(json.load(open(os.path.join(work, 'job.json'), encoding='utf-8')))


def _coarse(A, cell, x0, z0, X, Z, order=1):
    """a coarse raster read at drawn points"""
    a, b = int((X[0, 0] - x0) / cell) - 3, int((Z[0, 0] - z0) / cell) - 3
    a, b = max(a, 0), max(b, 0)
    W = np.asarray(A[b:int((Z[-1, 0] - z0) / cell) + 5, a:int((X[0, -1] - x0) / cell) + 5], np.float32)
    return ndimage.map_coordinates(W, [(Z - z0) / cell - b, (X - x0) / cell - a], order=order, mode='nearest', prefilter=False)


def carried(P, move, X, Z, d, W):
    """how far from each cell its ground is read, so that a river's gorge goes where the river goes: the moves of the points of its new
    line, spread over the ground round it. move: x, z, and how free the ground is there. d: metres to the line. W: how free it is here
    (the moves are the less already where the river's own ground is held, and only what is held more than that is held back)"""
    n = X.shape[0] // 2 + 2
    x0, z0, q = X[0, 0], Z[0, 0], 2.0 * C
    fx, fz = (P[:, 0] - x0) / q, (P[:, 1] - z0) / q
    i, j = np.floor(fx).astype(int), np.floor(fz).astype(int)
    fx, fz = fx - i, fz - j
    ok = (i >= 0) & (j >= 0) & (i < n - 1) & (j < n - 1)
    O = np.zeros((4, n * n))
    for a, b, w in ((0, 0, (1 - fx) * (1 - fz)), (1, 0, fx * (1 - fz)), (0, 1, (1 - fx) * fz), (1, 1, fx * fz)):
        at = ((j + b) * n + i + a)[ok]
        for k, v in enumerate((1.0, move[:, 0], move[:, 1], move[:, 2])):
            O[k] += np.bincount(at, (w * v)[ok], n * n)
    O = O.reshape(4, n, n)
    near = [ndimage.gaussian_filter(o, 80.0 / q, truncate=6, mode='constant') for o in O]
    far = [ndimage.gaussian_filter(o, 224.0 / q, truncate=5, mode='constant') * 1e-4 for o in O]
    w = near[0] + far[0] + 1e-15
    t = 1.0 - smooth(REACH[0], REACH[1], d)
    at = [(Z - z0) / q, (X - x0) / q]
    mx, mz, f = (ndimage.map_coordinates((near[k] + far[k]) / w, at, order=1, mode='nearest') for k in (1, 2, 3))
    t = t * np.minimum(W / np.maximum(f, 1e-3), 1.0)
    return mx * t, mz * t


def eased(wet, X, Z):
    """how far a water's new shore is, metres, less in the water: its outline without the map's stairs and straight sides"""
    a, b = ndimage.distance_transform_edt(~wet), ndimage.distance_transform_edt(wet)
    sd = np.clip(np.where(wet, 0.5 - b, a - 0.5) * C, -900.0, 900.0).astype(np.float32)
    s = ndimage.gaussian_filter(sd, SHORE_EASE / C, mode='nearest')
    wide = ndimage.gaussian_filter(ndimage.maximum_filter(b, 21, mode='nearest') * C, 6.0, mode='nearest')       # half its width by here
    for size, far, seed in SHORE_SWAY:
        s = s + noise(X, Z, size, 9600 + seed) * np.minimum(far, 0.25 * wide)
    # IT STAYS AS WIDE: easing alone eats a narrow water, a pond, a point. The new shore goes in as much as out along the old one
    edge = (np.abs(sd) < 0.6 * C).astype(np.float32)
    s = s - ndimage.gaussian_filter(s * edge, 9.0, mode='nearest') / (ndimage.gaussian_filter(edge, 9.0, mode='nearest') + 1e-9)
    # and as deep: its middle reads its middle
    deep = ndimage.gaussian_filter(ndimage.maximum_filter(-s, 21, mode='nearest').clip(0.5), 6.0, mode='nearest')
    s = np.where(s < 0.0, s * np.clip(wide / deep, 1.0, 12.0), s)
    k = 1.0 - smooth(SHORE_REACH[0], SHORE_REACH[1], np.abs(sd))
    return (sd + (s - sd) * k).astype(np.float32)


def shores(lab, levels, X, Z, V, d):
    """the lakes' outlines without their stairs and their straight sides, each water by itself: how far from each cell its ground is read, so
    that the banks and the beds go with them (where the old shore was as far off as the new one is here), and how far the new shore is,
    less in the water. Near a river (d: metres to one) a shore stays"""
    wet = lab > 0
    a, b = ndimage.distance_transform_edt(~wet), ndimage.distance_transform_edt(wet)
    sd = np.clip(np.where(wet, 0.5 - b, a - 0.5) * C, -900.0, 900.0).astype(np.float32)          # metres to the shore, less in the water
    lv = np.array([np.nan] + list(levels))[lab]
    s, two = np.full(lab.shape, 900.0, np.float32), np.full(lab.shape, 900.0, np.float32)         # to the nearest water, to the next of another level
    for v in np.unique(lv[wet]):
        one = np.full(lab.shape, 900.0, np.float32)
        parts, _ = ndimage.label(lv == v, np.ones((3, 3)))
        for c, (q, r) in enumerate(ndimage.find_objects(parts), start=1):
            at = slice(max(q.start - 90, 0), q.stop + 90), slice(max(r.start - 90, 0), r.stop + 90)
            one[at] = np.minimum(one[at], eased(parts[at] == c, X[at], Z[at]))
        s, two = np.minimum(s, one), np.minimum(np.maximum(s, one), two)
    s = np.maximum(s, 26.0 - two)                               # (land between two waters of two levels stays land)
    k = V * smooth(30.0, 120.0, d)
    s = np.where(np.abs(sd) < SHORE_REACH[1], sd + (s - sd) * k, sd).astype(np.float32)
    gz, gx = np.gradient(ndimage.gaussian_filter(s, 2.0, mode='nearest'))
    g = np.hypot(gx, gz) + 1e-3
    gx, gz = gx / g, gz / g
    jj, ii = np.indices(wet.shape)
    t = np.clip(s - sd, -140.0, 140.0)
    for _ in range(3):
        t = np.clip(t + 0.7 * (s - ndimage.map_coordinates(sd, [jj + t * gz / C, ii + t * gx / C], order=1, mode='nearest')), -140.0, 140.0)
    t = ndimage.gaussian_filter(t, 1.5, mode='nearest') * smooth(0.0, 0.05, k)
    return t * gx, t * gz, s


def gullied(G, X, Z, w):
    """gullies down every steep slope and spurs between them, the finer joining the larger: the pattern is read most of the way down each
    cell's own water course, to where the slope's foot lets it rest, so it is drawn out downhill and comes together as water does. How
    deep: by the height over the foot. A long even slope, whose water does not come to rest so near, has none"""
    b = ndimage.gaussian_filter(G, 4.5, mode='nearest')
    bz, bx = np.gradient(b, C)
    s = np.hypot(bx, bz) + 1e-6
    k = (w * smooth(0.3, 0.75, s)).astype(np.float32)
    at = np.nonzero(k > 0.004)
    if not at[0].size:
        return G
    go = FLOW[1] * smooth(0.2, 0.42, s) / s
    U, Q = (-bx * go).astype(np.float32), (-bz * go).astype(np.float32)
    i, j = at[1].astype(np.float32), at[0].astype(np.float32)
    for _ in range(FLOW[0]):
        c = [j, i]
        di, dj = ndimage.map_coordinates(U, c, order=1, mode='nearest'), ndimage.map_coordinates(Q, c, order=1, mode='nearest')
        i, j = i + di, j + dj
    drop = np.maximum(b[at] - ndimage.map_coordinates(b, [j, i], order=1, mode='nearest'), 0.0)
    drop *= 1.0 - smooth(0.15, 0.7, np.hypot(di, dj) / FLOW[1])
    P, Q = X.astype(np.float32), Z.astype(np.float32)
    P[at] += FLOW[2] * (X[0, 0] + i * C - X[at])
    Q[at] += FLOW[2] * (Z[0, 0] + j * C - Z[at])
    # where the courses spread (off a spur, a round hill) the pattern crowds together uphill: how many times, so none is cut like a knife
    near = np.sqrt(sum(g * g for A in (P, Q) for g in np.gradient(ndimage.gaussian_filter(A, 1.0, mode='nearest'), C)))
    near = ndimage.gaussian_filter(ndimage.maximum_filter(near, 3), 1.5)[at]
    x, z = P[at], Q[at]
    x, z = x + 40.0 * noise(x, z, 210.0, 9401), z + 40.0 * noise(x + 6000.0, z + 1100.0, 210.0, 9402)
    cut = np.zeros(x.shape)
    for size, share, deep, seed in GULLIES:
        r = np.clip(1.09 - np.sqrt(noise(x, z, size, 9400 + seed) ** 2 + 0.0036) * 1.5, 0.0, 1.0)              # 1 along a gully's bed
        wide = size / np.maximum(near, 0.7)
        cut += np.minimum(np.minimum(share * drop, deep), GULLY_WALL * wide) * smooth(45.0, 110.0, wide) * (r * r - 0.35)
    cut *= 0.25 + 0.95 * smooth(-0.35, 0.55, noise(x + 900.0, z - 700.0, 1300.0, 9403))        # (one flank cut deep, the next nearly whole)
    O = np.zeros(G.shape, np.float32)
    O[at] = cut * k[at]
    return G - ndimage.gaussian_filter(O, 0.7)


def roughened(G, X, Z, w):
    """the slopes' fine relief, ridged, as much of it as the steepness has in the bakes"""
    gz, gx = np.gradient(ndimage.gaussian_filter(G, 4.0, mode='nearest'), C)
    s = np.minimum(np.hypot(gx, gz), 1.3)
    amp = w * (0.25 + 9.0 * s ** 1.25)
    out = 0.0
    for size, share, seed in ROUGH:
        r = 1.0 - np.abs(noise(X, Z, size, 9500 + seed)) * 1.7
        out = out + share * (r - 0.42)
    return G + (amp * out).astype(np.float32)


def natural(i, j, full=False):
    """tile i, j: its heights, its climate, wet ground and terraces, and its water"""
    x0, z0 = _J['x0'], _J['z0']
    a, b = int(round((i * TILE - x0) / C)) - PAD, int(round((j * TILE - z0) / C)) - PAD
    n = N + 1 + 2 * PAD
    H = np.array(_J['sheet'][b:b + n, a:a + n])
    jj, ii = np.indices(H.shape).astype(np.float64)
    X, Z = x0 + (a + ii) * C, z0 + (b + jj) * C
    W, V = (_coarse(_J[k], 2 * C, x0, z0, X, Z) * _coarse(_J['free'], 8 * C, x0, z0, X, Z) for k in ('hold', 'near'))     # how free it is
    # the rivers in it: where their points go, and the ground with them
    box = (X[0, 0], Z[0, 0], X[0, -1], Z[-1, 0])
    m = [(P[:, 0] > box[0]) & (P[:, 1] > box[1]) & (P[:, 0] < box[2]) & (P[:, 1] < box[3]) for P in (_J['eased'], _J['new'])]
    far = np.full(H.shape, 1e6)
    lab0 = np.array(_J['wet'][b:b + n, a:a + n])
    d1, RX, RZ = far, np.zeros(H.shape), np.zeros(H.shape)
    if m[0].any():
        P, mv = _J['eased'][m[0]], _J['move'][m[0]]
        d1 = ndimage.distance_transform_edt(~raster(H.shape, X[0, 0], Z[0, 0], P)[0]) * C
        RX, RZ = carried(P, mv, X, Z, d1, V)
    if lab0.any():
        # (the lakes' outlines first, then the rivers over them: a place's ground is read at the river's reading's reading)
        LX, LZ, shore = shores(lab0, _J['levels'], X, Z, V, d1)
        u, v = ii + RX / C, jj + RZ / C
        shore = ndimage.map_coordinates(shore, [v, u], order=1, mode='nearest')
        RX = RX + ndimage.map_coordinates(LX, [v, u], order=1, mode='nearest')
        RZ = RZ + ndimage.map_coordinates(LZ, [v, u], order=1, mode='nearest')
    A = sample(H, ii + RX / C, jj + RZ / C) if RX.any() or RZ.any() else H
    A = rounded(A, V * smooth(RIVER_CLEAR[0], RIVER_CLEAR[1], d1), ROUND)
    BX, BZ = (_coarse(_J['bend'][q], 4 * C, x0, z0, X, Z, 3) * W for q in (0, 1))
    u, v = ii + BX / C, jj + BZ / C
    G = sample(A, u, v)
    # where each cell's ground was: what lies on it is read there
    SX = BX + ndimage.map_coordinates(RX, [v, u], order=1, mode='nearest')
    SZ = BZ + ndimage.map_coordinates(RZ, [v, u], order=1, mode='nearest')
    si, sj = ii + SX / C, jj + SZ / C
    old = ndimage.map_coordinates(H, [sj, si], order=1, mode='nearest')
    r = lambda q, hi: np.clip(np.round(q), 0, hi - 1).astype(np.int64)
    lab, dry = lab0, far
    if lab0.any():
        q = ndimage.distance_transform_edt(lab0 == 0, return_indices=True, return_distances=False)
        shore = ndimage.map_coordinates(shore, [v, u], order=1, mode='nearest')
        lab = np.where(V > 0.0, np.where(shore < 0.0, lab0[q[0], q[1]][r(sj, n), r(si, n)], 0), lab0)
    wet = lab > 0
    if wet.any():
        dry, near = ndimage.distance_transform_edt(~wet, return_indices=True)
        dry = dry * C
    if m[1].any():
        d2 = ndimage.distance_transform_edt(~raster(H.shape, X[0, 0], Z[0, 0], _J['new'][m[1]])[0]) * C
    else:
        d2 = far
    w = V * smooth(RIVER_CLEAR[0], RIVER_CLEAR[1], d2) * smooth(24.0, 140.0, dry)
    G = roughened(gullied(G, X, Z, w), X, Z, w)
    # A LAKE KEEPS ITS SHORE: no ground under its level that was over it within four cells of it, nor beside its water, none over it in it
    if wet.any():
        lv = np.array([0.0] + _J['levels'], np.float32)
        L = lv[lab[near[0], near[1]]]
        rim = ~wet & (dry <= 4.5 * C) & (old > L) & (V > 0.0)
        G = np.where(rim, np.maximum(G, L + np.minimum(old - L, 0.4 + 0.02 * dry)), G)
        G = np.where(~wet & (dry <= 1.5 * C) & (old > L - 6.0) & (V > 0.0) & (d2 > 40.0), np.maximum(G, L + 0.3), G)
        # and no ditch behind it: the bakes held some lakes in with a wall one cell wide at the foot of a hill
        round_ = np.hypot(*np.mgrid[-5:6, -5:6]) < 5.4
        level = np.minimum(ndimage.grey_closing(G, footprint=round_, mode='nearest'), L + 0.3)
        G = np.where(~wet, G + np.maximum(level - G, 0.0) * smooth(0.0, 0.5, V) * smooth(100.0, 260.0, d2) * (1.0 - smooth(7.0 * C, 12.0 * C, dry)), G)
        G = np.where(wet & (V > 0.0), np.minimum(G, np.minimum(old, L - 0.05 - 0.02 * np.clip(-shore, 0.0, 60.0))), G)
    G = np.where(V > 0.0, G, H).astype(np.float32)
    s, past = slice(PAD, PAD + N + 1), slice(PAD - MEET, PAD + N + 1 + MEET)
    if full:
        return {'H': H, 'G': G, 'A': A, 'V': V, 'd': d2, 'wet': wet, 'was': lab0 > 0, 'X': X, 'Z': Z, 'SX': SX, 'SZ': SZ}
    # what lies on it, at its own cells of 32 m: read where the ground was, a class whole and the rest between four
    e = slice(PAD, PAD + N + 1, 2)
    fx, fz = (X[e, e] + SX[e, e] - x0) / (2 * C), (Z[e, e] + SZ[e, e] - z0) / (2 * C)
    here, moved = V[e, e] > 0.0, {}
    p, q = np.round(fx).astype(int), np.round(fz).astype(int)
    here &= np.asarray(_J['own'])[q, p] > 0
    k = lambda A: np.asarray(A[int(fz.min()) - 1:int(fz.max()) + 3, int(fx.min()) - 1:int(fx.max()) + 3])
    ox, oz = int(fx.min()) - 1, int(fz.min()) - 1
    for name in ('clim', 'wetness', 'terrace'):
        B = k(_J[name])
        B = B.reshape(B.shape[0], B.shape[1], -1)
        same = B[np.round((Z[e, e] - z0) / (2 * C)).astype(int) - oz, np.round((X[e, e] - x0) / (2 * C)).astype(int) - ox]
        whole = B[q - oz, p - ox]
        out = np.empty(same.shape, np.uint8)
        for c in range(B.shape[2]):
            if name == 'clim' and c in (2, 3, 4, 5, 6):       # the rock's class, and the beds' two leans, numbers of two bytes
                t = whole[..., c]
            else:
                t = np.round(ndimage.map_coordinates(B[..., c].astype(np.float32), [fz - oz, fx - ox], order=1, mode='nearest'))
                t = np.where(t > 127.0, 255.0, 0.0) if name == 'wetness' else t
            out[..., c] = np.where(here, t, same[..., c])
        moved[name] = out
    return {'G': G[past, past], 'lab': lab[s, s].astype(np.uint16), 'move': (float(np.abs(SX[s, s]).max()), float(np.abs(SZ[s, s]).max())),
            'clim': moved['clim'].tobytes(), 'wetness': moved['wetness'].tobytes(), 'terrace': moved['terrace'].tobytes()}


def _job(t):
    return t, natural(*t)


# ------------------------------------------------------------------------------------------------------------- the land's files
def _read(p):
    with open(p, 'rb') as f:
        return f.read()


def _write(p, data):
    """a file written to a temporary name and swapped in (never through a hard link another checkout shares)"""
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p + '.tmp', 'wb') as f:
        f.write(data)
    os.replace(p + '.tmp', p)


def index(folder=None):
    return json.loads(_read(os.path.join(folder or DRAWN, 'index.json')).decode('utf-8'))


def files_of(idx, folder):
    """the files of a drawn land this step rewrites, those there are"""
    out = ['wide_h.u16', 'wide_clim.bin'] + ['tiles/t_%d_%d_%s.z' % (i, j, s) for i, j in idx['tile']['list'] for s in 'hcwt']
    return [f for f in out if os.path.exists(os.path.join(folder, f))] + ['index.json']


def undo():
    """the land as the bakes left it, put back. Whether there was anything to put back"""
    if not os.path.exists(os.path.join(DRAWN, 'index.json')) or KEY not in index():
        return False
    if not os.path.exists(os.path.join(BEFORE, 'index.json')):
        raise SystemExit('%s says the land is natural, but the land as it was is not in %s: run the four bakes again' % (DRAWN, BEFORE))
    for f in files_of(index(BEFORE), BEFORE):
        _write(os.path.join(DRAWN, f), _read(os.path.join(BEFORE, f)))
    print('natural land: taken off, the drawn land is as its bakes left it', flush=True)
    return True


def keep():
    """the land as the bakes left it, kept, a whole drawn land of its own (the game draws it with
    --drawn-dir=res://data/xanadu-drawn-natural/before/)"""
    shutil.rmtree(BEFORE, ignore_errors=True)
    for f in os.listdir(DRAWN) + ['tiles/' + f for f in os.listdir(os.path.join(DRAWN, 'tiles'))]:
        if os.path.isfile(os.path.join(DRAWN, f)) and not f.endswith('.tmp'):
            _write(os.path.join(BEFORE, f), _read(os.path.join(DRAWN, f)))


def made():
    """was this step ever run on this machine?"""
    return os.path.exists(os.path.join(BEFORE, 'index.json'))


def around(main, argv, *where, which='xanadu'):
    """for the bakes: main(argv) on the land as its bakes left it, and this step again after it, where it was run before (in a process
    of its own: this module and the bakes set each other's names). A bake's checks read the land that was kept; where: each module's
    name for the drawn land's folder; which: the land (LANDS)"""
    land(which)
    if any(a in ('--check', '--plan') or a.startswith('--out=') for a in argv):
        if os.path.exists(os.path.join(DRAWN, 'index.json')) and KEY in index():
            for m, name in where:
                setattr(m, name, BEFORE)
        return main(argv)
    if undo():
        print('  (it is made natural again at the end; were this stopped, by bake_natural_land.py)', flush=True)
    r = main(argv)
    if made() and not r:
        subprocess.run([sys.executable, os.path.abspath(__file__), '--land=' + which], check=True)
    return r


def codes(H, lo, hi):
    return np.clip(np.round((np.asarray(H, np.float64) - lo) / (hi - lo) * 65535.0), 0, 65535).astype('<u2')


def _spline(t):
    return (1.0 - t) ** 3 / 6.0, (3.0 * t ** 3 - 6.0 * t * t + 4.0) / 6.0, (-3.0 * t ** 3 + 3.0 * t * t + 3.0 * t + 1.0) / 6.0, t ** 3 / 6.0


class Wide:
    """the drawn land's wide layer: heights at its posts, climate bytes at its cells"""

    def __init__(self, idx, folder):
        w = idx['wide']
        self.lo, self.hi = w.get('h_range') or idx['h_range']
        (nx, nz), self.cell = w['h']['n'], float(w['h']['cell'])
        (cx, cz), self.ccell = w['c']['n'], float(w['c']['cell'])
        self.x0, self.z0 = w['box'][0], w['box'][1]
        self.H = np.frombuffer(_read(os.path.join(folder, 'wide_h.u16')), '<u2').reshape(nz, nx) / 65535.0 * (self.hi - self.lo) + self.lo
        self.C = np.frombuffer(_read(os.path.join(folder, 'wide_clim.bin')), np.uint8).reshape(cz, cx, 10).copy()
        self.x, self.z = self.x0 + np.arange(nx) * self.cell, self.z0 + np.arange(nz) * self.cell
        self.xc, self.zc = self.x0 + np.arange(cx) * self.ccell, self.z0 + np.arange(cz) * self.ccell

    def at(self, x, z):
        """its ground over a grid of drawn x (columns) and z (rows), as the scene reads it (eh_region_ground.gd _wide: a cubic B-spline)"""
        def way(v, o, n):
            f = np.clip((np.atleast_1d(np.asarray(v, float)) - o) / self.cell, 0.0, n - 1.001)
            i = np.floor(f).astype(int)
            return [(np.clip(i - 1 + q, 0, n - 1), b) for q, b in enumerate(_spline(f - i))]
        nz, nx = self.H.shape
        cols = way(x, self.x0, nx)
        r0, r1 = min(k[0].min() for k in way(z, self.z0, nz)), max(k[0].max() for k in way(z, self.z0, nz)) + 1
        A = sum(self.H[r0:r1, i] * b for i, b in cols)
        return sum(A[i - r0] * b[:, None] for i, b in way(z, self.z0, nz))


# ------------------------------------------------------------------------------------------------------------- past the map's end
def _hr():
    """the High Rift bake's module: its upland, its zone, the map's end"""
    if 'hr' not in _J:
        argv, sys.argv = sys.argv, sys.argv[:1]
        if HERE not in sys.path:
            sys.path.insert(0, HERE)
        import bake_high_rift_expansion as HR
        sys.argv = argv
        _J['hr'] = HR
    return _J['hr']


def anew(x, z):
    """how much of the ground at drawn points was made without the grid already, 0 to 1: the High Rift's zone, in Greater Xanadu's land"""
    return _hr().anew(x, z, (600.0, 3000.0)) if LAND == 'xanadu' else np.zeros(np.shape(x))


def _left(x, z):
    """the scale model's pixels left to its nearest end, west, east or south"""
    HR = _hr()
    e, s = HR.map_left(x, z)
    return np.minimum(np.minimum(e, s), HR.map_left(x, z, west=True)[0])


def past_map_end(w):
    """the wide layer past the scale model's end, beside the tiles too: its rows flatten out as they run on and the upland rises on them
    (bake_high_rift_expansion.py past_end, which left 3 km round every tile somebody else had baked)"""
    HR = _hr()
    was, HR.beside_fixed = HR.beside_fixed, lambda X, Z, fx=None: np.full(np.shape(X), 1e9)
    try:
        HR.past_end(w.H, w.x, w.z, w.cell, True)
        F = np.concatenate([w.C[..., :3], w.C[..., 7:]], 2).astype(np.float32)
        B = np.ascontiguousarray(w.C[..., 3:7]).view('<i2').astype(np.float32)
        HR.past_end(F, w.xc, w.zc, w.ccell, False)
        HR.past_end(B, w.xc, w.zc, w.ccell, False)
    finally:
        HR.beside_fixed = was
    w.C[..., :3], w.C[..., 7:] = np.round(F[..., :3]).astype(np.uint8), np.round(F[..., 3:]).astype(np.uint8)
    w.C[..., 3:7] = np.ascontiguousarray(np.round(B).astype('<i2')).view(np.uint8).reshape(B.shape[:2] + (4,))


# ---------------------------------------------------------------------------------------------------------------- what stands
def places(idx):
    """every town and place of the drawn index: x, z, how far it reaches, its name"""
    return [(v[0], v[1], v[3], k) for k, v in idx['towns'].items()]


def hold(idx, x0, z0, shape):
    """how free the ground is, 0 to 1, on cells of 32 drawn metres: 0 under what stands and HOLD metres round it, for the wander and for
    what goes a few steps only"""
    st = json.loads(_read(STANDS).decode('utf-8'))
    q = 2.0 * C
    K = np.zeros(shape, bool)

    def box(a, b, c, d):
        i, j = max(0, int(math.floor((a - x0) / q))), max(0, int(math.floor((b - z0) / q)))
        K[j:max(j, int(math.ceil((d - z0) / q))) + 1, i:max(i, int(math.ceil((c - x0) / q))) + 1] = True

    def disc(x, z, r):
        i0, i1, j0, j1 = (int(v) for v in ((x - r - x0) // q, (x + r - x0) // q + 2, (z - r - z0) // q, (z + r - z0) // q + 2))
        i0, j0 = max(i0, 0), max(j0, 0)
        jj, ii = np.ogrid[j0:min(j1, shape[0]), i0:min(i1, shape[1])]
        K[j0:j1, i0:i1] |= (x0 + ii * q - x) ** 2 + (z0 + jj * q - z) ** 2 <= (r + q) ** 2

    def line(P, half):
        P = np.asarray(P, float)[:, :2]
        s = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        for d in np.arange(0.0, s[-1] + 1.0, q):
            disc(np.interp(d, s, P[:, 0]), np.interp(d, s, P[:, 1]), half)
    for b in st['boxes']:
        box(*b[:4])
    for d in st['discs']:
        disc(*d[:3])
    for ln in st['lines']:
        line(ln['pts'], ln['half'])
    for x, z, r, _k in places(idx):
        disc(x, z, r)
    b = st.get('river_box')                 # (the game sways a river in this box by how far along it is from its source: all of it stays)
    if b:
        box(*b)
        for r in idx['rivers']:
            P = np.asarray(r['pts'], float)
            if ((P[:, 0] > b[0]) & (P[:, 1] > b[1]) & (P[:, 0] < b[2]) & (P[:, 1] < b[3])).any():
                line(P, RIVER_HALF)
    for t in idx.get('routes') or idx.get('trails', []):       # (a trail on a line of its own is laid on what comes of this: trails_on)
        line(t['pts'], TRAIL_HALF)
    for x in ('se_expansion', 'west_expansion', 'high_rift_expansion'):
        for p in ((idx.get(x) or {}).get('pins') or {}).values():
            disc(p['drawn'][0], p['drawn'][1], PIN_R)
    for p in ((idx.get('se') or {}).get('stations') or {}).values():
        disc(p['drawn'][0], p['drawn'][1], PIN_R)
    if idx.get('abora'):
        a = idx['abora']
        disc(a['centre'][0], a['centre'][1], st['abora_r'])
    lava = (idx.get('west_expansion') or {}).get('lava')
    if lava:
        box(lava['x0'], lava['z0'], lava['x0'] + lava['nx'] * lava['cell'], lava['z0'] + lava['nz'] * lava['cell'])
    d = ndimage.distance_transform_edt(~K).astype(np.float32) * np.float32(q)
    return smooth(HOLD, HOLD + FADE, d).astype(np.float32), smooth(HOLD, HOLD + FADE_NEAR, d).astype(np.float32)


# ------------------------------------------------------------------------------------------------------------------ the rivers
def _along(P, step=8.0):
    s = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    n = max(2, int(round(s[-1] / step)) + 1)
    q = np.linspace(0.0, s[-1], n)
    return np.stack([np.interp(q, s, P[:, 0]), np.interp(q, s, P[:, 1])], 1), q


def _runs(R):
    """the rivers' runs joined up (a bake cuts a river at its tiles' edges, and each cuts it at its own points): lists of [record, from]"""
    from scipy.spatial import cKDTree
    pts = [np.asarray(r['pts'], float)[:, :2] for r in R]
    who = np.concatenate([np.full(len(p), k) for k, p in enumerate(pts)])
    at = np.concatenate([np.arange(len(p)) for p in pts])
    tree = cKDTree(np.concatenate(pts))
    then, first = {}, {}
    for k, p in enumerate(pts):
        for m in sorted(tree.query_ball_point(p[-1], 12.0), key=lambda m: np.hypot(*(tree.data[m] - p[-1]))):
            o, a = int(who[m]), int(at[m])
            if o != k and a < 5 and o not in first and np.hypot(*(p[-5:] - pts[o][0]).T).min() < 12.0:
                then[k], first[o] = o, k
                break
    out = []
    for k in range(len(R)):
        if k in first:
            continue
        c = [k]
        while c[-1] in then and then[c[-1]] not in c:
            c.append(then[c[-1]])
        out.append(c)
    done = {k for c in out for k in c}
    out += [[k] for k in range(len(R)) if k not in done]       # (a ring of runs, should there ever be one)
    return out, pts


def rivers(idx):
    """the rivers with their corners off, their straight reaches swaying, and bent with the ground (loose(x, z), bent(x, z)).
    Gives, for every point 8 m apart along them, where it is before the bend, how far back it was, where it is after, and its bed; and every
    record's own points moved"""
    from scipy.spatial import cKDTree
    R = idx['rivers']
    ch, pts = _runs(R)
    L = []
    for c in ch:
        P = pts[c[0]]
        for o in c[1:]:
            Q = pts[o]
            way = P[-1] - P[-2]
            m = np.nonzero((Q[:8] - P[-1]) @ way > 0.0)[0]
            P = np.concatenate([P, Q[int(m[0]) if len(m) else 1:]])
        P = P[np.concatenate([[True], np.hypot(*np.diff(P, axis=0).T) > 1e-6])]
        A, s = _along(P)
        k = EASE / max(s[1], 1e-6)
        m = min(len(A) - 1, int(4 * k) + 1)
        E = np.concatenate([2 * A[0] - A[1:m + 1][::-1], A, 2 * A[-1] - A[-m - 1:-1][::-1]])      # (turned over about its ends: they stay)
        B = ndimage.gaussian_filter1d(E, k, axis=0, mode='nearest')[m:m + len(A)]
        # its straight reaches sway, square to its way
        g = np.gradient(ndimage.gaussian_filter1d(B, 2 * k, axis=0, mode='nearest'), axis=0)
        g /= np.hypot(g[:, 0], g[:, 1])[:, None] + 1e-9
        u = smooth(0.0, SWAY_END, s) * smooth(0.0, SWAY_END, s[-1] - s)
        own = (int(round(A[0, 0] / 100.0)) * 7919 + int(round(A[0, 1] / 100.0)) * 104729) % 99991        # (by where it rises, not its place in the list)
        a = sum(far * noise(s, np.full(s.shape, 5000.0 * own), size, 9700 + seed) for size, far, seed in SWAY) * u
        L.append({'A': A, 's': s, 'off': B - A + np.stack([-g[:, 1], g[:, 0]], 1) * a[:, None], 'c': c})
    # where one ends on another, its end goes with the other's course there
    tree = cKDTree(np.concatenate([q['A'] for q in L]))
    who = np.concatenate([np.full(len(q['A']), k) for k, q in enumerate(L)])
    at = np.concatenate([np.arange(len(q['A'])) for q in L])
    ends = []
    for k, q in enumerate(L):
        for e in (0, -1):
            d, m = tree.query(q['A'][e], 60)
            m = [int(v) for u, v in zip(d, m) if u < 40.0 and who[v] != k]
            if m:
                ends.append((k, e, int(who[m[0]]), int(at[m[0]])))
    base = [q['off'].copy() for q in L]
    for _ in range(4):
        new = [b.copy() for b in base]
        for k, e, o, a in ends:
            s = L[k]['s']
            t = smooth(700.0, 0.0, (s if e == 0 else s[-1] - s)) * (1.0 if s[-1] > 700.0 else s[-1] / 700.0 + 1e-9)
            t = t / max(t[e], 1e-9)
            new[k] += t[:, None] * L[o]['off'][a]
        for q, n in zip(L, new):
            q['off'] = n
    out = {'eased': [], 'move': [], 'new': [], 'bed': [], 'line': [], 'cut': []}
    for o, q in enumerate(L):
        w = loose(q['A'][:, 0], q['A'][:, 1], 'near')
        q['off'] = q['off'] * w[:, None]
        P = q['A'] + q['off']
        g = P.copy()
        for _ in range(16):                 # (the place whose reading is this point: g + bent(g) = P)
            g += 0.75 * (P - g - bent(g[:, 0], g[:, 1]))
        g = np.where(np.abs(g - P) < 1e-9, P, g)
        q['new'] = g
        out['eased'].append(P)
        out['move'].append(np.concatenate([-q['off'], w[:, None]], 1))
        out['new'].append(g)
        out['line'].append(np.full(len(g), o))
        out['cut'].append(np.full(len(g), str(R[q['c'][0]]['id']).startswith('xd.river.')))      # (the game cuts these beds itself)
        own = cKDTree(q['A'])
        bed, n = np.full(len(g), np.nan), []
        for k in q['c']:
            m = own.query(pts[k])[1]
            n.append(np.round(pts[k] + (g - q['A'])[m], 1))
            bed[m] = R[k]['bed']
        ok = np.nonzero(~np.isnan(bed))[0]
        out['bed'].append(np.interp(np.arange(len(bed)), ok, bed[ok]))
        for k, p in zip(q['c'], n):
            still = np.abs(p - pts[k]).max(1) < 0.06
            p[still] = pts[k][still]
            out[k] = p
    return {k: np.concatenate(v) for k, v in out.items() if isinstance(k, str)}, [out[k] for k in range(len(R))]


def steepness(h):
    """how steeply a line falls about each of its points, 8 m apart: the most within 60 m"""
    return ndimage.maximum_filter1d(np.abs(np.gradient(ndimage.gaussian_filter1d(np.asarray(h, float), 2.0, mode='nearest'), 8.0)), 15, mode='nearest')


def rambled(G, lab, lines, tiled, x0, z0):
    """how far a point of a brook goes from where it was for its own small bends: a field, so that what meets in a point goes on meeting there. None
    where anything stands, by a lake, by a river whose bed the game cuts itself (the corridor's), where one falls steeply, nor at the land's side"""
    near = np.asarray(_J['near'], np.float32)
    nz, nx = near.shape
    no = ~tiled[:nz, :nx]
    L = lab[::2, ::2] > 0
    no[:L.shape[0], :L.shape[1]] |= L[:nz, :nx]
    P, fast = lines['new'], lines['cut'].astype(bool).copy()
    h = ndimage.map_coordinates(G, [(P[:, 1] - z0) / C, (P[:, 0] - x0) / C], order=1, mode='nearest')
    for o in np.unique(lines['line']):
        on = lines['line'] == o
        fast[on] |= steepness(h[on]) > STEEP[0]
    P = P[fast]
    no[np.clip(np.round((P[:, 1] - z0) / (2 * C)).astype(int), 0, nz - 1), np.clip(np.round((P[:, 0] - x0) / (2 * C)).astype(int), 0, nx - 1)] = True
    d = ndimage.distance_transform_edt(~no).astype(np.float32) * np.float32(2 * C) if no.any() else np.full(no.shape, 1e6, np.float32)
    F = smooth(0.0, 0.7, near) * smooth(40.0, 190.0, d)

    def by(x, z):
        far = ndimage.map_coordinates(F, [(z - z0) / (2 * C), (x - x0) / (2 * C)], order=1, mode='nearest')
        return np.stack([sum(a * noise(x, z, size, seed + k) for size, a, seed in MEANDER) for k in (0, 1)], -1) * far[:, None]
    return by


def channels(G, lab, lines, was, within, x0, z0):
    """the brooks' channels laid again round their lines, by how far a cell truly is from one. The bakes cut them cell by cell, a floor of three
    whole cells and a first step of 7 m: their banks ran in stairs or dead straight along the map's rows, and from a hill a row of even teeth stood
    along every brook. The floor is the old one's height, its edges wander, its banks rise at the bakes' own grade, gentler inside a bend and steeper
    outside, to the ground beside them, and what was cut and lies outside it now is filled to that. was: where each point of the lines lay. Not at a
    lake, a fall, a bed the game cuts itself, nor on what stands. How many cells moved, and by how much at one in 20"""
    from scipy.spatial import cKDTree
    P, who, cut = lines['new'], lines['line'], lines['cut'].astype(bool)
    nz, nx = G.shape
    half, more, grade, least = CHANNEL
    k = np.arange(-int(CHANNEL_TO[1] // C) - 1, int(CHANNEL_TO[1] // C) + 2)
    dj, di = (q.ravel() for q in np.meshgrid(k, k, indexing='ij'))
    got = []
    for o in np.unique(who[~cut]):
        on = who == o
        p, old = P[on], was[on]
        if len(p) < 6:
            continue
        i, j = np.round((p[:, 0] - x0) / C).astype(np.int64), np.round((p[:, 1] - z0) / C).astype(np.int64)
        e = np.unique(j * nx + i)
        r, c = ((e // nx)[:, None] + dj).ravel(), ((e % nx)[:, None] + di).ravel()
        ok = (r > 0) & (c > 0) & (r < nz - 1) & (c < nx - 1)
        q = np.unique(r[ok] * nx + c[ok])
        r, c = q // nx, q % nx
        X, Z = x0 + c * C, z0 + r * C
        # the foot of each cell on the line: on the piece before its nearest point or the one after
        n = cKDTree(p).query(np.stack([X, Z], 1))[1]
        foot = []
        for a in (np.clip(n - 1, 0, len(p) - 2), np.clip(n, 0, len(p) - 2)):
            v = p[a + 1] - p[a]
            t = np.clip(((X - p[a, 0]) * v[:, 0] + (Z - p[a, 1]) * v[:, 1]) / ((v ** 2).sum(1) + 1e-9), 0.0, 1.0)
            foot.append((np.hypot(X - p[a, 0] - t * v[:, 0], Z - p[a, 1] - t * v[:, 1]), a + t, v[:, 0] * (Z - p[a, 1]) - v[:, 1] * (X - p[a, 0])))
        d, s, side = (np.where(foot[1][0] < foot[0][0], u, w) for w, u in zip(*foot))
        past = [np.maximum((X - p[e, 0]) * v[0] + (Z - p[e, 1]) * v[1], 0.0) / 8.0 * at for e, v, at in
                ((0, p[0] - p[1], s <= 0.0), (-1, p[-1] - p[-2], s >= len(p) - 1.0))]      # (how far past its spring, or its end)
        ok = d < CHANNEL_TO[1]
        q, d, s, past, side = q[ok], d[ok], s[ok], (past[0] + past[1])[ok], np.where(side[ok] >= 0.0, 1.0, -1.0)
        at = np.arange(len(p), dtype=float)
        # its floor is the old one's: the ground on the old line (the game lays its water on the ground, whatever its record's bed says)
        a, b = max(int(j.min()) - 12, 0), max(int(i.min()) - 12, 0)
        W = np.asarray(G[a:int(j.max()) + 13, b:int(i.max()) + 13])
        over = lambda v: ndimage.map_coordinates(W, [(v[:, 1] - z0) / C - a, (v[:, 0] - x0) / C - b], order=1, mode='nearest')
        h = over(old)
        low = ndimage.gaussian_filter1d(ndimage.minimum_filter1d(h, 3, mode='nearest'), 1.5, mode='nearest')
        way = np.gradient(ndimage.gaussian_filter1d(p, 3.0, axis=0, mode='nearest'), axis=0)
        way /= np.hypot(way[:, 0], way[:, 1])[:, None] + 1e-9
        bow = np.gradient(way, axis=0) / 8.0
        turn = np.clip(ndimage.gaussian_filter1d(way[:, 0] * bow[:, 1] - way[:, 1] * bow[:, 0], 3.0, mode='nearest') * 160.0, -1.0, 1.0)      # (1: a bend of 160 m, to the side counted as 1)
        E, U = np.empty(len(q)), np.empty(len(q))
        for e in (1.0, -1.0):
            m = side == e
            w = np.clip(0.5 + 0.9 * (noise(p[:, 0] + 3100.0 * e, p[:, 1] - 1700.0 * e, 150.0, 9801) + 0.6 * noise(p[:, 0] + 900.0 * e, p[:, 1] + 2300.0 * e, 66.0, 9802)), 0.0, 1.0)
            g = grade * (1.0 - 0.45 * np.maximum(turn * e, 0.0) + 0.5 * np.maximum(-turn * e, 0.0))
            # the ground beside it on this hand, that its bank rises to: past the old channel and the new. How high that is, and over how far it
            # rises: a rounded foot and a rounded brow
            u = np.stack([over(old + e * f * np.stack([-way[:, 1], way[:, 0]], 1)) for f in (56.0, 72.0, 88.0)])
            u = ndimage.gaussian_filter1d(np.median(u, 0), 3.0, mode='nearest')
            up = np.maximum(u - low, 0.0)
            f = np.clip((d[m] - np.interp(s[m], at, half + more * w)) / np.interp(s[m], at, np.maximum(up / g, least * (0.8 + 0.5 * w[::-1]))), 0.0, 1.0)
            E[m] = np.interp(s[m], at, low) + np.interp(s[m], at, up) * f * f * (3.0 - 2.0 * f)
            U[m] = np.interp(s[m], at, u)
        got.append((q, E, U, d, (1.0 - smooth(*STEEP, np.interp(s, at, steepness(h)))) * (1.0 - smooth(0.0, 40.0, past))))
    if not got:
        return 0, 0.0
    q, E, U, d, t = (np.concatenate(v) for v in zip(*got))
    k = np.lexsort((E, q))                                              # (where two meet, the lower channel's)
    k = k[np.concatenate([[True], q[k][1:] != q[k][:-1]])]
    q, E, U, d, t = q[k], E[k], U[k], d[k], t[k]
    r, c = q // nx, q % nx
    X, Z = x0 + c * C, z0 + r * C
    t = t * (1.0 - smooth(CHANNEL_TO[0], CHANNEL_TO[1], d)) * smooth(0.0, 0.35, loose(X, Z, 'near', True)) * within(r, c)
    if cut.any():
        t = t * smooth(40.0, 90.0, cKDTree(P[cut]).query(np.stack([X, Z], 1))[0])
    wet = np.full(len(q), 1e6)
    for u in range(-5, 6):
        for v in range(-5, 6):
            on = lab[np.clip(r + u, 0, nz - 1), np.clip(c + v, 0, nx - 1)] > 0
            wet[on] = np.minimum(wet[on], math.hypot(u, v) * C)
    t = t * smooth(20.0, 72.0, wet)
    H = G[r, c].astype(np.float64)
    N = H + (E - H) * np.where((H > E) & (H > U) & (E > U - 0.3), 0.0, t)      # (past its brow the ground is what it was)
    G[r, c] = N
    m = np.abs(N - H) > 0.05
    return int(m.sum()), float(np.percentile(np.abs(N - H)[m], 95)) if m.any() else 0.0


def brooks(idx, G, lab, lines, runs, tiled, within, x0, z0):
    """A BROOK'S OWN BENDS, and its channel round it (rambled(), channels()): 100 m of brook are one pixel of the model, so it ran straight or in
    one wide curve from reach to reach, in a ditch as wide as a road. Every record's points go with the lines. The records' points, and how far
    half of the lines' went, one in 20, how many cells of ground moved, and by how much at one in 20"""
    was, own = lines['new'].copy(), ~lines['cut'].astype(bool)
    by = rambled(G, lab, lines, tiled, x0, z0)
    move = by(was[:, 0], was[:, 1]) * own[:, None]
    out = []
    for r, p in zip(idx['rivers'], runs):
        p = np.asarray(p, float)
        q = by(p[:, 0], p[:, 1]) if not str(r['id']).startswith('xd.river.') else np.zeros_like(p[:, :2])
        out.append(np.where(np.abs(q).max(1)[:, None] < 0.06, p[:, :2], np.round(p[:, :2] + q, 1)))
    lines['new'] = was + move
    d = np.hypot(*move[own].T)
    return out, (float(np.median(d)), float(np.percentile(d, 95))) + channels(G, lab, lines, was, within, x0, z0)


def bent(x, z):
    """how far from drawn points their ground is read, the bend alone"""
    X = [ndimage.map_coordinates(B, [(z - _J['z0']) / (4 * C), (x - _J['x0']) / (4 * C)], order=3, mode='nearest', prefilter=False) for B in _J['bend']]
    return np.stack(X, 1) * loose(x, z)[:, None]


def loose(x, z, what='hold', anew_too=False):
    """how free the ground is at drawn points: what stands, and what was made without the grid already (that a range may still be worn in)"""
    a = ndimage.map_coordinates(_J[what], [(z - _J['z0']) / (2 * C), (x - _J['x0']) / (2 * C)], order=1, mode='nearest')
    return a if anew_too else a * ndimage.map_coordinates(_J['free'], [(z - _J['z0']) / (8 * C), (x - _J['x0']) / (8 * C)], order=1, mode='nearest')


# ------------------------------------------------------------------------------------------------------------------ the lakes
def lakes_on(idx, S, x0, z0):
    """the lakes' water on the ground's cells, numbered from 1, and each number's name and level: the ground under a row's level within
    its box. Rows of one name and level are one water"""
    lab, name = np.zeros(S.shape, np.uint16), [None]
    num = {}
    for r in sorted(idx['lakes'], key=lambda r: r['level']):
        k = (str(r['id']).rsplit('.', 1)[0], float(r['level']))
        if k not in num:
            num[k] = len(name)
            name.append(k)
        b = r['box']
        i0, i1 = int(math.ceil((b[0] - x0) / C)), int(math.floor((b[2] - x0) / C)) + 1
        j0, j1 = int(math.ceil((b[1] - z0) / C)), int(math.floor((b[3] - z0) / C)) + 1
        W = lab[j0:j1, i0:i1]
        W[(S[j0:j1, i0:i1] < k[1] + 0.02) & (W == 0)] = num[k]
    return lab, name


def ponds(lab0, lab, S, G, name, x0, z0):
    """a water so small that too little of it came through to draw (a few cells) is set where its place went, as it was: how far each went"""
    old, new = ndimage.find_objects(lab0, max_label=len(name) - 1), ndimage.find_objects(lab, max_label=len(name) - 1)
    put = {}
    for k in range(1, len(name)):
        if old[k - 1] is None or (new[k - 1] is not None and np.bincount(ndimage.label(lab[new[k - 1]] == k)[0].ravel())[1:].max() >= 4):
            continue
        if old[k - 1] == new[k - 1] and np.array_equal(lab0[old[k - 1]] == k, lab[old[k - 1]] == k):
            continue
        j, i = (v + s.start for v, s in zip(np.nonzero(lab0[old[k - 1]] == k), old[k - 1]))
        c = np.array([[x0 + i.mean() * C, z0 + j.mean() * C]])
        p = c
        for _ in range(4):
            p = c - bent(p[:, 0], p[:, 1])
        di, dj = (int(round(v / C)) for v in (p - c)[0])
        q, r = j + dj, i + di
        ok = (lab[q, r] == 0) | (lab[q, r] == k)
        lab[q[ok], r[ok]] = k
        G[q[ok], r[ok]] = np.minimum(S[j[ok], i[ok]], name[k][1] - 0.3)
        for a in (-1, 0, 1):
            for b in (-1, 0, 1):
                dry = lab[q + a, r + b] == 0
                G[(q + a)[dry], (r + b)[dry]] = np.maximum(G[(q + a)[dry], (r + b)[dry]], name[k][1] + 0.3)
        put[k] = (di * C, dj * C)
    return put


def banked(w, S, lab, name, T, i0, j0):
    """where a lake runs off the land's open side and the wide layer past it is lower than its water, the wide layer gets a bank there, down to
    its own ground within a few hundred metres. How many metres of shore"""
    n = 0
    X, Z = np.meshgrid(w.x, w.z)
    for i, j in sorted(T):
        for di, dj in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            if (i + di, j + dj) in T:
                continue
            r, c = (j - j0) * N + EDGE + (np.arange(N + 1) if di else N * (dj > 0)), (i - i0) * N + EDGE + (np.arange(N + 1) if dj else N * (di > 0))
            L = lab[r, c]
            for k in np.unique(L[L > 0]):
                at = np.nonzero(L == k)[0] * C
                x, z = i * TILE + (TILE * (di > 0) if di else at), j * TILE + (TILE * (dj > 0) if dj else at)
                P = np.stack(np.broadcast_arrays(x, z), 1)
                d = np.full(X.shape, 1e6)
                s = (X > P[:, 0].min() - 1500.0) & (X < P[:, 0].max() + 1500.0) & (Z > P[:, 1].min() - 1500.0) & (Z < P[:, 1].max() + 1500.0)
                s &= (X - P[0, 0]) * di + (Z - P[0, 1]) * dj >= -1.0           # (past the side)
                d[s] = np.sqrt(((np.stack([X[s], Z[s]], 1)[:, None] - P[None, ::4]) ** 2).sum(-1).min(1))
                deep = max(0.0, name[k][1] - float(np.median(S[r, c][L == k])))        # (the wide layer reads its posts smoothed: the bed's too)
                up = name[k][1] + 5.0 + 2.5 * noise(X, Z, 700.0, 9605) + 0.3 * deep - 0.45 * np.maximum(d - 190.0, 0.0)
                new = np.where(d < 1e5, np.maximum(w.H, up), w.H)
                n += len(at) * int(C) if (new > w.H + 1.0).any() else 0
                w.H = new.astype(w.H.dtype)
    return n


def ways(L, k, x0, z0, lines):
    """the rivers by a lake k of a window L, by what they are to it: cells' distances from where one comes in (and 40 m on in its water), from
    those that only pass by, from where one leaves (120 m of its water, and as far as 240 m on), from where one is out of its water for a few
    steps and in it again, and from all of those that run through. The game cuts the corridor's own beds, sills and all: where those leave
    counts as where they come in"""
    P, who = lines['new'], lines['line']
    j, i = np.round((P[:, 1] - z0) / C).astype(int), np.round((P[:, 0] - x0) / C).astype(int)
    at = np.nonzero((i >= 0) & (j >= 0) & (i < L.shape[1]) & (j < L.shape[0]))[0]
    A = [np.zeros(L.shape, bool) for _ in range(5)]
    for r in np.split(at, np.nonzero((np.diff(at) > 1) | (np.diff(who[at]) != 0))[0] + 1) if len(at) else []:
        wet = np.concatenate([[False], L[j[r], i[r]] == k, [False]])
        e = np.nonzero(np.diff(wet.astype(np.int8)))[0]
        e = [list(v) for v in zip(e[::2], e[1::2])]
        q, again = e[:1], []
        for v in e[1:]:                              # (out of its water for 160 m and in again: one water)
            if v[0] - q[-1][1] <= 20:
                again.append((q[-1][1], v[0]))
                q[-1][1] = v[1]
            else:
                q.append(v)
        q = [v for v in q if v[1] - v[0] >= 6]       # (48 m of its water: a corner cut, no way through)
        what = np.full(len(r), 0 if q else 1)
        for v in q:
            what[v[0] + 5:v[1] - (5 if lines['cut'][r[0]] else 0)] = 4
        for v in again if q else []:
            what[v[0]:v[1]] = 3
        if not lines['cut'][r[0]]:
            for v in q:
                if v[1] < len(r):
                    what[max(v[1] - 15, 0):v[1] + 30] = 2
        for t in range(4):
            A[t][j[r[what == t]], i[r[what == t]]] = True
        if q:
            A[4][j[r], i[r]] = True
    return [ndimage.distance_transform_edt(~a) * C if a.any() else np.full(L.shape, 1e6) for a in A]


def walled(H, L, W, lv):
    """the foot of a wall behind a lake's rim: a drop of one cell with nearly level ground over it and under it, as the model's pixels left it, no
    further than BEHIND[0] cells from the water W and at least BEHIND[2] cells long"""
    A = np.zeros(H.shape, bool)
    near = ndimage.distance_transform_edt(~W) <= BEHIND[0]
    for h, a in ((H, A), (H.T, A.T)):
        d = np.diff(h, axis=0)                                     # from one row to the next
        e = np.zeros(d.shape, bool)
        e[1:-1] = np.maximum(np.abs(d[:-2]), np.abs(d[2:])) < 0.35 * np.abs(d[1:-1])
        a[1:] |= e & (d < -BEHIND[1]) & (h[:-1] > lv - 0.5)
        a[:-1] |= e & (d > BEHIND[1]) & (h[1:] > lv - 0.5)
    A &= (L == 0) & near
    n, k = ndimage.label(A, np.ones((3, 3), bool))
    return (np.bincount(n.ravel(), minlength=k + 1) >= BEHIND[2])[n] & A


def lips(G, lab, name, but, lines, x0, z0, within, w=None):
    """A LAKE'S LIP. The scale model holds a lake by its pixels, at the head of a gorge by nothing else, and there its water ended in the air
    in a ruled line, up to 300 m over the ground beside it. It gets a lip of rock there: a crest that wanders, a few metres over the water,
    down into the lake on the one side and falling away in gullies on the other to the ground that is there. At the land's open side (with the
    wide layer w drawn past it) it is a shore. A river that runs through it leaves over a sill a little under the water and falls to its bed from
    there; beside a gorge that only passes by the lip stands in the lake, and the gorge stays as it is. What stands holds its ground (but: the
    ponds left as they were): over a drop there the water goes back out of the held ground, and its lip stands at the edge. How many lakes, how
    many cells came dry"""
    lakes, n = 0, 0
    ring = np.ones((3, 3), bool)
    for k, b in enumerate(ndimage.find_objects(lab, max_label=len(name) - 1), start=1):
        if b is None or k in but:
            continue
        s = tuple(slice(max(q.start - 40, 0), min(q.stop + 40, m)) for q, m in zip(b, lab.shape))
        L, H, lv = lab[s], np.array(G[s]), name[k][1]
        r, c = np.arange(s[0].start, s[0].stop), np.arange(s[1].start, s[1].stop)
        own = within(r[:, None], c[None, :])
        W = L == k
        by = ndimage.binary_dilation(W) & (L == 0)
        thin = lambda L, H: ndimage.binary_dilation(L == k, ring, 2) & (L == 0) & own & (H < lv + RIM) & ndimage.binary_dilation((L != k) & (H < lv - 1.0), ring)
        if not (by & ((H < lv - 0.3) & own | ~own & (w is not None)) | thin(L, H)).any():
            continue
        X, Z = np.meshgrid(x0 + c * C, z0 + r * C)
        bed, past_, out_, in_, all_ = ways(L, k, X[0, 0], Z[0, 0], lines)
        off = ndimage.map_coordinates(_J['near'], [(Z - z0) / (2 * C), (X - x0) / (2 * C)], order=1, mode='nearest')
        was, old = L > 0, H
        # the rivers that pass by keep their gorges: water that lay over one is none; one that is in the water, out and in again is in it
        L = np.where(W & (past_ < 20.0) & (off > 0.0), 0, L).astype(lab.dtype)
        L = np.where((in_ < 26.0) & (L == 0) & (H < lv - 0.02) & own, k, L).astype(lab.dtype)
        mine = L == k
        free = smooth(0.0, 0.02, off) * smooth(40.0, 72.0, bed) * np.where(mine, 1.0, smooth(28.0, 64.0, past_))
        gorge = (L == 0) & own & (H < lv - 0.3) & (off > 0.0) & (bed > 3.5 * C) & (free < 0.5)
        L = np.where((L == k) & (free > 0.0) & ndimage.binary_dilation(gorge, ring), 0, L).astype(lab.dtype)
        crest = lv + np.maximum(LIP[0] + LIP[1] * noise(X, Z, 230.0, 9601), 0.9)
        into, out = 36.0 + 36.0 * noise(X, Z, 170.0, 9602), np.maximum(OUT[0] + OUT[1] * noise(X, Z, 260.0, 9603) + OUT[2] * noise(X, Z, 90.0, 9607), 8.0)
        fall = LIP[3] + 0.15 * noise(X, Z, 340.0, 9604)
        gap = smooth(56.0, 18.0, out_)                              # where a river leaves: its sill, and further out before it falls
        crest = crest + (lv - SILL[0] - crest) * gap
        out, fall = np.maximum(out, SILL[2] * smooth(88.0, 40.0, out_)), fall + (SILL[1] - fall) * smooth(88.0, 40.0, out_)
        if w is not None and not own.all():                        # the shore at the land's open side, from the wide layer's ground there
            past = by & ~own
            if past.any():
                d, side = ndimage.distance_transform_edt(~past) * C, ndimage.distance_transform_edt(own) * C - C
                far = 40.0 + 90.0 * smooth(-0.7, 0.7, noise(X, Z, 420.0, 9606)) + 0.5 * into
                e = w.at(x0 + c * C, z0 + r * C)
                up = e + (crest - e) * smooth(0.0, 64.0, side) - LIP[2] * np.maximum(d - far, 0.0)
                H = np.where(W, H + (np.maximum(up, H) - H) * np.where(side < 1.0, 1.0, free), H).astype(np.float32)
                L = np.where((L == k) & (H >= lv + 0.02), 0, L).astype(lab.dtype)
        drop = by & own & (H < lv - RUN_ON[1]) & (off < 0.1) & (all_ > 3.5 * C)
        if drop.any():
            part = ndimage.label((L == k) & (off <= 0.0))[0]
            L = np.where(np.isin(part, np.setdiff1d(part[ndimage.binary_dilation(drop)], [0])), 0, L).astype(lab.dtype)
            free = np.maximum(free, smooth(0.0, 0.01, off) * smooth(40.0, 72.0, bed) * smooth(420.0, 260.0, ndimage.distance_transform_edt(~drop) * C) *
                              np.where(mine, 1.0, smooth(28.0, 64.0, past_)))
            held = (L == 0) & own & (free <= 0.0) & (H < lv - RUN_ON[1]) & (all_ > 3.5 * C)
            L = np.where((L == k) & (free > 0.0) & ndimage.binary_dilation(held), 0, L).astype(lab.dtype)      # (the lip's own seat, beside it)
        for _ in range(3):
            W = L == k
            low = ndimage.binary_dilation(W, ring) & (H < np.minimum(lv - 0.3, crest - 0.2)) | walled(H, L, W, lv)
            low &= (L == 0) & (bed > 3.5 * C) & (free > 0.0) & own
            if not low.any():
                break
            half = ndimage.maximum_filter(ndimage.distance_transform_edt(W), 7) * C           # (a narrow water keeps half its width)
            d = ndimage.distance_transform_edt(~low) * C
            up = np.where(W, crest - LIP[2] * np.maximum(d - np.minimum(into, 0.5 * half - 8.0), 0.0), crest - fall * np.maximum(d - out, 0.0))
            H = np.where((W | (L == 0)) & own, H + (np.maximum(up, H) - H) * free, H).astype(np.float32)
            L = np.where(W & (H >= lv + 0.02), 0, L).astype(lab.dtype)
        up = H - old
        if up.max() > 12.0:
            dry = ndimage.distance_transform_edt(L == 0) * C
            H = np.where(L == 0, H + (roughened(gullied(H, X, Z, np.ones(H.shape, np.float32)), X, Z, np.ones(H.shape, np.float32)) - H) *
                         smooth(2.0, 14.0, ndimage.gaussian_filter(up, 1.5)) * smooth(24.0, 100.0, dry) * free, H).astype(np.float32)
        # no chink in it, and nowhere thinner than two cells where the ground falls away behind: the game floods in steps of up to a cell
        H = np.where(thin(L, H) & (off > 0.0) & (bed > 3.5 * C) & (out_ > 40.0) & (past_ > 28.0), lv + RIM, H).astype(np.float32)
        G[s], lab[s] = H, L
        lakes, n = lakes + 1, n + int((was & (L == 0)).sum())
    return lakes, n


def run_on(G, lab, name, but, lines, x0, z0, within):
    """WATER THAT ENDED ON HELD GROUND. A lake that ended in a ruled line where something stands got no lip there (no ground may move). The
    hollow it lies in mostly has a shore of its own a few steps on: the water goes on to that, where it is near and the water no deeper than a
    few metres. And where a river comes in lower than its lake the water stands up its valley as far as the ground lets it (half as much again as
    the lake has, at most). How many lakes, how many cells more"""
    lakes, n = 0, 0
    R = lines['new']
    for k, b in enumerate(ndimage.find_objects(lab, max_label=len(name) - 1), start=1):
        if b is None or k in but:
            continue
        s = tuple(slice(max(q.start - 80, 0), min(q.stop + 80, m)) for q, m in zip(b, lab.shape))
        L, H, lv = lab[s], G[s], name[k][1]
        r, c = np.arange(s[0].start, s[0].stop), np.arange(s[1].start, s[1].stop)
        W, low = L == k, (L == 0) & (H < lv - 0.02) & within(r[:, None], c[None, :])
        by = ndimage.binary_dilation(W) & low & (H < lv - 0.3)
        if not by.any():
            continue
        on = raster(L.shape, x0 + c[0] * C, z0 + r[0] * C, R)[0]
        bed = ndimage.distance_transform_edt(~on) * C if on.any() else np.full(L.shape, 1e6)
        low &= bed > 3.5 * C
        part, d = ndimage.label(low)[0], ndimage.distance_transform_edt(~W) * C
        more = 0
        for q in np.setdiff1d(part[by & low], [0]):
            p = part == q
            rim = ndimage.binary_dilation(p) & ~p & ~W
            if d[p].max() <= RUN_ON[0] and lv - H[p].min() <= RUN_ON[1] and not (rim & (H < lv - 0.5) & (d > 1.5 * C)).any():
                L[p] = k                        # (a view of lab)
                more += int(p.sum())
        held = _J['near'][np.ix_(r // 2, c // 2)] <= 0.0
        part = ndimage.label((L == 0) & (H < lv - 0.02) & (d <= RUN_ON[2] + C))[0]
        mouth = ways(L, k, x0 + c[0] * C, z0 + r[0] * C, lines)[0] < 24.0
        for q in np.setdiff1d(part[by & mouth], [0]) if not name[k][0].startswith('xd.') else []:      # (the game cuts the corridor's own beds)
            p = part == q
            if d[p].max() <= RUN_ON[2] and 2 * p.sum() <= W.sum() and within(r[:, None], c[None, :])[p].all() and not held[p].any() and not (ndimage.binary_dilation(p) & (L > 0) & (L != k)).any():
                L[p] = k
                more += int(p.sum())
        lakes, n = lakes + (more > 0), n + more
    return lakes, n


def cut_as(boxes, x0, z0, band):
    """where a piece of water's rows were counted from before (cells from z0), so that where nothing moved the rows are the same: a row
    begins half a cell before its first one, but the topmost, which reaches further"""
    b = np.array(boxes)

    def first(sl):
        near = (b[:, 0] < x0 + sl[1].stop * C) & (b[:, 2] > x0 + sl[1].start * C) & (b[:, 1] < z0 + sl[0].stop * C) & (b[:, 3] > z0 + sl[0].start * C)
        top = (b[near, 1] - z0) / C + 0.5
        top = np.rint(top[np.abs(top - np.rint(top)) < 0.1]).astype(int)
        return int(np.bincount(top % band).argmax()) if len(top) else sl[0].start
    return first


def falling(lab, G, name, boxes, beck):
    """the ground by the lakes that is under a lake's level and none of its water, and falls away from there: a row must not touch it by a hair,
    for the game's flood would run on over it"""
    deep = np.zeros(lab.shape, bool)
    for k, b in enumerate(boxes, start=1):
        if b is None:
            continue
        s = tuple(slice(max(q.start - 12, 0), q.stop + 12) for q in b)
        part, n = ndimage.label((lab[s] == 0) & (G[s] < name[k][1] - 0.02) & ~beck[s])
        if n:
            deep[s] |= np.concatenate([[False], np.atleast_1d(ndimage.minimum(G[s], part, np.arange(1, n + 1))) < name[k][1] - 1.0])[part]
    return deep


def dry_held(r, k, lab0, lab, G, beck, deep, x0, z0):
    """a row that would lay water on ground under its level that is none of its lake (a hollow beside it, behind its lip or on what is held)
    as its own cells' lines; any other as it is"""
    b = r['box']
    i, j = np.arange(math.ceil((b[0] - x0) / C), math.floor((b[2] - x0) / C) + 1), np.arange(math.ceil((b[1] - z0) / C), math.floor((b[3] - z0) / C) + 1)
    s = np.ix_(j, i)
    low = (G[s] < r['level'] - 0.3) & ~beck[s] | (G[s] < r['level'] - 0.02) & deep[s]
    held = (G[s] < r['level'] + 0.02) & (lab0[s] == 0) & (_J['near'][np.ix_(j // 2, i // 2)] == 0.0)
    if not ((lab[s] == 0) & (low | held)).any():
        return [r]
    return own_lines(r, k, lab, x0, z0)


def own_lines(r, k, lab, x0, z0):
    """a row as its own cells' lines"""
    b = r['box']
    i, j = np.arange(math.ceil((b[0] - x0) / C), math.floor((b[2] - x0) / C) + 1), np.arange(math.ceil((b[1] - z0) / C), math.floor((b[3] - z0) / C) + 1)
    out = []
    for q, wet in zip(j, lab[np.ix_(j, i)] == k):
        e = np.flatnonzero(np.diff(np.concatenate([[False], wet, [False]]).astype(np.int8)))
        for a, c in zip(e[::2], e[1::2]):
            box = [x0 + (i[0] + a - 0.5) * C, z0 + (q - 0.5) * C, x0 + (i[0] + c - 0.5) * C, z0 + (q + 0.5) * C]
            out.append(dict(r, box=box, x=0.5 * (box[0] + box[2]), z=0.5 * (box[1] + box[3])))
    return out


def to_rim(r, k, lab, G, deep, x0, z0, plain=False):
    """A ROW ENDS ON ITS RIM. It reached half a cell past its last water; where a rim ends there the ground beyond it fell into its box, and the
    game, which floods from any ground under the level in a row, laid a strip of water along outside the rim. Such a side is drawn in to the
    rim; where the lake's water goes on past that side somewhere else, None: the row is laid as its own cells' lines instead. And a lake that
    is drawn by its rows (plain: too large for a sheet, which finds its own shore) stood in the air before a steep bank further off than half a
    cell: its side goes on to where the bank comes up through the water"""
    b, lv = list(r['box']), r['level']
    for q in range(4):                               # its west, north, east and south side
        x, way = q % 2 == 0, 1 if q > 1 else -1
        e, o = (b[q] - (x0 if x else z0)) / C, z0 if x else x0
        i = math.floor(e) if way > 0 else math.ceil(e)
        s = slice(max(math.floor((b[1 if x else 0] - o) / C), 0), math.ceil((b[3 if x else 2] - o) / C) + 1)
        if not 0 <= i + way < G.shape[1 if x else 0]:
            continue
        h, g, u, v, _, away = (A[s, n] if x else A[n, s] for A in (G, lab, deep) for n in (i, i + way))
        m = (u != k) & (v != k) & (h >= lv) & (g < np.where(away, lv - 0.02, lv - 0.3))
        t = max(float(((h[m] - lv) / (h[m] - g[m])).min()) - 0.05, 0.0) if m.any() else 1.0
        m = (u == k) & (v != k) & (g >= lv) & (h < lv)
        far = min(float(((lv - h[m]) / (g[m] - h[m])).max()) + 0.02, 1.0) if plain and m.any() else 0.0
        if t < abs(e - i):
            if ((u == k) & (v == k)).any():
                return None
            b[q] = round((x0 if x else z0) + (i + way * t) * C, 1)
        elif far > abs(e - i):
            b[q] = round((x0 if x else z0) + (i + way * min(far, t)) * C, 1)
    return r if b == list(r['box']) else dict(r, box=b, x=round(0.5 * (b[0] + b[2]), 1), z=round(0.5 * (b[1] + b[3]), 1))


def on_water(r, k, lab, G, x0, z0):
    """a row with dry land under its middle (a round shore lies slantwise in its box) drawn in to its own water and a cell round it; if that is not
    enough, cut in two across and each half so: whoever asks where a lake is takes its rows' middles"""
    b = r['box']
    v, u = (r['z'] - z0) / C, (r['x'] - x0) / C
    a, c = int(v), int(u)
    if ndimage.map_coordinates(G[a:a + 2, c:c + 2], [[v - a], [u - c]], order=1)[0] <= r['level'] + 0.5:
        return [r]
    i, j = np.arange(math.ceil((b[0] - x0) / C), math.floor((b[2] - x0) / C) + 1), np.arange(math.ceil((b[1] - z0) / C), math.floor((b[3] - z0) / C) + 1)
    wet = lab[np.ix_(j, i)] == k
    if not wet.any():
        return []
    of = lambda q: dict(r, box=q, x=0.5 * (q[0] + q[2]), z=0.5 * (q[1] + q[3]))
    u, v = np.flatnonzero(wet.any(0)), np.flatnonzero(wet.any(1))
    i, j = i[max(u[0] - 1, 0):u[-1] + 2], j[max(v[0] - 1, 0):v[-1] + 2]
    q = [max(b[0], x0 + (i[0] - 0.5) * C), max(b[1], z0 + (j[0] - 0.5) * C), min(b[2], x0 + (i[-1] + 0.5) * C), min(b[3], z0 + (j[-1] + 0.5) * C)]
    if q != b:
        return on_water(of(q), k, lab, G, x0, z0)
    w = int(b[3] - b[1] > b[2] - b[0])
    n = (i, j)[w]
    if len(n) < 2:
        return [r]
    cut = (x0, z0)[w] + (n[len(n) // 2] - 0.5) * C
    return [p for s in (w + 2, w) for p in on_water(of([cut if t == s else e for t, e in enumerate(b)]), k, lab, G, x0, z0)]


def lake_rows(idx, lab0, lab, G, name, put, R, x0, z0):
    """the rows of the lakes that moved made anew by the drawn bake's rule (bake_drawn_ground.py lake_rows), those that did not as they were,
    a pond's (put) as they were where it went"""
    of = lambda k: [r for r in idx['lakes'] if (str(r['id']).rsplit('.', 1)[0], float(r['level'])) == name[k]]
    BD = _hr().BD
    beck = ndimage.binary_dilation(raster(lab.shape, x0, z0, R)[0], iterations=3)
    old, new = ndimage.find_objects(lab0, max_label=len(name) - 1), ndimage.find_objects(lab, max_label=len(name) - 1)
    deep = falling(lab, G, name, new, beck)
    keep_, again = [], []
    for k in range(1, len(name)):
        a, b = old[k - 1], new[k - 1]
        if a is None:            # (another's water by a second name: two bakes have it. Its rows stay where that water did)
            box = [(slice(int((v[1] - z0) // C), int((v[3] - z0) // C) + 2), slice(int((v[0] - x0) // C), int((v[2] - x0) // C) + 2)) for v in (r['box'] for r in of(k))]
            if all(np.array_equal(lab0[s], lab[s]) for s in box):
                keep_.append(name[k])
        elif a == b and np.array_equal(lab0[a] == k, lab[a] == k):
            keep_.append(name[k])
        else:
            again.append(k)
    rows = [r for r in idx['lakes'] if (str(r['id']).rsplit('.', 1)[0], float(r['level'])) in set(keep_)]
    used, lost = {}, []
    for r in rows:
        used.setdefault(str(r['id']).rsplit('.', 1)[0], set()).add(int(str(r['id']).rsplit('.', 1)[1]))
    for k in again:
        if k in put:
            rows += [dict(r, box=[r['box'][0] + put[k][0], r['box'][1] + put[k][1], r['box'][2] + put[k][0], r['box'][3] + put[k][1]]) for r in of(k)]
            continue
        if new[k - 1] is None:
            lost.append(name[k])
            continue
        (a, b), m = new[k - 1], 12
        j, i = max(a.start - m, 0), max(b.start - m, 0)
        s = (slice(j, a.stop + m), slice(i, b.stop + m))

        class D:
            pass
        D.wet, D.H, D.cell, D.s0, D.t0 = lab[s] == k, G[s], C, x0 + i * C, z0 + j * C
        D.L = np.full(D.wet.shape, name[k][1])
        got = BD.lake_rows(D, cut_as([r['box'] for r in of(k)], D.s0, D.t0, int(round(BD.LAKE_BAND / C))))
        if not got:
            lost.append(name[k])
        u, n = used.setdefault(name[k][0], set()), 0
        for r in [w for r in got for v in dry_held(r, k, lab0, lab, G, beck, deep, x0, z0) for w in on_water(v, k, lab, G, x0, z0)]:
            while n in u:
                n += 1
            u.add(n)
            rows.append(dict(r, id='%s.%d' % (name[k][0], n), level=name[k][1]))
    num, out, area = {n: k for k, n in enumerate(name) if n}, [], {}
    fam = lambda r: '.'.join(str(r['id']).split('.')[:3])
    for r in rows:
        b = r['box']
        area[fam(r)] = area.get(fam(r), 0.0) + (b[2] - b[0]) * (b[3] - b[1])
    for r in rows:
        key = str(r['id']).rsplit('.', 1)[0]
        k = num[key, float(r['level'])]
        plain = LAND == 'se-basins' or area[fam(r)] > SHEET.get(key[:3], SHEET['']) and not key.startswith('xd.')
        q = to_rim(r, k, lab, G, deep, x0, z0, plain)
        for n, v in enumerate([q] if q else own_lines(r, k, lab, x0, z0)):
            if n:
                used[key].add(max(used[key]) + 1)
                v = dict(v, id='%s.%d' % (key, max(used[key])))
            out.append(q or to_rim(v, k, lab, G, deep, x0, z0, plain) or v)
    return out, len(again), lost


def spills(idx, G, x0, z0, near):
    """THE GAME'S OWN WATER (xa_region_ground.gd _sheet_index, _sheet_cell, _lake_sheet): it floods a lake from its rows over any ground under its
    level, as far as 40 m past them, in steps of some metres; a large lake is its rows as they are. Metres of its edge where that water ends
    and the ground beyond it lies over 1.5 m lower: [all of it, what is neither on held ground nor at a river that runs out there nor the
    corridor's (whose beds the game cuts itself)], and that by lakes"""
    from scipy.spatial import cKDTree
    fam = {}
    for r in idx['lakes']:
        q = str(r['id']).split('.')
        if r.get('model_lake') and len(q) > 3:
            fam.setdefault('.'.join(q[:3]), {}).setdefault(round(float(r['level']), 2), []).append(r['box'])
    all_ = np.array([b + [lv] for v in fam.values() for lv, B in v.items() for b in map(list, B)], float)
    whose = np.repeat(np.arange(sum(map(len, fam.values()))), [len(B) for v in fam.values() for B in v.values()])
    line = np.concatenate([_along(np.asarray(r['pts'], float)[:, :2])[0] for r in idx['rivers']])
    n, total, bad = -1, [0.0, 0.0], {}
    for key, v in fam.items():
        for lv, B in v.items():
            n, B = n + 1, np.array(B, float)
            a, c, e, g = B[:, 0].min(), B[:, 1].min(), B[:, 2].max(), B[:, 3].max()
            wide, area = key.startswith('gxw.'), ((B[:, 2] - B[:, 0]) * (B[:, 3] - B[:, 1])).sum()
            q = 16.0 if wide and area > 5.0e6 else min(max(max(e - a, g - c) / 160.0, 4.0), 10.0)
            sheet = (len(v) == 1 and area <= SHEET['gxw' if wide else ''] and (e - a + 80.0) * (g - c + 80.0) / q ** 2 <= 1.6e6 and
                     ((B[:, 2] - B[:, 0] + 80.0) * (B[:, 3] - B[:, 1] + 80.0)).sum() / q ** 2 <= 2.5e5)
            q, over = q if sheet else 8.0, 40.0 if sheet else 0.0
            x, z = a - over - q + (np.arange(math.ceil((e - a + 2 * over) / q) + 2) + 0.5) * q, c - over - q + (np.arange(math.ceil((g - c + 2 * over) / q) + 2) + 0.5) * q
            H = ndimage.map_coordinates(G, np.meshgrid((z - z0) / C, (x - x0) / C, indexing='ij'), order=1, mode='nearest')
            into, reach = np.zeros(H.shape, bool), np.zeros(H.shape, bool)
            for b in B:
                for m, o in ((into, 0.0), (reach, over)):
                    m[np.searchsorted(z, b[1] - o):np.searchsorted(z, b[3] + o), np.searchsorted(x, b[0] - o):np.searchsorted(x, b[2] + o)] = True
            part = ndimage.label((H < lv) & reach)[0]
            wet = np.isin(part, np.setdiff1d(part[into & reach], [0]))
            fall = np.zeros(H.shape, np.float32)
            for ax, s in ((0, 1), (0, -1), (1, 1), (1, -1)):
                fall = np.maximum(fall, np.where(wet & ~np.roll(wet | reach, s, ax), lv - np.roll(H, s, ax), 0.0))
            j, i = np.nonzero(fall > 1.5)
            if not len(j):
                continue
            X, Z = x[i], z[j]
            other = all_[(whose != n) & (np.abs(all_[:, 4] - lv) < 0.6)]                   # (a seam between two waters of one level is none)
            k = ~((other[:, 0] - 48.0 < X[:, None]) & (X[:, None] < other[:, 2] + 48.0) & (other[:, 1] - 48.0 < Z[:, None]) & (Z[:, None] < other[:, 3] + 48.0)).any(1)
            X, Z = X[k], Z[k]
            total[0] += len(X) * q
            if len(X) and not key.startswith('xd.'):
                at = [np.clip(np.round((v - o) / (2 * C)).astype(int), 3, m - 4) for v, o, m in ((Z, z0, near.shape[0]), (X, x0, near.shape[1]))]
                stands = np.array([near[p - 3:p + 4, o - 3:o + 4].min() == 0.0 for p, o in zip(*at)])
                k = ~stands & (cKDTree(line).query(np.stack([X, Z], 1))[0] > 80.0)
                total[1] += k.sum() * q
                if k.any():
                    bad['%s@%.1f' % (key, lv)] = [int(k.sum() * q), int(X[k][0]), int(Z[k][0])]
    return total, bad


# ------------------------------------------------------------------------------------------------------------------ the masks
def _mask(m):
    return np.frombuffer(zlib.decompress(base64.b64decode(m['z'])), np.uint8).reshape(m['nz'], m['nx'], len(m.get('channels', [0])))


def _packed(A):
    return base64.b64encode(zlib.compress(np.ascontiguousarray(A).tobytes(), 9)).decode('ascii')


def _centres(m):
    return np.meshgrid(m['x0'] + (np.arange(m['nx']) + 0.5) * m['cell'], m['z0'] + (np.arange(m['nz']) + 0.5) * m['cell'])


def _inside(P, X, Z):
    A, P = np.zeros(X.shape, bool), np.asarray(P, float)
    for (a, b), (c, d) in zip(P, np.roll(P, -1, 0)):
        if b != d:
            A ^= ((b > Z) != (d > Z)) & (X < a + (Z - b) * (c - a) / (d - b))
    return A


def west_goes_on(west, w):
    """THE WEST'S MASKS GO ON PAST ITS TILES. Its bake lays them on its own tiles and no further, and where the Rift goes on past those its bare
    rock, its woods and its flowers stopped in a ruled line (x = -256 km). They follow its outline on and give out by degrees some kilometres
    out (WEST_ON), the bare rock further along the ribs, the woods past it further up the hollows (w: the wide layer)"""
    M, S = west.get('region_mask'), west.get('surface_mask')
    if not M or not S:
        return
    old, was = _mask(M)[..., 0], _mask(S)
    pad = int(min(40, (M['x0'] - w.x[0]) // M['cell'], (M['z0'] - w.z[0]) // M['cell'], (w.x[-1] - M['x0']) // M['cell'] - M['nx'],
                  (w.z[-1] - M['z0']) // M['cell'] - M['nz']))         # (ten kilometres, but no wider than the far land)
    k = int(round(M['cell'] / S['cell'])) * pad

    def grown(m, n):
        m.update(x0=m['x0'] - n * m['cell'], z0=m['z0'] - n * m['cell'], nx=m['nx'] + 2 * n, nz=m['nz'] + 2 * n)
        X, Z = _centres(m)
        own = np.zeros(X.shape, bool)
        for i, j in west['tiles']:
            own |= (np.floor(X / TILE) == i) & (np.floor(Z / TILE) == j)
        H = w.at(X[0], Z[:, 0])
        rib = H - ndimage.uniform_filter(H, 2 * int(1100.0 / m['cell']) + 1)
        far = WEST_ON[0] + WEST_ON[1] * np.clip(rib / 90.0, -1.0, 1.0) + sum(a * noise(X, Z, s, 9611 + k) for k, (s, a) in enumerate(WEST_ON[2]))
        far = np.clip(far, 900.0, pad * 256.0 / 1.25)
        return X, Z, own, ndimage.distance_transform_edt(~own) * m['cell'], far
    X, Z, own, d, far = grown(M, pad)
    on = np.zeros(X.shape, np.uint8)
    for key, c in (('w-rift-highland', 1), ('rift-rim-n', 1), ('rift-rim-s', 1), ('kimr', 3), ('rift', 2), ('labyrinth', 3), ('copper-glacier', 4), ('firebliss', 5)):
        on[_inside(west['regions'][key]['drawn'], X, Z)] = c        # (bake_west_expansion.py region_mask's own order)
    full = np.where(own, np.pad(old, pad), on)
    M['z'] = _packed(np.where(own | (d < far), full, 0).astype(np.uint8))
    X, Z, own, d, far = grown(S, k)
    a, b = (np.minimum(((np.arange(n) + 0.5) * S['cell'] / M['cell']).astype(int), q - 1) for n, q in ((S['nz'], M['nz']), (S['nx'], M['nx'])))
    rock = ndimage.gaussian_filter((np.isin(full[a][:, b], (1, 2)) * (1.0 - smooth(0.1 * far, 1.15 * far, d))).astype(np.float32), 3.0)
    A = np.pad(was, ((k, k), (k, k), (0, 0)))
    A[..., 0] = np.where(ndimage.distance_transform_edt(own) > 10.0, A[..., 0], np.round(rock * 255.0))
    S['z'] = _packed(A)


def ends_at(west):
    """how many cells of the west's masks are still something at their box's sides: where they end in a ruled line"""
    out = 0
    for k in ('region_mask', 'surface_mask'):
        A = _mask(west[k]).max(-1)
        out += sum(int((v > 8 * (k == 'surface_mask')).sum()) for v in (A[0], A[-1], A[:, 0], A[:, -1]))
    return out


# ---------------------------------------------------------------------------------------------------------- the land's open sides
def open_sides(T):
    """the sides of the tiles with no tile past them, those in one line together: (side, the row or column of tiles, first, last + 1)"""
    out = []
    for side, di, dj in (('W', -1, 0), ('E', 1, 0), ('N', 0, -1), ('S', 0, 1)):
        q = sorted((i, j) if di else (j, i) for i, j in T if (i + di, j + dj) not in T)
        for a, b in q:
            if out and out[-1][0] == side and out[-1][1] == a and out[-1][3] == b:
                out[-1][3] = b + 1
            else:
                out.append([side, a, b, b + 1])
    return out


def brought(S, w, T, i0, j0, W, x0, z0):
    """the ground S along every open side brought to the wide layer, which is what is drawn past it, each of the difference's waves over its
    own length (bake_se_expansion.py spread). What stands stays. The most it was off, metres"""
    spread, worst = _hr().SE.spread, 0.0
    for _ in range(3):
        off = 0.0
        for side, a, b0, b1 in open_sides(T):
            r = (a - (i0 if side in 'WE' else j0) + (side in 'ES')) * N + EDGE
            c0, c1 = ((b0 - (j0 if side in 'WE' else i0)) * N + EDGE), ((b1 - (j0 if side in 'WE' else i0)) * N + EDGE)
            c = np.arange(c0, c1 + 1)
            if side in 'WE':
                d = w.at([x0 + r * C], z0 + c * C)[:, 0] - S[c0:c1 + 1, r]
            else:
                d = w.at(x0 + c * C, [z0 + r * C])[0] - S[r, c0:c1 + 1]
            # at an end where the land goes on past the corner, the corner is the land's
            o = (-1 if side in 'WN' else 1)
            for e, t in ((0, b0 - 1), (-1, b1)):
                past = (a + o, t) if side in 'WE' else (t, a + o)
                here = (a, t) if side in 'WE' else (t, a)
                if past in T or here in T:
                    k = np.arange(len(d))[:: 1 if e == 0 else -1]
                    d = d * smooth(0.0, 48.0, k)
            if np.abs(d).max() < 0.05:
                continue
            off = max(off, float(np.abs(d).max()))
            n = int(min(SEAM[1], max(SEAM[0], math.ceil(float(np.abs(d).max()) / SEAM[2] / C))))
            D = spread(d, n)
            for e, t in ((0, b0 - 1), (-1, b1)):
                past = (a + o, t) if side in 'WE' else (t, a + o)
                here = (a, t) if side in 'WE' else (t, a)
                if past in T or here in T:
                    k = np.arange(len(d))[:: 1 if e == 0 else -1]
                    D = D * smooth(0.0, 48.0, k)[None, :]
            k = r - o * np.arange(n + 1)
            if side in 'WE':
                S[c0:c1 + 1][:, k] += (D.T * W(np.repeat(c[:, None], n + 1, 1), np.repeat(k[None, :], len(c), 0))).astype(np.float32)
            else:
                S[k, c0:c1 + 1] += (D * W(np.repeat(k[:, None], len(c), 1), np.repeat(c[None, :], n + 1, 0))).astype(np.float32)
        worst = max(worst, off)
    return worst


# ------------------------------------------------------------------------------------------------------------------- the step
def _open(name, shape, kind):
    return np.lib.format.open_memmap(os.path.join(WORK, name + '.npy'), mode='w+', dtype=kind, shape=shape)


def _part(folder, t, s):
    p = os.path.join(folder, 'tiles', 't_%d_%d_%s.z' % (t[0], t[1], s))
    return zlib.decompress(_read(p)) if os.path.exists(p) else None


class Frame:
    """the tiles in one sheet: where each lies on its cells"""

    def __init__(self, idx):
        self.T = sorted(tuple(t) for t in idx['tile']['list'])
        i, j = [t[0] for t in self.T], [t[1] for t in self.T]
        self.i0, self.j0 = min(i), min(j)
        self.x0, self.z0 = self.i0 * TILE - EDGE * C, self.j0 * TILE - EDGE * C
        self.shape = ((max(j) - self.j0 + 1) * N + 2 * EDGE + 1, (max(i) - self.i0 + 1) * N + 2 * EDGE + 1)
        self.half = (self.shape[0] // 2 + 1, self.shape[1] // 2 + 1)
        self.x, self.z = self.x0 + np.arange(self.shape[1]) * C, self.z0 + np.arange(self.shape[0]) * C
        self.lo, self.hi = idx['h_range']

    def at(self, t, step=1):
        r, c, n = ((t[1] - self.j0) * N + EDGE) // step, ((t[0] - self.i0) * N + EDGE) // step, N // step + 1
        return slice(r, r + n), slice(c, c + n)

    def metres(self, A):
        return (A * ((self.hi - self.lo) / 65535.0) + self.lo).astype(np.float32)

    def ground(self, folder, t):
        return self.metres(np.frombuffer(_part(folder, t, 'h'), '<u2').reshape(N + 1, N + 1))

    # what the checks ask of a drawn land
    def under(self, folder, idx):
        """the ground at the rivers' points, not a number off the tiles"""
        P = np.concatenate([np.asarray(r['pts'], float)[:, :2] for r in idx['rivers']])
        out, T = np.full(len(P), np.nan), np.floor(P / TILE).astype(int)
        for t in self.T:
            m = (T == t).all(1)
            if m.any():
                out[m] = ndimage.map_coordinates(self.ground(folder, t), [(P[m, 1] - t[1] * TILE) / C, (P[m, 0] - t[0] * TILE) / C], order=1)
        return out

    def sheet(self, folder):
        """its ground in one sheet, 9 km high off the tiles"""
        S = np.full(self.shape, 9e3, np.float32)
        for t in self.T:
            S[self.at(t)] = self.ground(folder, t)
        return S

    def water(self, S, idx, up=0.0):
        """the lakes' water, km2, what share of its shore has ground more than half a metre under the water beside it (no river's bed),
        and the level it stands at on every cell (0: dry)"""
        lab, name = lakes_on(idx, S, self.x0, self.z0)
        lv = np.array([0.0] + [k[1] + up for k in name[1:]], np.float32)
        if up:
            lab = np.where(ndimage.binary_dilation(lab > 0, iterations=1), ndimage.maximum_filter(lab, 3), 0) * (S < 8e3)
        R = np.concatenate([np.asarray(r['pts'], float)[:, :2] for r in idx['rivers']])
        bed = np.zeros(self.shape, bool)
        j, i = np.round((R[:, 1] - self.z0) / C).astype(int), np.round((R[:, 0] - self.x0) / C).astype(int)
        for a in range(-3, 4):
            for b in range(-3, 4):
                bed[np.clip(j + a, 0, self.shape[0] - 1), np.clip(i + b, 0, self.shape[1] - 1)] = True
        n = [0, 0]
        for a, b in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            q = np.roll(lab, (a, b), (0, 1))
            m = (lab == 0) & (q > 0) & ~bed & (S < 8e3)
            n[0] += int(m.sum())
            n[1] += int((S[m] < lv[q[m]] - 0.5).sum())
        return float((lab > 0).sum()) * C * C * 1e-6, n[1] / max(n[0], 1), lv[lab]

    def dry(self, S, idx, up=0.0):
        """the lakes the game gives no water, by its two rules (xa_region_ground.gd): the ground falls more than 3 m under the level all round
        every row (A LAKE WITH NO BASIN), or a river that comes to it has already run 12 m under it (LAKE_PERCHED)"""
        key = lambda r: (str(r['id']).rsplit('.', 1)[0], float(r['level']))
        at = lambda x, z: ndimage.map_coordinates(S, [(z - self.z0) / C, (x - self.x0) / C], order=1)
        b, e, o = np.array([r['box'] for r in idx['lakes']]), np.arange(16) / 15.0, np.ones(16)
        x, z = ([b[:, [k]] * (1.0 - u) + b[:, [k + 2]] * u for u in v] for k, v in ((0, (0.5, e, e, 0.0 * o, o)), (1, (0.5, 0.0 * o, o, e, e))))
        lv = np.array([r['level'] for r in idx['lakes']]) + up
        shore = (at(np.concatenate(x, 1), np.concatenate(z, 1)) >= lv[:, None] - 3.0).any(1)
        held = {}
        for r, s in zip(idx['lakes'], shore):
            held[key(r)] = held.get(key(r), False) or bool(s)
        out = {k for k, v in held.items() if not v}
        row = np.zeros(self.shape, np.uint16)                       # the rows' boxes, as the game asks whose water a place is
        for n in np.argsort(-lv):
            i0, i1 = math.ceil((b[n, 0] - self.x0) / C), math.floor((b[n, 2] - self.x0) / C) + 1
            j0, j1 = math.ceil((b[n, 1] - self.z0) / C), math.floor((b[n, 3] - self.z0) / C) + 1
            row[j0:j1, i0:i1] = n + 1
        for r in (r for r in idx['rivers'] if str(r['id']).startswith('xd.river.')):       # (those it cuts beds for)
            P, _ = _along(np.asarray(r['pts'], float)[:, :2])
            n = row[np.round((P[:, 1] - self.z0) / C).astype(int), np.round((P[:, 0] - self.x0) / C).astype(int)].astype(int)
            lo = np.minimum.accumulate(np.where(n > 0, 9e3, at(P[:, 0], P[:, 1]) - 1.0))
            out |= {key(idx['lakes'][k - 1]) for k in np.unique(n[(n > 0) & (lv[n - 1] > lo + 12.0)])}
        return out

    def open_off(self, folder, idx):
        """how far the ground along the land's open sides is off the wide layer drawn past them"""
        w, out = Wide(idx, folder), []
        for side, a, b0, b1 in open_sides(set(self.T)):
            for b in range(b0, b1):
                t = (a, b) if side in 'WE' else (b, a)
                x, z = t[0] * TILE + np.arange(N + 1) * C, t[1] * TILE + np.arange(N + 1) * C
                H = self.ground(folder, t)
                if side in 'WE':
                    out.append(w.at(x[[0 if side == 'W' else -1]], z)[:, 0] - H[:, 0 if side == 'W' else -1])
                else:
                    out.append(w.at(x, z[[0 if side == 'N' else -1]])[0] - H[0 if side == 'N' else -1])
        return np.abs(np.concatenate(out))


def _codes_at(A, v):
    """a mask's own value at cells v (rows, columns), its edge past it"""
    return A[np.clip(v[0], 0, A.shape[0] - 1), np.clip(v[1], 0, A.shape[1] - 1)]


def bend_at(x, z):
    """the wander itself, metres: the place its ground is read from less the place, before anything holds it"""
    out = [0.0, 0.0]
    for k, (size, far) in enumerate(WANDER):
        for q in (0, 1):
            out[q] = out[q] + far * noise(x, z, size, 9001 + 2 * k + 37 * q)
    return out


def ranges():
    """[a region's name, its outline in drawn metres] of the ranges worn on this land"""
    return outlines(RANGES.get(LAND, []))


def taken():
    """[a region's name, its outline, the folder of the land it is worn on] of the ranges this land takes; none while that land is not made"""
    out = []
    for k, (of, _bake) in TAKEN.get(LAND, {}).items():
        d = os.path.join(ROOT, 'godot', 'data', LANDS[of][0])
        if os.path.exists(os.path.join(d, 'index.json')) and k in index(d).get(KEY, {}).get('ranges', []):
            out += [q + [d] for q in outlines([k])]
    return out


def ground_of(folder, x0, z0, shape):
    """another land's ground on a box of this one's cells (the lands' cells are the same ones); nan off its tiles"""
    f, out = Frame(index(folder)), np.full(shape, np.nan, np.float32)
    for t in f.T:
        r, c = int(round((t[1] * TILE - z0) / C)), int(round((t[0] * TILE - x0) / C))
        a, b = slice(max(r, 0), min(r + N + 1, shape[0])), slice(max(c, 0), min(c + N + 1, shape[1]))
        if a.start < a.stop and b.start < b.stop:
            out[a, b] = f.ground(folder, t)[a.start - r:a.stop - r, b.start - c:b.stop - c]
    return out


def outlines(names):
    if not names or '--no-range' in sys.argv:
        return []
    argv, sys.argv = sys.argv, sys.argv[:1]
    if HERE not in sys.path:
        sys.path.insert(0, HERE)
    import bake_biome_mask as BM
    sys.argv = argv
    W, P = BM.BC.world(BM.BC.WM.K), BM.polygons()
    return [[k, np.asarray(BM.to_drawn(W, BM.dense(P[k], 0.5)), float)] for k in names]


def inside_of(P, x0, z0, shape):
    """metres inside an outline on a sheet's cells, less than 0 outside it"""
    k = 4
    n = shape[0] // k + 2, shape[1] // k + 2
    im = Image.new('L', (n[1], n[0]), 0)
    ImageDraw.Draw(im).polygon([((x - x0) / (k * C), (z - z0) / (k * C)) for x, z in P], fill=1)
    m = np.asarray(im, bool)
    d = np.where(m, ndimage.distance_transform_edt(m) - 0.5, 0.5 - ndimage.distance_transform_edt(~m)).astype(np.float32) * np.float32(k * C)
    j, i = np.arange(shape[0], dtype=np.float32) / k, np.arange(shape[1], dtype=np.float32) / k
    return ndimage.map_coordinates(d, np.meshgrid(j, i, indexing='ij'), order=1)


def range_box(P, x0, z0, shape):
    """the sheet's cells round an outline, 3 km more each way"""
    a, b = (np.floor((P.min(0) - 3000.0 - (x0, z0)) / (2 * C)).astype(int) * 2), (np.ceil((P.max(0) + 3000.0 - (x0, z0)) / (2 * C)).astype(int) * 2)
    return slice(max(a[1], 0), min(b[1] + 1, shape[0])), slice(max(a[0], 0), min(b[0] + 1, shape[1]))


def worn(G, lab, R, x0, z0, say):
    """this land's ranges worn out of their domes, in place, and those worn on another land taken from there. -> how much higher the ground
    is for it, on cells of 32 drawn metres"""
    more = np.zeros((G.shape[0] // 2 + 1, G.shape[1] // 2 + 1), np.float32)
    for name, P, of in [q + [None] for q in ranges()] + taken():
        b = range_box(P, x0, z0, G.shape)
        H = np.array(G[b], np.float32)
        a, c = x0 + b[1].start * C, z0 + b[0].start * C
        wet = lab[b] > 0
        i, j = np.round((R[:, 0] - a) / C).astype(int), np.round((R[:, 1] - c) / C).astype(int)
        ok = (i >= 0) & (j >= 0) & (i < H.shape[1]) & (j < H.shape[0])
        wet[j[ok], i[ok]] = True
        X, Z = np.meshgrid(a + np.arange(H.shape[1]) * C, c + np.arange(H.shape[0]) * C)
        inside = inside_of(P, a, c, H.shape)
        if of is None:
            import worn_range
            new = worn_range.worn(H, a, c, loose(X, Z).astype(np.float32), wet, inside,
                                  lambda G, X, Z, w: roughened(gullied(G, X, Z, w), X, Z, 0.6 * w), say)[0]
        else:                                                      # (what stands here keeps its ground, the water its bed and shore)
            T = ground_of(of, a, c, H.shape)
            w = smooth(-TAKEN_TO[1], -TAKEN_TO[0], inside) * loose(X, Z, anew_too=True) * smooth(60.0, 700.0, ndimage.distance_transform_edt(~wet) * C)
            new = np.where(np.isfinite(T), H + (T - H) * w, H).astype(np.float32)
        G[b] = new
        more[b[0].start // 2:, b[1].start // 2:][:(H.shape[0] + 1) // 2, :(H.shape[1] + 1) // 2] += (new - H)[::2, ::2]
        d = new - H
        say('%s %s: %.0f km2 of it, up to %.0f m higher and %.0f lower' % (name, 'worn into a range' if of is None else 'taken from ' + os.path.basename(of),
                                                                        (np.abs(d) > 1.0).sum() * C * C * 1e-6, d.max(), -d.min()))
    for k, (of, its) in TAKEN.get(LAND, {}).items():
        if '--no-range' not in sys.argv and not taken():
            say('%s KEEPS ITS DOMES: the land it is worn on is not made here. Run %s, this script with --land=%s, and then this again' % (k, its, of))
    return more


def summits(H, inside):
    """how steeply the ground falls away from a range's summits (the highest ground for 250 m round, and no level floor), a tangent, over the first 100 m, at
    the middle one of them; and how much of the range, 0 to 1, lies in pits: hollows of 10 m and more that no water runs out of and that
    have no level floor as a bowl has"""
    import worn_range
    top = (H == ndimage.maximum_filter(H, 31)) & (H > ndimage.minimum_filter(H, 31) + 20.0) & (inside > 1500.0)
    top[:6], top[-6:], top[:, :6], top[:, -6:] = False, False, False, False
    j, i = np.nonzero(top)
    ring = np.mean([H[j + a, i + b] for a, b in ((0, 6), (4, 4), (6, 0), (4, -4), (0, -6), (-4, -4), (-6, 0), (-4, 4))], 0)
    P = worn_range.Points(H.shape, 0.0)
    m = P.of(inside.astype(np.float32)) > 1500.0
    pit = (P.hollows(P.of(H), ~m) > 10.0) & m
    gz, gx = np.gradient(ndimage.gaussian_filter(H, 1.5), C)
    lab, n = ndimage.label(pit)
    floor = np.bincount(lab.ravel(), ((P.of((np.hypot(gx, gz) < 0.09).astype(np.float32)) > 0.5) & pit).ravel(), n + 1)
    return float(np.median(H[j, i] - ring)) / (6.0 * C), float((pit & (floor[lab] < 13)).sum() / m.sum())      # (13 points: 0.03 km2)


# ------------------------------------------------------------------------------------------------------------------ the trails
def _bd():
    """the drawn bake's module, which lays the trails"""
    if HERE not in sys.path:
        sys.path.insert(0, HERE)
    import bake_drawn_ground as BD
    return BD


def trails_on(idx, S, x0, z0):
    """the trails that run on lines of their own (bake_drawn_ground.py trail_lines) laid on this ground, S its sheet: each graded on it
    again. Those on the corridor's routes stay as they are, benched, their ground held"""
    if idx.get('routes'):
        BD, k = _bd(), idx['world']['k']
        idx['trails'] = BD.lay_trails(SimpleNamespace(H=S, cell=C, s0=x0, t0=z0, rivers=idx['rivers']), k, BD.trail_lines(k))[0]


def bake(jobs):
    from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
    T0 = time.time()

    def say(s):
        print('  %5.0f s  %s' % (time.time() - T0, s), flush=True)
    idx = index()
    f, w = Frame(idx), Wide(idx, DRAWN)
    T, x0, z0 = set(f.T), f.x0, f.z0
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK, exist_ok=True)
    print('natural land: %d tiles, %d x %d cells, %d at a time' % (len(T), f.shape[1], f.shape[0], jobs), flush=True)
    # ---- the ground, and past the map's end the upland
    was = w.H.copy()
    own = {t: f.ground(DRAWN, t) for t in f.T}
    theirs = {tuple(t) for t in (idx.get(_hr().KEY) or {}).get('tiles', [])}    # (they took the wide layer's ground there already)
    flat = {t: w.at(t[0] * TILE + np.arange(N + 1) * C, t[1] * TILE + np.arange(N + 1) * C) for t in theirs}
    past_map_end(w)
    S = _open('sheet', f.shape, np.float32)
    for r in range(0, f.shape[0], 500):
        S[r:r + 500] = w.at(f.x, f.z[r:r + 500])
    clim, wetness, terrace = _open('clim', f.half + (10,), np.uint8), _open('wetness', f.half, np.uint8), _open('terrace', f.half, np.uint8)
    mine = _open('own', f.half, np.uint8)
    clim[:] = w.C[np.clip(np.round((z0 + np.arange(f.half[0]) * 2 * C - w.z0) / w.ccell).astype(int), 0, w.C.shape[0] - 1)[:, None],
                  np.clip(np.round((x0 + np.arange(f.half[1]) * 2 * C - w.x0) / w.ccell).astype(int), 0, w.C.shape[1] - 1)[None, :]]
    m = N // 2 + 1
    for t in f.T:
        s, h = f.at(t), f.at(t, 2)
        u = 1.0 - smooth(2.0, MAP_FADE, _left(t[0] * TILE + np.arange(N + 1) * C, t[1] * TILE + np.arange(N + 1) * C))
        L = S[s] - own[t] if t not in theirs else S[s] - flat[t]
        S[s] = own[t] + (L * u if u.max() > 0.0 else 0.0)
        c = np.frombuffer(_part(DRAWN, t, 'c'), np.uint8).reshape(m, m, 10)
        clim[h] = np.where((u[::2, ::2] > 0.5)[..., None], clim[h], c)
        wetness[h] = np.frombuffer(_part(DRAWN, t, 'w'), np.uint8).reshape(m, m)
        b = _part(DRAWN, t, 't')
        terrace[h] = 0 if b is None else np.frombuffer(b, np.uint8).reshape(m, m)
        mine[h] = 1
    # ---- the water on it, what stands, and what was made without the grid already
    lab, name = lakes_on(idx, S, x0, z0)
    np.save(os.path.join(WORK, 'wet.npy'), lab)
    H, near = hold(idx, x0, z0, f.half)
    np.save(os.path.join(WORK, 'hold.npy'), H)
    np.save(os.path.join(WORK, 'near.npy'), near)
    q = 8 * C
    X, Z = np.meshgrid(x0 + np.arange((f.shape[1] - 1) // 8 + 2) * q, z0 + np.arange((f.shape[0] - 1) // 8 + 2) * q)
    F = (1.0 - anew(X, Z)).astype(np.float32)
    np.save(os.path.join(WORK, 'free.npy'), F)
    X, Z = np.meshgrid(x0 + np.arange((f.shape[1] - 1) // 4 + 4) * 4 * C, z0 + np.arange((f.shape[0] - 1) // 4 + 4) * 4 * C)
    B = np.stack(bend_at(X, Z)).astype(np.float32)
    np.save(os.path.join(WORK, 'bend.npy'), B)
    _J.update(x0=x0, z0=z0, hold=H, near=near, free=F, bend=B)
    inside = np.asarray(mine) > 0
    say('%d lakes; %.0f km2 of %.0f held as it is, %.0f more let go of by degrees' % (
        len(name) - 1, ((H == 0.0) & inside).sum() * 1.024e-3, inside.sum() * 1.024e-3, ((H > 0.0) & (H < 1.0) & inside).sum() * 1.024e-3))
    # ---- the land's open sides brought to what is drawn past them, but no shore, no bed and nothing that stands moved for it
    R = np.concatenate([np.asarray(r['pts'], float)[:, :2] for r in idx['rivers']])

    def give(lab, R):
        D = lab[::2, ::2] > 0
        i, j = np.round((R[:, 0] - x0) / (2 * C)).astype(int), np.round((R[:, 1] - z0) / (2 * C)).astype(int)
        D[j, i] = True
        G = (H * smooth(64.0, 420.0, ndimage.distance_transform_edt(~D).astype(np.float32) * np.float32(2 * C))).astype(np.float32)
        return lambda r, c: 0.25 * (G[r // 2, c // 2] + G[(r + 1) // 2, c // 2] + G[r // 2, (c + 1) // 2] + G[(r + 1) // 2, (c + 1) // 2])
    off = brought(S, w, T, f.i0, f.j0, give(lab, R), x0, z0)
    say('its open sides brought to the wide layer: up to %.0f m off' % off)
    # ---- the rivers, then every tile
    lines, runs = rivers(idx)
    np.savez(os.path.join(WORK, 'lines.npz'), **lines)
    _write(os.path.join(WORK, 'job.json'), json.dumps({'x0': x0, 'z0': z0, 'levels': [k[1] for k in name[1:]]}).encode('utf-8'))
    for A in (S, clim, wetness, terrace, mine):
        A.flush()
    d = np.hypot(*(lines['new'] - lines['eased'] - lines['move'][:, :2]).T)
    say('%d rivers in %d lines: half their points go %.0f m, one in 20 %.0f, none over %.0f' % (len(runs), len(_runs(idx['rivers'])[0]),
                                                                                         *np.percentile(d, (50, 95, 100))))
    G, sure = _open('new', f.shape, np.float32), _open('sure', f.shape, np.float32)
    lab2 = lab.copy()
    out = {}
    k = np.arange(-MEET, N + MEET + 1)
    part = (smooth(-MEET - 1, MEET + 1, k) * smooth(-MEET - 1, MEET + 1, N - k)).astype(np.float32)
    part = part[:, None] * part[None, :]
    with ProcessPoolExecutor(jobs, initializer=_begin, initargs=(WORK,)) as ex:
        for n, (t, r) in enumerate(ex.map(_job, f.T)):
            s = f.at(t)
            lab2[s] = r['lab']
            s = tuple(slice(q.start - MEET, q.stop + MEET) for q in s)
            G[s] += r['G'] * part
            sure[s] += part
            out[t] = {k: r[k] for k in ('clim', 'wetness', 'terrace')}
            if n % 10 == 9 or n + 1 == len(f.T):
                say('%d tiles' % (n + 1))
    for r in range(0, f.shape[0], 500):
        G[r:r + 500] /= np.maximum(sure[r:r + 500], 1e-6)
    put = ponds(lab, lab2, S, G, name, x0, z0)
    tiled = np.pad(np.asarray(mine) > 0, ((0, 1), (0, 1)))
    within = lambda r, c: tiled[r // 2, c // 2] & tiled[(r + 1) // 2, (c + 1) // 2] & tiled[r // 2, (c + 1) // 2] & tiled[(r + 1) // 2, c // 2]

    def past(G):                                                   # (outside the tiles the sheet is the wide layer)
        for r in range(0, f.shape[0], 500):
            s = within(np.arange(r, min(r + 500, f.shape[0]))[:, None], np.arange(f.shape[1])[None, :])
            G[r:r + 500] = np.where(s, G[r:r + 500], w.at(f.x, f.z[r:r + 500]))
    past(G)
    more = worn(G, lab2, lines['new'], x0, z0, say)                # (and its warmth: by the lapse, as the climate was made from the old heights)
    cooler = 4.0 * 0.0065 * math.sqrt(20.0) * ndimage.gaussian_filter(more, 1.5) if more.any() else None
    water = lab2[::2, ::2] > 0
    lip = lips(G, lab2, name, put, lines, x0, z0, within)
    # ---- the wide layer: inside the tiles it goes with their ground, outside it wanders too
    X, Z = np.meshgrid(w.x, w.z)
    ii, jj = np.round((X - x0) / C).astype(int), np.round((Z - z0) / C).astype(int)
    sheet = (ii >= 0) & (jj >= 0) & (ii < f.shape[1]) & (jj < f.shape[0])
    in_ = np.zeros(X.shape, bool)
    in_[sheet] = np.asarray(mine)[jj[sheet] // 2, ii[sheet] // 2] > 0
    free = 1.0 - anew(X, Z)
    free[sheet] = loose(X[sheet], Z[sheet])
    bx, bz = bend_at(X, Z)
    P = sample(w.H.astype(np.float32), (X + bx * free - w.x0) / w.cell, (Z + bz * free - w.z0) / w.cell)
    new = np.where(free > 0.0, P, w.H)
    dif, some = np.zeros(int(in_.sum())), np.zeros(int(in_.sum()))
    a, b = ii[in_], jj[in_]
    old = np.asarray(S)
    for q in range(-2, 3):
        for p in range(-2, 3):
            v = np.clip(b + q, 0, f.shape[0] - 1), np.clip(a + p, 0, f.shape[1] - 1)
            ok = within(*v)
            dif += np.where(ok, G[v] - old[v], 0.0)
            some += ok
    new[in_] = w.H[in_] + dif / np.maximum(some, 1)
    w.H = np.round((new - w.lo) / (w.hi - w.lo) * 65535.0) / 65535.0 * (w.hi - w.lo) + w.lo
    past(G)
    bank = banked(w, G, lab2, name, T, f.i0, f.j0)
    past(G)
    off = brought(G, w, T, f.i0, f.j0, give(lab2, lines['new']), x0, z0)
    say('the wide layer after them; the open sides up to %.0f m off, brought to it again' % off)
    more = lips(G, lab2, name, put, lines, x0, z0, within, w)
    on = run_on(G, lab2, name, put, lines, x0, z0, within)
    runs, b = brooks(idx, G, lab2, lines, runs, tiled, within, x0, z0)
    say('the brooks bend by themselves: half their points go %.0f m, one in 20 %.0f; their channels laid again round them: %.1f km2, by %.0f m at one cell in 20' % (
        b[0], b[1], b[2] * C * C * 1e-6, b[3]))
    dried = water & (lab2[::2, ::2] == 0)
    for t in f.T if cooler is not None else []:
        d = cooler[f.at(t, 2)]
        if d.any():
            A = np.frombuffer(out[t]['clim'], np.uint8).reshape(m, m, 10).copy()
            A[..., 1] = np.clip(np.round(A[..., 1] - d), 0, 255)
            out[t]['clim'] = A.tobytes()
    if cooler is not None:
        j, i = np.round((np.arange(w.C.shape[0]) * w.ccell + w.z0 - z0) / (2 * C)).astype(int), np.round((np.arange(w.C.shape[1]) * w.ccell + w.x0 - x0) / (2 * C)).astype(int)
        r, c = (j >= 0) & (j < cooler.shape[0]), (i >= 0) & (i < cooler.shape[1])
        d = ndimage.gaussian_filter(cooler, 0.4 * w.ccell / (2 * C))[np.ix_(j[r], i[c])]
        w.C[np.ix_(r, c, [1])] = np.clip(np.round(w.C[np.ix_(r, c, [1])] - d[..., None]), 0, 255).astype(np.uint8)
    for t in f.T:
        d = dried[f.at(t, 2)]
        if d.any():
            out[t]['wetness'] = np.where(d, 0, np.frombuffer(out[t]['wetness'], np.uint8).reshape(m, m)).astype(np.uint8).tobytes()
    say('%d lakes had water in the air: a lip of rock for each, %.1f km2 of it out of their water; %.1f km of shore where the land ends' % (
        max(lip[0], more[0]), (lip[1] + more[1]) * C * C * 1e-6, bank * 1e-3))
    say('%d lakes that ended in a ruled line on held ground go on to a shore of their own: %.2f km2 more water' % (on[0], on[1] * C * C * 1e-6))
    # ---- written
    rows, again, lost = lake_rows(idx, lab, lab2, G, name, put, lines['new'], x0, z0)
    say('%d of %d lakes moved: %d rows (%d before)%s%s' % (again, len(name) - 1, len(rows), len(idx['lakes']), ', %d ponds set where their places went' % len(put) if put else '',
                                                        '; LOST: %s' % lost if lost else ''))
    where = {}
    for r, p in zip(idx['rivers'], runs):
        for u, v in zip(r['pts'], p):
            where[round(u[0], 1), round(u[1], 1)] = [float(v[0]), float(v[1])]
    moved = {r['id']: [[float(v[0]), float(v[1])] for v in p] for r, p in zip(idx['rivers'], runs)}
    for k in ('rivers', 'streams_lines'):
        idx[k] = [dict(r, pts=moved.get(r['id'], r['pts'])) for r in idx[k]]
    idx['cascades'] = [where.get((round(c[0], 1), round(c[1], 1)), c[:2]) + list(c[2:]) for c in idx['cascades']]
    idx['lakes'] = rows
    trails_on(idx, G, x0, z0)
    west = idx.get('west_expansion') or {}
    west_goes_on(west, w)
    for k in ('region_mask', 'surface_mask'):
        if k in west:
            mk = west[k]
            A, (X, Z) = _mask(mk), _centres(mk)
            ok = (X > x0) & (Z > z0) & (X < f.x[-1]) & (Z < f.z[-1])
            u = np.zeros(X.shape + (2,))
            u[ok] = bent(X[ok], Z[ok])
            jj, ii = np.indices(X.shape)
            mk['z'] = _packed(_codes_at(A, (np.round(jj + u[..., 1] / mk['cell']).astype(int), np.round(ii + u[..., 0] / mk['cell']).astype(int))))
    idx['wide'].update(min=float(w.H.min()), max=float(w.H.max()))
    idx[KEY] = {'from': FROM, 'v': V, 'tiles': len(T), 'stands': hashlib.sha1(_read(STANDS)).hexdigest(), 'held_km2': round(float(((H == 0.0) & inside).sum() * 1.024e-3), 1),
                'before': os.path.relpath(BEFORE, ROOT).replace(os.sep, '/')}
    if ranges():
        idx[KEY]['ranges'] = [k for k, _P in ranges()]
    if taken():
        idx[KEY]['taken'] = {k: TAKEN[LAND][k][0] for k, _P, _d in taken()}

    def store(t):
        s = f.at(t)
        for k, v in (('h', codes(G[s], f.lo, f.hi).tobytes()), ('c', out[t]['clim']), ('w', out[t]['wetness']), ('t', out[t]['terrace'])):
            name = os.path.join('tiles', 't_%d_%d_%s.z' % (t[0], t[1], k))
            if os.path.exists(os.path.join(DRAWN, name)):
                _write(os.path.join(DRAWN, name), zlib.compress(v, 6))
    with ThreadPoolExecutor(jobs) as ex:
        list(ex.map(store, f.T))
    _write(os.path.join(DRAWN, 'wide_h.u16'), codes(w.H, w.lo, w.hi).tobytes())
    _write(os.path.join(DRAWN, 'wide_clim.bin'), w.C.tobytes())
    _write(os.path.join(DRAWN, 'index.json'), json.dumps(idx, ensure_ascii=False).encode('utf-8'))
    say('written')
    return 0


# ---------------------------------------------------------------------------------------------------------------- the checks
def weave(H, period=119.0):
    """how much stronger the ground's waves of about a scale-model pixel are along the map's axes than the ways between: 1 in a natural land,
    a log for every window of 2 km with relief in it"""
    n = 128
    w, f = np.outer(np.hanning(n), np.hanning(n)), np.fft.fftfreq(n, C)
    kx, kz = np.meshgrid(f, f)
    k, a = np.hypot(kx, kz), np.degrees(np.arctan2(np.abs(kz), np.abs(kx)))
    ring = np.abs(k * period - 1.0) < 0.045
    ax, no = ring & ((a < 6.0) | (a > 84.0)), ring & (a > 14.0) & (a < 76.0)
    jj, ii = np.indices((n, n)) - (n - 1) / 2.0
    out = []
    for j in range(0, H.shape[0] - n, 124):
        for i in range(0, H.shape[1] - n, 124):
            q = H[j:j + n, i:i + n]
            if np.ptp(q) >= 40.0:
                q = q - q.mean()
                q = (q - jj * (q * jj).sum() / (jj * jj).sum() - ii * (q * ii).sum() / (ii * ii).sum()) * w
                P = np.abs(np.fft.fft2(q)) ** 2
                out.append(math.log(P[ax].mean() / P[no].mean()))
    return out


def straight(idx, theirs):
    """what share of the rivers runs dead straight for 200 m, out of the tiles that were made without the grid already"""
    n = [0, 0]
    for r in idx['rivers']:
        q = _along(np.asarray(r['pts'], float)[:, :2], 25.0)[0]
        h = np.degrees(np.arctan2(*np.diff(q, axis=0).T[::-1]))
        for k in range(len(h) - 8):
            if (int(q[k, 0] // TILE), int(q[k, 1] // TILE)) not in theirs:
                n[0] += np.abs((h[k:k + 8] - h[k] + 180.0) % 360.0 - 180.0).max() < 4.0
                n[1] += 1
    return n[0] / max(n[1], 1)


def ruled(G, wet, free, drop=5.0, least=6):
    """the ruled steps one can see: a drop of one cell between nearly level ground over it and under it, that keeps to one row or column of the
    map for `least` cells and more, its foot dry and nothing that stands near it. How many, and how many metres of them"""
    n, long = 0, 0.0
    for A, W, B in ((G, wet, free), (G.T, wet.T, free.T)):
        for r0 in range(0, A.shape[0] - 3, 1000):                  # (in bands: the whole land at once is some gigabytes)
            D = np.diff(np.asarray(A[r0:r0 + 1003]), axis=0)
            for up in (1.0, -1.0):
                on = np.zeros((D.shape[0], D.shape[1] + 2), np.int8)
                on[1:-1, 1:-1] = (up * D[1:-1] > drop) & (np.maximum(np.abs(D[:-2]), np.abs(D[2:])) < 0.35 * np.abs(D[1:-1]))
                e = np.diff(on, axis=1)
                for r, c, m in zip(*np.nonzero(e == 1), np.nonzero(e == -1)[1] - np.nonzero(e == 1)[1]):
                    foot = r0 + r + (up < 0.0)
                    if m >= least and W[foot, c:c + m].mean() <= 0.5 and B[max(r0 + r - 8, 0) // 2:(r0 + r + 10) // 2 + 1, c // 2:(c + m) // 2 + 1].min() > 0.0:
                        n, long = n + 1, long + m * C
    return n, long


def check():
    """the land as it stands against the land as the bakes left it, each check with its negative"""
    from concurrent.futures import ThreadPoolExecutor
    fails = []

    def ok(name, good, detail=''):
        print('%s  %s  %s' % ('PASS' if good else 'FAIL', name, detail), flush=True)
        if not good:
            fails.append(name)
    idx = index()
    ok('the land is natural, by this version of the step, and the land it came from is kept', (idx.get(KEY) or {}).get('v') == V and made(), str(idx.get(KEY)))
    if fails:
        return 1
    was = index(BEFORE)
    ok('it was made round what stands today (stands.json)', idx[KEY]['stands'] == hashlib.sha1(_read(STANDS)).hexdigest(), 'else run the step again')
    f = Frame(idx)
    theirs = {tuple(t) for t in (idx.get(_hr().KEY) or {}).get('tiles', [])}
    _, near = hold(was, f.x0, f.z0, f.half)
    code = lambda folder, t: np.frombuffer(_part(folder, t, 'h'), '<u2').reshape(N + 1, N + 1)
    m = N // 2 + 1

    def fast(t):
        """a tile's cells held as they were: every other one, and all (a cell between held ones is held)"""
        held = near[f.at(t, 2)] == 0.0
        big = np.zeros((N + 1, N + 1), bool)
        big[::2, ::2] = held
        big[1::2, ::2] = held[:-1] & held[1:]
        big[::2, 1::2] = held[:, :-1] & held[:, 1:]
        big[1::2, 1::2] = held[:-1, :-1] & held[1:, :-1] & held[:-1, 1:] & held[1:, 1:]
        return held, big

    def one(t):
        a, b, v = code(DRAWN, t), code(BEFORE, t), near[f.at(t, 2)]
        held, big = fast(t)
        # (not its last row and column: they are the next tile's first, which two bakes could disagree on, and the next tile's holds now)
        lie = lambda folder, s: np.frombuffer(_part(folder, t, s), np.uint8).reshape(m, m, -1)[:-1, :-1][held[:-1, :-1]]
        lie = sum(int((lie(DRAWN, s) != lie(BEFORE, s)).any(-1).sum()) for s in 'ct' if _part(BEFORE, t, s) is not None)
        r = [int(big.sum()), int((a != b)[big].sum()), lie, 0, 0, None, None]
        if t not in theirs:
            free = np.repeat(np.repeat(v >= 1.0, 2, 0), 2, 1)[:N + 1, :N + 1]
            r[3:] = [int(free.sum()), int((a != b)[free].sum()), weave(f.metres(a)), weave(f.metres(b))]
        return r
    with ThreadPoolExecutor(min(4, os.cpu_count() or 1)) as ex:
        R = list(ex.map(one, f.T))
    s = [sum(r[k] for r in R) for k in range(5)]
    ok('the ground under what stands, and round it, is as it was to the last step', s[0] > 0 and s[1] == 0, '%.0f km2: %d cells differ' % (s[0] * C * C * 1e-6, s[1]))
    ok('  and what lies on it: climate, rock, terraces', s[2] == 0, '%d cells differ' % s[2])
    ok('  negative: the open land is another', s[4] > 0.95 * s[3], '%.1f %% of %.0f km2' % (100.0 * s[4] / max(s[3], 1), s[3] * C * C * 1e-6))
    w = [math.exp(np.mean(np.concatenate([r[k] for r in R if r[k]]))) for k in (5, 6)]
    ok('no weave: waves of a scale-model pixel are no stronger along the map than across it', 0.75 < w[0] < 1.25, 'x %.2f' % w[0])
    ok('  negative: before', w[1] > 1.5, 'x %.2f' % w[1])
    a, b = straight(idx, theirs), straight(was, theirs)
    ok('the rivers do not run in dead straight pieces', a < 0.2, '%.0f %% of their length for 200 m' % (100.0 * a))
    ok('  negative: before', b > 0.4, '%.0f %%' % (100.0 * b))
    # the rivers and lakes are the ones that were
    same = [r['id'] for r in idx['rivers']] == [r['id'] for r in was['rivers']] and all(
        len(r['pts']) == len(q['pts']) and r.get('bed') == q.get('bed') for r, q in zip(idx['rivers'], was['rivers']))
    ok('every river is there by its number, point for point, falling as it fell', same, '%d rivers' % len(idx['rivers']))
    over = lambda folder, d: f.under(folder, d) - np.concatenate([np.asarray(r['bed'], float) for r in idx['rivers']])
    u = [np.nanpercentile(over(*q), (50, 95, 99)) for q in ((DRAWN, idx), (BEFORE, was), (DRAWN, was))]
    ok('  in its bed', u[0][1] < u[1][1] + 0.5 and u[0][2] < u[1][2] + 1.0, 'the ground stands over it by %.1f m at one point in 20, %.1f at one in 100 (%.1f, %.1f before)' % (*u[0][1:], *u[1][1:]))
    ok('  negative: the old lines on the new land are out of theirs', u[2][1] > u[1][1] + 3.0, '%.1f m at one in 20' % u[2][1])
    key = lambda r: (str(r['id']).rsplit('.', 1)[0], float(r['level']))
    now, gone = {key(r) for r in idx['lakes']}, {key(r) for r in was['lakes']} - {key(r) for r in idx['lakes']}
    # (one water that two bakes had each named keeps one name)
    meet = lambda a, b: a[0] < b[2] and a[2] > b[0] and a[1] < b[3] and a[3] > b[1]
    gone = {k for k in gone if not all(any(q['level'] == r['level'] and meet(q['box'], r['box']) for q in idx['lakes']) for r in was['lakes'] if key(r) == k)}
    ok('every lake is there by its name and level', now <= {key(r) for r in was['lakes']} and not gone, '%d waters%s' % (len(now), ', gone: %s' % gone if gone else ''))
    G = [f.sheet(folder) for folder in (DRAWN, BEFORE)]
    c = [f.water(S, d) for S, d in zip(G, (idx, was))]
    ok('  with as much water', 0.9 < c[0][0] / c[1][0] < 1.12, '%.0f km2, %.0f before' % (c[0][0], c[1][0]))
    ok('  and none ends in the air, over the ground beside it, but where something stands', c[0][1] < 0.005, '%.2f %% of the shore' % (100.0 * c[0][1]))
    ok('  negative: before', c[1][1] > 0.01, '%.2f %%' % (100.0 * c[1][1]))
    a, b = spills(idx, G[0], f.x0, f.z0, near), spills(was, G[1], f.x0, f.z0, near)
    ok('  nor does the game, flooding it from its rows, get over a rim: its water ends over lower ground only on held ground and where a river runs out', a[0][1] < 60.0,
       '%.2f km of such edge, %.0f m of it not so%s' % (a[0][0] / 1e3, a[0][1], ' %s' % a[1] if a[1] else ''))
    ok('  negative: before', b[0][1] > 1000.0, '%.2f km, %.2f km' % (b[0][0] / 1e3, b[0][1] / 1e3))
    free = np.zeros(f.half, np.float32)                            # (outside the tiles there is no ground: their sides are no steps)
    for t in f.T:
        free[f.at(t, 2)] = near[f.at(t, 2)]
    a, b = (ruled(g, q[2] != 0, free) for g, q in zip(G, c))
    ok('no bank, rim or cliff runs ruled along the map, one cell wide', a[1] < 0.2 * b[1], '%d such steps left, %.1f km' % (a[0], a[1] / 1e3))
    ok('  negative: before', b[0] > 100, '%d, %.1f km' % (b[0], b[1] / 1e3))
    x, z, lv = np.array([(r['x'], r['z'], r['level']) for r in idx['lakes']]).T
    dry = lambda by: np.mean(ndimage.map_coordinates(G[0], [(z - f.z0) / C, (x + by - f.x0) / C], order=1) > lv + 2.0)
    ok('  each row of it with its middle on the water', dry(0.0) < 0.01, '%.1f %% of %d over dry land' % (100.0 * dry(0.0), len(lv)))
    ok('  negative: not 200 m beside it', dry(200.0) > 0.1, '%.0f %%' % (100.0 * dry(200.0)))
    held = np.zeros(f.shape, bool)
    for t in f.T:
        held[f.at(t)] |= fast(t)[1]

    def other(run):
        """the cells of held ground whose water is not what it was, and how many of them were not meant: a lake that ended there in a ruled
        line goes on to its shore (run_on: so far, so deep) or, over a drop, comes back out (lips)"""
        P = ndimage.label(held & (c[0][2] != c[1][2]), np.ones((3, 3)))[0]
        n, bad = 0, 0
        for q, b in enumerate(ndimage.find_objects(P), start=1):
            v = tuple(slice(max(e.start - 12, 0), e.stop + 12) for e in b)
            p, a, l, o = P[v] == q, G[1][v], c[0][2][v], c[1][2][v]
            for lv in np.unique(l[p & (o == 0)]):
                w = p & (o == 0) & (l == lv)
                bad += int((w & ((ndimage.distance_transform_edt(o != lv) * C > run[0]) | (a < lv - run[1]))).sum())
            for lv in np.unique(o[p & (o != 0)]):
                w = p & (o == lv)
                bad += int(w.sum()) if (l[w] != 0).any() or not (ndimage.binary_dilation(w) & (o == 0) & (a < lv - run[1])).any() else 0
            n += int(p.sum())
        return n, bad
    n = other(RUN_ON)
    ok('  and over what stands it lies as it lay, but where it had ended there in a ruled line', n[1] == 0, '%d cells differ, %d of them not so' % n)
    ok('  negative: with no such line let pass, they count', n[0] == 0 or other((0.0, 1e4))[1] == n[0])
    ok('  negative: a lake 3 m higher does not', f.water(G[0], idx, 3.0)[1] > c[0][1] + 0.05)
    lie = lambda folder, t: np.frombuffer(_part(folder, t, 'w'), np.uint8).reshape(m, m)[:-1, :-1]
    came = (c[1][2] != 0) & (c[0][2] == 0)
    n = sum(int(((lie(DRAWN, t) != lie(BEFORE, t)) & fast(t)[0][:-1, :-1] & ~came[f.at(t)][:-1:2, :-1:2]).sum()) for t in f.T if _part(BEFORE, t, 'w') is not None)
    ok('  and the ground there is as wet as it was, but where a lake came back', n == 0, '%d cells differ' % n)
    a, b, n = f.dry(G[0], idx), f.dry(G[1], was), f.dry(G[0], idx, 60.0)
    ok('  the game gives water to every one it gave to', not (a - b), '%d it holds dry, %d before%s' % (len(a), len(b), ': %s' % sorted(a - b)[:6] if a - b else ''))
    ok('  negative: not to one 60 m higher', len(n) > len(a) + 40, '%d of them dry' % len(n))
    if idx.get('routes'):
        BD = _bd()
        at = lambda x, z: ndimage.map_coordinates(G[0], [(np.asarray(z) - f.z0) / C, (np.asarray(x) - f.x0) / C], order=1)
        off = [BD.ledges(d['trails'], at, idx['rivers']) for d in (idx, dict(trails=[dict(t, pts=[[p[0], p[1] + 400.0, p[2]] for p in t['pts']]) for t in idx['trails']]))]
        ok('each trail lies near the ground, no ledge deeper than the game cuts one', off[0].size > 0 and off[0].max() < BD.LEDGE,
           '%.1f m at 95 of 100 points, %.1f at most, off the rivers; else lay it again: lay_trail_lines.py' % (np.percentile(off[0], 95), off[0].max()))
        ok('  negative: 400 m beside its line it does not', off[1].max() > BD.LEDGE, '%.0f m' % off[1].max())
    # no seams
    T, bad = set(f.T), 0
    for i, j in f.T:
        for q, e, g in (((i + 1, j), np.s_[:, -1], np.s_[:, 0]), ((i, j + 1), np.s_[-1], np.s_[0])):
            bad += q in T and not np.array_equal(code(DRAWN, (i, j))[e], code(DRAWN, q)[g])
    ok('two tiles meet in the same ground', bad == 0, '%d seams torn' % bad)
    o = [f.open_off(folder, d) for folder, d in ((DRAWN, idx), (BEFORE, was))]
    ok('the land\'s open sides meet the wide layer', np.percentile(o[0], 95) < 2.0, '%.1f m off at one place in 20 (%.0f before)' % (np.percentile(o[0], 95), np.percentile(o[1], 95)))
    for k in idx[KEY].get('taken', {}):
        ok('the land %s was taken from is here' % k, k in [q[0] for q in taken()], 'else run the step again')
    for k, P, of in ([q + [None] for q in ranges()] if idx[KEY].get('ranges') else []) + (taken() if idx[KEY].get('taken') else []):
        b = range_box(P, f.x0, f.z0, G[0].shape)
        a, c, H = f.x0 + b[1].start * C, f.z0 + b[0].start * C, [np.array(g[b], np.float32) for g in G]
        inside = inside_of(P, a, c, H[0].shape)
        q = [summits(h, inside) for h in H]
        ok('%s is a range of sharp peaks' % k, q[0][0] > 0.7, 'its summits fall away at %.0f degrees' % math.degrees(math.atan(q[0][0])))
        ok('  negative: before', q[1][0] < 0.6, 'at %.0f' % math.degrees(math.atan(q[1][0])))
        ok('  its valleys lead out of it or into a bowl with a floor', q[0][1] < 0.035, '%.1f %% of it lies in pits (%.1f before)' % (100.0 * q[0][1], 100.0 * q[1][1]))
        X, Z = np.meshgrid(a + np.arange(H[0].shape[1]) * C, c + np.arange(H[0].shape[0]) * C)
        n = summits((H[0] + 60.0 * noise(X, Z, 420.0, 7)).astype(np.float32), inside)[1]
        ok('  negative: not with hummocks of 60 m strewn over it', n > 0.05, '%.1f %%' % (100.0 * n))
        if of:
            T = ground_of(of, a, c, H[0].shape)
            n = [float((np.abs(h - T) < 0.1)[inside > 0.0].mean()) for h in H]
            ok('  and it is the one worn there, cell for cell, but round what stands and flows here', n[0] > 0.9, '%.1f %% of it; else run the step again' % (100.0 * n[0]))
            ok('  negative: before', n[1] < 0.3, '%.1f %%' % (100.0 * n[1]))
    if 'surface_mask' in (idx.get('west_expansion') or {}):
        e = [ends_at(d['west_expansion']) for d in (idx, was)]
        ok('the west\'s masks give out by themselves, none at its box\'s side', e[0] == 0, '%d cells' % e[0])
        ok('  negative: before', e[1] > 100, '%d cells' % e[1])
    print('%d of the checks failed' % len(fails) if fails else 'all passed')
    return 1 if fails else 0


def with_high_rift():
    """the High Rift in Greater Xanadu's land before this step: baked where that was never done, else merged once more (its edges, the wide
    layer's east and the climate it mends read what the others have written). Whether the land is whole"""
    HR, again = _hr(), []
    if HR.KEY not in index():
        first = [n for k, n in (('se_expansion', 'bake_se_expansion.py'), ('west_expansion', 'bake_west_expansion.py')) if k not in index()]
        if first:
            print('the drawn land is not whole yet: run %s first' % ', then '.join(first))
            return False
        print('the High Rift is not in the drawn land yet: baking it first', flush=True)
    elif not os.path.exists(os.path.join(HR.OUT, 'index.json')):
        return True
    else:
        again = ['--merge']
    shutil.rmtree(BEFORE, ignore_errors=True)                   # (or that bake would run this step itself. The land is as it was: undo())
    subprocess.run([sys.executable, os.path.join(HERE, 'bake_high_rift_expansion.py')] + again, check=True)
    return True


def main(argv):
    for a in argv:
        if a.startswith('--land='):
            land(a[7:])
    if '--undo' in argv:
        undo()
        return 0
    if '--check' in argv:
        return check()
    if not os.path.exists(os.path.join(DRAWN, 'index.json')):
        print('there is no drawn land in %s yet: its bake makes it' % DRAWN)
        return 1
    undo()
    if LAND == 'xanadu' and not with_high_rift():
        return 1
    jobs = [int(a.split('=')[1]) for a in argv if a.startswith('--jobs=')]
    keep()
    r = bake(jobs[0] if jobs else min(4, max(1, (os.cpu_count() or 2) - 1)))
    shutil.rmtree(WORK, ignore_errors=True)
    for k, q in TAKEN.items():
        its = [n for n, v in q.items() if v[0] == LAND]
        if its and not r:
            print('(the land %s takes %s from this one: make it again too, %s%s)' % (k, ', '.join(its), FROM, '' if k == 'xanadu' else ' --land=' + k))
    return r


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
