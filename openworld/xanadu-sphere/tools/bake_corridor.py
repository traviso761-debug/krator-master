"""THE WALK FROM EREHWON TO QIBLAI (X1-C; the owner, 2026-12-04: towns continuous with the open world as in Kenshi, no held
footprint; "we can shoot for 20 min to Theodiga then from there 15 ish min to Qiblai"; "15% is fine. I want the trails to be
scenic and have good views of the cascades and terraces").

    python openworld/xanadu-sphere/tools/bake_corridor.py --tune          the walk at several k (20 m cells): pick K
    python openworld/xanadu-sphere/tools/bake_corridor.py [--k=20]        bake the corridor at 10 m -> godot/data/xanadu-corridor/
    python openworld/xanadu-sphere/tools/bake_corridor.py --check         the checks on the bake, each with its negative

THE GROUND. world_map's adopted world (no held place, Abora's lens) over the box round Erehwon, Theodiga and Qiblai: each drawn
cell's real ground averaged under it (bake_strip.drawn_real_h: at 1:30 a 10 m cell stands on 300 m of real ground), drawn
by height version c about Lake Erehwon's level (z / sqrt(k): the strip's adopted heights), its crests rounded. THE WATER: the
X1 bake's lakes and lagunas (each with its level, drawn through the same version) and its rivers, carved into the drawn
ground to their drawn beds, so a river's steep reach falls as a cascade.

THE TRAIL. The least-cost walk on 20 m drawn cells, 16 directions (knight's moves too, so a slope is climbed by switchbacks),
a step costing its length times (1 + 14 g^2) and 60 times that past the cap (GRADE_CAP 0.15, the owner's), lakes impassable,
a river crossed at a ford's cost; times (1 - SCENIC * view), view the cell's sight of the cascades and terraces (0..1). Smoothed
(Chaikin) and walked at 6 m/s (esper.gd's walker) along its length on the ground.

THE SCENERY. The cascades: the rivers' reaches falling more than CASCADE_GRADE (real) over a kilometre. The terraces: PROVISIONAL
until the terrace layer (STACK-PLAN section 7, X1 step 8) is baked: wet, gentle-to-steep ground (real slope 6-40%) under
1,500 m in Theodiga's terrace country (export_godot.py theodiga_cascades: px 895,1546, 34 px) or within 8 km of a lake town.
A cell's view: the targets within VIEW_R drawn metres in its line of sight (an eye 1.7 m up, the target 3 m up), nearer ones
counting more.
"""
import json
import re
import math
import os
import sys

import numpy as np
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_strip as BS                 # noqa: E402  (bake_xanadu_ground reads --box= at import)
sys.argv = _argv
import hscale as HS                     # noqa: E402
import world_map as WM                  # noqa: E402

XG = BS.XG
OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-corridor')
BASE = BS.BASE                          # Lake Erehwon's level: the heights' base
STOPS = [('Erehwon', 's57bkv9741'), ('Theodiga', 's4zvgepuru'), ('Qiblai', 'skm4jjo2vl')]
TARGET_MIN = (20.0, 15.0)               # the owner's first targets, minutes at 6 m/s (--tune)
SETTLED_MIN = (25.2, 17.9)              # k30 settled (the owner, 2026-12-04: "Keep k30"): the legs as baked (27.3 and 17.5 on the
                                        # box lakes; 25.2 and 17.9 since the lakes follow the model's pixels, 2026-12-05)
WALK = 6.0                              # esper.gd: the walker, m/s
MARGIN = 18000.0                        # real metres round the stops' box
GRADE_CAP, K_G, PEN = 0.15, 14.0, 60.0
FORD = 250.0                            # a river crossing's cost, metres of walk
SCENIC = 0.45
VIEW_R = 2500.0                         # drawn metres
CASCADE_GRADE = 0.03
CASCADE_W = 4.0
THEO_TERR = (np.array([(895.0 - 960.0) * 2000.0, (1546.0 - 1540.0) * 2000.0]), 34 * 2000.0)
# the search keeps its 20 m steps to 13%: the smoothed line cuts a switchback's corners onto steeper ground, and the bench
# then cut 7 m into Qiblai's last descent at a 15% search (2026-12-05); the walk's own cap stays 15%
SEARCH_CAP = 0.13
LAKE_MIN_DEPTH = 0.5                     # real metres: shallower ground under a lake's level is its shore, not a sliver of water
LAKE_G = 125.0                          # real metres: the lakes' raster (the model's 2 km pixels, sixteen to a side)
LAKE_REACH = 2000.0                     # real metres: one model pixel, the raster's margin unit
LAKE_ROUND = 700.0                      # real metres: the Gaussian that rounds the pixels' corners
LAKE_WOBBLE = 0.22                      # the shore's waver, in the rounded occupancy's units
SHORE_CELLS = 3.0                       # drawn cells of land held just above a lake's water
# THE TERRACES. Their ground's drawn slope is steep (median 0.67 at k30: the heights are compressed less than the plan), so a
# terrace's tread is a few metres, under the 10 m cell: the bake cannot step the mesh. It writes each cell's terrace weight
# (the mask feathered, off the trail's bench, the water and the cliffs) and the ground shader draws the steps by height on it
# (es_ground.gdshader, CUSTOM2: green treads, dry-stone risers TERR_RISER of each TERR_RISE)
TERR_RISE, TERR_RISER = 2.5, 0.3
TERR_SLOPE = (0.12, 1.3)                # drawn slope: the terraced range (gentler is a field; steeper is a cliff)
NEIGH = [(0, 1), (1, 0), (1, 1), (1, -1), (1, 2), (2, 1), (2, -1), (1, -2),
         (1, 3), (3, 1), (3, -1), (1, -3), (2, 3), (3, 2), (3, -2), (2, -3)]   # 32 directions: a switchback 18 degrees off the contour


def towns():
    T = {t['id']: t for t in WM.load_towns()}
    return T


def world(k):
    return WM.build(k=k)


