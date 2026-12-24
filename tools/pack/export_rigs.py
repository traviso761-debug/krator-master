#!/usr/bin/env python3
"""tools/pack/export_rigs.py: a pack's rigged and jointed pieces (animals with their clips, wagons with their wheels)
from the game's collection GLBs, by the pack's binding list.

  python tools/pack/export_rigs.py caravan --status                 # what the binding list covers, nothing written
  python tools/pack/export_rigs.py caravan --out <a folder outside the repo>

tools/pack/export.py writes static props, one source file a prop. This writes the other kind: a source file holds many
pieces as scene roots (an animal with its skeleton, clips and every harness it can wear; a wagon with its wheels on
pivots), and a pack file is one root with the parts the binding names. packs/<pack>/pieces.json:

  sources    the collection GLBs read, by a short key
  rigs       <pack id>: {from: "<key>#<root>", category, kind, parts: {<source mesh node>: <pack node name>},
             load: {...}, hitch, of}
  hold       "<key>#<root>" or "<key>#<root>/<mesh node>": why it is not exported
  nodes      a source node's name in the pack (the hitch, the wheels' pivots); bones keep their names
  materials  a source material's name in the pack
  drop       patterns of nodes never carried (the game's collider hints, its socket anchors)

Every root of every source, and every mesh under a bound root, is bound, held or dropped by pattern: `--status` lists
what is none of the three, and an export stops on it. The geometry, the weights, the clips and the images are copied
byte for byte; names, the parts chosen and the added load sockets are what changes. Sources are read from the Git LFS
store when the working tree holds pointers (tools/pack/lfs.py). Then manifest.json, README.md, PIECES.md, the report
and the private fingerprint registry, as export.py writes them.
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import camp  # noqa: E402
import carts  # noqa: E402
import tents  # noqa: E402
import export as base  # noqa: E402
import finish  # noqa: E402
import fingerprint  # noqa: E402
import glb  # noqa: E402
import lfs  # noqa: E402
import loads  # noqa: E402
import scenes  # noqa: E402
import words  # noqa: E402

Stop = base.Stop
GENERATOR = base.GENERATOR
r4 = base.r4


def affine_inverse(m):
    """The inverse of a row-major 4x4 with no perspective row."""
    a, b, c, d, e, f, g, h, i = m[0], m[1], m[2], m[4], m[5], m[6], m[8], m[9], m[10]
    det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    if abs(det) < 1e-12:
        raise Stop('a parent transform cannot be inverted')
    r = [(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det,
         (f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det,
         (d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det]
    t = [m[3], m[7], m[11]]
    it = [-(r[0] * t[0] + r[1] * t[1] + r[2] * t[2]), -(r[3] * t[0] + r[4] * t[1] + r[5] * t[2]),
          -(r[6] * t[0] + r[7] * t[1] + r[8] * t[2])]
    return [r[0], r[1], r[2], it[0], r[3], r[4], r[5], it[1], r[6], r[7], r[8], it[2], 0, 0, 0, 1]


def mat_mul(a, b):
    return [sum(a[r * 4 + k] * b[k * 4 + c] for k in range(4)) for r in range(4) for c in range(4)]


def subtree(nodes, i):
    acc = [i]
    for c in nodes[i].get('children', []):
        acc += subtree(nodes, c)
    return acc


def node_bounds(js, wm, i):
    """The bounds of one node's mesh from its accessors' corners (a skinned mesh is read in its bind pose)."""
    n = js['nodes'][i]
    m = wm[i] if 'skin' not in n else [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
    lo, hi = [1e30] * 3, [-1e30] * 3
    for p in js['meshes'][n['mesh']]['primitives']:
        a = js['accessors'][p['attributes']['POSITION']]
        for cx in (a['min'][0], a['max'][0]):
            for cy in (a['min'][1], a['max'][1]):
                for cz in (a['min'][2], a['max'][2]):
                    v = [m[0] * cx + m[1] * cy + m[2] * cz + m[3], m[4] * cx + m[5] * cy + m[6] * cz + m[7],
                         m[8] * cx + m[9] * cy + m[10] * cz + m[11]]
                    for k in range(3):
                        lo[k] = min(lo[k], v[k])
                        hi[k] = max(hi[k], v[k])
    return lo, hi


class Source:
    """A collection GLB. `rel` is its path, or {path, roots: "children"} when its pieces are the children of one scene
    root (godot/data/vehicles/carts-sleds.glb) rather than the scene roots themselves."""

    def __init__(self, key, rel):
        spec = rel if isinstance(rel, dict) else {'path': rel}
        self.key, self.rel = key, spec['path']
        self.js, self.binc = glb.load(lfs.real(os.path.join(ROOT, self.rel)))
        tops = glb.scene_roots(self.js)
        if spec.get('roots') == 'children':
            tops = [c for t in tops for c in self.js['nodes'][t].get('children', [])]
        if spec.get('only'):
            # a library of a thousand props (godot/data/vehicles/catalog-props*.glb): only the roots the pack takes
            # are offered; the rest are not this pack's to list
            want = set(spec['only'])
            tops = [i for i in tops if self.js['nodes'][i].get('name') in want]
            missing = want - set(self.js['nodes'][i].get('name') for i in tops)
            if missing:
                raise Stop('%s: no root %s' % (self.rel, ', '.join(sorted(missing))))
        self.roots = {self.js['nodes'][i].get('name'): i for i in tops}
        # a kit pack's records (tools/kit_pack.py writes <kit>.glb.json beside it): its texture folder, its doors,
        # lights and interiors
        meta = os.path.join(ROOT, self.rel + '.json')
        self.kit = base.read_json(meta) if os.path.isfile(meta) else {}


def split_from(text):
    key, _, root = text.partition('#')
    return key, root


def plan(cfg, sources):
    """(bound, held, unlisted): every source root and every mesh under a bound root, sorted into the three answers."""
    drops = [re.compile(p) for p in cfg.get('drop', [])]
    hold = cfg.get('hold', {})
    by_root = {}
    for pid, rig in cfg['rigs'].items():
        by_root.setdefault(rig['from'], []).append(pid)
    bound, held, unlisted = [], [], []
    for key, src in sources.items():
        nodes = src.js['nodes']
        for name, ri in src.roots.items():
            ref = '%s#%s' % (key, name)
            if ref in hold:
                held.append(ref)
                continue
            if ref not in by_root:
                unlisted.append(ref)
                continue
            bound.append(ref)
            used = set()
            for pid in by_root[ref]:
                used.update(cfg['rigs'][pid].get('parts', {}))
                if cfg['rigs'][pid].get('bake'):
                    # a baked vehicle takes every surface under its root (tools/pack/carts.py)
                    used.update(nodes[i].get('name', '') for i in subtree(nodes, ri))
            for i in subtree(nodes, ri):
                nm = nodes[i].get('name', '')
                if 'mesh' not in nodes[i] or i == ri or nm in used or any(d.search(nm) for d in drops):
                    continue
                part = '%s/%s' % (ref, nm)
                (held if part in hold else unlisted).append(part)
    for ref in by_root:
        key, root = split_from(ref)
        if key not in sources or root not in sources[key].roots:
            unlisted.append('%s (no such root)' % ref)
    return bound, held, unlisted


def _positions(js, binc, node):
    out = []
    for p in js['meshes'][node['mesh']]['primitives']:
        pos = glb.read_accessor(js, binc, p['attributes']['POSITION'])
        out += [(pos[k], pos[k + 1], pos[k + 2]) for k in range(0, len(pos), 3)]
    return out


def _named(nodes, root, name):
    for i in subtree(nodes, root):
        if nodes[i].get('name') == name:
            return i
    return None


def _barrel(pts, z0, z1):
    """An animal's back between z0 and z1 (bind pose): (the top of the back, the half width of the upper body)."""
    band = [p for p in pts if z0 <= p[2] <= z1]
    if not band:
        raise Stop('no body between z %.2f and %.2f' % (z0, z1))
    top = max(p[1] for p in band)
    upper = [abs(p[0]) for p in band if p[1] > 0.72 * top]
    return top, max(upper)


