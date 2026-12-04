#!/usr/bin/env python3
"""Scale model 5.1, edit 50 (2026-12-04, key 5.1e50): the strait between Mount Abora and Phēr widened; Phēr's shore moved 4 km north.

The owner, 2026-12-04, on the Xanadu sphere's 1:30 strip shots: "mt abora looks too thin it needs a proper cone, the island
may need to move closer to the lake center" (the cone is the sphere's ground session's, through Abora's lens). Asked here, with
the model's numbers (the isle's cone already at the lake's water centroid, 840.1,1499.2; 6 km of water at the pinch between
Phēr's headland and Abora's north-east foot, 8 km north of the cone), the owner chose "Widen the north strait".

Phēr's shore is one ensemble, built by edit_517_pher.py and the Phēr session: the town on the bench at the caldera wall's foot
(843,1491, -447 m), the headland and the cove's east point (lf_pher_*), and the Swīṭ Siṭrīm down its ravine to the cove's head.
So it moves whole, not cell by cell (the pitfalls: restore or keep features whole): a warp in y over a window of the north shore,
x 838-846 (half the shift at x 837 and 847):
- Rows from 1489 down take the ground and water 2 cells south of them (the bench, its lip, the cove and the strait move up 4 km
  exactly, sampled on whole cells, so every value is a cell that was there).
- The wall above eases the shift in, from 0 at row 1481 to 2 at row 1489 (smoothstep): the rim plain does not move, the wall
  steepens a little.
- Rows 1493-1494 take the strait's own water (row 1494's bed), and nothing south of row 1494 moves: Abora's isle and every cell
  of edit 49 stay as they are.
- The pin, the three headland records and the stream's course go through the same warp (Phēr 843,1491 -> 843,1489).
Phēr's ground is the same: the pin's four cells hold the values they held, 2 cells north. The strait at the pinch (x 842) goes
from 6 km to 10 km; north of the cone (x 840) from 8 to 12 km.

Owed downstream (this edit does not touch them; listed in the README): Phēr's own plans and pages (settlements/pher,
openworld/towns/pher/town.json, xanadu-north-shore's plan and verify, core/region/data/xan-tune.js, tools/route_tracks/xanadu.json,
openworld/SITES.json), and the re-cuts.

    python tools/scale-model/edit_550_pher_strait.py [--dry]

Refuses to run twice (D['edit_550']) or without edit 49 (D['edit_549']).
"""
import json
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P  # noqa: E402
import edit_532_sw_wall_trigemini as T32  # noqa: E402

KEY = '5.1e50'
DATE = '2026-12-04'
SRC = os.path.join(HERE, 'model', 'src')
# ---- every name and number of the edit, in one table
SHIFT = 2.0                                  # cells north
COLS = {837: 0.5, 838: 1.0, 839: 1.0, 840: 1.0, 841: 1.0, 842: 1.0, 843: 1.0, 844: 1.0, 845: 1.0, 846: 1.0, 847: 0.5}
ROW_EASE = (1481, 1489)                      # the wall: the shift eases in from 0 at 1481 to full at 1489
ROW_STRAIT = 1494                            # the last row that moves; rows past the source's reach take this row's water
PHER_ID, PHER_OLD, PHER_NEW = 'spher0north1', (843, 1491), (843, 1489)
LANDFORMS = ('lf_pher_headland', 'lf_pher_headland_tip', 'lf_pher_east_point')
RIVER = 'r_pher_swit'
UNTOUCHED = [('Ōlḍ-Thalaba', 860, 1496), ('Erehwon', 841, 1507), ('Thalaba', 840, 1463), ('Grēṭ-Āil', 845, 1502)]


