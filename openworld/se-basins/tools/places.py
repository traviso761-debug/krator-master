"""THE SE BASINS' PLACES in the drawn world (1:20): Kyrene's fallen pieces and every planned settlement, carried from the scale
model's px to the drawn frame by the drawn world's own map (world_map, the bake's W.forward), so they stand where the bake
draws the ground they were planned on.

    python openworld/se-basins/tools/places.py            writes godot/se_basins/places.json
    python openworld/se-basins/tools/places.py --check    the checks, each with its negative

Writes, all in the drawn sphere frame (metres east and south of px 960,1540; the scene adds the region's own offset):
  - kyrene: each piece of godot/kyrene_fall/fall.json at its drawn point, with the drawn direction of the slide there
    (the map turns the model's 37 degrees a little) and its own size, which stays TRUE (the owner, 2026-12-23);
  - settlements: openworld/se-basins/settlements.json at their drawn points;
  - trail_map: a lattice over the track, drawn -> model px, so the trail (kyrene_fall/kf_trail.gd, which works in model px)
    can be asked what lies at any drawn point. The trail's density is per km2 of ground as it is walked, so a drawn km2
    takes the density of the real place under it: the field looks as thick, the 963 km track is 48 km long.
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_se_drawn as SB              # noqa: E402  (bake_drawn_ground reads --box= at import)
sys.argv = _argv

FALL = os.path.join(ROOT, 'godot', 'kyrene_fall', 'fall.json')
SETTS = os.path.join(ROOT, 'openworld', 'se-basins', 'settlements.json')
OUT = os.path.join(ROOT, 'godot', 'se_basins', 'places.json')
TRACK = (0.5980, -0.8015)               # kf_sites.gd TRACK: the slide, model px
LAT = 1000.0                            # drawn metres between the trail lattice's points


def fwd(W, px, py):
    x, z = SB.px_to_real(np.atleast_1d(px), np.atleast_1d(py))
    d = W.forward(x, z)
    return np.asarray(d[0], float), np.asarray(d[1], float)


def drawn_dir(W, px, py, dx, dy):
    a = fwd(W, px, py)
    b = fwd(W, px + dx * 0.5, py + dy * 0.5)
    v = np.array([b[0][0] - a[0][0], b[1][0] - a[1][0]])
    return v / np.linalg.norm(v)


def build():
    W = SB.BC.world(SB.K)
    fall = json.load(open(FALL, encoding='utf-8'))
    out = {'format': 'krator-se-places', 'version': 1, 'from': 'openworld/se-basins/tools/places.py',
           'frame': 'drawn sphere metres (region.sphere_to_scene carries them to the scene)', 'kyrene': {}, 'settlements': {}}
    for sid, s in fall['sites'].items():
        x, z = fwd(W, s['px'][0], s['px'][1])
        t = drawn_dir(W, s['px'][0], s['px'][1], TRACK[0], TRACK[1])
        out['kyrene'][sid] = {'px': s['px'], 'drawn': [round(float(x[0]), 1), round(float(z[0]), 1)],
                              'track': [round(float(t[0]), 4), round(float(t[1]), 4)], 'size_m': s.get('size_m', 0), 'what': s.get('what', '')}
    S = json.load(open(SETTS, encoding='utf-8'))['settlements']
    for sid, s in S.items():
        x, z = fwd(W, s['px'][0], s['px'][1])
        d = {'name': s['name'], 'kind': s['kind'], 'people': s['people'], 'px': s['px'],
             'drawn': [round(float(x[0]) + 1000.0 * s.get('offset_km', [0, 0])[0], 1),
                       round(float(z[0]) + 1000.0 * s.get('offset_km', [0, 0])[1], 1)]}
        for k, p in s.get('also', {}).items():
            ax, az = fwd(W, p[0], p[1])
            d.setdefault('also', {})[k] = [round(float(ax[0]), 1), round(float(az[0]), 1)]
        out['settlements'][sid] = d
    # the trail's tower-sized pieces (placed one by one in the model), at their drawn points: [x, z, metres across]
    T = np.array(fall['trail']['towers'], float)
    tx, tz = fwd(W, T[:, 0], T[:, 1])
    out['towers'] = [[round(float(a), 1), round(float(b), 1), float(d)] for a, b, d in zip(tx, tz, T[:, 2])]
    # the trail lattice: the track's px box with a margin, in drawn metres, each point's model px
    pts = [s['px'] for s in fall['sites'].values()]
    p0 = np.min(pts, 0) - 30.0
    p1 = np.max(pts, 0) + 30.0
    cx, cz = fwd(W, np.array([p0[0], p1[0], p0[0], p1[0]]), np.array([p0[1], p0[1], p1[1], p1[1]]))
    u0, u1 = math.floor(cx.min() / LAT) * LAT, math.ceil(cx.max() / LAT) * LAT
    v0, v1 = math.floor(cz.min() / LAT) * LAT, math.ceil(cz.max() / LAT) * LAT
    nu, nv = int(round((u1 - u0) / LAT)) + 1, int(round((v1 - v0) / LAT)) + 1
    U, V = np.meshgrid(u0 + LAT * np.arange(nu), v0 + LAT * np.arange(nv))
    rx, rz = W.inverse(U.ravel(), V.ravel())
    rx, rz = np.asarray(rx, float), np.asarray(rz, float)
    ox, oy = SB.XG.ORIGIN_PX
    px = rx / SB.XG.M + ox
    py = rz / SB.XG.M + oy
    out['trail_map'] = {'u0': u0, 'v0': v0, 'step': LAT, 'nu': nu, 'nv': nv,
                        'px': [round(float(a), 3) for a in px], 'py': [round(float(b), 3) for b in py]}
    return W, out


def check(W, out):
    good = True

    def report(ok, what, detail=''):
        print(('  ok   ' if ok else '  FAIL ') + what + ('  (' + detail + ')' if detail else ''))
        return ok
    # the lattice reads back: a site's drawn point, through the lattice, is its px again
    tm = out['trail_map']
    worst = 0.0
    for s in out['kyrene'].values():
        fu = (s['drawn'][0] - tm['u0']) / tm['step']
        fv = (s['drawn'][1] - tm['v0']) / tm['step']
        i, j = int(fu), int(fv)
        a, b = fu - i, fv - j

        def at(arr, ii, jj):
            return arr[jj * tm['nu'] + ii]
        q = []
        for arr in (tm['px'], tm['py']):
            q.append((1 - a) * (1 - b) * at(arr, i, j) + a * (1 - b) * at(arr, i + 1, j) + (1 - a) * b * at(arr, i, j + 1) + a * b * at(arr, i + 1, j + 1))
        worst = max(worst, math.hypot(q[0] - s['px'][0], q[1] - s['px'][1]))
    good &= report(worst < 0.15, 'the trail lattice carries a drawn point back to its px', 'worst %.3f px' % worst)
    # its negative: a lattice off by one cell does not
    s = out['kyrene']['kf-wreck']
    i = int((s['drawn'][0] - tm['u0']) / tm['step']) + 3
    j = int((s['drawn'][1] - tm['v0']) / tm['step'])
    k = j * tm['nu'] + i
    off = math.hypot(tm['px'][k] - s['px'][0], tm['py'][k] - s['px'][1])
    good &= report(off > 0.5, 'negative: three cells over reads another place', '%.2f px' % off)
    # the drawn world is 1:20 here: the wreck to Darling, 963 km of track scaled
    a, b = out['kyrene']['kf-wreck']['drawn'], out['kyrene']['kf-darling']['drawn']
    dd = math.hypot(a[0] - b[0], a[1] - b[1])
    pp = math.hypot(1752 - 1582, 1104 - 1341) * 2000.0 / SB.K
    good &= report(abs(dd - pp) / pp < 0.15, 'the drawn distance wreck to Darling is about the model\'s at 1:20', '%.0f m drawn, %.0f m at 1:20' % (dd, pp))
    # every settlement inside the bake's tiles
    tl = json.load(open(os.path.join(SB.OUT, 'index.json'), encoding='utf-8'))['tile']
    have = {tuple(t) for t in tl['list']}
    miss = [k for k, s in out['settlements'].items() if (math.floor(s['drawn'][0] / SB.TILE), math.floor(s['drawn'][1] / SB.TILE)) not in have]
    good &= report(not miss, 'every settlement on a baked tile', ', '.join(miss) or '%d settlements' % len(out['settlements']))
    return 0 if good else 1


def main(argv):
    W, out = build()
    if '--check' in argv:
        return check(W, out)
    json.dump(out, open(OUT, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=None, separators=(',', ':'))
    print('wrote %s: %d pieces, %d settlements, trail lattice %d x %d' % (os.path.relpath(OUT, ROOT).replace(os.sep, '/'),
          len(out['kyrene']), len(out['settlements']), out['trail_map']['nu'], out['trail_map']['nv']))
    return check(W, out)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
