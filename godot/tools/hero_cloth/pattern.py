"""pattern: garments as a tailor has them, flat panels in metres with named edges, and the seams that join them.

A panel is a closed outline of named curves. Two curves named as a seam get the same number of points and become one row of
points, so a sewn garment is one mesh whose triangles each keep the size they were cut at. `place` puts a panel round the
body for the start of the simulation. The pattern coordinates are also the texture coordinates, in metres on the grain.
"""
import numpy as np
from scipy.spatial import Delaunay, cKDTree


def curve(pts, k=24):
    """A smooth curve through the points (centripetal Catmull-Rom), or a straight line for two."""
    p = np.asarray(pts, 'f8')
    if len(p) == 2:
        return p
    q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for i in range(1, len(q) - 2):
        a, b, c, d = q[i - 1:i + 3]
        t = np.linspace(0, 1, k, endpoint=False)[:, None]
        out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(out + [p[-1:]])


def cross2(a, b):
    return a[..., 0] * b[..., 1] - a[..., 1] * b[..., 0]


def length(p):
    return float(np.linalg.norm(np.diff(p, axis=0), axis=1).sum())


def resample(p, n):
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    s = np.linspace(0, d[-1], n + 1)
    return np.stack([np.interp(s, d, p[:, 0]), np.interp(s, d, p[:, 1])], 1)


def inside(P, poly):
    x, y = P[:, 0][:, None], P[:, 1][:, None]
    a = poly; b = np.roll(poly, -1, 0)
    c = (a[:, 1] > y) != (b[:, 1] > y)
    with np.errstate(divide='ignore', invalid='ignore'):
        xi = (b[:, 0] - a[:, 0]) * (y - a[:, 1]) / (b[:, 1] - a[:, 1]) + a[:, 0]
    return ((x < xi) & c).sum(1) % 2 == 1


def mesh(loop, h, seed):
    """Triangles inside a closed outline: a jittered hexagonal net, relaxed, so folds find no grid to run along."""
    r = np.random.RandomState(seed)
    lo, hi = loop.min(0), loop.max(0)
    ys = np.arange(lo[1], hi[1] + h, h * .8660254)
    P = np.concatenate([np.stack([np.arange(lo[0] - h, hi[0] + h, h) + (h * .5 if i % 2 else 0), np.full(len(np.arange(lo[0] - h, hi[0] + h, h)), y)], 1)
                        for i, y in enumerate(ys)])
    P += r.uniform(-.32, .32, P.shape) * h
    P = P[inside(P, loop)]
    P = P[cKDTree(loop).query(P)[0] > .62 * h]
    nb = len(loop)

    def tri(V):
        t = Delaunay(V).simplices
        c = V[t].mean(1)
        a = V[t]
        ar = np.abs(cross2(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0]))
        return t[inside(c, loop) & (ar > 1e-3 * h * h)]

    for _ in range(9):
        V = np.vstack([loop, P]); t = tri(V)
        e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); e = np.vstack([e, e[:, ::-1]])
        s = np.zeros_like(V); c = np.zeros(len(V))
        np.add.at(s, e[:, 0], V[e[:, 1]]); np.add.at(c, e[:, 0], 1)
        P = V[nb:] + .7 * (s[nb:] / np.maximum(1, c[nb:])[:, None] - V[nb:])
    V = np.vstack([loop, P]); t = tri(V)
    a = V[t]
    fl = cross2(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0]) < 0
    t[fl] = t[fl][:, ::-1]
    return V, t


