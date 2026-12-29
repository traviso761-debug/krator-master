"""Rock as the old painters of miniatures had it, for the painted river (make_mural.py): it has grown like coral, lobe before lobe, each deep in colour along its edge and pale within,
with the lines that follow the edge, and dark behind it, where the next one begins. And water that is thrown up, in a few hundred threads."""
import math
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from mural_sat import F, noise, step, small

INK = np.array([0.105, 0.075, 0.095], F)
# violet lake, azurite with white, red ochre with white, malachite with white, and the bare ochre between them
HUES = np.array([(118, 88, 126), (72, 108, 136), (172, 104, 82), (90, 126, 104), (190, 144, 92)], F) / 255
PALE = np.array([(196, 172, 178), (170, 188, 184), (222, 184, 148), (186, 192, 158), (224, 200, 156)], F) / 255


class Rock:
    def __init__(b, w, h, mm, seed, low=0.04):
        """a paper w by h metres, 0 at the middle of its foot, `low` metres over its lower edge; painted twice as fine as `mm`"""
        b.k = 2000.0 / mm
        b.w, b.h, b.mm, b.low = w, h, mm, low
        b.W, b.H = int(w * b.k), int(h * b.k)
        b.c = np.zeros((b.H, b.W, 3), F)
        b.a = np.zeros((b.H, b.W), F)
        b.rng = np.random.default_rng(seed)
        b.n1, b.n2 = noise(b.H, b.W, int(0.030 * b.k), b.rng) - 0.5, noise(b.H, b.W, int(0.030 * b.k), b.rng) - 0.5
        b.m1, b.m2 = noise(b.H, b.W, max(3, int(0.010 * b.k)), b.rng) - 0.5, noise(b.H, b.W, max(3, int(0.010 * b.k)), b.rng) - 0.5
        b.wide = noise(b.H, b.W, int(0.18 * b.k), b.rng)
        b.grain = noise(b.H, b.W, 3, b.rng)

    def lobe(b, x, y, half, tall, lean=0.0, hue=None, hues=HUES, pales=PALE, dark=1.0):
        """x, y: its head; it goes down from there by `tall` and closes again"""
        r = b.rng
        X, Y = (x + b.w / 2) * b.k, b.H - (y + b.low) * b.k
        s, t = half * b.k, tall * b.k
        q = int(max(s, t) * 1.35) + 6
        x0, x1, y0, y1 = max(0, int(X) - q), min(b.W, int(X) + q), max(0, int(Y) - q // 2), min(b.H, int(Y) + q)
        if x1 - x0 < 3 or y1 - y0 < 3:
            return
        yy, xx = np.mgrid[y0:y1, x0:x1].astype(F)
        g = (slice(y0, y1), slice(x0, x1))
        dx = xx - X + b.n1[g] * s * 0.62 + b.m1[g] * s * 0.26
        dy = yy - Y + b.n2[g] * s * 0.50 + b.m2[g] * s * 0.22
        ca, sa = math.cos(lean), math.sin(lean)
        u, v = (dx * ca + dy * sa) / s, (-dx * sa + dy * ca) / t
        top = min(0.42, s / t * 0.9)
        rho = np.where(v < top, np.sqrt(u * u + ((top - v) / top) ** 2), np.sqrt(u * u * (1 + 0.35 * np.clip((v - top) / (1 - top), 0, 1.2) ** 2) + (np.clip((v - 0.62) / 0.38, 0, 3)) ** 2))
        px = 1.0 / s
        A = np.clip((1.0 - rho) / px * 0.8 + 0.5, 0, 1)
        # dark behind it
        sh = np.exp(-np.clip(rho - 1.0, 0, 9) * s / (0.010 * b.k)) * 0.58
        b.c[g] *= (1 - sh * (rho > 1.0))[..., None]
        if hue is None:
            hue = int(np.clip((b.wide[min(b.H - 1, max(0, int(Y))), min(b.W - 1, max(0, int(X)))] * 1.5 - 0.25 + r.normal(0, 0.10)), 0, 0.999) * len(hues))
        c0, c1 = hues[hue] * r.uniform(0.86, 1.10), pales[hue] * r.uniform(0.90, 1.04)
        t_ = step(0.30, 1.0, rho + b.n1[g] * 0.30)
        col = c1 * (1 - t_[..., None]) + c0 * t_[..., None]
        low = step(0.35, 1.0, v)
        col = col * (1 - 0.34 * low)[..., None]
        # the lines that go along with the edge, and the short ones across it
        ang = np.arctan2(u, top - v)
        for e, w, k in ((0.90, 0.9, 0.50), (0.79, 0.8, 0.40), (0.66, 0.7, 0.30), (0.52, 0.6, 0.20)):
            ln = np.exp(-((rho + b.n2[g] * 0.10 - e) / (px * w)) ** 2) * k * step(0.34, 0.62, b.grain[g] * 0.35 + 0.65 * (0.5 + 0.5 * np.sin(ang * (3 + 5 * e) + hue + e * 20)))
            col = col * (1 - ln[..., None]) + INK * ln[..., None]
        n = max(8, round(half / 0.0052))
        hatch = np.exp(-((np.abs(((ang / math.pi * n + b.n1[g] * 1.4) % 1.0) - 0.5) - 0.0) / 0.16) ** 2) * step(0.80, 0.93, rho + b.m1[g] * 0.16) * 0.34 * (v < top * 1.4)
        col = col * (1 - hatch[..., None]) + c0 * 0.42 * hatch[..., None]
        # a light along its head
        lit = np.exp(-((rho - 0.945) / (px * 1.5)) ** 2) * step(0.2, 0.9, np.cos(ang + 0.5)) * 0.55
        col = col * (1 - lit[..., None]) + np.array([0.90, 0.82, 0.66], F) * lit[..., None]
        ink = np.exp(-((rho - 1.0) / (px * (1.1 + 1.3 * b.grain[g]))) ** 2) * (0.62 + 0.30 * b.m1[g])
        col = col * (1 - np.clip(ink, 0, 1)[..., None]) + INK * np.clip(ink, 0, 1)[..., None]
        col = col * (0.90 + 0.20 * b.grain[g])[..., None] * dark
        A = A[..., None]
        b.c[g] = b.c[g] * (1 - A) + col * A
        b.a[g] = np.maximum(b.a[g], A[..., 0])

    def tufts(b, n, inside):
        """what holds on in the cracks: a stroke or three of green"""
        r = b.rng
        for _ in range(n):
            x, y = inside(r)
            X, Y = (x + b.w / 2) * b.k, b.H - (y + b.low) * b.k
            if not (2 < X < b.W - 3 and 2 < Y < b.H - 3) or b.a[int(Y), int(X)] < 0.9:
                continue
            c = np.array([(62, 84, 52), (96, 108, 58), (44, 66, 50)][r.integers(3)], F) / 255
            for j in range(int(r.integers(4, 9))):
                a = r.normal(0, 0.6)
                l = r.uniform(0.010, 0.026) * b.k
                for i in range(int(l) * 2):
                    t = i / (l * 2)
                    px, py = int(X + a * l * t * t + j - 3), int(Y - l * t)
                    if 0 <= px < b.W and 0 <= py < b.H:
                        b.c[py, px] = b.c[py, px] * 0.2 + c * (0.7 + 0.5 * t) * 0.8

    def done(b):
        """-> as mural_sat's `sat` gives it"""
        im = small(b.c, b.a, 0.5)
        A = np.asarray(im)[..., 3]
        ys, xs = np.nonzero(A > 4)
        y0, y1, x0, x1 = max(ys.min() - 3, 0), min(ys.max() + 4, A.shape[0]), max(xs.min() - 3, 0), min(xs.max() + 4, A.shape[1])
        m = b.mm / 1000
        return im.crop((x0, y0, x1, y1)), b.w / 2 - x0 * m, (y1 - A.shape[0]) * m + b.low, b.mm


def spring(mm=2.3):
    """where the river begins: a heap of it with a cleft, no higher than somebody's eyes"""
    b = Rock(1.5, 1.12, mm, 11)
    r = b.rng
    high = lambda x: 0.90 * math.exp(-(abs(x) / 0.46) ** 2.4) * (0.86 + 0.14 * math.cos(x * 15 + 0.6)) + 0.03
    L = [(x + r.normal(0, 0.02), high(x) - 0.05 - 0.105 * j + r.normal(0, 0.02), 0.088, 0.21) for x in np.linspace(-0.52, 0.52, 13) for j in range(9) if high(x) - 0.05 - 0.105 * j > 0.04]      # (so that nowhere one sees through)
    for i in range(120):
        x = r.uniform(-0.60, 0.60)
        y = high(x) * (1 - r.random() ** 1.5 * 0.94)
        s = r.uniform(0.040, 0.105) * (0.62 + 0.5 * y)
        L.append((x, y, s, s * r.uniform(1.6, 2.9)))
    L.sort(key=lambda q: -q[1])
    cleft = False
    for x, y, s, t in L:
        if y < 0.46 and not cleft:      # the mouth, a dark place with a pointed head
            cleft = True
            yy, xx = np.mgrid[0:b.H, 0:b.W].astype(F)
            X, Y = xx / b.k - b.w / 2, (b.H - yy) / b.k - b.low
            wide = 0.066 * np.clip(1 - (np.maximum(Y, 0) / 0.45) ** 2.2, 0, 1) ** 0.7 * (1 + 0.7 * b.n1)
            hole = step(0.0, 0.004, wide - np.abs(X - 0.004 - 0.02 * np.sin(Y * 9))) * (Y > -0.02)
            b.c = b.c * (1 - hole[..., None]) + np.array([0.060, 0.058, 0.110], F) * hole[..., None]
            b.a = np.maximum(b.a, hole)
        if abs(x - 0.01) < 0.034 + s * 0.80 and y < 0.46:
            continue
        b.lobe(x, y, s, t, x * 0.9 + r.normal(0, 0.12))
    b.tufts(46, lambda r: (r.uniform(-0.5, 0.5), r.uniform(0.02, 0.7)))
    return b.done()


def cliff(mm=2.7):
    """one lip of the Chasm; the drop is to the right"""
    b = Rock(1.15, 2.25, mm, 23)
    r = b.rng
    red = np.array([(120, 56, 50), (62, 62, 98), (92, 54, 84), (156, 92, 60), (70, 84, 92)], F) / 255
    pale = np.array([(190, 128, 104), (128, 132, 150), (150, 112, 134), (212, 162, 116), (146, 154, 148)], F) / 255
    L = [(x + r.normal(0, 0.03), y + r.normal(0, 0.03), 0.105, 0.28) for y in np.arange(0.10, 2.0, 0.115) for x in np.linspace(-0.30, 0.16, 5)]
    for i in range(170):
        t = r.random()
        y = 1.98 * t + 0.06
        edge = 0.24 + 0.05 * math.sin(y * 7.0) + 0.03 * math.sin(y * 19.0 + 1.0)      # (how far it reaches towards the drop)
        back = -0.42 + 0.10 * math.sin(y * 4.1 + 2.0) + 0.16 * t ** 3
        x = back + (edge - back) * r.random() ** 0.8
        s = r.uniform(0.050, 0.120) * (1.05 - 0.25 * t)
        L.append((x, y, s, s * r.uniform(1.8, 3.4)))
    L.sort(key=lambda q: -q[1])
    for x, y, s, t in L:
        b.lobe(x, y, s, t, -0.20 + r.normal(0, 0.14) + x * 0.4, None, red, pale)
    b.tufts(60, lambda r: (r.uniform(-0.4, 0.2), r.uniform(0.2, 1.95)))
    return b.done()


def burst(mm=2.2, h=1.55):
    """the spring in the Chasm at the moment when it comes: silver leaf and white, thread by thread, and the stones it throws"""
    k = 2000.0 / mm
    w = 2.1
    W, H = int(w * k), int((h + 0.30) * k)
    r = np.random.default_rng(31)
    D, V, N = np.array([44, 66, 108], F) / 255, np.array([172, 196, 220], F) / 255, np.array([232, 238, 240], F) / 255      # (V is the pen's SILVER: the shader knows leaf by it)
    c = np.zeros((H, W, 3), F)
    a = np.zeros((H, W), F)

    def dab(x, y, q, col, al=1.0):
        X, Y, R = (x + w / 2) * k, H - 0.04 * k - y * k, max(q * k, 0.8)
        x0, x1, y0, y1 = int(X - R - 1), int(X + R + 2), int(Y - R - 1), int(Y + R + 2)
        if x0 < 0 or y0 < 0 or x1 >= W or y1 >= H:
            return
        yy, xx = np.mgrid[y0:y1, x0:x1]
        m = np.clip(R - np.hypot(xx - X, yy - Y) + 0.5, 0, 1) * al
        g = (slice(y0, y1), slice(x0, x1))
        c[g] = c[g] * (1 - m[..., None]) + col * m[..., None]
        a[g] = np.maximum(a[g], m)
    T = []
    for i in range(330):
        u = float(np.clip(r.normal(0, 0.42), -1.05, 1.05))
        T.append((u, h * (1.0 - 0.50 * abs(u) ** 1.4) * r.uniform(0.55, 1.0), r.random()))
    T.sort(key=lambda q: -abs(q[0]) + r.normal(0, 0.2))
    for j, (u, top, q) in enumerate(T):
        vy = math.sqrt(2 * 9.81 * top)
        out = u * h * 0.62 + r.normal(0, 0.02)
        x0 = r.normal(0, 0.035) + u * 0.05
        t1 = vy / 9.81
        end = 1.0 + r.uniform(0.10, 0.62) * (0.4 + abs(u))      # (how far over its height each one goes)
        beg = 0.0 if q < 0.55 else r.uniform(0.0, 0.7)
        n = int(520 * (end - beg))
        fat = r.uniform(0.0016, 0.0062) * (1 if q < 0.8 else 1.6)
        col = [D, V, V, N, V][int(r.integers(5))]
        gap = r.uniform(18, 60)
        for i in range(n):
            t = beg + (end - beg) * i / n
            s = t * t1
            x = x0 + out * (t / end) ** 1.25
            y = vy * s - 4.905 * s * s
            wob = 0.0035 * math.sin(t * gap + j) * t
            brk = 0.5 + 0.5 * math.sin(t * gap * 1.7 + j * 2.1)      # (the farther up, the more it is torn)
            if brk < (t - 0.45) * 0.9:
                continue
            f = fat * (1 - 0.72 * (t - beg) / (end - beg)) * (0.6 + 0.6 * brk)
            if i % 2 == 0:
                dab(x + wob - 0.0016, y - 0.0006, f + 0.0011, D, 0.85)
            dab(x + wob, y, f, col)
    for i in range(900):      # drops
        u = r.normal(0, 0.55)
        y = h * abs(r.normal(0.55, 0.28))
        if y < h * 1.04 * (1.04 - 0.30 * abs(u)):
            dab(u * 0.62 * (0.45 + 0.6 * y / h), y, r.uniform(0.0014, 0.0050), [N, V, D][int(r.integers(3))])
    for i in range(420):      # the water at its foot, in curls
        x = r.normal(0, 0.20)
        y = 0.075 * r.random() * math.exp(-(x / 0.30) ** 2) + 0.004
        q = r.uniform(0.004, 0.017) * math.exp(-(x / 0.42) ** 2)
        dab(x, y, q + 0.002, D)
        dab(x + 0.001, y + 0.0015, q, N if r.random() < 0.45 else V)
    im = small(c, np.clip(a, 0, 1), 0.5)
    m = mm / 1000
    R = Rock(w, h + 0.30, mm, 37, 0.04)      # the stones
    hues = np.array([(116, 58, 52), (62, 64, 98), (150, 96, 62), (88, 56, 84)], F) / 255
    pale = np.array([(182, 122, 98), (128, 132, 152), (208, 162, 118), (150, 114, 136)], F) / 255
    for i in range(30):
        g = R.rng.normal(0, 0.62)
        d = h * R.rng.uniform(0.38, 1.04)
        s = R.rng.uniform(0.010, 0.036)
        R.lobe(math.sin(g) * d * 0.95, math.cos(g) * d + s, s, s * R.rng.uniform(1.5, 2.2), R.rng.uniform(-1.5, 1.5), None, hues, pale)
    o = small(R.c, R.a, 0.5)
    full = Image.new('RGBA', im.size, (0, 0, 0, 0))
    full.alpha_composite(im)
    full.alpha_composite(o.crop((0, 0, im.width, im.height)))
    A = np.asarray(full)[..., 3]
    ys, xs = np.nonzero(A > 4)
    x0, x1, y0, y1 = max(xs.min() - 3, 0), min(xs.max() + 4, A.shape[1]), max(ys.min() - 3, 0), min(ys.max() + 4, A.shape[0])
    s = np.asarray(full).astype(F) / 255
    near = nd.distance_transform_edt(s[..., 3] < 0.30, return_distances=False, return_indices=True)
    s = np.dstack([s[..., :3][near[0], near[1]], s[..., 3]])
    full = Image.fromarray(np.uint8(np.clip(s, 0, 1) * 255 + 0.5), 'RGBA')
    return full.crop((x0, y0, x1, y1)), w / 2 - x0 * m, (y1 - A.shape[0]) * m + 0.04, mm
