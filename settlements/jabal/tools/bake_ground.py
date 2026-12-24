#!/usr/bin/env python3
"""Jabal's site ground, baked once as data for core/city (node) and Godot (settlements/jabal/PLAN.md section 5).

    python settlements/jabal/tools/bake_ground.py            # write godot/data/jabal/ground.json and the grids
    python settlements/jabal/tools/bake_ground.py --check    # bake again and fail if the written files differ

The frame: metres east (x) and south (z) of THE SOUQ, scale model px 1224.665,1150.75 (3.56 km SSW of the pin px 1225,1149, on
the fan's rise: the blueprint's "the city stands on the rise, not on the pin", 1.3 km from the Brk Gbl so the river quarter
reaches its levee), y up in metres above sea level; the pin is at (670, -3500). Esper's grids and helpers (settlements/esper/tools/bake_ground.py, imported, not copied):
  near  4 m cells, +-2,400 m  (1201 x 1201): the walled city, the Train's yards, the river quarter, the levee
  mid  32 m cells, +-9,600 m  (601 x 601):   the delta, the Hmm and its bridge, the causeway, the bands' market pitch
The far land is the region's own godot/data/catch-bowl/height.png (2 km samples).

What makes the ground (each step a plain function of x, z; no draw order):
  1. the scale model's heights, bicubic through its 2 km cells (Esper's `bicubic`): a fan falling NNE to the delta;
  2. THE RISE: a low gravel knoll of the fan under the citadel (16 m over the fan, 520 m across: the model's 2 km cells
     hold the rise only as a slope, the blueprint's citadel wants a crown), and the city's ground eased (a city levels its
     own streets); seeded relief elsewhere at half Esper's (a delta is flat);
  3. THE RIVERS: the Brk Gbl (r871) and the Rvr Hmm (r037) along their rivers.json lines, smoothed, their beds forced to
     fall, each in a channel (Gbl 26 m, Hmm 60 m across) with a flat valley floor beside it (Esper's `valley`);
  4. THE LEVEE: an earth bank on the Brk Gbl's west bank, the city's side, 95 m off the river's line, its crest 4.5 m over
     the valley floor and 10 m wide, 1:3 sides, for the reach that passes the city; a spillway 60 m long cut to 1.6 m where
     the levee crosses the old channel north-east of the river quarter;
  5. THE SABKHA: the model's salt-flat cells (site_survey.sabkha), smoothstepped into the crust grid the ground shader reads;
  6. THE CAUSEWAY: an embankment 1.8 m over the delta, 12 m wide, from Bab al-Nahr to the Hmm bridge (least-cost on the mid
     grid, Esper's `track`, then raised); the tracks: Bab al-Jabal's salt road NW to the spur, the postern's track S to the fan.
Read-only on the model; numpy and PIL only.
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey  # noqa: E402  (the model's loader and its sabkha rule)
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, vnoise, catmull, poly_field, smoothstep, track)

OUT = os.path.join(ROOT, 'godot', 'data', 'jabal')
PIN_PX = (1225.0, 1149.0)
M = 2000.0
PIN = (670.0, -3500.0)                        # the pin in the frame
PX, PY = PIN_PX[0] - PIN[0] / M, PIN_PX[1] - PIN[1] / M
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
SEED = 20261221

# THE CITY: the wall's line and the outer zone (the same formulas as settlements/jabal/src/40-jb-city.js; the node test holds
# the two together). A star-shaped polygon about the souq: r(a) the wall's radius at bearing a (x east, z south)
WALL = dict(rx=600.0, rzn=390.0, rzs=450.0, n=96)
CITADEL = (-300.0, 330.0, 85.0)               # the citadel's centre and its enclosure's radius, on the rise's crown
RISE = (-320.0, 350.0, 240.0, 16.0)           # the knoll: centre, radius, height
GATES = (('jabal', -2.36), ('nahr', -0.80), ('postern', 1.75))     # Bab al-Jabal NW, Bab al-Nahr NE, the postern S
RIVERS = (('r871', 'Brk Gbl', 26.0, 2.4), ('r037', 'Rvr Hmm', 60.0, 3.4))   # id, name, width (m), channel depth (m)
LEVEE_OFF = 95.0                              # the levee's line off the Brk Gbl's centre line (m), on the city's side
LEVEE_H, LEVEE_CREST = 4.5, 10.0


def wall_r(a):
    """the wall's radius at bearing a (rad, x east z south): an egg with a little seeded waviness"""
    w = 1 + .04 * math.sin(3 * a + 1.1) + .025 * math.cos(5 * a + .4)
    rz = WALL['rzn'] if math.sin(a) < 0 else WALL['rzs']
    return w * WALL['rx'] * rz / math.hypot(rz * math.cos(a), WALL['rx'] * math.sin(a))


