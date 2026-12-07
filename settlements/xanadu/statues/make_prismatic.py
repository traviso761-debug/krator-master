# The Prismatic Orders' statues (settlements/xanadu/statues/STATUES.md): one cult image for each of the eight great
# monasteries of Qiblai (LORE.md 6.13), on the statue pipeline of kits/eternian/heads/make_statue.py (MakeHuman / MPFB2
# bodies posed on the default rig, the Deco robe), with what Xanadu's images take from the Hindu and Buddhist canons
# and from the psychedelic: the lotus seat, more arms and faces than a body has, the snail curls and the crown bump,
# tall tiered crowns, haloes, a lotus throne, the Order's attribute in the hands, eyes where eyes are not.
#   blender -b --factory-startup --python settlements/xanadu/statues/make_prismatic.py -- <out dir> [--only id,id]
# Each statue: <id>.json, {parts: {skin, robe, gold, accent, stone: triangle lists}, colour, ...}: metres, z up, the
# face toward -y, the throne's foot at z 0. Stone skin, the robe painted the Order's colour, gilt ornaments, enamel.
import os, sys
XHERE = os.path.dirname(os.path.abspath(__file__))
_LIB = os.path.join(XHERE, '..', '..', '..', 'kits', 'eternian', 'heads', 'make_statue.py')
sys.argv.append('--lib'); __file__ = _LIB
exec(compile(open(_LIB, encoding='utf-8').read(), _LIB, 'exec'))
TAU = 2 * math.pi

# ---------------------------------------------------------------- the arms (make_statue.py's ARMS: outward, forward, up)
ARMS.update({
 'x_palms':  {'up': (.35, .3, -1), 'lo': (.3, .8, .5), 'palm': (0, 1, 0), 'curl': .1},        # both palms shown
 'x_raise':  {'up': (.9, .05, -.25), 'lo': (.3, .2, 1), 'palm': (0, 1, 0), 'curl': .95},      # the upper pair, holding
 'x_dhyana': {'up': (.16, .2, -1), 'lo': (-.6, .72, -.3), 'palm': (0, 0, 1), 'curl': .3},     # hands laid in the lap
 'x_gift':   {'right': {'up': (.3, .3, -1), 'lo': (.05, .3, 1), 'palm': (0, 1, 0), 'curl': .15},     # fear not
              'left': {'up': (.2, .25, -1), 'lo': (.2, .8, -.55), 'palm': (0, 1, 0), 'curl': .15}},   # the gift
 'x_flame':  {'right': {'up': (.3, .15, 1), 'lo': (.05, .1, 1), 'palm': (0, 1, 0), 'curl': .95},
              'left': {'up': (.15, .38, -1), 'lo': (-.85, .3, .6), 'palm': (0, -1, 0), 'curl': .45}},
 'x_monk':   {'right': {'up': (.25, .35, -1), 'lo': (.2, .8, .55), 'palm': (-1, 0, 0), 'curl': .95},  # the wheel upright
              'left': {'up': (.15, .3, -1), 'lo': (-.3, .95, -.05), 'palm': (0, 0, 1), 'curl': .25}}, # the tablet on the palm
 'x_between': dict(ARMS['tablet']), 'x_hilt': dict(ARMS['fold']), 'x_sleep': dict(ARMS['x_dhyana'] if 'x_dhyana' in ARMS else ARMS['fold']),
})
ARMS['x_sleep'] = {'up': (.16, .2, -1), 'lo': (-.6, .72, -.3), 'palm': (0, 0, 1), 'curl': .3}
BOW['x_sleep'] = .42

def lotus_seat(rig, F):
    """the legs crossed: thighs out and forward, shins back across"""
    for s, sx in (('L', 1), ('R', -1)):
        if rig.data.bones['upperleg01.' + s].head_local.x * sx < 0: sx = -sx
        D = lambda v: Vector((v[0] * sx, v[1] * F, v[2]))
        for b in ('upperleg01', 'upperleg02'): aim(rig, b + '.' + s, D((.78, .62, -.1)))
        for b in ('lowerleg01', 'lowerleg02'): aim(rig, b + '.' + s, D((-.95, .18, .06 if sx > 0 else .16)))
        aim(rig, 'foot.' + s, D((-.8, .2, .5)))

