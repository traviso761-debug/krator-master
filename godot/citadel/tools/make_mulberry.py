"""THE TREE ON THE STAIR (2026-12-28; cd_mulberry.gd): an old mulberry, dead since a roof was put over it, that holds up a landing and a bridge. A trunk and its boughs are solids that
grow into one another (make_glyptodont.py: the same net, the same thinning); every face knows on which bough it lies, so that bark and grain run along it. Of what is thinner than a wrist
only the lines are written down. And what it has been given back: its leaves, painted on the ceiling (crown), and their shadow, burnt into the panes (panes).

    python3 make_mulberry.py [tree crown panes]      (a minute and a half)

Writes ../data/art/mulberry.bin (the solid), ../data/mulberry.json (the thin wood, where lamps hang, what rests on it), ../data/art/pi_crown.jpg, ../data/art/gl_leaf0-2.jpg.
Axes of the tree: its foot in the origin, y up; the bridge lies over it from west to east (x), the well is to the south (z). Metres."""
import json, math, os, struct, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import make_glyptodont as G
from make_glyptodont import A, ln, step, both, less, egg, block, rod, noise

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(HERE, '..', 'data', 'art')
TAU = math.tau
REST = 8.42                          # the lower side of the beams under the bridge
ROOF = 12.0
AT = (13.0, 17.9)                    # where in the room it stands (cd_mulberry.gd TREE)
THIN = .085                          # what is thinner is drawn as a line

# each bough: its points, and how thick it is at each
WOOD = {
    'trunk': ([(.04, -.35, .02), (.05, .5, .03), (-.05, 1.3, -.04), (.03, 2.1, .03), (0, 3.0, 0)], [.60, .49, .45, .50, .47]),
    'west': ([(-.04, 2.5, .02), (-.45, 3.5, .12), (-.98, 4.7, .05), (-1.38, 5.9, -.25), (-1.60, 7.0, -.40)], [.36, .31, .26, .23, .20]),
    'west1': ([(-1.50, 6.6, -.34), (-1.80, 7.6, .02), (-1.90, 8.46, .28)], [.17, .14, .14]),
    'west2': ([(-1.44, 6.3, -.32), (-1.62, 7.3, -1.10), (-1.70, 8.46, -1.90)], [.16, .13, .13]),
    'east': ([(.06, 2.5, 0), (.78, 3.5, .14), (1.62, 4.5, .10), (2.50, 5.6, -.10), (3.20, 6.7, -.25)], [.37, .32, .27, .23, .19]),
    'east1': ([(2.58, 5.72, -.12), (3.42, 7.0, .20), (4.20, 8.46, .30)], [.17, .14, .13]),
    'east2': ([(3.02, 6.4, -.20), (3.52, 7.4, -.62), (4.00, 8.46, -.85)], [.16, .13, .13]),
    'east3': ([(1.74, 4.65, .08), (1.58, 5.9, .36), (1.56, 7.2, .38), (1.60, 8.46, .30)], [.18, .15, .13, .13]),
    'north': ([(0, 2.7, -.05), (.10, 3.9, -.50), (.46, 5.2, -.75), (1.10, 6.5, -.80), (1.70, 7.6, -.85), (1.90, 8.46, -.85)], [.30, .26, .21, .17, .14, .14]),
    'north1': ([(.42, 5.05, -.74), (.10, 6.4, -.62), (-.20, 7.5, -.50), (-.20, 8.46, -.50)], [.16, .14, .13, .13]),
    'well': ([(-.08, 2.6, .10), (-.75, 3.6, 1.0), (-1.62, 4.55, 1.9), (-2.62, 5.7, 2.6), (-3.40, 7.0, 3.1), (-3.74, 8.6, 3.3), (-3.62, 10.4, 3.42), (-3.92, 12.04, 3.5)], [.30, .25, .21, .17, .14, .11, .085, .06]),
    'well1': ([(-2.30, 5.35, 2.42), (-3.60, 5.95, 2.5), (-4.85, 6.2, 2.3), (-6.0, 6.95, 2.2)], [.115, .085, .06, .035]),
    'well2': ([(-2.86, 6.05, 2.75), (-2.66, 6.7, 3.9), (-2.95, 7.5, 5.0)], [.095, .065, .035]),
    'well3': ([(-3.50, 7.4, 3.14), (-4.62, 8.2, 3.25), (-5.6, 9.3, 3.3), (-6.35, 10.6, 3.15)], [.085, .06, .045, .028]),
    'well4': ([(-3.70, 9.0, 3.33), (-2.9, 9.9, 4.1), (-2.45, 11.0, 4.8)], [.065, .045, .028]),
    'sun': ([(.12, 2.6, .12), (.92, 3.7, 1.1), (1.72, 4.7, 1.9), (2.42, 5.9, 2.5), (2.92, 7.2, 2.9), (3.32, 8.8, 3.0), (3.42, 10.5, 2.92), (3.66, 12.04, 2.9)], [.28, .24, .20, .16, .13, .10, .08, .055]),
    'sun1': ([(2.02, 5.2, 2.2), (2.34, 5.95, 3.4), (2.30, 6.9, 4.5)], [.095, .065, .035]),
    'sun2': ([(2.78, 6.8, 2.8), (3.9, 7.5, 2.95), (4.75, 8.5, 2.75)], [.085, .055, .03]),
    'sun3': ([(3.36, 9.3, 3.0), (2.4, 10.3, 3.6), (1.75, 11.2, 4.3)], [.06, .042, .028]),
    'low': ([(-.50, 3.55, .10), (-1.55, 4.2, .62), (-2.75, 4.5, 1.02), (-3.95, 5.25, 1.2), (-5.0, 6.35, 1.25)], [.14, .105, .08, .055, .032]),
    'stub': ([(-.15, 1.85, .30), (-.40, 2.35, .82), (-.46, 2.62, .96)], [.18, .155, .135]),
}
ROOTS = [(.25, 1.85, .20), (1.05, 1.45, .17), (1.75, 1.95, .19), (2.55, 1.35, .15), (3.35, 1.75, .20), (4.15, 1.55, .16), (4.75, 1.25, .15), (5.55, 1.65, .18)]


