#!/usr/bin/env python3
"""tools/pack/glb.py: read, edit and write binary glTF with the standard library only.

The asset packs (ASSET-PACK-PLANS.md) are made by editing the game's own GLBs: names changed, nodes dropped, what is no
longer reached pruned, the buffer repacked. Nothing here decodes an image or touches a vertex.

  js, binc = load(path)            the JSON chunk as a dict, the BIN chunk as bytes
  save(path, js, binc)             4-byte aligned, one buffer
  prune(js, binc) -> js, binc      keep only what the default scene reaches; repack the buffer views
  world_bounds(js)                 (min, max) over every mesh node of the default scene, node transforms applied
  tri_count(js), vert_count(js)    over the meshes the default scene reaches
  image_bytes(js, binc, i)         an embedded image's bytes
"""
import array
import json
import math
import mmap
import os
import struct
import sys

JSON_CHUNK = 0x4E4F534A
BIN_CHUNK = 0x004E4942


def load(path):
    with open(path, 'rb') as f:
        data = f.read()
    magic, version, length = struct.unpack_from('<4sII', data, 0)
    if magic != b'glTF' or version != 2:
        raise ValueError('%s is not a glTF 2 binary' % path)
    off = 12
    js = None
    binc = b''
    while off < length:
        clen, ctype = struct.unpack_from('<II', data, off)
        off += 8
        if ctype == JSON_CHUNK:
            js = json.loads(data[off:off + clen].decode('utf-8'))
        elif ctype == BIN_CHUNK:
            binc = data[off:off + clen]
        off += clen
    if js is None:
        raise ValueError('%s has no JSON chunk' % path)
    return js, binc


def view(path):
    """The whole file as a read-only memoryview over a memory map: nothing is copied into the
    process, so a 400 MB kit GLB is read through the page cache. Slices are views too; take
    bytes() of a slice that must outlive it or be decoded."""
    with open(path, 'rb') as f:
        if os.fstat(f.fileno()).st_size == 0:
            return memoryview(b'')
        return memoryview(mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ))


def load_json(path):
    """The JSON chunk alone, without reading the binary chunk (bounds and names need no more)."""
    with open(path, 'rb') as f:
        head = f.read(20)
        if len(head) < 20:
            raise ValueError('%s is too short for a glTF binary' % path)
        magic, version, _length, clen, ctype = struct.unpack('<4sIIII', head)
        if magic != b'glTF' or version != 2 or ctype != JSON_CHUNK:
            raise ValueError('%s is not a glTF 2 binary with a JSON chunk first' % path)
        return json.loads(f.read(clen).decode('utf-8'))


def save(path, js, binc):
    if binc:
        js['buffers'] = [{'byteLength': len(binc)}]
    else:
        js.pop('buffers', None)
    jb = json.dumps(js, separators=(',', ':'), ensure_ascii=False).encode('utf-8')
    jb += b' ' * (-len(jb) % 4)
    bb = binc + b'\x00' * (-len(binc) % 4)
    total = 12 + 8 + len(jb) + (8 + len(bb) if bb else 0)
    with open(path, 'wb') as f:
        f.write(struct.pack('<4sII', b'glTF', 2, total))
        f.write(struct.pack('<II', len(jb), JSON_CHUNK))
        f.write(jb)
        if bb:
            f.write(struct.pack('<II', len(bb), BIN_CHUNK))
            f.write(bb)


COMPONENT = {5120: ('b', 1), 5121: ('B', 1), 5122: ('h', 2), 5123: ('H', 2), 5125: ('I', 4), 5126: ('f', 4)}
WIDTH = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT2': 4, 'MAT3': 9, 'MAT4': 16}


