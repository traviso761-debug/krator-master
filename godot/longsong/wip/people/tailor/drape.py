"""dress a body in a garment and let it hang: the palace's bodies, the graphics branch's solver"""
import env, os, sys, time
import numpy as np
import solver, fast, pattern, tied
from pattern import curve, ss, mirror, resample, length, Garment
from body import Man, JX

mf_unit = env.mf.unit
LIN = lambda h: tuple(((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (1, 3, 5))


def plane(x0, x1, z0, z1, y, d=.03):
    xs = np.arange(x0, x1 + d / 2, d); zs = np.arange(z0, z1 + d / 2, d); X, Z = np.meshgrid(xs, zs); n = len(xs); m = len(zs); P = np.stack([X.ravel(), np.full(n * m, y), Z.ravel()], 1)
    i = (np.arange(m - 1)[:, None] * n + np.arange(n - 1)[None]).ravel(); T = np.concatenate([np.stack([i, i + n, i + 1], 1), np.stack([i + 1, i + n, i + n + 1], 1)]); return P, T


def mitten(man, q):
    """a smooth hand for the cuff to slide over: rings from the wrist to past the knuckles, as wide as the palm"""
    b = man.b; w = b.j(q + 'Hand'); i = JX[q + 'Hand']; H = man.P[(man.cls == 4) & (man.D[:, i] > .6)]; ax = mf_unit(H.mean(0) - w); d = H - w; t = d @ ax; palm = (t > .02) & (t < .10); R = d[palm] - np.outer(t[palm], ax)
    _, V = np.linalg.eigh(R.T @ R); u, v = V[:, 2], V[:, 1]; u = mf_unit(u - ax * (u @ ax)); v = np.cross(ax, u); c = R.mean(0)
    hu, hv = np.percentile(np.abs((R - c) @ u), 82), max(np.percentile(np.abs((R - c) @ v), 82), .018); wr = np.linalg.norm(man.P[(man.cls == 2) & (np.linalg.norm(man.P - w, axis=1) < .05)] - w, axis=1); r0 = np.percentile(wr, 30)
    prof = [(-.03, r0 * 1.02, r0 * 1.02, 0.), (.0, r0 * 1.05, r0 * 1.0, .2), (.03, max(hu * .96, r0), max(hv, r0 * .85), .7), (.06, hu * 1.04, hv * 1.05, 1.), (.095, hu * 1.02, hv, 1.), (.125, hu * .86, hv * .85, 1.), (.15, hu * .55, hv * .6, 1.), (.165, hu * .1, hv * .1, 1.)]; n = 14; P, T = [], []
    for z, x, y, k in prof:
        for j in range(n):
            g = j / n * 2 * np.pi; P.append(w + ax * z + c * k + u * x * np.cos(g) + v * y * np.sin(g))
    for r in range(len(prof) - 1):
        for j in range(n):
            j1 = (j + 1) % n; T += [(r * n + j, r * n + j1, (r + 1) * n + j), (r * n + j1, (r + 1) * n + j1, (r + 1) * n + j)]
    P, T = np.array(P), np.array(T); N = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    if (N * (P[T].mean(1) - (w + ax * .06))).sum() < 0:
        T = T[:, ::-1]
    D = np.zeros((len(P), 22)); k = np.repeat([.0, .5, .9, 1, 1, 1, 1, 1], n); D[:, i] = k; D[:, JX[q + 'ForeArm']] = 1 - k; return P, T, D


def turn_to(u, v):
    """the least turn that brings u to v"""
    c = float(u @ v); a = np.cross(u, v); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]]); return np.eye(3) + K + K @ K / max(1 + c, 1e-6)


def arm_line(man):
    """the middle of the arm's flesh at elbow, wrist and knuckles, told in the bind pose (2 sides x 3); at the shoulder it is the joint"""
    if not hasattr(man, 'line'):
        b = man.b; man.line = np.zeros((2, 4, 3))
        for e, q in enumerate(('Left', 'Right')):
            P = [b.j(q + n) for n in ('Arm', 'ForeArm', 'Hand')]; u = mf_unit(P[2] - P[1]); man.line[e, 0] = P[0]; X = man.P[man.D[:, [JX[q + n] for n in ('Arm', 'ForeArm', 'Hand')]].sum(1) > .6]
            for k, at in ((1, P[1]), (2, P[2] - u * .012), (3, P[2] + u * .085)):
                h = mf_unit(u + mf_unit(P[1] - P[0])) if k == 1 else u; m_ = (np.abs((X - at) @ h) < .02) & (np.linalg.norm(X - at, axis=1) < .11); R = X[m_] - at; v = mf_unit(np.cross(h, [0, 1, 0])); w = np.cross(h, v); mid = lambda a: (np.percentile(a, 4) + np.percentile(a, 96)) / 2; man.line[e, k] = at + v * mid(R @ v) + w * mid(R @ w)
    return man.line


def arm_of(man, M):
    """both arms at a pose: their middle line (2, 4: shoulder elbow wrist knuckles) and each bone's own over, before and along (2, 3, 3). They turn with the shoulder and then only as far as the arm is led elsewhere:
    a sleeve does not wind itself round when the hand is turned over"""
    J_, U = np.zeros((2, 4, 3)), np.zeros((2, 3, 3, 3)); A, T = M; L = arm_line(man)
    for e, q in enumerate(('Left', 'Right')):
        for k, n in enumerate(('Arm', 'ForeArm', 'ForeArm', 'Hand')):
            i = JX[q + n]; J_[e, k] = A[i] @ L[e, k] + T[i]
        R = A[JX[q + 'Shoulder']]; u = R @ np.array([1. - 2 * e, 0, 0])
        for k in range(3):
            v = mf_unit(J_[e, k + 1] - J_[e, k]); R = turn_to(u, v) @ R; u = v; U[e, k] = np.stack([R @ [0, 1, 0], R @ [0, 0, 1], u])
    return J_, U


