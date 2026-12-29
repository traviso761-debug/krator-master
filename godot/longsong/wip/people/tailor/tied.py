"""the graphics branch's cloth step (fast.frame) with one thing more in every sub-step: a tether.
A point tied so stays within its own reach of a place that rides with the body (where it lay when he stood with his arms out).
At the shoulder that reach is a few centimetres, at the cuff a hand and more, in the skirt it has none: so a sleeve hangs, slides back
and folds, and never leaves its arm"""
import env, numpy as np
from numba import njit
import fast
from fast import _air, _step, _hinges, _threads, _letgo, _self, _due, _pose, _middles, _touch, _limit, _calm, _lines, _wide, _live, _seek, _pairs, _quick, pad, ints, f32, NONE, BULGE, Net


@njit(fastmath=True, cache=True, error_model='numpy')
def _tie(x, w, idx, A0, dA, r, f):
    for k in range(len(idx)):
        i = idx[k]
        if w[i] == 0:
            continue
        a0 = A0[k, 0] + dA[k, 0] * f; a1 = A0[k, 1] + dA[k, 1] * f; a2 = A0[k, 2] + dA[k, 2] * f; d0 = x[i, 0] - a0; d1 = x[i, 1] - a1; d2 = x[i, 2] - a2; q = d0 * d0 + d1 * d1 + d2 * d2
        if q > r[k] * r[k]:
            q = r[k] / np.sqrt(q); x[i, 0] = a0 + d0 * q; x[i, 1] = a1 + d1 * q; x[i, 2] = a2 + d2 * q


@njit(fastmath=True, cache=True, error_model='numpy')
def _round(x, p, w, idx, side, up, fr, mu, J0, dJ, U0, dU, R, th, f, fs):
    """the arms, as three round bones each (shoulder, elbow, wrist, knuckles). A point of a sleeve knows on which side of its arm it was sewn (up, fr: how much above it, how much before it);
    found inside the arm it is let out on that side and on no other: so an arm never comes through its sleeve, however tight the elbow is closed"""
    z = f32(0); n = R.shape[1] - 1
    for _ in range(2):
        for a in range(len(idx)):
            i = idx[a]
            if w[i] == z:
                continue
            e = side[a]
            for k in range(3):
                a0 = J0[e, k, 0] + dJ[e, k, 0] * f; a1 = J0[e, k, 1] + dJ[e, k, 1] * f; a2 = J0[e, k, 2] + dJ[e, k, 2] * f
                u0 = J0[e, k + 1, 0] + dJ[e, k + 1, 0] * f - a0; u1 = J0[e, k + 1, 1] + dJ[e, k + 1, 1] * f - a1; u2 = J0[e, k + 1, 2] + dJ[e, k + 1, 2] * f - a2; ll = u0 * u0 + u1 * u1 + u2 * u2
                t = ((x[i, 0] - a0) * u0 + (x[i, 1] - a1) * u1 + (x[i, 2] - a2) * u2) / ll
                if t < z:
                    if k == 0:
                        continue                                            # (behind the shoulder's joint is the trunk's)
                    t = z
                t = min(t, f32(1)); q = t * n; j = min(int(q), n - 1); q -= j; r = R[k, j] * (f32(1) - q) + R[k, j + 1] * q + th
                d0 = x[i, 0] - a0 - u0 * t; d1 = x[i, 1] - a1 - u1 * t; d2 = x[i, 2] - a2 - u2 * t; dd = d0 * d0 + d1 * d1 + d2 * d2
                if dd >= r * r:
                    continue
                g0 = (U0[e, k, 0, 0] + dU[e, k, 0, 0] * f) * up[a] + (U0[e, k, 1, 0] + dU[e, k, 1, 0] * f) * fr[a]; g1 = (U0[e, k, 0, 1] + dU[e, k, 0, 1] * f) * up[a] + (U0[e, k, 1, 1] + dU[e, k, 1, 1] * f) * fr[a]; g2 = (U0[e, k, 0, 2] + dU[e, k, 0, 2] * f) * up[a] + (U0[e, k, 1, 2] + dU[e, k, 1, 2] * f) * fr[a]
                dg = d0 * g0 + d1 * g1 + d2 * g2; dist = np.sqrt(dd) + f32(1e-9)
                if dg > f32(.10) * dist:                                    # on its own side: straight out
                    m = r / dist - f32(1); b0 = d0 * m; b1 = d1 * m; b2 = d2 * m
                else:                                                       # across: out by its own side, not all at once
                    m = min(np.sqrt(max(z, dg * dg + r * r - dd)) - dg, f32(.006)); b0 = g0 * m; b1 = g1 * m; b2 = g2 * m
                x[i, 0] += b0; x[i, 1] += b1; x[i, 2] += b2
                push = np.sqrt(b0 * b0 + b1 * b1 + b2 * b2); lim = mu[i] * push
                if lim > z:                                                 # and it drags on the arm a little
                    s0 = (dJ[e, k, 0] * (f32(1) - t) + dJ[e, k + 1, 0] * t) * fs; s1 = (dJ[e, k, 1] * (f32(1) - t) + dJ[e, k + 1, 1] * t) * fs; s2 = (dJ[e, k, 2] * (f32(1) - t) + dJ[e, k + 1, 2] * t) * fs
                    t0 = x[i, 0] - p[i, 0] - s0; t1 = x[i, 1] - p[i, 1] - s1; t2 = x[i, 2] - p[i, 2] - s2; c = (t0 * b0 + t1 * b1 + t2 * b2) / (push * push + f32(1e-18)); t0 -= c * b0; t1 -= c * b1; t2 -= c * b2
                    tl = np.sqrt(t0 * t0 + t1 * t1 + t2 * t2) + f32(1e-15); c = f32(1) if tl <= lim else lim / tl; x[i, 0] -= t0 * c; x[i, 1] -= t1 * c; x[i, 2] -= t2 * c


