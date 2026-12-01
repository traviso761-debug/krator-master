#!/usr/bin/env python3
"""The Oidong Valley's and the High Rift's land as one function of (x, z), for the Godot-native valley (godot/oidong.gd).

    python openworld/oidong-highrift/tools/valley_land.py --region                      # the water's work: godot/data/oidong-valley/region (4-8 minutes)
    python openworld/oidong-highrift/tools/valley_land.py --overview out.png            # the whole valley, hillshaded, 500 m
    python openworld/oidong-highrift/tools/valley_land.py --view out.png --from=x,z,heading[,eye]   # a quick perspective look
    python openworld/oidong-highrift/tools/valley_land.py --overview out.png --box=-200000,-60000,-120000,10000 --cell=80

The owner, 2026-12-01: "more like a combination of a high walled rift valley and a himalayan valley ... serene, safe, rugged
yet idyllic, walled off from the world by the tall mountains on each side, with a dramatic ledge/tabling where the Oidong
Cataract falls." The scale model's 2 km cells carry the valley's plan (its floor, its lakes, the walls' heights); under them
this module lays what a cell cannot hold, as plain functions of the region's frame (metres east and south of px 1306,1634:
openworld/oidong-highrift/data/region.json), so every station's bake (bake_valley.py) agrees where two overlap:

  1. THE MODEL: its heights, bicubic through the 2 km cells (Esper's `bicubic`), and THE FLOOR under every point: the bed of
     the valley's own waters (the Keb and Solt rivers, the Verdigris Beck, Brant-Fell Gill and the lakes on them) at the nearest
     point of that chain, smoothed over 8 km; the chain ends at THE LIP, where the river falls out of the valley (the
     Cataract). `a` is the height above that floor: 0 on the valley's bottom, 6-12 km on its rims.
  2. THE WALLS DRAWN IN (`walls`): the model's walls climb 2 km in their first 16 km, so from the floor they stood 5 degrees
     over the horizon. The same rise is spent early: a point at a fraction f of its rim's height (the most the model stands
     over the floor within 60 km) stands at 1 - (1 - f)^WALL_P of it. The floor and the rims keep the model's heights.
  3. THE FLOOR'S EDGES (`foothills`): from 0.3 of the way from the water to the wall's foot the ground rises as a piedmont
     (420-680 m at the foot) carrying foothills; only the river's plain is flat.
  4. THE RIFT'S STEPS (`steps`): the first 2.3 km of a wall redrawn as two fault scarps and their benches (a cliff to a talus
     ramp by a 9 km field; a bench falls a ninth of its step toward the valley, so its water finds its own way off it),
     their lines wandering.
  5. THE SCARP UNDER THE LIP (`scarp`): the model's 15 % ramp down to Xanadu's floor redrawn as three cliffs and their
     ledges, the first the Cataract's fall.
  6. THE WATER'S WORK (`erode`, `build_region`; 500 m cells over the whole valley, written once to
     godot/data/oidong-valley/region): implicit stream-power incision down to a graded profile, the slopes failing back to
     their rock's angle, the cut capped at 0.42 of the height over the floor (1,500 m at most; a gully a seventh of a trunk
     valley's), and what the water took put back on the ridges as its own 2.5 km mean, so the walls keep their heights at
     the model's scale: the valleys go down and the crests go up. Only the valley's own catchment is worked.
  7. THE HIGH RIFT (east of px 1286-1326) takes steps 1 and 6 alone: its grabens, its wedge, its coulee and the Singing
     Gjar's plateau are the model's design, and 2 to 4 would lift every one of them (`oidong_w`).
Stations add the river's channel, the becks, the lakes' shores, the terraced fields and the Cataract's table (bake_valley.py).
Read-only on the model; numpy, scipy and PIL.
"""
import json, math, os, sys
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, vnoise, smoothstep, grid)
from smodel import page as P  # noqa: E402

OX, OY = 1306.0, 1634.0           # the region's origin on the scale model (openworld/SITES.json, oidong-highrift)
M = 2000.0
SEED = 20261201
CHAIN = ('r107', 'r105', 'r_hr_verdigris', 'r_hr_jokulhlaup')   # the valley's own waters, mouth to head
BOX = (930, 1470, 1700, 1722)     # the model cells the floor field is made over (px x0, y0, x1, y1)
SS = 4                            # the floor's fields' samples a model cell
A0 = 120.0                        # the floor: under this height over the river the land is alluvium
STEP = 1150.0                     # the fault steps' spacing in height
LAPSE = 0.0065
WALL_P = float(os.environ.get('VALLEY_WALL_P', 2.0))   # the walls' profile: 1 the model's ramp, 2 half the rise in the first 29 %
REG = dict(px0=936, py0=1500, px1=1700, py1=1722, cell=float(os.environ.get('VALLEY_REG_CELL', 500.0)))
if os.environ.get('VALLEY_REG_BOX'):                               # a trial's box (px x0,y0,x1,y1), with VALLEY_REG_DIR
    REG.update(zip(('px0', 'py0', 'px1', 'py1'), (int(v) for v in os.environ['VALLEY_REG_BOX'].split(','))))     # the eroded land's grid: 500 m over the valley and its walls
REG_DIR = os.environ.get('VALLEY_REG_DIR') or os.path.join(ROOT, 'godot', 'data', 'oidong-valley', 'region')
# THE MODEL AS IT WAS BEFORE ITS OWN EDIT (tools/scale-model/edit_544_oidong_valley.py, 2026-12-01). This land is drawn
# from the scale model and departs from it; edit 44 then wrote the valley's lower walls back into the model. Read from
# the edited model, the walls would be drawn in twice. So the model's rasters over the valley's box as they stood before
# that edit are kept in BASE_FILE (--freeze-base writes it; the edit writes it before it saves), and Land reads them
# from there: the valley's land is the same before and after the model's edit, and on any later model.
BASE_FILE = os.path.join(ROOT, 'godot', 'data', 'oidong-valley', 'region', 'model_base.npz')
BASE_BOX = (924, 1462, 1712, 1723)        # px x0, y0, x1, y1 (the floor's box and the stations' rings, with a margin)
BASE_KEYS = ('h', 'wl', 'p', 'tm', 'tc', 'tw')


