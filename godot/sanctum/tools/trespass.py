#!/usr/bin/env python3
"""Whose things stand where one walks: another zone's wall across a doorway, its floor through a stair, its podium through a passage.

    python3 godot/sanctum/tools/trespass.py <dump_tris dir> <cells.json> [zone[,zone...]] [--least=3] [--wide=0.18] [--skip=zone>zone,...]
    python3 godot/sanctum/tools/trespass.py <dump_tris dir> --rooms=<plan.json> [zone[,zone...]] [--of=zone,...] [--least=0.3] [--in=0.12] [--open=<metres>]

Reads what tools/dump_tris.gd wrote and the places where one can stand (the walk test writes them: `--part=reach --cells=<file>`). For every zone the columns over its places
(from .3 to 1.7 m above the floor, --wide to every side) are asked for things of every OTHER zone. The table says in whose room, whose thing, of what, over how many places, and
where one of them is. Nodes with `Blind_` in their names stand only while the other zone is away, and are left out.

With --rooms (what the plan's own dump_plan / audit_plan wrote: rooms with `poly`, `y`, `h`) the whole height of every room is asked instead, --in metres inside its walls: how many
square metres of another zone's things (--of: only of these) stand in it. Rooms that are open to the sky are left out, or asked up to so many metres (--open). A ceiling is lower than its room's `h` in places, so look at what it names.

A shut door hides this from every picture and from the looking test: only the visitor in front of whom the door opens sees the wall behind it, and one step further, where the zone
changes, it is gone. A find matters where both zones are ever drawn together (a zone's `sees`, a house's joints): the last column says whether the first zone or the second
would have to be the one that one stands in; look at the place with peep.py.
"""
import sys
import os
import json
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import peep

VOX = 0.125


def key(ix):
    return ((ix[:, 0] + 8192) << 28) | ((ix[:, 1] + 8192) << 14) | (ix[:, 2] + 8192)


def inside(P, poly):
    """points (x, z) in a polygon"""
    x, z = P[:, 0], P[:, 1]
    got = np.zeros(len(P), bool)
    j = len(poly) - 1
    for i in range(len(poly)):
        (xi, zi), (xj, zj) = poly[i], poly[j]
        if zi != zj:
            got ^= ((zi > z) != (zj > z)) & (x < (xj - xi) * (z - zi) / (zj - zi) + xi)
        j = i
    return got


def from_edge(P, poly):
    out = np.full(len(P), 1e9)
    for i in range(len(poly)):
        a, b = np.array(poly[i]), np.array(poly[(i + 1) % len(poly)])
        t = np.clip(((P - a) @ (b - a)) / max((b - a) @ (b - a), 1e-9), 0, 1)
        out = np.minimum(out, np.linalg.norm(P - (a + t[:, None] * (b - a)), axis=1))
    return out


