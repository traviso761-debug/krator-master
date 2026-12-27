"""Mesh the wall: patches of land.wall() on grids that coarsen with distance from the path, each vertex carrying its sky
visibility, its ledge soil, its cracks, and how high the horizon stands to the south-west, west and north-west (so the sun
sets behind the right head at any hour).

    python bake_wall.py            # writes wall.bin; wall_raw.npz stays in the cache for bake_rocks.py
    python bake_wall.py levels [wall|far]      # only the coarser levels of the file that is there
"""
import json
import os
import sys
import time

import numpy as np
from scipy import ndimage

import land
import meshpack
import pack
import trace

# name, z from, z to, dz, arc from, arc to, dp, near relief
PATCHES = [
    ('lip', 178, -492, .34, -9, 34, .34, 1.0),
    ('lip_w', 178, -492, .9, 33.4, 140, .9, 0.0),
    ('lip_f', 178, -492, 2.6, 139, 1050, 2.8, 0.0),
    ('head', -491, -1330, .95, -9, 190, .95, 0.0),
    ('head_f', -491, -1330, 2.9, 189, 1050, 3.2, 0.0),
    ('north', -1329, -3000, 2.6, -9, 330, 2.6, 0.0),
    ('north_f', -1329, -3000, 6.5, 328, 1050, 6.5, 0.0),
    ('far', -2998, -7400, 8.0, -9, 1050, 8.0, 0.0),
    ('south', 1700, 177, 3.4, -9, 1050, 3.4, 0.0),
]


def span(a, b, d):
    n = max(2, int(round(abs(b - a) / d)) + 1)
    return np.linspace(a, b, n)


def patches(only=None):
    out = []
    for name, z0, z1, dz, p0, p1, dp, near in PATCHES:
        if only and name not in only:
            continue
        zg = span(z0, z1, dz)
        pg = span(p0, p1, dp)
        V, crk, fol, dep = land.wall(zg, pg, near)
        out.append(dict(name=name, z=zg, p=pg, V=V, crack=crk, fol=fol, dep=dep))
    return out


def normals(V):
    a = np.gradient(V, axis=0)
    b = np.gradient(V, axis=1)
    n = np.cross(a, b)
    n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
    return n


def faces(nz, npp, base=0):
    i = np.arange(nz * npp).reshape(nz, npp) + base
    a, b, c, d = i[:-1, :-1], i[:-1, 1:], i[1:, :-1], i[1:, 1:]
    return np.concatenate([np.stack([a, b, c], -1).reshape(-1, 3), np.stack([b, d, c], -1).reshape(-1, 3)])


def ground_top(st=2.0):
    """the ground on top as a coarse mesh, for the tracer only"""
    out = []
    for x0, x1, z0, z1, s in ((-170, 70, -500, 190, st), (70, 520, -500, 190, 4.0), (-280, 520, -1560, -500, 4.0), (-130, 520, 190, 900, 6.0)):
        xs, zs = np.arange(x0, x1 + s, s), np.arange(z0, z1 + s, s)
        e, d = land.dist_maps(xs, zs)
        H = land.ground(xs, zs, 0, (e, d))
        X, Z = np.meshgrid(xs, zs)
        F = faces(len(zs), len(xs))
        out.append((np.stack([X, H, Z], -1).reshape(-1, 3), F[(e.ravel()[F] > -0.2).all(1)]))
    return out


def scene(P, extra=()):
    m = [(q['V'].reshape(-1, 3), faces(*q['V'].shape[:2])) for q in P]
    d = np.load(os.path.join(land.CACHE, 'far_raw.npz'))
    V = d['V'][::3, ::2]
    m.append((V.reshape(-1, 3), faces(*V.shape[:2])))
    return trace.Scene(m + ground_top() + list(extra))


def levels(meta, arr, share=(0.30, 0.09)):
    """coarser index lists for every chunk over the same vertices, its edges held so that neighbours still meet"""
    from bake_rocks import cached, simplify
    n = [0] * (len(share) + 1)
    for k, m in enumerate(meta):
        raw = np.asarray(arr['%dv' % k], np.uint8).tobytes()
        V = np.frombuffer(raw, '<f4', m['n'] * 3).reshape(-1, 3)
        o = np.frombuffer(raw, '<u2', m['n'] * 2, m['n'] * 12).reshape(-1, 2) / 65535.0 * 2 - 1
        N = np.concatenate([o, 1 - np.abs(o).sum(1, keepdims=True)], 1)
        F = np.asarray(arr['%di' % k]).reshape(-1, 3)
        n[0] += len(F)
        m['lods'] = []
        for j, q in enumerate(share):
            f, e = simplify(V, N, [0.5, 0.5, 0.5], F, len(F) * q, 0.05, lock=True)
            arr['%dl%d' % (k, j)] = cached(f, m['n']).astype('<u2').reshape(-1)
            m['lods'].append(dict(edge=round(max(e, 0.01 * (j + 1)), 4), n=int(f.size)))
            n[j + 1] += len(f)
    print('triangles by level', n)


