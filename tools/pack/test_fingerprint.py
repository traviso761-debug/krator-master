#!/usr/bin/env python3
"""tools/pack/test_fingerprint.py: a disguised copy is found, a stranger is not.

  python tools/pack/test_fingerprint.py

Builds a 320-triangle lathe-turned jar in memory with a patterned image, takes its fingerprint as a registry of one,
then checks what the matcher says about: the same file; the file renamed; the mesh rescaled, turned by right angles,
mirrored, its vertices reordered and its image dropped (a re-export); the image alone, resized and recompressed; a jar
of another profile; a plain box; the jar squashed on one axis (which the shape marks are documented not to survive).
The picture checks need Pillow and are skipped, and said to be, without it. No file of the repo is read.
"""
import io
import math
import os
import random
import struct
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import fingerprint  # noqa: E402
import glb  # noqa: E402

FAILS = []
COUNT = [0]


def ok(cond, what):
    COUNT[0] += 1
    if not cond:
        FAILS.append(what)
        print('FAIL %s' % what)


def lathe(profile, segs=20):
    """(positions, indices) of a profile [(radius, height)] turned round Y."""
    pos = []
    for r, y in profile:
        for s in range(segs):
            a = 2 * math.pi * s / segs
            pos += [r * math.cos(a), y, r * math.sin(a)]
    idx = []
    for ring in range(len(profile) - 1):
        for s in range(segs):
            a = ring * segs + s
            b = ring * segs + (s + 1) % segs
            c = a + segs
            d = b + segs
            idx += [a, c, b, b, c, d]
    return pos, idx


def picture(seed, size=64, fmt='PNG', quality=90):
    """A patterned image as bytes (stripes and blotches from a seed). None without Pillow."""
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        return None
    rnd = random.Random(seed)
    im = Image.new('RGB', (size, size), (rnd.randrange(60, 200),) * 3)
    dr = ImageDraw.Draw(im)
    for _ in range(14):
        x, y = rnd.randrange(size), rnd.randrange(size)
        w, h = rnd.randrange(6, size // 2), rnd.randrange(6, size // 2)
        dr.rectangle([x, y, x + w, y + h], fill=tuple(rnd.randrange(256) for _ in range(3)))
    buf = io.BytesIO()
    im.save(buf, fmt, quality=quality)
    return buf.getvalue()


def make(path, pos, idx, image=None, name='jar'):
    blobs = [struct.pack('<%df' % len(pos), *pos), struct.pack('<%dI' % len(idx), *idx)]
    if image:
        blobs.append(image)
    binc = bytearray()
    views = []
    for b in blobs:
        binc += b'\x00' * (-len(binc) % 4)
        views.append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(b)})
        binc += b
    n = len(pos) // 3
    js = {'asset': {'version': '2.0'}, 'scene': 0, 'scenes': [{'nodes': [0]}],
          'nodes': [{'name': name, 'mesh': 0}],
          'meshes': [{'name': name, 'primitives': [{'attributes': {'POSITION': 0}, 'indices': 1, 'material': 0}]}],
          'materials': [{'name': name + '_mat'}],
          'accessors': [{'bufferView': 0, 'componentType': 5126, 'count': n, 'type': 'VEC3',
                         'min': [min(pos[k::3]) for k in range(3)], 'max': [max(pos[k::3]) for k in range(3)]},
                        {'bufferView': 1, 'componentType': 5125, 'count': len(idx), 'type': 'SCALAR'}],
          'bufferViews': views}
    if image:
        kind = glb.image_info(image)[0]
        js['images'] = [{'name': name + '_albedo', 'mimeType': 'image/' + kind, 'bufferView': 2}]
        js['textures'] = [{'source': 0}]
        js['materials'][0]['pbrMetallicRoughness'] = {'baseColorTexture': {'index': 0}}
    glb.save(path, js, bytes(binc))
    return path


def disguise(pos, idx, seed=7):
    """The same surface as a re-export would leave it: 2.5 times the size, Y and Z swapped, X mirrored, every vertex
    split per triangle and the triangles shuffled."""
    rnd = random.Random(seed)
    tris = [idx[t:t + 3] for t in range(0, len(idx), 3)]
    rnd.shuffle(tris)
    out_pos = []
    out_idx = []
    for t in tris:
        for i in t:
            x, y, z = pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]
            out_pos += [-2.5 * x, 2.5 * z, 2.5 * y]
            out_idx.append(len(out_idx))
    return out_pos, out_idx


def kinds(found):
    return set(k for k, _, _ in found)


