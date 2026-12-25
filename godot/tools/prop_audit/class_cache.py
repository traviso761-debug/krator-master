#!/usr/bin/env python3
"""Write godot/.godot/global_script_class_cache.cfg from the sources, so a `--script` run finds the class names without a full
`--import` (which writes over 1 GB; the props under godot/data are .gdignored and read raw, so the audit needs no import).

  python godot/tools/prop_audit/class_cache.py          refuses to replace a cache an import wrote (--force does)
"""
import os
import re
import sys

G = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
OUT = os.path.join(G, '.godot', 'global_script_class_cache.cfg')
MARK = os.path.join(G, '.godot', 'prop_audit_cache')


def main():
    if os.path.exists(OUT) and not os.path.exists(MARK) and '--force' not in sys.argv:
        print('kept the imported cache'); return 0
    rows = []
    for d, ds, fs in os.walk(G):
        ds[:] = [x for x in ds if x != '.godot' and not os.path.exists(os.path.join(d, x, '.gdignore'))]
        for f in fs:
            if not f.endswith('.gd'):
                continue
            p = os.path.join(d, f)
            with open(p, encoding='utf-8', errors='replace') as fh:
                t = fh.read()
            m = re.search(r'^(?:@\w+(?:\([^)]*\))?\s+)*class_name\s+(\w+)(?:\s+extends\s+([\w."/:]+))?', t, re.M)
            if not m:
                continue
            e = m.group(2) or (re.search(r'^extends\s+([\w."/:]+)', t, re.M) or [None, 'RefCounted'])[1]
            rows.append((m.group(1), e.strip('"'), bool(re.search(r'^@tool', t, re.M)), bool(re.search(r'^@abstract', t, re.M)),
                         'res://' + os.path.relpath(p, G).replace(os.sep, '/')))
    rows.sort()
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    b = lambda v: 'true' if v else 'false'
    with open(OUT, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write('list=[' + ', '.join('{\n"base": &"%s",\n"class": &"%s",\n"icon": "",\n"is_abstract": %s,\n"is_tool": %s,\n'
                 '"language": &"GDScript",\n"path": "%s"\n}' % (e, c, b(a), b(tl), p) for c, e, tl, a, p in rows) + ']\n')
    open(MARK, 'w').close()
    print('%d classes' % len(rows)); return 0


sys.exit(main())
