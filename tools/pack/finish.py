#!/usr/bin/env python3
"""tools/pack/finish.py: the last edits a pack file takes before it is written, for engines other than the game.

  pot_images(js, binc, budget, notes) -> binc     every image a power of two on each side, at most `budget` px
  add_tangents(js, binc, notes) -> binc           TANGENT on every primitive whose material has a normal map

The game reads the atlases as they are (800 x 1000, 1024 x 768) and Godot makes its own tangents. Unity and Unreal
want sides a power of two to mipmap and compress, and a normal map drawn against the tangents it was baked with: the
pack's lint warns on both (tools/glb_lint.py). Needs numpy and Pillow.

A side goes to the nearest power of two by its logarithm (800 and 1000 to 1024, 768 to 1024, 600 to 512), then no
more than the budget. A normal map is resampled and its vectors made unit length again. UVs are fractions of the
image, so no vertex moves.

Tangents follow the glTF rule: xyz along +U, w the sign that makes cross(normal, tangent) * w point up the image
(towards V = 0), as a normal map's green channel does. Each vertex sums its triangles' tangents (by UV area), then
is made square to its normal.
"""
import io
import math
import struct

import glb


def _add_view(js, binc, data):
    while len(binc) % 4:
        binc.append(0)
    js['bufferViews'].append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(data)})
    binc.extend(data)
    return len(js['bufferViews']) - 1


def _pot(n, cap):
    p = 1 << max(0, int(round(math.log2(n))))
    return min(p, cap)


def pot_images(js, binc, budget, notes):
    from PIL import Image
    import numpy as np
    normal_imgs = set()
    for mat in js.get('materials', []):
        info = mat.get('normalTexture')
        if info is not None:
            src = js['textures'][info['index']].get('source')
            if src is not None:
                normal_imgs.add(src)
    binc = bytearray(binc)
    done = []
    for i, im_rec in enumerate(js.get('images', [])):
        if 'bufferView' not in im_rec:
            continue
        data = glb.image_bytes(js, binc, i)
        kind, w, h = glb.image_info(data)
        tw, th = _pot(w, budget), _pot(h, budget)
        if (tw, th) == (w, h):
            continue
        im = Image.open(io.BytesIO(bytes(data)))
        mode = im.mode
        if mode not in ('RGB', 'RGBA', 'L', 'LA'):
            im = im.convert('RGBA' if 'A' in mode or 'transparency' in im.info else 'RGB')
        im = im.resize((tw, th), Image.LANCZOS)
        if i in normal_imgs:
            a = np.asarray(im.convert('RGB'), dtype=np.float32) / 127.5 - 1.0
            a /= np.maximum(np.linalg.norm(a, axis=2, keepdims=True), 1e-6)
            im = Image.fromarray(np.clip(np.round((a + 1.0) * 127.5), 0, 255).astype(np.uint8), 'RGB')
        buf = io.BytesIO()
        if kind == 'png':
            im.save(buf, 'PNG', optimize=True)
        else:
            im.convert('RGB').save(buf, 'JPEG', quality=92)
        im_rec['bufferView'] = _add_view(js, binc, buf.getvalue())
        done.append('%dx%d to %dx%d' % (w, h, tw, th))
    if done:
        js['buffers'] = [{'byteLength': len(binc)}]
        sizes = {}
        for d in done:
            sizes[d] = sizes.get(d, 0) + 1
        notes.append('images resampled to powers of two: %s' % ', '.join(
            '%s%s' % (k, ' (%d)' % v if v > 1 else '') for k, v in sorted(sizes.items())))
    return bytes(binc)


