"""WALKS OF RIVER PEBBLES (2026-12-26). Pebbles from the vale's river, set on edge in lime, a finger apart, in a pattern: every one is placed, turned with the line of the pattern,
given its own stone, and its own dome of light. No picture is copied.
   cd tools && python make_pebble.py [name ...]      writes data/art/pb_<name>/{albedo,normal,roughness}.*, for the grounds (cd_mats.gd: pb.*). A picture is TILE metres wide"""
import math
import os
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree

TILE = {'star': 1.6, 'rose': 1.6, 'scale': 2.4, 'vine': 1.6, 'moon': 1.6, 'deep': 2.4}
# what the river brings down: quartz, slate, jasper, ochre, serpentine, sodalite, rose, grey, and the green-blue copper rock
STONE = {'w': 'd9cfba', 'k': '2a2d30', 'r': '86402f', 'o': 'ad8142', 'g': '4b6d56', 'b': '3b587d', 'p': 'b07c6c', 's': '747a7b', 't': '4c8182'}
LINE = .5333                               # how wide the running border is (vine): three to a picture


def linear(x):
    x = np.asarray(x, float)
    return np.where(x <= .04045, x / 12.92, ((x + .055) / 1.055) ** 2.4)


def srgb(x):
    return np.where(x <= .0031308, x * 12.92, 1.055 * np.clip(x, 0, None) ** (1 / 2.4) - .055)


def hx(s):
    return linear(np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float) / 255)


def near(q, at, per):
    return (q - at + per / 2) % per - per / 2


# ---- the patterns: at (u, v) in 0..1, each a stone (a letter) and the way its pebbles lie (an angle)
def vine(u, v):
    """a border LINE wide: a vine that runs along it, a leaf in one bend of it and a flower in the next"""
    x = u * TILE['vine']
    y = (v * TILE['vine']) % LINE
    y0 = np.minimum(y, LINE - y)
    per = .80
    key = np.full(u.shape, 'b', dtype='<U1')
    ang = np.zeros(u.shape)
    a = 2 * np.pi * x / per
    c = LINE / 2 + .085 * np.sin(a)
    slope = .085 * np.cos(a) * 2 * np.pi / per
    d = np.abs(y - c) / np.sqrt(1 + slope ** 2)
    ang = np.where(d < .05, np.arctan(slope), ang)
    key[d < .021] = 'w'
    for at, side, kind in ((.25, -1, 'flower'), (.75, 1, 'leaf')):
        X = near(x, at * per, per)
        Y = y - (LINE / 2 + (side * .050 if kind == 'flower' else -side * .062))
        q, t = np.hypot(X, Y), np.arctan2(Y, X)
        if kind == 'flower':
            R = .102 * (.82 + .18 * np.cos(t * 6))
            on = q < R
            key[on] = 'r'
            key[q < .056] = 'p'
            key[q < .030] = 'o'
            ang = np.where(on & (q > .024), t, ang)
        else:
            for s_ in (-1, 0, 1):
                f = s_ * .95 + (np.pi / 2 if side > 0 else -np.pi / 2)
                px_, py_ = X * np.cos(f) + Y * np.sin(f), -X * np.sin(f) + Y * np.cos(f)
                on = (np.abs(py_) < .040 * np.clip(1 - ((px_ - .088) / .086) ** 2, 0, None)) & (np.abs(px_ - .088) < .086)
                key[on] = 'g' if s_ else 't'
                ang = np.where(on, f, ang)
    key[y0 < .066] = 'k'
    key[y0 < .044] = 'o'
    key[y0 < .022] = 'k'
    ang = np.where(y0 < .066, 0, ang)
    return key, ang


def star(u, v):
    """stars of eight points, and between them crosses"""
    m = 2
    x, y = near(u * m, .5, 1.0), near(v * m, .5, 1.0)
    r = np.maximum(np.abs(x), np.abs(y))
    d = (np.abs(x) + np.abs(y)) / math.sqrt(2)
    q = np.minimum(np.maximum(r, 0), np.maximum(d, 0)) * 1.0
    e = np.minimum(r, d)                       # 0 .. the eight-pointed star is where the smaller of the two squares' distances is small
    key = np.full(u.shape, 'r', dtype='<U1')
    key[e < .355] = 'w'
    key[e < .325] = 'b'
    key[e < .235] = 'w'
    key[e < .205] = 'o'
    key[e < .125] = 'k'
    c = np.hypot(x, y)
    key[c < .060] = 'w'
    # the crosses between: their hearts green
    x2, y2 = near(u * m, 0, 1.0), near(v * m, 0, 1.0)
    e2 = np.minimum(np.maximum(np.abs(x2), np.abs(y2)), (np.abs(x2) + np.abs(y2)) / math.sqrt(2))
    key[(e >= .355) & (e2 < .100)] = 'g'
    key[(e >= .355) & (e2 < .100) & (np.hypot(x2, y2) < .038)] = 'w'
    ang = np.where(r < d, np.where(np.abs(x) > np.abs(y), np.pi / 2, 0), np.where(x * y > 0, -np.pi / 4, np.pi / 4))
    return key, ang


