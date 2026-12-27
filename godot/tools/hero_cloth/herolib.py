"""herolib: read a Krator character body and its clips (glTF binary), pose the skeleton, skin the mesh.

Everything is numpy, metres, +Y up, the figure facing +Z (the glTF frame the character pieces are exported in, and
Godot's). Used by the hero cloth bake (bake.py): the cloth is simulated over the posed body and stored in the body's
rest ("bind") space.
"""
import json
import struct
import numpy as np

_CT = {5120: ('i1', 1), 5121: ('u1', 1), 5122: ('<i2', 2), 5123: ('<u2', 2), 5125: ('<u4', 4), 5126: ('<f4', 4)}
_NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


class Glb:
    def __init__(self, path):
        raw = open(path, 'rb').read()
        n = struct.unpack('<I', raw[12:16])[0]
        self.j = json.loads(raw[20:20 + n])
        self.bin = raw[20 + n + 8:]

    def acc(self, i):
        a = self.j['accessors'][i]
        dt, sz = _CT[a['componentType']]
        nc = _NC[a['type']]
        if 'bufferView' not in a:
            return np.zeros((a['count'], nc), 'f4')
        bv = self.j['bufferViews'][a['bufferView']]
        off = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        st = bv.get('byteStride', 0) or sz * nc
        if st == sz * nc:
            v = np.frombuffer(self.bin, dt, a['count'] * nc, off).reshape(a['count'], nc)
        else:
            b = np.frombuffer(self.bin, 'u1', st * (a['count'] - 1) + sz * nc, off)
            ix = np.arange(a['count'])[:, None] * st + np.arange(sz * nc)[None]
            v = b[ix].copy().view(dt).reshape(a['count'], nc)
        if a.get('normalized'):
            v = v.astype('f4') / {'u1': 255., '<u2': 65535., 'i1': 127., '<i2': 32767.}[dt]
        return v

    def image(self, i):
        im = self.j['images'][i]
        bv = self.j['bufferViews'][im['bufferView']]
        o = bv.get('byteOffset', 0)
        return im.get('mimeType'), self.bin[o:o + bv['byteLength']]


def quat_mat(q):
    q = np.asarray(q, 'f8')
    q = q / np.linalg.norm(q, axis=-1, keepdims=True)
    x, y, z, w = np.moveaxis(q, -1, 0)
    m = np.empty(q.shape[:-1] + (3, 3))
    m[..., 0, 0] = 1 - 2 * (y * y + z * z); m[..., 0, 1] = 2 * (x * y - z * w); m[..., 0, 2] = 2 * (x * z + y * w)
    m[..., 1, 0] = 2 * (x * y + z * w); m[..., 1, 1] = 1 - 2 * (x * x + z * z); m[..., 1, 2] = 2 * (y * z - x * w)
    m[..., 2, 0] = 2 * (x * z - y * w); m[..., 2, 1] = 2 * (y * z + x * w); m[..., 2, 2] = 1 - 2 * (x * x + y * y)
    return m


def quat_mul(a, b):
    ax, ay, az, aw = np.moveaxis(np.asarray(a, 'f8'), -1, 0)
    bx, by, bz, bw = np.moveaxis(np.asarray(b, 'f8'), -1, 0)
    return np.stack([aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
                     aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz], -1)


def quat_axis(axis, deg):
    a = np.asarray(axis, 'f8')
    a = a / np.linalg.norm(a)
    h = np.radians(deg) * .5
    return np.r_[a * np.sin(h), np.cos(h)]


def slerp(a, b, t):
    a = np.asarray(a, 'f8'); b = np.asarray(b, 'f8')
    d = (a * b).sum(-1, keepdims=True)
    b = np.where(d < 0, -b, b); d = np.abs(d)
    q = np.where(d > .9995, a + (b - a) * t, 0)
    th = np.arccos(np.clip(d, -1, 1)); s = np.sin(th)
    with np.errstate(divide='ignore', invalid='ignore'):
        q2 = (np.sin((1 - t) * th) * a + np.sin(t * th) * b) / s
    q = np.where(d > .9995, q, q2)
    return q / np.linalg.norm(q, axis=-1, keepdims=True)


def short(n):
    return n.split(':')[-1].replace('mixamorig_', '')


