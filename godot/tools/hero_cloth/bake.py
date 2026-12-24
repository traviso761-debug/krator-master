"""bake: from simulated frames to what the game plays back.

Every garment frame is carried back to the rest pose, so what is left is only what the cloth does of itself. Those frames are reduced to an
average and a few dozen shapes; the normals, the light that reaches each point and the way the weave is squeezed are fitted to the same
amounts. The game stores the amounts for each point of the stride and mixes them as it mixes the clips.

python bake.py <body.glb> <anims.glb> <gaits.npz> <sim folder> <kit.npz (leather.py)> <out.npz>
"""
import sys
import time
import numpy as np
import scipy.sparse as sp
import dress as D
import herolib as H
import solver as S
import stage as St

GAITS = ('stroll', 'walk', 'brisk', 'jog', 'run'); PH = 64
SHAPES = dict(braccae=40, tunica=72, focale=40, lacinia=32)
PINCH = dict(braccae=(.55, .82), tunica=(.55, .82), focale=(.40, .65), lacinia=(.50, .78))      # how crushed a spot is before it is smoothed (see tidy)
IDLE_STEP = 4                                                              # idle amounts are kept every fourth frame


def graph(g):
    e, _ = S.edges_of(g.T); A = sp.coo_matrix((np.ones(2 * len(e)), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(g.n, g.n)).tocsr()
    return sp.diags(.5 / np.maximum(1, np.asarray(A.sum(1)).ravel())) @ A + sp.diags(np.full(g.n, .5))


def weigh(st, w, X, B, uvn):
    """bones for each cloth point: those of the skin it lies on, smoothed along the cloth, most of all in the skirt"""
    j = st.b.joints; dom = np.array(j)[st.dom]; n = w.name
    arm = np.isin(dom, ['LeftArm', 'RightArm', 'LeftForeArm', 'RightForeArm']); hand = np.array(['Hand' in x for x in dom]); head = dom == 'Head'
    leg = np.isin(dom, ['LeftUpLeg', 'RightUpLeg', 'LeftLeg', 'RightLeg', 'LeftFoot', 'RightFoot', 'LeftToeBase', 'RightToeBase'])
    J = np.zeros((len(X), 6), 'i8'); W = np.zeros((len(X), 6)); full = np.zeros((len(X), len(j)))

    def put(m, only, k=8):
        if m.any():
            a, b = st.weights(X[m], only, k, B); np.add.at(full, (np.flatnonzero(m)[:, None], a), b)
    u, v = np.abs(uvn[:, 0]), uvn[:, 1]
    if n == 'tunica':
        put(u > .42, arm); put((u <= .42) & (v > 1.10), ~hand & ~head & ~leg); put((u <= .42) & (v <= 1.10), ~hand & ~arm & ~head)
    elif n == 'braccae':
        put(w.g_side == 1, ~hand & ~arm & ~np.char.startswith(dom, 'Right')); put(w.g_side == 2, ~hand & ~arm & ~np.char.startswith(dom, 'Left')); put(w.g_side == 3, ~hand & ~arm)
    else:
        put(np.ones(len(X), bool), ~hand & ~arm & ~leg, 16)
    A = graph(w.g)
    for k in range(260):                                                   # the skirt swings from the hips more than from either thigh
        m = np.ones(len(X)) if k < 24 else (ss(1.03, .92, v) if n == 'tunica' else np.zeros(len(X)))
        if k >= 24 and n != 'tunica':
            break
        full += (A @ full - full) * m[:, None]
    if n == 'lacinia':
        full[:] = 0; full[:, st.b.ix['Spine2']] = .72; full[:, st.b.ix['Spine1']] = .28 * ss(1.40, 1.15, v); full[:, st.b.ix['Spine2']] += .28 - full[:, st.b.ix['Spine1']]
    o = np.argsort(-full, 1)[:, :6]; W = np.take_along_axis(full, o, 1); return o, W / W.sum(1, keepdims=True)


ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))


def blend6(M, J, W):
    return np.einsum('ij,ijkl->ikl', W, M[J][:, :, :3])


