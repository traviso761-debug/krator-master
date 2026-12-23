"""fit: what ties the hero's clothes to the body beneath them, so that they follow it to any other build.

Every MakeHuman body Krator has (man, woman, giant, with all their sliders) is one mesh of 13,380 points in one order. So a build is a way
those points went, and whatever is worn goes the way of the skin round it. For each point of a garment this keeps which of the skin's
points it listens to and how much (a local fit, moving least squares, linear in where the skin went), with the slope of it, which turns the
cloth's own directions. In the game (krator/hero/hero_fit.gd) that is one sum a point, once, when he is built. Nothing is simulated again:
the folds and how they move are the ones he was dressed with.

python fit.py [--check] <man.glb> <man.morph.bin> <woman.glb> <woman.morph.bin> <godot/data/characters> <hero.bin> <fit.bin>
  the bodies' base.glb and base.morph.bin (KMR1), as core/charactermodels makes them. --check measures a finished file on the ends of the sliders
  (one more argument, 1/3 say: only the first of every three builds, to run the three beside each other)
"""
import json
import os
import struct
import sys
import zlib
import numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as E3
import export as E
import herolib as H

CAGE = 2200                                # points of the skin the clothes listen to, spread evenly
NEAR = 14                                  # how many of them a point of cloth listens to
UNIT = 1e-4                                # metres a step in the slider tables
SKIN = ('Human.body', 'Human.nipple', 'Human.lips', 'Human.fingernails', 'Human.toenails', 'Human.ears')


def kmr1(path):
    """core/charactermodels/tools/make_mpfb.py pack_morphs, read back: [(material names, the points it knows, {target: (points, metres)})]"""
    b = open(path, 'rb').read(); assert b[:4] == b'KMR1'; o, out = 6, []
    for _ in range(struct.unpack_from('<H', b, 4)[0]):
        n = struct.unpack_from('<H', b, o)[0]; o += 2; mats = b[o:o + n].decode().split('\n'); o += n
        nu = struct.unpack_from('<I', b, o)[0]; o += 4; used = np.frombuffer(b, '<u4', nu, o).astype(int); o += 4 * nu; nt = struct.unpack_from('<H', b, o)[0]; o += 2; tg = {}
        for _ in range(nt):
            t, c = struct.unpack_from('<HI', b, o); o += 6; ix = used
            if c & 0x80000000:
                c = nu
            else:
                ix = np.frombuffer(b, '<u4', c, o).astype(int); o += 4 * c
            tg[t] = (ix, np.frombuffer(b, '<i2', 3 * c, o).reshape(-1, 3) * 1e-4); o += 6 * c
        out.append((mats, used, tg))
    return out


class Whole:
    """a body by its source points (Blender's order, the same in every body), its joints and where its sliders take them"""

    def __init__(self, glb, morph, kit, skel):
        b = self.b = H.Body(glb); vid = []
        for m in b.g.j['meshes']:
            for p in m['primitives']:
                vid.append(np.rint(b.g.acc(p['attributes']['_VIDX']).reshape(-1)).astype(int))
        self.vid = vid; on = [k for k, p in enumerate(b.prims) if p[0] in SKIN]; self.n = 1 + max(vid[k].max() for k in on)
        self.P = np.zeros((self.n, 3)); self.J = np.zeros((self.n, 4), int); self.W = np.zeros((self.n, 4))
        for k in on:
            s, c = b.prims[k][1:3]; self.P[vid[k]] = b.P[s:s + c]; self.J[vid[k]] = b.J[s:s + c]; self.W[vid[k]] = b.W[s:s + c]
        self.of = np.concatenate([vid[k] for k in on]); self.uv = np.concatenate([b.UV[b.prims[k][1]:b.prims[k][1] + b.prims[k][2]] for k in on])
        self.T = np.unique(np.sort(np.stack([self.of[t] for t in b.T[(b.T < len(self.of)).all(1)]]), 1), axis=0)
        e = {m[0]: (u, t) for m, u, t in kmr1(morph)}; self.targets = kit['morph']['targets']; self.morph = kit['morph']
        used, tg = e['Human.body']; self.D = np.zeros((max(tg) + 1, self.n, 3))                        # a target's name is its place in the kit's list
        for t, (ix, d) in tg.items():
            self.D[t, ix] = d
        # ---- his eyes: where each globe goes and how it grows
        eye = [k for k, p in enumerate(b.prims) if p[0] == 'Human.low-poly'][0]; s, c = b.prims[eye][1:3]; X = np.zeros((vid[eye].max() + 1, 3)); X[vid[eye]] = b.P[s:s + c]; dx = np.zeros((len(self.D),) + X.shape); known = np.unique(vid[eye])
        for t, (ix, d) in e['Human.low-poly'][1].items():
            dx[t, ix] = d
        self.eyes = [known[X[known, 0] * s_ > 0] for s_ in (1, -1)]; self.E = X; self.ED = dx
        # ---- joints, whole: the exporter's list follows the skeleton file's
        names = [j['name'] for j in skel['joints']]; self.G = b.world()[:, :3, 3]; self.JD = np.zeros((len(self.D), len(b.joints), 3)); to = [names.index(n) if n in names else -1 for n in b.joints]
        for t, rows in kit['morph']['morph_joints'].items():
            if int(t) < len(self.D):
                a = np.zeros((len(names), 3))
                for r in rows:
                    a[int(r[0])] = r[1:4]
                self.JD[int(t)] = a[to]


