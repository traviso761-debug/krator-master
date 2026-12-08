"""Scale model 5.1, edit 52 (2026-12-08, key 5.1e52): the Ālph's gorge below Theodiga's broken dam, seen from Qiblai.

The owner, 2026-12-08, in the xs01 session ("Send it"; the request: "we can shrink it plus rework the alph with model work
to make a suitable cascade"; "the cascade should ideally be near the current / original theodiga position but have distant
sightline from qiblai"). xs01 draws Theodiga's ruin at half scale (200 m tall, 320 m span) across the Ālph's gorge 500 m
below Theodiga's drawn point; the ruin holds Lake Erehwon at its Notch's sill (-520), so the lake is unchanged.

Every mark of the request is in xs01's drawn metres and drawn heights (openworld/xanadu-sphere: world_map's 1:30 map with
Abora's lens; heights by version c about Lake Erehwon, z / sqrt(30)). The marks go to model px through edit 51's
drawn_to_px(); a drawn height h goes to the real height -520 + (h + 520) x sqrt(30) (real()), and the drawn sightline is
a straight line in the real frame too (both maps are affine over this reach: 1:25.6 along it, version c in height).

1. **The dam's reach.** From the dam axis (drawn -231127,-63303: px 912.54,1540.54, on the Ālph's old course) the bed
   falls to drawn -657 (real -1270) and holds there for 700 m drawn (9 px, 18 km real) downstream; nothing upstream of the
   axis is cut, so the step at the axis is the dam's face.
2. **The gorge straightened** onto the line from Qiblai's lakeside (drawn -230886,-59558: px 923.58,1587.44) up to the
   dam: a straight gorge from the axis to the southern ridge (33.4 px). It cuts through the old meander's spurs (rows
   1550-1566), which stood over the line; the old bends are left as dry hanging valleys into the new gorge.
3. **The notch** through the ridge at drawn -230955,-60650 (px 920.53,1573.07; the ridge 124-395 m real, drawn -414 to
   -366): the floor there 300 m drawn wide (1.9 px either side of the line), its walls steep.
4. **The cascade profile**: drawn -657 below the dam, -658 at the reach's end, a small step (-658.6 to -664) half way,
   -670 at the notch's lip, then the falls (-670 to -712: 42 m drawn, 230 m real) at the notch, where Qiblai sees them; below
   them the Ālph bends south-east under the lookout and runs to Lake Qiblai's west end (drawn -230050,-59100: px
   935.36,1595.03) with one more step (-716 to -724) and the mouth at the lake (-1685 real, drawn -732.7).
5. **The lookout.** The land between the lookout and the river's bend below it stood over the line (the slope rising from
   the lakeside to the ridge); it is cut to a sloping terrace SIGHT_MARGIN under the line to the dam's mid-height, so the
   lookout stands on a bluff over the bend.
6. The old lower course (the gorge south-east from 918.5,1566 to the flat at 933-940,1576-1592) is left as a dry valley;
   its local water still reaches the lake. Every closed hollow the carve made is breached (its outflow path cut to the
   running low); the Ālph's record is rewritten from the axis (px, bed_m, q_m3s, length, mouth). Theodiga's, Qiblai's and
   the Landing's cells are held. Lake Erehwon (-520) and Lake Qiblai (-1685) are not touched.

    python tools/scale-model/edit_552_alph_gorge.py [--dry]

Refuses to run twice (D['edit_552']) or without edit 51 (D['edit_551']). EDIT52_DUMP=<file.npz> with --dry saves the
before/after heights, the course and the sightline for maps.
"""
import heapq
import json
import math
import os
import sys
import numpy as np
from scipy import ndimage as nd
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P  # noqa: E402
import edit_532_sw_wall_trigemini as T32  # noqa: E402
import edit_551_erehwon_rivers as E51  # noqa: E402

KEY = '5.1e52'
DATE = '2026-12-08'
SEED = 55201
EREHWON = -520.0                        # Lake Erehwon's level: version c's base
QIBLAI_LAKE = -1685.0                   # Lake Qiblai (the Lower Xanadu Small Lake), real
SQK = math.sqrt(30.0)                   # version c: drawn height over the base = real / sqrt(k)

