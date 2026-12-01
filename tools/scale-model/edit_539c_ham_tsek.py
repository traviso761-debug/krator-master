#!/usr/bin/env python3
"""Scale model 5.1, edit 39c (2026-11-29): the Hām-Tsēk (9102) moved south, past Silkbranch.

The owner: "the ham-tsek river needs to be moved even further [south]; it should pass by silkbranch and the korona
village to its south" (no preference which village). The river keeps its head (Spider Lake's spillway and the upper
Web-Cleaver Gorge) to the gorge's elbow at about (1155,279), and there turns south-west into the low trough under the
Korona highlands instead of north-west down the lower gorge: past the Korona village at (1063,345) (about 30 km north
of it, the village on its south bank's rise), north-west down the trough by (1000,288) and (962,242), and past
Silkbranch (912,189) on its east side into the Rīwa-Wāta (9101) just north of the town.

1. **Routed** in the gorge already carved there (the owner: "there is already a gorge on the map carved and perfect
   for it; we don't need another one"): least-cost on the land (edit 28's router) through waypoints on the gorge's
   floor, smoothed, and meandered by its flow only where that keeps it within 30 m of the floor (the plain above
   Silkbranch).
2. **No valley laid**: only the channel's own cells kept downhill (the running low along the course), which cuts the
   ~200 m sill where the river leaves the Web-Cleaver Gorge and a few metres elsewhere.
3. **The old lower course** (the lower Web-Cleaver Gorge, from just below the elbow to the old junction by Siren's Hall)
   stays a river: Kōmpa-Ēsta (9220), which joined it at (1100,266), now heads in the abandoned gorge (an underfit stream
   in its captured predecessor's canyon) and takes the old course through Lodestone, with its tributaries (9218, 9219,
   9221), to the Ria: a smaller river, ~350 m3/s at its mouth (the owner: "there can be a smaller river that runs thru
   lodestone in the former ham-tsek path"). Applied after the first run by the same formulas now in step 3-4.
4. **The records**: 9102's px, bed_m, q_m3s, lengths and junction; 9220's the same; the three tributaries' `to`; the Ria's
   flow between the two junctions less the Hām-Tsēk's.
5. **The rasters**: heights, temperatures lapsed, rain, class and zone re-derived where the land moved, paint retinted
   and relit, the new course's thread painted.
Refuses to run twice (9102's `ham539`). Writes edit_539c_ham_tsek.report.json and edit_539c_preview.png.
"""
import json, math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P, smodel.geom as G   # noqa: E402
import edit_528_ria_network as N             # noqa: E402
import edit_532_sw_wall_trigemini as T32     # noqa: E402

SEED = 53903
ELBOW = (1155.0, 279.0)                      # where the new course leaves the old
WAYPOINTS = [(1145.0, 302.0), (1135.0, 309.0), (1120.0, 312.0), (1110.0, 321.0), (1100.0, 329.0), (1080.0, 335.0), (1060.0, 332.0),
             (1045.0, 321.0), (1035.0, 308.0), (1020.0, 298.0), (1005.0, 293.0), (995.0, 282.0), (985.0, 271.0), (975.0, 252.0),
             (965.0, 240.0), (950.0, 222.0), (935.0, 205.0), (920.0, 193.0)]   # the gorge's floor, transect by transect
SILKBRANCH = (912.0, 189.0)
KORONA = (1063.0, 345.0)                     # sq11korn3, the village the river passes to its north
N.WIN = (860, 120, 1200, 380)
RIVER_RGB = (63, 111, 134)
STEP = 0.6


