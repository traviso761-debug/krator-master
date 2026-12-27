#!/usr/bin/env python3
"""WHAT IS THIS PIXEL: the faces behind points of a picture, by part and stuff, with the way each one faces.

    python3 godot/sanctum/tools/pixel.py <dump_tris dir> <view.json[:n]> x y [x2 y2 count] [--size=1280x720] [--deep=3] [--also=zone,zone]

The view is a shot batch's (zone, eye, at, fov: world coordinates; `:n` the n-th of a list). With a second point it walks a line from the one to
the other: a row of rays across a stripe says in a second whether the stripe is a shape, a stuff, or (when the faces are all one) a light.
--also looks through the doors into the neighbours. A place is given in the axes of the zone it is in.
Ask this BEFORE culprit.gd: the drum's faint bars cost forty minutes among the lamps, and were its own stepped edge, four pixels a step.
"""
import json
import math
import os
import sys

import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import coplanar as C  # noqa: E402
from who import meets  # noqa: E402


def main(a):
    opt = dict(q[2:].split("=", 1) for q in a if q.startswith("--"))
    a = [q for q in a if not q.startswith("--")]
    if len(a) < 4:
        sys.exit(__doc__)
    path, _, k = a[1].rpartition(":") if a[1].rsplit(":", 1)[-1].isdigit() else (a[1], "", "0")
    v = json.load(open(path, encoding="utf-8"))
    v = v[int(k)] if isinstance(v, list) else v
    w, h = (int(q) for q in opt.get("size", "1280x720").split("x"))
    x0, y0 = float(a[2]), float(a[3])
    x1, y1, n = (float(a[4]), float(a[5]), int(a[6])) if len(a) > 6 else (x0, y0, 1)
    frames = json.load(open(os.path.join(a[0], "frames.json"), encoding="utf-8"))
    zones = []
    for z in [v["zone"]] + [q for q in opt.get("also", "").split(",") if q]:
        fr = frames[z]
        tris, _u, who, names = C.load(a[0], z)
        zones.append((z, np.array(fr[:9]).reshape(3, 3).T, np.array(fr[9:]), tris, who, names))
    eye, at = np.array(v["eye"], float), np.array(v["at"], float)
    f = (at - eye) / np.linalg.norm(at - eye)
    r = np.cross(f, (0.0, 1.0, 0.0) if abs(f[1]) < 0.999 else (0.0, 0.0, -1.0))
    r /= np.linalg.norm(r)
    up = np.cross(r, f)
    t = math.tan(math.radians(v["fov"]) / 2)
    for i in range(n):
        q = i / max(1, n - 1)
        x, y = x0 + (x1 - x0) * q, y0 + (y1 - y0) * q
        d = f + r * ((x + 0.5) / w * 2 - 1) * t * w / h + up * (1 - (y + 0.5) / h * 2) * t
        d /= np.linalg.norm(d)
        hits = []
        for z, b, o, tris, who, names in zones:
            e1, d1 = b.T @ (eye - o), b.T @ d
            for m in sorted(meets(tris, e1, d1))[:int(opt.get("deep", 3))]:
                c = -np.cross(tris[m[1], 1] - tris[m[1], 0], tris[m[1], 2] - tris[m[1], 0])
                c /= max(np.linalg.norm(c), 1e-12)
                hits.append((m[0], "%.2f m %s %s%s (%.2f,%.2f,%.2f) facing (%.2f,%.2f,%.2f)" % (m[0], "front" if m[2] else "BACK", z + ": " if len(zones) > 1 else "", " ".join(names[who[m[1]]]), *(e1 + d1 * m[0]), *c)))
        print("(%4d,%4d) " % (x, y) + " | ".join(s for _, s in sorted(hits)[:int(opt.get("deep", 3))]))


if __name__ == "__main__":
    main(sys.argv[1:])
