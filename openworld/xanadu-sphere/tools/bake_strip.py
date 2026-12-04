#!/usr/bin/env python3
"""THE COMPRESSED-GROUND TEST STRIP (owner, 2026-12-03, "Yes, build it"; "let's also test compressed peaks"): the X1 bake's
real ground drawn through openworld/xanadu-sphere/tools/hscale.py's horizontal scale, for the owner to judge from shots.

    python openworld/xanadu-sphere/tools/bake_strip.py            # every patch and version -> godot/data/xanadu-strip/
    python openworld/xanadu-sphere/tools/bake_strip.py --check    # the checks, each with a negative
    python openworld/xanadu-sphere/tools/bake_strip.py --table    # the gap curve on the lake towns' spacing

Two patches (Erehwon to Phēr was asked for, but on the bake that line is 55% lake: Erehwon is on the caldera lake's south
shore, Abora a peninsula of the north shore with Phēr at its root; reported to the coordinator 2026-12-03):
  fort   Erehwon -> the west watch fort, 65.2 km of dry overland from the lake shore up to 1,072 m; both footprints 1:1
         (Erehwon 2,400 m: its own near bake; the fort 400 m); the road a least-cost path on the drawn ground between them
  abora  Erehwon's footprint kept, the lake and Mount Abora (summit px 840,1498, 19.9 km north) compressed round it
Versions (hscale.height_version; base: Lake Erehwon's level, -520 m): k 7 with heights a, b, c, d; k 13 with c.
Writes godot/data/xanadu-strip/ (generated, git-ignored): <patch>-<version>.f32 (drawn heights, rows along t, 10 m cells)
and strip.json (frames, footprints, roads, grades, Abora's numbers). Drawn frame: s along A->B (Godot +x), t to its left
(Godot -z), metres.
"""
import json, math, os, sys
import numpy as np
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_xanadu_ground as XG          # noqa: E402  (reads --box= from argv at import)
sys.argv = _argv
import hscale as HS                     # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'xanadu-strip')
BASE = -520.0                          # Lake Erehwon's level: the heights' base and the water
CELL = 10.0
TOWNS = json.load(open(os.path.join(ROOT, 'godot', 'data', 'xanadu-sphere', 'towns.json'), encoding='utf-8'))['towns']
T = {t['id']: t for t in TOWNS}
ER = np.array([T['s57bkv9741']['x'], T['s57bkv9741']['z']])
FORT = np.array([T['smarchw0001']['x'], T['smarchw0001']['z']])
ABORA = np.array([(840.0 - 960.0) * 2000.0, (1498.0 - 1540.0) * 2000.0])
R_ER, R_FORT = 2400.0, 400.0
VERSIONS = [('k7a', 7.0, 'a'), ('k7b', 7.0, 'b'), ('k7c', 7.0, 'c'), ('k7d', 7.0, 'd'), ('k13c', 13.0, 'c'), ('k13d', 13.0, 'd'), ('k20c', 20.0, 'c'), ('k20d', 20.0, 'd')]   # 1:20: the Sim master's proposal; k20d, k13d: the owner's hybrid (2026-12-04)
# a lake town's footprint for the spacing table (the built quarter of a 4,000-person shore town)
R_LAKE_TOWN = 500.0

_WIDE = {}


def wide_h(xs, zs):
    if 'g' not in _WIDE:
        W = json.load(open(os.path.join(XG.OUT, 'wide.json'), encoding='utf-8'))
        nx, nz = W['h']['n']
        q = np.fromfile(os.path.join(XG.OUT, 'wide_h.u16'), '<u2').reshape(nz, nx)
        _WIDE.update(g=q.astype(np.float64) / 65535.0 * (XG.H_HI - XG.H_LO) + XG.H_LO, box=W['box'], cell=W['h']['cell'])
    b, c = _WIDE['box'], _WIDE['cell']
    return ndimage.map_coordinates(_WIDE['g'], [(np.asarray(zs) - b[1]) / c, (np.asarray(xs) - b[0]) / c], order=1, mode='nearest')


