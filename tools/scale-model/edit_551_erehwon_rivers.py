"""Scale model 5.1, edit 51 (2026-12-07, key 5.1e51): Lake Erehwon's rivers and inland villages; Thalaba's river joined.

The owner, 2026-12-07, in the xs01 session (relayed by the coordinator): "I want to add a couple more rivers with realistic
erosion. We'll also have e a few inland villages of 750-1k plus 2 associated hamlets each. Also, look at Thalaba's river -
it looks disconnected and I doubt it's taking the most direct path to the lake". The marks were made on xs01's drawn map (the
k30L95k4 world, openworld/xanadu-sphere/tools/world_map.py); each is taken to model px by inverting world_map's forward map,
which reads the pins exactly (Solt Sitrim's end, drawn -239903,-72587, is px 828.72,1461.59; the model's 828.7,1461.6).

1. **Thalaba's river.** Solt Sitrim, fed by Red Drai, Keb Drai and Airã Sitrim by Thalaba, ran west from their confluence
   (838.7,1457.6) and stopped 5.7 km short of Qol Sitrim's head; Swit Sitrim's springs (842,1477) stood 22 km south, cut off.
   The land falls the whole way south from the confluence (1,830 m) to Swit Sitrim's head (130 m), but the 837 column
   beside the direct line stands about 40 m lower at rows 1463-1467, so the water went west. Solt Sitrim now turns south
   down the 838 column and the valley already falling south-east into Swit Sitrim's ravine (40.8 km): a channel cut 10 m,
   deepened where the drainage still left it (the priority-flood check: up to 60 m more) until the confluence's water
   reaches Pher's cove; its cells lowered 91 m at most. Solt Sitrim ends at Swit Sitrim's head (to: r_pher_swit), Swit
   Sitrim takes its whole flow to Pher's cove; the old west reach (22.5 km) is a dry valley. Thalaba's and Pher's cells are held.
2. **Phish-Markit's river** (to be named). From the owner's mark west of the lake (766,1506) the land's own drainage
   (priority-flood) to the lake at Phish-Markit (814,1497), smoothed; its bed the running low of the land less an incision
   growing downstream (8-45 m), in a U-valley. It crosses three closed hollows; the river breached each: it filled it to its
   spill, cut the spill down, and left a small lake at the outlet's bed, silted 12 m deep over the old floor. The largest is
   the 628 m pit at 793-800,1499-1503 by the first village (floor -507 m, on no record): the owner's lake or marsh.
3. **Three inland villages** of about 900, each with two hamlets on core/hamlet's rules (at most 500, each sited on the
   resource it works): one on low ground by the water (farming, or fishing on a shore), one on the upland (ranching). The
   hamlets stand 4-8 km from their village, on dry ground of at most 8 % a cell, 6 km or more from any pin. A village whose
   mark is steeper than that takes the gentlest dry cell within one cell. V3's mark is on the scarp over the lake (100 m
   a km): the owner chose the plateau rim, the plateau's nearest cell at 1,600-1,720 m and 4 % or less.
   Names are the owner's to give: each pin is "(to be named)".
4. **Qori's river** (the owner: "Natural mouth"): from the owner's mark down its own drainage to the lake 18 km west of
   Qori (823,1500), cut 6-30 m; no gorge. **Erehwon's stream** (the owner: "Short stream to Erehwon"): from the high ground
   behind the city (836,1512, 547 m) to the lake beside it, 14 km; the owner's mark south-east of the city drains away
   from the lake, so no river is drawn from it. Every new river's catchment and flow come from the drainage (the cells
   that reach its mouth, the rain on its course, 30 % run off).

    python tools/scale-model/edit_551_erehwon_rivers.py [--dry]

Refuses to run twice (D['edit_551']) or without edit 50 (D['edit_550']).
"""
import heapq
import json
import math
import os
import sys
import numpy as np
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, 'history')]
import smodel.page as P  # noqa: E402
import edit_532_sw_wall_trigemini as T32  # noqa: E402

KEY = '5.1e51'
DATE = '2026-12-07'
SRC = os.path.join(HERE, 'model', 'src')
LAKE = -520.0
SEED = 55101