class Garment:
    """panels: {name: [(edge name, curve points), ...]} each a closed anticlockwise outline.
    seams: [((panel, edge), (panel, edge), reverse)] joined point for point."""

    def __init__(self, panels, seams, h, place, flip=(), seed=7):
        self.h = h
        nseg = {}
        for (a, b, _r) in seams:
            la, lb = (length(dict(panels[k[0]])[k[1]]) for k in (a, b))
            n = max(2, int(round(.5 * (la + lb) / h)))
            nseg[a] = nseg[b] = n
        self.UV, self.pid, self.edge = [], [], {}
        X, T = [], []
        off = 0
        self.names = list(panels)
        for pi, (name, edges) in enumerate(panels.items()):
            loop, at = [], 0
            for en, c in edges:
                n = nseg.get((name, en), max(2, int(round(length(c) / h))))
                q = resample(c, n)
                loop.append(q[:-1])
                self.edge[(name, en)] = off + np.arange(at, at + n + 1)
                at += n
            loop = np.vstack(loop)
            for en, _ in edges:                              # the last point of the last edge is the first of the outline
                e = self.edge[(name, en)]; e[e == off + len(loop)] = off
            V, t = mesh(loop, h, seed + pi)
            X.append(place(name, V)); self.UV.append(V); self.pid.append(np.full(len(V), pi))
            if name in flip:
                t = t[:, ::-1]
            T.append(t + off); off += len(V)
        self.UV = np.vstack(self.UV); self.pid = np.concatenate(self.pid)
        X = np.vstack(X); T = np.vstack(T)
        self.Tuv = T.copy()                                  # corners by unsewn vertex: the pattern, and the texture's seams
        root = np.arange(off)

        def find(i):
            while root[i] != i:
                root[i] = root[root[i]]; i = root[i]
            return i
        for (a, b, rev) in seams:
            ia, ib = self.edge[a], self.edge[b]
            if rev:
                ib = ib[::-1]
            for i, j in zip(ia, ib):
                ri, rj = find(i), find(j)
                if ri != rj:
                    root[max(ri, rj)] = min(ri, rj)
        root = np.array([find(i) for i in range(off)])
        u, new = np.unique(root, return_inverse=True)
        self.of = new.reshape(-1)                            # unsewn vertex -> sewn vertex
        n = len(u)
        self.X = np.zeros((n, 3)); c = np.zeros(n)
        np.add.at(self.X, self.of, X); np.add.at(c, self.of, 1); self.X /= c[:, None]
        self.T = self.of[T]
        self.n = n
        ok = (self.T[:, 0] != self.T[:, 1]) & (self.T[:, 1] != self.T[:, 2]) & (self.T[:, 0] != self.T[:, 2])
        self.T = self.T[ok]; self.Tuv = self.Tuv[ok]
        self.UVc = self.UV[self.Tuv]                         # (m,3,2)
        self.seamv = np.unique(np.concatenate([self.of[np.r_[self.edge[a], self.edge[b]]] for a, b, _ in seams])) if seams else np.zeros(0, 'i8')

    def verts(self, *edges):
        return np.unique(np.concatenate([self.of[self.edge[e]] for e in edges]))


