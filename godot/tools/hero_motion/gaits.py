"""gaits: clean loops from the retargeted takes: a standing idle, and five gaits from a stroll to a run on one phase clock
(0 = the left heel comes down, .5 = the right), so the game can blend between neighbouring speeds without the feet arguing.

python gaits.py <captures folder> <body.glb> <anims.glb> <out.npz>
"""
import os
import sys
import numpy as np
import retarget as RT
from retarget import H, axis_rot, smooth, quats, mats
import stage

GAITS = [('stroll', '07_03'), ('walk', '07_01'), ('brisk', '08_03'), ('jog', '02_03'), ('run', '09_01')]
N = 64                                                        # samples a stride


def relaxed_hands(rt, curl=1.):
    """Fingers half closed, as they hang when no one thinks about them: more from first to little finger, thumb along."""
    b = rt.b; ix = b.ix; G = rt.G; P = G[:, :3, 3]; out = {}
    for s in ('Left', 'Right'):
        w, m = P[ix[s + 'Hand']], P[ix[s + 'HandMiddle1']]
        fwd = (m - w) / np.linalg.norm(m - w)
        across = P[ix[s + 'HandPinky1']] - P[ix[s + 'HandIndex1']]; across -= fwd * (across @ fwd); across /= np.linalg.norm(across)
        palm = np.array([0, -1., 0]); palm -= fwd * (palm @ fwd) + across * (palm @ across); palm /= np.linalg.norm(palm)
        flex = np.cross(fwd, palm)                             # about this, a finger turns from straight ahead toward the palm
        for k, (f, a) in enumerate((('Index', (22, 26, 16)), ('Middle', (29, 34, 20)), ('Ring', (35, 40, 24)), ('Pinky', (38, 42, 26)))):
            d = P[ix[s + 'Hand%s2' % f]] - P[ix[s + 'Hand%s1' % f]]; d /= np.linalg.norm(d)
            sp = np.arctan2(d @ across, d @ fwd)                # splay from the middle of the hand
            keep = (-3, 0, 2.5, 5)[k]
            for j in (1, 2, 3):
                n = s + 'Hand%s%d' % (f, j)
                if n not in ix:
                    continue
                g = G[ix[n], :3, :3]
                R = axis_rot(flex, np.radians(a[j - 1]) * curl)
                if j == 1:
                    R = R @ axis_rot(palm, (np.radians(keep) - sp) * (1 if np.cross(fwd, across) @ palm > 0 else -1))
                out[n] = stage.mat_quat(g.T @ R @ g)
        for j, a in ((1, 12), (2, 14), (3, 12)):
            n = s + 'HandThumb%d' % j
            if n in ix:
                g = G[ix[n], :3, :3]
                R = axis_rot(flex, np.radians(a) * curl) @ axis_rot(fwd, np.radians(14 if j == 1 else 0) * (1 if np.cross(across, palm) @ fwd > 0 else -1))
                out[n] = stage.mat_quat(g.T @ R @ g)
    return out


def tilt(Rg, i, ang, side):
    """turn bone i by ang (n,) about the horizontal axis `side` (n,3) in the world"""
    K = np.zeros((len(Rg), 3, 3)); K[:, 0, 1] = -side[:, 2]; K[:, 0, 2] = side[:, 1]; K[:, 1, 0] = side[:, 2]; K[:, 1, 2] = -side[:, 0]
    K[:, 2, 0] = -side[:, 1]; K[:, 2, 1] = side[:, 0]
    a = np.broadcast_to(ang, (len(Rg),))
    Rg[:, i] = (np.eye(3) + np.sin(a)[:, None, None] * K + (1 - np.cos(a))[:, None, None] * K @ K) @ Rg[:, i]


def calibrate(rt, Rg, root, gaze=-4.):
    """The takes' own zero errors: level the gaze and lay the sole flat in mid-stance (one constant a take, motion untouched)."""
    ix = rt.b.ix
    fw = Rg[:, ix['Hips']] @ rt.G[ix['Hips'], :3, :3].T[:, :] @ np.array([0, 0, 1.]); fw[:, 1] = 0; fw /= np.linalg.norm(fw, axis=1, keepdims=True)
    side = np.cross([0, 1., 0], fw)
    head = Rg[:, ix['Head']] @ rt.G[ix['Head'], :3, :3].T @ np.array([0, 0, 1.])
    p = np.degrees(np.arcsin(head[:, 1])).mean(); d = np.radians(p - gaze)
    tilt(Rg, ix['Neck'], d * .5, side); tilt(Rg, ix['Head'], d, side)
    log = {'gaze': round(float(p), 1)}
    P = rt.fk(Rg, root)
    for s in ('Left', 'Right'):
        f = ix[s + 'Foot']; F = Rg[:, f] @ rt.G[f, :3, :3].T; pit = np.degrees(np.arcsin(np.clip(F[:, 1, 2], -1, 1)))
        an, hp = P[:, f], P[:, ix[s + 'UpLeg']]
        under = np.abs(((an - hp) * fw).sum(1)) < .10
        low = an[:, 1] < np.percentile(an[:, 1], 35)
        m = under & low
        c = np.median(pit[m]) if m.sum() > 3 else 0
        fs = np.cross([0, 1., 0], F[:, :, 2]); fs /= np.linalg.norm(fs, axis=1, keepdims=True)
        tilt(Rg, f, np.radians(c), fs); log[s[0] + ' sole'] = round(float(c), 1)
        if s + 'ToeBase' in ix:
            tilt(Rg, ix[s + 'ToeBase'], np.radians(c), fs)
    return Rg, log


