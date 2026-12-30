"""THE RESIDENTS' WAYS: data/walk.json, made of what tools/walk_raw.gd, drawn.gd and dump_plan.gd wrote into one folder (CITADEL_RAW), and of tools/places.py.

    CITADEL_RAW=<folder> python3 make_walk.py [--zone=<zone>]        (numpy, scipy)

The flood knows three hundred thousand cells one can stand on, half a metre apart. Nobody walks like that. Here every room gets the few straight lines people would walk in it: from door
to door and from the doors to wherever somebody stands, sits or sleeps, a line only where every bit of it is free for a whole person, rather in the middle of a passage than along its
wall, and a new line only where the ones there are would mean a detour. What comes out:
    node   [x, y, z, zone, room]                 (numbers of the lists `zones` and `rooms`)
    edge   [a, b, right, left, flag]             how far one may keep to the right going from a to b, and from b to a; flag 1: within a wall, nobody sees one there
    spots  "zone.place": [[x, y, z, yaw, node, how, seat, kind], …]      seat: how high over the floor one sits; the figure's own node is worked out by the sim
    beds   [{room, p, yaw, node, o}, …]
All in the world's axes. A figure looks along +z, so yaw = atan2(dx, dz)."""
import heapq
import json
import math
import os
import re
import sys

import numpy as np
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components, dijkstra
from scipy.spatial import ConvexHull, QhullError, cKDTree

import places
import tops

RAW = os.environ.get('CITADEL_RAW', '.') + '/'
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'data', 'walk.json')
EPS = 1e-6
STEP = 0.25          # of a cell: every eighth of a metre a line is looked at
DETOUR, SLACK = 1.24, 0.5
LANES = (0.65, 0.45, 0.25)

# ------------------------------------------------------------------ the cells
P = np.frombuffer(open(RAW + 'cells.bin', 'rb').read(), np.float32).reshape(-1, 3).astype(float)
E = np.frombuffer(open(RAW + 'edges.bin', 'rb').read(), np.int32).reshape(-1, 2)
W = json.load(open(RAW + 'walk.json'))
PLAN = json.load(open(RAW + 'plan.json'))
N = len(P)
I = np.round(P[:, 0] * 2).astype(int)
K = np.round(P[:, 2] * 2).astype(int)
px, nx, pz, nz = (np.full(N, -1, int) for _ in range(4))
for a, b in ((E[:, 0], E[:, 1]), (E[:, 1], E[:, 0])):
    di, dk = I[b] - I[a], K[b] - K[a]
    for arr, m in ((px, (di == 1) & (dk == 0)), (nx, (di == -1) & (dk == 0)), (pz, (di == 0) & (dk == 1)), (nz, (di == 0) & (dk == -1))):
        arr[a[m]] = b[m]
# a square of four cells is free as a whole when one can go round it: whoever is swept along its four sides has been all over it
sq = np.zeros(N, bool)
_m = (px >= 0) & (pz >= 0)
_a = np.where(_m, pz[px], -1)
_b = np.where(_m, px[pz], -2)
sq[_m & (_a == _b) & (_a >= 0)] = True
# (every cell was come to by the flood, if only by one of the fine ways; crumbs of less than a dozen cells are left out)
_, comp = connected_components(csr_matrix((np.ones(len(E)), (E[:, 0], E[:, 1])), (N, N)), directed=False)
MAIN = np.bincount(comp)[comp] >= 12
# how far a cell is from the edge of the free floor
_full = sq.copy()
for arr in (nx, nz):
    _full &= arr >= 0
_full &= np.where(nx >= 0, sq[nx], False) & np.where(nz >= 0, sq[nz], False)
_d = np.where((nx >= 0) & (nz[nx] >= 0), sq[nz[nx]], False)
_full &= _d
_g = np.nonzero(sq)[0]
_di = np.concatenate([E, np.stack([_g, _a[_g]], 1), np.stack([px[_g], pz[_g]], 1)])
_dl = np.linalg.norm(P[_di[:, 0]] - P[_di[:, 1]], axis=1)
_G = csr_matrix((np.concatenate([_dl, _dl]), (np.concatenate([_di[:, 0], _di[:, 1]]), np.concatenate([_di[:, 1], _di[:, 0]]))), (N, N))
FAR = dijkstra(_G, indices=np.nonzero(~_full)[0], min_only=True)
FAR[~np.isfinite(FAR)] = 9.0


def dear(d):
    return 1.0 + 1.7 * np.maximum(0.0, 1.0 - d) ** 2


