"""export: the hero as one file for Godot: skin, eyes, hair, boots, belt, clothes with their shapes, and his gaits.

The file is "KHG1", the header's length, a JSON header, then deflated arrays (the format of tools/hero_ground/pack.py).

python export.py <body.glb> <anims.glb> <gaits.npz> <kit.npz> <hair.npz> <bake.npz> <out.bin> <texture folder (tex.py)>
python export.py --gaits <hero.bin> <gaits.bin>          his strides alone, for the other figures (krator/hero/hero_gait.gd); the export writes them too
"""
import json
import os
import struct
import sys
import zlib
import numpy as np
import hair as Hr
import herolib as H
import stage as St
from PIL import Image
from tex import lin as Hr_lin

MAIN = ['Hips', 'Spine', 'Spine1', 'Spine2', 'Neck', 'Head'] + [s + b for s in ('Left', 'Right') for b in ('Shoulder', 'Arm', 'ForeArm', 'Hand')] + [s + b for s in ('Left', 'Right') for b in ('UpLeg', 'Leg', 'Foot', 'ToeBase')]
ss = Hr.ss


class Pack:
    def __init__(self, level=9):
        self.head = {'arrays': {}, 'meshes': {}}; self.body = []; self.at = 0; self.level = level

    def put(self, name, a):
        kind = {'f4': 'f4', 'f2': 'f2', 'i4': 'i4', 'u1': 'u1'}[a.dtype.str[1:]]; raw = np.ascontiguousarray(a).tobytes(); c = zlib.compressobj(self.level, zlib.DEFLATED, 15); z = c.compress(raw) + c.flush()
        self.head['arrays'][name] = {'at': self.at, 'z': len(z), 'raw': len(raw), 'type': kind, 'shape': list(a.shape)}; self.body.append(z); self.at += len(z)

    def mesh(self, name, V, F, N, J=None, W=None, **k):
        self.head['meshes'][name] = {'n': len(V), 'f': len(F), 'with': sorted(k)}; self.put(name + '.v', V.astype('f4')); self.put(name + '.n', N.astype('f4')); self.put(name + '.i', F[:, [0, 2, 1]].astype('i4'))   # Godot winds the other way
        if J is not None:
            self.put(name + '.j', J.astype('i4')); self.put(name + '.w', W.astype('f4'))
        for a, x in k.items():
            self.put(name + '.' + a, x.astype('f4'))

    def write(self, path):
        h = json.dumps(self.head, separators=(',', ':')).encode()
        with open(path, 'wb') as f:
            f.write(b'KHG1' + struct.pack('<I', len(h)) + h)
            for b in self.body:
                f.write(b)
        return 8 + len(h) + self.at


def strides(src, out):
    """the bones and the gaits out of a finished file, in a small one of their own"""
    b = open(src, 'rb').read(); assert b[:4] == b'KHG1'; n = struct.unpack('<I', b[4:8])[0]; h = json.loads(b[8:8 + n]); body = b[8 + n:]
    P = Pack(); P.head = {'arrays': {}, 'bones': h['bones'], 'parent': h['parent'], 'gaits': h['gaits']}
    for name, a in h['arrays'].items():
        if name in ('rest', 'rest_q', 'rest_t') or name.startswith('gait.'):
            z = body[a['at']:a['at'] + a['z']]; P.head['arrays'][name] = dict(a, at=P.at); P.body.append(z); P.at += len(z)
    return P.write(out)


def finer(V, N, F, extra, J, W):
    """one split of every triangle, the new points lifted onto the curve the normals describe"""
    e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); u, inv = np.unique(e, axis=0, return_inverse=True); inv = inv.reshape(-1); a, b = u[:, 0], u[:, 1]; n = len(V); m = len(F)
    d = V[b] - V[a]; mid = (V[a] + V[b]) / 2 + ((d * N[a]).sum(1, keepdims=True) * N[a] - (d * N[b]).sum(1, keepdims=True) * N[b]) * -.125
    nn = N[a] + N[b]; nn /= np.linalg.norm(nn, axis=1, keepdims=True) + 1e-12; k = [n + inv[i * m:(i + 1) * m] for i in range(3)]
    F2 = np.vstack([np.stack([F[:, 0], k[0], k[2]], 1), np.stack([k[0], F[:, 1], k[1]], 1), np.stack([k[2], k[1], F[:, 2]], 1), np.stack([k[0], k[1], k[2]], 1)])
    D = np.zeros((len(u), int(J.max()) + 1)); r = np.arange(len(u))[:, None]; np.add.at(D, (r, J[a]), W[a] * .5); np.add.at(D, (r, J[b]), W[b] * .5); o = np.argsort(-D, 1)[:, :4]; w = np.take_along_axis(D, o, 1); w /= w.sum(1, keepdims=True)
    return np.vstack([V, mid]), np.vstack([N, nn]), F2, [np.concatenate([x, (x[a] + x[b]) / 2]) for x in extra], np.vstack([J, o]), np.vstack([W, w])


