"""The dinosaur trial's care pass (TRIAL.md): one Quaternius CC0 dinosaur FBX in, two GLBs out.

  blender -b --factory-startup --disable-autoexec --python tools/dino_trial/care.py -- <config.json>

The config (tools/dino_trial/<name>.json) names the FBX, the creature's real length, the LOD budgets and, per
source material, the library set, its tile in metres, the tint and the roughness range. Writes into out_dir:

  <name>_asis.glb    the FBX as it is (flat colours, faceted), skinned, every clip
  <name>_care.glb    three LODs on the same armature and one 2K atlas: LOD0 subdivided twice and decimated,
                     LOD1 subdivided once, LOD2 the source cage smoothed; albedo, normal and ORM baked from the
                     library sets projected triplanar in rest-pose metres (so the texture rides the skin)
  <name>_styl_albedo.jpg  the stylised read: the source colours with the same AO and countershading, no texture
  <name>_meta.json   scale to metres, polycounts, clip names, timings

Only the FBX is read (no .blend: the pack's .blend files are untrusted and never opened here).
"""
import bpy, bmesh, sys, json, math, os, time
import numpy as np
from mathutils import Vector

T0 = time.time()
CFG_PATH = sys.argv[sys.argv.index('--') + 1]
cfg = json.load(open(CFG_PATH, encoding='utf-8'))
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
LIB = os.path.join(REPO, 'core', 'materials', 'library')
OUT = cfg['out_dir']
NAME = cfg['name']
RES = cfg.get('res', 2048)
os.makedirs(OUT, exist_ok=True)
times = {}


def lap(k):
    times[k] = round(time.time() - T0, 1)


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=cfg['fbx'])
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
me = next(o for o in bpy.data.objects if o.type == 'MESH')
arm.data.pose_position = 'REST'
bpy.context.view_layer.update()

# ---- scale to metres --------------------------------------------------------------------------------------------
W = [me.matrix_world @ v.co for v in me.data.vertices]
lo = Vector((min(p.x for p in W), min(p.y for p in W), min(p.z for p in W)))
hi = Vector((max(p.x for p in W), max(p.y for p in W), max(p.z for p in W)))
ext = hi - lo
S = cfg['length_m'] / max(ext.x, ext.y)
meta = {'name': NAME, 'scale_to_m': S, 'source_extent_m': [round(v * S, 3) for v in ext], 'source': os.path.basename(cfg['fbx'])}

# where each source material sits (to check the mapping in the config)
mstat = {}
for p in me.data.polygons:
    c = me.matrix_world @ p.center
    n = (me.matrix_world.to_3x3() @ p.normal).normalized()
    k = me.material_slots[p.material_index].material.name
    s = mstat.setdefault(k, [0, Vector(), 0.0])
    s[0] += 1; s[1] += Vector(((c.x - lo.x) / ext.x, (c.y - lo.y) / ext.y, (c.z - lo.z) / ext.z)); s[2] += n.z
meta['materials'] = {k: {'faces': v[0], 'mean_pos01': [round(x / v[0], 2) for x in v[1]], 'mean_nz': round(v[2] / v[0], 2)} for k, v in mstat.items()}
meta['clips'] = sorted(a.name for a in bpy.data.actions)


def export(path, objs, tangents=True):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm
    arm.data.pose_position = 'POSE'
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_animation_mode='ACTIONS',
                              export_apply=False, export_tangents=tangents, export_yup=True, export_image_format='AUTO')
    arm.data.pose_position = 'REST'


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


meta['tris'] = {'asis': tris(me)}
# the FBX importer reads the pack's materials as alpha 0 (glTF: alphaMode MASK, base colour alpha 0, so the whole
# creature is cut away in Godot): the as-is read is opaque, as Quaternius drew it
for s in me.material_slots:
    for n in s.material.node_tree.nodes:
        if n.type == 'BSDF_PRINCIPLED':
            n.inputs['Alpha'].default_value = 1.0
            c = n.inputs['Base Color'].default_value
            n.inputs['Base Color'].default_value = (c[0], c[1], c[2], 1.0)
    s.material.blend_method = 'OPAQUE'
# the source has n-gons: asking for tangents makes the exporter drop the mesh ("Tangent space can only be
# computed for tris/quads"), and the flat-coloured source needs none
export(os.path.join(OUT, NAME + '_asis.glb'), [arm, me], tangents=False)
lap('asis_export')

# ---- the cage: quads, creases, one UV atlas ------------------------------------------------------------------------
bpy.ops.object.select_all(action='DESELECT')
me.select_set(True)
bpy.context.view_layer.objects.active = me
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.remove_doubles(threshold=1e-5)
meta['ngons'] = sum(1 for p in me.data.polygons if len(p.vertices) > 4)
bpy.ops.mesh.select_all(action='DESELECT')
bpy.ops.mesh.select_face_by_sides(number=4, type='GREATER')
bpy.ops.mesh.quads_convert_to_tris(quad_method='BEAUTY', ngon_method='BEAUTY')   # n-gons get no tangents
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.tris_convert_to_quads(face_threshold=math.radians(cfg.get('quad_deg', 40)),
                                   shape_threshold=math.radians(cfg.get('quad_deg', 40)), materials=True)
