#!/usr/bin/env python3
"""smodel against the scripts it was lifted from (history/), on the live model's data.

    python3 tools/scale-model/tests/test_smodel.py

1. Every function smodel lifted unchanged has the same syntax tree as its history/ original, and every constant the
   same value. The functions that changed on purpose (grid_fields, carve_river, region_mask) are listed and run instead.
2. On a test edit of the live data (ridged mountains in the 'little demo' polygon), smodel and history give the same
   heights, re-shaded paint, rain, class, zone, repaint, retint, desert and climate repaints, water books and routing
   set-up, temperatures' lapse, routed and carved river, and strokes. History's height range is set to the data's
   first (its constants say hi 17,100 m; 4.23 is 27,000 m), which is the change smodel makes.
3. smodel.page reads and re-encodes `h` and `wl` to the same arrays, and its hydro.py is history's byte for byte.
Deterministic; about two minutes.
"""
import ast, inspect, os, sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
TOOL = os.path.dirname(HERE)
sys.path[:0] = [TOOL, os.path.join(TOOL, 'history')]
import smodel.page as P, smodel.geom as G, smodel.terrain as T, smodel.paint as PA, smodel.climate as C   # noqa: E402
import smodel.rivers as RV   # noqa: E402
import edit_heights as H, edit_422 as E422, edit_rivers as ER, edit_423 as E423   # noqa: E402

LIFTED = {  # smodel module: [(history module, [functions]), ...]
    G: [(H, ['sstep', 'poly', 'chaikin', 'meander']), (E422, ['strokes'])],
    T: [(H, ['lakes', 'ridged', 'mountains', 'hump', 'cut', 'level'])],
    PA: [(H, ['ramp', 'repaint', 'relight', 'paint_river']), (E422, ['retint', 'desert', 'by_climate']),
         (ER, ['inpaint', 'lake_style'])],
    C: [(H, ['reclimate']), (ER, ['lake_rain'])],
    RV: [(H, ['route_river']), (ER, ['closed_books', 'setup', 'qcells', 'trace', 'body_at', 'biggest', 'cut_channel'])],
}
CONSTS = {T: [(H, ['SPILL_SLACK']), (E423, ['WEATHER'])], PA: [(H, ['RAIN_RAMP'])],
          RV: [(ER, ['RIVER_RGB', 'BARRIER_M', 'IMPORT_KM', 'ICE_T', 'CLOSED_M', 'Q_RIVER', 'A_WADI', 'MIN_CELLS',
                     'Q_KEEP', 'BREACH_M', 'SETTLE_KM', 'TOOL_REGIONS'])]}
CHANGED = {'grid_fields', 'carve_river', 'region_mask', 'weather'}
ok = 0


def check(name, cond):
    global ok
    assert cond, name
    ok += 1
    print('ok  ' + name)


def same(a, b):
    if isinstance(a, dict):
        return a.keys() == b.keys() and all(same(a[k], b[k]) for k in a)
    if isinstance(a, (list, tuple)):
        return len(a) == len(b) and all(same(x, y) for x, y in zip(a, b))
    if isinstance(a, np.ndarray):
        return a.shape == b.shape and np.array_equal(a, b, equal_nan=a.dtype.kind == 'f')
    return a == b or (a != a and b != b)


def tree(f):
    t = ast.parse(inspect.getsource(f))
    return ast.dump(t.body[0], include_attributes=False)


# ---- 1. the lifted code
for mod, srcs in LIFTED.items():
    for hist, names in srcs:
        for n in names:
            check('%s.%s is %s.%s' % (mod.__name__, n, hist.__name__, n), tree(getattr(mod, n)) == tree(getattr(hist, n)))
for mod, srcs in CONSTS.items():
    for hist, names in srcs:
        for n in names:
            check('%s.%s == %s.%s' % (mod.__name__, n, hist.__name__, n), getattr(mod, n) == getattr(hist, n))
check('smodel/hydro.py is history/hydro.py', open(os.path.join(TOOL, 'smodel', 'hydro.py'), 'rb').read()
      == open(os.path.join(TOOL, 'history', 'hydro.py'), 'rb').read())

# ---- 3. the page's encodings
D = P.load()
for m in (H, ER):
    m.LO, m.HI = D['lo'], D['hi']
E, water = P.heights(D)
whas, wlev = P.water_levels(D)
h = P.raster(D, 'h').astype(np.int64)
check('heights() decodes as the 4.23 edit did', same(E, D['lo'] + ((h[..., 0] << 8) | h[..., 1]) / 65535 * (D['hi'] - D['lo'])))
check('encode_heights() gives `h` back', same(P.raster({'h': P.encode_heights(D, E)}, 'h'), P.raster(D, 'h')))
check('encode_levels() gives `wl` back', same(P.raster({'wl': P.encode_levels(D, whas, wlev)}, 'wl'), P.raster(D, 'wl')))
check('load(page) == load(data)', P.load(os.path.join(TOOL, 'model', 'dist', 'scale-model.html')) == D)
import shutil, tempfile   # noqa: E402
with tempfile.TemporaryDirectory() as tmp:
    tmp = shutil.copytree(P.DATA_DIR, os.path.join(tmp, 'data'))
    for f in os.listdir(tmp):
        if f not in ('model.json', 'tides.json'):
            os.remove(os.path.join(tmp, f))
    P.save(D, tmp)
    names = sorted(os.listdir(P.DATA_DIR))
    check('save() writes data/ back byte for byte', names == sorted(os.listdir(tmp)) and all(
        open(os.path.join(tmp, f), 'rb').read() == open(os.path.join(P.DATA_DIR, f), 'rb').read() for f in names))

# ---- 2. a test edit, run through both
R = P.regions()
su, sv = P.grid(D)
pts = next(r for r in R if r['name'] == 'little demo')['points']
check('region_mask', same(G.region_mask(R, 'little demo', su, sv, E.shape), E422.region_mask(R, 'little demo', su, sv, E.shape)))
En, mk = T.mountains(E, su, sv, pts, 2200.0, 600.0, 7)
check('mountains', same((En, mk), H.mountains(E, su, sv, pts, 2200.0, 600.0, 7)))
check('mountains moved ground', mk.sum() > 20)
Ew = T.weather(En, mk)
check('weather', Ew.shape == En.shape and not np.array_equal(Ew, En) and np.array_equal(Ew[~mk], En[~mk]))
check('relight', same(PA.relight(D, E, En), H.relight(D, E, En)))
forced = np.zeros((D['fullH'], D['fullW']), bool)
a, b = C.reclimate(D, E, En, whas, forced), H.reclimate(D, E, En, whas, forced)
check('reclimate', same(a, b))
rain0 = P.raster(D, 'p', 'L').astype(float) / 255 * 4000
check('repaint', PA.repaint(D, 'rt', PA.ramp(rain0), PA.ramp(a[0]), a[3]) == H.repaint(D, 'rt', H.ramp(rain0), H.ramp(a[0]), a[3]))
EoF, EnF = P.up(E, D['fullH'], D['fullW'], 1), P.up(En, D['fullH'], D['fullW'], 1)
st = P.raster(D, 'st')
moved = np.abs(EnF - EoF) > 1
check('retint', same(PA.retint(st, EoF, EnF, moved, ~moved, 150.0), E422.retint(st, EoF, EnF, moved, ~moved, 150.0)))
tm = P.raster(D, 'tm', 'L').astype(float) - 90
w = moved.astype(float)
check('desert', same(PA.desert(st, EnF, a[0], tm, ~moved & False, moved, w), E422.desert(st, EnF, a[0], tm, ~moved & False, moved, w)))
check('by_climate', same(PA.by_climate(st, EnF, a[0], tm, moved & False, moved, w),
                         E422.by_climate(st, EnF, a[0], tm, moved & False, moved, w)))
gf, gh = RV.grid_fields(D), ER.grid_fields(D)
check('grid_fields (with the data\'s lo/hi)', same({k: v for k, v in gf.items() if k != 'h'}, {k: v for k, v in gh.items() if k != 'h'}))
check('setup', same({k: v for k, v in RV.setup(gf).items() if k != 'bodies'}, {k: v for k, v in ER.setup(gh).items() if k != 'bodies'}))
goal = whas & (np.nan_to_num(wlev, nan=9e9) < -1000)
riv_start = P.legacy_px(330, 120, D) if (D['fullW'], D['fullH']) == (1821, 1723) else (330, 120)
path = RV.route_river(En, su, sv, riv_start, goal)
check('route_river', path == H.route_river(En, su, sv, riv_start, goal))
check('carve_river', same(RV.carve_river(En, path, 40.0, D['lo']), H.carve_river(En, path, 40.0)))
check('strokes', all(G.strokes(r) == E422.strokes(r) for r in D['rivers'][:40]))
# the temperatures' lapse: smodel.climate.lapse against history/edit_heights.py main()'s own lines (4.19)
lap = C.lapse(D, E, En, whas, np.nan_to_num(wlev))
surf = lambda Ex, lev: np.where(whas, np.maximum(Ex, lev), Ex)
from scipy import ndimage as nd   # noqa: E402
from PIL import Image   # noqa: E402
DS = nd.zoom(surf(En, np.nan_to_num(wlev)) - surf(E, np.nan_to_num(wlev)), (D['fullH'] / E.shape[0], D['fullW'] / E.shape[1]), order=1)
for k in C.TEMPS:
    v = P.raster(D, k, 'L').astype(float) - 90
    v2 = np.where((v > -89) & (np.abs(DS) > 1), np.round(v - 6.5 * DS / 1000), v)
    ref = H.b64(Image.fromarray(np.clip(v2 + 90, 0, 255).astype(np.uint8), 'L'), optimize=True)
    check('lapse ' + k, lap[k] == ref)

# ---- 4. vent peaks (every vent with `peak` and `volc` has ground within 400 m inside 12 km; 40 km for the 77-km Godthrone caldera)
for v in [D.get('volc', {})] + list(D.get('vents', [])):
    if 'peak' not in v:
        continue
    r_cells = (20.0 if float(v['peak']) >= 20000.0 else 6.0) * su
    vx, vy = v['px'][0] * su, v['px'][1] * sv
    j0, j1 = max(0, int(vy - r_cells - 1)), min(E.shape[0], int(vy + r_cells + 2))
    i0, i1 = max(0, int(vx - r_cells - 1)), min(E.shape[1], int(vx + r_cells + 2))
    yy, xx = np.mgrid[j0:j1, i0:i1]
    in_disc = np.hypot(xx - vx, yy - vy) <= r_cells
    check('vent peak near %s' % v['px'], float(E[j0:j1, i0:i1][in_disc].max()) >= float(v['peak']) - 400.0)

# ---- 5. biome stations (every station's stated `base` must be within 150 m of the ground at its `px`, or its tarn's water level when `level: true`)
import glob as _glob, json as _json   # noqa: E402
REPO_ROOT = os.path.abspath(os.path.join(TOOL, '..', '..'))
for st_path in sorted(_glob.glob(os.path.join(REPO_ROOT, 'biomes', '**', 'station*.json'), recursive=True)):
    st_doc = _json.load(open(st_path, encoding='utf-8'))
    site = st_doc.get('site', {})
    if 'px' not in site or 'py' not in site or 'base' not in site:
        continue
    raw_px, raw_py = float(site['px']), float(site['py'])
    if site.get('level') and site.get('clim_px'):
        cpx, cpy = float(site['clim_px'][0]), float(site['clim_px'][1])
        csx = min(E.shape[1] - 1, max(0, int(round(cpx * su))))
        csy = min(E.shape[0] - 1, max(0, int(round(cpy * sv))))
        ground_m = float(wlev[csy, csx]) if whas[csy, csx] else float(E[csy, csx])
    else:
        if '4.2' in st_doc.get('source', '') and '5.' not in st_doc.get('canvas', ''):
            raw_px, raw_py = P.legacy_px(raw_px, raw_py, D)
        spx = min(E.shape[1] - 1, max(0, int(round(raw_px * su))))
        spy = min(E.shape[0] - 1, max(0, int(round(raw_py * sv))))
        ground_m = float(E[spy, spx])
    base_m = float(site['base'])
    rel_st = os.path.relpath(st_path, REPO_ROOT).replace('\\', '/')
    check('station base within 150 m: %s (stated %.0f m vs ground %.0f m)' % (rel_st, base_m, ground_m),
          abs(ground_m - base_m) <= 150.0)

# ---- 6. river descent (no river climbs > 50 m along its course on the map grid, and `bed_m` is monotonically non-increasing)
max_riv_climb = 0.0
worst_riv = None
bad_bed_rivs = []
for r in D.get('rivers', []):
    b_m = r.get('bed_m') or []
    if any(b2 > b1 + 1e-6 for b1, b2 in zip(b_m, b_m[1:])):
        bad_bed_rivs.append(r.get('id'))
    pts_r = r.get('px') or []
    if len(pts_r) < 2:
        continue
    es_r = [
        float(E[min(E.shape[0] - 1, max(0, int(round(py_r * sv)))), min(E.shape[1] - 1, max(0, int(round(px_r * su))))])
        for px_r, py_r in pts_r
    ]
    m_e = es_r[0]
    for e_v in es_r:
        if e_v < m_e:
            m_e = e_v
        if e_v - m_e > max_riv_climb:
            max_riv_climb = e_v - m_e
            worst_riv = r.get('id')
check('all river bed_m profiles descend monotonically', len(bad_bed_rivs) == 0)
check('all rivers descend along course (max climb %.1f m <= 50 m, worst=%s)' % (max_riv_climb, worst_riv),
      max_riv_climb <= 50.0)

# ---- 7. river name stability (r002 is Līng-Mā, and rerouting/reordering rivers never changes unrelated river names)
import copy as _copy   # noqa: E402
from smodel import river_names as RN   # noqa: E402
r002_entry = next((r for r in D.get('rivers', []) if str(r.get('id')) in ('2', 'r002')), None)
check('r002 is named Ling-Ma', r002_entry is not None and r002_entry.get('name') == 'L\u012bng-M\u0101')
# the page's own defaults (openworld/little-demo/source, their old copy, was retired to archive/ in 5be246474)
regs_doc, setts_doc = P.regions(), P.settlements()
check('the page holds its regions and settlements (%d, %d)' % (len(regs_doc), len(setts_doc)), len(regs_doc) > 100 and len(setts_doc) > 100)
if True:
    r_orig = _copy.deepcopy(D['rivers'])
    r_pert = _copy.deepcopy(D['rivers'])
    for r_p in r_pert[::5]:
        if r_p.get('px'):
            r_p['px'] = [[p[0] + 3.0, p[1] - 2.0] for p in r_p['px']]
        r_p['length_km'] = float(r_p.get('length_km') or 50.0) + 77.0
    r_pert.reverse()
    RN.rename_all_rivers_culturally(r_orig, regs_doc, setts_doc)
    RN.rename_all_rivers_culturally(r_pert, regs_doc, setts_doc)
    map_orig = {str(r['id']): (r['name'], r['tongue']) for r in r_orig}
    map_pert = {str(r['id']): (r['name'], r['tongue']) for r in r_pert}
    check('river names invariant under course/order perturbation', map_orig == map_pert)

# ---- 8. Ancient's Valley 7 blast basins & 17 m lake (Round 3 Item 2)
anc_basins_test = [
    (476.0, 915.0, 6.0, 'dry'),
    (398.0, 966.0, 5.5, 'dry'),
    (450.0, 896.0, 5.0, 'dry'),
    (406.0, 908.0, 6.5, 'dry'),
    (428.0, 948.0, 7.5, 'drowned'),
    (460.0, 962.0, 7.0, 'drowned'),
    (420.0, 984.0, 6.5, 'half'),
]
yy_e, xx_e = np.mgrid[0:E.shape[0], 0:E.shape[1]]
for bx_t, by_t, r_km_t, mode_t in anc_basins_test:
    cx_e = bx_t * su
    cy_e = by_t * sv
    r_e = (r_km_t / 2.0) * su
    dist_e = np.hypot(xx_e - cx_e, yy_e - cy_e)
    icx, icy = int(round(cx_e)), int(round(cy_e))
    centre_h = float(E[icy, icx])
    rim_h = float(np.median(E[(dist_e >= 0.80 * r_e) & (dist_e <= 1.45 * r_e)]))
    check('blast basin (%.0f, %.0f) depression (rim %.1f m vs centre %.1f m)' % (bx_t, by_t, rim_h, centre_h),
          (rim_h - centre_h) >= 45.0)
    if mode_t == 'dry':
        check('dry blast basin (%.0f, %.0f) is dry' % (bx_t, by_t), not bool(whas[icy, icx]))
    elif mode_t == 'drowned':
        check('drowned blast basin (%.0f, %.0f) is in 17.4 m lake with shallow bed' % (bx_t, by_t),
              bool(whas[icy, icx]) and abs(float(wlev[icy, icx]) - 17.4) <= 1.0 and centre_h >= -80.0)

# ---- 9. Southern Inner Wall scarp & Spirladunon (Round 3 Item 3) + Neo-Ozarks tube location
spirl_h = float(E[int(round(1017.0 * sv)), int(round(800.0 * su))])
check('Spirladunon (800, 1017) preserved near 1,398 m (got %.1f m)' % spirl_h, 1300.0 <= spirl_h <= 1500.0)
scarp_steps = []
for x_sc in list(range(750, 791, 5)) + list(range(840, 926, 5)):
    col_sc = [float(E[int(round(y_sc * sv)), int(round(x_sc * su))]) for y_sc in range(980, 1064)]
    y_foot = max([i for i, h_v in enumerate(col_sc) if h_v < 500.0], default=-1)
    y_crest = min([i for i, h_v in enumerate(col_sc) if h_v > 3000.0], default=99)
    scarp_steps.append(y_crest - y_foot)
check('Southern Inner Wall scarp steps <500 m to >3,000 m in <= 6 px (max=%d px)' % max(scarp_steps),
      all(1 <= s_px <= 6 for s_px in scarp_steps))
oz_tube = next((t for t in D.get('tubes', []) if t.get('id') == 'tube_ozarks_15'), None)
check('tube_ozarks_15 sits inside neo-ozarks (X=1109..1318, Y=107..231)',
      bool(oz_tube) and all(1109 <= p[0] <= 1318 and 107 <= p[1] <= 231 for p in oz_tube['px']))

# ---- 10. Great Chasm & Godshearth reshaped terrain and stations
for st_name, sx, sy, target_h in [
    ('greatchasm/firefissure', 1692, 895, -1180.0),
    ('greatchasm/dikecathedral', 1708, 935, 1640.0),
    ('greatchasm/rimepalisade', 1726, 888, 6850.0),
    ('greatchasm/loomthroat', 1698, 1008, 280.0),
    ('godshearth/climaxgrove', 836, 1388, 3740.0),
    ('godshearth/prismbasin', 844, 1394, 3642.0),
    ('godshearth/amberheadwall', 848, 1375, 4120.0),
    ('godshearth/xanaduspill', 845, 1422, 3380.0),
    ('seouterwall/godsgate', 1031, 1252, 3620.0),
    ('seouterwall/gatetarn', 1016, 1236, 3680.0),
    ('seouterwall/ambertarn', 1064, 1272, 3940.0),
    ('seouterwall/mirrorscarp', 1134, 1218, 4120.0),
    ('seouterwall/jadecrest', 1208, 1254, 4380.0),
    ('seouterwall/coppertarn', 1288, 1184, 3820.0),
    ('twins/pyroduct', 980, 1467, 4240.0),
    ('twins/brazier', 1016, 1479, 4680.0),
    ('twins/lavasump', 992, 1465, 4890.0),
    ('twins/shroudvale', 968, 1442, 4720.0),
    ('twins/erebustwin', 1042, 1498, 5420.0),
    ('twins/catchlookout', 1056, 1462, 3690.0),
    ('opalvalley/glacier', 1124, 1676, 4150.0),
    ('opalvalley/upperbed', 1082, 1672, 2540.0),
    ('opalvalley/middlebed', 1038, 1662, 1340.0),
    ('opalvalley/lowerbed', 998, 1646, 275.0),
    ('opalvalley/riftmouth', 972, 1636, 60.0),
]:
    map_h = float(E[int(round(sy * sv)), int(round(sx * su))])
    check('%s (%d, %d) ground %.0f m within 150 m of %.0f m' % (st_name, sx, sy, map_h, target_h),
          abs(map_h - target_h) <= 150.0)
