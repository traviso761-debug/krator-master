"""THE LONG TRAILS' LINES (openworld/xanadu-sphere/trails.json): where each trail between the towns runs, laid on the land as the game leaves it.

    python openworld/xanadu-sphere/tools/lay_trail_lines.py                                        check the lines against the land
    python openworld/xanadu-sphere/tools/lay_trail_lines.py --lay=0 --from=2200 --to=4000          lay trail 0 again between so many metres
                                                                                                   along it, round what stands there now
    ... --via=s,t;s,t  through these points    --cap=0.11  no steeper than this    --coarse=2  on a grid of so many cells (16 m): 1 to 2 on
                                                                                                   flat land, 3 to 4 up a mountain

bake_drawn_ground.py shapes the land round these lines (no valley across one, no raised spur under it) and lays the trails on them last. Until
2026-12-27 it chose the lines itself, in each bake again, on the land before anything was cut into it: they ran through Lake Erehwon's villages,
across the face of Theodiga's quay and into the lake and the gorge the dam's cut opens, up to 224 m over the ground there. The land as the game
leaves it, with every town's lots, is what godot/tools/xanadu_trail_ground.gd writes: RUN THAT FIRST, and again when a town, a cut or a river by
a trail has moved. Then this, and when it has laid a line the bake, that script and this once more: the land has been shaped round it since.

THE SEARCH is the least-cost walk over that land, as the corridor's is (bake_corridor.trail), and its heading is part of where it stands, so
that a turn has a price: a mountain trail climbs in a few long legs. Dear to it are height won steeper than CAP, turns, hillsides over SIDE,
ground the game cuts deeper than CUT (a town's or the dam's, and it moves with them), the floors of Lake Erehwon's villages, and a river's own
line and a village's roads, which it may cross but not follow. Shut to it are the lakes, every lot grown by LOT_PAD, and ground that falls away
over WALL.
All in drawn metres (the sphere's frame), as the bake. No heights are kept: the bake grades the line on its land (bake_corridor.bench), the game
on its own (godot/krator/trail_bench.gd).
"""
import json
import os
import sys

import numpy as np
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import bake_corridor as BC  # noqa: E402

LINES = os.path.join(BC.ROOT, 'openworld', 'xanadu-sphere', 'trails.json')
LAND = os.path.join(BC.ROOT, 'openworld', 'xanadu-sphere', '.cache', 'trail-ground')
LOT_PAD = 14.0          # metres clear of a lot: a trail's ledge with its slopes (trail_bench.gd HALF + OUT) and a step
WALL = 1.2              # rise over run: past it the land is a cut's face or a cliff, no place for a ledge
CUT = 4.0               # metres the game may cut or fill the baked land before the search shuns it, and by how much the cost grows from there
CUT_COST = 0.25
FLOOR = 250.0           # metres from a lake village's lots and ways to where its floor has eased out (godot/xsphere/xs_lake_mount.gd CUT_EASE). How deep
FLOOR_COST = 4.0        # that cuts hangs on where the bake ended the rim's valleys: over 200 m on one machine's land, nothing on another's
SIDE = 0.4              # rise over run: a steeper hillside costs more (the deeper a ledge is cut), and by how much
SIDE_COST = 3.0
ALONG = 4.0             # the cost of following a river's line or a village's road
STEEP = 6.0             # what height won steeper than CAP costs, for each metre of the walk that would have won it at CAP
HAIRPIN = 200.0         # metres of level walk a turn right round costs (a mountain trail makes few of them, and long legs), a lesser turn in proportion
TURN = 10.0             # metres: a hairpin's radius, and half the way between its legs (two ledges and the bank between them)
BESIDE = (32.0, 80.0)   # a trail within so many metres of a river's line for longer than so many runs in its channel (the bake's check 10b)
# the walk's headings (dj, di), round the compass
RING = sorted(set(BC.NEIGH) | {(-j, -i) for j, i in BC.NEIGH}, key=lambda m: np.arctan2(m[0], m[1]))
STEP = 5.0
THIN = 0.2              # metres a point may lie off the line without being kept in the file