def borrow(js, binc, src, ri, rig, file_id, notes):
    """A harness made for another animal of the same file, refitted to this one: moved to this back's height, widened
    or narrowed to this barrel (what hangs outside the barrel keeps its size), stretched along the spine by the two
    skeletons' pelvis-to-chest lengths, and bound to this skeleton's bones of the same names. Returns (binc, the name
    of the new mesh node): the node is added under the root."""
    b = rig['borrow']
    key, droot = split_from(b['from'])
    if key != split_from(rig['from'])[0] or droot not in src.roots:
        raise Stop('%s: a harness is borrowed from a root of the same source file' % file_id)
    nodes = js['nodes']
    di = src.roots[droot]
    dn = _named(nodes, di, b['part'])
    dbody = _named(nodes, di, b['body'])
    tbody = _named(nodes, ri, [k for k, v in rig['parts'].items() if v == 'Body'][0])
    if dn is None or dbody is None or tbody is None:
        raise Stop('%s: the borrowed part, its animal\'s body or this body was not found' % file_id)
    wm = glb.world_matrices(js)

    def joint_z(root, name):
        i = _named(nodes, root, name)
        if i is None:
            raise Stop('%s: no bone %s' % (file_id, name))
        return wm[i][11]

    d_pel, d_che = joint_z(di, 'Pelvis'), joint_z(di, 'Chest')
    t_pel, t_che = joint_z(ri, 'Pelvis'), joint_z(ri, 'Chest')
    fit = b.get('fit', {})
    sz = max(0.8, min(1.3, (t_che - t_pel) / (d_che - d_pel))) * fit.get('scale_z', 1.0)
    dmid, tmid = (d_pel + d_che) / 2, (t_pel + t_che) / 2 + fit.get('shift_z', 0.0)
    tack = _positions(js, binc, nodes[dn])
    z0, z1 = min(p[2] for p in tack), max(p[2] for p in tack)
    # the saddle's own middle stretch, where it bears on the back (not the straps fore and aft)
    zc0, zc1 = z0 + 0.25 * (z1 - z0), z1 - 0.25 * (z1 - z0)
    d_top, d_half = _barrel(_positions(js, binc, nodes[dbody]), zc0, zc1)
    t_top, t_half = _barrel(_positions(js, binc, nodes[tbody]), tmid + (zc0 - dmid) * sz, tmid + (zc1 - dmid) * sz)
    wide = t_half / d_half * fit.get('scale_x', 1.0)
    lift = t_top - d_top + fit.get('lift', 0.0)

    def move(p):
        ax = abs(p[0])
        x = (min(ax, d_half) * wide + max(0.0, ax - d_half)) * (1 if p[0] >= 0 else -1)
        return (x, p[1] + lift, tmid + (p[2] - dmid) * sz)

    dskin, tskin = js['skins'][nodes[dn]['skin']], js['skins'][nodes[tbody]['skin']]
    tname = {nodes[j].get('name'): k for k, j in enumerate(tskin['joints'])}
    jmap = {}
    for k, j in enumerate(dskin['joints']):
        jmap[k] = tname.get(nodes[j].get('name'))

    import struct
    binc = bytearray(binc)

    def add_view(data):
        while len(binc) % 4:
            binc.append(0)
        js['bufferViews'].append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(data)})
        binc.extend(data)
        return len(js['bufferViews']) - 1

    mesh = json.loads(json.dumps(js['meshes'][nodes[dn]['mesh']]))
    for p in mesh['primitives']:
        at = p['attributes']
        pos = glb.read_accessor(js, binc, at['POSITION'])
        new = []
        for k in range(0, len(pos), 3):
            new += move((pos[k], pos[k + 1], pos[k + 2]))
        n = len(new) // 3
        js['accessors'].append({'bufferView': add_view(struct.pack('<%df' % len(new), *new)), 'componentType': 5126,
                                'count': n, 'type': 'VEC3',
                                'min': [min(new[d::3]) for d in range(3)], 'max': [max(new[d::3]) for d in range(3)]})
        at['POSITION'] = len(js['accessors']) - 1
        ja = js['accessors'][at['JOINTS_0']]
        jn = glb.read_accessor(js, binc, at['JOINTS_0'])
        wt = glb.read_accessor(js, binc, at['WEIGHTS_0'])
        out = []
        for k, j in enumerate(jn):
            m = jmap.get(int(j))
            if m is None:
                if wt[k] > 0:
                    raise Stop('%s: the borrowed harness is weighted to %s, a bone this animal has not' % (
                        file_id, nodes[dskin['joints'][int(j)]].get('name')))
                m = 0
            out.append(m)
        fmt = {5121: 'B', 5123: 'H'}[ja['componentType']]
        js['accessors'].append({'bufferView': add_view(struct.pack('<%d%s' % (len(out), fmt), *out)),
                                'componentType': ja['componentType'], 'count': ja['count'], 'type': 'VEC4'})
        at['JOINTS_0'] = len(js['accessors']) - 1
    js['meshes'].append(mesh)
    node = {'name': '__borrowed__', 'mesh': len(js['meshes']) - 1, 'skin': nodes[tbody]['skin']}
    nodes.append(node)
    nodes[ri].setdefault('children', []).append(len(nodes) - 1)
    js['buffers'][0]['byteLength'] = len(binc)
    notes.append('harness refitted from another animal: width x%.2f, length x%.2f, lifted %+.2f m' % (wide, sz, lift))
    return bytes(binc), '__borrowed__'