def curve(pts, rs, gap, seed, knee):
    """a line through the points as wood grows: it goes on a little too far, and then thinks better of it"""
    P, R = np.array(pts, float), np.array(rs, float)
    Q = np.concatenate([[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]])
    out, rad = [], []
    for i in range(len(P) - 1):
        a, b, c, d = Q[i:i + 4]
        n = max(2, int(math.ceil(ln((c - b)[None])[0] / gap)))
        for j in range(n):
            t = j / n
            out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
            rad.append(R[i] + (R[i + 1] - R[i]) * t)
    out.append(P[-1])
    rad.append(R[-1])
    out, rad = np.array(out), np.array(rad)
    g = np.random.default_rng(seed)
    w = g.normal(0, 1, out.shape) * (rad[:, None] * knee + .008)
    w[[0, -1]] = 0
    w[1:-1] = w[1:-1] * .6 + (w[:-2] + w[2:]) * .2
    return out + w, rad


def grown():
    """all of it: [name, points, radii]"""
    L = []
    for i, (nm, (p, r)) in enumerate(WOOD.items()):
        q, s = curve(p, r, .34 if nm != 'trunk' else .5, 40 + i, .16 if nm != 'trunk' else .05)
        L.append([nm, q, s])
    for i, (a, far, r) in enumerate(ROOTS):
        c, s = math.cos(a), math.sin(a)
        p = [(c * .10, .85, s * .10), (c * .42, .40, s * .42), (c * .75, .13, s * .75)]
        n = 4
        for j in range(1, n + 1):
            t = j / n
            b = a + .22 * math.sin(3.1 * t + i * 2.0)
            d = .75 + (far - .75) * t
            # plunge cleanly below the flagstones before terminating so no root ends in a sawn disc above the floor
            p.append((math.cos(b) * d, (.085 - .31 * t * t) + .022 * math.sin(4.5 * t + i) * (1.0 - t), math.sin(b) * d))
        q, s = curve(p, [r * 1.1, r * 1.0, r * .82] + [r * (.76 - .36 * j / n) for j in range(1, n + 1)], .26, 90 + i, .09)
        L.append(['root%d' % i, q, s])
    return L


