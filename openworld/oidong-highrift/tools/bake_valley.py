#!/usr/bin/env python3
"""The Oidong Valley's stations, baked once as data for Godot (godot/oidong.gd; the owner, 2026-12-01: "a similar level of
terrain and biome TLC to Oidong Valley and High Rift" as Guari's benchmark pass).

    python openworld/oidong-highrift/tools/valley_land.py --region     # the whole valley's eroded land (500 m), once
    python openworld/oidong-highrift/tools/bake_valley.py              # every station: godot/data/oidong-valley/<id>/
    python openworld/oidong-highrift/tools/bake_valley.py --station longsong
    python openworld/oidong-highrift/tools/bake_valley.py --check      # bake again and fail if the written files differ

A STATION is a place to stand in the valley: its frame is metres east (x) and south (z) of its seat, y metres above sea
level, and its ground is Esper's three rings (godot/esper/es_ground.gd, format krator-esper-ground, as Guari's):
  near  4 m cells, +-2,400 m   (1201 x 1201)
  mid  32 m cells, +-9,600 m   (601 x 601)
  wide 160 m cells, +-40 km    (501 x 501)
and past them the valley's own far land (godot/data/oidong-valley/region: valley_land.py's eroded region at 500 m, drawn
to 120 km), so the walls a station sees are the walls every other station sees.

The land is valley_land.py's (the model, the walls drawn in, the foothills, the rift's steps, the water's work), and on it:
  1. THE RIVER: the model's own line through the station (the Keb, the Solt, the Verdigris Beck), splined and set meandering
     (350 m over 3.2 km, 120 m over 1.1 km), its bed made to fall all the way; a channel `w` wide cut 2.6 m under its banks,
     and a flood plain eased to it over 1.4 km with a terrace riser of 7 m wandering 350-900 m out;
  2. THE LAKES the model holds: each one's outline smoothed off the model's cells (a 1.2 km blur), its bed drawn down under
     the level (2 % to 25 m) and its shore up (1 % over 600 m), the outline set wandering in bays and points (the model's lakes
     are rectangles of cells), and its water as rows of boxes 1 km deep (a box over the whole
     lake would also flood the lower reach beyond its outlet);
  2b. THE CATARACT (the station that has one): THE TABLE, the valley's floor within 2.6 km of the fall eased to a rock ledge
     (the river's level there, rising 0.6 % up the valley; the ground more than 250 m over it left alone); THE CAULDRON, a
     horseshoe 560 m in radius cut back into the table at the fall (its walls at 76 degrees in ledges, their top edge the
     rim, the rim in buttresses and bays; the ledge and the cauldron bare rock: their rain a seventh), opening west through a canyon
     520 m wide to the ledge under the lip's cliff; the pool on the ledge's level, 30 m deep under the fall; the river above
     ending at the horseshoe's rim and the river below starting at the pool's outlet (ground.json `cataract`: the lip, the
     foot, the widths, for the curtain and the plunge the scene draws: godot/oidong/ov_cataract.gd);
  3. THE BECKS AND THE TARNS: Guari's bake, on this ground (its priority flood, D8 drainage and swales on the mid grid; the
     hollows the flood fills as tarns; the bigger becks as polylines), imported, not copied;
  4. THE CLIMATE AND THE ROCK (10 bytes a cell, as Guari's): THE VALLEY'S OWN RAIN (the model has 330-960 mm on the floor
     and less above; a walled valley under snow ranges makes its own: 700-1,200 mm on the floor wandering over 25 km, a cloud
     belt of up to +900 mm centred 1,300 m over the floor, drying to 0.4 of it above 6 km; flagged in KNOWN_ISSUES.md), the
     model's mean temperature carried to the cell's own height (6.5 C a km), the rock by its height over the floor (dark
     flood basalt in the scarps, weathered basalt and tuff, banded gneiss, pale granite on the heights; red sandstone in
     belts) and its bedding (the rift's flows dip 4-9 degrees away from the valley; the high rock 15-40 by its 6 km blocks).
Read-only on the model; numpy, scipy and PIL.
"""
import importlib.util, json, math, os, sys
import numpy as np
from scipy import ndimage
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
import valley_land as VL  # noqa: E402
EB = VL.EB
_spec = importlib.util.spec_from_file_location('guari_bake', os.path.join(ROOT, 'settlements', 'guari', 'tools', 'bake_ground.py'))
GB = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(GB)   # Guari's: Ground.streams / height / wet, stream_lines, sample, soften

OUT = os.path.join(ROOT, 'godot', 'data', 'oidong-valley')
M = VL.M
NEAR, MID, WIDE = GB.NEAR, GB.MID, GB.WIDE
FAR = dict(cell=500.0, half=120000.0)
REGION = 'res://data/oidong-valley/region/'
LAYERS = {'dir': 'res://data/ground_layers/oidong/', 'slots': {'meadow': 'tex_base', 'turf': 'tex_sand', 'gneiss': 'tex_rock', 'scree': 'tex_scree'}}
PALETTE = [[0.30, 0.105, 0.100, 0.098, 'dark flood basalt'], [0.50, 0.190, 0.165, 0.140, 'weathered basalt and tuff'],
           [0.72, 0.285, 0.275, 0.265, 'banded gneiss'], [0.90, 0.430, 0.415, 0.395, 'pale granite'],
           [1.01, 0.330, 0.190, 0.125, 'red sandstone']]
