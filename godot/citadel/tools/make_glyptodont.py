"""THE STABLE'S BEASTS, their heads and their feet (2026-12-28): modelled as solids that run into one another, with the folds pressed into them, cut into faces, and the faces
thinned out where nothing happens. Writes ../data/art/glyptodont.bin, which cd_beast.gd reads. The shells are drawn in Godot (cd_guard_stable.gd): only what is hide is made here.

    python3 make_glyptodont.py [name ...]        head shut calf calfshut fore hind   (all of them take a minute and a half)

Axes: the head's begin where the neck does, +z forward, +y up; a leg's stand on the ground, its toes to +z. Metres.
What a point is, is written where other things have their picture: u, how open it lies (0 at the bottom of a fold, 1 on a ridge); v, what it is of (0 hide, 1 horn, -1 bare and wet)."""
import heapq, os, struct, sys
import numpy as np

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
A = lambda *q: np.array(q, float)


def ln(p):
    return np.sqrt((p * p).sum(-1))


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def both(a, b, k):
    """two solids that grow together over a breadth k"""
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def less(a, b, k):
    return -both(-a, b, k)


def egg(p, c, r):
    q = (p - c) / r
    k0 = ln(q)
    return k0 * (k0 - 1) / np.maximum(ln(q / r), 1e-9)


def block(p, c, h, r):
    q = np.abs(p - c) - (h - r)
    return ln(np.maximum(q, 0)) + np.minimum(q.max(-1), 0) - r