# ---------------------------------------------------------------- the eight
# colour: the Order's (linear rgb). person: make_head.py's cast. arms: the pairs, the first the body's own. held: per
# pair and side, the attribute over that hand. crown, halo: below.
ORDERS = [
 dict(id='flashing-eye', name='The Flashing Eye', colour=(.62, .02, .03), person='m45', arms=['x_palms', 'x_raise'],
      crown='mukuta', halo='eyes', third_eye=True, palm_eyes=[0], held={(1, 'right'): 'mirror', (1, 'left'): 'mirror'}),
 dict(id='history-monks', name='The History Monks', colour=(.9, .42, .02), person='m70', seated=True, arms=['x_monk'],
      faces=3, crown=None, halo='wheel', tablets=True, held={(0, 'right'): 'wheel', (0, 'left'): 'tablet'}),
 dict(id='beacon', name='The Beacon', colour=(.95, .68, .05), person='m25', arms=['x_flame'], crown='ushnisha',
      halo='flame', held={(0, 'right'): 'flame'}),
 dict(id='viridian-thought', name='Viridian Thought', colour=(.03, .32, .1), person='w45', seated=True, arms=['x_dhyana'],
      crown='curls', halo='leaf', held={(0, 'both'): 'bowl'}),
 dict(id='iridescent', name='The Iridescent Order', colour=(.02, .5, .48), person='w30', arms=['x_between'],
      crown='shards', halo='prism', held={(0, 'both'): 'prism'}),
 dict(id='azure-dream', name='The Azure Dream', colour=(.03, .1, .6), person='w20', seated=True, arms=['x_sleep'],
      crown='fan', halo='moon', held={(0, 'both'): 'lotus'}),
 dict(id='violet-storm', name='The Violet Storm', colour=(.25, .03, .5), person='m35', arms=['x_hilt', 'x_raise'],
      crown='mukuta', halo='bolt', held={(0, 'both'): 'sword', (1, 'left'): 'bow', (1, 'right'): 'bolt'}),
 dict(id='white-lily', name='The White Lily', colour=(.85, .85, .8), person='w65', arms=['x_gift', 'x_raise'],
      crown='ushnisha', halo='petals', held={(1, 'right'): 'lily', (1, 'left'): 'jar'}),
]
BASE_H = .26                          # the lotus throne's height

# ---------------------------------------------------------------- geometry helpers
class Frame:
    def __init__(s, org, R, U, N): s.org, s.R, s.U, s.N = org, R, U, N
    def at(s, x, y, z=0.0): return s.org + s.R * x + s.U * y + s.N * z

def plate(out, pts, fr, th):
    """a flat piece th thick from an outline in the frame's x, y"""
    f = [out.verts.new(fr.at(x, y, th / 2)) for x, y in pts]; b = [out.verts.new(fr.at(x, y, -th / 2)) for x, y in pts]
    n = len(pts); out.faces.new(f); out.faces.new(list(reversed(b)))
    for i in range(n): out.faces.new([f[i], b[i], b[(i + 1) % n], f[(i + 1) % n]])

def annulus(out, fr, r0, r1, n, th, a0=0.0, a1=TAU):
    """a ring th thick; r0, r1: numbers or functions of the step (a zigzag); a0..a1: an arc of it (the Broken Wheel)"""
    f0 = r0 if callable(r0) else (lambda k: r0); f1 = r1 if callable(r1) else (lambda k: r1)
    full = abs(a1 - a0 - TAU) < 1e-6; m = n if full else n + 1
    V = []
    for k in range(m):
        a = a0 + (a1 - a0) * k / n; c, s = math.cos(a), math.sin(a)
        V.append([out.verts.new(fr.at(c * r, s * r, z)) for r in (f0(k), f1(k)) for z in (th / 2, -th / 2)])
    for k in range(n if full else n):
        A, B = V[k], V[(k + 1) % m]
        for i, j in ((0, 2), (2, 3), (3, 1), (1, 0)): out.faces.new([A[i], A[j], B[j], B[i]])
    if not full:
        for A in (V[0], V[-1]): out.faces.new([A[0], A[2], A[3], A[1]])

def lathe(out, org, up, R, N, prof, n, phase=0.0):
    """a turned piece: prof (radius, height) pairs along up; R, N the section's axes (their lengths its half-widths)"""
    rings = [[org + up * h + (R * math.cos(phase + TAU * k / n) + N * math.sin(phase + TAU * k / n)) * r for k in range(n)]
             for r, h in prof]
    loft(out, rings)

def box(out, fr, x0, x1, y0, y1, z0, z1):
    loft(out, [[fr.at(x, y, z) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))] for z in (z0, z1)])

def petal(out, base, outd, up, w, L, lift, th):
    """a pointed petal rising from base, leaning out by lift (radians from the horizontal)"""
    Rt = up.cross(outd).normalized(); U = (outd * math.cos(lift) + up * math.sin(lift)).normalized()
    fr = Frame(base, Rt, U, Rt.cross(U))
    plate(out, [(-w / 2, 0), (-w * .62, L * .45), (0, L), (w * .62, L * .45), (w / 2, 0)], fr, th)

