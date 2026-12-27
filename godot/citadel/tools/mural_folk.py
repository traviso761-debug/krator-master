"""People and beasts of the painted river (make_mural.py). Nobody's face is shown: they look at the water, as one does. The beasts are the ones that live in Krator (kits/fauna): each is
set up as it stands or walks, looked at from the side, and what one sees is laid down in three washes and gone round with ink."""
import base64, io, json, math, os
import numpy as np
from PIL import Image
from mural_pen import Fig, mix, smooth, INK, GOLD, SILVER

PI = math.pi
UP = PI / 2
FAUNA = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'kits', 'fauna', 'models')
SKIN = (150, 98, 72)
HAIR = (34, 26, 32)


# ------------------------------------------------------------------ people, from behind; h: how tall
def folds(f, L, R, c, n, y0, y1):
    """lines that run down a robe, gathered at the girdle and wide at the hem"""
    for i in range(1, n):
        t = i / n + f.r.uniform(-.03, .03)
        a = (L[0][0] + (R[0][0] - L[0][0]) * t, L[0][1])
        b = (L[1][0] + (R[1][0] - L[1][0]) * t, L[1][1])
        q = [(a[0] + (b[0] - a[0]) * u + .003 * math.sin(u * 5 + i), a[1] + (b[1] - a[1]) * u) for u in [y0 + (y1 - y0) * j / 6 for j in range(7)]]
        f.line(q, .0007, .0022, mix(c, INK, .45 if i % 2 else .28))


def head(f, x, y, s, kind, c):
    """s: a head's height; hair and hat, seen from behind"""
    f.disc(x, y, s * .37, HAIR, s * .45)
    if kind == 'turban':
        d = mix(c, INK, .6)
        for i in range(3):
            yy = y + s * (.16 + .19 * i)
            q = s * (.52 - .07 * i)
            f.disc(x, yy, q + .0016, d, s * .17 + .0016)
            f.disc(x, yy, q, mix(c, (255, 246, 226), .12 * i), s * .17)
            f.line([(x - q * .8, yy - s * .06), (x, yy + s * .07), (x + q * .8, yy - s * .02)], .0008, .0008, d, .0016)
        f.poly([(x + s * .10, y + s * .02), (x + s * .24, y - s * .52), (x + s * .36, y - s * .50), (x + s * .28, y + s * .06)], mix(c, INK, .12))
    elif kind == 'felt':      # a round felt hat with an upturned brim
        f.shape(smooth([(x - s * .56, y + s * .16), (x - s * .40, y + s * .42), (x - s * .30, y + s * .78), (x, y + s * .92), (x + s * .30, y + s * .78), (x + s * .40, y + s * .42), (x + s * .56, y + s * .16)], 5), c, None, .0028)
        f.line(smooth([(x - s * .58, y + s * .16), (x, y + s * .06), (x + s * .58, y + s * .16)], 6), s * .15, s * .15, mix(c, INK, .35))
    elif kind == 'plait':      # two plaits, tied together at their ends
        for q in (-1, 1):
            p = smooth([(x + q * s * .20, y - s * .1), (x + q * s * .30, y - s * .8), (x + q * s * .12, y - s * 1.7), (x + q * s * .02, y - s * 2.3)], 8)
            f.line(p, s * .24, s * .10, HAIR)
            for k in range(2, len(p) - 1, 2):
                f.line([(p[k][0] - s * .09, p[k][1]), (p[k][0] + s * .09, p[k][1] + s * .07)], .0008, .0008, mix(HAIR, (190, 150, 130), .35), .0016)
        f.disc(x, y - s * 2.34, s * .13, c)
        f.disc(x, y + s * .36, s * .38, c, s * .16)
    elif kind == 'veil':
        f.shape(smooth([(x - s * .70, y - s * 1.5), (x - s * .56, y - s * .4), (x - s * .44, y + s * .30), (x, y + s * .62), (x + s * .44, y + s * .30), (x + s * .56, y - s * .4), (x + s * .70, y - s * 1.5)], 6), c, None, .0028)
    elif kind == 'knot':
        f.disc(x, y + s * .46, s * .24, HAIR)
        f.line([(x - s * .30, y + s * .50), (x + s * .30, y + s * .42)], .0026, .0014, GOLD)