# 1. Thalaba's river
SOLT, SWIT = 'r442', 'r_pher_swit'
CONFLUENCE = (838.7, 1457.6)                 # Red Drai's join on Solt Sitrim
SWIT_HEAD = (842.0, 1477.0)
# the course: down the 838 column (it falls the whole way, but for a 3 m step at row 1464), then the valley that already
# falls south-east (839,1469; 840,1470-1472) into Swit Sitrim's ravine (841-842, 1473-1477). The 837 column beside it stands
# about 40 m lower at rows 1463-1467, so the channel is cut until the confluence's water reaches Pher's cove (the drainage
# proves it), from SOLT_CUT in steps of SOLT_STEP to at most SOLT_MAX
SOLT_WAY = [CONFLUENCE, (838.3, 1459.0), (838.0, 1461.0), (838.0, 1463.0), (838.0, 1465.0), (838.0, 1467.0), (838.7, 1468.3),
            (839.5, 1469.3), (840.0, 1470.5), (840.2, 1472.0), (841.0, 1473.2), (841.7, 1474.3), (842.0, 1475.5), SWIT_HEAD]
SOLT_CUT = (10.0, 10.0)                      # the channel's incision (m) at its head and at Swit Sitrim's springs (the first try)
SOLT_STEP, SOLT_MAX = 10.0, 90.0
SWIT_MOUTH = (842.25, 1489.55)
# 2. Phish-Markit's river
PM_SOURCE, PM_MOUTH = (766.0, 1506.0), (814.0, 1497.0)
PM_CUT = (8.0, 45.0)                         # incision (m): springs, then the lower river
HOLLOW_MIN = 20.0                            # a hollow on Phish-Markit's course deeper than this under its spill holds water
HOLLOW_SILT = 12.0                           # the breached hollow's lake: its floor silted to this under the outlet
# 4. the owner's choices (2026-12-07, relayed by the coordinator)
QORI = 'natural'                             # "Natural mouth": the mark's own drainage to the lake 18 km west of Qori, no gorge
QORI_MARK = (-243000.0, -64500.0)            # drawn metres
QORI_MOUTH = (823.0, 1500.0)
QORI_CUT = (6.0, 30.0)
EREHWON = 'stream'                           # "Short stream to Erehwon": from the rim behind the city, 8-15 km; no river from the mark
EREHWON_SOURCE = (836.0, 1512.0)             # the high ground south-west of the city, 547 m; drains to the lake beside it
EREHWON_TOWN = (841.0, 1507.9)
EREHWON_CUT = (4.0, 15.0)
RUNOFF = 0.3                                 # the share of the rain a river carries off (q at the mouth from catchment x rain)

# 3. the villages: (key, owner's drawn mark, the drawn metres)
VILLAGES = [('v1', 'west of Phish-Mārkit', (-244000.0, -66600.0), 1),
            ('v2', 'south of Erehwon', (-234800.0, -63700.0), 1),
            ('v3', 'east of Ālph-Hēd', (-230800.0, -67200.0), 'rim')]   # the last: how far (cells) a steep mark may move,
# or 'rim': V3's mark is on the scarp face over the lake (100 m a km); the owner chose "Plateau rim": the plateau's cell
# nearest the mark of RIM_GROUND and no steeper than RIM_SLOPE
RIM_GROUND, RIM_SLOPE, RIM_REACH = (1600.0, 1720.0), 80.0, 6
VILLAGE_POP = 900
HAMLET_RING = (2.0, 4.0)                     # cells (4-8 km) from the village
HAMLET_SLOPE = 160.0                         # m over a cell (8 %)
PIN_GAP = 3                     # cells (6 km) between a new pin and any other
POLITY = 'Xanadu Sultanate'
HOLD = ['shvo49k0y2', 'spher0north1', 's57bkv9741', 'sgretail0001', 'soldthalaba1']   # Thalaba, Phēr, Erehwon, Grēt-Āil, Ōld-Thalaba


def drawn_to_px(dx, dz):
    """xs01's drawn metres -> model px (world_map's forward map inverted by Newton)."""
    sys.path.insert(0, os.path.normpath(os.path.join(HERE, '..', '..', 'openworld', 'xanadu-sphere', 'tools')))
    import world_map as WM
    W = WM.build()
    fwd = lambda x, z: tuple(float(v) for v in W.forward(np.array([x]), np.array([z]))[:, 0])
    ax, az = WM.anchor_point(WM.load_towns())
    x, z = ax + (dx - ax) * WM.K, az + (dz - az) * WM.K
    for _ in range(80):
        fx, fz = fwd(x, z)
        if abs(fx - dx) + abs(fz - dz) < 1e-3:
            break
        a, b = fwd(x + 5, z); c, d = fwd(x, z + 5)
        s = np.linalg.solve(np.array([[(a - fx) / 5, (c - fx) / 5], [(b - fz) / 5, (d - fz) / 5]]), [dx - fx, dz - fz])
        x += s[0]; z += s[1]
    return 960 + x / 2000.0, 1540 + z / 2000.0


def slope(E, x, y):
    return max(abs(float(E[y, x] - E[y + a, x + b])) for a in (-1, 0, 1) for b in (-1, 0, 1))


