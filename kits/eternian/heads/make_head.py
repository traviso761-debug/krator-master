# The MPFB head study (kits/eternian/heads/HEADS.md): an MPFB2 (MakeHuman) body built headless, its eyes closed by
# the default rig's lid bones, the head and neck cut off at the kit's neck foot and capped, decimated to the faceted
# head's budgets, and written in the generator's frame (chin at y 0, crown at y 1, the neck's foot at -0.16, the face
# toward +z): a non-indexed triangle list {pos, uv} as etHeadGeo returns, and a GLB.
#   blender -b --factory-startup --python kits/eternian/heads/make_head.py -- <out dir> [--set study|cast] [--only A,B]
# --set study (the default): the six people of the study, at 400, 1200, 3000 and the planar pass, as they were cut.
# --set cast: the twelve base heads (CAST below) at 400 and the planar pass, with the mouth closed (the lips' inside
# removed and the slit capped, so no dark slot opens at 400) and the neck tapered (no flare into the shoulders);
# pack_cast.py packs them into the [G data] fragment 42b-et-head-cast.js.
import bpy, bmesh, addon_utils, os, sys, json, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
addon_utils.enable('bl_ext.user_default.mpfb', default_set=True)
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService
from bl_ext.user_default.mpfb.services.locationservice import LocationService
from bl_ext.user_default.mpfb.entities.objectproperties import HumanObjectProperties

args = sys.argv[sys.argv.index('--') + 1:]
OUT = args[0]
os.makedirs(OUT, exist_ok=True)
ONLY = set(args[args.index('--only') + 1].split(',')) if '--only' in args else None
SET = args[args.index('--set') + 1] if '--set' in args else 'study'
CASTING = SET == 'cast'
TD = LocationService.get_mpfb_data('targets')
NECK = 0.16                       # the generator's neck foot below the chin, in head heights
BUDGETS = [400] if CASTING else [400, 1200, 3000]   # 400: the faceted head's own (396); 1200 and 3000 for a close look
NECK_REF = -0.08                  # cast: the neck below this (head heights from the chin) keeps the width it has here
PLANAR = math.radians(30)        # the planar pass's angle: neighbours closer than this merge into one plane
LID = 0.55                        # radians the upper lid turns down (the sign is found by measuring)

# the people drawn: macro sliders, ancestry, a few face targets (MakeHuman's own files, weight 0..1)
VARIANTS = {
 'A': {'note': 'man, 25, lowlands (caucasian 0.6, asian 0.4): the main prototype',
       'macro': {'gender': 1.0, 'age': 0.5, 'muscle': 0.6, 'weight': 0.5},
       'race': {'caucasian': 0.6, 'asian': 0.4, 'african': 0.0},
       'face': [('chin/chin-prominent-incr', .5), ('cheek/l-cheek-bones-incr', .5), ('cheek/r-cheek-bones-incr', .5)]},
 'B': {'note': 'woman, 20, african 0.7',
       'macro': {'gender': 0.0, 'age': 0.45, 'muscle': 0.5, 'weight': 0.5},
       'race': {'caucasian': 0.15, 'asian': 0.15, 'african': 0.7}, 'face': []},
 'C': {'note': 'man, 70, caucasian',
       'macro': {'gender': 1.0, 'age': 0.95, 'muscle': 0.5, 'weight': 0.45},
       'race': {'caucasian': 0.9, 'asian': 0.1, 'african': 0.0},
       'face': [('nose/nose-hump-incr', .7)]},
 'D': {'note': 'woman, 45, asian 0.8',
       'macro': {'gender': 0.0, 'age': 0.75, 'muscle': 0.5, 'weight': 0.6},
       'race': {'caucasian': 0.2, 'asian': 0.8, 'african': 0.0}, 'face': []},
 'E': {'note': 'man, 40, heavy, mixed',
       'macro': {'gender': 1.0, 'age': 0.7, 'muscle': 0.4, 'weight': 0.9},
       'race': {'caucasian': 0.4, 'asian': 0.3, 'african': 0.3}, 'face': [('chin/chin-width-incr', .6)]},
 'F': {'note': 'man, 20, african 0.5 asian 0.5, lean',
       'macro': {'gender': 1.0, 'age': 0.42, 'muscle': 0.7, 'weight': 0.2},
       'race': {'caucasian': 0.0, 'asian': 0.5, 'african': 0.5}, 'face': [('nose/nose-scale-horiz-decr', .5)]},
}