bpy.ops.object.mode_set(mode='OBJECT')
bm = bmesh.new()
bm.from_mesh(me.data)
cr = bm.edges.layers.float.get('crease_edge') or bm.edges.layers.float.new('crease_edge')
nhard = nmat = 0
for e in bm.edges:
    if len(e.link_faces) != 2:
        continue
    ang = math.degrees(e.calc_face_angle(0.0))
    f0, f1 = e.link_faces
    if ang > cfg.get('crease_deg', 65):
        e[cr] = 1.0; nhard += 1
    elif f0.material_index != f1.material_index:
        e[cr] = cfg.get('mat_crease', 0.35); nmat += 1
# the head's planes (brow, jaw line, crest and frill rims): the source was drawn in planes and subdivision turns the
# skull rubbery, so edges of the head region (vertices weighted to a head or jaw bone) that fold more than
# head_crease_deg keep part of their crease
hc = cfg.get('head_crease', 0.6)
hdeg = cfg.get('head_crease_deg', 30)
hgroups = {g.index for g in me.vertex_groups if 'head' in g.name.lower() or 'jaw' in g.name.lower()}
dl = bm.verts.layers.deform.active
nhead = 0
if hc and dl is not None:
    def headw(v):
        return sum(w for gi, w in v[dl].items() if gi in hgroups)
    for e in bm.edges:
        if len(e.link_faces) != 2 or e[cr] >= hc:
            continue
        if min(headw(e.verts[0]), headw(e.verts[1])) > 0.5 and math.degrees(e.calc_face_angle(0.0)) > hdeg:
            e[cr] = hc; nhead += 1
bm.to_mesh(me.data)
bm.free()
meta['creases'] = {'hard': nhard, 'material_seams': nmat, 'head': nhead}

bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(cfg.get('uv_angle', 55)), island_margin=0.0, area_weight=0.0,
                         correct_aspect=True, scale_to_bounds=False)
bpy.ops.uv.pack_islands(rotate=True, margin=0.004)
bpy.ops.object.mode_set(mode='OBJECT')
# the long body-side island pins the pack's width and leaves the atlas part empty: the maps are baked, not tiled,
# so stretching each axis to fill the square only changes texel density, never the look
uv = np.empty(len(me.data.loops) * 2, dtype=np.float32)
me.data.uv_layers.active.data.foreach_get('uv', uv)
uv = uv.reshape(-1, 2)
mn, mx = uv.min(0), uv.max(0)
uv = 0.003 + (uv - mn) / (mx - mn) * 0.994
me.data.uv_layers.active.data.foreach_set('uv', uv.ravel())
meta['uv_fill_before'] = [round(float(v), 3) for v in (mx - mn)]
lap('cage')


def lod(level, name, target):
    o = me.copy(); o.data = me.data.copy(); o.name = name
    bpy.context.collection.objects.link(o)
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    if level:
        m = o.modifiers.new('sub', 'SUBSURF')
        m.levels = level; m.render_levels = level
        m.uv_smooth = 'PRESERVE_BOUNDARIES'
        m.use_creases = True
        bpy.ops.object.modifier_move_to_index(modifier='sub', index=0)
        bpy.ops.object.modifier_apply(modifier='sub')
    if target and tris(o) > target:
        m = o.modifiers.new('dec', 'DECIMATE')
        m.ratio = target / tris(o)
        m.delimit = {'SEAM', 'UV'}
        bpy.ops.object.modifier_move_to_index(modifier='dec', index=0)
        bpy.ops.object.modifier_apply(modifier='dec')
    o.data.shade_smooth()
    o.data.set_sharp_from_angle(angle=math.radians(cfg.get('sharp_deg', 60)))
    return o


L0 = lod(2, NAME + '_LOD0', cfg.get('lod0_tris', 10000))
L1 = lod(1, NAME + '_LOD1', cfg.get('lod1_tris', 0))
L2 = lod(0, NAME + '_LOD2', 0)
meta['tris'].update({'LOD0': tris(L0), 'LOD1': tris(L1), 'LOD2': tris(L2)})
me.hide_render = True
L1.hide_render = True
L2.hide_render = True
lap('lods')


