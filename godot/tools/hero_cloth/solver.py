"""solver: a small-step XPBD cloth solver (numba, CPU) for baking a hero garment over a moving body.

What makes it tailoring and not a rubber sheet: every triangle keeps its size from the FLAT pattern it was cut from, so
the ease the pattern has over the body has to go somewhere, and it goes into folds.
  stretch   a distance constraint an edge, stiff along the warp and weft, softer on the bias, soft in compression (a mesh
            cannot show the crumple cloth takes up below its own spacing)
  bend      isometric hinge bending (Bergou et al. 2006): linear, rest flat (or a crease)
  body      signed distance to the posed body mesh, Coulomb friction against the skin's own movement
  self      point against point, one fabric thickness apart
  air       drag and lift a triangle against the wind
Constraints are graph coloured, so the order they are solved in never depends on the number of threads.

Cloth.frame() runs fast.py, the same steps in a quarter of the time. KRATOR_CLOTH=old runs the ones here, to measure it by.
"""
import os
os.environ.setdefault('NUMBA_SLP_VECTORIZE', '1')      # a point's four numbers in one instruction (fast.py): read as numba loads
import numpy as np
from numba import njit, prange
from scipy.spatial import cKDTree
import scipy.sparse as sp

OLD = os.environ.get('KRATOR_CLOTH') == 'old'


def edges_of(T):
    e = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1)
    return np.unique(e, axis=0, return_inverse=True)


@njit(cache=True)
def _colour(C, n):
    m, k = C.shape
    used = np.zeros((n, 64), np.bool_)
    col = np.empty(m, np.int64)
    top = 0
    for a in range(m):
        for c in range(64):
            ok = True
            for b in range(k):
                if used[C[a, b], c]:
                    ok = False
                    break
            if ok:
                break
        col[a] = c
        top = max(top, c)
        for b in range(k):
            used[C[a, b], c] = True
    return col, top + 1


def colour(C, n):
    col, nc = _colour(C.astype(np.int64), n)
    o = np.argsort(col, kind='stable')
    return o, np.searchsorted(col[o], np.arange(nc + 1)).astype(np.int64)


@njit(parallel=True, fastmath=True, cache=True)
def _stretch(x, w, E, L, at, ac, ptr, idt2):
    for c in range(len(ptr) - 1):
        for k in prange(ptr[c], ptr[c + 1]):
            i = E[k, 0]; j = E[k, 1]
            dx = x[i, 0] - x[j, 0]; dy = x[i, 1] - x[j, 1]; dz = x[i, 2] - x[j, 2]
            l = np.sqrt(dx * dx + dy * dy + dz * dz) + 1e-12
            C = l - L[k]
            a = at[k] if C > 0 else ac[k]
            s = C / ((w[i] + w[j] + a * idt2) * l)
            wi = w[i] * s; wj = w[j] * s
            x[i, 0] -= wi * dx; x[i, 1] -= wi * dy; x[i, 2] -= wi * dz
            x[j, 0] += wj * dx; x[j, 1] += wj * dy; x[j, 2] += wj * dz


@njit(parallel=True, fastmath=True, cache=True)
def _bend(x, w, H, K, ab, ptr, idt2):
    for c in range(len(ptr) - 1):
        for k in prange(ptr[c], ptr[c + 1]):
            a = H[k, 0]; b = H[k, 1]; p = H[k, 2]; q = H[k, 3]
            ka = K[k, 0]; kb = K[k, 1]; kp = K[k, 2]; kq = K[k, 3]
            d = w[a] * ka * ka + w[b] * kb * kb + w[p] * kp * kp + w[q] * kq * kq + ab[k] * idt2
            for m in range(3):
                e = (ka * x[a, m] + kb * x[b, m] + kp * x[p, m] + kq * x[q, m]) / d
                x[a, m] -= w[a] * ka * e; x[b, m] -= w[b] * kb * e
                x[p, m] -= w[p] * kp * e; x[q, m] -= w[q] * kq * e