def real_h(xs, zs):
    """the X1 bake's ground (16 m tiles; the 128 m wide layer where no tile is baked)"""
    xs, zs = np.asarray(xs, float).ravel(), np.asarray(zs, float).ravel()
    h = XG.baked_h(xs, zs)
    m = np.isnan(h)
    if m.any():
        h[m] = wide_h(xs[m], zs[m])
    return h


def grid(s0, s1, t0, t1, cell=CELL):
    S, Tt = np.meshgrid(np.arange(s0, s1 + 1e-6, cell), np.arange(t0, t1 + 1e-6, cell))
    return S, Tt


def patch_maps(name, k):
    if name == 'fort':
        P = HS.Pair(ER, FORT, R_ER, R_FORT, {'kind': 'uniform', 'k': k})
        return P, (-3000.0, P.Dc + 3000.0, -4000.0, 4000.0), [('Erehwon', 0.0, 0.0, R_ER), ('the west watch fort', P.Dc, 0.0, R_FORT)]
    O = HS.One(ER, R_ER, ABORA, k)
    sa, ta = O.x_to_u(ABORA)
    return O, (-3000.0, sa + 4000.0, -5000.0, 5000.0), [('Erehwon', 0.0, 0.0, R_ER), ('Abora (summit)', sa, ta, 0.0)]


def grades(H, cell, land):
    gz, gx = np.gradient(H, cell)
    g = np.hypot(gx, gz)[land]
    return g


def road(H, s0, t0, cell, a, b, coarse=2):
    """a least-cost path on the drawn ground (cost: length x (1 + 60 g^2 + 4000 max(g - 0.12, 0)^2); water impassable) from a to b (drawn s, t)"""
    G = H[::coarse, ::coarse]
    c = cell * coarse
    nz, nx = G.shape
    idx = np.arange(nz * nx).reshape(nz, nx)
    rows, cols, wts = [], [], []
    for dj, di in ((0, 1), (1, 0), (1, 1), (1, -1)):
        j0, j1 = max(0, -dj), nz - max(0, dj)
        i0, i1 = max(0, -di), nx - max(0, di)
        A = G[j0:j1, i0:i1]
        Bq = G[j0 + dj:j1 + dj, i0 + di:i1 + di]
        L = c * math.hypot(dj, di)
        gr = np.abs(Bq - A) / L
        w = L * (1.0 + 60.0 * gr * gr + 4000.0 * np.maximum(gr - 0.12, 0.0) ** 2)   # a road winds rather than climb past 12%
        ok = (A > BASE + 0.3) & (Bq > BASE + 0.3)
        ia, ib = idx[j0:j1, i0:i1][ok], idx[j0 + dj:j1 + dj, i0 + di:i1 + di][ok]
        rows += [ia, ib]
        cols += [ib, ia]
        wts += [w[ok], w[ok]]
    M = coo_matrix((np.concatenate(wts), (np.concatenate(rows), np.concatenate(cols))), shape=(nz * nx, nz * nx)).tocsr()
    ij = lambda p: int(round((p[1] - t0) / c)) * nx + int(round((p[0] - s0) / c))
    src, dst = ij(a), ij(b)
    _, pred = dijkstra(M, indices=src, return_predecessors=True)
    path = [dst]
    while path[-1] != src and path[-1] >= 0:
        path.append(pred[path[-1]])
    if path[-1] != src:
        return None
    path = path[::-1]
    pj, pi = np.array(path) // nx, np.array(path) % nx
    ss, ts = s0 + pi * c, t0 + pj * c
    return np.stack([ss, ts, G[pj, pi]], 1)


def road_grades(rd, win=40.0):
    d = np.concatenate([[0.0], np.cumsum(np.hypot(np.diff(rd[:, 0]), np.diff(rd[:, 1])))])
    dd = np.arange(0.0, d[-1], 10.0)
    h = np.interp(dd, d, rd[:, 2])
    n = int(win / 10.0)
    g = np.abs(h[n:] - h[:-n]) / win
    return g, d[-1]


