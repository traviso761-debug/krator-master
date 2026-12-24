"""fast: solver.py's frame, the same cloth in a fraction of the time. Cloth.frame() runs this; KRATOR_CLOTH=old runs the one it was measured by.

The steps, their order, the order of the threads in each and every constant are solver.py's. What is saved is work that changed nothing:
  the skin   most points hang clear of it. A point is measured against the skin once, and then not again until it has moved, against the
             skin point nearest it, by half of the room it had. The middle of a triangle is measured only if one of its corners may be that near
  the look   the nearest skin point is walked to from where it was, and a grid is searched for a nearer one, in place of a tree built and asked anew
  the glue   one compiled function runs a whole frame. The skin's place at each small step is worked out only where cloth is near it
  the size   single precision, about the body's own place, four numbers a point: a thread's two ends are one instruction each
One thread. Whole parts are run beside each other instead.
"""
import numpy as np
from numba import njit

KEEP = .5                                  # of the room a point had, how much it may move before it is measured again
BULGE = .0008                              # how far the skin may stand up between the corners of a triangle of cloth
FAR = .08                                  # solver.py's: farther than this from the nearest skin point there is nothing to test
CELL = .03
i32, f32 = np.int32, np.float32


# ------------------------------------------------------------------------------------------------------------------ the body, posed
@njit(fastmath=True, cache=True, error_model='numpy')
def lbs(M, P, J, W):
    """M (joints, 3 or 4, 4), four bones a point"""
    o = np.empty((len(P), 3))
    for i in range(len(P)):
        a = b = c = 0.
        for k in range(J.shape[1]):
            w = W[i, k]
            if w == 0:
                continue
            m = M[J[i, k]]
            a += w * (m[0, 0] * P[i, 0] + m[0, 1] * P[i, 1] + m[0, 2] * P[i, 2] + m[0, 3])
            b += w * (m[1, 0] * P[i, 0] + m[1, 1] * P[i, 1] + m[1, 2] * P[i, 2] + m[1, 3])
            c += w * (m[2, 0] * P[i, 0] + m[2, 1] * P[i, 1] + m[2, 2] * P[i, 2] + m[2, 3])
        o[i, 0] = a; o[i, 1] = b; o[i, 2] = c
    return o


@njit(fastmath=True, cache=True, error_model='numpy')
def carried(M, J, W, F, c, X):
    """The refit's own sum (cloth_pose.gdshaderinc): rest places X, laid on another body (X -> F X + c), then carried by their bones.
    Gives the places, and for each point the whole map it went by, X -> B X + t."""
    n = len(X); x = np.empty((n, 3)); B = np.empty((n, 3, 4))
    for i in range(n):
        for a in range(3):
            m0 = m1 = m2 = m3 = 0.
            for k in range(J.shape[1]):
                w = W[i, k]; m = M[J[i, k]]; m0 += w * m[a, 0]; m1 += w * m[a, 1]; m2 += w * m[a, 2]; m3 += w * m[a, 3]
            for b in range(3):
                B[i, a, b] = m0 * F[i, 0, b] + m1 * F[i, 1, b] + m2 * F[i, 2, b]
            B[i, a, 3] = m0 * c[i, 0] + m1 * c[i, 1] + m2 * c[i, 2] + m3
            x[i, a] = B[i, a, 0] * X[i, 0] + B[i, a, 1] * X[i, 1] + B[i, a, 2] * X[i, 2] + B[i, a, 3]
    return x, B


@njit(fastmath=True, cache=True, error_model='numpy')
def told(x, B, X, N, dp, dj, dw):
    """What a simulated frame x has that the refit has not, in the terms the refit starts from: how far each point's rest place is from X, and
    its two tangents (by the nets dw along dp, dj) from N."""
    n = len(x); o = np.empty((n, 9), np.float32)
    for i in range(n):
        a, b, c, d = B[i, 0, 0], B[i, 0, 1], B[i, 0, 2], B[i, 1, 0]; e, f, g, h, k = B[i, 1, 1], B[i, 1, 2], B[i, 2, 0], B[i, 2, 1], B[i, 2, 2]
        i00 = e * k - f * h; i01 = c * h - b * k; i02 = b * f - c * e; i10 = f * g - d * k; i11 = a * k - c * g; i12 = c * d - a * f; i20 = d * h - e * g; i21 = b * g - a * h; i22 = a * e - b * d
        s = 1. / (a * i00 + b * i10 + c * i20); u0 = x[i, 0] - B[i, 0, 3]; u1 = x[i, 1] - B[i, 1, 3]; u2 = x[i, 2] - B[i, 2, 3]
        o[i, 0] = s * (i00 * u0 + i01 * u1 + i02 * u2) - X[i, 0]; o[i, 1] = s * (i10 * u0 + i11 * u1 + i12 * u2) - X[i, 1]; o[i, 2] = s * (i20 * u0 + i21 * u1 + i22 * u2) - X[i, 2]
        for t in range(2):
            u0 = u1 = u2 = 0.
            for q in range(dp[i], dp[i + 1]):
                j = dj[q]; w = dw[q, t]; u0 += w * x[j, 0]; u1 += w * x[j, 1]; u2 += w * x[j, 2]
            o[i, 3 + 3 * t] = s * (i00 * u0 + i01 * u1 + i02 * u2) - N[i, t, 0]; o[i, 4 + 3 * t] = s * (i10 * u0 + i11 * u1 + i12 * u2) - N[i, t, 1]; o[i, 5 + 3 * t] = s * (i20 * u0 + i21 * u1 + i22 * u2) - N[i, t, 2]
    return o


@njit(fastmath=True, cache=True, error_model='numpy')
def turned(uv, rp, rc, shut, dp, src):
    """bake.tangents' two nets for a pattern uv (a triangle's corners, flat), the rounds of triangles being known (regrade.rounds): rp, rc a point's
    corners in order, shut 1 where they close; src, along dp, which corner tells of each neighbour, from which side, or -1: the point itself"""
    w = np.zeros((len(src), 2)); ph = np.zeros(64); la = np.zeros(64); lb = np.zeros(64)
    for i in range(len(rp) - 1):
        k0 = rp[i]; m = rp[i + 1] - k0; ph[0] = 0.
        if m == 0:
            continue
        for q in range(m):
            t = rc[k0 + q] // 3; k = rc[k0 + q] % 3; a = uv[t, k]; b = uv[t, (k + 1) % 3]; c = uv[t, (k + 2) % 3]
            p0 = b[0] - a[0]; p1 = b[1] - a[1]; q0 = c[0] - a[0]; q1 = c[1] - a[1]; la[q] = np.sqrt(p0 * p0 + p1 * p1); lb[q] = np.sqrt(q0 * q0 + q1 * q1)
            ph[q + 1] = ph[q] + np.arccos(min(1., max(-1., (p0 * q0 + p1 * q1) / (la[q] * lb[q] + 1e-15))))
        s = 2 * np.pi / ph[m] if shut[i] else 1.; m00 = m01 = m11 = 0.; a, b = dp[i], dp[i + 1]
        for e in range(a, b):
            if src[e] < 0:
                continue
            q = src[e] // 2; far = src[e] % 2; l = lb[q] if far else la[q]; u = ph[q + far] * s; x = l * np.cos(u); y = l * np.sin(u); g = 1 / max(1e-9, x * x + y * y); m00 += g * x * x; m01 += g * x * y; m11 += g * y * y; w[e, 0] = g * x; w[e, 1] = g * y
        m00 += 1e-6; m11 += 1e-6; d = 1 / (m00 * m11 - m01 * m01); t0 = t1 = 0.; me = -1
        for e in range(a, b):
            if src[e] < 0:
                me = e; continue
            x = w[e, 0]; y = w[e, 1]; w[e, 0] = d * (x * m11 - y * m01); w[e, 1] = d * (y * m00 - x * m01); t0 += w[e, 0]; t1 += w[e, 1]
        w[me, 0] = -t0; w[me, 1] = -t1
    return w