def compact(F, *A):
    u, i = np.unique(F, return_inverse=True); return i.reshape(F.shape), [a[u] for a in A]


def blood(P, N):
    """where the blood shows through: nose, cheeks, ears, lids, knuckles and fingertips; and where the skin is thin and pale"""
    g = lambda c, r: np.exp(-(((P * [1, 1, 1] - c) / r) ** 2).sum(1)); q = P.copy(); q[:, 0] = np.abs(q[:, 0]); h = lambda c, r: np.exp(-(((q - c) / r) ** 2).sum(1))
    red = .85 * g([0, 1.634, .168], [.014, .012, .012]) + .5 * h([.012, 1.629, .155], [.008, .008, .012]) + .55 * h([.041, 1.630, .128], [.018, .016, .022]) + .8 * h([.084, 1.655, .045], [.014, .034, .03]) + .35 * h([.031, 1.668, .145], [.014, .006, .02]) + .25 * g([0, 1.563, .15], [.018, .012, .02])
    pale = .5 * h([.030, 1.655, .142], [.014, .005, .02]) + .4 * g([0, 1.72, .15], [.05, .02, .05])
    return np.clip(red, 0, 1), np.clip(pale, 0, 1)


def bend(P, T):
    """one over the radius a surface is rounded at, 1/m, over a few millimetres: what decides how far round its edge the light bleeds"""
    import scipy.sparse as sp
    N = H.tri_normals(P, T); e = np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0); a, b = e.T; d = P[b] - P[a]; k = ((N[b] - N[a]) * d).sum(1) / np.maximum((d * d).sum(1), 1e-10)
    n = len(P); A = sp.coo_matrix((np.ones(2 * len(e)), (np.r_[a, b], np.r_[b, a])), shape=(n, n)).tocsr(); deg = np.maximum(1, np.asarray(A.sum(1)).ravel()); c = np.bincount(np.r_[a, b], np.r_[k, k], n) / deg
    for _ in range(3):
        c = .5 * c + .5 * (A @ c) / deg
    return np.clip(c, 0, 200)


