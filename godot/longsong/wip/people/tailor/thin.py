"""a mesh of cloth thinned for the game. Points are dropped one by one onto a neighbour, the cheapest first, judged in a dozen postures at once. None is ever moved, so a point keeps its place in what was recorded;
the pattern stays a pattern: no triangle turns over in it, seams and hems are only thinned along themselves"""
import heapq, numpy as np


class Mesh:
    def __init__(s, P, T, Tu, UV, of, pid):
        """P (postures, points, 3); T triangles by point; Tu the same by corner of the pattern; UV those corners' places; of corner -> point; pid corner -> panel"""
        s.P = np.asarray(P, 'f8'); s.T = T.copy(); s.Tu = Tu.copy(); s.UV = UV; s.of = of; s.pid = pid; n = s.P.shape[1]; s.live = np.zeros(n, bool); s.live[T] = True; s.tri = [set() for _ in range(n)]; s.dead = np.zeros(len(T), bool); s.at = [{} for _ in range(n)]
        for c, p in enumerate(of):
            s.at[p][int(pid[c])] = c
        for i, t in enumerate(T):
            for p in t:
                s.tri[p].add(i)
        E = {}
        for i, t in enumerate(T):
            for a, b in ((0, 1), (1, 2), (2, 0)):
                E.setdefault((min(t[a], t[b]), max(t[a], t[b])), []).append(i)
        s.rim = {e for e, q in E.items() if len(q) == 1}; s.edge = np.zeros(n, bool)
        for a, b in s.rim:
            s.edge[a] = s.edge[b] = True
        K = len(s.P); s.Q = np.zeros((n, K, 4, 4))
        for i, t in enumerate(T):
            a, b, c = s.P[:, t[0]], s.P[:, t[1]], s.P[:, t[2]]; N = np.cross(b - a, c - a); ar = np.linalg.norm(N, axis=1); N = N / np.maximum(ar, 1e-12)[:, None]; q = np.concatenate([N, -(N * a).sum(1)[:, None]], 1); M = q[:, :, None] * q[:, None, :] * ar[:, None, None]
            for p in t:
                s.Q[p] += M
            for u, v in ((0, 1), (1, 2), (2, 0)):
                if (min(t[u], t[v]), max(t[u], t[v])) in s.rim:
                    x, y = s.P[:, t[u]], s.P[:, t[v]]; m = np.cross(y - x, N); l = np.linalg.norm(m, axis=1); m = m / np.maximum(l, 1e-12)[:, None]; q = np.concatenate([m, -(m * x).sum(1)[:, None]], 1); M = q[:, :, None] * q[:, None, :] * (4 * l * l)[:, None, None]; s.Q[t[u]] += M; s.Q[t[v]] += M
        A, B, C = UV[Tu[:, 0]], UV[Tu[:, 1]], UV[Tu[:, 2]]; d = (B[:, 0] - A[:, 0]) * (C[:, 1] - A[:, 1]) - (B[:, 1] - A[:, 1]) * (C[:, 0] - A[:, 0]); s.sign = {int(q): float(np.sign(np.median(d[pid[Tu[:, 0]] == q]))) for q in np.unique(pid)}
        s.ver = np.zeros(n, int); s.heap = []; s.n = int(s.live.sum()); s.h1 = np.concatenate([s.P, np.ones((K, n, 1))], 2)
        for p in np.flatnonzero(s.live):
            s.push(p)

    def round(s, p):
        o = set()
        for i in s.tri[p]:
            o.update(s.T[i])
        o.discard(p); return o

    def may(s, u, v, Nu):
        """may u be dropped onto v"""
        if not set(s.at[u]) <= set(s.at[v]):
            return None
        both = s.tri[u] & s.tri[v]
        if s.edge[u] and not ((min(u, v), max(u, v)) in s.rim):
            return None
        if len(s.at[u]) > 1:      # (a seam is thinned along the seam)
            if len({int(s.pid[s.Tu[i][0]]) for i in both}) < len(both) or (len(both) < 2 and not s.edge[u]):
                return None
        if len(Nu & s.round(v)) != len(both):
            return None
        worst = 1.
        for i in s.tri[u] - both:
            q = []
            for c in s.Tu[i]:
                if s.of[c] == u:
                    c = s.at[v][int(s.pid[c])]
                q.append(s.UV[c])
            a, b, c = q; d = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]); e = (b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2 + (c[0] - a[0]) ** 2 + (c[1] - a[1]) ** 2 + (c[0] - b[0]) ** 2 + (c[1] - b[1]) ** 2; g = s.sign[int(s.pid[s.Tu[i][0]])] * d / max(e, 1e-12)
            if g < .045:
                return None
            worst = min(worst, g)
        return worst

    def push(s, u):
        s.ver[u] += 1; Nu = s.round(u); best = None; uv = s.UV[next(iter(s.at[u].values()))]
        for v in Nu:
            g = s.may(u, v, Nu)
            if g is None:
                continue
            h = s.h1[:, v]; c = np.einsum('ka,kab,kb->', h, s.Q[u] + s.Q[v], h) / len(h); d = s.P[:, u] - s.P[:, v]; c += 2.5e-4 * (d * d).sum(1).max() ** 2 / 1e-2 + 1e-9 / g
            if best is None or c < best[0]:
                best = (c, v)
        if best:
            heapq.heappush(s.heap, (best[0], int(u), int(best[1]), int(s.ver[u])))

    def to(s, n):
        """thinned until n points are left; returns (triangles by point, by corner)"""
        while s.n > n and s.heap:
            c, u, v, ver = heapq.heappop(s.heap)
            if not s.live[u] or ver != s.ver[u] or not s.live[v]:
                continue
            Nu = s.round(u)
            if s.may(u, v, Nu) is None:
                s.push(u); continue
            both = s.tri[u] & s.tri[v]
            if s.edge[u]:
                for w in list(Nu):
                    e = (min(u, w), max(u, w))
                    if e in s.rim:
                        s.rim.discard(e)
                        if w != v:
                            s.rim.add((min(v, w), max(v, w)))
            for i in both:
                s.dead[i] = True
                for p in s.T[i]:
                    s.tri[p].discard(i)
            for i in list(s.tri[u]):
                for j in range(3):
                    if s.T[i][j] == u:
                        s.Tu[i][j] = s.at[v][int(s.pid[s.Tu[i][j]])]; s.T[i][j] = v
                s.tri[v].add(i)
            s.tri[u] = set(); s.live[u] = False; s.n -= 1; s.Q[v] += s.Q[u]
            for w in s.round(v) | {v}:
                if s.live[w]:
                    s.push(w)
        q = ~s.dead; return s.T[q].copy(), s.Tu[q].copy()


def ring(nt, m, uv, wide):
    """a closed band's grid cut open at two places, so that its pattern lies flat: (triangles by point, by corner, places, corner -> point, corner -> panel). uv (nt, m, 2), wide = once round"""
    h = nt // 2; of, UV, pid, T, Tu = [], [], [], [], []
    for p, (a, b) in enumerate(((0, h), (h, nt))):
        o = len(of); cols = np.arange(a, b + 1)
        for c in cols:
            for j in range(m):
                of.append((c % nt) * m + j); UV.append(uv[c % nt, j] + [wide if c == nt else 0, 0]); pid.append(p)
        w = len(cols); i = (np.arange(w - 1)[:, None] * m + np.arange(m - 1)[None]).ravel(); t = np.concatenate([np.stack([i, i + m, i + 1], 1), np.stack([i + 1, i + m, i + m + 1], 1)]) + o; Tu.append(t)
    of = np.array(of); Tu = np.concatenate(Tu); return of[Tu], Tu, np.array(UV), of, np.array(pid)
