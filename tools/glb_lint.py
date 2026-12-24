#!/usr/bin/env python3
"""tools/glb_lint.py: read exported GLBs back and say what a buyer's importer would trip on (ASSET-PACK-NOTES.md, idea 1).

  python tools/glb_lint.py <file.glb or folder> [...] [--pack packs/cargo/pieces.json] [--report out.json]
  python tools/glb_lint.py <pack folder with manifest.json>     # also checks the manifest against the files

Every check reads the written file, never the exporter's own record of it. An error fails the run (exit 1); a warning
is printed and counted. The checks are the faults found in eight bought packs, and the ones a rename-and-prune exporter
could make:

  container   header, chunk lengths, one buffer, every buffer view and accessor inside it
  scene       one scene, one root, the root at the origin with no turn or scale, named as the file
  reach       nothing in the file the scene does not reach (no spare scene, node, mesh, material or image)
  names       no empty or default name (Cube, Material, Plane.003), only A-Z a-z 0-9 _, no word of
              tools/pack/krator_words.txt, no name used twice in its kind
  mesh        triangles with POSITION, NORMAL, TEXCOORD_0 and indices; TANGENT where a normal map is bound; every
              index inside its vertices; no NaN; the accessor's min and max true; degenerate triangles counted;
              no COLOR_0 that is white everywhere (a dead attribute)
  material    a base colour texture or factor; each bound slot a real image of the kind its header says; the normal
              slot not bound to the image another slot uses; emissive strength only with an emissive colour
  image       PNG or JPEG, sides a power of two, no side over the budget
  pivot       (--pack, pivot base-centre) the lowest point at y = 0 and the footprint centred, for whole props;
              (pivot ground) on the ground at y = 0, astride x = 0, the origin inside its length
  sockets     names from the exporter's socket table (or the pack's own `sockets`), each inside the prop's bounds
              grown by 10 cm
  rig         (--pack, animated) each skin's joints reached and matched by bind matrices; skinned meshes weighted,
              weights summing to 1, to joints of the skin; clips named in lower_snake, with a length, driving
              reached nodes, keys and values agreeing
  budget      (--pack) triangles and materials within the pack's budget
  manifest    every file listed once and every listing a file; sizes and triangles as measured here; cargo parts resolve
"""
import argparse
import array
import json
import math
import os
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'pack'))
import glb  # noqa: E402
import words  # noqa: E402

COMPONENT = glb.COMPONENT
WIDTH = glb.WIDTH
DEFAULT_NAME = re.compile(r'^(Cube|Material|Plane|Mesh|Object|Sphere|Cylinder|Scene|Empty|Node|Untitled)(\.\d+)?$', re.I)
SOCKET_NAMES = ('Socket_Emblem', 'Socket_Seal', 'Socket_Flourish', 'Socket_Tag', 'Socket_Trim')
VARIANT = re.compile(r'_(base|bin|heap|piece_[a-z])$')


read_accessor = glb.read_accessor


class File:
    def __init__(self, path):
        self.path = path
        self.stem = os.path.basename(path)[:-4]
        self.errors = []
        self.warnings = []
        self.stats = {}

    def err(self, check, msg):
        self.errors.append('%s: %s' % (check, msg))

    def warn(self, check, msg):
        self.warnings.append('%s: %s' % (check, msg))


