#!/usr/bin/env python3
"""Scale model 5.1, edit 39b (2026-11-29): more valleys in Region 177, as in the Veiled Mountains.

    python tools/scale-model/edit_539b_region177_valleys.py [--dry]

The owner: "implement more valleys in 'region 177'" (rmwzq42zszc94, the owner's redraw, on the SW outer wall's north
end beside the Veiled Mountains), "as with the Veiled Mountains". Edit 37 cut one chain down the region's middle (seven
tarns, 2,920-5,080 m). The land either side of it is the wall: its crest ~9.5 km on the west, falling to ~5.5 km at the
east edge. Here eight branch valleys join that chain:
- five run east from it to cols on the region's east edge, their floors rising from the chain's floor where they join
  (2,950-4,300 m) to 3,600-4,900 m at the col, where the walls stand ~1-1.5 km over them as the Veiled Mountains' do;
- three run west into the crest, glacial troughs ending in cirques well under it (heads at 4,000-4,900 m).
Each is a U-valley along a wandering centre line (half-width 3-4.5 px, varying), its floor megabreccia worn down as the
Veiled Mountains' floors are (edit 35: Voronoi blocks ~6 px across, a quarter of their relief, softened), its head
narrowed into a cirque, faded into the land over a ragged ~3 px, never raising the land and never touching the tarns.
Then the valleys are weathered (edit 30's stream power and creep, 12 rounds). The climate is not forced: temperatures
lapsed, air given to cells that were airless, rain, class and zone re-derived from the land round them. Paint: the
floors under 3,500 m a boreal green, the others the tundra's dun. Refuses to run twice (the first branch's col).
"""
import json, math, os, sys
import numpy as np
from scipy import ndimage as nd
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P, smodel.geom as G   # noqa: E402
import edit_532_sw_wall_trigemini as T32     # noqa: E402
import edit_530_white_pass as T30            # noqa: E402

RID = 'rmwzq42zszc94'
SEED = 53902
# (name, centre line from the chain outward, the floor at its head in m)
BRANCHES = [
    ('Tarn-Foot east', [(258, 888), (272, 886), (286, 880), (300, 872)], 3600.0),
    ('Paternoster east', [(266, 914), (280, 918), (294, 916), (307, 911)], 3900.0),
    ('Larch-Fen east', [(276, 944), (290, 950), (302, 950), (313, 946)], 4200.0),
    ('Moraine east', [(268, 988), (283, 993), (300, 991), (318, 986)], 4500.0),
    ('Cirque east', [(284, 1012), (297, 1022), (310, 1030), (324, 1034)], 4900.0),
    ('Veil-Foot west', [(257, 900), (247, 910), (240, 924), (236, 936)], 4000.0),
    ('Moraine west', [(271, 955), (258, 964), (247, 972), (240, 982)], 4400.0),
    ('Krummholz west', [(272, 1028), (262, 1036), (254, 1046)], 4900.0),
]