X3, Y3, Z3 = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))

def lotus_throne(stone, gold, c, r):
    """the double lotus: a drum, a ring of petals turned down and one turned up, a bead course between"""
    lathe(stone, c, Z3, X3, Y3, [(r * 1.12, 0), (r * 1.12, .04), (r * .9, .07), (r * .86, BASE_H - .07), (r * 1.0, BASE_H - .02), (r * 1.0, BASE_H)], 20)
    lathe(gold, c + Z3 * (BASE_H * .5 - .012), Z3, X3, Y3, [(r * .93, 0), (r * .93, .024)], 20)
    n = 14
    for k in range(n):
        a = TAU * (k + .5) / n; o = Vector((math.cos(a), math.sin(a), 0)); w = TAU * r / n * 1.05
        petal(stone, c + o * r * .88 + Z3 * (BASE_H * .52), o, Z3, w, BASE_H * .62, math.radians(52), .025)
        petal(stone, c + o * r * .88 + Z3 * (BASE_H * .48), o, -Z3, w, BASE_H * .6, math.radians(48), .025)

# ---------------------------------------------------------------- the head's ornaments (the head's frame: head heights)
def head_point(hf):
    return lambda x, y, z: hf['O'] + (hf['X'] * x + hf['U'] * y + hf['Fw'] * z) * hf['H']

def crown(kind, hf, gold, accent, bvh):
    P = head_point(hf); S = hf['seat']; H = hf['H']; cz = (S['zf'] + S['zb']) / 2; d = (S['zf'] - S['zb']) / 2; w = S['w']
    R, N, U = hf['X'] * w * H, hf['Fw'] * d * H, hf['U'] * H
    if kind == 'mukuta':        # the tall tiered crown: a band on the brow, three drums stepping in, a finial
        lathe(gold, P(0, .8, cz), U, R, N, [(1.1, 0), (1.14, .1), (1.0, .12), (1.06, .3), (.72, .32), (.8, .5), (.5, .52),
                                             (.56, .68), (.3, .7), (.16, .92), (.03, 1.02)], 10)
        lathe(accent, P(0, 1.0, cz), U, R, N, [(1.09, 0), (1.09, .06)], 10)
    elif kind in ('ushnisha', 'curls'):      # the crown bump; 'curls': the snail curls studded over the skull
        lathe(gold, P(0, .96, cz - d * .1), U, R, N, [(.5, 0), (.52, .08), (.4, .16), (.2, .2), (.06, .26)], 8)
        if kind == 'curls':
            C = P(0, .56, cz)
            for row in range(6):
                el = math.radians(8 + row * 15); m = max(4, round(22 * math.cos(el)))
                for k in range(m):
                    az = TAU * (k + .5 * (row % 2)) / m
                    dl = hf['X'] * (math.cos(el) * math.cos(az)) + hf['Fw'] * (math.cos(el) * math.sin(az)) + hf['U'] * math.sin(el)
                    if dl.dot(hf['Fw']) > .45 and el < math.radians(40): continue          # the face
                    hit = bvh.ray_cast(C + dl * .5, -dl, .5)
                    if hit[0] is None: continue
                    t = dl.cross(hf['U'] if abs(dl.dot(hf['U'])) < .9 else hf['X']).normalized()
                    lathe(gold, hit[0] - dl * .002, dl, t * .013, dl.cross(t) * .013, [(1, 0), (.8, .009), (.25, .013)], 5)
    elif kind == 'fan':          # the dreamer's head opened: tall blades fanned from ear to ear
        for k in range(9):
            a = math.radians(-64 + 16 * k); o = P(math.sin(a) * w * .8, .86 + math.cos(a) * .1, cz)
            dr = (hf['X'] * math.sin(a) + hf['U'] * math.cos(a)).normalized(); side = hf['Fw'].cross(dr)
            fr = Frame(o, side, dr, hf['Fw'])
            plate(gold if k % 2 else accent, [(-.016, 0), (-.024, .2 * H / .22), (0, .34 * H / .22), (.024, .2 * H / .22), (.016, 0)], fr, d * H * 1.2)
    elif kind == 'shards':       # crystal spikes round the skull
        for k in range(11):
            az = TAU * k / 11; el = math.radians(38 + 22 * (k % 3))
            dl = (hf['X'] * (math.cos(el) * math.cos(az)) + hf['Fw'] * (math.cos(el) * math.sin(az) * .8) + hf['U'] * math.sin(el)).normalized()
            t = dl.cross(hf['U'] if abs(dl.dot(hf['U'])) < .9 else hf['X']).normalized(); L = (.5 + .35 * (k % 2)) * H
            lathe(accent if k % 2 else gold, P(0, .7, cz) + dl * .3 * H, dl, t * .028, dl.cross(t) * .028, [(1, 0), (.9, L * .6), (.05, L)], 3, k)

