#!/usr/bin/env python3
"""THE SCULPTOR OF THE HOUSE OF THE NINTH SPOKE: figures too round for the mason's kit (sanctum/sn_kit.gd), made in numpy and nothing else.

A figure is a table of shells, one for each stuff it is made of ("skin", "robe", "gilt"); a shell is a distance function: how far a point is from its
surface. Balls, limbs and boxes run into one another (`smin`), folds and grooves are laid on as ripples. `mesh` draws the surface through a grid (surface
nets), turns the corners' normals to the finest form of the function, and reads two things for the shader beside them: how much of the sky a corner sees
(ao) and whether it is an edge or a hollow (cav). black_ninth/bn_sculpt.gd lays them in the kit; shaders/bn_sculpt.gdshader dresses them.

  python3 godot/black_ninth/tools/make_sculpts.py [--only=idol,lion] [--fast] [--sheet=<png>] [--no-write]

Everything is as large as a person (1.75 m) and looks to +z, its foot at y 0; who puts it up says how large it is.
Out: godot/black_ninth/tex/sculpt/<name>.bin.gz: one line of JSON (shells, their counts), then for each shell float32 v[n*3] n[n*3] uv[n*2] and int32 i[m*3]
"""
import gzip
import json
import os
import sys
import time

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'tex', 'sculpt')
F = np.float32


# ------------------------------------------------------------------ distance
def V(*a):
    return np.array(a, F)


def ln(p):
    return np.sqrt(np.einsum('...i,...i->...', p, p))


def unit(a):
    a = np.asarray(a, F)
    return a / max(float(np.sqrt((a * a).sum())), 1e-9)


def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def smax(a, b, k):
    return -smin(-a, -b, k)


def ball(p, c, r):
    return ln(p - V(*c)) - r


def ell(p, c, r, B=None):
    q = p - V(*c)
    if B is not None:
        q = q @ B            # (B: columns are the ellipsoid's own axes)
    r = V(*r)
    k0 = ln(q / r)
    k1 = ln(q / (r * r))
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-6)


def limb(p, a, b, ra, rb):
    a, b = V(*a), V(*b)
    ba = b - a
    h = np.clip(((p - a) @ ba) / max(float(ba @ ba), 1e-9), 0, 1)
    return ln(p - a - h[:, None] * ba) - (ra + (rb - ra) * h)


def chain(p, pts, rs, k=0.0):
    if np.isscalar(rs):
        rs = [rs] * len(pts)
    d = limb(p, pts[0], pts[1], rs[0], rs[1])
    for j in range(1, len(pts) - 1):
        d = smin(d, limb(p, pts[j], pts[j + 1], rs[j], rs[j + 1]), k)
    return d


def box(p, c, h, r=0.0, B=None):
    q = p - V(*c)
    if B is not None:
        q = q @ B
    q = np.abs(q) - (V(*h) - r)
    return ln(np.maximum(q, 0)) + np.minimum(q.max(-1), 0) - r


def ring(p, c, n, R, r):
    """a torus round the axis n"""
    q = p - V(*c)
    n = unit(n)
    h = q @ n
    f = np.sqrt(np.maximum((q * q).sum(-1) - h * h, 0)) - R
    return np.sqrt(f * f + h * h) - r


def half(p, c, n):
    """what lies on the side n points away from"""
    return (p - V(*c)) @ unit(n)


def spline(pts, n=6):
    """points on a smooth curve through pts"""
    P = [np.asarray(q, F) for q in pts]
    P = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]
    out = []
    for j in range(1, len(P) - 2):
        for t in np.linspace(0, 1, n, endpoint=False):
            a, b, c, d = P[j - 1], P[j], P[j + 1], P[j + 2]
            out.append(0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (-a + 3 * b - 3 * c + d) * t ** 3))
    out.append(P[-2])
    return out


def basis(z, up=(0, 1, 0)):
    """columns x, y, z of a frame that looks along z"""
    z = unit(z)
    x = np.cross(np.asarray(up, F), z)
    if float((x * x).sum()) < 1e-6:
        x = np.cross(V(1, 0, 0), z)
    x = unit(x)
    y = np.cross(z, x)
    return np.stack([x, y, z], 1).astype(F)


def ik(a, c, l1, l2, pole):
    """the elbow between a and c"""
    a, c = np.asarray(a, F), np.asarray(c, F)
    d = c - a
    L = min(float(np.sqrt(d @ d)), (l1 + l2) * 0.999)
    u = unit(d)
    x = (l1 * l1 - l2 * l2 + L * L) / (2 * L)
    h = np.sqrt(max(l1 * l1 - x * x, 0.0))
    w = np.asarray(pole, F)
    w = unit(w - u * float(w @ u))
    return a + u * x + w * h


def noise(p, f, seed=0):
    """a cheap smooth one, -1..1"""
    rs = np.random.RandomState(seed)
    d = np.zeros(len(p), F)
    for j in range(5):
        k = unit(rs.normal(size=3)) * f * (0.7 + 0.6 * rs.rand())
        d += np.sin(p @ k + rs.rand() * 6.28).astype(F)
    return d / 5.0


# ------------------------------------------------------------------ the surface
def mesh(fn, lo, hi, n, fine=None, ao=0.12):
    """surface nets. n: cells along the longest side. fine: the same function with what is too small for the grid, for the normals"""
    lo, hi = np.asarray(lo, F), np.asarray(hi, F)
    h = float((hi - lo).max()) / n
    N = np.ceil((hi - lo) / h).astype(int) + 2
    # first by blocks of 6: only those the surface can pass through are asked in full
    B = 6
    M = np.ceil(N / B).astype(int)
    c = np.stack(np.meshgrid(*[np.arange(m) for m in M], indexing='ij'), -1).reshape(-1, 3)
    ctr = lo + (c * B + B * 0.5) * h
    dc = fn(ctr.astype(F))
    near = np.abs(dc) < B * h * 1.75
    full = np.repeat(np.repeat(np.repeat(np.where(dc < 0, -1.0, 1.0).reshape(*M).astype(F), B, 0), B, 1), B, 2)
    off = np.stack(np.meshgrid(*[np.arange(B)] * 3, indexing='ij'), -1).reshape(-1, 3)
    idx = (c[near][:, None, :] * B + off[None]).reshape(-1, 3)
    for s in range(0, len(idx), 400000):
        q = idx[s:s + 400000]
        full[q[:, 0], q[:, 1], q[:, 2]] = fn((lo + q * h).astype(F))
    D = full
    X, Y, Z = D.shape
    neg = D < 0
    # cells with a change of sign among their corners
    corner = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]
    cnt = sum(neg[i:X - 1 + i, j:Y - 1 + j, k:Z - 1 + k].astype(np.int8) for i, j, k in corner)
    cell = np.argwhere((cnt > 0) & (cnt < 8))
    num = -np.ones((X - 1, Y - 1, Z - 1), np.int32)
    num[cell[:, 0], cell[:, 1], cell[:, 2]] = np.arange(len(cell))
    acc = np.zeros((len(cell), 3), F)
    w = np.zeros(len(cell), F)
    edges = [(a, b) for a in range(8) for b in range(a + 1, 8) if sum(abs(corner[a][q] - corner[b][q]) for q in range(3)) == 1]
    cv = [D[cell[:, 0] + i, cell[:, 1] + j, cell[:, 2] + k] for i, j, k in corner]
    for a, b in edges:
        va, vb = cv[a], cv[b]
        x = (va < 0) != (vb < 0)
        t = np.where(x, va / np.where(x, va - vb, 1), 0)
        pa, pb = np.array(corner[a], F), np.array(corner[b], F)
        acc += np.where(x[:, None], pa + t[:, None] * (pb - pa), 0)
        w += x
    P = (lo + (cell + acc / w[:, None]) * h).astype(F)
    tris = []
    for ax in range(3):
        u, v2 = (ax + 1) % 3, (ax + 2) % 3
        sl0 = [slice(None)] * 3
        sl1 = [slice(None)] * 3
        sl0[ax] = slice(0, -1)
        sl1[ax] = slice(1, None)
        x = np.argwhere(neg[tuple(sl0)] != neg[tuple(sl1)])
        x = x[(x[:, u] > 0) & (x[:, v2] > 0) & (x[:, u] < D.shape[u] - 1) & (x[:, v2] < D.shape[v2] - 1)]
        inside = neg[x[:, 0], x[:, 1], x[:, 2]]
        q = []
        for du, dv in ((-1, -1), (0, -1), (0, 0), (-1, 0)):
            y = x.copy()
            y[:, u] += du
            y[:, v2] += dv
            q.append(num[y[:, 0], y[:, 1], y[:, 2]])
        q = np.stack(q, 1)
        ok = (q >= 0).all(1)
        q, inside = q[ok], inside[ok]
        q[~inside] = q[~inside][:, ::-1]
        # the shorter diagonal
        d0 = ln(P[q[:, 0]] - P[q[:, 2]])
        d1 = ln(P[q[:, 1]] - P[q[:, 3]])
        s = d0 <= d1
        tris += [q[s][:, [0, 1, 2]], q[s][:, [0, 2, 3]], q[~s][:, [0, 1, 3]], q[~s][:, [1, 2, 3]]]
    T = np.concatenate(tris).astype(np.int32)
    g = fine or fn
    e = h * (0.22 if fine else 0.6)
    ks = [V(1, -1, -1), V(-1, -1, 1), V(-1, 1, -1), V(1, 1, 1)]
    N3 = sum(k * g(P + k * e)[:, None] for k in ks)
    N3 /= np.maximum(ln(N3), 1e-9)[:, None]
    # what a corner sees, out along its normal; and an edge (more is seen just beside it) from a hollow
    occ = np.zeros(len(P), F)
    tot = 0.0
    for j, a in enumerate((0.18, 0.42, 0.8, 1.5)):
        r = ao * a
        occ += np.clip(1.0 - g(P + N3 * r) / r, 0, 1) * (0.62 ** j)
        tot += 0.62 ** j
    A = np.clip(1.0 - 1.25 * occ / tot, 0.04, 1)
    r = h * 1.6
    C = np.clip(0.5 + (g(P + N3 * r) - r) / r * 1.2 - g(P - N3 * r) / r * 0.0 - (g(P - N3 * r) + r) / r * 1.2 * -1.0, 0, 1)
    # Godot's front faces are laid the other way round
    q = ln(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]))
    T = T[q > 1e-12]
    fn3 = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    flip = np.einsum('ij,ij->i', fn3, N3[T].mean(1)) > 0
    T[flip] = T[flip][:, ::-1]
    # what is told of a corner is evened out with what is told of those next to it: else the grid it was cut on shows in every polished place, as dots
    E = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    n1 = np.maximum(np.bincount(E.ravel(), minlength=len(P)), 1).astype(F)
    W = np.concatenate([N3, A[:, None]], 1).astype(F)      # (not the edges: they are where the gilding is)
    for _ in range(2):
        S = np.stack([np.bincount(E[:, 0], W[E[:, 1], j], len(P)) + np.bincount(E[:, 1], W[E[:, 0], j], len(P)) for j in range(4)], 1).astype(F)
        W = 0.4 * W + 0.6 * S / n1[:, None]
    N3 = W[:, :3] / np.maximum(ln(W[:, :3]), 1e-9)[:, None]
    return P, N3.astype(F), np.stack([np.clip(W[:, 3], 0, 1), C], 1).astype(F), T