def read_accessor(js, binc, index):
    """An accessor's values as a flat array, honouring byteStride. None for a sparse accessor or one with no view."""
    a = js['accessors'][index]
    if 'bufferView' not in a or 'sparse' in a:
        return None
    code, size = COMPONENT[a['componentType']]
    width = WIDTH[a['type']]
    bv = js['bufferViews'][a['bufferView']]
    start = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    stride = bv.get('byteStride') or size * width
    count = a['count']
    out = array.array(code)
    if stride == size * width:
        out.frombytes(binc[start:start + count * stride])
    else:
        for i in range(count):
            o = start + i * stride
            out.frombytes(binc[o:o + size * width])
    if sys.byteorder != 'little':
        out.byteswap()
    return out


def scene_roots(js):
    scenes = js.get('scenes') or []
    if not scenes:
        return []
    return list(scenes[js.get('scene', 0)].get('nodes', []))


def reached_nodes(js):
    """Node indices the default scene reaches, parents before children."""
    nodes = js.get('nodes', [])
    out = []
    seen = set()
    stack = list(reversed(scene_roots(js)))
    while stack:
        i = stack.pop()
        if i in seen:
            continue
        seen.add(i)
        out.append(i)
        stack.extend(reversed(nodes[i].get('children', [])))
    return out


def _mat_mul(a, b):
    return [sum(a[r * 4 + k] * b[k * 4 + c] for k in range(4)) for r in range(4) for c in range(4)]


def node_matrix(n):
    """A node's local matrix, row-major."""
    if 'matrix' in n:
        m = n['matrix']
        return [m[c * 4 + r] for r in range(4) for c in range(4)]
    tx, ty, tz = n.get('translation', [0, 0, 0])
    qx, qy, qz, qw = n.get('rotation', [0, 0, 0, 1])
    sx, sy, sz = n.get('scale', [1, 1, 1])
    r = [1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy - qz * qw), 2 * (qx * qz + qy * qw),
         2 * (qx * qy + qz * qw), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz - qx * qw),
         2 * (qx * qz - qy * qw), 2 * (qy * qz + qx * qw), 1 - 2 * (qx * qx + qy * qy)]
    return [r[0] * sx, r[1] * sy, r[2] * sz, tx,
            r[3] * sx, r[4] * sy, r[5] * sz, ty,
            r[6] * sx, r[7] * sy, r[8] * sz, tz,
            0, 0, 0, 1]


def world_matrices(js):
    nodes = js.get('nodes', [])
    out = {}
    ident = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]

    def walk(i, parent):
        m = _mat_mul(parent, node_matrix(nodes[i]))
        out[i] = m
        for c in nodes[i].get('children', []):
            walk(c, m)

    for r in scene_roots(js):
        walk(r, ident)
    return out


