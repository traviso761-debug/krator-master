#!/usr/bin/env python3
"""Eidolon's site ground, baked once as data for core/city (node) and Godot (settlements/eidolon/PLAN.md section 8).

    python settlements/eidolon/tools/bake_ground.py            # write godot/data/eidolon/ground.json and the grids
    python settlements/eidolon/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: the Citadel's (Arckibuz's) own axes, metres east (x) and south (z) of its centre at scale model px 1016,1058, turned
YAW_DEG (24) about the vertical from the map's axes (the region host seats arckibuz.glb at that yaw: krator/catch_bowl_arcologies.gd);
a point (x, z) of the frame is the map's (x cos t + z sin t, -x sin t + z cos t) from the pin (Godot's Basis(UP, t)). y up in
metres above sea level. Esper's grids and helpers (settlements/esper/tools/bake_ground.py, imported, not copied):
  near  4 m cells, +-2,400 m  (1201 x 1201): the walled town, the Citadel's pit, the trench, the Godsgate faubourg
  mid  32 m cells, +-9,600 m  (601 x 601):   the plateau, the roads to Iziz, Yuni, the iron mine and Godsgate
The far land is the region's own godot/data/catch-bowl/height.png (2 km samples).

What makes the ground (each step a plain function of x, z; no draw order):
  1. the scale model's heights, bicubic through its 2 km cells: the plateau at ~2,117 m, falling gently S and SE;
     seeded relief at Esper's half;
  2. THE PAD: the town's ground eased onto the datum (the model's height at the centre) inside a rounded square 620 x 560 m
     about the centre, feathered 150 m into the plateau (a town levels its own ground);
  3. THE PIT: Arckibuz's own ground (kits/ancients/targets/arckibuz/8aw0-arckibuz-plan.js groundAt, the d=3 levels), its rim
     (28 m in the kit's frame) on the datum: the 228 x 228 m rock-cut pit to the pit floor 27.8 m down, the moat at 26 m
     down, the three causeway piers; the ground is 0.15 m under the kit's own (the kit's ground mesh, where it has one, is
     the one seen);
  4. THE TRENCH: the Ancient highway sunk along x = +154 m, 22 m wide on its floor with 1:1 sides, its floor 6.5 m under the
     datum beside the Citadel (|z| < 140 m) and ramping at 3.5 % to the datum at |z| = 325 m (the caravan plazas);
  5. THE ROADS: least-cost tracks on the mid grid from each gate: the Iziz road NW, the Yuni road SE, the iron road W to
     the mine (px 1012,1061), the Godsgate road S toward Ruinsgate (px 970,1186).
Read-only on the model; numpy only.
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey  # noqa: E402  (the model's loader)
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, vnoise, smoothstep, track)

OUT = os.path.join(ROOT, 'godot', 'data', 'eidolon')
PX, PY = 1016.0, 1058.0
M = 2000.0
YAW_DEG = 24.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
SEED = 20261222

PAD = dict(hx=620.0, hz=560.0, feather=150.0)
# the curtain wall (the same as settlements/eidolon/src/40-eid-town.js CURTAIN; the node test holds the two together): an
# octagon, its corners cut 150 m, 1,180 x 1,040 m
CURTAIN = dict(hx=590.0, hz=520.0, cut=150.0)
# Arckibuz's levels and plan (8aw0-arckibuz-plan.js DIM), in the kit's frame (rim 28 m)
AK = dict(PIT_Y=0.2, MOAT_Y=2.0, RIM_Y=28.0, PIT_HALF=114.0, POD_HX=84.0, POD_HZ=78.0, MESA_R0=252.0)
TRENCH = dict(x=154.0, w=22.0, deep=6.5, flat=140.0, top=325.0)
# the gates (the owner, 2026-12-21: turned to the roads): the Iziz Gate in the NW corner's cut face, the Yuni Gate in the SE
# corner's, the Iron Gate in the W face, the Godsgate in the S face on the trench's line
GATES = {'iziz': (-CURTAIN['hx'] + CURTAIN['cut'] / 2, -CURTAIN['hz'] + CURTAIN['cut'] / 2),
         'yuni': (CURTAIN['hx'] - CURTAIN['cut'] / 2, CURTAIN['hz'] - CURTAIN['cut'] / 2),
         'iron': (-CURTAIN['hx'], 0.0), 'godsgate': (TRENCH['x'], CURTAIN['hz'])}
# where each road heads, in the map's metres from the pin (north -z): Iziz NW, Yuni E by SE, the iron and nickel lode at
# px 1012,1061 (8 km W by S), Godsgate S toward Ruinsgate (px 970,1186); each track runs to the mid grid's edge at most
FAR = {'iziz': (-9000.0, -9000.0), 'yuni': (9000.0, 4000.0), 'iron': ((1012.0 - PX) * M, (1061.0 - PY) * M),
       'godsgate': ((970.0 - PX) * M, (1186.0 - PY) * M)}


def rot(x, z, t=math.radians(YAW_DEG)):
    """the frame's (x, z) to the map's metres from the pin (Godot's Basis(UP, t) applied)"""
    return x * math.cos(t) + z * math.sin(t), -x * math.sin(t) + z * math.cos(t)


def unrot(mx, mz, t=math.radians(YAW_DEG)):
    return mx * math.cos(t) - mz * math.sin(t), mx * math.sin(t) + mz * math.cos(t)


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


def ak_ground(X, Z):
    """Arckibuz's groundAt (d=3) over the pit and the rim, in the kit's frame; NaN outside the rim's square (the pad's)"""
    ax, az = np.abs(X), np.abs(Z)
    pit = (ax < AK['PIT_HALF']) & (az < AK['PIT_HALF'])
    pod = (ax <= AK['POD_HX'] + 2) & (az <= AK['POD_HZ'] + 2)
    piers = ((X < -AK['POD_HX']) & (np.abs(Z) < 11)) | ((Z > AK['POD_HZ']) & (np.abs(X - 6) < 11)) | ((X > AK['POD_HX']) & (np.abs(Z) < 12))
    h = np.full(np.shape(X), np.nan)
    h = np.where(pit, np.where(pod | piers, AK['PIT_Y'], AK['MOAT_Y']), h)
    return h


class Ground:
    def __init__(self):
        S = site_survey.load()
        self.E = S['E']
        self.datum = float(self.base(np.array([0.0]), np.array([0.0]))[0])

    def base(self, X, Z):
        t = math.radians(YAW_DEG)
        MX = X * math.cos(t) + Z * math.sin(t)
        MZ = -X * math.sin(t) + Z * math.cos(t)
        return EB.bicubic(self.E, PX + MX / M, PY + MZ / M)

    def natural(self, X, Z):
        h = self.base(X, Z)
        n = 2.0 * (EB.vnoise(X / 240.0, Z / 240.0, SEED) - .5) + 0.6 * (EB.vnoise(X / 50.0, Z / 50.0, SEED + 1) - .5)
        return h + n

    def pad_w(self, X, Z):
        r = ((np.abs(X) / PAD['hx']) ** 4 + (np.abs(Z) / PAD['hz']) ** 4) ** 0.25
        over = (r - 1.0) * min(PAD['hx'], PAD['hz'])
        return 1 - EB.smoothstep(0.0, PAD['feather'], over)

    def trench(self, X, Z):
        """the trench's floor depth under the datum (0 outside it)"""
        az = np.abs(Z)
        deep = TRENCH['deep'] * (1 - np.clip((az - TRENCH['flat']) / (TRENCH['top'] - TRENCH['flat']), 0, 1))
        dx = np.abs(X - TRENCH['x']) - TRENCH['w'] / 2
        side = np.clip(1 - np.maximum(dx, 0) / np.maximum(deep, 1e-3), 0, 1)
        return np.where(az < TRENCH['top'], deep * side, 0.0)

    def height(self, X, Z):
        D = self.datum
        h = self.natural(X, Z)
        w = self.pad_w(X, Z)
        h = h * (1 - w) + (D + 0.4 * (EB.vnoise(X / 60.0, Z / 60.0, SEED + 2) - .5)) * w
        h = h - self.trench(X, Z) * w
        ak = ak_ground(X, Z)
        h = np.where(np.isnan(ak), h, D - AK['RIM_Y'] + np.nan_to_num(ak) - 0.15)
        return h


def octagon():
    hx, hz, c = CURTAIN['hx'], CURTAIN['hz'], CURTAIN['cut']
    return [(-hx + c, -hz), (hx - c, -hz), (hx, -hz + c), (hx, hz - c), (hx - c, hz), (-hx + c, hz), (-hx, hz - c), (-hx, -hz + c)]


def bake():
    G = Ground()
    D = G.datum
    _, MX, MZ = grid(MID)
    MH = G.height(MX, MZ)
    out_dir = lambda g, dd: (g[0] / math.hypot(*g) * (math.hypot(*g) + dd), g[1] / math.hypot(*g) * (math.hypot(*g) + dd))
    tracks = {}
    for k, g in GATES.items():
        tx, tz = unrot(*FAR[k])
        s = max(abs(tx), abs(tz)) / 9000.0
        if s > 1:
            tx, tz = tx / s, tz / s
        at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
        tracks[k] = [[round(g[0], 1), round(g[1], 1), at(*g)]] + EB.track(G, out_dir(g, 60.0), (tx, tz), MID, MH)
    out = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        out[name] = (spec, n, G.height(X, Z).astype(np.float32))
    nspec, nn, NH = out['near']
    _, mn, MH = out['mid']
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'eidolon', 'from': 'settlements/eidolon/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'yaw_deg': YAW_DEG, 'datum_m': round(D, 2),
            'frame': 'metres along the Citadel\'s axes (x east, z south, turned %g deg from the map\'s) from its centre px %.1f,%.1f; '
                     'y metres above sea level; Godot -Z is north' % (YAW_DEG, PX, PY),
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2)},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': MID['cell'], 'half': MID['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2)},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            'pad': PAD, 'curtain': dict(CURTAIN, pts=[[round(p[0], 1), round(p[1], 1)] for p in octagon()]),
            'citadel': {'glb': 'res://data/catch-bowl/arcologies/arckibuz.glb', 'd': 3, 'origin_y': round(D - AK['RIM_Y'], 2),
                        'rim_y': round(D, 2), 'pit_y': round(D - AK['RIM_Y'] + AK['PIT_Y'], 2), 'pit_half': AK['PIT_HALF'], 'mesa_r0': AK['MESA_R0']},
            'trench': dict(TRENCH, floor_y=round(D - TRENCH['deep'], 2)),
            'gates': {k: {'x': round(v[0], 2), 'z': round(v[1], 2), 'y': at(*v)} for k, v in GATES.items()},
            'tracks': tracks}
    return meta, NH, MH, G