def rebuild(src, root_name, file_id, rig, cfg, notes):
    """One root of a collection as a pack file's scene: the parts the binding names, the skeleton and the pivots, the
    sockets under the pack's names, the load sockets added. Returns (js, binc, collider bounds or None)."""
    js = json.loads(json.dumps(src.js))
    binc = src.binc
    nodes = js['nodes']
    ri = src.roots[root_name]
    wm = glb.world_matrices(js)
    if not glb.is_identity(wm[ri], 1e-6):
        raise Stop('%s: the source root carries a transform' % file_id)
    drops = [re.compile(p) for p in cfg.get('drop', [])]
    parts = dict(rig.get('parts', {}))
    if rig.get('borrow'):
        binc, name = borrow(js, binc, src, ri, rig, file_id, notes)
        parts[name] = rig['borrow']['as']
        wm = glb.world_matrices(js)
    rename = cfg.get('nodes', {})
    joints = set()
    for s in js.get('skins', []):
        joints.update(s.get('joints', []))

    collider = None
    keep = []

    def walk(i):
        nonlocal collider
        n = nodes[i]
        nm = n.get('name', '')
        if i != ri:
            if 'mesh' in n and nm.endswith('-convcolonly'):
                collider = node_bounds(js, wm, i)
            if any(d.search(nm) for d in drops):
                return False
            if 'mesh' in n and nm not in parts:
                return False
        keep.append(i)
        n['children'] = [c for c in n.get('children', []) if walk(c)]
        if not n['children']:
            del n['children']
        return True

    walk(ri)
    missing = sorted(set(parts) - set(nodes[i].get('name') for i in keep))
    if missing:
        raise Stop('%s: no mesh node %s under %s' % (file_id, ', '.join(missing), root_name))
    # an empty pivot whose every child was dropped holds nothing: it goes too (a joint stays)
    changed = True
    while changed:
        changed = False
        for i in list(keep):
            n = nodes[i]
            if i == ri or i in joints or 'mesh' in n or n.get('children'):
                continue
            nm = n.get('name', '')
            if nm in rename and rename[nm].startswith('Socket_'):
                continue
            keep.remove(i)
            for k in keep:
                if i in nodes[k].get('children', []):
                    nodes[k]['children'].remove(i)
                    if not nodes[k]['children']:
                        del nodes[k]['children']
            notes.append('the empty node %s dropped' % words.strip(nm))
            changed = True

    mesh_name = {}
    seen = set()
    for i in keep:
        n = nodes[i]
        n.pop('extras', None)
        old = n.get('name', '')
        if i == ri:
            n['name'] = file_id
        elif 'mesh' in n:
            n['name'] = parts[old]
            mesh_name.setdefault(n['mesh'], '%s_%s' % (file_id, parts[old].lower()))
        else:
            n['name'] = rename.get(old, old)
        if n['name'] in seen:
            raise Stop('%s: two nodes would be named %s' % (file_id, n['name']))
        seen.add(n['name'])
    by_old = {src.js['nodes'][i].get('name'): i for i in keep if i < len(src.js['nodes'])}
    if rig.get('strip_panniers'):
        hit = [i for i in keep if nodes[i].get('name') == rig['strip_panniers'] and 'mesh' in nodes[i]]
        if not hit:
            raise Stop('%s: no part %s to take the pannier boxes off' % (file_id, rig['strip_panniers']))
        binc = strip_panniers(js, binc, hit[0], file_id, notes)

    for bed in (rig.get('load') or {}).get('beds', []):
        parent = ri if not bed.get('on') else by_old.get(bed['on'])
        if parent is None:
            raise Stop('%s: the load socket %s hangs on %s, which is not in the file' % (file_id, bed['socket'], bed['on']))
        if bed.get('over'):
            # the bed's floor is the top of a part as written (a load lashed over a pack saddle), centred along it
            over = [i for i in keep if nodes[i].get('name') == bed['over'] and 'mesh' in nodes[i]]
            if not over:
                raise Stop('%s: the load socket %s sits over %s, which is not a part of the file' % (
                    file_id, bed['socket'], bed['over']))
            lo, hi = node_bounds(js, wm, over[0])
            at = [0.0, hi[1] + bed.get('gap', 0.0), (lo[2] + hi[2]) / 2 + bed.get('shift_z', 0.0)]
        elif bed.get('beside'):
            # a side load hung from a pack saddle (a pannier, a kyack, a lashed bale): its inner face against the
            # part's side (the saddle as written, which sits on the barrel), its top `drop` below the part's top, its
            # floor `depth` below that; `side` left is +X, right -X (the animal faces +Z)
            part = [i for i in keep if nodes[i].get('name') == bed['beside'] and 'mesh' in nodes[i]]
            if not part:
                raise Stop('%s: the load socket %s hangs beside %s, which is not a part of the file' % (
                    file_id, bed['socket'], bed['beside']))
            lo, hi = node_bounds(js, wm, part[0])
            sgn = {'left': 1.0, 'right': -1.0}[bed['side']]
            half = max(abs(lo[0]), abs(hi[0]))
            at = [sgn * (half + bed.get('gap', 0.02) + bed['size'][0] / 2),
                  hi[1] - bed.get('drop', 0.12) - bed['depth'],
                  (lo[2] + hi[2]) / 2 + bed.get('shift_z', 0.0)]
        else:
            at = bed['at']
        world = [1, 0, 0, at[0], 0, 1, 0, at[1], 0, 0, 1, at[2], 0, 0, 0, 1]
        n = {'name': bed['socket']}
        glb.set_transform(n, mat_mul(affine_inverse(wm[parent]), world))
        if n['name'] in seen:
            raise Stop('%s: two nodes would be named %s' % (file_id, n['name']))
        seen.add(n['name'])
        nodes.append(n)
        nodes[parent].setdefault('children', []).append(len(nodes) - 1)

    js['scenes'] = [{'name': file_id + '_scene', 'nodes': [ri]}]
    js['scene'] = 0
    for k in ('cameras', 'extras'):
        js.pop(k, None)
    for mi, name in mesh_name.items():
        js['meshes'][mi]['name'] = name
        js['meshes'][mi].pop('extras', None)
    used_skins = sorted(set(nodes[i]['skin'] for i in keep if 'skin' in nodes[i]))
    for k, si in enumerate(used_skins):
        js['skins'][si]['name'] = '%s_skeleton%s' % (file_id, '' if k == 0 else '_%d' % (k + 1))
        js['skins'][si].pop('extras', None)
    for an in js.get('animations', []):
        an.pop('extras', None)
    binc = unbone_sockets(js, binc, used_skins, [nodes[i] for i in keep], file_id, notes)

    used = []
    for mi in mesh_name:
        for p in js['meshes'][mi]['primitives']:
            if 'material' in p and p['material'] not in used:
                used.append(p['material'])
    names = cfg.get('materials', {})
    img_name = {}
    taken = set()
    old_names = {}
    for mi in sorted(used):
        mat = js['materials'][mi]
        old = mat.get('name') or ''
        old_names[mi] = old
        if old not in names:
            raise Stop('%s: the material "%s" has no pack name in the binding list\'s materials' % (file_id, old))
        name = '%s_%s' % (file_id, names[old])
        if name in taken:
            raise Stop('%s: two materials would be named %s' % (file_id, name))
        taken.add(name)
        mat['name'] = name
        mat.pop('extras', None)
        for slot, info in glb.material_textures(mat):
            tex = js['textures'][info['index']]
            if 'source' in tex:
                img_name.setdefault(tex['source'], '%s_%s' % (name, base.SLOT_SUFFIX[slot]))
    for tex in js.get('textures', []):
        if tex.get('source') in img_name:
            tex['name'] = img_name[tex['source']]
    for ii, name in img_name.items():
        js['images'][ii]['name'] = name
    binc = redact(js, binc, used, old_names, cfg, file_id, notes)
    js['asset'] = {'version': '2.0', 'generator': GENERATOR}
    return js, binc, collider