class Land:
    """the land xanadu_trail_ground.gd wrote, in the shape bake_corridor's walk reads a world (H, wet, cell, s0, t0, rivers)"""

    def __init__(self, folder=LAND):
        if not os.path.exists(os.path.join(folder, 'land.json')):
            sys.exit('no land at %s: run godot/tools/xanadu_trail_ground.gd first (its header has the command)' % folder)
        J = json.load(open(os.path.join(folder, 'land.json'), encoding='utf-8'))
        read = lambda n: np.fromfile(os.path.join(folder, n + '.f32'), np.float32).reshape(J['nz'], J['nx']).astype(float)
        self.H, self.baked, lake = read('ground'), read('baked'), read('lake')
        self.cell, self.s0, self.t0 = float(J['cell']), float(J['s0']), float(J['t0'])
        self.lake = np.isfinite(lake) & (lake > self.H - 0.5)
        self.rivers = [{'id': r['id'], 'pts': np.array(r['pts'], float)} for r in J['rivers'] if len(r['pts']) > 1]
        self.lots = [(L['of'], np.array(L['q'], float)) for L in J['lots']]
        self.ways = [(W['of'], W['cls'], np.array(W['pts'], float)) for W in J['ways'] if len(W['pts']) > 1]
        self.floors = [resample(q, 8.0) for of, q in [(of, np.vstack([q, q[:1]])) for of, q in self.lots] + [(w[0], w[2]) for w in self.ways]
                       if of in J['floors']]
        self.cut = np.abs(self.H - self.baked)
        gz, gx = np.gradient(self.H, self.cell)
        self.slope = np.hypot(gx, gz)

    def to_cells(self, P):
        return (np.asarray(P, float) - (self.s0, self.t0)) / self.cell

    def at(self, G, P):
        """grid G at the points P"""
        q = self.to_cells(P)
        return ndimage.map_coordinates(G.astype(float), [q[:, 1], q[:, 0]], order=1, mode='nearest')

    def off_lots(self, P, far=60.0):
        """the metres from each point to the nearest lot (0 on one, FAR where none is so near), and whose it is"""
        P = np.asarray(P, float)
        d, who = np.full(len(P), far), np.full(len(P), '', object)
        mid = np.array([q.mean(0) for _, q in self.lots])
        r = np.array([np.hypot(*(q - c).T).max() for (_, q), c in zip(self.lots, mid)])
        for (of, q), js in zip(self.lots, cKDTree(P).query_ball_point(mid, r + far)):
            if not js:
                continue
            e = np.roll(q, -1, axis=0) - q
            v = P[js][:, None] - q
            side = e[:, 0] * v[..., 1] - e[:, 1] * v[..., 0]
            t = np.clip((v * e).sum(2) / np.maximum((e * e).sum(1), 1e-9), 0.0, 1.0)
            x = np.hypot(*np.moveaxis(v - e * t[..., None], 2, 0)).min(1)
            x[(side >= 0).all(1) | (side <= 0).all(1)] = 0.0
            k = np.asarray(js)[x < d[js]]
            d[k], who[k] = x[x < d[js]], of
        return d, who

    def on_floor(self, P):
        """whether each point lies on the floor the game lays for a lake village (FLOOR)"""
        return cKDTree(np.vstack(self.floors or [np.full((1, 2), 1e9)])).query(P, distance_upper_bound=FLOOR)[0] < FLOOR

    def walk(self, a, b, cap, coarse, margin=1500.0):
        """the least-cost walk from a to b, its corners not yet rounded, or None"""
        a, b, c, st = np.asarray(a, float), np.asarray(b, float), self.cell, coarse
        q = self.to_cells([np.minimum(a, b) - margin, np.maximum(a, b) + margin])
        i0, j0 = np.maximum(np.floor(q[0]).astype(int), 0)
        i1, j1 = np.minimum(np.ceil(q[1]).astype(int) + 1, self.H.shape[::-1])
        box = np.s_[j0:j1, i0:i1]
        S, T = np.meshgrid(self.s0 + np.arange(i0, i1) * c, self.t0 + np.arange(j0, j1) * c)
        Q = np.stack([S.ravel(), T.ravel()], 1)
        shut = self.lake[box] | (self.slope[box] > WALL) | (self.off_lots(Q)[0].reshape(S.shape) < LOT_PAD)
        near = lambda p: np.hypot(S - p[0], T - p[1]) < 1.5 * st * c      # (the ends stay open: a road's head stands among its lots)
        shut &= ~(near(a) | near(b))
        dear = (1.0 + CUT_COST * np.maximum(self.cut[box] - CUT, 0.0)) * (1.0 + SIDE_COST * np.maximum(self.slope[box] - SIDE, 0.0))
        dear[self.on_floor(Q).reshape(S.shape)] *= FLOOR_COST
        line = np.zeros(S.shape, bool)
        for pts in [r['pts'] for r in self.rivers] + [w[2] for w in self.ways]:
            ii, jj = np.round(self.to_cells(resample(pts, c * 0.5)) - (i0, j0)).astype(int).T
            k = (ii >= 0) & (jj >= 0) & (ii < line.shape[1]) & (jj < line.shape[0])
            line[jj[k], ii[k]] = True
        dear[line] *= ALONG
        # every ST-th cell, with what lies round it (a pond between two of them shuts both)
        H = self.H[box][::st, ::st]
        shut, dear = (ndimage.maximum_filter(G, st + 1)[::st, ::st] for G in (shut, dear))
        nz, nx, n = *H.shape, H.size
        cell = np.arange(n).reshape(nz, nx)
        rows, cols, cost = [], [], []
        for h, (dj, di) in enumerate(RING):
            here = np.s_[max(0, -dj):nz - max(0, dj), max(0, -di):nx - max(0, di)]
            to = lambda G, i, j: G[here[0].start + j:here[0].stop + j, here[1].start + i:here[1].stop + i]
            mids = [(di // 2, dj // 2), (di - di // 2, dj - dj // 2)]           # (a long move by the two cells it passes between)
            L = st * c * np.hypot(di, dj)
            hm = 0.5 * (to(H, *mids[0]) + to(H, *mids[1]))
            up = np.abs(hm - H[here]), np.abs(to(H, di, dj) - hm)
            over = sum(np.maximum(u - 0.5 * cap * L, 0.0) for u in up)
            w = (L * (1.0 + BC.K_G * (sum(up) / L) ** 2) + STEEP * over / cap) * 0.5 * (dear[here] + to(dear, di, dj))
            ok = ~(shut[here] | to(shut, di, dj) | to(shut, *mids[0]) | to(shut, *mids[1]))
            rows += [cell[here][ok] + h * n, cell.ravel() + h * n, cell.ravel() + (h + 1) % len(RING) * n]
            cols += [to(cell, di, dj)[ok] + h * n, cell.ravel() + (h + 1) % len(RING) * n, cell.ravel() + h * n]
            cost += [w[ok], np.full(n, 2.0 * HAIRPIN / len(RING)), np.full(n, 2.0 * HAIRPIN / len(RING))]
        G = coo_matrix((np.concatenate(cost), (np.concatenate(rows), np.concatenate(cols))), shape=(len(RING) * n,) * 2).tocsr()
        at = lambda p: int(np.argmin(np.where(shut, np.inf, np.hypot(S[::st, ::st] - p[0], T[::st, ::st] - p[1]))))
        ends = at(b) + n * np.arange(len(RING))
        far, prev, _ = dijkstra(G, indices=at(a) + n * np.arange(len(RING)), return_predecessors=True, min_only=True)
        k = ends[np.argmin(far[ends])]
        if not np.isfinite(far[k]):
            return None
        way = []
        while k >= 0:
            if not way or way[-1] != k % n:
                way.append(k % n)
            k = prev[k]
        way = np.array(way[::-1])
        R = np.stack([S[::st, ::st].ravel()[way], T[::st, ::st].ravel()[way]], 1)
        return np.vstack([a, R[1:-1], b])


def arc(P):
    return np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])


