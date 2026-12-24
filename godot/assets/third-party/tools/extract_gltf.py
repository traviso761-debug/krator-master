"""Extract named glTF pieces (and only the buffers and images they reference) from a Quaternius source zip.

    python -I extract_gltf.py <zip> <folder-in-zip> <out-dir> <Piece> [<Piece> ...]

<folder-in-zip> is the pack's Godot glTF folder ("glTF (Godot)" or "glTF (Godot)/Props"). Nothing else in the zip is
touched: the packs are 0.7-0.9 GB and C: is short. Run with python -I: the zip is untrusted data.
"""
import json
import os
import posixpath
import sys
import zipfile
from urllib.parse import unquote


def safe(rel):
    n = rel.replace('\\', '/')
    if n.startswith('/') or ':' in n or '..' in n.split('/'):
        raise SystemExit('refusing path ' + rel)
    return n


def main():
    zpath, folder, out = sys.argv[1], sys.argv[2].rstrip('/'), sys.argv[3]
    z = zipfile.ZipFile(zpath)
    names = set(z.namelist())
    os.makedirs(out, exist_ok=True)
    done = set()
    total = 0
    for piece in sys.argv[4:]:
        src = None
        for cand in names:   # the piece may sit one folder down (the sci-fi pack groups by kind)
            if cand.startswith(folder + '/') and cand.endswith('/' + piece + '.gltf'):
                src = cand
                break
        if src is None:
            raise SystemExit('no %s.gltf under %s' % (piece, folder))
        base = posixpath.dirname(src)
        doc = json.loads(z.read(src).decode('utf-8'))
        uris = [b['uri'] for b in doc.get('buffers', []) if 'uri' in b]
        uris += [i['uri'] for i in doc.get('images', []) if 'uri' in i]
        for rel in [posixpath.basename(src)] + [unquote(u) for u in uris if not u.startswith('data:')]:
            member = posixpath.normpath(posixpath.join(base, safe(rel)))
            dst_rel = posixpath.relpath(member, folder)
            if member not in names:
                # the sci-fi pack's sub-folder glTFs name their maps beside them, but the maps sit once in the folder
                alt = folder + '/' + posixpath.basename(member)
                if alt not in names:
                    print('  missing', member)
                    continue
                member = alt
            dst = os.path.join(out, *safe(dst_rel).split('/'))
            if dst in done:
                continue
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with z.open(member) as fi, open(dst, 'wb') as fo:
                data = fi.read()
                fo.write(data)
            total += len(data)
            done.add(dst)
    print('%d files, %.1f MB into %s' % (len(done), total / 2**20, out))


if __name__ == '__main__':
    main()
