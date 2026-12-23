"""retarget: captured human motion (100STYLE, CC BY 4.0, see SOURCES.md) onto Krator's skeleton.

Both skeletons are first stood in the same pose, arms straight out and palms down. From there a captured limb's turn in the
world is the hero's limb's turn in the world, so posture comes over as the actor stood, whatever each rig calls zero.
The pelvis is scaled to the hero's leg, and the feet are then pinned to the ground while they carry weight.
"""
import os
import sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'hero_cloth'))
import herolib as H                                                                   # noqa: E402
from stage import rot_between, mat_quat                                               # noqa: E402

MAP = {'Hips': 'Hips', 'Spine': 'Chest', 'Spine1': 'Chest3', 'Spine2': 'Chest4', 'Neck': 'Neck', 'Head': 'Head'}
for _s in ('Left', 'Right'):
    MAP.update({_s + 'Shoulder': _s + 'Collar', _s + 'Arm': _s + 'Shoulder', _s + 'ForeArm': _s + 'Elbow', _s + 'Hand': _s + 'Wrist',
                _s + 'UpLeg': _s + 'Hip', _s + 'Leg': _s + 'Knee', _s + 'Foot': _s + 'Ankle', _s + 'ToeBase': _s + 'Toe'})


CMU = {'Hips': 'hip', 'Chest': 'abdomen', 'Chest2': 'abdomen', 'Chest3': 'chest', 'Chest4': 'chest', 'Neck': 'neck', 'Head': 'head'}
for _s in ('Left', 'Right'):
    _k = _s[0].lower()
    CMU.update({_s + 'Collar': _k + 'Collar', _s + 'Shoulder': _k + 'Shldr', _s + 'Elbow': _k + 'ForeArm', _s + 'Wrist': _k + 'Hand',
                _s + 'Hip': _k + 'Thigh', _s + 'Knee': _k + 'Shin', _s + 'Ankle': _k + 'Foot', _s + 'Toe': _k + 'Foot'})


def load_cmu(path):
    """A take read by read_fbx.py, under the names load_bvh gives (the CMU rig has no toes: they are bent in plant())."""
    Z = np.load(path); nm = [str(x) for x in Z['names']]; ks = list(CMU); j = [nm.index(CMU[k]) for k in ks]
    r = Z['rest'][j]; ix = {k: i for i, k in enumerate(ks)}; off = np.zeros((len(ks), 3))
    for s in ('Left', 'Right'):
        off[ix[s + 'Knee']] = r[ix[s + 'Knee']] - r[ix[s + 'Hip']]; off[ix[s + 'Ankle']] = r[ix[s + 'Ankle']] - r[ix[s + 'Knee']]
    return dict(names=ks, ix=ix, G=Z['G'][:, j], P=Z['P'][:, j], dt=1 / 60, off=off, notoe=True)


def load_bvh(path):
    names, parent, off, chan = [], [], [], []
    stack = []; end = False
    with open(path, encoding='ascii') as f:
        for line in f:
            w = line.split()
            if not w:
                continue
            if w[0] in ('ROOT', 'JOINT'):
                names.append(w[1]); parent.append(stack[-1] if stack else -1); off.append(None); chan.append(None); cur = len(names) - 1
            elif w[0] == 'End':
                end = True
            elif w[0] == '{':
                stack.append(-9 if end else cur)
            elif w[0] == '}':
                if stack.pop() == -9:
                    end = False
            elif w[0] == 'OFFSET' and not end:
                off[cur] = [float(x) for x in w[1:4]]
            elif w[0] == 'CHANNELS':
                chan[cur] = w[2:]
            elif w[0] == 'Frame' and w[1] == 'Time:':
                dt = float(w[2]); break
        D = np.loadtxt(f, dtype='f8')
    n = len(D); R = np.zeros((n, len(names), 3, 3)); pos = None; k = 0
    for j, c in enumerate(chan):
        r = np.tile(np.eye(3), (n, 1, 1)); p = np.zeros((n, 3))
        for ch in c:
            v = D[:, k]; k += 1
            if ch.endswith('position'):
                p[:, 'XYZ'.index(ch[0])] = v
            else:
                a = np.radians(v); ca, sa = np.cos(a), np.sin(a); ax = 'XYZ'.index(ch[0]); i, o = (ax + 1) % 3, (ax + 2) % 3
                q = np.zeros((n, 3, 3)); q[:, ax, ax] = 1; q[:, i, i] = ca; q[:, o, o] = ca; q[:, i, o] = -sa; q[:, o, i] = sa
                r = r @ q
        R[:, j] = r
        if j == 0:
            pos = p
    G = np.zeros_like(R); P = np.zeros((n, len(names), 3))
    for j, p in enumerate(parent):
        if p < 0:
            G[:, j] = R[:, j]; P[:, j] = pos
        else:
            G[:, j] = G[:, p] @ R[:, j]; P[:, j] = P[:, p] + (G[:, p] @ np.array(off[j]))
    return dict(names=names, ix={n: i for i, n in enumerate(names)}, G=G, P=P * .01, dt=dt, off=np.array(off) * .01)