@njit(fastmath=True, cache=True, inline='always')
def _closest(px, py, pz, a0, a1, a2, b0, b1, b2, c0, c1, c2):
    # Ericson, Real-Time Collision Detection 5.1.5: barycentric coordinates of the closest point on a triangle (scalars, no arrays)
    abx = b0 - a0; aby = b1 - a1; abz = b2 - a2
    acx = c0 - a0; acy = c1 - a1; acz = c2 - a2
    apx = px - a0; apy = py - a1; apz = pz - a2
    d1 = abx * apx + aby * apy + abz * apz; d2 = acx * apx + acy * apy + acz * apz
    if d1 <= 0 and d2 <= 0:
        return 1., 0., 0.
    bpx = px - b0; bpy = py - b1; bpz = pz - b2
    d3 = abx * bpx + aby * bpy + abz * bpz; d4 = acx * bpx + acy * bpy + acz * bpz
    if d3 >= 0 and d4 <= d3:
        return 0., 1., 0.
    vc = d1 * d4 - d3 * d2
    if vc <= 0 and d1 >= 0 and d3 <= 0:
        v = d1 / (d1 - d3 + 1e-30)
        return 1 - v, v, 0.
    cpx = px - c0; cpy = py - c1; cpz = pz - c2
    d5 = abx * cpx + aby * cpy + abz * cpz; d6 = acx * cpx + acy * cpy + acz * cpz
    if d6 >= 0 and d5 <= d6:
        return 0., 0., 1.
    vb = d5 * d2 - d1 * d6
    if vb <= 0 and d2 >= 0 and d6 <= 0:
        v = d2 / (d2 - d6 + 1e-30)
        return 1 - v, 0., v
    va = d3 * d6 - d5 * d4
    if va <= 0 and (d4 - d3) >= 0 and (d5 - d6) >= 0:
        v = (d4 - d3) / ((d4 - d3) + (d5 - d6) + 1e-30)
        return 0., 1 - v, v
    s = 1. / (va + vb + vc)
    return 1 - (vb + vc) * s, vb * s, vc * s