def rose(u, v):
    """flowers of eight petals, each in its ring, and a small one where four rings meet"""
    m = 2
    key = np.full(u.shape, 's', dtype='<U1')
    ang = np.zeros(u.shape)
    for ox, oy, R, K in ((.5, .5, .47, 'wrwok'), (0, 0, .20, 'wbwow')):
        x, y = near(u * m, ox, 1.0), near(v * m, oy, 1.0)
        c, a = np.hypot(x, y), np.arctan2(y, x)
        inn = c < R
        petal = R * (.62 + .26 * np.abs(np.cos(a * 4)) ** .8)
        ang = np.where(inn, a + np.pi / 2, ang)
        ang = np.where(inn & (c < petal) & (c > R * .24), a, ang)
        key[inn] = K[0]
        key[c < R * .93] = 'k' if R > .3 else 'g'
        key[c < petal + R * .045] = K[2]
        key[c < petal] = K[1]
        key[c < petal * .66] = 'p' if R > .3 else 't'
        key[c < R * .27] = K[3]
        key[c < R * .13] = K[4]
    # the ground between: a chequer of ochre and green turned on its corner
    x, y = u * m * 5, v * m * 5
    free = key == 's'
    key[free & ((np.floor(x + y) + np.floor(x - y)) % 2 == 0)] = 'o'
    return key, ang


def _fans(u, v):
    """which fan lies uppermost there: how far out from its foot (0..1), which way, and its row"""
    m = 3
    R = .5 / m
    rows = 4 * m
    out, way, which = np.full(u.shape, 9.0), np.zeros(u.shape), np.zeros(u.shape, int)
    for row in range(rows + 4, -5, -1):       # (from the nearest row back)
        x = near(u, (row % 2) * R, 2 * R)
        y = v - row / rows
        c = np.hypot(x, y) / R
        inn = (out > 8) & (c < 1)
        out[inn], way[inn], which[inn] = c[inn], np.arctan2(y, x)[inn], row % rows
    return out, way, which


def scale(u, v):
    """fans one over another, as a fish has its scales: the river's own three colours, row by row, the pebbles set on edge along the ribs, and a rim of cut stone to each (rim())"""
    t, way, row = _fans(u, v)
    body = np.array(list('btgtbt'))[row % 6]
    heart = np.array(list('tgtsts'))[row % 6]
    return np.where(t < .40, heart, body).astype('<U1'), way


def rim(u, v, tile, g):
    """the rims are no pebbles: strips of quartz as broad as two fingers, sawn round, a hand long; and where they are, which piece, how near to a joint"""
    t, way, row = _fans(u, v)
    R = tile / 6
    on = np.clip((t - (1 - .034 / R)) * R / .0022, 0, 1) * (t < 8)
    s = way * 5 / np.pi * 1.7 + row * .37
    piece = (np.floor(s).astype(int) * 7 + row * 31) % 97
    joint = np.minimum(s - np.floor(s), 1 - (s - np.floor(s))) * np.pi / 8.5 * R
    return on, g.normal(0, .10, 97)[piece], np.clip(joint / .0035, 0, 1)