check('Godshearth thermal lake at (840, 1394) is wet at 3,642 m',
      bool(whas[int(round(1394 * sv)), int(round(840 * su))])
      and abs(float(wlev[int(round(1394 * sv)), int(round(840 * su))]) - 3642.0) <= 2.0)
for t_name, tx, ty, twl in [
    ('Tarn of the Gate-Bell', 1013, 1236, 3680.0),
    ('Amber-Sinter Tarn', 1061, 1272, 3940.0),
    ('Mirror-Slump Tarn', 1131, 1218, 4120.0),
    ('Jade-Karst Polje', 1205, 1254, 4380.0),
    ('Copper-Vein Tarn', 1285, 1184, 3820.0),
    ('Opal Valley Lake 1 (Milk-Opal Ribbon Tarn)', 1074, 1670, 2525.0),
    ('Opal Valley Lake 2 (Harlequin Mirror Ribbon Lake)', 1028, 1658, 1315.0),
    ('Opal Valley Lake 3 (Fire-Opal Ribbon Lagoon)', 989, 1643, 255.0),
]:
    iy_t, ix_t = int(round(ty * sv)), int(round(tx * su))
    check('%s (%d, %d) is wet at %.0f m' % (t_name, tx, ty, twl),
          bool(whas[iy_t, ix_t]) and abs(float(wlev[iy_t, ix_t]) - twl) <= 2.0)
for vx_tw, vy_tw, vfl_tw, vpk_tw in [
    (988.0, 1458.0, 5980.0, 6480.0),
    (1042.0, 1498.0, 5420.0, 5880.0),
    (1007.0, 1472.0, 4680.0, 4840.0),
    (1024.0, 1485.0, 4460.0, 4610.0),
]:
    v_rec = next((v for v in D.get('vents', []) if abs(v['px'][0] - vx_tw) < 2.0 and abs(v['px'][1] - vy_tw) < 2.0), None)
    check('Twins Option A vent at (%.0f, %.0f) has floor=%.0f m, peak=%.0f m' % (vx_tw, vy_tw, vfl_tw, vpk_tw),
          v_rec is not None and abs(float(v_rec.get('floor', 0)) - vfl_tw) <= 1.0 and abs(float(v_rec.get('peak', 0)) - vpk_tw) <= 1.0)

# ---- 11. Twins no bull's-eye moat, taller SE Outer Wall, gradual North Great Chasm, and lush Green Valley
yy_all, xx_all = np.mgrid[0:E.shape[0], 0:E.shape[1]]
for tw_nm, tw_x, tw_y in [('NW Twin', 988.0, 1458.0), ('SE Twin', 1042.0, 1498.0)]:
    r_tw = np.hypot(xx_all - tw_x, yy_all - tw_y)
    med_r3_6 = float(np.median(E[(r_tw >= 3.0) & (r_tw <= 6.0)]))
    med_r8_13 = float(np.median(E[(r_tw >= 8.0) & (r_tw <= 13.0)]))
    med_r15_20 = float(np.median(E[(r_tw >= 15.0) & (r_tw <= 20.0)]))
    check('%s (%d, %d) has monotonic radial slope with no bullseye moat (r3..6=%.0fm > r8..13=%.0fm >= r15..20=%.0fm - 150m)' % (
        tw_nm, tw_x, tw_y, med_r3_6, med_r8_13, med_r15_20),
        med_r3_6 > med_r8_13 and med_r8_13 >= med_r15_20 - 150.0 and med_r8_13 >= 3900.0)

seow_east_med = float(np.median(E[1190:1320, 1230:1345]))
seow_east_max = float(np.max(E[1180:1340, 1210:1350]))
check('SE Outer Wall eastern cordillera (X=1230..1345, Y=1190..1320) meets Stalker Range height (med=%.0fm >= 6800m, max=%.0fm >= 9200m)' % (
    seow_east_med, seow_east_max),
    seow_east_med >= 6800.0 and seow_east_max >= 9200.0)

gc_north_y790 = float(E[790, 1671])
gc_north_y825 = float(E[825, 1668])
gc_north_y860 = float(E[860, 1660])
check('Great Chasm northern slope towards S Outlands is gradual (Y=790:%.0fm > Y=825:%.0fm > Y=860:%.0fm)' % (
    gc_north_y790, gc_north_y825, gc_north_y860),
    1500.0 <= gc_north_y790 <= 4900.0 and 200.0 <= gc_north_y825 <= 2400.0 and gc_north_y790 > gc_north_y825 > gc_north_y860)

gv_reg = next((r for r in R if r.get('id') == 'rmw5n1w1rx0u2'), None)
check('Greenstep region rmw5n1w1rx0u2 is present in regions', gv_reg is not None and gv_reg.get('name') == 'Greenstep')
for pol_id, pol_nm, pol_npts in [
    ('rmx1m5448gchj', 'Realm of Dalab', 21),
    ('rmw5rzefnfapk', 'Vothic Kingdom', 51),
    ('rmw5s3ktxgv0d', 'Shumar', 8),
    ('rmw5sayxeskra', 'Vrivolci', 16),
    ('rmw8ca6baau47', 'Yuni Emirate', 38),
    ('rmw8bqrn3dnx4', 'Labyrinth', 13),
    ('rmw8hj62nmugn', 'Firebliss Range', 12),
]:
    pol_reg = next((r for r in R if r.get('id') == pol_id), None)
    check('Reworked/new region %s (%s, %d pts) is present in regions' % (pol_nm, pol_id, pol_npts),
          pol_reg is not None and pol_reg.get('name') == pol_nm and len(pol_reg.get('points', [])) == pol_npts)
check('Superseded political region IDs (rmudhwjkmjc1e, rmufwoc7586da, rmuooahhlhlnu, rmukx7n441l62, rmvyl36gozner) are removed',
      not any(r.get('id') in {'rmudhwjkmjc1e', 'rmufwoc7586da', 'rmuooahhlhlnu', 'rmukx7n441l62', 'rmvyl36gozner'} for r in R))
S = P.settlements()
tw_sett = next((s for s in S if s.get('id') == 'stallwalls01' or s.get('name') == 'Tallwalls'), None)
check('Tallwalls settlement stallwalls01 is present at (650, 1268)', tw_sett is not None and (int(tw_sett['px']), int(tw_sett['py'])) == (650, 1268))
gv_t1_e = float(E[1212, 638])
gv_t2_e = float(E[1242, 644])
gv_t3_e = float(E[1268, 650])
gv_t4_e = float(E[1304, 662])
gv_t5_e = float(E[1338, 668])
p_grid = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
gv_rain_med = float(np.median(p_grid[1210:1335, 615:675]))
check('Greenstep has 5 stepped lava terraces (T1:%.0fm < T2:%.0fm < T3/Tallwalls:%.0fm < T4:%.0fm < T5:%.0fm <= 3900m) and C.reclimate rain (med=%.0f mm/yr >= 1100 mm/yr)' % (
    gv_t1_e, gv_t2_e, gv_t3_e, gv_t4_e, gv_t5_e, gv_rain_med),
    750.0 <= gv_t1_e < gv_t2_e < gv_t3_e < gv_t4_e < gv_t5_e <= 3900.0 and gv_rain_med >= 1100.0)
shumar_reg = next((r for r in R if r.get('id') == 'rmw5s3ktxgv0d'), None)
mask_sh_test = G.poly(shumar_reg['points'], 1.0, 1.0, (D['fullH'], D['fullW'])) > 0.5
c_grid_test = P.raster(D, 'c', 'L')[mask_sh_test]
codes_test = [c['code'] for c in D['climate']['classes']]
sh_d_frac = float(sum(1 for k in c_grid_test if codes_test[int(k)].startswith('D'))) / float(max(1, len(c_grid_test)))
sh_e_med = float(np.median(E[mask_sh_test]))
check('Shumar (rmw5s3ktxgv0d) has primarily Continental/Boreal (D*) climate (%.1f%% >= 65%%, med elev %.0fm)' % (sh_d_frac * 100.0, sh_e_med),
      sh_d_frac >= 0.65 and 2600.0 <= sh_e_med <= 3900.0)
shumari_rivs = [r for r in D.get('rivers', []) if r.get('tongue') == 'shumari']
check('Shumari rivers are present in Shumar (%d courses >= 10)' % len(shumari_rivs), len(shumari_rivs) >= 10)
c_grid_full = P.raster(D, 'c', 'L')
catch_reg = next((r for r in R if r.get('id') == 'rmvka7icdn1dq'), None)
mask_catch_test = G.poly(catch_reg['points'], 1.0, 1.0, (D['fullH'], D['fullW'])) > 0.5
catch_floor_mask = mask_catch_test & (E < 1000.0)
catch_floor_px = int(np.sum(catch_floor_mask))
catch_bw_frac = float(sum(1 for k in c_grid_full[catch_floor_mask] if codes_test[int(k)].startswith('BW'))) / float(max(1, catch_floor_px))
check('The Catch (rmvka7icdn1dq) restores <1000m alkali desert floor (%d px >= 6200 px, %.1f%% BW* >= 75%%)' % (
    catch_floor_px, catch_bw_frac * 100.0),
    catch_floor_px >= 6200 and catch_bw_frac >= 0.75)
lab_reg = next((r for r in R if r.get('id') == 'rmw8bqrn3dnx4'), None)
mask_lab_test = G.poly(lab_reg['points'], 1.0, 1.0, (D['fullH'], D['fullW'])) > 0.5
lab_e_vals = E[mask_lab_test]
lab_p10, lab_p90 = float(np.percentile(lab_e_vals, 10)), float(np.percentile(lab_e_vals, 90))
w_edge_med = float(np.median(E[1360:1660, 0:45]))
s_edge_med = float(np.median(E[1688:1723, 90:380]))
check('Labyrinth (rmw8bqrn3dnx4) has Noctis/Chaos inversion relief (p10=%.0fm <= 2800m, p90=%.0fm >= 4600m) while outer W/S map edges remain airless (W=%.0fm, S=%.0fm >= 8800m)' % (
    lab_p10, lab_p90, w_edge_med, s_edge_med),
    lab_p10 <= 2800.0 and lab_p90 >= 4600.0 and (lab_p90 - lab_p10) >= 2100.0 and w_edge_med >= 8800.0 and s_edge_med >= 8800.0)
for lb_lk_nm, lb_x, lb_y, lb_wl in [
    ('Labyrinth Lake 1 (NW Catena Tarn)', 148, 1468, 2920.0),
    ('Labyrinth Lake 2 (SW Catena Tarn)', 176, 1564, 2840.0),
    ('Labyrinth Lake 3 (North Graben Ribbon Lake)', 234, 1424, 1980.0),
    ('Labyrinth Lake 4 (Central Hub Ribbon Lake)', 244, 1482, 1820.0),
    ('Labyrinth Lake 5 (South Graben Ribbon Lake)', 248, 1556, 1920.0),
    ('Labyrinth Lake 6 (North Chaos Moat Lake)', 284, 1418, 1720.0),
    ('Labyrinth Lake 7 (Great Chaos Moat Lake)', 328, 1475, 1420.0),
    ('Labyrinth Lake 8 (South Chaos Trough Lake)', 312, 1518, 1580.0),
]:
    check('%s (%d, %d) is wet at %.0f m' % (lb_lk_nm, lb_x, lb_y, lb_wl),
          bool(whas[lb_y, lb_x]) and abs(float(wlev[lb_y, lb_x]) - lb_wl) <= 2.0)
r295_rec = next((r for r in D.get('rivers', []) if str(r.get('id')) in ('295', 'r295')), None)
r020_rec = next((r for r in D.get('rivers', []) if str(r.get('id')) in ('20', 'r020')), None)
r331_rec = next((r for r in D.get('rivers', []) if str(r.get('id')) in ('331', 'r331')), None)
check('r295 and r020 stay outside Labyrinth on NE mountain range while r331 drains Labyrinth through single Eastern Opening',
      r295_rec is not None and not any(mask_lab_test[int(round(py)), int(round(px))] for px, py in r295_rec['px'])
      and r020_rec is not None and not any(mask_lab_test[int(round(py)), int(round(px))] for px, py in r020_rec['px'])
      and r331_rec is not None and any(mask_lab_test[int(round(py)), int(round(px))] for px, py in r331_rec['px']))
lab_c_codes = {codes_test[int(k)] for k in c_grid_full[mask_lab_test]}
check('Labyrinth has rich microclimate mosaic (%d classes >= 7: %s)' % (len(lab_c_codes), sorted(lab_c_codes)),
      len(lab_c_codes) >= 7 and 'WH' in lab_c_codes and bool(lab_c_codes & {'BWk', 'BSk'}) and bool(lab_c_codes & {'Csb', 'Cfb'}) and bool(lab_c_codes & {'Dsb', 'Dfb', 'Dsc', 'Dfc'}))

# ---- 12. Xanadu one lake-valley (Erewhon's), Theodiga tall cataract, Small Lake, Oidong eastern cataract, low cataracts to Lizardman lake, Rift relief, & climate detail
# (5.1 edit 7, edit_517.py: the caldera lake round 845,1504, an island in its middle; Erehwon's bench was 841,1517 and
# moved north with the south shore to 841,1507.64 when edit_517_vale_ring.py made the lake longer and thinner)
check('Erewhon Lake (841, 1507) is wet at -520 m and Erehwon\'s bench (841, 1508) is dry at ~ -485 m',
      bool(whas[1507, 841]) and abs(float(wlev[1507, 841]) - (-520.0)) <= 2.0
      and not bool(whas[1508, 841]) and -515.0 <= float(E[1508, 841]) <= -450.0)
check('Theodiga (908, 1535) is on dry broken-dam brink at ~ -495 m above Erewhon Lake (-520 m)',
      not bool(whas[1535, 908]) and -515.0 <= float(E[1535, 908]) <= -460.0)
s_horst_max = float(np.max(E[1538:1564, 795:895]))
check('Xanadu Southern Rift Horst Spine (X=795..895, Y=1538..1564) rises cleanly between Erewhon Lake (-520 m) and Lizardman Rift (-2,600 m) (max=%.0f m >= +600 m)' % s_horst_max,
      s_horst_max >= 600.0)
small_lk_px = int(np.sum(whas[1578:1635, 910:995] & (np.abs(np.nan_to_num(wlev[1578:1635, 910:995], nan=0.0) - (-1685.0)) <= 5.0)))
dry_below_slk = int(np.sum((~whas[1574:1636, 932:995]) & (E[1574:1636, 932:995] < -2050.0)))
e_brink_oid = float(E[1598, 1001])
wlev_foot_oid = float(wlev[1597, 989])
check('Lower Xanadu Extended Small Lake (933..990, 1597) is wet at -1,685 m (%d px in 450..1200 px), receives >2 km cataract from Longsong/Oidong river right into eastern shore (brink %.0f m -> lake %.0f m, drop %.0f m >= 2000 m), and has 0 dry basin cells at old -2,599 m floor (got %d)' % (
    small_lk_px, e_brink_oid, wlev_foot_oid, e_brink_oid - wlev_foot_oid, dry_below_slk),
    bool(whas[1597, 947]) and bool(whas[1597, 989]) and abs(wlev_foot_oid - (-1685.0)) <= 2.0
    and (e_brink_oid - wlev_foot_oid) >= 2000.0
    and 450 <= small_lk_px <= 1200 and dry_below_slk == 0 and not bool(whas[1536, 968]) and not bool(whas[1595, 1060]))
for xn_rid in ('70', '107', 'r_xanadu_low_cataracts'):
    r_xn = next((r for r in D.get('rivers', []) if str(r.get('id')) == xn_rid or (str(r.get('id')) == 'r070' and xn_rid == '70') or (str(r.get('id')) == 'r107' and xn_rid == '107')), None)
    check('Xanadu cataract/outflow river %s is present, sinuous (>= 12 pts), and descends monotonically' % xn_rid,
          r_xn is not None and len(r_xn.get('px', [])) >= 12 and r_xn['bed_m'][0] > r_xn['bed_m'][-1])
xan_reg = next((r for r in R if r.get('id') == 'rmvkkmitffbjk'), None)
mask_xan_test = G.poly(xan_reg['points'], 1.0, 1.0, (D['fullH'], D['fullW'])) > 0.5
xan_c_codes = {codes_test[int(k)] for k in c_grid_full[mask_xan_test]}
check('Xanadu (rmvkkmitffbjk) has fine-scale Rift microclimate mosaic (%d classes >= 6: %s)' % (len(xan_c_codes), sorted(xan_c_codes)),
      len(xan_c_codes) >= 6 and {'WH', 'Af', 'Cfa', 'Csb', 'Cfb'} <= xan_c_codes)

# ---- 13. Firebliss Range (rmw8hj62nmugn) volcanic arc, 4 temperate geothermal valleys, & SE ash/vapor plume into Labyrinth
fb_reg = next((r for r in R if r.get('id') == 'rmw8hj62nmugn'), None)
mask_fb_test = G.poly(fb_reg['points'], 1.0, 1.0, (D['fullH'], D['fullW'])) > 0.5
fb_c_codes = {codes_test[int(k)] for k in c_grid_full[mask_fb_test]}
fb_vents = [v for v in D.get('vents', []) if v.get('region') == 'Firebliss Range' and v.get('kind') == 'stratovolcano']
check('Firebliss Range (rmw8hj62nmugn) has 5 volcanic vents (%d) and sheltered temperate geothermal valleys (classes: %s)' % (
    len(fb_vents), sorted(fb_c_codes)),
    len(fb_vents) == 5 and 'WH' in fb_c_codes and bool(fb_c_codes & {'Cfa', 'Cfb', 'Csb'}) and 'EF' in fb_c_codes)
for fb_lk_nm, fb_x, fb_y, fb_wl in [
    ('West Bliss Cauldron Tarn', 126, 1344, 2640.0),
    ('Solfatara Glen Tarn', 238, 1322, 2120.0),
    ('East Bliss Vale Tarn', 284, 1318, 1960.0),
]:
    check('Firebliss geothermal lake %s (%d, %d) is wet at %.0f m' % (fb_lk_nm, fb_x, fb_y, fb_wl),
          bool(whas[fb_y, fb_x]) and abs(float(wlev[fb_y, fb_x]) - fb_wl) <= 2.0)
# ---- 14. 5.1 edit 1 (edit_511.py, 2026-11-09): the Portal Valley and the Epidote Cave, the brine lake, Godshearth's
#          climate, The Gate and Region 99
pv = {295: 5530.0, 298: 5750.0, 300: 5850.0, 302: 5900.0}
for pv_y, pv_f in pv.items():
    pv_x = int(round(1330 + (pv_y - 295) / 7.0))
    check('Portal Valley floor (%d, %d) %.0f m within 40 m of %.0f m' % (pv_x, pv_y, E[pv_y, pv_x], pv_f),
          abs(float(E[pv_y, pv_x]) - pv_f) <= 40.0)
pv_line = [float(E[y, int(round(1330 + (y - 295) / 7.0))]) for y in range(295, 303)]
check('Portal Valley floor climbs steadily south to the portal (%s)' % [round(v) for v in pv_line],
      all(b > a for a, b in zip(pv_line, pv_line[1:])) and max(pv_line) <= 5950.0)
check('Portal Valley is a trough: its walls stand 400 m over the floor at y 300-302',
      all(min(float(E[y, int(round(1330 + (y - 295) / 7.0)) - 3]), float(E[y, int(round(1330 + (y - 295) / 7.0)) + 3]))
          - float(E[y, int(round(1330 + (y - 295) / 7.0))]) >= 400.0 for y in (300, 301, 302)))
ep = next((t for t in D['tubes'] if t['id'] == 'tube_epidote_16'), None)
check('tube_epidote_16 (Epidote Cave) runs from the portal 1331,302 to the inner mouth 1340,336 in rmvymakpc0pft',
      ep is not None and ep['px'][0] == [1331.0, 302.0] and ep['px'][-1] == [1340.0, 336.0]
      and ep['region'] == 'rmvymakpc0pft' and ep['rock'] == 'skarn_marble' and ep['km'] == 71)