def main():
    tmp = tempfile.mkdtemp(prefix='fingerprint_test_')
    jar = [(0.10, 0.0), (0.22, 0.05), (0.30, 0.20), (0.31, 0.40), (0.24, 0.55), (0.12, 0.62), (0.10, 0.70),
           (0.14, 0.74), (0.13, 0.76)]
    other = [(0.20, 0.0), (0.21, 0.10), (0.12, 0.30), (0.11, 0.50), (0.25, 0.60), (0.33, 0.66), (0.33, 0.70),
             (0.30, 0.72), (0.05, 0.76)]
    pos, idx = lathe(jar)
    img = picture(1)
    ours = make(os.path.join(tmp, 'ours.glb'), pos, idx, img)
    rec = fingerprint.file_print(ours)
    ok(len(rec['meshes']) == 1 and rec['meshes'][0]['tris'] == 320, 'the jar is one mesh of 320 triangles: %s' % rec['meshes'])
    ok(rec['meshes'][0]['positions'] == 180, 'its 180 vertices are 180 distinct positions')
    ok(abs(sum(rec['meshes'][0]['edges']) - 1) < 0.01, 'the edge histogram sums to 1')
    regs = [{'pack': 'test', 'version': '0', 'files': {'jar': rec}}]

    _, found = fingerprint.match_file(ours, regs)
    ok('file' in kinds(found), 'the same file is found as the file: %s' % found)

    renamed = make(os.path.join(tmp, 'renamed.glb'), pos, idx, img, name='amphora_07')
    _, found = fingerprint.match_file(renamed, regs)
    ok('file' not in kinds(found) and 'vertices' in kinds(found), 'a renamed copy is found by its vertex data: %s' % found)

    dpos, didx = disguise(pos, idx)
    hidden = make(os.path.join(tmp, 'hidden.glb'), dpos, didx, None, name='Mesh_001')
    drec, found = fingerprint.match_file(hidden, regs)
    ok(drec['meshes'][0]['verts'] == 960 and drec['meshes'][0]['positions'] == 180,
       'the disguised copy has 960 vertices at the same 180 positions: %s' % drec['meshes'][0])
    ok('vertices' not in kinds(found) and 'shape' in kinds(found),
       'rescaled, turned, mirrored, split and shuffled, it is found by its shape: %s' % found)

    opos, oidx = lathe(other)
    stranger = make(os.path.join(tmp, 'stranger.glb'), opos, oidx, picture(2))
    _, found = fingerprint.match_file(stranger, regs)
    ok(not found, 'a jar of another profile, the same triangle count, is not found: %s' % found)

    squashed = [v * (0.5 if i % 3 == 0 else 1.0) for i, v in enumerate(pos)]
    _, found = fingerprint.match_file(make(os.path.join(tmp, 'squashed.glb'), squashed, idx), regs)
    ok('shape' not in kinds(found), 'squashed on one axis it is not claimed (the documented limit): %s' % found)

    box_pos = [-1, 0, -1, 1, 0, -1, 1, 0, 1, -1, 0, 1, -1, 2, -1, 1, 2, -1, 1, 2, 1, -1, 2, 1]
    box_idx = [0, 1, 2, 0, 2, 3, 4, 6, 5, 4, 7, 6, 0, 4, 5, 0, 5, 1, 1, 5, 6, 1, 6, 2, 2, 6, 7, 2, 7, 3, 3, 7, 4, 3, 4, 0]
    box = make(os.path.join(tmp, 'box.glb'), box_pos, box_idx)
    box_regs = [{'pack': 'test', 'version': '0', 'files': {'box': fingerprint.file_print(box)}}]
    big = [v * 3 for v in box_pos]
    _, found = fingerprint.match_file(make(os.path.join(tmp, 'box2.glb'), big, box_idx), box_regs)
    ok('shape' not in kinds(found), 'a 12-triangle box is never claimed by shape: %s' % found)

    if img is None:
        print('test_fingerprint: Pillow is missing; the picture checks were skipped')
    else:
        from PIL import Image
        im = Image.open(io.BytesIO(img)).resize((40, 40))
        buf = io.BytesIO()
        im.save(buf, 'JPEG', quality=70)
        copy = make(os.path.join(tmp, 'picture.glb'), opos, oidx, buf.getvalue())
        _, found = fingerprint.match_file(copy, regs)
        ok(kinds(found) == {'picture'}, 'our image resized and recompressed on a stranger\'s mesh is found as a picture: %s' % found)
        h1, flat1 = fingerprint.dhash(img)
        h2, _ = fingerprint.dhash(picture(2))
        ok(not flat1 and fingerprint.hamming(h1, h2) > fingerprint.HASH_NEAR,
           'two different pictures are more than %d bits apart (%d)' % (fingerprint.HASH_NEAR, fingerprint.hamming(h1, h2)))
        flat = io.BytesIO()
        Image.new('RGB', (16, 16), (120, 90, 60)).save(flat, 'PNG')
        ok(fingerprint.dhash(flat.getvalue())[1], 'a flat image is marked flat and matches nothing')

    print('test_fingerprint: %d checks, %d failed' % (COUNT[0], len(FAILS)))
    return 1 if FAILS else 0


if __name__ == '__main__':
    sys.exit(main())
