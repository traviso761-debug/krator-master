"""mural_sat.py: the brush of the Long Passage (make_mural.py). Trees, flowers and people stood for it (tools/mural_sit.gd, tools/sitters.gd: each from straight before it, without perspective,
once in an even light, once with only a low light from beyond), and here one and the same hand paints them over: the tones drawn together in dabs, laid in from a few pigments, darker
where a wash has run to its edge; a line that is brown and not black, now thick, now thin, and in places lost; and where the light comes over, strokes of a light body colour.
What was drawn with the pen (mural_pen.py) goes through the same hand afterwards (`roughen`), so that on the wall nobody can say which was which."""
import json
import os

import numpy as np
from PIL import Image
from scipy import ndimage as nd

F = np.float32
LUM = np.array([0.30, 0.59, 0.11], F)
# what a painter had on the shells before him: malachite, verdigris, azurite, indigo, vermilion, madder, red ochre, yellow ochre, orpiment, umber, bone black, white lead, violet lake
PIGMENTS = np.array([(66, 112, 82), (74, 128, 118), (52, 92, 136), (40, 52, 86), (172, 62, 42), (128, 38, 48), (142, 76, 52), (176, 132, 70), (202, 158, 72), (92, 66, 50), (38, 32, 38), (222, 210, 184),
                     (112, 74, 116), (176, 96, 104), (112, 132, 72)], F) / 255


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def noise(h, w, cell, rng):
    n = rng.random((h // cell + 3, w // cell + 3)).astype(F)
    return nd.zoom(n, cell, order=3)[:h, :w]


def patches(c, A, r):
    """every point takes the mean of that quarter round it which is most of one mind"""
    s = r + 1
    off = r // 2 + r % 2
    w = np.maximum(A, 1e-4)
    L = c @ LUM
    best = None
    for dy in (-off, off):
        for dx in (-off, off):
            sh = (dy, dx)
            n = nd.shift(nd.uniform_filter(w, s), sh, order=0, mode='nearest')
            m = np.stack([nd.shift(nd.uniform_filter(c[..., q] * w, s), sh, order=0, mode='nearest') for q in range(3)], -1) / n[..., None]
            l1 = nd.shift(nd.uniform_filter(L * w, s), sh, order=0, mode='nearest') / n
            l2 = nd.shift(nd.uniform_filter(L * L * w, s), sh, order=0, mode='nearest') / n
            v = l2 - l1 * l1
            if best is None:
                best, var = m, v
            else:
                t = v < var
                best = np.where(t[..., None], m, best)
                var = np.where(t, v, var)
    return best


def ground(p, much):
    """every colour drawn towards the pigment that is nearest to it in hue; how light it is stays"""
    out = np.empty_like(p)
    kl = PIGMENTS @ LUM
    ph = PIGMENTS / kl[:, None]
    for y in range(0, p.shape[0], 192):      # (a strip at a time: the town is large)
        q = p[y:y + 192]
        l = (q @ LUM)[..., None] + F(1e-3)
        hue = q / l
        d = np.stack([((hue - h) ** 2).sum(-1) + F(0.35) * np.abs(np.log((l[..., 0] + F(0.05)) / F(k + 0.05))) for h, k in zip(ph, kl)], -1)
        w = np.exp(-(d - d.min(-1, keepdims=True)) * F(9.0))
        w /= w.sum(-1, keepdims=True)
        out[y:y + 192] = np.clip(q * (1 - much) + (w @ ph) * l * much, 0, 1)
    return out


def brush(c, A, glow=None, seed=1, dab=2, much=0.55, ink=0.8, inner=0.55, tones=5, rim=0.7, rimc=(0.86, 0.74, 0.52), dark=1.0, soft=0.0, edge=1.0, moon=None):
    """c: straight colour 0..1, A: what it covers. Gives the painted picture, premultiplied by nothing. moon: (x, y, how wide): nothing shines on it but along the side that looks there"""
    H, W = A.shape
    rng = np.random.default_rng(seed)
    m = patches(np.clip(c, 0, 1), A, dab)
    if soft:
        m = m * (1 - soft) + (nd.gaussian_filter(m * A[..., None], (2.2, 2.2, 0)) / np.maximum(nd.gaussian_filter(A, 2.2), 1e-3)[..., None]) * soft
    L = m @ LUM + 1e-3
    blur = lambda q, s: nd.gaussian_filter(q * A, s) / np.maximum(nd.gaussian_filter(A, s), 1e-3)
    lo, hi = np.percentile(L[A > 0.5], (3, 97)) if (A > 0.5).any() else (0, 1)
    x = np.clip((L - lo) / max(hi - lo, 0.05), 0, 1) * tones
    st = np.floor(x)
    x2 = (st + step(0.20, 0.80, x - st)) / tones      # (so many washes, their edges a little soft)
    T = lo + (hi - lo) * (0.35 * np.clip((L - lo) / max(hi - lo, 0.05), 0, 1) + 0.65 * x2)
    p = m / L[..., None] * T[..., None]
    p = ground(p, much)
    # a wash is darkest where it has run to its edge, and paper and brush show in it
    e = nd.gaussian_gradient_magnitude(T, 0.8)
    pool = step(0.02, 0.09, e) * (0.5 + 0.8 * noise(H, W, 9, rng))
    p = p * (1 - 0.26 * np.clip(pool, 0, 1))[..., None]
    p = p * (0.90 + 0.13 * noise(H, W, 5, rng) + 0.10 * noise(H, W, 23, rng) - 0.03 * rng.random((H, W)))[..., None]
    # the line: brown, with the colour beside it in it, thick and thin, and here and there lost
    if ink > 0:
        d = nd.distance_transform_edt(A > 0.5)
        w = (0.5 + 1.5 * noise(H, W, 17, rng)) * edge
        out = (1 - step(w, w + 1.0, d)) * step(0.35, 0.6, A)
        inside = step(0.05, 0.13, nd.gaussian_gradient_magnitude(blur(L, 0.8), 1.0)) * inner
        lost = step(0.24, 0.52, noise(H, W, 31, rng))
        q = np.clip(np.maximum(out, inside) * ink * (0.25 + 0.75 * lost), 0, 0.92)[..., None]
        p = p * (1 - q) + (p * 0.22 + np.array([0.047, 0.028, 0.030], F)) * q
    if glow is not None and rim > 0:
        g = blur(glow, 0.8) / (blur(L, 2.0) + 0.06)
        lit = step(0.30, 0.95, g) * step(0.15, 0.85, noise(H, W, 11, rng) + 0.25 * np.clip(g, 0, 1))
        p = p * (1 - rim * lit[..., None]) + np.array(rimc, F) * (0.55 + 0.45 * p / np.maximum(p.max(-1, keepdims=True), 0.05)) * rim * lit[..., None]
    if moon is not None:      # one stroke down that side, drawn with a loaded brush: broad on the shoulder, and where the cloth turns away it runs out
        s = nd.gaussian_filter(np.pad(A, 24), moon[2] * 1.6)[24:-24, 24:-24]
        gy, gx = np.gradient(s)
        to = -(gx * moon[0] + gy * moon[1]) / (np.hypot(gx, gy) * float(np.hypot(moon[0], moon[1])) + 1e-6)
        d = nd.distance_transform_edt(np.pad(A, 1) > 0.5)[1:-1, 1:-1]
        w = moon[2] * step(0.10, 0.95, to) * (0.55 + 0.75 * noise(H, W, 41, rng))
        lit = (1 - step(w * 0.62, w + 0.8, d)) * step(0.02, 0.30, w)
        long = nd.zoom(noise(H // 11 + 2, W, 3, rng), (11, 1), order=1)[:H]      # (and beside it a few dry hairs of the brush)
        folds = step(0.52, 0.86, long) * (1 - step(w * 0.8, w * 2.6, d)) * step(0.30, 0.9, to) * 0.42
        q = np.clip(np.maximum(lit, folds), 0, 1)[..., None]
        p = p * np.array((0.96, 0.78, 1.46), F)
        p = p * (1 - q) + np.array(rimc, F) * q
    p = p * dark
    return np.clip(p, 0, 1)


def small(p, A, q):
    """made smaller by q: colours times what they cover, or edges go black; and beyond its edge the colour goes on a little"""
    H, W = A.shape
    out = np.dstack([p * A[..., None], A])
    im = Image.fromarray(np.uint8(np.clip(out, 0, 1) * 255 + 0.5), 'RGBA').resize((max(1, round(W * q)), max(1, round(H * q))), Image.LANCZOS if q < 0.99 else Image.BICUBIC)
    s = np.asarray(im).astype(F) / 255
    al = s[..., 3:]
    col = np.where(al > 0.02, s[..., :3] / np.maximum(al, 0.02), 0)
    near = nd.distance_transform_edt(al[..., 0] < 0.35, return_distances=False, return_indices=True)
    col = col[near[0], near[1]]
    return Image.fromarray(np.uint8(np.clip(np.dstack([col, al]), 0, 1) * 255 + 0.5), 'RGBA')


def read(path):
    a = np.asarray(Image.open(path + '_a.png').convert('RGBA')).astype(F) / 255
    b = np.asarray(Image.open(path + '_b.png').convert('RGBA')).astype(F) / 255
    return a, b


def sat(path, mm_was, foot, high, mm, seed=1, tint=None, light=1.0, sat_=1.0, cut_low=None, even=0.0, **how):
    """paints one that sat: `path` without its _a.png; mm_was: millimetres a point of that picture; foot: how far over its lower edge the ground is (metres of the sitter);
    high: how tall it is to be on the wall for every metre it is in life; mm: millimetres a point on the wall. -> (picture, metres from its left edge to the middle, metres from its lower
    edge up to the foot, mm)"""
    a, b = read(path)
    H0, W0 = a.shape[:2]
    if cut_low is not None:      # (whatever is lower than this is left out)
        a, b = a[:H0 - int(cut_low * 1000 / mm_was)], b[:H0 - int(cut_low * 1000 / mm_was)]
    ys, xs = np.nonzero(a[..., 3] > 0.03)
    y0, y1, x0, x1 = max(ys.min() - 4, 0), min(ys.max() + 5, a.shape[0]), max(xs.min() - 4, 0), min(xs.max() + 5, W0)
    a, b = a[y0:y1, x0:x1], b[y0:y1, x0:x1]
    # to twice the size it will have, and there it is painted
    q = mm_was * high / mm * 2.0
    size = (max(4, round(a.shape[1] * q)), max(4, round(a.shape[0] * q)))
    big = lambda z: np.asarray(Image.fromarray(np.uint8(np.clip(z, 0, 1) * 255 + 0.5), 'RGBA').resize(size, Image.BOX if q < 1 else Image.BICUBIC)).astype(F) / 255
    a, b = big(np.dstack([a[..., :3], a[..., 3]])), big(np.dstack([b[..., :3], b[..., 3]]))
    A = a[..., 3]
    c = a[..., :3] / np.maximum(A, 0.04)[..., None]
    c = np.clip(c, 0, 1) ** 0.92
    glow = np.clip(b[..., :3] / np.maximum(A, 0.04)[..., None], 0, 1.5) @ LUM
    if tint is not None:
        c = c * np.array(tint, F)
    g = (c @ LUM)[..., None]
    if even:      # (one cloth, whatever it was made of)
        c = c * (float(np.median(g[A > 0.5])) / np.maximum(g, 0.02)) ** even
        g = (c @ LUM)[..., None]
    c = np.clip((g + (c - g) * sat_) * light, 0, 1)
    p = brush(c, np.clip(A, 0, 1), glow, seed, **how)
    # what is thin as a leaf may be so on the wall as well, but not half there
    im = small(p, step(0.12, 0.62, A), 0.5)
    mid = (W0 / 2 - x0) * mm_was / 1000 * high
    low = (H0 - y1) * mm_was / 1000 - foot      # (its lowest point over the ground, in life)
    return im, mid, -low * high, mm


def roughen(im, seed=1, much=0.45, dark=0.92, keep=()):
    """what the pen drew, gone over by the same hand: its even fields broken into dabs, its even line thinned and in places lost, its colours those of the shells. What is gold or silver
    leaf (`keep`: those colours) stays as it is, for the shader knows leaf by its colour"""
    s = np.asarray(im.convert('RGBA')).astype(F) / 255
    A = s[..., 3]
    c = s[..., :3]
    H, W = A.shape
    rng = np.random.default_rng(seed)
    leaf = np.zeros((H, W))
    for k in keep:
        leaf = np.maximum(leaf, 1 - step(0.06, 0.16, np.sqrt(((c - np.array(k) / 255.0) ** 2).sum(-1))))
    L = c @ LUM
    blur = lambda q, z: nd.gaussian_filter(q * A, z) / np.maximum(nd.gaussian_filter(A, z), 1e-3)
    # the pen's line is what is much darker than what lies round it, and thin
    far = blur(L, 5.0)
    line = step(0.06, 0.20, far - L) * (1 - step(0.20, 0.42, L))
    near = np.stack([blur(c[..., k], 3.0) for k in range(3)], -1)
    fill = np.clip(near * 1.06, 0, 1)
    lost = 0.30 + 0.60 * step(0.30, 0.62, noise(H, W, 19, rng))
    c = c * (1 - (line * lost)[..., None]) + fill * (line * lost)[..., None]
    m = patches(np.clip(c, 0, 1), A, 2)
    m = m * 0.62 + c * 0.38
    p = ground(m, much)
    wob = 0.80 + 0.22 * noise(H, W, 6, rng) + 0.20 * noise(H, W, 27, rng)
    hair = nd.gaussian_filter(rng.random((H, W)), (1.6, 0.9))
    hair = (hair - hair.mean()) / max(hair.std(), 1e-6)
    p = p * wob[..., None] * (1 + 0.022 * hair)[..., None] * dark
    e = nd.gaussian_gradient_magnitude(blur(L, 1.0), 1.0)
    p = p * (1 - 0.20 * step(0.03, 0.10, e))[..., None]
    p = p * (1 - leaf[..., None]) + s[..., :3] * leaf[..., None]
    return Image.fromarray(np.uint8(np.clip(np.dstack([p, A]), 0, 1) * 255 + 0.5), 'RGBA')


def trees(folder):
    return json.load(open(os.path.join(folder, 'trees.json'), encoding='utf-8'))


class Board:
    """a sheet on which several come together: what the pen drew and those that sat, each over what was there already. (0, 0) is where its foot stands: at the middle, `low`
    metres over the lower edge"""

    def __init__(b, w, h, mm, seed=1, low=0.03):
        b.w, b.h, b.mm, b.seed, b.low = w, h, mm, seed, low
        b.im = Image.new('RGBA', (int(np.ceil(w * 1000 / mm)), int(np.ceil(h * 1000 / mm))), (0, 0, 0, 0))

    def pen(b, draw, keep=(), **how):
        from mural_pen import Fig
        b.seed += 1
        f = Fig(b.w, b.h, b.mm, b.seed)
        f.push(0, b.low)
        draw(f)
        b.im.alpha_composite(roughen(f.done(), b.seed, keep=keep, **how))
        return b

    def lay(b, q, x=0.0, y=0.0, flip=False):
        im, fx, fy, mm = q
        assert abs(mm - b.mm) < 1e-6, (mm, b.mm)
        if flip:
            im, fx = im.transpose(Image.FLIP_LEFT_RIGHT), im.width * mm / 1000 - fx
        X, Y = round((b.w / 2 + x - fx) * 1000 / mm), round(b.im.height - (y + b.low - fy) * 1000 / mm - im.height)
        o = Image.new('RGBA', b.im.size, (0, 0, 0, 0))
        o.paste(im, (X, Y))
        b.im.alpha_composite(o)
        return b

    def cut(b):
        """-> as `sat` gives it"""
        s = np.asarray(b.im).astype(F) / 255
        A = s[..., 3]
        ys, xs = np.nonzero(A > 0.01)
        y0, y1, x0, x1 = max(ys.min() - 3, 0), min(ys.max() + 4, A.shape[0]), max(xs.min() - 3, 0), min(xs.max() + 4, A.shape[1])
        s = s[y0:y1, x0:x1]
        near = nd.distance_transform_edt(s[..., 3] < 0.30, return_distances=False, return_indices=True)      # (the colour goes on beyond the edge)
        s = np.dstack([s[..., :3][near[0], near[1]], s[..., 3]])
        m = b.mm / 1000
        return Image.fromarray(np.uint8(np.clip(s, 0, 1) * 255 + 0.5), 'RGBA'), b.w / 2 - x0 * m, (y1 - A.shape[0]) * m + b.low, b.mm