@njit(fastmath=True, cache=True, error_model='numpy')
def _press(x, w, idx, o0, o2, e, under, over, most):
    """a hand on the lap lies on the cloth, not under it: what is found in the hand or just above it goes down to the hand's underside"""
    n = under.shape[1]
    for a in range(len(idx)):
        i = idx[a]
        if w[i] == 0:
            continue
        for h in range(2):
            j = int((x[i, 0] - o0[h]) / e); k = int((x[i, 2] - o2[h]) / e)
            if j < 0 or k < 0 or j >= n or k >= n or under[h, j, k] > 1e8:
                continue
            d = x[i, 1] - under[h, j, k] + f32(.003)
            if d > 0 and x[i, 1] < over[h, j, k] + f32(.045):
                x[i, 1] -= min(d, f32(most))


def print_of(B, T, n=48, e=.006):
    """what each hand covers, seen from above: (corner x, corner z, the cell, underside, upper side)"""
    o0, o2 = np.zeros(2, 'f4'), np.zeros(2, 'f4'); lo, hi = np.full((2, n, n), 1e9, 'f4'), np.full((2, n, n), -1e9, 'f4')
    for h in range(2):
        t = T[h]; P = B[t]; c = (B[np.unique(t)].min(0) + B[np.unique(t)].max(0)) / 2; o0[h], o2[h] = c[0] - n * e / 2, c[2] - n * e / 2
        for u, v in ((1 / 3, 1 / 3), (.05, .05), (.9, .05), (.05, .9), (.5, .5), (0, .5), (.5, 0)):
            Q = P[:, 0] * (1 - u - v) + P[:, 1] * u + P[:, 2] * v; j = ((Q[:, 0] - o0[h]) / e).astype(int); k = ((Q[:, 2] - o2[h]) / e).astype(int); m = (j >= 0) & (k >= 0) & (j < n) & (k < n); np.minimum.at(lo[h], (j[m], k[m]), Q[m, 1]); np.maximum.at(hi[h], (j[m], k[m]), Q[m, 1])
        for _ in range(2):      # (no holes in it, and a finger's breadth round it)
            for A, f, none in ((lo, np.minimum, 1e9), (hi, np.maximum, -1e9)):
                a = A[h]; b = a.copy(); b[1:] = f(b[1:], a[:-1]); b[:-1] = f(b[:-1], a[1:]); b[:, 1:] = f(b[:, 1:], a[:, :-1]); b[:, :-1] = f(b[:, :-1], a[:, 1:]); A[h] = np.where(np.abs(a) > 1e8, b, a)
    return o0, o2, f32(e), lo, hi


