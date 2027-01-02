"""THE COMPRESSED WORLD'S MAP (X1-C step 1; the owner's pick of 2026-12-04: the 1:30 world, Abora's 1:4 lens, k30L95k4).
hscale.World over the town table: the land at 1:K, Mount Abora's lens, and any place HELD at 1:1 as a footprint.
Erehwon's centre is drawn where it really is; drawn metres are in the sphere's frame (x east, z south of px 960,1540).

    python openworld/xanadu-sphere/tools/world_map.py            the table: each place's drawn x, z and its nearest drawn gaps
    python openworld/xanadu-sphere/tools/world_map.py --check    the checks, each with its negative

NO HELD TOWNS (the owner, 2026-12-04, after the 39-footprint world drew the overland at 1:1.7-1:7: "Qiblai and Gihon can
probably go on the shrunk terrain. Erewhon hasn't been rebuilt properly yet and might be able to go on shrunk terrain too.
I think the only city that's truly unshrinkable is Voth"). Every Xanadu place is built on the shrunk ground, continuous with
it (towns continuous with the open world, as in Kenshi), so HELD is empty and the land is a pure 1:K with Abora's lens. The
held-footprint machinery stays for a place like Voth (HELD, FOOT_R); the checks prove it on the 39-place world too.
K is tuned on the walk (bake_corridor.py: Erehwon to Theodiga about 20 min, Theodiga to Qiblai about 15, at 6 m/s).

THE FOOTPRINTS, for a held place (real metres, 1:1). Erehwon's 2,400 m is its near bake and the fort's 400 m and a lake
town's 500 m the strip's (bake_strip.py R_ER, R_FORT, R_LAKE_TOWN); the other kinds are provisional (FOOT_R_BY_KIND).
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
K = 20.0                                 # the world's factor: 1:20 (the owner, 2026-12-08, on the k20 and k30 shots side by side:
                                         # "let's do things in 1:20"; it was 30, the Sim master's travel.compress, whose pace band
                                         # core/simulation/params/test-params.js still holds at 30: re-picked there, not here)
ANCHOR = 's57bkv9741'                    # Erehwon
ABORA = np.array([(840.0 - 960.0) * 2000.0, (1498.0 - 1540.0) * 2000.0])
# the adopted lens set k30L95k4 (bake_strip.py LENSES; the owner, 2026-12-04)
LENSES = [{'id': 'lens.abora', 'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 4.0, 'ver': 'd', 'bw': 1600.0}]
# 1:12 side-by-side world (the owner, 2027-01-01): Abora's size & distance from Erehwon kept, Theodiga's environs (Lake Theodiga,
# dam, shelf, town & villages) kept at 1:20, and Strongbow + Great Cataract scarp kept at 1:20 anchored to Lake Qiblai (-1,685 m)
THEODIGA_ENV = np.array([-103600.0, -22800.0])
STRONGBOW_SCARP = np.array([82500.0, 116000.0])
LAKE_QIBLAI_REAL = -1685.0
LENSES_K12 = [
    {'id': 'lens.abora', 'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 4.0, 'ver': 'd', 'bw': 1447.8},
    {'id': 'lens.theodiga', 'name': 'Theodiga Environs', 'X': THEODIGA_ENV, 'R': 44000.0, 'k': 20.0, 'ver': 'c', 'bw': 1000.0, 'hbw': 24000.0},
    {'id': 'lens.strongbow', 'name': 'Strongbow Scarp', 'X': STRONGBOW_SCARP, 'R': 17000.0, 'k': 20.0, 'ver': 'c', 'bw': 600.0, 'hbw': 36000.0, 'base': LAKE_QIBLAI_REAL},
]
FOOT_R_BY_KIND = {'city': 1500.0, 'arcology': 1500.0, 'town': 800.0, 'lake-town': 500.0, 'village': 300.0,
                  'monastery': 400.0, 'fort': 400.0, 'outpost': 200.0}
FOOT_R = {'s57bkv9741': 2400.0}          # Erehwon: its near bake (the strip's R_ER)
HELD = set()                             # the places held 1:1 (none in Xanadu: see the docstring)


def lenses_for_k(k):
    return LENSES_K12 if abs(float(k) - 12.0) < 1e-6 else LENSES


def load_towns():
    return json.load(open(TOWNS_JSON, encoding='utf-8'))['towns']


def anchor_point(towns):
    t = next(t for t in towns if t['id'] == ANCHOR)
    return (t['x'], t['z'])


def centres(towns, scale=1.0, only=None):
    out = []
    for t in towns:
        if only is not None and t['id'] not in only:
            continue
        r = FOOT_R.get(t['id'], FOOT_R_BY_KIND.get(t['kind'], 500.0)) * scale
        out.append({'id': t['id'], 'name': t['name'], 'X': (t['x'], t['z']), 'r': r})
    return out


def build(towns=None, k=K, lenses=None, freeze=True, scale=1.0, only=HELD):
    """the world; ONLY the held places (default HELD; None holds every place: the machinery's test world)"""
    towns = load_towns() if towns is None else towns
    anc = anchor_point(towns)
    if lenses is None:
        raw = lenses_for_k(k)
        if abs(float(k) - 12.0) < 1e-6 and freeze:
            ref_w = HS.World([], LENSES, K, anc, freeze=True)
            lenses = [dict(lm, match_world=ref_w, snap_cell=16.0) if lm['id'] in ('lens.theodiga', 'lens.strongbow') else dict(lm)
                      for lm in raw]
        else:
            lenses = raw
    return HS.World(centres(towns, scale, only), lenses, k, anc, freeze=freeze)


def place_table(W, towns):
    """every place's drawn position (held or not)"""
    P = np.array([[t['x'], t['z']] for t in towns])
    D = W.forward(P[:, 0], P[:, 1])
    return [{'id': t['id'], 'x': float(D[0, i]), 'z': float(D[1, i])} for i, t in enumerate(towns)]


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
    xs = [t['x'] for t in towns]
    zs = [t['z'] for t in towns]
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
    A = build(towns)                     # the adopted world: no held place
    W = build(towns, only=None)          # the machinery's test world: all 39 places held
    print('the adopted world: %d held places, %d lens, 1:%g, anchored on Erehwon; the machinery tested on all %d held' % (
        len(A.cent) - len(LENSES), len(LENSES), K, len(W.cent) - len(LENSES)))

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
    N = build(towns, freeze=False, only=None)
    worst_n = max(core_error(N, c, 1.0 / c['kin']) for c in N.cent)
    report(worst_n > 5.0, 'negative: without the freeze the others\' pushes bend the cores (the check catches it)', '(worst %.0f m)' % worst_n)

    # 3. no fold anywhere: det J > 0 over the extent and over every centre's band
    det, at = np.inf, None
    for gx, gz in fold_grids(W, towns):
        d, p = min_det(W, gx, gz)
        if d < det:
            det, at = d, p
    report(det > 0.0, 'no fold: the Jacobian\'s determinant stays positive over the extent and every band', '(min %.3e at %s; 1/k^2 = %.3e)' % (det, at, 1.0 / K ** 2))
    da_, _ = min(min_det(A, gx, gz) for gx, gz in fold_grids(A, towns))
    ea = core_error(A, A.cent[0], 1.0 / A.cent[0]['kin'])
    report(da_ > 0.0 and ea < 0.05, 'the adopted world: no fold, and Abora\'s lens 1:4 across its core', '(min det %.3e, lens error %.4f m)' % (da_, ea))
    B = build(towns, only=None)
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

    xa, za = A.inverse(*A.forward(P[:, 0], P[:, 1]))
    ba = float(np.max(np.hypot(xa - P[:, 0], za - P[:, 1])))
    report(ba < 0.01, 'the adopted world\'s inverse lands on the real point', '(worst %.5f m)' % ba)

    # 6. the adopted world's scale. A magnifier takes its room by pushing the land round it outward (the docstring of
    # hscale's lens): past Abora's band the push is a constant 2.75 km drawn, so the land is 1:K exactly ALONG the bearing from
    # the summit, and stretched ACROSS it by the push over the distance (1/K + c/R), fading as 1/R. Checked: the radial scale
    # past the band; reported: the stretch across, which the walk's times carry (bake_corridor.py)
    xs = [t['x'] for t in towns]
    zs = [t['z'] for t in towns]
    gx, gz = np.meshgrid(np.arange(min(xs) - 30000, max(xs) + 30000, 2000.0), np.arange(min(zs) - 30000, max(zs) + 30000, 2000.0))
    gx, gz = gx.ravel(), gz.ravel()
    lens = A.cent[0]
    Rl = np.hypot(gx - lens['X'][0], gz - lens['X'][1])
    band_out = float(HS.h_lens(lens['r'] + lens['bw'], lens['r'], lens['kin'], K, lens['bw']))

    def radial(Wm, far):
        a, b, c, d = Wm.jacobian(gx[far], gz[far])
        ux, uz = (gx[far] - lens['X'][0]) / Rl[far], (gz[far] - lens['X'][1]) / Rl[far]
        # the drawn length of a real metre along the bearing
        return np.hypot(a * ux + b * uz, c * ux + d * uz) * K
    far = Rl > band_out + 1000.0
    rr = radial(A, far)
    report(float(np.max(np.abs(rr - 1.0))) < 0.01, 'the adopted world: 1:%g along every bearing from Abora past its band (%.0f km)' % (K, band_out / 1000.0),
           '(drawn/real x %g: %.4f to %.4f over %d points)' % (K, rr.min(), rr.max(), rr.size))
    rn = radial(W, far)
    report(float(np.max(np.abs(rn - 1.0))) >= 0.01, 'negative: with all 39 places held it is not (the check catches it)', '(%.2f to %.2f)' % (rn.min(), rn.max()))
    c_push = float(np.hypot(*(A.forward(lens['X'][0:1] + 400000.0, lens['X'][1:2])[:, 0] - A.forward(lens['X'][0:1], lens['X'][1:2])[:, 0]))) - 400000.0 / K
    print('      the stretch across the bearing (the lens\'s push %.2f km drawn): ' % (c_push / 1000.0) +
          ', '.join('1:%.1f at %d km' % (1.0 / (1.0 / K + c_push / (R * 1000.0)), R) for R in (40, 75, 150, 300)))

    # 7. the places on the shrunk ground (every Xanadu place, none held): the drawn distance to the nearest other place,
    # reported for 02 (a town is built at 1:1 on it: two places nearer than their built size meet)
    PT = place_table(A, towns)
    near = []
    for i, (p, t) in enumerate(zip(PT, towns)):
        d, o = min((math.hypot(p['x'] - q['x'], p['z'] - q['z']), towns[j]['name']) for j, q in enumerate(PT) if j != i)
        near.append((d, t['name'], o))
    near.sort()
    print('      the nearest places, drawn: ' + '; '.join('%s-%s %.0f m' % (a[:10], b[:10], d) for d, a, b in near[:8]))

    # 8. the 1:12 world (LENSES_K12): fold-free, Abora 1:4 + Theodiga 1:20 + Strongbow 1:20 cores exact, Erehwon-Abora distance
    # held within 0.5 m of 1:20, inverse exact, and Strongbow's scarp height anchored to Lake Qiblai with 0 shoreline step
    W12 = build(towns, k=12.0)
    d12_min = min(min_det(W12, gx_, gz_)[0] for gx_, gz_ in fold_grids(W12, towns))
    ab12 = next(c for c in W12.cent if c['id'] == 'lens.abora')
    c12_err = core_error(W12, ab12, 1.0 / ab12['kin'])
    snap_err = 0.0
    for c in W12.cent:
        if c['id'] in ('lens.theodiga', 'lens.strongbow'):
            Pc = ring_points(c)
            sh = W12.forward(Pc[:, 0], Pc[:, 1]) - A.forward(Pc[:, 0], Pc[:, 1])
            c12_err = max(c12_err, float(np.max(np.hypot(sh[0] - sh[0, 0], sh[1] - sh[1, 0]))))
            snap_err = max(snap_err, float(np.max(np.abs(sh[:, 0] - np.round(sh[:, 0] / 16.0) * 16.0))))
    report(d12_min > 0.0 and c12_err < 0.05 and snap_err < 1e-6,
           'the 1:12 world (LENSES_K12): no fold, Abora (1:4) exact, and Theodiga & Strongbow exact 16 m-snapped W20 translations',
           '(min det %.3e, worst core err %.5f m, lattice snap err %.5f m)' % (d12_min, c12_err, snap_err))
    W12_nofreeze = build(towns, k=12.0, freeze=False)
    c12_neg = max(core_error(W12_nofreeze, c, 1.0 / c['kin']) for c in W12_nofreeze.cent)
    report(c12_neg > 1.0, 'negative: without freeze in 1:12 the three pockets bend each other (the check catches it)', '(%.1f m)' % c12_neg)
    er_pt = anchor_point(towns)
    d_ab_20 = float(np.hypot(*(A.forward(ABORA[0:1], ABORA[1:2])[:, 0] - A.forward(np.array([er_pt[0]]), np.array([er_pt[1]]))[:, 0])))
    d_ab_12 = float(np.hypot(*(W12.forward(ABORA[0:1], ABORA[1:2])[:, 0] - W12.forward(np.array([er_pt[0]]), np.array([er_pt[1]]))[:, 0])))
    report(abs(d_ab_12 - d_ab_20) < 0.5, 'the 1:12 world holds Erehwon-Abora drawn distance constant',
           '(1:20 %.2f m vs 1:12 %.2f m, diff %+.2f m)' % (d_ab_20, d_ab_12, d_ab_12 - d_ab_20))
    W12_untrimmed = build(towns, k=12.0, lenses=LENSES)
    d_ab_untrimmed = float(np.hypot(*(W12_untrimmed.forward(ABORA[0:1], ABORA[1:2])[:, 0] - W12_untrimmed.forward(np.array([er_pt[0]]), np.array([er_pt[1]]))[:, 0])))
    report(abs(d_ab_untrimmed - d_ab_20) > 100.0, 'negative: untuned Abora band at 1:12 shifts Erehwon-Abora by >100 m (the check catches it)',
           '(%+.1f m)' % (d_ab_untrimmed - d_ab_20))
    x12, z12 = W12.inverse(*W12.forward(P[:, 0], P[:, 1]))
    b12 = float(np.max(np.hypot(x12 - P[:, 0], z12 - P[:, 1])))
    report(b12 < 0.01, 'the 1:12 world\'s inverse lands on the real point', '(worst %.5f m)' % b12)
    sb_c = next(c for c in W12.cent if c['id'] == 'lens.strongbow')
    lq_world = -520.0 + float(HS.height_version(np.array(LAKE_QIBLAI_REAL - (-520.0)), 'c', 12.0))
    lq_scarp = float(HS.world_lens_height(np.array(LAKE_QIBLAI_REAL), -520.0, 'c', 12.0, sb_c))
    drop_20 = float(HS.height_version(np.array(1359.25 - (-520.0)), 'c', 20.0) - HS.height_version(np.array(LAKE_QIBLAI_REAL - (-520.0)), 'c', 20.0))
    drop_12_sb = float(HS.world_lens_height(np.array(1359.25), -520.0, 'c', 12.0, sb_c)) - lq_scarp
    drop_12_raw = float(HS.height_version(np.array(1359.25 - (-520.0)), 'c', 12.0) - HS.height_version(np.array(LAKE_QIBLAI_REAL - (-520.0)), 'c', 12.0))
    report(abs(lq_scarp - lq_world) < 1e-6 and abs(drop_12_sb - drop_20) < 1e-6,
           'Strongbow scarp pocket keeps 1:20 table-to-lake drop (%.1f m) with 0.00 m step at Lake Qiblai (%.1f m)' % (drop_12_sb, lq_world), '')
    report(abs(drop_12_raw - drop_20) > 150.0, 'negative: unanchored 1:12 height grows the Oidong scarp drop by >150 m (the check catches it)',
           '(%.1f m vs %.1f m)' % (drop_12_raw, drop_20))

    print('world_map --check: %s' % ('all pass' if all(RESULTS) else '%d failed' % RESULTS.count(False)))
    return all(RESULTS)


def main():
    if '--check' in sys.argv:
        sys.exit(0 if check() else 1)
    k = K
    for a in sys.argv[1:]:
        if a.startswith('--k='):
            k = float(a.split('=', 1)[1])
    towns = load_towns()
    W = build(towns, k=k)
    T = place_table(W, towns)
    for r, t in zip(T, towns):
        near = sorted((math.hypot(r['x'] - o['x'], r['z'] - o['z']), oo['name']) for o, oo in zip(T, towns) if o is not r)[0]
        print('%-14s %-16s real %9.0f %9.0f  drawn %9.0f %9.0f  nearest drawn %6.0f m (%s)' % (
            r['id'], t['name'][:16], t['x'], t['z'], r['x'], r['z'], near[0], near[1]))


if __name__ == '__main__':
    main()