def moon(u, v):
    """the giant through one day, from noon to noon, eight times: quartz where it is lit, slate where it is not. For the garden one walks in at night"""
    m = 4
    i, j = np.floor(u * m).astype(int) % m, np.floor(v * m).astype(int) % m
    x, y = near(u * m, .5, 1.0) / .385, near(v * m, .5, 1.0) / .385
    r = np.hypot(x, y)
    ph = np.where(j % 2 == 0, i, 7 - i)                # there and back again, as one ploughs
    w = np.sqrt(np.clip(1 - y * y, 0, 1))
    t = np.array([1, .40, 0, -.40, -1, -.40, 0, .40])[ph] * w      # where its day ends (a sickle no thinner than four pebbles)
    lit = np.where(ph <= 4, x > t, -x > t)
    lit = np.where(ph == 0, False, lit)
    key = np.where(r < 1, np.where(lit, 'w', 'b'), 'k')
    # between four of them a star
    x2, y2 = near(u * m, 0, 1.0), near(v * m, 0, 1.0)
    key = np.where(np.abs(x2) + np.abs(y2) + 1.6 * np.minimum(np.abs(x2), np.abs(y2)) < .15, 'o', key)
    ang = np.where((r > .80) & (r < 1.25), np.arctan2(y, x) + np.pi / 2, np.where(r <= .80, np.pi / 2, 0))
    return key, ang


def deep(u, v):
    """the bottom of the sea, for the floor of a bath: long swells one behind the other, black in the trough and green up to the crest, where a thread of quartz runs; no two of them alike"""
    T = 2 * np.pi
    y = v + .034 * np.sin(T * (u + .15)) + .016 * np.sin(T * (3 * u + v)) + .008 * np.sin(T * (5 * u - 2 * v) + 1.0)
    dy = T * (.034 * np.cos(T * (u + .15)) + .048 * np.cos(T * (3 * u + v)) + .040 * np.cos(T * (5 * u - 2 * v) + 1.0))
    dv = 1 + T * (.016 * np.cos(T * (3 * u + v)) - .016 * np.cos(T * (5 * u - 2 * v) + 1.0))
    n = 7
    i = np.floor(y * n).astype(int) % n
    t = y * n - np.floor(y * n)
    top = np.array([.62, .50, .70, .56, .66, .48, .60])[i] + .06 * np.sin(T * (2 * u) + i * 1.9)
    key = np.where(t < top, 'k', 'g')
    key = np.where((t > top - .10) & (t < top), 's', key)
    key = np.where(t > .925, 'w', key)
    key = np.where((t > top + .12) & (t < top + .20) & (i % 2 == 0), 't', key)
    return key, np.arctan2(-dy, dv)


