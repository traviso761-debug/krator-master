#!/usr/bin/env python3
"""Every hand prop and every garment as an item with a weight: godot/data/items/items.json.

    python godot/tools/items_bake.py            (from the repo root)
    python godot/tools/items_bake.py --check    (the same bake, compared with the file: exit 1 if it differs)

A weight is never typed in. A hand prop's is its model's volume times the density of what its kind is made of
(data/items/materials.json: a spear is seven parts in a hundred steel and the rest hardwood), with the kind's solidity
set so the middle model of the kind weighs what a middling one does; so a larger sword weighs more than a smaller one
and a bronze one more than a bone one. A garment's is its cloth's area times the sheet weight of its material (linen
0.34 kg a square metre, mail 9, plate 11). A back piece that is a pack is a container, its inventory page sized by the
model's litres. What each is made of is read from its name. krator/items/kitems.gd reads the result; a piece that is not
in the file (a model missing from this checkout, a piece added later) weighs the middle of its kind or slot there.
"""
import io
import json
import os
import struct
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.normpath(os.path.join(HERE, '..'))
CHARS = os.path.join(GODOT, 'data', 'characters')
OUT = os.path.join(GODOT, 'data', 'items', 'items.json')
MATS = os.path.join(GODOT, 'data', 'items', 'materials.json')

COMP = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NCOMP = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}

# what a thing is made of, read from its id and name: the first word found wins, so the list runs from the particular to
# the general
MAT_WORDS = [
    ('ancient_alloy', ['alloy', 'reactor', 'pylon', 'exo', 'servo', 'cyber', 'mech', 'chassis']),
    ('gold', ['gold', 'gilt', 'gilded', 'aurum']),
    ('silver', ['silver']),
    ('bronze', ['bronze']),
    ('brass', ['brass']),
    ('copper', ['copper']),
    ('obsidian', ['obsidian', 'tachylite', 'flint', 'glassblade']),
    ('mail', ['mail', 'chain', 'hauberk', 'byrnie']),
    ('scale', ['scale', 'lamellar', 'brigandine', 'splint']),
    ('steel', ['plate', 'cuirass', 'breastplate', 'greave', 'pauldron', 'helm', 'sallet', 'armet', 'gauntlet', 'sabaton',
               'vambrace', 'steel', 'armour', 'armor', 'visor', 'gorget', 'kettle']),
    ('iron', ['iron', 'anvil', 'hammer', 'pick', 'chisel', 'tongs', 'shovel', 'spade', 'hoe', 'sickle', 'scythe', 'saw']),
    ('chitin', ['chitin', 'carapace', 'elytra', 'scarab', 'shell', 'crab']),
    ('bone', ['bone', 'horn', 'ivory', 'antler', 'tusk', 'skull']),
    ('stone', ['stone', 'quern', 'granite', 'basalt']),
    ('ceramic', ['clay', 'pot', 'jar', 'amphora', 'ceramic', 'jug', 'crock', 'cup', 'bowl']),
    ('glass', ['glass', 'lens', 'alembic', 'bottle', 'flask', 'vial']),
    ('wicker', ['wicker', 'basket', 'creel', 'hod', 'reed', 'rattan']),
    ('bamboo', ['bamboo', 'cane']),
    ('fur', ['fur', 'pelt', 'shag', 'wolf', 'bear']),
    ('hide', ['rawhide', 'hide']),
    ('padded', ['gambeson', 'quilt', 'padded', 'aketon']),
    ('silk', ['silk', 'satin', 'brocade', 'veil', 'sari', 'gauze', 'chiffon']),
    ('felt', ['felt', 'fez', 'cap', 'hat', 'turban', 'hood']),
    ('wool', ['wool', 'cloak', 'robe', 'mantle', 'cape', 'tartan', 'plaid', 'shawl', 'blanket', 'poncho', 'kaftan']),
    ('leather', ['leather', 'boot', 'belt', 'harness', 'jerkin', 'sandal', 'saddle', 'strap', 'bracer', 'quiver', 'pack',
                 'satchel', 'bag', 'holster', 'scabbard', 'sheath']),
    ('cotton', ['cotton', 'tee', 't-shirt', 'shirt', 'tunic', 'dhoti']),
    ('linen', ['linen', 'kilt', 'wrap', 'sash', 'trouser', 'breeches', 'skirt']),
    ('rope', ['rope', 'net', 'cord', 'lasso', 'whip']),
    ('hardwood', ['oak', 'club', 'staff', 'haft', 'cudgel']),
    ('wood', ['wood', 'timber', 'plank', 'crate', 'chest', 'barrel', 'bucket', 'yoke']),
]
# a back piece by its name: a pack (a container), cloth (by area), or a load (by volume, hollow)
PACK_WORDS = ['pack', 'creel', 'hod', 'basket', 'saddlebag', 'satchel', 'bag', 'rucksack', 'knapsack', 'chest', 'pannier']
CLOTH_WORDS = ['cape', 'cloak', 'mantle', 'shawl', 'pennant', 'banner', 'pelts', 'drape', 'sash', 'wings', 'elytra']
# gold, silver, brass and copper in a name are its trim, not what it is made of
TRIM = ('gold', 'silver', 'brass', 'copper')
FOOD_WORDS = {'bread': 'bread', 'loaf': 'bread', 'flatbread': 'bread', 'meat': 'meat', 'ham': 'meat', 'fish': 'meat',
              'drumstick': 'meat', 'water': 'water', 'waterskin': 'water', 'grain': 'grain'}