def straighten(Rg, root, a, b):
    """Turn and shift the take so the stretch a..b travels along +z from the origin, sideways drift and heading drift gone."""
    n = len(root); t = np.arange(n)
    xz = smooth(root[:, [0, 2]], 14)
    d = xz[b] - xz[a]; h = np.arctan2(d[0], d[1])
    v = np.gradient(xz, axis=0); hd = np.unwrap(np.arctan2(v[:, 0], v[:, 1])); hd = hd - hd[(a + b) // 2]
    k = np.polyfit(t[a:b], hd[a:b], 1)[0]                      # a slow curve is straightened by the same amount all along
    ang = -(h + k * (t - (a + b) / 2))
    c, s = np.cos(ang), np.sin(ang); R = np.zeros((n, 3, 3)); R[:, 0, 0] = c; R[:, 0, 2] = s; R[:, 1, 1] = 1; R[:, 2, 0] = -s; R[:, 2, 2] = c
    dv = np.gradient(root, axis=0); p = np.cumsum(np.einsum('nij,nj->ni', R, dv), 0); p[:, 1] = root[:, 1]
    Rg = np.einsum('nij,nbjk->nbik', R, Rg)
    f = np.polyfit(t[a:b], p[a:b, 0], 1); p[:, 0] -= np.polyval(f, t)
    return Rg, p


def find_loop(q, root, lo, hi):
    """The stretch whose end is most like its start in pose and in motion."""
    n = len(root); f = np.concatenate([q[:, k] * np.sign(q[:, k, 3:4]) * w for k, w in KEYS.items()], 1)
    f = np.c_[f, root[:, 1:2] * 6]; g = np.gradient(f, axis=0) * 8; f = np.c_[f, g]
    best = (1e9,)
    for a in range(2, n - lo - 2):
        for b in range(a + lo, min(n - 2, a + hi + 1)):
            e = ((f[a] - f[b]) ** 2).sum()
            if e < best[0]:
                best = (e, a, b)
    return best


def close(q, root, a, b, k):
    """A loop of frames a..b: over its last k frames it melts into the k frames that came before a."""
    n = b - a; Q = q[a:b].copy(); Rr = root[a:b].copy(); T = np.linspace(0, 1, n, endpoint=False)
    k = min(k, a)
    v = (root[b, 2] - root[a, 2])
    for i in range(k):
        w = (i + 1) / (k + 1); w = w * w * (3 - 2 * w); f = n - k + i
        Q[f] = H.slerp(q[a + f], q[a - k + i], w)
        p = root[a - k + i] + np.array([0, 0, v]); Rr[f] = root[a + f] * (1 - w) + p * w
    # whatever is left of the jump at the seam is spread along the whole loop
    d = root[a] + np.array([0, 0, v]) - (2 * Rr[-1] - Rr[-2]); d[2] = 0
    Rr += d * (T ** 2)[:, None]
    Rr[:, 2] -= root[a, 2]; Rr[:, 0] -= Rr[:, 0].mean()
    return Q, Rr, v


def phase_resample(Q, Rr, v, n_out, shift):
    n = len(Q); t = (np.arange(n_out) / n_out + shift) % 1. * n; i = np.floor(t).astype(int); f = t - i; j = (i + 1) % n
    q = np.stack([H.slerp(Q[i[k]], Q[j[k]], f[k]) for k in range(n_out)])
    lin = np.arange(n) / n * v; res = Rr.copy(); res[:, 2] -= lin
    r = res[i] * (1 - f)[:, None] + res[j] * f[:, None]
    return q, r


KEYS = {}


def world_from(rt, q, root):
    b = rt.b; n = len(q); G = np.tile(np.eye(3), (n, len(b.joints), 1, 1)); m = mats(q)
    for i, p in enumerate(b.parent):
        G[:, i] = m[:, i] if p < 0 else G[:, p] @ m[:, i]
    return G


def main(cap, body, anims, out):
    st = stage.Stage(body, anims); rt = RT.Retarget(st.b); ix = st.b.ix; hands = relaxed_hands(rt)
    for n, w in (('Hips', 2.), ('Spine1', 1.5), ('LeftUpLeg', 2.), ('RightUpLeg', 2.), ('LeftLeg', 1.5), ('RightLeg', 1.5), ('LeftArm', 1.), ('RightArm', 1.),
                 ('LeftForeArm', .7), ('RightForeArm', .7), ('LeftFoot', .7), ('RightFoot', .7)):
        KEYS[ix[n]] = w
    D = {}
    rest = rt.q.copy()
    for n, r in hands.items():
        rest[ix[n]] = H.quat_mul(rest[ix[n]], r)

    def finish(Rg):
        q = rt.locals(Rg)
        for n in hands:
            q[:, ix[n]] = rest[ix[n]]
        return q
    for g, take in GAITS:
        s = RT.load_cmu('%s/cmu60/%s.npz' % (cap, take)); Rg, root = rt.run(s); Rg, log = calibrate(rt, Rg, root)
        n = len(root); Rg, root = straighten(Rg, root, 8, n - 8)
        q = rt.locals(Rg)
        z = rt.fk(Rg, root)[:, ix['LeftFoot'], 2] - root[:, 2]
        per = {'stroll': (66, 80), 'walk': (58, 72), 'brisk': (56, 68), 'jog': (38, 52), 'run': (36, 48)}[g]
        e, a, b = find_loop(q, root, *per)
        Q, Rr, v = close(q, root, a, b, max(6, (b - a) // 4))
        T = (b - a) / 60.
        # phase nought: the left foot at its farthest forward
        G = world_from(rt, Q, Rr); zz = rt.fk(G, Rr)[:, ix['LeftFoot'], 2] - Rr[:, 2]; zz = smooth(np.r_[zz, zz, zz], 1.2)[len(zz):2 * len(zz)]
        sh = np.argmax(zz) / len(zz)
        Q, Rr = phase_resample(Q, Rr, v, N, sh)
        # pin the feet once more, on three rounds of the loop at its even speed, and keep the middle one
        q3 = np.tile(Q, (3, 1, 1)); r3 = np.tile(Rr, (3, 1)); r3[:, 2] += np.arange(3 * N) / N * v
        G3 = world_from(rt, q3, r3); G3, info = RT.plant(rt, G3, r3, dt=T / N, vmax=.55); G3 = RT.bend_toes(rt, G3, info)
        q3 = finish(G3); mid = slice(N, 2 * N); P = rt.fk(G3, r3)
        c = np.c_[info['Left'][mid], info['Right'][mid]]
        sl = [np.linalg.norm(np.diff(P[mid][:, ix[s + 'ToeBase']], axis=0)[c[1:, i] & c[:-1, i]], axis=1).max() * N / T * 100 / 60 if (c[1:, i] & c[:-1, i]).any() else 0 for i, s in enumerate(('Left', 'Right'))]
        D[g + '_q'] = q3[mid]; D[g + '_r'] = Rr; D[g + '_len'] = v; D[g + '_T'] = T; D[g + '_c'] = c
        k = np.abs(q3[mid][0] - q3[2 * N - 1]).max()
        print('%-7s %s  loop %d..%d err %.3f  %.2f s  %.2f m  %.2f m/s  gaze %s  soles %s %s  stance %.2f %.2f  toe slip %.2f %.2f cm/frame  seam %.3f' % (
            g, take, a, b, e, T, v, v / T, log['gaze'], log['L sole'], log['R sole'], c[:, 0].mean(), c[:, 1].mean(), sl[0], sl[1], k))
    s = RT.load_bvh('%s/raw/Neutral_ID.bvh' % cap); Rg, root = rt.run(s, 655, 1555); Rg, log = calibrate(rt, Rg, root, gaze=-2)
    fw = (Rg[:, ix['Hips']] @ rt.G[ix['Hips'], :3, :3].T)[:, :, 2].mean(0); h = -np.arctan2(fw[0], fw[2]); c, sn = np.cos(h), np.sin(h); Y = np.array([[c, 0, sn], [0, 1, 0], [-sn, 0, c]])
    Rg = Y @ Rg; root = (root - root.mean(0) * [1, 0, 1]) @ Y.T; q = rt.locals(Rg)
    e, a, b = find_loop(q[::3], root[::3], 170, 270); a *= 3; b *= 3
    k = min(60, a); Q, Rr, v = close(q, root, a, b, k)
    G = world_from(rt, Q, Rr); G, info = RT.plant(rt, G, Rr)
    D['idle_q'] = finish(G); D['idle_r'] = Rr; D['idle_T'] = (b - a) / 60.
    print('idle   Neutral_ID loop %d..%d err %.3f  %.1f s  gaze %s soles %s %s' % (a, b, e, (b - a) / 60, log['gaze'], log['L sole'], log['R sole']))
    D['joints'] = st.b.joints; D['parent'] = st.b.parent; D['rest'] = rest; D['t0'] = st.b.t0
    np.savez(out, **D)


if __name__ == '__main__':
    main(*sys.argv[1:5])
