#!/usr/bin/env python3
"""Scale model 5.1, edit 46 (2026-12-02; written on godot-unity as edit 45, renumbered in its merge into main 2026-12-03: main's edit 45 is the Rim Post volcano): three Benchhold-sized lower/warmer benches on the
tableland east of Wildcat and the South Rim, plus Kraghoul western raider pueblo and the
five Warden Tribe cliff-bridging towns.

The owner, 2026-12-02 (openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md):
  - Carve three Benchhold-sized (~32-36 x 20 km, +750..+1,180 m) lower/warmer temperate
    benches: Sunstep Bench (482,1474) on the SE flank of the Wildcat tableland, Draco-Wall
    Bench (568,1564) and Gila-Wall Bench (672,1592) along the South Rim wall, with stepped
    mid-wall ledges behind the two South Rim benches for the Warden cliff-bridging towns.
  - Register Kraghoul (372,1514), Sunstep Bench (482,1474), and the 5 Warden Tribe towns
    (Cleft-Town, High-Eave, Vent-Gallery, Sun-Shelf, Spire-Ledge) in 60-settlements.js.

    python tools/scale-model/edit_546_south_rim_benches.py [--dry]

Refuses to run twice: D['edit_546'] and SETT_ADDED['5.1e45'].
"""
import json
import math
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P  # noqa: E402
import smodel.geom as G  # noqa: E402
import edit_532_sw_wall_trigemini as T32  # noqa: E402

SRC = os.path.join(HERE, 'model', 'src')
KEY = '5.1e45'
DATE = '2026-12-02'

# (id, cx, cy, rx, ry, target_m, slope_x_m_per_px, slope_y_m_per_px, rain_mm)
BENCHES = [
    ('bench_wildcat_east', 482.0, 1474.0, 9.0, 5.0, 960.0, -14.0, -16.0, 820.0),
    ('bench_srim_west',    568.0, 1564.0, 8.0, 5.0, 950.0,   0.0,  22.0, 960.0),
    ('bench_srim_east',    672.0, 1592.0, 9.0, 5.0, 920.0,  -4.0,  20.0, 980.0),
    # Narrow mid-wall spring ledges behind the two South Rim benches for High-Eave & Sun-Shelf
    ('ledge_high_eave',    568.0, 1572.0, 5.5, 2.5, 1460.0,  0.0,  30.0, 1080.0),
    ('ledge_sun_shelf',    674.0, 1602.0, 6.0, 2.5, 1440.0,  0.0,  28.0, 1100.0),
]

PINS = [
    ('skraghoul001', 'Kraghoul', 'village', 372, 1514, 'Fellgangs',
     "~500 people: western Fellgang-Kimr raider pueblo on the SW Labyrinth rim saddle (completing the Wildcat -> Skalphorn -> Kraghoul arc). Known to accept Dalab refugees including the occasional Giant (the owner, 2026-12-02; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)."),
    ('ssunstep0001', 'Sunstep Bench', 'village', 482, 1474, 'Fellgangs',
     "~450 people: Benchhold-sized lower/warmer temperate bench (+960 m) on the SE flank of the Wildcat tableland overlooking the Cthonos fjord; sheltered winter pasture, grain and melinbru terrace (the owner, 2026-12-02; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)."),
    ('swardcleft01', 'Cleft-Town', 'town', 524, 1556, 'Warden Tribe',
     "~1,100 people: western Warden Tribe cliff-bridging town (+1,684 m) facing Cthonos; descended from the Hall of Heroes, blending Indian rock-cut chaitya portals, Southwestern cliff-pueblo rooms/kivas, and ochre-roofed 8-sided covered platforms (the owner, 2026-12-02; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)."),
    ('swardheave01', 'High-Eave', 'town', 568, 1572, 'Warden Tribe',
     "~2,200 people: western Warden Tribe capital bridging Draco-Wall Bench (568,1564, +950 m) across a mid-wall spring bench (+1,460 m) to upper pastures via stair-streets and counterweight basket-hoists; sends civic heroes back west to the Hall of Heroes (the owner, 2026-12-02; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)."),
    ('swardvent001', 'Vent-Gallery', 'village', 612, 1584, 'Warden Tribe',
     "~750 people: Warden Tribe 2-bench stair-town and signal gallery (+1,255 m) clinging above The Tubes bore-lip (LEY-5) along the South Rim cliff-road (the owner, 2026-12-02; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)."),
    ('swardsunsh01', 'Sun-Shelf', 'town', 674, 1602, 'Warden Tribe',
     "~2,600 people: eastern Warden Tribe capital bridging Gila-Wall Bench (672,1592, +920 m) across a mid-wall cistern bench (+1,440 m) to upper pastures; renowned for mist tea, saffron, wallhemp hoists, and ochre-roofed 8-sided platforms (the owner, 2026-12-02; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)."),
    ('swardspire01', 'Spire-Ledge', 'village', 708, 1598, 'Warden Tribe',
     "~900 people: easternmost Warden Tribe bench-bridging market and hoist-station (+1,638 m) trading mist tea, bench produce and wallhemp rope with Iguana and The Pile / Loj Nahn (the owner, 2026-12-02; openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md)."),
]


def line_json(txt, prefix):
    i = txt.index(prefix) + len(prefix)
    j = txt.index(';\n', i)
    return i, j, json.loads(txt[i:j])