@njit(fastmath=True, cache=True, error_model='numpy')
def squeezed(x, T, Tuv, G, area, np_, nv):
    """bake.py's squeeze of the weave: how hard, along twice the angle it is squeezed at, a drawn point (np_, nv: the net of those). G: what turns
    a triangle's two sides into its slopes along the pattern, area: its size there"""
    n = len(np_) - 1; q = np.zeros((n, 3)); w = np.zeros(n)
    for t in range(len(T)):
        i, j, k = T[t]; c0 = c1 = c2 = 0.
        for a in range(3):
            p = x[j, a] - x[i, a]; r = x[k, a] - x[i, a]; u = p * G[t, 0, 0] + r * G[t, 1, 0]; v = p * G[t, 0, 1] + r * G[t, 1, 1]; c0 += u * u; c1 += u * v; c2 += v * v
        for a in range(3):
            j = Tuv[t, a]; w[j] += area[t]; q[j, 0] += area[t] * (c0 - 1); q[j, 1] += area[t] * c1; q[j, 2] += area[t] * (c2 - 1)
    for i in range(n):
        m = 1 / max(1e-12, w[i]); q[i, 0] *= m; q[i, 1] *= m; q[i, 2] *= m
    for _ in range(3):
        p_ = q.copy()
        for i in range(n):
            a, b = np_[i], np_[i + 1]
            if b > a:
                for c in range(3):
                    s = 0.
                    for k in range(a, b):
                        s += p_[nv[k], c]
                    q[i, c] = .5 * p_[i, c] + .5 * s / (b - a)
    o = np.empty((n, 2), np.float32)
    for i in range(n):
        mid = .5 * (q[i, 0] + q[i, 2]); dx = .5 * (q[i, 0] - q[i, 2]); dif = np.sqrt(dx * dx + q[i, 1] ** 2 + 1e-12); m = max(0., dif - mid) / dif; o[i, 0] = m * dx; o[i, 1] = m * q[i, 1]
    return o


@njit(fastmath=True, cache=True, error_model='numpy')
def lifts(A, way, need, free, np_, nv, hold, turns, give=.02):
    """regrade.lifted's sum: the least change of a cloth's average and shapes after which it is as far out as it needs to be at every moment, where a change
    counts and so does a difference between neighbours, `hold` times as much. A: the shapes' amounts at each moment, told so that each costs alike; way:
    (point, 3, moment) what a move gains; need: how far, which `free` or less says is no matter; np_, nv: its net, a neighbour that stays put a -1.
    Point by point, each from where its neighbours would have it: one push a moment, never a pull; give: how much of a push may stay owed"""
    m, V = need.shape; r = A.shape[1]; out = np.zeros((m, 3, r), f32); push = np.zeros((m, V), f32); own = np.empty(V, f32); hot = np.zeros(m, np.bool_); z = np.empty((3, r), f32)
    for v in range(V):
        own[v] = (A[v] * A[v]).sum() + 1e-12
    for i in range(m):
        hot[i] = need[i].max() > 0
    for turn in range(turns):
        for i_ in range(m):
            i = i_ if turn % 2 == 0 else m - 1 - i_; n = np_[i + 1] - np_[i]; q = f32(hold / (1 + hold * n)); z[:] = 0; some = hot[i]
            for e in range(np_[i], np_[i + 1]):
                j = nv[e]
                if j >= 0:
                    for c in range(3):
                        for k in range(r):
                            z[c, k] += out[j, c, k]
            if not some:
                for c in range(3):
                    for k in range(r):
                        some |= abs(z[c, k]) > 1e-7
                if not some:
                    continue
            for c in range(3):
                for k in range(r):
                    z[c, k] *= q
            for v in range(V):
                p = push[i, v]
                if p > 0:
                    for c in range(3):
                        t = p * way[i, c, v]
                        for k in range(r):
                            z[c, k] += t * A[v, k]
            for v in range(V):
                if need[i, v] <= free:
                    continue
                x = y = w = f32(0)
                for k in range(r):
                    x += A[v, k] * z[0, k]; y += A[v, k] * z[1, k]; w += A[v, k] * z[2, k]
                a = way[i, 0, v]; b = way[i, 1, v]; d = way[i, 2, v]; c_ = own[v] * (a * a + b * b + d * d) + f32(1e-12); p = f32(max(0., push[i, v] + (need[i, v] - x * a - y * b - w * d - give * c_ * push[i, v]) / (c_ * (1 + give)))); e_ = p - push[i, v]
                if e_ != 0:
                    push[i, v] = p; a *= e_; b *= e_; d *= e_
                    for k in range(r):
                        z[0, k] += a * A[v, k]; z[1, k] += b * A[v, k]; z[2, k] += d * A[v, k]
            out[i] = z
    return out


@njit(fastmath=True, cache=True, error_model='numpy')
def facing(x, f, y, N, reach):
    """for each of a few points the nearest of y, within reach, whose normal looks its way f, or -1"""
    o = np.full(len(x), -1)
    for i in range(len(x)):
        best = reach * reach
        for j in range(len(y)):
            a = y[j, 0] - x[i, 0]; b = y[j, 1] - x[i, 1]; c = y[j, 2] - x[i, 2]; d = a * a + b * b + c * c
            if d < best and N[j, 0] * f[i, 0] + N[j, 1] * f[i, 1] + N[j, 2] * f[i, 2] > .5:
                best = d; o[i] = j
    return o


@njit(fastmath=True, cache=True, error_model='numpy')
def cuts(x, T, want, pair):
    """the metres along which triangles cut others that they do not hang together with. pair: those that lie near each other, of which one has to be wanted"""
    o = 0.; e = np.empty((4, 3)); d = np.empty(3)
    for k in range(len(pair)):
        a = T[pair[k, 0]]; b = T[pair[k, 1]]; n = 0
        if not (want[pair[k, 0]] or want[pair[k, 1]]) or a[0] == b[0] or a[0] == b[1] or a[0] == b[2] or a[1] == b[0] or a[1] == b[1] or a[1] == b[2] or a[2] == b[0] or a[2] == b[1] or a[2] == b[2]:
            continue
        for side in range(2):                                               # the sides of each through the face of the other
            u, v = (a, b) if side == 0 else (b, a); p0 = x[v[0], 0]; p1 = x[v[0], 1]; p2 = x[v[0], 2]
            s0 = x[v[1], 0] - p0; s1 = x[v[1], 1] - p1; s2 = x[v[1], 2] - p2; t0 = x[v[2], 0] - p0; t1 = x[v[2], 1] - p1; t2 = x[v[2], 2] - p2
            n0 = s1 * t2 - s2 * t1; n1 = s2 * t0 - s0 * t2; n2 = s0 * t1 - s1 * t0; q = n0 * n0 + n1 * n1 + n2 * n2
            for i in range(3):
                d[i] = (x[u[i], 0] - p0) * n0 + (x[u[i], 1] - p1) * n1 + (x[u[i], 2] - p2) * n2
            if q < 1e-24 or (d[0] > 0) == (d[1] > 0) == (d[2] > 0):
                break
            for i in range(3):
                j = (i + 1) % 3
                if (d[i] > 0) != (d[j] > 0):
                    f = d[i] / (d[i] - d[j]); c0 = x[u[i], 0] + (x[u[j], 0] - x[u[i], 0]) * f; c1 = x[u[i], 1] + (x[u[j], 1] - x[u[i], 1]) * f; c2 = x[u[i], 2] + (x[u[j], 2] - x[u[i], 2]) * f
                    w0 = c0 - p0; w1 = c1 - p1; w2 = c2 - p2; g = ((w1 * t2 - w2 * t1) * n0 + (w2 * t0 - w0 * t2) * n1 + (w0 * t1 - w1 * t0) * n2) / q; h = ((s1 * w2 - s2 * w1) * n0 + (s2 * w0 - s0 * w2) * n1 + (s0 * w1 - s1 * w0) * n2) / q
                    if g >= 0 and h >= 0 and g + h <= 1 and n < 4:
                        e[n, 0] = c0; e[n, 1] = c1; e[n, 2] = c2; n += 1
        far = 0.
        for i in range(n):
            for j in range(i):
                far = max(far, (e[i, 0] - e[j, 0]) ** 2 + (e[i, 1] - e[j, 1]) ** 2 + (e[i, 2] - e[j, 2]) ** 2)
        o += np.sqrt(far)
    return o


