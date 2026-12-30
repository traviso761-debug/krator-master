"""The people of the citadel: bodies, dress and movement (cd_folk.gd draws them).

  python3 make_folk.py [--clips] [--dress] [--heads] [--only=<piece>,...] [--look=<out dir>]      (all three without a flag; needs scipy)

A robe is cut round a body, not modelled beside one. The bodies, their skeleton and every movement are the project's own
(core/charactermodels, read only): the skeleton of the man and the woman (data/mpfb_*/skeleton.json), the clips of the donors
(donors/anims, and the ones the trades' tools make from them), heads and hands of the donor bodies fitted to that skeleton.
What is made here:

  clips_m.bin / clips_f.bin   every movement as skin matrices, a row a frame (22 joints, three texels each, half floats)
  folk.json                   the joints, the clips (first row, rows, loop, stride), the pieces and where they lie in folk.bin
  folk.bin                    the pieces: heads, hands, robes, coats, sleeves, aprons, turbans ..., each in three levels of detail
  head_<n>.jpg                the donors' skins, brought to one tone, so that one tint makes any face any colour

A PIECE is a list of surfaces; a surface has a slot (robe, trim, shirt, skin, ...) and the Godot side says which stuff a kind of
person wears in that slot (cd_folk.gd WEAR). Everything is in the pose the skeleton was bound in, in metres, +z to the front.
"""
import copy
import io
import json
import math
import os
import struct
import sys
import zlib
from make_silk import woven

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import ConvexHull, cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
CM = os.path.join(ROOT, 'core', 'charactermodels')
OUT = os.path.join(os.path.dirname(HERE), 'data', 'folk')
sys.path.insert(0, os.path.join(CM, 'tools'))
sys.dont_write_bytecode = True
import decimate  # noqa: E402
import glbio  # noqa: E402
import make_pieces as mp  # noqa: E402
import folk_hands  # noqa: E402

FPS = 20
TAU = 2 * math.pi
JOINTS = ['Hips', 'Spine', 'Spine1', 'Spine2', 'Neck', 'Head'] + [s + n for s in ('Left', 'Right') for n in
          ('Shoulder', 'Arm', 'ForeArm', 'Hand', 'UpLeg', 'Leg', 'Foot', 'ToeBase')]
JX = {n: i for i, n in enumerate(JOINTS)}


# ---------------------------------------------------------------------------------------------------- small mathematics
def sm(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def table(pts, x):
    """a curve through (x, value) pairs, straight between them"""
    p = sorted(pts)
    return np.interp(x, [q[0] for q in p], [q[1] for q in p])


def unit(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


# ------------------------------------------------------------------------------------------------ the skeleton, the body
def canon(body):
    """the skeleton of data/<body>/skeleton.json (its first 52 joints: no second arms, no cloth) as make_pieces wants it"""
    sk = json.load(open(os.path.join(CM, 'data', body, 'skeleton.json'), encoding='utf-8'))
    J = sk['joints'][:52]
    c = glbio.Rig()
    c.joints, c.parents = [q['name'] for q in J], [q['parent'] for q in J]
    W = []
    for q in J:
        m = np.eye(4)
        m[:3, :3] = glbio.quat_mat(np.array(q['r'], float))
        m[:3, 3] = q['t']
        W.append(m if q['parent'] < 0 else W[q['parent']] @ m)
    c.jpos, c.jrot = np.array([w[:3, 3] for w in W]), np.array([w[:3, :3] for w in W])
    c.J = {n: i for i, n in enumerate(c.joints)}
    c.hands = sk['hands']
    # joint -> its place among JOINTS (a finger is the hand)
    c.to = []
    for n in c.joints:
        while n not in JX:
            n = c.joints[c.parents[c.J[n]]]
        c.to.append(JX[n])
    return c


def dense(jt, wt, to):
    D = np.zeros((len(jt), len(JOINTS)))
    to = np.asarray(to)
    for t in range(jt.shape[1]):
        np.add.at(D, (np.arange(len(jt)), to[jt[:, t]]), wt[:, t])
    return D


class Body:
    """a donor's body in the skeleton's own pose"""

    def __init__(s, c, donor):
        s.c, s.name = c, donor
        s.d = mp.load(os.path.join(CM, 'donors', donor + '.glb'))
        s.P, s.N, jt = mp.fit(s.d, c)
        s.D, s.UV, s.T = dense(jt, s.d.wt, c.to), s.d.uv, s.d.tri
        c.pos = s.P                                             # (make_pieces asks a skeleton for its skin)
        s.roll = {S: s._roll(S) for S in ('Left', 'Right')}
        s.arm = {S: s.D[:, [JX[S + n] for n in ('Arm', 'ForeArm', 'Hand')]].sum(1) for S in ('Left', 'Right')}
        s.trunk = s.D[:, [JX[n] for n in ('Hips', 'Spine', 'Spine1', 'Spine2', 'Neck')]].sum(1)
        s.free = (s.arm['Left'] < .35) & (s.arm['Right'] < .35)
        s._tree = {}

    def j(s, n):
        return s.c.jpos[s.c.J[n]]

    # how far the donors' forearms must be turned about themselves before the palms look where the clips believe they look: the fit lays
    # an arm along the skeleton's and leaves it turned as it was. Found by the ball of the thumb and checked by eye (only these two lend hands)
    PALM = {'base_m': (1.75, -1.86), 'base_f': (1.96, -1.99)}

    def _roll(s, S):
        g = s.PALM.get(s.name, (0, 0))[S == 'Right']
        W, E = s.j(S + 'Hand'), s.j(S + 'ForeArm')
        d = unit(W - E)
        k = s.D[:, JX[S + 'Hand']] + s.D[:, JX[S + 'ForeArm']]
        w = np.where(k > .02, np.clip(((s.P - E) @ d) / np.linalg.norm(W - E), 0, 1), 0) * np.clip(k * 1.5, 0, 1) * g
        r = s.P - W
        c, i = np.cos(w)[:, None], np.sin(w)[:, None]
        turn = lambda v: v * c + np.cross(d[None], v) * i + d[None] * (v @ d)[:, None] * (1 - c)
        s.P, s.N = W + turn(r), turn(s.N)
        return g

    def near(s, P, which='free', k=6):
        """the weights of the skin nearest to P, asked only of one part of the body: 'free' (no arms), 'Left', 'Right' """
        if which not in s._tree:
            m = s.free if which == 'free' else (s.arm[which] > .25)
            s._tree[which] = (cKDTree(s.P[m]), s.D[m])
        t, D = s._tree[which]
        q, i = t.query(P, k=k)
        w = 1 / np.maximum(q, 2e-3) ** 2
        w /= w.sum(1, keepdims=True)
        return (D[i] * w[:, :, None]).sum(1)


def skirt(c, P):
    """what a skirt hangs from: the hips, then the thigh of its side, then a part of the shin; how much of it is skirt at all"""
    J = c.J
    hy, ky = c.jpos[J['LeftUpLeg']][1] + .02, c.jpos[J['LeftLeg']][1]
    half = c.jpos[J['LeftUpLeg']][0] * 1.15
    l, t = sm(-half, half, P[:, 0]), (hy - P[:, 1]) / (hy - ky)
    leg, shin = sm(.05, .95, t) * .94, sm(.85, 1.6, t) * .62
    D = np.zeros((len(P), len(JOINTS)))
    D[:, JX['Hips']] = 1 - leg
    for S, q in (('Left', l), ('Right', 1 - l)):
        D[:, JX[S + 'UpLeg']] = leg * (1 - shin) * q
        D[:, JX[S + 'Leg']] = leg * shin * q
    return D, sm(-.14, .10, t)


# ------------------------------------------------------------------------------------------------------ measuring a body
class Hull:
    """how far a body reaches in every direction round an upright axis, at every height: what a tailor's tape would say (it lies
    over the hollows)"""

    def __init__(s, P, y0, y1, step=.015, n=72, band=.02, soft=(1.6, 1.2), zc=None):
        s.y0, s.step, s.n = y0, step, n
        ys = np.arange(y0, y1 + 1e-9, step)
        th = np.arange(n) * TAU / n
        U = np.stack([np.sin(th), np.cos(th)], 1)
        zs, Q = [], []
        for y in ys:
            b = band
            q = P[np.abs(P[:, 1] - y) < b][:, [0, 2]]
            while len(q) < 12 and b < .2:
                b *= 1.6
                q = P[np.abs(P[:, 1] - y) < b][:, [0, 2]]
            Q.append(q)
            zs.append(.5 * (q[:, 1].min() + q[:, 1].max()))
        s.zc = gaussian_filter(np.array(zs), 6, mode='nearest') if zc is None else np.full(len(ys), zc)
        R = np.zeros((len(ys), n))
        for i, q in enumerate(Q):
            q = np.concatenate([q, q * [-1, 1]])                 # both sides alike
            h = ConvexHull(q)
            nn, dd = h.equations[:, :2], h.equations[:, 2]
            inside = -(nn @ np.array([0, s.zc[i]]) + dd)
            den = U @ nn.T
            with np.errstate(divide='ignore', invalid='ignore'):
                t = np.where(den > 1e-6, inside / den, np.inf)
            R[i] = t.min(1)
        R = gaussian_filter(R, (soft[0], 0), mode='nearest')
        s.R = gaussian_filter(R, (0, soft[1]), mode='wrap')

    def _i(s, y):
        return np.clip((np.asarray(y, float) - s.y0) / s.step, 0, len(s.zc) - 1.001)

    def z(s, y):
        return np.interp(s._i(y), np.arange(len(s.zc)), s.zc)

    def r(s, th, y, R=None):
        a = (np.asarray(th, float) % TAU) / TAU * s.n
        M = s.R if R is None else R
        M = np.concatenate([M, M[:, :1]], 1)
        th, y = np.broadcast_arrays(a, s._i(y))
        return map_coordinates(M, [y.ravel(), th.ravel()], order=1, mode='nearest').reshape(y.shape)

    def hung(s, belt):
        """the same, as cloth falls: below `belt` nothing is narrower than what is above it"""
        M = s.R.copy()
        k = int(round(s._i(belt)))
        for i in range(k - 1, -1, -1):
            M[i] = np.maximum(M[i], M[i + 1] - .0008)
        return gaussian_filter(M, (2.0, 0), mode='nearest')


def waves(seed, ks):
    g = np.random.default_rng(seed)
    a, p = g.uniform(.6, 1.0, len(ks)), g.uniform(0, TAU, len(ks))
    a /= a.sum()

    def f(th):
        w = sum(q * np.cos(k * th + r) for k, q, r in zip(ks, a, p))
        return w + .35 * (w * w - .25)
    return f


# --------------------------------------------------------------------------------------------------------------- a sheet
class Surf:
    """a surface of a piece: places, normals, cloth co-ordinates in metres, what the folds keep from the light, weights"""

    def __init__(s, slot, P, N, UV, T, D, ao=None):
        s.slot, s.P, s.N, s.UV, s.T, s.D = slot, P, N, UV, T, D
        s.ao = np.ones(len(P)) if ao is None else ao
        s.C = None                 # (u, v, how much, three offsets, the normal) in the cage of the skirts
        s.col = None               # colours of its own (skin seen from afar)


def grid(P, closed, flip=False):
    """normals and triangles of a sheet of rows x columns places (a closed one has its first column again at the end)"""
    r, c = P.shape[:2]
    dr = np.gradient(P, axis=0)
    if closed:
        Q = P[:, :-1]
        dc = (np.roll(Q, -1, 1) - np.roll(Q, 1, 1)) * .5
        dc = np.concatenate([dc, dc[:, :1]], 1)
    else:
        dc = np.gradient(P, axis=1)
    N = unit(np.cross(dc, dr))
    if flip:
        N = -N
    i = np.arange(r * c).reshape(r, c)
    a, b, d, e = i[:-1, :-1].ravel(), i[:-1, 1:].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel()
    T = np.concatenate([np.stack([a, d, b], 1), np.stack([b, d, e], 1)])
    # the triangles turned the way their normals look (counter-clockwise seen from outside, as a GLB's)
    V, F = P.reshape(-1, 3), N.reshape(-1, 3)
    g = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]])
    bad = (g * F[T].mean(1)).sum(1) < 0
    T[bad] = T[bad][:, ::-1]
    # where a row shrinks to a point, or stands twice, the slopes say nothing: such a place looks where the triangles round it look
    lost = np.linalg.norm(F, axis=1) < .5
    if lost.any():
        g[bad] *= -1
        _, w = np.unique(np.round(V, 5), axis=0, return_inverse=True)
        w = w.ravel()
        S = np.zeros((w.max() + 1, 3))
        for t in range(3):
            np.add.at(S, w[T[:, t]], g)
        F[lost] = unit(S)[w][lost]
        F[np.linalg.norm(F, axis=1) < .5] = [0, 1, 0]
    return N, T


def sheet(slot, P, UV, D, closed=True, ao=None, flip=False):
    N, T = grid(P, closed, flip)
    return Surf(slot, P.reshape(-1, 3), N.reshape(-1, 3), UV.reshape(-1, 2), T, D, None if ao is None else ao.ravel())


# --------------------------------------------------------------------------------------------- what hangs below the belt
def basis(f):
    """the four weights of an even cubic spline at f in 0..1, and their slopes"""
    f = np.asarray(f, float)
    w = np.stack([(1 - f) ** 3 / 6, (3 * f ** 3 - 6 * f ** 2 + 4) / 6, (-3 * f ** 3 + 3 * f ** 2 + 3 * f + 1) / 6, f ** 3 / 6], -1)
    d = np.stack([-(1 - f) ** 2 / 2, (3 * f ** 2 - 4 * f) / 2, (-3 * f ** 2 + 2 * f + 1) / 2, f ** 2 / 2], -1)
    return w, d


class Cage:
    """A skirt is not a pair of trousers: it hangs from the belt, lies over the knees of one who sits and falls plumb from one who
    bows. So whatever hangs below the belt (robes, coats, aprons, the ends of a sash) is fastened to a net of K x R knots, and the
    net is what is simulated once, here, for every movement; the clips carry its knots beside the joints. The surface is an even
    cubic spline over the knots (cd_folk.gdshader reads sixteen of them a thread)."""
    K, R = 16, 8
    FADE = .13

    def __init__(s, t):
        s.t, s.top, s.hem = t, t.belt, .085
        v = np.diag(np.full(s.R, 4 / 6)) + np.diag(np.full(s.R - 1, 1 / 6), 1) + np.diag(np.full(s.R - 1, 1 / 6), -1)
        v[0], v[-1] = np.eye(s.R)[0], np.eye(s.R)[-1]
        u = (4 * np.eye(s.K) + np.roll(np.eye(s.K), 1, 0) + np.roll(np.eye(s.K), -1, 0)) / 6
        s.iv, s.iu = np.linalg.inv(v), np.linalg.inv(u)
        s.P0 = s.knots(s.rest(s.K, s.R))

    def rest(s, k, r):
        t = s.t
        y = np.linspace(s.top, s.hem, r)
        a = np.arange(k) * TAU / k
        Y, A = np.repeat(y[:, None], k, 1), np.repeat(a[None], r, 0)
        q = t.h.r(A, Y, t.hung) + t.ease(Y) + t.flare(Y)
        return np.stack([np.sin(A) * q, Y, t.h.z(Y) + np.cos(A) * q], -1)

    def knots(s, P):
        """the knots of a net that passes through these places"""
        return np.einsum('ab,cd,...bdx->...acx', s.iv, s.iu, P)

    def ghosts(s, P):
        """a row more above and below, so that the spline reaches the belt and the hem"""
        return np.concatenate([2 * P[:1] - P[1:2], P, 2 * P[-1:] - P[-2:-1]])

    def at(s, G, u, v):
        """place and the two directions of the net (ghosts and all) at u in 0..K, v in 0..R-1"""
        iu, iv = np.floor(u).astype(int), np.clip(np.floor(v), 0, s.R - 2).astype(int)
        bu, du = basis(u - iu)
        bv, dv = basis(v - iv)
        C, U, V = (np.zeros((len(u), 3)) for _ in range(3))
        for j in range(4):
            for i in range(4):
                q = G[iv + j, (iu - 1 + i) % s.K]
                C += q * (bv[:, j] * bu[:, i])[:, None]
                U += q * (bv[:, j] * du[:, i])[:, None]
                V += q * (dv[:, j] * bu[:, i])[:, None]
        return C, U, V

    def frame(s, U, V):
        n = unit(np.cross(V, U))
        a = unit(U)
        return a, np.cross(n, a), n

    def bind(s, f):
        """fastens a surface"""
        G = s.ghosts(s.P0)
        P = f.P
        z = s.t.h.z(P[:, 1])
        u = (np.arctan2(P[:, 0], P[:, 2] - z) % TAU) / TAU * s.K
        v = np.clip((s.top - P[:, 1]) / (s.top - s.hem) * (s.R - 1), 0, s.R - 1)
        # the spline is not quite where its knots are: two steps towards the foot of the perpendicular
        for _ in range(3):
            C, U, V = s.at(G, u, v)
            d = P - C
            u = u + (d * U).sum(1) / np.maximum((U * U).sum(1), 1e-6)
            v = np.clip(v + (d * V).sum(1) / np.maximum((V * V).sum(1), 1e-6), 0, s.R - 1)
            u %= s.K
        C, U, V = s.at(G, u, v)
        a, b, n = s.frame(U, V)
        d = P - C
        k = sm(s.top, s.top - s.FADE, P[:, 1])
        ax = lambda w: np.stack([(w * a).sum(1), (w * b).sum(1), (w * n).sum(1)], 1)
        f.C = np.concatenate([u[:, None], v[:, None], k[:, None], ax(d), ax(f.N)], 1)

    def pose(s, f, knots, Q, N):
        """what the shader does: the skinned places Q and normals N, and the net where there is one"""
        if f.C is None:
            return Q, N
        C, U, V = s.at(s.ghosts(knots), f.C[:, 0] % s.K, f.C[:, 1])
        a, b, n = s.frame(U, V)
        ax = lambda w: a * w[:, :1] + b * w[:, 1:2] + n * w[:, 2:3]
        k = f.C[:, 2:3]
        return Q * (1 - k) + (C + ax(f.C[:, 3:6])) * k, unit(N * (1 - k) + ax(f.C[:, 6:9]) * k)


class Drape:
    """the net's simulation: threads that do not stretch, legs that push, a seat or a floor to lie on"""
    HZ = 60
    CLEAR = np.array([.022, .054])            # round the thighs and hips; round the shins and feet

    def __init__(s, cage):
        s.g, t = cage, cage.t
        s.b = t.b
        s.k, s.r = cage.K * 2, cage.R * 2 - 1
        s.X0 = cage.rest(s.k, s.r)
        s.Lv = np.linalg.norm(s.X0[1:] - s.X0[:-1], axis=-1) * 1.004
        s.Lh = np.linalg.norm(np.roll(s.X0, -1, 1) - s.X0, axis=-1)[1:] * 1.004
        s.belt = s.b.near(np.stack([s.X0[0, :, 0] * .9, s.X0[0, :, 1], s.X0[0, :, 2] * .9], -1))
        a = np.arange(s.k) * TAU / s.k
        s.out = np.stack([np.sin(a), np.zeros(s.k), np.cos(a)], 1)
        s._balls(t)

    def _balls(s, t):
        """the legs and the seat of the body as rows of balls, each on its bone"""
        b, B = s.b, []
        for S in ('Left', 'Right'):
            for j, k, n, r1 in (('UpLeg', 'Leg', 7, None), ('Leg', 'Foot', 8, None), ('Foot', 'ToeBase', 3, None)):
                p, q = b.j(S + j), b.j(S + k)
                if j == 'Foot':
                    q = q + (q - p) * .55
                d = q - p
                m = b.D[:, JX[S + j]] + (b.D[:, JX[S + 'ToeBase']] if j == 'Foot' else 0) > .45
                V = b.P[m]
                f = ((V - p) @ d) / (d @ d)
                for i in range(n):
                    x = (i + .5) / n
                    w = V[np.abs(f - x) < .10]
                    c = p + d * x
                    if len(w) > 8:
                        w = w - np.outer((w - c) @ unit(d), unit(d))
                        lo, hi = np.percentile(w, 4, 0), np.percentile(w, 96, 0)
                        c = (lo + hi) / 2
                        rad = np.percentile(np.linalg.norm(w - c, axis=1), 88)
                    else:
                        rad = B[-1][2]
                    B.append((JX[S + j], c, rad))
        for y in np.linspace(t.hip - .03, t.belt - .02, 3):
            e = t.h.r(np.array([0, math.pi / 2, math.pi]), np.full(3, y), t.hung)
            rad = (e[0] + e[2]) / 2
            for x in (-1, 0, 1):
                B.append((JX['Hips'], np.array([x * max(e[1] - rad, 0), y, t.h.z(y) + (e[0] - e[2]) / 2]), rad * .98))
        s.jb, s.cb, s.rb = np.array([q[0] for q in B]), np.array([q[1] for q in B]), np.array([q[2] for q in B])

    def run(s, A, T, loop, seat=None, wind=0.0, hold=.02, low=False):
        """A (F x 22 x 3 x 3), T (F x 22 x 3) a clip's skin matrices at FPS -> its knots, F x R x K x 3. seat: (height, front edge) of what is
        sat on (None: only the floor); hold: how much the cloth's own stiffness keeps it in shape; low: one sits or kneels on the floor"""
        F, dt, sub = len(A), 1.0 / s.HZ, s.HZ // FPS
        I, O = np.repeat(np.eye(3)[None], len(JOINTS), 0), np.zeros((len(JOINTS), 3))
        put = lambda n: T[0][JX[n]] + A[0][JX[n]] @ s.b.j(n) - s.b.j(n)
        s.Lx, s.least = s.Lh, .84 if low else .45
        if low:
            # nobody folds his legs into a robe: it is spread out and let fall over them
            s.Lx = s.Lh * np.linspace(1.0, 1.55, s.r - 1)[:, None]
            X = np.einsum('kab,kb->ka', np.einsum('kj,jab->kab', s.belt, A[0]), s.X0[0]) + s.belt @ T[0]
            f = np.concatenate([[0], np.cumsum(s.Lv.mean(1))])
            X = X[None] + (s.out @ s._yaw(A[0]).T)[None] * (f * .80)[:, None, None] + np.array([0, .60, 0]) * np.minimum(f, .25)[:, None, None]
            plan = [(A[0], T[0])] * 110
        else:
            at = (put('LeftFoot') + put('RightFoot')) / 2 * [1, 0, 1] if seat else put('Hips') * [1, 0, 1]
            X, O = s.X0 + at, O + at
            lead = 75 if seat else 24
            plan = [(A[0] * w + I * (1 - w), T[0] * w + O * (1 - w)) for w in sm(0, 1, np.arange(1, lead + 1) / lead)] + [(A[0], T[0])] * (40 if seat else 12)
        Xp = X.copy()
        turn = [s._mid(A, T, f, q / sub) for f in range(F - 1) for q in range(sub)]
        plan += turn if loop else []
        start = len(plan)
        plan += turn + [(A[-1], T[-1])]
        rec = []
        for i, (a, t) in enumerate(plan):
            X, Xp = s._step(X, Xp, a, t, dt, seat, wind, hold)
            if i >= start and (i - start) % sub == 0:
                rec.append(X[::2, ::2].copy())
        rec = s.g.knots(np.array(rec))
        if loop:
            # the end of a round runs over into its beginning
            rec = rec - (rec[-1] - rec[0])[None] * sm(0, 1, np.arange(F) / (F - 1))[:, None, None, None]
        return rec

    def lap(s, A, T):
        """the skirt of one who sits on the floor with crossed legs: drawn from the belt over the knees and down to the floor on every side"""
        b, g, t = s.b, s.g, s.g.t
        m = b.D[:, [JX[S + q] for S in ('Left', 'Right') for q in ('UpLeg', 'Leg', 'Foot', 'ToeBase')]].sum(1) > .5
        n = len(A)
        a0, t0 = A[n // 2], T[n // 2]
        V = np.einsum('vab,vb->va', np.einsum('vj,jab->vab', b.D[m], a0), b.P[m]) + b.D[m] @ t0
        top = np.einsum('kab,kb->ka', np.einsum('kj,jab->kab', s.belt, a0), s.X0[0]) + s.belt @ t0
        c = top.mean(0) * [1, 0, 1]
        th = np.arctan2(top[:, 0] - c[0], top[:, 2] - c[2])
        ang, rho = np.arctan2(V[:, 0] - c[0], V[:, 2] - c[2]), np.hypot(V[:, 0] - c[0], V[:, 2] - c[2])
        bins = np.arange(.04, .80, .04)
        ends, prof = np.zeros(s.k), []
        for i, a in enumerate(th):
            d = np.abs((ang - a + math.pi) % TAU - math.pi)
            w = d < np.minimum(.30, .09 / np.maximum(rho, .05))
            ends[i] = rho[w].max() + .035 if w.any() else np.hypot(*(top[i] - c)[[0, 2]]) + .10
            prof.append([V[w & (np.abs(rho - r) < .035), 1].max() + .030 if (w & (np.abs(rho - r) < .035)).any() else 0 for r in bins])
        r0 = np.hypot(top[:, 0] - c[0], top[:, 2] - c[2])
        ends = np.maximum(gaussian_filter(np.maximum(ends, r0 + .10), 1.4, mode='wrap'), ends * .97)
        H = gaussian_filter(np.array(prof), (1.0, .8), mode=('wrap', 'nearest'))
        X = np.zeros((s.r, s.k, 3))
        for i in range(s.k):
            q = [(r0[i], top[i, 1])] + [(r, h) for r, h in zip(bins, H[i]) if r0[i] + .02 < r < ends[i] - .02 and h > .02] + [(ends[i], .010), (ends[i] + .05, .009)]
            # the upper hull of these places: cloth does not follow a hollow
            u = []
            for p in q:
                while len(u) > 1 and (u[-1][0] - u[-2][0]) * (p[1] - u[-2][1]) - (u[-1][1] - u[-2][1]) * (p[0] - u[-2][0]) >= 0 and p[0] < ends[i] + .01:
                    u.pop()
                u.append(p)
            u = np.array(u)
            l = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(u, axis=0).T))])
            v = np.linspace(0, l[-1], s.r)
            x, y = np.interp(v, l, u[:, 0]), np.interp(v, l, u[:, 1])
            y = y - .022 * np.sin(np.linspace(0, math.pi, s.r)) ** 2 * (y > .05)
            X[:, i] = np.stack([c[0] + np.sin(th[i]) * x, y, c[2] + np.cos(th[i]) * x], 1)
        X[1:] = X[1:] * .5 + (np.roll(X[1:], 1, 1) + np.roll(X[1:], -1, 1)) * .25
        P = np.repeat(X[None], n, 0)
        for f in range(n):
            P[f, 0] = np.einsum('kab,kb->ka', np.einsum('kj,jab->kab', s.belt, A[f]), s.X0[0]) + s.belt @ T[f]
        P[:, 1] = P[:, 1] * .5 + (P[:, 0] + P[:, 2]) * .25
        return s.g.knots(P[:, ::2, ::2])

    @staticmethod
    def _yaw(A):
        """which way the hips look, upright"""
        x = A[0] @ np.array([1.0, 0, 0])
        g = math.atan2(-x[2], x[0])
        return np.array([[math.cos(g), 0, math.sin(g)], [0, 1, 0], [-math.sin(g), 0, math.cos(g)]])

    @staticmethod
    def _mid(A, T, f, q):
        return (A[f] * (1 - q) + A[f + 1] * q, T[f] * (1 - q) + T[f + 1] * q)

    def _step(s, X, Xp, A, T, dt, seat, wind, hold):
        V = (X - Xp) * .90
        V *= np.minimum(1, .05 / np.maximum(np.linalg.norm(V, axis=-1, keepdims=True), 1e-9))
        N = X + V
        N[..., 1] -= 9.8 * dt * dt
        N[..., 2] -= wind * dt * dt
        Xp = X
        # the belt
        m, u = np.einsum('kj,jab->kab', s.belt, A), s.belt @ T
        top = np.einsum('kab,kb->ka', m, s.X0[0]) + u
        c = np.einsum('kab,kb->ka', A[s.jb], s.cb) + T[s.jb]
        out = s.out @ A[0].T
        if hold:
            # the shape the cloth was cut to, upright whatever the hips do
            o = s.X0[0].mean(0)
            G = (s.X0 - o) @ s._yaw(A).T + top.mean(0)
            N += (G - N) * hold * np.linspace(1, .55, s.r)[:, None, None]
        rad = s.rb + s.CLEAR[np.isin(s.jb, [JX[S + n] for S in ('Left', 'Right') for n in ('Leg', 'Foot')]).astype(int)]
        for it in range(7):
            N[0] = top
            for r in range(1, s.r):
                d = N[r] - N[r - 1]
                l = np.linalg.norm(d, axis=-1)
                N[r] = N[r - 1] + d * (np.clip(l, s.Lv[r - 1] * s.least, s.Lv[r - 1]) / np.maximum(l, 1e-6))[:, None]
            for p in (0, 1):
                i = np.arange(p, s.k, 2)
                j = (i + 1) % s.k
                d = N[1:, j] - N[1:, i]
                l = np.linalg.norm(d, axis=-1)
                q = d * ((np.maximum(0, l - s.Lx[:, i]) - np.maximum(0, s.Lh[:, i] * .45 - l)) / np.maximum(l, 1e-6) * .5)[..., None]
                N[1:, i] += q
                N[1:, j] -= q
            # threads lie evenly beside each other
            a, b = np.roll(N[1:], 1, 1), np.roll(N[1:], -1, 1)
            q = unit(b - a)
            N[1:] += q * ((a + b - 2 * N[1:]) * q).sum(-1, keepdims=True) * .12
            N[1:-1] += (N[:-2] + N[2:] - 2 * N[1:-1]) * .02
            d = N[None] - c[:, None, None]
            l = np.linalg.norm(d, axis=-1)
            deep = np.maximum(rad[:, None, None] - l, 0)
            i = deep.argmax(0)
            q = np.take_along_axis(deep, i[None], 0)[0]
            if q.any():
                w = np.take_along_axis(d, i[None, ..., None], 0)[0]
                w = unit(w + out[None] * (rad[i] * .45)[..., None])
                N[1:] += (w * q[..., None])[1:]
            if seat is not None:
                y, z = seat
                on = (N[..., 1] < y + .006) & (N[..., 2] < z)
                near = on & (z - N[..., 2] < .10) & (N[..., 1] < y - .04)
                N[..., 2] = np.where(near, z, N[..., 2])
                N[..., 1] = np.where(on & ~near, y + .006, N[..., 1])
            low = N[..., 1] < .008
            N[..., 1] = np.maximum(N[..., 1], .008)
            N[..., 0] = np.where(low, N[..., 0] * .6 + X[..., 0] * .4, N[..., 0])
            N[..., 2] = np.where(low, N[..., 2] * .6 + X[..., 2] * .4, N[..., 2])
        return N, Xp


# ------------------------------------------------------------------------------------------------------------ the tailor
CREASE = (9, 13, 19)


# how much further from the skin a layer lies in the coarse cuts, whose corners are too few to follow one another (metres, in the coarsest)
APART = {'robe': .006, 'trim': .009, 'sash': .013, 'coat': .016, 'fur': .022, 'edge': .021, 'apron': .017, 'mantle': .018, 'plate': .015, 'leather': .018}