def rooms(d, rs, asked, opt):
    fr = peep.frames(d)
    deep = float(opt.get('in', 0.12))
    of = opt['of'].split(',') if 'of' in opt else sorted(fr)
    rs = [r for r in rs if (not r.get('open') or 'open' in opt) and (asked is None or r['zone'] in asked)]
    top = float(opt.get('open', 0) or 0)      # (open to the sky: only so many metres of it)
    for r in rs:
        r['np'] = np.array(r['poly'], float)
        r['lo'] = np.array([r['np'][:, 0].min(), r['y'] + 0.05, r['np'][:, 1].min()])
        r['hi'] = np.array([r['np'][:, 0].max(), r['y'] + (min(r['h'], top) if r.get('open') and top > 1 else r['h']) - 0.05, r['np'][:, 1].max()])
    rng = np.random.default_rng(9)
    found = {}
    for other in of:
        B, o = fr[other]
        for row, v, ix, places in peep.surfaces(d, other, other, fr, through=True):
            nm = str(row.get('name', ''))
            if 'Blind' in nm:
                continue
            for M3, o2 in places:
                W = v @ (M3 @ B) + (o2 @ B + o)
                a, b = W.min(0), W.max(0)
                for r in rs:
                    if r['zone'] == other or not ((a < r['hi']).all() and (b > r['lo']).all()):
                        continue
                    T = W[ix]
                    t = T[((T.min(1) < r['hi']) & (T.max(1) > r['lo'])).all(1)]
                    if not len(t):
                        continue
                    ar = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1) / 2
                    n = np.clip(np.ceil(ar / 0.02), 1, 40000).astype(int)
                    ii = np.repeat(np.arange(len(t)), n)
                    r1, r2 = np.sqrt(rng.random(len(ii))), rng.random(len(ii))
                    p = t[ii, 0] * (1 - r1)[:, None] + t[ii, 1] * (r1 * (1 - r2))[:, None] + t[ii, 2] * (r1 * r2)[:, None]
                    ok = (p[:, 1] > r['lo'][1]) & (p[:, 1] < r['hi'][1])
                    ok &= inside(p[:, [0, 2]], r['poly'])
                    if not ok.any():
                        continue
                    ok[ok] = from_edge(p[ok][:, [0, 2]], r['poly']) > deep
                    if ok.any():
                        w = (ar / n)[ii]
                        f = found.setdefault((r['id'], other, row['key'] or nm, nm if not nm.startswith('M_') else ''), [0.0, None, 1e9, -1e9])
                        f[0] += float(w[ok].sum())
                        f[1] = p[ok][ok.sum() // 2]
                        f[2], f[3] = min(f[2], float(p[ok][:, 1].min() - r['y'])), max(f[3], float(p[ok][:, 1].max() - r['y']))
    for (room, other, stuff, nm), (m2, p, y0, y1) in sorted(found.items(), key=lambda q: -q[1][0]):
        if m2 >= float(opt.get('least', 0.3)):
            print('%8.2f m2  %-12s  %-9s %-14s %-24s %.1f to %.1f m over its floor, e.g. at world (%.2f, %.2f, %.2f)' % (m2, room, other, stuff[:14], nm[:24], y0, y1, p[0], p[1], p[2]))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opt = dict((a[2:].split('=', 1) + ['1'])[:2] for a in sys.argv[1:] if a.startswith('--'))
    if 'rooms' in opt and args:
        return rooms(args[0], json.load(open(opt['rooms']))['rooms'], args[1].split(',') if len(args) > 1 else None, opt)
    if len(args) < 2:
        sys.exit(__doc__)
    d, cells = args[0], json.load(open(args[1]))
    fr = peep.frames(d)
    wide = float(opt.get('wide', 0.18))
    skip = set(tuple(q.split('>')) for q in opt.get('skip', '').split(',') if q)
    of = {}
    for room, (zone, flat) in cells.items():
        of.setdefault(zone, []).append((room, np.array(flat, float).reshape(-1, 3)))
    asked = args[2].split(',') if len(args) > 2 else sorted(of)
    m = int(np.ceil(wide / VOX))
    offs = [(i, j) for i in range(-m, m + 1) for j in range(-m, m + 1) if (i * i + j * j) * VOX * VOX <= wide * wide + 1e-6]
    vox, owner, spots, lo, hi = {}, {}, {}, {}, {}
    for zone in asked:
        if zone not in of:
            continue
        P = np.concatenate([p for _, p in of[zone]])
        names = [r for r, p in of[zone] for _ in range(len(p))]
        ks, who = [], []
        for h in np.arange(0.35, 1.70, VOX):
            for i, j in offs:
                q = np.floor((P + np.array([i * VOX, h, j * VOX])) / VOX).astype(np.int64)
                ks.append(key(q))
                who.append(np.arange(len(P)))
        k, w = np.concatenate(ks), np.concatenate(who)
        o = np.argsort(k, kind='stable')
        vox[zone], owner[zone], spots[zone] = k[o], w[o], (P, names)
        lo[zone], hi[zone] = P.min(0) - 0.4, P.max(0) + np.array([0.4, 2.0, 0.4])
    found = {}
    rng = np.random.default_rng(9)
    for other in sorted(fr):
        B, o = fr[other]
        for row, v, ix, places in peep.surfaces(d, other, other, fr, through=True):
            nm = str(row.get('name', ''))
            if 'Blind' in nm:
                continue
            for M3, o2 in places:
                W = v @ (M3 @ B) + (o2 @ B + o)
                a, b = W.min(0), W.max(0)
                near = [z for z in vox if z != other and (z, other) not in skip and (a < hi[z]).all() and (b > lo[z]).all()]
                if not near:
                    continue
                T = W[ix]
                for z in near:
                    keep = ((T.min(1) < hi[z]) & (T.max(1) > lo[z])).all(1)
                    t = T[keep]
                    if not len(t):
                        continue
                    ar = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1) / 2
                    n = np.clip(np.ceil(ar / 0.006), 1, 60000).astype(int)
                    for s in range(0, len(t), 4000):
                        nn = n[s:s + 4000]
                        idx = np.repeat(np.arange(len(nn)), nn)
                        for c in range(0, len(idx), 2000000):
                            ii = idx[c:c + 2000000]
                            r1, r2 = np.sqrt(rng.random(len(ii))), rng.random(len(ii))
                            q = t[s:s + 4000][ii]
                            p = q[:, 0] * (1 - r1)[:, None] + q[:, 1] * (r1 * (1 - r2))[:, None] + q[:, 2] * (r1 * r2)[:, None]
                            kk = np.unique(key(np.floor(p / VOX).astype(np.int64)))
                            l = np.searchsorted(vox[z], kk, 'left')
                            r = np.searchsorted(vox[z], kk, 'right')
                            hit = np.nonzero(r > l)[0]
                            for h in hit:
                                for w in np.unique(owner[z][l[h]:r[h]]):
                                    P, names = spots[z]
                                    f = found.setdefault((names[w], other, row['key'] or nm, nm if not nm.startswith('M_') else ''), set())
                                    f.add(int(w))
    rows = []
    for (room, other, stuff, nm), ws in found.items():
        z = next(q for q in vox if room in [r for r, _ in of[q]])
        P = spots[z][0][sorted(ws)]
        rows.append((len(ws), room, other, stuff, nm, P[len(P) // 2]))
    rows.sort(key=lambda q: (-q[0]))
    for n, room, other, stuff, nm, p in rows:
        if n >= int(opt.get('least', 3)):
            print('%5d places  %-18s  %-9s %-14s %-26s e.g. at world (%.2f, %.2f, %.2f)' % (n, room, other, stuff[:14], nm[:26], p[0], p[1], p[2]))


if __name__ == '__main__':
    main()