def drainage(E, W, box):
    """Priority-flood over box (x0, y0, x1, y1): water and the box's edge are outlets. Returns (filled, downstream index)."""
    x0, y0, x1, y1 = box
    H = E[y0:y1, x0:x1].astype(float); Wb = W[y0:y1, x0:x1]
    h, w = H.shape
    F = np.full_like(H, np.inf); dn = -np.ones((h, w, 2), int); done = np.zeros((h, w), bool); pq = []
    for j in range(h):
        for i in range(w):
            if Wb[j, i] or j in (0, h - 1) or i in (0, w - 1):
                F[j, i] = H[j, i]; heapq.heappush(pq, (H[j, i], j, i))
    while pq:
        f, j, i = heapq.heappop(pq)
        if done[j, i]:
            continue
        done[j, i] = True
        for dj in (-1, 0, 1):
            for di in (-1, 0, 1):
                a, b = j + dj, i + di
                if (dj or di) and 0 <= a < h and 0 <= b < w and not done[a, b] and F[a, b] == np.inf:
                    F[a, b] = max(H[a, b], f + 1e-3); dn[a, b] = (j, i); heapq.heappush(pq, (F[a, b], a, b))
    acc = np.ones((h, w))                      # cells draining through each (itself included)
    for k in np.argsort(-F, axis=None, kind='stable'):
        j, i = divmod(int(k), w)
        if dn[j, i, 0] >= 0:
            acc[dn[j, i, 0], dn[j, i, 1]] += acc[j, i]

    def trace(x, y):
        j, i = int(round(y)) - y0, int(round(x)) - x0
        path = [(i + x0, j + y0)]
        while not (Wb[j, i] or j in (0, h - 1) or i in (0, w - 1)):
            j, i = dn[j, i]
            path.append((int(i + x0), int(j + y0)))
        return path, bool(Wb[j, i])
    trace.F, trace.H, trace.acc, trace.box = F, H, acc, box
    return trace


def smooth_course(cells, a, b):
    """A drainage path of cells as a course every 0.5 px: Chaikin x3 and a 5-point mean, the ends kept."""
    pts = [tuple(a)] + [(float(x), float(y)) for x, y in cells[1:-1]] + [tuple(b)]
    pts = np.array(T32.G.chaikin(pts, 3), float)
    if len(pts) > 6:
        sm = np.stack([nd.uniform_filter1d(pts[:, k], 5, mode='nearest') for k in (0, 1)], 1)
        sm[0], sm[-1] = pts[0], pts[-1]
        pts = sm
    seg = np.r_[0, np.cumsum(np.hypot(*np.diff(pts, axis=0).T))]
    t = np.linspace(0, seg[-1], max(2, int(seg[-1] / 0.5)))
    return np.stack([np.interp(t, seg, pts[:, 0]), np.interp(t, seg, pts[:, 1])], 1)


def bed_of(E, pts, cut, mouth_m=None):
    """The bed along a course: the running low of the land, less an incision growing from cut[0] to cut[1], never under
    the lake until the mouth; strictly downhill."""
    land = nd.map_coordinates(E.astype(float), [pts[:, 1], pts[:, 0]], order=1, mode='nearest')   # read between the cells
    lo = np.minimum.accumulate(land)
    t = np.linspace(0, 1, len(pts))
    bed = lo - (cut[0] + (cut[1] - cut[0]) * t)
    bed = np.maximum(bed, LAKE + 1.0)
    if mouth_m is not None:
        bed[-1] = mouth_m
    for k in range(1, len(bed)):
        if bed[k] >= bed[k - 1]:
            bed[k] = bed[k - 1] - 0.05
    return bed


def channel(En, pts, bed):
    """The bed in the course's own cells: valley() floors only the course points, and a cell's centre lies up to half a
    cell off them, so its rise lifts the cell by tens to hundreds of metres. The rounded cells of a course drawn every
    half cell are 8-connected, so the water can follow them."""
    yi = np.round(pts[:, 1]).astype(int); xi = np.round(pts[:, 0]).astype(int)
    near = {}                                   # each cell takes the bed of the course point nearest its centre
    for k in range(len(pts)):
        d = math.hypot(pts[k, 0] - xi[k], pts[k, 1] - yi[k])
        if (yi[k], xi[k]) not in near or d < near[(yi[k], xi[k])][0]:
            near[(yi[k], xi[k])] = (d, k)
    for (y, x), (_, k) in near.items():
        En[y, x] = min(En[y, x], bed[k])


def km(pts):
    return float(np.sum(np.hypot(*np.diff(np.asarray(pts, float), axis=0).T))) * 2.0