def ball(X):
    M = np.c_[2 * X, np.ones(len(X))]; c = np.linalg.lstsq(M, (X * X).sum(1), rcond=None)[0]; return np.r_[c[:3], np.sqrt(c[3] + c[:3] @ c[:3])]


def spread(P, k, first=0):
    """k points of P, each the farthest from those before it, and how far that was: any first part of them is an even, coarser spread"""
    d = np.full(len(P), 9.); out, far = [first], [9.]
    for _ in range(k - 1):
        d = np.minimum(d, np.linalg.norm(P - P[out[-1]], axis=1)); out.append(int(d.argmax())); far.append(d[out[-1]])
    return np.array(out), np.array(far)


def limbs(D, bones):
    """bone shares as shares of the trunk, two arms and two legs; a faint one is none, nor is an arm's in a skirt that its hand brushes"""
    g = [1 + (b[0] == 'R') + 2 * ('Leg' in b or 'Foot' in b or 'Toe' in b) if b.startswith(('Left', 'Right')) and 'Shoulder' not in b else 0 for b in bones]; s = np.maximum(0, D @ np.eye(5)[g] - .08); s[:, 1:3] *= np.clip(1 - 5 * s[:, 3:].sum(1, keepdims=True), 0, 1); return s / s.sum(1, keepdims=True)


def listen(X, w, P, wp, far, k, reach, loose, ridge=.35):
    """for each point X which of P it listens to, how much, and the slope of that. w, wp: their shares of the limbs. Each limb is heard by as
    much as its bones carry the point, near or far, so a sleeve does not listen to the ribs beside it and a skirt goes from one thigh over to the
    other as evenly as it does when he walks. What hangs clear of the body listens to more of it, by points farther apart (far: `spread`'s)."""
    near_ = cKDTree(P).query(X, k=64)[1] if far is None else np.tile(np.arange(len(P)), (len(X), 1)); d = np.linalg.norm(X[:, None] - P[near_], axis=2); a = np.zeros_like(d); hh = np.zeros(len(X)); step = lambda x: np.clip(x, 0, 1) ** 2 * (3 - 2 * np.clip(x, 0, 1))
    for g in np.flatnonzero(w.max(0) > 0):
        s = wp[near_, g]; near = np.where(s > .02, d, 9.).min(1, keepdims=True); h = reach + loose * near; q = np.exp(-np.minimum(60, (d * d - near * near) / (2 * h * h))) * s * (1. if far is None else step((far / (.80 * h) - .65) / .35))
        a += w[:, g:g + 1] * q / (q.sum(1, keepdims=True) + 1e-30); hh += w[:, g] * h[:, 0]
    i = np.argsort(-a, 1)[:, :k + 1]; top = np.take_along_axis(a, i, 1); i = np.take_along_axis(near_, i[:, :k], 1); a = top[:, :k] - top[:, k:]      # fades to nothing at the last one, so a neighbour's choice is never a jump
    a /= a.sum(1, keepdims=True); q = (P[i] - X[:, None]) / hh[:, None, None]; B = np.concatenate([np.ones(q.shape[:2] + (1,)), q], 2)
    M = np.einsum('nk,nka,nkb->nab', a, B, B); M[:, [1, 2, 3], [1, 2, 3]] += ridge * np.einsum('nk,nka,nka->n', a, q, q)[:, None] / 3 + 1e-6
    f = np.einsum('nab,nkb,nk->nka', np.linalg.inv(M), B, a); return i, f[:, :, 0], f[:, :, 1:] / hh[:, None, None]


