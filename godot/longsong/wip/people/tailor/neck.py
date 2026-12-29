"""ONE NECK TO A HEAD. The palace's heads end in a stump that was made to go into a collar, each of another shape, and our bodies bring a throat of their own: where both showed they lay through one another.
Here every head loses its stump below the jaw and is given a neck that begins on the line where it was cut and comes down into the breast of our own body, one skin all the way.
   joined(sex, piece, lv) -> the piece's arrays anew      python neck.py: pictures of all of them (out/necks_new.png)"""
import numpy as np, env, sys
from body import Man, JX
from trim import most
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
GRID = ((44, 14), (22, 8), (11, 4)); KEEPS = {}


def jaw(sex, z):
    """how high the under side of the jaw is, from the nape to the chin"""
    return np.interp(z, [-.13, -.06, -.01, .03, .08], [1.700, 1.690, 1.662, 1.645, 1.640]) - (0 if sex == 'm' else .221)


def hits(V, T, y, az, z0):
    """how far it is from the neck's middle line to the skin, level, toward every azimuth of `az` (nan: nothing there), and how the bones share there. The outermost of what is met within a hand's breadth"""
    R = np.full((len(y), len(az)), np.nan); A, B, C = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
    for r, yy in enumerate(y):
        on = (np.minimum(np.minimum(A[:, 1], B[:, 1]), C[:, 1]) <= yy) & (np.maximum(np.maximum(A[:, 1], B[:, 1]), C[:, 1]) >= yy)
        for a_, b_, c_ in zip(A[on], B[on], C[on]):
            s = []
            for p, q in ((a_, b_), (b_, c_), (c_, a_)):
                if (p[1] - yy) * (q[1] - yy) <= 0 and p[1] != q[1]:
                    t = (yy - p[1]) / (q[1] - p[1]); s.append(p + (q - p) * t)
            if len(s) < 2: continue
            p, q = s[0][[0, 2]] - [0, z0[r]], s[1][[0, 2]] - [0, z0[r]]
            for i, a in enumerate(az):
                d = np.array([np.sin(a), np.cos(a)]); n = np.array([d[1], -d[0]]); u, v = p @ n, q @ n
                if u * v <= 0 and u != v:
                    k = u / (u - v); f = (p + (q - p) * k) @ d
                    if 0 < f < .105 and not R[r, i] > f: R[r, i] = f
    return R


def fill(R):
    """what was not met: from its neighbours, round, and then down and up"""
    R = R.copy(); n = R.shape[1]; i = np.arange(n)
    for r in range(len(R)):
        ok = np.isfinite(R[r])
        R[r] = np.interp(i, np.r_[i[ok] - n, i[ok], i[ok] + n], np.tile(R[r][ok], 3)) if ok.sum() > n // 3 else np.nan
    for way in (range(1, len(R)), range(len(R) - 2, -1, -1)):
        for r in way:
            if not np.isfinite(R[r, 0]): R[r] = R[r - 1 if way.step > 0 else r + 1]
    return R


def skin(sex, V, C, sl):
    """is it the neck's own skin (and not hair that hangs there, nor a beard)"""
    pic = sl < .5
    if sex == 'm': return sl < 1.5
    return np.where(pic, C[:, 0] < .47, V[:, 2] > -.047) & (sl < 1.5)


def dense(j, w):
    D = np.zeros((len(j), 22)); w = w / np.maximum(w.sum(1, keepdims=True), 1e-9)
    for c in range(j.shape[1]): np.add.at(D, (np.arange(len(j)), j[:, c].astype(int)), w[:, c])
    return D