# xs01's marks, drawn metres (sphere frame)
DAM_AXIS = (-231127.0, -63303.0)
LAKESIDE = (-230886.0, -59558.0)        # Qiblai's lakeside: the lookout
RIDGE = (-230955.0, -60650.0)
LAKE_WEST = (-230050.0, -59100.0)

# the drawn profile (drawn metres of height), by course length in px from the axis
DAM_FOOT_D = -657.0
REACH_PX = 9.0                          # 700 m drawn: the reach the dam's foot holds
REACH_END_D = -658.0
STEP1_AT, STEP1_D = 19.0, (-658.6, -664.0)
LIP_D, FALLS_D, FALLS_PX = -670.0, -712.0, 0.7
STEP3_D = (-716.0, -724.0)              # half way down the lower reach
MOUTH_D = -728.0                        # the last point over the lake: a 5 m drawn fall into it
LOWER_BEND = 0.852                      # the bend under the lookout: this far from the axis along the line (t)
LOWER_MID = (928.5, 1590.0)             # px: the lower reach's middle, on the slope into the lake's west end

# the gorge's section: a flat floor fw px either side of the course, walls rising WALL m (real) a px, uneven
FW = [(0.0, 1.2), (REACH_PX, 1.2), (24.0, 1.2), (31.5, 1.9), (35.5, 1.9), (38.0, 1.3), (1e9, 1.3)]
# the walls: m (real) a px; steepest in the dam's canyon (its 200 m drawn crest spans about 320 m drawn), steep at the notch
WALL = [(0.0, 1400.0), (REACH_PX, 1400.0), (REACH_PX + 3.0, 900.0), (29.0, 900.0), (31.5, 1200.0), (36.0, 1200.0), (39.0, 900.0), (1e9, 900.0)]
WALL_VAR = 0.2
INCISE = 4.0                            # m (real): the river's own channel under the floor

SIGHT_TARGET_D = -557.0                 # the dam's mid-height (its foot -657, crest -457), drawn
SIGHT_EYE_D = 2.0                       # drawn metres over the lookout's ground
SIGHT_MARGIN = 300.0                    # m real (55 m drawn): the lookout's terrace under the line
SIGHT_HW = 1.0                          # px either side of the line, fading over the next SIGHT_FADE
SIGHT_FADE = 1.2
SIGHT_KEEP = 0.9                        # px round the lookout left as it is (its own ground)
CLEAR_MIN_D = 30.0                      # the request's check: the line clears the ground by 30 m drawn

HOLD = ['s4zvgepuru', 'skm4jjo2vl', 'slanding001']   # Theodiga, Qiblai, the Landing
BOX = (890, 1520, 965, 1612)            # the drainage window: Theodiga's arm to Lake Qiblai's west half


def real(hd):
    """drawn height (version c about Lake Erehwon) -> real metres"""
    return EREHWON + (hd - EREHWON) * SQK


def drawn(hr):
    return EREHWON + (hr - EREHWON) / SQK


def course(A, L_dir, Rpt, Bpt, Mpt, Wpt):
    """the Ālph's new course every 0.5 px: straight from the axis through the notch to the bend under the lookout (all on
    the line), then smoothed through the lower reach's middle into the lake's west end. Returns (pts, s px from the axis,
    the notch's s)."""
    up = np.array([A, Rpt, Bpt], float)
    lo = np.array(T32.G.chaikin([tuple(Bpt), tuple(Mpt), tuple(Wpt)], 3), float)
    pts = np.vstack([up, lo[1:]])
    seg = np.r_[0, np.cumsum(np.hypot(*np.diff(pts, axis=0).T))]
    t = np.linspace(0, seg[-1], max(2, int(seg[-1] / 0.5)))
    out = np.stack([np.interp(t, seg, pts[:, 0]), np.interp(t, seg, pts[:, 1])], 1)
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(out, axis=0).T))]
    return out, s, float(np.hypot(*(np.asarray(Rpt) - np.asarray(A))))