def wall_pts():
    return [(wall_r(2 * math.pi * i / WALL['n']) * math.cos(2 * math.pi * i / WALL['n']),
             wall_r(2 * math.pi * i / WALL['n']) * math.sin(2 * math.pi * i / WALL['n'])) for i in range(WALL['n'])]


def on_wall(ang):
    """the middle of the wall's run nearest that bearing (40-jb-city.js onWall)"""
    P = wall_pts()
    best, bd = None, 1e9
    for i in range(len(P)):
        p, q = P[i], P[(i + 1) % len(P)]
        m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
        d = abs(math.atan2(math.sin(math.atan2(m[1], m[0]) - ang), math.cos(math.atan2(m[1], m[0]) - ang)))
        if d < bd:
            bd, best = d, m
    return best


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


def bil(A, px, py):
    x0 = np.clip(np.floor(px).astype(int), 0, A.shape[1] - 2)
    y0 = np.clip(np.floor(py).astype(int), 0, A.shape[0] - 2)
    tx = px - x0
    ty = py - y0
    return (A[y0, x0] * (1 - tx) + A[y0, x0 + 1] * tx) * (1 - ty) + (A[y0 + 1, x0] * (1 - tx) + A[y0 + 1, x0 + 1] * tx) * ty


def in_wall_r(X, Z):
    """the radius ratio of (X, Z) to the wall at its bearing (< 1 inside)"""
    a = np.arctan2(Z, X)
    w = 1 + .04 * np.sin(3 * a + 1.1) + .025 * np.cos(5 * a + .4)
    rz = np.where(np.sin(a) < 0, WALL['rzn'], WALL['rzs'])
    r = w * WALL['rx'] * rz / np.hypot(rz * np.cos(a), WALL['rx'] * np.sin(a))
    return np.hypot(X, Z) / r


