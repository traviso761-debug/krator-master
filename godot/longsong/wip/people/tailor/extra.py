"""what the house's people wear that is neither recorded cloth nor the palace's: trousers under the short cut, the wardens' coat of plates, the elders' crested cap, a hood.
Each is a function of the body, in the bind pose: {name: (points, normals, metres on the stuff, bones' shares, triangles, slot, colour and shade)} for pack.py.   python extra.py <m|f>: a picture"""
import sys, env, numpy as np, fast, look
from scipy.ndimage import gaussian_filter1d
from scipy.spatial import cKDTree
from body import Man, JX
from pattern import ss
unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
SLOT = dict(leather=15, trousers=17, hat=18, band=19, plate=14, metal=21, brass=25, mantle=13)


def ring(n, m, wrap=True):
    """triangles of n rings of m points each (closed round)"""
    i = np.arange((n - 1) * m).reshape(n - 1, m); j = (np.roll(i, -1, 1) if wrap else i + 1); i, j = (i, j) if wrap else (i[:, :-1], j[:, :-1]); a, b = i.ravel(), j.ravel(); return np.concatenate([np.stack([a, a + m, b], 1), np.stack([b, a + m, b + m], 1)])


def surface(m, on, per=8, seed=4):
    """places spread over the body's skin where `on` (a mask over its points) holds, with the bones' shares there"""
    T = m.T[on[m.T].all(1)]; W = np.random.default_rng(seed).dirichlet((1, 1, 1), per); P = (m.P[T][:, None] * W[None, ..., None]).sum(2).reshape(-1, 3); D = (m.D[T][:, None] * W[None, ..., None]).sum(2).reshape(-1, m.D.shape[1]); return P, D


def near(tree, D, P, k=16, soft=.012):
    d, i = tree.query(P.reshape(-1, 3), k=k); w = 1 / (d + soft) ** 2; w /= w.sum(1, keepdims=True); return (D[i] * w[..., None]).sum(1)


def round_(P, c, ax, nt, fall):
    """how far the places P lie from the axis (c, ax) in every direction round it: nt numbers, nothing left empty"""
    q = P - c; q = q - (q @ ax)[:, None] * ax; e = unit(np.cross([0, 0, 1.], ax)); f = np.cross(ax, e); a = np.arctan2(q @ e, q @ f) % (2 * np.pi); r = np.linalg.norm(q, axis=1); k = (a / (2 * np.pi) * nt).astype(int) % nt
    h = np.array([np.percentile(r[k == j], 92) if (k == j).any() else np.nan for j in range(nt)]); b = np.isnan(h); x = np.arange(nt)
    if b.all():
        return np.full(nt, fall), e, f
    h[b] = np.interp(x[b], np.r_[x[~b] - nt, x[~b], x[~b] + nt], np.tile(h[~b], 3)); return gaussian_filter1d(h, 1.2, mode='wrap'), e, f