def by_parts(f, X, w, *a, **k):
    out = [f(X[i:i + 1500], w[i:i + 1500], *a, **k) for i in range(0, len(X), 1500)]; return tuple(np.concatenate(o) for o in zip(*out))


def dense(J, W, n):
    D = np.zeros((len(J), n)); np.add.at(D, (np.arange(len(J))[:, None], J), W); return D


def read(path):
    b = open(path, 'rb').read(); n = struct.unpack('<I', b[4:8])[0]; h = json.loads(b[8:8 + n]); body = memoryview(b)[8 + n:]

    def get(name):
        a = h['arrays'][name]; return np.frombuffer(zlib.decompress(body[a['at']:a['at'] + a['z']]), a['type']).reshape(a['shape'])
    return h, get


def bodies(man, man_m, woman, woman_m, chars):
    js = lambda *p: json.load(open(os.path.join(chars, *p), encoding='utf-8')); out = [Whole(g, m, js(k, 'kit.json'), js(k, 'skeleton.json')) for g, m, k in ((man, man_m, 'mpfb_male'), (woman, woman_m, 'mpfb_female'))]
    assert out[0].n == out[1].n and out[0].b.joints == out[1].b.joints; return out


class Standing:
    """how much room there is between his hanging left hand and the skirt beside it as he stands, on any build: what the game holds the arms out by"""

    def __init__(self, h, get, tie, pair):
        self.up = h['parent']; nb = len(self.up); self.R = np.eye(4)[None].repeat(nb, 0); self.R[:, :3] = get('rest').reshape(nb, 3, 4); q = get('gait.idle.q')[0]; self.r = get('gait.idle.r')[0]
        self.Q = np.stack([E3.from_quat(x / np.linalg.norm(x)).as_matrix() for x in q]); s = get('tunica.skin').reshape(-1, 12); b = np.array(h['bones']); arm = np.array([('Arm' in x or 'Hand' in x or 'Shoulder' in x) for x in b]); D = dense(s[:, :6].astype(int), s[:, 6:], nb)
        K = h['cloth']['tunica']['k']; amt = get('tunica.a.idle').reshape(-1, K).mean(0); m = get('tunica.mean').reshape(-1, 3, 4) + np.einsum('nkij,k->nij', get('tunica.shapes').reshape(len(s), K, 3, 4).astype('f8'), amt)
        on = (D[:, arm].sum(1) < .05) & (m[:, 0, 1] < 1.02) & (m[:, 0, 0] > 0); self.D, self.m, self.tie = D[on], m[on], [x[on] for x in tie]
        J, W = get('skin.j'), get('skin.w'); W = dense(J.reshape(len(pair), -1).astype(int), W.reshape(len(pair), -1), nb); left = np.array([x.startswith('LeftHand') for x in b]); hand = np.flatnonzero(W[:, left].sum(1) > .7)[::3]; self.W, self.V, self.pair = W[hand], get('skin.v')[hand].astype('f8'), pair[hand]

    def room(self, cage, skin, joints):
        """cage, skin, joints: which way each went. The hand's middle point's distance from the cloth, metres; less than nothing is inside it"""
        at = self.R.copy(); at[:, :3, 3] += joints; g = []
        for i, u in enumerate(self.up):
            l = np.eye(4); l[:3, :3] = self.Q[i]; l[:3, 3] = self.r if u < 0 else (np.linalg.inv(at[u]) @ at[i])[:3, 3]; g.append(l if u < 0 else g[u] @ l)
        M = (np.stack(g) @ np.linalg.inv(at))[:, :3]; i, a, s = self.tie; d = cage[i]; F = np.eye(3) + np.einsum('nki,nkj->nij', d, s); X = self.m[:, 0, :3] + (a[:, :, None] * d).sum(1); A, B = (np.einsum('nij,nj->ni', F, self.m[:, k, :3]) for k in (1, 2))
        P = np.einsum('nb,bij->nij', self.D, M); X = np.einsum('nij,nj->ni', P[:, :, :3], X) + P[:, :, 3]; N = np.cross(*(np.einsum('nij,nj->ni', P[:, :, :3], v) for v in (A, B))); N /= np.linalg.norm(N, axis=1, keepdims=True)
        Q = np.einsum('nb,bij->nij', self.W, M); H = np.einsum('nij,nj->ni', Q[:, :, :3], self.V + skin[self.pair].mean(1)) + Q[:, :, 3]; k = cKDTree(X).query(H, k=6)[1]; return np.median(np.median(np.einsum('nki,nki->nk', H[:, None] - X[k], N[k]), 1))


