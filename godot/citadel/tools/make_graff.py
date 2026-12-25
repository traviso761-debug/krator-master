#!/usr/bin/env python3
"""THE GRAND VIZIER'S WALLS (godot/citadel, PLAN.md 2a): what is scratched into them. Two coats of lime, a white one over one that is black with charcoal, and the white
taken off again in lines while it is wet: the marble the Treasury could not pay for. No drawing here is copied from anywhere: each is reckoned from a solid that is not
there, with a light on it that never moves, and then turned into lines the way an engraver would. The light is the sun's as it stands on the west front at half past two
on the first day of the year (azimuth 318, 24 degrees up): at that hour what is drawn throws the shadows it would throw, and at every other hour the house lies.

  sg_front   31.0 x 7.92 m   the front: piers, three doors, and through four arches a hall of columns. Reckoned for ONE eye (EYE below), which stands in the last arch of
                             the Long Passage, across the Chasm: from there the hall is as deep as it is not
  sg_point   2.46 x 1.64 m   blocks cut to a point, the rest of the house (repeats)
  sg_corn    2.46 x 1.30 m   the cornice of cells under every eave (repeats along the wall)
  sg_win     1.90 x 2.50 m   a window (six of the nine on the east side are this one)

White = the white coat is still there. Grey PNG/JPG, read by shaders/cd_graff.gdshader.   python3 tools/make_graff.py [names]"""
import os, sys
import numpy as np
from PIL import Image

ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
F = np.float32
RNG = np.random.default_rng(1816)


TO_SUN = (-0.683, 0.4035, 0.609)               # as one looks at the wall: from the left, from above, from behind one


def grid(w, h, x0, x1, y0, y1):
    x = (np.arange(w, dtype=F) + 0.5) / w * (x1 - x0) + x0
    y = y1 - (np.arange(h, dtype=F) + 0.5) / h * (y1 - y0)
    return np.meshgrid(x, y)