# ---- eyes: two glossy domes on eye.reptile.slit, seated in the skull's socket on LOD0, skinned to the head bone ----
# "eye": {"pos01": [y, z] in the source's extent (as the meta's materials), "r": radius in metres}. A ray from each
# side finds the skull's surface there; the sphere's centre sits 0.4 r inside it, so a cap of 0.6 r shows. Built
# before the bake so the AO darkens the socket round it. One object, "<name>_Eyes", shown with every LOD.
def make_eyes(ec):
    from mathutils.bvhtree import BVHTree
    dg = bpy.context.evaluated_depsgraph_get()
    bvh = BVHTree.FromObject(L0, dg)          # object space of LOD0
    mw = L0.matrix_world; mwi = mw.inverted()
    y = lo.y + ec['pos01'][0] * ext.y; z = lo.z + ec['pos01'][1] * ext.z
    r = ec['r'] / S                          # source units
    fwd = Vector((0, -1, 0)) if ec['pos01'][0] < 0.5 else Vector((0, 1, 0))   # the head end of the length axis
    up = Vector((0, 0, 1))
    alb = bpy.data.images.load(os.path.join(LIB, 'eye.reptile.slit', 'albedo.png'))
    alb.scale(512, 512)
    alb.filepath_raw = os.path.join(OUT, NAME + '_eye.jpg'); alb.file_format = 'JPEG'; alb.save()
    em = bpy.data.materials.new(NAME + '_eye'); em.use_nodes = True
    ent = em.node_tree; bs = ent.nodes['Principled BSDF']
    tx = ent.nodes.new('ShaderNodeTexImage'); tx.image = bpy.data.images.load(alb.filepath_raw)
    ent.links.new(tx.outputs['Color'], bs.inputs['Base Color'])
    bs.inputs['Roughness'].default_value = 0.04          # glossy, as add_gaze_eye (godot/CLAUDE.md rule 6)
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new('UVMap')
    seated = []
    for sx in (1, -1):
        o = Vector((sx * (abs(lo.x) + abs(hi.x) + 1.0), y, z))          # world
        d = Vector((-sx, 0, 0))
        hit = bvh.ray_cast(mwi @ o, (mwi.to_3x3() @ d).normalized())
        if hit[0] is None:
            raise SystemExit('eye ray missed the skull at %s' % ec['pos01'])
        p = mw @ hit[0]; n = (mw.to_3x3() @ hit[1]).normalized()
        if n.x * sx < 0:
            n = -n
        c = p - n * (0.4 * r)
        t1 = (fwd - n * fwd.dot(n)).normalized(); t2 = n.cross(t1).normalized()
        if t2.dot(up) < 0:
            t2 = -t2
        res = bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=10, radius=r)
        vs = res['verts']
        for v in vs:
            v.co = c + v.co
        for f in {f for v in vs for f in v.link_faces}:
            for l in f.loops:
                q = l.vert.co - c
                l[uvl].uv = (0.5 + 0.5 * q.dot(t1) * sx / r, 0.5 + 0.5 * q.dot(t2) / r)
        seated.append([round(v, 4) for v in (p * S)])
    eo = bpy.data.objects.new(NAME + '_Eyes', bpy.data.meshes.new(NAME + '_Eyes'))
    bm.to_mesh(eo.data); bm.free()
    eo.data.materials.append(em)
    eo.data.shade_smooth()
    bpy.context.collection.objects.link(eo)
    eo.parent = arm; eo.matrix_parent_inverse = arm.matrix_world.inverted()
    vg = eo.vertex_groups.new(name=ec.get('bone', 'Head'))
    vg.add(range(len(eo.data.vertices)), 1.0, 'REPLACE')
    eo.modifiers.new('arm', 'ARMATURE').object = arm
    meta['eyes'] = {'pos01': ec['pos01'], 'r_m': ec['r'], 'seated_m': seated, 'tris': tris(eo)}
    return eo


EYES = make_eyes(cfg['eye']) if cfg.get('eye') else None
lap('eyes')

# ---- bake materials: the library sets projected triplanar in rest-pose metres --------------------------------------
img_cache = {}


def lib_img(set_id, key, colour):
    meta_j = json.load(open(os.path.join(LIB, set_id, 'meta.json'), encoding='utf-8'))
    fn = meta_j['maps'].get(key)
    if not fn:
        return None
    p = os.path.join(LIB, set_id, fn)
    if p not in img_cache:
        im = bpy.data.images.load(p)
        im.colorspace_settings.name = 'sRGB' if colour else 'Non-Color'
        img_cache[p] = im
    return img_cache[p]


def mean_lum(im):
    a = np.empty(im.size[0] * im.size[1] * 4, dtype=np.float32)
    im.pixels.foreach_get(a)
    a = a.reshape(-1, 4)
    return float((a[:, :3] @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)).mean())


def srgb_to_lin(c):
    return [(x / 12.92) if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]


