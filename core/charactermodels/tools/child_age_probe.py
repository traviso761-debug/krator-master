# Headless: blender -b --python tools/child_age_probe.py -- <male|female> <out dir> [items id,id,...]
# The child-bodies spike (CHILDREN.md, 2026-12-13): MPFB2's own age macro below the kit's range. Builds the body as
# mpfb_build.py does (same macro, rig, skin, brows, lashes, eyes), loads only the few library items named, and records,
# per child age, how far every vertex of every mesh and each joint moves from the adult base (age 0.5: 25 years), the
# way mpfb_build.py records a slider end (morphs.npz: targets, bones, d_<mesh>). Also writes measures.json: stature,
# head, leg, arm and shoulder measures per age. Nothing in the kit changes: child_spike.py packs these as extra targets
# into a copy of the pieces for the spike page.
import bpy, addon_utils, os, sys, json
import numpy as np
addon_utils.enable('bl_ext.user_default.mpfb', default_set=True)
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService
from bl_ext.user_default.mpfb.services.assetservice import AssetService
from bl_ext.user_default.mpfb.entities.objectproperties import HumanObjectProperties

args = sys.argv[sys.argv.index('--') + 1:]
body, OUT = args[0], args[1]
os.makedirs(OUT, exist_ok=True)
SETUP = {
    'male': {'skin': 'young_caucasian_male/young_caucasian_male.mhmat', 'macro': {'gender': 1.0, 'muscle': 0.6, 'height': 0.55},
             'items': ['voth_m_trade_kilt', 'short02'],
             'always': [('eyebrows', 'eyebrow001'), ('eyelashes', 'eyelashes01'), ('eyes', 'low-poly')]},
    'female': {'skin': 'young_caucasian_female/young_caucasian_female.mhmat', 'macro': {'gender': 0.0, 'muscle': 0.55, 'height': 0.5},
               'always': [('eyebrows', 'eyebrow002'), ('eyelashes', 'eyelashes02'), ('eyes', 'low-poly')],
               'items': ['voth_f_trade_skirt', 'bob02']},
}[body]
ALWAYS = SETUP['always']
ITEM_IDS = args[2].split(',') if len(args) > 2 else SETUP['items']


def years_to_macro(y):
    """MakeHuman's age macro: 0 is 1 year, 0.1875 is 11, 0.5 is 25, 1 is 90 (piecewise linear)"""
    if y <= 11:
        return (y - 1) / 10 * 0.1875
    if y <= 25:
        return 0.1875 + (y - 11) / 14 * 0.3125
    return 0.5 + (y - 25) / 65 * 0.5


AGES = [4, 8, 12, 16]
KIND = {'eyebrows': 'eyebrows', 'eyelashes': 'eyelashes', 'eyes': 'eyes'}
ATYPE = {'clothes': 'Clothes', 'hair': 'Hair', 'eyebrows': 'Eyebrows', 'eyelashes': 'Eyelashes', 'eyes': 'Eyes'}


def find(kind, name):
    for f in AssetService.list_mhclo_assets(kind):
        if os.path.basename(os.path.dirname(f)) == name:
            return f
    return None


for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
macro = TargetService.get_default_macro_info_dict()
macro.update(SETUP['macro'])
base = HumanService.create_human(mask_helpers=True, detailed_helpers=True, extra_vertex_groups=True, feet_on_ground=True,
                                 scale=0.1, macro_detail_dict=macro)
rig = HumanService.add_builtin_rig(base, 'mixamo')


def load(kind, name):
    f = find(kind, name)
    if not f:
        print('MISSING', name)
        return None
    return HumanService.add_mhclo_asset(f, base, asset_type=ATYPE[kind], subdiv_levels=0, material_type='MAKESKIN')


always = [o for o in (load(k, n) for k, n in ALWAYS) if o]
items = {}
for name in ITEM_IDS:
    o = load('clothes', name) or load('hair', name)
    if o:
        items[name] = o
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
    for name, o in list(items.items()) + [('_always%d' % i, o) for i, o in enumerate(always)]:
        out[name] = np.array([to_gl(o.matrix_world @ v.co) for v in o.data.vertices], np.float32)
    out['joints'] = np.array([to_gl(rig.matrix_world @ rig.data.bones[b].head_local) for b in bones], np.float32)
    return out


def refit():
    HumanService.refit(base)
    bpy.context.view_layer.update()


def joint(c, n):
    return c['joints'][bones.index('mixamorig:' + n) if 'mixamorig:' + n in bones else bones.index(n)]


def measures(c):
    """metres, glTF axes (y up): stature, the head (crown to chin), legs, arms, shoulders"""
    P = c['base']
    top, low = float(P[:, 1].max()), float(P[:, 1].min())
    # the chin: the lowest skin point in front of the neck, within 12 cm of the head joint's column
    h = joint(c, 'Head')
    near = (np.abs(P[:, 0] - h[0]) < 0.04) & (P[:, 2] > h[2] + 0.03) & (P[:, 1] > h[1] - 0.20)
    chin = float(P[near, 1].min())
    d = lambda a, b: float(np.linalg.norm(joint(c, a) - joint(c, b)))
    return {'stature': top - low, 'head': top - chin, 'heads_tall': (top - low) / (top - chin),
            'hip_height': float(joint(c, 'LeftUpLeg')[1] - low),
            'leg': d('LeftUpLeg', 'LeftLeg') + d('LeftLeg', 'LeftFoot'), 'thigh': d('LeftUpLeg', 'LeftLeg'), 'shin': d('LeftLeg', 'LeftFoot'),
            'arm': d('LeftArm', 'LeftForeArm') + d('LeftForeArm', 'LeftHand'), 'upper_arm': d('LeftArm', 'LeftForeArm'),
            'forearm': d('LeftForeArm', 'LeftHand'), 'shoulders': d('LeftArm', 'RightArm'),
            'torso': float(joint(c, 'Neck')[1] - joint(c, 'Hips')[1]), 'width': float(P[:, 0].max() - P[:, 0].min())}


refit()
ref = capture()
M = {'25': measures(ref)}
targets, deltas = [], {k: [] for k in ref}
v0 = HumanObjectProperties.get_value('age', entity_reference=base)
print('AGE0', v0)
for y in AGES:
    HumanObjectProperties.set_value('age', years_to_macro(y), entity_reference=base)
    TargetService.reapply_macro_details(base)
    refit()
    cur = capture()
    M[str(y)] = measures(cur)
    targets.append('child:%d' % y)
    for k in ref:
        deltas[k].append(cur[k] - ref[k])
    print('AGE', y, json.dumps({k: round(v, 3) for k, v in M[str(y)].items()}))
HumanObjectProperties.set_value('age', v0, entity_reference=base)
TargetService.reapply_macro_details(base)
refit()
np.savez_compressed(os.path.join(OUT, 'child_morphs.npz'), targets=np.array(targets), bones=np.array(bones),
                    items=np.array(list(items)), **{'d_' + k: np.array(v, np.float32) for k, v in deltas.items()},
                    **{'p_' + k: v for k, v in ref.items()})
json.dump({'body': body, 'ages': M, 'macro': {str(y): years_to_macro(y) for y in AGES}, 'items': list(items)},
          open(os.path.join(OUT, 'measures.json'), 'w', encoding='utf-8', newline='\n'), indent=1)
print('DONE', body, list(items))