# ------------------------------------------------------------------ a body
def hand(p, at, along, palm, curl=0.0, side=1.0, r=1.0, spread=0.12, thumb=0.6):
    """a hand from the wrist `at`, its fingers along `along`, its palm turned to `palm`. curl 0 open .. 1 a fist (or five of them: the thumb's, then the four
    fingers' from the forefinger on). side 1: the thumb to the left of who looks into the palm with the fingers up"""
    curls = [curl] * 5 if np.isscalar(curl) else list(curl)
    curl = curls[0]
    y = unit(along)
    z = np.asarray(palm, F)
    z = unit(z - y * float(z @ y))
    x = np.cross(y, z) * side
    B = np.stack([x, y, z], 1).astype(F)
    q = (p - V(*at)) @ B
    d = box(q, (0, 0.050, 0), (0.041 * r, 0.050, 0.0145 * r), 0.014 * r)
    d = smin(d, ell(q, (-0.022, 0.040, 0.008), (0.020 * r, 0.032, 0.013 * r)), 0.012)      # (the ball of the thumb)
    d = smin(d, ell(q, (0.026, 0.036, 0.006), (0.016 * r, 0.034, 0.011 * r)), 0.012)
    for j, (x0, l) in enumerate(((-0.030, 0.078), (-0.010, 0.088), (0.011, 0.082), (0.031, 0.064))):
        a = (j - 1.5) * spread
        pt = V(x0 * (0.6 + 0.4 * r), 0.094, 0.0)
        pts = [pt]
        cf = curls[j + 1]
        th = 0.10 + cf * 0.55
        for s, f in enumerate((0.46, 0.30, 0.24)):
            pt = pt + l * f * V(np.sin(a) * np.cos(th), np.cos(a) * np.cos(th), np.sin(th))
            pts.append(pt)
            th += 0.16 + cf * 1.25
        d = smin(d, chain(q, pts, [0.0098 * r, 0.0092 * r, 0.0084 * r, 0.0070 * r], 0.004), 0.008)
    t0 = V(-0.034, 0.022, 0.006)
    t1 = V(-0.034 - 0.036 * thumb, 0.056, 0.012 + 0.020 * curl)
    t2 = V(-0.040 - 0.034 * thumb + 0.030 * curl, 0.092 - 0.010 * curl, 0.018 + 0.030 * curl)
    d = smin(d, chain(q, [t0, t1, t2], [0.0135 * r, 0.0110 * r, 0.0085 * r], 0.005), 0.010)
    return d


def arm(p, sh, el, wr, r=1.0):
    sh, el, wr = (np.asarray(q, F) for q in (sh, el, wr))
    d = limb(p, sh, el, 0.050 * r, 0.036 * r)
    m = sh + (el - sh) * 0.42
    d = smin(d, limb(p, m + (sh - m) * 0.3, m, 0.050 * r, 0.047 * r), 0.03)
    d = smin(d, limb(p, el, el + (wr - el) * 0.35, 0.037 * r, 0.041 * r), 0.03)
    return smin(d, limb(p, el + (wr - el) * 0.35, wr, 0.041 * r, 0.025 * r), 0.03)


def about(p, c=(0, 0), z=1.0):
    return np.arctan2(p[:, 0] - c[0], (p[:, 2] - c[1]) * z)