# the twelve base heads (--set cast): the Eternian lowlands' range, mostly caucasian and asian with african among them,
# six men and six women from twenty to seventy. MPFB's age slider: 0.5 is 25 years, 1.0 is 90 (linear between);
# 0.39 is about 20. The seed picks one; the generator's long, broad and aged stretch it further.
def _sym(t, w): return [('cheek/l-' + t, w), ('cheek/r-' + t, w)]
CAST = {
 'm25': {'note': 'man, 25, lowlands, square jaw', 'macro': {'gender': 1.0, 'age': 0.5, 'muscle': 0.65, 'weight': 0.5},
         'race': {'caucasian': 0.6, 'asian': 0.4, 'african': 0.0},
         'face': [('head/head-square', .6), ('chin/chin-prominent-incr', .5)] + _sym('cheek-bones-incr', .4)},
 'm35': {'note': 'man, 35, broad and heavy', 'macro': {'gender': 1.0, 'age': 0.58, 'muscle': 0.5, 'weight': 0.85},
         'race': {'caucasian': 0.7, 'asian': 0.3, 'african': 0.0},
         'face': [('head/head-round', .5), ('neck/neck-double-incr', .5), ('chin/chin-width-incr', .5)]},
 'm55': {'note': 'man, 55, lean, hooked nose', 'macro': {'gender': 1.0, 'age': 0.73, 'muscle': 0.5, 'weight': 0.3},
         'race': {'caucasian': 0.85, 'asian': 0.15, 'african': 0.0},
         'face': [('head/head-oval', .6), ('nose/nose-hump-incr', .8), ('nose/nose-point-down', .4)]},
 'm70': {'note': 'man, 70, gaunt', 'macro': {'gender': 1.0, 'age': 0.85, 'muscle': 0.4, 'weight': 0.25},
         'race': {'caucasian': 0.6, 'asian': 0.4, 'african': 0.0},
         'face': [('head/head-rectangular', .5), ('forehead/forehead-temple-decr', .5)] + _sym('cheek-volume-decr', .6)},
 'm20': {'note': 'man, 20, asian, round-faced', 'macro': {'gender': 1.0, 'age': 0.39, 'muscle': 0.55, 'weight': 0.5},
         'race': {'caucasian': 0.3, 'asian': 0.7, 'african': 0.0},
         'face': [('head/head-round', .4), ('nose/nose-scale-depth-decr', .4)]},
 'm45': {'note': 'man, 45, african, broad nose', 'macro': {'gender': 1.0, 'age': 0.65, 'muscle': 0.6, 'weight': 0.55},
         'race': {'caucasian': 0.2, 'asian': 0.2, 'african': 0.6},
         'face': [('head/head-diamond', .4), ('nose/nose-flaring-incr', .4)]},
 'w20': {'note': 'woman, 20, lowlands', 'macro': {'gender': 0.0, 'age': 0.39, 'muscle': 0.5, 'weight': 0.45},
         'race': {'caucasian': 0.7, 'asian': 0.3, 'african': 0.0},
         'face': [('head/head-oval', .5), ('chin/chin-prominent-decr', .3)]},
 'w30': {'note': 'woman, 30, asian, oval', 'macro': {'gender': 0.0, 'age': 0.54, 'muscle': 0.5, 'weight': 0.5},
         'race': {'caucasian': 0.25, 'asian': 0.75, 'african': 0.0},
         'face': [('head/head-oval', .7)] + _sym('cheek-bones-incr', .3)},
 'w45': {'note': 'woman, 45, heavy, round', 'macro': {'gender': 0.0, 'age': 0.65, 'muscle': 0.4, 'weight': 0.85},
         'race': {'caucasian': 0.6, 'asian': 0.4, 'african': 0.0},
         'face': [('head/head-round', .6), ('neck/neck-double-incr', .4)]},
 'w65': {'note': 'woman, 65, aged', 'macro': {'gender': 0.0, 'age': 0.81, 'muscle': 0.4, 'weight': 0.4},
         'race': {'caucasian': 0.8, 'asian': 0.2, 'african': 0.0},
         'face': [('head/head-rectangular', .3), ('nose/nose-hump-incr', .3)] + _sym('cheek-volume-decr', .4)},
 'w25': {'note': 'woman, 25, african', 'macro': {'gender': 0.0, 'age': 0.5, 'muscle': 0.55, 'weight': 0.5},
         'race': {'caucasian': 0.15, 'asian': 0.2, 'african': 0.65},
         'face': [('head/head-oval', .4), ('mouth/mouth-upperlip-volume-incr', .3)]},
 'w40': {'note': 'woman, 40, lean, high cheekbones', 'macro': {'gender': 0.0, 'age': 0.62, 'muscle': 0.55, 'weight': 0.25},
         'race': {'caucasian': 0.5, 'asian': 0.5, 'african': 0.0},
         'face': [('head/head-triangular', .4), ('nose/nose-greek-incr', .5)] + _sym('cheek-bones-incr', .7)},
}