def resample(P, step=STEP):
    s = arc(P)
    u = np.concatenate([np.arange(0.0, s[-1], step), [s[-1]]])
    return np.c_[np.interp(u, s, P[:, 0]), np.interp(u, s, P[:, 1])]


def tight(P):
    """the pairs of points where the line turns inside TURN or its legs lie under two TURN apart, and the metres each pair lacks: on a
    circle of radius r two points a along it are 2 r sin(a / 2r) apart, and from half a turn on the legs keep 2 r"""
    s, k = arc(P), cKDTree(P).query_pairs(2.0 * TURN, output_type='ndarray')
    a = np.abs(s[k[:, 1]] - s[k[:, 0]])
    lack = 2.0 * TURN * np.sin(np.minimum(a / (2.0 * TURN), 0.5 * np.pi)) - np.hypot(*(P[k[:, 1]] - P[k[:, 0]]).T)
    return k[lack > 0.5], lack[lack > 0.5]


def open_turns(P, rounds=600):
    """the line's hairpins opened out until none is tight; its ends stay"""
    P = resample(P)
    for _ in range(rounds):
        k, lack = tight(P)
        if not len(k):
            break
        v = P[k[:, 1]] - P[k[:, 0]]
        v *= (0.15 * lack / np.maximum(np.hypot(*v.T), 0.5))[:, None]
        push, n = np.zeros(P.shape), np.zeros(len(P))
        for i, sg in ((0, -1.0), (1, 1.0)):
            np.add.at(push, k[:, i], sg * v)
            np.add.at(n, k[:, i], 1.0)
        P = P + push / np.maximum(n, 1.0)[:, None]
        # (and faired there, or it would crease between two pushes)
        near = np.flatnonzero(ndimage.binary_dilation(n > 0, iterations=4)[1:-1]) + 1
        P[near] += 0.2 * (P[near - 1] - 2.0 * P[near] + P[near + 1])
        P = resample(np.vstack([P[:1], P[1:-1], P[-1:]]))
    return P


