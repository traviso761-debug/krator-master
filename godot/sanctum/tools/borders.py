#!/usr/bin/env python3
"""Whose light stops at a border: a lamp lights its own zone (and people), so whatever else stands before it, being another zone's, stays black.

    python3 godot/sanctum/tools/borders.py <dump_tris dir> <zone[,zone...]> [--with=zone,zone...] [--least=0.05] [--most=40] [--rays=400] [--near=0.25] [--far=12] [--knows=court>shell,...]

Reads what tools/dump_tris.gd wrote (`<zone>.bin`, `<zone>.json`, `frames.json`, `lamps.json`; no lane, some seconds a zone). From every lamp of the zones named, rays go out to the first
thing they meet in ANY of the zones (`--with`: only these neighbours). Where that belongs to another zone and shows its front, the lamp ought to light it and does not. The table
says which lamp, whose stuff, over how much of the lamp's sphere, how strong the light would be there (mean and strongest, the engine's own falloff), and where.
What is nearer to a lamp than --near is its own globe or hood and is looked through; further than --far metres nothing is asked, whatever the lamp's reach. Cure: `z.call("lights_too", lamp, ["zone", ...])` in a house whose zone has it, or `lamp.light_cull_mask |= ...`. A lamp that is let into the other zone is not named (the dump says for which layers it shines); `--knows=a>b` leaves out what is meant to be so.

A picture shows only a black wall beside a burning lantern, and one looks for the fault in the wall.
"""
import sys
import os
import json
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import peep

np.seterr(all='ignore')


