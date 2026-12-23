"""leather: the hero's boots and belt, modelled as distance fields round the body he has, so they fit him and nothing of him shows.

A field is easy to work like leather: grow it off the foot, close it over the toes, press creases into the ankle, wrap a strap
round it, set it on a sole. Marching cubes makes the mesh; the bones and weights come from the skin beneath.

python leather.py <body.glb> <anims.glb> <out.npz> [<sim_idle.npz (dress.py): the tunica the belt goes over>]
"""
import sys
import numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter, map_coordinates, distance_transform_edt
from skimage.measure import marching_cubes
import herolib as H
import pattern as Pt
import stage as St


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def smax(a, b, k):
    return -smin(-a, -b, k)


def sdf(P, T, X):
    """signed distance from points X to the surface (P, T); inside or out by the winding number, which an open edge does not upset"""
    import igl
    P, T, X = (np.asfortranarray(P.astype('f8')), np.asfortranarray(T.astype('i8')), np.asfortranarray(X.astype('f8')))
    return igl.signed_distance(X, P, T, sign_type=igl.SIGNED_DISTANCE_TYPE_FAST_WINDING_NUMBER)[0]


def noise3(X, f, seed):
    r = np.random.RandomState(seed); g = r.uniform(-1, 1, (32, 32, 32))
    return map_coordinates(g, ((X * f) % 32).T, order=1, mode='grid-wrap')