RIVERS = ('r107', 'r105', 'r_hr_verdigris', 'r_hr_jokulhlaup')
# the stations: a seat on the scale model (px), and what the river is there
STATIONS = {
    # THE MONASTERY'S SITE (the owner, 2026-12-01: "let's render the monastery itself"): Longsong's own ground, as its
    # page draws it and its Godot case carries it (godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery, the
    # terrain section: 2 m cells over 692 x 556 m; the granite rock 40 m over its foot, the slope down to the north),
    # turned as the case is seated (ry) and stood `lift` m over the valley's floor at the seat: the page's site falls 30 m
    # from its south edge to its north, the valley's floor hardly at all, so the house stands on a rise, its north edge
    # (16 m under the page's origin) at the meadow's own height and its south edge 20 m over it, a hill behind it. (At
    # 6 m the north edge stood 10 m under the meadow and the flood laid a tarn against the north wall.) Outside the case's
    # box the ground eases back to the valley's own over `apron` m
    'longsong': dict(name='Longsong', px=[1228.88, 1621.23], river_w=110.0,
                     monastery=dict(case='godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery', ry=-0.49964413,
                                    lift=14.0, apron=260.0),
                     note='the monastery\'s rock on the south bank of the Solt (openworld/SITES.json sq80bzd7ep)'),
    # the seat on the table's north bank, 900 m up the river from the fall and 600 m off it; the fall where the region's
    # build has it (openworld/oidong-highrift/src/83c-world-cataract.js: region x -609,955, z -71,585)
    'cataract': dict(name='The Great Cataract', px=[1001.47, 1597.91], river_w=150.0,
                     cataract=dict(px=[1001.0225, 1598.2075], r0=560.0, canyon_w=520.0, lip_w=150.0),
                     note='the table at the valley\'s lip, where the Keb falls to Xanadu'),
    # THE HIGH RIFT: the Mirror Graben, between the Verdigris Beck and Lake Verdigris (2,880 m), 1.6 km from its south shore,
    # the Ricochet's wall across the water; the Order's Mirror Grange (openworld/SITES.json smirrorgrange01) 9 km south-west
    'mirror': dict(name='The Mirror Graben', px=[1431.0, 1639.3], river_w=38.0, kit='highrift',
                   note='the High Rift\'s floor by Lake Verdigris'),
}