def freeze_base(D, path=None):
    """the model's rasters over BASE_BOX and the rivers that cross it, as the model D holds them, to BASE_FILE"""
    x0, y0, x1, y1 = BASE_BOX
    out = {'box': np.array(BASE_BOX), 'lohi': np.array([D['lo'], D['hi']], float)}
    for k in BASE_KEYS:
        out[k] = np.ascontiguousarray(P.raster(D, k, 'RGB' if k in ('h', 'wl') else 'L')[y0:y1, x0:x1])
    rv = [r for r in D['rivers'] if any(x0 <= q[0] < x1 and y0 <= q[1] < y1 for q in (r.get('px') or []))]
    out['rivers'] = np.frombuffer(json.dumps(rv, ensure_ascii=False, sort_keys=True).encode('utf-8'), np.uint8)
    path = path or BASE_FILE
    os.makedirs(os.path.dirname(path), exist_ok=True)
    np.savez_compressed(path, **out)
    return path


ERODE = dict(steps=int(os.environ.get('VALLEY_STEPS', 30)), kdt=0.25, m=0.5, ks=260.0, theta=0.45, a_c=1.5e6)


def vn(X, Z, scale, k):
    return EB.vnoise(X / scale, Z / scale, SEED + k)


def rot(X, Z, deg):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return X * c - Z * s, X * s + Z * c


def ridged(X, Z, scales, k0, sharp=2.0):
    """ridged value noise, each octave weighted by the one above it (crests carry the finer crests); about 0..1"""
    out = np.zeros(np.shape(X))
    w = np.ones(np.shape(X))
    amp, tot = 1.0, 0.0
    for q, sc in enumerate(scales):
        Xr, Zr = rot(X, Z, 17.0 + 37.0 * q)
        r = (1.0 - np.abs(2.0 * EB.vnoise(Xr / sc, Zr / sc, SEED + k0 + q) - 1.0)) ** sharp
        out += amp * r * w
        tot += amp
        w = np.clip(r * 1.6, 0.0, 1.0)
        amp *= 0.52
    return out / tot


def hu(i, j, k):
    """a cell's k-th unit value: an integer hash of (i, j, seed, k), the same on every machine"""
    v = (np.asarray(i, np.int64) * 374761393 + np.asarray(j, np.int64) * 668265263 + (SEED + 7919 * k) * 2147483647) & 0xFFFFFFFF
    v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((v ^ (v >> 16)) & 0xFFFFFF) / float(0xFFFFFF)


# ------------------------------------------------------------------------------------------------------------ the water's work
NB = ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1))


def fill(Z, fixed, eps=0.02):
    """priority flood (Barnes): the surface with every pit raised to its spill, rising `eps` a cell across the fill, so every
    free cell has a lower neighbour and the water runs to a fixed cell (the valley's floor, a lake) or off the grid"""
    import heapq
    h0, w0 = Z.shape
    Zp = np.pad(Z, 1, mode='edge')
    done = np.pad(fixed, 1, constant_values=True)
    done[1, :] = done[-2, :] = True
    done[:, 1] = done[:, -2] = True
    from array import array
    h, w = Zp.shape
    zl = array('d', Zp.tobytes())                # typed arrays, not lists: 2.7 M cells in 24 MB
    del Zp
    # the open set: the fixed cells that touch a free one (the pad ring touches none)
    edge = done & ndimage.binary_dilation(~done, structure=np.ones((3, 3), bool))
    dl = bytearray(done.tobytes())
    pq = [(zl[i], i) for i in np.flatnonzero(edge.ravel()).tolist()]
    del edge, done
    heapq.heapify(pq)
    offs = (-w - 1, -w, -w + 1, -1, 1, w - 1, w, w + 1)
    push, pop = heapq.heappush, heapq.heappop
    while pq:
        z, i = pop(pq)
        for o in offs:
            j = i + o
            if not dl[j]:
                dl[j] = 1
                v = zl[j]
                if v <= z:
                    v = z + eps
                    zl[j] = v
                push(pq, (v, j))
    return np.frombuffer(zl, dtype=np.float64).reshape(h, w)[1:-1, 1:-1].copy()


def receivers(Z, fixed, cell, salt=None):
    """D8: each cell's steepest lower neighbour (itself where it has none, or is fixed), and the distance to it. With `salt` the
    choice among the lower neighbours is jittered (each slope weighed 0.7-1.3 by a hash of the cell, the direction and the
    salt), so the water does not keep to the grid's eight bearings"""
    h, w = Z.shape
    Pz = np.pad(Z, 1, constant_values=np.inf)
    best = np.zeros(Z.shape)
    idx = np.arange(h * w).reshape(h, w)
    rcv = idx.copy()
    dist = np.full(Z.shape, cell)
    jj, ii = np.divmod(idx, w)
    for q, (dj, di) in enumerate(NB):
        d = math.hypot(dj, di) * cell
        sl = (Z - Pz[1 + dj:1 + dj + h, 1 + di:1 + di + w]) / d
        if salt is not None:
            sl = np.where(sl > 0.0, sl * (0.7 + 0.6 * hu(ii * 8 + q, jj, 900 + salt)), sl)
        m = sl > best
        best[m] = sl[m]
        rcv[m] = idx[m] + dj * w + di
        dist[m] = d
    rcv[fixed] = idx[fixed]
    return rcv.ravel(), dist.ravel()


def levels(rcv):
    """each cell's hops to its outlet (pointer doubling), the cells ordered by them, and where each level starts"""
    n = rcv.size
    d = (rcv != np.arange(n)).astype(np.int64)
    r = rcv.copy()
    while True:
        d2 = d + d[r]
        r2 = r[r]
        if np.array_equal(r2, r):
            break
        d, r = d2, r2
    order = np.argsort(d, kind='stable')
    starts = np.concatenate([[0], np.cumsum(np.bincount(d))])
    return d, order, starts, r


