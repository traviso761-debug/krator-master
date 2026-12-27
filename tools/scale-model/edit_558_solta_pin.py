#!/usr/bin/env python3
"""Scale model 5.1, edit 58 (2026-12-24, records only, key 5.1e58): Solta's pin moved to the Bowl's lake's north side.

The owner, in the Greater Xanadu session: "Move the pin", to "Jabal's shore"; and here, 2026-12-24: "Yes, match the game". The game
(openworld/xanadu-sphere/se-expansion-pins.json, f67c6ecc1) stands the town at 1168,1124. The pin marks the town: its pans lie south
of it, down by the lake, so the town itself is 32 km from the water at the model's scale. No raster changes.

    python tools/scale-model/edit_558_solta_pin.py [--dry]
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import edit_555_bandit_camps as E55     # noqa: E402

KEY = '5.1e58'
DATE = '2026-12-24'
ID, NAME = 's0zgu7u6yb', 'Solta'
OLD, NEW = (1169, 1150), (1168, 1124)
GROUND = -962
JABAL = (1225, 1149)
SIDE = {'in': 'Jabal Shiekdom'}
NOTES = ('The Train of Jabal\'s Bowl salt works, on the north side of the great salt lake: the town at -962 m, 32 km from the water, its '
         'pans south of it by the shore; 125 km from Jabal in a straight line. Mantis\'s Izani houses buy their salt here, which is the '
         'grievance they carry onto the Catch road (the owner, 2026-11-16: "Solta too"). Landed in batch 5.1e10 (2026-11-24) at '
         '1169,1150, south of the lake, where the census read rock salt 234 and gypsum 253. Moved to where the game stands it by scale '
         'model edit 58 (5.1e58, 2026-12-24; the owner: "Jabal\'s shore", "Yes, match the game").')


def faults(px, pr):
    """edit 55's guards (dry, at its recorded height, clear of other pins, in Jabal's land), and north of the lake"""
    out = E55.faults((ID, NAME, 'Jabal Shiekdom', px[0], px[1], GROUND, '', '', SIDE), pr)
    x, y = px
    if not pr.whas[y:y + 26, x].any() or pr.whas[max(0, y - 25):y, x].any():
        out.append('not north of the lake')
    return out


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    st = open(E55.SRC, encoding='utf-8', newline='').read()
    assert "'%s':" % KEY not in st, 'edit 58 has run already'
    pr = E55.probe.Probe()
    assert not faults(NEW, pr), faults(NEW, pr)
    # every copy of the record (defSetts and SETT_ADDED 5.1e10), the bytes around them kept
    tag, n, j, rec = '"id": "%s"' % ID, 0, 0, None
    while tag in st[j:]:
        a = st.rindex('{', 0, st.index(tag, j))
        r, b = json.JSONDecoder().raw_decode(st, a)
        assert r['id'] == ID and (r['px'], r['py']) == OLD, r
        r.update(px=NEW[0], py=NEW[1], notes=NOTES)
        assert rec in (None, r), 'the copies differ'
        rec, new = r, json.dumps(r, ensure_ascii=False)
        st, j, n = st[:a] + new + st[b:], a + len(new), n + 1
    assert n == 2, n
    head = 'const SETT_MOVED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps([rec], ensure_ascii=False)) + st[k:]
    at = pr.at(NEW[0], NEW[1], 4)
    rep = {'edit': '5.1 edit 58: Solta\'s pin moved to the lake\'s north side, as in the game (%s)' % DATE, 'date': DATE, 'key': KEY,
           'records_only': True, 'id': ID, 'from_px': list(OLD), 'to_px': list(NEW), 'copies': n,
           'moved_km': round(math.dist(OLD, NEW) * 2, 1), 'jabal_km': round(math.dist(NEW, JABAL) * 2, 1),
           'ground_m': at['ground_m'], 'water_km': at['water_km'], 'near': [q for q in at['near'] if q['name'] != NAME]}
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    if '--dry' in sys.argv:
        print('dry run: nothing written')
        return
    open(E55.SRC, 'w', encoding='utf-8', newline='').write(st)
    json.dump(rep, open(os.path.join(HERE, 'edit_558_solta_pin.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('written')


if __name__ == '__main__':
    main()