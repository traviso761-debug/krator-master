#!/usr/bin/env python3
"""Scale model 5.1, edit 49 (2026-12-04, key 5.1e49): Mount Abora's island made hilly, with spurs, gullies and a flank cone.

The owner, 2026-12-04: "We may need to make the rest of Mt Abora's island more hilly / ridge lines, to be more realistic."
Edit 46 raised Abora's cone (summit 840,1498 at 2,480 m, 3,000 m over Erehwon's lake at -520 m) on Grēṭ-Āil, the long isle.
Outside the cone's four cells the isle stayed the old isle's platform, flat at -220 to -330 m, and the Xanadu sphere's ground
(01) showed a perfect cone on a plain. This edit gives the isle the landform of an eroded stratovolcano's island:

- **Spurs**: seven radial ridges down the cone's flanks (SPURS: bearing, length). Each spur's crest falls as
  -520 + 3000 (1 - r / 10 km)^1.8: about 680 m at 4 km, 60 m at 6 km, gone into the platform by 8 km, a Gaussian 1.5 km
  wide across it. Only raises.
- **Gullies** between the spurs: the flank's cells 3-7.5 km out, away from every spur (more than 30 degrees off one), are
  lowered up to 180 m (at 4.5 km, tapering both ways), never below 60 m over the lake, and only where they stand 150 m
  over it.
- **The east cone** (FLANK_CONES): a parasitic cone on the isle's spine 16 km east of the summit, its crest 380 m (900 m over
  the lake), 4.5 km round, between the Azure Dream's summit station and the north-shore village.
- **The east ridge** (RIDGES): a lava-flow ridge from the east cone's flank east along the isle's spine to above the east
  end, its crest 120 m falling to -140 m, 1.6 km wide.
- **Held, byte for byte**: the summit and its first ring of cells (the cone itself); the Dream Road's corridor from the cove
  head to the summit station (x 844-846, y 1499-1503: the signal line's lamp, relay and the Hall all stand on it); the 2 x 2
  cells under every seat (HOLD_SEATS: Grēṭ-Āil's pin, the summit station, the three villages, Phēr, Erehwon, Ōlḍ-Thalaba).
- Only the isle's own dry cells change: no lake cell, no other land (Phēr's north shore, Erehwon) moves, and every changed
  cell stays dry (at least 60 m over the lake), so the shoreline is the same cell for cell.

The isle is an island on the model: three cells of water (about 6 km) part the cone's north foot from Phēr's shore. The
"peninsula with Phēr at its root" the sphere's compressed view showed is the compression closing that strait, not the model.

The record lf_abora (kind stratovolcano, a raster kind core/world/41l reads and does not draw again) takes `spurs`,
`flank_cones` and `ridges`, in px and metres, so a bake at 1:1 can sharpen the same lines the 2 km cells hold.
Then the rasters' usual finish (edit_532's): water levels, lapse, air, rain/class/zone, paint, relight.

    python tools/scale-model/edit_549_abora_ridges.py [--dry]

Refuses to run twice: D['edit_549']. Refuses to run without edit 46 (D['edit_546']).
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

KEY = '5.1e49'
DATE = '2026-12-04'
M = 2000.0
LAKE = -520.0
CX, CY = 840.25, 1498.4                      # lf_abora's centre (edit 46)
SUMMIT = (840, 1498)
ISLE_SEED = (845, 1499)                      # a dry cell of the isle, to find its component

# ---- every name and number of the edit, in one table
SPURS = [  # name, bearing in degrees (clockwise from north, y grows south), length in km from the centre
    ('the north spur', 10.0, 7.0),
    ('the east spur', 100.0, 8.0),
    ('the south spur', 170.0, 7.0),
    ('the south-west spur', 240.0, 7.0),
    ('the west spur', 300.0, 10.0),
]
SPUR = dict(rise_m=260.0, r0_m=2800.0, r_full_m=4000.0, toe_m=2500.0, w_m=1200.0)
GULLY = dict(r0_m=3000.0, r_peak_m=4500.0, r1_m=7500.0, depth_m=200.0, off_deg=25.0, ramp_deg=10.0, floor_over_lake_m=60.0,
             min_over_lake_m=100.0)
FLANK_CONES = [  # name, px, py, crest m, radius m, exponent
    ('the east cone', 848.0, 1501.0, 380.0, 4500.0, 1.4),
]
RIDGES = [  # name, [(px, py, crest m), ...] along the crest, half-width (Gaussian) m
    ('the east ridge', [(849.5, 1501.2, 120.0), (852.0, 1501.8, 20.0), (854.5, 1502.3, -140.0)], 1600.0),
]
PLATFORM_M = -260.0                          # the isle's old platform, the base the flank cone stands on
CORRIDOR = (844, 846, 1499, 1503)            # the Dream Road: cove head to the summit station, x0, x1, y0, y1 inclusive
HOLD_SEATS = [  # name, px, py: the 2 x 2 cells under each are held byte for byte
    ('Grēṭ-Āil (the cove head, its pin)', 845.075, 1502.493),
    ('the summit station', 844.545, 1499.98),
    ('the west-end village', 834.72, 1498.14),
    ('the north-shore village', 851.48, 1499.2),
    ('the east-end village', 856.16, 1501.75),
    ('Phēr', 843.0, 1491.0),
    ('Erehwon', 841.0, 1507.9),
    ('Ōlḍ-Thalaba', 860.0, 1496.0),
]
DRY_MIN_M = LAKE + 60.0                      # every changed cell stays at least this high


def seat_cells(x, y):
    return [(int(math.floor(y)) + a, int(math.floor(x)) + b) for a in (0, 1) for b in (0, 1)]


def bearing_xy(b):
    r = math.radians(b)
    return math.sin(r), -math.cos(r)


def sstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def angdiff(a, b):
    return np.abs((a - b + 180.0) % 360.0 - 180.0)


def shape(E0, isle, XX, YY):
    """The new ground on the isle's cells (E0 elsewhere), and the held mask."""
    dx, dy = (XX - CX) * M, (YY - CY) * M
    r = np.hypot(dx, dy)
    brg = np.degrees(np.arctan2(dx, -dy)) % 360.0
    held = np.zeros(E0.shape, bool)
    held[SUMMIT[1] - 1:SUMMIT[1] + 2, SUMMIT[0] - 1:SUMMIT[0] + 2] = True
    held[CORRIDOR[2]:CORRIDOR[3] + 1, CORRIDOR[0]:CORRIDOR[1] + 1] = True
    for _, x, y in HOLD_SEATS:
        for c in seat_cells(x, y):
            held[c] = True
    En = E0.copy()
    # the spurs: the cone's own ground raised along each, rise_m from r_full_m out, easing in from r0_m and out over the toe
    sp = SPUR
    for _, b, L in SPURS:
        ux, uy = bearing_xy(b)
        along = dx * ux + dy * uy
        across = np.abs(-dx * uy + dy * ux)
        Lm = L * 1000.0
        a = sstep(sp['r0_m'], sp['r_full_m'], along) * (1.0 - sstep(Lm - sp['toe_m'], Lm, along))
        En = np.maximum(En, E0 + sp['rise_m'] * a * np.exp(-(across / sp['w_m']) ** 2))
    # the gullies: lower the flank away from every spur
    off = np.min(np.stack([angdiff(brg, b) for _, b, _ in SPURS]), axis=0)
    g = GULLY
    prof = np.where(r < g['r_peak_m'], (r - g['r0_m']) / (g['r_peak_m'] - g['r0_m']), (g['r1_m'] - r) / (g['r1_m'] - g['r_peak_m']))
    prof = np.clip(prof, 0, 1)
    gw = np.clip((off - g['off_deg']) / g['ramp_deg'], 0, 1) * prof
    lowmask = (gw > 0) & (E0 > LAKE + g['min_over_lake_m'])
    low = np.maximum(E0 - g['depth_m'] * gw, LAKE + g['floor_over_lake_m'])
    En = np.where(lowmask, np.minimum(En, low), En)
    # the flank cone(s)
    for _, px, py, crest, R, ex in FLANK_CONES:
        rr = np.hypot(XX - px, YY - py) * M
        base = np.maximum(E0, PLATFORM_M)
        cz = base + (crest - base) * np.clip(1.0 - rr / R, 0, 1) ** ex
        En = np.maximum(En, np.where(rr < R, cz, -1e9))
    # the ridge(s): a crest line, its height interpolated along the nearest segment
    for _, pts, hw in RIDGES:
        best_d = np.full(E0.shape, 1e18)
        best_h = np.zeros(E0.shape)
        for (ax, ay, ah), (bx, by, bh) in zip(pts[:-1], pts[1:]):
            vx, vy = bx - ax, by - ay
            t = np.clip(((XX - ax) * vx + (YY - ay) * vy) / (vx * vx + vy * vy), 0, 1)
            d = np.hypot(XX - (ax + vx * t), YY - (ay + vy * t)) * M
            h = ah + (bh - ah) * t
            better = d < best_d
            best_d = np.where(better, d, best_d)
            best_h = np.where(better, h, best_h)
        rise = np.clip(best_h - E0, 0, None) * np.exp(-(best_d / hw) ** 2)
        En = np.maximum(En, np.where(rise > 0.5, E0 + rise, -1e9))   # (a max with E0 itself would fill the gullies back)
    keep = held | ~isle
    En = np.where(keep, E0, En)
    En = np.where(~keep & (En < E0), np.maximum(En, np.minimum(E0, DRY_MIN_M)), En)   # a cut never takes a cell under DRY_MIN_M
    return En, held


