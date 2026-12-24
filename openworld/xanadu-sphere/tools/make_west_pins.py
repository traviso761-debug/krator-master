#!/usr/bin/env python3
"""Writes openworld/xanadu-sphere/west-expansion-pins.json (PLAN-WEST-EXPANSION.md section 4): the west expansion's station
pins (each biome page's site plus its station box's centre, scale model 5.1 px, as the SE expansion's) and the settlement,
ruin and camp pins for the sessions that place them. Edit the tables here (or the JSON: the bake reads only the JSON) and
run `python openworld/xanadu-sphere/tools/bake_west_expansion.py --index-only`.

    python openworld/xanadu-sphere/tools/make_west_pins.py
"""
import json
import os

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
OUT = os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'west-expansion-pins.json')
TESTBED = os.path.join(ROOT, 'godot', 'data', 'biome-testbed')

# kit, station, the page's site (5.1 px), where it is recorded, [the pin where it is not site + box centre / 2000, and why]
STATIONS = [
    ('rift', 'floor', (646, 1467), 'biomes/rift/src/44s-host-station.js (4.21 px 374,1137 +272,+330)'),
    ('rift', 'savannah', (641, 1496), 'biomes/rift/stations/savannah/44s-host-station.js (369,1166 +272,+330)'),
    ('rift', 'jungle', (690, 1581), 'biomes/rift/stations/jungle/44s-host-station.js (418,1251 +272,+330)'),
    ('rift', 'highland', (628, 1494), 'biomes/rift/stations/highland/44s-host-station.js (356,1164 +272,+330)'),
    ('rift', 'plateau', (720, 1567), 'biomes/rift/stations/plateau/44s-host-station.js (448,1237 +272,+330)'),
    ('riftrim', 'ledge', (437, 1330), 'biomes/riftrim/stations/ledge/44w-host-land.js'),
    ('riftrim', 'escarpment', (437, 1330), 'biomes/riftrim/PLAN.md (the Ledge page, riftrim.html)'),
    ('riftrim', 'lakes', (545, 1400), 'biomes/riftrim/PLAN.md'),
    ('riftrim', 'hearths', (525, 1400), 'biomes/riftrim/stations/hearths/44w-host-land.js'),
    ('riftrim', 'fowlers', (571, 1397), 'biomes/riftrim/PLAN.md'),
    ('riftrim', 'gorge', (464, 1390), 'biomes/riftrim/PLAN.md'),
    ('riftrim', 'pass', (477, 1245), 'biomes/riftrim/PLAN.md'),
    ('riftrim', 'barrens', (521, 1567), 'biomes/riftrim/PLAN.md'),
    ('riftrim', 'icecut', (470, 1521), 'biomes/riftrim/PLAN.md'),
    ('riftrim', 'ice', (706, 1645), 'biomes/riftrim/PLAN.md'),
    ('labyrinth', 'gate', (376.5, 1473.5), 'biomes/labyrinth/PLAN.md, PLAN-GATE.md'),
    ('labyrinth', 'paddocks', (245.5, 1479.5), 'biomes/labyrinth/stations/paddocks/station.json'),
    ('labyrinth', 'mesas', (257.5, 1590), 'biomes/labyrinth/stations/mesas/station.json'),
    ('labyrinth', 'pits', (148, 1466), 'biomes/labyrinth/stations/pits/station.json'),
    ('copperglacier', 'snout', (148, 1148), 'biomes/copperglacier/PLAN.md'),
    ('copperglacier', 'azurite', (148, 1148), 'biomes/copperglacier/stations/azurite/station.json'),
    ('copperglacier', 'icefield', (213, 1225), 'biomes/copperglacier/stations/icefield/station.json'),
    ('copperglacier', 'pass', (320, 1248), 'biomes/copperglacier/stations/pass/station.json'),
    ('firebliss', 'vale', (183, 1315), 'biomes/firebliss/PLAN.md'),
    ('firebliss', 'glen', (234, 1320.5), 'biomes/firebliss/stations/glen/station.json'),
    ('firebliss', 'east', (285, 1320.6), 'biomes/firebliss/stations/east/station.json'),
    ('firebliss', 'mons', (205, 1282), 'biomes/firebliss/stations/mons/station.json'),
    ('firebliss', 'glass', (177.9, 1337.0), 'biomes/firebliss/stations/glass/station.json'),
]
# pins set by hand: "kit:station" -> (px, why). Filled from the probe of the baked ground (tools/west_pin_probe.py).
MOVED = {}
MOVED_JSON = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'west_pins_moved.json')
if os.path.exists(MOVED_JSON):
    MOVED = {k: (tuple(v['px']), v['why']) for k, v in json.load(open(MOVED_JSON, encoding='utf-8')).items()}