class Tailor:
    """cuts for one body; `lod` 0, 1, 2. `fat`: (height, metres) pairs, how much more of a person there is than the skeleton says"""

    def __init__(s, body, lod=0, fat=None):
        s.b, s.c, s.lod, s.fat = body, body.c, lod, fat
        s.cols, s.step = (68, 32, 14)[lod], (.045, .095, .21)[lod]
        # every layer of a costume falls in the same folds, or the lower ones come through the upper
        s.seed, s.ks = 1, CREASE
        if not hasattr(body, 'hull'):
            body.hull = Hull(body.P[body.free], .02, body.j('Neck')[1] + .075, step=.01, band=.014)
            body.sl = {S: s._arm(S) for S in ('Left', 'Right')}
            if body.name == 'base_m':
                h = body.hull
                y = h.y0 + np.arange(len(h.zc)) * h.step
                n, c = body.j('Neck')[1], body.j('Spine2')[1]
                h.R *= (1 - .055 * sm(n + .01, n - .10, y) * sm(body.j('Spine')[1] - .10, c, y))[:, None]
        s.h = body.hull
        # the body's own heights: everything below is said in shares of them, so that one cut fits the man and the woman
        s.neck, s.waist, s.hip, s.knee = body.j('Neck')[1], body.j('Spine')[1], body.j('LeftUpLeg')[1], body.j('LeftLeg')[1]
        s.chest, s.belt = body.j('Spine2')[1], body.j('Spine')[1] - .015
        s.hung = s.h.hung(s.belt)
        if fat is not None:
            y = s.h.y0 + np.arange(len(s.h.zc)) * s.h.step
            th = np.arange(s.h.n) * TAU / s.h.n
            s.hung = s.hung + table(fat, y)[:, None] * (1 + .28 * np.cos(th))[None]
        if fat is None and not hasattr(body, 'cage'):
            body.cage = Cage(s)
        s.cage = body.cage if fat is None else Cage(s)

    # ------------------------------------------------------------------------------------------------------- the trunk
    def flare(s, y, much=1.0):
        """how a long robe widens below the belt"""
        return much * table([(s.belt, 0), (s.hip, .024), (s.knee, .058), (.08, .085)], y)

    def ease(s, y, add=0.0):
        """the room between a robe and what is in it"""
        n, b = s.neck, s.belt
        return add + table([(.05, .018), (b - .10, .018), (b, .009), (b + .07, .017), (s.chest, .020), (n - .05, .013), (n + .02, .008), (n + .06, .009)], y)

    def round(s, slot, hem, top, add=0.0, much=1.0, folds=((0, 0),), ks=None, seed=None, th=None, skirted=True, twist=.35, rows=None, off=0.0,
              hemmed=.0, ao0=1.0, bulge=None, edge=0.0):
        """a sheet round the trunk. hem, top: heights, or functions of the angle (0 to the front, + to the left hand); add: more ease;
        much: of the robe's flare; folds: depth over the height; th: (from, to) for a sheet that does not close; off: along the normal;
        edge: so much of it, measured down from the top, has two rows of its own, the same as the trimming that is sewn on there (a neck is
        hollow, and between rows far apart the robe came out through its own trimming)"""
        h, M = s.h, s.hung
        ks, seed = s.ks if ks is None else ks, s.seed if seed is None else seed
        closed = th is None
        n = s.cols
        a = np.linspace(0, TAU, n + 1) if closed else np.linspace(th[0], th[1], max(2, int(round(n * abs(th[1] - th[0]) / TAU))) + 1)
        y0 = hem(a) if callable(hem) else np.full(len(a), float(hem))
        y1 = top(a) if callable(top) else np.full(len(a), float(top))
        # the rows lie evenly along the profile, not over the height: a shoulder is nearly level
        q = np.linspace(0, 1, 120)
        Yq = y0[None] * (1 - q[:, None]) + y1[None] * q[:, None]
        Rq = h.r(np.broadcast_to(a[None], Yq.shape), Yq, M)
        L = np.concatenate([np.zeros((1, len(a))), np.cumsum(np.hypot(np.diff(Rq, axis=0), np.diff(Yq, axis=0)), 0)])
        if rows is None:
            rows = max(2, int(math.ceil(L[-1].max() / s.step)))
        v = np.linspace(0, 1, rows + 1)
        if edge and s.lod < 2:
            rows += 2
            q = [np.concatenate([v * max(l - edge, .5 * l), [l - min(edge, .5 * l) * .5, l]]) for l in L[-1]]
        else:
            q = [v * l for l in L[-1]]
        Y = np.stack([np.interp(q[i], L[:, i], Yq[:, i]) for i in range(len(a))], 1)
        A = np.broadcast_to(a[None], Y.shape)
        base = h.r(A, Y, M)
        e = .012
        slope = np.clip((h.r(A, Y + e, M) - h.r(A, Y - e, M)) / (2 * e), -6, 1.0) * sm(s.belt, s.chest, Y)
        nr, ny = 1 / np.sqrt(1 + slope ** 2), -slope / np.sqrt(1 + slope ** 2)
        amp = table(folds, Y)
        w = waves(seed, ks)(A + twist * (s.belt - Y) * .2) if s.lod < 2 else np.zeros(A.shape)
        out = s.ease(Y, add) + off + APART.get(slot, 0) * (0, .5, 1)[s.lod] + w * amp
        if bulge is not None:
            out = out + bulge(A, Y)
        R = base + out * nr + s.flare(Y, much)
        Yo = Y + out * ny
        zc = h.z(Y)
        P = np.stack([np.sin(A) * R, Yo, zc + np.cos(A) * R], -1)
        # the weights are asked of the skin under the cloth
        D = s.b.near(np.stack([np.sin(A) * base * .98, Y, zc + np.cos(A) * base * .98], -1).reshape(-1, 3))
        ao = ao0 * (1 - .45 * sm(.25, -.9, w) * np.clip(amp / .016, 0, 1))
        UV = np.stack([A * .21, Y], -1)
        o = [sheet(slot, P, UV, D, closed, ao)]
        o[0].fold = 0
        if hemmed:
            # the turned edge of the hem, and the lining a hand's breadth up
            i = np.array([0, 0, min(2, rows) if s.lod == 0 else 1])      # (coarser, it cut straight across where the cloth over it bends, and came out)
            E = P[i].copy()
            c0 = np.stack([np.zeros_like(A[0]), Y[0], zc[0]], -1)
            E[1] = c0 + (P[0] - c0) * (1 - hemmed / np.maximum(R[0], .05))[:, None]
            E[2] = E[2] + (E[1] - P[0])
            D2 = D.reshape(rows + 1, len(a), -1)[i].reshape(-1, len(JOINTS))
            o.append(sheet('lining', E, np.stack([A[i] * .21, Y[i]], -1), D2, closed, np.full(E.shape[:2], .45), flip=True))
        if skirted:
            for q in o:
                s.cage.bind(q)
        return o

    # ------------------------------------------------------------------------------------------------------ the sleeves
    def _arm(s, S):
        """the line of an arm from the shoulder to the knuckles, smoothed at the elbow, with a frame, and how thick it is"""
        b = s.b
        A, E, W, K = b.j(S + 'Arm'), b.j(S + 'ForeArm'), b.j(S + 'Hand'), b.j(S + 'HandMiddle1')
        pts = np.array([A + unit(A - E) * .09, A, E, W, W + unit(K - W) * .12])
        seg = np.linalg.norm(np.diff(pts, axis=0), axis=1)
        sums = np.concatenate([[0], np.cumsum(seg)])
        t = np.arange(0, sums[-1], .01)
        L = np.stack([np.interp(t, sums, pts[:, i]) for i in range(3)], 1)
        L = np.stack([gaussian_filter(L[:, i], 3.0, mode='nearest') for i in range(3)], 1)
        D = unit(np.gradient(L, axis=0))
        side = unit(np.cross(E - A, W - E))
        e1 = unit(side - D * (D @ side)[:, None])
        e2 = np.cross(D, e1)
        n = 24
        m = b.arm[S] > .4
        Q = b.P[m]
        th = np.arange(n) * TAU / n
        R = np.zeros((len(t), n))
        U = np.stack([np.cos(th), np.sin(th)], 1)
        for i in range(len(t)):
            w = .012
            for _ in range(6):
                d = Q - L[i]
                k = (np.abs(d @ D[i]) < w) & (np.linalg.norm(d, axis=1) < .14)
                if k.sum() > 10:
                    break
                w *= 1.6
            q = np.stack([d[k] @ e1[i], d[k] @ e2[i]], 1)
            if len(q) < 4:
                R[i] = R[i - 1] if i else .05
                continue
            R[i] = [max((q @ u).max(), .012) for u in U]
        if b.name == 'base_m':
            # (he was made to be looked at without a robe: under one, a shoulder like that is a stuffed sleeve)
            R *= (1 - .17 * (1 - sm(.02, float(sums[2] - seg[0]), t - seg[0])))[:, None]
        R = gaussian_filter(R, (3, 0), mode='nearest')
        R = gaussian_filter(R, (0, 1), mode='wrap')
        return dict(t=t - seg[0], L=L, D=D, e1=e1, e2=e2, R=R, wrist=float(sums[3] - seg[0]), elbow=float(sums[2] - seg[0]))

    def sleeve(s, slot, S, s0, s1, ease, flare=((0, 0),), seed=3, off=0.0, folds=((0, 0),), inner=True, droop=.75):
        """a sleeve from s0 to s1 metres from the shoulder's joint along the arm; flare: how much wider the mouth hangs below"""
        a = s.b.sl[S]
        n = (20, 12, 7)[s.lod]
        step = (.03, .07, .15)[s.lod]
        m = max(2, int(math.ceil((s1 - s0) / step)))
        q = np.linspace(s0, s1, m + 1)
        i = np.interp(q, a['t'], np.arange(len(a['t'])))
        pick = lambda M: np.stack([np.interp(i, np.arange(len(M)), M[:, k]) for k in range(M.shape[1])], 1)
        L, D, e1, e2 = pick(a['L']), unit(pick(a['D'])), unit(pick(a['e1'])), unit(pick(a['e2']))
        th = np.linspace(0, TAU, n + 1)
        R0 = np.stack([map_coordinates(a['R'], [i, np.full(len(i), (x % TAU) / TAU * a['R'].shape[1])], order=1, mode='wrap') for x in th], 1)
        dirs = np.cos(th)[None, :, None] * e1[:, None] + np.sin(th)[None, :, None] * e2[:, None]
        down = np.array([0, -1.0, 0]) + D * D[:, 1:2]
        under = np.clip((dirs * unit(down)[:, None]).sum(-1), 0, 1)
        w = waves(seed, (3, 5))
        F = table(flare, q)[:, None]
        # rumples run round a sleeve, more of them near the elbow and the wrist
        rum = np.sin(q[:, None] * 62 + 1.7 * np.sin(th + 1.0) + seed) * table(folds, q)[:, None]
        R = R0 + table(ease, q)[:, None] + F * (1 - droop + droop * under) + w(th)[None] * F * .16 + (rum if s.lod == 0 else 0) + off + APART.get(slot, 0) * (0, .5, 1)[s.lod]
        P = L[:, None] + dirs * R[..., None]
        W = s.b.near((L[:, None] + dirs * R0[..., None] * .95).reshape(-1, 3), S)
        ao = 1 - .3 * sm(.2, -1.0, np.sin(q[:, None] * 62 + 1.7 * np.sin(th + 1.0) + seed)) * np.clip(table(folds, q)[:, None] / .004, 0, 1)
        ao = np.broadcast_to(ao, P.shape[:2]).copy()
        out = [sheet(slot, P, np.stack(np.broadcast_arrays(th[None] * .06, q[:, None]), -1), W, True, ao)]
        out[0].fold = 1
        # which way the sheet looks: away from the arm
        o = out[0]
        if ((o.P - np.repeat(L, n + 1, 0)) * o.N).sum() < 0:
            o.N, o.T = -o.N, o.T[:, ::-1]
        if inner:
            k = np.array([m, m, max(m - 2, 0) if s.lod == 0 else m - 1])
            E = P[k].copy()
            E[1:] = L[k[1:], None] + dirs[k[1:]] * np.maximum(R[k[1:]] - .010, .02)[..., None]
            W2 = W.reshape(m + 1, n + 1, -1)[k].reshape(-1, len(JOINTS))
            f = sheet('lining', E, np.stack(np.broadcast_arrays(th[None] * .06, q[k][:, None]), -1), W2, True, np.full(E.shape[:2], .40))
            if ((f.P - np.repeat(L[k], n + 1, 0)) * f.N)[n + 1:].sum() > 0:
                f.N, f.T = -f.N, f.T[:, ::-1]
            out.append(f)
        for o in out:
            o.arm = True
        return out

    def sleeves(s, slot, s0, s1, ease, **k):
        """both, `s1` as a share of the way to the wrist (1 the wrist)"""
        out = []
        for i, S in enumerate(('Left', 'Right')):
            w = s.b.sl[S]['wrist']
            r = lambda c: [(x * w, y) for x, y in c]
            q = dict(k)
            for n in ('flare', 'folds'):
                if n in q:
                    q[n] = r(q[n])
            out += s.sleeve(slot, S, s0 * w, s1 * w, r(ease), seed=3 + 4 * i, **q)
        return out

    def sleeves_one(s, slot, S, s0, s1, ease, **k):
        w = s.b.sl[S]['wrist']
        for n in ('flare', 'folds'):
            if n in k:
                k[n] = [(x * w, y) for x, y in k[n]]
        return s.sleeve(slot, S, s0 * w, s1 * w, [(x * w, y) for x, y in ease], **k)

    # -------------------------------------------------------------------------------------------------------- the throat
    def vee(s, deep, back=.040, half=.75):
        """the neck of a robe laid over itself: standing close behind, `deep` metres down in front, `half` the opening in radians"""
        def f(a):
            q = np.abs((np.asarray(a, float) + math.pi) % TAU - math.pi)
            return s.neck + back * (.72 + .28 * sm(1.0, 2.4, q)) - deep * np.clip(1 - q / half, 0, 1)
        return f

    def linen(s):
        """where the plainest shirt ends: higher than any robe behind and at the sides, a small slit in front. Below it no skin is seen"""
        return s.vee(.032, .072, .45)

    def under(s, top, w):
        """the line that runs `w` metres below `top`, measured on the cloth"""
        def f(a):
            a = np.asarray(a, float)
            y1 = top(a)
            q = np.arange(0, .16, .004)
            Y = y1[None] - q[:, None]
            R = s.h.r(np.broadcast_to(a[None], Y.shape), Y, s.hung)
            L = np.concatenate([np.zeros((1, len(a))), np.cumsum(np.hypot(np.diff(R, axis=0), .004), 0)])
            return np.array([np.interp(w, L[:, i], Y[:, i]) for i in range(len(a))])
        return f


# ------------------------------------------------------------------------------------------------------ one over the other
def meets(P, N, S, inn, out, last=False):
    """where the line through each place P along N meets the surfaces S: (how far along N, which triangle, the shares of its corners), the
    first of all crossings between -inn and out (`last`: the last of them); inf where there is none"""
    V = np.concatenate([o.P[o.T] for o in S])
    mid = V.mean(1)
    big = float(np.linalg.norm(V - mid[:, None], axis=2).max())
    L = cKDTree(mid).query_ball_point(P, max(inn, out) + big)
    n = np.array([len(q) for q in L])
    best, tri, share = np.full(len(P), np.inf), np.zeros(len(P), int), np.zeros((len(P), 3))
    if not n.sum():
        return best, tri, share
    i, j = np.repeat(np.arange(len(P)), n), np.concatenate([np.asarray(q, int) for q in L if len(q)])
    A, d = V[j, 0], N[i]
    e1, e2 = V[j, 1] - A, V[j, 2] - A
    h = np.cross(d, e2)
    det = (e1 * h).sum(1)
    det = np.where(np.abs(det) < 1e-12, 1e-12, det)
    t = P[i] - A
    u = (t * h).sum(1) / det
    g = np.cross(t, e1)
    w = (d * g).sum(1) / det
    z = (e2 * g).sum(1) / det
    k = np.nonzero((u > -.02) & (w > -.02) & (u + w < 1.02) & (z > -inn) & (z < out))[0]
    k = k[np.lexsort((-z[k] if last else z[k], i[k]))]
    k = k[np.unique(i[k], return_index=True)[1]]
    best[i[k]], tri[i[k]], share[i[k]] = z[k], j[k], np.stack([1 - u[k] - w[k], u[k], w[k]], 1)
    return best, tri, share


def evenly(o, s):
    """a shift of the places of a surface, handed on to their neighbours, so that it makes a hollow and not a dent; alike on both sides of a seam"""
    _, g = np.unique(np.round(o.P, 5), axis=0, return_inverse=True)
    g = g.ravel()
    q = np.zeros(g.max() + 1)
    np.maximum.at(q, g, s)
    E = g[np.concatenate([o.T[:, [0, 1]], o.T[:, [1, 2]], o.T[:, [2, 0]]])]
    for _ in range(3):
        m, n = np.zeros(len(q)), np.zeros(len(q))
        for a, b in ((0, 1), (1, 0)):
            np.add.at(m, E[:, a], q[E[:, b]])
            np.add.at(n, E[:, a], 1)
        q = np.maximum(q, .80 * m / np.maximum(n, 1))
    return q[g]


POSES = (('stand', 0), ('wait', 0), ('walk', .3), ('walk', .8), ('tell', 1.0), ('sitdrink', 1.0), ('write', 1.0), ('bow', 1.4))


def poses(t):
    """a few moments of what this body does all day (nobody stands with his arms held out, as the patterns are cut)"""
    if not hasattr(t.b, 'moments'):
        t.b.moments = []
        for name, sec in POSES:
            if t.fat is not None and name not in SULTAN:
                continue
            src, _, hang, *more = MOVES[name]
            if any(isinstance(m, str) and m.startswith('does:') for m in more):
                A, T, _ = stance(t, name)
                t.b.moments.append((A[int(sec * FPS)], T[int(sec * FPS)]))
                continue
            A, T, _ = frames(t.c, movement(t.c, src), 'once' not in more, (sec, sec + .11))
            if hang is CHAIR:
                A, T = seated(t, A, T)
            how = next((m for m in more if m in ('hang', 'clasp', 'behind', 'horn', 'rail')), None)
            if how:
                A, T = arms(t, A, T, how)
            t.b.moments.append((A[0], T[0]))
    return t.b.moments


def set_in(o, m):
    """a surface as it lies at such a moment, and the turn of each of its corners"""
    q = copy.copy(o)
    if m is None:
        return q, np.broadcast_to(np.eye(3), (len(o.P), 3, 3))
    R = np.einsum('vj,jab->vab', o.D, m[0])
    q.P = np.einsum('vab,vb->va', R, o.P) + o.D @ m[1]
    q.N = unit(np.einsum('vab,vb->va', R, o.N))
    return q, R


def tuck(t, low, high, clear=.007, reach=.040, most=.055):
    """what is worn under something else stays under it, as it is cut and however one stands or sits: wherever the lower garment comes
    through the upper one it is drawn in; its linings go with it. (A sleeve gives way to a sleeve only: an arm hangs against a coat's side
    and not under it)"""
    arm = lambda o: getattr(o, 'arm', False)
    was = [o.P for o in low]
    for m in [None] + poses(t):
        for _ in range(2):
            up = [set_in(h, m)[0] for h in high]
            for i, o in enumerate(low):
                if o.slot == 'lining':
                    continue
                q = set_in(o, m)[0]
                over = [h for h in up if arm(h) == arm(o)]
                if not over:
                    continue
                z = meets(q.P, q.N, over, reach, clear)[0]
                s = np.where(np.isfinite(z), clear - z, 0)
                # (and where a corner of the upper one dips into the middle of a triangle of the lower)
                for h in over:
                    if h.slot == 'lining':
                        continue
                    z, k, w = meets(h.P, h.N, [q], clear, reach)
                    e = np.isfinite(z)
                    for c in range(3):
                        np.maximum.at(s, o.T[k[e], c], (z[e] + clear) * (w[e, c] > .10))
                if m is not None:
                    # (what hangs below the belt is carried by the net, and lies as it is cut)
                    s = s * sm(t.belt - .10, t.belt - .02, o.P[:, 1])
                if s.max() > 0:
                    P = o.P - o.N * evenly(o, s)[:, None]
                    d = P - was[i]
                    l = np.linalg.norm(d, axis=1, keepdims=True)
                    o.P = was[i] + d * np.minimum(1, most / np.maximum(l, 1e-9))
    for i, o in enumerate(low):
        if o.slot == 'lining':
            j = next(j for j in range(i - 1, -1, -1) if low[j].slot != 'lining')
            o.P = o.P + (low[j].P - was[j])[cKDTree(was[j]).query(o.P)[1]]
    for o in low:
        if o.C is not None:
            t.cage.bind(o)


def lift(t, high, low, clear=.008, reach=.07):
    """the other way about: a veil lies over whatever is under it, on one who stands there with her arms down"""
    m = poses(t)[0]
    up = [set_in(h, m)[0] for h in low]
    for o in high:
        for _ in range(3):
            q, R = set_in(o, m)
            z = meets(q.P, q.N, up, clear, reach, last=True)[0]
            s = np.where(np.isfinite(z), np.minimum(z + clear, .045), 0)
            if s.max() > 0:
                o.P = o.P + np.einsum('vab,vb->va', np.linalg.inv(R), q.N * evenly(o, s)[:, None])
    for o in high:
        if o.C is not None:
            t.cage.bind(o)


# ------------------------------------------------------------------------------------------------------- parts of the body
def part(slot, b, keep, tris=None, out=0.0, uv=None, smooth=0):
    """the skin where `keep`, as its own piece. With `uv` (a rule for the places) it is first sewn together again where the donor's picture
    has its seams, ironed `smooth` times and simplified to about `tris` triangles; without, it keeps the donor's co-ordinates and corners"""
    T = b.T[keep[b.T].all(1)]
    u, i = np.unique(T, return_inverse=True)
    T, P, N, D = i.reshape(T.shape), b.P[u], b.N[u], b.D[u]
    _, first, g = np.unique(np.round(P, 4), axis=0, return_index=True, return_inverse=True)
    g = g.ravel()
    if uv is not None:
        P, N, D, T = P[first], N[first], D[first], g[T]
        T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 2] != T[:, 0])]
        g = np.arange(len(P))
        for _ in range(smooth):
            s, n = np.zeros_like(P), np.zeros(len(P))
            for x, y in ((0, 1), (1, 2), (2, 0)):
                np.add.at(s, T[:, x], P[T[:, y]])
                np.add.at(n, T[:, x], 1)
            P = P * .5 + s / np.maximum(n, 1)[:, None] * .5
    F = lambda: np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    S = np.zeros((g.max() + 1, 3))
    for t in range(3):
        np.add.at(S, g[T[:, t]], F())
    n = unit(S)[g]
    n[(n * N).sum(1) < 0] *= -1
    if uv is not None and tris and len(T) > tris:
        T = decimate.simplify(P, T, tris / len(T), max_err=6e-3)
        u, i = np.unique(T, return_inverse=True)
        T, P, n, D = i.reshape(T.shape), P[u], n[u], D[u]
        return Surf(slot, P + n * out, n, uv(P), T, D)
    return Surf(slot, P + n * out, n, b.UV[u] if uv is None else uv(P), T, D)


# --------------------------------------------------------------------------------------------------------- the wardrobe
FOLD = lambda t, hem=.075, k=1.0: [(hem, .026 * k), (t.knee, .019 * k), (t.hip, .010 * k), (t.belt - .02, .004), (t.belt + .03, .006), (t.chest, .004), (t.neck - .06, 0)]


def robe(t, hem=.105, deep=.105, half=.52, wide=.045, cuff=1.0, much=1.0, placket=.20, trim='trim', add=0.0, slot='robe', off=0.0, collar=True, arms=-.05):
    """the long robe of the house: laid over itself in front, belted, to the ankle. `arms`: where its sleeves begin (under a coat only what shows of them)"""
    top = t.vee(deep, half=half)
    q = dict(add=add, much=much, folds=FOLD(t, hem))
    o = t.round(slot, hem, top, hemmed=.012, off=off, edge=.034, **q)
    if collar and t.lod < 2:
        # what is worn under it, a finger's breadth of it along the throat
        o += t.round('under', t.under(top, .030), lambda a: top(a) + .012, add=add - .004, off=off + .001, rows=2, skirted=False)
    if trim and t.lod < 2:
        o += t.round(trim, t.under(top, .034), lambda a: top(a) + .001, off=off + .006, rows=2, **q)
        low = float(top(np.array([placket]))[0]) - .02
        o += t.round(trim, hem, low, off=off + .006, th=(placket - .055, placket + .055), **q)
        o += t.round(trim, hem, hem + .042, off=off + .006, rows=2, **q)
    e = [(-.3, .012 + add), (.5, .017 + add), (cuff, .020 + add)]
    fl = [(.45, 0), (cuff, wide)]
    o += t.sleeves(slot, arms, cuff, e, flare=fl, off=off, folds=[(.1, 0), (.35, .003), (.55, .005), (.75, .004), (cuff, .001)])
    if trim and t.lod < 2:
        o += t.sleeves(trim, cuff - .09, cuff, e, flare=fl, off=off + .004, inner=False)
    return o


def shirt(t, cuff=1.05, collar=True):
    """the linen: a collar that stands round the throat, or a plain neck; what shows of it at the wrists"""
    # (well inside the robe but where it comes out at the throat)
    n = t.neck
    lower = lambda A, Y: -.010 * (1 - sm(n - .03, n + .045, Y))
    if collar:
        top = lambda a: n + .080 - .012 * np.exp(-(((np.asarray(a, float) + math.pi) % TAU - math.pi) / .5) ** 2)
        o = t.round('shirt', t.chest - .02, top, add=-.0055, skirted=False, bulge=lower)
        if t.lod < 2:
            o += t.round('shirt', lambda a: top(a) - .026, lambda a: top(a) + .001, add=-.0015, rows=1, skirted=False, hemmed=.006)
    else:
        # (and this one lies on the skin where it ends, two fingers of it bound)
        top = t.linen()
        lies = lambda A, Y: -.010 * (1 - sm(-.115, -.060, Y - top(A)))
        o = t.round('shirt', t.chest - .02, top, add=-.003, skirted=False, bulge=lies, edge=.030)
        if t.lod < 2:
            o += t.round('shirt', t.under(top, .014), lambda a: top(a) + .001, add=.0005, rows=1, skirted=False, hemmed=.004)
    for q in o:
        q.fold = 2
    return o + (t.sleeves('shirt', .80, cuff, [(.7, .005), (1.1, .006)]) if cuff and t.lod < 2 else [])


def sash(t, high=.078, slot='sash', off=.015, end=.34, at=.42, add=0.0, half=None):
    """a cloth wound round the waist, with its end hanging. `half`: only so far round to both sides of the front, where a coat hides the rest"""
    b = t.belt
    o = t.round(slot, b - high * .5, b + high * .5, add=add, th=(-half, half) if half else None, off=off, folds=[(b - high, .004), (b + high, .004)], ks=(3, 5), twist=34,
                rows=(6, 3, 1)[t.lod], skirted=False)
    if end and t.lod < 2:
        w = [(b - end, .012), (b, .003)]
        o += t.round(slot, b - end, b - high * .2, add=add, off=off + .012, th=(at - .15, at + .15), folds=w, ks=(17, 23), seed=6)
        o += t.round(slot, b - end * .8, b - high * .2, add=add, off=off + .020, th=(at - .02, at + .24), folds=w, ks=(17, 23), seed=7)
    return o


def coat(t, hem=.155, gap=.30, wide=.085, cuff=.92, fur=True, slot='coat', edge='fur', off=.016, close=.0):
    """a coat worn open over a robe: it hangs from the shoulders, is not belted, and has an edge of its own"""
    b, n = t.belt, t.neck
    q = dict(add=.010, much=1.10, folds=FOLD(t, hem, .95), off=off)
    # it falls straight from the breast: no waist
    r0 = lambda A, Y: .030 * sm(t.chest - .02, b + .02, Y) * (1 - sm(b - .02, t.hip - .10, Y) * .75)
    th = (gap, TAU - gap)
    w = .075 if edge == 'fur' else .045
    neck = lambda a: n + .020 - .052 * (1 - sm(gap - w * 1.6, gap + .45, np.abs((np.asarray(a, float) + math.pi) % TAU - math.pi)))
    o = t.round(slot, hem, neck, th=th, hemmed=.014, bulge=r0, edge=.055, **q)
    if t.lod < 2:
        lift = off + (.010 if edge == 'fur' else .005)
        q2 = dict(q, off=lift)
        for x in (gap, TAU - gap):
            o += t.round(edge, hem, lambda a: neck(a) + .002, th=(x - w * 1.6, x + w * 1.6), bulge=r0, **q2)
        o += t.round(edge, t.under(neck, .055), lambda a: neck(a) + .004, th=th, bulge=r0, rows=2, **q2)
        o += t.round(edge, hem, hem + .055, th=th, bulge=r0, rows=2, **q2)
    e = [(-.3, .020), (.5, .030), (cuff, .034)]
    fl = [(.30, 0), (cuff, wide)]
    o += t.sleeves(slot, -.06, cuff, e, flare=fl, off=off * .7, folds=[(.1, 0), (.4, .004), (.7, .005), (cuff, .001)])
    if t.lod < 2:
        o += t.sleeves(edge, cuff - .10, cuff, e, flare=fl, off=off * .7 + (.010 if edge == 'fur' else .004), inner=False)
    return o


def vest(t, hem=.135, gap=.36, slot='coat', edge='edge', off=.012):
    """the same without sleeves"""
    q = dict(add=.006, much=1.08, folds=FOLD(t, hem, .95))
    th = (gap, TAU - gap)
    # (its neck lies lower than the robe's, all the way round: where the two end in the same place both look torn)
    neck = lambda a: t.neck + .014 - .030 * (1 - sm(gap, gap + .75, np.abs((np.asarray(a, float) + math.pi) % TAU - math.pi)))
    o = t.round(slot, hem, neck, th=th, hemmed=.012, off=off, edge=.040, **q)
    if t.lod < 2:
        o += t.round(edge, t.under(neck, .040), lambda a: neck(a) + .002, th=th, rows=2, off=off + .006, **q)
        for x in (gap, TAU - gap):
            o += t.round(edge, hem, lambda a: neck(a) + .001, th=(x - .06, x + .06), off=off + .006, **q)
        o += t.round(edge, hem, hem + .045, th=th, rows=2, off=off + .006, **q)
        # over the shoulder, as wide as the bone
        o += t.sleeves(slot, -.06, .16, [(-.3, .026), (.2, .030)], off=off * .5)
    return o


def chuba(t, hem=.42, deep=.125, cuff=1.0, trim='trim', add=.004, legs=True, blouse=1.0):
    """the knee coat of the mountains, trousers under it, a pouch of cloth over the belt"""
    b = t.belt
    pouch = lambda A, Y: blouse * .032 * sm(b + .045, b + .085, Y) * (1 - sm(b + .10, b + .24, Y)) * (1 + .25 * np.cos(A))
    q = dict(add=add, much=1.5, folds=[(hem, .024), (t.hip, .013), (b - .02, .005), (b + .05, .008), (t.chest, .004), (t.neck - .06, 0)])
    top = t.vee(deep, half=.62)
    o = t.round('robe', hem, top, hemmed=.013, bulge=pouch, edge=.046, **q)
    if t.lod < 2:
        o += t.round('under', t.under(top, .030), lambda a: top(a) + .012, add=add - .004, off=.001, rows=2, skirted=False)
        o += t.round(trim, t.under(top, .046), lambda a: top(a) + .001, off=.006, rows=2, bulge=pouch, **q)
        o += t.round(trim, hem, hem + .052, off=.006, rows=2, **q)
        o += t.round(trim, hem, b - .02, off=.006, th=(-.62, -.48), **q)
    e = [(-.3, .014), (.5, .021), (cuff, .022)]
    o += t.sleeves('robe', -.05, cuff, e, flare=[(.5, 0), (cuff, .020)], folds=[(.1, 0), (.4, .004), (.7, .006), (cuff, .002)])
    if t.lod < 2:
        o += t.sleeves(trim, cuff - .13, cuff, e, flare=[(.5, 0), (cuff, .020)], off=.004, inner=False)
    return o + (trousers(t) if legs else [])


def work(t, hem=.46, cuff=.60):
    """a smock with the sleeves pushed up, over trousers"""
    b = t.belt
    q = dict(add=.008, much=1.3, folds=[(hem, .020), (t.hip, .012), (b, .006), (t.chest, .005), (t.neck - .06, 0)])
    o = t.round('robe', hem, t.vee(.09, half=.40), hemmed=.010, **q)
    rolled = t.lod < 2
    # (the roll of it is the smock's wrong side. It has no thickness of its own over the smock, so it is cut wider, and the smock ends within it)
    o += t.sleeves('robe', -.05, cuff - (.07 if rolled else 0), [(-.3, .014), (.5, .022), (cuff, .016)], folds=[(.1, 0), (.35, .005), (cuff, .004)], inner=not rolled)
    if rolled:
        o += t.sleeves('under', cuff - .135, cuff + .02, [(0, .034), (cuff - .10, .043), (cuff - .02, .043), (cuff + .02, .036)], folds=[(0, .003), (1, .003)])
    return o + trousers(t)


HOLDS = {'rest': ('rest', 'rest'), 'right': ('rest', 'grip'), 'both': ('grip', 'grip'), 'flat': ('flat', 'flat'), 'clasp': ('grip', 'rest')}          # (left, right)
SIZE = {'base_m': (1.0, 1.0), 'base_f': (.90, .90)}
_raw_hands = {}


def hand_frame(c, S):
    """the wrist, and a hand's own axes: x out of the palm, y to the thumb, z from the wrist through the middle of the knuckles"""
    P = lambda n: c.jpos[c.J[S + n]]
    W = P('Hand')
    x = mp.grip_frame(c, S)[:3, 0]
    z = np.mean([P('Hand' + n + '1') for n in ('Index', 'Middle', 'Ring', 'Pinky')], 0) - W
    z = unit(z - x * (z @ x))
    y = np.cross(z, x)
    return W, np.stack([x, y * np.sign(y @ (P('HandIndex1') - P('HandPinky1'))), z], 1)


CAVITY = np.array([.0285, 0, .083])                                             # where a shaft lies in a closed hand of 19 cm


def _hand(job):
    pose, long, size, slim, wrist, arm, up, elbow = job
    return folk_hands.Hand(pose, size, slim, wrist, arm, up, elbow).mesh(1000, .0024 * size)


def hand_job(b, pose, long, fat):
    W, R = hand_frame(b.c, 'Right')
    a = b.sl['Right']
    way = R.T @ unit(b.j('RightForeArm') - W)
    r = lambda back: float(a['R'][int(np.searchsorted(a['t'], a['wrist'] - back))].mean())
    k, s = SIZE[b.name]
    return (pose, long, k, s * fat, (.0192 * k * fat ** .5, .0272 * k * fat ** .5), tuple(np.round(way, 4)), .89 * float(np.linalg.norm(b.j('RightForeArm') - W)) if long else .09, min(r(.17) * .93, .046 * k * fat))


def hands(t, hold='rest', long=False, fat=1.0):
    """both hands, as they hold (`HOLDS`); long: with the forearms of one whose sleeves are up"""
    b, o = t.b, []
    for S, pose in zip(('Left', 'Right'), HOLDS[hold]):
        job = hand_job(b, pose, long, fat)
        if job not in _raw_hands:
            _raw_hands[job] = _hand(job)
        P, N, T, C, ao = _raw_hands[job]
        if t.lod:
            keep = (0, 260, 64)[t.lod]
            T = np.asarray(decimate.simplify(P, T, keep / len(T), .05))
            u, i = np.unique(T, return_inverse=True)
            P, N, T, C, ao = P[u], N[u], i.reshape(T.shape), C[u], ao[u]
        W, R = hand_frame(b.c, S)
        if np.linalg.det(R) < 0:
            T = T[:, ::-1]
        D = np.zeros((len(P), len(JOINTS)))
        D[:, JX[S + 'Hand']] = sm(-.032, .012, P[:, 2])
        D[:, JX[S + 'ForeArm']] = 1 - D[:, JX[S + 'Hand']]
        g = Surf('face', W + P @ R.T, N @ R.T, np.zeros((len(P), 2)), T, D, ao)
        g.col = linear(TONE) * C
        o.append(g)
    return o


def apron(t, hem=.25, bib=True, slot='apron', half=1.05, off=.018, edge=None, add=.008, much=1.35):
    """tied round the waist, to the shin; with a bib or without"""
    b = t.belt
    w = [(hem, .022), (t.knee, .016), (t.hip, .010), (b, .004), (t.chest, .002)]
    q = dict(add=add, much=much, folds=w, off=off)
    o = t.round(slot, hem, b + .03, th=(-half, half), hemmed=.006, **q)
    if bib:
        o += t.round(slot, b + .01, t.chest + .07, th=(-.60, .60), **q)
    if edge and t.lod < 2:
        o += t.round(edge, hem, hem + .05, th=(-half, half), rows=2, **dict(q, off=off + .005))
    if t.lod < 2:
        o += t.round(slot, b - .012, b + .022, add=add, off=off + .004, rows=1, skirted=False)
    return o