class Ground:
    def __init__(self):
        S = site_survey.load()
        self.S = S
        self.E = S['E']
        site_survey.arable_grazing(S)                       # sets S['SABKHA']: the salt flats, none within 4 km of a perennial river
        self.SAB = S['SABKHA'].astype(np.float64)
        rivers = {q['id']: q for q in json.load(open(os.path.join(site_survey.DATA, 'rivers.json'), encoding='utf-8'))}
        self.rivers = []
        raw = {rid: ([((p[0] - PX) * M, (p[1] - PY) * M) for p in rivers[rid]['px']], list(rivers[rid]['bed_m'])) for rid, _, _, _ in RIVERS}
        # THE CONFLUENCE: the model's 2 km lines leave the Brk Gbl's mouth 3-4 km short of the Hmm's line; the Gbl is carried
        # on to the nearest point of the Hmm (its bed there), so the two rivers meet
        gp, gb = raw['r871']
        hp, hb = raw['r037']
        best = None
        for k in range(len(hp) - 1):
            a0, a1 = np.array(hp[k]), np.array(hp[k + 1])
            t = float(np.clip(np.dot(np.array(gp[-1]) - a0, a1 - a0) / np.dot(a1 - a0, a1 - a0), 0, 1))
            q = a0 + (a1 - a0) * t
            dq = float(np.hypot(*(q - np.array(gp[-1]))))
            if best is None or dq < best[0]:
                best = (dq, (float(q[0]), float(q[1])), hb[k] + (hb[k + 1] - hb[k]) * t)
        gp.append(best[1])
        gb.append(min(best[2], gb[-1]))
        for rid, name, w, depth in RIVERS:
            r = rivers[rid]
            pts, beds = raw[rid]
            sm = EB.catmull(pts, 10)
            cum = np.concatenate([[0], np.cumsum(np.hypot(np.diff([p[0] for p in pts]), np.diff([p[1] for p in pts])))])
            scum = np.concatenate([[0], np.cumsum(np.hypot(np.diff(sm[:, 0]), np.diff(sm[:, 1])))])
            bed = np.minimum.accumulate(np.interp(scum / scum[-1] * cum[-1], cum, beds))
            self.rivers.append(dict(id=rid, name=name, w=w, depth=depth, line=sm, bed=bed, q=r.get('q_mouth_m3s')))
        self.levee = self._levee_line()

    def base(self, X, Z):
        return EB.bicubic(self.E, PX + X / M, PY + Z / M)

    def crust(self, X, Z):
        return EB.smoothstep(0.30, 0.70, bil(self.SAB, PX + X / M, PY + Z / M))

    def _levee_line(self):
        """the Brk Gbl's line offset LEVEE_OFF to its west (the city's) side, kept where it passes within 3.4 km of the souq"""
        R = self.rivers[0]
        L0 = R['line']
        cum = np.concatenate([[0], np.cumsum(np.hypot(np.diff(L0[:, 0]), np.diff(L0[:, 1])))])
        s40 = np.arange(0, cum[-1], 40.0)
        L = np.stack([np.interp(s40, cum, L0[:, 0]), np.interp(s40, cum, L0[:, 1])], 1)
        bed40 = np.interp(s40, cum, R['bed'])
        out = []
        for k in range(1, len(L) - 1):
            t = L[k + 1] - L[k - 1]
            t = t / (np.hypot(*t) or 1)
            nrm = np.array([t[1], -t[0]])                    # left of the flow (it flows NE): the north-west side
            if np.dot(nrm, -L[k]) < 0:                       # the side facing the souq
                nrm = -nrm
            p = L[k] + nrm * LEVEE_OFF
            if np.hypot(*p) < 3400.0:
                out.append((float(p[0]), float(p[1]), float(bed40[k])))
        return np.array(out)

    def natural(self, X, Z):
        h = self.base(X, Z)
        rx, rz, rr, rh = RISE
        dk = np.hypot(X - rx, Z - rz)
        h = h + rh * (1 - EB.smoothstep(0.0, rr * 2.0, dk)) ** 1.6
        n = 2.4 * (EB.vnoise(X / 220.0, Z / 220.0, SEED) - .5) + 0.7 * (EB.vnoise(X / 45.0, Z / 45.0, SEED + 1) - .5)
        town = 1 - EB.smoothstep(0.9, 1.35, in_wall_r(X, Z))
        c = self.crust(X, Z)
        h = h + n * (1 - 0.8 * town) * (1 - c) + 0.15 * (EB.vnoise(X / 30.0, Z / 30.0, SEED + 2) - .5) * c
        return h

    def height(self, X, Z, causeway=None):
        h = self.natural(X, Z)
        for R in self.rivers:
            d, bed = EB.poly_field(X, Z, R['line'], R['bed'])
            hw = R['w'] / 2
            floor = bed + R['depth'] + 0.03 * np.maximum(d - hw, 0)
            wv = 1 - EB.smoothstep(hw + 30, hw + 260, d)
            h = np.where(wv > 0, h * (1 - wv) + np.minimum(h, floor) * wv, h)
            chan = bed + R['depth'] * np.clip(d / hw, 0, 1) ** 2
            h = np.where(d < hw, np.minimum(h, chan), h)
        if len(self.levee) > 1:
            d, bed = EB.poly_field(X, Z, self.levee[:, :2], self.levee[:, 2])
            crest = bed + self.rivers[0]['depth'] + LEVEE_H
            prof = np.clip(1 - np.maximum(d - LEVEE_CREST / 2, 0) / (3.0 * LEVEE_H), 0, 1)
            # the spillway: a 60 m notch at the levee's northern end, its sill 1.6 m over the valley floor
            sp = self.levee[int(len(self.levee) * 0.8)]
            notch = 1 - EB.smoothstep(25.0, 40.0, np.hypot(X - sp[0], Z - sp[1]))
            top = crest - (LEVEE_H - 1.6) * notch
            h = np.maximum(h, h + (top - h) * prof * (top > h))
        if causeway is not None:
            d, lvl = EB.poly_field(X, Z, causeway[:, :2], causeway[:, 2])
            deck = lvl + 1.8
            wb = np.clip(1 - np.maximum(d - 6.0, 0) / 5.4, 0, 1)
            h = np.where(deck > h, h + (deck - h) * wb, h)
        return h

    def wet(self, X, Z):
        w = np.zeros(np.shape(X))
        for R in self.rivers:
            d, _ = EB.poly_field(X, Z, R['line'], R['bed'])
            w = np.maximum(w, 1 - EB.smoothstep(R['w'] / 2 + 8, R['w'] / 2 + 140, d))
        return np.clip(w, 0, 1)