def build_mat(mat, spec, real, bake_img):
    nt = mat.node_tree
    nt.nodes.clear()
    N = nt.nodes.new
    L = nt.links.new
    out = N('ShaderNodeOutputMaterial')
    bsdf = N('ShaderNodeBsdfPrincipled')
    L(bsdf.outputs[0], out.inputs[0])
    geo = N('ShaderNodeNewGeometry')
    tint = spec.get('tint')
    tint = srgb_to_lin(tint) if tint else list(spec['_src'][:3])
    # countershading: darker on the back, lighter underneath (the normal's z in rest pose)
    sepn = N('ShaderNodeSeparateXYZ'); L(geo.outputs['Normal'], sepn.inputs[0])
    cs = N('ShaderNodeMath'); cs.operation = 'MULTIPLY_ADD'
    L(sepn.outputs[2], cs.inputs[0]); cs.inputs[1].default_value = -cfg.get('countershade', 0.16)
    cs.inputs[2].default_value = 1.0
    rough_lo, rough_hi = spec.get('rough', [0.8, 0.95])
    if not real or not spec.get('tex'):
        col = N('ShaderNodeVectorMath'); col.operation = 'SCALE'
        col.inputs[0].default_value = tint
        L(cs.outputs[0], col.inputs['Scale'])
        L(col.outputs[0], bsdf.inputs['Base Color'])
        bsdf.inputs['Roughness'].default_value = (rough_lo + rough_hi) / 2
    else:
        sid = spec['tex']
        alb, rgh, nrm = lib_img(sid, 'map', True), lib_img(sid, 'roughnessMap', False), lib_img(sid, 'normalMap', False)
        gain = 1.0 / max(0.05, mean_lum(alb))
        pos = N('ShaderNodeVectorMath'); pos.operation = 'SCALE'
        L(geo.outputs['Position'], pos.inputs[0]); pos.inputs['Scale'].default_value = S / spec.get('tile', 0.5)
        sp = N('ShaderNodeSeparateXYZ'); L(pos.outputs[0], sp.inputs[0])
        uvs = []
        for a, b in ((2, 1), (0, 2), (0, 1)):          # x: zy, y: xz, z: xy (UDN triplanar)
            c = N('ShaderNodeCombineXYZ'); L(sp.outputs[a], c.inputs[0]); L(sp.outputs[b], c.inputs[1]); uvs.append(c)
        ab = N('ShaderNodeVectorMath'); ab.operation = 'ABSOLUTE'; L(geo.outputs['Normal'], ab.inputs[0])
        sa = N('ShaderNodeSeparateXYZ'); L(ab.outputs[0], sa.inputs[0])
        pw = []
        for i in range(3):
            m = N('ShaderNodeMath'); m.operation = 'POWER'; L(sa.outputs[i], m.inputs[0]); m.inputs[1].default_value = 4.0
            pw.append(m)
        s1 = N('ShaderNodeMath'); L(pw[0].outputs[0], s1.inputs[0]); L(pw[1].outputs[0], s1.inputs[1])
        s2 = N('ShaderNodeMath'); L(s1.outputs[0], s2.inputs[0]); L(pw[2].outputs[0], s2.inputs[1])
        w = []
        for i in range(3):
            d = N('ShaderNodeMath'); d.operation = 'DIVIDE'; L(pw[i].outputs[0], d.inputs[0]); L(s2.outputs[0], d.inputs[1])
            w.append(d)

        def tri(im):
            acc = None
            outs = []
            for i in range(3):
                t = N('ShaderNodeTexImage'); t.image = im; t.interpolation = 'Cubic'
                L(uvs[i].outputs[0], t.inputs[0])
                sc = N('ShaderNodeVectorMath'); sc.operation = 'SCALE'
                L(t.outputs['Color'], sc.inputs[0]); L(w[i].outputs[0], sc.inputs['Scale'])
                outs.append((t, sc))
                if acc is None:
                    acc = sc
                else:
                    ad = N('ShaderNodeVectorMath'); L(acc.outputs[0], ad.inputs[0]); L(sc.outputs[0], ad.inputs[1]); acc = ad
            return acc, outs

        ca, _ = tri(alb)
        tn = N('ShaderNodeVectorMath'); tn.operation = 'MULTIPLY'
        L(ca.outputs[0], tn.inputs[0]); tn.inputs[1].default_value = [t * gain for t in tint]
        c2 = N('ShaderNodeVectorMath'); c2.operation = 'SCALE'; L(tn.outputs[0], c2.inputs[0]); L(cs.outputs[0], c2.inputs['Scale'])
        L(c2.outputs[0], bsdf.inputs['Base Color'])
        if rgh:
            ra, _ = tri(rgh)
            rs = N('ShaderNodeSeparateXYZ'); L(ra.outputs[0], rs.inputs[0])
            rm = N('ShaderNodeMapRange'); L(rs.outputs[0], rm.inputs['Value'])
            rm.inputs['To Min'].default_value = rough_lo; rm.inputs['To Max'].default_value = rough_hi
            L(rm.outputs[0], bsdf.inputs['Roughness'])
        if nrm:
            # UDN: the three tangent normals swizzled into world axes, added to the surface normal
            acc = None
            for i in range(3):
                t = N('ShaderNodeTexImage'); t.image = nrm; t.interpolation = 'Cubic'
                L(uvs[i].outputs[0], t.inputs[0])
                ma = N('ShaderNodeVectorMath'); ma.operation = 'MULTIPLY_ADD'
                L(t.outputs['Color'], ma.inputs[0]); ma.inputs[1].default_value = (2, 2, 2); ma.inputs[2].default_value = (-1, -1, -1)
                st = N('ShaderNodeSeparateXYZ'); L(ma.outputs[0], st.inputs[0])
                cmb = N('ShaderNodeCombineXYZ')
                if i == 0:
                    L(st.outputs[1], cmb.inputs[1]); L(st.outputs[0], cmb.inputs[2])
                elif i == 1:
                    L(st.outputs[0], cmb.inputs[0]); L(st.outputs[1], cmb.inputs[2])
                else:
                    L(st.outputs[0], cmb.inputs[0]); L(st.outputs[1], cmb.inputs[1])
                sc = N('ShaderNodeVectorMath'); sc.operation = 'SCALE'
                L(cmb.outputs[0], sc.inputs[0]); L(w[i].outputs[0], sc.inputs['Scale'])
                if acc is None:
                    acc = sc
                else:
                    ad = N('ShaderNodeVectorMath'); L(acc.outputs[0], ad.inputs[0]); L(sc.outputs[0], ad.inputs[1]); acc = ad
            k = N('ShaderNodeVectorMath'); k.operation = 'SCALE'; L(acc.outputs[0], k.inputs[0])
            k.inputs['Scale'].default_value = spec.get('normal_strength', 1.0)
            ad = N('ShaderNodeVectorMath'); L(k.outputs[0], ad.inputs[0]); L(geo.outputs['Normal'], ad.inputs[1])
            nz = N('ShaderNodeVectorMath'); nz.operation = 'NORMALIZE'; L(ad.outputs[0], nz.inputs[0])
            L(nz.outputs[0], bsdf.inputs['Normal'])
    bsdf.inputs['Metallic'].default_value = 0.0
    bi = N('ShaderNodeTexImage'); bi.image = bake_img
    nt.nodes.active = bi