def main(man, man_m, woman, woman_m, chars, hero, out):
    m, f = bodies(man, man_m, woman, woman_m, chars); h, get = read(hero); O = E.Pack(); keep = [m.b.ix[x] for x in h['bones']]; nb = len(keep); to = np.zeros(len(m.b.joints), int)
    for i in range(len(to)):                                                # as export.py: a bone he has not got hands its share to the nearest parent he has
        j = i
        while j not in keep and m.b.parent[j] >= 0:
            j = m.b.parent[j]
        to[i] = keep.index(j) if j in keep else 0
    wp = dense(to[m.J], m.W, nb); face = wp[:, h['bones'].index('Head')] > .5
    # ---- the few points that stand for the skin: each the mean of the points nearest it, so no single one's jump shows in the cloth
    inner = np.abs(m.D[:13]).max((0, 2)) == 0; live = np.flatnonzero(~inner & ~(face & (m.P[:, 1] > 1.60))); pick, far = spread(m.P[live], CAGE); pick = live[pick]; whose = cKDTree(m.P[pick]).query(m.P[live])[1]; cnt = np.bincount(whose, minlength=CAGE)
    mean = lambda a: np.stack([np.bincount(whose, a[live, c], CAGE) for c in range(a.shape[1])], 1) / cnt[:, None]; cage = mean(m.P); wc = limbs(mean(wp), h['bones'])
    # ---- his own skin: every drawn point is one of the body's or lies between two of them (export.py finer)
    uv = {tuple(x): i for i, x in enumerate(np.round(m.uv.astype('f8'), 6))}; V, I, U = get('skin.v'), get('skin.i'), get('skin.uv'); F = I.reshape(4, -1, 3); src = np.full((len(V), 2), -1)
    a, b, c = F[0][:, 0], F[1][:, 2], F[2][:, 1]
    for t, (p, q) in zip((F[0][:, 2], F[1][:, 1], F[0][:, 1]), ((a, b), (b, c), (c, a))):
        src[t] = np.stack([p, q], 1)
    old = np.flatnonzero(src[:, 0] < 0); own = np.array([m.of[uv[tuple(x)]] if tuple(x) in uv else -1 for x in np.round(U[old].astype('f8'), 6)]); assert (own >= 0).all(), 'skin points without a source: %d' % (own < 0).sum()
    of = np.full(len(V), -1); of[old] = own; pair = np.stack([np.where(src[:, k] < 0, of, of[src[:, k]]) for k in (0, 1)], 1); assert (pair >= 0).all(); used, pair = np.unique(pair, return_inverse=True); pair = pair.reshape(-1, 2)
    off = np.linalg.norm(V - m.P[used][pair].mean(1), axis=1); print('skin: %d points on %d of the body\'s, off by at most %.1f mm' % (len(V), len(used), off.max() * 1000)); O.put('skin.src', pair.astype('i4'))
    # ---- what is worn
    ties = {}

    def tie(n_, X, w, P, wP, far, k, reach, loose, ridge=.35):
        i, a, g = by_parts(listen, X.astype('f8'), limbs(w, h['bones']), P, wP, far, k, reach, loose, ridge); i = i if P is cage else at_[i]; g, a = g.astype('f2'), a.astype('f2'); O.put(n_ + '.at', i.astype('i4')); O.put(n_ + '.by', np.concatenate([g, a[:, :, None]], 2)); ties[n_] = i, a.astype('f8'), g.astype('f8'); print('%-9s %5d points listen to %d each; shares add up to %.3f to %.3f, the largest %.2f' % (n_, len(X), k, a.astype('f8').sum(1).min(), a.astype('f8').sum(1).max(), np.abs(a).max()))
    for n_ in h['cloth']:
        s = get(n_ + '.skin').reshape(-1, 12); tie(n_, get(n_ + '.mean')[:, 0, :3], dense(s[:, :6].astype(int), s[:, 6:], nb), cage, wc, far, NEAR, .030, .55)
    for n_ in ('bootLeft', 'bootRight', 'belt'):
        tie(n_, get(n_ + '.v'), dense(get(n_ + '.j'), get(n_ + '.w'), nb), cage, wc, far, NEAR, .026, .45)
    # ---- hair stands on the skin: a strand goes with its root
    head_ = m.P[used][:, 1] > 1.45; at_ = np.flatnonzero(head_)
    for n_ in ('crop', 'beard', 'brow', 'lash'):
        q = h['meshes'][n_]; X = get(n_ + '.v').reshape(q['strands'], q['joints'], 2, 3)[:, 0, 0]; fine = n_ in ('brow', 'lash')
        tie(n_, X, dense(np.full((len(X), 1), h['bones'].index('Head')), np.ones((len(X), 1)), nb), m.P[used][head_], limbs(wp[used][head_], h['bones']), None, 5 if fine else 8, .006 if fine else .011, .2)
    # ---- the two bodies and their sliders. The woman's first row is the way from the man to her
    H_ = O.head; H_['kits'] = {}; H_['skin'] = len(used); H_['cage'] = CAGE; H_['unit'] = UNIT; low = np.argsort(m.P[:, 1])[:160]; O.put('low', m.P[low, 1].astype('f4')); q16 = lambda x: np.clip(np.rint(x / UNIT), -32767, 32767).astype('<i2').view('u1'); tables = {}; stand = Standing(h, get, ties['tunica'], pair); him = stand.room(np.zeros((CAGE, 3)), np.zeros((len(used), 3)), np.zeros((nb, 3)))
    for name, x in (('mpfb_male', m), ('mpfb_female', f)):
        D, JD, row = x.D, x.JD[:, keep], list(range(len(x.D))); ED = np.array([[ball(x.E[e] + x.ED[t, e]) - ball(x.E[e]) for e in x.eyes] for t in row])
        if x is f:
            D = np.concatenate([(f.P - m.P)[None], D]); JD = np.concatenate([(f.G - m.G)[None, keep], JD]); ED = np.concatenate([[[ball(f.E[e]) - ball(m.E[g]) for e, g in zip(f.eyes, m.eyes)]], ED]); row = [-1] + row
        go = [t for t in range(len(D)) if np.abs(D[t]).max() > 1.5e-4]; own = {k: 0. for k in ('cage', 'skin', 'joints')} if x is m else {k: a[0] for k, a in (('cage', mean(D[0])[None]), ('skin', D[:1][:, used]), ('joints', JD[:1]))}; H_['kits'][name] = {'rows': [row[t] for t in go], 'morph': {k: x.morph[k] for k in ('targets', 'morphs', 'ancestry')}}; tables[name] = {'cage': np.stack([mean(D[t]) for t in go]), 'skin': D[go][:, used], 'low': D[go][:, low, 1], 'joints': JD[go], 'eyes': ED[go]}
        T = tables[name]; as_he = stand.room(*(np.zeros_like(T[k][0]) + own[k] for k in ('cage', 'skin', 'joints'))); T['room'] = np.array([[as_he - him if x is f and i == 0 else stand.room(*(T[k][i] + own[k] for k in ('cage', 'skin', 'joints'))) - as_he] for i in range(len(go))]); print('%s: the hand is %.0f mm from the skirt' % (name, as_he * 1000))
        for k, a in T.items():
            O.put(name + '.' + k, q16(a) if k in ('cage', 'skin') else a.astype('f4'))
        print(name, len(go), 'ways to go')
    H_['check'] = [expect(c, H_, tables, ties, get, h, pair, [m.b.parent[i] for i in keep], keep, m) | {'room': round(float(stand.room(*(np.tensordot(shares(c, H_['kits'][c['body']]), tables[c['body']][k], 1) for k in ('cage', 'skin', 'joints'))) - him), 5)} for c in CASES]; print('%.2f MB' % (O.write(out) / 1e6))


