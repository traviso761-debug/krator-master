#!/usr/bin/env python3
"""Export compact, self-contained subset .glb + .glb.json kit packs for Godshearth's two expedition camps:
  - godot/data/dalab_camp/kits/    (dalab, tents — < 15 MB total)
  - godot/data/devisers_camp/kits/ (xanadu, thalaba, tents with tn-dress-xanadu — < 25 MB total)

Slices existing prototypes cleanly out of godot/data/kits/*.glb (preserving export-time tangents, UV2 crease
bevels, material extras, and .glb.json metadata) and exports tn-dress-xanadu via tools/kit_pack.py in-memory
from kits/tents/src/41-tn-dress.js without modifying shared tools/kit_pack.py.
"""
import json
import os
import shutil
import struct
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))

DALAB_CAMP_KITS = {
    'dalab': [
        'dalab_granaries',
        'dalab_post',
        'dalab_banners',
        'dalab_earthyard',
        'dalab_hut_c',
    ],
    'tents': [
        'tn-dress-dalab',
        'tn-ridge-m',
        'tn-ridge-s',
        'tn-bell-m',
        'tn-roundend-m',
        'tn-awning-m',
        'tn-struck-pony-load',
    ],
}

DEVISERS_CAMP_KITS = {
    'xanadu': [
        'xa_treasury',
        'xa_customs_house',
        'xa_warehouse',
        'xa_sulfur_works',
        'xa_sorting_shed',
        'xa_corral',
        'xa_pens',
        'xa_watch',
        'xa_bath_pool',
        'xa_plunge_pool',
        'xa_wayside_shrine',
        'xa_bridge',
        'xa_mine_bunkhouse',
    ],
    'thalaba': [
        'tb_devisers',
        'tb_watchhouse',
        'tb_calcarone',
    ],
    'tents': [
        'tn-dress-xanadu',
        'tn-marquee-m',
        'tn-ridge-m',
        'tn-ridge-s',
        'tn-bell-m',
        'tn-roundend-m',
        'tn-wedge-m',
        'tn-awning-m',
        'tn-screen-s',
        'tn-struck-yak-load',
    ],
}


def read_glb(path):
    with open(path, 'rb') as f:
        raw = f.read()
    magic, version, _total = struct.unpack('<III', raw[:12])
    assert magic == 0x46546C67 and version == 2, f'Invalid GLB header in {path}'
    jl, jt = struct.unpack('<II', raw[12:20])
    assert jt == 0x4E4F534A
    gltf = json.loads(raw[20:20 + jl].decode('utf-8'))
    bo = 20 + jl
    bl, bt = struct.unpack('<II', raw[bo:bo + 8])
    assert bt == 0x004E4942
    buf = raw[bo + 8:bo + 8 + bl]
    return gltf, buf