def person(f, x, y, h, robe, sash, hat, hatc, arms='down', coat=None, trim=GOLD, lean=0.0, stride=0.0, wide=1.0):
    r = f.r
    f.push(x, y, -lean)
    s = h * .125
    sh = h * .80
    wa = h * .52
    hem = h * .045
    a, b, d = h * .110 * wide, h * .078 * wide, h * .135 * wide
    dark = mix(robe, INK, .72)
    for q in (-1, 1):      # boots
        f.poly(smooth([(q * h * .035 - h * .026 + stride * q * h, 0), (q * h * .035 - h * .024 + stride * q * h * .8, hem * 1.6), (q * h * .035 + h * .024 + stride * q * h * .8, hem * 1.6), (q * h * .035 + h * .030 + stride * q * h, 0)], 4), (64, 40, 36))
    body = smooth([(-d - stride * h * .5, hem), (-d * .84, h * .22), (-b, wa), (-a * .96, sh * .93), (-a * .55, sh), (0, sh * 1.015), (a * .55, sh), (a * .96, sh * .93), (b, wa), (d * .84, h * .22), (d + stride * h * .5, hem), (0, hem * .72)], 6)
    f.wash(body, mix(robe, INK, .22), mix(robe, (255, 240, 214), .10), PI * .9, w=.0032)
    folds(f, [(-b, wa), (-d - stride * h * .4, hem)], [(b, wa), (d + stride * h * .4, hem)], robe, 7, .06, .97)
    f.line(smooth([(-d - stride * h * .45, hem + h * .022), (0, hem * .72 + h * .022), (d + stride * h * .45, hem + h * .022)], 6), h * .020, h * .020, trim)
    if coat is not None:      # a sleeveless coat over it
        o = smooth([(-d * .86, h * .20), (-b * 1.10, wa), (-a * .90, sh * .92), (-a * .50, sh * 1.0), (0, sh * 1.012), (a * .50, sh * 1.0), (a * .90, sh * .92), (b * 1.10, wa), (d * .86, h * .20), (0, h * .175)], 6)
        f.wash(o, mix(coat, INK, .24), coat, PI, w=.0032)
        folds(f, [(-b, wa), (-d * .8, h * .20)], [(b, wa), (d * .8, h * .20)], coat, 5, .02, .96)
        f.line(smooth([(-d * .85, h * .215), (0, h * .19), (d * .85, h * .215)], 6), h * .014, h * .014, trim)
    if sash is not None:
        f.poly([(-b * 1.06, wa - h * .014), (b * 1.06, wa - h * .010), (b * 1.06, wa + h * .026), (-b * 1.06, wa + h * .022)], mix(sash, INK, .5))
        f.poly([(-b * 1.02, wa - h * .010), (b * 1.02, wa - h * .006), (b * 1.02, wa + h * .022), (-b * 1.02, wa + h * .018)], sash)
        f.poly([(b * .1, wa), (b * .5, wa), (b * .62, wa - h * .16), (b * .24, wa - h * .15)], mix(sash, INK, .15))
    ends = []
    for q in (-1, 1):
        S0 = (q * a * .80, sh * .945)
        way = {'down': [(q * a * 1.28, h * .62), (q * a * 1.18, h * .46)], 'hold': [(q * a * 1.42, h * .64), (q * a * .72, h * .55)], 'up': [(q * a * 1.6, h * .78), (q * a * 1.5, h * 1.02)],
               'point': [(q * a * 1.7, h * .77), (q * a * 2.9, h * .84)] if q > 0 else [(q * a * 1.28, h * .62), (q * a * 1.18, h * .46)],
               'dig': [(q * a * 1.2, h * .66), (a * (1.7 if q > 0 else .9), h * (.52 if q > 0 else .60))], 'pull': [(a * 1.6 if q > 0 else -a * .8, h * .66), (a * 2.4 if q > 0 else a * .4, h * (.62 if q > 0 else .56))]}[arms]
        p = smooth([S0] + way, 7)
        c = coat if coat is not None and arms == 'x' else robe
        f.line(p, h * .072, h * .062, dark)
        f.line(p, h * .060, h * .052, mix(c, INK, .10 if q < 0 else -.0))
        e = p[-1]
        f.disc(e[0], e[1], h * .018, SKIN)
        f.disc(p[-3][0], p[-3][1], h * .026, trim, h * .012)
        ends.append(e)
    f.disc(0, sh * 1.03, h * .034, SKIN, h * .036)
    f.disc(0, sh * 1.015, h * .046, mix(sash if sash is not None else robe, INK, .2), h * .018)
    head(f, 0, h * .905, s, hat, hatc)
    out = [f_(f, x, y, lean, e) for f_, e in ((lambda f_, *q: q[-1], e) for e in ends)]
    f.pop()
    return out