def main(body, anims, gaits, kit, hair, bake, out, tex):
    st = St.Stage(body, anims); b = st.b; O = Pack(); G = np.load(gaits); K = np.load(kit); R = np.load(hair); Z = np.load(bake); head = O.head
    # ---- the bones that matter: the twenty-two that move him, and his fingers
    keep = [b.ix[n] for n in MAIN] + [i for i, n in enumerate(b.joints) if ('HandThumb' in n or 'HandIndex' in n or 'HandMiddle' in n or 'HandRing' in n or 'HandPinky' in n) and '2' + 'Hand' not in n.replace('Hand2', '')]
    keep = [i for i in keep if not any(x in b.joints[i] for x in ('Left2', 'Right2', 'Digi'))]; to = np.full(len(b.joints), -1)
    for a, i in enumerate(keep):
        to[i] = a
    for i in range(len(b.joints)):                                          # anything else hands its share to the nearest kept parent
        j = i
        while to[j] < 0 and b.parent[j] >= 0:
            j = b.parent[j]
        to[i] = max(0, to[j])
    to22 = to.copy()                                                        # cloth knows the main bones only: a finger's share goes to its hand
    for i in range(len(b.joints)):
        j = i
        while b.joints[j] not in MAIN and b.parent[j] >= 0:
            j = b.parent[j]
        to22[i] = max(0, to[j])
    assert to22.max() < len(MAIN)
    par = [int(to[b.parent[i]]) if b.parent[i] >= 0 and a else -1 for a, i in enumerate(keep)]
    head['bones'] = [b.joints[i] for i in keep]; head['parent'] = par; WM = b.world()
    O.put('rest', np.array([WM[i][:3, :4] for i in keep], 'f4')); O.put('rest_q', b.q0[keep].astype('f4')); O.put('rest_t', b.t0[keep].astype('f4'))

    def bones(J, W):
        D = np.zeros((len(J), len(keep))); np.add.at(D, (np.arange(len(J))[:, None], to[J]), W); o = np.argsort(-D, 1)[:, :4]; w = np.take_along_axis(D, o, 1); return o, w / w.sum(1, keepdims=True)
    # ---- gaits: local rotations of the kept bones at 64 points of the stride, and where the hips are
    J_ = [str(x) for x in G['joints']]; ki = [J_.index(b.joints[i]) for i in keep]; t0 = G['t0'][J_.index('Hips')]; head['gaits'] = {}
    for g in ('stroll', 'walk', 'brisk', 'jog', 'run', 'idle'):
        q = G[g + '_q'][:, ki].astype('f4'); r = G[g + '_r'].astype('f4'); T = float(G[g + '_T']); L = float(G[g + '_len']) if g != 'idle' else 0.
        if g == 'idle':
            q = q[::4]; r = r[::4]
        O.put('gait.%s.q' % g, q); O.put('gait.%s.r' % g, r); head['gaits'][g] = {'T': T, 'len': L, 'n': len(q)}
        if g != 'idle':
            O.put('gait.%s.c' % g, np.asarray(G[g + '_c'], 'f4'))
    # ---- skin: what shows between the clothes (the map's mean is taken on the forehead and cheeks: its eyelids, nose and mouth are drawn red)
    N_all = H.tri_normals(st.P, st.T)[st.inv]; P = b.P.astype('f8'); nb = len(st.inv); dom = np.array(b.joints)[st.dom[st.inv]]; y = P[:nb, 1]; red, pale = blood(P[:nb], N_all); ao = Z['body_ao'][st.inv]
    elbow, wrist = WM[b.ix['LeftForeArm']][:3, 3], WM[b.ix['LeftHand']][:3, 3]; q = P[:nb].copy(); q[:, 0] = np.abs(q[:, 0]); along = ((q - elbow) @ (wrist - elbow)) / ((wrist - elbow) @ (wrist - elbow))
    vis = np.isin(dom, ['Head', 'Neck']) | (np.isin(dom, ['Spine2', 'LeftShoulder', 'RightShoulder']) & (y > 1.40) & (np.abs(P[:nb, 0]) < .115)) | np.array(['Hand' in d for d in dom]) | (np.isin(dom, ['LeftForeArm', 'RightForeArm']) & (along > .86))
    # the cuff's edge never rides above .95 of the forearm: skin further up is only ever seen where it comes through the sleeve. What is left of it under the cuff lies 4 mm in
    P_in = P[:nb] - N_all * (.004 * np.clip((.97 - along) / .09, 0, 1) * np.isin(dom, ['LeftForeArm', 'RightForeArm']))[:, None]
    kind = np.zeros(nb); prim = np.zeros(nb, 'i4')
    for i, p in enumerate(b.prims):
        s, n = p[1], p[2]
        if s < nb:
            prim[s:s + n] = i; kind[s:s + n] = {'Human.lips': 1., 'Human.fingernails': 2.}.get(p[0], 0.)
    F = b.T[(b.T < nb).all(1)]; F = F[vis[F].any(1) & ~np.isin(prim[F[:, 0]], [1, 4])]
    sc = Hr.scalp(P[:nb], np.zeros(nb)); bd = Hr.beard(P[:nb], np.zeros(nb)); uv = b.UV[:nb]; lobe = np.exp(-(((q - [.086, 1.654, .045]) / [.012, .034, .024]) ** 2).sum(1)); nose = np.exp(-(((q - [.011, 1.630, .160]) / [.008, .012, .014]) ** 2).sum(1))
    F, A = compact(F, P_in, N_all, uv, np.stack([ao, sc, bd, np.clip(lobe + .8 * nose, 0, 1)], 1), np.stack([red, pale, kind, bend(st.P, st.T)[st.inv]], 1), b.J[:nb], b.W[:nb]); V, N, uv, C, C1, J, W = A
    fine = np.isin(np.array(b.joints)[J[np.arange(len(V)), W.argmax(1)]], ['Head', 'Neck']) | (V[:, 1] < 1.2); J, W = bones(J, W)
    V, N, F, (uv, C, C1), J, W = finer(V.astype('f8'), N, F, [uv, C, C1], J, W); O.mesh('skin', V, F, N, J, W, uv=uv, c0=C, c1=C1); print('skin', len(V), len(F))
    im = Hr_lin(np.asarray(Image.open(os.path.join(tex, 'face.webp')).convert('RGB'), 'f8') / 255); o = (((V[:, 1] > 1.695) & (V[:, 2] > .085) & (C[:, 1] < .1)) | ((np.abs(np.abs(V[:, 0]) - .045) < .012) & (np.abs(V[:, 1] - 1.625) < .012) & (V[:, 2] > .06) & (C[:, 2] < .1))) & (uv[:, 0] > .70) & (uv[:, 0] < .90) & (uv[:, 1] > .40) & (uv[:, 1] < .64); q = (np.clip(uv[o], 0, .9999) * [im.shape[1], im.shape[0]]).astype(int); head['face_ref'] = np.median(im[q[:, 1], q[:, 0]], 0).round(4).tolist(); print('open face on the map', head['face_ref'])
    # ---- eyes: a globe with a cornea standing out of it, in place of the pack's flat ones
    lp = [p for p in b.prims if p[0] == 'Human.low-poly'][0]; E = b.P[lp[1]:lp[1] + lp[2]].astype('f8'); eyes = []; head['eyes'] = []
    for s in (1, -1):
        e = E[E[:, 0] * s > 0]; M = np.c_[2 * e, np.ones(len(e))]; c = np.linalg.lstsq(M, (e * e).sum(1), rcond=None)[0]; r = float(np.sqrt(c[3] + c[:3] @ c[:3])); c = c[:3]; head['eyes'].append({'at': c.tolist(), 'r': r})
        a = np.linspace(0, np.pi, 33)[:, None]; h = np.linspace(0, 2 * np.pi, 41)[None]; w = a * (.25 + .75 * a / np.pi); d = np.stack([np.sin(w) * np.cos(h), np.sin(w) * np.sin(h), np.cos(w) * np.ones_like(h)], 2).reshape(-1, 3)
        i = np.arange(32)[:, None] * 41 + np.arange(40)[None]; i = i.reshape(-1); f = np.vstack([np.stack([i, i + 41, i + 42], 1), np.stack([i, i + 42, i + 1], 1)]); ang = np.arccos(np.clip(d[:, 2], -1, 1)); bulge = .058 * np.clip(1 - (ang / .50) ** 2, 0, 1) ** 1.2; X = c + d * r * (1 + bulge)[:, None]
        if np.einsum('ij,ij->', np.cross(X[f[:, 1]] - X[f[:, 0]], X[f[:, 2]] - X[f[:, 0]]), X[f].mean(1) - c) < 0:
            f = f[:, ::-1]
        eyes.append((X, f, d, np.full(len(X), s)))
    from igl import embree
    V = np.vstack([e[0] for e in eyes]); F = np.vstack([eyes[0][1], eyes[1][1] + len(eyes[0][0])]); D = np.vstack([e[2] for e in eyes]); side = np.concatenate([e[3] for e in eyes]); occ = lambda x, n: 1 - embree.ambient_occlusion(np.asfortranarray(st.P.astype('f8')), np.asfortranarray(st.T.astype('i4')), np.asfortranarray(x + n * 2e-4), np.asfortranarray(n), 400).astype('f4')
    shut = occ(V, D)
    for i, sd in enumerate((1, -1)):                                        # each about its own middle, so it can turn
        f = F[(side[F] == sd).all(1) & (D[F][:, :, 2] > -.35).any(1)]; f, (v, d, o) = compact(f, V - head['eyes'][i]['at'], D, shut); O.mesh('eye%d' % i, v, f, d, c0=np.c_[o, d])
    print('eyes', [np.round(e['at'], 4).tolist() + [round(e['r'], 4)] for e in head['eyes']])
    # ---- hair: ribbons two points wide, turned to the eye by the shader
    for name in ('crop', 'beard', 'brow', 'lash'):
        X = R[name + '_P'].astype('f8'); n, k = X.shape[:2]; T = np.gradient(X, axis=1); T /= np.linalg.norm(T, axis=2, keepdims=True) + 1e-12; rep = lambda a: np.repeat(a, 2, axis=1).reshape((n * k * 2,) + a.shape[2:]); t = np.tile(np.linspace(0, 1, k), (n, 1))
        base = (np.arange(n)[:, None] * k + np.arange(k - 1)[None]) * 2; base = base.reshape(-1); F = np.stack([np.stack([base, base + 1, base + 2], 1), np.stack([base + 1, base + 3, base + 2], 1)], 1).reshape(-1, 3)
        rnd = np.tile(R[name + '_u'][:, None], (1, k)); lock = np.tile(np.random.RandomState(2).rand(4096)[R[name + '_lock'] % 4096][:, None], (1, k)); sd = np.tile([0., 1.], n * k); J, W = bones(R[name + '_J'], R[name + '_W'])
        O.mesh(name, rep(X), F, rep(np.tile(R[name + '_N'][:, None], (1, k, 1))), np.repeat(J, 2 * k, 0), np.repeat(W, 2 * k, 0), t=rep(T), c0=np.stack([rep(t), sd, rep(rnd), rep(R[name + '_deep'].astype('f8'))], 1), c1=np.c_[rep(lock), np.zeros((n * k * 2, 3))]); head['meshes'][name].update(strands=n, joints=k, r=float(R[name + '_r']))
        print(name, n, 'strands', len(F), 'triangles')
    # ---- leather
    import leather
    for s in ('Left', 'Right'):
        V, F, a = K[s + '_V'].astype('f8'), K[s + '_F'], K[s + '_a']; J, W = bones(K[s + '_J'], K[s + '_W']); O.mesh('boot' + s, V, F, H.tri_normals(V, F), J, W, c0=np.c_[a[:, 0], a[:, 1], a[:, 2], Z[s + '_ao']])
    p = K['belt_a']; V0, F0 = K['belt_V'].astype('f8'), K['belt_F']; parts = []; n = 0
    for c in _islands(F0, len(V0)):
        F, (V, a, J, W) = compact(F0[c], V0, p, K['belt_J'], K['belt_W']); bz = a[0, 0] == 1; V, F, (a, J, W) = leather.simplify(V, F, min(1., (5200 if bz else 3000) / len(F)), [a, J, W]); parts.append((V, F + n, a, J, W)); n += len(V)
    V, F, a, J, W = [np.concatenate([q[i] for q in parts]) for i in range(5)]; J, W = bones(J, W); O.mesh('belt', V, F, H.tri_normals(V, F), J, W, c0=np.c_[a[:, 0], np.full(len(V), .5), np.zeros(len(V)), np.full(len(V), .9)]); print('belt', len(V), len(F))
    # ---- clothes
    import dress as D
    head['cloth'] = {}; cut = {w.name: w.g for w in D.izani(st)}
    for name in ('braccae', 'tunica', 'focale', 'lacinia'):
        mean = Z[name + '_mean']; nv = len(mean); B, G_, C, L = Z[name + '_B'], Z[name + '_G'], Z[name + '_C'], Z[name + '_L']; k = len(B)
        lay = lambda l: np.stack([np.c_[mean if l == 0 else B[l - 1], L[l]], np.c_[G_[l, :, :3], C[l, :, 0]], np.c_[G_[l, :, 3:], C[l, :, 1]]], 1)      # a point's place and openness; its tangents, each with half the squeeze
        O.put(name + '.mean', lay(0).astype('f4')); O.put(name + '.shapes', np.stack([lay(l + 1) for l in range(k)], 1).astype('f2'))
        JJ, WW = to22[Z[name + '_J']], Z[name + '_W']; O.put(name + '.skin', np.c_[JJ, WW].reshape(nv, 3, 4).astype('f4'))
        F = Z[name + '_F']; v = Z[name + '_v']
        if name == 'braccae':                                              # inside the boot, and well up under the tunic, there is nothing to see
            F = F[(v[F][:, :, 1] > .298).all(1) & (v[F][:, :, 1] < .90).any(1)]
        # a point in the middle of every edge (cloth_pose.gdshaderinc places it), and the triangles split by them
        e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); e, q = np.unique(e, axis=0, return_inverse=True); q = q.reshape(3, -1) + nv; half = lambda a: np.concatenate([a, (a[e[:, 0]] + a[e[:, 1]]) / 2]).astype('f4')
        F2 = np.vstack([np.stack([F[:, 0], q[0], q[2]], 1), np.stack([q[0], F[:, 1], q[1]], 1), np.stack([q[2], q[1], F[:, 2]], 1), q.T]); tr = trims(cut[name], name); pid = Z[name + '_pid'].astype('f4'); zero = np.zeros(nv, 'f4')
        O.put(name + '.edges', e.astype('i4')); O.put(name + '.i', F2[:, [0, 2, 1]].astype('i4')); O.put(name + '.i0', F[:, [0, 2, 1]].astype('i4'))
        O.put(name + '.v', half(mean)); O.put(name + '.uv', half(Z[name + '_uv'])); O.put(name + '.uv2', half(np.c_[zero, pid])); O.put(name + '.c0', half(tr[:, :4])); O.put(name + '.c1', half(tr[:, 4:6]))
        for a in ('wind', 'lo', 'hi'):
            O.put('%s.%s' % (name, a), Z['%s_%s' % (name, a)])
        for g in ('idle', 'stroll', 'walk', 'brisk', 'jog', 'run'):
            O.put('%s.a.%s' % (name, g), Z['%s_a_%s' % (name, g)])
        head['cloth'][name] = {'n': nv, 'm': len(e), 'f': len(F2), 'k': k}; print(name, nv, '+', len(e), 'points', len(F2), 'triangles', k, 'shapes')
    print('%.1f MB' % (O.write(out) / 1e6))


