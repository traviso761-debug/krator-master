#!/usr/bin/env python3
"""tools/check_pivots.py: each exported kit piece's pivot and footprint against kits/kits-manifest.json (ASSET-PACK-NOTES.md,
idea 3), ratcheted.

  python tools/check_pivots.py [kit ...]          every kit GLB in godot/data/kits (or these)
  python tools/check_pivots.py --list | --write-baseline

A piece is the node `<key>__v<n>` under the kit's root in `godot/data/kits/<kit>.glb` (what `tools/kit_pack.py
--export-glb` wrote). Its bounds are read from the file, in the piece's own frame, and held against the manifest's
`w` (x), `d` (z) and `h` (y):

  base      the lowest point at y = 0 (within 5 cm). A piece meant to reach below its floor (a pit, a cellar, a well, a
            footing dug in) declares how far in kits/below-floor.json: {"<kit>/<key>": {"depth_m": 2.5, "why": "..."}}
  centre    the footprint's middle on the origin (within 5% of w or d, and at least 10 cm)
  overhang  how far the piece reaches past w/2 or d/2 (more than 10 cm), in decimetres
  height    how far it rises over h (more than 10 cm), in decimetres

The count of a key is the size of the fault in decimetres (1 for centre), so a piece may not grow past its baseline; the
baseline is tools/check_pivots_baseline.json. Bounds come from the accessors' corners moved by each node's matrix, so a
turned part reads a little large: that errs towards a finding, never towards a miss.
"""
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'pack'))
import glb  # noqa: E402
import ratchet  # noqa: E402

NAME = 'check_pivots'
KITS_DIR = os.path.join(ROOT, 'godot', 'data', 'kits')
MANIFEST = os.path.join(ROOT, 'kits', 'kits-manifest.json')
DECLARED = os.path.join(ROOT, 'kits', 'below-floor.json')
PIECE = re.compile(r'^(.+)__v(\d+)$')
TOL_BASE = 0.05
TOL = 0.10


def subtree_bounds(js, i):
    """(lo, hi) of every mesh under node i, in node i's own frame; None when it draws nothing."""
    nodes = js['nodes']
    lo = [math.inf] * 3
    hi = [-math.inf] * 3
    ident = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
    stack = [(i, ident)]
    hit = False
    while stack:
        n, m = stack.pop()
        nd = nodes[n]
        if n != i:
            m = glb._mat_mul(m, glb.node_matrix(nd))
        if 'mesh' in nd:
            for p in js['meshes'][nd['mesh']]['primitives']:
                a = js['accessors'][p['attributes']['POSITION']]
                mn, mx = a.get('min'), a.get('max')
                if not mn or not mx:
                    continue
                for cx in (mn[0], mx[0]):
                    for cy in (mn[1], mx[1]):
                        for cz in (mn[2], mx[2]):
                            w = (m[0] * cx + m[1] * cy + m[2] * cz + m[3],
                                 m[4] * cx + m[5] * cy + m[6] * cz + m[7],
                                 m[8] * cx + m[9] * cy + m[10] * cz + m[11])
                            for k in range(3):
                                lo[k] = min(lo[k], w[k])
                                hi[k] = max(hi[k], w[k])
                            hit = True
        for c in nd.get('children', []):
            stack.append((c, m))
    return (lo, hi) if hit else None