def seated(f, x, y, h, robe, hat, hatc, trim=GOLD, sash=(208, 150, 60), arms='hold'):
    """on the ground, the legs folded under; h is how tall it would stand"""
    dark = mix(robe, INK, .7)
    s = h * .125
    f.push(x, y)
    lap = smooth([(-h * .27, .0), (-h * .265, h * .07), (-h * .15, h * .13), (0, h * .14), (h * .15, h * .13), (h * .265, h * .07), (h * .27, 0), (0, -h * .012)], 6)
    f.wash(lap, mix(robe, INK, .28), robe, UP, w=.0032)
    for i in range(7):
        t = i / 6 * 2 - 1
        f.line(smooth([(t * h * .07, h * .15), (t * h * .17, h * .075), (t * h * .25, h * .012)], 5), .0007, .0024, mix(robe, INK, .42))
    f.line(smooth([(-h * .262, h * .018), (0, h * .004), (h * .262, h * .018)], 6), h * .016, h * .016, trim)
    a = h * .108
    body = smooth([(-h * .092, h * .09), (-h * .080, h * .22), (-a * .96, h * .40), (-a * .55, h * .465), (0, h * .475), (a * .55, h * .465), (a * .96, h * .40), (h * .080, h * .22), (h * .092, h * .09)], 6)
    f.wash(body, mix(robe, INK, .22), mix(robe, (255, 240, 214), .10), PI * .9, w=.0032)
    f.poly([(-h * .088, h * .12), (h * .088, h * .125), (h * .086, h * .165), (-h * .086, h * .160)], sash)
    for q in (-1, 1):
        w_ = [(q * a * .80, h * .42), (q * a * 1.62, h * .30), (q * a * (.95 if arms == 'hold' else 2.0), h * (.19 if arms == 'hold' else .20))]
        p = smooth(w_, 7)
        f.line(p, h * .072, h * .062, dark)
        f.line(p, h * .060, h * .052, mix(robe, INK, .08))
        f.disc(p[-1][0], p[-1][1], h * .018, SKIN)
    f.disc(0, h * .485, h * .036, SKIN, h * .036)
    head(f, 0, h * .580, s, hat, hatc)
    f.pop()


def damsel(f):
    """the one with the dulcimer. She sits with her back to us, under a parasol; the instrument lies across her knees and is as broad as she is"""
    RD, BL = (152, 40, 52), (36, 78, 128)
    o = [(math.cos(2 * PI * i / 40) * .225, .030 + math.sin(2 * PI * i / 40) * .032) for i in range(40)]
    f.shape(o, (124, 34, 40), None, .004)
    f.ring([(p[0] * .90, .030 + (p[1] - .030) * .84) for p in o], .004, GOLD)
    f.ring([(p[0] * .74, .030 + (p[1] - .030) * .66) for p in o], .003, (232, 212, 170))
    # the dulcimer, a flat box, narrow at the back; its strings
    q = [(-.165, .072), (.165, .072), (.118, .118), (-.118, .118)]
    f.wash(q, (120, 66, 40), (206, 140, 78), UP, w=.004)
    for i in range(11):
        t = i / 10
        f.line([(-.160 + .044 * t, .075 + .040 * t), (.160 - .044 * t, .075 + .040 * t)], .0011, .0011, GOLD)
    for x in (-.06, .06):
        f.disc(x, .098, .011, (66, 34, 28), .006)
    seated(f, 0, .040, .33, BL, 'plait', RD, sash=(206, 150, 66), arms='wide')
    for s in (-1, 1):      # the two hammers
        f.line([(s * .070, .108), (s * .104, .140), (s * .128, .118)], .0024, .0016, (226, 196, 150))
    # the parasol, stuck in the ground behind her
    f.line([(.050, .05), (.036, .47)], .0056, .0046, (96, 58, 44))
    P = smooth([(-.215, .425), (-.13, .462), (.036, .515), (.20, .462), (.288, .425), (.20, .418), (.12, .430), (.036, .420), (-.05, .430), (-.13, .418)], 7)
    f.wash(P, mix(RD, INK, .25), mix(RD, (250, 160, 130), .25), UP, w=.0042)
    for t in (-.215, -.09, .036, .162, .288):
        f.line(smooth([(.036, .514), ((t + .036) * .5, .474), (t, .425)], 6), .0014, .0026, mix(RD, INK, .5))
    for i in range(26):
        t = i / 25
        f.disc(-.21 + t * .49, .428 + .006 * math.sin(i * 1.7), .0032, GOLD)
    f.disc(.036, .522, .007, GOLD)


