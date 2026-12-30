"""HANDS (2026-12-26). The borrowed bodies have no joints in their fingers, so all of them held their hands out like gloves on a rack. A hand here is bones with flesh
round them (a distance field), built in each of the ways the household holds one, and cut to the size of the wrist it goes on. Local axes: x out of the palm, y to the
side of the thumb, z from the wrist along the fingers; make_folk.py puts them on the skeleton."""
import math
import numpy as np

# flexion of a finger's three joints, thumb last (its three bones as directions)
POSES = {
    'rest': dict(Index=(16, 24, 12), Middle=(22, 30, 16), Ring=(27, 35, 19), Pinky=(30, 38, 22), splay=(3, 0, -3, -7), thumb=((.30, .46, .84), (.36, .20, .91), (.44, .02, .90))),
    'grip': dict(Index=(58, 78, 44), Middle=(62, 82, 46), Ring=(66, 82, 46), Pinky=(70, 78, 44), splay=(1, 0, -1, -2), thumb=((.62, .40, .68), (.80, -.04, .60), (.62, -.46, .64))),
    'flat': dict(Index=(2, 4, 3), Middle=(2, 4, 3), Ring=(3, 5, 3), Pinky=(4, 6, 4), splay=(1, 0, -1.5, -3), thumb=((.12, .44, .89), (.10, .16, .98), (.06, .00, 1.0))),
}
# the knuckle (x, y, z), the three bones, how thick
FINGERS = {
    'Index': ((-.001, .029, .090), (.043, .025, .021), 1.00), 'Middle': ((-.004, .009, .094), (.047, .029, .022), 1.02),
    'Ring': ((-.002, -.011, .089), (.043, .027, .022), .95), 'Pinky': ((.003, -.029, .079), (.034, .020, .019), .84),
}
unit = lambda v: np.asarray(v, float) / np.linalg.norm(v)


def cone(P, a, b, r0, r1):
    d = b - a
    t = np.clip(((P - a) @ d) / (d @ d), 0, 1)
    return np.linalg.norm(P - a - t[:, None] * d, axis=1) - (r0 + (r1 - r0) * t)


def egg(P, c, r):
    q = (P - c) / r
    k0, k1 = np.linalg.norm(q, axis=1), np.linalg.norm(q / r, axis=1)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-9)


def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