def rod(p, a, b, ra, rb):
    t = np.clip(((p - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)
    return ln(p - a - t[:, None] * (b - a)) - (ra + (rb - ra) * t)


def turned(p, c, x, y):
    """into a frame whose first two axes are about x and y"""
    x = x / ln(x)
    n = np.cross(x, y)
    n = n / ln(n)
    return (p - c) @ np.stack([x, np.cross(n, x), n], 1)


def hexes(u, v, a, b):
    """how far to the middle of one's own plate, and how far to its edge: rows b apart, plates a wide, every other row put over by half"""
    d1 = np.full(u.shape, 9.0)
    d2 = np.full(u.shape, 9.0)
    j0 = np.round(v / b)
    for dj in (-1, 0, 1):
        j = j0 + dj
        off = 0.5 * a * (np.mod(j, 2))
        i0 = np.round((u - off) / a)
        for di in (-1, 0, 1):
            d = np.hypot(u - off - (i0 + di) * a, v - j * b)
            d2 = np.where(d < d1, d1, np.minimum(d2, d))
            d1 = np.minimum(d1, d)
    return d1, (d2 - d1) * 0.5


def ridged(x):
    """folds: wide and round, with a sharp bottom between them (0 at the bottom, 1 on top)"""
    return np.abs(np.sin(np.pi * x)) ** 0.55


def noise(p, f, seed):
    q = p * f + seed * 7.31
    s = np.sin(q[:, 0] * 1.0 + 1.7 * np.sin(q[:, 1] * 0.9 + seed)) + np.sin(q[:, 1] * 1.13 + 1.9 * np.sin(q[:, 2] * 0.8 + 2.0 * seed)) + np.sin(q[:, 2] * 0.94 + 1.6 * np.sin(q[:, 0] * 1.1 - seed))
    return s / 3.0


# --------------------------------------------------------------------- the head
def head(p, shut=False, calf=False, what=False):
    p = p.copy()
    p[:, 0] = np.abs(p[:, 0])
    if calf:      # the same, with less nose
        p[:, 2] = np.where(p[:, 2] < 0.22, p[:, 2], 0.22 + (p[:, 2] - 0.22) / 0.83)
        p[:, 1] = p[:, 1] / np.where(p[:, 1] < 0, 0.93, 1.0)
    x, y, z = p.T
    # skull, face, snout
    d = egg(p, A(0, .055, .13), A(.300, .295, .28))
    d = both(d, block(p, A(0, -.005, .40), A(.185, .222, .26), .125), .10)
    d = both(d, block(p, A(0, -.030, .60), A(.158, .158, .120), .095), .07)
    d = both(d, egg(p, A(0, .040, .700), A(.142, .098, .052)), .035)
    # jaw and lips
    d = both(d, block(p, A(0, -.268, .35), A(.132, .072, .25), .058), .040)
    d = both(d, egg(p, A(0, -.276, .560), A(.094, .050, .046)), .035)
    d = both(d, egg(p, A(0, -.140, .650), A(.150, .058, .080)), .030)
    # the cheekbone, and the flange of it that comes down over the jaw: nothing else alive has one
    d = both(d, rod(p, A(.205, .005, .335), A(.186, -.215, .372), .072, .044), .085)
    d = both(d, rod(p, A(.222, .012, .335), A(.262, .010, .09), .056, .056), .080)
    d = both(d, egg(p, A(.180, -.140, .16), A(.140, .205, .17)), .065)
    # what overhangs the eye
    d = both(d, rod(p, A(.115, .192, .460), A(.240, .142, .300), .040, .034), .075)
    # throat and neck
    d = both(d, egg(p, A(0, -.285, .07), A(.175, .135, .26)), .07)
    rn = np.hypot(x / .292, (y + .018) / .335)
    d = both(d, np.maximum(np.maximum((rn - 1) * .30, -z - .36), z - .14), .06)
    # the eye: a hole, and what closes over it
    e = A(.238, .082, .372)
    ax = A(.88, .10, .46) / ln(A(.88, .10, .46))
    q = turned(p, e, np.cross(A(0, 1, 0), ax), A(0, 1, 0))      # (first axis along the slit, forward; second up; third out)
    far = np.hypot(q[:, 0], q[:, 1])
    d = less(d, ln(p - (e + ax * .030)) - .040, .022)
    big = 1.18 if calf else 1.0
    for s, r, lid in ((1, .0088, (.0185, .0305) if not shut else (.003, .024)), (-1, .0072, (.0140, .0220) if not shut else (.004, .024))):
        u = q[:, 0] / (.040 * big)
        arc = np.sqrt(np.maximum(0, 1 - np.clip(u, -1, 1) ** 2))
        for n, hh in enumerate(lid):      # the lid's edge, and a fold behind it
            v = s * hh * big * arc - (.004 if s < 0 else 0)
            out = .0265 * big * np.sqrt(np.maximum(.10, 1 - (u * .82) ** 2 - (hh / .036) ** 2 * .8)) - .002 * n
            line = np.sqrt((q[:, 1] - v) ** 2 + (q[:, 2] - out) ** 2 + (np.maximum(np.abs(u) - 1, 0) * .04) ** 2)
            d = both(d, line - r * (1.0 if n == 0 else 1.25), .010)
    if shut:
        d = both(d, ln(p - e) - .0290, .006)
        d = d + .006 * np.exp(-((q[:, 1] + .006 * (1 - (q[:, 0] / .04) ** 2) + .004) / .0035) ** 2) * (far < .045) * (q[:, 2] > 0)
    # ears, no longer than a hand, laid back
    q2 = turned(p, A(.268, .150, .050), A(.30, -.34, -.89), A(.82, .52, -.12))
    ear = egg(q2, A(.010, .062, 0), A(.062, .098, .026))
    ear = less(ear, egg(q2, A(.014, .070, .026), A(.044, .076, .027)), .010)
    d = both(d, ear, .030)
    # folds: round the neck, round the eye, over the nose, in the corner of the mouth
    ang = np.arctan2(y + .02, x)
    fold = ridged((z + .055 * np.sin(ang * 1.5 + .6) + .018 * np.sin(ang * 5 + z * 9) + .4) / .072)
    side = 1 - step(.02, .15, z - .10 * step(0, .5, y) + .12 * step(-.05, -.35, y))
    d = d + .020 * (1 - fold) * side
    f = ridged((far * (1 + .10 * np.sin(np.arctan2(q[:, 1], q[:, 0]) * 3 + 1)) - .052) / .0195)
    d = d + .0052 * (1 - f) * step(.046, .056, far) * (1 - step(.085, .125, far)) * step(-.02, .01, q[:, 2])
    f = ridged((z + .10 * x * x / .02 * .25 + .012 * np.sin(x * 34 + 1)) / .030)
    d = d + .0050 * (1 - f) * step(.44, .52, z) * (1 - step(.62, .665, z)) * step(.02, .09, y)
    ym = -.204 - .072 * np.clip((.70 - z) / .32, 0, 1.4) ** 1.6 + .006 * np.cos(np.clip(x / .1, -np.pi, np.pi))
    lips = step(.345, .43, z)
    d = d + .015 * np.exp(-((y - ym) / .0060) ** 2) * lips
    d = d - .0070 * np.exp(-((y - ym - .024) / .013) ** 2) * lips - .0045 * np.exp(-((y - ym + .022) / .012) ** 2) * lips
    corner = np.hypot(z - .375, y + .282)
    d = d + .0065 * (1 - ridged((corner - .012) / .021)) * step(.095, .055, corner) * step(.02, .07, x)
    # nostrils: a comma each, with a swollen edge
    a = np.arctan2(y - .052, np.maximum(x - .066, -.2))
    un = ((x - .070) * .80 + (y - .050) * .60) / .021
    vn = (-(x - .070) * .60 + (y - .050) * .80) / .034
    qn = un * un + (vn - .25 * un * un) ** 2
    front = step(.60, .68, z)
    d = d + .052 * np.exp(-qn ** 1.35) * front
    d = d - .0085 * np.exp(-((np.sqrt(qn) - 1.62) / .42) ** 2) * front
    d = d + .008 * np.exp(-(x / .010) ** 2) * step(.62, .69, z) * step(.075, .02, y) * step(-.19, -.10, y)      # and the furrow from the nose down to the lip
    # it was not made with a ruler
    d = d - .0070 * noise(p, 15, 1) - .0040 * noise(p, 34, 2)
    # its cap: plates of bone, as on the shell, from the neck to between the eyes
    inside = 1 - ((np.abs(x) / .235) ** 2.3 + (np.abs(z - .150) / .335) ** 2.6)
    m = step(0, .11, inside) * step(.09, .17, y)
    d1, edge = hexes(x * 1.06, z + .02, .094, .083)
    soft = .55 if calf else 1.0
    d = d - .021 * m + m * soft * (.0125 * (1 - step(0, .013, edge)) - .0085 * np.exp(-(d1 / .016) ** 2) + .0040 * np.exp(-((d1 - .027) / .006) ** 2))
    if not what:
        return d
    kind = step(.25, .75, m)
    wet = np.maximum(np.exp(-(qn / 5.0) ** 2) * front, .8 * np.exp(-((y - ym) / .016) ** 2) * lips)
    wet = np.maximum(wet, .9 * step(.052, .036, far) * step(-.01, .01, q[:, 2]))
    return np.where(kind > wet, kind, -wet)


# ----------------------------------------------------------------------- a foot
def leg(p, hind=False, what=False):
    x, y, z = p.T
    Y = [-.02, .05, .11, .18, .29, .42, .56, .70, .88]
    Q = [.232, .240, .222, .200, .186, .194, .222, .262, .300] if not hind else [.250, .258, .236, .210, .200, .214, .246, .286, .320]
    r = np.interp(y, Y, Q)
    a = np.arctan2(x, z)
    lean = .035 * np.sin(np.clip(y, 0, .9) * 3.2) * (-1 if hind else 1)      # (the knee goes forward, the hock back)
    d = (np.hypot(x / 1.0, (z - lean) / 1.10) - r) * .93
    d = np.maximum(d, y - .92)
    d = both(d, egg(p, A(0, .045, .035), A(.252 if not hind else .268, .066, .275)), .050)
    d = both(d, egg(p, A(0, .56, .115 if not hind else -.13), A(.12, .13, .11)), .10)
    d = np.maximum(d, -y)
    # folds over the ankle and the knee, deeper in front
    way = y + .030 * np.sin(a * 2 + .5) + .013 * np.sin(a * 5 + y * 18) - .045 * np.cos(a)
    f = ridged(way / .058)
    d = d + (.0135 + .0060 * np.cos(a)) * (1 - f) * step(.10, .16, y) * (1 - .55 * step(.33, .42, y) + .55 * step(.44, .54, y)) * (1 - step(.66, .80, y))
    d = d - .0080 * noise(p, 13, 3) - .0045 * noise(p, 31, 4)
    # the nails are hoofs
    nails = np.full(y.shape, 9.0)
    n = 5 if hind else 4
    for i in range(n):
        t = (i - (n - 1) / 2) * (.52 if hind else .60)
        big = 1.0 - .16 * abs(i - (n - 1) / 2) / ((n - 1) / 2)
        c = A(np.sin(t) * (.248 if hind else .236), .040 * big, .035 + np.cos(t) * (.262 if hind else .254))
        q = turned(p, c, A(np.cos(t), 0, -np.sin(t)), A(0, .90, -.42 * np.cos(t)))
        nails = np.minimum(nails, both(egg(q, A(0, 0, 0), A(.056 * big, .060 * big, .040)), 9.0, .001) + .0020 * (1 - ridged(q[:, 1] / .013)))
        d = less(d, egg(q, A(0, .004, .004), A(.062 * big, .068 * big, .046)), .010)
    hide = d
    d = np.maximum(np.minimum(hide, nails), -y)
    if not what:
        return d
    return np.where(nails < hide, 1.0, 0.0)


# ------------------------------------------------------- from a solid to its faces
def grad(f, v, e):
    g = np.zeros_like(v)
    for i in range(3):
        o = np.zeros(3)
        o[i] = e
        g[:, i] = f(v + o) - f(v - o)
    return g / (2 * e)


def nets(f, lo, hi, h):
    n = np.ceil((hi - lo) / h).astype(int) + 1
    ax = [lo[i] + h * np.arange(n[i]) for i in range(3)]
    F = np.empty(n, np.float32)
    yy, zz = np.meshgrid(ax[1], ax[2], indexing='ij')
    for i in range(0, n[0], 8):
        xs = ax[0][i:i + 8]
        P = np.stack([np.repeat(xs, yy.size), np.tile(yy.ravel(), len(xs)), np.tile(zz.ravel(), len(xs))], 1)
        F[i:i + 8] = f(P).reshape(len(xs), n[1], n[2])
    m = n - 1
    pos = np.zeros((*m, 3), np.float32)
    cnt = np.zeros(m, np.int8)
    C = [(a, b, c) for a in (0, 1) for b in (0, 1) for c in (0, 1)]
    at = lambda q: F[q[0]:q[0] + m[0], q[1]:q[1] + m[1], q[2]:q[2] + m[2]]
    for q in C:
        for i in range(3):
            if q[i]:
                continue
            w = tuple(1 if j == i else q[j] for j in range(3))
            a, b = at(q), at(w)
            cut = (a < 0) != (b < 0)
            t = np.where(cut, a / np.where(cut, a - b, 1), 0)
            for j in range(3):
                pos[..., j] += np.where(cut, q[j] + (t if j == i else 0), 0)
            cnt += cut
    act = cnt > 0
    ix = np.full(m, -1, np.int64)
    ix[act] = np.arange(act.sum())
    v = (pos[act] / cnt[act][:, None] + np.argwhere(act)) * h + lo
    quads = []
    for i in range(3):
        j, k = (i + 1) % 3, (i + 2) % 3
        s = [slice(1, -1)] * 3
        s[i] = slice(0, -1)
        e = [slice(1, -1)] * 3
        e[i] = slice(1, None)
        cut = np.argwhere((F[tuple(s)] < 0) != (F[tuple(e)] < 0))
        cut += np.array([0 if q == i else 1 for q in range(3)])
        o = np.zeros(3, int)
        c = []
        for a, b in ((-1, -1), (0, -1), (0, 0), (-1, 0)):
            o[:] = 0
            o[j], o[k] = a, b
            c.append(ix[tuple((cut + o).T)])
        quads.append(np.stack(c, 1))
    q = np.concatenate(quads)
    return v.astype(float), q


def thin(v, t, want):
    """takes away the edges that are missed least, one after the other, until only so many faces are left"""
    n = len(v)
    a, b, c = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]
    nn = np.cross(b - a, c - a)
    ar = ln(nn)
    nn = nn / np.maximum(ar, 1e-15)[:, None]
    pl = np.concatenate([nn, -(nn * a).sum(1)[:, None]], 1)
    K = (pl[:, :, None] * pl[:, None, :]) * ar[:, None, None]
    Q = np.zeros((n, 4, 4))
    for i in range(3):
        np.add.at(Q, t[:, i], K)
    # (what lies close together stays together: a little of the distance to where a point was)
    V = [tuple(q) for q in v]
    Q = [q for q in Q]
    T = [list(q) for q in t]
    of = [set() for _ in range(n)]
    for i, q in enumerate(T):
        for j in q:
            of[j].add(i)
    alive = [True] * len(T)
    ver = [0] * n

    def cost(i, j):
        q = Q[i] + Q[j]
        best = None
        for p in (V[i], V[j], tuple((V[i][s] + V[j][s]) * .5 for s in range(3))):
            h = np.array((p[0], p[1], p[2], 1.0))
            e = float(h @ q @ h)
            if best is None or e < best[0]:
                best = (e, p)
        l = sum((V[i][s] - V[j][s]) ** 2 for s in range(3))
        return best[0] + 2e-8 * l, best[1]
    edges = np.unique(np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), 1), axis=0)
    # the first costs all at once
    i, j = edges.T
    QQ = np.array(Q)
    q = QQ[i] + QQ[j]
    best = np.full(len(edges), 1e9)
    bp = np.zeros((len(edges), 3))
    for p in (v[i], v[j], (v[i] + v[j]) * .5):
        h = np.concatenate([p, np.ones((len(p), 1))], 1)
        e = np.einsum('ni,nij,nj->n', h, q, h)
        m = e < best
        best[m] = e[m]
        bp[m] = p[m]
    best += 2e-8 * ((v[i] - v[j]) ** 2).sum(1)
    heap = [(float(best[s]), int(i[s]), int(j[s]), 0, 0, tuple(bp[s])) for s in range(len(edges))]
    heapq.heapify(heap)
    left = len(T)
    while left > want and heap:
        e, i, j, vi, vj, p = heapq.heappop(heap)
        if ver[i] != vi or ver[j] != vj or not of[i] or not of[j]:
            continue
        shared = of[i] & of[j]
        if len(shared) != 2:
            continue
        ni = {s for f in of[i] for s in T[f]} - {i, j}
        nj = {s for f in of[j] for s in T[f]} - {i, j}
        if len(ni & nj) != 2:
            continue
        ok = True
        for w in (i, j):
            for f in of[w]:
                if f in shared:
                    continue
                q = [V[s] for s in T[f]]
                r = [p if s == w else V[s] for s in T[f]]
                n0 = _n(q)
                n1 = _n(r)
                l0 = (n0[0] ** 2 + n0[1] ** 2 + n0[2] ** 2) ** .5
                l1 = (n1[0] ** 2 + n1[1] ** 2 + n1[2] ** 2) ** .5
                if l1 < 1e-10 or n0[0] * n1[0] + n0[1] * n1[1] + n0[2] * n1[2] < .35 * l0 * l1:
                    ok = False
                    break
            if not ok:
                break
        if not ok:
            continue
        for f in shared:
            alive[f] = False
            for s in T[f]:
                of[s].discard(f)
        for f in of[j]:
            T[f] = [i if s == j else s for s in T[f]]
            of[i].add(f)
        of[j] = set()
        V[i] = p
        Q[i] = Q[i] + Q[j]
        ver[i] += 1
        left -= 2
        for s in {s for f in of[i] for s in T[f]} - {i}:
            c, pp = cost(i, s)
            heapq.heappush(heap, (c, i, s, ver[i], ver[s], pp))
    keep = np.array([q for q, a in zip(T, alive) if a])
    used, back = np.unique(keep, return_inverse=True)
    return np.array(V)[used], back.reshape(-1, 3)