def halo(kind, hf, J, gold, accent, top):
    """behind the head, upright whatever the head does; flame: behind the whole figure. top: the figure's height"""
    F = J['F']; fw = Vector((0, F, 0)); H = hf['H']; S = hf['seat']
    c = hf['O'] + hf['U'] * (.55 * H) + hf['Fw'] * ((S['zb'] - .3) * H); c.x = 0
    fr = Frame(c, X3 * (1 if F < 0 else -1), Z3, fw); r = 1.45 * H; th = .018
    if kind == 'eyes':           # a ring of open eyes
        annulus(gold, fr, r * .78, r * .86, 24, th)
        for k in range(8):
            a = TAU * k / 8 + TAU / 16; o = fr.at(math.cos(a) * r * 1.08, math.sin(a) * r * 1.08)
            e = Frame(o, (fr.R * -math.sin(a) + fr.U * math.cos(a)), (fr.R * math.cos(a) + fr.U * math.sin(a)), fw)
            plate(gold, [(-.075, 0), (-.03, .034), (.03, .034), (.075, 0), (.03, -.034), (-.03, -.034)], e, th)
            annulus(accent, Frame(o + fw * .012, e.R, e.U, fw), 0, .024, 8, .012)
    elif kind == 'wheel':        # the Broken Wheel: eight spokes, an eighth of the rim gone
        gap = math.radians(22.5)
        annulus(gold, fr, r * .98, r * 1.14, 28, th, math.radians(90) + gap, math.radians(90) + TAU - gap)
        annulus(gold, fr, 0, r * .2, 8, th * 1.6)
        for k in range(8):
            a = TAU * k / 8 + math.radians(90); L = r * (.6 if k == 0 else 1.0)       # the spoke under the gap, broken
            e = Frame(c, fr.R * -math.sin(a) + fr.U * math.cos(a), fr.R * math.cos(a) + fr.U * math.sin(a), fw)
            box(accent if k % 2 else gold, e, -.014, .014, r * .18, L, -th / 2, th / 2)
    elif kind == 'flame':        # the flame mandorla, the whole figure in it
        cy = top * .56; fb = Frame(Vector((0, c.y, cy)), fr.R, Z3, fw); a_, b_ = top * .3, top * .47
        for layer, (sc, o_) in enumerate(((1.0, gold), (.86, accent))):
            pts = []; n = 44
            for k in range(n):
                a = TAU * k / n; tip = 1.0 + (.12 if k % 2 else 0) + .16 * max(0, math.sin(a)) ** 6
                pts.append((math.cos(a) * a_ * sc * tip, math.sin(a) * b_ * sc * tip))
            plate(o_, pts, Frame(fb.org + fw * (.012 * layer), fb.R, fb.U, fw), th)
    elif kind == 'leaf':         # the fig leaf: a heart with a long drip tip
        pts = []; n = 30
        for k in range(n):
            a = TAU * k / n + math.radians(90); s = math.sin(a); cx = math.cos(a)
            rr = r * (1.05 + .25 * max(0, s) ** 3 * (1 if abs(cx) < .35 else 0) - .12 * max(0, -s))
            pts.append((cx * rr * 1.05, s * rr + r * .12))
        plate(gold, pts, fr, th); plate(accent, [(x * .78, y * .78 + r * .02) for x, y in pts], Frame(c + fw * .012, fr.R, fr.U, fw), th)
        box(gold, Frame(c + fw * .022, fr.R, fr.U, fw), -.006, .006, -r * .7, r * .95, -.004, .004)
    elif kind == 'prism':        # light split: a hexagram of two triangles in a hexagon, turned against each other
        tri = lambda ph: Frame(c, fr.R * math.cos(ph) + fr.U * math.sin(ph), fr.U * math.cos(ph) - fr.R * math.sin(ph), fw)
        annulus(gold, tri(math.radians(90)), r * 1.25, r * 1.45, 3, th)
        annulus(accent, Frame(c + fw * .012, tri(math.radians(-90)).R, tri(math.radians(-90)).U, fw), r * 1.25, r * 1.45, 3, th)
        annulus(gold, tri(0), r * .82, r * .92, 6, th)
        annulus(accent, Frame(c + fw * .02, fr.R, fr.U, fw), r * .5, r * .56, 12, th)
    elif kind == 'moon':         # the crescent holding the head, rings of sleep round it
        pts = [(math.cos(a) * r * 1.2, math.sin(a) * r * 1.2) for a in [math.radians(200 + 140 * k / 14) for k in range(15)]]
        pts += [(math.cos(a) * r * 1.05, math.sin(a) * r * 1.05 + r * .42) for a in [math.radians(338 - 136 * k / 14) for k in range(15)]]
        plate(gold, pts, fr, th)
        for i, rr in enumerate((1.5, 1.72, 1.94)): annulus(accent if i % 2 == 0 else gold, Frame(c - fw * .01 * i, fr.R, fr.U, fw), r * rr, r * (rr + .07), 28, th)
    elif kind == 'bolt':         # the storm: a ring of chevrons, four bolts through it
        annulus(gold, fr, lambda k: r * (.92 if k % 2 else 1.08), lambda k: r * (1.1 if k % 2 else 1.26), 24, th)
        for k in range(4):
            a = TAU * k / 4 + TAU / 8
            e = Frame(c + fw * .012, fr.R * -math.sin(a) + fr.U * math.cos(a), fr.R * math.cos(a) + fr.U * math.sin(a), fw)
            plate(accent, [(-.03, r * .6), (.025, r * 1.0), (-.045, r * 1.08), (.03, r * 1.7), (.015, r * 1.16), (.085, r * 1.08), (.03, r * .6)], e, th)
    elif kind == 'petals':       # the lily opened behind the head
        annulus(gold, fr, r * .55, r * .68, 20, th)
        for k in range(12):
            a = TAU * k / 12; o = fr.R * math.cos(a) + fr.U * math.sin(a)
            e = Frame(c + o * r * .66 + fw * (.006 if k % 2 else 0), fr.R * -math.sin(a) + fr.U * math.cos(a), o, fw)
            plate(accent if k % 2 else gold, [(-.045, 0), (-.07, r * .4), (0, r * .78), (.07, r * .4), (.045, 0)], e, th)

