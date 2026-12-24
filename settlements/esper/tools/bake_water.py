#!/usr/bin/env python3
"""The beds of Esper's running water, and its levels, baked from the ground Esper already has (2026-12-22).

    python settlements/esper/tools/bake_water.py            # write godot/data/esper/channels.json, channels.bin
    python settlements/esper/tools/bake_water.py --check    # bake again and fail if the written files differ, or a rule fails

WHY. Past the near ring the ground is drawn in 32 m cells: the Bruk cedra's 18 m channel and the leat's 2.8 m one fall between
its samples, and the valley floor there stands from 6 m under the river's line to 3 m over it. So the river hung in the air and
the leat was buried or afloat; even in the near ring's 4 m cells the leat's channel was choked every few metres.

WHAT. Read-only on ground.json, near.bin and mid.bin (what core/city and the town read stays as it is):
  1. levels fitted to the ground that is DRAWN (the grids, bilinear). The river: half a metre under the lowest ground within
     14 m, never rising downstream. The leat: outside the near ring the falling line nearest its ground (isotonic), starting in
     the river's water; inside, its own level (the tanks and the gardens are laid out by it);
  2. a bed cut (and where the ground is low, banked) along each, in finer cells that REPLACE the ring's own there: every mid
     cell a bed touches becomes 8 x 8 cells of 4 m; a 4 m cell (of those, or of the near ring) under the river 2 x 2 of 2 m,
     under the leat 4 x 4 of 1 m. A fine cell's edge against a coarser one lies on the coarser one's line, so nothing gapes.
godot/esper/es_ground.gd draws them, stands the player on them and answers height_at from them.

channels.bin, little-endian, in this order (counts in channels.json):
  mid_ij   int32   [i, j] of each mid cell replaced            mid_v    81 vertices each (9 x 9, rows by z)
  fine_ijs int32   [i, j, sub] of each 4 m cell replaced       fine_v   (sub + 1)^2 vertices each
     (i, j on the 4 m lattice from the mid grid's corner; `near` in json counts the first ones, which are the near ring's)
  the vertices' h float32, then gx, gz float32 (the ground's gradient, for its normal), then wet uint8, each for mid_v then fine_v
"""
import json, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, '..', '..', '..', 'godot', 'data', 'esper'))
RIVER_W, LEAT_W = 16.0, 2.4       # the ribbons' widths: the river's a little past its waterline, where its banks cut it off; the
                                  # leat's a little inside, so its edge is the ribbon's smooth fade, not the 1 m cells' corners
FINE = 4.0


def bil(a, c, h, x, z):
    n = a.shape[0]
    fx, fz = (x + h) / c, (z + h) / c
    i = np.clip(np.floor(fx).astype(int), 0, n - 2)
    j = np.clip(np.floor(fz).astype(int), 0, n - 2)
    u, v = np.clip(fx - i, 0, 1), np.clip(fz - j, 0, 1)
    return (a[j, i] * (1 - u) + a[j, i + 1] * u) * (1 - v) + (a[j + 1, i] * (1 - u) + a[j + 1, i + 1] * u) * v


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def dense(pts, step):
    """the plan es_ground's _ribbon draws through sparse points (Catmull-Rom past 20 m), a point every `step` metres or less"""
    P = np.array([p[:2] for p in pts], float)
    out = []
    for i in range(len(P) - 1):
        a, b, m, n = P[i], P[i + 1], P[max(i - 1, 0)], P[min(i + 2, len(P) - 1)]
        ln = np.hypot(*(b - a))
        k = max(1, int(np.ceil(ln / step)))
        for t in np.arange(k) / k:
            out.append(.5 * (2 * a + (b - m) * t + (2 * m - 5 * a + 4 * b - n) * t * t + (3 * a - m - 3 * b + n) * t ** 3) if ln > 20 else a + (b - a) * t)
    out.append(P[-1])
    return np.array(out)


def arc(P):
    return np.r_[0, np.cumsum(np.hypot(*np.diff(P[:, :2], axis=0).T))]


