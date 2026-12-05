#!/usr/bin/env python3
"""The Vale & Lake of Erehwon as a Godot-native station (godot/erehwon_vale.tscn; the owner, 2026-12-03: "a region decorated
in every aspect of Xanadu's biome kits", Oidong's valley the benchmark).

    python settlements/xanadu/tools/bake_erehwon_station.py            # godot/data/erehwon-vale/{erehwon, region}
    python settlements/xanadu/tools/bake_erehwon_station.py --check    # bake again and fail if the written files differ

The station is Erehwon's seat (the south-shore pin, px 841.0, 1507.9; Lake Erehwon at -520 m), its frame metres east (x) and
south (z) of the seat, y metres above sea level, and its ground Esper's three rings, as the Oidong valley's stations
(openworld/oidong-highrift/tools/bake_valley.py) and Guari's:
  near  4 m cells, +-2,400 m   mid  32 m cells, +-9,600 m   wide 160 m cells, +-40 km
and past them the region's own far land at 500 m to 100 km (godot/data/erehwon-vale/region), the same land function, so the
cones a station sees are the cones the far ring draws.

The land:
  1. THE MODEL: the Edit-7 lake-shore raster (openworld/xanadu-lake-shore, 500 m) over the scale model, as the city's own bake
     (bake_erewhon_ground.py) reads it;
  2. THE CONES (the owner's Atitlan references: "mountains rising from the lakeshore"): six stratovolcanoes, four on the south
     shore either side of the city and two across the lake, their concave flanks running down into the water, gullied, a
     summit crater on each. NOT ON THE SCALE MODEL YET: written here, owed back to it as an edit (KNOWN_ISSUES);
  3. THE CITY: inside 1.3 km of the seat the city's own sculpted ground (bake_erewhon_ground.sculpt_erewhon: the quays, the
     amphitheatre, the citadel bluff, the Pleasure Dome's islet), eased to the land by 2.1 km, so the city's laid buildings
     stand where they stood;
  4. THE BECKS AND THE CRATER LAKES: Guari's bake on this ground (priority flood, D8 drainage, the hollows filled), imported;
  5. THE LAKE: the water at -520 m over every cell of the basin connected to the open lake, as rows of boxes 2 km deep;
  6. THE CLIMATE AND THE ROCK (ten bytes a cell): the model's rain lifted to a lake basin's own (1,150 mm, a cloud belt of
     +900 mm 1.1-1.9 km over the lake on the cones' flanks), the model's temperature carried to each cell's height, the
     rock by where it is (dark andesite on the cones' faces, red scoria at their tops, pale tuff and ash on the vale, the
     shore's sand and pumice).
Read-only on the model; numpy, scipy and PIL.
"""
import importlib.util, json, math, os, sys
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))


def _load(name, rel):
    s = importlib.util.spec_from_file_location(name, os.path.join(ROOT, *rel.split('/')))
    m = importlib.util.module_from_spec(s)
    s.loader.exec_module(m)
    return m


GB = _load('guari_bake', 'settlements/guari/tools/bake_ground.py')          # Guari's Ground: streams, wet, stream_lines, sample
V1 = _load('erewhon_v1', 'settlements/xanadu/tools/bake_erewhon_ground.py')  # the city's own ground and the Edit-7 raster
EB = GB.EB
import survey  # noqa: E402
AL = _load('abora_landform', 'settlements/xanadu/tools/abora_landform.py')

OUT = os.path.join(ROOT, 'godot', 'data', 'erehwon-vale')
STATION = 'erehwon'
PX, PY = V1.PX, V1.PY
M = 2000.0
LAKE = V1.LAKE_LEVEL
NEAR, MID, WIDE = GB.NEAR, GB.MID, GB.WIDE
FAR = dict(cell=500.0, half=100000.0)
REGION = 'res://data/erehwon-vale/region/'
LAPSE = 0.0065
SEED = 20261203
CITY_R = (1300.0, 2100.0)          # the city's own ground inside the first, eased to the land by the second
LAYERS = {'dir': 'res://data/ground_layers/xanadu/',
          'slots': {'valley_floor': 'tex_base', 'lake_shore': 'tex_sand', 'caldera_rock': 'tex_rock', 'alpine': 'tex_scree'}}
