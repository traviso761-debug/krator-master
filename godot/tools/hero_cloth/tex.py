"""tex: the hero's few textures, as <out>/<name>.webp

wool, twill, hide   from Krator's material library: normal in red and green, the surface's own light and dark in blue, roughness in alpha
band                a tablet-woven trim, drawn thread by thread: orange ground, ivory lozenges, dark edges (colour; height in alpha)
round               a tapestry roundel for the skirt, the same way (colour; its edge in alpha)
face                the MakeHuman skin map (CC0) kept as light and dark, with its own cast
pores               skin's fine relief: the lines that join pores, and the pores (made here: the library has no human skin close up)

python tex.py <repo root> <body.glb> <out folder>
"""
import io
import json
import os
import struct
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree


def lin(a):
    return np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)


def srgb(a):
    a = np.clip(a, 0, 1); return np.where(a <= .0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - .055)


def save(a, path, q=92):
    a = (np.clip(a, 0, 1) * 255 + .5).astype('u1'); Image.fromarray(a, 'RGBA' if a.shape[2] == 4 else 'RGB').save(path, 'WEBP', quality=q, method=6, exact=True, alpha_quality=95); print(os.path.basename(path), a.shape, os.path.getsize(path) // 1024, 'KB')


def scan(d, size):
    f = lambda n: next(os.path.join(d, n + e) for e in ('.png', '.jpg') if os.path.exists(os.path.join(d, n + e)))
    o = lambda n, m: np.asarray(Image.open(f(n)).convert(m).resize((size, size), Image.LANCZOS), 'f4') / 255
    c, n, r = lin(o('albedo', 'RGB')).mean(2), o('normal', 'RGB'), o('roughness', 'L'); g = gaussian_filter(c, size / 9, mode='wrap'); c = c / g * .5
    return np.dstack([n[..., 0], n[..., 1], np.clip(c, 0, 1), r])


def relief(h, k):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k; n = np.dstack([-gx, gy, np.ones_like(h)]); return n / np.linalg.norm(n, axis=2, keepdims=True)


def band(path, px=12):
    """40 threads across, 64 along; each a little rounded, leaning as tablet weave leans, one way then the other"""
    W, L = 40, 64; m = np.zeros((L, W), 'i4'); y, x = np.mgrid[0:L, 0:W]; cx = (W - 1) / 2
    m[:] = 0; m[:, :3] = 2; m[:, -3:] = 2; m[:, 3:5] = 1; m[:, -5:-3] = 1                            # dark edge, an ivory line
    d = np.abs(x - cx) + np.abs((y % 32) - 15.5); m[(d < 13.5) & (d >= 10.5)] = 1; m[(d < 6.5)] = 1; m[(d < 3.5)] = 2      # lozenges, each with an eye
    e = np.abs(x - cx) + np.abs(((y + 16) % 32) - 15.5); side = np.minimum(np.abs(x - 8), np.abs(x - (W - 9))) + np.abs(((y + 16) % 32) - 15.5); m[side < 3.2] = 2; m[(side < 5.2) & (side >= 4)] = 1
    pal = lin(np.array([[214, 104, 38], [226, 208, 172], [52, 28, 20]], 'f8') / 255); r = np.random.RandomState(4); H, B = L * px, W * px
    Y, X = np.mgrid[0:H, 0:B]; lean = np.where((X // px) % 2 == 0, 1, -1) * .55; yy = Y + ((X % px) - px / 2) * lean; ty = np.floor(yy / px).astype(int) % L; tx = X // px
    u = (X % px + .5) / px * 2 - 1; v = ((yy / px) % 1) * 2 - 1; h = np.sqrt(np.clip(1 - u * u * .9, 0, 1)) * (.62 + .38 * np.sqrt(np.clip(1 - v * v * .85, 0, 1)))
    c = pal[m[ty, tx]] * (.80 + .34 * r.rand(L, W)[ty, tx])[..., None]; fib = gaussian_filter(r.rand(H, B), (1.6, .5), mode='wrap'); fib = (fib - fib.mean()) / fib.std(); c = c * (.55 + .45 * h)[..., None] * (1 + .07 * fib)[..., None]
    save(np.dstack([srgb(c), np.clip(h + .05 * fib, 0, 1)]), path, 94)


def roundel(path, n=84, px=6):
    """the tapestry patch on a tunica's skirt: rings, a running wave, an eight-pointed star of two squares, woven a thread at a time"""
    y, x = np.mgrid[0:n, 0:n]; c = (n - 1) / 2; X, Y = (x - c) / c, (y - c) / c; r = np.hypot(X, Y); th = np.arctan2(Y, X); m = np.full((n, n), 0)
    m[r > .93] = 2; m[(r <= .93) & (r > .86)] = 1; ring = (r <= .86) & (r > .62); m[ring] = 2; wave = np.abs(r - .74 - .055 * np.sin(th * 12)) < .030; m[ring & wave] = 1; m[ring & ~wave & (np.abs(r - .74 + .055 * np.sin(th * 12)) < .022)] = 0; m[(r <= .62) & (r > .565)] = 1
    q = np.maximum(np.abs(X), np.abs(Y)); d = (np.abs(X) + np.abs(Y)) / np.sqrt(2); star = np.minimum(q, d); m[(r <= .565)] = 0; m[star < .355] = 1; m[star < .300] = 2; m[np.maximum(q, d) < .235] = 0; m[r < .105] = 1; m[r < .055] = 2
    pal = lin(np.array([[205, 98, 36], [222, 203, 166], [48, 27, 22]], 'f8') / 255); g = np.random.RandomState(6); N = n * px; J, I = np.mgrid[0:N, 0:N]; ty, tx = J // px, I // px
    u = (I % px + .5) / px * 2 - 1; v = (J % px + .5) / px * 2 - 1; h = np.sqrt(np.clip(1 - v * v * .9, 0, 1)) * (.70 + .30 * np.sqrt(np.clip(1 - u * u * .8, 0, 1))); col = pal[m[ty, tx]] * (.80 + .36 * g.rand(n, n)[ty, tx])[..., None] * (.55 + .45 * h)[..., None]
    R = np.hypot((I - N / 2 + .5) / (N / 2), (J - N / 2 + .5) / (N / 2)); a = np.clip((1.0 - R) / .02, 0, 1); save(np.dstack([srgb(col), a]), path, 94)


def pores(path, n=1024):
    r = np.random.RandomState(8); g = 96; p = (np.stack(np.meshgrid(np.arange(g), np.arange(g)), -1).reshape(-1, 2) + r.rand(g * g, 2)) / g; t = np.concatenate([p + [i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)])
    t = t[((t > -.1) & (t < 1.1)).all(1)]; q = (np.stack(np.meshgrid(np.arange(n), np.arange(n)), -1).reshape(-1, 2) + .5) / n; w = np.stack([gaussian_filter(r.randn(n, n), 20, mode='wrap') for _ in range(2)], -1).reshape(-1, 2); q = q + w / w.std() * .0028
    d, i = cKDTree(t).query(q, k=3); f1 = (d[:, 1] - d[:, 0]).reshape(n, n) * g; line = np.exp(-(f1 / .10) ** 2); id_ = np.random.RandomState(1).rand(len(t))[i[:, 0]].reshape(n, n); corner = np.exp(-(((d[:, 2] - d[:, 0]) * g).reshape(n, n) / .16) ** 2)
    low = gaussian_filter(r.randn(n, n), 34, mode='wrap'); low /= low.std(); h = -.55 * line - 1.15 * corner * (id_ > .25) + .22 * (id_ - .5) + .05 * low; h = gaussian_filter(h, 1.0, mode='wrap'); N = relief(h, 2.2)
    save(np.dstack([N[..., 0] * .5 + .5, N[..., 1] * .5 + .5, np.clip(.72 + h * .30, 0, 1)]), path, 92)


def main(root, body, out):
    os.makedirs(out, exist_ok=True); lib = os.path.join(root, 'core/materials/library')
    for name, src in (('wool', 'cloth.wool.fulled'), ('felt', 'cloth.wool'), ('hide', 'leather.polished')):
        save(scan(os.path.join(lib, src), 1024), os.path.join(out, name + '.webp'))
    band(os.path.join(out, 'band.webp')); roundel(os.path.join(out, 'round.webp')); pores(os.path.join(out, 'pores.webp'))
    b = open(body, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); im = j['images'][0]; v = j['bufferViews'][im['bufferView']]; a = 28 + n + v.get('byteOffset', 0)
    f = lin(np.asarray(Image.open(io.BytesIO(b[a:a + v['byteLength']])).convert('RGB'), 'f4') / 255); print('face map', f.shape, 'mean', f.reshape(-1, 3).mean(0).round(3)); save(srgb(np.clip(f, 0, 1)), os.path.join(out, 'face.webp'), 93)


if __name__ == '__main__':
    main(*sys.argv[1:4])