DEAR = dear(FAR)
_cost = _dl * (DEAR[_di[:, 0]] + DEAR[_di[:, 1]]) * 0.5
COST = csr_matrix((np.concatenate([_cost, _cost]), (np.concatenate([_di[:, 0], _di[:, 1]]), np.concatenate([_di[:, 1], _di[:, 0]]))), (N, N))
# (plain lists are quicker to ask one by one)
lpx, lnx, lpz, lnz, lsq, lI, lK, lD = px.tolist(), nx.tolist(), pz.tolist(), nz.tolist(), sq.tolist(), I.tolist(), K.tolist(), DEAR.tolist()


def _floor(v):
    f = math.floor(v)
    u = v - f
    if u > 1 - EPS:
        return f + 1, 0.0
    return f, (0.0 if u < EPS else u)


def trace(base, x0, z0, x1, z1):
    """along a straight line in cells, from a point whose square's lower corner is `base`: (the last base, what it cost), or None where it is not free"""
    n = max(1, math.ceil(math.hypot(x1 - x0, z1 - z0) / STEP))
    fi, fk = lI[base], lK[base]
    cost = 0.0
    for s in range(1, n + 1):
        x, z = x0 + (x1 - x0) * s / n, z0 + (z1 - z0) * s / n
        gi, u = _floor(x)
        gk, v = _floor(z)
        for _ in range(4):
            if gi == fi and gk == fk:
                break
            moved = False
            if gi != fi:
                c = lpx[base] if gi > fi else lnx[base]
                if c >= 0:
                    base, moved = c, True
                    fi += 1 if gi > fi else -1
            if gk != fk:
                c = lpz[base] if gk > fk else lnz[base]
                if c >= 0:
                    base, moved = c, True
                    fk += 1 if gk > fk else -1
            if not moved:
                return None
        if gi != fi or gk != fk:
            return None
        if u > 0.0 and v > 0.0:
            if not lsq[base]:
                return None
            cost += 0.5 * (lD[base] + lD[lpz[lpx[base]]])
        elif u > 0.0:
            if lpx[base] < 0:
                return None
            cost += lD[base]
        elif v > 0.0:
            if lpz[base] < 0:
                return None
            cost += lD[base]
        else:
            cost += lD[base]
    return base, cost * math.hypot(x1 - x0, z1 - z0) * 0.5 / n


def line(a, b):
    """what it costs to walk straight from the one cell to the other, or None"""
    r = trace(a, lI[a], lK[a], lI[b], lK[b])
    return r[1] if r is not None and r[0] == b else None


def lane(a, b):
    """how far to the right of the line from a to b one can keep all the way"""
    dx, dz = lI[b] - lI[a], lK[b] - lK[a]
    l = math.hypot(dx, dz)
    if l < 1.0:
        return 0.0
    rx, rz = -dz / l, dx / l          # (y is up, x east, z south: right of +x is +z)
    for w in LANES:
        o = w * 2
        t = trace(a, lI[a], lK[a], lI[a] + rx * o, lK[a] + rz * o)
        if t is None:
            continue
        t = trace(t[0], lI[a] + rx * o, lK[a] + rz * o, lI[b] + rx * o, lK[b] + rz * o)
        if t is None:
            continue
        t = trace(t[0], lI[b] + rx * o, lK[b] + rz * o, lI[b], lK[b])
        if t is not None and t[0] == b:
            return w
    return 0.0


def pull(path):
    """a way of cells as few straight lines, none of them nearer to the walls than the way was"""
    pts = [path[0]]
    for j in range(1, len(path) - 1):
        a, b, c = path[j - 1], path[j], path[j + 1]
        if lI[b] - lI[a] != lI[c] - lI[b] or lK[b] - lK[a] != lK[c] - lK[b] or j % 6 == 0:
            pts.append(b)
    pts.append(path[-1])
    along = [0.0]
    for a, b in zip(pts, pts[1:]):
        along.append(along[-1] + (line(a, b) or 0.0))
    out = [pts[0]]
    i = 0
    while i < len(pts) - 1:
        best = i + 1
        lo, miss = i + 2, 0
        while lo < len(pts) and miss < 9:
            c = line(pts[i], pts[lo])
            if c is not None and c <= (along[lo] - along[i]) * 1.02 + 0.03:
                best, miss = lo, 0
            else:
                miss += 1
            lo += 1
        out.append(pts[best])
        i = best
    return out


# ------------------------------------------------------------------ the rooms
ZONES = sorted({z for z in places.Z} | {r['zone'] for r in PLAN['rooms']})
ROOMS = [r['id'] for r in PLAN['rooms']]
FRAME = {}


def frame(zone):
    if zone not in FRAME:
        f = tops.D + zone + '.json'
        FRAME[zone] = np.array(json.load(open(f))['xf']).reshape(3, 4) if os.path.exists(f) else np.eye(4)[:3]
    return FRAME[zone]


def to_world(zone, x, y, z):
    M = frame(zone)
    return M[:, :3] @ np.array([x, y, z], float) + M[:, 3]


