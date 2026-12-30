#!/usr/bin/env python3
"""The Shadow Abbot's head as his tailor made it (godot/tools/godot_native_garments/black_ninth_native.py, `abbot_head`), taken off him and laid out in pieces,
so that what stands by his bed and what the nine in the white room have on is the thing he wears and not a likeness of it.

    cd godot/black_ninth/tools && python3 take_abbot.py [../../data/characters/pieces/mpfb_male/bdt_m_bf11_abbot_mask.glb]

Writes ../tex/abbot/head.bin.gz (read by bn_sculpt.gd, `shells`): mask, wrap (the nine turns and the crown), cowl, pin; the foot of his neck at the origin, he looks to +z,
metres; with each corner's tangent, and the tailor's own atlas beside it, byte for byte: a.jpg, o.jpg (occlusion, roughness, metal), n.jpg. Run it again when he has been to
the tailor. Needs numpy."""
import gzip
import json
import os
import struct
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "..", "data", "characters", "pieces", "mpfb_male", "bdt_m_bf11_abbot_mask.glb")
OUT = os.path.join(HERE, "..", "tex", "abbot")
NECK = np.array([0.0, 1.500, 0.055])      # the foot of the neck, in the figure's own measure
KIND = {5120: "i1", 5121: "u1", 5122: "<i2", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
WIDE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def glb(path):
    with open(path, "rb") as f:
        b = f.read()
    if b[:4] != b"glTF":
        sys.exit("no figure in %s (a pointer of Git LFS?)" % path)
    n = struct.unpack("<I", b[12:16])[0]
    return json.loads(b[20:20 + n]), b[28 + n:]


def accessor(j, raw, i):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    d = np.dtype(KIND[a["componentType"]])
    w = d.itemsize * WIDE[a["type"]]
    st = v.get("byteStride", 0) or w
    at = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    r = np.frombuffer(raw, "u1", offset=at, count=st * (a["count"] - 1) + w)
    v = np.lib.stride_tricks.as_strided(r, (a["count"], w), (st, 1)).copy().view(d).reshape(a["count"], WIDE[a["type"]])
    return v.astype("<f4") / np.iinfo(d).max if a.get("normalized") else v


def pieces(P, T):
    """what hangs together, corners in one place taken for one: [the numbers of its triangles]"""
    _, w = np.unique(np.round(P / 2e-5).astype(np.int64), axis=0, return_inverse=True)
    w = w.ravel()
    up = np.arange(w.max() + 1)

    def top(x):
        while up[x] != x:
            up[x] = up[up[x]]
            x = up[x]
        return x
    for t in T:
        a, b, c = (top(w[x]) for x in t)
        up[b] = a
        up[top(c)] = a
    r = np.array([top(w[x]) for x in T[:, 0]])
    return [np.nonzero(r == q)[0] for q in np.unique(r)]


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else SRC
    j, raw = glb(src)
    q = j["meshes"][0]["primitives"][0]
    at = q["attributes"]
    P, N, G, U = (accessor(j, raw, at[k]).astype("<f4") for k in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0"))
    T = accessor(j, raw, q["indices"]).reshape(-1, 3).astype(np.int64)
    P = P - NECK
    by = {"mask": [], "wrap": [], "cowl": [], "pin": []}
    for t in pieces(P, T):
        c = P[np.unique(T[t])]
        lo, hi, mid = c.min(0), c.max(0), c.mean(0)
        size = hi - lo
        if size[0] > 0.40:
            k = "pin"                       # run through from ear to ear, and out on both sides
        elif lo[2] > 0.0 and (size[1] > 0.28 or size.max() < 0.16):
            k = "mask"                      # the face, its lining, and what is let into it
        elif lo[1] < 0.02 or (len(t) < 300 and size[1] < 0.09):
            k = "cowl"
        else:
            k = "wrap"
        by[k].append(t)
        print("%-5s %6d triangles  %s .. %s" % (k, len(t), np.round(lo, 3), np.round(hi, 3)))
    head, blob = {"shells": []}, b""
    for k, ts in by.items():
        t = T[np.concatenate(ts)]
        ids, new = np.unique(t, return_inverse=True)
        # (the kit winds its faces the other way about: clockwise as one sees them)
        new = new.reshape(-1, 3)
        a, b, c = (P[ids][new[:, m]] for m in range(3))
        n = N[ids][new].mean(1)
        turn = np.einsum("ij,ij->i", np.cross(b - a, c - a), n) > 0
        new[turn] = new[turn][:, [0, 2, 1]]
        head["shells"].append([k, len(ids), len(new), 1])
        blob += P[ids].astype("<f4").tobytes() + N[ids].tobytes() + U[ids].tobytes() + new.astype("<i4").tobytes() + G[ids].tobytes()
        print("%-5s %6d corners %6d triangles" % (k, len(ids), len(new)))
    h = json.dumps(head).encode("ascii") + b"\n"
    h = h[:-1] + b" " * (-len(h) % 4) + b"\n"
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "head.bin.gz"), "wb") as f:
        f.write(gzip.compress(h + blob, 9, mtime=0))
    for im in j["images"]:
        v = j["bufferViews"][im["bufferView"]]
        o = v.get("byteOffset", 0)
        nm = {"albedo": "a", "orm": "o", "normal": "n"}[im["name"].rsplit("_", 1)[1]]
        with open(os.path.join(OUT, nm + ".jpg"), "wb") as f:
            f.write(raw[o:o + v["byteLength"]])
    print("written:", ", ".join("%s %d kB" % (f, os.path.getsize(os.path.join(OUT, f)) // 1024) for f in sorted(os.listdir(OUT)) if not f.endswith(".import")))


if __name__ == "__main__":
    main()
