#!/usr/bin/env python3
"""Scale model 5.1, edit 47 (2026-12-03, records only, key 5.1e47): Grēt-Āil's pin, and the west watch fort inside the
Sultanate and in the lake-shore region. Asked by the Xanadu sphere master on the owner's D8 ("the scale model's current
pins win, after a sanity check"), after the check found:

1. Grēt-Āil had no settlement pin. It takes one at its seat, the Azure Dream's cove head on the long isle's south shore,
   845.075,1502.493 (settlements/azure-dream's `isle` site; Mount Abora, edit 46, rises behind it).
2. The west watch fort (smarchw0001, 818,1531) stood 2.2 km outside the Xanadu Sultanate's polygon and in no open-world
   region, so no road was cut to it. The polygon takes one vertex, 818,1535, on its edge 760,1508 -> 837,1537 (the
   smallest change: the fort about 8 km inside, the road in from Erehwon already inside, Tuatara at 818,1554 still out).
   openworld/SITES.json: the fort joins xanadu-lake-shore's sites with a corridor from Erehwon, so the next cut lays its road.

    python tools/scale-model/edit_547_records.py [--dry]
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(HERE, 'model', 'src')
KEY = '5.1e47'
DATE = '2026-12-03'
PIN = {'id': 'sgretail0001', 'name': 'Grēt-Āil', 'type': 'village', 'px': 845.075, 'py': 1502.493,
       'notes': ('The head monastery of the Order of the Azure Dream (Qiblai\'s blue monastery, about 300 monks) and its '
                 'three fishing villages (about 600), on Grēt-Āil, the long isle in the middle of Erehwon\'s lake '
                 '(LORE.md 6.13; settlements/azure-dream). The pin is the seat: the cove\'s head on the isle\'s south shore, '
                 'facing Erehwon 10 km across the water, where the isle page\'s origin stands; Mount Abora, the isle\'s '
                 'island cone (scale model 5.1 edit 46), rises behind it. Pinned by edit 47 (the owner, 2026-12-03, D8: '
                 'the model\'s pins win; the Xanadu sphere master asked for the seat as the pin).'),
       'createdAt': DATE + 'T00:00:00.000Z', 'polity': 'Xanadu Sultanate'}
POLY_ID = 'rmufcgvtxatfx'
EDGE = ([760, 1508], [837, 1537])
NEW_V = [818, 1535]
FORT = 'smarchw0001'


def decode_at(txt, prefix):
    i = txt.index(prefix) + len(prefix)
    v, j = json.JSONDecoder().raw_decode(txt, i)
    return i, j, v


def main():
    dry = '--dry' in sys.argv
    # 1. the pin
    fs = os.path.join(SRC, '60-settlements.js')
    st = open(fs, encoding='utf-8', newline='').read()
    assert ("'%s':" % KEY) not in st and PIN['id'] not in st, 'edit 47 has run already'
    i, j, setts = decode_at(st, 'const defSetts = ')
    setts.append(PIN)
    st = st[:i] + json.dumps(setts, ensure_ascii=False) + st[j:]
    head = 'const SETT_ADDED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps([PIN], ensure_ascii=False)) + st[k:]
    # 2. the polygon
    fr = os.path.join(SRC, '51-region-store.js')
    rt = open(fr, encoding='utf-8', newline='').read()
    i, j, regs = decode_at(rt, 'const defRegs = ')
    r = next(x for x in regs if x['id'] == POLY_ID)
    pts = r['points']
    a = pts.index(EDGE[0]); b = pts.index(EDGE[1])
    assert (b - a) % len(pts) == 1, 'the edge moved'
    pts.insert(a + 1, NEW_V)
    r['notes'] = ((r.get('notes') or '') + (' ' if r.get('notes') else '') +
                  'Edit 47 (2026-12-03): vertex 818,1535 added so the west watch fort (818,1531) stands inside, Tuatara (818,1554) outside.')
    rt = rt[:i] + json.dumps(regs, ensure_ascii=False) + rt[j:]
    blk = ("      if(localStorage.getItem('krator.regMerged.%s')!=='1'){   /* %s: the Sultanate's edge round the west watch fort "
           "(edit 47, %s) */\n        [\"%s\"].forEach(id=>{ const d=defMap.get(id); if(d) regions.set(id,d); });\n"
           "        localStorage.setItem('krator.regMerged.%s','1');\n        localSave();\n      }\n") % (KEY, KEY, DATE, POLY_ID, KEY)
    tail = '    }catch(e){}'
    k = rt.index(tail, rt.index("regMerged.5.1e43')!=='1'"))
    rt = rt[:k] + blk + rt[k:]
    # 3. SITES.json: the fort into the lake-shore region, a corridor from Erehwon
    fsites = os.path.join(ROOT, 'openworld', 'SITES.json')
    sj = open(fsites, encoding='utf-8', newline='').read()
    S = json.loads(sj)
    G = S['regions']['xanadu-lake-shore']
    assert FORT not in G['sites'] and FORT not in S['sites']
    old_sites = '"sites": %s' % json.dumps(G['sites'], ensure_ascii=False)
    old_corr = '"corridors": %s' % json.dumps(G['corridors'], ensure_ascii=False)
    assert sj.count(old_sites) == 1 and sj.count(old_corr) == 1, 'SITES.json layout'
    sj = sj.replace(old_sites, '"sites": %s' % json.dumps(G['sites'] + [FORT], ensure_ascii=False))
    sj = sj.replace(old_corr, '"corridors": %s' % json.dumps(G['corridors'] + [{'from': 's57bkv9741', 'to': FORT, 'width_km': 10}],
                                                            ensure_ascii=False))
    row = {'name': 'The west watch fort', 'type': 'fort', 'region': 'xanadu-lake-shore', 'reach_km': 2, 'culture': 'xanadu',
           'page': None, 'state': 'planned',
           'notes': ('The Sultan\'s west watch fort of the Marches (core/region/data/xan-tune.js march.w; 10 musketeers), on the '
                     'slope above the lake\'s west shore (289 m). In the lake-shore region from scale model 5.1 edit 47 '
                     '(2026-12-03), with a corridor from Erehwon, so its road is cut; the Sultanate\'s polygon takes it in.')}
    anchor = '  "sxanwestroad01": '
    k = sj.index(anchor)
    sj = sj[:k] + '  "%s": %s,\n' % (FORT, json.dumps(row, ensure_ascii=False)) + sj[k:]
    json.loads(sj)
    print('pin', PIN['id'], PIN['px'], PIN['py'])
    print('polygon', POLY_ID, 'vertex', NEW_V, 'after', EDGE[0])
    if dry:
        print('dry run: nothing written')
        return
    open(fs, 'w', encoding='utf-8', newline='').write(st)
    open(fr, 'w', encoding='utf-8', newline='').write(rt)
    open(fsites, 'w', encoding='utf-8', newline='').write(sj)
    print('written: 60-settlements.js, 51-region-store.js, openworld/SITES.json')


if __name__ == '__main__':
    main()