def piece_faults(lo, hi, spec, depth=0.0):
    """[(rule, size in dm, text)] for one piece's bounds against its manifest entry."""
    out = []
    w, d, h = float(spec.get('w') or 0), float(spec.get('d') or 0), float(spec.get('h') or 0)
    if lo[1] < -depth - TOL_BASE:
        out.append(('base', math.ceil((-depth - lo[1]) * 10 - 1e-9),
                    'the lowest point is at y = %.2f%s' % (lo[1], (' (declared %.2f m below)' % depth) if depth else '')))
    elif lo[1] > TOL_BASE:
        out.append(('base', math.ceil(lo[1] * 10 - 1e-9), 'the piece floats: its lowest point is at y = %.2f' % lo[1]))
    cx, cz = (lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2
    if abs(cx) > max(TOL, 0.05 * w) or abs(cz) > max(TOL, 0.05 * d):
        out.append(('centre', 1, 'the footprint\'s middle is at x = %.2f, z = %.2f (w %.1f, d %.1f)' % (cx, cz, w, d)))
    if w > 0 and d > 0:
        over = max(-lo[0] - w / 2, hi[0] - w / 2, -lo[2] - d / 2, hi[2] - d / 2)
        if over > TOL:
            out.append(('overhang', math.ceil(over * 10 - 1e-9),
                        'reaches %.2f m past its %.1f x %.1f m footprint (x %.2f..%.2f, z %.2f..%.2f)' % (
                            over, w, d, lo[0], hi[0], lo[2], hi[2])))
    # h is the height over the floor: a declared footing under it does not count
    if h > 0 and hi[1] - max(lo[1], 0.0) > h + TOL:
        rise = hi[1] - max(lo[1], 0.0) - h
        out.append(('height', math.ceil(rise * 10 - 1e-9), 'rises %.2f m over its h %.1f m (top y = %.2f)' % (rise, h, hi[1])))
    return out


def kit_findings(kid, man, declared, kits_dir=None):
    path = os.path.join(kits_dir or KITS_DIR, kid + '.glb')
    js = glb.load_json(path)   # bounds come from the accessors' min and max: the binary chunk is not read
    pieces = man.get('pieces') or {}
    findings, detail = {}, {}
    seen = set()
    for i, nd in enumerate(js.get('nodes', [])):
        mm = PIECE.match(nd.get('name', ''))
        if not mm or mm.group(2) != '0':
            continue   # variant 0 stands for the piece: the manifest's w, d, h are the piece's, not each seed's
        key = mm.group(1)
        if key in seen:
            continue
        seen.add(key)
        spec = pieces.get(key.split('~')[0])
        if spec is None:
            continue
        b = subtree_bounds(js, i)
        if b is None:
            continue
        dec = declared.get('%s/%s' % (kid, key)) or declared.get('%s/%s' % (kid, key.split('~')[0])) or {}
        for rule, n, text in piece_faults(b[0], b[1], spec, float(dec.get('depth_m') or 0)):
            k = 'kits/%s/%s: %s' % (kid, key, rule)
            findings[k] = n
            detail[k] = [text]
    return findings, detail


def load_declared():
    if not os.path.isfile(DECLARED):
        return {}
    with open(DECLARED, encoding='utf-8') as fh:
        d = json.load(fh)
    return {k: v for k, v in d.items() if not k.startswith('_')}


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    roots = [a[7:] for a in argv if a.startswith('--root=')]   # another checkout's exports and manifest (the integration line's)
    root = roots[-1] if roots else ROOT
    kits_dir = os.path.join(root, 'godot', 'data', 'kits')
    flags = [a for a in argv if a.startswith('--') and not a.startswith('--root=')]
    kits = [a for a in argv if not a.startswith('--')]
    with open(os.path.join(root, 'kits', 'kits-manifest.json'), encoding='utf-8') as fh:
        man = json.load(fh)['kits']
    declared = load_declared()
    if not kits:
        kits = sorted(fn[:-4] for fn in os.listdir(kits_dir) if fn.endswith('.glb')) if os.path.isdir(kits_dir) else []
    findings, detail, done = {}, {}, []
    for kid in kits:
        p = os.path.join(kits_dir, kid + '.glb')
        if kid not in man or not os.path.isfile(p) or os.path.getsize(p) < 400:
            continue
        try:
            f, d = kit_findings(kid, man[kid], declared, kits_dir)
        except MemoryError:   # not checked, never a finding: its baseline keys are kept
            print('check_pivots: %s not checked, out of memory' % kid)
            continue
        findings.update(f)
        detail.update(d)
        done.append(kid)
    pres = set('kits/%s/' % k for k in done)
    print('check_pivots: %d kits read' % len(done))
    return ratchet.main(NAME, findings, flags, detail, what='fault (dm)',
                        scope=lambda k: k[:k.find('/', 5) + 1] in pres)


if __name__ == '__main__':
    sys.exit(main())
