#!/usr/bin/env python3
"""The Shadow Abbot's table (S9): the Sultanate in relief, out of the scale model's own heights.

Reads godot/data/xanadu-sphere/{height.png,water.png,wlevel.png,polygons.png,meta.json,towns.json} and tools/scale-model/model/data/rivers.json,
writes godot/black_ninth/tex/sultanate.rel (a header of floats, then half floats: height, water's level, hollow) and godot/black_ninth/tex/sultanate.json
(towns, rivers, roads, the border), all in the table's own axes: x and z from -0.5 to 0.5 of its length and width, heights 0 to 1.

    python3 godot/black_ninth/tools/make_table.py [--sheet=<png>]
"""
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
SRC = os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere')
OUT = os.path.join(ROOT, 'godot', 'black_ninth', 'tex')
X0, Y0, X1, Y1 = 790.0, 1450.0, 1070.0, 1666.0      # what lies on the table, in the map's own pixels (2 km each)
NX, NY = 385, 297                                    # a knot every 12 mm of the table
HOLLOW = (1038.0, 1552.0)


def main():
    meta = json.load(open(os.path.join(SRC, 'meta.json'), encoding='utf-8'))
    bx = meta['box_px']
    lo, hi = meta['height']['lo'], meta['height']['hi']
    raw = np.asarray(Image.open(os.path.join(SRC, 'height.png'))).astype(np.float64) / 65535.0 * (hi - lo) + lo
    wat = np.asarray(Image.open(os.path.join(SRC, 'water.png'))).astype(np.float64) / 255.0
    pol = np.asarray(Image.open(os.path.join(SRC, 'polygons.png')))

    def grid(a, px, py):      # bilinear, at the map's pixels
        fx = np.clip(np.asarray(px) - bx[0], 0, a.shape[1] - 1.001)
        fy = np.clip(np.asarray(py) - bx[1], 0, a.shape[0] - 1.001)
        i, j = fx.astype(int), fy.astype(int)
        u, v = fx - i, fy - j
        return (a[j, i] * (1 - u) + a[j, i + 1] * u) * (1 - v) + (a[j + 1, i] * (1 - u) + a[j + 1, i + 1] * u) * v

    gx, gy = np.meshgrid(np.linspace(X0, X1, NX), np.linspace(Y0, Y1, NY))
    h = smooth(grid(raw, gx, gy), 1)
    w = grid(wat, gx, gy)
    a, b = np.percentile(h, 0.2), h.max()
    print('heights on the table: %.0f to %.0f m (lowest cell %.0f)' % (a, b, h.min()))

    def tall(q):      # a carver's hand: the plains keep their place, and whatever rises out of the high country rises two and a half times as steeply as it should
        t = np.clip((np.asarray(q, dtype=np.float64) - a) / (b - a), 0.0, 1.0) ** 0.82
        return 0.52 * t + 0.48 * t ** 3.2

    H = tall(h)
    # the map knows a mountain every two kilometres; what a knife knows of one is its ridges and its gullies. Where the country is steep or high it is cut into: ridges first
    # (each octave bent by the one before, so that no two run alike), and then rain, twenty thousand drops at a time, which joins the gullies up
    dy, dx = np.gradient(H)
    steep = smooth(np.hypot(dx, dy), 6)
    rough = np.clip((steep - 0.0035) / 0.011, 0.0, 1.0) + 0.75 * np.clip((smooth(H, 4) - 0.30) / 0.22, 0.0, 1.0)
    rough = smooth(np.clip(rough, 0.0, 1.15) * (1.0 - np.clip(smooth(w, 5) * 2.4, 0.0, 1.0)), 3)
    H = H + rough * 0.118 * (ridges(gx, gy) - 0.52)
    H = np.clip(rain(H, rough, w), 0.0, None)
    lake = tall(np.asarray(-520.0))
    # every lake at its own level; what lies under it is hollowed out a little further, so that its glass has a shore
    level = np.asarray(Image.open(os.path.join(SRC, 'wlevel.png'))).astype(np.float64) / 65535.0 * (hi - lo) + lo
    lv = tall(level[np.clip(np.round(gy - bx[1]).astype(int), 0, level.shape[0] - 1), np.clip(np.round(gx - bx[0]).astype(int), 0, level.shape[1] - 1)])
    for _ in range(4):      # (a sample that fell beside the water takes its neighbour's level)
        pad = np.pad(np.where(w > 0.5, lv, 0.0), 1)
        near = np.max([pad[1:-1, 1:-1], pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]], axis=0)
        lv = np.where((w > 0.5) & (lv < near - 0.02), near, lv)
    H = np.where(w > 0.5, np.minimum(H, lv - 0.012), H)
    # as it is drawn: a lake's bed lies under its water and its shore a hair over it, so that the shore is a line across the squares and not a stair along them
    wet = w > 0.5
    lv = np.where(wet, np.maximum(lv, 1e-3), 0.0)
    pad = np.pad(lv, 1)
    near = np.max([pad[1 + j:ny_(j), 1 + i:nx_(i)] for i in (-1, 0, 1) for j in (-1, 0, 1)], axis=0)
    H = np.where(wet, lv - 0.0073, np.where(near > 0.0, np.maximum(H, near + 0.0065), H))
    # and how far each place lies in a hollow (0 on a crest, 0.5 on a slope or a plain, 1 in a gully)
    hollow = np.clip(0.5 + (smooth(H, 5) - H) * 26.0 + (smooth(H, 40) - H) * 5.0, 0.0, 1.0)
    out = np.stack([H, lv, hollow], axis=-1).astype(np.float16)
    with open(os.path.join(OUT, 'sultanate.rel'), 'wb') as f:
        f.write(np.array([NX, NY], dtype=np.float32).tobytes())
        f.write(out.tobytes())

    def at(px, py):
        return [round(float((px - X0) / (X1 - X0) - 0.5), 5), round(float((py - Y0) / (Y1 - Y0) - 0.5), 5)]

    def inside(px, py, m=0.0):
        return X0 + m <= px <= X1 - m and Y0 + m <= py <= Y1 - m

    towns = []
    for t in json.load(open(os.path.join(SRC, 'towns.json'), encoding='utf-8'))['towns']:
        px, py = t['pin_px']
        if inside(px, py, 1.0):
            towns.append({'name': t['name'].split(' (')[0], 'kind': t['kind'], 'at': at(px, py)})
    rivers = []
    for r in json.load(open(os.path.join(ROOT, 'tools', 'scale-model', 'model', 'data', 'rivers.json'), encoding='utf-8')):
        run = []
        for p in r['px'] + [None]:
            if p is not None and inside(p[0], p[1], 0.5):
                run.append(p)
                continue
            if len(run) > 7:
                rivers.append({'order': r.get('order', 1), 'q': r.get('q_mouth_m3s', 0.0), 'pts': [at(*q) for q in run[::2] + ([run[-1]] if len(run) % 2 == 0 else [])]})
            run = []
    rivers.sort(key=lambda r: -r['q'])
    rivers = rivers[:34]
    roads = []
    for r in meta['routes']:
        if r['kind'] == 'river':
            continue
        run = []
        for p, q in zip(r['pts'], r['pts'][1:]):
            n = max(2, int(np.hypot(q[0] - p[0], q[1] - p[1]) / 3.0))
            for i in range(n + 1):
                x, y = p[0] + (q[0] - p[0]) * i / n, p[1] + (q[1] - p[1]) * i / n
                if inside(x, y, 0.5):
                    run.append(at(x, y))
        if len(run) > 4:
            roads.append(run)
    # the border: round the outside of the Sultanate's own polygon, walked by hand (Moore's neighbours)
    m = np.zeros((int(Y1 - Y0) + 3, int(X1 - X0) + 3), dtype=bool)
    sub = pol[int(Y0) - bx[1]:int(Y1) - bx[1] + 1, int(X0) - bx[0]:int(X1) - bx[0] + 1] == 1
    m[1:1 + sub.shape[0], 1:1 + sub.shape[1]] = sub
    border = trace(m)
    line = [at(X0 + x - 1, Y0 + y - 1) for x, y in border[::5]]
    json.dump({'nx': NX, 'ny': NY, 'aspect': round((Y1 - Y0) / (X1 - X0), 5), 'lake': round(float(lake), 5), 'hollow': at(*HOLLOW), 'towns': towns, 'rivers': rivers, 'roads': roads, 'border': line},
              open(os.path.join(OUT, 'sultanate.json'), 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, separators=(',', ':'))
    print('%d x %d heights, %d towns, %d rivers, %d roads, a border of %d; hollow at %s, lake at %.3f' % (NX, NY, len(towns), len(rivers), len(roads), len(line), at(*HOLLOW), lake))
    for s in sys.argv[1:]:
        if s.startswith('--sheet='):
            sheet(H, w, hollow, towns, rivers, roads, line, s[8:])


def ny_(j):      # (the far end of a padded slice that is shifted by j)
    return NY + 1 + j


def nx_(i):
    return NX + 1 + i


def smooth(a, n):
    """n passes of a small blur, the edges held"""
    for _ in range(n):
        p = np.pad(a, 1, mode='edge')
        a = 0.25 * p[1:-1, 1:-1] + 0.125 * (p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]) + 0.0625 * (p[:-2, :-2] + p[:-2, 2:] + p[2:, :-2] + p[2:, 2:])
    return a