@njit(parallel=True, fastmath=True, cache=True)
def _body(x, p, w, near, B, Bp, BN, T, vp, vt, np_, nv, thick, mu, hold, gap, climb, far, cls, allow, loose, deep):
    for i in prange(len(x)):
        if w[i] == 0:
            continue
        j = near[i]
        X0 = x[i, 0]; X1 = x[i, 1]; X2 = x[i, 2]
        if climb:
            bd = (X0 - B[j, 0]) ** 2 + (X1 - B[j, 1]) ** 2 + (X2 - B[j, 2]) ** 2
            for _ in range(6):
                b = j
                for a in range(np_[j], np_[j + 1]):
                    m = nv[a]
                    if not (cls[m] & allow[i]):
                        continue
                    d = (X0 - B[m, 0]) ** 2 + (X1 - B[m, 1]) ** 2 + (X2 - B[m, 2]) ** 2
                    if d < bd:
                        bd = d; b = m
                if b == j:
                    break
                j = b
            near[i] = j
            far[i] = bd > .0064 and hold[i] == 0      # 8 cm from the nearest skin point: nothing to test until the next look
        if far[i] or loose[i] > 0:
            continue
        best = 1e9
        q0 = 0.; q1 = 0.; q2 = 0.; o0 = 0.; o1 = 0.; o2 = 0.; n0 = 0.; n1 = 0.; n2 = 0.
        for a in range(vp[j], vp[j + 1]):
            t = vt[a]
            i0 = T[t, 0]; i1 = T[t, 1]; i2 = T[t, 2]
            u, v, s = _closest(X0, X1, X2, B[i0, 0], B[i0, 1], B[i0, 2], B[i1, 0], B[i1, 1], B[i1, 2], B[i2, 0], B[i2, 1], B[i2, 2])
            c0 = u * B[i0, 0] + v * B[i1, 0] + s * B[i2, 0]
            c1 = u * B[i0, 1] + v * B[i1, 1] + s * B[i2, 1]
            c2 = u * B[i0, 2] + v * B[i1, 2] + s * B[i2, 2]
            d = (X0 - c0) ** 2 + (X1 - c1) ** 2 + (X2 - c2) ** 2
            if d < best:
                best = d; q0 = c0; q1 = c1; q2 = c2
                o0 = u * Bp[i0, 0] + v * Bp[i1, 0] + s * Bp[i2, 0]
                o1 = u * Bp[i0, 1] + v * Bp[i1, 1] + s * Bp[i2, 1]
                o2 = u * Bp[i0, 2] + v * Bp[i1, 2] + s * Bp[i2, 2]
                n0 = u * BN[i0, 0] + v * BN[i1, 0] + s * BN[i2, 0]
                n1 = u * BN[i0, 1] + v * BN[i1, 1] + s * BN[i2, 1]
                n2 = u * BN[i0, 2] + v * BN[i1, 2] + s * BN[i2, 2]
        if best > 1e8:
            continue
        ln = np.sqrt(n0 * n0 + n1 * n1 + n2 * n2) + 1e-12
        n0 /= ln; n1 /= ln; n2 /= ln
        rx = X0 - q0; ry = X1 - q1; rz = X2 - q2
        sd = rx * n0 + ry * n1 + rz * n2
        dist = np.sqrt(best)
        th = thick[i]
        push = 0.
        if sd < 0 and sd * sd > .3 * best:
            # behind the surface, and straight behind it: off the end of an open edge (a waistband's top) the closest point
            # lies sideways, and that is beside the cloth, not inside it
            push = th + dist
            if push > deep:
                continue
            X0 = q0 + n0 * th; X1 = q1 + n1 * th; X2 = q2 + n2 * th
        elif dist < th:
            push = th - dist
            if dist > 1e-5:
                X0 += rx / dist * push; X1 += ry / dist * push; X2 += rz / dist * push
            else:
                X0 += n0 * push; X1 += n1 * push; X2 += n2 * push
        elif hold[i] > 0 and dist > gap[i]:
            # a belt, a tied cuff, a waistband: drawn in to `gap` off the body, and it holds the cloth where it is
            pull = (dist - gap[i]) * hold[i] / dist
            X0 -= rx * pull; X1 -= ry * pull; X2 -= rz * pull
        f = mu[i] * push
        if hold[i] > 0 and dist < gap[i] * 1.6:
            f = 1.0
        if f > 0:
            tx = (X0 - p[i, 0]) - (q0 - o0); ty = (X1 - p[i, 1]) - (q1 - o1); tz = (X2 - p[i, 2]) - (q2 - o2)
            tn = tx * n0 + ty * n1 + tz * n2
            tx -= tn * n0; ty -= tn * n1; tz -= tn * n2
            tl = np.sqrt(tx * tx + ty * ty + tz * tz) + 1e-15
            k = 1. if tl <= f else f / tl
            X0 -= tx * k; X1 -= ty * k; X2 -= tz * k
        x[i, 0] = X0; x[i, 1] = X1; x[i, 2] = X2


@njit(fastmath=True, cache=True)
def _letgo(x, w, E, L, lim, n, loose, may):
    """Cloth pinched behind a bent knee is pushed out of the thigh and the calf at once and would tear. Where an edge is drawn past
    `lim` the skin lets go of both ends for n steps and the weave pulls them back; the skin there is under the cloth, and not drawn."""
    for i in range(len(loose)):
        if loose[i] > 0:
            loose[i] -= 1
    for e in range(len(E)):
        a = E[e, 0]; b = E[e, 1]
        d = (x[a, 0] - x[b, 0]) ** 2 + (x[a, 1] - x[b, 1]) ** 2 + (x[a, 2] - x[b, 2]) ** 2
        if d > (lim * L[e]) ** 2:
            if may[a]:
                loose[a] = n
            if may[b]:
                loose[b] = n