def ss(a, b, x):
    t = np.clip((np.asarray(x, 'f8') - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mirror(c):
    q = np.asarray(c, 'f8')[::-1].copy()
    q[:, 0] *= -1
    return q


def tunica(h=.0115, chest=.330, waist=.345, hem=.455, hem_y=.55, cuff=.068, slit=.76, neck_f=.075, neck_b=.022, blouse=.070, arm=.825, wrist=.736, loose=.014):
    """The T-cut tunica (dalmatic cut): one front, one back, seams along the shoulder and arm, the under-arm and the side. The under-arm
    is cut close below the armpit: any lower, and with his arms down the spare cloth hangs there as a flap. The sleeve is cut longer
    than the arm to the `wrist`: an elbow bent for running takes 9 cm more cloth than a straight one. A hand and a half of spare width
    at the waist (1.38 m round, on a belt of .95) is what the belt gathers into folds: cut closer, it hangs like a tube of felt."""
    ns = (.092, 1.522)
    out = {}
    for side, dn in (('F', neck_f), ('B', neck_b)):
        yc = 1.415
        top = curve([ns, (.205, 1.489), (.40, 1.485), (.70, yc + max(cuff, .066)), (arm - .055, yc + cuff + .001), (arm, yc + cuff)])
        cf = curve([(arm, yc + cuff), (arm, yc - cuff)])
        under = curve([(arm, yc - cuff), (arm - .055, yc - cuff - .001), (.70, yc - max(cuff, .070)), (.58, 1.331 - loose), (.43, 1.317 - loose), (chest + .059, 1.296 - loose * .5), (chest, 1.232)])
        up = curve([(chest, 1.232), (waist + .002, 1.06), (waist + .02, .93), (waist + .052, slit)])
        lo = curve([(waist + .052, slit), (waist + .10, .70), (hem, hem_y)])      # the vent: hero_cloth.gdshader's vent() lays its facing by this line
        hm = curve([(hem, hem_y), (hem * .55, hem_y - .016), (0, hem_y - .02)])
        nk = curve([(0, ns[1] - dn), (.050, ns[1] - dn * .80), ns])
        R = [('neckR', nk), ('topR', top), ('cuffR', cf), ('underR', under), ('sideR', up), ('slitR', lo), ('hemR', hm)]
        # clockwise as listed (neck, out along the shoulder, back along the hem): reversed below to run anticlockwise
        L = [(n[:-1] + 'L', mirror(c)) for n, c in R[::-1]]
        # an outline that starts at the neck's middle and goes round
        seq = R + L
        out[side] = [(n, c[::-1]) for n, c in seq[::-1]]
    seams = [(('F', e + s), ('B', e + s), False) for e in ('top', 'under', 'side') for s in 'RL']

    def place(name, V):
        o = np.vstack([resample(c, max(2, int(length(c) / .004))) for n, c in out[name] if n[:-1] in ('top', 'under', 'side', 'slit')])
        d = cKDTree(o).query(V)[0]
        ax = np.abs(V[:, 0])
        R = .175 + (np.interp(ax, [.30, .45, arm], [.125, .088, cuff]) - .175) * ss(.24, .34, ax)
        dd = np.minimum(d, R)
        z = np.sqrt(np.maximum(0, dd * (2 * R - dd)))
        s = 1 if name == 'F' else -1
        # the cloth below the belt is hitched up by `blouse`: the slack over the belt has to bag out above it
        lift = blouse * (1 - ss(1.00, 1.24, V[:, 1]))
        return np.stack([V[:, 0] * np.where(ax > .3, 1 - (1 - wrist / arm) * ss(.45, arm, ax), 1), V[:, 1] + lift, s * z + np.where(ax < .3, .02, .0)], 1)
    return Garment(out, seams, h, place, flip=('B',))


def braccae(h=.0125, legx=None, waist_y=1.056, crotch=.815, bottom=.17, ease=.95, blouse=.085):
    """Trousers in four panels with a deep curved rise, cut full in the thigh and `blouse` longer than the leg: the slack hangs
    over the boot and is what a bent knee takes up."""
    out = {}
    e = ease
    for s in 'LR':
        for side in 'FB':
            b = side == 'B'
            cx = -.112 if b else -.062
            wi = .026 if b else 0.
            rise = curve([(cx, crotch), (cx * .35, crotch + .022), (0., crotch + (.10 if b else .085)), (wi, waist_y + (.012 if b else 0))])
            wst = curve([(wi, waist_y + (.012 if b else 0)), (.236 * e, waist_y)])
            outer = curve([(.236 * e, waist_y), (.274 * e, .93), (.268 * e, .76), (.244 * e, .52), (.216 * e, .34), (.182 * e, bottom)])
            hm = curve([(.182 * e, bottom), (.0, bottom)])
            ins = curve([(.0, bottom), (-.014, .34), (-.016, .52), (cx * .55, .71), (cx, crotch)])
            seq = [('rise', rise), ('waist', wst), ('outer', outer), ('hem', hm), ('in', ins)]
            # rise up, waist outward, outer seam down, hem inward, inseam up: clockwise in (u right, v up), so turn it round
            out[s + side] = [(n, c[::-1]) for n, c in seq[::-1]]
    seams = [((s + 'F', 'outer'), (s + 'B', 'outer'), False) for s in 'LR'] + [((s + 'F', 'in'), (s + 'B', 'in'), False) for s in 'LR']
    seams += [(('LF', 'rise'), ('RF', 'rise'), False), (('LB', 'rise'), ('RB', 'rise'), False)]
    ly = np.array([.03, .074, .517, .954]); lx = np.array([.201, .203, .155, .111]) if legx is None else legx

    def place(name, V):
        s, side = name
        P = dict(out[name])
        inn = np.vstack([P['in'], P['rise']]); inn = inn[np.argsort(inn[:, 1])]
        oy = P['outer'][np.argsort(P['outer'][:, 1])]
        u0 = np.interp(V[:, 1], inn[:, 1], inn[:, 0]); u1 = np.interp(V[:, 1], oy[:, 1], oy[:, 0])
        k = np.clip((V[:, 0] - u0) / np.maximum(1e-6, u1 - u0), 0, 1)
        z = 1 if side == 'F' else -1
        r = (u1 - u0) / np.pi * 1.05
        th = np.pi * (1 - k)
        a = np.stack([np.interp(V[:, 1], ly, lx) + r * np.cos(th), z * r * np.sin(th) - .01], 1)
        ph = k * np.pi / 2
        b = np.stack([.205 * np.sin(ph), z * .165 * np.cos(ph) + .0], 1)
        t = ss(crotch - .05, crotch + .07, V[:, 1])[:, None]
        q = a + (b - a) * t
        y = V[:, 1] + blouse * (1 - ss(.20, .78, V[:, 1]))
        return np.stack([q[:, 0] * (1 if s == 'L' else -1), y, q[:, 1]], 1)
    g = Garment(out, seams, h, place, flip=('LB', 'RF'))
    return g


FOLDS = np.array([[.074, .046], [.086, .000], [.098, .058], [.106, -.004], [.122, .046], [.130, -.012], [.146, .026], [.152, -.022], [.166, .004]])    # radius, height


def rolls(u, v, turn=.90, high=.46):
    """Which fold of the scarf a point of its pattern lies in: even at the crests, odd in the valleys between, 0 at the neck, 8 outside."""
    a = u / turn * 2 * np.pi; k = len(FOLDS) - 1
    return a, np.clip(v / high * k + .42 * np.sin(a + .8) + .30 * np.sin(2 * a + 2.1) + .22 * np.sin(3 * a), 0, k)


def focale(h=.011, turn=.90, high=.46, y=1.470):
    """The soldier's scarf: a wide strip gathered lengthwise into narrow folds and wound round the neck, the folds running into each other."""
    out = {'S': [('lo', curve([(0, 0), (turn, 0)])), ('b', curve([(turn, 0), (turn, high)])), ('hi', curve([(turn, high), (0, high)])),
                 ('a', curve([(0, high), (0, 0)]))]}

    def place(name, V):
        a, k = rolls(V[:, 0], V[:, 1], turn, high); i = np.arange(len(FOLDS)); r = np.interp(k, i, FOLDS[:, 0]); up = np.interp(k, i, FOLDS[:, 1])
        # the neck leans forward out of the shoulders, and the shoulders rise to it at the sides
        return np.stack([r * 1.06 * np.cos(a), y + up + .030 * np.cos(a) ** 2 - .026 * np.sin(a), r * np.sin(a) * 1.02 + .010 + up * .2], 1)
    return Garment(out, [(('S', 'a'), ('S', 'b'), True)], h, place)


def lacinia(h=.0112, wide=.26, long=.62, top=(.040, 1.522, -.066), folds=6):
    """The scarf's loose end, down the back: a strip in `folds` narrow folds where it comes out from under the rolls, opening toward the hem."""
    out = {'E': [('top', curve([(wide / 2, 0), (-wide / 2, 0)])), ('l', curve([(-wide / 2, 0), (-wide / 2 - .004, -long)])),
                 ('hem', curve([(-wide / 2 - .004, -long), (wide / 2 + .004, -long)])), ('r', curve([(wide / 2 + .004, -long), (wide / 2, 0)]))]}

    def place(name, V):
        k = V[:, 0] / wide * folds; zig = np.abs(((k + folds) % 2) - 1); o = ss(.05, long, -V[:, 1])
        return np.stack([top[0] + V[:, 0] * (.40 + .16 * o), top[1] + V[:, 1], top[2] - .085 * ss(0, .12, -V[:, 1]) - (zig - .5) * (.036 - .006 * o)], 1)
    return Garment(out, [], h, place, flip=('E',))
