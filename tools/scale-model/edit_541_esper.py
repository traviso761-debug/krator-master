"""5.1 edit 41 (2026-11-29): Esper moved down beside its river, px 1042,1083 -> 1037,1085.

openworld/catch-bowl/PLAN-BLUEPRINTS.md section 8 measured the old pin at 895 m, 231 m above the Bruk cedra's bed 10 km
away, so the village's only water was a 17 km contour canal. The owner, 2026-11-29: "we can move esper by its river".
The new pin is the best cell within 4 km of the river's upper reach (openworld/catch-bowl/tools/site_survey.py): 763 m,
15 m above the bed at 748 m and 2 km from it, slope 19.5 m/km, 16 km2 draining through it (the old pin had a 164 km2
wadi within 3 km), 280 km2 of arable within 10 km, 68 km from Eidolon in a straight line. Records only (no raster):
`sq11desertw7` moved (SETT_MOVED 5.1e41). Run once: python tools/scale-model/edit_541_esper.py
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'model', 'src', '60-settlements.js')
KEY = '5.1e41'
PX, PY = 1037, 1085
NOTE = ("W7: the Bowl's one farming village, beside the Bruk cedra at 763 m, 15 m above its bed and 2 km from it, 68 km "
        "from Eidolon. Moved down to its river from 895 m at px 1042,1083 (the owner, 2026-11-29: \"we can move esper by "
        "its river\"; openworld/catch-bowl/PLAN-BLUEPRINTS.md section 8). Named Esper by the owner 2026-11-24. The owner, "
        "2026-11-15 (openworld/TRADE-SCOPE.md 13).")


def main():
    t = open(SRC, encoding='utf-8', newline='').read()
    if "'%s':" % KEY in t:
        sys.exit('edit 41 has run already')
    head = 'const defSetts = '
    i = t.index(head) + len(head); j = t.index('\n', i)
    setts = json.loads(t[i:j].rstrip()[:-1])
    e = {s['id']: s for s in setts}['sq11desertw7']
    assert (e['px'], e['py']) == (1042, 1083), 'Esper is not where edit 41 expects it'
    e['px'], e['py'], e['notes'] = PX, PY, NOTE
    t = t[:i] + json.dumps(setts, ensure_ascii=False) + ';' + t[j:]
    hd = 'const SETT_MOVED={\n'
    k = t.index(hd) + len(hd)
    t = t[:k] + "    '%s':%s,\n" % (KEY, json.dumps([e], ensure_ascii=False)) + t[k:]
    open(SRC, 'w', encoding='utf-8', newline='\n').write(t)
    print('Esper at', e['px'], e['py'])


if __name__ == '__main__':
    main()
