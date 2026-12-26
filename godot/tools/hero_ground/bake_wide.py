"""THE WIDE PICTURES: what the open world's ground has between the grain of a soil's picture (2 m a tile) and the land's own posts (16 m apart). With
nothing there a cliff was a curtain with beds painted on it, and a hillside past the last drawn blade was airbrushed. Three pictures that repeat,
each looked at straight on (lib/biome_soils.gdshaderinc bs_wide lays each at several sizes at once):

  wide.face     a rock wall: the hero slice's own scanned cliff and faces, some ninety of them side by side and one behind the other
  wide.turf     a meadow from above: hummocks that frost has heaved, tussocks in clumps, a few worn places
  wide.rubble   a stony slope from above: the scanned stones by the thousand, few large and many small, in drifts, half sunk in lumpy soil

    python bake_wide.py [previews' folder]     # needs numpy, scipy, Pillow; about a minute. Reads data/hero/ground (Poly Haven, CC0)

For each, into data/ground_layers/biome-soils/tex: <id>_n.webp, r, g: which way it leans (a normal's x and y, 0 to 1: to the right and, the wall,
up it; the ground, down the picture, as the soils' own have it), b: how light it is beside its surroundings, a: how open to the sky it lies;
<id>_c.webp, what the pack's other half wants of every layer: that tone as grey, a: how high it stands. And `wide` in the pack's list
(soils.json): the layers after the last soil. They are no soils, and no biome names them.
"""
import json
import os
import sys
import zlib

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.normpath(os.path.join(HERE, '..', '..', 'data'))
ROCKS = os.path.join(DATA, 'hero', 'ground', 'rocks.bin')
SCANS = os.path.join(DATA, 'hero', 'ground', 'tex')
PACK = os.path.join(DATA, 'ground_layers', 'biome-soils')
LUM = np.array([0.2126, 0.7152, 0.0722])
WALL = 38.0                 # metres the wall's square is across, at the scans' own size
GROUND = 43.0               # and the two grounds'
N = 1024                    # pixels it is worked out in; the pack's layers are half that
SEED = 20261225


def read(path):
    b = open(path, 'rb').read()
    assert b[:4] == b'KHG1', 'no mesh file (a Git LFS pointer? git lfs pull --include=godot/data/hero/ground/rocks.bin)'
    n = int(np.frombuffer(b[4:8], '<u4')[0])
    head = json.loads(b[8:8 + n])

    def part(k):
        a = head['arrays'][k]
        raw = zlib.decompress(b[8 + n + a['at']:8 + n + a['at'] + a['z']])
        return np.frombuffer(raw, a['dtype']).reshape(a['shape'])
    return head, part


def mesh(head, part, name):
    """a scan's finest level: corners, normals, where in its picture, triangles (the sides no scan shows left out)"""
    i = [s['name'] for s in head['surfaces']].index(name)
    s = head['surfaces'][i]
    v = part('%dv' % i).tobytes()
    n = s['n']
    P = np.frombuffer(v[:12 * n], '<f4').reshape(n, 3).astype(np.float64)
    o = np.frombuffer(v[12 * n:16 * n], '<u2').reshape(n, 2) / 65535.0 * 2 - 1
    z = 1 - np.abs(o).sum(1)
    t = np.clip(-z, 0, 1)
    Q = np.stack([o[:, 0] - np.where(o[:, 0] >= 0, t, -t), o[:, 1] - np.where(o[:, 1] >= 0, t, -t), z], 1)
    Q /= np.linalg.norm(Q, axis=1, keepdims=True)
    a = part('%da' % i).tobytes()
    step = len(a) // n
    at = 4 if s['format'] & 8 else 0
    UV = np.frombuffer(a, np.uint8).reshape(n, step)[:, at:at + 8].copy().view('<f4').reshape(n, 2).astype(np.float64)
    F = np.frombuffer(part('%di' % i).tobytes(), '<u2').reshape(-1, 3).astype(np.int64)
    F = F[(UV[F][:, :, 0] < 1.5).all(1)]
    return P, Q, UV, F


