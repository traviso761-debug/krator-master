#!/usr/bin/env python3
"""A WORN RANGE: rounded hills made a range of sharp peaks, by what makes one: water cutting its valleys down, and the rock between them
falling back to the slope it can stand at. bake_natural_land.py calls it for a land's ranges (RANGES there: Ricochet Peaks, "jagged pyramid
peaks ... scree fans and boulders at their feet, cracked mud floors in the bowls between").

worn(H, x0, z0, free, wet, inside)      the ground of a box, 16 drawn metres a cell, with its range worn

- THE BROAD HEIGHT stays (BROAD): the range is worn on what stands over it, so its massifs are where they were, it is as high on the
  whole as it was, and what is held is not left on a table
- THE VALLEYS are worn on points strewn at random (STREW), never on the cells: water let run from cell to cell goes eight ways, and a
  range so made is ruled along them. Each step the ground rises a little (less toward the border: foothills), every point's water
  finds its way down (over the lowest pass out of a hollow), and the bed of all that gathers enough of it is cut toward the point below
  (stream power, solved whole along each water course, so a step may be long)
- THE CLOSED BOWLS that are deep and wide stay closed, a level floor in each. As the valleys round one are worn down its floor sinks with
  them (a floor left higher than the valley over its rim would be a table, not a bowl)
- WHAT IS HELD (free = 0: what stands, lakes, rivers, the country round) is the ground the rest drains to; under it a shoulder, no wall
- THE GROUND is then drawn from the valleys up on the cells, by true distance: a floor as wide as its water is much, scree over its
  edges, the rock at its own slope to the crest, where the slopes of two valleys meet. Gullies come down the faces (the caller's), and
  crags stand on the crests
Everything is drawn from the place itself (noise(), of hashed numbers): two runs give the same range."""
import os
import time
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import breadth_first_order, minimum_spanning_tree

C = 16.0                                 # drawn metres a cell
BROAD = 900.0                            # drawn metres: the height kept is the ground's mean about so far round
STREW = 48.0                             # from one point to the next
STEPS, LONG = 40, 220.0                  # so many steps of wear, each of so many metres' rise
GRADE, THETA = 0.33, 0.45                # a bed's fall where one square kilometre drains by; it goes with that area to the power of -THETA
HEAD = 0.06                              # square kilometres: a valley begins where so much gathers (half as much here, twice there)
ROCK, SCREE, SIDE = 51.0, 32.0, 49.0     # degrees: the slopes of the faces, of the scree, and of the shoulder under what is held
FLOOR, RUN = 52.0, 165.0                 # drawn metres: half a valley's floor where 0.3 km2 drain by, and how far the scree lies up its sides
BOWL = (70.0, 0.25, 0.03)                # a closed bowl kept: this deep, this wide (km2), its floor at least so wide
RIM, SINK = 90.0, 700.0                  # its rim at least so high over its floor; and it sinks no farther than this: then it is a valley's
CRAG = 16.0                              # drawn metres: the crags on the crests
FLUTES = ((420.0, 0.14, 62.0, 575), (190.0, 0.055, 24.0, 576), (92.0, 0.022, 9.0, 577))     # the faces' gullies: from one to the next at the
                                         # foot; how deep: a share of the height over the foot, at most; seed
SPREAD = 0.30                            # of the way up from the foot by which their pattern goes on: 0 is straight up the face, 1 as it lies
WARP = ((260.0, 46.0, 578), (95.0, 16.0, 579))     # where floor, scree and rock meet, and how far aside that is read: size, how far, seed
BLOCK, TURNS = 112, 14                   # the ground is drawn up a block of so many cells at a time, so many rounds a visit
HILLS = 4200.0                           # from the border inward: foothills, and past this the range's full height
SCARP = 1300.0                           # and a wall that stands on the border is the range's too: so far out with it at most
WAVER = ((3800.0, 1100.0, 591), (1500.0, 520.0, 592), (620.0, 220.0, 593))     # the border's own wander: size, how far, seed
EIGHT = ((0, 1), (1, 0), (0, -1), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1))


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def _hashed(i, j, seed):
    n = (i.astype(np.int64) * 374761393 + j.astype(np.int64) * 668265263 + seed * 1274126177) & 0x7fffffff
    n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
    return ((n ^ (n >> 16)) & 0xffffff) / 16777216.0