def tablets_ring(hf, J, gold):
    """the chronicle: tablets hung in the air round the head"""
    F = J['F']; fw = Vector((0, F, 0)); H = hf['H']; c = hf['O'] + hf['U'] * (.6 * H); c.x = 0
    for k in range(9):
        a = math.radians(-112 + 224 * k / 8); o = c + X3 * (math.sin(a) * H * 2.35) + Z3 * (math.cos(a) * H * 2.35 + H * .1) - fw * (H * .35)
        e = Frame(o, X3 * math.cos(a * .5) + Z3 * -math.sin(a * .5) * (1 if True else 1), Z3 * math.cos(a * .5) + X3 * math.sin(a * .5), fw)
        box(gold, e, -.04, .04, -.055, .055, -.012, .012)

def held(kind, p, J, gold, accent, ground):
    """an attribute over (or between) the hands at p"""
    F = J['F']; fw = Vector((0, F, 0))
    if kind == 'mirror':         # the heliograph's glass
        o = p + Z3 * .2; lathe(gold, p - Z3 * .06, Z3, X3 * .012, Y3 * .012, [(1, 0), (1, .14)], 6)
        fr = Frame(o, X3, Z3, fw); annulus(gold, fr, .085, .12, 14, .02); annulus(accent, fr, 0, .085, 14, .008)
    elif kind == 'flame':
        lathe(gold, p - Z3 * .05, Z3, X3 * .03, Y3 * .03, [(.6, 0), (1, .1), (1.5, .13), (1.5, .15)], 8)
        for i, (o_, sc) in enumerate(((accent, 1.0), (gold, .6))):
            lathe(o_, p + Z3 * .15, Z3, X3 * .07 * sc, Y3 * .07 * sc, [(.5, 0), (1, .05), (.7, .12), (.25, .2), (.02, .3 * (1 if i == 0 else .7))], 5, i * .6)
    elif kind == 'wheel':        # the prayer wheel: a drum on a staff, turned as it is carried
        lathe(gold, p - Z3 * .12, Z3, X3 * .011, Y3 * .011, [(1, 0), (1, .42)], 6)
        lathe(accent, p + Z3 * .12, Z3, X3 * .055, Y3 * .055, [(.85, 0), (1, .015), (1, .105), (.85, .12)], 10)
        lathe(gold, p + Z3 * .3, Z3, X3 * .02, Y3 * .02, [(.4, 0), (1, .02), (.1, .06)], 6)
    elif kind == 'tablet':
        box(gold, Frame(p + Z3 * .035, X3, fw, Z3), -.07, .07, -.1, .1, 0, .028)
    elif kind == 'bowl':
        lathe(accent, p + Z3 * .02, Z3, X3 * .062, Y3 * .062, [(.45, 0), (.5, .008), (.95, .05), (1, .058), (.86, .058), (.8, .05)], 12)
    elif kind == 'prism':        # the glass that splits the light
        lathe(accent, p - Z3 * .2, Z3, X3 * .075, Y3 * .075, [(.02, 0), (1, .12), (1, .34), (.02, .5)], 3, math.radians(90))
        lathe(gold, p - Z3 * .2, Z3, X3 * .03, Y3 * .03, [(.02, .04), (1, .14), (1, .32), (.02, .46)], 3, math.radians(-90))
    elif kind in ('lotus', 'lily'):
        n, L, lift = (8, .085, 38) if kind == 'lotus' else (6, .13, 62)
        if kind == 'lily': lathe(gold, p - Z3 * .08, Z3, X3 * .008, Y3 * .008, [(1, 0), (1, .22)], 5)
        b = p + Z3 * (.035 if kind == 'lotus' else .14)
        for ring, (sc, o_) in enumerate(((1.0, accent), (.6, gold))):
            for k in range(n):
                a = TAU * (k + .5 * ring) / n; o = Vector((math.cos(a), math.sin(a), 0))
                petal(o_, b + o * .012, o, Z3, .05 * sc + .012, L * sc, math.radians(lift + 22 * ring), .008)
    elif kind == 'jar':          # the physic jar
        lathe(accent, p + Z3 * .05, Z3, X3 * .055, Y3 * .055, [(.5, 0), (1, .04), (1.05, .1), (.6, .15), (.45, .17), (.6, .19)], 8)
        lathe(gold, p + Z3 * .24, Z3, X3 * .035, Y3 * .035, [(1, 0), (.9, .015), (.2, .045)], 8)
    elif kind == 'sword':        # kept, not drawn: point down on the throne, the hands on the pommel
        fr = Frame(Vector((p.x, p.y + F * .05, 0)), X3, Z3, fw); z1 = p.z - .03
        plate(gold, [(-.03, ground + .1), (0, ground), (.03, ground + .1), (.035, z1 - .22), (-.035, z1 - .22)], fr, .012)
        box(accent, fr, -.13, .13, z1 - .22, z1 - .19, -.02, .02); box(gold, fr, -.016, .016, z1 - .19, z1 + .04, -.016, .016)
        lathe(gold, fr.at(0, z1 + .04), Z3, X3 * .03, Y3 * .03, [(.3, 0), (1, .025), (.3, .05)], 6)
    elif kind == 'bow':          # unstrung law: the bow held up
        fr = Frame(p + Z3 * .05, fw, Z3, X3); pts = []
        for k in range(13): a = math.radians(-70 + 140 * k / 12); pts.append((math.cos(a) * .2 - .12, math.sin(a) * .42))
        plate(gold, pts + [(x - .022, y * .96) for x, y in reversed(pts)], fr, .016)
        box(accent, fr, pts[0][0] - .012, pts[0][0] - .006, pts[0][1], pts[-1][1], -.003, .003)
    elif kind == 'bolt':         # the thunderbolt
        fr = Frame(p + Z3 * .04, X3, Z3, fw)
        plate(accent, [(-.03, -.12), (.02, .1), (-.04, .13), (.03, .42), (.015, .17), (.075, .13), (.03, -.12)], fr, .02)