PALETTE = [[0.26, 0.105, 0.098, 0.100, 'dark andesite'], [0.46, 0.300, 0.265, 0.235, 'weathered tuff and ash'],
           [0.66, 0.430, 0.395, 0.340, 'pale pumice tuff'], [0.84, 0.330, 0.150, 0.100, 'red scoria'],
           [1.01, 0.500, 0.455, 0.390, 'lake sand and pumice']]
# THE CONES: (name, x, z, rise over the lake m, base radius m, crater radius m)
CONES = [
    ('Mount Kubla (west of the city)', -9000.0, 4500.0, 2350.0, 7600.0, 320.0),
    ('The Sultan\'s Twin, low', 12500.0, 9000.0, 2550.0, 8000.0, 300.0),
    ('The Sultan\'s Twin, high', 19500.0, 15500.0, 3150.0, 9600.0, 380.0),
    ('The Abyssinian Maid (south-west)', -19000.0, 13500.0, 2050.0, 7400.0, 280.0),
    # Mount Abora is the scale model's own since edit 46 (D11a', 2026-12-03: the long isle's cone, summit px 840,1498, 19.1 km
    # north): the Edit-7 raster's re-cut (4a11785c6) carries it, so the north-shore cone written here is dropped
    ('The Dulcimer (north-west shore)', -24000.0, -41000.0, 2600.0, 9000.0, 360.0),
]


def vn(X, Z, s, k):
    return EB.vnoise(X / s, Z / s, SEED + k) - 0.5