def gown(t, hem=.085, cuff=1.02, wide=.10):
    """a woman's long gown: close to the ribs, wide below, a girdle low on the hips"""
    b = t.belt
    top = lambda a: t.neck + .030 - .085 * np.exp(-(((np.asarray(a) + math.pi) % TAU - math.pi) / .50) ** 2)
    q = dict(add=-.004, much=1.65, folds=[(hem, .040), (t.knee, .028), (t.hip, .013), (b, .004), (t.chest, 0)])
    o = t.round('robe', hem, top, hemmed=.012, edge=.026, **q)
    if t.lod < 2:
        o += t.round('trim', t.under(top, .026), lambda a: top(a) + .001, off=.005, rows=2, **q)
        o += t.round('trim', hem, hem + .075, off=.006, rows=2, **q)
        o += t.round('trim', hem, lambda a: np.full(np.shape(a), t.neck - .06), off=.006, th=(-.05, .05), **q)
    e = [(-.3, .007), (.5, .008), (.80, .010), (cuff, .012)]
    o += t.sleeves('robe', -.05, cuff, e, flare=[(.72, 0), (cuff, wide)], folds=[(.1, 0), (.5, .003), (.8, .002)])
    if t.lod < 2:
        o += t.sleeves('trim', cuff - .06, cuff, e, flare=[(.72, 0), (cuff, wide)], off=.003, inner=False)
    y = t.hip + .035
    dip = lambda a: -.030 * np.cos(np.asarray(a))
    o += t.round('sash', lambda a: y - .035 + dip(a), lambda a: y + .035 + dip(a), off=.013, rows=2, **q)      # (in the gown's own folds, or they come through it)
    return o


def shawl(t, slot='mantle', low=.62, over='Left', wide=1.0):
    """the length of cloth monks wear: round the body under one arm, over the other shoulder"""
    s = 1.0 if over == 'Left' else -1.0
    n, b = t.neck, t.belt
    up = lambda a: np.sin(np.asarray(a)) * s * .5 + .5                          # 0 under the free arm, 1 at the covered shoulder
    top = lambda a: (n - .175) + (.180 * sm(.28, .80, up(a)))
    hem = lambda a: low + .10 * (1 - up(a)) + .03 * np.sin(np.asarray(a) * 2 + 1)
    w = [(low, .024), (b, .017), (t.chest, .011), (n - .02, .005)]
    o = t.round(slot, hem, top, add=.030 * wide, much=.75, folds=w, hemmed=.012, edge=.034)
    if t.lod < 2:
        o += t.round(slot, t.under(top, .034), lambda a: top(a) + .002, add=.030 * wide, off=.005, much=.75, folds=w, rows=2, hemmed=.008)
    o += t.sleeves_one(slot, over, -.06, .62, [(-.3, .034), (.3, .040), (.62, .048)], flare=[(.1, 0), (.62, .050)], folds=[(0, .003), (.6, .008)])
    return o


def cloak(t, hem=.30, gap=.42, slot='mantle', edge=None, off=.030):
    """from the shoulders over everything, arms and all"""
    n = t.neck
    wide = lambda A, Y: (.055 + .065 * np.abs(np.sin(A))) * sm(n - .02, t.chest - .16, Y)
    q = dict(add=.012, much=.9, folds=[(hem, .034), (t.hip, .026), (t.chest, .012), (n - .03, 0)], off=off, bulge=wide)
    o = t.round(slot, hem, n + .040, th=(gap, TAU - gap), hemmed=.014, edge=.06, **q)
    if edge and t.lod < 2:
        o += t.round(edge, t.under(lambda a: np.full(np.shape(a), n + .042), .06), n + .044, th=(gap, TAU - gap), rows=2, **dict(q, off=off + .012))
        for x in (gap, TAU - gap):
            o += t.round(edge, hem, n + .042, th=(x - .07, x + .07), **dict(q, off=off + .010))
    return o


def towel(t):
    """what is worn in the bath: a sheet wound under the arms, a second one over the shoulders"""
    w = [(.10, .018), (t.hip, .010), (t.chest, .004)]
    o = t.round('robe', .10, t.chest + .045, add=.006, much=.55, folds=w, ks=(7, 12), twist=3, hemmed=.012)
    o += t.round('trim', .12, .155, add=.006, much=.55, folds=w, ks=(7, 12), twist=3, off=.004, rows=1) if t.lod < 2 else []
    q = dict(add=.027, much=.3, ks=(5, 9), seed=8, skirted=False, folds=[(t.belt, .012), (t.neck, .004)])
    cowl = lambda A, Y: -.040 * sm(t.neck - .060, t.neck + .030, Y)
    two = t.round('under', t.belt + .05, lambda a: t.neck + .072 - .020 * np.exp(-(((np.asarray(a, float) + math.pi) % TAU - math.pi) / .6) ** 2), hemmed=.010, bulge=cowl, **q)
    tuck(t, o, two, .012, .06)
    o += two
    o += t.sleeves('under', -.06, .55, [(-.3, .032), (.55, .042)], flare=[(.1, 0), (.55, .055)], folds=[(0, .002), (.5, .007)])
    return o


def armour(t):
    """the guard's coat of small plates over the chuba: breast and back, the thighs in two leaves, the shoulders"""
    b, n = t.belt, t.neck
    q = dict(add=.012)
    o = t.round('plate', b - .02, lambda a: t.vee(.045, .020, .8)(a) - .012, skirted=False, **q)
    for x in (.80, TAU - .80):
        o += t.round('plate', t.knee + .10, b - .005, th=(x - .66, x + .66), add=.012, much=1.45, off=.014)
    o += t.round('plate', t.knee + .16, b - .005, th=(math.pi - .75, math.pi + .75), add=.012, much=1.45, off=.014)
    if t.lod < 2:
        for x in (.80, TAU - .80):
            o += t.round('leather', t.knee + .10, t.knee + .125, th=(x - .66, x + .66), rows=1, add=.012, much=1.45, off=.020)
    o += t.sleeves('plate', -.03, .36, [(-.3, .034), (.36, .040)], flare=[(0, 0), (.36, .020)], off=.004)
    o += t.sleeves('leather', .62, .97, [(0, .020), (1, .017)], off=.003)
    return o


def boots(t, high=.27, slot='boots'):
    """soft boots: lofted in level slices round the ankle, from the sole up"""
    b, o = t.b, []
    k = (b.j('LeftUpLeg')[1] - b.j('LeftFoot')[1]) / .87
    rows = [(0, .150, .070, .037), (.004, .176, .078, .046), (.016, .182, .081, .050), (.030, .177, .079, .049), (.046, .158, .075, .047), (.060, .128, .071, .045),
            (.074, .098, .068, .043), (.090, .074, .066, .042), (.112, .057, .061, .042), (.15, .052, .058, .044), (.21, .051, .057, .046), (high, .052, .057, .048)]
    rows = [r for r in rows[:-1] if r[0] < high - .01] + [(high, *rows[-1][1:])]
    if t.lod:
        rows = rows[::2] + rows[-1:] if t.lod == 1 else [rows[i] for i in (0, 2, 5, 7, len(rows) - 1)]
    n = (22, 12, 7)[t.lod]
    th = np.linspace(0, TAU, n + 1)
    for S in ('Left', 'Right'):
        A, B, K = b.j(S + 'Foot'), b.j(S + 'ToeBase'), b.j(S + 'Leg')
        f = unit((B - A) * [1, 0, 1])
        r = np.array([f[2], 0, -f[0]])
        P = []
        for y, fr, bk, w in rows:
            c = A * [1, 0, 1] + (K - A) * [1, 0, 1] * max(0, y * k - A[1]) / (K[1] - A[1])
            x, z = np.sin(th), np.cos(th)
            z = np.where(z > 0, z * fr, z * bk)
            sq = np.sign(x) * np.abs(x) ** .8                                    # squarer than an egg
            P.append(c + (sq * w * k)[:, None] * r + (z * k)[:, None] * f + np.array([0, y * k, 0]))
        P = np.array(P)
        Q = P.reshape(-1, 3)
        toe = sm(.05, .11, (Q - A) @ f) * (Q[:, 1] < .10)
        leg = sm(.07, .16, Q[:, 1])
        D = np.zeros((len(Q), len(JOINTS)))
        D[:, JX[S + 'Leg']], D[:, JX[S + 'ToeBase']] = leg, toe * (1 - leg)
        D[:, JX[S + 'Foot']] = (1 - toe) * (1 - leg)
        g = sheet(slot, P, np.stack([np.broadcast_to(th * .06, P.shape[:2]), P[..., 1]], -1), D, True)
        if ((g.P - Q.mean(0)) * g.N).sum() < 0:
            g.N, g.T = -g.N, g.T[:, ::-1]
        o.append(g)
    return o


def trousers(t, low=.22, full=.034, slot='trousers'):
    """wide at the knee, gathered into the boots"""
    b, o = t.b, []
    n = (22, 12, 7)[t.lod]
    th = np.linspace(0, TAU, n + 1)
    for S in ('Left', 'Right'):
        H, K, A = b.j(S + 'UpLeg'), b.j(S + 'Leg'), b.j(S + 'Foot')
        m = b.D[:, [JX[S + q] for q in ('UpLeg', 'Leg')]].sum(1) > .5
        V = b.P[m]
        ys = np.linspace(low, H[1] - .07, (20, 9, 5)[t.lod])
        P, base = [], []
        for y in ys:
            c = K + (H - K) * (y - K[1]) / (H[1] - K[1]) if y > K[1] else A + (K - A) * (y - A[1]) / (K[1] - A[1])
            q = V[np.abs(V[:, 1] - y) < .02]
            c = np.array([(q[:, 0].min() + q[:, 0].max()) / 2, y, (q[:, 2].min() + q[:, 2].max()) / 2]) if len(q) > 6 else c
            r = np.percentile(np.linalg.norm((q - c)[:, [0, 2]], axis=1), 90) if len(q) > 6 else .07
            up = 1 - .85 * sm(K[1] - .10, K[1] + .06, y)
            e = .006 + full * sm(low - .01, low + .13, y) * up
            w = waves(7 if S == 'Left' else 8, (3, 5, 8))(th + y * 3) * .006 * (1 + 1.5 * (1 - sm(low, low + .12, y))) * up
            R = r + e + w + .004 * np.sin(y * 74 + 1.6 * np.sin(th)) * up
            P.append(np.stack([c[0] + np.sin(th) * R, np.full(n + 1, y) - .02 * np.exp(-((y - low - .03) / .03) ** 2) * (1 + w * 60), c[2] + np.cos(th) * R], 1))
        P = np.array(P)
        Q = P.reshape(-1, 3)
        x = sm(K[1] - .07, K[1] + .07, Q[:, 1])
        hp = sm(H[1] - .16, H[1] + .02, Q[:, 1]) * .5
        D = np.zeros((len(Q), len(JOINTS)))
        D[:, JX[S + 'Leg']], D[:, JX[S + 'UpLeg']], D[:, JX['Hips']] = 1 - x, x * (1 - hp), x * hp
        g = sheet(slot, P, np.stack([np.broadcast_to(th * .09, P.shape[:2]), P[..., 1]], -1), D, True)
        if ((g.P - Q.mean(0)) * g.N * [1, 0, 1]).sum() < 0:
            g.N, g.T = -g.N, g.T[:, ::-1]
        o.append(g)
    return o


def hose(t, low=.250, slot='trousers'):
    """knitted stockings, from inside the boot to the middle of the thigh: under a gown there is a leg all the same, and whoever kneels to a floor shows it"""
    b, o = t.b, []
    k = (b.j('LeftUpLeg')[1] - b.j('LeftFoot')[1]) / .87
    n = (14, 9, 6)[t.lod]
    th = np.linspace(0, TAU, n + 1)
    for S in ('Left', 'Right'):
        H, K, A = b.j(S + 'UpLeg'), b.j(S + 'Leg'), b.j(S + 'Foot')
        V = b.P[b.D[:, [JX[S + q] for q in ('UpLeg', 'Leg')]].sum(1) > .5]
        P = []
        for y in np.linspace(low * k, K[1] + (H[1] - K[1]) * .52, (13, 7, 4)[t.lod]):
            c = K + (H - K) * (y - K[1]) / (H[1] - K[1]) if y > K[1] else A + (K - A) * (y - A[1]) / (K[1] - A[1])
            q = V[np.abs(V[:, 1] - y) < .02]
            c = np.array([(q[:, 0].min() + q[:, 0].max()) / 2, y, (q[:, 2].min() + q[:, 2].max()) / 2]) if len(q) > 6 else c
            r = np.percentile(np.linalg.norm((q - c)[:, [0, 2]], axis=1), 88) if len(q) > 6 else .055
            # (inside the boot's top; above it with a few wrinkles, as knitted wool has)
            r = min(r + .004, .046 * k + .9 * max(0, y - .275 * k)) + .0025 * np.sin(y * 96) * sm(.27, .30, y / k) * (1 - sm(K[1] - .12, K[1] - .04, y))
            P.append(np.stack([c[0] + np.sin(th) * r, np.full(n + 1, y), c[2] + np.cos(th) * r], 1))
        P = np.array(P)
        Q = P.reshape(-1, 3)
        x = sm(K[1] - .07, K[1] + .07, Q[:, 1])
        D = np.zeros((len(Q), len(JOINTS)))
        D[:, JX[S + 'Leg']], D[:, JX[S + 'UpLeg']] = 1 - x, x
        g = sheet(slot, P, np.stack([np.broadcast_to(th * .06, P.shape[:2]), P[..., 1]], -1), D, True)
        if ((g.P - Q.mean(0)) * g.N * [1, 0, 1]).sum() < 0:
            g.N, g.T = -g.N, g.T[:, ::-1]
        o.append(g)
    return o


# --------------------------------------------------------------------------------------------------------------- the heads
# whose heads are lent, and to whom. Each is laid on the bald head of the body it goes on (base_m, base_f), so that every hat fits all
FACES = {'male': ('base_m', 'bronze', 'scout', 'bone'), 'female': ('f_scout', 'f_bronze', 'f_bone')}
TONE = np.array([215, 174, 136]) / 255.0                                     # the skin every picture is brought to; a person's own is a share of it


def linear(c):
    c = np.asarray(c, float)
    return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


def srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= .0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - .055)


def picture(b):
    if not hasattr(b, 'im'):
        i = b.d.material['pbrMetallicRoughness']['baseColorTexture']['index']
        b.im = np.asarray(glbio.image(b.d, i).convert('RGB'), float) / 255
    return b.im


def seen(b, uv):
    """the picture's colours at these places"""
    im = picture(b)
    h, w = im.shape[:2]
    x, y = (uv[:, 0] % 1) * w - .5, (uv[:, 1] % 1) * h - .5
    return np.stack([map_coordinates(im[..., i], [y, x], order=1, mode='nearest') for i in range(3)], 1)


def kinds(c):
    """how much each colour is skin, and how much hair"""
    l = c @ [.3, .59, .11]
    warm = (c[:, 0] - c[:, 2]) / np.maximum(c[:, 0], 1e-3)
    return sm(.30, .45, l) * sm(.02, .10, warm) * (1 - sm(.62, .80, warm)), 1 - sm(.24, .36, l)


def JAW(a):
    """where a face ends below, metres above the neck's joint: at the chin, under the ear, at the nape"""
    return np.interp(a, [0, .5, 1.2, 1.6, 2.4, 3.2], [.086, .090, .112, .138, .140, .130])


BELOW = .075                                                                    # how far below its joint a neck goes on, under the clothes
THROAT = {'base_m': .052, 'base_f': .033, 'bone': .088, 'bronze': .068, 'f_bone': .056}      # where the throat comes down from under the chin, before the skull's axis (or the lender's collar begins)
HIGHER = {'bone': .014, 'bronze': .010, 'f_bone': .014}                         # ... and how much higher than on others that collar stood behind the jaw


def clip(f, T, *more):
    """a surface cut along the line where `f` is nought, and what lies above it kept (whole triangles left out make a saw of an edge): its
    triangles, and what belongs to its corners with that of the new ones behind"""
    up = f >= 0
    n = up[T].sum(1)
    out, new = [T[n == 3]], {}
    for t in T[(n > 0) & (n < 3)].tolist():
        q = []
        for a, b in zip(t, t[1:] + t[:1]):
            if up[a]:
                q.append(a)
            if up[a] != up[b]:
                q.append(new.setdefault((min(a, b), max(a, b)), len(f) + len(new)))
        out.append(np.array([[q[0], q[i], q[i + 1]] for i in range(1, len(q) - 1)]))
    if not new:
        return (out[0],) + more
    a, b = np.array(list(new)).T
    w = (f[a] / (f[a] - f[b]))[:, None]
    return (np.concatenate(out),) + tuple(np.concatenate([x, x[a] * (1 - w) + x[b] * w]) for x in more)


def cut_through(o, f):
    """the same surface with corners all along the line where `f` is nought: so that it can take a step there"""
    new = [clip(sg * f, o.T, o.P, o.N, o.UV, o.D) for sg in (1.0, -1.0)]
    n = len(new[0][1])
    q = Surf(o.slot, *[np.concatenate([new[0][i], new[1][i]]) for i in (1, 2, 3)], np.concatenate([new[0][0], new[1][0] + n]), np.concatenate([new[0][4], new[1][4]]))
    for k, v in vars(o).items():
        if k not in vars(q) or k in ('src', 'leaf'):
            setattr(q, k, v)
    return q


def round_about(r, P):
    """places about the skull's axis: how far round (0 to the front), how far out, how high over the neck's joint"""
    z = P[:, 2] - r.skull.zc
    return np.abs(np.arctan2(P[:, 0], z)), np.hypot(P[:, 0], z), P[:, 1] - r.j('Neck')[1]


def earless(r, a, y):
    """how far out the bald head reaches where its ears are, if it had none: straight across from the cheek to the bone behind them"""
    if not hasattr(r, 'sides'):
        A, R, Y = round_about(r, r.P[r.free & (r.D[:, JX['Head']] + r.D[:, JX['Neck']] > .35)])
        h = np.arange(.085, .30, .012)
        k = [np.array([np.median(R[(np.abs(A - a0) < .10) & (np.abs(Y - y0) < .016)]) if ((np.abs(A - a0) < .10) & (np.abs(Y - y0) < .016)).any() else np.nan for y0 in h]) for a0 in (1.24, 2.16)]
        r.sides = h, [np.interp(h, h[np.isfinite(q)], q[np.isfinite(q)]) for q in k]
    h, (c, d) = r.sides
    w = np.clip((a - 1.24) / (2.16 - 1.24), 0, 1)
    return np.interp(y, h, c) * (1 - w) + np.interp(y, h, d) * w


class Face:
    """a donor's head brought to where the bald head of `ref` is"""

    def __init__(s, c, donor, ref):
        s.name, s.ref = donor, ref
        s.b = b = ref if donor == ref.name else Body(c, donor)
        neck = ref.j('Neck')[1]
        if b is ref:
            P, N = b.P, b.N
            k = (b.D[:, JX['Head']] + b.D[:, JX['Neck']] > .35) & b.free
        else:
            # as the donor stands in its own file: laying a whole body on another skeleton pulls the jaws of these about
            g = mp.height(c) / mp.height(b.d)
            P, N, o = b.d.pos * g, b.d.nrm, b.d.jpos[b.d.J['Neck']] * g
            k = (P[:, 1] > o[1] - .06) & (np.hypot(P[:, 0] - o[0], P[:, 2] - o[2]) < .24)
            R, t, g = s.lay(P[k & (P[:, 1] > o[1] + .05)])
            P, N = P @ R.T * g + t, N @ R.T
            s.how = (R, t, g)
        T = b.T[k[b.T].all(1)]
        mid = P[T].mean(1)
        a = np.arctan2(mid[:, 0], mid[:, 2] - ref.skull.zc)
        if b is ref:
            keep = mid[:, 1] > neck - .12
        else:
            # what the picture shows on each triangle: nothing but skin and hair grows on a neck, and skin lies where the bald one's lies
            C = np.mean([seen(b, (b.UV[T] * np.array(w)[None, :, None]).sum(1)) for w in ((.6, .2, .2), (.2, .6, .2), (.2, .2, .6), (1 / 3, 1 / 3, 1 / 3))], 0)
            skin, hair = kinds(C)
            grey = (C.max(1) - C.min(1)) / np.maximum(C.max(1), 1e-3)
            K = (ref.D[:, JX['Head']] + ref.D[:, JX['Neck']] > .35) & ref.free
            near = cKDTree(ref.P[K]).query(mid)[0]
            aa, y = np.abs(a), mid[:, 1] - neck
            r = np.hypot(mid[:, 0], mid[:, 2] - ref.skull.zc)
            red, cold = (C[:, 0] > C[:, 1] * 2.1) | ((C[:, 0] > C[:, 1] * 1.75) & (aa > 1.1)), C[:, 2] > C[:, 0] * .96
            mouth = (np.abs(mid[:, 0]) < .038) & (y > .098) & (y < .165) & (aa < .8)
            warm = (C[:, 0] > C[:, 1] * 1.02) & (C[:, 1] > C[:, 2] * .97) & ~red
            edge, loose = s.line(mid), np.zeros(len(mid), bool)
            face = (aa < 1.75) & (near < .026) & (mouth | ((edge > -.012) & warm) | ((y > JAW(aa) + .022) & (aa < 1.25) & ~cold & ~red))
            if donor[1] == '_':
                back = {'f_scout': 1.05, 'f_bronze': 1.25, 'f_bone': 2.30}[donor]
                # (below the jaw nothing but what is nearly black: the scarf and the collar were brown)
                lock = (hair > .5) & (grey < .45) & (aa > back) & (y > (-.13 if donor == 'f_scout' else .0)) & (r < .19) & ((y > .10) | (C @ [.3, .59, .11] < .16))
                keep = np.where(y > .17, near < .12, face | lock | ((hair > .5) & (y > .125) & (near < .05)))
                loose = lock | ((hair > .5) & (aa > 1.30))
            else:
                if donor == 'bone':
                    face |= (aa < 1.75) & (near < np.where(mid[:, 2] - ref.skull.zc > .092, .040, .024)) & (edge > -.012) & (C[:, 0] > C[:, 2] * 1.12)
                keep = np.where(y > .19, near < .075, face | (hair > .4) & (C[:, 0] < .40) & ~cold & ~red & (near < .018) & (aa > 1.4) & (y > .138))
            keep = keep.astype(bool)
            # the lender's own bare nape is left out (what is under the hair is `scalp`), and a hole of a triangle or two in a cheek or a beard filled up again
            keep &= ~((aa > 1.95) & (hair < .35))
            g = np.unique(np.round(P, 4), axis=0, return_inverse=True)[1].ravel()[T]
            E = np.sort(np.concatenate([g[:, [0, 1]], g[:, [1, 2]], g[:, [2, 0]]]), 1)
            e = np.unique(E, axis=0, return_inverse=True)[1].ravel()
            for _ in range(3):
                n = np.bincount(e, np.tile(keep, 3), minlength=e.max() + 1)
                by = ((n[e] - np.tile(keep, 3)) > 0).reshape(3, -1).sum(0)
                keep |= ~keep & (by > 1) & (aa < 1.30) & (y > .070) & (near < .035)
        s.T, s.P, s.N, s.UV = T[keep], P, N, b.UV
        if b is ref:
            s.T, s.P, s.N, s.UV = clip(P[:, 1] - neck - .020, s.T, s.P, s.N, s.UV)
        s.on = s.rim = np.zeros(len(s.P))
        if b is not ref:
            big = s.whole(s.T, P)
            s.T, loose = s.T[big], loose[keep][big]
            s.seat(loose)
        s.weld()

    def line(s, P):
        """how far a place lies above the line where a lent face is cut off: below the ears, along the jaw, and under the chin close before the throat"""
        a, _, y = round_about(s.ref, P)
        side = y - np.interp(a, [0, .80, 1.2, 1.6, 1.80, 3.2], [.150, .135, .114, .138, .148, .148]) - HIGHER.get(s.name, 0) * sm(1.05, 1.40, a) * (1 - sm(1.80, 2.0, a))
        return np.maximum(side, np.minimum(P[:, 2] - s.ref.skull.zc - THROAT.get(s.name, THROAT[s.ref.name]), y - .062))

    def skin(s, P):
        """the place on the bald one's skin nearest to each of these, and the way it faces (his ears are not asked)"""
        r = s.ref
        if not hasattr(r, 'dust'):
            a, q, y = round_about(r, r.P)
            ear = (a > 1.24) & (a < 2.16) & (y > .10) & (q > earless(r, a, y) + .005)
            m = r.free & (y > -.06) & (r.D[:, JX['Head']] + r.D[:, JX['Neck']] > .05) & ~ear
            T = r.T[m[r.T].all(1)]
            W = np.array([(i, j, 7 - i - j) for i in range(8) for j in range(8 - i)]) / 7
            r.dust = np.einsum('kc,tcx->tkx', W, r.P[T]).reshape(-1, 3), unit(np.einsum('kc,tcx->tkx', W, r.N[T]).reshape(-1, 3))
            r.dusted = cKDTree(r.dust[0])
        i = r.dusted.query(P)[1]
        return r.dust[0][i], r.dust[1][i]

    def seat(s, loose):
        """cuts the lent face off along its line (what hangs `loose` is hair and stays), and lays what is near the cut on the throat it is to grow
        out of: every donor has another neck, and a collar round it"""
        T, L = s.T[~loose], s.T[loose]
        T, s.P, s.N, s.UV = clip(s.line(s.P), T, s.P, s.N, s.UV)
        s.T = np.concatenate([T, L])
        s.on = s.rim = np.zeros(len(s.P))
        s.weld()
        g = s.g[s.T]
        e, n = np.unique(np.sort(np.concatenate([g[:, [0, 1]], g[:, [1, 2]], g[:, [2, 0]]]), 1), axis=0, return_counts=True)
        E = s.P[s.first][np.unique(e[n == 1])]
        a, _, y = round_about(s.ref, E)
        hair = np.zeros(len(s.P), bool)
        hair[np.unique(s.T[len(T):])] = True
        if s.name[1] == '_':
            hair |= s.hairy() > .35
        k = (y < .165) & (a < 1.95) & ~hair[s.first][np.unique(e[n == 1])]
        a, _, y = round_about(s.ref, s.P)
        d = np.where(hair | (y > .19), 1.0, cKDTree(E[k]).query(s.P)[0])
        s.on, s.rim = sm(.017, .001, d), sm(.013, .001, d)
        Q, M = s.skin(s.P)
        s.P = s.P + (Q + M * .0004 - s.P) * s.on[:, None]

    def lay(s, H):
        """turns, moves and sizes a head until its face lies in the bald one's: nearest places, again and again, from several beginnings"""
        r = s.ref
        K = (r.D[:, JX['Head']] > .5) & r.free
        Q = r.P[K]
        nose = lambda V, d: V[np.argmax(np.where((np.abs(V[:, 0] - V[:, 0].mean()) < .025) & (V[:, 1] < V[:, 1].max() - d) & (V[:, 1] > V[:, 1].max() - d - .13), V[:, 2], -9))]
        n = nose(Q, .10)
        # from the brow to the chin; of a bearded one no chin
        lo, hi = (-.012, .070) if s.name == 'bone' else (-.082, .050)
        G = Q[(Q[:, 1] > n[1] + lo) & (Q[:, 1] < n[1] + hi) & (Q[:, 2] > n[2] - .075)]
        ht = cKDTree(H)
        best = None
        for d in (.08, .10, .12, .14, .16, .19, .22, .25):
            t, R, g = n - nose(H, d), np.eye(3), 1.0
            for i in range(50):
                X = (G - t) @ R / g                                             # the bald face, seen from the donor's
                e, j = ht.query(X)
                m = e < np.quantile(e, .80)
                A, B = H[j[m]], G[m]
                ca, cb = A.mean(0), B.mean(0)
                U, S, V = np.linalg.svd((B - cb).T @ (A - ca))
                E = np.diag([1, 1, np.sign(np.linalg.det(U @ V))])
                R = U @ E @ V
                g = float(np.clip((S * np.diag(E)).sum() / ((A - ca) ** 2).sum(), *((.84, 1.06) if s.name[1] == '_' else (.93, 1.08))))
                t = cb - R @ ca * g
            f = float(np.sqrt((e[m] ** 2).mean()))
            if best is None or f < best[0]:
                best = (f, R, t, g)
        s.err = best[0]
        return best[1:]

    @staticmethod
    def whole(T, P):
        """without the shreds"""
        g = np.unique(np.round(P, 4), axis=0, return_inverse=True)[1].ravel()[T]
        n = g.max() + 1
        l = connected_components(coo_matrix((np.ones(len(g) * 2), (np.r_[g[:, 0], g[:, 1]], np.r_[g[:, 1], g[:, 2]])), shape=(n, n)), directed=False)[1][g[:, 0]]
        A = np.linalg.norm(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]), axis=1) / 2
        big = np.bincount(l, A)
        return big[l] > .0022

    def weld(s):
        u, i = np.unique(s.T, return_inverse=True)
        s.T = i.reshape(s.T.shape)
        s.P, s.N, s.UV, s.on, s.rim = s.P[u], s.N[u], s.UV[u], s.on[u], s.rim[u]
        _, first, g = np.unique(np.round(s.P, 4), axis=0, return_index=True, return_inverse=True)
        s.g, s.first = g.ravel(), first
        F = np.cross(s.P[s.T[:, 1]] - s.P[s.T[:, 0]], s.P[s.T[:, 2]] - s.P[s.T[:, 0]])
        S = np.zeros((s.g.max() + 1, 3))
        for t in range(3):
            np.add.at(S, s.g[s.T[:, t]], F)
        n = unit(S)[s.g]
        n[(n * s.N).sum(1) < 0] *= -1
        s.N = n

    def hairy(s):
        """how much of a corner is hair, by the middle of what the triangles round it show"""
        W = ((.6, .2, .2), (.2, .6, .2), (.2, .2, .6), (1 / 3, 1 / 3, 1 / 3))
        h = np.mean([kinds(seen(s.b, (s.UV[s.T] * np.array(w)[None, :, None]).sum(1)))[1] for w in W], 0)
        g = s.g[s.T]
        a, n = np.zeros(s.g.max() + 1), np.zeros(s.g.max() + 1)
        for t in range(3):
            np.add.at(a, g[:, t], h)
            np.add.at(n, g[:, t], 1)
        return (a / np.maximum(n, 1))[s.g]

    def weights(s, P):
        """a head turns as one; the throat goes over into the chest"""
        r = s.ref
        n = r.j('Neck')[1]
        w = sm(n + .035, n + .125, P[:, 1] + .35 * np.maximum(0, P[:, 2] - r.skull.zc - .02))[:, None]
        D = r.near(np.stack([P[:, 0], np.minimum(P[:, 1], n + .05), P[:, 2]], 1))
        return D * (1 - w) + headed(len(P)) * w

    def surf(s, hat=False):
        """the whole head, or what of it is seen under a hat: nothing above the hat's line, and the hair pressed flat"""
        k, P, N, T = s.ref.skull, s.P.copy(), s.N, s.T
        a = np.arctan2(P[:, 0], P[:, 2] - k.zc)
        if hat:
            y = rim(k, a, .020, -.030)
            r = np.hypot(P[:, 0], P[:, 2] - k.zc)
            side = sm(.95, 1.35, np.abs(a))
            most = k.r(a, np.clip(P[:, 1], k.y0, k.top - .002)) + .004
            f = np.where(P[:, 1] > k.y0 - .02, np.minimum(1, most / np.maximum(r, 1e-4)), 1)
            f = 1 - (1 - f) * np.maximum(side, sm(y - .03, y - .01, P[:, 1]))
            P[:, 0], P[:, 2] = P[:, 0] * f, k.zc + (P[:, 2] - k.zc) * f
            T = T[(P[T][:, :, 1] < (y + .030)[T]).any(1)]
            if s.name[1] == '_':
                T = T[(P[T][:, :, 1] > s.ref.j('Neck')[1] + .055).all(1)]
        if s.b is not s.ref:
            # long hair lies on the shoulders and not in them
            t = s.ref.tailor
            z = t.h.z(np.minimum(P[:, 1], t.neck + .06))
            a = np.arctan2(P[:, 0], P[:, 2] - z)
            r = np.hypot(P[:, 0], P[:, 2] - z)
            least = (t.h.r(a, np.minimum(P[:, 1], t.neck + .06), t.hung) + .034) * sm(t.neck + .085, t.neck + .050, P[:, 1]) * (np.abs(a) > .6)
            f = np.where((r > .075) & (least > r), least / np.maximum(r, 1e-4), 1)
            P[:, 0], P[:, 2] = P[:, 0] * f, z + (P[:, 2] - z) * f
            if s.name[1] != '_':
                # short hair ends on the nape and not in the air a finger's breadth behind it
                a, y = np.arctan2(P[:, 0], P[:, 2] - k.zc), P[:, 1] - s.ref.j('Neck')[1]
                r = np.hypot(P[:, 0], P[:, 2] - k.zc)
                on = k.r(a, np.clip(P[:, 1], k.y0, k.top - .002)) + .0012
                w = (1 - sm(JAW(np.abs(a)) + .025, JAW(np.abs(a)) + .085, y)) * sm(1.75, 2.10, np.abs(a)) * (y > .03)
                f = np.where(r > on, 1 - w * (1 - on / np.maximum(r, 1e-4)), 1)
                P[:, 0], P[:, 2] = P[:, 0] * f, k.zc + (P[:, 2] - k.zc) * f
        u, i = np.unique(T, return_inverse=True)
        # (a head has nothing of its own in the shade: what stands in that place is how near the cut a corner is, where hair thins out and the lender's colours give way)
        o = Surf('skin', P[u], N[u], s.UV[u], i.reshape(T.shape), s.weights(P[u]), 1 - s.rim[u])
        o.src = s.b
        # how much of a corner is hair (its picture knows; round the eyes it is not asked)
        r = s.ref
        a, y = np.abs(np.arctan2(o.P[:, 0], o.P[:, 2] - r.skull.zc)), o.P[:, 1]
        o.hair = kinds(seen(s.b, o.UV))[1]
        if s.name == 'bone':
            o.hair = np.maximum(o.hair, s.hairy()[u])
        o.hair = o.hair * (1 - (a < .80) * (y < r.skull.brow + .030) * (y > r.j('Neck')[1] + .155))
        if s.b is not r:
            # (the lender's own nape shows under the hair: behind the ears all of it is dyed, as the scalp is)
            J = JAW(a) + r.j('Neck')[1]
            o.paint = sm(1.80, 2.05, a) * sm(J + .002, J + .020, y)
        return o

    def throat(s):
        """the neck under every head, and what it grows out of as far as a robe may stand open: the bald one's"""
        if s.b is s.ref:
            return [s.bald(lambda y, f, a: y < .14, .020)]
        return [s.bald(lambda y, f, a: f < .040)]

    def bald(s, where, top=9.0):
        """so much of the bald one's skin as lies `where` (height over the neck's joint, how far above the line of a lent face, how far round), and no higher than `top`"""
        r = s.ref
        zc = r.skull.zc
        a, q, y = round_about(r, r.P)
        # (its triangles are up to a hand's breadth long down there: whole ones left out made a star of the edge)
        o = part('skin', r, (y > -BELOW - .11) & ((q < .26) | (y > .02)) & (r.free | (y < .02)) & where(y, s.line(r.P), a))
        for f in (lambda q, y: y + BELOW, lambda q, y: np.where(y > .02, 1.0, .185 - q), lambda q, y: top - y):
            a, q, y = round_about(r, o.P)
            T, P, N, UV, D = clip(f(q, y), o.T, o.P, o.N, o.UV, o.D)
            u, i = np.unique(T, return_inverse=True)
            o = Surf('skin', P[u], N[u], UV[u], i.reshape(T.shape), D[u])
        a, q, y = round_about(r, o.P)
        f = s.line(o.P)
        J = JAW(a)
        # (well within the shirt from where a shirt begins: the lowest neck that there is)
        t = r.tailor
        z = t.h.z(o.P[:, 1])
        deep = lambda P: t.linen()(np.arctan2(P[:, 0], P[:, 2] - t.h.z(P[:, 1]))) - P[:, 1]
        o = cut_through(o, deep(o.P))
        a, q, y = round_about(r, o.P)
        f = s.line(o.P)
        J = JAW(a)
        z = t.h.z(o.P[:, 1])
        k = sm(.002, .042, deep(o.P))
        o.P = o.P - np.stack([o.P[:, 0] * k * .013 / np.maximum(q, .03), .011 * k, (o.P[:, 2] - z) * k * .013 / np.maximum(q, .03)], 1)
        # (a little narrower where it goes up into the head: a good deal under a face, hardly at all under the hair)
        i = .0010 + (.010 - .0085 * sm(1.35, 1.80, a)) * sm(.002, .026, f) * (s.b is not r)
        o.P = o.P - np.stack([np.sign(o.P[:, 0]) * np.minimum(np.abs(o.P[:, 0]), i), 0 * i, np.sign(o.P[:, 2] - zc) * i], 1)
        o.D, o.src = s.weights(o.P), r
        # the hair is dyed on, down to where a barber would draw the line
        if s.name == 'f_scout':
            # (hers hangs to the collar: what is between the locks is hair as well)
            J = J - (J - .062) * sm(1.45, 1.85, a)
        o.paint = sm(J - .009, J + .019, y) * sm(1.12, 1.42, a) * (s.b is not r)
        if s.name == 'bone':
            # (whose beard is his own: some of it grows down the throat)
            o.paint = np.maximum(o.paint, .72 * sm(-.030, .004, f) * sm(1.45, 1.0, a))
        return o

    def scalp(s, o, hat=False):
        """what is behind the hair `o` where that has gaps in it or ends in rags: skin, dyed as the hair is. (Without it one looked into an empty head from behind)"""
        if s.b is s.ref:
            return []
        k = s.ref.skull
        # (it begins a good way down the throat's own piece: a triangle with a corner on either side of the line belongs to neither)
        q = s.bald(lambda y, f, a: (f > -.035) & (a > 1.10) & (y > .085))
        # (without the bald one's ears, which came through the lender's)
        a, R, y = round_about(s.ref, q.P)
        most = earless(s.ref, a, y) - .0015 - .022 * np.sin(np.clip((a - 1.24) / (2.16 - 1.24), 0, 1) * math.pi) ** .7 * sm(.120, .150, y)
        e = (a > 1.24) & (a < 2.16) & (y > .10) & (R > most)
        q.P[e, 0] *= (most / R)[e]
        q.P[e, 2] = k.zc + (q.P[e, 2] - k.zc) * (most / R)[e]
        q.N[e] = unit(np.stack([q.P[e, 0], 0 * R[e], q.P[e, 2] - k.zc], 1))
        A, B, C = (o.P[o.T[:, i]] for i in range(3))

        def hit(P, d, far):
            """how far off along d the hair is met (inf: not within `far`)"""
            best = np.full(len(P), np.inf)
            e1, e2 = B - A, C - A
            for i in range(0, len(P), 64):
                p, v = P[i:i + 64, None], d[i:i + 64, None]
                h = np.cross(v, e2[None])
                det = (e1[None] * h).sum(-1)
                det = np.where(np.abs(det) < 1e-12, 1e-12, det)
                t = p - A[None]
                u = (t * h).sum(-1) / det
                g = np.cross(t, e1[None])
                w = (v * g).sum(-1) / det
                z = (e2[None] * g).sum(-1) / det
                z = np.where((u >= -.01) & (w >= -.01) & (u + w <= 1.01) & (z > 0) & (z < far), z, np.inf)
                best[i:i + 64] = z.min(1)
            return best
        out = hit(q.P, q.N, .07)
        below = hit(q.P, -q.N, .03)
        bare = np.isinf(out) & np.isinf(below)
        a = np.arctan2(q.P[:, 0], q.P[:, 2] - k.zc)
        near = q.P[:, 1] - s.ref.j('Neck')[1] < JAW(np.abs(a)) + .085
        if bare.any():
            near |= cKDTree(q.P[bare]).query(q.P)[0] < .030
        if hat:
            near &= q.P[:, 1] < rim(k, a, .020, -.030) + .030
        # (where the hair lies lower than this skull, under it)
        q.P = q.P - q.N * np.where(np.isinf(out) & np.isfinite(below), np.minimum(below, .03) + .002, 0)[:, None]
        T = q.T[near[q.T].any(1)]
        if not len(T):
            return []
        u, i = np.unique(T, return_inverse=True)
        g = Surf('skin', q.P[u], q.N[u], np.broadcast_to(q.UV[:1], (len(u), 2)).copy(), i.reshape(T.shape), q.D[u])
        g.src, g.paint = q.src, np.maximum(q.paint[u], .0)
        return [g]


