"""The scans that were taken from in front (a cliff, two faces) closed to whole rocks, for the rock that stands about in the open world
(krator/rocks/krock_crag.gd). bake_rocks.py closes them too, for the hero slice, where their backs are in the hill: straight back from the scan's own
edge, as raggedly as that was cut. By a trail one walks round them and looks down on them, and the edge was a crown of torn paper with folded paper
behind it. Here

  - the edge is drawn to a smooth line, and the last tenth of the scan with it;
  - from there the rock goes on back and rounds off, closed, with flat faces where joints have split it;
  - CUSTOM0.x of a point of the scan says how near its edge it is: shaders/near/crag.gdshader goes over from the scan's picture to the wall's there.

    HERO_SCANS=<folder of Poly Haven downloads> python bake_crags.py      # writes data/hero/ground/crags.bin (all six pieces)
"""
import os

import numpy as np
from scipy import ndimage
from scipy.spatial import Delaunay, cKDTree

import land
import meshpack
import pack
from bake_rocks import MODELS, SKINS, cut, gltf, tail

PIECES = ('cliff', 'face1', 'face2', 'long', 'tall', 'block')
EVEN = 0.050         # how far along the edge its line is averaged, of the piece's greatest width
RAGGED = 0.018       # and how far from that line it may still stray: a broken edge, not a torn one
PULL = 0.13          # how far in from it the scan gives way
BACK = 0.32          # how far the back lies behind the scan's own last point, of its depth (as in bake_rocks.close: the pieces keep their size)
RINGS = 40
JOINTS = 13          # planes that split the back
GRID = 0.016         # metres between the back's points, of the piece's greatest width
EDGE = 0.10          # how far in from its edge the scan's picture goes over into the wall's


def loops_of(V, F, size):
    """the open edges of a skin, each a list of its vertices in order"""
    _, one, weld = np.unique(np.round(V / size.max() * 1e5).astype(np.int64), axis=0, return_index=True, return_inverse=True)
    weld = weld.reshape(-1)
    H = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    h = weld[H]
    ok = h[:, 0] != h[:, 1]
    H, h = H[ok], h[ok]
    k = len(one)
    fwd = h[:, 0].astype(np.int64) * k + h[:, 1]
    rim = np.flatnonzero(~np.isin(h[:, 1].astype(np.int64) * k + h[:, 0], fwd))
    nxt = {}
    for i in rim:
        nxt.setdefault(int(h[i, 0]), []).append((int(h[i, 1]), int(H[i, 0])))
    loops = []
    while nxt:
        a = next(iter(nxt))
        L, at = [], a
        while at in nxt:
            b, src = nxt[at].pop()
            if not nxt[at]:
                del nxt[at]
            L.append(src)
            at = b
            if at == a:
                break
        loops.append(L)
    return loops, weld


def even(P, far):
    """a closed line averaged over `far` metres of itself: where each of its points goes, and how far along it each lies, 0 to 1"""
    step = np.linalg.norm(np.diff(P, axis=0, append=P[:1]), axis=1)
    s = np.concatenate([[0], np.cumsum(step)])
    n = 2048
    u = np.arange(n) / n * s[-1]
    Q = np.stack([np.interp(u, s, np.append(P[:, c], P[0, c])) for c in range(3)], 1)
    Q = ndimage.gaussian_filter1d(Q, far / s[-1] * n, axis=0, mode='wrap')
    return np.stack([np.interp(s[:-1], np.append(u, s[-1]), np.append(Q[:, c], Q[0, c])) for c in range(3)], 1), s[:-1] / s[-1]