@njit(fastmath=True, cache=True, error_model='numpy')
def normals(P, T):
    o = np.zeros((len(P), 3))
    for t in range(len(T)):
        a = T[t, 0]; b = T[t, 1]; c = T[t, 2]
        e0 = P[b, 0] - P[a, 0]; e1 = P[b, 1] - P[a, 1]; e2 = P[b, 2] - P[a, 2]; f0 = P[c, 0] - P[a, 0]; f1 = P[c, 1] - P[a, 1]; f2 = P[c, 2] - P[a, 2]
        x = e1 * f2 - e2 * f1; y = e2 * f0 - e0 * f2; z = e0 * f1 - e1 * f0
        for k in (a, b, c):
            o[k, 0] += x; o[k, 1] += y; o[k, 2] += z
    for i in range(len(P)):
        l = max(np.sqrt(o[i, 0] ** 2 + o[i, 1] ** 2 + o[i, 2] ** 2), 1e-12); o[i, 0] /= l; o[i, 1] /= l; o[i, 2] /= l
    return o


@njit(fastmath=True, cache=True, error_model='numpy')
def smoothed(X, np_, nv, times):
    """dress.bridged's net, applied `times` times: half of each point, half the mean of its neighbours"""
    a = X.copy(); b = np.empty_like(a)
    for _ in range(times):
        for i in range(len(a)):
            s0 = s1 = s2 = 0.; n = np_[i + 1] - np_[i]
            for k in range(np_[i], np_[i + 1]):
                j = nv[k]; s0 += a[j, 0]; s1 += a[j, 1]; s2 += a[j, 2]
            q = .5 / max(1, n); b[i, 0] = .5 * a[i, 0] + q * s0; b[i, 1] = .5 * a[i, 1] + q * s1; b[i, 2] = .5 * a[i, 2] + q * s2
        a, b = b, a
    return a


@njit(fastmath=True, cache=True, error_model='numpy')
def crests(u, np_, nv, times):
    a = u.copy(); b = np.empty_like(a)
    for _ in range(times):
        for i in range(len(a)):
            s = 0.; n = np_[i + 1] - np_[i]
            for k in range(np_[i], np_[i + 1]):
                s += a[nv[k]]
            b[i] = max(a[i], .5 * a[i] + .5 * s / max(1, n))
        a, b = b, a
    return a


# ---------------------------------------------------------------------------------------------------------------- the cloth of itself
@njit(fastmath=True, cache=True, error_model='numpy')
def _threads(x, E, Q):
    one = f32(1); tiny = f32(1e-20); z = f32(0)
    for k in range(len(E)):
        i = E[k, 0]; j = E[k, 1]
        a0 = x[i, 0]; a1 = x[i, 1]; a2 = x[i, 2]; a3 = x[i, 3]; b0 = x[j, 0]; b1 = x[j, 1]; b2 = x[j, 2]; b3 = x[j, 3]
        d0 = a0 - b0; d1 = a1 - b1; d2 = a2 - b2; d3 = a3 - b3
        C = one - Q[k, 0] / np.sqrt(d0 * d0 + d1 * d1 + d2 * d2 + tiny); s = C * (Q[k, 1] if C > z else Q[k, 2]); wi = Q[k, 3] * s; wj = Q[k, 4] * s
        x[i, 0] = a0 - wi * d0; x[i, 1] = a1 - wi * d1; x[i, 2] = a2 - wi * d2; x[i, 3] = a3 - wi * d3
        x[j, 0] = b0 + wj * d0; x[j, 1] = b1 + wj * d1; x[j, 2] = b2 + wj * d2; x[j, 3] = b3 + wj * d3


@njit(fastmath=True, cache=True, error_model='numpy')
def _hinges(x, H, Q):
    for k in range(len(H)):
        a = H[k, 0]; b = H[k, 1]; p = H[k, 2]; q = H[k, 3]; ka = Q[k, 0]; kb = Q[k, 1]; kp = Q[k, 2]; kq = Q[k, 3]; wa = Q[k, 4]; wb = Q[k, 5]; wp = Q[k, 6]; wq = Q[k, 7]
        a0 = x[a, 0]; a1 = x[a, 1]; a2 = x[a, 2]; a3 = x[a, 3]; b0 = x[b, 0]; b1 = x[b, 1]; b2 = x[b, 2]; b3 = x[b, 3]
        p0 = x[p, 0]; p1 = x[p, 1]; p2 = x[p, 2]; p3 = x[p, 3]; q0 = x[q, 0]; q1 = x[q, 1]; q2 = x[q, 2]; q3 = x[q, 3]
        e0 = ka * a0 + kb * b0 + kp * p0 + kq * q0; e1 = ka * a1 + kb * b1 + kp * p1 + kq * q1; e2 = ka * a2 + kb * b2 + kp * p2 + kq * q2; e3 = ka * a3 + kb * b3 + kp * p3 + kq * q3
        x[a, 0] = a0 - wa * e0; x[a, 1] = a1 - wa * e1; x[a, 2] = a2 - wa * e2; x[a, 3] = a3 - wa * e3
        x[b, 0] = b0 - wb * e0; x[b, 1] = b1 - wb * e1; x[b, 2] = b2 - wb * e2; x[b, 3] = b3 - wb * e3
        x[p, 0] = p0 - wp * e0; x[p, 1] = p1 - wp * e1; x[p, 2] = p2 - wp * e2; x[p, 3] = p3 - wp * e3
        x[q, 0] = q0 - wq * e0; x[q, 1] = q1 - wq * e1; x[q, 2] = q2 - wq * e2; x[q, 3] = q3 - wq * e3


@njit(fastmath=True, cache=True, error_model='numpy')
def _limit(x, E, Q, lim):
    l2 = f32(lim * lim); lim = f32(lim); z = f32(0)
    for k in range(len(E)):
        a = E[k, 0]; b = E[k, 1]; d0 = x[a, 0] - x[b, 0]; d1 = x[a, 1] - x[b, 1]; d2 = x[a, 2] - x[b, 2]; q = d0 * d0 + d1 * d1 + d2 * d2; L = Q[k, 0]
        if q > l2 * L * L:
            ws = Q[k, 3] + Q[k, 4]
            if ws == z:
                continue
            d = np.sqrt(q); s = (d - lim * L) / (d * ws); wa = s * Q[k, 3]; wb = s * Q[k, 4]
            x[a, 0] -= d0 * wa; x[a, 1] -= d1 * wa; x[a, 2] -= d2 * wa; x[b, 0] += d0 * wb; x[b, 1] += d1 * wb; x[b, 2] += d2 * wb


