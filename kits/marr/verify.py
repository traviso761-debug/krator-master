#!/usr/bin/env python3
"""Headless verification of the Marr kit sheet: the page is built on the Iziz Vernacular's (build.py), so its probe
(window._api), invariants and views are Iziz's, and settlements/iziz/verify.py runs it unchanged (on tools/harness.py).

    python3 verify.py dist/marr-kit.html --assert --views "Overview,Mixed street — middle — eye level" --out shots
    python3 verify.py dist/marr-halls.html --assert --views "Opening,The court and the drum"

The halls page (dist/marr-halls.html: the Order's chapterhouse, HM-11b) adds the halls' checks under --assert, in chapters-only
mode (kits/iziz-vernacular/hall_verify.py: hall-records, hall-layouts, chapterhouses), after Iziz's invariants: Iziz's verify
runs them only on a page named keepwell*, so here its ASSERT_JS is extended before its main block runs.
"""
import os, runpy, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
IZ = os.path.join(ROOT, 'settlements', 'iziz', 'verify.py')
sys.argv = [IZ] + [os.path.abspath(a) if a.endswith('.html') and os.path.exists(a) else a for a in sys.argv[1:]]
_page = next((os.path.basename(a) for a in sys.argv[1:] if a.endswith('.html')), '')
if not _page.startswith('marr-halls'):
    runpy.run_path(IZ, run_name='__main__')
else:
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
    import hall_verify
    with open(IZ, encoding='utf-8') as fh:
        _src = fh.read()
    _head, _sep, _tail = _src.partition('\nif __name__ == "__main__":')
    if not _sep:
        sys.exit('verify.py: settlements/iziz/verify.py has no main block to run')
    g = {'__name__': 'iziz_verify', '__file__': IZ}
    exec(compile(_head, IZ, 'exec'), g)
    g['ASSERT_JS'] = '()=>{const a=(%s)();return a.concat((%s)());}' % (g['ASSERT_JS'].strip(), hall_verify.hall_js('MRHALL', chapters=True).strip())
    exec(compile('if True:' + _tail, IZ, 'exec'), g)