def noise(x, y, seed):
    """gradient noise, about -1 to 1, one bump to a unit"""
    g = np.random.default_rng(seed).uniform(0, 2 * np.pi, (512, 512))
    xi, yi = np.floor(x).astype(int), np.floor(y).astype(int)
    u, v = x - xi, y - yi
    dot = lambda i, j: np.cos(g[(yi + j) % 512, (xi + i) % 512]) * (u - i) + np.sin(g[(yi + j) % 512, (xi + i) % 512]) * (v - j)
    fu, fv = u * u * u * (u * (u * 6 - 15) + 10), v * v * v * (v * (v * 6 - 15) + 10)
    return 1.55 * ((dot(0, 0) * (1 - fu) + dot(1, 0) * fu) * (1 - fv) + (dot(0, 1) * (1 - fu) + dot(1, 1) * fu) * fv)


def ridges(px, py):
    """0 to 1: sharp crests with their spurs, the finer ones only on the flanks of the greater"""
    bx, by = px + 5.0 * noise(px / 17.0, py / 17.0, 31), py + 5.0 * noise(px / 17.0, py / 17.0, 32)
    out, amp, keep, cell = 0.0, 0.56, 1.0, 15.0
    for j in range(5):
        r = 1.0 - np.abs(noise(bx / cell, by / cell, 40 + j))
        r = r * r * keep
        out = out + amp * r
        keep = np.clip(r * 1.7, 0.0, 1.0)
        amp, cell = amp * 0.52, cell * 0.49
    return out