yy_b, xx_b = np.mgrid[0:E.shape[0], 0:E.shape[1]]
bl = np.hypot(xx_b - 876, yy_b - 1440) <= 3.0
check('brine lake at 876,1440: 29 cells wet at 6,420 m',
      int(bl.sum()) == 29 and bool(whas[bl].all()) and float(np.abs(wlev[bl] - 6420.0).max()) <= 2.0)
bl_ring = (np.hypot(xx_b - 876, yy_b - 1440) > 3.0) & (np.hypot(xx_b - 876, yy_b - 1440) <= 4.5)
check('brine lake is closed: its lip holds 6.7 km all round (min %.0f m)' % float(E[bl_ring].min()),
      float(E[bl_ring].min()) >= 6700.0 and not bool(whas[bl_ring].any()))
r442_t = next(r for r in D['rivers'] if r['id'] == 'r442')
check('r442 (the bloodfalls) still rises at 864.8,1439.6, 5,318 m, 22 km below the lake',
      r442_t['px'][0] == [864.8, 1439.6] and r442_t['source_m'] == 5318.0)
check('the brine lake\'s basin record is at 876,1440 (6,420 m), the stale one at 842.7,1397.5 gone',
      any(b['at_px'] == [876.0, 1440.0] and b['level_m'] == 6420 for b in D['basins'])
      and not any(abs(b['at_px'][0] - 842.7) < .5 and abs(b['at_px'][1] - 1397.5) < .5 for b in D['basins']))
cav_bt = next(c for t in D['tubes'] for c in t.get('caverns', []) if c['id'] == 'cav_god_brine_throat')
check('cav_god_brine_throat no longer says 6,415 m under the ice', '6,415' not in cav_bt['notes'])
gh_reg = next(r for r in R if r.get('id') == 'rmw4wou2y1hhc')
gh_m = G.poly(gh_reg['points'], 1.0, 1.0, E.shape)
temps_t = {k: P.raster(D, k, 'L').astype(float) - 90 for k in ('tm', 'tw', 'tc', 'th', 'tl')}
gh_floor = gh_m & ~whas & (E > 3640) & (E < 3760)
gh_med = {k: float(np.median(v[gh_floor])) for k, v in temps_t.items()}
check('Godshearth floor: +7 C (15 / -2), days 24, nights -10 or colder (%s)' % {k: round(v) for k, v in gh_med.items()},
      abs(gh_med['tm'] - 7) <= 1 and abs(gh_med['tw'] - 15) <= 1 and abs(gh_med['tc'] + 2) <= 1
      and abs(gh_med['th'] - 24) <= 1 and gh_med['tl'] <= -10)
gh_hi = gh_m & ~whas & (np.abs(E - 4500) < 150)
check('Godshearth cools with height (4.5 km: %.0f C vs the floor\'s %.0f C)' % (np.median(temps_t['tm'][gh_hi]), gh_med['tm']),
      float(np.median(temps_t['tm'][gh_hi])) <= gh_med['tm'] - 4)
gh_cls = [codes_test[int(k)] for k in c_grid_full[gh_floor]]
# the cold month crosses Koppen's -3 C at about 3,720 m: the floor's upper edge (3.72-3.76 km) is Dwb
check('Godshearth floor is mostly Cwb, the rest Dwb (%.0f%% Cwb)' % (100.0 * gh_cls.count('Cwb') / len(gh_cls)),
      gh_cls.count('Cwb') / len(gh_cls) >= .6 and gh_cls.count('Cwb') + gh_cls.count('Dwb') == len(gh_cls))
s_src = open(os.path.join(TOOL, 'model', 'src', '60-settlements.js'), encoding='utf-8').read()
check('The Gate (sthegate) stands at the Narrows, 1438,326 (ground %.0f m)' % E[326, 1438],
      '"id": "sthegate", "name": "The Gate", "type": "fort", "px": 1438, "py": 326' in s_src
      and abs(float(E[326, 1438]) - 1423.0) <= 50.0)
r99_t = next(r for r in R if r.get('id') == 'rmvraoas90co7')
gc_t = next(r for r in R if r.get('id') == 'rmw4vh9t20da4')
m99_t, mgc_t = G.poly(r99_t['points'], 1.0, 1.0, E.shape), G.poly(gc_t['points'], 1.0, 1.0, E.shape)
check('the Great Chasm\'s sill (1697,1028) is the Great Chasm\'s, not Region 99\'s; overlap %d edge cells' % int((m99_t & mgc_t).sum()),
      bool(mgc_t[1028, 1697]) and not bool(m99_t[1028, 1697]) and int((m99_t & mgc_t).sum()) <= 80)
# ---- 15. 5.1 edit 2 (edit_512.py, 2026-11-09): Godshearth's vent records (biomes/godshearth/PLAN.md section 8, model amendment 1)
gh_v = [v for v in D['vents'] if v.get('region') == 'rmw4wou2y1hhc']
check('Godshearth has its six vent records, kinds spring, geyser and fumarole (%d: %s)' % (len(gh_v), sorted({v.get('kind') for v in gh_v})),
      len(gh_v) == 6 and {v.get('kind') for v in gh_v} == {'spring', 'geyser', 'fumarole'})
gh_bad = [v['name'] for v in gh_v if not all(gh_m[int(round(p[1])), int(round(p[0]))] for p in (v.get('line') or [v['px']]))]
check('every Godshearth vent (and every point of its line) inside the caldera\'s polygon%s' % (': ' + ', '.join(gh_bad) if gh_bad else ''), not gh_bad)
gh_fl = [(v['name'], v['floor'], float(E[int(round(v['px'][1])), int(round(v['px'][0]))])) for v in gh_v]
check('every Godshearth vent\'s floor is the ground under it, within 60 m (%s)' % ', '.join('%.0f/%.0f' % (f, e) for _, f, e in gh_fl),
      all(abs(f - e) <= 60 for _, f, e in gh_fl))
check('every Godshearth vent carries T (60-100 C) and reach_m', all(60 <= v.get('T', 0) <= 100 and v.get('reach_m', 0) > 0 for v in gh_v))
v_src = open(os.path.join(TOOL, 'model', 'src', '30-vents.js'), encoding='utf-8').read()
check('the model draws fumaroles and springs as steam (30-vents.js)', "v.kind==='fumarole'" in v_src and "v.kind==='spring'" in v_src)
# ---- 16. 5.1 edit 3 (edit_513.py, 2026-11-09): Copper Glacier trimmed to the Firebliss Range, the Firebliss rivers
#          rerouted and carved, th and tl, the Firebliss vent records
import re as _re   # noqa: E402
defregs = _json.loads(_re.search(r'const defRegs = (\[.*?\]);\n', open(os.path.join(TOOL, 'model', 'src', '51-region-store.js'),
                                                                        encoding='utf-8').read(), _re.S).group(1))
cg_t = next(r for r in defregs if r['id'] in ('rmvcopperglacier', 'rmwetaguz7zhe'))
fb_t = next(r for r in defregs if r['id'] == 'rmw8hj62nmugn')
mcg_t, mfb_t = G.poly(cg_t['points'], 1.0, 1.0, E.shape) > .5, G.poly(fb_t['points'], 1.0, 1.0, E.shape) > .5
check('Copper Glacier and Firebliss share only their edge (%d cells); the cones and valleys are Firebliss\'s' % int((mcg_t & mfb_t).sum()),
      int((mcg_t & mfb_t).sum()) <= 150 and all(not mcg_t[y, x] and mfb_t[y, x] for x, y in
                                                ((104, 1304), (148, 1292), (206, 1284), (126, 1344), (184, 1318)))
      and bool(mcg_t[1148, 148]) and fb_t['notes'] != '')
lab_t, _ = nd.label(whas, structure=np.ones((3, 3)))
riv_t = {r['id']: r for r in D['rivers']}
for rid_t, lake_t in (('r_fb_west', (125, 1343)), ('r_fb_central', (184, 1318)), ('r_fb_east', (284, 1318))):
    r_t = riv_t[rid_t]
    lv_t = float(np.nanmedian(wlev[lab_t == lab_t[lake_t[1], lake_t[0]]]))
    # the record keeps every cell of its course, each a step (8-neighbour) from the last
    cells_t = [(int(y_), int(x_)) for x_, y_ in r_t['px']]
    check('%s: every vertex a cell, each a neighbour of the last (or across a lake)' % r_t['name'], all(
        max(abs(a_[0] - b_[0]), abs(a_[1] - b_[1])) == 1 or (whas[a_] and whas[b_] and lab_t[a_] == lab_t[b_])
        for a_, b_ in zip(cells_t[:-1], cells_t[1:])))
    dry_t = [float(E[c]) for c in cells_t if not whas[c]]
    climb_t = max([0.0] + [b - min(dry_t[:k + 1]) for k, b in enumerate(dry_t)])
    check('%s leaves its lake (%.0f m) and falls the whole way (climbs %.1f m); region and mouth recorded'
          % (r_t['name'], lv_t, climb_t),
          bool(whas[int(r_t['px'][0][1]), int(r_t['px'][0][0])]) and abs(r_t['source_m'] - lv_t) <= 1.0 and climb_t <= 1.0
          and r_t.get('region') == 'Firebliss Range' and r_t.get('to'))
for lake_t in ((125, 1343), (184, 1318), (238, 1322), (284, 1318)):
    lk_t = lab_t == lab_t[lake_t[1], lake_t[0]]
    rim_t = nd.binary_dilation(lk_t, structure=np.ones((3, 3))) & ~whas
    lv_t = float(np.nanmedian(wlev[lk_t]))
    check('the lake at %d,%d (%.0f m) keeps its rim at its level (lowest %.1f m)' % (lake_t + (lv_t, float(E[rim_t].min()))),
          float(E[rim_t].min()) >= lv_t - 1.0)
T15 = {k: P.raster(D, k, 'L').astype(int) - 90 for k in ('tm', 'th', 'tl', 'tw', 'tc')}
codes15 = [c['code'] for c in D['climate']['classes']]
land15 = ~whas & (P.raster(D, 'c', 'L') != codes15.index('O')) & (T15['tm'] > -89)
bad15 = land15 & ((T15['th'] <= -89) | (T15['tl'] <= -89) | (T15['th'] < T15['tw']) | (T15['tl'] > T15['tc']))
check('th and tl on every land cell, the hottest afternoon over its warm month and the coldest night under its cold one '
      '(%d cells not)' % int(bad15.sum()), int(bad15.sum()) == 0)
fbv = [v for v in D['vents'] if v.get('region') == 'Firebliss Range']
check('the five Firebliss vents have a crater floor and radius', len(fbv) == 5 and all(
    v.get('floor') and v.get('radius') and v['floor'] < v['peak'] for v in fbv))
# ---- 16. 5.1 edit 4 (edit_514.py, 2026-11-10): Ostrukh Riba into Lake Ostrukh, the north sill, Godstep's dry playa
ob = next(r for r in D['rivers'] if r['id'] == 'r_mb_siphon_breach')
ob_end = ob['px'][-1]
check('Ostrukh Riba leaves the flagship maar south (%s, %.0f m) and ends in Lake Ostrukh at 1,850 m (%s)' % (ob['px'][0], ob['source_m'], ob_end),
      ob['px'][0][1] > 1350 and ob['source_m'] == 2036.0 and ob['to'].get('lake_m') == 1850.0
      and bool(whas[int(round(ob_end[1])), int(round(ob_end[0]))]) and abs(float(wlev[int(round(ob_end[1])), int(round(ob_end[0]))]) - 1850.0) <= 2.0)
check('the flagship maar still holds 40 cells at 2,040 m', int((whas & (np.abs(np.nan_to_num(wlev) - 2040.0) < 1)
      & (np.hypot(xx_b - 1584, yy_b - 1348) < 8)).sum()) == 40)
check('the north breach is closed by the 2,050 m sill (ground %.0f m at 1580,1344)' % E[1344, 1580], float(E[1344, 1580]) >= 2049.0)
gsv = next(r for r in R if r.get('id') == 'rmvkbfspgsmr3')
gsv_m = G.poly(gsv['points'], 1.0, 1.0, E.shape)
check('Godstep valley has no highland-lake class on dry ground (%d cells)' % int((gsv_m & ~whas & (c_grid_full == codes_test.index('WH'))).sum()),
      int((gsv_m & ~whas & (c_grid_full == codes_test.index('WH'))).sum()) == 0)
# ---- 17. 5.1 edit 5 (edit_515.py, 2026-11-11): Godshearth's vents and outlet, the Loom Chasms, e highlands, the Stalker
#          Peaks, the Catch's oases, High Rift's gorge, the Xanadui names
gso = next((r for r in D['rivers'] if r['id'] == 'r_gh_spillway'), None)
check('the hot lake spills down the spillway to r442 (%s, %.1f m3/s)' % (gso and gso['name'], gso and gso['q_mouth_m3s'] or 0),
      gso is not None and gso['source_m'] == 3640.0 and gso['to'].get('river') == 'r442' and gso['q_mouth_m3s'] > 10
      and gso['px'][0][1] > 1394 and gso['to'].get('name') == next(r for r in D['rivers'] if r['id'] == 'r442')['name'])
rr = {r['id']: r for r in R}
check('region rmvraoas90co7 is the Loom Chasms', rr['rmvraoas90co7']['name'] == 'Loom Chasms')
m_lc = G.poly(rr['rmvraoas90co7']['points'], 1.0, 1.0, E.shape)
for nb_id in ('rmvstalkergate', 'rmvkknh1am4fw'):
    ov = int((m_lc & G.poly(rr[nb_id]['points'], 1.0, 1.0, E.shape)).sum())
    check('%s keeps out of the Loom Chasms (%d shared edge cells)' % (rr[nb_id]['name'], ov), ov <= 100)
check('rmvkaq9fftvpp is e highlands, and no region is named e inner wall',
      rr['rmvkaq9fftvpp']['name'] == 'e highlands' and not any(r['name'] == 'e inner wall' for r in R))
sp_m = G.poly(rr['rmwstalkerpks']['points'], 1.0, 1.0, E.shape) if 'rmwstalkerpks' in rr else None
check('the Stalker Peaks hold their four peaks and Hub 01', sp_m is not None and all(bool(sp_m[y, x]) for x, y in
      [(1287, 1293), (1321, 1481), (1397, 1505), (1411, 1409), (1344, 1409)]))
setts_t = {s['id']: s for s in P.settlements()}
catch_m = G.poly(rr['rmuf346nvpktx']['points'], 1.0, 1.0, E.shape)
oas = [setts_t.get('scatch%s01' % n) for n in ('kolli', 'arfwai', 'bitta', 'lasso')]
check('the Catch\'s four new oases stand on its floor at 1,000-1,600 m (%s)' % [o and (o['px'], o['py'], round(E[o['py'], o['px']])) for o in oas],
      all(o is not None and catch_m[o['py'], o['px']] and 1000 <= E[o['py'], o['px']] <= 1600 for o in oas))
vb = next(r for r in D['rivers'] if r['id'] == 'r_hr_verdigris')
g_cells = [(int(round(p[1])), int(round(p[0]))) for p in vb['px'] if 1361 <= p[0] <= 1395]
g_walls = [min(float(E[j - 2, i]), float(E[j + 2, i])) - float(E[j, i]) for j, i in g_cells]
check('High Rift\'s gorge: Verdigris Beck runs in a cut over the Caldron (walls %s m over its bed)' % [round(w) for w in g_walls],
      'gorge' in vb and all(float(E[j, i]) >= 2580.0 + 10 for j, i in g_cells) and np.median(g_walls) >= 30)
fz_t = _json.load(open(RN.FROZEN_NAMES_PATH, encoding='utf-8'))
check('r442 carries the owner\'s Xanadui name (%s)' % next(r for r in D['rivers'] if r['id'] == 'r442')['name'],
      next(r for r in D['rivers'] if r['id'] == 'r442')['name'] != 'Rīfar al-Bihār')
# ---- 18. 5.1 edit 6 (edit_516.py, 2026-11-11): the walls' forced rain removed; the outlet at the owner's ~129 m3/s
from edit_511 import gh_weight as _ghw   # noqa: E402
_w4 = _ghw(E.shape, whas)
_rain4 = P.raster(D, 'p', 'L').astype(float) / 255 * 4000
_band4 = (_w4 > 0.02) & ~gh_m & ~whas & (E >= 4000) & (E < 6000)
check('the Godthrone walls round Godshearth are dry again (4-6 km band %.0f mm)' % _rain4[_band4].mean(), _rain4[_band4].mean() < 400)
check('Godshearth keeps its own rain inside the caldera (%.0f mm)' % _rain4[gh_floor].mean(), 700 <= _rain4[gh_floor].mean() <= 950)
gso4 = next(r for r in D['rivers'] if r['id'] == 'r_gh_spillway')
check('Āirã Sitrīm carries about 129 m3/s (%.1f), perennial' % gso4['q_mouth_m3s'], 120 <= gso4['q_mouth_m3s'] <= 135 and gso4['perennial'])
# ---- 19. 5.1 edit 7 (edit_517.py, 2026-11-11, re-run 2026-11-16: narrower, in the valley's middle, a long isle in it):
#          Erewhon's caldera lake, its walls, volcanoes, islands, the Vale and the Alph's new head
import edit_517 as E517   # noqa: E402
yy_c, xx_c = np.mgrid[0:E.shape[0], 0:E.shape[1]].astype(float)
# after edit_517_vale_ring.py (DATA.landforms.vale_ring) the lake was pressed north and given a west arm: edit_517's shapes
# are read through that edit's warp (each cell's old row; an old point's new row), and the arm is the lake's own water
_vr = bool(D.get('landforms', {}).get('vale_ring'))
_yo = yy_c.copy()
if _vr:
    import edit_517_vale_ring as EVR   # noqa: E402
    _wv = EVR.Warp.from_report()
    _yo[EVR.WARP_BOX[1]:EVR.WARP_BOX[3], EVR.WARP_BOX[0]:EVR.WARP_BOX[2]] = _wv.rows(None)
    _fwd = lambda x_, y_: _wv.forward(x_, y_)   # noqa: E731
else:
    _fwd = lambda x_, y_: y_   # noqa: E731
_, _, r_c = E517.lake_frame(xx_c, _yo)
lk_full = r_c <= 1.0
if _vr:
    lk_full |= EVR.lake_mask(whas, wlev)
lk = lk_full & whas & (np.abs(np.nan_to_num(wlev, nan=0.0) + 520.0) <= 1.0)
isl_c = np.zeros(E.shape, bool)
for _, i_x, i_y, i_rx, i_ry, _ in E517.ISLANDS:
    isl_c |= E517.isle_r(xx_c, _yo, i_x, i_y, i_rx, i_ry) <= 1.0
if D.get('edit_546'):   # edit 46: Mount Abora's island cone dries the lake round the long isle out to its foot (lf_abora)
    _lfa = next(l_ for l_ in D['landforms']['landforms'] if l_['id'] == 'lf_abora')
    isl_c |= np.hypot(xx_c - _lfa['px'], yy_c - _lfa['py']) * 2000.0 <= _lfa['r_m'] + 1000.0
# (vale_ring: a cell of the old outline one cell off the water is the warp's rounding at the shore, not land in the lake)
_shore1 = (nd.distance_transform_edt(~EVR.lake_mask(whas, wlev)) <= 1.0) if _vr else np.zeros(E.shape, bool)
_lk_rng = (800, 950) if _vr else (1100, 1300)   # vale_ring: 0.62 of the width, and the arm's ~100 cells
check('Erewhon\'s caldera lake: %d cells wet at -520 m (%d-%d), %.0f m deep at most (>= 700 m), dry only on its islands' % (
    int(lk.sum()), _lk_rng[0], _lk_rng[1], -520.0 - float(E[lk].min())),
      _lk_rng[0] <= int(lk.sum()) <= _lk_rng[1] and -520.0 - float(E[lk].min()) >= 700.0
      and not bool((lk_full & ~whas & ~isl_c & ~_shore1).any()))
