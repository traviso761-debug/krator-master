"""a body and the rows of its movements, for the tailor"""
import os, sys, pickle, io, contextlib
import env
import numpy as np
mf = env.mf
J, JX = mf.JOINTS, mf.JX
UP = {'Hips': None, 'Spine': 'Hips', 'Spine1': 'Spine', 'Spine2': 'Spine1', 'Neck': 'Spine2', 'Head': 'Neck'}
for s in ('Left', 'Right'):
    UP.update({s + 'Shoulder': 'Spine2', s + 'Arm': s + 'Shoulder', s + 'ForeArm': s + 'Arm', s + 'Hand': s + 'ForeArm', s + 'UpLeg': 'Hips', s + 'Leg': s + 'UpLeg', s + 'Foot': s + 'Leg', s + 'ToeBase': s + 'Foot'})
PAR = np.array([-1 if UP[n] is None else JX[UP[n]] for n in J])
CACHE = env.S + '/tailor/out/'


def turn(u, v):
    """the least turn that takes the direction u to v"""
    u, v = u / np.linalg.norm(u), v / np.linalg.norm(v); x, c = np.cross(u, v), u @ v
    K = np.array([[0, -x[2], x[1]], [x[2], 0, -x[0]], [-x[1], x[0], 0]])
    return np.eye(3) + K + K @ K / (1 + c)


def rotvec(R):
    from scipy.spatial.transform import Rotation
    return Rotation.from_matrix(R)