class Tree:
    def __init__(self, L):
        self.L = L
        self.fr = []
        for nm, q, r in L:                                   # a frame carried along each of them, and how far along one is
            d = np.diff(q, axis=0)
            l = ln(d)
            d = d / l[:, None]
            n = np.cross(d[0], A(.3, .1, .95))
            n = n / ln(n)
            N = []
            for e in d:
                n = n - e * (n @ e)
                n = n / ln(n)
                N.append(n.copy())
            N = np.array(N)
            self.fr.append((d, N, np.cross(d, N), np.concatenate([[0], np.cumsum(l)])))

    def bough(self, i, p, which=False):
        nm, q, r = self.L[i]
        best, at = None, None
        for j in range(len(q) - 1):
            d = rod(p, q[j], q[j + 1], r[j], r[j + 1])
            if best is None:
                best, at = d, np.zeros(len(p), int)
            else:
                m = d < best
                best, at = np.where(m, d, best), np.where(m, j, at)
        return (best, at) if which else best

    def along(self, i, j, p):
        """round it and along it, in metres"""
        nm, q, r = self.L[i]
        d, N, B, S = self.fr[i]
        w = p - q[j]
        t = (w * d[j]).sum(1)
        a = np.arctan2((w * B[j]).sum(1), (w * N[j]).sum(1))
        f = np.clip(t / (S[j + 1] - S[j]), 0, 1)
        return a, S[j] + t, r[j] + (r[j + 1] - r[j]) * f

    def solid(self, p, some=None, what=False):
        d = None
        for i, (nm, q, r) in enumerate(self.L):
            if some is not None and i not in some:
                continue
            lo, hi = q.min(0) - r.max() - .5, q.max(0) + r.max() + .5
            if ((p.max(0) < lo) | (p.min(0) > hi)).any():
                continue
            e = self.bough(i, p)
            if nm == 'trunk':                                 # wrung: deep long hollows that go round it as they rise
                a = np.arctan2(p[:, 2], p[:, 0])
                y = p[:, 1]
                e = e + (.050 * np.sin(3 * a + .9 * y + .6) + .034 * np.sin(5 * a + 1.5 * y + 2.0) + .017 * np.sin(9 * a + 1.9 * y)) * step(-.3, .3, y) * (1 - step(2.7, 3.2, y))
            elif r[0] > .15:
                a = np.arctan2(p[:, 2] - np.interp(p[:, 1], *self.order(i, 2)), p[:, 0] - np.interp(p[:, 1], *self.order(i, 0)))
                e = e + r.min() * (.13 * np.sin(3 * a + 1.4 * p[:, 1] + i) + .08 * np.sin(5 * a - 1.1 * p[:, 1] + 2 * i))
            d = e if d is None else both(d, e, .30 if nm in ('west', 'east', 'north', 'well', 'sun') else (.16 if nm.startswith('root') else max(.06, .8 * r[0])))
        if d is None:
            return np.full(len(p), 9.0)
        # burrs, where it has been pruned; the hollow in its foot, towards whoever comes in
        for c, s in (((-.42, 1.05, -.18), .17), ((.40, 1.72, .22), .15), ((.12, 2.32, .46), .13), ((-1.12, 5.0, .20), .15), ((1.98, 5.05, .02), .15), ((.44, .62, -.36), .19)):
            d = both(d, ln(p - A(*c)) - s, .14)
        h = p.copy()
        h[:, 0] += .10 * np.sin(h[:, 1] * 3.0)
        d = less(d, egg(h, A(-.44, 1.02, .30), A(.30, .50, .27)), .07)
        n = noise(p, 3.1, 4) * .020 + noise(p, 7.7, 9) * .009
        return d + n

    def order(self, i, k):
        q = self.L[i][1]
        o = np.argsort(q[:, 1])
        return q[o, 1], q[o, k]


