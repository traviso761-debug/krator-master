"""Splice one piece's node into an existing kit pack GLB, by node name (2026-12-17, the Erewhon teahouse's cloth cushions).

A town's subset pack (godot/data/erewhon/kits/xanadu.glb) was exported weeks ago; re-exporting it whole takes every
upstream change to every piece with it (Erewhon's grew from 185 MB to 405 MB with the modular houses' block variants).
To change one piece only: export that piece alone, then splice it in. Everything else in the pack stays byte for byte.
  python tools/kit_pack.py --export-glb xanadu --only xa_teahouse --out <tmp>/kits
  python tools/splice_glb.py godot/data/erewhon/kits/xanadu.glb <tmp>/kits/xanadu.glb xa_teahouse__v0 <out.glb>
then copy <out.glb> over the pack and the piece's "<key>#0" entry from <tmp>/kits/xanadu.glb.json into the pack's
.glb.json. The piece's children reuse the old children's node and mesh slots (no index elsewhere moves); its accessors
and bytes are appended (the old piece's bytes stay, unreferenced); materials are matched by their whole record.
usage: splice_glb.py <old.glb> <one.glb> <node name> <out.glb>"""
import json, struct, sys

def rd(p):
    b = open(p, 'rb').read()
    jl = struct.unpack('<I', b[12:16])[0]
    j = json.loads(b[20:20 + jl])
    o = 20 + jl
    bl = struct.unpack('<I', b[o:o + 4])[0]
    return j, bytearray(b[o + 8:o + 8 + bl])

def wr(p, j, bin_):
    js = json.dumps(j, separators=(',', ':')).encode('utf-8')
    js += b' ' * ((4 - len(js) % 4) % 4)
    bin_ = bytes(bin_) + b'\0' * ((4 - len(bin_) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(bin_)
    with open(p, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, total))
        f.write(struct.pack('<II', len(js), 0x4E4F534A)); f.write(js)
        f.write(struct.pack('<II', len(bin_), 0x004E4942)); f.write(bin_)

old_p, one_p, name, out_p = sys.argv[1:5]
J, B = rd(old_p)
N, NB = rd(one_p)
assert not N.get('images') and not N.get('textures'), 'one-piece export carries images: not handled'
oi = next(i for i, n in enumerate(J['nodes']) if n.get('name') == name)
ni = next(i for i, n in enumerate(N['nodes']) if n.get('name') == name)
# the buffer: the new piece's bytes appended (4-aligned)
pad = (4 - len(B) % 4) % 4
B += b'\0' * pad
base = len(B)
B += NB
J['buffers'][0]['byteLength'] = len(B)
bv0 = len(J['bufferViews'])
for bv in N['bufferViews']:
    bv = dict(bv); bv['buffer'] = 0; bv['byteOffset'] = bv.get('byteOffset', 0) + base
    J['bufferViews'].append(bv)
ac0 = len(J['accessors'])
for a in N['accessors']:
    a = dict(a)
    if 'bufferView' in a: a['bufferView'] += bv0
    J['accessors'].append(a)
n_mat0 = len(J['materials'])
# materials: the pack's own where one is named the same and written the same, else appended
mat_map = {}
for k, m in enumerate(N['materials']):
    hit = next((i for i, om in enumerate(J['materials']) if om == m), None)
    if hit is None:
        J['materials'].append(m); hit = len(J['materials']) - 1
    mat_map[k] = hit
def remap_mesh(m):
    m = json.loads(json.dumps(m))
    for pr in m['primitives']:
        pr['attributes'] = {k: v + ac0 for k, v in pr['attributes'].items()}
        if 'indices' in pr: pr['indices'] += ac0
        if 'material' in pr: pr['material'] = mat_map[pr['material']]
        for t in pr.get('targets', []):
            for k in t: t[k] += ac0
    return m
old_kids = list(J['nodes'][oi].get('children', []))
new_kids = list(N['nodes'][ni].get('children', []))
kids = []
for idx, nk in enumerate(new_kids):
    nn = json.loads(json.dumps(N['nodes'][nk]))
    assert not nn.get('children'), 'nested children: not handled'
    if 'mesh' in nn:
        mesh = remap_mesh(N['meshes'][nn['mesh']])
        if idx < len(old_kids) and 'mesh' in J['nodes'][old_kids[idx]]:
            mi = J['nodes'][old_kids[idx]]['mesh']; J['meshes'][mi] = mesh
        else:
            J['meshes'].append(mesh); mi = len(J['meshes']) - 1
        nn['mesh'] = mi
    if idx < len(old_kids):
        J['nodes'][old_kids[idx]] = nn; kids.append(old_kids[idx])
    else:
        J['nodes'].append(nn); kids.append(len(J['nodes']) - 1)
# old children past the new count: emptied (a node with no mesh), kept so no index moves
for k in old_kids[len(new_kids):]:
    J['nodes'][k] = {'name': J['nodes'][k].get('name', '') + '_unused'}
nd = json.loads(json.dumps(N['nodes'][ni])); nd['children'] = kids
J['nodes'][oi] = nd
wr(out_p, J, B)
print('spliced %s: %d children (was %d), %d materials appended, bin +%d bytes' % (
    name, len(kids), len(old_kids), len(J['materials']) - n_mat0, len(NB)))
