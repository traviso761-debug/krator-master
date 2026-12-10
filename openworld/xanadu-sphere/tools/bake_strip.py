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
VERSIONS = [('k7a', 7.0, 'a'), ('k7b', 7.0, 'b'), ('k7c', 7.0, 'c'), ('k7d', 7.0, 'd'), ('k13c', 13.0, 'c'), ('k13d', 13.0, 'd'), ('k20c', 20.0, 'c'), ('k20d', 20.0, 'd'), ('k20L', 20.0, 'c'), ('k20L95', 20.0, 'c'), ('k20L95k5', 20.0, 'c'), ('k20L95k4', 20.0, 'c'), ('k30c', 30.0, 'c'), ('k30cg', 30.0, 'c'), ('k30cb', 30.0, 'c'), ('k30cbg', 30.0, 'c'), ('k30ch', 30.0, 'c'), ('k30chg', 30.0, 'c'), ('k30d', 30.0, 'd'), ('k30L95', 30.0, 'c'), ('k30L95k4', 30.0, 'c')]   # 1:30: the Sim master's travel.compress after the owner's one pace (2026-12-04)   # 1:20: the Sim master's proposal; k20d, k13d: the owner's hybrid; k20L, k20L95: 1:20 c with Abora's lens (2026-12-04)
# THE LANDMARK LENSES (hscale.Lensed): each lens set draws its landmarks at their own k and height version. k20L: Abora's 6 km;
# k20L95: 9.5 km (the owner's pick, "widen the lens to 9-10 km", 2026-12-04: at 6 km its flanks past the lens were squeezed
# to 1:20 and it read as a spire)
LENSES = {'k20L': [{'name': 'Abora', 'X': ABORA, 'R': 6000.0, 'k': 7.0, 'ver': 'd'}],
          'k20L95': [{'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 7.0, 'ver': 'd', 'bw': 1200.0}],
          # THE SHAPE DEMO (the owner, 2026-12-04, before picking; not for the full bake): the lens's own horizontal scale is what
          # broadens the cone (k7d's broad Abora is One's map drawing it 1:3.8 across and 1:7 along); at 1:5 and 1:4, d heights
          'k20L95k5': [{'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 5.0, 'ver': 'd', 'bw': 1200.0}],
          'k30L95': [{'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 7.0, 'ver': 'd', 'bw': 1600.0}],   # the 9.5 km lens in the 1:30 world
          'k30L95k4': [{'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 4.0, 'ver': 'd', 'bw': 1600.0}],   # the 1:4 lens in the 1:30 world
          'k20L95k4': [{'name': 'Abora', 'X': ABORA, 'R': 9500.0, 'k': 4.0, 'ver': 'd', 'bw': 1600.0}]}   # 1.6 km: at 1.2 the 1:4 to 1:20 hand-over bends 3.3x   # its hand-over 1.2 km drawn: at 0.8 the wider lens bends 3.7x the town band
LENS_SETS = tuple(LENSES)
GRADE_CAPPED = ('k30cg', 'k30cbg', 'k30chg')   # k30c with limit_grade: an option for the owner beside k30c (2026-12-04)
# THE WIDE HAND-OVER (the owner, 2026-12-04: "this circular depression also looks unnatural and creates an unnatural looking
# cliff"): across the 800 m band the real ground from 2.4 to 15 km out is drawn in 800 m, so the caldera wall piles into a
# ring round Erehwon's footprint, and the footprint's 1:1 relief inside the scaled land outside makes a bowl. A set here
# takes its own band (drawn metres)
BANDS = {'k30cb': 2400.0, 'k30cbg': 2400.0}
# THE RELIEF CORE (the same note; the wide band above made it worse: heights near 1:1 on squeezed ground): a footprint keeps
# its 1:1 relief only in its core (FRACTION of its radius), its heights fading to the set's version by its edge, so the scaled
# land outside meets ground already scaled when the squeeze begins; the horizontal map is unchanged (still 1:1 to the edge)
RELIEF_CORE = {'k30ch': 0.55, 'k30chg': 0.55}


def relief_weight(W, S, Tt, fps, frac):
    """the height version's weight: W outside the footprints, and inside each footprint (r > 0) rising from 0 at frac * r
    to 1 at its edge"""
    inner = np.ones_like(W)
    for _n, s, t, r in fps:
        if r > 0:
            inner = np.minimum(inner, HS.smoothstep(frac * r, r, np.hypot(S - s, Tt - t)))
    return np.maximum(W, inner)
LANDMARKS = LENSES['k20L']
# a lake town's footprint for the spacing table (the built quarter of a 4,000-person shore town)
R_LAKE_TOWN = 500.0

_WIDE = {}


def wide_h(xs, zs):
    if 'g' not in _WIDE:
        W = json.load(open(os.path.join(XG.OUT, 'wide.json'), encoding='utf-8'))
        nx, nz = W['h']['n']
        q = np.fromfile(os.path.join(XG.OUT, 'wide_h.u16'), '<u2').reshape(nz, nx)
        lo, hi = W.get('h_range', [XG.H_LO, XG.H_HI])     # the layer's own range (its top was XG.H_HI until 2026-12-06)
        _WIDE.update(g=q.astype(np.float64) / 65535.0 * (hi - lo) + lo, box=W['box'], cell=W['h']['cell'], hi=float(hi))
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


AA_N, AA_W = 4, 1.5     # the anti-alias: AA_N x AA_N samples over AA_W drawn cells (k30c, 2026-12-04)


def drawn_real_h(M, S, Tt, n=None, wcells=None):
    """the real ground under each drawn cell, averaged over the cell's footprint in the real world: at 1:30 a 10 m drawn cell
    stands on about 250 m of real ground, and one point sample of the 16 m tiles aliased (the sawtooth on the far ridge, the
    needle cells on the open ground; the owner's k30c, 2026-12-04). The samples are spread in drawn space, so the map's own
    scale sets the real footprint: at 1:1 (the footprints) the average stays inside 15 m. --no-aa: one point, as before"""
    n = AA_N if n is None else n
    wcells = AA_W if wcells is None else wcells
    if n <= 1 or '--no-aa' in sys.argv:
        x, z, _ = M.u_to_x(S, Tt)
        return real_h(x, z).reshape(S.shape)
    offs = ((np.arange(n) + 0.5) / n - 0.5) * wcells * CELL
    acc = np.zeros(S.shape)
    for a in offs:
        for b in offs:
            x, z, _ = M.u_to_x(S + a, Tt + b)
            acc += real_h(x, z).reshape(S.shape)
    return acc / float(n * n)


CREST_SIGMA, CREST_FROM_K, CREST_PIN_M = 1.0, 20.0, 40.0


def round_crests(H, W, SEAT, k, S, Tt, pin=None):
    """a crest one or two cells wide, running across the grid on a slant, draws as a row of teeth one cell apart (the mesh's
    diagonals; the far ridge's skyline at 1:30, 2026-12-04): a Gaussian of CREST_SIGMA cells on the open, compressed ground
    rounds it. Footprints (W < 1), the seats and PIN (Abora's summit, held at its height version's value) are kept; the
    water keeps its level (a cell under the base stays under it). From k CREST_FROM_K (the sets in play); --no-crest: off"""
    if k < CREST_FROM_K or CREST_SIGMA <= 0 or '--no-crest' in sys.argv:
        return H
    m = np.clip(W, 0.0, 1.0) * (1.0 - np.clip(SEAT, 0.0, 1.0))
    if pin is not None:
        r = np.hypot(S - pin[0], Tt - pin[1])
        m = m * np.clip((r - CREST_PIN_M) / CREST_PIN_M, 0.0, 1.0)
    G = ndimage.gaussian_filter(H.astype(np.float64), CREST_SIGMA, mode='nearest')
    out = H + m * (G - H)
    wet = H <= BASE
    # the shore stays where it was: water never rises, land never sinks under the water
    out = np.where(wet, np.minimum(out, H), np.maximum(out, BASE + 0.31))
    return out.astype(np.float32)


GRADE_CAP, GRADE_ITERS, GRADE_KEEP_ABORA_M = 0.7, 400, 900.0   # 0.7 a cell edge: the octagonal cone lets 1.4x that on a slant, so the grade stays near 1


SHORE_CELLS = 8


def limit_grade(H, W, SEAT, S, Tt, pin=None, cap=GRADE_CAP, iters=GRADE_ITERS, shore_only=False):
    """THE GRADE CAP (k30cg, an option beside the owner's k30c, 2026-12-04): at 1:30 height version c draws slopes 5.5x the
    real ones, so the caldera walls and ridges stand as cliffs (9% of k30c's open cells over 45 degrees). The highest
    surface under H whose grade stays under CAP (lo: H eroded by a cone, ITERS 3x3 passes) and the lowest over it (hi: dilated)
    are averaged; the mean of two CAP-limited surfaces is CAP-limited, so a cliff becomes a CAP ramp centred on it, a peak
    narrower than its height is blunted and a pit filled by half. Applied to the open ground only: footprints and seats
    (W < 1) and Abora's cone (within GRADE_KEEP_ABORA_M of PIN) keep H. The lake bed is capped too, so the shore is no wall
    under the water (the white comb along k30c's shores), but the shoreline stays: land stays over the water, bed under it.
    SHORE_ONLY (every set from 1:20, k30c included): only the cells within SHORE_CELLS of the shoreline"""
    # a weight, not a mask: every edge of the capped ground fades over a band, so no step stands where it meets the held
    # ground (a hard edge at Abora's cone left a 27-grade wall where a capped shore met it, 2026-12-04)
    m = HS.smoothstep(0.85, 0.99, np.clip(W, 0.0, 1.0)) * (1.0 - np.clip(SEAT, 0.0, 1.0))
    if pin is not None:
        m = m * HS.smoothstep(GRADE_KEEP_ABORA_M, 2.0 * GRADE_KEEP_ABORA_M, np.hypot(S - pin[0], Tt - pin[1]))
    wet = H <= BASE
    if shore_only:
        dist = np.where(wet, ndimage.distance_transform_edt(wet), ndimage.distance_transform_edt(~wet))   # cells to the shoreline
        m = m * (1.0 - HS.smoothstep(SHORE_CELLS, 2.0 * SHORE_CELLS, dist))
    d = cap * CELL
    cone = -np.array([[d * math.sqrt(2.0), d, d * math.sqrt(2.0)], [d, 0.0, d], [d * math.sqrt(2.0), d, d * math.sqrt(2.0)]])
    lo = H.astype(np.float64)
    hi = lo.copy()
    for _ in range(iters):
        lo2 = ndimage.grey_erosion(lo, structure=cone, mode='nearest')
        hi2 = ndimage.grey_dilation(hi, structure=cone, mode='nearest')
        done = np.array_equal(lo2, lo) and np.array_equal(hi2, hi)
        lo, hi = lo2, hi2
        if done:
            break
    v = 0.5 * (lo + hi)
    v = np.where(wet, np.minimum(v, BASE - 0.3), np.maximum(v, BASE + 0.31))
    h = H + m * (v - H)      # both sides of the shore agree on which side they are, so the blend keeps the shoreline
    return h.astype(np.float32)


def grid(s0, s1, t0, t1, cell=CELL):
    S, Tt = np.meshgrid(np.arange(s0, s1 + 1e-6, cell), np.arange(t0, t1 + 1e-6, cell))
    return S, Tt


def patch_maps(name, k, lens=None, bw=HS.BLEND):
    """lens: the landmark list of a lens set (LENSES), or None; bw: the footprints' hand-over band (drawn metres)"""
    if name == 'fort':
        P = HS.Pair(ER, FORT, R_ER, R_FORT, {'kind': 'uniform', 'k': k}, bw=bw)
        return P, (-3000.0, P.Dc + 3000.0, -4000.0, 4000.0), [('Erehwon', 0.0, 0.0, R_ER), ('the west watch fort', P.Dc, 0.0, R_FORT)]
    O = HS.Lensed(ER, R_ER, ABORA, k, lens, bw=bw) if lens else HS.One(ER, R_ER, ABORA, k, bw=bw)
    sa, ta = O.x_to_u(ABORA)
    # past the summit as far again as the lens and its hand-over reach (the far shore and the massifs behind)
    reach = (O.L[0]['r'] + O.lens_bw + O.hand) if lens else 4000.0
    side = max(5000.0, reach) if lens else 5000.0
    return O, (-3000.0, sa + max(4000.0, reach), -side, side), [('Erehwon', 0.0, 0.0, R_ER), ('Abora (summit)', sa, ta, 0.0)]


PHER = next(np.array([t['x'], t['z']]) for t in TOWNS if t.get('sim_id') == 'xan.pher')   # Phēr's seat from the town table (its pin: 843,1489 since map edit 50)


def strait(H, S, Tt, M, sa, ta):
    """the strait between Abora's isle and Phēr's shore, as drawn (the coordinator, 2026-12-04: "the strait should stay open
    water"; on the model about 6 km of water part them): the isle's land and Phēr's are labelled on the drawn heights; open
    when they are not one piece, and the gap is the shortest drawn distance between them. None when Phēr is off the patch"""
    pu = M.x_to_u(PHER)
    land = H > BASE + 0.3
    lab, _ = ndimage.label(land)

    def at(s, t):
        i, j = int(round((s - S[0, 0]) / CELL)), int(round((t - Tt[0, 0]) / CELL))
        if not (0 <= j < H.shape[0] and 0 <= i < H.shape[1]):
            return None
        return int(lab[j, i])
    la, lp = at(sa, ta), at(*pu)
    if lp is None or la is None or la == 0 or lp == 0:
        return None
    if la == lp:
        return {'open': False, 'gap_drawn_m': 0.0, 'pher_drawn': [round(pu[0], 1), round(pu[1], 1)]}
    d = ndimage.distance_transform_edt(lab != lp) * CELL
    return {'open': True, 'gap_drawn_m': round(float(d[lab == la].min()), 0), 'pher_drawn': [round(pu[0], 1), round(pu[1], 1)]}


def peninsula_crossing(H, S, Tt, sa, ta):
    """the drawn width of Abora's land across the line from Erehwon, through the summit (water to water along t), metres"""
    i = int(np.argmin(np.abs(S[0] - sa)))
    col = H[:, i] > BASE + 0.3
    j = int(np.argmin(np.abs(Tt[:, 0] - ta)))
    if not col[j]:
        return None
    a = j
    while a > 0 and col[a - 1]:
        a -= 1
    b = j
    while b < len(col) - 1 and col[b + 1]:
        b += 1
    return float(Tt[b, 0] - Tt[a, 0]) + CELL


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


def cone_numbers(H, S, Tt, sa, ta, k, near_r=None):
    """Abora on the drawn ground: the summit, its height over the lake, the cone's steepest grade (land within the cone)"""
    near = np.hypot(S - sa, Tt - ta) < (12000.0 / k if near_r is None else near_r)   # Abora's own cone: 12 km of real ground round its summit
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


# THE ADOPTED LENS (the owner, 2026-12-04: "1:4 looks good, but add another mountain in the distance on the left", on
# ring-abora-k30L95k4-eye.png): the 9.5 km lens drawing Abora at 1:4 in the 1:30 world. The other lens sets stay for comparison.
ADOPTED_LENS = 'k30L95k4'

# THE FAR LAND (the same note: "another mountain in the distance on the left"): the patch is 10 km across, so past its sides
# nothing was drawn, while the scale model holds the north-west massifs (6-7 km at 190-200 km on bearings 295-305 from
# Erehwon, 15-18 km at 220-300 km on 310-335). A coarse skirt round the patch, cast from the scale model's own heights (no
# clamp: the X1 wide layer stops at XG.H_HI) through the same drawn -> real map, at the version's far heights (c for a lens set).
FAR_CELL, FAR_REACH = 250.0, 25000.0      # drawn metres: the skirt's cells and its reach past Erehwon on every side


_MODEL = {}


def model_base(xs, zs):
    """the X1 bake's base (XG.Land.base: the scale model bicubic, the regional rasters over it) without loading the rest of
    the Land (Erehwon's station, the climate): only the heights, for the far land"""
    if 'E' not in _MODEL:
        D = XG.P.load()
        _MODEL['E'] = XG.P.heights(D)[0]
        _MODEL['ras'] = [r for r in (XG.load_raster('xanadu-oidong-highrift'), XG.load_raster('xanadu-north-shore'),
                                     XG.load_raster('xanadu-lake-shore')) if r is not None]
        del D
    E = _MODEL['E']
    px, py = XG.ORIGIN_PX[0] + np.asarray(xs) / XG.M, XG.ORIGIN_PX[1] + np.asarray(zs) / XG.M
    h = XG.EB.bicubic(E, np.clip(px, 2, E.shape[1] - 3), np.clip(py, 2, E.shape[0] - 3))
    for r in _MODEL['ras']:
        h = XG.sample_raster(r, px, py, h)
    return h


def far_land(M, k, ver, lens):
    """the skirt's drawn extent, its heights (rows along t) and the real base heights under it"""
    ext = (-FAR_REACH, FAR_REACH + 10000.0, -FAR_REACH, FAR_REACH)
    s = np.arange(ext[0], ext[1] + 0.5 * FAR_CELL, FAR_CELL)
    t = np.arange(ext[2], ext[3] + 0.5 * FAR_CELL, FAR_CELL)
    S, Tt = np.meshgrid(s, t)
    x, z, _ = M.u_to_x(S.ravel(), Tt.ravel())
    x, z = np.asarray(x), np.asarray(z)
    # the patch's own ground (the X1 tiles, the wide layer) so the two meet at the patch's edge without a wall; the scale
    # model's base only where the wide layer stands at its ceiling (the massifs over XG.H_HI)
    real = real_h(x, z)
    wide_h(np.zeros(1), np.zeros(1))
    top = real >= _WIDE['hi'] - 1.0
    if top.any():
        real[top] = np.maximum(real[top], model_base(x[top], z[top]))
    real = real.reshape(S.shape)
    H = BASE + HS.height_version(real - BASE, 'c' if lens else ver, k)
    return ext, S, Tt, H.astype(np.float32), real


def bake():
    os.makedirs(OUT, exist_ok=True)
    doc = {'format': 'krator-xanadu-strip', 'version': 1, 'from': 'openworld/xanadu-sphere/tools/bake_strip.py',
           'base_m': BASE, 'water_m': BASE, 'cell_m': CELL, 'blend_m': HS.BLEND,
           'frame': 'drawn metres: s along A->B (Godot +x), t to its left (Godot -z); heights metres above sea level',
           'height_versions': {'a': 'unchanged', 'b': 'z / k', 'c': 'z / sqrt(k)', 'd': "z / sqrt(k) to 1,000 m over the lake, the rate rising smoothly to 0.62 by 2,500 m"},
           'entries': [], 'real': {'abora': real_abora(), 'fort': real_fort_open()}}
    only = [a.split('=', 1)[1].split(',') for a in sys.argv if a.startswith('--only=')]
    only = only[0] if only else None
    for patch in ('fort', 'abora'):
        cache = {}
        for name, k, ver in VERSIONS:
            lens = name in LENS_SETS
            if only and name not in only:
                continue
            if lens and patch == 'fort':
                continue          # the lens is round Abora: the fort patch is k20c's
            bw = BANDS.get(name, HS.BLEND)
            ck = (k, name if lens else None, bw)
            if ck not in cache:
                M, ext, fps = patch_maps(patch, k, LENSES[name] if lens else None, bw)
                S, Tt = grid(*ext)
                x, z, w = M.u_to_x(S, Tt)
                LW = [a.reshape(S.shape) for a in M.lens_w] if lens else []
                cache[ck] = (M, ext, fps, S, Tt, drawn_real_h(M, S, Tt), w.reshape(S.shape), seats(M).reshape(S.shape), LW)
                print('  %s k %g%s: %d x %d cells, real heights %.0f..%.0f m' % (patch, k, ' lens' if lens else '', S.shape[1], S.shape[0], cache[ck][5].min(), cache[ck][5].max()), flush=True)
            M, ext, fps, S, Tt, Hr, W, SEAT, LW = cache[ck]
            WH = relief_weight(W, S, Tt, fps, RELIEF_CORE[name]) if name in RELIEF_CORE else W
            if lens:
                H = HS.lens_heights(Hr, BASE, WH, k, ver, M.L, LW, SEAT).astype(np.float32)
            else:
                H = HS.heights(Hr, BASE, WH, ver, k, SEAT).astype(np.float32)
            H = round_crests(H, W, SEAT, k, S, Tt, fps[1][1:3] if patch == 'abora' else None)
            if name in GRADE_CAPPED:
                H = limit_grade(H, W, SEAT, S, Tt, fps[1][1:3] if patch == 'abora' else None)
            elif k >= CREST_FROM_K and '--no-shore' not in sys.argv:
                H = limit_grade(H, W, SEAT, S, Tt, fps[1][1:3] if patch == 'abora' else None, shore_only=True)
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
                e['abora'] = cone_numbers(H, S, Tt, sa, ta, k, (M.L[0]['r'] + M.lens_bw) if lens else None)
                e['abora']['reads_as'] = reads_as(e['abora']['aspect'], e['abora']['cone_p95_grade'])
                if lens:
                    e['lens'] = {'name': M.L[0]['name'], 'R_real_m': M.L[0]['R'], 'k': M.L[0]['kL'], 'ver': M.L[0]['ver'],
                                 'r_drawn_m': round(M.L[0]['r'], 1), 'blend_m': M.lens_bw, 'hand_m': M.hand}
                e['strait'] = strait(H, S, Tt, M, sa, ta)
                pc = peninsula_crossing(H, S, Tt, sa, ta)
                e['to_summit_drawn_m'] = round(float(math.hypot(sa, ta)) - R_ER, 0)
                e['to_summit_min_6ms'] = round((float(math.hypot(sa, ta)) - R_ER) / 6.0 / 60.0, 1)
                e['to_summit_min_4_4ms'] = round((float(math.hypot(sa, ta)) - R_ER) / 4.4 / 60.0, 1)   # the owner's one pace (a run)
                e['peninsula_drawn_m'] = None if pc is None else round(pc, 0)
                e['peninsula_min_6ms'] = None if pc is None else round(pc / 6.0 / 60.0, 1)
                fk = ('far', k, name if lens else ver)
                if fk not in cache:
                    cache[fk] = far_land(M, k, ver, lens)
                fext, FS, _FT, FH, FR = cache[fk]
                FH.tofile(os.path.join(OUT, '%s-%s-far.f32' % (patch, name)))
                e['far'] = {'file': '%s-%s-far.f32' % (patch, name), 'cell_m': FAR_CELL, 'nx': int(FS.shape[1]), 'nz': int(FS.shape[0]),
                            's0': fext[0], 't0': fext[2], 'real_max_m': round(float(FR.max()), 0), 'drawn_max_m': round(float(FH.max()), 0)}
                e['adopted'] = name == ADOPTED_LENS
            doc['entries'].append(e)
            print('  %s %s: open max %.2f p99 %.2f%s' % (patch, name, e['open_max_grade'], e['open_p99_grade'],
                  ('; road max %.3f p95 %.3f over %.0f m' % (e['road_max_grade'], e['road_p95_grade'], e['road_len_m'])) if e.get('road') else
                  ('; Abora %s' % e['abora'] if 'abora' in e else '; NO ROAD')), flush=True)
    if only:
        # a partial bake keeps the other sets' entries
        old = json.load(open(os.path.join(OUT, 'strip.json'), encoding='utf-8'))
        keep = [e for e in old['entries'] if e['version'] not in only]
        doc['entries'] = keep + doc['entries']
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

    for k in (7.0, 13.0, 20.0, 30.0):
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
    # 5. THE LENSES (k20L, k20L95): no fold, no step, the pin, Erehwon 1:1, the lens at 1:k_L, the far land at c
    for lname, LM in LENSES.items():
        M = HS.Lensed(ER, R_ER, ABORA, 20.0, LM)
        L = M.L[0]
        sa, ta = L['U']
        S5, T5 = grid(-3000.0, sa + 5000.0, -5000.0, 5000.0, 20.0)

        def folds(Mx):
            x, z, _ = Mx.u_to_x(S5, T5)
            det = np.gradient(x, 20.0, axis=1) * np.gradient(z, 20.0, axis=0) - np.gradient(x, 20.0, axis=0) * np.gradient(z, 20.0, axis=1)
            return int((det > 0).sum()), x, z      # the drawn frame is left-handed: an unfolded map's determinant is negative

        nf, x5, z5 = folds(M)
        ok(lname + ': no fold anywhere on the patch (Jacobian of drawn -> real keeps its sign, %d cells)' % S5.size, nf == 0, '%d folded' % nf)

        class _Blend:                              # the first lens tried: two maps blended across a hand-over (it folds)
            def u_to_x(self, us, ut):
                x0, z0, w0 = HS.One(ER, R_ER, ABORA, 20.0).u_to_x(us, ut)
                ds, dt = us - sa, ut - ta
                rho = np.hypot(ds, dt)
                f = np.where(rho > 1e-9, HS.h_lens(rho, L['r'], L['kL'], 20.0, 800.0) / np.maximum(rho, 1e-9), L['kL'])
                lx = ABORA[0] + f * (ds * M.ax[0] + dt * M.perp[0])
                lz = ABORA[1] + f * (ds * M.ax[1] + dt * M.perp[1])
                wl = 1.0 - HS.smoothstep(L['r'] + 800.0, L['r'] + 3200.0, rho)
                return x0 * (1 - wl) + lx * wl, z0 * (1 - wl) + lz * wl, w0
        nfb, _, _ = folds(_Blend())
        ok('negative: two maps blended across a 2.4 km hand-over fold (the check catches it)', nfb > 0, '%d folded' % nfb)
        # monotonic along rays out of the lens: real distance from the summit grows with drawn distance
        ang = np.linspace(0, 2 * math.pi, 72, endpoint=False)
        rr = np.arange(0.0, 4500.0, 10.0)
        Rr, Ar = np.meshgrid(rr, ang)
        xr, zr, _ = M.u_to_x(sa + Rr * np.cos(Ar), ta + Rr * np.sin(Ar))
        dist = np.hypot(xr - ABORA[0], zr - ABORA[1])
        ok(lname + ': real distance from the summit grows along every drawn ray out of the lens (72 rays, 4.5 km)', bool((np.diff(dist, axis=1) > 0).all()),
           'smallest step %.2f m' % float(np.diff(dist, axis=1).min()))
        # no step: the drawn -> real scale changes smoothly (second difference of the real position along the rays, 10 m)
        d2 = float(np.max(np.hypot(np.diff(xr, 2, axis=1), np.diff(zr, 2, axis=1))))
        # the yardstick: the town's own band on One's map (1:1 to 1:20 across 800 m), the smoothness every set already has;
        # the lens bends hardest beside itself, where the town's push hands back from its value frozen at the lens
        rr1 = np.arange(R_ER - 400.0, R_ER + HS.BLEND + 400.0, 10.0)
        xo, zo, _ = HS.One(ER, R_ER, ABORA, 20.0).u_to_x(rr1, 0.0 * rr1)
        ref = float(np.max(np.hypot(np.diff(xo, 2), np.diff(zo, 2))))
        ok(lname + ': no step across the lens\'s bands (second difference of the real position along the rays, 10 m, within 3x the town band\'s)', d2 < 3.0 * ref,
           '%.2f m against the town band\'s %.2f m (%.1fx)' % (d2, ref, d2 / ref))
        xh, zh = ABORA[0] + np.where(Rr < L['r'] + 400.0, L['kL'], 20.0) * Rr * np.cos(Ar), ABORA[1] + np.where(Rr < L['r'] + 400.0, L['kL'], 20.0) * Rr * np.sin(Ar)
        d2h = float(np.max(np.hypot(np.diff(xh, 2, axis=1), np.diff(zh, 2, axis=1))))
        ok('negative: a hard switch from the lens\'s scale to 1:20 steps (the check catches it)', d2h >= 3.0 * ref, '%.0f m' % d2h)
        # the pin: the summit is drawn where the lens says, and real Abora is under it
        px, pz, _ = M.u_to_x(np.array([sa]), np.array([ta]))
        pe = math.hypot(px[0] - ABORA[0], pz[0] - ABORA[1])
        ok(lname + ': the pin holds (the drawn summit maps to real Abora)', pe < 0.01, '%.2e m' % pe)
        Mw = HS.Lensed(ER, R_ER, ABORA + np.array([1500.0, 0.0]), 20.0, [dict(LM[0], X=ABORA + np.array([1500.0, 0.0]))])
        pxw, pzw, _ = Mw.u_to_x(np.array([sa]), np.array([ta]))
        ok('negative: a lens pinned 1.5 km off moves the summit (the check catches it)', math.hypot(pxw[0] - ABORA[0], pzw[0] - ABORA[1]) > 100.0,
           '%.0f m' % math.hypot(pxw[0] - ABORA[0], pzw[0] - ABORA[1]))
        # the scales: Erehwon 1:1, the lens 1:k_L both ways
        a = np.array([[300.0, -800.0], [-1500.0, 900.0], [1200.0, 1700.0]])
        xa, za, _ = M.u_to_x(a[:, 0], a[:, 1])
        err = max(abs(math.hypot(xa[i] - xa[j], za[i] - za[j]) - math.hypot(*(a[i] - a[j]))) for i in range(3) for j in range(3))
        ok(lname + ': Erehwon\'s footprint is drawn 1:1 with the lens', err < 0.01, '%.2e m' % err)
        q = np.array([[sa, ta], [sa + 100.0, ta], [sa, ta + 100.0]])
        xq, zq, _ = M.u_to_x(q[:, 0], q[:, 1])
        s1, s2 = math.hypot(xq[1] - xq[0], zq[1] - zq[0]) / 100.0, math.hypot(xq[2] - xq[0], zq[2] - zq[0]) / 100.0
        ok(lname + ': the lens is drawn 1:%g both ways at the summit' % L['kL'], abs(s1 - L['kL']) < 0.01 and abs(s2 - L['kL']) < 0.01, '%.3f and %.3f' % (s1, s2))
        Mn = HS.Lensed(ER, R_ER, ABORA, 20.0, LM, freeze=False)
        xq, zq, _ = Mn.u_to_x(q[:, 0], q[:, 1])
        s2n = math.hypot(xq[2] - xq[0], zq[2] - zq[0]) / 100.0
        ok('negative: without the freeze Erehwon\'s push stretches the lens across (the check catches it)', abs(s2n - L['kL']) >= 0.01, '%.2f across' % s2n)
        # the far land at c: beyond the lens's height band every height is version c at k 20 exactly; Abora's summit is d at 7
        Hr5 = real_h(x5, z5).reshape(S5.shape)
        lw = 1.0 - HS.smoothstep(L['R'], L['R'] + HS.LENS_HEIGHT_BAND, np.hypot(x5 - ABORA[0], z5 - ABORA[1]))
        W5 = HS.smoothstep(R_ER, M.band_out_A, np.hypot(x5 - ER[0], z5 - ER[1]))
        Hl = HS.lens_heights(Hr5, BASE, W5, 20.0, 'c', M.L, [lw], seat_of(ER))
        Hc = HS.heights(Hr5, BASE, W5, 'c', 20.0, seat_of(ER))
        far = lw == 0.0
        dev = float(np.abs(Hl - Hc)[far].max())
        ok(lname + ': the far land (beyond the lens and its height band, %d cells, real to %.0f m) is at c heights' % (int(far.sum()), float(Hr5[far].max())), dev < 1e-6, 'worst %.2e m' % dev)
        Hd = HS.lens_heights(Hr5, BASE, W5, 20.0, 'c', M.L, [np.ones_like(lw)], seat_of(ER))
        ok('negative: the lens\'s d heights spread over the patch lift the far massifs (the check catches it)', float(np.abs(Hd - Hc)[far].max()) > 50.0,
           '%.0f m' % float(np.abs(Hd - Hc)[far].max()))
        top = float(real_h(np.array([ABORA[0]]), np.array([ABORA[1]]))[0])
        want = BASE + float(HS.height_version(np.array(top - BASE), L['ver'], L['kL']))
        got = float(HS.lens_heights(np.array([top]), BASE, np.array([1.0]), 20.0, 'c', M.L, [np.array([1.0])], seat_of(ER))[0])
        ok(lname + ': Abora\'s summit is drawn at its %s height for 1:%g' % (L['ver'], L['kL']), abs(got - want) < 1e-6, '%.1f m over the lake' % (got - BASE))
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
    # 6. THE STRAIT: Abora's isle stays an island, open water between it and Phēr's shore, in every set (map edit 49's note:
    # the "peninsula" was the compression closing it); negative: the strait's water filled in joins them
    for e in doc['entries']:
        if e['patch'] != 'abora':
            continue
        s = e.get('strait')
        ok('%s: open water between Abora\'s isle and Phēr\'s shore' % e['version'], bool(s and s['open']),
           ('gap %.0f m drawn' % s['gap_drawn_m']) if s else 'not measured (Phēr off the patch, or an old bake: rerun bake_strip.py)')
        if e['version'] == 'k20L95' and s and s['open']:
            H = np.fromfile(os.path.join(OUT, e['file']), np.float32).reshape(e['nz'], e['nx'])
            S, Tt = np.meshgrid(e['s0'] + np.arange(e['nx']) * CELL, e['t0'] + np.arange(e['nz']) * CELL)
            pu = s['pher_drawn']
            sa, ta = e['footprints'][1]['s'], e['footprints'][1]['t']
            fill = np.hypot(S - (sa + pu[0]) / 2.0, Tt - (ta + pu[1]) / 2.0) < 0.75 * math.hypot(pu[0] - sa, pu[1] - ta)
            Hf = np.where(fill & (H <= BASE + 0.3), BASE + 5.0, H)
            Mk = HS.Lensed(ER, R_ER, ABORA, e['k'], LENSES[e['version']])
            sf = strait(Hf, S, Tt, Mk, sa, ta)
            ok('negative: the strait\'s water filled in joins the isle to Phēr\'s shore (the check catches it)', bool(sf) and not sf['open'], str(sf))
    # 7. THE ADOPTED LENS AND THE FAR LAND (the owner, 2026-12-04: "1:4 looks good, but add another mountain in the distance
    # on the left"): the adopted set is baked, and in the left third of the eye's frame (15-46 degrees left of the summit,
    # from Erehwon) the far skirt draws the north-west massif at its real height's c version (over 2,500 m over the lake);
    # negative: the same land capped at the X1 wide layer's ceiling (XG.H_HI) stays under it
    ad = [e for e in doc['entries'] if e.get('adopted')]
    ok('the adopted lens %s is baked, with its far land' % ADOPTED_LENS, len(ad) == 1 and ad[0]['version'] == ADOPTED_LENS and 'far' in ad[0],
       ', '.join(e['version'] for e in ad) or 'none')
    if ad and 'far' in ad[0]:
        e, f = ad[0], ad[0]['far']
        FH = np.fromfile(os.path.join(OUT, f['file']), np.float32).reshape(f['nz'], f['nx']).astype(float)
        FS, FT = np.meshgrid(f['s0'] + np.arange(f['nx']) * f['cell_m'], f['t0'] + np.arange(f['nz']) * f['cell_m'])
        sa, ta = e['footprints'][1]['s'], e['footprints'][1]['t']
        rel = np.degrees(np.arctan2(FT, FS) - math.atan2(ta, sa))
        left = (rel >= 15.0) & (rel <= 46.0) & (np.hypot(FS, FT) > 6000.0)
        top = float(FH[left].max()) - BASE
        ok('%s: the far land in the frame\'s left third reaches over 2,500 m over the lake (the north-west massif)' % ADOPTED_LENS,
           top > 2500.0, '%.0f m drawn (real up to %.0f m)' % (top, (top) * math.sqrt(e['k']) + BASE))
        capped = np.minimum((FH - BASE) * math.sqrt(e['k']) + BASE, XG.H_HI)
        topc = float((BASE + HS.height_version(capped - BASE, 'c', e['k']))[left].max()) - BASE
        ok('negative: capped at the wide layer\'s %.0f m the same land stays under it (the check catches it)' % XG.H_HI, topc <= 2500.0, '%.0f m' % topc)
    print('bake_strip --check: %s' % ('all pass' if fails[0] == 0 else '%d failed' % fails[0]))
    return 1 if fails[0] else 0


if __name__ == '__main__':
    if '--check' in sys.argv:
        sys.exit(check())
    if '--table' in sys.argv:
        lake_table()
        sys.exit(0)
    bake()
