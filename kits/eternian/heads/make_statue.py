# Statues from MPFB2 (MakeHuman) bodies (HEADS.md, "Statues"): a cast person (make_head.py's CAST) posed on the default
# rig, eyes closed, dressed in a robe that is meant to be blocky: the body's volume below the neck, inflated (wider at
# the sleeves), with a skirt fused from the hips to a flared hem, sampled on a grid and written as its boundary faces,
# coplanar faces merged. The head, neck and hands stay the body's own (decimated, the planar pass); everything the robe
# hides is cut away. A stepped plinth under it. Written in metres, feet on the plinth's top at z = plinth height.
#   blender -b --factory-startup --python kits/eternian/heads/make_statue.py -- <out dir> [--only m45-stand,...] [--style deco]
# Each statue: <key>-<pose>-<style>.json ({pos, parts: {body, robe, plinth}: triangle counts}) and .glb.
import bpy, bmesh, addon_utils, os, sys, json, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
addon_utils.enable('bl_ext.user_default.mpfb', default_set=True)
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService
from bl_ext.user_default.mpfb.services.locationservice import LocationService

HERE = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(HERE, 'make_head.py'), encoding='utf-8').read()     # the cast's people, from the head script
exec(_src[_src.index('def _sym'):_src.index('def close_mouth')])
args = sys.argv[sys.argv.index('--') + 1:]
OUT = args[0]; os.makedirs(OUT, exist_ok=True)
ONLY_STYLE = args[args.index('--style') + 1] if '--style' in args else None
ONLY = set(args[args.index('--only') + 1].split(',')) if '--only' in args else None
TD = LocationService.get_mpfb_data('targets')
LID = 0.55
# the outfit's grid: 'blocks' cubes; 'slabs' flat in plan and tall in z, so the robe reads as stacked courses
STYLES = {'blocks': (0.035, 0.035), 'slabs': (0.026, 0.07)}
T_BODY, T_ARM = 0.022, 0.042          # how far the robe stands off the torso and legs, and the sleeves off the arms
FLARE = 0.09                          # the hem's flare beyond the hips' section, metres
BODY_TRIS = 4200                      # the visible body (head, neck, hands) after the cut, before the planar pass
PLANAR = math.radians(25)
STATUES = [('m45', 'stand', 'blocks'), ('w30', 'fold', 'blocks'), ('m70', 'offer', 'slabs'),
           ('w45', 'fold', 'slabs'), ('m25', 'stand', 'slabs'), ('w65', 'offer', 'blocks')]
# 'deco': the robe as a few large panes, not a grid: a column of K-sided rings fitted round the body at the hem, knee,
# hip, waist, chest and shoulder (each side's plane set by the farthest point of the body near that level), lofted
# straight; pleats fan out from the hip (alternate corners pushed out, deeper toward the hem); a stepped collar; each
# arm a prism of KS sides, the cuff flared. The planes keep fixed directions, as a carver's would.
DECO = [(k, kind, 'deco') for k, kind, _ in STATUES]
STATUES += DECO
K, KS = 24, 8
PLEAT = 0.10                          # the pleats' depth at the hem
CUFF = 1.25                           # the sleeve's flare at the cuff
HAND = ('wrist', 'finger', 'metacarpal')
ARM = ('upperarm', 'lowerarm')

def clear():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)

def evaluated(o, keep=False):
    dep = bpy.context.evaluated_depsgraph_get()
    return bpy.data.meshes.new_from_object(o.evaluated_get(dep), preserve_all_data_layers=keep, depsgraph=dep)

def aim(rig, name, d):
    """turn a pose bone (about its head) so it points along d (world)"""
    pb = rig.pose.bones[name]; M = pb.matrix.copy(); h = M.translation
    dl = (rig.matrix_world.inverted().to_3x3() @ d).normalized()
    q = (M.to_3x3() @ Vector((0, 1, 0))).normalized().rotation_difference(dl)
    pb.matrix = Matrix.Translation(h) @ q.to_matrix().to_4x4() @ Matrix.Translation(-h) @ M
    bpy.context.view_layer.update()