def noise(x, z, size, seed):
    """-1 to 1, a bend about every size metres"""
    x, z = x / size, z / size
    i, j = np.floor(x), np.floor(z)
    u, v = x - i, z - j
    u, v = u * u * u * (u * (u * 6 - 15) + 10), v * v * v * (v * (v * 6 - 15) + 10)
    a = _hashed(i, j, seed) * (1 - u) + _hashed(i + 1, j, seed) * u
    b = _hashed(i, j + 1, seed) * (1 - u) + _hashed(i + 1, j + 1, seed) * u
    return ((a * (1 - v) + b * v) * 2.0 - 1.0).astype(np.float32)


def _slope(deg):
    return np.tan(np.radians(deg)).astype(np.float32)


# --------------------------------------------------------------------------------------------------- the points and their water
class Points:
    """points over a box of ny by nx squares of STREW metres, each beside the eight round it: strewn (loose), or in rows"""

    def __init__(self, shape, loose=0.86):
        self.ny, self.nx = int(shape[0] * C / STREW) - 1, int(shape[1] * C / STREW) - 1
        j, i = np.mgrid[0:self.ny, 0:self.nx]
        self.u = ((i + 0.5 + loose * (_hashed(i, j, 71) - 0.5)) * STREW).astype(np.float32)          # metres from the box's corner
        self.v = ((j + 0.5 + loose * (_hashed(i, j, 72) - 0.5)) * STREW).astype(np.float32)
        u, v = np.pad(self.u, 1, mode='reflect'), np.pad(self.v, 1, mode='reflect')
        self.far = [np.maximum(np.hypot(self._beside(u, *k) - self.u, self._beside(v, *k) - self.v), 6.0).astype(np.float32) for k in EIGHT]
        self.me = np.arange(self.ny * self.nx, dtype=np.int32).reshape(self.ny, self.nx)

    def _beside(self, padded, a, b):
        return padded[1 + a:1 + a + self.ny, 1 + b:1 + b + self.nx]

    def of(self, F, cell=C):
        """a field of the cells at the points"""
        return ndimage.map_coordinates(F, [self.v / cell, self.u / cell], order=1, mode='nearest').astype(np.float32)

    def on(self, F, jj, ii):
        """a field of the points on the cells"""
        return ndimage.map_coordinates(F.astype(np.float32), [jj * C / STREW - 0.5, ii * C / STREW - 0.5], order=1, mode='nearest')

    def row(self, v, u):
        """the square a place is in, its metres from the box's corner given"""
        return np.clip(np.round(v / STREW - 0.5).astype(int), 0, self.ny - 1), np.clip(np.round(u / STREW - 0.5).astype(int), 0, self.nx - 1)

    def down(self, h, fixed):
        """the point below each: the steepest way; itself where the ground is fixed, and in a pit. And how far off it is"""
        best, to, d = np.zeros_like(h), self.me.copy(), np.full(h.shape, STREW, np.float32)
        p = np.pad(h, 1, constant_values=np.float32(1e9))
        for (a, b), far in zip(EIGHT, self.far):
            s = (h - self._beside(p, a, b)) / far
            m = s > best
            best, to, d = np.where(m, s, best), np.where(m, self.me + a * self.nx + b, to), np.where(m, far, d)
        return np.where(fixed, self.me, to).ravel(), d

    def out(self, h, fixed, to):
        """every pit's water led over its lowest pass, so that all of it comes to fixed ground (the passes: a least spanning tree of the
        basins). -> to, with the pits' ways; the pits; the basin beyond each (-1 where it is fixed ground); the height of its pass"""
        root = _ends(to)
        hr, fx = h.ravel(), fixed.ravel()
        pits = np.unique(root[~fx[root]])
        if not len(pits):
            return to, pits, pits, np.zeros(0, np.float32)
        lab = np.where(fx[root], 0, np.searchsorted(pits, root) + 1).astype(np.int64)
        L, I, ends = lab.reshape(h.shape), self.me, []
        for a, b in ((0, 1), (1, 0), (1, 1), (1, -1)):
            s = slice(0, self.ny - a), slice(max(0, -b), self.nx - max(0, b))
            t = slice(a, self.ny), slice(max(0, b), self.nx - max(0, -b))
            m = L[s] != L[t]
            ends.append(np.stack([I[s][m], I[t][m]]))
        i, j = np.concatenate(ends, 1)
        i, j = np.where(lab[i] > lab[j], j, i), np.where(lab[i] > lab[j], i, j)
        a, b, top = lab[i], lab[j], np.maximum(hr[i], hr[j])
        o = np.lexsort((top, b, a))
        i, j, a, b, top = i[o], j[o], a[o], b[o], top[o]
        f = np.concatenate([[True], (a[1:] != a[:-1]) | (b[1:] != b[:-1])])
        i, j, a, b, top = i[f], j[f], a[f], b[f], top[f]
        n = len(pits) + 1
        tree = minimum_spanning_tree(coo_matrix((top.astype(np.float64) - float(top.min()) + 1.0, (a, b)), shape=(n, n)).tocsr())
        before = breadth_first_order(tree, 0, directed=False, return_predecessors=True)[1]
        me = np.arange(1, n)
        ok = before[me] >= 0
        k = np.searchsorted(a * n + b, np.minimum(me, before[me]) * n + np.maximum(me, before[me]))
        k = np.where(ok, np.minimum(k, len(a) - 1), 0)
        to = to.copy()
        to[pits[ok]] = np.where(a[k] == me, j[k], i[k])[ok]
        return to, pits, np.where(ok, before[me] - 1, -1), np.where(ok, top[k], np.inf).astype(np.float32)

    def hollows(self, h, fixed):
        """how deep water would stand at each point before it ran out over a pass"""
        to, _d = self.down(h, fixed)
        root = _ends(to)
        _to, pits, on, top = self.out(h, fixed, to)
        if not len(pits):
            return np.zeros_like(h)
        level = top.copy()
        while True:
            up = np.maximum(level, np.where(on >= 0, level[np.maximum(on, 0)], -np.inf))
            on2 = np.where(on >= 0, on[np.maximum(on, 0)], -1)
            if (up == level).all() and (on2 == on).all():
                break
            level, on = up, on2
        L = np.full(h.size, -np.inf, np.float32)
        m = ~fixed.ravel()[root]
        L[m] = level[np.searchsorted(pits, root[m])]
        return np.maximum(L.reshape(h.shape) - h, 0.0)

    def fallen(self, h, fixed, g, n):
        """nothing steeper than g over the point beside it"""
        for _ in range(n):
            p, t = np.pad(h, 1, mode='edge'), h
            for (a, b), far in zip(EIGHT, self.far):
                t = np.minimum(t, self._beside(p, a, b) + g * far)
            t = np.where(fixed, h, t)
            done = float((h - t).max()) < 0.05
            h = t
            if done:
                break
        return h


