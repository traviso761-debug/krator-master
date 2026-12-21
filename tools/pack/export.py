#!/usr/bin/env python3
"""tools/pack/export.py: an asset pack's files from the game's own GLBs, by the pack's binding list.

  python tools/pack/export.py cargo --out <a folder outside the repo>
  python tools/pack/export.py cargo --status          # what the binding list covers, nothing written
  python tools/pack/export.py cargo --out <dir> --textures    # also the images as files, for FBX and Unity materials

Reads packs/<pack>/pieces.json (ASSET-PACK-PLANS.md section 1.2). For each bound source it writes one GLB under
<out>/<Folder>/Models/<category>/: the pack's name on the root, the mesh, the materials and the images; one root at the
origin; the sockets under one name each (the game's twins dropped); nothing the scene does not reach. The geometry and
the images are copied byte for byte. Then <out>/<Folder>/manifest.json (what each file is, measured from the file just
written), README.md and PIECES.md from that manifest, and <out>/report.json (source to output, with notes: the one file
that names Krator, never shipped). Last, the pack's private fingerprint registry, packs/<pack>/fingerprints-<version>.json
in the repo (tools/pack/fingerprint.py): what proves a file found elsewhere is one of these.

A source held in `hold`, or bound to nothing, is not exported. A name that still carries a word of
tools/pack/krator_words.txt after the renaming stops the export.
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
import finish  # noqa: E402
import fingerprint  # noqa: E402
import glb  # noqa: E402
import lfs  # noqa: E402
import words  # noqa: E402

GENERATOR = 'tools/pack/export.py'

# The game's socket names, and the one name each has in a pack. The plain names win where a file has both.
SOCKETS = {
    'Socket_Emblem': 'Socket_Emblem', 'Socket_Seal': 'Socket_Seal', 'Socket_Flourish': 'Socket_Flourish',
    'Socket_Emblem_Front': 'Socket_Emblem', 'Socket_Seal_Top': 'Socket_Seal', 'Socket_Flourish_Tie': 'Socket_Flourish',
    'Socket_ShippingTag': 'Socket_Tag', 'Socket_CultureSeal': 'Socket_Seal', 'Socket_TrimCloth': 'Socket_Trim',
}
SOCKET_USE = {
    'Socket_Emblem': 'a maker\'s or owner\'s mark on the front face',
    'Socket_Seal': 'a seal on the lid or the top',
    'Socket_Flourish': 'a ribbon, tie or tassel',
    'Socket_Tag': 'a shipping tag',
    'Socket_Trim': 'a cloth trim or cover',
}
SLOT_SUFFIX = {'baseColorTexture': 'albedo', 'metallicRoughnessTexture': 'orm', 'occlusionTexture': 'orm',
               'normalTexture': 'normal', 'emissiveTexture': 'emissive'}


class Stop(Exception):
    pass


def read_json(path):
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def write_json(path, data):
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(data, f, indent=1, ensure_ascii=False)
        f.write('\n')


def write_text(path, text):
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)


def r4(v):
    return [round(x, 4) for x in v]


def split_source(stem):
    """('silk_bolt_stack', 'piece1') from 'silk_bolt_stack__piece1'; (stem, None) for a whole prop."""
    if '__' in stem:
        base, var = stem.split('__', 1)
        return base, var
    return stem, None


def check_name(name, where):
    bad = words.bad(name)
    if bad:
        raise Stop('%s: the name "%s" still carries %s' % (where, name, ', '.join(sorted(set(bad)))))
    if not re.fullmatch(r'[A-Za-z][A-Za-z0-9_]*', name):
        raise Stop('%s: the name "%s" has a character outside A-Z, a-z, 0-9 and _' % (where, name))


def rebuild(js, file_id, notes):
    """The source scene as one root named for the pack: its mesh on the root (or parts under it), its sockets under
    one name each. Returns the edited JSON; the caller prunes it."""
    if js.get('animations') or js.get('skins'):
        raise Stop('%s: the source is animated or skinned; this exporter writes static props' % file_id)
    nodes = js['nodes']
    wm = glb.world_matrices(js)
    order = glb.reached_nodes(js)
    socks = [i for i in order if nodes[i].get('name', '').startswith('Socket_')]
    parts = [i for i in order if 'mesh' in nodes[i] and i not in socks]
    if not parts:
        raise Stop('%s: the source draws no mesh' % file_id)

    new_nodes = [{'name': file_id}]
    kids = []
    mesh_name = {}
    if len(parts) == 1 and glb.is_identity(wm[parts[0]], 1e-6):
        new_nodes[0]['mesh'] = nodes[parts[0]]['mesh']
        mesh_name[nodes[parts[0]]['mesh']] = file_id
    else:
        for k, i in enumerate(parts):
            n = {'name': '%s_part%d' % (file_id, k + 1), 'mesh': nodes[i]['mesh']}
            glb.set_transform(n, wm[i])
            mesh_name.setdefault(nodes[i]['mesh'], n['name'])
            kids.append(n)
        notes.append('%d mesh parts under the root' % len(parts))

    seen = {}
    plain = set(v for k, v in SOCKETS.items() if k == v)
    for i in sorted(socks, key=lambda i: (nodes[i]['name'] not in plain, order.index(i))):
        src = nodes[i]['name']
        canon = SOCKETS.get(src)
        if canon is None:
            notes.append('socket %s is not in the socket table: dropped' % words.strip(src))
            continue
        pos = [wm[i][3], wm[i][7], wm[i][11]]
        if canon in seen:
            d = max(abs(a - b) for a, b in zip(pos, seen[canon]))
            if d > 0.001:
                notes.append('%s had a twin %.0f mm away: the twin dropped' % (canon, d * 1000))
            continue
        seen[canon] = pos
        n = {'name': canon}
        glb.set_transform(n, wm[i])
        kids.append(n)

    if kids:
        new_nodes[0]['children'] = list(range(1, 1 + len(kids)))
    js['nodes'] = new_nodes + kids
    # The scene is not named as its root. Godot's glTF reader wraps the file in a scene root named for the glTF scene
    # (or for the file, when the scene has no name or is called Scene), with the file's root under it; a wrapper that
    # would share the prop's name is called file_id2 instead. Named apart, the wrapper is file_id_scene and the prop
    # file_id (measured on Godot 4.7.2 with four scene names, 2026-12-15).
    js['scenes'] = [{'name': file_id + '_scene', 'nodes': [0]}]
    js['scene'] = 0
    for k in ('animations', 'skins', 'cameras', 'extras'):
        js.pop(k, None)
    for mi, name in mesh_name.items():
        js['meshes'][mi]['name'] = name

    used = []
    for mi in mesh_name:
        for p in js['meshes'][mi]['primitives']:
            if 'material' in p and p['material'] not in used:
                used.append(p['material'])
    taken = set()
    img_name = {}
    for k, mi in enumerate(sorted(used)):
        mat = js['materials'][mi]
        base = words.strip(re.sub(r'^mat_', '', mat.get('name') or ''))
        if not base or base in ('material', 'mat'):
            base = 'part%d' % (k + 1)
        name = '%s_%s' % (file_id, base)
        while name in taken:
            name += '_b'
        taken.add(name)
        mat['name'] = name
        mat.pop('extras', None)
        for slot, info in glb.material_textures(mat):
            tex = js['textures'][info['index']]
            if 'source' in tex:
                img_name.setdefault(tex['source'], '%s_%s' % (name, SLOT_SUFFIX[slot]))
    for ti, tex in enumerate(js.get('textures', [])):
        if tex.get('source') in img_name:
            tex['name'] = img_name[tex['source']]
    for ii, name in img_name.items():
        js['images'][ii]['name'] = name
    js['asset'] = {'version': '2.0', 'generator': GENERATOR}
    return js


def measure(js, binc):
    """What a written file is, read from the file's own JSON."""
    lo, hi = glb.world_bounds(js)
    wm = glb.world_matrices(js)
    socks = []
    for i, n in enumerate(js['nodes']):
        if n.get('name', '').startswith('Socket_'):
            t, q, _ = glb.decompose(wm[i])
            socks.append({'name': n['name'], 'position': r4(t), 'rotation': r4(q)})
    img_bytes = 0
    px = 0
    for i in range(len(js.get('images', []))):
        d = glb.image_bytes(js, binc, i) or b''
        img_bytes += len(d)
        _, w, h = glb.image_info(d)
        px = max(px, w, h)
    return {
        'tris': glb.tri_count(js), 'verts': glb.vert_count(js),
        'size': r4([hi[k] - lo[k] for k in range(3)]),
        'bounds': {'min': r4(lo), 'max': r4(hi)},
        'collision': {'shape': 'box', 'center': r4([(lo[k] + hi[k]) / 2 for k in range(3)]),
                      'size': r4([hi[k] - lo[k] for k in range(3)])},
        'materials': [m['name'] for m in js.get('materials', [])],
        'textures': len(js.get('images', [])), 'texture_px': px, 'texture_bytes': img_bytes,
        'sockets': socks,
    }


