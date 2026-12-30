#!/usr/bin/env python3
"""open_below.py: from a high place, every line of sight that goes DOWN and meets nothing that is drawn.

    python3 open_below.py <dump dir> <zone[,zone…]> "x y z" ["x y z" …] [--least=3] [--down=0.10] [--size=240] [--most=8]

The looking test calls every line that leaves the house "open sky", and from a roof there are thousands of honest ones. A hole in the roofs below stands among them and
nobody reads so far: here two pieces of flat roof and two gables were missing beside the great front, and a picture taken from the crown showed it, not the test.
Whoever looks below the horizon must meet something: the roof, the court, the hill, the plain. The places are WORLD metres; the dump is dump_tris.gd's, with every zone that is
drawn from there (the land's too). A line within `down` (its sine) of the horizon is left out. Each hole is said with the places where its middle line passes the heights 0 and -40 and
that of the eye less ten, and with what it goes through from behind (a face is not drawn from its back: a wall or a roof that was laid with one skin only is a hole from there).
"""
import math
import sys
import numpy as np
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import peep

NEAR = 0.05


def raster(R, eye, C, th, asp, W, H):
    """the nearest face that is drawn behind each pixel: one over its depth, which row of R; and the same for the faces that turn their backs
    (a z-buffer: only the pixels a face can cover are asked)"""
    best, who = np.zeros((2, W * H)), -np.ones((2, W * H), dtype=int)
    sx, sy = W / (2 * th * asp), H / (2 * th)

    def lay(ri, T, both):
        z = T[:, :, 2]
        x = T[:, :, 0] / z * sx + W / 2 - 0.5
        y = -T[:, :, 1] / z * sy + H / 2 - 0.5
        x0, x1 = np.maximum(np.ceil(x.min(1) - 1e-9), 0).astype(int), np.minimum(np.floor(x.max(1) + 1e-9), W - 1).astype(int)
        y0, y1 = np.maximum(np.ceil(y.min(1) - 1e-9), 0).astype(int), np.minimum(np.floor(y.max(1) + 1e-9), H - 1).astype(int)
        w, h = x1 - x0 + 1, y1 - y0 + 1
        A = (x[:, 1] - x[:, 0]) * (y[:, 2] - y[:, 0]) - (x[:, 2] - x[:, 0]) * (y[:, 1] - y[:, 0])
        k = np.nonzero((w > 0) & (h > 0) & (np.abs(A) > 1e-12))[0]
        n = w[k] * h[k]
        cut = np.searchsorted(np.cumsum(n), np.arange(1, int(n.sum() / 3e6) + 2) * 3e6) if len(n) else []
        a = 0
        for b in list(cut):
            b = min(max(int(b), a + 1), len(k))
            q, m = k[a:b], n[a:b]
            a = b
            if not len(q):
                break
            i = np.repeat(np.arange(len(q)), m)
            c = np.arange(m.sum()) - np.repeat(np.cumsum(m) - m, m)
            t = q[i]
            px, py = x0[t] + c % w[t], y0[t] + c // w[t]
            X, Y, a2 = x[t], y[t], A[t]
            b1 = ((px - X[:, 0]) * (Y[:, 2] - Y[:, 0]) - (X[:, 2] - X[:, 0]) * (py - Y[:, 0])) / a2
            b2 = ((X[:, 1] - X[:, 0]) * (py - Y[:, 0]) - (px - X[:, 0]) * (Y[:, 1] - Y[:, 0])) / a2
            b0 = 1 - b1 - b2
            g = (b0 > -1e-6) & (b1 > -1e-6) & (b2 > -1e-6)
            if not g.any():
                continue
            t, i = t[g], (py * W + px)[g]
            iz = b0[g] / z[t, 0] + b1[g] / z[t, 1] + b2[g] / z[t, 2]
            bk = np.zeros(len(t), dtype=bool) if both else A[t] < 0          # (clockwise on the picture, whose y runs down, is a front)
            for j, q in ((0, ~bk), (1, bk)):
                o = np.nonzero(q)[0]
                o = o[np.argsort(iz[o], kind='stable')]
                o = o[iz[o] > best[j, i[o]]]
                best[j, i[o]], who[j, i[o]] = iz[o], ri

    for ri, (row, zone, v, ix, places) in enumerate(R):
        both = peep.kind(row) == 1
        lo, hi = v.min(0), v.max(0)
        box = np.array([[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])])
        for M3, o in places:
            q = ((box @ M3 + o) - eye) @ C.T
            if (q[:, 2] <= NEAR).all() or any((s * q[:, a] > b * q[:, 2]).all() for a, b in ((0, th * asp), (1, th)) for s in (1, -1)):
                continue
            T = (((v @ M3 + o) - eye) @ C.T).astype(np.float64)[ix]
            z = T[:, :, 2]
            T = T[(z > NEAR).any(1)]
            z = T[:, :, 2]
            whole = (z > NEAR).all(1)
            if whole.any():
                lay(ri, T[whole], both)
            P = T[~whole]                                                      # (what goes past one's shoulder is cut at the near plane, into one piece or two)
            if len(P):
                out = []
                for t in P:
                    f = [p for p in range(3) if t[p, 2] > NEAR]
                    c = lambda a, b: t[a] + (t[b] - t[a]) * ((NEAR * 1.0001 - t[a, 2]) / (t[b, 2] - t[a, 2]))
                    if len(f) == 1:
                        a = f[0]
                        out.append([t[a], c(a, (a + 1) % 3), c(a, (a + 2) % 3)])
                    else:
                        b = 3 - sum(f)
                        p1, p2 = (b + 1) % 3, (b + 2) % 3
                        out += [[t[p1], t[p2], c(p2, b)], [t[p1], c(p2, b), c(p1, b)]]
                lay(ri, np.array(out), both)
    return best, who