def dist_to(poly, x, z):
    """how far points lie outside a polygon (0 within)"""
    p = np.asarray(poly, float)
    q = np.roll(p, -1, 0)
    inside = np.zeros(len(x), bool)
    far = np.full(len(x), 1e9)
    for a, b in zip(p, q):
        c = ((a[1] > z) != (b[1] > z)) & (x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1] + 1e-12) + a[0])
        inside ^= c
        d = b - a
        t = np.clip(((x - a[0]) * d[0] + (z - a[1]) * d[1]) / max(1e-9, d @ d), 0, 1)
        far = np.minimum(far, np.hypot(x - a[0] - t * d[0], z - a[1] - t * d[1]))
    return np.where(inside, 0.0, far)


GROW, OUT_OF_DOORS = 1.6, 9.0        # how far beyond its outline a room's ways may run
INROOM = {}
HOME = np.full(N, -1)
_best = np.full(N, 1e9)
for j, r in enumerate(PLAN['rooms']):
    q = np.asarray(r['poly'], float)
    o = r.get('open', False)
    grow = OUT_OF_DOORS if o else GROW
    lo, hi = q.min(0) - grow, q.max(0) + grow
    y0, y1 = r['y'] - (7.0 if o else 2.6), r['y'] + (min(r['h'], 12.0) if o else r['h'] + 0.4)
    c = np.nonzero((P[:, 0] > lo[0]) & (P[:, 0] < hi[0]) & (P[:, 2] > lo[1]) & (P[:, 2] < hi[1]) & (P[:, 1] > y0) & (P[:, 1] < y1) & MAIN)[0]
    if len(c) == 0:
        INROOM[j] = c
        continue
    d = dist_to(q, P[c, 0], P[c, 2])
    near = d <= grow      # (what lies on the other side of its wall is none of its floor: a lane behind the barrack, a hand lower than its boards)
    if (d <= 0.05).any():
        _, one = connected_components(_G[c[near]][:, c[near]], directed=False)
        d[np.nonzero(near)[0][~np.isin(one, one[d[near] <= 0.05])]] = 1e9
    INROOM[j] = c[d <= grow]
    # a cell belongs to the room it lies in, else to the nearest one it is not far from
    m, dm = INROOM[j], d[d <= grow]
    s = np.abs(P[m, 1] - r['y']) * (0.4 if o else 1.0) + (3.0 if o else 0.0) + np.where(P[m, 1] < r['y'] - 1.3, 4.0, 0.0) * (0.0 if o else 1.0) + np.where(dm > 0.05, 30.0 + 10.0 * dm, 0.0)
    t = s < _best[m]
    HOME[m[t]] = j
    _best[m[t]] = s[t]
for nm, x0, z0, x1, z1 in getattr(places, 'PLOTS', []):      # and what lies in a garden that is no room of the plan, to the room it is named with
    j = ROOMS.index(nm)
    c = np.nonzero((P[:, 0] > x0) & (P[:, 0] < x1) & (P[:, 2] > z0) & (P[:, 2] < z1) & MAIN & (np.abs(P[:, 1] - PLAN['rooms'][j]['y']) < 3.0))[0]
    HOME[c] = j
    INROOM[j] = np.union1d(INROOM[j], c)
OPEN = {j: bool(r.get('open', False)) for j, r in enumerate(PLAN['rooms'])}
TREE = cKDTree(P[:, [0, 2]])


# ------------------------------------------------------------------ the graph: its nodes are cells, or points of a way of its own (negative numbers)
node_at = {}
extra = []           # [x, y, z, zone, room]
edges = {}           # (a, b) with a < b -> [cost, flag]
room_nodes = {j: [] for j in range(len(ROOMS))}


def where(n):
    return P[n] if n >= 0 else np.array(extra[-n - 1][:3], float)


def join(a, b, cost=None, flag=0):
    if a == b:
        return
    k = (min(a, b), max(a, b))
    c = float(np.linalg.norm(where(a) - where(b))) if cost is None else cost
    if k not in edges or edges[k][0] > c:
        edges[k] = [c, flag]


def near_cell(p, reach, dy, free=True):
    """the nearest cell of the house's floor within reach of a point of the world"""
    c = [i for i in TREE.query_ball_point([p[0], p[2]], reach) if abs(P[i, 1] - p[1]) < dy and (MAIN[i] or not free)]
    if not c:
        return -1
    c = np.array(c)
    return int(c[np.argmin(np.hypot(P[c, 0] - p[0], P[c, 2] - p[2]) + 0.7 * np.abs(P[c, 1] - p[1]))])


