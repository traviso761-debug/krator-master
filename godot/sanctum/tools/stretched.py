#!/usr/bin/env python3
"""Faces on which a scan is drawn out: its picture runs much faster one way than the other, and stone turns into a bar code.

  python3 godot/sanctum/tools/stretched.py <dump_tris dir> [zone ...] [--ratio=3] [--min=0.05] [--scale=2.5]      (no zone: all of them)

For every triangle dump_tris.gd wrote: how many metres of UV go by for a metre of stone, along the direction in which that is most and the
one in which it is least ("DRAWN OUT": the two differ; "in scale": alike, and both far from 1). Every material here lays its scan by UV in metres, so both should be 1. A row a part and stuff: the area drawn out
by more than `ratio`, or laid `scale` times too large or too small, the two numbers of its largest face, and where that face is in the
zone's own axes. Glows, glass, leaves and what has a picture of its own are left out.
"""
import os
import sys

import numpy as np

sys.dont_write_bytecode = True
import coplanar as C  # noqa: E402

SKIP = ("g.", "l.", "glass", "water", "tube", "line.", "clk", "sheet", "plaque", "sign", "robe", "leaf", "w.", "beam", "mir", "dam", "rug", "gr.", "port.",
        "onyx", "ony.", "alab.", "day.", "shade.", "mat_")       # (backlit stones with a relief of their own; models from elsewhere)


def main(a):
    opt = dict(q[2:].split("=", 1) for q in a if q.startswith("--"))
    a = [q for q in a if not q.startswith("--")]
    ratio, least, scale = float(opt.get("ratio", 3)), float(opt.get("min", 0.05)), float(opt.get("scale", 2.5))
    zones = a[1:] or sorted(f[:-5] for f in os.listdir(a[0]) if f.endswith(".json") and f != "frames.json")
    if not zones:
        sys.exit("no zone of a dump in " + a[0])       # (a check that looks at nothing must not pass)
    for z in zones:
        t, uv, who, names = C.load(a[0], z)
        e = np.stack([t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]], 1)
        f = np.stack([uv[:, 1] - uv[:, 0], uv[:, 2] - uv[:, 0]], 1)
        n = np.cross(e[:, 0], e[:, 1])
        area = np.linalg.norm(n, axis=1) * 0.5
        ok = area > 1e-7
        # the triangle's edges in its own plane, then the 2 x 2 that takes a step on the stone to a step on the scan
        x = e[:, 0] / np.maximum(np.linalg.norm(e[:, 0], axis=1), 1e-12)[:, None]
        y = np.cross(n / np.maximum(area * 2, 1e-12)[:, None], x)
        p = np.stack([np.stack([(e[:, i] * x).sum(1), (e[:, i] * y).sum(1)], 1) for i in (0, 1)], 1)
        det = p[:, 0, 0] * p[:, 1, 1] - p[:, 0, 1] * p[:, 1, 0]
        ok &= np.abs(det) > 1e-9
        inv = np.zeros_like(p)
        d = np.where(ok, det, 1.0)
        inv[:, 0, 0], inv[:, 0, 1], inv[:, 1, 0], inv[:, 1, 1] = p[:, 1, 1] / d, -p[:, 0, 1] / d, -p[:, 1, 0] / d, p[:, 0, 0] / d
        j = np.einsum("nij,njk->nik", inv, f)
        s = np.linalg.svd(np.where(ok[:, None, None], j, 0.0), compute_uv=False)
        bad = ok & ((s[:, 0] > ratio * np.maximum(s[:, 1], 1e-6)) | (s[:, 0] > scale) | (s[:, 0] < 1.0 / scale))
        rows = {}
        for i in np.nonzero(bad)[0]:
            nm = names[who[i]]
            if not str(nm[1]).startswith(SKIP) and nm[1]:
                rows.setdefault(nm, []).append(i)
        out = []
        for nm, q in rows.items():
            tot = area[q].sum()
            if tot >= least:
                b = max(q, key=lambda i: area[i])
                out.append((tot, nm, s[b], t[b].mean(0)))
        out.sort(key=lambda r: -r[0])
        print("%s: %d of %d faces' stuffs" % (z, len(out), len(set(who.tolist()))))
        for tot, nm, sv, c in out:
            print("  %8.2f m2  %-34s %s %.2f by %.2f at (%.2f, %.2f, %.2f)" % (tot, "%s [%s]" % nm, "DRAWN OUT" if sv[0] > ratio * max(sv[1], 1e-6) else "in scale ", sv[0], sv[1], *c))


if __name__ == "__main__":
    main(sys.argv[1:])