def _ends(to):
    """where each point's way ends"""
    while True:
        on = to[to]
        if (on == to).all():
            return to
        to = on


def _gathered(to, each):
    """what drains by each point: its own share and all above it (handed on over one, two, four, ... points at a time)"""
    A, P, own = np.full(len(to), float(each)), to.copy(), np.arange(len(to))
    live = P != own
    while live.any():
        A = A + np.bincount(P[live], weights=A[live], minlength=len(A))
        P2 = P[P]
        live &= P2 != P
        P = P2
    return A


def _cut(h, F, to):
    """each point's height between its own and the one below's, F parts of that to one of its own, all along a way at once"""
    a, b, P = (h / (1.0 + F)).ravel(), (F / (1.0 + F)).ravel(), to.copy()
    r = P == np.arange(len(P))
    a[r], b[r] = h.ravel()[r], 0.0
    while True:
        a, b = a + b * a[P], b * b[P]
        P2 = P[P]
        if (P2 == P).all():
            return a.reshape(h.shape)
        P = P2


# --------------------------------------------------------------------------------------------------------------------- the range
def _rounds(z, fixed, g, n):
    for _ in range(n):
        p = np.pad(z, 1, mode='edge')
        a, b = np.minimum(p[1:-1, :-2], p[1:-1, 2:]), np.minimum(p[:-2, 1:-1], p[2:, 1:-1])
        d = np.abs(a - b)
        t = np.where(d >= g, np.minimum(a, b) + g, 0.5 * (a + b + np.sqrt(np.maximum(2.0 * g * g - d * d, 0.0))))
        z = np.where(fixed, z, np.minimum(z, t)).astype(np.float32)
    return z


