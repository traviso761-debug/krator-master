"""CASTS: a hand and its forearm, taken from the repo's own bodies (core/charactermodels/donors) and made fit to be a statue: welded, evened out, made twice as fine, cut off
under the elbow as a statue breaks. The citadel's marble arm (cd_z_bowl.gd) and the arms that hold the lamps of the Golden Way (cd_z_harem.gd) are these.

    python3 godot/citadel/tools/make_cast.py          writes godot/citadel/data/cast/<name>.bin

The file (cd_cast.gd reads it): 4 numbers (uint32: points, triangles of the skin, triangles of what is broken, 1); then for each point 8 (float32: x y z, its normal, how deep in a
hollow it lies, 0 open .. 1, and the axis, 0 1 2, its picture is laid on along: points on a seam are there twice); then the triangles (uint32, the skin's first, clockwise as Godot
has them). A hand lies in its own axes: the wrist at the origin, the fingers toward +z, the palm up (+y), the forearm toward -z; one unit = the
length of the hand from the wrist to the tip of the middle finger."""
import json, os, struct, sys
import numpy as np

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
OUT = os.path.join(ROOT, 'godot', 'citadel', 'data', 'cast')
CT = {5120: 'i1', 5121: 'u1', 5122: 'i2', 5123: 'u2', 5125: 'u4', 5126: 'f4'}
NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def load(p):
    b = open(p, 'rb').read()
    n, = struct.unpack('<I', b[12:16])
    j = json.loads(b[20:20 + n])
    data = b[20 + n + 8:]

    def acc(i):
        a = j['accessors'][i]
        v = j['bufferViews'][a['bufferView']]
        c = NC[a['type']]
        dt = np.dtype('<' + CT[a['componentType']])
        off = v.get('byteOffset', 0) + a.get('byteOffset', 0)
        st = v.get('byteStride') or dt.itemsize * c
        raw = np.frombuffer(data, dtype='u1', count=st * (a['count'] - 1) + dt.itemsize * c, offset=off)
        idx = np.arange(a['count'])[:, None] * st + np.arange(dt.itemsize * c)[None, :]
        return np.frombuffer(raw[idx].tobytes(), dtype=dt).reshape(a['count'], c)
    pr = j['meshes'][0]['primitives'][0]
    at = pr['attributes']
    names = [j['nodes'][q].get('name') for q in j['skins'][0]['joints']]
    ibm = acc(j['skins'][0]['inverseBindMatrices']).astype(float).reshape(-1, 4, 4).transpose(0, 2, 1)
    joints = {nm: np.linalg.inv(ibm[i])[:3, 3] for i, nm in enumerate(names)}
    return acc(at['POSITION']).astype(float), acc(pr['indices']).reshape(-1, 3).astype(int), acc(at['JOINTS_0']).astype(int), acc(at['WEIGHTS_0']).astype(float), names, joints


def weld(V, F, eps=1e-5):
    k = np.round(V / eps).astype(np.int64)
    _, first, inv = np.unique(k, axis=0, return_index=True, return_inverse=True)
    F = inv.reshape(-1)[F]
    F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 2] != F[:, 0])]
    return V[first], F


def tidy(V, F):
    u, inv = np.unique(F, return_inverse=True)
    return V[u], inv.reshape(-1, 3)


def biggest(V, F):
    par = np.arange(len(V))

    def find(a):
        while par[a] != a:
            par[a] = par[par[a]]
            a = par[a]
        return a
    for f in F:
        a = find(f[0])
        for q in f[1:]:
            par[find(q)] = a
    root = np.array([find(i) for i in range(len(V))])
    c = np.bincount(root[F[:, 0]])
    return tidy(V, F[root[F[:, 0]] == c.argmax()])