def _n(q):
    a, b, c = q
    ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    wx, wy, wz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
    return uy * wz - uz * wy, uz * wx - ux * wz, ux * wy - uy * wx


def bristles(f, seed, n):
    """stiff hairs, as an armadillo has them: along the jaw, on the cheeks, between the plates; each two narrow faces, seen from both sides"""
    rng = np.random.default_rng(seed)
    v, nn, t = [], [], []
    while len(t) < n * 6:
        p = A(rng.uniform(-.30, .30), rng.uniform(-.38, .30), rng.uniform(.05, .66))
        out = A(p[0], p[1] + .02, (p[2] - .40) * .25)
        out /= ln(out)
        s = np.linspace(.55, .0, 90)
        q = A(0, -.02, p[2]) + s[:, None] * out
        d = f(q)
        i = np.argmax(d < 0)
        if i == 0:
            continue
        at = q[i]
        g = grad(f, at[None], .004)[0]
        g /= ln(g)
        if at[1] > .10 and rng.random() < .55 or abs(at[1]) < .12 and rng.random() < .6:
            continue
        long = rng.uniform(.030, .085) * (1.35 if at[1] < -.22 else 1.0)
        a = g + A(rng.normal(0, .25), -.35 + rng.normal(0, .2), .25 + rng.normal(0, .25))
        a /= ln(a)
        side = np.cross(a, A(0, .2, 1))
        side /= ln(side)
        w = .0016
        m = at + a * long * .55 + A(0, -.05 * long, 0)
        e = at + a * long + A(0, -.32 * long, 0)
        b = len(v)
        v += [at - side * w - g * .004, at + side * w - g * .004, m + side * w * .7, m - side * w * .7, e]
        nn += [g] * 5
        t += [(b, b + 1, b + 2), (b, b + 2, b + 3), (b + 3, b + 2, b + 4), (b, b + 2, b + 1), (b, b + 3, b + 2), (b + 3, b + 4, b + 2)]
    return np.array(v), np.array(nn), np.array(t)