def thin(P, off=THIN):
    """the points without which the line lies further than OFF from where it runs (Douglas and Peucker)"""
    keep, todo = {0, len(P) - 1}, [(0, len(P) - 1)]
    while todo:
        a, b = todo.pop()
        if b - a < 2:
            continue
        e = P[b] - P[a]
        v = P[a + 1:b] - P[a]
        t = np.clip(v @ e / max(e @ e, 1e-9), 0.0, 1.0)
        d = np.hypot(*(v - t[:, None] * e).T)
        k = int(np.argmax(d))
        if d[k] > off:
            keep.add(a + 1 + k)
            todo += [(a, a + 1 + k), (a + 1 + k, b)]
    return P[sorted(keep)]


def lay(W, stops, cap, coarse):
    """the walks from each of STOPS to the next, as one line with its corners rounded"""
    out = [np.asarray(stops[0], float)[None]]
    for a, b in zip(stops[:-1], stops[1:]):
        R = W.walk(a, b, cap, coarse)
        if R is None:
            sys.exit('no walk from %.0f, %.0f to %.0f, %.0f under %.2f' % (*a, *b, cap))
        out.append(R[1:])
    return BC.smooth(np.vstack(out), step=STEP, passes=2)


def join(*parts):
    """lines end to end, each corner between two of them rounded over 40 m"""
    P, n = np.vstack(parts), 8
    Q = ndimage.uniform_filter1d(P, n + 1, axis=0, mode='nearest')
    for k in np.cumsum([len(p) for p in parts])[:-1]:
        lo, hi = max(k - n, 1), min(k + n, len(P) - 1)
        P[lo:hi] = Q[lo:hi]
    return resample(P)


def crossings(W, P):
    """where the line goes over a river: [(metres along it, the river's id)]"""
    out, s = [], arc(P)
    a, b = P[:-1], P[1:]
    for r in W.rivers:
        p, q = r['pts'][:-1], r['pts'][1:]
        lo, hi = np.minimum(p, q), np.maximum(p, q)
        near = np.flatnonzero((hi >= P.min(0)).all(1) & (lo <= P.max(0)).all(1))
        for i in near:
            u, v = q[i] - p[i], b - a
            den = v[:, 0] * u[1] - v[:, 1] * u[0]
            w = p[i] - a
            with np.errstate(divide='ignore', invalid='ignore'):
                t = (w[:, 0] * u[1] - w[:, 1] * u[0]) / den
                x = (w[:, 0] * v[:, 1] - w[:, 1] * v[:, 0]) / den
            for k in np.flatnonzero((t >= 0) & (t < 1) & (x >= 0) & (x < 1)):
                out.append((float(s[k]), r['id']))
    return sorted(out)