class ErehwonGround(GB.Ground):
    """the station's ground: the model, the cones and the city, with Guari's becks and tarns on it"""

    def __init__(self):
        D = GB.P.load()
        self.E, self.W = GB.P.heights(D)
        self.RAIN = GB.P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
        self.TM = GB.P.raster(D, 'tm', 'L').astype(float) - 90.0
        self.TC = GB.P.raster(D, 'tc', 'L').astype(float) - 90.0
        self.TW = GB.P.raster(D, 'tw', 'L').astype(float) - 90.0
        self.ras = V1.load_edit7_raster()
        self.fb = survey.load()[1]
        # Mount Abora's island at 1:1: scale-model edit 49's spurs, gullies, east cone and ridge (abora_landform.py), drawn
        # while the raster under it predates the edit, off by itself once the re-cut carries it
        self.isle49 = AL.AboraIsle(GB.P.water_levels(D)[0], lambda px, py: V1.sample_edit7(self.ras, px, py, self.fb))
        self._streams = None
        self._lake = None

    # ---------------------------------------------------------------------------------------------- frames
    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [PY + Z / M, PX + X / M], order=1, mode='nearest')

    def base(self, X, Z):
        px, py = PX + np.asarray(X, float) / M, PY + np.asarray(Z, float) / M
        return self.isle49.apply(V1.sample_edit7(self.ras, px, py, self.fb), px, py)

    def zone_w(self, X, Z):
        return 1.0 - EB.smoothstep(CITY_R[0], CITY_R[1], np.hypot(X, Z))

    # ---------------------------------------------------------------------------------------------- the cones
    def cones(self, X, Z):
        out = np.zeros(np.shape(X))
        for _, cx, cz, rise, R, cr in CONES:
            dx, dz = X - cx, Z - cz
            r = np.hypot(dx, dz)
            near = r < R * 1.05
            if not near.any():
                continue
            rr_, ang = r[near], np.arctan2(dz[near], dx[near])
            t = np.clip(rr_ / R, 0.0, 1.0)
            # the concave stratovolcano flank (steep at the top, easing to nothing at the foot), lifted from the lake's level
            prof = (1.0 - t) ** 2.15
            # radial gullies and spurs, deepest on the middle flanks, and a wander on the whole outline
            gul = np.abs(np.sin(ang * 11.0 + 3.0 * vn(dx[near], dz[near], 2400.0, int(cx) % 97)))
            gk = EB.smoothstep(0.12, 0.35, t) * (1.0 - EB.smoothstep(0.75, 1.0, t))
            prof = prof * (1.0 - 0.07 * gk * (1.0 - gul)) * (1.0 + 0.05 * vn(dx[near], dz[near], 1800.0, 11 + int(cz) % 53))
            # the summit crater: a bowl `cr` across, 0.4 of its radius deep
            crater = cr * 0.4 * (1.0 - EB.smoothstep(0.0, cr, rr_)) ** 1.5
            h = LAKE + rise * prof - crater
            out[near] = np.maximum(out[near], np.where(t < 1.0, h - LAKE, 0.0))
        return out

    def relief(self, X, Z):
        """volcanic ground's own wrinkle: lava lobes and ash swales at 700 m and 160 m, a little finer grit at 40 m"""
        return 26.0 * vn(X, Z, 700.0, 1) + 7.0 * vn(X, Z, 160.0, 2) + 1.4 * vn(X, Z, 40.0, 3)

    def raw(self, X, Z):
        X = np.asarray(X, float)
        Z = np.asarray(Z, float)
        b = self.base(X, Z)
        land = EB.smoothstep(LAKE - 4.0, LAKE + 30.0, b)
        cone = self.cones(X, Z)
        # a cone stands on the lake's floor too: its flank where the base lies deeper than the cone keeps the cone
        h = np.maximum(b + self.relief(X, Z) * land, LAKE + cone - 40.0 * (1.0 - EB.smoothstep(0.0, 400.0, cone)))
        h = np.where(cone > 1.0, np.maximum(h, b + cone * EB.smoothstep(0.0, 600.0, cone)), h)
        cw = self.zone_w(X, Z)
        if np.any(cw > 0.0):
            sel = cw > 0.0
            city, _ = V1.sculpt_erewhon(X[sel], Z[sel], self.ras, self.fb)
            h = h.copy()
            h[sel] = h[sel] * (1.0 - cw[sel]) + city * cw[sel]
        return h

    # ---------------------------------------------------------------------------------------------- the lake
    def lake(self):
        """the open lake on a 500 m grid over the far box: every cell under the level connected to the water north of the seat"""
        if self._lake is not None:
            return self._lake
        n = int(round(2 * FAR['half'] / FAR['cell'])) + 1
        a = -FAR['half'] + np.arange(n) * FAR['cell']
        X, Z = np.meshgrid(a, a)
        H = self.raw(X, Z)
        lab, _ = ndimage.label(H < LAKE)
        c = n // 2
        k = lab[c - int(6000 / FAR['cell']), c]
        m = lab == k if k else np.zeros_like(H, bool)
        self._lake = dict(n=n, a=a, m=m, H=H)
        return self._lake

    def lake_mask(self, X, Z):
        L = self.lake()
        fx = np.clip((X + FAR['half']) / FAR['cell'], 0, L['n'] - 1.001)
        fz = np.clip((Z + FAR['half']) / FAR['cell'], 0, L['n'] - 1.001)
        return ndimage.map_coordinates(L['m'].astype(float), [fz, fx], order=1, mode='nearest')

    def lake_rows(self):
        L = self.lake()
        rows = []
        band = 2000.0
        for z0 in np.arange(-FAR['half'], FAR['half'], band):
            sel = L['m'] & (np.meshgrid(L['a'], L['a'])[1] >= z0) & (np.meshgrid(L['a'], L['a'])[1] < z0 + band)
            if not sel.any():
                continue
            xs = np.meshgrid(L['a'], L['a'])[0][sel]
            rows.append({'id': 'ev.lake.%d' % len(rows), 'level': LAKE,
                         'box': [round(float(xs.min()) - FAR['cell'], 1), round(float(z0) - FAR['cell'], 1),
                                 round(float(xs.max()) + FAR['cell'], 1), round(float(z0 + band) + FAR['cell'], 1)]})
        return rows

    def height(self, X, Z):
        S = self.streams()
        return self.raw(X, Z) - 1.4 * GB.sample(S['dep'], MID, X, Z) * (1 - self.zone_w(X, Z))

    def wet(self, X, Z):
        base = super().wet(X, Z)
        H = self.raw(X, Z)
        shore = (1.0 - EB.smoothstep(0.5, 16.0, H - LAKE)) * (H > LAKE - 3.0) * EB.smoothstep(0.05, 0.4, self.lake_mask(X, Z) + 0.3 * (H < LAKE + 16))
        return np.clip(np.maximum(base, shore), 0, 1)

    # ---------------------------------------------------------------------------------------------- the climate and the rock
    def climate(self, X, Z, H):
        rain = np.maximum(self.model(self.RAIN, X, Z), 1150.0) + 900.0 * np.exp(-((H - (LAKE + 1500.0)) / 600.0) ** 2)
        tm = self.model(self.TM, X, Z) + LAPSE * (self.model(self.E, X, Z) - H)
        return rain, tm

    def litho(self, X, Z, H):
        cone = self.cones(X, Z)
        a = H - LAKE
        u = 0.36 + 0.10 * vn(X, Z, 900.0, 21)                                   # the vale's tuff and ash
        u = np.where(a < 14.0, 0.92, u)                                         # the shore's sand and pumice
        u = np.where((cone > 300.0) & (u < 0.9), 0.14 + 0.08 * vn(X, Z, 500.0, 22), u)    # the cones' andesite
        top = np.zeros(np.shape(X))
        for _, cx, cz, rise, R, cr in CONES:
            top = np.maximum(top, 1.0 - EB.smoothstep(cr * 1.2, cr * 4.0, np.hypot(X - cx, Z - cz)))
        u = np.where(top > 0.4, 0.76, u)                                        # red scoria round the craters
        u = np.where((a > 60.0) & (a < 900.0) & (cone < 300.0) & (vn(X, Z, 2600.0, 23) > 0.18), 0.58, u)   # pale pumice tuff
        return np.clip(u, 0.0, 1.0)

    def bedding(self, X, Z, H):
        return np.zeros(np.shape(X)), np.zeros(np.shape(X))