@njit(fastmath=True, cache=True, error_model='numpy')
def _letgo(x, E, Q, lim, n, loose, may):
    held = 0
    for i in range(len(loose)):
        if loose[i] > 0:
            loose[i] -= 1
    l2 = f32(lim * lim)
    for k in range(len(E)):
        a = E[k, 0]; b = E[k, 1]; d0 = x[a, 0] - x[b, 0]; d1 = x[a, 1] - x[b, 1]; d2 = x[a, 2] - x[b, 2]; L = Q[k, 0]
        if d0 * d0 + d1 * d1 + d2 * d2 > l2 * L * L:
            if may[a]:
                loose[a] = n; held += 1
            if may[b]:
                loose[b] = n; held += 1
    return held


@njit(fastmath=True, cache=True, error_model='numpy')
def _air(x, v, T, w0, w1, w2, rho, drag, lift, F):
    F[:] = 0; th = f32(1 / 3); c = f32(.25 * rho / 3); lift = f32(lift); drag = f32(drag); w0 = f32(w0); w1 = f32(w1); w2 = f32(w2); eps = f32(1e-15); still = f32(.15)
    for t in range(len(T)):
        a = T[t, 0]; b = T[t, 1]; d = T[t, 2]
        u0 = w0 - (v[a, 0] + v[b, 0] + v[d, 0]) * th; u1 = w1 - (v[a, 1] + v[b, 1] + v[d, 1]) * th; u2 = w2 - (v[a, 2] + v[b, 2] + v[d, 2]) * th
        e0 = x[b, 0] - x[a, 0]; e1 = x[b, 1] - x[a, 1]; e2 = x[b, 2] - x[a, 2]; f0 = x[d, 0] - x[a, 0]; f1 = x[d, 1] - x[a, 1]; f2 = x[d, 2] - x[a, 2]
        n0 = e1 * f2 - e2 * f1; n1 = e2 * f0 - e0 * f2; n2 = e0 * f1 - e1 * f0; A2 = np.sqrt(n0 * n0 + n1 * n1 + n2 * n2) + eps
        k = c * (np.sqrt(u0 * u0 + u1 * u1 + u2 * u2) + still); p = k * lift * (u0 * n0 + u1 * n1 + u2 * n2) / A2; k = k * drag * A2
        g0 = p * n0 + k * u0; g1 = p * n1 + k * u1; g2 = p * n2 + k * u2
        F[a, 0] += g0; F[a, 1] += g1; F[a, 2] += g2; F[b, 0] += g0; F[b, 1] += g1; F[b, 2] += g2; F[d, 0] += g0; F[d, 1] += g1; F[d, 2] += g2


@njit(fastmath=True, cache=True, error_model='numpy')
def _calm(v, o, np_, nv, inv, k):
    """each point's speed a little nearer its neighbours'"""
    k = f32(k); z = f32(0)
    for i in range(len(v)):
        s0 = z; s1 = z; s2 = z; s3 = z
        for a in range(np_[i], np_[i + 1]):
            j = nv[a]; s0 += v[j, 0]; s1 += v[j, 1]; s2 += v[j, 2]; s3 += v[j, 3]
        q = k * inv[i]; r = f32(1) - k
        o[i, 0] = r * v[i, 0] + q * s0; o[i, 1] = r * v[i, 1] + q * s1; o[i, 2] = r * v[i, 2] + q * s2; o[i, 3] = r * v[i, 3] + q * s3


@njit(fastmath=True, cache=True, error_model='numpy')
def _self(x, p, w, A, m, th, fr0, loose):
    th = f32(th); t2 = th * th; z = f32(0); half = f32(.5); fr0 = f32(fr0)
    for k in range(m):
        i = A[k, 0]; j = A[k, 1]
        d0 = x[i, 0] - x[j, 0]; d1 = x[i, 1] - x[j, 1]; d2 = x[i, 2] - x[j, 2]; q = d0 * d0 + d1 * d1 + d2 * d2
        if q >= t2 or q < f32(1e-14) or loose[i] + loose[j] > 0:
            continue
        ws = w[i] + w[j]
        if ws == z:
            continue
        d = np.sqrt(q); s = (th - d) / (d * ws); wi = w[i] * s; wj = w[j] * s; fr = z if w[i] == z or w[j] == z else fr0 * half
        r0 = ((x[i, 0] - p[i, 0]) - (x[j, 0] - p[j, 0])) * fr; r1 = ((x[i, 1] - p[i, 1]) - (x[j, 1] - p[j, 1])) * fr; r2 = ((x[i, 2] - p[i, 2]) - (x[j, 2] - p[j, 2])) * fr
        x[i, 0] += wi * d0 - r0; x[i, 1] += wi * d1 - r1; x[i, 2] += wi * d2 - r2; x[j, 0] -= wj * d0 - r0; x[j, 1] -= wj * d1 - r1; x[j, 2] -= wj * d2 - r2


@njit(fastmath=True, cache=True, error_model='numpy')
def _pairs(x, r, xp, xi, start, item, cell, X, A):
    """points nearer each other than r that are not near each other along the cloth, i < j: by upright columns r wide, each with the next four"""
    n = len(x); c = f32(1 / r); r2 = f32(r * r); lo0 = lo1 = f32(1e9); hi0 = hi1 = f32(-1e9); m = 0; rr = f32(r)
    for i in range(n):
        lo0 = min(lo0, x[i, 0]); hi0 = max(hi0, x[i, 0]); lo1 = min(lo1, x[i, 1]); hi1 = max(hi1, x[i, 1])
    n1 = int((hi1 - lo1) * c) + 3; nc = (int((hi0 - lo0) * c) + 3) * n1
    if nc + 2 > len(start):
        start = np.empty(nc + 2, i32)
    start[:nc + 2] = 0
    for i in range(n):
        q = (int((x[i, 0] - lo0) * c) + 1) * n1 + int((x[i, 1] - lo1) * c) + 1; cell[i] = q; start[q + 2] += 1
    for q in range(nc):
        start[q + 2] += start[q + 1]
    for i in range(n):
        q = cell[i]; a = start[q + 1]; item[a] = i; X[a, 0] = x[i, 0]; X[a, 1] = x[i, 1]; X[a, 2] = x[i, 2]; start[q + 1] = a + 1
    # now start[q] is where column q begins and start[q + 1] where it ends; a column and the one before it lie together
    for a in range(n):
        i = item[a]; q = cell[i]; x0 = X[a, 0]; x1 = X[a, 1]; x2 = X[a, 2]
        for part in range(2):
            u, e = (a + 1, start[q + 2]) if part == 0 else (start[q + n1 - 1], start[q + n1 + 2])      # the rest of its own column and the next one up; then the three beside
            for k in range(u, e):
                d2 = x2 - X[k, 2]
                if d2 > rr or d2 < -rr:
                    continue
                d0 = x0 - X[k, 0]; d1 = x1 - X[k, 1]
                if d0 * d0 + d1 * d1 + d2 * d2 <= r2:
                    b = item[k]; p, j = (i, b) if i < b else (b, i); l = xp[p]; h = xp[p + 1]; top = h
                    while l < h:                                            # its neighbours along the cloth, in order: halve until found
                        g = (l + h) >> 1
                        if xi[g] < j:
                            l = g + 1
                        else:
                            h = g
                    if not (l < top and xi[l] == j) and m < len(A):
                        A[m, 0] = p; A[m, 1] = j; m += 1
    return m


