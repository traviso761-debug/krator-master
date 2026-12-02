"""5.1 edit 45 (2026-12-01): the Rim Post's volcano restored at 856,1532, the Lake of the Vale kept as it is.

The Beacon's Rim Post stands on the middle Erewhon volcano's summit, 17 km north-north-east of the lamp, as the model
had it on 2026-11-16 (d1c7d6682: edit 7 kept an oval round 854,1540 out of its rim lowering; settlements/beacon/ground/
knoll-patch.json holds those 295 cells). The 11-23 re-run (9debd70f7) carried edit_517_vale_ring.py, which pressed the
lake's south shore and rim north, the volcano with them: its summit went to about 856,1524 on the new south rim, and
only 101 of the 295 cells still matched. settlements/beacon's verify failed rimpost-placed.

The owner, 2026-12-01: "restore volcano"; asked how (put the volcano back, lower the copy on the new rim to an ordinary
slope from the shore, so the lake keeps its thinner shoreline; or paste only the old cells, leaving two summits; or
undo the shift there, widening the lake again), chose the first.
1. The knoll patch's 295 cells are written back byte for byte.
2. The moved summit (the ground over 900 m joined to 856,1524, outside the patch, and one cell round it on land) is
   filled as a membrane between the shore and the restored knoll, with a little seeded relief, so the slope rises from
   the water to the volcano's north foot. Water and the lake's level are not touched.
3. The rasters follow (edit_532's finish: lapse, rain, class, zone, paint, relight). Raster only, no record, no key.

Run once: python tools/scale-model/edit_545_rim_volcano.py [--dry]
"""
import json, os, sys

import numpy as np
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P               # noqa: E402
import edit_532_sw_wall_trigemini as T32   # noqa: E402

PATCH = os.path.join(ROOT, 'settlements', 'beacon', 'ground', 'knoll-patch.json')
MOVED_AT = (856, 1524)      # the moved summit
BOX = (838, 870, 1506, 1550)
SEED = 54501


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    h = P.raster(D, 'h').astype(np.int64)
    cells = json.load(open(PATCH, encoding='utf-8'))['cells']
    pm = np.zeros(E0.shape, bool)
    want = np.zeros(E0.shape)
    same = 0
    for x, y, r, g in cells:
        pm[y, x] = True
        want[y, x] = D['lo'] + (r * 256 + g) / 65535 * (D['hi'] - D['lo'])
        same += int(h[y, x, 0] == r and h[y, x, 1] == g)
    if same == len(cells):
        sys.exit('edit 45 has run already (the knoll patch matches the model)')
    assert not (W0[pm] | whas0[pm]).any(), 'a knoll cell is water'
    En = E0.copy()
    En[pm] = want[pm]

    x0, x1, y0, y1 = BOX
    inbox = np.zeros(E0.shape, bool); inbox[y0:y1, x0:x1] = True
    hi = inbox & (E0 > 900.0) & ~pm & ~W0
    lab, _ = nd.label(hi)
    core = lab == lab[MOVED_AT[1], MOVED_AT[0]]
    assert core.any() and lab[MOVED_AT[1], MOVED_AT[0]] > 0
    zone = nd.binary_dilation(core, iterations=1) & inbox & ~pm & ~W0 & ~whas0
    # the membrane: Jacobi on the zone, its edge held (the restored knoll, the shore's ground, the ribs round it)
    F = En.copy()
    F[zone] = np.nan
    F[zone] = np.nanmean(np.where(nd.binary_dilation(zone) & ~zone, En, np.nan))
    for _ in range(3000):
        a = F.copy()
        a[zone] = 0.25 * (F[np.roll(zone, -1, 0)] + F[np.roll(zone, 1, 0)] + F[np.roll(zone, -1, 1)] + F[np.roll(zone, 1, 1)])
        if np.abs(a[zone] - F[zone]).max() < 0.01:
            F = a
            break
        F = a
    rng = np.random.default_rng(SEED)
    rel = nd.gaussian_filter(rng.standard_normal(E0.shape), 0.9)
    rel = rel / (np.abs(rel[zone]).max() or 1) * 35.0
    En[zone] = F[zone] + rel[zone]

    summit = float(En[pm].max())
    sj, si = np.unravel_index(np.where(pm, En, -1e9).argmax(), En.shape)
    win = En[y0:y1, x0:x1]
    bj, bi = np.unravel_index(win.argmax(), win.shape)
    rep = {'edit': '5.1 edit 45: the Rim Post volcano restored, the lake kept', 'date': '2026-12-01',
           'patch_cells_written': len(cells), 'patch_cells_matching_before': same,
           'summit': {'px': [int(si), int(sj)], 'm': round(summit)},
           'moved_summit_cells_lowered': int(zone.sum()), 'moved_summit_was_m': round(float(E0[core].max())),
           'zone_now_max_m': round(float(En[zone].max())), 'zone_lowered_m_max': round(float((E0 - En)[zone].max())),
           'box_top': {'px': [int(x0 + bi), int(y0 + bj)], 'm': round(float(win.max()))},
           'land_changed_cells': int((np.abs(En - E0) > 1).sum())}
    print(json.dumps(rep, indent=1))
    assert (x0 + bi, y0 + bj) == (int(si), int(sj)), 'the restored summit is not the top of its ground'
    if dry:
        return
    W1 = W0.copy()
    T32.rivers_downhill(D, E0, En, whas0)
    empty = np.zeros(E0.shape, bool)
    rep['reclimate'] = T32.finish(D, E0, En, W1, whas0, wlev0, whas0.copy(), wlev0.copy(), empty, empty, SEED)
    D['edit_545'] = '5.1 edit 45'      # test_smodel's lake check reads the middle volcano at its restored summit
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_545_rim_volcano.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
