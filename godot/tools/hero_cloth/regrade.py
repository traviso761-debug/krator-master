"""regrade: folds of its own for a body of any build, in about a minute on two cores.

fit.py lays the first man's clothes on another body point by point. They fit, but every fold is still his, only drawn wider or narrower
with the skin under it. Here the cloth itself is let out or taken in: the flat pattern, by how much the body grew under each part of it.
Then it is let fall, not from the cutting table (that is bake.py's quarter of an hour) but from where the refit has it, moving as the refit
moves: half a stride of each gait to settle, a stride and a half of the jog and the run, then one stride to keep, and a moment's standing. What
it does otherwise than the refit is all that is kept: a new average, and a few more shapes with their own amounts for each point of the stride.
The light, the wind and what lies under the belt and the boots stay the first man's. The game adds them to the refit when it finds the file
(krator/hero/hero_fit.gd, folds).

python regrade.py <man.glb> <man.morph.bin> <woman.glb> <woman.morph.bin> <godot/data/characters> <gaits.npz> <godot/data/hero/char> <work folder> <build> ... [--jobs 4]
  a build: a character record (krator/character/kchar.gd) as JSON, of which its body, sliders and ancestry count:
           '{"body": "mpfb_male", "morph": {"height": 1, "weight": 1}}'; or a file that holds one, or a list of them
  the work folder keeps what every build shares (the nets, cut and tied on the first man): made the first time, half a minute
"""
import os
for _k in ('OPENBLAS_NUM_THREADS', 'MKL_NUM_THREADS', 'NUMBA_NUM_THREADS'):      # one thread each: the builds' jobs are what runs side by side
    os.environ.setdefault(_k, '1')
import copy
import hashlib
import json
import multiprocessing as mp
import pickle
import sys
import time
import numpy as np
import scipy.sparse as sp
from scipy.sparse.linalg import splu
from scipy.spatial import cKDTree
import bake as B
import dress as D
import export as E
import fast
import fit as F
import herolib as H
import solver as S
import stage as St

HERE = os.path.dirname(os.path.abspath(__file__))
SHAPE = ('age', 'muscle', 'weight', 'height', 'proportions', 'cupsize', 'firmness', 'measure-neck-circ-decr-incr')      # the sliders that move what is worn
RACES = ('african', 'asian', 'caucasian')
GAITS = ('stroll', 'walk', 'brisk', 'jog', 'run')
MORE = {'braccae': 12, 'tunica': 24, 'focale': 16, 'lacinia': 12}      # shapes of its own; the game's pass has room for 96 with the first man's
LEAD, LIGHT = .5, 2.5                                                  # how much of a stride they have to settle; and the scarf's loose end, which swings for longer
FLIES, RUNUP = ('jog', 'run'), 1.5                                     # the gaits at which the skirt flies: what they have to settle in, and there
APART, AHEAD = .012, .024                                              # its own layers are kept this far apart, and looked for this much farther off: at the solver's 8 and 6 mm a corner went through the panel between two looks
OVER, LED = (.6, 0.), .12                                              # and where it turns over (its face from the way the refit's looks, by the cosine: a little, wholly) it is led to the refit's place, so much of the way a frame
TORN = 1.25, .03                                                       # what the back of the skirt may still go through itself there, metres of cut a moment: so many times what the refit does, and so much; else it is the refit there again
# Which skirt catches a corner so is a throw of dice, whatever the settings: 5 of the 28 player characters' did at the run, and the last digits of a
# sum decide it (the same run with the maths library on four threads instead of one ends 9 mm elsewhere in the middle, 23 cm at most). One that did goes
# through that gait again, in each of these other ways, and the best of them is kept (its own layers farther apart; led back harder; that and longer to
# settle; smaller steps)
AGAIN = {'APART': .016, 'AHEAD': .030}, {'LED': .35}, {'LED': .20, 'RUNUP': 2.5}, {'SUB': 22}
WALKS, FASTEST = 2.25, 6.                                              # m/s: up to where the game walks (hero_motion.gd, _choose; in the metres of the man the strides are of), and the player's run. Past the brisk walk's and the run's own pace it lengthens the step
STAND, STILL = (0, 1 / 3, 2 / 3), 36                                    # the points of the idle it is let stand at, the frames it has to come to rest in
SUB = 14                                                               # small steps a frame, as in dress.py
EVERY = 2                                                              # of the frames simulated, how many go by for each one kept
CAUGHT = .30                                                           # a skirt a twentieth of which gets this far from the refit hangs on a hand (sound ones: .23 at the most)
OFF = .010                                                             # how far out of the trousers, as they are drawn, the skirt is kept; at .002 they still showed where the game sets a foot down
HOLD, TURNS, INTO = 16., 24, -.3                                       # lifted, how much more a difference between neighbours counts than a move; how often the sum is gone through; and what of the trousers faces so far in that it is a crease of theirs
BETWEEN = (('idle', 'stroll'), ('stroll', 'walk'), ('walk', 'brisk'), ('jog', 'run'))      # the gaits the game mixes
BITS = 6                                                               # of a half float's ten that a shape keeps: past them there is only noise, which does not pack
SHEAR = .15                                                            # how much a pattern minds being skewed, to being the wrong width


# ---------------------------------------------------------------------------------------------------------------- which build
def name_of(rec):
    """a build in one line, the same from here and from the game (hero_fit.gd): the sliders the clothes feel, to a hundredth"""
    m = rec.get('morph') or {}; a = rec.get('ancestry'); t = sum(max(0., float(x)) for x in a.values()) if a else 0.
    near = lambda x: int(np.floor(float(x) * 100 + .5)); on = ['%s %d' % (k, near(m[k])) for k in SHAPE if near(m.get(k, 0.))]
    if t > 0:
        on += ['%s %d' % (r, near(max(0., float(a.get(r, 0.))) / t)) for r in RACES]
    return ', '.join([rec.get('body', 'mpfb_male')] + on)


def file_of(rec):
    return hashlib.sha1(name_of(rec).encode()).hexdigest()[:16] + '.bin'