def whole(V, N, UV, F, seed):
    size = np.ptp(V, 0)
    big = size.max()
    loops, weld = loops_of(V, F, size)
    L = max(loops, key=lambda q: np.linalg.norm(np.diff(V[q], axis=0), axis=1).sum())
    P = V[L]
    E, along = even(P, EVEN * big)
    r = even(P, 0.010 * big)[0] - E
    E = E + r * np.minimum(1.0, RAGGED * big / np.maximum(np.linalg.norm(r, axis=1, keepdims=True), 1e-9))
    # the scan follows its edge
    t = cKDTree(P)
    d, j = t.query(V, k=32)
    w = np.exp(-(d / np.maximum(d[:, :1] * 0.6, 0.004 * big)) ** 2)
    move = ((E - P)[j] * w[..., None]).sum(1) / w.sum(1)[:, None]
    q = np.clip(d[:, 0] / (PULL * big), 0, 1)
    V = V + move * ((1 - q) ** 2 * (1 + 2 * q))[:, None]
    same = {int(weld[a]): b for a, b in zip(L, E)}
    for i in np.flatnonzero(d[:, 0] < 1e-9 * big):                      # (its own points go exactly there, every copy of them)
        if int(weld[i]) in same:
            V[i] = same[int(weld[i])]
    near = np.clip(1 - d[:, 0] / (EDGE * big), 0, 1)
    # the rest of the rock, first round: back from the edge, narrowing to a point low down behind
    m = len(L)
    E = V[L]
    zb = V[:, 2].min() - BACK * size[2]
    c = np.array([E[:, 0].mean(), V[:, 1].min() + 0.30 * size[1]])
    T = np.roll(E, -3, 0) - np.roll(E, 3, 0)
    T = ndimage.gaussian_filter1d(T, m * 0.012, axis=0, mode='wrap')
    out = np.stack([T[:, 1], -T[:, 0]], 1)
    out /= np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-9)
    if ((E[:, :2] - c) * out).sum() < 0:
        out = -out
    R = [E]
    for r in range(1, RINGS + 1):
        a = (r / RINGS) ** 1.15 * np.pi / 2
        rho = max(np.cos(a), 0.0) ** 0.55
        xy = c + (E[:, :2] - c) * rho + out * 0.045 * big * np.sin(min(a * 2.2, np.pi)) * rho
        R.append(np.concatenate([xy, (E[:, 2] + (zb - E[:, 2]) * np.sin(a))[:, None]], 1))
    B = np.concatenate([np.stack(R), np.concatenate([np.broadcast_to(out, (RINGS + 1, m, 2)) * np.linspace(1, 0.2, RINGS + 1)[:, None, None],
                                                     np.broadcast_to(-np.linspace(0, 1, RINGS + 1)[:, None, None], (RINGS + 1, m, 1))], 2)], 2)
    # its points: the edge's own on a circle, the back spread evenly over the disc in it (rings of as many points each ran together to one place)
    g = np.random.default_rng(seed)
    round_ = np.linalg.norm(np.diff(E, axis=0, append=E[:1]), axis=1).sum()
    h = 2 * np.pi * GRID * big / round_
    k = int(1 / h) + 2
    ii, jj = np.meshgrid(np.arange(-2 * k, 2 * k), np.arange(-2 * k, 2 * k))
    D = np.stack([(ii + 0.5 * jj) * h, jj * h * 0.866], -1).reshape(-1, 2) + g.uniform(-0.2, 0.2, (ii.size, 2)) * h
    D = D[np.linalg.norm(D, axis=1) < 1 - 0.55 * h]
    far = np.linalg.norm(D, axis=1)
    row = np.clip((1 - far) * RINGS, 0, RINGS - 1e-6)
    turn = (np.arctan2(D[:, 1], D[:, 0]) / (2 * np.pi)) % 1.0
    col = np.interp(turn, np.append(along, 1.0), np.arange(m + 1))
    r0, c0 = row.astype(int), col.astype(int)
    fr, fc = (row - r0)[:, None], (col - c0)[:, None]
    at = lambda r, q: B[r, q % m]
    X = (at(r0, c0) * (1 - fc) + at(r0, c0 + 1) * fc) * (1 - fr) + (at(r0 + 1, c0) * (1 - fc) + at(r0 + 1, c0 + 1) * fc) * fr
    v, push = X[:, :3], X[:, 3:]
    off = cKDTree(E).query(v)[0]
    ease = lambda w: (lambda q: q * q * (3 - 2 * q))(np.clip(off / (w * big), 0, 1))[:, None]
    # joints: flat faces, each with what lies past it taken off
    mid = np.array([c[0], c[1], 0.5 * (zb + E[:, 2].mean())])
    for _ in range(JOINTS):
        n = g.normal(size=3)
        n[2] = -abs(n[2]) - 0.35
        n /= np.linalg.norm(n)
        past = (v - mid) @ n
        v = v - np.maximum(past - past.max() * g.uniform(0.62, 0.92), 0)[:, None] * n * ease(0.22)
    q = (v / big).tolist()
    a = lambda k, s, o: np.array([land.fbm(x * k, y * k, z * k, s, o) for x, y, z in q])
    beds = np.round(np.array([land.noise(x * 0.9, y * 13, z * 0.9, 473 + seed) for x, y, z in q]) * 2.5) / 2.5
    v = v + push * ((0.030 * a(3.2, 471 + seed, 3) + 0.014 * beds + 0.014 * a(15.0, 475 + seed, 3)) * big)[:, None] * ease(0.09)
    ring = np.stack([np.cos(along * 2 * np.pi), np.sin(along * 2 * np.pi)], 1)
    f = Delaunay(np.concatenate([ring, D])).simplices
    v = np.concatenate([E, v])
    o = np.concatenate([ring, D])
    p, q = o[f[:, 1]] - o[f[:, 0]], o[f[:, 2]] - o[f[:, 0]]
    f = np.where((p[:, 0] * q[:, 1] - p[:, 1] * q[:, 0] > 0)[:, None], f, f[:, ::-1])      # (all one way round)
    e = set(map(tuple, np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]).tolist()))
    open_ = [i for i in range(m) if (i, (i + 1) % m) not in e]
    assert len(open_) == 0, 'the back does not close on the edge at %d of its points' % len(open_)
    f = f[:, ::-1]                                                      # the edge runs a to b on the scan, so b to a here
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    vn = np.zeros_like(v)
    for k in range(3):
        np.add.at(vn, f[:, k], fn)
    vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)
    # the scan's own light at its edge, where it was bent: its normals as they are now
    F = F.astype(np.int64)
    s = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    wsum = np.zeros((weld.max() + 1, 3))
    for k in range(3):
        np.add.at(wsum, weld[F[:, k]], s)
    sn = wsum[weld]
    sn /= np.maximum(np.linalg.norm(sn, axis=1, keepdims=True), 1e-9)
    N = N + (sn - N) * near[:, None]
    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    print('   edge %d points, moved %.2f m at the most, %.2f by and large, of a piece %.1f m wide; %d points behind' % (
        m, np.linalg.norm(E - P, axis=1).max(), np.linalg.norm(E - P, axis=1).mean(), big, len(v) - m))
    return (np.concatenate([V, v]), np.concatenate([N, vn]), np.concatenate([UV, np.full((len(v), 2), 2.0)]), np.concatenate([F, f + len(V)]).astype(np.uint32),
            np.concatenate([near, np.ones(len(v))]))