def rain(H, rough, w, rounds=9, drops=22000, steps=46):
    """drops that run down, take up what they can carry and leave it where the country lies flatter"""
    rng = np.random.default_rng(909)
    ny, nx = H.shape
    H = H.copy()
    for _ in range(rounds):
        x, y = rng.uniform(1, nx - 2.01, drops), rng.uniform(1, ny - 2.01, drops)
        vx, vy, load = np.zeros(drops), np.zeros(drops), np.zeros(drops)
        speed, water = np.ones(drops), np.ones(drops)
        cut = np.zeros_like(H)
        for _ in range(steps):
            i, j = np.clip(x.astype(int), 0, nx - 2), np.clip(y.astype(int), 0, ny - 2)
            u, v = x - i, y - j
            a, b, c, d = H[j, i], H[j, i + 1], H[j + 1, i], H[j + 1, i + 1]
            gx, gy = (b - a) * (1 - v) + (d - c) * v, (c - a) * (1 - u) + (d - b) * u
            here = (a * (1 - u) + b * u) * (1 - v) + (c * (1 - u) + d * u) * v
            vx, vy = vx * 0.12 - gx * 0.88, vy * 0.12 - gy * 0.88
            l = np.maximum(np.hypot(vx, vy), 1e-9)
            x2, y2 = np.clip(x + vx / l, 1, nx - 2.01), np.clip(y + vy / l, 1, ny - 2.01)
            i2, j2 = x2.astype(int), y2.astype(int)
            u2, v2 = x2 - i2, y2 - j2
            fall = here - ((H[j2, i2] * (1 - u2) + H[j2, i2 + 1] * u2) * (1 - v2) + (H[j2 + 1, i2] * (1 - u2) + H[j2 + 1, i2 + 1] * u2) * v2)
            room = np.maximum(fall, 0.0008) * speed * water * 3.4
            k = rough[j, i] * (w[j, i] < 0.3)
            take = np.where(fall < 0, np.maximum(fall, -load), np.where(load > room, (room - load) * 0.10, np.minimum((room - load) * 0.16, np.maximum(fall, 0.0)))) * k
            for di, dj, q in ((0, 0, (1 - u) * (1 - v)), (1, 0, u * (1 - v)), (0, 1, (1 - u) * v), (1, 1, u * v)):
                np.add.at(cut, (j + dj, i + di), -take * q)
            load = load + take
            speed = np.sqrt(np.maximum(speed * speed + fall * 9.0, 0.01))
            water *= 0.975
            x, y = x2, y2
        H = H + np.clip(smooth(cut, 1) * 0.55, -0.02, 0.012)
    return H