def look(P, Q, UV, F, layer, px, of='a'):
    """what one sees of it from in front, px pixels a metre: how far each place stands out (metres, -inf where there is nothing), how it leans
    (a normal), how light it is"""
    lo, hi = P[:, :2].min(0), P[:, :2].max(0)
    w, h = np.ceil((hi - lo) * px).astype(int) + 1
    Z = np.full((h, w), -np.inf)
    T = np.zeros((h, w), np.int64)
    B = np.zeros((h, w, 3))
    X = (P[:, 0] - lo[0]) * px
    Y = (hi[1] - P[:, 1]) * px
    for k, (a, b, c) in enumerate(F):
        x0, x1 = int(min(X[a], X[b], X[c])), int(np.ceil(max(X[a], X[b], X[c]))) + 1
        y0, y1 = int(min(Y[a], Y[b], Y[c])), int(np.ceil(max(Y[a], Y[b], Y[c]))) + 1
        d = (Y[b] - Y[c]) * (X[a] - X[c]) + (X[c] - X[b]) * (Y[a] - Y[c])
        if abs(d) < 1e-9:
            continue
        gy, gx = np.mgrid[y0:min(y1, h), x0:min(x1, w)]
        u = ((Y[b] - Y[c]) * (gx - X[c]) + (X[c] - X[b]) * (gy - Y[c])) / d
        v = ((Y[c] - Y[a]) * (gx - X[c]) + (X[a] - X[c]) * (gy - Y[c])) / d
        t = 1 - u - v
        inside = (u >= -1e-6) & (v >= -1e-6) & (t >= -1e-6)
        z = u * P[a, 2] + v * P[b, 2] + t * P[c, 2]
        sub = Z[y0:min(y1, h), x0:min(x1, w)]
        win = inside & (z > sub)
        sub[win] = z[win]
        T[y0:min(y1, h), x0:min(x1, w)][win] = k
        B[y0:min(y1, h), x0:min(x1, w)][win] = np.stack([u, v, t], -1)[win]
    hit = np.isfinite(Z)
    tri = F[T]
    uv = (UV[tri] * B[..., None]).sum(-2)
    nn = (Q[tri] * B[..., None]).sum(-2)
    # each triangle's own way right and up its picture, to turn the picture's bumps into the scan's
    e1, e2 = P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]
    d1, d2 = UV[F[:, 1]] - UV[F[:, 0]], UV[F[:, 2]] - UV[F[:, 0]]
    det = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]
    det = np.where(np.abs(det) < 1e-14, 1e-14, det)
    tu = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) / det[:, None]
    tv = (e2 * d1[:, 0:1] - e1 * d2[:, 0:1]) / det[:, None]
    unit = lambda q: q / np.maximum(np.linalg.norm(q, axis=-1, keepdims=True), 1e-12)
    tu, tv, nn = unit(tu)[T], -unit(tv)[T], unit(nn)
    im = lambda z: np.asarray(Image.open(os.path.join(SCANS, 'scan_%s%d_%s.webp' % (of, layer, z))).convert('RGBA'), np.float64) / 255.0
    pn, pc = im('n'), im('c')
    # (the picture is finer than what is kept of it: its mean over a pixel first)
    k = max(1.0, pn.shape[0] / (np.ptp(UV[F], axis=(0, 1)).max() * max(h, w)) * 0.5)
    pn = np.dstack([ndimage.gaussian_filter(pn[..., q], k) for q in range(4)])
    pc = np.dstack([ndimage.gaussian_filter(pc[..., q], k) for q in range(3)])
    s = pn.shape[0]
    at = [np.clip(uv[..., 1] * s - 0.5, 0, s - 1), np.clip(uv[..., 0] * s - 0.5, 0, s - 1)]
    take = lambda m: np.dstack([ndimage.map_coordinates(m[..., q], at, order=1) for q in range(m.shape[2])])
    b = take(pn)
    bx, by = b[..., 0:1] * 2 - 1, b[..., 1:2] * 2 - 1
    bz = np.sqrt(np.clip(1 - bx ** 2 - by ** 2, 0.05, 1))
    out = unit(tu * bx + tv * by + nn * bz)
    lin = lambda c: np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    L = np.log(np.maximum(lin(take(pc)) @ LUM, 1e-3))
    L -= L[hit].mean()
    return dict(z=np.where(hit, Z, -np.inf), n=out, l=np.where(hit, L, 0.0), hit=hit, px=px)


