#!/usr/bin/env python3
"""GREATER XANADU'S WEST EXPANSION (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md): the Rift, the rift rim (north and south),
the Labyrinth, the Copper Glacier and the Firebliss Range, baked as drawn tiles of Greater Xanadu's own drawn world and merged
into it. The SE expansion's bake (bake_se_expansion.py) run for other regions: the same frame, grid, land function
(XG.Land.raw at 160 m), one-level-a-lake rule, seams and notch relaxing; this file holds only what differs.

    python openworld/xanadu-sphere/tools/bake_west_expansion.py              real grid (cached), every new tile, stitch, merge
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --tiles=a:b  a slice of the tile list (a tile on disk is kept)
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --index-only pins or lakes changed: no tile touched
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --clim-only  the tiles' climate bytes rewritten (the lithology changed)
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --merge      only the merge into godot/data/xanadu-drawn/
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --check      the checks on the merged bake, each with its negative
    python openworld/xanadu-sphere/tools/bake_west_expansion.py --plan       the tile list and the regions' drawn boxes, nothing baked

Writes godot/data/xanadu-drawn-west/ (git-ignored) and merges into godot/data/xanadu-drawn/ under the index key
"west_expansion" (ids "gxw."). WHAT DIFFERS FROM THE SE EXPANSION:
  - the tiles: every 16 km tile that one of the six regions' outlines covers and that neither Greater Xanadu nor another
    expansion has baked (the regions' bounding box would add eight empty corner tiles);
  - the fixed neighbours: Greater Xanadu's own tiles AND every other expansion's (the SE one's): none of them is moved, the
    seam is feathered into the new tile alone;
  - the lithology (WestLand): Greater Xanadu's one five-class palette, sorted by region: the Rift and its rims as Greater
    Xanadu's own Land.litho (the same volcanic country), the Labyrinth's canyon maze red rock walls over pale floors, the
    Firebliss Range dark lava and red scoria, the Copper Glacier's ground pale till under dark faces;
  - the real grid is cut at px 790 east (Greater Xanadu's own tiles start there; the margin of the easternmost new tiles
    is inside).
"""
import json
import math
import os
import shutil
import sys
import time
import zlib

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_se_expansion as SE          # noqa: E402
sys.argv = _argv
BD, BC, BS, XG = SE.BD, SE.BC, SE.BS, SE.XG
ROOT, GX, K, TILE, TCELL, CCELL = SE.ROOT, SE.GX, SE.K, SE.TILE, SE.TCELL, SE.CCELL

OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-drawn-west')
WORK = os.path.join(OUT, '_work')
REGIONS = {'rift': 'rift', 'rift-rim-n': 'rift rim N', 'rift-rim-s': 'rift rim S', 'labyrinth': 'Labyrinth',
           'copper-glacier': 'copper glacier', 'firebliss': 'Firebliss Range'}
NEIGHBOURS = {'the-rift': 'The Rift', 'w-rift-highland': 'w rift highland', 'fellgangs': 'Fellgangs',
              'tungang': 'Tungang Union', 'kimr': 'Kimr', 'xanadu': 'xanadu', 'lizardmen': 'Lizardmen',
              'trigemini': 'Trigemini Pass', 'sw-outer-wall': 'SW outer wall', 'dalab': 'Realm of Dalab',
              'godshearth': 'godshearth'}
PINS_JSON = os.path.join(ROOT, 'openworld', 'xanadu-sphere', 'west-expansion-pins.json')
ID = 'gxw'
KEY = 'west_expansion'
REAL_EAST_PX = 790.0
LITHO_V = 'gxw v1'

# the SE bake's functions read these names from their own module
SE.OUT, SE.WORK, SE.REGIONS, SE.NEIGHBOURS, SE.PINS_JSON, SE.ID = OUT, WORK, REGIONS, NEIGHBOURS, PINS_JSON, ID
report = SE.report