def falling_fit(y, w):
    """the never-rising line nearest y (weighted least squares: pool adjacent violators)"""
    S = []
    for a, b in zip(y, w):
        S.append([a, b, 1])
        while len(S) > 1 and S[-2][0] < S[-1][0]:
            q, p = S.pop(), S.pop()
            S.append([(p[0] * p[1] + q[0] * q[1]) / (p[1] + q[1]), p[1] + q[1], p[2] + q[2]])
    return np.concatenate([np.full(k, a) for a, _, k in S])


class Line:
    """distance to a polyline and its level at the nearest point, looking only at the pieces near the box asked about"""
    def __init__(self, P):
        self.A, self.B = P[:-1], P[1:]

    def near(self, x, z, reach):
        lo, hi = np.minimum(self.A, self.B), np.maximum(self.A, self.B)
        m = (lo[:, 0] < x.max() + reach) & (hi[:, 0] > x.min() - reach) & (lo[:, 1] < z.max() + reach) & (hi[:, 1] > z.min() - reach)
        d, lv = np.full(x.shape, 1e9), np.zeros(x.shape)
        if not m.any():
            return d, lv
        A, D = self.A[m], self.B[m] - self.A[m]
        t = np.clip(((x[..., None] - A[:, 0]) * D[:, 0] + (z[..., None] - A[:, 1]) * D[:, 1]) / np.maximum(D[:, 0] ** 2 + D[:, 1] ** 2, 1e-9), 0, 1)
        q = np.hypot(x[..., None] - A[:, 0] - t * D[:, 0], z[..., None] - A[:, 1] - t * D[:, 1])
        k = q.argmin(-1)[..., None]
        return np.take_along_axis(q, k, -1)[..., 0], np.take_along_axis(A[:, 2] + t * D[:, 2], k, -1)[..., 0]


