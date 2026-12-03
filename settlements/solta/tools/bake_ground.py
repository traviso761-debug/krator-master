#!/usr/bin/env python3
"""Solta's site ground and its pans, baked once as data for core/city (node) and Godot (settlements/solta/PLAN.md, S0).

    python settlements/solta/tools/bake_ground.py            # write godot/data/solta/ground.json and the grids
    python settlements/solta/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: metres east (x) and south (z) of the works yard, scale model px 1169,1149 (2 km north of the pin, on the
rise's south shoulder), y up in metres above sea level. Esper's grids and helpers (settlements/esper/tools/bake_ground.py,
imported, not copied):
  near  4 m cells, +-2,400 m  (1201 x 1201): the yard, the pans, the loading yard on the highway
  mid  32 m cells, +-9,600 m  (601 x 601):   the quarry, the lake's east shore, the raiders' ground
The far land is the region's own godot/data/catch-bowl/height.png (2 km samples).

What makes the ground (each step a plain function of x, z; no draw order):
  1. the scale model's heights, bicubic through its 2 km cells (Esper's `bicubic`);
  2. THE SABKHA: the model's salt-flat cells (site_survey.sabkha: under -1,100 m within 30 km of the brine), bilinear and
     smoothstepped into a crust field; where it is crust the ground is the model's smooth surface with a 0.15 m skin of
     relief (a sabkha is dead level), elsewhere seeded relief at half Esper's (the flattest ground in the Bowl);
  3. THE LAKE: the model's water at -1,158 m, its bed cut 2 m under the level wherever the model has water;
  4. THE PANS (earthworks are ground, so they are baked here): on the sabkha south of the yard, the brine running
     downhill north to south: three brine wells on the field's north edge, four concentrating ponds, the feed canal, and
     32 crystallising pans either side of the causeway; each pond's floor flat at its mean ground, every floor below the
     one that feeds it; earth bunds round every pond;
  5. THE YARD: its pad levelled on the rise; the tracks (least-cost on the mid grid, Esper's `track`): the yard to the
     pans' head, the yard to the loading yard on the highway, the yard east to the quarry.
Read-only on the model; numpy and PIL only.
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey  # noqa: E402  (the model's loader and its sabkha rule)
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, vnoise, poly_field, smoothstep, track)

OUT = os.path.join(ROOT, 'godot', 'data', 'solta')
PX, PY = 1169.0, 1149.0          # the works yard (the pin is px 1169,1150: (0, +2000) here)
M = 2000.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
LAKE = -1158.0                    # the brine's level (the model's water level there)
SEED = 20261130
YARD = (0.0, 0.0, 260.0)          # the yard's pad: centre and radius
LOADING = (-150.0, 1985.0)        # the loading yard, on Yuni's highway (py 1150), south of the pans' east head
QUARRY = (4100.0, 260.0)          # the rock salt in the rise's east end (px 1171.05, 1149.13)

# THE PANS' PLAN (local metres). The field: x -1500..-420, z 1180..1700, on the crust; the brine runs N to S
FIELD = dict(x0=-1500.0, x1=-420.0)
WELLS_Z = 1180.0                                   # the wells on the field's north edge
CONC_Z = (1200.0, 1330.0)                          # the concentrators' band: four ponds W to E, each fed from the last
CANAL_Z = (1336.0, 1346.0)                         # the feed canal along the band's foot, falling west to east then down
CRYS_ROWS = ((1352.0, 1404.0), (1408.0, 1460.0), (1476.0, 1528.0), (1532.0, 1584.0))   # two rows each side of the causeway
CAUSEWAY_Z = (1462.0, 1474.0)
CRYS_COLS = 8
BUND = 2.4                                        # a bund's crest width (m); its top 0.8 m over the higher floor beside it
BRINE = 0.32                                      # the brine's depth over a pond's floor
STEP = 0.12                                       # the least a floor stands below the one that feeds it


def bil(A, px, py):
    """bilinear on a model raster at fractional px, py (arrays)"""
    x0 = np.floor(px).astype(int)
    y0 = np.floor(py).astype(int)
    tx = px - x0
    ty = py - y0
    return (A[y0, x0] * (1 - tx) + A[y0, x0 + 1] * tx) * (1 - ty) + (A[y0 + 1, x0] * (1 - tx) + A[y0 + 1, x0 + 1] * tx) * ty


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


class Ground:
    def __init__(self):
        S = site_survey.load()
        self.E = S['E']
        self.SAB = site_survey.sabkha(S, np.zeros(S['E'].shape, bool)).astype(np.float64)
        self.WAT = (S['WHAS'] & np.isclose(np.nan_to_num(S['WLEV'], nan=0.0), LAKE, atol=2.0)).astype(np.float64)
        self.ponds = []

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    def crust(self, X, Z):
        return EB.smoothstep(0.30, 0.70, bil(self.SAB, PX + X / M, PY + Z / M))

    def lake(self, X, Z):
        return EB.smoothstep(0.25, 0.55, bil(self.WAT, PX + X / M, PY + Z / M))

    def natural(self, X, Z):
        h = self.base(X, Z)
        c = self.crust(X, Z)
        n = 3.0 * (EB.vnoise(X / 220.0, Z / 220.0, SEED) - .5) + 0.8 * (EB.vnoise(X / 45.0, Z / 45.0, SEED + 1) - .5)
        skin = 0.15 * (EB.vnoise(X / 30.0, Z / 30.0, SEED + 2) - .5)
        h = h + n * (1 - c) + skin * c
        # the yard's pad on the rise: the ground within 260 m eased to a gentle plane through its own mean
        d = np.hypot(X - YARD[0], Z - YARD[1])
        w = 1 - EB.smoothstep(YARD[2] * 0.7, YARD[2], d)
        h = h * (1 - w * 0.75) + self.base(X, Z) * (w * 0.75)
        lk = self.lake(X, Z)
        h = np.where(lk > 0, np.minimum(h, h * (1 - lk) + (LAKE - 2.0) * lk), h)
        return h

    def lay_pans(self):
        """the ponds as records: rect, floor, role and the pond that feeds it; floors at their mean ground, each below
        its feeder by STEP at least"""
        ponds = []
        x0, x1 = FIELD['x0'], FIELD['x1']
        cw = (x1 - x0) / 4.0
        for i in range(4):
            ponds.append(dict(id='so.pan.c%d' % (i + 1), role='concentrator', grade=i + 1,
                              x0=x0 + i * cw + BUND / 2, x1=x0 + (i + 1) * cw - BUND / 2, z0=CONC_Z[0], z1=CONC_Z[1],
                              feeds_from=None if i == 0 else 'so.pan.c%d' % i))
        ponds.append(dict(id='so.pan.canal', role='canal', grade=5, x0=x0, x1=x1, z0=CANAL_Z[0], z1=CANAL_Z[1], feeds_from='so.pan.c4'))
        kw = (x1 - x0) / CRYS_COLS
        for r, (za, zb) in enumerate(CRYS_ROWS):
            for c in range(CRYS_COLS):
                ponds.append(dict(id='so.pan.x%d%d' % (r + 1, c + 1), role='crystalliser', grade=6, row=r, col=c,
                                  x0=x0 + c * kw + BUND / 2, x1=x0 + (c + 1) * kw - BUND / 2, z0=za, z1=zb,
                                  feeds_from='so.pan.canal'))
        by = {}
        for p in ponds:
            xs = np.linspace(p['x0'], p['x1'], 9)
            zs = np.linspace(p['z0'], p['z1'], 7)
            XX, ZZ = np.meshgrid(xs, zs)
            g = self.natural(XX, ZZ)
            fl = float(g.mean())
            if p['feeds_from']:
                fl = min(fl, by[p['feeds_from']]['floor'] - STEP)
            p['floor'] = round(fl, 3)
            p['ground_min'] = round(float(g.min()), 2)
            p['ground_max'] = round(float(g.max()), 2)
            p['crust'] = round(float(self.crust(XX, ZZ).mean()), 3)
            by[p['id']] = p
        # the canal falls west to east along its length: give its east end the floor, its west STEP higher (drawn sloped)
        self.ponds = ponds
        return ponds

    def height(self, X, Z):
        h = self.natural(X, Z)
        if not self.ponds:
            return h
        # each pond: its floor inside (cut or filled); a bund ring round it: crest BUND wide at 0.8 m over the higher
        # floor either side, battered 1:2 to the ground
        crest = np.full(X.shape, -1e9)
        for p in self.ponds:
            inside = (X >= p['x0']) & (X <= p['x1']) & (Z >= p['z0']) & (Z <= p['z1'])
            h = np.where(inside, p['floor'], h)
            dx = np.maximum(np.maximum(p['x0'] - X, X - p['x1']), 0)
            dz = np.maximum(np.maximum(p['z0'] - Z, Z - p['z1']), 0)
            d = np.hypot(dx, dz)
            top = p['floor'] + 0.8
            ring = (~inside) & (d < BUND / 2 + 3.0)
            prof = np.where(d <= BUND / 2, top, top - (d - BUND / 2) * 0.5)
            crest = np.where(ring, np.maximum(crest, prof), crest)
        h = np.where(crest > h, crest, h)
        # the causeway: a raised track 12 m wide down the field's middle, at the crystallisers' bund height
        cz = (Z >= CAUSEWAY_Z[0]) & (Z <= CAUSEWAY_Z[1]) & (X >= FIELD['x0'] - 20) & (X <= FIELD['x1'] + 60)
        ctop = max(p['floor'] for p in self.ponds if p['role'] == 'crystalliser') + 0.8
        h = np.where(cz, ctop, h)
        return h


def bake():
    G = Ground()
    ponds = G.lay_pans()
    out = {}
    crusts = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        H = G.height(X, Z).astype(np.float32)
        out[name] = (spec, n, H)
        c = G.crust(X, Z)
        # the pans' floors are salt too; the yard's pad never is
        for p in ponds:
            inside = (X >= p['x0']) & (X <= p['x1']) & (Z >= p['z0']) & (Z <= p['z1'])
            c = np.where(inside, 1.0, c)
        c = np.where(np.hypot(X - YARD[0], Z - YARD[1]) < YARD[2], 0.0, c)
        crusts[name] = np.clip(c * 255, 0, 255).astype(np.uint8)
    nspec, nn, NH = out['near']
    mspec, mn, MH = out['mid']
    at = lambda x, z: round(float(G.height(np.array([x]), np.array([z]))[0]), 2)
    head = (FIELD['x1'] + 70.0, (CAUSEWAY_Z[0] + CAUSEWAY_Z[1]) / 2)
    tracks = {
        'pans': [[0.0, 120.0, at(0.0, 120.0)]] + EB.track(G, (0.0, 200.0), head, nspec, NH) + [[head[0] - 40, head[1], at(head[0] - 40, head[1])]],
        'loading': [[60.0, 200.0, at(60.0, 200.0)]] + EB.track(G, (60.0, 260.0), LOADING, nspec, NH),
        'quarry': [[230.0, 40.0, at(230.0, 40.0)]] + EB.track(G, (300.0, 40.0), QUARRY, mspec, MH)}
    # Yuni's highway (net51 yuni.mantis) along py 1150, z +2000 here: from the model's own points, as a polyline
    S = site_survey.load()
    hw = []
    for R in S['net']['routes']:
        if R.get('id') == 'yuni.mantis':
            for p in R.get('px') or []:
                x, z = (p[0] - PX) * M, (p[1] - PY) * M
                if abs(x) < MID['half'] + 4000 and abs(z) < MID['half'] + 4000:
                    hw.append([round(x, 1), round(z, 1)])
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'solta', 'from': 'settlements/solta/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'datum_m': round(float(G.base(np.array([0.0]), np.array([0.0]))[0]), 2),
            'frame': 'metres east (x) and south (z) of the works yard (px 1169,1149); y metres above sea level; Godot -Z is north',
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2), 'crust': 'near_crust.bin'},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': mspec['cell'], 'half': mspec['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2), 'crust': 'mid_crust.bin'},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            'lake': {'level_m': LAKE, 'name': 'the salt lake', 'note': 'the model\'s water at -1,158 m, its bed cut 2 m under'},
            'pin': [0.0, 2000.0],
            'yard': {'x': YARD[0], 'z': YARD[1], 'r': YARD[2]},
            'loading': {'x': LOADING[0], 'z': LOADING[1], 'y': at(*LOADING)},
            'quarry': {'x': QUARRY[0], 'z': QUARRY[1], 'y': at(*QUARRY)},
            'pans': {'brine_m': BRINE, 'bund_m': BUND, 'step_m': STEP, 'causeway': list(CAUSEWAY_Z),
                     'field': [FIELD['x0'], CONC_Z[0], FIELD['x1'], CRYS_ROWS[-1][1]],
                     'wells': [{'id': 'so.well.%d' % (i + 1), 'x': round(FIELD['x0'] + (i + 0.5) * (FIELD['x1'] - FIELD['x0']) / 4.0 - 60.0, 1),
                                'z': WELLS_Z - 6.0, 'y': at(FIELD['x0'] + (i + 0.5) * (FIELD['x1'] - FIELD['x0']) / 4.0 - 60.0, WELLS_Z - 6.0),
                                'feeds': 'so.pan.c1' if i == 0 else 'so.pan.c%d' % (i + 1)} for i in range(3)],
                     'ponds': ponds},
            'highway': {'id': 'yuni.mantis', 'name': 'Yuni\'s highway', 'pts': hw},
            'tracks': tracks,
            'raiders_camp': {'x': -6000.0, 'z': 13000.0, 'note': 'BF-05\'s sub-camp in the broken ground S and SW, off the mid grid'}}
    return meta, NH, MH, crusts


def checks(meta, NH, MH):
    bad = []
    at = lambda H, spec, x, z: float(H[int(round((z + spec['half']) / spec['cell'])), int(round((x + spec['half']) / spec['cell']))])
    ponds = {p['id']: p for p in meta['pans']['ponds']}
    for p in ponds.values():
        if p['feeds_from'] and not p['floor'] < ponds[p['feeds_from']]['floor'] - 1e-6:
            bad.append('%s stands at or above the pond that feeds it' % p['id'])
        if p['crust'] < 0.6:
            bad.append('%s is not on the sabkha (crust %.2f)' % (p['id'], p['crust']))
        if p['floor'] < LAKE + 2:
            bad.append('%s is not above the lake' % p['id'])
        cut = max(p['ground_max'] - p['floor'], p['floor'] - p['ground_min'])
        if cut > 2.2:
            bad.append('%s cuts or fills %.1f m' % (p['id'], cut))
    yard_c = np.frombuffer(meta['_crust']['near'], np.uint8).reshape(meta['near']['n'], -1)
    n = meta['near']['n']
    if yard_c[n // 2, n // 2] > 40:
        bad.append('the yard stands on the crust')
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    pin = at(NH, meta['near'], 0, 2000)
    if pin > -1100:
        bad.append('the pin stands at %.1f m, above the sabkha' % pin)
    return bad


def main(argv):
    meta, NH, MH, crusts = bake()
    meta['_crust'] = {k: v.tobytes() for k, v in crusts.items()}
    bad = checks(meta, NH, MH)
    meta.pop('_crust')
    for b in bad:
        print('FAIL ' + b)
    blob = {'near.bin': NH.astype('<f4').tobytes(), 'mid.bin': MH.astype('<f4').tobytes(),
            'near_crust.bin': crusts['near'].tobytes(), 'mid_crust.bin': crusts['mid'].tobytes(),
            'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)
    os.makedirs(OUT, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    P = meta['pans']['ponds']
    print('wrote godot/data/solta: near %dx%d (%.0f..%.0f m), mid %dx%d (%.0f..%.0f m); %d ponds, floors %.2f (c1) .. %.2f (crystallisers); '
          'tracks pans %d, loading %d, quarry %d pts; highway %d pts' % (
              meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'], meta['mid']['n'], meta['mid']['n'],
              meta['mid']['min'], meta['mid']['max'], len(P), P[0]['floor'], min(p['floor'] for p in P),
              len(meta['tracks']['pans']), len(meta['tracks']['loading']), len(meta['tracks']['quarry']), len(meta['highway']['pts'])))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