def tone(b, C):
    """a donor's colours (sRGB) brought to the common skin; hair, eyes and lips keep their difference from it"""
    if not hasattr(b, 'mid'):
        im = picture(b)[::7, ::7].reshape(-1, 3)
        if hasattr(b, 'cheek'):
            im = b.cheek
        k = kinds(im)[0] > .8
        b.mid = np.median(linear(im[k]), 0)
    skin, hair = kinds(C.reshape(-1, 3))
    k = np.maximum(skin, .55 * (1 - hair)).reshape(C.shape[:-1])[..., None]
    L = linear(C)
    return srgb(L * (1 - k) + L * (linear(TONE) / b.mid) * k)


def pack(parts, w=1024, h=512, pad=4):
    """lays the scraps of picture that these surfaces (of one donor) use close together in a picture of their own and gives the surfaces its
    co-ordinates. Round every scrap lies its own colour and not what lay beside it in the donor's picture (cloth, mostly black: it came through at
    the seams as hairlines); hair, which is dyed anyway, gets half as much room as skin, and lies by itself"""
    b = parts[0].src
    im = picture(b)
    H, W = im.shape[:2]
    isl = []
    for o in parts:
        n = len(o.P)
        l = connected_components(coo_matrix((np.ones(len(o.T) * 2), (np.r_[o.T[:, 0], o.T[:, 1]], np.r_[o.T[:, 1], o.T[:, 2]])), shape=(n, n)), directed=False)[1]
        for c in range(l.max() + 1):
            i = np.nonzero(l == c)[0]
            q = o.UV[i] * [W, H]
            isl.append((o, i, np.floor(q.min(0)) - pad, np.ceil(q.max(0)) + pad))
    # (the same head with and without a hat: what is part of another scrap lies where that one lies)
    isl.sort(key=lambda d: -len(d[1]))
    seen_, same = [], {}
    for n, d in enumerate(isl):
        k = set(map(tuple, np.round(d[0].UV[d[1]], 5).tolist()))
        for m, e in seen_:
            if k <= e:
                same[n] = m
                break
        else:
            seen_.append((n, k))
    # the scraps cut out along their triangles, and what is round them filled up from the nearest place in them
    cut, hair = {}, {}
    for n, (o, i, lo, hi) in enumerate(isl):
        if n in same:
            continue
        bw, bh = (hi - lo).astype(int)
        m = Image.new('L', (int(bw), int(bh)), 0)
        d = ImageDraw.Draw(m)
        # (all that lies on this scrap, with a hat or without)
        for (o2, i2) in [(o, i)] + [(isl[q][0], isl[q][1]) for q in same if same[q] == n]:
            own = np.zeros(len(o2.P), bool)
            own[i2] = True
            for t in (o2.UV * [W, H] - lo)[o2.T[own[o2.T].all(1)]]:
                d.polygon([tuple(q) for q in t.tolist()], fill=255)
        m = np.asarray(m) > 0
        gx, gy = np.meshgrid(np.arange(bw) + int(lo[0]), np.arange(bh) + int(lo[1]))
        c = im[gy % H, gx % W]
        if m.any():
            near = distance_transform_edt(~m, return_distances=False, return_indices=True)
            c = c[near[0], near[1]]
            hair[n] = float(np.median(kinds(c[m])[1])) > .5
        cut[n] = c
    f = 1.0
    while True:
        # shelves, skin first, the tallest first
        box = [np.ceil((d[3] - d[2]) * f * (.5 if hair.get(same.get(n, n)) else 1.0)).astype(int) for n, d in enumerate(isl)]
        order = sorted((i for i in range(len(isl)) if i not in same), key=lambda i: (hair.get(i, False), -box[i][1], -box[i][0]))
        x = y = shelf = 0
        at, ok, last = {}, True, False
        for i in order:
            bw, bh = box[i]
            if x + bw > w or hair.get(i, False) != last:
                last = hair.get(i, False)
                x, y, shelf = 0, y + shelf, 0
            shelf = max(shelf, bh)
            if y + bh > h or bw > w:
                ok = False
                break
            at[i] = (x, y)
            x += bw
        if ok:
            break
        f *= .96
    out = np.full((h, w, 3), srgb(linear(TONE)))
    for o in parts:
        o.uv0, o.uv2 = o.UV, o.UV.copy()
    for i, (o, ix, lo, hi) in enumerate(isl):
        x, y = at[same.get(i, i)]
        lo = isl[same.get(i, i)][2]
        g = f * (.5 if hair.get(same.get(i, i)) else 1.0)
        if i not in same:
            bw, bh = box[i]
            gx, gy = np.meshgrid((np.arange(bw) + .5) / g - .5, (np.arange(bh) + .5) / g - .5)
            c = cut[i] if g > .75 else gaussian_filter(cut[i], (.42 / g, .42 / g, 0))
            out[y:y + bh, x:x + bw] = np.stack([map_coordinates(c[..., q], [gy, gx], order=1, mode='nearest') for q in range(3)], -1)
        o.uv2[ix] = ((o.UV[ix] * [W, H] - lo) * g + [x, y]) / [w, h]
    for o in parts:
        o.UV = o.uv2
    return tone(b, out), f


def far_head(parts, keep, ref):
    """a head for a distance: sewn together, simplified, its picture in its corners"""
    P = np.concatenate([o.P for o in parts])
    N = np.concatenate([o.N for o in parts])
    D = np.concatenate([o.D for o in parts])
    C, H = [], []
    for o in parts:
        # a corner's colour: the middle of the triangles round it
        e = np.zeros((len(o.P), 4))
        w = ((.6, .2, .2), (.2, .6, .2), (.2, .2, .6), (1 / 3, 1 / 3, 1 / 3))
        c = np.mean([linear(tone(o.src, seen(o.src, (o.UV[o.T] * np.array(q)[None, :, None]).sum(1)))) for q in w], 0)
        if hasattr(o, 'paint'):
            q = o.paint[o.T].mean(1)[:, None]
            c = c * (1 - q) + .012 * q
        elif o.slot == 'skin':
            q = 1 - o.ao[o.T].mean(1)[:, None]
            c = c * (1 - q) + linear(TONE) * q
        A = np.linalg.norm(np.cross(o.P[o.T[:, 1]] - o.P[o.T[:, 0]], o.P[o.T[:, 2]] - o.P[o.T[:, 0]]), axis=1)[:, None] + 1e-9
        for t in range(3):
            np.add.at(e, o.T[:, t], np.concatenate([c, np.ones((len(c), 1))], 1) * A)
        C.append(e)
    C = np.concatenate(C)
    n = np.cumsum([0] + [len(o.P) for o in parts])
    T = np.concatenate([o.T + n[i] for i, o in enumerate(parts)])
    _, first, g = np.unique(np.round(P, 4), axis=0, return_index=True, return_inverse=True)
    g = g.ravel()
    S = np.zeros((g.max() + 1, 4))
    np.add.at(S, g, C)
    T = g[T]
    T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 2] != T[:, 0])]
    P, N, D, C = P[first], N[first], D[first], S[:, :3] / S[:, 3:]
    T = decimate.simplify(P, T, min(1, keep / len(T)), max_err=1e-2)
    u, i = np.unique(T, return_inverse=True)
    o = Surf('face', P[u], N[u], np.zeros((len(u), 2)), i.reshape(T.shape), D[u])
    o.col = C[u]
    return o


def finer(o, T):
    """every triangle in four"""
    P, N, UV = o
    e = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1)
    u, i = np.unique(e, axis=0, return_inverse=True)
    i = i.ravel() + len(P)
    a, b, c = i[:len(T)], i[len(T):2 * len(T)], i[2 * len(T):]
    mid = lambda M: np.concatenate([M, M[u].mean(1)])
    return (mid(P), unit(mid(N)), mid(UV)), np.concatenate([np.stack(q, 1) for q in ((T[:, 0], a, c), (a, T[:, 1], b), (c, b, T[:, 2]), (a, b, c))])


def sewn(P, N, T):
    """places that coincide become one"""
    _, first, g = np.unique(np.round(P, 5), axis=0, return_index=True, return_inverse=True)
    return P[first], N[first], g.ravel()[T]


def beard(ref, long=0.0, thick=.013, lod=0):
    """grown on the bald head's jaw: thickest under the lip and at the chin, thin at the ears, `long` metres down from the chin"""
    k = ref.skull
    m = (ref.D[:, JX['Head']] > .4) & ref.free
    T = ref.T[m[ref.T].all(1)]
    _, first, g = np.unique(np.round(ref.P, 4), axis=0, return_index=True, return_inverse=True)
    T = g.ravel()[T]
    P, N = ref.P[first], ref.N[first]
    T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 2] != T[:, 0])]
    q = P[ref.D[first][:, JX['Head']] > .5]
    nose = q[np.argmax(np.where(np.abs(q[:, 0]) < .02, q[:, 2], -9))]
    lip = nose[1] - .040

    def mask(P):
        x, y, z = np.abs(P[:, 0]), P[:, 1], P[:, 2]
        a = np.abs(np.arctan2(P[:, 0], z - k.zc))
        # the upper line: from the corner of the mouth to the ear; the lower one: along the jaw and a little under it
        up = lip - .006 + .050 * sm(.50, 1.45, a) + .022 * (1 - sm(.012, .034, x)) + .015 * np.exp(-((x - .033) / .012) ** 2)
        lo = lip - .062 + .040 * sm(.7, 1.5, a)
        w = sm(up + .006, up - .010, y) * sm(lo - .020, lo + .004, y) * (1 - sm(1.42, 1.62, a))
        hole = np.exp(-(np.maximum(0, np.hypot(x / .024, (y - lip + .001) / .0075) - .75) * 3) ** 2)
        return w * (1 - hole)
    for _ in range((2, 1, 0)[lod]):
        w = mask(P)
        (P, N, _), T = finer((P, N, np.zeros((len(P), 2))), T[w[T].max(1) > 0])
        P, N, T = sewn(P, N, T)
    w = mask(P)
    T = T[w[T].max(1) > .02]
    u, i = np.unique(T, return_inverse=True)
    P, N, w, T = P[u], N[u], w[u], i.reshape(T.shape)
    a = np.arctan2(P[:, 0], P[:, 2] - k.zc)
    front = np.exp(-(a / .85) ** 2)
    tuft = waves(5, (11, 17, 29))(a + 4 * (P[:, 1] - lip))
    depth = thick * (.35 + .65 * front) * w * (1 + .22 * tuft) - .0040 * (1 - sm(.0, .40, w))
    low = sm(lip - .012, lip - .060, P[:, 1])
    down = long * np.exp(-(a / .62) ** 2) * low
    Q = P + N * depth[:, None]
    Q[:, 1] -= down * (1 + .10 * tuft)
    Q[:, 2] += .012 * np.sin(np.clip(down / max(long, 1e-3), 0, 1) * math.pi) * (long > 0) - down * .06
    Q[:, 0] *= 1 - .42 * np.clip(down / .16, 0, 1) ** 1.5
    F = np.cross(Q[T[:, 1]] - Q[T[:, 0]], Q[T[:, 2]] - Q[T[:, 0]])
    M = np.zeros_like(Q)
    for t in range(3):
        np.add.at(M, T[:, t], F)
    M = unit(M)
    if (M * N).sum() < 0:
        M, T = -M, T[:, ::-1]
    return Surf('hair', Q, M, np.stack([a * .10, Q[:, 1]], 1), T, headed(len(Q)), 1 - .45 * sm(.2, -.8, tuft) * w)


# ------------------------------------------------------------------------------------------------------- what is on a head
class Skull:
    """the bare head of a body as a tailor's block: how far it reaches round an upright axis; a hat is cut on it"""

    def __init__(s, body):
        s.b = body
        k = (body.D[:, JX['Head']] > .6) & body.free
        P = body.P[k]
        s.top = P[:, 1].max()
        s.y0 = body.j('Neck')[1] + .06
        s.h = Hull(P, s.y0, s.top - .004, step=.006, n=48, band=.009, soft=(1.2, 1.0))
        s.brow = s.top - .098 * (s.top - s.y0) / .29
        # the crown closes
        s.zc = float(s.h.z(s.brow))

    def r(s, a, y):
        y = np.asarray(y, float)
        q = np.clip((s.top - y) / .035, 0, 1)
        r = s.h.r(a, np.minimum(y, s.top - .035), None)
        return np.where(y > s.top - .035, r * np.sqrt(np.clip(1 - (1 - q) ** 2, 0, 1)), r)


def headed(n, joint='Head'):
    D = np.zeros((n, len(JOINTS)))
    D[:, JX[joint]] = 1
    return D


def rim(k, a, front=.0, back=-.045):
    """the line a hat sits on: over the brow, above the ears, low behind"""
    q = (1 - np.cos(np.asarray(a, float))) / 2
    return k.brow + front * (1 - q) + back * q