def main():
    S, A = [], {}
    for name, scan, node, tris, st, layer in MODELS:
        if name not in PIECES:
            continue
        V, N, UV, F = gltf(scan, node)
        lo, hi = V.min(0), V.max(0)
        V = (V - (lo + hi) / 2).astype(np.float64)
        near = np.zeros(len(V))
        if name in SKINS:
            V, N, UV, F, near = whole(V, N, UV, F, MODELS.index((name, scan, node, tris, st, layer)))
            tris = int(tris * 1.18)
        # (how near the edge goes with a point through the cutting: the points are only thinned out, never moved)
        key = cKDTree(V)
        V, N, UV, F, L = cut(V.astype(np.float32), N.astype(np.float32), UV.astype(np.float32), F, tris)
        L = tail(dict(V=V, N=N, UV=UV, L=L))
        e = near[key.query(V)[1]]
        c0 = np.zeros((len(V), 4), np.uint8)
        c0[:, 0] = np.round(e * 255)
        m, parts = meshpack.surface(V, N, F, uv=UV, c0=c0, quant=1024)
        m.update(name=name, set=st, layer=layer, lods=[])
        k = len(S)
        for q, a in parts.items():
            A['%d%s' % (k, q)] = a
        for i, (err, f) in enumerate(L):
            m['lods'].append(dict(edge=round(float(err), 4), n=int(f.size)))
            A['%dl%d' % (k, i)] = np.asarray(f, '<u2')[:, [0, 2, 1]].reshape(-1)
        S.append(m)
        print(name, 'verts', len(V), 'tris', len(F), [(round(q, 3), len(f)) for q, f in L], 'box', np.round(m['aabb'][3:], 2), flush=True)
    n = pack.write(os.path.join(land.OUT, 'crags.bin'), dict(format='krator-hero-rocks', surfaces=S), A)
    print('crags.bin', n)


if __name__ == '__main__':
    main()