def drained(rcv, order, starts, cell):
    """the area each cell drains (m2), summed down the levels from the heads"""
    A = np.full(rcv.size, cell * cell)
    for L in range(len(starts) - 2, 0, -1):
        i = order[starts[L]:starts[L + 1]]
        np.add.at(A, rcv[i], A[i])
    return A


def erode(Z, cell, fixed, K, Sc, steps, kdt, m=0.5, ks=260.0, theta=0.45, a_c=1.5e6, log=None, filled=False, depth=None):
    """THE WATER'S WORK: `steps` implicit steps of stream-power incision (Braun and Willett: a cell is lowered toward its
    receiver by F = kdt K (A - a_c)^m / L, receivers before donors, so no step overshoots), down to and no further than THE
    GRADED PROFILE: a channel keeps the slope its water needs, ks A^-theta (a Himalayan steepness: 7 % under 100 km2, 30 % at
    its head; K scales it the other way, so hard rock stands steeper: a fall), so the valleys climb back into the range and the
    range keeps its height. Each step ends with the slopes failing back to their rock's angle (a cell stands no more than Sc x
    the distance over its lowest neighbour: two passes). Nothing is ever raised: the first land is the cap. `fixed` cells never
    move: they are the base level. K and Sc are fields (the rock's weakness, and how steep it stands). `depth` (a function of
    the area drained, returning metres a cell) is the most the water may cut under the first land: a trunk valley its full
    measure, a gully half of it."""
    fixed = fixed.copy()
    fixed[0, :] = fixed[-1, :] = True
    fixed[:, 0] = fixed[:, -1] = True
    if not filled:
        Z = fill(Z, fixed)
    Kf, Scf = K.ravel(), (Sc.ravel() if isinstance(Sc, np.ndarray) else np.full(Z.size, float(Sc)))
    Z0f = Z.ravel().copy()
    for s in range(steps):
        rcv, dist = receivers(Z, fixed, cell, salt=7)
        d, order, starts, root = levels(rcv)
        A = drained(rcv, order, starts, cell)
        F = kdt * Kf * np.maximum(A - a_c, 0.0) ** m / dist
        seq = np.minimum(ks * A ** -theta / np.maximum(Kf, 0.05) ** 0.5, 0.9 * Scf) * dist
        z = Z.ravel().copy()
        lim = (Z0f - depth(A)) if depth is not None else np.full(z.size, -np.inf)
        for L in range(1, len(starts) - 1):
            i = order[starts[L]:starts[L + 1]]
            zr = z[rcv[i]]
            z[i] = np.minimum(z[i], np.maximum(np.maximum((z[i] + F[i] * zr) / (1.0 + F[i]), zr + seq[i]), lim[i]))
        Z = z.reshape(Z.shape)
        for _ in range(2):
            Pz = np.pad(Z, 1, mode='edge')
            cap = np.full(Z.shape, np.inf)
            for dj, di in NB:
                cap = np.minimum(cap, Pz[1 + dj:1 + dj + Z.shape[0], 1 + di:1 + di + Z.shape[1]] + Sc * (math.hypot(dj, di) * cell))
            Z = np.where(fixed, Z, np.minimum(Z, cap))
        if log:
            log('  step %d: %d levels, the longest water %.0f km2' % (s + 1, len(starts) - 1, A.max() / 1e6))
    rcv, dist = receivers(Z, fixed, cell)
    d, order, starts, root = levels(rcv)
    return Z, drained(rcv, order, starts, cell)


def lattice_warp(X, Z):
    """how far the erosion lattice's node at (X, Z) stands off its square place (metres east, south): two smooth fields"""
    return (5000.0 * (vn(X, Z, 26000.0, 131) - 0.5) + 1000.0 * (vn(X, Z, 7000.0, 132) - 0.5),
            5000.0 * (vn(X, Z, 26000.0, 133) - 0.5) + 1000.0 * (vn(X, Z, 7000.0, 134) - 0.5))


