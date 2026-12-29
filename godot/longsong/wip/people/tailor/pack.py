"""all that the game reads of Longsong's people, in one folder.   python pack.py <folder> [robe_m robe_f ...]
  folk.json      what is where
  moves_<m|f>.bin   a row a moment, twenty a second: 22 joints of two half-float texels (how it is turned; where it is, less a metre), then for each cut nine: (its average's line, its shapes' line, how many shapes, 0) and the shapes' amounts, two a shape
  <cut>_<sex>.bin   the cloth of one cut on one body: averages, shapes, and the meshes at four distances, each packed by itself
  pieces.bin     heads, hands, boots, hats and what is held: the palace's own (godot/citadel/tools/make_folk.py), as they are there"""
import os, sys, json, zlib, shutil, env, moves, numpy as np
from body import Man, mf, J, JX
from scipy.spatial.transform import Rotation
CUTS = ('robe', 'tunic'); GAME = env.S + '/tailor/out/game/%s_%s.npz'; FOLK = env.S + '/ref/folk/'; MORE = ['sleep']
WIDE = 44 + 9 * len(CUTS)
KEEP = {'m': 'head_ short_beard beard long_beard long hands_ arms_ boots slippers quilt shift armour shawl great tall cap fur brim kerchief helmet veil', 'f': 'head_ long hands_ arms_ boots slippers quilt shift armour shawl great tall cap fur brim kerchief helmet veil', 'c': '*'}


class Bin:
    def __init__(s):
        s.b = b''

    def put(s, a, kind):
        """an array, packed by itself: [where, how long, how long unpacked, its shape...]"""
        r = np.ascontiguousarray(a).astype(kind).tobytes(); z = zlib.compress(r, 9); o = [len(s.b), len(z), len(r)] + list(a.shape); s.b += z; return o


def rows_of(m, q):
    A, T, loop, went, fps = m.rows(q); n = len(A); Q = Rotation.from_matrix(A.reshape(-1, 3, 3)).as_quat().reshape(n, 22, 4); 
    for i in range(1, n):      # (no joint the long way round between two rows)
        f = (Q[i] * Q[i - 1]).sum(1) < 0; Q[i, f] *= -1
    P = np.einsum('rjab,jb->rja', A, m.at) + T - [0, 1, 0]; o = np.zeros((n, 44, 4), 'f4'); o[:, 0::2] = Q; o[:, 1::2, :3] = P; return o, bool(loop), float(went), 20.


def hung(m, q):
    """where the hips and the head are in a movement, taken over all of it: [hips to the left, up, forward; head the same]"""
    A, T = m.rows(q)[:2]; at = lambda j: np.mean([A[i][j] @ m.at[j] + T[i][j] for i in range(0, len(A), 3)], axis=0); return [round(float(v), 4) for v in (*at(JX['Hips']), *at(JX['Head']))]


def necked(sex, n, r):
    """a head of the palace's: what its donor wore round the neck is painted on it (there a collar hides it). Below the jaw it gets the plain skin: the third number of its colour runs from 1, the picture, to -1, none of it"""
    V = np.frombuffer(r, '<f4', n * 3).reshape(n, 3); S = np.frombuffer(r, '<f4', n * 2, n * 32).reshape(n, 2); C = np.frombuffer(r, '<f4', n * 4, n * 40).reshape(n, 4).copy(); s = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
    y = np.interp(V[:, 2], [-.13, -.06, -.01, .03, .08], [1.700, 1.690, 1.662, 1.645, 1.640]) - (0 if sex == 'm' else .221); w = 1 - s(y - .008, y + .008, V[:, 1]); pic = S[:, 0] < .5
    if sex == 'm':
        w = np.where((C[:, 0] > .4) & (V[:, 2] > .02) & pic, 0, w)      # (a beard)
    else:
        w = w * np.where(pic, 1 - s(.35, .6, C[:, 0]), s(-.060, -.035, V[:, 2]))      # (hair that hangs down)
    C[pic, 2] = 1 - 2 * w[pic]; C[pic, 0] *= 1 - w[pic]; C[~pic, :3] += (np.array([.838, .678, .528]) - C[~pic, :3]) * w[~pic, None]; return r[:n * 40] + C.astype('<f4').tobytes() + r[n * 56:]


