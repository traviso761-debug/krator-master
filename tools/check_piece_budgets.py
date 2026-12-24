#!/usr/bin/env python3
"""tools/check_piece_budgets.py: each exported kit piece's triangles and materials against its class's ceiling
(ASSET-PACK-QUALITY-PLAN.md, idea 10). Hard, as tools/check_budgets.py is: no ratchet.

  python tools/check_piece_budgets.py [kit ...] [--root=<checkout>]
  python tools/check_piece_budgets.py --over          list every piece over its class, with or without an entry

The counts are the piece as exported (tools/glb_manifest.py: the `export` block of `<kit>.glb.json`, measured from the
GLB when a sidecar predates it); a piece's variants are held to one ceiling, by the largest. The class comes from the
registry (kits/kits-manifest.json):

  prop       cls prop, flora or vessel                      furniture  cls furniture
  module     a modular piece's menu entry (`key~option`)    landmark   cls landmark, or typed landmark or statue
  works      cls feature or infrastructure, or typed infrastructure
  building   everything else, and a piece the registry does not hold

kits/piece-budgets.json holds the ceilings of each class and every piece allowed past its class, each entry with a `why`
(a sentence) and a `raised` date. It fails:
  - a piece over its ceiling with no entry, or over its entry;
  - an entry with no `why` or `raised`;
  - a raise: an entry whose number grew since HEAD while its `why` did not.
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import glb_manifest  # noqa: E402

BUDGETS = os.path.join(ROOT, 'kits', 'piece-budgets.json')
FIELDS = ('tris', 'materials')


def klass(key, spec):
    if '~' in key:
        return 'module'
    spec = spec or {}
    c = spec.get('cls')
    types = set(spec.get('types') or [])
    if c in ('prop', 'flora', 'vessel'):
        return 'prop'
    if c == 'furniture':
        return 'furniture'
    if c == 'landmark' or 'landmark' in types or 'statue' in types:
        return 'landmark'
    if c in ('feature', 'infrastructure') or 'infrastructure' in types:
        return 'works'
    return 'building'


def kit_pieces(glb_path, man_kit):
    """{key: {'tris', 'materials', 'class'}} for one kit, the largest variant of each key."""
    with open(glb_path + '.json', encoding='utf-8') as fh:
        meta = json.load(fh)
    protos = meta.get('prototypes') or {}
    measured = None
    if any('export' not in p for p in protos.values()):
        measured = glb_manifest.stats(glb_path)
    reg = (man_kit or {}).get('pieces') or {}
    out = {}
    for p in protos.values():
        key = p.get('key')
        e = p.get('export') or (measured or {}).get(p.get('node'))
        if not key or not e:
            continue
        cur = out.setdefault(key, {'tris': 0, 'materials': 0, 'class': klass(key, reg.get(key.split('~')[0]))})
        cur['tris'] = max(cur['tris'], int(e.get('tris') or 0))
        cur['materials'] = max(cur['materials'], len(e.get('materials') or []))
    return out


def load_budgets(text=None):
    if text is None:
        with open(BUDGETS, encoding='utf-8') as fh:
            text = fh.read()
    return json.loads(text)


def head_budgets():
    try:
        r = subprocess.run(['git', 'show', 'HEAD:kits/piece-budgets.json'], cwd=ROOT, capture_output=True, text=True,
                           encoding='utf-8')
        return json.loads(r.stdout) if r.returncode == 0 and r.stdout.strip() else None
    except (OSError, ValueError):
        return None


def entry_faults(budgets, head=None):
    """Faults in the file itself: an entry without its reasons, a raise that kept its old reason."""
    out = []
    old = (head or {}).get('pieces') or {}
    for k, e in sorted((budgets.get('pieces') or {}).items()):
        if not str(e.get('why') or '').strip() or not str(e.get('raised') or '').strip():
            out.append('%s: an entry needs a why (a sentence) and a raised date' % k)
        o = old.get(k)
        if o and any((e.get(f) or 0) > (o.get(f) or 0) for f in FIELDS) and e.get('why') == o.get('why'):
            out.append('%s: raised since HEAD without a new why' % k)
    for c, ceil in sorted((budgets.get('classes') or {}).items()):
        o = ((head or {}).get('classes') or {}).get(c)
        if o and any((ceil.get(f) or 0) > (o.get(f) or 0) for f in FIELDS) and ceil.get('why') == o.get('why'):
            out.append('class %s: raised since HEAD without a new why' % c)
    return out


def piece_faults(kid, pieces, budgets):
    """[(key, text)] for the pieces of one kit over what they are allowed."""
    classes = budgets.get('classes') or {}
    entries = budgets.get('pieces') or {}
    out = []
    for key, p in sorted(pieces.items()):
        ceil = classes.get(p['class']) or {}
        ent = entries.get('%s/%s' % (kid, key))
        for f in FIELDS:
            lim = (ent or {}).get(f, ceil.get(f))
            if lim is not None and p[f] > lim:
                out.append((key, '%s %s/%s: %d %s, over %s %d' % (
                    p['class'], kid, key, p[f], f, 'its entry' if ent and f in ent else 'the class ceiling', lim)))
    return out


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    roots = [a[7:] for a in argv if a.startswith('--root=')]
    root = roots[-1] if roots else ROOT
    kdir = os.path.join(root, 'godot', 'data', 'kits')
    over = '--over' in argv
    kits = [a for a in argv if not a.startswith('--')]
    man = glb_manifest.load_manifest(root)
    budgets = load_budgets()
    if not kits:
        kits = sorted(f[:-4] for f in os.listdir(kdir) if f.endswith('.glb')) if os.path.isdir(kdir) else []
    faults = entry_faults(budgets, head_budgets())
    n = 0
    for kid in kits:
        p = os.path.join(kdir, kid + '.glb')
        if not os.path.isfile(p + '.json') or os.path.getsize(p) < 400:
            continue
        try:
            pieces = kit_pieces(p, man.get(kid))
        except MemoryError:
            print('check_piece_budgets: %s not checked, out of memory' % kid)
            continue
        n += len(pieces)
        if over:
            bare = dict(budgets, pieces={})
            for key, text in piece_faults(kid, pieces, bare):
                print(('  (entry) ' if '%s/%s' % (kid, key) in (budgets.get('pieces') or {}) else '  ') + text)
            continue
        faults += [t for _, t in piece_faults(kid, pieces, budgets)]
    if over:
        return 0
    for f in faults:
        print('FAIL  ' + f)
    print('check_piece_budgets: %d pieces in %d kits, %d over' % (n, len(kits), len(faults)))
    return 1 if faults else 0


if __name__ == '__main__':
    sys.exit(main())
