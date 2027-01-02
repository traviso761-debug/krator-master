"""THE OVERLAND HORIZONTAL SCALE (owner, 2026-12-03: "we may want to compensate for the compression of time by adding some
compression of horizontal space between towns"). Nothing is decided; this module is the one parameter every consumer reads
(the strip test now; the bake, the town table's x and z, the trails, the floating origin and the far land when the owner
picks), so the decision costs nothing later. Default 1:1. Plain functions on numbers and arrays: no engine, no file I/O.

THE RULES
  - A town's own footprint (its built ground, radius r) stays at 1:1, horizontally and in height. Only the gaps between
    footprints are compressed.
  - Compression of a gap: `gap_scale(g, spec)` gives the drawn (compressed) length of a real edge-to-edge gap g:
      {'kind': 'uniform', 'k': 7}     g / k
      {'kind': 'curve', ...}           the marginal curve below: short gaps near 1:1, long empty overland most compressed.
  - THE CURVE (gap-dependent): each further metre of a gap is drawn at 1/k(x) of a metre, x the distance already covered:
        k(x) = 1 + (K - 1) * smoothstep(a, b, x)          drawn(g) = integral_0^g dx / k(x)
    so the first `a` metres of any gap stay 1:1, compression grows across a..b, and beyond b every further metre is 1:K.
    It is monotonic (a longer real gap is never drawn shorter) and keeps far towns apart in the order they were.
    Default CURVE = K 40, a 1.5 km, b 12 km (`curve_table()` prints what it does).
  - The map from drawn (compressed) metres u to real metres x round a town at drawn U, real X, footprint r, blend band bw:
        |x - X| = h(rho), rho = |u - U|,  h'(rho) = 1 + (k - 1) * smoothstep(r, r + bw, rho)
    i.e. 1:1 inside r, k:1 beyond r + bw, smooth between (no step, no kink). Far out h(rho) = k*rho - (k - 1)*(r + bw/2).
    Two towns: their drawn distance Dc is chosen so both maps agree along the line between them,
        Dc = (D + (k - 1) * (cA + cB)) / k,   c = r + bw/2,
    and the map is A's on A's side, B's on B's, blended across the middle third of the stretch drawn at k between the two
    bands (both agree on the axis there; off it the blend is smooth). k for a pair under the curve: k = g / drawn(g), g = D - rA - rB.
  - HEIGHTS under compression: a factor k on the ground alone makes every slope k times steeper. The height versions take z,
    the height over a base (the local water: Lake Erehwon's -520 m), to F(z):
        'a' F = z                                   slopes k x steeper
        'b' F = z / k                               slopes as real; relief k x lower
        'c' F = z / sqrt(k)                         slopes sqrt(k) x steeper; relief sqrt(k) x lower
        'd' F' = 1/sqrt(k) below z0 = 1,000 m, rising smoothly to P = 0.62 by z1 = 2,500 m (and P above): the plain as 'c',
            a peak's upper cone kept taller (Abora's 3,000 m over the lake: 1,437 m for 'd' at k 7, against 1,134 m for 'c')
    and a footprint keeps its own relief 1:1, riding with its seat (H' = base + F(seat - base) + (H - seat)), blended to the
    version across its band as the horizontal map is.
"""
import math
import numpy as np

CURVE = {'kind': 'curve', 'K': 40.0, 'a': 1500.0, 'b': 12000.0}
BLEND = 800.0                       # a footprint's blend band (drawn metres)