def strip_panniers(js, binc, node, file_id, notes):
    """Take a pack saddle's drawn pannier boxes off it, so its side loads can be the pack's goods (the bed `beside`
    the saddle hangs them where the boxes were). On each side the box is the piece (a connected part of the mesh)
    whose inside edge is at least 0.3 of the saddle's half width from the spine and whose bottom is lowest; it goes
    with every piece inside its box grown 8 cm (its lid, its latches). The hooks it hung from stay. The mesh's
    vertices are compacted, every attribute with them."""
    import numpy as np
    import struct
    binc = bytearray(binc)
    # the file's JSON is this piece's own copy (rebuild copies the source), so the mesh is changed in place
    mesh = js['meshes'][js['nodes'][node]['mesh']]

    def add(arr, like):
        a = dict(like)
        a.pop('sparse', None)
        data = np.ascontiguousarray(arr).tobytes()
        while len(binc) % 4:
            binc.append(0)
        js['bufferViews'].append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(data)})
        binc.extend(data)
        a['bufferView'] = len(js['bufferViews']) - 1
        a.pop('byteOffset', None)
        a['count'] = int(arr.shape[0])
        if 'min' in a:
            a['min'] = [float(v) for v in np.asarray(arr).reshape(arr.shape[0], -1).min(0)]
            a['max'] = [float(v) for v in np.asarray(arr).reshape(arr.shape[0], -1).max(0)]
        js['accessors'].append(a)
        return len(js['accessors']) - 1

    dtype = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
    gone_tris = 0
    for p in mesh['primitives']:
        P = np.asarray(glb.read_accessor(js, binc, p['attributes']['POSITION']), dtype=np.float64).reshape(-1, 3)
        I = np.asarray(glb.read_accessor(js, binc, p['indices']), dtype=np.int64).reshape(-1, 3)
        lab = carts.components(P, I)
        half = float(np.abs(P[:, 0]).max())
        pieces = {}
        for c in np.unique(lab):
            q = P[I[lab == c].reshape(-1)]
            pieces[int(c)] = (q.min(0), q.max(0))
        drop = set()
        for sgn in (1.0, -1.0):
            out = [c for c, (lo, hi) in pieces.items()
                   if (lo[0] if sgn > 0 else -hi[0]) >= 0.3 * half]
            if not out:
                continue
            box = min(out, key=lambda c: pieces[c][0][1])
            blo, bhi = pieces[box][0] - 0.08, pieces[box][1] + 0.08
            drop.update(c for c, (lo, hi) in pieces.items() if np.all(lo >= blo) and np.all(hi <= bhi))
        if not drop:
            raise Stop('%s: no pannier box on the saddle to take off' % file_id)
        keep = ~np.isin(lab, list(drop))
        gone_tris += int((~keep).sum())
        tris = I[keep]
        used, inv = np.unique(tris.reshape(-1), return_inverse=True)
        for k, ai in list(p['attributes'].items()):
            acc = js['accessors'][ai]
            width = glb.WIDTH[acc['type']]
            arr = np.asarray(glb.read_accessor(js, binc, ai), dtype=dtype[acc['componentType']]).reshape(-1, width)
            p['attributes'][k] = add(arr[used], acc)
        ia = js['accessors'][p['indices']]
        idx = inv.reshape(-1).astype(np.uint16 if len(used) < 65536 else np.uint32)
        p['indices'] = add(idx, {'componentType': 5123 if idx.dtype == np.uint16 else 5125, 'type': 'SCALAR'})
    js['buffers'][0]['byteLength'] = len(binc)
    notes.append('the saddle\'s pannier boxes taken off (%d triangles): the side loads hang from its hooks' % gone_tris)
    return bytes(binc)


