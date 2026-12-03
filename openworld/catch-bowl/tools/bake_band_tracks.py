#!/usr/bin/env python3
"""The Bowl's bands' tracks between their range sites (openworld/catch-bowl/PLAN-BANDS.md, stage B0).

    python openworld/catch-bowl/tools/bake_band_tracks.py            # write godot/data/catch-bowl/band-tracks.json
    python openworld/catch-bowl/tools/bake_band_tracks.py --check    # bake again and fail if the written file differs

Each band of BOWL_TUNE.nomads (core/region/data/bowl-tune.js: `at`, its winter ground; `summer`, its summer pasture) and
Jabal's market pitch: the least-cost way between them over the model's 2 km cells (site_survey.route: a caravan's track,
water barred, steep ground dear), its corners smoothed (Esper's Catmull-Rom), resampled every 250 m, with the model's
bicubic height at each point. Points are given in model px and in the region host's metres (godot/data/catch-bowl/
meta.json box_px: x = (px - box_px[0]) * 2000, z = (py - box_px[1]) * 2000); Godot sets the heights from its own ground.
Read-only on the model.
"""
import json, math, os, re, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import site_survey as SS  # noqa: E402
import bake_ground as EB  # noqa: E402  (Esper's: bicubic, catmull)

OUT = os.path.join(ROOT, 'godot', 'data', 'catch-bowl', 'band-tracks.json')
JABAL = (1225, 1149)
STEP_M = 250.0


def tune_bands():
    """the four bands' names, winter grounds and summer pastures, read from the tune's text (no node needed here)"""
    src = open(os.path.join(ROOT, 'core', 'region', 'data', 'bowl-tune.js'), encoding='utf-8').read()
    grab = lambda k: json.loads(re.search(r'\n ' + k + r':(\[\[.*?\]\])', src).group(1))
    names = json.loads(re.search(r"\n names:(\[.*?\])", src).group(1).replace("'", '"'))
    return [dict(i=i, name=n, winter=a, summer=s) for i, (n, a, s) in enumerate(zip(names, grab('at'), grab('summer')))]


def market_pitch(S):
    """the bands' pitch at Jabal: the gentlest dry cell within 3 px (6 km) of the town, not on it"""
    best, bd = None, 1e18
    for dy in range(-3, 4):
        for dx in range(-3, 4):
            x, y = JABAL[0] + dx, JABAL[1] + dy
            if (dx, dy) == (0, 0) or S['WHAS'][y, x]:
                continue
            c = S['SLOPE'][y, x] + 4.0 * math.hypot(dx, dy)
            if c < bd:
                best, bd = (x, y), c
    return best


def grazing_range(S, base, seed, n=4):
    """the band's grazing camps round a base: n sites 3.5-6 km out on gentle dry ground (slope under 60 m/km, no water,
    no sabkha), spread round the compass, chosen by an integer hash (no draw order); each with its rain (the forage the
    ground grows: B3) and its slope. The base itself is the first"""
    E, W, SL, RAIN = S['E'], S['WHAS'], S['SLOPE'], S['RAIN']
    sab = SABKHA[0]
    def hsh(a, b, c):
        h = (a * 73856093 ^ b * 19349663 ^ c * 83492791) & 0xffffffff
        h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
        return ((h ^ (h >> 16)) & 0xffff) / 65535.0
    def at(px, py):
        x0, y0 = int(round(px)), int(round(py))
        return dict(slope=round(float(SL[y0, x0]), 1), rain=round(float(RAIN[y0, x0]), 0), dry=not bool(W[y0, x0]), salt=bool(sab[y0, x0]))
    out = [dict(id='base', px=[float(base[0]), float(base[1])], **at(*base))]
    # the steepest a grazing camp may stand: 60 m/km on the fans; on the rim's summer pastures, whose 2 km cells average
    # 120-150 m/km, no steeper than the base itself (the camp stands on a bench the 2 km cell does not resolve)
    limit = max(60.0, out[0]['slope'] * 1.05)
    for k in range(n):
        best = None
        for t in range(24):
            a = 2 * math.pi * (k + 0.8 * hsh(seed, k, t)) / n
            r = (3.5 + 2.5 * hsh(seed, k, t + 100)) / 2.0           # km to px
            px, py = base[0] + r * math.cos(a), base[1] + r * math.sin(a)
            q = at(px, py)
            if q['dry'] and not q['salt'] and q['slope'] < limit:
                best = dict(id='g%d' % (k + 1), px=[round(px, 3), round(py, 3)], **q)
                break
        if best:
            out.append(best)
    return out


SABKHA = [None]


def water_point(S, px, py):
    """where a camp waters (B3): the near edge of the model's open water when a water cell lies within 3 km; else a
    well dug in the lowest ground within 1.2 km of the camp (the wadi bed, where the water table is nearest)"""
    W, E = S['WHAS'], S['E']
    x0, y0 = int(round(px)), int(round(py))
    best, bd = None, 1e9
    for dy in range(-2, 3):
        for dx in range(-2, 3):
            if W[y0 + dy, x0 + dx]:
                d = math.hypot(x0 + dx - px, y0 + dy - py)
                if d < bd:
                    best, bd = (x0 + dx, y0 + dy), d
    if best is not None and bd * 2.0 <= 3.0 + 1.0:
        f = max(0.0, bd - 0.5) / max(bd, 1e-6)
        return dict(kind='stream', px=[round(px + (best[0] - px) * f, 3), round(py + (best[1] - py) * f, 3)])
    low, lh = None, 1e9
    for r_km in (0.3, 0.6, 0.9, 1.2):
        for k in range(16):
            a = 2 * math.pi * k / 16
            qx, qy = px + r_km / 2.0 * math.cos(a), py + r_km / 2.0 * math.sin(a)
            h = float(EB.bicubic(E, np.array([qx]), np.array([qy]))[0])
            if h < lh - 0.5:
                low, lh = (qx, qy), h
    return dict(kind='well', px=[round(low[0], 3), round(low[1], 3)])