# ------------------------------------------------------------------ the giant with his back to the door
def idol():
    """seated, legs crossed; eight open hands held out behind his back, palm up, and a ninth in front of him with a blade in it. He bows his head. No face: a frame
    with eight claws (`rim`) stands where it would be, and what it holds is a looking-glass, which bn_z_temple.gd hangs in it (FACE there is `glass` here). What is
    seen of him first is his back: hence the plait, as long as a man is, with eight cords round it"""
    sh = [(0.205, 0.600, -0.005), (0.215, 0.585, -0.025), (0.205, 0.560, -0.040), (0.185, 0.530, -0.050)]
    to = [(0.640, 0.700, -0.330), (0.520, 0.480, -0.440), (0.325, 0.300, -0.490), (0.115, 0.170, -0.470)]
    pole = [(0.6, -0.9, 0.35), (1.0, -0.45, 0.35), (1.0, 0.05, 0.25), (1.0, 0.35, 0.10)]
    arms = []
    for s in (-1, 1):
        for j in range(4):
            a, c = V(*sh[j]), V(*to[j])
            a[0] *= s
            c[0] *= s
            w = V(*pole[j])
            w[0] *= s
            e = ik(a, c, 0.315, 0.300, w)
            f = unit(c - e)
            f = unit(f * 0.55 + V(0.10 * s, -0.10, -1.0) * 0.55)
            arms.append((a, e, c, f, s, j))
    n_el, n_wr = V(0.315, 0.345, 0.130), V(0.225, 0.500, 0.300)

    # the head's own axes, in which it is held upright: it bows by BOW about the top of the neck
    BOW, PIV = 0.42, V(0, 0.757, 0.010)
    cb, sb = F(np.cos(BOW)), F(np.sin(BOW))

    def hd(p):
        y, z = p[:, 1] - PIV[1], p[:, 2] - PIV[2]
        return np.stack([p[:, 0], y * cb + z * sb + PIV[1], z * cb - y * sb + PIV[2]], 1).astype(F)

    def out(q):
        y, z = float(q[1] - PIV[1]), float(q[2] - PIV[2])
        return V(q[0], y * cb - z * sb + PIV[1], y * sb + z * cb + PIV[2])

    # the glass: its middle, what it looks along, its own up; half as wide, half as high; how round it is
    G_C, G_N, G_U, G_A, G_B, G_R = V(0, 0.824, 0.112), V(0, -0.242, 0.970), V(0, 0.970, 0.242), 0.064, 0.092, 0.4286

    def glass(q):
        """in the head's axes: across, up, out of it (0: its surface), and how far out of its middle (1: the edge)"""
        o = q - G_C
        a, b = o[:, 0], o @ G_U
        return a, b, o @ G_N + (a * a + b * b) / (2 * G_R), np.sqrt((a / G_A) ** 2 + (b / G_B) ** 2)

    def trunk(p, big=0.0):
        d = ell(p, (0, 0.105, -0.005), (0.200 + big, 0.135 + big, 0.165 + big))
        d = smin(d, ell(p, (0, 0.330, 0.000), (0.165 + big, 0.230 + big, 0.125 + big)), 0.09)
        d = smin(d, ell(p, (0, 0.490, 0.005), (0.218 + big, 0.155 + big, 0.138 + big)), 0.08)
        d = smin(d, limb(p, (-0.195, 0.598, -0.012), (0.195, 0.598, -0.012), 0.070 + big, 0.070 + big), 0.07)
        return smin(d, limb(p, (0, 0.590, -0.010), (0, 0.750, 0.012), 0.066 + big, 0.050 + big), 0.05)

    def legs(p, big=0.0):
        d = None
        for s in (-1, 1):
            q = limb(p, (s * 0.105, 0.095, 0.020), (s * 0.375, 0.085, 0.205), 0.100 + big, 0.074 + big)
            q = smin(q, limb(p, (s * 0.375, 0.080, 0.205), (-s * 0.060, 0.058 + 0.020 * (s > 0), 0.300), 0.066 + big, 0.047 + big), 0.05)
            d = q if d is None else smin(d, q, 0.05)
        return d

    def skin(p, fine=False):
        d = trunk(p)
        q = hd(p)
        e = smin(ell(q, (0, 0.850, 0.016), (0.083, 0.112, 0.106)), ell(q, (0, 0.797, 0.046), (0.060, 0.060, 0.062)), 0.03)
        e = smax(e, half(q, G_C - G_N * 0.016, G_N), 0.006)      # (flat in front: something else goes there)
        for s in (-1, 1):
            e = smin(e, ell(q, (s * 0.089, 0.824, 0.010), (0.012, 0.052, 0.024)), 0.010)      # (long ears)
        d = smin(d, e, 0.03)
        # the muscles of a back that is looked at by everybody
        spine = np.exp(-(p[:, 0] / 0.020) ** 2) * np.exp(-((p[:, 1] - 0.40) / 0.20) ** 2) * (p[:, 2] < 0)
        d = d + 0.013 * spine
        for s in (-1, 1):
            d = smin(d, ell(p, (s * 0.105, 0.500, -0.095), (0.070, 0.095, 0.042)), 0.035)      # (shoulder blades)
            d = smin(d, ell(p, (s * 0.060, 0.260, -0.090), (0.040, 0.130, 0.040)), 0.04)
            d = smin(d, ell(p, (s * 0.090, 0.505, 0.108), (0.085, 0.060, 0.042)), 0.035)
        for a, e, c, f, s, j in arms:
            q = arm(p, a, e, c, 0.98)
            q = smin(q, hand(p, c - f * 0.012, f, V(0.12 * s, 1.0, 0.06), 0.18, float(s), 1.12, 0.17), 0.014)
            d = smin(d, q, 0.030)
        q = arm(p, (0.200, 0.590, 0.010), n_el, n_wr, 1.0)
        q = smin(q, hand(p, n_wr, V(-0.55, 0.30, 0.80), V(-0.75, -0.10, -0.62), 0.92, -1.0, 1.12, 0.03, 0.3), 0.014)
        d = smin(d, q, 0.03)
        d = smin(d, limb(p, (-0.10, 0.060, 0.315), (0.045, 0.050, 0.330), 0.036, 0.026), 0.02)      # (a foot)
        return d

    H_C, H_R = (0, 0.874, 0.002), (0.0945, 0.106, 0.110)

    def hair(p, fine=False):
        q = hd(p)
        d = ell(q, H_C, H_R)
        a, b, w, k = glass(q)
        d = smax(d, np.where(w > -0.075, (1.17 - k) * 0.068, -9.0), 0.010)      # (it goes round what he has for a face, like a hood)
        d = smax(d, half(q, (0, 0.812, 0.036), (0, -0.80, 0.60)), 0.012)
        d = smin(d, ell(q, (0, 1.012, -0.014), (0.054, 0.062, 0.054)), 0.018)
        d = smin(d, limb(q, (0, 0.967, -0.014), (0, 0.997, -0.014), 0.042, 0.036), 0.01)
        th = np.arctan2(q[:, 0], -(q[:, 2] - 0.006))
        return d + 0.0022 * np.sin(34 * th + 9 * np.sin(q[:, 1] * 24))

    def robe(p, fine=False):
        # over the lap and round the hips, and one end of it over the left shoulder, down his back
        d = smin(trunk(p, 0.014), legs(p, 0.016), 0.05)
        th = about(p, (0, 0.05))
        r = np.sqrt(p[:, 0] ** 2 + (p[:, 2] - 0.05) ** 2)
        skirt = ell(p, (0, 0.022, 0.070), (0.400, 0.062, 0.320))
        d = smin(d, skirt, 0.05)
        low = smax(d, half(p, (0, 0.225, 0), (0.10, 1.0, 0.0)), 0.012)
        rip = 0.010 * np.sin(17 * th + 3.0 * np.sin(r * 14)) * np.clip((r - 0.12) / 0.2, 0, 1) + 0.006 * np.sin(29 * th + 1.7)
        low = low + rip * 0.9
        # the end over the shoulder: a band between two planes that slope from the left shoulder to the right hip, at his back and at his front
        n = unit((0.70, 0.72, 0.0))
        u = p @ n
        w = 0.105 + 0.030 * np.clip((0.55 - p[:, 1]) * 2.0, 0, 1)
        sl = np.abs(u - 0.390) - w
        sash = smax(trunk(p, 0.017), sl, 0.010)
        sash = smax(sash, half(p, (0, 0.15, 0), (0, -1, 0)), 0.01)
        sash = sash + 0.0045 * np.sin((u - 0.39) * 175 + 2.0 * np.sin(p[:, 1] * 9))
        return smin(low, sash, 0.015)

    def gilt(p, fine=False):
        d = np.full(len(p), 9.0, F)
        for a, e, c, f, s, j in arms:
            ax = unit(e - a)
            m = a + (e - a) * 0.52
            d = np.minimum(d, ring(p, m, ax, 0.048, 0.0085))
            d = np.minimum(d, ring(p, m + ax * 0.018, ax, 0.046, 0.0045))
            d = np.minimum(d, ball(p, m + V(0.03 * s, 0.040, -0.02) * 0.9, 0.0165))
            ax = unit(c - e)
            d = np.minimum(d, ring(p, c - ax * 0.018, ax, 0.029, 0.0075))
            d = np.minimum(d, ring(p, c - ax * 0.038, ax, 0.031, 0.0045))
        ax = unit(n_wr - n_el)
        d = np.minimum(d, ring(p, n_wr - ax * 0.02, ax, 0.030, 0.0075))
        # a collar in two rows, with eight drops down his back and one in front
        yb = 0.655 - 0.075 * np.clip((p[:, 2] + 0.02) * 6, -1, 1) - 0.9 * np.clip(0.10 - np.abs(p[:, 0]), 0, 0.10) * (p[:, 2] < 0)
        over = np.clip((0.150 - np.abs(p[:, 0] * 0.6972 + p[:, 1] * 0.7170 - 0.390)) / 0.045, 0, 1)      # (it goes over the cloth on his shoulder, not through it)
        for w, o in ((0.0100, 0.0), (0.0060, -0.026)):
            q = trunk(p, 0.010) - 0.015 * over
            d = np.minimum(d, np.sqrt(q * q + (p[:, 1] - yb - o) ** 2) - w)
        for j in range(8):
            x = (j - 3.5) * 0.034
            y0 = 0.640 + 0.35 * np.abs(x)
            y1 = 0.545 + 2.2 * x * x
            zt = -0.128 - 0.02 + 1.1 * x * x
            d = np.minimum(d, limb(p, (x, y0, -0.085), (x * 1.12, y1, zt), 0.0042, 0.0042))
            d = np.minimum(d, ell(p, (x * 1.12, y1 - 0.010, zt), (0.0095, 0.0165, 0.0080)))
        # eight cords round the plait
        for c, t, r in cords:
            d = np.minimum(d, ring(p, c, t, r, 0.0062))
            d = np.minimum(d, ring(p, c + t * 0.0105, t, r * 0.97, 0.0036))
        # a girdle
        q = trunk(p, 0.034)
        d = np.minimum(d, np.sqrt(np.maximum(np.abs(q) - 0.004, 0) ** 2 + np.maximum(np.abs(p[:, 1] - 0.215 - 0.10 * p[:, 0]) - 0.012, 0) ** 2) - 0.004)
        return d

    def crown(p, fine=False):
        """a band that sits on the hair, eight leaves, and in front, where the ninth was, what is left of it"""
        q = hd(p)
        ax = unit((0, 1.0, -0.15))
        c = V(0, 0.9205, 0.012)
        h = half(q, c, ax)
        on = np.abs(ell(q, H_C, tuple(r + 0.004 for r in H_R)))
        d = np.sqrt(np.maximum(on - 0.004, 0) ** 2 + np.maximum(np.abs(h) - 0.0115, 0) ** 2) - 0.003
        for y in (-0.0125, 0.0125):
            d = np.minimum(d, np.sqrt(on ** 2 + (h - y) ** 2) - 0.0062)
        for j in range(9):
            a = np.pi * 2 * j / 9.0
            o = V(np.sin(a), 0, np.cos(a))
            o = unit(o - ax * float(o @ ax))
            b = c + o * (0.0905 + 0.011 * float(o[2]) ** 2) + V(0, 0, -0.010)
            B = basis(o, ax)
            u = (q - b) @ np.stack([B[:, 0], ax, o], 1).astype(F)
            if j == 0:
                stump = np.maximum(np.abs(u[:, 0]) - 0.0215, np.abs(u[:, 2]) - 0.0036)
                d = np.minimum(d, np.maximum(stump, np.maximum(-u[:, 1] - 0.004, u[:, 1] - 0.024 - 0.40 * u[:, 0] - 0.0035 * np.sin(u[:, 0] * 420.0 + 1.0))) * 0.8)
                continue
            # a leaf: broad below, a point above, curling outward, with a keel; a stone at its foot
            y = u[:, 1]
            t = np.clip(y / 0.118, 0, 1)
            half_w = 0.0275 * np.maximum(np.sin(np.pi * np.clip(0.30 + 0.70 * t, 0, 1)), 0) ** 0.8 + 0.0012
            bend = 0.030 * t * t
            leaf = np.maximum(np.abs(u[:, 0]) - half_w, np.abs(u[:, 2] - bend + 0.10 * np.abs(u[:, 0])) - 0.0036)
            leaf = np.maximum(leaf, np.maximum(-y - 0.004, y - 0.118))
            d = np.minimum(d, leaf * 0.8)
            d = np.minimum(d, ell(u, (0, 0.030, 0.0085), (0.0125, 0.0165, 0.0095)))
        for s in (-1, 1):
            d = np.minimum(d, ring(q, (s * 0.097, 0.751, 0.012), (0, 0.1, 1), 0.020, 0.0055))
        return np.minimum(d, ring(q, (0, 0.964, -0.014), (0, 1, 0), 0.043, 0.008))

    def rim(p, fine=False):
        """what holds the glass: a round moulding, a cord of beads, and eight claws with a bolt each"""
        q = hd(p)
        a, b, w, k = glass(q)
        e = (k - 1.0) * (0.064 + 0.028 * np.clip(np.abs(b) / G_B, 0, 1))
        d = np.sqrt((e - 0.0045) ** 2 + (w + 0.002) ** 2) - 0.0088
        d = np.minimum(d, np.maximum(np.abs(e - 0.010) - 0.010, np.abs(w + 0.010) - 0.008))      # (its seat, on the flat of the head)
        d = np.minimum(d, np.sqrt((e + 0.0058) ** 2 + (w - 0.0010) ** 2) - 0.0030)
        for j in range(8):
            t = 2 * np.pi * (j + 0.5) / 8
            g = lambda f, h: G_C + V(1, 0, 0) * float(G_A * f * np.cos(t)) + G_U * float(G_B * f * np.sin(t)) + G_N * float(h - ((G_A * f * np.cos(t)) ** 2 + (G_B * f * np.sin(t)) ** 2) / (2 * G_R))
            d = np.minimum(d, limb(q, g(1.27, -0.010), g(1.09, 0.0135), 0.0072, 0.0068))
            d = np.minimum(d, limb(q, g(1.09, 0.0135), g(0.80, 0.0035), 0.0068, 0.0030))
            d = np.minimum(d, ball(q, g(1.27, -0.004), 0.0125))
        return d

    # the plait: it lies on whatever is behind him, from the nape to below the girdle
    zs = np.linspace(-0.34, 0.02, 181)
    P0 = []
    for y in np.linspace(0.665, 0.105, 12):
        q = np.stack([np.zeros_like(zs), np.full_like(zs, y), zs], 1).astype(F)
        on = np.minimum(robe(q), trunk(q, 0.012))
        on = np.minimum(on, trunk(q, 0.040) + 9.0 * (np.abs(y - 0.215) > 0.03))
        P0.append(V(0.010 * np.sin(y * 9.0), y, float(zs[np.argmax(on < 0.0195)])))
    way = np.stack(spline([out(V(0, 0.835, -0.108)), out(V(0, 0.785, -0.106))] + P0, 9)).astype(F)
    arc = np.concatenate([[0], np.cumsum(np.sqrt(((way[1:] - way[:-1]) ** 2).sum(1)))])
    L = float(arc[-1])

    def at(s):
        q = V(*[np.interp(s, arc, way[:, j]) for j in range(3)])
        t = unit(V(*[np.interp(min(s + 0.01, L), arc, way[:, j]) - np.interp(max(s - 0.01, 0), arc, way[:, j]) for j in range(3)]))
        return q, t

    strands = []
    for j in range(3):
        pts, rs = [], []
        for s in np.arange(0, L + 0.004, 0.009):
            q, t = at(s)
            f = 2 * np.pi * (s / 0.150 + j / 3.0)
            w = 1.0 - 0.28 * s / L
            side = V(1, 0, 0)
            back = unit(np.cross(t, side))
            pts.append(q + side * float(0.0215 * w * np.sin(f)) + back * float(-0.0105 * w * np.sin(2 * f)))
            rs.append(0.0178 * w)
        strands.append((pts, rs))
    cords = []
    for j in range(8):
        s = 0.075 + (L - 0.135) * j / 7.0
        q, t = at(s)
        cords.append((q, t, float(0.0365 * (1.0 - 0.28 * s / L))))

    def plait(p, fine=False):
        d = np.full(len(p), 9.0, F)
        for pts, rs in strands:
            for a, b, ra, rb in zip(pts[:-1], pts[1:], rs[:-1], rs[1:]):
                m = np.abs(p[:, 1] - (a[1] + b[1]) * 0.5) < 0.055
                if m.any():
                    d[m] = np.minimum(d[m], limb(p[m], a, b, ra, rb))
        far = d > 1.0
        if far.any():      # (only for the first, coarse look: how far the nearest of its way is)
            e = np.full(int(far.sum()), 9.0, F)
            for q in way[::6]:
                e = np.minimum(e, ball(p[far], q, 0.040))
            d[far] = np.maximum(e, 0.02)
        q, t = at(L)
        d = np.minimum(d, ell(p, q + t * 0.030, (0.024, 0.048, 0.019), basis(np.cross(V(1, 0, 0), t), t)))      # (the end of it, undone)
        th = np.arctan2(p[:, 0], -p[:, 2] - 0.15)
        return d + 0.0012 * np.sin(70 * (p[:, 0] * 2.0 + p[:, 1] * 1.1)) * 1.0

    def blade(p, fine=False):
        a = V(0.180, 0.500, 0.355)
        up = unit((-0.02, 1.0, 0.05))
        B = basis((0.3, 0, 1.0), up)
        q = (p - a) @ np.stack([B[:, 0], up, B[:, 2]], 1).astype(F)
        y = q[:, 1]
        w = np.where(y < 0.52, 0.017 + 0.006 * np.clip(y / 0.5, 0, 1), 0.023 * np.clip((0.62 - y) / 0.10, 0, 1))
        d = np.maximum(np.abs(q[:, 0]) + np.abs(q[:, 2]) * 2.6 - w, np.abs(y - 0.31) - 0.31) * 0.42
        d = np.minimum(d, box(q, (0, 0.045, 0), (0.060, 0.009, 0.011), 0.004))
        d = np.minimum(d, limb(q, (0, -0.075, 0), (0, 0.04, 0), 0.0115, 0.0115))
        return np.minimum(d, ball(q, (0, -0.088, 0), 0.019))

    bx = ((-0.86, -0.07, -0.72), (0.86, 1.12, 0.52))
    return {'skin': (skin, bx, 210), 'robe': (robe, ((-0.50, -0.07, -0.32), (0.50, 0.75, 0.48)), 130), 'gilt': (gilt, bx, 290),
            'hair': (hair, ((-0.13, 0.72, -0.16), (0.13, 1.09, 0.20)), 80), 'iron': (blade, ((0.08, 0.36, 0.26), (0.30, 1.16, 0.46)), 130),
            'crown': (crown, ((-0.17, 0.68, -0.14), (0.17, 1.09, 0.22)), 150), 'rim': (rim, ((-0.12, 0.64, 0.02), (0.12, 0.92, 0.20)), 130),
            'plait': (plait, ((-0.07, 0.00, -0.30), (0.07, 0.90, 0.02)), 230)}