def unbone_sockets(js, binc, skins, kept, file_id, notes):
    """A socket the game's rig lists among a skin's joints leaves the skin: an engine makes every joint a bone, and a
    socket is to be an empty node under its bone (Godot 4.7.2 gave no node for 23 files' sockets, 2026-12-15). No
    vertex may be weighted to it. The joint list, the bind matrices and each mesh's joint indices are rewritten."""
    import struct
    nodes = js['nodes']
    binc = bytearray(binc)

    def add_view(data):
        while len(binc) % 4:
            binc.append(0)
        js['bufferViews'].append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(data)})
        binc.extend(data)
        return len(js['bufferViews']) - 1

    freed = []
    for si in skins:
        skin = js['skins'][si]
        joints = skin['joints']
        out = set(k for k, j in enumerate(joints) if nodes[j].get('name', '').startswith('Socket_'))
        if not out:
            continue
        left = [k for k in range(len(joints)) if k not in out]
        remap = {k: i for i, k in enumerate(left)}
        done = {}
        for n in kept:
            if n.get('skin') != si or 'mesh' not in n:
                continue
            for p in js['meshes'][n['mesh']]['primitives']:
                at = p['attributes']
                if at['JOINTS_0'] in done:
                    at['JOINTS_0'] = done[at['JOINTS_0']]
                    continue
                ja = js['accessors'][at['JOINTS_0']]
                jn = glb.read_accessor(js, binc, at['JOINTS_0'])
                wt = glb.read_accessor(js, binc, at['WEIGHTS_0'])
                new = []
                for k, j in enumerate(jn):
                    m = remap.get(int(j))
                    if m is None:
                        if wt[k] > 0:
                            raise Stop('%s: a vertex of %s is weighted to the socket %s' % (
                                file_id, n.get('name'), nodes[joints[int(j)]].get('name')))
                        m = 0
                    new.append(m)
                fmt = {5121: 'B', 5123: 'H'}[ja['componentType']]
                js['accessors'].append({'bufferView': add_view(struct.pack('<%d%s' % (len(new), fmt), *new)),
                                        'componentType': ja['componentType'], 'count': ja['count'], 'type': 'VEC4'})
                done[at['JOINTS_0']] = len(js['accessors']) - 1
                at['JOINTS_0'] = len(js['accessors']) - 1
        if skin.get('inverseBindMatrices') is not None:
            ibm = glb.read_accessor(js, binc, skin['inverseBindMatrices'])
            new = []
            for k in left:
                new += ibm[k * 16:k * 16 + 16]
            js['accessors'].append({'bufferView': add_view(struct.pack('<%df' % len(new), *new)), 'componentType': 5126,
                                    'count': len(left), 'type': 'MAT4'})
            skin['inverseBindMatrices'] = len(js['accessors']) - 1
        freed += [nodes[joints[k]].get('name') for k in sorted(out)]
        skin['joints'] = [joints[k] for k in left]
    if freed:
        js['buffers'][0]['byteLength'] = len(binc)
        notes.append('sockets taken out of the skeleton\'s joints: %s' % ', '.join(freed))
    return bytes(binc)


def redact(js, binc, used, old_names, cfg, file_id, notes):
    """Paint out the cells of an atlas that carry the game's writing (the binding list's `redact`, by source material:
    rectangles in UV, the image's top left the origin). The base colour takes the rectangle's `fill`, the normal map
    goes flat, the occlusion-roughness-metal image takes `orm`. The image is written again in its own format, so every
    byte of it changes; the report says so."""
    rules = cfg.get('redact', {})
    todo = {}
    for mi in used:
        for rule in rules.get(old_names[mi], []):
            for slot, info in glb.material_textures(js['materials'][mi]):
                src = js['textures'][info['index']].get('source')
                if src is not None:
                    todo.setdefault(src, []).append((base.SLOT_SUFFIX[slot], rule))
    if not todo:
        return binc
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        raise Stop('%s: its atlas has cells to paint out, and Pillow is not installed' % file_id)
    import io
    binc = bytearray(binc)
    for src, jobs in sorted(todo.items()):
        data = glb.image_bytes(js, binc, src)
        kind = glb.image_info(data)[0]
        im = Image.open(io.BytesIO(bytes(data))).convert('RGB')
        w, h = im.size
        dr = ImageDraw.Draw(im)
        done = set()
        for suffix, rule in jobs:
            key = (suffix, tuple(rule['rect']))
            if key in done:
                continue
            done.add(key)
            u0, v0, u1, v1 = rule['rect']
            fill = {'albedo': tuple(rule['fill']), 'normal': (128, 128, 255), 'orm': tuple(rule.get('orm', (255, 200, 0))),
                    'emissive': (0, 0, 0)}[suffix]
            dr.rectangle([int(round(u0 * w)), int(round(v0 * h)), int(round(u1 * w)) - 1, int(round(v1 * h)) - 1], fill=fill)
        buf = io.BytesIO()
        if kind == 'png':
            im.save(buf, 'PNG')
        else:
            im.save(buf, 'JPEG', quality=92)
        while len(binc) % 4:
            binc.append(0)
        js['bufferViews'].append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': buf.tell()})
        binc.extend(buf.getvalue())
        js['images'][src]['bufferView'] = len(js['bufferViews']) - 1
    js['buffers'][0]['byteLength'] = len(binc)
    notes.append('writing painted out of %d images (%s)' % (len(todo), '; '.join(sorted(set(
        r['why'] for jobs in todo.values() for _, r in jobs)))))
    return bytes(binc)


def measure(js, binc, collider):
    rec = base.measure(js, binc)
    nodes = js['nodes']
    wm = glb.world_matrices(js)
    if collider:
        lo, hi = collider
        rec['collision'] = {'shape': 'box', 'center': r4([(lo[k] + hi[k]) / 2 for k in range(3)]),
                            'size': r4([hi[k] - lo[k] for k in range(3)])}
    joints = set()
    for s in js.get('skins', []):
        joints.update(s.get('joints', []))
    if joints:
        rec['bones'] = len(joints)
    clips = []
    for an in js.get('animations', []):
        end = max(js['accessors'][s['input']]['max'][0] for s in an['samplers'])
        clips.append({'name': an['name'], 'seconds': round(end, 3), 'channels': len(an['channels'])})
    if clips:
        rec['clips'] = clips
    rec['parts'] = [n['name'] for n in nodes if 'mesh' in n]
    wheels = []
    for i, n in enumerate(nodes):
        if not n.get('name', '').startswith('Wheel_'):
            continue
        lo, hi = [1e30] * 3, [-1e30] * 3
        for k in subtree(nodes, i):
            if 'mesh' in nodes[k]:
                a, b = node_bounds(js, wm, k)
                lo = [min(lo[d], a[d]) for d in range(3)]
                hi = [max(hi[d], b[d]) for d in range(3)]
        if lo[0] > 1e29:
            continue
        wheels.append({'node': n['name'], 'pivot': r4([wm[i][3], wm[i][7], wm[i][11]]),
                       'radius': round((hi[1] - lo[1]) / 2, 4)})
    if wheels:
        rec['wheels'] = wheels
    return rec