@njit(fastmath=True, cache=True, error_model='numpy')
def _frame(x, v, p, vb, F, w, E, Q, H, K, T, np_, nv, inv, sub, h, g, wind, rho, drag, lift, damp, vsmooth, vmax,
           pin, P0, dP, A, na, sth, S0, B, live, tick, vp, ring, bnp, bnv, cls, R, near, climbed, slk, ref, kin, due, close, todo,
           thick, mu, hold, gap, allow, loose, may, deep, let, thm, th_mid, tie, A0, dA, reach, si, side, up, fr, J0, dJ, U0, dU, Rr, hi_, h0, h2, he, hlo, hhi):
    n = len(x); dk = f32(np.exp(-damp * h)); hh = f32(h); ih = f32(1 / h); vm2 = f32(vmax * vmax); fs = f32(1 / sub); looked = 0; run = 0; z = f32(0)
    for i in range(n):
        j = near[i]
        for k in range(8):
            kin[i, k] = S0[j, k]
        if w[i] == z:
            slk[i, 0] = f32(1e9); slk[i, 1] = f32(1e9)
        elif hold[i] > z:
            slk[i, 0] = z; slk[i, 1] = z
    for s in range(1, sub + 1):
        f = f32(s / sub); tick += 1
        if s % 2 == 1:
            _air(x, v, T, wind[0], wind[1], wind[2], rho, drag, lift, F)
        _step(x, v, p, F, w, g, hh, dk, vm2)
        for k in range(len(pin)):
            i = pin[k]; x[i, 0] = P0[k, 0] + dP[k, 0] * f; x[i, 1] = P0[k, 1] + dP[k, 1] * f; x[i, 2] = P0[k, 2] + dP[k, 2] * f
        _hinges(x, H, K)
        _threads(x, E, Q)
        if let > 0:
            run += _letgo(x, E, Q, let, 24, loose, may)
        if na:
            _self(x, p, w, A, na, sth, .25, loose)
        if len(tie):
            _tie(x, w, tie, A0, dA, reach, f)
        _due(x, kin, ref, slk, f, due, close); _pose(S0, live, f, B)
        if th_mid > 0 and s % 2 == 0:
            _middles(x, w, T, near, B, vp, ring, th_mid, loose, slk, close, due)
        m = 0
        for i in range(n):
            todo[m] = i; m += due[i]
        looked += _touch(todo, m, x, p, near, tick, fs, S0, B, vp, ring, bnp, bnv, thick, mu, hold, gap, climbed, cls, allow, loose, deep, R, slk, ref, kin, thm)
        if len(si):
            _round(x, p, w, si, side, up, fr, mu, J0, dJ, U0, dU, Rr, f32(.006), f, fs)
        if len(hi_):
            _press(x, w, hi_, h0, h2, he, hlo, hhi, .0025)
        _limit(x, E, Q, 1.12)
        for i in range(n):
            for k in range(4):
                vb[i, k] = (x[i, k] - p[i, k]) * ih
        if vsmooth > 0:
            _calm(vb, v, np_, nv, inv, vsmooth)
        else:
            v[:] = vb
    return tick, looked, run