@njit(fastmath=True, cache=True)
def _ledge(x, w, idx, o, R, rad, h, low):
    """The cloth that bags over a tied belt. It never slides down behind it, where the trousers would drag it further at every stride: inside
    the belt no point goes below h over its middle. Nor does it all drop on the belt at once in the air between two steps, and tie a knot there:
    no point goes below its own `low`. o: the belt's middle; R: its axes, across, up and forward; rad: how far out it runs, by angle."""
    n = len(rad)
    for k in range(len(idx)):
        i = idx[k]
        if w[i] == 0:
            continue
        d0 = x[i, 0] - o[0]; d1 = x[i, 1] - o[1]; d2 = x[i, 2] - o[2]
        u = d0 * R[1, 0] + d1 * R[1, 1] + d2 * R[1, 2]
        if u >= h and u >= low[k]:
            continue
        a = d0 * R[0, 0] + d1 * R[0, 1] + d2 * R[0, 2]; b = d0 * R[2, 0] + d1 * R[2, 1] + d2 * R[2, 2]
        t = (np.arctan2(b, a) / (2 * np.pi) + 1.) * n; j = int(t); f = t - j; r = rad[j % n] * (1 - f) + rad[(j + 1) % n] * f
        m = max(low[k] - u, (h - u) * min(1., max(0., (r + .005 - np.sqrt(a * a + b * b)) / .005)) if u > h - .03 else 0.)
        if m > 0:
            m = min(m, .02); x[i, 0] += R[1, 0] * m; x[i, 1] += R[1, 1] * m; x[i, 2] += R[1, 2] * m


@njit(fastmath=True, cache=True)
def _limit(x, w, E, L, lim):
    """No edge leaves a step longer than wool can be drawn."""
    for e in range(len(E)):
        a = E[e, 0]; b = E[e, 1]; ws = w[a] + w[b]
        if ws == 0:
            continue
        d0 = x[a, 0] - x[b, 0]; d1 = x[a, 1] - x[b, 1]; d2 = x[a, 2] - x[b, 2]; d = np.sqrt(d0 * d0 + d1 * d1 + d2 * d2)
        if d > lim * L[e]:
            k = (d - lim * L[e]) / (d * ws); ka = k * w[a]; kb = k * w[b]
            x[a, 0] -= d0 * ka; x[a, 1] -= d1 * ka; x[a, 2] -= d2 * ka
            x[b, 0] += d0 * kb; x[b, 1] += d1 * kb; x[b, 2] += d2 * kb


@njit(fastmath=True, cache=True)
def _body_mid(x, w, Tc, near, B, BN, T, vp, vt, th, allow, cls, far, loose):
    """The middle of each cloth triangle against the body: without it, tight cloth parts around a knee and lets it through."""
    for k in range(len(Tc)):
        a = Tc[k, 0]; b = Tc[k, 1]; c = Tc[k, 2]
        if loose[a] + loose[b] + loose[c] > 0 or far[a] or far[b] or far[c] or w[a] == 0 or w[b] == 0 or w[c] == 0:
            continue
        X0 = (x[a, 0] + x[b, 0] + x[c, 0]) / 3; X1 = (x[a, 1] + x[b, 1] + x[c, 1]) / 3; X2 = (x[a, 2] + x[b, 2] + x[c, 2]) / 3
        j = near[a]; bd = 1e9
        for v in (a, b, c):
            m = near[v]; d = (X0 - B[m, 0]) ** 2 + (X1 - B[m, 1]) ** 2 + (X2 - B[m, 2]) ** 2
            if d < bd:
                bd = d; j = m
        best = 1e9; q0 = 0.; q1 = 0.; q2 = 0.; n0 = 0.; n1 = 0.; n2 = 0.
        for e in range(vp[j], vp[j + 1]):
            t = vt[e]; i0 = T[t, 0]; i1 = T[t, 1]; i2 = T[t, 2]
            u, v_, s = _closest(X0, X1, X2, B[i0, 0], B[i0, 1], B[i0, 2], B[i1, 0], B[i1, 1], B[i1, 2], B[i2, 0], B[i2, 1], B[i2, 2])
            c0 = u * B[i0, 0] + v_ * B[i1, 0] + s * B[i2, 0]; c1 = u * B[i0, 1] + v_ * B[i1, 1] + s * B[i2, 1]; c2 = u * B[i0, 2] + v_ * B[i1, 2] + s * B[i2, 2]
            d = (X0 - c0) ** 2 + (X1 - c1) ** 2 + (X2 - c2) ** 2
            if d < best:
                best = d; q0 = c0; q1 = c1; q2 = c2
                n0 = u * BN[i0, 0] + v_ * BN[i1, 0] + s * BN[i2, 0]; n1 = u * BN[i0, 1] + v_ * BN[i1, 1] + s * BN[i2, 1]; n2 = u * BN[i0, 2] + v_ * BN[i1, 2] + s * BN[i2, 2]
        if best > .0025:
            continue
        ln = np.sqrt(n0 * n0 + n1 * n1 + n2 * n2) + 1e-12; n0 /= ln; n1 /= ln; n2 /= ln
        sd = (X0 - q0) * n0 + (X1 - q1) * n1 + (X2 - q2) * n2
        if sd >= th or (sd < 0 and sd * sd < .3 * best):
            continue
        p = th - sd
        for v in (a, b, c):
            x[v, 0] += n0 * p; x[v, 1] += n1 * p; x[v, 2] += n2 * p


