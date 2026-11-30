#!/usr/bin/env python3
"""The Bowl's settlements and camps measured on scale model 5.1: the survey behind openworld/catch-bowl/PLAN-BLUEPRINTS.md.

    python3 openworld/catch-bowl/tools/site_survey.py              # every section, figures and blueprints/sites.json
    python3 openworld/catch-bowl/tools/site_survey.py sites        # one section: sites | lanes | bands | figs
    python3 openworld/catch-bowl/tools/site_survey.py --no-write   # print only; write no figure and no json

READ-ONLY on the model: it reads tools/scale-model/model/data (heights, water, rain, the temperature and climate rasters,
rivers.json, basins.json) through survey.py's loader and openworld/network-proposal/net51.json (the Ancient and Izani
roads), and writes only into openworld/catch-bowl/blueprints/ (one PNG per site, the band circuits, the lanes, and
sites.json with every number PLAN-BLUEPRINTS.md quotes). Needs numpy, PIL and matplotlib (not scipy).

THE GROUND IT MEASURES IS THE 2 KM MODEL. The region is not cut yet (PLAN.md B1), so there is no 1:1 ground for the Bowl:
`core/world`'s WORLD.H at 1:1 is this same raster upsampled and relief-detailed at run time. Every number here is therefore
a 2 km cell's, and the 5 km relief and the figures' 500 m shading are bicubic interpolation of it, not data. When the cut
lands, rerun this against the region's own rasters (B1's check) and expect the 5 km figures to move most.
"""
import heapq, json, math, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import survey  # noqa: E402  (the region's own loader: same decoding, same constants)

ROOT = survey.ROOT
DATA = survey.DATA
OUT = os.path.join(ROOT, 'openworld', 'catch-bowl', 'blueprints')
NET = os.path.join(ROOT, 'openworld', 'network-proposal', 'net51.json')
KM = 2.0                                   # km a pixel
atm = lambda h: 1.6 * math.exp(-h / 8000.0)   # the model's own (model/src/33-hover.js, 90-ui.js)

# the places BOWL_TUNE.places declares (core/region/data/bowl-tune.js), with each one's tune figures beside it
PLACES = [
    dict(key='jabal', id='sa5o6dvjdv', name='Jabal', px=1225, py=1149, people=15000, ring=9500, kind='city',
         well=3000000, serai=(400000, 60000)),
    dict(key='mantis', id='slw9dufqfs', name='Mantis', px=1113, py=1164, people=15000, ring=9000, kind='city',
         well=2200000, serai=(200000, 30000)),
    dict(key='solta', id='s0zgu7u6yb', name='Solta', px=1169, py=1150, people=400, ring=0, kind='works',
         well=60000),
    dict(key='eidolon', id='skz25tuq0w', name='Eidolon', px=1016, py=1058, people=10000, ring=6000, kind='city',
         well=1500000, serai=(250000, 40000)),
    dict(key='parabola', id='scyeauyek7', name='Parabola', px=970, py=1186, people=450, ring=0, kind='ruin',
         well=200000),
    dict(key='esper', id='sq11desertw7', name='Esper', px=1037, py=1085,   # edit 41; was 1042,1083 people=220, ring=0, kind='village',
         well=90000),
]
# T.nomads: the four Dasri bands' home grounds (T.nomads.at, re-sited 2026-11-29 from 1198,1120 / 1252,1176 /
# 1210,1190 / 1268,1128, three of which were on the wall outside the cut) and names
BANDS = [('ghubar', 'the Bani Ghubar', 1199, 1122), ('sabkha', 'the Bani Sabkha', 1188, 1155),
         ('rakhm', 'the Bani Rakhm', 1172, 1167), ('thalj', 'the Bani Thalj', 1243, 1146)]
# T.trade, and the three ring lanes
LANES = [('trade.solta.jabal', 'solta', 'jabal'), ('trade.jabal.mantis', 'jabal', 'mantis'),
         ('trade.esper.arcology', 'esper', 'eidolon'), ('trade.solta.arcology', 'solta', 'eidolon'),
         ('trade.parabola.arcology', 'parabola', 'eidolon')]
SPEED, WIND = 30.0, 1.25                  # T.speed km a day, T.winding
POLYS = [('the bowl', 'rmvka5413efyi'), ('the catch', 'rmvka7icdn1dq'), ('SE outer wall', 'rmw4xy4tp9b29'),
         ('stalker range', 'rmvkknh1am4fw'), ('Stalker Gate', 'rmvstalkergate')]
# the box every grid computation here runs in: the bowl polygon's box (913-1255 x 1042-1193) and a margin for the
# bands' summer ground on the eastern escarpment and the arcology's upland
BX0, BX1, BY0, BY1 = 880, 1340, 1000, 1260