def thin(pts, bed, step=4):
    """The record's px and bed_m: every step-th point of the course, the ends kept."""
    ix = list(range(0, len(pts), step))
    if ix[-1] != len(pts) - 1:
        ix.append(len(pts) - 1)
    return [[round(float(pts[i, 0]), 2), round(float(pts[i, 1]), 2)] for i in ix], [round(float(bed[i]), 1) for i in ix]


def held_cells(setts):
    out = set()
    for s in setts:
        if s['id'] in HOLD:
            x, y = int(math.floor(s['px'])), int(math.floor(s['py']))
            out |= {(x + a, y + b) for a in (0, 1) for b in (0, 1)}
    return out


def thalaba(D, E0, En, W, rng, rep):
    """Solt Sitrim turned south at the confluence into Swit Sitrim's ravine."""
    pts = smooth_course(SOLT_WAY, CONFLUENCE, SWIT_HEAD)
    base = En.copy()
    extra = np.zeros(len(pts))                 # the cut added where the water left the course, point by point
    for it in range(60):
        trial = base.copy()
        bed = bed_of(base, pts, SOLT_CUT) - extra
        for k in range(1, len(bed)):
            bed[k] = min(bed[k], bed[k - 1] - 0.05)
        T32.valley(base, trial, pts, None, None, None, 0.7, np.random.default_rng(SEED + 1), rise=500.0, floor_arr=bed, breathe=0.25)
        channel(trial, pts, bed)
        path, wet = drainage(trial, W, (815, 1440, 870, 1500))(*CONFLUENCE)
        if wet and math.hypot(path[-1][0] - SWIT_MOUTH[0], path[-1][1] - SWIT_MOUTH[1]) < 2.5:
            break
        # the first cell of the drainage more than a cell off the course: deepen the course nearest it (2 km either way)
        dist = [float(np.min(np.hypot(pts[:, 0] - x, pts[:, 1] - y))) for x, y in path]
        off = next(i for i, d in enumerate(dist) if d > 1.0)
        x, y = path[max(off - 1, 0)]
        k0 = int(np.argmin(np.hypot(pts[:, 0] - x, pts[:, 1] - y)))
        extra[max(0, k0 - 4):k0 + 5] += SOLT_STEP
        assert extra.max() <= SOLT_MAX, 'the confluence still drains to %s (%.0f m added at %s)' % (path[-1], extra.max(), (x, y))
    else:
        raise AssertionError('no capture after 60 rounds')
    En[:] = trial
    rep['thalaba_extra_cut_m'] = {'max': float(extra.max()), 'points': int((extra > 0).sum()), 'rounds': it + 1}
    solt = next(r for r in D['rivers'] if r['id'] == SOLT)
    swit = next(r for r in D['rivers'] if r['id'] == SWIT)
    old = [list(p) for p in solt['px']]
    k = int(np.argmin([math.hypot(p[0] - CONFLUENCE[0], p[1] - CONFLUENCE[1]) for p in old]))
    assert math.hypot(old[k][0] - CONFLUENCE[0], old[k][1] - CONFLUENCE[1]) < 1.5, 'Solt Sitrim has no point at the confluence'
    lost = old[k + 1:]
    for r in D['rivers']:                     # no other water joins the reach that goes dry
        to = r.get('to') or {}
        if to.get('river') == SOLT and r['id'] != SOLT:
            ax, ay = to['at_px']
            assert min(math.hypot(ax - p[0], ay - p[1]) for p in old[:k + 1]) < 1.6, '%s joins the old west reach' % r['id']
    new_px, new_bed = thin(pts, bed)
    solt['px'] = old[:k] + new_px
    solt['length_km'] = round(km(solt['px']), 1)
    solt['to'] = {'river': SWIT, 'name': swit['name'], 'at_px': list(SWIT_HEAD)}
    solt['note'] = (solt.get('note', '') + ' Edit 51 (5.1e51, %s; the owner: "look at Thalaba\'s river - it looks disconnected '
                    'and I doubt it\'s taking the most direct path to the lake"): from Red Drāi\'s confluence it turns south through '
                    'the saddle west of Thalaba into Swīt Sitrīm\'s ravine (it ran west and stopped 5.7 km short of Qol Sitrīm\'s head); '
                    'its old west reach is a dry valley.' % DATE).strip()
    q_add = float(solt.get('q_mouth_m3s') or 0.0)
    c_add = float(solt.get('catchment_km2') or 0.0)
    swit['q_mouth_m3s'] = round(float(swit.get('q_mouth_m3s') or 0.0) + q_add, 1)
    if swit.get('q_m3s'):
        swit['q_m3s'] = [round(q + q_add, 1) for q in swit['q_m3s']]
    swit['catchment_km2'] = round(float(swit.get('catchment_km2') or 0.0) + c_add)
    swit['order'] = max(int(swit.get('order') or 0), int(solt.get('order') or 0))
    if swit.get('bed_m'):                     # its head takes Solt's bed where they join (the channel cut it there)
        swit['bed_m'][0] = round(min(float(swit['bed_m'][0]), float(bed[-1])), 1)
        assert swit['bed_m'][0] > swit['bed_m'][1]
    swit['width_m'] = max(int(swit.get('width_m') or 0), 25)
    swit['depth_m'] = max(float(swit.get('depth_m') or 0.0), 1.2)
    swit['note'] = swit.get('note', '') + (' Since edit 51 (5.1e51, %s) it carries Solt Sitrīm, which joins it at its springs: '
                                           'the waters of Red Drāi, Keb Drāi and Āirã Sitrīm reach the lake at Phēr\'s cove.' % DATE)
    rep['thalaba'] = {'course_km': round(km(pts), 1), 'solt_km_old': round(km(old), 1), 'solt_km_new': solt['length_km'],
                      'dry_reach_km': round(km(old[k:]), 1), 'bed_head_m': round(float(bed[0])), 'bed_end_m': round(float(bed[-1])),
                      'max_cut_m': round(float(np.max((E0 - En)[np.round(pts[:, 1]).astype(int), np.round(pts[:, 0]).astype(int)]))),
                      'swit_q_m3s': swit['q_mouth_m3s'], 'lost_points': len(lost)}
    return pts


