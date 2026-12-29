#!/usr/bin/env python3
"""THE WALLS OF THE ROOM OF MAPS (2026-12-29): what one would see of the country from the highest roof, all the way round, if the house were not there.

    godot --headless --path godot -s res://citadel/tools/dump_round.gd -- <round.raw>
    python3 make_round.py <round.raw>          ->  data/art/tr_round.webp, sg_round.webp   (numpy, scipy, Pillow)
    python3 make_round.py <round.raw> cartoon  ->  data/art/pi_cartoon.jpg: the drawing for three of the walls, on paper

They are no pictures but tables that shaders/cd_round.gdshader draws from, so that a line is sharp however near one stands. The four walls lie side by side, north east south
west, HALF m to either side of the middle, FOOT..HEAD m over the floor; seen from the middle of the room at the height of the eyes (H0). In each point of the first: red and
green the height of the ground one sees there over the lake (16 bits, STEP m, from LOW; 65535 the sky), blue how the light lies on it (from the upper left of whoever looks at
it, all the way round, which no sun has ever done), alpha how far it is to the next crest (sixteenths of a point of this table; 128 on it, over it on the near side, under it
on the far one). In the second: how far off it is (by the logarithm, NEAR..FAR)."""
import sys, struct
import numpy as np
from PIL import Image
from scipy import ndimage as nd

W, H = 1024, 512            # (a wall)
SS = 4
HALF, FOOT, HEAD, H0 = 6.75, 0.15, 5.75, 1.6
EYE = 57.0                  # m, in the world: a standing man's eyes on the highest roof
LAKE = -170.0
MID = (15.25, 177.75)      # (as in dump_round.gd)
STEP, LOW = 0.05, -500.0
NEAR, FAR = 100.0, 21500.0


def read(path):
    b = open(path, 'rb').read()
    na, nr = struct.unpack('<II', b[:8])
    r = np.frombuffer(b[8:8 + 4 * nr], '<f4').astype(np.float64)
    return r, np.frombuffer(b[8 + 4 * nr:], '<f4').reshape(na, nr).astype(np.float64) - LAKE


def bed(r, h):
    """the lake before the town is level in the town's data and deep in the scale model's: from the shore it goes down to what the depth is where the two meet"""
    na, nr = h.shape
    m = town_off(r, na)
    wet = h < 0.6
    level = wet & (m < 1660.0)
    three = lambda q: np.concatenate([q, q, q])
    land = nd.distance_transform_edt(three(wet))[na:2 * na]
    out, (ia, ir) = nd.distance_transform_edt(~three(wet & ~level), return_indices=True)
    out, ia, ir = out[na:2 * na], ia[na:2 * na] % na, ir[na:2 * na]
    t = land / np.maximum(land + out, 1e-6)
    n = np.where(level, h[ia, ir] * t * t * (3 - 2 * t) - 0.9, h)
    s = nd.gaussian_filter(np.where(wet, n, -0.6), 4.0, mode=['wrap', 'nearest'])
    k = nd.gaussian_filter(level.astype(float), 6.0, mode=['wrap', 'nearest'])
    return np.where(wet, np.minimum(n * (1 - k) + s * k, -0.3), np.maximum(h, 0.3))


def town_off(r, na):
    w = np.arange(na) * 2 * np.pi / na
    return np.maximum(np.abs(MID[0] + np.sin(w)[:, None] * r), np.abs(MID[1] - np.cos(w)[:, None] * r + 404.0))


def even(r, h):
    """the town's heights come from cells of sixteen metres and more, flat between their corners: from a kilometre off each is a brick. What is not water is taken softer there"""
    na = h.shape[0]
    dry = h > 0.5
    q = np.where(dry, h, 0.0)
    m = town_off(r, na)
    n = h
    for (sa, sr), lo in (((11.0, 2.6), 260.0), ((15.0, 4.0), 620.0)):
        a = nd.gaussian_filter(q, (sa, sr), mode=['wrap', 'nearest'])
        b = nd.gaussian_filter(dry.astype(float), (sa, sr), mode=['wrap', 'nearest'])
        k = np.clip((r - lo) / 300.0, 0, 1) * np.clip((2000.0 - m) / 350.0, 0, 1) * np.clip((h - 4.0) / 12.0, 0, 1)
        n = n * (1 - k) + a / np.maximum(b, 0.05) * k
    return n


