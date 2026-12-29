#!/usr/bin/env python3
"""LONGSONG'S SITE FOR THE OPEN WORLD (2026-12-24): the monastery's own ground, small enough to read at the load.

The monastery (godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery, the case godot/oidong/ov_monastery.gd builds) lies
on a terrain of its own, inside a world.json of tens of megabytes. The open world shapes its land to it before the monastery is
near (godot/xanadu/xa_longsong_mount.gd), so this writes that ground alone, in the page's frame:
  far    the terrain, 4 m a node: the rock and the ward's terraces as they are seen while nothing is built on them
  open   the same, sunk under every room that lies below it (the palace's base, the Deep Stair, the Vault 62 m down): the
         open world's ground while the monastery stands, so no slope of it crosses a room
and the seat: the drawn world's point for the pin, moved to the nearest level ground clear of the Lotus Mirror's box.
  python openworld/xanadu-sphere/tools/bake_longsong_site.py            writes godot/data/longsong-open/site.json
  python openworld/xanadu-sphere/tools/bake_longsong_site.py --check    is the written file what this makes?
Needs the drawn ground (godot/data/xanadu-drawn, git-ignored) and the case.
"""
import base64
import json
import math
import os
import sys
import zlib

import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
CASE = os.path.join(ROOT, 'godot', 'data', 'world-oidong-highrift', 'places', 'sq80bzd7ep-monastery')
DRAWN = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn')
OUT = os.path.join(ROOT, 'godot', 'data', 'longsong-open', 'site.json')
RY = -0.49964413                 # the valley scene's turn (bake_valley.py 'monastery'): the avenue's gate to the north-west
CELL = 4.0
UNDER = 3.0                      # the open world's ground lies this far under the case's own inside its box (its far chunks'
                                 # cells are 16 m and more, and a chord of one rises over a terrace), eased out to nothing
RIM = 24.0                       # over this far in from the box's edge, where the two grounds meet
ROOM_UNDER = 2.0                 # and this far under a room's floor, out to ROOM_PAD of its walls
ROOM_PAD = 8.0
CLEAR = 60.0                     # metres between the grounds and the Lotus Mirror station's box
PIN = (1228.88, 1621.23)


def jload(p):
    with open(p, encoding='utf-8') as f:
        return json.load(f)