class Drawn:
    """the drawn box: cells, the real point under each, its real and drawn heights, its water"""

    def __init__(self, k, cell):
        self.k, self.cell = k, cell
        T = towns()
        self.W = world(k)
        P = np.array([[T[i]['x'], T[i]['z']] for _n, i in STOPS])
        lo, hi = P.min(0) - MARGIN, P.max(0) + MARGIN
        D0 = self.W.forward(np.array([lo[0], hi[0]]), np.array([lo[1], hi[1]]))
        self.s0, self.t0 = math.floor(D0[0, 0] / cell) * cell, math.floor(D0[1, 0] / cell) * cell
        s1, t1 = D0[0, 1], D0[1, 1]
        s = np.arange(self.s0, s1 + cell * 0.5, cell)
        t = np.arange(self.t0, t1 + cell * 0.5, cell)
        self.S, self.T = np.meshgrid(s, t)
        self.stops = [(n, self.W.forward(np.array([T[i]['x']]), np.array([T[i]['z']]))[:, 0], T[i]) for n, i in STOPS]

    def u_to_x(self, S, Tt):
        x, z = self.W.inverse(np.asarray(S, float).ravel(), np.asarray(Tt, float).ravel())
        return x, z, np.ones(x.shape)

    def bake(self):
        BS.CELL = self.cell                              # drawn_real_h's sample spread is in drawn cells
        x, z, _ = self.u_to_x(self.S, self.T)
        self.X, self.Z = x.reshape(self.S.shape), z.reshape(self.S.shape)
        self.Hr = BS.drawn_real_h(self, self.S, self.T)
        self.level = self._levels()
        self.wet = self.Hr < self.level - LAKE_MIN_DEPTH
        H = self.v(self.Hr, self.X, self.Z)
        # the crests rounded on the land (bake_strip.round_crests' rule, with this bake's water)
        G = ndimage.gaussian_filter(H.astype(np.float64), BS.CREST_SIGMA, mode='nearest')
        L = np.full(H.shape, np.nan)
        L[self.wet] = self._water_v()
        if self.wet.any():
            # the shore: land within SHORE_CELLS of a lake stands just above that lake's water (the nearest wet cell's level);
            # the water drawn reaches two cells under the shore, so its edge is where the ground meets it, not a cell's side
            dist, ij = ndimage.distance_transform_edt(~self.wet, return_indices=True)
            Ln = L[ij[0], ij[1]]
            shore = ~self.wet & (dist <= SHORE_CELLS)
            H = np.where(self.wet, np.minimum(G, H), np.where(shore, np.maximum(G, Ln + 0.31), G))
            self.Ldraw = np.where(dist <= 2.0, Ln, np.nan)
        else:
            H = G
            self.Ldraw = L
        self.H = H
        self.L = L
        self.rivers = self._rivers()
        return self

    def _water_v(self):
        """the wet cells' drawn water level"""
        return self.v(self.level[self.wet], self.X[self.wet], self.Z[self.wet])

    stamp_rivers = True                 # the rivers carved as a 3-cell stamp (the corridor's)
    lens = False                        # the lenses' own heights (bake_drawn_ground's world: Abora at 1:4 under version d)

    def v(self, h, x=None, z=None):
        """the height version (c about Lake Erehwon's level); with LENS and the real points (x, z), each lens's own version at
        its own k blended in by its weight (hscale.lens_heights' rule). The corridor keeps it off: its bake is unchanged"""
        h = np.asarray(h, float)
        out = BASE + HS.height_version(h - BASE, 'c', self.k)
        if not self.lens or x is None:
            return out
        _wf, _sel, lw = self.W.weights(np.asarray(x, float), np.asarray(z, float))
        for c in self.W.cent:
            if c['lens'] and c['id'] in lw:
                wl = lw[c['id']]
                out = out * (1.0 - wl) + HS.world_lens_height(h, BASE, 'c', self.k, c) * wl
        return out

    def _levels(self, boxes=False):
        """the water level over each cell's real point (-inf where no lake). Each of the X1 bake's lakes and lagunas fills the
        ground below its level that is joined to its box (the box grown by LAKE_REACH): its shore follows the real contour, not
        the box's square edge (the square lakes of the first corridor shots, 2026-12-04). BOXES: the old rule, for the negative"""
        idx = json.load(open(os.path.join(XG.OUT, 'index.json'), encoding='utf-8'))
        X, Z, Hr = self.X, self.Z, self.Hr
        self.lakes_n = len(idx['lakes'])
        self.river_recs = idx['rivers']
        # the lakes are the scale model's 2 km pixels, kept as row runs (each record a run's box): rasterized at G
        G, pad = LAKE_G, LAKE_REACH * 4
        x0, z0 = X.min() - pad, Z.min() - pad
        nx, nz = int((X.max() + pad - x0) / G) + 1, int((Z.max() + pad - z0) / G) + 1
        LV = np.full((nz, nx), -np.inf)
        for lk in idx['lakes']:
            b = lk['box']
            if b[2] < x0 or b[0] > x0 + nx * G or b[3] < z0 or b[1] > z0 + nz * G:
                continue
            a0, a1 = max(0, int(round((b[0] - x0) / G))), min(nx, int(round((b[2] - x0) / G)))
            c0, c1 = max(0, int(round((b[1] - z0) / G))), min(nz, int(round((b[3] - z0) / G)))
            LV[c0:c1, a0:a1] = np.maximum(LV[c0:c1, a0:a1], lk['level'])
        inside = np.isfinite(LV)
        self.lake_raster = (inside, x0, z0, G)
        if not inside.any():
            return np.full(X.shape, -np.inf)
        # each point's level: its nearest lake pixel's
        _d, ij = ndimage.distance_transform_edt(~inside, return_indices=True)
        lev = LV[ij[0], ij[1]]
        if boxes:
            occ = inside.astype(float)
        else:
            # the pixels' outline rounded (a Gaussian of a third of a pixel) and wavered (a smooth field a pixel across), so
            # the shore is a lake's, not a pixel's: its corners round, its sides wander
            occ = ndimage.gaussian_filter(inside.astype(float), LAKE_ROUND / G)
            rng = np.random.default_rng(23)
            wob = ndimage.gaussian_filter(rng.standard_normal(occ.shape), 2000.0 / G * 0.5)
            occ = occ + LAKE_WOBBLE * wob / max(float(np.abs(wob).max()), 1e-9)
        fi, fj = (X - x0) / G, (Z - z0) / G
        o = ndimage.map_coordinates(occ, [fj, fi], order=1, mode='nearest')
        L = ndimage.map_coordinates(lev, [fj, fi], order=0, mode='nearest')
        return np.where(o > 0.5, L, -np.inf)

    def _rivers(self):
        """each river through the box as a drawn polyline with its drawn bed; the drawn ground carved down to it (a 2-cell
        channel) so its falls stand as cascades; the steep reaches' points (the cascades) kept for the views"""
        out, casc = [], []
        ny, nx = self.H.shape
        xmin, xmax = float(self.X.min()), float(self.X.max())
        zmin, zmax = float(self.Z.min()), float(self.Z.max())
        for r in self.river_recs:
            p = np.array(r['pts'], float)
            bed = np.array(r['bed'], float)
            if p[:, 0].max() < xmin or p[:, 0].min() > xmax or p[:, 1].max() < zmin or p[:, 1].min() > zmax:
                continue
            d = self.W.forward(p[:, 0], p[:, 1])
            bd = self.v(bed, p[:, 0], p[:, 1])
            if self.lens:
                # a lens's steeper version, its weight rising downstream, could lift a falling bed: water never climbs
                bd = np.minimum.accumulate(bd)
            inside = (d[0] >= self.s0) & (d[0] <= self.S[0, -1]) & (d[1] >= self.t0) & (d[1] <= self.T[-1, 0])
            if inside.sum() < 2:
                continue
            # real grade over about a kilometre of the river's own length: the cascades
            s = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
            g = np.zeros(len(p))
            for i in range(len(p)):
                j = np.searchsorted(s, s[i] + 1000.0)
                if j < len(p):
                    g[i] = (bed[i] - bed[j]) / max(s[j] - s[i], 1.0)
            for i in np.nonzero(inside & (g > CASCADE_GRADE))[0]:
                casc.append((float(d[0, i]), float(d[1, i]), r['name'], float(g[i])))
            # carve: every drawn cell within a cell of the line down to the bed (densified at half a cell); a bake with its own
            # bank (bake_drawn_ground's graded one) skips the stamp
            seg = np.hypot(np.diff(d[0]), np.diff(d[1]))
            for a in (range(len(p) - 1) if self.stamp_rivers else ()):
                if not (inside[a] or inside[a + 1]):
                    continue
                n = max(2, int(seg[a] / (self.cell * 0.5)) + 1)
                for f in np.linspace(0.0, 1.0, n):
                    ps, pt = d[0, a] + (d[0, a + 1] - d[0, a]) * f, d[1, a] + (d[1, a + 1] - d[1, a]) * f
                    hb = bd[a] + (bd[a + 1] - bd[a]) * f
                    i, j = int(round((ps - self.s0) / self.cell)), int(round((pt - self.t0) / self.cell))
                    if 0 <= j < ny and 0 <= i < nx:
                        sl = (slice(max(j - 1, 0), j + 2), slice(max(i - 1, 0), i + 2))
                        self.H[sl] = np.minimum(self.H[sl], hb - 0.6)
            keep = inside | np.roll(inside, 1) | np.roll(inside, -1)
            out.append({'name': r['name'], 'model_id': r['id'],
                        'pts': [[round(float(d[0, i]), 1), round(float(d[1, i]), 1), round(float(bd[i]), 2)]
                                for i in np.nonzero(keep)[0]]})
        self.cascades = casc
        return out

    def terraces(self):
        """the provisional terrace ground (the docstring): a mask on the cells"""
        gz, gx = np.gradient(self.Hr, self.cell)
        real_slope = np.hypot(gx, gz) / self.k
        lake_towns = [t for t in towns().values() if t['kind'] == 'lake-town']
        near_town = np.zeros(self.S.shape, bool)
        for t in lake_towns:
            near_town |= np.hypot(self.X - t['x'], self.Z - t['z']) < 8000.0
        theo = np.hypot(self.X - THEO_TERR[0][0], self.Z - THEO_TERR[0][1]) < THEO_TERR[1]
        near_water = ndimage.distance_transform_edt(~self.wet) * self.cell * self.k < 6000.0
        return (real_slope > 0.06) & (real_slope < 0.40) & (self.Hr < 1500.0) & ~self.wet & (theo | near_town) & near_water