def smoothstep(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def gap_scale(g, spec):
    """the drawn length of a real edge-to-edge gap g (metres)"""
    if spec is None or spec.get('kind') == 'none':
        return float(g)
    if spec['kind'] == 'uniform':
        return float(g) / float(spec['k'])
    K, a, b = spec['K'], spec['a'], spec['b']
    xs = np.linspace(0.0, max(float(g), 1.0), 4001)
    inv = 1.0 / (1.0 + (K - 1.0) * smoothstep(a, b, xs))
    return float(np.trapezoid(inv, xs))


def pair_k(D, rA, rB, spec):
    """the factor the two-town map uses for a pair (real centre distance D, footprints rA, rB)"""
    g = max(D - rA - rB, 1.0)
    return g / gap_scale(g, spec)


def h_of(rho, r, k, bw=BLEND):
    """real distance from a town's centre for drawn distance rho (h' = 1 inside r, k beyond r + bw, smooth between)"""
    rho = np.asarray(rho, float)
    t = np.clip((rho - r) / bw, 0.0, 1.0)
    # integral of smoothstep over [0, t] in band units: t^3 - t^4/2
    band = bw * (t ** 3 - 0.5 * t ** 4)
    return rho + (k - 1.0) * (band + np.maximum(rho - r - bw, 0.0))


def h_lens(rho, r, k_in, k_out, bw=BLEND):
    """h_of with an inner factor: h' = k_in inside r (drawn), k_out beyond r + bw, smooth between (h_of is k_in = 1)"""
    rho = np.asarray(rho, float)
    t = np.clip((rho - r) / bw, 0.0, 1.0)
    band = bw * (t ** 3 - 0.5 * t ** 4)
    return k_in * rho + (k_out - k_in) * (band + np.maximum(rho - r - bw, 0.0))


def scale_weight(rho, r, bw=BLEND):
    """0 inside a footprint, 1 beyond its band: how much of the compression (and of the height version) applies"""
    return smoothstep(r, r + bw, rho)


class Pair:
    """two towns A, B (real centres XA, XB, footprints rA, rB) drawn with A at the origin of the drawn frame and B along +s.
    `u_to_x(us, ut)` gives real x, z for drawn (s along A->B, t to its left) and the footprint weight (0 in a footprint)."""

    def __init__(self, XA, XB, rA, rB, spec, bw=BLEND):
        self.XA, self.XB = np.asarray(XA, float), np.asarray(XB, float)
        self.rA, self.rB, self.bw = rA, rB, bw
        d = self.XB - self.XA
        self.D = float(np.hypot(*d))
        self.ax = d / self.D
        self.perp = np.array([self.ax[1], -self.ax[0]])
        self.k = pair_k(self.D, rA, rB, spec) if spec else 1.0
        cA, cB = rA + bw * 0.5, rB + bw * 0.5
        self.Dc = (self.D + (self.k - 1.0) * (cA + cB)) / self.k

    def u_to_x(self, us, ut):
        us, ut = np.asarray(us, float), np.asarray(ut, float)
        out = []
        for (X, Us, r, sgn) in ((self.XA, 0.0, self.rA, 1.0), (self.XB, self.Dc, self.rB, -1.0)):
            ds, dt = us - Us, ut
            rho = np.hypot(ds, dt)
            h = h_of(rho, r, self.k, self.bw)
            f = np.where(rho > 1e-9, h / np.maximum(rho, 1e-9), 1.0)
            rx = X[0] + f * (ds * self.ax[0] + dt * self.perp[0])
            rz = X[1] + f * (ds * self.ax[1] + dt * self.perp[1])
            out.append((rx, rz, scale_weight(rho, r, self.bw)))
        # the hand-over from A's map to B's: the middle third of the stretch compressed at k between the two bands (where
        # both maps are k:1 and agree on the axis), never inside a band (at k 20 the drawn distance's middle third reached
        # Erehwon's band and drew the gap 132 m long)
        lo, hi = self.rA + self.bw, self.Dc - self.rB - self.bw
        if hi - lo < 30.0:
            lo = hi = 0.5 * (self.rA + self.Dc - self.rB)
            hi += 15.0
            lo -= 15.0
        wB = smoothstep(lo + (hi - lo) / 3.0, lo + 2.0 * (hi - lo) / 3.0, us)
        x = out[0][0] * (1 - wB) + out[1][0] * wB
        z = out[0][1] * (1 - wB) + out[1][1] * wB
        w = np.minimum(out[0][2], out[1][2])
        self.sel = (out[1][2] < out[0][2]).astype(int)     # which footprint's band a point is in (for its seat)
        return x, z, w


class One:
    """one town (A) and the compressed land round it at a factor k (Abora's patch: Erehwon kept, the lake and the peak
    compressed); drawn frame as Pair's, +s toward `toward`"""

    def __init__(self, XA, rA, toward, k, bw=BLEND):
        self.XA = np.asarray(XA, float)
        self.rA, self.k, self.bw = rA, k, bw
        d = np.asarray(toward, float) - self.XA
        self.ax = d / np.hypot(*d)
        self.perp = np.array([self.ax[1], -self.ax[0]])

    def x_to_u(self, X):
        """drawn position of a real point (exact inverse along the ray: h is monotonic)"""
        d = np.asarray(X, float) - self.XA
        R = float(np.hypot(*d))
        lo, hi = 0.0, R
        for _ in range(60):
            m = 0.5 * (lo + hi)
            if h_of(m, self.rA, self.k, self.bw) < R:
                lo = m
            else:
                hi = m
        s = 0.5 * (lo + hi) / max(R, 1e-9)
        return float(d @ self.ax) * s, float(d @ self.perp) * s

    def u_to_x(self, us, ut):
        us, ut = np.asarray(us, float), np.asarray(ut, float)
        rho = np.hypot(us, ut)
        self.last_shape = rho.shape
        f = np.where(rho > 1e-9, h_of(rho, self.rA, self.k, self.bw) / np.maximum(rho, 1e-9), 1.0)
        x = self.XA[0] + f * (us * self.ax[0] + ut * self.perp[0])
        z = self.XA[1] + f * (us * self.ax[1] + ut * self.perp[1])
        return x, z, scale_weight(rho, self.rA, self.bw)


## THE LANDMARK LENS (owner, 2026-12-04, "try it": 1:20 between towns, Abora's cone at 1:7 with the d heights). A landmark
## is {'name', 'X': real centre, 'R': real radius, 'k': its own factor, 'ver': its height version}: R real metres round it
## are drawn at 1:k_L (R / k_L drawn wide), then a blend band (drawn) to the world's k.
## THE CONSTRUCTION, fold-free by proof. The map runs real -> drawn as a sum of radial terms, one per footprint or landmark:
##     F(x) = (x - X_A) / k + sum_f (hinv_f(R_f) - R_f / k) * dir_f,     R_f = |x - X_f|, dir_f its unit vector,
## hinv_f the inverse of that centre's h (h_lens: k_in inside r, k beyond r + bw). Each term's Jacobian is
## (1/h'_f - 1/k) dir dir^T + ((hinv_f - R/k) / R) (I - dir dir^T): symmetric, both factors >= 0 (h' <= k, hinv >= R/k).
## So J = I / k + (positive semidefinite) is symmetric positive definite everywhere: F is the gradient of a strictly convex
## function, hence one to one. No fold, whatever the spacing of towns and landmarks. With no landmark F is One's map exactly.
## A magnifier cannot be local in the plane: a lens takes its room by pushing the land round it outward by up to
## (k - k_L)(r + bw/2) / k drawn metres, a push whose sideways stretch fades as 1/distance. A town's footprint is held 1:1
## by freezing each lens term across it (the term's value at the town's centre inside the footprint, blended back across
## its band); the check proves the map stays fold-free with the freeze. The heights: a lens's own version inside R, the
## world's beyond R + LENS_HEIGHT_BAND real metres, blended between.
LENS_BLEND = 800.0
LENS_HEIGHT_BAND = 3000.0


def _hinv_table(r, k_in, k, bw):
    rho = np.linspace(0.0, r + bw, int((r + bw) / 0.25) + 2)
    return rho, h_lens(rho, r, k_in, k, bw)


def _hinv(R, tab, r, k_in, k, bw):
    rho, h = tab
    c = r + 0.5 * bw
    far = (R + (k - k_in) * c) / k
    return np.where(R <= h[-1], np.interp(R, h, rho), far)


def _hprime_inv(R, tab, r, k_in, k, bw):
    """1 / h'(hinv(R)): drawn metres per real metre, radially"""
    rho = _hinv(R, tab, r, k_in, k, bw)
    t = np.clip((rho - r) / bw, 0.0, 1.0)
    return 1.0 / (k_in + (k - k_in) * t * t * (3.0 - 2.0 * t))


class Lensed:
    """One's map (town A at a factor k) with landmark lenses. u_to_x gives real x, z and the town's footprint weight;
    lens_w the heights' weight per lens (1 inside R, 0 beyond R + LENS_HEIGHT_BAND)"""

    def __init__(self, XA, rA, toward, k, landmarks, bw=BLEND, lens_bw=LENS_BLEND, freeze=True):
        self.base = One(XA, rA, toward, k, bw)
        self.XA, self.rA, self.k, self.bw = self.base.XA, rA, k, bw
        self.ax, self.perp = self.base.ax, self.base.perp
        self.lens_bw, self.hand, self.freeze = lens_bw, 0.0, freeze
        self.cent = [dict(X=self.XA, r=rA, kin=1.0, bw=bw, tab=_hinv_table(rA, 1.0, k, bw), core=rA, out=float(h_of(rA + bw, rA, k, bw)))]
        self.band_out_A = float(h_of(rA + bw, rA, k, bw))       # Erehwon's band's outer edge, real metres
        self.L = []
        for lm in landmarks:
            r = float(lm['R']) / float(lm['k'])
            lb = float(lm.get('bw', lens_bw))      # a landmark's own hand-over width (drawn metres), else the default
            c = dict(X=np.asarray(lm['X'], float), r=r, kin=float(lm['k']), bw=lb, tab=_hinv_table(r, float(lm['k']), k, lb),
                     core=float(lm['R']), out=float(h_lens(r + lb, r, float(lm['k']), k, lb)))
            self.cent.append(c)
            self.L.append(dict(lm, X=c['X'], r=r, kL=float(lm['k']), bw=lb))
        if self.L:
            self.lens_bw = self.L[0]['bw']          # the first lens's, for the bake's reach and its report
        # a centre's freeze never reaches into another's core: where it did (Abora's 9.5 km lens, whose band runs out to 20 km
        # real, over Erehwon's footprint 17.5 km from the summit) the two freezes fought and the footprint lost its 1:1
        for c in self.cent:
            for o in self.cent:
                if o is not c:
                    c['out'] = max(c['core'] + 1.0, min(c['out'], float(np.hypot(*(c['X'] - o['X']))) - o['core']))
        self.F0 = np.zeros(2)
        self.F0 = self._F(self.XA[0:1], self.XA[1:2])[:, 0]
        for L in self.L:
            L['U'] = np.array(self.x_to_u(L['X']))
            L['Dc'] = float(np.hypot(*L['U']))

    def _term(self, c, x, z):
        dx, dz = x - c['X'][0], z - c['X'][1]
        R = np.hypot(dx, dz)
        m = _hinv(R, c['tab'], c['r'], c['kin'], self.k, c['bw']) - R / self.k
        f = np.where(R > 1e-9, m / np.maximum(R, 1e-9), 0.0)
        return f * dx, f * dz

    def _F(self, x, z):
        """real -> drawn as a real-frame vector. Each centre (the town, each lens) holds every other centre's term at its
        value at its own centre over its core (the town's footprint, the lens's R), blended back across its band: so a
        footprint is drawn 1:1 and a lens at exactly 1:k_L, whatever pushes the others make"""
        x, z = np.asarray(x, float), np.asarray(z, float)
        vx, vz = (x - self.XA[0]) / self.k, (z - self.XA[1]) / self.k
        ws = []
        if self.freeze:
            for c in self.cent:
                Rc = np.hypot(x - c['X'][0], z - c['X'][1])
                ws.append(1.0 - smoothstep(c['core'], c['out'], Rc))
        for gi, g in enumerate(self.cent):
            tx, tz = self._term(g, x, z)
            if self.freeze:
                for fi, c in enumerate(self.cent):
                    if fi == gi:
                        continue
                    t0x, t0z = self._term(g, c['X'][0:1], c['X'][1:2])
                    tx, tz = tx * (1.0 - ws[fi]) + t0x[0] * ws[fi], tz * (1.0 - ws[fi]) + t0z[0] * ws[fi]
            vx, vz = vx + tx, vz + tz
        return np.stack([vx - self.F0[0], vz - self.F0[1]])

    def x_to_u(self, X):
        v = self._F(np.array([X[0]], float), np.array([X[1]], float))[:, 0]
        return float(v @ self.ax), float(v @ self.perp)

    def forward(self, x, z):
        v = self._F(x, z)
        return v[0] * self.ax[0] + v[1] * self.ax[1], v[0] * self.perp[0] + v[1] * self.perp[1]

    def u_to_x(self, us, ut, iters=60):
        us, ut = np.asarray(us, float), np.asarray(ut, float)
        x, z, _ = self.base.u_to_x(us, ut)
        self.last_shape = self.base.last_shape
        # the drawn point as a real-frame vector (the drawn frame is the real one rotated)
        gx, gz = us * self.ax[0] + ut * self.perp[0], us * self.ax[1] + ut * self.perp[1]
        e = 0.5
        for _ in range(iters):
            v = self._F(x, z)
            rx, rz = v[0] - gx, v[1] - gz
            vx1 = self._F(x + e, z)
            vz1 = self._F(x, z + e)
            a, b = (vx1[0] - v[0]) / e, (vz1[0] - v[0]) / e
            c, d = (vx1[1] - v[1]) / e, (vz1[1] - v[1]) / e
            det = a * d - b * c
            sx = (d * rx - b * rz) / det
            sz = (-c * rx + a * rz) / det
            # damped: never more than 4 km real a step
            n = np.hypot(sx, sz)
            lim = np.minimum(1.0, 4000.0 / np.maximum(n, 1e-9))
            x, z = x - sx * lim, z - sz * lim
            if float(np.max(np.hypot(rx, rz))) < 1e-4:
                break
        self.residual = float(np.max(np.hypot(*(self._F(x, z) - np.stack([gx, gz])))))
        RA = np.hypot(x - self.XA[0], z - self.XA[1])
        self.lens_w = [1.0 - smoothstep(float(L['R']), float(L['R']) + float(L.get('hbw', LENS_HEIGHT_BAND)), np.hypot(x - L['X'][0], z - L['X'][1])) for L in self.L]
        return x, z, smoothstep(self.rA, self.band_out_A, RA)


## THE WORLD MAP (X1-C, the owner's pick of 2026-12-04: the 1:30 world, Abora's 1:4 lens). Lensed's construction with every
## place of the town table as a centre: F(x) = (x - X0) / k + sum_c term_c(x), each footprint's term h_of (1:1 inside r), each
## lens's h_lens, every other centre's term frozen across a centre's core. The drawn frame is the real one, unrotated, and
## Erehwon's centre is drawn where it really is (the anchor), so drawn metres share the sphere's frame and only the
## distances shrink. Plain numbers and arrays; the town table and the lens set are the caller's (world_map.py).
class World:
    """centres: [{'id', 'X': real centre, 'r': footprint (real metres, 1:1), 'kin': 1}] plus lenses
    [{'id', 'X', 'R': real radius, 'k': its own factor, 'ver', 'bw', optional 'hbw', 'base', 'kh'}]; k the world's factor; anchor the centre id drawn in place"""

    def __init__(self, towns, lenses, k, anchor, bw=BLEND, lens_bw=LENS_BLEND, freeze=True):
        self.k, self.bw, self.freeze = float(k), bw, freeze
        self.cent = []
        for t in towns:
            r = float(t['r'])
            self.cent.append(dict(id=t['id'], X=np.asarray(t['X'], float), r=r, kin=1.0, bw=bw, lens=False,
                                  tab=_hinv_table(r, 1.0, self.k, bw), core=r, out=float(h_of(r + bw, r, self.k, bw))))
        for lm in lenses:
            kin = float(lm['k'])
            r = float(lm['R']) / kin
            lb = float(lm.get('bw', lens_bw))
            hbw = float(lm.get('hbw', LENS_HEIGHT_BAND))
            kh = float(lm.get('kh', kin))
            self.cent.append(dict(id=lm['id'], X=np.asarray(lm['X'], float), r=r, kin=kin, kh=kh, bw=lb, hbw=hbw,
                                  vbase=lm.get('base'), lens=True, ver=lm['ver'],
                                  R=float(lm['R']), tab=_hinv_table(r, kin, self.k, lb), core=float(lm['R']),
                                  out=float(h_lens(r + lb, r, kin, self.k, lb)), match=None,
                                  _match_spec=(lm.get('match_world'), float(lm.get('snap_cell', 0.0)))))
        # a centre's freeze never reaches into another's core (Lensed: the two freezes fought)
        for c in self.cent:
            for o in self.cent:
                if o is not c:
                    D = float(np.hypot(*(c['X'] - o['X'])))
                    c['out'] = max(c['core'] + 1.0, min(c['out'], D - o['core']))
        # each term's value at each other centre (the frozen values)
        n = len(self.cent)
        self.T0 = np.zeros((n, n, 2))
        for gi, g in enumerate(self.cent):
            for ci, c in enumerate(self.cent):
                if gi != ci:
                    tx, tz = self._term(g, c['X'][0:1], c['X'][1:2])
                    self.T0[gi, ci] = (tx[0], tz[0])
        ids = [c['id'] for c in self.cent]
        # the anchor: a centre's id, or a real point (x, z) drawn in place (the world with no held footprint: owner, 2026-12-04)
        self.X0 = self.cent[ids.index(anchor)]['X'].copy() if isinstance(anchor, str) else np.asarray(anchor, float).copy()
        self.F0 = np.zeros(2)
        self.F0 = self._F(self.X0[0:1], self.X0[1:2])[:, 0] - self.X0
        if self.freeze:
            any_match = False
            for c in self.cent:
                ref_w, snap = c.get('_match_spec', (None, 0.0))
                if ref_w is None:
                    continue
                xc = c['X']
                f_here = self._F(xc[0:1], xc[1:2])[:, 0]
                f_ref = ref_w.forward(xc[0:1], xc[1:2])[:, 0]
                shift = f_here - f_ref
                snap_d = (np.round(shift / snap) * snap - shift) if snap > 0.0 else np.zeros(2)
                c['match'] = (ref_w, f_ref, snap_d)
                any_match = True
            if any_match:
                self.F0 = np.zeros(2)
                self.F0 = self._F(self.X0[0:1], self.X0[1:2])[:, 0] - self.X0

    def _term(self, c, x, z):
        dx, dz = x - c['X'][0], z - c['X'][1]
        R = np.hypot(dx, dz)
        m = _hinv(R, c['tab'], c['r'], c['kin'], self.k, c['bw']) - R / self.k
        f = np.where(R > 1e-9, m / np.maximum(R, 1e-9), 0.0)
        return f * dx, f * dz

    def _F(self, x, z):
        """Lensed._F's rule exactly (each term blended to its frozen value by every other centre's freeze, in order), the
        freezes evaluated only where they are under way"""
        x, z = np.atleast_1d(np.asarray(x, float)), np.atleast_1d(np.asarray(z, float))
        vx, vz = (x - self.X0[0]) / self.k, (z - self.X0[1]) / self.k
        fr = []
        if self.freeze:
            for c in self.cent:
                Rc = np.hypot(x - c['X'][0], z - c['X'][1])
                idx = np.nonzero(Rc < c['out'])
                fr.append((idx, 1.0 - smoothstep(c['core'], c['out'], Rc[idx])))
        for gi, g in enumerate(self.cent):
            tx, tz = self._term(g, x, z)
            if self.freeze:
                for ci, (idx, w) in enumerate(fr):
                    if ci == gi or w.size == 0:
                        continue
                    tx[idx] = tx[idx] * (1.0 - w) + self.T0[gi, ci, 0] * w
                    tz[idx] = tz[idx] * (1.0 - w) + self.T0[gi, ci, 1] * w
            vx, vz = vx + tx, vz + tz
        if self.freeze:
            for ci, c in enumerate(self.cent):
                m = c.get('match')
                if m is None:
                    continue
                idx, w = fr[ci]
                if w.size == 0:
                    continue
                ref_w, f_ref, snap_d = m
                rf = ref_w.forward(x[idx], z[idx])
                vx[idx] = vx[idx] + w * ((rf[0] - f_ref[0]) - (x[idx] - c['X'][0]) / c['kin'] + snap_d[0])
                vz[idx] = vz[idx] + w * ((rf[1] - f_ref[1]) - (z[idx] - c['X'][1]) / c['kin'] + snap_d[1])
        return np.stack([vx - self.F0[0], vz - self.F0[1]])

    def forward(self, x, z):
        """real -> drawn (metres in the sphere's frame)"""
        return self._F(x, z)

    def jacobian(self, x, z, e=0.5):
        v = self._F(x, z)
        vx, vz = self._F(np.asarray(x, float) + e, z), self._F(x, np.asarray(z, float) + e)
        return (vx[0] - v[0]) / e, (vz[0] - v[0]) / e, (vx[1] - v[1]) / e, (vz[1] - v[1]) / e

    def inverse(self, u, v, x0=None, z0=None, iters=80, tol=1e-4):
        """drawn -> real by damped Newton from (x0, z0), else from the forward map of a coarse real grid read backwards (the
        footprints' pushes move the drawn world by kilometres, so the plain k:1 map is no start)"""
        u, v = np.asarray(u, float), np.asarray(v, float)
        if x0 is None:
            x0, z0 = self._start(u, v)
        x, z = np.array(x0, float), np.array(z0, float)
        for _ in range(iters):
            f = self._F(x, z)
            rx, rz = f[0] - u, f[1] - v
            if float(np.max(np.hypot(rx, rz))) < tol:
                break
            a, b, c, d = self.jacobian(x, z)
            det = a * d - b * c
            sx, sz = (d * rx - b * rz) / det, (-c * rx + a * rz) / det
            n = np.hypot(sx, sz)
            lim = np.minimum(1.0, 8000.0 / np.maximum(n, 1e-9))
            x, z = x - sx * lim, z - sz * lim
        self.residual = float(np.max(np.hypot(*(self._F(x, z) - np.stack([u, v])))))
        return x, z

    def _start(self, u, v, cell=2000.0, pad=60000.0):
        from scipy.interpolate import griddata
        if not any(not c['lens'] for c in self.cent):
            # no held footprint: the plain k:1 map about the anchor is within a lens's push of the answer
            return self.X0[0] + (u - self.X0[0]) * self.k, self.X0[1] + (v - self.X0[1]) * self.k
        if getattr(self, '_grid', None) is None:
            xs = [c['X'][0] for c in self.cent]
            zs = [c['X'][1] for c in self.cent]
            gx, gz = np.meshgrid(np.arange(min(xs) - pad, max(xs) + pad, cell), np.arange(min(zs) - pad, max(zs) + pad, cell))
            d = self._F(gx.ravel(), gz.ravel())
            self._grid = (np.stack([d[0], d[1]], 1), gx.ravel(), gz.ravel())
        D, gx, gz = self._grid
        q = np.stack([u.ravel(), v.ravel()], 1)
        x = griddata(D, gx, q, method='linear')
        z = griddata(D, gz, q, method='linear')
        bad = np.isnan(x)
        if bad.any():
            x[bad] = griddata(D, gx, q[bad], method='nearest')
            z[bad] = griddata(D, gz, q[bad], method='nearest')
        return x.reshape(u.shape), z.reshape(u.shape)

    def weights(self, x, z):
        """the height weights at real points: the footprint weight (0 inside the nearest footprint, 1 past its band) with that
        footprint's index (for its seat), and each lens's weight (1 inside R, 0 past R + LENS_HEIGHT_BAND)"""
        x, z = np.asarray(x, float), np.asarray(z, float)
        wf = np.ones(x.shape)
        sel = np.full(x.shape, -1)
        lw = {}
        for ci, c in enumerate(self.cent):
            Rc = np.hypot(x - c['X'][0], z - c['X'][1])
            if c['lens']:
                lw[c['id']] = 1.0 - smoothstep(c['R'], c['R'] + float(c.get('hbw', LENS_HEIGHT_BAND)), Rc)
            else:
                wc = smoothstep(c['core'], float(h_of(c['r'] + self.bw, c['r'], self.k, self.bw)), Rc)
                m = wc < wf
                wf[m], sel[m] = wc[m], ci
        return wf, sel, lw


def world_lens_height(H, base, ver, wk, c):
    """a lens's own drawn height on a World map: when `c` names a local real datum `vbase` (e.g. Lake Qiblai's -1685 m for
    Strongbow's scarp), relief is measured from that datum's drawn world height so the shoreline meets the world with 0 step"""
    kh = float(c.get('kh', c['kin']))
    vb = c.get('vbase', c.get('base'))
    H = np.asarray(H, float)
    if vb is None:
        return base + height_version(H - base, c['ver'], kh)
    vb = float(vb)
    base_d = base + float(height_version(np.array(vb - base), ver, wk))
    return base_d + height_version(H - vb, c['ver'], kh)


def lens_heights(H, base, w, k, ver, lens, lens_w, seat=None):
    """heights on a Lensed map: the world's version at k outside every lens, a lens's own version at its own k inside it,
    blended by its weight"""
    out = heights(H, base, w, ver, k, seat)
    for L, wl in zip(lens, lens_w):
        vb = L.get('base', L.get('vbase'))
        kh = float(L.get('kh', L.get('kL', L.get('k', k))))
        if vb is None:
            lh = heights(H, base, w, L['ver'], kh, seat)
        else:
            vb = float(vb)
            base_d = base + float(height_version(np.array(vb - base), ver, k))
            lh = base_d + height_version(np.asarray(H, float) - vb, L['ver'], kh)
        out = out * (1.0 - wl) + lh * wl
    return out


def height_version(z, ver, k, z0=1000.0, z1=2500.0, P=0.62):
    """F(z): z the height over the base; see the module's docstring"""
    z = np.asarray(z, float)
    if ver == 'a' or k == 1.0:
        return z.copy()
    if ver == 'b':
        return z / k
    s = 1.0 / math.sqrt(k)
    if ver == 'c':
        return z * s
    if ver == 'd':
        # F' = s below z0, s + (P - s) * smoothstep(z0, z1, z) above; F integrated in closed form
        t = np.clip((z - z0) / (z1 - z0), 0.0, 1.0)
        band = (z1 - z0) * (t ** 3 - 0.5 * t ** 4)
        return s * z + (P - s) * (band + np.maximum(z - z1, 0.0))
    raise ValueError(ver)


def heights(H, base, w, ver, k, seat=None):
    """drawn heights: real heights H over `base`, the version applied by the footprint weight w (0: the town's own). A
    footprint keeps its own relief 1:1 but rides with its seat: inside it H' = base + F(seat - base) + (H - seat), so a town
    800 m over the base is not left on a plinth above the scaled land round it (the fort's 685 m step at k 7, version b)"""
    z = H - base
    out = height_version(z, ver, k)
    if seat is None:
        inner = z
    else:
        zs = np.asarray(seat, float) - base
        inner = height_version(zs, ver, k) + (z - zs)
    return base + inner + w * (out - inner)


def curve_table(spec=CURVE, gaps=(1000, 2000, 3500, 5000, 8000, 12000, 16000, 25000, 34000, 55000, 65000, 100000)):
    rows = []
    for g in gaps:
        d = gap_scale(g, spec)
        rows.append((g, d, g / d))
    return rows


if __name__ == '__main__':
    for g, d, k in curve_table():
        print('gap %6.1f km -> %5.2f km  (1:%.1f)' % (g / 1000, d / 1000, k))
    for v in 'abcd':
        print(v, [round(float(height_version(np.array(3000.0), v, 7.0)), 0), round(float(height_version(np.array(3000.0), v, 13.0)), 0)])