class Drawn:
    def __init__(self):
        d = jload(os.path.join(DRAWN, 'index.json'))
        self.lo, self.hi = d['h_range']
        self.t = {}

    def tile(self, i, j):
        if (i, j) not in self.t:
            with open(os.path.join(DRAWN, 'tiles', 't_%d_%d_h.z' % (i, j)), 'rb') as f:
                q = np.frombuffer(zlib.decompress(f.read()), '<u2').reshape(1001, 1001)
            self.t[(i, j)] = q * ((self.hi - self.lo) / 65535.0) + self.lo
        return self.t[(i, j)]

    def h(self, x, z):
        i, j = int(x // 16000), int(z // 16000)
        t = self.tile(i, j)
        u, v = (x - i * 16000) / 16.0, (z - j * 16000) / 16.0
        a, c = int(u), int(v)
        f, g = u - a, v - c
        return float((t[c, a] * (1 - f) + t[c, a + 1] * f) * (1 - g) + (t[c + 1, a] * (1 - f) + t[c + 1, a + 1] * f) * g)


def turn(px, pz):
    """a page offset in the drawn frame (Godot's Basis(UP, ry))"""
    return px * math.cos(RY) + pz * math.sin(RY), -px * math.sin(RY) + pz * math.cos(RY)


def seat(D, box, pin, lotus, half):
    """the point nearest the pin, on a 25 m grid, whose grounds keep CLEAR of the lotus box, among those within 1.35 times the
    least relief found inside 700 m of the pin"""
    xs = np.linspace(box[0], box[2], 13)
    zs = np.linspace(box[1], box[3], 11)
    off = [turn(x, z) for x in xs for z in zs]
    got = []
    for dx in range(-700, 701, 25):
        for dz in range(-700, 701, 25):
            if math.hypot(dx, dz) > 700:
                continue
            c = (pin[0] + dx, pin[1] + dz)
            if any(abs(c[0] + a - lotus[0]) < half + CLEAR and abs(c[1] + b - lotus[1]) < half + CLEAR for a, b in off):
                continue
            hs = [D.h(c[0] + a, c[1] + b) for a, b in off]
            got.append((max(hs) - min(hs), math.hypot(dx, dz), c, hs))
    least = min(g[0] for g in got)
    return min((g for g in got if g[0] <= least * 1.35), key=lambda g: g[1])


def make():
    w = jload(os.path.join(CASE, 'world.json'))
    im = jload(os.path.join(CASE, 'interiors.json'))
    g = w['terrain']['grid']
    H = np.frombuffer(base64.b64decode(g['heights']['b64']), '<f4').reshape(int(g['nz']), int(g['nx'])).astype(float)
    k = int(round(CELL / float(g['step'])))
    far = H[::k, ::k].copy()
    nz, nx = far.shape
    x0, z0 = float(g['x0']), float(g['z0'])
    # (the lowest of the case's own nodes a 4 m cell round each of these: a coarse slope must not rise through the fine one)
    low = far.copy()
    for a in range(-k, k + 1):
        for b in range(-k, k + 1):
            jj = np.clip(np.arange(nz) * k + a, 0, H.shape[0] - 1)
            ii = np.clip(np.arange(nx) * k + b, 0, H.shape[1] - 1)
            low = np.minimum(low, H[np.ix_(jj, ii)])
    d_in = np.minimum(np.minimum.outer(np.arange(nz), np.arange(nx)),
                      np.minimum.outer(np.arange(nz)[::-1], np.arange(nx)[::-1])) * CELL
    t = np.clip(d_in / RIM, 0.0, 1.0)
    opn = far * (1.0 - t) + (low - UNDER) * t - 0.05
    X = x0 + np.arange(nx) * CELL
    Z = z0 + np.arange(nz) * CELL
    rooms = 0
    for r in im['rooms']:
        b = r['box']
        m = np.outer((Z >= b[2] - ROOM_PAD) & (Z <= b[5] + ROOM_PAD), (X >= b[0] - ROOM_PAD) & (X <= b[3] + ROOM_PAD))
        sunk = m & (opn > b[1] - ROOM_UNDER)
        rooms += bool(sunk.any())
        opn[sunk] = b[1] - ROOM_UNDER
    # what stands over the ground, a box a room (dm; 0 the lower ward, 1 the White Palace, 2 the Red): its shape from far off
    mass = []
    for r in im['rooms']:
        b = r['box']
        if b[4] < 0.0 or b[1] < -9.0 or r.get('vault'):
            continue
        rid = str(r.get('id', ''))
        mass.append([int(round(v * 10)) for v in b[:6]] + [2 if rid.startswith('rp.') else 1 if rid.startswith('wp.') else 0])
    D = Drawn()
    st = jload(os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere', 'biomes', 'oidong_valley.json'))['stations']
    lm, ps = st['lotus-mirror'], st['passes']
    lotus = lm['drawn']
    # the drawn metres a model pixel here, from the two stations either side (the world map's own scale at this place)
    sx = (lotus[0] - ps['drawn'][0]) / (lm['px'][0] - ps['px'][0])
    sz = (lotus[1] - ps['drawn'][1]) / (lm['px'][1] - ps['px'][1])
    pin = (lotus[0] + (PIN[0] - lm['px'][0]) * sx, lotus[1] + (PIN[1] - lm['px'][1]) * sz)
    box = [x0, z0, x0 + (nx - 1) * CELL, z0 + (nz - 1) * CELL]
    rel, d, c, hs = seat(D, box, pin, lotus, 340.0)
    rim = np.concatenate([far[0], far[-1], far[:, 0], far[:, -1]])
    rg = []
    for i in range(nx):
        for zz in (box[1], box[3]):
            a, b = turn(X[i], zz)
            rg.append(D.h(c[0] + a, c[1] + b))
    for j in range(nz):
        for xx in (box[0], box[2]):
            a, b = turn(xx, Z[j])
            rg.append(D.h(c[0] + a, c[1] + b))
    y = float(np.median(rg) - np.median(rim))
    cm = lambda A: base64.b64encode(np.round(A * 100.0).astype('<i2').tobytes()).decode('ascii')
    return {'format': 'krator-longsong-site', 'version': 1, 'from': 'openworld/xanadu-sphere/tools/bake_longsong_site.py',
            'case': 'res://data/world-oidong-highrift/places/sq80bzd7ep-monastery', 'pin_px': list(PIN),
            'pin_drawn': [round(pin[0], 1), round(pin[1], 1)], 'seat_drawn': [round(c[0], 1), round(c[1], 1)], 'moved_m': round(d, 1),
            'relief_m': round(rel, 1), 'ry': RY, 'y': round(y, 2), 'lotus_drawn': lotus, 'lotus_half': 340.0,
            'grid': {'x0': x0, 'z0': z0, 'cell': CELL, 'nx': nx, 'nz': nz, 'unit': 'cm, int16, row j from z0', 'far': cm(far), 'open': cm(opn)},
            'rooms_sunk': rooms, 'mass': mass}


def main():
    d = make()
    s = json.dumps(d, separators=(',', ':')) + '\n'
    print({k: v for k, v in d.items() if k not in ('grid', 'mass')}, len(d['mass']), 'masses')
    if '--check' in sys.argv:
        with open(OUT, encoding='utf-8') as f:
            same = f.read() == s
        print('site.json', 'ok' if same else 'DIFFERS')
        return 0 if same else 1
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(s)
    print(OUT, len(s) // 1024, 'KB')
    return 0


if __name__ == '__main__':
    sys.exit(main())
