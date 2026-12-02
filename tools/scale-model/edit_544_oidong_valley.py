#!/usr/bin/env python3
"""Scale model 5.1, edit 44 (2026-12-01): the Oidong Valley's lower walls, foothills and rain, from the Godot-native valley.

The owner, 2026-12-01, on the Godot valley (godot/oidong.tscn; openworld/oidong-highrift/tools/valley_land.py): the
valley should be "a combination of a high walled rift valley and a himalayan valley ... walled off from the world by the
tall mountains on each side", and, asked whether the model should take the matching land so the region's plan can take
the villages' accepted sites: "yes, edit".

    python tools/scale-model/edit_544_oidong_valley.py [--dry]

What the Godot valley's land does past the model (KNOWN_ISSUES.md of openworld/oidong-highrift): it spends the walls' rise
early (a point at a fraction f of its rim's height stands at 1 - (1 - f)^2 of it), raises the floor's edges as foothills,
redraws the walls' first 2.3 km as two fault scarps and their benches, and lets water cut it (stream power on a 500 m
lattice). That land is godot/data/oidong-valley/region/height.f32, 500 m a sample; T below is its mean over each model
cell.

WHAT THIS EDIT TAKES, AND WHERE IT STOPS. Only cells inside the Oidong Valley's own polygon move. The Godot land measures
its walls against rims 40-70 km back, which stand in the Ricochet Peaks and on the north rim: taken whole, it would lift
the Ricochet craters the owner tuned in edit 37 (their floors at 3.18-3.75 km hold a boreal climate) by 1-5 km. So here
the same profile is drawn against THE LOCAL RIM, the model's own height where the polygon's edge crosses each wall: a
cell takes the share `ratio` of the Godot land's departure,

    ratio = (1 - a / R_local) / (1 - a / R_godot)        a: the model's height over the valley's floor

which is 1 at the floor (the foothills, the benches and the lower walls are the Godot valley's), falls with height, and
is 0 at the polygon's edge, where the land is the model's as it was: no step at the edge, and nothing outside moves.
For the walls' own term this is exactly the same early-rise profile drawn to the local rim. Water cells and their
shores keep their heights. Nothing moves within 8 km of the Cataract's lip: Strongbow hangs in that scarp, and the web
region cuts its own fall there (OHR_CUT). The High Rift is left as it is (the Godot valley takes only the water's work
there, under the model's cells).

THE RAIN. The model has a median 200 mm in the polygon (BSk, Dsc and ET on the walls). The Godot valley has a walled
valley's rain: 700-1,200 mm on the floor, a cloud belt of up to +900 mm centred 1,300 m over it, drying above 3.5 km.
This edit writes that rain inside the polygon (eased in over 8 km from its edge), and the classes follow it (Koeppen
from the lapsed temperatures and the new rain, as edit 37 did for the Ricochet bowls).

Temperatures are lapsed, the paint is relit and tinted to the new heights, the floor's meadow and the walls' forest
belt painted in, and every river course over moved ground is kept running downhill. No pin moves and no river is
re-routed. Reconcile key 5.1e43 (the Oidong Valley's notes). Refuses to run twice: D['edit_544'].

The Godot valley's tools read the model too, and would draw the walls in twice from the edited model: before saving,
this writes the model's rasters over the valley as they stood (godot/data/oidong-valley/region/model_base.npz, if it
is not there already), and valley_land.py reads its base from that file.
"""
import json, os, sys
import numpy as np
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path[:0] = [HERE, os.path.join(HERE, 'history'), os.path.join(ROOT, 'openworld', 'oidong-highrift', 'tools')]
import smodel.page as P, smodel.geom as G   # noqa: E402
import edit_532_sw_wall_trigemini as T32    # noqa: E402
import valley_land as VL                    # noqa: E402