class ValleyGround(GB.Ground):
    """a station's ground: valley_land's land in the station's frame, with its river, lakes, becks and tarns"""

    def __init__(self, land, st):
        self.L = land
        self.st = st
        self.ox = (st['px'][0] - VL.OX) * M
        self.oz = (st['px'][1] - VL.OY) * M
        self.E, self.W, self.RAIN, self.TM, self.TC, self.TW = land.E, land.W, land.RAIN, land.TM, land.TC, land.TW
        self._streams = None
        self._flood = False
        self.cat = None
        self.mon = None
        if st.get('cataract'):
            self._cataract()
        self._river()
        self._lakes()

    # ------------------------------------------------------------------------------------------------- frames
    def model(self, A, X, Z):
        return self.L.model(A, X + self.ox, Z + self.oz)

    def base(self, X, Z):
        return self.L.base(X + self.ox, Z + self.oz)

    def zone_w(self, X, Z):
        return np.zeros(np.shape(X))

    def above(self, X, Z):
        return self.L.above(X + self.ox, Z + self.oz)

    # ------------------------------------------------------------------------------------------------- the monastery
    def _mon_init(self):
        """the case's terrain grid, its frame, and the valley's own height at the seat (taken before the site is laid)"""
        import base64
        m = self.st['monastery']
        W = json.load(open(os.path.join(ROOT, m['case'], 'world.json'), encoding='utf-8'))
        g = W['terrain']['grid']
        Hc = np.frombuffer(base64.b64decode(g['heights']['b64']), '<f4').astype(float).reshape(g['nz'], g['nx'])
        self.mon = False                                   # the seat's own height, with no site
        h0 = float(self.raw(np.zeros(1), np.zeros(1))[0])
        # under the case's own terrain the valley's ground is kept below it: the lowest of the case's heights within 6 m
        # (a 4 m cell does not follow a 2 m cliff), less 1.5 m; at the box's edge the two meet
        low = ndimage.minimum_filter(Hc, size=7, mode='nearest') - 1.5
        self.mon = dict(H=Hc, low=low, x0=float(g['x0']), z0=float(g['z0']), step=float(g['step']), nx=int(g['nx']), nz=int(g['nz']),
                        c=math.cos(m['ry']), s=math.sin(m['ry']), y=h0 + m['lift'], apron=m['apron'], ry=m['ry'], lift=m['lift'], seat=h0,
                        case='res://' + m['case'].split('godot/', 1)[1])

    def _mon_shape(self, H, X, Z):
        """the monastery's site laid into the valley's ground (STATIONS, 'monastery')"""
        if self.mon is None:
            self._mon_init()
        q = self.mon
        if q is False:
            return H
        # the station's frame to the page's: the case is seated by Basis(UP, ry), so a page point (px, pz) stands at
        # (px c + pz s, -px s + pz c); back again
        px = X * q['c'] - Z * q['s']
        pz = X * q['s'] + Z * q['c']
        x1 = q['x0'] + (q['nx'] - 1) * q['step']
        z1 = q['z0'] + (q['nz'] - 1) * q['step']
        out = np.hypot(np.maximum(np.maximum(q['x0'] - px, px - x1), 0.0), np.maximum(np.maximum(q['z0'] - pz, pz - z1), 0.0))
        near = out < q['apron']
        if not near.any():
            return H
        fi = np.clip((px - q['x0']) / q['step'], 0.0, q['nx'] - 1.0)
        fj = np.clip((pz - q['z0']) / q['step'], 0.0, q['nz'] - 1.0)
        edge = ndimage.map_coordinates(q['H'], [fj, fi], order=1, mode='nearest')
        low = ndimage.map_coordinates(q['low'], [fj, fi], order=1, mode='nearest')
        inn = np.minimum(np.minimum(px - q['x0'], x1 - px), np.minimum(pz - q['z0'], z1 - pz))       # how far inside the box
        t = EB.smoothstep(0.0, 10.0, inn)
        site = q['y'] + edge * (1.0 - t) + low * t
        w = 1.0 - EB.smoothstep(0.0, q['apron'], out)
        return np.where(near, H * (1.0 - w) + site * w, H)

    # ------------------------------------------------------------------------------------------------- the cataract
    def _cataract(self):
        c = self.st['cataract']
        fx, fz = (c['px'][0] - self.st['px'][0]) * M, (c['px'][1] - self.st['px'][1]) * M       # the fall's rim
        # the river's bearing at the lip: from the model's last two points above it
        R = self.L.rivers[self.L.lip['river']]
        k = min(range(len(R['px'])), key=lambda q: abs(R['px'][q][0] - self.L.lip['px'][0]) + abs(R['px'][q][1] - self.L.lip['px'][1]))
        up = R['bed_m'][0] > R['bed_m'][-1]
        a, b = (R['px'][k - 2], R['px'][k]) if up else (R['px'][k + 2], R['px'][k])
        d = np.array([b[0] - a[0], b[1] - a[1]], float)
        d /= np.hypot(*d)
        ox, oz = fx + d[0] * c['r0'], fz + d[1] * c['r0']                                       # the horseshoe's centre
        raw = lambda x, z: float(self.L.raw(np.array([x + self.ox]), np.array([z + self.oz]))[0])
        table = float(self.L.lip['bed']) + 4.0
        # the ledge under the lip's cliff: the lowest of the land 2.5 to 6 km on down the river's bearing
        ledge = min(raw(ox + d[0] * t, oz + d[1] * t) for t in np.arange(2500.0, 6001.0, 250.0))
        self.cat = dict(fx=fx, fz=fz, dx=float(d[0]), dz=float(d[1]), ox=ox, oz=oz, r0=c['r0'], cw=c['canyon_w'], lip_w=c['lip_w'],
                        table=table, ledge=ledge, pool=ledge + 1.0, bed=ledge - 30.0)

    def _cat_shape(self, H, X, Z):
        c = self.cat
        rx, rz = X - c['fx'], Z - c['fz']
        along = rx * c['dx'] + rz * c['dz']                 # + down the river, past the rim
        r = np.hypot(rx, rz)
        # THE TABLE: the floor eased to a ledge of rock up the valley from the rim
        T = c['table'] + 0.006 * np.maximum(-along, 0.0) + 2.0 * (VL.vn(X + self.ox, Z + self.oz, 300.0, 121) - 0.5)
        w = (1.0 - EB.smoothstep(1500.0, 2600.0, r)) * (1.0 - EB.smoothstep(60.0, 250.0, H - T)) * EB.smoothstep(350.0, -150.0, along)
        H = H * (1.0 - w) + (H * 0.12 + T * 0.88) * w
        # THE CAULDRON and its canyon. The wall stands inside the rim (its top edge is the rim itself: the river reaches it on
        # the table's level) at about 76 degrees, in ledges: every 230-290 m of its height a shelf 15-25 m deep where the
        # softer beds have gone (the wall's rise redrawn as steps: 0.25 to 1.75 of its mean slope), and the rim is not a
        # compass's circle: buttresses and bays of no fixed number (three fields round it: 8 %, 4 % and 1.5 % of the radius)
        qx, qz = X - c['ox'], Z - c['oz']
        q_al = qx * c['dx'] + qz * c['dz']
        q_pe = np.abs(-qx * c['dz'] + qz * c['dx'])
        rq = np.hypot(qx, qz)
        th = np.arctan2(qz, qx)
        cth, sth = np.cos(th), np.sin(th)
        r_rim = c['r0'] * (1.0 + 0.16 * (VL.vn(cth * 1.9, sth * 1.9, 1.0, 124) - 0.5) + 0.08 * (VL.vn(cth * 5.3, sth * 5.3, 1.0, 125) - 0.5)
                           + 0.03 * (VL.vn(cth * 14.0, sth * 14.0, 1.0, 126) - 0.5)) + 14.0 * (VL.vn(X + self.ox, Z + self.oz, 90.0, 122) - 0.5)
        # the rim keeps its place where the river goes over (the fall's own point)
        at_fall = np.exp(-((rx * rx + rz * rz) / (140.0 * 140.0)))
        r_rim = r_rim * (1.0 - at_fall) + c['r0'] * at_fall
        # the pool's floor comes up through its water before the canyon's mouth (the pool is drawn as a box of still water:
        # past the floor's rise the ground hides it), 3 m over it at 0.9 of the radius
        floor = c['bed'] + 34.0 * EB.smoothstep(0.45 * c['r0'], 0.90 * c['r0'], np.maximum(q_al, 0.0))
        tall = c['table'] - c['bed']

        def wall(s_in, slope):
            """the wall's height at s_in metres out from its foot: `slope` in the mean, in ledges"""
            h = np.maximum(s_in, 0.0) * slope
            lam = 250.0 + 70.0 * VL.vn(cth * 2.6, sth * 2.6, 1.0, 127)
            return h + 0.75 * lam / (2.0 * math.pi) * np.sin(2.0 * math.pi * h / lam)
        # sheer under the fall itself (84 degrees within ~35 degrees of it round the horseshoe: the water falls clear), 76 elsewhere
        dth = np.arctan2(-qx * c['dz'] + qz * c['dx'], -(qx * c['dx'] + qz * c['dz']))
        sl = 4.0 + 6.0 * np.exp(-(dth / 0.6) ** 2)
        shoe = floor + wall(rq - (r_rim - tall / sl), sl)
        canyon = np.where(q_al > 0.0, floor + wall(q_pe - c['cw'] * 0.5 * (1.0 + 0.24 * (VL.vn(X + self.ox, Z + self.oz, 700.0, 128) - 0.5)), 2.4), 1e9)
        return np.minimum(H, np.minimum(shoe, canyon))

    def cat_rock(self, X, Z):
        """how bare the Cataract's ground is, 0..1: the table's rock ledge within 900 m of the rim (most within 300 m), the
        cauldron and the canyon"""
        if self.cat is None:
            return np.zeros(np.shape(X))
        c = self.cat
        rq = np.hypot(X - c['ox'], Z - c['oz'])
        q_al = (X - c['ox']) * c['dx'] + (Z - c['oz']) * c['dz']
        q_pe = np.abs(-(X - c['ox']) * c['dz'] + (Z - c['oz']) * c['dx'])
        ledge = 1.0 - EB.smoothstep(c['r0'] + 250.0, c['r0'] + 900.0, rq)
        patch = 0.55 + 0.45 * EB.smoothstep(0.35, 0.65, VL.vn(X + self.ox, Z + self.oz, 160.0, 123))
        hole = (rq < c['r0'] * 1.03) | ((q_al > 0.0) & (q_al < 2600.0) & (q_pe < c['cw'] * 0.5 + 420.0))
        return np.where(hole, 1.0, ledge * patch)

    # ------------------------------------------------------------------------------------------------- the river
    def _river(self):
        """the model's rivers through the wide ring, as one dense line each: (x, z, bed, arc length)"""
        self.rivers = []
        reach = WIDE['half'] + 4000.0
        for rid in RIVERS:
            R = self.L.rivers[rid]
            pts = [((p[0] - self.st['px'][0]) * M, (p[1] - self.st['px'][1]) * M) for p in R['px']]
            keep = [k for k, p in enumerate(pts) if abs(p[0]) < reach and abs(p[1]) < reach]
            if len(keep) < 2:
                continue
            k0, k1 = max(keep[0] - 1, 0), min(keep[-1] + 1, len(pts) - 1)
            seq = pts[k0:k1 + 1]
            if self.cat is not None and rid == self.L.lip['river']:
                # the river above the fall ends at the horseshoe's rim: the model's points up the valley from the lip, then the rim
                c = self.cat
                ups = [p for p in seq if (p[0] - c['fx']) * c['dx'] + (p[1] - c['fz']) * c['dz'] < -900.0]
                if R['bed_m'][0] < R['bed_m'][-1]:
                    ups = ups[::-1]
                seq = ups + [(c['fx'] - c['dx'] * 450.0, c['fz'] - c['dz'] * 450.0), (c['fx'], c['fz'])]
                if len(seq) < 3:
                    continue
            sm = EB.catmull(seq, 24)
            seg = np.hypot(np.diff(sm[:, 0]), np.diff(sm[:, 1]))
            s = np.concatenate([[0.0], np.cumsum(seg)])
            # a point every 12 m, then the meanders: an offset across the line, eased to nothing at its ends
            n = int(s[-1] / 12.0) + 2
            sq = np.linspace(0.0, s[-1], n)
            x, z = np.interp(sq, s, sm[:, 0]), np.interp(sq, s, sm[:, 1])
            tx, tz = np.gradient(x, sq), np.gradient(z, sq)
            tl = np.maximum(np.hypot(tx, tz), 1e-9)
            ph = VL.hu(len(self.rivers), 3, 91) * 6.28
            off = (350.0 * np.sin(2 * math.pi * sq / 3200.0 + ph + 1.7 * np.sin(2 * math.pi * sq / 9100.0))
                   + 120.0 * np.sin(2 * math.pi * sq / 1100.0 + 2.0 * ph))
            off *= EB.smoothstep(0.0, 2500.0, sq) * EB.smoothstep(0.0, 2500.0, sq[-1] - sq)
            if self.cat is not None and rid == self.L.lip['river']:
                R = dict(R, bed_m=[1.0, 0.0])              # laid upstream to the rim: it falls along its own order
            x, z = x - tz / tl * off, z + tx / tl * off
            self.rivers.append(dict(id=rid, name=R.get('name'), x=x, z=z, s=sq, q=float(R.get('q_mouth_m3s') or 0.0),
                                    down=bool((R.get('bed_m') or [1, 0])[0] > (R.get('bed_m') or [1, 0])[-1])))
        if self.cat is not None:
            # the river below the fall: from the pool's outlet down the canyon and over the ledge, as far as the next cliff
            c = self.cat
            t = np.arange(c['r0'] * 1.05, 9000.0, 12.0)
            wob = 140.0 * np.sin(2 * math.pi * t / 2600.0) * EB.smoothstep(c['r0'] * 1.05, c['r0'] * 1.05 + 1500.0, t)
            x = c['ox'] + c['dx'] * t - c['dz'] * wob
            z = c['oz'] + c['dz'] * t + c['dx'] * wob
            land = self.L.raw(x + self.ox, z + self.oz)
            stop = np.flatnonzero(land < c['ledge'] - 120.0)
            n = int(stop[0]) - 8 if stop.size else t.size
            if n > 30:
                self.rivers.append(dict(id=self.L.lip['river'] + '.lower', name='the Keb below the fall', x=x[:n], z=z[:n], s=t[:n] - t[0], q=0.0, down=True, lower=True))

    def _river_beds(self):
        """each river's bed along its line: 3 m under the land there, made to fall all the way to its mouth"""
        for r in self.rivers:
            land = self._land(r['x'], r['z'])
            bed = land - 3.0
            if self.cat is not None and r['id'] == self.L.lip['river']:
                bed = np.maximum(bed, self.cat['table'] - 3.5)       # to the rim on the table's level: the cauldron is under its end
            if r.get('lower'):
                bed = np.minimum(bed, self.cat['pool'] - 1.4)        # out of the pool at the pool's own level
            if not r['down']:
                bed = bed[::-1]
            bed = np.minimum.accumulate(bed)
            r['bed'] = bed if r['down'] else bed[::-1]
        if self.rivers:
            P = np.concatenate([np.stack([r['x'], r['z']], 1) for r in self.rivers])
            self._rtree = cKDTree(P)
            self._rbed = np.concatenate([r['bed'] for r in self.rivers])
        else:
            self._rtree = None

    def river_field(self, X, Z):
        """(distance to the river's line, its bed there); (1e9, 0) with no river in reach"""
        if self._rtree is None:
            return np.full(np.shape(X), 1e9), np.zeros(np.shape(X))
        d, i = self._rtree.query(np.stack([np.ravel(X), np.ravel(Z)], 1), distance_upper_bound=2600.0)
        ok = np.isfinite(d)
        bed = np.where(ok, self._rbed[np.minimum(i, self._rbed.size - 1)], 0.0)
        return np.where(ok, d, 1e9).reshape(np.shape(X)), bed.reshape(np.shape(X))

    # ------------------------------------------------------------------------------------------------- the lakes
    def _lakes(self):
        """the model's lakes within the wide ring: a smoothed outline on a 250 m grid (signed distance, + outside) and levels"""
        c, half = 250.0, WIDE['half'] + 2000.0
        n = int(round(2 * half / c)) + 1
        a = -half + np.arange(n) * c
        X, Z = np.meshgrid(a, a)
        px = np.clip(np.round(self.st['px'][0] + X / M).astype(int), 0, self.L.whas.shape[1] - 1)
        py = np.clip(np.round(self.st['px'][1] + Z / M).astype(int), 0, self.L.whas.shape[0] - 1)
        raw = self.L.whas[py, px]
        # the outline smoothed off the cells, then set wandering (the model's lakes are rectangles of cells: a shore has bays
        # and points; the blur's own 0.5 line moved by two fields, 6 km and 1.6 km: up to ~1 km in and out)
        blur = ndimage.gaussian_filter(raw.astype(float), 1700.0 / c, mode='nearest')
        soft = blur > 0.5 + 0.34 * (VL.vn(X + self.ox, Z + self.oz, 6000.0, 141) - 0.5) + 0.16 * (VL.vn(X + self.ox, Z + self.oz, 1600.0, 142) - 0.5)
        lev = np.where(raw, self.L.wlev[py, px], np.nan)
        self.lk = dict(c=c, half=half, n=n, has=bool(soft.any()))
        self.model_lakes = []
        if not soft.any():
            return
        sd = (ndimage.distance_transform_edt(~soft) - ndimage.distance_transform_edt(soft)) * c
        # every smoothed cell takes the level of the nearest model water cell
        _, (ij, ii) = ndimage.distance_transform_edt(~raw, return_indices=True)
        level = lev[ij, ii]
        self.lk.update(sd=ndimage.gaussian_filter(sd, 1.0, mode='nearest'), level=level)
        lab, nl = ndimage.label(soft)
        for q in range(1, nl + 1):
            m = lab == q
            if m.sum() < 12:
                continue
            lv = float(np.nanmedian(level[m]))
            rows = []
            step = int(1000.0 / c)
            for j0 in range(0, n - step, step):
                band = m[j0:j0 + step + 1].any(axis=0)
                if not band.any():
                    continue
                edges = np.flatnonzero(np.diff(np.concatenate([[0], band.astype(int), [0]])))
                for e0, e1 in zip(edges[::2], edges[1::2]):
                    rows.append([round(float(a[e0] - 2 * c), 1), round(float(a[j0]), 1), round(float(a[min(e1, n - 1)] + c), 1), round(float(a[j0 + step]), 1)])
            xs, zs = X[m], Z[m]
            self.model_lakes.append(dict(level=round(lv, 2), km2=round(float(m.sum()) * c * c / 1e6, 1), x=round(float(xs.mean()), 1),
                                         z=round(float(zs.mean()), 1), rows=rows))

    def lake_field(self, X, Z):
        """(signed distance to the nearest model lake's smoothed shore, + outside; its level)"""
        if not self.lk['has']:
            return np.full(np.shape(X), 1e9), np.zeros(np.shape(X))
        k = self.lk
        fx = np.clip((X + k['half']) / k['c'], 0, k['n'] - 1.001)
        fz = np.clip((Z + k['half']) / k['c'], 0, k['n'] - 1.001)
        return ndimage.map_coordinates(k['sd'], [fz, fx], order=1, mode='nearest'), ndimage.map_coordinates(k['level'], [fz, fx], order=0, mode='nearest')

    # ------------------------------------------------------------------------------------------------- the land
    def _land(self, X, Z):
        """valley_land's land with the lakes' beds and shores drawn, and the Cataract's table and cauldron"""
        H = self.L.raw(np.asarray(X, float) + self.ox, np.asarray(Z, float) + self.oz)
        if self.cat is not None:
            H = self._cat_shape(H, np.asarray(X, float), np.asarray(Z, float))
        sd, lv = self.lake_field(X, Z)
        inside = sd < 0.0
        H = np.where(inside, np.minimum(H, lv - 0.5 - np.minimum(-sd * 0.02, 25.0)), H)
        shore = (~inside) & (sd < 600.0)
        return np.where(shore, np.maximum(H, lv + 0.4 + sd * 0.01), H)

    def raw(self, X, Z):
        if not hasattr(self, '_rtree'):
            self._river_beds()
        out = np.empty(np.shape(X))
        Xf, Zf, Of = np.ravel(X), np.ravel(Z), out.reshape(-1)
        w = self.st.get('river_w', 100.0)
        for s in range(0, Xf.size, 300000):
            x, z = Xf[s:s + 300000], Zf[s:s + 300000]
            H = self._land(x, z)
            d, bed = self.river_field(x, z)
            near = d < 2500.0
            if near.any():
                e = np.maximum(d - w * 0.5, 0.0)
                tr = 350.0 + 550.0 * VL.vn(x + self.ox, z + self.oz, 1800.0, 93)          # the terrace riser's distance
                prof = (bed + 2.6 * EB.smoothstep(0.0, 22.0, e) + 0.0035 * e + 7.0 * EB.smoothstep(tr - 30.0, tr + 30.0, e))
                wgt = 1.0 - EB.smoothstep(1400.0, 2400.0, d)
                sd, _ = self.lake_field(x, z)
                H = np.where(near & (sd > 0.0), np.minimum(H, prof * wgt + H * (1.0 - wgt) + 1e3 * (1.0 - (wgt > 0))), H)
            if self.st.get('monastery'):
                H = self._mon_shape(H, x, z)
            if self._flood:
                sd, lv = self.lake_field(x, z)
                H = np.where(sd < 0.0, lv, H)     # the flood sees a lake's surface, not its bed (a tarn is a hollow of its own)
                if self.cat is not None:          # and the cauldron's pool
                    c = self.cat
                    # to its sill (the floor comes up 3 m over the pool before the canyon's mouth): the flood must find no
                    # hollow there, or it lays a tarn of its own over the pool
                    H = np.where((np.hypot(x - c['ox'], z - c['oz']) < 1.25 * c['r0']) & (H < c['pool'] + 3.3), c['pool'] + 3.3, H)
            Of[s:s + 300000] = H
        return out

    def streams(self):
        if self._streams is None:
            self._flood = True
            S = super().streams()
            self._flood = False
            for k, lk in enumerate(S['lakes']):
                lk['id'] = 'ov.tarn.%d' % k
            return S
        return self._streams

    def height(self, X, Z):
        S = self.streams()
        return self.raw(X, Z) - 2.2 * GB.sample(S['dep'], MID, X, Z)

    def wet(self, X, Z):
        base = super().wet(X, Z)
        d, _ = self.river_field(X, Z)
        sd, _ = self.lake_field(X, Z)
        w = self.st.get('river_w', 100.0)
        return np.clip(np.maximum(np.maximum(base, 1.0 - EB.smoothstep(w * 0.5, w * 0.5 + 260.0, d)), 1.0 - EB.smoothstep(0.0, 220.0, sd)), 0, 1)

    # ------------------------------------------------------------------------------------------------- the climate, the rock
    def climate(self, X, Z, H):
        a = np.maximum(H - self.L.floor(X + self.ox, Z + self.oz), 0.0)
        rain = (700.0 + 500.0 * VL.vn(X + self.ox, Z + self.oz, 25000.0, 95) + 900.0 * np.exp(-((a - 1300.0) / 1100.0) ** 2))
        rain = rain * (1.0 - 0.6 * EB.smoothstep(3500.0, 6000.0, a))
        # THE HIGH RIFT keeps the model's own rain (220-450 mm: a dry, high steppe; its kit grows no trees), a quarter more
        # on the first 900 m of its walls: the valley's rain is the Oidong's (valley_land.py oidong_w)
        wv = self.L.oidong_w(X + self.ox, Z + self.oz)
        rain = rain * wv + (1.0 - wv) * self.model(self.RAIN, X, Z) * (1.0 + 0.25 * np.exp(-((a - 900.0) / 900.0) ** 2))
        tm = self.model(self.TM, X, Z) + VL.LAPSE * (self.model(self.E, X, Z) - H)
        # the Cataract's rock: no soil on the ledge or in the cauldron (the cover follows the rain)
        rain = rain * (1.0 - 0.86 * self.cat_rock(X, Z))
        return np.clip(rain, 120.0, 2600.0), tm

    def litho(self, X, Z, H):
        x, z = X + self.ox, Z + self.oz
        a = np.maximum(H - self.L.floor(x, z), 0.0)
        u = np.clip(0.15 + 0.55 * EB.smoothstep(600.0, 3800.0, a) + 0.30 * (VL.vn(x, z, 5000.0, 96) - 0.5) + 0.12 * (VL.vn(x, z, 900.0, 97) - 0.5), 0.0, 0.89)
        return np.where((VL.vn(x, z, 9000.0, 98) > 0.74) & (a < 2600.0), 0.95, u)

    def bedding(self, X, Z, H):
        x, z = X + self.ox, Z + self.oz
        e = 2000.0
        dx = self.L.dist(x + e, z) - self.L.dist(x - e, z)
        dz = self.L.dist(x, z + e) - self.L.dist(x, z - e)
        l = np.maximum(np.hypot(dx, dz), 1e-6)
        a = np.maximum(H - self.L.floor(x, z), 0.0)
        hi = EB.smoothstep(2200.0, 4200.0, a)
        dip = np.radians((4.0 + 5.0 * VL.vn(x, z, 14000.0, 99)) * (1 - hi) + (15.0 + 25.0 * VL.vn(x, z, 6000.0, 100)) * hi)
        az = 6.28 * VL.vn(x, z, 6000.0, 101)
        ux, uz = dx / l * (1 - hi) + np.cos(az) * hi, dz / l * (1 - hi) + np.sin(az) * hi
        t = np.tan(dip)
        return t * ux, t * uz


