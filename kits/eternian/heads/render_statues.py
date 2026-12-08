# The statue sheet (HEADS.md, "Statues"): make_statue.py's statues in the library's stones, box-projected. Cycles, CPU.
#   blender -b --factory-startup --python kits/eternian/heads/render_statues.py -- <statue dir> <out png> [name ...]
import bpy, os, sys, json, math
from mathutils import Matrix
args = sys.argv[sys.argv.index('--') + 1:]
SRC, OUT = os.path.abspath(args[0]), os.path.abspath(args[1])   # Blender reads a relative path from the drive's root
NAMES = args[2:] or sorted(f[:-5] for f in os.listdir(SRC) if f.endswith('.json'))
LIB = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'core', 'materials', 'library')
STONES = ['stone.alabaster', 'stone.chiselled']   # stone.cut.b draws ashlar courses: wrong on a figure

sc = bpy.context.scene
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = 64; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'AgX'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (0.34, 0.36, 0.40, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 0.6
for rot, e in (((math.radians(48), 0, math.radians(-40)), 3.8), ((math.radians(70), 0, math.radians(150)), 1.0)):
    L = bpy.data.lights.new('sun', 'SUN'); L.energy = e; L.angle = math.radians(6)
    o = bpy.data.objects.new('sun', L); o.rotation_euler = rot; sc.collection.objects.link(o)

def stone(lib):
    if lib in bpy.data.materials: return bpy.data.materials[lib]
    m = bpy.data.materials.new(lib); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    tc = nt.nodes.new('ShaderNodeTexCoord'); mp = nt.nodes.new('ShaderNodeMapping')
    mp.inputs['Scale'].default_value = (1.6, 1.6, 1.6); nt.links.new(tc.outputs['Object'], mp.inputs[0])
    def img(f, data):
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(LIB, lib, f))
        t.projection = 'BOX'; t.projection_blend = 0.25
        if data: t.image.colorspace_settings.name = 'Non-Color'
        nt.links.new(mp.outputs[0], t.inputs[0]); return t
    nt.links.new(img('albedo.jpg', False).outputs[0], b.inputs['Base Color'])
    nt.links.new(img('roughness.png', True).outputs[0], b.inputs['Roughness'])
    nm = nt.nodes.new('ShaderNodeNormalMap'); nm.inputs['Strength'].default_value = 0.6
    nt.links.new(img('normal.jpg', True).outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
    return m

def label(text, x, z):
    cu = bpy.data.curves.new('t', 'FONT'); cu.body = text; cu.size = 0.075; cu.align_x = 'CENTER'
    o = bpy.data.objects.new('t', cu); sc.collection.objects.link(o)
    o.location = (x, -1.2, z); o.rotation_euler = (math.radians(90), 0, 0)
    m = bpy.data.materials.new('txt'); m.use_nodes = True; nt = m.node_tree
    em = nt.nodes.new('ShaderNodeEmission'); em.inputs[1].default_value = 1.5
    nt.links.new(em.outputs[0], nt.nodes['Material Output'].inputs[0]); cu.materials.append(m)

S = 1.15
for n, name in enumerate(NAMES):
    D = json.load(open(os.path.join(SRC, name + '.json'), encoding='utf-8'))
    P = D['pos']; vs = [tuple(P[i:i + 3]) for i in range(0, len(P), 3)]
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], [(i, i + 1, i + 2) for i in range(0, len(vs), 3)]); me.update()
    o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
    o.data.materials.append(stone(STONES[n % len(STONES)]))
    o.matrix_world = Matrix.Translation((n * S, 0, 0)) @ Matrix.Rotation(math.radians(-28), 4, 'Z')
    label('%s\n%s, %s robe\n%d tris (robe %d)' % (D['note'].split(',')[0] + ', ' + D['note'].split(', ')[1],
          D['pose'], D['style'], len(P) // 9, D['parts']['robe']), n * S, -0.36)
cam = bpy.data.cameras.new('cam'); cam.type = 'ORTHO'; cam.ortho_scale = max(2.6, len(NAMES) * S + .1)
co = bpy.data.objects.new('cam', cam); sc.collection.objects.link(co); sc.camera = co
co.location = ((len(NAMES) - 1) * S / 2, -10, 0.72); co.rotation_euler = (math.radians(90), 0, 0)
sc.render.resolution_x = max(900, int(len(NAMES) * 520)); sc.render.resolution_y = int(sc.render.resolution_x * 2.75 / cam.ortho_scale)
sc.render.filepath = OUT; bpy.ops.render.render(write_still=True)
print('SHEET', OUT, NAMES)