# ------------------------------------------------------------------ the eight who lean
def giant(kind):
    """a robed figure cut out of a cliff, as wide as a door, leaning out over whoever comes by; its face is a flat scar with the marks of the chisel, where an
    iron mask is bolted on. 0: a tower held in both hands before the belly; 1: the tower on one palm, the other hand raised; 2: a hood, both hands on a staff"""
    lean = 0.20

    def bend(p):
        q = p.copy()
        y = np.clip(p[:, 1], 0, 2.2)
        q[:, 2] = p[:, 2] - lean * (y / 1.75) ** 1.6 * 1.0
        return q

    if kind == 0:
        el = [V(-0.330, 1.020, 0.060), V(0.330, 1.020, 0.060)]
        wr = [V(-0.120, 1.030, 0.290), V(0.120, 1.030, 0.290)]
        hd = [(V(0.75, 0.12, 0.62), V(0.15, 1.0, -0.15), 0.28, -1.0), (V(-0.75, 0.12, 0.62), V(-0.15, 1.0, -0.15), 0.28, 1.0)]
    elif kind == 1:
        el = [V(-0.350, 1.050, 0.050), V(0.360, 1.120, 0.090)]
        wr = [V(-0.200, 1.090, 0.310), V(0.290, 1.400, 0.250)]
        hd = [(V(0.35, 0.05, 0.93), V(0.0, 1.0, 0.0), 0.15, -1.0), (V(-0.10, 1.0, 0.12), V(-0.10, -0.10, 1.0), 0.05, 1.0)]
    else:
        el = [V(-0.330, 1.040, 0.070), V(0.330, 1.030, 0.070)]
        wr = [V(-0.075, 1.130, 0.280), V(0.080, 0.985, 0.290)]
        hd = [(V(0.85, 0.05, 0.40), V(0.2, 0.0, -1.0), 0.80, -1.0), (V(-0.85, 0.05, 0.40), V(-0.2, 0.0, -1.0), 0.80, 1.0)]
    sh = [V(-0.215, 1.420, 0.0), V(0.215, 1.420, 0.0)]

    def stone(p0, fine=False):
        p = bend(p0)
        y = p[:, 1]
        th = about(p)
        d = limb(p, (0, 0.10, -0.03), (0, 1.02, 0.0), 0.275, 0.205)
        d = smin(d, limb(p, (0, 1.00, 0.0), (0, 1.34, -0.01), 0.200, 0.215), 0.08)
        d = smin(d, limb(p, (-0.205, 1.420, -0.01), (0.205, 1.420, -0.01), 0.095, 0.095), 0.08)
        d = smin(d, limb(p, (0, 1.40, 0.0), (0, 1.56, 0.015), 0.085, 0.074), 0.05)
        # folds: down the skirt, and from the shoulders in bows across the front
        f = 0.017 * np.sin(13 * th + 1.8 * np.sin(y * 4.2)) * np.clip((1.05 - y) / 0.5, 0, 1)
        bows = np.sqrt(p[:, 0] ** 2 * 0.62 + (y - 1.62) ** 2)
        f = f + 0.013 * np.sin(bows * 62 + 1.4 * np.abs(p[:, 0]) * 4) * np.clip((y - 0.80) / 0.3, 0, 1) * np.clip((1.50 - y) / 0.1, 0, 1)
        d = d + f
        d = smin(d, limb(p, (0, 0.92, 0.0), (0, 0.98, 0.0), 0.238, 0.238), 0.02)      # (a girdle)
        # sleeves that hang
        for j in (0, 1):
            s = -1 if j == 0 else 1
            q = limb(p, sh[j], el[j], 0.095, 0.092)
            q = smin(q, limb(p, el[j], wr[j], 0.092, 0.080), 0.05)
            dn = el[j] * 0.35 + wr[j] * 0.65
            drop = 0.36 if not (kind == 1 and j == 1) else 0.30
            q = smin(q, box(p, (dn[0] + 0.02 * s, dn[1] - drop * 0.5, dn[2] - 0.045), (0.034, drop * 0.5, 0.118), 0.03), 0.06)
            q = q + 0.008 * np.sin(p[:, 2] * 74 + y * 9) * np.clip((dn[1] + 0.02 - y) / 0.1, 0, 1)
            q = smin(q, limb(p, wr[j] - unit(wr[j] - el[j]) * 0.05, wr[j], 0.036, 0.032), 0.01)
            a, z, c, si = hd[j]
            w3 = np.asarray(wr[j], F)
            q = smin(q, hand((p - w3) / 1.55, (0, 0, 0), a, z, c, si, 1.12, 0.10) * 1.55, 0.014)
            d = smin(d, q, 0.03)
        # the head: a skull, long ears, hair or a hood; and the face struck off flat
        hc = V(0, 1.690, 0.045)
        h = ell(p, hc, (0.112, 0.150, 0.130))
        if kind == 2:
            hood = ell(p, (0, 1.690, 0.005), (0.165, 0.205, 0.180))
            hood = smax(hood, -ell(p, (0, 1.665, 0.125), (0.118, 0.158, 0.130)), 0.03)
            hood = smin(hood, limb(p, (0, 1.50, -0.05), (0, 1.62, -0.05), 0.165, 0.150), 0.06)
            h = np.minimum(h, hood + 0.006 * np.sin(th * 9 + y * 20))
        else:
            for s in (-1, 1):
                h = smin(h, ell(p, (s * 0.118, 1.655, 0.030), (0.018, 0.078, 0.034)), 0.012)
            top = ell(p, (0, 1.735, 0.015), (0.126, 0.128, 0.138))
            top = smax(top, half(p, (0, 1.735, 0.080), (0, -0.55, 0.83)), 0.012)
            top = smin(top, ell(p, (0, 1.885, 0.0), (0.070, 0.070, 0.070)), 0.03)
            top = smin(top, ring(p, (0, 1.845, 0.0), (0, 1, 0), 0.062, 0.016), 0.01)
            cur = 0.007 * np.sin(p[:, 0] * 95) * np.sin(y * 95) if kind == 0 else 0.006 * np.sin(about(p) * 22)
            h = np.minimum(h, top - cur)
        d = smin(d, h, 0.03)
        fl = half(p, (0, 1.680, 0.118), (0, 0.10, 1.0))
        fl = fl - 0.007 * np.sin(p[:, 0] * 88 + y * 60) * (np.abs(p[:, 0]) < 0.14) - 0.004 * noise(p, 70, 5)
        d = np.where((y > 1.545) & (y < 1.90), smax(d, fl, 0.006), d)
        # what holds it to the cliff, and what the water did
        d = smin(d, box(p, (0, 0.86, -0.30), (0.215, 0.90, 0.16), 0.10), 0.12)
        d = d + 0.010 * noise(p, 9, 1) + 0.005 * noise(p, 26, 2)
        drip = np.clip(np.sin(p[:, 0] * 31 + 2 * np.sin(p[:, 0] * 7)), 0, 1) ** 3
        d = d + 0.010 * drip * np.clip((1.2 - y), 0, 1)
        d = smin(d, box(p, (0, 0.02, 0.0), (0.42, 0.10, 0.36), 0.05), 0.05)
        if fine:
            d = d + 0.0025 * noise(p, 90, 3) + 0.0016 * np.sin(y * 240 + p[:, 0] * 90) * (noise(p, 8, 4) > 0.1)
        return d * 0.92

    return {'stone': (stone, ((-0.62, -0.05, -0.50), (0.62, 2.06, 0.78)), 170)}


