"""The roof of the amber house at the end of the teal garden (cd_baradari.gd): the library's glazed scales (roof.tile.zsolnay.fine: turquoise with a yellow one here and there) with their
two glazes exchanged, so that it is yellow with a turquoise one here and there. Writes data/art/tl_amber/{albedo,normal}.jpg.
Run from here: python3 make_amber.py"""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', '..', '..', 'core', 'materials', 'library', 'roof.tile.zsolnay.fine')
OUT = os.path.join(HERE, '..', 'data', 'art', 'tl_amber')
N = 768


def lin(x):
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4)


def srgb(x):
    x = np.clip(x, 0, 1)
    return np.where(x <= 0.0031308, x * 12.92, 1.055 * x ** (1 / 2.4) - 0.055)


M1 = np.array([[0.4122214708, 0.5363325363, 0.0514459929], [0.2119034982, 0.6806995451, 0.1073969566], [0.0883024619, 0.2817188376, 0.6299787005]])
M2 = np.array([[0.2104542553, 0.7936177850, -0.0040720468], [1.9779984951, -2.4285922050, 0.4505937099], [0.0259040371, 0.7827717662, -0.8086757660]])


def main():
    im = Image.open(os.path.join(SRC, 'albedo.jpg')).convert('RGB').resize((N, N), Image.LANCZOS)
    a = lin(np.asarray(im, dtype=np.float64) / 255.0)
    lab = np.cbrt(a @ M1.T) @ M2.T
    L, A, B = lab[..., 0], lab[..., 1], lab[..., 2]
    C = np.hypot(A, B)
    yellow = 1 / (1 + np.exp(-(A * np.cos(np.radians(70)) + B * np.sin(np.radians(70))) / 0.012))      # 1 where a scale is yellow, 0 where it is turquoise
    # the turquoise ones: amber, honey and brown, by how light they were; the yellow ones: turquoise
    t = np.clip((L - 0.30) / 0.45, 0, 1)
    La = L * 1.19 + 0.045 * t      # (a yellow is a brown when it is no lighter than a green)
    Ca = np.minimum(C * 1.42 + 0.030, 0.168) * np.clip(L / 0.32, 0, 1)
    Ha = np.radians(58 + 24 * t)
    Lt = L * 0.80
    Ct = np.minimum(C * 0.85, 0.100)
    Ht = np.radians(196)
    L2 = La * (1 - yellow) + Lt * yellow
    A2 = Ca * np.cos(Ha) * (1 - yellow) + Ct * np.cos(Ht) * yellow
    B2 = Ca * np.sin(Ha) * (1 - yellow) + Ct * np.sin(Ht) * yellow
    out = np.stack([L2, A2, B2], -1) @ np.linalg.inv(M2).T
    out = srgb((out ** 3) @ np.linalg.inv(M1).T)
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray((out * 255 + 0.5).astype(np.uint8)).save(os.path.join(OUT, 'albedo.jpg'), quality=88)
    n = np.asarray(Image.open(os.path.join(SRC, 'normal.jpg')).convert('RGB').resize((N, N), Image.LANCZOS), dtype=np.float64) / 127.5 - 1.0
    n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)
    Image.fromarray(((n + 1) * 127.5 + 0.5).astype(np.uint8)).save(os.path.join(OUT, 'normal.jpg'), quality=88)
    for f in ('albedo.jpg', 'normal.jpg'):
        print(f, os.path.getsize(os.path.join(OUT, f)))


main()