KEY = '5.1e43'
REGION = os.path.join(ROOT, 'godot', 'data', 'oidong-valley', 'region')
LIP_GUARD = (3.0, 7.0)        # px from the Cataract's lip: no change inside the first, all of it past the second
RAIN_EASE = (0.5, 4.5)        # px in from the polygon's edge over which the valley's rain comes in
NOTES = ("The Oidong Valley: a high walled rift valley with a Himalayan valley's floor, the seat of Longsong and its "
         "fifteen villages. Its walls spend their rise early (edit 44, 2026-12-01, from the Godot-native valley: a point "
         "at a fraction f of the local rim's height stands at 1 - (1 - f)^2 of it), with foothills at their feet and two "
         "fault benches in their first 2.3 km; the floor, the lakes and the rims are as they were. A walled valley's "
         "rain: 700-1,200 mm on the floor, a cloud belt of up to +900 mm centred 1,300 m over it, dry above 3.5 km: "
         "meadow and paddy on the floor, forest on the lower walls. Four ways out: the Cataract's stair and the Twins' "
         "col at the west end, Strongbow's lift, the High Rift pass; small passes to the Ricochet Peaks.")


def target():
    """T: the Godot valley's land as the mean over each model cell, and the px box it covers"""
    meta = json.load(open(os.path.join(REGION, 'meta.json'), encoding='utf-8'))
    nx, ny = meta['size']
    x0, y0, x1, y1 = meta['box_px']
    n = int(round(VL.M / meta['m_per_sample']))
    assert n == 4 and (nx, ny) == ((x1 - x0) * n + 1, (y1 - y0) * n + 1), 'the region is not on 500 m samples of this box'
    R = np.fromfile(os.path.join(REGION, 'height.f32'), '<f4').reshape(ny, nx).astype(float)
    k = np.array([.5, 1, 1, 1, .5]) / 4.0           # a 2 km box centred on the cell's own sample
    T = nd.convolve1d(nd.convolve1d(R, k, axis=0, mode='nearest'), k, axis=1, mode='nearest')[::n, ::n]
    return T, (x0, y0, x1, y1)


def smooth_in(A, m, sigma):
    """A smoothed over the cells of mask m only"""
    w = nd.gaussian_filter(m.astype(float), sigma)
    return nd.gaussian_filter(np.where(m, A, 0.0), sigma) / np.maximum(w, 1e-6)


