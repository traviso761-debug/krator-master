"""People and beasts of the painted river (make_mural.py). Nobody's face is shown: they look at the water, as one does. The beasts are the ones that live in Krator (kits/fauna): each is
set up as it stands or walks, looked at from the side, and what one sees is laid down in three washes and gone round with ink."""
import base64, io, json, math, os
import numpy as np
from PIL import Image
from mural_pen import Fig, mix, smooth, INK, GOLD, SILVER

PI = math.pi
UP = PI / 2
FAUNA = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'kits', 'fauna', 'models')
# ------------------------------------------------------------------ people, from behind; h: how tall
def damsel(f, over):
    """the one with the dulcimer. She sits with her back to us, under a parasol; the instrument lies before her and is broader than she is. over: what is drawn after her"""
    RD = (138, 44, 48)
    if not over:
        o = [(math.cos(2 * PI * i / 40) * .245, .032 + math.sin(2 * PI * i / 40) * .036) for i in range(40)]
        f.shape(o, (112, 36, 40), None, .003)
        f.ring([(p[0] * .90, .032 + (p[1] - .032) * .84) for p in o], .0035, GOLD)
        f.ring([(p[0] * .74, .032 + (p[1] - .032) * .66) for p in o], .0025, (206, 184, 144))
        # the dulcimer, a flat box, narrow at the back; its strings
        q = [(-.190, .070), (.190, .070), (.136, .124), (-.136, .124)]
        f.wash(q, (92, 54, 38), (158, 104, 62), UP, w=.003)
        for i in range(12):
            t = i / 11
            f.line([(-.184 + .050 * t, .074 + .046 * t), (.184 - .050 * t, .074 + .046 * t)], .0010, .0010, GOLD)
        for x in (-.12, .12):
            f.disc(x, .100, .011, (56, 30, 26), .006)
        # the parasol's stick, stuck in the ground before her
        f.line([(.050, .05), (.036, .50)], .0050, .0042, (84, 54, 42))
        return
    P = smooth([(-.235, .455), (-.145, .496), (.036, .552), (.215, .496), (.308, .455), (.215, .448), (.125, .460), (.036, .450), (-.055, .460), (-.145, .448)], 7)
    f.wash(P, mix(RD, INK, .30), mix(RD, (214, 150, 118), .22), UP, w=.0034)
    for t in (-.235, -.10, .036, .172, .308):
        f.line(smooth([(.036, .551), ((t + .036) * .5, .508), (t, .455)], 6), .0011, .0022, mix(RD, INK, .5))
    for i in range(34):
        t = i / 33
        f.disc(-.230 + t * .533, .4585 + .005 * math.sin(i * 1.7), .0024 + .0010 * f.r.random(), GOLD)
    f.disc(.036, .560, .006, GOLD)


def board(f):
    """the game the two are at: a low box, its squares, and what stands on them"""
    f.wash([(-.058, .006), (.058, .006), (.064, .046), (-.064, .046)], (62, 40, 34), (104, 66, 46), UP, w=.003)
    f.wash([(-.064, .046), (.064, .046), (.052, .066), (-.052, .066)], (150, 112, 74), (182, 146, 98), 0, w=.0026)
    for i in range(1, 6):
        t = i / 6
        f.line([(-.064 + .128 * t, .046), (-.052 + .104 * t, .066)], .0009, .0009, (84, 54, 42))
    for x, c in ((-.036, (40, 32, 36)), (-.012, (206, 190, 154)), (.018, (40, 32, 36)), (.038, (206, 190, 154)), (.004, (128, 46, 44))):
        f.disc(x, .060, .0046, c, .0075)


def rod(f, over):
    """whoever fishes: beside them the basket, in their hands the rod"""
    if not over:
        f.shape(smooth([(-.215, 0), (-.222, .050), (-.180, .068), (-.138, .050), (-.143, 0)], 5), (138, 104, 68), None, .0028)
        for i in range(4):
            f.line(smooth([(-.219, .010 + i * .013), (-.180, .004 + i * .013), (-.140, .010 + i * .013)], 5), .0014, .0014, (88, 62, 44))
        return
    f.line(smooth([(.074, .070), (.17, .185), (.30, .276), (.372, .286)], 8), .0046, .0013, (78, 56, 42))
    f.line(smooth([(.372, .286), (.378, .15), (.372, .0)], 5), .0009, .0009, (196, 196, 188))


