"""the recorded cloth made into what the game reads.   python bake.py <robe|tunic> <m|f> [movements...]
Every row is taken back off its bones into the pose they were bound in. What is left of a movement is an average and a few shapes with their amounts a row (as many as it takes to lie within four millimetres).
  out/game/<cut>_<sex>.npz: mean (two lines a movement: place and openness; the way it looks, folded into two numbers, and how the weave is squeezed), shape (two lines a shape: place; the way it looks and openness),
  amount (rows of numbers a movement), at (movement -> lines), the points' bones and their shares, and the meshes at four distances: corners (point, place on the cut cloth, part) and triangles"""
import os, sys, time, json, env, moves, numpy as np
from drape import *
from record import dressed, LIST
from trim import Trim, shirt, throat, grid, unit, ridden, most
import thin
SPAN, KMAX, NRM, NEAR, TURN = 4.0, 16, .035, 4.0, 7.0
REC = env.S + '/tailor/out/rec/%s_%s_%s.npz'
POINTS = dict(robe=(6000, 2000, 600, 190), band=(330, 130, 44, 16), girdle=(560, 190, 66, 24), ends0=(56, 24, 10, 4), ends1=(56, 24, 10, 4), sash=(640, 230, 74, 28), apron=(330, 110, 40, 16), cape=(420, 150, 52, 20), plates=(420, 150, 56, 24), flaps=(260, 100, 40, 24), mirror=(140, 60, 14, 4))
PARTS = ['robe', 'band', 'girdle', 'ends0', 'ends1', 'sash', 'apron', 'cape', 'plates', 'flaps', 'mirror']; UNDER = 11      # (the last: what of a robe lies under the plates)


def fold(n):
    """a direction in two numbers"""
    n = n / np.maximum(np.abs(n).sum(-1, keepdims=True), 1e-9); s = np.where(n[..., :2] >= 0, 1., -1.); return np.where(n[..., 2:] >= 0, n[..., :2], (1 - np.abs(n[..., 1::-1])) * s)