s_c = nd.distance_transform_edt(~lk_full)
wall2 = float(np.median(E[~lk_full & (np.abs(s_c - 2.0) < 0.5) & (yy_c > 1475) & (yy_c < 1545) & (xx_c > 805) & (xx_c < 880)]))
check('the caldera walls stand %.0f m over the lake two cells off the shore (>= 250 m)' % (wall2 + 520.0), wall2 + 520.0 >= 250.0)
for v_id, v_x, v_y, v_top, v_rb in E517.VOLCS:
    v_y = _fwd(v_x, v_y)
    _far = 16.0 if _vr else 15.0
    if v_id == 'volc_erewhon_middle' and D.get('edit_545'):
        # edit 45 (the owner, 2026-12-01): the Rim Post's volcano back where the vale ring found it, the shore kept north
        v_x, v_y, _far = (856, 1532, 24.0) if D.get('edit_545b') else (855, 1530, 24.0)
    v_h = float(E[int(round(v_y)), int(v_x)])
    check('%s (%d, %d) stands %.0f m over the lake (1.5-2.6 km), %.1f px back from the shore (10-%d)' % (
        v_id, v_x, v_y, v_h + 520.0, s_c[int(round(v_y)), int(v_x)], _far),
          1500.0 <= v_h + 520.0 <= 2600.0 and 10.0 <= s_c[int(round(v_y)), int(v_x)] <= _far)
    # (vale_ring: the east volcano stands 15.7 cells back, the lake's east end pressed away from it)
for i_id, i_x, i_y, i_rx, i_ry, i_c in E517.ISLANDS:
    i_y = _fwd(i_x, i_y)
    i_j, i_i = int(round(i_y)), int(round(i_x))
    check('island %s (%.1f, %.1f) is dry, %.0f m over the lake' % (i_id, i_x, i_y, E[i_j, i_i] + 520.0),
          not bool(whas[i_j, i_i]) and 20.0 <= float(E[i_j, i_i]) + 520.0 <= 320.0)
lf = D.get('landforms', {})
check('DATA.landforms holds the Pleasure Dome\'s island, off Erehwon\'s quays (its cell the shore bench, no shoal)',
      lf.get('format') == 'krator-landforms' and any(
          l_['id'] == 'lf_pleasure_dome_isle' and abs(l_['px'] - 841) <= 1.5 and abs(l_['py'] - 1507.6) <= 1.5
          for l_ in lf.get('landforms', [])))
alph = next(r for r in D['rivers'] if r['id'] == 'r070')
a_j, a_i = int(round(alph['px'][0][1])), int(round(alph['px'][0][0]))
check('the Alph (r070) leaves the lake\'s east tip (%s, bed %.1f m) and reaches its old course at 903.5,1529.5' % (
    alph['px'][0], alph['bed_m'][0]),
      bool(nd.binary_dilation(lk, iterations=3 if _vr else 2)[a_j, a_i]) and -523.0 <= alph['bed_m'][0] <= -520.0   # vale_ring: 2.6 rows off the pressed tip
      and [903.5, 1529.5] in alph['px'])
vale_t = (xx_c > 882) & (xx_c < 906) & (_yo > 1496) & (_yo < 1534) & (np.abs(E + 520.0) < 60.0)
check('the Vale is dry land between -560 and -460 m (%d cells, median %.0f m)' % (int(vale_t.sum()), float(np.median(E[vale_t]))),
      int(vale_t.sum()) >= (380 if _vr else 450) and not bool(whas[vale_t].any()) and -545.0 <= float(np.median(E[vale_t])) <= -480.0)   # vale_ring: the basin's east ridge takes ~50
for r_id in ('r613', 'r753', 'r492', 'r272'):
    r_t = next(r for r in D['rivers'] if r['id'] == r_id)
    check('%s ends in the lake' % r_id, bool(lk_full[int(round(r_t['px'][-1][1])), int(round(r_t['px'][-1][0]))])
          and r_t['to'].get('lake_m') == -520)
check('the Beacon\'s knoll (853,1540) is kept out of the rim\'s lowering: %.0f m, its crown %.0f m, the saddle %.0f m' % (
    float(E[1540, 853]), float(E[1540, 854]), float(E[1538, 854])),
      840.0 <= float(E[1540, 853]) <= 900.0 and float(E[1540, 854]) >= 860.0 and float(E[1538, 854]) >= 820.0)
for r_id in ('r488', 'r616'):
    r_t = next(r for r in D['rivers'] if r['id'] == r_id)
    check('%s joins the Alph in the Vale, or the lake at its east tip (%s)' % (r_id, r_t['to']),
          r_t['to'].get('river') == 'r070' or r_t['to'].get('lake_m') == -520)
# ---- 16. 5.1 edit 3, Voth (edit_513_voth.py, 2026-11-11; re-run on the merged model 2026-11-15): the Bay of Voth shrunk to Voth's page, its rim softened, the Turm
#          re-routed into the bay's south-east corner
import edit_513_voth as E513   # noqa: E402
sea_v = whas & (np.abs(np.nan_to_num(wlev, nan=0.0) - E513.SEA) <= 1.0)
vp_x, vp_y = E513.PIN
page_v = [(741, 1017), (742, 1016), (742, 1017), (742, 1018), (743, 1017)]
check("Voth's page water: its pin and %d cells wet at sea level (-1,500 m), 5-55 m deep" % len(page_v),
      bool(sea_v[vp_y, vp_x]) and all(bool(sea_v[j_, i_]) for i_, j_ in page_v)
      and all(-1555.0 <= float(E[j_, i_]) <= -1505.0 for i_, j_ in page_v))
lab_v, _ = nd.label(sea_v)
check("Voth's lake reaches the Ring Sea by its strait (one water body with 745,1004)",
      lab_v[vp_y, vp_x] == lab_v[1004, 745] and bool(sea_v[1010, 743]) and bool(sea_v[1006, 744]))
ob_v = np.zeros(E.shape, bool)
ob_v[1005:1029, 732:752] = True
check("the old Bay of Voth is land but for the page's water and the strait (%d of %d cells wet)" % (
    int((whas & ob_v).sum()), int(ob_v.sum())), int((whas & ob_v).sum()) <= 25)
nl_v = np.zeros(E.shape, bool)
nl_v[1006:1027, 734:751] = True                # the old bay's inside (its rectangle's edges are the old rim)
nl_v &= ~whas
check('the old bay\'s floor is low land, %.0f-%.0f m over the sea' % (float(E[nl_v].min()) + 1500.0, float(E[nl_v].max()) + 1500.0),
      float(E[nl_v].min()) > -1500.0 and float(E[nl_v].max()) < -1100.0)
rim_v = nd.binary_dilation(sea_v & ob_v, structure=np.ones((3, 3))) & ~whas
check("Voth's shore is low: %.0f m over the water at the median (<= 120 m)" % (float(np.median(E[rim_v])) + 1500.0),
      float(np.median(E[rim_v])) + 1500.0 <= 120.0 and float(E[rim_v].min()) > -1500.0)
turm = next(r for r in D['rivers'] if r['id'] == 'r029')
check("the Turm (r029) ends at the page's river mouth (%s) in the bay, %.1f m3/s, its last ~5 km at sea level" % (
    turm['px'][-1], turm['q_mouth_m3s']),
      abs(turm['px'][-1][0] - 742.44) < 0.05 and abs(turm['px'][-1][1] - 1018.58) < 0.05
      and turm['to'].get('sea') == 'Ring Sea' and 280.0 <= turm['q_mouth_m3s'] <= 300.0
      and all(-1500.5 <= b_ <= -1497.0 for b_ in turm['bed_m'][-3:]) and 'Voth' in turm['settlements'])
check('the Turm passes the Vindos\'s confluence (774.6, 1019.2) and the Vindos (r023) joins it',
      any(abs(p_[0] - 774.6) < 1.1 and abs(p_[1] - 1019.2) < 0.6 for p_ in turm['px'])
      and next(r for r in D['rivers'] if r['id'] == 'r023')['to'].get('river') == 'r029')
check('the eastern inlet\'s head is a dry delta (774-777 x 1018-1019) and the brayt still reaches the inlet',
      not bool(whas[1018:1020, 774:778].any()) and bool(sea_v[1015, 775]))
lf_v = {l_['id']: l_ for l_ in D['landforms']['landforms'] if l_['id'].startswith('lf_voth_')}
check('DATA.landforms holds Voth\'s water, narrows (1,120 m), strait (680 m), shelf, river and seven islets',
      {'lf_voth_water', 'lf_voth_narrows', 'lf_voth_strait', 'lf_voth_shelf', 'lf_voth_river'} <= set(lf_v)
      and sum(k_.startswith('lf_voth_isle_') for k_ in lf_v) == 7 and lf_v['lf_voth_strait']['width_m'] == 680
      and lf_v['lf_voth_narrows']['width_m'] == 1120 and len(lf_v['lf_voth_water']['parts']) == 10)
check("DATA.basins holds Voth's lake at -1,500 m and DATA.outlets its strait",
      any(b_.get('name') == "Voth's lake" and b_['level_m'] == -1500 for b_ in D['basins'])
      and any(o_.get('name') == "Voth's strait" for o_ in D['outlets']))
check('Torus (774,1007) unchanged: dry at %.0f m' % float(E[1007, 774]),
      not bool(whas[1007, 774]) and abs(float(E[1007, 774]) + 789.0) <= 2.0)
# ---- 17. Phēr (edit_517_pher.py, 2026-11-16; settlements/pher/PLAN.md): the pin on the wall's foot, its headland, east point
#          and stream as records (finer than the cells)
setts_p = {s_['id']: s_ for s_ in P.settlements()}
ph = setts_p.get('spher0north1')
_phy = 1489 if D.get('edit_550') else 1491   # edit 50 (5.1e50) moved Phēr's shore, ground and all, 2 cells north
check('Phēr (843,%d) is pinned, dry on the wall\'s foot (%.0f m), the lake two cells south' % (_phy, float(E[_phy, 843])),
      ph is not None and (ph['px'], ph['py']) == (843, _phy) and not bool(whas[_phy, 843]) and bool(whas[_phy + 2, 843])
      and -470.0 <= float(E[_phy, 843]) <= -420.0)
lf_p = {l_['id']: l_ for l_ in D['landforms']['landforms'] if l_['id'].startswith('lf_pher_')}
check('DATA.landforms holds Phēr\'s headland (two island records) and the cove\'s east point, all over the lake (-520 m)',
      set(lf_p) == {'lf_pher_headland', 'lf_pher_headland_tip', 'lf_pher_east_point'}
      and all(l_['water_m'] == -520.0 and l_['crest_m'] > -520.0 for l_ in lf_p.values()))
sw = next((r_ for r_ in D['rivers'] if r_['id'] == 'r_pher_swit'), None)
check('the Swīt Sitrīm runs downhill from the scarp\'s foot to the lake at Phēr\'s cove (%s)' % (sw and sw['px'][-1]),
      sw is not None and sw['perennial'] and sw['to'].get('lake_m') == -520
      and all(sw['bed_m'][i_ + 1] < sw['bed_m'][i_] for i_ in range(len(sw['bed_m']) - 1))
      and abs(sw['px'][-1][0] - 843) < 1.5 and abs(sw['px'][-1][1] - (_phy + 0.5)) < 1.0
      and not any(bool(whas[int(y_), int(x_)]) for x_, y_ in sw['px'][:-1]))

# ---- 15b. 5.1 edit 9 (edit_519.py; edit 7, edit_517.py, on main until the 2026-11-18 merge, 2026-11-12): the Slabfields (was Mid Basin): the slabs, the paterae, the springs
import re as _re   # noqa: E402
slab_src = open(os.path.join(TOOL, 'model', 'src', '51-region-store.js'), encoding='utf-8').read()
check('rmvmidbasin101 is named The Slabfields in the page\'s defaults, with its reconcile',
      '"id": "rmvmidbasin101", "name": "The Slabfields"' in slab_src and 'krator.regMerged.5.1e7' in slab_src)
for sl_x, sl_y, sl_lo, sl_name in ((1662, 1373, 4800, 'the Anvil'), (1715, 1364, 4300, 'the Halves (north-west)'),
                                   (1729, 1380, 4500, 'the Halves (south-east)'), (1599, 1396, 3000, 'the Leaner'),
                                   (1690, 1414, 5100, 'the Backstop')):
    sl_win = E[sl_y - 3:sl_y + 4, sl_x - 3:sl_x + 4]
    check('%s stands over %d m near %d,%d (max %.0f m)' % (sl_name, sl_lo, sl_x, sl_y, sl_win.max()), float(sl_win.max()) >= sl_lo)
an_col = [float(E[y, 1662]) for y in range(1368, 1385)]
check('the Anvil: a cliff on the north, a ramp falling south (%s)' % [round(v) for v in an_col],
      max(an_col[i + 1] - an_col[i] for i in range(4)) > 800 and all(b <= a + 5 for a, b in zip(an_col[4:12], an_col[5:13])))
for pa_x, pa_y, pa_lev, pa_nm in ((1601.5, 1388.6, 1997, 'the Leaner\'s Patera'), (1722.0, 1374.0, 3102, 'the Halves\' Patera')):
    pa_m = np.hypot(xx_b - pa_x, yy_b - pa_y) <= 1.5
    check('%s holds a closed spring lake at %d m' % (pa_nm, pa_lev),
          bool(whas[pa_m].all()) and float(np.abs(wlev[pa_m] - pa_lev).max()) <= 2.0
          and any(b.get('name') == pa_nm[0].upper() + pa_nm[1:] and b['level_m'] == pa_lev for b in D['basins']))
spr_ids = {r['id'] for r in D.get('springs', [])}
check('the Slabfields\' eight springs are in DATA.springs', len([i for i in spr_ids if i.startswith('spr_slab_')]) == 8)
# ---- 15c. 5.1 edit 8 (edit_518.py, 2026-11-16): the pancake domes in Firebliss and round Korona; the patera written and
#          held (PATERA_ON = False: the owner, 2026-11-16, main's Firebliss station 1 stands on the vale it would take)
check('the Firebliss Patera is held: no patera vent, the Great Firebliss Vale\'s tarn still at 184,1318',
      not any(v.get('kind') == 'patera' for v in D['vents']) and bool(whas[1318, 184]))
domes_t = D.get('domes', [])
check('ten pancake domes: five in Firebliss, five in Korona', len(domes_t) == 10
      and sum(d['region'] == 'Firebliss Range' for d in domes_t) == 5 and sum(d['region'] == 'Korona / NE' for d in domes_t) == 5)
for d in domes_t:
    dcx, dcy, dR = d['px'][0], d['px'][1], d['d_km'] / 4.0
    dr = np.hypot(xx_b - dcx, yy_b - dcy) / dR
    top_cells = E[dr < 0.6]
    check('dome %s: flat top at %d m (spread %.0f m) and %.0f m over the ground 1.5 radii out' % (
        d['id'], d['top_m'], float(top_cells.max() - top_cells.min()), d['top_m'] - float(np.median(E[(dr > 1.4) & (dr < 1.7)]))),
        float(top_cells.max() - top_cells.min()) <= 2.0 and abs(float(top_cells.max()) - d['top_m']) <= 2.0
        and d['top_m'] - float(np.median(E[(dr > 1.4) & (dr < 1.7)])) >= 300.0)
# edit_517_pher_rim.py (the owner, 2026-11-16, "do (a)"): the rim plain behind Phēr raised to the page's (its last plain
# cell over the stream at +10 m, not -30 m), still falling to the wall, and the stream's bed on it over the town's head
_wt = 1487 if D.get('edit_550') else 1489   # the wall's top: edit 50 moved Phēr's shore 2 cells north, easing the wall in
check('Phēr\'s rim plain is raised: the stream\'s column falls to the wall\'s top at %.0f m, its bed there %s m'
      % (float(E[_wt, 842]), sw and sw['bed_m'][12]),
      sw is not None and sw.get('rim_lift_m') == 40.0 and 0.0 <= float(E[_wt, 842]) <= 25.0
      and all(float(E[y_ + 1, 842]) < float(E[y_, 842]) for y_ in range(1480, _wt + 2))
      and sw['bed_m'][11] > 15.0 and float(E[_wt + 1, 842]) < -200.0)
# edit_517_vale_ring.py (the owner, 2026-11-17, "like that kind of effect with the Lake of the Vale"; "Whole lake"): the
# lake ringed by mountains, the land 8 km from the water about 1,000 m over it, peaks to ~1,600 m; the towns' ground kept
from scipy import ndimage as _nd
_lab, _ = _nd.label(whas & (np.abs(wlev + 520) < 1.0))
_lake = _lab == _lab[1493, 843]
_d = _nd.distance_transform_edt(~_lake)
_r8 = (_d > 3.5) & (_d <= 4.5) & ~whas
_ys, _xs = np.nonzero(_lake)
_r28 = (_d > 13.5) & (_d <= 14.5) & ~whas
check('the Lake of the Vale is longer and thinner (%d x %d km, was 142 x 62) and its basin rises to the rim: 8 km out '
      '%.0f m over the water, 28 km out %.0f m (max %.0f m)'
      % ((_xs.max() - _xs.min() + 1) * 2, (_ys.max() - _ys.min() + 1) * 2, float(E[_r8].mean()) + 520, float(E[_r28].mean()) + 520,
         float(E[_r28].max()) + 520),
      bool(D['landforms'].get('vale_ring')) and (_xs.max() - _xs.min() + 1) * 2 >= 170 and (_ys.max() - _ys.min() + 1) * 2 <= 50
      and float(E[_r8].mean()) + 520 > 750 and float(E[_r28].mean()) > float(E[_r8].mean())
      and -470.0 <= float(E[_phy, 843]) <= -420.0 and abs(float(E[1508, 841]) + 485.0) < 15)
# ---- 20. 5.1 edit 22 (edit_522_reshape.py: Gemini's reshape, its edit_517 of 2026-11-13, re-run 2026-11-17 as this
#          line's edit 8, carried onto claude/integration-4 2026-11-23 without its Firebliss domes: main's edit 8 has them): Spider Lake crater &
#          SW 9102 spillway, SE Tharn 108 km crater & cryo-tarn, Crookshore twin bays & Copper Tarn collar, n semiarid salt
#          lakes, Ring Isles shoals & Port Goto, Firebliss domes (Gemini's checks, landforms read from their file)
lfl20 = D['landforms']['landforms']
lfs20 = {lf['id']: lf for lf in lfl20}
check('edit_522_reshape keeps its SE Tharn crater and Copper Tarn collar (Spider and the bays gave way, 2026-11-23); '
      'the Firebliss domes are main\'s edit 8 (DATA.domes), not Gemini\'s three',
      {'lf_se_tharn_crater', 'lf_copper_tarn_collar'} <= set(lfs20) and not any(i.startswith('lf_fb_dome_') for i in lfs20))
r9102_20 = next(r for r in D['rivers'] if str(r['id']) == '9102')
r9101_20 = next(r for r in D['rivers'] if str(r['id']) == '9101')
# the reshape's Spider Lake crater and SW spillway gave way to continental-scope's Ria hydrology (its 9101 needs that
# ground: the owner's order, 2026-11-23); its check is dropped, lf_spider_crater with it
# edit 37 (2026-11-27) retuned the crater as Ricochet Peaks' Old Ice-Bowl, its floor at 5,100 m (was the 6,910 m tarn)
check('SE Tharn crater (1375,1525), edit 37\'s Old Ice-Bowl, holds its cryo-fumarole tarn at ~5,100 m (%.0f m) and its vent'
      % (float(wlev[1525, 1375]) if whas[1525, 1375] else -1),
      bool(whas[1525, 1375]) and 5000.0 <= float(wlev[1525, 1375]) <= 5200.0
      and any(v.get('name') == 'Tharn Cryo-Fumarole Cauldron' and v.get('kind') == 'fumarole' for v in D['vents']))
# the reshape's Crookshore twin bays gave way to Crook/Ria's Crook (the owner's order, 2026-11-23): their check dropped
check('n semiarid closed dam-relic salt lakes are recorded as salt lake basins',
      sum(1 for b in D['basins'] if b.get('kind') == 'salt lake' and 'Dam Relic' in b.get('name', '')) == 2)
check('Port Goto (920,703) stands dry directly adjacent to Ring Sea harbor water at (920,704)',
      (not whas[703, 920]) and bool(whas[704, 920]) and float(wlev[704, 920] - E[704, 920]) >= 5.0)
