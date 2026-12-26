#!/usr/bin/env python3
"""What one zone draws inside the closed rooms of another: a vault that comes up through the floor above it, a shaft through a hall.

Every zone is looked at by itself while it is built, so nobody sees the vault of the physicians' room standing two metres high in the wardrobe over it until both are
drawn together. This holds the drawn triangles of every zone (tools/drawn.gd) against the rooms of the plan (tools/dump_plan.gd):

    CITADEL_RAW=<folder with plan.json and drawn/> python3 poke.py [zone ...]

It prints what it finds and ends with 1 if there is something that is not in ALLOWED. About a minute for all of them; numpy only."""
import json, os, sys
import numpy as np

RAW = os.environ.get('CITADEL_RAW', '.')
# what is meant to go through: stairs, shafts, the rock of the stream's mouth, and the moss over the caves, which nobody below is shown (citadel.gd: the deep places draw nothing that lies under the sky)
ALLOWED = {('court', 'sea.water'), ('sea', 'court.keeper'), ('cups', 'under.men'), ('dome', 'ice.foot'), ('dome', 'way.lift'), ('sultan', 'wheel.crimson'),
           ('sultan', 'under.winch'), ('night', 'ice.pits'), ('night', 'ice.foot'), ('chasm', 'sea.cave')}
IN, OVER, UNDER = .45, .12, .35      # how far within a room's walls, over its floor and under its ceiling a thing must lie to be in it
LEAST = .4                           # square metres


def inside(p, poly):
    x, z = p[:, 0], p[:, 1]
    r = np.zeros(len(p), bool)
    for i in range(len(poly)):
        (x0, z0), (x1, z1) = poly[i], poly[(i + 1) % len(poly)]
        if z0 != z1:
            r ^= ((z0 > z) != (z1 > z)) & (x < (x1 - x0) * (z - z0) / (z1 - z0) + x0)
    return r


def shrunk(poly, d):
    c = poly.mean(0)
    v = poly - c
    return c + v * (1 - d / np.maximum(np.linalg.norm(v, axis=1, keepdims=True), .1))


def main():
    plan = json.load(open(os.path.join(RAW, 'plan.json'), encoding='utf-8'))
    rooms = [r for r in plan['rooms'] if not r.get('open')]
    names = [z for z in (sys.argv[1:] or plan['zones']) if os.path.exists(os.path.join(RAW, 'drawn', z + '.json')) and z != 'land']
    new = 0
    for a in names:
        J = json.load(open(os.path.join(RAW, 'drawn', a + '.json'), encoding='utf-8'))
        D = open(os.path.join(RAW, 'drawn', a + '.bin'), 'rb').read()
        M = np.array(J['xf']).reshape(3, 4)
        found = {}
        for key, off, nv, ni, xfs in J['meshes']:
            if not ni:
                continue
            v = np.frombuffer(D, np.float32, nv * 3, off).reshape(-1, 3)
            i = np.frombuffer(D, np.int32, ni, off + nv * 12).reshape(-1, 3)
            for xf in xfs or [None]:
                p = v
                if xf is not None:
                    X = np.array(xf).reshape(3, 4)
                    p = v @ X[:, :3].T + X[:, 3]
                p = p @ M[:, :3].T + M[:, 3]
                lo, hi, t = p.min(0), p.max(0), None
                for r in rooms:
                    y0, y1, q = r['y'], r['y'] + r['h'], np.array(r['poly'], float)
                    if (r['zone'] == a or hi[0] < q[:, 0].min() + .3 or lo[0] > q[:, 0].max() - .3 or hi[2] < q[:, 1].min() + .3 or lo[2] > q[:, 1].max() - .3
                            or hi[1] < y0 + OVER or lo[1] > y1 - UNDER):
                        continue
                    if t is None:
                        t = p[i]
                        c = t.mean(1)
                        area = np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1) / 2
                    m = (c[:, 1] > y0 + OVER) & (c[:, 1] < y1 - UNDER)
                    if m.any():
                        k = inside(c[m][:, [0, 2]], shrunk(q, IN))
                        if r.get('hole'):
                            k &= ~inside(c[m][:, [0, 2]], np.array(r['hole'], float))
                        m[m] = k
                    if m.any():
                        e = found.setdefault(r['id'], {}).setdefault(key, [0., c[m].min(0), c[m].max(0)])
                        e[0] += float(area[m].sum())
                        e[1], e[2] = np.minimum(e[1], c[m].min(0)), np.maximum(e[2], c[m].max(0))
        for room, by in sorted(found.items()):
            much = sum(e[0] for e in by.values())
            if much < LEAST:
                continue
            ok = (a, room) in ALLOWED
            new += not ok
            most = sorted(by.items(), key=lambda q: -q[1][0])[:3]
            print('%s %-8s in %-16s %7.1f m2: %s' % ('  ' if ok else '!!', a, room, much, '; '.join('%s %.1f, %s .. %s' % (k[:32], e[0], np.round(e[1], 1).tolist(), np.round(e[2], 1).tolist()) for k, e in most)))
    print('poke: %d place(s) where a zone stands in a room of another' % new)
    return 1 if new else 0


if __name__ == '__main__':
    sys.exit(main())
