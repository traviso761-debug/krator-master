#!/usr/bin/env python3
"""WHOSE LIGHT IS THIS: what stands behind points of a picture, and every lamp that lights it there, the strongest first, through a wall or not.

    python3 godot/sanctum/tools/whose_light.py <dump_tris dir> <views.json> "<view name or its beginning> x y [x y ...]" ... [--size=800x450] [--least=0.03] [--most=6] [--shut] [--also=zone,zone] [--deep=1]
    python3 godot/sanctum/tools/whose_light.py <dump_tris dir> <zone[,zone...]> "x y z" ...            (places in the world: whatever lies nearest under or before them)

Reads what tools/dump_tris.gd wrote (`<zone>.bin`, `<zone>.json`, `frames.json`, `lamps.json`; no lane, about half a minute a set of zones). For each point: the part, its stuff, its place in the
world and which way it faces; then the lamps whose layers reach it (a lamp lights its own zone, and whichever it was let into), with the engine's own falloff, the angle and a spot's cone reckoned in,
and a line from the place to the lamp. A lamp with a shadow that meets something on the way gives nothing and is left out; one WITHOUT a shadow shines through it, and the line says through what: a pool of
light on a floor with no lamp over it, a warm patch on a hill behind a parapet. What is not here: bounced light, the sky's, the sun's, highlights and reflections, so a mark that no lamp explains is one of those.
Doors stand open (--shut: as in the dump). Ask pixel.py what a stripe is, this why it is bright."""
import sys
import os
import json
import numpy as np
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import peep  # noqa: E402

np.seterr(all='ignore')


