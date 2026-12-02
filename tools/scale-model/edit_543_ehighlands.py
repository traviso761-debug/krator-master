"""5.1 edit 43 (2026-11-30): the eastern highlands' peoples on the map: the Guari's towns, Tiguantin Viejo moved into the
cloud forest with its buried monastery's tube, the Apu's white-clay pits and high shrine, and the Hill Talei's upland.

The owner approved these on 2026-11-30 ("Approve, send edits"; "Move viejo to cloud forest") in the Tiguantin session
(biomes/ehighlands/PLAN-PLATEAU.md section 6, kits/guari/PLAN.md, kits/hill-talei/PLAN.md, on claude/tiguantin-ehighlands
2b9b5538d). Every name but Guari and core/simulation/PROPOSAL-GUARI-TALOVOLCI.md's town names is a proposal the owner may
change. Records only, no raster:
- pins (SETT_ADDED 5.1e42): Tiguantin Viejo at 1093,860 (2,682 m, Cfa, 4,000 mm: the cloud forest; its old spot 1138,858
  reads 4,616 m ET), the four Guari towns, the Apu's white-clay pits on the old Viejo spot, the Apu's high shrine on the
  6,552 m summit, and the Hill Talei's town, three market villages, iron works and tomb cliffs;
- s5p5j083tj named Guari, a town of 8,400 (SETT_MOVED 5.1e42);
- the Hill Talei region (regMerged 5.1e42): the e highlands' upland arm south of Tiguantin, traced from the ground (over
  1,500 m, south of a ragged line at y ~941, outside Tiguantin);
- tube_lesser_06 re-routed from the Lesser Throne's vent over the western rim and down the wet face to the new Viejo
  (~77 km; was 38 km eastward), cav_monks_archive moved with it and given a skylight.

Run once: python tools/scale-model/edit_543_ehighlands.py [--dry]
"""
import json, math, os, sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from smodel import page as P  # noqa: E402

SRC = os.path.join(HERE, 'model', 'src')
KEY = '5.1e42'
DATE = '2026-11-30'
WHO = "the owner, %s, approving biomes/ehighlands/PLAN-PLATEAU.md section 6" % DATE
PROP = " The name is a proposal the owner may change."
GUARI, TALEI = 'Tiguantin', 'Hill Talei'