def guide(man, cfg):
    p = man['pack']
    kinds = {}
    for pc in man['pieces']:
        kinds.setdefault(pc['kind'], []).append(pc)
    lines = ['# %s' % p['title'], '',
             '%d pieces, %s triangles in all. Version %s.' % (p['pieces'], format(p['tris'], ','), p['version']), '',
             '## What is here', '', '| Category | Pieces |', '|---|---|']
    for cid, c in man['categories'].items():
        lines.append('| %s (`Models/%s/`) | %d |' % (c['title'], cid, c['pieces']))
    lines += ['', '## Conventions', '',
              '- One unit is one metre. +Y is up, +Z is the front: an animal faces +Z, a wagon is drawn towards +Z.',
              '- A piece stands on the origin: feet and wheels on y = 0, centred from side to side.',
              '- One GLB a piece, its textures inside it: base colour, normal, and one occlusion-roughness-metallic image a'
              ' material, at most %d px.' % p['texture_px'],
              '- The root node and the file share the piece\'s id. Meshes, materials and images begin with it.',
              '- `manifest.json` lists every file with its size, triangles, parts, clips, wheels, sockets, a collision box'
              ' and what it carries. `PIECES.md` is the same as a table, `LOADS.md` what fits on what.', '']
    if kinds.get('animal'):
        clips = {}
        for pc in kinds['animal']:
            for c in pc.get('clips', []):
                clips[c['name']] = clips.get(c['name'], 0) + 1
        lines += ['## Animals', '',
                  'Each animal is a skinned mesh on its own skeleton, with its clips in the file. An animal comes bare'
                  ' and once for each harness it wears (`of` in the manifest names the animal): the harness is skinned to'
                  ' the same skeleton, so every clip moves it.', '',
                  'Clips (files that carry each): ' + ', '.join('`%s` (%d)' % kv for kv in sorted(clips.items())) + '.',
                  'Loop `walk`, `trot`, `run`, `idle`, `graze` and `idle_graze` yourself: a GLB cannot say a clip loops.',
                  '']
    if kinds.get('wagon'):
        lines += ['## Wagons', '',
                  'A wagon\'s body is a mesh on the root. Each wheel is a node of its own (`Wheel_*` in the manifest\'s'
                  ' `wheels`, with its pivot and radius): turn it about its local X by distance / radius to roll it.'
                  ' `Socket_Hitch` is where the draught animal\'s `Socket_Hitch` goes.', '']
    if man['categories'].get('tents'):
        lines += ['## Tents', '',
                  'A tent is one mesh, `Body`, furnished inside (bedding, a hearth or a stove, chests, lamps) and with'
                  ' its camp gear beside it. A tent that can be entered lists its `interior` (the box inside it, for'
                  ' lights, sound and keeping the camera in) and its `doors` (each a `Socket_Door*` at the doorway\'s'
                  ' sill, its +Z facing out, with the opening\'s width and height). `Socket_Hearth` and `Socket_Lamp`'
                  ' are where the tent\'s lights belong: put a warm point light there.', '',
                  'Most surfaces carry a vertex colour (COLOR_0) that the base colour image is multiplied by, as glTF'
                  ' defines: one image of canvas serves every colour of canvas. Godot and Unity\'s glTF importers use'
                  ' it; in Unreal, multiply Vertex Color into Base Color in the material.', '',
                  'The struck tents are tents packed for the road, to load on an animal or a cart.', '']
    if man.get('camps'):
        lines += ['## Camps', '',
                  '`Camps/` holds %d camps laid out for 12, 40 and 120 heads in four styles (army, steppe, desert,'
                  ' expedition) and four formations (ring, horseshoe, rows, halt), each audited: no two pieces come'
                  ' within 2 m. `CAMPS.md` lists them and says how to place one; the same rule in GDScript, C# and'
                  ' Python (`Tools/`) lays out any other head count or style.' % len(man['camps']), '']
    if man.get('scenes'):
        lines += ['## Scenes', '',
                  '`Scenes/` holds %s, each an instance list with its lights and cameras (`CAMPS.md` says how to'
                  ' read one).' % ', '.join('%s (`%s`)' % (s['title'].lower(), s['file']) for s in man['scenes']), '']
    if man['categories'].get('camp'):
        lines += ['## Camp gear', '',
                  'Bedding, fires and cooking, water, tack, light and stores, each a piece of its own to set about'
                  ' the camps. Like the tents, their colours are vertex colours over the material images.', '']
    lines += ['## Sockets', '', 'Empty nodes, to hang things on:', '']
    for name in sorted(man['sockets']):
        lines.append('- `%s` (%d pieces): %s.' % (name, man['sockets'][name], cfg.get('socket_use', {}).get(
            re.sub(r'_\d+$', '', name), 'an attachment point')))
    lines += ['', '## Loading goods', '',
              'A piece that carries goods has a `load` in the manifest: `holds_kg`, the most it carries, and its `beds`.'
              ' A bed is a flat rectangle goods stand on: `socket` (the node at the middle of its floor), `size` (width'
              ' along X and length along Z, metres) and `depth` (how high goods may be piled). An animal\'s beds hang'
              ' on its spine, so a load rides with the walk. A pack saddle has three: `Socket_Load_Left` and'
              ' `Socket_Load_Right`, the floors of the loads hung at its sides (a pannier, a kyack, a lashed bale,'
              ' their inner faces against the saddle), and `Socket_Load_Top` between them. Load the two sides alike'
              ' and first, as a packer does: an animal carries most of its load at its sides.', '',
              'To lay a good on a bed (the rule `LOADS.md` was counted with):', '',
              '1. Take the good\'s size (w, h, d) from its own manifest. Turn it a quarter if it then fits more.',
              '2. columns = floor((bed width + gap) / (w + gap)), rows = floor((bed length + gap) / (d + gap)),'
              ' layers = floor(depth / h), with a gap of %.2f m. No column, row or layer: it does not fit.' % loads.GAP,
              '3. Unit u stands at x = (u mod columns - (columns - 1) / 2) (w + gap),'
              ' z = (floor(u / columns) mod rows - (rows - 1) / 2) (d + gap), y = floor(u / (columns rows)) h,'
              ' from the bed\'s socket.',
              '4. Stop at the units the bed takes, or sooner when their mass reaches `holds_kg`.',
              '5. With more than one bed: the side beds first, a unit to each in turn (left, right, left...), then'
              ' the others in order, so a load the mass limit cuts is still even.', '']
    if man.get('cargo_pack'):
        lines += ['`LOADS.md` counts every prop of the %s pack on every bed here; `loads.json` is the same for a'
                  ' program.' % man['cargo_pack'], '']
    return '\n'.join(lines)


