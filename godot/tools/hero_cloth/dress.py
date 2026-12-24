"""dress: put a set of garments on, one over the other, and run them through the hero's motion. Each garment is simulated on the
body with what lies under it in place of the skin it covers.

python dress.py <body.glb> <anims.glb> <gaits.npz> <out folder> <part> [scale]     part: idle | walks | runs | gusts
"""
import os
import sys
import time
import numpy as np
import fast
import herolib as H
import pattern as Pt
import solver as S
import stage as St

FPS = 60
GROW, DOWN, SETTLE = 40, 54, 40        # frames: the body grows into the clothes, arms come down, everything hangs


class Worn:
    def __init__(self, name, garment, cloth, under, hide):
        self.name, self.g, self.c, self.under, self.hide = name, garment, cloth, under, hide


class Gaits:
    def __init__(self, path):
        self.D = np.load(path)
        self.T = {g: float(self.D[g + '_T']) for g in ('stroll', 'walk', 'brisk', 'jog', 'run', 'idle')}
        self.len = {g: float(self.D[g + '_len']) for g in ('stroll', 'walk', 'brisk', 'jog', 'run')}; self.len['idle'] = 0.
        self.t0 = self.D['t0']; self.hips = [str(x) for x in self.D['joints']].index('Hips')

    def at(self, g, ph):
        q, r = self.D[g + '_q'], self.D[g + '_r']; n = len(q); x = (ph % 1.) * n; i = int(x) % n; j = (i + 1) % n; f = x - int(x)
        return H.slerp(q[i], q[j], f), r[i] * (1 - f) + r[j] * f

    def pose(self, a, b, w, pa, pb, z):
        q, r = self.at(a, pa)
        if w > 0:
            q2, r2 = self.at(b, pb); q = H.slerp(q, q2, w); r = r * (1 - w) + r2 * w
        t = self.t0.copy(); t[self.hips] = r + np.array([0, 0, z])
        return q, t


def timeline(st, G, part):
    """[(q, t, grow, dt, wind)] and the ranges to keep: {name: (first frame, frames a loop, frames of overlap)}"""
    F, keep = [], {}
    tq, tt = st.tpose(); still = (0., 0., 0.)
    for f in range(GROW + 1):
        F.append((tq, tt, .25 + .75 * float(Pt.ss(0, GROW, f)), 1 / FPS, still))
    q0, t0 = G.pose('idle', 'idle', 0, 0, 0, 0)
    for f in range(1, DOWN + 1):
        k = float(Pt.ss(0, 1, f / DOWN)); F.append((H.slerp(tq, q0, k), tt * (1 - k) + t0 * k, 1., 1 / FPS, still))
    F += [(q0, t0, 1., 1 / FPS, still)] * SETTLE
    if part in ('idle', 'gusts'):
        n = int(round(G.T['idle'] * FPS)); k = 60
        if part == 'idle':
            keep['idle'] = (len(F), n, k)
            for f in range(n + k):
                F.append((*G.pose('idle', 'idle', 0, f / n, 0, 0), 1., 1 / FPS, still))
        else:
            r = np.random.RandomState(5); on, off = 44, 58; a = len(F)
            for g in range(10):
                an = g * 2 * np.pi * .3819660 + .4; sp = 5.5 + 3.5 * r.rand()
                for f in range(on + off):
                    e = float(Pt.ss(0, 12, f) * (1 - Pt.ss(on - 10, on + 8, f))) * sp * (1 + .22 * np.sin(f * .55 + g))
                    F.append((*G.pose('idle', 'idle', 0, (g * 102 + f) / n, 0, 0), 1., 1 / FPS, (np.sin(an) * e, .1 * e, np.cos(an) * e)))
            keep['gusts'] = (a, len(F) - a, 0)
        return F, keep
    order = {'walks': ('stroll', 'walk', 'brisk'), 'runs': ('walk', 'jog', 'run')}[part]
    ph = 0.; z = 0.; cur = 'idle'
    for g in order:
        n = 56 if cur == 'idle' else 40
        for f in range(1, n + 1):
            w = float(Pt.ss(0, 1, f / n)); Ta = G.T[g] if cur == 'idle' else G.T[cur]
            ph += (1 / FPS) / (Ta * (1 - w) + G.T[g] * w)
            z += (G.len[cur] / G.T[cur] * (1 - w) + G.len[g] / G.T[g] * w) / FPS
            F.append((*G.pose(cur, g, w, 0 if cur == 'idle' else ph, ph, z), 1., 1 / FPS, still))
        K = int(round(G.T[g] * FPS)); dt = G.T[g] / K; k0 = int(np.ceil((1 - ph % 1.) * K)); ph0 = 1 - k0 / K; k = K // 2
        rounds = 1 if part == 'runs' and g == 'walk' else 4
        base = z - G.len[g] * ph0
        for f in range(k0 + rounds * K + k):
            ph = ph0 + f / K; z = base + G.len[g] * ph
            if f == k0 + (rounds - 1) * K and rounds > 1:
                keep[g] = (len(F), K, k)
            F.append((*G.pose(g, g, 0, ph, 0, z), 1., dt, still))
        cur = g
    return F, keep