def tangents(pos, nrm, uv, idx):
    """Per-vertex tangents (x, y, z, w) as a numpy array, by the glTF rule in the module's docstring."""
    import numpy as np
    P = np.asarray(pos, dtype=np.float64).reshape(-1, 3)
    N = np.asarray(nrm, dtype=np.float64).reshape(-1, 3)
    T = np.asarray(uv, dtype=np.float64).reshape(-1, 2).copy()
    T[:, 1] = 1.0 - T[:, 1]
    I = np.asarray(idx, dtype=np.int64).reshape(-1, 3)
    p0, p1, p2 = P[I[:, 0]], P[I[:, 1]], P[I[:, 2]]
    t0, t1, t2 = T[I[:, 0]], T[I[:, 1]], T[I[:, 2]]
    e1, e2 = p1 - p0, p2 - p0
    d1, d2 = t1 - t0, t2 - t0
    det = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]
    # (e1 d2v - e2 d1v) / det is the triangle's direction of +U; multiplied by |det| (its UV area) it is weighted
    # so a sliver does not outvote its neighbours: that leaves the sign of det
    s = np.where(np.abs(det) > 1e-12, np.sign(det), 0.0)[:, None]
    sdir = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) * s
    tdir = (e2 * d1[:, 0:1] - e1 * d2[:, 0:1]) * s
    tan = np.zeros_like(P)
    bit = np.zeros_like(P)
    for k in range(3):
        np.add.at(tan, I[:, k], sdir)
        np.add.at(bit, I[:, k], tdir)
    tan = tan - N * np.sum(N * tan, axis=1, keepdims=True)
    ln = np.linalg.norm(tan, axis=1)
    bad = ln < 1e-9
    if bad.any():
        # no UV to go by: any direction square to the normal
        ref = np.where(np.abs(N[:, 0:1]) < 0.9, [[1.0, 0.0, 0.0]], [[0.0, 1.0, 0.0]])
        alt = ref - N * np.sum(N * ref, axis=1, keepdims=True)
        tan[bad] = alt[bad]
        ln = np.linalg.norm(tan, axis=1)
    tan /= np.maximum(ln, 1e-12)[:, None]
    w = np.where(np.sum(np.cross(N, tan) * bit, axis=1) < 0.0, -1.0, 1.0)
    return np.concatenate([tan, w[:, None]], axis=1).astype(np.float32)


def add_tangents(js, binc, notes):
    binc = bytearray(binc)
    mapped = {}
    for mi, mat in enumerate(js.get('materials', [])):
        if mat.get('normalTexture') is not None:
            mapped[mi] = mat['normalTexture'].get('texCoord', 0)
    made = {}
    count = 0
    for mesh in js.get('meshes', []):
        for p in mesh['primitives']:
            at = p['attributes']
            if p.get('material') not in mapped or 'TANGENT' in at or p.get('mode', 4) != 4:
                continue
            uvk = 'TEXCOORD_%d' % mapped[p['material']]
            if 'NORMAL' not in at or uvk not in at:
                continue
            key = (at['POSITION'], at['NORMAL'], at[uvk], p.get('indices'))
            if key not in made:
                pos = glb.read_accessor(js, binc, at['POSITION'])
                nrm = glb.read_accessor(js, binc, at['NORMAL'])
                uva = js['accessors'][at[uvk]]
                uv = glb.read_accessor(js, binc, at[uvk])
                if uva['componentType'] != 5126:
                    scale = {5121: 255.0, 5123: 65535.0}.get(uva['componentType'])
                    if scale is None or not uva.get('normalized'):
                        continue
                    uv = [x / scale for x in uv]
                n = len(pos) // 3
                idx = glb.read_accessor(js, binc, p['indices']) if p.get('indices') is not None else range(n)
                t = tangents(pos, nrm, uv, idx)
                js['accessors'].append({'bufferView': _add_view(js, binc, t.tobytes()), 'componentType': 5126,
                                        'count': n, 'type': 'VEC4'})
                made[key] = len(js['accessors']) - 1
                count += 1
            at['TANGENT'] = made[key]
    if made:
        js['buffers'] = [{'byteLength': len(binc)}]
        notes.append('tangents written for %d primitives with a normal map' % count)
    return bytes(binc)