def natural_river(D, En, W, rng, rep, key, rid, name, source, mouth, mouth_tol, box, cut, hw, rise, hollows_ok, settlements, note):
    """A river down the land's own drainage from source to the lake near mouth: the path smoothed, the bed the running low
    less an incision, a U-valley and its channel. A hollow the course crosses deeper than HOLLOW_MIN (only where hollows_ok)
    is breached: the river filled it to its spill and cut the spill down, so it holds a shallow lake at the outlet's bed,
    silted to HOLLOW_SILT under it, its old floor buried; the lake's cells are returned. Returns (pts, lake mask, lake levels)."""
    trace = drainage(En, W, box)
    cells, wet = trace(*source)
    assert wet and math.hypot(cells[-1][0] - mouth[0], cells[-1][1] - mouth[1]) < mouth_tol, \
        '%s: the source drains to %s, not to the lake at %s' % (key, cells[-1], mouth)
    x0, y0 = box[:2]
    F, H = trace.F, trace.H
    lab, _ = nd.label((F - H) > 0.5, structure=np.ones((3, 3)))
    surf = En.copy()
    hollows = []
    for k in sorted({int(lab[y - y0, x - x0]) for x, y in cells if lab[y - y0, x - x0]}):
        m = lab == k
        spill = float(F[m].max()); depth = spill - float(H[m].min())
        if depth < HOLLOW_MIN:
            continue
        assert hollows_ok, '%s crosses a hollow %.0f m deep at %s' % (key, depth, np.argwhere(m)[0][::-1] + (x0, y0))
        full = np.zeros(En.shape, bool)
        full[y0:y0 + m.shape[0], x0:x0 + m.shape[1]] = m
        surf[full] = np.maximum(surf[full], spill)
        hollows.append((full, spill, depth))
    pts = smooth_course(cells, source, cells[-1])
    bed = bed_of(surf, pts, cut, mouth_m=LAKE)
    yi = np.round(pts[:, 1]).astype(int); xi = np.round(pts[:, 0]).astype(int)
    before = En.copy()
    En[:] = surf
    T32.valley(surf, En, pts, None, None, None, hw, rng, rise=rise, floor_arr=bed, breathe=0.3)
    channel(En, pts, bed)
    lake = np.zeros(En.shape, bool); lev = np.zeros(En.shape)
    hrep = []
    for full, spill, depth in hollows:
        inside = np.flatnonzero(full[yi, xi])
        out = int(inside.max()) + 1                      # the first point past the hollow: its outlet
        L = float(bed[out])
        lk = full & (before < L - 1.0)
        assert lk.any()
        En[lk] = L - HOLLOW_SILT
        En[full & ~lk] = np.minimum(En[full & ~lk], before[full & ~lk])     # its rim cells lowered by the carve only, never raised
        lake |= lk; lev[lk] = L
        hrep.append({'cells': int(full.sum()), 'spill_m': round(spill), 'depth_m': round(depth), 'floor_was_m': round(float(before[full].min())),
                     'outlet_cut_m': round(spill - L), 'lake_m': round(L), 'lake_cells': int(lk.sum()), 'lake_floor_m': round(L - HOLLOW_SILT),
                     'at': np.argwhere(lk)[0][::-1].tolist()})
    land = ~W[yi, xi] & ~lake[yi, xi]
    cut_m = float(np.max((before[yi, xi] - En[yi, xi])[land]))      # how far the course's own cells were lowered
    j, i = cells[-2][1] - y0, cells[-2][0] - x0                  # the last land cell: the catchment above the mouth
    catch = float(trace.acc[j, i]) * 4.0
    rain = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
    rain_m = float(np.mean(rain[yi, xi])) / 1000.0
    q_mouth = round(catch * 1e6 * rain_m * RUNOFF / 3.156e7, 1)
    px, beds = thin(pts, bed)
    n = len(px)
    q = [round(min(q_mouth, 0.2 + (q_mouth - 0.2) * (i_ / (n - 1)) ** 1.3), 1) for i_ in range(n)]
    width = int(max(6, min(40, round(3.0 * q_mouth ** 0.5 * 2.5))))
    R = {'id': rid, 'name': name, 'kind': 'river' if q_mouth >= 3 else 'stream', 'perennial': True, 'order': 1,
         'length_km': round(km(pts), 1), 'catchment_km2': round(catch), 'q_mouth_m3s': q_mouth, 'source_m': beds[0], 'mouth_m': LAKE,
         'region': 'Vale of Xanadu', 'to': {'lake_m': LAKE, 'at_px': px[-1]}, 'settlements': settlements,
         'px': px, 'bed_m': beds, 'q_m3s': q, 'width_m': width, 'depth_m': round(0.4 + 0.12 * q_mouth ** 0.5 * 2.5, 1),
         'note': note % DATE}
    D['rivers'].append(R)
    rep[key] = {'id': rid, 'km': R['length_km'], 'source_m': R['source_m'], 'mouth': px[-1], 'points': n, 'max_cut_m': round(cut_m),
                'catchment_km2': R['catchment_km2'], 'q_mouth_m3s': q_mouth, 'width_m': width}
    if hrep:
        rep[key]['hollows'] = hrep
    return pts, lake, lev