# --------------------------------------------------------------------------------------------------------------------- against the skin
@njit(fastmath=True, cache=True, error_model='numpy')
def _seek(x, w, B, used, cls, allow, near, np_, nv, slk, turn, start, item, cellof):
    """each point's nearest skin point as the frame begins: down from where it was, then anything nearer the grid knows of. Those within 5 cm are
    looked up every frame, the rest every fourth. A point whose nearest is another than before is to be measured again (slk 0)."""
    lo0 = lo1 = lo2 = f32(1e9); hi0 = hi1 = hi2 = f32(-1e9)
    for j in used:
        lo0 = min(lo0, B[j, 0]); lo1 = min(lo1, B[j, 1]); lo2 = min(lo2, B[j, 2]); hi0 = max(hi0, B[j, 0]); hi1 = max(hi1, B[j, 1]); hi2 = max(hi2, B[j, 2])
    c = f32(CELL); g = f32(1) / c; n0 = int((hi0 - lo0) * g) + 1; n1 = int((hi1 - lo1) * g) + 1; n2 = int((hi2 - lo2) * g) + 1
    nc = n0 * n1 * n2
    if nc + 2 > len(start):
        start = np.empty(nc + 2, i32)
    start[:nc + 2] = 0
    for a in range(len(used)):
        j = used[a]; q = (int((B[j, 0] - lo0) * g) * n1 + int((B[j, 1] - lo1) * g)) * n2 + int((B[j, 2] - lo2) * g); cellof[a] = q; start[q + 2] += 1
    for q in range(nc):
        start[q + 2] += start[q + 1]
    for a in range(len(used)):
        q = cellof[a]; item[start[q + 1]] = used[a]; start[q + 1] += 1      # and so start[q] is where cell q begins, start[q + 1] where it ends
    far = f32(FAR + .02)
    for i in range(len(x)):
        if w[i] == 0:
            continue
        X0 = x[i, 0]; X1 = x[i, 1]; X2 = x[i, 2]; j = near[i]; was = j; al = allow[i]
        bd = f32(1e9) if j < 0 else (X0 - B[j, 0]) ** 2 + (X1 - B[j, 1]) ** 2 + (X2 - B[j, 2]) ** 2
        if j >= 0:
            for _ in range(24):
                b = j
                for a in range(np_[j], np_[j + 1]):
                    m = nv[a]
                    if not (cls[m] & al):
                        continue
                    d = (X0 - B[m, 0]) ** 2 + (X1 - B[m, 1]) ** 2 + (X2 - B[m, 2]) ** 2
                    if d < bd:
                        bd = d; b = m
                if b == j:
                    break
                j = b
        if j < 0 or bd < f32(.0025) or (i + turn) & 3 == 0:
            r = np.sqrt(bd) if j >= 0 else f32(3)
            if j >= 0:
                r = min(r, far)
            a0 = max(0, int(np.floor((X0 - r - lo0) * g))); a1 = max(0, int(np.floor((X1 - r - lo1) * g))); a2 = max(0, int(np.floor((X2 - r - lo2) * g)))
            e0 = min(n0 - 1, int(np.floor((X0 + r - lo0) * g))); e1 = min(n1 - 1, int(np.floor((X1 + r - lo1) * g))); e2 = min(n2 - 1, int(np.floor((X2 + r - lo2) * g)))
            for u in range(a0, e0 + 1):
                p0 = max(f32(0), max(lo0 + u * c - X0, X0 - lo0 - (u + 1) * c)); p0 = p0 * p0
                if p0 >= bd:
                    continue
                for v in range(a1, e1 + 1):
                    p1 = max(f32(0), max(lo1 + v * c - X1, X1 - lo1 - (v + 1) * c)); p1 = p0 + p1 * p1
                    if p1 >= bd:
                        continue
                    row = (u * n1 + v) * n2
                    if start[row + a2] == start[row + e2 + 1]:
                        continue
                    for h in range(a2, e2 + 1):
                        s0 = start[row + h]; s1 = start[row + h + 1]
                        if s0 == s1:
                            continue
                        p2 = max(f32(0), max(lo2 + h * c - X2, X2 - lo2 - (h + 1) * c))
                        if p1 + p2 * p2 >= bd:
                            continue
                        for a in range(s0, s1):
                            m = item[a]; d = (X0 - B[m, 0]) ** 2 + (X1 - B[m, 1]) ** 2 + (X2 - B[m, 2]) ** 2
                            if d < bd and cls[m] & al:
                                bd = d; j = m
        if j != was:
            near[i] = j; slk[i, 0] = 0; slk[i, 1] = 0


@njit(fastmath=True, cache=True, error_model='numpy')
def _pose(S0, live, f, S):
    """where the skin is, and which way it faces, at f of the frame. S0: place, way to go, normal, its change; S: place, normal"""
    for a in range(len(live)):
        v = live[a]
        for k in range(4):
            S[v, k] = S0[v, k] + S0[v, 4 + k] * f
        for k in range(4):
            S[v, 4 + k] = S0[v, 8 + k] + S0[v, 12 + k] * f


@njit(fastmath=True, cache=True, error_model='numpy')
def _wide(S0, T, R):
    """R: no place on the triangles round a skin point is farther than this from one of their corners. Measured every frame: he grows into his clothes"""
    R[:] = 0
    for t in range(len(T)):
        a, b, c = T[t]; m = f32(0)
        for i, j in ((a, b), (b, c), (c, a)):
            d0 = S0[i, 0] - S0[j, 0]; d1 = S0[i, 1] - S0[j, 1]; d2 = S0[i, 2] - S0[j, 2]; m = max(m, d0 * d0 + d1 * d1 + d2 * d2)
        m = f32(.79) * np.sqrt(m); R[a] = max(R[a], m); R[b] = max(R[b], m); R[c] = max(R[c], m)


@njit(fastmath=True, cache=True, error_model='numpy')
def _live(x, S0, used, S, live):
    """the skin points that this cloth can meet in this frame; the others are put out of its way"""
    lo0 = lo1 = lo2 = f32(1e9); hi0 = hi1 = hi2 = f32(-1e9); m = 0; r = f32(FAR + .03)
    for i in range(len(x)):
        lo0 = min(lo0, x[i, 0]); lo1 = min(lo1, x[i, 1]); lo2 = min(lo2, x[i, 2]); hi0 = max(hi0, x[i, 0]); hi1 = max(hi1, x[i, 1]); hi2 = max(hi2, x[i, 2])
    lo0 -= r; lo1 -= r; lo2 -= r; hi0 += r; hi1 += r; hi2 += r
    for a in range(len(used)):
        v = used[a]
        if lo0 < S0[v, 0] < hi0 and lo1 < S0[v, 1] < hi1 and lo2 < S0[v, 2] < hi2:
            live[m] = v; m += 1
        else:
            S[v, 0] = f32(1e6)
    return m


