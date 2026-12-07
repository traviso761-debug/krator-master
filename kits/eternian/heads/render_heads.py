# The MPFB head study's comparison sheets (HEADS.md): the kit's faceted head beside the MPFB prototype's levels of
# detail, and the people sheet (six MPFB heads in the kit's metals, one under the kit's stepped crown). Cycles on the
# CPU, so it needs no GPU lane.
#   blender -b --factory-startup --python kits/eternian/heads/render_heads.py -- <proto dir> <out dir> [compare|people]
import bpy, os, sys, json, math
from mathutils import Vector, Matrix
args = sys.argv[sys.argv.index('--') + 1:]
PROTO, OUT = args[0], args[1]
SHEETS = args[2:] or ['compare', 'people']
os.makedirs(OUT, exist_ok=True)

METAL = {'bronze': ((0.50, 0.30, 0.14), 1.0, 0.32), 'gold': ((0.83, 0.62, 0.25), 1.0, 0.25),
         'silver': ((0.80, 0.80, 0.82), 1.0, 0.25), 'gunmetal': ((0.22, 0.23, 0.25), 1.0, 0.35),
         'stone': ((0.55, 0.53, 0.49), 0.0, 0.8), 'terracotta': ((0.55, 0.26, 0.15), 0.0, 0.7)}

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = 48; sc.cycles.use_denoising = True
    sc.render.film_transparent = False; sc.view_settings.view_transform = 'AgX'
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (0.32, 0.34, 0.38, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 0.7
    for rot, e in (((math.radians(50), 0, math.radians(-35)), 3.5), ((math.radians(70), 0, math.radians(150)), 1.2)):
        L = bpy.data.lights.new('sun', 'SUN'); L.energy = e; L.angle = math.radians(8)
        o = bpy.data.objects.new('sun', L); o.rotation_euler = rot; sc.collection.objects.link(o)
    return sc

def material(kind):
    name = 'm_' + kind
    if name in bpy.data.materials: return bpy.data.materials[name]
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']; c, met, r = METAL[kind]
    b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Metallic'].default_value = met; b.inputs['Roughness'].default_value = r
    return m

def mesh_from_tris(name, pos):
    """a kit-frame triangle list (y up, face +z) as a Blender mesh (z up, face -y)"""
    vs = [(pos[i], -pos[i + 2], pos[i + 1]) for i in range(0, len(pos), 3)]
    fs = [(i, i + 1, i + 2) for i in range(0, len(vs), 3)]
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], fs); me.update()
    bm_merge(me)
    return me

def bm_merge(me):
    import bmesh
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bm.to_mesh(me); bm.free()

def read_obj(path):
    pos, vs = [], []
    for line in open(path, encoding='utf-8'):
        if line.startswith('v '): vs.append([float(t) for t in line.split()[1:4]])
        elif line.startswith('f '):
            for t in line.split()[1:4]: pos += vs[int(t) - 1]
    return pos

def place(name, pos, kind, x, z, turn=0.0, smooth=False):
    me = mesh_from_tris(name, pos)
    for p in me.polygons: p.use_smooth = smooth
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(material(kind))
    o.matrix_world = Matrix.Translation((x, 0, z)) @ Matrix.Rotation(turn, 4, 'Z')
    return o

def label(text, x, z, size=0.09):
    cu = bpy.data.curves.new('t', 'FONT'); cu.body = text; cu.size = size; cu.align_x = 'CENTER'
    o = bpy.data.objects.new('t', cu); bpy.context.scene.collection.objects.link(o)
    o.location = (x, -0.6, z); o.rotation_euler = (math.radians(90), 0, 0)
    m = bpy.data.materials.new('txt'); m.use_nodes = True; nt = m.node_tree
    em = nt.nodes.new('ShaderNodeEmission'); em.inputs[0].default_value = (1, 1, 1, 1); em.inputs[1].default_value = 1.5
    nt.links.new(em.outputs[0], nt.nodes['Material Output'].inputs[0]); cu.materials.append(m)

def camera(sc, cx, cz, width, res):
    cam = bpy.data.cameras.new('cam'); cam.type = 'ORTHO'; cam.ortho_scale = width
    o = bpy.data.objects.new('cam', cam); sc.collection.objects.link(o)
    o.location = (cx, -10, cz); o.rotation_euler = (math.radians(90), 0, 0); sc.camera = o
    sc.render.resolution_x, sc.render.resolution_y = res

def tris(path): return json.load(open(path, encoding='utf-8'))['pos']

TURN = math.radians(-38)    # the three-quarter view: the face turned to the viewer's left