def look(W, rec, say=print):
    """what is wrong with a line, as text; the rest is said"""
    P = resample(np.array(rec['pts'], float))
    s = arc(P)
    h, cut = BC.bench(W, P)
    d, who = W.off_lots(P)
    xs = crossings(W, P)
    dry = np.ones(len(P), bool)
    for x, _ in xs:
        dry &= np.abs(s - x) > 60.0
    ends = (s < 60.0) | (s > s[-1] - 60.0)      # (a trail begins and ends among a town's houses)
    grade = np.abs(np.diff(h)) / np.maximum(np.diff(s), 0.1)
    say('%s: %.0f m; %.0f m from a lot at the nearest (%s); cut or filled %.1f m at 95 of 100 points off the rivers, %.1f at most; the game\'s '
        'own cuts under it up to %.1f m; over %s' % (
            rec['id'], s[-1], d[~ends].min(), who[~ends][int(np.argmin(d[~ends]))], np.percentile(np.abs(cut[dry]), 95), np.abs(cut[dry]).max(),
            W.at(W.cut, P).max(), ', '.join('%s at %.0f m' % (i, x) for x, i in xs) or 'no river'))
    bad = []

    def runs(m, what, longer=0.0):
        e = np.flatnonzero(np.diff(np.concatenate([[0], m.astype(int), [0]])))
        for a, b in zip(e[::2], e[1::2]):
            if s[b - 1] - s[a] >= longer:
                bad.append('%s: %s from %.0f to %.0f m (%.0f, %.0f)' % (rec['id'], what, s[a], s[b - 1], *P[(a + b) // 2]))
    k, lack = tight(P)
    m = np.zeros(len(P), bool)
    m[k[lack > 0.2 * TURN].ravel()] = True
    runs(m, 'too tight a turn')
    runs((d < LOT_PAD - 1.0) & ~ends, 'too near a lot')
    runs(W.at(W.lake, P) > 0.5, 'in a lake')
    runs(W.on_floor(P), 'on a village\'s floor')
    runs(cKDTree(np.vstack([resample(r['pts']) for r in W.rivers])).query(P)[0] < BESIDE[0], 'along a river', BESIDE[1])
    runs((np.abs(cut) > 6.0) & dry, 'cut or filled over 6 m')
    runs(np.concatenate([grade > BC.GRADE_CAP + 0.005, [False]]), 'steeper than the cap')
    return bad


def read():
    return json.load(open(LINES, encoding='utf-8'))


def write(doc):
    with open(LINES, 'w', encoding='utf-8', newline='\n') as f:
        f.write('{\n "about": %s,\n "k": %g,\n "trails": [\n' % (json.dumps(doc['about'], ensure_ascii=False), doc['k']))
        f.write(',\n'.join('  {"id": %s, "from": %s, "to": %s,\n   "pts": %s}' % (
            *(json.dumps(t[k], ensure_ascii=False) for k in ('id', 'from', 'to')),
            json.dumps([[round(float(a), 1), round(float(b), 1)] for a, b in t['pts']])) for t in doc['trails']))
        f.write('\n ]\n}\n')


def main():
    opt = dict(a[2:].split('=', 1) for a in sys.argv[1:] if a.startswith('--') and '=' in a)
    W, doc = Land(), read()
    if 'lay' in opt:
        t = doc['trails'][int(opt['lay'])]
        P = resample(np.array(t['pts'], float))
        s = arc(P)
        a, b = (min(int(np.searchsorted(s, float(opt.get(k, v)))), len(P) - 1) for k, v in (('from', 0.0), ('to', s[-1])))
        via = [[float(x) for x in v.split(',')] for v in opt['via'].split(';')] if 'via' in opt else []
        R = lay(W, [P[a], *via, P[b]], float(opt.get('cap', 0.11)), int(opt.get('coarse', 2)))
        t['pts'] = thin(open_turns(join(*(p for p in (P[:a], R, P[b + 1:]) if len(p))))).tolist()
        write(doc)
    bad = [x for t in doc['trails'] for x in look(W, t)]
    for x in bad:
        print('  ' + x)
    print('the trails\' lines: %s' % ('clear' if not bad else '%d stretches to mend' % len(bad)))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
