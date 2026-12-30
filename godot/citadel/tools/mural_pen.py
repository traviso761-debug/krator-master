"""The hand that painted the river along the Long Passage (make_mural.py): flat colour, laid on in washes, the light side first and the dark side after, and round everything a line of ink
that is thick where the brush was set down and thin where it was taken off. A figure is drawn in metres, its foot at the middle of its lower edge, x to the right, y up; `mm`: how many
millimetres of wall one point of the picture covers in the end (it is drawn twice as fine)."""
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

GOLD = (200, 160, 84)          # leaf (shaders/cd_alphfig.gdshader knows it by its colour)
SILVER = (172, 196, 220)       # and this is silver leaf: nothing else is painted in this blue
INK = (38, 28, 34)


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def rgb(c):
    return tuple(int(max(0, min(255, round(v)))) for v in c[:3]) + (255,)


def smooth(pts, n=8, closed=False):
    """a line through the points (Catmull and Rom)"""
    P = list(pts)
    m = len(P)
    if m < 3:
        return P
    out = []
    last = m if closed else m - 1
    for i in range(last):
        p1, p2 = P[i % m], P[(i + 1) % m]
        p0 = P[(i - 1) % m] if closed or i > 0 else (2 * p1[0] - p2[0], 2 * p1[1] - p2[1])
        p3 = P[(i + 2) % m] if closed or i + 2 < m else (2 * p2[0] - p1[0], 2 * p2[1] - p1[1])
        for j in range(n):
            t = j / n
            out.append(tuple(0.5 * (2 * p1[k] + (p2[k] - p0[k]) * t + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t * t + (3 * p1[k] - p0[k] - 3 * p2[k] + p3[k]) * t ** 3) for k in (0, 1)))
    if not closed:
        out.append(P[-1])
    return out