# ------------------------------------------------------------------ an arm out of a wall, with a lamp in its hand
def sconce():
    """from the wall at z 0: sleeve, forearm, a fist round a stem. The lamp stands on (0, 0.30, 0.42)"""
    el, wr = V(0, -0.10, 0.10), V(0, 0.095, 0.385)

    def skin(p, fine=False):
        d = limb(p, el, el + (wr - el) * 0.35, 0.040, 0.044)
        d = smin(d, limb(p, el + (wr - el) * 0.35, wr, 0.044, 0.027), 0.03)
        for s, x in ((-1, 0.010), (1, -0.006)):      # (sinews)
            a = wr + V(x, 0.028, -0.01)
            d = smin(d, limb(p, a - (wr - el) * 0.42, a, 0.006, 0.005), 0.012)
        return smin(d, hand(p, wr - unit(wr - el) * 0.010, V(0.15, 0.55, 0.80), V(-0.98, 0.0, 0.18), 0.88, -1.0, 1.10, 0.02, 0.3), 0.012)

    def robe(p, fine=False):
        d = limb(p, (0, -0.16, -0.06), el + (wr - el) * 0.10, 0.098, 0.082)
        ax = unit(wr - el)
        cut = half(p, el + ax * 0.115, ax)
        d = smax(d, cut, 0.008)
        q = p - el
        t = np.arctan2(q[:, 0], q @ unit(np.cross(ax, (1, 0, 0))))
        d = d + 0.0065 * np.sin(9 * t + 40 * (q @ ax) * 0.4) + 0.003 * np.sin(17 * t)
        inner = limb(p, el + ax * 0.03, el + ax * 0.3, 0.064, 0.070)
        d = smax(d, -inner, 0.006)
        return np.maximum(d, -p[:, 2] - 0.02)

    def gilt(p, fine=False):
        ax = unit(wr - el)
        d = ring(p, wr - ax * 0.028, ax, 0.031, 0.0060)
        d = np.minimum(d, ring(p, wr - ax * 0.044, ax, 0.033, 0.0036))
        a = V(-0.022, 0.125, 0.425)
        d = np.minimum(d, limb(p, a + V(0, -0.105, 0), a + V(0, 0.115, 0), 0.0085, 0.0085))
        d = np.minimum(d, ell(p, a + V(0, -0.115, 0), (0.016, 0.022, 0.016)))
        return np.minimum(d, ring(p, a + V(0, 0.085, 0), (0, 1, 0), 0.012, 0.006))

    bx = ((-0.16, -0.30, -0.02), (0.16, 0.30, 0.52))
    return {'skin': (skin, bx, 105), 'robe': (robe, bx, 84), 'gilt': (gilt, bx, 120)}


# ------------------------------------------------------------------ the beast by the stair
def lion():
    """a snow lion as they carve them there, sitting up, his mane in curls; he looks over his shoulder. 1.5 m high"""
    def body(p, fine=False):
        d = ell(p, (0, 0.52, -0.20), (0.230, 0.330, 0.300), basis((0, 0.45, 1)))
        d = smin(d, ell(p, (0, 0.80, 0.060), (0.225, 0.290, 0.215)), 0.12)
        for s in (-1, 1):
            d = smin(d, limb(p, (s * 0.150, 0.72, 0.150), (s * 0.150, 0.36, 0.230), 0.105, 0.070), 0.07)
            d = smin(d, limb(p, (s * 0.150, 0.36, 0.230), (s * 0.150, 0.09, 0.240), 0.070, 0.062), 0.04)
            d = smin(d, ell(p, (s * 0.155, 0.060, 0.300), (0.085, 0.062, 0.110)), 0.03)
            d = smin(d, ell(p, (s * 0.205, 0.270, -0.180), (0.120, 0.235, 0.240)), 0.06)
            d = smin(d, ell(p, (s * 0.230, 0.060, 0.030), (0.080, 0.060, 0.150)), 0.04)
            for j in range(3):      # toes
                d = d + 0.010 * np.exp(-((p[:, 0] - s * 0.155 - (j - 1) * 0.045) / 0.008) ** 2) * (p[:, 2] > 0.32) * (p[:, 1] < 0.12)
        # the head, turned
        B = basis((0.55, -0.10, 1.0))
        q = (p - V(0.03, 1.215, 0.16)) @ B
        h = ell(q, (0, 0, 0), (0.185, 0.175, 0.190))
        h = smin(h, box(q, (0, -0.055, 0.165), (0.110, 0.070, 0.090), 0.05), 0.05)
        h = smin(h, ell(q, (0, 0.000, 0.250), (0.052, 0.034, 0.032)), 0.02)
        m = box(q, (0, -0.100, 0.215), (0.092, 0.036, 0.120), 0.02)
        h = smax(h, -m, 0.012)
        h = smin(h, box(q, (0, -0.165, 0.130), (0.082, 0.022, 0.092), 0.02), 0.03)
        for s in (-1, 1):
            h = smax(h, -ball(q, (s * 0.078, 0.050, 0.168), 0.036), 0.01)
            h = smin(h, ball(q, (s * 0.076, 0.046, 0.158), 0.031), 0.004)
            h = smin(h, limb(q, (s * 0.030, 0.085, 0.180), (s * 0.125, 0.115, 0.135), 0.024, 0.018), 0.012)
            h = smin(h, ell(q, (s * 0.165, 0.110, 0.0), (0.030, 0.070, 0.050)), 0.02)
            for z in (0.0, 1.0):
                h = np.minimum(h, limb(q, (s * 0.056, -0.075, 0.238), (s * 0.052, -0.128, 0.246), 0.013, 0.003))
                h = np.minimum(h, limb(q, (s * 0.060, -0.150, 0.205), (s * 0.058, -0.100, 0.215), 0.012, 0.003))
        d = smin(d, h, 0.05)
        # a tail that stands up like a flame
        d = smin(d, chain(p, spline([(0, 0.25, -0.44), (0, 0.55, -0.58), (0.03, 0.90, -0.52), (0.0, 1.10, -0.60)], 4), np.linspace(0.05, 0.03, 13).tolist(), 0.02), 0.04)
        d = smin(d, ell(p, (0, 0.96, -0.55), (0.075, 0.22, 0.10)) + 0.012 * np.sin(p[:, 1] * 60 + 3 * np.abs(p[:, 0]) * 40), 0.03)
        return d

    def mane(p, fine=False):
        B = basis((0.55, -0.10, 1.0))
        d = np.full(len(p), 9.0, F)
        rows = [(0.0, 0.225, 14, -0.045), (0.0, 0.250, 15, -0.115), (0.0, 0.235, 13, -0.185)]
        for r, (o, R, n, z) in enumerate(rows):
            for j in range(n):
                a = 2 * np.pi * (j + 0.5 * (r % 2)) / n
                c = V(0.03, 1.195, 0.16) + B @ V(np.cos(a) * R * 0.93, np.sin(a) * R + (-0.02), z)
                d = np.minimum(d, ball(p, c, 0.052))
        for r in range(4):
            for j in range(7 - r % 2):
                x = (j - (6 - r % 2) * 0.5) * 0.068
                d = np.minimum(d, ball(p, (x, 1.03 - r * 0.075, 0.245 - 0.9 * x * x - 0.012 * r), 0.044))
        for s in (-1, 1):
            for j in range(4):
                d = np.minimum(d, ball(p, (s * (0.225 + 0.012 * j), 0.40 - 0.085 * j, -0.05 - 0.02 * j), 0.040))
        # every curl a spiral
        return d + 0.006 * np.sin(p[:, 0] * 120) * np.sin(p[:, 1] * 120 + 1.0) * np.sin(p[:, 2] * 120)

    def gilt(p, fine=False):
        d = np.full(len(p), 9.0, F)
        for j in range(9):
            a = (j - 4) * 0.27
            c = V(np.sin(a) * 0.235, 0.985 - 0.02 * np.cos(a), 0.05 + np.cos(a) * 0.262)
            d = np.minimum(d, ell(p, c - V(0, 0.040, 0), (0.024, 0.030, 0.024)))
        return d

    return {'body': (body, ((-0.42, -0.02, -0.75), (0.45, 1.52, 0.56)), 112), 'mane': (mane, ((-0.36, 0.05, -0.18), (0.42, 1.52, 0.42)), 104)}