def pose(rig, kind, F):
    """F: the way the face looks along y. Arms down at the sides; folded at the waist; held out to offer"""
    for s, sx in (('L', 1), ('R', -1)):
        if rig.data.bones['upperarm01.' + s].head_local.x * sx < 0: sx = -sx     # the rig's L is the body's +x or -x
        up, lo = {'stand': ((.13 * sx, .03 * F, -1), (.06 * sx, .12 * F, -1)),
                  'fold': ((.2 * sx, .3 * F, -1), (-.8 * sx, .62 * F, .12)),
                  'offer': ((.12 * sx, .42 * F, -1), (-.12 * sx, 1 * F, .3))}[kind]
        for b in ('upperarm01', 'upperarm02'): aim(rig, b + '.' + s, Vector(up))
        for b in ('lowerarm01', 'lowerarm02', 'wrist'): aim(rig, b + '.' + s, Vector(lo))
        curl(rig, s, {'stand': .75, 'fold': 1.0, 'offer': .45}[kind])

CURL = (.55, .75, .5)                 # radians per finger joint at amount 1 (base, middle, tip)

def curl(rig, s, amount):
    """bend the fingers toward the palm (MPFB's rest hand is splayed flat, which reads as spidery in stone). The palm
    is the side of the hand's plane the thumb lies on; each finger takes the bend that moves its tip that way"""
    W = rig.matrix_world; P = rig.pose.bones
    at = lambda n, tail=False: W @ (P[n].tail if tail else P[n].head)
    wr = at('wrist.' + s)
    n = (at('finger2-1.' + s) - wr).cross(at('finger5-1.' + s) - wr).normalized()
    if (at('finger1-3.' + s, True) - wr).dot(n) < 0: n = -n
    for f in range(2, 6):
        tip = 'finger%d-3.%s' % (f, s); sign = 1.0
        b0 = P['finger%d-1.%s' % (f, s)]; b0.rotation_mode = 'XYZ'
        t0 = at(tip, True); b0.rotation_euler = (.3, 0, 0); bpy.context.view_layer.update()
        if (at(tip, True) - t0).dot(n) < 0: sign = -1.0
        for j, a in enumerate(CURL):
            pb = P['finger%d-%d.%s' % (f, j + 1, s)]; pb.rotation_mode = 'XYZ'
            pb.rotation_euler = (sign * a * amount * (1 + .08 * (f - 2)), 0, 0)   # the little finger curls most
    bpy.context.view_layer.update()
    t = P['finger1-2.' + s]; t.rotation_mode = 'XYZ'; t0 = at('finger1-3.' + s, True)
    t.rotation_euler = (.3, 0, 0); bpy.context.view_layer.update()
    tgt = at('finger2-1.' + s)                       # the thumb closes toward the index's root
    if (at('finger1-3.' + s, True) - tgt).length > (t0 - tgt).length: t.rotation_euler = (-.3 * amount, 0, 0)
    else: t.rotation_euler = (.3 * amount, 0, 0)
    bpy.context.view_layer.update()

def body(key, kind):
    V = CAST[key]
    macro = TargetService.get_default_macro_info_dict(); macro.update(V['macro']); macro['race'] = dict(V['race'])
    base = HumanService.create_human(mask_helpers=True, detailed_helpers=True, extra_vertex_groups=True,
                                     feet_on_ground=True, scale=0.1, macro_detail_dict=macro)
    for f, w in V['face']:
        p = os.path.join(TD, f + '.target.gz')
        if os.path.exists(p): TargetService.load_target(base, p, weight=w)
    rig = HumanService.add_builtin_rig(base, 'default'); bpy.context.view_layer.update()
    jaw = rig.data.bones['jaw']
    F = 1.0 if (rig.matrix_world @ jaw.tail_local).y > (rig.matrix_world @ jaw.head_local).y else -1.0
    # the lids, as make_head.py closes them: the sign that lowers the lid's vertices
    masks = [m for m in base.modifiers if m.type == 'MASK']
    def lid_z(s):
        g = base.vertex_groups['orbicularis03.' + s]
        ids = [v.index for v in base.data.vertices if any(e.group == g.index and e.weight > .5 for e in v.groups)]
        for m in masks: m.show_viewport = False
        me = evaluated(base); z = sum(me.vertices[i].co.z for i in ids) / max(1, len(ids)); bpy.data.meshes.remove(me)
        for m in masks: m.show_viewport = True
        return z
    for s in 'LR':
        pb = rig.pose.bones['orbicularis03.' + s]; pb.rotation_mode = 'XYZ'
        z0 = lid_z(s); pb.rotation_euler = (LID, 0, 0); bpy.context.view_layer.update()
        if lid_z(s) > z0: pb.rotation_euler = (-LID, 0, 0)
    pose(rig, kind, F)
    W = rig.matrix_world
    neck = (W @ rig.data.bones['neck01'].head_local).z
    hip = (W @ rig.data.bones['upperleg01.L'].head_local).z
    names = [g.name for g in base.vertex_groups]
    global JOINTS                                          # the posed joints (world), for the Deco sleeves
    JOINTS = {n + '.' + s: W @ rig.pose.bones[n + '.' + s].head for n in ('upperarm01', 'lowerarm01', 'wrist') for s in 'LR'}
    JOINTS['neck'] = W @ rig.pose.bones['neck01'].head; JOINTS['F'] = F
    JOINTS['shoulder'] = max((W @ rig.pose.bones['shoulder01.L'].head).z, (W @ rig.pose.bones['upperarm01.L'].head).z)
    me = evaluated(base, keep=True); me.transform(base.matrix_world)
    for o in (base, rig): bpy.data.objects.remove(o)
    return me, names, F, neck, hip

