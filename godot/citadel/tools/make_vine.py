"""The scroll behind the Song's letters: a stem that runs along a band in half rounds, a branch that goes on turning into each of them, half palmettes on both and a flower where the branch
ends. Four band heights long, and it closes on itself. Red: stems and leaves, green: flowers (data/art/tr_vine.webp; shaders/cd_ink.gdshaderinc).
    cd godot/citadel/tools && python3 make_vine.py"""
import math, os
import numpy as np
from PIL import Image, ImageDraw
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
H, LONG, SS = 512, 4, 3
S = H * SS
CELLS = 6
P = LONG / CELLS
AX, AY = P / 2, 0.350


def bez(a, b, c, d, n=14):
    t = np.linspace(0, 1, n)[:, None]
    a, b, c, d = (np.asarray(v, float)[None, :] for v in (a, b, c, d))
    return a * (1 - t) ** 3 + 3 * b * t * (1 - t) ** 2 + 3 * c * t * t * (1 - t) + d * t ** 3


# half a palmette: it leaves the stem along it, swells, and its tip turns back
LEAF = np.concatenate([bez((0, 0), (0.42, -0.10), (0.92, 0.05), (1.0, 0.56)), bez((1.0, 0.56), (0.88, 0.34), (0.74, 0.34), (0.66, 0.46)), bez((0.66, 0.46), (0.52, 0.30), (0.42, 0.32), (0.36, 0.42)),
                       bez((0.36, 0.42), (0.26, 0.22), (0.12, 0.12), (0, 0.06))])


class Band:
    def __init__(self):
        self.im = Image.new('L', (S * LONG, S), 0)
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts):
        q = np.asarray(pts) * S
        for k in (-LONG, 0, LONG):      # (what goes over one end comes in at the other)
            self.d.polygon([(x + k * S, y) for x, y in q], fill=255)

    def disc(self, c, r, fill=255):
        for k in (-LONG, 0, LONG):
            x, y = (c[0] + k) * S, c[1] * S
            self.d.ellipse([x - r * S, y - r * S, x + r * S, y + r * S], fill=fill)

    def stroke(self, pts, w0, w1):
        pts = np.asarray(pts)
        t = np.gradient(pts, axis=0)
        t /= np.linalg.norm(t, axis=1)[:, None]
        n = np.stack([-t[:, 1], t[:, 0]], 1)
        w = np.linspace(w0, w1, len(pts))[:, None] / 2
        self.poly(np.concatenate([pts + n * w, (pts - n * w)[::-1]]))
        self.disc(pts[0], w0 / 2)
        self.disc(pts[-1], w1 / 2)

    def leaf(self, at, way, long_, side):
        c, s = math.cos(way), math.sin(way)
        q = LEAF * [1, side] * long_
        self.poly(np.stack([at[0] + q[:, 0] * c - q[:, 1] * s, at[1] + q[:, 0] * s + q[:, 1] * c], 1))


def on(j, th, f=1.0):
    """a point of the round j at the angle th (0: its right end, growing the way the stem turns there), f of its radius, and which way one goes there"""
    up = -1 if j % 2 == 0 else 1      # (even rounds go over the top)
    c = ((j + 0.5) * P, 0.5)
    x, y = c[0] + AX * f * math.cos(th), c[1] - up * AY * f * math.sin(th)
    return (x, y), math.atan2(-up * AY * math.cos(th), -AX * math.sin(th))


def draw():
    vine, bloom = Band(), Band()
    for j in range(CELLS):
        hand = 1 if j % 2 == 0 else -1
        vine.stroke([on(j, th)[0] for th in np.linspace(-math.pi, 0, 60)], 0.026, 0.026)
        end = 2 * math.pi * 1.16
        far = lambda th: 1.0 - 0.76 * (max(th, 0.0) / end) ** 0.86
        vine.stroke([on(j, th, far(th))[0] for th in np.linspace(0, end, 120)], 0.024, 0.012)
        for th, long_, out in ((-2.55, 0.150, 1), (-1.90, 0.120, -1), (-1.20, 0.150, 1), (-0.55, 0.115, -1)):
            p, way = on(j, th)
            vine.leaf(p, way, long_, -hand * out)
        for th, long_, out in ((0.55, 0.155, 1), (1.15, 0.125, -1), (1.80, 0.165, 1), (2.55, 0.130, -1), (3.15, 0.150, 1), (4.00, 0.115, -1), (4.75, 0.120, 1), (5.6, 0.085, -1), (6.4, 0.080, 1)):
            p, way = on(j, th, far(th))
            vine.leaf(p, way, long_, -hand * out)
        p, _ = on(j, end, far(end) * 0.30)
        for i in range(6):
            a = math.tau * (i + 0.5 * (j % 2)) / 6
            bloom.disc((p[0] + math.cos(a) * 0.044, p[1] + math.sin(a) * 0.044), 0.0275)
        bloom.disc(p, 0.020, 0)
        bloom.disc(p, 0.013)
        for th, off in ((0.86, 0.105), (3.62, 0.090)):      # (two buds on hairs of their own)
            a, way = on(j, th, far(th))
            q = (a[0] + math.cos(way + hand * 0.95) * off, a[1] + math.sin(way + hand * 0.95) * off)
            vine.stroke(bez(a, (a[0] + math.cos(way) * off * 0.5, a[1] + math.sin(way) * off * 0.5), q, q), 0.010, 0.007)
            bloom.disc(q, 0.021)
    r = vine.im.resize((H * LONG, H), Image.LANCZOS)
    g = bloom.im.resize((H * LONG, H), Image.LANCZOS)
    r = Image.fromarray(np.where(np.asarray(g) > 24, 0, np.asarray(r)).astype(np.uint8))
    im = Image.merge('RGB', (r, g, Image.new('L', r.size, 0)))
    p = os.path.join(OUT, 'tr_vine.webp')
    im.save(p, lossless=True)
    a = np.asarray(im, float) / 255
    print('tr_vine', im.size, os.path.getsize(p) // 1024, 'KB; the vine covers %.2f, the flowers %.3f' % (a[..., 0].mean(), a[..., 1].mean()))


if __name__ == '__main__':
    draw()