def cargo_rule(rule, base_id, cfg, notes):
    """The game's cargo rule for a prop (godot/krator/CARGO.md), with the pack's names."""
    if rule is None:
        return None
    var = cfg['variants']

    def ref(name):
        b, v = split_source(name)
        if v is None:
            return base_id
        if v not in var:
            raise Stop('%s: the cargo rule names the variant "%s", which the binding list does not map' % (base_id, v))
        return '%s_%s' % (base_id, var[v])

    out = {'mode': rule.get('mode')}
    for k in ('holds_kg', 'holds_m3', 'floor'):
        if k in rule:
            out[k] = rule[k]
    if 'good' in rule:
        good = cfg.get('goods', {}).get(rule['good'], rule['good'])
        if words.bad(good):
            raise Stop('%s: the good "%s" needs a pack name in the binding list\'s goods' % (base_id, good))
        out['good'] = good
    if rule.get('mode') == 'stack':
        if rule.get('base'):
            out['base'] = ref(rule['base'])
        out['pieces'] = [ref(p) for p in rule.get('pieces', [])]
        out['piece_kg'] = rule.get('piece_kg', [])
        out['slots'] = [{'position': r4(s[:3]), 'yaw': round(s[3], 5), 'piece': int(s[4])} for s in rule.get('slots', [])]
    elif rule.get('mode') == 'storage':
        out['bin'] = ref(rule['bin'])
        out['heap'] = ref(rule['heap'])
    known = {'mode', 'holds_kg', 'holds_m3', 'floor', 'good', 'base', 'pieces', 'piece_kg', 'slots', 'bin', 'heap'}
    extra = sorted(set(rule) - known)
    if extra:
        notes.append('cargo rule keys not carried: %s' % ', '.join(extra))
    return out