class Neck:
    """what all three distances of a head take their neck from"""
    def __init__(s, sex, q, thr):
        """q: the head as get() gives it; thr: our own throat (points, normals, dense shares, triangles)"""
        from scipy.spatial import cKDTree
        s.sex, s.m = sex, Man(sex); s.y0, s.z0 = s.m.b.j('Neck')[1:]; s.k = s.y0 / 1.534; h = s.m.b.j('Head'); y0, z0, k = s.y0, s.z0, s.k; s.na, nr = GRID[0]; s.az = np.arange(s.na) / s.na * 2 * np.pi
        s.lo = y0 - .020 * k; s.foot = lambda a: y0 + k * (.030 - .050 * np.clip(np.cos(a), 0, 1) ** 1.3); s.thr = thr; mids = []      # (its middle line: half way from the throat to the nape, on our own body)
        for y in np.linspace(y0 + .010 * k, y0 + .080 * k, 9):
            e = thr[0][thr[3]]; z_ = []
            for a, b in ((0, 1), (1, 2), (2, 0)):
                p, r = e[:, a], e[:, b]; on = (p[:, 1] - y) * (r[:, 1] - y) <= 0; p, r = p[on], r[on]; t = (y - p[:, 1]) / np.where(p[:, 1] == r[:, 1], 1, r[:, 1] - p[:, 1]); c = p + (r - p) * t[:, None]; z_.append(c[np.abs(c[:, 0]) < .02, 2])
            z_ = np.concatenate(z_)
            if len(z_) > 3: mids.append((y, (z_.min() + z_.max()) / 2))
        s.fit = np.polyfit(*np.array(mids).T, 1); s.zc = lambda y: np.polyval(s.fit, np.clip(y, y0 - .02 * k, y0 + .15 * k))
        s.V, s.C, s.sl = q['v'], q['c'], q['sl'][:, 0]; own = skin(sex, s.V, s.C, s.sl); T = q['i']; T = T[own[T].all(1)]; s.ys = np.linspace(y0 + .19 * k, s.lo, 60)
        RH = hits(s.V, T, s.ys, s.az, s.zc(s.ys)); RT = hits(thr[0], thr[3], s.ys, s.az, s.zc(s.ys)); s.raw = RH, RT; soft = lambda R: .25 * np.roll(R, 1, 1) + .5 * R + .25 * np.roll(R, -1, 1); s.RH, s.RT = soft(fill(np.where(np.isfinite(RH).sum(1, keepdims=True) > s.na * .45, RH, np.nan))), soft(fill(RT))
        s.line = np.array([s.edge(a) for a in s.az]); s.head = cKDTree(s.V[np.unique(T)]); s.hi = np.unique(T); s.hn = q['n']; s.hd = dense(q['j'], q['w'].astype(float)); s.body = cKDTree(thr[0])

    def edge(s, a):
        y = jaw(s.sex, 0.) - .03
        for _ in range(8): y = .5 * y + .5 * (jaw(s.sex, s.zc(y) + np.cos(a) * .058 * s.k) - .016 * s.k)
        return y

    def cut(s, P):
        """how far a point lies above the line"""
        a = np.arctan2(P[:, 0], P[:, 2] - s.zc(P[:, 1])) % (2 * np.pi); return P[:, 1] - np.interp(a, np.r_[s.az, 2 * np.pi], np.r_[s.line, s.line[0]])

    def mesh(s, lv):
        na, nr = GRID[lv]; az = np.arange(na) / na * 2 * np.pi; P, S = [], []; I = lambda R, a, y: np.array([np.interp(-yy, -s.ys, R[:, int(round(aa / (2 * np.pi) * s.na)) % s.na]) for aa, yy in zip(a, y)])
        ln = np.interp(az, np.r_[s.az, 2 * np.pi], np.r_[s.line, s.line[0]])
        ft = s.foot(az)
        for r in range(nr):
            if r == 0: y = ln + .030 * s.k; R = I(s.RH, az, ln - .004) * .90; t = 0.      # (up inside the jaw: some of the heads are open there)
            else: t = (r - 1.) / (nr - 2.); y = (ln + .002) * (1 - t) + ft * t; b = ss(.05, .85, t); R = I(s.RH, az, np.maximum(y, ln - .012)) * (1 - b) + I(s.RT, az, y) * b - .0004 * (r == 1)
            P.append(np.stack([np.sin(az) * R, y, s.zc(y) + np.cos(az) * R], 1)); S.append(np.full(na, t))
        P, S = np.concatenate(P), np.concatenate(S); T = []
        for r in range(nr - 1):
            for i in range(na):
                a, b, c, d = r * na + i, r * na + (i + 1) % na, (r + 1) * na + i, (r + 1) * na + (i + 1) % na; T += [(a, c, b), (b, c, d)]
        T = np.array(T); import fast; N = fast.normals(P, T.astype('i8')); out = P - np.stack([np.zeros(len(P)), P[:, 1], s.zc(P[:, 1])], 1)
        if (N * out).sum() < 0: N, T = -N, T[:, ::-1]
        w = 1 - ss(.0, .30, S); d, i = s.head.query(P); N = N * (1 - w)[:, None] + s.hn[s.hi[i]] * w[:, None]; N /= np.linalg.norm(N, axis=1, keepdims=True)
        db, ib = s.body.query(P); D = s.thr[2][ib] * (1 - w)[:, None] + s.hd[s.hi[i]] * w[:, None]
        sh = np.clip(.62 + (P[:, 1] - (s.y0 - .11)) * 3.2, .55, 1.); chin = np.clip(np.cos(np.arctan2(P[:, 0], P[:, 2] - s.zc(P[:, 1]))), 0, 1); sh = sh * (1 - .30 * chin * (1 - ss(.0, .75, S)))
        return P, N, D, T, sh