# ------------------------------------------------------------------ a deer, lying, looking up
def deer(stag):
    def body(p, fine=False):
        d = ell(p, (0, 0.24, -0.10), (0.150, 0.185, 0.330))
        d = smin(d, ell(p, (0, 0.30, 0.170), (0.130, 0.175, 0.170)), 0.10)
        d = smin(d, limb(p, (0, 0.38, 0.215), (0, 0.72, 0.330), 0.098, 0.056), 0.08)
        d = smin(d, ell(p, (0, 0.780, 0.370), (0.056, 0.060, 0.090), basis((0, -0.30, 1.0))), 0.03)
        d = smin(d, limb(p, (0, 0.765, 0.420), (0, 0.735, 0.520), 0.040, 0.026), 0.025)
        for s in (-1, 1):
            d = smin(d, ell(p, (s * 0.090, 0.845, 0.310), (0.018, 0.070, 0.032), basis((s * 0.3, 0.2, 1.0), (s * 0.9, 1.0, -0.4))), 0.012)
            d = smin(d, ell(p, (s * 0.120, 0.170, -0.260), (0.090, 0.150, 0.170)), 0.05)
            d = smin(d, chain(p, [(s * 0.13, 0.10, -0.30), (s * 0.17, 0.05, -0.02), (s * 0.165, 0.035, -0.20)], [0.05, 0.030, 0.020], 0.02), 0.03)
            d = smin(d, chain(p, [(s * 0.10, 0.20, 0.24), (s * 0.115, 0.06, 0.42), (s * 0.105, 0.035, 0.24)], [0.055, 0.032, 0.020], 0.02), 0.03)
            d = smin(d, ball(p, (s * 0.046, 0.795, 0.385), 0.013), 0.006)
        d = smin(d, limb(p, (0, 0.30, -0.42), (0, 0.25, -0.50), 0.030, 0.012), 0.03)
        if stag:
            for s in (-1, 1):
                a = spline([(s * 0.030, 0.835, 0.335), (s * 0.085, 0.985, 0.250), (s * 0.170, 1.110, 0.220), (s * 0.165, 1.260, 0.270)], 4)
                d = smin(d, chain(p, a, np.linspace(0.017, 0.007, len(a)).tolist(), 0.004), 0.01)
                d = smin(d, limb(p, (s * 0.062, 0.930, 0.282), (s * 0.075, 0.985, 0.400), 0.011, 0.004), 0.008)
                d = smin(d, limb(p, (s * 0.130, 1.060, 0.224), (s * 0.120, 1.160, 0.330), 0.010, 0.004), 0.008)
                d = smin(d, limb(p, (s * 0.170, 1.110, 0.220), (s * 0.245, 1.200, 0.180), 0.010, 0.004), 0.008)
        else:
            d = smin(d, limb(p, (0, 0.835, 0.345), (0, 0.985, 0.300), 0.016, 0.005), 0.012)      # (the hind has one horn: she is no hind)
        return d

    return {'gilt': (body, ((-0.30, -0.01, -0.56), (0.30, 1.30, 0.58)), 104)}


# ------------------------------------------------------------------ one of nine: a lacquer man in a robe, sitting
def sitter():
    """a seated figure in a robe that spreads round it, hands in its sleeves, a great turban. The mask (bn_masks: abbot) goes on at (0, 0.88, 0.17)"""
    def robe(p, fine=False):
        th = about(p, (0, 0.03))
        r = np.sqrt(p[:, 0] ** 2 + (p[:, 2] - 0.03) ** 2)
        d = ell(p, (0, 0.10, 0.06), (0.440, 0.150, 0.360))
        d = smin(d, limb(p, (0, 0.18, -0.02), (0, 0.52, -0.02), 0.225, 0.190), 0.12)
        d = smin(d, limb(p, (-0.185, 0.605, -0.02), (0.185, 0.605, -0.02), 0.090, 0.090), 0.08)
        d = smin(d, limb(p, (0, 0.62, -0.01), (0, 0.76, 0.0), 0.085, 0.075), 0.05)
        for s in (-1, 1):
            d = smin(d, limb(p, (s * 0.225, 0.590, -0.01), (s * 0.315, 0.350, 0.080), 0.090, 0.100), 0.06)
            d = smin(d, limb(p, (s * 0.315, 0.350, 0.080), (s * 0.040, 0.285, 0.260), 0.105, 0.115), 0.06)
        d = d + 0.013 * np.sin(13 * th + 2.6 * np.sin(r * 11 + 1.5 * np.sin(th * 2))) * np.clip((r - 0.16) / 0.2, 0, 1) * np.clip((0.40 - p[:, 1]) / 0.25, 0, 1)
        # what hangs from the shoulders falls in bows that cross at the breast, and creases at the elbow; no two alike
        w = 0.35 * noise(p, 7, 4)
        s1 = np.sqrt((p[:, 0] - 0.20) ** 2 + (p[:, 1] - 0.74) ** 2)
        s2 = np.sqrt((p[:, 0] + 0.20) ** 2 + (p[:, 1] - 0.74) ** 2)
        c1 = 1.0 - np.abs(np.sin(s1 * 26 + w * 5)) ** 0.45
        c2 = 1.0 - np.abs(np.sin(s2 * 24 + 1.1 - w * 4)) ** 0.45
        up = np.clip((p[:, 1] - 0.33) / 0.12, 0, 1) * np.clip((0.68 - p[:, 1]) / 0.06, 0, 1)
        d = d - 0.0085 * (c1 * (p[:, 0] < 0.13) + c2 * (p[:, 0] > -0.13)) * up
        # one side of the robe is laid over the other, left over right, as the dead wear it: two edges that cross once, and never at the same height
        def over(x0, y0, x1, y1):
            L = np.hypot(x1 - x0, y1 - y0)
            return ((p[:, 0] - x0) * (y1 - y0) - (p[:, 1] - y0) * (x1 - x0)) / L
        front = np.clip((p[:, 2] - 0.02) / 0.05, 0, 1) * np.clip((p[:, 1] - 0.34) / 0.05, 0, 1) * np.clip((0.78 - p[:, 1]) / 0.04, 0, 1)
        e1 = over(-0.085, 0.740, 0.150, 0.360) + 0.05 * (p[:, 1] - 0.55) ** 2
        e2 = -over(0.085, 0.740, -0.060, 0.520)
        d = d - 0.011 * front / (1 + np.exp(np.clip(-e2 / 0.0022, -40, 40))) * np.clip((p[:, 1] - 0.485) / 0.03, 0, 1)
        d = d - 0.015 * front / (1 + np.exp(np.clip(-e1 / 0.0022, -40, 40)))
        return np.maximum(d, -p[:, 1])

    def turban(p, fine=False):
        c = V(0, 1.010, -0.005)
        d = ell(p, c, (0.205, 0.150, 0.215), basis((0, 0.16, 1.0)))
        d = smin(d, ell(p, (0, 1.150, -0.02), (0.105, 0.105, 0.110)), 0.05)
        q = p - c
        u = q[:, 1] + 0.30 * np.abs(q[:, 0]) * np.where(q[:, 2] > 0, 1.0, -0.6)
        d = d + 0.0085 * np.abs(np.sin(u * 62 + 0.8 * np.sin(q[:, 0] * 20)))
        d = smin(d, ell(p, (0, 0.880, 0.000), (0.118, 0.150, 0.130)), 0.02)
        d = smin(d, chain(p, [(0.05, 0.94, -0.16), (0.09, 0.72, -0.21), (0.08, 0.45, -0.235)], [0.050, 0.062, 0.050], 0.03) + 0.006 * np.sin(p[:, 0] * 130), 0.02)
        return d

    return {'robe': (robe, ((-0.50, -0.02, -0.36), (0.50, 0.86, 0.50)), 84), 'turban': (turban, ((-0.26, 0.36, -0.32), (0.26, 1.30, 0.26)), 74)}


# ------------------------------------------------------------------ asleep under the ceiling
def sleeper(kind):
    """on his side, wound in black, in a hammock's curve: his length along x, his middle at the origin, hanging from y 0"""
    def body(p0, fine=False):
        p = p0.copy()
        p[:, 1] = p0[:, 1] + 0.42 * (1.0 - (p0[:, 0] / 1.05) ** 2)      # (a hammock's sag)
        k = 0.10 if kind == 0 else -0.06
        d = limb(p, (-0.40, 0.17, 0.0), (0.10, 0.16, 0.02), 0.165, 0.150)
        d = smin(d, ell(p, (-0.63, 0.185, 0.02 + k * 0.3), (0.130, 0.110, 0.108)), 0.05)
        d = smin(d, limb(p, (0.10, 0.16, 0.02), (0.50, 0.17, k * 1.3), 0.140, 0.100), 0.06)
        d = smin(d, limb(p, (0.50, 0.17, k * 1.3), (0.92, 0.12, -k * 0.4), 0.092, 0.060), 0.05)
        d = smin(d, chain(p, [(-0.36, 0.28, 0.03), (-0.12, 0.30, 0.10), (-0.40, 0.27, 0.12)], [0.060, 0.050, 0.040], 0.03), 0.04)
        wind = p[:, 0] * 58 + 7 * p[:, 1] + 3 * np.sin(p[:, 2] * 12)
        return d + 0.0055 * np.sin(wind) + 0.004 * np.sin(wind * 0.43 + 2)

    return {'body': (body, ((-0.84, -0.50, -0.30), (1.04, 0.14, 0.32)), 84)}


