"""5.1 edit 40 (2026-11-29): Eidolon named at px 1016,1058 and Arcbeam pinned at its gorge, px 1120,190.

Two decisions of 2026-11-25 that never reached the map: settlements/eidolon/PLAN.md puts Eidolon (Iziz's garrison and
caravan town round the refurbished Arckibuz) on Arcbeam's pin `skz25tuq0w`, and openworld/catch-bowl (c00e8112f,
PLAN-SITES.md 7c) moved Arcbeam to the arachnoid canyons at px 1120,190, leaving "an arcology TBD" at 1016,1058. The
owner, 2026-11-29: "Yes, do both". Records only (no raster): `skz25tuq0w` renamed Eidolon (SETT_MOVED 5.1e40), a new
pin for Arcbeam (SETT_ADDED 5.1e40). Run once: python tools/scale-model/edit_540_eidolon_arcbeam.py
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'model', 'src', '60-settlements.js')
KEY = '5.1e40'
EIDOLON_NOTE = ("Eidolon (the owner, 2026-11-29): the Empire of Iziz's fortified garrison, Forgemasters mech depot and "
                "caravan town on the Bowl-rim plateau of the north road, round Soleri's Arckibuz refurbished as the "
                "Citadel of Eidolon, with a walled core/city town in the Iziz Vernacular, Talia and Pylon kits "
                "(settlements/eidolon/PLAN.md). 10,000 people and a 6,000-strong countryside (core/region/data/"
                "bowl-tune.js). Arcbeam stood here until 2026-11-25; it is now at px 1120,190.")
ARCBEAM = {"id": "sarcbeam1120", "name": "Arcbeam", "type": "arcology", "px": 1120, "py": 190, "polity": "Empire of Iziz",
           "notes": ("Arcbeam, the bridge arcology, moved here on 2026-11-25 (the owner: \"sound great i agree\"): a gorge "
                     "in the arachnoid canyons 10 km off the Shell-Silkhead-Ria lifeline, the one site on the planet with "
                     "Arcbeam's own cross-section (332 m of trench at its 4 km span, rims level to 1-9 m; openworld/"
                     "catch-bowl/PLAN-SITES.md 7c). The carve (about 70 m more depth, or rims dropped to 330 m), the road's "
                     "10 km dog-leg and the city's dress for a wet canyon are still to do. kits/ancients/targets/arcbeam."),
           "createdAt": "2026-11-29T00:00:00.000Z"}


def main():
    t = open(SRC, encoding='utf-8', newline='').read()
    if "'%s':" % KEY in t:
        sys.exit('edit 40 has run already')
    head = 'const defSetts = '
    i = t.index(head) + len(head); j = t.index('\n', i)
    setts = json.loads(t[i:j].rstrip()[:-1])
    by = {s['id']: s for s in setts}
    e = by['skz25tuq0w']
    e['name'] = 'Eidolon'; e['type'] = 'arcology'; e['polity'] = 'Empire of Iziz'; e['notes'] = EIDOLON_NOTE
    assert ARCBEAM['id'] not in by
    setts.append(ARCBEAM)
    t = t[:i] + json.dumps(setts, ensure_ascii=False) + ';' + t[j:]
    for hd, recs in (('const SETT_ADDED={\n', [ARCBEAM]), ('const SETT_MOVED={\n', [e])):
        k = t.index(hd) + len(hd)
        t = t[:k] + "    '%s':%s,\n" % (KEY, json.dumps(recs, ensure_ascii=False)) + t[k:]
    open(SRC, 'w', encoding='utf-8', newline='\n').write(t)
    print('Eidolon at', e['px'], e['py'], '| Arcbeam at', ARCBEAM['px'], ARCBEAM['py'])


if __name__ == '__main__':
    main()