def cone_numbers(H, S, Tt, sa, ta, k):
    """Abora on the drawn ground: the summit, its height over the lake, the cone's steepest grade (land within the cone)"""
    near = np.hypot(S - sa, Tt - ta) < 12000.0 / k        # Abora's own cone: 12 km of real ground round its summit
    hs = H[near]
    k = np.argmax(hs)
    top = float(hs[k])
    cone = near & (H > BASE + 0.1 * (top - BASE))
    g = np.hypot(*np.gradient(H, CELL))
    R = math.sqrt(cone.sum() * CELL * CELL / math.pi)
    return {'summit_m': round(top, 1), 'over_lake_m': round(top - BASE, 1), 'cone_max_grade': round(float(g[cone].max()), 2),
            'cone_p95_grade': round(float(np.percentile(g[cone], 95)), 2), 'base_radius_m': round(R, 0),
            'aspect': round((top - BASE) / max(R, 1.0), 2)}


def reads_as(aspect, p95):
    """a label for the shots' reader, not a verdict (the owner judges): the real Abora's aspect is about 0.3"""
    if p95 > 1.2 or aspect > 1.2:
        return 'spike'
    if aspect < 0.12:
        return 'bump'
    return 'cone'


def real_abora():
    S, Tt = grid(-12000.0, 12000.0, -12000.0, 12000.0, 30.0)
    H = real_h(ABORA[0] + S, ABORA[1] + Tt).reshape(S.shape)
    g = np.hypot(*np.gradient(H, 30.0))
    top = float(H.max())
    cone = (H > BASE + 0.1 * (top - BASE)) & (np.hypot(S, Tt) < 12000.0)
    R = math.sqrt(cone.sum() * 900.0 / math.pi)
    return {'summit_m': round(top, 1), 'over_lake_m': round(top - BASE, 1), 'cone_max_grade': round(float(g[cone].max()), 2),
            'cone_p95_grade': round(float(np.percentile(g[cone], 95)), 2), 'base_radius_m': round(R, 0), 'aspect': round((top - BASE) / R, 2)}


def real_fort_open():
    """the real overland's grades along the same corridor (40 m samples, +-8 km of the line)"""
    P = HS.Pair(ER, FORT, R_ER, R_FORT, None)
    S, Tt = grid(0.0, P.D, -8000.0, 8000.0, 40.0)
    x, z, _ = P.u_to_x(S, Tt)
    H = real_h(x, z).reshape(S.shape)
    g = grades(H, 40.0, H > BASE + 0.3)
    return {'open_max': round(float(g.max()), 2), 'open_p99': round(float(np.percentile(g, 99)), 2)}


def seat_of(X):
    """a town's seat: the real ground at its centre (the footprint rides on it)"""
    return float(real_h(np.array([X[0]]), np.array([X[1]]))[0])


def seats(M):
    """per point of the last u_to_x: the seat of the footprint whose band the point is in"""
    if isinstance(M, HS.Pair):
        return np.where(M.sel == 1, seat_of(M.XB), seat_of(M.XA))
    return np.full(M.last_shape, seat_of(M.XA))


