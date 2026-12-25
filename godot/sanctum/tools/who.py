#!/usr/bin/env python3
"""What the magenta pieces of find_holes.gd's pictures are: the part, the stuff, the place, and which side of it one sees.

  python3 godot/sanctum/tools/who.py <finder's log> <its pictures> <dump_tris dir> [--top=3] [--only=room.0.n] [--near]

For every piece a ray goes from the eye (the finder prints it: "HOLE zone room i face eye x y z:") through the middle of the piece, against
the triangles dump_tris.gd wrote. It prints the first three faces the ray meets: how far, front or BACK, the part, its material key, and the
point in the zone's own axes, which is where to go and look in the builder. A second a picture. `--near` tries the other zones' triangles too.
Dump after the last edit: the pictures and the triangles must be of one draft.
"""
import json
import os
import re
import sys

import numpy as np
from PIL import Image

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import coplanar as C  # noqa: E402
from holes import pieces  # noqa: E402

FACES = {"n": (0, 0, -1), "s": (0, 0, 1), "e": (1, 0, 0), "w": (-1, 0, 0), "up": (0, 1, 0), "dn": (0, -1, 0)}


def looking(f):
    """the axes of a camera that looks along f, as find_holes.gd sets them"""
    f = np.array(f, float)
    up = np.array((0, 1, 0.0)) if abs(f[1]) < 0.5 else np.array((0, 0, -1.0))
    z = -f
    x = np.cross(up, z)
    x /= np.linalg.norm(x)
    return np.stack([x, np.cross(z, x), z], 1)


def meets(tris, o, d):
    """every triangle the ray o + t d goes through: (t, its number, True if one sees its front)"""
    e1, e2 = tris[:, 1] - tris[:, 0], tris[:, 2] - tris[:, 0]
    p = np.cross(d, e2)
    det = (e1 * p).sum(1)
    ok = np.abs(det) > 1e-12
    inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
    s = o - tris[:, 0]
    u = (s * p).sum(1) * inv
    q = np.cross(s, e1)
    v = (d * q).sum(1) * inv
    t = (e2 * q).sum(1) * inv
    hit = np.nonzero(ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0.02))[0]
    return [(t[j], j, float(np.dot(np.cross(e1[j], e2[j]), d)) > 0.0) for j in hit]


def main(a):
    opt = dict(q[2:].split("=", 1) if "=" in q else (q[2:], "1") for q in a if q.startswith("--"))
    log, pics, tris = [q for q in a if not q.startswith("--")][:3]
    top, only, near = int(opt.get("top", 3)), opt.get("only", ""), "near" in opt
    frames = {k: (np.array(v[:9]).reshape(3, 3).T, np.array(v[9:])) for k, v in json.load(open(os.path.join(tris, "frames.json"), encoding="utf-8")).items()}
    kept = {}
    seen = told = 0

    def zone(z):
        if z not in kept:
            t, _u, w, n = C.load(tris, z)
            kept[z] = (t, w, n)
        return kept[z]

    for m in re.finditer(r"HOLE (\S+) (\S+) (\d+) (\w+) eye (\S+) (\S+) (\S+):", open(log, encoding="utf-8", errors="replace").read()):
        name = "%s.%s.%s.png" % (m[2], m[3], m[4])
        path = os.path.join(pics, name)
        if only not in name or not os.path.exists(path):
            continue
        q = np.asarray(Image.open(path).convert("RGBA"))
        seen += 1
        mag = (q[..., 0] > 240) & (q[..., 1] < 12) & (q[..., 2] > 240)
        ps = sorted((p for p in pieces(mag) if p[0] >= 12), key=lambda p: -p[0])[:top]
        if not ps:
            continue
        print(name)
        told += 1
        eye = np.array([float(m[5]), float(m[6]), float(m[7])])
        cam = looking(FACES[m[4]])
        h, w = mag.shape
        for p in ps:
            ys, xs = np.nonzero(mag[p[2]:p[4] + 1, p[1]:p[3] + 1])
            k = np.argmin((xs - xs.mean()) ** 2 + (ys - ys.mean()) ** 2)      # (a point of the piece, nearest its middle)
            x, y = p[1] + xs[k] + 0.5, p[2] + ys[k] + 0.5
            ray = cam @ np.array([x / w * 2 - 1, -(y / h * 2 - 1), -1.0])
            ray = frames[m[1]][0] @ (ray / np.linalg.norm(ray))      # (the finder looks along the zone's own axes)
            found = []
            for z in (frames if near else [m[1]]):
                if not os.path.exists(os.path.join(tris, z + ".json")):
                    continue
                b, o0 = frames[z]
                t, who, names = zone(z)
                o, d = b.T @ (eye - o0), b.T @ ray
                found += [(q[0], q[2], names[who[q[1]]], o + d * q[0]) for q in meets(t, o, d)]
            found.sort(key=lambda q: q[0])
            print("  %6d points at (%d,%d): " % (p[0], x, y) + " | ".join(
                "%.2f m %s %s %s (%.2f,%.2f,%.2f)" % (q[0], "front" if q[1] else "BACK", q[2][0], q[2][1], *q[3]) for q in found[:3]))
    print("%d pictures of this log looked at, %d with magenta pieces%s" % (seen, told, "" if told else " (only find_holes.gd --backs paints them)"))


if __name__ == "__main__":
    main(sys.argv[1:])