def is_identity(m, eps=1e-6):
    ident = (1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
    return all(abs(a - b) <= eps for a, b in zip(m, ident))


def decompose(m):
    """A row-major matrix as (translation, rotation quaternion xyzw, scale). The rotation is only meaningful when the
    matrix has no shear; a mirrored matrix gives a negative x scale."""
    t = [m[3], m[7], m[11]]
    cols = [[m[0], m[4], m[8]], [m[1], m[5], m[9]], [m[2], m[6], m[10]]]
    s = [math.sqrt(sum(v * v for v in c)) for c in cols]
    det = (m[0] * (m[5] * m[10] - m[6] * m[9]) - m[1] * (m[4] * m[10] - m[6] * m[8])
           + m[2] * (m[4] * m[9] - m[5] * m[8]))
    if det < 0:
        s[0] = -s[0]
    r = [[cols[c][row] / s[c] if s[c] else 0.0 for c in range(3)] for row in range(3)]
    tr = r[0][0] + r[1][1] + r[2][2]
    if tr > 0:
        k = math.sqrt(tr + 1.0) * 2
        q = [(r[2][1] - r[1][2]) / k, (r[0][2] - r[2][0]) / k, (r[1][0] - r[0][1]) / k, 0.25 * k]
    elif r[0][0] > r[1][1] and r[0][0] > r[2][2]:
        k = math.sqrt(1.0 + r[0][0] - r[1][1] - r[2][2]) * 2
        q = [0.25 * k, (r[0][1] + r[1][0]) / k, (r[0][2] + r[2][0]) / k, (r[2][1] - r[1][2]) / k]
    elif r[1][1] > r[2][2]:
        k = math.sqrt(1.0 + r[1][1] - r[0][0] - r[2][2]) * 2
        q = [(r[0][1] + r[1][0]) / k, 0.25 * k, (r[1][2] + r[2][1]) / k, (r[0][2] - r[2][0]) / k]
    else:
        k = math.sqrt(1.0 + r[2][2] - r[0][0] - r[1][1]) * 2
        q = [(r[0][2] + r[2][0]) / k, (r[1][2] + r[2][1]) / k, 0.25 * k, (r[1][0] - r[0][1]) / k]
    return t, q, s


def set_transform(node, m, places=6):
    """Write a row-major matrix onto a node as translation, rotation and scale, each left out when it is the default."""
    for k in ('matrix', 'translation', 'rotation', 'scale'):
        node.pop(k, None)
    t, q, s = decompose(m)
    if any(abs(v) > 1e-7 for v in t):
        node['translation'] = [round(v, places) for v in t]
    if abs(abs(q[3]) - 1) > 1e-7:
        node['rotation'] = [round(v, places) for v in q]
    if any(abs(v - 1) > 1e-6 for v in s):
        node['scale'] = [round(v, places) for v in s]


def image_info(data):
    """(kind, width, height) of PNG or JPEG bytes; (None, 0, 0) for anything else."""
    if data[:8] == b'\x89PNG\r\n\x1a\n':
        w, h = struct.unpack('>II', data[16:24])
        return 'png', w, h
    if data[:2] == b'\xff\xd8':
        i = 2
        n = len(data)
        while i + 9 < n:
            if data[i] != 0xFF:
                i += 1
                continue
            marker = data[i + 1]
            if marker in (0xD8, 0x01) or 0xD0 <= marker <= 0xD7:
                i += 2
                continue
            seg = struct.unpack('>H', data[i + 2:i + 4])[0]
            if marker in (0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF):
                h, w = struct.unpack('>HH', data[i + 5:i + 9])
                return 'jpeg', w, h
            i += 2 + seg
        return 'jpeg', 0, 0
    return None, 0, 0


def world_bounds(js):
    """(min, max) of every mesh the default scene draws, from the accessors' own bounds (their eight corners moved by
    the node's matrix). None when the scene draws nothing."""
    nodes = js.get('nodes', [])
    lo = [float('inf')] * 3
    hi = [float('-inf')] * 3
    hit = False
    for i, m in world_matrices(js).items():
        if 'mesh' not in nodes[i]:
            continue
        for p in js['meshes'][nodes[i]['mesh']]['primitives']:
            a = js['accessors'][p['attributes']['POSITION']]
            mn, mx = a['min'], a['max']
            for cx in (mn[0], mx[0]):
                for cy in (mn[1], mx[1]):
                    for cz in (mn[2], mx[2]):
                        w = (m[0] * cx + m[1] * cy + m[2] * cz + m[3],
                             m[4] * cx + m[5] * cy + m[6] * cz + m[7],
                             m[8] * cx + m[9] * cy + m[10] * cz + m[11])
                        for k in range(3):
                            lo[k] = min(lo[k], w[k])
                            hi[k] = max(hi[k], w[k])
                        hit = True
    return (lo, hi) if hit else None


def _reached_meshes(js):
    nodes = js.get('nodes', [])
    return sorted(set(nodes[i]['mesh'] for i in reached_nodes(js) if 'mesh' in nodes[i]))


def tri_count(js):
    n = 0
    for mi in _reached_meshes(js):
        for p in js['meshes'][mi]['primitives']:
            if p.get('mode', 4) != 4:
                continue
            a = js['accessors'][p['indices']] if 'indices' in p else js['accessors'][p['attributes']['POSITION']]
            n += a['count'] // 3
    return n


def vert_count(js):
    return sum(js['accessors'][p['attributes']['POSITION']]['count']
               for mi in _reached_meshes(js) for p in js['meshes'][mi]['primitives'])


def image_bytes(js, binc, i):
    im = js['images'][i]
    if 'bufferView' not in im:
        return None
    bv = js['bufferViews'][im['bufferView']]
    o = bv.get('byteOffset', 0)
    return binc[o:o + bv['byteLength']]


TEXTURE_SLOTS = (('pbrMetallicRoughness', 'baseColorTexture'), ('pbrMetallicRoughness', 'metallicRoughnessTexture'),
                 (None, 'normalTexture'), (None, 'occlusionTexture'), (None, 'emissiveTexture'))


def material_textures(mat):
    """[(slot name, texture info dict)] of a material's standard slots."""
    out = []
    for group, key in TEXTURE_SLOTS:
        src = mat.get(group, {}) if group else mat
        if key in src:
            out.append((key, src[key]))
    return out


def prune(js, binc):
    """Keep only what the default scene reaches (nodes, meshes, skins, the animations that still have a target,
    materials, textures, images, samplers, accessors, buffer views) and repack the buffer. Returns a new (js, binc)."""
    js = json.loads(json.dumps(js))
    nodes = js.get('nodes', [])
    keep_nodes = reached_nodes(js)
    used_skins = sorted(set(nodes[i]['skin'] for i in keep_nodes if 'skin' in nodes[i]))
    extra = set()
    for si in used_skins:
        extra.update(js['skins'][si].get('joints', []))
        if 'skeleton' in js['skins'][si]:
            extra.add(js['skins'][si]['skeleton'])
    keep_nodes = keep_nodes + sorted(extra - set(keep_nodes))
    nmap = {old: new for new, old in enumerate(keep_nodes)}

    used_meshes = sorted(set(nodes[i]['mesh'] for i in keep_nodes if 'mesh' in nodes[i]))
    mmap = {old: new for new, old in enumerate(used_meshes)}
    smap = {old: new for new, old in enumerate(used_skins)}

    acc_used = []

    def use_acc(i):
        if i is not None and i not in acc_used:
            acc_used.append(i)

    mat_used = []
    for mi in used_meshes:
        for p in js['meshes'][mi]['primitives']:
            for a in p['attributes'].values():
                use_acc(a)
            use_acc(p.get('indices'))
            for t in p.get('targets', []):
                for a in t.values():
                    use_acc(a)
            if 'material' in p and p['material'] not in mat_used:
                mat_used.append(p['material'])
    for si in used_skins:
        use_acc(js['skins'][si].get('inverseBindMatrices'))
    anims = []
    for an in js.get('animations', []):
        chans = [c for c in an['channels'] if c['target'].get('node') in nmap]
        if not chans:
            continue
        samp_used = sorted(set(c['sampler'] for c in chans))
        sm = {old: new for new, old in enumerate(samp_used)}
        new = dict(an)
        new['samplers'] = [dict(an['samplers'][s]) for s in samp_used]
        new['channels'] = [dict(c, sampler=sm[c['sampler']], target=dict(c['target'], node=nmap[c['target']['node']]))
                           for c in chans]
        for s in new['samplers']:
            use_acc(s['input'])
            use_acc(s['output'])
        anims.append(new)
    mat_used.sort()
    matmap = {old: new for new, old in enumerate(mat_used)}

    tex_used = []
    for mi in mat_used:
        for _, info in material_textures(js['materials'][mi]):
            if info['index'] not in tex_used:
                tex_used.append(info['index'])
    tex_used.sort()
    texmap = {old: new for new, old in enumerate(tex_used)}
    img_used = sorted(set(js['textures'][t]['source'] for t in tex_used if 'source' in js['textures'][t]))
    imgmap = {old: new for new, old in enumerate(img_used)}
    smp_used = sorted(set(js['textures'][t]['sampler'] for t in tex_used if 'sampler' in js['textures'][t]))
    smpmap = {old: new for new, old in enumerate(smp_used)}

    acc_used.sort()
    accmap = {old: new for new, old in enumerate(acc_used)}
    bv_used = []
    for a in acc_used:
        bv = js['accessors'][a].get('bufferView')
        if bv is not None and bv not in bv_used:
            bv_used.append(bv)
    for i in img_used:
        bv = js['images'][i].get('bufferView')
        if bv is not None and bv not in bv_used:
            bv_used.append(bv)
    bv_used.sort()
    bvmap = {old: new for new, old in enumerate(bv_used)}

    out = bytearray()
    new_bvs = []
    for old in bv_used:
        bv = dict(js['bufferViews'][old])
        o = bv.get('byteOffset', 0)
        out += b'\x00' * (-len(out) % 4)
        bv['byteOffset'] = len(out)
        bv['buffer'] = 0
        out += binc[o:o + bv['byteLength']]
        new_bvs.append(bv)

    new_nodes = []
    for old in keep_nodes:
        n = dict(nodes[old])
        if 'children' in n:
            n['children'] = [nmap[c] for c in n['children'] if c in nmap]
            if not n['children']:
                del n['children']
        if 'mesh' in n:
            n['mesh'] = mmap[n['mesh']]
        if 'skin' in n:
            n['skin'] = smap[n['skin']]
        new_nodes.append(n)
    new_meshes = []
    for old in used_meshes:
        m = json.loads(json.dumps(js['meshes'][old]))
        for p in m['primitives']:
            p['attributes'] = {k: accmap[v] for k, v in p['attributes'].items()}
            if 'indices' in p:
                p['indices'] = accmap[p['indices']]
            if 'targets' in p:
                p['targets'] = [{k: accmap[v] for k, v in t.items()} for t in p['targets']]
            if 'material' in p:
                p['material'] = matmap[p['material']]
        new_meshes.append(m)
    new_skins = []
    for old in used_skins:
        s = dict(js['skins'][old])
        s['joints'] = [nmap[j] for j in s.get('joints', [])]
        if 'skeleton' in s:
            s['skeleton'] = nmap[s['skeleton']]
        if 'inverseBindMatrices' in s:
            s['inverseBindMatrices'] = accmap[s['inverseBindMatrices']]
        new_skins.append(s)
    for an in anims:
        for s in an['samplers']:
            s['input'] = accmap[s['input']]
            s['output'] = accmap[s['output']]
    new_mats = []
    for old in mat_used:
        m = json.loads(json.dumps(js['materials'][old]))
        for _, info in material_textures(m):
            info['index'] = texmap[info['index']]
        new_mats.append(m)
    new_tex = []
    for old in tex_used:
        t = dict(js['textures'][old])
        if 'source' in t:
            t['source'] = imgmap[t['source']]
        if 'sampler' in t:
            t['sampler'] = smpmap[t['sampler']]
        new_tex.append(t)
    new_imgs = []
    for old in img_used:
        im = dict(js['images'][old])
        if 'bufferView' in im:
            im['bufferView'] = bvmap[im['bufferView']]
        new_imgs.append(im)
    new_accs = []
    for old in acc_used:
        a = dict(js['accessors'][old])
        if 'bufferView' in a:
            a['bufferView'] = bvmap[a['bufferView']]
        new_accs.append(a)

    res = {'asset': js.get('asset', {'version': '2.0'})}
    for k in ('extensionsUsed', 'extensionsRequired', 'extras'):
        if k in js:
            res[k] = js[k]
    res['scene'] = 0
    res['scenes'] = [{'nodes': [nmap[r] for r in scene_roots(js)]}]
    name = (js.get('scenes') or [{}])[js.get('scene', 0)].get('name')
    if name:
        res['scenes'][0]['name'] = name
    for key, val in (('nodes', new_nodes), ('meshes', new_meshes), ('skins', new_skins), ('animations', anims),
                     ('materials', new_mats), ('textures', new_tex), ('images', new_imgs),
                     ('samplers', [js['samplers'][i] for i in smp_used]), ('accessors', new_accs),
                     ('bufferViews', new_bvs)):
        if val:
            res[key] = val
    return res, bytes(out)