# ---- 21. 5.1e14 (2026-11-22): Gemini's settlement stages and pins (gemini/pins-and-settlement-stages-5.1, its section 19)
#          reconciled on this line: its stage checks kept; its counts, coordinates and Tabist removal give way to this line's
p10_src = open(os.path.join(TOOL, 'model', 'src', '10-panel.html'), encoding='utf-8').read()
EXPECTED_STAGES = [
    'city', 'town', 'village', 'fort', 'outpost',
    'cavern', 'arcology', 'inhabited ruin', 'ruin', 'ruined arcology',
]
check('60-settlements.js defines all 10 SETT_TYPES stages in hierarchy order',
      [m for m in _re.findall(r"\{k:'([^']+)'", s_src)] == EXPECTED_STAGES)
check('10-panel.html #settPills exposes filter pills for all 10 settlement stages',
      all(f'data-type="{k}"' in p10_src for k in EXPECTED_STAGES))
all_setts = P.settlements()
by_nm_21 = {s['name']: s for s in all_setts}
by_id_21 = {s['id']: s for s in all_setts}
# 5.1e10 landed the two salt works (edit 31) and 5.1e33 dropped the Twins (edit 28), both the owner's of 2026-11-24
# (the drop's batch was 5.1e26, renumbered in the integration-4 merge of 2026-11-26: the map session's 5.1e26 holds
# Arkerum and Whitelake, already merged by the published map's viewers)
check('%d unique pins across the 10 stages; the duplicates on the ids Gemini\'s population data keys (%s); the salt works in and the Twins out' % (
    len(all_setts), ', '.join(i for i in ('spalewharf01', 'sbabalhawa01', 'sxangold01', 'svhmyhf33w', 's0zgu7u6yb')
                              if i not in by_id_21) or 'all there'),
      len({s['id'] for s in all_setts}) == len(all_setts)
      and {s['type'] for s in all_setts} <= set(EXPECTED_STAGES)
      and all(i in by_id_21 for i in ('spalewharf01', 'sbabalhawa01', 'sxangold01', 'svhmyhf33w', 's0zgu7u6yb'))
      and not any(i in by_id_21 for i in ('gem_palewharf', 'gem_godsgate', 'gem_twins_pass', 'smgxtultfq', 'skwl1d2hdu',
                                          'sthetwins01'))
      and sum(1 for s in all_setts if s['name'] == 'Port Tobin') == 1
      and 'SETT_DROPPED' in s_src)
check('the Twins dropped in SETT_DROPPED 5.1e33 and gone from defSetts and every add batch (edit 28)',
      'sthetwins01' not in by_id_21 and "'5.1e33':[\"sthetwins01\"]" in s_src
      and s_src.count('"sthetwins01"') == 1)
check('the two salt works landed in the reserved batch 5.1e10 as outposts on their own ground (edit 31; Solta moved by edit 58)',
      "'5.1e10':" in s_src
      and all(by_id_21[i]['type'] == 'outpost' for i in ('svhmyhf33w', 's0zgu7u6yb'))
      and (by_id_21['svhmyhf33w']['px'], by_id_21['svhmyhf33w']['py']) == (1080, 1428)
      and (by_id_21['s0zgu7u6yb']['px'], by_id_21['s0zgu7u6yb']['py']) == (1168, 1124))
check('Bab al-Hawa on the Godsgate thalweg at 1027,1258 and Esper named (edits 29 and 31)',
      (by_id_21['sbabalhawa01']['px'], by_id_21['sbabalhawa01']['py']) == (1027, 1258)
      and by_id_21['sq11desertw7']['name'] == 'Esper')
check('living ruins classified as inhabited ruin (Carcosa, Henge, Leng, Stair, Noa\'s Regret, Port Visas, Hall of Heroes, Corpus)',
      all(by_nm_21.get(nm, {}).get('type') == 'inhabited ruin' for nm in (
          'Carcosa', 'Henge', 'Leng', 'Stair', "Noa's Regret", 'Port Visas', 'Hall of Heroes', 'Corpus')))
# Parabola left that list in edit 31: the owner, 2026-11-24, "parabola is the arcology now"
check('Parabola typed as the Bowl arcology at 970,1186 (edit 31)',
      by_nm_21.get('Parabola', {}).get('type') == 'arcology'
      and (by_nm_21['Parabola']['px'], by_nm_21['Parabola']['py']) == (970, 1186))
check('strongholds classified as fort (Span, Blade, Bastion, Fort Vaklu, Tzunfort, The Gate, Strongwall, Veil, Tallhouse, Tzinguard, the Baelu forts)',
      all(by_nm_21.get(nm, {}).get('type') == 'fort' for nm in (
          'Span', 'Blade', 'Bastion', 'Fort Vaklu', 'Tzunfort', 'The Gate', 'Strongwall',
          'Veil', 'Tallhouse', 'Tzinguard'))
      and all(by_id_21[i]['type'] == 'fort' for i in ('sqdxhk5fyd', 'shijs5pm39', 'so1jl0hoo4')))
check('intermediate centres classified as town; Port Tobin at 956,944 (s06eu913kl), Port Goto at 920,703; Thalaba (owner) a town, Amaro (Shumar) a city',
      all(by_nm_21.get(nm, {}).get('type') == 'town' for nm in (
          'Spirladunon', 'Tallwalls', 'Pinnacle Rock', "Mav's Refuge", 'Nulab', 'Furrow', 'Pontus',
          'Mantis', 'Serai', 'Locus', 'Mungo', 'Mirabilis', 'Glaive', 'Longsong', 'Port Tobin', 'Port Goto',
          'Port Mira', 'Nephtos', 'Ybera', 'Sunu-Ashru', 'Sethas', 'Dapor', 'Daridel',
          'Kirstabal', 'Stahlborn', 'Silkhead', 'Skywatch', 'Qoold Lheek', 'Ostrukh-on-Water',
          'Spider Lake Weirs', 'Peak Coyote Plume-Camp', 'Thalaba'))
      and by_nm_21['Amaro']['type'] == 'city' and by_id_21['s5p5j083tj']['type'] == 'town'
      and (by_nm_21['Port Tobin']['id'], by_nm_21['Port Tobin']['px'], by_nm_21['Port Tobin']['py']) == ('s06eu913kl', 956, 944)
      and (by_nm_21['Port Goto']['px'], by_nm_21['Port Goto']['py']) == (920, 703)
      and (by_nm_21['Sfenops']['px'], by_nm_21['Sfenops']['py'], by_nm_21['Sfenops']['type']) == (1282, 663, 'city')
      and 'seur98e8mv' not in by_id_21 and 'seur98e8mv' in by_nm_21['Sfenops']['notes']
      and (by_nm_21['Liikofi']['px'], by_nm_21['Liikofi']['py'], by_nm_21['Liikofi']['type']) == (1316, 797, 'city'))
reg_names_lower = [r['name'].strip().lower() for r in R]
REQ_REGS_21 = [
    'frogmen', 'hookfleet', 'tiguantin', 'andaru', 'screamer country',
    'east ring isles', 'steampits', 'ruins of nazar', 'jabal shiekdom', 'kimr',
]
check('the 10 reconciled political & geographic regions present once each',
      all(reg_names_lower.count(rn) == 1 for rn in REQ_REGS_21))
check('Dhelv and Shurpu-Dhelv (Zeijani caverns) stand on dry inland Throne land, not water',
      by_nm_21['Dhelv']['type'] == 'cavern'
      and not bool(whas[by_nm_21['Dhelv']['py'], by_nm_21['Dhelv']['px']])
      and not bool(whas[by_nm_21['Shurpu-Dhelv']['py'], by_nm_21['Shurpu-Dhelv']['px']]))
rr_21 = {r['id']: r for r in R}
check('Ria Valley & Crook 20-region breakdown (%d regions, the six coarse ones gone) and notes on the dome, compass hills, weeping valley' % len(R),
      len(R) >= 149   # 149 after 5.1e14; continental-scope's political regions since (5.1e24)
      and not any(i in rr_21 for i in ('rmvriavalley', 'rmvdoubledelta', 'rmvthearch', 'rmvthecrook', 'rmvcopperglacier', 'rmvtharnuplands'))
      and all(rid in rr_21 and rr_21[rid].get('notes') for rid in ('rmweubdnyts8y', 'rmweu4kpowzji', 'rmwetzg8idewz')))
# ---- 22. 5.1 edit 9 (edit_521_strongwall.py, 2026-11-23): Strongwall's slot kept, its pit filled, the watch posts and
#          the House of the Tempest (settlements/strongwall/PLAN.md W0, V0)
check('Strongwall\'s slot, row 1641, is the fault trough the owner kept (316 m at 913, -356 m at 918, -347 m at 920)',
      abs(float(E[1641, 913]) - 316) <= 3 and abs(float(E[1641, 918]) + 356) <= 3 and abs(float(E[1641, 920]) + 347) <= 3
      and float(E[1640, 912]) > 700.0)
check('the old pin\'s pit (913-915, 1633-1635) is filled to the bench (%.0f-%.0f m)' % (
    float(E[1633:1636, 913:916].min()), float(E[1633:1636, 913:916].max())),
      float(E[1633:1636, 913:916].min()) >= 400.0 and float(E[1633:1636, 913:916].max()) <= 500.0)
sw_ids = ('sswpostg1', 'sswpostg2', 'sswpostg3', 'sswpostr1', 'sswpostr2', 'sswpostr3', 'stempest0001', 'stempestlk01')
check('Strongwall\'s six watch posts, the House of the Tempest and its lookout are pinned, dry, of the Xanadu Sultanate',
      all(i in by_id_21 for i in sw_ids)
      and all(not bool(whas[by_id_21[i]['py'], by_id_21[i]['px']]) and by_id_21[i].get('polity') == 'Xanadu Sultanate'
              for i in sw_ids)
      and (by_id_21['sxan7r1sln']['px'], by_id_21['sxan7r1sln']['py']) == (912, 1640))
# 5.1e17 (2026-11-23): the Marches' west and south watch forts (settlements/marches, records only)
check('the Marches\' west (818,1531) and south (843,1546) watch forts are pinned, dry forts of the Xanadu Sultanate',
      all(i in by_id_21 and by_id_21[i]['type'] == 'fort' and not bool(whas[by_id_21[i]['py'], by_id_21[i]['px']])
          for i in ('smarchw0001', 'smarchs0001'))
      and (by_id_21['smarchw0001']['px'], by_id_21['smarchw0001']['py']) == (818, 1531)
      and (by_id_21['smarchs0001']['px'], by_id_21['smarchs0001']['py']) == (843, 1546))
# ==== 23-25: continental-scope's own checks (freeze/continental-scope-1123, 045bd9308), taken in the 2026-11-23 re-run;
#      the owner's order: Crook/Ria on the Crook and Farside, the Beacon's knoll this line's
# ---- 23. continental-scope, its edit 21 (edit_521_wave0_hygiene.py, 2026-11-22): Wave 0 Pre-Build Hygiene Batch
check('East Abyss floor lift: Reed ~-1,750 m (wet), Sfenops ~-1,370 m, Liikofi ~-1,358 m, Middle Tabisti ~-1,398 m, Mungo ~-1,433 m',
      bool(whas[678, 1280]) and abs(float(E[678, 1280]) - (-1750.0)) <= 5.0 and abs(float(wlev[678, 1280]) - (-1748.6)) <= 3.0
      and abs(float(E[663, 1282]) - (-1370.0)) <= 5.0 and abs(float(E[797, 1316]) - (-1358.0)) <= 5.0
      and abs(float(E[761, 1311]) - (-1398.0)) <= 5.0 and abs(float(E[828, 1322]) - (-1433.0)) <= 5.0)
check('Southern East Abyss untouched: Lower Verge (-1,685 m), Yuni North (-1,887 m), Locus (-2,403 m)',
      abs(float(E[949, 1268]) - (-1684.9)) <= 1.0 and abs(float(E[994, 1268]) - (-1886.8)) <= 1.0
      and abs(float(E[1043, 1267]) - (-2402.6)) <= 1.0)
w_lbl4_t, _ = nd.label(whas, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], dtype=int))
r045_t = next(r for r in D['rivers'] if r['id'] == 'r045')
check('Soda Lake (lbl=54) 4-connected -60 m tongue reaches (912,531) off dry Port Koron (912,532) with r045 mouth',
      bool(whas[531, 912]) and not bool(whas[532, 912]) and w_lbl4_t[425, 932] == w_lbl4_t[531, 912]
      and abs(float(wlev[531, 912]) - (-59.8)) <= 1.5 and -52.0 <= float(E[532, 912]) <= -30.0
      and r045_t['to'].get('lake_m') == -60 and abs(r045_t['to']['at_px'][1] - 531.0) <= 1.0
      and any(b.get('id') == 'B_korona_sodalake' for b in D['basins']))
setts_w0 = {s['id']: s for s in P.settlements()}
check('Wave 0 deduplicated skwl1d2hdu removed, Dorado marked drowned, Tungang bore marked subterranean, Thera stage ruin',
      'skwl1d2hdu' not in setts_w0 and setts_w0['sbxpx1u95q'].get('drowned') is True
      and setts_w0['s4i2tk5zvf'].get('layer') == 'subterranean' and setts_w0['sthera0001'].get('stage') == 'ruin')
for w0_sid, w0_xy in (
    ('s0w2mwd7xq', (701, 838)), ('s4t3y092qc', (994, 827)), ('syen8wxax5', (780, 787)), ('ski7uk8fjc', (920, 703)),
    ('sxvb4k4024', (705, 1129)), ('skzuw4a73a', (1057, 621)), ('s06eu913kl', (956, 944)), ('s1ugpi6uas', (498, 644)),
    ('sfuf85wred', (555, 957)), ('slm5ul15lp', (934, 424)), ('sttkxo9ndy', (1015, 1430)), ('sk9e4psl4b', (1687, 1555)),
    ('ssideros01', (744, 784)), ('stauranga1', (848, 897)), ('swheel0001', (405, 886)), ('sthera0001', (526, 955)),
    ('ssaltwhit1', (486, 837)), ('syuninrth1', (1268, 994)), ('smidtabis1', (1311, 761)), ('sportkoron', (912, 532)),
    ('swahatsham', (1165, 652)),
):
    s_w0 = setts_w0.get(w0_sid)
    check('Wave 0 pin %s (%s) stands on dry ground at %s' % (w0_sid, s_w0 and s_w0['name'], w0_xy),
          s_w0 is not None and (int(s_w0['px']), int(s_w0['py'])) == w0_xy and not bool(whas[w0_xy[1], w0_xy[0]]))
regs_w0 = {r['id']: G.poly(r['points'], 1.0, 1.0, E.shape) > 0.5 for r in P.regions()
           if r.get('kind') == 'political' or r['id'] == 'rmuwd2cwvipmq'}
check('Wave 0 polygons: Zeijani, Yusar enclaves, Eternal State Farside/Bastion, Jimjam Skywatch/Ardent, Yeti Leng, Nomad Country East Abyss',
      bool(regs_w0['rmvlqffsaj2v0'][703, 920]) and not bool(regs_w0['rmvlp5pd3ug40'][703, 920])
      and bool(regs_w0['rzeijani0001'][776, 840]) and not bool(regs_w0['rmuooc7krl9f8'][776, 840])
      and not bool(regs_w0['rmuca1tm8hito'][712, 800]) and not bool(regs_w0['rmuhd0r5n1coe'][923, 809])
      and not bool(regs_w0['rmuhd0r5n1coe'][1058, 1016]) and not bool(regs_w0['rmw5rzefnfapk'][897, 848])
      and bool(regs_w0['ryusarcarco1'][812, 395]) and not bool(regs_w0['rmvg89rejmqat'][812, 395])
      and bool(regs_w0['ryusarhenge1'][735, 457]) and not bool(regs_w0['rmvg89rejmqat'][735, 457])
      and bool(regs_w0['rmvg89rejmqat'][627, 536]) and bool(regs_w0['rmvg89rejmqat'][516, 315])
      and not bool(regs_w0['rmvg89rejmqat'][418, 346])
      and bool(regs_w0['rmx1oc3uori4t'][470, 776]) and bool(regs_w0['rmx1oc3uori4t'][478, 826])
      and not bool(regs_w0['rmx1oc3uori4t'][553, 830]) and not bool(regs_w0['rmuwd2cwvipmq'][553, 830])
      and bool(regs_w0['rmvkkra7o3ep4'][554, 490])
      and bool(regs_w0['rmucc476rj9ie'][652, 1165]) and bool(regs_w0['rmucc476rj9ie'][639, 1276])
      and not bool(regs_w0['rmucc476rj9ie'][678, 1280]) and not bool(regs_w0['rmucc476rj9ie'][828, 1322]))

# ---- 24. continental-scope, 5.1e22 + 5.1e23: 39 Ria rivers, 22 Continental Canals (`DATA.canals`), and `[B]`/`[D]` pins
canals_523 = D.get('canals') or []
check('5.1e23 DATA.canals holds all 22 engineered canals across Eternia (8), Ria (7), Iziz (2), Hykkousoi (2) & Voth (3)',
      len(canals_523) == 22
      and sum(1 for c in canals_523 if c['culture'] == 'eternian') == 8
      and sum(1 for c in canals_523 if c['culture'] == 'ria') == 7
      and sum(1 for c in canals_523 if c['culture'] == 'iziz') == 2
      and sum(1 for c in canals_523 if c['culture'] == 'ys') == 2
      and sum(1 for c in canals_523 if c['culture'] in ('voth', 'shim')) == 3)
ria_rivs_522 = [r for r in D.get('rivers', []) if isinstance(r.get('id'), int) and (r['id'] in (9101, 9102, 9103, 9104, 9106, 9107, 9108, 9109) or 9201 <= r['id'] <= 9232)]
check('5.1e22 Ria & Shroudhills holds >= 39 sinuous dendritic rivers (%d)' % len(ria_rivs_522), len(ria_rivs_522) >= 39)
for e23_sid, e23_xy in (
    ('sshimrest01', (655, 1111)), ('s5x27pj6hn', (792, 860)), ('sn6y4sx8tr', (819, 552)),
    ('sirb5um6cr', (671, 930)), ('sy42jwlyk4', (777, 1003)), ('sjau3958qz', (723, 885)),
    ('sshuangzha1', (450, 782)), ('slingkou001', (445, 645)), ('swuxicoll01', (416, 782)),
    ('smakouiron1', (702, 182)), ('sbeacon00001', (853, 1540)), ('sgihon00001', (955, 1608)),   # the Beacon: this line's pin (C's sbeacon0001 a duplicate)
):
    s_23 = setts_w0.get(e23_sid)
    check('5.1e23 pin %s (%s) stands on dry ground at %s' % (e23_sid, s_23 and s_23['name'], e23_xy),
          s_23 is not None and (int(round(s_23['px'])), int(round(s_23['py']))) == e23_xy and not bool(whas[e23_xy[1], e23_xy[0]]))

# ---- 25. continental-scope, 5.1e20 v2: Iron Republic Mega-Switzerland (8 flooded glacial lakes, > 7,000 m cordilleras, 8 outlets & 9 dry pins)
ir_basins = {b['id']: b for b in (D.get('basins') or []) if b.get('region') == 'rmufxti8qwcxy'}
check('5.1e20 v2 Iron Republic holds all 8 stepped Swiss glacial lakes (>= 8,500 km2)',
      set(ir_basins.keys()) == {'L1_roketsjo', 'L2_korsvatn', 'L3_glasklar', 'L4_kaskejtsjo', 'L5_nordsjo', 'L6_stalsjo', 'L7_malmtjarn', 'L8_jurasjo'}
      and sum(b['km2'] for b in ir_basins.values()) >= 8500
      and all(180 <= b['depth_m'] <= 750 for b in ir_basins.values()))
ir_mask_t = regs_w0['rmufxti8qwcxy']
check('5.1e20 v2 Iron Republic High Alps culminate > 7,000 m with > 5,000 high-alpine snow cells',
      float(E[ir_mask_t].max()) > 7000.0 and int(((E > 5400.0) & ir_mask_t).sum()) >= 5000)
ir_out_names = {o.get('from') for o in (D.get('outlets') or []) if isinstance(o.get('from'), str)}
check('5.1e20 v2 DATA.outlets holds all 8 Iron Republic lake spillways',
      {'Roketsjö', 'Korsvatn', 'Glasklar-Sjö', 'Kaskejt-Sjö', 'Nordsjö', 'Stålsjö', 'Malmtjärn', 'Jurasjö'}.issubset(ir_out_names))
