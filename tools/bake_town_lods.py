#!/usr/bin/env python3
"""Offline settlement horizon-LOD baker for Greater Xanadu (`godot/data/xanadu-lods/`).

Resolves all 32 mounted Lake Erehwon settlements in their exact local mount frames via headless Godot
(`res://tests/export/xs_dump_lod_lots.gd`), extracts true linear-RGB albedo exterior structural silhouettes
from `godot/data/xanadu-lake/kits/*.glb` (plus hillside stone plinth skirts, arterial road ribbons, and custom
procedural hero landmarks), and writes 1 single-primitive vertex-colored `.glb` per settlement + `manifest.json`.
"""
import argparse
import io
import json
import math
import os
import struct
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
KIT_DIR = ROOT / "godot" / "data" / "xanadu-lake" / "kits"
TEX_DIRS = [
    ROOT / "kits" / "xanadu" / "tex",
    ROOT / "core" / "materials",
]
OUT_DIR = ROOT / "godot" / "data" / "xanadu-lods"
GODOT_CONSOLE = Path(r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe")

CT = {5126: ("<f4", 4), 5125: ("<u4", 4), 5123: ("<u2", 2), 5121: ("u1", 1)}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def srgb_to_linear(rgb: np.ndarray) -> np.ndarray:
    c = np.clip(rgb, 0.0, 1.0)
    return np.where(c <= 0.04045, c / 12.92, np.power((c + 0.055) / 1.055, 2.4))


def mean_image_linear_rgb(raw_bytes: bytes) -> np.ndarray:
    try:
        im = Image.open(io.BytesIO(raw_bytes)).convert("RGB").resize((32, 32), Image.Resampling.BILINEAR)
        arr = np.asarray(im, dtype=np.float32) / 255.0
        return srgb_to_linear(arr).mean(axis=(0, 1))
    except Exception:
        return np.array([0.65, 0.62, 0.56], dtype=np.float32)


def load_mural_colors() -> dict[str, np.ndarray]:
    out: dict[str, np.ndarray] = {}
    tdir = ROOT / "kits" / "xanadu" / "tex"
    if tdir.is_dir():
        for p in tdir.glob("xatM_*.webp"):
            if not p.name.endswith(("_n.webp", "_r.webp")):
                out[p.stem] = mean_image_linear_rgb(p.read_bytes())
    return out


class KitLibrary:
    def __init__(self, kit_id: str):
        self.kit_id = kit_id
        glb_p = KIT_DIR / f"{kit_id}.glb"
        meta_p = KIT_DIR / f"{kit_id}.glb.json"
        if not glb_p.is_file() or not meta_p.is_file():
            self.ok = False
            return
        self.ok = True
        self.meta = json.loads(meta_p.read_text(encoding="utf-8"))
        data = glb_p.read_bytes()
        jl = struct.unpack_from("<I", data, 12)[0]
        self.G = json.loads(data[20 : 20 + jl])
        self.BIN = data[20 + jl + 8 :]
        self.nodes_by_name = {n.get("name", ""): i for i, n in enumerate(self.G.get("nodes", []))}
        self.img_rgb: dict[int, np.ndarray] = {}
        self.mat_rgb: dict[int, np.ndarray] = {}
        self.proto_cache: dict[str, tuple[np.ndarray, np.ndarray, np.ndarray]] = {}

    def _image_rgb(self, img_idx: int) -> np.ndarray:
        if img_idx in self.img_rgb:
            return self.img_rgb[img_idx]
        img = self.G["images"][img_idx]
        rgb = np.array([0.75, 0.72, 0.68], dtype=np.float32)
        if "bufferView" in img:
            bv = self.G["bufferViews"][img["bufferView"]]
            off = bv.get("byteOffset", 0)
            rgb = mean_image_linear_rgb(self.BIN[off : off + bv["byteLength"]])
        elif "uri" in img:
            uri_p = KIT_DIR / img["uri"]
            if uri_p.is_file():
                rgb = mean_image_linear_rgb(uri_p.read_bytes())
        self.img_rgb[img_idx] = rgb
        return rgb

    def _material_rgb(self, mat_idx: int | None) -> tuple[np.ndarray, bool]:
        if mat_idx is None or mat_idx < 0 or mat_idx >= len(self.G.get("materials", [])):
            return np.array([0.62, 0.58, 0.52], dtype=np.float32), False
        m = self.G["materials"][mat_idx]
        mname = m.get("name", "").lower()
        is_glass = ("glass" in mname) or ("win" in mname and "clear" in mname) or m.get("alphaMode") == "BLEND"
        if mat_idx in self.mat_rgb:
            return self.mat_rgb[mat_idx], is_glass
        pbr = m.get("pbrMetallicRoughness", {})
        bcf = np.array(pbr.get("baseColorFactor", [1.0, 1.0, 1.0, 1.0])[:3], dtype=np.float32)
        tex = pbr.get("baseColorTexture")
        if tex and "index" in tex:
            t_obj = self.G["textures"][tex["index"]]
            src = t_obj.get("source")
            if src is None and "extensions" in t_obj:
                src = t_obj["extensions"].get("EXT_texture_webp", {}).get("source")
            if src is not None:
                bcf = bcf * self._image_rgb(src)
        self.mat_rgb[mat_idx] = np.clip(bcf, 0.02, 1.0)
        return self.mat_rgb[mat_idx], is_glass

    def _acc(self, idx: int) -> np.ndarray:
        a = self.G["accessors"][idx]
        bv = self.G["bufferViews"][a["bufferView"]]
        t, sz = CT[a["componentType"]]
        n = NC[a["type"]]
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = bv.get("byteStride", 0) or (sz * n)
        raw = self.BIN[off : off + stride * (a["count"] - 1) + sz * n]
        cols = [
            np.ndarray((a["count"],), dtype=np.dtype(t), buffer=raw, offset=c * sz, strides=(stride,))
            for c in range(n)
        ]
        arr = np.stack(cols, axis=1)
        if a.get("normalized"):
            if a["componentType"] == 5121:
                arr = arr.astype(np.float32) / 255.0
            elif a["componentType"] == 5123:
                arr = arr.astype(np.float32) / 65535.0
        return arr

    def _node_mat(self, node: dict) -> np.ndarray:
        if "matrix" in node:
            return np.array(node["matrix"], dtype=np.float32).reshape(4, 4).T
        m = np.eye(4, dtype=np.float32)
        x, y, z, w = node.get("rotation", [0.0, 0.0, 0.0, 1.0])
        R = np.array(
            [
                [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
            ],
            dtype=np.float32,
        )
        m[:3, :3] = R * np.array(node.get("scale", [1.0, 1.0, 1.0]), dtype=np.float32)
        m[:3, 3] = np.array(node.get("translation", [0.0, 0.0, 0.0]), dtype=np.float32)
        return m

    def get_lod_proto(self, key: str, v: int) -> tuple[np.ndarray, np.ndarray, np.ndarray] | None:
        if not self.ok:
            return None
        protos = self.meta.get("prototypes", {})
        pk = f"{key}#{v}"
        if pk not in protos:
            pk = f"{key}#0"
        if pk not in protos and "~" in key:
            base = key.split("~")[0]
            pk = f"{base}#{v}" if f"{base}#{v}" in protos else f"{base}#0"
        if pk not in protos:
            return None
        if pk in self.proto_cache:
            return self.proto_cache[pk]

        pmeta = protos[pk]
        nname = pmeta.get("node", "")
        if nname not in self.nodes_by_name:
            return None
        surf_metas = {s.get("surface", -1): s for s in pmeta.get("surfaces", [])}

        tris_pos = []
        tris_nrm = []
        tris_col = []

        def walk(ni: int, parent_m: np.ndarray, surf_counter: list[int]) -> None:
            node = self.G["nodes"][ni]
            m = parent_m @ self._node_mat(node)
            if "mesh" in node:
                for p in self.G["meshes"][node["mesh"]].get("primitives", []):
                    si = surf_counter[0]
                    surf_counter[0] += 1
                    smeta = surf_metas.get(si, {})
                    if smeta.get("glass") or smeta.get("nonStructural"):
                        continue
                    m_rgb, is_glass = self._material_rgb(p.get("material"))
                    if is_glass:
                        continue
                    attrs = p.get("attributes", {})
                    if "POSITION" not in attrs:
                        continue
                    V = self._acc(attrs["POSITION"]).astype(np.float32)
                    V = (np.c_[V, np.ones(len(V), dtype=np.float32)] @ m.T)[:, :3]
                    # Skip the showcase-only lighthouse 140 m beam cones (multikit_city.gd skips them in world scenes
                    # too): baked solid, a beam stood as a tall grey slab over the lake until the town itself mounted
                    if key.startswith("xa_lighthouse") and len(V) and float((V.max(axis=0) - V.min(axis=0)).max()) > 80.0:
                        continue
                    if "COLOR_0" in attrs:
                        C = self._acc(attrs["COLOR_0"]).astype(np.float32)[:, :3] * m_rgb[None, :]
                    else:
                        C = np.broadcast_to(m_rgb[None, :], (len(V), 3)).copy()
                    if "indices" in p:
                        I = self._acc(p["indices"])[:, 0].astype(np.int64)
                    else:
                        I = np.arange(len(V), dtype=np.int64)
                    nt = len(I) // 3
                    if nt == 0:
                        continue
                    I = I[: nt * 3].reshape(nt, 3)
                    T = V[I]  # (nt, 3, 3)
                    TC = C[I].mean(axis=1)  # (nt, 3)
                    e1 = T[:, 1] - T[:, 0]
                    e2 = T[:, 2] - T[:, 0]
                    cr = np.cross(e1, e2)
                    areas = 0.5 * np.linalg.norm(cr, axis=1)
                    valid = areas > 0.08
                    if not np.any(valid):
                        continue
                    T = T[valid]
                    TC = TC[valid]
                    cr = cr[valid]
                    areas = areas[valid]
                    N = cr / np.maximum(np.linalg.norm(cr, axis=1, keepdims=True), 1e-6)
                    tris_pos.append(T)
                    tris_nrm.append(N)
                    tris_col.append(np.c_[TC, areas])
            for ch in node.get("children", []):
                walk(ch, m, surf_counter)

        walk(self.nodes_by_name[nname], np.eye(4, dtype=np.float32), [0])
        if not tris_pos:
            return None

        T_all = np.concatenate(tris_pos, axis=0)
        N_all = np.concatenate(tris_nrm, axis=0)
        CA_all = np.concatenate(tris_col, axis=0)
        C_all = CA_all[:, :3]
        A_all = CA_all[:, 3]

        # Filter out downward ceiling soffits & interior back-wall duplicates, then keep top structural triangles
        bmin = T_all.reshape(-1, 3).min(axis=0)
        bmax = T_all.reshape(-1, 3).max(axis=0)
        span = np.maximum(bmax - bmin, 1.0)
        cent = T_all.mean(axis=1)
        mid_xz = 0.5 * (bmin[[0, 2]] + bmax[[0, 2]])
        outward_dot = ((cent[:, [0, 2]] - mid_xz) * N_all[:, [0, 2]]).sum(axis=1)

        # Keep upward/pitched roofs, or outward-facing walls near the outer shell, or large monumental faces
        not_ceiling = N_all[:, 1] > -0.45
        outer_wall = (np.abs(N_all[:, 1]) <= 0.45) & (
            (outward_dot >= -0.25 * max(span[0], span[2])) | (A_all >= 2.2)
        )
        roof_face = (N_all[:, 1] > 0.25) & ((cent[:, 1] >= bmin[1] + 0.22 * span[1]) | (A_all >= 3.0))
        keep = not_ceiling & (outer_wall | roof_face | (A_all >= 3.5))
        if np.count_nonzero(keep) >= 6:
            T_all = T_all[keep]
            N_all = N_all[keep]
            C_all = C_all[keep]
            A_all = A_all[keep]

        # Cap per-prototype triangle budget by footprint size so whole towns stay crisp & ultra-fast
        fp_max = max(float(span[0]), float(span[2]))
        cap = 54 if fp_max <= 13.0 else (120 if fp_max <= 26.0 else 260)
        if len(T_all) > cap:
            top_idx = np.argpartition(A_all, -cap)[-cap:]
            T_all = T_all[top_idx]
            N_all = N_all[top_idx]
            C_all = C_all[top_idx]

        res = (T_all.astype(np.float32), N_all.astype(np.float32), np.clip(C_all, 0.02, 1.0).astype(np.float32))
        self.proto_cache[pk] = res
        return res


def make_box_tris(cx: float, y0: float, y1: float, cz: float, w: float, d: float, ry: float, col: np.ndarray, top_cap: bool = True):
    if y1 - y0 < 0.15 or w < 0.2 or d < 0.2:
        return None
    hw, hd = w * 0.5, d * 0.5
    c, s = math.cos(ry), math.sin(ry)

    def tr(lx: float, ly: float, lz: float):
        return [cx + lx * c + lz * s, ly, cz - lx * s + lz * c]

    p00 = tr(-hw, y0, -hd)
    p10 = tr(hw, y0, -hd)
    p11 = tr(hw, y0, hd)
    p01 = tr(-hw, y0, hd)
    q00 = tr(-hw, y1, -hd)
    q10 = tr(hw, y1, -hd)
    q11 = tr(hw, y1, hd)
    q01 = tr(-hw, y1, hd)
    faces = [
        (p01, p11, q11, q01, [s, 0.0, c]),
        (p10, p00, q00, q10, [-s, 0.0, -c]),
        (p11, p10, q10, q11, [c, 0.0, -s]),
        (p00, p01, q01, q00, [-c, 0.0, s]),
    ]
    if top_cap:
        faces.append((q01, q11, q10, q00, [0.0, 1.0, 0.0]))
    T, N = [], []
    for a, b, cc, dd, nrm in faces:
        T.append([a, b, cc])
        T.append([a, cc, dd])
        N.append(nrm)
        N.append(nrm)
    T_arr = np.array(T, dtype=np.float32)
    N_arr = np.array(N, dtype=np.float32)
    C_arr = np.broadcast_to(col[None, :], (len(T_arr), 3)).astype(np.float32)
    return T_arr, N_arr, C_arr


def make_road_tris(ways: list[dict], col: np.ndarray):
    T, N = [], []
    for w in ways:
        ww = float(w.get("w", 4.5))
        if ww < 3.6:
            continue
        hw = ww * 0.48
        pts = w.get("pts", [])
        for k in range(1, len(pts)):
            ax, ay, az = pts[k - 1]
            bx, by, bz = pts[k]
            dx, dz = bx - ax, bz - az
            L = math.hypot(dx, dz)
            if L < 0.4:
                continue
            nx, nz = -dz / L * hw, dx / L * hw
            ya, yb = ay + 0.16, by + 0.16
            p0 = [ax - nx, ya, az - nz]
            p1 = [ax + nx, ya, az + nz]
            q1 = [bx + nx, yb, bz + nz]
            q0 = [bx - nx, yb, bz - nz]
            T.append([p0, p1, q1])
            T.append([p0, q1, q0])
            N.append([0.0, 1.0, 0.0])
            N.append([0.0, 1.0, 0.0])
    if not T:
        return None
    T_arr = np.array(T, dtype=np.float32)
    N_arr = np.array(N, dtype=np.float32)
    C_arr = np.broadcast_to(col[None, :], (len(T_arr), 3)).astype(np.float32)
    return T_arr, N_arr, C_arr


def custom_landmark_tris(slug: str) -> list[tuple[np.ndarray, np.ndarray, np.ndarray]]:
    """Lightweight silhouettes for custom procedural hero landmarks built outside `lots`."""
    out = []
    white_wash = srgb_to_linear(np.array([0.92, 0.89, 0.82], dtype=np.float32))
    gold_gilt = srgb_to_linear(np.array([0.88, 0.68, 0.22], dtype=np.float32))
    red_lacq = srgb_to_linear(np.array([0.66, 0.18, 0.14], dtype=np.float32))
    travertine = srgb_to_linear(np.array([0.89, 0.87, 0.81], dtype=np.float32))
    stone = srgb_to_linear(np.array([0.46, 0.43, 0.39], dtype=np.float32))

    if slug == "south_east_isle":
        # East-Isle Lighthouse bastion & white-and-gold lantern tower
        for b in [
            make_box_tris(0.0, -520.0, -513.5, 0.0, 18.0, 18.0, 0.0, stone),
            make_box_tris(0.0, -513.5, -491.0, 0.0, 7.6, 7.6, 0.0, white_wash),
            make_box_tris(0.0, -491.0, -484.5, 0.0, 5.2, 5.2, 0.0, gold_gilt),
        ]:
            if b:
                out.append(b)
    elif slug == "south_flashing_eye":
        # Red Monastery / Flashing Eye crimson tiered pagoda spire
        for tier in range(5):
            w = 12.0 - tier * 1.8
            y0 = -82.0 + tier * 4.6
            b = make_box_tris(0.0, y0, y0 + 4.4, -18.0, w, w, 0.0, red_lacq if tier < 4 else gold_gilt)
            if b:
                out.append(b)
    elif slug == "south_beacon":
        # Yellow Monastery & Rift Watch Beacon tower
        for b in [
            make_box_tris(0.0, 18.0, 34.0, -24.0, 11.0, 11.0, 0.0, stone),
            make_box_tris(0.0, 34.0, 41.0, -24.0, 7.5, 7.5, 0.0, gold_gilt),
        ]:
            if b:
                out.append(b)
    elif slug == "thalaba":
        # White travertine spring-terrace shelves below Upper Terrace
        for k in range(6):
            y0 = -498.0 + k * 3.8
            b = make_box_tris(-28.0 + k * 5.0, y0 - 3.6, y0, -85.0 - k * 11.0, 34.0 - k * 3.2, 14.0, 0.18, travertine)
            if b:
                out.append(b)
    return out


def write_single_mesh_glb(out_path: Path, node_name: str, T: np.ndarray, N: np.ndarray, C: np.ndarray) -> int:
    """Write a compact 1-mesh, 1-primitive glTF 2.0 `.glb` with linear `COLOR_0`."""
    nt = len(T)
    nv = nt * 3
    pos = T.reshape(nv, 3).astype("<f4")
    nrm = np.repeat(N[:, None, :], 3, axis=1).reshape(nv, 3).astype("<f4")
    col4 = np.c_[np.repeat(C[:, None, :], 3, axis=1).reshape(nv, 3), np.ones((nv, 1), dtype=np.float32)].astype("<f4")
    idx = np.arange(nv, dtype="<u4")

    b_pos = pos.tobytes()
    b_nrm = nrm.tobytes()
    b_col = col4.tobytes()
    b_idx = idx.tobytes()
    blob = b_pos + b_nrm + b_col + b_idx
    while len(blob) % 4 != 0:
        blob += b"\x00"

    pmin = pos.min(axis=0).tolist()
    pmax = pos.max(axis=0).tolist()

    off0 = 0
    off1 = off0 + len(b_pos)
    off2 = off1 + len(b_nrm)
    off3 = off2 + len(b_col)

    gltf = {
        "asset": {"version": "2.0", "generator": "krator-bake-town-lods"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": node_name, "mesh": 0}],
        "meshes": [
            {
                "name": node_name,
                "primitives": [
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1, "COLOR_0": 2},
                        "indices": 3,
                        "mode": 4,
                    }
                ],
            }
        ],
        "bufferViews": [
            {"buffer": 0, "byteOffset": off0, "byteLength": len(b_pos), "target": 34962},
            {"buffer": 0, "byteOffset": off1, "byteLength": len(b_nrm), "target": 34962},
            {"buffer": 0, "byteOffset": off2, "byteLength": len(b_col), "target": 34962},
            {"buffer": 0, "byteOffset": off3, "byteLength": len(b_idx), "target": 34963},
        ],
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": nv, "type": "VEC3", "min": pmin, "max": pmax},
            {"bufferView": 1, "componentType": 5126, "count": nv, "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": nv, "type": "VEC4"},
            {"bufferView": 3, "componentType": 5125, "count": nv, "type": "SCALAR"},
        ],
        "buffers": [{"byteLength": len(blob)}],
    }
    jbytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(jbytes) % 4 != 0:
        jbytes += b" "
    total_len = 12 + 8 + len(jbytes) + 8 + len(blob)
    header = struct.pack("<III", 0x46546C67, 2, total_len)
    jchunk = struct.pack("<II", len(jbytes), 0x4E4F534A) + jbytes
    bchunk = struct.pack("<II", len(blob), 0x004E4942) + blob
    out_path.write_bytes(header + jchunk + bchunk)
    return nt


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--skip-dump", action="store_true", help="Reuse existing _resolved_lots.json")
    args = ap.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    dump_json = OUT_DIR / "_resolved_lots.json"
    if not args.skip_dump or not dump_json.is_file():
        cmd = [
            str(GODOT_CONSOLE),
            "--headless",
            "--path",
            str(ROOT / "godot"),
            "--script",
            "res://tests/export/xs_dump_lod_lots.gd",
            "--",
            "--drawn",
            "--no-life",
            "--no-dam",
            "--no-opal",
            "--no-gh",
            "--no-town-lods",
            f"--out={dump_json.as_posix()}",
        ]
        subprocess.run(cmd, check=True)

    spec = json.loads(dump_json.read_text(encoding="utf-8"))
    settlements = spec.get("settlements", [])
    mural_cols = load_mural_colors()
    kit_libs: dict[str, KitLibrary] = {}
    plinth_col = srgb_to_linear(np.array([0.43, 0.40, 0.36], dtype=np.float32))
    road_col = srgb_to_linear(np.array([0.48, 0.42, 0.35], dtype=np.float32))
    fallback_col = srgb_to_linear(np.array([0.78, 0.73, 0.64], dtype=np.float32))

    manifest_entries = []
    total_tris = 0
    total_bytes = 0

    for S in settlements:
        slug = S["slug"]
        parts_T, parts_N, parts_C = [], [], []
        lots = S.get("lots", [])
        for L in lots:
            kit_id = L.get("kit", "xanadu")
            if kit_id not in kit_libs:
                kit_libs[kit_id] = KitLibrary(kit_id)
            lib = kit_libs[kit_id]
            key = L.get("key", "")
            v = int(L.get("v", 0))
            lx, ly, lz = float(L["x"]), float(L["y"]), float(L["z"])
            lbase = float(L.get("base", ly))
            ry = float(L.get("ry", 0.0))
            lw, ld, lh = float(L.get("w", 8.0)), float(L.get("d", 8.0)), float(L.get("h", 6.0))

            proto = lib.get_lod_proto(key, v)
            if proto is not None:
                PT, PN, PC = proto
                c, s = math.cos(ry), math.sin(ry)
                R = np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float32)
                WT = PT @ R.T + np.array([lx, ly, lz], dtype=np.float32)
                WN = PN @ R.T
                WC = PC
                mural = L.get("mural", "")
                if mural and mural in mural_cols:
                    WC = 0.65 * PC + 0.35 * mural_cols[mural][None, :]
                parts_T.append(WT)
                parts_N.append(WN)
                parts_C.append(WC)
            else:
                fb = make_box_tris(lx, ly, ly + max(2.5, lh * 0.7), lz, lw * 0.85, ld * 0.85, ry, fallback_col)
                if fb:
                    parts_T.append(fb[0])
                    parts_N.append(fb[1])
                    parts_C.append(fb[2])

            # Hillside stone plinth skirt down to terrain base so terraced rows never look floating from afar
            # (never more than 40 m: a taller skirt means a lot whose y and base are in different frames)
            if 0.45 < ly - lbase < 40.0 and not key.startswith("xa_atl_wall"):
                pl = make_box_tris(lx, lbase - 0.8, ly + 0.05, lz, lw * 0.90, ld * 0.84, ry, plinth_col, top_cap=False)
                if pl:
                    parts_T.append(pl[0])
                    parts_N.append(pl[1])
                    parts_C.append(pl[2])

        rd = make_road_tris(S.get("ways", []), road_col)
        if rd:
            parts_T.append(rd[0])
            parts_N.append(rd[1])
            parts_C.append(rd[2])

        for lm in custom_landmark_tris(slug):
            parts_T.append(lm[0])
            parts_N.append(lm[1])
            parts_C.append(lm[2])

        if not parts_T:
            continue

        T_merged = np.concatenate(parts_T, axis=0)
        N_merged = np.concatenate(parts_N, axis=0)
        C_merged = np.concatenate(parts_C, axis=0)

        glb_file = f"{slug}.glb"
        glb_path = OUT_DIR / glb_file
        nt = write_single_mesh_glb(glb_path, f"LOD_{slug}", T_merged, N_merged, C_merged)
        nbytes = glb_path.stat().st_size
        total_tris += nt
        total_bytes += nbytes
        manifest_entries.append(
            {
                "slug": slug,
                "kind": S["kind"],
                "key": S["key"],
                "name": S["name"],
                "glb": glb_file,
                "lots": len(lots),
                "tris": nt,
                "bytes": nbytes,
                "mount_r": S["mount_r"],
                "drop_r": S["drop_r"],
            }
        )
        print(f"  baked {slug:24s}: {len(lots):4d} lots -> {nt:6d} tris ({nbytes / 1024.0:6.1f} KB)")

    if dump_json.is_file():
        dump_json.unlink()

    manifest = {
        "format": "krator-town-lods-v1",
        "count": len(manifest_entries),
        "total_tris": total_tris,
        "total_bytes": total_bytes,
        "settlements": manifest_entries,
    }
    (OUT_DIR / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(
        f"bake_town_lods: {len(manifest_entries)} settlements, {total_tris} total tris "
        f"({total_bytes / (1024 * 1024):.2f} MB) -> {OUT_DIR}"
    )


if __name__ == "__main__":
    main()
