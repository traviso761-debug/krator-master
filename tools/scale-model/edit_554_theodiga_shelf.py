#!/usr/bin/env python3
"""Scale model 5.1, edit 54 (2026-12-14, records only, key 5.1e54): Theodiga's shelf, its laid-back slope and the quay; the pin
moved onto the shelf.

FOR THE QUEUE'S OWNER TO RUN (written by the Theodiga province session; xs01 reviews; neither of them edits tools/scale-model).

The owner, 2026-12-14 (settlements/theodiga/PLAN-PROVINCE.md sections 2a and 9a): Theodiga's modern town moves from the east
bench (edit 53's site A+) onto the shelf on the canyon's rim downstream of the dam's east end, and climbs the slope behind it in
terraces ("approve as proposed"; the slope "cap at 0.8", about 39 degrees). Then, measured on the drawn ground, a 0.24 km2 shelf
at the crest's level would have cut about 61 Mm3 into a hillside already rising at 0.75: the owner chose "shrink the shelf"
(option b), the rim's own flat strip at +28 over the crest. The dock village gets a quay at the Ais Drai's mouth on Lake
Theodiga's east shore.

THE RECORDS. settlements/theodiga/world/landforms.json holds them (Godot reads the copy at godot/data/theodiga/landforms.json;
this edit checks they are the same): three records in the DAM'S FRAME (xa_dam.gd: u east across the span from the axis, w
downstream, drawn metres at the world's scale), their heights over the crest or over Lake Theodiga, so they follow the dam:
    lf_theodiga_shelf     bench    the rim strip at +28 over the crest, 1.5% fall to the gorge, cut and filled (40-60 m by 450 m)
    lf_theodiga_terraces  layback  the slope east of the strip laid back to 0.8 where it was steeper, cut only
    lf_theodiga_quay      bench    the quay 2 m over Lake Theodiga, cut only, its face at 0.8
Each is added to model/data/landforms.json with its outline carried to model px (outline_px, through edit 51's drawn_to_px:
world_map's forward map inverted), px/py its outline's centre, w_m and l_m its box, so core/world 41l reads the benches as
outlined benches (layback is a kind 41l does not draw yet: it lists it in WLAND.skipped). The drawn sphere stamps them itself
(godot/krator/xa_region_ground.gd set_theodiga_terrace), in place of the A+ crest terrace's hand-placed box.

THE PIN. Theodiga (s4zvgepuru) moves from the east bench (edit 53: dam frame 1140, 40) to the shelf's centre (335, 260), with
SETT_MOVED '5.1e54' for a browser holding a saved list. Then re-bake the town table:
    python openworld/xanadu-sphere/tools/bake_town_table.py

    python tools/scale-model/edit_554_theodiga_shelf.py [--dry]
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(HERE, 'model', 'src')
LF = os.path.join(HERE, 'model', 'data', 'landforms.json')
REC = os.path.join(ROOT, 'settlements', 'theodiga', 'world', 'landforms.json')
GODOT_REC = os.path.join(ROOT, 'godot', 'data', 'theodiga', 'landforms.json')
sys.path.insert(0, HERE)
import edit_551_erehwon_rivers as E551      # noqa: E402
import edit_553_theodiga_pin as E553        # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'tools'))
import functools                            # noqa: E402
import world_map as WM                      # noqa: E402
WM.build = functools.lru_cache(maxsize=1)(WM.build)     # edits 51 and 53 rebuild the map for every point: build it once

KEY = '5.1e54'
DATE = '2026-12-14'
ID = 's4zvgepuru'
AXIS = (-228908.0, -62151.0)                # xa_dam.gd AXIS_SPHERE (1:20 drawn)
WAY = (0.389, 0.921)                        # the Alph's way at the axis (xa_dam.site; d), n = (WAY[1], -WAY[0])
SHELF_CENTRE = (335.0, 260.0)               # the town's new centre on the shelf (dam frame)
TOL_M = 5.0


def uw_to_drawn(u, w):
    return (AXIS[0] + u * WAY[1] + w * WAY[0], AXIS[1] - u * WAY[0] + w * WAY[1])


def main():
    dry = '--dry' in sys.argv
    R = json.load(open(REC, encoding='utf-8'))
    assert R['key'] == KEY and R['frame'] == 'theodiga_dam', 'the records are not edit 54\'s'
    assert open(REC, 'rb').read() == open(GODOT_REC, 'rb').read(), 'godot/data/theodiga/landforms.json differs from the records'
    D = json.load(open(LF, encoding='utf-8'))
    have = {r['id'] for r in D['landforms']}
    assert not have & {r['id'] for r in R['landforms']}, 'edit 54 has run already (landforms.json)'
    out = []
    for r in R['landforms']:
        px = []
        for u, w in r['outline_uw']:
            dx, dz = uw_to_drawn(u, w)
            p = E551.drawn_to_px(dx, dz)
            back = E553.forward(*p)
            assert math.hypot(back[0] - dx, back[1] - dz) <= TOL_M, '%s: a point does not come back (%s)' % (r['id'], (u, w))
            px.append([round(float(p[0]), 4), round(float(p[1]), 4)])
        us = [p[0] for p in r['outline_uw']]
        ws = [p[1] for p in r['outline_uw']]
        rec = dict(r)
        rec.update({'outline_px': px, 'px': round(sum(p[0] for p in px) / len(px), 4), 'py': round(sum(p[1] for p in px) / len(px), 4),
                    'w_m': max(us) - min(us), 'l_m': max(ws) - min(ws),
                    'rotation': round(math.degrees(math.atan2(WAY[0], WAY[1])), 2),
                    'edit': KEY, 'note': r['note'] + ' (scale model edit 54, %s; the dam frame: xa_dam.gd)' % DATE})
        out.append(rec)
    D['landforms'].extend(out)
    # the pin
    fs = os.path.join(SRC, '60-settlements.js')
    st = open(fs, encoding='utf-8', newline='').read()
    assert "'%s':" % KEY not in st, 'edit 54 has run already (60-settlements.js)'
    target = uw_to_drawn(*SHELF_CENTRE)
    ppx, ppy = (round(float(v), 3) for v in E551.drawn_to_px(*target))
    back = E553.forward(ppx, ppy)
    err = math.hypot(back[0] - target[0], back[1] - target[1])
    assert err <= TOL_M, 'the pin does not draw at the shelf (%.2f m)' % err
    i = st.index('"id": "%s"' % ID)
    a = st.rindex('{', 0, i)
    rec0, _ = json.JSONDecoder().raw_decode(st, a)
    old = (rec0['px'], rec0['py'])
    n = 0
    j = 0
    while True:
        try:
            j = st.index('"id": "%s"' % ID, j)
        except ValueError:
            break
        a = st.rindex('{', 0, j)
        rec, b = json.JSONDecoder().raw_decode(st, a)
        rec['px'], rec['py'] = ppx, ppy
        rec['notes'] = (rec.get('notes') or '') + (
            ' Moved %s by scale model edit 54 (5.1e54, records only) from %s,%s on the east bench to the shelf beside the dam\'s east '
            'end at the crest (the owner\'s Theodiga province plan: drawn %d,%d, dam frame %d, %d).' % ((DATE,) + tuple(old) +
                                                                                                    tuple(round(v) for v in target) + SHELF_CENTRE))
        new = json.dumps(rec, ensure_ascii=False)
        st = st[:a] + new + st[b:]
        j = a + len(new)        # past the record just written (from a + 1 it found the same id again, for ever)
        n += 1
    head = 'const SETT_MOVED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps([rec], ensure_ascii=False)) + st[k:]
    rep = {'edit': '5.1 edit 54: Theodiga\'s shelf, its slope laid back to 0.8 and the quay; the pin on the shelf (%s)' % DATE,
           'date': DATE, 'key': KEY, 'records_only': True, 'landforms': [{'id': r['id'], 'kind': r['kind'], 'px': r['px'], 'py': r['py']}
                                                                       for r in out],
           'pin': {'id': ID, 'from_px': list(old), 'to_px': [ppx, ppy], 'drawn_target': [round(v, 1) for v in target],
                   'drawn_err_m': round(err, 3), 'copies': n}}
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    if dry:
        print('dry run: nothing written')
        return
    json.dump(D, open(LF, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    open(fs, 'w', encoding='utf-8', newline='').write(st)
    json.dump(rep, open(os.path.join(HERE, 'edit_554_theodiga_shelf.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('written: landforms.json, 60-settlements.js, edit_554_theodiga_shelf.report.json')


if __name__ == '__main__':
    main()