def profile(s, s_lip, s_end):
    """the bed (real m) at each course length s, from the drawn profile; strictly falling"""
    s_step3 = s_lip + FALLS_PX + 0.5 * (s_end - s_lip - FALLS_PX)
    xs = [0.0, REACH_PX, STEP1_AT - 0.4, STEP1_AT + 0.4, s_lip, s_lip + FALLS_PX, s_step3 - 0.4, s_step3 + 0.4, s_end - 0.6, s_end]
    hs = [DAM_FOOT_D, REACH_END_D, STEP1_D[0], STEP1_D[1], LIP_D, FALLS_D, STEP3_D[0], STEP3_D[1], MOUTH_D, drawn(QIBLAI_LAKE)]
    bed = np.interp(s, xs, [real(h) for h in hs])
    bed[-1] = QIBLAI_LAKE
    for k in range(1, len(bed)):
        bed[k] = min(bed[k], bed[k - 1] - 0.05)
    return bed, s_step3


def carve(En, pts, s, floor, A, a_dir, rng):
    """the gorge: a flat floor FW px either side, walls rising WALL a px (x 1 +- WALL_VAR, a smooth field); only lowers,
    and nothing upstream of the axis (the dam's face). Returns the floor mask."""
    sh = En.shape
    fwv = np.interp(s, [f[0] for f in FW], [f[1] for f in FW])
    wgv = np.interp(s, [f[0] for f in WALL], [f[1] for f in WALL])
    R = int(math.ceil(fwv.max() + 2600.0 / wgv.min())) + 2
    x0, x1 = int(pts[:, 0].min()) - R, int(pts[:, 0].max()) + R + 1
    y0, y1 = int(pts[:, 1].min()) - R, int(pts[:, 1].max()) + R + 1
    YY, XX = np.mgrid[y0:y1, x0:x1]
    C = np.stack([XX.ravel(), YY.ravel()], 1).astype(float)
    d, ix = cKDTree(pts).query(C)
    down = ((C - np.asarray(A)) @ np.asarray(a_dir)) >= 0.0            # downstream of the axis
    wall = nd.gaussian_filter(rng.standard_normal((y1 - y0, x1 - x0)), 2.0).ravel()
    wall = 1.0 + WALL_VAR * np.clip(wall / (wall.std() + 1e-9), -1, 1)
    over = np.maximum(d - fwv[ix], 0.0)
    val = floor[ix] + wgv[ix] * wall * over                        # a plain ramp: the X1 bake rounds it
    val = np.where(down, val, np.inf).reshape(y1 - y0, x1 - x0)
    En[y0:y1, x0:x1] = np.minimum(En[y0:y1, x0:x1], val)
    fl = np.zeros(sh, bool)
    fl[y0:y1, x0:x1] = ((d <= fwv[ix]) & down).reshape(y1 - y0, x1 - x0)
    return fl


def sightline(E, O, Dm, eye_d, target_d, n=600):
    """the drawn clearance (m) of the line from the lookout's eye to the dam's target height, sampled along it; the ground
    read bilinearly; returns (t, clearance drawn m, ground drawn m, line drawn m)"""
    t = np.linspace(0, 1, n)
    x = O[0] + (Dm[0] - O[0]) * t
    y = O[1] + (Dm[1] - O[1]) * t
    g = nd.map_coordinates(E.astype(float), [y, x], order=1, mode='nearest')
    eye = drawn(float(nd.map_coordinates(E.astype(float), [[O[1]], [O[0]]], order=1)[0])) + eye_d
    ln = eye + (target_d - eye) * t
    gd = drawn(g)
    return t, ln - gd, gd, ln


def clear_min(E, O, Dm, eye_d, target_d, lo=0.03, hi=0.97):
    t, c, _, _ = sightline(E, O, Dm, eye_d, target_d)
    m = (t >= lo) & (t <= hi)
    k = int(np.argmin(np.where(m, c, np.inf)))
    return float(c[k]), float(t[k])