def bake():
    os.makedirs(OUT, exist_ok=True)
    doc = {'format': 'krator-xanadu-strip', 'version': 1, 'from': 'openworld/xanadu-sphere/tools/bake_strip.py',
           'base_m': BASE, 'water_m': BASE, 'cell_m': CELL, 'blend_m': HS.BLEND,
           'frame': 'drawn metres: s along A->B (Godot +x), t to its left (Godot -z); heights metres above sea level',
           'height_versions': {'a': 'unchanged', 'b': 'z / k', 'c': 'z / sqrt(k)', 'd': "z / sqrt(k) to 1,000 m over the lake, the rate rising smoothly to 0.62 by 2,500 m"},
           'entries': [], 'real': {'abora': real_abora(), 'fort': real_fort_open()}}
    for patch in ('fort', 'abora'):
        cache = {}
        for name, k, ver in VERSIONS:
            if k not in cache:
                M, ext, fps = patch_maps(patch, k)
                S, Tt = grid(*ext)
                x, z, w = M.u_to_x(S, Tt)
                cache[k] = (M, ext, fps, S, Tt, real_h(x, z).reshape(S.shape), w.reshape(S.shape), seats(M).reshape(S.shape))
                print('  %s k %g: %d x %d cells, real heights %.0f..%.0f m' % (patch, k, S.shape[1], S.shape[0], cache[k][5].min(), cache[k][5].max()), flush=True)
            M, ext, fps, S, Tt, Hr, W, SEAT = cache[k]
            H = HS.heights(Hr, BASE, W, ver, k, SEAT).astype(np.float32)
            H.tofile(os.path.join(OUT, '%s-%s.f32' % (patch, name)))
            land = (H > BASE + 0.3) & (W > 0.99)
            g = grades(H, CELL, land)
            e = {'patch': patch, 'version': name, 'k': k, 'heights': ver, 'file': '%s-%s.f32' % (patch, name),
                 'nx': int(S.shape[1]), 'nz': int(S.shape[0]), 's0': ext[0], 't0': ext[2],
                 'footprints': [{'name': n, 's': round(s, 1), 't': round(t, 1), 'r': r} for n, s, t, r in fps],
                 'open_max_grade': round(float(g.max()), 2), 'open_p99_grade': round(float(np.percentile(g, 99)), 2),
                 'open_over_45deg_pct': round(100.0 * float((g > 1.0).mean()), 2)}
            if patch == 'fort':
                e['real_D_m'] = round(M.D, 1)
                e['drawn_D_m'] = round(M.Dc, 1)
                rd = road(H, ext[0], ext[2], CELL, (0.0, 0.0), (M.Dc, 0.0))
                if rd is None:
                    e['road'] = None
                else:
                    rg, L = road_grades(rd)
                    e['road'] = [[round(float(a), 1), round(float(b), 1), round(float(c), 2)] for a, b, c in rd]
                    e['road_len_m'] = round(L, 0)
                    e['road_max_grade'] = round(float(rg.max()), 3)
                    e['road_p95_grade'] = round(float(np.percentile(rg, 95)), 3)
            else:
                sa, ta = fps[1][1], fps[1][2]
                e['abora'] = cone_numbers(H, S, Tt, sa, ta, k)
                e['abora']['reads_as'] = reads_as(e['abora']['aspect'], e['abora']['cone_p95_grade'])
            doc['entries'].append(e)
            print('  %s %s: open max %.2f p99 %.2f%s' % (patch, name, e['open_max_grade'], e['open_p99_grade'],
                  ('; road max %.3f p95 %.3f over %.0f m' % (e['road_max_grade'], e['road_p95_grade'], e['road_len_m'])) if e.get('road') else
                  ('; Abora %s' % e['abora'] if 'abora' in e else '; NO ROAD')), flush=True)
    json.dump(doc, open(os.path.join(OUT, 'strip.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('wrote godot/data/xanadu-strip: %d entries' % len(doc['entries']))


def lake_table():
    """the lake towns' nearest-neighbour spacing (centres) at 1:1, uniform 1:7 and 1:13 (the gap between footprints divided)
    and under the curve; a 'touch' where two footprints come within 100 m"""
    lt = [t for t in TOWNS if t['kind'] == 'lake-town']
    rows = []
    for a in lt:
        best = min((float(np.hypot(b['x'] - a['x'], b['z'] - a['z'])), b) for b in lt if b is not a)
        D, b = best
        g = D - 2 * R_LAKE_TOWN
        row = [a['name'], b['name'], D]
        for spec in ({'kind': 'uniform', 'k': 7.0}, {'kind': 'uniform', 'k': 13.0}, HS.CURVE):
            row.append(2 * R_LAKE_TOWN + HS.gap_scale(g, spec))
        rows.append(row)
    rows.sort(key=lambda r: r[2])
    print('| town | nearest | 1:1 | 1:7 | 1:13 | curve |')
    print('|---|---|---|---|---|---|')
    for r in rows:
        f = lambda v: '%.1f km%s' % (v / 1000.0, ' (touch)' if v - 2 * R_LAKE_TOWN < 100.0 else '')
        print('| %s | %s | %s | %s | %s | %s |' % (r[0], r[1], f(r[2]), f(r[3]), f(r[4]), f(r[5])))
    print('(centre to centre; footprints %.0f m kept 1:1; uniform k divides the gap between them, the curve is hscale.CURVE)' % R_LAKE_TOWN)
    return rows


def check():
    fails = [0]

    def ok(name, good, detail=''):
        fails[0] += 0 if good else 1
        print(('PASS  ' if good else 'FAIL  ') + name + ('  (%s)' % detail if detail else ''))

    for k in (7.0, 13.0, 20.0):
        P = HS.Pair(ER, FORT, R_ER, R_FORT, {'kind': 'uniform', 'k': k})
        # 1. the footprint is 1:1 (distances inside it kept); negative: a footprint of 0 m
        a = np.array([[300.0, -800.0], [-1500.0, 900.0], [1200.0, 1700.0]])
        xa, za, _ = P.u_to_x(a[:, 0], a[:, 1])
        err = max(abs(math.hypot(xa[i] - xa[j], za[i] - za[j]) - math.hypot(*(a[i] - a[j]))) for i in range(3) for j in range(3))
        ok('k %g: Erehwon\'s footprint is drawn 1:1' % k, err < 1e-6, 'worst %.2e m' % err)
        Pn = HS.Pair(ER, FORT, 0.0, R_FORT, {'kind': 'uniform', 'k': k})
        xa, za, _ = Pn.u_to_x(a[:, 0], a[:, 1])
        errn = max(abs(math.hypot(xa[i] - xa[j], za[i] - za[j]) - math.hypot(*(a[i] - a[j]))) for i in range(3) for j in range(3))
        ok('negative: with no footprint the same distances move (the check catches it)', errn > 1.0, '%.0f m' % errn)
        # 2. the strip is k times shorter: the real gap between the footprints over the drawn one, less the bands' share
        sA, sB = R_ER, P.Dc - R_FORT
        xs, zs, _ = P.u_to_x(np.array([sA, sB]), np.zeros(2))
        real_gap = math.hypot(xs[1] - xs[0], zs[1] - zs[0])
        ratio = (real_gap + (k - 1.0) * HS.BLEND) / (sB - sA)     # each band draws bw for bw (1 + (k - 1)/2) real
        ok('k %g: the gap between the footprints is drawn %g times shorter' % (k, k), abs(ratio - k) / k < 0.005 and abs(real_gap - (P.D - R_ER - R_FORT)) < 1.0,
           'real %.0f m, drawn %.0f m, ratio %.3f (bands taken out)' % (real_gap, sB - sA, ratio))
        P1 = HS.Pair(ER, FORT, R_ER, R_FORT, None)
        r1 = P1.D / P1.Dc
        ok('negative: at 1:1 the ratio is 1 (the check catches it)', abs(r1 - k) / k > 0.005, '%.3f' % r1)
        # 3. no step where the footprint meets the compressed ground (rays out of Erehwon across its band, version c)
        ang = np.linspace(0, 2 * math.pi, 48, endpoint=False)
        rho = np.arange(R_ER - 300.0, R_ER + HS.BLEND + 300.0, 5.0)
        Sr, Ar = np.meshgrid(rho, ang)
        Us, Ut = Sr * np.cos(Ar), Sr * np.sin(Ar)
        x, z, w = P.u_to_x(Us, Ut)
        W2 = w.reshape(Us.shape)
        d2 = lambda H: float(np.abs(np.diff(H, 2, axis=1)).max())
        # 3a. the map itself: a smooth tilted plane 800 m over the lake (the fort's case) stays smooth across the band
        sEr = BASE + 800.0
        Hp = sEr + 0.1 * ((x - ER[0]) * P.ax[0] + (z - ER[1]) * P.ax[1]).reshape(Us.shape)
        Hc = HS.heights(Hp, BASE, W2, 'c', k, sEr)
        Hs = np.where(Sr < R_ER + HS.BLEND * 0.5, HS.heights(Hp, BASE, 0.0, 'c', k, sEr), HS.heights(Hp, BASE, 1.0, 'c', k, sEr))
        ok('k %g: no step at the seam on a smooth slope 800 m over the lake (second difference over 5 m)' % k, d2(Hc) < 0.5, '%.3f m' % d2(Hc))
        ok('negative: a hard switch at the band\'s middle steps (the check catches it)', d2(Hs) >= 0.5, '%.3f m' % d2(Hs))
        Hn = HS.heights(Hp, BASE, W2, 'c', k, None)
        ok('negative: a footprint left at its real heights (no seat) ramps 800 m to the scaled ground', float(np.abs(np.diff(Hn, axis=1)).max()) - float(np.abs(np.diff(Hc, axis=1)).max()) > 2.0,   # the plinth's ramp adds ~3.9 m a 5 m step at any k
           'steepest 5 m rise %.1f m against %.1f m seated' % (float(np.abs(np.diff(Hn, axis=1)).max()), float(np.abs(np.diff(Hc, axis=1)).max())))
        # 3b. the real ground: the band is no rougher than the compressed ground beyond it
        Hr = real_h(x, z).reshape(Us.shape)
        Hg = HS.heights(Hr, BASE, W2, 'c', k, seat_of(ER))
        dd = np.abs(np.diff(Hg, 2, axis=1))
        band = (Sr[:, 1:-1] > R_ER) & (Sr[:, 1:-1] < R_ER + HS.BLEND)
        far = Sr[:, 1:-1] >= R_ER + HS.BLEND
        bq, fq = float(np.percentile(dd[band], 99)), float(np.percentile(dd[far], 99))
        ok('k %g: the real ground across the band is no rougher than beyond it (p99 second difference)' % k, bq <= 1.25 * fq, 'band %.2f m, beyond %.2f m' % (bq, fq))
    # 4. the road: continuous from town to town on dry ground; negative: a gap cut into it
    doc = json.load(open(os.path.join(OUT, 'strip.json'), encoding='utf-8'))
    for e in doc['entries']:
        if e['patch'] != 'fort':
            continue
        rd = np.array(e['road']) if e.get('road') else None
        good, det = False, 'no road'
        if rd is not None:
            st = np.hypot(np.diff(rd[:, 0]), np.diff(rd[:, 1])).max()
            fp = e['footprints']
            starts = math.hypot(rd[0, 0] - fp[0]['s'], rd[0, 1] - fp[0]['t']) <= fp[0]['r']
            ends = math.hypot(rd[-1, 0] - fp[1]['s'], rd[-1, 1] - fp[1]['t']) <= max(fp[1]['r'], 40.0)
            dry = bool((rd[:, 2] > BASE + 0.3).all())
            good = st <= 2 * CELL * 1.5 and starts and ends and dry
            det = 'longest step %.1f m, from Erehwon %s, to the fort %s, dry %s, %d points' % (st, starts, ends, dry, len(rd))
            cut = np.delete(rd, slice(len(rd) // 2, len(rd) // 2 + 6), axis=0)
            stn = np.hypot(np.diff(cut[:, 0]), np.diff(cut[:, 1])).max()
            ok('negative %s: a road with six points cut out is caught' % e['version'], stn > 2 * CELL * 1.5, 'longest step %.0f m' % stn)
        ok('%s: the road is continuous from Erehwon to the fort' % e['version'], good, det)
    print('bake_strip --check: %s' % ('all pass' if fails[0] == 0 else '%d failed' % fails[0]))
    return 1 if fails[0] else 0


if __name__ == '__main__':
    if '--check' in sys.argv:
        sys.exit(check())
    if '--table' in sys.argv:
        lake_table()
        sys.exit(0)
    bake()