class Cloth:
    """one body in its garment with everything that may lie on it: the points, their bones, their triangles by part"""

    def __init__(s, cut, sex):
        s.cut, s.sex = cut, sex; s.m, s.g, s.d = m, g, d = dressed(cut, sex); s.t = t = Trim(d); D = np.zeros((g.n, 22)); D[:, 0] = 1; r = d.ties; n = len(r['w']); D[r['i'][:n]] = r['ride'][1][:n]; D[d.pins[0]] = d.pins[3]; low = g.V[:, 1] < g.vb - .015; D[low] = 0; D[low, 0] = 1
        for _ in range(5):
            E = t.W @ D; D = np.where((np.abs(g.V[:, 1] - g.vb) < .10)[:, None], E, .5 * D + .5 * E)
        s.D = [D]; s.parts = {'robe': g.T}; at = lambda q: (D[q[0]] * q[1][..., None]).sum(-2).reshape(-1, 22)
        lay = {'band': lambda: at((t.band[0], t.band[1])).reshape(-1, 3, 22)[:, [2, 1, 1, 0, 0, 0, 0]].reshape(-1, 22), 'girdle': lambda: t.rides[1], 'ends0': lambda: at(t.end0), 'ends1': lambda: at(t.end1), 'sash': lambda: at(t.sash), 'apron': lambda: at(t.apron), 'cape': lambda: at(t.cape), 'plates': lambda: np.concatenate([at(q) for q in t.plate]), 'flaps': lambda: np.concatenate([at(q) for q in t.flap]), 'mirror': lambda: np.repeat(at(t.plate[0])[16 * 21 + 10][None], len(t.uv['mirror']), 0)}
        for k in t.names:
            s.D.append(lay[k]()); s.parts[k] = t.T[k] + g.n; assert len(s.D[-1]) == t.from_[k][1] - t.from_[k][0], k
        s.D = np.concatenate(s.D); s.ji, s.jw = most(s.D); s.N = len(s.D)
        uv = g.UVc.astype('f8'); d1 = uv[:, 1] - uv[:, 0]; d2 = uv[:, 2] - uv[:, 0]; det = d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]; s.inv = np.stack([np.stack([d2[:, 1], -d2[:, 0]], 1), np.stack([-d1[:, 1], d1[:, 0]], 1)], 1) / det[:, None, None]; s.aw = np.abs(det)

    def bones(s, A, T, on=slice(None)):
        i, w = s.ji[on], s.jw[on]; return (A[i] * w[..., None, None]).sum(1), (T[i] * w[..., None]).sum(1)

    def all(s, X, M):
        """one row as it is worn: (where, which way it looks, how open it lies)"""
        g, t = s.g, s.t; X = t.cinch(X, M); Y = np.vstack([X, t.lay(X, M)]); N = np.zeros_like(Y); N[:g.n] = fast.normals(X, g.T)
        for k in t.names:
            a, b = t.from_[k]; N[g.n + a:g.n + b] = fast.normals(Y[g.n + a:g.n + b], t.T[k] - a)
        Z = X.copy()
        for _ in range(12):
            Z = Z + (t.W @ Z - Z) * .9
        o = np.zeros(s.N); o[:g.n] = np.clip(.62 + ((X - Z) * N[:g.n]).sum(1) / .026, 0, 1); o[g.n:] = .80; return Y, N, o

    def squeezed(s, X):
        """how hard the weave is squeezed at each point and which way (along twice the angle)"""
        g = s.g; x = X[g.T].astype('f8'); e = np.stack([x[:, 1] - x[:, 0], x[:, 2] - x[:, 0]], 2); F = e @ s.inv.transpose(0, 2, 1); c = np.einsum('ikl,ikm->ilm', F, F); q = np.stack([c[:, 0, 0] - 1, c[:, 0, 1], c[:, 1, 1] - 1], 1) * s.aw[:, None]; o = np.zeros((g.n, 3)); w = np.zeros(g.n)
        for j in range(3):
            for a in range(3):
                o[:, a] += np.bincount(g.T[:, j], q[:, a], g.n)
            w += np.bincount(g.T[:, j], s.aw, g.n)
        q = o / np.maximum(w, 1e-12)[:, None]; q = .5 * q + .5 * (s.t.W @ q); mid, dx = .5 * (q[:, 0] + q[:, 2]), .5 * (q[:, 0] - q[:, 2]); dif = np.sqrt(dx * dx + q[:, 1] ** 2 + 1e-12); return (np.maximum(0, dif - mid) / dif)[:, None] * np.stack([dx, q[:, 1]], 1)

    def meshes(s, rows):
        """the parts thinned for four distances, judged in these rows (X, M)"""
        g, t = s.g, s.t; P = np.array([s.all(X, M)[0] for X, M in rows]); o = {}
        for k in [q for q in PARTS if q == 'robe' or q in t.names and not (q == 'sash' and s.cut == 'tunic')]:
            J = [1., 1.]
            if k == 'robe':
                T, Tu, UV, of, pid = g.T, g.Tuv, g.UV, g.of, g.pid; base = 0
            else:
                a, b = t.from_[k]; base = g.n + a; uv = t.uv[k]
                if k == 'girdle':      # (a ring of 80 x 12, and the tuck, 13 x 8)
                    T, Tu, UV, of, pid = thin.ring(80, 12, uv[:960].reshape(80, 12, 2), float(uv[1 * 12, 0] - uv[0, 0]) * 80); T, Tu = T[:, ::-1], Tu[:, ::-1]; m = len(of); T2 = grid(13, 8)[:, ::-1]
                    Tu = np.concatenate([Tu, T2 + m]); T = np.concatenate([T, T2 + 960]); UV = np.concatenate([UV, uv[960:] + [9., 0]]); of = np.r_[of, np.arange(104) + 960]; pid = np.r_[pid, np.full(104, 2)]; J = [1., 3.]
                elif k == 'cape':
                    n = len(t.cape[0]); T, Tu, UV, of, pid = thin.ring(n, 12, uv.reshape(n, 12, 2), t.cape_round); T, Tu = T[:, ::-1], Tu[:, ::-1]; UV = UV * [.35, 1.]; J = [1., 1.]
                else:
                    T = t.T[k] - a; Tu, UV, of, pid = T.copy(), uv.copy(), np.arange(b - a), np.zeros(b - a, int)
                    if k in t.pid:
                        pid = t.pid[k]
                    if k == 'mirror':      # (its edge goes straight back: laid flat to be judged)
                        UV = UV.reshape(-1, 9, 2); UV[:, 8] *= 1.06; UV[:, 0] = UV[:, 1] * .02; UV = UV.reshape(-1, 2)
                    if k == 'band':      # (its lower edge is turned under: laid flat to be judged)
                        UV = UV.reshape(-1, 7, 2); UV[:, 6, 1] = -.024; UV = UV.reshape(-1, 2)
            n = len(np.unique(of[Tu])); Q = P[:, base:base + (g.n if k == 'robe' else t.from_[k][1] - t.from_[k][0])]; q = thin.Mesh(Q, T, Tu, UV * J, of, pid); lv = []
            for want in POINTS[k]:
                a, b = q.to(min(want, n)); lv.append((a + base, b))
            o[k] = dict(levels=lv, UV=uv if k in ('band', 'mirror') else UV * [1 / .35, 1.] if k == 'cape' else UV, of=of + base, pid=pid)
        s.keep = np.unique(np.concatenate([o[k]['levels'][0][0].ravel() for k in o])); s.new = np.full(s.N, -1); s.new[s.keep] = np.arange(len(s.keep)); return o