def gardener(f):
    person(f, 0, 0, .33, (70, 116, 84), (200, 140, 60), 'felt', (150, 78, 52), 'dig', None, (226, 206, 160), .10)
    f.line([(.02, .262), (.112, .012)], .0056, .0056, (150, 104, 66))
    f.shape(smooth([(.096, .052), (.090, .010), (.112, -.012), (.136, .014), (.130, .060)], 5), (122, 126, 134), INK, .003)
    f.poly(f.lobes(.150, .006, .036, .016, 5, .2), (92, 60, 48))


def lady(f):
    person(f, 0, 0, .35, (196, 104, 120), (52, 96, 116), 'veil', (238, 226, 204), 'hold', (226, 178, 84))


def walkers(f):
    person(f, -.075, .006, .34, (60, 74, 134), (214, 164, 76), 'turban', (232, 220, 196), 'down', None, GOLD, -.03, .10)
    person(f, .070, 0, .32, (176, 82, 46), (52, 104, 108), 'knot', GOLD, 'point', (118, 34, 52), GOLD, .02, .08)


def porter(f, hue=(150, 92, 56)):
    person(f, 0, 0, .31, hue, (60, 92, 112), 'felt', (104, 44, 44), 'hold', None, (230, 210, 170), -.10, .16)
    o = smooth([(-.074, .145), (-.084, .215), (-.070, .292), (0, .312), (.070, .292), (.084, .215), (.074, .145), (0, .130)], 6)
    f.push(-.01, .0, .10)
    f.wash(o, (128, 84, 50), (206, 158, 96), PI * .8, w=.004)
    for j in range(5):
        f.line(smooth([(-.078, .162 + j * .029), (0, .150 + j * .029), (.078, .162 + j * .029)], 5), .0022, .0022, (92, 56, 40))
    for i in range(6):
        f.line([(-.062 + i * .025, .140), (-.066 + i * .0265, .296)], .0020, .0020, (92, 56, 40))
    for i, c in enumerate([(178, 44, 40), (210, 156, 60), (56, 112, 88), (178, 44, 40), (120, 62, 110)]):
        f.disc(-.050 + i * .025, .306 + .008 * (i % 2), .016, mix(c, INK, .6))
        f.disc(-.050 + i * .025, .306 + .008 * (i % 2), .0135, c)
    f.pop()


def players(f):
    """two at a board under a tree, and one who knows better"""
    box = [(-.055, .008), (.055, .008), (.062, .052), (-.062, .052)]
    f.shape(box, (90, 52, 40), None, .0036)
    for i in range(6):
        for j in range(3):
            if (i + j) % 2:
                f.poly([(-.052 + i * .0174, .014 + j * .011), (-.052 + (i + 1) * .0174, .014 + j * .011), (-.052 + (i + 1) * .0174, .025 + j * .011), (-.052 + i * .0174, .025 + j * .011)], (230, 214, 180))
    seated(f, -.165, .006, .33, (120, 38, 48), 'turban', (226, 178, 92))
    seated(f, .165, .0, .33, (42, 96, 104), 'felt', (60, 50, 66), sash=(178, 60, 46))
    person(f, .02, .046, .33, (216, 172, 96), (110, 40, 60), 'turban', (238, 230, 210), 'hold')


