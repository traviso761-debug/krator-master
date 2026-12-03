#!/usr/bin/env python3
"""Bè-tõ-pò's site ground, baked once as data for Godot (settlements/battered-port/PLAN-GODOT.md section 1): Guari's format
(settlements/guari/tools/bake_ground.py, krator-esper-ground v2), read by Esper's ground module (godot/esper/es_ground.gd).

    python settlements/battered-port/tools/bake_ground.py            # write godot/data/battered-port/ground.json and the grids
    python settlements/battered-port/tools/bake_ground.py --check    # bake again in memory and fail if the written files differ

The frame: metres east (x) and south (z) of the town's pin, scale model px 435,259 (sbattered1), y metres above sea level.
  near  4 m cells, +-2,400 m   (1201 x 1201): the worn cone, the Kettle, the jaws, the plug, the rim's wards
  mid  32 m cells, +-9,600 m   (601 x 601):   the isle round the town, its coasts
  wide 160 m cells, +-40 km    (501 x 501):   the isle, the tidal sound, the Shroudhills / Tsunami Coast shore
The far land past 40 km is the region's own (openworld/battered-isle/tools/export_godot.py, godot/data/battered-isle/height.f32).

THE GROUND:
  1. the scale model's heights, bicubic through its 2 km cells (Esper's `bicubic`): the isle, the sea round it, the mainland;
  2. THE SITE: inside the town's reach the closed-form site heightfield BP_SITE (src/40-bp-cinder-site.js, [G data]: the
     crescent crater-rim bench +85..+138 m, the Kettle lagoon 820 m across and 28 m deep at (0, 90), the twin feeder-dike jaws
     with their 110 m throat, the basalt plug, WMICRO v2 off the wards), sampled in node (tools/sample_site.js) and taken
     whole within 1.5 km of (0, -300) (the wards, the Kettle and the throat all lie inside 0.9 km of it);
  3. THE BLEND to the model outside: the site's weight falls with a smoothstep from 1.5 km to 3.6 km where the site's ground is
     land, and to 6.5 km where it is sea (smoothly between, on the site's own height), so the site's south and west sea runs
     out until it meets the model's: the Kettle opens through the throat to the open sea (checked: a flood under -2 m from
     the Kettle on the mid grid reaches the model's own sea). The model's isle is 2 km cells; the site puts its coast where
     the town's survey has it (the town on the isle's south-west shoulder), so the isle's south-west quarter is drawn smaller;
  4. THE SEAMS: each finer ring's outer band (near 160 m, mid 640 m) eases into the coarser ring's own surface (Guari's);
  5. THE SEA: one still water at 0 m (the model's water level) over the far ring's square (`lakes`: bp.sea), whose shore is the
     ground's own contour: the Kettle, the throat, the sound and the Ring Sea are all of it;
  6. THE WET FIELD (0..255): the splash zone over the sea (to +4.5 m) and the four tuff-contact springs' stepped rills
     (BP_SITE.SPRINGS; ground.json springs and streams_lines);
  7. THE CLIMATE AND THE ROCK (10 bytes a cell, Guari's layout): the model's rain / 16 mm, its mean temperature carried to the
     cell's height by the lapse rate ((t + 40) x 4), the lithology (palagonite tuff in the crater and the sea cliffs, red-black
     scoria on the cone, black sand and shingle on the shore, columnar basalt on the dikes, the plug and the steepest faces),
     the bedding (the tuff ring's beds dip outward from the Kettle, quaquaversal, as a tuff cone's do: int16 / 16000) and the
     rock's colour from the palette, blurred over ~60 m.
Read-only on the model and the site; numpy, scipy, PIL; node for the site.
"""
import json, math, os, subprocess, sys, tempfile
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, smoothstep, grid)
from smodel import page as P  # noqa: E402