def trousers(m, nt=30, ns=44):
    """two legs of cloth, wide at the thigh and put into the boots"""
    out = []
    for s_, side in ((1, 'Left'), (-1, 'Right')):
        j = [m.at[JX[side + n]] for n in ('UpLeg', 'Leg', 'Foot')]; k = m.at[JX['Neck']][1] / 1.534; on = (m.cls == 1) & (m.P[:, 0] * s_ > -.004) & (m.P[:, 1] < j[0][1] + .06 * k); P, D = surface(m, on); tree = cKDTree(P)
        ys = np.linspace(j[0][1] - .02 * k, .175 * k, ns); G, UV, along = [], [], 0.; rng = np.random.default_rng(6 + s_); th = (np.arange(nt) + .5) / nt * 2 * np.pi; waves = [(rng.integers(2, 6), rng.uniform(0, 6.28), rng.uniform(18, 34)) for _ in range(5)]; R = []; C = []
        for y in ys:
            a, b = (j[0], j[1]) if y > j[1][1] else (j[1], j[2]); t = (y - a[1]) / (b[1] - a[1]); c = a + (b - a) * t; ax = np.array([0, 1., 0]); q = P[np.abs(P[:, 1] - y) < .014 * k]; h, e, f = round_(q, c, ax, nt, .07); R.append(h); C.append(c)
        R = gaussian_filter1d(np.array(R), 1.6, axis=0); C = np.array(C); u = (ys - ys[-1]) / k      # (metres above where they end, inside the boot)
        yy = ys / k; ease = np.interp(yy, [.175, .21, .262, .30, .36, .40, .44, .48, .60, .95], [.002, .002, .022, .027, .024, .015, .001, -.009, -.014, -.014]) * k; fold = sum(np.sin(n * th[None] + p + ys[:, None] * w) for n, p, w in waves) / 5.; amp = np.interp(yy, [.175, .23, .27, .32, .42, .50, .95], [0, 0, .010, .011, .006, .002, 0]) * k
        rr = R + ease[:, None] + fold * amp[:, None] + .0045 * np.sin(ys[:, None] / k * 150 + 1.4 * np.sin(2 * th)[None]) * np.interp(yy, [.225, .275, .345, .43], [0, 1, .7, 0])[:, None] * k
        X = C[:, None] + rr[..., None] * (np.sin(th)[None, :, None] * e + np.cos(th)[None, :, None] * f)
        T = ring(ns, nt); V = X.reshape(-1, 3); n = fast.normals(V, T)
        if ((V - np.repeat(C, nt, 0)) * n).sum() < 0:
            T = T[:, ::-1]; n = -n
        uv = np.stack(np.broadcast_arrays((th * .085)[None], ys[:, None]), 2).reshape(-1, 2); sh = np.clip(np.interp(ys, [.2 * k, .30 * k, .5 * k, .8 * k], [.62, .9, .95, .55])[:, None] * (1 + fold * amp[:, None] / k * 14), .4, 1); out.append((V, n, uv, near(tree, D, V), T, sh.ravel()))
    n0 = len(out[0][0]); return dict(trousers=(np.r_[out[0][0], out[1][0]], np.r_[out[0][1], out[1][1]], np.r_[out[0][2], out[1][2]], np.r_[out[0][3], out[1][3]], np.r_[out[0][4], out[1][4] + n0], SLOT['trousers'], np.r_[out[0][5], out[1][5]]))


def headed(m):
    """the head's own measure: the middle of its skull, half its width, its height above and its depth, for what is put on it"""
    b = m.D[:, JX['Head']] > .6; P = m.P[b]; j = m.at[JX['Head']]; up = P[P[:, 1] > j[1] + .06]; c = np.array([0, 0, (up[:, 2].max() + up[:, 2].min()) / 2]); return c, np.abs(up[:, 0]).max(), P[:, 1].max(), (up[:, 2].max() - up[:, 2].min()) / 2, P