class Hand:
    def __init__(s, pose, size=1.0, slim=1.0, wrist=(.0195, .0275), arm=(0, 0, -1), up=.09, elbow=.040):
        """size: 1 for a hand of 19 cm; slim: how thick its fingers; wrist: half its depth and breadth; arm: the way to the elbow; up: how much of the
        forearm comes with it; elbow: how thick that has become"""
        s.k, s.up, s.wrist, s.arm, s.elbow = size, up, np.array(wrist), unit(arm), elbow
        q = POSES[pose]
        s.bones = []
        for i, (f, (o, L, w)) in enumerate(FINGERS.items()):
            a = math.radians(q['splay'][i])
            d0, p, th = np.array([0, math.sin(a), math.cos(a)]), np.array(o) * size, 0
            seg = []
            r = np.array([.0106, .0095, .0084, .0066]) * w * slim * size
            for j in range(3):
                th += math.radians(q[f][j])
                e = p + (math.cos(th) * d0 + math.sin(th) * np.array([1, 0, 0])) * L[j] * size
                seg.append((p, e, r[j], r[j + 1], -(math.cos(th) * np.array([1, 0, 0]) - math.sin(th) * d0)))
                p = e
            s.bones.append(seg)
        p, seg = np.array([.010, .021, .016]) * size, []
        for j, (v, l, r) in enumerate(zip(q['thumb'], (.044, .033, .025), ((.0150, .0122), (.0118, .0106), (.0104, .0076)))):
            e = p + unit(v) * l * size
            out = np.cross(unit(v), unit(np.cross(unit(v), [1, 0, 0])))
            seg.append((p, e, r[0] * slim * size, r[1] * slim * size, unit(np.array([-.5, .85, 0]) - unit(v) * (np.array([-.5, .85, 0]) @ unit(v)))))
            p = e
        s.thumb = seg

    def field(s, P):
        k = s.k
        w = s.wrist
        # the forearm: broader than deep at the wrist, round at the elbow
        t = np.clip((P @ s.arm) / max(s.up, .02), 0, 1.6)
        c = P - (P @ s.arm)[:, None] * s.arm
        side = unit(np.array([0, 1, 0]) - s.arm * s.arm[1])
        y = c @ side
        x = np.linalg.norm(c - y[:, None] * side, axis=1)
        g = np.clip(t * s.up / .17, 0, 1) ** .8
        rx, ry = w[0] + (s.elbow - w[0]) * g, w[1] + (s.elbow * 1.05 - w[1]) * g
        q = np.sqrt((x / rx) ** 2 + (y / ry) ** 2)
        fore = np.maximum((q - 1) * np.minimum(rx, ry), -(P @ s.arm) - .012 * k)
        fore = np.maximum(fore, (P @ s.arm) - s.up)
        palm = None
        for f, seg in zip(FINGERS, s.bones):
            o = seg[0][0]
            a = np.array([.001, o[1] * .52, .004 * k])
            d = cone(P, a, o, .0150 * k, .0122 * k)
            palm = d if palm is None else smin(palm, d, .012)
        palm = smin(palm, egg(P, np.array([.0125, .021, .036]) * k, np.array([.0145, .0155, .029]) * k), .008)
        palm = smin(palm, egg(P, np.array([.0100, -.021, .036]) * k, np.array([.0125, .0130, .032]) * k), .008)
        D = smin(palm, fore, .016)
        out = D
        for seg in s.bones + [s.thumb]:
            c = [cone(P, a, b, r0, r1) for a, b, r0, r1, _ in seg]
            out = np.minimum(out, smin(D, c[0], .007 if seg is not s.thumb else .010))
            out = np.minimum(out, smin(smin(c[0], c[1], .0035), c[2], .003))
        return out

    def colour(s, P, N):
        """what the skin does over bone, on the palm and under a nail, as factors of its own tone"""
        C = np.ones((len(P), 3))
        inside = np.clip(N[:, 0] * 1.4, 0, 1)[:, None]
        C *= 1 + inside * np.array([.05, .02, .03])
        for seg in s.bones + [s.thumb]:
            for j, (a, b, r0, r1, back) in enumerate(seg):
                q = np.exp(-(np.linalg.norm(P - a, axis=1) / (r0 * 1.05)) ** 2 * .7) * np.clip(N @ back, 0, 1)
                C *= 1 - q[:, None] * np.array([.10, .20, .20])
            a, b, r0, r1, back = seg[2]
            d = unit(b - a)
            t = ((P - a) @ d) / np.linalg.norm(b - a)
            near = np.linalg.norm(P - a - np.clip(t, 0, 1.2)[:, None] * (b - a), axis=1) < r0 * 1.5
            m = near * np.clip((N @ back - .55) / .12, 0, 1) * np.clip((t - .42) / .08, 0, 1) * np.clip((1.22 - t) / .08, 0, 1)
            C = C * (1 - m[:, None]) + m[:, None] * np.array([1.10, 1.02, 1.06])
        return C

    def mesh(s, keep, h=.0022):
        """places, normals, triangles (seen from outside counter-clockwise), colours, what the folds shade"""
        from decimate import simplify
        ends = np.array([p for g in s.bones + [s.thumb] for a, b, *_ in g for p in (a, b)] + [s.arm * s.up, [0, 0, 0]])
        lo, hi = ends.min(0) - .020 - [.02, .02, 0], ends.max(0) + .020 + [.02, .02, 0]
        n = np.ceil((hi - lo) / h).astype(int) + 1
        ax = [lo[i] + h * np.arange(n[i]) for i in range(3)]
        G = np.stack(np.meshgrid(*ax, indexing='ij'), -1).reshape(-1, 3)
        D = np.concatenate([s.field(g) for g in np.array_split(G, max(1, len(G) // 200000))]).reshape(n)
        P, T = nets(D, lo, h)
        T = np.asarray(simplify(P, T, min(1.0, keep / len(T)), .02))
        u, i = np.unique(T, return_inverse=True)
        P, T = P[u], i.reshape(T.shape)
        e = np.eye(3) * .0007
        grad = lambda p: np.stack([s.field(p + e[i]) - s.field(p - e[i]) for i in range(3)], 1) / .0014
        for _ in range(3):
            g = grad(P)
            P = P - np.clip(s.field(P), -.002, .002)[:, None] * g / np.maximum((g * g).sum(1, keepdims=True), .2)
        N = grad(P)
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-6)
        ao = np.ones(len(P))
        for r, w in ((.004, .30), (.009, .30), (.018, .25)):
            ao -= w * np.clip(1 - s.field(P + N * r) / r, 0, 1)
        f = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
        if (f * N[T].mean(1)).sum() < 0:
            T = T[:, ::-1]
        return P, N, T, s.colour(P, N), np.clip(ao, .25, 1)


def nets(D, lo, h):
    """a surface round what is below nought: a corner in every cell the surface goes through"""
    s = D < 0
    n = np.array(D.shape)
    c = np.zeros(n - 1, int)
    for i in (0, 1):
        for j in (0, 1):
            for k in (0, 1):
                c += s[i:n[0] - 1 + i, j:n[1] - 1 + j, k:n[2] - 1 + k]
    I = np.argwhere((c > 0) & (c < 8))
    num = np.full(n - 1, -1)
    num[tuple(I.T)] = np.arange(len(I))
    O = np.array([(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)])
    P, w = np.zeros((len(I), 3)), np.zeros(len(I))
    for a in range(8):
        for b in range(a + 1, 8):
            if np.abs(O[a] - O[b]).sum() == 1:
                da, db = D[tuple((I + O[a]).T)], D[tuple((I + O[b]).T)]
                m = (da < 0) != (db < 0)
                t = np.where(m, da / np.where(m, da - db, 1), 0)
                P += m[:, None] * (I + O[a] + t[:, None] * (O[b] - O[a]))
                w += m
    P = lo + P / w[:, None] * h
    T = []
    for x in range(3):
        y, z = (x + 1) % 3, (x + 2) % 3
        q = [slice(None)] * 3
        q[x] = slice(0, -1)
        r = [slice(None)] * 3
        r[x] = slice(1, None)
        E = np.argwhere(s[tuple(q)] != s[tuple(r)])
        E = E[(E[:, y] > 0) & (E[:, z] > 0) & (E[:, y] < n[y] - 1) & (E[:, z] < n[z] - 1)]
        v = []
        for dy, dz in ((-1, -1), (0, -1), (0, 0), (-1, 0)):
            C = E.copy()
            C[:, y] += dy
            C[:, z] += dz
            v.append(num[tuple(C.T)])
        v = np.stack(v, 1)
        flip = s[tuple(E.T)]
        v = np.where(flip[:, None], v, v[:, ::-1])
        T += [v[:, [0, 1, 2]], v[:, [0, 2, 3]]]
    return P, np.concatenate(T)