SITE_JS = os.path.join(HERE, 'sample_site.js')
OUT_REL = 'godot/data/battered-port'
PX, PY = 435.0, 259.0             # sbattered1, Battered Isle (tools/scale-model/model/src/60-settlements.js)
M = 2000.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
WIDE = dict(cell=160.0, half=40000.0)
SEA = 0.0                         # the model's water level round the isle (every water cell of the region: the sea)
CORE = (0.0, -300.0)              # the site's reach: its centre, and the radii of the blend (step 3)
R_FULL, R_LAND, R_SEA = 1500.0, 3600.0, 6500.0
LAPSE = 0.0065
RIM_SETBACK = 12.0                # a rim lot's setback from its ward's edge (checks: the lots' band stands on +85 m)
FAR_HALF = 80000.0                # es_ground.gd FAR_HALF_KM: the sea's square
REGION = 'res://data/battered-isle/'
LAYERS = {'dir': 'res://data/ground_layers/batteredisle/',
          'slots': {'scoria': 'tex_base', 'shingle': 'tex_sand', 'tuff': 'tex_rock', 'basalt': 'tex_scree'}}
# the rock's colour (linear albedo) by its lithology value's upper bound
PALETTE = [[0.25, 0.30, 0.20, 0.095, 'palagonite tuff: the crater ring\'s hydrovolcanic ash, ochre and khaki'],
           [0.50, 0.15, 0.065, 0.05, 'red-black scoria and cinder: the worn cone'],
           [0.70, 0.07, 0.065, 0.06, 'black sand and basalt shingle: the shore'],
           [1.01, 0.05, 0.05, 0.055, 'columnar olivine basalt: the feeder dikes, the plug, the steepest faces']]
U_TUFF, U_SCORIA, U_BEACH, U_BASALT = 0.12, 0.37, 0.60, 0.85


def node_records():
    r = subprocess.run(['node', SITE_JS, '--records'], capture_output=True, check=True)
    return json.loads(r.stdout.decode('utf-8'))


def node_sample(xs, zs, procs=6):
    """BP_SITE at the points: (h, townDist, rim, basalt), in `procs` node processes (the values do not depend on the split)"""
    n = xs.size
    out = np.zeros((n, 4))
    if n == 0:
        return out
    tmp = tempfile.mkdtemp(prefix='bp-ground-')
    try:
        cuts = np.linspace(0, n, procs + 1).astype(int)
        jobs = []
        for k in range(procs):
            a, b = cuts[k], cuts[k + 1]
            if b <= a:
                continue
            fi, fo = os.path.join(tmp, 'in%d.bin' % k), os.path.join(tmp, 'out%d.bin' % k)
            np.stack([xs[a:b], zs[a:b]], axis=1).astype('<f8').tofile(fi)
            jobs.append((a, b, fo, subprocess.Popen(['node', SITE_JS, fi, fo])))
        for a, b, fo, pr in jobs:
            if pr.wait() != 0:
                sys.exit('sample_site.js failed')
            out[a:b] = np.fromfile(fo, '<f8').reshape(-1, 4)
    finally:
        for f in os.listdir(tmp):
            os.remove(os.path.join(tmp, f))
        os.rmdir(tmp)
    return out


def sample(A, spec, X, Z):
    """bilinear from a grid laid as `spec` (cell, half)"""
    n = A.shape[0]
    fx = np.clip((X + spec['half']) / spec['cell'], 0, n - 1.001)
    fz = np.clip((Z + spec['half']) / spec['cell'], 0, n - 1.001)
    return ndimage.map_coordinates(A, [fz, fx], order=1, mode='nearest')


def seg_dist(X, Z, pts):
    """distance from each point to a polyline [[x, z], ...]"""
    best = np.full(np.shape(X), 1e9)
    for (ax, az), (bx, bz) in zip(pts[:-1], pts[1:]):
        dx, dz = bx - ax, bz - az
        l2 = dx * dx + dz * dz
        t = np.clip(((X - ax) * dx + (Z - az) * dz) / max(l2, 1e-9), 0, 1)
        best = np.minimum(best, np.hypot(ax + dx * t - X, az + dz * t - Z))
    return best