TRUNK, UARM, HAND, THIGH_L, THIGH_R, FARM, CALF_L, CALF_R = 1, 2, 4, 8, 16, 32, 64, 128
ARM, LEG_L, LEG_R = UARM | FARM, THIGH_L | CALF_L, THIGH_R | CALF_R
LEGS = LEG_L | LEG_R


def classes(st):
    """What each skin point belongs to. A piece of cloth only ever feels the parts it is worn on: where two limbs pass close, the
    nearest skin can be the other limb's, and cloth pushed out of that one is pushed into its own: two legs, or the two halves of a bent
    arm. Round the joint itself it feels both halves."""
    j = st.b.joints; c = np.ones(len(j), 'i8')
    own = {'Arm': (UARM, UARM), 'ForeArm': (FARM, FARM), 'UpLeg': (THIGH_L, THIGH_R), 'Leg': (CALF_L, CALF_R), 'Foot': (CALF_L, CALF_R), 'ToeBase': (CALF_L, CALF_R)}
    for i, n in enumerate(j):
        for k, side in enumerate(('Left', 'Right')):
            if n.startswith(side):
                c[i] = HAND if 'Hand' in n else own.get(n[len(side):], (TRUNK, TRUNK))[k]
    return c[st.dom]


def belt(c, y, band, gap, hold):
    m = np.abs(c.x[:, 1] - y) < band
    c.hold[m] = hold; c.gap[m] = gap


def girdle(P, n=48):
    """a tied belt as the solver wants it: its middle, its axes (across, up, forward) and how far out it runs, by angle"""
    o = P.mean(0); up = np.linalg.svd(P - o, full_matrices=False)[2][2]; up = up * np.sign(up[1]); a = np.cross(up, [0, 0, 1.]); a /= np.linalg.norm(a); R = np.stack([a, up, np.cross(a, up)])
    q = (P - o) @ R.T; t = np.arctan2(q[:, 2], q[:, 0]); r = np.hypot(q[:, 0], q[:, 2]); at = np.arange(n) * 2 * np.pi / n; w = np.exp(-((np.angle(np.exp(1j * (at[:, None] - t[None]))) / .10) ** 2)) + 1e-9
    return o, R, (w @ r) / w.sum(1)