def _up_from(z, fixed, g, cell=C):
    """the ground nowhere steeper than g over the ground beside it, by true distance (the grid's ways do not show), drawn up from what is
    fixed until nothing moves any more: block by block, and a block whose neighbours have come to rest is left alone. Each block is worked
    from the last visit's ground, so the order they are taken in (and how many at once) does not show"""
    g = (g * np.float32(cell)).astype(np.float32)
    ny, nx = (int(np.ceil(k / BLOCK)) for k in z.shape)
    live = np.ones((ny, nx), bool)

    def visit(t):
        j, i = t[0] * BLOCK, t[1] * BLOCK
        a, b = max(j - TURNS, 0), max(i - TURNS, 0)
        w = slice(a, j + BLOCK + TURNS), slice(b, i + BLOCK + TURNS)
        q = _rounds(z[w], fixed[w], g[w], TURNS)[j - a:, i - b:][:BLOCK, :BLOCK]
        return t, q, float((z[j:j + BLOCK, i:i + BLOCK] - q).max()) > 0.02
    with ThreadPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        while live.any():
            done = list(pool.map(visit, np.argwhere(live)))
            moved = np.zeros_like(live)
            z = z.copy()
            for (j, i), q, m in done:
                z[j * BLOCK:(j + 1) * BLOCK, i * BLOCK:(i + 1) * BLOCK] = q
                moved[j, i] = m
            live = ndimage.binary_dilation(moved, np.ones((3, 3)))
    return z


def _fluted(G, X, Z, foot, w, crest):
    """gullies down the faces and ribs between them, each from its own place at the foot (the valley's line, foot: its cell) up to the
    crest: the finer join the larger downhill, and round a valley's head they run together. Where the foot leaps from one valley to the
    next off a crest there is a rib, or the leap would stand as a step"""
    drop = np.maximum(G - ndimage.map_coordinates(G, foot, order=0, mode='nearest'), 0.0)
    x = X + (1.0 - SPREAD) * (X[0, 0] + foot[1] * C - X)
    z = Z + (1.0 - SPREAD) * (Z[0, 0] + foot[0] * C - Z)
    x, z = x + 40.0 * noise(X, Z, 300.0, 9411) + 14.0 * noise(X, Z, 110.0, 9412), z + 40.0 * noise(X, Z, 300.0, 9413) + 14.0 * noise(X, Z, 110.0, 9414)
    cut = np.zeros(G.shape, np.float32)
    for size, share, deep, seed in FLUTES:
        r = np.clip(1.09 - np.sqrt(noise(x, z, size, seed) ** 2 + 0.0036) * 1.5, 0.0, 1.0)              # 1 along a gully's bed
        cut += np.minimum(share * drop, deep) * (r * r - 0.35)
    cut *= 0.35 + 0.85 * smooth(-0.35, 0.55, noise(X + 900.0, Z - 700.0, 1300.0, 9403))        # (one flank cut deep, the next nearly whole)
    leap = np.zeros(G.shape, bool)
    for f in foot:
        leap[:, 1:] |= np.abs(np.diff(f, axis=1)) > 5.0
        leap[1:] |= np.abs(np.diff(f, axis=0)) > 5.0
    leap &= ndimage.maximum_filter(crest, 7) < 0.25
    off = smooth(1.0, 7.0, ndimage.distance_transform_edt(~leap)) if leap.any() else 1.0
    return G - ndimage.gaussian_filter(cut * w * off, 0.6)


