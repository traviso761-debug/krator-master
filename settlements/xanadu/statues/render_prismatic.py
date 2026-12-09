# The Prismatic Orders' sheet (STATUES.md): make_prismatic.py's statues, stone skin, the robe painted the Order's colour,
# gilt ornaments, the Order's enamel. Cycles, CPU.
#   blender -b --factory-startup --python settlements/xanadu/statues/render_prismatic.py -- <statue dir> <out png> [--turn deg] [id ...]
import bpy, os, sys, json, math
from mathutils import Matrix
args = sys.argv[sys.argv.index('--') + 1:]
SRC, OUT = os.path.abspath(args[0]), os.path.abspath(args[1]); rest = args[2:]   # Blender reads a relative path from the drive's root
TURN = 0.0
if '--turn' in rest: i = rest.index('--turn'); TURN = float(rest[i + 1]); del rest[i:i + 2]
ORDER = ['flashing-eye', 'history-monks', 'beacon', 'viridian-thought', 'iridescent', 'azure-dream', 'violet-storm', 'white-lily']
NAMES = rest or [n for n in ORDER if os.path.exists(os.path.join(SRC, n + '.json'))]
LIB = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'core', 'materials', 'library')

bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = 96; sc.cycles.use_denoising = True
sc.view_settings.view_transform = 'AgX'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (0.30, 0.31, 0.36, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 0.8
for rot, e in (((math.radians(50), 0, math.radians(-38)), 3.6), ((math.radians(68), 0, math.radians(150)), 1.0)):
    L = bpy.data.lights.new('sun', 'SUN'); L.energy = e; L.angle = math.radians(8)
    o = bpy.data.objects.new('sun', L); o.rotation_euler = rot; sc.collection.objects.link(o)

def stone(name, lib, tint=None, mix=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    tc = nt.nodes.new('ShaderNodeTexCoord'); mp = nt.nodes.new('ShaderNodeMapping')
    mp.inputs['Scale'].default_value = (1.6, 1.6, 1.6); nt.links.new(tc.outputs['Object'], mp.inputs[0])
    def img(f, data):
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(LIB, lib, f), check_existing=True)
        t.projection = 'BOX'; t.projection_blend = 0.25
        if data: t.image.colorspace_settings.name = 'Non-Color'
        nt.links.new(mp.outputs[0], t.inputs[0]); return t
    a = img('albedo.jpg', False)
    if tint:                      # paint over stone: the stone's grain under the colour
        mx = nt.nodes.new('ShaderNodeMixRGB'); mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1.0
        mx.inputs[2].default_value = tuple(min(1.0, c * (1 - mix) + mix) for c in tint) + (1,)
        nt.links.new(a.outputs[0], mx.inputs[1]); nt.links.new(mx.outputs[0], b.inputs['Base Color'])
    else: nt.links.new(a.outputs[0], b.inputs['Base Color'])
    nt.links.new(img('roughness.png', True).outputs[0], b.inputs['Roughness'])
    nm = nt.nodes.new('ShaderNodeNormalMap'); nm.inputs['Strength'].default_value = 0.6
    nt.links.new(img('normal.jpg', True).outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
    return m

def flat(name, col, metal, rough):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = tuple(col) + (1,); b.inputs['Metallic'].default_value = metal; b.inputs['Roughness'].default_value = rough
    return m

def label(text, x, z):
    cu = bpy.data.curves.new('t', 'FONT'); cu.body = text; cu.size = 0.085; cu.align_x = 'CENTER'
    o = bpy.data.objects.new('t', cu); sc.collection.objects.link(o)
    o.location = (x, -1.6, z); o.rotation_euler = (math.radians(90), 0, 0)
    m = bpy.data.materials.new('txt'); m.use_nodes = True; nt = m.node_tree
    em = nt.nodes.new('ShaderNodeEmission'); em.inputs[1].default_value = 1.5
    nt.links.new(em.outputs[0], nt.nodes['Material Output'].inputs[0]); cu.materials.append(m)

GOLD = flat('gold', (.95, .62, .16), 1.0, .32); S = 1.75; top = 0
for n, name in enumerate(NAMES):
    D = json.load(open(os.path.join(SRC, name + '.json'), encoding='utf-8')); c = D['colour']; top = max(top, D['height'])
    mats = {'skin': stone(name + '-skin', 'stone.alabaster'), 'robe': stone(name + '-robe', 'stone.alabaster', c, .0),
            'stone': stone(name + '-base', 'stone.chiselled'), 'gold': GOLD, 'accent': flat(name + '-enamel', D.get('accent', c), 0.0, .22), 'gem': flat(name + '-gem', D.get('gem', c), 0.0, .1)}
    for part, P in D['parts'].items():
        vs = [tuple(P[i:i + 3]) for i in range(0, len(P), 3)]
        me = bpy.data.meshes.new(name + part); me.from_pydata(vs, [], [(i, i + 1, i + 2) for i in range(0, len(vs), 3)]); me.update()
        o = bpy.data.objects.new(name + part, me); sc.collection.objects.link(o); me.materials.append(mats[part])
        o.matrix_world = Matrix.Translation((n * S, 0, 0)) @ Matrix.Rotation(math.radians(TURN), 4, 'Z')
    label('%s\n%d tris' % (D['name'], sum(D['tris'].values())), n * S, -0.3)
W = len(NAMES) * S; Hh = top + .75
cam = bpy.data.cameras.new('cam'); cam.type = 'ORTHO'; cam.ortho_scale = max(W, Hh)
co = bpy.data.objects.new('cam', cam); sc.collection.objects.link(co); sc.camera = co
co.location = ((len(NAMES) - 1) * S / 2, -12, top / 2 - .15); co.rotation_euler = (math.radians(90), 0, 0)
px = 330 if len(NAMES) > 4 else 560
sc.render.resolution_x = int(W * px); sc.render.resolution_y = int(Hh * px)
sc.render.filepath = OUT; bpy.ops.render.render(write_still=True)
print('SHEET', OUT, NAMES)