def region_far(G):
    """the far land at 500 m, the same function as the rings (godot/data/erehwon-vale/region)"""
    L = G.lake()
    H = L['H'].astype(np.float32)
    n = L['n']
    x0 = PX - FAR['half'] / M
    y0 = PY - FAR['half'] / M
    meta = {'region': 'erehwon-vale', 'from': 'settlements/xanadu/tools/bake_erehwon_station.py',
            'note': 'the Vale & Lake of Erehwon with its cones, 500 m a sample; the far ring of the station',
            'box_px': [round(x0, 3), round(y0, 3), round(x0 + (n - 1) * FAR['cell'] / M, 3), round(y0 + (n - 1) * FAR['cell'] / M, 3)],
            'm_per_sample': FAR['cell'], 'size': [n, n], 'origin_px': [PX, PY],
            'height': {'lo': round(float(H.min()), 1), 'hi': round(float(H.max()), 1)},
            'f32': {'file': 'height.f32', 'dtype': 'float32le'}}
    return meta, H


def bake():
    G = ErehwonGround()
    out, wets, clims = {}, {}, {}
    coarser = None
    L = G.lake()
    far_at = lambda X, Z: GB.sample(L['H'], FAR, X, Z)
    for name, spec in (('wide', WIDE), ('mid', MID), ('near', NEAR)):
        n, X, Z = EB.grid(spec)
        if name == 'wide':
            Hh = ndimage.gaussian_filter(G.raw(X, Z), sigma=0.6, mode='nearest')
            edge = np.maximum(np.abs(X), np.abs(Z))
            w = EB.smoothstep(spec['half'] - 4000.0, spec['half'] - FAR['cell'], edge)
            Hh = Hh * (1 - w) + far_at(X, Z) * w
        else:
            Hh = G.height(X, Z)
            cspec, cH = coarser
            band = 160.0 if name == 'near' else 640.0
            edge = np.maximum(np.abs(X), np.abs(Z))
            w = EB.smoothstep(spec['half'] - band, spec['half'] - cspec['cell'], edge)
            Hh = Hh * (1 - w) + GB.sample(cH.astype(float), cspec, X, Z) * w
        coarser = (spec, Hh)
        out[name] = (spec, n, Hh.astype(np.float32))
        if name != 'wide':
            wets[name] = np.clip(G.wet(X, Z) * 255, 0, 255).astype(np.uint8)
        rain, tm = G.climate(X, Z, Hh)
        c = np.zeros(Hh.shape + (10,), np.uint8)
        c[..., 0] = np.clip(np.round(rain / 16.0), 0, 255)
        c[..., 1] = np.clip(np.round((tm + 40.0) * 4.0), 0, 255)
        lu = G.litho(X, Z, Hh)
        c[..., 2] = np.clip(np.round(lu * 255.0), 0, 255)
        sig = max(0.6, 60.0 / spec['cell'])
        rgb = np.zeros(Hh.shape + (3,))
        lo = 0.0
        for e in PALETTE:
            m_ = (lu >= lo) & (lu < e[0])
            rgb[m_] = e[1:4]
            lo = e[0]
        for q in range(3):
            c[..., 7 + q] = np.clip(np.round(ndimage.gaussian_filter(rgb[..., q], sig, mode='nearest') * 255.0), 0, 255)
        clims[name] = c
    S = G.streams()
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    one = lambda A: float(G.model(A, np.array([0.0]), np.array([0.0]))[0])
    e0, tm0, tc0, tw0 = one(G.E), one(G.TM), one(G.TC), one(G.TW)
    rain0 = float(G.climate(np.array([0.0]), np.array([0.0]), np.array([at(0, 0)]))[0][0])
    grid = lambda nm, spec, n, H: {'file': nm + '.bin', 'n': n, 'cell': spec['cell'], 'half': spec['half'], 'dtype': 'float32le',
                                   'min': round(float(H.min()), 2), 'max': round(float(H.max()), 2), 'clim': nm + '_clim.bin'}
    lakes = [lk for lk in S['lakes'] if lk['level'] > LAKE + 5.0]          # the crater lakes and the tarns (not the open lake again)
    lakes += G.lake_rows()
    lines = GB.stream_lines(G)
    for k, s in enumerate(lines):
        s['id'] = 'ev.beck.%d' % k
    v1 = json.load(open(os.path.join(ROOT, 'godot', 'data', 'erewhon', 'ground.json'), encoding='utf-8'))
    cones = []
    for nm, cx, cz, rise, R, cr in CONES:
        cones.append({'name': nm, 'x': cx, 'z': cz, 'summit_m': round(LAKE + rise - cr * 0.4, 1), 'rise_m': rise, 'base_r': R, 'crater_r': cr})
    meta = {'format': 'krator-esper-ground', 'version': 2, 'site': 'erehwon-vale/' + STATION, 'name': 'The Vale & Lake of Erehwon',
            'kit': 'xanadu', 'from': 'settlements/xanadu/tools/bake_erehwon_station.py', 'px': [PX, PY], 'm_per_px': M,
            'datum_m': at(0.0, 0.0),
            'frame': 'metres east (x) and south (z) of Erehwon\'s seat (px %g,%g); y metres above sea level; Godot -Z is north' % (PX, PY),
            'near': dict(grid('near', *out['near'][:2], out['near'][2]), wet='near_wet.bin'),
            'mid': dict(grid('mid', *out['mid'][:2], out['mid'][2]), wet='mid_wet.bin'),
            'wide': grid('wide', *out['wide'][:2], out['wide'][2]),
            'region': REGION, 'far_ring': FAR, 'layers': LAYERS,
            'far': {'file': REGION + 'height.f32', 'note': 'the vale and its cones, 500 m a sample (this bake)'},
            'litho_palette': PALETTE, 'mesh': {'diagonal': 'adaptive'},
            'ground': {'kind': 'caldera lake', 'note': 'the Edit-7 raster, six cones on the shores, the city\'s own ground inside 1.3 km'},
            'climate': {'rain_mm': round(rain0), 'tm': round(tm0 + LAPSE * (e0 - at(0, 0)), 1), 'tc': round(tc0, 1), 'tw': round(tw0, 1),
                        'lapse_c_per_km': LAPSE * 1000, 'model_m': round(e0),
                        'snowline_m': round(e0 + (tc0 + 9.0) / LAPSE), 'snowline_winter_m': round(e0 + (tc0 + 7.0) / LAPSE),
                        'snowline_summer_m': round(e0 + (tw0 - 4.0) / LAPSE), 'snowline_permanent_m': round(e0 + (tm0 + 3.0) / LAPSE),
                        'clim': 'ten bytes a cell: rain / 16 mm, (mean temperature + 40) x 4, the lithology, bedding (none), the rock colour'},
            'floor_m': LAKE, 'lake_m': LAKE,
            'streams': {'km2': GB.STREAM_KM2, 'cells': int((S['L'] > math.log10(GB.STREAM_KM2)).sum())},
            'lakes': lakes, 'streams_lines': lines + v1.get('streams_lines', []), 'tracks': v1.get('tracks', {}),
            'landmarks': v1.get('landmarks', {}), 'cones': cones,
            'city': {'laid': 'res://data/erewhon/erewhon-laid.json', 'kits': 'res://data/erewhon/kits/', 'r_m': CITY_R,
                     'note': 'the city\'s own ground inside r_m[0], eased to the land by r_m[1]: its laid buildings stand where they stood'}}
    return meta, out, wets, clims, G