# ----------------------------------------------------------------------------------------------- what every build has in common
class First:
    """The first man: his body, the clothes as they were cut and tied on him, what the game plays of them, and the ways a body can go"""

    def __init__(self, man, man_m, woman, woman_m, chars, gaits, hero):
        m, f = F.bodies(man, man_m, woman, woman_m, chars); st = self.st = St.Stage(man, None); self.gaits = D.Gaits(gaits); self.gaits.D = dict(self.gaits.D); at = m.of[st.first]
        h, get = F.read(os.path.join(hero, 'hero.bin')); H_, fg = F.read(os.path.join(hero, 'fit.bin')); self.keep = np.array([st.b.ix[x] for x in h['bones']]); self.kits = H_['kits']
        assert np.allclose(m.P[at], st.P, atol=1e-6) and np.allclose(np.linalg.inv(st.b.world()), st.b.ibm, atol=1e-5)
        # ---- the ways: for each row of the game's tables where the skin, its few points and the joints go
        self.way = {}; self.low = fg('low').astype('f8')
        for body, x in (('mpfb_male', m), ('mpfb_female', f)):
            row = self.kits[body]['rows']; to = lambda own, d: np.stack([own if t < 0 else d[t] for t in row])
            self.way[body] = {'skin': to((f.P - m.P)[at], x.D[:, at]).astype('f4'), 'joints': to(f.G - m.G, x.JD).astype('f4'), 'room': fg(body + '.room').reshape(-1), 'low': fg(body + '.low').reshape(len(row), -1), 'cage': np.frombuffer(fg(body + '.cage').tobytes(), '<i2').reshape(len(row), -1, 3).astype('f4') * F.UNIT}
        # ---- his clothes, put on and tied: which points are held, and by what
        self.W = D.izani(st); fr, _ = D.timeline(st, self.gaits, 'idle'); fr = fr[:D.GROW + D.DOWN + D.SETTLE + 1]
        for w, c in zip(self.W, (D.cinch_trousers, D.cinch_tunica, None, None)):
            D.run(st, w, fr, cinch=c)
        self.hung = {w.name: w.frames[-1] for w in self.W}
        for w in self.W:
            w.frames = None; w.pins = None; w.anchor = None; w.c.net = None      # and its collider stays: the same triangles on any body
            w.lay = St.Layered(st, w.under.g if w.under else None, w.hide); w.rounds = rounds(w.g); d = B.tangents(w.g); q = fast.turned(w.g.UVc.astype('f8'), *w.rounds[:4], w.rounds[5]); e = [sp.csr_matrix((q[:, c], w.rounds[4], w.rounds[3]), shape=(w.g.n, w.g.n)) for c in (0, 1)]; assert max(abs(x - y).max() for x, y in zip(d, e)) < 1e-6 * abs(d[0]).max()
            w.sewn, w.drawn = net_of(w.g.T, w.g.n), net_of(w.g.Tuv, len(w.g.of))
        st.b.g = None                                                       # the open file
        v = self.W[0].c.uvn[:, 1]; self.thigh = np.flatnonzero((v > .298) & (v < .92)); low = self.W[1].c.uvn[:, 1] < 1.02; self.skirt = np.flatnonzero(low); g = self.W[1].g; on = low[g.T].all(1); self.hem = g.T[on], (g.pid[g.Tuv[:, 0]] == g.names.index('B'))[on]      # what is drawn of the trousers, and the tunic below the belt: its points, its triangles and which are behind
        # ---- what the game plays: average, shapes, amounts, bones, and how each point follows the skin; by sewn points, as the nets are
        self.worn = {}
        for w in self.W:
            n = w.name; k = h['cloth'][n]['k']; one = np.unique(w.g.of, return_index=True)[1]; assert len(w.g.of) == h['cloth'][n]['n']; a = get(n + '.mean').reshape(-1, 3, 4); s = get(n + '.shapes').reshape(-1, k, 3, 4).astype('f4'); b = get(n + '.skin').reshape(-1, 12)[one]; by = fg(n + '.by').reshape(-1, F.NEAR, 4)[one].astype('f8')
            self.worn[n] = {'k': k, 'from': [h['arrays'][n + x]['z'] for x in ('.mean', '.shapes')], 'mean': a, 'rest': a[one][:, 0, :3].astype('f8'), 'S': s[one][:, :, 0, :3].transpose(0, 2, 1).reshape(-1, k).copy(), 'turn': a[one][:, 1:, :3].astype('f4'), 'Ts': s[one][:, :, 1:, :3].transpose(0, 2, 3, 1).reshape(-1, k).copy(), 'sq': a[:, 1:, 3], 'Qs': s[:, :, 1:, 3].transpose(0, 2, 1).reshape(-1, k).copy(),
                            'J': b[:, :6].astype('i8'), 'Wt': b[:, 6:].astype('f8'), 'at': fg(n + '.at').reshape(-1, F.NEAR)[one], 'share': by[:, :, 3], 'slope': by[:, :, :3], 'a': {c: get('%s.a.%s' % (n, c)).reshape(-1, k) for c in GAITS + ('idle',)}, 'one': one}


def rounds(g):
    """The triangles round each sewn point in order, as bake.tangents goes round them, and what each neighbour's place is told by: the same for any pattern"""
    n = g.n; ring = [dict() for _ in range(n)]; T = g.T.tolist()
    for t, c in enumerate(T):
        for k in range(3):
            ring[c[k]][c[(k + 1) % 3]] = (c[(k + 2) % 3], 3 * t + k)
    rp, rc, shut, dp, dj, src = [0], [], np.zeros(n, 'i8'), [0], [], []
    for i, R_ in enumerate(ring):
        if R_:
            ends = {v[0] for v in R_.values()}; todo = dict(R_); at = {}; first_ = next((j for j in R_ if j not in ends), None); shut[i] = first_ is None; j = first_ if first_ is not None else next(iter(R_)); q = 0
            while todo:
                if j not in todo:
                    j = next(iter(todo)); shut[i] = 0
                k, c = todo.pop(j); rc.append(c); at.setdefault(j, 2 * q); at.setdefault(k, 2 * q + 1); q += 1; j = k
            at[i] = -1; js = sorted(at); dj += js; src += [at[j] for j in js]
        rp.append(len(rc)); dp.append(len(dj))
    return [np.array(x, 'i8') for x in (rp, rc, shut, dp, dj, src)]