def trims(g, name):
    """how far each point is from the garment's own edges, and how far along them: what a hem, a cuff's band or a fringe is drawn by"""
    want = {'tunica': (('hem',), ('cuff',), ('neck',)), 'braccae': (('outer',), ('hem',), ('waist',)), 'focale': (('lo',), ('hi',), ()), 'lacinia': (('hem',), ('l', 'r'), ())}[name]
    out = np.full((len(g.UV), 6), 9., 'f8')
    for k, group in enumerate(want):
        for pi, pn in enumerate(g.names):
            m = np.flatnonzero(g.pid == pi)
            if name == 'tunica' and group == ('hem',):
                V = np.vstack([g.UV[g.edge[(pn, 'hemL')]], g.UV[g.edge[(pn, 'hemR')]][1:]])
                runs = [V]
            elif name == 'tunica' and group == ('neck',):
                a, b = g.UV[g.edge[(pn, 'neckR')]], g.UV[g.edge[(pn, 'neckL')]]; runs = [np.vstack([a, b[1:]])]
            else:
                runs = [g.UV[e] for (p, n), e in g.edge.items() if p == pn and (n in group or n[:-1] in group)]
            for V in runs:
                a, b = V[:-1], V[1:]; d = b - a; L = np.linalg.norm(d, axis=1); s0 = np.r_[0, np.cumsum(L)[:-1]]; q = g.UV[m][:, None] - a[None]; t = np.clip((q * d).sum(2) / (L * L), 0, 1); e = np.linalg.norm(q - d * t[:, :, None], axis=2); i = e.argmin(1); r = np.arange(len(m))
                D = e[r, i]; S_ = s0[i] + t[r, i] * L[i] - (s0[-1] + L[-1]) / 2; w = D < out[m, 2 * k]; out[m[w], 2 * k] = D[w]; out[m[w], 2 * k + 1] = S_[w]
    return out


def _islands(F, n):
    import scipy.sparse as sp
    from scipy.sparse.csgraph import connected_components
    A = sp.coo_matrix((np.ones(len(F) * 2), (np.r_[F[:, 0], F[:, 1]], np.r_[F[:, 1], F[:, 2]])), shape=(n, n)); c = connected_components(A, directed=False)[1][F[:, 0]]
    return [np.flatnonzero(c == i) for i in np.unique(c)]


if __name__ == '__main__':
    if sys.argv[1] == '--gaits':
        print('gaits', strides(sys.argv[2], sys.argv[3]), 'bytes')
    else:
        main(*sys.argv[1:9]); strides(sys.argv[7], os.path.join(os.path.dirname(sys.argv[7]), 'gaits.bin'))