def border(H, X, Z, inside):
    """drawn metres inside a range's own border, which wanders, and takes in a wall that stands along it; inside: metres inside its ruled one"""
    k = 4
    a, b = np.gradient(ndimage.gaussian_filter(H[::k, ::k].astype(np.float32), 160.0 / C / k), C * k)
    wall = np.clip(1.8 * ndimage.gaussian_filter(smooth(0.45, 0.95, np.hypot(a, b)), 220.0 / C / k), 0.0, 1.0)
    wall = _finer(wall, k, H.shape) * smooth(-SCARP, -0.3 * SCARP, inside)
    return inside - 500.0 + SCARP * wall + sum(far * noise(X, Z, size, seed) for size, far, seed in WAVER)


def _sunk(in_, tops, was, h, to, fixed, way, bank):
    """each bowl's floor let down until the slopes of the valleys round it, which are not its own, pass over it with RIM to spare. One that
    would have to sink too far is no bowl. in_ and tops are changed in place"""
    root = _ends(to)
    owner = np.where(fixed.ravel()[root], in_.ravel()[root], -1).reshape(h.shape)
    far = 30
    for b, s in enumerate(ndimage.find_objects(in_, len(tops) - 1), 1):
        if s is None:
            continue
        w = tuple(slice(max(t.start - far, 0), min(t.stop + far, n)) for t, n in zip(s, h.shape))
        d = np.maximum(ndimage.distance_transform_edt(in_[w] != b) - 1.0, 0.0) * STREW
        k = (owner[w] != b) & (way[w] | fixed[w])
        if not k.any():
            continue
        t = float((h[w] + d)[k].min()) - RIM * (0.75 + 0.75 * float(_hashed(np.int64(b), np.int64(0), 81)))
        if t < was[b] - SINK or (bank[in_ == b] > tops[b]).mean() > 0.2:
            in_[in_ == b] = 0
        elif t < tops[b]:
            tops[b] = t


def _finer(F, k, shape):
    """a field of every kth cell on them all"""
    j, i = np.arange(shape[0]) / k, np.arange(shape[1]) / k
    j0, i0 = np.minimum(j.astype(int), F.shape[0] - 1), np.minimum(i.astype(int), F.shape[1] - 1)
    j1, i1 = np.minimum(j0 + 1, F.shape[0] - 1), np.minimum(i0 + 1, F.shape[1] - 1)
    u, v = (i - i0).astype(np.float32)[None, :], (j - j0).astype(np.float32)[:, None]
    return (F[j0][:, i0] * (1 - u) + F[j0][:, i1] * u) * (1 - v) + (F[j1][:, i0] * (1 - u) + F[j1][:, i1] * u) * v


