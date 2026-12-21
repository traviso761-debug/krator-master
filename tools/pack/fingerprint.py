#!/usr/bin/env python3
"""tools/pack/fingerprint.py: a pack's private fingerprint registry, and the matcher that reads a suspect file against it.

  python tools/pack/fingerprint.py match <suspect.glb or folder> [--pack cargo] [--all]
  python tools/pack/fingerprint.py show <file.glb>

tools/pack/export.py writes packs/<pack>/fingerprints-<version>.json at every export: one record a shipped file. The
registry stays in the repo and is never shipped; its date is its commit's. It is evidence that a file found elsewhere
is ours, not a lock: it stops nobody, and it cannot say whether whoever has the file bought the pack.

A record holds two kinds of mark.

  exact     sha1 of the file, of each mesh's vertex positions and of each image: they prove a byte-for-byte copy.
  shape     what survives renaming, re-export, a uniform rescale, a turn by right angles, a mirror, reordered or split
            vertices: the triangle count, the count of distinct vertex positions, the sorted ratios of the bounding
            box, the surface area over the box diagonal squared, and a 12-bin histogram of edge lengths over the
            diagonal. They do NOT survive a decimation, a remesh, a non-uniform scale, a free turn, or the mesh joined
            to another.
  picture   a 64-bit difference hash of each image (Pillow): it survives a resize and a recompression, not a
            repaint or a crop. A flat image has no hash worth the name and is marked so.

A match on shape alone is only claimed for a mesh of 100 triangles or more: every plain box matches every other.
"""
import argparse
import hashlib
import io
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import glb  # noqa: E402

BINS = 12
MIN_TRIS = 100
SHAPE_NEAR = 0.06
HASH_NEAR = 6


def _edge_bin(length_over_diag):
    """Twelve bins, a factor of two each, the top one holding edges over half the diagonal."""
    if length_over_diag <= 0:
        return 0
    b = BINS - 1 + int(math.floor(math.log(length_over_diag, 2))) + 1
    return max(0, min(BINS - 1, b))


def mesh_print(js, binc, mesh_index):
    """One glTF mesh's marks, in its own space. None when it has no triangles."""
    pos_all = []
    tri = []
    h = hashlib.sha1()
    for p in js['meshes'][mesh_index]['primitives']:
        if p.get('mode', 4) != 4 or 'POSITION' not in p['attributes']:
            continue
        pos = glb.read_accessor(js, binc, p['attributes']['POSITION'])
        if pos is None:
            continue
        h.update(pos.tobytes())
        base = len(pos_all) // 3
        pos_all.extend(pos)
        n = len(pos) // 3
        idx = glb.read_accessor(js, binc, p['indices']) if 'indices' in p else range(n - n % 3)
        if idx is None:
            continue
        for t in range(0, len(idx) - len(idx) % 3, 3):
            a, b, c = idx[t], idx[t + 1], idx[t + 2]
            if a < n and b < n and c < n:
                tri.append((base + a, base + b, base + c))
    if not tri:
        return None
    lo = [min(pos_all[k::3]) for k in range(3)]
    hi = [max(pos_all[k::3]) for k in range(3)]
    ext = sorted((hi[k] - lo[k] for k in range(3)), reverse=True)
    diag = math.sqrt(sum(e * e for e in ext))
    if diag <= 0:
        return None
    q = 20000.0 / diag
    welded = set()
    for i in range(0, len(pos_all), 3):
        welded.add((round((pos_all[i] - lo[0]) * q), round((pos_all[i + 1] - lo[1]) * q), round((pos_all[i + 2] - lo[2]) * q)))
    bins = [0] * BINS
    area = 0.0
    for a, b, c in tri:
        ax, ay, az = pos_all[a * 3], pos_all[a * 3 + 1], pos_all[a * 3 + 2]
        bx, by, bz = pos_all[b * 3], pos_all[b * 3 + 1], pos_all[b * 3 + 2]
        cx, cy, cz = pos_all[c * 3], pos_all[c * 3 + 1], pos_all[c * 3 + 2]
        ux, uy, uz = bx - ax, by - ay, bz - az
        vx, vy, vz = cx - ax, cy - ay, cz - az
        wx, wy, wz = cx - bx, cy - by, cz - bz
        for ex, ey, ez in ((ux, uy, uz), (vx, vy, vz), (wx, wy, wz)):
            bins[_edge_bin(math.sqrt(ex * ex + ey * ey + ez * ez) / diag)] += 1
        nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
        area += 0.5 * math.sqrt(nx * nx + ny * ny + nz * nz)
    total = float(sum(bins))
    return {
        'tris': len(tri), 'verts': len(pos_all) // 3, 'positions': len(welded),
        'ratios': [round(ext[1] / ext[0], 4), round(ext[2] / ext[0], 4)],
        'area': round(area / (diag * diag), 5),
        'edges': [round(b / total, 4) for b in bins],
        'pos_sha1': h.hexdigest(),
    }