PINS = [  # id, name, type, px, py, polity, notes
    ('sguariviejo1', 'Tiguantin Viejo', 'town', 1093, 860, GUARI,
     "~1,200 people: the Guari's old town in the cloud forest on the wet western face (2,682 m, Cfa, ~4,000 mm), over the "
     "buried First Monastery of the Monks of History (cav_monks_archive, at the foot of tube_lesser_06). Moved here from "
     "the Lesser Throne's east flank (~1138,858, 4,616 m ET, which did not match the cloud-forest station built for it): "
     "\"Move viejo to cloud forest\" (%s; kits/guari/PLAN.md)." % WHO),
    ('sguariqorip1', 'Qoripata', 'town', 1097, 919, GUARI,
     "~2,100 people: a Guari town 16 km south of Guari (core/simulation/PROPOSAL-GUARI-TALOVOLCI.md; %s)." % WHO),
    ('sguariumapa1', 'Umapampa', 'town', 1104, 828, GUARI,
     "~1,100 people: a Guari town on the plateau's northern wet face, 3,751 m Dfb (PROPOSAL-GUARI-TALOVOLCI.md; %s)." % WHO),
    ('sguarikallp1', 'Kallpamarca', 'town', 1097, 832, GUARI,
     "~2,800 people: a Guari town on the wet face, 3,537 m Dfb, ~1,070 mm (PROPOSAL-GUARI-TALOVOLCI.md; %s)." % WHO),
    ('sguarichaki1', 'Chakipunku', 'town', 1170, 867, GUARI,
     "~1,300 people: the Guari's eastern gate and the salt fair where they meet the Dasri, 2,364 m "
     "(PROPOSAL-GUARI-TALOVOLCI.md; %s)." % WHO),
    ('sapukaolin01', "The Apu's white-clay pits", 'outpost', 1139, 858, GUARI,
     "Kaolin pits on the Lesser Throne's east flank, ~4,430 m: acid-sulfate alteration of the Throne's tuff round old "
     "fumaroles (the geology bake's sulfur is 90/255 here, the region's highest volcanic value). Small and high-grade, "
     "the Guari's only clay, dug under the Apu's rules. The old Tiguantin Viejo spot (%s)." % WHO + PROP),
    ('sapushrine01', "The Apu's high shrine", 'outpost', 1119, 735, None,
     "The stone platforms and offerings on the 6,552 m summit of the Apu's Pasture, the unclaimed sacred puna north of "
     "Tiguantin, kept empty by the Guari's law: the Double Dark pilgrimage's high shrine (%s)." % WHO + PROP),
    ('stalei000001', 'Airuna', 'town', 1032, 1050, TALEI,
     "~7,500 people (and ~2,500 on farms within a day): the Ausari's (the Hill Talei's) one town, \"the iron\", in a broad level valley, "
     "2,657 m Dsb, ~500 mm: the sanctuary, the council's hall, the forges below the iron (kits/hill-talei/PLAN.md; %s)." % WHO + PROP),
    ('stalei000002', 'Samarfera', 'village', 1094, 990, TALEI,
     "~300 people: the summer fair, the herders' meeting ground in a high level basin on the crest's pastures, ~3,350 m "
     "Dfb, beside the second necropolis's cliffs (kits/hill-talei/PLAN.md; %s)." % WHO + PROP),
    ('stalei000003', 'Nurzkeita', 'village', 1084, 954, TALEI,
     "~300 people: the north gate, the market where the road climbs from Talia onto the upland, ~2,530 m Cfa; the iron's "
     "road down to the Empire and the night road north to the Guari (kits/hill-talei/PLAN.md; %s)." % WHO + PROP),
    ('stalei000004', 'Uintarfera', 'village', 1080, 1052, TALEI,
     "~300 people: the winter fair, the herders' winter grounds on the lee's broad valley floor, ~2,650 m BSk "
     "(kits/hill-talei/PLAN.md; %s)." % WHO + PROP),
    ('stalei000005', 'Furtxa', 'village', 1038, 1024, TALEI,
     "\"The forge\": the crest's iron works, ~3,650 m: bloomeries in the wind under a cyclopean tower, on the upland's richest iron "
     "(the geology bake's iron is 180/255 here). The Empire seals the iron to all but the Hill Talei (kits/hill-talei/PLAN.md; %s)." % WHO + PROP),
    ('stalei000006', 'Tumak', 'ruin', 1030, 1027, TALEI,
     "\"The tombs\": the old necropolis, painted chamber tombs in steep sandstone at ~3,080 m (kits/hill-talei/PLAN.md; %s)." % WHO + PROP),
]
# The Hill Talei's places are named by their tongue's drift rules (tools/names/talei.py on claude/tiguantin-ehighlands
# 1bc2e804d); the people call themselves the Ausari, and "Hill Talei" is the Izani name, kept for the region and polity.
GUARI_PIN = 's5p5j083tj'
GUARI_NOTE = ("Named Guari, the Guari's chief town of ~8,400 (%s; core/simulation/PROPOSAL-GUARI-TALOVOLCI.md, kits/guari/PLAN.md)." % WHO)

REGION_ID = 'rhilltalei01'
REGION_NOTE = ("The Hill Talei's upland (the Izani name; they call themselves the Ausari), ~16,000 people:the e highlands' arm south of Tiguantin, a crest of 3.6-4.1 km falling "
               "to 2-2.5 km south and east and hard west to the Izani lowlands; iron high, the Empire's seal on it. Traced "
               "from the ground (over 1,500 m, south of y ~941, outside Tiguantin) by edit 43 (%s; kits/hill-talei/PLAN.md)." % WHO)

VENT, VIEJO = (1130.0, 854.0), (1093.0, 860.0)
TUBE_PX = [[1130.0, 854.0], [1126.0, 857.0], [1121.0, 859.0], [1116.0, 860.0], [1111.0, 860.0], [1105.0, 860.0],
           [1099.0, 860.0], [1093.0, 860.0]]
TUBE_NOTE = ("Re-routed by edit 43 (%s): an older eruption than the ESE breach flow, from the Lesser Throne's vent over the "
             "western rim and down the wet face to Tiguantin Viejo, ~77 km (was 38 km eastward to 1151,865). The rim it "
             "crosses at ~1105,860 stands ~270 m over the trough inside it, so the tube lies ~330 m deep there." % WHO)


