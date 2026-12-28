#!/usr/bin/env python3
"""THE NINE FACES (black_ninth/PLAN.md, sections 2 and 5): carved here, once, as height over a head and paint over that, and baked for
bn_masks.gd: a grid of points (<name>.pos, half floats), the colour, the normals the grid leaves out, and occlusion / roughness / metal.

    python3 godot/black_ninth/tools/make_masks.py [--only=master,nurse] [--sheet=<file.png>] [--fast] [--no-write]

Everything is a function of the place on the face, drawn from numpy with fixed seeds: the same bytes on every machine. Nobody's picture, no scan and
no generator went into it. --sheet: a contact sheet, lit in here, to look at before Godot does.

x runs across the face (-1 the wearer's right .. 1), y from the chin (-1.25) to the crown (1.25), z out toward whoever looks.
"""
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), 'tex', 'masks')
H = 1.25


# ------------------------------------------------------------------ tools
def sm(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def bump(x, y, cx, cy, sx, sy=None, rot=0.0, p=2.0):
    sy = sx if sy is None else sy
    c, s = np.cos(rot), np.sin(rot)
    dx, dy = x - cx, y - cy
    u = np.abs((dx * c + dy * s) / sx)
    v = np.abs((-dx * s + dy * c) / sy)
    return np.exp(-(u ** p) - (v ** p))


def blur(a, s):
    """a gaussian over an array, by rows and by columns; the edge is held"""
    if s <= 0.2:
        return a
    r = max(1, int(s * 3))
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / s) ** 2)
    k = (k / k.sum()).astype(np.float32)
    b = a
    for ax in (0, 1):
        n = b.shape[ax]
        if r > 24:      # wide ones on a small copy
            pass
        pad = [(0, 0), (0, 0)]
        pad[ax] = (r, r)
        q = np.pad(b, pad, mode='edge')
        f = np.zeros_like(b)
        cs = np.cumsum(np.insert(q, 0, 0, axis=ax), axis=ax, dtype=np.float64) if s > 9 else None
        if cs is not None:      # three boxes make a bell
            for it in range(3):
                w = max(1, int(round(s)))
                q = np.pad(b if it == 0 else f, [(w, w) if j == ax else (0, 0) for j in (0, 1)], mode='edge')
                cs = np.cumsum(np.insert(q, 0, 0, axis=ax), axis=ax, dtype=np.float64)
                hi = np.take(cs, np.arange(2 * w + 1, 2 * w + 1 + n), axis=ax)
                lo = np.take(cs, np.arange(0, n), axis=ax)
                f = ((hi - lo) / (2 * w + 1)).astype(np.float32)
        else:
            for j in range(2 * r + 1):
                f += k[j] * np.take(q, np.arange(j, j + n), axis=ax)
        b = f
    return b


def noise(shape, cell, seed, octaves=4, gain=0.5):
    """smooth noise, -1..1: `cell` pixels to one swell at first"""
    rng = np.random.RandomState(seed)
    out = np.zeros(shape, np.float32)
    a, tot = 1.0, 0.0
    for o in range(octaves):
        c = max(2.0, cell / 2 ** o)
        h, w = int(shape[0] / c) + 3, int(shape[1] / c) + 3
        im = Image.fromarray(rng.uniform(-1, 1, (h, w)).astype(np.float32), 'F').resize((shape[1], shape[0]), Image.BICUBIC)
        out += a * np.asarray(im, np.float32)
        tot += a
        a *= gain
    return out / tot


def cracks(shape, cell, seed):
    """how far each pixel is from the nearest crack of a dried skin (0 on it), in cells"""
    rng = np.random.RandomState(seed)
    gh, gw = int(shape[0] / cell) + 3, int(shape[1] / cell) + 3
    jx = rng.uniform(0.1, 0.9, (gh, gw)).astype(np.float32)
    jy = rng.uniform(0.1, 0.9, (gh, gw)).astype(np.float32)
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]].astype(np.float32)
    yy, xx = yy / cell + 1.0, xx / cell + 1.0
    iy, ix = yy.astype(int), xx.astype(int)
    f1 = np.full(shape, 9.0, np.float32)
    f2 = np.full(shape, 9.0, np.float32)
    for oy in (-1, 0, 1):
        for ox in (-1, 0, 1):
            qy, qx = np.clip(iy + oy, 0, gh - 1), np.clip(ix + ox, 0, gw - 1)
            d = np.hypot(qx + jx[qy, qx] - xx, qy + jy[qy, qx] - yy)
            f2 = np.where(d < f1, f1, np.minimum(f2, d))
            f1 = np.minimum(f1, d)
    return f2 - f1