def tangents(g):
    """Two sparse nets that take the points' places to the surface's two tangents at each point: how a place changes along the cloth, by
    least squares over the points next to it laid flat round it. A tangent goes with the amounts as a place does; a normal does not."""
    ring = [dict() for _ in range(g.n)]; uv = g.UVc.astype('f8')
    for t, c in zip(g.T.tolist(), uv):
        for k in range(3):
            a, b, d = c[k], c[(k + 1) % 3], c[(k + 2) % 3]; p, q = b - a, d - a; lp, lq = np.hypot(*p), np.hypot(*q)
            ring[t[k]][t[(k + 1) % 3]] = (t[(k + 2) % 3], np.arccos(np.clip(p @ q / (lp * lq + 1e-15), -1, 1)), lp, lq)
    I, J, C = [], [], []
    for i, R_ in enumerate(ring):
        if not R_:
            continue
        ends = {v[0] for v in R_.values()}; todo = dict(R_); at = {}; ph = 0.; first = next((j for j in R_ if j not in ends), None); closed = first is None; j = first if first is not None else next(iter(R_))
        while todo:
            if j not in todo:
                j = next(iter(todo)); closed = False
            k, w, a, b = todo.pop(j); at.setdefault(j, (ph, a)); ph += w; at.setdefault(k, (ph, b)); j = k
        s = 2 * np.pi / ph if closed and ph > 0 else 1.; js = list(at); X = np.array([(l * np.cos(p * s), l * np.sin(p * s)) for p, l in at.values()]); w = 1 / np.maximum(1e-9, (X * X).sum(1))
        M = np.linalg.inv((X * w[:, None]).T @ X + np.eye(2) * 1e-6); c = (X * w[:, None]) @ M; I += [i] * (len(js) + 1); J += js + [i]; C += c.tolist() + [(-c.sum(0)).tolist()]
    C = np.array(C); return [sp.coo_matrix((C[:, k], (I, J)), shape=(g.n, g.n)).tocsr() for k in range(2)]


def unit(v):
    return v / np.maximum(1e-9, np.linalg.norm(v, axis=-1, keepdims=True))


def tidy(x, T, VT, A, lo, hi):
    """Where cloth is pinched (an armpit, the crook of an elbow) the net is crushed into spikes no weave would make: smoothed there, and only there."""
    e = np.cross(x[T[:, 1]] - x[T[:, 0]], x[T[:, 2]] - x[T[:, 0]]); e /= np.linalg.norm(e, axis=1, keepdims=True) + 1e-12
    flat = np.linalg.norm(VT @ e, axis=1) / np.maximum(1, np.asarray(VT.sum(1)).ravel()); s = ss(hi, lo, flat)      # 1 where the triangles round a point face every way
    s = np.maximum(s, .8 * (A @ s)); s = (A @ s + s) * .5
    for _ in range(12):
        x = x + (.6 * s)[:, None] * (A @ x - x)
    return x


def slopes(g):
    """What turns the two sides of each triangle into its slopes along the pattern, for the squeeze of the weave, and twice its size there.
    FAULT, kept because hero.bin was baked with it and its finest wrinkles tuned by eye on it (hero_cloth.gdshader's gate): this is the transpose
    of what it should be, so the squeeze is told askew. Turn it over (transpose(0, 2, 1)) when the first man is next baked, and set the gate again."""
    uv = g.UVc.astype('f8'); d1 = uv[:, 1] - uv[:, 0]; d2 = uv[:, 2] - uv[:, 0]; det = d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]; return np.stack([np.stack([d2[:, 1], -d1[:, 1]], 1), np.stack([-d2[:, 0], d1[:, 0]], 1)], 1) / det[:, None, None], det


def vertex_tri(T, n):
    r = np.repeat(np.arange(len(T)), 3); return sp.coo_matrix((np.ones(3 * len(T)), (T.ravel(), r)), shape=(n, len(T))).tocsr()


