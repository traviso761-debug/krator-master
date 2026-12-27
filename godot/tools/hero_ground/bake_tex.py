"""The surfaces, all brought to one palette: a scan keeps its light and dark and a share of its own colour, the rest is
this place's (pale banded gneiss, sage turf, straw, dun earth). Slow brightness drifts are taken out so the tile does not
show. The scans and their licences: the README beside the bakes. Out: godot/data/hero/ground/tex/*.webp, colour + height and normal + roughness + occlusion.

    HERO_SCANS=<folder of Poly Haven downloads> python bake_tex.py [name...]
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

import land

PH = os.environ.get('HERO_SCANS', '')
LIB = os.path.join(land.REPO, 'core', 'materials', 'library')
TEX = os.path.join(land.OUT, 'tex')


def hexes(*h):
    return [np.array([int(q[i:i + 2], 16) / 255 for i in (0, 2, 4)]) for q in h]


def lin(c):
    c = np.asarray(c, np.float64)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


LUM = np.array([0.2126, 0.7152, 0.0722])
# name: source, size, palette dark / mid / light, share of its own colour kept, contrast, tile in metres
SURF = {
    'turf': ('ph:grass_ground', 2048, ('39351f', '807a55', 'c2b688'), .45, 1.20),
    'thatch': ('ph:withered_grass', 2048, ('3d3122', '98845c', 'e2d1a3'), .25, 1.20),
    'path': ('ph:rocky_trail', 2048, ('4a3d30', '94826a', 'd2c3a8'), .20, 1.10),
    'gravel': ('ph:rocks_ground_01', 2048, ('423c34', '948c7f', 'd8d0c1'), .22, 1.05),
    'moss': ('lib:ground.turf.native', 2048, ('33371f', '747c57', 'b9bb8e'), .35, 1.05),
    'fines': ('ph:grass_path_3', 2048, ('443829', '8d7d63', 'cabb9c'), .18, 1.10),
    'blocks': ('ph:marble_cliff_03', 2048, ('453f39', '968d80', 'cfc6b6'), .20, .95),
    'gneiss': ('lib:rock.gneiss.banded', 2048, ('45433f', '8f887d', 'cdc3b4'), .42, .95),
    'crag': ('ph:aerial_rocks_02', 2048, ('3f3f2c', '86806a', 'c6bfae'), .34, .95),
}


def load(src, size):
    kind, name = src.split(':')
    if kind == 'lib':
        d = os.path.join(LIB, name)
        im = lambda f, m: np.asarray(Image.open(os.path.join(d, f)).convert(m).resize((size, size), Image.LANCZOS)) / 255.0
        c, n, r = im('albedo.jpg', 'RGB'), im('normal.jpg', 'RGB'), im('roughness.png', 'L')
        # no height map in the library: integrate the normals (Frankot-Chellappa)
        gx, gy = -(n[..., 0] * 2 - 1), (n[..., 1] * 2 - 1)
        fx, fy = np.meshgrid(np.fft.fftfreq(size), np.fft.fftfreq(size))
        den = fx ** 2 + fy ** 2
        den[0, 0] = 1
        h = np.real(np.fft.ifft2((-1j * fx * np.fft.fft2(gx) - 1j * fy * np.fft.fft2(gy)) / den))
        ao = None
    else:
        d = os.path.join(PH, name)
        t = os.path.join(d, 'textures')
        f = lambda k: os.path.join(t, [q for q in os.listdir(t) if k in q][0])
        im = lambda p, m: np.asarray(Image.open(p).convert(m).resize((size, size), Image.LANCZOS)) / 255.0
        c, n = im(f('_diff_'), 'RGB'), im(f('_nor_gl_'), 'RGB')
        if any('_arm_' in q for q in os.listdir(t)):
            arm = im(f('_arm_'), 'RGB')
            r, ao = arm[..., 1], arm[..., 0]
        else:
            r, ao = im(f('_rough_'), 'L'), None
        q = [x for x in os.listdir(d) if x.startswith('disp')]
        if q:
            h = np.asarray(Image.open(os.path.join(d, q[0])).resize((size, size), Image.BICUBIC)).astype(np.float64)
            h = h if h.ndim == 2 else h[..., 0]
        else:
            h = c @ LUM
    h = h - ndimage.gaussian_filter(h, size / 5, mode='wrap')
    lo, hi = np.percentile(h, (1, 99))
    h = np.clip((h - lo) / (hi - lo), 0, 1)
    if ao is None:
        ao = np.clip(1 - 1.6 * np.maximum(0, ndimage.gaussian_filter(h, size / 90, mode='wrap') - h), 0, 1)
    return c, n, r, ao, h


def regrade(c, pal, keep, con):
    """palette by brightness, times a share of the scan's own hue"""
    L = lin(c)
    y = np.maximum(L @ LUM, 1e-4)
    size = y.shape[0]
    slow = np.exp(ndimage.gaussian_filter(np.log(y), size / 9, mode='wrap'))
    z = np.log(y / slow ** 0.85)
    z = (z - z.mean()) / z.std()
    t = np.clip(0.5 + z * 0.24 * con, 0, 1)
    d, m, h = [lin(q) for q in hexes(*pal)]
    t = t[..., None]
    p = np.where(t < 0.5, d + (m - d) * np.clip(t * 2, 0, 1), m + (h - m) * np.clip(t * 2 - 1, 0, 1))
    ch = L / y[..., None]
    cm = (ch * y[..., None]).mean((0, 1)) / y.mean()
    p = p * (1 + (ch / cm - 1) * keep)
    return srgb(p)


def build(name):
    src, size, pal, keep, con = SURF[name]
    c, n, r, ao, h = load(src, size)
    out = regrade(c, pal, keep, con)
    a = np.dstack([out, h])
    b = np.dstack([n[..., 0], n[..., 1], np.clip(r, 0.35, 1), ao])
    os.makedirs(TEX, exist_ok=True)
    s = 0
    for q, k, ql in ((a, 'c', 86), (b, 'n', 90)):
        p = os.path.join(TEX, '%s_%s.webp' % (name, k))
        Image.fromarray(np.round(np.clip(q, 0, 1) * 255).astype(np.uint8), 'RGBA').save(p, quality=ql, method=6, exact=True, alpha_quality=75)
        s += os.path.getsize(p)
    print(name, size, s, 'mean', np.round(out.mean((0, 1)) * 255).astype(int), flush=True)
    return out


if __name__ == '__main__':
    for k in (sys.argv[1:] or SURF):
        build(k)
