#!/usr/bin/env python3
"""THE RIM OF THE DRY HOLLOW: the walls three kilometres off that keep the sun from the house. A tableland of eleven kilometres with a basin let into it, which
water then works on for some thousand years: it runs together where it can, cuts back into the edge faster the more of it there is, stands on the hard beds and
undermines the soft ones; and what falls lies at the foot as steep as broken stone can lie. Out of that come buttresses, canyons, benches and cones that belong
to one another, which no noise ever drew. black_ninth/bn_land.gd lays it, shaders/bn_rim.gdshader dresses it.

  pip install numpy scipy numba pillow
  python3 godot/black_ninth/tools/make_rim.py [--dx=12] [--steps=70] [--sheet=<png>] [--no-write]

How high the rim stands is no accident: LINE is what one sees from the house (degrees over the level, from 45 m up), and the sun comes up through the one place
where it is low. Out: godot/black_ninth/tex/rim.bin.gz: a line of JSON (counts; the skyline every half degree: how high, how far), then
  float32 v[(COLS + 1) * ROWS * 3]    the corners, column by column (north by east), from the floor outward
  two pictures (png) of the same surface, W columns round and H rows outward, ten metres to a dot:
      a  the normal's x and z, how open it lies, how much of it is the hard bed's own face
      b  broken stone, snow, the bed's tone, the way water goes (0 where it never runs)
"""
import gzip
import heapq
import json
import os
import sys
import time

import numba as nb
import numpy as np
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'tex', 'rim.bin.gz')
R0 = 3450.0
PLAIN = -36.0
EYE = 45.0
HALF = 5400.0
COLS, ROWS = 1440, 72
W, H = 2048, 512
FROM = 906.0            # (nearer than this the land is bn_land.gd's own)
REPOSE = np.tan(np.radians(34.0))

# what stands over the level as seen from the house: azimuth (0 north, 90 east), degrees
LINE = [(-180, 18.0), (-168, 21.5), (-158, 18.0), (-146, 22.5), (-132, 17.0), (-120, 19.5), (-112, 23.0), (-100, 17.0), (-90, 15.5), (-78, 20.5), (-66, 18.0), (-54, 14.5),
        (-44, 16.0), (-34, 11.5), (-26, 9.0), (-19, 6.8), (-9, 5.6), (-1, 6.4), (8, 8.0), (16, 11.0), (24, 14.5), (33, 12.5), (44, 17.5), (54, 18.5), (62, 14.5), (69, 12.0),
        (74, 10.0), (77, 8.6), (78.7, 7.0), (79.4, 5.2), (81, 4.2), (83, 3.1), (84.7, 2.3), (85.5, 2.75), (86.5, 2.7), (88.5, 2.2), (90.5, 2.7), (92.5, 4.6), (95, 7.6), (99, 11.5),
        (106, 17.5), (116, 18.5), (126, 22.0), (138, 16.5), (150, 14.5), (164, 18.5), (172, 16.0), (180, 18.0)]


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def line_at(az):
    la = np.array(LINE)
    az = (np.asarray(az) + 180.0) % 360.0 - 180.0
    j = np.clip(np.searchsorted(la[:, 0], az, side='right') - 1, 0, len(la) - 2)
    t = (az - la[j, 0]) / (la[j + 1, 0] - la[j, 0])
    return la[j, 1] + (la[j + 1, 1] - la[j, 1]) * smooth(0, 1, t)


