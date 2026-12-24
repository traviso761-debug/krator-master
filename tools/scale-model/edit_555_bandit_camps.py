#!/usr/bin/env python3
"""Scale model 5.1, edit 55 (2026-12-23, records only, key 5.1e55): the bandit camps that are scoped and built, pinned.

The owner, 2026-12-23: "it can start by pinning the bandit camps that have been scoped and had their assets built".

Nine pins for eight camps (the Dust-Devils keep a summer and a winter one). Each is a main HQ of
core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md section 2 whose own camp pieces and HQ layout are in the repo, at the px its kit's
plan settled on. Where that differs from the scope's row or the sim's template, the plan's later px wins (BF-05, BF-08).
Type `outpost`: the map has no camp type, and sdevcamp0001 (the Rare Devisers' camp) and the Lake Reavers set the precedent.

Not pinned, their spot needs the owner: BF-06 Glass-Eaters, BF-07 Tin-Skulls, BF-14 Ifrilen. Not built: BF-01, BF-02, BF-03,
BF-09, BF-10, BF-15, BF-16, BF-17. MAP-LOG.md has the list.

The script refuses to write if a camp is in water, off the ground height recorded here, within 6 km of another pin, or on the
wrong side of a border that its plan names. No raster changes, so no model key: test_smodel section 45 is gated on SETT_ADDED's.

    python tools/scale-model/edit_555_bandit_camps.py [--dry]
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import probe                # noqa: E402

SRC = os.path.join(HERE, 'model', 'src', '60-settlements.js')
KEY = '5.1e55'
DATE = '2026-12-23'
GROUND_TOL_M = 5
APART_KM = 6.0
SCOPE = 'core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md'

# id, name, band, px, py, ground m, plan, note, {in: region, out: region}
CAMPS = [
    ('sbf04hold001', 'The Red-Chalk Reivers\' hold', 'Red-Chalk Reivers', 1035, 390, 4436, 'kits/highlands/PLAN-REIVERS.md',
     'BF-04, under Skein-Cutter. A stone hold in a gorge of the Arachnoid Canyons, off the Silk Trail between Silkhead and Ham-Tsek.',
     {'in': 'arachnoid canyons'}),
    ('sbf05culv001', 'The Salt-Thirsters\' culvert', 'Salt-Thirsters', 1149, 1142, -1147, 'kits/salt-thirsters/PLAN.md',
     'BF-05, under Dry-Tongue. A collapsed Ancient storm culvert in a wash above the salt lake\'s south shore, between Mantis and '
     'Solta. The owner moved it here from 1113,1164 (2026-12-14: farther from Mantis, close enough to raid).', {'in': 'the bowl'}),
    ('sbf08bowl001', 'The Cat\'s Bowl (Wildcat\'s Pack)', 'Fellgangs', 432, 1428, 4236, 'kits/tungang/PLAN-FELLBANDS.md',
     'BF-08, under Black Annis Twa-Horn. The fell-fire of Wildcat\'s war band, in a hanging hollow 51 km north of Wildcat.',
     {'in': 'Fellgangs'}),
    ('sbf08neck001', 'The Neck (the Hornbairns)', 'Fellgangs', 391, 1472, 2805, 'kits/tungang/PLAN-FELLBANDS.md',
     'BF-08b, under Hwyl Bonesinger. The fell-fire of Skalphorn\'s war band, in the gorge above the Hall of Heroes.',
     {'in': 'Fellgangs'}),
    ('sbf08notch01', 'The Notch (the Crag Drove)', 'Fellgangs', 376, 1515, 1969, 'kits/tungang/PLAN-FELLBANDS.md',
     'BF-08c, under Ninefingers Hob. The fell-fire of Kraghoul\'s war band, in the saddle 8 km east of Kraghoul.', {}),
    ('sbf11ninth01', 'The Monastery of the Ninth (the Black Ninth)', 'The Black Ninth', 1038, 1552, 3110,
     'kits/xanadu/PLAN-BANDITS.md',
     'BF-11, under the Shadow Abbot. The Hold in the Dry Hollow, round the Tower of the Ninth Spoke: a hanging valley south of the '
     'Twins, outside the Sultanate.', {'in': 'twins', 'out': 'Xanadu Sultanate'}),
    ('sbf12summer1', 'The Crow\'s Table (the Dust-Devils\' summer camp)', 'Dust-Devils', 1199, 995, 2839, 'kits/dust-devils/PLAN.md',
     'BF-12, under Old Woman Crow. The summer HQ, on a sky island between Verge and Eidolon; the band winters on the Thorn '
     '(1103,1061).', {}),
    ('sbf12winter1', 'The Thorn (the Dust-Devils\' winter camp)', 'Dust-Devils', 1103, 1061, 1944, 'kits/dust-devils/PLAN.md',
     'BF-12, under Old Woman Crow. The winter HQ, on a dry range 22 km off the Eidolon-Yuni trunk; the band summers on the '
     'Crow\'s Table (1199,995).', {}),
    ('sbf13coil001', 'The Goldclaws\' coil', 'Goldclaws', 942, 1623, -541, 'kits/lizardmen/PLAN-GOLDCLAWS.md',
     'BF-13, under the Recurrent Interdictor. A Lizardman detachment\'s camp on a ravine shelf south of the Strongwall-Gihon gold '
     'road. The first of its sites: if the band is broken it reforms on another (933,1622 or 952,1616).', {'in': 'Xanadu Sultanate'}),
]


def record(c):
    sid, name, band, px, py, ground, plan, note, _ = c
    return {'id': sid, 'name': name, 'type': 'outpost', 'px': px, 'py': py, 'polity': band, 'createdAt': DATE + 'T00:00:00.000Z',
            'notes': '%s Bandit camp, pinned as an outpost (the map has no camp type). Ground %d m. %s section 2; %s. '
                     'Scale model edit 55 (%s, %s).' % (note, ground, SCOPE, plan, KEY, DATE)}


def faults(c, pr):
    """why this camp may not be pinned where it is, on the model `pr` reads: [] when it may"""
    sid, _, _, px, py, ground, _, _, side = c
    a = pr.at(px, py, 40)
    held = {r.rsplit(' [', 1)[0] for r in a['regions']}
    out = []
    if a['water']:
        out.append('in the water')
    if abs(a['ground_m'] - ground) > GROUND_TOL_M:
        out.append('the ground is %d m, not %d' % (a['ground_m'], ground))
    out += ['%s is %.1f km away' % (n['name'], n['km']) for n in a['near'] if n['km'] < APART_KM and n['name'] != c[1]]
    if side.get('in') and side['in'] not in held:
        out.append('outside ' + side['in'])
    if side.get('out') and side['out'] in held:
        out.append('inside ' + side['out'])
    return out


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    dry = '--dry' in sys.argv
    st = open(SRC, encoding='utf-8', newline='').read()
    assert "'%s':" % KEY not in st, 'edit 55 has run already'
    pr = probe.Probe()
    have = {s['id'] for s in pr.pins}
    assert not have & {c[0] for c in CAMPS}, 'an id is taken'
    bad = {c[1]: faults(c, pr) for c in CAMPS}
    assert not any(bad.values()), bad
    recs = [record(c) for c in CAMPS]
    head = 'const defSetts = '
    i = st.index(head) + len(head)
    setts, j = json.JSONDecoder().raw_decode(st, i)
    # appended as text: the pins already there keep their bytes
    assert st[j - 1] == ']' and setts
    st = st[:j - 1] + ', ' + json.dumps(recs, ensure_ascii=False)[1:-1] + st[j - 1:]
    head = 'const SETT_ADDED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps(recs, ensure_ascii=False)) + st[k:]
    rep = {'edit': '5.1 edit 55: the scoped and built bandit camps pinned (%s)' % DATE, 'date': DATE, 'key': KEY, 'records_only': True,
           'pins': [dict(id=c[0], name=c[1], band=c[2], **{k: v for k, v in pr.at(c[3], c[4], 1).items() if k != 'c'}) for c in CAMPS]}
    for p in rep['pins']:
        print('%-50s %s %6d m  water %5.1f km  nearest %s %.1f km' % (p['name'], p['px'], p['ground_m'], p['water_km'],
                                                                      p['near'][0]['name'], p['near'][0]['km']))
    if dry:
        print('dry run: nothing written')
        return
    open(SRC, 'w', encoding='utf-8', newline='').write(st)
    json.dump(rep, open(os.path.join(HERE, 'edit_555_bandit_camps.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('written: 60-settlements.js, edit_555_bandit_camps.report.json (%d pins, %d on the map)' % (len(recs), len(setts) + len(recs)))


if __name__ == '__main__':
    main()