def main(body, anims, gaits, sims, kit, out):
    t0 = time.time(); st = St.Stage(body, anims); G = D.Gaits(gaits); W = D.izani(st); K = np.load(kit); names = [w.name for w in W]; Z = {}; R = {}
    for p in ('idle', 'walks', 'runs', 'gusts'):
        z = np.load('%s/sim_%s.npz' % (sims, p), allow_pickle=True); Z[p] = {k: z[k] for k in ['keep', 'start', 'q', 't'] + names}
    q0, tt0 = Z['idle']['q'], Z['idle']['t']; f0 = int(Z['idle']['keep'][0][1]); B0 = st.verts(st.mats(q0[f0], tt0[f0]))
    side = np.zeros(W[0].g.n, 'i8'); np.bitwise_or.at(side, W[0].g.of, np.where(W[0].g.pid < 2, 1, 2)); W[0].g_side = side
    net = {}
    for w in W:
        A = graph(w.g) * 2 - sp.identity(w.g.n); net[w.name] = (w.g.T, vertex_tri(w.g.T, w.g.n), A.tocsr()) + PINCH[w.name]
    worn = lambda p, name, f: tidy(Z[p][name][f - int(Z[p]['start'])].astype('f8'), *net[name])
    # which frames, as (part, frame in part's own count, clip, phase)
    clips = {}
    for p in ('idle', 'walks', 'runs'):
        for name, a, n, k in Z[p]['keep']:
            clips[str(name)] = (p, int(a), int(n), int(k))
    gk = Z['gusts']['keep'][0]; ga, gn = int(gk[1]), int(gk[2]); gust = np.arange(ga, ga + gn, 2)
    look = []                                                              # frames the light is traced in
    for c, (p, a, n, k) in clips.items():
        look += [(p, a + int(x)) for x in np.linspace(0, n - 1, 40 if c == 'idle' else 26).round()]
    look += [('gusts', int(x)) for x in gust[::14]]
    M = {p: None for p in Z}
    skin = lambda p, f: st.mats(Z[p]['q'][f], Z[p]['t'][f])
    Rk = {}                                                                # what is rigid to the body and casts shade: boots, belt
    solids = [(K[s + '_V'].astype('f8'), K[s + '_F'], K[s + '_J'], K[s + '_W']) for s in ('Left', 'Right')]
    hidden = np.isin(st.dom, [st.b.ix[x] for x in ('Hips', 'Spine', 'Spine1', 'LeftUpLeg', 'RightUpLeg', 'LeftLeg', 'RightLeg', 'LeftFoot', 'RightFoot', 'LeftToeBase', 'RightToeBase')])
    Tb = st.T[~hidden[st.T].all(1)]
    from igl import embree
    shade = {n: {} for n in names}; bodyao = []; kitao = [[], []]
    allV = {}
    for li, (p, f) in enumerate(look):
        m = skin(p, f); V = [st.verts(m)]; F = [Tb]; n = len(V[0]); pos = {}
        for w in W:
            x = worn(p, w.name, f); V.append(x); F.append((w.g.T if w.name != 'braccae' else w.g.T[(w.c.uvn[w.g.T][:, :, 1] > .298).all(1)]) + n);      # what is tucked in the boot shades nothing: the game does not draw it
            pos[w.name] = (x, H.tri_normals(x, w.g.T)); n += len(x)
        ks = []
        for v, t, j, ww in solids:
            a = St.Stage.blend(m, j, ww); x = np.einsum('ikl,il->ik', a[:, :, :3], v) + a[:, :, 3]; V.append(x); F.append(t + n); ks.append((x, H.tri_normals(x, t))); n += len(x)
        lo = min(ks[0][0][:, 1].min(), ks[1][0][:, 1].min()); c = V[0].mean(0)                                              # the ground he stands on
        V.append(np.array([[c[0] - 9, lo, c[2] - 9], [c[0] + 9, lo, c[2] - 9], [c[0] + 9, lo, c[2] + 9], [c[0] - 9, lo, c[2] + 9]])); F.append(np.array([[0, 2, 1], [0, 3, 2]]) + n)
        V = np.asfortranarray(np.vstack(V)); F = np.asfortranarray(np.vstack(F).astype('i4'))
        ao = lambda x, nn, off, s: 1 - embree.ambient_occlusion(V, F, np.asfortranarray(x + nn * off), np.asfortranarray(nn), s).astype('f4')
        for w in W:
            shade[w.name][(p, f)] = ao(*pos[w.name], .0035, 72)
        if li % 9 == 0:
            bodyao.append(ao(st.verts(m), H.tri_normals(st.verts(m), st.T), .002, 96))
            for i, k in enumerate(ks):
                kitao[i].append(ao(*k, .002, 64))
    print('light traced in', len(look), 'frames %.0fs' % (time.time() - t0), flush=True)
    R['body_ao'] = np.mean(bodyao, 0); R['Left_ao'] = np.mean(kitao[0], 0); R['Right_ao'] = np.mean(kitao[1], 0)
    for w in W:
        g = w.g; n = g.n; name = w.name; X0 = worn('idle', name, f0); J, Wt = weigh(st, w, X0, B0, w.c.uvn)
        VT = vertex_tri(g.T, n); Sm = graph(g); Dt = tangents(g)

        def back(p, f, full=True):
            m = skin(p, f); A = blend6(m, J, Wt); x = worn(p, name, f); A3 = np.linalg.inv(A[:, :, :3])
            b = np.einsum('ikl,il->ik', A3, x - A[:, :, 3])
            if not full:
                return b
            return b, np.concatenate([np.einsum('ikl,il->ik', A3, d @ x) for d in Dt], 1)
        X, Nn, tag = [], [], {}
        for c in ('idle',) + GAITS:
            p, a, k, ov = clips[c]; x, y = zip(*(back(p, a + i) for i in range(k + ov))); x = np.array(x); y = np.array(y)
            s = ss(0, 1, (np.arange(ov) + .5) / ov)[:, None, None]; x[:ov] = x[k:k + ov] * (1 - s) + x[:ov] * s; y[:ov] = y[k:k + ov] * (1 - s) + y[:ov] * s
            tag[c] = (len(np.vstack(X)) if X else 0, k); X.append(x[:k].astype('f4')); Nn.append(y[:k].astype('f4'))
        x, y = zip(*(back('gusts', int(f)) for f in gust)); tag['gusts'] = (sum(len(q) for q in X), len(gust)); X.append(np.array(x, 'f4')); Nn.append(np.array(y, 'f4'))
        X = np.concatenate(X); Nn = np.concatenate(Nn); nf = len(X)
        fw = np.ones(nf); fw[tag['idle'][0]:tag['idle'][0] + tag['idle'][1]] = .5; fw[tag['gusts'][0]:] = .45
        area = np.asarray(VT @ np.linalg.norm(np.cross(X[0][g.T[:, 1]] - X[0][g.T[:, 0]], X[0][g.T[:, 2]] - X[0][g.T[:, 0]]), axis=1)).ravel(); area = np.sqrt(area / area.mean())
        mean = np.average(X, axis=0, weights=fw); Y = ((X - mean) * area[None, :, None] * np.sqrt(fw)[:, None, None]).reshape(nf, -1).astype('f4')
        ev, U = np.linalg.eigh((Y @ Y.T).astype('f8')); o = np.argsort(-ev)[:SHAPES[name]]; k = len(o)
        B = (U[:, o].T.astype('f4') @ Y).reshape(k, n, 3) / area[None, :, None]; sc = np.linalg.norm(B.reshape(k, -1), axis=1) / np.sqrt(n); B /= sc[:, None, None]
        Bw = (B * area[None, :, None]).reshape(k, -1); am = np.linalg.solve((Bw @ Bw.T).astype('f8'), (Bw @ ((X - mean) * area[None, :, None]).reshape(nf, -1).T).astype('f8')).T   # frames x shapes, metres rms
        err = np.linalg.norm(mean + np.tensordot(am.astype('f4'), B, 1) - X, axis=2) * 1000
        if '--curve' in sys.argv:                                          # what more or fewer shapes would give
            for q in (16, 24, 36, 48, 72):
                if q < k:
                    print('    %2d shapes: mm 50/95/99.9%% %s' % (q, np.percentile(np.linalg.norm(((X[::7] - mean).reshape(len(X[::7]), -1) - (np.linalg.lstsq(Bw[:q].T.astype('f4'), ((X[::7] - mean) * area[None, :, None]).reshape(len(X[::7]), -1).T, rcond=None)[0].T @ B[:q].reshape(q, -1)).astype('f4')).reshape(-1, n, 3), axis=2) * 1000, [50, 95, 99.9]).round(1)), flush=True)
        one = np.c_[np.ones(nf), am]; fit = lambda Q, w_=fw: np.linalg.solve((one * w_[:, None]).T @ one + np.eye(k + 1) * 1e-7, (one * w_[:, None]).T @ Q.reshape(len(Q), -1)).reshape((k + 1,) + Q.shape[1:]).astype('f4')
        Nk = fit(Nn); on = np.unique(g.T); turn = lambda q: unit(np.cross(q[:, on, :3], q[:, on, 3:]))
        ang = np.degrees(np.arccos(np.clip((turn(Nk[0] + np.tensordot(am[::5].astype('f4'), Nk[1:], 1)) * turn(Nn[::5])).sum(2), -1, 1)))
        # the squeeze of the weave where it is worst, and the way it runs in the pattern (as twice the angle, which can be averaged), at each rendered point
        inv, det = slopes(g)
        nu = len(g.of); VU = vertex_tri(g.Tuv, nu); aw = np.abs(det); VU = sp.diags(1 / np.maximum(1e-12, np.asarray(VU @ aw).ravel())) @ VU @ sp.diags(aw)
        eu, _ = S.edges_of(g.Tuv); Au = sp.coo_matrix((np.ones(2 * len(eu)), (np.r_[eu[:, 0], eu[:, 1]], np.r_[eu[:, 1], eu[:, 0]])), shape=(nu, nu)).tocsr(); Au = sp.diags(.5 / np.maximum(1, np.asarray(Au.sum(1)).ravel())) @ Au + sp.diags(np.full(nu, .5))
        C = np.zeros((nf, nu, 2), 'f4')
        for f in range(nf):
            x = X[f][g.T].astype('f8'); e = np.stack([x[:, 1] - x[:, 0], x[:, 2] - x[:, 0]], 2); Fd = e @ inv; c = np.einsum('ikl,ikm->ilm', Fd, Fd); q = VU @ np.stack([c[:, 0, 0] - 1, c[:, 0, 1], c[:, 1, 1] - 1], 1); q = Au @ (Au @ (Au @ q)); mid, dx = .5 * (q[:, 0] + q[:, 2]), .5 * (q[:, 0] - q[:, 2]); dif = np.sqrt(dx * dx + q[:, 1] ** 2 + 1e-12); C[f] = (np.maximum(0, dif - mid) / dif)[:, None] * np.stack([dx, q[:, 1]], 1)
        Ck = fit(C)
        # the light: traced in some frames, fitted on fewer amounts
        idx = []; val = []
        for (p, f), s in shade[name].items():
            for c, (a, kk) in tag.items():
                if c == 'gusts' and p == 'gusts' and (f - ga) % 2 == 0:
                    idx.append(a + (f - ga) // 2); val.append(s)
                elif c != 'gusts' and clips[c][0] == p and clips[c][1] <= f < clips[c][1] + kk:
                    idx.append(a + f - clips[c][1]); val.append(s)
        idx = np.array(idx); val = np.array(val); kl = min(16, k); ol = np.c_[np.ones(len(idx)), am[idx][:, :kl]]; lam = np.diag(np.r_[1e-9, np.full(kl, 4e-5)])
        Lk = np.zeros((k + 1, n), 'f4'); Lk[:kl + 1] = np.linalg.solve(ol.T @ ol / len(idx) + lam, ol.T @ val / len(idx)); sm = lambda q: (Sm @ (Sm @ q.T)).T; Lk = sm(Lk).astype('f4'); lerr = np.abs(Lk[0] + am[idx] @ Lk[1:] - val)
        # wind: how the amounts lean from the still idle, against the wind as he feels it (his own facing), a breath late
        wd = []
        F_, _ = D.timeline(st, G, 'gusts'); dt = 2 / 60; lag = np.zeros(3); tau = .13; force = []
        for f in range(ga, ga + gn):
            ww = np.array(F_[f][4]); ww = ww * np.linalg.norm(ww); lag = lag + (ww - lag) * (1 - np.exp(-(1 / 60) / tau)); force.append(lag.copy())
        force = np.array(force)[::2]; ids = [int((f - ga) % clips['idle'][2]) for f in gust]; base = am[[tag['idle'][0] + i for i in ids]]; dev = am[tag['gusts'][0]:] - base
        Fh = np.c_[force[:, 0], force[:, 2], np.abs(force[:, 0]), np.abs(force[:, 2])]; Gw = np.linalg.solve(Fh.T @ Fh + np.eye(4) * 1., Fh.T @ dev); r2 = 1 - ((dev - Fh @ Gw) ** 2).sum() / (dev ** 2).sum()
        lo, hi = np.percentile(am, .5, axis=0), np.percentile(am, 99.5, axis=0)
        def res(a, kk, m_):
            x = np.arange(m_) / m_ * kk; i = np.floor(x).astype(int) % kk; j = (i + 1) % kk; f = (x - np.floor(x))[:, None]; return (am[a + i] * (1 - f) + am[a + j] * f).astype('f4')
        for c in GAITS:
            R['%s_a_%s' % (name, c)] = res(*tag[c], PH)
        R[name + '_a_idle'] = res(*tag['idle'], tag['idle'][1] // IDLE_STEP)
        of = g.of
        R.update({name + '_mean': mean[of].astype('f4'), name + '_B': B[:, of].astype('f4'), name + '_G': Nk[:, of], name + '_C': Ck, name + '_L': Lk[:, of], name + '_J': J[of], name + '_W': Wt[of].astype('f4'), name + '_uv': g.UV.astype('f4'), name + '_pid': g.pid, name + '_F': g.Tuv,
                  name + '_wind': Gw.astype('f4'), name + '_lo': lo.astype('f4'), name + '_hi': hi.astype('f4'), name + '_v': w.c.uvn[of].astype('f4')})
        print('%-8s %5d points %d frames -> %d shapes: off by mm 50/95/99.9%% %s   normals deg %s   light %s   wind explains %.2f   %.0fs' % (name, nu, nf, k, np.percentile(err, [50, 95, 99.9]).round(1), np.percentile(ang, [50, 95, 99]).round(1),
              np.percentile(lerr, [50, 95]).round(3), r2, time.time() - t0), flush=True)
    np.savez(out, **R)


if __name__ == '__main__':
    main(*sys.argv[1:7])
