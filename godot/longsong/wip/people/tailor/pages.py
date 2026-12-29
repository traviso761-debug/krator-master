"""what was recorded (record.py) made into what the game reads: every row of cloth taken back off its bones into the pose they were bound in; per kind of posture an average and a few shapes
that make up the rest; meshes at three distances whose corners know which point of the cloth they are.   python pages.py <m|f>"""
import os, sys, time, json, env, moves, numpy as np
from scipy.spatial import Delaunay, cKDTree
from drape import *
from record import dressed, LIST
from trim import Trim, shirt, grid, unit, ridden
KIND = dict(UP='stand wait behind folded talk tell agree orate lamp bear sweep stir knead water paint peer eat applaud watch debate radio cipher point tinker lens pour spear beat crank saw bellows cheer clapup laugh argue kata spar block yoke yoke2',
            WALK='walk stroll pace tray sack basket kora litter litter2', BEND='bow greet give mend draw plant unload', CHAIR='sit sit2 sittalk sitdrink read write count doze hark rub clap', LAP='cross chant nod horn sup gab scribe study listen clapon', FLOOR='pray prostrate kneel kneel2')
SHAPES = dict(UP=24, WALK=12, BEND=16, CHAIR=14, LAP=14, FLOOR=16); NRM = .035
REC = env.S + '/tailor/out/rec/robe_%s_%s.npz'


def most(D, n=4):
    """the n largest shares of each, made one again"""
    i = np.argsort(-D, axis=1)[:, :n]; w = np.take_along_axis(D, i, 1); w = np.where(w < .012, 0, w); w /= w.sum(1, keepdims=True); q = np.round(w * 255); q[:, 0] += 255 - q.sum(1); return i, q / 255.


class Cloth:
    """one body in its robe with everything that may lie on it: the points, their bones, their triangles by part"""

    def __init__(s, sex):
        s.sex = sex; s.m, s.g, s.d = m, g, d = dressed('robe', sex); s.t = t = Trim(d); D = np.zeros((g.n, 22)); D[:, 0] = 1; r = d.ties; n = len(r['w']); D[r['i'][:n]] = r['ride'][1][:n]; D[d.pins[0]] = d.pins[3]; low = g.V[:, 1] < g.vb - .015; D[low] = 0; D[low, 0] = 1
        for _ in range(5):
            E = t.W @ D; D = np.where((np.abs(g.V[:, 1] - g.vb) < .10)[:, None], E, .5 * D + .5 * E)
        s.D = [D]; s.parts = {'robe': g.T}; at = lambda q: (D[q[0]] * q[1][..., None]).sum(-2).reshape(-1, 22)
        lay = {'band': lambda: np.repeat(at((s.t.band[0], s.t.band[1])).reshape(-1, 3, 22)[:, [2, 1, 1, 0, 0, 0, 0]].reshape(-1, 22), 1, 0), 'girdle': lambda: t.rides[1], 'ends0': lambda: at(t.end0), 'ends1': lambda: at(t.end1), 'sash': lambda: at(t.sash), 'apron': lambda: at(t.apron)}
        for k in t.names:
            s.D.append(lay[k]()); s.parts[k] = t.T[k] + g.n; assert len(s.D[-1]) == t.from_[k][1] - t.from_[k][0], k
        s.moving = g.n + t.n; s.D = np.concatenate(s.D); s.ji, s.jw = most(s.D); s.N = len(s.D); s.T = np.concatenate(list(s.parts.values()))

    def bones(s, A, T):
        """each point's blend of its bones in one row: (N,3,3), (N,3)"""
        return (A[s.ji] * s.jw[..., None, None]).sum(1), (T[s.ji] * s.jw[..., None]).sum(1)

    def row(s, X, M):
        """one row, off its bones: (where, which way it looks, how deep it lies in a fold)"""
        g, t = s.g, s.t; Y = np.vstack([X, t.lay(X, M)]); N = np.zeros_like(Y); N[:g.n] = fast.normals(X, g.T)
        for k in t.names:
            a, b = t.from_[k]; N[g.n + a:g.n + b] = fast.normals(Y[g.n + a:g.n + b], t.T[k] - a)
        Z = X.copy()
        for _ in range(12):
            Z = Z + (t.W @ Z - Z) * .9
        deep = np.zeros(s.N); deep[:g.n] = np.clip(.5 + ((X - Z) * N[:g.n]).sum(1) / .030, 0, 1); deep[g.n:] = .62; R, o = s.bones(*M); I = np.linalg.inv(R); P = np.einsum('nab,nb->na', I, Y - o); Q = unit(np.einsum('nab,nb->na', I, N)); return P, Q, deep

    def on(s, P, Q, M):
        R, o = s.bones(*M); return np.einsum('nab,nb->na', R, P) + o, unit(np.einsum('nab,nb->na', R, Q))


