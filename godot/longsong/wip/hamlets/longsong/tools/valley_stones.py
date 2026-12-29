#!/usr/bin/env python3
"""The sixteen stones of the valley underfoot (ls_roads.gd), as one picture of sixteen fields and one of their grain:
godot/longsong/data/valley_stones.jpg and valley_stones_n.jpg, 512 pixels a field, in the order of LANDS.

    python3 godot/longsong/tools/valley_stones.py

Each is a set of core/materials/library, made half as large, brought to its own tint and to its own lightness: beside one
another they have to be sixteen stones, and none of them may shout."""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.realpath(__file__))
ROOT = HERE
while not os.path.isdir(os.path.join(ROOT, 'core', 'materials')):
    ROOT = os.path.dirname(ROOT)
    if ROOT == '/':
        ROOT = '/home/user/krator-master'
        break
LIB = os.path.join(ROOT, 'core', 'materials', 'library')
OUT = os.environ.get('OUT', os.path.join(os.path.dirname(HERE), 'data'))
# whose, the set, what colour it is on average (sRGB), how much of its own colour play it keeps, how much of its light and dark
LANDS = [
    ('', 'stone.chiselled', 'bdb8ac', 0.5, 0.9),
    ('jang', 'rock.granite.tor.b', '83888f', 0.4, 0.55),
    ('shingkha', 'stone.tuff.hewn', 'ae9364', 0.6, 0.7),
    ('serpo', 'stone.travertine', 'c49a4e', 0.6, 0.8),
    ('shar', 'stone.soapstone', '76837f', 0.5, 0.55),
    ('nub', 'stone.basalt.polished', '6b6560', 0.4, 0.8),
    ('lho', 'rock.schist.emerald', '6b8571', 0.45, 0.38),
    ('tsomo', 'stone.marble.black', '363a41', 0.4, 0.7),
    ('nyima', 'rock.gneiss.banded', '7d6856', 0.6, 0.40),
    ('dzoling', 'stone.alabaster', 'cbbd9c', 0.5, 0.8),
    ('ngonpo', 'stone.travertine', 'd3d6d0', 0.3, 0.5),
    ('drokri', 'stone.tuff.polished', 'a9785a', 0.6, 0.9),
    ('dongkar', 'stone.marble.calacatta', 'dedbd3', 0.4, 0.8),
    ('ribo', 'rock.granite.shell', '9a6a5c', 0.5, 0.65),
    ('chumig', 'stone.nephrite', '8aa598', 0.6, 0.8),
    ('darling', 'rock.rock_face', '6a6556', 0.5, 0.7),
]


def lin(c):
    c = np.asarray(c, np.float32) / 255.0
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def field(name, tint, own, light):
    im = Image.open(os.path.join(LIB, name, 'albedo.jpg')).convert('RGB')
    a = lin(np.asarray(im))
    h, w = a.shape[:2]
    a = a.reshape(512, h // 512, 512, w // 512, 3).mean((1, 3)) if h >= 512 else a
    m = a.mean((0, 1))
    y = a @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    g = y / y.mean()                                  # its light and dark
    hue = (a / np.maximum(y[..., None], 1e-4)) / (m / y.mean())      # its own play of colour
    want = lin([int(tint[i:i + 2], 16) for i in (0, 2, 4)])
    o = want * (g[..., None] ** light) * (hue ** own)
    o *= want.mean() / o.mean()
    return (srgb(o) * 255 + 0.5).astype(np.uint8)


def grain(name):
    n = np.asarray(Image.open(os.path.join(LIB, name, 'normal.jpg')).convert('RGB'), np.float32) / 127.5 - 1.0
    h, w = n.shape[:2]
    n = n.reshape(512, h // 512, 512, w // 512, 3).mean((1, 3))
    n /= np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-4)
    return ((n + 1.0) * 127.5 + 0.5).astype(np.uint8)


def main():
    a = np.zeros((2048, 2048, 3), np.uint8)
    b = np.zeros((2048, 2048, 3), np.uint8)
    for i, (_who, name, tint, own, light) in enumerate(LANDS):
        y, x = 512 * (i // 4), 512 * (i % 4)
        a[y:y + 512, x:x + 512] = field(name, tint, own, light)
        b[y:y + 512, x:x + 512] = grain(name)
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(a).save(os.path.join(OUT, 'valley_stones.jpg'), quality=90, subsampling=0)
    Image.fromarray(b).save(os.path.join(OUT, 'valley_stones_n.jpg'), quality=90, subsampling=0)
    for f in ('valley_stones.jpg', 'valley_stones_n.jpg'):
        print(f, os.path.getsize(os.path.join(OUT, f)) // 1024, 'KB')


if __name__ == '__main__':
    main()