def first(a, work):
    os.makedirs(work, exist_ok=True); h = hashlib.sha1()
    for p in [os.path.join(HERE, x) for x in ('pattern.py', 'dress.py', 'solver.py', 'fast.py', 'fit.py', 'regrade.py', 'stage.py')] + [a[5], os.path.join(a[6], 'hero.bin'), os.path.join(a[6], 'fit.bin')]:
        h.update(open(p, 'rb').read())
    path = os.path.join(work, 'first-%s.pkl' % h.hexdigest()[:12])
    if not os.path.exists(path):
        t = time.time(); x = First(*a); pickle.dump(x, open(path + '.new', 'wb'), 5); os.replace(path + '.new', path); print('what every build shares: made once, %.0f s' % (time.time() - t), flush=True)
    return pickle.load(open(path, 'rb'))


# ------------------------------------------------------------------------------------------------------------------- the build
def arc(a, b):
    """the least turn that takes one direction to another"""
    v = np.cross(a, b); K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K / (1 + a @ b)


class Build:
    """a body, how it moves, and the refit on it: hero_fit.gd's own sums"""

    def __init__(self, one, rec):
        self.one, self.rec = one, rec; way = one.way[rec.get('body', 'mpfb_male')]; w = F.shares({'morph': rec.get('morph') or {}, 'ancestry': rec.get('ancestry')}, one.kits[rec.get('body', 'mpfb_male')]); go = lambda k: np.tensordot(w.astype('f4'), way[k], 1).astype('f8')
        st = self.st = copy.copy(one.st); b = st.b = copy.copy(st.b); st.P = st.P + go('skin'); st.high = one.st.P[:, 1]; was = one.st.b.world(); G = was.copy(); G[:, :3, 3] += go('joints'); self.was = was
        b.ibm = np.linalg.inv(G); b.t0 = np.array([((np.linalg.inv(b.root) if p < 0 else b.ibm[p]) @ G[i])[:3, 3] for i, p in enumerate(b.parent)]); st.feet()
        leg = lambda g: sum(np.linalg.norm(g[b.ix[x], :3, 3] - g[b.ix[y], :3, 3]) for x, y in (('LeftUpLeg', 'LeftLeg'), ('LeftLeg', 'LeftFoot'))); arm = [np.linalg.norm(G[b.ix[x], :3, 3] - G[b.ix[y], :3, 3]) for x, y in (('LeftArm', 'LeftForeArm'), ('LeftForeArm', 'LeftHand'))]
        self.metre = leg(G) / leg(was); self.wide = float(np.clip(-float(w @ way['room']) * 1.3 / (arm[0] + arm[1] * 1.3), 0, .3)); cage = go('cage'); self.F, self.c = {}, {}; self.lift = float((one.low + go('low')).min() - one.low.min())
        for n, x in one.worn.items():
            d = cage[x['at']]; m = np.eye(3) + np.einsum('nki,nkj->nij', d, x['slope']); self.F[n] = m; self.c[n] = x['rest'] + (x['share'][:, :, None] * d).sum(1) - np.einsum('nij,nj->ni', m, x['rest'])
        self.T, self.len = one.gaits.T, one.gaits.len

    def pose(self, a, b, w, pa, pb, z):
        """dress.Gaits.pose on this body: his turns, its joints, his strides in its own metres, its arms held clear of a wider skirt"""
        g = self.one.gaits; q, r = g.at(a, pa); out = self.wide * (1. if a == 'idle' else .5)
        if w > 0:
            q2, r2 = g.at(b, pb); q = H.slerp(q, q2, w); r = r * (1 - w) + r2 * w; out = out * (1 - w) + self.wide * (1. if b == 'idle' else .5) * w
        t = self.st.b.t0.copy(); t[g.hips] = (r + np.array([0, 0, z])) * self.metre
        if out:
            G = self.st.b.world(q, t); q = q.copy()
            for bone, s in (('LeftArm', out), ('RightArm', -out)):
                i = self.st.b.ix[bone]; p = G[self.st.b.parent[i], :3, :3]; R = np.array([[np.cos(s), -np.sin(s), 0], [np.sin(s), np.cos(s), 0], [0, 0, 1.]]); q[i] = St.mat_quat(p.T @ R @ G[i, :3, :3])
        return q, t

    def longer(self, q, t, by):
        """a pose with its steps by so much longer about the hips, as the game lengthens them past the run's own pace (hero_motion.gd, _feet): the ankles moved, the knees after them"""
        if by == 1:
            return q, t
        ix = self.st.b.ix; G = self.st.b.world(q, t); q = q.copy(); one_ = lambda v: v / np.linalg.norm(v)
        for side in ('Left', 'Right'):
            u, l, f, e = (ix[side + n] for n in ('UpLeg', 'Leg', 'Foot', 'ToeBase')); h, k, a = (G[i, :3, 3] for i in (u, l, f)); m, n = np.linalg.norm(k - h), np.linalg.norm(a - k)
            way = a + np.array([0, 0, (G[e, 2, 3] - G[ix['Hips'], 2, 3]) * (by - 1)]) - h; far = min(np.linalg.norm(way), .991 * (m + n)); way = one_(way); bend = (k - h) - ((k - h) @ way) * way + np.array([0, 0, 1e-6]); c = np.clip((m * m + far * far - n * n) / (2 * m * far), -1, 1); knee = h + m * (c * way + np.sqrt(1 - c * c) * one_(bend))
            A = arc(one_(k - h), one_(knee - h)) @ G[u, :3, :3]; B_ = arc(one_(a - k), one_(h + far * way - knee)) @ G[l, :3, :3]
            q[u] = St.mat_quat(G[self.st.b.parent[u], :3, :3].T @ A); q[l] = St.mat_quat(A.T @ B_); q[f] = St.mat_quat(B_.T @ G[f, :3, :3])
        return q, t

    def amounts(self, n, gait, ph):
        a = self.one.worn[n]['a'][gait]; x = (ph % 1.) * len(a); i = int(x) % len(a); f = x - int(x); return a[i] * (1 - f) + a[(i + 1) % len(a)] * f

    def rest(self, n, amt):
        x = self.one.worn[n]; return x['rest'] + (x['S'] @ amt.astype('f4')).reshape(-1, 3)

    def on(self, n, M, X):
        """rest places X on this body, posed: (places, each point's whole map)"""
        x = self.one.worn[n]; return fast.carried(M[self.one.keep], x['J'], x['Wt'], self.F[n], self.c[n], X)


