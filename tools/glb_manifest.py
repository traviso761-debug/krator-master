#!/usr/bin/env python3
"""tools/glb_manifest.py: each exported kit piece as the file holds it, written into the kit's `.glb.json` (ASSET-PACK-
QUALITY-PLAN.md, idea 2).

  python tools/glb_manifest.py [kit ...] [--root=<checkout>]    annotate these kits' sidecars (default every kit GLB)
  python tools/glb_manifest.py --print <kit>                     print a kit's piece table, writing nothing

`tools/kit_pack.py --export-glb` calls `annotate` after every export. It measures the written GLB (the JSON chunk only,
never the exporter's record of it) and adds, to each prototype of `<kit>.glb.json`:

  "export": {"tris": 936, "bounds": [[x0, y0, z0], [x1, y1, z1]], "lowY": 0.0,
             "materials": ["xanadu.stone", ...], "colliders": 0, "clips": []}

and, to the kit, the piece count against the registry (`kits/kits-manifest.json`):

  "pieces": {"registered": 12, "written": 11, "missing": ["key", ...], "unregistered": ["key", ...], "partial": false}

`partial` is true when the export was cut (`--pieces`, `--only`): `missing` then lists what that run left out on purpose.
Bounds are in the piece's own frame, from the accessors' corners moved by each node's matrix (as tools/check_pivots.py
reads them). Colliders are nodes Godot's importer turns into shapes by name (-col, -colonly, -convcol, -convcolonly,
-rigid). Clips are animations with a channel on a node of the piece. tools/check_piece_budgets.py and tools/kit_status.py
read the block; a sidecar written before it existed is measured on the fly by `stats`.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'pack'))
import glb  # noqa: E402
from check_pivots import PIECE, subtree_bounds  # noqa: E402

COLLIDER = re.compile(r'-(col|colonly|convcol|convcolonly|rigid)$')


def _subtree(js, i):
    out, stack = [], [i]
    while stack:
        n = stack.pop()
        out.append(n)
        stack.extend(js['nodes'][n].get('children', []))
    return out


def _tris(js, prim):
    mode = prim.get('mode', 4)
    if 'indices' in prim:
        n = js['accessors'][prim['indices']]['count']
    else:
        n = js['accessors'][prim['attributes']['POSITION']]['count']
    if mode == 4:
        return n // 3
    if mode in (5, 6):
        return max(0, n - 2)
    return 0


def piece_stats(js, i):
    """The export block for the piece at node i."""
    nodes = js['nodes']
    sub = _subtree(js, i)
    subset = set(sub)
    tris, mats, cols = 0, [], 0
    for n in sub:
        nd = nodes[n]
        if COLLIDER.search(nd.get('name', '')):
            cols += 1
        if 'mesh' in nd:
            for p in js['meshes'][nd['mesh']]['primitives']:
                tris += _tris(js, p)
                if 'material' in p:
                    nm = js.get('materials', [])[p['material']].get('name') or ('#%d' % p['material'])
                    if nm not in mats:
                        mats.append(nm)
    clips = [a.get('name') or ('#%d' % k) for k, a in enumerate(js.get('animations', []))
             if any(c.get('target', {}).get('node') in subset for c in a.get('channels', []))]
    b = subtree_bounds(js, i)
    r = lambda v: round(v, 3)
    return {'tris': tris,
            'bounds': [[r(v) for v in b[0]], [r(v) for v in b[1]]] if b else None,
            'lowY': r(b[0][1]) if b else None,
            'materials': mats, 'colliders': cols, 'clips': clips}


def stats(glb_path):
    """{prototype node name: export block} for every `<key>__v<n>` node of a kit GLB."""
    js = glb.load_json(glb_path)
    return {nd['name']: piece_stats(js, i) for i, nd in enumerate(js.get('nodes', []))
            if PIECE.match(nd.get('name', ''))}


def piece_counts(registered_keys, written_keys, partial=False):
    reg, wr = set(registered_keys), set(written_keys)
    return {'registered': len(reg), 'written': len(wr & reg),
            'missing': sorted(reg - wr), 'unregistered': sorted(wr - reg), 'partial': bool(partial)}


def written_keys(meta):
    return set((p.get('key') or '').split('~')[0] for p in (meta.get('prototypes') or {}).values() if p.get('key'))


def annotate(glb_path, manifest_kit, partial=False, write=True):
    """Add the export blocks and the piece counts to `<glb>.json`; returns the sidecar."""
    meta_path = glb_path + '.json'
    with open(meta_path, encoding='utf-8') as fh:
        meta = json.load(fh)
    st = stats(glb_path)
    for p in (meta.get('prototypes') or {}).values():
        if p.get('node') in st:
            p['export'] = st[p['node']]
    meta['pieces'] = piece_counts((manifest_kit or {}).get('pieces', {}).keys(), written_keys(meta), partial)
    if write:
        write_sidecar(meta_path, meta)
    return meta


def write_sidecar(path, doc):
    """Write a sidecar as a new file put in place of the old one: a git-ignored export may be a hard link every worktree
    shares, and writing through it would change every checkout's copy."""
    tmp = path + '.tmp'
    with open(tmp, 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(doc, fh, separators=(',', ':'), ensure_ascii=False, allow_nan=False)
    os.replace(tmp, path)


def load_manifest(root=ROOT):
    with open(os.path.join(root, 'kits', 'kits-manifest.json'), encoding='utf-8') as fh:
        return json.load(fh)['kits']


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    roots = [a[7:] for a in argv if a.startswith('--root=')]
    root = roots[-1] if roots else ROOT
    kdir = os.path.join(root, 'godot', 'data', 'kits')
    show = '--print' in argv
    kits = [a for a in argv if not a.startswith('--')]
    man = load_manifest(root)
    if not kits:
        kits = sorted(f[:-4] for f in os.listdir(kdir) if f.endswith('.glb'))
    n = 0
    for kid in kits:
        p = os.path.join(kdir, kid + '.glb')
        if not os.path.isfile(p + '.json') or os.path.getsize(p) < 400:
            continue
        try:
            meta = annotate(p, man.get(kid), write=not show)
        except MemoryError:
            print('glb_manifest: %s not read, out of memory' % kid)
            continue
        n += 1
        pc = meta['pieces']
        if show:
            print('%s: %d registered, %d written, %d missing, %d unregistered' % (
                kid, pc['registered'], pc['written'], len(pc['missing']), len(pc['unregistered'])))
            for k, pm in sorted((meta.get('prototypes') or {}).items()):
                e = pm.get('export') or {}
                print('  %-40s %8s tris %3d materials  low y %s' % (k, e.get('tris'), len(e.get('materials') or []), e.get('lowY')))
    if not show:
        print('glb_manifest: %d kit sidecars annotated in %s' % (n, os.path.relpath(kdir, ROOT).replace(os.sep, '/')))
    return 0


if __name__ == '__main__':
    sys.exit(main())