@njit(fastmath=True, inline='always', error_model='numpy')
def _fan(j, X0, X1, X2, B, vp, ring):
    """the closest place to X on the triangles round skin point j (solver._closest, with j their first corner): how far (squared), then which
    triangle and where in it"""
    one = f32(1); z = f32(0); tiny = f32(1e-30)
    J0 = B[j, 0]; J1 = B[j, 1]; J2 = B[j, 2]; r0 = X0 - J0; r1 = X1 - J1; r2 = X2 - J2
    best = f32(1e9); at = -1; bv = z; bs = z
    for a in range(vp[j], vp[j + 1]):
        k = ring[a, 0]; l = ring[a, 1]
        e0 = B[k, 0] - J0; e1 = B[k, 1] - J1; e2 = B[k, 2] - J2; g0 = B[l, 0] - J0; g1 = B[l, 1] - J1; g2 = B[l, 2] - J2
        d1 = e0 * r0 + e1 * r1 + e2 * r2; d2 = g0 * r0 + g1 * r1 + g2 * r2
        if d1 <= z and d2 <= z:
            v = z; t = z
        else:
            ee = e0 * e0 + e1 * e1 + e2 * e2; eg = e0 * g0 + e1 * g1 + e2 * g2; gg = g0 * g0 + g1 * g1 + g2 * g2
            d3 = d1 - ee; d4 = d2 - eg; d5 = d1 - eg; d6 = d2 - gg; vc = d1 * d4 - d3 * d2
            if d3 >= z and d4 <= d3:
                v = one; t = z
            elif vc <= z and d1 >= z and d3 <= z:
                v = d1 / (d1 - d3 + tiny); t = z
            elif d6 >= z and d5 <= d6:
                v = z; t = one
            else:
                vb = d5 * d2 - d1 * d6
                if vb <= z and d2 >= z and d6 <= z:
                    v = z; t = d2 / (d2 - d6 + tiny)
                else:
                    va = d3 * d6 - d5 * d4
                    if va <= z and (d4 - d3) >= z and (d5 - d6) >= z:
                        t = (d4 - d3) / ((d4 - d3) + (d5 - d6) + tiny); v = one - t
                    else:
                        q = one / (va + vb + vc); v = vb * q; t = vc * q
        c0 = r0 - v * e0 - t * g0; c1 = r1 - v * e1 - t * g1; c2 = r2 - v * e2 - t * g2; d = c0 * c0 + c1 * c1 + c2 * c2
        if d < best:
            best = d; at = a; bv = v; bs = t
    return best, at, bv, bs


@njit(fastmath=True, cache=True, error_model='numpy')
def _middles(x, w, T, near, B, vp, ring, th, loose, slk, close, due):
    """solver._body_mid, for those triangles that have a corner which may be near enough"""
    n = 0; third = f32(1 / 3); th = f32(th)
    for k in range(len(T)):
        a = T[k, 0]; b = T[k, 1]; c = T[k, 2]
        if not (close[a] or close[b] or close[c]):
            continue
        if loose[a] + loose[b] + loose[c] > 0 or w[a] == 0 or w[b] == 0 or w[c] == 0:
            continue
        X0 = (x[a, 0] + x[b, 0] + x[c, 0]) * third; X1 = (x[a, 1] + x[b, 1] + x[c, 1]) * third; X2 = (x[a, 2] + x[b, 2] + x[c, 2]) * third
        j = near[a]; bd = f32(1e9)
        for v in (a, b, c):
            m = near[v]; d = (X0 - B[m, 0]) ** 2 + (X1 - B[m, 1]) ** 2 + (X2 - B[m, 2]) ** 2
            if d < bd:
                bd = d; j = m
        best, at, v, t = _fan(j, X0, X1, X2, B, vp, ring)
        if at < 0 or best > f32(.0025):
            continue
        k_ = ring[at, 0]; l = ring[at, 1]; u = f32(1) - v - t
        n0 = u * B[j, 4] + v * B[k_, 4] + t * B[l, 4]; n1 = u * B[j, 5] + v * B[k_, 5] + t * B[l, 5]; n2 = u * B[j, 6] + v * B[k_, 6] + t * B[l, 6]
        ln = np.sqrt(n0 * n0 + n1 * n1 + n2 * n2) + f32(1e-12); n0 /= ln; n1 /= ln; n2 /= ln
        sd = (X0 - u * B[j, 0] - v * B[k_, 0] - t * B[l, 0]) * n0 + (X1 - u * B[j, 1] - v * B[k_, 1] - t * B[l, 1]) * n1 + (X2 - u * B[j, 2] - v * B[k_, 2] - t * B[l, 2]) * n2
        if sd >= th or (sd < 0 and sd * sd < f32(.3) * best):
            continue
        p = th - sd; n += 1
        for v_ in (a, b, c):
            x[v_, 0] += n0 * p; x[v_, 1] += n1 * p; x[v_, 2] += n2 * p; slk[v_, 0] = 0; slk[v_, 1] = 0; due[v_] = 1
    return n


@njit(fastmath=True, cache=True, error_model='numpy')
def _touch(todo, m, x, p, near, s, fs, S0, B, vp, ring, np_, nv, thick, mu, hold, gap, climbed, cls, allow, loose, deep, R, slk, ref, kin, thm):
    """solver._body for the points in todo, and how much room each has left"""
    z = f32(0); keep = f32(KEEP); deep = f32(deep); far2 = f32(FAR * FAR); thm = f32(thm); n = 0
    for a_ in range(m):
        i = todo[a_]
        if loose[i] > 0:
            continue
        j = near[i]; X0 = x[i, 0]; X1 = x[i, 1]; X2 = x[i, 2]; th = thick[i]; held = hold[i] > z
        bd = (X0 - B[j, 0]) ** 2 + (X1 - B[j, 1]) ** 2 + (X2 - B[j, 2]) ** 2
        if s - climbed[i] >= 3:
            climbed[i] = s; was = j
            for _ in range(6):
                b = j
                for a in range(np_[j], np_[j + 1]):
                    q = nv[a]
                    if not (cls[q] & allow[i]):
                        continue
                    d = (X0 - B[q, 0]) ** 2 + (X1 - B[q, 1]) ** 2 + (X2 - B[q, 2]) ** 2
                    if d < bd:
                        bd = d; b = q
                if b == j:
                    break
                j = b
            if j != was:
                near[i] = j
                for k in range(8):
                    kin[i, k] = S0[j, k]
        room = np.sqrt(bd) - R[j]; push = z; tied = False
        if held or (bd <= far2 and (room <= th or (X0 - B[j, 0]) * B[j, 4] + (X1 - B[j, 1]) * B[j, 5] + (X2 - B[j, 2]) * B[j, 6] < z)):
            best, at, v, t = _fan(j, X0, X1, X2, B, vp, ring)
            if at < 0:
                slk[i, 0] = 0; slk[i, 1] = 0; continue
            n += 1; k = ring[at, 0]; l = ring[at, 1]; u = f32(1) - v - t
            q0 = u * B[j, 0] + v * B[k, 0] + t * B[l, 0]; q1 = u * B[j, 1] + v * B[k, 1] + t * B[l, 1]; q2 = u * B[j, 2] + v * B[k, 2] + t * B[l, 2]
            n0 = u * B[j, 4] + v * B[k, 4] + t * B[l, 4]; n1 = u * B[j, 5] + v * B[k, 5] + t * B[l, 5]; n2 = u * B[j, 6] + v * B[k, 6] + t * B[l, 6]
            ln = np.sqrt(n0 * n0 + n1 * n1 + n2 * n2) + f32(1e-12); n0 /= ln; n1 /= ln; n2 /= ln
            r0 = X0 - q0; r1 = X1 - q1; r2 = X2 - q2; sd = r0 * n0 + r1 * n1 + r2 * n2; dist = np.sqrt(best); room = dist
            if sd < z and sd * sd > f32(.3) * best:
                push = th + dist
                if push > deep:                                             # past it, not inside it
                    slk[i, 0] = 0; slk[i, 1] = 0; continue
                X0 = q0 + n0 * th; X1 = q1 + n1 * th; X2 = q2 + n2 * th; room = th
            elif dist < th:
                push = th - dist; room = th
                if dist > f32(1e-5):
                    e = push / dist; X0 += r0 * e; X1 += r1 * e; X2 += r2 * e
                else:
                    X0 += n0 * push; X1 += n1 * push; X2 += n2 * push
            elif held and dist > gap[i]:
                e = (dist - gap[i]) * hold[i] / dist; X0 -= r0 * e; X1 -= r1 * e; X2 -= r2 * e
            fr = mu[i] * push
            if held and dist < gap[i] * f32(1.6):
                fr = f32(1)
            if fr > z:                                                      # it slips no farther over the skin than the push allows; the skin itself has moved by fs of its way
                t0 = (X0 - p[i, 0]) - (u * S0[j, 4] + v * S0[k, 4] + t * S0[l, 4]) * fs; t1 = (X1 - p[i, 1]) - (u * S0[j, 5] + v * S0[k, 5] + t * S0[l, 5]) * fs; t2 = (X2 - p[i, 2]) - (u * S0[j, 6] + v * S0[k, 6] + t * S0[l, 6]) * fs
                tn = t0 * n0 + t1 * n1 + t2 * n2; t0 -= tn * n0; t1 -= tn * n1; t2 -= tn * n2; tl = np.sqrt(t0 * t0 + t1 * t1 + t2 * t2) + f32(1e-15); e = f32(1) if tl <= fr else fr / tl
                X0 -= t0 * e; X1 -= t1 * e; X2 -= t2 * e
            x[i, 0] = X0; x[i, 1] = X1; x[i, 2] = X2
        ref[i, 0] = X0 - B[j, 0]; ref[i, 1] = X1 - B[j, 1]; ref[i, 2] = X2 - B[j, 2]
        e = keep * (room - th) if not held else z; slk[i, 0] = e * e if e > z else z; e = keep * (room - thm); slk[i, 1] = e * e if e > z else z
    return n


