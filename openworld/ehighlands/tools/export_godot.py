#!/usr/bin/env python3
"""Export the Eastern Highlands (`e highlands`) open-world plateau & scale-model network to Godot:

    python openworld/ehighlands/tools/export_godot.py
    python openworld/ehighlands/tools/export_godot.py --check

Writes into `godot/data/ehighlands-world/` (preserving `ehighlands_sim.json`):
  height.png, wlevel.png, water.png, geology.png, inside.png, polygons.png, temp.png, rain.png, meta.json
containing:
  - `e highlands` (`rmvkaq9fftvpp`) heightfield, water level, temperature & rainfall rasters (2 km/px)
  - 11 settlements (6 Guari + 5 Hill Talei) + outposts/ruins + 4 border gates
  - Clipped Ancient highways from `net51.json` + `roads-supplement-gemini.json`
  - Least-cost highland trail pieces & ridge-crest apacheta cairns linking all 11 settlements
  - All 26 MR-0 megaliths, 3 MR-0 wayside Eye-Stones, LEY-1/2/3 chords & 15 MR-0 spurs (`ley_lines_scope.json`)
"""
import base64
import heapq
import io
import json
import math
import os
import sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path[:0] = [os.path.join(REPO, 'tools', 'scale-model')]
import smodel.page as P   # noqa: E402
from smodel.geom import region_mask   # noqa: E402

OUT = os.path.join(REPO, 'godot', 'data', 'ehighlands-world')
REGION = 'ehighlands'
KM_PER_PX = 2.0
M_PER_PX = KM_PER_PX * 1000.0
LANDFORMS = ['none', 'mesa', 'pedestal', 'hoodoo', 'karst', 'evaporite', 'breccia', 'tor']
POLYGONS = [('rmvkaq9fftvpp', 'e highlands')]
ORIGIN_PX = [1074, 888]
PAD_PX = 10

WEATHER = [
    dict(id='clear', name='Clear Puna Sun', note='0.6-0.86 atm thin clear air, +4-12 degC, crisp shadows'),
    dict(id='mist', name='Cloud-Forest Mist', note='Station 2 eastern slope upwelling mist round Guari, Qoripata & Viejo'),
    dict(id='gale', name='Altiplano Katabatic', note='Cold dry steppe gusts pouring west off the divide'),
    dict(id='whiteout', name='Highland Hail / Snow Squall', note='ET/EF ridge squall at 3,800-6,500 m'),
]

BORDER_GATES = [
    dict(id='gate.talia', name='Talia Escarpment Gate', type='gate', px=972, py=880, polity='guari'),
    dict(id='gate.dasri', name='Dasri Northern Pass Gate', type='gate', px=1138, py=712, polity='guari'),
    dict(id='gate.catch', name='Catch-Rim Descending Gate', type='gate', px=1112, py=1074, polity='talei'),
    dict(id='gate.jimjam', name='Jimjam Southern Gate', type='gate', px=1016, py=1082, polity='talei'),
]


def _px_to_m(px, py):
    return round((float(px) - ORIGIN_PX[0]) * M_PER_PX, 1), round((float(py) - ORIGIN_PX[1]) * M_PER_PX, 1)


def _sample_h(E, px, py):
    H, W = E.shape
    ix = max(0, min(W - 1, int(round(px))))
    iy = max(0, min(H - 1, int(round(py))))
    return round(float(E[iy, ix]), 1)


def _clip_segment(ax, ay, bx, by, xmin, ymin, xmax, ymax):
    """Liang-Barsky clip of segment (ax,ay)->(bx,by) to [xmin,xmax] x [ymin,ymax]."""
    dx = bx - ax
    dy = by - ay
    t0, t1 = 0.0, 1.0
    for p, q in ((-dx, ax - xmin), (dx, xmax - ax), (-dy, ay - ymin), (dy, ymax - ay)):
        if abs(p) < 1e-12:
            if q < 0:
                return None
        else:
            r = q / p
            if p < 0:
                if r > t1:
                    return None
                if r > t0:
                    t0 = r
            else:
                if r < t0:
                    return None
                if r < t1:
                    t1 = r
    return [[round(ax + t0 * dx, 2), round(ay + t0 * dy, 2)],
            [round(ax + t1 * dx, 2), round(ay + t1 * dy, 2)]]


