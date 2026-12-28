"""The council's map: the country about Erehwon as the scale model has it, cut out of slabs of stone, one slab to every contour, the deepest at the bottom.

Reads   godot/data/xanadu-sphere/{height,water,inside}.png, meta.json, towns.json      (2 km a sample)
        tools/scale-model/model/data/{rivers,outlets}.json                             (the rivers' courses)
Writes  godot/citadel/data/art/realm.bin     (parts as cd_beast.gd reads them; a part's name is the stone's number in STONES)
        godot/citadel/data/realm.json        (rivers as lines, towns as pins, where the cat lies)

    cd godot/citadel/tools && python make_realm.py            (~20 s; numpy, scipy, PIL)

The table: north is -z, as everywhere. Everything is in metres of the table; its foot is y 0.
"""
import json
import os
import struct

import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
SPHERE = os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere')
MODEL = os.path.join(ROOT, 'tools', 'scale-model', 'model', 'data')
OUT = os.path.join(HERE, '..', 'data')

MID = np.array([912.0, 1553.0])      # the middle of the table, in the scale model's points
REACH = 125.0                        # points from there to the rim (2 km each)
R = 1.88                             # metres
NR, NA = 76, 300                     # rings and rays
SLAB = 0.0115                        # a slab's thickness
LOW, HIGH = -2300.0, 5000.0          # the heights it runs from and to
TALL = 0.275                         # and how tall that is on the table
# up to which height (metres) which stone; the last is what lies outside the realm, and has been left rough
STONES = [(-1450, 'obs'), (-1000, 'blk'), (-660, 'serp'), (-330, 'mala'), (60, 'jad'), (520, 'honey'), (1050, 'sand'), (1750, 'rosso'), (2650, 'porph'), (9e9, 'white')]
ROUGH = len(STONES)
LAKE = ROUGH + 1

S = R / REACH


def load():
    meta = json.load(open(os.path.join(SPHERE, 'meta.json'), encoding='utf-8'))
    lo, hi = meta['height']['lo'], meta['height']['hi']
    h = np.asarray(Image.open(os.path.join(SPHERE, 'height.png'))).astype(float) / 65535 * (hi - lo) + lo
    w = np.asarray(Image.open(os.path.join(SPHERE, 'water.png'))) > 0
    ins = np.asarray(Image.open(os.path.join(SPHERE, 'inside.png'))) > 0
    return h, w, ins, np.array(meta['box_px'][:2], float)


def y_of(h):
    return ((np.clip(h, LOW, HIGH) - LOW) / (HIGH - LOW)) ** 0.82 * TALL + 0.012      # (the low land a little drawn out: that is where everybody lives)


def clip(poly, f, keep):
    """a convex polygon [(x, z, ...)] cut where f changes sign; keep(f) says which side stays"""
    out = []
    n = len(poly)
    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]
        fa, fb = f[i], f[(i + 1) % n]
        if keep(fa):
            out.append(a)
        if keep(fa) != keep(fb):
            t = fa / (fa - fb)
            out.append(tuple(a[j] + (b[j] - a[j]) * t for j in range(len(a))))
    return out


class Part:
    def __init__(self):
        self.v, self.n, self.t = [], [], []

    def poly(self, pts, nrm):      # a convex polygon, wound so that its front is where nrm points (Godot: clockwise)
        k = len(self.v)
        self.v += pts
        self.n += [nrm] * len(pts)
        a, b, c = (np.array(pts[i]) for i in (0, 1, 2))
        turn = float(np.dot(np.cross(b - a, c - a), nrm)) > 0
        for i in range(1, len(pts) - 1):
            self.t.append((k, k + i + 1, k + i) if turn else (k, k + i, k + i + 1))