# builds the game's own refit is compared with (tests/hero/hero_fit_test.gd)
CASES = [{'body': 'mpfb_male', 'morph': {'height': 1., 'weight': 1., 'muscle': .5}}, {'body': 'mpfb_female', 'morph': {'height': -.6, 'weight': -1., 'cupsize': .5}, 'ancestry': {'african': .1, 'asian': .7, 'caucasian': .2}}, {'body': 'mpfb_male', 'morph': {'height': -1., 'weight': 1., 'age': 1., 'proportions': -1.}}]


def shares(rec, kit):
    """a record's weight on each of a kit's rows: krator/character/kchar.gd morph_weights, for a grown body"""
    M = kit['morph']; w = np.zeros(len(M['targets']))
    for s in M['morphs']:
        v = rec['morph'].get(s['id'], 0.) * s.get('reach', 1.)
        if v:
            w[int(s['plus' if v > 0 else 'minus'])] = abs(v)
    a = rec.get('ancestry'); B = M['ancestry']['base']
    for i, r in enumerate(('african', 'asian', 'caucasian')):
        if a:
            w[int(M['ancestry'][r])] = a[r] / sum(a.values()) - B[i] / sum(B)
    return np.array([1. if t < 0 else w[t] for t in kit['rows']])


def expect(rec, head, tables, ties, get, h, pair, parent, keep, m):
    """where some of his points are to be on that body"""
    T = tables[rec['body']]; w = shares(rec, head['kits'][rec['body']]); go = lambda k: np.tensordot(w, np.rint(T[k] / UNIT) * UNIT if k in ('cage', 'skin') else T[k], 1); ground = np.sort(m.P[:, 1])[:160]; lift = (ground + go('low')).min() - ground.min(); up = np.array([0, lift, 0]); C, K = go('cage'), go('skin')
    out = {'rec': rec, 'lift': lift, 'at': {}, 'joints': (m.G[keep] + go('joints') - up).round(5).tolist(), 'eyes': [(np.r_[h['eyes'][i]['at'], h['eyes'][i]['r']] + go('eyes')[i] - np.r_[up, 0]).round(5).tolist() for i in (0, 1)]}
    for n_, (i, a, g) in ties.items():
        q = h['meshes'].get(n_, {}); X = get(n_ + '.mean')[:, 0, :3] if n_ in h['cloth'] else get(n_ + '.v'); k = q.get('joints', 0) * 2 if 'strands' in q else 1; pick = np.linspace(0, len(X) - 1, 7).astype(int); r = pick // k; D = (K if k > 1 else C)[i[r]]
        root = X[r * k]; F = np.eye(3) + np.einsum('nki,nkj->nij', D, g[r]); Y = root + (a[r][:, :, None] * D).sum(1) + np.einsum('nij,nj->ni', F, X[pick] - root) - up; out['at'][n_] = [[int(p)] + y for p, y in zip(pick, Y.round(5).tolist())]
    V = get('skin.v'); pick = np.linspace(0, len(V) - 1, 9).astype(int); out['at']['skin'] = [[int(p)] + y for p, y in zip(pick, (V[pick] + K[pair[pick]].mean(1) - up).round(5).tolist())]; return out