def line_json(s, head):
    i = s.index(head) + len(head)
    j = s.index('\n', i)
    line = s[i:j].rstrip()
    assert line.endswith(';')
    return i, j, json.loads(line[:-1])


def inside(pts):
    from matplotlib.path import Path
    return Path([(q['x'], q['y']) if isinstance(q, dict) else (q[0], q[1]) for q in pts])


def rdp(pts, eps):
    if len(pts) < 3:
        return pts
    a, b = np.array(pts[0]), np.array(pts[-1])
    ab = b - a
    n = np.hypot(*ab) or 1.0
    d = [abs(ab[0] * (p[1] - a[1]) - ab[1] * (p[0] - a[0])) / n for p in pts[1:-1]]
    k = int(np.argmax(d)) + 1
    if d[k - 1] > eps:
        return rdp(pts[:k + 1], eps)[:-1] + rdp(pts[k:], eps)
    return [pts[0], pts[-1]]


def trace_region(D, regs):
    """the upland: e highlands, not Tiguantin, south of a ragged line at y ~941, ground over 1,500 m, the piece holding
    Mendiola; its outline on the map px grid, simplified"""
    from scipy import ndimage as nd
    import contourpy
    E, water = P.heights(D)
    by = {r['id']: r for r in regs}
    eh, tg = inside(by['rmvkaq9fftvpp']['points']), inside(by['rmwelk4p0dng5']['points'])
    x0, x1, y0, y1 = 990, 1150, 925, 1080
    ys, xs = np.mgrid[y0:y1, x0:x1]
    pts = np.c_[xs.ravel(), ys.ravel()]
    north = 941 + 1.6 * np.sin(xs / 7.3 + 0.8) + 0.9 * np.sin(xs / 2.9 + 2.1)
    west = 1021 + 1.5 * np.sin(ys / 6.1 + 0.3) + 0.8 * np.sin(ys / 2.7 + 1.7)   # the lowland foot west of Harrigorri: Eidolon's
    m = (eh.contains_points(pts).reshape(xs.shape) & ~tg.contains_points(pts).reshape(xs.shape) &
         (ys >= north) & (xs >= west) & (E[y0:y1, x0:x1] >= 1500) & ~water[y0:y1, x0:x1])
    lab, _ = nd.label(m)
    m = lab == lab[990 - y0, 1094 - x0]
    m = nd.binary_fill_holes(nd.binary_opening(m, iterations=1))
    lab, _ = nd.label(m)
    m = lab == lab[990 - y0, 1094 - x0]
    gen = contourpy.contour_generator(np.arange(x0, x1), np.arange(y0, y1), m.astype(float))
    ring = [tuple(p) for p in max(gen.lines(0.5), key=len)]
    if ring[0] == ring[-1]:
        ring = ring[:-1]
    far = int(np.argmax([math.hypot(p[0] - ring[0][0], p[1] - ring[0][1]) for p in ring]))   # a closed ring: two halves
    simp = rdp(ring[:far + 1], 0.9)[:-1] + rdp(ring[far:] + [ring[0]], 0.9)[:-1]
    out = [[round(float(x)), round(float(y))] for x, y in simp]
    out = [p for k, p in enumerate(out) if k == 0 or p != out[k - 1]]
    if out[0] == out[-1]:
        out = out[:-1]
    return out, int(m.sum())


