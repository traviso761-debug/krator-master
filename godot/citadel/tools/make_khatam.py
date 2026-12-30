#!/usr/bin/env python3
"""The inlay an instrument has round its rose and along its edges: rods of brass, bone, ebony, red wood and bone stained green, three-cornered, glued into a bundle and sawn across like a
loaf (the plain's makers call the bundle a cane). Here the rods are as thick as a finger, since the instrument is a house: the music school of the household (cd_z_harem.gd _school).
data/art/bo_khat.jpg: 1152 x 330 px for .576 x .165 m; it joins itself at the sides.

    cd godot/citadel/tools && python3 make_khatam.py
"""
import math
import numpy as np
from PIL import Image

A, N, S = 16.0, 3, 3                       # a rod's side in pixels, rods from a star's middle to its edge, drawn so much larger
W, H = 1152, 330
BRASS, BONE, EBONY, GREEN, RED = (200, 160, 84), (232, 221, 194), (30, 23, 19), (40, 112, 82), (142, 46, 32)


def main():
    y, x = np.mgrid[0:H * S, 0:W * S].astype(np.float64)
    x, y = (x + 0.5) / S, (y + 0.5) / S
    h = A * math.sqrt(3) / 2
    mid = H / 2
    # which rod: lattice coordinates, and whether it is one that stands on its base
    v = (y - mid) / h
    u = x / A - v * 0.5
    i, j = np.floor(u), np.floor(v)
    fu, fv = u - i, v - j
    up = fu + fv < 1
    cu, cv = i + np.where(up, 1 / 3, 2 / 3), j + np.where(up, 1 / 3, 2 / 3)
    # the nearest star's middle: the stars' own lattice is N (1, 1) and N (-1, 2)
    p, q = (2 * cu + cv) / (3 * N), (cv - cu) / (3 * N)
    best = np.full(x.shape, 1e9)
    ring, out = np.zeros(x.shape), np.zeros(x.shape)
    for dp in (0, 1):
        for dq in (0, 1):
            a, b = np.floor(p) + dp, np.floor(q) + dq
            du, dv = cu - N * (a - b), cv - N * (a + 2 * b)
            d = np.maximum(np.abs(dv), np.maximum(np.abs(du), np.abs(du + dv)))
            near = d < best
            best = np.where(near, d, best)
    ring = np.floor(best)
    out = (best - ring) > 0.5      # its base outward
    c = np.zeros(x.shape + (3,))
    for (r, o), col in {(0, 1): BRASS, (0, 0): BRASS, (1, 0): BONE, (1, 1): EBONY, (2, 0): GREEN, (2, 1): RED}.items():
        c[(ring == r) & (out == bool(o))] = col
    # each rod its own piece of its stuff
    k = (i * 73856093 + j * 19349663 + up * 83492791).astype(np.int64)
    k = ((k ^ (k >> 13)) * 1274126177) & 0x7fffffff
    c *= (0.86 + 0.26 * ((k >> 8) % 1000) / 1000.0)[..., None]
    # glue between them
    e = np.minimum(np.minimum(np.where(up, fu, 1 - fu), np.where(up, fv, 1 - fv)), np.abs(1 - fu - fv)) * h
    c *= (0.45 + 0.55 * np.clip(e / 1.1, 0, 1))[..., None]
    # what holds the bundle on either side: ebony, bone, brass, and a rope of the two
    t = np.minimum(y, H - y)
    for lo, hi, col in ((0, 9, EBONY), (9, 14, BONE), (14, 20, EBONY), (34, 40, EBONY)):
        c[(t >= lo) & (t < hi)] = col
    rope = (t >= 20) & (t < 34)
    s = np.floor((x + np.where(y < mid, 1, -1) * t * 0.9) / 12.0)
    c[rope] = np.where((s % 2 == 0)[rope][:, None], (206, 186, 146), (92, 52, 28))      # (bone and red would be a stick of sugar)
    c[(t >= 40) & (t < 43.5)] = BRASS
    im = Image.fromarray(c.clip(0, 255).astype(np.uint8)).resize((W, H), Image.LANCZOS)
    im.save('../data/art/bo_khat.jpg', quality=93)
    print('bo_khat.jpg', im.size)


if __name__ == '__main__':
    main()