def display(ident):
    return ident.replace('_', ' ').capitalize()


def plan(cfg):
    """(bound, held, unlisted, missing): every source GLB sorted into the binding list's three answers, and the
    bindings that have no source."""
    src_dir = os.path.join(ROOT, cfg['pack']['source'])
    stems = sorted(f[:-4] for f in os.listdir(src_dir) if f.endswith('.glb'))
    bound, held, unlisted = [], [], []
    for stem in stems:
        base, var = split_source(stem)
        if stem in cfg['hold'] or base in cfg['hold']:
            held.append(stem)
        elif base in cfg['pieces']:
            bound.append((stem, base, var))
        else:
            unlisted.append(stem)
    bases = set(split_source(s)[0] for s in stems)
    missing = sorted(set(cfg['pieces']) - bases)
    return bound, held, unlisted, missing


def guide(man, cfg):
    p = man['pack']
    lines = ['# %s' % p['title'], '',
             '%d props in %d files, %s triangles in all. Version %s.' % (
                 p['pieces'], p['files'], format(p['tris'], ','), p['version']), '',
             '## What is here', '',
             '| Category | Props | Files |', '|---|---|---|']
    for cid, c in man['categories'].items():
        lines.append('| %s (`Models/%s/`) | %d | %d |' % (c['title'], cid, c['pieces'], c['files']))
    lines += ['', '## Conventions', '',
              '- One unit is one metre. +Y is up, +Z is the front.',
              '- A prop stands on the origin: the lowest point at y = 0, the footprint centred on x and z. The parts of a'
              ' stack (below) are placed by the stack\'s own origin instead.',
              '- One GLB a prop, its textures inside it: base colour, normal, and one occlusion-roughness-metallic image a'
              ' material, at most %d px.' % p['texture_px'],
              '- The root node, the mesh and the file share the prop\'s id. Materials and images begin with it.',
              '- `manifest.json` lists every file with its size, triangles, materials, a collision box (centre and size,'
              ' in the prop\'s own space), its sockets and what it holds. `PIECES.md` is the same as a table.', '',
              '## Sockets', '',
              'Empty nodes under a prop\'s root, where your game can hang its own marks:', '']
    for name in sorted(man['sockets']):
        lines.append('- `%s` (%d props): %s.' % (name, man['sockets'][name], SOCKET_USE.get(name, 'an attachment point')))
    lines += ['', '## What a prop holds', '',
              'Each prop\'s `cargo` in the manifest says how it carries an amount:', '',
              '- `parcels` (%d props): the prop is one unit. It holds `holds_kg` kilograms, or `holds_m3` cubic metres of a'
              ' lighter good, whichever is less.' % man['modes'].get('parcels', 0),
              '- `stack` (%d props): a `base` and `pieces` laid at `slots` in fill order, each slot a position, a turn about'
              ' Y in radians and which piece; `piece_kg` is one piece\'s mass. Draw as many slots as the amount fills.' %
              man['modes'].get('stack', 0),
              '- `storage` (%d props): a `bin` and a `heap` inside it; the heap is scaled in height from `floor` to show'
              ' the fill, up to `holds_kg` or `holds_m3`.' % man['modes'].get('storage', 0),
              '', '%d props name the `good` they were made for; the rest take whatever fits.' % man['with_good'], '']
    return '\n'.join(lines)