def crown(k, slot, prof, n=40, ripple=None, front=0.0, back=-.045, lod=0, over=None):
    """a hat of level rings on the block. A row of `prof` is (share of the way from the rim to the crown, metres off the skull), or
    ('h', metres above the rim, share of the rim's width) where a hat goes its own way"""
    n = (n, n * 2 // 3, 9)[lod]
    a = np.linspace(0, TAU, n + 1) if over is None else np.linspace(over[0], over[1], 5)
    q = list(prof)
    if lod and len(q) > 4:
        q = [q[i] for i in np.unique(np.linspace(0, len(q) - 1, max(4, len(q) // (1 + lod))).round().astype(int))]
    y0 = rim(k, a, front, back)
    r0 = k.r(a, y0)
    P = []
    if lod < 2 and over is None:
        r = k.r(a, y0) + q[0][1]
        P = [np.stack([np.sin(a) * (r - .012), y0 + .016, k.zc + np.cos(a) * (r - .012)], 1)]
    for w in q:
        if w[0] == 'h':
            y = y0 + (y0.mean() - y0) * min(1, w[1] / .12) + w[1]
            r = r0 * w[2]
        else:
            u, off = w[0], w[1]
            y = y0 * (1 - u) + u * k.top
            e = .003
            sl = np.clip((k.r(a, np.minimum(y + e, k.top)) - k.r(a, y - e)) / (2 * e), -9, 1)
            r = k.r(a, y) + off / np.sqrt(1 + sl * sl)
            y = y - off * sl / np.sqrt(1 + sl * sl)
            if u >= .999:
                r = r * 0 + .002
                y = y * 0 + k.top + off
        if ripple is not None and lod < 2:
            r = r + ripple(a, w[1] * 8 if w[0] == 'h' else w[0])
        P.append(np.stack([np.sin(a) * r, y, k.zc + np.cos(a) * r], 1))
    P = np.array(P)
    v = np.cumsum(np.r_[0, np.linalg.norm(np.diff(P[:, 0], axis=0), axis=1)])
    return _toward(k, sheet(slot, P, np.stack([np.broadcast_to(a * .09, P.shape[:2]), v[:, None] * np.ones(len(a))], -1), headed(P.shape[0] * len(a)), over is None))


def turban(k, lod=0, thick=.034, high=.10, wraps=6, slot='hat', lift=.0):
    """a long cloth wound round and round: its windings cross over the brow, and the cap shows in the middle"""
    n, m = (56, 30, 10)[lod], (37, 11, 5)[lod]
    a = np.linspace(0, TAU, n + 1)
    f = np.linspace(-.40, 1.10, m) * math.pi                                    # round the roll, from under the rim over the outside to the cap
    y0 = rim(k, a, .014 + lift, -.045 + lift)
    r0 = k.r(a, y0) + .002
    P, ao = [], []
    for g in f:
        x = (g / math.pi + .40) / 1.5 * wraps
        w = x + .9 * np.cos(a) * np.sign(math.cos(x * 2.1)) * .35 + .5 * np.sin(a * 2 + x)
        w = np.abs((w % 1) - .5) * 2 if lod < 2 else np.zeros_like(a)
        ridge = .0075 * (np.sqrt(np.clip(1 - w ** 2, 0, 1)) - .6) if lod < 2 else 0 * a
        c, s = math.cos(g), math.sin(g)
        lean = max(0, s) ** 1.5
        R = r0 + thick * .30 + (thick * (1 + .20 * np.abs(np.sin(a))) + ridge) * c - high * .20 * lean
        P.append(np.stack([np.sin(a) * R, y0 + high * .40 + (high * .52 + ridge) * s, k.zc + np.cos(a) * R], 1))
        ao.append(1 - .60 * w ** 6)
    P = np.array(P)
    v = np.broadcast_to((f * (thick + high) * .5)[:, None], P.shape[:2])
    g = sheet(slot, P, np.stack([np.broadcast_to(a * .13, P.shape[:2]), v], -1), headed(m * (n + 1)), True, np.array(ao))
    if ((g.P - np.array([0, k.brow + high * .4, k.zc])) * g.N).sum() < 0:
        g.N, g.T = -g.N, g.T[:, ::-1]
    return g


def hats(k, lod):
    """every head-dress of the house, by name"""
    H = {}
    H['turban'] = [turban(k, lod, .025, .080, 6, lift=.008), crown(k, 'band', [(.50, .012), (.70, .016), (.86, .022), (.95, .026), (1, .028)], lod=lod)]
    H['great'] = [turban(k, lod, .044, .145, 9, lift=.012), crown(k, 'band', [(.60, .010), ('h', .125, .62), ('h', .160, .50), ('h', .172, .34), ('h', .176, .02)], lod=lod)]
    # the Divan's: a stiff cap of felt a span high, a long muslin wound twice about its foot, the narrow gilt stripe of the office in front
    tall = [(-.02, .008), (.10, .011), (.25, .012), ('h', .045, 1.08), ('h', .080, 1.03), ('h', .112, .97), ('h', .136, .90), ('h', .147, .81), ('h', .152, .55), ('h', .153, .02)]
    H['tall'] = [crown(k, 'hat', tall, lod=lod), turban(k, lod, .013, .074, 5, slot='veil', lift=.004)]
    if lod < 2:
        H['tall'].append(crown(k, 'band', [('h', .040, 1.115), ('h', .080, 1.055), ('h', .112, .995), ('h', .136, .925), ('h', .148, .82), ('h', .154, .60)], lod=0, over=(-.085, .085)))
    H['cap'] = [crown(k, 'hat', [(.02, .006), (.10, .008), (.30, .008), (.50, .008), (.70, .008), (.84, .009), (.94, .010), (1, .011)], lod=lod, front=.028, back=-.02)]
    if lod < 2:
        H['cap'].append(crown(k, 'band', [(.004, .004), (.010, .0105), (.16, .012), (.30, .010)], lod=lod, front=.028, back=-.02))
    # fur below, cloth above
    H['fur'] = [crown(k, 'fur', [(-.10, .004), (-.06, .022), (.05, .033), (.20, .033), (.34, .024), (.40, .010)], lod=lod, front=.010, back=-.035, ripple=lambda a, u: .003 * np.sin(a * 13 + u * 40)),
                crown(k, 'hat', [(.30, .010), (.52, .015), (.70, .020), (.84, .025), (.94, .029), (1, .031)], lod=lod, front=.010, back=-.035, ripple=lambda a, u: .0030 * np.cos(a * 6) * (1 - u))]
    # felt that has been rained on: a low round crown, a soft brim
    H['brim'] = [crown(k, 'hat', [(.10, .008), (.30, .012), (.52, .014), (.72, .015), (.88, .016), (.96, .015), (1, .013)], lod=lod, front=.030, back=-.012, ripple=lambda a, u: .003 * np.cos(a * 2 + 1) * u), _brim(k, lod)]
    if lod < 2:
        H['brim'].append(crown(k, 'band', [(.14, .013), (.26, .014)], lod=lod, front=.030, back=-.012))
    H['kerchief'] = [crown(k, 'hat', [(-.04, .003), (.02, .007), (.25, .009), (.50, .009), (.70, .009), (.86, .010), (.95, .011), (1, .012)], lod=lod, front=.022, back=-.085,
                           ripple=lambda a, u: .0025 * np.sin(a * 9 + u * 7) * (1 - u)), _knot(k, lod)]
    H['helmet'] = _helmet(k, lod)
    H['veil'] = veil(k, lod)
    H['long'] = veil(k, lod, low=.34, wide=.060)
    return {n: [g for g in v if g is not None] for n, v in H.items()}


def _toward(k, g, c=None):
    """a hat looks away from the head"""
    if ((g.P - np.array([0, k.brow, k.zc] if c is None else c)) * g.N).sum() < 0:
        g.N, g.T = -g.N, g.T[:, ::-1]
    return g


def _brim(k, lod, out=.058):
    n = (44, 24, 9)[lod]
    a = np.linspace(0, TAU, n + 1)
    y = rim(k, a, .030, -.012) + .012
    r = k.r(a, y)
    # it droops, most of all behind and not evenly, and is turned up in front: one wants to see where one plants
    c = np.cos(a)
    sag = .014 - .026 * np.clip(c, 0, 1) ** 2 + .012 * np.clip(-c, 0, 1) + .005 * np.sin(a * 3 + 1.2) + .003 * np.cos(a * 5)
    P = np.array([np.stack([np.sin(a) * (r + d), y + h - sag * q, k.zc + np.cos(a) * (r + d)], 1) for d, h, q in
                  ((.006, .014, 0), (.014, .002, 0), (out * .55, -.002, .45), (out, -.004, 1), (out + .003, -.007, 1), (out, -.010, 1), (out * .55, -.009, .45), (.008, -.008, 0))])
    g = sheet('hat', P, np.stack([P[..., 0], P[..., 2]], -1), headed(8 * (n + 1)), True)
    m = g.N.reshape(8, n + 1, 3)
    if m[2, :, 1].mean() < 0:
        g.N, g.T = -g.N, g.T[:, ::-1]
    return g


def _knot(k, lod):
    """the kerchief's tail behind"""
    if lod == 2:
        return None
    x = np.linspace(-1, 1, 5)
    v = np.linspace(0, 1, 6)
    y0 = k.brow - .060
    z0 = k.zc - float(k.r(np.array([math.pi]), np.array([y0]))[0])
    P = np.array([[[u * (.030 + .045 * t), y0 + .012 - .115 * t, z0 - .012 - .020 * math.sin(t * 2.6) + .008 * math.cos(u * 5 + t * 3)] for u in x] for t in v])
    D = headed(30)
    g = sheet('hat', P, np.stack([P[..., 0], P[..., 1]], -1), D, False)
    if (g.N[:, 2]).sum() > 0:
        g.N, g.T = -g.N, g.T[:, ::-1]
    return g


def _helmet(k, lod):
    """a guard's: a plain steel bowl with a low point, a band with a nose-piece, and mail hanging from ear to ear"""
    o = [crown(k, 'metal', [(0, .011), (.25, .013), (.50, .013), (.70, .014), (.85, .017), (.94, .022), (.985, .030), (1, .036)], lod=lod, front=.016, back=-.02)]
    if lod < 2:
        o.append(crown(k, 'band', [(-.03, .013), (.0, .016), (.15, .016), (.19, .013)], lod=lod, front=.016, back=-.02))
    n, m = (30, 16, 7)[lod], (9, 5, 3)[lod]
    a = np.linspace(math.radians(62), TAU - math.radians(62), n + 1)
    y0 = rim(k, a, .014, -.02) + .004
    b = k.b
    P = []
    for v in np.linspace(0, 1, m):
        y = y0 * (1 - v) + (b.j('Neck')[1] - .012 + .010 * np.cos(a * 2)) * v
        r = np.maximum(k.r(a, np.maximum(y, k.y0)), .088) + .012 + .042 * v ** 1.5 + .003 * np.sin(a * 11) * v
        P.append(np.stack([np.sin(a) * r, y, k.zc * (1 - v * .6) + np.cos(a) * r], 1))
    P = np.array(P)
    D = headed(m * (n + 1)).reshape(m, n + 1, -1)
    v = np.linspace(0, 1, m)[:, None]
    D[..., JX['Head']], D[..., JX['Spine2']] = 1 - .65 * v, .65 * v
    return o + [_toward(k, sheet('mail', P, np.stack([np.broadcast_to(a[None] * .13, P.shape[:2]), P[..., 1]], -1), D.reshape(-1, len(JOINTS)), False))]


def veil(k, lod, low=.0, wide=.020, slot='veil'):
    """a long cloth over the head, open at the face, down over the shoulders; `low`: metres below the breast"""
    b, t = k.b, k.b.tailor
    n, m = (40, 22, 10)[lod], (22, 11, 6)[lod]
    neck, chest = t.neck, t.chest - low
    top = crown(k, slot, [(0, .012), (.16, .014), (.34, .015), (.52, .015), (.68, .015), (.80, .015), (.90, .016), (.97, .017), (1, .018)], lod=lod, front=.036, back=-.030)
    s = np.linspace(-1, 1, n + 1)
    P = []
    y0 = float(rim(k, math.pi / 2, .036, -.030))
    face = lambda y: np.interp(y, [chest, neck - .05, neck + .05, k.brow - .11, k.brow - .05, y0 + .03], np.radians([22, 30, 46, 74, 78, 58]))
    for i, v in enumerate(np.linspace(0, 1, m)):
        f = float(face(y0 + (chest - y0) * v))
        a = math.pi + s * (math.pi - f)
        yr = rim(k, a, .036, -.030)
        y = yr + (chest - yr) * v + (.016 * np.sin(s * 9) if i == m - 1 else 0)
        on = k.r(a, np.maximum(y, k.y0)) + .012
        # away from the nape and the jaw in one line, then over the shoulders
        hang = np.interp(y, [neck - .01, neck + .05, neck + .12, k.brow - .05], [.0, .118, .112, .0])
        body = np.where(y < neck + .06, t.h.r(a, np.minimum(y, neck + .02), t.hung) + .032 + wide, 0)
        r = np.maximum(np.where(y > neck + .05, on, 0), np.maximum(hang, body))
        r = r + waves(17, (7, 11))(a) * np.interp(y, [chest, neck, k.brow - .03, k.brow], [.017, .011, .003, 0])
        z = np.interp(y, [neck, k.brow - .04], [float(t.h.z(neck)), k.zc])
        P.append(np.stack([np.sin(a) * r, y, z + np.cos(a) * r], 1))
    P = np.array(P)
    P[1:-1] = P[1:-1] * .5 + (P[:-2] + P[2:]) * .25
    Q = P.reshape(-1, 3)
    w = sm(neck + .10, neck - .01, Q[:, 1])[:, None]
    D = headed(len(Q)) * (1 - w) + b.near(np.stack([Q[:, 0] * .8, np.minimum(Q[:, 1], neck - .01), Q[:, 2] * .8], 1)) * w
    g = _toward(k, sheet(slot, P, np.stack([np.broadcast_to(s[None] * .45, P.shape[:2]), P[..., 1]], -1), D, False), (0, neck + .1, 0))
    if low > .15:
        t.cage.bind(g)
    return [top, g]


# --------------------------------------------------------------------------------------------------- the pieces and the costumes
def wardrobe(t, some=None):
    """every garment (or `some` of them), by name, cut for one body at one distance"""
    f = t.b.name == 'base_f' and t.fat is None
    M = {
        'robe': lambda: robe(t), 'plain': lambda: robe(t, trim=None, wide=.060), 'coated': lambda: robe(t, arms=.45), 'vested': lambda: robe(t, trim=None, wide=.060, add=-.003, arms=.05),
        'coat': lambda: coat(t), 'vest': lambda: vest(t), 'chuba': lambda: chuba(t), 'shirt': lambda: shirt(t),
        'shift': lambda: shirt(t, collar=False), 'bodice': lambda: shirt(t, cuff=0), 'tunic': lambda: chuba(t, blouse=0, add=-.004),
        'sash': lambda: sash(t), 'short': lambda: sash(t, end=.22), 'girdle': lambda: sash(t, end=0, high=.06), 'high': lambda: sash(t, end=.20, add=.016), 'middle': lambda: sash(t, end=.30, at=.0, half=.95),
        'shawl': lambda: shawl(t), 'towel': lambda: towel(t), 'armour': lambda: armour(t), 'boots': lambda: boots(t), 'slippers': lambda: boots(t, high=.10),
    }
    if f:
        M.update(gown=lambda: gown(t), maid=lambda: chuba(t, hem=.15, legs=False, blouse=.8), apron=lambda: apron(t, hem=.20, bib=False, edge='edge', much=1.55))
        M['work'] = lambda: chuba(t, hem=.15, cuff=.62, legs=False, blouse=.6)
    else:
        M.update(work=lambda: work(t), apron=lambda: apron(t, hem=.27, bib=False, half=1.35))
    # what is under a coat, a sleeveless coat, a coat of plates
    pairs = (('middle', 'coat', .005), ('middle', 'vest', .005), ('coated', 'coat', .011), ('vested', 'vest', .009), ('coated', 'middle', .004), ('vested', 'middle', .004), ('tunic', 'armour', .008))
    want = set(M) if some is None else set(some) & set(M)
    for _ in range(3):
        want |= {high for low, high, by in pairs if low in want}
    W = {k: M[k]() for k in M if k in want}
    for low, high, by in pairs:
        if low in want:
            tuck(t, W[low], W[high], by)
    for k in ('robe', 'plain', 'coated', 'vested') + (('gown', 'maid', 'work') if f else ()):
        if k in want:
            W[k] = W[k] + hose(t)
    return W if some is None else {k: v for k, v in W.items() if k in some}


COSTUMES = {
    'robe': ('robe', 'shirt', 'sash', 'boots'),
    'coat': ('coated', 'shirt', 'middle', 'coat', 'boots'),
    'vest': ('vested', 'shirt', 'middle', 'vest', 'boots'),
    'chuba': ('chuba', 'shirt', 'short', 'boots'),
    'work': ('work', 'bodice', 'apron', 'boots'),
    'monk': ('plain', 'shift', 'shawl', 'girdle', 'boots'),
    'bath': ('towel', 'slippers'),
    'guard': ('tunic', 'shirt', 'armour', 'high', 'boots'),
    'sultan': ('coated', 'shirt', 'middle', 'coat', 'boots'),
    'gown': ('gown', 'shift', 'boots'),
    'maid': ('maid', 'shirt', 'apron', 'girdle', 'boots'),
}
BARE = ('work', 'bath')                                                         # whose sleeves are up
ONLY = {'gown': 'female', 'maid': 'female', 'sultan': 'sultan'}


# ------------------------------------------------------------------------------------------------------------ the movements
# the name here: (the clip, rows a second, how the skirt hangs, more). more: (from, to) seconds of a long clip; 'once' for one that does not go
# round; whose: only the man's or the woman's
STAND, WALK, CHAIR, FLOOR, LAP, BEND = {}, dict(wind=1.2), dict(hold=0), dict(hold=0, low=True), dict(lap=True), dict(hold=.004)
MOVES = {
    'stand': ('idle', 10, STAND, 'hang'), 'wait': ('idle', 10, STAND, 'clasp'), 'behind': ('idle', 10, STAND, 'behind'), 'stroll': ('walk_formal', 20, WALK, 'clasp'),
    'pace': ('walk_formal', 20, WALK, 'behind'), 'folded': ('ual_arms_folded', 10, STAND), 'talk': ('ual_talk', 10, STAND), 'tell': ('talk_open', 10, STAND),
    'agree': ('agree', 10, STAND, (0, 5.5)), 'orate': ('orate', 10, STAND, (0, 6.0)), 'spear': ('guard_spear_rest', 8, STAND), 'lamp': ('ual_lantern', 10, STAND),
    'walk': ('walk_formal', 20, WALK), 'tray': ('ual_carry', 20, WALK), 'sack': ('walk_sack', 20, WALK), 'basket': ('walk_head_basket', 20, WALK),
    'litter': ('walk_yoke', 20, WALK, 'pole'), 'yoke': ('guard_spear_rest', 8, STAND, 'hang', 'pole'), 'litter2': ('walk_yoke', 20, WALK, 'pole', 'left'), 'yoke2': ('guard_spear_rest', 8, STAND, 'hang', 'pole', 'left'),
    'kneel': ('kneel_pray', 8, FLOOR, 'hang', 'pole', .75), 'kneel2': ('kneel_pray', 8, FLOOR, 'hang', 'pole', .75, 'left'), 'kora': ('monk_kora_walk_wheel', 20, WALK),
    'bow': ('bow_court', 12, BEND, 'once'), 'greet': ('bow_formal', 12, BEND, 'once'), 'give': ('envoy_bow_scroll', 10, BEND, 'once'),
    'pray': ('kneel_pray', 10, FLOOR), 'prostrate': ('pilgrim_prostrate', 12, BEND),
    'sit': ('sit', 10, CHAIR, (0, 5.5)), 'sit2': ('sit_f', 10, CHAIR, (0, 5.5)), 'sittalk': ('sit', 10, CHAIR, (0, 5.5), 'tells'), 'sitdrink': ('sit_drink', 10, CHAIR),
    'read': ('read', 8, CHAIR), 'write': ('sit', 12, CHAIR, (0, 5.5), 'does:desk'), 'count': ('sit', 12, CHAIR, (0, 5.5), 'does:coins'), 'clap': ('clap_sit', 15, CHAIR), 'weave': ('weave', 15, CHAIR),
    'cross': ('sit_crosslegged', 8, LAP), 'chant': ('monk_chant_seated', 8, LAP), 'sleep': ('sleep', 8, None),
    'sweep': ('sweep', 20, STAND), 'stir': ('cook_stir', 15, STAND), 'knead': ('knead_tandoor_slap', 15, STAND), 'mend': ('ual_repair', 12, BEND, (.75, 4.05)),
    'tend': ('idle', 12, STAND, 'hang', 'does:table'), 'scour': ('kneel_pray', 15, FLOOR, 'does:floor'), 'patch': ('ual_repair', 12, BEND, (.75, 4.05)), 'sew': ('sit', 12, CHAIR, (0, 5.5), 'does:needle'),
    'jot': ('idle', 12, STAND, 'hang', 'does:board'), 'tally': ('idle', 12, STAND, 'hang', 'does:cord'), 'con': ('idle', 8, STAND, 'as:read'),      # (write, count and read, on one's feet)
    'plant': ('ual_plant', 12, BEND), 'water': ('ual_water', 10, STAND), 'beat': ('beat_rug', 20, STAND), 'strike': ('ual_sword_combo', 20, STAND), 'crank': ('crank_windlass', 15, STAND),
    'paint': ('plaster_paint_frieze', 10, STAND), 'sight': ('hold_astrolabe_sight', 10, STAND), 'peer': ('peer_eyepiece', 10, STAND),
    'draw': ('well_draw_water', 12, BEND), 'eat': ('ual_consume', 12, STAND),
    'doze': ('sit', 10, CHAIR, (0, 5.5), 'doze'), 'nod': ('sit_crosslegged', 8, LAP, 'doze'), 'hark': ('sit', 10, CHAIR, (0, 2.2), 'hark'),
    'hop': ('ual_jump', 15, STAND, 'jump'), 'cheer': ('cheer', 12, STAND), 'wave': ('wave', 12, STAND),
    'push': ('walk_formal', 20, WALK, 'rail'), 'round': ('cham_precession', 18, STAND), 'whirl': ('cham_eruption_whirl', 18, STAND), 'reel': ('dance_joyful', 18, STAND), 'dance': ('dance', 18, STAND), 'vow': ('cham_vow_bow', 15, STAND),
    'applaud': ('applaud_stand', 15, STAND), 'horn': ('sit_crosslegged', 8, LAP, 'horn'),
    'bear': ('idle', 10, STAND, 'as:ual_carry:still'), 'sup': ('sit_crosslegged', 10, LAP, 'as:sit_drink'), 'gab': ('sit_crosslegged', 10, LAP, 'tells'), 'squat': ('sit', 10, CHAIR, (0, 5.5), 'squat'), 'squattalk': ('sit', 10, CHAIR, (0, 5.5), 'squat', 'tells'), 'clapon': ('sit_crosslegged', 15, LAP, 'as:clap_sit'),
    'rub': ('weave', 15, CHAIR), 'scribe': ('sit_crosslegged', 12, LAP, 'as:write'), 'study': ('sit_crosslegged', 8, LAP, 'as:read'),
}

# how the hands are while one does it (HOLDS); where nothing is said they are at rest
HOLDING = {'wait': 'clasp', 'stroll': 'clasp', 'spear': 'right', 'lamp': 'right', 'stir': 'right', 'write': 'right', 'sitdrink': 'right', 'water': 'right', 'sight': 'right', 'paint': 'right', 'kora': 'right',
           'basket': 'right', 'plant': 'right', 'eat': 'right', 'peer': 'right', 'beat': 'right', 'strike': 'right', 'sweep': 'both', 'crank': 'both', 'draw': 'both', 'litter': 'right', 'yoke': 'right', 'litter2': 'clasp', 'yoke2': 'clasp', 'kneel': 'right', 'kneel2': 'clasp', 'sack': 'both', 'mend': 'both', 'give': 'both',
           'pray': 'flat', 'prostrate': 'flat', 'clap': 'flat', 'clapon': 'flat', 'applaud': 'flat', 'sup': 'right', 'scribe': 'right', 'rub': 'both', 'push': 'right', 'count': 'right', 'tend': 'right', 'scour': 'right', 'patch': 'both', 'jot': 'right', 'tally': 'both', 'sew': 'both'}


WALKS = ('walk_formal', 'ual_carry', 'walk_sack', 'walk_head_basket', 'walk_yoke')


def movement(c, name):
    """a clip of the project's by its key, on this skeleton: (times, ...) as make_pieces has it"""
    if not hasattr(c, 'got'):
        c.got = {}
    if name not in c.got:
        for src, cl, nm, *_ in [x + (True,) for x in mp.CLIPS + mp.idle_clips()] + mp.action_clips():
            if nm == name:
                c.got[name] = mp.elbow_limit(c, mp.retarget(src, cl, c))
                return c.got[name]
        d = [q for q in json.load(open(os.path.join(CM, 'data', 'clips.json'), encoding='utf-8'))['clips'] if q['key'] == name][0]['derive']
        import trade_clips
        base = movement(c, d['from'])
        c.got[name] = trade_clips.make(c, d['trade'], base) if 'trade' in d else mp.hands_clip(c, base, d['hands'])
    return c.got[name]


def matrices(c, cl, f):
    r = mp._Rig(c, cl, f)
    Rw, P = r.fk(list(r.loc0))
    A, T = np.zeros((len(JOINTS), 3, 3)), np.zeros((len(JOINTS), 3))
    for n, i in c.J.items():
        if n in JX:
            A[JX[n]] = Rw[i] @ c.jrot[i].T
            T[JX[n]] = P[i] - A[JX[n]] @ c.jpos[i]
    return A, T


def frames(c, cl, loop=True, cut=None):
    """a clip's skin matrices at FPS, on the spot; how far it went (metres a round)"""
    t = np.asarray(cl[0], float)
    a, b = (t[0], t[-1]) if cut is None else (t[0] + cut[0], min(t[-1], t[0] + cut[1]))
    n = max(2, int(round((b - a) * FPS)) + 1)
    M = [matrices(c, cl, int(np.argmin(np.abs(t - q)))) for q in np.linspace(a, b, n)]
    A, T = np.array([m[0] for m in M]), np.array([m[1] for m in M])
    hip = lambda i: T[i][0] + A[i][0] @ c.jpos[c.J['Hips']]
    d = (hip(-1) - hip(0)) * [1, 0, 1]
    if loop:
        T = T - d[None, None] * (np.arange(n) / (n - 1))[:, None, None]
    return A, T, float(np.linalg.norm(d))


def stride(c, A, T):
    """how far a walk on the spot would have got in one round: what the foot that stands slides back under the body"""
    ends = {S: [np.array([A[i][JX[S + 'Foot']] @ c.jpos[c.J[S + q]] + T[i][JX[S + 'Foot']] for i in range(len(A))]) for q in ('Foot', 'ToeBase')] for S in ('Left', 'Right')}
    low = {S: np.minimum(ends[S][0][:, 1] - c.jpos[c.J[S + 'Foot']][1], ends[S][1][:, 1] - c.jpos[c.J[S + 'ToeBase']][1]) for S in ends}
    went = 0.0
    for i in range(len(A) - 1):
        S = min(ends, key=lambda q: low[q][i] + low[q][i + 1])
        e = min((0, 1), key=lambda k: ends[S][k][i, 1] - c.jpos[c.J[S + ('Foot', 'ToeBase')[k]]][1])
        went += ends[S][e][i, 2] - ends[S][e][i + 1, 2]
    return went


def closed(A, T):
    """the end of a round led over into its beginning"""
    n = len(A)
    w = sm(.72, 1.0, np.arange(n) / (n - 1))[:, None, None, None]
    B = A * (1 - w) + A[:1] * w
    U, _, V = np.linalg.svd(B)
    return U @ V, T * (1 - w[..., 0]) + T[:1] * w[..., 0]


def turn3(ax, a):
    """rotations about one axis by many angles"""
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    s, c = np.sin(a)[:, None, None], (1 - np.cos(a))[:, None, None]
    return np.eye(3) + s * K + c * (K @ K)


def lent(t, A, T, name, still=None):
    """the head and the arms of another clip on this one's chest: who sits on the floor drinks, talks and claps as others do on a chair; who stands and waits holds a tray as
    others carry it. As many rows as the other has (still: its first one all the time)"""
    B, U, _ = frames(t.c, movement(t.c, name), True, None)
    B, U = closed(B, U)
    if still:
        B, U = np.repeat(B[:1], len(A), 0), np.repeat(U[:1], len(A), 0)
    n, m = len(B), len(A) - 1
    i = np.round(np.linspace(0, m * max(1, round((n - 1) / m)), n)).astype(int) % m      # (whole rounds of this one to a round of the other)
    A, T = A[i].copy(), T[i].copy()
    c = JX['Spine2']
    J = [k for k, q in enumerate(JOINTS) if q.endswith(('Shoulder', 'Arm', 'ForeArm', 'Hand')) or q in ('Neck', 'Head') and not still]
    inv = np.swapaxes(B[:, c], 1, 2)
    for j in J:
        T[:, j] = np.einsum('kab,kb->ka', A[:, c] @ inv, U[:, j] - U[:, c]) + T[:, c]
        A[:, j] = A[:, c] @ inv @ B[:, j]
    return A, T


LIPS = np.array([0, .042, .098])      # from the joint the head turns on to the lips


def arms(t, A, T, how):
    """the arms of a movement laid as people of a house carry them: 'hang' at the sides, 'clasp' one hand over the other before the girdle, 'behind' the back,
    'horn' both of them under the end of a pipe that is at the lips, 'rail' the right one on a bar that goes along beside one a little above the hip, and one leans on it (the other as the clip has it).
    Elbow and wrist are found from where the hand is to be, in every row; the trunk keeps what the clip has"""
    b, A, T = t.b, A.copy(), T.copy()
    out = lambda a, y: float(t.h.r(np.array([a]), np.array([y]), t.hung)[0] + t.ease(np.array([y]))[0] + t.flare(np.array([y]))[0])
    mid = lambda y: float(t.h.z(np.array([y]))[0])
    if how == 'rail':      # (the weight goes into it: forward from the waist, and the head up again)
        for joint, down, kids in (('Spine', .17, None), ('Neck', -.13, ('Neck', 'Head'))):
            p = A[:, JX[joint]] @ b.j(joint) + T[:, JX[joint]]
            R = turn3([1, 0, 0], np.array([down]))[0]
            for i, q in enumerate(JOINTS):
                if q in kids if kids else q.startswith(('Spine', 'Neck', 'Head')) or q.endswith(('Shoulder', 'Arm', 'ForeArm', 'Hand')):
                    A[:, i] = R @ A[:, i]
                    T[:, i] = (T[:, i] - p) @ R.T + p
    for S, m in (('Left', 1.0), ('Right', -1.0)):
        if how == 'rail' and m > 0:
            continue
        sh, el, wr = b.j(S + 'Arm'), b.j(S + 'ForeArm'), b.j(S + 'Hand')
        l1, l2 = np.linalg.norm(el - sh), np.linalg.norm(wr - el)
        if how == 'rail':
            on, y = 'Hips', 1.125
            w, z, x, pole = [m * .335, y, .215], [m * .70, -.34, .62], [m * .10, -.92, -.38], [m * .60, -.55, -.60]
        elif how == 'hang':
            on, L = 'Spine', (l1 + l2) * .975
            y = sh[1] - L * .97
            for _ in range(4):
                x = out(math.pi / 2, y) + .034
                y = sh[1] - math.sqrt(max(L * L - (x - abs(sh[0])) ** 2, .04))
            w, z, x, pole = [m * x, y, mid(y) + .045], [-m * .10, -1, .16], [-m, -.10, -.30], [m * .35, 0, -1]
        elif how == 'clasp':
            on = 'Spine1'
            y = t.belt + .075
            f = mid(y) + out(0, y)
            w, z, x, pole = [m * .088, y + (.010 if m < 0 else 0), f + (.040 if m < 0 else .012)], [-m, -.10, .10 if m < 0 else .02], [0, -.12, -1], [m * .85, -.50, -.30]
        elif how == 'horn':
            on = 'Head'
            q = b.j('Head') + LIPS
            w, z, x, pole = [m * .052, q[1] - .050, q[2] + (.115 if m < 0 else .205)], [-m, .45, .20], [-m * .25, 1, 0], [m * .75, -.85, -.10]
        else:
            on = 'Spine1'
            y = t.belt - .015
            f = mid(y) - out(math.pi, y)
            w, z, x, pole = [m * .070, y + (.012 if m < 0 else 0), f - (.052 if m < 0 else .020)], [-m, -.16, 0], [0, 0, -1], [m * .90, .1, -.55]
        w, z, x, pole = np.array(w), unit(np.array(z, float)), np.array(x, float), unit(np.array(pole, float))
        x = unit(x - z * (x @ z))
        J, a, e, h = JX[on], JX[S + 'Arm'], JX[S + 'ForeArm'], JX[S + 'Hand']
        s0 = A[:, a] @ sh + T[:, a]
        d = A[:, J] @ w + T[:, J] - s0
        l = np.linalg.norm(d, axis=1, keepdims=True)
        u = d / l
        l = np.clip(l, abs(l1 - l2) + .01, (l1 + l2) * .992)
        q = (l1 ** 2 - l2 ** 2 + l * l) / (2 * l)
        p = A[:, J] @ pole
        p = unit(p - u * (p * u).sum(1, keepdims=True))
        E = s0 + u * q + p * np.sqrt(np.maximum(l1 ** 2 - q * q, 0))
        W = s0 + u * l
        frame = lambda v, n: np.stack([v, n, np.cross(v, n)], -1)
        n0 = unit(np.cross(el - sh, wr - el))
        n1 = unit(np.cross(E - s0, W - E))
        g0, g1 = unit(el - sh), unit(wr - el)
        R1 = frame(unit(E - s0), n1) @ frame(g0, n0).T
        R2 = frame(unit(W - E), n1) @ frame(g1, n0).T
        Wb, H = hand_frame(b.c, S)
        y_ = np.cross(z, x) * np.sign(np.linalg.det(H))
        R3 = A[:, J] @ np.stack([x, y_, z], 1) @ H.T
        # half of what the hand is turned about the forearm the forearm takes with it
        k = quats(np.swapaxes(R2, 1, 2) @ R3)
        tw = 2 * np.arctan2(k[:, :3] @ g1, k[:, 3])
        R2 = R2 @ turn3(g1, .55 * ((tw + math.pi) % TAU - math.pi))
        A[:, a], T[:, a] = R1, s0 - R1 @ sh
        A[:, e], T[:, e] = R2, E - R2 @ el
        A[:, h], T[:, h] = R3, W - R3 @ wr
    return A, T


POLE = (-.135, .112, .31)      # where the pole's middle lies from him who has it on his right shoulder: so far beside his own middle, so much over the shoulder's joint, and his hand on it so far before that


def pole(t, A, T, walks, y=None):
    """the right shoulder under a pole that runs level fore and aft, and the hand on top of it: hand and elbow as the clip of the porter with his yoke has them, but laid on a
    pole that is there. -> and how high the pole's middle is in every row (cd_people.gd: the chair goes up and down with it)"""
    b, A, T = t.b, A.copy(), T.copy()
    S = 'Right'
    sh, el, wr = b.j(S + 'Arm'), b.j(S + 'ForeArm'), b.j(S + 'Hand')
    c, a, e, h, J = JX[S + 'Shoulder'], JX[S + 'Arm'], JX[S + 'ForeArm'], JX[S + 'Hand'], JX['Spine2']
    A1, T1, _ = frames(b.c, movement(b.c, 'walk_yoke'))
    at = lambda j, p: A1[:, j] @ p + T1[:, j]
    s1, e1, w1 = at(a, sh), at(e, el), at(h, wr)
    u1 = unit(w1 - s1)
    out = unit((e1 - s1 - u1 * ((e1 - s1) * u1).sum(1, keepdims=True)).mean(0))      # (which way the elbow points)
    Wb, H = hand_frame(b.c, S)
    m = np.linalg.svd(A1[:, h].mean(0))
    R3 = m[0] @ m[2]
    shaft = R3 @ mp.grip_frame(b.c, S)[:3, 1]
    goal = np.array([0, 0, np.sign(shaft[2])])
    x, k = np.cross(shaft, goal), shaft @ goal
    K = np.array([[0, -x[2], x[1]], [x[2], 0, -x[0]], [-x[1], x[0], 0]])
    R3 = (np.eye(3) + K + K @ K / (1 + k)) @ R3
    if not walks:      # (the collar bone as it is under the load)
        R = A[:, J] @ A1[0][J].T
        A[:, c] = R @ A1[0][c]
        T[:, c] = np.einsum('nij,j->ni', R, T1[0][c] - T1[0][J]) + T[:, J]
        s0 = A[:, c] @ sh + T[:, c]
    else:
        s0 = A[:, a] @ sh + T[:, a]
    y = s0[:, 1] + POLE[1] if y is None else np.full(len(A), y)
    P = np.stack([np.full(len(A), POLE[0]), y, np.full(len(A), POLE[2])], 1)
    W = P - R3 @ (Wb - wr + H @ CAVITY)
    l1, l2 = np.linalg.norm(el - sh), np.linalg.norm(wr - el)
    d = W - s0
    l = np.linalg.norm(d, axis=1, keepdims=True)
    u = d / l
    l = np.clip(l, abs(l1 - l2) + .01, (l1 + l2) * .992)
    q = (l1 ** 2 - l2 ** 2 + l * l) / (2 * l)
    p = unit(out - u * (u @ out)[:, None])
    E = s0 + u * q + p * np.sqrt(np.maximum(l1 ** 2 - q * q, 0))
    W = s0 + u * l
    frame = lambda v, n: np.stack([v, n, np.cross(v, n)], -1)
    n0, n1 = unit(np.cross(el - sh, wr - el)), unit(np.cross(E - s0, W - E))
    g0, g1 = unit(el - sh), unit(wr - el)
    R1 = frame(unit(E - s0), n1) @ frame(g0, n0).T
    R2 = frame(unit(W - E), n1) @ frame(g1, n0).T
    R3 = np.repeat(R3[None], len(A), 0)
    k = quats(np.swapaxes(R2, 1, 2) @ R3)
    tw = 2 * np.arctan2(k[:, :3] @ g1, k[:, 3])
    R2 = R2 @ turn3(g1, .55 * ((tw + math.pi) % TAU - math.pi))
    A[:, a], T[:, a] = R1, s0 - R1 @ sh
    A[:, e], T[:, e] = R2, E - R2 @ el
    A[:, h], T[:, h] = R3, W - R3 @ wr
    return A, T, y


LOWEST = .345      # ... on a bench a hand high (the Vizier's last but one): one's knees are beside one's ears
SEAT = .56      # how high the hip joint of whoever sits is over the floor: a bench of .45 and what lies between


def seated(t, A, T, high=SEAT):
    """whoever sits, on a seat as high as the house has them: the clips were made for chairs of any height. The feet stay where they stand, hip and knee
    go down and up for it, and everything over the hip goes along"""
    b, A, T = t.b, A.copy(), T.copy()
    A0, T0 = A.copy(), T.copy()
    at = lambda n, A, T: A[:, JX[n]] @ b.j(n) + T[:, JX[n]]
    by = high - at('Hips', A, T)[:, 1].mean()
    feet = [JX[S + q] for S in ('Left', 'Right') for q in ('Foot', 'ToeBase')]
    T[:, [i for i in range(len(JOINTS)) if i not in feet], 1] += by

    def least(u, v):      # the least turn that takes u to v
        x, c = np.cross(u, v), (u * v).sum(1)
        K = np.zeros((len(u), 3, 3))
        K[:, 0, 1], K[:, 0, 2], K[:, 1, 0], K[:, 1, 2], K[:, 2, 0], K[:, 2, 1] = -x[:, 2], x[:, 1], x[:, 2], -x[:, 0], -x[:, 1], x[:, 0]
        return np.eye(3) + K + K @ K / (1 + c)[:, None, None]

    for S in ('Left', 'Right'):
        up, kn, an = S + 'UpLeg', S + 'Leg', S + 'Foot'
        s0, k0, w = at(up, A0, T0), at(kn, A0, T0), at(an, A0, T0)
        s1 = at(up, A, T)
        l1, l2 = np.linalg.norm(b.j(kn) - b.j(up)), np.linalg.norm(b.j(an) - b.j(kn))
        d = w - s1
        l = np.linalg.norm(d, axis=1, keepdims=True)
        u = d / l
        l = np.clip(l, abs(l1 - l2) + .01, (l1 + l2) * .995)
        q = (l1 ** 2 - l2 ** 2 + l * l) / (2 * l)
        p = k0 - (s0 + w) / 2
        p = unit(p - u * (p * u).sum(1, keepdims=True))
        k1 = s1 + u * q + p * np.sqrt(np.maximum(l1 ** 2 - q * q, 0))
        R1 = least(unit(k0 - s0), unit(k1 - s1)) @ A0[:, JX[up]]
        R2 = least(unit(w - k0), unit(w - k1)) @ A0[:, JX[kn]]
        A[:, JX[up]], T[:, JX[up]] = R1, s1 - R1 @ b.j(up)
        A[:, JX[kn]], T[:, JX[kn]] = R2, k1 - R2 @ b.j(kn)
    return A, T


def soles(t, A, T, S):
    """how high a foot is over the ground in every row: the lowest of heel, ball and toe"""
    f, e = t.b.j(S + 'Foot'), t.b.j(S + 'ToeBase')
    return np.min([(A[:, JX[S + q]] @ np.array(p) + T[:, JX[S + q]])[:, 1]
                   for q, p in (('Foot', [f[0], 0, f[2] - .045]), ('ToeBase', [e[0], 0, e[2]]), ('ToeBase', [e[0], 0, e[2] + .065]))], 0)


def level(t, A, T):
    """the feet flat on the ground while they stand on it. The skeletons the clips were made for had their feet the other way about: here everybody stood with the heels a hand's
    breadth in the air. Foot, then toes, are turned by one angle for the whole movement, so that where they rest longest they rest level"""
    A, T = A.copy(), T.copy()
    low = {S: soles(t, A, T, S) for S in ('Left', 'Right')}
    floor = np.minimum(low['Left'], low['Right'])
    for S in low:
        on = low[S] < floor + .02
        if on.sum() < 2:
            continue
        foot, toes = JX[S + 'Foot'], JX[S + 'ToeBase']
        for j, more, p in ((foot, (foot, toes), t.b.j(S + 'Foot')), (toes, (toes,), t.b.j(S + 'ToeBase'))):
            v = A[:, j, :, 2]
            a = -np.clip(np.percentile(np.arcsin(np.clip(v[:, 1], -1, 1))[on], 70), -.80, .35)
            x = unit(np.cross(unit(v * [1, 0, 1]), [0, 1, 0]))
            K = np.zeros((len(A), 3, 3))
            K[:, 0, 1], K[:, 0, 2], K[:, 1, 0], K[:, 1, 2], K[:, 2, 0], K[:, 2, 1] = -x[:, 2], x[:, 1], x[:, 2], -x[:, 0], -x[:, 1], x[:, 0]
            R = np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * (K @ K)
            at = A[:, j] @ p + T[:, j]
            for i in more:
                A[:, i], T[:, i] = R @ A[:, i], np.einsum('nij,nj->ni', R, T[:, i] - at) + at
    return A, T


def least_turn(u, v):
    """the least turn that takes the direction u to v, row by row"""
    x, c = np.cross(u, v), (u * v).sum(1)
    K = np.zeros((len(u), 3, 3))
    K[:, 0, 1], K[:, 0, 2], K[:, 1, 0], K[:, 1, 2], K[:, 2, 0], K[:, 2, 1] = -x[:, 2], x[:, 1], x[:, 2], -x[:, 0], -x[:, 1], x[:, 0]
    return np.eye(3) + K + K @ K / (1 + c)[:, None, None]


def rested(t, A, T, K, loop, over=.050):
    """hands in the lap: the clips know nothing of a robe, and with the men a hand hung between the thighs, a span deep in the cloth. Wherever a hand would be nearer to the net than
    `over`, it is lifted on to it, with the elbow going along; and it does not twitch (the most that is wanted within half a second, and softly)"""
    from scipy.ndimage import gaussian_filter1d, maximum_filter1d
    b, A, T = t.b, A.copy(), T.copy()
    u, v = np.meshgrid(np.arange(0, t.cage.K, .25), np.arange(0, t.cage.R - .99, .25))
    net = np.array([t.cage.at(t.cage.ghosts(k), u.ravel(), v.ravel())[0] for k in K])
    how = 'wrap' if loop else 'nearest'
    for S in ('Left', 'Right'):
        a, f, h = (JX[S + q] for q in ('Arm', 'ForeArm', 'Hand'))
        W, R = hand_frame(b.c, S)
        P = np.einsum('rab,pb->rpa', A[:, h], W + np.outer([.01, .06, .10, .15], R[:, 2])) + T[:, h][:, None]
        want = np.zeros(len(A))
        for i in range(len(A)):
            d = np.hypot(net[i][:, None, 0] - P[i][None, :, 0], net[i][:, None, 2] - P[i][None, :, 2])
            want[i] = max(0, (np.where(d < .05, net[i][:, None, 1], -9).max(0) + over - P[i][:, 1]).max())
        if want.max() < .004:
            continue
        want = gaussian_filter1d(maximum_filter1d(want, FPS // 2 | 1, mode=how), FPS / 8, mode=how)
        at = lambda j, n: np.einsum('rab,b->ra', A[:, j], b.j(S + n)) + T[:, j]
        s0, e0, w0 = at(a, 'Arm'), at(f, 'ForeArm'), at(h, 'Hand')
        l1, l2 = np.linalg.norm(b.j(S + 'ForeArm') - b.j(S + 'Arm')), np.linalg.norm(b.j(S + 'Hand') - b.j(S + 'ForeArm'))
        d = w0 + want[:, None] * np.array([0, 1.0, 0]) - s0
        l = np.linalg.norm(d, axis=1, keepdims=True)
        x = d / l
        l = np.clip(l, abs(l1 - l2) + .01, (l1 + l2) * .995)
        q = (l1 ** 2 - l2 ** 2 + l * l) / (2 * l)
        p = e0 - (s0 + w0) / 2
        p = unit(p - x * (p * x).sum(1, keepdims=True))
        e1, w1 = s0 + x * q + p * np.sqrt(np.maximum(l1 ** 2 - q * q, 0)), s0 + x * l
        R1, R2 = least_turn(unit(e0 - s0), unit(e1 - s0)) @ A[:, a], least_turn(unit(w0 - e0), unit(w1 - e1)) @ A[:, f]
        A[:, a], T[:, a] = R1, s0 - np.einsum('rab,b->ra', R1, b.j(S + 'Arm'))
        A[:, f], T[:, f] = R2, e1 - np.einsum('rab,b->ra', R2, b.j(S + 'ForeArm'))
        T[:, h] += w1 - w0
        print('      a %s hand laid on the lap: %.0f mm' % (S.lower(), want.max() * 1000), end='')
    return A, T


def knelt(t, A, T):
    """whoever is down on one knee: the shin of it lies on the ground, and the foot behind it lies on its instep with the sole up. (In the clips it was turned to the side and stood
    on the tip of the boot, like a hoof.) On the way down and up again the foot goes over from the one to the other"""
    A, T = A.copy(), T.copy()
    for S in ('Left', 'Right'):
        leg, foot, toes = JX[S + 'Leg'], JX[S + 'Foot'], JX[S + 'ToeBase']
        kn = A[:, leg] @ t.b.j(S + 'Leg') + T[:, leg]
        an = A[:, foot] @ t.b.j(S + 'Foot') + T[:, foot]
        d = an - kn
        l = np.linalg.norm(d, axis=1)
        w = (1 - sm(.38, .62, np.abs(d[:, 1]) / l)) * (1 - sm(.05, .17, kn[:, 1] - kn[:, 1].min()))      # how far down he is
        if kn[:, 1].min() > .2 or w.max() < .5:
            continue
        h = unit(d * [1, 0, 1])
        rise = d[:, 1] * (1 - w) + .014 * w
        to = h * np.sqrt(l * l - rise * rise)[:, None] + np.array([0, 1, 0]) * rise[:, None]
        A[:, leg] = least_turn(unit(d), unit(to)) @ A[:, leg]
        T[:, leg] = kn - np.einsum('rab,b->ra', A[:, leg], t.b.j(S + 'Leg'))
        at = kn + to
        for j, name, fall in ((foot, 'Foot', .37), (toes, 'ToeBase', .16)):
            F = h * math.sqrt(1 - fall * fall) - np.array([0, fall, 0])
            U = unit(np.array([0, -1.0, 0]) - F * (F @ np.array([0, -1.0, 0]))[:, None])
            R = np.stack([np.cross(U, F), U, F], 2)
            u, _, v = np.linalg.svd(A[:, j] * (1 - w)[:, None, None] + R * w[:, None, None])      # (between the two, and a turn again)
            R = u @ v
            R[np.linalg.det(R) < 0] *= -1
            A[:, j], T[:, j] = R, at - np.einsum('rab,b->ra', R, t.b.j(S + name))
            at = np.einsum('rab,b->ra', A[:, foot], t.b.j(S + 'ToeBase')) + T[:, foot]
    return A, T


def ground(t, A, T):
    """how high the lowest of a body is over the ground in every row: heel, ball and toe of either foot, a knee, a hand (the clips were made for legs of other lengths: whoever
    stood sank to the ankles)"""
    b = t.b
    lo = []
    for S in ('Left', 'Right'):
        lo.append(soles(t, A, T, S))
        k, h = b.j(S + 'Leg'), b.j(S + 'Hand')
        for q, p, r in (('Leg', k, .062), ('Hand', h, .035)):
            lo.append((A[:, JX[S + q]] @ p + T[:, JX[S + q]])[:, 1] - r)
    return np.min(lo, 0)


def mirrored(A, T):
    j = [JX[n.replace('Left', 'R_').replace('Right', 'Left').replace('R_', 'Right')] for n in JOINTS]
    M = np.array([-1.0, 1, 1])
    return A[:, j] * M[:, None] * M, T[:, j] * M


def necks(t, A, T, most=.70):
    """nobody's head goes further from the line of his chest than `most` (radians; it is softly held from two thirds of that on), and the neck takes half of the way. The clips were
    made on a body without a collar: a man who wrote had his chin on his breast bone, and behind him the end of his neck stood out of his shirt"""
    A, T = A.copy(), T.copy()
    c, n, h = JX['Spine2'], JX['Neck'], JX['Head']
    pn = np.einsum('rab,b->ra', A[:, c], t.b.j('Neck')) + T[:, c]
    R = np.einsum('rba,rbc->rac', A[:, c], A[:, h])                             # the head as the chest sees it
    ang = np.arccos(np.clip((np.trace(R, axis1=1, axis2=2) - 1) * .5, -1, 1))
    ax = np.stack([R[:, 2, 1] - R[:, 1, 2], R[:, 0, 2] - R[:, 2, 0], R[:, 1, 0] - R[:, 0, 1]], 1)
    ax /= np.maximum(np.linalg.norm(ax, axis=1), 1e-9)[:, None]
    a0 = most * .66
    lim = np.where(ang < a0, ang, a0 + (most - a0) * np.tanh((ang - a0) / (most - a0)))
    if ang.max() <= a0:
        return A, T
    print('      a neck held: %.2f -> %.2f' % (ang.max(), lim.max()), end='')
    for f in np.where(ang > a0)[0]:
        N, H = turn3(ax[f], np.array([lim[f] * .5, lim[f]]))
        A[f, n] = A[f, c] @ N
        T[f, n] = pn[f] - A[f, n] @ t.b.j('Neck')
        ph = A[f, n] @ t.b.j('Head') + T[f, n]
        A[f, h] = A[f, c] @ H
        T[f, h] = ph - A[f, h] @ t.b.j('Head')
    return A, T


def shoulders(t, A, T, upright_head=False):
    """relax shrugged UAL clavicles so robes keep a natural shoulder slope and clear neck, and pull back excessive forward head jut on standing/walking clips"""
    b, A, T = t.b, A.copy(), T.copy()
    c = JX['Spine2']
    for S in ('Left', 'Right'):
        sh_i, arm_i = JX[S + 'Shoulder'], JX[S + 'Arm']
        sh, arm = b.j(S + 'Shoulder'), b.j(S + 'Arm')
        v0 = arm - sh
        lim_y = v0[1] + 0.008
        kids = [JX[S + q] for q in ('Arm', 'ForeArm', 'Hand')]
        for f in range(len(A)):
            Rc = A[f, c]
            p_sh = A[f, sh_i] @ sh + T[f, sh_i]
            p_arm = A[f, arm_i] @ arm + T[f, arm_i]
            dv = p_arm - p_sh
            L = float(np.linalg.norm(dv))
            if L < 1e-4:
                continue
            vl = Rc.T @ dv
            if vl[1] <= lim_y:
                continue
            vg = vl.copy()
            vg[1] = lim_y + (vl[1] - lim_y) * 0.12
            vg = unit(vg) * L
            Rfix = least_turn(unit(dv)[None], (Rc @ unit(vg))[None])[0]
            A[f, sh_i] = Rfix @ A[f, sh_i]
            T[f, sh_i] = p_sh - A[f, sh_i] @ sh
            p_arm2 = A[f, sh_i] @ arm + T[f, sh_i]
            dp = p_arm2 - p_arm
            for j in kids:
                T[f, j] += dp
    if upright_head:
        ni, hi = JX['Neck'], JX['Head']
        nj, hj = b.j('Neck'), b.j('Head')
        dn0 = hj - nj
        for f in range(len(A)):
            Rc = A[f, c]
            pn = A[f, ni] @ nj + T[f, ni]
            ph = A[f, hi] @ hj + T[f, hi]
            dl = Rc.T @ (ph - pn)
            excess = dl[2] - (dn0[2] + 0.012)
            if excess <= 0.0:
                continue
            ang = -min(0.32, math.atan2(excess, max(float(dl[1]), 0.06)) * 0.72)
            Rfix = turn3(Rc @ np.array([1.0, 0.0, 0.0]), np.array([ang]))[0]
            for j in (ni, hi):
                A[f, j] = Rfix @ A[f, j]
                T[f, j] = Rfix @ (T[f, j] - pn) + pn
    return A, T


def dozing(t, A, T):
    """whoever has sat and waited too long: the head goes down on the chest, a little more with every breath, comes up with a start, and goes down again. Two rounds of the sitting to one nod"""
    A, T = np.concatenate([A, A[1:]]), np.concatenate([T, T[1:]])
    n = len(A)
    s = np.linspace(0, 1, n)
    sunk = np.where(s < .74, .30 + .70 * sm(.02, .72, s), np.where(s < .79, 1.0 - .82 * sm(.74, .79, s), .18 + .12 * sm(.80, 1.0, s)))
    breath = np.sin(s * TAU * 4)
    for joint, down, side in (('Neck', .34, .06), ('Head', .52, .13)):
        p = A[:, JX[joint]] @ t.b.j(joint) + T[:, JX[joint]]
        kids = [JX['Neck'], JX['Head']] if joint == 'Neck' else [JX['Head']]
        R = turn3([0, 0, 1], -side * sunk) @ turn3([1, 0, 0], down * sunk + .012 * breath)
        for i in kids:
            A[:, i] = R @ A[:, i]
            T[:, i] = np.einsum('rab,rb->ra', R, T[:, i] - p) + p
    return A, T


def harking(t, A, T):
    """whoever has an ear at a wall: the head laid over to it, to the left, and a little down, and the eyes at nothing. Now and then it comes a finger's breadth closer"""
    A, T = np.concatenate([A, A[1:], A[1:], A[1:]]), np.concatenate([T, T[1:], T[1:], T[1:]])
    s = np.linspace(0, 1, len(A))
    near = .82 + .18 * (sm(.22, .30, s) - sm(.70, .82, s)) + .015 * np.sin(s * TAU * 4)
    for joint, down, side, turn in (('Neck', .02, .19, .0), ('Head', .02, .21, -.08)):
        p = A[:, JX[joint]] @ t.b.j(joint) + T[:, JX[joint]]
        kids = [JX['Neck'], JX['Head']] if joint == 'Neck' else [JX['Head']]
        R = turn3([0, 0, 1], -side * near) @ turn3([1, 0, 0], down * near) @ turn3([0, 1, 0], turn * near)
        for i in kids:
            A[:, i] = R @ A[:, i]
            T[:, i] = np.einsum('rab,rb->ra', R, T[:, i] - p) + p
    return A, T


def telling(t, A, T):
    """whoever sits and tells something: the hands lie in the lap; one comes up to say it, twice, and opens, and goes back; then the other, lower, as if to set something down;
    and the head goes to the one beside him, to his own hands, and to the one on the other side. (The library's own seated talker holds both hands in the air for ten seconds and
    does not move them: a table of twelve looked as if they were carrying a beam.) A round of it takes about a dozen seconds"""
    from scipy.spatial.transform import Rotation as Ro
    b, m = t.b, len(A) - 1
    k = max(1, round(12.0 * FPS / m))
    A, T = np.concatenate([A] + [A[1:]] * (k - 1)), np.concatenate([T] + [T[1:]] * (k - 1))
    s = np.linspace(0, 1, len(A))
    up = lambda a, b_, c, d: sm(a, b_, s) - sm(c, d, s)
    # the trunk comes forward a little while he speaks, and the head turns
    lean = .055 * up(.05, .14, .40, .52) + .030 * up(.56, .64, .80, .90)
    yaw = -.42 * up(.03, .11, .30, .40) + .36 * up(.52, .60, .84, .95)
    nod = .050 * np.sin(s * TAU * 5) * (up(.08, .14, .38, .46) + .6 * up(.58, .64, .82, .92)) + .10 * up(.38, .45, .50, .56)
    for joint, R in (('Spine', turn3([1, 0, 0], lean)), ('Neck', turn3([0, 1, 0], yaw * .42) @ turn3([1, 0, 0], nod * .4 - lean * .5)), ('Head', turn3([0, 1, 0], yaw * .58) @ turn3([1, 0, 0], nod * .6))):
        q = A[:, JX[joint]] @ b.j(joint) + T[:, JX[joint]]
        for i, n in enumerate(JOINTS):
            if n == 'Head' if joint == 'Head' else n in ('Neck', 'Head') if joint == 'Neck' else n.startswith(('Spine', 'Neck', 'Head')) or n.endswith(('Shoulder', 'Arm', 'ForeArm', 'Hand')):
                A[:, i] = R @ A[:, i]
                T[:, i] = np.einsum('rab,rb->ra', R, T[:, i] - q) + q
    c = JX['Spine2']
    sh_y = b.j('RightArm')[1]
    beat = np.maximum(0, np.sin((s - .14) / .20 * TAU)) * up(.13, .16, .32, .35)
    opens = up(.30, .36, .40, .47)
    for S, m_, go in (('Right', -1.0, up(.055, .135, .385, .475)), ('Left', 1.0, up(.575, .650, .780, .870))):
        a, f, h = (JX[S + q] for q in ('Arm', 'ForeArm', 'Hand'))
        sh, el, wr = b.j(S + 'Arm'), b.j(S + 'ForeArm'), b.j(S + 'Hand')
        l1, l2 = np.linalg.norm(el - sh), np.linalg.norm(wr - el)
        if m_ < 0:
            w = np.array([-.175, sh_y - .270, .335]) + beat[:, None] * np.array([.0, .052, .026]) + opens[:, None] * np.array([-.110, -.030, .010])
            x, z = np.array([.50, .78, -.20]), np.array([.10, .22, 1.0])
        else:
            w = np.array([.150, sh_y - .345, .330]) + (up(.70, .74, .77, .82))[:, None] * np.array([.045, -.040, .020])
            x, z = np.array([-.35, -.80, .10]), np.array([-.30, .05, 1.0])
        z = unit(z)
        x = unit(x - z * (x @ z))
        s0, e0, w0 = A[:, a] @ sh + T[:, a], A[:, f] @ el + T[:, f], A[:, h] @ wr + T[:, h]
        want = np.einsum('rab,rb->ra', A[:, c], w) + T[:, c]
        # (it goes in a bow, out from the lap and then up)
        w1 = w0 + (want - w0) * go[:, None] + (A[:, c] @ np.array([m_ * .035, 0, .055])) * (4 * go * (1 - go))[:, None]
        d = w1 - s0
        l = np.linalg.norm(d, axis=1, keepdims=True)
        u = d / l
        l = np.clip(l, abs(l1 - l2) + .01, (l1 + l2) * .99)
        q = (l1 ** 2 - l2 ** 2 + l * l) / (2 * l)
        pole = unit(e0 - (s0 + w0) / 2) * (1 - go)[:, None] + (A[:, c] @ unit(np.array([m_ * .50, -.80, -.45]))) * go[:, None]
        pole = unit(pole - u * (pole * u).sum(1, keepdims=True))
        e1, w1 = s0 + u * q + pole * np.sqrt(np.maximum(l1 ** 2 - q * q, 0)), s0 + u * l
        R1, R2 = least_turn(unit(e0 - s0), unit(e1 - s0)) @ A[:, a], least_turn(unit(w0 - e0), unit(w1 - e1)) @ A[:, f]
        Wb, H = hand_frame(b.c, S)
        y_ = np.cross(z, x) * np.sign(np.linalg.det(H))
        to = A[:, c] @ np.stack([x, y_, z], 1) @ H.T
        by = Ro.from_matrix(to @ np.swapaxes(A[:, h], 1, 2)).as_rotvec() * go[:, None]
        R3 = Ro.from_rotvec(by).as_matrix() @ A[:, h]
        # (half of what the hand is turned about the forearm the forearm takes with it)
        g1 = unit(wr - el)
        k_ = quats(np.swapaxes(R2, 1, 2) @ R3)
        tw = (2 * np.arctan2(k_[:, :3] @ g1, k_[:, 3]) + math.pi) % TAU - math.pi
        R2 = R2 @ turn3(g1, .5 * tw * go)
        A[:, a], T[:, a] = R1, s0 - R1 @ sh
        A[:, f], T[:, f] = R2, e1 - R2 @ el
        A[:, h], T[:, h] = R3, w1 - R3 @ wr
    return A, T


# ------------------------------------------------------------------ work of the hands that no clip knows
def rounds(A, T, secs):
    """a movement repeated until it is about so long; and where in the whole of it every row is, 0 to 1"""
    m = len(A) - 1
    k = max(1, round(secs * FPS / m))
    return np.concatenate([A] + [A[1:]] * (k - 1)), np.concatenate([T] + [T[1:]] * (k - 1)), np.linspace(0, 1, m * k + 1)


def upright(A, T):
    """the moment of a movement in which the back is straightest, held (the clip of whoever just sits leans about: at work the trunk goes where the work is)"""
    i = int(np.argmin(np.abs(A[:, JX['Spine2']][:, 2, 1])))
    return np.repeat(A[i:i + 1], len(A), 0), np.repeat(T[i:i + 1], len(T), 0)


def path(s, keys):
    """a hand's way: [(when, where)], when from 0 to 1 and round again to the first. It sets off softly from every place and comes softly to the next"""
    k = sorted(keys, key=lambda q: q[0])
    t, P = np.array([q[0] for q in k], float), np.array([q[1] for q in k], float)
    t, P = np.concatenate([[t[-1] - 1], t, [t[0] + 1]]), np.concatenate([P[-1:], P, P[:1]])
    i = np.clip(np.searchsorted(t, s, side='right') - 1, 0, len(t) - 2)
    u = np.clip((s - t[i]) / np.maximum(t[i + 1] - t[i], 1e-9), 0, 1)
    return P[i] + (P[i + 1] - P[i]) * (u * u * (3 - 2 * u))[:, None]


def bent(t, A, T, lean=0., down=0., aside=0.):
    """the trunk forward from the waist by `lean`, the head down by `down` and to its left by `aside`: numbers, or one for every row"""
    b, A, T = t.b, A.copy(), T.copy()
    r = lambda v: np.broadcast_to(np.asarray(v, float), len(A))
    for joint, R in (('Spine', turn3([1, 0, 0], r(lean))), ('Neck', turn3([0, 1, 0], r(aside) * .42) @ turn3([1, 0, 0], r(down) * .45)), ('Head', turn3([0, 1, 0], r(aside) * .58) @ turn3([1, 0, 0], r(down) * .55))):
        q = A[:, JX[joint]] @ b.j(joint) + T[:, JX[joint]]
        for i, n in enumerate(JOINTS):
            if n == 'Head' if joint == 'Head' else n in ('Neck', 'Head') if joint == 'Neck' else n.startswith(('Spine', 'Neck', 'Head')) or n.endswith(('Shoulder', 'Arm', 'ForeArm', 'Hand')):
                A[:, i], T[:, i] = R @ A[:, i], np.einsum('rab,rb->ra', R, T[:, i] - q) + q
    return A, T


def laid(t, A, T, S, w, x, z, pole):
    """a hand where the work is: its wrist at w (metres over the floor, a point for every row or one for all), the palm turned to x, the fingers along z; the elbow goes to the side
    that `pole` names"""
    b, n = t.b, len(A)
    row = lambda v: np.broadcast_to(np.asarray(v, float), (n, 3))
    w, z, pole = row(w), unit(row(z)), unit(row(pole))
    x = row(x)
    x = unit(x - z * (x * z).sum(1, keepdims=True))
    a, e, h = (JX[S + q] for q in ('Arm', 'ForeArm', 'Hand'))
    sh, el, wr = b.j(S + 'Arm'), b.j(S + 'ForeArm'), b.j(S + 'Hand')
    l1, l2 = np.linalg.norm(el - sh), np.linalg.norm(wr - el)
    s0 = A[:, a] @ sh + T[:, a]
    d = w - s0
    l = np.linalg.norm(d, axis=1, keepdims=True)
    u = d / l
    if l.max() > (l1 + l2) * .985:
        print('      (%s %s: %.0f mm out of reach)' % (t.name if hasattr(t, 'name') else '', S, (l.max() - (l1 + l2) * .985) * 1000), end='')
    l = np.clip(l, abs(l1 - l2) + .01, (l1 + l2) * .985)
    q = (l1 ** 2 - l2 ** 2 + l * l) / (2 * l)
    p = unit(pole - u * (pole * u).sum(1, keepdims=True))
    E, W = s0 + u * q + p * np.sqrt(np.maximum(l1 ** 2 - q * q, 0)), s0 + u * l
    frame = lambda v, m: np.stack([v, m, np.cross(v, m)], -1)
    n0, n1 = unit(np.cross(el - sh, wr - el)), unit(np.cross(E - s0, W - E))
    g0, g1 = unit(el - sh), unit(wr - el)
    R1, R2 = frame(unit(E - s0), n1) @ frame(g0, n0).T, frame(unit(W - E), n1) @ frame(g1, n0).T
    Wb, H = hand_frame(b.c, S)
    y = np.cross(z, x) * np.sign(np.linalg.det(H))
    R3 = np.stack([x, y, z], -1) @ H.T
    k = quats(np.swapaxes(R2, 1, 2) @ R3)      # (half of what the hand is turned about the forearm the forearm takes with it)
    tw = 2 * np.arctan2(k[:, :3] @ g1, k[:, 3])
    R2 = R2 @ turn3(g1, .55 * ((tw + math.pi) % TAU - math.pi))
    A[:, a], T[:, a] = R1, s0 - R1 @ sh
    A[:, e], T[:, e] = R2, E - R2 @ el
    A[:, h], T[:, h] = R3, W - R3 @ wr
    return A, T


ELBOW = {'Right': (-.70, -.55, -.35), 'Left': (.70, -.55, -.35)}


def at_a_desk(t, A, T):
    """whoever writes at a table. (The library's writer held the pen a hand's breadth short of every desk in the house.) A line goes from right to left; two lines, and then the pen is dipped"""
    A, T, s = rounds(*upright(A, T), 15.0)
    z = float((A[:, JX['Hips']] @ t.b.j('Hips') + T[:, JX['Hips']])[:, 2].mean())
    A, T = bent(t, A, T, .36 + .012 * np.sin(s * TAU * 2), .34, .10 * np.sin(s * TAU) + .03)
    pen = path(s, [(.02, (-.140, 0.844, z + 0.517)), (.31, (.035, 0.844, z + 0.525)), (.35, (-.045, 0.866, z + 0.510)), (.39, (-.140, 0.844, z + 0.503)), (.66, (.030, 0.844, z + 0.511)),
                   (.72, (-.140, 0.896, z + 0.545)), (.77, (-.215, 0.878, z + 0.570)), (.80, (-.215, 0.864, z + 0.573)), (.83, (-.215, 0.888, z + 0.567)), (.93, (-.140, 0.861, z + 0.520))])
    on = (sm(.02, .035, s) - sm(.295, .31, s)) + (sm(.39, .405, s) - sm(.645, .66, s))
    k = s * 15.0
    pen = pen + on[:, None] * np.stack([.0040 * np.sin(k * 14.1), .0022 * np.abs(np.sin(k * 7.3)), .0060 * np.sin(k * 11.7 + 1.0)], 1)
    laid(t, A, T, 'Right', pen, (.90, .14, -.38), (.35, .20, .90), ELBOW['Right'])
    laid(t, A, T, 'Left', path(s, [(.0, (.205, 0.822, z + 0.480)), (.33, (.205, 0.822, z + 0.480)), (.37, (.200, 0.822, z + 0.492)), (.88, (.200, 0.822, z + 0.492))]), (-.04, -1.0, -.15), (-.62, -.10, .78), ELBOW['Left'])
    return A, T


def counting(t, A, T):
    """whoever counts at a table: from the heap to the row, one at a time, and at the end the other hand pushes the row away"""
    A, T, s = rounds(*upright(A, T), 9.0)
    z = float((A[:, JX['Hips']] @ t.b.j('Hips') + T[:, JX['Hips']])[:, 2].mean())
    A, T = bent(t, A, T, .34 + .012 * np.sin(s * TAU * 4), .34, .07 * np.sin(s * TAU * 4 + .6) + .02)
    keys = []
    for j in range(4):
        o = .21 * j
        keys += [(o + .015, (-.215, 0.882, z + 0.525)), (o + .045, (-.220, 0.860, z + 0.535)), (o + .075, (-.215, 0.878, z + 0.525)), (o + .130, (-.050 + .020 * j, 0.890, z + 0.495)), (o + .160, (-.045 + .020 * j, 0.862, z + 0.493)), (o + .180, (-.055 + .020 * j, 0.880, z + 0.495))]
    laid(t, A, T, 'Right', path(s, keys + [(.93, (-.150, 0.870, z + 0.500))]), (.45, -.86, -.20), (.30, -.34, .88), ELBOW['Right'])
    laid(t, A, T, 'Left', path(s, [(.0, (.200, 0.855, z + 0.475)), (.83, (.200, 0.855, z + 0.475)), (.88, (.120, 0.855, z + 0.507)), (.95, (.245, 0.855, z + 0.517))]), (-.35, -.90, -.20), (-.42, -.16, .88), ELBOW['Left'])
    return A, T


def at_a_table(t, A, T):
    """whoever stands at a table and has work there: the right hand rubs, or smooths, three times round and three times round, and goes over to put something straight; the left one holds it"""
    A, T, s = rounds(A, T, 9.0)
    A, T = bent(t, A, T, .43 + .016 * np.sin(s * TAU * 6), .16, .16 * (sm(.56, .64, s) - sm(.82, .92, s)))
    T = T - np.array([0, float(np.median(ground(t, A, T))), 0])
    c = path(s, [(.0, (-.125, .950, .405)), (.22, (-.125, .950, .405)), (.30, (-.060, .950, .430)), (.52, (-.060, .950, .430)), (.60, (.020, .985, .430)), (.66, (.075, .958, .440)), (.76, (.085, .955, .452)), (.86, (-.020, .990, .410))])
    rub = (sm(.0, .03, s) - sm(.20, .23, s)) + (sm(.29, .32, s) - sm(.50, .53, s))
    c = c + rub[:, None] * np.stack([.062 * np.cos(s * TAU * 14), 0 * s, .042 * np.sin(s * TAU * 14)], 1)
    laid(t, A, T, 'Right', c, (.25, -.95, -.10), (.25, -.22, .93), (-.85, -.35, -.40))
    laid(t, A, T, 'Left', path(s, [(.0, (.175, .955, .385)), (.55, (.175, .955, .385)), (.64, (.215, .955, .400)), (.80, (.215, .956, .400)), (.92, (.175, .960, .385))]), (-.35, -.92, -.15), (-.30, -.22, .92), (.85, -.35, -.40))
    return A, T


def scouring(t, A, T):
    """down on both knees with a brush: the floor, a breadth at a time"""
    A, T, s = rounds(A, T, 8.0)
    T = T - np.array([0, float(np.median(np.minimum(A[:, JX['LeftLeg']] @ t.b.j('LeftLeg') + T[:, JX['LeftLeg']], A[:, JX['RightLeg']] @ t.b.j('RightLeg') + T[:, JX['RightLeg']])[:, 1])) - .062, 0])
    push = np.sin(s * TAU * 9)
    f = t.b.j('RightArm')[1] / 1.40      # (a smaller body kneels nearer to what it scours)
    over = [n for n in JOINTS if n.startswith(('Spine', 'Neck', 'Head')) or n.endswith(('Shoulder', 'Arm', 'ForeArm', 'Hand'))]
    for joint, down in (('Hips', .66), ('Spine', .33), ('Spine1', .29), ('Spine2', .24)):      # (the whole back goes down, from the hips on, a little at every joint)
        q = A[:, JX[joint]] @ t.b.j(joint) + T[:, JX[joint]]
        R = turn3([1, 0, 0], down + .012 * push)
        for i in [JX[n] for n in over if not (n.startswith('Spine') and n < joint and joint != 'Hips')] + ([JX['Hips']] if joint == 'Hips' else []):
            A[:, i], T[:, i] = R @ A[:, i], np.einsum('rab,rb->ra', R, T[:, i] - q) + q
    A, T = bent(t, A, T, 0., -.42, .16 * np.sin(s * TAU))
    # and the hips back and down towards the heels, till the shoulders are over the hands at an arm's length: the thighs turn about the knees, which stay where they are
    knee = {S: A[:, JX[S + 'Leg']] @ t.b.j(S + 'Leg') + T[:, JX[S + 'Leg']] for S in ('Left', 'Right')}
    hip = lambda S: A[:, JX['Hips']] @ t.b.j(S + 'UpLeg') + T[:, JX['Hips']]
    long = {S: float(np.linalg.norm(t.b.j(S + 'Leg') - t.b.j(S + 'UpLeg'))) for S in ('Left', 'Right')}
    back = -.21 * f
    drop = float(np.mean([np.sqrt(np.maximum(long[S] ** 2 - (hip(S) - knee[S])[:, 0] ** 2 - ((hip(S) - knee[S])[:, 2] + back) ** 2, .01)) - (hip(S) - knee[S])[:, 1] for S in knee]))
    for i in [JX['Hips']] + [JX[n] for n in over]:
        T[:, i] = T[:, i] + np.array([0, drop, back])
    for S in knee:
        i = JX[S + 'UpLeg']
        old, new = A[:, i] @ t.b.j(S + 'UpLeg') + T[:, i], hip(S)
        A[:, i] = least_turn(unit(knee[S] - old), unit(knee[S] - new)) @ A[:, i]
        T[:, i] = new - np.einsum('rab,b->ra', A[:, i], t.b.j(S + 'UpLeg'))
    z = float((A[:, JX['RightArm']] @ t.b.j('RightArm') + T[:, JX['RightArm']])[:, 2].mean())
    way = path(s, [(.0, (-.17, 0, 0)), (.30, (-.09, 0, .02)), (.60, (.02, 0, .0)), (.86, (-.12, 0, -.03))])
    laid(t, A, T, 'Right', way + np.stack([.040 * push, .078 + .0 * s, z - .045 + .070 * push], 1), (.10, -1.0, -.05), (.30, -.12, .95), (-.80, .10, -.60))
    laid(t, A, T, 'Left', (.235 * f, .062, z - .02), (-.05, -1.0, .02), (.12, -.05, .99), (.80, .10, -.60))
    return A, T


def with_a_board(t, A, T):
    """whoever has to write where there is no table: a board on the left forearm, held against the ribs, and three short lines on it"""
    A, T, s = rounds(A, T, 12.0)
    T = T - np.array([0, float(np.median(ground(t, A, T))), 0])
    f = t.b.j('RightArm')[1] / 1.40
    A, T = bent(t, A, T, .05, .52 - .34 * (sm(.70, .76, s) - sm(.90, .97, s)), .04 + .34 * (sm(.70, .77, s) - sm(.90, .97, s)))
    laid(t, A, T, 'Left', (.125 * f, 1.085 * f, .255), (.05, .95, -.30), (-.80, .02, .60), (.75, -.62, -.15))
    lines = []
    for j in range(3):
        lines += [(.02 + .23 * j, (-.150 * f, 1.232 * f - .010 * j, .262 - .016 * j)), (.20 + .23 * j, (.000 * f, 1.232 * f - .010 * j, .268 - .016 * j)), (.225 + .23 * j, (-.080 * f, 1.258 * f - .010 * j, .258 - .016 * j))]
    k = s * 12.0
    on = sum(sm(.02 + .23 * j, .035 + .23 * j, s) - sm(.185 + .23 * j, .20 + .23 * j, s) for j in range(3))
    pen = path(s, lines + [(.76, (-.130 * f, 1.250 * f, .250)), (.93, (-.150 * f, 1.250 * f, .255))]) + on[:, None] * np.stack([.0035 * np.sin(k * 13.7), .0020 * np.abs(np.sin(k * 7.1)), .0050 * np.sin(k * 11.9)], 1)
    laid(t, A, T, 'Right', pen, (.55, .0, -.83), (.80, -.15, .55), (-.80, -.55, -.10))
    return A, T


def with_a_cord(t, A, T):
    """whoever counts on the feet: a cord with knots hangs from the left hand, and the right one goes down it from knot to knot, and then down the next"""
    A, T, s = rounds(A, T, 11.0)
    T = T - np.array([0, float(np.median(ground(t, A, T))), 0])
    f = t.b.j('RightArm')[1] / 1.40
    keys = []
    for r, (x, knots) in enumerate(((-.040, 5), (-.022, 4))):
        for j in range(knots):
            a = r * .52 + .03 + .075 * j
            y = (1.215 - .072 * j) * f
            keys += [(a, (x, y, .292)), (a + .045, (x, y, .292))]
        keys += [(r * .52 + .03 + .075 * knots + .03, (x - .055, 1.120 * f, .270))]
    A, T = bent(t, A, T, .03, .36 + .10 * np.sin(s * TAU * 2 - .8), .05)
    laid(t, A, T, 'Left', (.100, 1.290 * f, .300), (-.95, -.10, -.20), (-.25, .55, .80), (.75, -.65, .0))
    laid(t, A, T, 'Right', path(s, keys), (.85, .10, -.40), (.55, .15, .82), (-.80, -.60, -.05))
    return A, T


def sewing(t, A, T):
    """cloth over the knees, its edge in the left hand, and the right one draws the thread through: five stitches, and then the edge is moved on"""
    A, T, s = rounds(*upright(A, T), 11.0)
    z = float((A[:, JX['Hips']] @ t.b.j('Hips') + T[:, JX['Hips']])[:, 2].mean())
    A, T = bent(t, A, T, .22 + .010 * np.sin(s * TAU * 5), .46, .06 * np.sin(s * TAU * 5))
    keys = []
    for j in range(5):
        o = .17 * j
        keys += [(o + .010, (-.075, .900, z + .300)), (o + .035, (-.055, .892, z + .308)), (o + .095, (-.265, 1.010 - .022 * j, z + .335)), (o + .115, (-.262, 1.000 - .022 * j, z + .335))]
    laid(t, A, T, 'Right', path(s, keys + [(.92, (-.085, .905, z + .295))]), (.70, -.35, -.62), (.62, -.18, .76), ELBOW['Right'])
    laid(t, A, T, 'Left', path(s, [(.0, (.120, .872, z + .285)), (.85, (.120, .872, z + .285)), (.90, (.150, .860, z + .280)), (.96, (.120, .872, z + .285))]), (-.45, .10, -.88), (-.72, .12, .68), ELBOW['Left'])
    return A, T


DOES = {'desk': at_a_desk, 'coins': counting, 'table': at_a_table, 'floor': scouring, 'board': with_a_board, 'cord': with_a_cord, 'needle': sewing}


def stance(t, name):
    """a movement of the table on this body, before any clothes are hung on it: matrices, and how far it went"""
    src, fps, hang, *more = MOVES[name]
    cut = next((m for m in more if isinstance(m, tuple)), None)
    loop = 'once' not in more
    A, T, went = frames(t.c, movement(t.c, src), loop, cut)
    if loop:
        A, T = closed(A, T)
    of = next((m for m in more if isinstance(m, str) and m.startswith('as:')), None)
    if of:
        A, T = lent(t, A, T, *of.split(':')[1:])
    if hang is not None:
        A, T = necks(t, A, T)
        if any(hang is q for q in (STAND, WALK, CHAIR)) and 'pole' not in more and src not in ('walk_yoke', 'walk_sack', 'walk_head_basket'):
            A, T = shoulders(t, A, T, name in ('folded', 'talk', 'walk', 'stroll', 'pace', 'tell', 'agree', 'orate', 'stand', 'wait', 'behind'))
    if any(hang is q for q in (STAND, WALK, BEND, CHAIR)):
        A, T = level(t, A, T)
        if hang is BEND:
            A, T = knelt(t, A, T)
    if hang is CHAIR:
        T = T - np.array([0, float(np.median(np.minimum(soles(t, A, T, 'Left'), soles(t, A, T, 'Right')))), 0])
        A, T = seated(t, A, T, LOWEST if 'squat' in more else SEAT)
    if 'doze' in more:
        A, T = dozing(t, A, T)
    if 'hark' in more:
        A, T = harking(t, A, T)
    if 'tells' in more:
        A, T = telling(t, A, T)
    how = next((m for m in more if m in ('hang', 'clasp', 'behind', 'horn', 'rail')), None)
    if how:
        A, T = arms(t, A, T, how)
    does = next((m for m in more if isinstance(m, str) and m.startswith('does:')), None)
    if does:
        A, T = DOES[does[5:]](t, A, T)
    return A, T, went


def in_hand(t, name, sec):
    """the moment of a movement in which a thing is put into the hands"""
    src, fps, hang, *more = MOVES[name]
    if name == 'patch' or any(isinstance(m, str) and m.startswith('does:') for m in more):
        A, T, _ = stance(t, name)
        if hang is not CHAIR:
            T = T - np.array([0, float(np.percentile(ground(t, A, T), 50)), 0])
    else:
        A, T, _ = frames(t.c, movement(t.c, src), 'once' not in more, next((x for x in more if isinstance(x, tuple)), None))
    i = min(len(A) - 1, int(sec * FPS))
    return A[i], T[i]


def move(t, g, name, step=1):
    """a movement of the table on this body: matrices, and the net's knots"""
    src, fps, hang, *more = MOVES[name]
    loop = 'once' not in more
    A, T, went = stance(t, name)
    if 'pole' in more:      # (a number: so high over the floor it lies, and he is down on his knees to it)
        low = next((m for m in more if isinstance(m, float)), None)
        if low is not None:
            T = T - np.array([0, float(np.median(ground(t, A, T))), 0])
        A, T, t.pole = pole(t, A, T, hang is WALK, low)
    if hang is not None and hang is not CHAIR and hang is not LAP:      # and set down on the ground, all of it alike
        by = -float(np.percentile(ground(t, A, T), 8 if 'jump' in more else 50))      # (one who jumps is on it only now and then)
        T = T + np.array([0, by, 0])
        if 'pole' in more:
            t.pole = t.pole + by
    if 'left' in more:      # the same with the other shoulder: the whole of it as a mirror has it
        A, T = mirrored(A, T)
    if hang is None:
        k = np.repeat(np.einsum('kab,rkb->rka', A[0][:1].repeat(Cage.K, 0), t.cage.rest(Cage.K, Cage.R))[None] + T[0][0], len(A), 0)
        k = t.cage.knots(k)
    elif 'lap' in hang:
        k = g.lap(A, T)
    else:
        k = g.run(A, T, loop, None, **hang)
    if (hang is CHAIR or hang is LAP) and not any(isinstance(m, str) and m.startswith('does:') for m in more):
        A, T = rested(t, A, T, k, loop)
    if src in WALKS and went < .5:
        went = stride(t.c, A, T)
    return A, T, k, loop, went, fps


# --------------------------------------------------------------------------------------------------- what is in their hands
class Thing:
    """a thing made of turned and flat parts, set down where a hand is in one frame of a movement and then fastened to it"""

    def __init__(s, c, A, T, size=1.0):
        s.c, s.A, s.T, s.o, s.size = c, A, T, [], size

    def palm(s, S):
        """where a thing in this hand is gripped, and the grip's axes (x out of the palm, y along a shaft, z along the fingers)"""
        G = mp.grip_frame(s.c, S)
        W, R = hand_frame(s.c, S)
        j = JX[S + 'Hand']
        return s.A[j] @ (W + R @ CAVITY * s.size) + s.T[j], s.A[j] @ G[:3, :3]

    def at(s, n):
        j = JX[n]
        return s.A[j] @ s.c.jpos[s.c.J[n]] + s.T[j]

    def lathe(s, slot, prof, n=10, o=(0, 0, 0), up=(0, 1, 0), squash=1.0):
        """prof: (radius, along) from one end to the other"""
        up = unit(np.array(up, float))
        x = unit(np.cross(up, [0, 0, 1] if abs(up[2]) < .9 else [1, 0, 0]))
        z = np.cross(x, up)
        a = np.arange(n + 1) * TAU / n
        q = np.array(prof, float)
        P = np.array([np.outer(np.cos(a) * r, x) + np.outer(np.sin(a) * r * squash, z) + up * h for r, h in q]) + np.array(o, float)
        l = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(q, axis=0).T))])
        U = np.stack(np.broadcast_arrays((a * q[:, 0].max())[None], l[:, None]), -1)
        f = sheet(slot, P, U, headed((n + 1) * len(q)))
        # (which side is out: away from the axis)
        d = f.P - np.array(o, float)
        d = d - np.outer(d @ up, up)
        if (f.N * d).sum() < 0:
            f.N, f.T = -f.N, f.T[:, ::-1]
        s.o.append(f)
        return f

    def rod(s, slot, a, b, r0, r1=None, n=7):
        a, b = np.array(a, float), np.array(b, float)
        L = np.linalg.norm(b - a)
        r1 = r0 if r1 is None else r1
        return s.lathe(slot, [(.0, -r0 * .3), (r0, 0), ((r0 + r1) / 2, L / 2), (r1, L), (0, L + r1 * .3)], n, a, (b - a) / L)

    def box(s, slot, c, X, Y, Z):
        """a box: its middle and three half edges"""
        c, E = np.array(c, float), [np.array(e, float) for e in (X, Y, Z)]
        P, N, U, T = [], [], [], []
        for i in range(3):
            u, v = E[(i + 1) % 3], E[(i + 2) % 3]
            for g in (1, -1):
                k = len(P)
                for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    P.append(c + E[i] * g + u * p + v * q)
                    N.append(unit(E[i]) * g)
                    U.append([np.linalg.norm(u) * p, np.linalg.norm(v) * q])
                t = np.array([[k, k + 1, k + 2], [k, k + 2, k + 3]])
                if np.cross(np.subtract(P[k + 1], P[k]), np.subtract(P[k + 2], P[k])) @ N[k] < 0:
                    t = t[:, ::-1]
                T.append(t)
        f = Surf(slot, np.array(P), np.array(N), np.array(U), np.concatenate(T), headed(24))
        s.o.append(f)
        return f

    def heap(s, slot, c, r, h, n=9, seed=1, rough=.22):
        """something soft or piled: a low dome, uneven"""
        w = waves(seed, (2, 3, 5))
        a = np.arange(n + 1) * TAU / n
        t = np.linspace(0, 1, 5)
        rr = np.cos(t * math.pi / 2)[:, None] * r * (1 + rough * w(a)[None])
        y = np.sin(t * math.pi / 2)[:, None] * h * (1 + rough * w(a + 2)[None])
        rr[:, -1], y[:, -1] = rr[:, 0], y[:, 0]
        P = np.stack([np.sin(a)[None] * rr, y, np.cos(a)[None] * rr], -1) + np.array(c, float)
        f = sheet(slot, P, np.stack(np.broadcast_arrays((a * r)[None], (t * h)[:, None]), -1), headed(P.shape[0] * P.shape[1]))
        if f.N[:, 1].sum() < 0:
            f.N, f.T = -f.N, f.T[:, ::-1]
        s.o.append(f)
        return f

    def bound(s, w, n=0):
        """fastens the parts from the n-th on to these joints: {joint: share}"""
        M = sum(q * s.A[JX[j]] for j, q in w.items())
        t = sum(q * s.T[JX[j]] for j, q in w.items())
        I = np.linalg.inv(M)
        D = np.zeros(len(JOINTS))
        for j, q in w.items():
            D[JX[j]] = q
        for f in s.o[n:]:
            f.P, f.N = (f.P - t) @ I.T, unit(f.N @ I.T)
            f.D = np.repeat(D[None], len(f.P), 0)
        return s.o


UP = np.array([0, 1.0, 0])


def _spear(g, staff=False):
    p, G = g.palm('Right')
    d = unit(G[:, 1] * np.sign(G[1, 1]))
    foot = p - d * (p[1] / d[1] - .01)
    L = 2.02 if staff else 2.16
    g.rod('wood', foot, foot + d * L, .0155, .0125, 8)
    q = foot + d * L
    if staff:
        g.lathe('brass', [(0, -.10), (.017, -.10), (.021, -.05), (.016, -.02), (.034, .02), (.036, .05), (.018, .085), (0, .095)], 10, q, d)
        g.lathe('brass', [(.0, -.01), (.017, -.01), (.018, .07), (.0155, .075)], 8, foot, d)
    else:
        g.lathe('iron', [(.0125, -.06), (.018, -.05), (.015, .02), (.010, .05), (.031, .11), (.026, .19), (.012, .28), (0, .335)], 8, q, d, .30)
        g.lathe('hairy', [(.013, -.13), (.019, -.14), (.022, -.17), (.019, -.22), (.009, -.25)], 8, q, d)
        g.lathe('iron', [(0, -.01), (.014, .0), (.018, .08), (.0155, .085)], 8, foot, d)
    return g.bound({'RightHand': 1})


def _broom(g):
    a, b = g.palm('Right')[0], g.palm('Left')[0]
    d = unit(b - a)
    lo = a - d * ((a[1] - .30) / max(d[1], .2))
    g.rod('wood', lo, b + d * .28, .0125, .011, 7)
    g.lathe('straw', [(.016, .06), (.030, .03), (.034, -.02), (.052, -.12), (.085, -.27), (.075, -.29), (0, -.27)], 12, lo, d, .55)
    g.lathe('trim', [(.030, .035), (.036, .02), (.036, -.01), (.033, -.02)], 10, lo, d, .8)
    return g.bound({'RightHand': 1})


def _ladle(g):
    p, G = g.palm('Right')
    d = G[:, 1] if G[1, 1] < 0 else -G[:, 1]
    d = unit(d * [1, 1, 0] + np.array([0, 0, .62 * abs(d[1])]))      # (forward and down: over the rim of whatever stands there)
    q = p + d * .50
    g.rod('wood', p - d * .12, q, .010, .008, 6)
    g.lathe('wood', [(0, -.035), (.030, -.028), (.044, -.006), (.046, .010), (.040, .010), (.034, -.008), (0, -.022)], 10, q + d * .01, UP)
    return g.bound({'RightHand': 1})


def _lamp(g):
    p, G = g.palm('Right')
    q = p - UP * .03
    g.lathe('brass', [(.034, .0), (.040, .004), (.034, .008)], 10, q - UP * .02, np.cross(UP, G[:, 1]) if abs(G[1, 1]) < .9 else [1, 0, 0])
    q = q - UP * .33
    g.rod('brass', q + UP * .20, q + UP * .29, .004, .004, 5)
    g.lathe('brass', [(0, 0), (.058, .0), (.062, .012), (.050, .022), (.046, .03)], 12, q)
    g.lathe('glow', [(.043, .03), (.046, .06), (.045, .12), (.038, .145)], 12, q)
    g.lathe('brass', [(.040, .142), (.056, .148), (.050, .165), (.026, .185), (.012, .195), (.010, .212), (0, .215)], 12, q)
    for k in range(4):
        a = k * TAU / 4 + .4
        e = np.array([math.sin(a), 0, math.cos(a)]) * .049
        g.rod('brass', q + e + UP * .025, q + e + UP * .15, .003, .003, 4)
    return g.bound({'RightHand': 1})


def _jug(g):
    p, G = g.palm('Right')
    f = unit(np.array([0, 0, 1.0]) - UP * 0)
    u = unit(UP + f * .55)
    q = p + f * .10 - u * .14
    g.lathe('copper', [(0, 0), (.055, .0), (.082, .05), (.090, .10), (.075, .16), (.040, .205), (.034, .235), (.046, .265), (.040, .262), (.028, .23)], 14, q, u)
    g.rod('copper', p + u * .075, p - u * .075, .009, .009, 6)
    g.rod('copper', q + u * .08 + f * .08, q + u * .235 + f * .20, .016, .009, 7)
    return g.bound({'RightHand': 1})


def _book(g):
    p, G = g.palm('Left')
    n, y, z = G[:, 0], G[:, 1], G[:, 2]
    c = p + n * .020 + z * .02
    for k in (-1, 1):
        a = .16 * k
        w = y * math.cos(a) + n * abs(math.sin(a))
        m = unit(np.cross(w, z)) * (1 if np.cross(w, z) @ n > 0 else -1)
        g.box('leather', c + w * k * .068, w * .070, z * .098, m * .0022)
        g.box('paper', c + w * k * .066 + m * .010, w * .064, z * .092, m * .008)
    return g.bound({'LeftHand': 1})


def _pen(g):
    p, G = g.palm('Right')
    d = unit(G[:, 1] if G[1, 1] < 0 else -G[:, 1])
    q = p + G[:, 2] * .035
    g.rod('straw', q - d * .115, q + d * .060, .0042, .0034, 6)
    return g.bound({'RightHand': 1})


def _cup(g):
    p, G = g.palm('Right')
    q = p - UP * .035
    g.lathe('clay', [(0, 0), (.022, .0), (.024, .006), (.036, .022), (.043, .046), (.045, .062), (.041, .062), (.036, .040), (.020, .014), (0, .012)], 14, q)
    return g.bound({'RightHand': 1})


def _tray(g):
    a, b = g.palm('Right')[0], g.palm('Left')[0]
    c = (a + b) / 2 + UP * .012 + np.array([0, 0, .06])
    g.lathe('copper', [(0, -.004), (.235, -.004), (.262, .012), (.272, .026), (.266, .028), (.250, .010), (.225, .004), (0, .004)], 26, c)
    for x, z, r, h, lid in ((-.095, .055, .078, .058, True), (.105, .035, .066, .046, False), (-.005, -.105, .070, .052, True), (.125, -.105, .034, .05, False)):
        q = c + np.array([x, .004, z])
        g.lathe('clay', [(0, 0), (r * .50, 0), (r * .56, h * .12), (r * .92, h * .62), (r, h), (r * .93, h), (r * .80, h * .55), (0, h * .40)], 12, q)
        if lid:
            g.lathe('copper', [(r * 1.0, h * .98), (r * .96, h * 1.12), (r * .70, h * 1.60), (r * .30, h * 1.90), (r * .10, h * 1.96), (r * .13, h * 2.12), (0, h * 2.20)], 12, q)
        else:
            g.heap('food', q + UP * h * .55, r * .82, h * .60, 9, int(r * 1000))
    return g.bound({'RightHand': .5, 'LeftHand': .5})


def _sack(g):
    p, G = g.palm('Right')
    s = g.at('RightArm')
    c = np.array([s[0] * .72, s[1] + .175, s[2] - .10])
    a = unit(np.array([p[0], p[1], p[2]]) - c)
    n, m = 12, 9
    t = np.linspace(-1, 1, m)
    r = .175 * np.sqrt(np.maximum(0, 1 - np.abs(t) ** 3.2)) + .002
    w = waves(4, (2, 3, 5))
    L = np.linalg.norm(p - c)
    q = [(r[i] * (1 - .55 * sm(.45, 1, t[i])), t[i] * .30) for i in range(m)]
    f = g.lathe('sacking', q, n, c, a, .82)
    th = np.arctan2(f.P[:, 0] - c[0], f.P[:, 2] - c[2])
    f.P += f.N * (.012 * w(th))[:, None]
    g.rod('sacking', c + a * .27, p + a * .05, .034, .045, 9)
    return g.bound({'RightShoulder': .5, 'Spine2': .5})


def _basket(g):
    h = g.c.skull_top
    A, t = g.A[JX['Head']], g.T[JX['Head']]
    c = A @ np.array([0, h - .012, g.c.skull_z]) + t
    g.lathe('trim', [(.105, -.012), (.120, .004), (.105, .022), (.075, .016)], 14, c)
    q = c + UP * .012
    g.lathe('straw', [(0, 0), (.15, 0), (.17, .02), (.215, .12), (.235, .185), (.245, .20), (.225, .20), (.205, .13), (.15, .05), (0, .04)], 20, q)
    for k in range(5):
        a = k * TAU / 5 + .3
        g.heap('linen', q + np.array([math.sin(a) * .11, .12, math.cos(a) * .11]), .105, .10, 9, k + 3, .35)
    g.heap('linen', q + UP * .13, .12, .13, 9, 11, .3)
    return g.bound({'Head': 1})


def _wheel(g):
    p, G = g.palm('Right')
    d = unit(G[:, 1] * (1 if G[1, 1] > 0 else -1))
    q = p + d * .085
    g.rod('wood', p - d * .085, q, .011, .010, 7)
    g.lathe('copper', [(0, 0), (.038, .0), (.042, .006), (.038, .012), (.036, .020), (.036, .064), (.038, .072), (.042, .078), (.036, .086), (.014, .100), (.008, .125), (0, .130)], 12, q, d)
    return g.bound({'RightHand': 1})


def _scroll(g):
    p, G = g.palm('Left')
    q, H = g.palm('Right')
    x = unit(q - p)
    c = (p + q) / 2 + UP * .020
    g.rod('paper', c - x * .16, c + x * .16, .021, .021, 10)
    g.lathe('sash', [(.0216, -.018), (.0235, -.016), (.0235, .016), (.0216, .018)], 10, c, x)
    for k in (-1, 1):
        g.rod('wood', c + x * .155 * k, c + x * .185 * k, .013, .010, 8)
    return g.bound({'RightHand': .5, 'LeftHand': .5})


def _beater(g):
    p, G = g.palm('Right')
    d, z = G[:, 1], G[:, 2]
    g.rod('straw', p - d * .10, p + d * .37, .010, .009, 6)
    for r in (.118, .100):      # (cane, bent into three loops, and a second one beside it)
        P = []
        for i in range(31):
            q = i * TAU / 30
            R = r * (.70 + .30 * math.cos(3 * q))
            P.append(p + d * (.37 + .118 * .40 - math.cos(q) * R) + z * math.sin(q) * R)
        for i in range(30):
            g.rod('straw', P[i], P[i + 1], .0055, .0055, 5)
    return g.bound({'RightHand': 1})


def _ash(g):
    """a sword for somebody who is still learning: ash, and it has a cross and an edge, and neither is sharp"""
    p, G = g.palm('Right')
    d, x = G[:, 1], G[:, 0]
    g.rod('sash', p - d * .080, p + d * .060, .0125, .0125, 8)
    g.rod('wood', p + d * .066 - x * .075, p + d * .066 + x * .075, .0110, .0110, 7)
    g.lathe('wood', [(0, .066), (.022, .070), (.021, .48), (.018, .66), (.009, .725), (0, .735)], 8, p, d, .40)
    return g.bound({'RightHand': 1})


def _astrolabe(g):
    p, G = g.palm('Left')
    n = unit(np.cross(UP, [0, 0, 1.0]))
    q = p - UP * .115
    g.lathe('brass', [(0, -.006), (.078, -.006), (.084, .0), (.078, .006), (.070, .003), (0, .003)], 22, q, n)
    g.rod('brass', q - unit(UP + np.array([0, 0, .8])) * .075 + n * .008, q + unit(UP + np.array([0, 0, .8])) * .075 + n * .008, .004, .004, 5)
    g.rod('brass', q + UP * .083, p, .006, .004, 5)
    return g.bound({'LeftHand': 1})


def _brush(g):
    p, G = g.palm('Right')
    d = unit(G[:, 1] * (1 if G[2, 1] > 0 else -1))
    g.rod('wood', p - d * .10, p + d * .10, .006, .006, 6)
    g.lathe('hairy', [(.007, .10), (.012, .115), (.010, .135), (0, .160)], 7, p, d)
    g.bound({'RightHand': 1})
    n = len(g.o)
    q, H = g.palm('Left')
    c = q - UP * .012
    g.lathe('clay', [(0, 0), (.032, 0), (.060, .034), (.068, .055), (.063, .055), (.050, .030), (0, .022)], 12, c)
    return g.bound({'LeftHand': 1}, n)


def _scrubber(g):
    """a block with bristles, flat on the floor"""
    p, G = g.palm('Right')
    y, z = unit(G[:, 1] * [1, 0, 1]), unit(G[:, 2] * [1, 0, 1])
    c = np.array([p[0], .040, p[2]])
    g.box('wood', c, y * .034, UP * .011, z * .085)
    g.box('straw', c - UP * .024, y * .030, UP * .014, z * .080)
    return g.bound({'RightHand': 1})


def _wiper(g):
    """a crumpled cloth under the right hand"""
    p, G = g.palm('Right')
    x = G[:, 0] if G[1, 0] < 0 else -G[:, 0]
    rng = np.random.default_rng(5)
    for i in range(5):
        a = i * TAU / 5 + .3
        c = p + x * .020 + G[:, 1] * (.030 * math.cos(a)) + G[:, 2] * (.034 * math.sin(a) + .012)
        r = .027 + .008 * rng.random()
        g.lathe('linen', [(.004, -.016), (r * .8, -.012), (r, -.002), (r * .72, .008), (.004, .012)], 9, c, unit(-x + G[:, 1] * (.25 * rng.random() - .12)))
    return g.bound({'RightHand': 1})


def _mending(g):
    """a basket that wants a new rim: it stands on the floor before the knee, with the withies sticking up out of it, and one of them is in the hand"""
    q = (g.palm('Right')[0] + g.palm('Left')[0]) / 2
    c = np.array([q[0], 0, q[2] + .03])
    h = max(.24, min(q[1] - .05, .36))
    rows = [(0, .012), (.150, .0)]
    for j in range(9):      # (row upon row of willow, in and out)
        u = (j + 1) / 9
        r = .150 + .045 * u
        rows += [(r + .006, h * (u - .06)), (r - .002, h * u)]
    g.lathe('straw', rows + [(.180, h * .98), (.150, .06), (0, .05)], 22, c)
    rng = np.random.default_rng(3)
    for i in range(16):
        a = i * TAU / 16
        d = np.array([math.cos(a), 0, math.sin(a)])
        up = .06 + .13 * rng.random()
        if d[2] < -.35:      # (those before him are done, and cut)
            up = .012
        g.rod('straw', c + d * .190 + UP * (h - .03), c + d * (.196 + up * .25) + UP * (h + up), .0042, .0034, 5)
    feet = {S: float((g.A[JX[S + 'Foot']] @ g.c.jpos[g.c.J[S + 'Foot']] + g.T[JX[S + 'Foot']])[2]) for S in ('Left', 'Right')}
    g.bound({max(feet, key=feet.get) + 'Foot': 1})      # (the foot that is planted: so it stands still)
    n = len(g.o)
    p, G = g.palm('Right')
    d = unit(c + UP * (h + .02) - p + np.array([.10, 0, .10]))
    g.rod('straw', p - d * .16, p + d * .20, .0046, .0034, 5)
    return g.bound({'RightHand': 1}, n)


def _slate(g):
    """a board on the forearm with a sheet on it, and the pen"""
    p, G = g.palm('Left')
    W, R = hand_frame(g.c, 'Left')
    n = unit(g.A[JX['LeftHand']] @ R[:, 0])
    u = unit(np.array([1.0, 0, 0]) - n * n[0])
    v = np.cross(u, n) * (1 if np.cross(u, n)[2] > 0 else -1)
    c = p + n * .004 + u * .030 - v * .015
    g.box('wood', c, u * .150, v * .112, n * .005)
    g.box('paper', c + n * .0066 - v * .004, u * .128, v * .092, n * .0012)
    g.rod('iron', c + n * .010 + u * .10 + v * .098, c + n * .010 - u * .10 + v * .098, .0035, .0035, 5)      # (what holds the sheet)
    g.bound({'LeftHand': 1})
    k = len(g.o)
    q, H = g.palm('Right')
    d = unit(H[:, 1] if H[1, 1] < 0 else -H[:, 1])
    e = q + H[:, 2] * .035
    g.rod('straw', e - d * .115, e + d * .062, .0042, .0034, 6)
    return g.bound({'RightHand': 1}, k)


def _cord(g):
    """the reckoning of a store: a thick cord, and from it seven thin ones in their colours, with their knots"""
    p, G = g.palm('Left')
    q, H = g.palm('Right')
    y = unit(G[:, 1] * [1, .25, 1])
    a, b = p - y * .085, p + y * .085
    g.rod('sash', a, b, .0060, .0060, 7)
    g.rod('sash', a, a - UP * .10 - y * .02, .0052, .0040, 6)
    rng = np.random.default_rng(11)
    for i in range(7):
        o = a + (b - a) * ((i + .5) / 7) + np.array([0, 0, .004 * (i % 2)])
        L = .44 + .16 * rng.random()
        d = unit(np.array([.045 * (rng.random() - .5), -1.0, .05 * (rng.random() - .5)]))
        slot = ('sash', 'linen', 'mantle', 'linen', 'trim', 'straw', 'linen')[i]
        g.rod(slot, o, o + d * L, .0030, .0024, 5)
        h = .10 + .05 * rng.random()
        while h < L - .04:
            for m in range(int(rng.integers(1, 4))):
                g.lathe(slot, [(.0028, -.0075), (.0064, -.0035), (.0064, .0035), (.0028, .0075)], 7, o + d * (h + .014 * m), d)
            h += .105 + .03 * rng.random()
    return g.bound({'LeftHand': 1})


def _sewing(g):
    """a breadth of cloth from the left hand down over the knees, and the needle's thread"""
    p, G = g.palm('Left')
    q, H = g.palm('Right')
    kn = (g.at('LeftLeg') + g.at('RightLeg')) / 2
    hp = (g.at('LeftUpLeg') + g.at('RightUpLeg')) / 2
    top = np.array([p[0] - .075, p[1] - .012, p[2]])
    lap = hp * .45 + kn * .55 + UP * .092
    prof = [top, top - UP * .045 + np.array([0, 0, .004]), lap + UP * .075 + np.array([0, 0, -.065]), lap + UP * .012 + np.array([0, 0, -.02]), lap + np.array([0, 0, .06]), kn + UP * .086 + np.array([0, 0, .02]),
            kn + UP * .045 + np.array([0, 0, .088]), kn - UP * .06 + np.array([0, 0, .108]), kn - UP * .17 + np.array([0, 0, .104])]
    prof = np.array(prof)
    l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(prof, axis=0), axis=1))])
    v = np.linspace(0, l[-1], 19)
    C = np.stack([np.interp(v, l, prof[:, i]) for i in range(3)], 1)
    C[1:-1] = (C[:-2] + 2 * C[1:-1] + C[2:]) / 4
    wide = np.interp(v / l[-1], [0, .22, .45, 1], [.105, .170, .235, .245])
    u = np.linspace(-1, 1, 15)
    P = np.array([[C[i] + np.array([wide[i] * a, -.018 * abs(a) ** 3 * (i > 4) + .006 * math.sin(a * 9 + i * .7) * (1 - .4 * abs(a)), .006 * math.cos(a * 7 + i * .5)]) for a in u] for i in range(len(v))])
    U = np.stack([np.broadcast_to(u * .24, P.shape[:2]), np.broadcast_to(v[:, None], P.shape[:2])], -1)
    f = sheet('mantle', P, U, headed(P.shape[0] * P.shape[1]), closed=False)
    if (f.N[:, 1].sum() + f.N[:, 2].sum()) < 0:
        f.N, f.T = -f.N, f.T[:, ::-1]
    g.o.append(f)
    g.bound({'Hips': 1})
    n = len(g.o)
    e = q + H[:, 2] * .030
    g.rod('iron', e, e + unit(H[:, 2] + .3 * H[:, 0]) * .055, .0011, .0008, 4)
    return g.bound({'RightHand': 1}, n)


