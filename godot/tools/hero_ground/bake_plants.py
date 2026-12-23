"""What grows on the rim besides the grass: cloud pines, grey shrubs, heath, blush cushions and sky poppies.

The pines keep the trunk and the branching of scanned trees (Poly Haven's island trees); each of the scan's twigs carries a
tuft of needles instead of its leaves, so the tree reads as Oidong's leaning cloud pine. A tree or a shrub is its wood
and a list of tufts that Godot draws as instances; the small plants are whole meshes placed many times.

    HERO_SCANS=<folder of the scans> python bake_plants.py        # writes plants.bin, tex/wood_*.webp (after bake_maps.py)
"""
import json
import os
import time

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

import land
import meshpack
import pack
import trace
from bake_rocks import cached, simplify
from bake_tex import LUM, TEX, lin, regrade
from land import fbm, noise

PH = os.environ.get('HERO_SCANS', '')
CELL = 32.0
FAR_CELL = 128.0
BARK = ('4a3a30', '8a6f5c', 'c9b49e')


def hexc(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


def prims(scan, node):
    d = os.path.join(PH, scan)
    g = json.load(open(os.path.join(d, scan + '.gltf'), encoding='utf-8'))
    raw = open(os.path.join(d, g['buffers'][0]['uri']), 'rb').read()

    def acc(i):
        a = g['accessors'][i]
        v = g['bufferViews'][a['bufferView']]
        t = {5126: '<f4', 5125: '<u4', 5123: '<u2'}[a['componentType']]
        n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3}[a['type']]
        return np.frombuffer(raw, t, a['count'] * n, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, n)
    s = np.array(g['nodes'][node].get('scale') or [1, 1, 1], float)
    o = {}
    for p in g['meshes'][g['nodes'][node]['mesh']]['primitives']:
        A = p['attributes']
        k = g['materials'][p['material']]['name'].replace(scan, '').strip('_') or 'wood'
        o[k] = (acc(A['POSITION']) * s, acc(A['NORMAL']).astype(float), acc(A['TEXCOORD_0']).astype(float), acc(p['indices']).reshape(-1, 3).astype(np.uint32))
    return o


def parts(V, F):
    """label of the connected piece each vertex belongs to"""
    u, inv = np.unique(np.round(V * 2e4).astype(np.int64), axis=0, return_inverse=True)
    f = inv.reshape(-1)[F]
    k, l = connected_components(coo_matrix((np.ones(len(f) * 2), (np.r_[f[:, 0], f[:, 1]], np.r_[f[:, 1], f[:, 2]])), shape=(len(u), len(u))), directed=False)
    return k, l[inv.reshape(-1)]


# --------------------------------------------------------------------------------------------------------- small meshes
class Leafy:
    """blades and leaves: a midline with a half width to either side, so a shader can keep each at least a pixel wide.
    NORMAL is the light's normal (bent outward), CUSTOM0 the way across the blade and how it moves in wind"""
    def __init__(s):
        s.V, s.N, s.U, s.X, s.C, s.F, s.n = [], [], [], [], [], [], 0

    def strip(s, P, across, hw, nrm, col, ao, flex, t=None):
        """P: points up the midline; hw: half width at each (0 at the end makes a point)"""
        P, hw = np.asarray(P, float), np.asarray(hw, float)
        m = len(P)
        t = np.linspace(0, 1, m) if t is None else t
        ao = np.broadcast_to(ao, (m,))
        col = np.broadcast_to(np.asarray(col, float), (m, 3))
        nrm = np.broadcast_to(np.asarray(nrm, float), (m, 3))
        flex = np.broadcast_to(flex, (m,))
        row = []
        for i in range(m):
            if hw[i] <= 0:
                row.append((s.n, s.n))
                e = [0.0]
            else:
                row.append((s.n, s.n + 1))
                e = [-hw[i], hw[i]]
            for q in e:
                s.V.append(P[i])
                s.N.append(nrm[i])
                s.U.append((q, t[i]))
                s.X.append((*across, flex[i]))
                s.C.append((*col[i], ao[i] * 255))
                s.n += 1
        for (a, b), (c, d) in zip(row[:-1], row[1:]):
            if a != b:
                s.F.append((a, b, d))
            if c != d:
                s.F.append((a, d, c))

    def solid(s, V, F, N, col, ao, flex=0.0):
        """a closed form (the body of a cushion)"""
        s.F += [tuple(q + s.n for q in f) for f in F]
        for v, n in zip(V, N):
            s.V.append(v)
            s.N.append(n)
            s.U.append((0, 0.5))
            s.X.append((1, 0, 0, flex))
            s.C.append((*col, ao * 255))
            s.n += 1

    def surface(s):
        X = np.array(s.X, float)
        c0 = np.concatenate([np.clip(np.round(X[:, :3] * 127 + 128), 0, 255), np.clip(np.round(X[:, 3:] * 255), 0, 255)], 1)
        F = np.array(s.F)
        return meshpack.surface(np.array(s.V), unit(np.array(s.N)), F, np.clip(np.round(np.array(s.C)), 0, 255), np.array(s.U), c0, quant=None)