def pieces_table(man):
    lines = ['# %s: every prop' % man['pack']['title'], '',
             '| Prop | Category | Size w x h x d (m) | Triangles | Holds | Parts |', '|---|---|---|---|---|---|']
    for pc in man['pieces']:
        s = pc['size']
        c = pc.get('cargo') or {}
        holds = ''
        if c.get('mode') == 'stack':
            holds = '%d slots' % len(c['slots'])
            if c.get('piece_kg'):
                holds += ', %.4g kg a piece' % c['piece_kg'][0]
        elif 'holds_kg' in c:
            holds = '%.4g kg, %.4g m3' % (c['holds_kg'], c.get('holds_m3', 0))
        if c.get('good'):
            holds += ' (%s)' % c['good']
        parts = ', '.join(v['variant'] for v in pc.get('variants', []))
        lines.append('| `%s` | %s | %.2f x %.2f x %.2f | %d | %s | %s |' % (
            pc['id'], pc['category'], s[0], s[1], s[2], pc['tris'], holds, parts))
    lines.append('')
    return '\n'.join(lines)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('pack')
    ap.add_argument('--out')
    ap.add_argument('--status', action='store_true')
    ap.add_argument('--textures', action='store_true')
    ap.add_argument('--no-fingerprints', action='store_true',
                    help='do not rewrite packs/<pack>/fingerprints-<version>.json (a trial export)')
    a = ap.parse_args()

    cfg = read_json(os.path.join(ROOT, 'packs', a.pack, 'pieces.json'))
    pk = cfg['pack']
    bound, held, unlisted, missing = plan(cfg)
    ids = {}
    for src, (pid, cat) in cfg['pieces'].items():
        check_name(pid, 'binding of %s' % src)
        if cat not in cfg['categories']:
            raise Stop('binding of %s: no category "%s"' % (src, cat))
        if pid in ids:
            raise Stop('the id "%s" is bound twice (%s, %s)' % (pid, ids[pid], src))
        ids[pid] = src
    print('%s: %d sources bound (%d props), %d held, %d unlisted, %d bindings without a source' % (
        a.pack, len(bound), len(set(b for _, b, _ in bound)), len(held), len(unlisted), len(missing)))
    for s in unlisted:
        print('  unlisted: %s' % s)
    for s in missing:
        print('  no source: %s' % s)
    if a.status:
        for s in held:
            print('  held: %s: %s' % (s, cfg['hold'].get(s) or cfg['hold'].get(split_source(s)[0])))
        return 1 if (unlisted or missing) else 0
    if unlisted or missing:
        raise Stop('bind or hold every source, and drop bindings without one, before exporting')
    if not a.out:
        raise Stop('--out <folder> is needed')
    out = os.path.abspath(a.out)
    if os.path.commonpath([out, ROOT]) == ROOT:
        raise Stop('a pack is written outside the repo (%s is inside it)' % out)
    dest = os.path.join(out, pk['folder'])
    if os.path.isdir(dest) and os.listdir(dest):
        mark = os.path.join(dest, 'manifest.json')
        if not (os.path.isfile(mark) and read_json(mark).get('generator') == GENERATOR):
            raise Stop('%s exists and was not written by this tool: not overwritten' % dest)
        shutil.rmtree(dest)
    os.makedirs(dest, exist_ok=True)
    # the folder is this tool's from the first file on: an export that stops half way can be run again
    write_json(os.path.join(dest, 'manifest.json'), {'generator': GENERATOR, 'unfinished': True})

    amounts = read_json(os.path.join(ROOT, pk['amounts']))['props'] if pk.get('amounts') else {}
    src_dir = os.path.join(ROOT, pk['source'])
    files = {}
    report = {'pack': a.pack, 'exported': {}, 'held': {}, 'notes': {}}
    for stem, base, var in bound:
        pid, cat = cfg['pieces'][base]
        if var is not None and var not in cfg['variants']:
            raise Stop('%s: the variant "%s" is not in the binding list\'s variants' % (stem, var))
        file_id = pid if var is None else '%s_%s' % (pid, cfg['variants'][var])
        check_name(file_id, stem)
        path = os.path.join(src_dir, stem + '.glb')
        # a pointer file is read from the repository's LFS store (tools/pack/lfs.py): no second copy in the worktree
        try:
            js, binc = glb.load(lfs.real(path))
        except lfs.Missing as e:
            raise Stop(str(e))
        notes = []
        js = rebuild(js, file_id, notes)
        js, binc = glb.prune(js, binc)
        # powers of two and tangents for other engines (tools/pack/finish.py); prune again for the views left behind
        binc = finish.pot_images(js, binc, cfg['pack']['budget']['texture_px'], notes)
        binc = finish.add_tangents(js, binc, notes)
        js, binc = glb.prune(js, binc)
        for kind in ('nodes', 'meshes', 'materials', 'textures', 'images'):
            for item in js.get(kind, []):
                check_name(item.get('name', ''), '%s %s' % (stem, kind))
        rel = 'Models/%s/%s.glb' % (cat, file_id)
        full = os.path.join(dest, rel)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        glb.save(full, js, binc)
        js2, binc2 = glb.load(full)
        rec = {'id': file_id, 'file': rel, 'bytes': os.path.getsize(full)}
        rec.update(measure(js2, binc2))
        with open(full, 'rb') as f:
            rec['sha1'] = hashlib.sha1(f.read()).hexdigest()
        if a.textures:
            for i, im in enumerate(js2.get('images', [])):
                d = glb.image_bytes(js2, binc2, i)
                kind = glb.image_info(d)[0]
                tp = os.path.join(dest, 'Textures', cat, '%s.%s' % (im['name'], 'png' if kind == 'png' else 'jpg'))
                os.makedirs(os.path.dirname(tp), exist_ok=True)
                with open(tp, 'wb') as f:
                    f.write(d)
        files[file_id] = (rec, pid, cat, var, base)
        report['exported'][stem] = rel
        if notes:
            report['notes'][stem] = notes
    for s in held:
        report['held'][s] = cfg['hold'].get(s) or cfg['hold'].get(split_source(s)[0])
    report['marks'] = {s: {'id': cfg['pieces'][s][0], 'mark': m} for s, m in cfg.get('marks', {}).items()
                       if s != 'about' and s in cfg['pieces'] and s not in cfg['hold']}

    pieces = []
    for file_id in sorted(files, key=lambda k: (files[k][2], k)):
        rec, pid, cat, var, base = files[file_id]
        if var is not None:
            continue
        pc = {'id': pid, 'name': display(pid), 'category': cat}
        pc.update(rec)
        vs = []
        for other in sorted(files):
            orec, opid, _, ovar, _ = files[other]
            if opid == pid and ovar is not None:
                v = {'variant': cfg['variants'][ovar]}
                v.update(orec)
                vs.append(v)
        if vs:
            pc['variants'] = vs
        notes = report['notes'].setdefault(base, [])
        cargo = cargo_rule(amounts.get(base), pid, cfg, notes)
        if not notes:
            del report['notes'][base]
        if cargo:
            for key in ('base', 'bin', 'heap'):
                if key in cargo and cargo[key] not in files:
                    raise Stop('%s: its cargo rule names %s, which was not exported' % (pid, cargo[key]))
            for ref in cargo.get('pieces', []):
                if ref not in files:
                    raise Stop('%s: its cargo rule names %s, which was not exported' % (pid, ref))
            pc['cargo'] = cargo
        pieces.append(pc)
    orphans = sorted(set(f[1] for f in files.values()) - set(p['id'] for p in pieces))
    if orphans:
        raise Stop('variants with no whole prop: %s' % ', '.join(orphans))

    cats = {}
    for cid, title in cfg['categories'].items():
        mine = [p for p in pieces if p['category'] == cid]
        if mine:
            cats[cid] = {'title': title, 'pieces': len(mine),
                         'files': sum(1 + len(p.get('variants', [])) for p in mine)}
    socks = {}
    modes = {}
    for p in pieces:
        for s in p['sockets']:
            socks[s['name']] = socks.get(s['name'], 0) + 1
        m = (p.get('cargo') or {}).get('mode')
        if m:
            modes[m] = modes.get(m, 0) + 1
    man = {
        'generator': GENERATOR,
        'pack': {'id': pk['id'], 'title': pk['title'], 'version': pk['version'], 'units': 'metre', 'up': '+Y',
                 'front': '+Z', 'pivot': pk['pivot'], 'pieces': len(pieces), 'files': len(files),
                 'tris': sum(f[0]['tris'] for f in files.values()),
                 'bytes': sum(f[0]['bytes'] for f in files.values()),
                 'texture_px': max(f[0]['texture_px'] for f in files.values())},
        'categories': cats, 'sockets': socks, 'modes': modes,
        'with_good': sum(1 for p in pieces if (p.get('cargo') or {}).get('good')),
        'pieces': pieces,
    }
    write_json(os.path.join(dest, 'manifest.json'), man)
    write_text(os.path.join(dest, 'README.md'), guide(man, cfg))
    write_text(os.path.join(dest, 'PIECES.md'), pieces_table(man))
    write_json(os.path.join(out, 'report.json'), report)
    print('wrote %d files (%d props, %.0f MB) to %s' % (len(files), len(pieces), man['pack']['bytes'] / 1e6, dest))
    if not a.no_fingerprints:
        order = []
        for pc in pieces:
            order.append((pc['id'], pc['file']))
            order += [(v['id'], v['file']) for v in pc.get('variants', [])]
        fp_path, n_files, n_hashed = fingerprint.write_registry(pk['id'], pk['version'], pk['title'], dest, order)
        print('fingerprints of %d files (%d images hashed%s): %s' % (
            n_files, n_hashed, '' if n_hashed else '; Pillow is missing, so no picture hashes',
            os.path.relpath(fp_path, ROOT).replace(os.sep, '/')))
    print('held %d; %d exported with a drawn mark to review; notes on %d sources: %s' % (
        len(held), len(report['marks']), len(report['notes']), os.path.join(out, 'report.json')))
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main())
    except Stop as e:
        print('export.py: %s' % e, file=sys.stderr)
        sys.exit(2)