def rays(n):
    i = np.arange(n) + .5
    ph = np.arccos(1 - 2 * i / n)
    th = np.pi * (1 + 5 ** .5) * i
    return np.stack([np.cos(th) * np.sin(ph), np.cos(ph), np.sin(th) * np.sin(ph)], 1).astype(np.float32)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opt = dict((a[2:].split('=', 1) + ['1'])[:2] for a in sys.argv[1:] if a.startswith('--'))
    if len(args) < 2:
        sys.exit(__doc__)
    d, zones = args[0], args[1].split(',')
    fr = peep.frames(d)
    lamps = json.load(open(os.path.join(d, 'lamps.json')))
    others = opt['with'].split(',') if 'with' in opt else sorted(fr)
    every = sorted(set(others) | set(zones))
    knows = set(tuple(q.split('>')) for q in opt.get('knows', '').split(',') if q)
    n = int(opt.get('rays', 400))
    near_by = 1.0 / float(opt.get('near', 0.25))
    far = float(opt.get('far', 12))
    R = rays(n)
    L = []
    for z in zones:
        B, o = fr[z]
        for l in lamps[z]['lamps']:
            xf = np.array(l['xf'], float).reshape(4, 3)
            if l.get('reach', 0) <= 0 or l.get('e', 0) <= 0:
                continue
            p = xf[3] @ B + o
            look = -(xf[2] @ B)                       # (a lamp looks along its own -z)
            look /= max(np.linalg.norm(look), 1e-9)
            L.append((z, l, p, look, min(float(l['reach']), far)))
    if not L:
        return
    P = np.array([l[2] for l in L])
    reach = np.array([l[4] for l in L])
    best = np.full((len(L), n), 1e9, np.float32)
    whose = np.full((len(L), n), -1)
    stuff = np.full((len(L), n), -1)
    front = np.zeros((len(L), n), bool)
    cosn = np.zeros((len(L), n), np.float32)
    names = []
    for zi, zone in enumerate(every):
        B, o = fr[zone]
        for row, v, ix, places in peep.surfaces(d, zone, zone, fr):
            both = peep.kind(row) == 1
            names.append(row['key'] or row['name'])
            c0 = (v.min(0) + v.max(0)) / 2
            r0 = np.linalg.norm(v.max(0) - v.min(0)) / 2
            for M3, o2 in places:
                M, oo = M3 @ B, o2 @ B + o
                sc = np.linalg.norm(M3, axis=1).max()
                c = c0 @ M + oo
                near = np.nonzero(np.linalg.norm(P - c, axis=1) < r0 * sc + reach)[0]
                if not len(near):
                    continue
                W = (v @ M + oo)
                T0 = W[ix].astype(np.float32)
                lo, hi = T0.min(1), T0.max(1)
                for pi in near:
                    p, q = P[pi].astype(np.float32), reach[pi]
                    k = ((lo < p + q) & (hi > p - q)).all(1)
                    T = T0[k] - p
                    if not len(T):
                        continue
                    A = np.transpose(T, (0, 2, 1)).astype(np.float64)
                    g = np.abs(np.linalg.det(A)) > 1e-12
                    T, A = T[g], A[g]
                    if not len(A):
                        continue
                    nn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
                    nn /= np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12)
                    I = np.linalg.inv(A).astype(np.float32)
                    for a in range(0, len(I), 6000):
                        J = I[a:a + 6000]
                        l3 = (J.reshape(-1, 3) @ R.T).reshape(len(J), 3, -1)
                        s = l3.sum(1)
                        ok = (l3 >= -1e-6).all(1) & (s > 1e-9) & (s < near_by)
                        dd = np.where(ok, 1.0 / np.where(ok, s, 1), 1e9)
                        j = dd.argmin(0)
                        m = dd[j, np.arange(n)]
                        b = m < best[pi] - (0.002 if not both else 0.001)
                        if not b.any():
                            continue
                        cs = (nn[a:a + 6000][j] * R).sum(1)
                        best[pi][b] = m[b]
                        whose[pi][b] = zi
                        stuff[pi][b] = len(names) - 1
                        front[pi][b] = True if both else (cs > 0)[b]
                        cosn[pi][b] = np.abs(cs)[b]
    out = []
    for i, (z, l, p, look, r) in enumerate(L):
        dist = best[i]
        hit = (dist < r) & front[i]
        shine = np.ones(n)
        if l.get('kind') == 'spot':
            shine = ((R @ look) > np.cos(np.radians(float(l.get('angle', 45.0))))).astype(float)
        elif l.get('kind') == 'area':
            shine = np.maximum(0.0, R @ look)
        full = float(l['reach'])
        att = np.maximum(0.0, 1 - (dist / full) ** 4) ** 2 * np.maximum(dist, 0.05) ** -float(l.get('att', 1.4))
        light = float(l['e']) * att * cosn[i] * shine
        for zi, other in enumerate(every):
            if other == z or (z, other) in knows:
                continue
            if 'mask' in l and int(l['mask']) & int(lamps.get(other, {}).get('layers', 0)):      # (it is let into that zone already)
                continue
            m = hit & (whose[i] == zi) & (light > 0.004)
            if not m.any():
                continue
            k = np.argmax(np.where(m, light, 0))
            by = {}
            for q in np.nonzero(m)[0]:
                by[names[stuff[i][q]]] = by.get(names[stuff[i][q]], 0) + 1
            at = p + R[k] * dist[k]
            out.append((float(light[m].sum() / n), z, other, l, p, int(m.sum()), float(light[m].mean()), float(light[k]), at, sorted(by.items(), key=lambda q: -q[1])[:3]))
    out.sort(key=lambda q: -q[0])
    least = float(opt.get('least', 0.05))
    for flux, z, other, l, p, m, mean, peak, at, by in out[:int(opt.get('most', 40))]:
        if peak < least:
            continue
        print('%-8s > %-8s %4.1f %% of %-4s e %.2f reach %.1f at world (%.2f, %.2f, %.2f) %s: would give %.3f in the mean, %.2f at (%.2f, %.2f, %.2f); %s' % (
            z, other, 100.0 * m / n, l.get('kind', '?'), l['e'], l['reach'], *p, 'shadow' if l.get('shadow') else 'no shadow', mean, peak, *at, ', '.join('%s %d' % q for q in by)))


if __name__ == '__main__':
    main()
