#!/usr/bin/env python3
"""What in the stations does not lie on a hump: godot/data/<land>/solids.json.

The land's low humps (godot/krator/land_shape.gd: a metre high at most, and small knolls) run through a station's square, because its builder
seats what it sets down on the land as it finds it. A frozen pool, a sinter apron or a rock 100 m wide does not bend. godot/tools/stand_pieces.gd
writes every piece of every station, with the ground under it, as the game builds them; run on the land without the humps and on the land with
them, the two say which pieces left the ground or sank into it. Those hold the humps off ("solids": 4 m squares and up), and so does the stations'
water ("waters": where it lies and its level). In drawn metres. RUN IT AGAIN when a station is placed, moved or changed:

  P=res://tools/stand_pieces.gd;  F="--drawn --no-flora --no-grass --no-life --soils"      (each run through tools/harness.py lock, some 6 minutes)
  godot --headless --path godot --script $P -- $F --out=<flat> --no-land-shape
  godot --headless --path godot --script $P -- $F --out=<open> --open-stations
  python openworld/xanadu-sphere/tools/stand_solids.py <flat> <open>                       writes the file
  godot --headless --path godot --script $P -- $F --out=<laid>
  python openworld/xanadu-sphere/tools/stand_solids.py <flat> <laid> --more                what is still not at home is added; again until none is
  ... --check   says what is not at home and writes nothing (exit 1 when anything is)
  python openworld/xanadu-sphere/tools/stand_solids.py --floors <laid>                     last: "looks", the stations it has looked at, and "floors", where
                                                                                           something lies flat on their ground (4 m squares and up)
The ground at one's feet (godot/krator/near_ground.gd: lumps, loose stones, grass) runs through a station that is among the looks, and keeps off its floors.
The south-east basin: --land=se-basins, and the runs with --scene=res://se_basins_open.tscn --no-se-towns --no-se-flora
"""
import json
import os
import re
import sys

import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
LANDS = {'xanadu': 'godot/data/xanadu-sphere/solids.json', 'se-basins': 'godot/data/se-basins/solids.json'}
CELL = 2.0                      # metres: a piece's underside is looked at by squares of this
SQUARE = 4.0                    # and held by squares of this
FLOAT, SUNK = 0.15, 0.15        # metres off the ground, or further into it, that show
MOST = 0.03                     # the share of a wide piece's underside that may stand so before the whole of it is held
LOW, HIGH = -0.12, 0.30         # metres over the ground between which a lump, a stone or a tuft would come up through what lies flat there
LEVEL = 0.86                    # flat: within 30 degrees
LIES = 0.6                      # square metres of it in a square
AIR = re.compile(r'cloud|steam|smoke|fog|mist', re.I)       # a sheet of cloud in a pit stands on nothing


def load(d):
    with open(os.path.join(d, 'pieces.json'), encoding='utf-8') as f:
        m = json.load(f)
    m['V'] = np.fromfile(os.path.join(d, 'verts.f32'), '<f4').reshape(-1, 3)
    m['I'] = np.fromfile(os.path.join(d, 'index.i32'), '<i4')
    m['G'] = np.fromfile(os.path.join(d, 'ground.f32'), '<f4')
    m['lk'] = {l['name']: l for l in m['looks']}
    m['by'] = named(m, [((p['look'], p['path']), p) for p in m['pieces']])
    m['few'] = named(m, [((s[0], s[1]), s) for s in m['small']])
    return m


def named(m, L):
    """by station and path: a node Godot named itself has a running number, so the order it was made in tells it apart"""
    out, n = {}, {}
    for (look, path), p in L:
        k = (m['looks'][look]['name'], re.sub(r'@\d+', '@', path))
        n[k] = n.get(k, -1) + 1
        out[k + (n[k],)] = p
    return out


