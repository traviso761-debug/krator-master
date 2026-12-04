"""THE COMPRESSED WORLD'S MAP (X1-C step 1; the owner's pick of 2026-12-04: the 1:30 world, Abora's 1:4 lens, k30L95k4).
hscale.World built from the town table: every place a footprint held 1:1, the overland between at 1:30, Mount Abora's lens.
Erehwon's centre is drawn where it really is; drawn metres are in the sphere's frame (x east, z south of px 960,1540).

    python openworld/xanadu-sphere/tools/world_map.py            the table: each place's drawn x, z and its nearest drawn gaps
    python openworld/xanadu-sphere/tools/world_map.py --check    the checks, each with its negative

THE FOOTPRINTS (real metres, held 1:1). Erehwon's 2,400 m is its near bake and the fort's 400 m and a lake town's 500 m the
strip's (bake_strip.py R_ER, R_FORT, R_LAKE_TOWN). The other kinds are PROVISIONAL, sized to the built ground of a place of
that kind until 02 gives each town's own: FOOT_R_BY_KIND, and FOOT_R for a named place.
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
import hscale as HS          # noqa: E402

TOWNS_JSON = os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere', 'towns.json')
K = 30.0                                 # the world's factor (k30: the Sim master's travel.compress, the owner's pace)
ANCHOR = 's57bkv9741'                    # Erehwon
ABORA = np.array([(840.0 - 960.0) * 2000.0, (1498.0 - 1540.0) * 2000.0])
# the adopted lens set k30L95k4 (bake_strip.py LENSES; the owner, 2026-12-04)
LENSES = [{'id': 'lens.abora', 'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 4.0, 'ver': 'd', 'bw': 1600.0}]
FOOT_R_BY_KIND = {'city': 1500.0, 'arcology': 1500.0, 'town': 800.0, 'lake-town': 500.0, 'village': 300.0,
                  'monastery': 400.0, 'fort': 400.0, 'outpost': 200.0}
FOOT_R = {'s57bkv9741': 2400.0}          # Erehwon: its near bake (the strip's R_ER)


def load_towns():
    return json.load(open(TOWNS_JSON, encoding='utf-8'))['towns']


def centres(towns, scale=1.0, only=None):
    out = []
    for t in towns:
        if only is not None and t['id'] not in only:
            continue
        r = FOOT_R.get(t['id'], FOOT_R_BY_KIND.get(t['kind'], 500.0)) * scale
        out.append({'id': t['id'], 'name': t['name'], 'X': (t['x'], t['z']), 'r': r})
    return out


def build(towns=None, k=K, lenses=LENSES, freeze=True, scale=1.0, only=None):
    towns = load_towns() if towns is None else towns
    return HS.World(centres(towns, scale, only), lenses, k, ANCHOR, freeze=freeze)


def drawn_table(W):
    rows = []
    for c in W.cent:
        d = W.forward(c['X'][0:1], c['X'][1:2])[:, 0]
        rows.append({'id': c['id'], 'x': float(d[0]), 'z': float(d[1]), 'r': c['r'] if not c['lens'] else c['R'] / c['kin']})
    return rows


# ---------------------------------------------------------------------------------------------------------------- the checks

RESULTS = []


def report(ok, name, detail=''):
    RESULTS.append(ok)
    print('%s  %s  %s' % ('PASS' if ok else 'FAIL', name, detail))


def ring_points(c, fracs=(0.0, 0.3, 0.6, 0.9, 0.98), n=12):
    pts = []
    for f in fracs:
        for i in range(n if f > 0 else 1):
            a = 2.0 * math.pi * i / n
            pts.append((c['X'][0] + f * c['core'] * math.cos(a), c['X'][1] + f * c['core'] * math.sin(a)))
    return np.array(pts)


def core_error(W, c, scale):
    """worst error of every drawn distance between points of a core against its real distance x scale (1 a footprint,
    1/k_L a lens)"""
    P = ring_points(c)
    D = W.forward(P[:, 0], P[:, 1]).T
    rd = np.hypot(*(P[:, None, :] - P[None, :, :]).transpose(2, 0, 1)) * scale
    dd = np.hypot(*(D[:, None, :] - D[None, :, :]).transpose(2, 0, 1))
    return float(np.max(np.abs(dd - rd)))


def min_det(W, xs, zs, chunk=200000):
    xs, zs = xs.ravel(), zs.ravel()
    worst, at = np.inf, None
    for i in range(0, xs.size, chunk):
        a, b, c, d = W.jacobian(xs[i:i + chunk], zs[i:i + chunk])
        det = a * d - b * c
        j = int(np.argmin(det))
        if det[j] < worst:
            worst, at = float(det[j]), (float(xs[i + j]), float(zs[i + j]))
    return worst, at


def fold_grids(W, towns):
    """a 1 km grid over the table's extent and 30 km past it, and a 50 m grid over each centre's core and band"""
    xs = [c['X'][0] for c in W.cent]
    zs = [c['X'][1] for c in W.cent]
    gx, gz = np.meshgrid(np.arange(min(xs) - 30000, max(xs) + 30000, 1000.0), np.arange(min(zs) - 30000, max(zs) + 30000, 1000.0))
    grids = [(gx, gz)]
    for c in W.cent:
        reach = float(HS.h_lens(c['r'] + c['bw'], c['r'], c['kin'], W.k, c['bw'])) + 500.0
        s = 50.0 if reach < 16000 else 100.0
        ax = np.arange(-reach, reach, s)
        lx, lz = np.meshgrid(c['X'][0] + ax, c['X'][1] + ax)
        grids.append((lx, lz))
    return grids


def check():
    towns = load_towns()
    W = build(towns)
    print('the world: %d places and %d lens at 1:%g, anchored on Erehwon' % (len(W.cent) - len(LENSES), len(LENSES), K))

    # 1. the strip's map: Erehwon and Abora's lens alone are drawn as bake_strip's k30L95k4 (Lensed), to round-off
    S = build(towns, only={ANCHOR})
    er = S.cent[0]
    L = HS.Lensed(er['X'], er['r'], ABORA, K, [dict(LENSES[0], X=ABORA)], bw=HS.BLEND)
    rng = np.random.default_rng(7)
    P = er['X'] + rng.uniform(-40000, 40000, (400, 2))
    a = S.forward(P[:, 0], P[:, 1]).T
    s, t = L.forward(P[:, 0], P[:, 1])
    b = np.stack([s, t], 1)
    da = np.hypot(*(a[:, None] - a[None]).transpose(2, 0, 1))
    db = np.hypot(*(b[:, None] - b[None]).transpose(2, 0, 1))
    err = float(np.max(np.abs(da - db)))
    report(err < 0.05, 'Erehwon and Abora alone are drawn as the strip\'s adopted map (Lensed k30L95k4)', '(worst distance error %.4f m over 400 points)' % err)
    S2 = HS.World([dict(id=ANCHOR, X=er['X'], r=er['r'])], [dict(LENSES[0], k=7.0)], K, ANCHOR)
    a2 = S2.forward(P[:, 0], P[:, 1]).T
    err2 = float(np.max(np.abs(np.hypot(*(a2[:, None] - a2[None]).transpose(2, 0, 1)) - db)))
    report(err2 > 50.0, 'negative: the 1:7 lens (k30L95) is not drawn as k30L95k4 (the check catches it)', '(%.0f m)' % err2)

    # 2. every footprint is drawn 1:1 and the lens at exactly 1:4
    worst, wname = 0.0, ''
    for c in W.cent:
        e = core_error(W, c, 1.0 / c['kin'])
        if e > worst:
            worst, wname = e, c['id']
    report(worst < 0.05, 'every footprint drawn 1:1 and Abora\'s lens 1:4, across its core', '(worst %.4f m, %s)' % (worst, wname))
    N = build(towns, freeze=False)
    worst_n = max(core_error(N, c, 1.0 / c['kin']) for c in N.cent)
    report(worst_n > 5.0, 'negative: without the freeze the others\' pushes bend the cores (the check catches it)', '(worst %.0f m)' % worst_n)

    # 3. no fold anywhere: det J > 0 over the extent and over every centre's band
    det, at = np.inf, None
    for gx, gz in fold_grids(W, towns):
        d, p = min_det(W, gx, gz)
        if d < det:
            det, at = d, p
    report(det > 0.0, 'no fold: the Jacobian\'s determinant stays positive over the extent and every band', '(min %.3e at %s; 1/k^2 = %.3e)' % (det, at, 1.0 / K ** 2))
    B = build(towns)
    c = B.cent[0]
    real_term = B._term

    def flipped(g, x, z, _c=c):
        tx, tz = real_term(g, x, z)
        return (-tx, -tz) if g is _c else (tx, tz)
    B._term = flipped
    dn, _ = min_det(B, *fold_grids(B, towns)[1])
    report(dn < 0.0, 'negative: Erehwon\'s term reversed folds the map (the check catches it)', '(min det %.3e)' % dn)

    # 4. the footprints stay apart when drawn: drawn centre distance >= the two footprints (and the lens's drawn core)
    T = drawn_table(W)

    def nearest_gap(T):
        worst_gap, pair = np.inf, None
        for i in range(len(T)):
            for j in range(i + 1, len(T)):
                g = math.hypot(T[i]['x'] - T[j]['x'], T[i]['z'] - T[j]['z']) - T[i]['r'] - T[j]['r']
                if g < worst_gap:
                    worst_gap, pair = g, (T[i]['id'], T[j]['id'])
        return worst_gap, pair
    worst_gap, pair = nearest_gap(T)
    report(worst_gap > 0.0, 'no two footprints overlap when drawn', '(the nearest drawn gap %.0f m, %s)' % (worst_gap, pair))
    # the negative: the same footprints placed by the plain 1:k map (no room made for them) overlap on the lake shore
    Tn = [dict(r, x=W.X0[0] + (c['X'][0] - W.X0[0]) / K, z=W.X0[1] + (c['X'][1] - W.X0[1]) / K) for r, c in zip(T, W.cent)]
    gn, pn = nearest_gap(Tn)
    report(gn < 0.0, 'negative: placed by the plain 1:%g map, the footprints overlap (the check catches it)' % K, '(%.0f m, %s)' % (gn, pn))

    # 5. drawn -> real -> drawn: the inverse lands back on the drawn point
    U = W.forward(P[:, 0], P[:, 1])
    x, z = W.inverse(U[0], U[1])
    back = float(np.max(np.hypot(x - P[:, 0], z - P[:, 1])))
    report(back < 0.01 and W.residual < 1e-3, 'the inverse map lands on the real point', '(worst %.5f m real, residual %.1e m drawn)' % (back, W.residual))
    x1, z1 = W.inverse(U[0], U[1], iters=1)
    back1 = float(np.max(np.hypot(x1 - P[:, 0], z1 - P[:, 1])))
    report(back1 > 1.0, 'negative: one Newton step does not (the check catches it)', '(%.0f m)' % back1)

    # 6. the far gaps are compressed about k: Erehwon to each place over 40 km
    ratios = []
    byid = {t['id']: t for t in T}
    for t in towns:
        D = math.hypot(t['x'] - byid[ANCHOR]['x'] if False else t['x'] - W.cent[0]['X'][0], t['z'] - W.cent[0]['X'][1])
        if D > 40000.0:
            d = byid[t['id']]
            ratios.append(D / math.hypot(d['x'] - W.cent[0]['X'][0], d['z'] - W.cent[0]['X'][1]))
    lo, hi = min(ratios), max(ratios)
    report(lo > 0.6 * K and hi < 1.05 * K, 'the overland is drawn near 1:%g (Erehwon to every place over 40 km)' % K, '(real / drawn %.1f to %.1f over %d places)' % (lo, hi, len(ratios)))
    print('world_map --check: %s' % ('all pass' if all(RESULTS) else '%d failed' % RESULTS.count(False)))
    return all(RESULTS)


def main():
    if '--check' in sys.argv:
        sys.exit(0 if check() else 1)
    towns = load_towns()
    W = build(towns)
    T = drawn_table(W)
    names = {t['id']: t['name'] for t in towns}
    names['lens.abora'] = 'Abora (lens)'
    real = {c['id']: c['X'] for c in W.cent}
    for r in T:
        X = real[r['id']]
        near = sorted((math.hypot(r['x'] - o['x'], r['z'] - o['z']) - r['r'] - o['r'], names[o['id']]) for o in T if o is not r)[0]
        print('%-14s %-16s real %9.0f %9.0f  drawn %9.0f %9.0f  r %5.0f  nearest drawn gap %6.0f m (%s)' % (
            r['id'], names[r['id']], X[0], X[1], r['x'], r['z'], r['r'], near[0], near[1]))


if __name__ == '__main__':
    main()