def tree():
    L = grown()
    T = Tree(L)
    thick, thin = [], []
    for nm, q, r in L:
        big = r >= THIN * .98
        if big.all() or nm.startswith('root'):
            thick.append([nm, q, r])
            continue
        n = int(np.argmin(big)) if big.any() else 0
        if n >= 1:
            thick.append([nm, q[:n + 1], r[:n + 1]])
        thin.append([nm, q[max(0, n - 1):], r[max(0, n - 1):]])
    B = Tree(thick)
    V, N, U, O, I = [], [], [], [], []
    base = 0
    for lo, hi, h, want, keep in ((A(-2.75, -.06, -2.4), A(2.75, 3.32, 2.75), .026, 30000, lambda c: (c[:, 1] < 3.27) & (c[:, 1] > -.045)), (A(-4.15, 3.05, -2.25), A(4.6, 9.3, 3.85), .034, 26000, lambda c: (c[:, 1] > 3.13) & (c[:, 1] < 8.45 + 9 * (c[:, 2] > 1.2)))):
        f = lambda p: np.maximum(B.solid(p), -.05 - p[:, 1])
        v, q = G.nets(f, lo, hi, h)
        d1, d2 = ln(v[q[:, 0]] - v[q[:, 2]]), ln(v[q[:, 1]] - v[q[:, 3]])
        t = np.where((d1 < d2)[:, None, None], q[:, [0, 1, 2, 0, 2, 3]].reshape(-1, 2, 3), q[:, [0, 1, 3, 1, 2, 3]].reshape(-1, 2, 3)).reshape(-1, 3)
        g = G.grad(f, v, .004)
        v = v - np.clip(f(v)[:, None] / np.maximum((g * g).sum(1), .2)[:, None], -h * .5, h * .5) * g
        g = G.grad(f, v, .006)
        n = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
        flip = (n * g[t].mean(1)).sum(1) > 0
        t[flip] = t[flip][:, [0, 2, 1]]
        t = t[keep(v[t].mean(1))]
        used, back = np.unique(t, return_inverse=True)
        v, t = v[used], back.reshape(-1, 3)
        full = len(t)
        v, t = G.thin(v, t, want)
        g = G.grad(f, v, .012)
        n = g / np.maximum(ln(g), 1e-9)[:, None]
        open_ = sum(np.clip(f(v + n * s) / s, 0, 1) for s in (.03, .08, .18)) / 3
        # which bough each face lies on, and its corners laid out on that
        c = v[t].mean(1)
        best, who, seg = np.full(len(c), 1e9), np.zeros(len(c), int), np.zeros(len(c), int)
        for i in range(len(B.L)):
            e, j = B.bough(i, c, True)
            m = e < best
            best, who, seg = np.where(m, e, best), np.where(m, i, who), np.where(m, j, seg)
        uv = np.zeros((len(t), 3, 2))
        for i in range(len(B.L)):
            m = np.nonzero(who == i)[0]
            if not len(m):
                continue
            a0, s0, r0 = B.along(i, seg[m], c[m])
            for k in range(3):
                a, s, _ = B.along(i, seg[m], v[t[m, k]])
                a = a0 + (a - a0 + math.pi) % TAU - math.pi
                R = B.L[i][2].mean()
                uv[m, k, 0] = a * R * (round(TAU * R / .5) * .5 / (TAU * R) if TAU * R > .5 else 1.0) + i * .371
                uv[m, k, 1] = s + i * 1.7
        key = np.concatenate([t.reshape(-1, 1), np.round(uv.reshape(-1, 2) * 250)], 1).astype(np.int64)      # (a corner is doubled where the bark of two boughs meets)
        u, first, back = np.unique(key, axis=0, return_index=True, return_inverse=True)
        o = t.reshape(-1)[first]
        V.append(v[o])
        N.append(n[o])
        U.append(uv.reshape(-1, 2)[first])
        O.append(np.stack([open_[o], .5 + .5 * np.clip(noise(v[o] * A(1, .45, 1), 1.9, 17) + .45 * noise(v[o], 5.3, 21) + .55 * (1 - step(1.2, 2.2, v[o][:, 1])), -1, 1)], 1))
        I.append(back.reshape(-1, 3) + base)
        base += len(o)
        print(full, '->', len(t), 'faces,', len(o), 'points', v.min(0).round(2), v.max(0).round(2), flush=True)
    V, N, U, O, I = (np.concatenate(q) for q in (V, N, U, O, I))
    with open(os.path.join(ART, 'mulberry.bin'), 'wb') as f:
        f.write(b'KTRE' + struct.pack('<II', len(V), len(I)))
        for q in (V, N, U, O):
            f.write(q.astype('<f4').tobytes())
        f.write(I.astype('<i4').tobytes())
    print('mulberry.bin', os.path.getsize(os.path.join(ART, 'mulberry.bin')) // 1024, 'KB')
    # twigs: out of whatever is thin and free, a few times over
    g = np.random.default_rng(417)
    lines, hang = [], []
    for nm, q, r in thin:
        lines.append([q, r])
    for nm, q, r in list(thin) + [w for w in thick if w[0] in ('well', 'sun')]:
        S = np.concatenate([[0], np.cumsum(ln(np.diff(q, axis=0)))])
        s = S[-1] * (.10 if nm not in ('well', 'sun') else .62)
        side = g.uniform(0, TAU)
        while s < S[-1]:
            if q[0][1] > 4:
                p = np.array([np.interp(s, S, q[:, k]) for k in range(3)])
                j = min(len(q) - 2, int(np.searchsorted(S, s)) - 1)
                d = q[j + 1] - q[j]
                d = d / ln(d)
                n = np.cross(d, A(0, 1, 0) if abs(d[1]) < .9 else A(1, 0, 0))
                n = n / ln(n)
                side += 2.4 + g.normal(0, .3)
                o = n * math.cos(side) + np.cross(d, n) * math.sin(side)
                R = min(float(np.interp(s, S, r)) * .62, .026)
                twig(lines, g, p, d * .55 + o * .85 + A(0, .12, 0), R, g.uniform(.65, 1.35) * (1.15 - .5 * s / S[-1]), 0)
            s += g.uniform(.30, .62)
    ok = lambda p: -9.3 < p[0] < 5.5 and -.85 < p[2] < 6.2 and not (p[1] > 6.0 and p[2] < .85)
    lines = [[q, r] for q, r in lines if all(ok(p) and p[1] < ROOF + .06 for p in q)]
    tips = []
    for q, r in lines:
        for k in range(1, len(q)):
            if r[k] < .034 and 5.0 < q[k][1] < 11.2 and q[k][2] > 1.0:
                tips.append(q[k])
    tips = np.array(tips)
    g.shuffle(tips)
    for p in tips:                                         # the lamps: not two too near one another, none over anybody's head
        L_ = float(g.choice([.35, .5, .7, 1.0, 1.4, 1.9, 2.6], p=[.10, .16, .20, .20, .16, .12, .06]))
        e = p - A(0, L_ + .42, 0)
        if e[1] < 3.2 or (e[2] > 5.0 and e[1] < 5.6) or (e[0] > 4.7):
            continue
        if any(math.hypot(e[0] - b[0], e[2] - b[2]) < .42 and abs(e[1] - b[1]) < .75 for b in ([h[0], h[1] - h[3] - .42, h[2]] for h in hang)):
            continue
        hang.append([round(float(p[0]), 3), round(float(p[1]), 3), round(float(p[2]), 3), round(L_, 2)])
        if len(hang) == 72:
            break
    hold = [[round(float(w), 3) for w in q[-1]] + [round(float(r[-1]), 3)] for nm, q, r in L if abs(q[-1][1] - 8.46) < .01]
    J = {'thin': [[[round(float(w), 3) for w in p] + [round(float(s), 4)] for p, s in zip(q, r)] for q, r in lines], 'hang': hang, 'hold': hold}
    json.dump(J, open(os.path.join(HERE, '..', 'data', 'mulberry.json'), 'w', encoding='utf-8', newline='\n'), separators=(',', ':'))
    print(len(lines), 'thin lines,', len(hang), 'lamps, rests on', len(hold))


def twig(lines, g, p, d, r, l, deep):
    d = d / ln(d)
    n = 4
    q, s = [p], [r]
    for j in range(n):
        d = d + g.normal(0, .20, 3) + A(0, .05, 0)
        d = d / ln(d)
        q.append(q[-1] + d * l / n)
        s.append(r * (1 - .74 * (j + 1) / n))
        if deep < 2 and j in (1, 2) and g.random() < .72:
            o = np.cross(d, g.normal(0, 1, 3))
            twig(lines, g, q[-1], d * .7 + o / ln(o) * .8, s[-1] * .75, l * g.uniform(.4, .62), deep + 1)
    lines.append([np.array(q), np.array(s)])


# ------------------------------------------------------------------ leaves
def sheet(size, tone, g, lobed, flat=False):
    """one leaf, its stalk at the left, its tip to the right: RGBA, `size` points long"""
    S = 4
    n = size * S
    y, x = np.mgrid[0:n, 0:n].astype(np.float32) / n
    x = (x - .06) / .90
    y = (y - .5) * 2
    t = np.clip(x, 0, 1)
    w = .70 * np.sin(math.pi * t ** .62) ** .85 * (1 - .28 * t)                         # half its breadth: broad near the stalk, with a drawn-out tip
    if lobed:
        w = w * (1 - .42 * np.exp(-((t - .52 - .02 * np.sign(y)) / .055) ** 2))
    saw = .035 * np.abs(((t * 15) % 1) - .5) * 2
    inside = (np.abs(y) < w - saw) & (x > 0) & (x < 1)
    heart = (x < .10) & (np.abs(y) < .16 * (1 - x / .10))                                 # the notch at the stalk
    inside &= ~heart
    v = np.abs(y) / np.maximum(w, 1e-3)
    rib = np.exp(-(y / .020) ** 2)
    for k in range(5):
        a = .10 + .15 * k
        rib = np.maximum(rib, .75 * np.exp(-((x - a - .46 * np.abs(y)) / .014) ** 2) * (np.abs(y) < w))
    k1 = 1 + .20 * np.sign(y) * (1 - v) + .10 * np.sin((x - .46 * np.abs(y)) * 42) * (1 - rib)      # each field between the ribs bulges a little; one half lies in its own shade
    c = np.array(tone, np.float32)[None, None] * (k1 * (.80 + .30 * (1 - v)))[..., None]
    if flat:
        c = np.array(tone, np.float32)[None, None] * np.ones((n, n, 1), np.float32)
    else:
        c = c + rib[..., None] * np.array([46, 52, 26], np.float32)
        c = c * (1 - .42 * (v > .90) * inside)[..., None]                                 # a fine dark line where the brush went round it
    a = inside.astype(np.float32) * 255
    im = Image.fromarray(np.concatenate([np.clip(c, 0, 255), a[..., None]], 2).astype(np.uint8), 'RGBA')
    return im.resize((size, size), Image.LANCZOS)


def strew(im, lots, g, where, sizes, tones, lobed=.3, flat=False, lean=None):
    """`lots` leaves on a picture: where() gives a place and a direction"""
    cache = {}
    for _ in range(lots):
        q = where()
        if q is None:
            continue
        x, y, a = q
        s = int(round(g.uniform(*sizes) / 4)) * 4
        k = (s, int(g.integers(len(tones))), bool(g.random() < lobed), int(round(math.degrees(a) / 9)) % 40)
        if k not in cache:
            cache[k] = sheet(k[0], tones[k[1]], g, k[2], flat).rotate(-k[3] * 9, Image.BICUBIC, expand=True)
        l = cache[k]
        r = s * .5
        im.alpha_composite(l, (max(0, int(x + math.cos(a) * r - l.width / 2)), max(0, int(y + math.sin(a) * r - l.height / 2))))


def crown():
    """the ceiling, 17.0 by 10.8 metres, as one sees it from below with the north above: the tree in its last summer. Its boughs come out of three points, where the real ones stop"""
    W, H = 2560, 1626
    PX = W / 17.0
    g = np.random.default_rng(6)
    from make_fine import soft
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    at = lambda x, z: ((x - 3.4) * PX, (z - 15.2) * PX)
    c = at(12.2, 20.6)
    r = np.hypot((xx - c[0]) / (W * .52), (yy - c[1]) / (H * .62))
    light = np.clip(1.15 - r + .42 * soft(H, W, 420, g), 0, 1)[..., None]
    lo, mi, hi = (np.array(q, np.float32) for q in ([15, 38, 40], [74, 126, 118], [222, 226, 204]))
    base = np.where(light < .5, lo + (mi - lo) * light * 2, mi + (hi - mi) * (light * 2 - 1))
    im = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), 'RGB').convert('RGBA')
    pad = 60
    big = Image.new('RGBA', (W + 2 * pad, H + 2 * pad))
    big.paste(im.resize(big.size), (0, 0))
    im = big
    P = lambda x, z: (at(x, z)[0] + pad, at(x, z)[1] + pad)
    anywhere = lambda: (g.uniform(0, W + 2 * pad - 60), g.uniform(0, H + 2 * pad - 60), g.uniform(0, TAU))
    li = np.asarray(Image.fromarray((light[..., 0] * 255).astype(np.uint8)).resize(big.size), np.float32) / 255

    def shady():
        q = anywhere()
        return q if g.random() > li[min(int(q[1]), H - 1), min(int(q[0]), W - 1)] * 1.35 else None

    def sunny():
        q = anywhere()
        return q if g.random() < li[min(int(q[1]), H - 1), min(int(q[0]), W - 1)] * .75 else None
    strew(im, 26000, g, shady, (22, 36), [(19, 47, 45), (24, 58, 49), (15, 40, 44), (30, 66, 46), (22, 52, 58)])
    strew(im, 6400, g, sunny, (24, 36), [(150, 164, 66), (128, 152, 62), (170, 172, 84), (106, 138, 60)])
    strew(im, 9500, g, shady, (24, 38), [(38, 84, 52), (46, 96, 58), (32, 78, 62), (60, 104, 52)])
    # the boughs
    d = ImageDraw.Draw(im)
    twigs, wood = [], []

    def bough(x, y, a, r0, l, deep):
        n = max(4, int(l / 26))
        pts = [(x, y, r0)]
        bend = g.normal(0, .10)
        for j in range(n):
            a += bend * .35 + g.normal(0, .085)
            x, y = x + math.cos(a) * l / n, y + math.sin(a) * l / n
            rr = r0 * (1 - .80 * (j + 1) / n)
            pts.append((x, y, rr))
            if j > 0 and g.random() < (.62 if deep < 3 else .25) and rr > 1.4:
                s = 1 if g.random() < .5 else -1
                bough(x, y, a + s * g.uniform(.45, 1.0), rr * .68, l * (1 - (j + 1) / n) * g.uniform(.45, .85) + 60, deep + 1)
        for (x0, y0, a0), (x1, y1, a1) in zip(pts, pts[1:]):
            wood.append((x0, y0, a0, x1, y1, a1))
            if a0 < 9:
                twigs.append((x0, y0, x1, y1))
    for (x, z), n, r0, l, a0 in (((9.08, 21.4), 7, 15, 780, .3), ((16.66, 20.8), 6, 14, 660, .9), ((13.4, 17.4), 5, 17, 640, 3.4)):
        q = P(x, z)
        for j in range(n):
            bough(q[0], q[1], a0 + TAU * j / n + g.normal(0, .16), r0 * g.uniform(.75, 1.0), l * g.uniform(.75, 1.1), 0)
    for tone, off, thick in (((40, 32, 32), 0, 1.0), ((84, 72, 68), -.16, .74), ((118, 104, 94), -.34, .34)):      # (first all of its dark, then its light side)
        for x0, y0, a0, x1, y1, a1 in wood:
            if a0 * thick < .8 and off:
                continue
            m = max(1, int(math.hypot(x1 - x0, y1 - y0) / max(1.0, min(a0, a1) * .35)))
            for i in range(m + 1):
                t = i / m
                u, v, w = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, max(.9, a0 + (a1 - a0) * t)
                u, v, w = u + off * w, v + off * w, w * thick
                d.ellipse((u - w, v - w, u + w, v + w), fill=tone)

    def on_twig(spread):
        def f():
            x0, y0, x1, y1 = twigs[int(g.integers(len(twigs)))]
            t = g.random()
            a = math.atan2(y1 - y0, x1 - x0) + (1 if g.random() < .5 else -1) * g.uniform(.4, 1.25)
            return (x0 + (x1 - x0) * t + g.normal(0, spread), y0 + (y1 - y0) * t + g.normal(0, spread), a)
        return f
    strew(im, 8600, g, on_twig(6), (26, 40), [(52, 112, 58), (66, 126, 58), (44, 104, 66), (84, 134, 62), (58, 116, 74)])
    # its fruit: white, red and black on one stalk
    for _ in range(760):
        x, y, a = on_twig(3)()
        x, y = x + math.cos(a) * 9, y + math.sin(a) * 9
        for _k in range(int(g.integers(1, 4))):
            u, v = x + g.normal(0, 8), y + g.normal(0, 8)
            tone = ((44, 14, 40), (44, 14, 40), (112, 24, 44), (184, 150, 140))[int(g.integers(4))]
            for _j in range(11):
                e, f = u + g.normal(0, 2.4), v + g.normal(0, 3.6)
                d.ellipse((e - 2.1, f - 2.1, e + 2.1, f + 2.1), fill=tuple(int(q * g.uniform(.75, 1.2)) for q in tone))
                d.point((e - .7, f - .8), fill=(214, 190, 190))
    strew(im, 3600, g, on_twig(9), (28, 44), [(94, 152, 66), (112, 164, 72), (76, 142, 74), (132, 170, 76), (66, 132, 84)])
    strew(im, 210, g, on_twig(9), (28, 42), [(218, 165, 32)], .3, True)      # (and here and there one of gold leaf)
    a = np.asarray(im.convert('RGB').crop((pad, pad, pad + W, pad + H)), np.float32)
    gold = (np.abs(a - np.array([218, 165, 32])).sum(2) < 60)[..., None]
    a = np.where(gold, a, a * (1 + .10 * soft(H, W, 90, g)[..., None]))
    # where it has come down: the lime shows
    m = soft(H, W, 150, g, 6) + .28 * soft(H, W, 14, g, 3)
    here = np.zeros((H, W), np.float32)
    for x, z, s in ((5.2, 24.6, .75), (4.4, 23.7, .45), (19.2, 18.9, .55), (11.5, 24.9, .40), (17.7, 25.2, .50), (6.3, 17.2, .35), (14.6, 22.6, .22), (19.6, 22.0, .30)):
        q = at(x, z)
        here = np.maximum(here, 1.25 - np.hypot(xx - q[0], yy - q[1]) / (s * PX))
    gone = np.clip((here + .62 * m - .55) * 9, 0, 1)
    rim = np.clip((here + .62 * m - .43) * 9, 0, 1) - gone
    a = a * (1 - gone[..., None]) + np.array([176, 166, 148], np.float32) * (1 + .05 * soft(H, W, 30, g)[..., None]) * gone[..., None]
    a = a * (1 - .30 * np.clip(rim, 0, 1)[..., None])
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    im.save(os.path.join(ART, 'pi_crown.jpg'), quality=88, subsampling=0)
    print('pi_crown', im.size, os.path.getsize(os.path.join(ART, 'pi_crown.jpg')) // 1024, 'KB')


def panes():
    """three panes, 1.3 by 2.3 metres: white glass in lozenges, and burnt into it, black, the shadow of a bough in leaf"""
    from make_fine import soft
    for n in range(3):
        g = np.random.default_rng(70 + n)
        W, H = 720, 1274
        PX = W / 1.3
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        a, b = .150 * PX, .205 * PX
        u, v = xx / a + yy / b, xx / a - yy / b
        i, j = np.floor(u), np.floor(v)
        t = np.mod(np.sin(i * 12.9898 + j * 78.233 + n) * 43758.5453, 1)
        glass = np.array([226, 234, 218], np.float32) * (.86 + .16 * t)[..., None] * (1 + .05 * soft(H, W, 60, g))[..., None]
        glass = np.where((t > .955)[..., None], np.array([150, 178, 120], np.float32), glass)
        im = Image.fromarray(np.clip(glass, 0, 255).astype(np.uint8)).convert('RGBA')
        d = ImageDraw.Draw(im)
        twigs = []

        def bough(x, y, a, r, l, deep):
            m = max(4, int(l / 34))
            for q in range(m):
                a += g.normal(0, .10)
                x1, y1 = x + math.cos(a) * l / m, y + math.sin(a) * l / m
                w = max(1.6, r * (1 - .8 * q / m))
                d.line((x, y, x1, y1), fill=(22, 20, 18), width=int(w * 2))
                d.ellipse((x1 - w, y1 - w, x1 + w, y1 + w), fill=(22, 20, 18))
                twigs.append((x, y, x1, y1))
                x, y = x1, y1
                if q > 0 and deep < 2 and g.random() < .8:
                    bough(x, y, a + (1 if g.random() < .5 else -1) * g.uniform(.5, .95), w * .6, l * g.uniform(.30, .52), deep + 1)
        for x, y, a, l in ((-30, H * (.18 + .10 * n), .12, W * 1.1), (W + 30, H * (.62 - .06 * n), 3.3, W * 1.05), (W * (.25 + .2 * n), H + 30, -1.5, H * .42)):
            bough(x, y, a, 11, l, 0)

        def on():
            x0, y0, x1, y1 = twigs[int(g.integers(len(twigs)))]
            t = g.random()
            return x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, math.atan2(y1 - y0, x1 - x0) + (1 if g.random() < .5 else -1) * g.uniform(.4, 1.3)
        strew(im, 120, g, on, (84, 128), [(24, 30, 20), (30, 38, 22), (20, 22, 18)], .35, True)
        strew(im, 26, g, on, (84, 124), [(84, 104, 44), (60, 88, 40)], .35, True)
        for _ in range(26):
            x, y, a = on()
            for _k in range(12):
                e, f = x + g.normal(0, 7), y + 16 + g.normal(0, 11)
                d.ellipse((e - 6, f - 6, e + 6, f + 6), fill=(70, 16, 52))
        q = np.asarray(im.convert('RGB'), np.float32)
        fu, fv = np.abs(np.mod(u, 1) - .5) * 2, np.abs(np.mod(v, 1) - .5) * 2
        lead = np.maximum(fu, fv) > .945
        q = np.where(lead[..., None], np.array([16, 15, 14], np.float32), q)
        im = Image.fromarray(np.clip(q, 0, 255).astype(np.uint8))
        im.save(os.path.join(ART, 'gl_leaf%d.jpg' % n), quality=90, subsampling=0)
        print('gl_leaf%d' % n, im.size, os.path.getsize(os.path.join(ART, 'gl_leaf%d.jpg' % n)) // 1024, 'KB')


if __name__ == '__main__':
    import multiprocessing
    todo = sys.argv[1:] or ['tree', 'crown', 'panes']
    jobs = [multiprocessing.Process(target={'tree': tree, 'crown': crown, 'panes': panes}[q]) for q in todo]
    for j in jobs:
        j.start()
    for j in jobs:
        j.join()
    sys.exit(max(abs(j.exitcode) for j in jobs))