# kind, id, name, px, session (who places it), source, note
PLACES = [
    # the Rift (the floor and its ruin)
    ('ruin', 'the-pile', 'the Pile (Cube; crowned by Loj Nahn)', (720, 1567), 'place-existing', 'openworld/north-basin/source/settlements.json; godot/the_pile.gd', 'on Greater Xanadu\'s own tile; the Rift plateau station shares the site'),
    ('settlement', 'basilisk', 'Basilisk (Sauropolis)', (765, 1596), 'later', 'openworld/SITES.json', 'on Greater Xanadu\'s own tile'),
    ('settlement', 'iguana', 'Iguana', (713, 1569), 'later', 'openworld/SITES.json', ''),
    ('settlement', 'skink', 'Skink', (691, 1521), 'later', 'openworld/SITES.json', ''),
    ('settlement', 'gila', 'Gila', (653, 1485), 'later', 'openworld/SITES.json', ''),
    ('ruin', 'west-reliquary', 'the west reliquary', (651.9, 1486.7), 'later', 'openworld/SITES.json', ''),
    ('settlement', 'tuatara', 'Tuatara', (818, 1554), 'later', 'openworld/SITES.json', 'on Greater Xanadu\'s own tile'),
    ('settlement', 'komodo', 'Komodo', (865, 1617), 'later', 'openworld/SITES.json', 'on Greater Xanadu\'s own tile'),
    ('ruin', 'the-tubes', 'The Tubes', (608, 1547), 'later', 'openworld/SITES.json', ''),
    ('settlement', 'cthonos', 'Cthonos', (526, 1503), 'later', 'openworld/SITES.json', ''),
    # the Rift's south-rim cliff towns (the scale model's settlements)
    ('cliff-town', 'cleft-town', 'Cleft-Town', (524, 1556), 'later', 'tools/scale-model/model/src/60-settlements.js', 'the Warden cliff people (openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)'),
    ('cliff-town', 'high-eave', 'High-Eave', (568, 1572), 'later', 'tools/scale-model/model/src/60-settlements.js', ''),
    ('cliff-town', 'vent-gallery', 'Vent-Gallery', (612, 1584), 'later', 'tools/scale-model/model/src/60-settlements.js', ''),
    ('cliff-town', 'sun-shelf', 'Sun-Shelf', (674, 1602), 'later', 'tools/scale-model/model/src/60-settlements.js', ''),
    ('cliff-town', 'spire-ledge', 'Spire-Ledge', (708, 1598), 'later', 'tools/scale-model/model/src/60-settlements.js', ''),
    ('cliff-town', 'sunstep-bench', 'Sunstep Bench', (482, 1474), 'later', 'tools/scale-model/model/src/60-settlements.js', ''),
    ('cliff-town', 'skalphorn', 'Skalphorn', (405, 1471), 'later', 'openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md', 'not pinned in the model'),
    # the rift rim
    ('settlement', 'ledge', 'Ledge', (437, 1330), 'place-existing', 'openworld/north-basin/source/settlements.json', 'the Ledge and escarpment stations stand at this site'),
    ('settlement', 'nulab', 'Nulab', (443, 1359), 'later', 'openworld/north-basin/source/settlements.json', ''),
    ('settlement', 'chimes', 'Chimes', (468, 1392), 'later', 'openworld/north-basin/source/settlements.json', ''),
    ('settlement', 'blakhed', 'Blakhed', (441, 1400), 'place-existing', 'settlements/blakhed/PLAN.md', ''),
    ('settlement', 'loj-twenny', 'Loj Twenny', (457, 1269), 'place-existing', 'settlements/loj-twenny', ''),
    ('settlement', 'wildcat', 'Wildcat', (427, 1453), 'place-existing', 'kits/tungang', ''),
    ('camp', 'fellgang-gold-camp', 'the Fellgang gold camp', (438, 1448), 'later', 'openworld/north-basin/source/settlements.json', ''),
    ('camp', 'tungang-saltpeter-works', 'the Tungang saltpeter works', (492, 1255), 'later', 'openworld/north-basin/source/settlements.json', ''),
    ('camp', 'fowlers', 'the Fowlers\' camp', (571, 1397), 'later', 'biomes/riftrim/PLAN.md', 'the fowlers station stands here'),
    ('camp', 'ice-cutters', 'the Ice-cutters\' camp', (470, 1521), 'later', 'biomes/riftrim/PLAN.md', 'the icecut station stands here'),
    ('settlement', 'benchhold', 'Benchhold', (476, 1389), 'later', 'biomes/riftrim/PLAN.md', ''),
    ('camp', 'drovers', 'the drovers\' camp (proposed)', (393, 1338), 'later', 'kits/tungang/PLAN.md', 'proposed'),
    # the Labyrinth and the Kimr
    ('settlement', 'hall-of-heroes', 'the Hall of Heroes', (376.5, 1473.5), 'place-existing', 'biomes/labyrinth/PLAN-GATE.md (built at 376.5,1473.5; the model pins 365,1474)', 'the gate station keeps a 345 m clearing for it'),
    ('settlement', 'kraghoul', 'Kraghoul', (372, 1514), 'later', 'tools/scale-model/model/src/60-settlements.js', ''),
    ('pueblo', 'k1', 'Tawn Leig Geid (proposed name)', (318, 1466), 'later', 'biomes/labyrinth/KIMR-SITES.md', ''),
    ('pueblo', 'k2', 'Tawn Shwfl (proposed name)', (308, 1514), 'later', 'biomes/labyrinth/KIMR-SITES.md', ''),
    ('pueblo', 'k3', 'Tawn Padyg (proposed name)', (251, 1483), 'later', 'biomes/labyrinth/KIMR-SITES.md', ''),
    ('pueblo', 'k4', 'Tawn Ffair (proposed name)', (279, 1415), 'later', 'biomes/labyrinth/KIMR-SITES.md', ''),
    ('pueblo', 'k5', 'Tawn Wo\'r (proposed name)', (237, 1418), 'later', 'biomes/labyrinth/KIMR-SITES.md', ''),
    ('pueblo', 'k6', 'Tawn Rog (proposed name)', (292, 1478), 'later', 'biomes/labyrinth/KIMR-SITES.md', ''),
    ('pueblo', 'k7', 'Tawn Nob (proposed name)', (338, 1495), 'later', 'biomes/labyrinth/KIMR-SITES.md', ''),
    ('pueblo', 'k8', 'the eighth pueblo (unnamed)', (259, 1550), 'later', 'biomes/labyrinth/KIMR-SITES.md', 'the mesas station keeps a 72 m clearing for a pueblo'),
    # the Copper Glacier
    ('settlement', 'copper-tarn', 'the Copper Tarn outpost (cFlit-qBon)', (148, 1142), 'later', 'openworld/north-basin/source/settlements.json', ''),
    ('ruin', 'ancient-mines', 'the Ancient Mines', (168, 1146), 'later', 'openworld/north-basin/source/settlements.json', ''),
    ('camp', 'pass-keepers', 'the pass-keepers', (352, 1262), 'later', 'kits/tungang/PLAN.md', 'the coppersmiths at the pass have no surveyed site'),
    # Firebliss
    ('settlement', 'barricade', 'Barricade', (283, 1341), 'place-existing', 'openworld/SOUTH-RIFT-MULTI-REGION-PLAN.md; kits/tungang', 'walls the Weyt Warra gorge'),
    ('camp', 'kimr-vale', 'the Kimr hunting camp at the Vale oasis', (184, 1318), 'later', 'biomes/firebliss/outposts.json', ''),
    ('camp', 'kimr-east', 'the Kimr hunting camp at the East oasis', (284, 1318), 'later', 'biomes/firebliss/outposts.json', ''),
    ('camp', 'kimr-glen', 'the Glen oasis', (238, 1322), 'later', 'biomes/firebliss/outposts.json', ''),
    ('camp', 'west-bliss-cauldron', 'the West Bliss Cauldron', (125, 1343), 'later', 'biomes/firebliss/outposts.json', ''),
]