def main(out, which):
    os.makedirs(out, exist_ok=True); P = json.load(open(FOLK + 'folk.json')); X = {'joints': J, 'moves': {}, 'cloths': {}, 'bind': P['bind'], 'slots': P['slots'], 'stuffs': P['cloths'], 'eyes': P['eyes'], 'faces': P['faces'], 'holding': P['holding'], 'things': P['things'], 'pieces': {}, 'wide': WIDE}; G = {}
    for w in which:
        cut, sex = w.split('_'); z = np.load(GAME % (cut, sex)); G[w] = z; b = Bin(); L = json.loads(str(z['cut'])); e = {'file': w + '.bin', 'points': int(z['mean'].shape[1]), 'cut': L, 'mean': b.put(z['mean'], '<u2'), 'shape': b.put(z['shape'], 'u1'), 'levels': []}
        for lv in range(4):
            e['levels'].append([b.put(z['v%d' % lv], '<f4'), b.put(z['i%d' % lv], '<i4')])
        for q in ('collar', 'throat'):      # (points; which way they look, or how far along and down; bones and shares; triangles)
            e[q] = [b.put(z[q], '<f4'), b.put(z['collar_uv' if q == 'collar' else 'throat_n'], '<f4'), b.put(z[q + '_d'], '<f4'), b.put(z[q + '_t'], '<i4')]
        open(out + '/' + e['file'], 'wb').write(b.b); X['cloths'][w] = e; print(w, '%.1f MB' % (len(b.b) / 1e6), 'unpacked %.1f' % ((z['mean'].nbytes + z['shape'].nbytes) / 1e6), flush=True)
    for sex in 'mf':
        have = [w for w in which if w.endswith('_' + sex)]
        if not have:
            continue
        m = Man(sex); names = []
        for w in have:
            names += [q for q in json.loads(str(G[w]['at'])) if q not in names]
        R, of, n = [], {}, 0
        for q in names + MORE:
            o, loop, went, fps = rows_of(m, q); r = np.zeros((len(o), WIDE, 4), 'f4'); r[:, :44] = o
            for w in have:
                at = json.loads(str(G[w]['at'])); c = 44 + 9 * CUTS.index(w.split('_')[0]); r[:, c, 2] = -1
                if q in at:
                    ml, sl, k, a, cnt = at[q]; assert cnt == len(o), (q, cnt, len(o)); r[:, c] = [ml, sl, k, 0]; r[:, c + 1:c + 9] = G[w]['amount'][a:a + cnt].reshape(cnt, 8, 4)
            R.append(r); of[q] = [n, len(o), loop, round(went, 4), [w.split('_')[0] for w in have if q in json.loads(str(G[w]['at']))], hung(m, q)]; n += len(o)
        R = np.concatenate(R).astype('<f2'); z = zlib.compress(R.tobytes(), 9); open(out + '/moves_%s.bin' % sex, 'wb').write(z); X['moves'][sex] = {'file': 'moves_%s.bin' % sex, 'rows': n, 'raw': R.nbytes, 'of': of}; print('moves', sex, n, 'rows, %.1f MB' % (len(z) / 1e6), flush=True)
    raw = open(FOLK + 'data/pieces.bin', 'rb').read(); b = b''; NECKS, THR = {}, {}

    def piece(key, V, N, UV, slot, leaf, C, jw, T):
        nonlocal b
        n = len(V); r = b''.join([V.astype('<f4').tobytes(), N.astype('<f4').tobytes(), UV.astype('<f4').tobytes(), np.stack(np.broadcast_arrays(np.asarray(slot, '<f4').reshape(-1), np.full(n, leaf, '<f4')), 1).astype('<f4').tobytes(), C.astype('<f4').tobytes(), jw[0].astype('u1').tobytes(), np.round(jw[1] * 255).astype('u1').tobytes(), T.astype('<i4').tobytes()])
        z = zlib.compress(r, 9); X['pieces'][key] = [len(b), len(z), len(r), n, T.size, 0]; b += z
    for w in which:      # (the skin of the neck's opening, and the edge of the shirt in it)
        cut, sex = w.split('_'); z = G[w]
        if cut != 'robe':
            continue
        import fast, thin
        import neck, donors
        V, N, D, T = (z['throat' + q] for q in ('', '_n', '_d', '_t')); y0 = Man(sex).b.j('Neck')[1]; T = neck.breast(neck.Neck(sex, donors.get({'m': 'm/head_scout_0/0', 'f': 'f/head_f_scout_0/0'}[sex]), neck.ours(sex))).astype(T.dtype)      # (what the necks leave of it)
        kk = y0 / 1.534; wy = .062 * kk * np.clip((V[:, 1] - (y0 - .140 * kk)) / (.140 * kk), 0, 1); V = V - N * (.011 * neck.ss(-.004, .022, np.abs(V[:, 0]) - wy) * neck.ss(y0 - .004 * kk, y0 - .03 * kk, V[:, 1]))[:, None]      # (under the cloth it lies well below it)
        q = thin.Mesh(V[None], T, T, V[:, :2] * [1.6, 1.], np.arange(len(V)), np.zeros(len(V), int)); shade = np.clip(.62 + (V[:, 1] - (y0 - .11)) * 3.2, .55, 1.)
        for lv, k in enumerate((len(V), 90, 24)):
            if lv:
                T = q.to(k)[0]
            u, new = np.unique(T, return_inverse=True); piece('%s/throat/%d' % (sex, lv), V[u], N[u], V[u][:, :2], 1, 2, np.c_[np.tile([.838, .678, .528], (len(u), 1)), shade[u]], (D[0][u], D[1][u]), new.reshape(-1, 3)[:, ::-1])
        V, D, T, uv = (z['collar' + q] for q in ('', '_d', '_t', '_uv')); uv = uv.reshape(-1, 2); N = fast.normals(V, T.astype('i8')); q = thin.Mesh(V[None], T, T, uv, np.arange(len(V)), np.zeros(len(V), int))
        for lv, k in enumerate((len(V), 130, 36)):
            if lv:
                T = q.to(k)[0]
            u, new = np.unique(T, return_inverse=True); piece('%s/collar/%d' % (sex, lv), V[u] + N[u] * .0025, N[u], uv[u], 6, 2, np.tile([1., 1., 1., .92], (len(u), 1)), (D[0][u], D[1][u]), new.reshape(-1, 3)[:, ::-1])
    for sex in 'mf':      # (trousers under the short cut; the elders' crested cap: extra.py)
        if not any(w.endswith('_' + sex) for w in which):
            continue
        import thin, extra; from trim import most
        m = Man(sex); c = extra.crest(m)
        def disc(n, nt):      # (a tube laid flat, for thin.py: rings about a middle, each cell of it square)
            r = np.exp(np.arange(n) * 2 * np.pi / nt)[:, None]; a = np.arange(nt) / nt * 2 * np.pi; return np.stack([r * np.cos(a), r * np.sin(a)], 2).reshape(-1, 2)
        def three(name, parts, want):
            for lv in range(3):
                V, N, UV, D, T, S, H, base = [], [], [], [], [], [], [], 0
                for i, (v, n, uv, d, t, slot, sh, flat) in enumerate(parts):
                    if lv:
                        t = L[i].to(want[i][lv])[0]
                    u, new = np.unique(t, return_inverse=True); V.append(v[u]); N.append(n[u]); UV.append(uv[u]); D.append(d[u]); S.append(np.full(len(u), slot)); H.append(sh[u]); T.append(new.reshape(-1, 3) + base); base += len(u)
                if lv == 0:
                    L = [thin.Mesh(v[None], t, t, flat, np.arange(len(v)), np.zeros(len(v), int)) for v, n, uv, d, t, slot, sh, flat in parts]
                V = np.concatenate(V)
                piece('%s/%s/%d' % (sex, name, lv), V, np.concatenate(N), np.concatenate(UV), np.concatenate(S)[:, None], 2, np.c_[np.ones((len(V), 3)), np.concatenate(H)], most(np.concatenate(D)), np.concatenate(T)[:, ::-1])
        V, N, UV, D, T, slot, sh = extra.trousers(m)['trousers']; n = len(V) // 2; k = n // 30; three('trousers', [(V[a:a + n], N[a:a + n], UV[a:a + n], D[a:a + n], T[(T[:, 0] >= a) & (T[:, 0] < a + n)] - a, slot, sh[a:a + n], disc(k, 30)) for a in (0, n)], [(0, 330, 90)] * 2)
        q, z = c['crest'], c['crest_comb']; three('crest', [(*q, disc(len(q[0]) // 40, 40)), (*z, np.stack(np.meshgrid(np.arange(len(z[0]) // 9), np.arange(9) * 1., indexing='ij'), 2).reshape(-1, 2))], [(0, 180, 50), (0, 130, 40)])
    for k, q in P['pieces'].items():
        w, nm, lv = k.split('/')
        if w in KEEP and (KEEP[w] == '*' or nm in P['things'] or any(nm == a or (a.endswith('_') and nm.startswith(a)) for a in KEEP[w].split())):
            z = raw[q[0]:q[0] + q[1]]
            if nm.startswith('head_') and w in 'mf':      # (without its stump, and with a neck of ours: neck.py)
                import neck, donors
                if (w, nm) not in NECKS: NECKS[w, nm] = neck.Neck(w, donors.get('%s/%s/0' % (w, nm)), THR.setdefault(w, neck.ours(w)))
                o = neck.joined(neck.bare(w, donors.get(k)), NECKS[w, nm], int(lv), w); r = neck.packed(o); z = zlib.compress(r, 9); X['pieces'][k] = [len(b), len(z), len(r), len(o['v']), o['i'].size, 0]; b += z; continue
            X['pieces'][k] = [len(b), len(z)] + q[2:]; b += z
    for f in ('cloth.jpg', 'weave.jpg', 'skins.jpg'):
        shutil.copy(FOLK + 'data/' + f, out)
    shutil.copy(env.S + '/tailor/out/bands.png', out); shutil.copy(env.S + '/gx/godot/data/hero/char/tex/wool.webp', out)
    open(out + '/pieces.bin', 'wb').write(b); json.dump(X, open(out + '/folk.json', 'w'), separators=(',', ':')); print('pieces', len(X['pieces']), '%.1f MB' % (len(b) / 1e6), '| all', '%.1f MB' % (sum(os.path.getsize(out + '/' + f) for f in os.listdir(out)) / 1e6))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:] or [f[:-4] for f in sorted(os.listdir(env.S + '/tailor/out/game')) if f.endswith('.npz')])