def thin(pts, tol=0.07):
    """a fine way with the points left out that lie on the line anyway"""
    if len(pts) < 3:
        return pts
    a, b = pts[0], pts[-1]
    d = b - a
    l = max(1e-9, d @ d)
    f = [np.linalg.norm(q - a - d * np.clip((q - a) @ d / l, 0, 1)) for q in pts]
    j = int(np.argmax(f))
    if f[j] < tol and np.linalg.norm(d) < 6.0:
        return [a, b]
    if f[j] < tol:
        j = len(pts) // 2
    return thin(pts[:j + 1], tol)[:-1] + thin(pts[j:], tol)


SOLID = [(s[0], s[1], np.array(s[2], float)) for s in W['solids']]
LEAN = {}
for _j, _s in enumerate(W['solids']):
    if len(_s) > 3:
        try:
            LEAN[_j] = ConvexHull(np.array(_s[3], float)).equations
        except QhullError:
            pass
_sx = np.array([[s[2][:, 0].min(), s[2][:, 1].min(), s[2][:, 0].max(), s[2][:, 1].max()] for s in SOLID])
_sy = np.array([[s[0], s[1]] for s in SOLID])


def clear(x, z, y, r):
    """does a body of that radius stand free of whatever is solid between knee and head"""
    m = np.nonzero((_sx[:, 0] < x + r) & (_sx[:, 2] > x - r) & (_sx[:, 1] < z + r) & (_sx[:, 3] > z - r) & (_sy[:, 0] < y + 1.6) & (_sy[:, 1] > y + 0.40))[0]
    for j in m:
        if dist_to(SOLID[j][2], np.array([x]), np.array([z]))[0] < r:
            if j in LEAN and all((LEAN[j] @ np.array([x, y + h, z, 1.0])).max() > r for h in (0.45, 0.75, 1.05, 1.35, 1.6)):
                continue
            return False
    return True


def between(p, q, r=0.24):
    """can such a body go from the one point straight to the other"""
    n = max(1, math.ceil(math.hypot(q[0] - p[0], q[2] - p[2]) / 0.1))
    return all(clear(p[0] + (q[0] - p[0]) * i / n, p[2] + (q[2] - p[2]) * i / n, p[1] + (q[1] - p[1]) * i / n, r) for i in range(n + 1))


def chain(pts, zone, room, flag=0):
    """a way of its own: its points become nodes; what is at its two ends is joined to the floor there"""
    ids = []
    for q in pts:
        old = [-(i + 1) for i, e in enumerate(extra) if abs(e[0] - q[0]) + abs(e[1] - q[1]) + abs(e[2] - q[2]) < 0.05]
        if old:
            ids.append(old[0])
        else:
            extra.append([float(q[0]), float(q[1]), float(q[2]), zone, room])
            ids.append(-len(extra))
    for a, b in zip(ids, ids[1:]):
        join(a, b, None, flag)
    return ids


def moor(n):
    """ties an end of such a way to the floor: the nearest cell with nothing solid between, which every way of that room must then reach"""
    p = where(n)
    for reach, dy in ((0.6, 0.4), (1.0, 0.6), (1.7, 0.9)):
        cs = [i for i in TREE.query_ball_point([p[0], p[2]], reach) if abs(P[i, 1] - p[1]) < dy and MAIN[i]]
        for c in sorted(cs, key=lambda i: math.hypot(P[i, 0] - p[0], P[i, 2] - p[2]) + 0.7 * abs(P[i, 1] - p[1])):
            if between(p, P[c]):
                join(n, c)
                return int(c)
    return -1


TERM = {j: [] for j in range(len(ROOMS))}
trouble = []


def terminal(room, c):
    if c >= 0 and c not in TERM[room]:
        TERM[room].append(c)


