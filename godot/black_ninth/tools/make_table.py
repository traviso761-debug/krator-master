#!/usr/bin/env python3
"""The Shadow Abbot's table (S9): the Sultanate in relief, out of the scale model's own heights.

Reads godot/data/xanadu-sphere/{height.png,water.png,wlevel.png,polygons.png,meta.json,towns.json} and tools/scale-model/model/data/rivers.json,
writes godot/black_ninth/tex/sultanate.rel (a header of floats, then half floats: height and water) and godot/black_ninth/tex/sultanate.json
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
NX, NY = 211, 163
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
    h = grid(raw, gx, gy)
    w = grid(wat, gx, gy)
    a, b = np.percentile(h, 0.2), h.max()
    print('heights on the table: %.0f to %.0f m (lowest cell %.0f)' % (a, b, h.min()))

    def tall(q):      # a carver's hand: the plains are not lost beside the mountains
        t = np.clip((np.asarray(q, dtype=np.float64) - a) / (b - a), 0.0, 1.0)
        return t ** 0.82

    H = tall(h)
    lake = tall(np.asarray(-520.0))
    # every lake at its own level; what lies under it is hollowed out a little further, so that its glass has a shore
    level = np.asarray(Image.open(os.path.join(SRC, 'wlevel.png'))).astype(np.float64) / 65535.0 * (hi - lo) + lo
    lv = tall(level[np.clip(np.round(gy - bx[1]).astype(int), 0, level.shape[0] - 1), np.clip(np.round(gx - bx[0]).astype(int), 0, level.shape[1] - 1)])
    for _ in range(4):      # (a sample that fell beside the water takes its neighbour's level)
        pad = np.pad(np.where(w > 0.5, lv, 0.0), 1)
        near = np.max([pad[1:-1, 1:-1], pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]], axis=0)
        lv = np.where((w > 0.5) & (lv < near - 0.02), near, lv)
    H = np.where(w > 0.5, np.minimum(H, lv - 0.012), H)
    out = np.stack([H, np.where(w > 0.5, np.maximum(lv, 1e-3), 0.0)], axis=-1).astype(np.float16)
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
            sheet(H, w, towns, rivers, roads, line, s[8:])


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


def sheet(H, w, towns, rivers, roads, line, path):
    from PIL import ImageDraw
    gy, gx = np.gradient(H)
    n = np.dstack([-gx * 26, -gy * 26, np.ones_like(H)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    s = np.clip(n @ np.array([0.62, -0.3, 0.72]), 0, 1)
    im = np.where((w > 0.5)[..., None], np.array([20, 24, 34]), (np.array([245, 240, 230]) * s[..., None]))
    i = Image.fromarray(im.astype(np.uint8)).resize((NX * 6, NY * 6), Image.BILINEAR)
    d = ImageDraw.Draw(i)
    q = lambda p: ((p[0] + 0.5) * NX * 6, (p[1] + 0.5) * NY * 6)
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