class Body:
    """The body's mesh (every primitive joined, UV seams welded for collision), its skeleton and its weights."""

    def __init__(self, path):
        g = self.g = Glb(path)
        nodes = g.j['nodes']
        sk = g.j['skins'][0]
        self.joints = [short(nodes[n]['name']) for n in sk['joints']]
        self.ix = {n: i for i, n in enumerate(self.joints)}
        node_of = {n: i for i, n in enumerate(sk['joints'])}
        par = {}
        for i, n in enumerate(nodes):
            for c in n.get('children', []):
                par[c] = i
        self.parent = np.array([node_of.get(par.get(n, -1), -1) for n in sk['joints']])
        self.t0 = np.array([nodes[n].get('translation', [0, 0, 0]) for n in sk['joints']], 'f8')
        self.q0 = np.array([nodes[n].get('rotation', [0, 0, 0, 1]) for n in sk['joints']], 'f8')
        self.ibm = g.acc(sk['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype('f8')
        # what stands above the skeleton root (an exporter's own node transform)
        r = sk['joints'][int(np.where(self.parent < 0)[0][0])]
        m = np.eye(4)
        p = par.get(r)
        while p is not None:
            n = nodes[p]
            l = np.eye(4)
            if 'matrix' in n:
                l = np.array(n['matrix'], 'f8').reshape(4, 4).T
            else:
                l[:3, :3] = quat_mat(n.get('rotation', [0, 0, 0, 1])) * np.array(n.get('scale', [1, 1, 1]))
                l[:3, 3] = n.get('translation', [0, 0, 0])
            m = l @ m
            p = par.get(p)
        self.root = m
        P, N, UV, J, W, T, S = [], [], [], [], [], [], []
        base = 0
        self.prims = []
        for mesh in g.j['meshes']:
            for pr in mesh['primitives']:
                a = pr['attributes']
                p = g.acc(a['POSITION'])
                name = g.j['materials'][pr['material']]['name'] if 'material' in pr else mesh['name']
                t = g.acc(pr['indices']).reshape(-1, 3).astype('i8')
                self.prims.append((name, base, len(p), sum(len(x) for x in T), len(t)))
                P.append(p); N.append(g.acc(a['NORMAL'])); UV.append(g.acc(a['TEXCOORD_0']))
                J.append(g.acc(a['JOINTS_0']).astype('i4')); W.append(g.acc(a['WEIGHTS_0']).astype('f4'))
                T.append(t + base); base += len(p)
        self.P = np.concatenate(P).astype('f8'); self.N = np.concatenate(N).astype('f8'); self.UV = np.concatenate(UV)
        self.J = np.concatenate(J); W = np.concatenate(W); self.W = (W / W.sum(1, keepdims=True)).astype('f8')
        self.T = np.concatenate(T)

    def world(self, q=None, t=None):
        q = self.q0 if q is None else q
        t = self.t0 if t is None else t
        L = np.zeros((len(q), 4, 4)); L[:, :3, :3] = quat_mat(q); L[:, :3, 3] = t; L[:, 3, 3] = 1
        G = np.empty_like(L)
        for i, p in enumerate(self.parent):          # a parent always comes before its children in these skeletons
            G[i] = (self.root if p < 0 else G[p]) @ L[i]
        return G

    def skin_mats(self, q=None, t=None):
        return self.world(q, t) @ self.ibm

    @staticmethod
    def lbs(M, P, J, W):
        A = np.einsum('vk,vkij->vij', W, M[J][..., :3, :])
        return np.einsum('vij,vj->vi', A[..., :3], P) + A[..., 3]


class Clips:
    """The clips of an anims.glb by name, retargeted as KCharFigure does: rotations as they are, the hips' translation."""

    def __init__(self, path, body):
        self.g = Glb(path)
        self.b = body
        self.names = {a['name']: a for a in self.g.j['animations']}
        self.node = [short(n.get('name', '')) for n in self.g.j['nodes']]

    def length(self, name):
        a = self.names[name]
        return max(self.g.j['accessors'][s['input']]['max'][0] for s in a['samplers'])

    def tracks(self, name):
        a = self.names[name]
        out = []
        for c in a['channels']:
            s = a['samplers'][c['sampler']]
            out.append((self.node[c['target']['node']], c['target']['path'], self.g.acc(s['input'])[:, 0].astype('f8'),
                        self.g.acc(s['output']).astype('f8')))
        return out

    def pose(self, tr, time):
        q = self.b.q0.copy(); t = self.b.t0.copy()
        for bone, path, tt, v in tr:
            i = self.b.ix.get(bone)
            if i is None or path == 'scale':
                continue
            k = int(np.clip(np.searchsorted(tt, time, 'right') - 1, 0, len(tt) - 1))
            k2 = min(k + 1, len(tt) - 1)
            f = 0. if k2 == k else float(np.clip((time - tt[k]) / max(1e-9, tt[k2] - tt[k]), 0, 1))
            if path == 'rotation':
                q[i] = slerp(v[k], v[k2], f)
            elif bone == 'Hips':
                t[i] = v[k] * (1 - f) + v[k2] * f
        return q, t


def tri_normals(P, T):
    n = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    N = np.zeros_like(P)
    for k in range(3):
        np.add.at(N, T[:, k], n)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)


def weld(P, T, eps=1e-5):
    """Join vertices that lie on one point (a glTF mesh splits them along UV seams). Returns (map old->new, P, T)."""
    k = np.round(P / eps).astype('i8')
    _, first, inv = np.unique(k, axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    t = inv[T]
    t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])]
    return inv, first, t