def make(name, px=1024, at=None):
    tile = TILE[name]
    g = np.random.default_rng(sum(map(ord, name)) + 7)
    # where they lie: rows, shaken, then pushed apart
    a = .0330 if name == 'scale' else .0215      # from one to the next (m)
    n = int(round(tile / a))
    m = int(round(tile / (a * .866) / 2)) * 2
    gx, gy = np.meshgrid(np.arange(n), np.arange(m))
    P = np.stack([(gx + .5 * (gy % 2)) / n, gy / m], -1).reshape(-1, 2) * tile
    P = (P + g.normal(0, a * .16, P.shape)) % tile
    for _ in range(3):
        t = cKDTree(P, boxsize=tile)
        d, j = t.query(P, k=7)
        push = np.zeros_like(P)
        for q in range(1, 7):
            e = (P - P[j[:, q]] + tile / 2) % tile - tile / 2
            push += e / np.maximum(d[:, q:q + 1], 1e-6) * np.clip(a * .93 - d[:, q:q + 1], 0, None) * .35
        P = (P + push) % tile
    key, ang = globals()[name](P[:, 0] / tile, P[:, 1] / tile)
    ang = ang + g.normal(0, .16, len(P))
    col = np.stack([hx(STONE[q]) for q in key])
    lum = np.exp(g.normal(0, .25, (len(P), 1)))
    warm = g.normal(0, .05, (len(P), 1)) * np.array([[1.0, .1, -1.0]])
    col = np.clip(col * lum * (1 + warm), 0, 1)
    # nothing is quite the stone it was meant to be: they come out of one river, and one in a dozen is from another heap
    mix = g.beta(1.2, 6.0, (len(P), 1))
    col = col * (1 - mix) + mix * hx('6f6a60') * lum
    odd = g.random(len(P)) < .06
    col[odd] = (col[odd] * .35 + .65 * np.stack([hx(STONE[q]) for q in g.choice(list('skowg'), int(odd.sum()))])) * lum[odd]
    long = a * g.uniform(.60, .74, len(P))      # half its length, half its breadth
    wide = a * g.uniform(.40, .47, len(P))
    if name == 'scale':
        long, wide = a * g.uniform(.58, .92, len(P)), a * g.uniform(.27, .47, len(P))
    v, u = np.mgrid[0:px, 0:px] * (tile / px)
    Q = np.stack([u.ravel(), v.ravel()], -1)
    t = cKDTree(P, boxsize=tile)
    K = 7
    _, j = t.query(Q, k=K, workers=-1)
    e = (Q[:, None, :] - P[j] + tile / 2) % tile - tile / 2
    c, s = np.cos(ang[j]), np.sin(ang[j])
    x = (e[..., 0] * c + e[..., 1] * s) / long[j]
    y = (-e[..., 0] * s + e[..., 1] * c) / wide[j]
    r = (np.abs(x) ** 2.3 + np.abs(y) ** 2.3) ** (1 / 2.3)
    b = np.argmin(r, 1)
    i = np.arange(len(Q))
    r0 = r[i, b]
    w = j[i, b]
    x0, y0 = x[i, b], y[i, b]
    r = np.sort(r, 1)
    gap = np.clip((r[:, 1] - r[:, 0]) / .16, 0, 1)      # where two of them touch
    dome = np.sqrt(np.clip(1 - np.minimum(r0, 1) ** 2.4, 0, 1)) * (.72 + .28 * gap)
    set_ = g.normal(0, .06, len(P))[w]                      # some stand a little higher
    h = np.where(r0 < 1, dome * .0062 * (1 + set_), 0).reshape(px, px)
    grain = gaussian_filter(g.normal(0, 1, (px, px)), 1.1, mode='wrap')
    grain /= grain.std()
    big = gaussian_filter(g.normal(0, 1, (px, px)), 60, mode='wrap')
    big /= big.std()
    vein = np.sin(x0 * 3.1 + y0 * 1.7 + (w % 17)) * np.sin(y0 * 5.3 - x0 * 2.2 + (w % 11))
    C = col[w] * (1 + .10 * vein + .05 * grain.ravel())[:, None]
    lime = hx('8f8774') * (1 + .10 * grain.ravel())[:, None]
    edge = np.clip((1 - r0) / .10, 0, 1)[:, None]
    C = lime * (1 - edge) + C * edge
    # the light does not reach down between them; and feet have rubbed the heads paler
    C *= (.46 + .54 * np.clip(dome * 1.5, 0, 1))[:, None]
    C *= (1 + .07 * big.ravel())[:, None]
    C = np.clip(C, 0, 1).reshape(px, px, 3)
    h = np.where(r0 < 1, dome * .0062 * (1 + set_), 0).reshape(px, px) if name != 'scale' else h * 1.35
    flat = np.zeros((px, px))
    if name == 'scale':
        flat, tone, joint = rim(u / tile, v / tile, tile, g)
        q = hx('b9ad95') * np.exp(tone)[..., None] * (1 + .06 * grain + .10 * big)[..., None] * (.45 + .55 * joint)[..., None]
        C = np.clip(C * (1 - flat[..., None]) + q * flat[..., None], 0, 1)
        h = h * (1 - flat) + .0066 * (.55 + .45 * joint) * flat
    hh = gaussian_filter(h, .7, mode='wrap') + grain * .00006
    dx = (np.roll(hh, -1, 1) - np.roll(hh, 1, 1)) / (2 * tile / px)
    dy = (np.roll(hh, -1, 0) - np.roll(hh, 1, 0)) / (2 * tile / px)
    N = np.stack([-dx * .85, dy * .85, np.ones_like(dx)], -1)
    N /= np.linalg.norm(N, axis=-1, keepdims=True)
    rough = np.clip(.86 - .46 * np.maximum(dome.reshape(px, px), flat * .72) + .03 * grain, .25, .95)
    return srgb(C), N, rough


if __name__ == '__main__':
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
    for name in sys.argv[1:] or TILE:
        C, N, R = make(name)
        d = os.path.join(out, 'pb_' + name)
        os.makedirs(d, exist_ok=True)
        Image.fromarray((C * 255 + .5).astype(np.uint8)).save(os.path.join(d, 'albedo.jpg'), quality=90)
        Image.fromarray(((N * .5 + .5) * 255 + .5).astype(np.uint8)).save(os.path.join(d, 'normal.jpg'), quality=90)
        Image.fromarray((R * 255 + .5).astype(np.uint8)).save(os.path.join(d, 'roughness.png'))
        print(name, 'mean', ''.join('%02x' % int(q * 255) for q in srgb(linear(C).reshape(-1, 3).mean(0))))