def quats(M):
    """(...,3,3) -> xyzw"""
    m = M
    w = np.sqrt(np.maximum(0, 1 + m[..., 0, 0] + m[..., 1, 1] + m[..., 2, 2])) / 2
    x = np.sqrt(np.maximum(0, 1 + m[..., 0, 0] - m[..., 1, 1] - m[..., 2, 2])) / 2
    y = np.sqrt(np.maximum(0, 1 - m[..., 0, 0] + m[..., 1, 1] - m[..., 2, 2])) / 2
    z = np.sqrt(np.maximum(0, 1 - m[..., 0, 0] - m[..., 1, 1] + m[..., 2, 2])) / 2
    q = np.stack([np.copysign(x, m[..., 2, 1] - m[..., 1, 2]), np.copysign(y, m[..., 0, 2] - m[..., 2, 0]), np.copysign(z, m[..., 1, 0] - m[..., 0, 1]), w], -1)
    return q / np.linalg.norm(q, axis=-1, keepdims=True)


def mats(q):
    x, y, z, w = (q[..., i] for i in range(4))
    return np.stack([np.stack([1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], -1),
                     np.stack([2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], -1),
                     np.stack([2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)], -1)], -2)


def axis_rot(ax, a):
    ax = np.asarray(ax, 'f8'); ax = ax / np.linalg.norm(ax)
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K


class Retarget:
    def __init__(self, body):
        b = self.b = body
        self.ix = b.ix
        q, t = b.q0.copy(), b.t0.copy()

        def aim(bone, child, to):
            i = b.ix[bone]; G = b.world(q, t)
            R = rot_between(G[b.ix[child], :3, 3] - G[i, :3, 3], np.asarray(to, 'f8'))
            q[i] = mat_quat(G[b.parent[i], :3, :3].T @ R @ G[i, :3, :3])

        def turn(bone, R):
            i = b.ix[bone]; G = b.world(q, t)
            q[i] = mat_quat(G[b.parent[i], :3, :3].T @ R @ G[i, :3, :3])
        rest = b.world()
        for s, x in (('Left', 1), ('Right', -1)):
            aim(s + 'Arm', s + 'ForeArm', (x, 0, 0)); aim(s + 'ForeArm', s + 'Hand', (x, 0, 0)); aim(s + 'Hand', s + 'HandMiddle1', (x, -.05, 0))
            G = b.world(q, t)                                            # palm down: the first finger's side of the hand to the front
            v = G[b.ix[s + 'HandIndex1'], :3, 3] - G[b.ix[s + 'HandPinky1'], :3, 3]
            roll = np.arctan2(v[1], v[2])                                # about +x: takes v to +z
            self_roll = roll
            turn(s + 'ForeArm', axis_rot((1, 0, 0), roll * .5)); turn(s + 'Hand', axis_rot((1, 0, 0), roll * .5))
            setattr(self, 'roll' + s, np.degrees(self_roll))
            aim(s + 'UpLeg', s + 'Leg', (0, -1, 0)); aim(s + 'Leg', s + 'Foot', (0, -1, 0))
            i = b.ix[s + 'Foot']; G = b.world(q, t); q[i] = mat_quat(G[b.parent[i], :3, :3].T @ rest[i, :3, :3])
        self.q, self.t = q, t
        self.G = b.world(q, t)
        self.bones = [n for n in b.joints if n in MAP]                    # parents before children, as the file has them
        self.order = [b.ix[n] for n in self.bones]
        g = rest[:, :3, 3]
        L = lambda a, c: np.linalg.norm(g[b.ix[a]] - g[b.ix[c]])
        self.leg = L('LeftUpLeg', 'LeftLeg') + L('LeftLeg', 'LeftFoot'); self.ankle = g[b.ix['LeftFoot'], 1]

    def fk(self, Rg, root):
        """world positions of the driven bones from world rotations; other bones keep their T-pose offset on their parent."""
        b = self.b; n = len(root); P = np.zeros((n, len(b.joints), 3))
        for i in self.order:
            p = b.parent[i]
            P[:, i] = root if b.joints[i] == 'Hips' else P[:, p] + (Rg[:, p] @ b.t0[i])
        return P

    def run(self, src, lo=0, hi=None, spine=None):
        b = self.b; hi = hi or len(src['P']); si = src['ix']
        n = hi - lo; Rg = np.tile(np.eye(3), (n, len(b.joints), 1, 1))
        for nm, i in zip(self.bones, self.order):
            A = src['G'][lo:hi, si[MAP[nm]]]
            if nm == 'Spine1':                                            # four captured joints on three of ours: the middle one is the mean of two
                A = mats(H.slerp(quats(src['G'][lo:hi, si['Chest2']]), quats(src['G'][lo:hi, si['Chest3']]), .5))
            Rg[:, i] = A @ self.G[i, :3, :3]
        o = src['off']; leg_s = np.linalg.norm(o[si['LeftKnee']]) + np.linalg.norm(o[si['LeftAnkle']])
        self.scale = self.leg / leg_s
        mid = .5 * (src['P'][lo:hi, si['LeftHip']] + src['P'][lo:hi, si['RightHip']])
        floor = np.percentile(np.minimum(src['P'][lo:hi, si['LeftAnkle'], 1], src['P'][lo:hi, si['RightAnkle'], 1]), 4)
        m = np.stack([mid[:, 0] * self.scale, (mid[:, 1] - floor) * self.scale + self.ankle, mid[:, 2] * self.scale], 1)
        h = b.ix['Hips']; oh = .5 * (b.t0[b.ix['LeftUpLeg']] + b.t0[b.ix['RightUpLeg']])
        root = m - (Rg[:, h] @ oh)
        return Rg, root

    def locals(self, Rg):
        b = self.b; q = np.tile(self.q, (len(Rg), 1, 1)).copy()
        for i in self.order:
            p = b.parent[i]
            q[:, i] = quats(Rg[:, i] if b.joints[i] == 'Hips' and p < 0 else np.swapaxes(Rg[:, p], -1, -2) @ Rg[:, i])
        return q


