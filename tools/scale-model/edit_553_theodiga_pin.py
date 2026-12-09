#!/usr/bin/env python3
"""Scale model 5.1, edit 53 (2026-12-08, records only, key 5.1e53): Theodiga's pin re-seated on the east bench above its dam.

The owner chose site A+ for Theodiga's modern town (2026-12-08, in the Theodiga port session): the east bench above the broken
dam that edit 52 seated in the Alph's gorge, about 320 m (drawn) over the crest. The port session laid the town there
(settlements/theodiga/world/lay_town.js PLACE: x 1140, z 40 in the dam frame, turned -30 degrees). The town table
(openworld/xanadu-sphere/tools/bake_town_table.py) still took Theodiga from its old pin, 908,1535, which xs01's drawn map
draws at -231386,-63749 on ground -539.75: under Lake Theodiga (the reservoir, 10 m under Lake Erehwon's -520).

THE FRAMES. xa_dam.gd's AXIS_SPHERE (-231127, -63303) and the port session's town centre are in xs01's DRAWN metres
(world_map's k30 world, Erehwon drawn where it is). The model's pins and the town table's x, z are not: the table's frame is
linear in px (x = (px - 960) * 2000). So the old "127 km off" was the table's real x against the drawn axis; on the drawn
map the old pin stood 550 m from the axis and the move is 1.35 km drawn. The drawn target goes to px through edit 51's
drawn_to_px (world_map's forward map inverted by Newton), rounded to 0.001 px, and must come back within 5 m.

THE TARGET, drawn: AXIS + 1140 * (0.94, -0.33) + 40 * (0.33, 0.94), the dam frame's x across the river (east) and z down it,
with the river's bearing (0.33, 0.94) as xa_dam.gd gives it: -230042, -63642.

THE SEAT. The table seats a town on the X1 bake's real ground at its pin (1,658 m here); the drawn bake's ground at the drawn
point is about -124 m (version c: real = -520 + (drawn + 520) x sqrt(30)); the port session's town-ground bake reads
-122.6 there. The brief's -151 was the mean of the lots' seats, not the ground at the centre; a drawn height is never written.

Writes tools/scale-model/model/src/60-settlements.js (every copy of the record, and SETT_MOVED '5.1e53' for a browser
holding a saved list) and edit_553_theodiga_pin.report.json. No raster changes, so no model key: test_smodel section 44 is
gated on SETT_MOVED's key. Then re-bake the town table:
    python openworld/xanadu-sphere/tools/bake_town_table.py

    python tools/scale-model/edit_553_theodiga_pin.py [--dry]
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(HERE, 'model', 'src')
sys.path.insert(0, HERE)
import smodel.page as P                     # noqa: E402
import smodel.geom as G                     # noqa: E402
import edit_551_erehwon_rivers as E551      # noqa: E402

KEY = '5.1e53'
DATE = '2026-12-08'
ID = 's4zvgepuru'
OLD = (908, 1535)
AXIS = (-231127.0, -63303.0)                # xa_dam.gd AXIS_SPHERE (edit 52's axis, drawn)
RIVER = (0.33, 0.94)                        # xa_dam.gd: the Alph's bearing at the axis (drawn x, z)
PLACE = (1140.0, 40.0)                      # lay_town.js PLACE: across the river (east), down it (dam frame, drawn m)
TARGET = (round(AXIS[0] + PLACE[0] * RIVER[1] + PLACE[1] * RIVER[0]),
          round(AXIS[1] - PLACE[0] * RIVER[0] + PLACE[1] * RIVER[1]))   # -230042, -63642
TOL_M = 5.0                                 # the drawn round trip
SULTANATE = 'rmufcgvtxatfx'


def forward(px, py):
    """model px -> xs01's drawn metres (world_map's forward map)"""
    sys.path.insert(0, os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'tools'))
    import world_map as WM
    W = WM.build()
    d = W.forward(np.array([(px - 960.0) * 2000.0]), np.array([(py - 1540.0) * 2000.0]))[:, 0]
    return float(d[0]), float(d[1])


def drawn_ground(x, z):
    """xs01's drawn bake's ground at a drawn point (the median of its 16 m samples within 48 m), or None without the bake"""
    import zlib
    base = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn')
    try:
        lo, hi = json.load(open(os.path.join(base, 'index.json'), encoding='utf-8'))['h_range']
        i, j = int(math.floor(x / 16000.0)), int(math.floor(z / 16000.0))
        raw = zlib.decompress(open(os.path.join(base, 'tiles', 't_%d_%d_h.z' % (i, j)), 'rb').read())
    except OSError:
        return None
    H = np.frombuffer(raw, '<u2').reshape(1001, 1001).astype(float) / 65535.0 * (hi - lo) + lo
    ci, cj = (x - i * 16000.0) / 16.0, (z - j * 16000.0) / 16.0
    v = [H[b, a] for b in range(int(cj) - 3, int(cj) + 5) for a in range(int(ci) - 3, int(ci) + 5) if math.hypot(a - ci, b - cj) <= 3.0]
    return round(float(np.median(v)), 1)


def main():
    dry = '--dry' in sys.argv
    fs = os.path.join(SRC, '60-settlements.js')
    st = open(fs, encoding='utf-8', newline='').read()
    assert "'%s':" % KEY not in st, 'edit 53 has run already (60-settlements.js)'
    assert TARGET == (-230042, -63642), TARGET
    px, py = (round(float(v), 3) for v in E551.drawn_to_px(*TARGET))
    back = forward(px, py)
    err = math.hypot(back[0] - TARGET[0], back[1] - TARGET[1])
    assert err <= TOL_M, 'the pin does not draw at the target (%.2f m)' % err
    D = P.load()
    E, _ = P.heights(D)
    whas, wlev = P.water_levels(D)
    E = np.asarray(E, float)
    ix, iy = int(round(px)), int(round(py))
    assert not whas[iy, ix], 'the new pin is in the water'
    sult = G.poly([tuple(p) for p in next(r for r in P.regions() if r['id'] == SULTANATE)['points']], 1.0, 1.0, E.shape)
    assert sult[iy, ix], 'the new pin is outside the Sultanate'
    real_g = round(float(E[iy, ix]), 1)
    old_d = forward(*OLD)
    old = '"id": "%s", "name": "Theodiga", "type": "arcology", "px": %d, "py": %d,' % ((ID,) + OLD)
    n = st.count(old)
    assert n >= 1, 'Theodiga\'s record is not where edit 53 expects it'
    st = st.replace(old, '"id": "%s", "name": "Theodiga", "type": "arcology", "px": %s, "py": %s,' % (ID, px, py))
    i = st.rindex('{', 0, st.index('"id": "%s"' % ID))
    rec, _ = json.JSONDecoder().raw_decode(st, i)
    rec['notes'] = ((rec.get('notes') or '') + (' ' if rec.get('notes') else '') + (
        'Moved %s by scale model edit 53 (5.1e53, records only; the owner\'s site A+) from %d,%d, which xs01\'s drawn map drew '
        'under Lake Theodiga, to the east bench above the broken dam (edit 52), where the Theodiga port session laid the modern '
        'town (settlements/theodiga/world/lay_town.js, x 1140, z 40 in the dam frame): drawn at %d,%d, 1.14 km east of the '
        'dam\'s axis and about 320 m over its crest.' % ((DATE,) + OLD + TARGET)))
    j = 0
    for k in range(n):
        j = st.index('"id": "%s"' % ID, j)
        a = st.rindex('{', 0, j)
        _, b = json.JSONDecoder().raw_decode(st, a)
        st = st[:a] + json.dumps(rec, ensure_ascii=False) + st[b:]
        j = a + 1
    head = 'const SETT_MOVED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps([rec], ensure_ascii=False)) + st[k:]
    rep = {'edit': '5.1 edit 53: Theodiga\'s pin re-seated on the east bench above its dam (the owner\'s site A+, %s)' % DATE,
           'date': DATE, 'key': KEY, 'records_only': True, 'id': ID,
           'from_px': list(OLD), 'to_px': [px, py],
           'drawn_target': list(TARGET), 'drawn_back': [round(v, 2) for v in back], 'drawn_err_m': round(err, 3),
           'drawn_old': [round(v, 1) for v in old_d], 'drawn_move_m': round(math.hypot(TARGET[0] - old_d[0], TARGET[1] - old_d[1]), 1),
           'drawn_from_axis_m': round(math.hypot(TARGET[0] - AXIS[0], TARGET[1] - AXIS[1]), 1),
           'table_frame_xz': [round((px - 960.0) * 2000.0, 1), round((py - 1540.0) * 2000.0, 1)],
           'model_ground_m': real_g, 'drawn_ground_m': drawn_ground(*TARGET),
           'drawn_ground_note': 'xs01\'s drawn bake, raw; the port session\'s town-ground bake reads -122.6 (its -151 was the lots\' mean seat)',
           'copies': n}
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    if dry:
        print('dry run: nothing written')
        return
    open(fs, 'w', encoding='utf-8', newline='').write(st)
    json.dump(rep, open(os.path.join(HERE, 'edit_553_theodiga_pin.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('written: 60-settlements.js, edit_553_theodiga_pin.report.json')


if __name__ == '__main__':
    main()