class Land:
    def __init__(self):
        D = P.load()
        self.D = D
        self.E, self.W = P.heights(D)
        self.whas, self.wlev = P.water_levels(D)
        self.RAIN = P.raster(D, 'p', 'L').astype(float) / 255.0 * 4000.0
        self.TM = P.raster(D, 'tm', 'L').astype(float) - 90.0
        self.TC = P.raster(D, 'tc', 'L').astype(float) - 90.0
        self.TW = P.raster(D, 'tw', 'L').astype(float) - 90.0
        self.rivers = {r['id']: r for r in D['rivers']}
        self.frozen = os.path.exists(BASE_FILE) and not os.environ.get('VALLEY_LIVE_MODEL')
        if self.frozen:
            B = np.load(BASE_FILE)
            bx0, by0, bx1, by1 = (int(v) for v in B['box'])
            sl = np.s_[by0:by1, bx0:bx1]
            dec = lambda a: float(B['lohi'][0]) + ((a[..., 0].astype(np.int64) << 8) | a[..., 1]) / 65535 * float(B['lohi'][1] - B['lohi'][0])
            self.E[sl], self.W[sl] = dec(B['h']), B['h'][..., 2] > 127
            self.whas[sl] = B['wl'][..., 2] > 127
            self.wlev[sl] = np.where(B['wl'][..., 2] > 127, dec(B['wl']), np.nan)
            self.RAIN[sl] = B['p'].astype(float) / 255.0 * 4000.0
            self.TM[sl], self.TC[sl], self.TW[sl] = (B[k].astype(float) - 90.0 for k in ('tm', 'tc', 'tw'))
            for r in json.loads(B['rivers'].tobytes().decode('utf-8')):
                self.rivers[r['id']] = r
        # THE FLOOR'S FIELDS are made at SS samples a model cell (500 m), from smoothed masks: made on the 2 km cells
        # themselves, the foothills' band and the fault steps followed the cells' edges in stair-steps
        x0, y0, x1, y1 = BOX
        h, w = (y1 - y0) * SS, (x1 - x0) * SS
        seed = np.zeros((h, w), bool)
        bed = np.zeros((h, w))
        for rid in CHAIN:
            R = self.rivers[rid]
            px, bm = R['px'], R.get('bed_m') or []
            # THE LIP: the valley's floor ends where its river falls out of it (a drop of over 400 m between two of the model's
            # points: the Cataract); the reach below is the lower country's, not the valley's floor
            for k in range(len(bm) - 1):
                if abs(bm[k + 1] - bm[k]) > 400.0:
                    up = bm[0] > bm[-1]
                    self.lip = dict(px=px[k] if up else px[k + 1], bed=bm[k] if up else bm[k + 1], river=rid)
                    px, bm = (px[:k + 1], bm[:k + 1]) if up else (px[k + 1:], bm[k + 1:])
                    break
            sm = EB.catmull([tuple(q) for q in px], 6) if len(px) > 2 else np.array(px, float)
            ks = np.linspace(0.0, len(px) - 1.0, len(sm))
            hb_ = np.interp(ks, np.arange(len(px)), [bm[k] if k < len(bm) else self.E[int(px[k][1]), int(px[k][0])] for k in range(len(px))])
            for k in range(len(sm) - 1):
                (ax, ay), (bx, by) = sm[k], sm[k + 1]
                n = int(max(abs(bx - ax), abs(by - ay)) * SS * 2) + 1
                for t in np.linspace(0, 1, n + 1):
                    i, j = int(round((ax + (bx - ax) * t - x0) * SS)), int(round((ay + (by - ay) * t - y0) * SS))
                    if 0 <= i < w and 0 <= j < h:
                        seed[j, i] = True
                        bed[j, i] = hb_[k] + (hb_[k + 1] - hb_[k]) * t
        # the lakes on the chain: every model lake within two cells of it, at its level; its outline smoothed off the cells
        lk = self.whas[y0:y1, x0:x1]
        lab, nl = ndimage.label(lk)
        near = ndimage.binary_dilation(ndimage.zoom(seed.astype(np.uint8), 1.0 / SS, order=0) > 0, iterations=3)
        for q in range(1, nl + 1):
            m = lab == q
            if (m & near[:m.shape[0], :m.shape[1]]).any():
                mh = ndimage.gaussian_filter(ndimage.zoom(m.astype(float), SS, order=1), 1.5) > 0.5
                seed |= mh
                bed[mh] = float(np.nanmedian(self.wlev[y0:y1, x0:x1][m]))
        self.seed = seed
        if hasattr(self, 'lip'):
            lpx, lpy = int(self.lip['px'][0]), int(self.lip['px'][1])
            self.low_floor = float(np.percentile(self.E[lpy - 20:lpy + 20, lpx - 30:lpx - 6], 5))
        else:
            self.low_floor = -1e9
            self.lip = dict(px=self.rivers[CHAIN[0]]['px'][-1], bed=0.0, river=None)
        ed, (ij, ii) = ndimage.distance_transform_edt(~seed, return_indices=True)
        self.FZ = ndimage.gaussian_filter(bed[ij, ii], sigma=4.0 * SS, mode='nearest')
        self.DIST = ndimage.gaussian_filter(ed * (M / SS), sigma=2.0, mode='nearest')
        self._reg = None
        # THE RIM over every point: the most the model stands over the floor within 60 km, smoothed over 16 km (the walls' own
        # height on that side of the valley), for the walls' profile; and THE WALL'S FOOT: how far into the floor a point lies
        Eh = ndimage.zoom(self.E[y0:y1, x0:x1].astype(float), SS, order=3)
        Am = np.maximum(Eh - self.FZ, 0.0)
        r = 30 * SS
        yy, xx = np.ogrid[-r:r + 1:SS, -r:r + 1:SS]
        coarse = ndimage.maximum_filter(Am[::SS, ::SS], footprint=(xx * xx + yy * yy) <= r * r)
        self.RIM = ndimage.gaussian_filter(ndimage.zoom(coarse, SS, order=1), sigma=8.0 * SS, mode='nearest')[:h, :w]
        self.DW = ndimage.gaussian_filter(ndimage.distance_transform_edt(ndimage.gaussian_filter(Am, 2.0) < A0) * (M / SS), sigma=3.0, mode='nearest')

    # ------------------------------------------------------------------------------------------------- the model's fields
    def _box(self, A, X, Z):
        x0, y0 = BOX[0], BOX[1]
        return ndimage.map_coordinates(A, [(OY + Z / M - y0) * SS, (OX + X / M - x0) * SS], order=1, mode='nearest')

    def model(self, A, X, Z):
        return ndimage.map_coordinates(A, [OY + Z / M, OX + X / M], order=1, mode='nearest')

    def base(self, X, Z):
        return EB.bicubic(self.E, OX + X / M, np.minimum(OY + Z / M, self.E.shape[0] - 3.0))

    def floor(self, X, Z):
        return self._box(self.FZ, X, Z)

    def dist(self, X, Z):
        return self._box(self.DIST, X, Z)

    def oidong_w(self, X, Z):
        """1 in the Oidong Valley, 0 in the High Rift (eased over px 1286-1326, where the two polygons meet). The High Rift is
        the model's own design under its cells (its grabens, the Dorsal Wedge, the coulee, the Singing Gjar's plateau a few
        hundred metres over its becks): the walls' profile, the foothills and the fault steps are the Oidong's, and would
        lift every one of those; the High Rift takes the water's work alone."""
        return 1.0 - EB.smoothstep((1286.0 - OX) * M, (1326.0 - OX) * M, X)

    def walls(self, a, X, Z):
        """THE WALLS DRAWN IN (the owner, 2026-12-01: "a high walled rift valley ... walled off from the world by the tall
        mountains on each side"). The model's walls climb slowly: 2 km up in the first 16 km, their rims 40-70 km back, so
        from the floor they stood 5 degrees over the horizon. Here the same rise is spent early: a point at a fraction f of its
        rim's height stands at 1 - (1 - f)^WALL_P of it. The floor and the rims keep the model's heights; between them the
        land is higher than the model's by up to a quarter of the rim's height. A DESIGN CHANGE past the model's cells
        (openworld/oidong-highrift/KNOWN_ISSUES.md: the scale model wants the matching edit)."""
        R = np.maximum(self._box(self.RIM, X, Z), 1.0)
        f = np.clip(a / R, 0.0, 1.0)
        return np.where(a < R, R * (1.0 - (1.0 - f) ** (1.0 + (WALL_P - 1.0) * self.oidong_w(X, Z))), a)

    def scarp(self, b, X, Z):
        """THE SCARP UNDER THE LIP (the owner, 2026-12-01: "a dramatic ledge/tabling where the Oidong Cataract falls"). The
        model lets the valley's mouth down to Xanadu's floor on a plain ramp, 3,000 m in 20 km. Here the depth under the lip
        (`b`) is redrawn as the rift's own steps: a cliff in the first tenth of each (the first one the Cataract's fall, about
        1,150 m), then a ledge, three times down to the floor; the cliffs' lines wander on two fields (4 km, 900 m)."""
        lam = 1150.0 * (0.92 + 0.16 * vn(X, Z, 26000.0, 111))
        bw = b + 260.0 * (vn(X, Z, 4000.0, 112) - 0.5) + 70.0 * (vn(X, Z, 900.0, 113) - 0.5)
        u = np.maximum(bw, 0.0) / lam
        k = np.floor(u)
        f = u - k
        st = lam * (k + 0.94 * EB.smoothstep(0.0, 1.0, np.clip(f / 0.10, 0.0, 1.0)) ** 0.8 + 0.06 * f)
        return np.where(u < 3.0, st, lam * u)

    def foothills(self, a, X, Z):
        """THE FLOOR'S EDGES (the owner, 2026-12-01: "roughen/raise the terrain a bit around the edge of the valley so it's
        not all flat"). The model's floor is flat from wall to wall, 30-50 km. Here only the river's plain is: from 0.3 of the
        way from the water to the wall's foot the ground rises as a piedmont (fans and old benches: 420-680 m at the foot,
        wandering over 12 km) carrying foothills (ridged, 5 km down to 900 m, to 0.6 of the rise), and the walls stand on it
        (the lift fading to nothing at the rim). Returns the lift, 0 on the plain and the lakes."""
        d = self.dist(X, Z)
        dw = self._box(self.DW, X, Z)
        t = d / (d + dw + 1.0)
        R = np.maximum(self._box(self.RIM, X, Z), 1.0)
        pm = EB.smoothstep(0.30, 1.0, t) ** 1.3 * (420.0 + 260.0 * vn(X, Z, 12000.0, 81)) * (1.0 - np.clip(a / R, 0.0, 1.0))
        wx = X + 900.0 * (vn(X, Z, 4000.0, 82) - 0.5)
        wz = Z + 900.0 * (vn(X, Z, 4000.0, 83) - 0.5)
        hills = ridged(wx, wz, (5000.0, 2200.0, 900.0), 84)
        return pm * (1.0 + 0.6 * (hills - 0.35) * (1.0 - EB.smoothstep(A0, 1500.0, a))) * self.oidong_w(X, Z)

    # ------------------------------------------------------------------------------------------------------ the shaping
    def steps(self, a, X, Z):
        """THE RIFT'S STEPS: `a` (the height over the floor) redrawn as two fault scarps and their benches. A scarp takes
        the first 0.12-0.40 of its step (a cliff to a talus ramp, by a 9 km field); the bench behind it falls a ninth of the step toward
        the wall by 7 % of the step (a fault block's own tilt: its hollows hold the tarns)"""
        lam = STEP * (0.80 + 0.55 * vn(X, Z, 30000.0, 11))
        k_in = EB.smoothstep(A0, 700.0, a)
        aw = a + k_in * (300.0 * (vn(X, Z, 6000.0, 12) - 0.5) + 130.0 * (vn(X, Z, 1500.0, 13) - 0.5)) + 30.0 * k_in * (vn(X, Z, 350.0, 14) - 0.5)
        u = np.maximum(aw - A0, 0.0) / lam
        k = np.floor(u)
        f = u - k
        c = 0.12 + 0.28 * vn(X, Z, 9000.0, 16) ** 1.5
        # a dead-flat bench sends its water down the lattice's rows (straight trenches with square ends): it falls 0.11 of the step
        st = A0 + lam * (k + 0.89 * EB.smoothstep(0.0, 1.0, np.clip(f / c, 0.0, 1.0)) ** 0.85 + 0.11 * f)
        st = np.where(u < 2.0, st, A0 + lam * u)               # two steps; above them the mountain's own slope
        wt = EB.smoothstep(A0 - 40.0, A0 + 60.0, aw) * (1.0 - EB.smoothstep(2500.0, 3500.0, a))
        wt = wt * self.oidong_w(X, Z)
        hard = wt * (u < 2.0) * (f < c * 1.15)
        return a + (st - a) * wt, hard

    def small(self, a, X, Z):
        """the ground's small relief: hummocks and rubble, quiet on the floor"""
        k = 0.30 + 0.70 * EB.smoothstep(A0, A0 + 400.0, a)
        X1, Z1 = rot(X, Z, 37.0)
        X2, Z2 = rot(X, Z, 71.0)
        return (10.0 * (vn(X, Z, 2600.0, 41) - 0.5) + k * (22.0 * (vn(X1, Z1, 600.0, 42) - 0.5) + 5.0 * (vn(X2, Z2, 240.0, 43) - 0.5)
                                                           + 1.2 * (vn(X1, Z1, 50.0, 44) - 0.5)))

    # ---------------------------------------------------------------------------------------------- the eroded region
    def reg_grid(self):
        nx = int(round((REG['px1'] - REG['px0']) * M / REG['cell'])) + 1
        ny = int(round((REG['py1'] - REG['py0']) * M / REG['cell'])) + 1
        xs = (REG['px0'] - OX) * M + np.arange(nx) * REG['cell']
        zs = (REG['py0'] - OY) * M + np.arange(ny) * REG['cell']
        return nx, ny, xs, zs

    def first(self, X, Z):
        """the land before the water's work: the model, the rift's steps (their benches not yet tilted back: a tarn is a
        station's), broad crests on the high country (22 km down to 5 km, to 2,600 m: each peak its own, and the water gathers between them), and 20 m of grain
        to start the water. Returns (height, the height over the floor on the model, the scarps' share)"""
        B = self.base(X, Z)
        F = self.floor(X, Z)
        a = B - F
        a2, hard = self.steps(self.walls(np.maximum(a, 0.0), X, Z), X, Z)
        a2 = a2 + self.foothills(np.maximum(a, 0.0), X, Z)
        wx = X + 2600.0 * (vn(X, Z, 14000.0, 61) - 0.5)
        wz = Z + 2600.0 * (vn(X, Z, 14000.0, 62) - 0.5)
        crest = ridged(wx, wz, (22000.0, 11000.0, 5000.0), 63)
        a2 = a2 + np.minimum(2600.0, 0.36 * np.maximum(a2 - 1200.0, 0.0)) * (crest - 0.30)
        # the ground's own roughness, smooth at the lattice's scale (a hash a cell is pits a cell wide, and the fill's flats)
        grain = (36.0 * (vn(X, Z, 1700.0, 64) - 0.5) + 14.0 * (vn(X, Z, 700.0, 65) - 0.5)) * EB.smoothstep(20.0, 200.0, a2)
        # the lower country: the model's own, but for the scarp under the valley's lip (within 46 km west of it)
        lx, lz = (self.lip['px'][0] - OX) * M, (self.lip['px'][1] - OY) * M
        near_lip = (X < lx + 3000.0) & (X > lx - 46000.0) & (np.abs(Z - lz) < 70000.0) & (a <= -A0)
        edge = EB.smoothstep(70000.0, 50000.0, np.abs(Z - lz)) * EB.smoothstep(lx - 46000.0, lx - 36000.0, X)
        low = np.where(near_lip, F - (-a) * (1.0 - edge) - self.scarp(-a, X, Z) * edge, B)
        low = np.where(near_lip, np.maximum(low, np.minimum(B, self.low_floor + 60.0)), low)   # never under the lower country's floor
        # the valley's own ground is everything within A0 under the floor's field too (the model's floor dips a few metres
        # under the smoothed beds in places: left to the lower country's branch, those dips were trenches in the piedmont)
        return np.where(a > -A0, F + np.minimum(a, 0.0) + np.maximum(a2, 0.0) + grain, low), a, hard

    def build_region(self, log=print):
        """THE WATER'S WORK on the whole valley (500 m cells): the floor (within A0 of the river's height), the model's lakes
        and all the lower country (Xanadu's floor past the lip) are the base level and never move; only the ground that drains
        to the valley is worked. The scarps' rock is hard (0.4 of the wear, and it stands at 62 degrees where the rest fails
        back to 40; the high rock to 48), so a beck crosses a scarp as a fall and hangs above it."""
        nx, ny, xs, zs = self.reg_grid()
        Xl, Zl = np.meshgrid(xs, zs)
        # THE LATTICE IS WARPED: the water runs to one of eight neighbours, and on a square lattice its long reaches come
        # out dead straight and its turns at right angles. So the lattice's nodes stand off their square places (lattice_warp:
        # up to 2.5 km over 26 km and 500 m over 7 km), the water works between the nodes as if they were square, and the
        # result is read back onto the square grid: a straight run of cells is a curve on the ground.
        wx, wz = lattice_warp(Xl, Zl)
        X, Z = Xl + wx, Zl + wz
        Z0 = np.empty(X.shape)
        A_ = np.empty(X.shape)
        Hd = np.empty(X.shape)
        for j0 in range(0, ny, 128):
            Z0[j0:j0 + 128], A_[j0:j0 + 128], Hd[j0:j0 + 128] = self.first(X[j0:j0 + 128], Z[j0:j0 + 128])
        water = self.model(self.whas.astype(float), X, Z) > 0.5
        A2 = Z0 - self.floor(X, Z)                       # the first land's own height over the floor
        fixed = ((A_ < A0) & (A2 < 30.0)) | water | (A_ < -A0)
        # the rock: the scarps hard, and the country's own grain (0.55-1.6 over 7 km and 2.5 km: a massif stands, a weak belt opens)
        K = np.where(Hd > 0.5, 0.4, 1.0) * (0.55 + 1.05 * (0.6 * vn(X, Z, 7000.0, 71) + 0.4 * vn(X, Z, 2500.0, 72)))
        Sc = np.where(Hd > 0.5, 1.9, np.where(A_ > 4000.0, 1.1, 0.85))
        # only the valley's own catchment: route the first land once, and wear nothing whose water ends elsewhere
        fx = fixed.copy()
        fx[0, :] = fx[-1, :] = True
        fx[:, 0] = fx[:, -1] = True
        Zf = fill(Z0, fx)
        rcv, _ = receivers(Zf, fx, REG['cell'])
        _, _, _, root = levels(rcv)
        vf = ((np.abs(A_) < A0) & (A2 < 30.0) & (self.dist(X, Z) < 60000.0)).ravel()
        mine = vf[root].reshape(X.shape)
        K = K * mine
        log('the region: %d x %d cells; %.0f %% fixed, %.0f %% the valley\'s own catchment' % (nx, ny, fixed.mean() * 100, mine.mean() * 100))
        # the model's rasters are not needed while the water works: 170 MB back
        keep = (self.E, self.RAIN, self.TM, self.TC, self.TW)
        del rcv, root, vf, Hd
        # THE CUT'S MEASURE: the water may cut 0.42 of the height over the floor under the first land, 1,500 m at most: a trunk
        # valley (300 km2 and over) all of that, a gully of 3 km2 a seventh. The valley's walls stay the model's walls, engraved.
        Dm = np.minimum(1500.0, 0.42 * np.maximum(A2, 0.0)).ravel()
        depth = lambda A: Dm * (0.15 + 0.85 * EB.smoothstep(6.5, 8.5, np.log10(np.maximum(A, 1.0))))
        Ze, Ar = erode(Zf, REG['cell'], fixed, K, Sc, ERODE['steps'], ERODE['kdt'], ERODE['m'], ERODE['ks'], ERODE['theta'], ERODE['a_c'], log=log, filled=True, depth=depth)
        Ze = np.where(mine | fixed, Ze, Z0)
        # HELD TO THE MODEL: what the water took is put back on the ridges, as its own mean over 2.5 km (a normalised blur over
        # the worked ground only, eased in over the first 400 m above the floor), so at the model's scale the walls keep the
        # model's heights: the valleys go down and the crests go up
        took = np.where(mine & ~fixed, Z0 - Ze, 0.0)
        wgt = (mine & ~fixed).astype(float)
        sg = 2500.0 / REG['cell']
        back = ndimage.gaussian_filter(took, sg, mode='nearest') / np.maximum(ndimage.gaussian_filter(wgt, sg, mode='nearest'), 0.25)
        Ze = Ze + back * wgt * EB.smoothstep(30.0, 300.0, A2)
        # back onto the square grid: the lattice place (u, v) of each square point, by u = x - warp(u) (six rounds: the warp's
        # slope is under 0.6), then the worked land bicubic there
        U, V = Xl.copy(), Zl.copy()
        for _ in range(6):
            wu, wv = lattice_warp(U, V)
            U, V = Xl - wu, Zl - wv
        fu = np.clip((U - xs[0]) / REG['cell'], 1.0, nx - 3.001)
        fv = np.clip((V - zs[0]) / REG['cell'], 1.0, ny - 3.001)
        out = np.empty(Ze.shape)
        ar = np.empty(Ze.shape)
        Arr = Ar.reshape(X.shape)
        for j0 in range(0, ny, 128):
            out[j0:j0 + 128] = EB.bicubic(Ze, fu[j0:j0 + 128], fv[j0:j0 + 128])
            ar[j0:j0 + 128] = ndimage.map_coordinates(Arr, [fv[j0:j0 + 128], fu[j0:j0 + 128]], order=0, mode='nearest')
        return out.astype(np.float32), ar.astype(np.float32), Z0

    def region(self):
        if self._reg is None:
            nx, ny, xs, zs = self.reg_grid()
            f = os.path.join(REG_DIR, 'height.f32')
            if not os.path.exists(f):
                raise SystemExit('no region land: run valley_land.py --region first')
            self._reg = np.fromfile(f, '<f4').reshape(ny, nx).astype(float)
        return self._reg

    def eroded(self, X, Z):
        """the region's land, bicubic through its 500 m cells"""
        R = self.region()
        fx = np.clip((X - (REG['px0'] - OX) * M) / REG['cell'], 1.0, R.shape[1] - 3.001)
        fz = np.clip((Z - (REG['py0'] - OY) * M) / REG['cell'], 1.0, R.shape[0] - 3.001)
        return EB.bicubic(R, fx, fz)

    def raw(self, X, Z):
        """the land, before a station's own work (channels, shores, fields, the Cataract's table)"""
        X = np.asarray(X, float)
        Z = np.asarray(Z, float)
        out = np.empty(X.shape)
        Xf, Zf, Of = X.reshape(-1), Z.reshape(-1), out.reshape(-1)
        for s in range(0, Xf.size, 400000):
            x, z = Xf[s:s + 400000], Zf[s:s + 400000]
            a = self.base(x, z) - self.floor(x, z)
            Of[s:s + 400000] = self.eroded(x, z) + self.small(np.maximum(a, 0.0), x, z)
        return out

    def above(self, X, Z):
        """the height over the valley's floor on the model (the belts' and the shaping's measure)"""
        return self.base(X, Z) - self.floor(X, Z)


