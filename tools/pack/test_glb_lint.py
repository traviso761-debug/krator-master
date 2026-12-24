#!/usr/bin/env python3
"""tools/pack/test_glb_lint.py: the lint fails what it says it fails.

  python tools/pack/test_glb_lint.py

Builds one small clean prop in memory (a textured quad on the origin with a socket), checks that the lint passes it,
then breaks it one way at a time and checks that the named check, and only an error, catches each. Also round-trips
glb.save / load / prune. No file of the repo is read: it runs in a checkout whose GLBs are LFS pointers.
"""
import copy
import os
import struct
import sys
import tempfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.dirname(HERE))
import glb  # noqa: E402
import glb_lint  # noqa: E402

FAILS = []
COUNT = [0]


def ok(cond, what):
    COUNT[0] += 1
    if not cond:
        FAILS.append(what)
        print('FAIL %s' % what)


def png(w, h, rgb):
    def chunk(kind, data):
        return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data) & 0xffffffff)
    raw = b''.join(b'\x00' + bytes(rgb) * w for _ in range(h))
    return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b''))


def clean(name='test_crate'):
    """A 1 m leaning quad standing on y = 0, centred, with three images and one socket."""
    pos = [-0.5, 0, -0.1, 0.5, 0, -0.1, 0.5, 1, 0.1, -0.5, 1, 0.1]
    nrm = [0, 0, 1] * 4
    tan = [1, 0, 0, 1] * 4
    uv = [0, 1, 1, 1, 1, 0, 0, 0]
    idx = [0, 1, 2, 0, 2, 3]
    blobs = [struct.pack('<12f', *pos), struct.pack('<12f', *nrm), struct.pack('<16f', *tan), struct.pack('<8f', *uv),
             struct.pack('<6H', *idx), png(4, 4, (200, 150, 90)), png(4, 4, (255, 128, 0)), png(4, 4, (128, 128, 255))]
    binc = bytearray()
    views = []
    for b in blobs:
        binc += b'\x00' * (-len(binc) % 4)
        views.append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(b)})
        binc += b
    js = {
        'asset': {'version': '2.0', 'generator': 'test'},
        'scene': 0, 'scenes': [{'name': name + '_scene', 'nodes': [0]}],
        'nodes': [{'name': name, 'mesh': 0, 'children': [1]},
                  {'name': 'Socket_Emblem', 'translation': [0, 0.5, 0.01]}],
        'meshes': [{'name': name, 'primitives': [{'attributes': {'POSITION': 0, 'NORMAL': 1, 'TANGENT': 2, 'TEXCOORD_0': 3},
                                                  'indices': 4, 'material': 0}]}],
        'materials': [{'name': name + '_wood',
                       'pbrMetallicRoughness': {'baseColorTexture': {'index': 0}, 'metallicRoughnessTexture': {'index': 1}},
                       'normalTexture': {'index': 2}, 'occlusionTexture': {'index': 1}}],
        'textures': [{'source': 0, 'sampler': 0}, {'source': 1, 'sampler': 0}, {'source': 2, 'sampler': 0}],
        'images': [{'name': name + '_wood_albedo', 'mimeType': 'image/png', 'bufferView': 5},
                   {'name': name + '_wood_orm', 'mimeType': 'image/png', 'bufferView': 6},
                   {'name': name + '_wood_normal', 'mimeType': 'image/png', 'bufferView': 7}],
        'samplers': [{'magFilter': 9729, 'minFilter': 9987}],
        'accessors': [
            {'bufferView': 0, 'componentType': 5126, 'count': 4, 'type': 'VEC3', 'min': [-0.5, 0, -0.1], 'max': [0.5, 1, 0.1]},
            {'bufferView': 1, 'componentType': 5126, 'count': 4, 'type': 'VEC3'},
            {'bufferView': 2, 'componentType': 5126, 'count': 4, 'type': 'VEC4'},
            {'bufferView': 3, 'componentType': 5126, 'count': 4, 'type': 'VEC2'},
            {'bufferView': 4, 'componentType': 5123, 'count': 6, 'type': 'SCALAR'}],
        'bufferViews': views,
    }
    return js, bytes(binc)


def run(tmp, js, binc, stem='test_crate', opts=None):
    path = os.path.join(tmp, stem + '.glb')
    glb.save(path, js, binc)
    return glb_lint.lint_file(path, opts if opts is not None else {'pivot': 'base-centre', 'texture_px': 1024})