def edges(F):
    e = np.vstack([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    return np.unique(np.sort(e, axis=1), axis=0, return_counts=True)


def smooth(V, F, lam, mu, times, fixed=None):
    e, _ = edges(F)
    n = len(V)
    deg = np.bincount(e.ravel(), minlength=n)[:, None]
    for t in range(times):
        for w in (lam, mu):
            s = np.zeros_like(V)
            np.add.at(s, e[:, 0], V[e[:, 1]])
            np.add.at(s, e[:, 1], V[e[:, 0]])
            D = s / np.maximum(1, deg) - V
            if fixed is not None:
                D[fixed] = 0
            V = V + w * D
    return V


def loop(V, F):
    """one step of Loop's subdivision"""
    e, cnt = edges(F)
    key = {(a, b): i for i, (a, b) in enumerate(map(tuple, e))}
    n = len(V)
    opp = np.zeros((len(e), 3))
    for f in F:
        for a, b, c in ((f[0], f[1], f[2]), (f[1], f[2], f[0]), (f[2], f[0], f[1])):
            opp[key[(min(a, b), max(a, b))]] += V[c]
    E = np.where((cnt == 2)[:, None], 0.375 * (V[e[:, 0]] + V[e[:, 1]]) + 0.125 * opp, 0.5 * (V[e[:, 0]] + V[e[:, 1]]))
    deg = np.bincount(e.ravel(), minlength=n)
    s = np.zeros_like(V)
    np.add.at(s, e[:, 0], V[e[:, 1]])
    np.add.at(s, e[:, 1], V[e[:, 0]])
    beta = np.where(deg > 0, (0.625 - (0.375 + 0.25 * np.cos(2 * np.pi / np.maximum(deg, 1))) ** 2) / np.maximum(deg, 1), 0)[:, None]
    P = V * (1 - deg[:, None] * beta) + beta * s
    be = e[cnt == 1]
    on = np.unique(be)
    if len(on):
        bs = np.zeros_like(V)
        bd = np.zeros(n)
        np.add.at(bs, be[:, 0], V[be[:, 1]])
        np.add.at(bs, be[:, 1], V[be[:, 0]])
        np.add.at(bd, be.ravel(), 1)
        P[on] = 0.75 * V[on] + 0.25 * bs[on] / np.maximum(1, bd[on])[:, None]
    G = []
    for f in F:
        a = n + key[(min(f[0], f[1]), max(f[0], f[1]))]
        b = n + key[(min(f[1], f[2]), max(f[1], f[2]))]
        c = n + key[(min(f[2], f[0]), max(f[2], f[0]))]
        G += [(f[0], a, c), (a, f[1], b), (c, b, f[2]), (a, b, c)]
    return np.vstack([P, E]), np.array(G)


def normals(V, F):
    n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    N = np.zeros_like(V)
    for k in range(3):
        np.add.at(N, F[:, k], n)
    return N / np.maximum(1e-12, np.linalg.norm(N, axis=1))[:, None]


def hollows(V, F, N):
    """0 where it is open, 1 deep in a fold: how far the neighbours stand over the skin, spread a little"""
    e, _ = edges(F)
    d = V[e[:, 1]] - V[e[:, 0]]
    L = np.linalg.norm(d, axis=1) + 1e-9
    s = np.zeros(len(V))
    c = np.zeros(len(V))
    np.add.at(s, e[:, 0], (d * N[e[:, 0]]).sum(1) / L)
    np.add.at(s, e[:, 1], (-d * N[e[:, 1]]).sum(1) / L)
    np.add.at(c, e.ravel(), 1)
    h = s / np.maximum(1, c)
    for _ in range(3):
        q = np.zeros(len(V))
        np.add.at(q, e[:, 0], h[e[:, 1]])
        np.add.at(q, e[:, 1], h[e[:, 0]])
        h = 0.5 * h + 0.5 * q / np.maximum(1, c)
    return np.clip(0.5 + h * 3.2, 0, 1)


def noise(P, f, seed):
    """value noise, smooth, about 0"""
    Q = P * f
    i = np.floor(Q).astype(np.int64)
    t = Q - i
    t = t * t * t * (t * (t * 6 - 15) + 10)
    out = np.zeros(len(P))
    for c in range(8):
        o = np.array([c & 1, c >> 1 & 1, c >> 2 & 1])
        q = i + o
        h = (q[:, 0] * 73856093 ^ q[:, 1] * 19349663 ^ q[:, 2] * 83492791 ^ seed * 2654435761) & 0xffffffff
        h = (h * 1103515245 + 12345) & 0x7fffffff
        h = (h ^ (h >> 13)) & 0xffff
        w = np.prod(np.where(o[None, :] == 1, t, 1 - t), axis=1)
        out += w * (h / 32767.5 - 1.0)
    return out


def part_of(V, F, c, n, r, tip=None):
    """the vertices past the plane (c, n), within r of c and joined to the farthest of them (or to the one at `tip`)"""
    d = (V - c) @ n
    m = (d > 0) & (np.linalg.norm(V - c, axis=1) < r)
    G = F[m[F].any(1)]
    seed = np.where(m)[0][np.argmax(d[m]) if tip is None else np.argmin(np.linalg.norm(V[m] - tip, axis=1))]
    got = np.zeros(len(V), bool)
    got[seed] = True
    while True:
        t = got[G].any(1)
        new = np.zeros(len(V), bool)
        new[G[t].ravel()] = True
        new &= m
        if (new & ~got).sum() == 0:
            return got
        got |= new


def snap(V, F, c, n, r, rough, seed, tip=None):
    """break something off: what lies past the plane goes, and a face of raw stone closes the end. -> V, F, the triangles of the break"""
    off = part_of(V, F, c, n, r, tip)
    d = (V - c) @ n
    V = list(V)
    keep, seg, mid = [], [], {}

    def cross(a, b):
        k = (min(a, b), max(a, b))
        if k not in mid:
            t = d[a] / (d[a] - d[b]) if abs(d[a] - d[b]) > 1e-12 else 0.5
            mid[k] = len(V)
            V.append(np.asarray(V[a]) * (1 - t) + np.asarray(V[b]) * t)
        return mid[k]
    for f in F:
        q = off[f]
        if not q.any():
            keep.append(f)
        elif not q.all():
            i = int(np.where(q != q[(np.arange(3) + 1) % 3])[0][0])
            for turn in range(3):
                a, b, e = f[turn], f[(turn + 1) % 3], f[(turn + 2) % 3]
                if off[a] != off[b] and off[a] != off[e]:
                    break
            ab, ae = cross(a, b), cross(a, e)
            if off[a]:
                keep += [(ab, b, e), (ab, e, ae)]
                seg.append((ae, ab))
            else:
                keep.append((a, ab, ae))
                seg.append((ab, ae))
    nxt = dict(seg)
    loops = []
    while nxt:
        a, b = nxt.popitem()
        l = [a, b]
        while b in nxt:
            b = nxt.pop(b)
            l.append(b)
        if l[0] == l[-1]:
            loops.append(l[:-1])
    l = max(loops, key=len)
    V = np.array(V)
    # the break: rings from the edge in, thrown about along the plane's normal
    ring = V[l]
    m = ring.mean(0)
    size = np.linalg.norm(ring - m, axis=1).mean()
    K = 9
    base = len(V)
    pts, tri = [ring.copy()], []
    for k in range(1, K):
        t = k / K
        p = m + (ring - m) * (1 - t)
        p = p + n[None, :] * (min(1.0, 2.6 * t) * size * rough * (noise(p, 2.2 / size, seed) + 0.35 * noise(p, 5.0 / size, seed + 5)))[:, None]
        pts.append(p)
    pts.append((m + n * size * rough * 0.3)[None, :])
    P = np.vstack(pts)
    L = len(l)
    for k in range(K - 1):
        for i in range(L):
            a, b = base + k * L + i, base + k * L + (i + 1) % L
            tri += [(a, b, b + L), (a, b + L, a + L)]
    for i in range(L):
        tri.append((base + (K - 1) * L + i, base + (K - 1) * L + (i + 1) % L, base + K * L))
    tri = np.array(tri)
    g = np.cross(P[tri[:, 1] - base] - P[tri[:, 0] - base], P[tri[:, 2] - base] - P[tri[:, 0] - base]) @ n
    if g.sum() < 0:
        tri = tri[:, [0, 2, 1]]
    return np.vstack([V, P]), np.array(keep), tri


def groove(V, N, line, wide, deep, rows=4, side=0.15):
    """a line pressed into what looks up: line = points (x, z)"""
    q = np.array(line, float)
    fine = []
    for i in range(len(q) - 1):
        p0, p1, p2, p3 = q[max(i - 1, 0)], q[i], q[i + 1], q[min(i + 2, len(q) - 1)]
        for t in np.linspace(0, 1, 12, endpoint=False):
            fine.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    fine.append(q[-1])
    fine = np.array(fine)
    s = np.linspace(0, 1, len(fine))
    best = np.full(len(V), 9.0)
    at = np.zeros(len(V))
    for i in range(len(fine)):
        d = np.hypot(V[:, 0] - fine[i, 0], V[:, 2] - fine[i, 1])
        m = d < best
        best[m] = d[m]
        at[m] = s[i]
    amp = np.clip(np.minimum(at, 1 - at) * 6, 0.15, 1)
    return V - N * (deep * amp * np.exp(-(best / wide) ** 2) * np.clip((N[:, 1] - side) * 3, 0, 1))[:, None]


def arm(src, side, name, turn):
    V, F, J, W, names, joints = load(os.path.join(ROOT, 'core', 'charactermodels', 'donors', src))
    hand = names.index(side + 'Hand')
    fore = names.index(side + 'ForeArm')
    w = sum((W * (J == q)).sum(1) for q in (hand, fore, names.index(side + 'Arm')))
    V2, F2 = tidy(V, F[(w > 0.5)[F].all(1)])
    V2, F2 = weld(V2, F2)
    V2, F2 = biggest(V2, F2)
    wrist = joints[side + 'Hand']
    wh = (W * (J == hand)).sum(1)
    H = V[wh > 0.6]
    far = H[np.argsort(-np.linalg.norm(H - wrist, axis=1))[:40]].mean(0)
    z = (far - wrist) / np.linalg.norm(far - wrist)
    _, _, vt = np.linalg.svd(H - H.mean(0), full_matrices=False)
    up = vt[2]
    if up @ (H[np.argsort(-(H @ up))[:60]].mean(0) - H.mean(0)) < 0:
        up = -up
    up = (up - z * (up @ z)) * turn
    up /= np.linalg.norm(up)
    P = (V2 - wrist) @ np.vstack([np.cross(up, z), up, z]).T
    return P / P[:, 2].max(), F2


def write(name, V, skin, raw, N=None):
    """every vertex in as many copies as it has sides to be drawn on: the picture of the stone is laid on along x, y or z"""
    N = normals(V, np.vstack([skin, raw]) if len(raw) else skin) if N is None else N
    h = hollows(V, skin, N)
    out = {}
    pv, tris = [], [[], []]
    for g, F in enumerate((skin, raw)):
        if not len(F):
            continue
        Nf = normals(V, F) if g == 1 else N
        for f in F:
            ax = int(np.argmax(np.abs(np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]))))
            t = []
            for q in f:
                k = (int(q), ax, g)
                if k not in out:
                    out[k] = len(pv)
                    pv.append((*V[q], *Nf[q], h[q] if g == 0 else 0.5, float(ax)))
                t.append(out[k])
            tris[g] += [t[0], t[2], t[1]]          # (clockwise)
    pv = np.array(pv, '<f4')
    path = os.path.join(OUT, name + '.bin')
    with open(path + '.tmp', 'wb') as fo:
        fo.write(struct.pack('<4I', len(pv), len(tris[0]) // 3, len(tris[1]) // 3, 1))
        fo.write(pv.tobytes())
        fo.write(np.array(tris[0] + tris[1], '<u4').tobytes())
    os.replace(path + '.tmp', path)
    print(name, len(pv), 'points', len(tris[0]) // 3, '+', len(tris[1]) // 3, 'triangles', os.path.getsize(path) // 1024, 'KB', 'hollow %.2f' % h.mean())


def cracks(V, N, planes, seed):
    """where it has been in pieces: a fine black line round it, a little open"""
    for c, n, wide, deep in planes:
        n = np.array(n, float)
        n /= np.linalg.norm(n)
        d = (V - np.array(c)) @ n + 0.020 * noise(V, 9.0, seed) + 0.007 * noise(V, 31.0, seed + 1)
        V = V - N * (deep * np.exp(-(d / wide) ** 2))[:, None]
        seed += 3
    return V


def cramps(V, F, planes):
    """where the iron cramps go that hold the pieces: a place on the skin over a crack, which way is out, which way is across the crack"""
    N = normals(V, F)
    e, _ = edges(F)
    out = []
    for c, n in planes:
        n = np.array(n, float)
        n /= np.linalg.norm(n)
        d = (V - np.array(c)) @ n
        m = d[e[:, 0]] * d[e[:, 1]] < 0
        a, b = e[m, 0], e[m, 1]
        t = (d[a] / (d[a] - d[b]))[:, None]
        P = V[a] * (1 - t) + V[b] * t
        Q = N[a] * (1 - t) + N[b] * t
        mid = P.mean(0)
        ang = np.degrees(np.arctan2(P[:, 1] - mid[1], P[:, 0] - mid[0]))
        for want in (12, 50, 90, 128, 168):
            i = int(np.argmin(np.abs(ang - want)))
            q = Q[i] / np.linalg.norm(Q[i])
            al = n - q * (n @ q)
            out.append([round(float(v), 4) for v in (*P[i], *q, *(al / np.linalg.norm(al)))])
    with open(os.path.join(OUT, 'hand_marble.json'), 'w', encoding='utf-8', newline='\n') as fo:
        json.dump({'cramps': out}, fo)
        fo.write('\n')


def marble():
    """the great one: a left hand, open, the palm up; the third finger gone at its middle joint, the thumb's end chipped, broken off at the elbow, and put together again across the wrist"""
    V, F = arm('base_m.glb', 'Left', 'hand_m', 1.0)
    V = smooth(V, F, 0.5, -0.53, 2)
    V, F = loop(V, F)
    V = smooth(V, F, 0.5, -0.53, 3)
    V, F = loop(V, F)
    # the lines of the palm: of the heart, the head, the life; the creases of the fingers
    N = normals(V, F)
    for line, w, d in [([(-0.310, 0.34), (-0.20, 0.44), (-0.08, 0.475), (0.03, 0.50), (0.075, 0.545)], 0.0085, 0.016),
                       ([(0.150, 0.385), (0.06, 0.375), (-0.06, 0.33), (-0.17, 0.25), (-0.23, 0.17)], 0.0085, 0.015),
                       ([(0.150, 0.390), (0.07, 0.34), (0.005, 0.25), (-0.012, 0.15), (0.03, 0.04)], 0.0100, 0.019),
                       ([(-0.18, 0.012), (-0.08, 0.030), (0.02, 0.012)], 0.0070, 0.010), ([(-0.17, -0.025), (-0.07, -0.012), (0.02, -0.030)], 0.0060, 0.007),
                       ([(0.012, 0.600), (0.06, 0.612), (0.112, 0.600)], 0.0065, 0.009), ([(0.018, 0.755), (0.07, 0.765), (0.116, 0.750)], 0.0060, 0.008),
                       ([(-0.105, 0.625), (-0.05, 0.640), (0.000, 0.625)], 0.0065, 0.009), ([(-0.095, 0.790), (-0.05, 0.800), (0.002, 0.785)], 0.0060, 0.008),
                       ([(-0.305, 0.560), (-0.26, 0.575), (-0.215, 0.565)], 0.0060, 0.008), ([(-0.300, 0.690), (-0.26, 0.700), (-0.215, 0.690)], 0.0055, 0.007),
                       ([(0.205, 0.330), (0.255, 0.300), (0.275, 0.262)], 0.0065, 0.008), ([(0.262, 0.455), (0.305, 0.445), (0.345, 0.420)], 0.0060, 0.007)]:
        V = groove(V, N, line, w, d)
    N = normals(V, F)
    V = cracks(V, N, [((-0.09, 0.0, -0.17), (0.25, 0.10, 1.0), 0.0105, 0.020), ((0.02, 0.0, -0.66), (-0.30, 0.18, 1.0), 0.0095, 0.016)], 11)
    cramps(V, F, [((-0.09, 0.0, -0.17), (0.25, 0.10, 1.0)), ((0.02, 0.0, -0.66), (-0.30, 0.18, 1.0))])
    # weather: rain has eaten it, more from above
    N = normals(V, F)
    V = V - N * ((0.0030 * noise(V, 11.0, 21) + 0.0018 * noise(V, 27.0, 22) + 0.0045 * np.clip(noise(V, 17.0, 23) - 0.45, 0, 1)) * (0.6 + 0.5 * np.clip(N[:, 1], 0, 1)))[:, None]
    raws = []
    n = np.array([0.18, 0.24, -1.0])
    V, F, raw = snap(V, F, np.array([0.02, 0.05, -1.22]), n / np.linalg.norm(n), 9.0, 0.24, 3)
    raws.append(raw)
    n = np.array([-0.10, 0.42, 0.90])
    V, F, raw = snap(V, F, np.array([-0.140, -0.045, 0.715]), n / np.linalg.norm(n), 0.30, 0.34, 5, np.array([-0.141, 0.055, 0.939]))
    raws.append(raw)
    n = np.array([0.72, 0.30, 0.62])
    V, F, raw = snap(V, F, np.array([0.345, 0.02, 0.548]), n / np.linalg.norm(n), 0.12, 0.30, 8, np.array([0.355, 0.017, 0.59]))
    raws.append(raw)
    return V, F, np.vstack(raws)


def lampbearer():
    """a left arm, life size and a little over, held out, the palm up"""
    V, F = arm('base_f.glb', 'Left', 'hand_f', -1.0)
    V = smooth(V, F, 0.5, -0.53, 2)
    V, F = loop(V, F)
    V = smooth(V, F, 0.5, -0.53, 3)
    return V, F


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    V, F, R = marble()
    write('hand_marble', V, F, R)
    if os.environ.get('LOOK'):
        np.savez(os.path.join(os.environ['LOOK'], 'marble.npz'), V=V, F=F, R=R)
    V, F = lampbearer()
    write('hand_lamp', V, F, [])
    if os.environ.get('LOOK'):
        np.savez(os.path.join(os.environ['LOOK'], 'lamp.npz'), V=V, F=F, R=np.zeros((0, 3), int))