def boot(st, side, h=.0019):
    b = st.b; s = 1 if side == 'Left' else -1; J = b.world()[:, :3, 3]
    kn, an, tb = J[b.ix[side + 'Leg']], J[b.ix[side + 'Foot']], J[b.ix[side + 'ToeBase']]
    dom = np.isin(st.dom, [b.ix[side + k] for k in ('Leg', 'Foot', 'ToeBase')] + [i for i, n in enumerate(b.joints) if n.startswith(side + 'Toe')])
    P = st.P; keep = dom[st.T].any(1) & (P[st.T][:, :, 1].min(1) < .46); T = st.T[keep]
    top = .366
    mid = an[0] - s * .022
    lo = np.array([mid - .105, -.022, -.112]); hi = np.array([mid + .105, top + .02, .268])
    n = np.ceil((hi - lo) / h).astype(int); ax = [lo[i] + np.arange(n[i]) * h for i in range(3)]
    X = np.stack(np.meshgrid(*ax, indexing='ij'), -1).reshape(-1, 3)
    d = sdf(P, T, X).reshape(n)
    # close over the toes and the hollow of the ankle: out by r, then back by less
    def grow(d, r):
        o = distance_transform_edt(d > 0) * h - distance_transform_edt(d <= 0) * h
        return o - r
    a = grow(d, .013)
    a = distance_transform_edt(a > 0) * h - distance_transform_edt(a <= 0) * h + .0088       # 4 mm of leather and sock over the skin
    full = grow(d, .027); full = distance_transform_edt(full > 0) * h - distance_transform_edt(full <= 0) * h + .0222    # over the toes one smooth cap
    zz = X[:, 2].reshape(n); k = ss(tb[2] - .025, tb[2] + .025, zz); a = a * (1 - k) + full * k
    a = gaussian_filter(a, .0026 / h)
    Y = X.reshape(*n, 3); x, y, z = Y[..., 0] - an[0], Y[..., 1], Y[..., 2]
    # the foot in the boot is fuller at the toe than the toes are
    # the shaft: follows the calf, a little looser at the top
    a -= .0098 * ss(.200, .264, y)                                                             # and room in it for the trouser
    # creases where the ankle works: soft rings that break up, deepest across the instep
    front = ss(-.03, .05, z - an[2])
    w = np.exp(-((y - .118 - .30 * (z - an[2]).clip(0, .08)) / .036) ** 2)
    q = noise3(X, 21., 3).reshape(n) * 1.1 + noise3(X, 9., 5).reshape(n) * 1.4
    ph = (y - .55 * (z - an[2])) * 2 * np.pi / .0205 + q * 1.7 + .9 * np.sin(np.arctan2(x, z - an[2]) * 2 + s)
    a += w * (.0021 + .0014 * front) * (np.sin(ph) + .35 * np.sin(2.1 * ph + 1.)) * (.65 + .35 * q.clip(-1, 1))
    w2 = np.exp(-((y - .235) / .06) ** 2)                                                      # and a few long soft ones in the shaft
    a += w2 * .0011 * np.sin(y * 2 * np.pi / .034 + 1.6 * q + 1.3 * np.sin(np.arctan2(x, z - an[2]) + 1.))
    th = np.arctan2(x * s, z - an[2] + .012)                                                    # round the leg: 0 front, + outward
    # stitched seam up the back and the vamp's edge across the instep
    seam = np.exp(-(np.abs(np.abs(th) - np.pi) * .045 / .0022) ** 2) * ss(.05, .07, y); a -= .0009 * seam
    vamp = y - (.088 + .40 * (z - tb[2] + .035)); a -= .0013 * ss(.0015, -.0015, -vamp) * ss(.03, .055, z) * ss(.16, .12, y)
    # two straps wound round the ankle and shin, and one over the instep
    def strap(coord, half, lift):
        return lift * ss(half, half - .0022, np.abs(coord))
    st1 = strap(y - (.176 + .016 * np.sin(th + .5)), .0095, .0046); st2 = strap(y - (.268 + .020 * np.sin(-th + .3)), .0095, .0046)
    st3 = strap(y - (.105 + .030 * np.sin(th * 1. - 1.2) + .030 * ss(.02, .09, z)), .0090, .0042)
    band = np.maximum(np.maximum(st1, st2), st3)
    a -= band; pinch = np.exp(-((y - .176) / .02) ** 2) + np.exp(-((y - .268) / .02) ** 2); a += .0016 * pinch
    # the top edge: cut, with a rolled binding
    lip = np.exp(-((y - (top - .006)) / .0045) ** 2); a -= .0022 * lip
    hollow = np.maximum(a + .0042, .300 - y)                                                   # open at the top: the trouser goes in
    a = smax(a, y - top - .008 * np.cos(th), .004)
    a = smax(a, -hollow, .0008)
    # the sole: the boot's own outline from above, a welt wider than the upper, a stacked heel
    k0 = int((.030 - lo[1]) / h); k1 = int((.012 - lo[1]) / h)
    foot = np.minimum.reduce([a[:, k, :] for k in range(k1, k0 + 1)])
    f2 = distance_transform_edt(foot > 0) * h - distance_transform_edt(foot <= 0) * h
    f2 = gaussian_filter(f2, .003 / h)[:, None, :]
    toe = .006 * ss(tb[2] + .01, tb[2] + .09, z)                                                # toe spring
    sole = smax(f2 - .0042, np.maximum(-(y + .0125 - toe), y - .0035 - toe), .0022)
    heel = smax(smax(f2 - .0030, z - (an[2] - .008), .003), np.maximum(-(y + .0165), y + .004), .0018)
    a = smax(a, -(y - .001 - toe), .002)
    d = np.minimum(np.minimum(a, sole), heel)
    d[:, -1, :] = np.maximum(d[:, -1, :], h)
    V, F, _, _ = marching_cubes(d, 0., spacing=(h, h, h)); V += lo
    F = F[:, ::-1] if np.einsum('ij,ij->', np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), V[F].mean(1) - V.mean(0)) < 0 else F
    i = np.round((V - lo) / h).astype(int); i = np.minimum(i, n - 1)
    t = tuple(i.T)
    # what the shader needs at each point: 0 upper, 1 strap, 2 sole; and how deep in a crease it sits
    part = np.where((V[:, 1] < .0045 + toe[t]) & (np.minimum(sole, heel)[t] < a[t] + .0006), 2., np.where(band[t] > .0012, 1., 0.))
    blur = gaussian_filter(d, .006 / h); cav = np.clip(.5 + (map_coordinates(blur, ((V - lo) / h).T, order=1)) * 160, 0, 1)
    lipm = lip[t]
    return V, F, part, cav, lipm, seam[t]