def regions(bm, names):
    """per vertex: 'hand', 'arm' or 'body', from the skin weights"""
    dl = bm.verts.layers.deform.active; out = []
    for v in bm.verts:
        w = {'hand': 0.0, 'arm': 0.0}
        for gi, wt in v[dl].items():
            n = names[gi]
            if n.startswith(HAND): w['hand'] += wt
            elif n.startswith(ARM): w['arm'] += wt
        out.append('hand' if w['hand'] > .5 else 'arm' if w['arm'] > .5 else 'body')
    return out

N6 = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
NH = N6[:4] + [(1, 1, 0), (1, -1, 0), (-1, 1, 0), (-1, -1, 0)]      # in plan only: z steps stay crisp

def dilate(s, n):
    for _ in range(n): s = s | {(i + a, j + b, k + c) for i, j, k in s for a, b, c in NH}
    return s

def erode(s, n):
    for _ in range(n): s = {p for p in s if all((p[0] + a, p[1] + b, p[2] + c) in s for a, b, c in NH)}
    return s

def robe(bm, reg, neck, hip, cell):
    """the occupied cells: (i, j, k) -> True, x = i*sx, y = j*sx, z = k*sz"""
    sx, sz = cell
    bvh = BVHTree.FromBMesh(bm); bm.faces.ensure_lookup_table(); bm.verts.ensure_lookup_table()
    freg = [max((reg[v.index] for v in f.verts), key=('body', 'arm', 'hand').index) for f in bm.faces]
    xs = [v.co.x for v in bm.verts]; ys = [v.co.y for v in bm.verts]
    i0, i1 = int(min(xs) / sx) - 4, int(max(xs) / sx) + 4
    j0, j1 = int(min(ys) / sx) - 4, int(max(ys) / sx) + 4
    kneck = int(neck / sz)
    occ, skirt0 = set(), set()
    for k in range(0, kneck + 1):
        z = (k + .5) * sz
        for i in range(i0, i1 + 1):
            for j in range(j0, j1 + 1):
                p = Vector(((i + .5) * sx, (j + .5) * sx, z))
                loc, nrm, fi, d = bvh.find_nearest(p, T_ARM * 1.5)
                if loc is None: continue
                r = freg[fi]
                if r == 'hand': continue
                inside = (p - loc).dot(nrm) < 0
                if inside or d < (T_ARM if r == 'arm' else T_BODY):
                    occ.add((i, j, k))
                    if r == 'body' and abs(z - hip) < sz: skirt0.add((i, j))
    # the skirt: the hips' section, filled across (rows and columns), dilated toward the hem
    rows = {}
    for i, j in skirt0: rows.setdefault(j, []).append(i)
    fill = {(i, j) for j, r in rows.items() for i in range(min(r), max(r) + 1)}
    cols = {}
    for i, j in fill: cols.setdefault(i, []).append(j)
    fill |= {(i, j) for i, c in cols.items() for j in range(min(c), max(c) + 1)}
    khip = int(hip / sz)
    for k in range(0, khip + 1):
        g = FLARE * max(0.0, 1 - (k + .5) * sz / hip) ** 1.5 / sx          # cells of flare at this level
        for i in range(i0 - 4, i1 + 5):
            for j in range(j0 - 4, j1 + 5):
                if any((i + a, j + b) in fill for a in range(-int(g), int(g) + 1) for b in range(-int(g), int(g) + 1)
                       if a * a + b * b <= g * g + .01):
                    occ.add((i, j, k))
    # mirrored (the body stands on x = 0) and cleaned: a close fills the slots between arm and side and the pits, an
    # open takes off the one-cell spikes, so the blocks read as cut, not as noise
    occ |= {(-i - 1, j, k) for i, j, k in occ}
    occ = erode(dilate(occ, 2), 2)
    occ = dilate(erode(occ, 1), 1)
    # the hands keep their hollow: no cell where a hand is nearer than the robe's stand-off
    for c in list(occ):
        p = Vector(((c[0] + .5) * sx, (c[1] + .5) * sx, (c[2] + .5) * sz))
        loc, nrm, fi, d = bvh.find_nearest(p, sx)
        if loc is not None and freg[fi] == 'hand' and d < sx * .8: occ.discard(c)
    return occ