class Fig:
    S = 2

    def __init__(f, w, h, mm, seed):
        f.w, f.h, f.mm = w, h, mm
        f.k = 1000.0 / mm * f.S              # points to a metre while it is drawn
        f.W, f.H = int(math.ceil(w * 1000 / mm)), int(math.ceil(h * 1000 / mm))
        f.im = Image.new('RGBA', (f.W * f.S, f.H * f.S), (0, 0, 0, 0))
        f.d = ImageDraw.Draw(f.im)
        f.r = random.Random(seed)
        f.st = []                            # (moves, turns: a stack of what is laid under)

    # ---- where: a stack of (x, y, turn, scale, flip)
    def push(f, x, y, turn=0.0, s=1.0, flip=1.0):
        f.st.append((x, y, math.cos(turn), math.sin(turn), s, flip))
        return f

    def pop(f):
        f.st.pop()

    def scale(f):
        q = 1.0
        for t in f.st:
            q *= t[4]
        return q

    def at(f, p):
        x, y = p[0], p[1]
        for (tx, ty, c, s, k, fl) in reversed(f.st):
            x, y = x * k * fl, y * k
            x, y = x * c - y * s + tx, x * s + y * c + ty
        return ((x + f.w * 0.5) * f.k, (f.h - y) * f.k)

    # ---- what
    def poly(f, pts, c):
        if len(pts) > 2:
            f.d.polygon([f.at(p) for p in pts], fill=rgb(c))

    def disc(f, x, y, r, c, ry=None):
        n = max(8, int(6 + r * f.scale() * f.k * 0.5))
        ry = r if ry is None else ry
        f.poly([(x + math.cos(2 * math.pi * i / n) * r, y + math.sin(2 * math.pi * i / n) * ry) for i in range(n)], c)

    def line(f, pts, w0, w1, c, mid=None):
        """a stroke: `w0` where it begins, `w1` where it ends, `mid` in between"""
        L, R = [], []
        n = len(pts)
        for i in range(n):
            a, b = pts[max(0, i - 1)], pts[min(n - 1, i + 1)]
            dx, dy = b[0] - a[0], b[1] - a[1]
            q = math.hypot(dx, dy) or 1.0
            t = i / max(1, n - 1)
            w = w0 + (w1 - w0) * t
            if mid is not None:
                w += (mid - (w0 + w1) * 0.5) * math.sin(math.pi * t)
            nx, ny = -dy / q * w * 0.5, dx / q * w * 0.5
            L.append((pts[i][0] + nx, pts[i][1] + ny))
            R.append((pts[i][0] - nx, pts[i][1] - ny))
        f.poly(L + R[::-1], c)

    def ring(f, pts, w, c, seed=0):
        """the ink round a shape: it swells and thins"""
        P = list(pts) + [pts[0]]
        n = len(P)
        L, R = [], []
        for i in range(n):
            a, b = P[i - 1 if i else n - 2], P[i + 1 if i < n - 1 else 1]
            dx, dy = b[0] - a[0], b[1] - a[1]
            q = math.hypot(dx, dy) or 1.0
            m = w * (0.72 + 0.42 * math.sin(i * 0.37 + seed))
            nx, ny = -dy / q * m * 0.5, dx / q * m * 0.5
            L.append((P[i][0] + nx, P[i][1] + ny))
            R.append((P[i][0] - nx, P[i][1] - ny))
        for i in range(n - 1):
            f.poly([L[i], L[i + 1], R[i + 1], R[i]], c)

    def shape(f, pts, c, ink=None, w=0.004, seed=0):
        f.poly(pts, c)
        f.ring(pts, w, mix(c, INK, 0.72) if ink is None else ink, seed)

    def wash(f, pts, c0, c1, a=math.pi / 2, ink=None, w=0.004, steps=14, seed=0):
        """a shape that goes from c0 to c1 in the direction a"""
        q = [f.at(p) for p in pts]
        x0, x1 = min(p[0] for p in q), max(p[0] for p in q)
        y0, y1 = min(p[1] for p in q), max(p[1] for p in q)
        bx = (max(0, int(x0) - 1), max(0, int(y0) - 1), min(f.im.width, int(x1) + 2), min(f.im.height, int(y1) + 2))
        if bx[2] - bx[0] > 1 and bx[3] - bx[1] > 1:
            m = Image.new('L', (bx[2] - bx[0], bx[3] - bx[1]), 0)
            ImageDraw.Draw(m).polygon([(p[0] - bx[0], p[1] - bx[1]) for p in q], fill=255)
            yy, xx = np.mgrid[bx[1]:bx[3], bx[0]:bx[2]]
            t = xx * math.cos(a) - yy * math.sin(a)
            e = [p[0] * math.cos(a) - p[1] * math.sin(a) for p in q]
            t = np.clip((t - min(e)) / (max(e) - min(e) + 1e-6), 0, 1)[..., None]
            col = np.array(c0[:3], float) * (1 - t) + np.array(c1[:3], float) * t
            f.im.paste(Image.fromarray(np.dstack([np.clip(col, 0, 255).astype(np.uint8), np.full(t.shape[:2], 255, np.uint8)]), 'RGBA'), bx[:2], m)
        f.ring(pts, w, mix(mix(c0, c1, 0.5), INK, 0.72) if ink is None else ink, seed)

    def leaf(f, x, y, a, l, w, c, ink=None, bend=0.0, vein=True):
        L, R = [], []
        for i in range(9):
            t = i / 8
            b = a + bend * t
            q = math.sin(math.pi * t ** 0.72) ** 0.86 * w * 0.5
            cx, cy = x + math.cos(a + bend * t * 0.5) * l * t, y + math.sin(a + bend * t * 0.5) * l * t
            L.append((cx - math.sin(b) * q, cy + math.cos(b) * q))
            R.append((cx + math.sin(b) * q, cy - math.cos(b) * q))
        o = L + R[::-1]
        if ink is not None:
            cx, cy = x + math.cos(a) * l * 0.5, y + math.sin(a) * l * 0.5
            f.poly([(cx + (p[0] - cx) * 1.13, cy + (p[1] - cy) * 1.13 + 0) for p in o], ink)
        f.poly(o, c)
        if vein:
            h = [((u[0] + v[0]) / 2, (u[1] + v[1]) / 2) for u, v in zip(L, R)]
            f.poly(L + h[::-1], mix(c, (255, 246, 214), 0.20))

    def lobes(f, x, y, rx, ry, n, deep, seed=0, turn=0.0):
        """a round thing with a scalloped edge"""
        out = []
        m = n * 7
        for i in range(m):
            t = 2 * math.pi * i / m
            q = 1.0 - deep * (1.0 - abs(math.sin(t * n * 0.5 + seed)) ** 0.7)
            out.append((x + math.cos(t + turn) * rx * q, y + math.sin(t + turn) * ry * q))
        return out

    def rub(f, pts):
        """rubs out again what lies within a line"""
        f.d.polygon([f.at(p) for p in pts], fill=(0, 0, 0, 0))

    def cut(f):
        """what has been drawn, without the empty paper round it: the picture, and where its foot (0, 0) lies in it, in metres from its left and lower edge"""
        im = f.done()
        b = im.getchannel('A').getbbox()
        b = (max(0, b[0] - 3), max(0, b[1] - 3), min(im.width, b[2] + 3), min(im.height, b[3] + 3))
        m = f.mm / 1000.0
        return im.crop(b), f.w * 0.5 - b[0] * m, (b[3] - im.height) * m

    def done(f):
        im = f.im
        # (what is thin does not go dark at its edge: the colour is carried out over it)
        a = np.asarray(im).astype(np.float32)
        al = a[..., 3:] / 255.0
        s = f.S
        h, w = a.shape[0] // s, a.shape[1] // s
        a, al = a[:h * s, :w * s], al[:h * s, :w * s]
        pre = (a[..., :3] * al).reshape(h, s, w, s, 3).sum((1, 3))
        cov = al.reshape(h, s, w, s, 1).sum((1, 3))
        col = pre / np.maximum(cov, 1e-4)
        cov = cov / (s * s)
        # bleed
        for _ in range(4):
            e = cov[..., 0] <= 0.001
            if not e.any():
                break
            acc = np.zeros_like(col)
            wt = np.zeros_like(cov)
            have = (cov > 0.001).astype(np.float32) if _ == 0 else have
            for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                acc += np.roll(col * have, (dy, dx), (0, 1))
                wt += np.roll(have, (dy, dx), (0, 1))
            fill = (have[..., 0] == 0) & (wt[..., 0] > 0)
            col[fill] = (acc / np.maximum(wt, 1e-4))[fill]
            have = np.where(fill[..., None], 1.0, have)
        return Image.fromarray(np.dstack([np.clip(col, 0, 255), np.clip(cov * 255, 0, 255)]).round().astype(np.uint8), 'RGBA')