def lint_container(f, data):
    if len(data) < 20 or data[:4] != b'glTF':
        f.err('container', 'not a binary glTF')
        return None, None
    version, length = struct.unpack_from('<II', data, 4)
    if version != 2:
        f.err('container', 'version %d' % version)
    if length != len(data):
        f.err('container', 'header says %d bytes, the file has %d' % (length, len(data)))
    off = 12
    js = None
    binc = b''
    kinds = []
    while off + 8 <= len(data):
        clen, ctype = struct.unpack_from('<II', data, off)
        off += 8
        if clen % 4:
            f.err('container', 'a chunk of %d bytes is not 4-byte aligned' % clen)
        if ctype == glb.JSON_CHUNK:
            try:
                js = json.loads(bytes(data[off:off + clen]).decode('utf-8'))   # data may be a memoryview (glb.view)
            except ValueError as e:
                f.err('container', 'the JSON chunk does not parse: %s' % e)
                return None, None
        elif ctype == glb.BIN_CHUNK:
            binc = data[off:off + clen]
        kinds.append(ctype)
        off += clen
    if not kinds or kinds[0] != glb.JSON_CHUNK:
        f.err('container', 'the first chunk is not JSON')
        return None, None
    if js.get('asset', {}).get('version') != '2.0':
        f.err('container', 'asset.version is %r' % js.get('asset', {}).get('version'))
    bufs = js.get('buffers', [])
    if len(bufs) > 1:
        f.err('container', '%d buffers' % len(bufs))
    if bufs and 'uri' in bufs[0]:
        f.err('container', 'the buffer is outside the file (%s)' % bufs[0]['uri'])
    if bufs and bufs[0].get('byteLength', 0) > len(binc):
        f.err('container', 'the buffer claims %d bytes, the chunk has %d' % (bufs[0]['byteLength'], len(binc)))
    for i, bv in enumerate(js.get('bufferViews', [])):
        if bv.get('byteOffset', 0) + bv['byteLength'] > len(binc):
            f.err('container', 'buffer view %d runs past the buffer' % i)
    for i, a in enumerate(js.get('accessors', [])):
        if 'bufferView' not in a:
            continue
        bv = js['bufferViews'][a['bufferView']]
        size = COMPONENT[a['componentType']][1] * WIDTH[a['type']]
        stride = bv.get('byteStride') or size
        need = a.get('byteOffset', 0) + (a['count'] - 1) * stride + size if a['count'] else 0
        if need > bv['byteLength']:
            f.err('container', 'accessor %d runs past its buffer view' % i)
    for ext in js.get('extensionsRequired', []):
        f.warn('container', 'requires the extension %s' % ext)
    return js, binc


def lint_scene(f, js, opts):
    scenes = js.get('scenes', [])
    if len(scenes) != 1:
        f.err('scene', '%d scenes' % len(scenes))
        return
    roots = scenes[0].get('nodes', [])
    if len(roots) != 1:
        f.err('scene', '%d root nodes' % len(roots))
        return
    root = js['nodes'][roots[0]]
    if root.get('name') != f.stem:
        f.err('scene', 'the root is named "%s", the file "%s"' % (root.get('name'), f.stem))
    if scenes[0].get('name') == root.get('name'):
        f.err('scene', 'the scene and its root share the name "%s": Godot\'s reader names its scene root "%s2"' % (
            root.get('name'), root.get('name')))
    elif not scenes[0].get('name') or scenes[0]['name'].startswith('Scene'):
        f.err('scene', 'the scene has no name of its own: Godot\'s reader names its scene root "%s2", after the file' % f.stem)
    if words.bad(scenes[0].get('name', '')):
        f.err('names', 'the scene "%s" carries %s' % (scenes[0]['name'], ', '.join(sorted(set(words.bad(scenes[0]['name']))))))
    if not glb.is_identity(glb.node_matrix(root), 1e-6):
        f.err('scene', 'the root carries a transform')
    for kind in ('animations', 'skins', 'cameras'):
        if js.get(kind) and not opts.get('animated'):
            f.err('scene', '%d %s in a static prop' % (len(js[kind]), kind))


def lint_reach(f, js, binc):
    pruned, _ = glb.prune(js, binc)
    for kind in ('nodes', 'meshes', 'materials', 'textures', 'images', 'samplers', 'accessors', 'bufferViews'):
        have = len(js.get(kind, []))
        want = len(pruned.get(kind, []))
        if have != want:
            f.err('reach', '%d %s, of which the scene reaches %d' % (have, kind, want))