BUILDS = [('himself', 'mpfb_male', {}), ('short', 'mpfb_male', {'height': -1}), ('tall', 'mpfb_male', {'height': 1}), ('heavy', 'mpfb_male', {'weight': 1}), ('thin', 'mpfb_male', {'weight': -1}), ('strong', 'mpfb_male', {'muscle': 1}), ('slight', 'mpfb_male', {'muscle': -1}), ('old', 'mpfb_male', {'age': 1}), ('young', 'mpfb_male', {'age': -1}), ('broad', 'mpfb_male', {'proportions': 1}),
          ('heavy, strong, tall', 'mpfb_male', {'weight': 1, 'muscle': 1, 'height': 1}), ('thin, slight, short', 'mpfb_male', {'weight': -1, 'muscle': -1, 'height': -1}), ('twice as heavy as the slider goes', 'mpfb_male', {'weight': 2}),
          ('woman', 'mpfb_female', {}), ('woman, heavy', 'mpfb_female', {'weight': 1}), ('woman, short, thin', 'mpfb_female', {'weight': -1, 'height': -1}), ('woman, tall, strong', 'mpfb_female', {'muscle': 1, 'height': 1}), ('woman, bust', 'mpfb_female', {'cupsize': 1})]


def check(man, man_m, woman, woman_m, chars, hero, fit, part='1/1'):
    """how the refitted clothes sit, against the skin itself: how much nearer to it they come, and how much more they are drawn out than it is"""
    from igl import signed_distance
    m, f = bodies(man, man_m, woman, woman_m, chars); h, hg = read(hero); H_, fg = read(fit); T = np.stack([m.of[t] for t in m.b.T[(m.b.T < len(m.of)).all(1)]]); worn = list(h['cloth']) + ['belt', 'bootLeft', 'bootRight']; X0 = {n: (hg(n + '.mean')[:, 0, :3] if n in h['cloth'] else hg(n + '.v')).astype('f8') for n in worn}; bad = 0
    sd = lambda X, P: signed_distance(np.asfortranarray(X), np.asfortranarray(P), np.asfortranarray(T.astype('i4')))[0] * 1000; pc = lambda x, q: np.percentile(x, q); was = {n: pc(sd(X0[n], m.P), 1) for n in worn}; edges = lambda F: np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0); long = lambda X, e: np.linalg.norm(X[e[:, 0]] - X[e[:, 1]], axis=1)
    E_ = {n: edges(hg(n + ('.i0' if n in h['cloth'] else '.i')).reshape(-1, 3)) for n in worn}; E_ = {n: e[long(X0[n], e) > 2e-3] for n, e in E_.items()}; eb = edges(T); eb = eb[(m.P[eb][:, :, 1] < 1.45).all(1) & (long(m.P, eb) > 4e-3)]; print('%-34s %5s  %s' % ('', 'tall', '  '.join('%-21s' % n for n in worn))); print('%-34s %5s  %s' % ('', 'm', '  '.join('nearer mm, drawn out  ' for n in worn)))
    a, b = (int(v) for v in part.split('/'))
    for told, body, morph in BUILDS[a - 1::b]:
        x = m if body == 'mpfb_male' else f; kit = H_['kits'][body]; w = shares({'morph': morph}, kit); P = m.P + sum((k * (f.P - m.P if t < 0 else x.D[t]) for k, t in zip(w, kit['rows']) if k), np.zeros_like(m.P)); D = np.tensordot(w, np.frombuffer(fg(body + '.cage').tobytes(), '<i2').reshape(len(w), -1, 3) * UNIT, 1); own = long(P, eb) / long(m.P, eb); line = []
        for still in ((False, True) if told == 'heavy, strong, tall' else (False,)):      # the last: clothes that stay as they were, to see that this would be noticed
            line = []; worst = 0
            for n in worn:
                X = X0[n] + (0 if still else (fg(n + '.by').astype('f8')[:, :, 3:] * D[fg(n + '.at')]).sum(1)); near = was[n] - pc(sd(X, P), 1); r = long(X, E_[n]) / long(X0[n], E_[n]); far = pc(r, 99) / max(1., pc(own, 99)); worst = max(worst, near / 4., far / 1.45); line.append('%5.1f  %.2f/%.2f/%.2f' % (near, *pc(r, [1, 50, 99])))
            good = (worst > 1) if still else (worst <= 1); bad += not good; print('%-34s %.3f  %s  %s' % (told + (', clothes left as they were' if still else ''), np.ptp(P[:, 1]), '  '.join('%-21s' % s for s in line), 'ok' if good else 'BAD'))
        print('%-34s %5s  the skin itself is drawn out %.2f/%.2f/%.2f' % ('', '', *pc(own, [1, 50, 99])))
    print('nearer: how much less of the clearance is left, of the nearest hundredth of its points (at most 4 mm). drawn out: 1st, 50th and 99th hundredth of its edges (the last at most 1.45 of what the skin is)'); return bad


if __name__ == '__main__':
    if sys.argv[1] == '--check':
        sys.exit(1 if check(*sys.argv[2:10]) else 0)
    main(*sys.argv[1:8])