def close_mouth(bm, m, F):
    """the mouth's inside removed and its slit capped (world space, before the frame). A face near the mouth that can
    hardly see out (under 6 % of 40 rays over the front half-sphere escape the head) is inside the mouth, so it
    goes, and the lips' open edge is closed on a seam"""
    near = lambda c: abs(c.x - m.x) < 0.032 and abs(c.z - m.z) < 0.025 and (c - m).length < 0.05
    fw = Vector((0, F, 0)); dirs = []
    for i in range(40):                                   # a Fibonacci spread over the front half-sphere
        z = 1 - (i + .5) / 40; r = math.sqrt(1 - z * z); a = i * 2.39996
        d = Vector((r * math.cos(a), 0, r * math.sin(a))) + fw * z
        dirs.append(d.normalized())
    tree = BVHTree.FromBMesh(bm)
    seen = lambda c: sum(1 for d in dirs if tree.ray_cast(c + d * 2e-4, d, 0.3)[0] is None) / len(dirs)
    dead = [f for f in bm.faces if near(f.calc_center_median()) and seen(f.calc_center_median()) < .06]
    bmesh.ops.delete(bm, geom=dead, context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    # the lips closed on a seam: the open edge's upper and lower lip vertices at the same x meet at their mean, and merge
    rim = [v for v in bm.verts if v.is_boundary and near(v.co)]
    bins = {}
    for v in rim: bins.setdefault(round((v.co.x - m.x) / 0.0025), []).append(v)
    for vs in bins.values():
        y = sum(v.co.y for v in vs) / len(vs); z = sum(v.co.z for v in vs) / len(vs)
        for v in vs: v.co.y = y; v.co.z = z
    bmesh.ops.remove_doubles(bm, verts=rim, dist=0.0022)
    left = [e for e in bm.edges if e.is_boundary and near((e.verts[0].co + e.verts[1].co) / 2)]
    if left:                                             # whatever the seam did not close is capped
        new = bmesh.ops.holes_fill(bm, edges=left, sides=0)['faces']
        if new: bmesh.ops.triangulate(bm, faces=new)
    for it in range(3):                                  # an edge set holes_fill cannot read as loops: filled as a net
        left = [e for e in bm.edges if e.is_boundary and near((e.verts[0].co + e.verts[1].co) / 2)]
        if not left: break
        bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=left)
    left2 = sum(1 for e in bm.edges if e.is_boundary and near((e.verts[0].co + e.verts[1].co) / 2))
    bmesh.ops.dissolve_degenerate(bm, dist=1e-6, edges=bm.edges[:])
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    return {'faces': len(dead), 'rim': len(rim), 'open_after_seam': len(left), 'open_after_cap': left2}

def taper_neck(bm):
    """the neck below NECK_REF held to the width it has there, angle by angle (generator frame, Blender axes): the cut no
    longer flares into the trapezius. A 4 % swell to the foot keeps it from reading as a pipe"""
    ring = [v.co.copy() for v in bm.verts if abs(v.co.z - NECK_REF) < 0.012]
    ox = sum(c.x for c in ring) / len(ring); oy = sum(c.y for c in ring) / len(ring)
    N = 48; lim = [0.0] * N
    ang = lambda x, y: int((math.atan2(y - oy, x - ox) + math.pi) / (2 * math.pi) * N) % N
    for c in ring:
        a = ang(c.x, c.y); lim[a] = max(lim[a], math.hypot(c.x - ox, c.y - oy))
    for k in range(N):                                    # an empty bin takes its nearest neighbours'
        if lim[k] == 0: lim[k] = max(lim[(k - 1) % N], lim[(k + 1) % N]) or max(lim)
    moved = 0
    for v in bm.verts:
        if v.co.z >= NECK_REF: continue
        dx, dy = v.co.x - ox, v.co.y - oy; r = math.hypot(dx, dy)
        L = lim[ang(v.co.x, v.co.y)] * (1 + 0.5 * (NECK_REF - v.co.z))
        if r > L: v.co.x = ox + dx * L / r; v.co.y = oy + dy * L / r; moved += 1
    return moved