# ----------------------------------------------------------------------------------------------------------- loading
def load():
    M, E, WHAS, WLEV, RAIN, TEMP = survey.load()
    L = lambda n: np.asarray(Image.open(os.path.join(DATA, n)).convert('L')).astype(np.float64)
    TW, TC, TH = L('tw.png') - 90.0, L('tc.png') - 90.0, L('th.png') - 90.0
    CL = np.asarray(Image.open(os.path.join(DATA, 'c.png')).convert('L'))
    codes = [c['code'] for c in json.load(open(os.path.join(DATA, 'climate.json'), encoding='utf-8'))['classes']]
    rivers = json.load(open(os.path.join(DATA, 'rivers.json'), encoding='utf-8'))
    basins = json.load(open(os.path.join(DATA, 'basins.json'), encoding='utf-8'))
    net = json.load(open(NET, encoding='utf-8'))
    gy, gx = np.gradient(E, KM * 1000.0)              # metres a metre; x east, y south
    SLOPE = np.hypot(gx, gy) * 1000.0                 # metres a km
    R = survey.regions()
    polys = {}
    for name, rid in POLYS:
        m, (x0, y0, x1, y1) = survey.poly_mask(R[rid]['points'])
        full = np.zeros(E.shape, bool)
        full[y0:y1, x0:x1] = m
        polys[name] = full
    return dict(E=E, WHAS=WHAS, WLEV=WLEV, RAIN=RAIN, TM=TEMP, TW=TW, TC=TC, TH=TH, CL=CL, codes=codes,
                gx=gx, gy=gy, SLOPE=SLOPE, rivers=rivers, basins=basins, net=net, polys=polys)


def disc(r_km, x, y, shape):
    r = r_km / KM
    yy, xx = np.ogrid[:shape[0], :shape[1]]
    return (xx - x) ** 2 + (yy - y) ** 2 <= r * r


def bearing(dx, dy):
    """degrees clockwise from north, for a step dx east and dy south (pixel axes)"""
    return (math.degrees(math.atan2(dx, -dy)) + 360.0) % 360.0


