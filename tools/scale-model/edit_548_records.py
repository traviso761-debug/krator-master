#!/usr/bin/env python3
"""Scale model 5.1, edit 48 (2026-12-03, records only, key 5.1e48): the south and east march forts with the west one.

Asked by the Xanadu sphere master (the owner's D8 follow-up): bring the Sultanate's three march forts (core/simulation
LIZARDMEN-CENSUS.md 5.3: 818,1531 / 843,1546 / 853,1540) inside the Xanadu Sultanate and into a region with a road from
Erehwon, as edit 47 did for the west fort; the Lizardmen's frontier posts stay on their side (South-Rim Muster 820,1546,
Gold-Lode Watch 856,1624, Tuatara 818,1554).

- The south watch fort (smarchs0001, 843,1546) stood inside the Lizardmen's polygon. One shared vertex, 840,1551, goes
  into both borders: the Sultanate's edge 837,1537 -> 885,1556 and the Lizardmen's 882,1553 -> 751,1516. The fort is
  then 4 px inside the Sultanate and 5 px north of the Lizardmen's border; the Muster (3 px inside theirs), Tuatara and
  Gold-Lode Watch stay theirs. The script refuses to write if any of that fails.
- The east fort is the Beacon (sbeacon00001, 853,1540, the refurbished Ancient beacon: xan-tune.js march.e), already
  inside the Sultanate.
- openworld/SITES.json: both join xanadu-lake-shore's sites, each with a corridor from Erehwon.

    python tools/scale-model/edit_548_records.py [--dry]
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(HERE, 'model', 'src')
KEY = '5.1e48'
DATE = '2026-12-03'
V = [840, 1551]
CUTS = [('rmufcgvtxatfx', [837, 1537], [885, 1556], 'the south watch fort (843,1546) inside'),
        ('rmufwmqdl9qjf', [882, 1553], [751, 1516], 'the south watch fort (843,1546) outside, the South-Rim Muster (820,1546) kept')]
INSIDE_XAN = [(818, 1531), (843, 1546), (853, 1540), (841, 1507.9)]
INSIDE_LIZ = [(820, 1546), (856, 1624), (818, 1554)]
ROWS = {
    'smarchs0001': {'name': 'The south watch fort', 'type': 'fort', 'region': 'xanadu-lake-shore', 'reach_km': 2,
                    'culture': 'xanadu', 'page': None, 'state': 'planned',
                    'notes': ('The Sultan\'s south watch fort of the Marches (core/region/data/xan-tune.js march.s; 10 musketeers), '
                              'on the scarp at 843,1546 where it sees the Beacon\'s lamp and Tuatara. Inside the Sultanate and in '
                              'the lake-shore region from scale model 5.1 edit 48 (2026-12-03), with a corridor from Erehwon.')},
    'sbeacon00001': {'name': 'The Beacon (the east march fort)', 'type': 'outpost', 'region': 'xanadu-lake-shore', 'reach_km': 3,
                     'culture': 'xanadu', 'page': 'settlements/beacon', 'state': 'built',
                     'notes': ('The beacon fort over the Rift: the refurbished Ancient beacon, kept by the Yellow Monastery '
                               '(xan-tune.js march.e; settlements/beacon). In the lake-shore region from scale model 5.1 edit 48 '
                               '(2026-12-03), with a corridor from Erehwon.')},
}


def decode_at(txt, prefix):
    i = txt.index(prefix) + len(prefix)
    v, j = json.JSONDecoder().raw_decode(txt, i)
    return i, j, v


def main():
    from matplotlib.path import Path
    dry = '--dry' in sys.argv
    fr = os.path.join(SRC, '51-region-store.js')
    rt = open(fr, encoding='utf-8', newline='').read()
    assert ("regMerged.%s'" % KEY) not in rt, 'edit 48 has run already'
    i, j, regs = decode_at(rt, 'const defRegs = ')
    by = {r['id']: r for r in regs}
    for rid, a_, b_, why in CUTS:
        pts = by[rid]['points']
        a, b = pts.index(a_), pts.index(b_)
        assert (b - a) % len(pts) == 1, rid + ': the edge moved'
        pts.insert(a + 1, list(V))
        by[rid]['notes'] = ((by[rid].get('notes') or '') + (' ' if by[rid].get('notes') else '') +
                            'Edit 48 (2026-12-03): vertex 840,1551 added, %s.' % why)
    px, pl = Path(by['rmufcgvtxatfx']['points']), Path(by['rmufwmqdl9qjf']['points'])
    for p in INSIDE_XAN:
        assert px.contains_point(p) and not pl.contains_point(p), 'not the Sultanate\'s: %s' % (p,)
    for p in INSIDE_LIZ:
        assert pl.contains_point(p) and not px.contains_point(p), 'not the Lizardmen\'s: %s' % (p,)
    rt = rt[:i] + json.dumps(regs, ensure_ascii=False) + rt[j:]
    blk = ("      if(localStorage.getItem('krator.regMerged.%s')!=='1'){   /* %s: the Sultanate's and the Lizardmen's border round "
           "the south watch fort (edit 48, %s) */\n        [\"rmufcgvtxatfx\", \"rmufwmqdl9qjf\"].forEach(id=>{ const d=defMap.get(id); "
           "if(d) regions.set(id,d); });\n        localStorage.setItem('krator.regMerged.%s','1');\n        localSave();\n      }\n") % (
        KEY, KEY, DATE, KEY)
    k = rt.index('    }catch(e){}', rt.index("regMerged.5.1e47')!=='1'"))
    rt = rt[:k] + blk + rt[k:]
    fsites = os.path.join(ROOT, 'openworld', 'SITES.json')
    sj = open(fsites, encoding='utf-8', newline='').read()
    S = json.loads(sj)
    G = S['regions']['xanadu-lake-shore']
    old_sites = '"sites": %s' % json.dumps(G['sites'], ensure_ascii=False)
    old_corr = '"corridors": %s' % json.dumps(G['corridors'], ensure_ascii=False)
    assert sj.count(old_sites) == 1 and sj.count(old_corr) == 1, 'SITES.json layout'
    assert not any(s in G['sites'] or s in S['sites'] for s in ROWS)
    sj = sj.replace(old_sites, '"sites": %s' % json.dumps(G['sites'] + list(ROWS), ensure_ascii=False))
    sj = sj.replace(old_corr, '"corridors": %s' % json.dumps(
        G['corridors'] + [{'from': 's57bkv9741', 'to': s, 'width_km': 10} for s in ROWS], ensure_ascii=False))
    anchor = '  "sxanwestroad01": '
    k = sj.index(anchor)
    sj = sj[:k] + ''.join('  "%s": %s,\n' % (s, json.dumps(r, ensure_ascii=False)) for s, r in ROWS.items()) + sj[k:]
    json.loads(sj)
    print('borders cut at', V, '; the forts and posts on their sides; SITES rows', list(ROWS))
    if dry:
        print('dry run: nothing written')
        return
    open(fr, 'w', encoding='utf-8', newline='').write(rt)
    open(fsites, 'w', encoding='utf-8', newline='').write(sj)
    print('written: 51-region-store.js, openworld/SITES.json')


if __name__ == '__main__':
    main()