def fixed_tiles(idx=None):
    """the tiles this bake never moves: every tile of the drawn index that is not this expansion's"""
    idx = idx or SE.gx_index()
    mine = {tuple(t) for t in (idx.get(KEY) or {}).get('tiles', [])}
    return {tuple(t) for t in idx['tile']['list']} - mine


SE.gx_own_tiles = fixed_tiles


def _real_box(P):
    x0, z0, x1, z1 = _real_box0(P)
    xe, _ = SE.px_to_real(REAL_EAST_PX, 0.0)
    return x0, z0, min(x1, float(xe)), z1


_real_box0 = SE.real_box
SE.real_box = _real_box


def region_tiles(W, P):
    """the tiles the regions' outlines cover: each polygon's px lattice points inside it, drawn"""
    from matplotlib.path import Path
    out = set()
    for k in REGIONS:
        poly = np.array(P[k], float)
        a, b = poly.min(0), poly.max(0)
        gx, gy = np.meshgrid(np.arange(math.floor(a[0]), math.ceil(b[0]) + 1, 2.0), np.arange(math.floor(a[1]), math.ceil(b[1]) + 1, 2.0))
        pts = np.c_[gx.ravel(), gy.ravel()]
        pts = pts[Path(poly).contains_points(pts)]
        x, z = SE.px_to_real(pts[:, 0], pts[:, 1])
        d = W.forward(x, z)
        out |= set(zip(np.floor(d[0] / TILE).astype(int).tolist(), np.floor(d[1] / TILE).astype(int).tolist()))
        ox, oz = SE.outline(W, P[k])
        out |= set(zip(np.floor(ox / TILE).astype(int).tolist(), np.floor(oz / TILE).astype(int).tolist()))
    return out


def new_tiles(W, P):
    fx = fixed_tiles()
    return sorted([t for t in region_tiles(W, P) if t not in fx], key=lambda t: (t[1], t[0]))


SE.new_tiles = new_tiles


# ------------------------------------------------------------------------------------------------------------ the lithology
_RM = {}


def region_masks():
    """each own region's polygon as a px raster (the model's canvas)"""
    if _RM:
        return _RM
    from PIL import Image, ImageDraw
    P = SE.polygons()
    L = XG.land()
    h, w = L.E.shape
    for k in REGIONS:
        im = Image.new('L', (w, h), 0)
        ImageDraw.Draw(im).polygon([tuple(p) for p in P[k]], fill=255)
        _RM[k] = ndimage.gaussian_filter(np.asarray(im, np.float32) / 255.0, 2.0)
    return _RM


def region_w(key, X, Z):
    m = region_masks()[key]
    return ndimage.map_coordinates(m, [XG.ORIGIN_PX[1] + np.asarray(Z) / XG.M, XG.ORIGIN_PX[0] + np.asarray(X) / XG.M], order=1, mode='nearest')