for ir_sname, ir_xy in (
    ('Roketstad', (632, 716)), ('Glaive', (599, 721)), ('Footfall', (560, 767)),
    ('Urverkstad', (591, 801)), ('Cascade', (568, 841)), ('Slussport', (576, 693)),
    ('Korshamn', (627, 740)), ('Stahlborn', (618, 859)), ('Lipp', (691, 619)),
):
    check('5.1e20 v2 Iron Republic pin %s stands on dry bench at %s' % (ir_sname, ir_xy),
          not bool(whas[ir_xy[1], ir_xy[0]]) and float(E[ir_xy[1], ir_xy[0]]) >= 2200.0)
# ---- 26. 5.1 edit 27 (edit_527_lightwall.py, 2026-11-23): Lāitwāl's bay and wall (settlements/lightwall/PLAN.md
#          section 10; the owner, "change the world"): the lake a cell south of the pin, the fault's face a cell north
check('Lāitwāl (1028,1653) on its bench (%.0f m, dry): the lake on 1028,1654 and its wall 1,000 m higher on 1028,1652 (%.0f m)'
      % (float(E[1653, 1028]), float(E[1652, 1028])),
      not bool(whas[1653, 1028]) and bool(whas[1654, 1028]) and abs(float(wlev[1654, 1028]) - 1315.05) <= 1.0
      and float(E[1652, 1028]) - float(E[1653, 1028]) >= 1000.0
      and all(float(E[1652, x_]) >= 2600.0 for x_ in range(1026, 1031)))
# ---- 27. 5.1 edit 28 (edit_528_ria_sound.py, 2026-11-24): Ria Sound natural 3-river dendritic ria & East Bluff Kuruneva seat
_oc_lbl = int(w_lbl4_t[100, 100])
_rs_rivs = {str(r['id']): r for r in D['rivers'] if str(r.get('id')) in ('9101', '9107', '9108')}
_rs_pin = setts_w0.get('sriasound1')
check('Ria Sound dendritic ria is 4-connected to the NW Ocean across S-bend narrows (622,141, %.0f m) and Floating City bay (635,138, %.0f m)'
      % (float(E[141, 622]), float(E[138, 635])),
      _oc_lbl > 0 and int(w_lbl4_t[141, 622]) == _oc_lbl and int(w_lbl4_t[138, 635]) == _oc_lbl
      and float(E[141, 622]) <= -25.0 and float(E[138, 635]) <= -40.0)
check('Ria Sound rivers 9101 (Rīwa-Wāta), 9107 (Suur-Neva) & 9108 (Musta-Jõgi) each reach 4-connected ocean water at 0 m',
      set(_rs_rivs.keys()) == {'9101', '9107', '9108'}
      and all(r['to'].get('sea') == 'ocean' and r.get('mouth_m') == 0.0
              and int(w_lbl4_t[int(round(r['px'][-1][1])), int(round(r['px'][-1][0]))]) == _oc_lbl
              for r in _rs_rivs.values()))
check('East Bluff Kuruneva pin sriasound1 (649,141) stands dry at %.0f m inside r27arcflow1, 1 cell south of %.0f m harbor water'
      % (float(E[141, 649]), float(E[140, 649])),
      _rs_pin is not None and (int(_rs_pin['px']), int(_rs_pin['py'])) == (649, 141)
      and _rs_pin.get('polity') == 'Arcflow Republics'
      and not bool(whas[141, 649]) and float(E[141, 649]) >= 80.0
      and bool(whas[140, 649]) and float(E[140, 649]) <= -12.0
      and bool(regs_w0['r27arcflow1'][141, 649]) and not bool(regs_w0['rmx1neldts3fy'][141, 649]))
# ---- 28. 5.1e38 (2026-11-28): Hayrant Circuit E6 provincial capital Kuran-Horu and towns Kep-Kotan & Cink-Kotan
et_mask_t = regs_w0['rmvg89rejmqat']
for hy_sid, hy_name, hy_type, hy_xy, hy_min_e in (
    ('shykuranhoru', 'Kuran-Horu', 'city', (370, 691), 3000.0),
    ('shykepkotan1', 'Kep-Kotan', 'town', (312, 581), 2300.0),
    ('shycinkkotan', 'Cink-Kotan', 'town', (342, 791), 3000.0),
):
    s_hy = setts_w0.get(hy_sid)
    check('5.1e38 Hayrant %s %s (%s) stands on dry Eternal State highland bench at %s' % (hy_type, hy_name, hy_sid, hy_xy),
          s_hy is not None and s_hy['name'] == hy_name and s_hy['type'] == hy_type
          and s_hy.get('polity') == 'Eternal State'
          and (int(s_hy['px']), int(s_hy['py'])) == hy_xy
          and not bool(whas[hy_xy[1], hy_xy[0]]) and bool(et_mask_t[hy_xy[1], hy_xy[0]])
          and float(E[hy_xy[1], hy_xy[0]]) >= hy_min_e)
# ---- 29. 5.1 edit 39 (edit_539_lore_records.py, 2026-11-29): the owner's lore, pins and polygons
_regs39 = {r['id']: r for r in P.regions()}
check('5.1e39 five redrawn polygons take their new ids and the old ids are retired',
      all(n in _regs39 for n in ('rmwzq1pa88m7q', 'rmwzq292w0qc9', 'rmx1m5448gchj', 'rmx1neldts3fy', 'rmx1oc3uori4t'))
      and not any(o in _regs39 for o in ('rmwx28eysqk2e', 'rmw4wizrk66e1', 'rmw5ruqmv60t3', 'r27lowria01', 'rmv9g32xg2gqt')))
check('5.1e39 the Ikkis, Arc Head, Mo-Veche and the Hill People carry the owner\'s lore',
      all('the owner, 2026-11-29' in (_regs39.get(i) or {}).get('notes', '') for i in
          ('rmx1nf77tfr5b', 'rmx1nhpy1ucz6', 'rmx1noz1z2bio', 'rmx1njk3em7bi', 'rmx1ni8pak2gt', 'rmx1ngefr9z1y', 'rmx1ngwbd2nk1')))
check('5.1e39 renames: Spear-Queens, Shrouded Hills, Floating City (inhabited ruin), Yonni a town',
      _regs39['r27yonnishr']['name'] == 'Spear-Queens' and _regs39['rmwetizlzivnz']['name'] == 'Shrouded Hills'
      and setts_w0['sriasound1']['name'] == 'Floating City' and setts_w0['sriasound1']['type'] == 'inhabited ruin'
      and setts_w0['svd298453u']['type'] == 'town')
for s39, n39, p39 in (('sx575v3pm5', 'Torque', None), ('sl03a4q4f6', 'Jamrock', 'Jimjam'), ('s5je984z4w', 'Hub 02', None),
                      ('spkx2b91v8', 'North Citadel', 'Society of the Needle'), ('sbbosjej30', 'Arc Head', 'Arc Head Rep.'),
                      ('s9o1n70zuk', 'Lake Reavers', 'Free Clans'), ('s3h76edig2', 'Dimer', None)):
    r39 = setts_w0.get(s39)
    check('5.1e39 pin %s (%s) is in the model with its lore' % (n39, s39),
          r39 is not None and r39['name'] == n39 and r39.get('polity') == p39 and 'the owner, 2026-11-29' in r39.get('notes', ''))
# ---- 30. 5.1 edit 39c: the Hām-Tsēk past Silkbranch in the gorge south of its old course; Kōmpa-Ēsta through Lodestone
_rv39 = {str(r_['id']): r_ for r_ in D['rivers']}
_h39 = np.array(_rv39['9102']['px']); _k39 = np.array(_rv39['9220']['px'])
_hb39 = np.array(_rv39['9102']['bed_m'])
check('5.1e39c Hām-Tsēk passes Silkbranch (%.1f px) and north of the Korona village at 1063,345 (%.1f px), into the Rīwa-Wāta, bed falling'
      % (np.hypot(_h39[:, 0] - 912, _h39[:, 1] - 189).min(), np.hypot(_h39[:, 0] - 1063, _h39[:, 1] - 345).min()),
      np.hypot(_h39[:, 0] - 912, _h39[:, 1] - 189).min() <= 4.0 and np.hypot(_h39[:, 0] - 1063, _h39[:, 1] - 345).min() <= 16.0
      and _h39[np.hypot(_h39[:, 0] - 1063, _h39[:, 1] - 345).argmin(), 1] < 345 and str(_rv39['9102']['to']['id']) == '9101'
      and bool(np.all(np.diff(_hb39) <= 0)))
check('5.1e39c Kōmpa-Ēsta (9220) runs the old lower course through Lodestone (1058,224) as a smaller river (%.0f m3/s)'
      % _rv39['9220']['q_mouth_m3s'],
      np.hypot(_k39[:, 0] - 1058, _k39[:, 1] - 224).min() <= 1.5 and _rv39['9220']['q_mouth_m3s'] < 500
      and all(str(_rv39[t_]['to']['id']) == '9220' for t_ in ('9218', '9219', '9221')))
# ---- 31. 5.1 edit 39b: Region 177's eight branch valleys off edit 37's chain
_v39 = [float(E[y_ - 3:y_ + 4, x_ - 3:x_ + 4].min()) for x_, y_ in ((286, 880), (294, 916), (297, 992), (258, 964))]
check('5.1e39b Region 177 branch valleys cut into the wall (floors mid-branch %s m, the wall round them 6-9.5 km)' % [round(v) for v in _v39],
      _v39[0] <= 3600 and _v39[1] <= 3900 and _v39[2] <= 4600 and _v39[3] <= 4400)
# ---- 32. 5.1 edit 40: Eidolon on Arcbeam's old pin, Arcbeam at its gorge
_ei = setts_w0.get('skz25tuq0w'); _ab = setts_w0.get('sarcbeam1120')
check('5.1e40 Eidolon at 1016,1058 (skz25tuq0w) and Arcbeam on dry ground at its gorge, 1120,190',
      _ei is not None and _ei['name'] == 'Eidolon' and (_ei['px'], _ei['py']) == (1016, 1058)
      and _ab is not None and _ab['name'] == 'Arcbeam' and (_ab['px'], _ab['py']) == (1120, 190) and not bool(whas[190, 1120])
      and not any(s_['name'] == 'Arcbeam' and s_['id'] != 'sarcbeam1120' for s_ in setts_w0.values()))
# ---- 33. 5.1 edit 41: Esper moved down beside the Bruk cedra
_es = setts_w0.get('sq11desertw7')
check('5.1e41 Esper at 1037,1085 on dry ground, under 800 m, beside its river (the old pin stood 231 m above it)',
      _es is not None and _es['name'] == 'Esper' and (_es['px'], _es['py']) == (1037, 1085)
      and not bool(whas[1085, 1037]) and float(E[1085, 1037]) < 800)
# ---- 34b. 5.1 edit 44: the Oidong Valley's lower walls, foothills and rain, from the Godot-native valley, to the local rim
_b44 = np.load(os.path.join(TOOL, '..', '..', 'godot', 'data', 'oidong-valley', 'region', 'model_base.npz'))
_x0, _y0, _x1, _y1 = (int(v_) for v_ in _b44['box'])
_e44 = float(_b44['lohi'][0]) + ((_b44['h'][..., 0].astype(np.int64) << 8) | _b44['h'][..., 1]) / 65535 * float(_b44['lohi'][1] - _b44['lohi'][0])
_n44 = P.heights(D)[0][_y0:_y1, _x0:_x1]
_ov44 = next(r_ for r_ in P.regions() if r_['name'] == 'Oidong Valley')
_p44 = G.poly([tuple(q_) for q_ in _ov44['points']], 1.0, 1.0, E.shape)[_y0:_y1, _x0:_x1] > 0.5
_w44 = _b44['wl'][..., 2] > 127
_m44 = np.abs(_n44 - _e44) > 1
if D.get('edit_552'):                           # edit 52's gorge (its changed cells' box) lies in this window, off the valley
    _c52 = _json.load(open(os.path.join(TOOL, 'edit_552_alph_gorge.report.json'), encoding='utf-8'))['changed_box_px']
    _k52 = np.zeros(E.shape, bool); _k52[_c52[1]:_c52[3] + 1, _c52[0]:_c52[2] + 1] = True
    _m44 &= ~_k52[_y0:_y1, _x0:_x1]
check("5.1e43 edit 44 has run, and the valley's notes say what it did", D.get('edit_544') == '5.1e43' and 'edit 44' in _ov44.get('notes', ''))
check("5.1e43 only land inside the Oidong Valley's polygon moved (%d cells), no water cell" % int(_m44.sum()),
      int(_m44.sum()) > 12000 and not bool((_m44 & ~_p44).any()) and not bool((_m44 & _w44).any()))
check("5.1e43 the lower walls stand higher: a mean %.0f m over the moved cells, none raised over 2,700 m, the polygon's edge within 120 m of the model as it was"
      % float((_n44 - _e44)[_m44].mean()),
      700 < float((_n44 - _e44)[_m44].mean()) < 1100 and float((_n44 - _e44).max()) < 2700
      and float(np.abs(_n44 - _e44)[_p44 & ~np.roll(_p44, 1, 0) | _p44 & ~np.roll(_p44, -1, 0) | _p44 & ~np.roll(_p44, 1, 1) | _p44 & ~np.roll(_p44, -1, 1)].max()) < 120)
check("5.1e43 the Ricochet craters, the High Rift and Strongbow's scarp are as they were",
      all(abs(float(_n44[y_ - _y0, x_ - _x0] - _e44[y_ - _y0, x_ - _x0])) < 1 for x_, y_ in ((1215, 1535), (1205, 1482), (1298, 1518), (1450, 1558), (1431, 1639), (1001, 1596), (1000, 1598))))
_r44 = (P.raster(D, 'p', 'L').astype(float) / 255 * 4000)[_y0:_y1, _x0:_x1]
_r44b = _b44['p'].astype(float) / 255 * 4000
check("5.1e43 a walled valley's rain inside the polygon (median %.0f mm, was %.0f), the model's outside it"
      % (float(np.median(_r44[_p44 & ~_w44])), float(np.median(_r44b[_p44 & ~_w44]))),
      float(np.median(_r44[_p44 & ~_w44])) > 800 and float(np.median(_r44b[_p44 & ~_w44])) < 400
      and float(np.abs(_r44 - _r44b)[~np.asarray(__import__('scipy.ndimage', fromlist=['x']).binary_dilation(_p44, iterations=4))
                                      & ~(__import__('scipy.ndimage', fromlist=['x']).binary_dilation(_k52, iterations=6)[_y0:_y1, _x0:_x1]
                                          if D.get('edit_552') else False)].max()) < 20)   # edit 52's reclimate round its gorge
# ---- 34. 5.1 edit 43: the eastern highlands: Viejo in the cloud forest, its tube, the Guari's towns, the Hill Talei
from matplotlib.path import Path as _Path43
_vj = setts_w0.get('sguariviejo1'); _gu = setts_w0.get('s5p5j083tj')
_vc = codes_test[int(c_grid_full[860, 1093])]
check('5.1e43 Tiguantin Viejo at 1093,860 in the cloud forest (%.0f m, %s, %.0f mm) and Guari named a town'
      % (E[860, 1093], _vc, p_grid[860, 1093]),
      _vj is not None and (_vj['px'], _vj['py']) == (1093, 860) and 2400 <= float(E[860, 1093]) <= 3000 and _vc.startswith('C')
      and p_grid[860, 1093] >= 3000 and _gu is not None and _gu['name'] == 'Guari' and _gu['type'] == 'town')
_tb43 = next(t_ for t_ in D['tubes'] if t_['id'] == 'tube_lesser_06')
_cv43 = next(c_ for c_ in _tb43['caverns'] if c_['id'] == 'cav_monks_archive')
check('5.1e43 tube_lesser_06 runs from the Lesser Throne vent west to Viejo (%d km), its archive vault at Viejo with a skylight'
      % _tb43['km'],
      _tb43['px'][0] == [1130.0, 854.0] and _tb43['px'][-1] == [1093.0, 860.0] and 60 <= _tb43['km'] <= 90
      and _cv43['px'] == [1093.0, 860.0] and _cv43['skylight_m'] > 0
      and (_tb43['width_m'], _tb43['height_m']) == (15.0, 10.0))
_r43 = {r_['id']: r_ for r_ in P.regions()}.get('rhilltalei01')
_hp43 = _Path43(_r43['points']) if _r43 else None
check('5.1e43 the Hill Talei region holds its six places and not Eidolon, Talia, Esper or Guari',
      _hp43 is not None and all(_hp43.contains_point((setts_w0[s_]['px'], setts_w0[s_]['py']))
                                for s_ in ('stalei000001', 'stalei000002', 'stalei000003', 'stalei000004', 'stalei000005', 'stalei000006'))
      and not any(_hp43.contains_point((setts_w0[s_]['px'], setts_w0[s_]['py']))
                  for s_ in ('skz25tuq0w', 'sor1zqih8x', 'sq11desertw7', 's5p5j083tj')))
check('5.1e43 the four Guari towns, the white-clay pits and the high shrine on dry land',
      all(s_ in setts_w0 and not bool(whas[setts_w0[s_]['py'], setts_w0[s_]['px']])
          for s_ in ('sguariqorip1', 'sguariumapa1', 'sguarikallp1', 'sguarichaki1', 'sapukaolin01', 'sapushrine01'))
      and float(E[735, 1119]) > 6000)
# ---- 35. 5.1 edit 45: the Rim Post's volcano restored at 856,1532 (the Beacon's knoll patch), the lake kept
import json   # noqa: E402
_kp = json.load(open(os.path.join(TOOL, '..', '..', 'settlements', 'beacon', 'ground', 'knoll-patch.json'), encoding='utf-8'))['cells']
_hr45 = P.raster(D, 'h').astype(np.int64)
_km45 = sum(int(_hr45[y_, x_, 0] == r_ and _hr45[y_, x_, 1] == g_) for x_, y_, r_, g_ in _kp)
_bx45 = E[1506:1550, 838:870]
_bj45, _bi45 = np.unravel_index(_bx45.argmax(), _bx45.shape)
# (edit 45b: the patch's three summit holes, which d1c7d6682 left alone, back at their 11-16 bytes)
_sm45 = sum(int(_hr45[y_, x_, 0] == r_ and _hr45[y_, x_, 1] == g_) for x_, y_, r_, g_ in
            ((856, 1532, 36, 36), (856, 1531, 36, 10), (855, 1532, 35, 46)))
check('5.1e45/45b the Beacon knoll patch (%d/%d cells) and its three summit cells (%d/3) match the model; the summit, where '
      'the Rim Post stands, is the top of its ground (%.0f m at %d,%d)'
      % (_km45, len(_kp), _sm45, _bx45.max(), 838 + _bi45, 1506 + _bj45),
      _km45 == len(_kp) and _sm45 == 3 and (838 + _bi45, 1506 + _bj45) == (856, 1532) and 1570 <= float(_bx45.max()) <= 1590
      and float(E[1518:1526, 848:862].max()) < 1000 and bool(whas[1508, 852]))
# ---- 36. 5.1 edit 46: Mount Abora, the long isle's island cone, 19 km north of Erehwon (the owner, 2026-12-03, D11a "Do A")
if D.get('edit_546'):
    import math   # noqa: E402
    _ab =next((l_ for l_ in D['landforms']['landforms'] if l_['id'] == 'lf_abora'), None)
    _abd = math.hypot(_ab['px'] - 841.0, _ab['py'] - 1507.9) * 2.0 if _ab else 0.0
    _abx = E[1492:1506, 832:850]
    _abj, _abi = np.unravel_index(_abx.argmax(), _abx.shape)
    check('5.1e46 Mount Abora (lf_abora) %.1f km from Erehwon (15-19.5), its summit %.0f m over the lake at %d,%d (2,900-3,050), dry'
          % (_abd, float(_abx.max()) + 520.0, 832 + _abi, 1492 + _abj),
          _ab is not None and 15.0 <= _abd <= 19.5 and (832 + _abi, 1492 + _abj) == (840, 1498)
          and 2900.0 <= float(_abx.max()) + 520.0 <= 3050.0 and not bool(whas[1498, 840]))
    # Grēt-Āil's seats (settlements/azure-dream targets) outside the cone's foot: each cell as low as the isle was
    _seats46 = {'cove head': (845, 1502), 'summit station': (845, 1500), 'west end': (835, 1498), 'north shore': (851, 1499)}
    check('5.1e46 Grēt-Āil\'s seats keep their ground: %s' % ', '.join('%s %.0f m' % (k_, E[y_, x_]) for k_, (x_, y_) in _seats46.items()),
          all(not bool(whas[y_, x_]) and float(E[y_, x_]) < -150.0 for x_, y_ in _seats46.values()) and bool(whas[1504, 845]))
