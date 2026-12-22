#!/usr/bin/env python3
"""W5's site ground ("Wadi Winda", a working name), baked once as data for the village's records (node) and Godot
(settlements/wadi-winda/PLAN.md section 4).

    python settlements/wadi-winda/tools/bake_ground.py            # write godot/data/wadi-winda/ground.json and the grids
    python settlements/wadi-winda/tools/bake_ground.py --check    # bake again and fail if the written files differ

THE SITE: the pin (sq11desertw5, px 1172,1042) stands 6 km off the Winda Riba and 280 m over it, so the bake picks the village's
well-head on the river's terrace (the plan, section 2): candidates every 400 m along the river within 9 km of the pin, 220 to
900 m off its line on either side; a candidate must stand 6 m or more over the bed (above the flood); the gentlest ground
over a 220 m radius wins, ties the nearer to the pin. The frame: metres east (x) and south (z) of that well-head; the pin's
offset is ground.json pin_m. Esper's grids and helpers (settlements/esper/tools/bake_ground.py, imported):
  near  4 m cells, +-2,400 m: the village, the river, its terrace, the gardens and the leat
  mid  32 m cells, +-9,600 m: the valley and the roads
What makes the ground: the model bicubic with seeded relief; THE RIVER (r267, the Winda Riba, 16 m, 0.9 m deep, 11 m3/s) along
its rivers.json line, smoothed, its bed forced to fall, its floodplain eased to the bed + 1.4 m within 30-200 m; THE TERRACE: the
village's ground and the gardens' eased onto a plane 220 m round the well-head (the village levels its own); THE LEAT: a
channel 2.4 m wide and 1 m deep from a weir 2.4 km upstream (lifting the river 2 m into it), banked 0.3 m over its water, along the terrace's foot at a fall of 1:1,000, to the gardens
(Esper's leat rule: it runs downhill every metre; the check holds it).
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey  # noqa: E402
import bake_ground as EB  # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'wadi-winda')
PIN = (1172.0, 1042.0)
M = 2000.0
NEAR = dict(cell=4.0, half=2400.0)
MID = dict(cell=32.0, half=9600.0)
SEED = 20261224
RIVER = dict(id='r267', name='Winda Riba', w=16.0, depth=0.9)
TERRACE = dict(r=220.0, feather=160.0)
LEAT = dict(w=2.4, depth=1.0, fall=0.001, weir=2.0)


def grid(spec):
    n = int(round(2 * spec['half'] / spec['cell'])) + 1
    a = -spec['half'] + np.arange(n) * spec['cell']
    X, Z = np.meshgrid(a, a)
    return n, X, Z


class Ground:
    def __init__(self):
        S = site_survey.load()
        self.E = S['E']
        r = {q['id']: q for q in json.load(open(os.path.join(site_survey.DATA, 'rivers.json'), encoding='utf-8'))}[RIVER['id']]
        self.q = r.get('q_mouth_m3s')
        self.raw = r
        self.px = None
        self._site()

    def _river_in(self, px):
        pts = [((p[0] - px[0]) * M, (p[1] - px[1]) * M) for p in self.raw['px']]
        sm = EB.catmull(pts, 10)
        cum = np.concatenate([[0], np.cumsum(np.hypot(np.diff([p[0] for p in pts]), np.diff([p[1] for p in pts])))])
        scum = np.concatenate([[0], np.cumsum(np.hypot(np.diff(sm[:, 0]), np.diff(sm[:, 1])))])
        bed = np.minimum.accumulate(np.interp(scum / scum[-1] * cum[-1], cum, self.raw['bed_m']))
        return sm, bed, scum

    def _site(self):
        """the well-head: the gentlest dry terrace ground near the river within 9 km of the pin (in the pin's frame)"""
        self.px = PIN
        line, bed, scum = self._river_in(PIN)
        best = None
        for s in np.arange(0, scum[-1], 400.0):
            k = int(np.searchsorted(scum, s))
            if k <= 0 or k >= len(line) - 1:
                continue
            p, t = line[k], line[k + 1] - line[k - 1]
            if np.hypot(*p) > 9000:
                continue
            t = t / (np.hypot(*t) or 1)
            nrm = np.array([t[1], -t[0]])
            for side in (-1, 1):
                for off in (220.0, 360.0, 520.0, 700.0, 900.0):
                    c = p + side * nrm * off
                    a = np.linspace(0, 2 * math.pi, 9)[:-1]
                    X = np.concatenate([[c[0]], c[0] + 220 * np.cos(a)])
                    Z = np.concatenate([[c[1]], c[1] + 220 * np.sin(a)])
                    h = EB.bicubic(self.E, PIN[0] + X / M, PIN[1] + Z / M)
                    if h[0] < bed[k] + 6.0:
                        continue
                    score = float(h.max() - h.min()) + np.hypot(*c) / 4000.0
                    if best is None or score < best[0]:
                        best = (score, c, float(h[0]))
        c = best[1]
        self.px = (PIN[0] + c[0] / M, PIN[1] + c[1] / M)
        self.pin_m = (-float(c[0]), -float(c[1]))
        self.line, self.bed, _ = self._river_in(self.px)
        self.datum = float(EB.bicubic(self.E, np.array([self.px[0]]), np.array([self.px[1]]))[0])
        # the leat: from the river's line upstream of the village (the point 2.4 km up from the nearest), along the terrace's
        # foot (the floodplain's edge on the village's side) to the gardens below the village
        d = np.hypot(self.line[:, 0], self.line[:, 1])
        kn = int(np.argmin(d))
        cum = np.concatenate([[0], np.cumsum(np.hypot(np.diff(self.line[:, 0]), np.diff(self.line[:, 1])))])
        ku = int(np.searchsorted(cum, max(0.0, cum[kn] - 2400.0)))
        ta, tb = self.line[min(kn + 1, len(self.line) - 1)] - self.line[max(kn - 1, 0)], -self.line[kn]
        side = float(np.sign(ta[0] * tb[1] - ta[1] * tb[0])) or 1.0
        pts, y = [], float(self.bed[ku]) + RIVER['depth'] + LEAT['weir']
        prev = None
        for k in range(ku, kn + 1):
            t = self.line[min(k + 1, len(self.line) - 1)] - self.line[max(k - 1, 0)]
            t = t / (np.hypot(*t) or 1)
            nrm = np.array([-t[1], t[0]]) * side
            frac = (k - ku) / max(1, kn - ku)
            p = self.line[k] + nrm * (14.0 + 120.0 * frac)
            if prev is not None:
                y -= LEAT['fall'] * float(np.hypot(*(p - prev)))
            pts.append((float(p[0]), float(p[1]), y))
            prev = p
        self.leat = np.array(pts)

    def base(self, X, Z):
        return EB.bicubic(self.E, self.px[0] + X / M, self.px[1] + Z / M)

    def height(self, X, Z):
        D = self.datum
        h = self.base(X, Z) + 2.0 * (EB.vnoise(X / 230.0, Z / 230.0, SEED) - .5) + 0.6 * (EB.vnoise(X / 45.0, Z / 45.0, SEED + 1) - .5)
        dr = np.hypot(X, Z)
        w = 1 - EB.smoothstep(TERRACE['r'], TERRACE['r'] + TERRACE['feather'], dr)
        h = h * (1 - w) + (D + 0.3 * (EB.vnoise(X / 60.0, Z / 60.0, SEED + 2) - .5)) * w
        d, bed = EB.poly_field(X, Z, self.line, self.bed)
        hw = RIVER['w'] / 2
        floor = bed + RIVER['depth'] + 1.4 + 0.02 * np.maximum(d - hw, 0)
        wv = 1 - EB.smoothstep(hw + 30, hw + 200, d)
        h = np.where(wv > 0, h * (1 - wv) + np.minimum(h, floor) * wv, h)
        chan = bed + RIVER['depth'] * np.clip(d / hw, 0, 1) ** 2
        h = np.where(d < hw, np.minimum(h, chan), h)
        dl, ly = EB.poly_field(X, Z, self.leat[:, :2], self.leat[:, 2])
        lf = ly - LEAT['depth']
        hw2 = LEAT['w'] / 2
        # its banks: 0.3 m over the water for 2 m each side, falling 1:2 to the ground (built up where the ground is lower)
        bank = ly + 0.3 - np.maximum(dl - hw2 - 2.0, 0) * 0.5
        h = np.where((dl >= hw2) & (dl < hw2 + 8.0), np.maximum(h, bank), h)
        # its channel, cut (or built) to its floor
        h = np.where(dl < hw2, lf + (ly + 0.3 - lf) * np.clip((dl - hw2 + 0.6) / 0.6, 0, 1), h)
        return h

    def wet(self, X, Z):
        d, _ = EB.poly_field(X, Z, self.line, self.bed)
        dl, _ = EB.poly_field(X, Z, self.leat[:, :2], self.leat[:, 2])
        return np.clip(np.maximum(1 - EB.smoothstep(RIVER['w'] / 2 + 8, RIVER['w'] / 2 + 140, d), 1 - EB.smoothstep(4, 40, dl)), 0, 1)


def bake():
    G = Ground()
    _, MX, MZ = grid(MID)
    MH = G.height(MX, MZ)
    at = lambda x, z: round(float(G.height(np.array([float(x)]), np.array([float(z)]))[0]), 2)
    # the roads: up the valley (the river's upstream end) and down it, and to the pin's caravan track (toward the pin)
    lu, ld = G.line[0], G.line[-1]
    far = lambda p: (float(np.clip(p[0], -9000, 9000)), float(np.clip(p[1], -9000, 9000)))
    tracks = {'up': EB.track(G, (60.0, 0.0), far(lu), MID, MH), 'down': EB.track(G, (-60.0, 0.0), far(ld), MID, MH),
              'pin': EB.track(G, (0.0, 60.0), far(G.pin_m), MID, MH)}
    out = {}
    wets = {}
    for name, spec in (('near', NEAR), ('mid', MID)):
        n, X, Z = grid(spec)
        out[name] = (spec, n, G.height(X, Z).astype(np.float32))
        wets[name] = np.clip(G.wet(X, Z) * 255, 0, 255).astype(np.uint8)
    nspec, nn, NH = out['near']
    _, mn, MH = out['mid']
    keep = [(p, b) for p, b in zip(G.line, G.bed) if abs(p[0]) < 9500 and abs(p[1]) < 9500]
    streams = [{'id': RIVER['id'], 'name': RIVER['name'], 'w': RIVER['w'], 'lift': 0.0, 'bed_y': True, 'q_m3s': G.q,
                'pts': [[round(float(p[0]), 1), round(float(p[1]), 1), round(float(b) + RIVER['depth'] * 0.7, 2)] for p, b in keep]},
               {'id': 'leat', 'name': 'the leat', 'w': LEAT['w'], 'lift': 0.0, 'bed_y': True, 'q_m3s': 0.3,
                'pts': [[round(p[0], 1), round(p[1], 1), round(p[2] - LEAT['depth'] * 0.35, 3)] for p in G.leat.tolist()]}]
    meta = {'format': 'krator-esper-ground', 'version': 1, 'site': 'wadi-winda', 'from': 'settlements/wadi-winda/tools/bake_ground.py',
            'px': [round(G.px[0], 3), round(G.px[1], 3)], 'm_per_px': M, 'datum_m': round(G.datum, 2),
            'pin_px': list(PIN), 'pin_m': [round(G.pin_m[0], 1), round(G.pin_m[1], 1)],
            'frame': 'metres east (x) and south (z) of the village\'s well-head on the Winda Riba\'s terrace (px %.3f,%.3f); y metres above sea level; Godot -Z is north' % G.px,
            'near': {'file': 'near.bin', 'n': nn, 'cell': nspec['cell'], 'half': nspec['half'], 'dtype': 'float32le',
                     'min': round(float(NH.min()), 2), 'max': round(float(NH.max()), 2), 'wet': 'near_wet.bin'},
            'mid': {'file': 'mid.bin', 'n': mn, 'cell': MID['cell'], 'half': MID['half'], 'dtype': 'float32le',
                    'min': round(float(MH.min()), 2), 'max': round(float(MH.max()), 2), 'wet': 'mid_wet.bin'},
            'far': {'file': 'res://data/catch-bowl/height.png', 'note': 'the region host\'s 2 km heights'},
            # the river and the leat under their own keys: Esper's ground draws a 'river' and a 'leat' as its own Bruk cedra and leat,
            # and W5's are drawn once, as streams_lines
            'terrace': TERRACE, 'winda': dict(RIVER, q_m3s=G.q), 'leat_line': dict(LEAT, pts=[[round(p[0], 1), round(p[1], 1), round(p[2], 3)] for p in G.leat.tolist()]),
            'flood_m': 3.0, 'streams_lines': streams, 'tracks': tracks}
    return meta, NH, MH, wets, G


def checks(meta, NH, MH, G):
    bad = []
    if not np.isfinite(NH).all() or not np.isfinite(MH).all():
        bad.append('non-finite heights')
    D = meta['datum_m']
    h = lambda x, z: float(G.height(np.array([float(x)]), np.array([float(z)]))[0])
    for p in [(0, 0), (150, 0), (-150, 0), (0, 150), (0, -150)]:
        if abs(h(*p) - D) > 0.8:
            bad.append('the terrace at %s is %.1f m off the datum' % (str(p), h(*p) - D))
    d, bed = EB.poly_field(np.array([0.0]), np.array([0.0]), G.line, G.bed)
    if D < float(bed[0]) + 6.0:
        bad.append('the well-head is %.1f m over the bed (under the flood)' % (D - float(bed[0])))
    ys = [p[2] for p in meta['leat_line']['pts']]
    if any(b - a > 1e-6 for a, b in zip(ys, ys[1:])):
        bad.append('the leat rises along its line')
    for s in meta['streams_lines'][:1]:
        ys = [p[2] for p in s['pts']]
        if any(b - a > 0.05 for a, b in zip(ys, ys[1:])):
            bad.append('the river rises along its line')
    return bad


def main(argv):
    meta, NH, MH, wets, G = bake()
    bad = checks(meta, NH, MH, G)
    for b in bad:
        print('FAIL ' + b)
    blob = {'near.bin': NH.astype('<f4').tobytes(), 'mid.bin': MH.astype('<f4').tobytes(),
            'near_wet.bin': wets['near'].tobytes(), 'mid_wet.bin': wets['mid'].tobytes(),
            'ground.json': (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')}
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale or bad else 0)
    os.makedirs(OUT, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    print('wrote godot/data/wadi-winda: px %.2f,%.2f (the pin %.0f,%.0f m off); datum %.1f m; near %.0f..%.0f; leat %d pts %.2f..%.2f m; tracks %s' % (
        meta['px'][0], meta['px'][1], meta['pin_m'][0], meta['pin_m'][1], meta['datum_m'], meta['near']['min'], meta['near']['max'],
        len(meta['leat_line']['pts']), meta['leat_line']['pts'][0][2], meta['leat_line']['pts'][-1][2], ', '.join('%s %d' % (k, len(v)) for k, v in meta['tracks'].items())))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