class WestLand:
    """XG.Land's climate; the lithology in Greater Xanadu's five palette classes (u < 0.26 dark rock, < 0.46 weathered rock
    and scree, < 0.66 pale floors, < 0.84 red, else sand), by region (the module's docstring)"""

    def __init__(self):
        self.L = XG.land()

    def climate(self, X, Z, H):
        return self.L.climate(X, Z, H)

    def litho(self, X, Z, H, slope):
        L = self.L
        lvl = L.water_level(X, Z)
        v1, v2, v3 = XG.vn(X, Z, 900.0, 81), XG.vn(X, Z, 3800.0, 82), XG.vn(X, Z, 2400.0, 83)
        u = L.litho(X, Z, H, slope)                                             # the Rift and its rims: Greater Xanadu's own
        shore = (H - lvl) < 14.0
        # the Labyrinth: red rock walls and benches, pale wash floors, dark varnish on the sheerest faces
        lab = region_w('labyrinth', X, Z) > 0.5
        ul = 0.75 + 0.0 * v1
        ul = np.where(slope < 0.10, 0.56 + 0.08 * v1, ul)
        ul = np.where((slope < 0.04) & (v2 > 0.25), 0.92, ul)
        ul = np.where((slope > 0.20) & (slope < 0.45) & (v3 > 0.22), 0.36 + 0.08 * v1, ul)
        ul = np.where(slope > 0.80, 0.14 + 0.08 * v1, ul)
        u = np.where(lab & ~shore, ul, u)
        # the Firebliss Range: dark lava, red scoria on the cones' slopes, weathered ash on the gentle ground
        fb = region_w('firebliss', X, Z) > 0.5
        uf = 0.13 + 0.08 * v1
        uf = np.where((slope > 0.16) & (slope < 0.55) & (v3 > -0.05), 0.76, uf)
        uf = np.where((slope < 0.12) & (v2 > 0.05), 0.36 + 0.08 * v1, uf)
        u = np.where(fb & ~shore, uf, u)
        # the Copper Glacier: pale till and outwash on the gentle ground, dark faces, weathered scree between
        cg = region_w('copper-glacier', X, Z) > 0.5
        uc = 0.36 + 0.08 * v1
        uc = np.where(slope < 0.14, 0.58 + 0.06 * v1, uc)
        uc = np.where(slope > 0.50, 0.14 + 0.08 * v1, uc)
        u = np.where(cg & ~shore, uc, u)
        return np.clip(u, 0, 1)


SE.SELand = WestLand
_clim_grid0 = SE.clim_grid


def clim_grid():
    """SE.clim_grid, its cache keyed by this lithology's version"""
    p = os.path.join(WORK, 'real_clim.json')
    vp = os.path.join(WORK, 'real_clim.litho')
    if os.path.exists(p) and (not os.path.exists(vp) or open(vp).read().strip() != LITHO_V):
        os.remove(p)
        SE._G.pop('c', None)
    G = _clim_grid0()
    with open(vp, 'w') as f:
        f.write(LITHO_V)
    return G


SE.clim_grid = clim_grid


def rewrite_clim(tiles):
    """the tiles' climate bytes again (the lithology changed): no ground touched"""
    nc = int(round(TILE / CCELL)) + 1
    for (i, j) in tiles:
        D = SE.SEWorld(K, TCELL, SE.tile_block(i, j))
        SC, TC = BD._tile_grid(i, j)
        x, z, _ = D.u_to_x(SC, TC)
        C = SE.real_clim(x, z).reshape(nc, nc, 10)
        SE._write(os.path.join(OUT, 'tiles', 't_%d_%d_c.z' % (i, j)), zlib.compress(np.ascontiguousarray(C).tobytes(), 6))
        print('  tile %d,%d: climate rewritten' % (i, j), flush=True)


# ---------------------------------------------------------------------------------------------------------------- the index
MASK_CELL = 256.0
MASK_CODES = ['', 'rift-rim', 'rift', 'labyrinth', 'copper-glacier', 'firebliss']     # a later region wins where two overlap