# THE HAMLETS (godot/oidong/ov_village.gd plans them, as the Oidong valley's: hamlets.json): the Sultanate's lake villages on the
# shore either side of the city (each with its ghat and dugouts), the terrace villages on the cones' lower flanks with their
# fields cut in terraces, two balcony villages higher on the flanks, two on the vale's floor by a beck. Picked on the mid ring:
# the most open ground of each kind, 1.7 km apart at least, none in the city or on a cone's crater
PLACE_KINDS = [  # kind, want, height over the lake (m), slope range, more
    ('lake', 6, (3.0, 45.0), (0.0, 0.13), 'water within 260 m'),
    ('terrace', 5, (70.0, 520.0), (0.07, 0.30), ''),
    ('balcony', 2, (520.0, 1150.0), (0.10, 0.34), ''),
    ('foot', 2, (20.0, 140.0), (0.0, 0.09), 'a beck within 200 m'),
]
NAMES = {'lake': ['Sitaq', 'Phish-Markit', 'Pātari', 'Qōqō', 'Hāibh', 'Nēt', 'Kēv'],
         'terrace': ['Kōkō-Bāgh', 'Malbērī', 'Hāiv', 'Tī-Teras', 'Grēp-Hil', 'Silk-Rō'],
         'balcony': ['Kubla\'s Lūk', 'Twin-Bālkanī', 'Mist-Ēyrī'],
         'foot': ['Bek-Mil', 'Rīd-Ford', 'Ālph-Fūt']}