def read_glb(path):
    """-> (area m2, |volume| m3, bounding-box size (3,)) of every triangle in the file, node transforms applied to
    meshes that are not skinned (a skinned one is already in the body's space)."""
    with open(path, 'rb') as f:
        data = f.read()
    if data[:4] != b'glTF':
        raise ValueError('not a glb')
    off = 12
    js = None
    bin_ = b''
    while off < len(data):
        ln, kind = struct.unpack_from('<II', data, off)
        chunk = data[off + 8: off + 8 + ln]
        if kind == 0x4E4F534A:
            js = json.loads(chunk.decode('utf-8'))
        elif kind == 0x004E4942:
            bin_ = chunk
        off += 8 + ln
    if 'EXT_meshopt_compression' in js.get('extensionsRequired', []) or 'KHR_draco_mesh_compression' in js.get('extensionsRequired', []):
        raise ValueError('compressed')

    def acc(i):
        a = js['accessors'][i]
        bv = js['bufferViews'][a['bufferView']]
        dt = np.dtype(COMP[a['componentType']])
        n = NCOMP[a['type']]
        start = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        stride = bv.get('byteStride', 0)
        if stride and stride != dt.itemsize * n:
            raw = np.frombuffer(bin_, dtype=np.uint8, count=stride * (a['count'] - 1) + dt.itemsize * n, offset=start)
            idx = (np.arange(a['count'])[:, None] * stride + np.arange(dt.itemsize * n)[None, :]).ravel()
            arr = np.frombuffer(raw[idx].tobytes(), dtype=dt).reshape(a['count'], n)
        else:
            arr = np.frombuffer(bin_, dtype=dt, count=a['count'] * n, offset=start).reshape(a['count'], n)
        arr = arr.astype(np.float64) if a['componentType'] == 5126 else arr
        if a.get('normalized') and a['componentType'] != 5126:
            arr = arr.astype(np.float64) / float(np.iinfo(dt).max)
        return arr

    def local(n):
        if 'matrix' in n:
            return np.array(n['matrix'], dtype=np.float64).reshape(4, 4).T
        m = np.eye(4)
        if 'scale' in n:
            m = np.diag(list(n['scale']) + [1.0])
        if 'rotation' in n:
            x, y, z, w = n['rotation']
            r = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w), 0],
                          [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w), 0],
                          [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y), 0],
                          [0, 0, 0, 1]], dtype=np.float64)
            m = r @ m
        if 'translation' in n:
            t = np.eye(4)
            t[:3, 3] = n['translation']
            m = t @ m
        return m

    nodes = js.get('nodes', [])
    world = {}

    def walk(i, parent):
        world[i] = parent @ local(nodes[i])
        for c in nodes[i].get('children', []):
            walk(c, world[i])

    scene = js.get('scenes', [{}])[js.get('scene', 0)] if js.get('scenes') else {'nodes': list(range(len(nodes)))}
    for r in scene.get('nodes', []):
        walk(r, np.eye(4))
    area = 0.0
    vol = 0.0
    lo = np.full(3, 1e30)
    hi = np.full(3, -1e30)
    for i, n in enumerate(nodes):
        if 'mesh' not in n or i not in world:
            continue
        m = world[i] if 'skin' not in n else np.eye(4)
        for prim in js['meshes'][n['mesh']]['primitives']:
            if prim.get('mode', 4) != 4 or 'POSITION' not in prim['attributes']:
                continue
            p = acc(prim['attributes']['POSITION'])[:, :3].astype(np.float64)
            p = p @ m[:3, :3].T + m[:3, 3]
            if 'indices' in prim:
                ix = acc(prim['indices']).astype(np.int64).ravel()
            else:
                ix = np.arange(len(p))
            ix = ix[: len(ix) // 3 * 3].reshape(-1, 3)
            a, b, c = p[ix[:, 0]], p[ix[:, 1]], p[ix[:, 2]]
            cr = np.cross(b - a, c - a)
            area += 0.5 * float(np.linalg.norm(cr, axis=1).sum())
            vol += float((a * cr).sum()) / 6.0
            lo = np.minimum(lo, p.min(axis=0))
            hi = np.maximum(hi, p.max(axis=0))
    if area <= 0.0:
        raise ValueError('no triangles')
    return area, abs(vol), hi - lo


def _words(text):
    t = text.lower()
    for ch in "-/ ,.()&'":
        t = t.replace(ch, '_')
    return [w for w in t.split('_') if w]


def has_word(text, keys):
    """a key is in the text as a word of its own, or with a plain ending (plates, plated, woollen)"""
    words = set(_words(text))
    for k in keys:
        if k in words or any((k + e) in words for e in ('s', 'es', 'ed', 'd', 'en', 'len', 'y')):
            return True
    return False


def material_of(text, fallback, skip=()):
    for mat, keys in MAT_WORDS:
        if mat not in skip and has_word(text, keys):
            return mat
    return fallback


def median(xs):
    xs = sorted(xs)
    return xs[len(xs) // 2] if xs else 0.0


def r3(x):
    return float('%.3g' % x)


def bake():
    cfg = json.load(io.open(MATS, encoding='utf-8'))
    mats = cfg['materials']
    kinds = cfg['kinds']
    slots = cfg['slots']
    measured = {}

    def measure(rel):
        if rel in measured:
            return measured[rel]
        p = os.path.join(CHARS, rel.replace('/', os.sep))
        try:
            measured[rel] = read_glb(p) if os.path.isfile(p) else None
        except Exception:                      # a model this reader cannot open weighs the middle of its kind
            measured[rel] = None
        return measured[rel]

    items = {}
    # ---- hand props -------------------------------------------------------------------------------------------------
    props = []
    seen = set()
    for f in ['props.json', 'godot_native_props.json']:
        doc = json.load(io.open(os.path.join(CHARS, f), encoding='utf-8'))
        for p in (doc.get('props', []) if isinstance(doc, dict) else doc):
            if isinstance(p, dict) and p.get('id') and p.get('glb') and p['id'] not in seen:
                seen.add(p['id'])
                props.append(p)
    raw = {}
    for p in props:
        text = '%s %s' % (p['id'], p.get('label', ''))
        kind = str(p.get('kind') or 'tool')
        if isinstance(p.get('edible'), dict):
            kind = 'drink' if p['edible'].get('kind') == 'drink' else 'food'
        elif kind == 'tool' and has_word(text, list(FOOD_WORDS)):
            kind = 'food'
        if kind not in kinds:
            kind = 'tool'
        mix = [list(m) for m in kinds[kind]['mix']]
        named = material_of(text, '', TRIM)
        if kind == 'food':
            for w, m in FOOD_WORDS.items():
                if has_word(text, [w]):
                    mix = [[m, 1.0]]
        elif kind == 'drink':
            if named in mats:
                mix[0][0] = named               # the vessel
        elif named in mats and mats[named]['density'] > 1500 and kind not in ('bow', 'staff', 'sheath', 'sling', 'arrow', 'shield'):
            mix[0][0] = named                   # the working part in the named metal, stone or bone
        elif named in mats and kind in ('shield', 'sheath', 'sling', 'tool', 'staff', 'bow'):
            mix[0][0] = named if kind != 'shield' or mats[named]['density'] > 1500 or named in ('wicker', 'hide', 'wood', 'hardwood', 'bamboo', 'chitin') else mix[0][0]
        dens = sum(mats[m]['density'] * s for m, s in mix)
        g = measure(p['glb'])
        vol = None
        if g is not None:
            area, v, size = g
            box = float(size[0] * size[1] * size[2])
            vol = v if v > box * 0.02 else box * 0.18      # an open model has no volume of its own: its box, thinly filled
        raw[p['id']] = (kind, mix, dens, vol, p)
    for kind in kinds:
        vs = [dens * vol for (k, _, dens, vol, _) in raw.values() if k == kind and vol]
        kinds[kind]['_k'] = (kinds[kind]['median_kg'] / median(vs)) if vs else 0.0
        kinds[kind]['_dens'] = median([dens for (k, _, dens, vol, _) in raw.values() if k == kind]) or 1.0
    for pid, (kind, mix, dens, vol, p) in raw.items():
        kd = kinds[kind]
        mid = kd['median_kg']
        # against the middle of its kind, by the square root: a model twice the volume of its kin is mostly a thicker
        # model, not twice the thing (the generated props are stouter than the hand-built ones)
        rel = (dens * vol * kd['_k'] / mid) if vol and kd['_k'] > 0.0 else dens / kd['_dens']
        kg = mid * min(max(rel ** 0.5, 0.45), 2.6)
        it = {'kg': r3(kg), 'mat': mix[0][0], 'cat': 'food' if kind in ('food', 'drink') else ('weapon' if kind not in ('tool', 'sheath', 'shield', 'arrow', 'dart') else kind),
              'kind': kind, 'hand': p.get('hand', 'R')}
        if kd.get('two_handed') or (kd.get('two_handed_over_kg') and kg >= kd['two_handed_over_kg']):
            it['hands'] = 2
        if kd.get('stack'):
            it['stack'] = kd['stack']
        if vol is None:
            it['est'] = 1
        it['n'] = str(p.get('label') or p.get('name') or pid)
        it['glb'] = p['glb']
        items[pid] = it
    # ---- garments ---------------------------------------------------------------------------------------------------
    gar = {}
    for body in ['mpfb_female', 'mpfb_male']:
        for f in ['kit.json', 'kit_godot_native.json']:
            path = os.path.join(CHARS, body, f)
            if not os.path.isfile(path):
                continue
            for p in json.load(io.open(path, encoding='utf-8')).get('items', []):
                if p.get('slot') in slots and p['id'] not in gar:
                    gar[p['id']] = p
    rawg = {}
    for gid, p in gar.items():
        slot = p['slot']
        text = '%s %s' % (gid, p.get('name', ''))
        g = measure(p['glb'])
        mode = 'cloth'
        if slot == 'back':
            mode = 'pack' if has_word(text, PACK_WORDS) else ('cloth' if has_word(text, CLOTH_WORDS) or p.get('cloth') else 'load')
        mat = material_of(text, slots[slot]['default'] if mode != 'load' else 'wood', TRIM if mode != 'load' else ())
        rawg[gid] = (slot, mode, mat, g, p)
    mid_area = {s: median([g[0] for (sl, mode, _, g, _) in rawg.values() if sl == s and mode == 'cloth' and g]) for s in slots}
    for gid, (slot, mode, mat, g, p) in rawg.items():
        it = {'mat': mat, 'cat': 'clothing', 'slot': slot}
        if mode == 'cloth':
            rel = min(max(g[0] / mid_area[slot], 0.4), 2.6) if g and mid_area[slot] > 0.0 else 1.0
            hard = mats[mat]['sheet'] >= 3.0
            # plate does not cover the whole of the piece (the rest is its straps and lining); mail does; beads and
            # bone are an ornament on cloth. A soft shoe has a sole.
            cover = 1.0
            if mat == 'mail':
                cover = 0.9
            elif mat == 'scale':
                cover = 0.75
            elif mat in ('steel', 'iron', 'bronze', 'ancient_alloy'):
                cover = float(slots[slot].get('hard_cover', 0.55))
            elif hard:
                cover = 0.3
            kg = rel * slots[slot]['area_m2'] * mats[mat]['sheet'] * cover * (1.0 if hard else float(slots[slot].get('sole', 1.0)))
            if mat in ('steel', 'iron', 'bronze', 'ancient_alloy', 'mail', 'scale', 'padded', 'chitin') or (hard and slot in ('torso', 'head')):
                it['cat'] = 'armour'
        else:
            size = g[2] if g else np.array([0.34, 0.46, 0.2])
            litres = float(size[0] * size[1] * size[2]) * 1000.0 * 0.62
            if mode == 'pack':
                row = [r for r in cfg['packs'] if litres <= r['upto_l']][0]
                # the pack itself: its skin by its box's surface, a frame for the large ones
                skin = 2.0 * float(size[0] * size[1] + size[1] * size[2] + size[0] * size[2])
                kg = min(max(skin * mats[mat]['sheet'] * 0.9 + (0.6 if litres > 40 else 0.0), 0.5), 9.0)
                it.update({'cat': 'pack', 'pack': {'slots': row['slots'], 'reduce': row['reduce'], 'litres': r3(litres)}})
            else:
                # a load on the back (a tank, a winch, an instrument): its box, a tenth solid
                kg = min(max(litres / 1000.0 * 0.10 * mats[mat]['density'], 1.0), 28.0)
                it['cat'] = 'gear'
        it['kg'] = r3(kg)
        if g is None:
            it['est'] = 1
        it['n'] = str(p.get('name') or gid)
        it['glb'] = p['glb']
        items[gid] = it
    out = {
        '_note': 'Made by godot/tools/items_bake.py from the models and data/items/materials.json; do not edit by hand.',
        'defaults': {
            'kinds': {k: {'kg': v['median_kg'], 'mat': v['mix'][0][0]} for k, v in cfg['kinds'].items()},
            'slots': {s: {'kg': r3(v['area_m2'] * mats[v['default']]['sheet'] * float(v.get('sole', 1.0))), 'mat': v['default']} for s, v in slots.items()},
        },
        'items': {k: items[k] for k in sorted(items)},
    }
    return out, measured


def main():
    out, measured = bake()
    text = json.dumps(out, ensure_ascii=True, separators=(',', ':'), sort_keys=False).replace('},"', '},\n"') + '\n'
    if '--check' in sys.argv:
        old = io.open(OUT, encoding='utf-8').read() if os.path.isfile(OUT) else ''
        print('items.json %s' % ('same' if old == text else 'DIFFERS'))
        sys.exit(0 if old == text else 1)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with io.open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    its = out['items']
    miss = sum(1 for v in measured.values() if v is None)
    print('%d items (%d models measured, %d not read), %d KB' % (len(its), len(measured) - miss, miss, len(text) // 1024))
    by = {}
    for v in its.values():
        by.setdefault(v.get('kind') or ('%s:%s' % (v['cat'], v.get('slot', ''))), []).append(v['kg'])
    for k in sorted(by):
        xs = sorted(by[k])
        print('  %-18s %4d   %.2f .. %.2f .. %.2f kg' % (k, len(xs), xs[0], xs[len(xs) // 2], xs[-1]))


if __name__ == '__main__':
    main()