def lint_names(f, js):
    for kind in ('nodes', 'meshes', 'materials', 'images'):
        seen = {}
        for i, item in enumerate(js.get(kind, [])):
            name = item.get('name', '')
            if not name:
                f.err('names', '%s %d has no name' % (kind[:-1], i))
                continue
            if DEFAULT_NAME.match(name):
                f.err('names', '%s "%s" is a default name' % (kind[:-1], name))
            if not re.fullmatch(r'[A-Za-z][A-Za-z0-9_]*', name):
                f.err('names', '%s "%s" has a character outside A-Z a-z 0-9 _' % (kind[:-1], name))
            bad = words.bad(name)
            if bad:
                f.err('names', '%s "%s" carries %s' % (kind[:-1], name, ', '.join(sorted(set(bad)))))
            if name in seen:
                f.err('names', 'two %s named "%s"' % (kind, name))
            seen[name] = i
    for field in ('generator', 'copyright'):
        bad = words.bad(js.get('asset', {}).get(field, ''))
        if bad:
            f.err('names', 'asset.%s carries %s' % (field, ', '.join(sorted(set(bad)))))
    if words.bad(f.stem):
        f.err('names', 'the file name carries %s' % ', '.join(sorted(set(words.bad(f.stem)))))


def lint_meshes(f, js, binc):
    tris = 0
    degenerate = 0
    normal_mapped = set(i for i, m in enumerate(js.get('materials', [])) if 'normalTexture' in m)
    for mi, mesh in enumerate(js.get('meshes', [])):
        for pi, p in enumerate(mesh['primitives']):
            where = '%s primitive %d' % (mesh.get('name', mi), pi)
            if p.get('mode', 4) != 4:
                f.err('mesh', '%s is not triangles (mode %d)' % (where, p['mode']))
                continue
            at = p['attributes']
            for need in ('POSITION', 'NORMAL', 'TEXCOORD_0'):
                if need not in at:
                    f.err('mesh', '%s has no %s' % (where, need))
            if 'POSITION' not in at:
                continue
            if 'material' not in p:
                f.err('mesh', '%s has no material' % where)
            elif p['material'] in normal_mapped and 'TANGENT' not in at:
                f.warn('mesh', '%s has a normal map and no TANGENT' % where)
            pa = js['accessors'][at['POSITION']]
            pos = read_accessor(js, binc, at['POSITION'])
            n = pa['count']
            if pos is None or len(pos) != n * 3:
                f.err('mesh', '%s: POSITION could not be read' % where)
                continue
            if any(v != v or v in (float('inf'), float('-inf')) for v in pos):
                f.err('mesh', '%s has a NaN or an infinite position' % where)
                continue
            for k in range(3):
                col = pos[k::3]
                lo, hi = min(col), max(col)
                if 'min' not in pa or abs(pa['min'][k] - lo) > 1e-4 or abs(pa['max'][k] - hi) > 1e-4:
                    f.err('mesh', '%s: the accessor\'s bounds are not the vertices\' (axis %d)' % (where, k))
                    break
            for key in at:
                if js['accessors'][at[key]]['count'] != n:
                    f.err('mesh', '%s: %s has a different count from POSITION' % (where, key))
            if 'indices' not in p:
                f.warn('mesh', '%s is not indexed' % where)
                tris += n // 3
                continue
            idx = read_accessor(js, binc, p['indices'])
            if idx is None or len(idx) % 3:
                f.err('mesh', '%s: the index count is not a multiple of 3' % where)
                continue
            if idx and max(idx) >= n:
                f.err('mesh', '%s: an index (%d) is past its %d vertices' % (where, max(idx), n))
                continue
            tris += len(idx) // 3
            for t in range(0, len(idx), 3):
                a, b, c = idx[t], idx[t + 1], idx[t + 2]
                if a == b or b == c or a == c:
                    degenerate += 1
            if 'COLOR_0' in at:
                col = read_accessor(js, binc, at['COLOR_0'])
                top = {5126: 1.0, 5121: 255, 5123: 65535}.get(js['accessors'][at['COLOR_0']]['componentType'])
                if col is not None and top is not None and all(v == top for v in col):
                    f.warn('mesh', '%s carries a COLOR_0 that is white everywhere' % where)
    if degenerate:
        f.warn('mesh', '%d degenerate triangles' % degenerate)
    f.stats['tris'] = tris
    f.stats['degenerate'] = degenerate