def wall(views, rng):
    """the square: heights, leans, lightness"""
    Z = np.full((N, N), -1e9)
    S = np.zeros((N, N, 3))
    L = np.zeros((N, N))
    px = N / WALL
    # (which scan, how many, at what sizes, how far back they stand: the broad ones first, then what lies between and before them)
    lay = [('cliff', 24, (1.35, 1.80), (-5.6, -4.0)), ('cliff', 20, (0.80, 1.25), (-3.0, -1.6)), ('cliff', 15, (0.62, 1.05), (-1.4, 0.3)), ('face1', 14, (0.9, 1.6), (-1.9, -0.6)),
           ('face2', 12, (0.9, 1.7), (-1.7, -0.5)), ('cliff', 6, (0.40, 0.62), (-0.2, 0.6))]
    for name, many, size, back in lay:
        V = views[name]
        side = int(np.ceil(np.sqrt(many)))
        cells = rng.permutation(side * side)[:many]
        for c in cells:
            at = (np.array([c % side, c // side]) + rng.random(2)) / side * N
            s = rng.uniform(*size)
            turn = np.radians(rng.normal(0.0, 3.5))
            flip = -1.0 if rng.random() < 0.5 else 1.0
            h, w = V['z'].shape
            k = px * s / V['px']                                    # pixels here to one of its own
            rad = 0.5 * np.hypot(h, w) * k
            r = int(np.ceil(rad)) + 1
            r = min(r, N // 2 - 1)
            gy, gx = np.mgrid[-r:r + 1, -r:r + 1].astype(np.float64)
            ca, sa = np.cos(turn), np.sin(turn)
            u = flip * (ca * gx + sa * gy) / k + 0.5 * (w - 1)
            v = (-sa * gx + ca * gy) / k + 0.5 * (h - 1)
            i, j = np.rint(u).astype(int), np.rint(v).astype(int)
            ok = (i >= 0) & (i < w) & (j >= 0) & (j < h)
            i, j = np.clip(i, 0, w - 1), np.clip(j, 0, h - 1)
            ok &= V['hit'][j, i]
            z = np.where(ok, (V['z'][j, i] - V['mid']) * s + rng.uniform(*back), -1e9)
            n = V['n'][j, i]
            nx, ny = flip * n[..., 0], n[..., 1]
            n = np.stack([ca * nx + sa * ny, -sa * nx + ca * ny, n[..., 2]], -1)
            yy = (np.arange(-r, r + 1) + int(at[1])) % N
            xx = (np.arange(-r, r + 1) + int(at[0])) % N
            g = np.ix_(yy, xx)
            win = z > Z[g]
            Z[g] = np.where(win, z, Z[g])
            S[g] = np.where(win[..., None], n, S[g])
            L[g] = np.where(win, V['l'][j, i] + rng.normal(0.0, 0.10), L[g])
    return Z, S, L


def openness(Z, px, up=0.62):
    """how much of the light round it a place gets: of what lies about it on all sides, how high it stands before it (most of the light comes from
    above)"""
    acc = np.zeros_like(Z)
    tot = 0.0
    for a in np.arange(16) / 16.0 * 2 * np.pi:
        best = np.zeros_like(Z)
        for d in (1, 2, 3, 5, 8, 12, 18, 27, 40, 60, 90):
            o = np.roll(Z, (int(round(np.sin(a) * d)), int(round(np.cos(a) * d))), (0, 1))
            best = np.maximum(best, (o - Z) / (d / px))
        # (rolled down the picture by sin a: what stands there is above it where sin a > 0)
        w = 1.0 + up * np.sin(a)
        acc += w * (1.0 - best / np.sqrt(1.0 + best ** 2))
        tot += w
    return acc / tot


def noise(rng, cells, octaves=3, fall=0.55):
    """value noise that meets itself, `cells` of it across the square, about 0, its spread 1"""
    out, amp = np.zeros((N, N)), 1.0
    for _ in range(octaves):
        g = rng.random((cells, cells))
        out += amp * ndimage.zoom(np.pad(g, 4, mode='wrap'), N / cells, order=3, mode='grid-wrap', grid_mode=True)[
            int(4 * N / cells):int(4 * N / cells) + N, int(4 * N / cells):int(4 * N / cells) + N]
        amp *= fall
        cells *= 2
    out -= out.mean()
    return out / out.std()


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def lean(H, px):
    """a height in metres as a normal's x (right) and y (down the picture)"""
    gx, gy = (np.roll(H, -1, 1) - np.roll(H, 1, 1)) * 0.5 * px, (np.roll(H, -1, 0) - np.roll(H, 1, 0)) * 0.5 * px
    w = np.sqrt(gx ** 2 + gy ** 2 + 1.0)
    return np.stack([-gx / w, -gy / w, 1.0 / w], -1)


def turf(rng):
    """a meadow: heights in metres, lightness"""
    px = N / GROUND
    H = 0.16 * noise(rng, 6) + 0.045 * noise(rng, 24)
    L = 0.10 * noise(rng, 9) + 0.10 * noise(rng, 40)
    # hummocks: domes with steep sides and flat tops, where the ground lies wet
    wet = step(-0.3, 0.7, noise(rng, 5))
    dome = np.zeros((N, N))
    stamp(dome, rng, 1500, lambda q: 0.45 + 0.55 * q ** 2, lambda r: 0.24 * r ** 0.6, px, lambda e: 1 - step(0.45, 1.0, e))
    H += dome * wet
    L -= 0.25 * wet * (dome < 0.02)
    # tussocks, in clumps: each its own height and its own green or straw
    clump = noise(rng, 11)
    tus, tone = np.zeros((N, N)), np.zeros((N, N))
    stamp(tus, rng, 6500, lambda q: 0.16 + 0.44 * q ** 2.5, lambda r: 0.95 * r, px, lambda e: (1 - e ** 1.5) ** 0.8,
          keep=lambda y, x: clump[y, x] > rng.normal(-0.20, 0.55), tone=tone, tones=lambda: rng.normal(0.12, 0.34))
    # (ragged: no tuft is round, and its blades stand apart. As domes they were bubbles)
    gy, gx = np.mgrid[0:N, 0:N].astype(np.float64)
    bend = [px * (0.13 * noise(rng, 70, 2) + 0.05 * noise(rng, 200, 2)) for _ in range(2)]
    pull = lambda a: ndimage.map_coordinates(a, [gy + bend[0], gx + bend[1]], order=1, mode='grid-wrap')
    tus, tone = pull(tus), pull(tone)
    tus *= 1 + 0.30 * noise(rng, 256, 1)
    H += tus
    L += tone
    # worn places
    worn = step(1.1, 1.7, noise(rng, 14))
    H -= 0.05 * worn
    L += 0.35 * worn
    return H, L


def stamp(H, rng, many, size, tall, px, shape, keep=None, tone=None, tones=None):
    """round things on the square, the higher of two showing"""
    for _ in range(many):
        y, x = rng.integers(0, N, 2)
        if keep is not None and not keep(y, x):
            continue
        r = size(rng.random())
        k = int(np.ceil(r * 1.25 * px)) + 1
        gy, gx = np.mgrid[-k:k + 1, -k:k + 1] / px
        a, s = rng.random() * np.pi, 0.75 + 0.5 * rng.random()
        e = np.hypot((np.cos(a) * gx + np.sin(a) * gy) * s, (-np.sin(a) * gx + np.cos(a) * gy) / s) / r
        h = tall(r) * rng.uniform(0.7, 1.2) * shape(np.minimum(e, 1.0)) * (e < 1.0)
        g = np.ix_((np.arange(-k, k + 1) + y) % N, (np.arange(-k, k + 1) + x) % N)
        win = h > H[g]
        H[g] = np.where(win, h, H[g])
        if tone is not None:
            tone[g] = np.where(win & (h > 0.02), tones(), tone[g])


def rubble(rng, stones):
    """a stony slope: heights in metres, lightness, and where the scans' own leans are to be used"""
    px = N / GROUND
    H = 0.22 * noise(rng, 5) + 0.07 * noise(rng, 19) + 0.020 * noise(rng, 90)
    # (soil creeps in lobes, each with a low step at its front)
    lobe = noise(rng, 8) + 0.35 * noise(rng, 30)
    H += 0.10 * step(0.10, 0.55, lobe) + 0.07 * step(-0.85, -0.4, lobe)
    L = 0.10 * noise(rng, 12) + 0.14 * noise(rng, 70)
    S = lean(H, px)
    drift = 0.7 * noise(rng, 7) + 0.6 * noise(rng, 21)
    names = list(stones)
    sizes = np.sort(0.12 * rng.random(11000) ** (-1 / 2.1))               # half widths: of twice the size, a quarter as many
    for r in np.minimum(sizes, 1.7):
        y, x = rng.integers(0, N, 2)
        if drift[y, x] < rng.normal(-0.15 if r < 0.5 else -0.5, 0.45):
            continue
        V = stones[names[rng.integers(len(names))]]
        h, w = V['z'].shape
        s = 2 * r / (max(h, w) / V['px'])                                  # its size to the scan's
        k = px * s / V['px']
        R = min(int(np.ceil(0.5 * np.hypot(h, w) * k)) + 1, N // 2 - 1)
        gy, gx = np.mgrid[-R:R + 1, -R:R + 1].astype(np.float64)
        a = rng.random() * 2 * np.pi
        ca, sa = np.cos(a), np.sin(a)
        i = np.rint((ca * gx + sa * gy) / k + 0.5 * (w - 1)).astype(int)
        j = np.rint((-sa * gx + ca * gy) / k + 0.5 * (h - 1)).astype(int)
        ok = (i >= 0) & (i < w) & (j >= 0) & (j < h)
        i, j = np.clip(i, 0, w - 1), np.clip(j, 0, h - 1)
        ok &= V['hit'][j, i]
        g = np.ix_((np.arange(-R, R + 1) + y) % N, (np.arange(-R, R + 1) + x) % N)
        z = np.where(ok, H[y, x] + (V['z'][j, i] - V['mid']) * s, -1e9)     # (its middle lies level with the soil: half of it stands out)
        n = V['n'][j, i]
        nx, ny = n[..., 0], -n[..., 1]                                     # (down the picture)
        n = np.stack([ca * nx - sa * ny, sa * nx + ca * ny, n[..., 2]], -1)
        win = z > H[g]
        H[g] = np.where(win, z, H[g])
        S[g] = np.where(win[..., None], n, S[g])
        L[g] = np.where(win, 0.8 * V['l'][j, i] + rng.normal(0.12, 0.26), L[g])
    return H, S, L


def write(name, S, L, O, Z, down, folder):
    """the layer's two files, and what it looks like in a low sun"""
    for q in range(2):      # no lean over the whole of it: that is the land's to say
        S[..., q] -= S[..., q].mean()
    half = lambda a: a.reshape(N // 2, 2, N // 2, 2, *a.shape[2:]).mean((1, 3))
    S, O, L, Z = half(S), half(O), half(L), half(Z)
    L = L - ndimage.gaussian_filter(L, 40, mode='wrap')
    tone = np.clip(0.5 + 0.30 * L, 0, 1)
    lo, hi = np.percentile(O, (1, 97))
    O = np.clip((O - lo) / (hi - lo), 0, 1)
    out = np.clip((Z - np.percentile(Z, 1)) / np.ptp(np.percentile(Z, (1, 99))), 0, 1)
    print('%-12s leans %.2f and %.2f by and large; open %.3f; light %.3f' % (name, S[..., 0].std(), S[..., 1].std(), O.mean(), tone.std()))
    n = np.dstack([0.5 + 0.5 * S[..., 0], 0.5 + 0.5 * S[..., 1], tone, O])
    c = np.dstack([tone, tone, tone, out])
    for z, a, q in (('n', n, 88), ('c', c, 80)):
        p = os.path.join(PACK, 'tex', '%s_%s.webp' % (name, z))
        Image.fromarray(np.round(np.clip(a, 0, 1) * 255).astype(np.uint8), 'RGBA').save(p + '.new', 'WEBP', quality=q, method=6, exact=True, alpha_quality=80)
        os.replace(p + '.new', p)
    if folder:
        sun = np.array([-0.70, -0.25 if down else 0.45, 0.62])
        nn = np.dstack([S[..., 0], S[..., 1], np.sqrt(np.clip(1 - S[..., 0] ** 2 - S[..., 1] ** 2, 0.02, 1))])
        lit = np.clip(nn @ (sun / np.linalg.norm(sun)), 0, 1)
        pic = np.clip((0.95 * lit + 0.35) * np.clip(1 + 0.95 * (O - O.mean()), 0.3, 1.35) * (1 + 1.5 * (tone - 0.5)) * 0.42, 0, 1) ** (1 / 2.2)
        two = np.concatenate([np.concatenate([pic, pic], 1)] * 2, 0)
        Image.fromarray(np.round(two * 255).astype(np.uint8)).save(os.path.join(folder, name + '.png'))
    return round(float(O.mean()), 3)


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else None
    head, part = read(ROCKS)
    rng = np.random.default_rng(SEED)
    rows = []
    source = 'data/hero/ground: rocks.bin, tex/scan_* (Poly Haven, CC0)'
    views = {}
    for name, layer in (('cliff', 0), ('face1', 1), ('face2', 2)):
        v = look(*mesh(head, part, name), layer, (2.0 if name != 'cliff' else 1.5) * N / WALL)
        # (measured from what most of it lies at; its rim, bent back to where the scan ends, does not count)
        v['mid'] = np.percentile(v['z'][v['hit']], 60)
        views[name] = v
    Z, S, L = wall(views, rng)
    print('of the wall %.3f%% is bare' % (100 * (Z < -1e8).mean()))
    Z = np.maximum(Z, np.percentile(Z[Z > -1e8], 1))
    S[..., 2] = np.maximum(S[..., 2], 0.15)
    S /= np.maximum(np.linalg.norm(S, axis=-1, keepdims=True), 1e-9)
    rows.append({'id': 'wide.face', 'tile': WALL, 'open': write('wide.face', S, L, openness(Z, N / WALL), Z, False, folder), 'source': source})
    H, L = turf(np.random.default_rng(SEED + 1))
    rows.append({'id': 'wide.turf', 'tile': GROUND, 'open': write('wide.turf', lean(H, N / GROUND), L, openness(H, N / GROUND, 0.0), H, True, folder), 'source': 'worked out'})
    stones = {}
    for name, layer in [('stone%d' % k, 3) for k in range(7)] + [('long', 0), ('tall', 1), ('block', 2)]:
        P, Q, UV, F = mesh(head, part, name)
        top = lambda a: np.stack([a[:, 0], -a[:, 2], a[:, 1]], 1)           # from above, its back up the picture
        wide = max(np.ptp(P[:, 0]), np.ptp(P[:, 2]))
        v = look(top(P), top(Q), UV, F, layer, 60.0 / wide, 'b')
        v['mid'] = np.percentile(v['z'][v['hit']], 35)
        stones[name] = v
    H, S, L = rubble(np.random.default_rng(SEED + 2), stones)
    rows.append({'id': 'wide.rubble', 'tile': GROUND, 'open': write('wide.rubble', S, L, openness(H, N / GROUND, 0.0), H, True, folder), 'source': source})
    at = os.path.join(PACK, 'soils.json')
    doc = json.load(open(at, encoding='utf-8'))
    doc.pop('face', None)
    doc['wide'] = rows
    with open(at + '.new', 'w', encoding='utf-8', newline='\n') as f:
        json.dump(doc, f, indent=1, ensure_ascii=False)
        f.write('\n')
    os.replace(at + '.new', at)


if __name__ == '__main__':
    main()