def noise(shape, dx, size, seed, octv=4, gain=0.5, ridged=False):
    """-1..1 over the grid, `size` metres to a hill"""
    out = np.zeros(shape)
    amp, tot = 1.0, 0.0
    for o in range(octv):
        n = [int(np.ceil(s * dx / size)) + 3 for s in shape]
        rnd = np.random.default_rng(seed * 100 + o).random(n) * 2 - 1
        c = [np.arange(s) * dx / size for s in shape]
        i = [np.floor(q).astype(int) for q in c]
        f = [q - np.floor(q) for q in c]
        f = [q * q * q * (q * (q * 6 - 15) + 10) for q in f]
        a = rnd[i[0]][:, i[1]] * (1 - f[1]) + rnd[i[0]][:, i[1] + 1] * f[1]
        b = rnd[i[0] + 1][:, i[1]] * (1 - f[1]) + rnd[i[0] + 1][:, i[1] + 1] * f[1]
        v = a * (1 - f[0][:, None]) + b * f[0][:, None]
        if ridged:
            v = 1 - 2 * np.abs(v)
        out += amp * v
        tot += amp
        amp *= gain
        size /= 2
    return out / tot


# ------------------------------------------------------------------ water
NB = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)]


@nb.njit
def flood(h, fixed, eps):
    """no hollow without a way out: every place gets at least a hand's breadth more than the one its water leaves by (from the fixed ones inward)"""
    n, m = h.shape
    done = np.zeros((n, m), np.bool_)
    q = [(0.0, 0, 0)]
    q.pop()
    for i in range(n):
        for j in range(m):
            if fixed[i, j]:
                done[i, j] = True
                heapq.heappush(q, (h[i, j], i, j))
    while q:
        z, i, j = heapq.heappop(q)
        for k in range(8):
            a, b = i + (-1, 1, 0, 0, -1, -1, 1, 1)[k], j + (0, 0, -1, 1, -1, 1, -1, 1)[k]
            if 0 <= a < n and 0 <= b < m and not done[a, b]:
                done[a, b] = True
                if h[a, b] < z + eps:
                    h[a, b] = z + eps
                heapq.heappush(q, (h[a, b], a, b))


@nb.njit
def step(h, fixed, K, sc, layer_of, tilt, dx, rough, area_out):
    """one spell of rain: who drains to whom, how much comes by, what it takes away"""
    n, m = h.shape
    N = n * m
    rcv = np.arange(N)
    dist = np.ones(N)
    f = h.ravel()
    fx = fixed.ravel()
    for i in range(n):
        for j in range(m):
            p = i * m + j
            if fx[p]:
                continue
            best = 0.0
            for k in range(8):
                a, b = i + (-1, 1, 0, 0, -1, -1, 1, 1)[k], j + (0, 0, -1, 1, -1, 1, -1, 1)[k]
                if 0 <= a < n and 0 <= b < m:
                    d = dx * (1.0 if k < 4 else 1.41421356)
                    s = (f[p] - f[a * m + b]) / d * (1.0 + rough[a, b])
                    if s > best:
                        best = s
                        rcv[p] = a * m + b
                        dist[p] = d
    # the order from the foot upward
    nd_ = np.zeros(N + 1, np.int64)
    for p in range(N):
        nd_[rcv[p] + 1] += 1
    for p in range(N):
        nd_[p + 1] += nd_[p]
    don = np.zeros(N, np.int64)
    fill = nd_[:-1].copy()
    for p in range(N):
        don[fill[rcv[p]]] = p
        fill[rcv[p]] += 1
    order = np.zeros(N, np.int64)
    top = 0
    stack = np.zeros(N, np.int64)
    for p in range(N):
        if rcv[p] != p:
            continue
        sp = 0
        stack[0] = p
        sp = 1
        while sp:
            sp -= 1
            c = stack[sp]
            order[top] = c
            top += 1
            for k in range(nd_[c], nd_[c + 1]):
                q = don[k]
                if q != c:
                    stack[sp] = q
                    sp += 1
    area = np.full(N, dx * dx)
    for k in range(N - 1, -1, -1):
        p = order[k]
        if rcv[p] != p:
            area[rcv[p]] += area[p]
    tl = tilt.ravel()
    for k in range(N):
        p = order[k]
        r = rcv[p]
        if r == p or fx[p]:
            continue
        l = layer_of[max(0, min(len(layer_of) - 1, int((f[p] + tl[p]) * 0.5)))]
        F = K[l] * area[p] ** 0.4 / dist[p]
        z = (f[p] + F * f[r]) / (1.0 + F)
        lim = f[r] + sc[l] * dist[p]
        f[p] = min(z, lim)
    area_out.ravel()[:] = area