def dangle():
    """an arm that has slipped out of a hammock: over the rim at the origin, and down; +z is out into the room"""
    def skin(p, fine=False):
        d = limb(p, (0.0, -0.070, 0.052), (0.004, -0.235, 0.060), 0.0390, 0.0255)
        return smin(d, hand(p, (0.004, -0.235, 0.060), (0.05, -1.0, 0.06), (-0.25, 0.0, -1.0), 0.22, 1.0, 0.98, 0.09), 0.012)

    def sleeve(p, fine=False):
        d = chain(p, [(0.02, 0.030, -0.230), (0.0, 0.050, -0.020), (0.0, 0.015, 0.040), (0.0, -0.105, 0.054)], [0.060, 0.056, 0.053, 0.047], 0.03)
        w = p[:, 1] * 95 + 9 * p[:, 2] + 2.4 * np.sin(p[:, 0] * 30 + 1.0)      # (bands wound round it, as on the rest of him)
        d = d + 0.0032 * np.sin(w) + 0.002 * np.sin(w * 0.37 + 2)
        return np.maximum(d, -(p[:, 1] + 0.112 - 0.05 * p[:, 0]))

    return {'skin': (skin, ((-0.075, -0.450, -0.010), (0.075, -0.060, 0.115)), 62), 'sleeve': (sleeve, ((-0.080, -0.125, -0.310), (0.100, 0.130, 0.130)), 50)}


def shank():
    """a leg that hangs out of a hammock from the knee, the toes down; the great toe, which has a thread on it, ends at TOE (bn_sculpt.gd)"""
    an = V(0.0, -0.350, 0.062)
    f = unit((0.0, -0.86, 0.51))           # (along the foot)
    up = unit(np.cross(V(1, 0, 0), f))     # (out of its back, up and forward)
    B = np.stack([V(1, 0, 0), up, f], 1).astype(F)
    if float(up[2]) < 0:
        B[:, 1] *= -1

    def skin(p, fine=False):
        q = (p - an) @ B                   # x across, y out of the instep, z toward the toes
        q[:, 2] += 0.055
        q[:, 1] += 0.075
        d = ell(q, (0, 0.036, 0.034), (0.030, 0.036, 0.038))
        d = smin(d, limb(q, (0.004, 0.048, 0.045), (0.004, 0.036, 0.165), 0.034, 0.029), 0.03)
        d = smin(d, ell(q, (0.002, 0.024, 0.178), (0.045, 0.024, 0.046)), 0.025)
        d = smin(d, limb(q, (0, 0.098, 0.050), (-0.006, 0.044, 0.165), 0.032, 0.021), 0.03)
        for s in (-1, 1):
            d = smin(d, ball(q, (s * 0.030, 0.088 + 0.004 * s, 0.052), 0.0125), 0.012)
        for x, z0, z1, r in ((-0.029, 0.196, 0.249, 0.0142), (-0.006, 0.206, 0.243, 0.0094), (0.012, 0.202, 0.234, 0.0090), (0.028, 0.194, 0.222, 0.0085), (0.042, 0.184, 0.207, 0.0080)):
            d = smin(d, chain(q, [(x, 0.026, z0), (x, 0.027, (z0 + z1) / 2), (x, 0.017, z1)], [r, r * 0.98, r * 0.92], 0.004), 0.006)
        return smin(d, limb(p, an + V(0, 0.005, 0), (0.0, -0.190, 0.060), 0.034, 0.040), 0.03)

    def sleeve(p, fine=False):
        d = chain(p, [(-0.03, 0.020, -0.270), (0.0, 0.066, -0.020), (0.0, 0.022, 0.050), (0.0, -0.130, 0.060), (0.0, -0.265, 0.061)], [0.080, 0.076, 0.070, 0.062, 0.047], 0.04)
        w = p[:, 1] * 80 + 10 * p[:, 2] + 2.0 * np.sin(p[:, 0] * 26 + 2.0)
        d = d + 0.0036 * np.sin(w) + 0.0022 * np.sin(w * 0.41 + 1)
        return np.maximum(d, -(p[:, 1] + 0.272 + 0.06 * p[:, 0]))

    return {'skin': (skin, ((-0.080, -0.600, -0.050), (0.080, -0.180, 0.200)), 70), 'sleeve': (sleeve, ((-0.130, -0.290, -0.375), (0.110, 0.170, 0.150)), 54)}


def hush():
    """a right arm lifted, one finger before the lips: a man's who stands on y 0 at the origin and looks to +z (his lips at y 1.555, z .125)"""
    wr = (-0.022, 1.432, 0.170)

    def skin(p, fine=False):
        d = limb(p, (-0.130, 1.285, 0.150), wr, 0.0385, 0.0262)
        return smin(d, hand(p, wr, (0.16, 1.0, -0.10), (1.0, -0.10, 0.10), (0.75, 0.0, 0.92, 0.96, 1.0), 1.0, 0.98, 0.04), 0.012)

    def sleeve(p, fine=False):
        d = chain(p, [(-0.175, 1.385, -0.015), (-0.232, 1.170, 0.085), (-0.150, 1.262, 0.142), (-0.118, 1.300, 0.152)], [0.078, 0.066, 0.062, 0.072], 0.05)
        w = p[:, 1] * 62 + 16 * p[:, 0] + 2.0 * np.sin(p[:, 2] * 24)
        d = d + 0.0040 * np.sin(w) + 0.0024 * np.sin(w * 0.43 + 1)
        cut = (p - V(-0.112, 1.306, 0.154)) @ unit((0.60, 0.80, 0.06))
        return np.maximum(d, cut)

    return {'skin': (skin, ((-0.200, 1.220, 0.080), (0.060, 1.660, 0.260)), 72), 'sleeve': (sleeve, ((-0.320, 1.080, -0.110), (-0.010, 1.480, 0.240)), 50)}


# ------------------------------------------------------------------ a yak's skull
def skull():
    """its face to +z and down, on a wall at z 0; the horns are 1.15 m across"""
    def bone(p, fine=False):
        d = ell(p, (0, 0.10, 0.10), (0.120, 0.120, 0.105))
        d = smin(d, limb(p, (0, 0.03, 0.140), (0, -0.330, 0.170), 0.088, 0.050), 0.05)
        d = smin(d, box(p, (0, -0.330, 0.165), (0.058, 0.060, 0.036), 0.026), 0.03)
        for s in (-1, 1):
            d = smin(d, limb(p, (s * 0.070, 0.135, 0.090), (s * 0.165, 0.150, 0.080), 0.052, 0.046), 0.03)
            d = smin(d, chain(p, [(s * 0.115, 0.02, 0.130), (s * 0.095, -0.085, 0.150), (s * 0.062, -0.16, 0.155)], [0.030, 0.024, 0.020], 0.01), 0.02)
            d = smax(d, -ell(p, (s * 0.094, 0.030, 0.160), (0.040, 0.046, 0.075)), 0.008)
            d = smax(d, -ell(p, (s * 0.022, -0.285, 0.215), (0.015, 0.060, 0.035)), 0.008)
        d = d + 0.0035 * np.exp(-((p[:, 0] + 0.006 * np.sin(p[:, 1] * 80)) / 0.004) ** 2) + 0.004 * noise(p, 34, 8)
        return d + (0.0015 * noise(p, 160, 9) if fine else 0)

    def horn(p, fine=False):
        d = np.full(len(p), 9.0, F)
        for s in (-1, 1):
            a = spline([(s * 0.150, 0.150, 0.080), (s * 0.300, 0.160, 0.100), (s * 0.470, 0.230, 0.150), (s * 0.560, 0.390, 0.150), (s * 0.500, 0.560, 0.090)], 5)
            d = np.minimum(d, chain(p, a, (0.052 * (1 - np.linspace(0, 1, len(a)) ** 1.7) + 0.004).tolist(), 0.01))
        th = np.abs(p[:, 0])
        return d + 0.0022 * np.sin(th * 210) * np.clip((0.42 - th) / 0.15, 0, 1)

    return {'bone': (bone, ((-0.26, -0.44, -0.02), (0.26, 0.26, 0.26)), 100), 'horn': (horn, ((-0.64, 0.05, -0.02), (0.64, 0.62, 0.24)), 110)}


