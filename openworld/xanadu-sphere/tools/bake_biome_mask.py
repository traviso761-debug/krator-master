"""A biome's polygon in the Xanadu sphere's DRAWN frame, for Godot (xanadu/xa_biomes.gd): which ground is that biome's, and how far
from its border, so the open world plants and colours it as that biome's kit and eases across the border.

  python openworld/xanadu-sphere/tools/bake_biome_mask.py [--biome="opal valley"] [--cell=16] [--check]

The polygon is the model's (openworld/ehighlands/source/regions.json, scale model 5.1 px). Real metres are (px - 960,1540) x 2000;
the drawn frame is the sphere's (bake_corridor.world(world_map.K): the world map, k 20 with its footprints and lenses). The polygon's edges
are densified in real metres (every 0.1 px), carried forward to the drawn frame and rasterised there, and the signed distance to
the border is taken in drawn metres (negative inside). Written:

  godot/data/xanadu-sphere/biomes/<slug>.png   L8: 128 + d / SCALE (d the signed distance, drawn metres; 0 inside the core, 255
                                                far outside), so the border is 128 and +-127 x SCALE metres are resolved
  godot/data/xanadu-sphere/biomes/<slug>.json  the box (sphere frame, drawn metres), the cell, SCALE, the biome's neighbours along
                                                the border (by length), and the kit's station sites in the drawn frame

--check: the round trip (each station's px inside the polygon reads inside; a point 5 km out of it reads outside; the border
sampled at its vertices reads within a cell of 128), with negatives.
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_corridor as BC              # noqa: E402  (bake_xanadu_ground reads --box= at import)
sys.argv = _argv

REGIONS = os.path.join(ROOT, 'openworld', 'ehighlands', 'source', 'regions.json')
OUT_DIR = os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere', 'biomes')
PX0 = (960.0, 1540.0)
M_PER_PX = 2000.0
SCALE = 16.0                            # drawn metres a byte step
MARGIN = 3000.0                         # drawn metres round the polygon's box

# the kits' station sites (scale model 5.1 px; biomes/<kit>/PLAN.md section 6)
STATIONS = {
    'opal valley': {'glacier': (1124, 1676), 'upperbed': (1082, 1672), 'middlebed': (1038, 1662),
                    'lowerbed': (998, 1646), 'riftmouth': (972, 1636)},
    # God's Hearth (biomes/godshearth PLAN.md section 7), from the North Wall's bench down to the Spillway: the Grove is the
    # testbed's ventgrove (the climaxgrove page), the terraces a view on the Hot Lake's page, on its sinter shore
    'godshearth': {'amberheadwall': (848, 1375), 'ventgrove': (836, 1388), 'prismbasin': (842, 1394),
                   'terraces': (844, 1396), 'xanaduspill': (848, 1422)},     # the Spillway's pin (845, 1422) lies on the
                   # tail's west edge (the polygon's spike 845,1408-845,1451-854,1411): its station drawn mid-tail, 3 px east
    # Oidong (biomes/oidong/PLAN-STATIONS.md): the valley floor, the passes' shelf, the Cold Hearths' vent; the Lotus Mirror
    # is Longsong's Rock and its pool, on the apron south of the east lake (Longsong's pin)
    'Oidong Valley': {'valley': (1080, 1595), 'passes': (1212, 1637), 'hearths': (1186, 1591), 'lotus-mirror': (1226, 1626)},
    # the High Rift (biomes/highrift/PLAN.md section 6): the Caldron is the "valley" station (dist/highrift.html)
    'High Rift': {'valley': (1358, 1661), 'mirror': (1430, 1630), 'wedge': (1457, 1660), 'coulee': (1452, 1684),
                  'gjar': (1572, 1643)},
}


# THE TWINS' AND THE CATCH'S TESTBED STATIONS (godot/tools/export_biome_testbed.py; xanadu/xa_twins_sites.gd builds each with
# its own builder on its site). A station is a box on a station page, whose frame is the page's site (metres east and south of
# it, 2,000 m a px): the station's site is the page's site plus its box's centre (station_meta.json "box"). The Twins' pages'
# sites are 5.1 px (biomes/twins/stations/*/44a-host-station.js); the Catch's sand-sea, fan, lake and oasis pages are on the
# 4.21 canvas (their 45b-host-stage.js site; 5.1 = + the model's legacy_shift 272, 330), the gills-candles page on 5.1. The
# five oases are the testbed's views of them on whichever page; each stands at its own pin (biomes/catch/src/
# 50-biome-catch-species.js, 5.1 px), the station's box centred there
TESTBED = os.path.join(ROOT, 'godot', 'data', 'biome-testbed')


def _box_centre(kit, sid):
    b = json.load(open(os.path.join(TESTBED, kit, sid, 'station_meta.json'), encoding='utf-8'))['box']
    return (0.5 * (b[0] + b[2]), 0.5 * (b[1] + b[3]))


def _page_station(kit, sid, site, legacy=False):
    sx, sy = site
    if legacy:
        sx, sy = sx + 272.0, sy + 330.0
    c = _box_centre(kit, sid)
    return (round(sx + c[0] / M_PER_PX, 4), round(sy + c[1] / M_PER_PX, 4))


_TW_PAGE = {'pyroduct': (980, 1467), 'catchlookout': (1056, 1462), 'brazier': (1016, 1479), 'erebustwin': (1042, 1498),
            'shroudvale': (968, 1442), 'lavasump': (992, 1465)}
_TW_ON = {'route-a-choke-portal': 'pyroduct', 'route-a-first-breath': 'pyroduct', 'route-a-tally-hall': 'pyroduct',
          'route-a-north-arch': 'catchlookout', 'route-b-sinter-gate': 'catchlookout', 'route-b-catch-lookout': 'catchlookout',
          'route-b-mud-kettle': 'brazier', 'route-b-brazier': 'brazier', 'route-b-brimstone-tarn': 'brazier',
          'erebus-rime-twin': 'erebustwin', 'trap-shroud-vale': 'shroudvale', 'trap-red-cistern': 'lavasump'}
CATCH_OASES = {'kolli': (1058, 1367), 'arfwai': (1090, 1387), 'stair': (1106, 1442), 'bitta': (1088, 1455), 'lasso': (1083, 1474)}
_CT_STOPS = {'salt-al-ban': ((763, 1062), True), 'sand-sea': ((783, 1056), True), 'white-dragon': ((763, 1062), True),
             'gills-candles': ((1015, 1430), False)}


def _testbed_stations():
    if os.path.isdir(TESTBED):
        STATIONS['twins'] = {s: _page_station('twins', s, _TW_PAGE[p]) for s, p in _TW_ON.items()}
        STATIONS['the catch'] = dict(CATCH_OASES)
        STATIONS['the catch'].update({s: _page_station('catch', s, site, lg) for s, (site, lg) in _CT_STOPS.items()})


_testbed_stations()
# stations a kit sets on its border, on the neighbour's side of the polygon's line: the Catch-Lookout page's three (the Twins'
# ledge over the Catch's scarp, px 1056,1462) lie on "the catch" polygon; the check holds them within 1 km (drawn) of it
EDGE_STATIONS = {'twins': {'route-a-north-arch', 'route-b-sinter-gate', 'route-b-catch-lookout'}}

# THE INVERSE MAP over a polygon's drawn box (--inverse; the Twins' relief, xanadu/xa_twins.gd): the real point (scale model 5.1
# px) under each node of a grid of INV_CELL drawn metres, little-endian float32 pairs (px, py) row by row, <slug>.inv.f32
INV_CELL = 128.0


def arg(name, default):
    for a in sys.argv[1:]:
        if a.startswith('--' + name + '='):
            return a.split('=', 1)[1]
    return default


def polygons():
    R = json.load(open(REGIONS, encoding='utf-8'))
    out = {}
    for r in R:
        if r.get('kind') != 'biome':
            continue
        P = r['points']
        P = json.loads(P) if isinstance(P, str) else P
        out[r['name']] = np.asarray(P, float)
    return out


def dense(P, step=0.1):
    pts = []
    n = len(P)
    for a in range(n):
        p, q = P[a], P[(a + 1) % n]
        k = max(1, int(math.ceil(np.linalg.norm(q - p) / step)))
        for t in range(k):
            pts.append(p + (q - p) * (t / k))
    return np.asarray(pts)


def to_drawn(W, px):
    rx = (px[:, 0] - PX0[0]) * M_PER_PX
    rz = (px[:, 1] - PX0[1]) * M_PER_PX
    D = np.asarray(W.forward(rx, rz))
    return np.stack([D[0], D[1]], 1)


def inside(P, x, y):
    res = np.zeros(np.shape(x), bool)
    n = len(P)
    for a in range(n):
        x1, y1 = P[a]
        x2, y2 = P[(a + 1) % n]
        c = ((y1 > y) != (y2 > y)) & (x < (x2 - x1) * (y - y1) / ((y2 - y1) + 1e-12) + x1)
        res ^= c
    return res


def main():
    name = arg('biome', 'opal valley')
    cell = float(arg('cell', '16'))
    slug = name.replace(' ', '_').lower()
    polys = polygons()
    P = polys[name]
    W = BC.world(BC.WM.K)
    Dp = to_drawn(W, dense(P))
    lo = np.floor((Dp.min(0) - MARGIN) / cell) * cell
    hi = np.ceil((Dp.max(0) + MARGIN) / cell) * cell
    nx, nz = int((hi[0] - lo[0]) / cell), int((hi[1] - lo[1]) / cell)
    # rasterised at 4x and reduced: the border's cells read their share
    ss = 4
    im = Image.new('L', (nx * ss, nz * ss), 0)
    ImageDraw.Draw(im).polygon([((x - lo[0]) / cell * ss, (z - lo[1]) / cell * ss) for x, z in Dp], fill=255)
    ins = np.asarray(im.resize((nx, nz), Image.BOX), float) / 255.0 >= 0.5
    d_out = ndimage.distance_transform_edt(~ins) * cell
    d_in = ndimage.distance_transform_edt(ins) * cell
    sd = np.where(ins, -(d_in - 0.5 * cell), d_out - 0.5 * cell)
    enc = np.clip(np.round(128.0 + sd / SCALE), 0, 255).astype(np.uint8)
    os.makedirs(OUT_DIR, exist_ok=True)
    Image.fromarray(enc, 'L').save(os.path.join(OUT_DIR, slug + '.png'))
    # the neighbours along the border: the other polygons a step outside each border vertex falls in (real px)
    nb = {}
    Pd = dense(P, 0.5)
    c = Pd.mean(0)
    for p in Pd:
        o = p + (p - c) / (np.linalg.norm(p - c) + 1e-9) * 1.5
        hit = ''
        for nm, Q in polys.items():
            if nm != name and inside(Q, np.array([o[0]]), np.array([o[1]]))[0]:
                hit = nm
                break
        nb[hit or '(none)'] = nb.get(hit or '(none)', 0) + 1
    st = {}
    for sid, px in STATIONS.get(name, {}).items():
        d = to_drawn(W, np.asarray([px], float))[0]
        st[sid] = {'px': list(px), 'drawn': [round(float(d[0]), 1), round(float(d[1]), 1)]}
    doc = {'biome': name, 'frame': 'the sphere frame: drawn metres east and south of px 960,1540 (region scene_to_sphere)',
           'box': [float(lo[0]), float(lo[1]), float(hi[0]), float(hi[1])], 'cell': cell, 'n': [nx, nz], 'scale': SCALE,
           'encoding': 'L8: 128 + signed distance / scale (negative inside), clamped',
           'inside_cells': int(ins.sum()), 'neighbours': dict(sorted(nb.items(), key=lambda kv: -kv[1])),
           'stations': st, 'tool': 'openworld/xanadu-sphere/tools/bake_biome_mask.py'}
    if '--inverse' in sys.argv:
        doc['inverse'] = write_inverse(W, doc, slug)
    with open(os.path.join(OUT_DIR, slug + '.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(doc, f, indent=1, ensure_ascii=False)
        f.write('\n')
    print('%s: %d x %d cells of %.0f m, %d inside (%.1f km2 drawn); neighbours %s' % (
        name, nx, nz, cell, int(ins.sum()), ins.sum() * cell * cell / 1e6, doc['neighbours']))
    for sid, s in st.items():
        print('  station %-10s px %s -> drawn %s' % (sid, s['px'], s['drawn']))
    if '--check' in sys.argv:
        check(doc, enc, W, P)


def write_inverse(W, doc, slug):
    """the real point (5.1 px) under every INV_CELL node of the mask's box; the round trip (forward of it) is checked to 1 m"""
    x0, z0, x1, z1 = doc['box']
    nx = int(math.ceil((x1 - x0) / INV_CELL)) + 1
    nz = int(math.ceil((z1 - z0) / INV_CELL)) + 1
    S, T = np.meshgrid(x0 + np.arange(nx) * INV_CELL, z0 + np.arange(nz) * INV_CELL)
    rx, rz = W.inverse(S.ravel(), T.ravel())
    rx, rz = np.asarray(rx, float), np.asarray(rz, float)
    back = np.asarray(W.forward(rx, rz))
    err = float(np.max(np.hypot(back[0] - S.ravel(), back[1] - T.ravel())))
    px = PX0[0] + rx / M_PER_PX
    py = PX0[1] + rz / M_PER_PX
    out = np.stack([px, py], 1).astype('<f4')
    fn = slug + '.inv.f32'
    out.tofile(os.path.join(OUT_DIR, fn))
    print('  inverse: %d x %d nodes of %.0f m, the round trip within %.3f m drawn -> %s' % (nx, nz, INV_CELL, err, fn))
    if err > 1.0:
        sys.exit('bake_biome_mask: the inverse map does not round-trip (%.2f m)' % err)
    return {'file': fn, 'x0': x0, 'z0': z0, 'cell': INV_CELL, 'n': [nx, nz], 'round_trip_m': round(err, 4),
            'encoding': 'little-endian float32 (px, py) per node, rows along x, scale model 5.1 px'}