src_cols = {}
for s in me.material_slots:
    m = s.material
    for n in m.node_tree.nodes:
        if n.type == 'BSDF_PRINCIPLED':
            src_cols[m.name] = list(n.inputs['Base Color'].default_value)

sc = bpy.context.scene
sc.render.engine = 'CYCLES'
sc.cycles.device = 'CPU'
sc.cycles.samples = 1
sc.render.bake.margin = 12
sc.render.bake.use_selected_to_active = False


def new_img(tag, colour):
    im = bpy.data.images.new(NAME + '_' + tag, RES, RES, alpha=False, float_buffer=not colour)
    im.colorspace_settings.name = 'sRGB' if colour else 'Non-Color'
    return im


def bake(kind, tag, real, colour, **kw):
    im = new_img(tag, colour)
    for s in L0.material_slots:
        spec = dict(cfg['mats'].get(s.material.name, {}))
        spec['_src'] = src_cols.get(s.material.name, [0.5, 0.5, 0.5, 1])
        build_mat(s.material, spec, real, im)
    bpy.ops.object.select_all(action='DESELECT')
    L0.select_set(True)
    bpy.context.view_layer.objects.active = L0
    bpy.ops.object.bake(type=kind, **kw)
    a = np.empty(RES * RES * 4, dtype=np.float32)
    im.pixels.foreach_get(a)
    lap('bake_' + tag)
    return im, a.reshape(RES, RES, 4)


_, alb = bake('DIFFUSE', 'alb', True, True, pass_filter={'COLOR'})
_, sty = bake('DIFFUSE', 'sty', False, True, pass_filter={'COLOR'})
_, rgh = bake('ROUGHNESS', 'rgh', True, False)
_, nrm = bake('NORMAL', 'nrm', True, False, normal_space='TANGENT')
sc.cycles.samples = cfg.get('ao_samples', 64)
_, ao = bake('AO', 'ao', True, False)

# ---- a second set under part of a material (the raptor's scaly snout and shanks under its plumage) ----------------
# "under": {a spec, "where": [{"box01": [[x0, y0, z0], [x1, y1, z1]], "soft01": s}]} on a material: the real maps are
# baked again with the under spec in its place, and blended in by a mask of rest position (in the source's extent, the
# frame of the meta's materials) feathered by soft01, so the change follows the surface, not the cage's faces.
UNDER = {k: v['under'] for k, v in cfg['mats'].items() if v.get('under')}


def bake_emit(tag, make):
    im = bpy.data.images.new(NAME + '_' + tag, RES, RES, alpha=False, float_buffer=True)
    im.colorspace_settings.name = 'Non-Color'
    for s in L0.material_slots:
        nt = s.material.node_tree
        nt.nodes.clear()
        out = nt.nodes.new('ShaderNodeOutputMaterial')
        em = nt.nodes.new('ShaderNodeEmission')
        nt.links.new(em.outputs[0], out.inputs[0])
        make(s.material.name, nt, em)
        bi = nt.nodes.new('ShaderNodeTexImage'); bi.image = im
        nt.nodes.active = bi
    sc.cycles.samples = 1
    bpy.ops.object.bake(type='EMIT')
    a = np.empty(RES * RES * 4, dtype=np.float32)
    im.pixels.foreach_get(a)
    lap('bake_' + tag)
    return a.reshape(RES, RES, 4)