def relief(E, isle, XX, YY):
    """The numbers the edit is judged by: the isle's ground outside the cone's core (more than 5 km from the centre)."""
    r = np.hypot(XX - CX, YY - CY) * M
    out = isle & (r > 5000.0)
    flank = isle & (r > 2900.0) & (r < 7500.0)
    v = E[out]
    nb = np.zeros(E.shape)
    for a, b in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        nb = np.maximum(nb, np.abs(E - np.roll(np.roll(E, a, 0), b, 1)) * isle * np.roll(np.roll(isle, a, 0), b, 1))
    return {'outer_cells': int(out.sum()), 'outer_max_m': round(float(v.max())), 'outer_min_m': round(float(v.min())),
            'outer_range_m': round(float(v.max() - v.min())), 'outer_std_m': round(float(v.std()), 1),
            'outer_mean_step_m': round(float(nb[out].mean()), 1),
            'flank_std_m': round(float(E[flank].std()), 1), 'flank_cells': int(flank.sum())}


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if D.get('edit_549'):
        sys.exit('edit_549 has run already (D["edit_549"] = %s)' % D['edit_549'])
    if not D.get('edit_546'):
        sys.exit('edit_549 needs edit 46 (Mount Abora) first')
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    sh = E0.shape
    YY, XX = np.mgrid[0:sh[0], 0:sh[1]].astype(float)
    from scipy import ndimage as nd
    lab, _ = nd.label(~whas0)
    isle = lab == lab[ISLE_SEED[1], ISLE_SEED[0]]
    assert not isle[1491, 843], 'Phēr\'s shore is joined to the isle: the model is not the one this edit was made on'
    En, held = shape(E0, isle, XX, YY)
    changed = np.abs(En - E0) > 0.5
    assert not (changed & ~isle).any() and not (changed & held).any() and not (changed & whas0).any()
    assert (En[changed & (En < E0)] >= DRY_MIN_M).all() and (En[changed] > LAKE + 20).all()
    assert abs(float(En[SUMMIT[1], SUMMIT[0]] - E0[SUMMIT[1], SUMMIT[0]])) < 0.5
    sb = En[1488:1508, 826:866]
    sj, si = np.unravel_index(sb.argmax(), sb.shape)
    assert (826 + si, 1488 + sj) == SUMMIT, 'the summit is no longer Abora\'s top'
    rep = {'edit': '5.1 edit 49: Mount Abora\'s island made hilly (the owner, 2026-12-04)', 'date': DATE, 'key': KEY,
           'isle_cells': int(isle.sum()), 'changed_cells': int(changed.sum()),
           'raised_cells': int((En > E0 + 0.5).sum()), 'lowered_cells': int((En < E0 - 0.5).sum()),
           'held_isle_cells': int((held & isle).sum()),
           'max_raise_m': round(float((En - E0).max())), 'max_cut_m': round(float((E0 - En).max())),
           'summit_m': round(float(En[SUMMIT[1], SUMMIT[0]])),
           'relief_before': relief(E0, isle, XX, YY), 'relief_after': relief(En, isle, XX, YY),
           'east_cone_crest_cell_m': round(float(En[1501, 848])),
           'seats': {n: [round(float(E0[c])) for c in seat_cells(x, y)] for n, x, y in HOLD_SEATS},
           'water_cells_box': int(whas0[1488:1508, 826:866].sum())}
    rep['isle_grid_after_m'] = {'x0': 833, 'y0': 1494,
                                'rows': [[(None if not isle[y, x] else round(float(En[y, x]))) for x in range(833, 858)]
                                         for y in range(1494, 1505)]}
    rep['rivers_kept_downhill'] = T32.rivers_downhill(D, E0, En, whas0)
    print(json.dumps({k: v for k, v in rep.items() if k != 'isle_grid_after_m'}, ensure_ascii=False, indent=1))
    for row in rep['isle_grid_after_m']['rows']:
        print(' '.join('    .' if v is None else '%5d' % v for v in row))
    if dry:
        return
    w = np.clip((En - E0) / 400.0, 0, 1) * (En > E0 + 0.5)
    rep['reclimate'] = T32.finish(D, E0, En, W0, whas0, wlev0, whas0, wlev0.copy(), np.zeros(sh, bool), np.zeros(sh, bool),
                                  54901, paint_extra=[(w * 0.30, (96.0, 86.0, 78.0))])
    lf = next(l_ for l_ in D['landforms']['landforms'] if l_['id'] == 'lf_abora')

    def spur_rec(name, b, L):
        ux, uy = bearing_xy(b)
        return {'name': name, 'bearing_deg': b, 'from_px': [round(CX + ux * SPUR['r0_m'] / M, 3), round(CY + uy * SPUR['r0_m'] / M, 3)],
                'to_px': [round(CX + ux * L * 1000 / M, 3), round(CY + uy * L * 1000 / M, 3)], 'len_m': L * 1000.0,
                'rise_m': SPUR['rise_m'], 'w_m': SPUR['w_m']}
    lf['spurs'] = [spur_rec(*s) for s in SPURS]
    lf['gullies'] = {'between': 'the spurs, more than %.0f deg off each' % GULLY['off_deg'], 'r_m': [GULLY['r0_m'], GULLY['r1_m']],
                     'depth_m': GULLY['depth_m']}
    lf['flank_cones'] = [{'name': n, 'px': x, 'py': y, 'crest_m': c, 'r_m': R, 'exp': e} for n, x, y, c, R, e in FLANK_CONES]
    lf['ridges'] = [{'name': n, 'path_px': [[x, y] for x, y, _ in pts], 'crest_m': [h for _, _, h in pts], 'w_m': hw}
                    for n, pts, hw in RIDGES]
    lf['note'] += (' Edit 49 (5.1e49, the owner 2026-12-04, "more hilly / ridge lines"): seven radial spurs and the gullies '
                   'between them on the flanks, a parasitic east cone (380 m) and a lava-flow ridge along the isle\'s spine; '
                   'the summit, its first ring, the Dream Road\'s corridor and every seat held.')
    D['edit_549'] = KEY
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_549_abora_ridges.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
