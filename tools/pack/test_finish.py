#!/usr/bin/env python3
"""Tests for tools/pack/finish.py: tangents by the glTF rule, images to powers of two.

  python tools/pack/test_finish.py
"""
import io
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import finish  # noqa: E402
import glb  # noqa: E402

FAILS = []
RUN = [0]


def ok(cond, what):
    RUN[0] += 1
    if not cond:
        FAILS.append(what)
        print('FAIL', what)


def close(a, b, eps=1e-5):
    return all(abs(x - y) < eps for x, y in zip(a, b))


QUAD = [0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0]
UP = [0, 0, 1] * 4
IDX = [0, 1, 2, 0, 2, 3]

# the image's top (V = 0) at y = 1: +U is +x, and up the image is +y
t = finish.tangents(QUAD, UP, [0, 1, 1, 1, 1, 0, 0, 0], IDX)
ok(close(t[0][:3], [1, 0, 0]), 'a plain quad: the tangent is +x')
ok(all(r[3] == 1.0 for r in t), 'a plain quad: w is +1 (cross(N, T) is +y, up the image)')

# mirrored in U: the tangent turns round, w turns over so the bitangent still points up the image
t = finish.tangents(QUAD, UP, [1, 1, 0, 1, 0, 0, 1, 0], IDX)
ok(close(t[0][:3], [-1, 0, 0]), 'mirrored in U: the tangent is -x')
ok(all(r[3] == -1.0 for r in t), 'mirrored in U: w is -1')

# mirrored in V: the tangent stays, w turns over
t = finish.tangents(QUAD, UP, [0, 0, 1, 0, 1, 1, 0, 1], IDX)
ok(close(t[0][:3], [1, 0, 0]) and all(r[3] == -1.0 for r in t), 'mirrored in V: tangent +x, w -1')

# no UV to go by: still unit length and square to the normal
t = finish.tangents(QUAD, UP, [0.5, 0.5] * 4, IDX)
ok(all(abs(sum(c * c for c in r[:3]) - 1) < 1e-5 and abs(r[2]) < 1e-6 for r in t), 'no UV: a unit tangent in the plane')

# a tilted normal: the tangent is made square to it
tilt = [0, 0.6, 0.8] * 4
t = finish.tangents(QUAD, tilt, [0, 1, 1, 1, 1, 0, 0, 0], IDX)
ok(all(abs(r[1] * 0.6 + r[2] * 0.8) < 1e-5 for r in t), 'a tilted normal: the tangent is square to it')

ok(finish._pot(800, 1024) == 1024 and finish._pot(1000, 1024) == 1024 and finish._pot(768, 1024) == 1024,
   '800, 1000 and 768 go to 1024')
ok(finish._pot(600, 1024) == 512 and finish._pot(2000, 1024) == 1024 and finish._pot(512, 1024) == 512,
   '600 to 512; 2000 capped at the budget; 512 stays')


def file_with(images, normal_of=None):
    """A GLB with one image a material (PNG, w x h) and a quad on the first; normal_of names the normal image."""
    from PIL import Image
    binc = bytearray()
    js = {'asset': {'version': '2.0'}, 'bufferViews': [], 'accessors': [], 'images': [], 'textures': [],
          'materials': [], 'buffers': [{'byteLength': 0}]}
    for k, (w, h, colour) in enumerate(images):
        buf = io.BytesIO()
        Image.new('RGB', (w, h), colour).save(buf, 'PNG')
        v = finish._add_view(js, binc, buf.getvalue())
        js['images'].append({'name': 'im%d' % k, 'bufferView': v, 'mimeType': 'image/png'})
        js['textures'].append({'source': k})
    mat = {'name': 'm', 'pbrMetallicRoughness': {'baseColorTexture': {'index': 0}}}
    if normal_of is not None:
        mat['normalTexture'] = {'index': normal_of}
    js['materials'].append(mat)
    acc = []
    for data, typ, ct in ((QUAD, 'VEC3', 5126), (UP, 'VEC3', 5126), ([0, 1, 1, 1, 1, 0, 0, 0], 'VEC2', 5126),
                          (IDX, 'SCALAR', 5123)):
        code = 'f' if ct == 5126 else 'H'
        v = finish._add_view(js, binc, struct.pack('<%d%s' % (len(data), code), *data))
        js['accessors'].append({'bufferView': v, 'componentType': ct, 'type': typ,
                                'count': len(data) // {'VEC3': 3, 'VEC2': 2, 'SCALAR': 1}[typ]})
        acc.append(len(js['accessors']) - 1)
    js['meshes'] = [{'primitives': [{'attributes': {'POSITION': acc[0], 'NORMAL': acc[1], 'TEXCOORD_0': acc[2]},
                                     'indices': acc[3], 'material': 0}]}]
    js['buffers'][0]['byteLength'] = len(binc)
    return js, bytes(binc)


js, binc = file_with([(800, 1000, (200, 100, 50)), (1024, 768, (128, 128, 255))], normal_of=1)
notes = []
binc = finish.pot_images(js, binc, 1024, notes)
sizes = [glb.image_info(glb.image_bytes(js, binc, i))[1:] for i in range(2)]
ok(sizes == [(1024, 1024), (1024, 1024)], 'both images resampled to 1024 x 1024 (got %s)' % sizes)
ok(notes and 'powers of two' in notes[0], 'the note says what was resampled')
from PIL import Image  # noqa: E402
px = Image.open(io.BytesIO(bytes(glb.image_bytes(js, binc, 1)))).getpixel((10, 10))
ok(abs(px[0] - 128) <= 1 and abs(px[1] - 128) <= 1 and px[2] >= 254, 'a flat normal map stays flat (%s)' % (px,))

notes = []
again = finish.pot_images(js, binc, 1024, notes)
ok(again == binc and not notes, 'an image already a power of two is left byte for byte')

js, binc = file_with([(64, 64, (0, 0, 0)), (64, 64, (128, 128, 255))], normal_of=1)
notes = []
binc = finish.add_tangents(js, binc, notes)
at = js['meshes'][0]['primitives'][0]['attributes']
ok('TANGENT' in at and js['accessors'][at['TANGENT']]['count'] == 4, 'a normal-mapped primitive gains TANGENT')
tv = glb.read_accessor(js, binc, at['TANGENT'])
ok(close(tv[0:4], [1, 0, 0, 1]), 'its first tangent is (1, 0, 0, 1)')
notes2 = []
binc2 = finish.add_tangents(js, binc, notes2)
ok(binc2 == binc and not notes2, 'a primitive that has TANGENT is left alone')

js, binc = file_with([(64, 64, (0, 0, 0))])
notes = []
finish.add_tangents(js, binc, notes)
ok('TANGENT' not in js['meshes'][0]['primitives'][0]['attributes'], 'no normal map: no tangents written')

print('test_finish: %d checks, %d failed' % (RUN[0], len(FAILS)))
sys.exit(1 if FAILS else 0)