def fisher(f):
    seated(f, 0, .0, .32, (88, 62, 104), 'felt', (208, 160, 76), sash=(200, 90, 56), arms='wide')
    f.line(smooth([(.060, .068), (.17, .185), (.30, .262), (.355, .262)], 8), .0052, .0016, (92, 66, 48))
    f.line([(.355, .262), (.362, .15), (.368, .0)], .0010, .0010, (226, 226, 220))
    f.shape(smooth([(-.19, 0), (-.20, .055), (-.155, .075), (-.115, .055), (-.12, 0)], 5), (160, 114, 70), None, .003)


def wailing(f):
    """a hooded one at the edge of the Chasm, under the moon. She has been painted larger than anybody else on either wall"""
    h = .62
    C, D = (46, 38, 78), (24, 20, 44)
    o = smooth([(-.165, .0), (-.150, .10), (-.110, .26), (-.098, .40), (-.076, .475), (-.050, .545), (-.022, .600), (.012, .612), (.046, .590), (.066, .540), (.080, .470), (.104, .390), (.112, .26), (.156, .10), (.215, .012), (.10, -.010), (-.05, -.012)], 7)
    f.wash(o, D, C, 2.5, INK, .006)
    for i, (x0, x1) in enumerate(((-.050, -.120), (-.022, -.070), (.004, -.012), (.030, .046), (.054, .110), (.074, .168))):
        f.line(smooth([(x0, .50), ((x0 * 1.4 + x1) * .42, .30), (x1, .015)], 9), .0010, .0052, mix(C, INK, .70), .0036)
        f.line(smooth([(x0 + .006, .48), ((x0 * 1.4 + x1) * .42 + .007, .30), (x1 + .010, .02)], 9), .0006, .0022, mix(C, (150, 140, 200), .45))
    f.line(smooth([(-.072, .48), (-.024, .492), (.030, .486), (.076, .470)], 7), .0030, .0030, SILVER)
    f.line(smooth([(-.163, .012), (-.05, .000), (.10, .002), (.208, .020)], 7), .0055, .0055, SILVER)
    f.line(smooth([(.198, .020), (.262, .040), (.318, .022), (.352, .044)], 8), .036, .002, D, .024)
    f.line(smooth([(.198, .024), (.262, .044), (.318, .026), (.352, .046)], 8), .010, .001, mix(C, (150, 140, 200), .3), .007)


def boat(f, lamp=True, dark=False):
    """a small one, high at both ends; one stands in it with a pole"""
    H = (112, 52, 40) if not dark else (30, 24, 34)
    T = (206, 150, 70) if not dark else SILVER
    f.push(0, .022)
    person(f, -.085, .045, .29, (70, 84, 120) if not dark else (26, 24, 38), None if dark else (200, 90, 50), 'felt', (170, 120, 70) if not dark else (34, 28, 40), 'pull', None, T, -.06)
    f.line([(-.035, .215), (.035, -.022)], .0046, .0040, (110, 78, 54) if not dark else (60, 52, 62))
    f.line([(-.035, .215), (-.075, .350)], .0046, .0040, (110, 78, 54) if not dark else (60, 52, 62))
    o = smooth([(-.300, .165), (-.262, .072), (-.17, .012), (0, -.004), (.17, .012), (.262, .072), (.315, .185), (.268, .110), (.165, .062), (0, .052), (-.16, .062), (-.252, .100)], 7)
    f.wash(o, mix(H, INK, .35), mix(H, (240, 170, 120), .18), UP, w=.0048)
    f.line(smooth([(-.292, .150), (-.250, .086), (-.16, .044), (0, .034), (.165, .044), (.258, .090), (.306, .168)], 8), .0050, .0050, T)
    if lamp:
        f.line([(.306, .180), (.300, .215), (.270, .205)], .0030, .0020, (60, 46, 50))
        f.disc(.268, .186, .0165, INK)
        f.disc(.268, .186, .0140, GOLD)
        f.disc(.268, .186, .0070, (255, 240, 190))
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


