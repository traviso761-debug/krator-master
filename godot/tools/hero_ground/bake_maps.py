"""The ground on top as maps the shaders read: height, normal, and what lies where. Two windows: the core round the path at
0.25 m, the plateau at 1 m. Rock standing out of the turf (the lip, the placed scans) is rasterized from above, so grass
keeps off it, stands tall against it, and the ground beside it darkens.

    python bake_maps.py        # writes maps.bin, path.json (reads wall_raw.npz, and rocks.npz when the scatter is baked)
"""
import io
import os
import time

import numpy as np
from numba import njit, prange
from PIL import Image
from scipy import ndimage

import land
import pack
import trace
from bake_wall import faces, ground_top
from land import WIN, fbm, noise, smooth

LAYERS = ('path', 'bare', 'grass', 'dry', 'stone', 'moss', 'contact', 'lip', 'sky', 'slab', 'crack')
QUAL = dict(lip=88, sky=60, dry=60, moss=60, path=82, contact=74, slab=80, crack=74)
HSTEP = dict(core=1024, outer=512)          # steps in a metre


def webp(a, **kw):
    b = io.BytesIO()
    Image.fromarray(a, 'RGB' if a.ndim == 3 else 'L').save(b, 'WEBP', method=6, **kw)
    return np.frombuffer(b.getvalue(), np.uint8)


@njit(parallel=True, cache=True)
def topdown(H, x0, z0, st, V, F):
    """highest surface of a mesh over each cell centre, from above"""
    nz, nx = H.shape
    nb = 2
    for t in prange(nb):
        for k in range(F.shape[0]):
            a, b, c = V[F[k, 0]], V[F[k, 1]], V[F[k, 2]]
            ax, az, bx, bz, cx, cz = (a[0] - x0) / st, (a[2] - z0) / st, (b[0] - x0) / st, (b[2] - z0) / st, (c[0] - x0) / st, (c[2] - z0) / st
            j0, j1 = int(np.ceil(min(az, bz, cz))), int(np.floor(max(az, bz, cz)))
            i0, i1 = int(np.ceil(min(ax, bx, cx))), int(np.floor(max(ax, bx, cx)))
            if j1 < 0 or i1 < 0 or j0 >= nz or i0 >= nx:
                continue
            d = (bx - ax) * (cz - az) - (cx - ax) * (bz - az)
            if abs(d) < 1e-12:
                continue
            for j in range(max(j0, 0), min(j1, nz - 1) + 1):
                if j % nb != t:
                    continue
                for i in range(max(i0, 0), min(i1, nx - 1) + 1):
                    u = ((i - ax) * (cz - az) - (cx - ax) * (j - az)) / d
                    v = ((bx - ax) * (j - az) - (i - ax) * (bz - az)) / d
                    if u >= -1e-6 and v >= -1e-6 and u + v <= 1 + 1e-6:
                        y = a[1] + u * (b[1] - a[1]) + v * (c[1] - a[1])
                        if y > H[j, i]:
                            H[j, i] = y


