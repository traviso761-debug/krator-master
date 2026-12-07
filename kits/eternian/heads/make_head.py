# The MPFB head study (kits/eternian/heads/HEADS.md): an MPFB2 (MakeHuman) body built headless, its eyes closed by
# the default rig's lid bones, the head and neck cut off at the kit's neck foot and capped, decimated to the faceted
# head's budgets, and written in the generator's frame (chin at y 0, crown at y 1, the neck's foot at -0.16, the face
# toward +z): a non-indexed triangle list {pos, uv} as etHeadGeo returns, and a GLB.
#   blender -b --factory-startup --python kits/eternian/heads/make_head.py -- <out dir> [--only A,B]
# A prototype, not a pipeline: nothing in the kit reads its output yet.
import bpy, bmesh, addon_utils, os, sys, json, math
from mathutils import Vector, Matrix
addon_utils.enable('bl_ext.user_default.mpfb', default_set=True)
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService
from bl_ext.user_default.mpfb.services.locationservice import LocationService
from bl_ext.user_default.mpfb.entities.objectproperties import HumanObjectProperties

args = sys.argv[sys.argv.index('--') + 1:]
OUT = args[0]
os.makedirs(OUT, exist_ok=True)
ONLY = set(args[args.index('--only') + 1].split(',')) if '--only' in args else None
TD = LocationService.get_mpfb_data('targets')
NECK = 0.16                       # the generator's neck foot below the chin, in head heights
BUDGETS = [400, 1200, 3000]       # 400: the faceted head's own (396); 1200 and 3000 for a close look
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
    # into the generator's frame: chin 0, crown 1, face +z, centred on the neck's axis; first turned (not mirrored) so
    # the face looks along -y, which the export below makes +z
    nx = [v.co for v in bm.verts if abs(v.co.z - cut) < 1e-4]
    cx = sum(c.x for c in nx) / len(nx); cy = sum(c.y for c in nx) / len(nx)
    for v in bm.verts:
        x, y, z = v.co
        v.co = Vector((-F * (x - cx) / H, -F * (y - cy) / H, (z - chin) / H))   # F = 1 turns the head half round
    bm.to_mesh(me); bm.free()
    full = len(me.polygons)
    info = {'key': key, 'faces': '+y' if F > 0 else '-y', 'note': V['note'], 'tris_full': full, 'chin_to_crown_m': round(H, 4), 'lid_fall_mm': closed, 'lods': {}}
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
for key, V in VARIANTS.items():
    if ONLY and key not in ONLY: continue
    report[key] = build(key, V)
json.dump(report, open(os.path.join(OUT, 'heads.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