def hillshade(H, cell, az=315.0, alt=38.0, zf=1.0):
    gy, gx = np.gradient(H * zf, cell)
    slope = np.pi / 2 - np.arctan(np.hypot(gx, gy))
    aspect = np.arctan2(-gx, gy)
    a, b = math.radians(360.0 - az + 90.0), math.radians(alt)
    return np.clip(np.sin(b) * np.sin(slope) + np.cos(b) * np.cos(slope) * np.cos(a - aspect), 0, 1)


def overview(L, path, box=None, cell=500.0, rel=None):
    """a hillshaded, height-tinted plan of the land (or of `rel`: another height function) over `box` (region metres)"""
    from PIL import Image
    if box is None:
        box = ((940 - OX) * M, (1520 - OY) * M, (1680 - OX) * M, (1721 - OY) * M)
    xs = np.arange(box[0], box[2], cell)
    zs = np.arange(box[1], box[3], cell)
    X, Z = np.meshgrid(xs, zs)
    H = (rel or L.raw)(X, Z)
    F = L.floor(X, Z)
    a = H - F
    sh = hillshade(H, cell)
    stops = [(-600, (70, 90, 60)), (0, (96, 140, 78)), (150, (126, 160, 86)), (1200, (88, 120, 70)), (2400, (150, 140, 110)),
             (3600, (176, 170, 160)), (4600, (236, 238, 244)), (30000, (255, 255, 255))]
    rgb = np.zeros(H.shape + (3,))
    for (a0, c0), (a1, c1) in zip(stops, stops[1:]):
        m = (a >= a0) & (a <= a1)
        f = ((a - a0) / (a1 - a0))[m]
        for q in range(3):
            rgb[..., q][m] = c0[q] + (c1[q] - c0[q]) * f
    rgb[a < stops[0][0]] = stops[0][1]
    rgb *= (0.35 + 0.85 * sh)[..., None]
    wl = L.model(np.where(L.whas, L.wlev, -1e9), X, Z)
    rgb[H < wl - 1.0] = (60, 112, 190)
    Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).save(path)
    return H


