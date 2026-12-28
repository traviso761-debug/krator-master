#!/usr/bin/env python3
"""THE CATS (2026-12-28): the fauna's own cat (kits/fauna/models/cat.json, read only) lies down.
The model stands on four stiff legs. Here it is given a skeleton of its own with weights that run smoothly over the skin (each bone warms the skin that is nearest to it, and the warmth
spreads: the usual "bone heat"), and is then bent: rolled up, on its side in the sun, on its paws, sitting. What would go through the floor is pressed flat on it. The eyes of those
that sleep are shut in the picture, and a second picture says where the white patches of a coat go.
    python3 make_cat.py            writes ../data/art/cat.bin (its shapes), cat_map.webp, cat_nrm.webp
    python3 make_cat.py --see <png> [pose ...]      draws them instead
Needs numpy, scipy and PIL."""
import base64, io, json, math, os, struct, sys
import numpy as np
from PIL import Image
from scipy import sparse
from scipy.sparse.linalg import splu
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'data', 'art')
sys.path.insert(0, HERE)
from mural_folk import Beast

# its bones as it stands (x left, y up, z ahead; the model's own unit, 0.24 m): name, parent, from, to
BONES = [
    ('hip', None, (0, .20, -.52), (0, .19, -.34)),
    ('loin', 'hip', (0, .19, -.34), (0, .17, -.12)),
    ('back', 'loin', (0, .17, -.12), (0, .15, .10)),
    ('chest', 'back', (0, .15, .10), (0, .16, .34)),
    ('neck', 'chest', (0, .16, .34), (0, .33, .52)),
    ('nape', 'neck', (0, .33, .52), (0, .47, .66)),
    ('head', 'nape', (0, .47, .66), (0, .43, .92)),
    ('tail0', 'hip', (0, .24, -.62), (.01, .06, -.75)),
    ('tail1', 'tail0', (.01, .06, -.75), (.02, -.13, -.79)),
    ('tail2', 'tail1', (.02, -.13, -.79), (.03, -.29, -.83)),
    ('tail3', 'tail2', (.03, -.29, -.83), (.04, -.41, -.90)),
    ('tail4', 'tail3', (.04, -.41, -.90), (.05, -.47, -.95)),
]
for s, w in (('L', 1.0), ('R', -1.0)):
    BONES += [
        ('arm' + s, 'chest', (w * .10, .17, .42), (w * .12, -.09, .36)),
        ('fore' + s, 'arm' + s, (w * .12, -.09, .36), (w * .11, -.45, .41)),
        ('paw' + s, 'fore' + s, (w * .11, -.45, .41), (w * .11, -.69, .52)),
        ('thigh' + s, 'hip', (w * .10, .20, -.44), (w * .15, -.06, -.28)),
        ('shank' + s, 'thigh' + s, (w * .15, -.06, -.28), (w * .17, -.41, -.55)),
        ('foot' + s, 'shank' + s, (w * .17, -.41, -.55), (w * .17, -.69, -.33)),
    ]
NAME = {b[0]: j for j, b in enumerate(BONES)}