def _jug_and_rag(g):
    """a little silver ewer held by its neck, and in the other hand a rag with whiting on it"""
    p, G = g.palm('Right')
    d = unit(G[:, 1])
    rng = np.random.default_rng(6)
    for j in range(3):
        a = p + (rng.random(3) - .5) * .03
        g.lathe('paper', [(0, -.055), (.030, -.040), (.042, -.010), (.036, .022), (.022, .046), (0, .052)], 9, a, unit(d + (rng.random(3) - .5) * .9), .6)
    g.bound({'RightHand': 1})
    n = len(g.o)
    q, H = g.palm('Left')
    u = unit(UP + H[:, 0] * .25)
    c = q - u * .150
    g.lathe('iron', [(0, 0), (.036, 0), (.038, .008), (.022, .018), (.030, .034), (.050, .060), (.054, .085), (.044, .112), (.022, .134), (.016, .152), (.019, .172), (.026, .184), (.022, .184), (0, .170)], 16, c, u)
    f = unit(np.cross(u, H[:, 0]))
    g.rod('iron', c + u * .078 + f * .046, c + u * .165 + f * .092, .0085, .0050, 7)
    return g.bound({'LeftHand': 1}, n)


# the thing: (how it is made, the movement and the second in which it is put into the hand)
THINGS = {
    'spear': (_spear, 'spear', 1.0), 'staff': (lambda g: _spear(g, True), 'spear', 1.0), 'broom': (_broom, 'sweep', .4), 'ladle': (_ladle, 'stir', .5),
    'lamp': (_lamp, 'lamp', .5), 'jug': (_jug, 'water', 1.9), 'book': (_book, 'read', 1.0), 'pen': (_pen, 'write', .5), 'cup': (_cup, 'sitdrink', 1.0),
    'tray': (_tray, 'tray', .5), 'sack': (_sack, 'sack', .3), 'basket': (_basket, 'basket', .3), 'wheel': (_wheel, 'kora', .5), 'scroll': (_scroll, 'give', 1.6),
    'ewer': (_jug_and_rag, 'rub', 1.0), 'beater': (_beater, 'beat', .1), 'ash': (_ash, 'strike', .1), 'astrolabe': (_astrolabe, 'sight', 1.0), 'brush': (_brush, 'paint', 1.0),
    'scrubber': (_scrubber, 'scour', .5), 'wiper': (_wiper, 'tend', .3), 'mending': (_mending, 'patch', 1.0), 'slate': (_slate, 'jot', 1.0), 'cord': (_cord, 'tally', .5), 'sewing': (_sewing, 'sew', .15),
}