def boat(f, lamp, dark, over):
    """a small one, high at both ends; one stands in it with a pole. over: what is drawn after that one"""
    H = (104, 54, 42) if not dark else (30, 24, 34)
    T = (182, 136, 72) if not dark else SILVER
    pole = (96, 70, 50) if not dark else (60, 52, 62)
    if not over:
        f.push(0, .022)
        f.poly(smooth([(-.290, .150), (-.250, .100), (-.16, .066), (0, .056), (.165, .066), (.262, .108), (.306, .170), (.262, .080), (0, .012), (-.262, .072)], 6), mix(H, INK, .62))      # (its inside, on the far side)
        f.pop()
        return
    f.push(0, .022)
    f.line([(-.100, .372), (-.046, .200), (.030, -.022)], .0044, .0036, pole)
    o = smooth([(-.300, .165), (-.262, .072), (-.17, .012), (0, -.004), (.17, .012), (.262, .072), (.315, .185), (.268, .110), (.165, .062), (0, .052), (-.16, .062), (-.252, .100)], 7)
    f.wash(o, mix(H, INK, .35), mix(H, (204, 150, 112), .18), UP, w=.0040)
    f.line(smooth([(-.292, .150), (-.250, .086), (-.16, .044), (0, .034), (.165, .044), (.258, .090), (.306, .168)], 8), .0040, .0040, T)
    if lamp:
        f.line([(.306, .180), (.300, .215), (.270, .205)], .0026, .0018, (60, 46, 50))
        f.disc(.268, .186, .0150, INK)
        f.disc(.268, .186, .0125, GOLD)
        f.disc(.268, .186, .0060, (255, 240, 190))
    f.pop()
    for i in range(5):      # the water parts before it
        x = -.30 + i * .15
        f.line(smooth([(x - .05, .010), (x, .003), (x + .06, .011)], 5), .0008, .0008, SILVER, .0040)