def lint_materials(f, js, binc, opts):
    images = js.get('images', [])
    info = []
    for i, im in enumerate(images):
        if 'bufferView' not in im:
            f.err('image', '%s is outside the file' % im.get('name', i))
            info.append((None, 0, 0))
            continue
        d = glb.image_bytes(js, binc, i)
        kind, w, h = glb.image_info(d)
        info.append((kind, w, h))
        if kind is None:
            f.err('image', '%s is neither PNG nor JPEG' % im.get('name', i))
            continue
        if im.get('mimeType') != 'image/' + kind:
            f.err('image', '%s says %s and is %s' % (im.get('name', i), im.get('mimeType'), kind))
        if not w or not h:
            f.err('image', '%s: no size could be read' % im.get('name', i))
            continue
        if (w & (w - 1)) or (h & (h - 1)):
            f.warn('image', '%s is %dx%d, not powers of two' % (im.get('name', i), w, h))
        cap = opts.get('texture_px')
        if cap and max(w, h) > cap:
            f.err('image', '%s is %dx%d, over the %d px budget' % (im.get('name', i), w, h, cap))
    for mi, m in enumerate(js.get('materials', [])):
        name = m.get('name', mi)
        pbr = m.get('pbrMetallicRoughness', {})
        if 'baseColorTexture' not in pbr and 'baseColorFactor' not in pbr:
            f.warn('material', '%s has neither a base colour texture nor a factor' % name)
        slots = {}
        for slot, ti in glb.material_textures(m):
            if ti['index'] >= len(js.get('textures', [])):
                f.err('material', '%s: %s names a texture that is not there' % (name, slot))
                continue
            src = js['textures'][ti['index']].get('source')
            if src is None or src >= len(images):
                f.err('material', '%s: %s has no image' % (name, slot))
                continue
            slots[slot] = src
            if ti.get('texCoord', 0) != 0:
                f.warn('material', '%s: %s reads TEXCOORD_%d' % (name, slot, ti['texCoord']))
        if 'baseColorTexture' in slots:
            # a textured surface carries the set: the packs' Godot check fails one with a colour image alone
            for need in ('normalTexture', 'metallicRoughnessTexture'):
                if need not in slots:
                    f.err('material', '%s has a base colour image and no %s' % (
                        name, 'normal map' if need == 'normalTexture' else 'roughness (ORM) image'))
        if 'normalTexture' in slots:
            for other, src in slots.items():
                if other != 'normalTexture' and src == slots['normalTexture']:
                    f.err('material', '%s: the normal slot and %s share one image' % (name, other))
        if 'occlusionTexture' in slots and 'metallicRoughnessTexture' in slots \
                and slots['occlusionTexture'] != slots['metallicRoughnessTexture']:
            f.warn('material', '%s: occlusion and roughness are two images, not one ORM' % name)
        ext = m.get('extensions', {})
        if 'KHR_materials_emissive_strength' in ext and not any(m.get('emissiveFactor', [0, 0, 0])):
            f.err('material', '%s: an emissive strength on a black emissive colour' % name)
        if m.get('alphaMode') == 'BLEND':
            f.warn('material', '%s blends (sorting trouble in every engine)' % name)
    f.stats['materials'] = len(js.get('materials', []))
    f.stats['images'] = len(images)
    f.stats['texture_px'] = max([max(w, h) for _, w, h in info] or [0])


