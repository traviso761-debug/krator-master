#!/usr/bin/env python3
"""Two faces of different stuffs drawn in one plane, one over the other: they flicker, or tear like paper (z-fighting).

  godot --headless --path godot --script res://sanctum/tools/dump_tris.gd -- --out=<dir>       (through a lane, as every Godot run)
  python3 godot/sanctum/tools/coplanar.py <dir> [zone ...] [--gap=0.0015] [--min=0.02]
  python3 godot/sanctum/tools/coplanar.py <dir> --doors          (instead: every two zones that are seen together, one against the other)
      --plan=<another house's plan.gd>          whose `sees` rows, and `JOINTS` if it has any, say which two those are (the Sanctum's own unless told)

A triangle is put in a bucket by its plane (its normal, and how far that plane lies from the zone's middle). In each bucket the
triangles that face the same way and lie within `gap` metres are cut by one another; the area both cover is the fault, if they are
of different materials, or of one material that lies there twice with its figure in two places. Leaves, cloth cards, glass and light
shafts are left out. Prints one row a pair: the area in m2, the two parts with their materials, and where the largest overlap's middle
is in the zone's own axes, so that a camera can be put before it.
"""
import json
import os
import re
import sys

import numpy as np

SKIP = ("sn_leaf", "sn_beam", "sn_tint", "sn_mist", "sn_cloudsea", "sn_overcast", "sn_drape", "sn_robe", "sn_cloth", "sn_scan", "sn_view",
        "bn_leaf", "bn_spokes", "bn_flame", "bn_ray", "bn_rise", "bn_stain")