def camps_md(camps, scene_list=None):
    lines = ['# Camps', '',
             'Each file in `Camps/` is a camp laid out for a head count: `records` lists the pieces to place, each with'
             ' its `file`, `x`, `z` (metres from the hearth) and `ry` (radians about +Y: the piece\'s door, its +Z,'
             ' turned to face where the camp faces). Place each file at (x, 0, z), turned by ry. The way in is +Z.', '',
             'The same rule lays out any other camp, in three languages that give the same answer (checked on every'
             ' camp here to the millimetre):', '',
             '- **Godot**: `Tools/camp_layout.gd` (class `CampLayout`): `CampLayout.layout(manifest, styles, 70,'
             ' "steppe", "horseshoe")` gives the records, `CampLayout.place(camp, pack_folder, parent)` puts the'
             ' pieces under a node.',
             '- **Unity or any .NET**: `Tools/CampLayout.cs` (C# 5, System only):'
             ' `CampLayout.Layout(CampLayout.PiecesFromManifest(json), styles["steppe"], 70, "horseshoe", 2.0)`.'
             ' Turn a record\'s `ry` to degrees for `Quaternion.Euler(0, deg, 0)`.',
             '- **Python 3** (or a build step): `python Tools/camp_layout.py <this folder> --heads 70 --style steppe'
             ' --formation horseshoe`.', '',
             '`Camps/styles.json` says which piece each role takes in each style (leader, council, sleep, mess, store,'
             ' guard, workshop, latrine, pickets). Edit it, or add a style of your own: all three read it.', '',
             '| Camp | Heads | Style | Formation | Pieces | Across (m) | Overlaps |', '|---|---|---|---|---|---|---|']
    for c in camps:
        pts = [p for r in c['records'] for p in camp.corners(dict(r, **r['footprint']))]
        span = max(max(p[0] for p in pts) - min(p[0] for p in pts), max(p[1] for p in pts) - min(p[1] for p in pts))
        lines.append('| `%s` | %d | %s | %s | %d | %.0f | %d |' % (
            c['name'], c['heads'], c['style'], c['formation'], len(c['records']), span, c['audit']['overlaps']))
    lines.append('')
    if scene_list:
        lines += ['## Scenes', '',
                  'Each file in `Scenes/` is a camp dressed for a scene: its tents, the gear about the fire and each'
                  ' door, the beasts tethered at the picket rails, a herd, the wagons by the way in. `records` are'
                  ' placed as a camp\'s are (each with `y`, 0 here); `lights` are warm point lights (`position`,'
                  ' `colour` 0-1, `intensity`, `range` in metres) at every hearth, lamp and fire; `cameras` one'
                  ' at eye height, a wide shot and an overview (`position`, `look_at`, `fov`: vertical, in degrees,'
                  ' as Godot and Unity take it). No two pieces come'
                  ' within %.2f m. In Godot, `CampLayout.place_scene(scene, pack_folder, parent)` builds one with its'
                  ' lights and cameras.' % scenes.GAP, '',
                  '| Scene | File | Pieces | Lights |', '|---|---|---|---|']
        for s in scene_list:
            lines.append('| %s | `%s` | %d | %d |' % (s['title'], s['file'], s['pieces'], s['lights']))
        lines.append('')
    return '\n'.join(lines)