def dhash(data):
    """(hex hash, flat) of an image's bytes: 8 rows of 8 left-greater-than-right bits. (None, True) without Pillow or
    for bytes Pillow cannot read."""
    try:
        from PIL import Image
    except ImportError:
        return None, True
    try:
        im = Image.open(io.BytesIO(data)).convert('L').resize((9, 8), Image.LANCZOS)
    except Exception:
        return None, True
    px = list(im.tobytes())
    bits = 0
    for r in range(8):
        for c in range(8):
            bits = (bits << 1) | (1 if px[r * 9 + c] > px[r * 9 + c + 1] else 0)
    spread = max(px) - min(px)
    return '%016x' % bits, spread < 8


def file_print(path):
    """A GLB's record: the file, each mesh, each image."""
    js, binc = glb.load(path)
    with open(path, 'rb') as f:
        sha = hashlib.sha1(f.read()).hexdigest()
    meshes = []
    for mi in range(len(js.get('meshes', []))):
        m = mesh_print(js, binc, mi)
        if m:
            meshes.append(m)
    images = []
    for i, im in enumerate(js.get('images', [])):
        d = glb.image_bytes(js, binc, i)
        if not d:
            continue
        _, w, h = glb.image_info(d)
        hx, flat = dhash(d)
        rec = {'sha1': hashlib.sha1(d).hexdigest(), 'px': [w, h]}
        if hx is not None:
            rec['dhash'] = hx
            if flat:
                rec['flat'] = True
        images.append(rec)
    return {'sha1': sha, 'meshes': meshes, 'images': images}


def registry_path(pack, version):
    return os.path.join(ROOT, 'packs', pack, 'fingerprints-%s.json' % version)


def write_registry(pack, version, title, dest, records):
    """records: [(file id, relative path under dest)], in the manifest's order. Returns (path, files, images hashed)."""
    out = {'about': 'Private: the fingerprints of every file of this pack version (tools/pack/fingerprint.py). Kept in '
                    'the repo, never shipped. The commit that adds it dates it.',
           'pack': pack, 'title': title, 'version': version, 'files': {}}
    hashed = 0
    for file_id, rel in records:
        rec = file_print(os.path.join(dest, rel))
        hashed += sum(1 for im in rec['images'] if 'dhash' in im)
        out['files'][file_id] = rec
    path = registry_path(pack, version)
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write('{\n')
        for k in ('about', 'pack', 'title', 'version'):
            f.write(' %s: %s,\n' % (json.dumps(k), json.dumps(out[k], ensure_ascii=False)))
        f.write(' "files": {\n')
        ids = list(out['files'])
        for n, fid in enumerate(ids):
            f.write('  %s: %s%s\n' % (json.dumps(fid), json.dumps(out['files'][fid], separators=(',', ':')),
                                      ',' if n < len(ids) - 1 else ''))
        f.write(' }\n}\n')
    return path, len(ids), hashed


def load_registries(pack=None):
    regs = []
    base = os.path.join(ROOT, 'packs')
    for name in sorted(os.listdir(base)) if os.path.isdir(base) else []:
        if pack and name != pack:
            continue
        d = os.path.join(base, name)
        for fn in sorted(os.listdir(d)) if os.path.isdir(d) else []:
            if fn.startswith('fingerprints-') and fn.endswith('.json'):
                with open(os.path.join(d, fn), encoding='utf-8') as f:
                    regs.append(json.load(f))
    return regs