def edges(c, part, uv, pid, p=None):
    """for every corner of a part: (metres to one kind of edge, metres along it, metres to another, metres along that). robe: hem, cuff; band: its fold, its lower edge; girdle, ends, sash, apron: the sides, the ends"""
    g = c.g; x, y = uv[:, 0], uv[:, 1]; o = np.zeros((len(uv), 4))
    if part in c.t.rimmed:
        return c.t.rimmed[part][p]
    if part == 'robe':
        o = np.stack([y - np.interp(np.abs(x), *g.hem_line), x, g.L - np.abs(x), y], 1)
    elif part == 'band':
        o = np.stack([y, x, c.t.wide - y, x], 1)
    elif part == 'girdle':
        h = np.abs(c.t.uv['girdle'][:960, 1]).max(); o = np.stack([h - np.abs(y), x, np.full(len(x), 9.), x], 1); q = pid == 2; o[q] = np.stack([.0205 - np.abs(x[q] - 9.), y[q], .09 - y[q], x[q]], 1)
    elif part.startswith('ends'):
        o = np.stack([np.abs(c.t.uv[part][:, 0]).max() - np.abs(x), -y, y - c.t.uv[part][:, 1].min(), x], 1)
    elif part == 'sash':
        a, b = c.t.uv['sash'].min(0), c.t.uv['sash'].max(0); o = np.stack([np.minimum(y - a[1], b[1] - y), x, np.minimum(x - a[0], b[0] - x), y], 1)
    elif part == 'apron':
        a, b = c.t.uv['apron'].min(0), c.t.uv['apron'].max(0); half = np.interp(y, *c.t.apron_half); o = np.stack([half - np.abs(x), y, np.minimum(y - a[1], b[1] - y), x], 1)
    return o