def reopen(path):
    """a baked file's header and arrays"""
    import zlib
    b = open(path, 'rb').read()
    n = int.from_bytes(b[4:8], 'little')
    h = json.loads(b[8:8 + n])
    return h, {k: np.frombuffer(zlib.decompress(b[8 + n + a['at']:8 + n + a['at'] + a['z']]), np.dtype(a['dtype'])).reshape(a['shape']) if a['raw'] else np.zeros(a['shape'], a['dtype']) for k, a in h.pop('arrays').items()}


if __name__ == '__main__':
    t = time.time()
    if sys.argv[1:2] == ['levels']:                   # only the coarser levels of a file that is there
        p = os.path.join(land.OUT, (sys.argv[2:] or ['wall'])[0] + '.bin')
        h, arr = reopen(p)
        levels(h['surfaces'], arr)
        print(p, pack.write(p, h, arr), 'in', round(time.time() - t, 1), 's')
        sys.exit()
    P = patches(sys.argv[1].split(',') if len(sys.argv) > 1 else None)
    n = sum(q['V'].shape[0] * q['V'].shape[1] for q in P)
    print('verts', n, 'in', round(time.time() - t, 1), 's', flush=True)
    np.savez(os.path.join(land.CACHE, 'wall_raw.npz'), **{q['name'] + '_' + k: q[k] for q in P for k in ('z', 'p', 'V', 'crack', 'fol', 'dep')})
    if '--mesh' in sys.argv:
        sys.exit()
    sc = scene(P)
    print('scene', len(sc.F), round(time.time() - t, 1), 's', flush=True)
    arr, meta = {}, []
    for q in P:
        V = q['V']
        N = normals(V)
        v, nn = V.reshape(-1, 3), N.reshape(-1, 3)
        step = max(np.linalg.norm(V[1, 60 % V.shape[1]] - V[0, 60 % V.shape[1]]), 0.3)
        sky, bou = trace.light(sc, v, nn, rays=28, eps=0.10 + 0.22 * step)
        hor = trace.horizons(sc, v, nn, eps=0.3 + 0.5 * step)
        # soil and turf lie on what faces up, more of it the longer the ledge has stood
        k = max(1, int(round(1.2 / step)))
        ny = N[..., 1]
        ledge = np.clip((ny - 0.42) / 0.36, 0, 1)
        led2 = np.clip(ledge * 0.6 + 0.4 * np.clip((ndimage.uniform_filter(ny, 2 * k + 1) - 0.25) / 0.4, 0, 1), 0, 1)
        col = np.stack([sky, led2.ravel(), bou * 1.0, q['crack'].ravel()], -1)
        col = np.round(np.clip(col, 0, 1) * 255).astype(np.uint8).reshape(V.shape[:2] + (4,))
        h8 = np.round(hor / 48 * 255).astype(np.uint8).reshape(V.shape[:2] + (4,))
        uv = np.stack([np.round(q['fol'] * 16) / 16, np.round(q['dep'] * 4) / 4], -1)
        for rs, cs in meshpack.grid_chunks(V.shape[0], V.shape[1], 128, 128):
            f = lambda a: a[rs, cs].reshape(-1, a.shape[-1])
            m, bufs = meshpack.surface(f(V), f(N), faces(rs.stop - rs.start, cs.stop - cs.start)[:, [0, 2, 1]], f(col), f(uv), f(h8), quant=128 if step < 2 else 32)
            m['patch'] = q['name']
            for k, v in bufs.items():
                arr['%d%s' % (len(meta), k)] = v
            meta.append(m)
        print(q['name'], V.shape[:2], 'sky', sky.mean().round(2), 'bounce', bou.mean().round(2), round(time.time() - t, 1), 's', flush=True)
    levels(meta, arr)
    b = pack.write(os.path.join(land.OUT, 'wall.bin'), dict(format='krator-hero-mesh', kind='wall', surfaces=meta, bearings=trace.AZ), arr)
    print('wall.bin', b, 'in', round(time.time() - t, 1), 's')
