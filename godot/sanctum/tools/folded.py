#!/usr/bin/env python3
"""WHAT A FOLDED SHADOW LETS THROUGH. An area lamp's shadow (and a round lamp's, unless its shadow is a cube) is kept in a round map: the engine
folds the corners of every triangle into it and leaves all between them straight ("the fastest but least correct way", its own source says). A thing
that is small from where the lamp stands comes out right. A ceiling made of two triangles thirty metres long does not: it is not where it should
be in that map, and the light goes through it, through the storeys over it, and lies on some ceiling fifteen metres up with the shadows of windows in
it that nobody can account for.

    godot --headless --path godot --script res://sanctum/tools/dump_tris.gd -- --out=<dir>       (the triangles and the lamps; under a lane)
    python3 godot/sanctum/tools/folded.py <dir> [zone,zone] [--least=1.0] [--cut=0.3]

Every such lamp's map is drawn twice, as the engine draws it and as it is, and what lies in the light in the one and not in the other is told in
square metres: what is LIT THROUGH what, and what is DARK though nothing stands before it. --cut: the same with everything that throws a shadow cut
into pieces no longer than that share of their way from the lamp, which is the cure (sn_kit.gd, `fit`, does it at 0.3): see here what it would bring.
Exit 1 when a lamp lights more than --least square metres through something.
"""
import json
import os
import sys

import numpy as np

NP = 256      # the map, in cells a side
GAP = 0.35      # less than this behind the plane of something is its own skin, or a lining


def load(d, zone):
    """triangles, which surface each belongs to, (name, stuff) and whether it throws a shadow"""
    rows = json.load(open(os.path.join(d, zone + ".json"), encoding="utf-8"))
    raw = open(os.path.join(d, zone + ".bin"), "rb").read()
    tris, who, names, cast = [], [], [], []
    for r in rows:
        if r["name"].startswith(("P_far", "Folk")):
            continue
        o = r["off"]
        v = np.frombuffer(raw, np.float32, r["nv"] * 3, o).reshape(-1, 3).astype(np.float64)
        o += r["nv"] * 20
        ix = np.frombuffer(raw, np.int32, r["ni"], o) if r["ni"] else np.arange(r["nv"])
        o += r["ni"] * 4
        tf = np.frombuffer(raw, np.float32, r["nt"] * 12, o).reshape(-1, 4, 3).astype(np.float64)
        t = v[ix[: len(ix) // 3 * 3]].reshape(-1, 3, 3)
        if len(t) == 0:
            continue
        names.append("%s/%s" % (r["name"], r["key"] or r["mat"] or r["sh"]))
        cast.append(r.get("cast", True))
        for m in tf:
            tris.append(t @ m[:3] + m[3])
            who.append(np.full(len(t), len(names) - 1, np.int32))
    return np.concatenate(tris), np.concatenate(who), names, np.array(cast)


def box(xf, s):
    """a box that only throws a shadow, as twelve triangles wound as the engine winds them"""
    m = np.array(xf).reshape(4, 3)
    q = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]) * np.array(s)
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    out = []
    for a, b, c, d in f:
        for t in ((a, b, c), (a, c, d)):
            p = q[list(t)]
            if -np.cross(p[1] - p[0], p[2] - p[0]) @ p.mean(0) < 0:
                p = p[[0, 2, 1]]
            out.append(p @ m[:3] + m[3])
    return np.array(out)


def fold(p):
    far = np.linalg.norm(p, axis=-1)
    n = p / np.maximum(far, 1e-9)[..., None]
    return n[..., :2] / np.maximum(1 - n[..., 2], 1e-6)[..., None], far


def cut(P, who, share):
    """halved along the longest side until no side is longer than its share of the way from the lamp (at 0)"""
    done, tags = [], []
    while len(P):
        e = np.stack([np.linalg.norm(P[:, (k + 1) % 3] - P[:, k], axis=1) for k in range(3)], 1)
        k = e.argmax(1)
        i = np.arange(len(P))
        a, b, c = P[i, k], P[i, (k + 1) % 3], P[i, (k + 2) % 3]
        way = np.minimum(np.linalg.norm(P, axis=2).min(1), np.linalg.norm((a + b) * 0.5, axis=1))
        big = e.max(1) > np.maximum(way * share, 0.2)
        done.append(P[~big])
        tags.append(who[~big])
        a, b, c, w = a[big], b[big], c[big], who[big]
        m = (a + b) * 0.5
        P = np.concatenate([np.stack([a, m, c], 1), np.stack([m, b, c], 1)])
        who = np.concatenate([w, w])
    return np.concatenate(done), np.concatenate(tags)