def man_arm(man, n=9):
    """how thick the arm is on its way (3 bones, n places): the upper arm is never seen and is taken thinner"""
    R = np.zeros((3, n)); L = arm_line(man)
    for e, q in enumerate(('Left', 'Right')):
        for k in range(3):
            m_ = man.D[:, JX[q + ('Arm', 'ForeArm', 'Hand')[k]]] > .4; X = man.P[m_]; u = L[e, k + 1] - L[e, k]; t = (X - L[e, k]) @ u / (u @ u); r = np.linalg.norm(X - L[e, k] - t[:, None] * u, axis=1)
            for i in range(n):
                a = (np.abs(t - i / (n - 1)) < .09) & (r < .10); R[k, i] += .5 * (np.percentile(r[a], 85) if a.sum() > 3 else (.045, .04, .04)[k])
    R[0] = np.minimum(R[0] * .86, .050); R[0, 0] = R[0, 1] = .040; R[1, 0] = R[0, -1] = min(R[0, -1], R[1, 1]); R[2] = np.interp(np.linspace(0, 1, n), [0, .25, .6, 1], [R[1, -1], .038, .044, .038]); return R


class Scene:
    """the body, the floor and what one sits on, as one moving mesh"""

    def __init__(s, man, seat=None, floor=True):
        s.m = man; n = len(man.P); side = man.at[JX['LeftArm']][0] * man.P[:, 0] > 0; s.T = [man.T]; s.cls = [np.where(man.cls == 1, 1, np.where(man.cls == 4, 0, np.where(side, 2, 4)))]; s.n = n
        for q, bit in (('Left', 2), ('Right', 4)):      # (the round of the shoulder is the trunk's too: what lies on the chest lies on it)
            near = np.linalg.norm(man.P - man.b.j(q + 'Arm'), axis=1) < .245; s.cls[0] = np.where(near, 1 | bit, s.cls[0])
        y = man.P[:, 1]; b = man.b; knee = b.j('LeftLeg')[1]; s.pad = np.where(man.cls == 1, .003 + .013 * ss(knee * .75, knee * .45, y) * (y < knee), .001); s.N0 = fast.normals(man.P, man.T)      # what is under the robe and round the feet: a shirt's thickness, and boots
        P = man.P.copy(); up = ss(b.j('Spine1')[1] - .05, b.j('Spine2')[1], y) * (man.cls == 1) * (y < b.j('Neck')[1]); P[:, 0] *= 1 - .055 * up; P[:, 2] = P[:, 2] + (man.core[:, 2] - P[:, 2]) * .07 * up
        for q in ('Left', 'Right'):
            r = np.linalg.norm(man.P - b.j(q + 'Arm') - [.02 if q == 'Left' else -.02, 0, 0], axis=1); f = (.24 * ss(.135, .055, r) * (man.D[:, [JX[q + n] for n in ('Arm', 'Shoulder')]].sum(1)))[:, None]; P += (man.core - P) * f
        rest = [P + s.N0 * s.pad[:, None]]; core = [man.core]; D = [man.D]; k = n
        for q, bit in (('Left', 2), ('Right', 4)):
            P, T, W = mitten(man, q); rest.append(P); core.append(np.repeat(b.j(q + 'Hand')[None], len(P), 0)); D.append(W); s.T.append(T + k); s.cls.append(np.full(len(P), bit)); k += len(P)
        s.rest, s.core, s.D = np.vstack(rest), np.vstack(core), np.vstack(D); s.k = k; s.still = np.zeros((0, 3)); s.boot = np.r_[y < knee * .3, np.zeros(k - n, bool)]
        for P, T in ([plane(-1.05, 1.05, -1.05, 1.05, 0.)] if floor else []) + (seat or []):
            s.T.append(T + s.k + len(s.still)); s.still = np.vstack([s.still, P]); s.cls.append(np.full(len(P), 8))
        s.T = np.vstack(s.T); s.cls = np.concatenate(s.cls); s.col = solver.Collider(s.T, len(s.cls), s.cls)

    def at(s, A, T, f=1.0):
        m = s.m; P = s.rest if f == 1 else s.core + (s.rest - s.core) * f; B = m.skin(A, T, P, s.D); B[s.boot, 1] = np.maximum(B[s.boot, 1], .004); B = np.vstack([B, s.still]); return B, fast.normals(B, s.T)