@njit(fastmath=True, cache=True, error_model='numpy')
def _due(x, kin, ref, slk, f, due, close):
    """who may be at the skin by now: those that have moved against their skin point by more than they were given"""
    for i in range(len(x)):
        d0 = x[i, 0] - kin[i, 0] - kin[i, 4] * f - ref[i, 0]; d1 = x[i, 1] - kin[i, 1] - kin[i, 5] * f - ref[i, 1]; d2 = x[i, 2] - kin[i, 2] - kin[i, 6] * f - ref[i, 2]
        q = d0 * d0 + d1 * d1 + d2 * d2; due[i] = q >= slk[i, 0]; close[i] = q >= slk[i, 1]


@njit(fastmath=True, cache=True, error_model='numpy')
def _ledge(x, w, idx, o, R, rad, h, low):
    n = len(rad)
    for k in range(len(idx)):
        i = idx[k]
        if w[i] == 0:
            continue
        d0 = x[i, 0] - o[0]; d1 = x[i, 1] - o[1]; d2 = x[i, 2] - o[2]; u = d0 * R[1, 0] + d1 * R[1, 1] + d2 * R[1, 2]
        if u >= h and u >= low[k]:
            continue
        m = low[k] - u; m = max(m, f32(0))
        if u > h - f32(.03) and h > u:
            a = d0 * R[0, 0] + d1 * R[0, 1] + d2 * R[0, 2]; b = d0 * R[2, 0] + d1 * R[2, 1] + d2 * R[2, 2]; t = (np.arctan2(b, a) / f32(2 * np.pi) + f32(1)) * n; j = int(t); f = t - j; r = rad[j % n] * (1 - f) + rad[(j + 1) % n] * f
            m = max(m, (h - u) * min(f32(1), max(f32(0), (r + f32(.005) - np.sqrt(a * a + b * b)) / f32(.005))))
        if m > 0:
            m = min(m, f32(.02)); x[i, 0] += R[1, 0] * m; x[i, 1] += R[1, 1] * m; x[i, 2] += R[1, 2] * m


@njit(fastmath=True, cache=True, error_model='numpy')
def _step(x, v, p, F, w, g, h, dk, vm2):
    g0 = g[0]; g1 = g[1]; g2 = g[2]; z = f32(0)
    for i in range(len(x)):
        a = w[i]; on = h if a > z else z
        b0 = (v[i, 0] + (g0 + F[i, 0] * a) * on) * dk; b1 = (v[i, 1] + (g1 + F[i, 1] * a) * on) * dk; b2 = (v[i, 2] + (g2 + F[i, 2] * a) * on) * dk
        q = b0 * b0 + b1 * b1 + b2 * b2; q = h if q <= vm2 else h * np.sqrt(vm2 / q); x0 = x[i, 0]; x1 = x[i, 1]; x2 = x[i, 2]
        p[i, 0] = x0; p[i, 1] = x1; p[i, 2] = x2; x[i, 0] = x0 + b0 * q; x[i, 1] = x1 + b1 * q; x[i, 2] = x2 + b2 * q


@njit(fastmath=True, cache=True, error_model='numpy')
def _frame(x, v, p, vb, F, w, E, Q, H, K, T, np_, nv, inv, sub, h, g, wind, rho, drag, lift, damp, vsmooth, vmax,
           pin, P0, dP, A, na, sth, S0, B, live, tick, vp, ring, bnp, bnv, cls, R, near, climbed, slk, ref, kin, due, close, todo,
           thick, mu, hold, gap, allow, loose, may, deep, let, thm, th_mid, bag, o0, do, R0, dR, r0, dr, hl, low):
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
        _due(x, kin, ref, slk, f, due, close); _pose(S0, live, f, B)
        if th_mid > 0 and s % 2 == 0:
            _middles(x, w, T, near, B, vp, ring, th_mid, loose, slk, close, due)
        m = 0
        for i in range(n):
            todo[m] = i; m += due[i]
        looked += _touch(todo, m, x, p, near, tick, fs, S0, B, vp, ring, bnp, bnv, thick, mu, hold, gap, climbed, cls, allow, loose, deep, R, slk, ref, kin, thm)
        if len(bag):
            _ledge(x, w, bag, o0 + do * f, R0 + dR * f, r0 + dr * f, hl, low)
        _limit(x, E, Q, 1.12)
        for i in range(n):
            for k in range(4):
                vb[i, k] = (x[i, k] - p[i, k]) * ih
        if vsmooth > 0:
            _calm(vb, v, np_, nv, inv, vsmooth)
        else:
            v[:] = vb
    return tick, looked, run


@njit(cache=True, error_model='numpy')
def _quick(v, q):
    """the speed that this part of the points stay under (a histogram's answer)"""
    s = np.empty(len(v), f32); top = f32(1e-9)
    for i in range(len(v)):
        s[i] = np.sqrt(v[i, 0] ** 2 + v[i, 1] ** 2 + v[i, 2] ** 2); top = max(top, s[i])
    c = np.zeros(1024, i32); k = f32(1023.99) / top
    for a in s:
        c[int(a * k)] += 1
    m = 0
    for b in range(1024):
        m += c[b]
        if m >= q * len(s):
            return (b + 1) / k
    return top


@njit(fastmath=True, cache=True, error_model='numpy')
def drawn(x, E, L, on, q=.99):
    """the 1st, 50th and 99th hundredth of how far the threads are drawn out"""
    c = np.zeros(2000, i32); n = 0
    for k in range(len(E)):
        if on[k]:
            a = E[k, 0]; b = E[k, 1]; r = np.sqrt((x[a, 0] - x[b, 0]) ** 2 + (x[a, 1] - x[b, 1]) ** 2 + (x[a, 2] - x[b, 2]) ** 2) / L[k]; c[min(1999, int(r * 500))] += 1; n += 1
    o = np.zeros(3); m = 0; k = 0
    for b in range(2000):
        m += c[b]
        while k < 3 and m >= (.01, .5, .99)[k] * n:
            o[k] = (b + .5) / 500; k += 1
    return o