def hamlet_sites(E, W, v, taken, rivers_mask, climate):
    """Two hamlets for village v: the low one by the water, the upland one; each on dry ground of at most 8 % a cell,
    4-8 km from the village, 4 km from every pin."""
    vx, vy = v
    cand = []
    for y in range(int(vy) - 5, int(vy) + 6):
        for x in range(int(vx) - 5, int(vx) + 6):
            d = math.hypot(x - vx, y - vy)
            if not (HAMLET_RING[0] <= d <= HAMLET_RING[1]) or W[y, x]:
                continue
            if slope(E, x, y) > HAMLET_SLOPE:
                continue
            if any(math.hypot(x - a, y - b) < PIN_GAP for a, b in taken):
                continue
            wd = float(np.min(np.hypot(*(np.argwhere(rivers_mask[y - 6:y + 7, x - 6:x + 7] | W[y - 6:y + 7, x - 6:x + 7]) - 6).T))
                       ) if (rivers_mask[y - 6:y + 7, x - 6:x + 7] | W[y - 6:y + 7, x - 6:x + 7]).any() else 9.0
            cand.append((x, y, float(E[y, x]), slope(E, x, y), wd, bool(W[y - 1:y + 2, x - 1:x + 2].any())))
    assert len(cand) >= 2, 'no hamlet ground round %s' % (v,)
    low = min(cand, key=lambda c: (c[4] + c[3] / 100.0 + (c[2] - E[int(vy), int(vx)]) / 400.0, c[0], c[1]))
    up_c = [c for c in cand if math.hypot(c[0] - low[0], c[1] - low[1]) >= 3.0]
    up = min(up_c, key=lambda c: (-(c[2] - E[int(vy), int(vx)]) / 250.0 + c[3] / 100.0, c[0], c[1]))
    lf = 'fishing' if low[5] else ('farming' if climate[0] in 'CD' else 'farming (irrigated)')
    return [(low, lf), (up, 'ranching')]