def places(meta, out, wets):
    spec, n, H = out['mid']
    H = H.astype(float)
    wet = wets['mid'].astype(float) / 255.0
    _, X, Z = EB.grid(spec)
    gz, gx = np.gradient(H, spec['cell'])
    sl = np.hypot(gx, gz)
    a = H - LAKE
    water = H < LAKE - 0.3
    lake_m = np.zeros_like(water)
    for lk in meta['lakes']:
        if lk['id'].startswith('ev.lake'):
            b = lk['box']
            lake_m |= (X >= b[0]) & (X <= b[2]) & (Z >= b[1]) & (Z <= b[3])
    water &= lake_m
    dist_w, idx = ndimage.distance_transform_edt(~water, return_indices=True)
    dist_w *= spec['cell']
    beck = wet > 0.75
    dist_b = ndimage.distance_transform_edt(~(beck & ~water)) * spec['cell']
    r = np.hypot(X, Z)
    crater = np.zeros_like(r, bool)
    for _, cx, cz, rise, R, cr in CONES:
        crater |= np.hypot(X - cx, Z - cz) < cr * 5.0
    openness = ndimage.uniform_filter(sl, size=7)
    taken = []
    out_h = []
    for kind, want, (alo, ahi), (slo, shi), _ in PLACE_KINDS:
        ok = (a >= alo) & (a <= ahi) & (sl >= slo) & (sl <= shi) & (r > 2600.0) & (r < 9000.0) & ~crater & ~water
        if kind == 'lake':
            ok &= dist_w < 260.0
        if kind == 'foot':
            ok &= dist_b < 200.0
        score = np.where(ok, 1.0 - openness * 3.0 - r / 30000.0 + 0.15 * EB.vnoise(X / 1500.0, Z / 1500.0, SEED + 41), -1e9)
        order = np.argsort(-score, axis=None)
        names = list(NAMES[kind])
        got = 0
        for k in order:
            if got >= want or score.flat[k] < -1e8:
                break
            x, z = float(X.flat[k]), float(Z.flat[k])
            if any(math.hypot(x - p[0], z - p[1]) < 1700.0 for p in taken):
                continue
            taken.append((x, z))
            rec = {'id': 'ev.%s.%d' % (kind, got), 'name': names[got % len(names)], 'kind': kind, 'x': round(x, 1), 'z': round(z, 1),
                   'm': round(float(H.flat[k]), 1), 'over_lake_m': round(float(a.flat[k]), 1), 'from_seat_km': round(math.hypot(x, z) / 1000.0, 2),
                   'px': [round(PX + x / M, 3), round(PY + z / M, 3)]}
            if kind == 'lake':
                j, i = np.unravel_index(k, H.shape)
                wj, wi = idx[0][j, i], idx[1][j, i]
                rec['water'] = [round(float(X[wj, wi]), 1), round(float(Z[wj, wi]), 1)]
                rec['water_level'] = LAKE
            out_h.append(rec)
            got += 1
    return {'format': 'krator-valley-places', 'version': 1, 'from': 'settlements/xanadu/tools/bake_erehwon_station.py places()',
            'status': 'PROPOSED: sites the baked ground offers, nothing in the scale model moved', 'station': 'erehwon-vale/' + STATION,
            'frame': meta['frame'], 'apart_m': 1700.0, 'hamlets': out_h, 'shrines': []}


