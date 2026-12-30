"""The chart on the library's great table: the country about Erehwon as the scale model has it, drawn with a pen on a hide.

Reads   what make_realm.py reads (the scale model's heights, waters, rivers and towns, 2 km a sample)
Writes  godot/citadel/data/art/pi_realm.jpg

    cd godot/citadel/tools && python make_chart.py            (~15 s; numpy, scipy, PIL)

North is up. No word on it: the ushers say that whoever needs the names has no business with the chart.
"""
import json
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd

import make_realm as R

W, H = 2048, 1408
WIDE = 236.0                         # points of the model from the left edge to the right one
K = W / WIDE
MID = R.MID + np.array([4.0, 2.0])


def noise(rng, h, w, cell, octaves=4):
    out = np.zeros((h, w))
    a, s = 1.0, 0.0
    for _ in range(octaves):
        g = rng.random((int(h / cell) + 3, int(w / cell) + 3))
        out += a * nd.zoom(g, cell, order=3)[:h, :w]
        s += a
        a *= 0.5
        cell = max(2, cell // 2)
    return out / s


def main():
    rng = np.random.default_rng(417)
    h, w, ins, off = R.load()
    # what lies under the sheet, a sample for every point of it
    yy, xx = np.mgrid[0:H, 0:W]
    px = (xx - W / 2) / K + MID[0] - off[0]
    py = (yy - H / 2) / K + MID[1] - off[1]
    at = [py, px]
    hh = nd.map_coordinates(nd.gaussian_filter(h, 0.7), at, order=3, mode='nearest')
    ww = nd.map_coordinates(nd.gaussian_filter(w.astype(float), 0.55), at, order=1, mode='nearest')
    land = ww < 0.42

    # the hide: a little fire in it, darker to the edges, where it has been rolled and held
    n1 = noise(rng, H, W, 256, 6)
    n2 = noise(rng, H, W, 48, 4)
    edge = np.minimum(np.minimum(xx, W - 1 - xx), np.minimum(yy, H - 1 - yy)) / 170.0
    age = np.clip(1.0 - edge, 0, 1) ** 2.2
    base = np.array([205.0, 184.0, 142.0])
    img = base[None, None, :] * (0.90 + 0.17 * n1 + 0.08 * (n2 - 0.5))[:, :, None]
    img *= 1.0 - np.array([0.20, 0.27, 0.36])[None, None, :] * (age * (0.7 + 0.6 * n2))[:, :, None]
    for j in range(3):      # where it was folded
        x0 = W * (j + 1) / 4 + 3 * np.sin(yy[:, 0] / 90.0 + j)
        d = np.abs(xx - x0[:, None])
        img *= (1.0 - 0.10 * np.exp(-(d / 2.0) ** 2) - 0.05 * np.exp(-(d / 16.0) ** 2))[:, :, None]
        img += (16 * np.exp(-((d - 4.0) / 2.0) ** 2))[:, :, None]

    # washes: green in the low land, ochre above it, umber, and the bare hide for the snow
    stops = [(-2400, (112, 128, 88)), (-1100, (120, 137, 92)), (-450, (152, 156, 104)), (200, (186, 164, 100)), (1000, (190, 142, 84)), (2000, (160, 106, 72)), (3000, (142, 98, 80)), (3900, (214, 200, 172))]
    tone = np.stack([np.interp(hh, [s[0] for s in stops], [s[1][c] for s in stops]) for c in range(3)], axis=-1)
    lay = np.clip(0.50 + 0.45 * (n2 - 0.5) + 0.25 * (n1 - 0.5), 0, 1) * land
    img = img * (1 - 0.62 * lay[:, :, None]) + 0.62 * lay[:, :, None] * img * tone / base[None, None, :]

    # light from the north-west, as every draughtsman has it
    gy, gx = np.gradient(nd.gaussian_filter(hh, 1.6), 1.0 / K)
    m = np.hypot(gx, gy)
    shade = (-gx * 0.7 - gy * 0.7) / 420.0
    img *= (1.0 + np.clip(shade, -0.34, 0.16) * land)[:, :, None]
    img = np.clip(img, 0, 255)

    sheet = Image.fromarray(img.astype(np.uint8)).resize((W * 2, H * 2), Image.BICUBIC)
    d = ImageDraw.Draw(sheet, 'RGBA')
    INK = (52, 34, 22)

    # hachures: short strokes down the slope, thicker the steeper it is
    step = 11
    for j in range(0, H, step):
        for i in range(0, W, step):
            x = i + rng.random() * step
            y = j + rng.random() * step
            a, b = min(H - 1, int(y)), min(W - 1, int(x))
            s = m[a, b]
            if not land[a, b] or s < 75 or rng.random() > min(1.0, s / 420.0) * 0.95:
                continue
            ux, uy = -gx[a, b] / s, -gy[a, b] / s
            l = 5.0 + 9.0 * min(1.0, s / 700.0)
            dark = 1.0 if (gx[a, b] * 0.7 + gy[a, b] * 0.7) > 0 else 0.62      # (the side that lies in the shadow)
            x1, y1 = x + ux * l, y + uy * l
            bend = (rng.random() - 0.5) * 0.35
            xm, ym = (x + x1) / 2 - uy * bend * l, (y + y1) / 2 + ux * bend * l
            q = (int(60 + 130 * min(1.0, s / 520.0)) * dark)
            d.line([(2 * x, 2 * y), (2 * xm, 2 * ym), (2 * x1, 2 * y1)], fill=INK + (int(q),), width=3 if s > 330 else 2)

    # the waters: a wash of indigo, darker along the shore, and lines that go round in it
    dist = nd.distance_transform_edt(~land)
    blue = np.array([58, 86, 104], float)
    a = np.where(land, 0.0, 0.50 + 0.30 * np.exp(-dist / 7.0) + 0.16 * (n2 - 0.5))
    for r, k in ((5.0, 0.34), (11.0, 0.26), (19.0, 0.18), (29.0, 0.11)):
        a += np.where(land, 0.0, k * np.exp(-((dist - r) / 1.1) ** 2))
    veil = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).resize(sheet.size, Image.BICUBIC)
    sheet.paste(Image.new('RGB', sheet.size, tuple(int(c) for c in blue)), (0, 0), veil)
    shore = land ^ nd.binary_erosion(land, iterations=1)
    veil = Image.fromarray((nd.gaussian_filter(shore.astype(float), 0.6).clip(0, 1) * 230).astype(np.uint8)).resize(sheet.size, Image.BICUBIC)
    sheet.paste(Image.new('RGB', sheet.size, INK), (0, 0), veil)
    d = ImageDraw.Draw(sheet, 'RGBA')

    def pt(x, y):
        return (2 * ((x - MID[0]) * K + W / 2), 2 * ((y - MID[1]) * K + H / 2))

    # rivers: two banks and the water between them, as wide as they carry
    for f in ('rivers.json', 'outlets.json'):
        for q in json.load(open(os.path.join(R.MODEL, f), encoding='utf-8')):
            Q = np.array(q['px'], float)
            for _ in range(4):      # (the model steps from point to point; a river does not)
                Q[1:-1] = Q[1:-1] * 0.5 + (Q[:-2] + Q[2:]) * 0.25
            P = [pt(p[0], p[1]) for p in Q]
            if len(P) < 2 or not any(0 < p[0] < 2 * W and 0 < p[1] < 2 * H for p in P):
                continue
            flow = max(q.get('q_m3s') or [400.0])
            if f == 'outlets.json' and 'rewhon' not in q.get('name', '') or not q.get('perennial', True):
                continue
            big = float(np.clip(1.6 + flow ** 0.5 / 9.0, 2.0, 10.0))
            d.line(P, fill=INK + (200,), width=int(big * 1.5) + 3, joint='curve')
            d.line(P, fill=(74, 104, 120, 255), width=max(2, int(big * 1.5) - 1), joint='curve')

    # lines from the one place everything is measured from: red lead, and a point of gold there
    E = None
    towns = json.load(open(os.path.join(R.SPHERE, 'towns.json'), encoding='utf-8'))['towns']
    spots = []
    for q in towns:
        x, y = q['pin_px']
        if q['kind'] == 'lake-town':
            continue
        p = pt(x, y)
        if 40 < p[0] < 2 * W - 40 and 40 < p[1] < 2 * H - 40:
            spots.append((q.get('name', ''), q.get('kind', ''), p))
            if q['name'] == 'Erehwon':
                E = p
    if E is not None:
        for j in range(16):
            t = np.pi * j / 8.0
            c, s = np.cos(t), np.sin(t)
            d.line([(E[0] + c * 40, E[1] + s * 40), (E[0] + c * 6000, E[1] + s * 6000)], fill=(134, 40, 24, 88 if j % 2 == 0 else 44), width=3 if j % 2 == 0 else 2)
    for name, kind, p in spots:      # a town is a little house with a red roof, a city three of them
        n = 3 if 'cit' in str(kind) else 1
        for i in range(n):
            x = p[0] + (i - (n - 1) / 2) * 26
            y = p[1] - (8 if i == 1 and n == 3 else 0)
            t = 1.3 if i == 1 and n == 3 else 1.0
            d.rectangle([x - 9 * t, y - 14 * t, x + 9 * t, y], fill=(226, 208, 168, 255), outline=INK + (255,), width=3)
            d.polygon([(x - 12 * t, y - 14 * t), (x, y - 27 * t), (x + 12 * t, y - 14 * t)], fill=(150, 44, 28, 255), outline=INK + (255,))
        x0 = p[0] + 16 * n + 10
        for i in range(3 + len(name) % 4):      # and beside it a scrawl: that is its name, in a hand nobody reads
            d.arc([x0 + 13 * i, p[1] - 17, x0 + 13 * i + 14, p[1] - 5], 200 if i % 2 else 20, 380 if i % 2 else 190, fill=INK + (210,), width=3)

    # the frame, and along two sides of it the days' marches, black and bare in turn
    M = 74
    for g, wd in ((M, 7), (M + 13, 2), (M + 46, 2), (M + 52, 4)):
        d.rectangle([g, g, 2 * W - g, 2 * H - g], outline=INK + (235,), width=wd)
    n = 44
    for i in range(0, n, 2):
        x0 = M + 46 + (2 * W - 2 * M - 92) * i / n
        x1 = M + 46 + (2 * W - 2 * M - 92) * (i + 1) / n
        for y in (M + 20, 2 * H - M - 40):
            d.rectangle([x0, y, x1, y + 20], fill=INK + (225,))
    n = 30
    for i in range(0, n, 2):
        y0 = M + 46 + (2 * H - 2 * M - 92) * i / n
        y1 = M + 46 + (2 * H - 2 * M - 92) * (i + 1) / n
        for x in (M + 20, 2 * W - M - 40):
            d.rectangle([x, y0, x + 20, y1], fill=(134, 40, 24, 225))

    out = np.asarray(sheet.resize((W, H), Image.LANCZOS)).astype(float)
    # and what has been done to it: a cup, a thumb, thirty years of sleeves
    for x, y, r in ((1540, 1010, 52), (1586, 1048, 52)):
        q = np.hypot(xx - x, yy - y)
        ring = np.exp(-((q - r) / 3.0) ** 2) * (0.35 + 0.65 * n2)
        out *= 1.0 - np.array([0.20, 0.28, 0.40])[None, None, :] * ring[:, :, None]
    worn = np.exp(-(((xx - W * 0.5) / 700.0) ** 2 + ((yy - H * 0.93) / 170.0) ** 2)) * (0.4 + 0.6 * n2)
    out = out * (1 - 0.22 * worn[:, :, None]) + 0.22 * worn[:, :, None] * np.array([206, 188, 150])
    p = os.path.join(R.OUT, 'art', 'pi_realm.jpg')
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(p, quality=93)
    print('pi_realm.jpg %d x %d, %d towns on it, %d KB' % (W, H, len(spots), os.path.getsize(p) // 1024))


if __name__ == '__main__':
    main()