# ----------------------------------------------------------------------------------------------------------------- the pattern
def flat_slopes(g):
    """what turns the two sides of each triangle into its slopes along the pattern, and its size there"""
    G, twice = B.slopes(g); return G.transpose(0, 2, 1), np.abs(twice) / 2


def net_of(T, n):
    e, _ = S.edges_of(T); a, b, _ = S.csr(n, e[:, 0], e[:, 1]); return a, b


def let_out(g, X, F_, sewn, drawn, soft=60):
    """The flat pattern for a body the refit's maps F_ lead to, from the cloth's places X on the first man: every part wider and longer by as much as the
    body grew under it, the folds left out of account, and still flat. Gives each drawn point's place on it, and how much wider and longer it is there."""
    n = len(X); nu = len(g.of); G, area = flat_slopes(g); x = fast.smoothed(X.astype('f8'), *sewn, soft)[g.T]; e = np.stack([x[:, 1] - x[:, 0], x[:, 2] - x[:, 0]], 2) @ G; m = F_[g.T].mean(1)
    k = np.linalg.norm(m @ e, axis=1) / np.maximum(1e-9, np.linalg.norm(e, axis=1)); VT = B.vertex_tri(g.Tuv, nu); s = (VT @ (k * area[:, None])) / (VT @ area)[:, None]; s = fast.smoothed(np.c_[s, np.zeros(nu)], *drawn, soft)[:, :2]; k = s[g.Tuv].mean(1)
    # the flat places whose slopes come nearest to that, panel by panel
    t = np.arange(len(g.Tuv)); d = [sp.coo_matrix((np.concatenate([-(G[:, 0, c] + G[:, 1, c]), G[:, 0, c], G[:, 1, c]]), (np.tile(t, 3), g.Tuv.T.ravel())), shape=(len(t), nu)).tocsr() for c in (0, 1)]; A = sp.diags(area); out = np.zeros((nu, 2))
    for c in (0, 1):
        along, across = d[c], d[1 - c]; tiny = 1e-7; out[:, c] = splu((along.T @ A @ along + SHEAR * across.T @ A @ across + tiny * sp.identity(nu)).tocsc()).solve(along.T @ (area * k[:, c]) + tiny * g.UV[:, c] * s[:, c])
    return out, s


class Suit:
    """his clothes in this body's size: the same nets, cut from the pattern let out"""

    def __init__(self, bld):
        one = bld.one; self.bld = bld; self.W = copy.deepcopy(one.W); self.wider = {}
        for w in self.W:
            n, g, c = w.name, w.g, w.c; flat, s = let_out(g, one.worn[n]['rest'], bld.F[n], w.sewn, w.drawn); self.wider[n] = s; c.cut(flat[g.Tuv]); r = np.ones(g.n); r[g.of] = np.sqrt(s[:, 0] * s[:, 1]); t = c.eid < 0; c.L[t] *= r[c.E[t]].mean(1); c.w[c.pin] = 0; w.flat = flat
            if hasattr(w, 'ledge'):
                v = np.ones(g.n); v[g.of] = s[:, 1]; w.ledge = w.ledge[0], w.ledge[1], w.ledge[2] * v[w.ledge[0]]