def unit(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


def side(d, a):
    """a direction across d, turned by a"""
    q = np.cross(d, [0.0, 1.0, 0.0] if abs(d[1]) < 0.9 else [1.0, 0.0, 0.0])
    q = unit(q)
    return q * np.cos(a) + np.cross(d, q) * np.sin(a)


def needles(rng, n, wide):
    """a twig's end: 1 unit of stick along +y with n needles standing round its outer half"""
    m = Leafy()
    m.strip([(0, -0.1, 0), (0, 1.0, 0)], (1, 0, 0), [0.030, 0.018], (0, 1, 0), hexc('6b5648'), 0.6, 0)
    a0 = rng.uniform(0, 6.283)
    for i in range(n):
        u = (i + 0.5) / n
        a = a0 + i * 2.39996
        th = np.radians(20 + 62 * (1 - u) ** 0.8 + rng.normal(0, 7))
        d = np.array([np.sin(th) * np.cos(a), np.cos(th), np.sin(th) * np.sin(a)])
        b = np.array([0, 0.30 + 0.72 * u, 0])
        L = rng.uniform(0.62, 0.92)
        c = hexc('3b4a37') * (1 - u) + hexc('66775a') * u
        m.strip([b, b + d * L + np.array([0, -0.04, 0])], side(d, rng.uniform(0, 3.14)), [0.0112 * wide, 0], unit(d + [0, 0.6, 0]), [c * 0.84, c * 1.08], [0.62, 1.0], [0.1, 0.6])
    return m


def sprig(rng, n, wide, c0, c1):
    """a shrub's shoot: 1 unit of stick along +y, small leaves up it"""
    m = Leafy()
    m.strip([(0, -0.15, 0), (0, 0.95, 0)], (1, 0, 0), [0.018, 0.010], (0, 1, 0), hexc('7a6858'), 0.55, 0)
    for i in range(n):
        u = (i + 0.6) / n
        a = i * 2.39996
        th = np.radians(66 - 44 * u + rng.normal(0, 9))
        d = np.array([np.sin(th) * np.cos(a), np.cos(th), np.sin(th) * np.sin(a)])
        b = np.array([0, 0.12 + 0.86 * u, 0])
        L = rng.uniform(0.30, 0.42) * (1.15 - 0.4 * u)
        c = c0 * (1 - u) + c1 * u
        c = c * rng.uniform(0.88, 1.12)
        m.strip([b, b + d * L * 0.52, b + d * L], side(d, np.pi / 2 + rng.normal(0, 0.4)), [0, 0.060 * wide, 0], unit(d * 0.5 + [0, 0.9, 0]), [c * 0.85, c, c * 1.05], [0.6, 0.9, 1.0], [0.1, 0.25, 0.5])
    return m


def dome(n1, n2):
    """half a sphere, a little below the ground: (V, F)"""
    V = [(0, 1, 0)]
    F = []
    for i in range(1, n1 + 1):
        th = np.pi * 0.56 * i / n1
        for j in range(n2):
            a = 6.2832 * (j + 0.5 * (i % 2)) / n2
            V.append((np.sin(th) * np.cos(a), np.cos(th), np.sin(th) * np.sin(a)))
    for j in range(n2):
        F.append((0, 1 + (j + 1) % n2, 1 + j))
    for i in range(1, n1):
        a, b = 1 + (i - 1) * n2, 1 + i * n2
        for j in range(n2):
            k = (j + 1) % n2
            F += [(a + j, a + k, b + j), (a + k, b + k, b + j)] if i % 2 == 0 else [(a + j, b + k, b + j), (a + j, a + k, b + k)]
    return np.array(V, float), F


def cushion(rng, lv, bloom):
    """a clipped-looking cushion a metre across at scale 1 (0.32 high), its flowers standing just clear of it"""
    m = Leafy()
    H = 0.62
    V, F = dome((5, 3, 2)[lv], (12, 8, 6)[lv])
    lump = np.array([1 + 0.10 * noise(v[0] * 2.1 + bloom, v[1] * 2.1, v[2] * 2.1, 951) for v in V])
    P = V * lump[:, None] * [0.47, 0.47 * H, 0.47]
    N = unit(V * [1, 1 / H, 1])
    m.solid(P, F, N, hexc('565f4a') if lv < 2 else hexc('737c60'), 0.62)
    for i in range((560, 110, 0)[lv]):
        u = (i + 0.5) / (560, 110)[lv]
        y = 1 - 1.12 * u
        a = i * 2.39996
        r = np.sqrt(max(0, 1 - y * y))
        d = unit(np.array([r * np.cos(a), y, r * np.sin(a)]) + rng.normal(0, 0.10, 3))
        n = unit(d * [1, 1 / H, 1])
        b = d * [0.47, 0.47 * H, 0.47] * (1 + 0.10 * noise(d[0] * 2.1 + bloom, d[1] * 2.1, d[2] * 2.1, 951)) - n * 0.006
        q = unit(n + rng.normal(0, 0.55, 3))
        c = hexc('7c8768') * (1 - 0.5 * (a % 1)) + hexc('a9ae8c') * 0.5 * (a % 1)
        L = (0.030, 0.060)[lv] * rng.uniform(0.6, 1.4)
        m.strip([b, b + q * L], side(q, rng.uniform(0, 3.14)), [(0.0050, 0.0140)[lv], 0], n, [c * 0.62, c * 1.08], [0.6, 1.0], [0, 0.05])
    for i in range((int(34 * bloom), int(20 * bloom), int(12 * bloom))[lv]):
        y = 1 - 0.75 * rng.random()
        a = rng.uniform(0, 6.283)
        r = np.sqrt(max(0, 1 - y * y))
        d = np.array([r * np.cos(a), y, r * np.sin(a)])
        n = unit(d * [0.7, 1.2, 0.7] + rng.normal(0, 0.1, 3))
        b = d * [0.47, 0.47 * H, 0.47]
        t = b + n * rng.uniform(0.05, 0.11)
        c = hexc('f0b9c8') * rng.uniform(0.92, 1.06) if rng.random() < 0.75 else hexc('f7dfe4')
        if lv == 0:
            m.strip([b, t], side(n, a), [0.0022, 0.0018], n, hexc('8d9a66'), 0.8, [0, 0.35])
        # a head: petals round a deeper middle
        k = (6, 3, 2)[lv]
        for j in range(k):
            e = side(n, a + 6.283 * j / k)
            R = (0.026, 0.034, 0.05)[lv] * rng.uniform(0.85, 1.15)
            m.strip([t - e * 0.002, t + e * R * 0.6 + n * 0.007, t + e * R + n * 0.004], np.cross(n, e), [0.0035 if lv == 0 else 0, R * 0.52, 0 if lv else R * 0.26], unit(n + e * 0.3),
                    [c * [0.80, 0.52, 0.62], c, c * 1.03], [0.8, 1, 1], 0.35)
    return m


def poppy(rng, lv):
    """three or five sky poppies from one foot, half a metre tall at scale 1"""
    m = Leafy()
    k = 5 if rng.random() < 0.5 else 3
    for i in range((9, 5, 0)[lv]):
        a = i * 2.39996
        d = unit([np.cos(a), rng.uniform(0.35, 0.9), np.sin(a)])
        L = rng.uniform(0.10, 0.17)
        c = hexc('8fa983') * rng.uniform(0.85, 1.1)
        m.strip([d * 0.01, d * L * 0.6, d * L * [1, 0.55, 1]], side(d, np.pi / 2), [0.004, 0.012, 0], unit(d + [0, 1, 0]), [c * 0.6, c, c], [0.5, 0.9, 1], [0, 0.1, 0.2])
    for i in range(k):
        a = 6.283 * (i + rng.uniform(-0.3, 0.3)) / k
        lean = rng.uniform(0.04, 0.15)
        h = rng.uniform(0.30, 0.52)
        top = np.array([np.cos(a) * lean, h, np.sin(a) * lean])
        mid = np.array([np.cos(a) * lean * 0.45, h * 0.55, np.sin(a) * lean * 0.45])
        m.strip([(0, 0, 0), mid, top], (np.sin(a), 0, -np.cos(a)), [0.0028, 0.0022, 0.0018], unit([np.cos(a), 0.7, np.sin(a)]), hexc('93a67c'), [0.5, 0.9, 1], [0, 0.5, 1])
        n = unit([np.cos(a) * 0.5 + rng.normal(0, 0.2), 1.0, np.sin(a) * 0.5 + rng.normal(0, 0.2)])
        q = hexc('86b2ee') * rng.uniform(0.94, 1.04) if rng.random() < 0.8 else hexc('b4ccf2')
        R = rng.uniform(0.050, 0.070)
        for j in range((5, 4, 3)[lv]):
            e = side(n, 6.283 * j / (5, 4, 3)[lv])
            m.strip([top, top + e * R * 0.6 + n * R * 0.20, top + e * R + n * R * 0.42], np.cross(n, e), [0.004, R * 0.60, R * 0.36], unit(n * 0.8 + e * 0.4), [q * [0.86, 0.90, 0.98], q, q * 1.04], [0.85, 1, 1], 1.0)
        if lv == 0:
            for j in range(3):
                e = side(n, 2.1 * j)
                m.strip([top + n * 0.004, top + n * 0.012 + e * 0.008], np.cross(n, e), [0.006, 0], n, hexc('e8c65a'), 1, 1.0)
    return m


def heath(rng, lv):
    """a low grey-green bush a metre across at scale 1"""
    m = Leafy()
    n = (64, 34, 15)[lv]
    for i in range(n):
        u = (i + 0.5) / n
        a = i * 2.39996
        th = np.radians(4 + 76 * u ** 0.75)
        d = unit(np.array([np.sin(th) * np.cos(a), np.cos(th), np.sin(th) * np.sin(a)]) + rng.normal(0, 0.09, 3))
        L = (0.62 - 0.10 * u) * rng.uniform(0.84, 1.1)
        tip = d * L * [0.86, 0.92, 0.86]
        s0 = d * L * 0.25
        g = hexc('707f52') * (1 - 0.4 * rng.random()) + hexc('a9b488') * 0.4 * rng.random()
        if rng.random() < 0.16:
            g = hexc('93694c')
        nn = unit(d + [0, 0.35, 0])
        m.strip([s0 * 0.2, s0 * 1.2, tip], side(d, a), [0.004 * (1, 1.5, 3)[lv], 0.003 * (1, 1.5, 3)[lv], 0.001], nn, hexc('6f5d4e'), [0.3, 0.45, 0.8], [0, 0.1, 0.4])
        k = (7, 5, 3)[lv]
        for j in range(k):
            v = (j + 0.5) / k
            b = s0 + (tip - s0) * (0.25 + 0.75 * v)
            e = unit(side(d, j * 2.39996 + i) * (0.95 - 0.5 * v) + d * (0.45 + 0.6 * v))
            l = (0.075, 0.10, 0.17)[lv] * rng.uniform(0.8, 1.2)
            w = (0.0085, 0.017, 0.040)[lv]
            c = g * (0.72 + 0.42 * v)
            m.strip([b, b + e * l * 0.5, b + e * l], side(e, rng.uniform(0, 3.14)), [0, w, 0], nn, [c * 0.8, c, c * 1.06], [0.35 + 0.35 * v, 0.55 + 0.4 * v, 0.7 + 0.3 * v], [0.1, 0.25, 0.4])
    return m


SCRUB = (('454d32', '7c835c'), ('565f49', '8c937a'), ('5a4c38', '8f7a52'))         # olive, sage, dry


def scrub(rng, lv, v):
    """a rounded bush a metre across at scale 1, for the land past the path. Near it is stems, twigs and small leaves over a dark
    heart (levels 0 and 1); from where a leaf is less than a pixel, clusters over the same heart (2 and 3)"""
    m = Leafy()
    H = (0.72, 0.60, 0.52)[v]
    a, b = (hexc(q) for q in SCRUB[v])
    env = np.array([0.50, 0.96 * H, 0.50])                           # how far it reaches each way
    lump = lambda d: 1 + 0.30 * noise(d[0] * 2.3 + v * 7, d[1] * 2.3, d[2] * 2.3, 955)
    V, F = dome((3, 3, 3, 2)[lv], (8, 8, 8, 6)[lv])
    k = (0.62, 0.68, 0.80, 0.84)[lv]
    m.solid(V * np.array([lump(q) for q in V])[:, None] * env * k, F, unit(V * [1, 1 / H, 1]), a * (0.62, 0.62, 0.66, 0.70)[lv], (0.34, 0.34, 0.36, 0.40)[lv])
    if lv > 1:
        n = (120, 13)[lv - 2]
        for i in range(n):
            y = 1 - 1.10 * (i + 0.5) / n
            t = i * 2.39996
            r = np.sqrt(max(0, 1 - y * y))
            d = np.array([r * np.cos(t), y, r * np.sin(t)])
            o = unit(d * [1, 1 / H, 1] + rng.normal(0, 0.16, 3))
            p = d * env * 0.76 * lump(d)
            q = unit(o * 0.8 + [0, 0.55, 0] + rng.normal(0, 0.22, 3))
            L = (0.15, 0.40)[lv - 2] * rng.uniform(0.75, 1.25)
            g = (a + (b - a) * rng.random()) * rng.uniform(0.86, 1.12)
            hi = 0.42 + 0.58 * np.clip(y * 0.6 + 0.45, 0, 1)
            m.strip([p, p + q * L * 0.55, p + q * L], side(q, rng.uniform(0, 3.14)), [0, L * (0.34, 0.42)[lv - 2], 0], o, [g * 0.72, g, g * 1.10], [hi * 0.6, hi, min(1, hi * 1.1)], [0, 0.1, 0.25])
        return m
    stems, twigs, leaves = ((36, 8, 12), (22, 5, 4))[lv]
    wood, up = hexc('6a584a'), np.array([0, 1.0, 0])
    for i in range(stems):
        u = (i + 0.5) / stems
        az = i * 2.39996 + rng.normal(0, 0.2)
        th = np.radians(5 + 82 * u ** 0.78)
        d = np.array([np.sin(th) * np.cos(az), np.cos(th), np.sin(th) * np.sin(az)])
        tip = d * env * lump(d) * rng.uniform(0.84, 1.10)
        root = tip * [0.10, 0, 0.10]
        mid = (root + tip) * 0.5 + up * 0.10 * np.sin(th)            # stems rise first, then lean out
        at = lambda t: root * (1 - t) ** 2 + mid * 2 * t * (1 - t) + tip * t * t
        m.strip([root, at(0.5), tip], side(d, rng.uniform(0, 3.14)), np.array([0.010, 0.007, 0.003]) * (1, 1.6)[lv], unit(d + up * 0.3), [wood * 0.6, wood * 0.85, wood], [0.2, 0.4, 0.8], [0, 0.1, 0.25])
        lone = rng.uniform(0.80, 1.14)                               # a stem's own shade of green, some gone dry
        dry = rng.random() < 0.10
        for j in range(twigs):
            w = 0.30 + 0.70 * (j + 0.6) / twigs
            p = at(min(w, 1.0))
            e = unit(unit(at(min(w, 0.98) + 0.02) - at(min(w, 0.98))) * (0.35 + 0.6 * w) + side(d, j * 2.39996 + i * 0.7) * (0.95 - 0.5 * w) + up * 0.18)
            T = (0.155, 0.185)[lv] * rng.uniform(0.8, 1.2) * (1.15 - 0.35 * w)
            q = p + e * T
            m.strip([p, q], side(e, rng.uniform(0, 3.14)), np.array([0.0030, 0.0014]) * (1, 1.8)[lv], unit(d + up * 0.3), wood * 0.9, [0.45, 0.75], [0.2, 0.35])
            for n in range(leaves):
                f = (n + 0.7) / leaves
                r = p + e * T * f
                l = unit(side(e, n * 2.39996 + j) * (0.95 - 0.45 * f) + e * (0.45 + 0.5 * f) + up * 0.12)
                L = (0.037, 0.100)[lv] * rng.uniform(0.70, 1.30)
                x = side(l, rng.uniform(0, 3.14))
                o = unit(r / env / env + up * 0.15)
                face = np.cross(l, x)
                face = face * (1 if face @ o >= 0 else -1)
                g = (a + (b - a) * np.clip(rng.normal(0.45 + 0.25 * f, 0.24), 0, 1)) * lone * rng.uniform(0.86, 1.14)
                if dry:
                    g = g * 0.35 + hexc('927a55') * 0.65
                hi = np.clip(0.24 + 0.80 * np.linalg.norm(r / env) ** 2.2, 0, 1) * (0.62 + 0.38 * np.clip(r[1] / (0.30 * H), 0, 1))
                m.strip([r, r + l * L * 0.52, r + l * L], x, [0, (0.0094, 0.031)[lv], 0], unit(o * 0.62 + face * 0.55), [g * 0.80, g, g * 1.10], [hi * 0.75, hi, min(1, hi * 1.08)], [0.2, 0.3, 0.45])
    return m


BUSH = (0.046, 0.120, 0.260)              # metres of error the engine takes a bush's coarser levels for: 45, 115 and 250 m at 900 lines
NEAR_BUSH = 150.0                         # metres from the path within which a bush is a node of its own


def leveled(ms, edges):
    """one surface of several builds of a thing: all their vertices, the first one's triangles, the others' as its coarser levels"""
    m, at, parts_ = Leafy(), 0, []
    for q in ms:
        parts_.append([tuple(i + at for i in f) for f in q.F])
        m.V += q.V; m.N += q.N; m.U += q.U; m.X += q.X; m.C += q.C
        at += len(q.V)
    m.F = parts_[0]
    h, b = m.surface()
    h['lods'] = []
    for j, (e, F) in enumerate(zip(edges, parts_[1:])):
        b['l%d' % j] = np.asarray(F, '<u2')[:, [0, 2, 1]].reshape(-1)
        h['lods'].append(dict(edge=e, n=len(F) * 3))
    return h, b


# ------------------------------------------------------------------------------------------------------- trees and shrubs
def tufts_of(C, D, S, wood, rng, blob, r=0.5):
    """light for a list of tufts: how much sky each sees through the others, and which way its pad faces"""
    t = cKDTree(C)
    mid = np.array([C[q].mean(0) for q in t.query_ball_point(C, r, workers=2)])
    out = unit((C - mid) / r * 1.8 + [0, 0.35, 0] + D * 0.25)
    X = unit(np.cross(D, rng.normal(0, 1, C.shape)))
    Y = np.cross(D, X)
    b = blob * S[:, None]
    e = D * S[:, None] * 0.6
    Q = [np.stack([C + e - X * b, C + e + X * b, C + e + D * b * 1.4], 1), np.stack([C + e - Y * b, C + e + Y * b, C + e - D * b * 0.6], 1)]
    V = np.concatenate(Q).reshape(-1, 3)
    F = np.arange(len(V)).reshape(-1, 3)
    m = [(V, F)]
    if wood is not None:
        m.append(wood)
    sc = trace.Scene(m)
    P = C + e * 1.5 + out * b * 0.8
    sky = np.zeros(len(C))
    for n in (out, unit(out + [0, 1, 0])):
        s, _ = trace.light(sc, P, n, rays=40, eps=0.02)
        sky += 0.5 * s
    return out, np.clip(sky * 1.15, 0.05, 1)


def instances(C, D, S, out, sky, rng):
    """the MultiMesh buffer: 3x4 transform rows, then (sky, a number of its own, the pad's way out as an octahedron, in the tuft's own frame)"""
    n = len(C)
    order = rng.permutation(n)
    C, D, S, out, sky = C[order], D[order], S[order], out[order], sky[order]
    a = rng.uniform(0, 6.283, n)
    X = unit(np.cross(D, np.where(np.abs(D[:, 1:2]) < 0.9, [[0.0, 1.0, 0.0]], [[1.0, 0.0, 0.0]])))
    Z = np.cross(X, D)
    x = X * np.cos(a)[:, None] + Z * np.sin(a)[:, None]
    z = np.cross(x, D)
    B = np.stack([x, D, z], -1) * S[:, None, None]
    out = np.stack([(x * out).sum(1), (D * out).sum(1), (z * out).sum(1)], 1)          # in the tuft's own frame
    o = np.abs(out).sum(1, keepdims=True)
    q = out / o
    e = np.where(q[:, 1:2] >= 0, q[:, [0, 2]], (1 - np.abs(q[:, [2, 0]])) * np.where(q[:, [0, 2]] >= 0, 1, -1))
    M = np.concatenate([B[:, 0], C[:, :1], B[:, 1], C[:, 1:2], B[:, 2], C[:, 2:3], sky[:, None], rng.random((n, 1)), e], 1)
    return (np.round(M * 2048) / 2048).astype('<f4')


def wood_map(k, scan, name):
    """a trunk's own picture, regraded to the pine's bark"""
    t = os.path.join(PH, scan, 'textures')
    if not os.path.isdir(t):
        t = os.path.join(PH, scan)
    im = lambda q, m: np.asarray(Image.open(os.path.join(t, name + q)).convert(m).resize((1024, 1024), Image.LANCZOS)) / 255.0
    c, n, a = im('_diff_1k.jpg', 'RGB'), im('_nor_gl_1k.jpg', 'RGB'), im('_arm_1k.jpg', 'RGB')
    y = lin(c) @ LUM
    m = np.clip((np.log(np.maximum(y, 1e-3)) - ndimage.gaussian_filter(np.log(np.maximum(y, 1e-3)), 24)) * 0.5 + 0.5, 0, 1)
    b = 0
    for q, z, ql in ((np.dstack([regrade(c, BARK, 0.30, 0.95), m]), 'c', 76), (np.dstack([n[..., 0], n[..., 1], np.clip(a[..., 1], 0.4, 1), a[..., 0]]), 'n', 80)):
        p = os.path.join(TEX, 'wood_%d_%s.webp' % (k, z))
        Image.fromarray(np.round(np.clip(q, 0, 1) * 255).astype(np.uint8), 'RGBA').save(p, quality=ql, method=6, exact=True, alpha_quality=60)
        b += os.path.getsize(p)
    return b


def pine(scan, k, rng):
    """(wood, instances) of a cloud pine from a scanned island tree"""
    p = prims(scan, 0)
    V, N, UV, F = p['wood']
    F, _ = simplify(V, np.concatenate([N, UV * 2], 1), [0.3, 0.3, 0.3, 0.5, 0.5], F, 9000)
    use, inv = np.unique(F.reshape(-1), return_inverse=True)
    V, N, UV, F = V[use], N[use], UV[use], inv.reshape(-1, 3)
    L = [simplify(V, np.concatenate([N, UV * 0.5], 1), [0.1] * 3 + [0.05] * 2, F, len(F) * q, 1.0) for q in (0.3, 0.08)]
    # a twig a piece: its foot is the end nearest older wood, its way the line to its far end
    B, _, _, bf = p['branches']
    n, l = parts(B, bf)
    c = np.stack([np.bincount(l, B[:, i], n) for i in range(3)], 1) / np.bincount(l, minlength=n)[:, None]
    d = B - c[l]
    cov = np.stack([np.bincount(l, d[:, i] * d[:, j], n) for i in range(3) for j in range(3)], 1).reshape(n, 3, 3)
    ax = np.linalg.eigh(cov)[1][:, :, 2]
    s = (d * ax[l]).sum(1)
    lo, hi = np.full(n, 1e9), np.full(n, -1e9)
    np.minimum.at(lo, l, s)
    np.maximum.at(hi, l, s)
    e0, e1 = c + ax * lo[:, None], c + ax * hi[:, None]
    root = cKDTree(V[::3])
    # leaves sit toward a twig's far end
    lv = p['leaves'][0]
    m, ll = parts(lv, p['leaves'][3])
    lc = np.stack([np.bincount(ll, lv[:, i], m) for i in range(3)], 1) / np.bincount(ll, minlength=m)[:, None]
    lt = cKDTree(lc)
    n0, n1 = (np.array([len(q) for q in lt.query_ball_point(e, 0.05, workers=2)]) for e in (e0, e1))
    swap = np.where(n0 == n1, root.query(e1)[0] < root.query(e0)[0], n0 > n1)
    a, b = np.where(swap[:, None], e1, e0), np.where(swap[:, None], e0, e1)
    ln = np.linalg.norm(b - a, axis=1)
    keep = (ln > 0.02) & (lt.query(b)[0] < 0.10)
    a, b, ln = a[keep], b[keep], ln[keep]
    D = unit(unit(b - a) + [0, 0.45, 0])
    S = np.clip(ln, 0.055, 0.12) * rng.uniform(0.9, 1.15, len(ln))
    C = b - D * S[:, None] * 0.55
    out, sky = tufts_of(C, D, S, (V, F), rng, 0.42)
    st, _ = trace.light(trace.Scene([(V, F), (np.concatenate([C, C + D * 0.12, C + np.cross(D, [0, 0, 1.0]) * 0.10]).reshape(3, -1, 3).transpose(1, 0, 2).reshape(-1, 3), np.arange(3 * len(C)).reshape(-1, 3))]), V, N, rays=32, eps=0.03)
    col = np.concatenate([np.full((len(V), 3), 255), np.clip(st * 255, 0, 255)[:, None]], 1)
    print(scan, 'wood', len(F), [len(q[0]) for q in L], 'twigs', n, 'tufts', len(C), 'length', np.percentile(ln, [5, 50, 95]).round(3), 'sky', sky.mean().round(2), 'top', V[:, 1].max().round(2), C[:, 1].max().round(2), flush=True)
    return dict(V=V, N=N, UV=UV, F=cached(F, len(V)), L=[(e, cached(f, len(V))) for f, e in L], col=col, at=instances(C, D, S, out, sky, rng))


def shrub(scan, node, rng, wood_tris, vox):
    p = prims(scan, node)
    lv = p['leaves'][0]
    m, ll = parts(lv, p['leaves'][3])
    lc = np.stack([np.bincount(ll, lv[:, i], m) for i in range(3)], 1) / np.bincount(ll, minlength=m)[:, None]
    key = np.floor(lc / vox).astype(np.int64)
    u, inv = np.unique(key, axis=0, return_inverse=True)
    inv = inv.reshape(-1)
    k = np.bincount(inv)
    C = np.stack([np.bincount(inv, lc[:, i]) for i in range(3)], 1) / k[:, None]
    C, k = C[k >= 3], k[k >= 3]
    V, N, UV, F = p['wood']
    n, l = parts(V, F)
    sz = np.bincount(l)
    big = np.argsort(-sz)[:260]
    F = F[np.isin(l[F[:, 0]], big)]
    F, _ = simplify(V, np.concatenate([N, UV], 1), [0.1] * 5, F, wood_tris, 1.0)
    use, inv = np.unique(F.reshape(-1), return_inverse=True)
    V, N, UV, F = V[use], N[use], UV[use], inv.reshape(-1, 3)
    mid = C.mean(0) * [1, 0.45, 1]
    D = unit(unit(C - mid) + [0, 0.5, 0] + rng.normal(0, 0.25, C.shape))
    S = vox * 1.55 * np.clip((k / np.median(k)) ** 0.25, 0.8, 1.3) * rng.uniform(0.85, 1.15, len(k))
    C = C - D * S[:, None] * 0.5
    out, sky = tufts_of(C, D, S, (V, F), rng, 0.38)
    col = np.tile([150, 132, 118, 150], (len(V), 1))
    print(scan, node, 'wood', len(F), 'sprigs', len(C), 'sky', sky.mean().round(2), 'top', C[:, 1].max().round(2), flush=True)
    return dict(V=V, N=N, UV=UV * 0, F=cached(F, len(V)), L=[], col=col, at=instances(C, D, S, out, sky, rng))


# --------------------------------------------------------------------------------------------------------------- placing
# the pines, by hand, in ones and threes (never an even number): kind, x, z, turn (degrees), size, lean (degrees, downwind)
PINES = [
    ('pine1', -4.6, -3.2, 200, 1.55, 4),                                                  # beside the prow, over the path
    ('pine2', 15.0, -164.0, 215, 1.75, 0),                                                # on the bay's lip, leaning out
    ('pine1', 58.0, -139.0, 60, 1.5, 5), ('pine0', 63.5, -145.0, 140, 1.35, 6), ('pine2', 55.0, -148.5, 20, 1.5, 0),
    ('pine0', -112.0, -352.0, 250, 1.35, 7),                                              # the head
    ('pine2', -127.0, -392.0, 170, 1.5, 0),
    ('pine1', 92.0, -172.0, 10, 1.7, 5), ('pine0', 99.0, -180.0, 80, 1.5, 6), ('pine1', 85.0, -183.0, 160, 1.4, 4),
    ('pine0', 76.0, -66.0, 300, 1.5, 6), ('pine1', 69.0, -74.0, 30, 1.6, 5), ('pine0', 82.0, -77.0, 120, 1.25, 6),
    ('pine1', 24.0, 66.0, 90, 1.5, 5),
    ('pine0', 146.0, -292.0, 40, 1.5, 6), ('pine1', 156.0, -305.0, 310, 1.7, 5), ('pine2', 139.0, -309.0, 10, 1.5, 0),
]


class Field:
    def __init__(s):
        s.xs, s.zs, s.G = land.window('core')
        with np.load(os.path.join(land.CACHE, 'cover_core.npz')) as q:
            s.c = {k: q[k] for k in q.files}
        z, sm, lip = land.rim()
        s.z, s.lip, s.path = z, lip, land.path()
        with np.load(os.path.join(land.CACHE, 'core_top.npz')) as q:
            s.top = q['top'].astype(float)
        gz, gx = np.gradient(ndimage.gaussian_filter(s.top, 0.7), 0.25)
        s.steep = np.hypot(gx, gz)

    def at(s, a, x, z):
        i = np.clip(np.round((np.asarray(x) - s.xs[0]) / 0.25).astype(int), 0, len(s.xs) - 1)
        j = np.clip(np.round((np.asarray(z) - s.zs[0]) / 0.25).astype(int), 0, len(s.zs) - 1)
        return a[j, i]

    def h(s, x, z):
        return s.at(s.G['H'], x, z)


def small(rng, f):
    """cushions, heath and poppies: [(kind, x, z, size, turn, number)]"""
    P = []
    taken = {}

    def free(x, z, r):
        k = (int(np.floor(x / 1.5)), int(np.floor(z / 1.5)))
        for a in range(-1, 2):
            for b in range(-1, 2):
                for (u, v, q) in taken.get((k[0] + a, k[1] + b), ()):
                    if (u - x) ** 2 + (v - z) ** 2 < (0.55 * (q + r)) ** 2:
                        return False
        taken.setdefault(k, []).append((x, z, r))
        return True
    cov = lambda n, x, z: float(f.at(f.c[n], x, z)) / 255
    e = lambda x, z: float(f.at(f.G['e'], x, z))
    slab, crack = f.G['slab'], f.G['crack']
    lipx = lambda z: float(np.interp(z, f.z, f.lip))
    # cushions: in the joints of the shelf and on the thin turf behind it, in families
    for m in range(1500):
        z = rng.uniform(-470, 150)
        x = lipx(z) + (rng.normal(-1.5, 2.2) if rng.random() < 0.6 else rng.exponential(9.0))
        k = rng.choice([1, 3, 5, 7], p=[0.25, 0.35, 0.28, 0.12])
        big = rng.uniform(0.22, 0.62)
        for i in range(k):
            r = big * (1 if i == 0 else rng.uniform(0.35, 0.8))
            X, Z = x + rng.normal(0, 0.55) * (i > 0) * (1 + big), z + rng.normal(0, 0.55) * (i > 0) * (1 + big)
            s, c, g = float(f.at(slab, X, Z)), float(f.at(crack, X, Z)), cov('grass', X, Z)
            if e(X, Z) < 0.35 or cov('path', X, Z) > 0.15 or g > 0.45:
                continue
            if float(f.at(f.steep, X, Z)) > 0.55 or (s > 0.5 and rng.random() < 0.35):
                continue
            if fbm(X / 26.0, 0.4, Z / 26.0, 961, 3) < -0.10 and s < 0.5:
                continue
            if free(X, Z, r):
                P.append(('cushion%d' % rng.integers(3), X, Z, r, rng.uniform(0, 6.283), rng.random(), -0.03 * r))
    # heath: round the rocks, at the islands' edges, on the crests
    for m in range(5200):
        z = rng.uniform(-500, 180)
        x = lipx(z) + rng.exponential(30.0)
        if x - lipx(z) > 120 or x > f.xs[-1] - 4:              # past the fine map's edge the coarse one draws the ground
            continue
        n = fbm(x / 19.0, 0.6, z / 19.0, 962, 3)
        g, t = cov('grass', x, z), cov('contact', x, z)
        if n + 0.35 * min(t * 2, 1) < 0.13 or cov('path', x, z) > 0.03 or e(x, z) < 0.8 or float(f.at(slab, x, z)) > 0.5 or t > 0.55:
            continue
        r = rng.uniform(0.35, 0.95) * (0.8 + 0.5 * min(max(n, 0) * 3, 1))
        if float(f.at(f.G['d'], x, z)) < 0.9 + r * 0.6:
            continue
        if free(x, z, r):
            P.append(('heath%d' % rng.integers(3), x, z, r, rng.uniform(0, 6.283), rng.random(), -0.05 * r))
    # poppies: drifts on the lawns
    for m in range(52000):
        z = rng.uniform(-500, 180)
        x = lipx(z) + rng.exponential(26.0) + 0.5
        n = fbm(x / 11.0, 0.1, z / 11.0, 963, 3) + 0.4 * fbm(x / 41.0, 0.5, z / 41.0, 964, 2)
        g = cov('grass', x, z)
        if n + rng.normal(0, 0.04) < 0.15 or g > 0.42 or g < 0.03 or cov('path', x, z) > 0.10 or e(x, z) < 1.0 or float(f.at(slab, x, z)) > 0.4 or cov('contact', x, z) > 0.4 or x - lipx(z) > 100 or x > f.xs[-1] - 4:
            continue
        P.append(('poppy%d' % rng.integers(3), x, z, rng.uniform(0.34, 0.60), rng.uniform(0, 6.283), rng.random(), -0.01))
    return P


def shrubs(rng, f):
    P = []
    cov = lambda n, x, z: float(f.at(f.c[n], x, z)) / 255
    lipx = lambda z: float(np.interp(z, f.z, f.lip))
    for m in range(900):
        z = rng.uniform(-500, 175)
        x = lipx(z) + 4 + rng.exponential(38.0)
        n = fbm(x / 33.0, 0.2, z / 33.0, 965, 3)
        if x - lipx(z) > 170 or n + 0.25 * min(cov('contact', x, z) * 3, 1) < 0.17:
            continue
        s = rng.uniform(0.45, 1.0) * rng.choice([0.7, 1.0, 1.25])
        if float(f.at(f.G['d'], x, z)) < 2.2 + 1.2 * s or float(f.at(f.G['slab'], x, z)) > 0.6:
            continue
        if any((x - q[1]) ** 2 + (z - q[2]) ** 2 < (1.5 * (s + q[4])) ** 2 for q in P):
            continue
        if any((x - q[1]) ** 2 + (z - q[2]) ** 2 < 9 for q in PINES):
            continue
        P.append((rng.choice(['shrub0', 'shrub1'], p=[0.35, 0.65]), x, z, rng.uniform(0, 360), s * 0.8, rng.normal(0, 4)))
    return P


class Outer:
    """the metre grid round the core, for what stands far off"""
    def __init__(s):
        s.xs, s.zs, s.G = land.window('outer')
        gz, gx = np.gradient(s.G['H'], 1.0)
        s.g = np.stack([gx, gz], -1)
        s.hollow = ndimage.gaussian_filter(s.G['H'], 22) - s.G['H']

    def at(s, a, x, z):
        return a[int(np.clip(round(z - s.zs[0]), 0, len(s.zs) - 1)), int(np.clip(round(x - s.xs[0]), 0, len(s.xs) - 1))]


def far_scrub(rng, o):
    """bushes over the plateau from where the path's own plants end: thick in the hollows and round rock, none on the crests"""
    P, near = [], land.path()
    t = cKDTree(near)
    for m in range(60000):
        x, z = rng.uniform(o.xs[0] + 6, o.xs[-1] - 6), rng.uniform(o.zs[0] + 6, o.zs[-1] - 6)
        e = float(o.at(o.G['e'], x, z))
        if e < 1.5:
            continue
        d = t.query((x, z))[0]
        if d < 34:
            continue
        w = fbm(x / 74.0, 0.3, z / 74.0, 967, 4) + 0.35 * fbm(x / 17.0, 0.7, z / 17.0, 968, 2) + 0.10 * np.clip(float(o.at(o.hollow, x, z)), -1.5, 2.5) + 0.12 * np.exp(-e / 14.0)
        if w + rng.normal(0, 0.05) < 0.17 + 0.10 * np.exp(-(d - 34) / 25.0):
            continue
        s = rng.uniform(0.7, 1.5) * (1.0 + 0.9 * rng.random() ** 4)
        v = 2 if rng.random() < 0.16 else int(fbm(x / 120.0, 0.9, z / 120.0, 969, 2) > 0.02)
        P.append(('scrub%d' % v, x, z, s * 1.15, rng.uniform(0, 6.283), rng.random(), -0.06 * s))
    return P


def far_pines(rng, o):
    """more pines on the plateau, in ones and threes, where there is a hollow to stand in"""
    P, t = [], cKDTree(land.path())
    for m in range(4000):
        if len(P) >= 54:
            break
        x, z = rng.uniform(o.xs[0] + 20, o.xs[-1] - 20), rng.uniform(o.zs[0] + 20, o.zs[-1] - 20)
        if float(o.at(o.G['e'], x, z)) < 6 or t.query((x, z))[0] < 85 or any((x - q[1]) ** 2 + (z - q[2]) ** 2 < 60 ** 2 for q in P + PINES):
            continue
        if fbm(x / 210.0, 0.5, z / 210.0, 970, 3) + 0.08 * np.clip(float(o.at(o.hollow, x, z)), -1, 2) < 0.10:
            continue
        for i in range(rng.choice([1, 3, 5], p=[0.45, 0.4, 0.15])):
            X, Z = x + rng.normal(0, 5.5) * (i > 0), z + rng.normal(0, 5.5) * (i > 0)
            if float(o.at(o.G['e'], X, Z)) > 5:
                P.append(('pine%d' % rng.integers(3), X, Z, rng.uniform(0, 360), rng.uniform(1.25, 1.85), rng.uniform(2, 7)))
    return P


if __name__ == '__main__':
    t0 = time.time()
    rng = np.random.default_rng(land.SEED + 5)
    print('bark', sum(wood_map(k, s, s) for k, s in enumerate(('island_tree_01', 'island_tree_02', 'island_tree_03'))))
    W = {'pine%d' % k: dict(pine('island_tree_0%d' % (k + 1), k, rng), tuft='needles', layer=k) for k in range(3)}
    W['shrub0'] = dict(shrub('searsia_burchellii', 0, rng, 2600, 0.150), tuft='sprig', layer=-1)
    W['shrub1'] = dict(shrub('searsia_burchellii', 2, rng, 1500, 0.105), tuft='sprig', layer=-1)
    arr, meta = {}, []

    def add(name, m, b, **kw):
        m = dict(m, name=name, **kw)
        for q, v in b.items():
            arr['%d%s' % (len(meta), q)] = v
        meta.append(m)
    for k, w in W.items():
        m, b = meshpack.surface(w['V'], unit(w['N']), w['F'], w['col'], w['UV'], None, quant=1024)
        L = []
        for j, (e, F) in enumerate(w['L']):
            b['l%d' % j] = np.asarray(F, '<u2')[:, [0, 2, 1]].reshape(-1)
            L.append(dict(edge=e, n=int(F.size)))
        add(k, m, b, **(dict(lods=L) if L else {}))
        arr['at_' + k] = w['at']
    sage, pale = hexc('5d694c'), hexc('89946f')
    for lv in range(3):
        add('needles.%d' % lv, *needles(np.random.default_rng(31), (30, 13, 7)[lv], (1, 2.6, 6.0)[lv]).surface())
        add('sprig.%d' % lv, *sprig(np.random.default_rng(32), (11, 6, 4)[lv], (1, 1.7, 3.2)[lv], sage, pale).surface())
        for v in range(3):
            add('cushion%d.%d' % (v, lv), *cushion(np.random.default_rng(40 + v), lv, (1.0, 0.45, 1.5)[v]).surface())
            add('heath%d.%d' % (v, lv), *heath(np.random.default_rng(50 + v), lv).surface())
            add('poppy%d.%d' % (v, lv), *poppy(np.random.default_rng(60 + v), lv).surface())
        if lv < 2:
            for v in range(3):
                add('scrub%d.%d' % (v, lv), *scrub(np.random.default_rng(70 + v), lv + 2, v).surface())
    for v in range(3):
        add('bush%d' % v, *leveled([scrub(np.random.default_rng(80 + v), q, v) for q in range(4)], BUSH))
    f, o = Field(), Outer()
    trees = [(k, x, float(f.h(x, z)) - 0.06 * s, z, y, s, l) for k, x, z, y, s, l in PINES + shrubs(rng, f)]
    trees += [(k, x, float(o.at(o.G['H'], x, z)) - 0.10 * s, z, y, s, l) for k, x, z, y, s, l in far_pines(rng, o)]
    S = small(rng, f)
    # small plants in squares, a buffer for each: transform rows, then (a number, sky, 0, 0)
    G, buf, n0 = {}, [], 0
    for q in S:
        G.setdefault((q[0], int(np.floor(q[1] / CELL)), int(np.floor(q[2] / CELL))), []).append(q)
    groups = []
    sky = f.c['sky']
    for (k, cx, cz), L in sorted(G.items()):
        c = np.array([(cx + 0.5) * CELL, 0, (cz + 0.5) * CELL])
        c[1] = np.mean([f.h(q[1], q[2]) for q in L])
        for (_, x, z, s, a, h, dy) in L:
            d = 1.0
            gx, gz = (float(f.h(x + d, z) - f.h(x - d, z))) / (2 * d), (float(f.h(x, z + d) - f.h(x, z - d))) / (2 * d)
            up = unit(np.array([-gx, 1.6, -gz]))
            X = unit(np.cross(up, [np.sin(a), 0, np.cos(a)]))
            Z = np.cross(X, up)
            B = np.stack([X, up, Z], 1) * s
            p = np.array([x, float(f.at(f.top, x, z) if k.startswith('cushion') else f.h(x, z)) + dy, z]) - c
            buf.append(np.concatenate([B[0], [p[0]], B[1], [p[1]], B[2], [p[2]], [h, float(f.at(sky, x, z)) / 255, 0, 0]]))
        groups.append([k, n0, len(L)] + [round(float(q), 3) for q in c])
        n0 += len(L)
    far, G = far_scrub(rng, o), {}
    t = cKDTree(land.path())
    far = [(q[0].replace('scrub', 'bush') if t.query((q[1], q[2]))[0] < NEAR_BUSH else q[0], *q[1:]) for q in far]
    for q in far:
        G.setdefault((q[0], int(np.floor(q[1] / FAR_CELL)), int(np.floor(q[2] / FAR_CELL))), []).append(q)
    for (k, cx, cz), L in sorted(G.items()):
        c = np.array([(cx + 0.5) * FAR_CELL, 0, (cz + 0.5) * FAR_CELL])
        c[1] = np.mean([o.at(o.G['H'], q[1], q[2]) for q in L])
        for (_, x, z, s, a, h, dy) in L:
            g = o.at(o.g, x, z)
            up = unit(np.array([-g[0], 2.2, -g[1]]))
            X = unit(np.cross(up, [np.sin(a), 0, np.cos(a)]))
            B = np.stack([X * rng.uniform(0.85, 1.2), up * rng.uniform(0.75, 1.2), np.cross(X, up) * rng.uniform(0.85, 1.2)], 1) * s
            p = np.array([x, float(o.at(o.G['H'], x, z)) + dy, z]) - c
            buf.append(np.concatenate([B[0], [p[0]], B[1], [p[1]], B[2], [p[2]], [h, 1, 0, 0]]))
        groups.append([k, n0, len(L)] + [round(float(q), 3) for q in c])
        n0 += len(L)
    arr['at'] = (np.round(np.array(buf) * 2048) / 2048).astype('<f4')
    cnt = {}
    for q in S + far:
        cnt[q[0][:-1]] = cnt.get(q[0][:-1], 0) + 1
    n = pack.write(os.path.join(land.OUT, 'plants.bin'), dict(format='krator-hero-plants', surfaces=meta, groups=groups, trees=[[q[0]] + [round(float(v), 3) for v in q[1:]] for q in trees],
                   kinds={k: dict(tuft=w['tuft'], layer=w['layer'], n=len(w['at'])) for k, w in W.items()}), arr)
    print('small plants', cnt, 'groups', len(groups), 'trees and shrubs', len(trees))
    print({m['name']: [m['i'] // 3] + [q['n'] // 3 for q in m.get('lods', [])] for m in meta})
    print('plants.bin', n, round(time.time() - t0, 1), 's')
