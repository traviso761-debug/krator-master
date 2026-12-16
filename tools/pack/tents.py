#!/usr/bin/env python3
"""tools/pack/tents.py: a building of a kit pack, baked into a pack file any engine draws.

A kit pack (godot/data/kits/<kit>.glb, written by tools/kit_pack.py; git-ignored, so a worktree links it in) holds
one root a building, each surface a mesh with UVs, a vertex colour and a material record (`extras`: `fam`, `lib`,
`uvMetres`). The game binds the kit's own processed maps (`<texDir>/pack.json`, tools/textures/pack.py: the tint,
brightness and roughness lift already in them) and shades map x vertex colour (godot/krator/multikit_city.gd and
krator/kmat.gd `_material`). Another engine sees white. This writes what the game draws:

  - One material a family (and sidedness): base colour, normal and occlusion-roughness-metal images made from the
    kit's maps (JPEG, JPEG, PNG; their own power-of-two sizes).
  - The vertex colour stays as COLOR_0: glTF multiplies it into the base colour exactly as the game's shader does
    (the image decoded from sRGB, times the linear vertex colour). A family whose colours are all white loses it.
  - UVs as the game samples them: in metres (`uvMetres`) divided by the family's tile (`scale`); otherwise turned
    over in v (the game's `flip_v`), so v = 0 is the image's top as glTF has it.
  - A glow family is emissive (its vertex colour), glass is see-through (`alphaMode` BLEND).
  - The building is lifted onto the ground when its floor pad or pegs go below it.
  - Sockets from the kit's records: `Socket_Door` (and `_2`...) at each doorway, facing out; `Socket_Hearth` at a
    hearth, `Socket_Lamp` at a hung light. The manifest gets the interior's box and each door's size.

  js, binc, collider, extra = bake(src_js, src_binc, root_index, file_id, rig, cfg, repo, notes, kit_meta)

Needs numpy and Pillow. The kit's images are read through tools/pack/lfs.py.
"""
import io
import math
import os

import carts
import lfs


class Stop(Exception):
    pass


GLOW = ('f_glow', 'glow', 'ember', 'flame')
_img_cache = {}


def _img(path, mode):
    from PIL import Image
    import numpy as np
    key = (path, mode)
    if key not in _img_cache:
        try:
            real = lfs.real(path)
        except lfs.Missing as e:
            raise Stop(str(e))
        im = Image.open(real).convert(mode)
        _img_cache[key] = np.asarray(im, dtype=np.float64) / 255.0
    return _img_cache[key]


def neutral(fam, names):
    """A family's name in a shipped name: the binding's table first (`fam_names`), else the family without the
    furniture prefix."""
    if fam in names:
        return names[fam]
    return (fam[2:] if fam.startswith('f_') else fam).lower()


FABRIC = ('canvas', 'felt', 'cloth', 'hide', 'wool', 'goat', 'silk', 'tarp', 'leather', 'pattern', 'fabric', 'linen',
          'skin', 'rug')
FLAP_OPEN = math.radians(-80.0)
FLAP_SECONDS = 0.8


def _quat(yaw, pitch):
    """The turn about +Y by yaw after one about +X by pitch, as glTF's (x, y, z, w)."""
    cy, sy, cp, sp = math.cos(yaw / 2), math.sin(yaw / 2), math.cos(pitch / 2), math.sin(pitch / 2)
    return [round(cy * sp, 6), round(sy * cp, 6), round(-sy * sp, 6), round(cy * cp, 6)]


