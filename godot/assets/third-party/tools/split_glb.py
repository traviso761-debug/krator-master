"""Split one GLB holding a pack's every piece as a root node (Loafbrr's WoodenDockSet.glb) into one glTF per piece:
the root's subtree, the meshes, accessors, materials it uses and only their bytes, the root moved to the origin (its
rotation and scale kept). Images and textures are dropped: the pieces are retextured from the library at load
(krator/kthirdparty.gd); each material keeps its name and base colour.

    python -I split_glb.py <pack.glb> <dst-dir> [--only A,B,...] [--index index.json]

Run with python -I: the GLB is untrusted data. Writes <dst>/<Root>.gltf and <Root>.bin (a name's "." becomes "_");
with --index, each piece's bounds (min, max in metres, the piece's own frame) to that file.
"""
import json
import os
import struct
import sys

COMP = {5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4, 5126: 4}
NCOMP = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def load_glb(path):
    b = open(path, "rb").read()
    if b[:4] != b"glTF":
        raise SystemExit("not a GLB")
    off, j, binc = 12, None, b""
    while off < len(b):
        ln, kind = struct.unpack("<II", b[off:off + 8])
        chunk = b[off + 8:off + 8 + ln]
        if kind == 0x4E4F534A:
            j = json.loads(chunk)
        elif kind == 0x004E4942:
            binc = chunk
        off += 8 + ln
    return j, binc


def qrot(q, v):
    x, y, z, w = q
    vx, vy, vz = v
    tx, ty, tz = 2 * (y * vz - z * vy), 2 * (z * vx - x * vz), 2 * (x * vy - y * vx)
    return (vx + w * tx + (y * tz - z * ty), vy + w * ty + (z * tx - x * tz), vz + w * tz + (x * ty - y * tx))


def qmul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz)


def split(j, binc, root, dst):
    nodes, node_map = [], {}

    def walk(i):
        node_map[i] = len(nodes)
        nodes.append(dict(j["nodes"][i]))
        for c in j["nodes"][i].get("children", []):
            walk(c)
    walk(root)
    mesh_map, acc_map, mat_map = {}, {}, {}
    out_buf = bytearray()
    views, accs, meshes, mats = [], [], [], []

    def take_acc(ai):
        if ai in acc_map:
            return acc_map[ai]
        a = dict(j["accessors"][ai])
        bv = j["bufferViews"][a["bufferView"]]
        size = COMP[a["componentType"]] * NCOMP[a["type"]]
        stride = bv.get("byteStride", size)
        start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        data = bytearray()
        for k in range(a["count"]):
            data += binc[start + k * stride:start + k * stride + size]
        while len(out_buf) % 4:
            out_buf.append(0)
        v = {"buffer": 0, "byteOffset": len(out_buf), "byteLength": len(data)}
        if "target" in bv:
            v["target"] = bv["target"]
        out_buf.extend(data)
        views.append(v)
        a["bufferView"], a["byteOffset"] = len(views) - 1, 0
        accs.append(a)
        acc_map[ai] = len(accs) - 1
        return acc_map[ai]

    def take_mat(mi):
        if mi not in mat_map:
            m = dict(j["materials"][mi])
            pbr = dict(m.get("pbrMetallicRoughness", {}))
            for k in ("baseColorTexture", "metallicRoughnessTexture"):
                pbr.pop(k, None)
            m["pbrMetallicRoughness"] = pbr
            for k in ("normalTexture", "occlusionTexture", "emissiveTexture"):
                m.pop(k, None)
            mats.append(m)
            mat_map[mi] = len(mats) - 1
        return mat_map[mi]

    for n in nodes:
        if "children" in n:
            n["children"] = [node_map[c] for c in n["children"]]
        for k in ("skin", "camera"):
            n.pop(k, None)
        if "mesh" in n:
            mi = n["mesh"]
            if mi not in mesh_map:
                m = dict(j["meshes"][mi])
                prims = []
                for p in m["primitives"]:
                    p = dict(p)
                    p["attributes"] = {k: take_acc(v) for k, v in p["attributes"].items()}
                    if "indices" in p:
                        p["indices"] = take_acc(p["indices"])
                    if "material" in p:
                        p["material"] = take_mat(p["material"])
                    p.pop("targets", None)
                    prims.append(p)
                m["primitives"] = prims
                m.pop("weights", None)
                meshes.append(m)
                mesh_map[mi] = len(meshes) - 1
            n["mesh"] = mesh_map[mi]
    nodes[0].pop("translation", None)
    if "matrix" in nodes[0]:
        mx = list(nodes[0]["matrix"])
        mx[12] = mx[13] = mx[14] = 0.0
        nodes[0]["matrix"] = mx
    name = j["nodes"][root]["name"].replace(".", "_")
    g = {"asset": {"version": "2.0", "generator": "krator split_glb.py"}, "scene": 0,
         "scenes": [{"nodes": [0]}], "nodes": nodes, "meshes": meshes, "materials": mats,
         "accessors": accs, "bufferViews": views,
         "buffers": [{"uri": name + ".bin", "byteLength": len(out_buf)}]}
    with open(os.path.join(dst, name + ".gltf"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(g, f, indent=1)
    with open(os.path.join(dst, name + ".bin"), "wb") as f:
        f.write(out_buf)
    return name, bounds(g, accs)


def bounds(g, accs):
    lo, hi = [1e9] * 3, [-1e9] * 3

    def node_xf(n, q, s, t):
        nq = tuple(n.get("rotation", (0, 0, 0, 1)))
        ns = n.get("scale", (1, 1, 1))
        nt = n.get("translation", (0, 0, 0))
        rt = qrot(q, (nt[0] * s[0], nt[1] * s[1], nt[2] * s[2]))
        return qmul(q, nq), (s[0] * ns[0], s[1] * ns[1], s[2] * ns[2]), (t[0] + rt[0], t[1] + rt[1], t[2] + rt[2])

    def visit(i, q, s, t):
        n = g["nodes"][i]
        q, s, t = node_xf(n, q, s, t)
        if "mesh" in n:
            for p in g["meshes"][n["mesh"]]["primitives"]:
                a = accs[p["attributes"]["POSITION"]]
                for cx in (a["min"][0], a["max"][0]):
                    for cy in (a["min"][1], a["max"][1]):
                        for cz in (a["min"][2], a["max"][2]):
                            r = qrot(q, (cx * s[0], cy * s[1], cz * s[2]))
                            p3 = (r[0] + t[0], r[1] + t[1], r[2] + t[2])
                            for k in range(3):
                                lo[k], hi[k] = min(lo[k], p3[k]), max(hi[k], p3[k])
        for c in n.get("children", []):
            visit(c, q, s, t)
    visit(0, (0, 0, 0, 1), (1, 1, 1), (0, 0, 0))
    return {"min": [round(v, 3) for v in lo], "max": [round(v, 3) for v in hi]}


def main():
    src, dst = sys.argv[1], sys.argv[2]
    only = set(sys.argv[sys.argv.index("--only") + 1].split(",")) if "--only" in sys.argv else None
    os.makedirs(dst, exist_ok=True)
    j, binc = load_glb(src)
    index = {}
    for r in j["scenes"][j.get("scene", 0)]["nodes"]:
        if only is None or j["nodes"][r]["name"] in only:
            name, bb = split(j, binc, r, dst)
            index[name] = bb
    if "--index" in sys.argv:
        with open(sys.argv[sys.argv.index("--index") + 1], "w", encoding="utf-8", newline="\n") as f:
            json.dump(index, f, indent=1, sort_keys=True)
    print(len(index), "pieces")


if __name__ == "__main__":
    main()