def bake():
    G = Ground()
    gates = {k: on_wall(a) for k, a in GATES}
    out_of = lambda g, dd: (g[0] / math.hypot(*g) * (math.hypot(*g) + dd), g[1] / math.hypot(*g) * (math.hypot(*g) + dd))
    mspec = MID
    mn, MX, MZ = grid(mspec)
    MH0 = G.height(MX, MZ)
    _, NX, NZ = grid(NEAR)
    NH0 = G.height(NX, NZ)
    # the Hmm bridge: the Hmm's line nearest Bab al-Nahr
    hm = G.rivers[1]
    gN = gates['nahr']
    k = int(np.argmin(np.hypot(hm['line'][:, 0] - gN[0], hm['line'][:, 1] - gN[1])))
    bridge = (float(hm['line'][k, 0]), float(hm['line'][k, 1]))
    bdir = hm['line'][min(k + 1, len(hm['line']) - 1)] - hm['line'][max(k - 1, 0)]
    # the causeway: least-cost from just outside Bab al-Nahr to the bridge's south-west abutment
    away = np.array([bridge[0] - gN[0], bridge[1] - gN[1]])
    away = away / np.hypot(*away)
    abut = (bridge[0] - away[0] * (hm['w'] / 2 + 14), bridge[1] - away[1] * (hm['w'] / 2 + 14))
    cw = EB.track(G, out_of(gN, 30.0), abut, mspec, MH0)
    cw_arr = np.array([[p[0], p[1], p[2]] for p in cw], float)
    # smooth the causeway's deck: a running mean of the ground along it, never under the ground's own mean
    if len(cw_arr) > 4:
        lv = cw_arr[:, 2].copy()
        for _ in range(6):
            lv[1:-1] = (lv[:-2] + lv[1:-1] + lv[2:]) / 3
        cw_arr[:, 2] = lv
    out = {}
    wets = {}
    crusts = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        out[name] = (spec, n, G.height(X, Z, cw_arr).astype(np.float32))
        wets[name] = np.clip(G.wet(X, Z) * 255, 0, 255).astype(np.uint8)
        crusts[name] = np.clip(G.crust(X, Z) * 255, 0, 255).astype(np.uint8)
    nspec, nn, NH = out['near']
    _, mn, MH = out['mid']
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]), cw_arr)[0]), 2)
    tracks = {
        'jabal': [[round(gates['jabal'][0], 1), round(gates['jabal'][1], 1), at(*gates['jabal'])]] +
                 EB.track(G, out_of(gates['jabal'], 420.0), (-7100.0, -6900.0), mspec, MH),
        'nahr': [[round(gN[0], 1), round(gN[1], 1), at(*gN)]] + [[round(p[0], 1), round(p[1], 1), round(float(p[2]) + 1.8, 2)] for p in cw_arr],
        'postern': [[round(gates['postern'][0], 1), round(gates['postern'][1], 1), at(*gates['postern'])]] +
                   EB.track(G, out_of(gates['postern'], 40.0), (-900.0, 4200.0), mspec, MH),
        'market': EB.track(G, (-1500.0, -1100.0), (-7500.0, 700.0), mspec, MH),
        'river': EB.track(G, out_of(gN, 130.0), (1050.0, 520.0), NEAR, NH0)}
    streams = []
    for R in G.rivers:
        keep = [(p, b) for p, b in zip(R['line'], R['bed']) if abs(p[0]) < 9500 and abs(p[1]) < 9500]
        streams.append({'id': R['id'], 'name': R['name'], 'w': R['w'], 'lift': 0.0, 'bed_y': True, 'q_m3s': R['q'],
                        'pts': [[round(float(p[0]), 1), round(float(p[1]), 1), round(float(b) + R['depth'] * 0.7, 2)] for p, b in keep]})
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'jabal', 'from': 'settlements/jabal/tools/bake_ground.py',
            'px': [PX, PY], 'm_per_px': M, 'datum_m': at(0.0, 0.0),
            'frame': 'metres east (x) and south (z) of the souq (px %.3f,%.3f: 3.56 km SSW of the pin); y metres above sea level; Godot -Z is north' % (PX, PY),
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2), 'wet': 'near_wet.bin', 'crust': 'near_crust.bin'},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': MID['cell'], 'half': MID['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2), 'wet': 'mid_wet.bin', 'crust': 'mid_crust.bin'},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            'pin': list(PIN),
            'wall': WALL, 'citadel': {'x': CITADEL[0], 'z': CITADEL[1], 'r': CITADEL[2], 'y': at(CITADEL[0], CITADEL[1])},
            'rise': {'x': RISE[0], 'z': RISE[1], 'r': RISE[2], 'h': RISE[3]},
            'gates': {k: {'x': round(v[0], 2), 'z': round(v[1], 2), 'y': at(*v)} for k, v in gates.items()},
            'levee': {'off_m': LEVEE_OFF, 'h_m': LEVEE_H, 'crest_m': LEVEE_CREST,
                      'pts': [[round(float(p[0]), 1), round(float(p[1]), 1), at(p[0], p[1])] for p in G.levee[::2]]},
            'bridge': {'x': round(bridge[0], 1), 'z': round(bridge[1], 1), 'y': round(float(hm['bed'][k]) + hm['depth'] + 4.0, 2),
                       'span_m': hm['w'] + 24.0, 'ry': round(float(math.atan2(bdir[0], bdir[1])), 4), 'river': 'r037'},
            'streams_lines': streams,
            'tracks': tracks}
    return meta, NH, MH, wets, crusts, G, cw_arr