def _wear(H, broad, M, edge, least, x0, z0, bowl, tops, R, tell):
    """STEPS of wear. -> the points; their heights over the broad one; which are fixed; the point below each; what drains by it; where a
    valley begins; the bowl whose floor each is on; the bowls' levels"""
    P = Points(H.shape)
    x, z = x0 + P.u.astype(np.float64), z0 + P.v.astype(np.float64)
    m, mean, h = P.of(M), P.of(broad), P.of(H - broad)
    held, bank, was = m <= 0.02, P.of(least, 2.0 * C), tops.copy()
    in_ = np.where(held, 0, bowl[R.row(P.v, P.u)])                 # 0: on none
    h, fixed = np.where(in_ > 0, tops[in_] - mean, h).astype(np.float32), held | (in_ > 0)
    lift = np.clip(0.95 + 0.45 * noise(x, z, 3600.0, 563) + 0.2 * noise(x, z, 1300.0, 564), 0.3, 1.7) * np.clip(m * 1.5, 0.0, 1.0)
    lift = (LONG * lift * (0.10 + 0.90 * smooth(0.0, HILLS, P.of(edge)))).astype(np.float64)
    stand = _slope(ROCK + 6.0 * noise(x, z, 2600.0, 501) + 4.0 * noise(x, z, 900.0, 502)) * np.float32(0.95)
    head = HEAD * 1e6 * 2.0 ** (1.9 * noise(x, z, 1700.0, 561) + 0.9 * noise(x, z, 600.0, 562))
    for k in range(STEPS + 1):
        to, d = P.down(h, fixed)
        to = P.out(h, fixed, to)[0]
        area = _gathered(to, STREW * STREW).reshape(h.shape)
        if k and k % 4 == 0:                                       # the bowls' floors, under the valleys beyond their rims
            _sunk(in_, tops, was, h + mean, to, fixed, area > head, bank + mean)
            h, fixed = np.where(in_ > 0, tops[in_] - mean, h).astype(np.float32), held | (in_ > 0)
        if k == STEPS:
            break
        F = LONG * (area * 1e-6) ** THETA / d / GRADE * np.clip(m * 3.0, 0.0, 1.0) * smooth(0.4, 1.4, area / head)
        F = np.where((to.reshape(h.shape) == P.me) | (h.ravel()[to].reshape(h.shape) >= h), 0.0, F)
        t = _cut(h + lift, F, to).astype(np.float32)
        h = P.fallen(np.where(fixed, h, np.maximum(t, bank)), fixed, stand, 8)
    k = np.unique(in_)[1:]
    tell('%d points; %d of %d bowls kept, sunk by %.0f m on average' % (h.size, len(k), len(tops) - 1, (was - tops)[k].mean() if len(k) else 0.0))
    return P, h, fixed, to, area, head, in_, tops


