"""Scanned rock for the rim: the scans cut down (each with its coarser levels), their maps brought to the wall's stone,
and where every piece lies: slabs breaking out of the turf at the lip, faces let into the wall, outcrops by the path,
boulders, stones, the standing stones on the head (three, never an even number).

    HERO_SCANS=<folder of Poly Haven downloads> python bake_rocks.py [maps|scans|place]     # reads wall_raw.npz, writes rocks.bin
"""
import ctypes
import json
import os
import sys
import time

import meshoptimizer as mo
import numpy as np
from meshoptimizer._loader import lib as _lib
from PIL import Image
from scipy import ndimage
from scipy.spatial import cKDTree

import land
import meshpack
import pack
from bake_tex import LUM, TEX, lin, regrade
from bake_wall import faces, normals

PH = os.environ.get('HERO_SCANS', '')
STONE = ('45413b', '948c80', 'd2cabd')
# name: scan, node, triangles, texture set and layer, (what it is for)
MODELS = [
    ('cliff', 'namaqualand_cliff_02', 0, 24000, 'a', 0),
    ('face1', 'rock_face_01', 0, 15000, 'a', 1),
    ('face2', 'rock_face_02', 0, 11000, 'a', 2),
    ('long', 'namaqualand_boulder_05', 0, 6000, 'b', 0),
    ('tall', 'namaqualand_boulder_06', 0, 6500, 'b', 1),
    ('block', 'namaqualand_boulder_03', 0, 6000, 'b', 2),
] + [('stone%d' % k, 'rock_moss_set_02', k, 1500, 'b', 3) for k in range(7)]
SETS = dict(a=(2048, ['namaqualand_cliff_02', 'rock_face_01', 'rock_face_02']),
            b=(1024, ['namaqualand_boulder_05', 'namaqualand_boulder_06', 'namaqualand_boulder_03', 'rock_moss_set_02']))


def gltf(scan, node):
    d = os.path.join(PH, scan)
    g = json.load(open(os.path.join(d, scan + '.gltf'), encoding='utf-8'))
    raw = open(os.path.join(d, g['buffers'][0]['uri']), 'rb').read()

    def acc(i):
        a = g['accessors'][i]
        v = g['bufferViews'][a['bufferView']]
        t = {5126: '<f4', 5125: '<u4', 5123: '<u2'}[a['componentType']]
        n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3}[a['type']]
        o = v.get('byteOffset', 0) + a.get('byteOffset', 0)
        return np.frombuffer(raw, t, a['count'] * n, o).reshape(-1, n)
    p = g['meshes'][g['nodes'][node]['mesh']]['primitives'][0]
    A = p['attributes']
    s = np.array(g['nodes'][node].get('scale') or [1, 1, 1], float)
    return acc(A['POSITION']) * s, acc(A['NORMAL']).copy(), acc(A['TEXCOORD_0']).copy(), acc(p['indices']).reshape(-1, 3).astype(np.uint32)


_P, _Z, _F = ctypes.c_void_p, ctypes.c_size_t, ctypes.c_float
_simp = _lib.meshopt_simplifyWithAttributes          # the package's own wrapper passes its sizes and floats untyped
_simp.argtypes = [_P, _P, _Z, _P, _Z, _Z, _P, _Z, _P, _Z, _P, _Z, _F, ctypes.c_uint, _P]
_simp.restype = _Z
_scale = _lib.meshopt_simplifyScale
_scale.argtypes, _scale.restype = [_P, _Z, _Z], _F


def simplify(V, A, w, F, tris, err=0.5, lock=False):
    """fewer triangles over the same vertices; returns them and the error in the mesh's own units"""
    V, A, w = np.ascontiguousarray(V, np.float32), np.ascontiguousarray(A, np.float32), np.asarray(w, np.float32)
    F = np.ascontiguousarray(F, np.uint32)
    out, e = np.zeros(F.size, np.uint32), np.zeros(1, np.float32)
    p = lambda a: a.ctypes.data
    n = _simp(p(out), p(F), F.size, p(V), len(V), 12, p(A), A.shape[1] * 4, p(w), A.shape[1], None, int(tris) * 3, err, 1 if lock else 0, p(e))
    return out[:n].reshape(-1, 3), float(e[0]) * _scale(p(V), len(V), 12)


def cached(F, n):
    o = np.zeros(F.size, np.uint32)
    mo.optimize_vertex_cache(o, F.reshape(-1).astype(np.uint32), vertex_count=n)
    return o.reshape(-1, 3)


def cut(V, N, UV, F, tris, levels=(0.32, 0.10, 0.03)):
    """(V, N, UV, F, [(error, F)...])"""
    A = np.concatenate([N, UV * 2], 1)
    w = [0.25, 0.25, 0.25, 0.5, 0.5]
    F0, _ = simplify(V, A, w, F, tris)
    use, inv = np.unique(F0.reshape(-1), return_inverse=True)
    V, N, UV, F0 = V[use], N[use], UV[use], inv.reshape(-1, 3)
    A = np.concatenate([N, UV * 0.5], 1)
    L = []
    for k in levels:
        f, e = simplify(V, A, [0.1, 0.1, 0.1, 0.05, 0.05], F0, max(60, len(F0) * k), 0.05)
        L.append((e, cached(f, len(V))))
    return V, N, UV, cached(F0, len(V)), L