def main():
    pins = {}
    for kit, sid, site, src in STATIONS:
        meta = json.load(open(os.path.join(TESTBED, kit, sid, 'station_meta.json'), encoding='utf-8'))
        b = meta['box']
        px = [round(site[0] + 0.5 * (b[0] + b[2]) / 2000.0, 2), round(site[1] + 0.5 * (b[1] + b[3]) / 2000.0, 2)]
        note = '%s page, site 5.1 px %g,%g: %s' % (os.path.basename(meta.get('page', '')), site[0], site[1], src)
        key = '%s:%s' % (kit, sid)
        if key in MOVED:
            px = [float(MOVED[key][0][0]), float(MOVED[key][0][1])]
            note += '; moved: ' + MOVED[key][1]
        pins['station:' + key] = {'kind': 'station', 'kit': kit, 'station': sid, 'page_px': [site[0], site[1]], 'px': px,
                                  'session': 'built here', 'note': note}
    for kind, pid, name, px, session, src, note in PLACES:
        pins['%s:%s' % (kind, pid)] = {'kind': kind, 'name': name, 'px': [float(px[0]), float(px[1])], 'session': session,
                                       'source': src, 'note': note}
    doc = {'format': 'krator-gx-west-pins', 'version': 1, 'map': '5.1',
           'frame': 'scale-model 5.1 px; the bake adds each pin\'s drawn point (sphere frame) to the drawn index (west_expansion.pins)',
           'plan': 'openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md', 'made_by': 'openworld/xanadu-sphere/tools/make_west_pins.py',
           'pins': pins}
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(doc, f, ensure_ascii=False, indent=1)
        f.write('\n')
    print('wrote %s: %d pins (%d stations)' % (os.path.relpath(OUT, ROOT).replace(os.sep, '/'), len(pins), len(STATIONS)))


if __name__ == '__main__':
    main()
