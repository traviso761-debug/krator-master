#!/usr/bin/env python3
"""Geometry for the prop audit: a piece's triangles split into connected solids, and exact distances and depths between them.

A piece is modelled as many small solids pushed into each other (a leg into a seat, an axle into a bearing). So everything here
works on pairs of solids: `Solid.depth(points)` says how deep each point lies inside one (0 outside), `Solid.dist(points)` how far
each lies from its surface. A convex solid uses its face planes; any other its generalised winding number, which holds for a shell
with small holes as well.
"""
import json
import os
import struct
import sys

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'pack'))
import glb  # noqa: E402
import check_coplanar as cop  # noqa: E402

WELD = 1e-4


def tri_dist(P, T):
    """min distance from each point to the triangles T (n, 3, 3); chunked."""
    out = np.full(len(P), np.inf)
    if not len(T) or not len(P):
        return out
    a, b, c = T[:, 0], T[:, 1], T[:, 2]
    ab, ac = b - a, c - a
    n = np.cross(ab, ac)
    nn = np.einsum('ij,ij->i', n, n)
    ok = nn > 1e-20
    a, b, c, ab, ac, n, nn = (x[ok] for x in (a, b, c, ab, ac, n, nn))
    if not len(a):
        return out
    d00, d01, d11 = (ab * ab).sum(1), (ab * ac).sum(1), (ac * ac).sum(1)
    den = d00 * d11 - d01 * d01
    edges = ((a, ab), (b, c - b), (a, ac))
    step = max(1, 400_000 // len(a))
    for s in range(0, len(P), step):
        p = P[s:s + step, None, :]
        ap = p - a
        d20, d21 = (ap * ab).sum(2), (ap * ac).sum(2)
        v = (d11 * d20 - d01 * d21) / den
        w = (d00 * d21 - d01 * d20) / den
        inside = (v >= 0) & (w >= 0) & (v + w <= 1)
        best = np.where(inside, (ap * n).sum(2) ** 2 / nn, np.inf)
        for o, e in edges:
            q = p - o
            t = np.clip((q * e).sum(2) / np.maximum((e * e).sum(1), 1e-20), 0, 1)
            r = q - t[..., None] * e
            best = np.minimum(best, (r * r).sum(2))
        out[s:s + step] = np.sqrt(best.min(1))
    return out


def winding(P, T):
    out = np.zeros(len(P))
    step = max(1, 400_000 // max(1, len(T)))
    for s in range(0, len(P), step):
        q = T[None] - P[s:s + step, None, None, :]
        l = np.linalg.norm(q, axis=3)
        a, b, c = q[:, :, 0], q[:, :, 1], q[:, :, 2]
        num = np.einsum('ijk,ijk->ij', a, np.cross(b, c))
        den = l[:, :, 0] * l[:, :, 1] * l[:, :, 2] + (a * b).sum(2) * l[:, :, 2] + (b * c).sum(2) * l[:, :, 0] + (c * a).sum(2) * l[:, :, 1]
        out[s:s + step] = np.arctan2(num, den).sum(1) / (2 * np.pi)
    return out


class Solid:
    __slots__ = ('T', 'V', 'mat', 'lo', 'hi', 'closed', 'vol', 'convex', 'N', 'D', 'area', 'body', 'tag', '_s')

    def __init__(self, T, mat, closed):
        self.T = T
        self.V = np.unique(np.round(T.reshape(-1, 3), 5), axis=0)
        self.mat = mat
        self.lo, self.hi = self.V.min(0), self.V.max(0)
        n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        ln = np.linalg.norm(n, axis=1)
        self.area = float(ln.sum() * 0.5)
        c = self.V.mean(0)
        self.vol = float(np.einsum('ij,ij->i', T[:, 0] - c, np.cross(T[:, 1] - c, T[:, 2] - c)).sum() / 6)
        self.closed = closed
        self.convex = False
        self.N = self.D = None
        self.body = -1
        self.tag = None
        self._s = {}
        if closed:
            k = ln > 1e-10
            N = n[k] / ln[k][:, None] * (1 if self.vol >= 0 else -1)
            D = np.einsum('ij,ij->i', N, T[k][:, 0])
            u = np.unique(np.round(np.c_[N, D], 4), axis=0)
            if len(u) and len(u) * len(self.V) < 4_000_000:
                over = (self.V @ u[:, :3].T - u[:, 3]).max()
                if over < max(0.0015, 0.01 * float((self.hi - self.lo).min())):
                    self.convex, self.N, self.D = True, u[:, :3], u[:, 3]

    @property
    def size(self):
        return float(np.linalg.norm(self.hi - self.lo))

    def near(self, P, tol):
        return ((P > self.lo - tol) & (P < self.hi + tol)).all(1)

    def depth(self, P):
        """how deep each point lies inside, metres; 0 outside"""
        out = np.zeros(len(P))
        k = np.nonzero(self.near(P, 0.0))[0]
        if not len(k):
            return out
        if self.convex:
            out[k] = np.maximum(0, (self.D - P[k] @ self.N.T).min(1))
            return out
        w = np.abs(winding(P[k], self.T)) > 0.5
        k = k[w]
        if len(k):
            out[k] = tri_dist(P[k], self.T)
        return out

    def dist(self, P):
        """distance to the surface; 0 inside"""
        d = tri_dist(P, self.T)
        if self.closed:
            d[self.depth(P) > 0] = 0
        return d

    def samples(self, spacing=0.03, cap=600):
        """the vertices, points along the edges and points over the faces, about `spacing` apart"""
        key = (spacing, cap)
        if key in self._s:
            return self._s[key]
        T = self.T
        pts = [self.V]
        e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
        ln = np.linalg.norm(e[:, 1] - e[:, 0], axis=1)
        for m in range(2, 41):
            k = np.minimum(np.ceil(ln / spacing), 40).astype(int) == m
            if k.any():
                t = (np.arange(1, m) / m)[None, :, None]
                pts.append((e[k][:, None, 0] * (1 - t) + e[k][:, None, 1] * t).reshape(-1, 3))
        rng = np.random.default_rng(1)
        ar = np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1) * 0.5
        n = int(min(cap, ar.sum() / spacing ** 2))
        if n:
            f = rng.choice(len(T), n, p=ar / ar.sum())
            r1, r2 = np.sqrt(rng.random(n))[:, None], rng.random(n)[:, None]
            pts.append((1 - r1) * T[f, 0] + r1 * (1 - r2) * T[f, 1] + r1 * r2 * T[f, 2])
        P = np.unique(np.round(np.concatenate(pts), 4), axis=0)
        if len(P) > cap:
            P = np.concatenate([self.V[rng.permutation(len(self.V))[:cap // 2]], P[rng.permutation(len(P))[:cap]]])
        self._s[key] = P
        return P


def solids(T, mats, keep_small=0.0):
    """split triangles into connected solids (vertices welded at 0.1 mm); (solids, solid index per triangle)"""
    if not len(T):
        return [], np.zeros(0, int)
    q = np.round(T.reshape(-1, 3) / WELD).astype(np.int64)
    _, inv = np.unique(q, axis=0, return_inverse=True)
    F = inv.reshape(-1, 3)
    n = int(F.max()) + 1
    r = np.r_[F[:, 0], F[:, 1]]
    c = np.r_[F[:, 1], F[:, 2]]
    _, lab = connected_components(coo_matrix((np.ones(len(r)), (r, c)), (n, n)), directed=False)
    tl = lab[F[:, 0]]
    order = np.argsort(tl, kind='stable')
    cuts = np.nonzero(np.diff(tl[order]))[0] + 1
    out, of = [], np.full(len(T), -1)
    for k in np.split(order, cuts):
        f = F[k]
        g = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])
        f = f[g]
        if not len(f):
            continue
        e = np.sort(np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), axis=1)
        _, cnt = np.unique(e[:, 0] * n + e[:, 1], return_counts=True)
        s = Solid(T[k][g], int(np.bincount(mats[k]).argmax()), bool((cnt % 2 == 0).all()))
        of[k] = len(out)
        out.append(s)
    return out, of


def overlap(A, B, spacing=0.025):
    """(depth, point, extent) of the deepest place two solids share; depth 0 when they do not"""
    best, at, ext = 0.0, None, 0.0
    if (A.lo > B.hi).any() or (B.lo > A.hi).any():
        return best, at, ext
    for X, Y in ((A, B), (B, A)):
        P = X.samples(spacing)
        d = Y.depth(P)
        k = d > 1e-4
        if k.any():
            i = int(d.argmax())
            q = P[k]
            ext = max(ext, float(np.linalg.norm(q.max(0) - q.min(0))))
            if d[i] > best:
                best, at = float(d[i]), P[i]
    return best, at, ext


def gap(A, B, spacing=0.025, limit=None):
    """distance between two solids, 0 when they touch or overlap"""
    lo = np.maximum(A.lo - B.hi, B.lo - A.hi)
    box = float(np.linalg.norm(np.maximum(lo, 0)))
    if limit is not None and box > limit:
        return box
    g = np.inf
    for X, Y in ((A, B), (B, A)):
        P = X.samples(spacing)
        if limit is not None:
            P = P[Y.near(P, limit)]
            if not len(P):
                continue
        g = min(g, float(Y.dist(P).min()))
        if g <= 1e-4:
            return 0.0
    return g


# ---- GLB pieces ----

class Glb:
    def __init__(self, path):
        self.path = path
        self.js, self.bin = cop._split(glb.view(path))
        self.nodes = self.js['nodes']
        self.byname = {}
        for i, n in enumerate(self.nodes):
            self.byname.setdefault(n.get('name', ''), i)

    def tops(self):
        t = self.js['scenes'][self.js.get('scene', 0)]['nodes']
        while len(t) == 1 and 'mesh' not in self.nodes[t[0]] and self.nodes[t[0]].get('children'):
            t = self.nodes[t[0]]['children']
        return t

    def piece(self, i, skip=None):
        """dict of arrays for node i's subtree in its own frame: T (n,3,3), UV (n,3,2) or nan, NR (n,3,3) or nan, mat (n), node (n)"""
        ident = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
        st = [(i, ident)]
        T, UV, NR, M, ND = [], [], [], [], []
        js, bi = self.js, self.bin
        while st:
            n, m = st.pop()
            nd = self.nodes[n]
            nm = nd.get('name', '').lower()
            if 'convcolonly' in nm or 'collider' in nm or (skip and skip(nm)):
                continue
            if n != i:
                m = glb._mat_mul(m, glb.node_matrix(nd))
            for c in nd.get('children', []):
                st.append((c, m))
            if 'mesh' not in nd:
                continue
            X = np.array(m, float).reshape(4, 4)
            X = X if abs(X[3, :3]).max() < 1e-9 else X.T
            for p in js['meshes'][nd['mesh']]['primitives']:
                if p.get('mode', 4) != 4:
                    continue
                at = p['attributes']
                v = cop.accessor(js, bi, at['POSITION'])
                if v is None or not len(v):
                    continue
                v = v.astype(float) @ X[:3, :3].T + X[:3, 3]
                ix = cop.accessor(js, bi, p['indices']).reshape(-1).astype(np.int64) if 'indices' in p else np.arange(len(v))
                ix = ix[:len(ix) // 3 * 3].reshape(-1, 3)
                T.append(v[ix])
                uv = cop.accessor(js, bi, at['TEXCOORD_0']) if 'TEXCOORD_0' in at else None
                UV.append(uv.astype(float)[ix] if uv is not None else np.full((len(ix), 3, 2), np.nan))
                nr = cop.accessor(js, bi, at['NORMAL']) if 'NORMAL' in at else None
                if nr is not None:
                    nr = nr.astype(float) @ np.linalg.inv(X[:3, :3])
                    NR.append(nr[ix])
                else:
                    NR.append(np.full((len(ix), 3, 3), np.nan))
                M.append(np.full(len(ix), p.get('material', -1)))
                ND.append(np.full(len(ix), n))
        if not T:
            return None
        return {'T': np.concatenate(T), 'UV': np.concatenate(UV), 'N': np.concatenate(NR), 'mat': np.concatenate(M).astype(int), 'node': np.concatenate(ND)}

    def mat(self, k):
        ms = self.js.get('materials') or []
        return ms[k] if 0 <= k < len(ms) else {}
