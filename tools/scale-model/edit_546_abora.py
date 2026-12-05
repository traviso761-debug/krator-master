#!/usr/bin/env python3
"""Scale model 5.1, edit 46 (2026-12-03): Mount Abora, the long isle's island cone in Erehwon's lake.

The owner, 2026-12-03 (D11a of openworld/xanadu-sphere/handoffs/00-MASTER.md, relayed by the Xanadu sphere master): move
Mount Abora in from about 34.5 km to about 15-19 km north of Erehwon, on the Sultan's Boulevard axis, so it stands behind the
Pleasure Dome's isle as seen from the Lake Gate quays: an Atitlan-style cone about 3,000 m over the lake (-520 m), its
concave flank running into the water. The spot falls on Grēt-Āil, the long isle; the owner chose (a), "Do A": the long isle
becomes Abora's island cone, keeping the Azure Dream's cove on its south flank and Grēt-Āil's seats where they are.

Abora was never on the model: it stood only in settlements/xanadu/tools/bake_erehwon_station.py's CONES (12,000, -34,500 in
the station frame, the north shore). This edit puts it on the model at Antigravity's point (-1,500, -19,000) in that frame
(metres east and south of Erehwon's pin 841.0,1507.9) = px 840.25,1498.4, 19.1 km from the pin, 4.5 degrees west of north.

The cone (the station bake's own profile): ground = max(model, -520 + RISE * (1 - r/R)^2.15) inside R, so it only raises;
every lake cell it lifts over -520 m turns dry (the isle grows round the cone), the summit cell takes the full rise. Its
foot R = 8.5 km stops short of every Azure Dream seat (settlements/azure-dream targets): the cove's head 845.075,1502.493
(12.4 km), the summit station 844.545,1499.98 (9.2 km), the west-end village 834.72,1498.14 (11.1 km), the north-shore
and east-end villages (22 and 32 km); the script refuses to run if any of them would move.
Then the rasters' usual finish (edit_532's): water levels, lapse, air, rain/class/zone, paint, relight. A landform record
lf_abora (kind stratovolcano) carries the cone for the bakes that draw it.

    python tools/scale-model/edit_546_abora.py [--dry]

Refuses to run twice: D['edit_546'].
"""
import json
import math
import os
import sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P  # noqa: E402
import edit_532_sw_wall_trigemini as T32  # noqa: E402

KEY = '5.1e46'
DATE = '2026-12-03'
SEAT = (841.0, 1507.9)                      # Erehwon's pin, the station frame's origin
M = 2000.0
LAKE = -520.0
CX, CY = SEAT[0] - 1500.0 / M, SEAT[1] - 19000.0 / M   # 840.25, 1498.4
RISE = 3000.0
R_M = 8500.0
EXP = 2.15
KEEP = [('the Azure Dream\'s cove head (isle)', 845.075, 1502.493),
        ('the summit station', 844.545, 1499.98),
        ('the west-end village', 834.72, 1498.14),
        ('the north-shore village', 851.48, 1499.2),
        ('the east-end village', 856.16, 1501.75),
        ('Erehwon', 841.0, 1507.9),
        ('the Pleasure Dome\'s isle', 841.035, 1507.5935)]


def cone(XX, YY):
    r = np.hypot(XX - CX, YY - CY) * M
    t = np.clip(r / R_M, 0.0, 1.0)
    return np.where(r < R_M, LAKE + RISE * (1.0 - t) ** EXP, -1e9)


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if D.get('edit_546'):
        sys.exit('edit_546 has run already (D["edit_546"] = %s)' % D['edit_546'])
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    sh = E0.shape
    YY, XX = np.mgrid[0:sh[0], 0:sh[1]].astype(float)
    C = cone(XX, YY)
    j0, i0 = int(round(CY)), int(round(CX))
    C[j0, i0] = LAKE + RISE                  # the summit cell: the full rise at the model's 2 km
    En = np.maximum(E0, C)
    lifted = En > E0 + 1.0
    newland = whas0 & lifted & (En > np.where(whas0, wlev0, LAKE))
    for name, x, y in KEEP:
        d = math.hypot(x - CX, y - CY) * M
        cells = [(int(math.floor(y)) + a, int(math.floor(x)) + b) for a in (0, 1) for b in (0, 1)]
        assert d >= R_M and not any(lifted[c] for c in cells), '%s would move (%.1f km from the cone)' % (name, d / 1000)
        print('%-40s %5.1f km from the cone, untouched' % (name, d / 1000))
    whas = whas0 & ~newland
    wlev = wlev0.copy()
    W1 = W0 & ~newland
    rep = {'edit': '5.1 edit 46: Mount Abora, the long isle\'s island cone (the owner, 2026-12-03, D11a "Do A")',
           'date': DATE, 'key': KEY, 'centre_px': [round(CX, 3), round(CY, 3)], 'rise_m': RISE, 'base_radius_m': R_M,
           'summit_cell': [i0, j0], 'summit_m': round(float(En[j0, i0])),
           'raised_cells': int(lifted.sum()), 'lake_cells_made_land': int(newland.sum()),
           'isle_before_cells': None, 'isle_after_cells': None}
    from scipy import ndimage as nd
    lab0, _ = nd.label(~whas0); lab1, _ = nd.label(~whas)
    rep['isle_before_cells'] = int((lab0 == lab0[1499, 845]).sum())
    isle = lab1 == lab1[1499, 845]
    rep['isle_after_cells'] = int(isle.sum())
    ys, xs = np.nonzero(isle)
    rep['isle_after_bbox_px'] = [int(xs.min()), int(xs.max()), int(ys.min()), int(ys.max())]
    rep['rivers_kept_downhill'] = T32.rivers_downhill(D, E0, En, whas)
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    if dry:
        return
    w = np.clip((En - E0) / 400.0, 0, 1) * lifted
    rep['reclimate'] = T32.finish(D, E0, En, W1, whas0, wlev0, whas, wlev, np.zeros(sh, bool), np.zeros(sh, bool), 54601,
                                  paint_extra=[(w * 0.35, (92.0, 84.0, 80.0))])
    lf = D['landforms']['landforms']
    lf.append({'id': 'lf_abora', 'kind': 'stratovolcano', 'px': round(CX, 3), 'py': round(CY, 3), 'r_m': R_M,
               'rx_m': R_M, 'rz_m': R_M, 'crest_m': LAKE + RISE, 'water_m': LAKE,
               'note': ('Mount Abora, the long isle\'s island cone (scale model 5.1 edit 46, the owner 2026-12-03: "Do A"): an '
                        'Atitlan-style stratovolcano 3,000 m over Erehwon\'s lake, profile -520 + 3000 (1 - r/R)^2.15 inside '
                        'R 8.5 km, 19.1 km north of Erehwon on the Sultan\'s Boulevard axis, behind the Pleasure Dome\'s isle. '
                        'Grēt-Āil\'s cove, summit station and villages stand outside its foot.')})
    D['edit_546'] = KEY
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_546_abora.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