def joined(q, neck, lv, sex):
    """the head `q` without its stump, and with the neck"""
    V, T = q['v'], q['i']; own = skin(sex, V, q['c'], q['sl'][:, 0]); f = neck.cut(V); at = {k_: q[k_] for k_ in ('v', 'n', 'uv', 'sl', 'c', 'j', 'w')}; add = {k_: [] for k_ in at}; n = len(V); keep = []; made = {}
    def mid(a, b):
        e = (min(a, b), max(a, b))
        if e not in made:
            t = f[a] / (f[a] - f[b])
            for k_ in at:
                x = at[k_][a] + (at[k_][b].astype(float) - at[k_][a]) * t if k_ not in ('j', 'w') else at[k_][a if t < .5 else b]; add[k_].append(x)
            made[e] = n + len(made)
        return made[e]
    for t in T:
        if not own[t].all() or (f[t] >= 0).all(): keep.append(t); continue
        if (f[t] < 0).all(): continue
        p = []
        for a, b in ((0, 1), (1, 2), (2, 0)):
            a, b = t[a], t[b]
            if f[a] >= 0: p.append(a)
            if (f[a] >= 0) != (f[b] >= 0): p.append(mid(a, b))
        for i in range(1, len(p) - 1): keep.append((p[0], p[i], p[i + 1]))
    at = {k_: np.concatenate([at[k_], np.array(add[k_], at[k_].dtype).reshape(-1, at[k_].shape[1])]) if add[k_] else at[k_] for k_ in at}; keep = np.array(keep)
    P, N, D, NT, sh = neck.mesh(lv); j, w = most(D); u, new = np.unique(keep, return_inverse=True); at = {k_: at[k_][u] for k_ in at}; T = new.reshape(-1, 3); b = len(u); m_ = len(P)
    w8 = np.round(w / w.sum(1, keepdims=True) * 255).astype('u1')
    O = {'v': np.r_[at['v'], P], 'n': np.r_[at['n'], N], 'uv': np.r_[at['uv'], P[:, :2]], 'sl': np.r_[at['sl'], np.tile([1., 2.], (m_, 1))], 'c': np.r_[at['c'], np.c_[np.tile([.838, .678, .528], (m_, 1)), sh]], 'j': np.r_[at['j'], j.astype('u1')], 'w': np.r_[at['w'], w8]}
    way = np.cross(at['v'][T[:, 1]] - at['v'][T[:, 0]], at['v'][T[:, 2]] - at['v'][T[:, 0]]); turned = (way * at['n'][T].mean(1)).sum() > 0; wn = np.cross(P[NT[:, 1]] - P[NT[:, 0]], P[NT[:, 2]] - P[NT[:, 0]]); mine = (wn * N[NT].mean(1)).sum() > 0      # (wound as the head is)
    O['i'] = np.r_[T, (NT if mine == turned else NT[:, ::-1]) + b]; return O


def breast(neck):
    """what is left of our throat below the neck: its triangles"""
    V, N, D, T = neck.thr; a = np.arctan2(V[:, 0], V[:, 2] - neck.zc(V[:, 1])); return T[(V[:, 1] < neck.foot(a) + .010 * neck.k)[T].any(1)]


def bare(sex, q):
    """(pack.py `necked`, on arrays)"""
    import pack
    n = len(q['v']); r = b''.join([q[k_].astype(t).tobytes() for k_, t in (('v', '<f4'), ('n', '<f4'), ('uv', '<f4'), ('sl', '<f4'), ('c', '<f4'))]); r = pack.necked(sex, n, r); q = dict(q); q['c'] = np.frombuffer(r, '<f4', n * 4, n * 40).reshape(n, 4).copy(); return q


def ours(sex):
    z = np.load(env.S + '/tailor/out/game/robe_%s.npz' % sex); D = z['throat_d']; return z['throat'].astype(float), z['throat_n'].astype(float), dense(D[0], D[1].astype(float)), z['throat_t'].astype(int)


def packed(o):
    """its arrays as pieces.bin keeps them"""
    return b''.join([o['v'].astype('<f4').tobytes(), o['n'].astype('<f4').tobytes(), o['uv'].astype('<f4').tobytes(), o['sl'].astype('<f4').tobytes(), o['c'].astype('<f4').tobytes(), o['j'].astype('u1').tobytes(), o['w'].astype('u1').tobytes(), o['i'].astype('<i4').tobytes()])