def neg(tmp, what, check, breaker, stem='test_crate', opts=None):
    """A fault the lint must call an error under `check`; the unbroken file must pass."""
    js, binc = clean()
    out = breaker(js, binc)
    if isinstance(out, tuple):
        js, binc = out
    f = run(tmp, js, binc, stem, opts)
    ok(any(e.startswith(check + ':') for e in f.errors), '%s: wanted an error from "%s", got %s' % (what, check, f.errors))


def main():
    tmp = tempfile.mkdtemp(prefix='glb_lint_test_')
    js, binc = clean()
    f = run(tmp, js, binc)
    ok(not f.errors and not f.warnings, 'the clean prop passes with no warning: %s %s' % (f.errors, f.warnings))
    ok(f.stats.get('tris') == 2 and f.stats.get('sockets') == 1, 'the clean prop measures 2 triangles and 1 socket')

    js2, binc2 = glb.load(os.path.join(tmp, 'test_crate.glb'))
    ok(js2['nodes'] == js['nodes'] and binc2[:len(binc)] == binc, 'save then load gives the same nodes and buffer')
    p, pb = glb.prune(js2, binc2)
    ok(all(len(p.get(k, [])) == len(js2.get(k, [])) for k in ('nodes', 'meshes', 'materials', 'images', 'accessors')),
       'prune drops nothing from a file with nothing spare')
    spare = copy.deepcopy(js2)
    spare['nodes'].append({'name': 'Loose', 'mesh': 0})
    spare['materials'].append({'name': 'Unused'})
    p, pb = glb.prune(spare, binc2)
    ok(len(p['nodes']) == 2 and len(p['materials']) == 1, 'prune drops a node and a material nothing reaches')
    lo, hi = glb.world_bounds(js2)
    ok(lo == [-0.5, 0, -0.1] and hi == [0.5, 1, 0.1], 'world_bounds reads the quad')
    moved = copy.deepcopy(js2)
    moved['nodes'][0]['translation'] = [1, 2, 3]
    moved['nodes'][0]['rotation'] = [0, 0.7071068, 0, 0.7071068]
    lo, hi = glb.world_bounds(moved)
    ok(abs(lo[0] - 0.9) < 1e-5 and abs(hi[1] - 3) < 1e-5 and abs(lo[2] - 2.5) < 1e-5 and abs(hi[2] - 3.5) < 1e-5,
       'world_bounds applies a node\'s move and turn: %s %s' % (lo, hi))
    t, q, s = glb.decompose(glb.node_matrix(moved['nodes'][0]))
    ok(max(abs(a - b) for a, b in zip(t + q + s, [1, 2, 3, 0, 0.7071068, 0, 0.7071068, 1, 1, 1])) < 1e-5,
       'decompose gives back a node\'s translation, rotation and scale')

    def name_node(n):
        def f(js, binc):
            js['nodes'][0]['name'] = n
        return f

    def set_at(path, value):
        def f(js, binc):
            o = js
            for k in path[:-1]:
                o = o[k]
            o[path[-1]] = value
        return f

    neg(tmp, 'a root named for something else', 'scene', name_node('other_crate'))
    neg(tmp, 'a root that is moved', 'scene', set_at(['nodes', 0, 'translation'], [0, 0.2, 0]))
    neg(tmp, 'a second scene', 'scene', lambda js, b: js['scenes'].append({'nodes': [0]}))
    neg(tmp, 'a scene named as its root (Godot calls its scene root test_crate2)', 'scene',
        set_at(['scenes', 0, 'name'], 'test_crate'))
    neg(tmp, 'a scene with no name (Godot falls back on the file name: the same clash)', 'scene',
        lambda js, b: js['scenes'][0].pop('name'))
    neg(tmp, 'a scene called Scene (the same fallback)', 'scene', set_at(['scenes', 0, 'name'], 'Scene'))
    neg(tmp, 'a Krator word in the scene name', 'names', set_at(['scenes', 0, 'name'], 'voth_scene'))
    neg(tmp, 'a node the scene does not reach', 'reach', lambda js, b: js['nodes'].append({'name': 'Loose'}))
    neg(tmp, 'a material nothing uses', 'reach', lambda js, b: js['materials'].append({'name': 'Spare'}))
    neg(tmp, 'a Krator word in a material', 'names', set_at(['materials', 0, 'name'], 'test_crate_voth_oak'))
    neg(tmp, 'a Krator word in a camel-case mesh name', 'names', set_at(['meshes', 0, 'name'], 'JimjamCrateMesh'))
    neg(tmp, 'a Krator word in the generator', 'names', set_at(['asset', 'generator'], 'Krator build tool'))
    neg(tmp, 'a default name', 'names', set_at(['materials', 0, 'name'], 'Material.001'))
    neg(tmp, 'a name with a space', 'names', set_at(['images', 0, 'name'], 'wood albedo'))
    neg(tmp, 'a base colour image with no normal map', 'material', lambda js, b: js['materials'][0].pop('normalTexture'))
    neg(tmp, 'a base colour image with no ORM image', 'material', lambda js, b: (
        js['materials'][0]['pbrMetallicRoughness'].pop('metallicRoughnessTexture'), js['materials'][0].pop('occlusionTexture')) and None)
    neg(tmp, 'a missing normal attribute', 'mesh', lambda js, b: js['meshes'][0]['primitives'][0]['attributes'].pop('NORMAL'))
    neg(tmp, 'accessor bounds that are not the vertices\'', 'mesh', set_at(['accessors', 0, 'max'], [0.5, 2, 0.1]))

    def bad_index(js, binc):
        bv = js['bufferViews'][4]
        b = bytearray(binc)
        struct.pack_into('<H', b, bv['byteOffset'], 9)
        return js, bytes(b)
    neg(tmp, 'an index past the vertices', 'mesh', bad_index)

    def nan_pos(js, binc):
        b = bytearray(binc)
        struct.pack_into('<f', b, js['bufferViews'][0]['byteOffset'], float('nan'))
        return js, bytes(b)
    neg(tmp, 'a NaN position', 'mesh', nan_pos)
    neg(tmp, 'the normal slot bound to the albedo', 'material', set_at(['materials', 0, 'normalTexture'], {'index': 0}))
    neg(tmp, 'an image that says JPEG and is PNG', 'image', set_at(['images', 0, 'mimeType'], 'image/jpeg'))
    neg(tmp, 'an image over the budget', 'image', lambda js, b: None, opts={'texture_px': 2})

    def lifted(js, binc):
        b = bytearray(binc)
        o = js['bufferViews'][0]['byteOffset']
        for i in range(4):
            y = struct.unpack_from('<f', b, o + i * 12 + 4)[0]
            struct.pack_into('<f', b, o + i * 12 + 4, y + 0.3)
        js['accessors'][0]['min'][1] = 0.3
        js['accessors'][0]['max'][1] = 1.3
        return js, bytes(b)
    neg(tmp, 'a prop floating 30 cm over its origin', 'pivot', lifted)
    f = run(tmp, *lifted(*clean('test_crate_heap')), stem='test_crate_heap')
    ok(not any(e.startswith('pivot') for e in f.errors), 'a stack part is not held to the whole prop\'s pivot rule')
    neg(tmp, 'a socket name outside the table', 'sockets', set_at(['nodes', 1, 'name'], 'Socket_CultureSeal'))
    neg(tmp, 'a buffer view past the buffer', 'container', set_at(['bufferViews', 7, 'byteLength'], 10 ** 6))

    # a pack of rigs (pack.animated, pivot ground, its own socket names): the quad on one bone, with one clip
    RIG = {'pivot': 'ground', 'animated': True, 'sockets': ('Socket_Emblem', 'Socket_Load'), 'texture_px': 1024}

    def rigged(js, binc):
        b = bytearray(binc)

        def add(data, acc):
            b.extend(b'\x00' * (-len(b) % 4))
            js['bufferViews'].append({'buffer': 0, 'byteOffset': len(b), 'byteLength': len(data)})
            b.extend(data)
            acc['bufferView'] = len(js['bufferViews']) - 1
            js['accessors'].append(acc)
            return len(js['accessors']) - 1
        ident = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
        ibm = add(struct.pack('<16f', *ident), {'componentType': 5126, 'count': 1, 'type': 'MAT4'})
        jn = add(struct.pack('<16B', *([0, 0, 0, 0] * 4)), {'componentType': 5121, 'count': 4, 'type': 'VEC4'})
        wt = add(struct.pack('<16f', *([1, 0, 0, 0] * 4)), {'componentType': 5126, 'count': 4, 'type': 'VEC4'})
        tm = add(struct.pack('<2f', 0, 1), {'componentType': 5126, 'count': 2, 'type': 'SCALAR', 'min': [0], 'max': [1]})
        tr = add(struct.pack('<6f', 0, 0, 0, 0, 0.1, 0), {'componentType': 5126, 'count': 2, 'type': 'VEC3'})
        js['nodes'].append({'name': 'Spine'})
        js['nodes'][0]['children'].append(2)
        js['nodes'][0]['skin'] = 0
        js['skins'] = [{'name': 'test_crate_skeleton', 'joints': [2], 'inverseBindMatrices': ibm}]
        js['meshes'][0]['primitives'][0]['attributes'].update({'JOINTS_0': jn, 'WEIGHTS_0': wt})
        js['animations'] = [{'name': 'walk', 'samplers': [{'input': tm, 'output': tr, 'interpolation': 'LINEAR'}],
                             'channels': [{'sampler': 0, 'target': {'node': 2, 'path': 'translation'}}]}]
        return js, bytes(b)

    def rig_neg(what, check, fault, opts=RIG):
        def breaker(js, binc):
            js, binc = rigged(js, binc)
            out = fault(js, binc)
            return out if isinstance(out, tuple) else (js, binc)
        neg(tmp, what, check, breaker, opts=opts)

    f = run(tmp, *rigged(*clean()), opts=RIG)
    ok(not f.errors, 'a rigged prop with a clip passes in a pack of rigs: %s' % f.errors)
    ok(f.stats.get('bones') == 1 and f.stats.get('clips') == ['walk'], 'the rig measures 1 bone and the clip walk')
    rig_neg('a skin and a clip in a pack of static props', 'scene', lambda js, b: None, opts={'pivot': 'base-centre'})

    def half_weights(js, binc):
        b = bytearray(binc)
        o = js['bufferViews'][js['accessors'][7]['bufferView']]['byteOffset']
        struct.pack_into('<f', b, o, 0.5)
        return js, bytes(b)
    rig_neg('a vertex whose weights sum to a half', 'rig', half_weights)

    def far_joint(js, binc):
        b = bytearray(binc)
        struct.pack_into('<B', b, js['bufferViews'][js['accessors'][6]['bufferView']]['byteOffset'], 3)
        return js, bytes(b)
    rig_neg('a vertex weighted to a joint the skin has not', 'rig', far_joint)
    rig_neg('a skin with no bind matrices', 'rig', lambda js, b: js['skins'][0].pop('inverseBindMatrices'))
    rig_neg('a clip with no name', 'rig', lambda js, b: js['animations'][0].pop('name'))
    rig_neg('a clip named in two words', 'rig', set_at(['animations', 0, 'name'], 'Walk Cycle'))
    rig_neg('a Krator word in a clip name', 'names', set_at(['animations', 0, 'name'], 'voth_walk'))
    rig_neg('a clip with more values than keys', 'rig', set_at(['animations', 0, 'samplers', 0, 'output'], 0))
    rig_neg('a socket listed among a skin\'s joints (Godot makes it a bone, not a node)', 'sockets',
            set_at(['nodes', 2, 'name'], 'Socket_Load'))
    rig_neg('a rig floating 30 cm over the ground', 'pivot', lifted)
    rig_neg('a socket name the pack does not list', 'sockets', set_at(['nodes', 1, 'name'], 'Socket_Seal'))
    f = run(tmp, *rigged(*clean()), opts=dict(RIG, sockets=('Socket_Load',)))
    ok(any(e.startswith('sockets:') for e in f.errors), 'a pack\'s own socket list replaces the default table')

    # a side load hangs beside the animal: its socket may lie half a metre out sideways, no further; another socket
    # 10 cm (the prop's half width is 0.5)
    SIDE = dict(RIG, sockets=('Socket_Load', 'Socket_Load_Left'))

    def socket_at(name, x):
        def f(js, binc):
            js, binc = rigged(js, binc)
            js['nodes'][1]['name'] = name
            js['nodes'][1]['translation'] = [x, 0.5, 0.0]
            js['nodes'][1].pop('matrix', None)
            return js, binc
        return f
    warned = lambda f: any(w.startswith('sockets:') for w in f.warnings)
    ok(not warned(run(tmp, *socket_at('Socket_Load_Left', 0.9)(*clean()), opts=SIDE)),
       'a side load\'s socket 40 cm out sideways is not called outside the prop')
    ok(warned(run(tmp, *socket_at('Socket_Load_Left', 1.2)(*clean()), opts=SIDE)),
       'a side load\'s socket 70 cm out sideways is called outside the prop')
    ok(warned(run(tmp, *socket_at('Socket_Load', 0.9)(*clean()), opts=SIDE)),
       'a top load\'s socket 40 cm out sideways is called outside the prop')

    print('test_glb_lint: %d checks, %d failed' % (COUNT[0], len(FAILS)))
    return 1 if FAILS else 0


if __name__ == '__main__':
    sys.exit(main())