def bake(land, sid):
    st = dict(STATIONS[sid], id=sid)
    G = ValleyGround(land, st)
    out, wets, clims = {}, {}, {}
    coarser = None
    far_at = lambda X, Z: land.eroded(X + G.ox, Z + G.oz)
    for name, spec in (('wide', WIDE), ('mid', MID), ('near', NEAR)):
        n, X, Z = EB.grid(spec)
        if name == 'wide':
            Hh = ndimage.gaussian_filter(G.raw(X, Z), sigma=0.6, mode='nearest')
            # the wide ring's last 4 km eased into the far land's own surface (the region's 500 m cells, bilinear as Godot draws it)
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
        gx, gz = G.bedding(X, Z, Hh)
        for off, gg in ((3, gx), (5, gz)):
            gg = ndimage.gaussian_filter(gg, sig, mode='nearest')
            c[..., off:off + 2] = np.clip(np.round(gg * 16000.0), -32767, 32767).astype('<i2').view(np.uint8).reshape(Hh.shape + (2,))
        for q in range(3):
            c[..., 7 + q] = np.clip(np.round(ndimage.gaussian_filter(rgb[..., q], sig, mode='nearest') * 255.0), 0, 255)
        clims[name] = c
    S = G.streams()
    one = lambda A: float(G.model(A, np.array([0.0]), np.array([0.0]))[0])
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    e0, tm0, tc0, tw0 = one(G.E), one(G.TM), one(G.TC), one(G.TW)
    rain0 = float(G.climate(np.array([0.0]), np.array([0.0]), np.array([at(0, 0)]))[0][0])
    grid = lambda nm, spec, n, H: {'file': nm + '.bin', 'n': n, 'cell': spec['cell'], 'half': spec['half'], 'dtype': 'float32le',
                                   'min': round(float(H.min()), 2), 'max': round(float(H.max()), 2), 'clim': nm + '_clim.bin'}
    lakes = list(S['lakes'])
    for k, lk in enumerate(G.model_lakes):
        for q, b in enumerate(lk['rows']):
            lakes.append({'id': 'ov.lake.%d.%d' % (k, q), 'level': lk['level'], 'box': b})
    if G.cat is not None:
        c = G.cat
        lakes.append({'id': 'ov.cauldron', 'level': round(c['pool'], 2), 'x': round(c['ox'], 1), 'z': round(c['oz'], 1),
                      'box': [round(c['ox'] - c['r0'] - 60, 1), round(c['oz'] - c['r0'] - 60, 1), round(c['ox'] + c['r0'] + 60, 1), round(c['oz'] + c['r0'] + 60, 1)]})
    lines = GB.stream_lines(G)
    for k, s in enumerate(lines):
        s['id'] = 'ov.beck.%d' % k
    w = st.get('river_w', 100.0)
    for r in G.rivers:
        keep = (np.abs(r['x']) < WIDE['half']) & (np.abs(r['z']) < WIDE['half'])
        sd, _ = G.lake_field(r['x'], r['z'])
        keep &= sd > -200.0
        idx = np.flatnonzero(keep)[::3]
        if idx.size > 4:
            lines.append({'id': 'ov.river.' + r['id'], 'name': r['name'], 'w': w, 'lift': 1.3, 'bed_y': True, 'km2': -1,
                          'pts': [[round(float(r['x'][i]), 1), round(float(r['z'][i]), 1), round(float(r['bed'][i]), 2)] for i in idx]})
    meta = {'format': 'krator-esper-ground', 'version': 2, 'site': 'oidong-valley/' + sid, 'name': st['name'], 'kit': st.get('kit', 'oidong'),
            'from': 'openworld/oidong-highrift/tools/bake_valley.py', 'px': st['px'], 'm_per_px': M, 'datum_m': at(0.0, 0.0),
            'frame': 'metres east (x) and south (z) of the seat (px %g,%g); y metres above sea level; Godot -Z is north' % tuple(st['px']),
            'region_xz': [round(G.ox, 1), round(G.oz, 1)],
            'near': dict(grid('near', *out['near'][:2], out['near'][2]), wet='near_wet.bin'),
            'mid': dict(grid('mid', *out['mid'][:2], out['mid'][2]), wet='mid_wet.bin'),
            'wide': grid('wide', *out['wide'][:2], out['wide'][2]),
            'region': REGION, 'far_ring': FAR, 'layers': LAYERS,
            'far': {'file': REGION + 'height.f32', 'note': 'the valley\'s eroded land, 500 m a sample (valley_land.py --region)'},
            'litho_palette': PALETTE,
            'mesh': {'diagonal': 'adaptive'},
            'ground': {'kind': 'rift valley', 'wall_p': VL.WALL_P, 'step_m': VL.STEP, 'erode': VL.ERODE,
                       'note': 'the model, the walls drawn in, the foothills, the rift\'s steps and the water\'s work (valley_land.py)'},
            'climate': {'rain_mm': round(rain0), 'tm': round(tm0 + VL.LAPSE * (e0 - at(0, 0)), 1), 'tc': round(tc0, 1), 'tw': round(tw0, 1),
                        'lapse_c_per_km': VL.LAPSE * 1000, 'model_m': round(e0),
                        'snowline_m': round(e0 + (tc0 + 9.0) / VL.LAPSE), 'snowline_winter_m': round(e0 + (tc0 + 7.0) / VL.LAPSE),
                        'snowline_summer_m': round(e0 + (tw0 - 4.0) / VL.LAPSE), 'snowline_permanent_m': round(e0 + (tm0 + 3.0) / VL.LAPSE),
                        'clim': 'ten bytes a cell, as Guari\'s: rain / 16 mm (the valley\'s own rain), (mean temperature at the cell + 40) x 4, the lithology, its bedding gradient (int16 / 16000), its rock colour'},
            'floor_m': round(float(land.floor(np.array([G.ox]), np.array([G.oz]))[0]), 1),
            'streams': {'km2': GB.STREAM_KM2, 'cells': int((S['L'] > math.log10(GB.STREAM_KM2)).sum())},
            'model_lakes': [{k: v for k, v in lk.items() if k != 'rows'} for lk in G.model_lakes],
            'lakes': lakes, 'streams_lines': lines, 'tracks': {}}
    if G.mon:
        q = G.mon
        meta['monastery'] = {'case': q['case'], 'ry': q['ry'], 'y': round(q['y'], 3), 'seat_m': round(q['seat'], 3), 'lift_m': q['lift'],
                             'box': [q['x0'], q['z0'], q['x0'] + (q['nx'] - 1) * q['step'], q['z0'] + (q['nz'] - 1) * q['step']], 'apron_m': q['apron'],
                             'note': "the monastery's case seated at the seat: Transform3D(Basis(UP, ry), (0, y, 0)); box in its own (page) frame; "
                                     "the valley's ground is its site's under it and eases back over the apron"}
    if G.cat is not None:
        c = G.cat
        top = at(c['fx'], c['fz'])
        meta['cataract'] = {'lip': [round(c['fx'], 1), round(max(top, c['table'] - 3.0) + 1.3, 2), round(c['fz'], 1)],
                            'foot': [round(c['fx'] + c['dx'] * 190.0, 1), round(c['pool'], 2), round(c['fz'] + c['dz'] * 190.0, 1)],
                            'dir': [round(c['dx'], 4), round(c['dz'], 4)], 'lip_w': c['lip_w'], 'foot_w': c['lip_w'] * 1.6,
                            'fall_m': round(c['table'] - c['pool'], 1), 'pool': [round(c['ox'], 1), round(c['pool'], 2), round(c['oz'], 1)],
                            'pool_r': c['r0'], 'table_m': round(c['table'], 1), 'ledge_m': round(c['ledge'], 1),
                            'note': 'the curtain from the lip to the foot (a parabola off the lip, then straight down) and the plunge on the pool'}
    return meta, out, wets, clims, G