def flaps(js, acc, rootn, groups, mat_index, real, doors, lift, names, notes):
    """A canvas flap at each doorway, a node `Flap` (`Flap_2`...) hinged at the doorway's head, in the tent's main
    fabric and its colour; at rest it is propped open outward (80 degrees, as an awning), and the clips `flap_close`
    and `flap_open` swing it down over the doorway and back. The doors' records name their flap."""
    import numpy as np
    best, area = None, 0.0
    for key, g in groups.items():
        if not any(w in neutral(key[0], names) for w in FABRIC) or key[2] or key[3]:
            continue
        a = 0.0
        for s in g['surfs']:
            t = s['P'][s['I']]
            a += float(np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1).sum()) / 2
        if a > area:
            best, area = key, a
    if best is None:
        notes.append('no fabric to make a door flap of: the doorways stay open')
        return
    F = groups[best]['F'] or {}
    sc = F.get('scale') or [1.0, 1.0]
    tile = max(0.05, float(sc[0]))
    C = np.concatenate([s['C'] for s in groups[best]['surfs']])
    col = np.clip(C.mean(0), 0.0, 1.0)
    times = acc(np.array([[0.0], [FLAP_SECONDS]], dtype=np.float32), 5126, 'SCALAR', None, True)
    closing, opening = [], []
    for k, (d, rec) in enumerate(zip(real, doors)):
        w = float(d.get('w', 1.0)) + 0.12
        h = float(d.get('h', 2.0)) + 0.04
        t = 0.025
        # a thin box hanging from its hinge (the node's origin) down the doorway, its face out along +Z
        x0, x1, y0, y1, z0, z1 = -w / 2, w / 2, -h, 0.0, 0.0, t
        P, N, UV = [], [], []
        faces = [((0, 0, 1), [(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]),
                 ((0, 0, -1), [(x1, y0, z0), (x0, y0, z0), (x0, y1, z0), (x1, y1, z0)]),
                 ((1, 0, 0), [(x1, y0, z1), (x1, y0, z0), (x1, y1, z0), (x1, y1, z1)]),
                 ((-1, 0, 0), [(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)]),
                 ((0, 1, 0), [(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)]),
                 ((0, -1, 0), [(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)])]
        I = []
        for n, quad in faces:
            b = len(P)
            for v in quad:
                P.append(v)
                N.append(n)
                ax = (2, 1) if n[0] else ((0, 2) if n[1] else (0, 1))
                UV.append((v[ax[0]] / tile, -v[ax[1]] / tile))
            I += [b, b + 1, b + 2, b, b + 2, b + 3]
        P = np.array(P, dtype=np.float32)
        attrs = {'POSITION': acc(P, 5126, 'VEC3', 34962, True),
                 'NORMAL': acc(np.array(N, dtype=np.float32), 5126, 'VEC3', 34962),
                 'TEXCOORD_0': acc(np.array(UV, dtype=np.float32), 5126, 'VEC2', 34962),
                 'COLOR_0': acc(np.tile(col, (len(P), 1)).astype(np.float32), 5126, 'VEC3', 34962)}
        name = 'Flap' if k == 0 else 'Flap_%d' % (k + 1)
        js['meshes'].append({'name': name.lower(), 'primitives': [{
            'attributes': attrs, 'indices': acc(np.array(I, dtype=np.uint16), 5123, 'SCALAR', 34963),
            'material': mat_index[best]}]})
        yaw = float(d.get('yaw', 0.0) or 0.0)
        p = d.get('pos', [0, 0, 0])
        out = 0.04
        at = [p[0] + math.sin(yaw) * out, p[1] + lift + h - 0.02, p[2] + math.cos(yaw) * out]
        js['nodes'].append({'name': name, 'mesh': len(js['meshes']) - 1,
                            'translation': [round(float(v), 5) for v in at], 'rotation': _quat(yaw, FLAP_OPEN)})
        node = len(js['nodes']) - 1
        rootn['children'].append(node)
        rec['flap'] = name
        rots_close = acc(np.array([_quat(yaw, FLAP_OPEN), _quat(yaw, 0.0)], dtype=np.float32), 5126, 'VEC4', None)
        rots_open = acc(np.array([_quat(yaw, 0.0), _quat(yaw, FLAP_OPEN)], dtype=np.float32), 5126, 'VEC4', None)
        closing.append((node, rots_close))
        opening.append((node, rots_open))
    js.setdefault('animations', [])
    for clip, chans in (('flap_close', closing), ('flap_open', opening)):
        an = {'name': clip, 'channels': [], 'samplers': []}
        for node, out in chans:
            an['samplers'].append({'input': times, 'output': out, 'interpolation': 'LINEAR'})
            an['channels'].append({'sampler': len(an['samplers']) - 1, 'target': {'node': node, 'path': 'rotation'}})
        js['animations'].append(an)
    notes.append('%d door flap%s in %s, propped open; clips flap_close and flap_open' % (
        len(closing), '' if len(closing) == 1 else 's', neutral(best[0], names)))


def bake(src_js, src_binc, root, file_id, rig, cfg, repo, notes, kit_meta):
    import numpy as np
    rootnode = src_js['nodes'][root]
    rname = rootnode.get('name', '')
    proto = next((p for p in kit_meta.get('prototypes', {}).values() if p.get('node') == rname), None)
    if proto is None:
        raise Stop('%s: the kit\'s records have no building %s' % (file_id, rname))
    tex_dir = kit_meta.get('texDir')
    if not tex_dir:
        raise Stop('%s: the kit\'s records name no texture folder' % file_id)
    fams = carts.families(repo, tex_dir)
    surfs = carts._surfaces(src_js, src_binc, root)
    if not surfs:
        raise Stop('%s: nothing drawn under %s' % (file_id, rname))
    drop = set(rig.get('drop_fams', []))
    if drop:
        gone = [s for s in surfs if (s['mat'].get('extras', {}).get('fam') or '') in drop]
        if not gone:
            raise Stop('%s: no surface of %s to leave out' % (file_id, sorted(drop)))
        surfs = [s for s in surfs if not any(s is g for g in gone)]
        notes.append('left out: %s (%d triangles)' % (', '.join(sorted(drop)), sum(len(s['I']) for s in gone)))
    names = cfg.get('fam_names', {})

    low = min(float(s['P'][:, 1].min()) for s in surfs)
    lift = -low if low < 0 else 0.0
    if lift > 0:
        for s in surfs:
            s['P'] = s['P'] + np.array([0.0, lift, 0.0])
        if lift >= 0.0005:
            notes.append('lifted %.1f cm onto the ground (its floor pad and pegs went below it)' % (lift * 100))

    groups = {}
    unmatched = set()
    for s in surfs:
        m = s['mat']
        ex = m.get('extras', {})
        fam = ex.get('fam') or 'plain'
        F = fams.get(fam)
        if F is None and fam != 'plain':
            unmatched.add(fam)
        uv = s['UV'].copy()
        if F is not None and not s.get('has_uv', True):
            # no UVs (the game draws these triplanar): a box projection in metres, by each vertex's main axis
            sc = F.get('scale') or [2.0, 2.0]
            ax = np.argmax(np.abs(s['N']), axis=1)
            P = s['P']
            uv = np.where(ax[:, None] == 0, P[:, [2, 1]], np.where(ax[:, None] == 1, P[:, [0, 2]], P[:, [0, 1]]))
            uv = uv / max(0.05, float(sc[0]))
            notes.append('%s had no UVs: box-projected in metres' % neutral(fam, names))
        elif F is not None:
            if ex.get('uvMetres'):
                sc = F.get('scale') or [2.0, 2.0]
                uv = uv / np.array([max(0.05, float(sc[0])), max(0.05, float(sc[1] if len(sc) > 1 else sc[0]))])
            else:
                uv[:, 1] = 1.0 - uv[:, 1]
        s['UV'] = uv
        glow = ex.get('emissive') or any(g in fam.lower() for g in GLOW)
        glass = bool(ex.get('glass'))
        pbr = m.get('pbrMetallicRoughness', {})
        key = (fam, bool(m.get('doubleSided', False)), glow, glass)
        g = groups.setdefault(key, {'surfs': [], 'F': F, 'pbr': pbr})
        g['surfs'].append(s)
    if unmatched:
        notes.append('no kit map for %s: drawn in their colours' % ', '.join(sorted(unmatched)))

    js = {'asset': {'version': '2.0'}, 'scene': 0, 'nodes': [], 'meshes': [], 'materials': [], 'textures': [],
          'images': [], 'samplers': [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 10497, 'wrapT': 10497}],
          'accessors': [], 'bufferViews': []}
    binc = bytearray()

    def view(data, target=None):
        while len(binc) % 4:
            binc.append(0)
        bv = {'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(data)}
        if target:
            bv['target'] = target
        js['bufferViews'].append(bv)
        binc.extend(data)
        return len(js['bufferViews']) - 1

    def acc(arr, ctype, typ, target, minmax=False):
        arr = np.ascontiguousarray(arr)
        a = {'bufferView': view(arr.tobytes(), target), 'componentType': ctype, 'count': int(arr.shape[0]), 'type': typ}
        if minmax:
            a['min'] = [float(x) for x in arr.min(0)]
            a['max'] = [float(x) for x in arr.max(0)]
        js['accessors'].append(a)
        return len(js['accessors']) - 1

    def image(name, data_mime):
        data, mime = data_mime
        js['images'].append({'name': name, 'bufferView': view(data), 'mimeType': mime})
        js['textures'].append({'name': name, 'sampler': 0, 'source': len(js['images']) - 1})
        return len(js['textures']) - 1

    def grey_png(arr):
        from PIL import Image
        buf = io.BytesIO()
        Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), 'RGB').save(buf, 'PNG', optimize=True)
        return buf.getvalue(), 'image/png'

    fam_tex = {}
    tex_names = set()
    used_names = {}

    def textures_of(fam, F):
        if fam in fam_tex:
            return fam_tex[fam]
        files = F.get('files', {})
        # two families may share a shipped name (`wood`, and the furniture's `f_wood`): the second's images get _2
        nm = neutral(fam, names)
        k = 1
        while (nm if k == 1 else '%s_%d' % (nm, k)) in tex_names:
            k += 1
        nm = nm if k == 1 else '%s_%d' % (nm, k)
        tex_names.add(nm)
        base = '%s_%s' % (file_id, nm)
        out = {}
        d = os.path.join(repo, tex_dir)
        if files.get('map'):
            out['albedo'] = image(base + '_albedo', carts._jpeg(_img(os.path.join(d, files['map']), 'RGB'), 92))
        if files.get('normalMap'):
            out['normal'] = image(base + '_normal', carts._jpeg(_img(os.path.join(d, files['normalMap']), 'RGB'), 95))
        metal = float(F.get('metal', 0.0) or 0.0)
        if files.get('roughnessMap'):
            r = _img(os.path.join(d, files['roughnessMap']), 'L')
            out['orm'] = image(base + '_orm', grey_png(np.stack([np.ones_like(r), r, np.full_like(r, metal)], -1)))
        if ('normal' not in out or 'orm' not in out) and F.get('lib'):
            # a family whose kit map is colour only: the game binds the library set's normal and roughness
            # (godot/krator/vehicles_loader.gd, "mapOnly detail packs"), and so does this
            try:
                _, n, r = carts.library(repo, F['lib'])
            except (carts.Stop, lfs.Missing):
                n = r = None
            if 'normal' not in out and n is not None:
                out['normal'] = image(base + '_normal', carts._jpeg(n, 95))
            if 'orm' not in out and r is not None:
                r = np.clip(r + (1.0 - r) * float(F.get('roughLift', 0.0)), 0.0, 1.0)
                out['orm'] = image(base + '_orm', grey_png(np.stack([np.ones_like(r), r, np.full_like(r, metal)], -1)))
        if 'normal' not in out:
            # nothing to bind: a flat normal, so every surface carries the three maps engines expect
            out['normal'] = image(base + '_normal', carts._jpeg(np.tile(np.array([0.5, 0.5, 1.0]), (4, 4, 1)), 95))
        if 'orm' not in out:
            rough = float(F.get('roughness', 0.85) or 0.85)
            out['orm'] = image(base + '_orm', grey_png(np.tile(np.array([1.0, rough, metal]), (4, 4, 1))))
        fam_tex[fam] = out
        return out

    prims = []
    mat_index = {}
    for key in sorted(groups, key=lambda k: (k[0], k[1], k[2], k[3])):
        fam, double, glow, glass = key
        g = groups[key]
        F = g['F']
        nm = neutral(fam, names)
        n = used_names.get(nm, 0) + 1
        used_names[nm] = n
        mname = '%s_%s%s' % (file_id, nm, '' if n == 1 else '_%d' % n)
        P = np.concatenate([s['P'] for s in g['surfs']])
        N = np.concatenate([s['N'] for s in g['surfs']])
        UV = np.concatenate([s['UV'] for s in g['surfs']])
        C = np.concatenate([s['C'] for s in g['surfs']])
        offs = np.cumsum([0] + [len(s['P']) for s in g['surfs']])[:-1]
        I = np.concatenate([s['I'] + o for s, o in zip(g['surfs'], offs)])
        mat = {'name': mname, 'doubleSided': double, 'pbrMetallicRoughness': {}}
        pbr = mat['pbrMetallicRoughness']
        white = bool(np.all(C > 0.995))
        if F is not None:
            t = textures_of(fam, F)
            if 'albedo' in t:
                pbr['baseColorTexture'] = {'index': t['albedo']}
            if 'orm' in t:
                pbr['metallicRoughnessTexture'] = {'index': t['orm']}
                pbr['metallicFactor'] = 1.0
                pbr['roughnessFactor'] = 1.0
            else:
                pbr['metallicFactor'] = float(F.get('metal', 0.0) or 0.0)
                pbr['roughnessFactor'] = 0.8
            if 'normal' in t:
                mat['normalTexture'] = {'index': t['normal']}
                if abs(float(F.get('normalScale', 1.0)) - 1.0) > 1e-6:
                    mat['normalTexture']['scale'] = float(F.get('normalScale', 1.0))
        else:
            src = g['pbr']
            pbr['metallicFactor'] = float(src.get('metallicFactor', 0.0))
            pbr['roughnessFactor'] = float(src.get('roughnessFactor', 0.8))
            if src.get('baseColorFactor'):
                pbr['baseColorFactor'] = [float(v) for v in src['baseColorFactor']]
        if glow:
            mean = np.clip(C.mean(0), 0.0, 1.0)
            mat['emissiveFactor'] = [round(float(v), 5) for v in mean]
        if glass:
            # a lamp's chimney or a bottle: opaque and glossy, since a blended surface sorts badly in every engine
            # (the lint warns on it); a buyer who wants it clear sets alphaMode on this one material. The factor
            # scales the family's roughness image down to a gloss
            pbr['metallicFactor'] = 0.0
            pbr['roughnessFactor'] = 0.1
        js['materials'].append(mat)
        mat_index[key] = len(js['materials']) - 1
        used, inv = np.unique(I.reshape(-1), return_inverse=True)
        attrs = {'POSITION': acc(P[used].astype(np.float32), 5126, 'VEC3', 34962, True),
                 'NORMAL': acc(N[used].astype(np.float32), 5126, 'VEC3', 34962),
                 'TEXCOORD_0': acc(UV[used].astype(np.float32), 5126, 'VEC2', 34962)}
        if not white:
            attrs['COLOR_0'] = acc(np.clip(C[used], 0.0, 1.0).astype(np.float32), 5126, 'VEC3', 34962)
        ind = inv.reshape(-1).astype(np.uint16 if len(used) < 65536 else np.uint32)
        prims.append({'attributes': attrs,
                      'indices': acc(ind, 5123 if ind.dtype == np.uint16 else 5125, 'SCALAR', 34963),
                      'material': len(js['materials']) - 1})

    rootn = {'name': file_id, 'children': []}
    js['nodes'].append(rootn)
    js['meshes'].append({'name': '%s_body' % file_id, 'primitives': prims})
    js['nodes'].append({'name': 'Body', 'mesh': 0})
    rootn['children'].append(1)

    allp = np.concatenate([s['P'] for s in surfs])
    lo, hi = allp.min(0), allp.max(0)
    extra = {}
    rex = rootnode.get('extras', {}) or {}
    light = proto.get('lighting') or {}
    sockets = []
    doors = []
    # the kit gives every piece a doorway by default; a door is the pack's when it was drawn on purpose or leads in
    enclosed = bool(light.get('interiorBox')) and light.get('enclosed', True) and rig.get('kind') != 'struck_tent'
    real = [d for d in (rex.get('doors') or light.get('portals') or [])] if enclosed else []
    for k, d in enumerate(real):
        nm = 'Socket_Door' if k == 0 else 'Socket_Door_%d' % (k + 1)
        yaw = float(d.get('yaw', 0.0) or 0.0)
        p = d.get('pos', [0, 0, 0])
        sockets.append((nm, [p[0], p[1] + lift, p[2]], yaw))
        doors.append({'socket': nm, 'width': round(float(d.get('w', 1.0)), 3), 'height': round(float(d.get('h', 2.0)), 3),
                      'kind': 'flap' if d.get('doorKind') == 'lift' else (d.get('doorKind') or 'opening')})
    lamps = 0
    hearths = 0
    for fx in (rex.get('fixtures') or light.get('fixtures') or []) if rig.get('kind') != 'struck_tent' else []:
        p = fx.get('pos', [0, 0, 0])
        if fx.get('kind') == 'hearth':
            hearths += 1
            nm = 'Socket_Hearth' if hearths == 1 else 'Socket_Hearth_%d' % hearths
        else:
            lamps += 1
            nm = 'Socket_Lamp' if lamps == 1 else 'Socket_Lamp_%d' % lamps
        sockets.append((nm, [p[0], p[1] + lift, p[2]], 0.0))
    for nm, at, yaw in sockets:
        node = {'name': nm, 'translation': [round(float(v), 5) for v in at]}
        if abs(yaw) > 1e-6:
            node['rotation'] = [0.0, round(math.sin(yaw / 2), 6), 0.0, round(math.cos(yaw / 2), 6)]
        js['nodes'].append(node)
        rootn['children'].append(len(js['nodes']) - 1)
    if doors and rig.get('flaps', True):
        flaps(js, acc, rootn, groups, mat_index, real, doors, lift, names, notes)
    if doors:
        extra['doors'] = doors
    box = light.get('interiorBox')
    if box and enclosed:
        extra['interior'] = {'min': [round(box[0], 3), round(box[1] + lift, 3), round(box[2], 3)],
                             'max': [round(box[3], 3), round(box[4] + lift, 3), round(box[5], 3)]}

    js['scenes'] = [{'name': file_id + '_scene', 'nodes': [0]}]
    js['buffers'] = [{'byteLength': len(binc)}]
    notes.append('baked from the kit\'s maps: %d materials (%s)' % (
        len(js['materials']), ', '.join(sorted({neutral(k[0], names) for k in groups}))))
    return js, bytes(binc), (lo.tolist(), hi.tolist()), extra