def tail(m, least=36):
    """the levels of a model with coarser ones after them, each a third of the last, down to a few dozen triangles: by edges or
    rebuilt from its cells, whichever strays less (a picture torn at the seams does not show on a stone a few pixels wide)"""
    V, A = np.ascontiguousarray(m['V'], np.float32), np.concatenate([m['N'], m['UV'] * 0.5], 1)
    L = [q for q in m['L'][:2]]
    while len(L) < 6 and len(L[-1][1]) > least * 1.7:
        last = L[-1][1]
        want = max(least, int(len(last) * 0.34))
        f, e = simplify(V, A, [0.02] * 5, last, want, 1.0)
        o, r = np.zeros(last.size, np.uint32), np.zeros(1, np.float32)
        n = mo.simplify_sloppy(o, np.ascontiguousarray(last.reshape(-1), np.uint32), V, target_index_count=want * 3, target_error=1.0, result_error=r)
        q = float(r[0]) * _scale(V.ctypes.data, len(V), 12)
        if n >= 24 and (len(f) > want * 1.3 or q < e):
            f, e = o[:n].reshape(-1, 3), q
        if len(f) < 8 or len(f) > len(last) * 0.72:
            break
        L.append((max(e, L[-1][0] * 1.3), cached(f, len(V))))
    return L


def scan_maps():
    from bake_tex import srgb
    tot = 0
    for k, (size, names) in SETS.items():
        for i, s in enumerate(names):
            t = os.path.join(PH, s, 'textures')
            f = lambda q: os.path.join(t, [x for x in os.listdir(t) if q in x][0])
            im = lambda p, m: np.asarray(Image.open(p).convert(m).resize((size, size), Image.LANCZOS)) / 255.0
            c, n = im(f('_diff_'), 'RGB'), im(f('_nor_gl_'), 'RGB')
            if any('_arm_' in q for q in os.listdir(t)):
                a = im(f('_arm_'), 'RGB')
                r, ao = a[..., 1], a[..., 0]
            else:
                r = im(f('_rough_'), 'L')
                y = c @ LUM
                ao = np.clip(1 - 1.4 * np.maximum(0, ndimage.gaussian_filter(y, size / 120) - y), 0, 1)
            y = lin(c) @ LUM
            m = np.clip((np.log(np.maximum(y, 1e-3)) - ndimage.gaussian_filter(np.log(np.maximum(y, 1e-3)), size / 40)) * 0.5 + 0.5, 0, 1)
            o = regrade(c, STONE, 0.24, 0.92)
            for q, z, ql in ((np.dstack([o, m]), 'c', 78), (np.dstack([n[..., 0], n[..., 1], np.clip(r, 0.4, 1), ao]), 'n', 84)):
                p = os.path.join(TEX, 'scan_%s%d_%s.webp' % (k, i, z))
                Image.fromarray(np.round(np.clip(q, 0, 1) * 255).astype(np.uint8), 'RGBA').save(p, quality=ql, method=6, exact=True, alpha_quality=60)
                tot += os.path.getsize(p)
    print('scan maps', tot)