@njit(fastmath=True, cache=True)
def _self(x, p, w, A, th, fr0, loose):
    for k in range(len(A)):
        i = A[k, 0]; j = A[k, 1]
        if loose[i] + loose[j] > 0:
            continue
        dx = x[i, 0] - x[j, 0]; dy = x[i, 1] - x[j, 1]; dz = x[i, 2] - x[j, 2]
        d2 = dx * dx + dy * dy + dz * dz
        if d2 >= th * th or d2 < 1e-14:
            continue
        ws = w[i] + w[j]
        if ws == 0:
            continue
        d = np.sqrt(d2)
        s = (th - d) / (d * ws)
        wi = w[i] * s; wj = w[j] * s
        # the slip between the two, damped: cloth on cloth
        fr = 0. if w[i] == 0 or w[j] == 0 else fr0
        rx = ((x[i, 0] - p[i, 0]) - (x[j, 0] - p[j, 0])) * fr * .5
        ry = ((x[i, 1] - p[i, 1]) - (x[j, 1] - p[j, 1])) * fr * .5
        rz = ((x[i, 2] - p[i, 2]) - (x[j, 2] - p[j, 2])) * fr * .5
        x[i, 0] += wi * dx - rx; x[i, 1] += wi * dy - ry; x[i, 2] += wi * dz - rz
        x[j, 0] -= wj * dx - rx; x[j, 1] -= wj * dy - ry; x[j, 2] -= wj * dz - rz


@njit(fastmath=True, cache=True)
def _air(x, v, T, wind, rho, drag, lift, F):
    F[:] = 0
    for t in range(len(T)):
        a = T[t, 0]; b = T[t, 1]; c = T[t, 2]
        ux = wind[0] - (v[a, 0] + v[b, 0] + v[c, 0]) / 3
        uy = wind[1] - (v[a, 1] + v[b, 1] + v[c, 1]) / 3
        uz = wind[2] - (v[a, 2] + v[b, 2] + v[c, 2]) / 3
        e0 = x[b, 0] - x[a, 0]; e1 = x[b, 1] - x[a, 1]; e2 = x[b, 2] - x[a, 2]
        f0 = x[c, 0] - x[a, 0]; f1 = x[c, 1] - x[a, 1]; f2 = x[c, 2] - x[a, 2]
        nx = e1 * f2 - e2 * f1; ny = e2 * f0 - e0 * f2; nz = e0 * f1 - e1 * f0
        A2 = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-15
        nx /= A2; ny /= A2; nz /= A2
        un = ux * nx + uy * ny + uz * nz
        sp_ = np.sqrt(ux * ux + uy * uy + uz * uz) + .15
        k = .5 * rho * A2 * .5 * sp_ / 3
        # the pressure on the face, and a little skin drag along it
        fx = k * (lift * un * nx + drag * ux); fy = k * (lift * un * ny + drag * uy); fz = k * (lift * un * nz + drag * uz)
        F[a, 0] += fx; F[a, 1] += fy; F[a, 2] += fz
        F[b, 0] += fx; F[b, 1] += fy; F[b, 2] += fz
        F[c, 0] += fx; F[c, 1] += fy; F[c, 2] += fz


@njit(parallel=True, fastmath=True, cache=True)
def _smooth_v(v, o, np_, nv, k):
    for i in prange(len(v)):
        c = np_[i + 1] - np_[i]
        for m in range(3):
            s = 0.
            for a in range(np_[i], np_[i + 1]):
                s += v[nv[a], m]
            o[i, m] = v[i, m] + k * (s / max(1, c) - v[i, m])