def trace(m):
    ys, xs = np.nonzero(m)
    if len(xs) == 0:
        return []
    # the biggest patch only
    seen = np.zeros_like(m, dtype=int)
    best, size = 0, 0
    n = 0
    for y, x in zip(ys, xs):
        if seen[y, x]:
            continue
        n += 1
        todo, c = [(y, x)], 0
        seen[y, x] = n
        while todo:
            p, q = todo.pop()
            c += 1
            for d, e in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                r, s = p + d, q + e
                if 0 <= r < m.shape[0] and 0 <= s < m.shape[1] and m[r, s] and not seen[r, s]:
                    seen[r, s] = n
                    todo.append((r, s))
        if c > size:
            best, size = n, c
    m = seen == best
    ys, xs = np.nonzero(m)
    i = np.argmin(ys * 10000 + xs)
    s = (xs[i], ys[i])
    ring = [(-1, 0), (-1, -1), (0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1)]
    out, p, back = [s], s, 0
    for _ in range(20000):
        for k in range(8):
            d = ring[(back + 1 + k) % 8]
            q = (p[0] + d[0], p[1] + d[1])
            if m[q[1], q[0]]:
                back = (ring.index(d) + 4) % 8
                p = q
                break
        else:
            break
        if p == s:
            break
        out.append(p)
    return out


def sheet(H, w, hollow, towns, rivers, roads, line, path):
    from PIL import ImageDraw
    gy, gx = np.gradient(H)
    n = np.dstack([-gx * 0.62 * NX / 4.7, -gy * 0.62 * NY / 3.626, np.ones_like(H)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    s = np.clip(n @ np.array([-0.62, -0.3, 0.72]), 0, 1)
    # (the four sands, as bn_relief.gdshader lays them)
    gx_, gy_ = np.meshgrid(np.arange(NX), np.arange(NY))
    t = H + 0.030 * noise(gx_ / 9.0, gy_ / 9.0, 71) + 0.014 * noise(gx_ / 3.1, gy_ / 3.1, 72)
    st = 1.0 - n[..., 2]
    step = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1)[..., None]
    c = np.array([201, 160, 98.0]) * np.ones(H.shape + (1,))
    for q, a, b in (((150, 143, 134), 0.150, 0.158), ((72, 66, 63), 0.268, 0.276), ((232, 226, 212), 0.440, 0.448)):
        c = c + (np.array(q, dtype=float) - c) * step(a, b, t)
    c = c + (np.array([72, 66, 63.0]) - c) * step(0.30, 0.42, st) * 0.85
    im = np.where((w > 0.5)[..., None], np.array([20, 24, 34]), c * (0.15 + 0.95 * s[..., None]) * (1.25 - 0.75 * hollow[..., None]).clip(0.4, 1.0))
    i = Image.fromarray(im.astype(np.uint8)).resize((NX * 4, NY * 4), Image.BILINEAR)
    d = ImageDraw.Draw(i)
    q = lambda p: ((p[0] + 0.5) * NX * 4, (p[1] + 0.5) * NY * 4)
    for r in rivers:
        d.line([q(p) for p in r['pts']], fill=(40, 60, 120), width=1 + min(3, r['order']))
    for r in roads:
        d.line([q(p) for p in r], fill=(190, 140, 40), width=2)
    d.line([q(p) for p in line + line[:1]], fill=(160, 20, 20), width=2)
    for t in towns:
        x, y = q(t['at'])
        d.ellipse([x - 4, y - 4, x + 4, y + 4], outline=(0, 0, 0), width=2)
    x, y = q([(HOLLOW[0] - X0) / (X1 - X0) - 0.5, (HOLLOW[1] - Y0) / (Y1 - Y0) - 0.5])
    d.ellipse([x - 9, y - 9, x + 9, y + 9], fill=(0, 0, 0))
    i.save(path)


if __name__ == '__main__':
    main()