def main():
    dry = '--dry' in sys.argv
    fs = os.path.join(SRC, '60-settlements.js')
    t = open(fs, encoding='utf-8', newline='').read()
    if "'%s':" % KEY in t:
        sys.exit('edit 43 has run already')
    D = P.load()
    E, _ = P.heights(D)

    i, j, setts = line_json(t, 'const defSetts = ')
    sby = {x['id']: x for x in setts}
    added = []
    for sid, name, typ, px, py, pol, note in PINS:
        assert sid not in sby and sid not in t, sid
        near = min((math.hypot(s['px'] - px, s['py'] - py), s['name']) for s in setts)
        assert near[0] >= 7.0 or sid == 'sguariqorip1', (name, near)
        rec = {'id': sid, 'name': name, 'type': typ, 'px': px, 'py': py, 'notes': note,
               'createdAt': DATE + 'T00:00:00.000Z'}
        if pol:
            rec['polity'] = pol
        setts.append(rec)
        added.append(rec)
        print('%-36s %4d,%4d %6.0f m  nearest %.1f px %s' % (name, px, py, E[py, px], near[0], near[1]))
    g = sby[GUARI_PIN]
    assert (g['px'], g['py']) == (1095, 911), 'Guari is not where edit 43 expects it'
    g['name'], g['type'] = 'Guari', 'town'
    g['notes'] = ((g.get('notes') or '') + ' ' + GUARI_NOTE).strip()
    t = t[:i] + json.dumps(setts, ensure_ascii=False) + ';' + t[j:]
    for head, recs in (('const SETT_ADDED={\n', added), ('const SETT_MOVED={\n', [g])):
        k_ = t.index(head) + len(head)
        t = t[:k_] + "    '%s':%s,\n" % (KEY, json.dumps(recs, ensure_ascii=False)) + t[k_:]

    fr = os.path.join(SRC, '51-region-store.js')
    s = open(fr, encoding='utf-8', newline='').read()
    i, j, regs = line_json(s, 'const defRegs = ')
    assert REGION_ID not in {r['id'] for r in regs}
    ring, cells = trace_region(D, regs)
    reg = {'id': REGION_ID, 'name': 'Hill Talei', 'color': '#b5653a', 'points': ring, 'notes': REGION_NOTE,
           'kind': 'political', 'createdAt': DATE + 'T00:00:00.000Z'}
    regs.append(reg)
    hp = inside(ring)
    for sid, name, typ, px, py, pol, note in PINS:
        if pol == TALEI:
            assert hp.contains_point((px, py)), name + ' falls outside the Hill Talei region'
    for sid in ('skz25tuq0w', 'sor1zqih8x', 'sq11desertw7', 'so73a6ml2o', GUARI_PIN):   # Eidolon, Talia, Esper, Stump, Guari
        assert not hp.contains_point((sby[sid]['px'], sby[sid]['py'])), sby[sid]['name'] + ' falls inside the Hill Talei region'
    print('Hill Talei region: %d points, %d cells = ~%d km2' % (len(ring), cells, cells * 4))
    s = s[:i] + json.dumps(regs, ensure_ascii=False) + ';' + s[j:]
    block = ("      if(localStorage.getItem('krator.regMerged.%s')!=='1'){   /* %s: the Hill Talei's upland (edit 43, %s) */\n"
             "        [\"%s\"].forEach(id=>{ const d=defMap.get(id); if(d) regions.set(id,d); });\n"
             "        localStorage.setItem('krator.regMerged.%s','1');\n        localSave();\n      }\n") % (
        KEY, KEY, DATE, REGION_ID, KEY)
    k_ = s.index("    }catch(e){}", s.index("krator.regMerged.5.1e39"))
    s = s[:k_] + block + s[k_:]

    tube = next(x for x in D['tubes'] if x['id'] == 'tube_lesser_06')
    assert tube['px'][0] == [1133.0, 855.5], 'tube_lesser_06 is not where edit 43 expects it'
    L = sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(TUBE_PX, TUBE_PX[1:]))
    tube['px'] = TUBE_PX
    tube['km'] = int(round(2 * L))
    tube['notes'] = TUBE_NOTE
    cav = next(c for c in tube['caverns'] if c['id'] == 'cav_monks_archive')
    cav['px'] = list(VIEJO)
    cav['skylight_m'] = 16
    cav['notes'] = (cav['notes'] + " Moved with Tiguantin Viejo to 1093,860 in the cloud forest by edit 43 (%s); a "
                    "skylight opens on it there." % DATE)
    print('tube_lesser_06: %d points, %d km; cav_monks_archive at %s' % (len(TUBE_PX), tube['km'], cav['px']))

    if not dry:
        open(fs, 'w', encoding='utf-8', newline='\n').write(t)
        open(fr, 'w', encoding='utf-8', newline='\n').write(s)
        P.save(D)
        json.dump({'edit': '5.1 edit 43: the eastern highlands (%s)' % DATE, 'key': KEY,
                   'pins_added': [a['name'] for a in added], 'pin_named': 'Guari (%s)' % GUARI_PIN,
                   'region': {'id': REGION_ID, 'points': len(ring), 'km2': cells * 4},
                   'tube_lesser_06': {'px': TUBE_PX, 'km': tube['km']}},
                  open(os.path.join(HERE, 'edit_543_ehighlands.report.json'), 'w', encoding='utf-8', newline='\n'),
                  ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