def quilt(t, A, T, lod=0):
    """what a sleeper lies under: a cover let fall over the body as it lies, from the shoulders to past the feet, over the bed's edges"""
    b = t.b
    V = np.einsum('vab,vb->va', np.einsum('vj,jab->vab', b.D, A), b.P) + b.D @ T
    chin = A[JX['Neck']] @ b.j('Neck') + T[JX['Neck']]
    foot = (A[JX['LeftFoot']] @ b.j('LeftToeBase') + T[JX['LeftFoot']] + A[JX['RightFoot']] @ b.j('RightToeBase') + T[JX['RightFoot']]) / 2
    ax = unit((foot - chin) * [1, 0, 1])
    sd = np.array([ax[2], 0, -ax[0]])
    m = (V - chin) @ np.stack([sd, UP, ax], 1)
    L, W = float(np.linalg.norm((foot - chin) * [1, 0, 1])) + .30, .50
    nx, nz = ((34, 52), (18, 26), (8, 10))[lod]
    x, z = np.linspace(-W, W, nx + 1), np.linspace(-.02, L, nz + 1)
    up = np.linspace(-.125, -.02, (7, 4, 2)[lod])[:-1]      # (and on over the throat, down to the pillow at either hand of it: he is covered to the chin)
    z = np.concatenate([up, z])
    X, Z = np.meshgrid(x, z)
    q = cKDTree(m[:, [0, 2]])
    H = np.full(X.shape, -9.0)
    bed = V[:, 1].min()
    for i, js in enumerate(q.query_ball_point(np.stack([X.ravel(), Z.ravel()], 1), .075)):
        if js:
            H.flat[i] = m[js, 1].max() + chin[1] - bed
    H = np.where(H > 0, H + .035, .030)
    # cloth spans what lies hollow
    for s0, s1 in ((2.4, 2.4), (1.6, 1.6)) if lod == 0 else ((1.2, 1.2),):
        H = np.maximum(gaussian_filter(H, (s0 * nz / 52, s1 * nx / 34), mode='nearest'), H * .55 + .45 * gaussian_filter(H, (s0 * nz / 52, s1 * nx / 34), mode='nearest'))
    H = gaussian_filter(H, (1.0 * nz / 52, 1.0 * nx / 34), mode='nearest')
    g = np.random.default_rng(4)
    for _ in range(9):
        a, k, f = g.uniform(-.9, .9), g.uniform(9, 24), g.uniform(0, TAU)
        H += .0035 * np.sin((X * math.cos(a) + Z * math.sin(a)) * k + f + 1.4 * np.sin(Z * 5 + f))
    # the head's end turned back, thick; and from there down to the pillow, close about the throat
    k = len(up)
    rest = .020 + .110 * np.exp(-(X[0] / .085) ** 4)
    for i in range(k):
        s = sm(0, 1, (k - i) / k)
        H[i] = H[k] * (1 - s) + np.minimum(rest, H[k]) * s
    H += .030 * np.exp(-((Z - .05) / .055) ** 2)
    e = sm(W - .06, W, np.abs(X))
    H = H * (1 - e) + (H - .16) * e
    X = X + np.sign(X) * .012 * e
    P = chin * [1, 0, 1] + X[..., None] * sd + Z[..., None] * ax + (bed + H)[..., None] * UP
    f = sheet('quilt', P, np.stack([X, Z], -1), headed(P.shape[0] * P.shape[1], 'Hips'), closed=False)
    if f.N[:, 1].sum() < 0:
        f.N, f.T = -f.N, f.T[:, ::-1]
    w = f.P @ ax - chin @ ax
    j = JX['Hips']
    f.ao = 1 - .25 * sm(.10, .0, w)
    f.P, f.N = (f.P - T[j]) @ A[j], f.N @ A[j]
    return [f]


# ------------------------------------------------------------------------------------------------------------- the stuffs
# (name, picture in core/materials, metres of it, how rough, metal, how much light catches in its nap, how deep its weave, 0 dyed as one likes /
# 1 has colours of its own / 2 the figure in it is gold)
CLOTHS = [
    ('wool', 'library/cloth.wool.fulled', .30, .95, 0, .45, 1.0, 0), ('felt', 'library/cloth.felt.boiled', .45, .97, 0, .50, .8, 0),
    ('muslin', 'library/cloth.cotton.muslin', .24, .90, 0, .20, .8, 0), ('linen', 'library/cloth.linen.sea', .30, .92, 0, .15, .8, 0),
    ('silk', 'library/cloth.silk.slub', .30, .46, 0, .35, .6, 0), ('velvet', 'library/cloth.velvet', .80, .88, 0, 1.0, .5, 0),
    ('ribbed', 'library/cloth.velvet.cut', .40, .85, 0, .8, .9, 0), ('damask', 'library/cloth.bazin.damask', .36, .55, 0, .30, .7, 0),
    ('brocade', 'library/cloth.brocade.damask', .34, .60, 0, .25, .9, 2), ('figured', 'library/cloth.brocade.damask', .30, .62, 0, .25, .8, 0),
    ('wheels', 'patterns/xanadu/khalat-wheel-brocade', .42, .62, 0, .20, .8, 1), ('scrolls', 'patterns/voth/damask-purple-gold', .40, .60, 0, .20, .8, 1),
    ('awayo', 'patterns/reedlake/awayo', .62, .93, 0, .25, .9, 1), ('kilim', 'patterns/common/kilim-banded-brown', .80, .95, 0, .25, .9, 1),
    ('quilted', 'library/cloth.quilted.channel', .42, .92, 0, .25, 1.2, 0), ('sable', 'library/fur.sable.sheared', .34, .90, 0, .9, 1.2, 0),
    ('astrakhan', 'library/fur.astrakhan', .16, .85, 0, .6, 1.4, 0), ('mail', 'library/armor.mail.hamata', .12, .42, .85, .0, 1.4, 0),
    ('lamellar', 'library/armor.lamellar.iron', .34, .40, .80, .0, 1.4, 0), ('mirrored', 'patterns/xanadu/chahar-aina-damascened', .42, .42, .55, .0, 1.0, 1),
    ('leather', 'library/leather.buckskin', .50, .62, 0, .10, 1.0, 0), ('hair', 'library/hair.crest', .20, .55, 0, .15, 1.0, 0),
    ('straw', 'library/straw.plaited', .16, .85, 0, .05, 1.2, 0), ('wood', 'library/wood.timber', .40, .60, 0, .0, .6, 0), ('plain', None, 1.0, .60, 0, .0, .0, 0),
    ('metal', None, 1.0, .32, 1.0, .0, .0, 0), ('steel', 'library/leather.buckskin', .60, .52, .80, .0, .5, 0),
    ('cloudred', 'own/cloud.red', .52, .50, 0, .28, .6, 1), ('cloudgold', 'own/cloud.gold', .52, .50, 0, .28, .6, 1), ('cloudblue', 'own/cloud.blue', .52, .50, 0, .28, .6, 1),
    ('cloudgreen', 'own/cloud.green', .52, .50, 0, .28, .6, 1), ('reedplum', 'own/reed.plum', .46, .48, 0, .28, .5, 1), ('reedmadder', 'own/reed.madder', .46, .48, 0, .28, .5, 1),
    ('reedsea', 'own/reed.sea', .46, .48, 0, .28, .5, 1), ('mosaic', 'patterns/xanadu/xanadu-mosaic-brocade', .40, .60, 0, .22, .8, 1),
]