if __name__ == '__main__':
    from donors import get, P as PAL
    from PIL import Image
    from necks2 import row, H, W, sk
    def draw(V, N, T, C, c, span, px, yaw):
        a = np.radians(yaw); R = np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]]); Q = (V - c) @ R.T; M = N @ R.T; l = np.array([-.45, .55, .70]); l /= np.linalg.norm(l); lit = C * (.35 + .75 * np.clip(M @ l, 0, 1))[:, None]
        Z = np.full((px, px), -9.); I = np.zeros((px, px, 3)) + .12; X, Y = px / 2 + Q[:, 0] * px / span, px / 2 - Q[:, 1] * px / span
        for t in T:
            x, y, z, co = X[t], Y[t], Q[t, 2], lit[t]; x0, x1, y0, y1 = int(max(0, x.min())), int(min(px - 1, x.max() + 1)), int(max(0, y.min())), int(min(px - 1, y.max() + 1)); d = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
            if x1 < x0 or y1 < y0 or d <= 1e-9: continue      # (only what looks this way)
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5); a_ = ((y[1] - y[2]) * (gx - x[2]) + (x[2] - x[1]) * (gy - y[2])) / d; b_ = ((y[2] - y[0]) * (gx - x[2]) + (x[0] - x[2]) * (gy - y[2])) / d; c_ = 1 - a_ - b_
            zz = a_ * z[0] + b_ * z[1] + c_ * z[2]; S = Z[y0:y1 + 1, x0:x1 + 1]; m = (a_ >= 0) & (b_ >= 0) & (c_ >= 0) & (zz > S); S[m] = zz[m]; I[y0:y1 + 1, x0:x1 + 1][m] = (a_[..., None] * co[0] + b_[..., None] * co[1] + c_[..., None] * co[2])[m]
        return Image.fromarray((np.clip(I, 0, 1) ** (1 / 1.0) * 255).astype('u1'))
    keys = sys.argv[1:] or [k for k in sorted(PAL['pieces']) if '/head_' in k and k.endswith('_0/0') and k[0] in 'mf']; ims = []; T0 = {s_: ours(s_) for s_ in 'mf'}
    for k in keys:
        s_ = k[0]; q = bare(s_, get(k)); nk = Neck(s_, get(k), T0[s_]); lv = int(k[-1]); o = joined(q, nk, lv, s_); r = row[k.split('head_')[1].rsplit('_', 1)[0]]
        px_, py_ = np.clip((o['uv'][:, 0] * W).astype(int), 0, W - 1), np.clip((o['uv'][:, 1] * H).astype(int), 0, H - 1) + r * H; pic = sk[py_, px_]; g = np.array([.838, .678, .528]); b = np.clip(-o['c'][:, 2], 0, 1)[:, None] * (o['sl'][:, :1] < .5); col = np.where(o['sl'][:, :1] < .5, pic * (1 - b) + g * b, o['c'][:, :3]) * np.clip(o['c'][:, 3:], .4, 1)
        V, N, D, T = nk.thr; Tb = breast(nk); base = len(o['v']); sh = np.clip(.62 + (V[:, 1] - (nk.y0 - .11)) * 3.2, .55, 1.); v, n = np.r_[o['v'], V], np.r_[o['n'], N]; col = np.r_[col, np.tile(g, (len(V), 1)) * sh[:, None]]
        way = np.cross(V[Tb[:, 1]] - V[Tb[:, 0]], V[Tb[:, 2]] - V[Tb[:, 0]]); Tb = Tb if (way * N[Tb].mean(1)).sum() < 0 else Tb[:, ::-1]; hw = np.cross(o['v'][o['i'][:, 1]] - o['v'][o['i'][:, 0]], o['v'][o['i'][:, 2]] - o['v'][o['i'][:, 0]]); hi = o['i'] if (hw * o['n'][o['i']].mean(1)).sum() < 0 else o['i'][:, ::-1]
        t = np.r_[hi, Tb + base]; print(k, len(q['i']), '->', len(o['i']), 'line %.3f..%.3f' % (nk.line.min(), nk.line.max()), 'lo %.3f' % nk.lo, flush=True)
        for yaw in (0, 40, 180): ims.append(draw(v, n, t, col, np.array([0, nk.y0 + .06, 0.]), .36, 300, yaw))
    o = Image.new('RGB', (300 * 6, 300 * ((len(ims) + 5) // 6)))
    for j, i in enumerate(ims): o.paste(i, (300 * (j % 6), 300 * (j // 6)))
    o.save('out/necks_new.png')
