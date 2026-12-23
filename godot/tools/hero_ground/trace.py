"""Light that does not move with the hour, traced once: how much sky each point sees, how much sunlit rock it faces, and
how high the horizon stands toward the evening sun. Rays are Embree's (embreex); two threads."""
import os
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from embreex import mesh_construction as mc
from embreex import rtcore_scene as rs

N_T = int(os.environ.get('HERO_THREADS', '2'))
AZ = (225.0, 255.0, 285.0, 315.0)          # compass bearings of the stored horizons
SUN_REF = (273.0, 14.0)                    # the evening the bounce is traced for


def sun_dir(az, alt):
    a, e = np.radians(az), np.radians(alt)
    return np.array([np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)], np.float32)


class Scene:
    def __init__(self, meshes):
        """meshes: [(V (n,3), F (m,3))]"""
        self.s = rs.EmbreeScene()
        V, F, b = [], [], 0
        for v, f in meshes:
            V.append(np.asarray(v, np.float32))
            F.append(np.asarray(f, np.int32) + b)
            b += len(v)
        self.V, self.F = np.concatenate(V), np.concatenate(F)
        self.m = mc.TriangleMesh(self.s, self.V, self.F)
        a, b, c = (self.V[self.F[:, k]] for k in range(3))
        n = np.cross(b - a, c - a)
        self.N = n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)

    def run(self, o, d, q='INTERSECT', dists=None):
        o, d = np.asarray(o, np.float32), np.asarray(d, np.float32)
        k = np.array_split(np.arange(len(o)), max(1, N_T * 4))
        f = lambda i: self.s.run(o[i], d[i], query=q, dists=None if dists is None else dists[i])
        with ThreadPoolExecutor(N_T) as ex:
            return np.concatenate(list(ex.map(f, k)))

    def hit(self, o, d):
        return self.run(o, d) >= 0


def _frame(n):
    s = np.where(n[:, 2] >= 0, 1.0, -1.0)
    a = -1.0 / (s + n[:, 2])
    b = n[:, 0] * n[:, 1] * a
    t = np.stack([1 + s * n[:, 0] ** 2 * a, s * b, -s * n[:, 0]], 1)
    u = np.stack([b, s + n[:, 1] ** 2 * a, -n[:, 1]], 1)
    return t.astype(np.float32), u.astype(np.float32)


def light(sc, P, N, rays=40, eps=0.12, seed=1):
    """(sky, bounce): cosine-weighted share of the sky seen (1 on open flat ground, a half on an open wall), and the
    share of the view filled with rock the evening sun lights"""
    P, N = np.asarray(P, np.float32), np.asarray(N, np.float32)
    t, u = _frame(N)
    sky, bou = np.zeros(len(P), np.float32), np.zeros(len(P), np.float32)
    rng = np.random.default_rng(seed)
    sd = sun_dir(*SUN_REF)
    o = P + N * eps
    rot = rng.random(len(P), np.float32)
    for k in range(rays):
        r1 = (k + rng.random(len(P), np.float32)) / rays
        ph = 2 * np.pi * np.modf(k * 0.61803399 + rot)[0]
        r = np.sqrt(r1)
        d = t * (r * np.cos(ph))[:, None] + u * (r * np.sin(ph))[:, None] + N * np.sqrt(np.maximum(0, 1 - r1))[:, None]
        d = d.astype(np.float32)
        h = sc.run(o, d)
        miss = h < 0
        sky += miss & (d[:, 1] > 0)
        # rays that leave downward see the haze and the lit rift floor: a third as bright as the sky
        bou += np.where(miss & (d[:, 1] <= 0), 0.33, 0)
        i = np.nonzero(~miss)[0]
        if len(i):
            fn = sc.N[h[i]]
            fn = np.where((fn * d[i]).sum(1, keepdims=True) > 0, -fn, fn)
            lit = np.maximum(fn @ sd, 0)
            j = np.nonzero(lit > 0.05)[0]
            if len(j) and k % 2 == 0:          # the second ray for every other sample is plenty
                dist = sc.run(o[i[j]], d[i[j]], 'DISTANCE')
                q = o[i[j]] + d[i[j]] * (dist - 0.05)[:, None] + fn[j] * 0.1
                sh = sc.hit(q.astype(np.float32), np.repeat(sd[None], len(q), 0).astype(np.float32))
                bou[i[j]] += np.where(sh, 0, lit[j]) * 2
    return sky / rays, bou / rays


def horizons(sc, P, N, eps=0.35, steps=(1.5, 3, 5, 7, 9.5, 12, 15, 18.5, 22.5, 27, 33, 40)):
    """for each bearing in AZ, the sun's altitude (degrees) at which the point comes into light; 48 = never"""
    P, N = np.asarray(P, np.float32), np.asarray(N, np.float32)
    o = P + N * eps
    H = np.full((len(P), len(AZ)), 48.0, np.float32)
    for a, az in enumerate(AZ):
        for alt in reversed(steps):
            d = np.repeat(sun_dir(az, alt)[None], len(P), 0)
            i = np.nonzero(H[:, a] >= (48.0 if alt == steps[-1] else 0))[0]
            clear = ~sc.hit(o, d)
            H[:, a] = np.where(clear, np.minimum(H[:, a], alt), H[:, a])
        # a clear low sun under a blocked higher one (an overhang) still counts as lit: keep the lowest clear altitude
    return H