def view(L, path, x, z, heading, eye=30.0, fov=70.0, size=(1280, 640), reach=140000.0):
    """a quick perspective look from (x, z), `eye` metres over the ground, toward `heading` (degrees, 0 north, 90 east):
    a column renderer over the land sampled along each column's ray (steps growing with the distance), for judging shapes
    before a bake. The colours are the overview's belts, lit from the north-west, hazed with the distance."""
    from PIL import Image
    W, Hh = size
    ang = math.radians(heading) + np.radians(np.linspace(-fov / 2, fov / 2, W))
    dx, dz = np.sin(ang), -np.cos(ang)
    y0 = float(L.raw(np.array([x]), np.array([z]))[0]) + eye
    focal = (W / 2) / math.tan(math.radians(fov / 2))
    img = np.zeros((Hh, W, 3))
    sky = np.linspace(0, 1, Hh)[:, None]
    img[:] = (np.array([120, 160, 215]) * (1 - sky) + np.array([205, 220, 235]) * sky)[:, None, :]
    top = np.full(W, Hh, int)
    d = 40.0
    cols = np.arange(W)
    sun = np.array([-0.55, 0.62, -0.56])
    while d < reach:
        step = max(12.0, d * 0.012)
        X, Z = x + dx * d, z + dz * d
        e = max(6.0, step * 0.5)
        H = L.raw(np.stack([X, X + e, X]), np.stack([Z, Z, Z + e]))
        n = np.stack([-(H[1] - H[0]) / e, np.ones(W), -(H[2] - H[0]) / e])
        n /= np.linalg.norm(n, axis=0)
        lit = np.clip((n * sun[:, None]).sum(axis=0), 0.0, 1.0)
        a = H[0] - L.floor(X, Z)
        slope = 1.0 - n[1]
        c = np.where((H[0] > 4500.0 + 300.0 * (slope - 0.2))[:, None] & (slope < 0.5)[:, None], [238, 240, 246],
                     np.where((slope > 0.22)[:, None], [118, 108, 98],
                              np.where((H[0] > 3900.0)[:, None], [150, 150, 120], np.where((a > 500.0)[:, None], [60, 92, 52], [104, 150, 76]))))
        c = c * (0.30 + 0.85 * lit)[:, None]
        haze = 1.0 - math.exp(-d / 60000.0)
        c = c * (1 - haze) + np.array([190, 205, 225]) * haze
        sy = (Hh * 0.52 - (H[0] - y0) / (d * np.cos(ang - math.radians(heading))) * focal).astype(int)
        for i in cols[sy < top]:
            a0, a1 = max(sy[i], 0), top[i]
            if a0 < a1:
                img[a0:a1, i] = c[i]
                top[i] = a0
        d += step
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(path)