# ---- 37. 5.1 edit 47 (records): Grēt-Āil's pin at its seat; the west watch fort inside the Sultanate and the lake-shore region
_src47 = open(os.path.join(TOOL, 'model', 'src', '60-settlements.js'), encoding='utf-8').read()
if "'5.1e47':" in _src47:
    import json, math   # noqa: E402
    from matplotlib.path import Path as _Path47   # noqa: E402
    _g47 = next((s_ for s_ in P.settlements() if s_['id'] == 'sgretail0001'), None)
    check('5.1e47 Grēt-Āil pinned at its seat, the cove head 845.075,1502.493, on the isle\'s dry south shore (%.0f m)'
          % E[1502, 845], _g47 is not None and (_g47['px'], _g47['py']) == (845.075, 1502.493) and not bool(whas[1502, 845])
          and "'5.1e47':" in _src47)
    _pg47 = _Path47(next(r_ for r_ in P.regions() if r_['id'] == 'rmufcgvtxatfx')['points'])
    _S47 = json.load(open(os.path.join(TOOL, '..', '..', 'openworld', 'SITES.json'), encoding='utf-8'))
    _ls47 = _S47['regions']['xanadu-lake-shore']
    check('5.1e47 the west watch fort (818,1531) inside the Sultanate, Tuatara (818,1554) outside; the fort in the lake-shore '
          'region with a corridor from Erehwon',
          _pg47.contains_point((818, 1531)) and not _pg47.contains_point((818, 1554)) and 'smarchw0001' in _ls47['sites']
          and any(c_['from'] == 's57bkv9741' and c_['to'] == 'smarchw0001' for c_ in _ls47['corridors']))
# ---- 38. 5.1 edit 48 (records): the south and east march forts with the west one, the Lizardmen's posts on their side
_rs48 = open(os.path.join(TOOL, 'model', 'src', '51-region-store.js'), encoding='utf-8').read()
if "regMerged.5.1e48'" in _rs48:
    from matplotlib.path import Path as _Path48   # noqa: E402
    _R48 = {r_['id']: _Path48(r_['points']) for r_ in P.regions() if r_['id'] in ('rmufcgvtxatfx', 'rmufwmqdl9qjf')}
    _x48, _l48 = _R48['rmufcgvtxatfx'], _R48['rmufwmqdl9qjf']
    _S48 = json.load(open(os.path.join(TOOL, '..', '..', 'openworld', 'SITES.json'), encoding='utf-8'))['regions']['xanadu-lake-shore']
    check('5.1e48 the three march forts (818,1531 / 843,1546 / 853,1540) the Sultanate\'s and in the lake-shore region with '
          'roads from Erehwon; South-Rim Muster, Gold-Lode Watch and Tuatara the Lizardmen\'s',
          all(_x48.contains_point(p_) and not _l48.contains_point(p_) for p_ in ((818, 1531), (843, 1546), (853, 1540)))
          and all(_l48.contains_point(p_) and not _x48.contains_point(p_) for p_ in ((820, 1546), (856, 1624), (818, 1554)))
          and all(s_ in _S48['sites'] and any(c_['from'] == 's57bkv9741' and c_['to'] == s_ for c_ in _S48['corridors'])
                  for s_ in ('smarchw0001', 'smarchs0001', 'sbeacon00001')))
# ---- 39. the South Rim and East-Wildcat warm benches, Kraghoul and the Warden Tribe (godot-unity's edit 45, key 5.1e45,
#          model key edit_545_benches; put back by 3adc14964, agreeing with 9b41675ba's re-run)
_p45b = ('skraghoul001', 'ssunstep0001', 'swardcleft01', 'swardheave01', 'swardvent001', 'swardsunsh01', 'swardspire01')
check('5.1e45 the benches edit has run; Kraghoul, Sunstep Bench and the five Warden Tribe towns are pinned, on dry land',
      D.get('edit_545_benches') == '5.1e45' and all(s_ in setts_w0 and not bool(whas[setts_w0[s_]['py'], setts_w0[s_]['px']]) for s_ in _p45b))
_b45b = ((482, 1474, 960), (568, 1564, 950), (672, 1592, 920), (568, 1572, 1460), (674, 1602, 1440))
check('5.1e45 the three benches and two wall ledges stand near their heights (%s m)' % ', '.join('%.0f' % float(E[y_, x_]) for x_, y_, _ in _b45b),
      all(abs(float(E[y_, x_]) - h_) < 150 for x_, y_, h_ in _b45b))
# ---- 40. 5.1 edit 49: Mount Abora's island made hilly: spurs and gullies, the east cone, the east ridge (the owner, 2026-12-04)
#          Each check is a function of the ground, run on the model (it must pass) and on a copy with a fault (it must fail).
if D.get('edit_549'):
    import hashlib, math   # noqa: E402
    _B49 = (826, 866, 1486, 1512)
    _ab49 = next((l_ for l_ in D['landforms']['landforms'] if l_['id'] == 'lf_abora'), {})
    _SEATS49 = {  # the 2 x 2 cells under each seat, as they stood before the edit (edit_549_abora_ridges.report.json "seats")
        'Grēt-Āil (its pin)': (845.075, 1502.493, (-318, -277, -626, -466)),
        'the summit station': (844.545, 1499.98, (-231, -235, -225, -222)),
        'the west-end village': (834.72, 1498.14, (-559, -422, -642, -604)),
        'the north-shore village': (851.48, 1499.2, (-473, -602, -296, -320)),
        'the east-end village': (856.16, 1501.75, (-582, -624, -411, -563)),
        'Phēr': (843.0, 1489.0 if D.get('edit_550') else 1491.0, (-447, -260, -495, -495)),   # edit 50 moved it whole
        'Erehwon': (841.0, 1507.9, (-586, -684, -485, -569)),
        'Ōld-Thalaba': (860.0, 1496.0, (-495, -495, -605, -584))}

    def _cells49(x_, y_):
        return [(int(math.floor(y_)) + a_, int(math.floor(x_)) + b_) for a_ in (0, 1) for b_ in (0, 1)]

    def _summit49(E_, W_, S_):
        bx_ = E_[1488:1508, 826:866]
        j_, i_ = np.unravel_index(bx_.argmax(), bx_.shape)
        return (826 + i_, 1488 + j_) == (840, 1498) and 2470.0 <= float(E_[1498, 840]) <= 2490.0

    def _pin49(E_, W_, S_):
        g_ = S_.get('sgretail0001')
        return (g_ is not None and (g_['px'], g_['py']) == (845.075, 1502.493) and not bool(W_[1502, 845])
                and all(abs(float(E_[c_]) - h_) <= 1.0 for c_, h_ in zip(_cells49(845.075, 1502.493), _SEATS49['Grēt-Āil (its pin)'][2])))

    def _shore49(E_, W_, S_):
        w_ = np.ascontiguousarray(W_[_B49[2]:_B49[3], _B49[0]:_B49[1]])
        if not D.get('edit_550'):
            return hashlib.sha1(w_.tobytes()).hexdigest() == '0fc4a97db6f7847617bf8524ba7eff008091abc3' and int(w_.sum()) == 508
        w_ = w_.copy()
        w_[0:1495 - 1486, 837 - 826:848 - 826] = False   # edit 50's window (Phēr's shore, x 837-847, rows to 1494) left out
        return hashlib.sha1(np.ascontiguousarray(w_).tobytes()).hexdigest() == '8339613ea1ca1e8d76c71021b821a9acdcd8778f'

    def _relief49(E_, W_, S_):
        # the spurs and gullies: the east spur's cell over the gullies beside it; the east cone over its saddle; the isle's
        # ground outside the cone's core (over 5 km from its centre) spanning 700 m or more
        from scipy import ndimage as _nd49
        lab_, _ = _nd49.label(~W_[1490:1508, 830:862])
        isle_ = lab_ == lab_[1499 - 1490, 845 - 830]
        yy_, xx_ = np.mgrid[1490:1508, 830:862]
        out_ = isle_ & (np.hypot(xx_ - 840.25, yy_ - 1498.4) * 2.0 > 5.0)
        v_ = E_[1490:1508, 830:862][out_]
        return (float(E_[1499, 842]) - max(float(E_[1500, 842]), float(E_[1497, 842])) >= 400.0
                and float(E_[1501, 848]) - float(E_[1500, 845]) >= 500.0 and 300.0 <= float(E_[1501, 848]) <= 450.0
                and float(v_.max() - v_.min()) >= 700.0)

    def _seats49(E_, W_, S_):
        return all(abs(float(E_[c_]) - h_) <= 1.0 for x_, y_, hs_ in _SEATS49.values() for c_, h_ in zip(_cells49(x_, y_), hs_))

    _S49 = {s_['id']: s_ for s_ in P.settlements()}
    _faults49 = {
        'summit': lambda E_, W_, S_: (E_.__setitem__((1498, 840), E_[1498, 840] - 300.0), (E_, W_, S_))[1],
        'pin': lambda E_, W_, S_: (S_.__setitem__('sgretail0001', dict(S_['sgretail0001'], px=845.5)), (E_, W_, S_))[1],
        'shore': lambda E_, W_, S_: (W_.__setitem__((1499, 848), True), (E_, W_, S_))[1],
        'relief': lambda E_, W_, S_: (E_.__setitem__((slice(1494, 1505), slice(843, 858)), -250.0), (E_, W_, S_))[1],
        'seats': lambda E_, W_, S_: (E_.__setitem__((1499, 851), E_[1499, 851] + 30.0), (E_, W_, S_))[1]}
    for _n49, _f49, _say49 in (
            ('summit', _summit49, 'the summit unchanged: 840,1498 at %.0f m, the top of its ground' % float(E[1498, 840])),
            ('pin', _pin49, 'Grēt-Āil\'s pin at 845.075,1502.493 and the four cells under it unchanged'),
            ('shore', _shore49, 'the shoreline unchanged cell for cell over 826-866 x 1486-1512 (508 water cells)'),
            ('relief', _relief49, 'the ridge relief: the east spur %.0f m over its gullies (%.0f, %.0f), the east cone %.0f m over the '
                                  'saddle (%.0f)' % (float(E[1499, 842]), float(E[1500, 842]), float(E[1497, 842]),
                                                     float(E[1501, 848]), float(E[1500, 845]))),
            ('seats', _seats49, 'every seat\'s 2 x 2 cells within 1 m of their ground before the edit (%s)' % ', '.join(_SEATS49))):
        check('5.1e49 ' + _say49, _f49(E, whas, _S49) and _ab49.get('flank_cones') and len(_ab49.get('spurs', [])) == 5)
        _Ef, _Wf, _Sf = _faults49[_n49](E.copy(), whas.copy(), dict(_S49))
        check('5.1e49 negative: the %s check fails on a faulted copy' % _n49, not _f49(_Ef, _Wf, _Sf))
# ---- 41. 5.1 edit 50: the strait between Mount Abora and Phēr widened, Phēr's shore (pin, ground, headland, cove, stream)
#          moved whole 2 cells north (the owner, 2026-12-04, "Widen the north strait"). Each check also runs on a faulted copy.
if D.get('edit_550'):
    _lf50 = {l_['id']: l_ for l_ in D['landforms']['landforms'] if l_['id'].startswith('lf_pher_')}
    _sw50 = next(r_ for r_ in D['rivers'] if r_['id'] == 'r_pher_swit')

    def _strait50(E_, W_, R_):
        ws_ = []
        for x_ in range(836, 849):
            a_ = b_ = 1494
            while W_[a_ - 1, x_] and a_ > 1484:
                a_ -= 1
            while W_[b_ + 1, x_] and b_ < 1500:
                b_ += 1
            ws_.append((b_ - a_ + 1) * 2 if W_[1494, x_] else 0)
        return min(ws_) >= 10

    def _pher50(E_, W_, R_):
        p_ = R_['pin']
        return ((p_['px'], p_['py']) == (843, 1489) and not bool(W_[1489, 843]) and bool(W_[1491, 843])
                and [round(float(E_[y_, x_])) for y_, x_ in ((1489, 843), (1489, 844), (1490, 843), (1490, 844))] == [-447, -260, -495, -495])

    def _ensemble50(E_, W_, R_):
        lf_, sw_ = R_['lf'], R_['sw']
        return (abs(lf_['lf_pher_headland']['py'] - 1489.2) < 0.01 and abs(lf_['lf_pher_headland_tip']['py'] - 1489.65) < 0.01
                and abs(lf_['lf_pher_east_point']['py'] - 1490.15) < 0.01 and bool(W_[1490, 842])
                and sw_['px'][-1] == [842.25, 1489.55] and sw_['to']['at_px'] == [842.25, 1489.55]
                and all(sw_['bed_m'][i_ + 1] < sw_['bed_m'][i_] for i_ in range(len(sw_['bed_m']) - 1))
                and all(float(E_[int(round(y_)), int(round(x_))]) >= b_ - 1 for (x_, y_), b_ in zip(sw_['px'], sw_['bed_m'])
                        if not W_[int(round(y_)), int(round(x_))]))

    def _isle50(E_, W_, R_):
        return hashlib.sha1(np.ascontiguousarray(np.round(E_[1495:1512, 826:866])).tobytes()).hexdigest() == (
            '720e9ceb2c3c22f9c0bcedcfa080dae8eb6ac013' if D.get('edit_551') else 'c09a10ac9f55df2b9c7cb36261407f2c310b3986')   # edit 51: Erehwon's stream

    def _moved_point50(E_, W_, R_):
        lf_ = dict(R_['lf'], lf_pher_east_point=dict(R_['lf']['lf_pher_east_point'], py=1492.15))
        return E_, W_, dict(R_, lf=lf_)

    _R50 = {'pin': setts_p['spher0north1'], 'lf': _lf50, 'sw': _sw50}
    _faults50 = {
        'strait': lambda E_, W_, R_: (W_.__setitem__((1492, 842), False), (E_, W_, R_))[1],
        'pin': lambda E_, W_, R_: (E_.__setitem__((1489, 843), E_[1489, 843] + 40.0), (E_, W_, R_))[1],
        'ensemble': _moved_point50,
        'isle': lambda E_, W_, R_: (E_.__setitem__((1499, 842), E_[1499, 842] - 50.0), (E_, W_, R_))[1]}
    for _n50, _f50, _say50 in (
            ('strait', _strait50, 'the strait between Phēr\'s shore and Abora\'s isle 10 km or wider in every column 836-848 (was 6 km at the pinch)'),
            ('pin', _pher50, 'Phēr at 843,1489, dry, the lake two cells south, its four cells the ground it stood on at 843,1491'),
            ('ensemble', _ensemble50, 'Phēr\'s headland, tip and east point 2 cells north, the Swīt Sitrīm\'s mouth at 842.25,1489.55, its bed downhill and under the ground'),
            ('isle', _isle50, 'Abora\'s isle and the lake south of row 1494 unchanged (edit 49\'s ground)')):
        check('5.1e50 ' + _say50, _f50(E, whas, _R50))
        _Ef, _Wf, _Rf = _faults50[_n50](E.copy(), whas.copy(), dict(_R50))
        check('5.1e50 negative: the %s check fails on a faulted copy' % _n50, not _f50(_Ef, _Wf, _Rf))
# ---- 42. 5.1 edit 51: Lake Erehwon's rivers and inland villages; Thalaba's river joined (the owner, 2026-12-07). Solṭ Siṭrīm
#          turned south into Swīṭ Siṭrīm's ravine; Phish-Mārkit's river (its hollows breached into small lakes), Qorī's
#          river to its natural mouth, Erehwon's stream from the rim; three villages with two hamlets each. Each check also
#          runs on a faulted copy.
if D.get('edit_551'):
    import edit_551_erehwon_rivers as E551   # noqa: E402
    _rv51 = {r_['id']: r_ for r_ in D['rivers']}
    _rp51 = _json.load(open(os.path.join(TOOL, 'edit_551_erehwon_rivers.report.json'), encoding='utf-8'))
    _lk51 = np.zeros(E.shape, bool)               # the breached hollows' lakes: water the edit made
    for _h51 in _rp51['phish']['hollows']:
        _x51, _y51 = _h51['at']
        _lk51[_y51 - 10:_y51 + 11, _x51 - 10:_x51 + 11] |= (whas[_y51 - 10:_y51 + 11, _x51 - 10:_x51 + 11]   # one hollow's lake may lie in pieces
                                                    & (np.abs(wlev[_y51 - 10:_y51 + 11, _x51 - 10:_x51 + 11] - _h51['lake_m']) < 1.0))
    # (source, mouth, tolerance, box) of each course the water must follow without a hollow on the way
    _runs51 = {'Thalaba': (E551.CONFLUENCE, E551.SWIT_MOUTH, 2.5, (815, 1440, 870, 1500)),
               'Phish': (E551.PM_SOURCE, E551.PM_MOUTH, 2.5, (730, 1460, 860, 1540)),
               'Qori': (tuple(_rv51['r_e51_qori']['px'][0]), E551.QORI_MOUTH, 2.5, (760, 1460, 880, 1560)),
               'Erehwon': (E551.EREHWON_SOURCE, E551.EREHWON_TOWN, 2.0, (800, 1480, 900, 1560))}

    def _run51(E_, W_, R_):
        for nm_, (a_, b_, tol_, box_) in _runs51.items():
            tr_ = E551.drainage(E_, W_ & ~R_['lakes'], box_)
            path_, wet_ = tr_(*a_)
            if not wet_ or np.hypot(path_[-1][0] - b_[0], path_[-1][1] - b_[1]) >= tol_:
                return False
            x0_, y0_ = box_[:2]
            if any(tr_.F[y_ - y0_, x_ - x0_] - tr_.H[y_ - y0_, x_ - x0_] > 0.5 for x_, y_ in path_ if not R_['lakes'][y_, x_]):
                return False                       # a hollow on the way the water would have to fill
        return True

    def _records51(E_, W_, R_):
        so_, sw_ = R_['rv']['r442'], R_['rv']['r_pher_swit']
        return (so_['to'].get('river') == 'r_pher_swit' and so_['px'][-1] == [842.0, 1477.0]
                and sw_['q_mouth_m3s'] >= 140 and all(R_['rv'][k_]['to'].get('lake_m') == -520.0
                                                      for k_ in ('r_e51_phish', 'r_e51_qori', 'r_e51_erehwon'))
                and all(r_['to'].get('river') != 'r442' or r_['id'] == 'r442' or
                        min(np.hypot(r_['to']['at_px'][0] - p_[0], r_['to']['at_px'][1] - p_[1]) for p_ in so_['px']) < 1.6
                        for r_ in R_['rv'].values() if r_.get('to')))

    def _lakes51(E_, W_, R_):
        lk_ = R_['lakes']
        return (int(lk_.sum()) == sum(h_['lake_cells'] for h_ in _rp51['phish']['hollows']) and bool(W_[lk_].all())
                and lk_[1499:1504, 793:801].sum() >= 17 and bool((E_[lk_] < wlev[lk_] - 5).all()))

    _new51 = [s_ for s_ in P.settlements() if s_['id'].startswith('se51')]

    def _pins51(E_, W_, R_):
        if len(_new51) != 9 or any(W_[int(s_['py']), int(s_['px'])] for s_ in _new51):
            return False
        others_ = [(s_['px'], s_['py']) for s_ in P.settlements() if s_['px'] is not None]
        for s_ in _new51:
            if sum(1 for o_ in others_ if np.hypot(o_[0] - s_['px'], o_[1] - s_['py']) < 3.0) > 1:
                return False                       # itself only, nothing within 6 km
            if 'h0' in s_['id'] and E551.slope(E_, int(s_['px']), int(s_['py'])) > E551.HAMLET_SLOPE:
                return False
        return True

    _held51 = {(840, 1463): 1507.9, (840, 1464): 1503.8, (841, 1463): 1533.2, (841, 1464): 1523.7, (841, 1507): -586.5,
               (841, 1508): -484.8, (842, 1507): -684.5, (842, 1508): -568.9, (843, 1489): -446.9, (843, 1490): -494.8,
               (844, 1489): -259.9, (844, 1490): -494.8, (845, 1502): -318.2, (845, 1503): -625.8, (846, 1502): -276.6,
               (846, 1503): -465.9, (860, 1496): -494.8, (860, 1497): -604.5, (861, 1496): -494.8, (861, 1497): -583.8}

    def _held51f(E_, W_, R_):
        return all(abs(float(E_[y_, x_]) - h_) < 0.6 for (x_, y_), h_ in _held51.items())

    def _dam51(E_, W_, R_):
        E_[1462, 836:841] += 400.0                  # a dam across Solṭ's new valley: the water goes west again
        return E_, W_, R_

    def _dry_rv51(E_, W_, R_):
        rv_ = dict(R_['rv']); rv_['r442'] = dict(rv_['r442'], to={'lake_m': -520.0})
        return E_, W_, dict(R_, rv=rv_)

    def _drain51(E_, W_, R_):
        lk_ = R_['lakes'].copy(); y_, x_ = np.argwhere(lk_)[0]; W_[y_, x_] = False
        return E_, W_, R_

    def _wet_pin51(E_, W_, R_):
        s_ = _new51[1]; W_[int(s_['py']), int(s_['px'])] = True
        return E_, W_, R_

    _R51 = {'rv': _rv51, 'lakes': _lk51}
    _faults51 = {'run': _dam51, 'records': _dry_rv51, 'lakes': _drain51, 'pins': _wet_pin51,
                 'held': lambda E_, W_, R_: (E_.__setitem__((1507, 841), E_[1507, 841] - 30.0), (E_, W_, R_))[1]}
    for _n51, _f51, _say51 in (
            ('run', _run51, 'the water runs from Solṭ\'s confluence to Phēr\'s cove, and down Phish-Mārkit\'s, Qorī\'s and Erehwon\'s courses to the lake, with no hollow on the way'),
            ('records', _records51, 'Solṭ Siṭrīm ends at Swīṭ Siṭrīm\'s head, Swīṭ carries its whole flow, the new rivers reach the lake, nothing joins the dry reach'),
            ('lakes', _lakes51, 'the hollows Phish-Mārkit\'s river breached hold their lakes (the pit by the first village 17 cells or more), floors under the water'),
            ('pins', _pins51, 'three villages and six hamlets, every pin dry and 6 km from any other, the hamlets on ground of 8 % or less'),
            ('held', _held51f, 'Thalaba\'s, Phēr\'s, Erehwon\'s, Grēt-Āil\'s and Ōld-Thalaba\'s cells unchanged')):
        check('5.1e51 ' + _say51, _f51(E, whas, _R51))
        _Ef, _Wf, _Rf = _faults51[_n51](E.copy(), whas.copy(), dict(_R51))
        check('5.1e51 negative: the %s check fails on a faulted copy' % _n51, not _f51(_Ef, _Wf, _Rf))