# --------------------------------------------------------------------------------------------------------------- letting it fall
class Job:
    """What is simulated in one piece: half a stride of a gait to settle and one to keep, or a moment's standing. frames: (q, t, gait, phase), each
    told by a number that is 0 where what is kept begins; loop: how many go round, and how far he gets by it; kept: {number: phase}"""

    def __init__(self, bld, what):
        self.what = what
        if isinstance(what, tuple):                                        # standing, from a point of the idle on: a breath, there and back if it is long
            n = int(round(bld.T['idle'] * D.FPS)); self.dt = 1 / D.FPS; self.first = -STILL; at = lambda f: what[1] + f / n; self.loop = None; last = 12
            self.frames = [(*bld.pose('idle', 'idle', 0, at(f), 0, 0), 'idle', at(f)) for f in range(self.first, last + 1)]; self.kept = {f: at(f) for f in range(0, last + 1, 4)}
        else:
            K = int(round(bld.T[what] * D.FPS)); self.dt = bld.T[what] / K; self.first = -int(K * (RUNUP if what in FLIES else LEAD)); self.over = int(K * LEAD) // 2; self.loop = K, np.array([0, 0, bld.len[what] * bld.metre]); last = K
            self.frames = [(*bld.pose(what, what, 0, f / K, 0, bld.len[what] * f / K), what, f / K) for f in range(self.first, last + 1)]; self.kept = {f: f / K for f in range(K, -int(K * LEAD) // 2, -EVERY)}
        self.last = last

    def way(self, light):
        """the frames a garment goes through, as (number, which of them it is, how far on he is). A light one, that costs little and swings long after the
        rest is still, settles for longer: on what is under it, the stride closed into a round"""
        own = [(f, f - self.first, 0) for f in range(self.first, self.last + 1)]
        if not light:
            return own
        if self.loop is None:
            there = [i for _, i, _ in own]; return [(None, i, 0) for i in there + there[-2:0:-1]] + own
        K = self.loop[0]; return [(f, f % K - self.first, f // K) for f in range(-int(K * LIGHT), self.last + 1)]

    def round(self, X):
        """a garment's frames with the end of the stride led into its beginning, so that they can be gone through again and again"""
        if self.loop is None:
            return X
        K, on = self.loop; X = list(X); n = self.over; o = -self.first
        for i in range(n):
            k = float(B.ss(0, 1, (i + .5) / n)); f = o + K - n + i; X[f] = X[f] * (1 - k) + (X[f - K] + on) * k
        X[o + K] = X[o] + on; return X


def chase(suit, J_, keep):
    """The clothes from where the refit has them at the first of a job's frames, moving as it moves, through the others. keep(name, number, frame,
    places, map, rest) hears of those that are kept."""
    bld = suit.bld; st = bld.st; F_ = J_.frames; M = [st.mats(f[0], f[1]) for f in F_]; V = [st.verts(m) for m in M]; done = {}
    for w in suit.W:
        n, c, lay = w.name, w.c, w.lay; over = D.bridged(w.under.g, *w.bridge) if getattr(w, 'bridge', None) else (lambda x: x); light = n == 'lacinia'; U = (J_.round(done[w.under.name]) if light else done[w.under.name]) if w.under else [None] * len(F_)
        seen = {}; R = [bld.rest(n, bld.amounts(n, f[2], f[3])) for f in F_]; P = [bld.on(n, m, r) for m, r in zip(M, R)]; way = J_.way(light); go = lambda k: 0. if J_.loop is None else J_.loop[1] * k; put = lambda i, k: P[i][0] + go(k)

        def body(i, k):
            if i not in seen:
                seen[i] = lay.at(V[i], None if U[i] is None else over(U[i]))
            return seen[i][0] + go(k), seen[i][1]
        flies = n == 'tunica' and J_.what in FLIES; was = c.sth, c.ahead
        if flies:
            c.sth, c.ahead = APART, AHEAD; hangs = c.uvn[:, 1] < 1.02
        (_, i, k), (_, i1, k1) = way[:2]; c.x = put(i, k); c.v = (put(i1, k1) - c.x) / J_.dt; c.loose[:] = False; c.hold[:] = 0; c.let = 1.42; c.deep = .10; c.net = None; X0, N0 = body(i, k); p0 = c.x[c.pin].copy(); out = [c.x.copy()]
        for f, i, k in way[1:]:
            X1, N1 = body(i, k); p1 = put(i, k)[c.pin]; ledge = None
            if hasattr(w, 'ledge'):
                o, ring, low = w.ledge; ledge = (o, D.girdle(p0[ring]), D.girdle(p1[ring]), .010, low)
            c.frame(X0, X1, N0, N1, dt=J_.dt, sub=SUB, damp=.7, vsmooth=.03, pin=(c.pin, p0, p1), ledge=ledge); X0, N0, p0 = X1, N1, p1
            if flies:                                                       # led back as it turns: once a corner lies doubled under the panel there is no telling which is to be on top
                y = put(i, k); a, b = (fast.smoothed(fast.normals(q, w.g.T), *w.sewn, 2) for q in (c.x, y)); t = np.clip((OVER[0] - (a * b).sum(1)) / (OVER[0] - OVER[1]), 0, 1) * hangs; t = fast.smoothed(np.c_[t, t, t], *w.sewn, 6)[:, :1]; t[c.pin] = 0; c.x += (y - c.x) * (LED * t)
            out.append(c.x.copy())
            if f in J_.kept:
                keep(n, f, F_[i], c.x - go(k), P[i][1], R[i])
        done[n] = out[-len(F_):]; c.sth, c.ahead = was
    return done


def job(what):
    suit = STATE['suit']; bld = suit.bld; t0 = time.process_time(); J_ = Job(bld, what); out = {w.name: {} for w in suit.W}; nets = STATE['nets']

    def keep(n, f, F_, x, by, R):
        o, amt, a = bld.one.worn[n], bld.amounts(n, F_[2], F_[3]).astype('f4'), nets[n]; d = fast.told(x, by, R, o['turn'] + (o['Ts'] @ amt).reshape(-1, 2, 3), *a['d'])
        out[n][f] = np.concatenate([d[a['of']], fast.squeezed(x, *a['tri']) - o['sq'] - (o['Qs'] @ amt).reshape(-1, 2)], 1)
    chase(suit, J_, keep); at = sorted(J_.kept); return what, [J_.kept[f] for f in at], {n: np.array([v[f] for f in at], 'f4') for n, v in out.items()}, time.process_time() - t0, len(J_.frames) - 1


def again(q):
    """a job, with other settings for once: (what, {name of a setting: what it is to be})"""
    what, how = q; was = {k: globals()[k] for k in how}; globals().update(how)
    try:
        return job(what)
    finally:
        globals().update(was)


STATE = {}


def given(suit, nets):
    STATE.update(suit=suit, nets=nets)


def nets_of(suit):
    out = {}
    for w in suit.W:
        rp, rc, shut, dp, dj, src = w.rounds; uv = w.flat[w.g.Tuv]; g = copy.copy(w.g); g.UVc = uv; G, twice = B.slopes(g); out[w.name] = {'of': g.of, 'd': (dp, dj, fast.turned(uv, rp, rc, shut, dp, src)), 'tri': (g.T, g.Tuv, G, np.abs(twice) / 2, *w.drawn)}
    return out


# ------------------------------------------------------------------------------------------------------------- what is kept of it
WEIGH = np.r_[np.ones(3), np.full(6, .012), np.full(2, .004)].astype('f4')      # a tangent off by a tenth is as bad as a point off by a millimetre


def shaped(n, runs, r, area):
    """a garment's differences from the refit as an average, a few shapes, and their amounts. runs: [(gait, phases, differences)]"""
    Y = np.concatenate([d for _, _, d in runs]); u = np.concatenate([np.full(len(d), 1. / len(d) * (1. if isinstance(g, str) else .5)) for g, _, d in runs]); u /= u.sum(); mean = np.tensordot(u.astype('f4'), Y, 1)
    s = WEIGH * np.sqrt(area / area.mean())[:, None].astype('f4'); Z = ((Y - mean) * s).reshape(len(Y), -1); Q = Z * np.sqrt(u)[:, None].astype('f4'); r = min(r, len(Z) - 1)
    ev, U = np.linalg.eigh((Q @ Q.T).astype('f8')); P = U[:, np.argsort(-ev)[:r]].T.astype('f4') @ Q; P /= np.linalg.norm(P, axis=1, keepdims=True) + 1e-20; size = np.sqrt(len(area)); amt = (Z @ P.T) / size; shapes = (P * size).reshape(r, -1, 11) / s; at = 0; tab = {}; stand = []
    for g, ph, d in runs:
        e = amt[at:at + len(d)]; at += len(d)
        if not isinstance(g, str):
            stand.append((g[1], e.mean(0))); continue
        ph = np.array(ph); x = np.arange(B.PH) / B.PH; put = lambda x_: np.stack([np.interp(x_, ph, e[:, i]) for i in range(r)], 1); lo = ph[0]; k = B.ss(1 + lo, 1, x)[:, None] if lo < 0 else np.zeros((B.PH, 1)); tab[g] = (put(x) * (1 - k) + put(x - 1) * k).astype('f4')      # its end runs over into its beginning
    stand.sort(key=lambda q: q[0]); m = 127; p, v = np.array([q[0] for q in stand]), np.array([q[1] for q in stand]); x = np.arange(m) / m; j = np.searchsorted(p, x, 'right') - 1; i2 = (j + 1) % len(p); gap = (p[i2] - p[j]) % 1. if len(p) > 1 else np.ones(m); k = B.ss(0, 1, ((x - p[j]) / np.maximum(gap, 1e-9)))[:, None]; tab['idle'] = (v[j] * (1 - k) + v[i2] * k).astype('f4')
    return Told(name=n, mean=mean, shapes=shapes, tab=tab, amt=amt, u=u, Y=Y)


def torn(q):
    """a job: the metres along which the skirt, posed so, goes through itself behind"""
    M, X = q; bld = STATE['suit'].bld; o = bld.one.worn['tunica']; T, back = bld.one.hem; x = fast.carried(M, o['J'], o['Wt'], bld.F['tunica'], bld.c['tunica'], X)[0]; c = x[T].mean(1); r = np.sqrt(((x[T] - c[:, None]) ** 2).sum(2).max(1))
    return fast.cuts(x, T, back, cKDTree(c).query_pairs(2 * np.percentile(r, 99.5), output_type='ndarray'))


def cut(suit, t, pool):
    """by gait at which the skirt flies: the metres along which its back goes through itself a moment, as the refit has it and as t (the tunic told) does"""
    bld = suit.bld; when = [(g, g, 0., ph) for g in FLIES for ph in np.arange(16) / 16]; Ms = [bld.st.mats(*bld.pose(a, a, 0, ph, ph, 0))[bld.one.keep] for a, _, _, ph in when]
    ask = lambda X: np.array(pool.map(torn, list(zip(Ms, X)), 2)).reshape(len(FLIES), -1).mean(1); X, A, C = t.at(bld, when, slice(None)); his = ask(X - (A @ C.reshape(len(C), -1)).reshape(X.shape)); return dict(zip(FLIES, zip(his, ask(X))))


def caught(c):
    """(the refit's, its own): does it go through itself so much more than the refit's does?"""
    return c[1] > TORN[0] * c[0] + TORN[1]


def mended(suit, got, r, area, pool):
    """The tunic told by its shapes; and a gait at which its skirt had caught a corner in its own back gone through again (AGAIN), the best of it kept. Where none
    of the ways comes clean, the refit's folds again below the belt: folds that are not its own are better than a corner doubled through the panel. Gives the tunic,
    the jobs that are kept, and by gait the metres of cut a moment: the refit's, as first told, each other way's, as kept, and whether that is the refit."""
    bld = suit.bld; P = bld.one.worn['tunica']['rest']; tell = lambda got, own=lambda g: 1.: shaped('tunica', [(g, ph, d['tunica'] * own(g)) for g, ph, d, *_ in got], r, area)
    t = tell(got); first_ = now = cut(suit, t, pool); ways = {g: [] for g in FLIES}
    for g in FLIES:
        if caught(now[g]):
            for q in pool.map(again, [(g, how) for how in AGAIN], 1):
                other = [q if x[0] == g else x for x in got]; u = tell(other); c = cut(suit, u, pool); ways[g].append(c[g][1])
                if c[g][1] < now[g][1]:
                    got, t, now = other, u, c
    bad = [g for g in FLIES if caught(now[g])]; kept = now
    if bad:
        own = B.ss(0, .1, cKDTree(P[bld.one.skirt]).query(P)[0])[suit.W[1].g.of].astype('f4')[None, :, None]; t = tell(got, lambda g: own if g in bad else 1.); kept = cut(suit, t, pool)
    return t, got, {g: (now[g][0], first_[g][1], ways[g], kept[g][1], g in bad) for g in FLIES}


class Told(dict):
    """a garment as it is kept: name, mean, shapes, tab (amounts by gait); and what that was made from: amt, u (a frame's weight), Y (differences)"""
    __getattr__ = dict.__getitem__

    def at(self, bld, when, i):
        """where its points i are at some moments (a gait, another, how much of that, phase) as the game has them, still at rest; the amounts of its average and its own shapes then; and those"""
        o = bld.one.worn[self.name]; row = lambda t, x: t[int(x) % len(t)] * (1 - x + int(x)) + t[(int(x) + 1) % len(t)] * (x - int(x)); mix = lambda f: np.array([f(a, ph) * (1 - w) + f(b, ph) * w for a, b, w, ph in when], 'f4'); his = mix(lambda g, ph: bld.amounts(self.name, g, ph)); own = mix(lambda g, ph: np.r_[1, row(self.tab[g], ph * len(self.tab[g]))])
        C = np.concatenate([self.mean[None], self.shapes])[:, o['one'][i], :3]; S_ = o['S'].reshape(-1, 3, o['k'])[i].reshape(-1, o['k']); return o['rest'][i] + (his @ S_.T + own @ C.reshape(len(C), -1)).reshape(len(when), -1, 3), own, C

    def off(self):
        d = np.linalg.norm(self.mean[:, :3] + np.tensordot(self.amt, self.shapes[:, :, :3], 1) - self.Y[:, :, :3], axis=2) * 1000; return np.percentile(np.linalg.norm(self.Y[:, :, :3], axis=2) * 1000, [50, 95]), np.percentile(d, [50, 95, 99.9])


def lifted(suit, nets, under, t):
    """Told by a few shapes, and led from the end of a stride into its beginning, a skirt that lay on a thigh comes to lie in it here and there, and the
    trousers show through. So the game's own moments are gone through, and where the skirt would be inside the trousers as they are drawn (13 mm in, where the
    tunic hides them) its shapes are moved by as little as brings it out. Half-way between two gaits as well: there a leg stands on the arc between its two
    places, and the skirt on the chord. And with the longest steps it takes, at a walk and at a run. It is moved as cloth, a point with those round it: each by
    itself, off the nearest thigh, they were pushed at each other between the legs, into a crumpled crease. Gives how much of it was inside, and is."""
    bld = suit.bld; one = bld.one; w = suit.W[1]; i = one.skirt; T = suit.W[0].g.T; o, q = one.worn['tunica'], one.worn['braccae']; pull = .013 * B.ss(.52, .68, q['rest'][:, 1]); free = -.06
    when = [(g, g, 0., ph) for g in GAITS for ph in np.arange(32) / 32] + [('idle', 'idle', 0., ph) for ph in np.arange(6) / 6] + [(a, b, .5, ph) for a, b in BETWEEN for ph in np.arange(32) / 32]; far = [1.] * len(when)
    for g, v in ('brisk', WALKS), ('run', FASTEST / bld.metre):
        when += [(g, g, 0., ph) for ph in np.arange(32) / 32]; far += [min(1.5, max(1., v * bld.T[g] / bld.len[g]) ** .45)] * 32
    X, A, C = t.at(bld, when, i); Y, _, _ = under.at(bld, when, slice(None)); gap = np.ones((len(i), len(when)), 'f4'); way = np.zeros((len(i), 3, len(when)), 'f4'); need = np.full(gap.shape, free, 'f4')
    at = np.full(w.g.n, -1); at[i] = np.arange(len(i)); near_, by_ = w.sewn; own = [by_[near_[p]:near_[p + 1]] for p in i]; net = np.cumsum([0] + [len(x) for x in own]), at[np.concatenate(own)]; out = fast.smoothed(fast.normals(o['rest'], w.g.T), near_, by_, 60)[i]; out /= np.linalg.norm(out, axis=1)[:, None]
    for v, (a, b, half, ph) in enumerate(when):
        M = bld.st.mats(*bld.longer(*bld.pose(a, b, half, ph, ph, 0), far[v]))[one.keep]; y = fast.carried(M, q['J'], q['Wt'], bld.F['braccae'], bld.c['braccae'], Y[v])[0]; x, by = fast.carried(M, o['J'][i], o['Wt'][i], bld.F['tunica'][i], bld.c['tunica'][i], X[v])
        N = fast.normals(y, T); y -= N * pull[:, None]; d, k = cKDTree(y[one.thigh], 32, False, balanced_tree=False).query(x, distance_upper_bound=.06); near = np.isfinite(d); k = one.thigh[np.where(near, k, 0)]; g = ((x - y[k]) * N[k]).sum(1); u = np.einsum('nji,nj->ni', by[:, :, :3], N[k]); c = (u * out).sum(1); gap[near, v] = g[near]
        deep = np.flatnonzero(near & (g < 0) & ((c < 0) | (c < .35) & (g < -.006)))      # inside, and nearest to a face that looks at the other thigh or under him: out is past the nearest that looks out
        if len(deep):
            f = np.einsum('nij,nj->ni', by[deep, :, :3], out[deep]); f /= np.linalg.norm(f, axis=1)[:, None]; j = fast.facing(x[deep], f, y[one.thigh], N[one.thigh], .10); deep, j = deep[j >= 0], one.thigh[j[j >= 0]]
            k[deep] = j; g[deep] = ((x[deep] - y[j]) * N[j]).sum(1); u[deep] = np.einsum('nji,nj->ni', by[deep, :, :3], N[j]); c[deep] = (u[deep] * out[deep]).sum(1); gap[deep, v] = np.minimum(gap[deep, v], g[deep])
        way[:, :, v] = u; near &= c > INTO; need[near, v] = np.maximum(free, OFF * np.minimum(1, np.maximum(0, c[near])) - g[near])      # clear of what faces out; beside a thigh's side it only has to be out of it
    A1 = np.c_[np.ones(len(t.amt)), t.amt]; ev, U = np.linalg.eigh((A1 * t.u[:, None]).T @ A1); R_ = (U / np.sqrt(ev + 1e-9)) @ U.T; s = fast.lifts((A @ R_).astype('f4'), way, need, np.float32(free), *net, HOLD, TURNS) @ R_.astype('f4')
    left = gap + np.einsum('icv,ick,vk->iv', way, s, A.astype('f4'), optimize=True); d = np.zeros((len(C), w.g.n, 3)); d[:, i] = s.transpose(2, 0, 1); dp, dj, dw = nets['tunica']['d']; more = np.zeros((len(C),) + t.mean.shape, 'f4'); more[:, :, :3] = d[:, w.g.of]
    for e in (0, 1):                                                        # and what is told of the way it faces goes with it
        D_ = sp.csr_matrix((dw[:, e], dj, dp), shape=(w.g.n, w.g.n)); more[:, :, 3 + 3 * e:6 + 3 * e] = np.stack([D_ @ x for x in d])[:, w.g.of]
    t.update(mean=t.mean + more[0], shapes=t.shapes + more[1:]); return (gap < 0).mean(), (left < 0).mean()


def fewer(a, bits=BITS):
    """half floats with their last bits rounded off, which is what lets them pack"""
    x = np.asarray(a, 'f2').view('u2').astype('u4'); d = 10 - bits; r = np.minimum((x & 0x7fff) + (1 << d - 1), 0x7bff) >> d << d; return (r | x & 0x8000).astype('u2').view('f2')


def write(path, bld, suit, parts):
    """hero_pack.gd's file. For each garment: its average, `more` shapes and their amounts at each point of the stride; and where a few points are to be, for the game's test"""
    one = bld.one; O = E.Pack(4); O.head.update(build=name_of(bld.rec), rec=bld.rec, of='godot/tools/hero_cloth/regrade.py', cloth={}, check=[])
    for p in parts:
        n, mean, shapes, tab = p.name, p.mean, p.shapes, p.tab; x = one.worn[n]; k = x['k']; lay = lambda q: np.stack([np.c_[q[:, :3], np.zeros(len(q))], np.c_[q[:, 3:6], q[:, 9]], np.c_[q[:, 6:9], q[:, 10]]], 1); avg = (np.round((x['mean'] + lay(mean)) * 65536) / 65536).astype('f4'); more = fewer(np.stack([lay(q) for q in shapes], 1)); s = suit.wider[n]
        O.head['cloth'][n] = {'n': len(avg), 'k': k, 'from': x['from'], 'more': more.shape[1], 'let_out': {c: [round(float(v), 3) for v in np.percentile(s[:, i], [2, 50, 98])] for i, c in enumerate(('across', 'along'))}}; O.put(n + '.mean', avg); O.put(n + '.more', more); t = np.concatenate(list(tab.values()))
        for g, a in tab.items():
            O.put('%s.a.%s' % (n, g), a)
        O.put(n + '.lo', t.min(0)); O.put(n + '.hi', t.max(0)); own = np.unique(suit_of(suit, n).of, return_index=True)[1]; pick = np.linspace(0, len(own) - 1, 6).astype(int)
        for g, i in (('idle', 60), ('walk', 10), ('run', 40)):
            r = avg[own[pick], 0, :3] + (x['S'].reshape(-1, 3, k)[pick] @ x['a'][g][i]) + np.tensordot(tab[g][i], more[own[pick], :, 0, :3].astype('f8'), (0, 1)); y = np.einsum('nij,nj->ni', bld.F[n][pick], r) + bld.c[n][pick] - np.array([0, bld.lift, 0]); O.head['check'].append({'cloth': n, 'gait': g, 'row': i, 'at': [[int(own[p])] + v for p, v in zip(pick, y.round(5).tolist())]})
    z = O.write(path + '.new'); os.replace(path + '.new', path); return z


def suit_of(suit, n):
    return next(w.g for w in suit.W if w.name == n)


# ------------------------------------------------------------------------------------------------------------------------ all of it
def run(one, rec, out, jobs, log=print):
    t0 = time.time(); bld = Build(one, rec); suit = Suit(bld); nets = nets_of(suit); t1 = time.time(); todo = sorted(GAITS, key=lambda g: -one.gaits.T[g]) + [('stand', p) for p in STAND]; pool = mp.get_context('fork' if 'fork' in mp.get_all_start_methods() else 'spawn').Pool(jobs, given, (suit, nets))
    try:
        got = pool.map(job, todo, 1); t2 = time.time()
        area = {w.name: np.bincount(w.g.Tuv.ravel(), np.repeat(flat_slopes(w.g)[1], 3), len(w.g.of)) for w in suit.W}; tunic, got, tears = mended(suit, got, MORE['tunica'], area['tunica'], pool)
        parts = [tunic if w.name == 'tunica' else shaped(w.name, [(g, p, d[w.name]) for g, p, d, *_ in got], MORE[w.name], area[w.name]) for w in suit.W]; said = lifted(suit, nets, parts[0], parts[1])
        t3 = time.time(); skirt = one.worn['tunica']['one'][one.skirt]
        for g, ph, d, *_ in got:
            far = np.percentile(np.linalg.norm(d['tunica'][:, skirt, :3], axis=2), 95, axis=1)
            if far.max() > CAUGHT:
                log('  LOOK AT IT: %s, %.2f of the way: a twentieth of the skirt is over %.0f cm from where the refit has it. Caught on a hand?' % (g if isinstance(g, str) else 'standing', ph[int(far.argmax())] % 1, far.max() * 100))
    finally:
        pool.close(); pool.join()
    z = write(os.path.join(out, file_of(rec)), bld, suit, parts); frames = sum(g[4] for g in got)
    log('%s\n  %s: %.1f s (cut %.1f, %d frames in %d at once %.1f, for one processor %.0f; shapes %.1f, written %.1f), %.1f MB' % (name_of(rec), file_of(rec), time.time() - t0, t1 - t0, frames, jobs, t2 - t1, sum(g[3] for g in got), t3 - t2, time.time() - t3, z / 1e6))
    log('  of the skirt, inside the trousers as they are drawn: %.2f in 100 as first told, %.2f as kept' % tuple(100 * x for x in said))
    for g, (his, first_, ways, kept, given_) in tears.items():
        log('  %-4s the skirt goes through itself behind along %.0f cm a moment, the refit %.0f' % (g, 100 * first_, 100 * his) + ('; gone through again in %d other ways, %s: kept %.0f' % (len(ways), ', '.join('%.0f' % (100 * x) for x in ways), 100 * kept) if ways else '')
            + (', the refit here again' if given_ else ''))
    for w, p in zip(suit.W, parts):
        s = suit.wider[w.name]; o = p.off(); log('  %-8s let out: across %.2f to %.2f, along %.2f to %.2f   from the refit, mm half/95: %s   not told by its %d shapes, 50/95/99.9: %s' % (w.name, *np.percentile(s[:, 0], [2, 98]), *np.percentile(s[:, 1], [2, 98]), o[0].round(1), len(p.shapes), o[1].round(1)))
    return got, parts, suit


def main(argv):
    jobs = os.cpu_count()
    if '--jobs' in argv:
        i = argv.index('--jobs'); jobs = int(argv[i + 1]); argv = argv[:i] + argv[i + 2:]
    a, work, recs = argv[:7], argv[7], []
    for x in argv[8:]:
        r = json.load(open(x, encoding='utf-8')) if os.path.exists(x) else json.loads(x); recs += r if isinstance(r, list) else [r]
    for r in recs:
        assert r.get('body', 'mpfb_male') in ('mpfb_male', 'mpfb_female'), 'no folds of its own for %s: only the man and the woman have their way in fit.bin' % r['body']
    one = first(a, work); out = os.path.join(a[6], 'folds'); os.makedirs(out, exist_ok=True)
    for r in recs:
        run(one, r, out, jobs)


if __name__ == '__main__':
    main(sys.argv[1:])
