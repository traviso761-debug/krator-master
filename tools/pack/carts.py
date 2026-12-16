#!/usr/bin/env python3
"""tools/pack/carts.py: a vehicle the game draws from the material library, baked into a pack file any engine draws.

The game's plain carts (godot/data/vehicles/carts-sleds.glb) carry no image. Each surface is one mesh with UVs in
metres, a vertex colour, and a material record (`extras`: `fam`, `lib`, `uvScale`, `gain`): at run time the game
binds the library set's maps and shades colour x detail (godot/krator/vehicles_loader.gd, step 5; the detail map is
made by tools/textures/pack.py). Another engine sees a flat colour. This writes what the game draws:

  - Each surface is split by vertex colour, and each (family, colour) is a material whose base colour image is the
    library set's albedo made into a detail map as tools/textures/pack.py makes it (its tint's contrast, keep and
    colour), then multiplied by the colour and normalised so its mean is the colour. The vertex colour is dropped.
  - The normal map is the set's; the occlusion-roughness-metal image is roughness lifted by the family's `roughLift`
    and the family's metal. One normal and one ORM image a family, shared by its colours.
  - UVs are multiplied by the record's `uvScale` (and offset), so one repeat of the image is one UV unit.
  - The wheels are cut out of the surfaces they were merged into: every connected piece inside a tyre (a ring on
    the ground, its axis along X) goes to a node `Wheel_*` at the tyre's centre, so it turns about its own origin.
    Two wheels are `Wheel_L` (+X) and `Wheel_R`; four are `Wheel_FL`, `Wheel_FR`, `Wheel_RL`, `Wheel_RR` (front +Z).
  - `Socket_Hitch` goes where the binding says, or at the front of the body (its furthest point along +Z, the mean
    height of what is within 5 cm of it); the load beds where the binding says.

  js, binc, collider = bake(src_js, src_binc, root_index, file_id, rig, cfg, repo, notes)

Needs numpy and Pillow. Library images are read through tools/pack/lfs.py.
"""
import io
import json
import os
import struct

import glb
import lfs


class Stop(Exception):
    pass


SIZE = 512
_lib_cache = {}
_pack_cache = {}


def _srgb_to_lin(c):
    import numpy as np
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def _lin_to_srgb(c):
    import numpy as np
    c = np.clip(c, 0.0, 1.0)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(c, 1 / 2.4) - 0.055)


def families(repo, tex_dir):
    key = tex_dir or 'kits/catalog/tex'
    if key not in _pack_cache:
        with open(os.path.join(repo, key, 'pack.json'), encoding='utf-8') as f:
            _pack_cache[key] = json.load(f).get('families', {})
    return _pack_cache[key]


def _lib_dir(repo, lib):
    return os.path.join(repo, 'core', 'materials', lib if lib.startswith('patterns/') else os.path.join('library', lib))


def _load(path, mode):
    from PIL import Image
    import numpy as np
    try:
        real = lfs.real(path)
    except lfs.Missing as e:
        raise Stop(str(e))
    im = Image.open(real).convert(mode).resize((SIZE, SIZE), Image.LANCZOS)
    return np.asarray(im, dtype=np.float64) / 255.0


def library(repo, lib):
    """(albedo sRGB, normal 0..1, roughness 0..1) of a library set at SIZE px, from its meta.json's maps."""
    if lib in _lib_cache:
        return _lib_cache[lib]
    d = _lib_dir(repo, lib)
    meta_p = os.path.join(d, 'meta.json')
    if not os.path.isfile(meta_p):
        raise Stop('the library set %s has no meta.json' % lib)
    with open(meta_p, encoding='utf-8') as f:
        mp = json.load(f).get('maps') or {}
    p = lambda k, dflt: os.path.normpath(os.path.join(d, mp.get(k, dflt)))
    a = _load(p('map', 'albedo.jpg'), 'RGB')
    n = _load(p('normalMap', 'normal.jpg'), 'RGB') if os.path.isfile(p('normalMap', 'normal.jpg')) else None
    r = _load(p('roughnessMap', 'roughness.png'), 'L') if os.path.isfile(p('roughnessMap', 'roughness.png')) else None
    _lib_cache[lib] = (a, n, r)
    return _lib_cache[lib]