pad = lambda a: np.concatenate([np.asarray(a, 'f4'), np.zeros((len(a), 1), 'f4')], 1)
ints = lambda a: np.ascontiguousarray(a, dtype='i4')


@njit(cache=True, error_model='numpy')
def _lines(B0, B1, N0, N1, o, S0):
    """the skin through a frame, a line of the cache a point"""
    for i in range(len(B0)):
        for k in range(3):
            S0[i, k] = B0[i, k] - o[k]; S0[i, 4 + k] = B1[i, k] - B0[i, k]; S0[i, 8 + k] = N0[i, k]; S0[i, 12 + k] = N1[i, k] - N0[i, k]


def lined(n, m):
    """zeros that begin on a line of the cache"""
    a = np.zeros(n * m + 16, 'f4'); o = (-a.ctypes.data % 64) // 4; return a[o:o + n * m].reshape(n, m)


class Skin:
    """solver.Collider as the compiled frame wants it: round each point its triangles, by their two other corners"""

    def __init__(self, col):
        T = col.T; n = col.n; self.vp = ints(col.vp); t = T[col.vt]; me = np.repeat(np.arange(n), np.diff(col.vp)); k = (t == me[:, None]).argmax(1); r = np.arange(len(t))
        self.ring = ints(np.stack([t[r, (k + 1) % 3], t[r, (k + 2) % 3]], 1)); self.np_, self.nv, self.cls, self.used = ints(col.np_), ints(col.nv), ints(col.cls), ints(col.used)
        self.T = ints(T); self.R = np.zeros(n, 'f4')
        self.S0, self.S = lined(n, 16), lined(n, 8); self.live = np.zeros(len(self.used), 'i4'); self.start = np.zeros(1 << 16, 'i4'); self.item, self.cell = np.zeros(len(self.used), 'i4'), np.zeros(len(self.used), 'i4')


class Net:
    """a solver.Cloth's arrays as the compiled frame wants them"""

    def __init__(self, c):
        n = len(c.x); self.skin = Skin(c.col); self.T, self.H, self.np_, self.nv, self.xp, self.xi = ints(c.T), ints(c.H), ints(c.np_), ints(c.nv), ints(c.xp), ints(c.xi); self.inv = np.asarray(1. / np.maximum(1, np.diff(c.np_)), 'f4')
        self.p, self.vb, self.F, self.ref, self.X = (lined(n, 4) for _ in range(5)); self.kin, self.slk = lined(n, 8), lined(n, 2); self.due, self.close, self.todo, self.climbed = np.zeros(n, 'u1'), np.zeros(n, 'u1'), np.zeros(n + 1, 'i4'), np.full(n, -9, 'i4')
        self.tick = 0; self.turn = 0; self.wh = (None, None); self.near = np.full(n, -1, 'i4'); self.start = np.zeros(1 << 16, 'i4'); self.item, self.cell, self.loose = np.zeros(n, 'i4'), np.zeros(n, 'i4'), np.zeros(n, 'i4'); self.A = np.zeros((80000, 2), 'i4')

    def stiff(self, c, h):
        """what the threads and hinges give at a step of h, with the points as heavy as they are"""
        if self.wh[0] is not None and self.wh[1] == (h, id(c.E), id(c.L)) and np.array_equal(self.wh[0], c.w):
            return
        self.wh = (c.w.copy(), (h, id(c.E), id(c.L))); i2 = 1 / (h * h); w = c.w; a, b = w[c.E[:, 0]], w[c.E[:, 1]]; self.E = ints(c.E); wh = w[c.H]
        self.Q = np.ascontiguousarray(np.c_[c.L, 1 / (a + b + c.at * i2), 1 / (a + b + c.ac * i2), a, b], dtype='f4'); self.K = np.ascontiguousarray(np.c_[c.K, wh * c.K / ((wh * c.K ** 2).sum(1) + c.ab * i2)[:, None]], dtype='f4'); self.w = np.asarray(w, 'f4')


NONE = np.zeros((0, 4), 'f4'), np.zeros(0, 'i4')
_o, _R, _r = np.zeros(3, 'f4'), np.zeros((3, 3), 'f4'), np.ones(4, 'f4')


def frame(c, B0, B1, N0, N1, dt=1 / 60, sub=14, g=(0, -9.81, 0), wind=(0, 0, 0), drag=.18, lift=1.1, damp=.6, vsmooth=.035, vmax=26., retree=True, self_on=True, pin=None, ledge=None):
    """solver.Cloth.frame, and what it says of itself in c.net.did: (points measured against the skin, threads that let it go)"""
    if getattr(c, 'net', None) is None:
        c.net = Net(c)
    q = c.net; k = q.skin; h = dt / sub; q.stiff(c, h); al = ints(c.allow)
    o = np.array([0, 0, np.round(B0[:, 2].mean(), 1)])                      # about the body's own place: a walker's metres would cost the last digits
    _lines(B0, B1, N0, N1, o, k.S0); _wide(k.S0, k.T, k.R); x = pad(c.x - o); v = pad(c.v); q.turn += 1; live = k.live[:_live(x, k.S0, k.used, k.S, k.live)]
    _seek(x, q.w, k.S0, live, k.cls, al, q.near, k.np_, k.nv, q.slk, q.turn, k.start, k.item, k.cell)
    na = 0
    if self_on:
        r = c.sth + min(c.ahead, .002 + .3 * _quick(v, .98) * dt); na = _pairs(x, r, q.xp, q.xi, q.start, q.item, q.cell, q.X, q.A)
        while na == len(q.A):                                               # more of them than there was room for
            q.A = np.zeros((2 * na, 2), 'i4'); na = _pairs(x, r, q.xp, q.xi, q.start, q.item, q.cell, q.X, q.A)
    pi, p0, dp = (ints(pin[0]), pad(pin[1] - o), pad(pin[2] - pin[1])) if pin is not None else (NONE[1], NONE[0], NONE[0]); f = lambda a: np.asarray(a, 'f4')
    if ledge is not None:
        (a0, R0, r0), (a1, R1, r1) = ledge[1:3]; bag = (ints(ledge[0]), f(a0 - o), f(a1 - a0), f(R0), f(R1 - R0), f(r0), f(r1 - r0), f32(ledge[3]), f(ledge[4]))
    else:
        bag = (NONE[1], _o, _o, _R, _R, _r, _r, f32(0), _r)
    tm = c.mid * c.thick.min(); q.loose[:] = c.loose
    q.tick, a, b = _frame(x, v, q.p, q.vb, q.F, q.w, q.E, q.Q, q.H, q.K, q.T, q.np_, q.nv, q.inv, sub, h, f(g), f(wind), 1.2 * c.air, drag, lift, damp, vsmooth, vmax,
                          pi, p0, dp, q.A, na, c.sth, k.S0, k.S, live, q.tick, k.vp, k.ring, k.np_, k.nv, k.cls, k.R, q.near, q.climbed, q.slk, q.ref, q.kin, q.due, q.close, q.todo,
                          f(c.thick), f(c.mu), f(c.hold), f(c.gap), al, q.loose, c.may, c.deep, c.let, tm + BULGE if tm > 0 else 0., tm, *bag)
    c.loose[:] = q.loose; c.x[:] = x[:, :3] + o; c.v[:] = v[:, :3]; q.did = (a, b)
    return na