def shape_distance(a, b):
    """0 for the same shape marks. The sum of what moved: box ratios, the area's share, the edge histogram."""
    d = abs(a['ratios'][0] - b['ratios'][0]) + abs(a['ratios'][1] - b['ratios'][1])
    d += abs(a['area'] - b['area']) / max(a['area'], b['area'], 1e-9)
    d += sum(abs(x - y) for x, y in zip(a['edges'], b['edges']))
    return d


def hamming(a, b):
    return bin(int(a, 16) ^ int(b, 16)).count('1')


def match_file(path, regs):
    """Findings for one suspect GLB: [(kind, strength, text)], strongest first. kind: file, vertices, shape, image,
    picture."""
    rec = file_print(path)
    found = []
    for reg in regs:
        label = '%s %s' % (reg['pack'], reg['version'])
        for fid, ours in reg['files'].items():
            if ours['sha1'] == rec['sha1']:
                found.append(('file', 4, 'the whole file is %s of %s, byte for byte' % (fid, label)))
                continue
            for m in rec['meshes']:
                for om in ours['meshes']:
                    if m['pos_sha1'] == om['pos_sha1']:
                        found.append(('vertices', 3, 'a mesh has the vertex data of %s (%s), byte for byte, %d triangles'
                                      % (fid, label, om['tris'])))
                    elif om['tris'] >= MIN_TRIS and abs(m['tris'] - om['tris']) <= 0.01 * om['tris'] \
                            and abs(m['positions'] - om['positions']) <= 0.02 * om['positions']:
                        d = shape_distance(m, om)
                        if d <= SHAPE_NEAR:
                            found.append(('shape', 2, 'a mesh has the shape of %s (%s): %d triangles against %d, %d '
                                          'distinct positions against %d, distance %.4f' % (
                                              fid, label, m['tris'], om['tris'], m['positions'], om['positions'], d)))
            for im in rec['images']:
                for oi in ours['images']:
                    if im['sha1'] == oi['sha1']:
                        found.append(('image', 3, 'an image is one of %s\'s (%s), byte for byte' % (fid, label)))
                    elif 'dhash' in im and 'dhash' in oi and not im.get('flat') and not oi.get('flat'):
                        hd = hamming(im['dhash'], oi['dhash'])
                        if hd <= HASH_NEAR:
                            found.append(('picture', 1, 'an image looks like one of %s\'s (%s): %d of 64 bits apart'
                                          % (fid, label, hd)))
    found.sort(key=lambda f: (-f[1], f[2]))
    return rec, found


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('verb', choices=('match', 'show'))
    ap.add_argument('path')
    ap.add_argument('--pack')
    ap.add_argument('--all', action='store_true', help='every finding, not the strongest eight a file')
    a = ap.parse_args()
    if a.verb == 'show':
        print(json.dumps(file_print(a.path), indent=1))
        return 0
    regs = load_registries(a.pack)
    if not regs:
        print('fingerprint: no registry under packs/ (export a pack first)')
        return 2
    paths = []
    if os.path.isdir(a.path):
        for dp, _, fns in os.walk(a.path):
            paths += [os.path.join(dp, fn) for fn in fns if fn.lower().endswith('.glb')]
    else:
        paths.append(a.path)
    hits = 0
    for p in sorted(paths):
        try:
            rec, found = match_file(p, regs)
        except Exception as e:
            print('%s: could not be read (%s)' % (os.path.basename(p), e))
            continue
        simple = [m for m in rec['meshes'] if m['tris'] < MIN_TRIS]
        if not found:
            print('%s: no match%s' % (os.path.basename(p), (' (%d of its %d meshes are under %d triangles: too plain to '
                                                            'tell by shape)' % (len(simple), len(rec['meshes']), MIN_TRIS))
                                      if simple else ''))
            continue
        hits += 1
        print('%s: %d findings' % (os.path.basename(p), len(found)))
        for kind, _, text in (found if a.all else found[:8]):
            print('  %-8s %s' % (kind, text))
    print('fingerprint: %d files read against %d registries (%d files of ours), %d with a match' % (
        len(paths), len(regs), sum(len(r['files']) for r in regs), hits))
    return 0


if __name__ == '__main__':
    sys.exit(main())