if 'compare' in SHEETS:
    sc = reset()
    cols = [('faceted head (kit)\n396 tris', read_obj(os.path.join(PROTO, 'et-head-7.obj')), False),
            ('MPFB, 400 tris\nflat', tris(os.path.join(PROTO, 'mpfb-head-A-400.json')), False),
            ('MPFB, 1200 tris\nflat', tris(os.path.join(PROTO, 'mpfb-head-A-1200.json')), False),
            ('MPFB, 3000 tris\nflat', tris(os.path.join(PROTO, 'mpfb-head-A-3000.json')), False),
            ('MPFB, planar pass\n%d tris' % (len(tris(os.path.join(PROTO, 'mpfb-head-A-planar.json'))) // 9),
             tris(os.path.join(PROTO, 'mpfb-head-A-planar.json')), False),
            ('MPFB, 3000 tris\nsmooth', tris(os.path.join(PROTO, 'mpfb-head-A-3000.json')), True)]
    S = 1.35
    for i, (t, pos, sm) in enumerate(cols):
        x = i * S
        place('f%d' % i, pos, 'bronze', x, 1.55, 0, sm)
        place('q%d' % i, pos, 'bronze', x, 0.0, TURN, sm)
        label(t, x, -0.52)
    camera(sc, (len(cols) - 1) * S / 2, 0.95, len(cols) * S + .1, (2200, 1360))
    sc.render.filepath = os.path.join(OUT, 'heads-compare.png'); bpy.ops.render.render(write_still=True)

def cast_grid(level, fname, turn):
    """the twelve cast heads (make_head.py --set cast) at one level, six to a row, in the kit's metals"""
    sc = reset()
    heads = json.load(open(os.path.join(PROTO, 'heads.json'), encoding='utf-8'))
    metals = ['bronze', 'gold', 'silver', 'gunmetal', 'stone', 'terracotta']
    S, ROW = 1.15, 1.95
    for i, k in enumerate(heads):
        x = (i % 6) * S; z = -(i // 6) * ROW
        pos = tris(os.path.join(PROTO, 'mpfb-head-%s-%s.json' % (k, level)))
        place('c' + k, pos, metals[(i + i // 6) % len(metals)], x, z, turn)
        label('%s: %s\n%d tris' % (k, heads[k]['note'].split(', ', 1)[1], len(pos) // 9), x, z - .55, .07)
    camera(sc, 2.5 * S, -ROW / 2 + .25, 6 * S + .1, (2200, 1500))
    sc.render.filepath = os.path.join(OUT, fname); bpy.ops.render.render(write_still=True)

if 'cast' in SHEETS: cast_grid('planar', 'cast-planar.png', TURN * .55)
if 'cast400' in SHEETS: cast_grid('400', 'cast-400.png', TURN * .55)

if 'people' in SHEETS:
    sc = reset()
    heads = json.load(open(os.path.join(PROTO, 'heads.json'), encoding='utf-8'))
    metals = ['bronze', 'gold', 'silver', 'gunmetal', 'stone', 'terracotta']
    keys = sorted(heads)
    S = 1.25
    for i, k in enumerate(keys):
        x = i * S; pos = tris(os.path.join(PROTO, 'mpfb-head-%s-1200.json' % k))
        place('p' + k, pos, metals[i % len(metals)], x, 1.75, TURN * .6)
        label(heads[k]['note'].split(':')[0].replace(', ', '\n', 1) + '\n1200 tris', x, 1.1, .075)
    # row two: the kit's stepped crown on the MPFB head as the generator places it, narrowed to the real head's width,
    # and on the faceted head it was drawn for; then the planar pass on two people
    step = read_obj(os.path.join(PROTO, 'et-head-7-step.obj'))
    a = tris(os.path.join(PROTO, 'mpfb-head-A-1200.json'))
    nar = [v * (.78 if j % 3 == 0 else 1.0) for j, v in enumerate(step)]   # the crown narrowed to the real head's width
    row = [('stepped crown as drawn', [(a, 'gold'), (step, 'gold')]),
           ('crown narrowed 0.78', [(a, 'gold'), (nar, 'gold')]),
           ('faceted head + crown', [(read_obj(os.path.join(PROTO, 'et-head-7.obj')), 'gold'), (step, 'gold')])]
    for k, m in (('C', 'stone'), ('B', 'bronze')):
        pp = tris(os.path.join(PROTO, 'mpfb-head-%s-planar.json' % k))
        row.append(('%s, planar pass\n%d tris' % (heads[k]['note'].split(':')[0], len(pp) // 9), [(pp, m)]))
    for i, (t, parts) in enumerate(row):
        x = (i + .5) * S
        for n, (pos, m) in enumerate(parts): place('r%d_%d' % (i, n), pos, m, x, -0.65, TURN)
        label(t, x, -1.25, .075)
    camera(sc, (len(keys) - 1) * S / 2, 0.55, len(keys) * S + .2, (2200, 1400))
    sc.render.filepath = os.path.join(OUT, 'heads-people.png'); bpy.ops.render.render(write_still=True)