def main(argv):
    if '--freeze-base' in argv:
        D = P.load()
        if D.get('edit_544'):
            raise SystemExit('the model already carries edit 44: its rasters are not the base any more')
        print('wrote ' + freeze_base(D))
        return
    L = Land()
    if '--region' in argv:
        import time
        t = time.time()
        Ze, Ar, Z0 = L.build_region()
        os.makedirs(REG_DIR, exist_ok=True)
        Ze.astype('<f4').tofile(os.path.join(REG_DIR, 'height.f32'))
        if '--drain' in argv:                      # log10 of the area drained (m2), for finding the side valleys' mouths
            np.log10(np.maximum(Ar, 1.0)).astype('<f4').tofile(os.path.join(REG_DIR, 'drain.f32'))
        nx, ny, xs, zs = L.reg_grid()
        meta = {'region': 'oidong-valley', 'from': 'openworld/oidong-highrift/tools/valley_land.py --region',
                'note': 'the Oidong Valley and the High Rift after the water\'s work, 500 m a sample; the far ring of every valley station',
                'box_px': [REG['px0'], REG['py0'], REG['px1'], REG['py1']], 'm_per_sample': REG['cell'], 'size': [nx, ny],
                'origin_px': [OX, OY], 'height': {'lo': round(float(Ze.min()), 1), 'hi': round(float(Ze.max()), 1)},
                'erode': ERODE, 'wall_p': WALL_P, 'f32': {'file': 'height.f32', 'dtype': 'float32le'}}
        with open(os.path.join(REG_DIR, 'meta.json'), 'w', encoding='utf-8', newline='\n') as f:
            f.write(json.dumps(meta, indent=1) + '\n')
        print('wrote the region: %d x %d, %.0f..%.0f m; %.0f s' % (nx, ny, Ze.min(), Ze.max(), time.time() - t))
    if '--overview' in argv:
        path = argv[argv.index('--overview') + 1]
        box = next((tuple(float(v) for v in a.split('=')[1].split(',')) for a in argv if a.startswith('--box=')), None)
        cell = next((float(a.split('=')[1]) for a in argv if a.startswith('--cell=')), 500.0)
        H = overview(L, path, box, cell)
        print('wrote %s: %d x %d cells of %g m, %.0f..%.0f m' % (path, H.shape[1], H.shape[0], cell, H.min(), H.max()))
    if '--view' in argv:
        path = argv[argv.index('--view') + 1]
        v = next([float(q) for q in a.split('=')[1].split(',')] for a in argv if a.startswith('--from='))
        view(L, path, v[0], v[1], v[2], v[3] if len(v) > 3 else 30.0)
        print('wrote ' + path)


if __name__ == '__main__':
    main(sys.argv[1:])