def lit(r, h):
    """how the light lies on each piece of ground"""
    na = h.shape[0]
    up = nd.gaussian_filter(np.maximum(h, 0.0), (2.5, 0.9), mode=['wrap', 'nearest'])
    hr = np.gradient(up, r, axis=1) * 1.7
    p = np.concatenate([up[-1:], up, up[:1]])
    ha = (p[2:] - p[:-2]) / (2 * 2 * np.pi / na) / r * 1.7
    return (hr * 0.45 + ha * 0.70 + 0.55) / np.sqrt(1 + hr * hr + ha * ha)


def project(r, h, eye, ss, more=None):
    na, nr = h.shape
    w, hh = 4 * W * ss, H * ss
    y = HEAD - (np.arange(hh) + 0.5) * (HEAD - FOOT) / hh
    top = np.maximum(h, 0.0) + LAKE - eye          # what stands in the way: the ground, or the water
    out_h = np.zeros((hh, w), np.float32)
    out_d = np.full((hh, w), np.inf, np.float32)
    out_m = np.zeros((hh, w), np.float32)
    lr = np.log(r)
    for c in range(w):
        j, x = divmod(c, W * ss)
        x = (x + 0.5) / (W * ss) * 2 * HALF - HALF
        a = j * np.pi / 2 + np.arctan2(x, HALF)
        t = (y - H0) / np.hypot(x, HALF)
        u = (a / (2 * np.pi)) % 1.0 * na
        i0 = int(u) % na
        i1 = (i0 + 1) % na
        f = u - int(u)
        g = h[i0] * (1 - f) + h[i1] * f
        s = (top[i0] * (1 - f) + top[i1] * f) / r
        m = np.maximum.accumulate(s)
        i = np.searchsorted(m, t, side='left')
        ok = i < nr
        k = np.clip(i, 1, nr - 1)
        q = np.clip((t - s[k - 1]) / np.maximum(s[k] - s[k - 1], 1e-9), 0, 1)
        out_h[:, c] = np.where(ok, g[k - 1] + (g[k] - g[k - 1]) * q, 0.0)
        out_d[:, c] = np.where(ok, np.exp(lr[k - 1] + (lr[k] - lr[k - 1]) * q), np.inf)
        if more is not None:
            e = more[i0] * (1 - f) + more[i1] * f
            out_m[:, c] = np.where(ok, e[k - 1] + (e[k] - e[k - 1]) * q, 0.5)
    return (out_h, out_d) if more is None else (out_h, out_d, out_m)