class Ground:
    def __init__(self):
        D = P.load()
        self.E, self.W = P.heights(D)
        self.RAIN = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
        self.TM = P.raster(D, 'tm', 'L').astype(float) - 90.0
        self.TC = P.raster(D, 'tc', 'L').astype(float) - 90.0
        self.TW = P.raster(D, 'tw', 'L').astype(float) - 90.0
        self.rec = node_records()

    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [PY + Z / M, PX + X / M], order=1, mode='nearest')

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    @staticmethod
    def rho(X, Z):
        return np.hypot(X - CORE[0], Z - CORE[1])

    def ring(self, X, Z):
        """the blended ground over a ring's grid, and the site's own fields there (NaN / 0 past its reach)"""
        shp = X.shape
        Xf, Zf = X.ravel(), Z.ravel()
        reach = self.rho(Xf, Zf) < R_SEA
        S = np.zeros((Xf.size, 4))
        S[:, 0] = np.nan
        S[:, 1] = 1e9
        S[reach] = node_sample(Xf[reach], Zf[reach])
        hs, td, rim, bas = (S[:, k].reshape(shp) for k in range(4))
        base = self.base(X, Z)
        w = self.weight(X, Z, hs)
        H = np.where(w > 0, base + (np.nan_to_num(hs) - base) * w, base)
        return H, dict(site=hs, td=td, rim=rim, bas=bas, w=w, base=base)

    def weight(self, X, Z, hs):
        hs0 = np.nan_to_num(hs, nan=1e3)
        sea = EB.smoothstep(4.0, -12.0, hs0)
        r1 = R_LAND + (R_SEA - R_LAND) * sea
        w = 1 - EB.smoothstep(R_FULL, r1, self.rho(X, Z))
        return np.where(np.isnan(hs), 0.0, w)

    def climate(self, X, Z, H):
        rain = self.model(self.RAIN, X, Z)
        tm = self.model(self.TM, X, Z) + LAPSE * (self.model(self.E, X, Z) - np.maximum(H, SEA))
        return rain, tm


def litho(H, cell, f):
    """the lithology value at each cell (PALETTE): scoria, then tuff in the crater and on the sea cliffs, the shore's sand and
    shingle, the basalt of the dikes, the plug and the steepest faces"""
    X, Z = f['X'], f['Z']
    gz, gx = np.gradient(H, cell)
    sl = np.hypot(gx, gz)
    u = np.full(H.shape, U_SCORIA)
    rK = np.hypot(X - 0.0, Z - 90.0)
    u[(rK < 560.0) | ((H < 70.0) & (sl > 0.35))] = U_TUFF
    u[(H > -4.0) & (H < 5.0) & (sl < 0.3)] = U_BEACH
    u[(f['bas'] > 0.4) | (sl > 1.1)] = U_BASALT
    return u


def bedding(X, Z):
    """the tuff ring's beds dip outward from the Kettle (0, 90), steepest on the crater's own flanks"""
    dx, dz = X - 0.0, Z - 90.0
    r = np.maximum(np.hypot(dx, dz), 1.0)
    dip = 0.3 * EB.smoothstep(150.0, 420.0, r) * (1 - EB.smoothstep(900.0, 1600.0, r))
    return dip * dx / r, dip * dz / r