def close(V, N, UV, F, rings=(0.03, 0.08, 0.15, 0.24, 0.34, 0.46, 0.60, 0.78, 1.0)):
    """a cliff scanned from in front is a skin: this gives it sides, from its open edge back to a plane behind it, so it can
    lie on the ground as a rock. No scan shows them: they are marked (UV.x 2 and more) and rock_scan.gdshader lays the
    wall's own stone on them"""
    size = np.ptp(V, 0)
    _, one, weld = np.unique(np.round(V / size.max() * 1e5).astype(np.int64), axis=0, return_index=True, return_inverse=True)
    weld = weld.reshape(-1)
    H = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]])
    h = weld[H]
    ok = h[:, 0] != h[:, 1]
    H, h = H[ok], h[ok]
    k = len(one)
    have = set((h[:, 0].astype(np.int64) * k + h[:, 1]).tolist())
    rim = np.array([i for i, (a, b) in enumerate(h) if int(b) * k + int(a) not in have])
    nxt, val = {}, {}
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
    zb = V[:, 2].min() - 0.32 * size[2]
    oV, oN, oU, oF, base = [V], [N], [UV], [F], len(V)
    for L in loops:
        P = V[L]
        if len(L) < 12 or np.linalg.norm(np.diff(P, axis=0, append=P[:1]), axis=1).sum() < size.max() * 0.4:
            continue
        m = len(L)
        t = np.roll(P, -1, 0) - np.roll(P, 1, 0)
        t = ndimage.gaussian_filter1d(t, 3, axis=0, mode='wrap')
        t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9)
        out = np.stack([t[:, 1], -t[:, 0], np.zeros(m)], 1)
        out = ndimage.gaussian_filter1d(out, 6, axis=0, mode='wrap')
        out /= np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 0.3)
        R = [P]
        big = size.max()
        for r in rings:
            q = P + np.stack([np.zeros(m), np.zeros(m), (zb - P[:, 2]) * r], 1)
            d = (P[:, 2] - q[:, 2])[:, None]
            a = np.array([(land.fbm(x * 7 / big, y * 7 / big, z * 9 / big, 471, 4), land.noise(x * 1.3 / big, y * 1.3 / big, z * 15 / big, 473)) for x, y, z in q])
            q = q + out * (0.07 * d + (a[:, :1] * 0.17 + np.round(a[:, 1:] * 3) / 3 * 0.070) * big * min(1.0, r * 7))
            R.append(q)
        n = len(R)
        v = np.concatenate(R)
        i = np.arange(m)
        j = (i + 1) % m
        f = np.concatenate([np.concatenate([np.stack([g * m + j, g * m + i, g * m + m + i], 1), np.stack([g * m + j, g * m + m + i, g * m + m + j], 1)]) for g in range(n - 1)])
        fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
        vn = np.zeros_like(v)
        for c in range(3):
            np.add.at(vn, f[:, c], fn)
        vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)
        oV.append(v)
        oN.append(vn)
        oU.append(np.full((len(v), 2), 2.0))
        oF.append(f + base)
        base += len(v)
    return np.concatenate(oV), np.concatenate(oN), np.concatenate(oU), np.concatenate(oF).astype(np.uint32)


SKINS = ('cliff', 'face1', 'face2')          # scanned from in front only