def pieces_table(man):
    lines = ['# %s: every piece' % man['pack']['title'], '',
             '| Piece | Category | Size w x h x d (m) | Triangles | Clips | Wheels | Carries | Beds |',
             '|---|---|---|---|---|---|---|---|']
    for pc in man['pieces']:
        s = pc['size']
        ld = pc.get('load') or {}
        beds = ', '.join('%.2f x %.2f x %.2f' % (b['size'][0], b['size'][1], b['depth']) for b in ld.get('beds', []))
        lines.append('| `%s` | %s | %.2f x %.2f x %.2f | %d | %s | %s | %s | %s |' % (
            pc['id'], pc['category'], s[0], s[1], s[2], pc['tris'],
            ', '.join(c['name'] for c in pc.get('clips', [])), len(pc.get('wheels', [])) or '',
            ('%g kg' % ld['holds_kg']) if ld else '', beds))
    lines.append('')
    return '\n'.join(lines)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('pack')
    ap.add_argument('--out')
    ap.add_argument('--status', action='store_true')
    ap.add_argument('--no-fingerprints', action='store_true')
    a = ap.parse_args()

    cfg = base.read_json(os.path.join(ROOT, 'packs', a.pack, 'pieces.json'))
    pk = cfg['pack']
    sources = {key: Source(key, rel) for key, rel in cfg['sources'].items()}
    for pid, rig in cfg['rigs'].items():
        base.check_name(pid, 'the id')
        if rig['category'] not in cfg['categories']:
            raise Stop('%s: no category "%s"' % (pid, rig['category']))
    bound, held, unlisted = plan(cfg, sources)
    print('%s: %d pieces from %d source roots, %d held, %d unlisted' % (
        a.pack, len(cfg['rigs']), len(bound), len(held), len(unlisted)))
    for s in unlisted:
        print('  unlisted: %s' % s)
    if a.status:
        for s in held:
            print('  held: %s: %s' % (s, cfg['hold'][s]))
        return 1 if unlisted else 0
    if unlisted:
        raise Stop('bind or hold every source root and every mesh under a bound root before exporting')
    if not a.out:
        raise Stop('--out <folder> is needed')
    out = os.path.abspath(a.out)
    if os.path.commonpath([out, ROOT]) == ROOT:
        raise Stop('a pack is written outside the repo (%s is inside it)' % out)
    dest = os.path.join(out, pk['folder'])
    if os.path.isdir(dest) and os.listdir(dest):
        mark = os.path.join(dest, 'manifest.json')
        if not (os.path.isfile(mark) and base.read_json(mark).get('generator') == GENERATOR):
            raise Stop('%s exists and was not written by this tool: not overwritten' % dest)
        shutil.rmtree(dest)
    os.makedirs(dest, exist_ok=True)
    # the folder is this tool's from the first file on: an export that stops half way can be run again
    base.write_json(os.path.join(dest, 'manifest.json'), {'generator': GENERATOR, 'unfinished': True})

    pieces = []
    report = {'pack': a.pack, 'exported': {}, 'held': {s: cfg['hold'][s] for s in held}, 'notes': {}}
    for pid in sorted(cfg['rigs'], key=lambda k: (cfg['rigs'][k]['category'], k)):
        rig = cfg['rigs'][pid]
        key, root = split_from(rig['from'])
        notes = []
        extra = {}
        if rig.get('bake'):
            src = sources[key]
            try:
                if rig['bake'] == 'kit':
                    js, binc, collider, extra = tents.bake(src.js, src.binc, src.roots[root], pid, rig, cfg, ROOT,
                                                           notes, src.kit)
                else:
                    js, binc, collider = carts.bake(src.js, src.binc, src.roots[root], pid, rig, cfg, ROOT, notes)
            except (carts.Stop, tents.Stop) as e:
                raise Stop('%s: %s' % (pid, e))
            js['asset'] = {'version': '2.0', 'generator': GENERATOR}
        else:
            js, binc, collider = rebuild(sources[key], root, pid, rig, cfg, notes)
        js, binc = glb.prune(js, binc)
        # powers of two and tangents for other engines (tools/pack/finish.py); prune again for the views left behind
        binc = finish.pot_images(js, binc, pk['budget']['texture_px'], notes)
        binc = finish.add_tangents(js, binc, notes)
        js, binc = glb.prune(js, binc)
        for kind in ('nodes', 'meshes', 'materials', 'textures', 'images', 'skins', 'animations'):
            for item in js.get(kind, []):
                base.check_name(item.get('name', ''), '%s %s' % (pid, kind))
        rel = 'Models/%s/%s.glb' % (rig['category'], pid)
        full = os.path.join(dest, rel)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        glb.save(full, js, binc)
        js2, binc2 = glb.load(full)
        pc = {'id': pid, 'name': base.display(pid), 'category': rig['category'], 'kind': rig['kind'], 'file': rel,
              'bytes': os.path.getsize(full)}
        if rig.get('of'):
            pc['of'] = rig['of']
        pc.update(measure(js2, binc2, collider))
        pc.update(extra)
        with open(full, 'rb') as f:
            pc['sha1'] = hashlib.sha1(f.read()).hexdigest()
        if rig.get('load'):
            have = {s['name']: s for s in pc['sockets']}
            beds = []
            for bed in rig['load']['beds']:
                if bed['socket'] not in have:
                    raise Stop('%s: the load socket %s is not in the written file' % (pid, bed['socket']))
                beds.append({'socket': bed['socket'], 'size': r4(bed['size']), 'depth': round(bed['depth'], 4),
                             'position': have[bed['socket']]['position']})
            pc['load'] = {'holds_kg': rig['load']['holds_kg'], 'beds': beds}
            if rig['load'].get('source'):
                notes.append('holds_kg: %s' % rig['load']['source'])
        pieces.append(pc)
        report['exported']['%s -> %s' % (rig['from'], pid)] = rel
        if notes:
            report['notes'][pid] = notes

    cats = {}
    for cid, title in cfg['categories'].items():
        mine = [p for p in pieces if p['category'] == cid]
        if mine:
            cats[cid] = {'title': title, 'pieces': len(mine), 'files': len(mine)}
    socks = {}
    for p in pieces:
        for s in p['sockets']:
            socks[s['name']] = socks.get(s['name'], 0) + 1
    man = {
        'generator': GENERATOR,
        'pack': {'id': pk['id'], 'title': pk['title'], 'version': pk['version'], 'units': 'metre', 'up': '+Y',
                 'front': '+Z', 'pivot': pk['pivot'], 'pieces': len(pieces), 'files': len(pieces),
                 'tris': sum(p['tris'] for p in pieces), 'bytes': sum(p['bytes'] for p in pieces),
                 'texture_px': max(p['texture_px'] for p in pieces)},
        'categories': cats, 'sockets': socks, 'pieces': pieces,
    }
    cargo = pk.get('cargo')
    if cargo:
        cman_path = os.path.join(out, cargo['folder'], 'manifest.json')
        if os.path.isfile(cman_path):
            cman = base.read_json(cman_path)
            man['cargo_pack'] = cman['pack']['title']
            table = loads.table(man, cman)
            base.write_json(os.path.join(dest, 'loads.json'), table)
            base.write_text(os.path.join(dest, 'LOADS.md'), loads.markdown(table, man, cman))
            print('loads: %d beds x %d props, %d pairs fit' % (table['beds'], table['props'], table['fit']))
        else:
            print('loads: %s is not exported beside this pack: no LOADS.md' % cargo['folder'])
    if any(p['category'] == 'tents' for p in pieces):
        # camps from a head count (tools/pack/camp.py, shipped as Tools/camp_layout.py): every style, formation and
        # size laid out and audited; an overlap or a piece left out stops the export
        camps = camp.write_all(dest, man)
        bad = [c['name'] for c in camps if c['audit']['overlaps'] or c['short']]
        if bad:
            raise Stop('camps with an overlap or a piece not placed: %s' % ', '.join(bad))
        os.makedirs(os.path.join(dest, 'Tools'), exist_ok=True)
        shutil.copyfile(os.path.join(HERE, 'camp.py'), os.path.join(dest, 'Tools', 'camp_layout.py'))
        # the same rule for Godot and for Unity or any .NET (checked against these camps by check_pack.gd and
        # csharp_check.py)
        shutil.copyfile(os.path.join(HERE, 'engines', 'godot', 'camp_layout.gd'), os.path.join(dest, 'Tools', 'camp_layout.gd'))
        shutil.copyfile(os.path.join(HERE, 'engines', 'csharp', 'CampLayout.cs'), os.path.join(dest, 'Tools', 'CampLayout.cs'))
        man['camps'] = [{'name': c['name'], 'file': 'Camps/%s.json' % c['name'], 'heads': c['heads'], 'style': c['style'],
                         'formation': c['formation'], 'pieces': len(c['records'])} for c in camps]
        if any(p['category'] == 'camp' for p in pieces):
            # the four scenes (tools/pack/scenes.py): camps dressed with gear, beasts and wagons, with lights and cameras
            made = scenes.write_all(dest, man)
            bad = ['%s (%d overlaps, not placed: %s)' % (s['name'], s['audit']['overlaps'], ', '.join(s['short']))
                   for s in made if s['audit']['overlaps'] or s['short']]
            if bad:
                raise Stop('scenes with an overlap or a piece not placed: %s' % '; '.join(bad))
            man['scenes'] = [{'name': s['name'], 'title': s['title'], 'file': 'Scenes/%s.json' % s['name'],
                              'pieces': len(s['records']), 'lights': len(s['lights'])} for s in made]
            print('scenes: %d dressed, 0 overlaps' % len(made))
        base.write_text(os.path.join(dest, 'CAMPS.md'), camps_md(camps, man.get('scenes')))
        print('camps: %d laid out, 0 overlaps' % len(camps))
    base.write_json(os.path.join(dest, 'manifest.json'), man)
    base.write_text(os.path.join(dest, 'README.md'), guide(man, cfg))
    base.write_text(os.path.join(dest, 'PIECES.md'), pieces_table(man))
    base.write_json(os.path.join(out, 'report-%s.json' % a.pack), report)
    print('wrote %d files (%.0f MB) to %s' % (len(pieces), man['pack']['bytes'] / 1e6, dest))
    if not a.no_fingerprints:
        order = [(p['id'], p['file']) for p in pieces]
        fp_path, n_files, n_hashed = fingerprint.write_registry(pk['id'], pk['version'], pk['title'], dest, order)
        print('fingerprints of %d files (%d images hashed): %s' % (
            n_files, n_hashed, os.path.relpath(fp_path, ROOT).replace(os.sep, '/')))
    print('held %d; notes on %d pieces: %s' % (len(held), len(report['notes']),
                                               os.path.join(out, 'report-%s.json' % a.pack)))
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (Stop, lfs.Missing) as e:
        print('export_rigs.py: %s' % e, file=sys.stderr)
        sys.exit(2)
