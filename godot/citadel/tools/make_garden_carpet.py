#!/usr/bin/env python3
"""THE CARPET OF THE TILE HALL, AND THE STREAM THAT RUNS THROUGH IT (2026-12-28; godot/citadel/cd_tile_hall.gd lays both, shaders/cd_knots.gdshader is the wool).
It is a garden carpet: a garden seen from above, whose trees and beasts lie on their sides along the water. Here the water is real, and the carpet was knotted to its banks. The line it
takes is the one that a river takes in a plain (its direction swings to and fro like a pendulum along its length, L. B. Leopold's curve): two and a half bends each way, wall to wall, so that
there are two lands and no more, one on madder and one on indigo, and each lies in the other's arms.
The trees and the beasts are those of the painted passage (tr_mural.webp, make_mural.py), knotted: a point of the picture is a knot of 5 mm, and there are 44 wools.

    cd godot/citadel/tools && python3 make_garden_carpet.py [people]          writes ../data/art/rg_garden.png (3000 x 2760; ~4 min) and ../data/garden.json (the stream; who sits where: `people` writes only that)
Needs numpy, scipy and PIL."""
import json, math, os, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
from scipy.spatial import cKDTree
import make_borders as bo

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, '..', 'data')
X0, X1, Z0, Z1 = -16.8, -1.8, -8.8, 5.0            # the room, in the waiting wing's axes
KNOT = .005
NX, NZ = round((X1 - X0) / KNOT), round((Z1 - Z0) / KNOT)
FROM, TO = -2.90, -16.8                            # it comes out from under the basin and goes out under the threshold
MID = -2.0
KERB = .080                                        # white marble, each side
EDGE = .44                                         # the border along the walls
BANK = .185                                        # ... and along the water
MADDER, INDIGO = (92, 28, 27), (22, 32, 60)
IVORY, GOLD, DARK, ROSE, GREEN, SKY = (206, 190, 156), (178, 128, 52), (24, 18, 22), (150, 70, 66), (52, 82, 62), (70, 108, 136)


def stream():
    n = 6000
    s = np.linspace(0, 1, n)
    e = np.clip(np.minimum(s, 1 - s) / .055, 0, 1)
    th = 1.82 * np.sin(math.tau * 2.5 * s) * e * e * (3 - 2 * e)
    x = np.concatenate([[0], np.cumsum((np.cos(th[1:]) + np.cos(th[:-1])) * .5)]) / n
    z = np.concatenate([[0], np.cumsum((np.sin(th[1:]) + np.sin(th[:-1])) * .5)]) / n
    z = z - z[-1] * (s * s * (3 - 2 * s))
    W = (FROM - TO) / x[-1]
    p = np.stack([FROM - x * W, MID - z * W], 1)
    a = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
    m = int(a[-1] / .02) + 1
    t = np.linspace(0, a[-1], m)
    P = np.stack([np.interp(t, a, p[:, k]) for k in (0, 1)], 1)
    T = np.gradient(P, axis=0)
    T /= np.linalg.norm(T, axis=1)[:, None]
    K = np.abs(np.gradient(np.unwrap(np.arctan2(T[:, 1], T[:, 0])))) / .02
    half = .165 + .060 * np.clip(nd.gaussian_filter1d(K, 25) / .9, 0, 1)          # (it is wider in its bends, as they are)
    return P, T, half, t