def smooth(x, k):
    """gaussian along time"""
    r = int(k * 3) + 1; w = np.exp(-.5 * (np.arange(-r, r + 1) / k) ** 2); w /= w.sum()
    y = np.pad(x, [(r, r)] + [(0, 0)] * (x.ndim - 1), mode='edge')
    s = y.shape; y = y.reshape(s[0], -1)
    return np.stack([np.convolve(y[:, i], w, 'valid') for i in range(y.shape[1])], 1).reshape((len(x),) + s[1:])


def runs(m):
    d = np.diff(np.r_[0, m.astype('i1'), 0]); return list(zip(np.where(d == 1)[0], np.where(d == -1)[0]))


def bend_toes(rt, Rg, info):
    """The toes stay flat on the ground while the heel comes up off it, and trail a little as the foot swings through."""
    ix = rt.b.ix; up = np.array([0, 1., 0])
    for s in ('Left', 'Right'):
        f, t = ix[s + 'Foot'], ix[s + 'ToeBase']
        F = Rg[:, f] @ rt.G[f, :3, :3].T                                  # the foot's turn from flat, facing forward
        fw = F[:, :, 2]; pitch = np.arcsin(np.clip(-fw[:, 1], -1, 1))     # heel up: the foot points down
        w = smooth(info[s].astype('f8'), 2.2)
        a = np.clip(pitch, 0, 1.05) * w + (1 - w) * np.clip(pitch, 0, 1) * .25
        side = np.cross(up, fw); side /= np.linalg.norm(side, axis=1, keepdims=True)
        K = np.zeros((len(a), 3, 3))
        K[:, 0, 1] = -side[:, 2]; K[:, 0, 2] = side[:, 1]; K[:, 1, 0] = side[:, 2]; K[:, 1, 2] = -side[:, 0]; K[:, 2, 0] = -side[:, 1]; K[:, 2, 1] = side[:, 0]
        R = np.eye(3) + np.sin(-a)[:, None, None] * K + (1 - np.cos(a))[:, None, None] * K @ K
        Rg[:, t] = R @ F @ rt.G[t, :3, :3]
    return Rg