def main():
    h, water, ins, box = load()
    sub = nd.gaussian_filter(h, 1.0)
    # a lake is level: its own surface, wherever it is
    lab, n = nd.label(water)
    level = np.zeros(n + 1)
    for i in range(1, n + 1):
        level[i] = np.median(h[lab == i])
    ang = np.linspace(0, 2 * np.pi, NA, endpoint=False)
    rad = np.linspace(0, 1, NR + 1) ** 0.86
    rad[0] = 0.004
    px = MID[0] - box[0] + REACH * rad[:, None] * np.cos(ang)[None]
    pz = MID[1] - box[1] + REACH * rad[:, None] * np.sin(ang)[None]
    at = [pz, px]
    H = nd.map_coordinates(sub, at, order=1, mode='nearest')
    W = nd.map_coordinates(nd.gaussian_filter(water.astype(float), 0.75), at, order=1, mode='nearest')
    IN = nd.map_coordinates(nd.gaussian_filter(ins.astype(float), 0.8), at, order=1, mode='nearest')
    print('heights in the window: %.0f .. %.0f, inside %.0f..%.0f' % (H.min(), H.max(), H[IN > .5].min(), H[IN > .5].max()))
    out_y = 0.118      # the rough stone's top
    X = R * rad[:, None] * np.cos(ang)[None]
    Z = R * rad[:, None] * np.sin(ang)[None]
    Y = y_of(H)
    tops = [y_of(np.array(float(s[0]))) if s[0] < 1e9 else 9.0 for s in STONES]
    parts = {i: Part() for i in range(len(STONES) + 2)}

    def stone(y):
        for i, t in enumerate(tops):
            if y <= t + 1e-9:
                return i
        return len(tops) - 1
    nslab = int(np.ceil(TALL / SLAB)) + 4
    lev = [SLAB * (i + 1) for i in range(nslab)]      # the top of slab i
    up = (0.0, 1.0, 0.0)

    def ring(i, j):
        return i, j % NA
    for i in range(NR):
        for j in range(NA):
            c = [ring(i, j), ring(i, j + 1), ring(i + 1, j + 1), ring(i + 1, j)]
            for tri in ((0, 1, 2), (0, 2, 3)):
                q = [c[t] for t in tri]
                base = [(X[a], Z[a], Y[a], W[a], IN[a]) for a in q]
                # what is not the realm: a plain block
                off = clip(base, [p[4] - .5 for p in base], lambda f: f < 0)
                if len(off) >= 3:
                    parts[ROUGH].poly([(p[0], out_y, p[1]) for p in off], up)
                land = clip(base, [p[4] - .5 for p in base], lambda f: f >= 0)
                if len(land) < 3:
                    continue
                lake = clip(land, [p[3] - .5 for p in land], lambda f: f >= 0)
                if len(lake) >= 3:
                    y = np.mean([p[2] for p in lake])
                    s = int(np.floor(y / SLAB))
                    parts[LAKE].poly([(p[0], lev[s] + 0.0016, p[1]) for p in lake], up)
                lo = min(p[2] for p in land)
                hi = max(p[2] for p in land)
                for s in range(max(0, int(lo / SLAB) - 1), min(nslab, int(hi / SLAB) + 2)):
                    a, b = SLAB * s, SLAB * (s + 1)      # slab s lies wherever the land is higher than a
                    ring_ = clip(land, [p[2] - a for p in land], lambda f: f >= 0) if s > 0 else land
                    if len(ring_) >= 3:
                        ring_ = clip(ring_, [p[2] - b for p in ring_], lambda f: f < 0)
                    k = stone(b)
                    if len(ring_) >= 3:
                        parts[k].poly([(p[0], b, p[1]) for p in ring_], up)
                    if s == 0:
                        continue
                    # its edge
                    f = [p[2] - a for p in land]
                    cut = []
                    m = len(land)
                    for e in range(m):
                        if (f[e] >= 0) != (f[(e + 1) % m] >= 0):
                            t = f[e] / (f[e] - f[(e + 1) % m])
                            u, v = land[e], land[(e + 1) % m]
                            cut.append((u[0] + (v[0] - u[0]) * t, u[1] + (v[1] - u[1]) * t))
                    if len(cut) == 2:
                        d = np.array(cut[1]) - np.array(cut[0])
                        if np.hypot(*d) > 1e-6:
                            nn = np.array([d[1], -d[0]]) / np.hypot(*d)
                            mid = np.mean(cut, 0)
                            low = min(land, key=lambda p: p[2])
                            if np.dot(nn, np.array([low[0], low[1]]) - mid) < 0:
                                nn = -nn
                            (u, v) = cut
                            parts[k].poly([(u[0], a, u[1]), (v[0], a, v[1]), (v[0], b, v[1]), (u[0], b, u[1])], (nn[0], 0.0, nn[1]))
    # where the realm ends against the rough stone: whichever stands higher shows its side
    for i in range(NR):
        for j in range(NA):
            c = [ring(i, j), ring(i, j + 1), ring(i + 1, j + 1), ring(i + 1, j)]
            for tri in ((0, 1, 2), (0, 2, 3)):
                q = [c[t] for t in tri]
                f = [IN[a] - .5 for a in q]
                if min(f) >= 0 or max(f) < 0:
                    continue
                cut = []
                for e in range(3):
                    if (f[e] >= 0) != (f[(e + 1) % 3] >= 0):
                        t = f[e] / (f[e] - f[(e + 1) % 3])
                        a, b = q[e], q[(e + 1) % 3]
                        cut.append((X[a] + (X[b] - X[a]) * t, Z[a] + (Z[b] - Z[a]) * t, Y[a] + (Y[b] - Y[a]) * t))
                u, v = cut
                d = np.array([v[0] - u[0], v[1] - u[1]])
                if np.hypot(*d) < 1e-6:
                    continue
                nn = np.array([d[1], -d[0]]) / np.hypot(*d)
                far = q[int(np.argmin(f))]
                if np.dot(nn, np.array([X[far] - u[0], Z[far] - u[1]])) < 0:
                    nn = -nn      # (nn points out of the realm)
                y = SLAB * (np.floor(np.mean([u[2], v[2]]) / SLAB) + 1)
                if y > out_y:
                    s = int(np.floor(out_y / SLAB))
                    while SLAB * s < y - 1e-9:
                        a, b = max(out_y, SLAB * s), SLAB * (s + 1)
                        parts[stone(b)].poly([(u[0], a, u[1]), (v[0], a, v[1]), (v[0], b, v[1]), (u[0], b, u[1])], (nn[0], 0.0, nn[1]))
                        s += 1
                else:
                    parts[ROUGH].poly([(u[0], y, u[1]), (v[0], y, v[1]), (v[0], out_y, v[1]), (u[0], out_y, u[1])], (-nn[0], 0.0, -nn[1]))
    # the rim: there one sees the slabs in section
    for j in range(NA):
        a, b = (NR, j), (NR, (j + 1) % NA)
        nn = np.array([np.cos(ang[j] + np.pi / NA), np.sin(ang[j] + np.pi / NA)])
        ends = [(X[a], Z[a], Y[a], IN[a]), (X[b], Z[b], Y[b], IN[b])]
        runs = [ends] if (IN[a] > .5) == (IN[b] > .5) else None
        if runs is None:      # (here the realm ends in the rim itself)
            t = (ends[0][3] - .5) / (ends[0][3] - ends[1][3])
            m = tuple(ends[0][q] + (ends[1][q] - ends[0][q]) * t for q in range(4))
            runs = [[ends[0], m], [m, ends[1]]]
        for seg0 in runs:
            if (seg0[0][3] + seg0[1][3]) * .5 < .5:
                u, w = seg0
                parts[ROUGH].poly([(u[0], 0., u[1]), (w[0], 0., w[1]), (w[0], out_y, w[1]), (u[0], out_y, u[1])], (nn[0], 0.0, nn[1]))
                continue
            for s in range(nslab):
                y0, y1 = SLAB * s, SLAB * (s + 1)
                seg = [tuple(p[:3]) for p in seg0]
                f = [p[2] - y0 for p in seg]
                if max(f) < 0 and s > 0:
                    break
                if min(f) < 0 and s > 0:
                    t = f[0] / (f[0] - f[1])
                    m = tuple(seg[0][q] + (seg[1][q] - seg[0][q]) * t for q in range(3))
                    seg = [seg[0], m] if f[0] >= 0 else [m, seg[1]]
                parts[stone(y1)].poly([(seg[0][0], y0, seg[0][1]), (seg[1][0], y0, seg[1][1]), (seg[1][0], y1, seg[1][1]), (seg[0][0], y1, seg[0][1])], (nn[0], 0.0, nn[1]))
    b = bytearray(b'KGLY') + struct.pack('<I', len(parts))
    total = 0
    for i, p in parts.items():
        v, nrm, t = np.array(p.v, float).reshape(-1, 3), np.array(p.n, float).reshape(-1, 3), np.array(p.t, int).reshape(-1, 3)
        keys = np.round(np.concatenate([v * 20000, nrm * 100], 1)).astype(np.int64)
        _, first, inv = np.unique(keys, axis=0, return_index=True, return_inverse=True)
        v, nrm, t = v[first], nrm[first], inv.reshape(-1)[t]
        t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 2] != t[:, 0])]
        assert len(v) < 65536, (i, len(v))
        total += len(t)
        lo, size = v.min(0), np.maximum(np.ptp(v, 0), 1e-6)
        b += ('realm.%d' % i).encode().ljust(8, b'\0') + struct.pack('<II6f', len(v), len(t), *lo, *size)
        b += np.round((v - lo) / size * 65535).astype('<u2').tobytes()
        b += np.concatenate([np.round(nrm * 127), np.zeros((len(nrm), 1))], 1).astype('i1').tobytes()
        b += np.zeros((len(v), 2), 'i1').tobytes()
        b += t.astype('<u2').tobytes()
        b += b'\0' * (-len(b) % 4)
        print('  %-6s %6d points %6d triangles, y %.3f..%.3f' % ((STONES[i][1] if i < ROUGH else ['rough', 'lakes'][i - ROUGH]), len(v), len(t), lo[1], lo[1] + size[1]))
    open(os.path.join(OUT, 'art', 'realm.bin'), 'wb').write(b)
    print('realm.bin %d KB, %d triangles' % (len(b) // 1024, total))

    # the rivers, on the slabs
    def on(p):
        q = [[p[1] - box[1]], [p[0] - box[0]]]
        if (nd.map_coordinates(ins.astype(float), q, order=1)[0]) < .5:
            return None
        y = float(y_of(nd.map_coordinates(sub, q, order=1)[0]))
        return SLAB * (np.floor(y / SLAB) + 1)

    def line(pts):
        P = np.array(pts, float)
        d = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        s = np.arange(0, d[-1], 0.45)
        P = np.stack([np.interp(s, d, P[:, 0]), np.interp(s, d, P[:, 1])], 1)
        P = nd.gaussian_filter1d(P, 1.2, axis=0, mode='nearest')
        runs, cur, last = [], [], None
        for p in P:
            y = on(p) if np.hypot(*(p - MID)) < REACH * .992 else None
            if y is None:
                if len(cur) > 3:
                    runs.append(cur)
                cur, last = [], None
                continue
            y = y if last is None else min(y, last)      # (water does not run uphill, on a table either)
            last = y
            cur.append([round(float((p[0] - MID[0]) * S), 4), round(float(y), 4), round(float((p[1] - MID[1]) * S), 4)])
        if len(cur) > 3:
            runs.append(cur)
        return runs
    rivers = []
    want = {'r070': 3, 'r_xanadu_low_cataracts': 3, 'r107': 3, 'r442': 1, 'r_pher_swit': 1, 'r_e51_qori': 1, 'r272': 1, 'r088': 2, 'r682': 2, 'r182': 1, 'r145': 1, 'r191': 1}
    for q in json.load(open(os.path.join(MODEL, 'rivers.json'), encoding='utf-8')):
        if q['id'] in want:
            for run in line(q['px']):
                rivers.append({'name': q['name'], 'wide': want[q['id']], 'at': run})
    for q in json.load(open(os.path.join(MODEL, 'outlets.json'), encoding='utf-8')):
        if q.get('name') == "Erewhon's lake outlet":
            for run in line(q['px']):
                rivers.append({'name': 'Ālph', 'wide': 3, 'at': run})
    pins = []
    for q in json.load(open(os.path.join(SPHERE, 'towns.json'), encoding='utf-8'))['towns']:
        p = np.array(q['pin_px'], float)
        if q['kind'] == 'lake-town' or np.hypot(*(p - MID)) > REACH * .97:
            continue
        y = on(p)
        pins.append({'name': q['name'].split(' (')[0], 'kind': q['kind'], 'at': [round(float((p[0] - MID[0]) * S), 4), round(float(y if y is not None else out_y), 4), round(float((p[1] - MID[1]) * S), 4)]})
    # the Lower Lake, where the cat lies
    i = lab[int(1597 - box[1]), int(960 - box[0])]
    zz, xx = np.nonzero(lab == i)
    c = np.array([xx.mean() + box[0], zz.mean() + box[1]])
    y = SLAB * (np.floor(float(y_of(level[i])) / SLAB) + 1)
    cat = [round(float((c[0] - MID[0]) * S), 4), round(float(y + .0016), 4), round(float((c[1] - MID[1]) * S), 4)]
    span = [float(np.ptp(xx) * S), float(np.ptp(zz) * S)]
    json.dump({'about': 'the council map (tools/make_realm.py): metres on the table, north is -z', 'cat': cat, 'lake': span, 'rough': out_y, 'rivers': rivers, 'pins': pins},
              open(os.path.join(OUT, 'realm.json'), 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, separators=(',', ':'))
    print('%d rivers, %d pins; the Lower Lake at %s, %.2f x %.2f m' % (len(rivers), len(pins), cat, *span))
    for q in pins:
        print('  ', q['name'], q['kind'], q['at'])


if __name__ == '__main__':
    main()