def shift(rng, n, step, lo, hi):
    """a dyer's pots: every so many rows the same red is another red"""
    out, v = np.zeros(n), 0.0
    j = 0
    while j < n:
        m = rng.randint(step // 3, step * 2)
        v = rng.uniform(lo, hi)
        out[j:j + m] = v
        j += m
    return nd.gaussian_filter1d(out, 1.2)


class Garden:
    def __init__(g):
        g.rng = random.Random(1719)
        g.P, g.T, g.half, g.t = stream()
        print('stream %.1f m, z %.2f..%.2f' % (g.t[-1], g.P[:, 1].min(), g.P[:, 1].max()))
        x = X0 + (np.arange(NX) + .5) * KNOT
        z = Z0 + (np.arange(NZ) + .5) * KNOT
        q = np.stack(np.meshgrid(x, z), -1).reshape(-1, 2)
        d, i = cKDTree(g.P).query(q, workers=2)
        side = (g.T[i, 0] * (q[:, 1] - g.P[i, 1]) - g.T[i, 1] * (q[:, 0] - g.P[i, 0])) > 0
        g.e = (d - g.half[i] - KERB).reshape(NZ, NX).astype(np.float32)         # how far from the kerb
        g.s = g.t[i].reshape(NZ, NX).astype(np.float32)                         # how far down the stream
        g.red = side.reshape(NZ, NX)
        g.w = np.minimum(np.minimum(x - X0, X1 - x)[None, :], np.minimum(z - Z0, Z1 - z)[:, None]).astype(np.float32)      # ... and from the walls
        g.im = np.zeros((NZ, NX, 3), np.float32)
        g.busy = np.zeros((round(NZ / 4), round(NX / 4)), bool)                 # (a raster of 2 cm: what is taken)
        e4, w4 = g.e[2::4, 2::4], g.w[2::4, 2::4]
        g.busy |= (e4 < BANK + .010) | (w4 < EDGE + .02)

    # ------------------------------------------------ the two grounds
    def ground(g):
        ab = shift(g.rng, NZ, 46, -.10, .12)[:, None]
        big = shift(g.rng, NZ, 260, -.08, .08)[:, None]
        for on, c in ((g.red, MADDER), (~g.red, INDIGO)):
            f = (1 + ab + big)[..., None] * np.array(c, np.float32)
            g.im = np.where(on[..., None], f, g.im)

    # ------------------------------------------------ along the water, each land with the colour of the other
    def banks(g):
        e, s = g.e, g.s
        on = e < BANK
        c = np.where(g.red[..., None], np.array(INDIGO, np.float32) * 1.25, np.array(MADDER, np.float32) * 1.25)
        g.im = np.where(on[..., None], c, g.im)

        def line(a, b, col):
            m = (e >= a) & (e < b)
            g.im[m] = col
        line(-9, .010, DARK)
        line(.010, .030, IVORY)
        tooth = (np.floor(s / .020) % 2 == 0) & (e >= .015) & (e < .025)
        g.im[tooth] = (132, 40, 34)
        line(.030, .035, DARK)
        line(BANK - .035, BANK - .030, DARK)
        line(BANK - .030, BANK - .010, GOLD)
        line(BANK - .010, BANK, DARK)
        # florets, one a span: a rosette and a pair of leaves by turns
        u = (s / .155) % 1.0 - .5
        n = np.floor(s / .155).astype(int)
        v = (e - (.035 + BANK - .035) / 2) / .155
        r = np.hypot(u, v)
        a = np.arctan2(v, u)
        ros = r < .215 * (1 + .16 * np.cos(8 * a))
        odd = n % 2 == 0
        k = n % 6
        pet = np.where((k == 0)[..., None], np.array(IVORY), np.where((k == 2)[..., None], np.array(GOLD), np.array(ROSE)))
        band = (e >= .035) & (e < BANK - .035)
        g.im = np.where((band & odd & ros)[..., None], pet, g.im)
        g.im[band & odd & (r < .075)] = (120, 34, 30)
        for q in (-1, 1):
            c, sn = math.cos(.62), math.sin(.62)
            for w in (-1, 1):
                uu, vv = u - .17 * q, v - .13 * q * w * 0 - .02 * w
                p = (uu * c + vv * sn * q * w) / .200
                l = (-uu * sn * q * w + vv * c) / .070
                leaf = (np.hypot(p, l) < 1) & ~odd
                g.im[band & leaf] = (88, 128, 98) if w > 0 else (66, 100, 84)
        g.im[band & ~odd & (np.hypot(u, v) < .065)] = IVORY

    # ------------------------------------------------ along the walls: a vine on ivory between two guards
    def border(g):
        bo.KIND['wool'] = (IVORY, (62, 40, 34), ((58, 92, 80), (126, 40, 36), (46, 66, 104)), ((146, 44, 38), GOLD), (IVORY, IVORY, IVORY))
        st = bo.strip('wool')
        v = np.asarray(st.convert('RGB').resize((512, 128), Image.LANCZOS), np.float32)
        z = np.arange(NZ)[:, None] * KNOT
        x = np.arange(NX)[None, :] * KNOT
        dl, dr, dt, db = x, (X1 - X0) - x, z, (Z1 - Z0) - z
        near = np.stack(np.broadcast_arrays(dl, dr, dt, db)).argmin(0)
        run = np.where(near < 2, z, x)
        lens = np.where(near < 2, Z1 - Z0, X1 - X0)
        n = np.maximum(1, np.round((lens - 2 * EDGE) / 1.28))
        w = g.w
        a0, a1 = .070, EDGE - .060
        inn = (w >= a0) & (w < a1)
        uu = (((run - EDGE) / ((lens - 2 * EDGE) / n)) % 1.0 * 512).astype(int) % 512
        vv = np.clip((w - a0) / (a1 - a0) * 128, 0, 127).astype(int)
        g.im = np.where((w < EDGE)[..., None], np.array(IVORY, np.float32), g.im)
        g.im = np.where(inn[..., None], v[vv, uu], g.im)
        for p, q, c in ((0, .012, DARK), (.012, .030, (120, 36, 32)), (.030, .035, DARK), (.035, .060, GOLD), (.060, .068, DARK), (EDGE - .058, EDGE - .050, DARK), (EDGE - .050, EDGE - .024, (120, 36, 32)), (EDGE - .024, EDGE - .018, DARK), (EDGE - .018, EDGE - .005, GOLD), (EDGE - .005, EDGE, DARK)):
            g.im[(w >= p) & (w < q)] = c
        st = (np.floor((run + w) / .030) % 2 == 0) & (((w >= .035) & (w < .060)) | ((w >= EDGE - .050) & (w < EDGE - .024)))
        g.im[st] = IVORY

    # ------------------------------------------------ what grows and what goes about
    def load(g):
        g.sheet = Image.open(os.path.join(DATA, 'art', 'tr_mural.webp')).convert('RGBA')
        g.fig = json.load(open(os.path.join(DATA, 'art', 'tr_mural.json')))

    def figure(g, name):
        f = g.fig[name]
        W, H = g.sheet.size
        u, v, w, h = f['uv']
        im = g.sheet.crop((round(u * W), round(v * H), round((u + w) * W), round((v + h) * H)))
        return im, f

    def put(g, name, foot, up, high, flip=False, pad=1, force=False, tone=1.0):
        """a figure `high` metres high, its foot's middle at `foot` (metres), its head towards `up`. Says whether there was room"""
        im, f = g.figure(name)
        mm = high / f['h'] * f['w'] / im.width            # metres a point of the picture, as it is to be
        k = mm / (KNOT / 2)
        im = im.resize((max(2, round(im.width * k)), max(2, round(im.height * k))), Image.LANCZOS)
        fx = f['x'] / f['w'] * im.width
        fy = im.height - f['y'] / f['h'] * im.height
        if flip:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
            fx = im.width - fx
        a = math.atan2(up[1], up[0]) + math.pi / 2        # (how far it is turned from upright: the picture's up is -z)
        R = math.ceil(math.hypot(im.width, im.height)) + 4
        R += R % 2
        cv_ = Image.new('RGBA', (2 * R, 2 * R), (0, 0, 0, 0))
        cv_.paste(im, (round(R - fx), round(R - fy)))
        cv_ = cv_.rotate(-math.degrees(a), Image.BICUBIC)
        cx, cy = (foot[0] - X0) / KNOT, (foot[1] - Z0) / KNOT
        ix, iy = int(cx), int(cy)
        px = np.asarray(cv_.reduce(2), np.float32)        # one point a knot
        al = px[..., 3] / 255
        r = R // 2
        ys, xs = np.nonzero(al > .4)
        if not len(ys):
            return False
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        al, px = al[y0:y1, x0:x1], px[y0:y1, x0:x1, :3]
        oy, ox = iy - r + y0, ix - r + x0
        if oy < 0 or ox < 0 or oy + al.shape[0] > NZ or ox + al.shape[1] > NX:
            return False
        m = al > .5
        mask = np.zeros((al.shape[0] // 4 + 2, al.shape[1] // 4 + 2), bool)
        yy, xx = np.nonzero(m)
        by, bx = oy // 4, ox // 4
        my, mx = (yy + oy) // 4 - by, (xx + ox) // 4 - bx
        mask[np.minimum(my, mask.shape[0] - 1), np.minimum(mx, mask.shape[1] - 1)] = True
        foot_ = np.hypot(((np.arange(mask.shape[0])[:, None] + by) * 4 - cy) * KNOT, ((np.arange(mask.shape[1])[None, :] + bx) * 4 - cx) * KNOT) < .05
        area = g.busy[by:by + mask.shape[0], bx:bx + mask.shape[1]]
        mask = mask[:area.shape[0], :area.shape[1]]
        foot_ = foot_[:area.shape[0], :area.shape[1]]
        wide = nd.binary_dilation(mask, iterations=pad)
        hit = (area & wide & ~foot_).sum()
        if not force and hit > .004 * wide.sum():
            return False
        area |= nd.binary_closing(np.pad(mask, 6), iterations=5)[6:-6, 6:-6] | mask
        g.im[oy:oy + al.shape[0], ox:ox + al.shape[1]][m] = np.clip(px[m] * tone, 0, 255)
        # a line of dark wool round it, as a drawing on a carpet has
        rim = nd.binary_dilation(np.pad(m, 1)) & ~np.pad(m, 1)
        ry, rx = np.nonzero(rim)
        ry, rx = ry + oy - 1, rx + ox - 1
        ok = (ry >= 0) & (rx >= 0) & (ry < NZ) & (rx < NX)
        g.im[ry[ok], rx[ok]] *= .42
        return True

    def grow(g):
        n = len(g.P)
        on_red = ['cypress', 'almond2', 'willow', 'cedar', 'azure', 'plane', 'wound', 'cypress2', 'incense', 'cedar2', 'cedarb']
        on_blue = ['almond', 'maple', 'incense', 'peach', 'plane', 'willow', 'almond2', 'apple', 'wound', 'cypress']
        placed = []
        for lo, hi, tries, pad in ((1.25, 1.50, 500, 2), (.92, 1.18, 900, 2), (.66, .86, 900, 1)):
            for _ in range(tries):
                i = g.rng.randrange(12, n - 12)
                red = g.rng.random() < .5
                nrm = np.array([-g.T[i, 1], g.T[i, 0]]) * (1 if red else -1)
                kinds = on_red if red else on_blue
                name = g.rng.choice(kinds)
                foot = g.P[i] + nrm * (g.half[i] + KERB + BANK + .012)
                if any(q[0] == name and np.hypot(*(q[1] - foot)) < 3.2 for q in placed):
                    continue
                h = g.rng.uniform(lo, hi) * {'maple': .92, 'apple': .62, 'peach': .8, 'incense': .85, 'almond2': .9, 'azure': .9}.get(name, 1.0)
                if g.put(name, foot, nrm, h, g.rng.random() < .5, pad):
                    placed.append((name, foot))
        print('trees', len(placed), {k: sum(q[0] == k for q in placed) for k in sorted({q[0] for q in placed})})
        small = []
        for lo, hi, tries, names in ((.26, .36, 1500, ['peony', 'gentian', 'narcissus', 'fern', 'reeds', 'peony', 'narcissus']),):
            for _ in range(tries):
                i = g.rng.randrange(12, n - 12)
                red = g.rng.random() < .5
                nrm = np.array([-g.T[i, 1], g.T[i, 0]]) * (1 if red else -1)
                name = g.rng.choice(names)
                foot = g.P[i] + nrm * (g.half[i] + KERB + BANK + .012)
                if g.put(name, foot, nrm, g.rng.uniform(lo, hi) * (.8 if name == 'fern' else 1), g.rng.random() < .5, 1):
                    small.append(name)
        print('flowers', len(small))

    def fields(g):
        """away from the water: on the red land a blue tent, on the blue one a red kiosk; and trees, in ones and twos, turned from the water as the others are"""
        got = []

        def room(name, h, red, pad, tries=300, least=0.0, tone=1.0):
            f = g.fig[name]
            free = nd.distance_transform_edt(~g.busy) * .02
            need = max(least, .36 * max(h, h * f['w'] / f['h']))
            ys, xs = np.nonzero(free > need)
            for _ in range(tries if len(ys) else 0):
                j = g.rng.randrange(len(ys))
                x, z = X0 + (xs[j] + .5) * .02, Z0 + (ys[j] + .5) * .02
                if red is not None and bool(g.red[min(NZ - 1, ys[j] * 4 + 2), min(NX - 1, xs[j] * 4 + 2)]) != red:
                    continue
                up = g.up_at(x, z)
                if g.put(name, np.array([x, z]) - up * h * .5, up, h, g.rng.random() < .5, pad, tone=tone):
                    got.append(name)
                    return True
            return False
        a = room('tent', 1.02, True, 3), room('kiosk', 1.30, False, 3), room('great', 1.25, True, 2), room('caravan', .40, False, 2, tone=1.25)
        print('fields', a)
        for h0, h1, n in ((1.15, 1.45, 14), (.80, 1.05, 26)):
            for _ in range(n):
                red = g.rng.random() < .5
                room(g.rng.choice(['cypress', 'cedar', 'azure', 'almond2', 'plane', 'cypress2', 'cedarb', 'wound', 'willow'] if red else ['almond', 'maple', 'peach', 'plane', 'incense', 'apple', 'cypress', 'wound', 'almond2']), g.rng.uniform(h0, h1), red, 2, 30)
        print('trees in the fields', len(got) - 4)

    def up_at(g, x, z):
        i = int(np.argmin(((g.P - (x, z)) ** 2).sum(1)))
        d = np.array([x, z]) - g.P[i]
        return d / np.linalg.norm(d)

    def beasts(g):
        wide = {'grazing': .62, 'grazing2': .62, 'goats': .40, 'stag': .52, 'duck': .26, 'dog': .30, 'yak': .66, 'gliding': .80, 'dragonfly': .30, 'dragonfly2': .30}
        got = []
        order = ['yak', 'grazing', 'gliding', 'grazing2', 'goats', 'stag', 'yak'] + ['goats', 'grazing2', 'duck', 'stag', 'grazing', 'dog', 'goats', 'duck', 'dragonfly', 'goats', 'dragonfly2', 'duck'] * 6
        for name in order:
            f = g.fig[name]
            h = wide[name] * f['h'] / f['w']
            free = nd.distance_transform_edt(~g.busy) * .02
            need = max(h, wide[name]) * .42
            ys, xs = np.nonzero(free > need)
            if not len(ys):
                continue
            for _ in range(24):
                j = g.rng.randrange(len(ys))
                x, z = X0 + (xs[j] + .5) * .02, Z0 + (ys[j] + .5) * .02
                up = g.up_at(x, z)
                foot = np.array([x, z]) - up * h * .5
                if any(q[0] == name and np.hypot(*(q[1] - foot)) < 2.6 for q in got):
                    continue
                if g.put(name, foot, up, h, g.rng.random() < .5, 1, tone=1.30 if name == 'stag' else 1.35 if name == 'yak' else 1.0):
                    got.append((name, foot))
                    break
        print('beasts', len(got), {k: sum(q[0] == k for q in got) for k in sorted({q[0] for q in got})})
        more = 0
        for _ in range(420):      # and flowers away from the water, some of a kind together
            y, x = g.rng.randrange(g.busy.shape[0]), g.rng.randrange(g.busy.shape[1])
            if g.busy[y, x]:
                continue
            c = np.array([X0 + (x + .5) * .02, Z0 + (y + .5) * .02])
            kind = g.rng.choice(['peony', 'gentian', 'narcissus', 'fern', 'narcissus', 'peony'])
            for n in range(g.rng.choice([1, 2, 3, 3, 4])):
                p = c + np.array([g.rng.uniform(-.22, .22), g.rng.uniform(-.22, .22)]) * (n > 0)
                up = g.up_at(*p)
                turn = g.rng.uniform(-.35, .35)
                up = np.array([up[0] * math.cos(turn) - up[1] * math.sin(turn), up[0] * math.sin(turn) + up[1] * math.cos(turn)])
                if g.put(kind, p, up, g.rng.uniform(.13, .30) * (1.0 if n == 0 else .75), g.rng.random() < .5, 1):
                    more += 1
        print('flowers away from it', more)

    def strew(g):
        """what is left over is strewn with small things, or one would see that it is left over"""
        n = 0
        near = g.busy.copy()
        spots = [(y, x) for y in range(2, near.shape[0] - 2, 1) for x in range(2, near.shape[1] - 2, 1) if not near[y, x]]
        g.rng.shuffle(spots)
        taken = np.zeros_like(near)
        for y, x in spots:
            if taken[y, x] or near[max(0, y - 1):y + 2, max(0, x - 1):x + 2].any():
                continue
            taken[max(0, y - 5):y + 6, max(0, x - 5):x + 6] = True
            cx, cy = x * 4 + 2 + g.rng.randrange(-3, 4), y * 4 + 2 + g.rng.randrange(-3, 4)
            red = g.red[min(NZ - 1, cy), min(NX - 1, cx)]
            tone = g.rng.choice([ROSE, GOLD, IVORY, SKY] if red else [ROSE, GOLD, IVORY, (108, 132, 88)])
            kind = g.rng.randrange(3)
            if kind == 1:
                tone = (96, 134, 100)
            a = g.rng.random() * math.tau
            yy, xx = np.mgrid[-7:8, -7:8]
            r, t = np.hypot(xx, yy), np.arctan2(yy, xx)
            if kind == 0:
                m = r < 3.6 * (1 + .30 * np.cos(5 * t + a))
                heart = r < 1.2
            elif kind == 1:
                m = (np.hypot((xx * math.cos(a) + yy * math.sin(a)) / 4.6, (-xx * math.sin(a) + yy * math.cos(a)) / 1.7) < 1) | (np.hypot((xx * math.cos(a + 1.0) + yy * math.sin(a + 1.0) - 2.6) / 3.4, (-xx * math.sin(a + 1.0) + yy * math.cos(a + 1.0)) / 1.4) < 1)
                heart = np.zeros_like(m)
            else:
                m = (np.hypot(xx - 2.6 * math.cos(a), yy - 2.6 * math.sin(a)) < 1.7) | (np.hypot(xx - 2.6 * math.cos(a + 2.1), yy - 2.6 * math.sin(a + 2.1)) < 1.7) | (np.hypot(xx - 2.6 * math.cos(a + 4.2), yy - 2.6 * math.sin(a + 4.2)) < 1.7)
                heart = np.zeros_like(m)
            Y, X = np.clip(yy + cy, 0, NZ - 1), np.clip(xx + cx, 0, NX - 1)
            ok = ~near[np.minimum(Y // 4, near.shape[0] - 1), np.minimum(X // 4, near.shape[1] - 1)]
            g.im[Y[m & ok], X[m & ok]] = np.array(tone) * (.62 if kind else .80)
            g.im[Y[heart & ok], X[heart & ok]] = (112, 34, 30) if tone != ROSE else IVORY
            n += 1
        print('strewn', n)

    # ------------------------------------------------ forty-four wools
    def knot(g):
        im = Image.fromarray(np.clip(g.im, 0, 255).astype(np.uint8))
        q = im.quantize(44, Image.Quantize.MEDIANCUT, kmeans=4, dither=Image.Dither.NONE)
        p = np.array(q.getpalette()[:44 * 3], np.float32).reshape(-1, 3)
        l = p @ np.array([.30, .59, .11], np.float32)
        p = l[:, None] + (p - l[:, None]) * .96                    # (plants dye no pure colour)
        q.putpalette(np.clip(p, 0, 255).astype(np.uint8).reshape(-1).tolist())
        f = os.path.join(DATA, 'art', 'rg_garden.png')
        q.save(f, optimize=True)
        print('rg_garden.png', os.path.getsize(f) // 1024, 'KB')

    # ------------------------------------------------ who sits where
    def people(g):
        n = len(g.P)

        def room(i, s):      # how far one can go from the bank before a wall or the next bend
            nrm = np.array([-g.T[i, 1], g.T[i, 0]]) * s
            for k in range(1, 200):
                p = g.P[i] + nrm * (g.half[i] + KERB + k * .02)
                if not (X0 + .30 < p[0] < X1 - .30 and Z0 + .30 < p[1] < Z1 - .30):
                    return k * .02
                j = int(np.argmin(((g.P - p) ** 2).sum(1)))
                if abs(j - i) * .02 > k * .02 + .8 and np.hypot(*(g.P[j] - p)) < g.half[j] + KERB + .08:
                    return k * .02
            return 4.0
        doors = [(-9.3, -8.8), (-10.7, 5.0), (-1.8, 3.5), (-16.8, -2.0)]

        def off(p):      # how far from the ways between the doors (cd_tile_hall.gd WAYS)
            d = 9.0
            for ax, az, bx, bz in ((-9.3, -8.8, -10.6, 5.0), (-16.8, -2.7, -10.0, -2.6), (-1.9, 3.5, -10.2, 2.6)):
                b = np.array([bx - ax, bz - az])
                q = p - (ax, az)
                d = min(d, float(np.hypot(*(q - b * np.clip(q @ b / (b @ b), 0, 1)))))
            return d
        cand = []
        for i in range(60, n - 60, 10):
            p = g.P[i]
            if min(np.hypot(p[0] - d[0], p[1] - d[1]) for d in doors) < 2.0 or p[0] > -4.6:
                continue
            a, b = room(i, 1), room(i, -1)
            cand.append((min(a, 2.2) + .5 * min(b, 1.3), i, a, b))
        cand.sort(reverse=True)
        out, seats = [], []
        for q, i, a, b in cand:
            if len(out) == 5:
                break
            if a < 1.62 or b < .95 or any(abs(i - o['i']) * .02 < 2.4 for o in out):
                continue
            nrm = np.array([-g.T[i, 1], g.T[i, 0]])
            c = g.P[i] + nrm * (g.half[i] + KERB + .62)
            if off(c) < 1.0 or any(np.hypot(*(c - o['at'])) < 2.5 for o in out):
                continue
            out.append({'i': i, 'at': [round(float(c[0]), 3), round(float(c[1]), 3)], 'out': [round(float(nrm[0]), 4), round(float(nrm[1]), 4)]})
            t = g.T[i]
            for d in (0.0,):
                s = g.P[i] + nrm * (g.half[i] + KERB + 1.30) + t * d
                seats.append(['sells', s, -nrm])
            for d in (-.42, .46):
                j = min(n - 1, max(0, i + round(d / .02)))
                m = -np.array([-g.T[j, 1], g.T[j, 0]])
                s = g.P[j] + m * (g.half[j] + KERB + .46)
                seats.append(['buys', s, -m])
        print('counters', len(out), [(o['at'], round(cand[0][0], 2)) for o in out])
        return out, seats

    def write(g):
        c, s = g.people()
        k = 3
        J = {'line': [[round(float(p[0]), 4), round(float(p[1]), 4), round(float(h), 4)] for p, h in zip(g.P[::k], g.half[::k])], 'kerb': KERB, 'step': .02 * k,
             'counters': [{'at': o['at'], 'out': o['out']} for o in c],
             'seats': [[w, round(float(p[0]), 3), round(float(p[1]), 3), round(float(f[0]), 3), round(float(f[1]), 3)] for w, p, f in s]}
        e = g.P[-1]
        J['line'].append([round(float(e[0]), 4), round(float(e[1]), 4), round(float(g.half[-1]), 4)])
        json.dump(J, open(os.path.join(DATA, 'garden.json'), 'w', encoding='utf-8', newline='\n'), separators=(',', ':'))




def main():
    g = Garden()
    if sys.argv[1:] == ['people']:      # (only who sits where)
        return g.write()
    g.ground()
    g.load()
    g.grow()
    g.fields()
    g.beasts()
    g.strew()
    g.banks()
    g.border()
    g.knot()
    g.write()


if __name__ == '__main__':
    main()
