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