def bake():
    G = Ground()
    rec = G.rec
    out, wets, clims, fields = {}, {}, {}, {}
    coarser = None
    for name, spec in (('wide', WIDE), ('mid', MID), ('near', NEAR)):
        n, X, Z = EB.grid(spec)
        Hh, f = G.ring(X, Z)
        f['X'], f['Z'] = X, Z
        if name == 'wide':
            # a 160 m cell cannot hold a sea cliff: smoothed under its own cell, as Guari's wide ring
            Hh = ndimage.gaussian_filter(Hh, sigma=0.85, mode='nearest')
        else:
            cspec, cH = coarser
            band = 160.0 if name == 'near' else 640.0
            edge = np.maximum(np.abs(X), np.abs(Z))
            w = EB.smoothstep(spec['half'] - band, spec['half'] - cspec['cell'], edge)
            Hh = Hh * (1 - w) + sample(cH.astype(float), cspec, X, Z) * w
        coarser = (spec, Hh)
        out[name] = (spec, n, Hh.astype(np.float32))
        fields[name] = f
        if name != 'wide':
            wet = np.where(Hh <= SEA, 1.0, 0.9 * (1 - EB.smoothstep(0.3, 4.5, Hh)))
            for sp in rec['SPRINGS']:
                pts = sp['pts']
                xs_, zs_ = [p[0] for p in pts], [p[1] for p in pts]
                box = (X > min(xs_) - 40) & (X < max(xs_) + 40) & (Z > min(zs_) - 40) & (Z < max(zs_) + 40)
                if box.any():
                    d = np.full(X.shape, 1e9)
                    d[box] = seg_dist(X[box], Z[box], pts)
                    c = sp['cistern']
                    dc = np.hypot(X - c['x'], Z - c['z'])
                    wet = np.maximum(wet, 0.85 * (1 - EB.smoothstep(1.5, 9.0, d)))
                    wet = np.maximum(wet, 0.9 * (1 - EB.smoothstep(c['r'], c['r'] + 6.0, dc)))
            wets[name] = np.clip(np.round(wet * 255), 0, 255).astype(np.uint8)
        rain, tm = G.climate(X, Z, Hh)
        c = np.zeros(Hh.shape + (10,), np.uint8)
        c[..., 0] = np.clip(np.round(rain / 16.0), 0, 255)
        c[..., 1] = np.clip(np.round((tm + 40.0) * 4.0), 0, 255)
        lu = litho(Hh, spec['cell'], f)
        c[..., 2] = np.clip(np.round(lu * 255.0), 0, 255)
        sig = max(0.6, 60.0 / spec['cell'])
        rgb = np.zeros(Hh.shape + (3,))
        lo = 0.0
        for e in PALETTE:
            m_ = (lu >= lo) & (lu < e[0])
            rgb[m_] = e[1:4]
            lo = e[0]
        gx, gz = bedding(X, Z)
        for off, gg in ((3, ndimage.gaussian_filter(gx, sig, mode='nearest')), (5, ndimage.gaussian_filter(gz, sig, mode='nearest'))):
            c[..., off:off + 2] = np.clip(np.round(gg * 16000.0), -32767, 32767).astype('<i2').view(np.uint8).reshape(Hh.shape + (2,))
        for q in range(3):
            c[..., 7 + q] = np.clip(np.round(ndimage.gaussian_filter(rgb[..., q], sig, mode='nearest') * 255.0), 0, 255)
        clims[name] = c
    nspec, nn, NH = out['near']
    mspec, mn, MH = out['mid']
    wspec, wn, WH = out['wide']
    at = lambda x, z: round(float(sample(NH.astype(float), NEAR, np.array([float(x)]), np.array([float(z)]))[0]), 2)
    z0 = np.array([0.0])
    tm0 = float(G.model(G.TM, z0, z0)[0])
    tc0 = float(G.model(G.TC, z0, z0)[0])
    tw0 = float(G.model(G.TW, z0, z0)[0])
    rain0 = float(G.model(G.RAIN, z0, z0)[0])
    K = rec['KETTLE']
    grid = lambda name, nn_, spec, H: {'file': name + '.bin', 'n': nn_, 'cell': spec['cell'], 'half': spec['half'], 'dtype': 'float32le',
                                       'min': round(float(H.min()), 2), 'max': round(float(H.max()), 2), 'clim': name + '_clim.bin'}
    springs, rills = [], []
    for sp in rec['SPRINGS']:
        pts = sp['pts']
        hs = sample(NH.astype(float), NEAR, np.array([p[0] for p in pts], float), np.array([p[1] for p in pts], float))
        springs.append({'id': 'bp.' + sp['id'], 'name': sp['name'], 'x': pts[0][0], 'z': pts[0][1], 'y': round(float(hs[0]), 2),
                        'flow_ls': sp['lps'], 'cistern': sp['cistern'],
                        'note': 'a basal palagonite tuff-contact spring (BP_SITE.SPRINGS): its stepped rill ends in the cistern'})
        rills.append({'id': 'bp.rill.' + sp['id'], 'km2': 0.0, 'w': 0.9, 'lift': 0.08,
                      'pts': [[float(p[0]), float(p[1]), round(float(h), 2)] for p, h in zip(pts, hs)]})
    meta = {'format': 'krator-esper-ground', 'version': 2, 'site': 'battered-port', 'from': 'settlements/battered-port/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'datum_m': at(0.0, 0.0), 'bench_m': 115.0,
            'frame': "metres east (x) and south (z) of Bè-tõ-pò's pin (px %g,%g; the pin stands in the Kettle); y metres above sea "
                     "level; Godot -Z is north" % (PX, PY),
            'near': dict(grid('near', nn, nspec, NH), wet='near_wet.bin'),
            'mid': dict(grid('mid', mn, mspec, MH), wet='mid_wet.bin'),
            'wide': grid('wide', wn, wspec, WH),
            'region': REGION,
            'layers': LAYERS,
            'far': {'file': REGION + 'height.f32', 'note': "the region's 2 km heights (openworld/battered-isle/tools/export_godot.py)"},
            'litho_palette': PALETTE,
            'mesh': {'diagonal': 'adaptive', 'note': 'each quad split along its flatter diagonal (es_ground.gd)'},
            'ground': {'kind': 'worn parasitic cinder cone (BP_SITE) on the scale model',
                       'site': {'fn': 'BP_SITE.bareGround (settlements/battered-port/src/40-bp-cinder-site.js)', 'core': list(CORE),
                                'r_full': R_FULL, 'r_land': R_LAND, 'r_sea': R_SEA,
                                'note': 'the site whole within r_full of core; blended to the model by r_land where the site is land, r_sea where it is sea'}},
            'sea': {'level': SEA, 'note': "the model's water level round the isle: the Kettle, the throat, the sound and the Ring Sea"},
            'kettle': {'x': K['x'], 'z': K['z'], 'radius_m': K['radiusM'], 'throat_m': K['jawWidthM'], 'design_depth_m': K['depthM'],
                       'floor_m': at(K['x'], K['z']), 'jaws': [d for d in rec['DIKES'] if d['id'].endswith('_jaw')]},
            'climate': {'rain_mm': round(rain0), 'tm': round(tm0, 1), 'tc': round(tc0, 1), 'tw': round(tw0, 1), 'lapse_c_per_km': LAPSE * 1000,
                        'clim': "ten bytes a cell (Guari's): rain / 16 mm, (mean temperature at the cell + 40) x 4, the lithology (0-255, "
                                "litho_palette), the bedding gradient (gx, gz: int16 little-endian / 16000), the rock colour (linear rgb x 255)"},
            'lakes': [{'id': 'bp.sea', 'kind': 'sea', 'level': SEA, 'depth': round(SEA - float(WH.min()), 1), 'x': 0.0, 'z': 0.0,
                       'box': [-FAR_HALF, -FAR_HALF, FAR_HALF, FAR_HALF], 'km2': None,
                       'note': 'the sea: one still water over the far ring; the ground above 0 m is the shore'}],
            'streams_lines': rills,
            'springs': springs,
            'tracks': {}}
    return meta, out, wets, clims, fields, G