def main():
    dry = '--dry' in sys.argv
    rng = np.random.default_rng(SEED)
    D = P.load()
    by = {str(r['id']): r for r in D['rivers']}
    r = by['9102']
    if r.get('ham539'):
        sys.exit('edit 39c has run already (9102 carries ham539)')
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    sh = E0.shape
    old = np.array(r['px'], float)
    oq = np.array(r['q_m3s'], float)
    obed = np.array(r['bed_m'], float)
    i0 = int(np.hypot(old[:, 0] - ELBOW[0], old[:, 1] - ELBOW[1]).argmin())
    ria = np.array(by['9101']['px'], float)
    cand = np.nonzero((ria[:, 0] > SILKBRANCH[0] - 6) & (ria[:, 0] < SILKBRANCH[0] + 8))[0]
    jr = int(cand[np.hypot(ria[cand, 0] - SILKBRANCH[0], ria[cand, 1] - SILKBRANCH[1]).argmin()])
    end_pt = (float(ria[jr, 0]), float(ria[jr, 1]))
    rep = {'edit': '5.1 edit 39c: the Hām-Tsēk moved south past Silkbranch', 'date': '2026-11-29',
           'elbow_px': [round(float(old[i0, 0]), 1), round(float(old[i0, 1]), 1)], 'elbow_index': i0,
           'junction_px': [round(end_pt[0], 2), round(end_pt[1], 2)]}

    # ---- 1. routed in the gorge already carved there (the owner: "there is already a gorge on the map carved and
    # perfect for it"): least-cost on the land through waypoints on the gorge's floor (the low of each transect across
    # it), smoothed, and meandered only where that keeps it on the floor
    groove = nd.grey_closing(E0, size=(9, 9)) - E0
    router = N.Router(E0, whas0, wlev0, rng)
    cells = [tuple(old[i0])]
    for b in WAYPOINTS + [end_pt]:
        s, dist, pred = router.search(cells[-1], router.G)
        cells += router.path(s, pred, router.cell(b))[1:]
    line = [tuple(map(float, c)) for c in cells]
    line[0] = tuple(old[i0]); line[-1] = end_pt
    raw = N.resample(G.chaikin(line, 3), STEP)
    raw[0] = old[i0]; raw[-1] = end_pt
    # meandered by its flow where the land is open (edit 28's two scales), held to the gorge's floor where it is not:
    # a meandered point standing over 30 m above the route beside it is pulled back onto the route
    q_in = float(oq[i0]); A0 = 0.33 * q_in ** 0.25
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(raw, axis=0).T))]; ds = np.r_[0, np.diff(s)]; n = len(raw)
    lam1 = (20.0 + 14.0 * A0) * (0.75 + 0.5 * N.smooth_noise(rng, n, 2 * (20 + 14 * A0) / STEP))
    amp1 = 1.6 * A0 * (0.45 + 1.0 * N.smooth_noise(rng, n, 3 * (20 + 14 * A0) / STEP))
    lam2 = (4.0 + 2.5 * A0) * (0.7 + 0.6 * N.smooth_noise(rng, n, 3 * (4 + 2.5 * A0) / STEP))
    amp2 = 0.3 * A0 * (0.3 + 1.0 * N.smooth_noise(rng, n, 4 * (4 + 2.5 * A0) / STEP))
    off = (amp1 * np.sin(2 * math.pi * np.cumsum(ds / lam1) + rng.random() * 6.28)
           + amp2 * np.sin(2 * math.pi * np.cumsum(ds / lam2) + rng.random() * 6.28))
    fade = np.clip(np.minimum(s, s[-1] - s) / 5.0, 0, 1)
    fade = np.minimum(fade, np.clip((np.hypot(raw[:, 0] - SILKBRANCH[0], raw[:, 1] - SILKBRANCH[1]) - 2.5) / 3.0, 0, 1))
    tg = np.gradient(raw, axis=0)
    nrm = np.stack([-tg[:, 1], tg[:, 0]], 1) / (np.hypot(tg[:, 0], tg[:, 1])[:, None] + 1e-9)
    mp = raw + nrm * (off * fade)[:, None]
    hi_ = N.bil(E0, mp[:, 0], mp[:, 1]) > N.bil(E0, raw[:, 0], raw[:, 1]) + 30
    wgt = np.clip(nd.uniform_filter1d(hi_.astype(float), 15) * 3, 0, 1); wgt[hi_] = 1.0
    mp = mp * (1 - wgt[:, None]) + raw * wgt[:, None]
    mp = N.resample(G.chaikin([tuple(p) for p in mp], 1), STEP)
    mp[0] = old[i0]; mp[-1] = end_pt
    rep['meander_held_to_route_share'] = round(float(wgt.mean()), 3)
    newp = np.vstack([old[:i0], mp])
    rep['course_in_gorge_share'] = round(float((groove[np.round(mp[:, 1]).astype(int), np.round(mp[:, 0]).astype(int)] >= 80).mean()), 3)
    q = q_in * 1.25          # the trough's own streams off the Korona highlands' north face

    # ---- 2. no valley laid: only the channel kept downhill (the running low of the ground along the course, to the
    # Ria's floor at the junction)
    En = E0.copy()
    zj = float(E0[int(round(end_pt[1])), int(round(end_pt[0]))])
    pr = np.round(mp, 2)
    jj = np.clip(np.round(pr[:, 1]).astype(int), 0, sh[0] - 1); ii = np.clip(np.round(pr[:, 0]).astype(int), 0, sh[1] - 1)
    cur = np.inf; floor = np.empty(len(pr))
    for i in range(len(pr)):
        if not whas0[jj[i], ii[i]]:
            cur = min(cur, En[jj[i], ii[i]])
            En[jj[i], ii[i]] = cur
        floor[i] = max(cur, zj) if np.isfinite(cur) else zj
    floor = np.minimum.accumulate(floor)
    cut = E0 - En
    rep['land_moved_cells'] = int((np.abs(En - E0) > 1).sum())
    rep['cut_m_max'] = round(float(cut.max()), 1)
    rep['cut_m_median'] = round(float(np.median(cut[cut > 1])), 1) if (cut > 1).any() else 0
    rep['floor_m_along'] = [round(float(floor[i]), 0) for i in range(0, len(floor), max(1, len(floor) // 12))]
    # ---- 3-4. the records
    i_k = int(np.hypot(old[:, 0] - old[i0, 0], old[:, 1] - old[i0, 1]).argmin()) + 8      # Kōmpa-Ēsta's new head
    k = by['9220']
    kq0 = float((k.get('q_m3s') or [14.0])[0])
    kpx = old[i_k:]
    # a smaller river (the owner: "there can be a smaller river that runs thru lodestone in the former ham-tsek path"):
    # its own head flow, ~80 m3/s gathered down the gorge, and its three tributaries at their junctions
    kq = kq0 + 80.0 * np.linspace(0, 1, len(kpx))
    for tid in ('9218', '9219', '9221'):
        e = np.array(by[tid]['px'][-1]); kq[int(np.hypot(kpx[:, 0] - e[0], kpx[:, 1] - e[1]).argmin()):] += float(by[tid]['q_mouth_m3s'])
    kbed = np.minimum.accumulate(obed[i_k:])
    Lk = float(np.hypot(*np.diff(kpx, axis=0).T).sum()) * 2.0
    rep['kompa_esta_was'] = {'px0': k['px'][0], 'n': len(k['px']), 'q_mouth': k.get('q_mouth_m3s')}
    k['px'] = [[round(float(x), 2), round(float(y), 2)] for x, y in kpx]
    k['bed_m'] = [round(float(v), 1) for v in kbed]
    k['q_m3s'] = [round(float(v), 1) for v in kq]
    for f_ in ('len_km', 'length_km'):
        k[f_] = round(Lk, 1)
    for f_ in ('q_mouth', 'q_mouth_m3s', 'mouth_m3s'):
        if f_ in k or f_ == 'q_mouth_m3s':
            k[f_] = round(float(kq[-1]), 1)
    k['source_m'] = round(float(kbed[0]), 1); k['mouth_m'] = round(float(kbed[-1]), 1)
    k['to'] = dict(r['to'])
    k['gloss'] = ((k.get('gloss') or '') + ' Since edit 39c (2026-11-29) it heads in the lower Web-Cleaver Gorge the '
                  'Hām-Tsēk left and runs the river\'s old course to the Rīwa-Wāta.').strip()
    for tid in ('9218', '9219', '9221'):
        t = dict(by[tid]['to']); t['id'] = k['id']; t['name'] = k['name']; t['kind'] = 'river'
        e = np.array(by[tid]['px'][-1]); jn = int(np.hypot(kpx[:, 0] - e[0], kpx[:, 1] - e[1]).argmin())
        t['at_px'] = [round(float(kpx[jn, 0]), 2), round(float(kpx[jn, 1]), 2)]
        by[tid]['to'] = t
    nq = np.r_[oq[:i0], q_in + (q - q_in) * np.linspace(0, 1, len(mp))]
    dch = 3.0 + 1.2 * q ** 0.3
    nbed = np.r_[obed[:i0], np.minimum(floor - dch, obed[i0 - 1] - 0.1)]
    nbed = np.minimum.accumulate(nbed)
    L = float(np.hypot(*np.diff(newp, axis=0).T).sum()) * 2.0
    r['px'] = [[round(float(x), 2), round(float(y), 2)] for x, y in newp]
    r['bed_m'] = [round(float(v), 1) for v in nbed]
    r['q_m3s'] = [round(float(v), 1) for v in nq]
    for f_ in ('len_km', 'length_km'):
        r[f_] = round(L, 1)
    for f_ in ('q_mouth', 'q_mouth_m3s', 'mouth_m3s'):
        if f_ in r or f_ == 'q_mouth_m3s':
            r[f_] = round(float(nq[-1]), 1)
    r['mouth_m'] = round(float(nbed[-1]), 1)
    r['to'] = dict(r['to'], at_px=[round(end_pt[0], 2), round(end_pt[1], 2)])
    r['ham539'] = True
    r['gloss'] = ((r.get('gloss') or '') + ' Moved south on 2026-11-29 (edit 39c, the owner): from the Web-Cleaver '
                  'Gorge\'s elbow it runs the trough under the Korona highlands and past Silkbranch to the Rīwa-Wāta.').strip()
    # the Ria: below the old junction it takes Kōmpa-Ēsta instead of the old Hām-Tsēk, below the new one the Hām-Tsēk too
    rq = np.array(by['9101']['q_m3s'], float)
    jo = int(np.hypot(ria[:, 0] - 955.8, ria[:, 1] - 174.83).argmin())
    a_, b_ = sorted((jo, jr))
    old_m = float(oq[-1])
    rq[a_:b_] += -old_m + float(kq[-1])
    rq[b_:] += -old_m + float(kq[-1]) + float(nq[-1])
    for f_ in ('q_mouth', 'q_mouth_m3s', 'mouth_m3s'):
        if f_ in by['9101']:
            by['9101'][f_] = round(float(max(rq[-1], 1.0)), 1)
    by['9101']['q_m3s'] = [round(float(v), 1) for v in np.maximum(rq, 1.0)]
    rep['ria_between_junctions'] = [a_, b_]
    rep['ham_tsek'] = {'q_mouth': round(float(nq[-1]), 1), 'km': round(L), 'mouth_m': r['mouth_m']}
    rep['kompa_esta'] = {'q_mouth': round(float(kq[-1]), 1), 'km': round(Lk), 'head_px': k['px'][0]}
    dsil = float(np.hypot(mp[:, 0] - SILKBRANCH[0], mp[:, 1] - SILKBRANCH[1]).min())
    dkor = float(np.hypot(mp[:, 0] - KORONA[0], mp[:, 1] - KORONA[1]).min())
    jk = int(np.hypot(mp[:, 0] - KORONA[0], mp[:, 1] - KORONA[1]).argmin())
    rep['silkbranch_from_river_km'] = round(2 * dsil, 1)
    rep['korona_village_from_river_km'] = round(2 * dkor, 1)
    rep['korona_village_south_of_river'] = bool(KORONA[1] > mp[jk, 1])
    for nm, (x, y) in (('silkbranch', SILKBRANCH), ('korona', KORONA)):
        rep[nm + '_ground_m'] = round(float(En[int(y), int(x)]), 0)

    # preview
    X0, Y0, X1, Y1, Sc = 860, 120, 1300, 380, 3
    sub = En[Y0:Y1, X0:X1]
    lo, hi = np.percentile(sub, 2), np.percentile(sub, 98)
    g = np.clip((sub - lo) / (hi - lo), 0, 1)
    gy, gx = np.gradient(sub); shade = np.clip(0.75 + (gx - gy) / 400.0, 0.4, 1.1)
    rgb = np.stack([90 + 120 * g, 100 + 110 * g, 80 + 90 * g], -1) * shade[..., None]
    rgb[whas0[Y0:Y1, X0:X1]] = [70, 110, 160]
    im = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).resize(((X1 - X0) * Sc, (Y1 - Y0) * Sc), Image.BILINEAR)
    dr = ImageDraw.Draw(im)
    dr.line([((x - X0) * Sc, (y - Y0) * Sc) for x, y in old], fill=(150, 150, 150), width=1)
    for rv in D['rivers']:
        p_ = np.array(rv['px'], float)
        if ((p_[:, 0] > X0) & (p_[:, 0] < X1) & (p_[:, 1] > Y0) & (p_[:, 1] < Y1)).any():
            c_ = (230, 60, 40) if str(rv['id']) == '9102' else (240, 170, 40) if str(rv['id']) == '9220' else (40, 120, 230)
            dr.line([((x - X0) * Sc, (y - Y0) * Sc) for x, y in p_], fill=c_, width=3 if str(rv['id']) in ('9101', '9102', '9220') else 1)
    for s_ in P.settlements():
        if X0 <= s_['px'] < X1 and Y0 <= s_['py'] < Y1:
            cx, cy = (s_['px'] - X0) * Sc, (s_['py'] - Y0) * Sc
            dr.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=(250, 240, 200))
            dr.text((cx + 5, cy - 5), s_['name'][:16], fill=(255, 255, 255))
    im.save(os.path.join(HERE, 'edit_539c_preview.png'))
    out = os.path.join(HERE, 'edit_539c_ham_tsek.report.json')
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    if dry:
        return

    # ---- 5. the rasters
    lake = np.zeros(sh, bool)
    moved = np.abs(En - E0) > 1
    rep['reclimate'] = T32.finish(D, E0, En, W0, whas0, wlev0, whas0.copy(), wlev0.copy(), lake, moved, SEED)
    for key in ('st', 't'):
        arr = P.raster(D, key)
        im = Image.fromarray(arr).convert('RGBA')
        over = Image.new('RGBA', im.size, (0, 0, 0, 0))
        ImageDraw.Draw(over).line([tuple(p) for p in mp], fill=RIVER_RGB + (205,), width=2, joint='curve')
        over = over.filter(ImageFilter.GaussianBlur(.6))
        D[key] = P.jpeg_like(D, key, np.array(Image.alpha_composite(im, over).convert('RGB')))
    D['edit_539c'] = '5.1e39'
    P.save(D)
    json.dump(rep, open(out, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