def lint_shape(f, js, opts):
    b = glb.world_bounds(js)
    if b is None:
        f.err('scene', 'the scene draws nothing')
        return
    lo, hi = b
    f.stats['size'] = [round(hi[k] - lo[k], 4) for k in range(3)]
    f.stats['bounds'] = [[round(v, 4) for v in lo], [round(v, 4) for v in hi]]
    if min(f.stats['size']) <= 0:
        f.warn('scene', 'a flat prop: size %s' % f.stats['size'])
    if opts.get('pivot') == 'base-centre' and not VARIANT.search(f.stem):
        if abs(lo[1]) > 0.005:
            f.err('pivot', 'the lowest point is at y = %.3f, not 0' % lo[1])
        cx, cz = (lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2
        if abs(cx) > 0.02 or abs(cz) > 0.02:
            f.err('pivot', 'the footprint\'s middle is at x = %.3f, z = %.3f' % (cx, cz))
    if opts.get('pivot') == 'ground':
        # a thing that stands and travels: on the ground at y = 0, astride x = 0, facing +z (the hitch and the head
        # ahead); its length is not centred, the origin is where the game put it (between the wheels, under the body)
        if abs(lo[1]) > 0.02:
            f.err('pivot', 'the lowest point is at y = %.3f, not on the ground' % lo[1])
        cx = (lo[0] + hi[0]) / 2
        if abs(cx) > 0.05:
            f.warn('pivot', 'the middle is at x = %.3f, not astride the origin' % cx)
        if not lo[2] < 0 < hi[2]:
            f.err('pivot', 'the origin is outside its length (z %.2f to %.2f)' % (lo[2], hi[2]))
    wm = glb.world_matrices(js)
    socks = 0
    for i, n in enumerate(js.get('nodes', [])):
        name = n.get('name', '')
        if not name.startswith('Socket_'):
            continue
        socks += 1
        if name not in (opts.get('sockets') or SOCKET_NAMES):
            f.err('sockets', '"%s" is not a socket name of the pack' % name)
        if 'mesh' in n or n.get('children'):
            f.err('sockets', '%s is not an empty leaf' % name)
        p = (wm[i][3], wm[i][7], wm[i][11])
        # a side load's socket is the floor of a load hung beside the animal: it may lie half a metre out sideways
        side = 0.5 if name in ('Socket_Load_Left', 'Socket_Load_Right') else 0.10
        if any(p[k] < lo[k] - (side if k == 0 else 0.10) or p[k] > hi[k] + (side if k == 0 else 0.10)
               for k in range(3)):
            f.warn('sockets', '%s is %s, outside the prop' % (name, [round(v, 3) for v in p]))
    f.stats['sockets'] = socks
    budget = dict(opts.get('budget') or {})
    # a category's own budget (`budget_by_category`, by the folder the file is in: Models/<category>/), over the pack's:
    # a tent with its furnished interior is a building, not a prop
    budget.update((opts.get('budget_by_category') or {}).get(os.path.basename(os.path.dirname(f.path)), {}))
    if budget.get('tris') and f.stats.get('tris', 0) > budget['tris']:
        f.warn('budget', '%d triangles, over %d' % (f.stats['tris'], budget['tris']))
    if budget.get('materials') and f.stats.get('materials', 0) > budget['materials']:
        f.warn('budget', '%d materials, over %d' % (f.stats['materials'], budget['materials']))


def lint_rig(f, js, binc):
    """Skins and clips, for a pack that ships them (`animated`)."""
    nodes = js.get('nodes', [])
    reached = set(glb.reached_nodes(js))
    bones = 0
    for si, skin in enumerate(js.get('skins', [])):
        joints = skin.get('joints', [])
        bones += len(joints)
        name = skin.get('name', 'skin %d' % si)
        if any(j not in reached for j in joints):
            f.err('rig', '%s has a joint the scene does not reach' % name)
        if len(set(joints)) != len(joints):
            f.err('rig', '%s lists a joint twice' % name)
        for j in joints:
            if nodes[j].get('name', '').startswith('Socket_'):
                # an engine makes every joint a bone: Godot 4.7.2 then gives no node for the socket
                f.err('sockets', '%s is a joint of %s: a socket is an empty node under its bone' % (nodes[j]['name'], name))
        ibm = skin.get('inverseBindMatrices')
        if ibm is None:
            f.err('rig', '%s has no inverse bind matrices' % name)
        elif js['accessors'][ibm]['count'] != len(joints):
            f.err('rig', '%s has %d joints and %d bind matrices' % (name, len(joints), js['accessors'][ibm]['count']))
    f.stats['bones'] = bones
    for i, n in enumerate(nodes):
        if 'mesh' not in n or i not in reached:
            continue
        prims = js['meshes'][n['mesh']]['primitives']
        skinned = ['JOINTS_0' in p['attributes'] and 'WEIGHTS_0' in p['attributes'] for p in prims]
        if 'skin' not in n:
            if any(skinned):
                f.err('rig', '%s has bone weights and no skin' % n.get('name'))
            continue
        if not all(skinned):
            f.err('rig', '%s is skinned and a primitive of it has no weights' % n.get('name'))
            continue
        if not glb.is_identity(glb.world_matrices(js)[i], 1e-5):
            f.warn('rig', '%s is skinned and its node carries a transform (engines ignore it)' % n.get('name'))
        nj = len(js['skins'][n['skin']].get('joints', []))
        for p in prims:
            jn = glb.read_accessor(js, binc, p['attributes']['JOINTS_0'])
            wt = glb.read_accessor(js, binc, p['attributes']['WEIGHTS_0'])
            if js['accessors'][p['attributes']['WEIGHTS_0']]['componentType'] != 5126:
                continue
            off = 0
            for v in range(0, len(wt), 4):
                s = wt[v] + wt[v + 1] + wt[v + 2] + wt[v + 3]
                if abs(s - 1.0) > 0.01:
                    off += 1
                for k in range(4):
                    if wt[v + k] > 0 and not 0 <= jn[v + k] < nj:
                        f.err('rig', '%s is weighted to joint %d of %d' % (n.get('name'), jn[v + k], nj))
                        off = -1
                        break
                if off < 0:
                    break
            if off > 0:
                f.err('rig', '%s has %d vertices whose weights do not sum to 1' % (n.get('name'), off))
    clips = []
    seen = set()
    for ai, an in enumerate(js.get('animations', [])):
        name = an.get('name', '')
        if not name:
            f.err('rig', 'clip %d has no name' % ai)
        elif not re.fullmatch(r'[a-z][a-z0-9_]*', name):
            f.err('rig', 'the clip "%s" is not lower_snake' % name)
        if name in seen:
            f.err('rig', 'two clips named "%s"' % name)
        seen.add(name)
        bad = words.bad(name)
        if bad:
            f.err('names', 'the clip "%s" carries %s' % (name, ', '.join(sorted(set(bad)))))
        end = 0.0
        for ch in an.get('channels', []):
            t = ch.get('target', {}).get('node')
            if t is None or t not in reached:
                f.err('rig', 'the clip "%s" drives a node the scene does not reach' % name)
                break
            sm = an['samplers'][ch['sampler']]
            ia, oa = js['accessors'][sm['input']], js['accessors'][sm['output']]
            per = 3 if sm.get('interpolation') == 'CUBICSPLINE' else 1
            if oa['count'] != ia['count'] * per:
                f.err('rig', 'the clip "%s" has %d keys and %d values on one channel' % (name, ia['count'], oa['count']))
                break
            end = max(end, (ia.get('max') or [0.0])[0])
        if not an.get('channels'):
            f.err('rig', 'the clip "%s" drives nothing' % name)
        if end <= 0:
            f.err('rig', 'the clip "%s" has no length' % name)
        clips.append(name)
    f.stats['clips'] = clips


def lint_file(path, opts):
    f = File(path)
    with open(path, 'rb') as fh:
        data = fh.read()
    f.stats['bytes'] = len(data)
    js, binc = lint_container(f, data)
    if js is None or f.errors:
        return f
    lint_scene(f, js, opts)
    if f.errors and len(js.get('scenes', [])) != 1:
        return f
    lint_reach(f, js, binc)
    lint_names(f, js)
    lint_meshes(f, js, binc)
    lint_materials(f, js, binc, opts)
    lint_shape(f, js, opts)
    if opts.get('animated'):
        lint_rig(f, js, binc)
    return f


def lint_manifest(folder, files, problems):
    """The pack's manifest against what was measured from the files."""
    path = os.path.join(folder, 'manifest.json')
    with open(path, encoding='utf-8') as fh:
        man = json.load(fh)
    by_rel = {os.path.relpath(f.path, folder).replace(os.sep, '/'): f for f in files}
    listed = {}
    ids = set()

    def one(rec, where):
        rel = rec['file']
        if rel in listed:
            problems.append('manifest: %s is listed twice' % rel)
        listed[rel] = rec
        if rec['id'] in ids:
            problems.append('manifest: the id %s is used twice' % rec['id'])
        ids.add(rec['id'])
        f = by_rel.get(rel)
        if f is None:
            problems.append('manifest: %s lists %s, which is not in the pack' % (where, rel))
            return
        if f.stem != rec['id']:
            problems.append('manifest: %s is listed under the id %s' % (rel, rec['id']))
        if rec.get('tris') != f.stats.get('tris'):
            problems.append('manifest: %s says %s triangles, the file has %s' % (rel, rec.get('tris'), f.stats.get('tris')))
        if f.stats.get('size') and any(abs(a - b) > 1e-3 for a, b in zip(rec.get('size', []), f.stats['size'])):
            problems.append('manifest: %s says size %s, the file measures %s' % (rel, rec.get('size'), f.stats['size']))
        if rec.get('bytes') != f.stats.get('bytes'):
            problems.append('manifest: %s says %s bytes, the file has %s' % (rel, rec.get('bytes'), f.stats.get('bytes')))

    for pc in man.get('pieces', []):
        one(pc, pc['id'])
        for v in pc.get('variants', []):
            one(v, pc['id'])
        f = by_rel.get(pc['file'])
        if f is not None and 'clips' in f.stats:
            if [c['name'] for c in pc.get('clips', [])] != f.stats['clips']:
                problems.append('manifest: %s lists the clips %s, the file has %s' % (
                    pc['id'], [c['name'] for c in pc.get('clips', [])], f.stats['clips']))
            if pc.get('bones', 0) != f.stats.get('bones', 0):
                problems.append('manifest: %s says %s bones, the file has %s' % (pc['id'], pc.get('bones'), f.stats.get('bones')))
        if pc.get('of') and pc['of'] not in [q['id'] for q in man['pieces']]:
            problems.append('manifest: %s is a dress of %s, which is not a piece of the pack' % (pc['id'], pc['of']))
        load = pc.get('load')
        if load:
            have = set(s['name'] for s in pc.get('sockets', []))
            if not load.get('holds_kg', 0) > 0:
                problems.append('manifest: %s has load beds and carries no mass' % pc['id'])
            for bed in load.get('beds', []):
                if bed['socket'] not in have:
                    problems.append('manifest: %s has a bed on %s, which is not a socket of the file' % (pc['id'], bed['socket']))
                if not (min(bed['size']) > 0 and bed['depth'] > 0):
                    problems.append('manifest: %s has a bed of no size on %s' % (pc['id'], bed['socket']))
    for rel in sorted(set(by_rel) - set(listed)):
        problems.append('manifest: %s is in the pack and not listed' % rel)
    for pc in man.get('pieces', []):
        c = pc.get('cargo')
        if not c:
            continue
        refs = [c[k] for k in ('base', 'bin', 'heap') if k in c] + list(c.get('pieces', []))
        for r in refs:
            if r not in ids:
                problems.append('manifest: %s\'s cargo names %s, which is not a file of the pack' % (pc['id'], r))
        if c.get('mode') == 'stack':
            for s in c.get('slots', []):
                if not 0 <= s['piece'] < len(c.get('pieces', [])):
                    problems.append('manifest: %s has a slot for piece %d of %d' % (pc['id'], s['piece'], len(c['pieces'])))
                    break
            if len(c.get('piece_kg', [])) != len(c.get('pieces', [])):
                problems.append('manifest: %s has %d pieces and %d masses' % (pc['id'], len(c['pieces']), len(c['piece_kg'])))
        if c.get('mode') in ('parcels', 'storage') and not (c.get('holds_kg', 0) > 0 and c.get('holds_m3', 0) > 0):
            problems.append('manifest: %s holds nothing (kg %s, m3 %s)' % (pc['id'], c.get('holds_kg'), c.get('holds_m3')))
    text = json.dumps(man)
    bad = sorted(set(words.bad(text)))
    if bad:
        problems.append('manifest: carries %s' % ', '.join(bad))
    for extra in ('README.md', 'PIECES.md'):
        p = os.path.join(folder, extra)
        if os.path.isfile(p):
            with open(p, encoding='utf-8') as fh:
                bad = sorted(set(words.bad(fh.read())))
            if bad:
                problems.append('%s: carries %s' % (extra, ', '.join(bad)))
    return man


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('paths', nargs='+')
    ap.add_argument('--pack', help='a binding list (packs/<pack>/pieces.json): its pivot rule and budgets')
    ap.add_argument('--report')
    ap.add_argument('--quiet', action='store_true', help='print errors and the summary only')
    a = ap.parse_args()

    opts = {}
    if a.pack:
        with open(a.pack, encoding='utf-8') as fh:
            pk = json.load(fh)['pack']
        opts = {'pivot': pk.get('pivot'), 'budget': pk.get('budget', {}),
                'budget_by_category': pk.get('budget_by_category', {}),
                'texture_px': pk.get('budget', {}).get('texture_px'),
                'animated': bool(pk.get('animated')), 'sockets': tuple(pk.get('sockets') or ())}
    paths = []
    folders = []
    for p in a.paths:
        if os.path.isdir(p):
            folders.append(p)
            for dp, _, fns in os.walk(p):
                paths += [os.path.join(dp, fn) for fn in fns if fn.lower().endswith('.glb')]
        else:
            paths.append(p)
    paths.sort()
    files = [lint_file(p, opts) for p in paths]
    problems = []
    for folder in folders:
        if os.path.isfile(os.path.join(folder, 'manifest.json')):
            lint_manifest(folder, [f for f in files if os.path.abspath(f.path).startswith(os.path.abspath(folder))],
                          problems)
    n_err = sum(len(f.errors) for f in files) + len(problems)
    n_warn = sum(len(f.warnings) for f in files)
    for f in files:
        for e in f.errors:
            print('ERROR %s: %s' % (f.stem, e))
        if not a.quiet:
            for w in f.warnings:
                print('warn  %s: %s' % (f.stem, w))
    for p in problems:
        print('ERROR %s' % p)
    by_check = {}
    for f in files:
        for w in f.warnings:
            k = w.split(':', 1)[0]
            by_check[k] = by_check.get(k, 0) + 1
    print('glb_lint: %d files, %d triangles, %d errors, %d warnings%s' % (
        len(files), sum(f.stats.get('tris', 0) for f in files), n_err, n_warn,
        (' (' + ', '.join('%s %d' % kv for kv in sorted(by_check.items())) + ')') if by_check else ''))
    if a.report:
        with open(a.report, 'w', encoding='utf-8', newline='\n') as fh:
            json.dump({'files': len(files), 'errors': n_err, 'warnings': n_warn, 'manifest': problems,
                       'by_file': {f.stem: {'errors': f.errors, 'warnings': f.warnings, 'stats': f.stats}
                                   for f in files if f.errors or f.warnings}}, fh, indent=1)
            fh.write('\n')
    return 1 if n_err else 0


if __name__ == '__main__':
    sys.exit(main())