def robe(m, hem=.095, wide=.72, chest=.355, waist=.54, sleeve=.31, long=.815, vee=.150, neck=.080, blouse=.055, h=.018, belt=None, seed=7):
    """the monk's robe: one front, one back, the wide sleeves cut on; measures for a man of 1.83 m, let in or out by the body's own"""
    k = m.at[JX['Neck']][1] / 1.534; w = k * (1.0 if m.sex == 'm' else .97); ay = m.at[JX['LeftArm']][1]; sx = m.at[JX['LeftArm']][0]
    arm = sx + np.linalg.norm(m.b.j('LeftForeArm') - m.b.j('LeftArm')) + np.linalg.norm(m.b.j('LeftHand') - m.b.j('LeftForeArm'))      # to the wrist, straight out
    L = arm + (long - .737) * k; ny = ay + .098 * k; top_y = ay + .056 * k; by = belt if belt else m.belt; ns = (neck * w, ny); H = hem; out = {}
    lo = top_y - sleeve * k; pit = (chest * w, ay - .195 * k)
    for side, dn in (('F', vee * k), ('B', .010 * k)):
        R = [('neckR', np.array([(0, ns[1] - dn), ns]) if side == 'F' else curve([(0, ns[1] - dn), (.05 * w, ns[1] - dn * .8), ns])),
             ('topR', curve([ns, (sx + .012, ay + .070 * k), (.42 * w, top_y + .002), (L * .8, top_y), (L, top_y)])),
             ('cuffR', np.array([(L, top_y), (L, lo)])),
             ('underR', curve([(L, lo), (L - .06, lo - .004), (L - .20, lo + .006), (chest * w + .13, ay - .150 * k), (chest * w + .035, ay - .165 * k), pit])),
             ('sideR', curve([pit, (waist * w, by + .02), (waist * w + .030, by - .13), (.5 * (waist + wide) * w, by * .52), (wide * w, H + .016)])),
             ('hemR', curve([(wide * w, H + .016), (wide * w * .55, H + .004), (0, H)]))]
        seq = R + [(n[:-1] + 'L', mirror(c)) for n, c in R[::-1]]; out[side] = [(n, c[::-1]) for n, c in seq[::-1]]
    seams = [(('F', e + q), ('B', e + q), False) for e in ('top', 'under', 'side') for q in 'RL']
    side = resample(dict(out['F'])['sideR'][::-1] if False else dict(out['F'])['sideR'], 80); side = side[np.argsort(side[:, 1])]; top = resample(dict(out['F'])['topR'], 80); top = top[np.argsort(top[:, 0])]
    und = resample(dict(out['F'])['underR'], 80); und = und[np.argsort(und[:, 0])]

    def place(name, V):
        """round the body as wide as it is cut: an oval for the trunk, a flat oval for each sleeve, one led over into the other"""
        x, y = np.abs(V[:, 0]), V[:, 1]; wd = np.where(y < pit[1], np.interp(y, side[:, 1], side[:, 0]), chest * w); per = 4 * wd      # the round of it at this height
        b = np.clip(per * .135, .165 * k, .30 * k); a = np.sqrt(np.maximum(2 * (per / (2 * np.pi)) ** 2 - b * b, .02)); q = np.linspace(0, np.pi / 2, 60); rx, rz = np.sin(q), np.cos(q)
        t = np.clip(x / wd, 0, 1); th = np.zeros(len(x))
        for i in np.unique(np.round(a / b, 2)):      # (even steps along the oval)
            m_ = np.round(a / b, 2) == i; d = np.r_[0, np.cumsum(np.hypot(np.diff(i * rx), np.diff(rz)))]; th[m_] = np.interp(t[m_] * d[-1], d, q)
        dt = np.clip((np.interp(x, top[:, 0], top[:, 1]) - y) / (.17 * k), 0, 1); up = np.sqrt(np.maximum(0, 1 - (1 - dt) ** 2)); X0 = np.stack([a * np.sin(th), y + blouse * (1 - ss(by - .06, by + .16, y)), b * np.cos(th) * up], 1)
        hi, lw = np.interp(x, top[:, 0], top[:, 1]), np.interp(x, und[:, 0], und[:, 1]); s_ = np.maximum(hi - lw, .05); hd = np.minimum(.080 * k, s_ * .30); hh = np.sqrt(np.maximum(2 * (s_ / np.pi) ** 2 - hd * hd, 1e-4)); f = np.clip((hi - y) / s_, 0, 1) * np.pi
        X1 = np.stack([a.max() * 0 + chest * w * .80 + (x - chest * w * .95), ay + .075 * k - hh * (1 - np.cos(f)), hd * np.sin(f)], 1); m_ = (ss(chest * w - .07, chest * w + .09, x) * np.maximum(ss(pit[1] - .05, pit[1] + .03, y), ss(chest * w + .03, chest * w + .09, x) * (y > lo - .03)))[:, None]
        P = X0 + (X1 - X0) * m_; P[:, 0] *= np.sign(V[:, 0]); P[:, 2] *= 1 if name == 'F' else -1; return P
    g = Garment(out, seams, h, place, flip=('B',), seed=seed); g.place = place; g.out = out; g.k = k; g.w = w; g.L = L; g.top_y = top_y; g.lo = lo; g.by = by; g.vb = by - blouse; g.hem = H; g.ns = ns; g.pit = pit; g.blouse = blouse
    g.top_line = (top[:, 0], top[:, 1]); g.hem_line = (np.array([0, wide * w * .55, wide * w]), np.array([H, H + .004, H + .016])); g.side_line = (side[:, 1], side[:, 0]); g.V = np.zeros((g.n, 2)); g.V[g.of] = g.UV; g.back = np.zeros(g.n, bool); g.back[g.of[g.pid == 1]] = True; g.sleeve = ss(chest * w + .02, chest * w + .10, np.abs(g.V[:, 0])) * (g.V[:, 1] > pit[1] - .02); return g


def box(x0, x1, z0, z1, y0, y1, d=.03, r=.02):
    """a bench: its top and its front, the edge between them rounded"""
    n = max(2, int((x1 - x0) / d)); xs = np.linspace(x0, x1, n + 1); q = np.linspace(0, np.pi / 2, 4)
    prof = [(z, y1) for z in np.arange(z0, z1 - r, d)] + [(z1 - r + r * np.sin(a), y1 - r + r * np.cos(a)) for a in q] + [(z1, y) for y in np.arange(y1 - r - d, y0 - 1e-6, -d)]; m = len(prof)
    P = np.array([(x, y, z) for z, y in prof for x in xs]); w = n + 1; i = (np.arange(m - 1)[:, None] * w + np.arange(n)[None]).ravel(); return P, np.concatenate([np.stack([i, i + w, i + 1], 1), np.stack([i + 1, i + w, i + w + 1], 1)])