def main():
    dry = '--dry' in sys.argv
    rng = np.random.default_rng(SEED)
    D = P.load()
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    sh = E0.shape
    reg = next(r for r in P.regions() if r['id'] == RID)
    R177 = G.poly([tuple(p) for p in reg['points']], 1.0, 1.0, sh) > 0.5
    hx, hy = BRANCHES[0][1][-1]
    if E0[hy, hx] < BRANCHES[0][2] + 500:
        sys.exit('edit 39b has run already (the first branch\'s col is cut)')
    YY, XX = np.mgrid[0:sh[0], 0:sh[1]]
    edge_n = (0.7 * nd.gaussian_filter(rng.standard_normal(sh), 3.0) / 0.094 + 0.3 * nd.gaussian_filter(rng.standard_normal(sh), 1.2) / 0.23)
    edge_n /= edge_n.std() + 1e-9
    # the megabreccia's blocks (edit 35's), for the worn floors
    zone = nd.binary_dilation(R177, iterations=8)
    ys_, xs_ = np.nonzero(zone)
    pick = rng.choice(len(xs_), size=int(zone.sum() / 40), replace=False)
    sp = np.stack([xs_[pick] + rng.uniform(-.5, .5, len(pick)), ys_[pick] + rng.uniform(-.5, .5, len(pick))], 1)
    _, blk = cKDTree(sp).query(np.stack([XX.ravel(), YY.ravel()], 1))
    blk = blk.reshape(sh)
    tx, ty = rng.normal(0, 45, len(sp)), rng.normal(0, 45, len(sp))
    worn = 0.25 * nd.gaussian_filter(rng.normal(0, 380, len(sp))[blk] + tx[blk] * (XX - sp[blk, 0]) + ty[blk] * (YY - sp[blk, 1]), 1.6)
    worn -= np.median(worn[zone])
    tgt = np.full(sh, np.inf)
    floor_m = np.zeros(sh, bool)
    rep = {'edit': '5.1 edit 39b: more valleys in Region 177', 'date': '2026-11-29', 'branches': {}}
    keep = nd.binary_dilation(whas0, iterations=2)          # the tarns and their shores as edit 37 left them
    for nm, pts, f1 in BRANCHES:
        pts = np.array(pts, float)
        # the junction on the chain: the lowest land within 5 px of the first point
        x0_, y0_ = pts[0]
        win = (np.hypot(XX - x0_, YY - y0_) <= 5) & ~whas0
        j_ = np.argmin(np.where(win, E0, np.inf)); jy, jx = divmod(int(j_), sh[1])
        f0 = float(E0[jy, jx]) + 40.0
        pts[0] = (jx, jy)
        line = np.array(G.chaikin([tuple(p) for p in pts], 3))
        s = np.r_[0, np.cumsum(np.hypot(*np.diff(line, axis=0).T))]
        n = max(8, int(s[-1] / 0.4))
        t = np.linspace(0, s[-1], n)
        c = np.stack([np.interp(t, s, line[:, 0]), np.interp(t, s, line[:, 1])], 1)
        tg = np.gradient(c, axis=0); nrm = np.stack([-tg[:, 1], tg[:, 0]], 1) / (np.hypot(*tg.T)[:, None] + 1e-9)
        u = t / t[-1]
        wander = np.interp(np.linspace(0, 5, n), np.arange(7), rng.normal(0, 1.6, 7)) * np.clip(u / 0.15, 0, 1)
        c = c + nrm * wander[:, None]
        fl = f0 + (f1 - f0) * u ** 0.8
        hw = (3.0 + 1.5 * np.interp(np.linspace(0, 4, n), np.arange(6), rng.random(6))) * np.clip((1 - u) / 0.18, 0.35, 1)
        reach = float(hw.max()) + 3
        xa, xb = int(c[:, 0].min() - reach), int(c[:, 0].max() + reach)
        ya, yb = int(c[:, 1].min() - reach), int(c[:, 1].max() + reach)
        yy, xx = YY[ya:yb + 1, xa:xb + 1], XX[ya:yb + 1, xa:xb + 1]
        d, ix = cKDTree(c).query(np.stack([xx.ravel(), yy.ravel()], 1), distance_upper_bound=reach)
        d = d.reshape(yy.shape); ix = np.minimum(ix.reshape(yy.shape), n - 1)
        en = edge_n[ya:yb + 1, xa:xb + 1]
        hwl = hw[ix] * (1 + 0.15 * en)
        rr = np.clip(d / hwl, 0, 1.6)
        e0 = E0[ya:yb + 1, xa:xb + 1]
        # beyond the head (past the cirque) the land is left alone
        past = (ix >= n - 1) & (d > 0.5)
        flc = fl[ix] + worn[ya:yb + 1, xa:xb + 1] * np.clip(1 - rr, 0, 1)
        prof = np.where(rr < 1, flc + (e0 - flc) * np.clip(rr, 0, 1) ** 1.6, e0)
        prof = np.where(np.isfinite(d) & ~past, np.minimum(prof, e0), np.inf)
        sub = tgt[ya:yb + 1, xa:xb + 1]
        tgt[ya:yb + 1, xa:xb + 1] = np.minimum(sub, prof)
        floor_m[ya:yb + 1, xa:xb + 1] |= np.isfinite(d) & (rr < 0.6) & ~past
        rep['branches'][nm] = {'junction_px': [int(jx), int(jy)], 'floor_m': [round(f0), round(f1)], 'km': round(float(s[-1]) * 2)}
    # within the region (and its ragged fringe), never on the tarns
    inside = nd.binary_dilation(R177, iterations=2) & ~keep & np.isfinite(tgt)
    En = E0.copy()
    En[inside] = np.minimum(E0[inside], tgt[inside])
    # weathered, the valleys only (and a rim of 3 px), draining toward the chain
    wz = nd.binary_dilation(inside, iterations=3) & ~whas0
    Ew = T30.weather(En, wz, ~wz | whas0, iters=12, K=0.03, kd=0.10, cap=40.0)
    En = np.where(wz, np.minimum(En, Ew) * 0.7 + En * 0.3, En)
    En = np.where(keep, E0, En)
    moved = np.abs(En - E0) > 1
    rep['land_moved_cells'] = int(moved.sum())
    rep['cut_m'] = {k: round(float(v)) for k, v in zip(('p50', 'p90', 'max'), np.percentile((E0 - En)[moved], [50, 90, 100]))}
    rep['floor_m_p5_p50_p95'] = [round(float(v)) for v in np.percentile(En[floor_m & moved], [5, 50, 95])]
    rep['rivers_kept_downhill'] = T32.rivers_downhill(D, E0, En, whas0)
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    from PIL import Image
    X0, X1, Y0, Y1, Sc = 190, 350, 840, 1070, 3
    sub = En[Y0:Y1, X0:X1]
    gy, gx = np.gradient(sub); shade = np.clip(0.75 + (gx - gy) / 600.0, 0.35, 1.1)
    g = np.clip((sub - 2500) / 7500, 0, 1)
    rgb = np.stack([90 + 140 * g, 110 + 110 * g, 80 + 120 * g], -1) * shade[..., None]
    rgb[whas0[Y0:Y1, X0:X1]] = [70, 110, 160]
    Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).resize(((X1 - X0) * Sc, (Y1 - Y0) * Sc), Image.BILINEAR).save(
        os.path.join(HERE, 'edit_539b_preview.png'))
    if dry:
        return
    boreal = np.where(floor_m & ~whas0 & (En < 3500.0), 0.7, 0.0)
    rep['reclimate'] = T32.finish(D, E0, En, W0, whas0, wlev0, whas0.copy(), wlev0.copy(), np.zeros(sh, bool),
                                  floor_m & moved, SEED, paint_floor=(88.0, 96.0, 74.0),
                                  paint_extra=[(boreal, (46.0, 76.0, 48.0))])
    codes = T32.codes_of(D)
    cnow = P.raster(D, 'c', 'L')
    rep['floor_classes'] = {codes[k]: int(v) for k, v in zip(*np.unique(cnow[floor_m & moved & ~whas0], return_counts=True))}
    D['edit_539b'] = '5.1e39'
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_539b_region177_valleys.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