def detail(a, tint):
    """The library albedo as tools/textures/pack.py makes the game's detail map (contrast, keep, colour), linear, its
    mean luminance 1."""
    import numpy as np
    keep = float(tint.get('keep', 0.0))
    con = float(tint.get('contrast', 1.0))
    L = a[..., 0] * 0.2126 + a[..., 1] * 0.7152 + a[..., 2] * 0.0722
    m = float(L.mean()) or 1.0
    k = (m + (L - m) * con) / np.maximum(L, 1e-4)
    grey = np.repeat((L * k)[..., None], 3, axis=2)
    if tint.get('colour'):
        hx = tint['colour'].lstrip('#')
        c = np.array([int(hx[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])
        grey = grey * (c / max(float(c @ np.array([0.2126, 0.7152, 0.0722])), 1e-4))
    rgb = np.clip(grey * (1 - keep) + a * k[..., None] * keep, 0.0, 1.0)
    lin = _srgb_to_lin(rgb)
    lum = lin[..., 0] * 0.2126 + lin[..., 1] * 0.7152 + lin[..., 2] * 0.0722
    return lin / max(float(lum.mean()), 1e-4)


def _jpeg(arr, q):
    from PIL import Image
    import numpy as np
    buf = io.BytesIO()
    Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), 'RGB').save(buf, 'JPEG', quality=q)
    return buf.getvalue(), 'image/jpeg'


def _png(arr):
    from PIL import Image
    import numpy as np
    buf = io.BytesIO()
    Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), 'RGB').save(buf, 'PNG', optimize=True)
    return buf.getvalue(), 'image/png'


class _UF:
    def __init__(self, n):
        self.p = list(range(n))

    def find(self, a):
        while self.p[a] != a:
            self.p[a] = self.p[self.p[a]]
            a = self.p[a]
        return a

    def union(self, a, b):
        a, b = self.find(a), self.find(b)
        if a != b:
            self.p[b] = a


def components(P, I):
    """A label per triangle: triangles sharing a welded vertex (1 mm) are one piece."""
    import numpy as np
    key = np.round(P * 1000.0).astype(np.int64)
    _, weld = np.unique(key, axis=0, return_inverse=True)
    weld = weld.reshape(-1)
    uf = _UF(int(weld.max()) + 1 if len(weld) else 0)
    for a, b, c in weld[I]:
        uf.union(int(a), int(b))
        uf.union(int(a), int(c))
    return np.array([uf.find(int(weld[t[0]])) for t in I], dtype=np.int64)


def _surfaces(js, binc, root):
    """Every mesh primitive under the root: positions (world), normals, uv, colours, indices, material."""
    import numpy as np
    wm = glb.world_matrices(js)
    out = []
    stack = [root]
    while stack:
        i = stack.pop()
        n = js['nodes'][i]
        stack += n.get('children', [])
        if 'mesh' not in n:
            continue
        m = np.array(wm[i], dtype=np.float64).reshape(4, 4)
        for p in js['meshes'][n['mesh']]['primitives']:
            at = p['attributes']
            P = np.asarray(glb.read_accessor(js, binc, at['POSITION']), dtype=np.float64).reshape(-1, 3)
            N = np.asarray(glb.read_accessor(js, binc, at['NORMAL']), dtype=np.float64).reshape(-1, 3)
            P = P @ m[:3, :3].T + m[:3, 3]
            N = N @ m[:3, :3].T
            N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
            has_uv = 'TEXCOORD_0' in at
            UV = (np.asarray(glb.read_accessor(js, binc, at['TEXCOORD_0']), dtype=np.float64).reshape(-1, 2) if has_uv
                  else np.zeros((len(P), 2)))
            if 'COLOR_0' in at:
                ca = js['accessors'][at['COLOR_0']]
                C = np.asarray(glb.read_accessor(js, binc, at['COLOR_0']), dtype=np.float64)
                C = C.reshape(-1, 4 if ca['type'] == 'VEC4' else 3)[:, :3]
                if ca['componentType'] != 5126:
                    C = C / {5121: 255.0, 5123: 65535.0}[ca['componentType']]
            else:
                C = np.ones((len(P), 3))
            idx = p.get('indices')
            I = (np.asarray(glb.read_accessor(js, binc, idx), dtype=np.int64) if idx is not None
                 else np.arange(len(P))).reshape(-1, 3)
            out.append({'node': n.get('name'), 'P': P, 'N': N, 'UV': UV, 'has_uv': has_uv, 'C': C, 'I': I,
                        'mat': js['materials'][p['material']]})
    return out


