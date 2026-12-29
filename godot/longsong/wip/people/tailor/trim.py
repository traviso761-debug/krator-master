"""what is sewn or laid on a robe: neck band, girdle with its tuck and ends, sash, apron. None of it is simulated: every piece knows where on the robe's cloth it lies, and is laid on the robe afresh in every row"""
import env, numpy as np
import fast
from scipy.ndimage import gaussian_filter1d, maximum_filter, maximum_filter1d
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from body import JX
from pattern import ss, resample

unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


def most(D, n=4):
    i = np.argsort(-D, axis=1)[:, :n]; w = np.take_along_axis(D, i, 1); w = np.where(w < .012, 0, w); w /= w.sum(1, keepdims=True); q = np.round(w * 255); q[:, 0] += 255 - q.sum(1); return i, q / 255.


class On:
    """places on the cut cloth: (panel, x, y) in metres -> three of its points and their shares"""

    def __init__(s, g):
        s.g = g; s.by = []
        for p in (0, 1):
            t = g.Tuv[g.pid[g.Tuv[:, 0]] == p]; A = g.UV[t]; s.by.append((t, A, A.mean(1)))

    def find(s, p, Q):
        sh = Q.shape[:-1]; Q = Q.reshape(-1, 2); t, A, c = s.by[p]; _, near = cKDTree(c).query(Q, k=12); best = np.full(len(Q), -1e9); I = np.zeros((len(Q), 3), int); W = np.zeros((len(Q), 3))
        for j in range(12):
            a = A[near[:, j]]; e, f, q = a[:, 1] - a[:, 0], a[:, 2] - a[:, 0], Q - a[:, 0]; d = e[:, 0] * f[:, 1] - f[:, 0] * e[:, 1]; u = (q[:, 0] * f[:, 1] - q[:, 1] * f[:, 0]) / d; v = (q[:, 1] * e[:, 0] - q[:, 0] * e[:, 1]) / d
            w = np.stack([1 - u - v, u, v], 1); m = w.min(1); b = m > best; best = np.where(b, m, best); I[b] = s.g.of[t[near[b, j]]]; W[b] = w[b]
        W = np.clip(W, 0, 1); W /= W.sum(1, keepdims=True); return I.reshape(*sh, 3), W.reshape(*sh, 3)


def grid(n, m, start=0, wrap=False):
    """triangles of n stations with m points each"""
    i = (np.arange(n - (0 if wrap else 1))[:, None] * m + np.arange(m - 1)[None]).ravel(); j = (i + m) % (n * m); return np.concatenate([np.stack([i, j, i + 1], 1), np.stack([i + 1, j, j + 1], 1)]) + start