def rider(f, w, h, robe, hat, hatc, cloth, trim, flag=None, dark=False):
    """one who sits on a horse, going to the right, and looks away from us"""
    y = h * .60
    f.wash(smooth([(-w * .16, y + h * .10), (w * .10, y + h * .11), (w * .13, y - h * .16), (-w * .19, y - h * .17)], 4, True), mix(cloth, INK, .25), cloth, UP, w=.0036)
    f.line([(-w * .185, y - h * .145), (w * .125, y - h * .135)], .0070, .0070, trim)
    leg = smooth([(-.020, y + h * .06), (.046, y + h * .02), (.050, y - h * .17), (.070, y - h * .24)], 7)
    f.line(leg, .066, .034, mix(robe, INK, .7))
    f.line(leg, .058, .027, robe)
    f.line([(.058, y - h * .235), (.092, y - h * .245)], .022, .014, (60, 40, 36))
    f.push(0, y + h * .055, -.05)
    H = .30
    a = H * .108
    b = smooth([(-H * .115, -H * .06), (-H * .088, H * .12), (-a * .98, H * .30), (-a * .55, H * .365), (0, H * .375), (a * .55, H * .365), (a * .98, H * .30), (H * .088, H * .12), (H * .115, -H * .06)], 6)
    f.wash(b, mix(robe, INK, .22), mix(robe, (255, 240, 214), .10), PI * .9, w=.0032)
    f.line([(-H * .092, H * .075), (H * .092, H * .08)], .012, .012, trim)
    for q in (-1, 1):
        p = smooth([(q * a * .8, H * .32), (q * a * .8 + .030, H * .20), (.100, H * .13)] if q > 0 or flag is None else [(-a * .8, H * .32), (-a * 1.9, H * .27), (-a * 1.9, H * .40)], 7)
        f.line(p, .021, .018, mix(robe, INK, .7))
        f.line(p, .017, .015, mix(robe, INK, .06))
        f.disc(p[-1][0], p[-1][1], .0055, SKIN if not dark else trim)
    f.line([(.100, H * .13), (w * .30, h * .20)], .0022, .0022, (70, 40, 34) if not dark else trim)
    f.disc(0, H * .385, H * .036, SKIN if not dark else mix(robe, INK, .3))
    head(f, 0, H * .48, H * .125, hat, hatc)
    if flag is not None:
        x = -a * 1.9
        f.line([(x, -H * .1), (x, H * 1.28)], .0048, .0040, (92, 62, 48) if not dark else (70, 66, 80))
        f.poly([(x - .006, H * 1.27), (x, H * 1.42), (x + .006, H * 1.27)], trim)
        o = smooth([(x, H * 1.22), (x - .055, H * 1.24), (x - .115, H * 1.17), (x - .185, H * 1.20), (x - .150, H * 1.08), (x - .175, H * .98), (x - .100, H * .98), (x - .050, H * .92), (x, H * .94)], 6)
        f.wash(o, mix(flag, INK, .3), flag, 0, w=.0034)
        if dark:
            f.line(o[:18], .0022, .0022, trim)
    f.pop()


def howdah(f, w, h, c, trim):
    """a little house on a back, with curtains; whoever is in it is not to be seen"""
    y = h * .84
    f.wash(smooth([(-w * .23, y + .01), (w * .13, y + .012), (w * .17, y - h * .34), (-w * .27, y - h * .34)], 4, True), mix(c, INK, .3), c, UP, w=.004)
    f.line([(-w * .265, y - h * .31), (w * .165, y - h * .31)], .009, .009, trim)
    for i in range(9):
        x = -w * .25 + w * .40 * i / 8
        f.line([(x, y - h * .34), (x, y - h * .39)], .0044, .003, trim)
    x0, x1 = -w * .16, w * .07
    f.poly([(x0, y), (x1, y), (x1, y + .17), (x0, y + .17)], (52, 34, 48))
    for i in range(5):
        t = i / 4
        x = x0 + (x1 - x0) * t
        f.line(smooth([(x, y + .165), (x + (.012 if t < .5 else -.012), y + .09), (x + (-.004 if t < .5 else .004), y + .004)], 6), .020, .026, mix((214, 156, 70), INK, .14 * (i % 2)))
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
