#!/usr/bin/env python3
"""The pale place on the rock where the ninth giant stood (black_ninth/bn_z_gorge.gd): the outline of one of the eight, taken off the sculpture itself
(tex/sculpt/giant0.bin.gz, seen from the front), its edge gone soft, and three hundred years of rain run down it from the ledges above.
  python3 make_ghost.py      writes tex/ghost.png (512 x 1024, colour and how much of it)"""
import gzip
import json
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
TEX = os.path.join(HERE, '..', 'tex')
W, H = 512, 1024
X0, X1, Y0, Y1 = -0.55, 0.55, -0.10, 2.10      # what the picture shows, in the figure's metres


def figure(name):
    b = gzip.open(os.path.join(TEX, 'sculpt', name + '.bin.gz'), 'rb').read()
    e = b.index(b'\n')
    head = json.loads(b[:e])
    at = e + 1
    at += (4 - at % 4) % 4
    _, nv, nt = head['shells'][0]
    v = np.frombuffer(b, '<f4', nv * 3, at).reshape(-1, 3)
    at += nv * (12 + 12 + 8)
    return v, np.frombuffer(b, '<i4', nt * 3, at).reshape(-1, 3)


def noise(w, h, sx, sy, seed):
    g = np.random.default_rng(seed).random((max(2, h // sy + 2), max(2, w // sx + 2)))
    im = Image.fromarray((g * 255).astype(np.uint8)).resize((w + 2 * sx, h + 2 * sy), Image.BICUBIC)
    return np.asarray(im, np.float32)[sy:sy + h, sx:sx + w] / 255.0


def main():
    v, t = figure('giant0')
    k = 2
    im = Image.new('L', (W * k, H * k), 0)
    d = ImageDraw.Draw(im)
    px = (v[:, 0] - X0) / (X1 - X0) * W * k
    py = (Y1 - v[:, 1]) / (Y1 - Y0) * H * k
    for a, b, c in t:
        d.polygon([(px[a], py[a]), (px[b], py[b]), (px[c], py[c])], fill=255)
    m = np.asarray(im.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(5)), np.float32) / 255.0
    # its edge has been eaten here and there, and what was dry under him has gone dark at the ledges
    m = np.clip((m - 0.5 + 0.55 * (noise(W, H, 26, 26, 3) - 0.5) + 0.30 * (noise(W, H, 9, 9, 4) - 0.5)) * 3.2 + 0.5, 0, 1)
    run = noise(W, H, 7, 210, 7) * 0.6 + noise(W, H, 19, 340, 8) * 0.4
    y = np.linspace(0, 1, H, dtype=np.float32)[:, None]
    a = m * np.clip(0.80 - 0.95 * np.clip(run - 0.52, 0, 1) * (0.6 + 0.8 * y) - 0.22 * noise(W, H, 60, 60, 9), 0.0, 1.0)
    a *= np.clip((1.0 - y) * 14.0, 0, 1)
    tone = 0.90 + 0.20 * (noise(W, H, 40, 90, 11) - 0.5) + 0.10 * (noise(W, H, 5, 5, 12) - 0.5)
    rgb = np.stack([tone * q for q in (212, 204, 190)], -1)
    # round him the rock is black: lamps stood here for nine hundred years, and he was in the way of the smoke
    wide = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(34)), np.float32) / 255.0
    near = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9)), np.float32) / 255.0
    soot = np.clip(1.9 * wide + 0.5 * near, 0, 1) * (1.0 - m) * np.clip(0.95 - 0.55 * noise(W, H, 34, 70, 21), 0, 1)
    soot *= np.clip((1.0 - y) * 9.0, 0, 1)
    ex = np.clip(np.minimum(np.linspace(0, 1, W, dtype=np.float32), np.linspace(1, 0, W, dtype=np.float32)) * 9.0, 0, 1)[None, :]
    soot *= ex * np.clip(y * 12.0, 0, 1)
    al = a + soot * (1.0 - a)
    dark = np.stack([np.full_like(soot, q) for q in (26, 22, 20)], -1)
    rgb = (rgb * a[..., None] + dark * (soot * (1.0 - a))[..., None]) / np.maximum(al, 1e-3)[..., None]
    out = np.concatenate([np.clip(rgb, 0, 255), (al * 255)[..., None]], -1).astype(np.uint8)
    Image.fromarray(out, 'RGBA').save(os.path.join(TEX, 'ghost.png'), optimize=True)
    print('ghost.png', out.shape, 'covers %.2f' % float((a > 0.2).mean()))


if __name__ == '__main__':
    main()