def family(c, names, k, log=print):
    """the rows of these movements as an average and k shapes: (average (N,7), shapes (k,N,7), parts of each row (rows,k), which rows are whose)"""
    F, at, n = [], {}, 0
    for q in names:
        X = np.load(REC % (c.sex, q))['X'].astype('f4') / 1e4; A, T, loop, *_ = c.m.rows(q); assert len(X) == len(A), (q, len(X), len(A)); Y = np.zeros((len(X), c.N, 7), 'f4')
        for i in range(len(X)):
            P, Q, h = c.row(X[i], (A[i], T[i])); Y[i, :, :3], Y[i, :, 3:6], Y[i, :, 6] = P, Q * NRM, h * .02
        if loop and np.abs(Y[-1] - Y[0]).max() > .004:      # (a round that could not be run in: its end is led over into its beginning)
            q_ = min(14, len(Y) // 3); w = smooth(np.arange(1, q_ + 1) / q_)[:, None, None]; Y[-q_:] = Y[-q_:] * (1 - w) + Y[:1] * w
        F.append(Y); at[q] = (n, len(X)); n += len(X)
    F = np.concatenate(F); mean = F.mean(0); F -= mean; G = np.zeros((n, n)); 
    for a in range(0, c.N, 1500):
        B = F[:, a:a + 1500].reshape(n, -1); G += B @ B.T
    w, V = np.linalg.eigh(G); k = min(k, n - 1); o = np.argsort(-w)[:k]; V = V[:, o]; S = np.stack([(V[:, j] @ F.reshape(n, -1)).reshape(c.N, 7) for j in range(k)]); kept = w[o].sum() / max(w.sum(), 1e-12)
    big = np.abs(V).max(0); C = V / big; S = S * big[:, None, None]; E = F - np.tensordot(C, S, 1); e = np.linalg.norm(E[:, :, :3], axis=2) * 1000; en = np.linalg.norm(E[:, :, 3:6], axis=2) / NRM
    log('  %d rows, %d shapes hold %.1f %%: off by %.1f mm (rms), %.1f (one in a hundred); turned by %.1f degrees' % (n, k, 100 * kept, np.sqrt((e ** 2).mean()), np.percentile(e, 99), np.degrees(np.sqrt((en ** 2).mean()))))
    for q, (a, b) in at.items():
        log('      %-9s %4.1f mm, %4.1f degrees' % (q, np.sqrt((e[a:a + b] ** 2).mean()), np.degrees(np.sqrt((en[a:a + b] ** 2).mean()))))
    return mean, S, C, at


if __name__ == '__main__':
    sex = sys.argv[1]; t0 = time.time(); c = Cloth(sex); print(sex, c.N, 'points', {k: len(v) for k, v in c.parts.items()}, '%.0f s' % (time.time() - t0))
    for f, names in KIND.items():
        names = [q for q in names.split() if os.path.exists(REC % (sex, q))]
        if names:
            print(f, names); family(c, names, SHAPES[f] if len(sys.argv) < 3 else int(sys.argv[2])); print('   %.0f s' % (time.time() - t0))