def lookout_cut(En, O, Dm, eye_d, target_d, keep):
    """the terrace from the lookout to the bend: every cell near the line (SIGHT_HW, fading over SIGHT_FADE) cut to
    SIGHT_MARGIN under the line (real), from SIGHT_KEEP px off the lookout to where the gorge takes over; only lowers"""
    O, Dm = np.asarray(O, float), np.asarray(Dm, float)
    v = Dm - O
    Lv = float(np.hypot(*v))
    u = v / Lv
    eye_r = real(drawn(float(nd.map_coordinates(En.astype(float), [[O[1]], [O[0]]], order=1)[0])) + eye_d)
    tgt_r = real(target_d)
    x0, x1 = int(min(O[0], Dm[0])) - 4, int(max(O[0], Dm[0])) + 5
    y0, y1 = int(min(O[1], Dm[1])) - 4, int(max(O[1], Dm[1])) + 5
    n = 0
    for y in range(y0, y1):
        for x in range(x0, x1):
            p = np.array([x, y], float) - O
            a = float(p @ u)
            if a < SIGHT_KEEP or a > Lv * (1.0 - LOWER_BEND) + 2.0:
                continue
            off = abs(float(p[0] * u[1] - p[1] * u[0]))
            if off > SIGHT_HW + SIGHT_FADE:
                continue
            ln = eye_r + (tgt_r - eye_r) * a / Lv
            cap = ln - SIGHT_MARGIN + max(0.0, off - SIGHT_HW) / SIGHT_FADE * SIGHT_MARGIN * 1.5
            if (x, y) not in keep and En[y, x] > cap:
                En[y, x] = cap
                n += 1
    return n


def breach(En, W, box, changed, rep):
    """every closed hollow in the box whose bottom the edit moved is breached: the cells on its outflow path (the
    priority-flood's) cut to the running low"""
    tr = E51.drainage(En, W, box)
    x0, y0 = box[:2]
    F, H = tr.F, tr.H
    pit = (F - H) > 0.5
    lab, n = nd.label(pit, structure=np.ones((3, 3)))
    fixed = []
    for k in range(1, n + 1):
        m = lab == k
        jj, ii = np.nonzero(m)
        if not changed[jj + y0, ii + x0].any():
            continue
        j, i = jj[np.argmin(H[m])], ii[np.argmin(H[m])]
        path, _ = tr(i + x0, j + y0)
        low = float(En[path[0][1], path[0][0]])
        cut = 0.0
        for (x, y) in path[1:]:
            if W[y, x]:
                break
            if En[y, x] >= low:
                cut = max(cut, float(En[y, x]) - low + 0.05)
                En[y, x] = low - 0.05
            low = float(En[y, x])
        fixed.append({'at': [int(i + x0), int(j + y0)], 'depth_m': round(float(F[j, i] - H[j, i]), 1), 'cut_m': round(cut, 1)})
    rep['hollows_breached'] = fixed
    return len(fixed)