def sample(doc, enc, x, z):
    i = int((x - doc['box'][0]) / doc['cell'])
    j = int((z - doc['box'][1]) / doc['cell'])
    if i < 0 or j < 0 or i >= doc['n'][0] or j >= doc['n'][1]:
        return 255.0 * doc['scale']
    return (float(enc[j, i]) - 128.0) * doc['scale']


def check(doc, enc, W, P):
    fails = 0

    def ok(label, cond, detail):
        nonlocal fails
        print('%s  %s  (%s)' % ('PASS' if cond else 'FAIL', label, detail))
        if not cond:
            fails += 1
    st = doc['stations']
    edge = EDGE_STATIONS.get(doc['biome'], set())
    din = [sample(doc, enc, *s['drawn']) for k, s in st.items() if k not in edge]
    ok('every station reads inside', all(d < 0 for d in din), ', '.join('%.0f' % d for d in din))
    if edge:
        de = [sample(doc, enc, *st[k]['drawn']) for k in sorted(edge)]
        ok('  the stations past its edge (%s) within 1 km of it' % ', '.join(sorted(edge)), all(0 <= d < 1000.0 for d in de),
           ', '.join('%.0f' % d for d in de))
    c = P.mean(0)
    far = []
    for s in st.values():
        px = np.asarray(s['px'], float)
        o = px + (px - c) / (np.linalg.norm(px - c) + 1e-9) * 80.0
        if not inside(P, np.array([o[0]]), np.array([o[1]]))[0]:
            d = to_drawn(W, o[None, :])[0]
            far.append(sample(doc, enc, d[0], d[1]))
    ok('  negative: 80 px out from a station, outside', len(far) > 0 and all(d > 0 for d in far), ', '.join('%.0f' % d for d in far))
    Dv = to_drawn(W, P)
    bd = [abs(sample(doc, enc, x, z)) for x, z in Dv]
    ok('the border at its vertices within two cells of 0', max(bd) <= 2.0 * doc['cell'] + doc['scale'], 'worst %.0f m' % max(bd))
    ok('  negative: the vertices shifted 2 km read off the border', np.median([abs(sample(doc, enc, x + 2000.0, z)) for x, z in Dv]) > 200.0,
       'median %.0f m' % np.median([abs(sample(doc, enc, x + 2000.0, z)) for x, z in Dv]))
    print('%d failed' % fails)
    sys.exit(1 if fails else 0)


if __name__ == '__main__':
    main()
