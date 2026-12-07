# The Prismatic Orders' statues (settlements/xanadu/statues/STATUES.md): one cult image for each of the eight great
# monasteries of Qiblai (LORE.md 6.13), on the statue pipeline of kits/eternian/heads/make_statue.py (MakeHuman / MPFB2
# bodies posed on the default rig, the Deco robe), with what Xanadu's images take from the Hindu and Buddhist canons
# and from the psychedelic: the lotus seat, more arms and faces than a body has, the snail curls and the crown bump,
# tall tiered crowns, haloes, a lotus throne, the Order's attribute in the hands, eyes where eyes are not.
#   blender -b --factory-startup --python settlements/xanadu/statues/make_prismatic.py -- <out dir> [--only id,id]
# Each statue: <id>.json, {parts: {skin, robe, gold, accent, gem, stone: triangle lists}, colour, ...}: metres, z up, the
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
 dict(id='flashing-eye', gem=(0.02, 0.45, 0.5), name='The Flashing Eye', colour=(.62, .02, .03), person='m45', arms=['x_palms', 'x_raise'],
      crown='mukuta', halo='eyes', third_eye=True, palm_eyes=[0], held={(1, 'right'): 'mirror', (1, 'left'): 'mirror'}),
 dict(id='history-monks', gem=(0.03, 0.08, 0.5), name='The History Monks', colour=(.9, .42, .02), person='m70', seated=True, sash=True, arms=['x_monk'],
      faces=3, crown=None, halo='wheel', tablets=True, held={(0, 'right'): 'wheel', (0, 'left'): 'tablet'}),
 dict(id='beacon', gem=(0.9, 0.88, 0.8), name='The Beacon', colour=(.95, .68, .05), accent=(.8, .16, .02), person='m25', arms=['x_flame'], crown='ushnisha',
      halo='flame', held={(0, 'right'): 'flame'}),
 dict(id='viridian-thought', gem=(0.6, 0.03, 0.05), name='Viridian Thought', colour=(.03, .32, .1), person='w45', seated=True, sash=True, arms=['x_dhyana'],
      crown='curls', halo='leaf', held={(0, 'both'): 'bowl'}),
 dict(id='iridescent', gem=(0.6, 0.03, 0.4), name='The Iridescent Order', colour=(.02, .5, .48), person='w30', arms=['x_between'],
      crown='shards', halo='prism', held={(0, 'both'): 'prism'}),
 dict(id='azure-dream', gem=(0.9, 0.45, 0.04), name='The Azure Dream', colour=(.03, .1, .6), person='w20', seated=True, sash=True, arms=['x_sleep'],
      crown='fan', halo='moon', held={(0, 'both'): 'lotus'}),
 dict(id='violet-storm', gem=(0.8, 0.75, 0.08), name='The Violet Storm', colour=(.25, .03, .5), person='m35', arms=['x_hilt', 'x_raise'],
      crown='mukuta', halo='bolt', held={(0, 'both'): 'sword', (1, 'left'): 'bow', (1, 'right'): 'bolt'}),
 dict(id='white-lily', gem=(0.8, 0.2, 0.32), name='The White Lily', colour=(.85, .85, .8), person='w65', arms=['x_gift', 'x_raise'],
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

def halo(kind, hf, J, gold, accent, gem, top):
    """behind the head, upright whatever the head does, standing on a stem from the shoulders: an enamel field worked
    with rays, set stones and a bead course in a raised gilt rim edged with flame tips, the Order's sign round it;
    flame: behind the whole figure. gem: the stones (the Order's second colour). top: the figure's height"""
    F = J['F']; fw = Vector((0, F, 0)); H = hf['H']; S = hf['seat']
    c = hf['O'] + hf['U'] * (.55 * H) + hf['Fw'] * ((S['zb'] - .3) * H); c.x = 0
    fr = Frame(c, X3 * (1 if F < 0 else -1), Z3, fw); r = 1.45 * H; th = .02
    lay = lambda d: Frame(c + fw * d, fr.R, fr.U, fw)                  # a layer nearer the head
    def spoke(a, d=0.0, rad=0.0):                                      # y along the radius at angle a, from rad out
        e = Frame(c + fw * d, fr.R * -math.sin(a) + fr.U * math.cos(a), fr.R * math.cos(a) + fr.U * math.sin(a), fw)
        e.org = e.at(0, rad); return e
    def stone(e, s, o_=None):                                          # a lozenge stone in a gilt setting
        plate(gold, [(-s * 1.5, 0), (0, s * 2.1), (s * 1.5, 0), (0, -s * 2.1)], e, th * .6)
        plate(o_ or gem, [(-s, 0), (0, s * 1.5), (s, 0), (0, -s * 1.5)], Frame(e.org + fw * .008, e.R, e.U, fw), .012)
    def rays(r0, r1, n, w, d, ph=0.0, o_=None):
        for k in range(n): plate(o_ or gold, [(-w, r0), (0, r1), (w, r0)], spoke(TAU * k / n + ph, d), th * .5)
    def stones(rad, n, s, d, ph=0.0, o_=None):
        for k in range(n): stone(spoke(TAU * k / n + ph, d, rad), s, o_)
    def beads(rad, n, s, d):
        for k in range(n):
            e = spoke(TAU * (k + .5) / n, d, rad); lathe(gold, e.org, fw, e.R * s, e.U * s, [(1, 0), (.15, s)], 4)
    def disc(r1, rim=.1, n=32, nr=16, lap=True):
        annulus(accent, lay(0), 0, r1, n, th * .6)
        annulus(gold, lay(.004), r1, r1 * (1 + rim), n, th * 1.5)
        annulus(gold, lay(.008), r1 * .6, r1 * .65, n, th * .6); annulus(gold, lay(.006), r1 * .79, r1 * .815, n, th * .5)
        rays(r1 * .65, r1 * .79, nr, r1 * .04, .008)
        rays(r1 * .99, r1 * .83, nr, r1 * .035, .008, TAU / nr / 2)
        stones(r1 * .9, nr, r1 * .026, .01)
        beads(r1 * (1 + rim / 2), 24, r1 * .02, .004 + th * .75)
        if lap: rays(r1 * (1 + rim) - .004, r1 * (1 + rim) + r1 * .11, 24, r1 * .07, 0)
    box(gold, fr, -.022, .022, J['shoulder'] - c.z - .02, 0, -th * .6, th * .1)
    if kind == 'eyes':           # a ring of open eyes, rays between them
        disc(r * .8); annulus(gold, lay(0), r * 1.2, r * 1.25, 32, th)
        for k in range(8):
            plate(gold, [(-.014, r * .97), (0, r * 1.2), (.014, r * .97)], spoke(TAU * k / 8), th)
            e = spoke(TAU * k / 8 + TAU / 16, .006, r * 1.225)
            plate(gold, [(-.09, 0), (-.035, .042), (.035, .042), (.09, 0), (.035, -.042), (-.035, -.042)], e, th)
            annulus(accent, Frame(e.org + fw * .011, e.R, e.U, fw), 0, .03, 8, .012); annulus(gem, Frame(e.org + fw * .018, e.R, e.U, fw), 0, .014, 6, .012)
            stone(spoke(TAU * k / 8, .006, r * 1.225), .012)
    elif kind == 'wheel':        # the Broken Wheel: eight spokes, an eighth of the rim gone
        gap = math.radians(22.5); a0, a1 = math.radians(90) + gap, math.radians(90) + TAU - gap
        annulus(gold, fr, r * .98, r * 1.14, 30, th * 1.5, a0, a1); annulus(accent, lay(.004), r * .88, r * .98, 30, th, a0, a1)
        annulus(gold, fr, 0, r * .24, 8, th * 2); annulus(accent, lay(.016), 0, r * .16, 8, th); stone(spoke(0, .024), .016)
        for k in range(8):
            a = TAU * k / 8 + math.radians(90); e = spoke(a)
            plate(gold, [(-.02, r * .2), (-.011, r * (.62 if k == 0 else .92)), (.011, r * (.62 if k == 0 else .92)), (.02, r * .2)], e, th)   # the spoke under the gap, broken
            if k:
                box(gold, e, -.022, .022, r * 1.14, r * 1.26, -th / 2, th / 2); stone(spoke(a, .012, r * 1.06), .014)
                stone(spoke(a, .012, r * .56), .011, accent)
            if k not in (0, 7):
                for j in (1, 2, 3):
                    b = spoke(a + TAU / 8 * j / 4, .012, r * 1.06); lathe(gold, b.org, fw, b.R * .012, b.U * .012, [(1, 0), (.15, .012)], 4)
                stone(spoke(a + TAU / 16, .01, r * .93), .009)
    elif kind == 'flame':        # the flame mandorla, the whole figure in it: band on band, rays, a stone on every tongue
        cy = top * .56; a_, b_ = top * .3, top * .47; n = 44
        fb = lambda d: Frame(Vector((0, c.y, cy)) + fw * d, fr.R, Z3, fw)
        E = lambda a, s: (math.cos(a) * a_ * s, math.sin(a) * b_ * s)
        for layer, (sc, o_) in enumerate(((1.0, gold), (.86, accent), (.7, gold), (.65, accent))):
            pts = []
            for k in range(n):
                a = TAU * k / n; tip = 1.0 + (.12 if k % 2 else 0) + .16 * max(0, math.sin(a)) ** 6
                pts.append(E(a, sc * tip))
            plate(o_, pts, fb(.01 * layer), th)
        for k in range(22):
            a = TAU * (k + .5) / 22; plate(gold, [E(a - .05, .72), E(a, .84), E(a + .05, .72)], fb(.028), th * .5)
            a = TAU * (2 * k + 1) / n; x, y = E(a, 1.0 + .16 * max(0, math.sin(a)) ** 6)
            stone(Frame(fb(.012).at(x, y), fr.R, Z3, fw), .016)
        for k in range(12):
            a = TAU * k / 12; x, y = E(a, .5); stone(Frame(fb(.04).at(x, y), fr.R, Z3, fw), .02)
        annulus(gold, lay(.045), r * .82, r * .92, 32, th); beads(r * .87, 20, .012, .045 + th / 2)
    elif kind == 'leaf':         # the fig leaf: a heart with a long drip tip, veined, dew set between the veins
        pts = []; n = 30
        for k in range(n):
            a = TAU * k / n + math.radians(90); s = math.sin(a); cx = math.cos(a)
            rr = r * (1.05 + .25 * max(0, s) ** 3 * (1 if abs(cx) < .35 else 0) - .12 * max(0, -s))
            pts.append((cx * rr * 1.05, s * rr + r * .12))
        plate(gold, pts, fr, th * 1.5); plate(accent, [(x * .8, y * .8 + r * .02) for x, y in pts], lay(.014), th * .6)
        for k, (x, y) in enumerate(pts):
            if k % 2 == 0: b = lay(.016).at(x * .9, y * .9 + r * .01); lathe(gold, b, fw, fr.R * .011, fr.U * .011, [(1, 0), (.15, .011)], 4)
        box(gold, lay(.022), -.007, .007, -r * .7, r * .95, -.004, .004)
        for y0, L in ((-.35, .62), (.0, .58), (.35, .42)):
            for sg in (-1, 1):
                an = math.radians(52) * sg; e = Frame(lay(.022).at(0, r * y0), fr.R * math.cos(an) - fr.U * math.sin(an), fr.R * math.sin(an) + fr.U * math.cos(an), fw)
                box(gold, e, -.004, .004, 0, r * L, -.004, .004)
                for t in (.45, .85): stone(Frame(e.at(0, r * L * t) + (fr.U * r * .13), fr.R, fr.U, fw), .011 if t > .5 else .014)
        stone(Frame(lay(.03).at(0, r * 1.0), fr.R, fr.U, fw), .018)
    elif kind == 'prism':        # light split: two triangles turned against each other, a hexagon, a stone at each corner
        tri = lambda ph, d: Frame(c + fw * d, fr.R * math.cos(ph) + fr.U * math.sin(ph), fr.U * math.cos(ph) - fr.R * math.sin(ph), fw)
        annulus(gold, tri(math.radians(90), -.024), r * 1.3, r * 1.52, 3, th)
        annulus(accent, tri(math.radians(-90), -.012), r * 1.3, r * 1.52, 3, th)
        disc(r * .72, .08, nr=12, lap=False); annulus(gold, tri(0, .002), r * .98, r * 1.08, 6, th * 1.4)
        rays(r * .78, r * .98, 12, r * .05, 0, 0, accent)
        for k in range(6):
            stone(spoke(TAU * k / 6 - TAU / 4, .014, r * 1.03), .022); stone(spoke(TAU * k / 6 - TAU / 4, -.004, r * 1.42), .016)
            for j in (1, 2): stone(spoke(TAU * (k + j / 3) / 6 - TAU / 4, .014, r * (.94 + .0 * j)), .008, accent)
    elif kind == 'moon':         # the crescent holding the head, rings of sleep round it, stars on the outer ring
        disc(r * .8)
        pts = [(math.cos(a) * r * 1.2, math.sin(a) * r * 1.2) for a in [math.radians(200 + 140 * k / 14) for k in range(15)]]
        pts += [(math.cos(a) * r * 1.05, math.sin(a) * r * 1.05 + r * .42) for a in [math.radians(338 - 136 * k / 14) for k in range(15)]]
        plate(gold, pts, lay(.014), th)
        for k in range(7): stone(spoke(math.radians(210 + 20 * k), .022, r * 1.1), .012 + .006 * (3 - abs(k - 3)) / 3)
        for i, rr in enumerate((1.5, 1.72, 1.94)): annulus(accent if i % 2 == 0 else gold, lay(-.008 * i), r * rr, r * (rr + .07), 36, th)
        beads(r * 1.755, 36, .011, th / 2 - .008)
        for k in range(9):
            e = spoke(math.radians(-80 + 20 * k), .012, r * 1.975); q, t = .05, .014
            plate(gold, [(0, q), (t, t), (q, 0), (t, -t), (0, -q), (-t, -t), (-q, 0), (-t, t)], e, th)
            plate(gem, [(0, t), (t, 0), (0, -t), (-t, 0)], Frame(e.org + fw * .012, e.R, e.U, fw), .012)
            if k < 8: stone(spoke(math.radians(-70 + 20 * k), .006, r * 1.535), .01)
    elif kind == 'bolt':         # the storm: a ring of chevrons, bolts thrown out all round
        disc(r * .8, lap=False)
        annulus(gold, lay(.002), lambda k: r * (1.0 if k % 2 else 1.14), lambda k: r * (1.12 if k % 2 else 1.26), 24, th)
        stones(r * 1.2, 12, .012, .014, TAU / 24)
        for k in range(8):
            g = 1.0 if k % 2 == 0 else .62; y = lambda v: r * (1.34 + (v - 1.3) * g)
            plate(accent, [(-.065 * g, y(1.3)), (.026 * g, y(1.3)), (-.006 * g, y(1.62)), (.052 * g, y(1.62)), (0, y(2.05)),
                           (-.078 * g, y(1.55)), (-.026 * g, y(1.55))], spoke(TAU * k / 8, .012), th)
            plate(gold, [(-.03 * g, y(1.34)), (.008 * g, y(1.34)), (-.012 * g, y(1.58)), (.018 * g, y(1.66)), (0, y(1.9)), (-.04 * g, y(1.58))], spoke(TAU * k / 8, .024), th * .5)
    elif kind == 'petals':       # the lily opened behind the head: two rows of petals, a stone at each petal's foot
        disc(r * .6, .12, nr=12, lap=False)
        for row, (o_, L, w, d) in enumerate(((gold, .95, .06, -.008), (accent, .74, .075, .008))):
            for k in range(12):
                a = TAU * (k + .5 * (1 - row)) / 12; e = spoke(a, d, r * .66)
                plate(o_, [(-w * .6, 0), (-w, r * L * .5), (0, r * L), (w, r * L * .5), (w * .6, 0)], e, th)
                if row: plate(gold, [(-.006, r * .08), (0, r * L * .8), (.006, r * .08)], spoke(a, d + .012, r * .66), th * .4); stone(spoke(a, d + .014, r * .74), .011)
                else: stone(spoke(a, d + .012, r * 1.5), .01)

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
        lathe(gold, p - Z3 * .14, Z3, X3 * .016, Y3 * .016, [(.6, 0), (1, .02), (1, .2), (2.2, .24), (4.6, .3), (4.8, .33), (4.2, .33)], 8)
        for i, (o_, sc) in enumerate(((accent, 1.0), (gold, .55))):
            lathe(o_, p + Z3 * .17, Z3, X3 * .07 * sc, Y3 * .07 * sc, [(.7, 0), (1, .05), (.75, .13), (.3, .22), (.02, .36 * (1 if i == 0 else .75))], 5, i * .6)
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
        plate(accent, [(-.05, -.12), (.02, -.12), (-.005, .12), (.04, .12), (0, .44), (-.06, .07), (-.02, .07)], fr, .02)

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
    rb, gold, accent, stone, gem = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()
    extra_hands, Js, BV = [], {}, {}; bare = o.get('bare', True)
    for i in range(len(o['arms']) - 1, -1, -1):            # the body's own pair last: its joints stay in JOINTS
        me, names, F, neck, hip = body(o['person'], o['arms'][i])
        bm = bmesh.new(); bm.from_mesh(me); bpy.data.meshes.remove(me)
        reg = regions(bm, names); Js[i] = dict(JOINTS); BV[i] = BVHTree.FromBMesh(bm)
        if i:
            if bare: extra_hands += [[v.co.copy() for v in f.verts] for f in bm.faces if all(reg[v.index] != 'body' for v in f.verts)]
            else:
                deco_robe(rb, bm, reg, arm_of(bm, names), hip, parts=('sleeves',))
                extra_hands += [[v.co.copy() for v in f.verts] for f in bm.faces if any(reg[v.index] == 'hand' for v in f.verts)]
            bm.free()
    J = Js[0]; seat = None
    if seated:
        leg_split(reg, bm, names); legs = [v.co.copy() for v in bm.verts if reg[v.index] == 'leg']
        seat = min(c.z for c in legs); legv = [v for v in bm.verts if reg[v.index] == 'leg']
    hf = head_frame(bm, F); bvh = BVHTree.FromBMesh(bm)
    deco_robe(rb, bm, reg, arm_of(bm, names), hip, seat=seat, parts=('column',) if bare else ('column', 'sleeves'), bare=bare)
    D = dict(DECO)
    if seated: bmesh.ops.delete(bm, geom=legv, context='VERTS')          # the lap covers them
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
    n0 = sum(len(p.vertices) - 2 for p in sme.polygons); budget = (5200 if bare else 4200) + (1500 if bare else 900) * (len(o['arms']) - 1) + 1400 * (o.get('faces', 1) - 1)
    m = so.modifiers.new('d', 'DECIMATE'); m.ratio = min(1.0, budget / max(1, n0)); bpy.ops.object.modifier_apply(modifier='d')
    m = so.modifiers.new('p', 'DECIMATE'); m.decimate_type = 'DISSOLVE'; m.angle_limit = PLANAR; bpy.ops.object.modifier_apply(modifier='p')
    # the dress: a stepped gold collar on the mantle's ledge, a sash in the Order's colour
    cc = (0.0, sum(q[1] for q in D['col']) / len(D['col'])); sc = lambda ring, f: [(cc[0] + (x - cc[0]) * f, cc[1] + (y - cc[1]) * f) for x, y in ring]
    z = D['sh'] + .045; mid = [((a[0] + b[0] * 3) / 4, (a[1] + b[1] * 3) / 4) for a, b in zip(D['col'], D['mant'])]
    if not bare: loft(gold, [[(x, y, z - .004) for x, y in mid], [(x, y, z + .012) for x, y in mid], [(x, y, z + .03) for x, y in sc(D['col'], 1.12)]])
    else:                         # bare shoulders: a broad gilt collar laid on them, a pendant, a gilt edge to the robe, a ring on each arm and wrist
        P0 = Vector((0, cc[1], D['sh'] - .06))                     # from inside the chest out through the shoulders
        def drape(ring, z, lift):
            o_ = []
            for x, y in ring:
                d = (Vector((x, y, z)) - P0).normalized(); h = bvh.ray_cast(P0, d, .6)
                o_.append((h[0] if h[0] is not None else Vector((x, y, z))) + d * lift)
            return o_
        mix = lambda A, B, t: [(a[0] * (1 - t) + b[0] * t, a[1] * (1 - t) + b[1] * t) for a, b in zip(A, B)]
        c0, c2 = sc(D['col'], 1.3), sc(D['mant'], 1.0); zc = lambda t: D['nk'] + .03 + (D['sh'] + .03 - D['nk'] - .03) * t + .03 * math.sin(math.pi * t)
        cr = lambda t, lift: drape(mix(c0, c2, t), zc(t), lift)
        loft(gold, [cr(1, -.012), cr(1, .012), cr(.5, .014), cr(0, .014), cr(0, -.012)], False, False)
        loft(accent, [cr(.68, .008), cr(.68, .02), cr(.38, .02), cr(.38, .008)], False, False)
        h = bvh.ray_cast(Vector((0, cc[1] + F * .5, D['sh'] - .075)), Vector((0, -F, 0)), 1.0)
        if h[0] is not None: eye(gold, accent, h[0], X3, Z3, Vector((0, F, 0)), .045)
        bt = D['rings'][-1][1]; bc = sum(q[1] for q in bt) / len(bt); bs = [(x * 1.035, bc + (y - bc) * 1.035) for x, y in bt]
        loft(gold, [[(x, y, D['btop'] - .045) for x, y in bs], [(x, y, D['btop'] + .006) for x, y in bs]])
        for i, Ji in Js.items():
            for s in 'LR':
                a, e, b = Ji['upperarm01.' + s], Ji['lowerarm01.' + s], Ji['wrist.' + s]
                for org, d, wd in ((a + (e - a) * .5, (e - a).normalized(), .05), (b - (b - e).normalized() * .07, (b - e).normalized(), .035)):
                    u = d.cross(Z3); u = u.normalized() if u.length > .2 else d.cross(X3).normalized(); w = d.cross(u); rr = []
                    for k in range(8):
                        h = BV[i].ray_cast(org, u * math.cos(TAU * k / 8) + w * math.sin(TAU * k / 8), .12)
                        if h[0] is not None: rr.append(h[3])
                    rad = (sorted(rr)[len(rr) // 2] * 1.12 if rr else .045) + .006
                    lathe(gold, org, d, u * rad, w * rad, [(.98, 0), (1.1, .008), (1.1, wd - .008), (.98, wd)], 8)
    if bare and o.get('sash'):    # the monk's cloth: over one shoulder, tucked into the robe under the other arm
        S_ = Vector((.11, cc[1], D['sh'] + .06)); Q = Vector((-.17, cc[1], D['btop'] - .03))
        dA = (S_ - Q).normalized(); nn = dA.cross(Y3).normalized(); C = (S_ + Q) / 2; secs = []
        for k in range(17):
            t = math.radians(-125 + 250 * k / 16); dl = dA * math.cos(t) + Y3 * math.sin(t); h = bvh.ray_cast(C, dl, .6)
            if h[0] is not None: secs.append([h[0] - nn * .065 - dl * .025, h[0] + nn * .065 - dl * .025, h[0] + nn * .065 + dl * .016, h[0] - nn * .065 + dl * .016])
        if len(secs) > 2: loft(rb, secs)
    wz = [r for r in D['rings'] if r[0] > (seat if seated else hip) + .02][0]
    loft(accent, [[(x, y, wz[0] - .05) for x, y in sc(wz[1], 1.05)], [(x, y, wz[0] + .03) for x, y in sc(wz[1], 1.05)]])
    loft(gold, [[(x, y, wz[0] - .012) for x, y in sc(wz[1], 1.08)], [(x, y, wz[0] + .0) for x, y in sc(wz[1], 1.08)]])
    if not seated:               # a hem in the Order's colour edged gilt; a gilt panel down the front on an enamel ground
        z0, r0 = D['rings'][0]; hc = (sum(q[0] for q in r0) / len(r0), sum(q[1] for q in r0) / len(r0))
        hs_ = lambda f: [(hc[0] + (x - hc[0]) * f, hc[1] + (y - hc[1]) * f) for x, y in r0]
        loft(accent, [[(x, y, z0) for x, y in hs_(1.035)], [(x, y, z0 + .09) for x, y in hs_(1.035)]])
        loft(gold, [[(x, y, z0 + .09) for x, y in hs_(1.045)], [(x, y, z0 + .11) for x, y in hs_(1.045)]])
        low = [r for r in D['rings'] if r[0] < wz[0] - .06] + [(wz[0] - .05, wz[1])]
        for w_, off, o_, zz in ((.11, .008, accent, .11), (.055, .018, gold, .13)):
            sec = []
            for z, ring in low:
                fy = max(q[1] * F for q in ring if abs(q[0]) < .2)
                sec.append([(-w_, (fy - .04) * F, max(z, zz)), (w_, (fy - .04) * F, max(z, zz)), (w_, (fy + off) * F, max(z, zz)), (-w_, (fy + off) * F, max(z, zz))])
            loft(o_, sec)
    # the head: crown, third eye; the halo; the hands' attributes and eyes
    if o.get('crown'): crown(o['crown'], hf, gold, accent, bvh)
    P = head_point(hf)
    if o.get('third_eye'):
        hit = bvh.ray_cast(P(0, .7, 0), hf['Fw'], .3)
        if hit[0] is not None: eye(gold, accent, hit[0], hf['U'] * -1, hf['X'], hf['Fw'], .034)       # upright on the brow
    top = P(0, 1, 0).z
    halo(o['halo'], hf, J, gold, accent, gem, top)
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
    for name, b in (('robe', rb), ('gold', gold), ('accent', accent), ('stone', stone), ('gem', gem)):
        bmesh.ops.recalc_face_normals(b, faces=b.faces); bmesh.ops.triangulate(b, faces=b.faces)
        parts[name] = [round(c, 5) for f in b.faces for v in f.verts for c in (Tm @ v.co)]; b.free()
    bpy.ops.object.modifier_apply(modifier=so.modifiers.new('t', 'TRIANGULATE').name)
    parts['skin'] = [round(c, 5) for p in so.data.polygons for vi in p.vertices for c in (Tm @ so.data.vertices[vi].co)]
    tris = {k: len(v) // 9 for k, v in parts.items()}
    json.dump({'id': o['id'], 'name': o['name'], 'colour': o['colour'], 'accent': o.get('accent', o['colour']), 'gem': o['gem'], 'parts': parts, 'tris': tris, 'seated': seated,
               'height': max(parts['gold'][2::3] + parts['skin'][2::3]), 'units': 'metres, z up, face -y, the throne\'s foot at z 0'},
              open(os.path.join(OUT, o['id'] + '.json'), 'w', encoding='utf-8'))
    print('PRISMATIC', o['id'], tris, 'total', sum(tris.values()))

for o in ORDERS:
    if ONLY and o['id'] not in ONLY: continue
    build(o)