def crest(m, nt=40):
    """the elders' cap: a close cap of saffron felt, and along the middle of it from the nape to the brow a comb of cut wool that leans forward and curls at its end"""
    c, w, top, dz, P = headed(m); k = m.at[JX['Neck']][1] / 1.534; brow = top - (.098 if k > .95 else .083) * k; tree = cKDTree(P); th = np.arange(nt) / nt * 2 * np.pi; ph = np.linspace(0, 1, 13) ** .85 * np.pi / 2; mid = np.array([0, brow, c[2]]); G = []
    for a in ph:
        d = np.stack([np.sin(th) * np.cos(a) * (w + .006), np.full(nt, np.sin(a) * (top - brow + .012)), np.cos(th) * np.cos(a) * (dz + .006)], 1); G.append(mid + d)
    G = np.array(G); lip = G[0] + [0, -.018, 0] + np.stack([np.sin(th) * .001, 0 * th - .012 * np.clip(-np.cos(th), 0, 1), np.cos(th) * .001], 1); roll = G[0] + np.stack([np.sin(th) * .004, 0 * th - .008, np.cos(th) * .004], 1); G = np.concatenate([[lip - np.stack([np.sin(th), 0 * th, np.cos(th)], 1) * .006], [lip], [roll], G]); t = ring(len(G), nt); g = G.reshape(-1, 3); n = fast.normals(g, t)
    if ((g - mid) * n).sum() < 0:
        t, n = t[:, ::-1], -n
    D = np.zeros((len(g), 22)); D[:, JX['Head']] = 1; uv = np.stack(np.broadcast_arrays((th * w)[None], np.r_[-.03, -.02, -.01, np.linspace(0, .13, 13)][:, None]), 2).reshape(-1, 2); o = dict(crest=(g, n, uv, D, t, SLOT['hat'], np.full(len(g), .95)))
    # the comb: a line over the skull, how high it stands on it, how thick it is; its top hangs forward over the brow
    s = np.linspace(-.52, .98, 40); a = s * np.pi / 2; base = np.stack([0 * a, mid[1] + np.cos(a) * (top - brow + .012), mid[2] + np.sin(a) * (dz + .006)], 1); nrm = np.stack([0 * a, np.cos(a), np.sin(a)], 1); hi = .052 * k * ss(-.60, -.05, s) * (1 + .22 * np.clip(s, 0, 1)) * np.interp(s, [.80, .98], [1, .62]); lean = np.stack([0 * a, -np.sin(a) * 0, np.ones(len(a))], 1); prof = [(-.0185, 0), (-.0215, .35), (-.0195, .72), (-.0115, .97), (0, 1.05), (.0115, .97), (.0195, .72), (.0215, .35), (.0185, 0)]; G = []
    for x, q in prof:
        curl = q ** 2 * .034 * k * np.clip(s + .05, 0, 1.0); G.append(base + nrm * (hi * q - .003)[:, None] + lean * curl[:, None] + np.stack([np.full(len(s), x) * (1 + .10 * np.sin(s * 46 + q * 3)), 0 * s - q ** 3 * .012 * np.clip(s, 0, 1), 0 * s], 1))
    G = np.stack(G, 1); t = ring(len(s), len(prof), False); g = G.reshape(-1, 3); n = fast.normals(g, t)
    if (n * (g - np.repeat(base, len(prof), 0))).sum() < 0:
        t, n = t[:, ::-1], -n
    cap = [];
    for i0, sg in ((0, 1), (len(s) - 1, -1)):      # (closed at both ends)
        i = np.arange(len(prof)) + i0 * len(prof); q = np.stack([np.full(len(prof) - 2, i[0]), i[1:-1], i[2:]], 1); cap.append(q if sg > 0 else q[:, ::-1])
    t = np.concatenate([t] + cap); D = np.zeros((len(g), 22)); D[:, JX['Head']] = 1; uv = np.stack(np.broadcast_arrays((s * .14)[:, None], np.array([q[1] for q in prof])[None] * .08 + np.array([0 if q[0] <= 0 else .2 for q in prof])[None]), 2).reshape(-1, 2); sh = np.repeat(np.array([.6, .8, .95, 1, 1, 1, .95, .8, .6])[None], len(s), 0).ravel(); o['crest_comb'] = (g, n, uv, D, t, SLOT['band'], sh); return o


if __name__ == '__main__':
    from drape import *
    from record import dressed
    sex = sys.argv[1]; m, g, d = dressed('tunic', sex); A, T, *_ = m.rows('stand'); O = trousers(m); O.update(crest(m)); X = np.load(env.S + '/tailor/out/rec/tunic_%s_stand.npz' % sex)['X'].astype('f8') / 1e4
    print({k: (len(v[0]), len(v[4])) for k, v in O.items()}); skin, shirt_ = m.seen(); ims = []; B = m.skin(A[0], T[0]); col = dict(trousers='#6b2430', crest='#c8781e', crest_comb='#d98a1f'); x = iron(X[0][None].copy(), g.T)[0]; up = 1.72 if sex == 'm' else 1.5
    for size, mid, span, yaw, cloth_ in (((430, 640), (0, .93, 0), 2.0, 0, 1), ((430, 640), (0, .93, 0), 2.0, 60, 1), ((430, 640), (0, .45, 0), 1.0, 20, 0), ((430, 640), (0, up, 0), .5, 0, 1), ((430, 640), (0, up, 0), .5, 50, 1), ((430, 640), (0, up, 0), .5, 150, 1)):
        p = [(B, skin, LIN('#b98560'))] + ([(x, g.T, LIN('#d98a1f'))] if cloth_ else [])
        for q, (V, n, uv, D, t, slot, sh) in O.items():
            p.append((m.skin(A[0], T[0], V, D), t, LIN(col[q])))
        ims.append(look.view(p, yaw, size=size, mid=mid, span=span))
    look.sheet(ims, env.S + '/tailor/out/extra_%s.jpg' % sex, 6)
