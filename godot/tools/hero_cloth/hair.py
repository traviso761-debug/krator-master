"""hair: the hero's hair as strands. A cropped cut combed forward from the crown, a short beard, brows and lashes, grown from his own
skin, laid along a comb direction, gathered into locks, and kept off the scalp. Every strand is a thin ribbon the shader turns to face the eye.

python hair.py <body.glb> <anims.glb> <out.npz> [<preview.npz>]
"""
import sys
import numpy as np
import herolib as H
import stage as St

ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
unit = lambda v: v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-12)
MID = np.array([0., 1.70, .050])                                            # the middle of the skull
CROWN = np.array([.012, 1.772, -.018])                                      # the whorl everything is combed from


class Skin:
    def __init__(self, st):
        import igl
        self.igl = igl
        m = (st.P[:, 1] > 1.40)[st.T].all(1); self.T = st.T[m].astype('i8'); self.P = st.P.astype('f8'); self.N = H.tri_normals(st.P, st.T)
        first = st.first; self.part = np.zeros(len(st.P), 'i4')             # 1 lips, 2 ears
        self.part[(first >= 13403) & (first < 13862)] = 1; self.part[(first >= 14300) & (first < 14926)] = 2

    def at(self, X):
        """distance off the skin, and the outward direction there"""
        s, i, c, _ = self.igl.signed_distance(np.asfortranarray(X.reshape(-1, 3)), np.asfortranarray(self.P), np.asfortranarray(self.T), sign_type=self.igl.SIGNED_DISTANCE_TYPE_FAST_WINDING_NUMBER)[:4]
        t = self.T[i]; w = bary(c, *[self.P[t[:, k]] for k in range(3)]); n = unit(sum(w[:, k:k + 1] * self.N[t[:, k]] for k in range(3)))
        return s.reshape(X.shape[:-1]), n.reshape(X.shape)

    def scatter(self, dens, count, r, over=4):
        """`count` roots spread evenly over the skin, thinned by dens(points, part)"""
        a = np.linalg.norm(np.cross(self.P[self.T[:, 1]] - self.P[self.T[:, 0]], self.P[self.T[:, 2]] - self.P[self.T[:, 0]]), axis=1)
        d = dens(self.P[self.T].mean(1), self.part[self.T].max(1)); w = a * d; n = count * over
        t = np.searchsorted(np.cumsum(w) / w.sum(), r.rand(n)); u = np.sqrt(r.rand(n)); v = r.rand(n); b = np.stack([1 - u, u * (1 - v), u * v], 1)
        T = self.T[np.minimum(t, len(self.T) - 1)]; X = sum(b[:, k:k + 1] * self.P[T[:, k]] for k in range(3)); N = unit(sum(b[:, k:k + 1] * self.N[T[:, k]] for k in range(3)))
        k = r.rand(n) < dens(X, self.part[T].max(1)); X, N = X[k], N[k]
        from scipy.spatial import cKDTree                                  # then drop the most crowded until count are left
        while len(X) > count * 1.02:
            q = cKDTree(X).query(X, k=2)[0][:, 1]; m = min(len(X) - count, max(1, len(X) // 12)); keep = np.ones(len(X), bool); keep[np.argsort(q + 1e-7 * r.rand(len(q)))[:m]] = False; X, N = X[keep], N[keep]
        return X, N


def bary(p, a, b, c):
    v0, v1, v2 = b - a, c - a, p - a; d00 = (v0 * v0).sum(1); d01 = (v0 * v1).sum(1); d11 = (v1 * v1).sum(1); d20 = (v2 * v0).sum(1); d21 = (v2 * v1).sum(1)
    d = d00 * d11 - d01 * d01 + 1e-20; v = (d11 * d20 - d01 * d21) / d; w = (d00 * d21 - d01 * d20) / d
    return np.clip(np.stack([1 - v - w, v, w], 1), 0, 1)


def wob(X, f, seed):
    """a smooth random number at each point, about -1..1"""
    r = np.random.RandomState(seed); s = 0
    for k in range(6):
        d = unit(r.normal(size=3)); s = s + np.sin((X @ d) * f * (.7 + .6 * r.rand()) + 6.283 * r.rand())
    return s / 2.4


def polar(X):
    return np.degrees(np.abs(np.arctan2(X[..., 0], X[..., 2] - MID[2]))), X[..., 1]


def scalp_line(th):
    """lowest height hair grows at, by the angle from the front"""
    return np.interp(th, [0, 14, 27, 40, 52, 62, 67, 79, 81, 103, 107, 125, 150, 180], [1.741, 1.742, 1.7475, 1.739, 1.722, 1.698, 1.648, 1.646, 1.689, 1.689, 1.640, 1.606, 1.584, 1.576])


def scalp(X, part):
    th, y = polar(X); front = ss(60, 25, th); e = y - scalp_line(th) + (.0035 + .0015 * front) * wob(X, 420., 3) + .0020 * front * wob(X, 1100., 4)
    return np.where(part == 0, ss(-.002, .010 + .005 * front, e) ** (1 + .5 * front), 0.) * (X[:, 1] > 1.56)


def beard(X, part):
    th, y = polar(X); ax = np.abs(X[:, 0]); z = X[:, 2]
    top = np.interp(th, [0, 9, 14, 24, 40, 55, 66, 80], [1.590, 1.590, 1.606, 1.6085, 1.612, 1.622, 1.645, 1.648])   # the cheek's line
    low = np.interp(th, [0, 30, 60, 80, 95], [1.5475, 1.549, 1.565, 1.590, 1.615])                                     # and the throat's
    n = .0022 * wob(X, 500., 9)
    b = ss(.000, .007, top - y + n) * ss(-.004, .010, y - low + n) * ss(88, 78, th)
    lip = ss(.0305, .025, ax) * ss(1.6105, 1.6135, y - .10 * ax) * ss(1.6245, 1.621, y + .18 * ax) * (z > .10) * (.7 + .3 * ss(.001, .006, ax))
    side = ss(.022, .0245, ax) * ss(.037, .031, ax) * ss(1.580, 1.588, y) * ss(1.6215, 1.614, y) * (z > .09)
    soul = ss(.010, .006, ax) * ss(1.570, 1.576, y) * ss(1.5885, 1.585, y) * (z > .11)
    return np.where(part == 0, np.maximum.reduce([b * .8, lip, side * .8, soul * .7]), 0.)


def comb(X, N):
    """which way the hair lies"""
    d = unit(X - CROWN); th, y = polar(X); t = np.stack([-(X[:, 2] - CROWN[2]), np.zeros(len(X)), X[:, 0] - CROWN[0]], 1)
    f = d + .35 * np.exp(-np.linalg.norm(X - CROWN, axis=1) / .03)[:, None] * unit(t)                                   # it turns at the whorl
    f = f + np.outer(ss(35, 60, th) * ss(150, 95, th), [0, -.35, .55]) + np.outer(ss(1.735, 1.76, y) * ss(120, 60, th), [0, 0, .5])
    f = f + np.outer(ss(48, 12, th) * ss(1.728, 1.752, y), [.55, 0, 0])                                                  # and swept a little to his left in front
    f = f + .22 * np.stack([wob(X, 90., 11), wob(X, 90., 12), wob(X, 90., 13)], 1)
    return unit(f - (f * N).sum(1, keepdims=True) * N)


def grow(sk, X, N, F, L, lift, lay, sink, K, r, droop=.25, curl=.0012):
    """K points along each strand. lift: how far it stands from the skin at the root (0 flat, 1 straight out); lay: least height off the skin at the tip"""
    P = np.zeros((len(X), K, 3)); P[:, 0] = X - N * .0012; d0 = unit(F * (1 - lift)[:, None] + N * lift[:, None]); h = L / (K - 1); ph = 6.283 * r.rand(len(X)); q = np.cross(N, F)
    for k in range(1, K):
        s = k / (K - 1); a = np.minimum(1, s * 1.35) ** .8; dn = np.array([0, -1., 0]) * droop
        d = unit(d0 * (1 - a) + (F + dn - N * sink[:, None]) * a); P[:, k] = P[:, k - 1] + d * h[:, None] + q * (curl * np.sin(ph + s * 5.) * s)[:, None]
        sd, n = sk.at(P[:, k]); need = np.maximum(.0006, lay * min(1, s * 1.8)); push = np.maximum(0, need - sd); P[:, k] += n * push[:, None]
    return P


def gather(P, Pg, i, amount, power=1.3):
    """draw each strand toward its lock, more at the tip"""
    K = P.shape[1]; s = (np.linspace(0, 1, K) ** power)[None, :, None]; off = P - Pg[i]; return Pg[i] + off * (1 - s * amount[:, None, None])


def locks(sk, X, N, F, L, lift, lay, sink, K, r, n, amount, **kw):
    from scipy.spatial import cKDTree
    c = r.choice(len(X), n, replace=False); g = grow(sk, X[c], N[c], F[c], L[c] * 1.03, lift[c], lay[c], sink[c], K, r, **kw); i = cKDTree(X[c]).query(X)[1]
    P = grow(sk, X, N, F, L, lift, lay, sink, K, r, **kw); return gather(P, g, i, amount), i


def crop(sk, r, count=25000, K=6):
    X, N = sk.scatter(lambda X, p: scalp(X, p) * (.62 + .38 * ss(1.70, 1.745, X[:, 1])), count, r); n = len(X); th, y = polar(X); F = comb(X, N)
    top = ss(1.70, 1.752, y); L = .0075 + .0095 * ss(1.585, 1.68, y) + .022 * top; L *= 1 + .16 * wob(X, 160., 21) + .16 * (r.rand(n) - .5); edge = ss(.0, .014, y - scalp_line(th)); L *= .55 + .45 * edge
    fr = ss(50, 20, th) * ss(1.775, 1.745, y); L *= 1 - fr * np.clip(.12 + .30 * wob(X, 330., 23) + .55 * (r.rand(n) - .35), -.10, .62)                 # the fringe, no two strands cut to one length
    lift = .30 + .22 * top + .12 * wob(X, 210., 22) + .10 * (r.rand(n) - .5); lift = np.clip(lift, .12, .8) * (.6 + .4 * edge)
    u = r.rand(n); lay = (.0018 + .0100 * top + .0030 * ss(1.60, 1.70, y)) * (.25 + .75 * u) * (.35 + .65 * edge); sink = .10 + .05 * r.rand(n)
    am = np.where(r.rand(n) < .06, .1, .52 + .34 * r.rand(n)) * (.55 + .45 * top)
    P, i = locks(sk, X, N, F, L, lift, lay, sink, K, r, 1400, am, droop=.22, curl=.0011); return P, N, u, i


def stubble(sk, r, count=8200, K=4):
    X, N = sk.scatter(beard, count, r); n = len(X); th, y = polar(X); down = np.array([0, -1., .10]); F = down + np.outer(np.sign(X[:, 0]) * ss(.006, .02, np.abs(X[:, 0])) * ss(1.600, 1.612, y) * (th < 24), [.9, 0, 0])
    F = F + .25 * np.stack([wob(X, 260., 31), wob(X, 260., 32), wob(X, 260., 33)], 1); F = unit(F - (F * N).sum(1, keepdims=True) * N)
    chin = ss(1.592, 1.570, y) * ss(40, 15, th); L = (.0050 + .0052 * chin + .0012 * ss(60, 80, th)) * (.72 + .56 * r.rand(n)); lift = .42 + .2 * r.rand(n) - .10 * (y > 1.600)
    u = r.rand(n); return *locks(sk, X, N, F, L, lift, .0008 + .0022 * u, np.full(n, .02), K, r, 900, .25 + .35 * r.rand(n), droop=.15, curl=.0005)[:1], N, u, np.zeros(n, 'i8')


def brows(sk, st, r, count=460, K=4):
    X, N = [], []
    for s in (1, -1):
        t = r.rand(count); x = .0125 + .0405 * t; yc = 1.6795 + .0085 * np.sin(np.clip(t / .72, 0, 1) * np.pi / 2) - .0070 * ss(.68, 1., t); w = .0046 * (1 - .62 * t) * ss(-.12, .10, t)
        y = yc + (r.rand(count) - .5) * 2 * w; p = np.stack([s * x, y, np.full(count, .19)], 1)
        for _ in range(40):
            d, n = sk.at(p); p[:, 2] -= np.maximum(0, d) * .7
        d, n = sk.at(p); X.append(p); N.append(n)
    X, N = np.vstack(X), np.vstack(N); s = np.sign(X[:, 0]); t = (np.abs(X[:, 0]) - .0125) / .0405; n = len(X)
    F = np.stack([s * (.35 + 1.0 * t), 1.0 - 1.5 * t + .35 * (r.rand(n) - .5), np.zeros(n)], 1); F = unit(F - (F * N).sum(1, keepdims=True) * N)
    return grow(sk, X, N, F, (.0062 + .0032 * r.rand(n)) * (1 - .25 * t), np.full(n, .20), .0004 + .0010 * r.rand(n), np.full(n, .06), K, r, droop=0., curl=.0002), N, r.rand(n), np.zeros(n, 'i8')


def lashes(sk, st, r, K=4):
    b = st.b; V = b.P[15050:15300].astype('f8'); d, _ = sk.at(V); O, NN = [], []
    for s in (1, -1):
        v = V[V[:, 0] * s > 0]; dd = d[V[:, 0] * s > 0]; root = v[dd < np.percentile(dd, 38)]; tip = v[dd > np.percentile(dd, 70)]
        for up, n in ((1, 95), (-1, 45)):
            mid = np.median(v[:, 1]); R = root[(root[:, 1] - np.interp(root[:, 0], *np.sort(root[:, :2], 0).T[[0]], np.full(len(root), mid)) if False else (root[:, 1] - mid)) * up > -.001]
            if len(R) < 4:
                continue
            R = R[np.argsort(R[:, 0])]; x = np.linspace(R[0, 0], R[-1, 0], n) + r.normal(size=n) * .0002; p = np.stack([x, np.interp(x, R[:, 0], R[:, 1]), np.interp(x, R[:, 0], R[:, 2])], 1)
            c = np.array([s * .031, 1.672, .12]); out = unit(p - c); L = (.0082 if up > 0 else .0042) * (.75 + .4 * r.rand(n)); q = np.linspace(0, 1, K)
            d0 = unit(out + np.array([0, .10 * up, .25])); O.append(p[:, None] + d0[:, None] * (q[None, :, None] * L[:, None, None]) + np.array([0, up, 0.]) * (q[None, :, None] ** 2 * L[:, None, None] * .55)); NN.append(d0)
    P = np.vstack(O); return P, np.vstack(NN), r.rand(len(P)), np.zeros(len(P), 'i8')


def main(body, anims, out, prev=None):
    st = St.Stage(body, anims); sk = Skin(st); r = np.random.RandomState(7); O = {}
    for name, (P, N, u, lock), rad in (('crop', crop(sk, r), .000085), ('beard', stubble(sk, r), .00009), ('brow', brows(sk, st, r), .00006), ('lash', lashes(sk, st, r), .00006)):
        o = r.permutation(len(P)); P, N, u, lock = P[o], N[o], u[o], lock[o]                                             # any first part of them is an even thinning
        J, W = st.weights(P[:, 0])
        if name == 'crop':
            J[:] = st.b.ix['Head']; W[:] = [1, 0, 0, 0]
        d, _ = sk.at(P); ref = np.maximum(.004, np.percentile(d, 97)) if name == 'crop' else np.maximum(.0025, np.percentile(d, 97))
        O.update({name + '_P': P.astype('f4'), name + '_N': N.astype('f4'), name + '_u': u.astype('f4'), name + '_lock': lock.astype('i4'), name + '_J': J, name + '_W': W, name + '_deep': np.clip(d / ref, 0, 1).astype('f4'), name + '_r': rad})
        print(name, P.shape, 'length mm %.1f..%.1f' % tuple(np.percentile(np.linalg.norm(np.diff(P, axis=1), axis=2).sum(1), [5, 95]) * 1000), 'off the skin mm', (np.percentile(d, [50, 97]) * 1000).round(1))
    np.savez(out, **O)
    if prev:
        D = dict(names=['body']); D['V_body'] = st.P; D['T_body'] = st.T; D['C_body'] = (.52, .33, .22)
        for name, c in (('crop', (.030, .019, .012)), ('beard', (.034, .021, .013)), ('brow', (.025, .016, .010)), ('lash', (.012, .009, .007))):
            P = O[name + '_P'].astype('f8'); K = P.shape[1]; t = unit(np.gradient(P, axis=1)); a = unit(np.cross(t, np.array([.3, .2, .9]))); b = np.cross(t, a); w = float(O[name + '_r']) * np.linspace(1.15, .35, K)[None, :, None]
            R = np.stack([P + (a * np.cos(q) + b * np.sin(q)) * w for q in (0, 2.094, 4.189)], 2).reshape(-1, 3); n = len(P); base = (np.arange(n)[:, None, None] * K + np.arange(K - 1)[None, :, None]) * 3
            f = [np.stack([base + i, base + (i + 1) % 3, base + 3 + (i + 1) % 3, base + 3 + i], -1).reshape(-1, 4) for i in range(3)]; f = np.vstack(f); F = np.vstack([f[:, [0, 1, 2]], f[:, [0, 2, 3]]])
            D['names'].append(name); D['V_' + name] = R; D['T_' + name] = F; D['C_' + name] = c
        np.savez(prev, **D)


if __name__ == '__main__':
    main(*sys.argv[1:5])