@nb.njit
def cones(t, cap, h, dx, slope, toe, turns):
    """what lies against a wall: from every head downward as steep as `slope`, easing out over the last `toe` metres of its own height; nowhere thicker than it is at
    its head, or it has come to the edge of its ledge and is gone over it; sweeps till nothing moves"""
    n, m = t.shape
    off = ((0, 1), (1, 0), (1, 1), (1, -1), (1, 2), (2, 1), (1, -2), (2, -1))
    for _ in range(turns):
        moved = 0
        for way in (1, -1):
            r0 = range(n) if way == 1 else range(n - 1, -1, -1)
            for i in r0:
                c0 = range(m) if way == 1 else range(m - 1, -1, -1)
                for j in c0:
                    v = t[i, j]
                    for k in range(8):
                        a, b = i - way * off[k][0], j - way * off[k][1]
                        if 0 <= a < n and 0 <= b < m and t[a, b] > v:
                            d = dx * np.sqrt(off[k][0] ** 2 + off[k][1] ** 2)
                            over = t[a, b] - h[a, b]
                            s = slope * (0.30 + 0.70 * min(1.0, max(0.0, over / toe)))
                            w = t[a, b] - s * d
                            if w > v + 0.01 and w > h[i, j] - 0.5 and w - h[i, j] < 1.04 * cap[a, b] + 1.0:
                                v = w
                                cap[i, j] = cap[a, b]
                                moved += 1
                    t[i, j] = v
        if moved == 0:
            break