def load(d, zone):
    rows = json.load(open(os.path.join(d, zone + ".json"), encoding="utf-8"))
    raw = open(os.path.join(d, zone + ".bin"), "rb").read()
    tris, uvs, who, names = [], [], [], []
    for r in rows:
        if any(q in r["sh"] for q in SKIP) or r["name"].startswith(("P_far", "Folk")):
            continue
        o = r["off"]
        v = np.frombuffer(raw, np.float32, r["nv"] * 3, o).reshape(-1, 3).astype(np.float64)
        o += r["nv"] * 12
        uv = np.frombuffer(raw, np.float32, r["nv"] * 2, o).reshape(-1, 2).astype(np.float64)
        o += r["nv"] * 8
        ix = np.frombuffer(raw, np.int32, r["ni"], o) if r["ni"] else np.arange(r["nv"])
        o += r["ni"] * 4
        tf = np.frombuffer(raw, np.float32, r["nt"] * 12, o).reshape(-1, 4, 3).astype(np.float64)
        t = v[ix[: len(ix) // 3 * 3]].reshape(-1, 3, 3)
        tu = uv[ix[: len(ix) // 3 * 3]].reshape(-1, 3, 2)
        if len(t) == 0:
            continue
        names.append((r["name"], r["key"] or r["mat"] or r["sh"]))
        w = len(names) - 1
        for m in tf:
            tris.append(t @ m[:3] + m[3])
            uvs.append(tu)
            who.append(np.full(len(t), w, np.int32))
    return np.concatenate(tris), np.concatenate(uvs), np.concatenate(who), names


def uv_at(p, tri, uv):
    a, b, c = tri
    d = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    u = ((p[0] - a[0]) * (c[1] - a[1]) - (p[1] - a[1]) * (c[0] - a[0])) / d
    v = ((b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])) / d
    return uv[0] * (1 - u - v) + uv[1] * u + uv[2] * v


def shared(A, B):
    """what two triangles in one plane have in common, A cut by B's three edges: (its area, its middle)"""
    A = [(float(q[0]), float(q[1])) for q in A]
    B = [(float(q[0]), float(q[1])) for q in B]
    if (B[1][0] - B[0][0]) * (B[2][1] - B[0][1]) - (B[1][1] - B[0][1]) * (B[2][0] - B[0][0]) < 0:
        B.reverse()
    for i in range(3):
        a, b = B[i], B[(i + 1) % 3]
        ex, ey = b[0] - a[0], b[1] - a[1]
        s = [ex * (q[1] - a[1]) - ey * (q[0] - a[0]) for q in A]
        out = []
        for j in range(len(A)):
            j2 = (j + 1) % len(A)
            if s[j] >= 0:
                out.append(A[j])
            if (s[j] < 0) != (s[j2] < 0):
                t = s[j] / (s[j] - s[j2])
                out.append((A[j][0] + (A[j2][0] - A[j][0]) * t, A[j][1] + (A[j2][1] - A[j][1]) * t))
        A = out
        if len(A) < 3:
            return 0.0, None
    ar = cx = cy = 0.0
    x0, y0 = A[0]
    for j in range(1, len(A) - 1):
        k = (A[j][0] - x0) * (A[j + 1][1] - y0) - (A[j][1] - y0) * (A[j + 1][0] - x0)
        ar += k
        cx += k * (x0 + A[j][0] + A[j + 1][0])
        cy += k * (y0 + A[j][1] + A[j + 1][1])
    if abs(ar) < 1e-9:
        return 0.0, None
    return abs(ar) * 0.5, np.array([cx, cy]) / (3.0 * ar)


def seen_together(plan=None):
    """the pairs of zones that may both be drawn, off the plan (`sees` in sn_plan.gd; a house may also have `JOINTS`: rows [zone, other, ...])"""
    src = open(plan or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sn_plan.gd"), encoding="utf-8").read()
    sees = {m[1]: re.findall(r'"(\w+)"', m[2]) for m in re.finditer(r'^\t"(\w+)": \{[^\n]*?"sees": \[([^\]]*)\]', src, re.M)}
    joints = re.search(r'^const JOINTS := \[\n(.*?)^\]', src, re.M | re.S)
    for a, b in re.findall(r'^\t\["(\w+)", "(\w+)",', joints[1] if joints else "", re.M):
        if b not in sees.setdefault(a, []):
            sees[a].append(b)
    return sorted({tuple(sorted((a, b))) for a in sees for b in sees[a]} | {tuple(sorted((b, c))) for a in sees for b in sees[a] for c in sees[a] if b != c})


def beside(d, z, other):
    """what of two zones lies where both are: (triangles in z's axes, uvs, who, names, whose)"""
    fr = json.load(open(os.path.join(d, "frames.json"), encoding="utf-8"))
    A, B = load(d, z), load(d, other)
    (ma, oa), (mb, ob) = ((np.array(fr[q][:9]).reshape(3, 3).T, np.array(fr[q][9:])) for q in (z, other))
    tb = (B[0] @ mb.T + ob - oa) @ ma
    la, ha, lb, hb = A[0].min(axis=1), A[0].max(axis=1), tb.min(axis=1), tb.max(axis=1)
    lo, hi = np.maximum(la.min(axis=0), lb.min(axis=0)) - 0.05, np.minimum(ha.max(axis=0), hb.max(axis=0)) + 0.05
    ka, kb = np.all((la < hi) & (ha > lo), axis=1), np.all((lb < hi) & (hb > lo), axis=1)
    names = [("%s: %s" % (z, n), m) for n, m in A[3]] + [("%s: %s" % (other, n), m) for n, m in B[3]]
    return (np.concatenate([A[0][ka], tb[kb]]), np.concatenate([A[1][ka], B[1][kb]]), np.concatenate([A[2][ka], B[2][kb] + len(A[3])]), names, len(A[3]))


def zone(d, z, gap, least, other=None):
    if os.path.getsize(os.path.join(d, z + ".bin")) == 0:
        print("== %s: nothing drawn" % z)
        return
    border = 0
    if other:
        T, U, W, names, border = beside(d, z, other)
    else:
        T, U, W, names = load(d, z)
    # Godot's front faces are wound clockwise: the normal that faces the eye is (c-a) x (b-a)
    n = np.cross(T[:, 2] - T[:, 0], T[:, 1] - T[:, 0])
    ar = np.linalg.norm(n, axis=1)
    ok = ar > 2e-3                       # (0.001 m2: nothing smaller can be seen to flicker)
    T, U, W, n, ar = T[ok], U[ok], W[ok], n[ok], ar[ok]
    n /= ar[:, None]
    dist = np.einsum("ij,ij->i", n, T[:, 0])
    # buckets: the normal to about 1.5 degrees, the distance to a centimetre; a triangle near a bucket's edge goes into the next too
    qn = np.round(n * 40).astype(np.int64)
    key = (qn[:, 0] + 50) * 101 * 101 + (qn[:, 1] + 50) * 101 + qn[:, 2] + 50
    found = {}
    order = np.lexsort((dist, key))
    key, dist, T, U, W, n, ar = key[order], dist[order], T[order], U[order], W[order], n[order], ar[order]
    lo = T.min(axis=1)
    hi = T.max(axis=1)
    j0 = 0
    N = len(T)
    ends = np.searchsorted(key, key, side="right")
    for i in range(N):
        e = ends[i]
        j1 = i + 1 + np.searchsorted(dist[i + 1:e], dist[i] + gap, side="right")
        if j1 <= i + 1:
            continue
        s = slice(i + 1, j1)
        c = np.all(lo[s] < hi[i] - 1e-3 + (hi[i] - lo[i] < 4e-3) * 5e-3, axis=1) & np.all(hi[s] > lo[i] + 1e-3 - (hi[i] - lo[i] < 4e-3) * 5e-3, axis=1)
        if other:
            c &= (W[s] >= border) != (W[i] >= border)
        for j in np.nonzero(c)[0] + i + 1:
            same = names[W[i]][1] == names[W[j]][1]
            if n[i] @ n[j] < 0.9995:
                continue
            ax = int(np.argmax(np.abs(n[i])))
            uv = [q for q in range(3) if q != ax]
            a0 = np.maximum(lo[i][uv], lo[j][uv])
            a1 = np.minimum(hi[i][uv], hi[j][uv])
            if np.any(a1 - a0 < 2e-3):
                continue
            area, c2 = shared(T[i][:, uv], T[j][:, uv])
            area /= abs(n[i][ax])
            if area < 2e-4:
                continue
            # (planes through one axis are all as far from it: measured where the two meet, not at the zone's middle)
            if abs((dist[i] - n[i][uv] @ c2) / n[i][ax] - (dist[j] - n[j][uv] @ c2) / n[j][ax]) > gap / abs(n[i][ax]):
                continue
            if same and np.abs(uv_at(c2, T[i][:, uv], U[i]) - uv_at(c2, T[j][:, uv], U[j])).max() < 0.02:
                continue          # (one stuff laid twice over itself, figure upon figure: draws alike)
            mid = np.zeros(3)
            mid[uv] = c2
            mid[ax] = (dist[i] - n[i][uv] @ c2) / n[i][ax]
            pair = tuple(sorted((W[i], W[j])))
            f = found.setdefault(pair, [0.0, np.zeros(3), 0, 0.0, None, None])
            f[0] += area
            f[1] += mid * area
            f[2] += 1
            if area > f[3]:
                f[3], f[4], f[5] = area, mid, n[i]
    out = sorted(((f[0], p, f) for p, f in found.items()), key=lambda q: -q[0])
    print("== %s: %d triangles, %d pairs of stuffs share a plane" % (z + (" against " + other if other else ""), N, len([1 for a, _, _ in out if a >= least])))
    for area, p, f in out:
        if area < least:
            continue
        a, b = names[p[0]], names[p[1]]
        print("  %8.3f m2 %4d  %s [%s]  /  %s [%s]   largest %.3f at (%.2f, %.2f, %.2f) facing (%.2f, %.2f, %.2f)" % (
            (area, f[2], a[0], a[1], b[0], b[1], f[3]) + tuple(f[4]) + tuple(f[5])))


def main():
    a = [q for q in sys.argv[1:] if not q.startswith("--")]
    o = dict((q[2:].split("=") + ["1"])[:2] for q in sys.argv[1:] if q.startswith("--"))
    d = a[0]
    if "doors" in o:
        for x, y in seen_together(o.get("plan")):
            if not all(os.path.exists(os.path.join(d, q + ".bin")) for q in (x, y)):
                print("== %s against %s: not in this dump" % (x, y))
            elif not a[1:] or x in a[1:] or y in a[1:]:
                zone(d, x, float(o.get("gap", 0.0015)), float(o.get("min", 0.02)), y)
        return
    zs = a[1:] or sorted(f[:-4] for f in os.listdir(d) if f.endswith(".bin"))
    for z in zs:
        zone(d, z, float(o.get("gap", 0.0015)), float(o.get("min", 0.02)))


if __name__ == "__main__":
    main()