NO_HANDS = NONE[1], np.zeros(2, 'f4'), np.zeros(2, 'f4'), f32(1), np.zeros((2, 1, 1), 'f4'), np.zeros((2, 1, 1), 'f4')
NO_ARMS = NONE[1], NONE[1], NONE[0][:, 0], NONE[0][:, 0], np.zeros((2, 4, 3), 'f4'), np.zeros((2, 4, 3), 'f4'), np.zeros((2, 3, 2, 3), 'f4'), np.zeros((2, 3, 2, 3), 'f4'), np.zeros((3, 2), 'f4')


def frame(c, B0, B1, N0, N1, dt=1 / 60, sub=14, g=(0, -9.81, 0), wind=(0, 0, 0), drag=.18, lift=1.1, damp=.6, vsmooth=.035, vmax=26., self_on=True, pin=None, tie=None, arms=None, hands=None):
    """as fast.frame. arms: (points, whose arm, how much over it, how much before it, the joints at the beginning and at the end, the arms' axes over and before likewise, their radii). tie: (points, their places at the frame's beginning, at its end, how far each may be from there)"""
    if getattr(c, 'net', None) is None:
        c.net = Net(c)
    q = c.net; k = q.skin; h = dt / sub; q.stiff(c, h); al = ints(c.allow); o = np.array([0, 0, np.round(B0[:, 2].mean(), 1)])
    _lines(B0, B1, N0, N1, o, k.S0); _wide(k.S0, k.T, k.R); x = pad(c.x - o); v = pad(c.v); q.turn += 1; live = k.live[:_live(x, k.S0, k.used, k.S, k.live)]
    _seek(x, q.w, k.S0, live, k.cls, al, q.near, k.np_, k.nv, q.slk, q.turn, k.start, k.item, k.cell); na = 0
    if self_on:
        r = c.sth + min(c.ahead, .002 + .3 * _quick(v, .98) * dt); na = _pairs(x, r, q.xp, q.xi, q.start, q.item, q.cell, q.X, q.A)
        while na == len(q.A):
            q.A = np.zeros((2 * na, 2), 'i4'); na = _pairs(x, r, q.xp, q.xi, q.start, q.item, q.cell, q.X, q.A)
    f = lambda a: np.asarray(a, 'f4'); three = lambda t: (ints(t[0]), pad(t[1] - o), pad(t[2] - t[1])) if t is not None else (NONE[1], NONE[0], NONE[0]); tm = c.mid * c.thick.min(); q.loose[:] = c.loose
    q.tick, a, b = _frame(x, v, q.p, q.vb, q.F, q.w, q.E, q.Q, q.H, q.K, q.T, q.np_, q.nv, q.inv, sub, h, f(g), f(wind), 1.2 * c.air, drag, lift, damp, vsmooth, vmax, *three(pin), q.A, na, c.sth, k.S0, k.S, live, q.tick,
                          k.vp, k.ring, k.np_, k.nv, k.cls, k.R, q.near, q.climbed, q.slk, q.ref, q.kin, q.due, q.close, q.todo, f(c.thick), f(c.mu), f(c.hold), f(c.gap), al, q.loose, c.may, c.deep, c.let,
                          tm + BULGE if tm > 0 else 0., tm, *three(tie), f(tie[3]) if tie is not None else NONE[0][:, 0], *((ints(arms[0]), ints(arms[1]), f(arms[2]), f(arms[3]), f(arms[4] - o), f(arms[5] - arms[4]), f(arms[6]), f(arms[7] - arms[6]), f(arms[8])) if arms is not None else NO_ARMS), *((ints(hands[0]), f(hands[1] - o[0]), f(hands[2] - o[2]), hands[3], hands[4], hands[5]) if hands is not None else NO_HANDS))
    c.loose[:] = q.loose; c.x[:] = x[:, :3] + o; c.v[:] = v[:, :3]; q.did = (a, b); return na