def beds():
    """what the tableland is built of, from the floor up (two metres a step): 0 soft, 1 hard, 2 the hardest"""
    a = np.zeros(1400, np.int64)
    for lo, hi, k in [(60, 96, 1), (150, 330, 2), (392, 420, 1), (468, 520, 1), (590, 770, 2), (846, 872, 1), (930, 1010, 1), (1080, 1300, 2), (1420, 2800, 1)]:
        a[lo // 2:hi // 2] = k
    return a


def relief(dx, steps):
    n = int(2 * HALF / dx) + 1
    c = np.linspace(-HALF, HALF, n)
    X, Z = np.meshgrid(c, c)          # (rows go south, columns east)
    d = c[1] - c[0]
    r = np.hypot(X, Z)
    az = np.degrees(np.arctan2(X, -Z))
    sh = X.shape
    deg = line_at(az)
    low = smooth(9.0, 3.0, deg)
    big = noise(sh, d, 2600, 1, 3)
    rc = R0 + 380 * noise(sh, d, 3400, 2, 2) + 800 * low
    hc = EYE - PLAIN + rc * np.tan(np.radians(deg))
    # the edge of the tableland as it was when the basin sank: bays and capes of a kilometre
    edge = rc - 330 * (1 - low) + (1 - 0.8 * low) * (430 * noise(sh, d, 1500, 4, 3) + 60 * noise(sh, d, 300, 5, 2))
    s = (r - edge)
    top = 1.22 * hc * (1 + 0.05 * np.clip((r - rc) / 1000, -0.6, 2)) * (1 + (1 - low) * (0.10 * big + 0.05 * noise(sh, d, 520, 6, 3)))
    # (it had been let down in steps, not in one)
    k1 = 0.42 + 0.10 * noise(sh, d, 1900, 7, 2)
    stepped = np.where(s < 0, 0, np.where(s < 260 + 160 * noise(sh, d, 900, 8, 2), k1 * smooth(0, 60, s), k1 + (1 - k1) * smooth(0, 90, s - 260 - 160 * noise(sh, d, 900, 8, 2))))
    stepped = np.where(low > 0.5, smooth(0, 420, s), stepped)
    h = top * stepped + 2.0 * np.random.default_rng(9).random(sh)
    floor = np.clip((r - (edge - 1500)) / 1500, 0, 1) ** 2 * 16.0      # (the floor itself rises a little to its edges)
    h = np.maximum(h, floor)
    fixed = (r < edge - 420) | (r > HALF - 2 * d)
    lay = beds()
    tilt = 0.016 * X - 0.011 * Z + 26 * noise(sh, d, 2300, 12, 2) + 7 * noise(sh, d, 420, 13, 2)
    K = np.array([11.0, 3.6, 1.5]) / steps
    sc = np.tan(np.radians([37.0, 66.0, 79.0]))
    area = np.zeros(sh)
    rough = 0.35 * (np.random.default_rng(10).random(sh) - 0.5)
    h = h.astype(np.float64)
    t0 = time.time()
    for q in range(steps):
        flood(h, fixed, 0.02)
        step(h, fixed, K, sc, lay, tilt, d, rough, area)
        if q % 20 == 0:
            print('  spell %d of %d, %.0f s' % (q, steps, time.time() - t0), flush=True)
    return dict(X=X, Z=Z, r=r, az=az, d=d, h=h, area=area, lay=lay, tilt=tilt, floor=floor, low=low, hc=hc)


def fallen(g):
    """the stone at the foot of the walls, and the wash before the canyons"""
    h, d = g['h'], g['d']
    gy, gx = np.gradient(h, d)
    slope = np.degrees(np.arctan(np.hypot(gx, gy)))
    k = max(1, int(round(110 / d)))
    lo = nd.minimum_filter(h, 2 * k + 1)
    hi = nd.maximum_filter(h, 2 * k + 1)
    sh = h.shape
    q = 0.23 + 0.16 * noise(sh, d, 620, 31, 3) + 0.20 * smooth(3.0, 5.0, np.log10(g['area'])) + 0.05 * noise(sh, d, 90, 32, 2)
    head = lo + np.clip(q, 0.04, 0.62) * np.minimum(hi - lo, 380)
    wall = slope > 50
    t = np.where(wall, np.minimum(head, h), -1e3)
    cap = np.where(wall, head - lo, 0.0)
    cones(t, cap, h, d, REPOSE, 34.0, 12)
    scree = np.maximum(t - h, 0)
    h2 = np.maximum(h, t)
    # where a canyon comes out: a wide low fan
    a = g['area']
    mouth = (a > 9e4) & (h < g['floor'] + 26) & (h > g['floor'] + 1.0)
    f = np.where(mouth, h + 7 + 5.5 * np.clip(np.log10(np.maximum(a, 1)) - 5, 0, 2.5) ** 1.3 * 2.2, -1e3)
    cones(f, np.where(mouth, 60.0, 0.0), h, d, np.tan(np.radians(5.0)), 26.0, 14)
    f = nd.gaussian_filter(np.maximum(f, g['floor'] - 1), 2.0)
    fan = np.maximum(f - h2, 0)
    g['h'] = np.maximum(h2, f)
    g['scree'] = smooth(0.4, 6.0, scree)
    g['fan'] = smooth(0.2, 3.0, fan)
    g['slope'] = slope
    return g


def held(g):
    """the skyline is LINE: the land of every direction made higher or lower till it is, and never above it where the sun comes up"""
    az = np.radians(-180 + 0.5 * np.arange(720))
    rr = np.arange(1200, HALF - 40, 20.0)
    want = line_at(np.degrees(az))
    f = np.ones(720)
    for turn in range(4):
        hh = sample(g, g['h'], az[:, None], rr[None, :]) * f[:, None]
        e = np.degrees(np.arctan2(hh + PLAIN - EYE, rr[None, :]))
        have = np.maximum(e.max(1), 0.5)
        k = (np.tan(np.radians(want)) * R0 + 81) / (np.tan(np.radians(have)) * R0 + 81)
        f *= nd.gaussian_filter1d(np.clip(k, 0.5, 2.0), 7 if turn < 2 else 4, mode='wrap')
    fi = np.interp((g['az'] + 180) % 360, np.arange(721) * 0.5, np.append(f, f[0]))
    g['own'] = g['h']              # (what the beds go by)
    g['h'] = g['h'] * fi
    deg = line_at(g['az'])
    lim = EYE - PLAIN + g['r'] * np.tan(np.radians(deg))
    notch = smooth(76.0, 78.5, g['az']) * smooth(95.0, 92.5, g['az'])
    g['h'] = np.where((notch > 0) & (g['h'] > lim), g['h'] * (1 - notch) + lim * notch, g['h'])
    print('  the line held by', np.round(f.min(), 2), 'to', np.round(f.max(), 2))
    return g


def sample(g, a, az, r, order=1):
    x = r * np.sin(az)
    z = -r * np.cos(az)
    d = g['d']
    return nd.map_coordinates(a, [(z + HALF) / d, (x + HALF) / d], order=order, mode='nearest')


def unroll(g):
    """the land as columns: how far out each row of a column lies, close where it is steep"""
    az = -np.pi + 2 * np.pi * np.arange(COLS) / COLS
    rr = np.arange(FROM, HALF - 60, 9.0)
    h = sample(g, g['h'], az[:, None], rr[None, :])
    # what lies behind the skyline is nobody's
    e = np.arctan2(h + PLAIN - EYE + 25, rr[None, :])
    last = e.shape[1] - 1 - np.argmax(e[:, ::-1] >= e.max(1, keepdims=True) - 1e-9, 1)
    last = nd.maximum_filter1d(last, 9, mode='wrap')
    end = np.minimum(rr[last] + 130, rr[-1])
    end = nd.gaussian_filter1d(end, 3, mode='wrap')
    dh = np.abs(np.gradient(h, 9.0, axis=1))
    w = 0.16 + 0.55 * smooth(1300, 2300, rr)[None, :] + 2.3 * np.minimum(dh, 4.0)
    w = np.where(rr[None, :] <= end[:, None], w, 1e-6)
    w = nd.gaussian_filter(w, (2.2, 1.0), mode=('wrap', 'nearest'))
    c = np.cumsum(w, 1)
    c = (c - c[:, :1]) / (c[:, -1:] - c[:, :1])
    return az, rr, c, end


def rows_at(rr, c, n):
    t = np.linspace(0, 1, n)
    return np.stack([np.interp(t, c[i], rr) for i in range(len(c))])


def finish(g):
    az, rr, c, end = unroll(g)
    R = rows_at(rr, c, ROWS)                                  # [COLS, ROWS]
    Y = sample(g, g['h'], az[:, None], R)
    # the picture of it
    aw = -np.pi + 2 * np.pi * (np.arange(W) + 0.5) / W
    i = (aw + np.pi) / (2 * np.pi) * COLS
    i0 = np.floor(i).astype(int) % COLS
    fr = (i - np.floor(i))[:, None]
    RH = rows_at(rr, c, H)
    RW = RH[i0] * (1 - fr) + RH[(i0 + 1) % COLS] * fr          # [W, H]
    hh, d = g['h'], g['d']
    gz, gx = np.gradient(hh, d)
    n = np.stack([-gx, np.ones_like(hh), -gz], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    # how open it lies: against the mean of the ground round it, near and far
    op = 1 - np.clip((nd.gaussian_filter(hh, 45 / d) - hh) / 60, 0, 1) * 0.35 - np.clip((nd.gaussian_filter(hh, 190 / d) - hh) / 240, 0, 1) * 0.45
    lay = g['lay'][np.clip((g['own'] + g['tilt']) * 0.5, 0, len(g['lay']) - 1).astype(int)]
    slope = np.degrees(np.arctan(np.hypot(gx, gz)))
    face = smooth(38, 56, slope) * np.where(lay == 2, 1.0, np.where(lay == 1, 0.75, 0.35))
    sh = hh.shape
    shade = 0.5 + 0.5 * n[..., 2]                       # (the sun goes round by the north: what looks south is cold)
    snow = 0.05 + 0.62 * (shade - 0.5) + 0.52 * smooth(380, 1250, hh) + 0.20 * (1 - op) + 0.16 * noise(sh, d, 260, 41, 3)
    snow = np.clip(snow, 0, 1) * smooth(60, 43, slope) * (1 - 0.45 * g['scree'] * smooth(500, 200, hh)) * smooth(30, 120, hh)
    tone = 0.5 + 0.22 * np.where(lay == 2, 1, np.where(lay == 1, 0.1, -1)) + 0.28 * noise(sh, d, 700, 42, 4)
    wet = smooth(3.3, 5.6, np.log10(g['area']))
    stone = np.maximum(g['scree'], 0.75 * g['fan'])
    def pic(a):
        return sample(g, a, aw[:, None], RW).T            # [H, W]
    u8 = lambda a: np.clip(np.round(a * 255), 0, 255).astype(np.uint8)
    A = np.stack([u8(0.5 + 0.5 * pic(n[..., 0])), u8(0.5 + 0.5 * pic(n[..., 2])), u8(np.clip(pic(op), 0, 1)), u8(pic(face))], -1)
    B = np.stack([u8(pic(stone)), u8(pic(snow)), u8(np.clip(pic(tone), 0, 1)), u8(pic(wet))], -1)
    P = np.stack([R * np.sin(az)[:, None], Y + PLAIN, -R * np.cos(az)[:, None]], -1)
    e = np.degrees(np.arctan2(Y + PLAIN - EYE, R))
    top = R[np.arange(COLS), e.argmax(1)]
    e = e.max(1)
    return P, A, B, [np.maximum(e[0::2], e[1::2]), 0.5 * (top[0::2] + top[1::2])]


def write(P, A, B, line, path=OUT):
    import io
    from PIL import Image
    v = np.round(np.concatenate([P, P[:1]], 0) * 8) / 8
    pics = []
    for a, st in ((A, 4.0), (B, 17.0)):          # (so many steps as anyone can tell apart: it halves the file)
        f = io.BytesIO()
        Image.fromarray(np.clip(np.round(a / st) * st, 0, 255).astype(np.uint8), 'RGBA').save(f, 'PNG', optimize=True)
        pics.append(f.getvalue())
    body = v.astype('<f4').tobytes() + pics[0] + pics[1]
    h = (json.dumps({'cols': COLS, 'rows': ROWS, 'w': W, 'h': H, 'png': [len(q) for q in pics], 'line': [round(float(q), 3) for q in line[0]], 'far': [int(q) for q in line[1]]},
                    separators=(',', ':')) + '\n').encode('ascii')
    h += b' ' * ((4 - len(h) % 4) % 4)
    with open(path, 'wb') as fo:
        with gzip.GzipFile(filename='', mode='wb', fileobj=fo, mtime=0, compresslevel=9) as z:
            z.write(h + body)
    print('%s: %d corners, a picture of %d by %d, %.2f MB' % (os.path.relpath(path), len(v) * ROWS, W, H, os.path.getsize(path) / 1e6))


if __name__ == '__main__':
    opt = dict(a[2:].split('=', 1) if '=' in a else (a[2:], '1') for a in sys.argv[1:] if a.startswith('--'))
    g = fallen(held(relief(float(opt.get('dx', 12)), int(opt.get('steps', 70)))))
    P, A, B, line = finish(g)
    if 'no-write' not in opt:
        write(P, A, B, line)
    if 'sheet' in opt:
        sys.path.insert(0, HERE)
        from rim_sheet import sheet
        sheet(g, P, A, B, opt['sheet'])