def villages(D, E, W, rivers_mask, rep):
    setts = P.settlements()
    taken = [(s['px'], s['py']) for s in setts]
    cl = D['climate']['classes']
    craster = P.raster(D, 'c')[..., 0]
    out = []
    for key, where, (dx, dz), rad in VILLAGES:
        mx, my = drawn_to_px(dx, dz)
        cx, cy = int(round(mx)), int(round(my))
        if rad == 'rim':
            best = min(((x, y) for y in range(cy - RIM_REACH, cy + RIM_REACH + 1) for x in range(cx - RIM_REACH, cx + RIM_REACH + 1)
                        if not W[y, x] and RIM_GROUND[0] <= E[y, x] <= RIM_GROUND[1] and slope(E, x, y) <= RIM_SLOPE),
                       key=lambda c: (math.hypot(c[0] - mx, c[1] - my), c[0], c[1]))
        else:
            best = min(((x, y) for y in range(cy - rad, cy + rad + 1) for x in range(cx - rad, cx + rad + 1) if not W[y, x]),
                       key=lambda c: (slope(E, *c), math.hypot(c[0] - mx, c[1] - my)))
            if slope(E, cx, cy) <= HAMLET_SLOPE or W[cy, cx]:
                best = (cx, cy) if not W[cy, cx] else best
        x, y = best
        assert not W[y, x]
        code = cl[int(craster[y, x])]['code']
        taken.append((x, y))
        rec = {'key': key, 'where': where, 'mark_px': [round(mx, 2), round(my, 2)], 'px': [x, y], 'ground_m': round(float(E[y, x])),
               'slope_pct': round(slope(E, x, y) / 20.0, 1), 'climate': code,
               'km_from_mark': round(math.hypot(x - mx, y - my) * 2.0, 1), 'hamlets': []}
        for (hx, hy, hh, hs, hw, hl), focus in hamlet_sites(E, W, (x, y), taken, rivers_mask, code):
            taken.append((hx, hy))
            rec['hamlets'].append({'px': [hx, hy], 'ground_m': round(hh), 'slope_pct': round(hs / 20.0, 1), 'focus': focus,
                                   'km_from_village': round(math.hypot(hx - x, hy - y) * 2.0, 1)})
        out.append(rec)
    rep['villages'] = out
    return out


def pins(V, dry):
    """The nine pins: defSetts and SETT_ADDED['5.1e51']."""
    recs = []
    stamp = DATE + 'T00:00:00.000Z'
    for k, v in enumerate(V, 1):
        vid = 'se51vill%03d' % k
        recs.append({'id': vid, 'name': 'Inland village %s (to be named)' % v['where'], 'type': 'village', 'px': v['px'][0],
                     'py': v['px'][1], 'polity': POLITY, 'createdAt': stamp,
                     'notes': ('~%d people (the owner, %s: "a few inland villages of 750-1k plus 2 associated hamlets each"; marked on '
                               'xs01\'s drawn map). %s, %d m, %s. Its two hamlets: %s. Scale model edit 51 (5.1e51).'
                               % (VILLAGE_POP, DATE, v['where'], v['ground_m'], v['climate'],
                                  '; '.join('%s at %d,%d' % (h['focus'], h['px'][0], h['px'][1]) for h in v['hamlets'])))})
        for j, h in enumerate(v['hamlets'], 1):
            recs.append({'id': 'se51h%03d%d' % (k, j), 'name': '%s hamlet of the village %s (to be named)' % (h['focus'].split(' ')[0].capitalize(), v['where']),
                         'type': 'village', 'px': h['px'][0], 'py': h['px'][1], 'polity': POLITY, 'createdAt': stamp,
                         'notes': ('A %s hamlet of at most 500 (core/hamlet), %.1f km from its village (%s); %d m. Scale model edit 51 (5.1e51, %s).'
                                   % (h['focus'], h['km_from_village'], vid, h['ground_m'], DATE))})
    fs = os.path.join(SRC, '60-settlements.js')
    st = open(fs, encoding='utf-8', newline='').read()
    assert "'%s':" % KEY not in st, 'edit 51 has run already (60-settlements.js)'
    a = st.index('const defSetts = [')
    b = st.index('];\n', a)
    body = ', '.join(json.dumps(r, ensure_ascii=False) for r in recs)
    st = st[:b] + ', ' + body + st[b:]
    head = 'const SETT_ADDED={\n'
    k = st.index(head) + len(head)
    st = st[:k] + "    '%s':%s,\n" % (KEY, json.dumps(recs, ensure_ascii=False)) + st[k:]
    if not dry:
        open(fs, 'w', encoding='utf-8', newline='').write(st)
    return recs