def write_glb(path, gltf, bin_bytes):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    js = json.dumps(gltf, separators=(',', ':')).encode('utf-8')
    js += b' ' * ((4 - len(js) % 4) % 4)
    bb = bytes(bin_bytes)
    bb += b'\x00' * ((4 - len(bb) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(bb)
    with open(path, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, total))
        f.write(struct.pack('<II', len(js), 0x4E4F534A))
        f.write(js)
        f.write(struct.pack('<II', len(bb), 0x004E4942))
        f.write(bb)


def extract_subset_packs(sources, kit_id, wanted_keys, out_dir):
    """Build a compact subset <kit_id>.glb + <kit_id>.glb.json from one or more (glb_path, json_path) sources."""
    out_nodes = []
    out_meshes = []
    out_mats = []
    out_accessors = []
    out_bvs = []
    out_bin = bytearray()
    out_protos = {}
    base_meta = None

    for glb_p, meta_p in sources:
        gltf, buf = read_glb(glb_p)
        with open(meta_p, 'r', encoding='utf-8') as f:
            meta = json.load(f)
        if base_meta is None:
            base_meta = meta
        assert not gltf.get('images') and not gltf.get('textures'), f'Unexpected embedded textures in {glb_p}'

        bv_map = {}
        acc_map = {}
        mat_map = {}
        mesh_map = {}

        def copy_bv(bvi):
            if bvi in bv_map:
                return bv_map[bvi]
            bv = dict(gltf['bufferViews'][bvi])
            off = int(bv.get('byteOffset', 0))
            ln = int(bv['byteLength'])
            pad = (4 - len(out_bin) % 4) % 4
            if pad:
                out_bin.extend(b'\x00' * pad)
            new_off = len(out_bin)
            out_bin.extend(buf[off:off + ln])
            bv['buffer'] = 0
            bv['byteOffset'] = new_off
            ni = len(out_bvs)
            out_bvs.append(bv)
            bv_map[bvi] = ni
            return ni

        def copy_acc(aci):
            if aci in acc_map:
                return acc_map[aci]
            acc = dict(gltf['accessors'][aci])
            if 'bufferView' in acc:
                acc['bufferView'] = copy_bv(acc['bufferView'])
            if 'sparse' in acc:
                sp = json.loads(json.dumps(acc['sparse']))
                sp['indices']['bufferView'] = copy_bv(sp['indices']['bufferView'])
                sp['values']['bufferView'] = copy_bv(sp['values']['bufferView'])
                acc['sparse'] = sp
            ni = len(out_accessors)
            out_accessors.append(acc)
            acc_map[aci] = ni
            return ni

        def copy_mat(mi):
            if mi in mat_map:
                return mat_map[mi]
            m = json.loads(json.dumps(gltf['materials'][mi]))
            for existing_i, em in enumerate(out_mats):
                if em == m:
                    mat_map[mi] = existing_i
                    return existing_i
            ni = len(out_mats)
            out_mats.append(m)
            mat_map[mi] = ni
            return ni

        def copy_mesh(mshi):
            if mshi in mesh_map:
                return mesh_map[mshi]
            m = json.loads(json.dumps(gltf['meshes'][mshi]))
            for pr in m.get('primitives', []):
                pr['attributes'] = {k: copy_acc(v) for k, v in pr['attributes'].items()}
                if 'indices' in pr:
                    pr['indices'] = copy_acc(pr['indices'])
                if 'material' in pr:
                    pr['material'] = copy_mat(pr['material'])
                for tgt in pr.get('targets', []):
                    for tk in list(tgt.keys()):
                        tgt[tk] = copy_acc(tgt[tk])
            ni = len(out_meshes)
            out_meshes.append(m)
            mesh_map[mshi] = ni
            return ni

        def copy_node_tree(ni):
            nd = json.loads(json.dumps(gltf['nodes'][ni]))
            if 'mesh' in nd:
                nd['mesh'] = copy_mesh(nd['mesh'])
            if 'children' in nd:
                nd['children'] = [copy_node_tree(ci) for ci in nd['children']]
            idx = len(out_nodes)
            out_nodes.append(nd)
            return idx

        node_by_name = {n.get('name'): idx for idx, n in enumerate(gltf.get('nodes', [])) if n.get('name')}
        protos = meta.get('prototypes', {})
        proto_children = []
        for k in wanted_keys:
            pk = f'{k}#0'
            if pk in out_protos or pk not in protos:
                continue
            pmeta = protos[pk]
            nname = pmeta.get('node')
            if nname not in node_by_name:
                continue
            new_ni = copy_node_tree(node_by_name[nname])
            proto_children.append((pk, pmeta, new_ni))
            out_protos[pk] = pmeta

    # Build single kit_<kit_id> scene root containing all selected prototype nodes in wanted_keys order
    proto_node_by_pk = {}
    for idx, nd in enumerate(out_nodes):
        nm = nd.get('name', '')
        for pk, pm in out_protos.items():
            if pm.get('node') == nm:
                proto_node_by_pk[pk] = idx
    ordered_root_children = [proto_node_by_pk[f'{k}#0'] for k in wanted_keys if f'{k}#0' in proto_node_by_pk]
    missing = [k for k in wanted_keys if f'{k}#0' not in out_protos]
    if missing:
        raise RuntimeError(f'Missing {kit_id} prototypes: {missing}')

    root_idx = len(out_nodes)
    out_nodes.append({'name': f'kit_{kit_id}', 'children': ordered_root_children})

    out_gltf = {
        'asset': {'version': '2.0', 'generator': 'KratorGodshearthCampSubsetExporter'},
        'scene': 0,
        'scenes': [{'name': 'AuxScene', 'nodes': [root_idx]}],
        'nodes': out_nodes,
        'meshes': out_meshes,
        'materials': out_mats,
        'accessors': out_accessors,
        'bufferViews': out_bvs,
        'buffers': [{'byteLength': len(out_bin)}],
    }

    out_meta = {
        'kitId': kit_id,
        'name': base_meta.get('name', kit_id),
        'culture': base_meta.get('culture', kit_id),
        'lineage': base_meta.get('lineage', 'core_engine'),
        'texDir': base_meta.get('texDir', f'kits/{kit_id}/tex'),
        'prototypeCount': len(ordered_root_children),
        'prototypes': {f'{k}#0': out_protos[f'{k}#0'] for k in wanted_keys},
    }

    os.makedirs(out_dir, exist_ok=True)
    glb_out = os.path.join(out_dir, f'{kit_id}.glb')
    json_out = os.path.join(out_dir, f'{kit_id}.glb.json')
    write_glb(glb_out, out_gltf, out_bin)
    with open(json_out, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(out_meta, f, indent=1, ensure_ascii=False)
        f.write('\n')
    return os.path.getsize(glb_out), len(ordered_root_children)


def export_xanadu_dressed_tent(tmp_dir):
    """Export tn-dress-xanadu#0 from kits/tents/src/41-tn-dress.js in-memory via kit_pack."""
    import kit_pack
    orig_seal = kit_pack._seal_core_engine
    orig_manifest = kit_pack.MANIFEST_OUT

    with open(orig_manifest, 'r', encoding='utf-8') as f:
        mdoc = json.load(f)
    tk = mdoc['kits']['tents']
    if 'tn-dress-xanadu' not in tk.get('order', []):
        tk['order'].append('tn-dress-xanadu')
    tk['pieces']['tn-dress-xanadu'] = dict(tk['pieces']['tn-dress-dalab'], name='Xanadu Sultanate Silk Deviser Pavilion')
    tmp_mf = os.path.join(tmp_dir, 'kits-manifest.json')
    with open(tmp_mf, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(mdoc, f)

    def patched_seal(spec, *args, **kwargs):
        js, sources = orig_seal(spec, *args, **kwargs)
        if spec.get('id') == 'tents':
            needle = '"tn-dress-yuni":      { base: "tn-ridge-m",    dress: "yuni",      role: "family", name: "Yuni Ranger Ochre-Oilskin Ridge Tent" }'
            extra = needle + ',\n  "tn-dress-xanadu":    { base: "tn-marquee-m",  dress: "xanadu",    role: "chief",  name: "Xanadu Sultanate Silk Deviser Pavilion" }'
            assert needle in js, 'Could not find _TN_DRESS_PROTOS anchor in sealed tents bundle'
            js = js.replace(needle, extra, 1)
        return js, sources

    kit_pack._seal_core_engine = patched_seal
    kit_pack.MANIFEST_OUT = tmp_mf
    try:
        kit_pack.export_kit_glbs(tmp_dir, kit_ids=['tents'], variants=1, only_keys=['tn-marquee-m', 'tn-dress-xanadu'], no_menu=True)
    finally:
        kit_pack._seal_core_engine = orig_seal
        kit_pack.MANIFEST_OUT = orig_manifest
    return os.path.join(tmp_dir, 'tents.glb'), os.path.join(tmp_dir, 'tents.glb.json')


def main():
    kits_src = os.path.join(ROOT, 'godot', 'data', 'kits')
    dalab_out = os.path.join(ROOT, 'godot', 'data', 'dalab_camp', 'kits')
    devisers_out = os.path.join(ROOT, 'godot', 'data', 'devisers_camp', 'kits')

    tmp_dir = tempfile.mkdtemp(prefix='krator_camp_tents_')
    try:
        xa_tent_glb, xa_tent_json = export_xanadu_dressed_tent(tmp_dir)

        print('=== Exporting dalab_camp subset kits ===')
        dalab_bytes = 0
        for kid, keys in DALAB_CAMP_KITS.items():
            srcs = [(os.path.join(kits_src, f'{kid}.glb'), os.path.join(kits_src, f'{kid}.glb.json'))]
            sz, n = extract_subset_packs(srcs, kid, keys, dalab_out)
            dalab_bytes += sz
            print(f'  {kid}.glb: {n} protos, {sz / (1024 * 1024):.2f} MB')
        print(f'  TOTAL dalab_camp kits: {dalab_bytes / (1024 * 1024):.2f} MB (budget < 15 MB)')
        assert dalab_bytes < 15 * 1024 * 1024, f'dalab_camp kits exceeded 15 MB: {dalab_bytes}'

        print('=== Exporting devisers_camp subset kits ===')
        devisers_bytes = 0
        for kid, keys in DEVISERS_CAMP_KITS.items():
            srcs = [(os.path.join(kits_src, f'{kid}.glb'), os.path.join(kits_src, f'{kid}.glb.json'))]
            if kid == 'tents':
                srcs.append((xa_tent_glb, xa_tent_json))
            sz, n = extract_subset_packs(srcs, kid, keys, devisers_out)
            devisers_bytes += sz
            print(f'  {kid}.glb: {n} protos, {sz / (1024 * 1024):.2f} MB')
        print(f'  TOTAL devisers_camp kits: {devisers_bytes / (1024 * 1024):.2f} MB (budget < 25 MB)')
        assert devisers_bytes < 25 * 1024 * 1024, f'devisers_camp kits exceeded 25 MB: {devisers_bytes}'
    finally:
        shutil.rmtree(tmp_dir, ignore_errors=True)


if __name__ == '__main__':
    main()