def pick(pts, cellsz, cap):
    """one point a bin, at most CAP, spread (the strongest first within a bin)"""
    seen, out = set(), []
    for p in pts:
        b = (int(p[0] // cellsz), int(p[1] // cellsz))
        if b not in seen:
            seen.add(b)
            out.append(p)
    if len(out) > cap:
        out = [out[i] for i in np.linspace(0, len(out) - 1, cap).astype(int)]
    return out


def view_score(D, targets, step=2):
    """per cell (at STEP cells), the sum over targets in sight within VIEW_R of (1 - d/R)^2; and per target kind a hit count"""
    H = D.H[::step, ::step]
    c = D.cell * step
    ny, nx = H.shape
    S = D.S[::step, ::step]
    T = D.T[::step, ::step]
    score = np.zeros(H.shape)
    kinds = {}
    for (ts, tt, kind) in targets:
        ti, tj = (ts - D.s0) / c, (tt - D.t0) / c
        if not (0 <= ti < nx - 1 and 0 <= tj < ny - 1):
            continue
        th = ndimage.map_coordinates(H, [[tj], [ti]], order=1)[0] + 3.0
        dist = np.hypot(S - ts, T - tt)
        m = dist < VIEW_R
        js, is_ = np.nonzero(m)
        eye = H[js, is_] + 1.7
        n = int(VIEW_R / c) + 1
        vis = np.ones(js.size, bool)
        for f in np.linspace(0.04, 0.96, n):
            pi = is_ + (ti - is_) * f
            pj = js + (tj - js) * f
            gh = H[np.clip(np.round(pj).astype(int), 0, ny - 1), np.clip(np.round(pi).astype(int), 0, nx - 1)]
            vis &= gh < eye + (th - eye) * f
        # a cascade is the rare sight (few in the corridor), the terraces common: a cascade counts CASCADE_W times
        w = (1.0 - dist[js, is_] / VIEW_R) ** 2 * vis * (CASCADE_W if kind == 'cascades' else 1.0)
        score[js, is_] += w
        kinds.setdefault(kind, np.zeros(H.shape))[js[vis], is_[vis]] += 1
    full = ndimage.zoom(score, step, order=1)[:D.H.shape[0], :D.H.shape[1]]
    pad = lambda a: np.pad(a, ((0, D.H.shape[0] - a.shape[0]), (0, D.H.shape[1] - a.shape[1])), mode='edge')
    full = pad(full)
    norm = np.percentile(full[full > 0], 90) if (full > 0).any() else 1.0
    seen = {k: pad(ndimage.zoom((v > 0).astype(float), step, order=0)[:D.H.shape[0], :D.H.shape[1]]) > 0.5 for k, v in kinds.items()}
    return np.clip(full / norm, 0.0, 1.0), seen


def trail(D, a, b, view=None, scenic=SCENIC, cap=None, coarse=None, avoid=None):
    """the least-cost walk (the docstring) from drawn a to drawn b on D's cells (every COARSE-th). AVOID (D's grid, >= 1, or
    None): a cost factor on each move, the mean of its ends' (bake_drawn_ground.leave_wall: a caldera wall's face)"""
    cap = SEARCH_CAP if cap is None else cap
    st = coarse or max(1, int(round(20.0 / D.cell)))
    H = D.H[::st, ::st]
    # a search cell is wet if any of the bake's cells round it is (a lagoon's edge between the search's cells kept it dry and
    # the trail walked 8 m under Theodiga's lagoon, 2026-12-04)
    wet = ndimage.maximum_filter(D.wet, size=st + 1)[::st, ::st]   # one bake cell's margin: a shore path stays a shore path
    V = None if view is None else view[::st, ::st]
    AV = None if avoid is None else avoid[::st, ::st]
    c = D.cell * st
    nz, nx = H.shape
    # rivers: the cells their lines cross (a ford's cost)
    riv = np.zeros(H.shape, bool)
    for r in D.rivers:
        p = np.array(r['pts'])
        for q in range(len(p) - 1):
            n = max(2, int(math.hypot(*(p[q + 1, :2] - p[q, :2])) / (c * 0.5)) + 1)
            for f in np.linspace(0, 1, n):
                i = int(round((p[q, 0] + (p[q + 1, 0] - p[q, 0]) * f - D.s0) / c))
                j = int(round((p[q, 1] + (p[q + 1, 1] - p[q, 1]) * f - D.t0) / c))
                if 0 <= j < nz and 0 <= i < nx:
                    riv[j, i] = True
    idx = np.arange(nz * nx).reshape(nz, nx)
    rows, cols, wts = [], [], []
    for dj, di in NEIGH:
        j0, j1 = max(0, -dj), nz - max(0, dj)
        i0, i1 = max(0, -di), nx - max(0, di)
        A = H[j0:j1, i0:i1]
        B = H[j0 + dj:j1 + dj, i0 + di:i1 + di]
        L = c * math.hypot(dj, di)
        # the ground halfway along a long move too (a knight's move hopped a bump between its ends)
        ma, mb = (dj // 2, di // 2), (dj - dj // 2, di - di // 2)
        Mh = 0.5 * (H[j0 + ma[0]:j1 + ma[0], i0 + ma[1]:i1 + ma[1]] + H[j0 + mb[0]:j1 + mb[0], i0 + mb[1]:i1 + mb[1]]) if max(abs(dj), abs(di)) > 1 else 0.5 * (A + B)
        g = np.maximum(np.abs(Mh - A), np.abs(B - Mh)) / (0.5 * L)
        w = L * (1.0 + K_G * g * g) * np.where(g > cap, PEN, 1.0)
        if V is not None and scenic > 0:
            vv = 0.5 * (V[j0:j1, i0:i1] + V[j0 + dj:j1 + dj, i0 + di:i1 + di])
            w = w * (1.0 - scenic * vv)
        if AV is not None:
            w = w * 0.5 * (AV[j0:j1, i0:i1] + AV[j0 + dj:j1 + dj, i0 + di:i1 + di])
        rv =riv[j0 + dj:j1 + dj, i0 + di:i1 + di] & ~riv[j0:j1, i0:i1]
        w = w + rv * FORD
        ok = ~wet[j0:j1, i0:i1] & ~wet[j0 + dj:j1 + dj, i0 + di:i1 + di]
        ia, ib = idx[j0:j1, i0:i1][ok], idx[j0 + dj:j1 + dj, i0 + di:i1 + di][ok]
        rows += [ia, ib]
        cols += [ib, ia]
        wts += [w[ok], w[ok]]
    M = coo_matrix((np.concatenate(wts), (np.concatenate(rows), np.concatenate(cols))), shape=(nz * nx, nz * nx)).tocsr()

    def node(p):
        i = int(round((p[0] - D.s0) / c))
        j = int(round((p[1] - D.t0) / c))
        # the nearest dry cell
        if wet[j, i]:
            dd, (jj, ii) = ndimage.distance_transform_edt(wet, return_indices=True)
            j, i = int(jj[j, i]), int(ii[j, i])
        return j * nx + i
    src, dst = node(a), node(b)
    _, pred = dijkstra(M, indices=src, return_predecessors=True)
    path = [dst]
    while path[-1] != src and path[-1] >= 0:
        path.append(pred[path[-1]])
    if path[-1] != src:
        return None
    path = np.array(path[::-1])
    pj, pi = path // nx, path % nx
    return np.stack([D.s0 + pi * c, D.t0 + pj * c], 1)


def smooth(path, step=5.0, passes=2):
    P = np.array(path, float)
    for _ in range(passes):
        Q = [P[0]]
        for k in range(len(P) - 1):
            Q.append(0.75 * P[k] + 0.25 * P[k + 1])
            Q.append(0.25 * P[k] + 0.75 * P[k + 1])
        Q.append(P[-1])
        P = np.array(Q)
    s = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    t = np.arange(0.0, s[-1], step)
    return np.stack([np.interp(t, s, P[:, 0]), np.interp(t, s, P[:, 1])], 1)


def h_at(D, P):
    return ndimage.map_coordinates(D.H, [(P[:, 1] - D.t0) / D.cell, (P[:, 0] - D.s0) / D.cell], order=1, mode='nearest')


def bench(D, P, cap=GRADE_CAP * 0.95, step=5.0, pin=None):
    """THE TRAIL'S OWN PROFILE, as a trail is built: the ground along it (P at STEP metres) graded to CAP along its length (the
    highest profile under the ground whose grade stays under CAP and the lowest over it, averaged: bake_strip.limit_grade's
    rule in one dimension), so a crossing of a river's channel becomes a bridge and a bump a cut. PIN ({index: height} or
    None): heights the profile takes there (a trail's arrival in a town, a stretch shared with another trail), the envelopes
    grading away from them. Returns the profile and the cut (+) and fill (-) at each point"""
    g0 = h_at(D, P)
    g = g0.copy()
    pi = np.array(sorted(pin), int) if pin else np.zeros(0, int)
    pv = np.array([pin[i] for i in pi], float) if pin else np.zeros(0)
    # each step's own rise: the chord between two points, shorter than STEP round a switchback's corner
    d = cap * np.hypot(*np.diff(P, axis=0).T)
    if len(pi):
        u = np.full(len(g), np.inf)
        l = np.full(len(g), -np.inf)
        u[pi] = pv
        l[pi] = pv
        for i in range(len(d)):
            if u[i] + d[i] < u[i + 1]:
                u[i + 1] = u[i] + d[i]
            if l[i] - d[i] > l[i + 1]:
                l[i + 1] = l[i] - d[i]
        for i in range(len(d) - 1, -1, -1):
            if u[i + 1] + d[i] < u[i]:
                u[i] = u[i + 1] + d[i]
            if l[i + 1] - d[i] > l[i]:
                l[i] = l[i + 1] - d[i]
        g = np.where(l <= u, np.clip(g, l, u), 0.5 * (l + u))
        g[pi] = pv
    lo, hi = g.copy(), g.copy()
    for _ in range(len(g)):
        lo2 = np.minimum(lo, np.minimum(np.concatenate([[np.inf], lo[:-1] + d]), np.concatenate([lo[1:] + d, [np.inf]])))
        hi2 = np.maximum(hi, np.maximum(np.concatenate([[-np.inf], hi[:-1] - d]), np.concatenate([hi[1:] - d, [-np.inf]])))
        lo2[pi] = pv
        hi2[pi] = pv
        if np.array_equal(lo2, lo) and np.array_equal(hi2, hi):
            break
        lo, hi = lo2, hi2
    prof = 0.5 * (lo + hi)
    return prof, g0 - prof


# THE RIVERS' NUMBERS. The drawn world's index (bake_drawn_ground) calls its rivers 'xd.river.<number>', and the game goes by
# those numbers: the dam, Oidong's Great Cataract, the lake cities' mounts, the towns' layouts, the committed exports. They are
# the first drawn bakes', which numbered their 23 rivers by place (the X1 boxes in turn, each in the scale model's order). By
# place, a river that comes in moves every one after it (scale model edit 51's three moved 10 to 22 up by three), so each of
# the 23 keeps its number here, by its id in the scale model (tools/scale-model/model/data/rivers.json). The name, spelled as
# there, is what bake_drawn_ground --check knows it by. A river a new script goes by gets a row of its own; a number is never
# given to another river
ALPH = 'r070'
RIVER_NUMBERS = (
    (0, ALPH, 'Ālph'), (1, 'r272', 'Qol Sitrīm'), (2, 'r442', 'Solt Sitrīm'), (3, 'r488', 'Sakāi Drāi'),
    (4, 'r492', 'Bhon Drāi'), (5, 'r613', 'Girīn Drāi'), (6, 'r616', 'Dhom Drāi'), (7, 'r753', 'Barāit Drāi'),
    (8, 'r754', 'Neet Gill'), (9, 'r_pher_swit', 'Swīt Sitrīm'), (10, 'r469', 'Sanõ Drāi'), (11, 'r585', 'Sekrid Drāi'),
    (12, 'r640', 'Wĩd Drāi'), (13, 'r683', 'Āis Drāi'), (14, 'r713', 'Āirã Drāi'), (15, 'r770', 'Kilīā Drāi'),
    (16, 'r_xanadu_low_cataracts', 'Nahr ash-Shalālāt'), (17, 'r107', 'Keb Riwā'), (18, 'r682', 'Sitār Drāi'),
    (19, 'r786', 'Jed Drāi'), (20, 'r836', 'Red Drāi'), (21, 'r837', 'Keb Drāi'), (22, 'r_gh_spillway', 'Āirã Sitrīm'))


def river_numbers(rivers):
    """each of the bake's rivers' number: RIVER_NUMBERS' own, the others after the highest of those in the order of their model
    ids (as text: a few of the model's are numbers)"""
    of = {m: q for q, m, _name in RIVER_NUMBERS}
    first = max(of.values()) + 1
    rest = sorted((r['model_id'] for r in rivers if r['model_id'] not in of), key=str)
    of.update((m, first + q) for q, m in enumerate(rest))
    return [of[r['model_id']] for r in rivers]


def _alph(rivers):
    """the Ālph among an index's rivers (by its number) or the bake's own records (by its model id), or None"""
    return next((r for r in rivers if r.get('id') == 'xd.river.0' or r.get('model_id') == ALPH), None)


# THE TRAILS ARRIVE AT THEODIGA'S GATE SQUARE (the owner, 2026-12-09, through the coordinator): both legs come up from the
# lake's side to the outer kora's nearest point to Gate Square, sharing the last ARRIVE_SHARE metres, within the grade. The
# town is laid again whenever its ground changes, so the square is read by its landmark id from the town's own record
# (settlements/theodiga/world/lay_town.js), in the dam's frame (u east of the axis, w downstream, y over the dam's foot),
# and set down through the dam's site as xa_dam.gd does (its axis, the drawn Ālph's way there, its foot). If the square
# cannot be reached in grade the Silt Road's head is the fallback; never the Salvage Road's (it faces the gorge)
THEO_TOWN = os.path.join(ROOT, 'godot', 'data', 'theodiga', 'town-laid.json')
ARRIVE_ID, ARRIVE_WAY, ARRIVE_FALLBACK = 'th.town.square', 'the outer kora', 'th.town.head.silt'
ARRIVE_REACH = 2500.0     # metres of a leg before its old end routed again into the square
ARRIVE_SHARE = 500.0      # metres the two legs share up to the square
ARRIVE_CAP = 0.11         # the search's grade there (trail's cap), under the bench's
ARRIVE_COARSE = 4         # the search's grid in D's cells: a switchback's legs stand four cells apart (diagonals 45 m)


def _gd_const(path, name):
    """a number from a const in a .gd file (`const NAME := 1.5`, `const NAME := 273.0 * DAM_S` with DAM_S's own), or a
    Vector2's pair"""
    src = open(os.path.join(ROOT, 'godot', path), encoding='utf-8').read()
    m = re.search(r'^const %s\s*:?=\s*([^#\n]+)' % re.escape(name), src, re.M)
    if m is None:
        raise KeyError('%s: no const %s' % (path, name))
    expr = m.group(1).strip()
    v = re.match(r'Vector2\(([-\d.]+),\s*([-\d.]+)\)', expr)
    if v:
        return np.array([float(v.group(1)), float(v.group(2))])
    for nm in re.findall(r'[A-Z_][A-Z0-9_]+', expr):
        expr = expr.replace(nm, repr(float(_gd_const(path, nm))))
    return float(eval(expr, {'__builtins__': {}}))


def axis_sphere_for_k(k=None):
    """Theodiga's dam axis in drawn sphere metres for scale factor k (exact 1:20 const when k is None or WM.K)"""
    c20 = _gd_const('xanadu/xa_dam.gd', 'AXIS_SPHERE')
    if k is None or abs(float(k) - float(WM.K)) < 1e-6:
        return c20
    rx, rz = WM.build(k=WM.K).inverse(np.array([c20[0]]), np.array([c20[1]]))
    d = WM.build(k=float(k)).forward(rx, rz)[:, 0]
    return np.array([float(d[0]), float(d[1])])


def _dam_frame(rivers, k=None):
    """the dam's frame in drawn metres as xa_dam.gd sets it: (c, n, d, foot), or None without the Ālph"""
    c = axis_sphere_for_k(k)
    foot = (_gd_const('krator/xa_region_ground.gd', 'THEO_LEVEL') + _gd_const('xanadu/xa_dam.gd', 'PAGE_OVER')
            - _gd_const('krator/xa_region_ground.gd', 'DAM_SILL'))
    rv = _alph(rivers)
    if rv is None:
        return None
    R = np.array(rv['pts'], float)[:, :2]
    idx_k = int(np.argmin(np.hypot(*(R - c).T)))
    d = R[min(idx_k + 3, len(R) - 1)] - R[max(idx_k - 3, 0)]
    d = d / np.hypot(*d)
    return c, np.array([d[1], -d[0]]), d, foot


TOWN_LOT_PAD = 4.0        # metres round a lot the arrival's search may not enter
TOWN_NEAR = 36.0          # metres past a lot's half-diagonal: a trail point this near is by the town, and its bench is not cut
                          # (BENCH_W + BENCH_EASE: the cut would reach the ground the lot was seated on)


def theodiga_town(rivers, k=None):
    """Theodiga's lots and ways in drawn metres (the town's record, by the dam's frame): {'lots': [(4, 2) corners], 'lot_c':
    (n, 2), 'lot_r': (n,), 'ways': [((m, 2) points, (m,) world heights, half-width)]}, or None"""
    if not os.path.exists(THEO_TOWN):
        return None
    fr = _dam_frame(rivers, k=k)
    if fr is None:
        return None
    c, n, d, foot = fr
    T = json.load(open(THEO_TOWN, encoding='utf-8'))
    to = lambda u, w: c + np.multiply.outer(u, n) + np.multiply.outer(w, d)
    lots, lc, lr = [], [], []
    for L in T.get('lots', []):
        ry = float(L.get('ry', 0.0))
        ca, sa = math.cos(ry), math.sin(ry)
        hw, hd = 0.5 * float(L['w']), 0.5 * float(L['d'])
        cs = [(float(L['x']) + ca * x + sa * z, float(L['z']) - sa * x + ca * z) for x, z in ((-hw, -hd), (hw, -hd), (hw, hd), (-hw, hd))]
        U = np.array(cs)
        lots.append(to(U[:, 0], U[:, 1]))
        lc.append(to(float(L['x']), float(L['z'])))
        lr.append(math.hypot(hw, hd))
    ways = []
    for W in T.get('ways', []):
        K = np.array(W['pts'], float)
        if len(K) < 2:
            continue
        ways.append((to(K[:, 0], K[:, 2]), foot + K[:, 1], 0.5 * float(W.get('w', 4.0))))
    return {'lots': lots, 'lot_c': np.array(lc), 'lot_r': np.array(lr), 'ways': ways}


def on_lots(P, town, pad=0.0):
    """P's points on a lot (its rectangle grown by PAD)"""
    from matplotlib.path import Path as MPath
    out = np.zeros(len(P), bool)
    if town is None:
        return out
    for L, cc, r in zip(town['lots'], town['lot_c'], town['lot_r']):
        m = np.hypot(P[:, 0] - cc[0], P[:, 1] - cc[1]) < r + pad + 1.0
        if m.any():
            Lp = cc + (L - cc) * (1.0 + pad / max(np.hypot(*(L - cc).T).min(), 1.0))
            out[np.flatnonzero(m)[MPath(Lp).contains_points(P[m])]] = True
    return out


def in_town(P, town):
    """P's points in the town: within TOWN_NEAR of a lot (its centre's reach plus its half-diagonal)"""
    if town is None or not len(town['lot_c']):
        return np.zeros(len(P), bool)
    from scipy.spatial import cKDTree
    js = cKDTree(town['lot_c']).query_ball_point(P, TOWN_NEAR + float(town['lot_r'].max()))
    out = np.zeros(len(P), bool)
    for i, J in enumerate(js):
        out[i] = any(math.hypot(*(P[i] - town['lot_c'][j])) < TOWN_NEAR + town['lot_r'][j] for j in J)
    return out


def theodiga_arrival(rivers, which=ARRIVE_ID, k=None):
    """the drawn point (s, t) and world height where the trails arrive in Theodiga: for the square, the outer kora's point
    nearest its middle; for a road's head, its point. None without the town's record or the Ālph"""
    if not os.path.exists(THEO_TOWN):
        return None
    T = json.load(open(THEO_TOWN, encoding='utf-8'))
    c = axis_sphere_for_k(k)
    foot = (_gd_const('krator/xa_region_ground.gd', 'THEO_LEVEL') + _gd_const('xanadu/xa_dam.gd', 'PAGE_OVER')
            - _gd_const('krator/xa_region_ground.gd', 'DAM_SILL'))
    rv = _alph(rivers)
    if rv is None:
        return None
    R = np.array(rv['pts'], float)[:, :2]
    idx_k = int(np.argmin(np.hypot(*(R - c).T)))
    d = R[min(idx_k + 3, len(R) - 1)] - R[max(idx_k - 3, 0)]
    d = d / np.hypot(*d)
    n = np.array([d[1], -d[0]])
    lm = [l for l in T.get('landmarks', []) if l.get('id') == which]
    if not lm:
        return None
    lm = lm[0]
    if 'corners' in lm:
        mid = np.mean(np.array(lm['corners'], float), 0)
        way = [w for w in T.get('ways', []) if w.get('tag') == ARRIVE_WAY]
        if not way:
            return None
        K = np.array(way[0]['pts'], float)
        j = int(np.argmin(np.hypot(K[:, 0] - mid[0], K[:, 2] - mid[1])))
        u, y, w = K[j]
    else:
        u, y, w = float(lm['x']), float(lm['y']), float(lm['z'])
    p = c + n * u + d * w
    return {'id': which, 's': float(p[0]), 't': float(p[1]), 'y': float(foot + y), 'u': float(u), 'w': float(w)}


def arrive(D, P, gate, reach=ARRIVE_REACH, cap=ARRIVE_CAP, town=None):
    """P's end routed again into GATE: from the point REACH metres before its end, the least-cost walk (trail, at CAP) on D's
    ground to the gate; with TOWN (theodiga_town), round its lots (TOWN_LOT_PAD; the gate on the outer kora faces open ground
    from the south round to the west): routed on the bare ground the arrival crossed 51 lots, one 0.5 m from its middle
    (2026-12-09). Returns the new path, or None"""
    arc = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    a = int(np.searchsorted(arc, max(arc[-1] - reach, 0.0)))
    g = np.array([gate['s'], gate['t']])
    seg = np.vstack([P[a:], g])
    m = 1500.0
    c = D.cell
    nz, nx = D.H.shape
    i0 = max(int((seg[:, 0].min() - m - D.s0) / c), 0)
    i1 = min(int((seg[:, 0].max() + m - D.s0) / c) + 1, nx)
    j0 = max(int((seg[:, 1].min() - m - D.t0) / c), 0)
    j1 = min(int((seg[:, 1].max() + m - D.t0) / c) + 1, nz)
    sub = type('Sub', (), {})()
    sub.H, sub.wet, sub.rivers, sub.cell = D.H[j0:j1, i0:i1], D.wet[j0:j1, i0:i1], D.rivers, c
    sub.s0, sub.t0 = D.s0 + i0 * c, D.t0 + j0 * c
    if town is not None:
        from matplotlib.path import Path as MPath
        S_, T_ = np.meshgrid(sub.s0 + np.arange(i1 - i0) * c, sub.t0 + np.arange(j1 - j0) * c)
        Q = np.stack([S_.ravel(), T_.ravel()], 1)
        block = np.zeros(len(Q), bool)
        for L in town['lots']:
            m = (np.abs(Q[:, 0] - L[:, 0].mean()) < 60.0) & (np.abs(Q[:, 1] - L[:, 1].mean()) < 60.0)
            if m.any():
                ctr = L.mean(0)
                Lp = ctr + (L - ctr) * (1.0 + TOWN_LOT_PAD / max(np.hypot(*(L - ctr).T).min(), 1.0))
                block[np.flatnonzero(m)[MPath(Lp).contains_points(Q[m])]] = True
        # the gate's own cell stays open (it stands on the kora, between lots)
        block[np.hypot(Q[:, 0] - g[0], Q[:, 1] - g[1]) < 1.5 * c] = False
        sub.wet = sub.wet | block.reshape(S_.shape)
    R = trail(sub, P[a], g, coarse=ARRIVE_COARSE, cap=cap)
    if R is None:
        return None
    R = smooth(np.vstack([P[a], R[1:-1], g]), step=5.0, passes=2)
    return np.vstack([P[:a], R, g])


def river_near(D, P, r=30.0):
    pts = []
    for rv in D.rivers:
        p = np.array(rv['pts'])
        for q in range(len(p) - 1):
            for f in np.linspace(0, 1, 6):
                pts.append(p[q, :2] + (p[q + 1, :2] - p[q, :2]) * f)
    if not pts:
        return np.zeros(len(P), bool)
    from scipy.spatial import cKDTree
    dist, _ = cKDTree(np.array(pts)).query(P)
    return dist < r


def walk_numbers(D, P, seen=None, view=None, pin=None):
    h, cut = bench(D, P, pin=pin)
    nr = river_near(D, P)
    seg = np.hypot(np.hypot(*np.diff(P, axis=0).T), np.diff(h))
    L = float(seg.sum())
    # the grade over 20 m of trail (a Chaikin corner and the 10 m cells' facets read no steeper than the walker feels them)
    d = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    dd = np.arange(0.0, d[-1], 5.0)
    hh = np.interp(dd, d, h)
    g = np.abs(hh[4:] - hh[:-4]) / 20.0
    out = {'len_m': round(L, 0), 'min_6ms': round(L / WALK / 60.0, 1), 'max_grade': round(float(g.max()), 3),
           'p95_grade': round(float(np.percentile(g, 95)), 3), 'over_cap_pct': round(100.0 * float((g > GRADE_CAP + 0.005).mean()), 2),
           'climb_m': round(float(np.clip(np.diff(h), 0, None).sum()), 0), 'straight_m': round(float(np.hypot(*(P[-1] - P[0]))), 0)}
    out['winding'] = round(out['len_m'] / max(out['straight_m'], 1.0), 2)
    # the bench: cuts and fills off the rivers, and the bridges (fills where a river's channel is crossed)
    land = ~nr
    out['cut_fill_p95_m'] = round(float(np.percentile(np.abs(cut[land]), 95)), 1) if land.any() else 0.0
    out['cut_fill_max_m'] = round(float(np.abs(cut[land]).max()), 1) if land.any() else 0.0
    out['bridges'] = int(np.sum(np.diff(np.concatenate([[0], (nr & (cut < -1.0)).astype(int), [0]])) == 1))
    out['bridge_max_m'] = round(float(-cut[nr].min()), 1) if nr.any() else 0.0
    if seen is not None:
        ii = np.clip(np.round((P[:, 0] - D.s0) / D.cell).astype(int), 0, D.H.shape[1] - 1)
        jj = np.clip(np.round((P[:, 1] - D.t0) / D.cell).astype(int), 0, D.H.shape[0] - 1)
        for k, m in seen.items():
            out['sees_%s_pct' % k] = round(100.0 * float(m[jj, ii].mean()), 1)
        anyv = np.zeros(len(P), bool)
        for m in seen.values():
            anyv |= m[jj, ii]
        out['sees_any_pct'] = round(100.0 * float(anyv.mean()), 1)
    if view is not None:
        ii = np.clip(np.round((P[:, 0] - D.s0) / D.cell).astype(int), 0, D.H.shape[1] - 1)
        jj = np.clip(np.round((P[:, 1] - D.t0) / D.cell).astype(int), 0, D.H.shape[0] - 1)
        out['view_mean'] = round(float(view[jj, ii].mean()), 3)
    return out, h


def scenery(D):
    casc = sorted(D.cascades, key=lambda c: -c[3])
    ct = [(c[0], c[1], 'cascades') for c in pick(casc, 150.0, 70)]
    m = D.terraces()
    js, is_ = np.nonzero(m)
    order = np.random.default_rng(5).permutation(js.size)
    tp = [(float(D.S[js[o], is_[o]]), float(D.T[js[o], is_[o]])) for o in order]
    tt = [(p[0], p[1], 'terraces') for p in pick(tp, 250.0, 70)]
    return ct + tt, m


def run(k, cell, scenic=SCENIC, verbose=True):
    D = Drawn(k, cell).bake()
    targets, terr = scenery(D)
    view, seen = view_score(D, targets, step=max(1, int(round(40.0 / cell))))
    legs = []
    paths = []
    for (na, a, _), (nb, b, _) in zip(D.stops[:-1], D.stops[1:]):
        p = trail(D, a, b, view, scenic)
        if p is None:
            legs.append({'from': na, 'to': nb, 'trail': None})
            paths.append(None)
            continue
        P = smooth(p)
        nums, h = walk_numbers(D, P, seen, view)
        legs.append(dict({'from': na, 'to': nb}, **nums))
        paths.append((P, h))
    if verbose:
        print('k %g, %g m cells: %d x %d; %d cascade and %d terrace targets; lakes and lagunas in the box: %d cells wet' % (
            k, cell, D.H.shape[1], D.H.shape[0], sum(1 for t in targets if t[2] == 'cascades'), sum(1 for t in targets if t[2] == 'terraces'),
            int(D.wet.sum())))
        for L in legs:
            print('  %s' % L)
    return D, legs, paths, view, seen, targets


def tune():
    print('the owner\'s legs: Erehwon-Theodiga %g min, Theodiga-Qiblai %g min at %g m/s' % (TARGET_MIN[0], TARGET_MIN[1], WALK))
    best = None
    for k in (20.0, 25.0, 30.0, 35.0, 40.0):
        _D, legs, _p, _v, _s, _t = run(k, 20.0)
        if any(L.get('min_6ms') is None for L in legs):
            continue
        err = sum(((L['min_6ms'] - t) / t) ** 2 for L, t in zip(legs, TARGET_MIN))
        print('  k %g: %s; error %.3f' % (k, ', '.join('%s-%s %.1f min' % (L['from'], L['to'], L['min_6ms']) for L in legs), err), flush=True)
        if best is None or err < best[0]:
            best = (err, k)
    print('best k: %g' % best[1])


def corridor_json(k=None):
    """corridor JSON path for scale factor k (per-k file when k != WM.K and exists, else corridor.json)"""
    if k is not None and abs(float(k) - float(WM.K)) > 1e-6:
        pk = os.path.join(OUT, 'corridor-k%g.json' % float(k))
        if os.path.exists(pk):
            return pk
    return os.path.join(OUT, 'corridor.json')


def bake(k):
    os.makedirs(OUT, exist_ok=True)
    D, legs, paths, view, seen, targets = run(k, 10.0)
    tw = terrace_weight(D, paths)
    carve_bench(D, paths)
    name = 'k%g' % k
    D.H.astype(np.float32).tofile(os.path.join(OUT, 'corridor-%s.f32' % name))
    np.where(np.isnan(D.Ldraw), -1e6, D.Ldraw).astype(np.float32).tofile(os.path.join(OUT, 'corridor-%s-water.f32' % name))
    tw.astype(np.float32).tofile(os.path.join(OUT, 'corridor-%s-terraces.f32' % name))
    views = viewpoints(D, paths, view, targets)
    print('terraces: %d cells weighted over 0.5; views: %s' % (int((tw > 0.5).sum()), ', '.join(v['name'] for v in views)))
    e = {'patch': 'corridor', 'version': name, 'k': k, 'heights': 'c', 'file': 'corridor-%s.f32' % name,
         'water_file': 'corridor-%s-water.f32' % name, 'terrace_file': 'corridor-%s-terraces.f32' % name,
         'terrace_rise': TERR_RISE, 'terrace_riser': TERR_RISER,
         'nx': int(D.H.shape[1]), 'nz': int(D.H.shape[0]), 's0': D.s0, 't0': D.t0,
         'footprints': [{'name': n, 's': round(float(p[0]), 1), 't': round(float(p[1]), 1), 'r': 0.0} for n, p, _t in D.stops],
         'legs': legs, 'rivers': D.rivers, 'views': views,
         'trails': [None if p is None else [[round(float(a), 1), round(float(b), 1), round(float(c), 2)] for (a, b), c in zip(p[0], p[1])] for p in paths]}
    doc = {'format': 'krator-xanadu-corridor', 'version': 1, 'from': 'openworld/xanadu-sphere/tools/bake_corridor.py',
           'base_m': BASE, 'water_m': BASE, 'cell_m': D.cell, 'blend_m': 0.0, 'walk_ms': WALK, 'grade_cap': GRADE_CAP,
           'frame': 'drawn metres in the sphere\'s frame: s east (Godot +x), t south (Godot +z: the shots draw z = t); heights metres above sea level',
           'entries': [e]}
    json.dump(doc, open(os.path.join(OUT, 'corridor-%s.json' % name), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    if abs(float(k) - float(WM.K)) < 1e-6 or not os.path.exists(os.path.join(OUT, 'corridor.json')):
        json.dump(doc, open(os.path.join(OUT, 'corridor.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('wrote godot/data/xanadu-corridor: %s, %d x %d cells, %d views' % (name, e['nx'], e['nz'], len(views)))
    return D, legs


BENCH_W, BENCH_EASE = 6.0, 24.0       # drawn metres: the bench's half-width at its profile, and the ease back to the ground


def terrace_weight(D, paths, feather=True):
    """each cell's terrace weight, 0 to 1 (THE TERRACES above): the mask, on the terraced slopes only, feathered by two cells;
    none on the water and its shore, nor within the trail's bench (the bench is cut through them)"""
    from scipy.spatial import cKDTree
    gz, gx = np.gradient(D.H, D.cell)
    sl = np.hypot(gx, gz)
    m = D.terraces().astype(float)
    m *= HS.smoothstep(TERR_SLOPE[0] * 0.6, TERR_SLOPE[0], sl) * (1.0 - HS.smoothstep(TERR_SLOPE[1], TERR_SLOPE[1] * 1.25, sl))
    if feather:
        m = ndimage.gaussian_filter(m, 2.0)
    dist = ndimage.distance_transform_edt(~D.wet) if D.wet.any() else np.full(D.H.shape, 1e9)
    m *= HS.smoothstep(SHORE_CELLS, SHORE_CELLS + 2.0, dist)
    P = [p[0] for p in paths if p is not None]
    if P:
        d, _ = cKDTree(np.concatenate(P)).query(np.stack([D.S.ravel(), D.T.ravel()], 1), distance_upper_bound=BENCH_W + BENCH_EASE)
        m *= HS.smoothstep(BENCH_W, BENCH_W + BENCH_EASE, np.where(np.isfinite(d), d, 1e9)).reshape(D.H.shape)
    return np.clip(m, 0.0, 1.0)


def carve_bench(D, paths, skip=None):
    """the ground cut and filled to the trails' profiles: at the profile within BENCH_W of the line, eased back to the ground
    by BENCH_EASE (no ground is moved under a lake). SKIP: per path a mask of points whose ground is left as it is (a town's,
    which its lots were seated on), or None"""
    from scipy.spatial import cKDTree
    P = np.concatenate([p[0] for p in paths if p is not None])
    h = np.concatenate([p[1] for p in paths if p is not None])
    sk = np.zeros(len(P), bool) if skip is None else np.concatenate([s_ for s_, p in zip(skip, paths) if p is not None])
    tree = cKDTree(P)
    pts = np.stack([D.S.ravel(), D.T.ravel()], 1)
    dist, ix = tree.query(pts, distance_upper_bound=BENCH_W + BENCH_EASE)
    m = np.isfinite(dist)
    m[m] = ~sk[ix[m]]
    w = 1.0 - HS.smoothstep(BENCH_W, BENCH_W + BENCH_EASE, dist[m])
    H = D.H.ravel()
    sel = np.nonzero(m)[0]
    dry = ~D.wet.ravel()[sel]
    H[sel[dry]] = H[sel[dry]] + w[dry] * (h[ix[m]][dry] - H[sel[dry]])
    D.H = H.reshape(D.H.shape)


VIEW_PITCH = (-30.0, 4.0)       # degrees: a view looks out or down on its sight, not up into a hillside (the first shots)
VIEW_NEAR = 300.0               # drawn metres: a sight nearer than this fills the frame


def sight(D, eye, at):
    """(the line from EYE to AT clears the drawn ground by half a metre, the pitch in degrees)"""
    d = math.hypot(at[0] - eye[0], at[1] - eye[1])
    n = max(2, int(d / (D.cell * 0.5)))
    f = np.linspace(0.03, 0.97, n)
    pts = np.stack([eye[0] + (at[0] - eye[0]) * f, eye[1] + (at[1] - eye[1]) * f], 1)
    gh = h_at(D, pts)
    clear = bool(np.all(gh < eye[2] + (at[2] - eye[2]) * f - 0.5))
    return clear, math.degrees(math.atan2(at[2] - eye[2], d))


def view_target(D, eye, targets):
    """the target EYE sees best: in sight, VIEW_NEAR to VIEW_R away, pitched within VIEW_PITCH; a cascade counts CASCADE_W"""
    best = None
    for (ts, tt, kind) in targets:
        d = math.hypot(ts - eye[0], tt - eye[1])
        if not (VIEW_NEAR < d < VIEW_R):
            continue
        th = float(h_at(D, np.array([[ts, tt]]))[0]) + 3.0
        clear, pitch = sight(D, eye, (ts, tt, th))
        if not clear or not (VIEW_PITCH[0] <= pitch <= VIEW_PITCH[1]):
            continue
        w = (1.0 - d / VIEW_R) ** 2 * (CASCADE_W if kind == 'cascades' else 1.0)
        if best is None or w > best[4]:
            best = (ts, tt, th, kind, w)
    return best


def viewpoints(D, paths, view, targets):
    """the shots: on each leg the trail's best-viewed points (the eye 1.7 m up, looking at the nearest seen target), and an
    oblique over each leg"""
    out = []
    for li, p in enumerate(paths):
        if p is None:
            continue
        P, h = p
        ii = np.clip(np.round((P[:, 0] - D.s0) / D.cell).astype(int), 0, D.H.shape[1] - 1)
        jj = np.clip(np.round((P[:, 1] - D.t0) / D.cell).astype(int), 0, D.H.shape[0] - 1)
        v = view[jj, ii]
        taken = []
        n = 0
        for q in np.argsort(-v)[:400]:
            if n == 2:
                break
            if any(abs(q - t) < len(P) // 5 for t in taken):
                continue
            eye = (float(P[q][0]), float(P[q][1]), float(h[q]) + 1.7)
            best = view_target(D, eye, targets)
            if best is None:
                continue
            taken.append(int(q))
            n += 1
            out.append({'name': 'leg%d-view%d-%s' % (li + 1, n, best[3]), 'eye': list(eye), 'at': [best[0], best[1], best[2]]})
        mid = P[len(P) // 2]
        span = float(np.hypot(*(P[-1] - P[0])))
        hm = float(h[len(P) // 2])
        d = (P[-1] - P[0]) / max(span, 1.0)
        side = np.array([-d[1], d[0]])
        eye = mid - side * span * 0.55 - d * span * 0.15
        out.append({'name': 'leg%d-oblique' % (li + 1), 'eye': [float(eye[0]), float(eye[1]), hm + span * 0.35], 'at': [float(mid[0]), float(mid[1]), hm]})
    return out


PIXEL_TOL = 120.0      # real metres: a shore this near a model pixel's edge lies on it
PIXEL_SHARE = 0.08     # the share of a shore on the pixels' edges a lake may have (k30: 3.3%; the box lakes 12.5%)


def on_pixels(D, wet):
    """the share of WET's shore whose real point lies within PIXEL_TOL of the model's lake pixels' outline"""
    inside, x0, z0, G = D.lake_raster
    dist = np.where(inside, ndimage.distance_transform_edt(inside), ndimage.distance_transform_edt(~inside)) * G - G * 0.5
    edge = wet & ~ndimage.binary_erosion(wet, border_value=1)
    if not edge.any():
        return 0.0
    d = ndimage.map_coordinates(dist, [(D.Z[edge] - z0) / G, (D.X[edge] - x0) / G], order=1, mode='nearest')
    return float(np.mean(d < PIXEL_TOL))


def check():
    fails = [0]

    def ok(name, good, detail=''):
        fails[0] += 0 if good else 1
        print(('PASS  ' if good else 'FAIL  ') + name + ('  (%s)' % detail if detail else ''))

    doc = json.load(open(os.path.join(OUT, 'corridor.json'), encoding='utf-8'))
    e = doc['entries'][0]
    k = float(e['k'])
    D, legs, paths, view, seen, targets = run(k, 10.0, verbose=False)
    # 1. both legs walk, within the cap
    ok('both legs have a trail', all(p is not None for p in paths))
    worst = max(L['max_grade'] for L in legs)
    over = max(L['over_cap_pct'] for L in legs)
    ok('the trails keep to the 15% grade (over 20 m of trail)', over < 1.0 and worst < 0.17, 'max %.3f, %.2f%% of the trail over 0.155' % (worst, over))
    cf = max(L['cut_fill_max_m'] for L in legs)
    cf95 = max(L['cut_fill_p95_m'] for L in legs)
    ok('the trails follow the ground: their benches cut or fill little (off the river crossings)', cf95 < 3.0 and cf < 8.0,
       'p95 %.1f m, max %.1f m; bridges %s' % (cf95, cf, ', '.join('%d (up to %.1f m)' % (L['bridges'], L['bridge_max_m']) for L in legs)))
    nc = [trail(D, D.stops[i][1], D.stops[i + 1][1], view, SCENIC, cap=10.0) for i in range(2)]
    nn = [walk_numbers(D, smooth(p))[0] for p in nc if p is not None]
    ok('negative: a walk searched with no cap needs deep cuts and fills to keep 15% (the check catches it)', max(n['cut_fill_max_m'] for n in nn) > 8.0,
       'max %.1f m' % max(n['cut_fill_max_m'] for n in nn))
    # 2. the times: the settled k30 legs, within 5%
    t = [L['min_6ms'] for L in legs]
    ok('the legs walk the settled %g and %g min at %g m/s' % (SETTLED_MIN[0], SETTLED_MIN[1], WALK),
       all(abs(a - b) / b < 0.05 for a, b in zip(t, SETTLED_MIN)), '%.1f and %.1f min' % tuple(t))
    D2, legs2, _p2, _v2, _s2, _t2 = run(k * 2.0, 20.0, verbose=False)
    t2 = [L['min_6ms'] for L in legs2]
    ok('negative: at k %g the same check fails (it catches it)' % (k * 2), not all(abs(a - b) / b < 0.05 for a, b in zip(t2, SETTLED_MIN)), '%.1f and %.1f min' % tuple(t2))
    # 3. scenic: the trail sees the cascades and terraces more than the plain least-cost walk
    plain = [trail(D, D.stops[i][1], D.stops[i + 1][1], None, 0.0) for i in range(2)]
    pn = [walk_numbers(D, smooth(p), seen, view)[0] for p in plain if p is not None]
    # the view along the trail (the mean of its cells' scores: the cascades and terraces in sight, nearer counting more)
    a_ = np.mean([L['view_mean'] for L in legs])
    b_ = np.mean([n['view_mean'] for n in pn])
    ok('the scenic trails have more of the cascades and terraces in view than the plain least-cost walk', a_ > 1.15 * b_,
       'mean view %.3f against %.3f; cascades in sight %s%% of the way' % (a_, b_, '/'.join('%.0f' % L['sees_cascades_pct'] for L in legs)))
    ok('negative: the plain walk has not (the check catches it)', not (b_ > 1.15 * a_), '%.3f against %.3f' % (b_, a_))
    # 4. the water: the ground under every lake cell stands under its level, and the trail never wets its feet
    wet_ok = bool(np.all(D.H[D.wet] < D.L[D.wet] + 1e-3))
    ok('every lake cell\'s ground stands under its water', wet_ok)
    dry = True
    for p in paths:
        ii = np.clip(np.round((p[0][:, 0] - D.s0) / D.cell).astype(int), 0, D.H.shape[1] - 1)
        jj = np.clip(np.round((p[0][:, 1] - D.t0) / D.cell).astype(int), 0, D.H.shape[0] - 1)
        dry &= float(D.wet[jj, ii].mean()) < 0.01
    ok('the trails stay out of the lakes (99%)', dry)
    # 5. the lakes' shores are a lake's, not the model's 2 km pixels (the square lakes of the first shots)
    st = on_pixels(D, D.wet)
    Db = Drawn(k, 10.0)
    Db.X, Db.Z, Db.Hr = D.X, D.Z, D.Hr
    wb = D.Hr < Db._levels(boxes=True) - LAKE_MIN_DEPTH
    sb = on_pixels(D, wb)
    ok('the lakes\' shores are a lake\'s, not the model\'s 2 km pixels (shore within %g m real of a pixel\'s edge)' % PIXEL_TOL, st < PIXEL_SHARE,
       '%.1f%% of the shore' % (st * 100))
    ok('negative: the lakes as the index\'s boxes lie on the pixels\' edges (the check catches it)', sb >= PIXEL_SHARE, '%.1f%%' % (sb * 100))
    # 6. the terraces lie on the terraced slopes, off the water and the trail
    tw = terrace_weight(D, paths)
    gz, gx = np.gradient(D.H, D.cell)
    sl = np.hypot(gx, gz)
    on = tw > 0.5
    inr = lambda m: float(np.mean((sl[m] > TERR_SLOPE[0] * 0.6) & (sl[m] < TERR_SLOPE[1] * 1.25)))
    good = on.sum() > 2000 and not (on & D.wet).any() and inr(on) >= 0.985
    ok('the terraces lie on the terraced slopes, off the water and the trail\'s bench', good,
       '%d cells over 0.5, %.1f%% in the terraced range; drawn slope p10/p50/p90 %s' % (int(on.sum()), 100.0 * inr(on), '/'.join('%.2f' % x for x in np.percentile(sl[on], [10, 50, 90]))))
    raw = D.terraces()
    ok('negative: the mask unweighted by slope puts terraces off the terraced range (the check catches it)', inr(raw) < 0.985,
       '%.1f%% in range' % (100.0 * inr(raw)))
    # 7. every view sees its sight, looking out or down on it, not into a hillside
    views = viewpoints(D, paths, view, targets)
    vv = [sight(D, w['eye'], w['at']) for w in views if 'oblique' not in w['name']]
    ok('every trail view sees its target, pitched %g to %g degrees' % VIEW_PITCH, len(vv) >= 3 and all(c and VIEW_PITCH[0] <= p <= VIEW_PITCH[1] for c, p in vv),
       '%d views: %s' % (len(vv), ', '.join('%s %.0f deg' % ('clear' if c else 'BLOCKED', p) for c, p in vv)))
    old = []
    for P_, h_ in paths:
        ii = np.clip(np.round((P_[:, 0] - D.s0) / D.cell).astype(int), 0, D.H.shape[1] - 1)
        jj = np.clip(np.round((P_[:, 1] - D.t0) / D.cell).astype(int), 0, D.H.shape[0] - 1)
        for q in np.argsort(-view[jj, ii])[:40]:
            e = (float(P_[q][0]), float(P_[q][1]), float(h_[q]) + 1.7)
            near = min((t for t in targets if 150.0 < math.hypot(t[0] - e[0], t[1] - e[1]) < VIEW_R),
                       key=lambda t: math.hypot(t[0] - e[0], t[1] - e[1]), default=None)
            if near is not None:
                old.append(sight(D, e, (near[0], near[1], float(h_at(D, np.array([[near[0], near[1]]]))[0]) + 3.0)))
    bad = sum(1 for c, p in old if not (c and VIEW_PITCH[0] <= p <= VIEW_PITCH[1]))
    ok('negative: the first rule (the nearest target, from the 40 best-viewed points a leg) looks into the hill or loses its sight (the check catches it)',
       bad > 0, '%d of %d views fail' % (bad, len(old)))
    print('bake_corridor --check: %s' % ('all pass' if not fails[0] else '%d failed' % fails[0]))
    return not fails[0]


def main():
    if '--tune' in sys.argv:
        tune()
        return
    if '--check' in sys.argv:
        sys.exit(0 if check() else 1)
    ks = [float(a.split('=', 1)[1]) for a in sys.argv if a.startswith('--k=')]
    bake(ks[0] if ks else WM.K)


if __name__ == '__main__':
    main()