def crests(d, ss):
    """how far to the nearest place where the ground jumps back, signed: + on what stands before"""
    l = np.where(np.isfinite(d), np.log(np.where(np.isfinite(d), d, 1.0)), 12.0).astype(np.float32)
    hh, w = l.shape
    out = np.zeros_like(l)
    for j in range(4):      # (each wall by itself)
        q = l[:, j * w // 4:(j + 1) * w // 4]
        up = np.zeros(q.shape, bool)
        # a jump between a point and the one above it, or beside it: more than the ground does by itself at that slope
        dv = q[:-1] - q[1:]
        up[1:] |= dv > 0.055
        dx = q[:, 1:] - q[:, :-1]
        up[:, 1:] |= dx < -0.055
        up[:, :-1] |= dx > 0.055
        # (up: this point is the near side's own edge)
        dist, (iy, ix) = nd.distance_transform_edt(~up, return_indices=True)
        near = q[iy, ix]
        side = np.where(q <= near + 0.05, 1.0, -1.0)
        out[:, j * w // 4:(j + 1) * w // 4] = np.where(side > 0, dist + 0.5, -(dist - 0.5))
    return out / ss


def table(r, h):
    b = bed(r, even(r, h))
    g, d, e = project(r, b, EYE, SS, lit(r, h))
    s = crests(d, SS)
    o = SS // 2
    g, d, e, s = g[o::SS, o::SS], d[o::SS, o::SS], e[o::SS, o::SS], s[o::SS, o::SS]
    sky = ~np.isfinite(d)
    v = np.where(sky, 65535, np.clip(np.round((g - LOW) / STEP), 0, 65000)).astype(np.uint32)
    far = np.where(sky, 255, np.clip(np.round(255 * np.log(np.where(sky, NEAR, d) / NEAR) / np.log(FAR / NEAR)), 0, 255)).astype(np.uint8)
    a = np.clip(np.round(128 + s * 16), 1, 255)
    return np.stack([v >> 8, v & 255, np.clip(np.round(e * 255), 0, 255), a], -1).astype(np.uint8), far, g, d


# ------------------------------------------------------------------ the drawing on paper
PAPER = (3.05, 0.48)        # m; and on it the west wall, the north one and the east one, SCALE of their size
SCALE = 2.88 / (6 * HALF)
DOT = 4096 / PAPER[0]       # points to a metre of paper
SQUARE = 0.45               # m of wall to a square of the red net
TOP = [14, 45, 90, 140, 200, 280, 370, 470, 590, 730, 890, 1080, 1300, 9999]
TINT = [(.500, .420, .240), (.085, .125, .045), (.080, .190, .115), (.095, .270, .180), (.215, .340, .195), (.430, .265, .092), (.275, .088, .044),
        (.165, .034, .034), (.100, .030, .064), (.085, .085, .235), (.055, .170, .330), (.190, .410, .400), (.550, .600, .480), (.800, .760, .660)]
DEEP = [(0, (.231, .434, .371)), (6, (.068, .287, .296)), (22, (.016, .122, .216)), (60, (.009, .048, .150)), (110, (.005, .016, .072))]


def _noise(h, w, cell, seed):
    cy, cx = cell if isinstance(cell, tuple) else (cell, cell)
    g = np.random.default_rng(seed).random((h // cy + 4, w // cx + 4))
    return nd.zoom(g, (cy, cx), order=3)[:h, :w]


def _step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def cartoon(r, h):
    """ink on paper, squared up in red as it was carried to the wall; the left end washed in with the colours, below it the strokes in which they were tried"""
    ss = 3
    b = bed(r, even(r, h))
    g, d, e = project(r, b, EYE, ss, lit(r, h))
    s = crests(d, ss)
    n = W * ss
    order = [3, 0, 1]
    pick = lambda q: np.concatenate([q[:, j * n:(j + 1) * n] for j in order], 1)
    g, d, e, s = pick(g), pick(d), pick(e), pick(s)
    sky = ~np.isfinite(d)
    hh, w = g.shape
    px, py = 2 * HALF / n, (HEAD - FOOT) / hh      # m of wall to a point
    gx, gy = np.gradient(np.where(sky, 0, g), px, axis=1), np.gradient(np.where(sky, 0, g), py, axis=0)
    steep = np.maximum(np.hypot(gx, gy), 2.0)
    wob = 0.6 + 0.8 * _noise(hh, w, 40, 1)
    pen = 0.0175                                    # m of wall: a good millimetre of paper

    def line(every, wide):
        off = np.abs((g / every + 0.5) % 1.0 - 0.5) * every / steep
        return np.clip((wide * 0.5 - off) / px + 0.5, 0, 1) * _step(3.0 * wide, 6.0 * wide, every / steep)
    land = ~sky & (g > 0)
    ink = np.where(land, np.maximum(line(100.0, pen * 0.8) * 0.75, line(50.0, pen * 0.5) * 0.45), 0)
    ink = np.maximum(ink, np.where(land, line(20.0, pen * 0.7) * _step(0.55, 0.30, e) * 0.8, 0))
    for q in (0.5, 4.0, 9.0):
        off = np.abs(-g - q) / steep
        ink = np.maximum(ink, np.where(~sky & (g < 1), np.clip((pen * 0.4 - off) / px + 0.5, 0, 1) * (0.9 if q < 1 else 0.4), 0))
    near = np.clip(np.where(sky, 1, np.log(np.where(sky, NEAR, d) / NEAR) / np.log(FAR / NEAR)), 0, 1)
    ink = np.maximum(ink, np.clip((1.05 - 0.55 * near) * wob - np.abs(s) + 0.3, 0, 1))
    # what stands in the sky: drawn with the compass
    x = ((np.arange(w) % n) + 0.5) * px - HALF
    j = np.array(order)[np.arange(w) // n]
    y = HEAD - (np.arange(hh) + 0.5) * py
    dx = np.where(j == 0, x, np.where(j == 1, HALF, -HALF))
    dz = np.where(j == 0, -HALF, np.where(j == 1, x, -x))
    v = np.stack(np.broadcast_arrays(dx[None, :], (y - H0)[:, None], dz[None, :]), -1)
    away = np.linalg.norm(v, axis=-1)
    v = v / away[..., None]
    G, P, N = np.array((.6219, .3778, -.6859)), np.array((0, .8614, .5080)), np.array((0, .5080, -.8614))
    c = np.arccos(np.clip(v @ G, -1, 1)) * away
    rim = np.abs(c - 0.2618 * away)
    fine = np.clip((pen * 0.45 - rim) / px + 0.5, 0, 1)
    fine = np.maximum(fine, np.clip((pen * 1.1 - c) / px + 0.5, 0, 1))      # (the hole of its foot)
    lie = np.abs(v @ P - 0.0047) * away
    hour = 12 - np.arctan2(v[..., 0], v @ N) * 3.8197186
    beside = np.abs(hour - np.round(hour)) * 0.2617994 * away
    day = (hour > 5.7) & (hour < 18.3)
    fine = np.maximum(fine, np.where(day, np.clip((pen * 0.28 - lie) / px + 0.5, 0, 1) * 0.7, 0))
    fine = np.maximum(fine, np.where(day, np.clip((pen * 0.35 - np.abs(np.hypot(beside, lie) - 0.0075 * away)) / px + 0.5, 0, 1), 0))
    ink = np.maximum(ink, np.where(sky, fine, 0))
    # the colours, as far as they have got
    col = np.zeros((hh, w, 3), np.float32) + np.array(TINT[0], np.float32)
    lo = np.zeros((hh, w), np.float32)
    for q in range(13):
        m = g >= TOP[q]
        col[m] = TINT[q + 1]
        lo[m] = TOP[q]
    up = np.zeros((hh, w), np.float32) + TOP[0]
    for q in range(13):
        up[g >= TOP[q]] = TOP[q + 1]
    t = np.clip((g - lo) / (np.minimum(up, lo + 420) - lo), 0, 1)
    sea = np.stack([np.interp(-g, [q[0] for q in DEEP], [q[1][k] for q in DEEP]) for k in range(3)], -1)
    paper = np.array((0.70, 0.60, 0.42), np.float32)
    col = col * (0.55 + 0.75 * _step(0.1, 0.95, e))[..., None]
    k = ((1 - t) ** 1.4 * 0.70 * (g > 60))[..., None]
    col = col * (1 - k) + paper * k
    col = np.where((g < 0)[..., None], sea, col)
    edge = _noise(hh, w, (26, 170), 5)
    till = (np.arange(w) / w)[None, :] + 0.10 * (edge - 0.5) + 0.03 * (_noise(hh, w, (9, 60), 6) - 0.5)
    laid = np.where(sky, 0.0, _step(0.405, 0.385, till)) * (0.74 + 0.22 * _noise(hh, w, (14, 90), 7))
    laid = np.where(~sky & (g < 0), np.maximum(laid, _step(0.60, 0.58, till + 0.04) * 0.5), laid)      # (the lake has had its first coat farther on)
    ground = np.broadcast_to(paper, col.shape) * (1 - laid[..., None]) + col * laid[..., None]
    dark = np.array((0.030, 0.020, 0.018), np.float32)
    im = ground * (1 - ink[..., None] * 0.92) + dark * ink[..., None] * 0.92
    # the net
    red = np.zeros((hh, w))
    along = np.arange(w) * px
    for a, wide in ((np.abs((along / SQUARE + 0.5) % 1 - 0.5)[None, :] * SQUARE, px), (np.abs(((y - FOOT) / SQUARE + 0.5) % 1 - 0.5)[:, None] * SQUARE, py)):
        red = np.maximum(red, np.clip((pen * 0.32 - a) / px + 0.5, 0, 1) * np.ones((hh, w)))
    red *= 0.35 + 0.5 * _noise(hh, w, 23, 9)
    im = im * (1 - red[..., None] * 0.8) + np.array((0.42, 0.07, 0.04)) * red[..., None] * 0.8
    pw, ph = int(round(6 * HALF * SCALE * DOT)), int(round((HEAD - FOOT) * SCALE * DOT))
    im = np.clip(im, 0, 1)
    sr = np.where(im <= .0031308, im * 12.92, 1.055 * im ** (1 / 2.4) - .055)
    small = np.asarray(Image.fromarray((sr * 255).astype(np.uint8)).resize((pw, ph), Image.BOX)).astype(np.float32) / 255
    PW, PH = 4096, int(round(PAPER[1] * DOT))
    sheet = np.zeros((PH, PW, 3), np.float32) + (np.where(paper <= .0031308, 0, 1.055 * paper ** (1 / 2.4) - .055))
    x0, y0 = (PW - pw) // 2, 26
    sheet[y0:y0 + ph, x0:x0 + pw] = small
    # below, the strokes: each colour once as it comes, once thinned
    rng = np.random.default_rng(4)
    yy, xx = np.mgrid[0:PH, 0:PW].astype(np.float32)
    colours = TINT[1:11] + [DEEP[0][1], DEEP[1][1], DEEP[2][1]]
    for i, q in enumerate(colours):
        cx, cy = 150 + 92 * i + rng.integers(-8, 8), y0 + ph + (PH - y0 - ph) * 0.5 + rng.integers(-5, 5)
        L, T = 34 + rng.integers(0, 10), 11 + rng.integers(0, 4)
        a = rng.normal(0, 0.05)
        ux, uy = (xx - cx) * np.cos(a) + (yy - cy) * np.sin(a), (yy - cy) * np.cos(a) - (xx - cx) * np.sin(a)
        box = (slice(max(0, int(cy) - 24), min(PH, int(cy) + 24)), slice(int(cx) - 60, int(cx) + 60))
        hair = nd.zoom(rng.random((14, 4)), (48 / 14, 30), order=1)[:box[0].stop - box[0].start, :120]
        inside = (np.abs(uy[box]) < T) & (np.abs(ux[box]) < L * (0.8 + 0.3 * hair))
        k = inside * np.clip(1.05 - _step(-0.2, 1.0, ux[box] / L) * (0.4 + 0.6 * hair), 0, 1)
        lin = np.array(q)
        c1 = np.where(lin <= .0031308, lin * 12.92, 1.055 * lin ** (1 / 2.4) - .055)
        sheet[box] = sheet[box] * (1 - k[..., None] * 0.9) + c1 * k[..., None] * 0.9
    for cx in (150 + 92 * 5, 150 + 92 * 8):      # (two of them with a dot beside them: these it was to be)
        m = np.hypot(xx - cx - 44, yy - (y0 + ph + 14)) < 4.2
        sheet[m] = (0.13, 0.09, 0.08)
    # and what has happened to it on the table
    tone = 0.93 + 0.10 * _noise(PH, PW, 160, 11) + 0.05 * (_noise(PH, PW, (6, 40), 12) - 0.5)
    for cx, cy, rr in ((2590, 470, 41), (3420, 120, 36)):
        q = np.hypot(xx - cx, (yy - cy) * 1.04)
        tone = tone * (1 - 0.17 * np.exp(-((q - rr) / 2.6) ** 2) * (0.5 + 0.8 * _noise(PH, PW, 30, 13)) - 0.05 * (q < rr))
    tone = tone * (1 - 0.20 * np.exp(-np.minimum(np.minimum(yy, PH - 1 - yy), np.minimum(xx, PW - 1 - xx)) / 9.0))
    out = np.clip(sheet * tone[..., None] * np.array((1.0, 0.985, 0.955)), 0, 1)
    return Image.fromarray((out * 255).astype(np.uint8))


if __name__ == '__main__':
    r, h = read(sys.argv[1])
    p = __file__.rsplit('/', 1)[0] if '/' in __file__ else '.'
    if len(sys.argv) > 2 and sys.argv[2] == 'cartoon':
        im = cartoon(r, h)
        im.save(p + '/../data/art/pi_cartoon.jpg', quality=86, optimize=True)
        print('cartoon', im.size)
        sys.exit()
    t, far, g, d = table(r, h)
    Image.fromarray(t, 'RGBA').save(p + '/../data/art/tr_round.webp', lossless=True, exact=True, quality=100, method=6)
    Image.fromarray(far, 'L').convert('RGB').save(p + '/../data/art/sg_round.webp', lossless=True, quality=100, method=6)
    print('round', t.shape, 'land up to %.0f m over the lake, deepest %.0f; %.0f %% sky' % (g[np.isfinite(d)].max(), g.min(), 100 * (~np.isfinite(d)).mean()))