def noise(shape, cell, tile=False):
    """soft noise, -1..1, `cell` pixels to a wave"""
    h, w = shape
    gh, gw = max(2, int(round(h / cell))), max(2, int(round(w / cell)))
    g = RNG.uniform(-1, 1, (gh + 1, gw + 1)).astype(F)
    if tile:
        g[-1, :] = g[0, :]
        g[:, -1] = g[:, 0]
    y = np.linspace(0, gh, h, endpoint=False, dtype=F)
    x = np.linspace(0, gw, w, endpoint=False, dtype=F)
    iy, ix = y.astype(int), x.astype(int)
    fy, fx = y - iy, x - ix
    fy = (fy * fy * (3 - 2 * fy))[:, None]
    fx = (fx * fx * (3 - 2 * fx))[None, :]
    a, b = g[iy][:, ix], g[iy][:, ix + 1]
    c, d = g[iy + 1][:, ix], g[iy + 1][:, ix + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def engrave(T, s, f, gap=5.4, s0=0.026):
    """tone T (0 black .. 1 white) as lines at equal s; f: how much s changes in a pixel. Lines keep about `gap` pixels between them: where they would crowd every second
    one ends, as an engraver has it"""
    f = np.clip(f, 1e-6, 1e3)
    S = s0 * np.exp2(np.ceil(np.log2(gap * f / s0) - 0.5))
    t = s / S
    tri = np.abs(t - np.floor(t) - 0.5) * 2.0
    e = np.clip(2.0 * f / S, 0.02, 1.0)
    T = np.power(np.clip(T, 0.0, 1.0), 1.55)          # (from afar it is the lime itself that is averaged, not what the eye makes of it)
    return np.clip((T - tri) / e + 0.5, 0.0, 1.0)


def slope(s):
    gy, gx = np.gradient(s)
    return np.hypot(gx, gy)


def persian(u):
    """a four-centred arch, 1 at the crown and 0 at the springing, u = 0..1 from the middle"""
    u = np.clip(np.abs(u), 0.0, 1.0)
    return 0.60 * (1.0 - u) + 0.40 * np.sqrt(np.maximum(0.0, 1.0 - u * u))


def save(name, M, jpg=False):
    a = (np.clip(M, 0, 1) * 255.0 + 0.5).astype(np.uint8)
    p = os.path.join(ART, name + ('.jpg' if jpg else '.png'))
    im = Image.fromarray(a, 'L')
    im.save(p, quality=90) if jpg else im.save(p, optimize=True)
    print(name, a.shape[1], 'x', a.shape[0], 'mean %.2f' % (a.mean() / 255.0), os.path.getsize(p) // 1024, 'KB')


# ------------------------------------------------------------------ blocks cut to a point
BW, BH = 0.82, 0.41


def point(x, y, px, seed_noise=None):
    """the blocks at x, y (metres; y = 0 is a joint): lines and all"""
    row = np.floor(y / BH)
    u = x + BW * 0.5 * np.mod(row, 2.0)
    col = np.floor(u / BW)
    a = u - (col + 0.5) * BW
    b = y - (row + 0.5) * BH
    ex, ey = BW * 0.5 - np.abs(a), BH * 0.5 - np.abs(b)
    side = ex < ey
    T = np.where(side, np.where(a < 0, 0.99, 0.26), np.where(b > 0, 0.86, 0.42)).astype(F)
    # the lower faces pick up what comes back from the ground, no two blocks are the same
    h = np.mod(np.sin(row * 12.9898 + np.mod(col, 3.0) * 78.233) * 43758.5453, 1.0)
    T = T + (h - 0.5) * 0.10 + np.where(side, 0.0, np.where(b > 0, 0.0, 0.16 * np.abs(a) / (BW * 0.5)))
    if seed_noise is not None:
        T = T + 0.07 * seed_noise
    M = engrave(T, np.where(side, a, b), np.full_like(x, px), 5.0, 0.0205)
    e = np.minimum(ex, ey)
    M = np.minimum(M, np.clip((e - 0.007) / px + 0.5, 0, 1))                       # the joint
    r = np.abs(ex - ey) * 0.7071
    M = np.minimum(M, np.clip((r - 0.0022) / px + 0.5, 0, 1))                      # the ridges
    return M


def do_point():
    w, h = 1536, 1024
    x, y = grid(w, h, 0.0, BW * 3, 0.0, BH * 4)
    save('sg_point', point(x, y, BW * 3 / w, noise(x.shape, 60, True)))


# ------------------------------------------------------------------ a solid seen straight on: lit from the upper left, with the shadows it throws
def relief(z, px, reach):
    """z: how far each point stands out (metres), px metres to a pixel. Returns tone"""
    gy, gx = np.gradient(z, px)
    n = np.stack([-gx, gy, np.ones_like(z)], -1)      # (rows run down)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    l = np.array(TO_SUN, dtype=F)
    l /= np.linalg.norm(l)
    T = np.clip((n * l).sum(-1), 0, 1) / l[2]
    lit = np.ones_like(z)
    m = int(reach / px)
    for q in range(2, m, max(1, m // 60)):
        dx, dy = int(round(q * l[0] / np.hypot(l[0], l[1]))), int(round(q * l[1] / np.hypot(l[0], l[1])))
        rise = q * px * l[2] / np.hypot(l[0], l[1])
        # the point toward the light: x + dx, up by dy rows
        s = np.roll(np.roll(z, -dx, 1), dy, 0)
        if dy > 0:
            s[:dy] = -9.0
        lit = np.minimum(lit, np.clip(1.0 - (s - z - rise) / 0.012, 0.0, 1.0))
    return T, lit, n


def corn_z(x, y):
    """three tiers of cells, each standing out over the last; y = 0 its foot, 1.30 its top"""
    z = np.full_like(x, -0.02)
    CW, CH = 0.41, 0.34
    for t in range(3):
        y0 = 0.10 + t * CH
        out = 0.10 + 0.15 * t
        u = np.mod(x + CW * 0.5 * (t % 2), CW) - CW * 0.5
        v = (y - y0) / CH
        w = np.sqrt(np.clip(v, 0, 1))                     # a cell opens as it rises, to a point below
        hw = CW * 0.5 * np.clip(0.14 + 1.05 * w, 0, 1)
        q = np.clip(np.abs(u) / np.maximum(hw, 1e-4), 0, 1)
        hollow = 0.16 * np.sqrt(np.maximum(0.0, 1.0 - q * q)) * np.sin(np.clip(v, 0, 1) * np.pi * 0.62 + 0.35)
        cell = out - 0.02 + 0.15 * np.clip(v, 0, 1) ** 1.6 - hollow
        z = np.where((v >= 0) & (v <= 1) & (np.abs(u) < hw), np.maximum(z, cell), np.where(v > 1, out + 0.13, np.where((v >= 0) & (v <= 1), out - 0.13 + 0.02 * t, z)))
    y1 = 0.10 + 3 * CH
    z = np.where(y > y1, 0.58, z)
    z = np.where(y > y1 + 0.07, 0.64, z)
    z = np.where(y < 0.10, 0.05 * np.sqrt(np.clip(1.0 - ((y - 0.05) / 0.05) ** 2, 0, 1)), z)
    return z


def corn(x, y, px, nz):
    z = corn_z(x, y)
    T, lit, n = relief(z, px, 0.55)
    T = (0.16 + 0.80 * T * lit) + 0.06 * nz
    s = np.where(np.abs(n[..., 0]) > np.abs(n[..., 1]), x, y)
    M = engrave(np.clip(T, 0.04, 1.0), s, np.full_like(x, px), 5.0, 0.0205)
    edge = np.hypot(*np.gradient(z)) > 0.035
    return np.where(edge, 0.0, M)


def do_corn():
    w, h = 1536, 812
    x, y = grid(w, h, 0.0, 2.46, 0.0, 1.30)
    save('sg_corn', corn(x, y, 2.46 / w, noise(x.shape, 60, True)))


# ------------------------------------------------------------------ a window, seen from the street
def do_win():
    w, h = 1140, 1500
    X, Y = 1.90, 2.50
    x, y = grid(w, h, -X / 2, X / 2, 0.0, Y)
    px = X / w
    nz = noise(x.shape, 50)
    # a frame that leans in, a hood of three steps over it, a deep reveal, in it two leaves of lattice, one of them a hand's breadth open
    hw = 0.62 - 0.05 * (y - 0.35) / 1.65
    z = np.zeros_like(x)
    fr = (np.abs(x) < hw + 0.17) & (y > 0.23) & (y < 2.10)
    z = np.where(fr, 0.05, z)
    z = np.where((np.abs(x) < hw + 0.30) & (y > 0.12) & (y < 0.25), 0.13, z)
    for j in range(3):
        z = np.where((np.abs(x) < hw + 0.20 + 0.07 * j) & (y > 2.08 + 0.09 * j) & (y < 2.17 + 0.09 * j), 0.08 + 0.07 * j, z)
    hole = (np.abs(x) < hw) & (y > 0.35) & (y < 2.0)
    q = 0.118
    a = np.abs(np.mod((x + y * 0.5) / q, 1.0) - 0.5)
    b = np.abs(np.mod((x - y * 0.5) / q, 1.0) - 0.5)
    c = np.abs(np.mod(y / (q * 0.5) / 1.0, 1.0) - 0.5) * 0.5
    bars = np.minimum(a, b) * q * 0.894 < 0.0115
    stile = (np.abs(np.abs(x) - 0.03) < 0.028) | (np.abs(x) > hw - 0.07) | (y < 0.43) | (y > 1.92) | (np.abs(y - 1.18) < 0.035)
    z = np.where(hole, np.where(stile, -0.26, np.where(bars, -0.275, -0.80)), z)
    T, lit, n = relief(z, px, 0.75)
    T = np.where(hole & ~stile & ~bars, 0.05, 0.14 + 0.80 * T * lit) + 0.05 * nz
    s = np.where(fr & ~hole & (np.abs(x) > hw - 0.001) & (y > 0.23) & (y < 2.08), x, y)
    M = engrave(np.clip(T, 0.03, 1.0), s, np.full_like(x, px), 5.0, 0.0205)
    ed = np.hypot(*np.gradient(z)) > 0.02
    M = np.where(ed, 0.0, M)
    out = (np.abs(x) > hw + 0.36) | (y > 2.42) | (y < 0.10)
    # what lies round it is the wall's own blocks: left white here, the wall is drawn under it
    save('sg_win', np.where(out, 1.0, M))


# ------------------------------------------------------------------ the front
L, Y0, Y1 = 31.0, 0.50, 8.42
FLOOR = 0.55                                    # the hall's floor, over the wall's foot
EYE = (7.0, 6.12 - 0.4 - FLOOR, 37.1)           # along the wall, over that floor, before the wall
ARCH = (3.3, 11.5, 19.7, 27.9)
HALF, SPRING, RISE = 2.3, 3.62, 2.12
DOORS = (7.4, 15.6, 23.8)                       # the first of them is a door
THICK = 0.9
CELL, COL0, ROW0 = 4.1, 5.35, 3.0               # the columns of the hall
VS, VR, VA = 4.2, 1.95, 1.79                    # its vaults: springing, rise, half width between columns
SUN = (TO_SUN[0] / TO_SUN[1], 1.0, -TO_SUN[2] / TO_SUN[1])      # toward the light, a metre up (z goes into the wall)
CROWN = VS + VR


def eye_open(i, j):
    h = np.mod(np.sin(i * 127.1 + j * 311.7) * 43758.5453, 1.0)
    return (np.mod(i + j, 2.0) < 0.5) & (h > 0.18)


def in_shaft(x, y, z):
    t = CROWN - y
    a, b = x + SUN[0] * t, z + SUN[2] * t
    i, j = np.floor((a - COL0) / CELL), np.floor((b - ROW0) / CELL)
    u, v = a - COL0 - (i + 0.5) * CELL, b - ROW0 - (j + 0.5) * CELL
    return (np.hypot(u, v) < 0.80) & eye_open(i, j) & (b > ROW0 - CELL)


def in_arch(x, y):
    a = x - np.array(ARCH, dtype=F)[np.argmin(np.abs(x[..., None] - np.array(ARCH, dtype=F)), -1)]
    return (np.abs(a) < HALF) & (y > 0.0) & (y < SPRING + RISE * persian(a / HALF))


def in_sun(x, y, z):
    """does the sun reach that point of the hall through the arches, past the columns?"""
    u, v = TO_SUN[0] / TO_SUN[2], TO_SUN[1] / TO_SUN[2]
    on = in_arch(x + u * z, y + v * z) & in_arch(x + u * (z - THICK), y + v * (z - THICK))
    for j in range(5):
        zc = ROW0 + CELL * j
        w = z - zc
        a, b = x + u * w, y + v * w
        d = np.abs(a - COL0 - CELL * np.round((a - COL0) / CELL)) / np.hypot(1.0, u)
        on &= ~((w > 0.36) & (d < col_r(np.maximum(b, 0.0))) & (b < VS))
    return on & (z < 16.0)


def ceiling(x, z):
    u = np.abs(np.mod(x - COL0, CELL) - CELL * 0.5)
    v = np.abs(np.mod(z - ROW0, CELL) - CELL * 0.5)
    a = VS + VR * np.where(u < VA, persian(u / VA), 0.0)
    b = VS + VR * np.where(v < VA, persian(v / VA), 0.0)
    return a, b


def col_r(y):
    return np.interp(y, [-1, 0.0, 0.13, 0.14, 0.24, 0.30, 0.34, 1.6, 3.46, 3.50, 3.56, 3.62, 3.80, 4.02, 4.06, 4.21, 4.3], [0.45, 0.45, 0.45, 0.36, 0.38, 0.32, 0.275, 0.285, 0.235, 0.30, 0.30, 0.24, 0.30, 0.44, 0.47, 0.47, 0.0]).astype(F)


def hall(px, py):
    """what the eye sees through a point of the wall that is not there: tone and lines"""
    ex, ey, D = EYE
    m, q = (px - ex) / D, (py - ey) / D
    best = np.full(px.shape, 1e9, dtype=F)
    T = np.zeros_like(px)
    s = np.zeros_like(px)
    kind = np.zeros(px.shape, dtype=np.int32)
    # the thickness of the wall
    cx = np.array(ARCH, dtype=F)[np.argmin(np.abs(px[..., None] - np.array(ARCH, dtype=F)), -1)]
    for i in range(1, 25):
        z = THICK * i / 24.0
        x, y = px + m * z - cx, py + q * z
        out = (np.abs(x) > HALF) | (y > SPRING + RISE * persian(x / HALF)) & (y > SPRING)
        new = out & (best > 1e8)
        best = np.where(new, z, best)
    r = best < 1e8
    x, y = px + m * best - cx, py + q * best
    tone = np.where(y > SPRING + 0.1, np.where(x > 0, 0.62, 0.26), np.where(x > 0, 0.94, 0.30))
    T = np.where(r, tone, T)
    s = np.where(r, best * 0.7, s)
    kind = np.where(r, 1, kind)
    # the floor
    with np.errstate(divide='ignore', invalid='ignore'):
        zf = np.where(py < ey - 1e-4, -py / np.minimum(q, -1e-9), 1e9)
    f = (zf < best) & (zf < 400.0)
    best = np.where(f, zf, best)
    kind = np.where(f, 2, kind)
    # the columns, row by row
    for j in range(24):
        zc = ROW0 + CELL * j
        x, y = px + m * zc, py + q * zc
        i = np.round((x - COL0) / CELL)
        d = x - (COL0 + CELL * i)
        r = col_r(y)
        k = np.sqrt(1.0 + m * m)
        p = np.abs(d) / k
        hit = (p < r) & (y >= 0.0) & (y < VS + 0.02)
        z = zc - np.sqrt(np.maximum(0.0, r * r - p * p)) - d * m / (k * k)
        hit &= z < best
        best = np.where(hit, z, best)
        kind = np.where(hit, 3 + j, kind)
    # the vaults
    todo = (kind != 1) & (np.maximum(py, py + q * 6.0) > VS - 0.02)
    idx = np.nonzero(todo)
    if idx[0].size:
        a, b, c, e, lim = px[idx], py[idx], m[idx], q[idx], best[idx]
        z = np.full(a.shape, THICK, dtype=F)
        got = np.full(a.shape, 1e9, dtype=F)
        live = np.ones(a.shape, dtype=bool)
        while z.max() < 95.0 and live.any():
            y = b + e * z
            u, v = ceiling(a + c * z, z)
            hit = live & (y > np.maximum(u, v)) & (z < lim)
            got[hit] = z[hit]
            live &= ~hit & (z < lim) & (y > VS - 0.05)
            z = z + 0.035 + 0.0035 * z
        w = got < 1e8
        g2 = np.full(px.shape, 1e9, dtype=F)
        g2[idx] = got
        w = g2 < best
        best = np.where(w, g2, best)
        kind = np.where(w, 90, kind)
    z = np.minimum(best, 400.0)
    x, y = px + m * z, py + q * z
    lit = np.maximum(in_shaft(x, np.maximum(y, 0.0), z), in_sun(x, np.maximum(y, 0.01), z)).astype(F)
    day = np.exp(-z / 7.5)
    # the floor: squares of two stones
    chk = np.mod(np.floor((x - COL0) / (CELL / 5)) + np.floor((z - ROW0) / (CELL / 5)), 2.0)
    t2 = np.where(chk < 0.5, 1.0, 0.46) * (0.17 + 0.62 * day + 0.95 * lit)
    T = np.where(kind == 2, t2, T)
    s = np.where(kind == 2, z, s)
    # the columns: round
    col = (kind >= 3) & (kind < 90)
    zc = ROW0 + CELL * (kind - 3)
    i = np.round((x - COL0) / CELL)
    nx, nzz = x - (COL0 + CELL * i), z - zc
    ln = np.hypot(nx, nzz) + 1e-6
    nx, nzz = nx / ln, nzz / ln
    t3 = 0.10 + day * (0.10 + 0.46 * np.clip(-nzz * 0.75 - nx * 0.55, 0, 1)) + 0.62 * lit * np.clip(-0.683 * nx - 0.609 * nzz, 0, 1) + 0.16 * np.clip(-nzz * 0.5 + nx * 0.5, 0, 1)
    T = np.where(col, t3, T)
    s = np.where(col, np.arctan2(nx, -nzz) * 0.36, s)
    # the vaults: lines along their courses
    v = kind == 90
    a, b = ceiling(x, z)
    along = a > b
    t4 = 0.07 + 0.34 * day + 0.10 * np.where(along, 1.0, 0.4) + 0.05 * np.sin(z * 0.7)
    T = np.where(v, t4, T)
    s = np.where(v, np.where(along, z, x), s)
    # the light that stands in the air under each eye of the vault
    acc = np.zeros_like(px)
    zz = np.minimum(z, 70.0)
    for i in range(110):
        t = (i + 0.5) / 110.0
        t = t * t * 0.55 + t * 0.45
        w = zz * t
        dz = zz * (2 * t * 0.0 + (((i + 1) / 110.0) ** 2 - (i / 110.0) ** 2) * 0.55 + 0.45 / 110.0)
        acc += in_shaft(px + m * w, py + q * w, w) * dz
    T = np.where(kind == 1, T, np.minimum(T, 0.93) + 0.62 * (1.0 - np.exp(-0.42 * acc)) * (1.0 - 0.75 * np.clip(T, 0, 1)))
    # far off it is all one grey
    T = np.where(kind == 1, T, 0.13 + (T - 0.13) * np.exp(-z / 130.0))
    return T, s, kind, z


def room(px, py, c):
    """behind the doors that are none: a passage, a step up, a room with a window in it"""
    ex, ey, D = EYE
    m, q = (px - ex) / D, (py - ey) / D
    T = np.full(px.shape, 0.05, dtype=F)
    s = np.zeros_like(px)
    best = np.full(px.shape, 1e9, dtype=F)
    planes = [('x', -1.25), ('x', 1.25), ('y', 0.0), ('y', 3.3), ('z', 9.0)]
    for ax, v in planes:
        with np.errstate(divide='ignore', invalid='ignore'):
            z = {'x': (v + c - px) / m, 'y': (v - py) / q, 'z': np.full_like(px, v)}[ax]
        z = np.where(z > 0.02, z, 1e9)
        w = z < best
        x, y = px + m * z - c, py + q * z
        if ax == 'y' and v == 0.0:
            t = np.where(np.mod(np.floor(x / 0.6) + np.floor(z / 0.6), 2) < 0.5, 0.85, 0.42) * (0.25 + 0.75 * np.exp(-z / 3.0) + 0.6 * (np.abs(x) < 0.45) * (z > 5.0))
            u = z
        elif ax == 'z':
            t = np.where((np.abs(x) < 0.45) & (y > 0.5) & (y < 2.5), 1.0, 0.16)
            u = y
        else:
            t = np.where(ax == 'x', 0.42 if v > 0 else 0.22, 0.12) * (0.3 + np.exp(-z / 4.0))
            u = z if ax == 'x' else x
        best = np.where(w, z, best)
        T = np.where(w, t, T)
        s = np.where(w, u, s)
    return T, s, best


def arch_line():
    x = -HALF * np.cos(np.linspace(0.0, np.pi, 221))      # (close together where it springs)
    top = np.stack([x, SPRING + RISE * persian(x / HALF)], -1)
    y = np.linspace(0, SPRING, 41)[:-1]
    return np.concatenate([np.stack([np.full_like(y, -HALF), y], -1), top, np.stack([np.full_like(y, HALF), y[::-1]], -1)]).astype(F)


def do_front(w=6144):
    h = int(round(w * (Y1 - Y0) / L))
    x, y = grid(w, h, 0.0, L, Y0, Y1)
    px = L / w
    nz = noise(x.shape, 34)
    slow = noise(x.shape, 240)
    Y = y - FLOOR
    # the wall itself: the same blocks as round the corner, a cornice, a string under it
    M = point(x, y - 0.55, px, nz)
    # round each arch: a ring of stones cut to a point too, a roll on either side of it
    line = arch_line()
    seg = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(line, axis=0).T))]).astype(F)
    for c in ARCH:
        i0, i1 = max(0, int((c - HALF - 0.75) / px)), min(w, int((c + HALF + 0.75) / px))
        X, YY = x[:, i0:i1] - c, Y[:, i0:i1]
        inside = (np.abs(X) < HALF) & (YY < np.where(YY > SPRING, SPRING + RISE * persian(X / HALF), 1e9)) & (YY > 0.0)
        d = np.full(X.shape, 1e9, dtype=F)
        at = np.zeros_like(X)
        for j in range(0, len(line) - 1):
            a, b = line[j], line[j + 1]
            e = b - a
            t = np.clip(((X - a[0]) * e[0] + (YY - a[1]) * e[1]) / (e @ e), 0, 1)
            q = np.hypot(X - a[0] - t * e[0], YY - a[1] - t * e[1])
            k = q < d
            d = np.where(k, q, d)
            at = np.where(k, seg[j] + t * np.hypot(*e), at)
        ring = ~inside & (d < 0.62) & (YY > 0.0)
        n = 41                                       # (a stone at the crown)
        V = seg[-1] / n
        u = np.mod(at, V) - V * 0.5
        top = np.abs(at - seg[-1] * 0.5) < 0.012     # (over the point all is nearest to the point: there the stone is as wide as it looks)
        u = np.where(top, X, u)
        r = d - 0.30
        ex, ey = V * 0.5 - np.abs(u), 0.20 - np.abs(r)
        side = ex < ey
        # (each stone's four faces, turned with it: their light is reckoned)
        ga, gb = np.gradient(at, axis=1), -np.gradient(at, axis=0)
        ln = np.maximum(np.hypot(ga, gb), 1e-6)
        ga, gb = np.where(top, 1.0, ga / ln), np.where(top, 0.0, gb / ln)              # along the ring
        ra, rb = -gb, ga                                                                # and out of it
        ra, rb = np.where(ra * X + rb * (YY - 1.8) < 0, -ra, ra), np.where(ra * X + rb * (YY - 1.8) < 0, -rb, rb)
        fx = np.where(side, np.sign(u) * ga, np.sign(r) * ra)
        fy = np.where(side, np.sign(u) * gb, np.sign(r) * rb)
        T = np.clip(0.18 + 0.95 * (0.53 * (fx * TO_SUN[0] + fy * TO_SUN[1]) + 0.85 * TO_SUN[2]), 0.12, 1.0) + 0.07 * nz[:, i0:i1]
        R = engrave(T, np.where(side, u, r), np.full_like(X, px), 5.0, 0.0205)
        R = np.minimum(R, np.clip((np.minimum(ex, np.abs(ey)) - 0.006) / px + 0.5, 0, 1))
        roll = np.abs(r) > 0.20                      # the two rolls
        a = np.where(r > 0, r - 0.26, r + 0.25) / 0.05
        R = np.where(roll, engrave(np.clip(0.62 - 0.55 * a, 0.05, 1.0), d, np.full_like(X, px), 5.0, 0.0205), R)
        R = np.where((np.abs(d - 0.62) < 0.006) | (np.abs(d - 0.004) < 0.006), 0.0, R)
        M[:, i0:i1] = np.where(ring, R, M[:, i0:i1])
        jj = np.nonzero(inside.any(1))[0]
        j0, j1 = jj[0], jj[-1] + 1
        T, s, kind, z = hall(x[j0:j1, i0:i1], Y[j0:j1, i0:i1])
        f = slope(s)
        T = np.clip(T + 0.05 * nz[j0:j1, i0:i1] + 0.03 * slow[j0:j1, i0:i1], 0.03, 1.0)
        H = engrave(T, s, f, 4.6, 0.02)
        far = np.exp(-z / 60.0)
        gy, gx = np.gradient(np.log(np.maximum(z, 0.05)))
        dk = np.abs(np.gradient(kind.astype(F))[0]) + np.abs(np.gradient(kind.astype(F))[1])
        edge = (dk > 0) & (np.hypot(gx, gy) > 0.02)
        H = np.where(edge, H * (1.0 - 0.85 * far), H)
        sub = M[j0:j1, i0:i1]
        M[j0:j1, i0:i1] = np.where(inside[j0:j1], H, sub)
        print('arch', c, 'tone %.2f' % T[inside[j0:j1]].mean())
    # the doors: a frame of slate, and behind two of them a passage; the first is left for the real one
    for n, c in enumerate(DOORS):
        X = x - c
        fr = (np.abs(X) < 0.99) & (Y < 3.04) & (Y > -0.02)
        op = (np.abs(X) < 0.80) & (Y < 2.85) & (Y > 0.02)
        M = np.where(fr, engrave(0.16 + 0.05 * nz, np.where(Y > 2.85, Y, x), np.full_like(x, px), 5.0, 0.0205), M)
        hood = (np.abs(X) < 1.24) & (Y >= 3.04) & (Y < 3.40)
        st = np.floor((Y - 3.04) / 0.12)
        hood &= np.abs(X) < 1.06 + 0.09 * st
        v = np.mod(Y - 3.04, 0.12) / 0.12
        M = np.where(hood, engrave(0.30 + 0.66 * v + 0.05 * nz, y, np.full_like(x, px), 5.0, 0.0205), M)
        if n:
            i0, i1 = int((c - 0.8) / px), int((c + 0.8) / px)
            T, s, z = room(x[:, i0:i1], Y[:, i0:i1], c)
            R = engrave(np.clip(T + 0.05 * nz[:, i0:i1], 0.03, 1.0), s, slope(s), 4.6, 0.02)
            M[:, i0:i1] = np.where(op[:, i0:i1], R, M[:, i0:i1])
    # the string, the cornice
    top = Y1 - 1.30
    b = (y > top - 0.12) & (y <= top)
    M = np.where(b, engrave(np.clip(0.2 + 0.85 * (y - top + 0.12) / 0.12, 0, 1), y, np.full_like(x, px), 5.0, 0.0205), M)
    j1 = int((Y1 - top) / px)
    M[:j1] = corn(np.mod(x[:j1], 2.46 * 13), y[:j1] - top, px, nz[:j1])
    save('sg_front', M, True)


ALL = {'sg_point': do_point, 'sg_corn': do_corn, 'sg_win': do_win, 'sg_front': do_front}
if __name__ == '__main__':
    for n in (sys.argv[1:] or list(ALL)):
        ALL[n]()