def hexc(s):
    s = s.lstrip('#')
    return np.array([int(s[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], np.float32)


# ------------------------------------------------------------------ a face
class Face:
    def __init__(self, w, h, prof, wrap=1.72):
        """prof: [(y, half width, depth)] from the chin to the crown"""
        self.w, self.h = w, h
        lam = np.linspace(np.pi * 0.497, -np.pi * 0.497, h, dtype=np.float32)
        self.yr = H * np.sin(lam) / np.sin(np.pi * 0.497)
        ys = np.linspace(-H, H, 2001)
        P = np.array(prof, np.float64)
        ends = np.sqrt(np.clip(1.0 - np.abs(ys / H) ** 7, 0.0, 1.0))
        g = np.exp(-0.5 * (np.arange(-90, 91) / 32.0) ** 2)
        g /= g.sum()

        def cur(col):
            q = np.interp(ys, P[:, 0], P[:, col])
            q = np.convolve(np.pad(q, 90, mode='edge'), g, 'valid')
            return np.interp(self.yr, ys, q * ends).astype(np.float32)
        self.W, self.D = cur(1), cur(2)
        phi = np.linspace(-wrap, wrap, w, dtype=np.float32)
        self.sp, self.cp = np.sin(phi)[None, :], np.cos(phi)[None, :]
        self.x = self.W[:, None] * self.sp
        self.y = np.repeat(self.yr[:, None], w, 1)
        self.front = sm(0.0, 0.45, np.repeat(self.cp, h, 0))
        self.z = np.zeros((h, w), np.float32)      # what is carved, out
        self.col = np.zeros((h, w, 3), np.float32)
        self.rough = np.full((h, w), 0.30, np.float32)
        self.metal = np.zeros((h, w), np.float32)
        self.gold = np.zeros((h, w), np.float32)
        self.hole = np.zeros((h, w), np.float32)
        self.keep = np.zeros((h, w), np.float32)      # where wear does not go (eyes, teeth)

    # -------- carving
    def rows(self, y0, y1):
        j = np.nonzero((self.yr >= y0) & (self.yr <= y1))[0]
        return slice(j[0], j[-1] + 1) if len(j) else slice(0, 0)

    def stroke(self, pts, r, a=1.0, prof='bell', sym=False):
        """a rounded stroke along pts: r and a one number, or one per point; how high it stands (0..a), and where (0..1 along it)"""
        P = np.array(pts, np.float32)
        n = len(P)
        R = np.broadcast_to(np.array(r, np.float32), (n,)) if np.ndim(r) == 0 else np.array(r, np.float32)
        A = np.broadcast_to(np.array(a, np.float32), (n,)) if np.ndim(a) == 0 else np.array(a, np.float32)
        if 3 <= n <= 6:      # few points are bent into a curve
            t = np.linspace(0, n - 1, (n - 1) * 6 + 1)
            i = np.minimum(t.astype(int), n - 2)
            u = (t - i)[:, None].astype(np.float32)
            Q = np.concatenate([2 * P[:1] - P[1:2], P, 2 * P[-1:] - P[-2:-1]])
            p0, p1, p2, p3 = Q[i], Q[i + 1], Q[i + 2], Q[i + 3]
            P = 0.5 * (2 * p1 + (p2 - p0) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u ** 2 + (3 * p1 - p0 - 3 * p2 + p3) * u ** 3)
            R = np.interp(t, np.arange(n), R).astype(np.float32)
            A = np.interp(t, np.arange(n), A).astype(np.float32)
            n = len(P)
        out = np.zeros_like(self.z)
        for s in ((1.0, -1.0) if sym else (1.0,)):
            for j in range(n - 1):
                p, q = P[j] * (s, 1.0), P[j + 1] * (s, 1.0)
                m = 2.6 * max(R[j], R[j + 1])
                sl = self.rows(min(p[1], q[1]) - m, max(p[1], q[1]) + m)
                if sl.stop <= sl.start:
                    continue
                x, y = self.x[sl], self.y[sl]
                d = q - p
                t = np.clip(((x - p[0]) * d[0] + (y - p[1]) * d[1]) / (d @ d + 1e-9), 0.0, 1.0)
                dist = np.hypot(x - p[0] - d[0] * t, y - p[1] - d[1] * t) / (R[j] + (R[j + 1] - R[j]) * t + 1e-6)
                am = A[j] + (A[j + 1] - A[j]) * t
                if prof == 'bell':
                    v = np.exp(-dist * dist * 1.6)
                elif prof == 'round':
                    v = np.sqrt(np.clip(1.0 - dist * dist, 0.0, 1.0))
                else:      # 'flat': an inlaid line
                    v = 1.0 - sm(0.75, 1.0, dist)
                v = v * am
                out[sl] = np.where(np.abs(v) > np.abs(out[sl]), v, out[sl])
        return out * self.front

    def add(self, v):
        self.z += v * (self.front if np.ndim(v) else 1.0)

    def b(self, cx, cy, sx, sy=None, a=1.0, rot=0.0, p=2.0, sym=True):
        v = bump(self.x, self.y, cx, cy, sx, sy, rot, p)
        if sym and abs(cx) > 1e-4:
            v = v + bump(self.x, self.y, -cx, cy, sx, sy, -rot, p)
        self.z += a * v * self.front
        return v

    # -------- paint
    def paint(self, m, c, rough=None, metal=None, keep=0.0):
        m = np.clip(m, 0.0, 1.0)
        c = hexc(c) if isinstance(c, str) else np.array(c, np.float32)
        self.col += (c - self.col) * m[..., None]
        if rough is not None:
            self.rough += (rough - self.rough) * m
        if metal is not None:
            self.metal += (metal - self.metal) * m
        self.keep = np.maximum(self.keep, m * keep)

    def gilt(self, m, keep=0.7):
        self.paint(m, 'c08c46', 0.36, 0.9, keep)

    # -------- features
    def eye(self, cx, cy, rx, ry, tilt=0.0, up=1.0, lo=1.0, ball=0.16, sink=0.10, lid=0.045, white='d9c9a0', iris='8a2a10', pupil=0.30, slit=False, metal=0.0, hole=True, side=0, gaze=(0.0, 0.0), k=0.75):
        """an almond with a ball in it, on both sides (side 0) or on one"""
        for s in ((1.0, -1.0) if side == 0 else (float(side),)):
            c, sn = np.cos(tilt), np.sin(tilt)
            dx, dy = self.x * s - cx, self.y - cy
            u = (dx * c + dy * sn) / rx
            v = (-dx * sn + dy * c) / ry
            arch = np.clip(1.0 - u * u, 0.0, 1.0) ** k
            inside = sm(-0.10, 0.10, np.where(v > 0, up * arch - v, lo * arch + v)) * (np.abs(u) < 1.02)
            r2 = np.clip(1.0 - (u * 0.92) ** 2 - (v * ry / rx * 0.92) ** 2, 0.0, 1.0)
            bl = np.sqrt(r2)
            self.z += (-sink + ball * bl - self.z * 0.0) * inside * self.front
            t = np.linspace(-1.0, 1.0, 25)
            for q, f in ((up, 1.0), (-lo, 0.75)):
                arc = q * np.clip(1.0 - t * t, 0.0, 1.0) ** k
                px = (t * rx) * c - (arc * ry) * sn + cx
                py = (t * rx) * sn + (arc * ry) * c + cy
                self.z += self.stroke(np.stack([px * s, py], 1), lid, lid * 1.25 * f)
            self.paint(inside * self.front, white, 0.22, metal, 1.0)
            gu, gv = u - gaze[0] * s, v * ry / rx - gaze[1]
            rr = np.hypot(gu, gv)
            ir = sm(pupil * 1.95 + 0.05, pupil * 1.95 - 0.05, rr) * inside
            self.paint(ir, iris, 0.2, 0.0, 1.0)
            self.paint(ir * sm(pupil * 1.62, pupil * 1.85, rr), '1a0a06', 0.2, 0.0, 1.0)
            pu = sm(pupil + 0.04, pupil - 0.04, np.hypot(gu * (3.2 if slit else 1.0), gv * (0.62 if slit else 1.0))) * inside
            self.paint(pu, '030202', 0.12, 0.0, 1.0)
            if hole:
                self.z -= 0.05 * pu * self.front
            sh = sm(0.55, 0.0, np.where(v > 0, up * arch - v, 9.0)) * inside      # the lid's shadow, painted as carvers do
            self.paint(sh * 0.55, '140805')

    def nose(self, root, tip, r0, r1, a0, a1, wing=0.17, wa=0.20, nostril=0.07, na=0.16, wy=0.0):
        ty = tip
        self.z += self.stroke([(0, root), (0, root * 0.45 + ty * 0.55), (0, ty)], [r0 * 1.5, (r0 + r1) * 0.72, r1 * 1.40], [a0 * 0.8, (a0 + a1) * 0.42, a1 * 0.62])
        self.b(0, ty, r1 * 0.95, r1 * 0.80, a1 * 0.30, p=2.6)
        self.b(wing, ty - 0.01 + wy, wing * 0.60, wing * 0.62, wa * 0.95, p=2.4)
        self.z += self.stroke([(wing * 1.35, ty + 0.13 + wy), (wing * 1.72, ty + wy), (wing * 1.45, ty - 0.12 + wy)], 0.030, -0.07, sym=True)
        self.b(wing * 0.72, ty - 0.115 + wy, nostril, nostril * 0.62, -na, rot=0.35)
        m = bump(self.x, self.y, wing * 0.72, ty - 0.115 + wy, nostril * 0.72, nostril * 0.45, 0.35) + bump(self.x, self.y, -wing * 0.72, ty - 0.115 + wy, nostril * 0.72, nostril * 0.45, -0.35)
        self.paint(sm(0.3, 0.8, m) * self.front, '060303', 0.6, 0.0, 0.6)

    def mouth(self, up, lo, mw, deep=0.30, lip=0.075, la=0.13, inner='070203', colr=None, lipmetal=0.0, n=33):
        """up(x), lo(x): the lips' edges for |x| < mw. What is inside, 0..1"""
        x, y = self.x, self.y
        q = np.clip(x / mw, -1, 1)
        yu, yl = up(q), lo(q)
        ins = sm(-0.012, 0.012, yu - y) * sm(-0.012, 0.012, y - yl) * sm(1.0, 0.985, np.abs(x) / mw) * self.front
        self.z = self.z * (1 - ins) + ins * (blur(self.z, self.h * 0.03) - deep)
        self.paint(ins, inner, 0.55, 0.0, 1.0)
        t = np.linspace(-1, 1, n)
        for f, k in ((up, 1.0), (lo, 1.0)):
            pts = np.stack([t * mw, f(t)], 1)
            s = self.stroke(pts, lip, la * k)
            self.z += s * (1 - ins)
            if colr:
                self.paint(sm(0.28, 0.62, s / la) * (1 - ins), colr, 0.24, lipmetal)
        return ins

    def teeth(self, edge, ln, mw, n, sgn, a=0.16, seed=1, col='e8dab2', gold=(), gone=(), rag=0.12, w=0.92, base=-0.05, sharp=0.0):
        """n teeth from the lip's edge(q) into the mouth; sgn -1: they hang"""
        rng = np.random.RandomState(seed)
        x, y = self.x, self.y
        q = np.clip(x / mw, -0.9999, 0.9999)
        f = (q + 1) * 0.5 * n
        i = np.floor(f).astype(int)
        u = (f - i) * 2 - 1
        L = ln * (1 - rag * rng.uniform(0, 1, n))[i]
        e = edge(q)
        t = (y - e) * sgn / L
        u = u / (w * (1.0 - sharp * np.clip(t, 0, 1)))
        on = (np.abs(u) < 1) & (t > -0.35) & (t < 1) & (np.abs(x) < mw) & (self.front > 0.2)
        for g in gone:
            on &= i != g
        sh = np.where(on, (1 - np.abs(np.clip(u, -1, 1)) ** 3.2) ** 0.5 * (1 - np.clip(t, 0, 1) ** 5) ** 0.5, 0)
        surf = blur(self.z, self.h * 0.02) * 0 + base + a * sh
        self.z = np.where(sh > 0.02, np.maximum(self.z, self._mouthz + surf), self.z)
        m = sm(0.02, 0.18, sh)
        self.paint(m, col, 0.22, 0.0, 1.0)
        self.paint(m * sm(0.55, 0.0, sh), '4a2c12', None, None, 1.0)
        self.paint(m * sm(0.35, -0.1, t), '7a5a2c', None, None, 1.0)
        for g in gold:
            self.gilt(m * (i == g), 1.0)
        return m

    # -------- the lot
    def finish(self, lac, under, seed, dust=0.35, wear=0.5, crackle=0.0, sheen=0.27, dark=0.62):
        """the ground colour under everything painted, wear on what stands out, smoke in what lies deep"""
        sh = (self.h, self.w)
        px = self.h / 1120.0
        z = self.z
        hp = z - blur(z, 9 * px)
        lp = z - blur(z, 34 * px)
        self.ao = np.clip(1 + 6.0 * np.minimum(hp, 0), 0.25, 1) * np.clip(1 + 2.4 * np.minimum(lp, 0), 0.25, 1)
        n1 = noise(sh, 90 * px, seed, 5)
        n2 = noise(sh, 14 * px, seed + 7, 3)
        base = hexc(lac)[None, None, :] * (1.0 + 0.14 * n1[..., None])
        free = 1 - np.clip(self.painted, 0, 1)
        self.col = self.col * (1 - free[..., None]) + base * free[..., None]
        self.rough = self.rough * (1 - free) + (sheen + 0.06 * n2) * free
        if crackle > 0:
            c = cracks(sh, 26 * px, seed + 3)
            c2 = cracks(sh, 70 * px, seed + 5)
            k = np.maximum(sm(0.055, 0.0, c) * sm(-0.1, 0.5, n1) * 0.7, sm(0.028, 0.0, c2)) * crackle * (1 - self.keep)
            self.z -= 0.0035 * k
            self.col *= 1 - 0.55 * k[..., None]
            self.rough += 0.2 * k
        w = sm(0.012, 0.045, hp + 0.012 * n2 + 0.008 * n1) * wear * (1 - self.keep) * (1 - 0.6 * self.metal)
        self.col += (hexc(under) - self.col) * (w * sm(0.1, 0.5, n2 + n1 * 0.6 + 0.35))[..., None]
        self.rough += 0.16 * w
        d = (1 - self.ao) * dark
        self.col *= (1 - np.clip(d, 0, 0.9))[..., None]
        self.rough = np.clip(self.rough + 0.35 * d, 0.05, 1)
        g = sm(0.25, 1.0, blur(np.maximum(-hp, 0), 2 * px) * 40 + 0.25 * n1) * dust * (1 - self.keep * 0.7)
        self.col += (np.array([0.10, 0.085, 0.07], np.float32) - self.col) * (g * 0.6)[..., None]
        self.rough = np.clip(self.rough + 0.3 * g, 0.05, 1)

    @property
    def painted(self):
        return self._pt

    def start(self):
        """paint laid from now on is told from the ground by this"""
        self._pt = np.zeros_like(self.z)
        old = self.paint

        def paint(m, c, rough=None, metal=None, keep=0.0):
            old(m, c, rough, metal, keep)
            self._pt = np.maximum(self._pt, np.clip(m, 0, 1))
        self.paint = paint
        self._mouthz = np.zeros_like(self.z)

    def open_mouth(self, *a, **k):
        self._mouthz = blur(self.z, self.h * 0.03).copy()
        return self.mouth(*a, **k)

    def places(self):
        k = np.maximum(self.cp, 0.12)
        return np.stack([self.x * (1 + 0.0 * self.z) + self.sp * 0.32 * self.z, self.y, self.D[:, None] * np.sign(self.cp) * np.abs(self.cp) ** 0.86 + self.z * (0.35 + 0.65 * k) / 1.0], -1)


ONI = [(-1.25, 0.40, 0.62), (-0.95, 0.66, 0.78), (-0.6, 0.86, 0.80), (-0.1, 1.0, 0.76), (0.35, 0.95, 0.74), (0.75, 0.90, 0.72), (1.1, 0.74, 0.60), (1.25, 0.60, 0.50)]
LONG = [(-1.25, 0.30, 0.62), (-0.95, 0.50, 0.74), (-0.6, 0.66, 0.74), (-0.1, 0.86, 0.72), (0.35, 0.88, 0.74), (0.75, 0.88, 0.74), (1.1, 0.74, 0.62), (1.25, 0.58, 0.50)]
FAT = [(-1.25, 0.62, 0.62), (-0.95, 0.94, 0.80), (-0.6, 1.08, 0.84), (-0.1, 1.05, 0.80), (0.35, 0.92, 0.74), (0.75, 0.82, 0.70), (1.1, 0.66, 0.60), (1.25, 0.50, 0.50)]
FOX = [(-1.25, 0.16, 0.90), (-0.95, 0.32, 1.02), (-0.6, 0.50, 0.94), (-0.1, 0.84, 0.76), (0.35, 0.98, 0.66), (0.75, 0.90, 0.62), (1.1, 0.70, 0.56), (1.25, 0.54, 0.46)]


def scowl(f, a=1.0, inner=(0.13, 0.36), outer=(0.84, 0.86), mid=(0.46, 0.50), r=0.17):
    """the brows of anger: low between the eyes, high and flaring without, and the knot between them"""
    f.z += f.stroke([inner, mid, (0.68, 0.70), outer], [r * 0.95, r * 1.15, r, r * 0.55], [0.30 * a, 0.34 * a, 0.26 * a, 0.12 * a], sym=True)
    f.z += f.stroke([(0.075, 0.70), (0.095, 0.48), (0.13, 0.30)], [0.05, 0.075, 0.06], [0.06 * a, 0.15 * a, 0.12 * a], sym=True)
    f.z += f.stroke([(0.0, 0.62), (0.0, 0.32)], 0.030, -0.10 * a)


def wrinkles(f, seed, a=0.045, n=4):
    rng = np.random.RandomState(seed)
    for j in range(n):
        y = 0.80 + 0.105 * j
        pts = [(x, y + 0.05 * np.cos(x * 5.0 + j) + 0.10 * x * x * (1 if j % 2 else 0.6)) for x in np.linspace(-0.62 + 0.05 * j, 0.62 - 0.05 * j, 13)]
        fade = 1.0 - np.abs(np.linspace(-1, 1, 13)) ** 2.5
        f.z += f.stroke(pts, 0.038, list(a * (1.0 - 0.12 * j) * (0.8 + 0.4 * rng.rand()) * fade))
        f.z += f.stroke([(p[0], p[1] - 0.047) for p in pts], 0.022, list(-a * 0.8 * fade))


def folds(f, a=0.10, top=(0.25, -0.16), mid=(0.62, -0.42), end=(0.60, -0.86), cheek=0.20):
    f.b(0.60, -0.02, 0.25, 0.20, cheek, rot=-0.35)
    f.z += f.stroke([top, (0.46, -0.24), mid, end], [0.05, 0.075, 0.085, 0.05], [a * 0.8, a, a, a * 0.3], sym=True)
    f.z += f.stroke([(top[0] + 0.02, top[1] - 0.07), (0.43, -0.33), (mid[0] - 0.10, mid[1] - 0.04), (end[0] - 0.09, end[1])], [0.03, 0.045, 0.045, 0.03], [-a * 0.8, -a, -a, 0], sym=True)


def make(name, w, h):
    f = globals()['m_' + name](w, h)
    return f


# ------------------------------------------------------------------ the nine, and one more
def m_unblinking(w, h):
    """crimson, the scouts': three eyes and no lids; it has been looking since before you came in"""
    f = Face(w, h, ONI)
    f.start()
    scowl(f, 0.62, inner=(0.16, 0.44), mid=(0.48, 0.62), outer=(0.88, 0.92), r=0.13)
    folds(f, 0.11, cheek=0.24)
    f.b(0.44, 0.16, 0.30, 0.26, -0.13)
    f.nose(0.36, -0.10, 0.075, 0.150, 0.14, 0.40, wing=0.17, wa=0.17)
    f.b(0, -1.02, 0.26, 0.15, 0.14)
    for j, r in enumerate((0.345, 0.405)):      # the rings of somebody who does not sleep
        for s in (1, -1):
            t = np.linspace(3.5, 6.0, 15)
            f.z += f.stroke(np.stack([s * (0.43 + np.cos(t) * r), 0.17 + np.sin(t) * r * 0.86], 1), 0.026, 0.045 - 0.012 * j)
    f.eye(0.43, 0.17, 0.27, 0.27, ball=0.30, sink=0.10, lid=0.050, white='caa050', metal=0.75, iris='a01208', pupil=0.17, k=0.5)
    for s in (1, -1):      # veins
        rng = np.random.RandomState(5)
        for j in range(9):
            a = rng.uniform(0, 6.28)
            p = [(s * 0.43 + np.cos(a + q * 0.3 * rng.uniform(-1, 1)) * r, 0.17 + np.sin(a + q * 0.2) * r) for q, r in enumerate((0.125, 0.17, 0.215, 0.25))]
            f.paint(f.stroke(p, [0.003, 0.006, 0.008, 0.010], 1.0, 'flat') * 0.8, '7a0a06', None, 0.0, 1.0)
    # the third, on end in the forehead
    f.b(0, 0.86, 0.22, 0.32, 0.10)
    dx, dy = f.x, f.y - 0.86
    u, v = dy / 0.255, dx / 0.135
    arch = np.clip(1 - u * u, 0, 1) ** 0.7
    ins = sm(-0.1, 0.1, arch - np.abs(v)) * (np.abs(u) < 1.02)
    f.z += (-0.06 + 0.17 * np.sqrt(np.clip(1 - (u * 0.9) ** 2 - (v * 0.5) ** 2, 0, 1))) * ins
    t = np.linspace(-1, 1, 21)
    for s in (1, -1):
        f.z += f.stroke(np.stack([s * 0.135 * np.clip(1 - t * t, 0, 1) ** 0.7, 0.86 + t * 0.255], 1), 0.040, 0.055)
    f.paint(ins, 'caa050', 0.2, 0.75, 1)
    rr = np.hypot(dx, dy)
    f.paint(sm(0.115, 0.100, rr) * ins, 'a01208', 0.2, 0.0, 1)
    f.paint(sm(0.062, 0.050, np.hypot(dx * 2.2, dy * 0.8)) * ins, '030202', 0.12, 0.0, 1)
    up = lambda q: -0.52 + 0.05 * (1 - np.abs(q) ** 2) - 0.10 * np.abs(q) ** 3
    lo = lambda q: -0.80 + 0.10 * np.abs(q) ** 2.5
    f.open_mouth(up, lo, 0.50, 0.20, 0.070, 0.12, colr='1b0705')
    mid = lambda q: (up(q) + lo(q)) * 0.5
    f.teeth(up, 0.155, 0.49, 11, -1, 0.18, seed=3, base=-0.10, gold=(3,))
    f.teeth(lo, 0.150, 0.49, 11, 1, 0.17, seed=8, base=-0.11)
    wrinkles(f, 1, 0.03, 2)
    g = f.stroke([(0.17, 0.52), (0.48, 0.73), (0.86, 1.0)], [0.020, 0.030, 0.012], 1.0, 'flat', sym=True)
    f.gilt(g)
    f.finish('8c1410', '2a0a08', 11, wear=0.55)
    return f


def m_reader(w, h):
    """saffron, the archivists': a beak to turn the leaf with, and a mouth sewn up after the first secret"""
    f = Face(w, h, LONG)
    f.start()
    f.z += f.stroke([(0.10, 0.46), (0.42, 0.58), (0.74, 0.42)], [0.10, 0.12, 0.09], [0.15, 0.20, 0.10], sym=True)
    f.b(0.40, 0.18, 0.26, 0.20, -0.16)
    f.b(0.56, -0.16, 0.18, 0.13, 0.17)
    f.b(0.50, -0.56, 0.20, 0.30, -0.17)      # hollow cheeks
    f.eye(0.38, 0.17, 0.215, 0.13, tilt=-0.10, up=0.55, lo=1.0, ball=0.20, sink=0.10, lid=0.040, white='c8b89a', iris='241208', pupil=0.24)
    for s in (1, -1):      # rings of brass wire: spectacles, carved with the face
        t = np.linspace(0, 6.2832, 41)
        g = f.stroke(np.stack([s * 0.38 + np.cos(t) * 0.285, 0.165 + np.sin(t) * 0.25], 1), 0.020, 1.0, 'round')
        f.z += 0.045 * g
        f.gilt(sm(0.1, 0.4, g), 1.0)
    g = f.stroke([(-0.12, 0.26), (0, 0.30), (0.12, 0.26)], 0.018, 1.0, 'round')
    f.z += 0.05 * g
    f.gilt(sm(0.1, 0.4, g), 1.0)
    # the beak: long, down over the lip, with its ridge
    f.z += f.stroke([(0, 0.40), (0, 0.16), (0, -0.10), (0, -0.34), (0, -0.50)], [0.10, 0.135, 0.15, 0.115, 0.05], [0.18, 0.44, 0.74, 0.84, 0.62])
    f.z += f.stroke([(0, 0.32), (0, 0.0), (0, -0.40)], [0.03, 0.035, 0.02], [0.03, 0.05, 0.03])
    f.b(0.12, -0.10, 0.060, 0.045, -0.13, rot=0.5)
    f.paint(sm(0.45, 0.9, bump(f.x, f.y, 0.12, -0.10, 0.05, 0.035, 0.5) + bump(f.x, f.y, -0.12, -0.10, 0.05, 0.035, -0.5)), '0a0503', 0.6, 0, 0.6)
    # the mouth: shut, and laced
    ml = [(x, -0.80 + 0.03 * np.cos(x * 7)) for x in np.linspace(-0.40, 0.40, 15)]
    f.z += f.stroke([(p[0], p[1] + 0.055) for p in ml], 0.055, 0.085)
    f.z += f.stroke([(p[0], p[1] - 0.060) for p in ml], 0.060, 0.090)
    s0 = f.stroke(ml, 0.024, -0.16)
    f.z += s0
    f.paint(sm(-0.03, -0.11, s0), '0c0503', 0.6, 0, 1)
    for j, x in enumerate(np.linspace(-0.34, 0.34, 9)):
        d = 0.045 if j % 2 else -0.045
        p = [(x - d, -0.80 + 0.125), (x, -0.80), (x + d, -0.80 - 0.13)]
        g = f.stroke(p, 0.017, 1.0, 'round')
        f.z = np.maximum(f.z, 0) * 0 + f.z + 0.060 * g
        f.paint(sm(0.05, 0.3, g), '150e0c', 0.8, 0, 1)
        for q in (p[0], p[2]):
            h0 = bump(f.x, f.y, q[0], q[1], 0.026)
            f.z -= 0.05 * h0 * f.front
            f.paint(sm(0.4, 0.8, h0) * 0.8, '1a0806', 0.7, 0, 1)
    f.b(0, -1.06, 0.17, 0.12, 0.12)
    wrinkles(f, 2, 0.050, 4)
    for j in range(4):
        f.z += f.stroke([(0.60, 0.16 - 0.03 * j), (0.76, 0.24 - 0.10 * j)], 0.018, -0.030, sym=True)
    # ink on the fingers it has not got: three spots under one eye, and a line of writing down the beak
    for q in ((0.52, -0.02, 0.024), (0.58, -0.09, 0.017), (0.50, -0.12, 0.011)):
        f.paint(sm(0.45, 0.6, bump(f.x, f.y, *q)), '120a08', 0.3)
    f.finish('b4701a', '3c1c08', 23, wear=0.5, dust=0.45)
    return f


def m_creditor(w, h):
    """gold, the counters': coins for eyes, as one lays them on the dead, and pleased to see you"""
    f = Face(w, h, FAT)
    f.start()
    f.z += f.stroke([(0.14, 0.52), (0.44, 0.66), (0.78, 0.46)], [0.09, 0.12, 0.07], [0.12, 0.18, 0.06], sym=True)
    f.b(0.42, 0.24, 0.27, 0.23, -0.12)
    f.b(0.62, -0.20, 0.30, 0.25, 0.34)
    f.nose(0.30, -0.10, 0.10, 0.20, 0.10, 0.42, wing=0.23, wa=0.24, nostril=0.07)
    for s in (1, -1):
        dx, dy = f.x - s * 0.42, f.y - 0.23
        r = np.hypot(dx, dy) / 0.245
        disc = sm(1.02, 0.98, r)
        f.z = f.z * (1 - disc) + disc * (blur(f.z, h * 0.05) + 0.10)
        ring = np.exp(-((r - 0.92) / 0.05) ** 2)
        a = np.arctan2(dy, dx)
        spokes = np.maximum(0, np.cos(a * 8)) ** 14 * sm(0.18, 0.26, r) * sm(0.80, 0.74, r)
        rel = 0.030 * ring + 0.024 * spokes + 0.022 * np.exp(-((r - 0.74) / 0.04) ** 2) + 0.03 * sm(0.20, 0.14, r)
        mill = 0.010 * np.cos(a * 60) * sm(0.93, 0.97, r)
        f.z += disc * (rel + mill)
        f.gilt(disc, 1.0)
        f.paint(disc * sm(0.022, 0.0, rel) * 0.55, '3a200c', 0.5, 0.5, 1.0)
        f.paint(sm(0.055, 0.045, np.hypot(dx, dy)) * disc, '050303', 0.5, 0.0, 1.0)
        t = np.linspace(0, 6.2832, 41)
        f.z += f.stroke(np.stack([s * 0.42 + np.cos(t) * 0.275, 0.23 + np.sin(t) * 0.265], 1), 0.036, 0.055)
    up = lambda q: -0.50 - 0.02 * (1 - q * q) + 0.30 * np.abs(q) ** 2.2
    lo = lambda q: -0.94 + 0.70 * np.abs(q) ** 2.6
    f.open_mouth(up, lo, 0.72, 0.24, 0.070, 0.12, colr='3a0d08')
    f.teeth(up, 0.20, 0.70, 14, -1, 0.20, seed=4, base=-0.10, gold=(2, 3, 5, 6, 8, 9, 10, 12), gone=(4,))
    f.teeth(lo, 0.15, 0.68, 14, 1, 0.17, seed=9, base=-0.13, gold=(1, 4, 5, 7, 11, 12), gone=(9,))
    f.z += f.stroke([(0.30, -0.12), (0.60, -0.16), (0.86, -0.02)], [0.05, 0.07, 0.04], [0.06, 0.08, 0.03], sym=True)
    f.z += f.stroke([(0.30, -1.02), (0.70, -0.92), (0.98, -0.62)], [0.06, 0.09, 0.05], [0.06, 0.11, 0.03], sym=True)
    f.b(0, -1.10, 0.24, 0.10, 0.12)
    wrinkles(f, 3, 0.035, 3)
    f.b(0, 0.92, 0.075, 0.075, 0.07)
    f.paint(sm(0.45, 0.65, bump(f.x, f.y, 0, 0.92, 0.075)), '8c1410', 0.15, 0.0, 1.0)
    f.finish('a8762e', '5a2410', 31, wear=0.75, dust=0.4, sheen=0.34)
    f.metal = np.maximum(f.metal, 0.72 * (1 - np.clip(f._pt, 0, 1)) * sm(0.15, 0.4, f.col[..., 0]))
    return f


def m_host(w, h):
    """green, the tea masters': so glad you could come; its tongue is a ladle"""
    f = Face(w, h, FAT)
    f.start()
    f.z += f.stroke([(0.10, 0.50), (0.40, 0.72), (0.80, 0.60)], [0.10, 0.12, 0.07], [0.14, 0.20, 0.08], sym=True)
    f.b(0.42, 0.22, 0.28, 0.20, -0.10)
    f.b(0.62, -0.10, 0.27, 0.22, 0.32)
    # eyes shut with smiling, and something looking out of them
    f.eye(0.43, 0.20, 0.27, 0.15, tilt=0.06, up=1.0, lo=-0.45, ball=0.15, sink=0.06, lid=0.050, white='d0c070', iris='14100a', pupil=0.22)
    for j in range(4):
        f.z += f.stroke([(0.70, 0.22 - 0.05 * j), (0.90, 0.32 - 0.13 * j)], 0.022, -0.040, sym=True)
    f.nose(0.34, -0.08, 0.09, 0.21, 0.10, 0.44, wing=0.24, wa=0.26, nostril=0.075)
    up = lambda q: -0.44 + 0.06 * np.cos(q * 9.0) * (1 - q * q) + 0.32 * np.abs(q) ** 2.4
    lo = lambda q: -0.98 + 0.86 * np.abs(q) ** 2.4
    ins = f.open_mouth(up, lo, 0.74, 0.30, 0.070, 0.13, colr='5a1210')
    f.teeth(up, 0.15, 0.72, 16, -1, 0.17, seed=5, base=-0.12, gone=(6,))
    f.teeth(lo, 0.13, 0.66, 12, 1, 0.16, seed=6, base=-0.16)
    tg = f.stroke([(0, -0.66), (0.0, -0.95), (0.0, -1.2)], [0.15, 0.16, 0.13], 1.0, 'round')      # the root of the tongue
    f.z = np.maximum(f.z, np.where(tg > 0.05, f._mouthz - 0.16 + 0.26 * tg, -9))
    f.paint(sm(0.05, 0.25, tg), '8a1c16', 0.2, 0.0, 1.0)
    f.z += f.stroke([(0.30, -0.10), (0.62, -0.30), (0.90, -0.10)], [0.05, 0.08, 0.04], [0.06, 0.08, 0.03], sym=True)
    f.b(0, -1.12, 0.26, 0.09, 0.10)
    rng = np.random.RandomState(17)
    for j in range(26):      # warts, or buds
        a, r = rng.uniform(0, 6.28), rng.uniform(0.45, 1.0)
        x, y = np.cos(a) * r * 0.95, 0.15 + np.sin(a) * r * 0.95
        if abs(x) < 0.68 and -1.0 < y < 0.42:
            continue
        s = rng.uniform(0.022, 0.045)
        f.z += 0.9 * s * bump(f.x, f.y, x, y, s) * f.front
    wrinkles(f, 4, 0.045, 4)
    g = f.stroke([(0.12, 0.62), (0.42, 0.84), (0.80, 0.72), (0.96, 0.52)], [0.012, 0.022, 0.018, 0.008], 1.0, 'flat', sym=True)
    f.gilt(g)
    f.finish('2c5c34', '1a1c08', 41, wear=0.55)
    return f


def m_flatterer(w, h):
    """turquoise, the painters': a beautiful face, and the half of it that has slipped"""
    f = Face(w, h, LONG)
    f.start()
    x, y = f.x, f.y
    # the calm half (the wearer's right, x < seam): smooth, a little smile, an eye half shut
    seam = 0.10 + 0.10 * np.sin(y * 3.1 + 0.6) + 0.045 * np.sin(y * 11.0) + 0.018 * np.sin(y * 31.0)
    dm = sm(-0.010, 0.010, x - seam)      # 1: the demon's half
    calm = Face(w, h, LONG)
    calm.start()
    calm.z += calm.stroke([(0.14, 0.42), (0.40, 0.53), (0.68, 0.44)], [0.055, 0.060, 0.030], [0.07, 0.085, 0.03], sym=True)
    calm.b(0.38, 0.19, 0.24, 0.15, -0.10)
    calm.eye(0.37, 0.18, 0.205, 0.085, tilt=0.05, up=0.85, lo=0.75, ball=0.13, sink=0.05, lid=0.028, white='e8e0d0', iris='1a2a30', pupil=0.22)
    calm.nose(0.42, -0.12, 0.055, 0.085, 0.14, 0.30, wing=0.095, wa=0.09, nostril=0.036, na=0.08)
    calm.b(0.50, -0.18, 0.28, 0.24, 0.06)
    lip = [(q, -0.52 + 0.035 * np.cos(q * 13.0) + 0.16 * q * q) for q in np.linspace(-0.25, 0.25, 15)]
    calm.z += calm.stroke([(p[0], p[1] + 0.040) for p in lip], [0.02] + [0.040] * 13 + [0.02], 0.060)
    calm.z += calm.stroke([(p[0] * 0.8, p[1] - 0.060) for p in lip], [0.02] + [0.050] * 13 + [0.02], 0.075)
    s0 = calm.stroke(lip, 0.013, -0.045)
    calm.z += s0
    lp = calm.stroke([(p[0], p[1] + 0.025) for p in lip], [0.01] + [0.052] * 13 + [0.01], 1.0, 'flat') + calm.stroke([(p[0] * 0.8, p[1] - 0.050) for p in lip], [0.01] + [0.055] * 13 + [0.01], 1.0, 'flat')
    calm.paint(np.clip(lp, 0, 1), '9c2018', 0.18)
    calm.paint(sm(-0.01, -0.035, s0), '14060a', 0.4, 0, 1)
    calm.paint(calm.stroke([(0.13, 0.44), (0.40, 0.555), (0.70, 0.455)], [0.018, 0.026, 0.008], 1.0, 'flat', sym=True), '0a1216', 0.3)
    calm.b(0, -1.02, 0.17, 0.12, 0.09)
    calm.paint(sm(0.5, 0.62, bump(x, y, 0, 0.80, 0.055)), '9c2018', 0.2)
    # the other
    dem = Face(w, h, LONG)
    dem.start()
    scowl(dem, 1.0, inner=(0.13, 0.34), mid=(0.44, 0.48), outer=(0.80, 0.84), r=0.16)
    folds(dem, 0.12, cheek=0.22, end=(0.48, -0.9), mid=(0.52, -0.46))
    dem.eye(0.39, 0.15, 0.225, 0.135, tilt=0.34, up=0.8, lo=1.0, ball=0.22, sink=0.12, lid=0.042, white='d8a83c', metal=0.7, iris='7c1008', pupil=0.18, slit=True)
    dem.nose(0.36, -0.10, 0.08, 0.15, 0.14, 0.42, wing=0.17, wa=0.18)
    up = lambda q: -0.42 + 0.02 * np.cos(q * 8) - 0.12 * np.abs(q) ** 2
    lo = lambda q: -0.92 + 0.34 * np.abs(q) ** 2.4
    dem.open_mouth(up, lo, 0.50, 0.28, 0.060, 0.11, colr='1a0508')
    dem.teeth(up, 0.17, 0.49, 10, -1, 0.19, seed=12, base=-0.10, sharp=0.75, rag=0.35)
    dem.teeth(lo, 0.16, 0.46, 9, 1, 0.18, seed=13, base=-0.12, sharp=0.75, rag=0.35)
    wrinkles(dem, 5, 0.05, 4)
    dem.b(0, -1.06, 0.2, 0.12, 0.12)
    dem.finish('5a1418', '12060a', 52, wear=0.45, dust=0.5)
    calm.finish('2f8f8a', '0e3a3c', 51, wear=0.25, dust=0.12, crackle=0.55, sheen=0.16)
    # laid over one another: the calm one is a finger thick and lies on top
    f.z = calm.z * (1 - dm) + (dem.z - 0.12) * dm
    f.z += 0.05 * np.exp(-((x - seam + 0.02) / 0.022) ** 2) * (1 - dm)
    for a in ('col', 'rough', 'metal', 'keep', 'ao'):
        c0, d0 = getattr(calm, a), getattr(dem, a)
        q = dm[..., None] if c0.ndim == 3 else dm
        setattr(f, a, c0 * (1 - q) + d0 * q)
    edge = np.exp(-((x - seam) / 0.012) ** 2)
    f.col += (hexc('e0d8c8') - f.col) * (np.exp(-((x - seam + 0.012) / 0.010) ** 2) * (1 - dm))[..., None]      # the gesso shows where it broke
    sh = np.exp(-np.maximum(x - seam, 0) / 0.09) * dm
    f.col *= (1 - 0.6 * sh)[..., None]
    f.ao = f.ao * (1 - 0.45 * sh)
    f._pt = np.ones_like(f.z)
    return f


def m_sleeper(w, h):
    """blue, the dreamers': asleep, and it is a mistake to count on it"""
    f = Face(w, h, ONI)
    f.start()
    # brows like clouds, each rolled in at its end
    for s in (1, -1):
        for (cx, cy, r, tw) in ((0.70, 0.60, 0.17, 1.0), (0.36, 0.52, 0.13, -1.0)):
            t = np.linspace(0, 8.0, 34)
            rr = r * (1 - t / 9.5)
            f.z += f.stroke(np.stack([s * (cx + np.cos(t * tw + 2.6) * rr), cy + np.sin(t * tw + 2.6) * rr * 0.9], 1), np.linspace(0.050, 0.020, 34), np.linspace(0.13, 0.08, 34))
        f.z += f.stroke([(s * 0.10, 0.40), (s * 0.30, 0.42), (s * 0.52, 0.47)], [0.07, 0.09, 0.07], [0.12, 0.15, 0.10])
    f.b(0.42, 0.10, 0.30, 0.20, 0.19)      # full lids
    t = np.linspace(-1, 1, 21)
    for s in (1, -1):
        arc = np.stack([s * (0.42 + t * 0.29), 0.055 - 0.115 * (1 - t * t)], 1)
        c = f.stroke(arc, 0.020, -0.10)
        f.z += c + f.stroke(arc + (0, -0.050), 0.032, 0.050)
        f.paint(sm(-0.02, -0.075, c), '04060c', 0.5, 0, 1)
        for j in range(9):      # lashes of gilt
            q = -0.85 + 1.7 * j / 8
            p = np.array([s * (0.42 + q * 0.29), 0.055 - 0.115 * (1 - q * q)])
            f.gilt(f.stroke([p + (0, -0.02), p + (s * 0.03 * q, -0.085 - 0.02 * (1 - q * q))], [0.010, 0.004], 1.0, 'flat'), 1.0)
    f.nose(0.34, -0.14, 0.09, 0.17, 0.12, 0.38, wing=0.19, wa=0.20, nostril=0.06)
    folds(f, 0.07, cheek=0.18)
    up = lambda q: -0.60 + 0.045 * np.cos(q * 6.0) - 0.05 * q * q
    lo = lambda q: -0.80 + 0.14 * np.abs(q) ** 2
    f.open_mouth(up, lo, 0.30, 0.26, 0.075, 0.13, colr='0c1430')
    f.teeth(up, 0.055, 0.28, 8, -1, 0.14, seed=21, base=-0.12)
    f.b(0, -1.04, 0.24, 0.14, 0.14)
    rng = np.random.RandomState(77)
    for j in range(60):      # stars
        x, y = rng.uniform(-0.85, 0.85), rng.uniform(-1.05, 1.15)
        if (abs(abs(x) - 0.42) < 0.32 and -0.12 < y < 0.24) or (abs(x) < 0.38 and -0.95 < y < -0.45):
            continue
        r = rng.choice([0.016, 0.024, 0.040], p=[0.5, 0.35, 0.15])
        dx, dy = f.x - x, f.y - y
        st = np.exp(-(np.abs(dx) * np.abs(dy)) / (r * r * 0.05) - (dx * dx + dy * dy) / (r * r * 4.0))
        f.gilt(sm(0.35, 0.6, st) * f.front, 0.5)
    f.finish('1b3570', '0a0c18', 61, wear=0.45, sheen=0.22)
    return f


def m_master(w, h):
    """violet, the swordsmen's: four fangs and a broken horn. It is the only one that is as angry as it looks"""
    f = Face(w, h, ONI)
    f.start()
    scowl(f, 1.30, inner=(0.13, 0.30), mid=(0.46, 0.44), outer=(0.86, 0.86), r=0.18)
    folds(f, 0.16, top=(0.27, -0.12), mid=(0.70, -0.44), end=(0.70, -0.92), cheek=0.30)
    f.b(0.43, 0.13, 0.26, 0.17, -0.16)
    f.eye(0.43, 0.12, 0.25, 0.135, tilt=0.30, up=0.62, lo=1.0, ball=0.25, sink=0.12, lid=0.048, white='d8a83c', metal=0.75, iris='8a0c06', pupil=0.17)
    f.nose(0.34, -0.06, 0.10, 0.20, 0.20, 0.52, wing=0.24, wa=0.30, nostril=0.085, na=0.22, wy=0.02)
    for j in range(3):
        f.z += f.stroke([(-0.13, 0.20 - 0.085 * j), (0, 0.235 - 0.085 * j), (0.13, 0.20 - 0.085 * j)], 0.026, 0.045)
    up = lambda q: -0.40 + 0.10 * np.cos(q * 7.0) * (1 - q * q) - 0.13 * np.abs(q) ** 3
    lo = lambda q: -0.99 + 0.40 * np.abs(q) ** 3
    f.open_mouth(up, lo, 0.62, 0.34, 0.082, 0.17, colr='7a5a28', lipmetal=0.8)
    f.teeth(up, 0.16, 0.60, 12, -1, 0.20, seed=31, base=-0.10)
    f.teeth(lo, 0.15, 0.56, 10, 1, 0.18, seed=32, base=-0.14)
    tg = f.stroke([(0, -0.62), (0.0, -0.82)], [0.20, 0.17], 1.0, 'round')
    f.z = np.where(tg > 0.05, np.maximum(f.z, f._mouthz - 0.36 + 0.16 * tg), f.z)
    f.paint(sm(0.05, 0.25, tg) * sm(-0.02, 0.05, f._mouthz - 0.1 - f.z) , '6a1210', 0.25, 0.0, 1.0)
    f.b(0, -1.12, 0.30, 0.10, 0.20)
    f.z += f.stroke([(0.0, -1.06), (0.0, -1.22)], 0.03, -0.06)
    wrinkles(f, 6, 0.060, 4)
    for q in (((0.17, 0.40), (0.50, 0.58), (0.88, 0.99)), ((0.17, -0.24), (0.52, -0.30), (0.80, -0.48))):
        f.gilt(f.stroke(q, [0.012, 0.024, 0.008], 1.0, 'flat', sym=True))
    f.finish('43225f', '120814', 71, wear=0.6, sheen=0.2)
    return f


def m_nurse(w, h):
    """white, the healers': a fox. It has washed its hands"""
    f = Face(w, h, FOX)
    f.start()
    f.z += f.stroke([(0.10, 0.40), (0.40, 0.58), (0.78, 0.74)], [0.08, 0.10, 0.05], [0.09, 0.12, 0.04], sym=True)
    f.b(0.42, 0.22, 0.24, 0.13, -0.09, rot=0.4)
    f.b(0.56, -0.05, 0.24, 0.18, 0.12, rot=-0.3)
    f.eye(0.40, 0.21, 0.235, 0.070, tilt=0.42, up=0.9, lo=0.8, ball=0.09, sink=0.05, lid=0.030, white='caa04a', metal=0.5, iris='160a06', pupil=0.20, slit=True)
    # the muzzle, and its black end
    f.z += f.stroke([(0, 0.34), (0, 0.0), (0, -0.36), (0, -0.62)], [0.10, 0.16, 0.19, 0.17], [0.08, 0.24, 0.48, 0.62])
    f.b(0, -0.62, 0.105, 0.070, 0.13)
    f.paint(sm(0.40, 0.62, bump(f.x, f.y, 0, -0.60, 0.115, 0.080)), '0c0808', 0.16, 0, 1)
    f.b(0.045, -0.635, 0.026, 0.018, -0.05)
    c = f.stroke([(0, -0.70), (0, -0.79)], 0.014, -0.05) + f.stroke([(0.0, -0.79), (0.16, -0.84), (0.33, -0.76), (0.45, -0.60)], [0.016, 0.018, 0.016, 0.008], [-0.07, -0.085, -0.07, -0.02], sym=True)
    f.z += c
    f.paint(sm(-0.012, -0.045, c), '16080a', 0.5, 0, 1)
    f.z += f.stroke([(0.05, -0.90), (0.2, -0.90), (0.30, -0.82)], [0.04, 0.05, 0.03], 0.04, sym=True)
    # what is painted on: vermilion at the eyes, the brow, and whiskers
    red = f.stroke([(0.20, 0.12), (0.42, 0.235), (0.66, 0.40), (0.84, 0.58)], [0.045, 0.110, 0.075, 0.010], 1.0, 'flat', sym=True)
    f.paint(red * (1 - f.keep), 'a81c12', 0.25)
    f.paint(f.stroke([(0.20, 0.52), (0.34, 0.70), (0.42, 0.90)], [0.010, 0.030, 0.006], 1.0, 'flat', sym=True), 'a81c12', 0.25)
    f.paint(f.stroke([(0, 0.56), (0, 0.72), (0, 0.94)], [0.006, 0.030, 0.006], 1.0, 'flat'), 'a81c12', 0.25)
    for j in range(3):
        f.paint(f.stroke([(0.26, -0.52 + 0.05 * j), (0.42, -0.44 + 0.09 * j), (0.62, -0.42 + 0.14 * j)], [0.005, 0.012, 0.003], 1.0, 'flat', sym=True), 'a81c12', 0.25)
    f.gilt(f.stroke([(0.17, 0.115), (0.40, 0.31), (0.63, 0.385)], [0.004, 0.010, 0.004], 1.0, 'flat', sym=True))
    f.finish('d8d2c4', '8a7a62', 81, wear=0.30, dust=0.30, crackle=0.9, sheen=0.30, dark=0.5)
    return f


def m_mouth(w, h):
    """white, and nine metres high: whoever goes farther goes in by it"""
    f = Face(w, h, FAT)
    f.start()
    scowl(f, 0.85, inner=(0.12, 0.48), mid=(0.44, 0.64), outer=(0.88, 0.92), r=0.15)
    f.b(0.60, -0.02, 0.28, 0.20, 0.32, rot=-0.3)
    f.b(0.42, 0.32, 0.26, 0.15, -0.12, rot=0.3)
    f.eye(0.43, 0.31, 0.26, 0.120, tilt=0.26, up=0.70, lo=0.62, ball=0.20, sink=0.10, lid=0.045, white='d8a83c', metal=0.75, iris='8a0c06', pupil=0.15)
    f.nose(0.46, 0.02, 0.085, 0.18, 0.14, 0.46, wing=0.22, wa=0.26, nostril=0.075, na=0.18)
    up = lambda q: -0.20 - 0.05 * (1 - q * q) + 0.20 * np.abs(q) ** 2.2
    lo = lambda q: -1.04 + 1.00 * np.abs(q) ** 3.0
    f.open_mouth(up, lo, 0.86, 0.36, 0.075, 0.14, colr='8c1410')
    f.teeth(up, 0.19, 0.84, 16, -1, 0.22, seed=41, base=-0.08, gold=(5,), col='e4d6b0')
    f.teeth(lo, 0.15, 0.78, 14, 1, 0.20, seed=42, base=-0.14, col='e4d6b0')
    f.z += f.stroke([(0.27, 0.02), (0.58, -0.02), (0.92, 0.14)], [0.05, 0.075, 0.03], [0.08, 0.10, 0.03], sym=True)
    f.z += f.stroke([(0.30, -1.12), (0.72, -0.98), (1.0, -0.60)], [0.05, 0.07, 0.04], [0.05, 0.08, 0.02], sym=True)
    wrinkles(f, 9, 0.045, 4)
    for q, r in ((((0.16, 0.62), (0.46, 0.80), (0.90, 1.02)), [0.02, 0.055, 0.008]), (((0.50, -0.02), (0.72, -0.10), (0.94, -0.02)), [0.01, 0.030, 0.005])):
        f.paint(f.stroke(q, r, 1.0, 'flat', sym=True), '9a1810', 0.3)
    f.paint(f.stroke([(0.20, 0.17), (0.44, 0.17), (0.72, 0.34)], [0.01, 0.028, 0.006], 1.0, 'flat', sym=True), '0c0606', 0.3)
    f.paint(sm(0.45, 0.65, bump(f.x, f.y, 0, 0.92, 0.070)), '9a1810', 0.25)
    f.finish('d2cabb', '6a5a48', 91, wear=0.55, dust=0.65, crackle=1.0, sheen=0.36, dark=0.7)
    # it stands in a wet cave: streaks down from everything that juts
    n = noise((f.h, f.w), f.w * 0.02, 95, 3)
    n = blur(np.repeat(n[: f.h // 24], 24, 0)[: f.h] if False else n, 1.0)
    st = np.repeat(noise((8, f.w), f.w * 0.012, 96, 3)[3][None, :], f.h, 0)
    f.col *= (1 - 0.30 * sm(0.05, 0.6, st + 0.35 * n) * (1 - f.keep) * sm(1.2, -0.4, f.y))[..., None]
    f.rough = np.clip(f.rough - 0.10 * sm(0.05, 0.6, st + 0.35 * n), 0.1, 1)
    return f


def m_abbot(w, h):
    """black, and not grinning. It has been broken, and whoever mended it wanted one to know"""
    f = Face(w, h, ONI)
    f.start()
    scowl(f, 0.80, inner=(0.12, 0.36), mid=(0.44, 0.50), outer=(0.86, 0.80), r=0.15)
    folds(f, 0.10, cheek=0.22)
    f.b(0.42, 0.15, 0.27, 0.16, -0.13)
    f.eye(0.42, 0.15, 0.235, 0.095, tilt=0.16, up=0.62, lo=0.70, ball=0.10, sink=0.12, lid=0.040, white='020202', iris='020202', pupil=0.3)
    f.nose(0.36, -0.10, 0.080, 0.150, 0.16, 0.42, wing=0.175, wa=0.18, nostril=0.06)
    lip = [(q, -0.60 + 0.03 * np.cos(q * 9.0) - 0.16 * q * q) for q in np.linspace(-0.44, 0.44, 19)]      # shut, and turned down
    f.z += f.stroke([(p[0], p[1] + 0.055) for p in lip], [0.03] + [0.060] * 17 + [0.03], 0.095)
    f.z += f.stroke([(p[0] * 0.86, p[1] - 0.070) for p in lip], [0.03] + [0.070] * 17 + [0.03], 0.105)
    c = f.stroke(lip, 0.018, -0.10)
    f.z += c
    f.b(0, -1.04, 0.25, 0.14, 0.16)
    f.z += f.stroke([(-0.2, -0.86), (0, -0.83), (0.2, -0.86)], 0.035, -0.06)
    wrinkles(f, 7, 0.035, 3)
    rng = np.random.RandomState(9)

    def crack(p, a, n, st, w0):
        pts = [np.array(p, float)]
        for j in range(n):
            a += rng.uniform(-0.55, 0.55)
            pts.append(pts[-1] + np.array([np.cos(a), np.sin(a)]) * st * rng.uniform(0.7, 1.3))
        return pts, np.linspace(w0, w0 * 0.35, len(pts))
    for p, a, n, s, wd in (((-0.62, 1.05), -1.0, 13, 0.125, 0.014), ((-0.17, 0.40), -0.35, 7, 0.10, 0.010), ((0.02, -0.02), -1.2, 8, 0.10, 0.010), ((-0.36, 0.72), 0.5, 8, 0.11, 0.009), ((0.40, -0.35), -0.4, 5, 0.10, 0.008), ((0.18, -0.62), -1.5, 5, 0.10, 0.008)):
        q, wds = crack(p, a, n, s, wd)
        g = f.stroke(q, list(wds), 1.0, 'round')
        f.z += 0.016 * g
        f.gilt(sm(0.05, 0.35, g), 1.0)
    f.finish('0d0b0e', '2a1610', 101, wear=0.35, sheen=0.15, dust=0.3)
    return f


NAMES = ['unblinking', 'reader', 'creditor', 'host', 'flatterer', 'sleeper', 'master', 'nurse', 'mouth', 'abbot']
GRID = {'mouth': (168, 210)}
PIC = {'mouth': (1536, 1920)}


# ------------------------------------------------------------------ baking
def norm(a):
    return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)


def bake(name, fast=False):
    w, h = PIC.get(name, (896, 1120))
    if fast:
        w, h = w // 2, h // 2
    f = make(name, w, h)
    P = f.places()
    gw, gh = GRID.get(name, (88, 110))
    s = max(1.0, 0.45 * w / gw)
    Pb = np.stack([blur(P[..., c].astype(np.float32), s) for c in range(3)], -1)
    ix = np.round(np.linspace(0, w - 1, gw + 1)).astype(int)
    iy = np.round(np.linspace(0, h - 1, gh + 1)).astype(int)
    Q = Pb[iy][:, ix]
    for e in (0, -1):
        Q[:, e] = P[iy, ix[e]]
        Q[e] = P[iy[e], ix]
    # the normals of the grid, as bn_orn.gd's `cloth` makes them, and those of the carving, told in the grid's own frame

    def frame(A):
        du = np.empty_like(A)
        dv = np.empty_like(A)
        du[:, 1:-1] = A[:, 2:] - A[:, :-2]
        du[:, 0] = A[:, 1] - A[:, 0]
        du[:, -1] = A[:, -1] - A[:, -2]
        dv[1:-1] = A[2:] - A[:-2]
        dv[0] = A[1] - A[0]
        dv[-1] = A[-1] - A[-2]
        return norm(np.cross(dv, du)), norm(du)
    Ng, Tg = frame(Q)
    Nf, _ = frame(P)

    def up(A):
        return np.stack([np.asarray(Image.fromarray(A[..., c].astype(np.float32), 'F').resize((w, h), Image.BILINEAR)) for c in range(3)], -1)
    N, T = norm(up(Ng)), up(Tg)
    T = norm(T - N * (T * N).sum(-1, keepdims=True))
    B = np.cross(N, T)
    n = np.stack([(Nf * T).sum(-1), (Nf * B).sum(-1), np.maximum((Nf * N).sum(-1), 0.12)], -1)
    n = norm(n)
    fine = noise((h, w), 5 * h / 1120.0, 1234, 2) * 0.02 * (1 - f.keep)
    n[..., 0] += fine
    n = norm(n)
    return f, P, Nf, Q, n


def save(name, f, Q, n):
    os.makedirs(OUT, exist_ok=True)
    np.concatenate([np.array([Q.shape[1], Q.shape[0]], np.float32).astype('<f4').view(np.uint8), Q.astype('<f2').reshape(-1).view(np.uint8)]).tofile(os.path.join(OUT, name + '.pos'))
    pic = lambda a: Image.fromarray(np.clip(a * 255.0 + 0.5, 0, 255).astype(np.uint8))
    pic(f.col).save(os.path.join(OUT, name + '_a.jpg'), quality=92, subsampling=0)
    pic(n * 0.5 + 0.5).save(os.path.join(OUT, name + '_n.jpg'), quality=93, subsampling=0)
    pic(np.stack([np.clip(f.ao, 0, 1), f.rough, f.metal], -1)).resize((f.w // 2, f.h // 2), Image.LANCZOS).save(os.path.join(OUT, name + '_o.jpg'), quality=90, subsampling=0)


def look(f, P, N, size=330):
    """the face from the front, by one warm lamp and a cold sky: only to judge by"""
    L = norm(np.array([-0.45, 0.55, 0.72]))
    V = np.array([0, 0, 1.0])
    col = np.clip(f.col, 0, 1) ** 2.2
    nl = np.clip(N @ L, 0, 1)
    hh = norm(L + V)
    g = 2.0 / np.maximum(f.rough ** 4 * 1.0, 1e-3)
    sp = np.clip(N @ hh, 0, 1) ** np.minimum(g, 900) * (0.12 + 0.02 * np.minimum(g, 200))
    R = 2 * (N @ V)[..., None] * N - V
    env = 0.10 + 0.55 * sm(-0.1, 0.9, R[..., 1])
    F = 0.04 + 0.96 * (1 - np.clip(N[..., 2], 0, 1)) ** 5
    spec = (1 - f.metal[..., None]) * (F * env * (1 - f.rough))[..., None] * np.array([0.8, 0.9, 1.1]) + f.metal[..., None] * col * env[..., None] * 1.6
    out = col * (1 - f.metal[..., None]) * (1.5 * nl[..., None] * np.array([1.0, 0.86, 0.68]) + 0.22 * (0.5 + 0.5 * N[..., 1:2]) * np.array([0.7, 0.85, 1.1]) + 0.06)
    out += sp[..., None] * nl[..., None] * (0.25 * (1 - f.metal[..., None]) + 1.2 * f.metal[..., None] * col) + spec
    out *= f.ao[..., None]
    out = np.clip(out, 0, None)
    out = (out / (1 + out * 0.45)) ** (1 / 2.2)
    # thrown onto the picture plane by nearest place, back to front
    S = size
    im = np.full((int(S * 1.3), S, 3), 0.16, np.float32)
    u = ((P[..., 0] / 1.2 * 0.5 + 0.5) * (S - 1)).astype(int)
    v = ((0.5 - P[..., 1] / (1.2 * 1.3) * 0.5) * (int(S * 1.3) - 1)).astype(int)
    ok = (N[..., 2] > 0) & (u >= 0) & (u < S) & (v >= 0) & (v < im.shape[0])
    o = np.argsort(P[..., 2][ok], kind='stable')
    im[v[ok][o], u[ok][o]] = out[ok][o]
    return Image.fromarray(np.clip(im * 255, 0, 255).astype(np.uint8))


if __name__ == '__main__':
    a = dict((q.lstrip('-').split('=', 1) + ['1'])[:2] for q in sys.argv[1:])
    names = a['only'].split(',') if 'only' in a else NAMES
    ims = []
    for nm in names:
        f, P, Nf, Q, n = bake(nm, 'fast' in a)
        if 'no-write' not in a:
            save(nm, f, Q, n)
        if 'sheet' in a:
            ims.append(look(f, P, Nf))
        print(nm, Q.shape, 'z %.2f..%.2f' % (P[..., 2].min(), P[..., 2].max()), flush=True)
    if 'sheet' in a:
        c = min(5, len(ims))
        r = (len(ims) + c - 1) // c
        W, HH = ims[0].size
        sh = Image.new('RGB', (W * c, HH * r))
        for j, im in enumerate(ims):
            sh.paste(im, (W * (j % c), HH * (j // c)))
        sh.save(a['sheet'])
