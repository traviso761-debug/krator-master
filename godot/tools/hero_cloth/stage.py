"""stage: the moving body a garment is simulated on, and the run from the cutting table (arms out) into a clip."""
import numpy as np
import fast
import herolib as H
import solver as S


def rot_between(a, b):
    a = a / np.linalg.norm(a); b = b / np.linalg.norm(b)
    v = np.cross(a, b); c = a @ b
    if c < -.9999:
        o = np.eye(3)[np.argmin(np.abs(a))]; v = np.cross(a, o); v /= np.linalg.norm(v)
        return 2 * np.outer(v, v) - np.eye(3)
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + K + K @ K / (1 + c)


def mat_quat(m):
    w = np.sqrt(max(0, 1 + m[0, 0] + m[1, 1] + m[2, 2])) / 2
    x = np.sqrt(max(0, 1 + m[0, 0] - m[1, 1] - m[2, 2])) / 2
    y = np.sqrt(max(0, 1 - m[0, 0] + m[1, 1] - m[2, 2])) / 2
    z = np.sqrt(max(0, 1 - m[0, 0] - m[1, 1] + m[2, 2])) / 2
    q = np.array([np.copysign(x, m[2, 1] - m[1, 2]), np.copysign(y, m[0, 2] - m[2, 0]), np.copysign(z, m[1, 0] - m[0, 1]), w])
    return q / np.linalg.norm(q)


def near(P, X):
    from scipy.spatial import cKDTree
    return cKDTree(P).query(X)[1]


class Stage:
    def __init__(self, base_glb, anims_glb):
        b = self.b = H.Body(base_glb)
        self.c = H.Clips(anims_glb, b) if anims_glb else None
        nb = sum(p[2] for p in b.prims if p[0] in ('Human.body', 'Human.nipple', 'Human.lips', 'Human.fingernails', 'Human.toenails', 'Human.ears'))
        T = b.T[(b.T < nb).all(1)]
        self.inv, self.first, self.T = H.weld(b.P[:nb], T, 2e-5)
        self.P = b.P[self.first]; self.J = b.J[self.first]; self.W = b.W[self.first]
        self.dom = self.J[np.arange(len(self.P)), self.W.argmax(1)]
        self.fix = {}; self.feet()

    def feet(self):
        """each vertex' foot on its own bone: the body can start thin and grow into the cloth"""
        b = self.b; G = b.world()[:, :3, 3]
        kid = {}
        for i, p in enumerate(b.parent):
            n = b.joints[i]
            if p >= 0 and not any(k in n for k in ('Tail', 'Digi', 'face', '2Shoulder')):
                kid.setdefault(p, []).append(i)
        pref = {'Hips': 'Spine', 'Spine2': 'Neck', 'LeftHand': 'LeftHandMiddle1', 'RightHand': 'RightHandMiddle1'}
        a = np.zeros_like(self.P); e = np.zeros_like(self.P)
        for j in np.unique(self.dom):
            ks = kid.get(j, [])
            nm = b.joints[j]
            k = b.ix[pref[nm]] if nm in pref else (ks[0] if ks else None)
            m = self.dom == j
            a[m] = G[j]; e[m] = G[k] if k is not None else G[j] + (G[j] - G[b.parent[j]]) * .6
        d = e - a
        t = np.clip(((self.P - a) * d).sum(1) / np.maximum(1e-9, (d * d).sum(1)), 0, 1)
        self.axis = a + d * t[:, None]

    def mats(self, q, t):
        return self.b.skin_mats(q, t)

    def verts(self, M, grow=1.):
        P = self.P if grow >= 1 else self.axis + (self.P - self.axis) * grow
        return H.Body.lbs(M, P, self.J, self.W) if S.OLD else fast.lbs(M, P, self.J, self.W)

    def weights(self, V, only=None, k=6, B=None):
        """Bones and weights for points V, from the skin nearest them. only: the skin points that count; B: the skin's places (default at rest)."""
        from scipy.spatial import cKDTree
        m = np.arange(len(self.P)) if only is None else np.flatnonzero(only)
        d, i = cKDTree((self.P if B is None else B)[m]).query(V, k=k); i = m[i]; w = 1 / (d + .004) ** 2; w /= w.sum(1, keepdims=True)
        D = np.zeros((len(V), len(self.b.joints)))
        for a in range(k):
            np.add.at(D, (np.arange(len(V))[:, None], self.J[i[:, a]]), self.W[i[:, a]] * w[:, a:a + 1])
        o = np.argsort(-D, 1)[:, :4]; W = np.take_along_axis(D, o, 1); W /= W.sum(1, keepdims=True)
        return o, W

    @staticmethod
    def blend(M, J, W):
        """the 3x4 matrix that carries each point: M the skin matrices"""
        return np.einsum('ij,ijkl->ikl', W, M[J][:, :, :3])

    @staticmethod
    def unskin(A, X):
        return np.linalg.solve(A[:, :, :3], (X - A[:, :, 3])[..., None])[..., 0]

    def aim(self, q, t, bone, child, to):
        b = self.b; i = b.ix[bone]
        G = b.world(q, t)
        R = rot_between(G[b.ix[child], :3, 3] - G[i, :3, 3], np.asarray(to, 'f8'))
        p = b.parent[i]
        q[i] = mat_quat(G[p, :3, :3].T @ R @ G[i, :3, :3])

    def tpose(self):
        q, t = self.b.q0.copy(), self.b.t0.copy()
        for s, x in (('Left', 1), ('Right', -1)):
            self.aim(q, t, s + 'Arm', s + 'ForeArm', (x, 0, 0))
            self.aim(q, t, s + 'ForeArm', s + 'Hand', (x, 0, .06))
            self.aim(q, t, s + 'Hand', s + 'HandMiddle1', (x, 0, .05))
        return q, t

    def correct(self, q):
        """The hero's own offsets on every clip (hero_pose.json): bone -> local quaternion applied after the clip's."""
        for n, r in self.fix.items():
            i = self.b.ix[n]
            q[i] = H.quat_mul(q[i], r)
        return q

    def clip(self, name):
        tr = self.c.tracks(name); L = self.c.length(name)

        def at(time, loop=True):
            q, t = self.c.pose(tr, time % L if loop else min(time, L))
            return self.correct(q), t
        return at, L

    @staticmethod
    def mix(a, b, k):
        return H.slerp(a[0], b[0], k), a[1] * (1 - k) + b[1] * k

    def normals(self, V):
        return H.tri_normals(V, self.T)


class Layered:
    """The body, with what is worn under this garment in place of the skin it covers."""

    def __init__(self, st, under=None, hide=None):
        self.st = st; self.under = under
        T = st.T
        if hide is not None:
            T = T[~hide[T].all(1)]
        n = len(st.P)
        if under is not None:
            T = np.vstack([T, under.T + n]); n += under.n
        self.T = T; self.n = n

    def at(self, V, U=None):
        X = V if self.under is None else np.vstack([V, U])
        return X, H.tri_normals(X, self.T) if S.OLD else fast.normals(X, self.T)