def plant(rt, Rg, root, dt=1 / 60, vmax=.42):
    """Pin each foot while it carries weight. The ball of the foot is held still, the heel may roll about it."""
    b = rt.b; ix = b.ix; n = len(root); info = {}
    P = rt.fk(Rg, root)
    off = {}
    for s in ('Left', 'Right'):
        toe = P[:, ix[s + 'ToeBase']]; v = np.linalg.norm(np.gradient(smooth(toe, 1.2), dt, axis=0)[:, [0, 2]], axis=1)
        lowt = toe[:, 1] - np.percentile(toe[:, 1], 5)
        c = (v < vmax) & (lowt < .085)
        for a, e in runs(~c):
            if e - a < 5 and a > 0 and e < n:
                c[a:e] = True
        for a, e in runs(c):
            if e - a < 5:
                c[a:e] = False
        D = np.full((n, 3), np.nan)
        for a, e in runs(c):
            m = toe[a:e].mean(0); m[1] = .031                             # the ball joint's height with the sole flat
            D[a:e] = m - toe[a:e]
        k = np.where(~np.isnan(D[:, 0]))[0]
        if len(k) == 0:
            D[:] = 0
        else:
            t = np.arange(n)
            for a in range(3):
                D[:, a] = np.interp(t, k, D[k, a])
        off[s] = smooth(D, 2.2); info[s] = c
        # hold still for real inside the contact, where smoothing has loosened it
        for a, e in runs(c):
            tt = toe[a:e] + off[s][a:e]; w = np.minimum(1, np.minimum(np.arange(e - a), np.arange(e - a)[::-1]) / 4.)[:, None]
            m = toe[a:e].mean(0); m[1] = .031
            off[s][a:e] += (m - tt) * w
    for s in ('Left', 'Right'):
        hip, kn, an = ix[s + 'UpLeg'], ix[s + 'Leg'], ix[s + 'Foot']
        T = P[:, an] + off[s]
        # the sole never goes under the floor: lift by whatever the toe or the heel would sink
        tb = T + (Rg[:, an] @ b.t0[ix[s + 'ToeBase']])
        heel = T + (Rg[:, an] @ (rt.G[an, :3, :3].T @ np.array([0, -.058, -.045])))
        sink = np.maximum(0, np.maximum(.028 - tb[:, 1], .004 - heel[:, 1])); T[:, 1] += smooth(sink, 1.5)
        l1, l2 = np.linalg.norm(b.t0[kn]), np.linalg.norm(b.t0[an])
        A = P[:, hip]; d = T - A; L = np.linalg.norm(d, axis=1)
        far = (l1 + l2) * .9985; Lc = np.minimum(L, far); T = A + d * (Lc / L)[:, None]; d = T - A; L = Lc
        K = P[:, kn] - A; u = d / L[:, None]; pole = K - u * (K * u).sum(1, keepdims=True)
        fwd = Rg[:, hip] @ (rt.G[hip, :3, :3].T @ np.array([0, 0, 1.])); fwd -= u * (fwd * u).sum(1, keepdims=True)
        pole = pole / (np.linalg.norm(pole, axis=1, keepdims=True) + .02) + .25 * fwd; pole /= np.linalg.norm(pole, axis=1, keepdims=True)
        ca = np.clip((l1 * l1 + L * L - l2 * l2) / (2 * l1 * L), -1, 1); sa = np.sqrt(1 - ca * ca)
        N = A + (u * ca[:, None] + pole * sa[:, None]) * l1

        def swing(i, frm, to):
            f = frm / np.linalg.norm(frm, axis=1, keepdims=True); g = to / np.linalg.norm(to, axis=1, keepdims=True)
            v = np.cross(f, g); c = (f * g).sum(1); Kx = np.zeros((n, 3, 3))
            Kx[:, 0, 1] = -v[:, 2]; Kx[:, 0, 2] = v[:, 1]; Kx[:, 1, 0] = v[:, 2]; Kx[:, 1, 2] = -v[:, 0]; Kx[:, 2, 0] = -v[:, 1]; Kx[:, 2, 1] = v[:, 0]
            R = np.eye(3) + Kx + Kx @ Kx / (1 + c)[:, None, None]
            Rg[:, i] = R @ Rg[:, i]
        swing(hip, P[:, kn] - P[:, hip], N - A); swing(kn, P[:, an] - P[:, kn], T - N)
        info[s + 'slip'] = off[s]
    return Rg, info