def checks(meta, NH, MH, G):
    bad = []
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    D = meta['datum_m']
    h = lambda x, z: float(G.height(np.array([float(x)]), np.array([float(z)]))[0])
    if abs(h(0, 0) - meta['citadel']['pit_y'] + 0.15) > 0.01:
        bad.append('the pit floor is %.2f, not the kit\'s %.2f' % (h(0, 0), meta['citadel']['pit_y']))
    if abs(h(TRENCH['x'], 0) - (D - TRENCH['deep'])) > 0.6:
        bad.append('the trench beside the Citadel is %.2f, not %.2f' % (h(TRENCH['x'], 0), D - TRENCH['deep']))
    if abs(h(TRENCH['x'], 330) - D) > 0.6:
        bad.append('the trench has not climbed to the datum at the plaza (%.2f)' % h(TRENCH['x'], 330))
    # the town's pad is level enough to build on: under 1.5 m from the datum at every curtain corner and inside
    for p in octagon() + [(-400.0, -300.0), (400.0, 300.0), (-400.0, 300.0), (400.0, -300.0)]:
        if abs(h(*p) - D) > 1.5:
            bad.append('the pad at %s is %.1f m off the datum' % (str(p), h(*p) - D))
    return bad


def main(argv):
    meta, NH, MH, G = bake()
    bad = checks(meta, NH, MH, G)
    for b in bad:
        print('FAIL ' + b)
    blob = {'near.bin': NH.astype('<f4').tobytes(), 'mid.bin': MH.astype('<f4').tobytes(),
            'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)
    os.makedirs(OUT, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    print('wrote godot/data/eidolon: near %dx%d (%.0f..%.0f m), mid %dx%d (%.0f..%.0f m); datum %.1f m, pit %.1f m, trench %.1f m; tracks %s' % (
        meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'], meta['mid']['n'], meta['mid']['n'],
        meta['mid']['min'], meta['mid']['max'], meta['datum_m'], meta['citadel']['pit_y'], meta['trench']['floor_y'],
        ', '.join('%s %d' % (k, len(v)) for k, v in meta['tracks'].items())))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