CREASES = dict(wool=.75, felt=.40, muslin=1.0, linen=1.0, silk=1.0, velvet=.6, ribbed=.35, damask=.85, brocade=.6, figured=.8, wheels=.7, scrolls=.7, awayo=.6, kilim=.45, quilted=.45, sable=.25,
               astrakhan=.2, mail=.35, lamellar=.0, mirrored=.10, leather=.40,
               cloudred=.9, cloudgold=.9, cloudblue=.9, cloudgreen=.9, reedplum=.9, reedmadder=.9, reedsea=.9, mosaic=.7)


def creases(kind, px=512, seed=11):
    """what cloth remembers of being worn, a metre square (kind 1: half a metre, for sleeves), joined at every edge: ridges along short bent lines, sharp on one side and
    soft on the other. As a normal; in blue what lies in their shade"""
    g = np.random.default_rng(seed + kind)
    y, x = np.mgrid[0:px, 0:px] / px
    H = np.zeros((px, px))
    for _ in range((120, 95)[kind]):
        L = g.uniform(.14, .55) if kind == 0 else g.uniform(.25, .80)
        a = math.pi / 2 + g.normal(0, .30) if kind == 0 else g.normal(0, .42)
        w = g.uniform(.009, .024) if kind == 0 else g.uniform(.016, .040)
        dx, dy = (x - g.uniform() + .5) % 1 - .5, (y - g.uniform() + .5) % 1 - .5
        s = (dx * math.cos(a) + dy * math.sin(a)) / L
        t = -dx * math.sin(a) + dy * math.cos(a) - g.normal(0, .5) * L * s * s - g.normal(0, .35) * L * s ** 3
        soft = g.choice((-1, 1))
        H += g.uniform(.35, .95) * w * np.clip(1 - (2 * s) ** 2, 0, 1) ** 1.3 * np.where(t * soft > 0, np.exp(-(t / (w * 1.5)) ** 2), np.exp(-(t / (w * .55)) ** 2))
    H = gaussian_filter(H, 1.6, mode='wrap')
    dy, dx = ((np.roll(H, -1, k) - np.roll(H, 1, k)) * px / 2 for k in (0, 1))
    n = unit(np.stack([-dx, dy, np.full_like(H, 1.0)], -1))
    deep = gaussian_filter(H, 9, mode='wrap') - H
    n[..., 2] = np.clip(1 - 2 * np.clip(deep / .008, 0, 1), -1, 1)
    return (np.clip(n * .5 + .5, 0, 1) * 255 + .5).astype(np.uint8)


def cloths(px=512):
    """one tall picture of all stuffs, one of all weaves: a square each"""
    A, W = Image.new('RGB', (px, px * len(CLOTHS)), (188, 188, 188)), Image.new('RGB', (px, px * (len(CLOTHS) + 2)), (128, 128, 255))
    for k in (0, 1):
        W.paste(Image.fromarray(creases(k, px)), (0, px * (len(CLOTHS) + k)))
    for i, q in enumerate(CLOTHS):
        if q[1] is None:
            continue
        if q[1].startswith('own/'):      # (off the vale's own looms: tools/make_silk.py; its weave is the slub silk's)
            A.paste(Image.fromarray((srgb(woven(q[1][4:], px)) * 255 + .5).astype(np.uint8)), (0, px * i))
            W.paste(Image.open(os.path.join(ROOT, 'core', 'materials', 'library', 'cloth.silk.slub', 'normal.jpg')).convert('RGB').resize((px, px), Image.LANCZOS), (0, px * i))
            continue
        d = os.path.join(ROOT, 'core', 'materials', *q[1].split('/'))
        im = np.asarray(Image.open(os.path.join(d, 'albedo.jpg')).convert('RGB').resize((px, px), Image.LANCZOS), float) / 255
        L = linear(im)
        if q[7] != 1:
            g = L @ [.2126, .7152, .0722]
            L = np.repeat((g / g.mean() * .5)[..., None], 3, 2)
        elif q[7] == 1:
            # colours of the dyer's, not of the paint box: a little less of each
            g = (L @ [.2126, .7152, .0722])[..., None]
            L = (g + (L - g) * .74) * .82
        A.paste(Image.fromarray((srgb(np.clip(L, 0, 1)) * 255 + .5).astype(np.uint8)), (0, px * i))
        n = os.path.join(d, 'normal.jpg')
        if os.path.exists(n) and os.path.getsize(n) > 1000:
            W.paste(Image.open(n).convert('RGB').resize((px, px), Image.LANCZOS), (0, px * i))
        else:
            # (none was given: a fine one from the picture's own light and dark)
            g = gaussian_filter(np.asarray(Image.open(os.path.join(d, 'albedo.jpg')).convert('L').resize((px, px), Image.LANCZOS), float) / 255, .6, mode='wrap')
            y, x = (np.roll(g, -1, k) - np.roll(g, 1, k) for k in (0, 1))
            v = unit(np.stack([-x * 3, y * 3, np.ones_like(g)], -1))
            W.paste(Image.fromarray(((v * .5 + .5) * 255 + .5).astype(np.uint8)), (0, px * i))
    A.save(os.path.join(OUT, 'cloth.jpg'), quality=86, subsampling=0)
    W.save(os.path.join(OUT, 'weave.jpg'), quality=84)


# ----------------------------------------------------------------------------------------------------------- what is written
def slots():
    return ['skin', 'face', 'hair', 'robe', 'trim', 'under', 'shirt', 'lining', 'sash', 'coat', 'fur', 'apron', 'edge', 'mantle', 'plate', 'leather', 'boots', 'trousers', 'hat', 'band',
            'mail', 'metal', 'veil', 'wood', 'iron', 'brass', 'copper', 'clay', 'paper', 'straw', 'linen', 'sacking', 'food', 'hairy', 'glow', 'quilt']


def quats(M):
    """rotations as quaternions (x, y, z, w)"""
    t = np.stack([1 + M[..., 0, 0] - M[..., 1, 1] - M[..., 2, 2], 1 - M[..., 0, 0] + M[..., 1, 1] - M[..., 2, 2],
                  1 - M[..., 0, 0] - M[..., 1, 1] + M[..., 2, 2], 1 + M[..., 0, 0] + M[..., 1, 1] + M[..., 2, 2]], -1)
    k = t.argmax(-1)
    d = lambda i, j, g: M[..., i, j] + g * M[..., j, i]
    c = np.stack([np.stack([t[..., 0], d(1, 0, 1), d(2, 0, 1), d(2, 1, -1)], -1), np.stack([d(1, 0, 1), t[..., 1], d(2, 1, 1), d(0, 2, -1)], -1),
                  np.stack([d(2, 0, 1), d(2, 1, 1), t[..., 2], d(1, 0, -1)], -1), np.stack([d(2, 1, -1), d(0, 2, -1), d(1, 0, -1), t[..., 3]], -1)], -2)
    return unit(np.take_along_axis(c, k[..., None, None], -2)[..., 0, :])


WIDE = len(JOINTS) * 2 + (Cage.R + 2) * Cage.K


def rows(t, A, T, k):
    """a movement as rows of texels: per joint its turn and where it is (a metre off the ground is nought), then the net with a row more at
    each end"""
    F = len(A)
    q = quats(A)
    for f in range(1, F):
        q[f] *= np.where((q[f] * q[f - 1]).sum(-1) < 0, -1, 1)[:, None]
    o = np.zeros((F, WIDE, 4))
    J = np.array([t.b.j(n) for n in JOINTS])
    o[:, 0:44:2] = q
    o[:, 1:44:2, :3] = np.einsum('fjab,jb->fja', A, J) + T - [0, 1, 0]
    G = np.stack([t.cage.ghosts(x) for x in k])
    o[:, 44:, :3] = G.reshape(F, -1, 3) - [0, 1, 0]
    # (steps too fine to see only make the file longer)
    o[:, 44:] = np.round(o[:, 44:] * 4096) / 4096
    return o.astype(np.float16)


def _one(a):
    """one movement of one body (a process of its own)"""
    b, name = a
    t = body(b)
    if not hasattr(t.b, 'drape_' + b):
        setattr(t.b, 'drape_' + b, Drape(t.cage))
    A, T, k, loop, went, fps = move(t, getattr(t.b, 'drape_' + b), name)
    n = len(A)
    secs = (n - 1) / FPS
    m = max(2, int(round(secs * fps)) + 1)
    if m < n:
        i = np.linspace(0, n - 1, m)
        lo = np.minimum(np.floor(i).astype(int), n - 2)
        f = (i - lo)
        mix = lambda X: X[lo] * (1 - f.reshape(-1, *[1] * (X.ndim - 1))) + X[lo + 1] * f.reshape(-1, *[1] * (X.ndim - 1))
        U, _, V = np.linalg.svd(mix(A))
        A, T, k = U @ V, mix(T), mix(k)
    # where one sits, and where the feet are: for the seats
    hip = float(T[0][0][1] + (A[0][0] @ t.b.j('Hips'))[1])
    z = [float((A[0][JX[q]] @ t.b.j(q) + T[0][JX[q]])[2]) for q in ('Hips', 'LeftFoot')]
    d = dict(rows=len(A), secs=round(secs, 4), loop=loop, went=round(went, 4), hip=round(hip, 3), z=[round(q, 3) for q in z])
    if 'pole' in MOVES[name]:
        d['pole'] = [round(float(q), 3) for q in np.interp(np.linspace(0, n - 1, len(A)), np.arange(n), t.pole)]
    return b, name, rows(t, A, T, k), d


_bodies = {}
FAT = [(.60, .05), (.80, .13), (1.00, .19), (1.15, .20), (1.30, .13), (1.42, .06), (1.52, .015)]
SULTAN = ('stand', 'wait', 'sit', 'sittalk', 'sitdrink', 'cross', 'sleep', 'talk', 'walk')


def body(b, lod=0):
    """a tailor for the man, the woman or the Sultan"""
    if (b, lod) not in _bodies:
        n = {'m': ('male', 'base_m'), 'f': ('female', 'base_f'), 's': ('male', 'base_m')}[b]
        if b not in _bodies:
            _bodies[b] = Body(canon('mpfb_' + n[0]), n[1])
        r = _bodies[b]
        t = Tailor(r, lod, FAT if b == 's' else None)
        if lod == 0:
            r.tailor, r.skull = t, Skull(r)
            r.c.skull_top, r.c.skull_z = r.skull.top, r.skull.zc
        _bodies[b, lod] = t
    return _bodies[b, lod]


# where the eyes are in each donor's face, in the pose the heads were made in: [middle x, y, half its width, half its height] in centimetres, of the one at -x and the one at +x (read off
# the faces drawn from the front). The donors look about them in every picture; whoever sleeps has their lids drawn over by the shader (cd_folk.gdshader, `eyes`)
EYES = {
    'm': {'bald': ((-4.15, 178.72, 1.70, .78), (3.05, 178.80, 1.70, .78)), 'bronze': ((-4.50, 178.10, 1.65, .86), (3.10, 178.20, 1.65, .86)),
          'scout': ((-4.25, 177.67, 1.65, .82), (3.15, 177.67, 1.70, .82)), 'bone': ((-4.40, 177.80, 1.68, .88), (2.42, 178.15, 1.68, .88))},
    'f': {'f_scout': ((-3.45, 154.40, 1.75, 1.0), (3.80, 154.30, 2.05, 1.0)), 'f_bronze': ((-4.30, 154.55, 2.30, 1.08), (3.95, 154.90, 2.38, 1.12)),
          'f_bone': ((-3.70, 153.65, 1.62, 1.0), (3.30, 153.45, 1.62, 1.0))},
    's': {'bone': ((-4.42, 177.80, 1.72, .88), (2.45, 178.15, 1.72, .88))},
}


def eyes(layer):
    """for each body eighteen of them: two for every layer of the skins' picture (nothing where it is no face)"""
    out = {}
    for b, d in EYES.items():
        q = [[0, 0, 1, 1]] * (2 * len(layer))
        for nm, two in d.items():
            for e in (0, 1):
                q[2 * layer[nm] + e] = [round(x / 100, 5) for x in two[e]]
        out[b] = q
    return out


def write_moves(only=None):
    import multiprocessing as mpc
    J = [(b, m) for b in ('m', 'f') for m in MOVES] + [('s', m) for m in SULTAN]
    J.sort(key=lambda j: -len(MOVES[j[1]][0]))
    got = {}
    if only:      # (the others stay as they were written)
        old = json.load(open(os.path.join(OUT, 'folk.json'), encoding='utf-8'))['moves']
        for b in 'mfs':
            raw = open(os.path.join(OUT, 'moves_%s.bin' % b), 'rb').read()
            w, h, _ = struct.unpack('<iii', raw[:12])
            X = np.frombuffer(zlib.decompress(raw[12:]), '<f2').reshape(h, w, 4)
            for m, d in old[b].items():
                if m in MOVES and m not in only:
                    got[b, m] = (X[d['row']:d['row'] + d['rows']], {k: v for k, v in d.items() if k != 'row'})
        J = [j for j in J if j not in got]
    with mpc.Pool(4) as pool:
        for b, m, R, d in pool.imap_unordered(_one, J, chunksize=1):
            got[b, m] = (R, d)
    out = {}
    for b in 'mfs':
        at, L = 0, []
        out[b] = {}
        for m in MOVES:
            if (b, m) in got:
                R, d = got[b, m]
                out[b][m] = dict(d, row=at)
                at += len(R)
                L.append(R)
        raw = np.concatenate(L).astype('<f2').tobytes()
        z = zlib.compress(raw, 9)
        open(os.path.join(OUT, 'moves_%s.bin' % b), 'wb').write(struct.pack('<iii', WIDE, at, len(raw)) + z)
        print(b, at, 'rows', len(raw), '->', len(z))
    return out


def top4(D):
    i = np.argsort(-D, 1)[:, :4]
    w = np.take_along_axis(D, i, 1)
    w = np.maximum(w, 0) / np.maximum(w.sum(1, keepdims=True), 1e-6)
    q = np.floor(w * 255 + .5).astype(int)
    q[:, 0] += 255 - q.sum(1)
    return i.astype(np.uint8), np.clip(q, 0, 255).astype(np.uint8)


def blob(surfs, layer, cage=True):
    """the arrays of a piece, one after another, as Godot wants them; numbers rounded to what is seen, so that they pack small"""
    S = slots()
    n = np.cumsum([0] + [len(o.P) for o in surfs])
    r = lambda x, k: np.round(np.asarray(x) * k) / k
    P, N = np.concatenate([o.P for o in surfs]), np.concatenate([o.N for o in surfs])
    UV = np.concatenate([o.UV for o in surfs])
    U2 = np.concatenate([np.repeat([[S.index(o.slot), layer.get(getattr(o, 'leaf', o.src.name), 0) if getattr(o, 'src', None) else getattr(o, 'fold', 2)]], len(o.P), 0) for o in surfs])
    own = lambda o: srgb(np.clip(o.col, 0, 1)) if o.col is not None else np.stack([o.hair if hasattr(o, 'hair') else np.zeros(len(o.P)), 1 - (o.paint if hasattr(o, 'paint') else np.zeros(len(o.P))), np.ones(len(o.P))], 1)
    C = np.concatenate([np.concatenate([own(o), np.clip(o.ao, 0, 1)[:, None]], 1) for o in surfs])
    I, W = top4(np.concatenate([o.D for o in surfs]))
    T = np.concatenate([o.T + n[i] for i, o in enumerate(surfs)])[:, ::-1]                # (clockwise is outside here)
    skirt = any(o.C is not None for o in surfs)
    a = [r(P, 8192).astype('<f4'), r(unit(N), 512).astype('<f4'), r(UV, 8192).astype('<f4'), U2.astype('<f4'), r(C, 256).astype('<f4'), I, W]
    if skirt:
        K = np.concatenate([np.zeros((len(o.P), 9)) if o.C is None else o.C for o in surfs])
        m = unit(K[:, 6:9])
        s = np.abs(m).sum(1) + 1e-9
        m = m / s[:, None]
        f = np.where(m[:, 2:3] < 0, (1 - np.abs(m[:, [1, 0]])) * np.where(m[:, :2] >= 0, 1, -1), m[:, :2])
        a += [np.concatenate([r(K[:, :2], 1024), r(K[:, 2:3], 256), r(f[:, :1], 512)], 1).astype('<f4'), np.concatenate([r(K[:, 3:6], 8192), r(f[:, 1:], 512)], 1).astype('<f4')]
    a.append(T.astype('<i4'))
    return b''.join(np.ascontiguousarray(x).tobytes() for x in a), len(P), len(T) * 3, skirt


def write_some(J, some):
    """these garments alone, written behind what there is (--some=vest,shift: to look at a cut within a minute; the old ones stay in the file until all is made anew)"""
    data = open(os.path.join(OUT, 'pieces.bin'), 'rb').read()
    index, at = J['pieces'], len(data)
    data = [data]
    for b in ('m', 'f', 's'):
        for lod in (0, 1, 2):
            for k, v in wardrobe(body(b, lod), some).items():
                key = '%s/%s/%d' % (b, k, lod)
                if key in index:
                    raw, nv, ni, skirt = blob(v, J['faces'])
                    z = zlib.compress(raw, 9)
                    index[key] = [at, len(z), len(raw), nv, ni, int(skirt)]
                    data.append(z)
                    at += len(z)
    open(os.path.join(OUT, 'pieces.bin'), 'wb').write(b''.join(data))
    print('some:', ' '.join(some))


def write_pieces(J=None):
    """every garment, hat, head and thing at three distances; the donors' skins as one tall picture. With `J`: only the heads, written behind
    what there is (--heads; the old ones stay in the file until all is made anew)"""
    index, data, at = {}, [], 0
    if J:
        index, data = J['pieces'], [open(os.path.join(OUT, 'pieces.bin'), 'rb').read()]
        at = len(data[0])
    import multiprocessing as mpc
    jobs = [hand_job(body(b).b, p, long, f) for b, f, L in (('m', 1.0, (False, True)), ('f', 1.0, (False, True)), ('s', 1.32, (False,))) for p in folk_hands.POSES for long in L if b != 's' or p != 'flat']
    if not J:
        with mpc.Pool(4) as pool:
            _raw_hands.update(zip(jobs, pool.map(_hand, jobs, chunksize=1)))
    layer = {'base_m': 0, 'base_f': 1}
    for d in FACES['male'][1:] + FACES['female'] + ('bald',):
        layer[d] = len(layer)
    skins = np.zeros((512 * len(layer), 1024, 3))

    def put(key, surfs):
        nonlocal at
        raw, nv, ni, skirt = blob(surfs, layer)
        z = zlib.compress(raw, 9)
        index[key] = [at, len(z), len(raw), nv, ni, int(skirt)]
        data.append(z)
        at += len(z)

    for b in ('m', 'f', 's'):
        t0 = body(b, 0)
        r = t0.b
        # (a whole body's picture is darker than its head and its throat, which are all that is seen of it; of the woman's only the throat)
        r.cheek = seen(r, r.UV[(r.D[:, JX['Head']] + r.D[:, JX['Neck']] > .35) & r.free & ((r.P[:, 1] < r.j('Neck')[1] + .080) | (b != 'f'))])
        nude = []                                      # what shows of the bald body: hands, forearms, throats
        for lod in (0, 1, 2) if not J else ():
            t = body(b, lod)
            W = wardrobe(t)
            if b == 's':
                W = {k: W[k] for k in ('coated', 'coat', 'boots', 'shirt', 'middle')}
            for h in (HOLDS if b != 's' else ('rest', 'right', 'clasp')):
                W['hands_' + h] = hands(t, h, False, 1.32 if b == 's' else 1.0)
                if b != 's':
                    W['arms_' + h] = hands(t, h, True)
            if lod == 0:
                pieces0 = W
            else:
                for k in W:
                    put('%s/%s/%d' % (b, k, lod), W[k])
            if b != 's':
                for k, v in hats(r.skull, lod).items():
                    if b == 'f' and k in ('veil', 'long'):
                        lift(t, v[1:], [o for g in ('robe', 'gown', 'maid', 'chuba', 'vest') for o in W[g] if o.slot != 'lining'])
                    put('%s/%s/%d' % (b, k, lod), v)
                if b == 'm':
                    put('m/short_beard/%d' % lod, [beard(r, lod=lod)])
                    put('m/beard/%d' % lod, [beard(r, .055, .014, lod=lod)])
                    put('m/long_beard/%d' % lod, [beard(r, .13, .016, lod=lod)])
        heads = {}
        for d in (FACES['male'] if b == 'm' else FACES['female'] if b == 'f' else ('bone',)):
            f = Face(r.c, d, r)
            if b == 's':
                fuller(f, r)
            q = [f.surf(False)], [f.surf(True)], f.throat(), []
            q[3].extend([f.scalp(q[0][0]), f.scalp(q[1][0], True)])
            if f.b is not r:
                f.b.cheek = seen(f.b, f.UV[(f.P[:, 2] > r.skull.zc + .05) & (f.P[:, 1] < r.skull.brow - .03)])
            else:
                for o in q[0] + q[1]:
                    o.leaf = 'bald'
            nude += q[2] + q[3][0] + q[3][1]
            heads[d] = q
        # far off, a head and a hand carry their colours in their corners (made while they still know the donor's own picture)
        for d, q in heads.items():
            for h in (0, 1):
                for lod, keep in ((1, 1000), (2, 160)):
                    put('%s/head_%s_%d/%d' % (b, d, h, lod), [far_head(q[h] + q[2] + q[3][h], keep, r)])
        for d, q in heads.items():
            if d != r.name and b != 's':
                im, sc = pack(q[0] + q[1])
                skins[512 * layer[d]:512 * layer[d] + 512] = im
                print(b, d, 'scale %.2f' % sc)
                bones[d] = (q[0][0].src.name, q)
            elif b == 's':
                # the same donor as among the men: the same places in the same picture
                relay(q[0] + q[1], bones[d][1][0] + bones[d][1][1])
        if b == 'm':
            im, sc = pack(heads['base_m'][0] + heads['base_m'][1])
            skins[512 * layer['bald']:512 * layer['bald'] + 512] = im
        if b != 's':
            im, sc = pack(nude)
            skins[512 * layer[r.name]:512 * layer[r.name] + 512] = im
            nudes[r.name] = nude
            print(b, 'body scale %.2f' % sc)
        else:
            relay(nude, nudes['base_m'])
        for k, v in pieces0.items() if not J else ():
            put('%s/%s/0' % (b, k), v)
        for d, q in heads.items():
            for h in (0, 1):
                put('%s/head_%s_%d/0' % (b, d, h), q[h] + q[2] + q[3][h])
        if J:
            continue
        # what they hold, and what they sleep under
        for k, (make, m, sec) in THINGS.items():
            if b == 's' and k != 'cup':
                continue
            A, T = in_hand(t0, m, sec)
            put('%s/%s/0' % (b, k), make(Thing(r.c, A, T, SIZE[r.name][0])))
        A, T, _ = frames(r.c, movement(r.c, 'sleep'), True)
        for lod in (0, 1, 2):
            put('%s/quilt/%d' % (b, lod), quilt(t0, A[0], T[0], lod))
    open(os.path.join(OUT, 'pieces.bin'), 'wb').write(b''.join(data))
    Image.fromarray((np.clip(skins, 0, 1) * 255 + .5).astype(np.uint8)).save(os.path.join(OUT, 'skins.jpg'), quality=90, subsampling=0)
    print(len(index), 'pieces', at, 'bytes')
    return index, layer


def add_things(J, names):
    """only these things to hold, put behind what is already there (--things=ewer): the clothes stay as they are"""
    p = os.path.join(OUT, 'pieces.bin')
    raw = bytearray(open(p, 'rb').read())
    for b in ('m', 'f', 's'):
        t = body(b, 0)
        r = t.b
        for k in names:
            make, m, sec = THINGS[k]
            if b == 's' and k != 'cup':
                continue
            A, T = in_hand(t, m, sec)
            one, nv, ni, skirt = blob(make(Thing(r.c, A, T, SIZE[r.name][0])), {'base_m': 0, 'base_f': 1})
            z = zlib.compress(one, 9)
            J['pieces']['%s/%s/0' % (b, k)] = [len(raw), len(z), len(one), nv, ni, int(skirt)]
            raw += z
            print('%s/%s/0: %d points, %d bytes' % (b, k, nv, len(z)))
    open(p, 'wb').write(raw)


bones, nudes = {}, {}


def relay(new, old):
    """surfaces cut from the same donor get the places in the packed picture that the others have"""
    U = np.concatenate([o.uv0 for o in old])
    V = np.concatenate([o.UV for o in old])
    t = cKDTree(U)
    for o in new:
        o.UV = V[t.query(o.UV)[1]]


def fuller(f, r):
    """the Sultan's face: the same head with more on it"""
    y = f.P[:, 1] - r.j('Neck')[1]
    k = 1 + (.13 * sm(.215, .130, y) + .02) * (1 - f.on)
    f.P[:, 0] *= k
    z = r.skull.zc
    f.P[:, 2] = z + (f.P[:, 2] - z) * (1 + .05 * sm(.17, .11, y) * (1 - f.on))


def young(P, eyes_):
    """a woman's piece as a child's: the head larger on its neck and the face low in it, short from the eyes to the chin, with round cheeks, hardly a nose, and eyes that are nearly
    grown already; the chest flat. (Everything where it is bound: a head turns about its joint, whatever its size)"""
    P = np.array(P, float)
    x, y, z = P[:, 0].copy(), P[:, 1].copy(), P[:, 2].copy()
    G = lambda t, m, s: np.exp(-((t - m) / s) ** 2)
    EY = (eyes_[0][1] + eyes_[1][1]) / 2                             # the level of the eyes
    up = sm(1.385, 1.445, y)                                        # how much a thing is of the head
    front = sm(-.01, .035, z) * up
    # the chest
    k = 1 - .40 * sm(1.015, 1.075, y) * (1 - sm(1.22, 1.315, y)) * (1 - sm(.135, .185, abs(x)))
    z = np.where(z > .015, .015 + (z - .015) * k, z)
    # the throat
    n = 1 - .13 * sm(1.315, 1.36, y) * (1 - sm(1.42, 1.455, y)) * (1 - sm(.09, .13, abs(x)))
    x, z = x * n, -.004 + (z + .004) * n
    # nose, cheeks, brow, jaw
    z = z - .0085 * G(x, .5 * (eyes_[0][0] + eyes_[1][0]), .0125) * G(y, EY - .0385, .0135) * front
    z = z + .0045 * (G(x, .041, .019) + G(x, -.041, .019)) * G(y, EY - .046, .020) * front
    z = z + .0050 * G(y, EY + .050, .028) * G(x, 0, .055) * front
    x = x * (1 + (.045 * G(y, EY - .050, .022) + .16 * G(y, EY - .096, .026)) * sm(-.03, .03, z) * up)
    z = z - .0060 * G(y, EY - .112, .016) * G(x, 0, .030) * front
    # the eyes: larger, each about its own middle
    for (cx, cy, hw, hh) in eyes_:
        d = np.exp(-(((x - cx) / .0205) ** 2 + ((y - cy) / .0170) ** 2)) * front * .20
        x, y = cx + (x - cx) * (1 + d), cy + (y - cy) * (1 + d)
    # from the eyes down it is shorter, from the eyes up higher; the brows are drawn together to a thin line
    below = np.minimum(y - EY, 0)
    above = np.maximum(y - EY, 0)
    y = np.where(up > 0, y - up * below * .175 + up * above * .055, y)
    y = y - .0032 * front * np.tanh((y - (EY + .0255)) / .006) * G(y, EY + .0255, .011)
    # and the whole of it, about the neck
    s = 1 + .19 * up
    return np.stack([x * s, 1.398 + (y - 1.398) * s, -.004 + (z + .004) * s], 1)


def children(J):
    """what a child of the house is drawn with (body "c"), out of the women's pieces; written behind the others. Movements, net and joints are the women's"""
    raw = open(os.path.join(OUT, 'pieces.bin'), 'rb').read()
    I = J['pieces']
    keep = {k: v for k, v in I.items() if not k.startswith('c/')}
    end = max(v[0] + v[1] for v in keep.values())
    data, at = [raw[:end]], end
    mean = [[-.0378, 1.5420, .018, .010], [.0368, 1.5420, .018, .010]]
    want = [k for k in keep if k.startswith('f/') and (k.split('/')[1] in tuple(COSTUMES['chuba']) + ('cap', 'kerchief', 'long') or k.startswith('f/head_f_'))]
    for k in want:
        q = keep[k]
        b = bytearray(zlib.decompress(raw[q[0]:q[0] + q[1]]))
        n = q[3]
        P = np.frombuffer(bytes(b[:n * 12]), '<f4').reshape(-1, 3).astype(float)
        N = unit(np.frombuffer(bytes(b[n * 12:n * 24]), '<f4').reshape(-1, 3).astype(float) + 1e-9)
        nm = k.split('/')[1]
        e = mean
        if nm.startswith('head_'):
            l = J['faces'][nm[5:-2]]
            e = J['eyes']['f'][2 * l:2 * l + 2]
        a = np.where(abs(N[:, 1:2]) < .9, [[0, 1.0, 0]], [[1.0, 0, 0]])
        t1 = unit(np.cross(a, N))
        t2 = np.cross(N, t1)
        h = 4e-4
        Q = young(P, e)
        M = np.cross(young(P + h * t1, e) - young(P - h * t1, e), young(P + h * t2, e) - young(P - h * t2, e))
        b[:n * 12] = (np.round(Q * 8192) / 8192).astype('<f4').tobytes()
        b[n * 12:n * 24] = (np.round(unit(M + 1e-12) * 512) / 512).astype('<f4').tobytes()
        if nm.startswith('head_') and k.endswith('/0'):      # nobody has painted their lips or drawn their brows: where to take the donor's back (COLOR.b, cd_folk.gdshader)
            C = np.frombuffer(bytes(b[n * 40:n * 56]), '<f4').reshape(-1, 4).copy()
            x, y, z = P.T
            EY = (e[0][1] + e[1][1]) / 2
            mx = (e[0][0] + e[1][0]) / 2
            fr = sm(.020, .045, z)
            lips = np.exp(-(((x - mx) / .026) ** 4 + ((y - (EY - .0715)) / .0125) ** 4)) * fr
            brow = np.exp(-((y - (EY + .0245)) / .0095) ** 4) * sm(.060, .050, abs(x - mx)) * fr
            C[:, 2] = 1 - np.clip(np.maximum(lips * .92, brow * .55), 0, 1)
            b[n * 40:n * 56] = (np.round(C * 256) / 256).astype('<f4').tobytes()
        z = zlib.compress(bytes(b), 9)
        keep['c' + k[1:]] = [at, len(z)] + q[2:]
        data.append(z)
        at += len(z)
    open(os.path.join(OUT, 'pieces.bin'), 'wb').write(b''.join(data))
    J['pieces'] = keep
    E_ = []
    for l in range(len(J['eyes']['f']) // 2):
        e = J['eyes']['f'][2 * l:2 * l + 2]
        for c in e:
            if c[:2] == [0, 0]:
                E_.append(c)
            else:
                q = young([[c[0], c[1], .055]], e)[0]
                E_.append([round(float(q[0]), 5), round(float(q[1]), 5), round(c[2] * 1.38, 5), round(c[3] * 1.38, 5)])
    J['eyes']['c'] = E_
    print('children:', len(want), 'pieces, +', (at - end) // 1024, 'KB')


def main(a):
    os.makedirs(OUT, exist_ok=True)
    p = os.path.join(OUT, 'folk.json')
    J = json.load(open(p, encoding='utf-8')) if os.path.exists(p) else {}
    every = not [q for q in a if q.startswith('--')]
    if every or '--cloth' in a:
        cloths()
    some = [q[8:].split(',') for q in a if q.startswith('--moves=')]      # (--moves=litter,yoke: only these)
    if every or some or '--moves' in a:
        J['moves'] = write_moves(some[0] if some else None)
    if every or '--dress' in a:
        J['pieces'], J['faces'] = write_pieces()
    elif '--heads' in a:
        J['pieces'], J['faces'] = write_pieces(J)
    one = [q[7:].split(',') for q in a if q.startswith('--some=')]
    if one:
        write_some(J, one[0])
    few = [q[9:].split(',') for q in a if q.startswith('--things=')]
    if few:
        add_things(J, few[0])
    J['eyes'] = eyes(J['faces'])
    children(J)
    J['joints'], J['slots'], J['wide'], J['net'] = JOINTS, slots(), WIDE, [Cage.K, Cage.R]
    J['bind'] = {b: [[round(float(x), 5) for x in body(b).b.j(n)] for n in JOINTS] for b in 'mfs'}
    J['costumes'], J['bare'], J['holding'] = COSTUMES, BARE, HOLDING
    J['cloths'] = [[q[0]] + list(q[2:]) + [CREASES.get(q[0], 0)] for q in CLOTHS]
    J['things'] = {k: v[1] for k, v in THINGS.items()}
    json.dump(J, open(p, 'w', encoding='utf-8', newline='\n'), separators=(',', ':'), ensure_ascii=False)


if __name__ == '__main__':
    main(sys.argv[1:])