def eye(out_gold, out_acc, o, R, U, N, s):
    fr = Frame(o + N * .004, R, U, N)
    plate(out_gold, [(-s, 0), (-s * .4, s * .45), (s * .4, s * .45), (s, 0), (s * .4, -s * .45), (-s * .4, -s * .45)], fr, .008)
    annulus(out_acc, Frame(o + N * .01, R, U, N), 0, s * .32, 8, .008)

# ---------------------------------------------------------------- one statue
def leg_split(reg, bm, names):
    dl = bm.verts.layers.deform.active
    for v in bm.verts:
        if reg[v.index] != 'body': continue
        w = sum(wt for gi, wt in v[dl].items() if names[gi].startswith(('upperleg', 'lowerleg', 'foot', 'toe')))
        if w > .5: reg[v.index] = 'leg'

def right_of(J): return 'L' if (J['upperarm01.L'].x > 0) == (J['F'] > 0) else 'R'

def pieces_inside(rb):
    """make_statue.py's strict test: inside one closed convex piece of the robe"""
    rb.normal_update(); rb.verts.index_update(); out = []
    for f in rb.faces: f.tag = False
    for f in rb.faces:
        if f.tag: continue
        stack, part = [f], []; f.tag = True
        while stack:
            g = stack.pop(); part.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if not h.tag: h.tag = True; stack.append(h)
        c = sum((v.co for g in part for v in g.verts), Vector()) / sum(len(g.verts) for g in part)
        pl = []
        for g in part:
            gc = g.calc_center_median(); n = g.normal.copy()
            pl.append((gc, -n if (gc - c).dot(n) < 0 else n))
        out.append(pl)
    return lambda co: any(all((co - gc).dot(n) < 0 for gc, n in P) for P in out)