def cells_mesh(occ, cell, name):
    """the boundary faces of the occupied cells, coplanar faces merged, triangulated"""
    sx, sz = cell; bm = bmesh.new(); vs = {}
    def vert(i, j, k):
        if (i, j, k) not in vs: vs[(i, j, k)] = bm.verts.new((i * sx, j * sx, k * sz))
        return vs[(i, j, k)]
    Q = {(1, 0, 0): [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)], (-1, 0, 0): [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)],
         (0, 1, 0): [(0, 1, 0), (0, 1, 1), (1, 1, 1), (1, 1, 0)], (0, -1, 0): [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)],
         (0, 0, 1): [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)], (0, 0, -1): [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)]}
    for (i, j, k) in occ:
        for d, q in Q.items():
            if (i + d[0], j + d[1], k + d[2]) in occ: continue
            try: bm.faces.new([vert(i + a, j + b, k + c) for a, b, c in q])
            except ValueError: pass
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(1), verts=bm.verts, edges=bm.edges)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    return me

def arm_of(bm, names):
    """per vertex: (segment, side) of the arm bone that holds it most ('upper' | 'lower', 'L' | 'R'), or None"""
    dl = bm.verts.layers.deform.active; out = []
    for v in bm.verts:
        best, bw = None, 0.3
        for gi, wt in v[dl].items():
            n = names[gi]
            if n.startswith(ARM) and wt > bw: best, bw = ('upper' if n.startswith('upper') else 'lower', n[-1]), wt
        out.append(best)
    return out

def support_ring(pts, dirs, pad):
    """the polygon cut by one plane per direction, each through the farthest point plus pad: corners, in order"""
    r = [max(p[0] * c + p[1] * s for p in pts) + pad for c, s in dirs]
    out = []
    for k in range(len(dirs)):
        (c0, s0), (c1, s1) = dirs[k], dirs[(k + 1) % len(dirs)]
        det = c0 * s1 - s0 * c1
        out.append(((r[k] * s1 - r[(k + 1) % len(dirs)] * s0) / det, (c0 * r[(k + 1) % len(dirs)] - c1 * r[k]) / det))
    return out

def loft(bm, rings, cap0=True, cap1=True):
    """rings: lists of 3D corners, the same count each; quads between them, a face across each end"""
    V = [[bm.verts.new(p) for p in ring] for ring in rings]
    n = len(rings[0])
    for a, b in zip(V, V[1:]):
        for k in range(n):
            q = [a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]]
            if len({v.co.to_tuple(5) for v in q}) == 4: bm.faces.new(q)
    if cap0: bm.faces.new(list(reversed(V[0])))
    if cap1: bm.faces.new(V[-1])

