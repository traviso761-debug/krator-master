# Headless: blender -b --python tools/bake_expressions.py -- <male|female> <out dir>
# The expression sliders (group 'Expression'; the owner, 2026-12-02: the Bus Wizard's grin). Builds the body as
# mpfb_build.py does (same macro, helpers and rig, so the vertex order is the kit's), loads the meshes a face expression
# moves (the eyes, brows and lashes, and every library beard and moustache in the kit), applies each expression's
# recipe of MakeHuman expression units (data/targets/expression/units/<race>/, mixed by the body's own ancestry),
# refits, and records how every vertex and joint moved: <out dir>/expressions.npz, in mpfb_build.py's morphs.npz shape
# (targets 'expr:<id>:positive', d_base, d__always<i>, d_<item id>, d_joints). tools/add_expressions.py adds them to
# the kit and its pieces.
import bpy, addon_utils, os, sys, json
import numpy as np
addon_utils.enable('bl_ext.user_default.mpfb', default_set=True)
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService
from bl_ext.user_default.mpfb.services.assetservice import AssetService
from bl_ext.user_default.mpfb.services.locationservice import LocationService
from bl_ext.user_default.mpfb.entities.objectproperties import HumanObjectProperties

body, OUT = sys.argv[sys.argv.index('--') + 1:][:2]
os.makedirs(OUT, exist_ok=True)
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# as mpfb_build.py ITEMS (macro and always): the base must come out vertex for vertex the kit's
BODY = {'male': {'macro': {'gender': 1.0, 'muscle': 0.6, 'height': 0.55},
                 'always': [('eyebrows', 'eyebrow001'), ('eyelashes', 'eyelashes01'), ('eyes', 'low-poly')]},
        'female': {'macro': {'gender': 0.0, 'muscle': 0.55, 'height': 0.5},
                   'always': [('eyebrows', 'eyebrow002'), ('eyelashes', 'eyelashes02'), ('eyes', 'low-poly')]}}[body]
# each expression: MakeHuman expression units and their weights. The grin: the corners pulled up and back (zygomatic),
# the upper lip lifted, the lips just parted (the units' mouth interior has no teeth in the kit: no wider open)
# the talk shapes (KCharFigure / the page's figure mix them while a clip with talk, or the host, says the figure speaks):
# the jaw dropped and the lips parted, the lips rounded (an o, a u), the lips drawn wide (an e, an i), the lips pressed
# shut on m/b/p, the lower lip tucked for f/v/s, plus full eyelid blink and conversational brow lift
EXPRESSIONS = {'grin': {'mouth-corner-puller': 1.0, 'mouth-upward-retraction': 0.5},
               'talk_open': {'mouth-open': 1.0},
               'talk_round': {'mouth-pursing': 0.7, 'mouth-protusion': 0.4},
               'talk_wide': {'mouth-retraction': 1.0},
               'talk_press': {'mouth-lips-press': 1.0, 'mouth-lowerlip-up': 0.5},
               'talk_dent': {'mouth-lowerlip-bite': 0.75, 'mouth-open': 0.22},
               'blink': {'eye-blink-left': 1.0, 'eye-blink-right': 1.0, 'eye-close-left': 1.0, 'eye-close-right': 1.0},
               'brow_up': {'brow-mid-up-left': 0.85, 'brow-mid-up-right': 0.85, 'brow-inner-up': 0.5}}
ATYPE = {'clothes': 'Clothes', 'eyebrows': 'Eyebrows', 'eyelashes': 'Eyelashes', 'eyes': 'Eyes'}

kit = json.load(open(os.path.join(HERE, 'data', 'mpfb_' + body, 'kit.json'), encoding='utf-8'))
beards = [e['id'] for e in kit['items'] if e.get('slot') == 'beard' and e.get('made_by') == 'mpfb']


def find(kind, name):
    for f in AssetService.list_mhclo_assets(kind):
        if os.path.basename(os.path.dirname(str(f))) == name:
            return str(f)
    return None


for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
macro = TargetService.get_default_macro_info_dict()
macro.update(BODY['macro'])
base = HumanService.create_human(mask_helpers=True, detailed_helpers=True, extra_vertex_groups=True, feet_on_ground=True,
                                 scale=0.1, macro_detail_dict=macro)
rig = HumanService.add_builtin_rig(base, 'mixamo')


def load(kind, name):
    f = find(kind, name)
    if not f:
        print('MISSING', name)
        return None
    try:
        return HumanService.add_mhclo_asset(f, base, asset_type=ATYPE[kind], subdiv_levels=0, material_type='MAKESKIN')
    except Exception as e:
        print('FAILED', name, repr(e)[:160])
        return None


always = [load(k, n) for k, n in BODY['always']]
items = {}
for b in beards:
    o = load('clothes', b)
    if o is not None:
        items[b] = o
bones = [b.name for b in rig.data.bones]


def to_gl(v):
    return (v[0], v[2], -v[1])


def capture():
    for m in base.modifiers:
        if m.type == 'MASK':
            m.show_viewport = False
    dep = bpy.context.evaluated_depsgraph_get()
    out = {}
    ev = base.evaluated_get(dep).to_mesh()
    out['base'] = np.array([to_gl(base.matrix_world @ v.co) for v in ev.vertices], np.float32)
    base.evaluated_get(dep).to_mesh_clear()
    for i, o in enumerate(always):
        if o is not None:
            out['_always%d' % i] = np.array([to_gl(o.matrix_world @ v.co) for v in o.data.vertices], np.float32)
    for name, o in items.items():
        out[name] = np.array([to_gl(o.matrix_world @ v.co) for v in o.data.vertices], np.float32)
    out['joints'] = np.array([to_gl(rig.matrix_world @ rig.data.bones[b].head_local) for b in bones], np.float32)
    return out


def refit():
    HumanService.refit(base)
    bpy.context.view_layer.update()


refit()
ref = capture()
race = {r: float(HumanObjectProperties.get_value(r, entity_reference=base)) for r in ('african', 'asian', 'caucasian')}
rs = sum(race.values()) or 1.0
U = os.path.join(LocationService.get_mpfb_data('targets'), 'expression', 'units')
targets, deltas = [], {k: [] for k in ref}
for eid, rec in EXPRESSIONS.items():
    keys = []
    for unit, w in rec.items():
        for r, rw in race.items():
            p = os.path.join(U, r, unit + '.target.gz')
            if os.path.exists(p) and rw > 0:
                keys.append(TargetService.load_target(base, p, weight=w * rw / rs))
            elif rw > 0:
                print('NOFILE', p)
    refit()
    cur = capture()
    targets.append('expr:%s:positive' % eid)
    for k in ref:
        deltas[k].append(cur[k] - ref[k])
    print('EXPR', eid, 'max', float(np.abs(cur['base'] - ref['base']).max()),
          'beards moved', sum(1 for k in items if np.abs(cur[k] - ref[k]).max() > 2e-4), 'of', len(items))
    for kb in keys:
        kb.value = 0.0
refit()
np.savez_compressed(os.path.join(OUT, 'expressions.npz'), targets=np.array(targets), bones=np.array(bones),
                    **{'d_' + k: np.array(v, np.float32) for k, v in deltas.items()})
json.dump({'body': body, 'always': [o.name if o is not None else None for o in always], 'items': sorted(items),
           'race': race}, open(os.path.join(OUT, 'expressions.json'), 'w'), indent=1)
print('DONE', body, len(targets), 'expressions,', len(items), 'beards')