def find_wheels(surfs):
    """[(name, pivot, radius, box)] and, per surface, a wheel index per triangle (-1 the body)."""
    import numpy as np
    pieces = []
    for si, s in enumerate(surfs):
        lab = components(s['P'], s['I'])
        s['lab'] = lab
        for c in np.unique(lab):
            tri = s['I'][lab == c]
            pts = s['P'][tri.reshape(-1)]
            pieces.append((si, c, pts.min(0), pts.max(0)))
    tyres = []
    for si, c, lo, hi in pieces:
        dx, dy, dz = hi - lo
        cx = (lo[0] + hi[0]) / 2
        if dx <= 0.4 and dy >= 0.25 and abs(dy - dz) <= 0.12 * dy and lo[1] <= 0.08 and abs(cx) >= 0.15:
            tyres.append((lo, hi))
    wheels = []
    for lo, hi in tyres:
        ctr = (lo + hi) / 2
        for w in wheels:
            # one wheel: the same hub height and place along the cart, on the same side, within a tyre's width (a
            # wheel drawn with two felloe rings, the farm cart's, is two rings 10 cm apart)
            d = np.abs(w['ctr'] - ctr)
            if d[1] < 0.06 and d[2] < 0.06 and d[0] < 0.3 and (w['ctr'][0] > 0) == (ctr[0] > 0):
                w['ctr'] = (np.minimum(w['lo'], lo) + np.maximum(w['hi'], hi)) / 2
                w['lo'], w['hi'] = np.minimum(w['lo'], lo), np.maximum(w['hi'], hi)
                break
        else:
            wheels.append({'ctr': ctr, 'lo': lo.copy(), 'hi': hi.copy()})
    for s in surfs:
        s['wheel'] = np.full(len(s['I']), -1, dtype=np.int64)
    for si, c, lo, hi in pieces:
        for wi, w in enumerate(wheels):
            pad = np.array([0.15, 0.02, 0.02])
            if np.all(lo >= w['lo'] - pad) and np.all(hi <= w['hi'] + pad):
                surfs[si]['wheel'][surfs[si]['lab'] == c] = wi
                break
    if len(wheels) == 2:
        names = ['Wheel_L' if w['ctr'][0] > 0 else 'Wheel_R' for w in wheels]
    elif len(wheels) == 4:
        zmid = float(np.median([w['ctr'][2] for w in wheels]))
        names = ['Wheel_%s%s' % ('F' if w['ctr'][2] > zmid else 'R', 'L' if w['ctr'][0] > 0 else 'R') for w in wheels]
    else:
        order = sorted(range(len(wheels)), key=lambda k: (-wheels[k]['ctr'][2], -wheels[k]['ctr'][0]))
        names = [None] * len(wheels)
        for n, k in enumerate(order):
            names[k] = 'Wheel_%d' % (n + 1)
    if len(set(names)) != len(names):
        raise Stop('two wheels would be named alike: %s' % names)
    out = []
    for w, nm in zip(wheels, names):
        piv = (w['lo'] + w['hi']) / 2
        out.append((nm, piv, float((w['hi'][1] - w['lo'][1]) / 2), (w['lo'], w['hi'])))
    return out


def quantise(colours, weights, k):
    """At most k colours for many (linear RGB rows, a weight each): Lloyd's k-means from a farthest-point start at
    the heaviest colour, so the same input gives the same answer. Returns (centres, label per row)."""
    import numpy as np
    X = np.asarray(colours, dtype=np.float64)
    w = np.asarray(weights, dtype=np.float64)
    if len(X) <= k:
        return X, np.arange(len(X))
    C = [X[int(np.argmax(w))]]
    while len(C) < k:
        d = np.min([np.sum((X - c) ** 2, axis=1) for c in C], axis=0)
        C.append(X[int(np.argmax(d * w))])
    C = np.array(C)
    for _ in range(40):
        lab = np.argmin(((X[:, None, :] - C[None, :, :]) ** 2).sum(-1), axis=1)
        new = np.array([np.average(X[lab == j], axis=0, weights=w[lab == j]) if (lab == j).any() else C[j]
                        for j in range(k)])
        if np.allclose(new, C, atol=1e-6):
            break
        C = new
    lab = np.argmin(((X[:, None, :] - C[None, :, :]) ** 2).sum(-1), axis=1)
    return C, lab