def checks(meta, out, fields, G):
    bad = []
    NH, MH, WH = (out[k][2].astype(float) for k in ('near', 'mid', 'wide'))
    if not (np.isfinite(NH).all() and np.isfinite(MH).all() and np.isfinite(WH).all()):
        bad.append('non-finite heights')
    K = meta['kettle']
    one = lambda A, spec, x, z: float(sample(A, spec, np.array([float(x)]), np.array([float(z)]))[0])
    floor = one(NH, NEAR, K['x'], K['z'])
    if floor > SEA - 20.0:
        bad.append('the Kettle\'s floor stands at %.1f m (wanted under %.0f m)' % (floor, SEA - 20.0))
    for z in (300.0, 395.0, 500.0):
        if one(NH, NEAR, 0.0, z) > SEA - 10.0:
            bad.append('the throat is shallow at z %.0f (%.1f m)' % (z, one(NH, NEAR, 0.0, z)))
    for d in K['jaws']:
        mx, mz = (d['ax'] + d['bx']) / 2, (d['az'] + d['bz']) / 2
        if one(NH, NEAR, mx, mz) < SEA + 15.0:
            bad.append('the %s stands only %.1f m' % (d['id'], one(NH, NEAR, mx, mz)))
    # open to the sea: the water under -2 m connected to the Kettle reaches the model's own sea (its bicubic under -20 m)
    n, X, Z = EB.grid(MID)
    lab, _ = ndimage.label(MH < SEA - 2.0)
    kj, ki = int(round((K['z'] + MID['half']) / MID['cell'])), int(round((K['x'] + MID['half']) / MID['cell']))
    lk = lab[kj, ki]
    model_sea = fields['mid']['base'] < -20.0
    meta['kettle']['open_to_sea'] = bool(lk and (model_sea & (lab == lk)).any())
    if not meta['kettle']['open_to_sea']:
        bad.append('the Kettle is closed: its water does not reach the model\'s sea')
    # the rim wards' lots: their band (a ward less a lot's 12 m setback from its edge) stands on the tsunami floor, +85 m. The
    # wards' own edges may dip under it where D4's corner meets the crater wall (BP_SITE: 79.6 m at -345,-40; recorded)
    f = fields['near']
    rim = f['rim'] > 0.5
    edge = np.full(NH.shape, 1e9)
    for d in G.rec['DISTRICTS'][:5]:
        poly = d['poly'] + [d['poly'][0]]
        edge[rim] = np.minimum(edge[rim], seg_dist(f['X'][rim], f['Z'][rim], poly))
    band = rim & (edge >= RIM_SETBACK)
    meta['ground']['rim_min_m'] = round(float(NH[rim].min()), 2)
    meta['ground']['rim_band_min_m'] = round(float(NH[band].min()), 2)
    meta['ground']['rim_band_note'] = 'the rim wards D1-D5 less a %g m setback from their edges (the lots\' band)' % RIM_SETBACK
    if NH[band].min() < 85.0:
        bad.append('a rim ward\'s lots\' band falls to %.1f m (the tsunami floor is +85 m)' % NH[band].min())
    town = f['td'] <= 0.0
    err = float(np.abs(NH[town] - f['site'][town]).max())
    meta['ground']['town_err_m'] = round(err, 4)
    if err > 0.5:
        bad.append('the town\'s ground misses BP_SITE by %.2f m' % err)
    # the seam: the near ring against the mid along its edge and the mid ring's hole
    t = np.arange(-NEAR['half'] + 2, NEAR['half'] - 2, 4.0)
    worst = 0.0
    for e in (NEAR['half'] - NEAR['cell'], NEAR['half'] - MID['cell']):
        for xs, zs in ((t, np.full_like(t, e)), (t, np.full_like(t, -e)), (np.full_like(t, e), t), (np.full_like(t, -e), t)):
            worst = max(worst, float(np.abs(sample(NH, NEAR, xs, zs) - sample(MH, MID, xs, zs)).max()))
    meta['ground']['seam_near_mid_m'] = round(worst, 3)
    if worst > 2.0:
        bad.append('the near and mid rings step %.2f m at their seam' % worst)
    if G.W[int(PY), int(PX)]:
        bad.append('the model has water at the pin')
    return bad