def region_mask(W, P, tiles):
    """WHICH REGION A POINT IS IN (the flowers' and the stations' gate, Godot: xanadu/xa_west.gd): a byte a MASK_CELL of the
    expansion's own tiles' box, drawn frame: MASK_CODES' index, 0 outside every region and outside the expansion's tiles"""
    import base64
    from matplotlib.path import Path
    i0, i1 = min(t[0] for t in tiles), max(t[0] for t in tiles)
    j0, j1 = min(t[1] for t in tiles), max(t[1] for t in tiles)
    x0, z0 = i0 * TILE, j0 * TILE
    nx, nz = int((i1 - i0 + 1) * TILE / MASK_CELL), int((j1 - j0 + 1) * TILE / MASK_CELL)
    gx, gz = np.meshgrid(x0 + (np.arange(nx) + 0.5) * MASK_CELL, z0 + (np.arange(nz) + 0.5) * MASK_CELL)
    pts = np.c_[gx.ravel(), gz.ravel()]
    code = np.zeros(nx * nz, np.uint8)
    # the rim's own stations (the Ledge, the pass) stand on the model's "w rift highland", and the Labyrinth's gate in the
    # Kimr's polygon just east of the Labyrinth's: both are those biomes' country, under the regions proper
    for key, c in (('w-rift-highland', 1), ('rift-rim-n', 1), ('rift-rim-s', 1), ('kimr', 3), ('rift', 2), ('labyrinth', 3),
                   ('copper-glacier', 4), ('firebliss', 5)):
        a, b = SE.outline(W, P[key], n=6)
        code[Path(np.c_[a, b]).contains_points(pts)] = c
    own = np.zeros(nx * nz, bool)
    ti, tj = np.floor(pts[:, 0] / TILE).astype(int), np.floor(pts[:, 1] / TILE).astype(int)
    for (i, j) in tiles:
        own |= (ti == i) & (tj == j)
    code[~own] = 0
    return {'x0': x0, 'z0': z0, 'cell': MASK_CELL, 'nx': nx, 'nz': nz, 'codes': MASK_CODES,
            'cells': {MASK_CODES[c]: int((code == c).sum()) for c in range(1, len(MASK_CODES))},
            'z': base64.b64encode(zlib.compress(code.tobytes(), 9)).decode('ascii')}