def round_seat(cx, cz, r, y0, y1, d=.03, e=.03):
    """a round cushion: its top and its side"""
    prof = [(a, y1) for a in np.arange(.02, r - e, d)] + [(r - e + e * np.sin(a), y1 - e + e * np.cos(a)) for a in np.linspace(0, np.pi / 2, 4)] + [(r, y) for y in np.arange(y1 - e - d, y0 - 1e-6, -d)]; n = 72; m = len(prof); t = np.arange(n) / n * 2 * np.pi
    P = np.array([(cx + a * np.sin(q), y, cz + a * np.cos(q)) for a, y in prof for q in t]); i = np.arange(m - 1)[:, None] * n; j = np.arange(n)[None]; k = (j + 1) % n; q = lambda a: a.ravel()
    return P, np.concatenate([np.stack([q(i + j), q(i + n + j), q(i + k)], 1), np.stack([q(i + k), q(i + n + j), q(i + n + k)], 1)])


def ridden(ride, M):
    """points that ride on several bones: each bone takes them along from where they lay (no blend is ever turned back: at a sharp knee that cannot be done)"""
    X, D, M0 = ride[:3]; G = np.einsum('jab,jcb->jac', M[0], M0[0]); return np.einsum('ij,jab,ib->ia', D, G, X, optimize=True) + D @ (M[1] - np.einsum('jab,jb->ja', G, M0[1]))