def deco_robe(out, bm, reg, arm, hip):
    """the Deco robe as a bmesh: the column, the collar and the sleeves"""
    J = JOINTS; F = J['F']; sh = J['shoulder']; nk = J['neck'].z
    dirs = [(math.cos(2 * math.pi * (k + .5) / K), math.sin(2 * math.pi * (k + .5) / K)) for k in range(K)]
    body = [(v.co.x, v.co.y, v.co.z) for i, v in enumerate(bm.verts) if reg[i] == 'body']
    body += [(-x, y, z) for x, y, z in body]                                 # mirrored: the planes pair up
    def near(z0, z1): return [(x, y) for x, y, z in body if z0 <= z <= z1]
    waist, chest = hip + .3 * (sh - hip), hip + .68 * (sh - hip)
    levels = [hip, waist, chest, sh]
    rings = []
    for i, z in enumerate(levels):
        lo = (levels[i - 1] + z) / 2 if i else z - .08
        hi = (levels[i + 1] + z) / 2 if i + 1 < len(levels) else z
        rings.append((z, support_ring(near(lo, hi), dirs, T_BODY)))
    # the skirt: the hip's ring, grown to cover the legs at the knee and the hem, flared, pleated
    knee = hip * .5
    legs = near(0, hip)
    def skirt(z, grow, pleat):
        rh = support_ring(rings[0][1] + legs if z < hip else rings[0][1], dirs, grow)
        cx = 0.0; cy = sum(p[1] for p in rh) / len(rh)
        out = []
        for k, (x, y) in enumerate(rh):
            dx, dy = x - cx, y - cy; L = math.hypot(dx, dy) or 1
            front = .55 + .45 * max(0.0, (dy * F) / L)                       # deeper in front
            e = pleat * front if k % 2 else 0.0
            out.append((x + dx / L * e, y + dy / L * e))
        return out
    rings = [(0.0, skirt(0, FLARE, PLEAT)), (knee, skirt(knee, FLARE * .45, PLEAT * .6))] + rings
    # the collar: a ledge at the shoulder, a short stepped band round the neck
    neckp = near(nk + .01, nk + .07)
    col = support_ring(neckp, dirs, .012)
    R = [[(x, y, z) for x, y in ring] for z, ring in rings]
    # the mantle: the shoulder ring drawn in toward the collar, so the shoulders slope in two planes
    top = rings[-1][1]; mant = [(x * .62 + cx * .38, y * .62 + cy * .38) for x, y in top for cx, cy in [(0.0, sum(q[1] for q in top) / len(top))]]
    R += [[(x, y, sh + .045) for x, y in mant], [(x, y, sh + .045) for x, y in col], [(x, y, nk + .02) for x, y in col]]
    loft(out, R)
    # the sleeves: a prism per arm bone, sized by the arm's farthest point from the bone's line
    for s in 'LR':
        segs = [('upper', J['upperarm01.' + s], J['lowerarm01.' + s]), ('lower', J['lowerarm01.' + s], J['wrist.' + s])]
        for seg, a, b in segs:
            d = (b - a); Lg = d.length; d.normalize()
            u = d.cross(Vector((0, 0, 1))); u = u.normalized() if u.length > .2 else d.cross(Vector((1, 0, 0))).normalized()
            w = d.cross(u)
            pts = []
            for i, v in enumerate(bm.verts):
                if arm[i] == (seg, s):
                    t = (v.co - a).dot(d)
                    if (.2 * Lg if seg == 'upper' else -.03) <= t <= Lg + .03: q = v.co - a; pts.append((q.dot(u), q.dot(w)))
            if not pts: continue
            sd = [(math.cos(2 * math.pi * (k + .5) / KS), math.sin(2 * math.pi * (k + .5) / KS)) for k in range(KS)]
            ring = support_ring(pts, sd, T_ARM * .45)
            r0 = max(math.hypot(*p) for p in ring)
            a2 = a - d * (r0 * .5 if seg == 'lower' else 0); b2 = b + d * (r0 * .5 if seg == 'upper' else -.035)
            fl = 1.0 if seg == 'upper' else CUFF
            s0 = 1.0
            if seg == 'upper':                     # the cap: starts narrower, in under the mantle, so the sleeve
                inward = Vector((-a.x, 0, 0)).normalized()     # grows out of the shoulder instead of standing beside it
                a2 = a + inward * r0 * .75; s0 = .45
            loft(out, [[a2 + (u * x + w * y) * s0 for x, y in ring], [b2 + (u * x + w * y) * fl for x, y in ring]])
    out.normal_update()