@njit(parallel=True, cache=True)
def _cover(xs, zs, e, dp, H, ny, rock, near, conc, slab, crack):
    """path wear, bare earth, grass height, dryness, stones, moss: all 0..1. Oidong's sward is low sage tussocks with islands of
    tall pale grass standing in it, longest round the rocks and in the hollows, short and trodden beside the path."""
    n, m = H.shape
    O = np.zeros((n, m, 6))
    for j in prange(n):
        z = zs[j]
        for i in range(m):
            x = xs[i]
            d, sl, ck = dp[j, i], slab[j, i], crack[j, i]
            wob = 0.30 * noise(x / 2.3, 0.1, z / 2.3, 61) + 0.20 * noise(x / 0.9, 0.4, z / 0.9, 62)
            path = 1 - smooth(0.40, 1.45, d + wob)
            # the tread frays: turf creeps in, and bare earth shows in patches beside it
            fray = fbm(x / 1.7, 0.9, z / 1.7, 301, 3)
            path = min(1.0, max(0.0, path + (0.55 * fray if 0.02 < path < 0.98 else 0.0)))
            bare = smooth(0.30, 0.52, fbm(x / 13.0, 0.3, z / 13.0, 302, 4) + 0.40 * np.exp(-(max(d - 1.2, 0) / 1.8) ** 2) - 0.12)
            lipb = np.exp(-(max(e[j, i] - 2.0, 0.0) / 2.2) ** 2)
            hollow = smooth(-0.05, 0.10, conc[j, i])
            crest = smooth(0.02, 0.12, -conc[j, i])
            # islands: the edge of each is crisp, their size and spacing from two scales of noise
            isl = fbm(x / 15.0, 0.7, z / 15.0, 303, 3) + 0.55 * fbm(x / 52.0, 0.2, z / 52.0, 307, 2) + 0.16 * hollow - 0.14 * crest + 0.34 * near[j, i] - 0.10 * lipb
            isle = smooth(0.02, 0.13, isl + 0.10 * noise(x / 1.6, 0.3, z / 1.6, 308))
            lawn = 0.27 + 0.20 * noise(x / 4.0, 0.8, z / 4.0, 309) + 0.12 * noise(x / 1.4, 0.8, z / 1.4, 312) + 0.42 * near[j, i]
            tall = lawn * (1 - isle) + isle * (0.62 + 0.75 * fbm(x / 21.0, 0.9, z / 21.0, 310, 3) + 0.15 * near[j, i])
            tall *= 1 - 0.45 * lipb
            tall *= smooth(0.8, 2.6, d) * 0.62 + 0.38 * smooth(0.45, 1.0, d)
            tall = min(max(tall, 0.05), 1.0)
            grass = tall * (1 - path) * (1 - 0.85 * bare) * (1 - rock[j, i])
            # on the rock only the joints hold any
            tuft = smooth(0.18, 0.55, ck) * smooth(-0.20, 0.06, fbm(x / 1.9, 0.6, z / 1.9, 311, 2))
            grass = grass * (1 - sl) + sl * 0.55 * tuft * (1 - path) * (1 - rock[j, i])
            dry = 0.30 + 0.42 * isle + 0.55 * fbm(x / 47.0, 0.2, z / 47.0, 304, 4) + 0.22 * crest - 0.30 * hollow + 0.18 * lipb
            st = 0.75 * bare * smooth(-0.2, 0.35, fbm(x / 5.0, 0.6, z / 5.0, 305, 3)) + 0.30 * lipb * (1 - sl) + 0.35 * path
            st += 0.8 * smooth(0.22, 0.45, 1 - ny[j, i]) * (1 - sl)
            st = max(st, 0.6 * near[j, i] * near[j, i])
            ms = smooth(0.05, 0.42, fbm(x / 9.0, 0.4, z / 9.0, 306, 4) + 0.35 * hollow + 0.30 * near[j, i] - 0.25 * dry + 0.2 * sl)
            O[j, i, 0] = path
            O[j, i, 1] = bare * (1 - path)
            O[j, i, 2] = min(max(grass, 0.0), 1.0)
            O[j, i, 3] = min(max(dry, 0.0), 1.0)
            O[j, i, 4] = min(max(st, 0.0), 1.0)
            O[j, i, 5] = min(max(ms * (1 - path), 0.0), 1.0)
    return O