def pack(c, q, log=print):
    """one movement: (two lines of average, lines of shapes, amounts a row)"""
    X = np.load(REC % (c.cut, c.sex, q))['X'].astype('f4') / 1e4; A, T, loop, *_ = c.m.rows(q); n = len(X); assert n == len(A), (q, n, len(A)); on = c.keep; K = len(on); F = np.zeros((n, K, 7), 'f4'); RR = np.zeros((n, K, 3, 3), 'f4'); S = np.zeros((c.N, 2))
    for i in range(n):
        Y, N, o = c.all(X[i], (A[i], T[i])); R, t = c.bones(A[i], T[i], on); I = np.linalg.inv(R); F[i, :, :3] = np.einsum('nab,nb->na', I, Y[on] - t); F[i, :, 3:6] = unit(np.einsum('nab,nb->na', I, N[on])) * NRM; F[i, :, 6] = o[on] * NRM; RR[i] = R
        if i % 4 == 0:
            S[:c.g.n] += c.squeezed(X[i]) / len(range(0, n, 4))
    gap = np.abs(F[-1, :, :3] - F[0, :, :3]).max()
    if loop and gap > .003:      # (a round that could not be run in: its end is led over into its beginning)
        m = min(14, n // 3); w = smooth(np.arange(1, m + 1) / m)[:, None, None]; F[-m:] = F[-m:] * (1 - w) + F[:1] * w
    mean = F.mean(0); Y = (F - mean).reshape(n, -1); w, V = np.linalg.eigh((Y @ Y.T).astype('f8')); o = np.argsort(-w)[:KMAX]; V = V[:, o]; got = None
    for k in range(1, KMAX + 1):
        E = (Y - V[:, :k] @ (V[:, :k].T @ Y)).reshape(n, K, 7); mm = 1000 * np.sqrt((np.einsum('rnab,rnb->rna', RR, E[:, :, :3]) ** 2).sum(2).mean()); dg = np.degrees(np.sqrt((E[:, :, 3:6] ** 2).sum(2).mean()) / NRM)
        if (mm < NEAR and dg < TURN) or k == KMAX:
            break
    B = (V[:, :k].T @ Y).reshape(k, K, 7); sp = np.abs(B[:, :, :3]).max((1, 2)); sn = np.abs(B[:, :, 3:]).max((1, 2)); amt = np.stack([V[:, :k] * sp, V[:, :k] * sn / NRM], 2).astype('f4'); by = lambda v: (np.clip(np.round(v * 127), -127, 127) + 128).astype('u1')
    L = np.zeros((2 * k, K, 4), 'u1'); L[0::2, :, :3] = by(B[:, :, :3] / sp[:, None, None]); L[0::2, :, 3] = 128; L[1::2] = by(B[:, :, 3:] / sn[:, None, None])
    M = np.zeros((2, K, 4)); M[0, :, :3] = mean[:, :3] / SPAN + .5; M[0, :, 3] = np.clip(mean[:, 6] / NRM, 0, 1); M[1, :, :2] = fold(unit(mean[:, 3:6])) * .5 + .5; M[1, :, 2:] = np.clip(S[on], -1, 1) * .5 + .5; over = np.abs(M[0, :, :3] - .5).max() * SPAN
    log('  %-9s %3d rows %2d shapes  off by %.1f mm, %.1f degrees; round closed %.1f cm; reaches %.2f m' % (q, n, k, mm, dg, gap * 100, over), flush=True); assert over < SPAN / 2; return np.round(M * 65535).astype('u2'), L, amt


# the postures a mesh is thinned by: it has to look well in all of them
JUDGED = (('talk', .3), ('walk', .1), ('walk', .6), ('bow', .4), ('debate', .3), ('kora', .7), ('sack', .4), ('sweep', .5), ('plant', .5), ('greet', .5), ('orate', .4), ('tell', .5), ('sit', .5), ('cross', .5), ('prostrate', .5), ('write', .5), ('chant', .5), ('spar', .5), ('kata', .3), ('beat', .5))


def main(cut, sex, names):
    t0 = time.time(); c = Cloth(cut, sex); g, m, have = c.g, c.m, lambda q: os.path.exists(REC % (cut, sex, q)); names = [q for q in names if have(q)]; row = lambda q, f: (lambda X, M, i: (X[i].astype('f8') / 1e4, (M[0][i], M[1][i])))(np.load(REC % (cut, sex, q))['X'], c.m.rows(q), int(f * len(c.m.rows(q)[0])))
    o = c.meshes([row(q, f) for q, f in JUDGED if have(q)]); print(cut, sex, c.N, 'points,', len(c.keep), 'kept;', {k: [len(a) for a, _ in o[k]['levels']] for k in o}, '%.0f s' % (time.time() - t0), flush=True)
    mean, shape, amount, at, nm, ns, na = [], [], [], {}, 0, 0, 0
    for q in names:
        M, L, a = pack(c, q); pad = np.zeros((len(a), KMAX, 2), 'f4'); pad[:, :a.shape[1]] = a; at[q] = [nm, ns, a.shape[1], na, len(a)]; mean.append(M); shape.append(L); amount.append(pad); nm += 2; ns += len(L); na += len(a)
    stood = c.all(*row('folded' if 'folded' in names else names[0], 0))[0][:, 1]; arm = np.zeros(c.N); arm[:g.n] = g.sleeve      # (how high each point hangs when one stands: for the dust; how far out on the arm it is)
    rest = c.d.sc.rest[:c.d.sc.n]; col, D1, T1, uv1 = shirt(m, rest); thr = throat(m, rest); out = {}
    for lv in range(4):
        V, I, base = [], [], 0
        for k in o:
            T, Tu = o[k]['levels'][lv]; u, new = np.unique(Tu, return_inverse=True); p = o[k]['of'][u]; ji, jw = c.ji[p], c.jw[p]; uv, pid = o[k]['UV'][u], o[k]['pid'][u]
            V.append(np.c_[c.new[p], uv, pid, np.full(len(u), PARTS.index(k)), ji, np.round(jw * 255), edges(c, k, uv, pid, p - (0 if k == 'robe' else g.n + c.t.from_[k][0])), stood[p], arm[p]]); j = np.full(len(T), PARTS.index(k))
            if k == 'robe' and hasattr(c.t, 'over'):
                q = o[k]['UV'][Tu]; j[c.t.over(q[:, :, 0], q[:, :, 1], o[k]['pid'][Tu[:, :1]] == 1).all(1)] = UNDER
            I.append(np.c_[new.reshape(-1, 3) + base, j]); base += len(u)
        out['v%d' % lv] = np.concatenate(V).astype('f4'); out['i%d' % lv] = np.concatenate(I).astype('i4')
    os.makedirs(env.S + '/tailor/out/game', exist_ok=True); f = env.S + '/tailor/out/game/%s_%s.npz' % (cut, sex); info = dict(L=float(g.L), hem=[list(map(float, q)) for q in g.hem_line], belt=float(g.vb), k=float(g.k), w=float(g.w), top=float(g.top_y), span=SPAN)
    np.savez(f, mean=np.concatenate(mean), shape=np.concatenate(shape), amount=np.concatenate(amount), at=json.dumps(at), cut=json.dumps(info), collar=col, collar_d=np.stack(most(D1)).astype('f4'), collar_t=T1, collar_uv=uv1, throat=thr[0], throat_n=thr[1], throat_d=np.stack(most(thr[2])).astype('f4'), throat_t=thr[3], **out)
    print('%d movements, %d shapes, %.1f MB, packed %.1f MB, %.0f s' % (len(names), ns // 2, sum(a.nbytes for a in mean + shape) / 1e6, os.path.getsize(f) / 1e6, time.time() - t0))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3:] or LIST[sys.argv[1]].split())