def statue(key, kind, style):
    clear()
    me, names, F, neck, hip = body(key, kind)
    bm = bmesh.new(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    reg = regions(bm, names)
    if style == 'deco':
        rb = bmesh.new(); deco_robe(rb, bm, reg, arm_of(bm, names), hip)
        # each closed piece separately: a point is inside when inside one of them (nearest face's normal faces away)
        pieces = []; rb.verts.index_update(); rb.normal_update()
        for f in rb.faces: f.tag = False
        for f in rb.faces:
            if f.tag: continue
            stack, part = [f], []
            f.tag = True
            while stack:
                g = stack.pop(); part.append(g)
                for e in g.edges:
                    for h in e.link_faces:
                        if not h.tag: h.tag = True; stack.append(h)
            c = sum((v.co for g in part for v in g.verts), Vector()) / sum(len(g.verts) for g in part)
            planes = []
            for g in part:
                gc = g.calc_center_median(); n = g.normal.copy()
                if (gc - c).dot(n) < 0: n = -n                     # outward, whatever the loft's winding
                planes.append((gc, n))
            pieces.append(planes)
        def inside(co):                                            # behind every face of one piece: strict, so a
            return any(all((co - gc).dot(n) < 0 for gc, n in P) for P in pieces)   # pleat's hollow keeps the body
        gone = [f for f in bm.faces if all(inside(v.co) for v in f.verts)]
        robe_me = bpy.data.meshes.new('robe'); bmesh.ops.triangulate(rb, faces=rb.faces); rb.to_mesh(robe_me); rb.free()
    else:
        cell = STYLES[style]
        occ = robe(bm, reg, neck, hip, cell)
        # cut the body to what the robe leaves showing: a face goes when all its corners are inside occupied cells
        sx, sz = cell
        cellof = lambda co: (math.floor(co.x / sx), math.floor(co.y / sx), math.floor(co.z / sz))
        gone = [f for f in bm.faces if all(cellof(v.co) in occ for v in f.verts)]
        robe_me = cells_mesh(occ, cell, 'robe')
    bmesh.ops.delete(bm, geom=gone, context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bme = bpy.data.meshes.new('body'); bm.to_mesh(bme); bm.free()
    bo = bpy.data.objects.new('body', bme); bpy.context.collection.objects.link(bo)
    bpy.context.view_layer.objects.active = bo
    n0 = sum(len(p.vertices) - 2 for p in bme.polygons)
    m = bo.modifiers.new('d', 'DECIMATE'); m.ratio = min(1.0, BODY_TRIS / max(1, n0))
    m.use_symmetry = True; m.symmetry_axis = 'X'
    bpy.ops.object.modifier_apply(modifier='d')
    m = bo.modifiers.new('p', 'DECIMATE'); m.decimate_type = 'DISSOLVE'; m.angle_limit = PLANAR
    bpy.ops.object.modifier_apply(modifier='p')
    m = bo.modifiers.new('t', 'TRIANGULATE'); bpy.ops.object.modifier_apply(modifier='t')
    ro = bpy.data.objects.new('robe', robe_me); bpy.context.collection.objects.link(ro)
    # the plinth: two steps round the robe's footprint
    xs = [v.co.x for v in ro.data.vertices]; ys = [v.co.y for v in ro.data.vertices]
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    hw, hd = (max(xs) - min(xs)) / 2, (max(ys) - min(ys)) / 2
    pm = bpy.data.meshes.new('plinth'); pb = bmesh.new()
    for (mx, z0, z1) in ((.14, -.2, -.08), (.07, -.08, 0)):
        r = bmesh.ops.create_cube(pb, size=1)['verts']
        for v in r:
            v.co.x = cx + v.co.x * 2 * (hw + mx); v.co.y = cy + v.co.y * 2 * (hd + mx)
            v.co.z = z0 if v.co.z < 0 else z1
    bmesh.ops.triangulate(pb, faces=pb.faces); pb.to_mesh(pm); pb.free()
    po = bpy.data.objects.new('plinth', pm); bpy.context.collection.objects.link(po)
    # one triangle list, lifted onto the plinth's top (z 0) and turned to face -y (Blender's front)
    turn = Matrix.Rotation(math.pi, 4, 'Z') if F > 0 else Matrix()
    pos, parts = [], {}
    for o in (bo, ro, po):
        o.data.transform(turn @ Matrix.Translation((-cx, -cy, 0))); o.data.update()
        n = 0
        for p in o.data.polygons:
            for vi in p.vertices: pos += [round(c, 5) for c in o.data.vertices[vi].co]
            n += 1
        parts[o.name] = n
    name = '%s-%s-%s' % (key, kind, style)
    json.dump({'pos': pos, 'parts': parts, 'note': CAST[key]['note'], 'pose': kind, 'style': style,
               'cell': STYLES.get(style), 'units': 'metres, z up, face -y, plinth top z 0'},
              open(os.path.join(OUT, name + '.json'), 'w', encoding='utf-8'))
    for o in bpy.data.objects: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + '.glb'), use_selection=True, export_apply=True)
    print('STATUE', name, parts, 'tris', len(pos) // 9, 'height %.2f' % max(pos[2::3]))

for key, kind, style in STATUES:
    if ONLY and '%s-%s' % (key, kind) not in ONLY and key not in ONLY: continue
    if ONLY_STYLE and style != ONLY_STYLE: continue
    statue(key, kind, style)