class Beds:
    def __init__(self):
        g = self.g = json.load(open(os.path.join(OUT, 'ground.json'), encoding='utf-8'))
        rd = lambda k, f, t: np.fromfile(os.path.join(OUT, g[k][f]), t).reshape(g[k]['n'], -1).astype(float)
        self.near, self.mid = rd('near', 'file', '<f4'), rd('mid', 'file', '<f4')
        self.nwet, self.mwet = rd('near', 'wet', 'u1') / 255, rd('mid', 'wet', 'u1') / 255
        self.nh, self.mh, self.mc = g['near']['half'], g['mid']['half'], g['mid']['cell']
        # the gradient the ring's own vertices carry (central differences over a cell either side), so the shading has no seam
        self.grad = {}
        for k, a, c in (('near', self.near, g['near']['cell']), ('mid', self.mid, self.mc)):
            e = np.pad(a, 1, mode='edge')
            self.grad[k] = ((e[1:-1, 2:] - e[1:-1, :-2]) / (2 * c), (e[2:, 1:-1] - e[:-2, 1:-1]) / (2 * c))
        self.levels()

    def base(self, x, z, near):
        return bil(self.near, 4.0, self.nh, x, z) if near else bil(self.mid, self.mc, self.mh, x, z)

    def drawn(self, x, z):
        return np.where(np.maximum(abs(x), abs(z)) < self.nh, self.base(x, z, True), self.base(x, z, False))

    def levels(self):
        R = dense(dense(self.g['river']['pts'], 7.5), 7.5)     # (twice: a spline's points are not evenly spaced, and past 8 m _ribbon adds rows of its own)
        R = R[np.abs(R).max(1) < self.mh]
        T = np.gradient(R, axis=0)
        T /= np.hypot(*T.T)[:, None]
        low = np.min([self.drawn(R[:, 0] - T[:, 1] * o, R[:, 1] + T[:, 0] * o) for o in (-14, -10, -5, 0, 5, 10, 14)], axis=0)
        self.river = np.c_[R, np.minimum.accumulate(low - 0.5)]
        self.river_cut = float((low - 0.5 - self.river[:, 2]).max())
        # the leat: out of the river's water at the weir (a point 5 m from mid-stream, toward its first point)
        L = np.array(self.g['leat']['pts'], float)
        k = int(np.hypot(*(R - L[0, :2]).T).argmin())
        v = L[0, :2] - R[k]
        top = float(self.river[k, 2])
        L = np.r_[[[*(R[k] + v / np.hypot(*v) * 5.0), top]], L]
        L = np.c_[dense(L, 6.0), np.interp(arc(dense(L, 6.0)), arc(L), L[:, 2])]
        s = arc(L)
        out = np.abs(L[:, :2]).max(1) >= self.nh
        e = int(np.nonzero(~out)[0][0])                     # its first point in the near ring: from there its own level
        fall = 0.0008
        # raised by the least fall, fitted, and lowered again: the fit's flats then still run
        f = falling_fit(self.drawn(L[:e, 0], L[:e, 1]) - 0.35 + fall * s[:e], np.gradient(s)[:e]) - fall * s[:e]
        f = np.maximum(np.minimum(f, top - fall * s[:e]), L[e, 2] + 0.004 * (s[e] - s[:e]))   # (0.004: more than es_ground's _as_drawn gives back at the ring's edge)
        # the last 60 m outside fall evenly, so the drop taken back at the edge never turns the water uphill
        q = s[:e] > s[e] - 60
        f[q] = np.interp(s[:e][q], [s[e] - 60, s[e]], [np.interp(s[e] - 60, s[:e], f), L[e, 2]])
        self.leat = np.c_[L[:, :2], np.r_[f, L[e:, 2]]]
        self.lr, self.ll = Line(self.river), Line(self.leat)

    def height(self, x, z, near, lattice=None):
        """the ground with its beds at points of one ring; `lattice`: the 4 m lattice's own heights there (the leat's cut is made
        in the ground a 4 m cell shows, the river already in it)"""
        b = self.base(x, z, near)
        dr, lr = self.lr.near(x, z, 90.0)
        bank = lr + 0.2 + 0.25 * np.maximum(dr - 8.5, 0)
        h = np.where(dr < 28, b - np.maximum(b - bank, 0) * (1 - smoothstep(14, 28, dr)), b)
        h = np.where(dr < 8.5, lr - 1.3 + 1.5 * smoothstep(4.0, 8.5, dr), h)
        if lattice is not None:
            h = np.where(dr < 12, h, lattice)       # (point by point: two cells give the point they share one height)
        dl, ll = self.ll.near(x, z, 12.0)
        # the leat: 0.45 m of water, its banks a hand over it and rising to the ground within 6 m
        want = ll - 0.45 + 0.70 * smoothstep(0.7, 2.1, dl) + 0.05 * np.maximum(dl - 2.1, 0)
        cut = h + (want - h) * (1 - smoothstep(2.4, 6.0, dl))
        h = np.where(dl < 6, np.where(dr < 9, np.minimum(cut, h), cut), h)
        w = bil(self.nwet, 4.0, self.nh, x, z) if near else bil(self.mwet, self.mc, self.mh, x, z)
        w = np.maximum(w, np.maximum(1 - dr / 70.0, 1 - dl / 9.0) * (np.abs(h - b) > 1e-6))
        return h, np.clip(w, 0, 1), dr, dl

    def slopes(self, x, z, h, near, step):
        """the ring's own gradient there, and the bed's cut into it"""
        gx, gz = self.grad['near' if near else 'mid']
        c, hf = (4.0, self.nh) if near else (self.mc, self.mh)
        k = h - self.base(x, z, near)
        kz, kx = np.gradient(k, step)
        return bil(gx, c, hf, x, z) + kx, bil(gz, c, hf, x, z) + kz

    def bake(self):
        mh, mc, nh = self.mh, self.mc, self.nh
        P = np.r_[self.river[:, :2], self.leat[:, :2]]
        cells = set()
        for r in (0, 32, -32):
            for q in (0, 32, -32):
                ij = np.floor((P + [r, q] + mh) / mc).astype(int)
                cells |= {(int(i), int(j)) for i, j in ij if 0 <= i < 400 and 0 <= j < 400}
        mid, fine = [], {}
        a9 = np.arange(9) * FINE
        inside = lambda x0, z0, w: x0 >= -nh and z0 >= -nh and x0 + w <= nh and z0 + w <= nh
        for i, j in sorted(cells, key=lambda c: (c[1], c[0])):
            x0, z0 = -mh + i * mc, -mh + j * mc
            X, Z = np.meshgrid(x0 + a9, z0 + a9)
            for near in (True, False):
                if near and (abs(x0 + 16) > nh or abs(z0 + 16) > nh) or not near and inside(x0, z0, mc):
                    continue
                h, w, dr, dl = self.height(X, Z, near)
                # the lattice shows the river; the leat only its fine cells (their rims lie on ground the leat does not reach)
                hr = np.where(dl < 6, self._river_only(X, Z, near), h)
                touched = near or (np.abs(h - self.base(X, Z, near)) > 1e-6).any() or dl.min() < 9
                if not touched:
                    continue
                if not near:
                    mid.append((i, j, X, Z, hr, w))
                for b in range(8):
                    for a in range(8):
                        cx, cz = x0 + a * 4, z0 + b * 4
                        if inside(cx, cz, 4) != near:
                            continue
                        dm, rm = dl[b:b + 2, a:a + 2].min(), dr[b:b + 2, a:a + 2].min()
                        sub = 4 if dm < 9 else 2 if rm < 15 and not near else 0
                        if sub:
                            t = np.arange(sub + 1) * FINE / sub
                            FX, FZ = np.meshgrid(cx + t, cz + t)
                            lat = bil(hr[b:b + 2, a:a + 2], 4.0, 0.0, FX - cx, FZ - cz)
                            fh, fw, _, fd = self.height(FX, FZ, near, lat)
                            if sub == 4 and fd.min() >= 6:
                                if rm >= 15 or near:
                                    continue
                                sub = 2
                                FX, FZ, fh, fw = FX[::2, ::2], FZ[::2, ::2], fh[::2, ::2], fw[::2, ::2]
                            fine[(i * 8 + a, j * 8 + b)] = [near, sub, FX, FZ, fh, fw]
        self.rim(fine)
        order = sorted(fine, key=lambda k: (not fine[k][0], k[1], k[0]))
        v = {'h': [], 'gx': [], 'gz': [], 'w': [], 'at': []}

        def put(X, Z, h, w, near, step):
            gx, gz = self.slopes(X, Z, h, near, step)
            at = (np.round(X + mh).astype(np.int64) * 16384 + np.round(Z + mh).astype(np.int64)) * 2 + int(near)
            for k, a in (('h', h), ('gx', gx), ('gz', gz), ('w', w), ('at', at)):
                v[k].append(a.ravel())
        for i, j, X, Z, h, w in mid:
            put(X, Z, h, w, False, FINE)
        for k in order:
            near, sub, X, Z, h, w = fine[k]
            put(X, Z, h, w, near, FINE / sub)
        cat = {k: np.concatenate(a) for k, a in v.items()}
        # a point shared by several cells has one slope, the mean of theirs: no crease in the light along a cell's edge
        _, inv, cnt = np.unique(cat['at'], return_inverse=True, return_counts=True)
        for k in ('gx', 'gz'):
            cat[k] = (np.bincount(inv, cat[k]) / cnt)[inv]
        # and one height, among the cells drawn there (the 9 x 9 of a mid cell is not drawn where fine cells are)
        d = np.arange(len(inv)) >= len(mid) * 81
        lo, hi = np.full(len(cnt), np.inf), np.full(len(cnt), -np.inf)
        np.minimum.at(lo, inv[d], cat['h'][d])
        np.maximum.at(hi, inv[d], cat['h'][d])
        self.gape = float((hi - lo)[np.isfinite(lo)].max())
        ij = np.array([(i, j) for i, j, *_ in mid], '<i4')
        ijs = np.array([(k[0], k[1], fine[k][1]) for k in order], '<i4')
        blob = b''.join([ij.tobytes(), ijs.tobytes(), cat['h'].astype('<f4').tobytes(), cat['gx'].astype('<f4').tobytes(),
                         cat['gz'].astype('<f4').tobytes(), np.round(cat['w'] * 255).astype('u1').tobytes()])
        pts = lambda L: [[round(float(c), 2) for c in p] for p in L]
        meta = {'format': 'krator-esper-channels', 'version': 1, 'from': 'settlements/esper/tools/bake_water.py', 'file': 'channels.bin',
                'mid': len(ij), 'fine': len(ijs), 'near': int(sum(fine[k][0] for k in order)), 'verts': int(len(cat['h'])),
                'river': {'w': RIVER_W, 'pts': pts(self.river)}, 'leat': {'w': LEAT_W, 'pts': pts(self.leat)}}
        self.fine, self.midc = fine, {(i, j): h for i, j, X, Z, h, w in mid}
        return meta, blob

    def _river_only(self, x, z, near):
        keep, self.ll = self.ll, Line(np.array([[1e7, 1e7, 0], [1e7, 1e7 + 1, 0]], float))
        h = self.height(x, z, near)[0]
        self.ll = keep
        return h

    def rim(self, fine):
        """each fine cell's edge laid on its neighbour's where that is coarser (none: the 4 m line; 2 m: every other point)"""
        for (i, j), (near, sub, X, Z, h, w) in fine.items():
            for di, dj, sl in ((-1, 0, np.s_[:, 0]), (1, 0, np.s_[:, -1]), (0, -1, np.s_[0, :]), (0, 1, np.s_[-1, :])):
                o = fine.get((i + di, j + dj))
                n = o[1] if o and o[0] == near else 1
                if n < sub and not (o and o[0] != near):
                    e, t = h[sl].copy(), np.linspace(0, 1, sub + 1)
                    h[sl] = np.interp(t, t[::sub // n], e[::sub // n])


def checks(B, meta):
    """the rules the owner's complaint comes down to, on the ground as baked"""
    bad = []
    print('fine cells part by %.4f m at most at the points they share' % B.gape)
    if B.gape > 0.002:
        bad.append('fine cells gape by %.3f m' % B.gape)

    def at(x, z):
        i, j = int((x + B.mh) // 4), int((z + B.mh) // 4)
        f = B.fine.get((i, j))
        if f:
            return float(bil(f[4], 4.0 / f[1], 0.0, np.array(x - f[2][0, 0]), np.array(z - f[3][0, 0])))
        m = B.midc.get((i // 8, j // 8)) if max(abs(x), abs(z)) >= B.nh else None
        if m is not None:
            return float(bil(m, 4.0, 0.0, np.array(x + B.mh - i // 8 * 32), np.array(z + B.mh - j // 8 * 32)))
        return float(B.drawn(np.array(x), np.array(z)))
    for name, L, half, bank in (('river', B.river, 5.0, 11.0), ('leat', B.leat, 0.5, 2.9)):
        if (np.diff(L[:, 2]) > 1e-6).any():
            bad.append('the %s rises somewhere' % name)
        T = np.gradient(L[:, :2], axis=0)
        T /= np.hypot(*T.T)[:, None]
        dep, free = [], []
        for (x, z, y), (tx, tz) in zip(L[2:-2], T[2:-2]):
            dep.append(y - max(at(x - tz * o, z + tx * o) for o in (-half, 0, half)))
            if name == 'river' or np.hypot(*(B.river[:, :2] - [x, z]).T).min() > 13:
                free.append(min(at(x - tz * o, z + tx * o) for o in (-bank, bank)) - y)
        dep, free = np.array(dep), np.array(free)
        print('%s: %d points, %.1f -> %.1f m; depth %.2f..%.2f m; banks over the water %.2f..%.2f m (median %.2f)'
              % (name, len(L), L[0, 2], L[-1, 2], dep.min(), dep.max(), free.min(), free.max(), np.median(free)))
        if dep.min() < 0.15:
            bad.append('the %s lies on or under its bed at %d points' % (name, (dep < 0.15).sum()))
        if free.min() < 0.0:
            bad.append('the %s stands over its bank at %d points' % (name, (free < 0).sum()))
    return bad


def main(argv):
    B = Beds()
    meta, blob = B.bake()
    print('%d mid cells, %d fine cells (%d in the near ring), %d vertices, %.1f MB; the river cut %.2f m at most'
          % (meta['mid'], meta['fine'], meta['near'], meta['verts'], len(blob) / 1e6, B.river_cut))
    bad = checks(B, meta)
    for b in bad:
        print('FAIL ' + b)
    files = {'channels.json': (json.dumps(meta, separators=(',', ':')) + '\n').encode('utf-8'), 'channels.bin': blob}
    if '--check' in argv:
        stale = [k for k, v in files.items() if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        return 1 if stale or bad else 0
    for k, v in files.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