# ------------------------------------------------------------------ beasts
class Beast:
    def __init__(b, name):
        d = json.load(open(os.path.join(FAUNA, name + '.json')))
        b.d = d
        b.nodes = d['nodes']
        t = d.get('tex')
        if isinstance(t, dict):
            t = t.get('map')
        im = None
        if isinstance(t, str):
            im = Image.open(io.BytesIO(base64.b64decode(t.split(',')[-1]))).convert('RGB')
        b.tex = np.asarray(im.resize((512, 512), Image.BOX)).astype(np.float32) if im is not None else np.full((8, 8, 3), 150.0, np.float32)

    @staticmethod
    def f32(s):
        return np.frombuffer(base64.b64decode(s), np.float32)

    @staticmethod
    def quat(q):
        x, y, z, w = q / (np.linalg.norm(q) + 1e-9)
        return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])

    def pose(b, anim, t):
        R = {n['name']: np.eye(3) for n in b.nodes}
        T = {n['name']: np.array(n['t'], float) for n in b.nodes}
        a = b.d['anims'].get(anim) if anim else None
        if a:
            for tr in a['tracks']:
                ts, v = b.f32(tr['t']), b.f32(tr['v'])
                w = 4 if tr['path'] == 'quaternion' else 3
                v = v.reshape(-1, w)
                q = np.array([np.interp(t * a['dur'], ts, v[:, i]) for i in range(w)])
                if w == 4:
                    R[tr['node']] = b.quat(q)
                elif tr['path'] == 'position':
                    T[tr['node']] = q
        W = [None] * len(b.nodes)

        def world(j):
            if W[j] is None:
                n = b.nodes[j]
                r, o = R[n['name']], T[n['name']]
                if n['parent'] >= 0:
                    pr, po = world(n['parent'])
                    W[j] = (pr @ r, po + pr @ o)
                else:
                    W[j] = (r, o)
            return W[j]
        for j in range(len(b.nodes)):
            world(j)
        P, U, N, I, G = [], [], [], [], []
        base = 0
        for j, n in enumerate(b.nodes):
            m = b.d['meshes'].get(n['name'])
            if m is None:
                continue
            u16 = lambda q: np.frombuffer(base64.b64decode(q), np.uint16).astype(np.float64) / 65535.0
            p = np.array(m['min']) + u16(m['pos']).reshape(-1, 3) * np.array(m['size'])
            ix = np.frombuffer(base64.b64decode(m['idx']), np.uint32 if m.get('wide') else np.uint16).astype(np.int64)
            uv = u16(m['uv']).reshape(-1, 2) if m.get('uv') else np.zeros((len(p), 2))
            P.append(p @ W[j][0].T + W[j][1])
            U.append(uv)
            I.append(ix.reshape(-1, 3) + base)
            G.append(np.full(len(I[-1]), j))
            base += len(p)
        return np.vstack(P), np.vstack(U), np.vstack(I), np.concatenate(G)

    def seen(b, anim, t, yaw, px, pitch=0.0):
        """from the side: how high, what colour, which way it faces, which part, on a raster `px` points long"""
        P, U, I, G = b.pose(anim, t)
        c, s = math.cos(yaw), math.sin(yaw)
        X = P[:, 0] * c + P[:, 2] * s
        Z = -P[:, 0] * s + P[:, 2] * c
        Y = P[:, 1]
        if pitch:
            Y, Z = Y * math.cos(pitch) - Z * math.sin(pitch), Y * math.sin(pitch) + Z * math.cos(pitch)
        L = X.max() - X.min()
        k = px / L
        w, h = px + 8, int((Y.max() - Y.min()) * k) + 9
        sx, sy = (X - X.min()) * k + 4, h - 4 - (Y - Y.min()) * k
        zb = np.full((h, w), -1e9)
        uvb = np.zeros((h, w, 2), np.float32)
        nb = np.zeros((h, w, 3), np.float32)
        gb = np.full((h, w), -1)
        A, B_, C = I[:, 0], I[:, 1], I[:, 2]
        V = np.stack([X, Y, Z], 1)
        n = np.cross(V[B_] - V[A], V[C] - V[A])
        n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12
        flip = n[:, 2] < 0
        n[flip] *= -1
        for i in range(len(I)):
            a, b_, c_ = I[i]
            x0, x1, x2, y0, y1, y2 = sx[a], sx[b_], sx[c_], sy[a], sy[b_], sy[c_]
            lx, hx = int(max(0, math.floor(min(x0, x1, x2)))), int(min(w - 1, math.ceil(max(x0, x1, x2))))
            ly, hy = int(max(0, math.floor(min(y0, y1, y2)))), int(min(h - 1, math.ceil(max(y0, y1, y2))))
            de = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
            if abs(de) < 1e-9:
                continue
            yy, xx = np.mgrid[ly:hy + 1, lx:hx + 1]
            u = ((y1 - y2) * (xx - x2) + (x2 - x1) * (yy - y2)) / de
            v = ((y2 - y0) * (xx - x2) + (x0 - x2) * (yy - y2)) / de
            q = 1 - u - v
            m = (u >= -.001) & (v >= -.001) & (q >= -.001)
            if not m.any():
                continue
            z = u * Z[a] + v * Z[b_] + q * Z[c_]
            sub = zb[ly:hy + 1, lx:hx + 1]
            m &= z > sub
            if not m.any():
                continue
            sub[m] = z[m]
            uvb[ly:hy + 1, lx:hx + 1][m] = (u[..., None] * U[a] + v[..., None] * U[b_] + q[..., None] * U[c_])[m]
            nb[ly:hy + 1, lx:hx + 1][m] = n[i]
            gb[ly:hy + 1, lx:hx + 1][m] = G[i]
        S = b.tex.shape[0]
        ui = np.clip((uvb[..., 0] % 1.0) * S, 0, S - 1).astype(int)
        vi = np.clip((uvb[..., 1] % 1.0) * S, 0, S - 1).astype(int)
        return zb / 1.0, b.tex[vi, ui], nb, gb, L, k


def blur(a, n):
    k = np.ones(2 * n + 1) / (2 * n + 1)
    for ax in (0, 1):
        a = np.apply_along_axis(lambda r: np.convolve(r, k, 'same'), ax, a)
    return a