class Man:
    def __init__(s, sex):
        s.sex = sex; name = 'mpfb_male' if sex == 'm' else 'mpfb_female'
        s.c = mf.canon(name); s.b = mf.Body(s.c, 'base_m' if sex == 'm' else 'base_f'); b = s.b
        s.at = np.array([b.j(n) for n in J])                                 # the joints in the bind pose
        k = np.round(b.P / 2e-5).astype('i8'); _, i, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); inv = inv.ravel()
        s.P, s.D = b.P[i], b.D[i]; T = inv[b.T]; T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]
        s.T = T
        # which way round the triangles lie: outward, as the solver wants them
        n = np.cross(s.P[T[:, 1]] - s.P[T[:, 0]], s.P[T[:, 2]] - s.P[T[:, 0]]); m = s.P[T].mean(1) - s.at[s.D[T[:, 0]].argmax(1)]
        s.flip = (n * m).sum() < 0
        if s.flip:
            s.T = T[:, ::-1].copy()
        arm = s.D[:, [JX[q + n] for q in ('Left', 'Right') for n in ('Arm', 'ForeArm')]].sum(1); hand = s.D[:, [JX['LeftHand'], JX['RightHand']]].sum(1)
        s.cls = np.where(hand > .5, 4, np.where(arm + hand > .5, 2, 1))        # 1 trunk and legs, 2 arm, 4 hand
        # each point's place on its bones: what he is before he has grown into his clothes
        ends = {}
        for q in ('Left', 'Right'):
            for a, z in (('Shoulder', 'Arm'), ('Arm', 'ForeArm'), ('ForeArm', 'Hand'), ('UpLeg', 'Leg'), ('Leg', 'Foot'), ('Foot', 'ToeBase')):
                ends[q + a] = (b.j(q + a), b.j(q + z))
            h = b.j(q + 'Hand'); ends[q + 'Hand'] = (h, h + mf.unit(h - b.j(q + 'ForeArm')) * .14); f = b.j(q + 'ToeBase'); ends[q + 'ToeBase'] = (f, f + [0, 0, .05])
        for a, z in (('Hips', 'Spine'), ('Spine', 'Spine1'), ('Spine1', 'Spine2'), ('Spine2', 'Neck'), ('Neck', 'Head')):
            ends[a] = (b.j(a), b.j(z))
        ends['Head'] = (b.j('Head'), b.j('Head') + [0, .16, .02])
        X = np.zeros_like(s.P)
        for i, n in enumerate(J):
            p, q = ends[n]; d = q - p; t = np.clip(((s.P - p) @ d) / (d @ d), 0, 1)[:, None]; X += s.D[:, i:i + 1] * (p + t * d)
        s.core = X
        s._rows = {}

    def skin(s, A, T, P=None, D=None):
        P = s.P if P is None else P; D = s.D if D is None else D
        return np.einsum('ij,jab,ib->ia', D, A, P) + D @ T

    def grown(s, f):
        """the body f of the way from its bones to its skin"""
        return s.core + (s.P - s.core) * f

    def chain(s, L, hip):
        """from the joints' own turns (each in its parent's) and where the hips are: the matrices"""
        A = np.zeros((22, 3, 3)); T = np.zeros((22, 3))
        for i in range(22):
            p = PAR[i]
            if p < 0:
                A[i] = L[i]; T[i] = hip - A[i] @ s.at[i]
            else:
                A[i] = A[p] @ L[i]; T[i] = A[p] @ s.at[i] + T[p] - A[i] @ s.at[i]
        return A, T

    def local(s, A):
        return np.array([A[i] if PAR[i] < 0 else A[PAR[i]].T @ A[i] for i in range(22)])

    def tpose(s, lift=0.0):
        """arms straight out to the sides (lift: a little higher), legs as they are"""
        L = np.repeat(np.eye(3)[None], 22, 0); b = s.b
        for q, m in (('Left', 1.), ('Right', -1.)):
            sh, el, wr = b.j(q + 'Arm'), b.j(q + 'ForeArm'), b.j(q + 'Hand'); d = np.array([m, lift, 0.])
            R1 = turn(el - sh, d); R2 = turn(wr - el, d); L[JX[q + 'Arm']] = R1; L[JX[q + 'ForeArm']] = R1.T @ R2
        return s.chain(L, s.at[0])

    def between(s, M0, M1, n, ease=True, hips=None, late=None, wide=0., fore=0.):
        """n poses on the way from one to the other (the last is M1). hips: a function f -> what is added to where the hips are on the way"""
        L0, L1 = s.local(M0[0]), s.local(M1[0]); h0 = M0[0][0] @ s.at[0] + M0[1][0]; h1 = M1[0][0] @ s.at[0] + M1[1][0]; o = []
        dR = [rotvec(L0[i].T @ L1[i]).as_rotvec() for i in range(22)]
        from scipy.spatial.transform import Rotation
        for k in range(1, n + 1):
            f = k / n; f = f * f * (3 - 2 * f) if ease else f; fj = [f if late is None else late(f, i) for i in range(22)]      # (late: when each joint goes)
            L = np.array([L0[i] @ Rotation.from_rotvec(dR[i] * fj[i]).as_matrix() for i in range(22)]); h = h0 + (h1 - h0) * fj[0]
            if wide or fore:      # (the arms go round him, not through him: out to the sides, or up before him, and in again)
                u = fj[JX['LeftArm']]; b_ = np.sin(np.pi * u)
                for q, e in (('Left', 1.), ('Right', -1.)):
                    i = JX[q + 'Arm']; P = s.chain(L, h)[0][PAR[i]]; W = P @ L[i]; L[i] = P.T @ Rotation.from_rotvec([-fore * b_, 0, e * wide * b_]).as_matrix() @ W
            o.append(s.chain(L, h if hips is None else h + hips(f)))
        return o

    def legs(s, M, ankles, poles):
        """the same pose with its ankles where they are to be, and the knees toward `poles` (a direction each, from the line between hip and ankle)"""
        A, T = M[0].copy(), M[1].copy(); b = s.b
        for q, w, pole in zip(('Left', 'Right'), ankles, poles):
            up, leg, foot, toe = JX[q + 'UpLeg'], JX[q + 'Leg'], JX[q + 'Foot'], JX[q + 'ToeBase']; bu, bl, bf = b.j(q + 'UpLeg'), b.j(q + 'Leg'), b.j(q + 'Foot'); h = A[0] @ bu + T[0]; l1, l2 = np.linalg.norm(bl - bu), np.linalg.norm(bf - bl)
            d = np.asarray(w, float) - h; l = np.linalg.norm(d); u = d / l; l = np.clip(l, abs(l1 - l2) + .02, (l1 + l2) * .995); c = (l1 * l1 - l2 * l2 + l * l) / (2 * l); p = np.asarray(pole, float); p = p - u * (p @ u); p /= np.linalg.norm(p)
            k = h + u * c + p * np.sqrt(max(l1 * l1 - c * c, 0)); w = h + u * l; g0, g1 = mf.unit(bl - bu), mf.unit(bf - bl); n0 = np.array([1., 0, 0]); n1 = np.cross(p, u)      # (a knee bends about the line across the body)
            fr = lambda v, n: np.stack([v, mf.unit(n - v * (n @ v)), np.cross(v, mf.unit(n - v * (n @ v)))], 1)
            A[up] = fr(mf.unit(k - h), n1) @ fr(g0, n0).T; A[leg] = fr(mf.unit(w - k), n1) @ fr(g1, n0).T; T[up] = h - A[up] @ bu; T[leg] = k - A[leg] @ bl; T[foot] = w - A[foot] @ bf; bt = b.j(q + 'ToeBase'); T[toe] = A[foot] @ bt + T[foot] - A[toe] @ bt
        return A, T

    def seen(self):
        """the skin that is drawn in the end: head and neck, the forearm's lower half and the hand, the feet and what is over them, and the V of the neck (a shirt)"""
        if not hasattr(self, '_seen'):
            b = self.b; P = self.P; y = P[:, 1]; k = b.j('Neck')[1] / 1.534; n_ = b.j('Neck'); on = (self.cls == 1) & ((y > n_[1] + .018 * k) | ((y > n_[1] - .115 * k) & (np.abs(P[:, 0]) < .085 * k) & (P[:, 2] > n_[2] - .012 * k))); on |= self.cls == 4; on |= (y < b.j('LeftLeg')[1] * .75)
            for q in ('Left', 'Right'):
                a, c = b.j(q + 'ForeArm'), b.j(q + 'Hand'); u = c - a; t = (P - a) @ u / (u @ u); on |= (t > .42) & (self.D[:, [JX[q + 'ForeArm'], JX[q + 'Hand']]].sum(1) > .5)
            vee = (np.abs(P[:, 0]) < .135 * k) & (y > b.j('Neck')[1] - .172 * k) & (y <= b.j('Neck')[1] + .012) & (self.cls == 1); t = self.T; self._seen = t[on[t].all(1)], t[vee[t].all(1)]
        return self._seen

    def spot(s, M, n):
        i = JX[n]; return M[0][i] @ s.at[i] + M[1][i]

    def reach(s, A, T, q, W):
        """rows with the wrist of the arm q ('Left', 'Right') brought to W (n, 3): the elbow stays on its side, the hand keeps the way it is turned"""
        A, T = A.copy(), T.copy(); b = s.b; a, e, h = (JX[q + n] for n in ('Arm', 'ForeArm', 'Hand')); sh, el, wr = b.j(q + 'Arm'), b.j(q + 'ForeArm'), b.j(q + 'Hand'); l1, l2 = np.linalg.norm(el - sh), np.linalg.norm(wr - el)
        S0, E0, W0 = A[:, a] @ sh + T[:, a], A[:, e] @ el + T[:, e], A[:, h] @ wr + T[:, h]; un = lambda v: v / np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-9); d = W - S0; l = np.linalg.norm(d, axis=1, keepdims=True); u = d / l; l = np.clip(l, abs(l1 - l2) + .02, (l1 + l2) * .996)
        c = (l1 * l1 - l2 * l2 + l * l) / (2 * l); m = E0 - S0; m = un(m - u * (m * u).sum(1, keepdims=True)); E = S0 + u * c + m * np.sqrt(np.maximum(l1 * l1 - c * c, 0)); W1 = S0 + u * l
        for i in range(len(A)):
            R1 = turn(E0[i] - S0[i], E[i] - S0[i]) @ A[i, a]; R2 = turn(W0[i] - E0[i], W1[i] - E[i]) @ A[i, e]; A[i, a], T[i, a] = R1, S0[i] - R1 @ sh; A[i, e], T[i, e] = R2, E[i] - R2 @ el; T[i, h] = W1[i] - A[i, h] @ wr
        return A, T

    def clear(s, A, T, lap=.016, belly=.034, loop=True):
        """his hands lie on his clothes, not in his flesh: where a hand comes nearer to the thigh or the belly than the cloth is thick it is let off, and what comes before and after goes with it"""
        from scipy.spatial import cKDTree
        from scipy.ndimage import gaussian_filter1d, maximum_filter1d
        n = len(A); b = s.b; body = np.flatnonzero((s.cls == 1) & (s.P[:, 1] < b.j('LeftArm')[1] - .10) & (s.P[:, 1] > .30)); need = np.where(s.P[body, 1] < b.j('Hips')[1] - .06, lap, belly)
        for q, m in (('Left', 1), ('Right', -1)):
            hand = np.flatnonzero((s.D[:, JX[q + 'Hand']] > .3) | ((s.D[:, JX[q + 'ForeArm']] > .5) & (np.linalg.norm(s.P - b.j(q + 'Hand'), axis=1) < .10))); hand = hand[::3]; by = np.zeros((n, 3))
            for _ in range(3):
                off = np.zeros((n, 3)); w = np.zeros(n)
                for i in range(n):
                    B = s.skin(A[i], T[i]); N = s.normals(B); X = B[hand]; d, j = cKDTree(B[body]).query(X); g = ((X - B[body[j]]) * N[body[j]]).sum(1); side = np.linalg.norm(X - B[body[j]] - g[:, None] * N[body[j]], axis=1); p = np.where((d < .08) & (side < .03), need[j] - g, 0); k = p > 0
                    if k.any():
                        v = (N[body[j[k]]] * p[k, None]).sum(0); off[i] = v / np.linalg.norm(v) * p.max()
                a = np.linalg.norm(off, axis=1)
                if a.max() < .003:
                    break
                mode = 'wrap' if loop else 'nearest'; k = maximum_filter1d(a, 9, mode=mode); k = gaussian_filter1d(k, 2.5, mode=mode); d = gaussian_filter1d(off + 1e-6, 4., axis=0, mode=mode); d /= np.linalg.norm(d, axis=1, keepdims=True); wr = A[:, JX[q + 'Hand']] @ b.j(q + 'Hand') + T[:, JX[q + 'Hand']]; A, T = s.reach(A, T, q, wr + d * np.minimum(k, .05)[:, None])
        return A, T

    def normals(s, B):
        n = np.cross(B[s.T[:, 1]] - B[s.T[:, 0]], B[s.T[:, 2]] - B[s.T[:, 0]]); N = np.zeros_like(B)
        for k in range(3):
            for c in range(3):
                N[:, c] += np.bincount(s.T[:, k], n[:, c], len(B))
        return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)

    def closed(s, A, T, part=.72):
        """the end of a round led over into its beginning, joint by joint, so that every limb keeps its length"""
        from scipy.spatial.transform import Rotation as R
        n = len(A); w = np.clip((np.arange(n) / (n - 1) - part) / (1 - part), 0, 1); w = w * w * (3 - 2 * w); L = np.array([A[:, i] if PAR[i] < 0 else np.einsum('nba,nbc->nac', A[:, PAR[i]], A[:, i]) for i in range(22)]); hip = A[:, 0] @ s.at[0] + T[:, 0]; hip = hip * (1 - w[:, None]) + hip[:1] * w[:, None]
        for i in range(22):
            v = R.from_matrix(np.einsum('nba,bc->nac', L[i], L[i, 0])).as_rotvec(); L[i] = L[i] @ R.from_rotvec(v * w[:, None]).as_matrix()
        M = [s.chain(L[:, k], hip[k]) for k in range(n)]; return np.array([q[0] for q in M]), np.array([q[1] for q in M])

    def rows(s, name):
        """a movement's rows: matrices at 20 a second, whether it is a round, how far it goes"""
        f = CACHE + 'rows3_%s_%s.pkl' % (s.sex, name)
        if name not in s._rows:
            if not os.path.exists(f):
                if not hasattr(s, 't'):
                    s.t = mf.Tailor(s.b); s.g = mf.Drape(s.t.cage)
                mf.closed = s.closed
                with contextlib.redirect_stdout(io.StringIO()):
                    A, T, k, loop, went, fps = mf.move(s.t, s.g, name)
                A, T = s.clear(A, T, loop=loop); pickle.dump((A, T, loop, went, fps), open(f, 'wb'))
            s._rows[name] = pickle.load(open(f, 'rb'))
        return s._rows[name]


if __name__ == '__main__':
    import time
    for sex in 'mf':
        m = Man(sex); print(sex, len(m.P), len(m.T), 'flipped' if m.flip else '', {k: int((m.cls == k).sum()) for k in (1, 2, 4)})
        for n in (sys.argv[1:] or ['stand', 'walk', 'cross', 'sit', 'prostrate']):
            t = time.time(); A, T, loop, went, fps = m.rows(n); B = m.skin(A[0], T[0]); print('  ', n, len(A), loop, round(went, 2), 'y', B[:, 1].min().round(3), B[:, 1].max().round(3), 'z', B[:, 2].min().round(2), B[:, 2].max().round(2), round(time.time() - t, 1), 's')
