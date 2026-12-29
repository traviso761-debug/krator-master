#!/usr/bin/env python3
"""Counts pages and words of the three book files, and looks for words the house does not use."""
import re, sys, pathlib
root = pathlib.Path('/home/user/krator-master/godot/longsong')
bad = re.compile(r"\b(player|click|quest|inventory|npc|spawn|level up|save game|the screen|kyrene|lizardmen are|you|your)\b", re.I)
tot = 0; n = 0
seen = {}
for f in ['ls_books_order.gd', 'ls_books_world.gd', 'ls_books_house.gd']:
    p = root / f
    if not p.exists():
        print('-- no', f); continue
    t = p.read_text(encoding='utf-8')
    body = t[t.index('const BOOKS'):]
    rows = re.findall(r'^"([a-z]{3}\.[a-z_]+)": \{"title": "((?:[^"\\]|\\.)*)", "pages": \[(.*?)\],\n"note": "((?:[^"\\]|\\.)*)"\}', body, re.S | re.M)
    print(f, len(rows), 'books')
    for i, title, pages, note in rows:
        pg = re.findall(r'"""(.*?)"""', pages, re.S)
        w = [len(x.split()) for x in pg]
        ln = [sum(max(1, -(-len(l) // 78)) for l in x.split('\n')) for x in pg]
        n += 1; tot += sum(w) + len(note.split())
        if i in seen: print('  TWICE', i)
        seen[i] = f
        flag = ''
        for k, x in enumerate(pg + [note]):
            for m in bad.finditer(x):
                s = x[max(0, m.start() - 30):m.end() + 30].replace('\n', ' ')
                flag += '\n      p%d  …%s…' % (k + 1, s)
        if '-v' in sys.argv or flag or max(w or [0]) > 175 or max(ln or [0]) > 30:
            print('  %-16s %-46s words %s lines %s%s' % (i, title[:46], w, ln, flag))
print(n, 'books', tot, 'words')
if '--ids' in sys.argv:
    z = (root / 'ZONES.md').read_text(encoding='utf-8')
    ids = set(re.findall(r'\b([a-z]{3}\.[a-z]+)\b', z[z.rfind('## '):]))
    print('named in ZONES and not written:', sorted(i for i in ids if i not in seen))