def simplify(V, F, keep, A):
    """Quadric collapse through Blender, attributes carried over from the nearest point."""
    import bpy
    me = bpy.data.meshes.new('m'); me.from_pydata(V.tolist(), [], F.tolist()); o = bpy.data.objects.new('m', me); bpy.context.scene.collection.objects.link(o)
    m = o.modifiers.new('d', 'DECIMATE'); m.ratio = keep; m.use_collapse_triangulate = True
    dg = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(dg).to_mesh()
    v = np.zeros(len(e.vertices) * 3); e.vertices.foreach_get('co', v); v = v.reshape(-1, 3)
    e.calc_loop_triangles(); f = np.zeros(len(e.loop_triangles) * 3, 'i4'); e.loop_triangles.foreach_get('vertices', f); f = f.reshape(-1, 3)
    bpy.data.objects.remove(o); _, i = cKDTree(V).query(v)
    return v, f, [a[i] for a in A]


def belt(st, tunic, h=.0014):
    """A belt over the gathered tunic, with a bronze buckle, its loose end tucked down, and a pouch. tunic: its points in the rest pose."""
    y0, tall, thick = 1.075, .021, .0021
    m = np.abs(tunic[:, 1] - y0) < .016
    c = tunic[m][:, [0, 2]]; mid = np.array([0., (c[:, 1].min() + c[:, 1].max()) / 2])
    a = np.arctan2(c[:, 0] - mid[0], c[:, 1] - mid[1]); r = np.linalg.norm(c - mid, axis=1)
    A = np.linspace(-np.pi, np.pi, 257)[:-1]; R = np.zeros(256)
    for i, q in enumerate(A):                                              # as a belt lies: over the crests, not into the folds
        w = np.abs((a - q + np.pi) % (2 * np.pi) - np.pi) < .16; R[i] = np.percentile(r[w], 88) if w.any() else np.nan
    R = np.where(np.isnan(R), np.nanmean(R), R); f = np.fft.rfft(R); f[9:] = 0; R = np.fft.irfft(f, 256) + .0042
    P = np.stack([mid[0] + R * np.sin(A), mid[1] + R * np.cos(A)], 1)
    Tn = np.roll(P, -1, 0) - np.roll(P, 1, 0); Tn /= np.linalg.norm(Tn, axis=1, keepdims=True); N = np.stack([Tn[:, 1], -Tn[:, 0]], 1); N *= np.sign((N * (P - mid)).sum(1, keepdims=True))
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.vstack([P, P[:1]]), axis=0), axis=1))]
    # section: a strap with rounded edges
    k = 20; t = np.linspace(0, 2 * np.pi, k + 1)[:-1]; e = 5.
    sx = np.sign(np.cos(t)) * np.abs(np.cos(t)) ** (2 / e) * thick; sy = np.sign(np.sin(t)) * np.abs(np.sin(t)) ** (2 / e) * tall
    sag = .004 * np.cos(A) + .003 * np.sin(2 * A + .7)
    V = (np.concatenate([P, np.zeros((256, 1))], 1)[:, None, [0, 2, 1]] + N[:, None, [0]] * sx[None, :, None] * [1, 0, 0] + N[:, None, [1]] * sx[None, :, None] * [0, 0, 1]
         + (y0 + sag)[:, None, None] * [0, 1, 0] + sy[None, :, None] * [0, 1, 0]).reshape(-1, 3)
    I = np.arange(256)[:, None]; J = np.arange(k)[None]
    q = np.stack([I * k + J, I * k + (J + 1) % k, ((I + 1) % 256) * k + (J + 1) % k, ((I + 1) % 256) * k + J], -1).reshape(-1, 4)
    F = np.vstack([q[:, [0, 1, 2]], q[:, [0, 2, 3]]])
    C = V[F]; 
    if np.einsum('ij,ij->', np.cross(C[:, 1] - C[:, 0], C[:, 2] - C[:, 0]), C.mean(1) - np.array([mid[0], y0, mid[1]])) < 0:
        F = F[:, ::-1]
    UV = np.stack([np.repeat(s[:-1], k), np.tile(sy, 256)], 1)
    out = [(V, F, np.zeros(len(V)), UV)]                                    # part 0 strap leather, 1 bronze, 2 pouch leather

    def frame(ang):
        i = int(np.argmin(np.abs(A - ang))); return np.array([P[i, 0], y0 + sag[i], P[i, 1]]), np.array([Tn[i, 0], 0, Tn[i, 1]]) * (1 if Tn[i] @ [np.cos(ang), -np.sin(ang)] > 0 else -1), np.array([N[i, 0], 0, N[i, 1]])

    def sculpt(fn, o, t_, n_, box, part, h):
        lo, hi = np.array(box, 'f8'); m_ = np.ceil((hi - lo) / h).astype(int) + 1
        X = np.stack(np.meshgrid(*[lo[i] + np.arange(m_[i]) * h for i in range(3)], indexing='ij'), -1)
        d = fn(X[..., 0], X[..., 1], X[..., 2]); v, f, _, _ = marching_cubes(d, 0., spacing=(h,) * 3); v += lo
        c_ = v[f]
        if np.einsum('ij,ij->', np.cross(c_[:, 1] - c_[:, 0], c_[:, 2] - c_[:, 0]), c_.mean(1) - v.mean(0)) < 0:
            f = f[:, ::-1]
        w = o + v[:, :1] * t_ + v[:, 1:2] * [0, 1, 0] + v[:, 2:] * n_
        if np.dot(np.cross(t_, [0, 1, 0]), n_) < 0:
            f = f[:, ::-1]
        out.append((w, f, np.full(len(w), float(part)), v[:, :2]))
    # the buckle: a cast loop on a riveted plate, its tongue lying across it
    o, t_, n_ = frame(.10)

    def buckle(x, y, z):
        box = lambda px, py, w_, h_, r: np.sqrt(np.maximum(np.abs(px) - w_ + r, 0) ** 2 + np.maximum(np.abs(py) - h_ + r, 0) ** 2) + np.minimum(np.maximum(np.abs(px) - w_ + r, np.abs(py) - h_ + r), 0) - r
        wide = .0035 + .0010 * ss(.004, .020, x)                                              # heavier where the tongue rests
        loop = np.sqrt(box(x - .004, y, .0185, .0265, .0125) ** 2 + (z - .0062) ** 2) - wide
        u = np.clip((x + .016) / .046, 0, 1); lie = .0062 + .0052 * np.sin(u * 2.2)            # up over the loop's far side
        ton = np.maximum(np.sqrt((y / 1.3) ** 2 + (z - lie) ** 2) - (.0030 - .0011 * u), np.maximum(-.0165 - x, x - .0290))
        eye = np.maximum(np.sqrt((x + .0145) ** 2 + (z - .0062) ** 2) - .0046, np.abs(y) - .0055)      # the tongue's own loop round the bar
        face = box(x + .0375, y, .0185, .0175, .0045); plate = smax(face, np.abs(z - .0024) - .0016, .0009); rim = np.sqrt((face + .0014) ** 2 + (z - .0040) ** 2) - .0010
        riv = np.minimum.reduce([np.sqrt((x - q_) ** 2 + (y - r_) ** 2 + ((z - .0036) * 1.5) ** 2) - .0024 for q_, r_ in ((-.050, -.0110), (-.050, .0110), (-.0265, -.0110), (-.0265, .0110))])
        boss = np.sqrt((x + .0385) ** 2 + y ** 2 + ((z - .0030) * 1.9) ** 2) - .0056
        return smin(np.minimum(np.minimum(loop, ton), eye), np.minimum(np.minimum(smin(plate, rim, .0008), riv), boss), .0006)
    sculpt(buckle, o, t_, n_, ((-.060, -.034, -.003), (.034, .034, .018)), 1, .0009)

    # the loose end: through the ring and down over the belt
    def tail(x, y, z):
        c_ = .0055 + .0035 * np.sin(np.clip(-y / .15, 0, 1) * 2.4) + .001; xc = x - .004 - .012 * ss(.0, -.16, y)
        d = np.maximum(np.abs(z - c_) - .0014, np.abs(xc) - .0165 + .004 * ss(-.145, -.165, y)); return smax(smax(d, -(y + .172) + np.abs(xc) * .45, .002), y - .017, .002)
    o2, t2, n2 = frame(.26); sculpt(tail, o2, t2, n2, ((-.03, -.185, -.004), (.04, .022, .02)), 0, .0012)

    # a pouch on the right hip: soft sides, a flap, a toggle
    def pouch(x, y, z):
        w_ = .050 + .010 * ss(-.02, -.10, y); dp = .026 * ss(.0, -.075, y) + .010
        bx = np.abs(x) - w_ + .012; by = np.abs(y + .062) - .062 + .012; bz = np.abs(z - dp * .5 - .004) - dp * .5 + .012 * .5
        d = np.sqrt(np.maximum(bx, 0) ** 2 + np.maximum(by, 0) ** 2 + np.maximum(bz * 1.3, 0) ** 2) + np.minimum(np.maximum(np.maximum(bx, by), bz), 0) - .012
        d = d + .0011 * np.sin(x * 190 + 2.5 * np.sin(y * 60)) * ss(-.02, -.09, y)
        edge = -.070 + .30 * np.abs(x) ** 1.35 * 3.2; fl = d - .0026; fl = np.maximum(fl, edge - y); fl = smax(fl, -(z - .003), .001)
        tog = np.sqrt((x) ** 2 * .35 + (y + .060) ** 2 + (z - dp - .0085) ** 2) - .0048
        lp = np.maximum(np.maximum(np.abs(x) - .013, np.abs(y - .002) - .030), np.abs(np.abs(z - .0035) - .0065) - .0016)
        return np.minimum(np.minimum(np.minimum(d, fl), tog), lp + .0004)
    o3, t3, n3 = frame(-1.02); sculpt(pouch, o3, t3, n3, ((-.08, -.150, -.014), (.08, .045, .062)), 2, .0017)
    return out