def smooth(path):
    """the 2 km cell path's corners rounded, then resampled every STEP_M metres"""
    pts = [(float(p[0]), float(p[1])) for p in path]
    if len(pts) < 3:
        sm = np.array(pts)
    else:
        sm = EB.catmull(pts, 8)
    seg = np.hypot(np.diff(sm[:, 0]), np.diff(sm[:, 1])) * 2000.0
    cum = np.concatenate([[0], np.cumsum(seg)])
    n = max(2, int(cum[-1] / STEP_M) + 1)
    t = np.linspace(0, cum[-1], n)
    return np.stack([np.interp(t, cum, sm[:, 0]), np.interp(t, cum, sm[:, 1])], 1), float(cum[-1])


def bake():
    S = SS.load()
    roads = SS.road_mask(S)
    meta = json.load(open(os.path.join(ROOT, 'godot', 'data', 'catch-bowl', 'meta.json'), encoding='utf-8'))
    bx, by = meta['box_px'][0], meta['box_px'][1]
    mk = market_pitch(S)
    SABKHA[0] = SS.sabkha(S, np.zeros(S['E'].shape, bool))
    out = {'format': 'krator-band-tracks', 'version': 1, 'from': 'openworld/catch-bowl/tools/bake_band_tracks.py',
           'frame': 'px: scale model pixels (2 km); x, z: the region host\'s metres (x = (px - %d) * 2000, z = (py - %d) * 2000)' % (bx, by),
           'box_px': [bx, by], 'market': {'px': list(mk), 'x': (mk[0] - bx) * 2000.0, 'z': (mk[1] - by) * 2000.0}, 'bands': []}
    for B in tune_bands():
        legs = {}
        for name, a, b in (('up', B['winter'], B['summer']), ('down', B['summer'], B['winter']),
                           ('to_market', B['winter'], mk), ('from_market', mk, B['winter'])):
            R = SS.route(S, tuple(a), tuple(b), roads)
            P, length = smooth(R['path'])
            h = EB.bicubic(S['E'], P[:, 0], P[:, 1])
            legs[name] = {'from': list(a), 'to': list(b), 'km': round(length / 1000.0, 1), 'climb_m': R['climb'], 'grade_p95': R['grade_p95'],
                          'pts': [[round(float(p[0]), 3), round(float(p[1]), 3), round((float(p[0]) - bx) * 2000.0, 1),
                                   round((float(p[1]) - by) * 2000.0, 1), round(float(hh), 1)] for p, hh in zip(P, h)]}
        site = lambda q: {'px': list(q), 'x': (q[0] - bx) * 2000.0, 'z': (q[1] - by) * 2000.0,
                          'h': round(float(EB.bicubic(S['E'], np.array([float(q[0])]), np.array([float(q[1])]))[0]), 1)}
        rng = {}
        for k, base in (('winter', B['winter']), ('summer', B['summer'])):
            rng[k] = []
            for g in grazing_range(S, base, 7919 * (B['i'] + 1) + (0 if k == 'winter' else 31)):
                g.update({'x': round((g['px'][0] - bx) * 2000.0, 1), 'z': round((g['px'][1] - by) * 2000.0, 1),
                          'h': round(float(EB.bicubic(S['E'], np.array([g['px'][0]]), np.array([g['px'][1]]))[0]), 1)})
                w = water_point(S, g['px'][0], g['px'][1])
                w.update({'x': round((w['px'][0] - bx) * 2000.0, 1), 'z': round((w['px'][1] - by) * 2000.0, 1)})
                w['m'] = round(math.hypot(w['x'] - g['x'], w['z'] - g['z']), 0)
                g['water'] = w
                rng[k].append(g)
        out['bands'].append({'i': B['i'], 'name': B['name'], 'winter': site(B['winter']), 'summer': site(B['summer']),
                             'market': site(mk), 'legs': legs, 'range': rng})
    return out


def checks(T):
    bad = []
    for B in T['bands']:
        for k, L in B['legs'].items():
            if L['km'] < 5 or L['km'] > 200:
                bad.append('%s %s: %.1f km' % (B['name'], k, L['km']))
            p0, p1 = L['pts'][0], L['pts'][-1]
            if math.hypot(p0[0] - L['from'][0], p0[1] - L['from'][1]) > 0.6 or math.hypot(p1[0] - L['to'][0], p1[1] - L['to'][1]) > 0.6:
                bad.append('%s %s: the track does not join its sites' % (B['name'], k))
    return bad


def main(argv):
    T = bake()
    bad = checks(T)
    for b in bad:
        print('FAIL ' + b)
    js = json.dumps(T, ensure_ascii=False, separators=(',', ':')) + '\n'
    if '--check' in argv:
        old = open(OUT, encoding='utf-8').read() if os.path.exists(OUT) else ''
        print('fresh' if old == js else 'STALE: godot/data/catch-bowl/band-tracks.json')
        sys.exit(0 if old == js and not bad else 1)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(js)
    for B in T['bands']:
        print('%-16s ' % B['name'] + '  '.join('%s %.1f km (+%d m)' % (k, L['km'], L['climb_m']) for k, L in B['legs'].items()))
    print('wrote godot/data/catch-bowl/band-tracks.json (%d KB); the market pitch at px %s' % (len(js) >> 10, T['market']['px']))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