def main(argv):
    meta, out, wets, clims, fields, G = bake()
    bad = checks(meta, out, fields, G)
    for b in bad:
        print('FAIL ' + b)
    blob = {'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    for name in ('near', 'mid', 'wide'):
        blob[name + '.bin'] = out[name][2].astype('<f4').tobytes()
        blob[name + '_clim.bin'] = clims[name].tobytes()
        if name in wets:
            blob[name + '_wet.bin'] = wets[name].tobytes()
    out_dir = os.path.join(ROOT, *OUT_REL.split('/'))
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(out_dir, k)) or open(os.path.join(out_dir, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)
    os.makedirs(out_dir, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(out_dir, k), 'wb') as f:
            f.write(v)
    g = meta['ground']
    print('wrote %s: near %dx%d %.1f..%.1f m, mid %dx%d %.1f..%.1f m, wide %dx%d %.1f..%.1f m; the Kettle floor %.1f m (open to the sea: %s); '
          'rim wards >= %.1f m (their lots\' band >= %.1f m); town vs BP_SITE %.4f m; near/mid seam %.3f m; rain %d mm, tm %.1f C' % (
              OUT_REL, meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'],
              meta['mid']['n'], meta['mid']['n'], meta['mid']['min'], meta['mid']['max'],
              meta['wide']['n'], meta['wide']['n'], meta['wide']['min'], meta['wide']['max'],
              meta['kettle']['floor_m'], meta['kettle']['open_to_sea'], g['rim_min_m'], g['rim_band_min_m'], g['town_err_m'], g['seam_near_mid_m'],
              meta['climate']['rain_mm'], meta['climate']['tm']))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