def koeppen(tw, tc, tm, pr):
    if tw < 10.0:
        return 'ET' if tw > 0.0 else 'EF'
    if pr < 20.0 * tm + 140.0:
        return 'BSk'
    return ('C' if tc > -3.0 else 'D') + 'f' + ('a' if tw >= 22.0 else ('b' if tw >= 14.0 else 'c'))


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if D.get('edit_546'):
        sys.exit('edit_546 has run already (D["edit_546"] = %s)' % D['edit_546'])
    fs = os.path.join(SRC, '60-settlements.js')
    txt = open(fs, encoding='utf-8', newline='').read()
    if ("'%s':" % KEY) in txt:
        sys.exit('SETT_ADDED %s already present in 60-settlements.js' % KEY)

    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    sh = E0.shape
    codes = T32.codes_of(D)
    YY, XX = np.mgrid[0:sh[0], 0:sh[1]]

    En = E0.copy()
    w_all = np.zeros(sh, dtype=float)
    rain_target = np.zeros(sh, dtype=float)
    bench_rep = {}

    for bid, cx, cy, rx, ry, tm, sx, sy, rmm in BENCHES:
        dx = (XX - cx) / rx
        dy = (YY - cy) / ry
        # Superellipse p=3 for crisp Benchhold-like shelf with feathered rim
        r = (np.abs(dx) ** 3 + np.abs(dy) ** 3) ** (1.0 / 3.0)
        w = (1.0 - G.sstep(0.72, 1.28, r)) * (~whas0).astype(float)
        tgt = tm + (XX - cx) * sx + (YY - cy) * sy
        En = En * (1.0 - w) + tgt * w
        rain_target = np.maximum(rain_target, rmm * w)
        w_all = np.maximum(w_all, w)
        m = w > 0.5
        bench_rep[bid] = {
            'center': [cx, cy],
            'cells': int(m.sum()),
            'km2': int(m.sum()) * 4,
            'elev_was_median': round(float(np.median(E0[m]))) if m.any() else None,
            'elev_now_median': round(float(np.median(En[m]))) if m.any() else None,
        }

    # Keep water levels and rivers consistent
    W1 = W0.copy()
    whas, wlev = whas0.copy(), wlev0.copy()
    fixed = 0
    for r in D.get('rivers', []):
        pts = r.get('pts') or []
        prev = None
        for pt in pts:
            ix, iy = int(round(pt[0])), int(round(pt[1]))
            if 0 <= iy < sh[0] and 0 <= ix < sh[1]:
                if prev is not None and w_all[iy, ix] > 0.05 and En[iy, ix] > prev:
                    En[iy, ix] = prev
                    fixed += 1
                prev = En[iy, ix]

    moved = np.abs(En - E0) > 1.0
    rep = {
        'edit': '5.1 edit 46: South Rim & East-Wildcat warm benches, Kraghoul & Warden Tribe (2026-12-02)',
        'date': DATE,
        'key': KEY,
        'moved_cells': int(moved.sum()),
        'benches': bench_rep,
        'rivers_kept_downhill': fixed,
    }

    # Validate settlement pin additions
    i_s, j_s, setts = line_json(txt, 'const defSetts = ')
    sby = {x['id']: x for x in setts}
    added = []
    for sid, name, typ, px, py, pol, note in PINS:
        assert sid not in sby and sid not in txt, 'duplicate pin: ' + sid
        rec = {
            'id': sid, 'name': name, 'type': typ, 'px': px, 'py': py,
            'notes': note, 'createdAt': DATE + 'T00:00:00.000Z', 'polity': pol,
        }
        setts.append(rec)
        added.append(rec)
        print('%-20s %4d,%4d  was=%6.0f m  now=%6.0f m' % (name, px, py, E0[py, px], En[py, px]))
    rep['pins_added'] = [a['name'] for a in added]

    if dry:
        print(json.dumps(rep, ensure_ascii=False, indent=1))
        return

    def rain_set(rain):
        return rain * (1.0 - w_all * 0.75) + np.maximum(rain, rain_target) * (w_all * 0.75)

    def after_reclimate(D_, rain, cls, zon):
        T_ = {k: P.raster(D_, k, 'L').astype(float) - 90.0 for k in ('tm', 'tw', 'tc')}
        O = codes.index('O')
        for j, i in zip(*np.nonzero((w_all > 0.35) & ~whas & (cls != O) & (T_['tm'] > -89.0))):
            nc = koeppen(T_['tw'][j, i], T_['tc'][j, i], T_['tm'][j, i], rain[j, i])
            if nc in codes:
                cls[j, i] = codes.index(nc)
        return rain, cls, zon

    verdure = w_all * 0.45
    none = np.zeros(sh, bool)
    rep['reclimate'] = T32.finish(
        D, E0, En, W1, whas0, wlev0, whas, wlev, none, none, 54501,
        rain_set=rain_set, after_reclimate=after_reclimate,
        paint_extra=[(verdure, (78.0, 114.0, 62.0))],
    )
    D['edit_546'] = KEY
    P.save(D)

    txt = txt[:i_s] + json.dumps(setts, ensure_ascii=False) + ';' + txt[j_s + 1:]
    head = 'const SETT_ADDED={\n'
    k_ = txt.index(head) + len(head)
    txt = txt[:k_] + ("    '%s':%s,\n" % (KEY, json.dumps(added, ensure_ascii=False))) + txt[k_:]
    open(fs, 'w', encoding='utf-8', newline='\n').write(txt)

    out_rep = os.path.join(HERE, 'edit_546_south_rim_benches.report.json')
    json.dump(rep, open(out_rep, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    print('saved')


if __name__ == '__main__':
    main()