def points(n):
    """an even net of places on a triangle, n to a side: their weights at its corners"""
    a, b = np.meshgrid(np.arange(n), np.arange(n), indexing="ij")
    out = []
    for shift, m in ((1 / 3, a + b < n), (2 / 3, a + b < n - 1)):      # (the triangles that stand up, and those between them)
        u, v = (a[m] + shift) / n, (b[m] + shift) / n
        out.append(np.stack([1 - u - v, u, v], 1))
    return np.concatenate(out)


def drawn(S, F, L, size):
    """the net of places each of these triangles needs to fill its cells: (weights, which triangles) by the handful"""
    e = np.linalg.norm(np.stack([F[:, 1] - F[:, 0], F[:, 2] - F[:, 0], F[:, 2] - F[:, 1]], 1), axis=2).max(1) * 0.5 * NP
    k = 2 ** np.ceil(np.log2(np.clip(e * 1.4, 1, size))).astype(int)
    for q in np.unique(k):
        w = points(int(q))
        s = np.nonzero(k == q)[0]
        step = max(1, 1_000_000 // len(w))
        for i in range(0, len(s), step):
            yield w, s[i:i + step]


def cells(f, ok):
    x, y = ((f[:, 0] + 1) * 0.5 * NP).astype(int), ((f[:, 1] + 1) * 0.5 * NP).astype(int)
    ok = ok & (x >= 0) & (x < NP) & (y >= 0) & (y < NP)
    return np.where(ok, y * NP + x, 0), ok


def lamp(l, T, W, cast, share):
    m = np.array(l["xf"]).reshape(4, 3)
    B = m[:3] / np.linalg.norm(m[:3], axis=1)[:, None]      # (rows: its own axes; it looks along -z)
    P = (T - m[3]) @ B.T
    R = float(l["reach"])
    near = np.sqrt((np.maximum(np.maximum(P.min(1), -P.max(1)), 0) ** 2).sum(1)) < R
    half = l["kind"] == "area"
    if half:
        near &= P[:, :, 2].min(1) < -0.01
    P, W, cast = P[near], W[near], cast[near]
    n = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0])
    see = (n * P[:, 0]).sum(1) > 0      # (its drawn side is towards the lamp: backs throw nothing)
    P, W, cast = P[see], W[see], cast[see]
    long = np.linalg.norm(np.stack([P[:, 1] - P[:, 0], P[:, 2] - P[:, 0], P[:, 2] - P[:, 1]], 1), axis=2).max(1)
    C, of = cut(P, np.arange(len(P)), 0.3)      # what is, in pieces small enough to be true however they are drawn; and which triangle each is of
    lit, dark = {}, 0.0
    for side in ([1.0] if half else [1.0, -1.0]):
        turn = np.array([1, 1, side])
        E = np.full(NP * NP, np.inf)      # how far the engine sees in each cell
        H = E.copy()      # and how far one sees
        I = np.full(NP * NP, -1)      # (what one sees there)
        S = (cut(P[cast], of[:cast.sum()], share)[0] if share else P[cast]) * turn
        S = S[S[:, :, 2].min(1) < 0]
        F, L = fold(S)
        for w, s in drawn(S, F, L, 512):
            f, dp = np.einsum("sj,tjc->tsc", w, F[s]).reshape(-1, 2), np.einsum("sj,tj->ts", w, L[s]).reshape(-1)
            c, ok = cells(f, (np.einsum("sj,tj->ts", w, S[s][:, :, 2]).reshape(-1) < 0) & (dp < R))
            np.minimum.at(E, c[ok], dp[ok])
        front = C[:, :, 2].min(1) * side < 0
        S, own = C[front] * turn, of[front]
        F, L = fold(S)
        flat = np.cross(S[:, 1] - S[:, 0], S[:, 2] - S[:, 0])
        area = 0.5 * np.linalg.norm(flat, axis=1)
        flat = flat / np.maximum(area * 2, 1e-12)[:, None]
        nets = list(drawn(S, F, L, 64))
        for w, s in nets:
            s = s[cast[own[s]]]
            X = np.einsum("sj,tjc->tsc", w, S[s]).reshape(-1, 3)
            f, dp = fold(X)
            c, ok = cells(f, (X[:, 2] < 0) & (dp < R))
            g = np.nonzero(ok)[0]
            g = g[np.argsort(-dp[g], kind="stable")]
            one = np.full(NP * NP, -1)
            one[c[g]] = g      # (the last to be put there is the nearest)
            at = np.nonzero(one >= 0)[0]
            at = at[dp[one[at]] < H[at]]
            H[at], I[at] = dp[one[at]], np.repeat(s, len(w))[one[at]]
        for w, s in nets:
            X = np.einsum("sj,tjc->tsc", w, S[s]).reshape(-1, 3)
            f, dp = fold(X)
            c, ok = cells(f, (X[:, 2] < 0) & (dp < R * 0.97))
            t, part = np.repeat(s, len(w)), np.repeat(area[s] / len(w), len(w))
            dark += part[ok & (dp < H[c] + 0.04) & (E[c] < dp - 0.4)].sum()
            g = np.nonzero(ok & (dp > H[c] + 0.1) & (E[c] > dp - 0.12))[0]
            b = I[c[g]]      # (and behind the plane of what stands there, not only further off on the same wide floor)
            keep = np.abs(((X[g] - S[b, 0]) * flat[b]).sum(1)) > GAP
            g, b = g[keep], b[keep]
            key = W[own[b]].astype(np.int64) * 1_000_000 + W[own[t[g]]]
            for u in np.unique(key):
                q = key == u
                was = lit.setdefault(int(u), [0.0, np.zeros(3), 0.0, 0.0])
                a = part[g[q]]
                was[0] += a.sum()
                was[1] = was[1] + (X[g[q]] * turn * a[:, None]).sum(0)
                was[2] = max(was[2], long[own[b[q]]].max())
                was[3] += (dp[g[q]] * a).sum()
    out = [(q[0], u // 1_000_000, u % 1_000_000, q[1] / q[0] @ B + m[3], q[2], q[3] / q[0]) for u, q in lit.items()]
    return sorted(out, reverse=True, key=lambda r: r[0]), dark


def main(a):
    if not a:
        sys.exit(__doc__)
    o = dict(x[2:].split("=") for x in a if x.startswith("--"))
    a = [x for x in a if not x.startswith("--")]
    least, share = float(o.get("least", 1.0)), float(o.get("cut", 0))
    all_lamps = json.load(open(os.path.join(a[0], "lamps.json"), encoding="utf-8"))
    bad = seen = 0
    for z in (a[1].split(",") if len(a) > 1 else sorted(all_lamps)):
        got = [l for l in all_lamps[z]["lamps"] if l["shadow"] and (l["kind"] == "area" or (l["kind"] == "omni" and not l["cube"]))]
        if not got:
            continue
        T, W, N, cast = load(a[0], z)
        boxes = [box(b["xf"], b["size"]) for b in all_lamps[z]["boxes"]]
        cast = cast[W]
        if boxes:
            T, W = np.concatenate([T] + boxes), np.concatenate([W, np.full(12 * len(boxes), len(N))])
            N, cast = N + ["a box for its shadow"], np.concatenate([cast, np.ones(12 * len(boxes), bool)])
        for l in got:
            seen += 1
            out, dark = lamp(l, T, W, cast, share)
            through = sum(r[0] for r in out)
            bad += through > least
            print("%s %s (%s, reach %.0f m, at %.1f, %.1f, %.1f): %.1f m2 lit through something, %.1f m2 dark for nothing" % (
                z, l["name"], l["kind"], l["reach"], *l["xf"][9:], through, dark))
            for r in out[:6]:
                if r[0] > least * 0.25:
                    print("   %7.1f m2 of %-36s through %-34s (its longest side %.1f m) about (%.1f, %.1f, %.1f), %.1f m off" % (
                        r[0], N[r[2]], N[r[1]], r[4], *r[3], r[5]))
    print("%d folded shadows, %d let light through" % (seen, bad))
    sys.exit(1 if bad else 0)


main(sys.argv[1:])