def bridged(g, iters, lift):
    """The cloth under a loose layer as that layer feels it: the folds bridged over, and lifted clear of their crests."""
    import scipy.sparse as sp
    e, _ = S.edges_of(g.T); n = g.n
    A = sp.coo_matrix((np.ones(2 * len(e)), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(n, n)).tocsr()
    A = sp.diags(.5 / np.maximum(1, np.asarray(A.sum(1)).ravel())) @ A + sp.diags(np.full(n, .5))

    def quick(V):
        X = fast.smoothed(V, np_, nv, iters); N = fast.normals(X, g.T); up = fast.crests(np.maximum(0, ((V - X) * N).sum(1)), np_, nv, iters // 2); return X + N * (up + lift)[:, None]

    def go(V):
        X = V
        for _ in range(iters):
            X = A @ X
        N = H.tri_normals(X, g.T); up = np.maximum(0, ((V - X) * N).sum(1))
        for _ in range(iters // 2):                                        # the crest near by, not only here
            up = np.maximum(up, A @ up)
        return X + N * (up + lift)[:, None]
    if S.OLD:
        return go
    np_, nv, _ = S.csr(n, e[:, 0], e[:, 1]); return quick


def run(st, worn, F, log=240, sub=14, cinch=None):
    pins = getattr(worn, 'pins', None); c = worn.c; lay = St.Layered(st, worn.under.g if worn.under else None, worn.hide); n = len(F) - 1
    U = worn.under.frames if worn.under else None
    over = bridged(worn.under.g, *worn.bridge) if getattr(worn, 'bridge', None) else (lambda V: V)
    out = np.zeros((len(F), worn.g.n, 3), 'f4')

    if U is not None:                                                        # while he grows into it, what is under it is on him already
        k = GROW + 2; M = st.mats(F[k][0], F[k][1]); X = U[k].astype('f8'); Ju, Wu = st.weights(X, B=st.verts(M))
        Xb = st.unskin(st.blend(M, Ju, Wu), X); i = St.near(st.P, Xb); ax, pt = st.axis[i], st.P[i]

    def body(f):
        q, t, g, _, _ = F[f]; M = st.mats(q, t); u = None                    # `pins` as it is when called
        if U is not None:
            k = float(Pt.ss(GROW + 4, GROW + 34, f)); Y = U[f].astype('f8')
            if k < 1:                                                       # first flat on the skin, then out to where it hangs
                A = st.blend(M, Ju, Wu); Z = pt + (ax - pt) * (1 - min(g, 1.)) + (Xb - pt) * (.12 + .88 * k)
                Z = np.einsum('ikl,il->ik', A[:, :, :3], Z) + A[:, :, 3]; Y = Z + (Y - Z) * k
            u = over(Y)
        return lay.at(st.verts(M, g), u) + ((pins(M),) if pins else (None,))
    X0, N0, p0 = body(0)
    cl = classes(st)
    col = S.Collider(lay.T, lay.n, np.r_[cl, worn.under.cls] if worn.under else cl)
    if p0 is not None:
        c.x[c.pin] = p0; c.w[c.pin] = 0
    c.attach(col, X0); out[0] = c.x; t0 = time.time(); worst = 0; over_belt = None
    for f in range(n):
        if f == GROW + DOWN + SETTLE - 4 and hasattr(worn, 'anchor'):
            worn.waist = np.flatnonzero(worn.anchor(c.x, X0, lay)); c.hold[worn.waist] = 1
        if f == GROW + DOWN + SETTLE - 4 and getattr(worn, 'tied', None):   # tied where he is told to be (regrade.py's truth): there in half a second
            c.pin, go, (over_belt, ring, low) = worn.tied; c.w[c.pin] = 0; c.hold[:] = 0; was, since = go(st.mats(F[f][0], F[f][1])) - c.x[c.pin], [0]

            def pins(M, go=go):
                since[0] += 1; return go(M) - was * (1 - float(Pt.ss(0, 30, since[0])))
            p0 = c.x[c.pin].copy()
        elif f == GROW + DOWN + SETTLE - 4 and (c.hold > 0).any():             # tied off: from here belts, cuffs and hems ride with the body
            tie = np.flatnonzero(c.hold > 0); M = st.mats(F[f][0], F[f][1]); trunk = np.isin(cl, (TRUNK,)); own = c.allow[tie] & ~HAND; J, W = None, None
            for k in np.unique(own):                                        # each to the part it is worn on: at rest a wrist hangs against the thigh
                m = own == k; j, w_ = st.weights(c.x[tie[m]], (cl & k) != 0, B=st.verts(M))
                if J is None:
                    J, W = np.zeros((len(tie), j.shape[1]), j.dtype), np.zeros((len(tie), w_.shape[1]))
                J[m], W[m] = j, w_
            mid = np.isin(tie, worn.waist) if hasattr(worn, 'waist') else np.zeros(len(tie), bool)
            if mid.any():
                J[mid], W[mid] = st.weights(c.x[tie[mid]], trunk, 24, st.verts(M))
            Xt = st.unskin(st.blend(M, J, W), c.x[tie]); c.pin = tie; c.w[tie] = 0; c.hold[:] = 0

            def pins(M, J=J, W=W, X=Xt):
                A = st.blend(M, J, W); return np.einsum('ikl,il->ik', A[:, :, :3], X) + A[:, :, 3]
            p0 = pins(M)
            if getattr(worn, 'bags', None) is not None:                     # what bags over the belt stays above it
                over_belt = np.setdiff1d(np.flatnonzero(worn.bags), tie); ring = np.flatnonzero(mid); low = worn.low[over_belt]; worn.ledge = over_belt, ring, low
        X1, N1, p1 = body(f + 1); early = f < GROW + 8; pre = f < GROW + DOWN + SETTLE; c.let = 0. if pre else 1.42; c.deep = .03 if early else .10
        k = c.frame(X0, X1, N0, N1, dt=F[f + 1][3], sub=12 if early else sub, g=(0, -9.81 * float(Pt.ss(GROW + 3, GROW + 16, f)), 0), damp=40. if early else 3. if pre else .7,
                    wind=F[f + 1][4], retree=True, vsmooth=.05 if pre else .03, pin=None if p0 is None else (c.pin, p0, p1),
                    ledge=None if over_belt is None else (over_belt, girdle(p0[ring]), girdle(p1[ring]), .010, low))
        if cinch and f == GROW + 2:
            worn.waist = cinch(c)
        X0, N0, p0 = X1, N1, p1
        out[f + 1] = c.x; st_ = c.stretch_stats(); worst = max(worst, st_[2]) if not pre else worst
        if (f + 1) % log == 0 or f == n - 1:
            print('  %-8s %4d/%d  %4.0fs  stretch 1/50/99%% %s  worst 99%% %.2f  contacts %d  fastest %.1f' % (worn.name, f + 1, n, time.time() - t0, st_, worst, k,
                  np.linalg.norm(c.v, axis=1).max()), flush=True)
    worn.frames = out
    return out


def cuffs(st, w, wide=1., half=.068, mid=1.415, band=.023, gap=.010, folds=7, past=.006, seed=4):
    """Both sleeves end round the wrists from the first moment, gathered into folds, and ride them. Left to slip on by itself while he
    grows into it, a sleeve cut longer than the arm runs out over the hand, and the thumb goes through its side. wide: how far the cuff is let out."""
    c, g = w.c, w.g; back = np.zeros(g.n, bool); back[g.of] = g.pid == 1; u, v = c.uvn.T; end = np.abs(u).max(); fore = (classes(st) & FARM) != 0
    M = st.mats(*st.tpose()); G = st.b.world(*st.tpose())[:, :3, 3]; B = st.verts(M); r_ = np.random.RandomState(seed); pins = []
    for s, side in ((1, 'Left'), (-1, 'Right')):
        el, wr = G[st.b.ix[side + 'ForeArm']], G[st.b.ix[side + 'Hand']]; ax = (wr - el) / np.linalg.norm(wr - el); up = np.array([0, 1., 0]); up -= ax * (up @ ax); up /= np.linalg.norm(up)
        to = np.cross(ax, up) * s; to *= np.sign(to[2]); e = end - u * s; m = np.flatnonzero((e < .17) & (v > 1.15)); e = e[m]           # to: forward, where the front panel lies
        near = np.abs((B - wr) @ ax - past + band / 2) < .014; at = B[near & (np.abs(B[:, 0] - wr[0]) < .1)]; mid_ = .5 * (at.max(0) + at.min(0)); o = wr + ax * ((mid_ - wr) @ ax) + up * ((mid_ - wr) @ up) + to * ((mid_ - wr) @ to)
        ry, rz = np.abs((at - o) @ up).max() + gap, np.abs((at - o) @ to).max() + gap; th = np.linspace(0, 2 * np.pi, 1441); wob = 1.1 * np.sin(th + 6 * r_.rand()) + .6 * np.sin(2 * th + 6 * r_.rand())
        f = (.5 + .5 * np.cos(folds * th + wob)) * (.75 + .25 * np.sin(2 * th + 6 * r_.rand())); lo, hi = 0., .03
        for _ in range(40):                                                 # as deep as takes up the cloth there is
            A = .5 * (lo + hi); y, z = (ry + A * f) * np.cos(th), (rz + A * f) * np.sin(th); long = np.r_[0, np.cumsum(np.hypot(np.diff(y), np.diff(z)))]
            lo, hi = (A, hi) if long[-1] < 4 * half * .985 * wide else (lo, A)
        a = .5 * np.clip((mid + half - v[m]) / (2 * half), 0, 1); a = np.where(back[m], 1 - a, a) * long[-1]
        Y = wr + ax * (past - e * .78)[:, None] + ((o - wr) @ up + np.interp(a, long, y))[:, None] * up + ((o - wr) @ to + np.interp(a, long, z))[:, None] * to
        k = 1 - Pt.ss(band, .16, e); c.x[m] = c.x[m] * (1 - k)[:, None] + Y * k[:, None]; i = m[e <= band]; J, W = st.weights(c.x[i], fore, B=B); pins.append((i, J, W, st.unskin(st.blend(M, J, W), c.x[i])))
        print('  %-5s cuff: %d points tied, wrist %.0f by %.0f mm, %d folds %.1f mm deep' % (side, len(i), 2000 * (ry - gap), 2000 * (rz - gap), folds, 1000 * A))
    c.pin, J, W, X = (np.concatenate(x) for x in zip(*pins)); w.pins = lambda M: (lambda A: np.einsum('ikl,il->ik', A[:, :, :3], X) + A[:, :, 3])(st.blend(M, J, W))


def izani(st, h=1., let_out=None):
    """The Izani guild factor's travelling clothes: slate wool braccae, a verdigris tunica, a sun-orange focale and its loose end.
    let_out(name, garment): where its points lie and its pattern as it is cut for another build (regrade.py); st.high: how high his skin's points are on
    the man the clothes were drawn for, by which the parts each is worn on are told."""
    b = st.b; y = getattr(st, 'high', st.P[:, 1]); W = []
    on = lambda *n: np.isin(st.dom, [b.ix[k] for k in n])

    def wear(name, g, hide, under=-1, **k):
        X, flat = (g.X, g.UVc) if let_out is None else let_out(name, g); c = S.Cloth(X, g.T, flat, **k); w = Worn(name, g, c, W[under] if W else None, hide)
        c.uvn = np.zeros((g.n, 2)); c.uvn[g.of] = g.UV; w.cls = np.full(g.n, TRUNK, 'i8'); c.allow[:] = TRUNK | LEGS; W.append(w)
        return w
    w = wear('braccae', Pt.braccae(h=.0130 * h), None, density=.26, bend=5e-6, thick=.004, self_thick=.0085 * h, friction=.2)
    w.c.mid = .6; w.c.air = .7
    side = np.zeros(w.g.n, 'i8')                                             # each leg of them on its own leg; the seam between on both
    np.bitwise_or.at(side, w.g.of, np.where(w.g.pid < 2, LEG_L, LEG_R))
    v = w.c.uvn[:, 1]; w.c.allow[:] = TRUNK | side; w.c.allow[v > .62] &= ~(CALF_L | CALF_R); w.c.allow[v < .43] &= ~(THIGH_L | THIGH_R | TRUNK); low = v < .80; w.cls[low] = np.where(side[low] & LEG_L, LEG_L, LEG_R)
    g = Pt.tunica(h=.0118 * h); uv = g.UVc.mean(1); end = np.abs(g.UV[:, 0]).max()
    dens = np.full(len(g.T), .23); bend = np.full(len(g.T), 3.9e-6)
    band = (uv[:, 1] < .580) | (np.abs(uv[:, 0]) > end - .030)                    # hem and cuffs are turned twice: heavier, stiffer
    dens[band] = .46; bend[band] = 4e-5; bend[np.abs(uv[:, 0]) > end - .030] = 9e-5
    w = wear('tunica', g, on('Hips', 'LeftUpLeg', 'RightUpLeg', 'LeftLeg', 'RightLeg') & (y < 1.03) & (y > .30),
             density=dens, bend=bend, thick=.0045, self_thick=.0078 * h, friction=.42)
    u, v = np.abs(w.c.uvn[:, 0]), w.c.uvn[:, 1]
    w.c.allow[(u > .09) & (v > 1.15)] = TRUNK | UARM; out = np.where(v > 1.2, u, 0.)          # along the sleeve; the skirt is as wide, but hangs on the legs
    w.c.allow[out > .36] = UARM; w.c.allow[out > .405] = ARM; w.c.allow[out > .545] = FARM; w.c.allow[out > .75] = FARM | HAND
    w.c.allow[(v < 1.0) & (u > .10)] |= HAND; w.c.air = .7                      # a hand at his side presses the skirt in, it does not go through it
    w.cls[out > .36] = ARM; w.c.may[:] = (out > .42) | (v < 1.05)                # a pinched sleeve or skirt may let go of the skin; never the shoulders, which carry it
    w.bags = (v > 1.045) & (v < 1.35) & (u < .36); w.low = (.75 - .30 * Pt.ss(.20, .30, u)) * (v - 1.045) - .002     # as low as it hangs when he stands or walks, and no lower
    m = (np.abs(w.c.uvn[w.c.E][:, :, 0]) > end - 1e-4).all(1); e = w.c.uvn[w.c.E[m]]
    cuffs(st, w, 1. if let_out is None else w.c.L[m].sum() / np.linalg.norm(e[:, 0] - e[:, 1], axis=1).sum())
    trunk = on('Hips', 'Spine', 'Spine1', 'Spine2', 'LeftShoulder', 'RightShoulder', 'LeftArm', 'RightArm', 'LeftForeArm', 'RightForeArm') & (y < 1.47)
    w = wear('focale', Pt.focale(h=.0112 * h), trunk, density=.17, bend=9e-6, thick=.005, self_thick=.0085 * h, friction=.45); w.c.air = .6

    u, k = w.c.uvn[:, 0], Pt.rolls(w.c.uvn[:, 0], w.c.uvn[:, 1])[1]; r_ = np.random.RandomState(3); n_ = len(Pt.FOLDS)

    def thread(A, B, at, skew, long):
        near = lambda S_, x_: S_[np.argmin(np.abs(u[S_] - x_))]
        w.c.tack(np.array([near(A, x_) for x_ in at]), np.array([near(B, x_ + s_) for x_, s_ in zip(at, skew)]), long)
    crest = [np.flatnonzero(np.abs(k - i) < .16) for i in range(n_)]                                     # tacked fold to fold, a little askew, so it stays in rolls and they twist
    for i in range(n_ - 2):
        d = np.linalg.norm(Pt.FOLDS[i + 2] - Pt.FOLDS[i]); at = np.arange(.03, .87, .062) + r_.uniform(-.012, .012, 14)[:len(np.arange(.03, .87, .062))]
        thread(crest[i], crest[i + 2], at, r_.uniform(-.03, .05, len(at)), d * 1.15 + .004)

    def nape(x, B, lay):                                                     # pinned to the tunic behind the neck, or every stride works it up his jaw
        from scipy.spatial import cKDTree
        return (cKDTree(B).query(x)[0] < .012) & (x[:, 2] < x[:, 2].min() + .115)
    w.anchor = nape
    w = wear('lacinia', Pt.lacinia(h=.0112 * h), trunk, under=1, density=.17, bend=9e-6, thick=.005, self_thick=.0085 * h, friction=.3); w.c.air = .35     # pleated, and behind him
    k = w.c.uvn[:, 0] / .26 * 6; y_ = -w.c.uvn[:, 1]
    for i in range(-3, 2):                                                   # its folds tacked too, closer at the top than at the hem
        A, B = np.flatnonzero(np.abs(k - i) < .16), np.flatnonzero(np.abs(k - i - 2) < .16); at = np.arange(.05, .56, .075); near = lambda S_, x_: S_[np.argmin(np.abs(y_[S_] - x_))]
        for x_ in at:
            w.c.tack(near(A, x_)[None], near(B, x_ + .02 * (i % 2))[None], .022 + .040 * float(Pt.ss(.05, .55, x_)))
    w.c.pin = w.g.verts(('E', 'top')); X0 = w.c.x[w.c.pin].copy(); i = b.ix['Spine2']
    w.bridge = (24, .004)
    w.pins = lambda M: X0 @ M[i, :3, :3].T + M[i, :3, 3]                      # sewn to the scarf, which rides the upper chest
    return W


# the ties: each returns the points tied round the waist. y: how high the belt lies, on the man the clothes were drawn for
def cinch_trousers(c, y=1.040):
    belt(c, y, .018, .005, .3); w = np.flatnonzero(c.hold > 0)
    v = c.uvn[:, 1]
    m = v < .300                                                            # tucked into the boot and tied there
    c.hold[m] = .3; c.gap[m] = np.where(v[m] > .245, .010, .007)
    c.thick[:] = np.maximum(c.thick, .016 * Pt.ss(.302, .318, v) * (1 - Pt.ss(.44, .53, v)))    # and hung over its rim, which is not simulated
    return w


def cinch_tunica(c, y=1.075):
    belt(c, y, .017, .008, .35); w = np.flatnonzero(c.hold > 0)
    m = np.abs(c.uvn[:, 0]) > np.abs(c.uvn[:, 0]).max() - .023              # tied at the wrist
    c.hold[m] = .22; c.gap[m] = .010
    return w


def main(body, anims, gaits, out, part, h=1.):
    st = St.Stage(body, anims); G = Gaits(gaits); F, keep = timeline(st, G, part); W = izani(st, h)
    print(part, len(F), 'frames', keep, flush=True)
    for w, c in zip(W, (cinch_trousers, cinch_tunica, None, None)):
        run(st, w, F, cinch=c)
    a = min(k[0] for k in keep.values()) - 30
    np.savez('%s/sim_%s.npz' % (out, part), keep=np.array([(k, *v) for k, v in keep.items()], dtype=object), start=a, tpose=GROW + 2,
             q=np.array([f[0] for f in F]), t=np.array([f[1] for f in F]),
             **{w.name: w.frames[a:] for w in W}, **{w.name + '_T': w.g.T for w in W}, **{w.name + '_tpose': w.frames[GROW + 2] for w in W})


if __name__ == '__main__':
    main(*sys.argv[1:6], *(float(x) for x in sys.argv[6:7]))