def meet(R, O, D, lo, hi, first=True, back_too=False, casters=False):
    """rays O + t D (t from lo to hi, one each): t of what is met first, its row in R and its normal. casters: only what throws a shadow, whichever way it faces"""
    n = len(O)
    best = np.where(np.isfinite(hi), hi, 1e9).astype(np.float64)
    who = -np.ones(n, int)
    nor = np.zeros((n, 3))
    ln = np.linalg.norm(D, axis=1)
    U = D / ln[:, None]
    for ri, (row, zone, v, ix, M, o) in enumerate(R):
        if casters and not row.get('cast', 1):
            continue
        c0, r0 = row['_c'], row['_r']
        both = peep.kind(row) == 1
        c = c0 @ M + o
        sc = np.linalg.norm(M, axis=1).max()
        w = c - O
        along = (w * U).sum(1)
        t_ = np.clip(along, lo * ln, best * ln)
        far = np.linalg.norm(w - U * t_[:, None], axis=1)
        k = np.nonzero(far < r0 * sc + 1e-3)[0]
        if not len(k):
            continue
        T = (v @ M + o)[ix]
        a, e1, e2 = T[:, 0], T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]
        nn = np.cross(e1, e2)
        for i in k:
            d, p = D[i], O[i]
            h = np.cross(d, e2)
            det = (e1 * h).sum(1)
            ok = np.abs(det) > 1e-14
            f = np.where(ok, 1.0 / np.where(ok, det, 1), 0)
            s = p - a
            u = f * (s * h).sum(1)
            q = np.cross(s, e1)
            vv = f * (q @ d)
            t = f * (e2 * q).sum(1)
            ok &= (u >= -1e-6) & (vv >= -1e-6) & (u + vv <= 1 + 1e-6) & (t > lo[i]) & (t < best[i])
            if not (both or back_too):
                ok &= (nn @ d) > 0                    # (clockwise: a front has its cross product pointing away from whoever sees it)
            if ok.any():
                j = np.where(ok, t, 1e9).argmin()
                best[i] = t[j]
                who[i] = ri
                m = nn[j] / max(np.linalg.norm(nn[j]), 1e-12)
                nor[i] = -m if (m @ d) > 0 else m
    return best, who, nor


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opt = dict((a[2:].split('=', 1) + ['1'])[:2] for a in sys.argv[1:] if a.startswith('--'))
    if len(args) < 3:
        sys.exit(__doc__)
    d = args[0]
    fr = peep.frames(d)
    lamps = json.load(open(os.path.join(d, 'lamps.json')))
    W, H = (int(q) for q in opt.get('size', '800x450').split('x'))
    jobs = {}                                          # zones -> [(name, origin, direction)]
    if os.path.exists(args[1]):
        views = json.load(open(args[1], encoding='utf-8'))
        views = views if isinstance(views, list) else [views]
        for a in args[2:]:
            q = a.split()
            v = [w for w in views if w['name'].startswith(q[0])]
            if not v:
                sys.exit('no view is called ' + q[0])
            v = v[0]
            eye, at = np.array(v['eye'], float), np.array(v['at'], float)
            f = (at - eye) / np.linalg.norm(at - eye)
            r = np.cross(f, [0, 1.0, 0]); r /= np.linalg.norm(r)
            u = np.cross(r, f)
            th = np.tan(np.radians(v.get('fov', 70)) / 2)
            zs = tuple(z for z in (v.get('build', v.get('zone', '')) + ',' + opt.get('also', '')).split(',') if z)
            for x, y in zip(q[1::2], q[2::2]):
                X = ((float(x) + .5) / W * 2 - 1) * th * W / H
                Y = (1 - (float(y) + .5) / H * 2) * th
                jobs.setdefault(zs, []).append(('%s (%s,%s)' % (v['name'], x, y), eye, f + r * X + u * Y))
    else:
        zs = tuple(args[1].split(','))
        for a in args[2:]:
            p = np.array([float(q) for q in a.split()])
            jobs.setdefault(zs, []).append((a, p + [0, 0.3, 0], np.array([1e-4, -1.0, 1e-4])))
    least, most = float(opt.get('least', 0.03)), int(opt.get('most', 6))
    for zs, rays in jobs.items():
        R = []
        for z in zs:
            B, o = fr[z]
            for row, v, ix, places in peep.surfaces(d, z, z, fr, False, 'shut' not in opt):
                row['_c'] = (v.min(0) + v.max(0)) / 2
                row['_r'] = np.linalg.norm(v.max(0) - v.min(0)) / 2
                for M3, o2 in places:
                    R.append((row, z, v, ix, M3 @ B, o2 @ B + o))
        O = np.array([r[1] for r in rays]); D = np.array([r[2] for r in rays])
        lo = np.full(len(rays), 0.05)
        for depth in range(int(opt.get('deep', 1))):
            t, who, nor = meet(R, O, D, lo, np.full(len(rays), np.inf))
            P = O + D * t[:, None]
            S, L = [], []
            for i, (nm, _o, _d) in enumerate(rays):
                if who[i] < 0:
                    continue
                zone = R[who[i]][1]
                bit = int(lamps[zone]['layers'])
                stands = bool(R[who[i]][0].get('layers', bit) & (1 << 17))
                for z in fr:
                    B, o = fr[z]
                    for l in lamps.get(z, {}).get('lamps', []):
                        if not int(l.get('mask', 0)) & bit and not (z == zone):
                            continue
                        xf = np.array(l['xf'], float).reshape(4, 3)
                        p = xf[3] @ B + o
                        w = p - P[i]
                        dist = np.linalg.norm(w)
                        reach = float(l.get('reach', 0))
                        if reach <= 0 or dist > reach or dist < 1e-3:
                            continue
                        ndl = (nor[i] @ w) / dist
                        if ndl <= 0:
                            continue
                        look = -(xf[2] @ B); look /= max(np.linalg.norm(look), 1e-9)
                        k = 1.0
                        if l.get('kind') == 'spot':
                            k = 1.0 if (-(w / dist) @ look) > np.cos(np.radians(float(l.get('angle', 45.0)))) else 0.0
                        elif l.get('kind') == 'area':
                            k = max(0.0, -(w / dist) @ look)
                        e = float(l['e']) * max(0.0, 1 - (dist / reach) ** 4) ** 2 * max(dist, .05) ** -float(l.get('att', 1.4)) * ndl * k
                        if e < least:
                            continue
                        S.append((i, z, l, p, dist, e, stands)); L.append((P[i] + nor[i] * 0.02, w))
            if S:
                t2, w2, _n = meet(R, np.array([q[0] for q in L]), np.array([q[1] for q in L]), np.zeros(len(L)), np.array([1 - 0.14 / max(q[4], .2) for q in S]), back_too=True, casters=True)
            for i, (nm, _o, _d) in enumerate(rays):
                if who[i] < 0:
                    print('%s: nothing' % nm)
                    continue
                row, zone = R[who[i]][0], R[who[i]][1]
                print('%s: %s %s/%s at (%.2f, %.2f, %.2f) %.1f m off, faces (%.2f, %.2f, %.2f)' % (nm, zone, row['name'], row['key'], *P[i], t[i] * np.linalg.norm(D[i]), *nor[i]))
                got = []
                for q, (j, z, l, p, dist, e, stands) in enumerate(S):
                    if j != i:
                        continue
                    shut = R[w2[q]] if w2[q] >= 0 else None
                    if shut is not None and l.get('shadow'):
                        continue
                    got.append((e, '    %.3f  %s %s e %.2f reach %.1f at (%.2f, %.2f, %.2f), %.2f m%s%s' % (e, z, l.get('kind', '?'), l['e'], l['reach'], *p, dist, ' "%s"' % l['name'] if not str(l.get('name', '@')).startswith('@') else '',
                                '' if shut is None else '  THROUGH %s %s/%s' % (shut[1], shut[0]['name'], shut[0]['key']))))
                got.sort(key=lambda q: -q[0])
                for e, line in got[:most]:
                    print(line)
                if not got:
                    print('    no lamp')
            lo = t + 0.005 / np.linalg.norm(D, axis=1)
    return


if __name__ == '__main__':
    main()