def window(k, sc):
    x0, z0, st, nx, nz = WIN[k]
    xs, zs, g = land.window(k)
    H, e, dp, slab, crack = (g[q] for q in ('H', 'e', 'd', 'slab', 'crack'))
    H = np.round(H * HSTEP[k]) / HSTEP[k]
    gz, gx = np.gradient(ndimage.gaussian_filter(H, 0.6) if k == 'core' else H, st)
    n = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    R = np.full_like(H, -1e9)
    rk = os.path.join(land.CACHE, 'rocks_top.npz')
    if os.path.exists(rk):
        q = np.load(rk)
        topdown(R, x0, z0, st, q['V'].astype(float), q['F'])
    over = np.where(e > -0.35, R - H, -9)                        # rock standing above the ground
    rock = np.clip(over / 0.06, 0, 1)
    dist = ndimage.distance_transform_edt(rock < 0.5) * st
    near = np.exp(-(dist / 0.75) ** 1.3)
    s = 6.0 / st
    conc = (ndimage.gaussian_filter(H, s) - ndimage.gaussian_filter(H, s * 0.25))
    O = _cover(xs, zs, e, dp, H, n, rock, near, conc, slab, crack)
    # sky seen from the ground, traced at 1 m and laid over
    ks = max(1, int(round((1.0 if k == 'core' else 3.0) / st)))
    X, Z = np.meshgrid(xs[::ks], zs[::ks])
    P = np.stack([X, H[::ks, ::ks] + 0.12, Z], -1).reshape(-1, 3)
    N = np.stack([-gx[::ks, ::ks] * n[::ks, ::ks], n[::ks, ::ks], -gz[::ks, ::ks] * n[::ks, ::ks]], -1).reshape(-1, 3)
    sky, bou = trace.light(sc, P, N, rays=24, eps=0.05)
    up = lambda a: np.clip(ndimage.zoom(ndimage.gaussian_filter(a.reshape(X.shape), 0.7), ks, order=1, grid_mode=True, mode='nearest')[:nz, :nx], 0, 1)
    sky = up(sky)
    contact = np.exp(-(dist / 0.30) ** 1.2) * (rock < 0.5) * 0.75
    L = dict(zip(LAYERS, [O[..., 0], O[..., 1], O[..., 2], O[..., 3], O[..., 4], O[..., 5], contact, np.clip(e / 16 + 0.5, 0, 1), sky, slab, crack]))
    print(k, H.shape, 'y %.1f..%.1f' % (H.min(), H.max()), 'rock', round(float((rock[e > 0] > .5).mean()), 3), 'sky', round(float(sky[e > 0].mean()), 2), 'grass', round(float(O[..., 2][e > 0].mean()), 2), flush=True)
    # heights as 16 bits in the red (low) and green (high) of a lossless webp, which Godot takes as R16
    y0 = float(np.floor(H.min()) - 1)
    q = np.round((H - y0) * HSTEP[k])
    assert q.max() < 65536
    q = q.astype(np.uint16)
    out = {k + '_h': webp(np.dstack([q & 255, q >> 8, q * 0]).astype(np.uint8), lossless=True)}
    for n_, v in L.items():
        out[k + '_' + n_] = webp(np.round(np.clip(v, 0, 1) * 255).astype(np.uint8), quality=QUAL.get(n_, 72))
    top = np.where(rock > 0.5, np.maximum(R, H), H)
    return dict(x0=x0, z0=z0, step=st, nx=nx, nz=nz, y0=y0, per_metre=HSTEP[k]), out, top


if __name__ == '__main__':
    t = time.time()
    d = np.load(os.path.join(land.CACHE, 'wall_raw.npz'))
    m = []
    for q in ('lip', 'lip_w', 'head', 'north', 'south'):
        if q + '_V' in d.files:
            V = d[q + '_V'][::2, ::2]
            m.append((V.reshape(-1, 3), faces(*V.shape[:2])))
    rk = os.path.join(land.CACHE, 'rocks_top.npz')
    if os.path.exists(rk):
        q = np.load(rk)
        m.append((q['V'], q['F']))
    sc = trace.Scene(m + ground_top(1.0))
    meta, arr = {}, {}
    for k in WIN:
        w, a, top = window(k, sc)
        meta[k] = w
        arr.update(a)
        if k == 'core':
            np.savez(os.path.join(land.CACHE, 'core_top.npz'), top=top.astype(np.float32))
            np.savez(os.path.join(land.CACHE, 'cover_core.npz'), **{q: np.asarray(Image.open(io.BytesIO(a['core_' + q].tobytes())).convert('L')) for q in LAYERS})
    p = land.path()
    n = pack.write(os.path.join(land.OUT, 'maps.bin'), dict(format='krator-hero-maps', layers=LAYERS, windows=meta, path=np.round(p, 3).tolist(), origin=land.ORIGIN.tolist()), arr)
    print('maps.bin', n, round(time.time() - t, 1), 's')