def ground(m, l, x, z):
    """the drawn ground at places of a station: its 4 m posts, each square split as the game splits it"""
    x0, z0, n, k = l['grid']
    n, k = int(n), int(k)
    if len(x) and (min(x.min() - x0, z.min() - z0) < -0.01 or max(x.max() - x0 - 4 * (n - 1), z.max() - z0 - 4 * (k - 1)) > 0.01):
        sys.exit('%s has something outside the %d x %d m of ground looked at under it: MOST in godot/tools/stand_pieces.gd' % (l['name'], n * 4, k * 4))
    H = m['G'][int(l['at']):int(l['at']) + n * k].reshape(k, n)
    fx = np.clip((x - x0) / 4.0, 0, n - 1.001)
    fz = np.clip((z - z0) / 4.0, 0, k - 1.001)
    i, j = fx.astype(int), fz.astype(int)
    fx, fz = fx - i, fz - j
    a, b, c, d = H[j, i], H[j, i + 1], H[j + 1, i], H[j + 1, i + 1]
    return np.where(fx + fz <= 1, a + (b - a) * fx + (c - a) * fz, d + (c - d) * (1 - fx) + (b - d) * (1 - fz))


def samples(m, p, step=1.6):
    """a piece's vertices, and points of its large triangles"""
    V = m['V'][p['v']:p['v'] + p['nv']].astype(np.float64)
    I = m['I'][p['i']:p['i'] + p['ni']] if p['ni'] else np.arange(len(V) // 3 * 3)
    T = V[I.reshape(-1, 3)]
    e = np.maximum.reduce([np.linalg.norm(T[:, a] - T[:, b], axis=1) for a, b in ((1, 0), (2, 1), (0, 2))])
    out = [V]
    for lo, hi in ((step * 1.5, 6.0), (6.0, 20.0), (20.0, 60.0), (60.0, 1e9)):
        q = T[(e >= lo) & (e < hi)]
        if not len(q):
            continue
        n = min(int(np.ceil(min(hi, float(e.max())) / step)), 40 if len(q) < 4000 else 8)
        u, v = np.meshgrid(np.arange(n + 1) / n, np.arange(n + 1) / n)
        k = u + v <= 1.0001
        u, v = u[k], v[k]
        q = q[::max(1, len(q) * len(u) // 6_000_000)]
        out.append((q[:, None, 0] * (1 - u - v)[None, :, None] + q[:, None, 1] * u[None, :, None] + q[:, None, 2] * v[None, :, None]).reshape(-1, 3))
    return np.concatenate(out)


def cells(P, c):
    """by squares of CELL: a key, the lowest and the highest it stands over the ground, the square's corner"""
    k = np.floor(P[:, 0] / CELL).astype(np.int64) * 1_000_003 + np.floor(P[:, 2] / CELL).astype(np.int64)
    o = np.lexsort((c, k))
    k, c, q = k[o], c[o], P[o]
    s = np.flatnonzero(np.r_[True, k[1:] != k[:-1]])
    e = np.r_[s[1:], len(k)] - 1
    return k[s], c[s], c[e], np.floor(q[s, 0] / CELL) * CELL, np.floor(q[s, 2] / CELL) * CELL


def boxes(q):
    """a set of squares (z, x) as few boxes: runs along x, those of one width joined down z"""
    runs, out = [], []
    for z, x in sorted(q):
        if runs and runs[-1][0] == z and runs[-1][2] == x - 1:
            runs[-1][2] = x
        else:
            runs.append([z, x, x])
    last = {}
    for z, a, b in runs:
        r = last.get((a, b))
        if r is not None and r[3] == z - 1:
            r[3] = z
        else:
            r = [a, b, z, z]
            last[(a, b)] = r
            out.append(r)
    return [[a * SQUARE, z0 * SQUARE, (b + 1) * SQUARE, (z1 + 1) * SQUARE] for a, b, z0, z1 in out]


def look(F, L, more=False):
    """what is not at home on the land of L as it was on F's: rows to read, the squares to hold, and every water. more: a second time round, where
    a piece's own squares are held and it is still off, because its builder asked for the ground elsewhere: in its middle, or a few steps away"""
    rows, hold, waters, lost = [], set(), [], 0

    def keep(x, z):
        hold.update(zip(np.floor(z / SQUARE).astype(int).tolist(), np.floor(x / SQUARE).astype(int).tolist()))
    for key, p in F['by'].items():
        q = L['by'].get(key)
        if q is None:
            lost += 1
            continue
        if AIR.search(key[1].split('/')[-1]):
            continue
        l, l2 = F['lk'][key[0]], L['lk'][key[0]]
        P = samples(F, p)
        cf = P[:, 1] - ground(F, l, P[:, 0], P[:, 2])
        V = P[:p['nv']]
        wet = re.search(r'water|laguna', p['mat'] + ' ' + key[1].split('/')[-1].lower()) or re.search(r'pool|tarn', key[1].split('/')[-1].lower()) and np.ptp(V[:, 1]) < 0.05
        if wet and np.ptp(V[:, 1]) < 0.05 and np.ptp(V[:, 0]) * np.ptp(V[:, 2]) > 20:       # a level sheet: by its level, as the lakes
            w = cf > 0.02
            if w.any():
                waters.append([float(P[w, 0].min()), float(P[w, 2].min()), float(P[w, 0].max()), float(P[w, 2].max()), float(V[:, 1].mean())])
            continue
        Q = samples(L, q)
        cs = Q[:, 1] - ground(L, l2, Q[:, 0], Q[:, 2])
        kf, lf, hf, xf, zf = cells(P, cf)
        ks, ls, hs, _, _ = cells(Q, cs)
        _, i, j = np.intersect1d(kf, ks, return_indices=True)
        if not len(i):
            continue
        lf, hf, xf, zf, ls, hs = lf[i], hf[i], xf[i], zf[i], ls[j], hs[j]
        near = (lf < 0.12) & (hf > -0.05)
        up = near & (ls > FLOAT) & (ls - lf > FLOAT - 0.04)
        down = (lf < 1.2) & (hf > 0.03) & (hf < 1.5) & (hf - hs > SUNK) & (hs < np.maximum(0.3 * hf, 0.02))
        if wet:                                                                              # (one that runs down a slope: never ground over it)
            down |= (hf > 0.02) & (hs < 0.0)
        bad = up | down
        if not bad.any():
            continue
        stiff = bool(p['nv'] == q['nv'] and np.ptp(L['V'][q['v']:q['v'] + q['nv'], 1] - F['V'][p['v']:p['v'] + p['nv'], 1]) < 0.03)
        part = bad.sum() / max(near.sum(), 1)
        rows.append((float(np.abs(ls - lf)[bad].max()), key[0], key[1], int(near.sum()), int(up.sum()), int(down.sum()), 'stiff' if stiff else 'wet' if wet else ''))
        k = (hf > -0.4) & ((lf < 3.0) | (more & stiff)) if stiff or wet or part > MOST or len(lf) < 200 else bad
        keep(xf[k], zf[k])
        keep(xf[k] + CELL * 0.99, zf[k] + CELL * 0.99)
        if more and not stiff:
            for dx, dz in ((a, b) for a in (-12, -8, -4, 0, 4, 8, 12) for b in (-12, -8, -4, 0, 4, 8, 12)):
                keep(xf[bad] + dx, zf[bad] + dz)
    # the small ones: the lowest point of each, and with it whatever hangs on the same node
    kin, n, off = {}, 0, []
    for key, a in F['few'].items():
        b = L['few'].get(key)
        if b is None:
            lost += 1
            continue
        ca = a[3] - float(ground(F, F['lk'][key[0]], np.array([a[2]]), np.array([a[4]]))[0])
        cb = b[3] - float(ground(L, L['lk'][key[0]], np.array([b[2]]), np.array([b[4]]))[0])
        kin.setdefault((key[0], key[1].rsplit('/', 1)[0]), []).append((a[2], a[4]))
        n += 1
        if -1.5 < ca < 0.12 and (cb > max(FLOAT, ca + 0.12) or (cb < ca - SUNK and cb + a[5] - a[3] < 0.55 * (ca + a[5] - a[3]))):
            off.append((abs(cb - ca), key, a))
    for d, key, a in off:
        rows.append((d, key[0], key[1], 0, 1, 0, 'small'))
        near = [k for k in kin[(key[0], key[1].rsplit('/', 1)[0])] if abs(k[0] - a[2]) + abs(k[1] - a[4]) < 24.0]
        keep(np.array([k[0] for k in near]), np.array([k[1] for k in near]))
    rows.sort(reverse=True)
    print('%d wide pieces and %d small ones in %d stations (%d in one run only): %d wide and %d small are not at home; %d waters'
          % (len(F['by']), n, len(F['looks']), lost, len(rows) - len(off), len(off), len(waters)))
    return rows, hold, waters


def flats(L):
    """the squares of SQUARE metres where something lies flat on the ground of a station: a deck, a rug, a road, a sheet of sinter"""
    out, lies = {}, {}
    for p in L['pieces']:
        name = p['path'].split('/')[-1]
        if AIR.search(name):
            continue
        V = L['V'][p['v']:p['v'] + p['nv']].astype(np.float64)
        I = L['I'][p['i']:p['i'] + p['ni']] if p['ni'] else np.arange(len(V) // 3 * 3)
        T = V[I.reshape(-1, 3)]
        N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        A = np.linalg.norm(N, axis=1)
        T, A = T[np.abs(N[:, 1]) > LEVEL * A], 0.5 * A[np.abs(N[:, 1]) > LEVEL * A]
        T, A = T[A > 1e-4], A[A > 1e-4]
        l = L['looks'][p['look']]
        for lo, hi, n in ((0, 1.0, 1), (1.0, 8.0, 3), (8.0, 60.0, 8), (60.0, 1e4, 28), (1e4, 1e12, 90)):      # (a large one in as many parts)
            k = (A >= lo) & (A < hi)
            if not k.any():
                continue
            u, v = np.meshgrid((np.arange(n) + 1 / 3) / n, (np.arange(n) + 1 / 3) / n)
            w = u + v < 1.0
            u, v = u[w], v[w]
            q, part = T[k], (A[k] / len(u))[:, None] * np.ones(len(u))[None, :]
            P = (q[:, None, 0] * (1 - u - v)[None, :, None] + q[:, None, 1] * u[None, :, None] + q[:, None, 2] * v[None, :, None]).reshape(-1, 3)
            c = P[:, 1] - ground(L, l, P[:, 0], P[:, 2])
            near = (c > LOW) & (c < HIGH)
            if near.any():
                z, x = np.floor(P[near, 2] / SQUARE).astype(int), np.floor(P[near, 0] / SQUARE).astype(int)
                sq, i = np.unique(np.stack([z, x], 1), axis=0, return_inverse=True)
                for (a, b), m2 in zip(sq.tolist(), np.bincount(i.reshape(-1), part.reshape(-1)[near]).tolist()):
                    out[(a, b)] = out.get((a, b), 0.0) + m2
                    lies.setdefault(l['name'], {}).setdefault(re.sub(r'\d+', '#', name), set()).add((a, b))
    for s in L['small']:
        if len(s) < 10 or s[5] - s[3] > 0.25 or max(s[8] - s[6], s[9] - s[7]) < 0.9:
            continue
        l = L['looks'][s[0]]
        if abs(s[3] - float(ground(L, l, np.array([s[2]]), np.array([s[4]]))[0])) < 0.25:
            for a in range(int(np.floor(s[7] / SQUARE)), int(np.floor(s[9] / SQUARE)) + 1):
                for b in range(int(np.floor(s[6] / SQUARE)), int(np.floor(s[8] / SQUARE)) + 1):
                    out[(a, b)] = out.get((a, b), 0.0) + LIES
                    lies.setdefault(l['name'], {}).setdefault('small', set()).add((a, b))
    return {k for k, m2 in out.items() if m2 >= LIES}, lies


def write(land, d):
    to = os.path.join(ROOT, LANDS[land])
    s = '{"format": "krator-land-solids", "version": 1, "from": "openworld/xanadu-sphere/tools/stand_solids.py", "frame": "drawn metres",\n'
    s += ',\n'.join(' "%s": [\n%s\n ]' % (k, ',\n'.join('  ' + json.dumps(r) for r in d[k])) for k in ('solids', 'waters', 'looks', 'floors') if k in d) + '\n}\n'
    with open(to + '.tmp~', 'w', encoding='utf-8', newline='\n') as f:
        f.write(s)
    os.replace(to + '.tmp~', to)


def main():
    a = [s for s in sys.argv[1:] if not s.startswith('--')]
    land = next((s[7:] for s in sys.argv if s.startswith('--land=')), 'xanadu')
    to = os.path.join(ROOT, LANDS[land])
    if '--floors' in sys.argv:
        L = load(a[0])
        ox, oz = L['off']
        hold, lies = flats(L)
        for l in L['looks']:
            x0, z0, n, k = l['grid']
            by = sorted(((len(v & hold), q) for q, v in lies.get(l['name'], {}).items()), reverse=True)
            print('  %-46s %5d x %-5d m, %5.1f%% of it under something flat: %s' % (l['name'][:46], n * 4, k * 4,
                  100.0 * len(set().union(*lies.get(l['name'], {0: set()}).values()) & hold) / (n * k), ', '.join('%s %d' % (q[:30], c) for c, q in by[:5] if c)))
        with open(to, encoding='utf-8') as f:
            was = json.load(f)
        was['looks'] = [[round(l['square'][k] + (ox, oz)[k % 2], 1) for k in range(4)] + [l['name']] for l in L['looks']]
        was['floors'] = [[b[0] + ox, b[1] + oz, b[2] + ox, b[3] + oz] for b in boxes(hold)]
        write(land, was)
        print('wrote %s: %d stations looked at, %d floors on %.3f km2' % (LANDS[land], len(was['looks']), len(was['floors']), len(hold) * SQUARE * SQUARE * 1e-6))
        return
    F, L = load(a[0]), load(a[1])
    rows, hold, waters = look(F, L, '--more' in sys.argv)
    for r in rows[:next((int(s[7:]) for s in sys.argv if s.startswith('--show=')), 30)]:
        print('  %5.2f m  %-46s %-60s %5d squares, %4d up, %4d under  %s' % (r[0], r[1][:46], r[2][-60:], *r[3:]))
    if '--check' in sys.argv:
        sys.exit(1 if rows else 0)
    ox, oz = F['off']
    if '--more' in sys.argv:
        with open(to, encoding='utf-8') as f:
            was = json.load(f)
        for b in was['solids']:
            hold.update((z, x) for z in range(round((b[1] - oz) / SQUARE), round((b[3] - oz) / SQUARE)) for x in range(round((b[0] - ox) / SQUARE), round((b[2] - ox) / SQUARE)))
    out = {'solids': [[b[0] + ox, b[1] + oz, b[2] + ox, b[3] + oz] for b in boxes(hold)],
           'waters': [[round(w[0] + ox, 1), round(w[1] + oz, 1), round(w[2] + ox, 1), round(w[3] + oz, 1), round(w[4], 2)] for w in sorted(waters)]}
    if os.path.exists(to):
        with open(to, encoding='utf-8') as f:
            was = json.load(f)
        out.update({k: was[k] for k in ('looks', 'floors') if k in was})
    write(land, out)
    print('wrote %s: %d boxes on %.3f km2, %d waters' % (LANDS[land], len(out['solids']), len(hold) * SQUARE * SQUARE * 1e-6, len(waters)))


if __name__ == '__main__':
    main()