def hollows_in(E, W, box, mask):
    tr = E51.drainage(E, W, box)
    x0, y0 = box[:2]
    d = tr.F - tr.H
    sub = mask[y0:box[3], x0:box[2]]
    return int(((d > 0.5) & sub).sum()), float(d[sub].max()) if sub.any() else 0.0


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if D.get('edit_552'):
        sys.exit('edit_552 has run already (D["edit_552"] = %s)' % D['edit_552'])
    if not D.get('edit_551'):
        sys.exit('edit_552 needs edit 51 first')
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    W = W0 | whas0
    En = E0.copy()
    rng = np.random.default_rng(SEED)
    rep = {'edit': '5.1 edit 52: the Ālph\'s gorge below Theodiga\'s broken dam, seen from Qiblai (the owner, %s)' % DATE,
           'date': DATE, 'key': KEY}

    A = np.array(E51.drawn_to_px(*DAM_AXIS)); O = np.array(E51.drawn_to_px(*LAKESIDE))
    Rr = np.array(E51.drawn_to_px(*RIDGE)); Lw = np.array(E51.drawn_to_px(*LAKE_WEST))
    a_dir = (O - A) / np.hypot(*(O - A))
    Rpt = A + a_dir * float((Rr - A) @ a_dir)                    # the notch: the ridge mark's foot on the line
    Bpt = A + (O - A) * LOWER_BEND
    wet = np.argwhere(whas0[1588:1606, 925:960] & (np.abs(wlev0[1588:1606, 925:960] - QIBLAI_LAKE) < 1.0)) + (1588, 925)
    k = int(np.argmin(np.hypot(wet[:, 1] - Lw[0], wet[:, 0] - Lw[1])))
    Wpt = np.array([float(wet[k, 1]), float(wet[k, 0])])          # the lake's first wet cell nearest its west-end mark
    rep['marks_px'] = {'dam_axis': A.round(2).tolist(), 'lookout': O.round(2).tolist(), 'ridge': Rr.round(2).tolist(),
                       'notch_on_line': Rpt.round(2).tolist(), 'bend': Bpt.round(2).tolist(), 'lake_west_mark': Lw.round(2).tolist(),
                       'mouth': Wpt.tolist(), 'ridge_off_line_px': round(float(np.hypot(*(Rr - Rpt))), 2),
                       'drawn_per_px_along_line': round(float(np.hypot(*(np.subtract(LAKESIDE, DAM_AXIS)))) / float(np.hypot(*(O - A))), 1)}
    setts = P.settlements()
    keep = {c: float(E0[c[1], c[0]]) for c in held_of(setts)}
    assert len(keep) == 4 * len(HOLD), 'a held pin is missing'

    # before: the sightline
    before = {}
    for nm, tgt in (('mid', SIGHT_TARGET_D), ('crest', -457.0), ('foot30', DAM_FOOT_D + 30.0)):
        before[nm] = clear_min(E0, O, A, SIGHT_EYE_D, tgt)
    rep['sight_before_drawn_m'] = {k_: {'min_clear': round(v[0], 1), 'at_t': round(v[1], 3)} for k_, v in before.items()}

    pts, s, s_lip = course(A, a_dir, Rpt, Bpt, LOWER_MID, Wpt)
    bed, s_step3 = profile(s, s_lip, s[-1])
    floor = bed + INCISE
    floor[-1] = QIBLAI_LAKE
    fl = carve(En, pts, s, floor, A, a_dir, rng)
    En[W0 | whas0] = E0[W0 | whas0]                               # the lakes' cells untouched
    E51.channel(En, pts, bed)
    En[W0 | whas0] = E0[W0 | whas0]
    n_look = lookout_cut(En, O, A, SIGHT_EYE_D, SIGHT_TARGET_D, set(keep))
    rep['lookout_cells_cut'] = n_look
    for (x, y), h in keep.items():
        if abs(En[y, x] - h) > 0.5:
            rep.setdefault('held_restored', []).append([x, y, round(h - float(En[y, x]))])
            En[y, x] = h
    changed = np.abs(En - E0) > 0.5
    rep['hollows_made_before_breach'] = hollows_in(En, W, BOX, nd.binary_dilation(changed, iterations=2))
    rep['hollows_there_before'] = hollows_in(E0, W, BOX, nd.binary_dilation(changed, iterations=2))
    for _ in range(4):
        if not breach(En, W, BOX, changed, rep):
            break
        changed = np.abs(En - E0) > 0.5
    rep['hollows_after'] = hollows_in(En, W, BOX, nd.binary_dilation(changed, iterations=2))

    # the water: from Theodiga's arm and from the axis to the lake's west end, through the notch
    tr = E51.drainage(En, W, BOX)
    runs = {}
    for nm, src in (('theodiga', (907.2, 1535.5)), ('axis', tuple(pts[2])), ('notch', tuple(Rpt))):
        path, wet_ = tr(*src)
        end = path[-1]
        through = min(float(np.hypot(px_ - Rpt[0], py_ - Rpt[1])) for px_, py_ in path) if nm != 'notch' else 0.0
        runs[nm] = {'to': list(end), 'wet': wet_, 'km': round(E51.km(path), 1), 'notch_px': round(through, 2),
                    'mouth_px': round(float(np.hypot(end[0] - Wpt[0], end[1] - Wpt[1])), 2)}
        assert wet_ and runs[nm]['mouth_px'] < 3.0 and through < 1.6, '%s drains to %s (%s)' % (nm, end, runs[nm])
    old_path, old_wet = tr(925.5, 1570.0)
    runs['old_lower_course'] = {'from': [925.5, 1570.0], 'to': list(old_path[-1]), 'wet': old_wet}
    rep['drainage'] = runs

    # the sightline after
    after = {}
    for nm, tgt in (('mid', SIGHT_TARGET_D), ('crest', -457.0), ('foot30', DAM_FOOT_D + 30.0)):
        after[nm] = clear_min(En, O, A, SIGHT_EYE_D, tgt)
    rep['sight_after_drawn_m'] = {k_: {'min_clear': round(v[0], 1), 'at_t': round(v[1], 3)} for k_, v in after.items()}
    assert after['mid'][0] >= CLEAR_MIN_D, 'the line to the dam\'s mid-height clears by %.1f m drawn only' % after['mid'][0]

    # the reaches, read back on the cells along the course (drawn)
    yi = np.round(pts[:, 1]).astype(int); xi = np.round(pts[:, 0]).astype(int)
    on = lambda a, b: (s >= a) & (s <= b)
    g = drawn(En[yi, xi].astype(float))
    wl = lambda a, b, off: drawn(float(np.mean([max(En[int(round(p[1] + o * a_dir[0])), int(round(p[0] - o * a_dir[1]))],
                                                   En[int(round(p[1] - o * a_dir[0])), int(round(p[0] + o * a_dir[1]))])
                                               for p in pts[on(a, b)] for o in (off,)])))
    rep['reaches_drawn'] = {
        'dam_reach_floor': [round(float(g[on(0.5, REACH_PX)].min()), 1), round(float(g[on(0.5, REACH_PX)].max()), 1)],
        'dam_reach_walls_3px_mean': round(wl(0.5, REACH_PX, 3.0) - DAM_FOOT_D, 0),
        'dam_canyon_crest_width_drawn_m': round(2.0 * (FW[0][1] + (real(DAM_FOOT_D + 200.0) - real(DAM_FOOT_D)) / WALL[0][1]) *
                                                rep['marks_px']['drawn_per_px_along_line']),
        'notch_cut_on_line_m': round(float(drawn(E0[int(round(Rpt[1])), int(round(Rpt[0]))]) - g[np.searchsorted(s, s_lip)]), 0),
        'course_px': round(float(s[-1]), 1), 'course_km': round(float(s[-1]) * 2.0, 1), 'notch_s_px': round(s_lip, 1)}
    rep['steps_drawn'] = [{'at_px': round(a, 1), 'from': f, 'to': t_, 'fall_m': round(f - t_, 1), 'fall_real_m': round((f - t_) * SQK)}
                          for a, f, t_ in ((STEP1_AT, STEP1_D[0], STEP1_D[1]), (s_lip, LIP_D, FALLS_D),
                                           (s_step3, STEP3_D[0], STEP3_D[1]), (float(s[-1]), MOUTH_D, round(drawn(QIBLAI_LAKE), 1)))]

    # the records: the Ālph from the axis
    alph = next(r for r in D['rivers'] if r['id'] == 'r070')
    old = [list(p) for p in alph['px']]
    k0 = max(i for i, p in enumerate(old) if (np.asarray(p) - A) @ a_dir < -0.05)   # the last point upstream of the axis
    new_px, new_bed = E51.thin(pts, bed)
    alph['px'] = old[:k0 + 1] + new_px
    alph['bed_m'] = [float(b) for b in alph['bed_m'][:k0 + 1]] + new_bed
    for i in range(1, len(alph['bed_m'])):
        assert alph['bed_m'][i] < alph['bed_m'][i - 1], 'the Ālph\'s bed rises at %s' % alph['px'][i]
    q0 = float(alph['q_m3s'][k0])
    n_new = len(new_px)
    alph['q_m3s'] = alph['q_m3s'][:k0 + 1] + [round(q0 + (520.0 - q0) * min(1.0, (i + 1) / (0.7 * n_new)), 1) for i in range(n_new)]
    alph['length_km'] = round(float(alph['length_km']) + E51.km(alph['px']) - E51.km(old), 1)   # the record's own measure, moved
    alph['mouth_m'] = QIBLAI_LAKE
    alph['to'] = dict(alph['to'], at_px=list(Wpt))
    alph['note'] = (alph.get('note', '') + ' Edit 52 (5.1e52, %s; the owner: "the cascade should ideally be near the current / '
                    'original theodiga position but have distant sightline from qiblai"): below Theodiga\'s broken dam (its axis '
                    'at 912.5,1540.5) the Ālph runs a straight gorge south to the notch in the ridge over Qiblai\'s valley, falls '
                    '230 m there (Ālph\'s Falls, seen from Qiblai\'s lookout), bends under the lookout and enters Lake Qiblai at its '
                    'west end; its old lower course south-east of 918.5,1566 is a dry valley.' % DATE).strip()
    rep['alph'] = {'old_km': round(E51.km(old), 1), 'new_km': alph['length_km'], 'kept_points': k0 + 1, 'new_points': n_new,
                   'old_mouth': old[-1], 'new_mouth': list(Wpt), 'bed_axis_m': new_bed[0], 'bed_mouth_m': new_bed[-1]}

    rep['rivers_kept_downhill'] = [r for r in T32.rivers_downhill(D, E0, En, whas0) if r != 'r070']
    # Lake Erehwon and Lake Qiblai: their water and their cells as they were
    ere = whas0 & (np.abs(wlev0 - EREHWON) < 1.0)
    qib = whas0 & (np.abs(wlev0 - QIBLAI_LAKE) < 1.0)
    rep['lakes'] = {'erehwon_cells': int(ere.sum()), 'erehwon_moved': int((np.abs(En - E0) > 0.5)[nd.binary_dilation(ere, iterations=3)].sum()),
                    'qiblai_cells': int(qib.sum()), 'qiblai_moved': int((np.abs(En - E0) > 0.5)[qib].sum())}
    assert rep['lakes']['erehwon_moved'] == 0 and rep['lakes']['qiblai_moved'] == 0
    ch = np.abs(En - E0) > 0.5
    jj, ii = np.nonzero(ch)
    rep['cells_changed'] = int(ch.sum())
    rep['cells_raised'] = int((En > E0 + 0.5).sum())
    rep['changed_box_px'] = [int(ii.min()), int(jj.min()), int(ii.max()), int(jj.max())]
    rep['max_cut_m'] = round(float((E0 - En).max()))
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    if dry:
        if os.environ.get('EDIT52_DUMP'):
            np.savez(os.environ['EDIT52_DUMP'], E0=E0, En=En, W=W, pts=pts, s=s, bed=bed, O=O, A=A, Rpt=Rpt, Wpt=Wpt)
        return
    rep['reclimate'] = T32.finish(D, E0, En, W0.copy(), whas0, wlev0, whas0.copy(), wlev0.copy(), np.zeros(En.shape, bool),
                                  np.zeros(En.shape, bool), SEED)
    D['edit_552'] = KEY
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_552_alph_gorge.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


def held_of(setts):
    """the four cells round each held pin (edit 51's held_cells, on this edit's list)"""
    out = set()
    for s in setts:
        if s['id'] in HOLD:
            x, y = int(math.floor(s['px'])), int(math.floor(s['py']))
            out |= {(x + a, y + b) for a in (0, 1) for b in (0, 1)}
    return out


if __name__ == '__main__':
    main()