def sstep(a, b, x):
    t = min(max((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3 - 2 * t)


def shift(x, y):
    """How many cells north the ground at row y (the new row) of column x comes from."""
    w = COLS.get(int(round(x)), 0.0)
    if w == 0.0 or y > ROW_STRAIT:
        return 0.0
    return SHIFT * w * sstep(ROW_EASE[0], ROW_EASE[1], y)


def new_y(x, y_old):
    """A record's new row: the y whose source is y_old (shift grows with y, so y + shift(y) is monotonic)."""
    lo, hi = y_old - SHIFT - 1, y_old + 0.0
    for _ in range(60):
        mid = (lo + hi) / 2
        if mid + shift(x, mid) < y_old:
            lo = mid
        else:
            hi = mid
    return round((lo + hi) / 2, 3)


def warp(E0, whas0, wlev0):
    En, whas, wlev = E0.copy(), whas0.copy(), wlev0.copy()
    for x in COLS:
        for y in range(ROW_EASE[0], ROW_STRAIT + 1):
            s = shift(x, y)
            ys = y + s
            if ys > ROW_STRAIT:                   # past the strait's last row: the strait's own water
                assert whas0[ROW_STRAIT, x], 'row %d at x %d is not water' % (ROW_STRAIT, x)
                En[y, x], whas[y, x], wlev[y, x] = E0[ROW_STRAIT, x], True, wlev0[ROW_STRAIT, x]
                continue
            j = int(np.floor(ys)); f = ys - j
            near = j if f < 0.5 else j + 1
            whas[y, x], wlev[y, x] = whas0[near, x], wlev0[near, x]
            if f < 1e-9 or whas0[j, x] != whas0[min(j + 1, E0.shape[0] - 1), x]:
                En[y, x] = E0[near, x]
            else:
                En[y, x] = E0[j, x] * (1 - f) + E0[j + 1, x] * f
    return En, whas, wlev


def strait_km(whas, x, y0=1484, y1=1500):
    """The water's width (km) between the north shore and the isle in column x: the run of water holding row 1494."""
    if not whas[1494, x]:
        return 0.0
    a = b = 1494
    while a - 1 >= y0 and whas[a - 1, x]:
        a -= 1
    while b + 1 <= y1 and whas[b + 1, x]:
        b += 1
    return (b - a + 1) * 2.0


def records(D, dry):
    rep = {}
    for lf in D['landforms']['landforms']:
        if lf['id'] in LANDFORMS:
            old = lf['py']
            lf['py'] = new_y(lf['px'], old)
            lf['note'] += ' Moved %.2f km north with Phēr\'s shore by edit 50 (5.1e50, %s: the strait widened).' % ((old - lf['py']) * 2, DATE)
            rep[lf['id']] = [lf['px'], old, lf['py']]
    rv = next(r for r in D['rivers'] if r['id'] == RIVER)
    old_px = [list(p) for p in rv['px']]
    rv['px'] = [[x, new_y(x, y)] for x, y in rv['px']]
    rv['to']['at_px'] = list(rv['px'][-1])
    d = sum(np.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(rv['px'][:-1], rv['px'][1:])) * 2.0
    rv['length_km'] = round(d + (rv['length_km'] - sum(np.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(old_px[:-1], old_px[1:])) * 2.0), 1)
    rv['note'] += ' Its ravine and mouth moved 4 km north with Phēr\'s shore (edit 50, 5.1e50, %s).' % DATE
    rep[RIVER] = {'mouth_old': old_px[-1], 'mouth_new': rv['px'][-1], 'length_km': rv['length_km']}
    # the pin: defSetts, SETT_ADDED's copy, and SETT_MOVED for browsers holding a saved list
    fs = os.path.join(SRC, '60-settlements.js')
    st = open(fs, encoding='utf-8', newline='').read()
    assert "'%s':" % KEY not in st, 'edit 50 has run already (60-settlements.js)'
    old = '"id": "%s", "name": "Phēr", "type": "town", "px": %d, "py": %d,' % ((PHER_ID,) + PHER_OLD)
    n = st.count(old)
    assert n >= 1, 'Phēr\'s record is not where edit 50 expects it'
    st = st.replace(old, '"id": "%s", "name": "Phēr", "type": "town", "px": %d, "py": %d,' % ((PHER_ID,) + PHER_NEW))
    i = st.index('"id": "%s"' % PHER_ID)
    i = st.rindex('{', 0, i)
    rec, _ = json.JSONDecoder().raw_decode(st, i)
    rec['notes'] = rec.get('notes', '') + (' Moved 4 km north (843,1491 -> 843,1489) with its shore, headland, cove and stream by scale '
                                           'model edit 50 (5.1e50, the owner %s: "widen the north strait" between Phēr and Mount Abora, '
                                           'from 6 to 10 km), the ground under it the same.' % DATE)
    # write the note into every copy
    for k in range(n):
        j = st.index('"id": "%s"' % PHER_ID, 0 if k == 0 else j + 1)
        a = st.rindex('{', 0, j)
        _, b = json.JSONDecoder().raw_decode(st, a)
        st = st[:a] + json.dumps(rec, ensure_ascii=False) + st[b:]
        j = a + 1
    head = 'const SETT_MOVED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps([rec], ensure_ascii=False)) + st[k:]
    rep['pin'] = {'copies': n, 'from': list(PHER_OLD), 'to': list(PHER_NEW)}
    if not dry:
        open(fs, 'w', encoding='utf-8', newline='').write(st)
    return rep


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if D.get('edit_550'):
        sys.exit('edit_550 has run already (D["edit_550"] = %s)' % D['edit_550'])
    if not D.get('edit_549'):
        sys.exit('edit_550 needs edit 49 first')
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    En, whas, wlev = warp(E0, whas0, wlev0)
    W1 = (W0 & ~(~whas & whas0)) | (whas & ~whas0)
    ch = (np.abs(En - E0) > 0.5) | (whas != whas0)
    ys, xs = np.nonzero(ch)
    assert xs.min() >= min(COLS) and xs.max() <= max(COLS) and ys.min() >= ROW_EASE[0] and ys.max() <= ROW_STRAIT
    (ox, oy), (nx, ny) = PHER_OLD, PHER_NEW
    assert all(abs(float(En[ny + a, nx + b] - E0[oy + a, ox + b])) < 0.5 and whas[ny + a, nx + b] == whas0[oy + a, ox + b]
               for a in (0, 1) for b in (0, 1)), 'Phēr\'s ground did not move whole'
    assert not whas[ny, nx]
    for name, x, y in UNTOUCHED:
        assert not ch[y, x], name
    rep = {'edit': '5.1 edit 50: the strait between Mount Abora and Phēr widened, Phēr\'s shore 4 km north (the owner, %s)' % DATE,
           'date': DATE, 'key': KEY, 'cells_changed': int(ch.sum()),
           'land_to_water': int((whas & ~whas0).sum()), 'water_to_land': int((~whas & whas0).sum()),
           'strait_km': {str(x): [strait_km(whas0, x), strait_km(whas, x)] for x in range(836, 849)},
           'pher_cells_m': [round(float(En[ny + a, nx + b])) for a in (0, 1) for b in (0, 1)]}
    rep.update(records(D, dry))
    rep['rivers_kept_downhill'] = T32.rivers_downhill(D, E0, En, whas)
    assert all(abs(float(En[ny + a, nx + b] - E0[oy + a, ox + b])) < 0.5 for a in (0, 1) for b in (0, 1)), "the stream cut Phēr's ground"
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    for y in range(1480, 1498):
        print(y, ' '.join('    ~' if whas[y, x] else '%5d' % int(En[y, x]) for x in range(834, 852)))
    if dry:
        return
    rep['reclimate'] = T32.finish(D, E0, En, W1, whas0, wlev0, whas, wlev, np.zeros(En.shape, bool), np.zeros(En.shape, bool), 55001)
    D['edit_550'] = KEY
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_550_pher_strait.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
