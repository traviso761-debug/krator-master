#!/usr/bin/env python3
"""The house's books, to read while one builds the room they lie in.

    python3 godot/longsong/tools/book.py                 # every id, its title, pages and words
    python3 godot/longsong/tools/book.py chr. sil.log    # the text of one book, or of all whose id begins so
    python3 godot/longsong/tools/book.py --find chisel   # which books say a word, and where
"""
import io
import os
import re
import sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = ['ls_books_order.gd', 'ls_books_world.gd', 'ls_books_house.gd']
ENTRY = re.compile(r'^"([a-z]{3}\.[a-z_]+)": \{"title": "((?:[^"\\]|\\.)*)", "pages": \[(.*?)\],\n"note": "((?:[^"\\]|\\.)*)"\}', re.S | re.M)
PAGE = re.compile(r'"""(.*?)"""', re.S)


def books():
    out = []
    for f in FILES:
        t = io.open(os.path.join(HERE, f), encoding='utf-8').read()
        t = t[t.index('const BOOKS'):]
        for m in ENTRY.finditer(t):
            out.append((m.group(1), m.group(2).replace('\\"', '"'), [p.strip('\n') for p in PAGE.findall(m.group(3))], m.group(4).replace('\\"', '"'), f))
    return out


def main(a):
    b = books()
    if a and a[0] == '--find':
        w = ' '.join(a[1:]).lower()
        for i, title, pages, note, _f in b:
            for n, p in enumerate(pages + [note]):
                for ln in p.split('\n'):
                    if w in ln.lower():
                        k = ln.lower().index(w)
                        print('%s p.%s: %s' % (i, n + 1 if n < len(pages) else 'note', ln[max(0, k - 90):k + 110]))
        return
    if not a:
        for i, title, pages, _note, f in b:
            print('%-20s %-58s %2d pages %5d words  %s' % (i, title[:58], len(pages), sum(len(p.split()) for p in pages), f))
        return
    for i, title, pages, note, _f in b:
        if any(i == q or (q.endswith('.') and i.startswith(q)) for q in a):
            print('=' * 30, i, '|', title or '(no title)')
            for n, p in enumerate(pages):
                print('--- %d of %d' % (n + 1, len(pages)))
                print(p)
            print('--- note:', note, '\n')


if __name__ == '__main__':
    main(sys.argv[1:])