CELL = {(round(float(p[0]), 2), round(float(p[1]), 2), round(float(p[2]), 2)): i for i, p in enumerate(P)}
for l in W['links']:
    a, b = ROOMS.index(l['a']), ROOMS.index(l['b'])
    way = [np.array(q, float) for q in l['way']]
    if not way:
        if l['kind'] != 'hoist':
            trouble.append('no way %s - %s (%s)' % (l['a'], l['b'], l['kind']))
        continue
    if l['fine']:
        ids = chain(thin(way), PLAN['rooms'][a]['zone'], a)
        for n, r in ((ids[0], a), (ids[-1], b)):
            c = moor(n)
            if c < 0:
                trouble.append('fine way %s - %s hangs in the air' % (l['a'], l['b']))
            else:
                terminal(r, c)
        continue
    cs = [near_cell(q, 0.3, 0.3) for q in way]
    cs = [c for j, c in enumerate(cs) if c >= 0 and (j == 0 or c != cs[j - 1])]
    if not cs:
        trouble.append('the way %s - %s is on no floor: %s' % (l['a'], l['b'], l['way'][:2]))
        continue
    long = float(np.linalg.norm(P[cs[0]] - P[cs[-1]]))
    if long <= 1.3:
        m = cs[len(cs) // 2]
        terminal(a, m)
        terminal(b, m)
        for r in (a, b):
            if m not in INROOM[r]:
                INROOM[r] = np.append(INROOM[r], cs)
    else:
        q = pull(cs)
        for s, t in zip(q, q[1:]):
            join(s, t, line(s, t))
        terminal(a, q[0])
        terminal(b, q[-1])
        for r, c in ((a, q[0]), (b, q[-1])):
            if c not in INROOM[r]:
                INROOM[r] = np.append(INROOM[r], [c])

# ways the flood did not find, or that lead through a wall
for w in getattr(places, 'WAYS', []):
    zone, y, pts = w[0], w[1], w[2]
    o = w[3] if len(w) > 3 else {}
    q = [to_world(zone, p[0], p[1] if len(p) == 3 else y, p[-1]) for p in pts]
    ids = chain(q, zone, -1, 1 if o.get('in') else 0)
    for n in ([ids[0], ids[-1]] if 'ends' not in o else [ids[i] for i in o['ends']]):
        c = moor(n)
        if c >= 0 and HOME[c] >= 0:
            terminal(int(HOME[c]), c)

# ------------------------------------------------------------------ where people are
def level(x, y, z):
    """is there a floor there, no higher and no lower (the brink of a step or a bed is not one)"""
    c = [i for i in TREE.query_ball_point([x, z], 0.42) if abs(P[i, 1] - y) < 1.0]
    return not c or min(abs(P[i, 1] - y) for i in c) < 0.12


spots = {}
beds = []
wants = {j: [] for j in range(len(ROOMS))}       # room -> [(cell, record), …]
only = [a.split('=')[1] for a in sys.argv[1:] if a.startswith('--zone=')]
EX = lambda: cKDTree(np.array([[e[0], e[2]] for e in extra])) if extra else None
_ex = EX()


OUTDOORS = {z: all(OPEN[j] for j, r in enumerate(PLAN['rooms']) if r['zone'] == z) for z in ZONES}
RZ = np.array([ZONES.index(r['zone']) for r in PLAN['rooms']] + [-1])


def hang(room, zone, p, floor, tol, face=None, what=''):
    """ties a spot to the floor: the cell one comes to it from (room: if there is one in that room, only that)"""
    seat = face is not None
    c = [i for i in TREE.query_ball_point([p[0], p[2]], 3.0) if MAIN[i] and abs(P[i, 1] - floor) < tol]
    if not c and OUTDOORS[zone] and tol > 1.5:
        c = [i for i in TREE.query_ball_point([p[0], p[2]], 1.5) if MAIN[i] and RZ[HOME[i]] == ZONES.index(zone)]
        floor = float(np.median(P[c, 1])) if c else floor
    if room is not None:
        c = [i for i in c if HOME[i] == room] or c
    e = [i for i in (_ex.query_ball_point([p[0], p[2]], 2.4) if _ex is not None else []) if abs(extra[i][1] - floor) < min(tol, 1.0)]
    best, who = 1e9, None
    if c:
        c = np.array(c)
        dx, dz = P[c, 0] - p[0], P[c, 2] - p[2]
        d = np.hypot(dx, dz)
        s = d + 0.5 * np.abs(P[c, 1] - floor)
        if seat:
            s -= 0.32 * (dx * face[0] + dz * face[1]) / np.maximum(d, 0.2)
        j = int(np.argmin(s))
        best, who = float(s[j]), int(c[j])
    for i in e:
        d = math.hypot(extra[i][0] - p[0], extra[i][2] - p[2])
        if d + 0.05 < best:
            best, who = d + 0.05, -(i + 1)
    if who is None or best > 2.9:
        trouble.append('%s: no floor near it (%.1f, %.1f, %.1f)' % (what, p[0], floor, p[2]))
        return None
    return who


hs = {}
for zone in places.Z:
    if only and zone not in only:
        continue
    # the heights of the seats, all at once
    M = frame(zone)
    ask = [s for l in places.Z[zone].values() for s in l if s[0] in ('seat', 'lie') and s[6] is None]
    if ask:
        # (one question a corner of the zone: a box round all of them would be the whole zone)
        got = {}
        for s in ask:
            got.setdefault((int(s[1] // 14), int(s[2] // 14)), []).append(s)
        for l in got.values():
            for s, h in zip(l, tops.heights(zone, [(s[1], s[2]) for s in l], -2.0, 3.4)):
                hs[(zone, s[1], s[2])] = h
for zone, book in places.Z.items():
    if only and zone not in only:
        continue
    M = frame(zone)
    for nm, l in book.items():
        full = zone + '.' + nm
        out = []
        todo = []
        for s in l:
            if s[0] != 'thing':
                todo.append(s)
                continue
            inv = np.linalg.inv(np.vstack([M, [0, 0, 0, 1]]))
            for t in W['things']:
                if t['zone'] != zone or t['kind'] != 'sit' or not re.match(s[1] + r'(\.|$)', t['id'].split('.', 1)[1]):
                    continue
                q = inv[:3, :3] @ np.array(t['p'], float) + inv[:3, 3]
                h = [v for v in tops.heights(zone, [(q[0], q[2])], q[1] - 1.3, q[1] + 0.2)[0]]
                to = inv[:3, :3] @ np.array(t['to'], float) + inv[:3, 3] if 'to' in t else None
                f = (to[0] - q[0], to[2] - q[2]) if to is not None else None
                todo.append(('seat', q[0], q[2], f[0] if f else 0.0, f[1] if f else 1.0, s[5], h[-1] if h else q[1] - 0.6))
        for j, s in enumerate(todo):
            kind, x, z, fx, fz, how, h = s
            what = '%s[%d]' % (full, j)
            f = M[:, :3] @ np.array([fx, 0, fz], float)
            yaw = math.atan2(f[0], f[2])
            n = np.hypot(f[0], f[2]) or 1.0
            wide = 3.2 if OUTDOORS[zone] else 1.15
            if kind in ('at', 'wheel'):
                p = to_world(zone, x, h or 0.0, z)
                c = hang(None, zone, p, p[1], 0.8 if h is not None else wide, None, what)
                if c is None:
                    continue
                if kind == 'wheel':
                    out.append([p[0], p[1], p[2], yaw, c, how, 0.0, 'wheel', what])
                    continue
                q = where(c)
                d = np.array([p[0] - q[0], p[2] - q[2]])
                far = float(np.hypot(*d))
                # as near to where it should be as a body can stand
                got = 0.0
                for i in range(1, int(far / 0.05) + 1):
                    t = min(1.0, i * 0.05 / max(far, 1e-6))
                    if not clear(q[0] + d[0] * t, q[2] + d[1] * t, q[1], 0.235) or not level(q[0] + d[0] * t, q[1], q[2] + d[1] * t):
                        break
                    if t * far > (0.75 if c >= 0 else 2.4):
                        break
                    got = t
                if far < 0.06:
                    got = 1.0
                r = [q[0] + d[0] * got, q[1], q[2] + d[1] * got]
                if far * (1 - got) > 0.7:
                    trouble.append('%s stands %.1f m from where it should (%.1f, %.1f)' % (what, far * (1 - got), x, z))
                out.append([*r, yaw, c, how, 0.0, 'at', what])
            else:
                zy = M[1, 3]
                if h is None:
                    c0 = hang(None, zone, to_world(zone, x, 0.0, z), zy, wide, None, what)
                    if c0 is None:
                        continue
                    fl = where(c0)[1] - zy
                    hh = [v for v in hs[(zone, x, z)] if fl + 0.02 < v < fl + 0.72]
                    if not hh and set(how.split('|')) <= {'cross', 'chant', 'pray', 'prostrate', 'kora'}:
                        hh = [fl]          # on the floor, then
                    if not hh:
                        trouble.append('%s: nothing to sit on at (%.2f, %.2f), floor %.2f, drawn %s' % (what, x, z, fl, hs[(zone, x, z)][-6:]))
                        continue
                    h = hh[-1]
                p = to_world(zone, x, h, z)
                c = hang(None, zone, p, p[1] - 0.4, 1.0 if not OUTDOORS[zone] else 1.4, (f[0] / n, f[2] / n), what)
                if c is None:
                    continue
                out.append([p[0], p[1], p[2], yaw, c, how, p[1] - where(c)[1], kind, what])
        for s in out:
            if s[4] >= 0:
                r = int(HOME[s[4]])
                if r < 0:
                    trouble.append('%s: in no room' % s[8])
                    continue
                wants[r].append((s[4], s))
        spots[full] = [s for s in out if s[4] < 0 or HOME[s[4]] >= 0]
for b in W['beds']:
    if only and b['zone'] not in only:
        continue
    p = np.array(b['p'], float)
    f = b['feet']
    r = None      # (the room it stands in: one does not get up on the far side of its wall)
    for j, q in enumerate(PLAN['rooms']):
        if q['zone'] == b['zone'] and abs(q['y'] - p[1]) < 2.5 and dist_to(q['poly'], p[:1], p[2:3])[0] < 0.05:
            r = j
    c = hang(r, b['zone'], p, p[1] - 0.5, 1.5, (0.0, 0.0), 'bed in ' + b['zone'])
    if c is None:
        continue
    if r is None:
        r = int(HOME[c]) if c >= 0 else int(extra[-c - 1][4])
    rec = [p[0], p[1], p[2], math.atan2(f[0], f[2]), c, 'sleep', 0.0, 'bed', 'bed']
    if c >= 0 and HOME[c] >= 0:
        wants[int(HOME[c])].append((c, rec))
    beds.append((b, rec, r))

# ------------------------------------------------------------------ the lines of every room
adj = {}


def search(g, a, b, most):
    """the cost from a to b in a small graph, or more than `most`"""
    seen = {a: 0.0}
    heap = [(0.0, a)]
    while heap:
        d, n = heapq.heappop(heap)
        if n == b:
            return d
        if d > seen.get(n, 1e18) or d > most:
            continue
        for m, c in g.get(n, {}).items():
            e = d + c
            if e < seen.get(m, 1e18) and e <= most:
                seen[m] = e
                heapq.heappush(heap, (e, m))
    return 1e18


for j in range(len(ROOMS)):
    if only and PLAN['rooms'][j]['zone'] not in only:
        continue
    # who stands within a step of a node there is, goes from it
    ts = TERM[j]
    for c, s in sorted(wants[j], key=lambda q: (lK[q[0]], lI[q[0]])):
        best = None
        for t in ts:
            d = math.hypot(lI[t] - lI[c], lK[t] - lK[c]) * 0.5
            if d < 0.9 and abs(P[t, 1] - P[c, 1]) < 0.3 and (best is None or d < best[0]) and (t == c or line(t, c) is not None):
                best = (d, t)
        if best is None:
            ts.append(c)
            best = (0.0, c)
        s[4] = best[1]
    if len(ts) < 2:
        if not ts:
            trouble.append('room %s has nobody and no door' % ROOMS[j])
        room_nodes[j] = list(ts)
        continue
    cells = np.unique(np.concatenate([INROOM[j], np.array(ts)]).astype(int))
    back = np.full(N, -1)
    back[cells] = np.arange(len(cells))
    sub = COST[cells][:, cells]
    D, pred = dijkstra(sub, indices=back[np.array(ts)], return_predecessors=True)
    T = back[np.array(ts)]
    g = {}
    pairs = sorted((D[a, T[b]], a, b) for a in range(len(ts)) for b in range(a + 1, len(ts)))
    names = {t: 1 for t in ts}
    for d, a, b in pairs:
        if not np.isfinite(d):
            continue
        most = DETOUR * d + SLACK
        if search(g, ts[a], ts[b], most) <= most:
            continue
        path = [int(T[b])]
        while path[-1] != T[a]:
            path.append(int(pred[a, path[-1]]))
        q = pull([int(cells[v]) for v in reversed(path)])
        # a bend near a node that is there already goes through it
        for i in range(1, len(q) - 1):
            best = None
            for t in names:
                w = math.hypot(lI[t] - lI[q[i]], lK[t] - lK[q[i]]) * 0.5
                if t != q[i] and w < 0.8 and abs(P[t, 1] - P[q[i], 1]) < 0.3 and (best is None or w < best[0]) and line(q[i - 1], t) is not None and line(t, q[i + 1]) is not None:
                    best = (w, t)
            if best is not None:
                q[i] = best[1]
        for s, t in zip(q, q[1:]):
            if s == t:
                continue
            c = line(s, t)
            if c is None:
                trouble.append('a line in %s is not free' % ROOMS[j])
                continue
            names[s] = names[t] = 1
            g.setdefault(s, {})[t] = c
            g.setdefault(t, {})[s] = c
            join(s, t, c)
    room_nodes[j] = list(names)
    lost = [t for t in ts if search(g, ts[0], t, 1e17) > 1e17]
    if lost:
        trouble.append('%s: %d of its %d points are not reached within it, the first at %s' % (ROOMS[j], len(lost), len(ts), np.round(P[lost[0]], 1).tolist()))

# ------------------------------------------------------------------ up and down: a line is straight on the map, but it goes over the ground as the ground goes
BEND = 0.06


def heights(a, b):
    """[how far along, the floor there] every eighth of a metre of the line between two cells"""
    x0, z0, x1, z1 = lI[a], lK[a], lI[b], lK[b]
    n = max(1, math.ceil(math.hypot(x1 - x0, z1 - z0) / STEP))
    base, out = a, [(0.0, P[a, 1])]
    for s in range(1, n + 1):
        t = trace(base, x0 + (x1 - x0) * (s - 1) / n, z0 + (z1 - z0) * (s - 1) / n, x0 + (x1 - x0) * s / n, z0 + (z1 - z0) * s / n)
        if t is None:
            return None
        base = t[0]
        u, v = x0 + (x1 - x0) * s / n - lI[base], z0 + (z1 - z0) * s / n - lK[base]
        y = [P[base, 1]] * 4
        if u > EPS and lpx[base] >= 0:
            y[1] = P[lpx[base], 1]
        if v > EPS and lpz[base] >= 0:
            y[2] = P[lpz[base], 1]
        if u > EPS and v > EPS and lsq[base]:
            y[3] = P[lpz[lpx[base]], 1]
        u, v = min(max(u, 0.0), 1.0), min(max(v, 0.0), 1.0)
        out.append((s / n, y[0] * (1 - u) * (1 - v) + y[1] * u * (1 - v) + y[2] * (1 - u) * v + y[3] * u * v))
    return out


def bends(h, i, j):
    """which of them the ground makes a node of its own"""
    if j - i < 2:
        return []
    f = [abs(h[k][1] - h[i][1] - (h[j][1] - h[i][1]) * (h[k][0] - h[i][0]) / (h[j][0] - h[i][0])) for k in range(i + 1, j)]
    k = int(np.argmax(f))
    if f[k] < BEND:
        return []
    k += i + 1
    return bends(h, i, k) + [k] + bends(h, k, j)


WIDE = {}
for (a, b), (c, flag) in list(edges.items()):
    if a < 0 or b < 0 or flag:
        continue
    h = heights(a, b)
    if h is None:
        continue
    k = bends(h, 0, len(h) - 1)
    if not k:
        continue
    w = (lane(a, b), lane(b, a))
    del edges[(a, b)]
    last = a
    for t, y in [h[q] for q in k]:
        p = P[a] + (P[b] - P[a]) * t
        near = near_cell([p[0], y, p[2]], 0.8, 0.8)
        r = int(HOME[near]) if near >= 0 else int(HOME[a])
        extra.append([float(p[0]), float(y), float(p[2]), PLAN['rooms'][r]['zone'] if r >= 0 else '', r])
        n = -len(extra)
        join(last, n)
        WIDE[(last, n)], WIDE[(n, last)] = w
        last = n
    join(last, b)
    WIDE[(last, b)], WIDE[(b, last)] = w

# ------------------------------------------------------------------ out
used = sorted({n for k in edges for n in k} | {s[4] for l in spots.values() for s in l} | {b[1][4] for b in beds})
num = {n: i for i, n in enumerate(used)}
zi = {z: i for i, z in enumerate(ZONES)}
node = []
for n in used:
    p = where(n)
    if n >= 0:
        r = int(HOME[n])
        z = PLAN['rooms'][r]['zone'] if r >= 0 else ''
    else:
        z, r = extra[-n - 1][3], extra[-n - 1][4]
        if r < 0:
            c = near_cell(p, 1.5, 1.0)
            r = int(HOME[c]) if c >= 0 else -1
    node.append([round(float(p[0]), 2), round(float(p[1]), 2), round(float(p[2]), 2), zi.get(z, -1), r])
edge = []
for (a, b), (c, flag) in sorted(edges.items(), key=lambda q: (num[q[0][0]], num[q[0][1]])):
    r = l = 0.0
    if (a, b) in WIDE:
        r, l = WIDE[(a, b)], WIDE[(b, a)]
    elif a >= 0 and b >= 0:
        r, l = lane(a, b), lane(b, a)
    edge.append([num[a], num[b], r, l, flag])
_, cc = connected_components(csr_matrix((np.ones(len(edge)), ([e[0] for e in edge], [e[1] for e in edge])), (len(node), len(node))), directed=False)
big = np.bincount(cc).argmax()
for r in sorted({node[i][4] for i in range(len(node)) if cc[i] != big}):
    trouble.append('not joined to the rest: %d nodes in %s' % (sum(1 for i in range(len(node)) if cc[i] != big and node[i][4] == r), ROOMS[r] if r >= 0 else '(no room)'))
o = {
    'zones': ZONES, 'rooms': ROOMS, 'node': node, 'edge': edge,
    'spots': {k: [[round(s[0], 2), round(s[1], 3), round(s[2], 2), round(s[3], 3), num[s[4]], s[5], round(s[6], 3), s[7]] for s in l] for k, l in spots.items()},
    'beds': [{'room': ROOMS[r] if r >= 0 else b['zone'], 'p': [round(v, 3) for v in s[:3]], 'yaw': round(s[3], 3), 'node': num[s[4]], 'o': b['o']} for b, s, r in beds],
}
s = json.dumps(o, ensure_ascii=False, separators=(',', ':'))
s = s.replace('],[', '],\n[') if '--lines' in sys.argv else s.replace('"node":', '\n"node":').replace('"edge":', '\n"edge":').replace('"spots":', '\n"spots":').replace('"beds":', '\n"beds":')
if not only:
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(s + '\n')
long = sum(float(np.linalg.norm(where(a) - where(b))) for a, b in edges)
print('walk.json: %d nodes, %d edges (%.1f km), %d places with %d spots, %d beds, %d KB' % (len(node), len(edge), long / 1000, len(spots), sum(len(l) for l in spots.values()), len(beds), len(s) // 1024))
for t in trouble:
    print('  ' + t)