# ---- 43. 5.1 edit 52: the Ālph's gorge below Theodiga's broken dam, seen from Qiblai (the owner, 2026-12-08). The dam's reach
#          at drawn -657 for 700 m drawn, a straight gorge onto the line from Qiblai's lookout to the dam, the notch through
#          the ridge with the falls (drawn -670 to -712), the Ālph into Lake Qiblai's west end. Heights in xs01's drawn frame
#          are version c (E52.drawn/real). Each check also runs on a faulted copy.
if D.get('edit_552'):
    import edit_552_alph_gorge as E552   # noqa: E402
    _A52 = np.array(E551.drawn_to_px(*E552.DAM_AXIS)); _O52 = np.array(E551.drawn_to_px(*E552.LAKESIDE))
    _dir52 = (_O52 - _A52) / np.hypot(*(_O52 - _A52))
    _N52 = _A52 + _dir52 * float((np.array(E551.drawn_to_px(*E552.RIDGE)) - _A52) @ _dir52)     # the notch on the line
    _MOUTH52 = [936.0, 1596.0]

    def _run52(E_, W_, R_):
        tr_ = E551.drainage(E_, W_, E552.BOX)
        path_, wet_ = tr_(907.2, 1535.5)                      # from Theodiga's arm
        x0_, y0_ = E552.BOX[:2]
        return (wet_ and np.hypot(path_[-1][0] - _MOUTH52[0], path_[-1][1] - _MOUTH52[1]) < 3.0
                and min(np.hypot(x_ - _N52[0], y_ - _N52[1]) for x_, y_ in path_) < 1.6
                and not any(tr_.F[y_ - y0_, x_ - x0_] - tr_.H[y_ - y0_, x_ - x0_] > 0.5 for x_, y_ in path_))

    def _reach52(E_, W_, R_):
        fl_ = [E552.drawn(float(E_[int(round(_A52[1] + _dir52[1] * s_)), int(round(_A52[0] + _dir52[0] * s_))]))
               for s_ in np.arange(0.5, E552.REACH_PX + 0.01, 0.5)]
        return all(abs(f_ - E552.DAM_FOOT_D) <= 5.0 for f_ in fl_)

    def _sight52(E_, W_, R_):
        return E552.clear_min(E_, _O52, _A52, E552.SIGHT_EYE_D, E552.SIGHT_TARGET_D)[0] >= E552.CLEAR_MIN_D

    def _records52(E_, W_, R_):
        a_ = R_['alph']
        b_ = np.array(a_['bed_m'], float)
        return (a_['px'][-1] == _MOUTH52 and a_['bed_m'][-1] == -1685.0 and a_['to'].get('lake_m') == -1685
                and bool((np.diff(b_) < 0).all()) and [903.5, 1529.5] in a_['px']
                and min(np.hypot(p_[0] - _N52[0], p_[1] - _N52[1]) for p_ in a_['px']) < 1.0)

    _held52 = {(908, 1535): -494.8, (908, 1536): -558.5, (909, 1535): -305.1, (909, 1536): -388.6, (922, 1595): -1860.2,
               (922, 1596): -1836.2, (923, 1595): -1833.5, (923, 1596): -1816.4, (932, 1600): -1662.8, (932, 1601): -1662.8,
               (933, 1600): -1665.0, (933, 1601): -1664.6}

    def _held52f(E_, W_, R_):
        return all(abs(float(E_[y_, x_]) - h_) < 0.6 for (x_, y_), h_ in _held52.items())

    def _lakes52(E_, W_, R_):
        ere_ = int((W_[1440:1560, 780:900] & (np.abs(np.nan_to_num(wlev[1440:1560, 780:900]) + 520.0) < 1.0)).sum())
        qib_ = int((W_[1580:1640, 925:1000] & (np.abs(np.nan_to_num(wlev[1580:1640, 925:1000]) + 1685.0) < 1.0)).sum())
        return ere_ == R_['ere'] and qib_ == R_['qib']

    def _dam52(E_, W_, R_):
        E_[int(_N52[1]) - 1:int(_N52[1]) + 2, int(_N52[0]) - 4:int(_N52[0]) + 5] += 1500.0   # the notch filled again
        return E_, W_, R_

    def _floor52(E_, W_, R_):
        for s_ in np.arange(0.5, E552.REACH_PX + 0.01, 0.5):
            E_[int(round(_A52[1] + _dir52[1] * s_)), int(round(_A52[0] + _dir52[0] * s_))] += 60.0   # 11 m drawn
        return E_, W_, R_

    def _old_mouth52(E_, W_, R_):
        a_ = dict(R_['alph']); a_['px'] = a_['px'][:-1] + [[941.3, 1591.8]]
        return E_, W_, dict(R_, alph=a_)

    def _dry_cell52(E_, W_, R_):
        y_, x_ = np.argwhere(W_[1580:1640, 925:1000] & (np.abs(np.nan_to_num(wlev[1580:1640, 925:1000]) + 1685.0) < 1.0))[0]
        W_[y_ + 1580, x_ + 925] = False
        return E_, W_, R_

    _R52 = {'alph': next(r_ for r_ in D['rivers'] if r_['id'] == 'r070')}
    _R52['qib'] = int((whas[1580:1640, 925:1000] & (np.abs(np.nan_to_num(wlev[1580:1640, 925:1000]) + 1685.0) < 1.0)).sum())
    _R52['ere'] = int((whas[1440:1560, 780:900] & (np.abs(np.nan_to_num(wlev[1440:1560, 780:900]) + 520.0) < 1.0)).sum())
    _faults52 = {'run': _dam52, 'reach': _floor52, 'sight': _dam52, 'records': _old_mouth52, 'lakes': _dry_cell52,
                 'held': lambda E_, W_, R_: (E_.__setitem__((1535, 908), E_[1535, 908] - 30.0), (E_, W_, R_))[1]}
    for _n52, _f52, _say52 in (
            ('run', _run52, 'the water runs from Theodiga\'s arm through the notch to Lake Qiblai\'s west end, with no hollow on the way'),
            ('reach', _reach52, 'the dam\'s reach floor lies within 5 m (drawn) of -657 for 700 m drawn below the axis'),
            ('sight', _sight52, 'the line from Qiblai\'s lookout to the dam\'s mid-height clears the ground by 30 m drawn or more'),
            ('records', _records52, 'the Ālph\'s record passes the notch and ends at the lake\'s west end at -1,685 m, its bed falling all the way'),
            ('lakes', _lakes52, 'Lake Erehwon (-520) and Lake Qiblai (-1,685) keep every wet cell (%d and %d)' % (_R52['ere'], _R52['qib'])),
            ('held', _held52f, 'Theodiga\'s, Qiblai\'s and the Landing\'s cells unchanged')):
        check('5.1e52 ' + _say52, _f52(E, whas, _R52))
        _Ef, _Wf, _Rf = _faults52[_n52](E.copy(), whas.copy(), dict(_R52))
        check('5.1e52 negative: the %s check fails on a faulted copy' % _n52, not _f52(_Ef, _Wf, _Rf))
# ---- 44. 5.1 edit 53 (records): Theodiga's pin re-seated on the east bench above its dam (the owner's site A+, 2026-12-08), where
#          the Theodiga port session laid the modern town. The target is in xs01's drawn metres; the pin is model px. Each check
#          also runs on a faulted copy (the old pin, or a table row left behind).
_src53 = open(os.path.join(TOOL, 'model', 'src', '60-settlements.js'), encoding='utf-8').read()
if "'5.1e53':" in _src53:
    import json   # noqa: E402
    import edit_553_theodiga_pin as E553   # noqa: E402
    from matplotlib.path import Path as _Path53   # noqa: E402
    _PIN53 = (927.046, 1538.812)
    _sult53 = _Path53(next(r_ for r_ in P.regions() if r_['id'] == 'rmufcgvtxatfx')['points'])
    _T53 = json.load(open(os.path.join(TOOL, '..', '..', 'godot', 'data', 'xanadu-sphere', 'towns.json'), encoding='utf-8'))

    def _pin53(s_, txt_):
        p_ = (s_['px'], s_['py'])
        return (p_ == _PIN53 and not bool(whas[int(round(p_[1])), int(round(p_[0]))]) and _sult53.contains_point(p_)
                and '"px": 908, "py": 1535' not in txt_[txt_.index('"id": "s4zvgepuru"') - 2:][:120])

    def _drawn53(s_):
        d_ = E553.forward(s_['px'], s_['py'])
        return np.hypot(d_[0] - E553.TARGET[0], d_[1] - E553.TARGET[1]) <= E553.TOL_M

    def _table53(t_):
        r_ = next(r_ for r_ in t_['towns'] if r_['id'] == 's4zvgepuru')
        return (r_['pin_px'] == list(_PIN53) and abs(r_['x'] - (_PIN53[0] - 960) * 2000) < 0.2
                and abs(r_['z'] - (_PIN53[1] - 1540) * 2000) < 0.2 and r_['seat_m'] > 1000 and t_['scale_model'] == '5.1e53')

    _th53 = next(s_ for s_ in P.settlements() if s_['id'] == 's4zvgepuru')
    _old53 = dict(_th53, px=908, py=1535)
    _neg53 = json.loads(json.dumps(_T53))
    next(r_ for r_ in _neg53['towns'] if r_['id'] == 's4zvgepuru').update(pin_px=[908.0, 1535.0], x=-104000.0, z=-10000.0)
    check('5.1e53 Theodiga pinned at %g,%g on the east bench (%.0f m), dry, in the Sultanate; the old pin gone from the source'
          % (_PIN53 + (E[1539, 927],)), _pin53(_th53, _src53))
    check('5.1e53 negative: the pin check fails on the old pin', not _pin53(_old53, _src53))
    check('5.1e53 the pin draws within %g m of the laid town\'s centre (%d,%d drawn)' % ((E553.TOL_M,) + E553.TARGET), _drawn53(_th53))
    check('5.1e53 negative: the old pin draws away from it', not _drawn53(_old53))
    check('5.1e53 the town table (towns.json) carries the new pin, its frame and a real seat, on 5.1e53', _table53(_T53))
    check('5.1e53 negative: a table left on the old pin fails', not _table53(_neg53))
# ---- 45. 5.1 edit 55 (records): the scoped and built bandit camps pinned (the owner, 2026-12-23). Each is an outpost on dry ground at
#          the height its record says, 6 km or more from any other pin, on its plan's side of the border. The negatives run the same
#          guard on a camp moved into a lake, onto a town, off its height and inside the Sultanate.
if "'5.1e55':" in s_src:
    import edit_555_bandit_camps as E555   # noqa: E402
    _pr55 = E555.probe.Probe(D)
    _by55 = {s_['id']: s_ for s_ in P.settlements()}
    _i55 = s_src.index("'5.1e55':") + len("'5.1e55':")
    _add55 = _json.JSONDecoder().raw_decode(s_src, _i55)[0]
    check('5.1e55 the %d bandit camps are pinned as outposts, the same record in defSetts and SETT_ADDED' % len(E555.CAMPS),
          _add55 == [E555.record(c_) for c_ in E555.CAMPS] and all(_by55.get(r_['id']) == r_ and r_['type'] == 'outpost' for r_ in _add55))
    check('5.1e55 every camp is dry, at its recorded height, 6 km clear of other pins and on its side of the border',
          not any(E555.faults(c_, _pr55) for c_ in E555.CAMPS))

    def _moved55(i_, px_, py_):
        c_ = list(next(c_ for c_ in E555.CAMPS if c_[0] == i_))
        c_[3], c_[4] = px_, py_
        c_[5] = _pr55.at(px_, py_)['ground_m']
        return E555.faults(tuple(c_), _pr55)

    _wet55 = _pr55.wet[len(_pr55.wet) // 2]
    check('5.1e55 negative: a camp in a lake fails', 'in the water' in _moved55('sbf12summer1', int(_wet55[1]), int(_wet55[0])))
    check('5.1e55 negative: a camp on a town fails (the Salt-Thirsters on Mantis, the scope\'s old px)',
          any('Mantis' in f_ for f_ in _moved55('sbf05culv001', 1113, 1164)))
    check('5.1e55 negative: the Black Ninth inside the Sultanate fails', 'inside Xanadu Sultanate' in _moved55('sbf11ninth01', 942, 1630))
    _low55 = list(E555.CAMPS[0])
    _low55[5] -= 500
    check('5.1e55 negative: a camp 500 m off its recorded height fails', bool(E555.faults(tuple(_low55), _pr55)))
# ---- 46. 5.1 edit 56 (terrain): the straight wall in the far west taken out (the owner, 2026-12-23). Row 1210, px 0 to 60, was the top
#          edge of the Firebliss work box. The seam and every row near it must step like natural ground, and nothing outside the window
#          may differ from the recorded repair. The negatives put the wall back, and move it.
if D.get('edit_556'):
    import edit_556_west_barrier as E556   # noqa: E402
    _r56 = json.load(open(os.path.join(TOOL, 'edit_556_west_barrier.report.json'), encoding='utf-8'))
    _E56 = np.asarray(E, float)

    def _wall56(E_):
        return E556.seam(E_)[0] < 150 and E556.seam(E_)[1] < 400 and E556.straightest(E_)[0] < 300

    def _put56(row_):
        E_ = _E56.copy()
        E_[row_:row_ + 40, :61] += 1900.0
        return E_

    check('5.1e56 no straight wall in the far west: the old line steps %.0f m (it was %d), the straightest row %.0f m'
          % (E556.seam(_E56)[0], _r56['seam_m']['before'][0], E556.straightest(_E56)[0]), _wall56(_E56))
    check('5.1e56 negative: the wall put back on its line fails', not _wall56(_put56(1210)))
    check('5.1e56 negative: a wall moved 30 rows south fails', not _wall56(_put56(1240)))
    _b56 = _r56['changed_box_px']
    check('5.1e56 the repair kept to its window, lowered ground only, and moved no pin\'s ground',
          _b56[1] >= E556.ROW and _b56[2] < E556.X1 and _b56[3] < E556.Y1 and _r56['raised_max_m'] <= 0 and not _r56['pins_on_changed_ground'])
# ---- 47. 5.1 edit 57 (records): the last three built bandit camps pinned at the spots the owner agreed (2026-12-23), by edit 55's guards.
#          The negatives put each camp back on the spot its plan or the scope recorded.
if "'5.1e57':" in s_src:
    import edit_557_three_camps as E557   # noqa: E402
    _pr57 = E557.E55.probe.Probe(D)
    _by57 = {s_['id']: s_ for s_ in P.settlements()}
    _add57 = _json.JSONDecoder().raw_decode(s_src, s_src.index("'5.1e57':") + len("'5.1e57':"))[0]
    check('5.1e57 the three camps are pinned as outposts, the same record in defSetts and SETT_ADDED',
          _add57 == [E557.record(c_) for c_ in E557.CAMPS] and all(_by57.get(r_['id']) == r_ and r_['type'] == 'outpost' for r_ in _add57))
    check('5.1e57 every camp is dry, at its recorded height, 6 km clear of other pins and in its region',
          not any(E557.E55.faults(c_, _pr57) for c_ in E557.CAMPS))
    for _c57, _old57 in zip(E557.CAMPS, ((1385, 1110), (1106, 1442), (1290, 898))):
        check('5.1e57 negative: %s on its old spot %d,%d fails' % ((_c57[1],) + _old57),
              bool(E557.E55.faults(_c57[:3] + _old57 + _c57[5:], _pr57)))
# ---- 48. 5.1 edit 58 (records): Solta's pin moved to the lake's north side, where the game stands the town (the owner, 2026-12-24).
#          The negatives put it back on the old pin, on the lake, and leave one copy of the record behind.
if "'5.1e58':" in s_src:
    import edit_558_solta_pin as E558   # noqa: E402
    _pr58 = E558.E55.probe.Probe(D)

    def _copies58(src_):
        out_, j_ = [], 0
        while '"id": "%s"' % E558.ID in src_[j_:]:
            a_ = src_.rindex('{', 0, src_.index('"id": "%s"' % E558.ID, j_))
            r_, j_ = _json.JSONDecoder().raw_decode(src_, a_)
            out_.append(r_)
        return out_

    def _same58(src_):
        c_ = _copies58(src_)
        return len(c_) == 3 and all(r_ == c_[0] and (r_['px'], r_['py']) == E558.NEW and r_['notes'] == E558.NOTES for r_ in c_)

    _mv58 = _json.JSONDecoder().raw_decode(s_src, s_src.index("'5.1e58':") + len("'5.1e58':"))[0]
    check('5.1e58 Solta stands at %d,%d, the same record in defSetts, SETT_ADDED and SETT_MOVED' % E558.NEW,
          _same58(s_src) and [r_['id'] for r_ in _mv58] == [E558.ID] and s_src.index('const SETT_MOVED=') < s_src.index("'5.1e58':"))
    check('5.1e58 negative: a copy left on the old pin fails', not _same58(s_src.replace('"px": 1168, "py": 1124', '"px": 1169, "py": 1150', 1)))
    check('5.1e58 the pin is dry, at its recorded height, clear of other pins, in Jabal Shiekdom and north of the lake',
          not E558.faults(E558.NEW, _pr58))
    check('5.1e58 negative: the old pin, south of the lake, fails', 'not north of the lake' in E558.faults(E558.OLD, _pr58))
    check('5.1e58 negative: a pin in the lake fails', 'in the water' in E558.faults((1168, 1142), _pr58))
print('%d checks passed' % ok)


