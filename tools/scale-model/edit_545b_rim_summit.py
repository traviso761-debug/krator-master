"""5.1 edit 45b (2026-12-01): the Rim Post volcano's three summit cells written back, completing edit 45.

settlements/beacon/ground/knoll-patch.json holds the 295 cells d1c7d6682 (2026-11-16) changed, not the three it left
alone: the summit cells 856,1532 (1,579 m, where the Rim Post stands), 856,1531 (1,567 m) and 855,1532 (1,468 m), holes
inside the patch's oval. Edit 45 wrote back the patch only, so those three kept the 11-23 re-run's 1,091-1,316 m: a pit
on the summit (Beacon's verify, Integration 2, 2026-12-01: rimpost-placed base 1,297 m against the layout's 1,578;
rimpost-in-sight 136 m under the ground). Of the 11-16 volcano's cells over 600 m (154), these three were the only ones
still different. The owner's "restore volcano" (2026-12-01) covers them.
The three cells take their 11-16 bytes (R, G) back; the rasters follow (edit 32's finish). Raster only.

Run once: python tools/scale-model/edit_545b_rim_summit.py [--dry]
"""
import json, os, sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P               # noqa: E402
import edit_532_sw_wall_trigemini as T32   # noqa: E402

CELLS = [(856, 1532, 36, 36), (856, 1531, 36, 10), (855, 1532, 35, 46)]   # x, y, R, G as d1c7d6682 has them
SEED = 54502


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if not D.get('edit_545r'):
        sys.exit('edit 45 has not run')
    if D.get('edit_545b'):
        sys.exit('edit 45b has run already')
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    En = E0.copy()
    rep = {'edit': '5.1 edit 45b: the Rim Post volcano summit cells', 'date': '2026-12-01', 'cells': []}
    for x, y, r, g in CELLS:
        assert not (W0[y, x] or whas0[y, x])
        En[y, x] = D['lo'] + (r * 256 + g) / 65535 * (D['hi'] - D['lo'])
        rep['cells'].append({'px': [x, y], 'was_m': round(float(E0[y, x])), 'now_m': round(float(En[y, x]))})
    win = En[1506:1550, 838:870]
    j, i = np.unravel_index(win.argmax(), win.shape)
    rep['summit'] = {'px': [int(838 + i), int(1506 + j)], 'm': round(float(win.max()))}
    print(json.dumps(rep, indent=1))
    assert rep['summit']['px'] == [856, 1532]
    if dry:
        return
    T32.rivers_downhill(D, E0, En, whas0)
    empty = np.zeros(E0.shape, bool)
    rep['reclimate'] = T32.finish(D, E0, En, W0.copy(), whas0, wlev0, whas0.copy(), wlev0.copy(), empty, empty, SEED)
    h = P.raster(D, 'h')
    for x, y, r, g in CELLS:
        assert (int(h[y, x, 0]), int(h[y, x, 1])) == (r, g), (x, y)
    D['edit_545b'] = '5.1 edit 45b'
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_545b_rim_summit.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