def worn(H, x0, z0, free, wet, inside, gullied=None, say=None):
    """H: the ground, its corner at x0, z0; free: 0 where it is held, to 1; wet: water, lakes and rivers; inside: metres inside the range's
    border (less than 0 outside). gullied(G, X, Z, weight): the caller's gullies. -> the ground; how much of it is the range's, 0 to 1"""
    T0 = time.time()
    tell = lambda s: say and say('  a worn range: %s (%.0f s)' % (s, time.time() - T0))
    jj, ii = np.mgrid[0:H.shape[0], 0:H.shape[1]].astype(np.float32)
    X, Z = x0 + ii.astype(np.float64) * C, z0 + jj.astype(np.float64) * C
    off = ndimage.distance_transform_edt(~wet).astype(np.float32) * np.float32(C)
    edge = border(H, X, Z, inside).astype(np.float32)
    M = (smooth(0.0, 1300.0, edge) * free * smooth(60.0, 700.0, off)).astype(np.float32)
    broad = ndimage.gaussian_filter(H.astype(np.float32), BROAD / C)
    G0, hold = H - broad, M <= 0.0
    # ---- the bowls: the land's own hollows, read off it in rows
    R = Points(H.shape, 0.0)
    a, held, km2 = R.of(H), R.of(M) <= 0.02, STREW * STREW * 1e-6
    deep = R.hollows(a, held)
    lab, n = ndimage.label(deep > 0)
    wide, most = ndimage.sum(deep > 0, lab, range(1, n + 1)) * km2, ndimage.maximum(deep, lab, range(1, n + 1))
    where, bowl, tops = ndimage.find_objects(lab), np.zeros(a.shape, np.int32), [0.0]
    for k in np.nonzero((most > BOWL[0]) & (wide > BOWL[1]))[0]:
        s = where[k]
        w, t = lab[s] == k + 1, float(a[s][lab[s] == k + 1].min()) + min(0.22 * float(most[k]), 45.0)
        f = ndimage.binary_opening(w & (a[s] < t + 6.0 * noise(x0 + R.u[s].astype(np.float64), z0 + R.v[s].astype(np.float64), 300.0, 77)))
        if f.sum() * km2 > BOWL[2]:
            bowl[s] = np.where(f, len(tops), bowl[s])
            tops.append(t)
    tops = np.float32(tops)
    # ---- no lower than this: a shoulder under what is held (every second cell will do)
    e = slice(None, None, 2), slice(None, None, 2)
    x, z = X[e], Z[e]
    least = -_up_from(np.where(hold[e], -G0[e], np.float32(3e4)).astype(np.float32), hold[e],
                      _slope(SIDE + 7.0 * noise(x, z, 1500.0, 541) + 5.0 * noise(x, z, 420.0, 542)), 2.0 * C)
    least = np.maximum(least, -2e4).astype(np.float32)
    P, h, fixed, to, area, head, in_, tops = _wear(H, broad, M, edge, least, x0, z0, bowl, tops, R, tell)
    left = np.unique(in_)[1:]
    # ---- its valleys as lines, their corners off, on the cells
    u, v, hr, ar = P.u.ravel().copy(), P.v.ravel().copy(), h.ravel(), area.ravel()
    way = (area > head).ravel() & ~fixed.ravel()
    o = np.argsort(ar, kind='stable')
    o = o[way[o]]
    above = np.full(h.size, -1)
    above[to[o]] = o                                               # (the last one written drains the most)
    k = way & (above >= 0) & (to != P.me.ravel())
    for _ in range(3):
        u[k], v[k] = 0.5 * u[k] + 0.25 * (u[above[k]] + u[to[k]]), 0.5 * v[k] + 0.25 * (v[above[k]] + v[to[k]])
    i = np.nonzero(way)[0]
    far = np.hypot(u[to[i]] - u[i], v[to[i]] - v[i])
    i, far = i[far < 2.8 * STREW], far[far < 2.8 * STREW]            # (not the leaps out of a pit)
    n = np.ceil(far / 9.0).astype(int) + 1
    q = np.repeat(np.arange(len(i)), n)
    f = (np.arange(len(q)) - np.repeat(np.cumsum(n) - n, n)) / np.repeat(np.maximum(n - 1, 1), n)
    a, r = i[q], to[i[q]]
    c = (np.clip(np.round((v[a] * (1 - f) + v[r] * f) / C).astype(int), 0, H.shape[0] - 1),
         np.clip(np.round((u[a] * (1 - f) + u[r] * f) / C).astype(int), 0, H.shape[1] - 1))
    bed, by, fall = np.full(H.shape, np.float32(3e4)), np.zeros(H.shape, np.float32), np.zeros(H.shape, np.float32)
    np.minimum.at(bed, c, (hr[a] * (1 - f) + hr[r] * f).astype(np.float32))
    np.maximum.at(by, c, (ar[a] * 1e-6).astype(np.float32))
    np.maximum.at(fall, c, ((hr[i] - hr[to[i]]) / np.maximum(far, 20.0))[q].astype(np.float32))
    # ---- and the ground up from them
    on = np.where(np.isin(bowl, left), bowl, 0)
    level, top = np.zeros(H.shape, bool), np.zeros(H.shape, np.float32)
    if len(left):
        level = R.on(ndimage.gaussian_filter((on > 0).astype(np.float32), 0.8), jj, ii) > 0.45
        k = ndimage.distance_transform_edt(on == 0, return_distances=False, return_indices=True)
        top = tops[on[k[0], k[1]][R.row(jj * C, ii * C)]] - broad
    bed = np.where(hold, G0, np.where(level, top, bed)).astype(np.float32)
    line = (by > 0) | level
    d, k = ndimage.distance_transform_edt(~line, return_indices=True)
    d = (d * C).astype(np.float32)
    q, r = (d / (d + 60.0) / C * sum(far * noise(X + s, Z, size, seed) for size, far, seed in WARP) for s in (0.0, 7000.0))
    d = np.minimum(ndimage.map_coordinates(d, [jj + q, ii + r], order=1, mode='nearest'), d + 60.0)
    foot, by = k.astype(np.float32), np.where(level, np.float32(1.0), by)[k[0], k[1]]
    fall = ndimage.maximum_filter(np.minimum(fall, 2.0), 5)[k[0], k[1]]
    even = np.clip(M * 1.5, 0.0, 1.0)
    half = FLOOR * np.clip(by / 0.3, 0.05, 30.0) ** 0.38 * (1.0 + 0.55 * noise(X, Z, 800.0, 571) + 0.35 * noise(X, Z, 230.0, 574)) * even
    up = RUN * np.clip(by / 0.5, 0.05, 1.5) ** 0.4 * (1.0 + 0.8 * noise(X, Z, 560.0, 572) + 0.5 * noise(X, Z, 190.0, 573)) * even
    s1, s2 = smooth(-14.0, 14.0, d - half), smooth(-0.35, 0.35, (d - half - up) / np.maximum(up, 40.0))
    rock = _slope(ROCK + 6.0 * noise(X, Z, 2600.0, 501) + 4.0 * noise(X, Z, 900.0, 502) + 3.0 * noise(X, Z, 260.0, 503))
    g = 0.07 * (1.0 - s1) + s1 * (_slope(SCREE + 3.0 * noise(X, Z, 240.0, 552)) * (1.0 - s2) + rock * s2)
    g = np.maximum(g, 1.12 * fall * (1.0 - 0.5 * smooth(150.0, 500.0, d))).astype(np.float32)      # (never flatter than its bed: that would stand as a dam)
    G = _up_from(bed, hold | level, g)                             # (a bed too: one that another valley undercuts would stand as a wall)
    t = _finer(least, 2, H.shape)
    G = np.where(hold, G0, np.where(level, top, np.maximum(G, t))).astype(np.float32)
    # ---- crests: half a cell of them off (cut sharp on the cells they are a saw), and crags on them; gullies down the faces
    own = (np.clip(M * 2.0, 0.0, 1.0) * ~(hold | level)).astype(np.float32)
    G = G + (ndimage.gaussian_filter(G, 0.65) - G) * own
    k = ndimage.gaussian_filter(level.astype(np.float32), 1.5)
    G = G + (ndimage.gaussian_filter(G, 1.1) - G) * np.clip(5.0 * k * (1.0 - k), 0.0, 1.0) * ~hold
    crest = smooth(0.5, 1.8, -(ndimage.gaussian_filter(G, 2.0, order=(2, 0)) + ndimage.gaussian_filter(G, 2.0, order=(0, 2))) * 4.0 / C)
    G = _fluted(G, X, Z, foot, own * s2, crest)
    if gullied is not None:
        G = gullied(G, X, Z, own)
    G = G + CRAG * crest * own * (0.9 * np.maximum(noise(X, Z, 150.0, 581), 0.0) + 0.6 * np.maximum(noise(X, Z, 62.0, 582), 0.0))
    much = smooth(0.0, 0.6, M).astype(np.float32)
    tell('%.0f km of valleys, %.1f km2 of bowls' % (far.sum() * 1e-3, level.sum() * C * C * 1e-6))
    return (H + (G + broad - H) * much).astype(np.float32), much