# ------------------------------------------------------------------ the Damsel, with nothing in her arms
def damsel():
    """marble, veiled, standing; her arms are held round an instrument that has been sawn out of them"""
    def stone(p, fine=False):
        y = p[:, 1]
        th = about(p)
        sway = 0.030 * np.sin(y * 2.2)
        q = p.copy()
        q[:, 0] = p[:, 0] - sway
        d = limb(q, (0, 0.10, 0.0), (0, 0.88, 0.0), 0.225, 0.150)
        d = smin(d, limb(q, (0, 0.90, 0.0), (0, 1.12, 0.0), 0.135, 0.120), 0.08)
        d = smin(d, ell(q, (0, 1.260, 0.015), (0.165, 0.125, 0.115)), 0.07)
        d = smin(d, limb(q, (-0.140, 1.360, 0.0), (0.140, 1.360, 0.0), 0.055, 0.055), 0.06)
        d = d + 0.014 * np.sin(17 * th + 2.6 * np.sin(y * 3.0 + 0.7)) * np.clip((1.0 - y) / 0.6, 0, 1)
        for s, el, wr, al, pa in ((-1, (-0.275, 1.090, 0.080), (-0.110, 1.080, 0.300), (0.85, 0.10, 0.45), (0.1, 1.0, -0.2)), (1, (0.270, 1.120, 0.090), (0.130, 1.240, 0.300), (-0.80, 0.0, 0.50), (0.0, -1.0, -0.1))):
            a = arm(q, (s * 0.165, 1.350, 0.0), el, wr, 0.86)
            a = smin(a, hand(q, wr, al, pa, 0.35, float(-s), 0.92, 0.10), 0.01)
            d = smin(d, a, 0.03)
        # the veil: over her head, down to the elbows, the face only guessed at
        v = ell(q, (0, 1.575, 0.010), (0.112, 0.140, 0.125))
        v = smin(v, ell(q, (0, 1.545, 0.095), (0.050, 0.075, 0.040)), 0.04)
        v = smin(v, ell(q, (0, 1.565, 0.132), (0.015, 0.032, 0.016)), 0.02)      # (a nose under it)
        v = smin(v, limb(q, (0, 1.48, -0.02), (0, 1.22, -0.05), 0.105, 0.200), 0.07)
        rip = np.sin(23 * np.arctan2(q[:, 0], q[:, 2] + 0.02) + 6 * np.sin(y * 5)) * np.clip((1.52 - y) / 0.2, 0, 1)
        front = np.clip((q[:, 2] + 0.02) / 0.06, 0, 1)
        v = v + 0.007 * rip * (1 - 0.6 * front)
        v = smax(v, half(q, (0, 1.19, 0), (0, -1, 0)), 0.02)
        d = smin(d, v, 0.014)
        d = smin(d, limb(p, (0, 0.0, 0.0), (0, 0.06, 0.0), 0.27, 0.25), 0.03)
        return np.maximum(d, -p[:, 1])

    def scar(p, fine=False):
        """where it was sawn: two stumps, rough"""
        d = box(p, (-0.030, 1.135, 0.345), (0.060, 0.022, 0.030), 0.004)
        d = np.minimum(d, box(p, (0.055, 1.175, 0.330), (0.030, 0.030, 0.028), 0.004))
        return d + 0.006 * noise(p, 120, 3)

    return {'stone': (stone, ((-0.38, -0.02, -0.34), (0.38, 1.76, 0.44)), 190), 'scar': (scar, ((-0.11, 1.09, 0.28), (0.11, 1.22, 0.40)), 40)}


# ------------------------------------------------------------------ nobody's face
def face():
    """porcelain, life size, the middle of it at the origin: brows, a straight nose, a closed mouth, two holes. It is nobody"""
    def skin(p, fine=False):
        d = ell(p, (0, 0.0, -0.012), (0.071, 0.104, 0.066))
        d = smin(d, ell(p, (0, 0.040, 0.012), (0.056, 0.050, 0.048)), 0.03)
        d = smin(d, ell(p, (0, -0.066, 0.022), (0.030, 0.030, 0.032)), 0.03)
        for s in (-1, 1):
            d = smin(d, limb(p, (s * 0.012, 0.027, 0.056), (s * 0.052, 0.034, 0.030), 0.0085, 0.0060), 0.012)
            d = smin(d, ell(p, (s * 0.040, -0.014, 0.030), (0.024, 0.022, 0.022)), 0.02)
            d = smax(d, -ell(p, (s * 0.0305, 0.010, 0.062), (0.0195, 0.0105, 0.018)), 0.010)
        d = smin(d, limb(p, (0, 0.026, 0.050), (0, -0.014, 0.069), 0.0060, 0.0090), 0.010)
        d = smin(d, ell(p, (0, -0.0165, 0.060), (0.0165, 0.0085, 0.013)), 0.006)
        d = smin(d, ell(p, (0, -0.0420, 0.0525), (0.0215, 0.0052, 0.0095)), 0.004)
        d = smin(d, ell(p, (0, -0.0520, 0.0515), (0.0180, 0.0062, 0.0095)), 0.004)
        d = d + 0.0016 * np.exp(-((p[:, 1] + 0.0470) / 0.0011) ** 2) * (np.abs(p[:, 0]) < 0.022) * (p[:, 2] > 0.03)
        for s in (-1, 1):
            d = smax(d, -ell(p, (s * 0.0305, 0.0095, 0.050), (0.0135, 0.0052, 0.050)), 0.002)
        back = -p[:, 2] - 0.008
        return smax(d, back, 0.004)

    def tie(p, fine=False):
        d = np.full(len(p), 9.0, F)
        for s in (-1, 1):
            d = np.minimum(d, chain(p, [(s * 0.066, 0.012, 0.000), (s * 0.090, 0.004, -0.004), (s * 0.100, -0.120, 0.004)], 0.0026))
        return d

    return {'skin': (skin, ((-0.080, -0.110, -0.016), (0.080, 0.112, 0.082)), 74), 'tie': (tie, ((-0.11, -0.13, -0.02), (0.11, 0.03, 0.02)), 66)}


FIG = {'face': face, 'idol': idol, 'giant0': lambda: giant(0), 'giant1': lambda: giant(1), 'giant2': lambda: giant(2), 'sconce': sconce, 'lion': lion, 'stag': lambda: deer(True),
       'hind': lambda: deer(False), 'sitter': sitter, 'sleeper0': lambda: sleeper(0), 'sleeper1': lambda: sleeper(1), 'dangle': dangle, 'shank': shank, 'hush': hush, 'skull': skull, 'damsel': damsel}

TINT = {'skin': (0.42, 0.30, 0.52), 'robe': (0.30, 0.28, 0.30), 'gilt': (0.85, 0.65, 0.30), 'hair': (0.2, 0.2, 0.25), 'iron': (0.5, 0.5, 0.55), 'mirror': (0.1, 0.1, 0.1), 'rim': (0.9, 0.7, 0.3),
        'stone': (0.6, 0.58, 0.55), 'body': (0.5, 0.5, 0.5), 'mane': (0.4, 0.5, 0.45), 'net': (0.6, 0.5, 0.35), 'bone': (0.8, 0.76, 0.66), 'horn': (0.3, 0.27, 0.25), 'turban': (0.35, 0.3, 0.38), 'scar': (0.8, 0.7, 0.6)}


def look(shells, yaw, pitch, size=420):
    """a picture of it, by its corners alone"""
    ca, sa, cb, sb = np.cos(yaw), np.sin(yaw), np.cos(pitch), np.sin(pitch)
    R = np.array([[ca, 0, -sa], [sb * sa, cb, sb * ca], [cb * sa, -sb, cb * ca]], F)
    Ps = np.concatenate([s[0] for s in shells.values()])
    mid = (Ps.min(0) + Ps.max(0)) / 2
    sc = size * 0.94 / float((Ps.max(0) - Ps.min(0)).max() * 1.05)
    img = np.zeros((size, size, 3), F) + F(0.10)
    zb = np.full((size, size), -1e9, F)
    L = unit((-0.5, 0.7, 0.6))
    for name, (P, N, U, T) in shells.items():
        # the middles of the faces too, or there are holes
        c = np.concatenate([P, P[T].mean(1), (P[T[:, 0]] + P[T[:, 1]]) / 2, (P[T[:, 1]] + P[T[:, 2]]) / 2])
        n = np.concatenate([N, N[T].mean(1), N[T[:, 0]], N[T[:, 1]]])
        a = np.concatenate([U[:, 0], U[T, 0].mean(1), U[T[:, 0], 0], U[T[:, 1], 0]])
        q = (c - mid) @ R.T
        m = n @ R.T
        f = m[:, 2] > 0
        q, m, a = q[f], m[f], a[f]
        col = np.array(TINT.get(name, (0.6, 0.6, 0.6)), F) * ((0.18 + 0.85 * np.clip(m @ L, 0, 1)) * (0.25 + 0.75 * a) + 0.25 * np.clip(m @ unit((0.8, -0.1, 0.3)), 0, 1) ** 3)[:, None]
        x = (size / 2 + q[:, 0] * sc).astype(int)
        y = (size / 2 - q[:, 1] * sc).astype(int)
        for dx in (0, 1):
            for dy in (0, 1):
                xx, yy = np.clip(x + dx, 0, size - 1), np.clip(y + dy, 0, size - 1)
                o = np.argsort(q[:, 2])
                k = q[o, 2] > zb[yy[o], xx[o]]
                o = o[k]
                zb[yy[o], xx[o]] = q[o, 2]
                img[yy[o], xx[o]] = col[o]
    return (np.clip(img, 0, 1) ** (1 / 2.0) * 255).astype(np.uint8)


def main():
    arg = {a.split('=')[0]: (a.split('=') + [''])[1] for a in sys.argv[1:]}
    names = arg['--only'].split(',') if '--only' in arg else list(FIG)
    k = 0.55 if '--fast' in arg else 1.0
    rows = []
    os.makedirs(OUT, exist_ok=True)
    for name in names:
        t = time.time()
        shells = {}
        for sh, (fn, (lo, hi), n) in FIG[name]().items():
            shells[sh] = mesh(fn, lo, hi, int(n * k), lambda p, f=fn: f(p, True), 0.12 if name not in ('sconce', 'skull') else 0.05) if name != 'face' else mesh(fn, lo, hi, int(n * k), lambda p, f=fn: f(p, True), 0.03)
        print('%-9s %5.1f s  %s' % (name, time.time() - t, '  '.join('%s %dk/%dk' % (s, len(q[0]) // 1000, len(q[3]) // 1000) for s, q in shells.items())), flush=True)
        if '--no-write' not in arg:
            head = {'shells': [[s, len(q[0]), len(q[3])] for s, q in shells.items()]}
            b = json.dumps(head).encode() + b'\n'
            b += b' ' * ((4 - len(b) % 4) % 4)
            for q in shells.values():
                b += (np.round(q[0] * 2048) / 2048).astype(F).tobytes() + (np.round(q[1] * 256) / 256).astype(F).tobytes() + (np.round(q[2] * 128) / 128).astype(F).tobytes() + q[3].astype(np.int32).tobytes()
            with open(os.path.join(OUT, name + '.bin.gz'), 'wb') as f:
                f.write(gzip.compress(b, 9, mtime=0))
        if '--sheet' in arg:
            rows.append(np.concatenate([look(shells, a, b) for a, b in ((0.0, 0.12), (0.7, 0.2), (np.pi, 0.12), (np.pi - 0.6, 0.35))], 1))
    if rows:
        from PIL import Image
        Image.fromarray(np.concatenate(rows, 0)).save(arg['--sheet'])


if __name__ == '__main__':
    main()
