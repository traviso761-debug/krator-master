"""Copy extracted glTF pieces into the library without their maps: the pieces are retextured from the material library
(core/materials/library) at load (krator/kthirdparty.gd), so the pack's trim sheets are not committed. Each material
keeps its name (the key pieces.json maps to a library set) and its base colour; images, textures and samplers go.

    python -I strip_gltf.py <extracted-dir> <dst-dir> <Piece> [<Piece> ...]
"""
import json
import os
import shutil
import sys


def main():
    src, dst = sys.argv[1], sys.argv[2]
    os.makedirs(dst, exist_ok=True)
    found = {}
    for root, _, files in os.walk(src):
        for f in files:
            if f.endswith('.gltf'):
                found[f[:-5]] = os.path.join(root, f)
    for piece in sys.argv[3:]:
        path = found[piece]
        doc = json.load(open(path, encoding='utf-8'))
        for k in ('images', 'textures', 'samplers'):
            doc.pop(k, None)
        for m in doc.get('materials', []):
            pbr = m.get('pbrMetallicRoughness', {})
            for k in ('baseColorTexture', 'metallicRoughnessTexture'):
                pbr.pop(k, None)
            for k in ('normalTexture', 'occlusionTexture', 'emissiveTexture'):
                m.pop(k, None)
            m.pop('extensions', None)
        used = [e for e in doc.get('extensionsUsed', []) if e != 'KHR_texture_transform']
        if used:
            doc['extensionsUsed'] = used
        else:
            doc.pop('extensionsUsed', None)
        doc.pop('extensionsRequired', None)
        for b in doc.get('buffers', []):
            u = b.get('uri', '')
            if u and not u.startswith('data:'):
                if '/' in u or '\\' in u or '..' in u:
                    raise SystemExit('refusing buffer uri ' + u)
                shutil.copyfile(os.path.join(os.path.dirname(path), u), os.path.join(dst, u))
        with open(os.path.join(dst, piece + '.gltf'), 'w', encoding='utf-8', newline='\n') as fo:
            json.dump(doc, fo, indent=1)
            fo.write('\n')
    print('stripped', len(sys.argv) - 3, 'pieces into', dst)


if __name__ == '__main__':
    main()