COMPASS = ['N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE', 'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW']
compass = lambda b: COMPASS[int((b + 11.25) // 22.5) % 16]


def upsample(A, x, y, half, k=4):
    """a (2*half+1)^2 window round px x, y resized k times bicubic: 500 m cells at k=4. INTERPOLATION, not data"""
    win = A[y - half:y + half + 1, x - half:x + half + 1].astype(np.float32)
    n = win.shape[0] * k
    return np.asarray(Image.fromarray(win, mode='F').resize((n, n), Image.BICUBIC), dtype=np.float64)


# ------------------------------------------------------------------------------------------------------- the ground
def arable_grazing(S):
    """2 km cells: ARABLE = slope <= 40 m/km, dry land, under 3,000 m, and either 250 mm of rain or a perennial river
    within 4 km to lead a canal from (irrigable); GRAZING = slope <= 200 m/km, dry, under 4,000 m, 80 mm of rain, and not
    arable. Coarse by design: a 2 km cell that is arable is a cell where a ring's fields can be searched for, not a field"""
    E, SL, RN, W = S['E'], S['SLOPE'], S['RAIN'], S['WHAS']
    near = np.zeros(E.shape, bool)
    for r in S['rivers']:
        if not r.get('perennial'):
            continue
        for p in r['px']:
            x, y = int(round(p[0])), int(round(p[1]))
            if BX0 - 3 <= x <= BX1 + 3 and BY0 - 3 <= y <= BY1 + 3:
                near[max(0, y - 2):y + 3, max(0, x - 2):x + 3] = True
    sab = sabkha(S, near)
    ar = (SL <= 40) & ~W & (E < 3000) & ((RN >= 250) | near) & ~sab
    gz = (SL <= 200) & ~W & (E < 4000) & (RN >= 80) & ~ar & ~sab
    S['SABKHA'] = sab
    return ar, gz, near


def sabkha(S, near):
    """the salt flats: Bowl floor under -1,100 m within 30 km of the salt lakes' water (every Bowl water body but
    Mantis's fresh lake, -1,071 m) and not within 4 km of a perennial river, whose water keeps a delta fresh"""
    E, W, WL = S['E'], S['WHAS'], S['WLEV']
    box = np.zeros(E.shape, bool)
    box[BY0:BY1, BX0:BX1] = True
    salt = W & box & (WL < -1000) & ~np.isclose(np.nan_to_num(WL), -1071, atol=2)
    wy, wx = np.nonzero(salt)
    cy, cx = np.nonzero(box & (E < -1100) & ~W)
    out = np.zeros(E.shape, bool)
    for i in range(0, len(cx), 2000):
        d = np.hypot(cx[i:i + 2000, None] - wx[None, :], cy[i:i + 2000, None] - wy[None, :]).min(1) * KM
        out[cy[i:i + 2000][d <= 30], cx[i:i + 2000][d <= 30]] = True
    return out & ~near


def flow_accum(S):
    """D8 flow accumulation (km2 draining through each cell) over the working box; pits stop the flow, as the Bowl's
    closed basins do. Used only to rank flash-flood exposure: a wadi a site's ground drains is a wadi that floods it"""
    E = S['E'][BY0:BY1, BX0:BX1]
    h, w = E.shape
    order = np.argsort(E, axis=None)[::-1]
    acc = np.full(E.shape, 4.0)
    nb = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
    for k in order:
        y, x = divmod(int(k), w)
        best, by, bx = 0.0, -1, -1
        for dy, dx in nb:
            yy, xx = y + dy, x + dx
            if 0 <= yy < h and 0 <= xx < w:
                drop = (E[y, x] - E[yy, xx]) / (math.hypot(dy, dx))
                if drop > best:
                    best, by, bx = drop, yy, xx
        if by >= 0:
            acc[by, bx] += acc[y, x]
    full = np.zeros(S['E'].shape)
    full[BY0:BY1, BX0:BX1] = acc
    return full


def rivers_near(S, x, y, n=3):
    out = []
    for r in S['rivers']:
        P = np.array(r['px'])
        d = np.hypot(P[:, 0] - x, P[:, 1] - y)
        i = int(d.argmin())
        if d[i] * KM > 80:
            continue
        q = r.get('q_m3s') or []
        bed = r.get('bed_m') or []
        to = r.get('to') or {}
        dest = to.get('name') or (('lake %s m' % to['lake_m']) if to.get('lake_m') is not None else
                                  to.get('sea') or 'ends dry')
        out.append(dict(id=r['id'], name=r['name'], kind=r.get('kind'), perennial=bool(r.get('perennial')),
                        km=round(float(d[i]) * KM, 1), q_m3s=round(float(q[i]), 1) if i < len(q) else None,
                        bed_m=round(float(bed[i])) if i < len(bed) else None, q_mouth=r.get('q_mouth_m3s'),
                        to=dest, at=[round(float(P[i, 0]), 1), round(float(P[i, 1]), 1)]))
    out.sort(key=lambda o: o['km'])
    per = [o for o in out if o['perennial']][:2]
    keep = out[:n]
    for o in per:
        if o not in keep:
            keep.append(o)
    return keep


def roads_near(S, x, y, r_km=12.0):
    """net51 routes within r_km of the site, with the bearing each leaves the site on (its crossing of the 6 km circle
    nearest each end): the gates"""
    out = []
    for R in S['net']['routes']:
        P = np.array(R.get('px') or [], dtype=float)
        if len(P) < 2:
            continue
        d = np.hypot(P[:, 0] - x, P[:, 1] - y)
        if d.min() * KM > r_km:
            continue
        i = int(d.argmin())
        gates = []
        for seg in (P[:i + 1][::-1], P[i:]):
            far = [p for p in seg if math.hypot(p[0] - x, p[1] - y) * KM >= 6.0]
            if far:
                p = far[0]
                gates.append(round(bearing(p[0] - x, p[1] - y)))
        out.append(dict(id=R['id'], name=R.get('name'), km=round(float(d.min()) * KM, 1), gates=gates,
                        form=sorted(set(R.get('form') or []))[:6] if isinstance(R.get('form'), list) else None))
    out.sort(key=lambda o: o['km'])
    return out


def measure(S, x, y, ar, gz, acc, ring_km=(20, 30)):
    E, SL = S['E'], S['SLOPE']
    up = upsample(E, x, y, 12)                     # 50 km window at 500 m: for the 5 km disc only
    c = up.shape[0] // 2
    yy, xx = np.ogrid[:up.shape[0], :up.shape[1]]
    d5 = (xx - c) ** 2 + (yy - c) ** 2 <= (5 / 0.5) ** 2
    rel = {'5': round(float(up[d5].max() - up[d5].min()))}
    stats = {}
    for r in (10, 20):
        m = disc(r, x, y, E.shape)
        rel[str(r)] = round(float(E[m].max() - E[m].min()))
        stats[r] = m
    m10 = stats[10]
    e0 = float(E[y, x])
    gx, gy = S['gx'][y, x], S['gy'][y, x]
    aspect = bearing(-gx, -gy) if math.hypot(gx, gy) > 1e-5 else None
    # the highest ground within 5 km (2 km cells, so 2-3 px) and how enclosed the site is
    m5 = disc(5, x, y, E.shape)
    ys, xs = np.nonzero(m5)
    k = int(E[ys, xs].argmax())
    hi = dict(m=round(float(E[ys[k], xs[k]])), dm=round(float(E[ys[k], xs[k]] - e0)),
              km=round(math.hypot(xs[k] - x, ys[k] - y) * KM, 1), bearing=round(bearing(xs[k] - x, ys[k] - y)))
    rises = 0
    for b in range(0, 360, 15):
        ok = False
        for rk in (2, 3, 4, 5, 6, 7, 8, 9, 10):
            px = x + math.sin(math.radians(b)) * rk / KM
            py = y - math.cos(math.radians(b)) * rk / KM
            if E[int(round(py)), int(round(px))] - e0 > 100:
                ok = True
                break
        rises += ok
    # water
    W = S['WHAS']
    wy, wx = np.nonzero(W[y - 60:y + 61, x - 60:x + 61])
    water = None
    if len(wx):
        dd = np.hypot(wx - 60, wy - 60)
        j = int(dd.argmin())
        water = dict(km=round(float(dd[j]) * KM, 1), level_m=round(float(S['WLEV'][wy[j] + y - 60, wx[j] + x - 60])),
                     bearing=round(bearing(wx[j] - 60, wy[j] - 60)))
    basin = None
    for b in S['basins']:
        dk = math.hypot(b['at_px'][0] - x, b['at_px'][1] - y) * KM
        if dk < 60 and (basin is None or dk < basin['km']):
            basin = dict(km=round(dk, 1), level_m=b['level_m'], km2=b['km2'], kind=b['kind'], climate=b.get('climate'))
    rings = {}
    cut = np.zeros(E.shape, bool)
    for mm in S['polys'].values():
        cut |= mm
    for r in ring_km:
        m = disc(r, x, y, E.shape)
        rings[str(r)] = dict(arable_km2=int(ar[m].sum() * 4), grazing_km2=int(gz[m].sum() * 4),
                             flat_km2=int(((SL <= 20) & ~W & m).sum() * 4),
                             arable_in_cut_km2=int((ar & m & cut).sum() * 4),
                             sabkha_km2=int((S['SABKHA'] & m).sum() * 4), outside_cut_km2=int((m & ~cut).sum() * 4))
    # flash floods: the largest drainage through a cell within 3 km, and through the pin's own cell
    m3 = disc(3, x, y, E.shape)
    flood = dict(pin_km2=int(acc[y, x]), within3_km2=int(acc[m3].max()))
    # the nearest gentle ground (a 2 km cell under 40 m/km, dry, not sabkha): where a camp, a field or a muster can go
    gy_, gx_ = np.nonzero((SL[y - 30:y + 31, x - 30:x + 31] <= 40) & ~W[y - 30:y + 31, x - 30:x + 31]
                          & ~S['SABKHA'][y - 30:y + 31, x - 30:x + 31])
    gentle = None
    if len(gx_):
        dd = np.hypot(gx_ - 30, gy_ - 30)
        j = int(dd.argmin())
        gentle = dict(km=round(float(dd[j]) * KM, 1), bearing=round(bearing(gx_[j] - 30, gy_[j] - 30)),
                      elev_m=round(float(E[gy_[j] + y - 30, gx_[j] + x - 30])))
    return dict(px=[x, y], elev_m=round(e0), atm=round(atm(e0), 2), slope_m_km=round(float(SL[y, x]), 1),
                slope_med10=round(float(np.median(SL[m10])), 1), aspect=round(aspect) if aspect is not None else None,
                aspect_c=compass(aspect) if aspect is not None else 'flat',
                relief=rel, e10=[round(float(E[m10].min())), round(float(E[m10].max()))],
                e20=[round(float(E[stats[20]].min())), round(float(E[stats[20]].max()))],
                rain_mm=round(float(S['RAIN'][y, x])), t_mean=round(float(S['TM'][y, x]), 1),
                t_warm=round(float(S['TW'][y, x]), 1), t_cold=round(float(S['TC'][y, x]), 1),
                t_high=round(float(S['TH'][y, x]), 1), climate=S['codes'][int(S['CL'][y, x])],
                high5=hi, enclosed_of_24=int(rises), water=water, basin=basin,
                rivers=rivers_near(S, x, y), roads=roads_near(S, x, y), rings=rings, flood=flood, gentle=gentle,
                polygon=[n for n, m in S['polys'].items() if m[y, x]])


def grounds_above(S, x, y, r_km, top):
    """km2 of the disc above a level: for Jabal, the dry fan above the lake's water level"""
    m = disc(r_km, x, y, S['E'].shape) & (S['E'] > top) & ~S['WHAS']
    return int(m.sum() * 4)


# -------------------------------------------------------------------------------------------------------- routing
def road_mask(S):
    m = np.zeros(S['E'].shape, bool)
    for R in S['net']['routes']:
        for p in R.get('px') or []:
            xx, yy = int(round(p[0])), int(round(p[1]))
            if BX0 <= xx < BX1 and BY0 <= yy < BY1:
                m[yy, xx] = True
    return m


def route(S, a, b, roads, grade_k=0.05):
    """least-cost way between two px over the 2 km grid: distance x (1 + (grade/5 %)^2), x8 over 12 %, water barred, a
    net51 road cell at 0.6. A caravan's track, not a laid road: B3 lays the road; this says what the ground allows"""
    E, W = S['E'], S['WHAS']
    (ax, ay), (bx, by) = a, b
    INF = float('inf')
    dist = {(ax, ay): 0.0}
    prev = {}
    pq = [(0.0, ax, ay)]
    nb = [(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy]
    while pq:
        c, x, y = heapq.heappop(pq)
        if (x, y) == (bx, by):
            break
        if c > dist.get((x, y), INF):
            continue
        for dx, dy in nb:
            xx, yy = x + dx, y + dy
            if not (BX0 <= xx < BX1 and BY0 <= yy < BY1) or (W[yy, xx] and (xx, yy) != (bx, by)):
                continue
            run = math.hypot(dx, dy) * KM * 1000.0
            g = abs(E[yy, xx] - E[y, x]) / run
            step = run * (1.0 + (g / grade_k) ** 2) * (8.0 if g > 0.12 else 1.0) * (0.6 if roads[yy, xx] else 1.0)
            nc = c + step
            if nc < dist.get((xx, yy), INF):
                dist[(xx, yy)] = nc
                prev[(xx, yy)] = (x, y)
                heapq.heappush(pq, (nc, xx, yy))
    path = [(bx, by)]
    while path[-1] != (ax, ay):
        path.append(prev[path[-1]])
    path.reverse()
    z = np.array([E[p[1], p[0]] for p in path])
    seg = np.array([math.hypot(q[0] - p[0], q[1] - p[1]) * KM for p, q in zip(path[:-1], path[1:])])
    gr = np.abs(np.diff(z)) / np.maximum(seg * 1000, 1)
    onroad = sum(1 for p in path if roads[p[1], p[0]]) / len(path)
    return dict(path=path, km=round(float(seg.sum()), 1), straight_km=round(math.hypot(bx - ax, by - ay) * KM, 1),
                z_max=round(float(z.max())), z_min=round(float(z.min())), climb=round(float(np.maximum(np.diff(z), 0).sum())),
                grade_p95=round(float(np.percentile(gr, 95)) * 100, 1), grade_max=round(float(gr.max()) * 100, 1),
                on_road=round(onroad, 2))


def days(km):
    return max(240, round(km / SPEED * 1440)) / 1440.0


# ---------------------------------------------------------------------------------------------------------- bands
def band_grounds(S, ar, gz):
    """each band's home ground as declared, measured; then its summer pasture (the deadheat window, year days 20-70):
    the best grazing within 120 km between 600 and 2,800 m, cooler by a warm month at least 6 degC under the floor's;
    and its winter ground: the fan or delta grazing within 60 km of Jabal under 0 m with water within 6 km"""
    E, SL, TW = S['E'], S['SLOPE'], S['TW']
    # grazing share in a 10 km disc, as a score
    G = (gz | ar).astype(np.float64)
    k = 5
    pad = np.pad(G, k)
    cs = pad.cumsum(0).cumsum(1)
    n = 2 * k + 1
    box = (cs[n:, n:] - cs[:-n, n:] - cs[n:, :-n] + cs[:-n, :-n])[:E.shape[0], :E.shape[1]] / (n * n)
    jx, jy = 1225, 1149
    bowl = S['polys']['the bowl']
    per = near_perennial(S, 3)
    poly = lambda x, y: [nm for nm, m in S['polys'].items() if m[y, x]]
    cell = lambda x, y: dict(px=[x, y], elev_m=round(float(E[y, x])), slope=round(float(SL[y, x]), 1),
                             rain=round(float(S['RAIN'][y, x])), t_warm=round(float(TW[y, x]), 1),
                             graze10=round(float(box[y, x]), 2), km_jabal=round(math.hypot(x - jx, y - jy) * KM),
                             water=bool(per[y, x]), polygon=poly(x, y))
    declared = [dict(key=k, name=n, **cell(x, y)) for k, n, x, y in BANDS]
    # WINTER (the cool months, most of the year): the wadi fans and delta margins round Jabal inside the bowl polygon
    cand = []
    for yy in range(BY0, BY1):
        for xx in range(BX0, BX1):
            if not bowl[yy, xx] or S['WHAS'][yy, xx] or S['SABKHA'][yy, xx]:
                continue
            e, dk = E[yy, xx], math.hypot(xx - jx, yy - jy) * KM
            if not (-1150 <= e <= 800) or not (30 <= dk <= 130) or SL[yy, xx] > 100 or S['RAIN'][yy, xx] < 150:
                continue
            if box[yy, xx] < .5:
                continue
            cand.append((box[yy, xx] + (.25 if per[yy, xx] else 0) - abs(dk - 75) / 300.0, xx, yy))
    cand.sort(reverse=True)
    winter = []
    for sc, xx, yy in cand:
        if all(math.hypot(xx - u[0], yy - u[1]) * KM >= 40 for u in winter):
            winter.append((xx, yy))
        if len(winter) == len(BANDS):
            break
    # each declared band takes the found ground nearest its declared point (the least total move over the 24 orders),
    # so a band keeps its side of Jabal where the ground allows it
    import itertools
    best_o = min(itertools.permutations(range(len(winter))),
                 key=lambda o: sum(math.hypot(winter[o[i]][0] - BANDS[i][2], winter[o[i]][1] - BANDS[i][3])
                                   for i in range(len(BANDS))))
    winter = [winter[i] for i in best_o]
    out, used = [], []
    for (key, name, _, _), (x, y) in zip(BANDS, winter):
        best = None
        for yy in range(max(BY0, y - 45), min(BY1, y + 46)):
            for xx in range(max(BX0, x - 45), min(BX1, x + 46)):
                e = E[yy, xx]
                if not (900 <= e <= 2800) or S['WHAS'][yy, xx] or SL[yy, xx] > 150 or box[yy, xx] < .3:
                    continue
                if not bowl[yy, xx]:     # the no-split rule (PLAN.md 3): a band's whole round stays inside the cut
                    continue
                if TW[yy, xx] > TW[y, x] - 6:
                    continue
                if any(math.hypot(xx - u[0], yy - u[1]) * KM < 25 for u in used):
                    continue
                dk = math.hypot(xx - x, yy - y) * KM
                sc = (box[yy, xx] + (.2 if per[yy, xx] else 0) - dk / 300.0
                      + (TW[y, x] - TW[yy, xx]) / 25.0)       # cooler is better: the point of going up
                if best is None or sc > best[0]:
                    best = (sc, xx, yy)
        summer = None
        if best:
            _, sx, sy = best
            used.append((sx, sy))
            summer = dict(km=round(math.hypot(sx - x, sy - y) * KM), **cell(sx, sy))
        out.append(dict(key=key, name=name, home=cell(x, y), summer=summer, declared=declared[len(out)]))
    return out


def near_perennial(S, r_px):
    m = np.zeros(S['E'].shape, bool)
    for r in S['rivers']:
        if r.get('perennial'):
            for p in r['px']:
                x, y = int(round(p[0])), int(round(p[1]))
                m[max(0, y - r_px):y + r_px + 1, max(0, x - r_px):x + r_px + 1] = True
    return m


# ---------------------------------------------------------------------------------------------------------- figures
def figure(S, site, M, ar, gz, path, extra=None, half=20, title=None):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    from matplotlib.colors import LightSource
    x, y = site['px'], site['py']
    k = 4
    up = upsample(S['E'], x, y, half, k)
    n = up.shape[0]
    ext = [-(half + .5) * KM, (half + .5) * KM, (half + .5) * KM, -(half + .5) * KM]   # km east, km south
    from matplotlib.colors import LinearSegmentedColormap
    plt.rcParams['hatch.color'] = '#2f5d1e'
    plt.rcParams['hatch.linewidth'] = .45
    land = LinearSegmentedColormap.from_list('land', ['#d8c38e', '#b9a66b', '#8f9a5a', '#9a7b56', '#a89c8f', '#f4f1ec'])
    ls = LightSource(azdeg=315, altdeg=40)
    lo, hi = np.percentile(up, 1), np.percentile(up, 99)
    rgb = ls.shade(up, cmap=land, vert_exag=0.02, blend_mode='soft', vmin=lo - 200, vmax=hi + 200, dx=500, dy=500)
    fig = plt.figure(figsize=(7.2, 7.9), dpi=110)
    ax = fig.add_axes([0.1, 0.11, 0.86, 0.83])
    ax.imshow(rgb, extent=ext, origin='upper')
    step = 100 if hi - lo < 1200 else 250 if hi - lo < 3000 else 500
    ax_ = np.linspace(ext[0], ext[1], n)          # km east; and km south, row 0 the north edge
    cs = ax.contour(ax_, ax_, up, levels=np.arange(math.floor(lo / step) * step, hi + step, step), colors='k',
                    linewidths=.35, alpha=.55)
    ax.clabel(cs, fmt='%d', fontsize=6)
    win = lambda A: A[y - half:y + half + 1, x - half:x + half + 1]
    W = win(S['WHAS'])
    if W.any():
        ax.imshow(np.ma.masked_where(~W, W), extent=ext, cmap='Blues', vmin=0, vmax=1.4, alpha=.85, origin='upper',
                  interpolation='nearest')
    A, G = win(ar), win(gz)
    g_ = np.arange(-half, half + 1) * KM
    if half <= 50:
        ax.contourf(g_, g_, A.astype(float), levels=[.5, 1.5], colors='none', hatches=['////'])
        ax.contour(g_, g_, G.astype(float), levels=[.5], colors='#5b4a1e', linewidths=.5, alpha=.7)
    Sb = win(S['SABKHA'])
    if Sb.any():
        ax.contourf(g_, g_, Sb.astype(float), levels=[.5, 1.5], colors=['#f2efe6'], alpha=.55)
    for r in S['rivers']:
        P = np.array(r['px'])
        if np.hypot(P[:, 0] - x, P[:, 1] - y).min() > half * 1.5:
            continue
        ax.plot((P[:, 0] - x) * KM, (P[:, 1] - y) * KM, '-' if r.get('perennial') else '--', color='#1f6fd1',
                lw=1.4 if r.get('perennial') else .8)
    for R in S['net']['routes']:
        P = np.array(R.get('px') or [], dtype=float)
        if len(P) < 2 or np.hypot(P[:, 0] - x, P[:, 1] - y).min() > half * 1.5:
            continue
        ax.plot((P[:, 0] - x) * KM, (P[:, 1] - y) * KM, '-', color='#b3261e', lw=1.6, alpha=.9)
    for r in ((5, 10, 20) if site.get('star', True) else ()):
        t = np.linspace(0, 2 * math.pi, 120)
        ax.plot(r * np.sin(t), r * np.cos(t), ':', color='w', lw=.8)
        ax.text(r * .71, -r * .71, '%d km' % r, color='w', fontsize=6)
    if path:
        for p in path:
            ax.plot((np.array([q[0] for q in p]) - x) * KM, (np.array([q[1] for q in p]) - y) * KM, '-', color='#ffcc00', lw=1.2)
    for e in extra or []:
        ax.plot(e[0], e[1], e[3] if len(e) > 3 else 'o', color='#ffcc00', ms=5, mec='k', mew=.5)
        ax.text(e[0] + .8, e[1] - .8, e[2], fontsize=6.5, color='w',
                bbox=dict(boxstyle='round,pad=.15', fc='k', alpha=.45, lw=0))
    if site.get('star', True):
        ax.plot(0, 0, '*', color='#ff3b30', ms=13, mec='k', mew=.7)
    ax.set_xlim(ext[0], ext[1])
    ax.set_ylim(ext[2], ext[3])
    ax.set_xlabel('km east of the pin')
    ax.set_ylabel('km south of the pin')
    ax.set_title(title or '%s, px %d,%d: %d m, %s' % (site['name'], x, y, M['elev_m'], M['climate']), fontsize=9)
    fig.text(0.02, 0.01, 'Scale model 5.1, 2 km cells shaded bicubic to 500 m (interpolation, not data). Red: net51 roads.'
             '\nYellow lines: least-cost tracks on the ground (site_survey.py). Blue: rivers (dashed: wadis), water. '
             'White wash: sabkha.\nHatched: arable cells. Brown line: grazing edge. Dotted rings: 5, 10, 20 km. '
             'Star: the pin. Dots: the blueprint\'s features.', fontsize=6.2, color='#333')
    return fig


# ------------------------------------------------------------------------------------------------------------- main
def main(argv):
    write = '--no-write' not in argv
    want = [a for a in argv if not a.startswith('--')] or ['sites', 'lanes', 'bands', 'figs']
    S = load()
    ar, gz, near = arable_grazing(S)
    acc = flow_accum(S)
    roads = road_mask(S)
    res = dict(model='5.1', note='2 km cells; see the module docstring', sites={}, lanes={}, bands=[])
    by = {p['key']: p for p in PLACES}
    for p in PLACES:
        res['sites'][p['key']] = dict(name=p['name'], id=p['id'], **measure(S, p['px'], p['py'], ar, gz, acc))
    j = res['sites']['jabal']
    j['dry_above_lake_20km_km2'] = grounds_above(S, 1225, 1149, 20, -1158)
    j['dry_above_m1100_20km_km2'] = grounds_above(S, 1225, 1149, 20, -1100)
    if 'sites' in want:
        print('== sites ==')
        for kk, m in res['sites'].items():
            print('\n-- %s (%s) px %d,%d --' % (m['name'], m['id'], *m['px']))
            print('  %d m, %.2f atm, %s; slope %.1f m/km facing %s (med %.1f in 10 km); relief 5/10/20 km %s/%s/%s m'
                  % (m['elev_m'], m['atm'], m['climate'], m['slope_m_km'], m['aspect_c'], m['slope_med10'],
                     m['relief']['5'], m['relief']['10'], m['relief']['20']))
            print('  rain %d mm; mean %.1f, warm month %.1f, cold %.1f, record %.1f degC; polygon %s'
                  % (m['rain_mm'], m['t_mean'], m['t_warm'], m['t_cold'], m['t_high'], m['polygon']))
            print('  water %s; basin %s' % (m['water'], m['basin']))
            for r in m['rivers']:
                print('  river %s' % r)
            for r in m['roads']:
                print('  road %s' % r)
            print('  rings %s; flood %s; highest in 5 km %s; enclosed %d/24' % (m['rings'], m['flood'], m['high5'],
                                                                                 m['enclosed_of_24']))
        print('  Jabal: dry ground above the lake (-1,158 m) in 20 km %d km2; above -1,100 m %d km2'
              % (j['dry_above_lake_20km_km2'], j['dry_above_m1100_20km_km2']))
    paths = {}
    if 'lanes' in want or 'figs' in want:
        print('\n== lanes (least-cost track on 2 km cells vs the tune\'s straight line x %.2f) ==' % WIND)
        for lid, a, b in LANES:
            A, B = by[a], by[b]
            R = route(S, (A['px'], A['py']), (B['px'], B['py']), roads)
            tune_km = R['straight_km'] * WIND
            R.update(tune_km=round(tune_km, 1), tune_days=round(days(tune_km), 1), ground_days=round(days(R['km']), 1))
            paths[lid] = R.pop('path')
            res['lanes'][lid] = R
            print('  %-24s %s' % (lid, R))
    if 'bands' in want or 'figs' in want:
        res['bands'] = band_grounds(S, ar, gz)
        print('\n== bands ==')
        for b in res['bands']:
            print('  %s home %s\n     summer %s' % (b['name'], b['home'], b['summer']))
            if b['summer']:
                R = route(S, tuple(b['home']['px']), tuple(b['summer']['px']), roads)
                paths['band.' + b['key']] = R.pop('path')
                b['to_summer'] = R
                R2 = route(S, tuple(b['home']['px']), (1225, 1149), roads)
                paths['home.' + b['key']] = R2.pop('path')
                b['to_jabal'] = R2
                print('     to summer %s\n     to Jabal %s' % (R, R2))
    if write:
        os.makedirs(OUT, exist_ok=True)
        if 'figs' in want:
            import matplotlib.pyplot as plt
            for p in PLACES:
                M = res['sites'][p['key']]
                own = [paths[l] for l, a, b in LANES if p['key'] in (a, b)]
                fig = figure(S, p, M, ar, gz, own, extra=EXTRA.get(p['key']))
                fig.savefig(os.path.join(OUT, 'fig-%s.png' % p['key']))
                plt.close(fig)
            # the four bands round Jabal: one wide figure
            jb = dict(name='Jabal and the Dasri bands', px=1232, py=1160, star=False)
            ex = [((1225 - 1232) * KM, (1149 - 1160) * KM, 'JABAL', '*')]
            for b in res['bands']:
                hx, hy = b['home']['px']
                ex.append(((hx - 1232) * KM, (hy - 1160) * KM, b['name'] + ' (winter)', 's'))
                if b['summer']:
                    sx, sy = b['summer']['px']
                    ex.append(((sx - 1232) * KM, (sy - 1160) * KM, b['name'] + ' (summer)', '^'))
            bp = [paths[k] for k in paths if k.startswith('band.') or k.startswith('home.')]
            fig = figure(S, jb, dict(elev_m=0, climate=''), ar, gz, bp, extra=ex, half=70,
                         title='The Dasri bands: winter grounds (squares), summer pastures (triangles), their tracks')
            fig.savefig(os.path.join(OUT, 'fig-bands.png'))
            plt.close(fig)
            # the whole Bowl with its five lanes
            bw = dict(name='the Bowl', px=1098, py=1122, star=False)
            ex = [((p['px'] - 1098) * KM, (p['py'] - 1122) * KM, p['name']) for p in PLACES]
            fig = figure(S, bw, dict(elev_m=0, climate=''), ar, gz, [paths[l] for l, a, b in LANES], extra=ex, half=135,
                         title='The Bowl: its six places and the five trade lanes on the ground (yellow)')
            fig.savefig(os.path.join(OUT, 'fig-bowl.png'))
            plt.close(fig)
        with open(os.path.join(OUT, 'sites.json'), 'w', encoding='utf-8', newline='\n') as f:
            json.dump(res, f, ensure_ascii=False, indent=1)
            f.write('\n')
        print('\nwrote %s' % os.path.relpath(OUT, ROOT).replace(os.sep, '/'))


# the blueprint's own features, in km east and km south of each pin (PLAN-BLUEPRINTS.md places them; drawn on the figures)
EXTRA = {
    'jabal': [(-1.5, 2.5, 'J1 city, citadel on the SSW rise'), (-3.5, -2.5, 'Bab al-Jabal (NW): salt road, funduqs'),
              (3.0, -2.5, 'Bab al-Nahr: Hmm bridge, levees'), (7, -9, 'ring: Hmm-Gbl delta fields'),
              (5, 10, 'ring: south fan fields'), (-7, 4, 'bands\' market pitch'), (-14, -16, 'sabkha: no building'),
              (-18, -22, 'spur to Yuni\'s highway (28 km)'), (36, -6, 'Bani Thalj winter ground')],
    'mantis': [(-0.5, 0.5, 'old Dasri town'), (-3.5, -1.5, 'lake margin: fishery, shrimp'),
               (3.5, 2.0, 'Izani quarter on the +107 m rise'), (5.5, -1.0, 'Yuni Caravan Gate, serai'),
               (1.5, 6.0, 'Izani Gate (SSE roads)'), (0.5, 3.5, 'walled date and fig gardens'),
               (7, 10, 'frankincense, dragon\'s blood'), (14, -10, 'ring: fields NE'), (12, 20, 'ring: fields S'),
               (14, -2, 'BF-05 HQ search ground')],
    'solta': [(-5, -4, 'the pans (sabkha)'), (0.5, 0.5, 'works: sheds, kilns, barracks, cistern'),
              (4.0, -2.0, 'rock-salt quarry (+41 m)'), (0, 2.5, 'loading yard on Yuni\'s highway'),
              (-9, 8, 'BF-05 sub-camp search ground'), (14, 1, 'Brk Qmr: the water canal')],
    'eidolon': [(0.5, 0.8, 'Arckibuz and the walled town'), (-8, 6, 'Iron-Crag mine'), (7.4, 3, 'saltpeter bench'),
                (0, 4, 'Godsgate camp (S road)'), (-3, -3, 'Iziz Gate (NW road)'), (3, 3, 'Yuni Gate (SE roads)'),
                (-11, -9, 'ring: upland farms'), (10, -10, 'ring: farms'), (-12, 12, 'ring: pasture'),
                (0, -22, 'Rrivar Lona head (22 km)')],
    'parabola': [(0.8, -0.5, 'the bench: arcology, portal'), (5, 0.5, 'rail head, highway (E)'),
                 (0, 3, 'cistern catchments upslope'), (-3, -8, 'grazing for the muster')],
    'esper': [(-0.5, 0.5, 'the village (763 m)'), (-4.8, -2.6, 'leat head, Bruk cedra bed 805 m'),
              (4, 4, 'river fields, bed 664 m'), (10, -4, 'the old pin (895 m)'),
              (-2, -6, 'terrace fields'), (10, -26, 'track to the Yuni road')],
}

if __name__ == '__main__':
    main(sys.argv[1:])
