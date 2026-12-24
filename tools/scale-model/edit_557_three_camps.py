#!/usr/bin/env python3
"""Scale model 5.1, edit 57 (2026-12-23, records only, key 5.1e57): the last three built bandit camps, pinned.

The owner, 2026-12-23: "Pin all three", at the spots the map session proposed, because the recorded ones did not fit their plans:
BF-06's 1385,1110 is a mountainside at 5,425 m, BF-07 never had a spot (the scope's 1106,1442 is Stair's pin), and BF-14's
1290,898 was a guess about 500 m too high. The guards are edit 55's (edit_555_bandit_camps.faults). No raster changes.

    python tools/scale-model/edit_557_three_camps.py [--dry]
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import edit_555_bandit_camps as E55     # noqa: E402

KEY = '5.1e57'
DATE = '2026-12-23'
# the same columns as edit 55's CAMPS
CAMPS = [
    ('sbf06slot001', 'The Glass-Eaters\' slot', 'Glass-Eaters', 1382, 1128, 2281, 'kits/yuni/PLAN-GLASS-EATERS.md',
     'BF-06, under Cracked Davo. Bootleg naphtha stills in a side slot off a graben floor at the Stalker Gate\'s western mouth. '
     'The plan\'s 1385,1110 stood on a mountainside at 5,425 m; the owner moved it here.', {'in': 'Stalker Gate'}),
    ('sbf07launch1', 'The Launch (the Tin-Skulls)', 'Tin-Skulls', 1119, 1402, 392, 'kits/tin-skulls/PLAN.md',
     'BF-07, under Unit Zero-Nine. A crashed Launch arcology by an oasis on the Catch floor, east of the crossing and about 63 km '
     'off it.', {'in': 'The Catch'}),
    ('sbf14clutch1', 'The Clutch (the Ifrilen)', 'Ifrilen', 1289, 897, -1720, 'kits/eastern-abyssal/PLAN-IFRILEN.md',
     'BF-14, the Red Frills, under the Ostler. The lizard-riders\' hatchery camp on the dry foot of a rock spur by Tafidda\'s salt '
     'lake. The plan\'s guess was 1290,898, at -1,189 m; the owner moved it 2.8 km.', {'in': 'e abysss'}),
]


def record(c):
    r = E55.record(c)
    a = 'Scale model edit 55 (%s, %s).' % (E55.KEY, E55.DATE)
    assert r['notes'].endswith(a)
    r['notes'] = r['notes'][:-len(a)] + 'Scale model edit 57 (%s, %s).' % (KEY, DATE)
    return r


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    st = open(E55.SRC, encoding='utf-8', newline='').read()
    assert "'%s':" % KEY not in st, 'edit 57 has run already'
    pr = E55.probe.Probe()
    assert not {s['id'] for s in pr.pins} & {c[0] for c in CAMPS}, 'an id is taken'
    bad = {c[1]: E55.faults(c, pr) for c in CAMPS}
    assert not any(bad.values()), bad
    recs = [record(c) for c in CAMPS]
    head = 'const defSetts = '
    setts, j = json.JSONDecoder().raw_decode(st, st.index(head) + len(head))
    assert st[j - 1] == ']' and setts
    st = st[:j - 1] + ', ' + json.dumps(recs, ensure_ascii=False)[1:-1] + st[j - 1:]
    head = 'const SETT_ADDED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps(recs, ensure_ascii=False)) + st[k:]
    rep = {'edit': '5.1 edit 57: the last three built bandit camps pinned (%s)' % DATE, 'date': DATE, 'key': KEY, 'records_only': True,
           'pins': [dict(id=c[0], name=c[1], band=c[2], **{q: v for q, v in pr.at(c[3], c[4], 1).items() if q != 'c'}) for c in CAMPS]}
    for p in rep['pins']:
        print('%-32s %s %6d m  nearest %s %.1f km' % (p['name'], p['px'], p['ground_m'], p['near'][0]['name'], p['near'][0]['km']))
    if '--dry' in sys.argv:
        print('dry run: nothing written')
        return
    open(E55.SRC, 'w', encoding='utf-8', newline='').write(st)
    json.dump(rep, open(os.path.join(HERE, 'edit_557_three_camps.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('written: %d pins, %d on the map' % (len(recs), len(setts) + len(recs)))


if __name__ == '__main__':
    main()