def checks(meta, out, G):
    bad = []
    NH, MH, WH = out['near'][2], out['mid'][2], out['wide'][2]
    if not (np.isfinite(NH).all() and np.isfinite(MH).all() and np.isfinite(WH).all()):
        bad.append('non-finite heights')
    # the walls stand: the wide ring rises at least 2.5 km over the floor, and the seat sees 6 degrees of it both ways
    if WH.max() - meta['floor_m'] < 2500:
        bad.append('nothing within 40 km stands 2.5 km over the floor (%.0f m)' % (WH.max() - meta['floor_m']))
    n, X, Z = EB.grid(WIDE)
    el = np.degrees(np.arctan2(WH - meta['datum_m'], np.maximum(np.hypot(X, Z), 1.0)))
    north, south = float(el[Z < -3000].max()), float(el[Z > 3000].max())
    meta['ground']['wall_deg'] = [round(north, 1), round(south, 1)]
    # the Oidong is walled both ways; the High Rift is a wide graben under the Ricochet's wall, its other side 60 km off
    need = max(north, south) if meta.get('kit') == 'highrift' else min(north, south)
    if need < 5.0:
        bad.append('a wall stands only %.1f degrees over the seat\'s horizon (north %.1f, south %.1f)' % (need, north, south))
    # the rings agree where they meet
    c = (meta['mid']['n'] - 1) // 2
    kk = int(round((NEAR['half'] - 400.0) / MID['cell']))
    xm = -MID['half'] + (c + kk) * MID['cell']
    ni = int(round((xm + NEAR['half']) / NEAR['cell']))
    if abs(float(MH[c, c + kk]) - float(NH[(meta['near']['n'] - 1) // 2, ni])) > 0.05:
        bad.append('the near and mid grids disagree at their shared point')
    # every river falls all the way
    for s in meta['streams_lines']:
        if s['id'].startswith('ov.river.'):
            ys = [p[2] for p in s['pts']]
            d = np.diff(ys)
            if not ((d <= 1e-6).all() or (d >= -1e-6).all()):
                bad.append('the river %s does not fall all the way' % s['id'])
    return bad


def main(argv):
    land = VL.Land()
    ids = [a.split('=')[1] for a in argv if a.startswith('--station=')] or list(STATIONS)
    fail = False
    for sid in ids:
        meta, out, wets, clims, G = bake(land, sid)
        bad = checks(meta, out, G)
        for b in bad:
            print('FAIL %s: %s' % (sid, b))
        blob = {'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
        for name in ('near', 'mid', 'wide'):
            blob[name + '.bin'] = out[name][2].astype('<f4').tobytes()
            blob[name + '_clim.bin'] = clims[name].tobytes()
            if name in wets:
                blob[name + '_wet.bin'] = wets[name].tobytes()
        d = os.path.join(OUT, sid)
        if '--check' in argv:
            stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(d, k)) or open(os.path.join(d, k), 'rb').read() != v]
            print('%s: %s' % (sid, 'STALE: ' + ', '.join(stale) if stale else 'fresh'))
            fail = fail or bool(stale) or bool(bad)
            continue
        os.makedirs(d, exist_ok=True)
        for k, v in blob.items():
            with open(os.path.join(d, k), 'wb') as f:
                f.write(v)
        print('wrote godot/data/oidong-valley/%s: the seat %.1f m, the floor %.0f m; near %.0f..%.0f, mid %.0f..%.0f, wide %.0f..%.0f m; '
              'walls %s degrees (north, south); %d tarns, %d lake rows, %d becks and rivers; rain %d mm, tm %.1f C, snow %d m (summer %d, permanent %d)' % (
                  sid, meta['datum_m'], meta['floor_m'], meta['near']['min'], meta['near']['max'], meta['mid']['min'], meta['mid']['max'],
                  meta['wide']['min'], meta['wide']['max'], meta['ground'].get('wall_deg'), len([l for l in meta['lakes'] if 'tarn' in l['id']]),
                  len([l for l in meta['lakes'] if 'lake' in l['id']]), len(meta['streams_lines']), meta['climate']['rain_mm'], meta['climate']['tm'],
                  meta['climate']['snowline_m'], meta['climate']['snowline_summer_m'], meta['climate']['snowline_permanent_m']))
        fail = fail or bool(bad)
    sys.exit(1 if fail else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