def build(o):
    global POSE_HOOK
    clear(); seated = bool(o.get('seated')); POSE_HOOK = lotus_seat if seated else None
    rb, gold, accent, stone = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()
    extra_hands, Js = [], {}
    for i in range(len(o['arms']) - 1, -1, -1):            # the body's own pair last: its joints stay in JOINTS
        me, names, F, neck, hip = body(o['person'], o['arms'][i])
        bm = bmesh.new(); bm.from_mesh(me); bpy.data.meshes.remove(me)
        reg = regions(bm, names); Js[i] = dict(JOINTS)
        if i:
            deco_robe(rb, bm, reg, arm_of(bm, names), hip, parts=('sleeves',))
            extra_hands += [[v.co.copy() for v in f.verts] for f in bm.faces if any(reg[v.index] == 'hand' for v in f.verts)]
            bm.free()
    J = Js[0]; seat = None
    if seated:
        leg_split(reg, bm, names); legs = [v.co.copy() for v in bm.verts if reg[v.index] == 'leg']
        seat = min(c.z for c in legs)
    hf = head_frame(bm, F); bvh = BVHTree.FromBMesh(bm)
    deco_robe(rb, bm, reg, arm_of(bm, names), hip, seat=seat)
    D = dict(DECO)
    if seated:                    # the lap: the crossed legs under one drape, cut in planes
        cm = sum(legs, Vector()) / len(legs); hb = bmesh.new()
        for c in legs[::3]: hb.verts.new(cm + (c - cm) * 1.12 + Vector((0, 0, .02)))
        for x, y in D['rings'][0][1]: hb.verts.new((x, y, seat)); hb.verts.new((x, y, seat + .14))
        r = bmesh.ops.convex_hull(hb, input=hb.verts)
        bmesh.ops.delete(hb, geom=[v for v in hb.verts if not v.link_faces], context='VERTS')
        for v in hb.verts: v.co.z = max(v.co.z, seat)
        bmesh.ops.dissolve_limit(hb, angle_limit=math.radians(16), verts=hb.verts, edges=hb.edges)
        vm = {v: rb.verts.new(v.co) for v in hb.verts}
        for f in hb.faces: rb.faces.new([vm[v] for v in f.verts])
        hb.free()
    # more faces than one: the head's own, copied and turned to look left and right
    if o.get('faces', 1) > 1:
        hs = {v for v in bm.verts if (v.co - hf['O']).dot(hf['U']) > .0 and (v.co - J['head0']).length < .3}
        fs = [f for f in bm.faces if all(v in hs for v in f.verts)]
        S = hf['seat']; C = hf['O'] + hf['U'] * (.5 * hf['H']) + hf['Fw'] * ((S['zf'] + S['zb']) / 2 * hf['H'])
        for sg in (-1, 1):
            d = bmesh.ops.duplicate(bm, geom=fs)['geom']; dv = [g for g in d if isinstance(g, bmesh.types.BMVert)]
            bmesh.ops.scale(bm, vec=(.94, .94, .94), space=Matrix.Translation(-C), verts=dv)
            bmesh.ops.rotate(bm, cent=C, matrix=Matrix.Rotation(sg * math.radians(98), 3, hf['U']), verts=dv)
            side = (Matrix.Rotation(sg * math.radians(98), 3, hf['U']) @ hf['Fw'])
            bmesh.ops.translate(bm, vec=side * .03, verts=dv)
    inside = pieces_inside(rb)
    gone = [f for f in bm.faces if all(inside(v.co) for v in f.verts)]
    bmesh.ops.delete(bm, geom=gone, context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    for tri in extra_hands: bm.faces.new([bm.verts.new(c) for c in tri])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    sme = bpy.data.meshes.new('skin'); bm.to_mesh(sme); bm.free()
    so = bpy.data.objects.new('skin', sme); bpy.context.collection.objects.link(so); bpy.context.view_layer.objects.active = so
    n0 = sum(len(p.vertices) - 2 for p in sme.polygons); budget = 4200 + 900 * (len(o['arms']) - 1) + 1400 * (o.get('faces', 1) - 1)
    m = so.modifiers.new('d', 'DECIMATE'); m.ratio = min(1.0, budget / max(1, n0)); bpy.ops.object.modifier_apply(modifier='d')
    m = so.modifiers.new('p', 'DECIMATE'); m.decimate_type = 'DISSOLVE'; m.angle_limit = PLANAR; bpy.ops.object.modifier_apply(modifier='p')
    # the dress: a stepped gold collar on the mantle's ledge, a sash in the Order's colour
    cc = (0.0, sum(q[1] for q in D['col']) / len(D['col'])); sc = lambda ring, f: [(cc[0] + (x - cc[0]) * f, cc[1] + (y - cc[1]) * f) for x, y in ring]
    z = D['sh'] + .045; mid = [((a[0] + b[0] * 3) / 4, (a[1] + b[1] * 3) / 4) for a, b in zip(D['col'], D['mant'])]
    loft(gold, [[(x, y, z - .004) for x, y in mid], [(x, y, z + .012) for x, y in mid], [(x, y, z + .03) for x, y in sc(D['col'], 1.12)]])
    wz = [r for r in D['rings'] if r[0] > (seat if seated else hip) + .02][0]
    loft(accent, [[(x, y, wz[0] - .05) for x, y in sc(wz[1], 1.05)], [(x, y, wz[0] + .03) for x, y in sc(wz[1], 1.05)]])
    loft(gold, [[(x, y, wz[0] - .012) for x, y in sc(wz[1], 1.08)], [(x, y, wz[0] + .0) for x, y in sc(wz[1], 1.08)]])
    # the head: crown, third eye; the halo; the hands' attributes and eyes
    if o.get('crown'): crown(o['crown'], hf, gold, accent, bvh)
    P = head_point(hf)
    if o.get('third_eye'):
        hit = bvh.ray_cast(P(0, .7, 0), hf['Fw'], .3)
        if hit[0] is not None: eye(gold, accent, hit[0], hf['U'] * -1, hf['X'], hf['Fw'], .034)       # upright on the brow
    top = P(0, 1, 0).z
    halo(o['halo'], hf, J, gold, accent, top + (0 if not seated else 0))
    if o.get('tablets'): tablets_ring(hf, J, gold)
    ground = seat + .035 if seated else 0.0          # the lap sunk a little into the throne
    for (i, side), kind in o.get('held', {}).items():
        Ji = Js[i]; r = right_of(Ji); l = 'R' if r == 'L' else 'L'
        p = (Ji['palm.L'] + Ji['palm.R']) / 2 if side == 'both' else Ji['palm.' + (r if side == 'right' else l)]
        held(kind, p.copy(), Ji, gold, accent, ground)
    for i in o.get('palm_eyes', []):
        for s in 'LR':
            p = Js[i]['palm.' + s]; fw = Vector((0, F, 0)); eye(gold, accent, p + fw * .022, X3, Z3, fw, .03)
    # the throne, and everything onto it
    xs = [v.co for v in rb.verts]; cy = sum(c.y for c in xs if c.z < (seat or 0) + .2) / max(1, sum(1 for c in xs if c.z < (seat or 0) + .2))
    r = max(math.hypot(c.x, c.y - cy) for c in xs if c.z < (seat or 0) + .3) + .06
    lotus_throne(stone, gold, Vector((0, cy, ground - BASE_H)), r)
    Tm = (Matrix.Rotation(math.pi, 4, 'Z') if F > 0 else Matrix()) @ Matrix.Translation((0, -cy, BASE_H - ground))
    parts = {}
    for name, b in (('robe', rb), ('gold', gold), ('accent', accent), ('stone', stone)):
        bmesh.ops.recalc_face_normals(b, faces=b.faces); bmesh.ops.triangulate(b, faces=b.faces)
        parts[name] = [round(c, 5) for f in b.faces for v in f.verts for c in (Tm @ v.co)]; b.free()
    bpy.ops.object.modifier_apply(modifier=so.modifiers.new('t', 'TRIANGULATE').name)
    parts['skin'] = [round(c, 5) for p in so.data.polygons for vi in p.vertices for c in (Tm @ so.data.vertices[vi].co)]
    tris = {k: len(v) // 9 for k, v in parts.items()}
    json.dump({'id': o['id'], 'name': o['name'], 'colour': o['colour'], 'parts': parts, 'tris': tris, 'seated': seated,
               'height': max(parts['gold'][2::3] + parts['skin'][2::3]), 'units': 'metres, z up, face -y, the throne\'s foot at z 0'},
              open(os.path.join(OUT, o['id'] + '.json'), 'w', encoding='utf-8'))
    print('PRISMATIC', o['id'], tris, 'total', sum(tris.values()))

for o in ORDERS:
    if ONLY and o['id'] not in ONLY: continue
    build(o)