def axes(az, el):
    a, l = math.radians(az), math.radians(el)
    f = np.array([math.sin(a) * math.cos(l), math.sin(l), -math.cos(a) * math.cos(l)])      # (0 is north, 90 east)
    r = np.cross(f, [0, 1.0, 0])
    r /= np.linalg.norm(r)
    return np.stack([r, np.cross(r, f), f])


def spots(g):
    """the connected patches of a mask"""
    H, W = g.shape
    seen, out = np.zeros_like(g), []
    for y, x in zip(*np.nonzero(g)):
        if seen[y, x]:
            continue
        st, c = [(y, x)], []
        seen[y, x] = True
        while st:
            a, b = st.pop()
            c.append((a, b))
            for p in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                if 0 <= p[0] < H and 0 <= p[1] < W and g[p] and not seen[p]:
                    seen[p] = True
                    st.append(p)
        out.append(c)
    return sorted(out, key=lambda c: -len(c))


def main():
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    o = dict(x[2:].split('=') for x in sys.argv[1:] if x.startswith('--'))
    d, zones, eyes = a[0], a[1].split(','), a[2:]
    least, down, N, most = int(o.get('least', 3)), float(o.get('down', .10)), int(o.get('size', 240)), int(o.get('most', 8))
    fr = peep.frames(d)
    fr['world'] = (np.eye(3), np.zeros(3))
    R = [(s, z, v, ix, pl) for z in zones for s, v, ix, pl in peep.surfaces(d, z, 'world', fr, False, True)]
    print('%d pieces of %d zones' % (len(R), len(zones)), flush=True)
    bad = 0
    for e in eyes:
        eye = np.array([float(x) for x in e.replace(',', ' ').split()])
        holes = []
        for el, azs in ((-24, range(0, 360, 45)), (-62, range(0, 360, 60))):
            for az in azs:
                C = axes(az, el)
                th = math.tan(math.radians(25))
                best, who = raster(R, eye, C, th, 1.0, N, N)
                X, Y = np.meshgrid(((np.arange(N) + .5) / N * 2 - 1) * th, (1 - (np.arange(N) + .5) / N * 2) * th)
                D = np.stack([X.ravel(), Y.ravel(), np.ones(N * N)], 1) @ C
                D /= np.linalg.norm(D, axis=1)[:, None]
                g = ((who[0] < 0) & (D[:, 1] < -down)).reshape(N, N)
                for c in spots(g):
                    if len(c) >= least:
                        i = [y * N + x for y, x in c]
                        m = D[i].mean(0)
                        by = {}
                        for j in i:
                            if who[1, j] >= 0:
                                r = R[who[1, j]]
                                q = by.setdefault((r[0]['key'] or r[0]['name'][:24]) + '@' + r[1], [0, np.zeros(3)])
                                q[0] += 1
                                q[1] += eye + D[j] / (best[1, j] * float(D[j] @ C[2]))
                        holes.append((len(c), m / np.linalg.norm(m), sorted(((n, k, P / n) for k, (n, P) in by.items()), key=lambda q: -q[0])[:2]))
        # (one hole may stand in two pictures)
        keep = []
        for n, m, by in sorted(holes, key=lambda q: -q[0]):
            if all(float(m @ k[1]) < math.cos(math.radians(2.0)) for k in keep):
                keep.append((n, m, by))
        print('== from %s: %d holes' % (e, len(keep)), flush=True)
        for n, m, by in keep[:most]:
            at = lambda y: '(%.1f, %.1f)' % tuple((eye + m * ((y - eye[1]) / m[1]))[[0, 2]])
            print('   %5d  passes x, z %s at y %.0f, %s at y 0, %s at y -40%s' % (n, at(eye[1] - 10), eye[1] - 10, at(0.0) if eye[1] > 0 else '-', at(-40.0),
                  ''.join('; back of %s (%.1f, %.1f, %.1f)' % (k, *P) for _, k, P in by)))
        bad += len(keep)
    print('%d holes' % bad)
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