if UNDER:
    def pos01(name, nt, em):
        g = nt.nodes.new('ShaderNodeNewGeometry')
        sb = nt.nodes.new('ShaderNodeVectorMath'); sb.operation = 'SUBTRACT'; sb.inputs[1].default_value = lo
        dv = nt.nodes.new('ShaderNodeVectorMath'); dv.operation = 'DIVIDE'; dv.inputs[1].default_value = ext
        nt.links.new(g.outputs['Position'], sb.inputs[0]); nt.links.new(sb.outputs[0], dv.inputs[0])
        nt.links.new(dv.outputs[0], em.inputs['Color'])
    P01 = bake_emit('pos01', pos01)
    mask = np.zeros((RES, RES), dtype=np.float32)
    def sstep(a, b, x):
        t = np.clip((x - a) / max(b - a, 1e-6), 0, 1)
        return t * t * (3 - 2 * t)

    for mname, u in UNDER.items():
        def flag(name, nt, em, m=mname):
            em.inputs['Color'].default_value = (1, 1, 1, 1) if name == m else (0, 0, 0, 1)
        FL = bake_emit('flag', flag)[..., 0]
        for w in u.get('where', []):
            a0, b0 = w['box01']
            s = w.get('soft01', 0.02)
            mb = np.ones((RES, RES), dtype=np.float32)
            for i in range(3):
                x = P01[..., i]
                if a0[i] > 0:
                    mb *= sstep(a0[i] - s, a0[i] + s, x)
                if b0[i] < 1:
                    mb *= 1 - sstep(b0[i] - s, b0[i] + s, x)
            mask = np.maximum(mask, mb * FL)
    keep = cfg['mats']
    cfg['mats'] = dict(keep)
    for mname, u in UNDER.items():
        cfg['mats'][mname] = {k: v for k, v in u.items() if k != 'where'}
    sc.cycles.samples = 1
    _, alb2 = bake('DIFFUSE', 'alb_under', True, True, pass_filter={'COLOR'})
    _, rgh2 = bake('ROUGHNESS', 'rgh_under', True, False)
    _, nrm2 = bake('NORMAL', 'nrm_under', True, False, normal_space='TANGENT')
    cfg['mats'] = keep
    m4 = mask[..., None]
    alb = alb * (1 - m4) + alb2 * m4
    rgh = rgh * (1 - m4) + rgh2 * m4
    v = (nrm[..., :3] * 2 - 1) * (1 - m4) + (nrm2[..., :3] * 2 - 1) * m4
    v /= np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-6)
    nrm = nrm.copy(); nrm[..., :3] = v * 0.5 + 0.5
    meta['under'] = {k: {'tex': u.get('tex'), 'where': u.get('where')} for k, u in UNDER.items()}
    meta['under_cover'] = round(float(mask.mean()), 4)

aok = cfg.get('ao_strength', 0.55)
aof = 1.0 - aok + aok * ao[..., :1]


def down(arr, size, normal=False):
    # baked at RES, shipped at size (the native-kit memory rule: 1K albedo and normal, 512 ORM): box-filtered
    k = arr.shape[0] // size
    a = arr.reshape(size, k, size, k, 4).mean(axis=(1, 3))
    if normal:
        v = a[..., :3] * 2 - 1
        v /= np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-6)
        a[..., :3] = v * 0.5 + 0.5
    return a


def save(arr, tag, fmt, colour):
    n = arr.shape[0]
    im = bpy.data.images.new(NAME + '_' + tag + '_out', n, n, alpha=False, float_buffer=False)
    im.colorspace_settings.name = 'sRGB' if colour else 'Non-Color'
    a = np.clip(arr, 0, 1).astype(np.float32)
    a[..., 3] = 1.0
    im.pixels.foreach_set(a.ravel())
    ext = '.jpg' if fmt == 'JPEG' else '.png'
    im.filepath_raw = os.path.join(OUT, NAME + '_' + tag + ext)
    im.file_format = fmt
    if fmt == 'JPEG':
        sc.render.image_settings.quality = 92
    im.save()
    return im