def RIVERS():
    """(key, id, name, source, mouth, mouth tolerance, box, cut, valley half-width, rise, hollows ok, settlements, note)."""
    out = [('phish', 'r_e51_phish', "Phish-Mārkit's river (to be named)", PM_SOURCE, PM_MOUTH, 2.5, (730, 1460, 860, 1540), PM_CUT,
            0.9, 650.0, True, ['Phish-Mārkit'],
            'Added by edit 51 (5.1e51, %s; the owner: "a couple more rivers with realistic erosion", drawn from Phish-Mārkit west '
            'and south): from the uplands west of the lake down the land\'s own drainage to the lake at Phish-Mārkit, in a valley '
            'cut 8-45 m under its old floor. On the way it breached the hollow at 793-800,1499-1503 (floor -507 m, spill 112 m): '
            'the river filled it, cut its spill down and left a small lake there, silted shallow, with marshy margins.')]
    if QORI == 'natural':
        out.append(('qori', 'r_e51_qori', "Qorī's river (to be named)", tuple(round(v, 2) for v in drawn_to_px(*QORI_MARK)), QORI_MOUTH,
                    2.5, (760, 1460, 880, 1560), QORI_CUT, 0.8, 600.0, False, [],
                    'Added by edit 51 (5.1e51, %s; the owner chose its "natural mouth"): from the owner\'s mark south-west of the lake '
                    'down the land\'s own drainage to the lake about 18 km west of Qorī, in a valley cut 6-30 m under its old floor; '
                    'no gorge to the town.'))
    if EREHWON == 'stream':
        out.append(('erehwon', 'r_e51_erehwon', "Erehwon's stream (to be named)", EREHWON_SOURCE, EREHWON_TOWN, 2.0,
                    (800, 1480, 900, 1560), EREHWON_CUT, 0.6, 450.0, False, ['Erehwon'],
                    'Added by edit 51 (5.1e51, %s; the owner: "Short stream to Erehwon"): from the high ground behind the city '
                    'down to the lake beside it, in a ravine cut 4-15 m under its old floor. The owner\'s mark south-east of the '
                    'city drains away from the lake, so no river was drawn from it.'))
    return out


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    if D.get('edit_551'):
        sys.exit('edit_551 has run already (D["edit_551"] = %s)' % D['edit_551'])
    if not D.get('edit_550'):
        sys.exit('edit_551 needs edit 50 first')
    E0, W0 = P.heights(D)
    whas0, wlev0 = P.water_levels(D)
    W = W0 | whas0
    En = E0.copy()
    rng = np.random.default_rng(SEED)
    rep = {'edit': '5.1 edit 51: Lake Erehwon\'s rivers and inland villages; Thalaba\'s river joined (the owner, %s)' % DATE,
           'date': DATE, 'key': KEY, 'qori': QORI, 'erehwon': EREHWON}
    setts = P.settlements()
    held = held_cells(setts)
    keep = {c: float(E0[c[1], c[0]]) for c in held}
    t_pts = thalaba(D, E0, En, W, rng, rep)
    whas, wlev, W1 = whas0.copy(), wlev0.copy(), W0.copy()
    courses = {}
    for key, rid, name, src, mouth, tol, box, cut, hw, rise, ok, setts_, note in RIVERS():
        pts, lake, lev = natural_river(D, En, W, rng, rep, key, rid, name, src, mouth, tol, box, cut, hw, rise, ok, setts_, note)
        whas |= lake; wlev[lake] = lev[lake]; W1 |= lake; W |= lake
        courses[key] = pts
    for (x, y), h in keep.items():
        if En[y, x] < h - 0.5:
            rep.setdefault('held_restored', []).append([x, y, round(h - float(En[y, x]))])
            En[y, x] = h
    rmask = np.zeros(E0.shape, bool)
    for r in D['rivers']:
        for x, y in r.get('px') or []:
            if 0 <= int(round(y)) < rmask.shape[0] and 0 <= int(round(x)) < rmask.shape[1]:
                rmask[int(round(y)), int(round(x))] = True
    V = villages(D, En, W, rmask, rep)
    recs = pins(V, dry)
    rep['pins'] = [{'id': r['id'], 'px': [r['px'], r['py']], 'name': r['name']} for r in recs]
    rep['rivers_kept_downhill'] = T32.rivers_downhill(D, E0, En, whas)
    ch = np.abs(En - E0) > 0.5
    rep['cells_changed'] = int(ch.sum())
    rep['cells_raised'] = int((En > E0 + 0.5).sum())
    print(json.dumps(rep, ensure_ascii=False, indent=1))
    if dry:
        if os.environ.get('EDIT51_DUMP'):              # heights, courses and pins of the dry run, for before/after maps
            np.savez(os.environ['EDIT51_DUMP'], E0=E0, En=En, W=W, thalaba=t_pts, **courses,
                     pins=json.dumps(rep['pins'], ensure_ascii=False))
        return
    rep['reclimate'] = T32.finish(D, E0, En, W1, whas0, wlev0, whas, wlev, np.zeros(En.shape, bool), np.zeros(En.shape, bool), SEED)
    D['edit_551'] = KEY
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_551_erehwon_rivers.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