def models():
    M = {}
    for name, scan, node, tris, st, layer in MODELS:
        V, N, UV, F = gltf(scan, node)
        lo, hi = V.min(0), V.max(0)
        V = V - [(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2]
        if name in SKINS:
            V, N, UV, F = close(V, N, UV, F)
            tris = int(tris * 1.18)
        V, N, UV, F, L = cut(V, N, UV, F, tris)
        M[name] = dict(V=V.astype(np.float32), N=N.astype(np.float32), UV=UV.astype(np.float32), F=F, L=L, size=hi - lo, set=st, layer=layer)
        print(name, 'verts', len(V), 'tris', len(F), [(round(e, 3), len(f)) for e, f in L], 'size', np.round(hi - lo, 2), flush=True)
    return M


# the loose stones (rock_pebble.gdshader lays them): five of the scanned ones, their widest half made 1, at three sizes
PEBBLES = ('stone0', 'stone1', 'stone3', 'stone4', 'stone6')
PEB_TRIS = (150, 44, 16, 10)


def pebbles(M):
    out = []
    for name in PEBBLES:
        m = M[name]
        c = np.sort(m['size'])
        ax = np.argsort(m['size'])                                   # its thinnest way stands up: a loose stone lies flat
        P = np.zeros((3, 3))
        P[0, ax[2]] = P[1, ax[0]] = P[2, ax[1]] = 1
        if np.linalg.det(P) < 0:
            P[2] *= -1
        V, N = m['V'] @ P.T * (2 / c[2]), m['N'] @ P.T
        A = np.concatenate([N, m['UV'] * 0.5], 1)
        F = m['F']
        for t in PEB_TRIS:
            f, e = simplify(V, A, [0.05, 0.05, 0.05, 0.02, 0.02], F, t, 2.0)
            use, inv = np.unique(f.reshape(-1), return_inverse=True)
            f = inv.reshape(-1, 3)
            v = V[use]
            fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
            n = np.zeros_like(v)
            for q in range(3):
                np.add.at(n, f[:, q], fn)
            n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
            out.append((v, n if t < 100 else N[use], m['UV'][use], cached(f, len(use))))
    print('pebbles', [len(q[3]) for q in out], flush=True)
    return out


# ---------------------------------------------------------------------------------------------------------------- placing
def rot(axis, a):
    axis = np.asarray(axis, float) / np.linalg.norm(axis)
    c, s = np.cos(a), np.sin(a)
    x, y, z = axis
    return np.array([[c + x * x * (1 - c), x * y * (1 - c) - z * s, x * z * (1 - c) + y * s], [y * x * (1 - c) + z * s, c + y * y * (1 - c), y * z * (1 - c) - x * s],
                     [z * x * (1 - c) - y * s, z * y * (1 - c) + x * s, c + z * z * (1 - c)]])


def facing(n, up=(0, 1, 0), roll=0.0):
    """a frame whose z looks along n, y as near up as it can"""
    z = np.asarray(n, float) / np.linalg.norm(n)
    x = np.cross(up, z)
    x /= np.linalg.norm(x)
    y = np.cross(z, x)
    R = np.stack([x, y, z], 1)
    return R @ rot((0, 0, 1), roll)


class Place:
    def __init__(self, M):
        self.M, self.at = M, []
        self.p = land.path()

    def clear(self, x, z, r):
        return np.hypot(self.p[:, 0] - x, self.p[:, 1] - z).min() > r

    def put(self, name, pos, R, s, moss=0.3, foot=None):
        """foot: metres of it above the ground that take soil and shade (a fifth of its height if not said)"""
        s = np.asarray(s, float) * np.ones(3)
        R = R * s[None, :]
        if foot is None:
            foot = np.clip(0.20 * (np.abs(R[1]) * self.M[name]['size']).sum(), 0.015, 0.30)
        self.at.append((name, np.asarray(pos, float), R, float(moss), float(foot)))


def scatter(M):
    rng = np.random.default_rng([land.SEED, 7])
    P = Place(M)
    z, sm, lip = land.rim()
    li = lambda q: np.interp(q, z, lip)
    gx, gz, G = land.window('core')

    def hs(x, q):                                                   # the drawn ground
        u, v = (x - gx[0]) / 0.25, (q - gz[0]) / 0.25
        i, j = int(np.clip(u, 0, len(gx) - 2)), int(np.clip(v, 0, len(gz) - 2))
        f, g = np.clip(u - i, 0, 1), np.clip(v - j, 0, 1)
        H = G['H']
        return float((H[j, i] * (1 - f) + H[j, i + 1] * f) * (1 - g) + (H[j + 1, i] * (1 - f) + H[j + 1, i + 1] * f) * g)
    w = np.load(os.path.join(land.CACHE, 'wall_raw.npz'))
    lipV, lipz, lipp = w['lip_V'], w['lip_z'], w['lip_p']
    lipN = normals(ndimage.gaussian_filter(lipV, (3, 3, 0)))
    ws = land.wall_tables()

    def on_wall(zq, pq):
        i, j = int(np.argmin(abs(lipz - zq))), int(np.argmin(abs(lipp - pq)))
        return lipV[i, j], lipN[i, j]
    dim = lambda k, d: d / M[k]['size'].max()                      # the scale at which a model is d metres long
    hgt = lambda k, s: M[k]['size'][1] * s
    turn = lambda tilt: rot((0, 1, 0), rng.uniform(0, 6.283)) @ rot((1, 0, 0), rng.normal(0, tilt)) @ rot((0, 0, 1), rng.normal(0, tilt))
    # 1. the lip: foliated faces standing out of the shelf's edge, blocks lying on it
    bones, fill = [], {}
    at_ = lambda a, x, q: float(a[int(np.clip((q - gz[0]) / 0.25, 0, len(gz) - 1)), int(np.clip((x - gx[0]) / 0.25, 0, len(gx) - 1))])
    edge = lambda x, q: at_(G['e'], x, q)
    near_ = lambda x, q: [t for a in (-1, 0, 1) for b in (-1, 0, 1) for t in fill.get((int(x // 3) + a, int(q // 3) + b), ())]
    sh = lambda q: float(np.interp(q, ws['z0'] + ws['dz'] * np.arange(len(ws['ws'])), ws['ws']))
    for zq in np.arange(170, -486, -3.1):
        zq = zq + rng.uniform(-1.4, 1.4)
        w_ = sh(zq)
        if rng.random() < 0.80:
            v, n = on_wall(zq, w_ + rng.uniform(0.7, 2.2))
            k = 'face1' if rng.random() < 0.5 else 'face2'
            s = dim(k, rng.uniform(3.6, 7.0) if k == 'face1' else rng.uniform(2.4, 4.6))
            # its top stays under the shelf: a scan has no back, and the path looks at it from behind
            R = facing(np.array([-1.0, 0.0, rng.normal(0, 0.35)]), roll=rng.normal(0, 0.08)) @ rot((1, 0, 0), rng.uniform(-0.30, 0.0))
            P.put(k, (v[0] + 0.35 * M[k]['size'][2] * s, v[1] - 0.52 * hgt(k, s) - 0.10, v[2]), R, s, 0.45)
        for _ in range(rng.integers(0, 3)):
            v, n = on_wall(zq + rng.uniform(-1.5, 1.5), rng.uniform(-0.6, max(w_, 1.0)))
            k = rng.choice(['long', 'block', 'tall', 'long'])
            d = 0.7 + 2.6 * rng.random() ** 2
            s = dim(k, d)
            if edge(v[0], v[2]) > 0.3 * d and P.clear(v[0], v[2], 1.3 + d * 0.5):
                P.put(k, (v[0], hs(v[0], v[2]) + hgt(k, s) * rng.uniform(-0.12, 0.20), v[2]), turn(0.14), s, 0.5)
    # 1b. the shelf is paved with the same faces lying on their backs, their grain along the strike; a few come up through
    # the turf behind it
    def lay(x, q, k, d, up, moss, foot):
        s = dim(k, d)
        g = np.array([hs(x - 1, q) - hs(x + 1, q), 2.6, hs(x, q - 1) - hs(x, q + 1)])
        g /= np.linalg.norm(g)
        T = np.cross([0, 0, 1.0], g)
        T /= np.linalg.norm(T)
        base = np.stack([T, g, np.cross(T, g)], 1)
        R = base @ rot((0, 1, 0), rng.normal(0.18, 0.32) + np.pi * rng.integers(2)) @ rot((1, 0, 0), -np.pi / 2 + rng.normal(0, 0.05))
        P.put(k, np.array([x, hs(x, q), q]) + g * M[k]['size'][2] * s * up, R, s, moss, foot)
    for zq in np.arange(172, -488, -2.0):
        w_ = sh(zq)
        n_ = max(1, int(round((w_ + 1.6) / 2.1)))
        for i in range(n_):
            v, _ = on_wall(zq + rng.uniform(-0.9, 0.9), (i + rng.uniform(0.1, 0.9)) / n_ * (w_ + 1.0) - 0.5)
            k = rng.choice(['face1', 'face2'])
            d = rng.uniform(2.6, 5.0) if k == 'face1' else rng.uniform(2.2, 4.0)
            d = min(d, (edge(v[0], v[2]) - 0.25) / 0.42)             # none hangs out past the edge
            if d > 0.8 and P.clear(v[0], v[2], 0.7 + 0.30 * d):
                lay(v[0], v[2], k, d, rng.uniform(-0.10, 0.10), 0.35, 0.10)
    # smaller ones fill in toward the path
    for m in range(5200):
        q = rng.uniform(-496, 176)
        x = li(q) + rng.normal(0.5, 2.4)
        d = 0.5 + 1.3 * rng.random() ** 1.6
        if at_(G['slab'], x, q) < 0.55 or edge(x, q) < 0.42 * d + 0.25 or not P.clear(x, q, 0.62 + 0.34 * d) or any((x - t[0]) ** 2 + (q - t[1]) ** 2 < (0.40 * d + 0.30 * t[2]) ** 2 for t in near_(x, q)):
            continue
        fill.setdefault((int(x // 3), int(q // 3)), []).append((x, q, d))
        k = rng.choice(['face1', 'face2', 'long', 'block'])
        if k in ('face1', 'face2'):
            lay(x, q, k, d * 1.15, rng.uniform(-0.12, 0.10), 0.4, 0.06)
        else:
            s = dim(k, d * 0.8)
            P.put(k, (x, hs(x, q) + hgt(k, s) * rng.uniform(-0.22, 0.10), q), turn(0.16), s, 0.45, 0.06)
    for m in range(5000):
        q = rng.uniform(-500, 176)
        x = li(q) + rng.exponential(16.0) + 0.5
        i, j = int(np.clip((x - gx[0]) / 0.25, 0, len(gx) - 1)), int(np.clip((q - gz[0]) / 0.25, 0, len(gz) - 1))
        if G['slab'][j, i] < 0.75 or not P.clear(x, q, 1.5) or any((x - t[0]) ** 2 + (q - t[1]) ** 2 < 3.0 for t in bones):
            continue
        bones.append((x, q))
        k = rng.choice(['face1', 'face2'])
        d = min(rng.uniform(1.8, 4.2), (edge(x, q) - 0.25) / 0.42)
        if d > 0.8:
            lay(x, q, k, d, rng.uniform(-0.26, -0.06), 0.5, 0.12)
    # 2. faces let into the upper wall where the path can see it
    for m in range(460):
        zq, pq = rng.uniform(-486, 150), 6 + 74 * rng.random() ** 1.3
        src = ('lip_V', 'lip_z', 'lip_p') if pq < 33 else ('lip_w_V', 'lip_w_z', 'lip_w_p')
        V, zz, pp = w[src[0]], w[src[1]], w[src[2]]
        r = 5 if pq < 33 else 2
        i, j = int(np.clip(np.argmin(abs(zz - zq)), r, len(zz) - r - 1)), int(np.clip(np.argmin(abs(pp - pq)), r, len(pp) - r - 1))
        n = np.cross(V[i + r, j] - V[i - r, j], V[i, j + r] - V[i, j - r])
        n /= max(np.linalg.norm(n), 1e-9)
        if abs(n[1]) > 0.75:
            continue
        k = rng.choice(['face1', 'face2', 'cliff'], p=[0.45, 0.30, 0.25])
        s = dim(k, {'face1': rng.uniform(5.0, 10.0), 'face2': rng.uniform(4.0, 7.0), 'cliff': rng.uniform(12.0, 22.0)}[k])
        P.put(k, V[i, j] - n * M[k]['size'][2] * s * rng.uniform(0.22, 0.40), facing(n * [1, 0.35, 1], roll=rng.normal(0, 0.10)), s, 0.25)
    # 3. outcrops beside the path: ribs of the same rock coming up through the turf, their backs to one another
    for (x, q, yaw, s, sink) in TORS:
        R = rot((0, 1, 0), np.radians(yaw)) @ rot((1, 0, 0), np.radians(rng.uniform(-16, -6)))
        h = hs(x, q)
        H = hgt('cliff', s)
        P.put('cliff', (x, h + H * (0.5 - sink), q), R, s, 0.6)
        back = R @ np.array([0, 0, -1.0])
        P.put('cliff', (x + back[0] * 4.6 * s, h + H * (0.42 - sink), q + back[2] * 4.6 * s), rot((0, 1, 0), np.pi + rng.uniform(-0.3, 0.3)) @ R, s * 0.95, 0.6)
        for c in range(16):
            a, d = rng.uniform(0, 6.283), rng.uniform(0.35, 1.0)
            u = R @ np.array([np.cos(a) * 11.5 * d * s, 0, np.sin(a) * 6.5 * d * s])
            k = rng.choice(['long', 'block', 'tall', 'face2'])
            D = 0.8 + 3.0 * s * rng.random() ** 1.5
            sc = dim(k, D)
            X, Z = x + u[0], q + u[2]
            if P.clear(X, Z, 1.3 + D * 0.5):
                P.put(k, (X, hs(X, Z) + hgt(k, sc) * rng.uniform(0.02, 0.24), Z), turn(0.2), sc, 0.6)
    # 4. boulders on the turf, more of them near the lip
    for m in range(190):
        q = rng.uniform(-500, 180)
        x = li(q) + rng.exponential(24.0) + 1.0
        k = rng.choice(['long', 'block', 'tall', 'stone0', 'stone3'], p=[0.3, 0.25, 0.15, 0.15, 0.15])
        D = 0.5 + 2.7 * rng.random() ** 2.6
        s = dim(k, D)
        if x - li(q) > 150 or not P.clear(x, q, 1.3 + D * 0.55):
            continue
        P.put(k, (x, hs(x, q) + hgt(k, s) * rng.uniform(-0.05, 0.22), q), turn(0.22), s, 0.55)
    # 5. stones: along the path's edges, round every bigger rock, thick by the lip
    big = [(p_, np.linalg.norm(R_[:, 0]) * M[n_]['size'][0]) for n_, p_, R_, _, _ in P.at if p_[1] > 15]
    for m in range(5600):
        t = rng.random()
        if t < 0.36:
            i = rng.integers(2, len(P.p) - 2)
            a = P.p[i + 1] - P.p[i - 1]
            a /= np.linalg.norm(a)
            off = (0.62 + rng.exponential(0.75)) * rng.choice([-1, 1])
            x, q = P.p[i][0] - a[1] * off, P.p[i][1] + a[0] * off
            D = 0.10 + 0.24 * rng.random() ** 3
        elif t < 0.72:
            p_, wd = big[rng.integers(len(big))]
            a, d = rng.uniform(0, 6.283), wd * 0.45 + rng.exponential(0.8)
            x, q = p_[0] + np.cos(a) * d, p_[2] + np.sin(a) * d
            D = 0.14 + 0.75 * rng.random() ** 3
        else:
            q = rng.uniform(-496, 176)
            x = li(q) + rng.exponential(5.5) - 0.2
            D = 0.12 + 0.6 * rng.random() ** 3
        e = x - li(q)
        if e < -0.2 or e > 170 or not P.clear(x, q, 0.55 + 0.5 * D):
            continue
        # a patch of ground holds three of the seven shapes
        c = int(np.floor(x / CELL)) * 31 + int(np.floor(q / CELL)) * 17
        k = 'stone%d' % ((c * 5 + rng.integers(3) * 2) % 7)
        s = dim(k, D)
        P.put(k, (x, hs(x, q) + hgt(k, s) * rng.uniform(0.02, 0.26), q), turn(0.3), s, 0.4)
    # 6. what has fallen lies on the benches
    for src, N_, lo, hi in (('lip_w', 420, 1.0, 6.0), ('lip_f', 320, 2.0, 11.0), ('head', 320, 1.6, 8.0)):
        V = w[src + '_V']
        n = normals(V)
        ok = np.argwhere((n[..., 1] > 0.62) & (n[..., 1] < 0.97) & (V[..., 1] < 20))
        if len(ok) == 0:
            continue
        for i, j in ok[rng.integers(0, len(ok), N_)]:
            k = rng.choice(['long', 'block', 'tall', 'face2'])
            s = dim(k, lo + (hi - lo) * rng.random() ** 2.5)
            P.put(k, V[i, j] + [0, hgt(k, s) * 0.12, 0], turn(0.4), s, 0.2)
    # 7. the standing stones on the head: three, leaning a little apart, looking into the evening
    for (dx, dz, h, yaw, lean) in STANDING[1]:
        x, q = STANDING[0][0] + dx, STANDING[0][1] + dz
        z_ = h * 1.22 / M['tall']['size'][2]                        # a fifth of it is in the ground
        R = rot((0, 0, 1), np.radians(lean)) @ rot((0, 1, 0), np.radians(yaw)) @ rot((1, 0, 0), -np.pi / 2)
        P.put('tall', (x, hs(x, q) + h * 0.5 - h * 0.11, q), R, (h * 0.27 / M['tall']['size'][0] * 1.15, h * 0.16 / M['tall']['size'][1] * 1.15, z_), 0.35)
    # 8. outcrops over the plateau past the path's own ground: a rib along the strike and what has broken off it
    ox, oz, O = land.window('outer')
    oh = lambda a, x, q: float(a[int(np.clip(round(q - oz[0]), 0, len(oz) - 1)), int(np.clip(round(x - ox[0]), 0, len(ox) - 1))])
    done = []
    for m in range(9000):
        if len(done) >= 84:
            break
        x, q = rng.uniform(ox[0] + 20, ox[-1] - 20), rng.uniform(oz[0] + 20, oz[-1] - 20)
        if oh(O['e'], x, q) < 12 or oh(O['H'], x, q) < 16 or P.clear(x, q, FAR) is False or any((x - a) ** 2 + (q - b) ** 2 < 34 ** 2 for a, b in done):
            continue
        if land.fbm(x / 160.0, 0.2, q / 160.0, 975, 3) < 0.05:
            continue
        done.append((x, q))
        s = rng.uniform(0.22, 0.75) * (1 + 0.5 * rng.random() ** 3)
        yaw = 95 + rng.normal(0, 26)
        for c in range(2 if s > 0.45 else 1):
            R = rot((0, 1, 0), np.radians(yaw + 180 * c + rng.normal(0, 9))) @ rot((1, 0, 0), np.radians(rng.uniform(-18, -4)))
            b = R @ np.array([0, 0, -1.0]) * 2.6 * s
            X, Z = x - b[0], q - b[2]
            P.put('cliff', (X, oh(O['H'], X, Z) + hgt('cliff', s) * rng.uniform(0.02, 0.16), Z), R, s * np.array([rng.uniform(0.7, 1.1), rng.uniform(0.8, 1.2), 1.0]), 0.6)
        for c in range(rng.integers(3, 9)):
            a, d = rng.uniform(0, 6.283), rng.uniform(4, 13) * (0.5 + s)
            k = rng.choice(['long', 'block', 'tall', 'stone3'])
            D = 0.9 + 4.2 * s * rng.random() ** 1.7
            X, Z = x + np.cos(a) * d, q + np.sin(a) * d
            if oh(O['e'], X, Z) > 6:
                P.put(k, (X, oh(O['H'], X, Z) + hgt(k, dim(k, D)) * rng.uniform(-0.05, 0.20), Z), turn(0.2), dim(k, D), 0.6)
    # along the lip, crags stand in groups; between them the rock lies low and the eye goes out over the edge
    n_ = 0
    for i, (name, pos, R, moss, foot) in enumerate(P.at):
        if name not in ('face1', 'face2', 'long', 'block', 'tall') or pos[1] < 12 or not -5.0 < pos[0] - li(pos[2]) < 4.5:
            continue
        V = M[name]['V'][np.unique(M[name]['L'][min(1, len(M[name]['L']) - 1)][1])] @ R.T + pos
        up = max(v[1] - hs(max(v[0], li(v[2]) + 0.6), v[2]) for v in V)
        low = crag(pos[2])
        if up > low:
            P.at[i] = (name, pos - [0, min(up - low, 2.4), 0], R, moss, foot)
            n_ += 1
    print('laid low along the lip', n_)
    # last, nothing that reaches over the shin leans into the tread
    p = land.path()
    fine = np.stack([np.interp(np.arange(0, len(p) - 1, 0.125), np.arange(len(p)), p[:, i]) for i in (0, 1)], -1)
    t, keep = cKDTree(fine), []
    for q in P.at:
        name, pos, R = q[:3]
        if pos[1] > 12 and not P.clear(pos[0], pos[2], 6.0):
            V = M[name]['V'][np.unique(M[name]['L'][0][1])] @ R.T + pos
            V = V[t.query(V[:, [0, 2]])[0] < 0.60]
            if any(v[1] - hs(v[0], v[2]) > 0.28 for v in V):
                continue
        keep.append(q)
    print('dropped from the tread', len(P.at) - len(keep))
    return keep


# how high the lip's rocks may stand (m) by z: groups of crags, and the open edge between them; by hand round the hero's mark
CRAGS = [(-17.0, 2.0, 1.0), (4.0, 13.0, 0.0), (15.0, 21.0, 0.8), (23.5, 42.0, 0.0)]


def crag(z):
    k = float(np.clip((land.fbm(z / 24.0, 0.37, 0.71, 977, 3) - 0.02) / 0.10, 0, 1))
    for a, b, v in CRAGS:
        w = float(np.clip(1.0 - max(a - z, z - b, 0) / 2.0, 0, 1))
        k = k * (1 - w) + v * w
    k = k * k * (3 - 2 * k)
    return 0.16 + 0.34 * (0.5 + 0.5 * land.noise(z / 2.3, 0.1, 0.9, 978)) + 2.6 * k


CELL = 64.0            # the drawn groups' squares
FAR = 90.0             # metres from the path past which they are four times as wide
# x, z, yaw, size, how deep (share of its height)
TORS = [(17.5, 20, 62, 0.62, 0.34), (62.0, -58, 108, 0.80, 0.36), (69.0, -150, 160, 0.55, 0.30), (8.0, -236, 128, 0.72, 0.36),
        (-62.0, -300, 118, 0.60, 0.32), (-96.0, -366, 30, 0.85, 0.40), (-60.0, -428, 78, 0.70, 0.36), (32.0, 96, 84, 0.70, 0.36), (120.0, -190, 40, 1.0, 0.36)]
STANDING = ((-119.0, -338.0), [(0.0, 0.0, 4.3, 20, 3.0), (3.1, -1.9, 3.3, 75, -4.0), (-1.4, -4.2, 2.6, -30, 2.0)])


def top_mesh(M, at):
    """everything placed on top of the ground as one mesh, for the maps' raster and the tracer (each piece's second level)"""
    V, F, b = [], [], 0
    for name, pos, R, moss, _ in at:
        if pos[1] < 12:
            continue
        m = M[name]
        s = np.linalg.norm(R[:, 0]) * m['size'][0]
        f = m['L'][1][1] if s < 0.7 else m['L'][0][1]
        use, inv = np.unique(f, return_inverse=True)
        V.append((m['V'][use] @ R.T + pos).astype(np.float32))
        F.append(inv.reshape(-1, 3) + b)
        b += len(use)
    return np.concatenate(V), np.concatenate(F).astype(np.int32)


if __name__ == '__main__':
    t = time.time()
    os.makedirs(TEX, exist_ok=True)
    what = sys.argv[1:] or ['maps', 'scans', 'place']
    c = os.path.join(land.CACHE, 'rock_models.npy')
    if 'maps' in what:
        scan_maps()
    if 'scans' in what or not os.path.exists(c):
        np.save(c, models(), allow_pickle=True)
    M = np.load(c, allow_pickle=True).item()
    for k in M:
        M[k]['L'] = tail(M[k])
        print(k, len(M[k]['F']), [(round(e, 3), len(f)) for e, f in M[k]['L']])
    at = scatter(M)
    V, F = top_mesh(M, at)
    np.savez(os.path.join(land.CACHE, 'rocks_top.npz'), V=V, F=F)
    arr, meta, groups = {}, [], []
    names = [m[0] for m in MODELS]
    for i, nme in enumerate(names):
        m = M[nme]
        q, bufs = meshpack.surface(m['V'], m['N'], m['F'], uv=m['UV'], quant=1024)
        q.update(name=nme, set=m['set'], layer=m['layer'], lods=[])
        for k, v in bufs.items():
            arr['%d%s' % (i, k)] = v
        for j, (e, f) in enumerate(m['L']):
            q['lods'].append(dict(edge=round(e, 5), n=int(f.size)))
            arr['%dl%d' % (i, j)] = f[:, [0, 2, 1]].astype('<u2').reshape(-1)
        meta.append(q)
    for j, (v, n, uv, f) in enumerate(pebbles(M)):
        q, bufs = meshpack.surface(v, n, f, uv=uv, quant=4096)
        q.update(name='pebble%d.%d' % (j // len(PEB_TRIS), j % len(PEB_TRIS)))
        for k, b in bufs.items():
            arr['%d%s' % (len(meta), k)] = b
        meta.append(q)
    # one drawn group a model and cell of the ground, so far ones draw their coarse level
    cells, way = {}, Place(M)
    for name, pos, R, moss, foot in at:
        c = CELL if pos[1] < 12 or not way.clear(pos[0], pos[2], FAR) else CELL * 4
        cells.setdefault((names.index(name), int(np.floor(pos[0] / c)), int(np.floor(pos[2] / c)), pos[1] < 12, c), []).append((pos, R, moss, foot))
    buf, off = [], 0
    for (i, cx, cz, low, c), L in sorted(cells.items()):
        ctr = np.array([(cx + .5) * c, np.mean([p[0][1] for p in L]), (cz + .5) * c])
        for p, R, moss, foot in L:
            h = land.rnd(int(p[0] * 97), int(p[2] * 89), 5)
            d = p - ctr
            buf += [R[0, 0], R[0, 1], R[0, 2], d[0], R[1, 0], R[1, 1], R[1, 2], d[1], R[2, 0], R[2, 1], R[2, 2], d[2], h, moss, float(low), foot]
        groups.append([i, off, len(L)] + [round(float(q), 2) for q in ctr])
        off += len(L)
    arr['at'] = np.array(buf, '<f4')
    n = pack.write(os.path.join(land.OUT, 'rocks.bin'), dict(format='krator-hero-rocks', surfaces=meta, groups=groups), arr)
    print('placed', len(at), 'in', len(groups), 'groups; rocks.bin', n, 'top mesh', len(F), 'tris', round(time.time() - t, 1), 's')