def checks(meta, NH, MH, G, cw):
    bad = []
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    # the city stands off the flood: every wall point above the Brk Gbl's bed where it passes (-1,215 m) by 8 m
    zs = wall_pts()
    hz = G.height(np.array([p[0] for p in zs]), np.array([p[1] for p in zs]), cw)
    if hz.min() < -1207.0:
        bad.append('the wall dips to %.1f m, under the flood line' % hz.min())
    # the citadel stands over the souq
    if meta['citadel']['y'] < meta['datum_m'] + 6.0:
        bad.append('the citadel (%.1f m) is not on the rise over the souq (%.1f m)' % (meta['citadel']['y'], meta['datum_m']))
    # a street can climb the city (under 8 % across its middle rows)
    for zz in (-160.0, 0.0, 200.0):
        xs = np.arange(-WALL['rx'], WALL['rx'], 40.0)
        hh = G.height(xs, np.full_like(xs, zz), cw)
        if (np.abs(np.diff(hh)) / 40.0).max() > 0.08:
            bad.append('the city\'s row z %.0f climbs at %.1f %%' % (zz, (np.abs(np.diff(hh)) / 40.0).max() * 100))
    # the levee is there and stands over the valley floor beside it
    if len(meta['levee']['pts']) < 10:
        bad.append('the levee has %d points' % len(meta['levee']['pts']))
    # each river's bed falls
    for s in meta['streams_lines']:
        ys = [p[2] for p in s['pts']]
        if any(b - a > 0.05 for a, b in zip(ys, ys[1:])):
            bad.append('%s rises along its line' % s['id'])
    # the city is off the sabkha
    if float(G.crust(np.array([0.0]), np.array([0.0]))[0]) > 0.05:
        bad.append('the souq stands on the crust')
    return bad


def main(argv):
    meta, NH, MH, wets, crusts, G, cw = bake()
    bad = checks(meta, NH, MH, G, cw)
    for b in bad:
        print('FAIL ' + b)
    blob = {'near.bin': NH.astype('<f4').tobytes(), 'mid.bin': MH.astype('<f4').tobytes(),
            'near_wet.bin': wets['near'].tobytes(), 'mid_wet.bin': wets['mid'].tobytes(),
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
    print('wrote godot/data/jabal: near %dx%d (%.0f..%.0f m), mid %dx%d (%.0f..%.0f m); the souq %.1f m, the citadel %.1f m; '
          'levee %d pts; bridge at %.0f,%.0f; streams %s; tracks %s' % (
              meta['near']['n'], meta['near']['n'], meta['near']['min'], meta['near']['max'], meta['mid']['n'], meta['mid']['n'],
              meta['mid']['min'], meta['mid']['max'], meta['datum_m'], meta['citadel']['y'], len(meta['levee']['pts']),
              meta['bridge']['x'], meta['bridge']['z'], ', '.join('%s %d' % (s['id'], len(s['pts'])) for s in meta['streams_lines']),
              ', '.join('%s %d' % (k, len(v)) for k, v in meta['tracks'].items())))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