def rx(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def ry(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def rz(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


class Cat:
    def __init__(b):
        c = Beast('cat')
        b.P, b.U, b.I, b.G = c.pose(None, 0)
        png = lambda k: Image.open(io.BytesIO(base64.b64decode(c.d['tex'][k].split(',')[-1]))).convert('RGB')
        b.map, b.nrm = png('map'), png('nrm')
        b.scale = c.d['scale']
        # one skin: what lies at the same place is one point
        tree = cKDTree(b.P)
        parent = np.arange(len(b.P))

        def find(i):
            while parent[i] != i:
                parent[i] = parent[parent[i]]
                i = parent[i]
            return i
        for i, j in tree.query_pairs(0.0035):
            a, d = find(i), find(j)
            if a != d:
                parent[max(a, d)] = min(a, d)
        root = np.array([find(i) for i in range(len(b.P))])
        _, b.weld = np.unique(root, return_inverse=True)
        n = b.weld.max() + 1
        b.Q = np.zeros((n, 3))
        cnt = np.zeros(n)
        np.add.at(b.Q, b.weld, b.P)
        np.add.at(cnt, b.weld, 1)
        b.Q /= cnt[:, None]
        b._mend()
        b.T = b.weld[b.I]
        b.T = b.T[(b.T[:, 0] != b.T[:, 1]) & (b.T[:, 1] != b.T[:, 2]) & (b.T[:, 2] != b.T[:, 0])]
        b._weights()

    def _mend(b):
        """two dozen triangles are wanting in the model, each of them a hole with the dark inside of the cat behind it: an open edge's three, put in again"""
        T = b.weld[b.I]
        side = {}
        for k, t in enumerate(T):
            for a, c in ((0, 1), (1, 2), (2, 0)):
                side.setdefault((min(t[a], t[c]), max(t[a], t[c])), []).append((k, a, c))
        one = {e: v[0] for e, v in side.items() if len(v) == 1 and e[0] != e[1]}
        next_ = {}
        for (p, q) in one:
            next_.setdefault(p, []).append(q)
            next_.setdefault(q, []).append(p)
        more, done = [], set()
        for (p, q), (k, a, c) in one.items():
            for r in set(next_[p]) & set(next_[q]):
                key = tuple(sorted((p, q, r)))
                if key in done:
                    continue
                done.add(key)
                i, j = b.I[k][a], b.I[k][c]      # (its neighbour goes from i to j: it goes back)
                rs = np.where(b.weld == r)[0]
                m = rs[np.argmin(np.linalg.norm(b.U[rs] - (b.U[i] + b.U[j]) / 2, axis=1))]
                more.append([j, i, m])
        print('mended', len(more))
        b.I = np.concatenate([b.I, np.array(more, b.I.dtype)])

    def _weights(b):
        Q, T, n = b.Q, b.T, len(b.Q)
        # the cotangent net
        W = sparse.lil_matrix((n, n)).tocsr()
        rows, cols, vals = [], [], []
        for k in range(3):
            i, j, o = T[:, k], T[:, (k + 1) % 3], T[:, (k + 2) % 3]
            u, v = Q[i] - Q[o], Q[j] - Q[o]
            cot = (u * v).sum(1) / (np.linalg.norm(np.cross(u, v), axis=1) + 1e-9)
            cot = np.clip(cot, 0.02, 20.0) * 0.5
            rows += [i, j]
            cols += [j, i]
            vals += [cot, cot]
        W = sparse.csr_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), shape=(n, n))
        L = sparse.diags(np.asarray(W.sum(1)).ravel()) - W
        area = np.zeros(n)
        A = np.linalg.norm(np.cross(Q[T[:, 1]] - Q[T[:, 0]], Q[T[:, 2]] - Q[T[:, 0]]), axis=1) / 6.0
        for k in range(3):
            np.add.at(area, T[:, k], A)
        d = np.stack([b._far(Q, np.array(a[2], float), np.array(a[3], float)) for a in BONES], 1)
        for j, a in enumerate(BONES):      # (a left leg does not pull at the right one)
            if a[0][-1] in 'LR':
                s = 1.0 if a[0][-1] == 'L' else -1.0
                d[:, j] += np.clip(0.03 - s * Q[:, 0], 0, None) * 6.0
            if a[0].startswith('tail'):
                d[:, j] += np.clip(Q[:, 2] + 0.62, 0, None) * 4.0
        near = d.argmin(1)
        H = 1.0 / np.maximum(d.min(1), 0.02) ** 2 * area
        M = splu((L + sparse.diags(H + 1e-9)).tocsc())
        b.w = np.stack([M.solve(H * (near == j)) for j in range(len(BONES))], 1)
        b.w = np.clip(b.w, 0, None)
        # what hangs in the air (its whiskers) goes with the skin beside it
        ncomp, lab = sparse.csgraph.connected_components(W, directed=False)
        big = np.bincount(lab).argmax()
        loose = lab != big
        if loose.any():
            q = cKDTree(Q[~loose]).query(Q[loose])[1]
            b.w[loose] = b.w[np.where(~loose)[0][q]]
        b.loose = loose
        b.w /= b.w.sum(1, keepdims=True)

    @staticmethod
    def _far(P, a, c):
        u = c - a
        t = np.clip(((P - a) @ u) / (u @ u), 0, 1)
        return np.linalg.norm(P - (a + t[:, None] * u), axis=1)

    def bend(b, turn, lay=np.eye(3), give=0.0, flat=True):
        """turn: bone -> its rotation in its joint, as it stands; lay: how the whole is then laid down; give: how far its softness goes under before it stops"""
        G = {}
        for nm, par, a, _ in BONES:
            a = np.array(a, float)
            R = turn.get(nm, np.eye(3))
            pr, po = G[par] if par else (np.eye(3), np.zeros(3))
            G[nm] = (pr @ R, po + pr @ (a - R @ a))
        V = np.zeros_like(b.Q)
        for j, a in enumerate(BONES):
            r, o = G[a[0]]
            V += b.w[:, j:j + 1] * (b.Q @ r.T + o)
        V = b._soften(V, 3)
        V = V @ lay.T
        if flat:      # it lies: the lowest tenth of its thickness is pressed flat, and goes to the sides
            h = V[~b.loose, 1]
            lo, hi = np.percentile(h, 0.5), h.max()
            y0 = lo + give * (hi - lo)
            under = np.clip(y0 - V[:, 1], 0, None)
            mid = V.mean(0)
            out = V - mid
            out[:, 1] = 0
            out /= np.linalg.norm(out, axis=1, keepdims=True) + 1e-9
            V = V + out * (under * 0.35)[:, None]
            V[:, 1] = np.maximum(V[:, 1], y0 + 0.004 * np.tanh(-(y0 - V[:, 1]) / 0.05) * (V[:, 1] < y0)) - y0
        V[:, 1] -= max(0.0, V[~b.loose, 1].min())
        return V

    def _soften(b, V, n):
        """where two bones meet the skin gives"""
        s = 1.0 - (b.w ** 2).sum(1)
        s = np.clip(s * 1.6, 0, 0.8)
        if not hasattr(b, 'ring'):
            i, j = np.concatenate([b.T[:, [0, 1]], b.T[:, [1, 2]], b.T[:, [2, 0]]]).T
            A = sparse.csr_matrix((np.ones(2 * len(i)), (np.concatenate([i, j]), np.concatenate([j, i]))), shape=(len(V), len(V)))
            A.data[:] = 1.0
            b.ring = sparse.diags(1.0 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A
        s[b.loose] = 0.0
        rest = b.Q - b.ring @ b.Q
        for _ in range(n):
            V = V + (s * 0.5)[:, None] * (b.ring @ V - V)
        return V


def tail(*q):
    return {'tail%d' % j: rz(s) @ rx(a) for j, (s, a) in enumerate(q)}


def pose(lay, give, t, **more):
    """t: degrees about the axis from ear to ear (or [degrees to the side, degrees]); a leg without L or R stands for both"""
    out = dict(more)
    for k, a in t.items():
        R = rx(a) if not isinstance(a, tuple) else ry(a[0]) @ rx(a[1])
        for nm in ([k] if k in NAME else [k + 'L', k + 'R']):
            out[nm] = R
    return out, lay, give


# asleep: rolled up; rolled up less; on its side, as long as it goes. Awake: on its paws; sitting
POSES = {
    'round': pose(rz(82), .10, dict(loin=42, back=46, chest=44, neck=(-10, 42), nape=(-12, 36), head=(-8, 16), arm=60, fore=-146, paw=112, thigh=-14, shank=58, foot=-104),
                  **tail((-16, 14), (-6, -10), (0, -20), (0, -24), (0, -22))),
    'half': pose(rz(80), .10, dict(loin=30, back=34, chest=30, neck=(-10, 26), nape=(-10, 20), head=(-4, 10), armL=34, foreL=-92, pawL=60, armR=20, foreR=-70, pawR=70,
                                   thighL=-10, shankL=40, footL=-62, thighR=-24, shankR=44, footR=-60), **tail((-14, 22), (-4, -4), (0, -22), (0, -28), (0, -22))),
    'long': pose(rz(88), .08, dict(loin=4, back=6, chest=4, neck=(-8, -4), nape=(-8, -6), head=(-4, 6), armL=-22, foreL=-22, pawL=30, armR=-4, foreR=-46, pawR=44,
                                   thighL=22, shankL=-8, footL=22, thighR=2, shankR=16, footR=-4), **tail((-12, 34), (-4, 14), (0, -14), (0, -26), (0, -22))),
    'paws': pose(rx(0), .05, dict(loin=4, back=2, chest=-6, neck=-4, nape=8, head=10, arm=38, fore=-124, paw=24, thigh=-66, shank=112, foot=-98),
                 **tail((8, 42), (32, 14), (46, -8), (48, -12), (34, -8))),
    'sits': pose(rx(-52), .0, dict(loin=-4, back=-8, chest=0, neck=26, nape=24, head=16, arm=60, fore=0, paw=0, thigh=-16, shank=91, foot=-75),
                 **tail((4, 94), (34, 12), (48, -10), (48, -12), (32, -8))),
}
ASLEEP = ['round', 'half', 'long']


def noise(p, seed):
    """smooth, about -1 .. 1, one lump to a unit"""
    r = np.random.RandomState(seed)
    g = r.rand(16, 16, 16) * 2 - 1
    p = p + 8.0
    i = np.floor(p).astype(int)
    f = p - i
    u = f * f * f * (f * (f * 6 - 15) + 10)
    o = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                w = (u[..., 0] if a else 1 - u[..., 0]) * (u[..., 1] if b else 1 - u[..., 1]) * (u[..., 2] if c else 1 - u[..., 2])
                o = o + w * g[(i[..., 0] + a) % 16, (i[..., 1] + b) % 16, (i[..., 2] + c) % 16]
    return o * 1.6


EYES = [np.array([.146, .492, .844]), np.array([-.013, .489, .912])]


class Skin:
    """where on the cat every point of its picture lies, as it stands"""

    def __init__(b, c, n):
        b.at = np.zeros((n, n, 3), np.float32)
        got = np.zeros((n, n), np.uint8)      # 1: beside a patch, 2: on it
        for t in c.I:
            p = c.U[t] * n
            x0, y0 = np.maximum(np.floor(p.min(0) - 3).astype(int), 0)
            x1, y1 = np.minimum(np.ceil(p.max(0) + 3).astype(int), n - 1)
            d = (p[1, 0] - p[0, 0]) * (p[2, 1] - p[0, 1]) - (p[2, 0] - p[0, 0]) * (p[1, 1] - p[0, 1])
            if abs(d) < 1e-9 or x1 < x0 or y1 < y0:
                continue
            yy, xx = np.mgrid[y0:y1 + 1, x0:x1 + 1]
            w1 = ((xx + .5 - p[0, 0]) * (p[2, 1] - p[0, 1]) - (p[2, 0] - p[0, 0]) * (yy + .5 - p[0, 1])) / d
            w2 = ((p[1, 0] - p[0, 0]) * (yy + .5 - p[0, 1]) - (xx + .5 - p[0, 0]) * (p[1, 1] - p[0, 1])) / d
            w0 = 1 - w1 - w2
            low = np.minimum(np.minimum(w0, w1), w2)
            on = low >= 0
            near = low >= -3.0 / math.sqrt(abs(d))
            g = got[y0:y1 + 1, x0:x1 + 1]
            m = (on & (g < 2)) | (near & (g < 1))
            v = np.clip(np.stack([w0, w1, w2], -1), 0, 1)
            v /= v.sum(-1, keepdims=True)
            q = v @ c.P[t]
            b.at[y0:y1 + 1, x0:x1 + 1][m] = q[m]
            g[m] = np.where(on, 2, 1)[m]
        b.got = got > 0


def paint(c):
    """its picture with the eyes shut; and the picture of what is what: red the skin that keeps its colour (half: nose and ears; full: eyes), green how soon it turns white, blue the patches"""
    im = np.asarray(c.map).astype(np.float32) / 255
    n = im.shape[0]
    s = Skin(c, n)
    A = s.at
    u = EYES[0] - EYES[1]
    u /= np.linalg.norm(u)
    up = np.array([0, 1.0, 0]) - u * u[1]
    up /= np.linalg.norm(up)
    out = np.cross(u, up)
    keep = np.zeros((n, n), np.float32)
    shut = im.copy()
    grain = noise(A * np.array([60, 14, 60]), 5)
    for j, e in enumerate(EYES):
        w = 1.0 if j == 0 else -1.0
        d = A - e
        front = s.got & (np.abs(d @ out) < .07)
        a, b = (d @ u) * w, d @ up
        a, b = a * .93 + b * .37, b * .93 - a * .37      # (its outer corner is the higher one)
        r = np.sqrt((a / .050) ** 2 + (b / .037) ** 2)
        eye = front & (r < 1.0)
        keep[front & (r < 0.86)] = 1.0
        fur = np.array([.60, .47, .35]) * (1 + .10 * grain[..., None])
        t = np.clip((1.12 - r) / .30, 0, 1)[..., None] * front[..., None]
        shut = shut * (1 - t) + fur * t
        line = np.abs(b + .016 * (1 - (a / .040) ** 2) + .002)      # the lids meet low, in a bow
        k = np.clip((.0062 - line) / .003, 0, 1) * (np.abs(a) < .041) * front
        shut = shut * (1 - k[..., None]) + np.array([.085, .060, .048]) * k[..., None]
    # nose and the ears' insides: where it is pink in the head
    R, G, B = im[..., 0], im[..., 1], im[..., 2]
    head = s.got & (A[..., 2] > .60) & (A[..., 1] > .28)
    pink = head & (R > G * 1.45) & (R > .30) & (R > B * 1.7)
    m = np.zeros((n, n), np.float32)
    m[pink] = .5
    m = np.maximum(np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize((n // 4, n // 4), Image.BOX).resize((n, n), Image.BILINEAR)).astype(np.float32) / 255, keep)
    x, y, z = A[..., 0], A[..., 1], A[..., 2]
    st = lambda a, b, v: np.clip((v - a) / (b - a), 0, 1)
    white = np.maximum.reduce([
        st(-.34, -.62, y) * .98,                                              # its feet
        st(.10, -.20, y) * st(-.55, -.25, z) * .84,                           # belly
        st(.42, .56, z) * st(.42, .20, y) * .92,                              # breast and throat
        st(.80, .92, z) * st(.47, .38, y) * .90,                              # round the mouth
        st(-.86, -.93, z) * st(-.30, -.42, y) * .80,                          # the end of its tail
        .42 * st(.2, -.5, y),
    ])
    white = np.clip(white + .13 * noise(A * 5.0, 11) + .05 * noise(A * 17.0, 12), 0, 1)
    patch = np.clip(.5 + .42 * noise(A * 3.3 + 1.7, 21) + .10 * noise(A * 13.0, 22), 0, 1)
    mask = np.stack([m, white, patch], -1)
    from scipy.ndimage import distance_transform_edt
    i = distance_transform_edt(~s.got, return_distances=False, return_indices=True)      # (what lies between the patches is as the nearest of them: no seam shows)
    mask, shut = mask[i[0], i[1]], np.where(s.got[..., None], shut, shut[i[0], i[1]])
    return (np.clip(shut, 0, 1) * 255).astype(np.uint8), (np.clip(mask, 0, 1) * 255).astype(np.uint8)


def write(c):
    """cat.bin: 'KCAT', points, triangles, poses; UV (u16 x 2), triangles (u16 x 3, clockwise from without), then to a pose its name (8), least corner and size (6 floats, metres),
    places (u16 x 3), the way the skin faces there (i8 x 3, and one to fill up) and its tangent (i8 x 4)"""
    n, t = len(c.P), len(c.I)
    b = bytearray(b'KCAT') + struct.pack('<III', n, t, len(POSES))
    b += (np.clip(c.U, 0, 1) * 65535 + .5).astype('<u2').tobytes()
    b += c.I[:, [0, 2, 1]].astype('<u2').tobytes()
    if len(b) % 4:
        b += b'\0' * (4 - len(b) % 4)
    for nm, (turn, lay, give) in POSES.items():
        Q = c.bend(turn, lay, give) * c.scale * SIZE
        N = np.zeros_like(Q)
        f = np.cross(Q[c.T[:, 1]] - Q[c.T[:, 0]], Q[c.T[:, 2]] - Q[c.T[:, 0]])
        for k in range(3):
            np.add.at(N, c.T[:, k], f)
        N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
        P, N = Q[c.weld], N[c.weld]
        # along the picture's breadth, for its relief
        e1, e2 = P[c.I[:, 1]] - P[c.I[:, 0]], P[c.I[:, 2]] - P[c.I[:, 0]]
        d1, d2 = c.U[c.I[:, 1]] - c.U[c.I[:, 0]], c.U[c.I[:, 2]] - c.U[c.I[:, 0]]
        det = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]
        det = np.where(np.abs(det) < 1e-12, 1e-12, det)[:, None]
        tu, tv = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) / det, (e2 * d1[:, 0:1] - e1 * d2[:, 0:1]) / det
        X, Y = np.zeros_like(P), np.zeros_like(P)
        for k in range(3):
            np.add.at(X, c.I[:, k], tu)
            np.add.at(Y, c.I[:, k], tv)
        X -= N * (X * N).sum(1, keepdims=True)
        X /= np.linalg.norm(X, axis=1, keepdims=True) + 1e-12
        side = np.where((np.cross(N, X) * Y).sum(1) < 0, -1.0, 1.0)[:, None]
        mid = (P[:, [0, 2]].min(0) + P[:, [0, 2]].max(0)) / 2      # (it lies about the point it is put at)
        P = P - np.array([mid[0], 0, mid[1]])
        lo, size = P.min(0), P.max(0) - P.min(0)
        b += nm.encode().ljust(8, b'\0') + struct.pack('<6f', *lo, *size)
        b += ((P - lo) / size * 65535 + .5).astype('<u2').tobytes()
        if len(b) % 4:
            b += b'\0' * (4 - len(b) % 4)
        b += np.concatenate([np.round(N * 127), np.zeros((n, 1))], 1).astype('i1').tobytes()
        b += np.concatenate([np.round(X * 127), side * 127], 1).astype('i1').tobytes()
        print(nm, 'metres', size.round(3))
    open(os.path.join(OUT, 'cat.bin'), 'wb').write(b)
    shut, mask = paint(c)
    c.map.save(os.path.join(OUT, 'cat_map.webp'), quality=86, method=6)
    Image.fromarray(shut).save(os.path.join(OUT, 'cat_shut.webp'), quality=86, method=6)
    Image.fromarray(mask).resize((512, 512), Image.BOX).save(os.path.join(OUT, 'cat_mask.webp'), quality=88, method=6)
    c.nrm.save(os.path.join(OUT, 'cat_nrm.webp'), quality=84, method=6)
    for f in ('cat.bin', 'cat_map.webp', 'cat_shut.webp', 'cat_mask.webp', 'cat_nrm.webp'):
        print(f, os.path.getsize(os.path.join(OUT, f)) // 1024, 'KB')


SIZE = 1.10      # (a palace cat: nobody counts the fish)

if __name__ == '__main__':
    c = Cat()
    if '--see' in sys.argv:
        sys.path.insert(0, os.environ.get('CATSEE', '.'))
        import view
        i = sys.argv.index('--see')
        shut, mask = paint(c)
        ims = []
        for nm in (sys.argv[i + 2:] or list(POSES)):
            V = c.bend(*POSES[nm])[c.weld]
            tex = shut if nm in ASLEEP else np.asarray(c.map)
            for y, p in [(0.0, 1.5), (0.9, .5), (2.4, .35), (4.5, .3)]:
                ims.append(view.rast(V, c.U, c.I, tex.astype(np.float32), y, p, 330))
        view.sheet(ims, 4, sys.argv[i + 1])
        Image.fromarray(shut).save(sys.argv[i + 1] + '.shut.png')
        Image.fromarray(mask).save(sys.argv[i + 1] + '.mask.png')
    else:
        write(c)