PARTS = {
    'head': (lambda p, w=False: head(p, what=w), A(-.42, -.46, -.40), A(.42, .40, .80), .0062, 13000),
    'shut': (lambda p, w=False: head(p, shut=True, what=w), A(-.42, -.46, -.40), A(.42, .40, .80), .0062, 12000),
    'calf': (lambda p, w=False: head(p, calf=True, what=w), A(-.42, -.46, -.40), A(.42, .40, .74), .0062, 9000),
    'calfshut': (lambda p, w=False: head(p, shut=True, calf=True, what=w), A(-.42, -.46, -.40), A(.42, .40, .74), .0062, 8000),
    'fore': (lambda p, w=False: leg(p, what=w), A(-.40, -.02, -.44), A(.40, .96, .44), .0085, 4600),
    'hind': (lambda p, w=False: leg(p, hind=True, what=w), A(-.42, -.02, -.44), A(.42, .96, .46), .0085, 5000),
}


def seen(nm, c):
    if nm.startswith(('fore', 'hind')):      # nobody sees its sole, nor where it goes into the shell
        return (c[:, 1] > .004) & (c[:, 1] < .715)
    return c[:, 2] > -.345


def make(nm):
    f, lo, hi, h, want = PARTS[nm]
    v, q = nets(f, lo, hi, h)
    d1 = ln(v[q[:, 0]] - v[q[:, 2]])
    d2 = ln(v[q[:, 1]] - v[q[:, 3]])
    t = np.where((d1 < d2)[:, None, None], q[:, [0, 1, 2, 0, 2, 3]].reshape(-1, 2, 3), q[:, [0, 1, 3, 1, 2, 3]].reshape(-1, 2, 3)).reshape(-1, 3)
    for _ in range(2):      # back on to the solid
        g = grad(f, v, .002)
        v = v - np.clip(f(v)[:, None] / np.maximum((g * g).sum(1), .2)[:, None], -h * .5, h * .5) * g
    g = grad(f, v, .003)
    n = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
    flip = (n * g[t].mean(1)).sum(1) > 0      # (the front of a face goes round with the clock)
    t[flip] = t[flip][:, [0, 2, 1]]
    t = t[seen(nm, v[t].mean(1))]
    used, back = np.unique(t, return_inverse=True)
    v, t = v[used], back.reshape(-1, 3)
    full = len(t)
    v, t = thin(v, t, want)
    g = grad(f, v, .0045)
    n = g / np.maximum(ln(g), 1e-9)[:, None]
    open_ = sum(np.clip(f(v + n * s) / s, 0, 1) for s in (.010, .026, .060)) / 3
    kind = f(v, True)
    print(nm, full, '->', len(t), 'faces', len(v), 'points', v.min(0).round(3), v.max(0).round(3))
    return v, n, np.stack([open_, kind], 1), t