def at_rest(st, sim):
    """The tunica as it hangs on him standing, carried back to the rest pose by the trunk's bones."""
    Z = np.load(sim, allow_pickle=True); f = int(Z['keep'][0][1]); m = st.mats(Z['q'][f], Z['t'][f]); X = Z['tunica'][f - int(Z['start'])].astype('f8')
    g = Pt.tunica(h=.0118); u = np.zeros(g.n); u[g.of] = np.abs(g.UV[:, 0]); X = X[u < .372]     # not the sleeves: at rest they hang beside the belt
    J, W = st.weights(X, np.isin(st.dom, [st.b.ix[k] for k in ('Hips', 'Spine', 'Spine1', 'Spine2')]), 8, st.verts(m)); return st.unskin(st.blend(m, J, W), X)


def main(body, anims, out, tunic=None):
    st = St.Stage(body, anims); O = {}
    if tunic:
        V = at_rest(st, tunic); parts = belt(st, V); n = 0; B = [[], [], [], []]
        for v, f, p, uv in parts:
            for l, x in zip(B, (v, f + n, p, uv)):
                l.append(x)
            n += len(v)
        V, F, part, uv = np.vstack(B[0]), np.vstack(B[1]), np.concatenate(B[2]), np.vstack(B[3])
        hip = np.isin(st.dom, [st.b.ix[k] for k in ('Hips', 'Spine', 'Spine1')])
        lift = V.copy(); lift[:, 1] = np.clip(V[:, 1], 1.05, 1.10)              # whatever hangs from the belt goes with the belt
        J, W = st.weights(lift, hip, 24)
        O.update(belt_V=V, belt_F=F, belt_J=J, belt_W=W, belt_a=np.c_[part, uv]); print('belt', len(V), 'points', len(F), 'triangles')
    for side in ('Left', 'Right'):
        V, F, part, cav, lip, seam = boot(st, side); n0 = len(F)
        V, F, (part, cav, lip, seam) = simplify(V, F, 15000 / len(F), [part, cav, lip, seam])
        leg = np.isin(st.dom, [st.b.ix[side + k] for k in ('Leg', 'Foot', 'ToeBase')])
        J, W = st.weights(V, leg)
        O.update({side + '_V': V, side + '_F': F, side + '_J': J, side + '_W': W, side + '_a': np.stack([part, cav, lip, seam], 1)})
        print(side, 'boot', n0, '->', len(F), 'triangles, y', V[:, 1].min().round(3), V[:, 1].max().round(3))
    np.savez(out, **O)


if __name__ == '__main__':
    main(*sys.argv[1:5])
