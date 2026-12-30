#!/usr/bin/env python3
"""Which lamps stand inside something: two hundred rays from each, and how many meet the BACK of a face first.

    python3 godot/sanctum/tools/lamps_in.py <dump_tris dir> <zone[,zone...]> ["x y z" ...] [--near=0.12] [--share=0.35]

Reads what tools/dump_tris.gd wrote (`<zone>.bin`, `<zone>.json`, `frames.json`, `lamps.json`; no lane, some seconds a zone). A lamp without a shadow in the middle of a rock lights the rooms round it
through the rock, and no picture says why. (In a hollow pier only a fifth to a third of the rays find a back: ask once with --share=0.12 and read the list.) A lamp in its own small globe is meant to be there: what is nearer than --near is left out. With places given (in the zone's axes) it answers for each of
them, which is how one finds the open air to put the lamp in."""
import sys, json, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import peep
NEAR = ([float(a[7:]) for a in sys.argv if a.startswith('--near=')] or [0.12])[0]
SHARE = ([float(a[8:]) for a in sys.argv if a.startswith('--share=')] or [0.35])[0]
sys.argv = [a for a in sys.argv if not a.startswith(('--near=', '--share='))]
D = sys.argv[1]
zones = sys.argv[2].split(',')
fr = peep.frames(D)
lamps = json.load(open(os.path.join(D, 'lamps.json')))
n = 200
i = np.arange(n) + .5
ph = np.arccos(1 - 2 * i / n); th = np.pi * (1 + 5 ** .5) * i
R = np.stack([np.cos(th) * np.sin(ph), np.cos(ph), np.sin(th) * np.sin(ph)], 1).astype(np.float32)
for z in zones:
    pts = []
    if len(sys.argv) > 3:
        pts = [(a, np.array([float(q) for q in a.split()]), None) for a in sys.argv[3:]]
    else:
        B0, o0 = fr[z]; inv = np.linalg.inv(B0)
        for l in lamps[z]['lamps']:
            xf = l['xf']
            p = np.array(xf[9:12] if len(xf) == 12 else xf[-1], float)
            pts.append(('%s e %.2f reach %.1f shadow %s' % (l.get('kind', '?'), l.get('e', 0), l.get('reach', 0), l.get('shadow')), p, l))
    if not pts:
        continue
    best = np.full((len(pts), n), 1e9, np.float32); back = np.zeros((len(pts), n), bool); who = np.full((len(pts), n), -1)
    names = []
    for row, v, ix, places in peep.surfaces(D, z, z, fr):
        both = peep.kind(row) == 1
        names.append(row['key'] or row['name'])
        lo, hi = v.min(0), v.max(0)
        c0 = (lo + hi) / 2; r0 = np.linalg.norm(hi - lo) / 2
        for M3, o in places:
            c = c0 @ M3 + o
            sc = np.linalg.norm(M3, axis=1).max()
            for pi, (nm, p, l) in enumerate(pts):
                reach = 6.0
                if np.linalg.norm(c - p) > r0 * sc + reach:
                    continue
                w = (v @ M3 + o - p).astype(np.float32)
                T = w[ix]
                k = (np.abs(T).min(1) < reach).all(1) & ~((T > reach).all(1).any(1)) & ~((T < -reach).all(1).any(1))
                T = T[k]
                if not len(T):
                    continue
                M = np.transpose(T, (0, 2, 1)).astype(np.float64)
                g = np.abs(np.linalg.det(M)) > 1e-12
                T, M = T[g], M[g]
                if not len(M):
                    continue
                nn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
                I = np.linalg.inv(M).astype(np.float32)
                for a in range(0, len(I), 8000):
                    J = I[a:a + 8000]
                    l3 = (J.reshape(-1, 3) @ R.T).reshape(len(J), 3, -1)
                    s = l3.sum(1)
                    ok = (l3 >= -1e-6).all(1) & (s > 1e-9)
                    d = np.where(ok, 1.0 / np.where(ok, s, 1), 1e9)
                    j = d.argmin(0); m = d[j, np.arange(n)]
                    b = m < best[pi]
                    best[pi][b] = m[b]
                    who[pi][b] = len(names) - 1
                    front = (nn[a:a + 8000][j] * R).sum(1) > 0       # (clockwise seen from here is a front)
                    back[pi][b] = False if both else ~front[b]
    for pi, (nm, p, l) in enumerate(pts):
        hit = best[pi] < 1e8
        bk = back[pi] & hit
        near = best[pi][hit].min() if hit.any() else -1
        if len(sys.argv) > 3 or (bk.sum() > SHARE * n and near > NEAR):
            wn = {}
            for q in np.nonzero(bk)[0]:
                wn[names[who[pi][q]]] = wn.get(names[who[pi][q]], 0) + 1
            print('%s (%.2f, %.2f, %.2f) %s: %d of %d rays meet a back, nearest %.2f m; %s' % (z, *p, nm, bk.sum(), n, near, sorted(wn.items(), key=lambda q: -q[1])[:4]))