def iron(X, T, loop=True, hot=(48., 95.), rounds=5):
    """rows of cloth with the crumpled places pressed smooth: where neighbouring triangles fold sharply on one another the point goes to the middle of its neighbours, a few times over; and the whole a little smoother in time"""
    from scipy.ndimage import gaussian_filter1d
    from scipy.sparse import coo_matrix
    n = X.shape[1]; E = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); tri = np.tile(np.arange(len(T)), 3); lo, hi = E.min(1), E.max(1); k = lo.astype('i8') * n + hi; o = np.argsort(k, kind='stable'); k, tri, lo, hi = k[o], tri[o], lo[o], hi[o]; p = np.flatnonzero(k[1:] == k[:-1]); a, b, l, h = tri[p], tri[p + 1], lo[p], hi[p]
    rim = np.ones(n, bool); u, c = np.unique(k, return_counts=True); edge = u[c == 1]; e0, e1 = edge // n, edge % n; rim[:] = False; rim[e0] = rim[e1] = True
    W = coo_matrix((np.ones(2 * len(u)), (np.r_[u // n, u % n], np.r_[u % n, u // n])), (n, n)).tocsr(); R = coo_matrix((np.ones(2 * len(edge)), (np.r_[e0, e1], np.r_[e1, e0])), (n, n)).tocsr()      # (at the hem only along the hem)
    D = lambda M: M.multiply(1 / np.maximum(np.asarray(M.sum(1)).ravel(), 1)[:, None]).tocsr(); W, R = D(W), D(R); mode = 'wrap' if loop else 'nearest'
    if len(X) > 4:
        X = gaussian_filter1d(X, .8, axis=0, mode=mode)
    H = np.zeros((len(X), n))
    for i, x in enumerate(X):
        N = np.cross(x[T[:, 1]] - x[T[:, 0]], x[T[:, 2]] - x[T[:, 0]]); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12); f = np.degrees(np.arccos(np.clip((N[a] * N[b]).sum(1), -1, 1))); q = ss(hot[0], hot[1], f); np.maximum.at(H[i], l, q); np.maximum.at(H[i], h, q)
    for _ in range(2):
        H = np.maximum(H, (W @ H.T).T * 1.6)
    H = np.clip(H, 0, 1); H = gaussian_filter1d(H, 2., axis=0, mode=mode) if len(X) > 8 else H; Y = X.copy()
    for i in range(len(X)):
        y = Y[i]
        for _ in range(rounds):
            m = np.where(rim[:, None], R @ y, W @ y); y = y + (m - y) * (H[i] * .8)[:, None]
        Y[i] = y
    return Y


class Drape:
    def __init__(s, man, g, scene, **mat):
        s.m, s.g, s.sc = man, g, scene; o = dict(density=.44, bend=4e-5, compress=1.1e-3, thick=.0050, self_thick=.0090, friction=.38); o.update(mat)
        s.cl = c = solver.Cloth(g.X, g.T, g.UVc, **o); x = g.V[:, 0]; sl = g.sleeve > .02
        k = g.k; ax, y = np.abs(x), g.V[:, 1]; ay = man.at[JX['LeftArm']][1]; sx = man.at[JX['LeftArm']][0]; s.arm = (ax > sx + .01) & ((y > ay - .23 * k) | (g.sleeve > .5))      # what lies round an arm, and what hangs under it
        c.allow = np.where(g.sleeve > .5, 8, 1 | 8).astype('i8'); dy = np.clip((y - ay) / (.056 * k), -1.35, 1.); up = np.where(dy > 0, dy, dy / 1.35); si = np.flatnonzero(s.arm); s.over = up[si]; s.before = np.sqrt(np.maximum(0, 1 - up[si] ** 2)) * np.where(g.back[si], -1, 1); s.si = si; s.whose = np.where(x[si] > 0, 0, 1)
        c.deep = .10; c.let = 0.; c.mid = .5; s.w = c.w.copy()
        c.mu[g.sleeve > .02] = .12
        s.low = ~sl & (g.V[:, 1] < g.pit[1] - .10 * g.k); c.allow[s.low] = 1 | 2 | 4 | 8      # (from the ribs down the cloth gives way to an arm too)
        nx, ny = g.ns; ax = np.abs(x); s.nape = np.flatnonzero(((ax < nx) & (g.V[:, 1] > ny - .030) & g.back) | ((ax > nx - .004) & (ax < nx + .030) & (g.V[:, 1] > ny - .030)))      # the collar sits: at the nape and beside the neck
        s.belt = np.flatnonzero((np.abs(g.V[:, 1] - g.vb) < .021) & (g.sleeve < .5)); s.now = None; s.t = 0.; s.ms = 0.; s.pins = None
        s.ties = None; s.radii = man_arm(man); s.lie = np.flatnonzero(g.V[:, 1] < g.vb - .03); t = man.T; s.fingers = [t[(man.D[t][:, :, JX[q + 'Hand']] > .5).all(1)] for q in ('Left', 'Right')]

    def step(s, M1, frames=3, f=1.0, grip=None, **k):
        """to the pose M1 = (A, T) in so many sixtieths of a second. grip: (points, from, to): held by somebody's hands"""
        B1, N1 = s.sc.at(*M1, f); c = s.cl
        if s.now is None:
            s.now = (B1, N1); c.attach(s.sc.col, B1)
        B0, N0 = s.now; t = time.time(); M0 = getattr(s, 'M', M1); q, r = s.pins, s.ties; held = []
        if q is not None:
            held.append((q[0], q[1], ridden(q[2:], M1)))
        if grip is not None:
            held.append(grip)
        h = None if not held else [np.concatenate(a) for a in zip(*held)]; (J0, U0), (J1, U1) = arm_of(s.m, M0), arm_of(s.m, M1); R0, R1 = (None, None) if r is None else (s.led(M0, J0, U0), s.led(M1, J1, U1)); mix = lambda x, y, u: x + (y - x) * u
        hands = None if r is None or 'lap' not in r else (s.lie, *tied.print_of(B1, s.fingers))
        for i in range(frames):
            a, b = i / frames, (i + 1) / frames
            tied.frame(c, mix(B0, B1, a), mix(B0, B1, b), mix(N0, N1, a), mix(N0, N1, b), pin=None if h is None else (h[0], mix(h[1], h[2], a), mix(h[1], h[2], b)), tie=None if r is None else (r['i'], mix(R0, R1, a), mix(R0, R1, b), r['r']),
                       arms=(s.si, s.whose, s.over, s.before, mix(J0, J1, a), mix(J0, J1, b), mix(U0, U1, a)[:, :, :2], mix(U0, U1, b)[:, :, :2], s.radii * f), hands=hands, **k)
        s.now = (B1, N1); s.ms += time.time() - t; s.t += frames / 60; s.M = M1
        if q is not None:
            q[1] = held[0][2]

    def led(s, M, J_, U):
        """where the tied points are looked for: on the trunk as the skin goes, on the arms so far along the arm, and over or before it as they were"""
        r = s.ties; X = ridden(r['ride'], M); n = len(r['w'])      # (the first n of them are of the coat's upper part; the lap's come after)
        k, u, e, o, w = r['k'], r['u'], r['e'], r['o'], r['w']; L = J_[e, k] + (J_[e, k + 1] - J_[e, k]) * u[:, None]; f = np.where(k == 0, .5 * ss(.80, 1., u), .5 + .5 * ss(0, .20, u))[:, None, None]
        Y = L + np.einsum('ni,nia->na', o, U[e, 0] * (1 - f) + U[e, 1] * f); X[:n] += (Y - X[:n]) * w[:, None]
        if 'lap' in r:
            X = np.vstack([X, ridden(r['lap'], M)])
        return X

    def rides(s, idx, k=8, smooth=0, off=(), only=None, near=.01):
        """the bones these points ride on, by the skin nearest to each, and where they are now: what `ridden` wants"""
        from scipy.spatial import cKDTree
        m = s.m; q = np.flatnonzero(m.cls != 4 if only is None else only); B = s.now[0][:s.sc.n][q]; d, i = cKDTree(B).query(s.cl.x[idx], k=k); w = 1 / np.maximum(d, near) ** 2; w /= w.sum(1, keepdims=True); D = (m.D[q][i] * w[:, :, None]).sum(1)
        for a in ('Left', 'Right'):
            for frm, to in (('Hand', 'ForeArm'), ('ToeBase', 'Foot')):
                D[:, JX[a + to]] += D[:, JX[a + frm]]; D[:, JX[a + frm]] = 0
            if 'UpLeg' in off:
                D[:, JX['Hips']] += D[:, [JX[a + n] for n in ('UpLeg', 'Leg', 'Foot')]].sum(1)
            if 'Arm' in off:
                D[:, JX['Spine2']] += D[:, [JX[a + n] for n in ('Arm', 'ForeArm', 'Shoulder')]].sum(1)
        D[:, [JX[a + n] for a in ('Left', 'Right') for n in (('UpLeg', 'Leg', 'Foot') if 'UpLeg' in off else ()) + (('Arm', 'ForeArm', 'Shoulder') if 'Arm' in off else ())]] = 0
        if smooth:
            full = np.zeros((s.g.n, 24)); full[idx, :22] = D; D = np.concatenate([fast.smoothed(np.ascontiguousarray(full[:, j:j + 3]), s.cl.np_, s.cl.nv, smooth) for j in range(0, 24, 3)], 1)[idx, :22]
        return s.cl.x[idx].copy(), D / np.maximum(D.sum(1, keepdims=True), 1e-9), s.M, d[:, 0]

    def rides_of(s, X):
        """places near the waist that go with the trunk: (where they are now, their bones' shares, the pose)"""
        from scipy.spatial import cKDTree
        m = s.m; q = np.flatnonzero(m.cls == 1); d, i = cKDTree(s.girded[1][0][:s.sc.n][q]).query(X, k=24); D = m.D[q][i].mean(1)
        for a in ('Left', 'Right'):
            D[:, JX['Hips']] += D[:, [JX[a + n] for n in ('UpLeg', 'Leg', 'Foot', 'ToeBase')]].sum(1); D[:, JX['Spine2']] += D[:, [JX[a + n] for n in ('Arm', 'ForeArm', 'Shoulder', 'Hand')]].sum(1); D[:, [JX[a + n] for n in ('UpLeg', 'Leg', 'Foot', 'ToeBase', 'Arm', 'ForeArm', 'Shoulder', 'Hand')]] = 0
        return X.copy(), D / D.sum(1, keepdims=True), s.girded[2]

    def tie(s):
        """he stands with his arms out: from here on shoulder, breast and sleeves know their places"""
        g = s.g; x, y = np.abs(g.V[:, 0]), g.V[:, 1]; k = g.k; sx = s.m.at[JX['LeftArm']][0]; top = np.interp(x, *g.top_line); below = np.maximum(0, top - y) / k; out = np.clip((x - sx) / (g.L - sx), 0, 1)      # out: from the shoulder to the cuff
        r = np.where(x < g.pit[0], .035 + .10 * np.clip(below / .40, 0, 1) ** 1.5, .035 + .085 * out + 1.05 * below * ss(0, .25, out + below)); r = np.where(x < g.pit[0] + .02, np.maximum(r, .11 * ss(.10, .22, below) * ss(g.pit[0] - .12, g.pit[0], x)), r)
        idx = np.flatnonzero((g.V[:, 1] > g.vb + .02) & (s.cl.w > 0)); X, D, M, _ = s.rides(idx, smooth=6, off=('UpLeg',)); J_, U = arm_of(s.m, s.M); e = np.where(g.V[idx, 0] > 0, 0, 1); w = ss(sx - .02, sx + .08, x[idx]) * ss(g.pit[1] - .07 * k, g.pit[1] + .07 * k, y[idx])
        l0, l1 = (np.linalg.norm(J_[:, j + 1] - J_[:, j], axis=1)[e] for j in (0, 1)); a = np.einsum('na,na->n', X - J_[e, 0], U[e, 0, 2]); b = (a > l0).astype(int); u = np.where(b == 0, a / l0, (a - l0) / l1); at = J_[e, b] + (J_[e, b + 1] - J_[e, b]) * u[:, None]
        s.ties = {'i': idx, 'r': r[idx] * k, 'ride': (X, D, M), 'w': w, 'e': e, 'k': b, 'u': u, 'o': np.einsum('na,nia->ni', X - at, U[e, b])}

    def lap(s, near=.022, far=.10):
        """he has sat down: what lies on his thighs lies there, what hangs may stir. (Else every nod draws the skirt a little farther up.)"""
        g, t = s.g, dict(s.ties); idx = np.flatnonzero((g.V[:, 1] < g.vb - .03) & (s.cl.w > 0)); X, D, M, d = s.rides(idx, k=6, smooth=6, only=s.m.cls == 1, near=.006); n = len(t['w'])
        t['lap'] = (X, D, M); t['i'] = np.r_[t['i'][:n], idx]; t['r'] = np.r_[t['r'][:n], np.clip(near + 1.1 * np.maximum(0, d - .012), near, far)]; s.ties = t

    def girdle(s, y, each=.105):
        """where the band round the waist brings what it lies on: into even folds, at its own height and close to the body (each: how much cloth goes into a fold)"""
        c, g, i = s.cl, s.g, s.belt; B = s.now[0][:s.sc.n]; m_ = (s.m.cls == 1) & (np.abs(s.m.P[:, 1] - y) < .05); R = B[m_]; mid = (R.min(0) + R.max(0)) / 2; a = np.arctan2(R[:, 0] - mid[0], R[:, 2] - mid[2]); r = np.hypot(R[:, 0] - mid[0], R[:, 2] - mid[2])
        n = 72; k = ((a / (2 * np.pi) + 1) * n).astype(int) % n; h = np.array([r[k == j].max() if (k == j).any() else 0 for j in range(n)]); h = np.where(h == 0, h.max(), h)
        for _ in range(3):
            h = np.maximum(h, (np.roll(h, 1) + np.roll(h, -1)) / 2)
        th = (np.arange(n + 1) + .5) / n * 2 * np.pi; H = np.r_[h, h[0]] + .010; ring = np.stack([H * np.sin(th), H * np.cos(th)], 1); q = np.r_[0, np.cumsum(np.linalg.norm(np.diff(ring, axis=0), axis=1))]; P = q[-1]      # (its length, from the middle before him to his left)
        x = g.V[i, 0]; w = np.interp(g.V[i, 1], *g.side_line); u = x / w; at = np.where(g.back[i], P / 2 - u * P / 4, u * P / 4); fold = 2 * np.pi * x / each; over = 4 * w.mean() / P; high = min(.030, each / over / np.pi * 2 * np.sqrt(max(0, over * .93 - 1))); at = (at + .0045 * np.sin(2 * fold) - .5 * (q[1] - q[0])) % P
        o = np.stack([np.interp(at, q, ring[:, 0]), np.interp(at, q, ring[:, 1])], 1); e = o / np.linalg.norm(o, axis=1, keepdims=True); o = o + e * (high * (.5 - .5 * np.cos(fold)))[:, None]; s.ring = (mid, h, y); return np.stack([mid[0] + o[:, 0], y + g.V[i, 1] - g.vb, mid[2] + o[:, 1]], 1)

    def fix(s, idx):
        """from now on these ride with the trunk where they are"""
        X, D, M, _ = s.rides(idx, only=s.m.cls == 1, off=('UpLeg', 'Arm')); s.pins = [idx, X.copy(), X, D, M]; s.cl.w[idx] = 0; s.cl.v[idx] = 0

    def move(s, off):
        """he and all he wears, set down elsewhere"""
        s.cl.x += off; s.M = shifted(s.M, off); s.pins[1] = s.pins[1] + off

    def seat(s, sc):
        """another floor, another seat: the same body"""
        s.sc = sc; B, N = sc.at(*s.M); s.now = (B, N); s.cl.net = None; s.cl.attach(sc.col, B)

    def dress(s, to, log=print):
        """he grows into his clothes with his arms out, is girded, lowers his arms, and stands"""
        m = s.m; M0 = m.tpose(.02); s.shots = []; keep = lambda: s.shots.append((s.now[0][:s.sc.n].copy(), s.cl.x.copy())); mu = s.cl.mu.copy(); s.cl.mu[:] = .04      # (nothing catches while it goes on)
        for i in range(44):
            s.step(M0, 1, .45 + .55 * min(1, i / 34), g=(0, -9.81 * min(1, max(0, i - 22) / 20), 0), damp=40.)
        for i in range(24):
            s.step(M0, 1, damp=12.)
        keep()
        i0, x0, to_ = s.belt, s.cl.x[s.belt].copy(), s.girdle(s.g.by); s.cl.w[i0] = 0; s.cl.v[i0] = 0; at = lambda f: x0 + (to_ - x0) * smooth(f)
        for i in range(70):
            s.step(M0, 1, grip=(i0, at(i / 56), at((i + 1) / 56)), damp=10.)
        s.fix(np.union1d(s.belt, s.nape)); s.tie(); s.girded = (s.cl.x.copy(), s.now, s.M, s.ring); keep(); s.cl.mu[:] = mu
        for M in m.between(M0, to, 54):
            s.step(M, 1, damp=6.)
        for i in range(50):
            s.step(to, 1, damp=3.)
        for i in range(30):
            s.step(to, 1, damp=.8)
        keep(); log('dressed: %.1f s of cloth in %.1f s, threads drawn' % (s.t, s.ms), s.cl.stretch_stats())

    def state(s):
        c = s.cl; return c.x.copy(), c.v.copy(), s.M, None if s.pins is None else s.pins[1].copy(), s.sc, s.ties

    def back(s, q):
        c = s.cl; c.x[:], c.v[:] = q[0], q[1]; s.M = q[2]; s.ties = q[5]
        if q[3] is not None:
            s.pins[1] = q[3].copy()
        s.seat(q[4])

    def bench(s, seat=.40, n=84):
        """from his feet onto a bench (the movement `sit`, its first moment): he stands before it, brings his hands to where they will be, goes down and back, and the robe goes with him"""
        m, M1 = s.m, s.first('sit'); h, b = m.spot(M1, 'Hips'), m.spot(s.M, 'Hips'); s.move(np.array([h[0] - b[0], 0, h[2] + .43 - b[2]])); s.seat(Scene(m, seat=[box(h[0] - .46, h[0] + .46, h[2] - .34, h[2] + .19, 0., seat)], floor=True)); s.cl.allow[s.low] = 1 | 8
        for M in m.between(s.M, M1, n, ease=False, hips=lambda f: np.array([0, .10 * np.sin(np.pi * f) * (1 - f), .0]), late=lambda f, j: smooth(f / .5) if j in ARMS else smooth((f - .22) / .78), wide=.30, fore=.35):
            s.step(M, 1, damp=1.2)
        for i in range(40):
            s.step(M1, 1, damp=2.)
        s.lap(); return s.state()

    def floor(s, top=-.035, n=130):
        """from his feet down onto the floor, cross-legged (`cross`): he spreads the hem about him as he goes down, crosses his legs under it, and lets go"""
        m, g, M1 = s.m, s.g, s.first('cross'); h, b = m.spot(M1, 'Hips'), m.spot(s.M, 'Hips'); s.move(np.array([h[0] - b[0], 0, h[2] - b[2]])); M0 = s.M; s.seat(Scene(m, seat=[plane(-1.05, 1.05, -1.05, 1.05, top)], floor=False)); s.cl.allow[s.low] = 1 | 8
        i = np.flatnonzero((g.V[:, 1] < np.interp(np.abs(g.V[:, 0]), g.hem_line[0], g.hem_line[1]) + .012)); u = g.V[i, 0] / g.hem_line[0][-1]; a = np.where(g.back[i], np.pi - u * np.pi / 2, u * np.pi / 2); B = m.skin(*M1)[m.cls == 1]; B = B[B[:, 1] < .22]; lo, hi = np.percentile(B, 1, axis=0), np.percentile(B, 99, axis=0)
        ax, az = (hi[0] - lo[0]) / 2 + .05, (hi[2] - lo[2]) / 2 + .05; per = np.pi * (3 * (ax + az) - np.sqrt((3 * ax + az) * (ax + 3 * az))); k = min(1, 3.88 * g.hem_line[0][-1] / per); ax *= k; az *= k; X0 = s.cl.x[i].copy(); mid = (lo + hi) / 2; long = g.vb - g.hem - .06; s.ring_ = (ax, az, k)
        ring = np.stack([mid[0] + ax * np.sin(a), np.full(len(i), top + .006), mid[2] + az * np.cos(a)], 1); P = m.between(M0, M1, n, ease=False); w = s.cl.w[i].copy(); s.cl.w[i] = 0; s.cl.v[i] = 0; x0 = X0
        for q in range(n):
            f = (q + 1) / n; M = P[int(np.clip(round(smooth(f / .62) * (n - 1)), 0, n - 1))]; low, out = smooth(f / .62), smooth((f - .45) / .5); an, po = [], []      # (the hips are down before the feet go out)
            for S, e in (('Left', 1), ('Right', -1)):
                w0, w1 = m.spot(M0, S + 'Foot'), m.spot(M1, S + 'Foot'); under = np.array([h[0] + e * .075, w0[1] * (1 - low) + (w1[1] + .02) * low, h[2] + .02]); v = smooth(f / .30); c = w0 * (1 - v) + under * v; an.append(c * (1 - out) + w1 * out); k1 = m.spot(M1, S + 'Leg') - (m.spot(M1, S + 'UpLeg') + w1) / 2; po.append(mf_unit(np.array([e * (.15 + .55 * low), .1, 1.])) * (1 - out) + mf_unit(k1) * out)
            M2 = m.legs(M, an, po); e = smooth((f - .85) / .15); M = (M2[0] * (1 - e) + M1[0] * e, M2[1] * (1 - e) + M1[1] * e)      # (and at the last just as the movement has it)
            hip = m.spot(M, 'Hips'); belt = hip + [0, .08, 0]; x1 = X0 + (ring - X0) * smooth(f / .55); d = np.hypot(x1[:, 0] - belt[0], x1[:, 2] - belt[2]) - .15; x1[:, 1] = np.maximum(top + .006, np.maximum(x1[:, 1] * 0 + top + .006, belt[1] - np.sqrt(np.maximum(.01, long ** 2 - np.maximum(0, d) ** 2)))); s.step(M, 1, grip=(i, x0, x1), damp=1.6); x0 = x1
        s.cl.w[i] = w
        for q in range(46):
            s.step(M1, 1, damp=2.)
        s.lap(); return s.state()

    def first(s, name):
        A, T, *_ = s.m.rows(name); return A[0], T[0]

    def play(s, name, before=1.5, log=print):
        """a movement of the table, from the posture he is in: led over into it, a while of it first, then every row of it"""
        A, T, loop, went, fps = s.m.rows(name); n = len(A); t0 = time.time(); wind = (0, 0, -went / ((n - 1) / 20)) if loop else (0, 0, 0); c0 = s.t; c = s.cl; hip = np.array([s.m.spot((A[i], T[i]), 'Hips')[1] for i in range(n)])
        k = 0 if not loop or np.ptp(hip) > .25 else n - 1 if np.ptp(hip) > .12 else min(int(before * 20), n - 1); i0 = -k % (n - 1); to = (A[i0], T[i0]); c.allow[s.low] = 1 | 8 if 'lap' in s.ties else 1 | 2 | 4 | 8; c.net = None      # (seated, the hands lie on the cloth: it does not climb over them)
        for M in s.m.between(s.M, to, 44, wide=.30 if 'lap' in s.ties else .38):
            s.step(M, 1, damp=1.2)
        for i in range(12):
            s.step(to, 1, damp=2.)
        X, W = [], []
        for i in range(-k + 1, 0):
            s.step((A[i % (n - 1)], T[i % (n - 1)]), 3, wind=wind, damp=.7); W.append(c.x.copy())
        for i in range(n):
            if i or k:
                s.step((A[i], T[i]), 3, wind=wind, damp=.7)
            X.append(c.x.copy())
        X = np.array(X); gap = 100 * np.percentile(np.linalg.norm(X[-1] - X[0], axis=1), 95) if loop else 0
        if loop and k:      # (its end is led over into what came before its beginning: so the round closes without a jump)
            W = np.array(W[-24:] + [X[0]]); q = len(W); w = smooth(np.arange(1, q + 1) / q)[:, None, None]; X[-q:] = X[-q:] * (1 - w) + W * w
        X = iron(X, s.g.T, loop); log('  %-10s %3d rows, %.1f s of cloth in %.1f s, threads' % (name, n, s.t - c0, time.time() - t0), c.stretch_stats(), 'the round closed to %.1f cm%s' % (gap, '' if k else ', and is left open')); return X


def measure(m):
    if not hasattr(m, 't'):
        import contextlib, io
        with contextlib.redirect_stdout(io.StringIO()):
            m.t = env.mf.Tailor(m.b); m.g = env.mf.Drape(m.t.cage)
    m.belt = m.t.belt; return m


def shifted(M, d):
    return M[0], M[1] + np.asarray(d)


ARMS = {JX[q + p] for q in ('Left', 'Right') for p in ('Shoulder', 'Arm', 'ForeArm', 'Hand')}


def smooth(f):
    f = np.clip(f, 0, 1); return f * f * (3 - 2 * f)


CHAIR = ('sit', 'sit2', 'read', 'write', 'count', 'clap', 'weave', 'rub', 'sittalk', 'sitdrink', 'doze', 'hark')      # (the palace's movements by what he sits on)
LAP = ('cross', 'chant', 'horn', 'sup', 'gab', 'clapon', 'scribe', 'study', 'nod', 'listen')
postures = lambda n: 'chair' if n in CHAIR else 'lap' if n in LAP else 'feet'


if __name__ == '__main__':
    import look
    sex = sys.argv[1] if len(sys.argv) > 1 else 'm'; m = measure(Man(sex)); g = robe(m); print('robe', g.n, 'points', len(g.T), 'triangles'); saff, skin, dark = LIN('#d98a1f'), LIN('#b98560'), LIN('#6b2d22')
    A, T, loop, went, fps = m.rows('stand'); d = Drape(m, g, Scene(m)); d.dress((A[0], T[0])); q = d.state(); mid = (0, .93 * m.at[4][1] / 1.534, 0); col = np.repeat(np.array(saff)[None], g.n, 0); ims = []

    def pic(x, M, angles=(0, 60, 180), mid=mid, more=()):
        B, N = d.sc.at(*M); parts = [(B[:d.sc.n], m.seen()[0], skin), (B[:d.sc.n], m.seen()[1], dark), (x, g.T, col)] + ([(B, d.sc.T[(d.sc.T >= d.sc.k).all(1)], (.35, .33, .30))] if d.sc.k < len(B) else []); return [look.view(parts, a, mid=mid, size=(430, 640), span=2.0) for a in angles]
    ims += pic(d.cl.x, d.M)
    base = {'feet': q}
    for name in sys.argv[2:]:
        k = postures(name)
        if k not in base:
            d.back(q); base[k] = d.bench() if k == 'chair' else d.floor()
        d.back(base[k]); X = d.play(name); A, T, *_ = m.rows(name); np.savez(env.S + '/tailor/out/play_%s_%s.npz' % (sex, name), X=X.astype('f4'))
        for r in ((0, len(A) // 2, len(A) - 20) if name in ('prostrate', 'bow') else (0, len(A) // 2)):
            ims += pic(X[r], (A[r], T[r]))
    print(look.sheet(ims, env.S + '/tailor/out/robe_%s.jpg' % sex, 6))