def koeppen(tw, tc, tm, pr):
    """the class of a land cell from its warm month, cold month, mean and rain (edit 37's rule)"""
    if tw < 10.0:
        return 'ET' if tw > 0.0 else 'EF'
    if pr < 20.0 * tm + 140.0:
        return 'BSk'
    return ('C' if tc > -3.0 else 'D') + 'f' + ('a' if tw >= 22.0 else ('b' if tw >= 14.0 else 'c'))


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if D.get('edit_544'):
        sys.exit('edit_544 has run already (D["edit_544"] = %s)' % D['edit_544'])
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    sh = E0.shape
    codes = T32.codes_of(D)
    REG = {r['name']: r for r in P.regions()}
    OV = REG['Oidong Valley']
    poly = G.poly([tuple(p) for p in OV['points']], 1.0, 1.0, sh)
    L = VL.Land()
    T, (x0, y0, x1, y1) = target()
    box = np.s_[y0:y1 + 1, x0:x1 + 1]
    assert poly[box].sum() == poly.sum(), 'the polygon leaves the region box'
    YY, XX = np.mgrid[y0:y1 + 1, x0:x1 + 1]
    X, Z = (XX - VL.OX) * VL.M, (YY - VL.OY) * VL.M
    Eb, pb, wb = E0[box], poly[box], whas0[box]
    floor = L.floor(X, Z)
    a = np.maximum(Eb - floor, 0.0)
    # THE LOCAL RIM: the model's height over the floor where the polygon's edge crosses the wall, carried in from the
    # nearest edge cell and smoothed along the wall
    d_in, (ej, ei) = nd.distance_transform_edt(pb, return_indices=True)
    R_loc = np.maximum(smooth_in(a[ej, ei], pb, 4.0), 1.0)
    R_god = np.maximum(L._box(L.RIM, X, Z), 1.0)
    den = 1.0 - a / R_god
    ratio = np.where(den > 0.02, np.clip((1.0 - a / R_loc) / np.maximum(den, 0.02), 0.0, 1.0), 0.0)
    lip = L.lip['px']
    w = np.where(pb, ratio, 0.0) * G.sstep(0.5, 3.5, d_in) * G.sstep(LIP_GUARD[0], LIP_GUARD[1], np.hypot(XX - lip[0], YY - lip[1]))
    w = w * L.oidong_w(X, Z)
    w[wb] = 0.0
    Tn = Eb + w * (T - Eb)
    shore = nd.binary_dilation(wb, iterations=1) & ~wb
    Tn[shore] = np.maximum(Tn[shore], Eb[shore])            # a shore is never lowered: the lakes keep their rims
    En = E0.copy()
    En[box] = Tn
    whas, wlev, W1 = whas0.copy(), wlev0.copy(), W0.copy()
    fixed = T32.rivers_downhill(D, E0, En, whas)
    moved = np.abs(En - E0) > 1
    assert not (moved & ~poly).any(), 'land moved outside the polygon'
    assert not (moved & whas0).any(), 'a water cell moved'
    # the walls from the river: the height over the floor 6-10 and 14-18 km out from it, before and after
    out_km = L.dist(X, Z) / 1000.0
    ring = lambda lo, hi, A: round(float(np.median((A[box] - floor)[pb & ~wb & (out_km > lo) & (out_km < hi) & (a > 80.0)])))
    rep = {
        'edit': '5.1 edit 44: the Oidong Valley\'s lower walls, foothills and rain, from the Godot-native valley',
        'date': '2026-12-01', 'key': KEY,
        'polygon_cells': int(poly.sum()), 'land_moved_cells': int(moved.sum()),
        'raised_cells': int((En > E0 + 1).sum()), 'lowered_cells': int((En < E0 - 1).sum()),
        'raised_m': {'mean': round(float((En - E0)[moved].mean())), 'p95': round(float(np.percentile((En - E0)[moved], 95))),
                     'max': round(float((En - E0).max()))},
        'lowered_m_max': round(float((E0 - En).max())),
        'godot_departure_taken': round(float(np.abs(En - E0)[box][pb].sum() / max(np.abs(T - Eb)[pb].sum(), 1.0)), 3),
        'wall_over_floor_m': {'6-10 km out': {'was': ring(6, 10, E0), 'now': ring(6, 10, En)},
                              '14-18 km out': {'was': ring(14, 18, E0), 'now': ring(14, 18, En)}},
        'local_rim_m': {'median': round(float(np.median(R_loc[pb]))), 'p95': round(float(np.percentile(R_loc[pb], 95)))},
        'godot_rim_m_median': round(float(np.median(R_god[pb]))),
        'edge_step_m_max': round(float(np.abs(En - E0)[box][pb & (d_in <= 1.0)].max()), 1),
        'rivers_kept_downhill': fixed,
        'outside_polygon_moved': int((moved & ~poly).sum()),
    }
    out = os.path.join(HERE, 'edit_544_oidong_valley.report.json')
    if dry:
        print(json.dumps(rep, ensure_ascii=False, indent=1))
        if '--picture' in sys.argv:
            from PIL import Image
            pth = sys.argv[sys.argv.index('--picture') + 1]
            s = np.clip((En - E0)[box] / 1500.0, -1, 1)
            img = np.zeros(s.shape + (3,), np.uint8) + 235
            img[..., 0] = np.where(s > 0, 235, 235 * (1 + s)); img[..., 1] = 235 * (1 - np.abs(s)); img[..., 2] = np.where(s < 0, 235, 235 * (1 - s))
            img[wb] = (60, 110, 160)
            hs = VL.hillshade(En[box], VL.M)
            sha = np.clip(hs[..., None] * np.array([1.0, 1.0, 1.0]) * 255, 0, 255).astype(np.uint8)
            Image.fromarray(np.concatenate([img, sha, np.clip(VL.hillshade(E0[box], VL.M)[..., None] * np.ones(3) * 255, 0, 255).astype(np.uint8)], 0)).save(pth)
        return

    # THE RAIN, the classes after it, the paint
    def full(A, fill):
        F = np.full(sh, fill, dtype=float)
        F[box] = A
        return F

    w_r = full(np.where(pb & ~wb, G.sstep(RAIN_EASE[0], RAIN_EASE[1], d_in) * L.oidong_w(X, Z), 0.0), 0.0)
    a_new = np.maximum(En[box] - floor, 0.0)
    v_rain = (700.0 + 500.0 * VL.vn(X, Z, 25000.0, 95) + 900.0 * np.exp(-((a_new - 1300.0) / 1100.0) ** 2)) \
        * (1.0 - 0.6 * G.sstep(3500.0, 6000.0, a_new))
    v_rain = full(np.clip(v_rain, 120.0, 2600.0), 0.0)
    a_full = full(a_new, 0.0)
    rain_was = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0

    def rain_set(rain):
        return rain * (1.0 - w_r) + v_rain * w_r

    def after_reclimate(D_, rain, cls, zon):
        T_ = {k: P.raster(D_, k, 'L').astype(float) - 90.0 for k in ('tm', 'tw', 'tc')}
        O = codes.index('O')
        for j, i in zip(*np.nonzero((w_r > 0.3) & ~whas & (cls != O) & (T_['tm'] > -89.0))):
            nc = koeppen(T_['tw'][j, i], T_['tc'][j, i], T_['tm'][j, i], rain[j, i])
            if nc in codes:
                cls[j, i] = codes.index(nc)
        return rain, cls, zon

    forest = w_r * G.sstep(250.0, 600.0, a_full) * (1.0 - G.sstep(2400.0, 3100.0, a_full)) * 0.55
    meadow = w_r * (1.0 - G.sstep(150.0, 500.0, a_full)) * 0.40
    none = np.zeros(sh, bool)
    rep['reclimate'] = T32.finish(
        D, E0, En, W1, whas0, wlev0, whas, wlev, none, none, 54401,
        rain_set=rain_set, after_reclimate=after_reclimate,
        paint_extra=[(forest, (48.0, 80.0, 50.0)),       # the lower walls' broadleaf and conifer belt
                     (meadow, (104.0, 132.0, 66.0))])    # the floor's meadow and paddy
    cnow = P.raster(D, 'c', 'L')
    cl = lambda C_: {codes[k]: int(v) for k, v in zip(*np.unique(C_[poly & ~whas], return_counts=True))}
    rain_now = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
    lowland = poly & ~whas & (full(a, 9e9) < 300.0)
    rep['rain_mm'] = {'polygon median': {'was': round(float(np.median(rain_was[poly & ~whas]))), 'now': round(float(np.median(rain_now[poly & ~whas])))},
                      'floor median': {'was': round(float(np.median(rain_was[lowland]))), 'now': round(float(np.median(rain_now[lowland])))}}
    rep['classes_now'] = cl(cnow)
    if not os.path.exists(VL.BASE_FILE):
        VL.freeze_base(P.load())                 # the model as it stood, for the Godot valley's tools (see the header)
        rep['model_base_written'] = True
    D['edit_544'] = KEY
    P.save(D)
    T32.write_regions([{'id': OV['id'], 'name': OV['name'], 'color': OV['color'], 'points': OV['points'], 'kind': OV['kind'], 'notes': NOTES}],
                      KEY, 'the Oidong Valley\'s walls, foothills and rain (edit 44, 2026-12-01)')
    json.dump(rep, open(out, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    print(json.dumps({k: rep[k] for k in ('land_moved_cells', 'raised_m', 'wall_over_floor_m', 'rain_mm', 'classes_now')}, ensure_ascii=False, indent=1))
    print('saved')


if __name__ == '__main__':
    main()