def clear():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)

def lid_verts(base, bone):
    g = base.vertex_groups.get(bone)
    if g is None: return []
    return [v.index for v in base.data.vertices if any(e.group == g.index and e.weight > .5 for e in v.groups)]

def evaluated(base):
    dep = bpy.context.evaluated_depsgraph_get()
    ev = base.evaluated_get(dep)
    me = bpy.data.meshes.new_from_object(ev, preserve_all_data_layers=False, depsgraph=dep)
    return me

def build(key, V):
    clear()
    macro = TargetService.get_default_macro_info_dict(); macro.update(V['macro']); macro['race'] = dict(V['race'])
    base = HumanService.create_human(mask_helpers=True, detailed_helpers=True, extra_vertex_groups=True,
                                     feet_on_ground=True, scale=0.1, macro_detail_dict=macro)
    for f, w in V['face']:
        p = os.path.join(TD, f + '.target.gz')
        if os.path.exists(p): TargetService.load_target(base, p, weight=w)
        else: print('NOTARGET', f)
    HumanService.refit(base) if hasattr(HumanService, 'refit') else None
    rig = HumanService.add_builtin_rig(base, 'default')
    bpy.context.view_layer.update()
    # the lids: turn each upper lid down until it meets the lower; the sign is the one that lowers the lid's vertices
    up = {s: lid_verts(base, 'orbicularis03.' + s) for s in 'LR'}
    masks = [m for m in base.modifiers if m.type == 'MASK']
    def lid_z(s):                                          # measured unmasked, so the vertex indices are the base's
        for m in masks: m.show_viewport = False
        me = evaluated(base); z = sum(me.vertices[i].co.z for i in up[s]) / max(1, len(up[s])); bpy.data.meshes.remove(me)
        for m in masks: m.show_viewport = True
        return z
    for m in masks: m.show_viewport = False                 # the mouth's joint cube, before the mask hides it
    mg = base.vertex_groups.get('joint-mouth'); me0 = evaluated(base)
    mv = [me0.vertices[v.index].co for v in base.data.vertices if any(e.group == mg.index for e in v.groups)]
    mouth = base.matrix_world @ (sum(mv, Vector()) / len(mv)); bpy.data.meshes.remove(me0)
    for m in masks: m.show_viewport = True
    closed = {}
    for s in 'LR':
        pb = rig.pose.bones['orbicularis03.' + s]; pb.rotation_mode = 'XYZ'
        z0 = lid_z(s); pb.rotation_euler = (LID, 0, 0); bpy.context.view_layer.update(); z1 = lid_z(s)
        if z1 > z0: pb.rotation_euler = (-LID, 0, 0)
        bpy.context.view_layer.update(); closed[s] = round((lid_z(s) - z0) * 1000, 2)   # mm the lid fell (scale 0.1: dm)
    me = evaluated(base)                                   # the armature and the helper mask applied
    jaw = rig.matrix_world @ rig.data.bones['jaw'].tail_local
    jaw0 = rig.matrix_world @ rig.data.bones['jaw'].head_local
    F = 1.0 if jaw.y > jaw0.y else -1.0                   # the way the face looks along y: the jaw bone points forward
    head = bpy.data.objects.new('mpfb_head_' + key, me); bpy.context.collection.objects.link(head)
    head.matrix_world = base.matrix_world.copy()
    for o in [base, rig]: bpy.data.objects.remove(o)
    bpy.context.view_layer.update()
    # into world space, then the cut
    me.transform(head.matrix_world); head.matrix_world = Matrix()
    zs = [v.co.z for v in me.vertices]; crown = max(zs)
    # the chin: the lowest point of the face's midline in front of the jaw bone's tail
    mid = [v.co for v in me.vertices if abs(v.co.x) < 0.004 and (v.co.y - jaw.y) * F > 0.002 and v.co.z > jaw.z - 0.06]
    chin = min(c.z for c in mid) if mid else jaw.z
    H = crown - chin; cut = chin - NECK * H
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, cut), plane_no=(0, 0, 1), clear_inner=True)
    # anything left that does not reach the head (a stray hand or shoulder above the cut) goes: keep the piece with the crown
    bm.verts.ensure_lookup_table()
    top = max(bm.verts, key=lambda v: v.co.z); seen = {top}; stack = [top]
    while stack:
        v = stack.pop()
        for e in v.link_edges:
            w = e.other_vert(v)
            if w not in seen: seen.add(w); stack.append(w)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v not in seen], context='VERTS')
    edges = [e for e in bm.edges if e.is_boundary and abs(e.verts[0].co.z - cut) < 1e-4 and abs(e.verts[1].co.z - cut) < 1e-4]
    bmesh.ops.holes_fill(bm, edges=edges, sides=0)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    mouth_gone = close_mouth(bm, mouth, F) if CASTING else 0
    if CASTING:                                            # the mouth's deep pocket, now cut loose, goes with the rest
        bm.verts.ensure_lookup_table()
        top = max(bm.verts, key=lambda v: v.co.z); seen = {top}; stack = [top]
        while stack:
            v = stack.pop()
            for e in v.link_edges:
                w = e.other_vert(v)
                if w not in seen: seen.add(w); stack.append(w)
        loose = [v for v in bm.verts if v not in seen]
        mouth_gone['loose_verts'] = len(loose)
        bmesh.ops.delete(bm, geom=loose, context='VERTS')
    # into the generator's frame: chin 0, crown 1, face +z, centred on the neck's axis; first turned (not mirrored) so
    # the face looks along -y, which the export below makes +z
    nx = [v.co for v in bm.verts if abs(v.co.z - cut) < 1e-4]
    cx = sum(c.x for c in nx) / len(nx); cy = sum(c.y for c in nx) / len(nx)
    for v in bm.verts:
        x, y, z = v.co
        v.co = Vector((-F * (x - cx) / H, -F * (y - cy) / H, (z - chin) / H))   # F = 1 turns the head half round
    neck_moved = taper_neck(bm) if CASTING else 0
    bm.to_mesh(me); bm.free()
    full = len(me.polygons)
    info = {'key': key, 'mouth': mouth_gone, 'neck_verts_moved': neck_moved, 'faces': '+y' if F > 0 else '-y', 'note': V['note'], 'tris_full': full, 'chin_to_crown_m': round(H, 4), 'lid_fall_mm': closed, 'lods': {}}
    for b in BUDGETS + ['planar']:
        o = bpy.data.objects.new('mpfb_head_%s_%s' % (key, b), me.copy()); bpy.context.collection.objects.link(o)
        mod = o.modifiers.new('dec', 'DECIMATE'); mod.decimate_type = 'COLLAPSE'; mod.ratio = (3000 if b == 'planar' else b) / full
        mod.use_symmetry = True; mod.symmetry_axis = 'X'; mod.use_collapse_triangulate = True
        if b == 'planar':     # then the near-flat neighbours merged into broad planes: the Deco-cubist reading
            pl = o.modifiers.new('planar', 'DECIMATE'); pl.decimate_type = 'DISSOLVE'; pl.angle_limit = PLANAR
            o.modifiers.new('tri', 'TRIANGULATE')
        bpy.context.view_layer.update()
        m2 = evaluated(o); o.modifiers.clear(); old = o.data; o.data = m2; bpy.data.meshes.remove(old)
        for p in o.data.polygons: p.use_smooth = False
        pos, uv = [], []
        for p in o.data.polygons:
            for vi in p.vertices:
                x, y, z = o.data.vertices[vi].co
                pos += [round(x, 5), round(z, 5), round(-y, 5)]      # the kit's frame: y up, face +z
                uv += [round(x + .5, 5), round(z, 5)]
        json.dump({'pos': pos, 'uv': uv, 'eyes': 'closed'}, open(os.path.join(OUT, 'mpfb-head-%s-%s.json' % (key, b)), 'w', encoding='utf-8', newline='\n'), separators=(',', ':'))
        info['lods'][b] = len(o.data.polygons)
        if b == 1200:
            bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
            bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'mpfb-head-%s-%s.glb' % (key, b)), use_selection=True,
                                      export_format='GLB', export_yup=True, export_materials='NONE')
    me_full = bpy.data.objects.new('mpfb_head_%s_full' % key, me)
    bpy.context.collection.objects.link(me_full)
    if key == 'A': bpy.ops.object.select_all(action='DESELECT'); me_full.select_set(True); bpy.context.view_layer.objects.active = me_full
    if key == 'A': bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'mpfb-head-%s-full.glb' % key), use_selection=True,
                              export_format='GLB', export_yup=True, export_materials='NONE')
    print('HEAD', json.dumps(info))
    return info

report = {}
for key, V in (CAST if CASTING else VARIANTS).items():
    if ONLY and key not in ONLY: continue
    report[key] = build(key, V)
json.dump(report, open(os.path.join(OUT, 'heads.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