def bake(src_js, src_binc, root, file_id, rig, cfg, repo, notes):
    """The binding's options: `drop_fams` (surfaces of these families left out: a load or a hood drawn into the
    vehicle), `turn` (180: the source faces -Z), `max_colours` (a family's vertex colours merged to at most this
    many, for a surface painted in many shades), `hitch` and `load` as for any rig."""
    import numpy as np
    surfs = _surfaces(src_js, src_binc, root)
    drop = set(rig.get('drop_fams', []))
    drop_nodes = set(rig.get('drop_nodes', []))
    if drop or drop_nodes:
        gone = [s for s in surfs if (s['mat'].get('extras', {}).get('fam') or 'plain') in drop or s['node'] in drop_nodes]
        missing = drop_nodes - set(s['node'] for s in surfs)
        if not gone or missing:
            raise Stop('%s: nothing to leave out for %s' % (file_id, sorted(drop | missing)))
        surfs = [s for s in surfs if not any(s is g for g in gone)]
        notes.append('left out: %s (%d triangles%s)' % (', '.join(sorted(drop)) or 'surfaces', sum(len(s['I']) for s in gone),
                                                        ': %s' % rig['why_dropped'] if rig.get('why_dropped') else ''))
    if not surfs:
        raise Stop('%s: nothing drawn under the root' % file_id)
    for s in surfs:
        # a triangle's colour is its first vertex's (the game's surfaces are flat-coloured a triangle)
        s['TC'] = s['C'][s['I'][:, 0]]
    # a tyre the game sank a little into the ground: the whole vehicle is lifted onto it, and the binding's hitch and
    # beds (given in the file's frame before the lift: after any turn) with it
    low = min(float(s['P'][:, 1].min()) for s in surfs)
    lift = -low if low < 0 else 0.0
    if lift > 0:
        for s in surfs:
            s['P'] = s['P'] + np.array([0.0, lift, 0.0])
        if lift >= 0.0005:
            notes.append('lifted %.1f cm onto the ground' % (lift * 100))
    if rig.get('turn'):
        if rig['turn'] != 180:
            raise Stop('%s: turn is 180 or nothing' % file_id)
        for s in surfs:
            s['P'] = s['P'] * np.array([-1.0, 1.0, -1.0])
            s['N'] = s['N'] * np.array([-1.0, 1.0, -1.0])
        notes.append('turned half round: the source faces -Z')
    k = rig.get('max_colours')
    if k:
        by = {}
        for s in surfs:
            ex = s['mat'].get('extras', {})
            by.setdefault((ex.get('fam'), ex.get('lib')), []).append(s)
        for key, ss in by.items():
            tri_cols = np.concatenate([s['TC'] for s in ss])
            uniq, inv = np.unique(np.round(tri_cols, 4), axis=0, return_inverse=True)
            inv = inv.reshape(-1)
            if len(uniq) <= k:
                continue
            cen, lab = quantise(uniq, np.bincount(inv), k)
            at = 0
            for s in ss:
                n = len(s['I'])
                s['TC'] = cen[lab[inv[at:at + n]]]
                at += n
            notes.append('%s: %d vertex colours merged to %d' % (key[0], len(uniq), k))
    wheels = find_wheels(surfs) if rig.get('wheels', rig.get('kind') != 'prop') else []
    for s in surfs:
        if 'wheel' not in s:
            s['wheel'] = np.full(len(s['I']), -1, dtype=np.int64)

    # materials: one a (family, colour); colour per triangle from its first vertex. A prop painted in many colours
    # (`vertex_colour`, the default for kind prop) keeps them as COLOR_0 instead, one material a family: its image is
    # the detail map times g, and COLOR_0 the colour over g, g the larger of the family's brightest colour and what
    # brings the detail map's 99th percentile to 1, so neither the image nor the colour leaves 0..1 (glTF multiplies
    # them back)
    vc = bool(rig.get('vertex_colour', rig.get('kind') == 'prop'))
    mats, mat_of = [], {}
    fam_imgs = {}
    gain_of = {}
    for s in surfs:
        ex = s['mat'].get('extras', {})
        fam = ex.get('fam') or 'plain'
        F = families(repo, ex.get('texDir')).get(fam) or families(repo, None).get(fam)
        lib = ex.get('lib') or (F or {}).get('lib')
        # no library set (the game's `plain`, `brass` with no record): a flat colour, as the game draws it
        s['fam'], s['lib'], s['F'] = fam, lib or None, F or {}
        uvs = ex.get('uvScale') or [1.0, 1.0]
        uvo = ex.get('uvOffset') or [0.0, 0.0]
        s['UV'] = s['UV'] * np.array(uvs, dtype=np.float64) + np.array(uvo, dtype=np.float64)
        s['double'] = bool(ex.get('doubleSided', s['mat'].get('doubleSided', False)))
        tc = np.round(s['TC'] * 255.0).astype(np.int64)
        if vc:
            tc[:] = -1
        s['tc'] = tc
        for col in {tuple(c) for c in tc.tolist()}:
            key = (fam, lib, col, s['double'])
            if key not in mat_of:
                mat_of[key] = len(mats)
                mats.append(key)
    per_fam = {}
    for key in mats:
        per_fam.setdefault(key[0], []).append(key)
    mat_name = {}
    for fam, keys in per_fam.items():
        keys.sort(key=lambda k: -sum(k[2]))
        for n, key in enumerate(keys):
            mat_name[key] = '%s_%s%s' % (file_id, fam.lower(), '' if len(keys) == 1 else '_%d' % (n + 1))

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

    for key in mats:
        fam, lib, col, double = key
        src = next(s for s in surfs if s['fam'] == fam and s['lib'] == lib)
        F = src['F']
        name = mat_name[key]
        lin = np.array(col, dtype=np.float64) / 255.0
        if vc:
            lin = np.ones(3)
            cmax = max(float(np.max(s['C'])) for s in surfs if s['fam'] == fam and s['lib'] == lib)
        if lib is None:
            pbr = src['mat'].get('pbrMetallicRoughness', {})
            js['materials'].append({'name': name, 'doubleSided': double, 'pbrMetallicRoughness': {
                'baseColorFactor': [round(float(c), 5) for c in lin] + [1.0],
                'metallicFactor': float(pbr.get('metallicFactor', 0.0)),
                'roughnessFactor': float(pbr.get('roughnessFactor', 0.8))}})
            gain_of[key] = 1.0
            continue
        a, n, r = library(repo, lib)
        det = detail(a, F.get('tint') or {})
        if vc:
            g = max(min(1.0, 1.0 / max(float(np.percentile(det, 99)), 1e-4)), min(1.0, cmax))
            gain_of[key] = g
            lin = np.full(3, g)
        alb = _lin_to_srgb(det * lin)
        mat = {'name': name, 'doubleSided': double,
               'pbrMetallicRoughness': {'baseColorTexture': {'index': image(name + '_albedo', _jpeg(alb, 92))},
                                        'metallicFactor': 1.0, 'roughnessFactor': 1.0}}
        if (fam, lib) not in fam_imgs:
            base = '%s_%s' % (file_id, fam.lower())
            nt = image(base + '_normal', _jpeg(n, 95)) if n is not None else None
            rough = r if r is not None else np.full((SIZE, SIZE), 0.85)
            rlift = float(F.get('roughLift', 0.0))
            rough = np.clip(rough + (1.0 - rough) * rlift, 0.0, 1.0)
            metal = float(F.get('metal', 0.0) or 0.0)
            orm = np.stack([np.ones_like(rough), rough, np.full_like(rough, metal)], axis=-1)
            fam_imgs[(fam, lib)] = (nt, image(base + '_orm', _png(orm)), float(F.get('normalScale', 1.0)))
        nt, ot, nsc = fam_imgs[(fam, lib)]
        mat['pbrMetallicRoughness']['metallicRoughnessTexture'] = {'index': ot}
        if nt is not None:
            mat['normalTexture'] = {'index': nt}
            if abs(nsc - 1.0) > 1e-6:
                mat['normalTexture']['scale'] = nsc
        js['materials'].append(mat)
    # images shared by families: the ORM and normal are named for their family, so a second material of it names
    # the same image; nothing more to do

    def mesh_for(part, offset):
        prims = []
        for s in surfs:
            sel_part = s['wheel'] == part
            if not sel_part.any():
                continue
            for col in sorted({tuple(c) for c in s['tc'][sel_part].tolist()}):
                sel = sel_part & np.all(s['tc'] == np.array(col), axis=1)
                tris = s['I'][sel]
                used, inv = np.unique(tris.reshape(-1), return_inverse=True)
                P = (s['P'][used] - offset).astype(np.float32)
                N = s['N'][used].astype(np.float32)
                UV = s['UV'][used].astype(np.float32)
                ind = inv.reshape(-1).astype(np.uint16 if len(used) < 65536 else np.uint32)
                key = (s['fam'], s['lib'], col, s['double'])
                attrs = {'POSITION': acc(P, 5126, 'VEC3', 34962, True),
                         'NORMAL': acc(N, 5126, 'VEC3', 34962),
                         'TEXCOORD_0': acc(UV, 5126, 'VEC2', 34962)}
                if vc:
                    C = np.clip(s['C'][used][:, :3] / gain_of[key], 0.0, 1.0)
                    if not np.all(C > 0.995):
                        attrs['COLOR_0'] = acc(C.astype(np.float32), 5126, 'VEC3', 34962)
                prims.append({'attributes': attrs,
                              'indices': acc(ind, 5123 if ind.dtype == np.uint16 else 5125, 'SCALAR', 34963),
                              'material': mat_of[key]})
        return prims

    rootn = {'name': file_id, 'children': []}
    js['nodes'].append(rootn)
    body = mesh_for(-1, np.zeros(3))
    if body:
        js['meshes'].append({'name': '%s_body' % file_id, 'primitives': body})
        js['nodes'].append({'name': 'Body', 'mesh': len(js['meshes']) - 1})
        rootn['children'].append(len(js['nodes']) - 1)
    for wi, (nm, piv, rad, box) in enumerate(wheels):
        prims = mesh_for(wi, piv)
        js['meshes'].append({'name': '%s_%s' % (file_id, nm.lower()), 'primitives': prims})
        js['nodes'].append({'name': nm, 'mesh': len(js['meshes']) - 1,
                            'translation': [round(float(v), 5) for v in piv]})
        rootn['children'].append(len(js['nodes']) - 1)

    # body bounds: the collider, and the hitch's default
    allb = np.concatenate([s['P'][s['I'][s['wheel'] == -1].reshape(-1)] for s in surfs if (s['wheel'] == -1).any()])
    lo, hi = allb.min(0), allb.max(0)
    hitch = rig.get('hitch')
    sockets = []
    if hitch is False or rig.get('kind') == 'prop':
        # a prop (camp clutter) is drawn by nothing: no hitch
        pass
    elif hitch is not None:
        sockets.append(('Socket_Hitch', [hitch[0], hitch[1] + lift, hitch[2]]))
    else:
        front = allb[allb[:, 2] >= hi[2] - 0.05]
        hitch = [0.0, round(float(front[:, 1].mean()), 4), round(float(hi[2]), 4)]
        notes.append('Socket_Hitch at the front of the body, %s: review' % hitch)
        sockets.append(('Socket_Hitch', hitch))
    for bed in (rig.get('load') or {}).get('beds', []):
        sockets.append((bed['socket'], [bed['at'][0], bed['at'][1] + lift, bed['at'][2]]))
    for nm, at in sockets:
        js['nodes'].append({'name': nm, 'translation': [round(float(v), 5) for v in at]})
        rootn['children'].append(len(js['nodes']) - 1)

    js['scenes'] = [{'name': file_id + '_scene', 'nodes': [0]}]
    js['buffers'] = [{'byteLength': len(binc)}]
    if wheels:
        notes.append('wheels cut out of the body: %s' % ', '.join('%s (r %.2f)' % (w[0], w[2]) for w in wheels))
    notes.append('baked from the material library: %d materials over %s' % (
        len(mats), ', '.join(sorted({'%s (%s)' % (k[0], k[1]) for k in mats}))))
    return js, bytes(binc), (lo.tolist(), hi.tolist())