def beast(name, anim, t, long_, mm, hue, light=None, yaw=PI / 2, own=0.16, ink=INK, wash=0.5, pitch=0.0, dark=0.0):
    """the beast as a picture `long_` metres long: in three washes of `hue`, with some of its own colour, and a line of ink where it ends and where one part of it goes before another.
    Gives the picture and how high it is"""
    px = int(long_ * 1000 / mm * 2)
    z, col, n, g, L, k = Beast(name).seen(anim, t, yaw, px, pitch)
    m = g >= 0
    lum = (col @ np.array([.30, .59, .11])) / 255.0
    mean = lum[m].mean()
    lum = blur(np.where(m, lum, mean), 2)
    tone = np.clip(.5 + (lum - mean) * 1.6 + (n[..., 1] * .24 + n[..., 0] * -.06), 0, 1)
    tone = blur(np.where(m, tone, .5), 1)
    st = np.floor(tone * 4.999) / 4.0
    tone = tone * .45 + st * .55
    hue = np.array(hue, float)
    lo = hue * .42 + np.array(INK) * .35 * .6
    hi = np.array(light if light is not None else mix(tuple(hue), (255, 240, 210), .45), float)
    c = np.where(tone[..., None] < .5, lo + (hue - lo) * (tone[..., None] * 2), hue + (hi - hue) * (tone[..., None] * 2 - 1))
    c = c * (1 - own) + np.minimum(col * (hue.mean() / max(30.0, col[m].mean())), 235.0) * own
    # the ink: at its edge, and where it steps back
    zz = np.where(m, z, z[m].min() - L)
    e = np.zeros_like(zz)
    for d in (1, 2):
        for dy, dx in ((d, 0), (0, d), (-d, 0), (0, -d)):
            e = np.maximum(e, zz - np.roll(zz, (dy, dx), (0, 1)))
    line = np.clip((np.where(m, e, 0) - L * .022) / (L * .02), 0, 1)
    out = np.zeros_like(line)
    r = max(1, int(round(3.2 / mm)))
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            if dy * dy + dx * dx <= r * r + 1:
                out = np.maximum(out, np.roll(m, (dy, dx), (0, 1)).astype(float))
    a = np.maximum(m.astype(float), out)
    c = c * (1 - line[..., None] * .85) + np.array(mix(tuple(hue), ink, .85)) * line[..., None] * .85
    c = np.where(m[..., None], c, np.array(mix(tuple(hue), ink, .85), float))
    if dark:
        c = c * (1 - dark) + np.array(INK, float) * dark
    im = Image.fromarray(np.dstack([np.clip(c, 0, 255), a * 255]).round().astype(np.uint8), 'RGBA')
    im = im.resize((im.width // 2, im.height // 2), Image.BOX)
    return im


def dragonfly(f, body, wing):
    """as large as a goose; it stands in the air"""
    f.push(0, .15, -.18)
    for q, a, l, w in ((-1, 2.72, .24, .050), (1, .42, .24, .050), (-1, 3.30, .215, .058), (1, -.16, .215, .058)):
        L = smooth([(0, 0), (math.cos(a) * l * .30 - math.sin(a) * w * .42 * q, math.sin(a) * l * .30 + math.cos(a) * w * .42 * q), (math.cos(a) * l * .82 - math.sin(a) * w * .50 * q, math.sin(a) * l * .82 + math.cos(a) * w * .50 * q),
                    (math.cos(a) * l, math.sin(a) * l), (math.cos(a) * l * .74 + math.sin(a) * w * .46 * q, math.sin(a) * l * .74 - math.cos(a) * w * .46 * q), (math.cos(a) * l * .24 + math.sin(a) * w * .22 * q, math.sin(a) * l * .24 - math.cos(a) * w * .22 * q)], 7, True)
        f.wash(L, mix(wing, INK, .08), mix(wing, (255, 250, 236), .45), a, w=.0032)
        for j in range(1, 8):
            t = j / 8
            u = (math.cos(a) * l * t, math.sin(a) * l * t)
            f.line([(u[0] - math.sin(a) * w * .40 * q, u[1] + math.cos(a) * w * .40 * q), u, (u[0] + math.sin(a) * w * .32 * q + math.cos(a) * .008, u[1] - math.cos(a) * w * .32 * q + math.sin(a) * .008)], .0008, .0008, mix(wing, INK, .5), .0014)
        f.line([(0, 0), (math.cos(a) * l * .96, math.sin(a) * l * .96)], .0030, .0012, mix(wing, INK, .6))
        f.disc(math.cos(a) * l * .88 - math.sin(a) * w * .40 * q, math.sin(a) * l * .88 + math.cos(a) * w * .40 * q, .0062, mix(body, INK, .3))
    P = [(0, .055), (0, .02), (.003, -.03), (-.004, -.10), (.004, -.185)]
    f.line(smooth(P, 8), .036, .010, mix(body, INK, .7))
    f.line(smooth(P, 8), .029, .006, body)
    for j in range(9):
        y = -.02 - j * .018
        f.line([(-.010, y), (.010, y)], .0022, .0022, GOLD)
    f.disc(0, .068, .023, mix(body, INK, .7), .017)
    f.disc(-.012, .070, .0115, mix(body, (240, 230, 160), .3))
    f.disc(.012, .070, .0115, mix(body, (240, 230, 160), .3))
    f.pop()


def on(beast_im, mm, draw, seed=1, up=.30):
    """a beast with something on its back: draw(f, w, h) gets the paper with 0 at the middle of its feet"""
    w, h = beast_im.width * mm / 1000.0, beast_im.height * mm / 1000.0
    f = Fig(w + .5, h + up, mm, seed)
    draw(f, w, h)
    over = f.done()
    im = Image.new('RGBA', over.size, (0, 0, 0, 0))
    im.alpha_composite(beast_im, ((im.width - beast_im.width) // 2, im.height - beast_im.height))
    im.alpha_composite(over)
    b = im.getchannel('A').getbbox()
    return im.crop(b)


def saddle(f, w, h, cloth, trim, over, flag=None, dark=False):
    """what is under one who rides, and what they hold: the reins, and a flag or a spear"""
    y = h * .60
    if not over:
        f.wash(smooth([(-w * .16, y + h * .10), (w * .10, y + h * .11), (w * .13, y - h * .16), (-w * .19, y - h * .17)], 4, True), mix(cloth, INK, .25), cloth, UP, w=.0030)
        f.line([(-w * .185, y - h * .145), (w * .125, y - h * .135)], .0060, .0060, trim)
        for i in range(12):
            x = -w * .18 + w * .30 * i / 11
            f.line([(x, y - h * .150), (x - .001, y - h * .185)], .0024, .0016, trim)
        return
    f.line(smooth([(.070, y + h * .10), (w * .17, y + h * .06), (w * .30, h * .20)], 6), .0018, .0018, (70, 44, 36) if not dark else trim)
    x = -.048
    if flag is None and not dark:
        return
    f.line([(x + .012, y + .02), (x, y + .40)], .0040, .0034, (80, 58, 46) if not dark else (70, 66, 80))
    f.poly([(x - .0055, y + .395), (x, y + .440), (x + .0055, y + .395)], SILVER if dark else trim)
    if flag is not None:
        o = smooth([(x, y + .385), (x - .055, y + .390), (x - .115, y + .372), (x - .185, y + .380), (x - .150, y + .345), (x - .175, y + .314), (x - .100, y + .316), (x - .050, y + .300), (x, y + .305)], 6)
        f.wash(o, mix(flag, INK, .3), flag, 0, w=.0028)
        if dark:
            f.line(o[:18], .0020, .0020, trim)


def howdah(f, w, h, c, trim):
    """a little house on a back, with curtains; whoever is in it is not to be seen"""
    y = h * .84
    f.wash(smooth([(-w * .23, y + .01), (w * .13, y + .012), (w * .17, y - h * .34), (-w * .27, y - h * .34)], 4, True), mix(c, INK, .3), c, UP, w=.004)
    for i in range(5):      # (woven: rows of little flowers, and along the hem a border)
        for j in range(9 + i % 2):
            x = -w * .20 + w * .33 * (j + .5 * (i % 2)) / 9
            f.disc(x, y - h * (.055 + .046 * i), .0036, mix(trim, c, .25) if (i + j) % 3 else (44, 78, 112))
    f.line([(-w * .262, y - h * .285), (w * .162, y - h * .285)], .004, .004, (44, 78, 112))
    f.line([(-w * .265, y - h * .31), (w * .165, y - h * .31)], .0065, .0065, trim)
    for i in range(17):
        x = -w * .255 + w * .41 * i / 16
        f.line([(x, y - h * .34), (x + .001, y - h * .372)], .0030, .0020, trim)
    x0, x1 = -w * .16, w * .07
    f.poly([(x0, y), (x1, y), (x1, y + .17), (x0, y + .17)], (52, 34, 48))
    for q in (-1, 1):      # (two curtains, each caught up to its side)
        side = x0 if q < 0 else x1
        for i in range(5):
            t = i / 4
            top = side - q * (x1 - x0) * .50 * (1 - t)
            f.line(smooth([(top, y + .166), (side - q * (.030 * (1 - t) + .010), y + .078), (side - q * (.034 * (1 - t) + .008), y + .004)], 7), .013, .011, mix((186, 138, 70), INK, .10 + .16 * (i % 2)))
        f.line([(side - q * .040, y + .078), (side, y + .080)], .0060, .0060, trim)
    for x in (x0, x1):
        f.line([(x, y), (x, y + .175)], .0090, .0090, trim)
    f.wash([(x0 - .022, y + .170), (x1 + .022, y + .170), (x1 + .010, y + .192), (x0 - .010, y + .192)], mix(c, INK, .2), c, UP, w=.0036)
    m = (x0 + x1) / 2
    f.wash(smooth([(x0 - .004, y + .190), (x0 + .018, y + .232), (m, y + .262), (x1 - .018, y + .232), (x1 + .004, y + .190)], 6), mix(c, INK, .25), mix(c, (250, 180, 140), .3), PI, w=.004)
    f.line([(m, y + .258), (m, y + .292)], .005, .002, trim)


def bales(f, w, h, n):
    """goods along a millipede's back, a tarpaulin and two ropes to each"""
    C = [(196, 148, 84), (150, 60, 48), (60, 96, 110), (206, 168, 100), (120, 74, 110), (88, 110, 70)]
    for i in range(n):
        x = -w * .36 + w * .66 * i / (n - 1)
        b, t = w * .052, .062 + .018 * f.r.random()
        c = C[i % len(C)]
        o = [(x + math.copysign(abs(math.cos(a)) ** .42, math.cos(a)) * b, h * .80 + t * .5 + math.copysign(abs(math.sin(a)) ** .5, math.sin(a)) * t * .56) for a in [2 * PI * j / 40 for j in range(40)]]
        f.wash(o, mix(c, INK, .30), mix(c, (250, 230, 190), .28), UP, w=.0040)
        for q in (-.45, .45):
            f.line(smooth([(x + q * b, h * .80 - t * .05), (x + q * b * 1.12, h * .80 + t * .55), (x + q * b, h * .80 + t * 1.08)], 5), .0026, .0026, (232, 208, 160))


def bats(f):
    """five of them, out of a crack in the roof"""
    r = f.r
    for x, y, s, a in ((-.30, .42, .115, .3), (-.06, .52, .085, -.2), (.16, .34, .13, .1), (.34, .52, .07, -.4), (.02, .16, .10, .5)):
        c = mix((70, 40, 62), (116, 60, 56), r.random())
        f.push(x, y, a, s / .1)
        for q in (-1, 1):
            o = smooth([(0, .012), (q * .030, .040), (q * .062, .034), (q * .100, .006)], 6) + [(q * .080, -.004), (q * .064, .010), (q * .046, -.012), (q * .030, .004), (q * .014, -.016), (0, -.006)]
            f.wash(o, mix(c, INK, .45), mix(c, (220, 160, 130), .22), .5, w=.0028)
            for e in ((.080, -.004), (.046, -.012)):
                f.line([(q * .030, .038), (q * e[0], e[1])], .0012, .0008, mix(c, INK, .6))
        f.disc(0, .004, .0125, mix(c, INK, .35), .020)
        for q in (-1, 1):
            f.poly([(q * .003, .020), (q * .011, .034), (q * .012, .016)], mix(c, INK, .35))
        f.pop()


def blind_fish(f):
    """white ones, that have no use for eyes"""
    for x, y, s, a in ((-.16, .08, 1.0, .10), (.05, .13, .8, -.08), (.20, .05, .9, .05)):
        f.push(x, y, a, s)
        o = smooth([(.085, .0), (.050, .021), (-.010, .024), (-.060, .008), (-.075, .004), (-.110, .026), (-.100, .0), (-.112, -.024), (-.075, -.004), (-.050, -.012), (.0, -.021), (.055, -.016)], 5, True)
        f.wash(o, (168, 156, 170), (240, 234, 230), UP, INK, .0030)
        for j in range(7):
            f.line([(.045 - j * .015, .014), (.040 - j * .015, 0), (.045 - j * .015, -.012)], .0007, .0007, (130, 118, 140), .0014)
        for u, l in ((.02, .024), (-.02, .018)):
            f.line(smooth([(u, -.018), (u - .012, -.030), (u - .026, -.032)], 4), .0050, .0010, (210, 200, 206))
        f.pop()