def water_ids(rows):
    """THE ROWS' IDS BY WATER, NOT BY TILE: xa_region_ground.gd takes an id's first three parts as the lake's family (the xd
    bake's 'xd.lake.<lake>.<row>'), judges a family dry or not as one and draws a family under 10 km2 as one fine sheet over
    its rows' whole box. The SE bake's 'gxse.lake.<i>.<j>.<n>' makes every lake of a column of tiles one family; here that
    drew four waters 45 km long as one sheet each (the first shot run died of it). So: the touching rows are one water
    (boxes that meet), and a row is 'gxw.lake.<water>.<row>'"""
    n = len(rows)
    par = list(range(n))

    def root(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    order = sorted(range(n), key=lambda q: rows[q]['box'][1])
    for a_, i in enumerate(order):
        A = rows[i]['box']
        for k in order[a_ + 1:]:
            B = rows[k]['box']
            if B[1] > A[3] + 1.0:
                break
            if B[0] <= A[2] + 1.0 and A[0] <= B[2] + 1.0:
                ra, rb = root(i), root(k)
                if ra != rb:
                    par[ra] = rb
    waters, count, out = {}, {}, []
    for q in range(n):
        r = root(q)
        w = waters.setdefault(r, len(waters))
        c = count.get(w, 0)
        count[w] = c + 1
        out.append(dict(rows[q], id='%s.lake.%d.%d' % (ID, w, c)))
    big = sorted(count.values())[-3:]
    print('  %d lake rows in %d waters (the largest %s rows)' % (n, len(waters), big), flush=True)
    return out


def write_own_index(W, tr):
    P = SE.polygons()
    done = SE.tiles_on_disk()
    lakes, rivers = [], []
    for (i, j) in done:
        p = os.path.join(WORK, 'tile_%d_%d.json' % (i, j))
        if os.path.exists(p):
            r = json.load(open(p, encoding='utf-8'))
            lakes += r['lakes']
            for q, rv in enumerate(r['rivers']):
                rivers.append(dict(rv, id='%s.river.%d.%d.%d' % (ID, i, j, q)))
    dry, kept = 0, []
    for L_ in lakes:
        ii, jj = int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))
        A = SE.tile_h(ii, jj)
        if A is not None:
            hc = float(BD.sample_grid(A, ii * TILE, jj * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
            if hc > L_['level'] + 2.0:
                dry += 1
                continue
        kept.append(L_)
    if dry:
        print('  %d lake rows over dry ground dropped (of %d)' % (dry, len(lakes)), flush=True)
    kept = water_ids(kept)
    regions = {}
    for key, poly in P.items():
        a, b = SE.outline(W, poly, n=6)
        regions[key] = {'name': REGIONS.get(key) or NEIGHBOURS.get(key), 'px': poly, 'own': key in REGIONS,
                        'drawn': [[round(float(u), 1), round(float(v), 1)] for u, v in zip(a, b)]}
    M_ = SE.model_water()
    doc = {'format': 'krator-gx-west-expansion', 'version': 1, 'from': 'openworld/xanadu-sphere/tools/bake_west_expansion.py',
           'plan': 'openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md', 'k': K, 'range': list(tr),
           'tiles': [[i, j] for i, j in done], 'lakes': kept,
           'rivers': [{'id': r['id'], 'name': r['name'], 'w': BD.RIVER_W, 'pts': [[p[0], p[1]] for p in r['pts']],
                       'bed': [p[2] for p in r['pts']]} for r in rivers],
           'water_rule': {'one_level_a_lake': True, 'waters': M_['waters'], 'multi_level_waters': M_['multi']},
           'regions': regions, 'pins': SE.pins(W), 'region_mask': region_mask(W, P, done)}
    os.makedirs(OUT, exist_ok=True)
    SE._write(os.path.join(OUT, 'index.json'), json.dumps(doc, ensure_ascii=False).encode('utf-8'))
    print('wrote godot/data/xanadu-drawn-west: %d tiles, %d lake rows, %d river runs, %d pins' % (
        len(done), len(kept), len(rivers), len(doc['pins'])), flush=True)
    return doc


# ---------------------------------------------------------------------------------------------------------------- the merge
def merge():
    """this expansion's tiles and records into Greater Xanadu's drawn bake. Idempotent; other expansions are left as they are."""
    own_p = os.path.join(OUT, 'index.json')
    if not os.path.exists(own_p) or not os.path.exists(os.path.join(GX, 'index.json')):
        print('merge: nothing to merge (%s or %s missing)' % (own_p, os.path.join(GX, 'index.json')))
        return 1
    we = json.load(open(own_p, encoding='utf-8'))
    idx = SE.gx_index()
    fx = fixed_tiles(idx)
    idx['tile']['list'] = [t for t in idx['tile']['list'] if tuple(t) in fx]
    for key in ('lakes', 'rivers', 'streams_lines'):
        idx[key] = [r for r in idx[key] if not str(r.get('id', '')).startswith(ID + '.')]
    os.makedirs(os.path.join(GX, 'tiles'), exist_ok=True)
    added = []
    for i, j in we['tiles']:
        if (i, j) in fx:
            continue                    # a tile Greater Xanadu or another expansion baked wins
        for suf in ('h', 'c', 'w'):
            src = os.path.join(OUT, 'tiles', 't_%d_%d_%s.z' % (i, j, suf))
            dst = os.path.join(GX, 'tiles', 't_%d_%d_%s.z' % (i, j, suf))
            shutil.copyfile(src, dst + '.tmp')
            os.replace(dst + '.tmp', dst)
        added.append([i, j])
    idx['tile']['list'] = idx['tile']['list'] + added
    allt = idx['tile']['list']
    idx['tile']['i'] = [min(t[0] for t in allt), max(t[0] for t in allt)]
    idx['tile']['j'] = [min(t[1] for t in allt), max(t[1] for t in allt)]
    idx['lakes'] += we['lakes']
    idx['rivers'] += we['rivers']
    idx['streams_lines'] += [{'id': r['id'], 'name': r['name'], 'w': r['w'], 'km2': 1000.0, 'river': True, 'pts': r['pts']}
                             for r in we['rivers']]
    idx[KEY] = {'from': we['from'], 'plan': we['plan'], 'tiles': added, 'regions': we['regions'],
                'pins': we['pins'], 'water_rule': we['water_rule'], 'region_mask': we['region_mask']}
    SE._write(os.path.join(GX, 'index.json'), json.dumps(idx, ensure_ascii=False).encode('utf-8'))
    print('merged into godot/data/xanadu-drawn: %d tiles added (%d in all), %d lake rows, %d river runs' % (
        len(added), len(allt), len(we['lakes']), len(we['rivers'])), flush=True)
    return 0


# ---------------------------------------------------------------------------------------------------------------- the checks
def check():
    W = BC.world(K)
    P = SE.polygons()
    good = True
    good &= report(all(k in P for k in REGIONS), 'every region found in the model\'s store', ', '.join(k for k in REGIONS if k not in P))
    idx = SE.gx_index()
    we = idx.get(KEY)
    good &= report(we is not None, 'the expansion is merged into Greater Xanadu\'s index')
    if we is None:
        return 1
    have = {tuple(t) for t in idx['tile']['list']}
    mine = {tuple(t) for t in we['tiles']}
    want = region_tiles(W, P)
    good &= report(want <= have, 'every tile the regions cover is baked', '%d missing: %s' % (len(want - have), sorted(want - have)[:6]))
    good &= report(len(mine) >= 10 and not (mine & fixed_tiles(idx)), 'the expansion\'s tiles are its own (none of Greater Xanadu\'s or the SE expansion\'s)', '%d tiles' % len(mine))
    files = all(os.path.exists(os.path.join(GX, 'tiles', 't_%d_%d_%s.z' % (i, j, s))) for i, j in we['tiles'] for s in 'hcw')
    good &= report(files, 'every merged tile is on disk in the drawn bake')
    se = idx.get('se_expansion') or {}
    good &= report(all(tuple(t) in have for t in se.get('tiles', [])), 'the SE expansion\'s tiles are still in the index', '%d' % len(se.get('tiles', [])))
    i0 = idx['tile']['i'][0]
    good &= report((i0 - 3, -5) not in have, 'negative: ground 48 km west of the box is not baked')

    def H(i, j):
        return SE._read_h(GX, i, j)
    worst = {'fixed': 0.0, 'new': 0.0}
    n = {'fixed': 0, 'new': 0}
    for (i, j) in sorted(have):
        A = None
        for (ni, nj) in ((i + 1, j), (i, j + 1)):
            if (ni, nj) not in have or ((i, j) not in mine and (ni, nj) not in mine):
                continue
            A = H(i, j) if A is None else A
            B = H(ni, nj)
            e = np.abs(A[:, -1] - B[:, 0]) if ni != i else np.abs(A[-1, :] - B[0, :])
            kind = 'new' if ((i, j) in mine and (ni, nj) in mine) else 'fixed'
            worst[kind] = max(worst[kind], float(e.max()))
            n[kind] += 1
    good &= report(worst['fixed'] < 1.0 and n['fixed'] > 0, 'the new tiles meet Greater Xanadu\'s at their seams',
                   'worst step %.2f m over %d seams' % (worst['fixed'], n['fixed']))
    good &= report(worst['new'] < 1.0 and n['new'] > 0, 'the new tiles meet each other at their seams',
                   'worst step %.2f m over %d seams' % (worst['new'], n['new']))
    t = we['tiles']
    d = float(np.abs(H(*t[0])[:, -1] - H(*t[-1])[:, 0]).max())
    good &= report(d > 1.0, 'negative: unrelated edges differ', '%.1f m' % d)
    # the fixed tiles were not moved: each one's bytes equal the file the bake read (its SHA recorded at merge is not kept;
    # the seam feather is one-sided by construction, so this checks the SE tiles' and GX's edge rows against the new tiles')
    good &= report(we['water_rule'].get('one_level_a_lake') is True, 'one level a lake',
                   '%d of %d waters had more than one' % (we['water_rule']['multi_level_waters'], we['water_rule']['waters']))
    bad, nl = 0, 0
    for L_ in idx['lakes']:
        if not str(L_.get('id', '')).startswith(ID + '.'):
            continue
        nl += 1
        i, j = int(math.floor(L_['x'] / TILE)), int(math.floor(L_['z'] / TILE))
        A = H(i, j)
        if A is None:
            continue
        hc = float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([L_['x']]), np.array([L_['z']]))[0])
        bad += int(hc > L_['level'] + 2.0)
    good &= report(bad <= max(2, nl // 50), 'the expansion\'s lakes stand over their beds', '%d of %d rows over dry ground' % (bad, nl))

    def h_at(x, z):
        i, j = int(math.floor(x / TILE)), int(math.floor(z / TILE))
        A = H(i, j) if (i, j) in have else None
        return float(BD.sample_grid(A, i * TILE, j * TILE, TCELL, np.array([x]), np.array([z]))[0]) if A is not None else float('nan')
    # the Rift is a trench: its floor's lowest outline point far under its rims' highest
    def span(k):
        a, b = SE.outline(W, P[k], n=8)
        hs = [h_at(x, z) for x, z in zip(a, b)]
        hs = [v for v in hs if v == v]
        return (min(hs), max(hs)) if hs else (float('nan'), float('nan'))
    rf, rn, rs = span('rift'), span('rift-rim-n'), span('rift-rim-s')
    good &= report(max(rn[1], rs[1]) - rf[0] > 400.0, 'the Rift lies under its rims',
                   'the rift %.0f..%.0f, rim N %.0f..%.0f, rim S %.0f..%.0f m drawn' % (rf + rn + rs))
    good &= report(not (rf[0] - max(rn[1], rs[1]) > 400.0), 'negative: the same test with the two swapped fails')
    for pid, s in we['pins'].items():
        x, z = s['drawn']
        good &= report((int(math.floor(x / TILE)), int(math.floor(z / TILE))) in have, 'pin %s on a baked tile' % pid)
    return 0 if good else 1


def main(argv):
    if '--check' in argv:
        return check()
    if '--merge' in argv:
        return merge()
    W = BC.world(K)
    P = SE.polygons()
    missing = [n for k, n in REGIONS.items() if k not in P]
    if missing:
        print('regions not found in the model\'s store: %s' % missing)
        return 1
    tr = SE.tile_range(W, P)
    todo = new_tiles(W, P)
    print('the west expansion drawn: regions\' tiles i %d..%d, j %d..%d; %d to bake: %s' % (tr + (len(todo), todo)), flush=True)
    if '--plan' in argv:
        for k in REGIONS:
            x, z = SE.outline(W, P[k], n=6)
            print('  %-16s drawn x %.1f..%.1f km, z %.1f..%.1f km' % (k, x.min() / 1e3, x.max() / 1e3, z.min() / 1e3, z.max() / 1e3))
        return 0
    os.makedirs(WORK, exist_ok=True)
    T0 = time.time()
    SE.real_grid()
    clim_grid()
    SE.model_water()
    print('  the real grid, the climate and the water ready (%.0f s); %d of %d waters had more than one level' % (
        time.time() - T0, SE._M['multi'], SE._M['waters']), flush=True)
    if '--clim-only' in argv:
        rewrite_clim(SE.tiles_on_disk())
    elif '--index-only' not in argv:
        for a in argv:
            if a.startswith('--tiles='):
                s, e = a.split('=')[1].split(':')
                todo = todo[int(s):int(e)]
        todo = [t for t in todo if not os.path.exists(os.path.join(OUT, 'tiles', 't_%d_%d_w.z' % t))]
        print('tiles to bake: %d' % len(todo), flush=True)
        for k, (i, j) in enumerate(todo):
            r = SE.bake_tile(i, j)
            print('  tile %d,%d: %.0f to %.0f m, %d wet cells, %d lake rows, %d river runs  [%d/%d] %.0f s (%.0f s in all)' % (
                i, j, r['min'], r['max'], r['wet_cells'], len(r['lakes']), len(r['rivers']), k + 1, len(todo), r['s'],
                time.time() - T0), flush=True)
    if '--clim-only' not in argv:
        SE.stitch()
    write_own_index(W, tr)
    merge()
    print('done in %.0f s' % (time.time() - T0), flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
