#!/usr/bin/env python3
"""tools/kit_status.py: where each kit stands against its registry (ASSET-PACK-QUALITY-PLAN.md, idea 14).

  python tools/kit_status.py [--root=<checkout>]           one line a kit
  python tools/kit_status.py <kit> [--root=<checkout>]     that kit piece by piece: its brief, class, budget and counts

A kit's registry is its entry in kits/kits-manifest.json (each piece's brief is its `name`, with its size and types) and
its pieces' ceilings in kits/piece-budgets.json. Against it this sets what the export wrote (`<kit>.glb.json`, as
tools/glb_manifest.py measures it):

  missing       registered, not exported          unregistered  exported, not in the registry
  over class    pieces with an entry past their class's ceiling (kits/piece-budgets.json)
  pivots        the kit's faults in tools/check_pivots_baseline.json (in dm)
  read-back     the kit's findings in tools/glb_readback_baseline.json

It writes nothing and fails nothing: the checks that fail are check_piece_budgets, check_pivots and glb_readback.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import check_piece_budgets as budgets_mod  # noqa: E402
import glb_manifest  # noqa: E402


def baseline(name):
    p = os.path.join(HERE, name + '_baseline.json')
    if not os.path.isfile(p):
        return {}
    with open(p, encoding='utf-8') as fh:
        return json.load(fh)


def per_kit(base, prefix_of):
    out = {}
    for k, n in base.items():
        kid = prefix_of(k)
        if kid:
            out[kid] = out.get(kid, 0) + n
    return out


def kit_row(kid, glb_path, man_kit, budgets):
    with open(glb_path + '.json', encoding='utf-8') as fh:
        meta = json.load(fh)
    pc = meta.get('pieces') or glb_manifest.piece_counts(((man_kit or {}).get('pieces') or {}).keys(),
                                                         glb_manifest.written_keys(meta))
    ent = budgets.get('pieces') or {}
    over = sum(1 for k in ent if k.startswith(kid + '/'))
    return pc, over


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    roots = [a[7:] for a in argv if a.startswith('--root=')]
    root = roots[-1] if roots else ROOT
    kdir = os.path.join(root, 'godot', 'data', 'kits')
    kits = [a for a in argv if not a.startswith('--')]
    man = glb_manifest.load_manifest(root)
    budgets = budgets_mod.load_budgets()
    piv = per_kit(baseline('check_pivots'), lambda k: k.split('/')[1] if k.startswith('kits/') else None)
    rb = per_kit(baseline('glb_readback'), lambda k: k.split(':')[0][5:] if k.startswith('kits/') else None)
    if len(kits) == 1:
        return detail(kits[0], kdir, man.get(kits[0]), budgets, piv.get(kits[0], 0), rb.get(kits[0], 0))
    ids = sorted(set(man) | set(f[:-4] for f in os.listdir(kdir) if f.endswith('.glb')) if os.path.isdir(kdir) else man)
    print('%-24s %6s %6s %7s %7s %6s %8s %9s' % ('KIT', 'REG', 'WRITE', 'MISSING', 'UNREG', 'OVER', 'PIVOT dm', 'READ-BACK'))
    tot = [0] * 7
    for kid in ids:
        p = os.path.join(kdir, kid + '.glb')
        if not os.path.isfile(p + '.json'):
            reg = len((man.get(kid) or {}).get('pieces') or {})
            print('%-24s %6d %6s %7s %7s %6s %8s %9s' % (kid, reg, '-', 'not exported', '', '', '', ''))
            tot[0] += reg
            continue
        pc, over = kit_row(kid, p, man.get(kid), budgets)
        row = [pc['registered'], pc['written'], len(pc['missing']), len(pc['unregistered']), over, piv.get(kid, 0), rb.get(kid, 0)]
        tot = [a + b for a, b in zip(tot, row)]
        print('%-24s %6d %6d %7d %7d %6d %8d %9d%s' % tuple([kid] + row + [' (partial export)' if pc.get('partial') else '']))
    print('%-24s %6d %6d %7d %7d %6d %8d %9d' % tuple(['all'] + tot))
    return 0


def detail(kid, kdir, man_kit, budgets, piv, rb):
    p = os.path.join(kdir, kid + '.glb')
    reg = (man_kit or {}).get('pieces') or {}
    if not os.path.isfile(p + '.json'):
        print('%s: %d registered, not exported (python tools/kit_pack.py --export-glb %s)' % (kid, len(reg), kid))
        return 0
    pieces = budgets_mod.kit_pieces(p, man_kit)
    pc, over = kit_row(kid, p, man_kit, budgets)
    classes = budgets.get('classes') or {}
    ent = budgets.get('pieces') or {}
    print('%s: %d registered, %d written, %d missing, %d unregistered, %d over class; pivots %d dm, read-back %d' % (
        kid, pc['registered'], pc['written'], len(pc['missing']), len(pc['unregistered']), over, piv, rb))
    print('  %-34s %-9s %15s %10s  %s' % ('PIECE', 'CLASS', 'TRIS / CEILING', 'MATERIALS', 'BRIEF'))
    for key in sorted(set(reg) | set(k.split('~')[0] for k in pieces) | set(pieces)):
        q = pieces.get(key)
        spec = reg.get(key.split('~')[0]) or {}
        brief = '%s (%.0f x %.0f x %.0f m)' % (spec.get('name'), spec.get('w', 0), spec.get('d', 0), spec.get('h', 0)) if spec else '(not registered)'
        if not q:
            if key in reg and not any(k.split('~')[0] == key for k in pieces):
                print('  %-34s %-9s %15s %10s  %s' % (key, budgets_mod.klass(key, spec), 'missing', '', brief))
            continue
        e = ent.get('%s/%s' % (kid, key)) or {}
        c = classes.get(q['class']) or {}
        print('  %-34s %-9s %15s %10s  %s' % (
            key, q['class'], '%d / %d%s' % (q['tris'], e.get('tris', c.get('tris', 0)), '*' if 'tris' in e else ''),
            '%d / %d%s' % (q['materials'], e.get('materials', c.get('materials', 0)), '*' if 'materials' in e else ''), brief))
    print('  (* an entry in kits/piece-budgets.json allows the piece past its class)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