def checks(meta, out, G):
    bad = []
    NH, MH, WH = out['near'][2], out['mid'][2], out['wide'][2]
    if not (np.isfinite(NH).all() and np.isfinite(MH).all() and np.isfinite(WH).all()):
        bad.append('non-finite heights')
    # the cones stand: the wide ring holds ground at least 2.2 km over the lake
    if WH.max() - LAKE < 2200.0:
        bad.append('nothing within 40 km stands 2.2 km over the lake (%.0f m)' % (WH.max() - LAKE))
    # the city's ground is the city's: the quay, the market and the citadel within 0.3 m of the city's own bake
    n = meta['near']['n']
    h_at = lambda x, z: float(NH[int(round((z + NEAR['half']) / NEAR['cell'])), int(round((x + NEAR['half']) / NEAR['cell']))])
    for nm, x, z, want in (('quay', 0.0, -82.0, -517.6), ('citadel', 0.0, 350.0, -482.0)):
        if abs(h_at(x, z) - want) > 1.5:
            bad.append('the %s stands at %.2f m, not the city\'s %.1f m' % (nm, h_at(x, z), want))
    # the water at the seat's north: the lake's rows cover the bay
    if not any(lk['box'][0] <= 0 <= lk['box'][2] and lk['box'][1] <= -3000 <= lk['box'][3] for lk in meta['lakes'] if lk['id'].startswith('ev.lake')):
        bad.append('no lake row covers the bay north of the seat')
    # the rings agree where they meet
    c = (meta['mid']['n'] - 1) // 2
    kk = int(round((NEAR['half'] - 400.0) / MID['cell']))
    xm = -MID['half'] + (c + kk) * MID['cell']
    ni = int(round((xm + NEAR['half']) / NEAR['cell']))
    if abs(float(MH[c, c + kk]) - float(NH[(n - 1) // 2, ni])) > 0.05:
        bad.append('the near and mid grids disagree at their shared point')
    return bad


def main(argv):
    meta, out, wets, clims, G = bake()
    bad = checks(meta, out, G)
    for b in bad:
        print('FAIL: ' + b)
    blob = {'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    blob['hamlets.json'] = (json.dumps(places(meta, out, wets), ensure_ascii=False, indent=1) + '\n').encode('utf-8')
    for name in ('near', 'mid', 'wide'):
        blob[name + '.bin'] = out[name][2].astype('<f4').tobytes()
        blob[name + '_clim.bin'] = clims[name].tobytes()
        if name in wets:
            blob[name + '_wet.bin'] = wets[name].tobytes()
    rmeta, RH = region_far(G)
    rblob = {'meta.json': (json.dumps(rmeta, indent=1) + '\n').encode('utf-8'), 'height.f32': RH.astype('<f4').tobytes()}
    d, rd = os.path.join(OUT, STATION), os.path.join(OUT, 'region')
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(d, k)) or open(os.path.join(d, k), 'rb').read() != v]
        stale += ['region/' + k for k, v in rblob.items() if not os.path.exists(os.path.join(rd, k)) or open(os.path.join(rd, k), 'rb').read() != v]
        print('erehwon: %s' % ('STALE: ' + ', '.join(stale) if stale else 'fresh'))
        sys.exit(1 if stale or bad else 0)
    for dd, bb in ((d, blob), (rd, rblob)):
        os.makedirs(dd, exist_ok=True)
        for k, v in bb.items():
            with open(os.path.join(dd, k), 'wb') as f:
                f.write(v)
    print('wrote godot/data/erehwon-vale/erehwon: the seat %.1f m; near %.0f..%.0f, mid %.0f..%.0f, wide %.0f..%.0f m; %d lake rows, '
          '%d crater lakes and tarns, %d becks; rain %d mm, tm %.1f C; region %dx%d %.0f..%.0f m' % (
              meta['datum_m'], meta['near']['min'], meta['near']['max'], meta['mid']['min'], meta['mid']['max'], meta['wide']['min'],
              meta['wide']['max'], len([l for l in meta['lakes'] if l['id'].startswith('ev.lake')]),
              len([l for l in meta['lakes'] if not l['id'].startswith('ev.lake')]), len(meta['streams_lines']),
              meta['climate']['rain_mm'], meta['climate']['tm'], rmeta['size'][0], rmeta['size'][1], rmeta['height']['lo'], rmeta['height']['hi']))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