def _clip_polyline(pts, x0, y0, x1, y1):
    """Split a polyline into contiguous runs inside [x0, x1) x [y0, y1)."""
    runs, cur = [], []
    in_b = lambda p: (x0 <= p[0] < x1) and (y0 <= p[1] < y1)
    for idx, p in enumerate(pts):
        if in_b(p):
            if not cur and idx > 0:
                seg = _clip_segment(pts[idx - 1][0], pts[idx - 1][1], p[0], p[1], x0, y0, x1 - 0.01, y1 - 0.01)
                if seg:
                    cur.append(seg[0])
            cur.append([round(float(p[0]), 2), round(float(p[1]), 2)])
        else:
            if cur:
                seg = _clip_segment(pts[idx - 1][0], pts[idx - 1][1], p[0], p[1], x0, y0, x1 - 0.01, y1 - 0.01)
                if seg:
                    cur.append(seg[1])
                if len(cur) >= 2:
                    runs.append(cur)
                cur = []
    if len(cur) >= 2:
        runs.append(cur)
    return runs


def _dijkstra_path(E, whas, box, start_px, end_px):
    """Least-cost highland trail path between integer pixel coordinates in box."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    sx = max(0, min(w - 1, int(round(start_px[0])) - x0))
    sy = max(0, min(h - 1, int(round(start_px[1])) - y0))
    tx = max(0, min(w - 1, int(round(end_px[0])) - x0))
    ty = max(0, min(h - 1, int(round(end_px[1])) - y0))
    if (sx, sy) == (tx, ty):
        return [[sx + x0, sy + y0]]
    subE = E[y0:y1, x0:x1]
    subW = whas[y0:y1, x0:x1]
    dist = {(sx, sy): 0.0}
    prev = {}
    pq = [(0.0, sx, sy)]
    nbrs = ((-1, 0, 1.0), (1, 0, 1.0), (0, -1, 1.0), (0, 1, 1.0),
            (-1, -1, 1.414), (1, -1, 1.414), (-1, 1, 1.414), (1, 1, 1.414))
    while pq:
        d, cx, cy = heapq.heappop(pq)
        if d > dist.get((cx, cy), 1e18):
            continue
        if cx == tx and cy == ty:
            break
        e0 = float(subE[cy, cx])
        for dx, dy, step_len in nbrs:
            nx, ny = cx + dx, cy + dy
            if not (0 <= nx < w and 0 <= ny < h):
                continue
            e1 = float(subE[ny, nx])
            slope = abs(e1 - e0) / (M_PER_PX * step_len)
            water_pen = 6.0 if subW[ny, nx] else 0.0
            drop_pen = 3.5 if e1 < 1200.0 else 0.0
            cost = step_len * (1.0 + 4.5 * slope * slope + water_pen + drop_pen)
            nd = d + cost
            if nd < dist.get((nx, ny), 1e18):
                dist[(nx, ny)] = nd
                prev[(nx, ny)] = (cx, cy)
                hx = math.hypot(tx - nx, ty - ny) * 0.9
                heapq.heappush(pq, (nd + hx, nx, ny))
    if (tx, ty) not in prev:
        return [[int(round(start_px[0])), int(round(start_px[1]))],
                [int(round(end_px[0])), int(round(end_px[1]))]]
    path = []
    cur = (tx, ty)
    while cur in prev:
        path.append([cur[0] + x0, cur[1] + y0])
        cur = prev[cur]
    path.append([sx + x0, sy + y0])
    path.reverse()
    return path


def _network_and_megaliths(E, whas, box, sites_by_name):
    x0, y0, x1, y1 = box
    routes = []
    apachetas = []

    # 1. Ancient Highways & Regional Roads from net51.json & roads-supplement-gemini.json
    sources = [
        ('net', os.path.join(REPO, 'openworld', 'network-proposal', 'net51.json'), False),
        ('supp', os.path.join(REPO, 'openworld', 'roads-supplement-gemini.json'), True),
    ]
    for prefix, fpath, is_supp in sources:
        if not os.path.isfile(fpath):
            continue
        raw = json.load(open(fpath, encoding='utf-8')).get('routes', [])
        for idx, r in enumerate(raw):
            rname = str(r.get('name') or r.get('id') or f'{prefix}_{idx}')
            if 'hub 01' in rname.lower() or 'sodpa02bfv' in rname.lower():
                continue
            pts = r.get('px') or r.get('pts') or []
            if len(pts) < 2:
                continue
            rcls = str(r.get('class') or r.get('kind') or 'trunk')
            is_hiway = rcls in ('izani', 'trunk', 'polity_highway')
            under = (rcls in ('line', 'possible')) or ('bore' in rname.lower())
            runs = _clip_polyline(pts, x0, y0, x1, y1)
            for part_i, run in enumerate(runs):
                if len(run) < 2:
                    continue
                rid = f"{prefix}.{r.get('id', idx)}" + (f".p{part_i}" if len(runs) > 1 else '')
                nice_name = rname
                if r.get('id') == 'supp.s5p5j083tj':
                    nice_name = 'Guari-Qoripata-Nurzkeita Polity Highway'
                elif is_supp and not r.get('name'):
                    nice_name = f"{rcls.replace('_', ' ').title()} ({r.get('id')})"
                routes.append(dict(
                    id=rid,
                    name=nice_name,
                    kind='bore' if under else ('highway' if is_hiway else 'dirt_road'),
                    cls=rcls,
                    underground=under,
                    px=run,
                ))

    # 2. Highland Llama/Mule Trail Pieces & Apachetas connecting all 11 settlements + Apu's Pasture + gates
    pt_map = {n: [s['px'], s['py']] for n, s in sites_by_name.items()}
    for g in BORDER_GATES:
        pt_map[g['id']] = [g['px'], g['py']]
    trail_links = [
        ('tr.viejo_guari', 'Tiguantin Viejo - Guari Cloud Saddle Trail', 'Tiguantin Viejo', 'Guari'),
        ('tr.guari_qoripata', 'Guari - Qoripata Toll Gorge Trail', 'Guari', 'Qoripata'),
        ('tr.qoripata_nurz', 'Qoripata - Nurzkeita High-Pass Trail', 'Qoripata', 'Nurzkeita'),
        ('tr.nurz_samar', 'Nurzkeita - Samarfera Drove Trail', 'Nurzkeita', 'Samarfera'),
        ('tr.samar_uintar', 'Samarfera - Uintarfera Salt-Pan Trail', 'Samarfera', 'Uintarfera'),
        ('tr.uintar_airuna', 'Uintarfera - Airuna Southern Steppe Trail', 'Uintarfera', 'Airuna'),
        ('tr.airuna_furtxa', 'Airuna - Furtxa Bloomery Trail', 'Airuna', 'Furtxa'),
        ('tr.furtxa_nurz', 'Furtxa - Nurzkeita Tumak-Bridge Trail', 'Furtxa', 'Nurzkeita'),
        ('tr.viejo_kallpa', 'Tiguantin Viejo - Kallpamarca Terrace Trail', 'Tiguantin Viejo', 'Kallpamarca'),
        ('tr.kallpa_uma', 'Kallpamarca - Umapampa Lunar-Circle Trail', 'Kallpamarca', 'Umapampa'),
        ('tr.uma_chaki', 'Umapampa - Chakipunku East-Rim Trail', 'Umapampa', 'Chakipunku'),
        ('tr.guari_chaki', 'Guari - Chakipunku East Rim Pass', 'Guari', 'Chakipunku'),
        ('tr.uma_pasture', 'Umapampa - Apu\'s High Shrine Trail', 'Umapampa', 'The Apu\'s high shrine'),
        ('tr.guari_talia', 'Guari - Talia Western Escarpment Trail', 'Guari', 'gate.talia'),
        ('tr.uma_dasri', 'Umapampa - Dasri Northern Pass Trail', 'Umapampa', 'gate.dasri'),
        ('tr.samar_catch', 'Samarfera - Catch-Rim Descent', 'Samarfera', 'gate.catch'),
        ('tr.airuna_jimjam', 'Airuna - Jimjam Southern Pass', 'Airuna', 'gate.jimjam'),
    ]
    ap_seen = set()
    for base_id, label, a_key, b_key in trail_links:
        if a_key not in pt_map or b_key not in pt_map:
            continue
        full_path = _dijkstra_path(E, whas, box, pt_map[a_key], pt_map[b_key])
        if len(full_path) < 2:
            continue
        # Subsample vertices slightly while retaining start/end & ridge turns, then emit modular trail pieces
        sampled = [p for i, p in enumerate(full_path) if i % 2 == 0 or i == len(full_path) - 1]
        if len(sampled) < 2:
            sampled = full_path
        chunk = max(3, min(6, len(sampled)))
        piece_idx = 0
        for s_i in range(0, max(1, len(sampled) - 1), chunk - 1):
            seg = sampled[s_i:s_i + chunk]
            if len(seg) < 2:
                continue
            pid = f"{base_id}.piece{piece_idx}"
            routes.append(dict(
                id=pid,
                name=f"{label} (Piece {piece_idx + 1})",
                kind='trail',
                cls='highland_trail',
                underground=False,
                px=seg,
            ))
            # Place a stone apacheta cairn near the midpoint/crest of trail pieces
            mx, my = seg[len(seg) // 2]
            key = (int(mx // 2), int(my // 2))
            if key not in ap_seen:
                ap_seen.add(key)
                ax, az = _px_to_m(mx, my)
                apachetas.append(dict(
                    id=f"ap.{base_id}.{piece_idx}",
                    name=f"{label} Cairn {piece_idx + 1}",
                    route_id=pid,
                    px=mx,
                    py=my,
                    x=ax,
                    z=az,
                    m=_sample_h(E, mx, my),
                ))
            piece_idx += 1

    # 3. MR-0 Megaliths, Eye-Stones, Ley Lines (LEY-1/2/3), and 15 MR-0 Spurs from ley_lines_scope.json (UTF-8 BOM!)
    scope_path = os.path.join(REPO, 'openworld', 'ley_lines_scope.json')
    SD = json.load(open(scope_path, encoding='utf-8-sig'))
    megaliths = []
    for m in SD.get('megaliths', []):
        if m.get('mr') != 'MR-0':
            continue
        px, py = m['px']
        mx, mz = _px_to_m(px, py)
        row = dict(m)
        row['x'] = mx
        row['z'] = mz
        row['m'] = _sample_h(E, px, py) if x0 <= px < x1 and y0 <= py < y1 else float(m.get('elev_m', 3000))
        row['yaw'] = round(math.radians(float(m.get('az_deg', 66.0))), 4)
        if m.get('sight_to'):
            sx, sz = _px_to_m(m['sight_to'][0], m['sight_to'][1])
            row['sight_x'] = sx
            row['sight_z'] = sz
        megaliths.append(row)

    eye_stones = []
    for e in SD.get('eye_stones', []):
        if e.get('mr') != 'MR-0':
            continue
        px, py = e['px']
        ex, ez = _px_to_m(px, py)
        row = dict(e)
        row['x'] = ex
        row['z'] = ez
        row['m'] = _sample_h(E, px, py)
        row['yaw'] = round(math.radians(float(e.get('az_deg', 66.0))), 4)
        if e.get('sight_to'):
            sx, sz = _px_to_m(e['sight_to'][0], e['sight_to'][1])
            row['sight_x'] = sx
            row['sight_z'] = sz
        eye_stones.append(row)

    ley_lines = []
    for ll in SD.get('ley_lines', []):
        ch = ll.get('chord') or []
        if len(ch) != 2:
            continue
        clipped = _clip_segment(ch[0][0], ch[0][1], ch[1][0], ch[1][1], x0, y0, x1 - 0.01, y1 - 0.01)
        if not clipped:
            continue
        x_a, z_a = _px_to_m(clipped[0][0], clipped[0][1])
        x_b, z_b = _px_to_m(clipped[1][0], clipped[1][1])
        ley_lines.append(dict(
            id=ll['id'],
            name=ll['name'],
            color=ll['color'],
            node_ids=ll.get('node_ids', []),
            px=clipped,
            x0=x_a, z0=z_a, x1=x_b, z1=z_b,
        ))

    ley_spurs = []
    in_b = lambda pt: (x0 <= pt[0] <= x1) and (y0 <= pt[1] <= y1)
    for idx, sp in enumerate(SD.get('ley_spurs', [])):
        if not (in_b(sp['a']) or in_b(sp['b'])):
            continue
        clipped = _clip_segment(sp['a'][0], sp['a'][1], sp['b'][0], sp['b'][1], x0, y0, x1 - 0.01, y1 - 0.01)
        if not clipped:
            continue
        xa, za = _px_to_m(clipped[0][0], clipped[0][1])
        xb, zb = _px_to_m(clipped[1][0], clipped[1][1])
        ley_spurs.append(dict(
            id=f"spur.{idx}",
            label=sp['label'],
            color=sp['color'],
            px=clipped,
            xa=xa, za=za, ma=_sample_h(E, clipped[0][0], clipped[0][1]),
            xb=xb, zb=zb, mb=_sample_h(E, clipped[1][0], clipped[1][1]),
        ))

    return routes, apachetas, megaliths, eye_stones, ley_lines, ley_spurs


def _is_fresh():
    req = ['meta.json', 'height.png', 'wlevel.png', 'water.png', 'geology.png', 'inside.png', 'polygons.png', 'temp.png', 'rain.png']
    if not all(os.path.isfile(os.path.join(OUT, f)) for f in req):
        return False
    mpath = os.path.join(OUT, 'meta.json')
    mt = os.path.getmtime(mpath)
    deps = [
        __file__,
        os.path.join(REPO, 'openworld', 'SITES.json'),
        os.path.join(REPO, 'openworld', 'ley_lines_scope.json'),
        os.path.join(REPO, 'openworld', 'network-proposal', 'net51.json'),
        os.path.join(REPO, 'openworld', 'roads-supplement-gemini.json'),
    ]
    if any(os.path.isfile(d) and os.path.getmtime(d) > mt for d in deps):
        return False
    meta = json.load(open(mpath, encoding='utf-8'))
    return (
        len(meta.get('sites', [])) >= 15
        and len(meta.get('megaliths', [])) == 26
        and len(meta.get('eye_stones', [])) == 3
        and len(meta.get('ley_lines', [])) == 3
        and len(meta.get('ley_spurs', [])) == 15
        and len(meta.get('apachetas', [])) > 0
    )


def main():
    if '--check' in sys.argv:
        if _is_fresh():
            meta = json.load(open(os.path.join(OUT, 'meta.json'), encoding='utf-8'))
            print('godot/data/ehighlands-world fresh: %dx%d px, %d routes, %d apachetas, %d megaliths, %d eye_stones, %d leys, %d spurs'
                  % (meta['size'][0], meta['size'][1], len(meta['routes']), len(meta['apachetas']),
                     len(meta['megaliths']), len(meta['eye_stones']), len(meta['ley_lines']), len(meta['ley_spurs'])))
            return
        print('godot/data/ehighlands-world stale or incomplete; regenerating...')

    step = 1
    for i, a in enumerate(sys.argv):
        if a == '--step' and i + 1 < len(sys.argv):
            step = max(1, int(sys.argv[i + 1]))

    D = P.load()
    E, _ = P.heights(D)
    whas, wlev = P.water_levels(D)
    H, W = E.shape
    regs = P.regions()
    grid = P.grid(D)

    mask = np.zeros((H, W), bool)
    poly_idx = np.zeros((H, W), np.uint8)
    for p_i, (rid, name) in enumerate(POLYGONS, start=1):
        m = region_mask(regs, name, *grid, (H, W))
        if not m.any():
            sys.exit(f'polygon {name!r} ({rid}) resolved to no cells')
        mask |= m
        poly_idx[m] = p_i

    ys, xs = np.nonzero(mask)
    x0 = max(0, int(xs.min()) - PAD_PX)
    x1 = min(W, int(xs.max()) + 1 + PAD_PX)
    y0 = max(0, int(ys.min()) - PAD_PX)
    y1 = min(H, int(ys.max()) + 1 + PAD_PX)
    box = (x0, y0, x1, y1)

    sub = E[y0:y1:step, x0:x1:step]
    wsub = whas[y0:y1:step, x0:x1:step]
    msub = mask[y0:y1:step, x0:x1:step]
    lo, hi = float(np.nanmin(sub)), float(np.nanmax(sub))

    os.makedirs(OUT, exist_ok=True)
    h16 = np.clip((sub - lo) / max(1.0, hi - lo) * 65535.0, 0, 65535).astype(np.uint16)
    Image.frombytes('I;16', (h16.shape[1], h16.shape[0]), h16.astype('<u2').tobytes()).save(os.path.join(OUT, 'height.png'))
    Image.fromarray((wsub * 255).astype(np.uint8), mode='L').save(os.path.join(OUT, 'water.png'))
    wl = np.asarray(wlev, dtype=float)[y0:y1:step, x0:x1:step]
    wl16 = np.where(wsub, np.clip((wl - lo) / max(1.0, hi - lo) * 65535.0, 1, 65535), 0).astype(np.uint16)
    Image.frombytes('I;16', (wl16.shape[1], wl16.shape[0]), wl16.astype('<u2').tobytes()).save(os.path.join(OUT, 'wlevel.png'))

    GJ = json.load(open(os.path.join(REPO, 'kits', 'resources', 'data', 'geology-gemini.json'), encoding='utf-8'))
    gw, gh, gcell = int(GJ['grid']['w']), int(GJ['grid']['h']), float(GJ['grid']['cell_km'])

    def glayer(name):
        raw = GJ['layers'].get(name)
        if raw is None:
            return np.zeros((gh, gw), dtype=np.uint8)
        b = np.frombuffer(base64.b64decode(raw), dtype=np.uint8)
        return np.repeat(b[1::2], b[0::2].astype(np.int32) + 1).reshape(gh, gw)

    def at(name):
        a = glayer(name)
        ys_g = np.clip((np.arange(y0, y1, step) * KM_PER_PX / gcell).astype(int), 0, gh - 1)
        xs_g = np.clip((np.arange(x0, x1, step) * KM_PER_PX / gcell).astype(int), 0, gw - 1)
        return a[np.ix_(ys_g, xs_g)].astype(float)

    stone, impact, iron = at('stone'), at('impactite'), at('iron')
    tuff, lime, halite, saltp = at('tuff'), at('limestone'), at('halite'), at('saltpeter')
    gy_, gx_ = np.gradient(sub, M_PER_PX * step)
    gslope = np.hypot(gx_, gy_)
    fam = np.zeros(sub.shape, dtype=np.uint8)
    fam[(stone >= 120) & (gslope < 0.14)] = LANDFORMS.index('mesa')
    fam[(iron >= 140) & (stone >= 90) & (gslope < 0.10)] = LANDFORMS.index('pedestal')
    fam[(impact >= 170) & (gslope < 0.30)] = LANDFORMS.index('breccia')
    fam[tuff >= 60] = LANDFORMS.index('hoodoo')
    fam[lime >= 90] = LANDFORMS.index('karst')
    fam[((halite >= 60) | (saltp >= 190)) & (gslope < 0.05)] = LANDFORMS.index('evaporite')
    fam[gslope >= 0.30] = LANDFORMS.index('tor')
    fam[wsub] = 0
    Image.fromarray(fam, mode='L').save(os.path.join(OUT, 'geology.png'))
    famcount = {LANDFORMS[i]: int((fam == i).sum()) for i in range(len(LANDFORMS))}

    Image.fromarray((msub * 255).astype(np.uint8), mode='L').save(os.path.join(OUT, 'inside.png'))
    Image.fromarray(poly_idx[y0:y1:step, x0:x1:step].astype(np.uint8), mode='L').save(os.path.join(OUT, 'polygons.png'))

    for key, name in (('tm', 'temp.png'), ('p', 'rain.png')):
        raw = D.get(key)
        if isinstance(raw, str):
            im = Image.open(io.BytesIO(base64.b64decode(raw)))
            a = np.asarray(im.convert('L'))
            Image.fromarray(a[y0:y1:step, x0:x1:step].astype(np.uint8), mode='L').save(os.path.join(OUT, name))

    # Collect sites (11 settlements from SITES.json + scale-model landmarks/outposts in e highlands + 4 gates)
    S = json.load(open(os.path.join(REPO, 'openworld', 'SITES.json'), encoding='utf-8'))
    pin = {d0['id']: d0 for d0 in P.settlements()}
    sites = []
    seen_ids = set()
    for sid, row in S['sites'].items():
        if row.get('region') != REGION:
            continue
        m = pin.get(sid)
        px, py = (m['px'], m['py']) if m else (row.get('px'), row.get('py'))
        if px is None:
            continue
        sx, sz = _px_to_m(px, py)
        polity = 'talei' if sid.startswith('stalei') else 'guari'
        sites.append(dict(
            id=sid,
            name=(m or row).get('name', sid),
            type=row.get('type', 'town'),
            polity=polity,
            px=px, py=py,
            x=sx, z=sz,
            m=_sample_h(E, px, py),
            reach_km=row.get('reach_km'),
        ))
        seen_ids.add(sid)

    for d0 in P.settlements():
        did = d0.get('id', '')
        px, py = d0['px'], d0['py']
        if did in seen_ids or not (x0 <= px < x1 and y0 <= py < y1):
            continue
        if not mask[int(round(py)), int(round(px))]:
            continue
        sx, sz = _px_to_m(px, py)
        sites.append(dict(
            id=did,
            name=d0.get('name', did),
            type=d0.get('type', 'outpost'),
            polity='highlands',
            px=px, py=py,
            x=sx, z=sz,
            m=_sample_h(E, px, py),
        ))
        seen_ids.add(did)

    for g in BORDER_GATES:
        sx, sz = _px_to_m(g['px'], g['py'])
        sites.append(dict(
            id=g['id'], name=g['name'], type='gate', polity=g['polity'],
            px=g['px'], py=g['py'], x=sx, z=sz, m=_sample_h(E, g['px'], g['py']),
        ))

    sites.sort(key=lambda s: s['id'])
    sites_by_name = {s['name']: s for s in sites}

    routes, apachetas, megaliths, eye_stones, ley_lines, ley_spurs = _network_and_megaliths(E, whas, box, sites_by_name)

    meta = dict(
        region=REGION,
        note='Eastern Highlands polygon (`e highlands`) at %g km/px' % (KM_PER_PX * step),
        box_px=list(box),
        step=step,
        m_per_sample=M_PER_PX * step,
        origin_px=ORIGIN_PX,
        size=[int(sub.shape[1]), int(sub.shape[0])],
        km=[round(sub.shape[1] * KM_PER_PX * step), round(sub.shape[0] * KM_PER_PX * step)],
        height=dict(lo=round(lo, 1), hi=round(hi, 1)),
        landforms=LANDFORMS,
        landform_counts=famcount,
        inside_pct=round(100.0 * float(msub.mean()), 1),
        origin_offset_m=[(x0 - ORIGIN_PX[0]) * M_PER_PX, (y0 - ORIGIN_PX[1]) * M_PER_PX],
        polygons=[dict(id=i, name=n) for i, n in POLYGONS],
        sites=sites,
        weather=WEATHER,
        routes=routes,
        apachetas=apachetas,
        megaliths=megaliths,
        eye_stones=eye_stones,
        ley_lines=ley_lines,
        ley_spurs=ley_spurs,
        temp_offset_c=-90,
        rain_per_byte=4000.0 / 255.0,
    )
    with open(os.path.join(OUT, 'meta.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
        f.write('\n')

    hw_n = sum(1 for r in routes if r.get('kind') in ('highway', 'dirt_road', 'bore'))
    tr_n = sum(1 for r in routes if r.get('kind') == 'trail')
    print('godot/data/ehighlands-world: %dx%d samples (%dx%d km), heights %.0f..%.0f m, %.1f%% inside `e highlands`, '
          '%d sites, %d highway/road runs, %d trail pieces, %d apachetas, %d megaliths, %d eye_stones, %d leys, %d spurs'
          % (sub.shape[1], sub.shape[0], meta['km'][0], meta['km'][1], lo, hi, meta['inside_pct'],
             len(sites), hw_n, tr_n, len(apachetas), len(megaliths), len(eye_stones), len(ley_lines), len(ley_spurs)))


if __name__ == '__main__':
    main()