@njit(cache=True)
def _filter(pairs, xp, xi, skip):
    out = np.empty(len(pairs), np.bool_)
    for k in range(len(pairs)):
        i = pairs[k, 0]; j = pairs[k, 1]
        lo = xp[i]; hi = xp[i + 1]
        r = np.searchsorted(xi[lo:hi], j)
        out[k] = not (r < hi - lo and xi[lo + r] == j)
    return out


def csr(n, a, b):
    m = sp.coo_matrix((np.ones(len(a) * 2), (np.r_[a, b], np.r_[b, a])), (n, n)).tocsr()
    m.sort_indices()
    return m.indptr.astype(np.int64), m.indices.astype(np.int64), m


class Collider:
    """The moving mesh the cloth lies on: positions a frame, the same triangles."""

    def __init__(self, T, n, cls=None):
        self.T = T.astype(np.int64); self.n = n
        self.cls = np.ones(n, np.int64) if cls is None else cls.astype(np.int64)      # what each point belongs to: 1 trunk and legs, 2 arm, 4 hand
        a = np.concatenate([T[:, 0], T[:, 1], T[:, 2]]); t = np.tile(np.arange(len(T)), 3)
        o = np.argsort(a, kind='stable')
        self.vp = np.searchsorted(a[o], np.arange(n + 1)).astype(np.int64); self.vt = t[o].astype(np.int64)
        e, _ = edges_of(T)
        self.np_, self.nv, _ = csr(n, e[:, 0], e[:, 1])
        self.used = np.unique(T)