A = alb.copy(); A[..., :3] *= aof
St = sty.copy(); St[..., :3] *= aof
orm = np.zeros_like(alb)
orm[..., 0] = ao[..., 0]; orm[..., 1] = rgh[..., 0]; orm[..., 2] = 0.0
SHIP = cfg.get('ship_res', 1024)
im_alb = save(down(A, SHIP), 'albedo', 'JPEG', True)
save(down(St, SHIP), 'styl_albedo', 'JPEG', True)
im_nrm = save(down(nrm, SHIP, normal=True), 'normal', 'PNG', False)
im_orm = save(down(orm, SHIP // 2), 'orm', 'PNG', False)
meta['maps'] = {'baked': RES, 'albedo_normal': SHIP, 'orm': SHIP // 2}
lap('maps')


# ---- feathers: quill cards from the library's feather cards, rooted on LOD0, each skinned to its bone ----------------
# "feathers": {"sets": {name: {"card": library card set, "ramp": [dark, mid, light] sRGB, "mode": "barred" | "lum"}},
#              "rows": [{"set", "chain": [bones], "mirror", "n", "t": [t0, t1], "len": [m at t0, m at t1],
#                        "dir": [[x, y, z] at t0, at t1], "face": card normal, "out": root ray, "droop", "seed"}]}
# Directions are in the import's frame (+x the left side, -y the snout, +z up); a mirrored row is drawn again with x
# negated on the ".R" bones. Each card is one feather cut from the set's card (its alpha's connected parts), retinted
# by the ramp, three segments long so it droops, rooted a little under the surface along -dir. Built after the bake
# so their quads cast no square AO onto the skin. One object, "<name>_Feathers", alpha-clipped and double-sided.
def card_parts(a, cells=128, thr=0.3):
    h = a.shape[0]
    k = h // cells
    m = a[..., 3].reshape(cells, k, cells, k).mean(axis=(1, 3)) > thr
    lab = -np.ones(m.shape, dtype=np.int32)
    parts = []
    for y0 in range(cells):
        for x0 in range(cells):
            if not m[y0, x0] or lab[y0, x0] >= 0:
                continue
            st = [(y0, x0)]; lab[y0, x0] = len(parts); ys = []; xs = []
            while st:
                y, x = st.pop(); ys.append(y); xs.append(x)
                for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    yy, xx = y + dy, x + dx
                    if 0 <= yy < cells and 0 <= xx < cells and m[yy, xx] and lab[yy, xx] < 0:
                        lab[yy, xx] = len(parts); st.append((yy, xx))
            if len(ys) > 40:
                parts.append([min(xs) / cells, min(ys) / cells, (max(xs) + 1) / cells, (max(ys) + 1) / cells])
            else:
                parts.append(None)
    return [p for p in parts if p]


def make_feathers(fc):
    import random
    from mathutils.bvhtree import BVHTree
    sets = list(fc['sets'].items())
    half = 512
    atlas = np.zeros((half, half * len(sets), 4), dtype=np.float32)
    rects = {}
    for i, (sname, sp) in enumerate(sets):
        im = bpy.data.images.load(os.path.join(LIB, sp['card'], 'albedo.png'))
        im.colorspace_settings.name = 'sRGB'
        n = im.size[0]
        a = np.empty(n * n * 4, dtype=np.float32); im.pixels.foreach_get(a); a = a.reshape(n, n, 4)
        parts = card_parts(a)
        k = n // half
        a[..., :3] *= a[..., 3:]                                  # premultiplied for the box filter
        a = a.reshape(half, k, half, k, 4).mean(axis=(1, 3))
        rgb, al = a[..., :3], a[..., 3:]
        rgb = rgb / np.maximum(al, 1e-4)                          # un-premultiply the edge
        lum = rgb @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
        if sp.get('mode', 'lum') == 'barred':                     # rust bars light, blue bars dark, tips lightest
            t = np.clip(0.5 + (rgb[..., 0] - rgb[..., 2]) * 0.9 + (lum - 0.35) * 0.9, 0, 1)
        else:
            t = np.clip(lum * 1.15, 0, 1)
        d, mid, li = (np.array(srgb_to_lin(c), dtype=np.float32) for c in sp['ramp'])
        t = t[..., None]
        col = np.where(t < 0.5, d + (mid - d) * (t * 2), mid + (li - mid) * (t * 2 - 1))
        col = np.where(al > 0.02, col, mid)                       # no dark fringe where the mips blend
        atlas[:, i * half:(i + 1) * half, :3] = col
        atlas[:, i * half:(i + 1) * half, 3:] = al
        rects[sname] = [[(i + r[0]) / len(sets), r[1], (i + r[2]) / len(sets), r[3]] for r in parts]
    aim = bpy.data.images.new(NAME + '_feathers', half * len(sets), half, alpha=True, float_buffer=False)
    aim.colorspace_settings.name = 'sRGB'
    aim.pixels.foreach_set(np.clip(atlas, 0, 1).ravel())
    aim.filepath_raw = os.path.join(OUT, NAME + '_feathers.png'); aim.file_format = 'PNG'; aim.save()
    aim.alpha_mode = 'STRAIGHT'

    fm_ = bpy.data.materials.new(NAME + '_feathers'); fm_.use_nodes = True
    ft = fm_.node_tree; bs = ft.nodes['Principled BSDF']
    tx = ft.nodes.new('ShaderNodeTexImage'); tx.image = aim
    ft.links.new(tx.outputs['Color'], bs.inputs['Base Color'])
    rd = ft.nodes.new('ShaderNodeMath'); rd.operation = 'ROUND'            # glTF MASK, cutoff 0.5
    ft.links.new(tx.outputs['Alpha'], rd.inputs[0]); ft.links.new(rd.outputs[0], bs.inputs['Alpha'])
    bs.inputs['Roughness'].default_value = fc.get('rough', 0.72)
    fm_.use_backface_culling = False

    dg = bpy.context.evaluated_depsgraph_get()
    bvh = BVHTree.FromObject(L0, dg)
    mw = L0.matrix_world; mwi = mw.inverted()
    groups = {g.name for g in me.vertex_groups}
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new('UVMap'); dl = bm.verts.layers.deform.verify()
    gidx = {}
    ncards = 0
    for row in fc['rows']:
        rng = random.Random(row.get('seed', 7))
        sides = (1, -1) if row.get('mirror') else (1,)
        for sx in sides:
            def bname(b):
                for c in ((b + ('.L' if sx > 0 else '.R')), b):
                    if c in arm.data.bones:
                        return c
                raise SystemExit('no bone ' + b)
            segs = []
            for b in row['chain']:
                bb = arm.data.bones[bname(b)]
                segs.append((bb, arm.matrix_world @ bb.head_local, arm.matrix_world @ bb.tail_local))
            total = sum((t - h).length for _, h, t in segs)
            mir = Vector((sx, 1, 1))
            for j in range(row['n']):
                f = j / max(row['n'] - 1, 1)
                t = row['t'][0] + (row['t'][1] - row['t'][0]) * f
                s_at = t * total
                for bb, h, tl in segs:
                    ln = (tl - h).length
                    if s_at <= ln or bb is segs[-1][0]:
                        P = h + (tl - h) * min(1.0, s_at / max(ln, 1e-6)); bone = bb
                        break
                    s_at -= ln
                while bone.name not in groups and bone.parent:
                    bone = bone.parent
                dv = [row['dir'][0][i] + (row['dir'][1][i] - row['dir'][0][i]) * f for i in range(3)]
                D = Vector(dv) * mir; D.normalize()
                Fc = (Vector(row['face']) * mir).normalized()
                jit = math.radians(row.get('jitter_deg', 6))
                D = (D + Fc.cross(D) * rng.uniform(-jit, jit) + Fc * rng.uniform(-jit, jit) * 0.5).normalized()
                O = (Vector(row['out']) * mir).normalized()
                hit = bvh.ray_cast(mwi @ P, (mwi.to_3x3() @ O).normalized())
                R = (mw @ hit[0]) if hit[0] is not None else P
                L = (row['len'][0] + (row['len'][1] - row['len'][0]) * f) * rng.uniform(0.9, 1.1) / S
                R = R - D * (row.get('sink', 0.04) / S) + Fc * (0.004 * j / S)   # under the skin, and layered
                rc = rng.choice(rects[row['set']])
                aspect = (rc[2] - rc[0]) * len(sets) / max(rc[3] - rc[1], 1e-6)   # the atlas is half x n wide
                Wd = L * aspect * row.get('width', 1.0)
                Wv = Fc.cross(D).normalized()
                droop = Vector((0, 0, -row.get('droop', 0.0)))
                vs = []
                for u in (0.0, 0.35, 0.7, 1.0):
                    c = R + D * L * u + droop * L * u * u
                    for e in (-0.5, 0.5):
                        v = bm.verts.new(c + Wv * Wd * e)
                        gi = gidx.setdefault(bone.name, len(gidx))
                        v[dl][gi] = 1.0
                        vs.append((v, (rc[0] if e < 0 else rc[2]), rc[1] + (rc[3] - rc[1]) * u))
                for q in range(3):
                    a0, a1, b0, b1 = vs[q * 2], vs[q * 2 + 1], vs[q * 2 + 2], vs[q * 2 + 3]
                    fa = bm.faces.new([a0[0], a1[0], b1[0], b0[0]])
                    for l, src in zip(fa.loops, (a0, a1, b1, b0)):
                        l[uvl].uv = (src[1], src[2])
                ncards += 1
    fo = bpy.data.objects.new(NAME + '_Feathers', bpy.data.meshes.new(NAME + '_Feathers'))
    for nm_, gi in sorted(gidx.items(), key=lambda kv: kv[1]):
        fo.vertex_groups.new(name=nm_)
    bm.to_mesh(fo.data); bm.free()
    fo.data.materials.append(fm_)
    fo.data.shade_smooth()
    bpy.context.collection.objects.link(fo)
    fo.parent = arm; fo.matrix_parent_inverse = arm.matrix_world.inverted()
    fo.modifiers.new('arm', 'ARMATURE').object = arm
    meta['feathers'] = {'cards': ncards, 'tris': tris(fo), 'parts': {k: len(v) for k, v in rects.items()},
                        'atlas': [half * len(sets), half]}
    return fo


FEATH = make_feathers(cfg['feathers']) if cfg.get('feathers') else None
lap('feathers')

# ---- the final material and the care GLB ---------------------------------------------------------------------------
fm = bpy.data.materials.new(NAME + '_skin')
fm.use_nodes = True
nt = fm.node_tree
nt.nodes.clear()
out = nt.nodes.new('ShaderNodeOutputMaterial')
b = nt.nodes.new('ShaderNodeBsdfPrincipled')
nt.links.new(b.outputs[0], out.inputs[0])
ta = nt.nodes.new('ShaderNodeTexImage'); ta.image = im_alb
nt.links.new(ta.outputs['Color'], b.inputs['Base Color'])
to = nt.nodes.new('ShaderNodeTexImage'); to.image = im_orm
so = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(to.outputs['Color'], so.inputs[0])
nt.links.new(so.outputs[1], b.inputs['Roughness']); nt.links.new(so.outputs[2], b.inputs['Metallic'])
tnm = nt.nodes.new('ShaderNodeTexImage'); tnm.image = im_nrm
nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(tnm.outputs['Color'], nm.inputs['Color'])
nt.links.new(nm.outputs['Normal'], b.inputs['Normal'])
for o in (L0, L1, L2):
    o.data.materials.clear()
    o.data.materials.append(fm)
    for p in o.data.polygons:
        p.material_index = 0
me.hide_render = False
export(os.path.join(OUT, NAME + '_care.glb'), [arm, L0, L1, L2] + [o for o in (EYES, FEATH) if o])
lap('care_export')
meta['times_s'] = times
json.dump(meta, open(os.path.join(OUT, NAME + '_meta.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
print('CARE DONE', json.dumps(meta['tris']))