def write(parts):
    b = bytearray(b'KGLY') + struct.pack('<I', len(parts))
    for nm, (v, n, u, t) in parts.items():
        lo, size = v.min(0), np.maximum(np.ptp(v, 0), 1e-6)
        b += nm.encode().ljust(8, b'\0') + struct.pack('<II6f', len(v), len(t), *lo, *size)
        b += np.round((v - lo) / size * 65535).astype('<u2').tobytes()
        b += np.concatenate([np.round(n * 127), np.zeros((len(n), 1))], 1).astype('i1').tobytes()
        b += np.round(np.clip(u, -1, 1) * 127).astype('i1').tobytes()
        b += t.astype('<u2').tobytes()
        b += b'\0' * (-len(b) % 4)
    open(os.path.join(OUT, 'glyptodont.bin'), 'wb').write(b)
    print('glyptodont.bin', len(b) // 1024, 'KB')


def one(nm):
    if nm.startswith('hair'):
        v, n, t = bristles(PARTS['calf' if nm == 'hairc' else 'head'][0], 5, 130 if nm == 'hairc' else 260)
        return nm, (v, n, np.tile(A(.6, 0), (len(v), 1)), t)
    return nm, make(nm)


if __name__ == '__main__':
    import multiprocessing
    names = sys.argv[1:] or [*PARTS, 'hair', 'hairc']
    with multiprocessing.Pool(3) as pool:
        write(dict(pool.map(one, names, chunksize=1)))