class Cloth:
    def __init__(self, X, T, UV, density=.24, warp=1e-4, bias=4e-3, compress=4e-3, bend=1.2e-5, thick=.004,
                 self_thick=.0075, friction=.45, grain=None):
        """X (n,3) start; T (m,3); UV (m,3,2) each corner's place on the flat pattern, metres. Compliances in m/N for a strip as
        wide as it is long: a woven wool hardly gives along its threads (1e-4), gives 40 times more on the bias (4e-3: that is
        what makes cloth drape and paper not), and buckles rather than compresses. bend in N m: shirting 5e-6, wool 1.2e-5."""
        n = len(X); self.air = 1.                          # how much of the air reaches it: less for cloth in folds, or in the lee of a back
        self.x = X.astype('f8').copy(); self.v = np.zeros_like(self.x); self.T = T.astype(np.int64); self.dens = np.broadcast_to(density, len(T)); self.stiff = np.broadcast_to(bend, len(T))
        E, inv = edges_of(T)
        inv = inv.reshape(-1); self.of = inv; key = E[:, 0].astype(np.int64) * n + E[:, 1]
        # hinges: their two ends, the two corners across, and which threads run between those
        ek = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1)
        ti = np.tile(np.arange(len(T)), 3); op = np.concatenate([T[:, 2], T[:, 0], T[:, 1]])
        s = np.argsort(inv, kind='stable')
        iv = inv[s]
        two = np.flatnonzero(iv[1:] == iv[:-1])
        ha, hb = s[two], s[two + 1]
        H = np.stack([ek[ha, 0], ek[ha, 1], op[ha], op[hb]], 1); g = lambda a, b: np.searchsorted(key, np.minimum(a, b).astype(np.int64) * n + np.maximum(a, b))
        self.sides = np.stack([inv[ha], g(H[:, 0], H[:, 2]), g(H[:, 1], H[:, 2]), g(H[:, 0], H[:, 3]), g(H[:, 1], H[:, 3])], 1)
        self.hinge_tri = (ti[ha], ti[hb])
        self.eid, self.eptr = colour(E, n); self.hid, self.hptr = colour(H, n); self.E = E[self.eid]; self.H = H[self.hid]; self.cloth_edge = np.ones(len(E), np.bool_)
        self.cut(UV)
        # compliance a metre of cloth: an edge of length l carries a strip about l wide, so its stiffness does not depend on l
        ce = np.concatenate([UV[:, 1] - UV[:, 0], UV[:, 2] - UV[:, 1], UV[:, 0] - UV[:, 2]]); cs = np.abs(ce / np.maximum(np.linalg.norm(ce, axis=1), 1e-9)[:, None])
        al = np.bincount(inv, np.minimum(1, np.maximum(cs[:, 0], cs[:, 1]) ** 2 * 2 - 1)) / np.bincount(inv)   # 1 on the grain, 0 on the bias
        self.at = (warp + (bias - warp) * (1 - al))[self.eid]; self.ac = np.full(len(E), compress)
        self.np_, self.nv, adj = csr(n, E[:, 0], E[:, 1])
        r2 = (adj @ adj + adj); r3 = (r2 @ adj + r2).tocsr(); r3.sort_indices()
        self.xp = r3.indptr.astype(np.int64); self.xi = r3.indices.astype(np.int64)
        self.thick = np.full(n, thick); self.mu = np.full(n, friction); self.sth = self_thick; self.ahead = .006      # how far apart its own layers are kept; and how much farther off, at the most, they are looked for, once a frame
        self.hold = np.zeros(n); self.gap = np.full(n, 1.)
        self.mid = 0.                                          # tight cloth: how much of the thickness the middle of a triangle keeps
        self.deep = .10                                        # a point farther behind the skin than this is not inside, but past it
        self.loose = np.zeros(n, np.int64); self.let = 0.; self.may = np.ones(n, np.bool_)     # see _letgo: 0 is never
        self.near = None; self.far = np.zeros(n, np.bool_); self.allow = np.full(n, 7, np.int64)      # which body parts may push it
        self.F = np.zeros_like(self.x); self.vb = np.zeros_like(self.x)

    def cut(self, UV):
        """The size of every triangle, from where its corners lie on the flat pattern (m,3,2): the length of each thread, how each hinge pulls and
        what each point weighs. Called again with a pattern let out for another body, it is the same net in that man's size."""
        n = len(self.x); self.UV = UV; d1 = UV[:, 1] - UV[:, 0]; d2 = UV[:, 2] - UV[:, 0]
        A = .5 * np.abs(d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0])
        self.area = A
        m = np.zeros(n)
        for k in range(3):
            np.add.at(m, self.T[:, k], A * self.dens / 3)
        self.m = m
        self.w = 1. / np.maximum(m, 1e-7)
        cl = np.linalg.norm(np.concatenate([UV[:, 1] - UV[:, 0], UV[:, 2] - UV[:, 1], UV[:, 0] - UV[:, 2]]), axis=1)
        L = np.bincount(self.of, cl) / np.bincount(self.of); k = self.eid >= 0; self.L = np.where(k, L[self.eid], self.L if hasattr(self, 'L') else 0.)

        def cot(la, lb, lc):          # the cotangent at the corner between sides la and lb, opposite lc
            c = (la * la + lb * lb - lc * lc)
            ar = np.sqrt(np.maximum(1e-16, (la + lb + lc) * (-la + lb + lc) * (la - lb + lc) * (la + lb - lc)))
            return c / ar
        l01, l02, l12, l03, l13 = L[self.sides].T
        c01 = cot(l01, l02, l12); c02 = cot(l01, l03, l13); c03 = cot(l01, l12, l02); c04 = cot(l01, l13, l03)
        K = np.stack([c03 + c04, c01 + c02, -c01 - c03, -c02 - c04], 1); ta, tb = self.hinge_tri
        self.K = K[self.hid]; self.ab = ((A[ta] + A[tb]) / (3 * .5 * (self.stiff[ta] + self.stiff[tb])))[self.hid]

    def tack(self, a, b, long, give=2e-3):
        """Threads from points a to points b: slack when shorter than `long`, and they hold when longer (a tailor's tacking stitch)."""
        E = np.vstack([self.E, np.stack([a, b], 1)]); L = np.r_[self.L, np.full(len(a), long)]; at = np.r_[self.at, np.full(len(a), give)]; ac = np.r_[self.ac, np.full(len(a), 1e6)]
        o, self.eptr = colour(E, len(self.x)); self.E, self.L, self.at, self.ac = E[o], L[o], at[o], ac[o]; self.eid = np.r_[self.eid, np.full(len(a), -1)][o]; self.cloth_edge = self.eid >= 0

    def attach(self, col, B):
        self.col = col; self._look(B)

    def _look(self, B):
        c = self.col; self.near = np.zeros(len(self.x), np.int64)
        for a in np.unique(self.allow):
            m = self.allow == a; u = c.used[(c.cls[c.used] & a) != 0]
            self.near[m] = u[cKDTree(B[u]).query(self.x[m], workers=1)[1]]

    def frame(self, B0, B1, N0, N1, dt=1 / 60, sub=14, g=(0, -9.81, 0), wind=(0, 0, 0), drag=.18, lift=1.1, damp=.6,
              vsmooth=.035, vmax=26., retree=False, self_on=True, pin=None, ledge=None):
        """One frame: the body goes from B0 to B1 (vertex positions) and the cloth with it. pin: (points, places before, places after).
        ledge: (points, belt before, belt after, how high they stay over it inside and anywhere), a belt as (middle, axes, radius by angle)."""
        if not OLD:
            import fast
            return fast.frame(self, B0, B1, N0, N1, dt, sub, g, wind, drag, lift, damp, vsmooth, vmax, retree, self_on, pin, ledge)
        c = self.col
        if retree or self.near is None:
            self._look(B0)                                     # where the body IS: a running thigh is 16 cm on by the end of the frame, and the cloth before it would be matched to its back
        if self_on:
            sp_ = np.percentile(np.linalg.norm(self.v, axis=1), 98) * dt
            pr = cKDTree(self.x).query_pairs(self.sth + min(self.ahead, .002 + .3 * sp_), output_type='ndarray').astype(np.int64)
            pr = pr[_filter(pr, self.xp, self.xi, 0)] if len(pr) else pr
            if len(pr):
                pr = pr[np.lexsort((pr[:, 1], pr[:, 0]))]
        else:
            pr = np.zeros((0, 2), np.int64)
        h = dt / sub; i2 = 1 / (h * h)
        g = np.array(g, 'f8'); wind = np.array(wind, 'f8')
        x, v, w = self.x, self.v, self.w
        Bp = B0
        dk = np.exp(-damp * h)
        for s in range(1, sub + 1):
            f = s / sub
            B = B0 + (B1 - B0) * f; BN = N0 + (N1 - N0) * f
            if s % 2 == 1:
                _air(x, v, self.T, wind, 1.2 * self.air, drag, lift, self.F)
            v += (g + self.F * w[:, None]) * h * (w[:, None] > 0)
            v *= dk
            sp2 = np.linalg.norm(v, axis=1)
            fast = sp2 > vmax
            if fast.any():
                v[fast] *= (vmax / sp2[fast])[:, None]
            p = x.copy()
            x += v * h
            if pin is not None:
                x[pin[0]] = pin[1] + (pin[2] - pin[1]) * f
            _bend(x, w, self.H, self.K, self.ab, self.hptr, i2)
            _stretch(x, w, self.E, self.L, self.at, self.ac, self.eptr, i2)
            if self.let > 0:
                _letgo(x, w, self.E, self.L, self.let, 24, self.loose, self.may)
            if len(pr):
                _self(x, p, w, pr, self.sth, .25, self.loose)
            if self.mid > 0 and s % 2 == 0:
                _body_mid(x, w, self.T, self.near, B, BN, c.T, c.vp, c.vt, self.mid * self.thick.min(), self.allow, c.cls, self.far, self.loose)
            _body(x, p, w, self.near, B, Bp, BN, c.T, c.vp, c.vt, c.np_, c.nv, self.thick, self.mu, self.hold, self.gap, s % 3 == 1, self.far, c.cls, self.allow, self.loose, self.deep)
            if ledge is not None:
                (o0, R0, r0), (o1, R1, r1) = ledge[1:3]
                _ledge(x, w, ledge[0], o0 + (o1 - o0) * f, R0 + (R1 - R0) * f, r0 + (r1 - r0) * f, *ledge[3:])
            _limit(x, w, self.E, self.L, 1.12)
            v[:] = (x - p) / h
            if vsmooth > 0:
                _smooth_v(v, self.vb, self.np_, self.nv, vsmooth)
                v[:] = self.vb
            Bp = B
        return len(pr)

    def stretch_stats(self):
        if not OLD:
            import fast
            return fast.drawn(self.x, self.E, self.L, self.cloth_edge)
        d = (np.linalg.norm(self.x[self.E[:, 0]] - self.x[self.E[:, 1]], axis=1) / self.L)[self.cloth_edge]
        return np.percentile(d, [1, 50, 99]).round(3)