class Trim:
    SLOT = dict(robe=0, band=1, girdle=2, ends0=2, ends1=2, sash=3, apron=4)

    def __init__(s, d, sash=.235, belt_high=.066, wide=.046):
        """d: a man dressed and standing (drape.Drape)"""
        s.wide, s.belt_high = wide, belt_high
        s.d, s.g, s.m = d, d.g, d.m; g = s.g; s.on = On(g); k = g.k; E = np.concatenate([g.T[:, [0, 1]], g.T[:, [1, 2]], g.T[:, [2, 0]]]); W = coo_matrix((np.ones(2 * len(E)), (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), (g.n, g.n)).tocsr(); W.data[:] = 1; s.W = W.multiply(1 / np.asarray(W.sum(1)).ravel()[:, None]).tocsr()
        s.names, s.T, s.uv, s.from_, s.n = [], {}, {}, {}, 0; F, B = dict(g.out['F']), dict(g.out['B'])
        # --- the neck band: up his right side from under the crossing, round the nape, down his left and on across the breast into the girdle
        nx, ny = g.ns; v0 = min(F['neckR'][:, 1]); up = resample(np.array([(0, v0), (-nx, ny)]), 20); nape = resample(np.vstack([(B['neckR'] * [-1, 1])[np.argsort(-B['neckR'][:, 0])], B['neckR'][np.argsort(B['neckR'][:, 0])][1:]]), 20); low = resample(np.array([(0, v0), (-.135 * k, g.vb - .005)]), 24)
        P = np.vstack([up, nape[1:], (up * [-1, 1])[::-1][1:], low[1:]]); pan = np.r_[np.zeros(len(up)), np.ones(len(nape) - 1), np.zeros(len(up) - 1 + len(low) - 1)].astype(int); pan[len(up) - 1] = 0; n = len(P); n1 = len(up) + len(nape) + len(up) - 3; d_ = np.zeros((n, 2))
        for a, b in ((0, len(up)), (len(up), len(up) + len(nape) - 1), (len(up) + len(nape) - 1, n)):
            t = np.gradient(P[a:b], axis=0); d_[a:b] = np.stack([t[:, 1], -t[:, 0]], 1) if pan[a] else np.stack([-t[:, 1], t[:, 0]], 1)
        d_ = unit(d_); d_[n1 - 6:n1 + 7] = unit(gaussian_filter1d(d_[len(up) + len(nape) - 1:], 2.5, axis=0)[n1 - 6 - (len(up) + len(nape) - 1):n1 + 7 - (len(up) + len(nape) - 1)])
        s.band = [[None] * 2 for _ in range(3)]
        I, W3 = np.zeros((n, 3, 3), int), np.zeros((n, 3, 3))
        for j, a in enumerate((.002, wide * .5, wide)):
            for p in (0, 1):
                q = pan == p; I[q, j], W3[q, j] = s.on.find(p, (P + d_ * a)[q])
        s.band = (I, W3, gaussian_filter1d(pan.astype(float), 4.5), ss(n1 - 12, n1 - 1, np.arange(n))); along = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; ac = np.array([wide + .004, wide, wide * .5, 0, -.012, -.014, -.004]); s.add('band', grid(n, 7), np.stack(np.broadcast_arrays(along[:, None], ac[None]), 2))
        # --- the girdle: a cloth wound three times round; from the pleats it holds, as wide as they stand
        X, mid = d.girded[0], d.girded[3][0]; y = d.girded[3][2]; b = np.abs(X[:, 1] - y) < belt_high * .62; b &= g.sleeve < .01; a = np.arctan2(X[b, 0] - mid[0], X[b, 2] - mid[2]) % (2 * np.pi); r = np.hypot(X[b, 0] - mid[0], X[b, 2] - mid[2]); nt = 80; k_ = (a / (2 * np.pi) * nt).astype(int) % nt
        # (drawn as tight as a girdle is: a finger outside the body, or where the innermost of the pleats lie; what stands further out is drawn in under it, `cinch`)
        th = (np.arange(nt) + .5) / nt * 2 * np.pi; prof = []; near_ = lambda A, R, q, w, f: np.array([np.percentile(R[u], q) if (u := np.abs((A - t + np.pi) % (2 * np.pi) - np.pi) < w).sum() > 3 else f for t in th])
        P_ = s.m.P; u_ = (np.abs(P_[:, 1] - y) < .035 * k) & (s.m.cls == 1); body_ = near_(np.arctan2(P_[u_, 0] - mid[0], P_[u_, 2] - mid[2]) % (2 * np.pi), np.hypot(P_[u_, 0] - mid[0], P_[u_, 2] - mid[2]), 80, .28, .14 * k)
        h = gaussian_filter1d(np.maximum(body_ + .013 * k, near_(a, r, 8, .16, 0.)), 2.6, mode='wrap'); s.ring = d.rides_of(np.stack([mid[0] + (h - .0035) * np.sin(th), np.full(nt, y), mid[2] + (h - .0035) * np.cos(th)], 1))
        q = g.V[:, 1] - g.vb; s.waisted = np.flatnonzero((np.abs(q) < .22 * k) & (g.sleeve < .01)); s.off_line = q[s.waisted]; s.half_belt = belt_high * .47
        rng = np.random.default_rng(5); wav = lambda f: sum(rng.normal(0, 1. / q) * np.sin(q * th + rng.uniform(0, 6.28)) for q in range(2, f)); e_ = [(-.52, 0.), (-.47, .0042), (-.33, .0058), (-.19, .0046), (-.17, .0022), (-.05, .0066), (.09, .0060), (.15, .0040), (.17, .0018), (.31, .0052), (.44, .0040), (.50, 0.)]; m = len(e_); G = np.zeros((nt, m, 3)); prof = [(e * belt_high, o) for e, o in e_]
        for j, (dy, o) in enumerate(prof):
            rr = h + (o * (1 + .16 * wav(9)) + .0030 if 0 < j < m - 1 else -.012); G[:, j] = np.stack([mid[0] + rr * np.sin(th), y + dy + (.0014 * wav(7) + .005 * np.sin(th + .7) if 0 < j < m - 1 else .005 * np.sin(th + .7)), mid[2] + rr * np.cos(th)], 1)
        s.girdle_at = th; kn = np.argmin(np.abs(th - .42)); c = G[kn, m // 2] - unit((G[kn, m // 2] - mid) * [1, 0, 1]) * .002; ax = np.array([np.cos(th[kn]), 0, -np.sin(th[kn])]); out = np.array([np.sin(th[kn]), 0, np.cos(th[kn])])      # (the tuck: the cloth's end brought up from below and pushed down behind the windings)
        na, nb = 13, 8; pw = [(-1.12, -.006, .72), (-1.04, .006, .86), (-.55, .0125, 1.), (.0, .014, .94), (.5, .013, .98), (.92, .009, 1.06), (1.10, .001, 1.0), (1.02, -.008, .9)]; K = np.array([[c + ax * (.021 * w_ * u) + np.array([0, 1, 0]) * (belt_high * .5 * q + .003 * np.sin(5 * u)) + out * (o * (1 - .75 * abs(u) ** 3) + .0022 * np.sin(9 * u + 1) * (1 - abs(u)) - .009 * abs(u) ** 6) for q, o, w_ in pw] for u in np.linspace(-1, 1, na)]); pts = np.vstack([G.reshape(-1, 3), K.reshape(-1, 3)])
        s.rides = d.rides_of(pts); uv = np.concatenate([np.stack(np.broadcast_arrays((th * h.mean())[:, None], np.array([q[0] for q in prof])[None]), 2).reshape(-1, 2), np.stack(np.broadcast_arrays(np.linspace(-.02, .02, na)[:, None], np.linspace(0, .09, nb)[None]), 2).reshape(-1, 2)]); s.add('girdle', np.concatenate([grid(nt, m, 0, True)[:, ::-1], grid(na, nb, nt * m)[:, ::-1]]), uv)
        # --- its two ends, hanging on the skirt before his left hip
        for i, (x0, x1, L) in enumerate(((.112, .098, .42), (.168, .205, .34))):
            t = np.linspace(0, 1, 18)[:, None]; w = .034 * k * np.array([-1, -.5, 0, .5, 1])[None]; Q = np.stack(np.broadcast_arrays((x0 + (x1 - x0) * t) * k * g.w + w, g.vb - .030 - t * L * k), 2); setattr(s, 'end%d' % i, s.on.find(0, Q)); s.add('ends%d' % i, grid(18, 5), np.stack(np.broadcast_arrays(w, -t * L), 2))
        # --- the sash: its end hangs down behind his left shoulder; from there over the shoulder, across the breast below the neck's opening, under the right arm and up the back again, where it goes in under itself
        top = lambda x: np.interp(np.abs(x), *g.top_line); wd = lambda q: np.interp(q, *g.side_line); m = 15; u = np.linspace(0, 1, m); s.fold = .5 * np.sin(u * np.pi * 8.2 + .6) + .3 * np.sin(u * np.pi * 13 + 2.); a, b = .090 * k, .262 * k; pit = g.pit[1]; I, W3, uv, along = [], [], [], 0.

        def way(a, b, c, n):      # (a bent line through three places, in even steps)
            t = np.linspace(0, 1, 60)[:, None]; mid_ = 2 * np.asarray(b) - (np.asarray(a) + np.asarray(c)) / 2; return resample((1 - t) ** 2 * a + 2 * t * (1 - t) * mid_ + t ** 2 * c, n - 1)
        sh = lambda e: np.array([a + (b - a) * e, float(top(a + (b - a) * e)) - .001]); sd = lambda e: np.array([-float(wd(pit - (.030 + .135 * e) * k)) + .001, pit - (.030 + .135 * e) * k])
        foot = lambda e: np.array([(.115 + .36 * e) * k, pit - .345 * k + .015 * e]); half = lambda e: np.array([(.085 + .235 * e) * k, pit - .09 * k])
        tail = (1, [np.stack([way(sh(e), half(e), foot(e), 32) for e in u], 1)[::-1]]); fr = (0, [np.stack([way(sh(e), np.array([(.028 + .135 * e) * k, v0 + (-.004 - .135 * e) * k]), sd(e), 40) for e in u], 1)]); bk = (1, [np.stack([way(sh(e), np.array([-.075 * k + .19 * e * k, pit + (.125 - .150 * e) * k]), sd(e), 38) for e in u], 1)[::-1]])
        for p, (Q,) in (tail, fr, bk):
            i, w = s.on.find(p, Q); L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(Q[:, m // 2], axis=0), axis=1))]; j = 1 if I else 0; I.append(i[j:]); W3.append(w[j:]); uv.append(np.stack(np.broadcast_arrays(along + L[j:, None], u[None] * sash), 2)); along += L[-1]
        s.sash = (np.concatenate(I), np.concatenate(W3)); n = len(s.sash[0]); s.sash_n = (len(I[0]), len(I[0]) + len(I[1]), n); j = np.arange(n); s.lift = .004 * (1 - j / n) + .008 * ss(8, 0, j) - .012 * ss(n - 9, n - 1, j); yy = np.concatenate([q[1][0][..., 1][(1 if i else 0):] for i, q in enumerate((tail, fr, bk))]); s.pass_ = .025 * np.exp(-((yy - g.vb) / .042) ** 2); s.add('sash', grid(n, m)[:, ::-1], np.concatenate(uv))
        # --- an apron: from the breast to below the knee
        n, m = 44, 19; y = np.linspace(g.pit[1] + .015 * k, .33 * k, n); s.apron_half = ([.33 * k, g.vb - .03, g.vb + .06, g.pit[1] + .015 * k], [.46 * g.w, .40 * g.w, .27 * g.w, .150 * g.w]); half = np.interp(y, *s.apron_half); u = np.linspace(-1, 1, m); Q = np.stack([half[:, None] * u, np.repeat(y[:, None], m, 1)], 2); s.apron = s.on.find(0, Q); s.apron_y = y; s.add('apron', grid(n, m)[:, ::-1], Q)
        s.more(g.hem > .3)

    def more(s, plates=False):
        """what only some wear: a short cape that lies round the neck band and over the shoulders; and for those who stand guard a coat of plates in two halves, six flaps of the same under the belt, and a mirror on the breast"""
        g = s.g; k = g.k; nx, ny = g.ns; F, B = dict(g.out['F']), dict(g.out['B']); top = lambda x: np.interp(np.abs(x), *g.top_line); wd = lambda q: np.interp(q, *g.side_line); nt = 36
        # --- the cape: rays from the neck, as far out as the shoulders' seam goes one way and to the breast and the shoulder blades the other
        Q, pan, r = [], [], np.linspace(0, .5 * k, 400)
        for p, c in ((0, F['neckR']), (1, B['neckR'])):
            c = c[np.argsort(np.abs(c[:, 0]))]; ax, ay = np.abs(c[:, 0]), c[:, 1]; line = np.stack([np.r_[-ax[::-1], ax], np.r_[ay[::-1], ay]], 1); tr = cKDTree(resample(line, 200))
            for th in np.linspace(0, np.pi, nt):
                P = np.stack([r * np.cos(th), top(r * np.cos(th)) - r * np.sin(th)], 1); d, _ = tr.query(P); in_ = (np.abs(P[:, 0]) < ax[-1]) & (P[:, 1] > np.interp(np.abs(P[:, 0]), ax, ay)); far = np.flatnonzero(in_ | (d < s.wide + .010)); r0 = r[min(far[-1] + 1, len(r) - 1)] if len(far) else 0.; e = np.abs(np.cos(th)); r1 = ((e / .345) ** 2.4 + (np.sin(th) / (.330 if p == 0 else .315)) ** 2.4) ** (-1 / 2.4) * k; t = np.r_[0, 0, np.linspace(0, 1, 9), 1]; q = r0 + (np.maximum(r1, r0 + .05) - r0) * t; Q.append(np.stack([q * np.cos(th), top(q * np.cos(th)) - q * np.sin(th)], 1) * ([1, 1] if p == 0 else [1, 1])); pan.append(p)
        Q = np.array(Q); Q[nt:] = Q[nt:][::-1]; pan = np.array(pan); q0, q1 = Q[:nt], Q[nt:]; keep = np.r_[np.arange(nt), nt + np.arange(1, nt - 1)]; Q, pan = Q[keep], pan[keep]; I, W3 = np.zeros((*Q.shape[:2], 3), int), np.zeros((*Q.shape[:2], 3))
        for p in (0, 1):
            I[pan == p], W3[pan == p] = s.on.find(p, Q[pan == p])
        s.cape = (I, W3); n, m = Q.shape[:2]; mid = np.linspace(0, 1, 9); rad = np.linalg.norm(np.diff(Q[:, 2:-1], axis=1), axis=2).cumsum(1); rad = np.c_[-np.ones(n) * .012, -np.ones(n) * .004, np.zeros(n), rad, rad[:, -1] + .006]; rim = np.r_[0, np.cumsum(np.linalg.norm(np.diff(Q[:, -2], axis=0), axis=1))]; s.cape_long = (rad[:, -2].copy(), rim); s.cape_waves = np.sin(np.arange(n) / n * 2 * np.pi * 9 + 1.) * .5 + np.sin(np.arange(n) / n * 2 * np.pi * 14) * .3
        s.add('cape', grid(n, m, 0, True)[:, ::-1], np.stack([np.repeat(rim[:, None], m, 1), rad], 2)); s.rimmed = {'cape': np.stack([np.maximum(rad[:, -2:-1] - rad, 0), np.repeat(rim[:, None], m, 1), np.maximum(rad, 0), np.repeat(rim[:, None], m, 1)], 2).reshape(-1, 4)}; s.pid = {'cape': None}; s.cape_round = float(rim[-1] + np.linalg.norm(Q[0, -2] - Q[-1, -2]))
        if not plates:
            return
        # --- the plates: a half before and a half behind, from a finger above the belt to the breast, cut out for the arms, and a strap over either shoulder that is of one piece with them
        ny_, nx_ = 24, 21; u = np.linspace(-1, 1, nx_); pit = g.pit[1]; s.plate = []; out = []
        for p, up in ((0, .080), (1, .110)):
            y = np.linspace(g.vb + .020 * k, pit + up * k, ny_); half = np.where(y < pit - .055 * k, wd(np.minimum(y, pit - .06 * k)), np.interp(y, [pit - .055 * k, pit - .015 * k, pit + .030 * k, pit + up * k], [wd(pit - .06 * k), .215 * k, .150 * k, .125 * k])); q = np.stack([half[:, None] * u[None] * (1 if p == 0 else 1), np.repeat(y[:, None], nx_, 1)], 2); s.plate.append(s.on.find(p, q)); out.append(q)
        for sg in (1, -1):
            x0, x1 = .100 * k, .128 * k; yf, yb = pit + .080 * k, pit + .110 * k; f = np.stack([np.linspace(x0, x1, 9), np.linspace(yf - .015, top(x1) - .001, 9)], 1); b = np.stack([np.linspace(x1, x0, 8), np.linspace(top(x1) - .001, yb - .015, 8)], 1); w = np.array([-1, -.92, 0, .92, 1]) * .023 * k
            I = [s.on.find(p, np.stack([(q[:, 0][:, None] + w[None]) * sg, np.repeat(q[:, 1][:, None], 5, 1)], 2)) for p, q in ((0, f), (1, b))]; s.plate.append((np.concatenate([I[0][0], I[1][0]]), np.concatenate([I[0][1], I[1][1]])))
        T = [grid(ny_, nx_)[:, ::1], grid(ny_, nx_)[:, ::-1] + ny_ * nx_]; base = 2 * ny_ * nx_
        for sg in (1, -1):
            t = grid(17, 5); T.append((t if sg < 0 else t[:, ::-1]) + base); base += 85
        s.flap = []; ft = []; base2 = 0; ff = 12; fm = 7
        for p in (0, 1):
            for a, b in ((-.97, -.37), (-.32, .32), (.37, .97)):
                y = np.linspace(g.vb - .040 * k, g.vb - .245 * k, ff); x = a + (b - a) * np.linspace(0, 1, fm); q = np.stack([wd(y)[:, None] * x[None], np.repeat(y[:, None], fm, 1)], 2); s.flap.append(s.on.find(p, q)); t = grid(ff, fm); ft.append((t[:, ::-1] if p == 0 else t) + base2); base2 += ff * fm
        s.add('plates', np.concatenate(T), np.zeros((base, 2))); s.add('flaps', np.concatenate(ft), np.zeros((base2, 2))); q = [(0, .0075), (.62, .0060), (.66, .0080), (.72, .0080), (.76, .0060), (.90, .0055), (.95, .0075), (1.0, .0055), (1.0, -.004)]; ph = np.arange(20) / 20 * 2 * np.pi; s.disc = np.stack([np.stack([np.cos(ph) * a * .066 * k, np.sin(ph) * a * .066 * k, np.full(20, h * k)], 1) for a, h in q])
        s.add('mirror', grid(20, 9, 0, True)[:, ::-1], s.disc[:, :, :2].transpose(1, 0, 2)); s.disc = s.disc.transpose(1, 0, 2)
        def rims(u):      # (metres from the sides, up and down, from the ends, across)
            a, b = u.shape[:2]; return np.stack([np.minimum(u[:, :, 0] - u[:, :1, 0], u[:, -1:, 0] - u[:, :, 0]), u[:, :, 1], np.minimum(u[:, :, 1], u[-1, b // 2, 1] - u[:, :, 1]), u[:, :, 0]], 2).reshape(-1, 4)
        P = s.hard(s.d.cl.x); uv = []; rm = []      # (how large everything is, by the one who stands)
        for q in P[:4]:
            du = np.linalg.norm(np.diff(q, axis=1), axis=2); du = np.c_[np.zeros(len(q)), du.cumsum(1)]; du -= du[:, du.shape[1] // 2][:, None]; dv = np.r_[0, np.linalg.norm(np.diff(q[:, q.shape[1] // 2], axis=0), axis=1).cumsum()]; w = np.stack([du, np.repeat(dv[:, None], q.shape[1], 1)], 2); uv.append(w.reshape(-1, 2)); rm.append(rims(w))
        s.uv['plates'][:] = np.concatenate(uv); s.rimmed['plates'] = np.concatenate(rm); s.pid['plates'] = np.repeat([0, 1, 2, 3], [ny_ * nx_, ny_ * nx_, 85, 85]); uv = []; rm = []
        for i, q in enumerate(P[4:10]):
            du = np.linalg.norm(np.diff(q, axis=1), axis=2); du = np.c_[np.zeros(len(q)), du.cumsum(1)]; du -= du[:, du.shape[1] // 2][:, None]; dv = np.r_[0, np.linalg.norm(np.diff(q[:, q.shape[1] // 2], axis=0), axis=1).cumsum()]; w = np.stack([du, np.repeat(dv[:, None], q.shape[1], 1)], 2); uv.append(w.reshape(-1, 2)); rm.append(rims(w))
        s.uv['flaps'][:] = np.concatenate(uv); s.rimmed['flaps'] = np.concatenate(rm); s.pid['flaps'] = np.repeat(np.arange(6), ff * fm); q = s.disc.reshape(-1, 3); r_ = np.hypot(q[:, 0], q[:, 1]); s.rimmed['mirror'] = np.stack([r_, q[:, 0], q[:, 1], np.full(len(q), .066 * k)], 1); s.pid['mirror'] = np.zeros(len(q), int)
        s.over = lambda x, y, back: (y > g.vb + .046 * k) & (y < pit + np.where(back, .110, .080) * k - .030) & (np.abs(x) < np.where(y < pit - .060 * k, 9., np.interp(y, [pit - .055 * k, pit - .015 * k, pit + .030 * k, pit + .110 * k], [wd(pit - .06 * k), .215 * k, .150 * k, .125 * k]) - .030))      # (what of the robe nobody sees who sees the plates)

    def hard(s, X):
        """plates, straps, flaps (each a grid of places) and the mirror: stiffer than cloth, so they lie on a much smoothed robe and stand off it as far as its folds come out"""
        g = s.g; Y = X.copy(); at = lambda V, q: (V[q[0]] * q[1][..., None]).sum(-2) if V.ndim == 2 else (V[q[0]] * q[1]).sum(-1)
        for _ in range(18):
            Y = Y + (s.W @ Y - Y) * .9
        N = fast.normals(Y, g.T); ov = np.maximum(0, ((X - Y) * N).sum(1))
        for _ in range(5):
            ov = np.maximum(ov, s.W @ ov)
        ow = ov
        for _ in range(12):      # (the flaps hang on the skirt's outermost folds)
            ow = np.maximum(ow, (s.W @ ow) * .97)
        sm = lambda P, a, b: gaussian_filter1d(gaussian_filter1d(P, a, axis=0, mode='nearest'), b, axis=1, mode='nearest'); o = []
        for i, q in enumerate(s.plate + s.flap):
            P, n, h = at(Y, q), unit(at(N, q)), at(ov if i < 4 else ow, q); a, b = P.shape[:2]
            h = maximum_filter(h, (5, 5) if i < 2 else (5, 3) if i < 4 else (5, 7), mode='nearest')      # (a plate is as far out as the furthest fold behind it)
            stiff = (1.6, 1.6) if i < 2 else ((.8, .01) if i < 4 else (1.0, 1.0)); P = sm(P, *stiff); n = unit(sm(n, *stiff)); h = sm(h, *stiff); rim = np.zeros((a, b)); rim[:, 0] = rim[:, -1] = 1
            if i < 2 or i > 3:
                rim[0] = rim[-1] = 1
            o.append(P + n * (h + (.015 if i < 2 else .010 if i < 4 else .013) - (.002 if i < 2 or i > 3 else .004) * rim)[..., None])
        P = o[0]; i, j = 16, P.shape[1] // 2; c = P[i, j]; ex = unit(P[i, j + 3] - P[i, j - 3]); ey = unit(P[i + 3, j] - P[i - 3, j]); n = unit(np.cross(ex, ey)); ey = np.cross(n, ex); o.append(c + s.disc @ np.stack([ex, ey, n])); return o

    def add(s, name, T, uv):
        uv = uv.reshape(-1, 2); s.names.append(name); s.from_[name] = (s.n, s.n + len(uv)); s.T[name] = T + s.n; s.uv[name] = uv; s.n += len(uv)

    def cinch(s, X, M):
        """the robe drawn in under its girdle: below it no point stands further out than its own cloth lets it, above it the blouse begins at the girdle's upper edge"""
        Q = ridden(s.ring, M); nt = len(Q); c = Q.mean(0); f = Q[0] + Q[-1] - Q[nt // 2] - Q[nt // 2 - 1]; r_ = Q[nt // 4] + Q[nt // 4 - 1] - Q[3 * nt // 4] - Q[3 * nt // 4 - 1]; ex = unit(r_); ay = unit(np.cross(f, ex)); ez = np.cross(ex, ay)
        u = Q - c; ang = np.arctan2(u @ ex, u @ ez); o = np.argsort(ang); A, R = ang[o], np.hypot(u @ ex, u @ ez)[o]; A = np.r_[A[-3:] - 2 * np.pi, A, A[:3] + 2 * np.pi]; R = np.r_[R[-3:], R, R[:3]]
        i = s.waisted; p = X[i] - c; x, y, z = p @ ex, p @ ay, p @ ez; r = np.hypot(x, z); lim = np.interp(np.arctan2(x, z), A, R); up = s.off_line > 0; hb = s.half_belt
        lim = lim + np.where(up, 1.35 * np.maximum(0, y - hb) + 8. * np.maximum(0, -y - 1.6 * hb), 1.20 * np.maximum(0, -s.off_line - hb)); soft = .009; over = r - (lim - soft); r2 = np.where(over > 0, lim - soft * np.exp(-np.maximum(over, 0) / soft), r)
        X = X.copy(); X[i] = c + ex * (x * r2 / np.maximum(r, 1e-6))[:, None] + ay * y[:, None] + ez * (z * r2 / np.maximum(r, 1e-6))[:, None]; return X

    def lay(s, X, M):
        """all of it on the robe as it is in this row, one after the other as `names` has them"""
        g = s.g; N = fast.normals(X, g.T); Y = X.copy()
        for _ in range(7):
            Y = Y + (s.W @ Y - Y) * .9
        NY = fast.normals(Y, g.T); over = np.maximum(0, ((X - Y) * NY).sum(1)); over = np.maximum(over, s.W @ over); at = lambda V, q: (V[q[0]] * q[1][..., None]).sum(-2) if V.ndim == 2 else (V[q[0]] * q[1]).sum(-1); o = []
        I, W3, st, ov = s.band; P = at(X, (I, W3)); P = gaussian_filter1d(P, 1.0, axis=0); n = unit(gaussian_filter1d(unit(at(N, (I, W3))).mean(1), 2., axis=0)); E, C, O = P[:, 0], P[:, 1], P[:, 2]; neck = M[0][JX['Neck']] @ np.array([0, 1., 0]); st = np.clip(st * 1.35, 0, 1)[:, None]; up = unit(unit(E - O) * (1 - .9 * st) + neck * .9 * st); hi = (.0050 + .0035 * ov)[:, None]; edge = .003 + .026 * st
        o.append(np.stack([O - n * .003, O + unit(C - O) * .004 + n * hi, C + n * (hi + .0015), E + n * (hi + .001), E + up * edge + n * (hi * .7), E + up * edge - n * .004, E - n * .007], 1)); o.append(ridden(s.rides, M))
        for q in (s.end0, s.end1):
            o.append(at(Y, q) + unit(at(NY, q)) * (at(over, q).max(1, keepdims=True) * .8 + .008 + .003 * np.array([-1, .4, 1, .4, -1]))[..., None])
        f = s.fold * .0070 + .016; f = np.where(np.arange(len(f)) % (len(f) - 1) == 0, -.001, f); q = s.sash; v = unit(gaussian_filter1d(at(NY, q), 2., axis=0)); P = gaussian_filter1d(at(Y, q), 1.4, axis=0) + v * (gaussian_filter1d(at(over, q), 2., axis=0) * .8 + f + s.lift[:, None] + s.pass_)[..., None]; o.append(P)
        b = .025 * np.exp(-((s.apron_y - g.vb) / .045) ** 2)[:, None]; e = np.abs(np.linspace(-1, 1, s.apron[0].shape[1])); o.append(at(Y, s.apron) + unit(at(NY, s.apron)) * (gaussian_filter1d(at(over, s.apron), 1., axis=1) + .014 + b - .010 * (e > .99))[..., None])
        P, n, h = at(Y, s.cape), unit(at(NY, s.cape)), gaussian_filter1d(at(over, s.cape), 1.5, axis=0, mode='wrap'); P = gaussian_filter1d(P, .8, axis=0, mode='wrap'); n = unit(gaussian_filter1d(n, 1.5, axis=0, mode='wrap')); t = np.r_[0, 0, np.linspace(0, 1, 9), 1]; hi = np.r_[-.002, .009, np.full(9, .013), .003][None] + .0045 * (t ** 2)[None] * (1 + s.cape_waves[:, None]) * (np.arange(12) < 11); o.append(P + n * (h * .8 + hi)[..., None])
        if hasattr(s, 'plate'):
            q = s.hard(X); o.append(np.concatenate([a.reshape(-1, 3) for a in q[:4]])); o.append(np.concatenate([a.reshape(-1, 3) for a in q[4:10]])); o.append(q[10])
        return np.concatenate([a.reshape(-1, 3) for a in o])


def ridden(ride, M):
    X, D, M0 = ride[:3]; G = np.einsum('jab,jcb->jac', M[0], M0[0]); return np.einsum('ij,jab,ib->ia', D, G, X, optimize=True) + D @ (M[1] - np.einsum('jab,jb->ja', G, M0[1]))


def shirt(m, rest, nt=56, ns=8):
    """the collar of what is worn under the robe, close to the neck and lying on the breast: (points in the bind pose, bones' shares, triangles, how far along and down)"""
    q = np.flatnonzero(m.cls == 1); t = m.T[(m.cls[m.T] == 1).all(1)]; b = m.b; y0 = b.j('Neck')[1]; k = y0 / 1.534; t = t[(rest[t][:, :, 1].mean(1) > y0 - .26 * k) & (rest[t][:, :, 1].mean(1) < y0 + .07 * k)]; W = np.random.default_rng(3).dirichlet((1, 1, 1), 14); S = np.concatenate([(rest[t] * w[None, :, None]).sum(1) for w in W]); D = np.concatenate([(m.D[t] * w[None, :, None]).sum(1) for w in W]); n = np.cross(rest[t[:, 1]] - rest[t[:, 0]], rest[t[:, 2]] - rest[t[:, 0]]); N = np.tile(unit(n), (len(W), 1))
    ring = S[np.abs(S[:, 1] - y0) < .02 * k]; zc = (np.percentile(ring[:, 2], 3) + np.percentile(ring[:, 2], 97)) / 2; th = np.arange(nt) / nt * 2 * np.pi; f = np.abs((th + np.pi) % (2 * np.pi) - np.pi); front = ss(1.15, 0., f); back = ss(2.0, 3.0, f); side = 1 - front - back; u = np.linspace(0, 1, ns)[None]
    top = y0 + (.016 - .100 * np.clip(1 - f / 1.05, 0, 1) + .006 * back) * k; drop = (.125 * front + .020 * side + .040 * back) * k; r0 = .064 * k; out = (.030 * front + .030 * side + .022 * back) * k; r = r0 + out[:, None] * u; P = np.stack([np.sin(th)[:, None] * r, top[:, None] - drop[:, None] * u, zc + np.cos(th)[:, None] * r], 2); tree = cKDTree(S)
    for _ in range(4):
        d, i = tree.query(P.reshape(-1, 3), k=20); w = 1 / (d + .004) ** 2; w /= w.sum(1, keepdims=True); Q = (S[i] * w[..., None]).sum(1).reshape(P.shape); Q = .5 * Q + .25 * (np.roll(Q, 1, 0) + np.roll(Q, -1, 0)); P = Q.copy(); P[:, 1:-1] = .5 * Q[:, 1:-1] + .25 * (Q[:, :-2] + Q[:, 2:])
    d, i = tree.query(P.reshape(-1, 3), k=20); w = 1 / (d + .004) ** 2; w /= w.sum(1, keepdims=True); nn = unit((N[i] * w[..., None]).sum(1)).reshape(P.shape); DD = (D[i] * w[..., None]).sum(1); lift = np.where(np.arange(ns) == 0, .0055, .0035)[None, :, None]; P = P + nn * lift; rim = P[:, :1] - nn[:, :1] * .006 - [0, .004, 0]; P = np.concatenate([rim, P], 1); DD = DD.reshape(nt, ns, -1); DD = np.concatenate([DD[:, :1], DD], 1).reshape(-1, 22)
    return P.reshape(-1, 3), DD, grid(nt, ns + 1, 0, True)[:, ::-1], np.stack(np.broadcast_arrays((th * .08)[:, None], np.r_[0, np.linspace(0, .12, ns)][None]), 2).reshape(-1, 2)


def throat(m, rest):
    """the skin that shows in the neck's opening, from the breast up into the head: (points in the bind pose, which way they look, bones' shares, triangles). `rest`: the trunk a little drawn in, as the cloth felt it"""
    b = m.b; nx, y0, z0 = b.j('Neck'); k = y0 / 1.534; x, y, z = rest[:, 0], rest[:, 1], rest[:, 2]; low = np.interp(y, [y0 - .19 * k, y0 - .02 * k, y0 + .01 * k], [.060 * k, .098 * k, .115 * k])
    on = (m.cls == 1) & (y > y0 - .175 * k) & (y < y0 + .088 * k) & (np.abs(x) < low) & ((z > z0 - .040 * k) | (y > y0 - .020 * k)); T = m.T[on[m.T].all(1)]; u, new = np.unique(T, return_inverse=True); N = fast.normals(rest, m.T)
    return rest[u] - N[u] * (.0030 + .0045 * ss(y0 + .004 * k, y0 + .024 * k, y[u]))[:, None], N[u], m.D[u], new.reshape(-1, 3)      # (what goes up inside the head's own neck lies well within it)
