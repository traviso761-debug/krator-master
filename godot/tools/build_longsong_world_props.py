#!/usr/bin/env python3
"""
godot/tools/build_longsong_world_props.py
Deterministic 100%-PBR Procedural World-Prop & Setpiece Builder for Longsong Monastery Batch 2:
  1. godot/data/oidong/longsong_ops_kit.glb (4 roots for ov_monastery_ops.gd):
       - LizardmenAnomalyMeter (1.80 x 1.20 x 2.35 m)
       - RadioAerialMast       (4.80 x 4.80 x 14.0 m, AerialBeaconBulb at y=13.8 m)
       - RadioConsole          (1.25 x 2.40 x 2.15 m, SignalVacuumTube)
       - CipherTriageDesk      (1.15 x 2.20 x 1.45 m, 3-color Xanadui evidence trays)
  2. godot/data/oidong/shingkha_geomancers_lodge.glb (11.5 x 9.0 x 8.4 m w/ -0.25 m slope skirt):
       - ShingkhaGeomancersLodge (Pivot_AstrolabeRing, Socket_BlueFlame, Yuni 27-letter lintel)
  3. godot/data/oidong/longsong_affairs_kit.glb (9 roots for ov_monastery_affairs.gd & ov_monastery_cham.gd):
       - BronzeIncenseBrazier  (1.45 x 1.45 x 1.65 m, EmberGlowMesh + Socket_EmberGlow)
       - TieredButterLampStand (1.85 x 0.65 x 1.75 m, ButterFlamesMesh + Socket_LampEmberGlow)
       - CanonicalBellRoot     (2.60 x 2.20 x 3.60 m, Pivot_BellYoke + Pivot_StrikerBeam)
       - FestivalPilgrimTent   (5.20 x 4.60 x 3.00 m, Socket_TentEmberGlow)
       - DebateSaffronCarpet   (4.20 x 6.40 x 0.05 m, zero colliders!)
       - DebateBellStand       (0.95 x 0.75 x 1.55 m)
       - WardenSparringPost    (0.85 x 0.85 x 2.05 m)
       - WardenPolearmRack     (2.40 x 0.75 x 1.85 m)
       - DiplomaticPavilion    (6.40 x 6.40 x 4.60 m, pillar-only colliders!)
  4. godot/data/oidong/longsong_econ_kit.glb (8 roots):
       - ChronoArtisanWorkbench     (2.40 x 0.95 x 1.65 m, Pivot_Flywheel + Pivot_ScrewBarrel)
       - ScriptoriumFolioBench      (2.20 x 1.00 x 1.05 m)
       - Banner_GiftsOfFealty       (0.75 x 0.15 x 2.85 m)
       - Banner_GiftsOfEsteem       (0.75 x 0.15 x 2.85 m)
       - Chest_FealtyTribute        (1.10 x 0.70 x 0.78 m)
       - Chest_EsteemTribute        (1.10 x 0.70 x 0.78 m)
       - CartYard_Bay               (6.20 x 5.20 x 3.20 m, center 3.8 m cart lane collider-free!)
       - CartYard_CustomsTallyDesk  (2.20 x 1.40 x 2.40 m)
  5. 4 Standalone Trade/Hero .glbs in godot/data/props/trade/ (min_y = 0.00000 m, Socket_Emblem / Socket_Seal / Socket_Flourish):
       - mini_procrastinator.glb            (0.56 x 0.48 x 0.62 m, Pivot_MiniWheelDrum)
       - theodiga_deviser_artifact_crate.glb(0.58 x 0.44 x 0.46 m)
       - theodiga_reagent_case.glb          (0.52 x 0.38 x 0.42 m)
       - chapterhouse_sutra_crate.glb       (0.54 x 0.40 x 0.38 m)
"""

from __future__ import annotations

import json
import math
import re
import struct
import sys
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Set, Tuple

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (
    REPO_ROOT,
    TAU,
    MultiMatMeshBuilder,
    PBRMatSpec,
    assert_glb_100pct_pbr,
    bake_pbr_textures,
    basis_from_dir,
    build_convex_box_collider,
    rot_x,
    rot_y,
    rot_z,
)

OUT_OIDONG_DIR = REPO_ROOT / "godot" / "data" / "oidong"
OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"


# ==============================================================================
# 1. SCENE GRAPH & QUATERNION EXPORT KERNEL (GLOBALLY UNIQUE NODE NAMES!)
# ==============================================================================

def socket_quat_from_normal(
    outward_nrm: Tuple[float, float, float] | np.ndarray,
    up_hint: Tuple[float, float, float] | np.ndarray = (0.0, 1.0, 0.0),
) -> List[float]:
    """Right-handed glTF rotation quaternion [qx, qy, qz, qw] with local +Z = outward_nrm."""
    z_ax = np.asarray(outward_nrm, dtype=np.float64)
    zn = float(np.linalg.norm(z_ax))
    z_ax = np.array([0.0, 0.0, 1.0], dtype=np.float64) if zn < 1e-9 else (z_ax / zn)
    up = np.asarray(up_hint, dtype=np.float64)
    if abs(float(np.dot(z_ax, up))) > 0.94 * max(float(np.linalg.norm(up)), 1e-6):
        up = np.array([0.0, 0.0, -1.0], dtype=np.float64) if z_ax[1] > 0.0 else np.array([0.0, 0.0, 1.0], dtype=np.float64)
    x_ax = np.cross(up, z_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-9)
    y_ax = np.cross(z_ax, x_ax)
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-9)
    m = np.column_stack([x_ax, y_ax, z_ax])
    tr = float(np.trace(m))
    if tr > 0.0:
        s = math.sqrt(tr + 1.0) * 2.0
        q = np.array([(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s])
    else:
        i = int(np.argmax(np.diag(m)))
        if i == 0:
            s = math.sqrt(max(1e-12, 1.0 + m[0, 0] - m[1, 1] - m[2, 2])) * 2.0
            q = np.array([0.25 * s, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s, (m[2, 1] - m[1, 2]) / s])
        elif i == 1:
            s = math.sqrt(max(1e-12, 1.0 + m[1, 1] - m[0, 0] - m[2, 2])) * 2.0
            q = np.array([(m[0, 1] + m[1, 0]) / s, 0.25 * s, (m[1, 2] + m[2, 1]) / s, (m[0, 2] - m[2, 0]) / s])
        else:
            s = math.sqrt(max(1e-12, 1.0 + m[2, 2] - m[0, 0] - m[1, 1])) * 2.0
            q = np.array([(m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, 0.25 * s, (m[1, 0] - m[0, 1]) / s])
    q /= max(float(np.linalg.norm(q)), 1e-12)
    return [round(float(q[0]), 6), round(float(q[1]), 6), round(float(q[2]), 6), round(float(q[3]), 6)]


class PropNodeSpec:
    def __init__(
        self,
        name: str,
        visual: Optional[MultiMatMeshBuilder] = None,
        collider: Optional[Dict[str, np.ndarray]] = None,
        children: Optional[List["PropNodeSpec"]] = None,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation: Optional[List[float]] = None,
    ) -> None:
        self.name = name
        self.visual = visual
        self.collider = collider
        self.children = children or []
        self.translation = translation
        self.rotation = rotation


_BAKED_MAT_CACHE: Dict[str, Tuple[bytes, bytes, bytes]] = {}


def export_props_glb(
    out_path: Path,
    scene_name: str,
    root_specs: List[PropNodeSpec],
    mat_specs: Dict[str, PBRMatSpec],
) -> List[Tuple[str, int, np.ndarray, np.ndarray]]:
    """Compiles a single-root or multi-root .glb with cached PBR textures, globally unique node
    name enforcement, optional node rotation quaternions, and post-write 100%-PBR verification."""
    seen_names: Set[str] = set()
    compiled_cache: Dict[int, List[Dict[str, Any]]] = {}
    used_mat_names: List[str] = []
    used_set: Set[str] = set()

    def _walk_prep(spec: PropNodeSpec) -> None:
        assert spec.name not in seen_names, f"{out_path.name}: duplicate node name {spec.name!r}!"
        seen_names.add(spec.name)
        if spec.visual is not None:
            prims = spec.visual.compile_primitives()
            compiled_cache[id(spec)] = prims
            for p in prims:
                mn = str(p["material"])
                if mn not in used_set:
                    used_set.add(mn)
                    used_mat_names.append(mn)
        for ch in spec.children:
            _walk_prep(ch)

    for r in root_specs:
        _walk_prep(r)

    assert used_mat_names, f"{out_path}: no visual materials used"
    spec_by_mat_name = {f"mat_{s.name}": s for s in mat_specs.values()}

    bin_chunks: List[bytes] = []
    buffer_views: List[Dict[str, Any]] = []
    accessors: List[Dict[str, Any]] = []
    byte_offset = 0

    def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        padded = raw + (b"\x00" * pad)
        bv: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
        if target is not None:
            bv["target"] = target
        idx_bv = len(buffer_views)
        buffer_views.append(bv)
        bin_chunks.append(padded)
        byte_offset += len(padded)
        return idx_bv

    def _append_acc(arr: np.ndarray, comp_type: int, acc_type: str, target: int, with_minmax: bool = False) -> int:
        bv_i = _append_bv(arr.tobytes(), target=target)
        acc: Dict[str, Any] = {
            "bufferView": bv_i,
            "byteOffset": 0,
            "componentType": comp_type,
            "count": int(arr.shape[0]),
            "type": acc_type,
        }
        if with_minmax:
            acc["min"] = [float(v) for v in arr.min(axis=0)]
            acc["max"] = [float(v) for v in arr.max(axis=0)]
        idx_a = len(accessors)
        accessors.append(acc)
        return idx_a

    samplers = [
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497},
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071},
    ]
    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    materials_list: List[Dict[str, Any]] = []
    mat_index_map: Dict[str, int] = {}
    img_dedup: Dict[bytes, int] = {}
    tex_dedup: Dict[Tuple[int, int], int] = {}

    for mname in used_mat_names:
        mspec = spec_by_mat_name[mname]
        if mname not in _BAKED_MAT_CACHE:
            _BAKED_MAT_CACHE[mname] = bake_pbr_textures(mspec)
        alb_jpg, orm_jpg, nrm_jpg = _BAKED_MAT_CACHE[mname]
        samp_idx = 0 if mspec.wrap_repeat else 1
        tex_indices = []
        for suffix, jpg_b in (("albedo", alb_jpg), ("orm", orm_jpg), ("normal", nrm_jpg)):
            img_i = img_dedup.get(jpg_b)
            if img_i is None:
                bv_i = _append_bv(jpg_b, target=None)
                img_i = len(images)
                images.append({"name": f"{mspec.name}_{suffix}", "bufferView": bv_i, "mimeType": "image/jpeg"})
                img_dedup[jpg_b] = img_i
            tkey = (samp_idx, img_i)
            tex_i = tex_dedup.get(tkey)
            if tex_i is None:
                tex_i = len(textures)
                textures.append({"sampler": samp_idx, "source": img_i})
                tex_dedup[tkey] = tex_i
            tex_indices.append(tex_i)

        mat_entry: Dict[str, Any] = {
            "name": mname,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, float(mspec.base_alpha)],
                "baseColorTexture": {"index": tex_indices[0]},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tex_indices[1]},
            },
            "normalTexture": {"index": tex_indices[2], "scale": 1.0},
            "occlusionTexture": {"index": tex_indices[1], "strength": 0.85},
            "doubleSided": bool(mspec.double_sided),
        }
        if mspec.alpha_blend:
            mat_entry["alphaMode"] = "BLEND"
        if mspec.emissive_factor is not None:
            mat_entry["emissiveFactor"] = [float(x) for x in mspec.emissive_factor]
            mat_entry["emissiveTexture"] = {"index": tex_indices[0]}
        mat_index_map[mname] = len(materials_list)
        materials_list.append(mat_entry)

    meshes: List[Dict[str, Any]] = []
    nodes: List[Dict[str, Any]] = []
    stats: List[Tuple[str, int, np.ndarray, np.ndarray]] = []

    def _emit_node(spec: PropNodeSpec, acc_pts: List[np.ndarray], parent_pos: np.ndarray) -> Tuple[int, int]:
        node_idx = len(nodes)
        w_pos = parent_pos + np.asarray(spec.translation, dtype=np.float32)
        nd: Dict[str, Any] = {"name": spec.name}
        if any(abs(c) > 1e-7 for c in spec.translation):
            nd["translation"] = [round(float(c), 5) for c in spec.translation]
        if spec.rotation is not None:
            nd["rotation"] = [round(float(c), 6) for c in spec.rotation]
        nodes.append(nd)
        sub_tris = 0

        if id(spec) in compiled_cache:
            prims = compiled_cache[id(spec)]
            if prims:
                g_prims = []
                for p in prims:
                    pos, idx = p["pos"], p["idx"]
                    acc_pts.append(pos + w_pos)
                    a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
                    a_nrm = _append_acc(p["nrm"], 5126, "VEC3", 34962)
                    a_tan = _append_acc(p["tan"], 5126, "VEC4", 34962)
                    a_uv = _append_acc(p["uv"], 5126, "VEC2", 34962)
                    a_idx = (
                        _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963)
                        if len(pos) <= 65535
                        else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                    )
                    sub_tris += len(idx) // 3
                    g_prims.append({
                        "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                        "indices": a_idx,
                        "material": mat_index_map[str(p["material"])],
                        "mode": 4,
                    })
                m_idx = len(meshes)
                meshes.append({"name": f"{spec.name}_Geom", "primitives": g_prims})
                nd["mesh"] = m_idx
        elif spec.collider is not None:
            col = spec.collider
            a_pos = _append_acc(col["pos"], 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(col["nrm"], 5126, "VEC3", 34962)
            a_tan = _append_acc(col["tan"], 5126, "VEC4", 34962)
            a_uv = _append_acc(col["uv"], 5126, "VEC2", 34962)
            a_idx = _append_acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            sub_tris += len(col["idx"]) // 3
            m_idx = len(meshes)
            meshes.append({
                "name": f"{spec.name}_ColGeom",
                "primitives": [{
                    "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                    "indices": a_idx,
                    "material": 0,
                    "mode": 4,
                }],
            })
            nd["mesh"] = m_idx

        if spec.children:
            ch_indices = []
            for ch in spec.children:
                ci, ct = _emit_node(ch, acc_pts, w_pos)
                ch_indices.append(ci)
                sub_tris += ct
            nd["children"] = ch_indices
        return node_idx, sub_tris

    root_indices = []
    for rspec in root_specs:
        pts_list: List[np.ndarray] = []
        r_idx, r_tris = _emit_node(rspec, pts_list, np.zeros(3, dtype=np.float32))
        root_indices.append(r_idx)
        all_pts = np.vstack(pts_list)
        stats.append((rspec.name, r_tris, all_pts.min(axis=0), all_pts.max(axis=0)))

    gltf_dict = {
        "asset": {"version": "2.0", "generator": "build_longsong_world_props.py"},
        "scene": 0,
        "scenes": [{"name": scene_name, "nodes": root_indices}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials_list,
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": byte_offset}],
    }
    json_bytes = json.dumps(gltf_dict, separators=(",", ":"), allow_nan=False).encode("utf-8")
    json_pad = (4 - (len(json_bytes) % 4)) % 4
    json_chunk = json_bytes + (b" " * json_pad)
    bin_blob = b"".join(bin_chunks)
    assert len(bin_blob) == byte_offset

    total_len = 12 + 8 + len(json_chunk) + 8 + len(bin_blob)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with open(out_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total_len))
        f.write(struct.pack("<II", len(json_chunk), 0x4E4F534A))
        f.write(json_chunk)
        f.write(struct.pack("<II", len(bin_blob), 0x004E4942))
        f.write(bin_blob)

    assert_glb_100pct_pbr(out_path)
    kb = total_len / 1024.0
    print(f"[GLB] Wrote {out_path.relative_to(REPO_ROOT)} ({kb:.1f} KiB, {len(root_specs)} roots):")
    for rname, rtris, bmin, bmax in stats:
        sz = bmax - bmin
        print(
            f"      - {rname:<28s} tris={rtris:5d}  size=({sz[0]:.3f} x {sz[2]:.3f} x {sz[1]:.3f} m)  "
            f"min_y={bmin[1]:+.5f} m  max_y={bmax[1]:+.3f} m"
        )
    return stats


# ==============================================================================
# 2. CANONICAL IN-WORLD EPIGRAPHY & BILINGUAL PRE-CATACLYSM DIAL PAINTERS
# ==============================================================================

XAN_ASP = "M44 62 Q58 60 56 72 Q53 82 43 76"
XAN_RET = "M14 22 Q4 16 8 8 L16 6"
XAN_C: Dict[str, str] = {
    "k": "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38 Q56 41 52 46",
    "g": "M6 64 L26 22 L50 64 M18 22 L36 22",
    "q": "M12 22 L12 62 L46 62 L46 36 Q46 24 34 28 L22 40",
    "x": "M8 22 L48 64 M48 22 Q20 34 16 62",
    "c": "M48 22 L20 22 Q10 22 10 34 L10 50 Q10 62 22 62 L48 62 M30 62 L30 38",
    "t": "M10 22 L46 22 M28 22 L28 50 Q28 62 40 62 Q50 60 48 50",
    "d": "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
    "n": "M6 62 L50 62 M28 62 L28 22 L16 22",
    "p": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22",
    "b": "M12 22 L48 22 L48 62 L12 62 L12 22 M12 22 L4 14",
    "m": "M8 22 Q28 70 50 22 M28 48 L28 62 M12 62 L44 62",
    "y": "M8 22 Q8 44 28 44 Q48 44 48 22 M28 22 L28 62",
    "r": "M38 16 Q14 30 28 42 Q42 54 22 66",
    "l": "M10 22 L10 50 Q10 62 22 62 L48 62 L48 40",
    "ś": "M6 62 L26 22 L48 62 M14 46 L40 46 M26 22 L26 12",
    "s": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22 M46 40 L18 40",
}
XAN_VS: Dict[str, str] = {
    "ā": "M50 22 L58 22 L58 38",
    "i": "M24 18 Q28 4 42 10",
    "ī": "M14 16 Q26 0 44 8 L48 16",
    "u": "M28 66 L28 78 L38 78",
    "e": "M20 18 L12 8",
    "o": "M20 18 L12 8 M50 22 L58 22 L58 38",
}

# 27-letter Yuni Gate-Capitals (bridged stencil strokes) + digits for salvaged pre-Cataclysm markings
_STENCIL_GLYPHS: Dict[str, List[Tuple[float, float, float, float]]] = {
    "A": [(0.12, 0.92, 0.44, 0.08), (0.88, 0.92, 0.56, 0.08), (0.26, 0.58, 0.74, 0.58)],
    "B": [(0.16, 0.08, 0.16, 0.92), (0.28, 0.08, 0.72, 0.14), (0.72, 0.14, 0.78, 0.44), (0.28, 0.48, 0.76, 0.52), (0.78, 0.56, 0.72, 0.88), (0.72, 0.88, 0.28, 0.92)],
    "C": [(0.82, 0.22, 0.56, 0.08), (0.44, 0.08, 0.16, 0.28), (0.16, 0.36, 0.16, 0.64), (0.16, 0.72, 0.44, 0.92), (0.56, 0.92, 0.82, 0.78)],
    "D": [(0.16, 0.08, 0.16, 0.92), (0.28, 0.08, 0.68, 0.14), (0.68, 0.14, 0.84, 0.50), (0.84, 0.50, 0.68, 0.86), (0.68, 0.86, 0.28, 0.92)],
    "E": [(0.16, 0.08, 0.16, 0.92), (0.28, 0.08, 0.84, 0.08), (0.28, 0.50, 0.72, 0.50), (0.28, 0.92, 0.84, 0.92)],
    "F": [(0.16, 0.08, 0.16, 0.92), (0.28, 0.08, 0.84, 0.08), (0.28, 0.48, 0.72, 0.48)],
    "G": [(0.80, 0.20, 0.48, 0.08), (0.38, 0.08, 0.14, 0.30), (0.14, 0.38, 0.14, 0.68), (0.14, 0.74, 0.46, 0.92), (0.56, 0.92, 0.84, 0.76), (0.84, 0.76, 0.84, 0.52), (0.54, 0.52, 0.84, 0.52)],
    "I": [(0.26, 0.08, 0.74, 0.08), (0.50, 0.18, 0.50, 0.82), (0.26, 0.92, 0.74, 0.92)],
    "K": [(0.18, 0.08, 0.18, 0.92), (0.82, 0.10, 0.30, 0.50), (0.34, 0.54, 0.84, 0.92)],
    "L": [(0.18, 0.08, 0.18, 0.92), (0.30, 0.92, 0.84, 0.92)],
    "M": [(0.12, 0.92, 0.12, 0.08), (0.20, 0.14, 0.50, 0.56), (0.80, 0.14, 0.50, 0.56), (0.88, 0.92, 0.88, 0.08)],
    "N": [(0.16, 0.92, 0.16, 0.08), (0.26, 0.14, 0.74, 0.86), (0.84, 0.92, 0.84, 0.08)],
    "O": [(0.44, 0.08, 0.16, 0.28), (0.16, 0.36, 0.16, 0.64), (0.16, 0.72, 0.44, 0.92), (0.56, 0.92, 0.84, 0.72), (0.84, 0.64, 0.84, 0.36), (0.84, 0.28, 0.56, 0.08)],
    "P": [(0.18, 0.08, 0.18, 0.92), (0.30, 0.08, 0.74, 0.14), (0.74, 0.14, 0.82, 0.32), (0.82, 0.32, 0.72, 0.50), (0.72, 0.50, 0.30, 0.52)],
    "Q": [(0.44, 0.08, 0.16, 0.28), (0.16, 0.36, 0.16, 0.64), (0.16, 0.72, 0.44, 0.92), (0.56, 0.92, 0.84, 0.72), (0.84, 0.64, 0.84, 0.36), (0.84, 0.28, 0.56, 0.08), (0.56, 0.64, 0.88, 0.94)],
    "R": [(0.18, 0.08, 0.18, 0.92), (0.30, 0.08, 0.74, 0.14), (0.74, 0.14, 0.82, 0.32), (0.82, 0.32, 0.72, 0.48), (0.72, 0.48, 0.30, 0.50), (0.52, 0.56, 0.84, 0.92)],
    "S": [(0.80, 0.20, 0.46, 0.08), (0.40, 0.08, 0.18, 0.28), (0.20, 0.34, 0.78, 0.62), (0.80, 0.68, 0.54, 0.92), (0.46, 0.92, 0.18, 0.78)],
    "T": [(0.10, 0.08, 0.90, 0.08), (0.50, 0.20, 0.50, 0.92)],
    "U": [(0.16, 0.08, 0.16, 0.72), (0.16, 0.76, 0.44, 0.92), (0.56, 0.92, 0.84, 0.76), (0.84, 0.72, 0.84, 0.08)],
    "V": [(0.12, 0.08, 0.45, 0.88), (0.88, 0.08, 0.55, 0.88)],
    "X": [(0.14, 0.08, 0.44, 0.44), (0.56, 0.56, 0.86, 0.92), (0.86, 0.08, 0.56, 0.44), (0.44, 0.56, 0.14, 0.92)],
    "Y": [(0.14, 0.08, 0.46, 0.48), (0.86, 0.08, 0.54, 0.48), (0.50, 0.56, 0.50, 0.92)],
    "&": [(0.72, 0.26, 0.48, 0.08), (0.42, 0.08, 0.22, 0.24), (0.22, 0.28, 0.76, 0.88), (0.42, 0.48, 0.16, 0.72), (0.16, 0.76, 0.46, 0.92), (0.54, 0.92, 0.86, 0.64)],
    "-": [(0.20, 0.50, 0.80, 0.50)],
    "/": [(0.22, 0.88, 0.78, 0.12)],
    "0": [(0.44, 0.08, 0.18, 0.28), (0.18, 0.36, 0.18, 0.64), (0.18, 0.72, 0.44, 0.92), (0.56, 0.92, 0.82, 0.72), (0.82, 0.64, 0.82, 0.36), (0.82, 0.28, 0.56, 0.08)],
    "1": [(0.30, 0.24, 0.52, 0.08), (0.52, 0.08, 0.52, 0.92), (0.28, 0.92, 0.76, 0.92)],
    "2": [(0.20, 0.24, 0.50, 0.08), (0.56, 0.08, 0.80, 0.28), (0.80, 0.34, 0.20, 0.90), (0.20, 0.92, 0.84, 0.92)],
    "4": [(0.68, 0.08, 0.14, 0.64), (0.14, 0.64, 0.86, 0.64), (0.68, 0.44, 0.68, 0.92)],
}


def _svg_strokes(path_str: str, tx: float, ty: float, sc: float) -> List[List[Tuple[float, float]]]:
    tokens = re.findall(r"[MLQ]|-?\d+(?:\.\d+)?", path_str)
    out: List[List[Tuple[float, float]]] = []
    cur: List[Tuple[float, float]] = []
    i, cx, cy = 0, 0.0, 0.0
    while i < len(tokens):
        t = tokens[i]
        if t == "M":
            if len(cur) >= 2:
                out.append(cur)
            cx, cy = float(tokens[i + 1]), float(tokens[i + 2])
            cur = [(tx + cx * sc, ty + cy * sc)]
            i += 3
        elif t == "L":
            ex, ey = float(tokens[i + 1]), float(tokens[i + 2])
            cur.append((tx + ex * sc, ty + ey * sc))
            cx, cy = ex, ey
            i += 3
        elif t == "Q":
            qx, qy, ex, ey = float(tokens[i + 1]), float(tokens[i + 2]), float(tokens[i + 3]), float(tokens[i + 4])
            for s in range(1, 9):
                u = s / 8.0
                ou = 1.0 - u
                cur.append((
                    tx + (ou * ou * cx + 2 * ou * u * qx + u * u * ex) * sc,
                    ty + (ou * ou * cy + 2 * ou * u * qy + u * u * ey) * sc,
                ))
            cx, cy = ex, ey
            i += 5
        else:
            i += 1
    if len(cur) >= 2:
        out.append(cur)
    return out


def draw_xanadui_row(
    draw: ImageDraw.ImageDraw,
    seq: List[Tuple[str, Optional[str], Optional[str]]],
    x0: float,
    y0: float,
    cell_h: float,
    color: Tuple[int, int, int] | int,
    stroke_w: int = 3,
    with_wheel: bool = True,
) -> float:
    sc = cell_h / 88.0
    cx = x0
    for ck, vw, mod in seq:
        for st in _svg_strokes(XAN_C.get(ck, XAN_C["k"]), cx, y0, sc):
            draw.line(st, fill=color, width=stroke_w)
        if mod:
            for st in _svg_strokes(mod, cx, y0, sc):
                draw.line(st, fill=color, width=max(1, stroke_w - 1))
        if vw and vw in XAN_VS:
            for st in _svg_strokes(XAN_VS[vw], cx, y0, sc):
                draw.line(st, fill=color, width=max(1, stroke_w - 1))
        elif vw is None:
            for st in _svg_strokes("M46 68 L56 80", cx, y0, sc):
                draw.line(st, fill=color, width=max(1, stroke_w - 1))
        cx += 58.0 * sc
    if with_wheel:
        r_o = cell_h * 0.24
        wcx, wcy = cx + r_o + 4.0, y0 + cell_h * 0.45
        draw.ellipse([wcx - r_o, wcy - r_o, wcx + r_o, wcy + r_o], outline=color, width=max(2, stroke_w - 1))
        for k in range(8):
            a = k * math.pi / 4.0
            draw.line([(wcx, wcy), (wcx + r_o * math.cos(a), wcy + r_o * math.sin(a))], fill=color, width=max(1, stroke_w - 1))
        cx = wcx + r_o + 8.0
    return cx


def draw_stencil_text(
    draw: ImageDraw.ImageDraw,
    code_str: str,
    x0: float,
    y0: float,
    cell_h: float,
    color: Tuple[int, int, int] | int,
    stroke_w: int = 4,
) -> float:
    cw = cell_h * 0.66
    cx = x0
    for ch in code_str:
        if ch == " ":
            cx += cw * 0.46
            continue
        if ch in (".", "·"):
            ry = y0 + (0.86 if ch == "." else 0.50) * cell_h
            r = max(2.0, stroke_w * 0.65)
            draw.ellipse([cx + 0.2 * cw - r, ry - r, cx + 0.2 * cw + r, ry + r], fill=color)
            cx += cw * 0.44
            continue
        segs = _STENCIL_GLYPHS.get(ch, _STENCIL_GLYPHS["&"])
        for x1, y1, x2, y2 in segs:
            draw.line([(cx + x1 * cw, y0 + y1 * cell_h), (cx + x2 * cw, y0 + y2 * cell_h)], fill=color, width=stroke_w)
        cx += cw * 1.15
    return cx


def draw_eight_wheel(
    draw: ImageDraw.ImageDraw, cx: float, cy: float, r_out: float, color: Tuple[int, int, int] | int, width: int = 4
) -> None:
    r_in = max(3.0, r_out * 0.28)
    draw.ellipse([cx - r_out, cy - r_out, cx + r_out, cy + r_out], outline=color, width=width)
    draw.ellipse([cx - r_in, cy - r_in, cx + r_in, cy + r_in], outline=color, width=max(2, width - 1))
    for k in range(8):
        a = k * math.pi / 4.0
        draw.line(
            [(cx + r_in * math.cos(a), cy + r_in * math.sin(a)), (cx + r_out * math.cos(a), cy + r_out * math.sin(a))],
            fill=color,
            width=max(2, width - 1),
        )


def draw_endless_knot_band(
    draw: ImageDraw.ImageDraw, y_top: int, y_bot: int, w: int, col_line: Tuple[int, int, int], stroke_w: int = 4
) -> None:
    """Geometric Tibetan/Oidong endless-knot meander border (0 text)."""
    h_b = y_bot - y_top
    step = max(24, h_b)
    draw.line([(0, y_top + 3), (w, y_top + 3)], fill=col_line, width=stroke_w)
    draw.line([(0, y_bot - 3), (w, y_bot - 3)], fill=col_line, width=stroke_w)
    for x in range(6, w - step // 2, step):
        m = step // 2
        yc = (y_top + y_bot) // 2
        r = int(h_b * 0.30)
        pts = [(x, yc), (x + m, yc - r), (x + step - 4, yc), (x + m, yc + r), (x, yc)]
        draw.line(pts, fill=col_line, width=max(2, stroke_w - 1))


# --- Custom PBR Texture Painters ---

def _paint_anomaly_dial(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Quartz-brass dial w/ salvaged weathered English scale ('FLUX / NULL / 0..12') + handwritten Xanadui monk notes."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    cx, cy = S * 0.5, S * 0.5
    dc.ellipse([24, 24, S - 24, S - 24], fill=(236, 228, 206), outline=(176, 134, 48), width=18)
    dh.ellipse([24, 24, S - 24, S - 24], outline=220, width=18)
    # Graduated arc ticks
    for k in range(37):
        ang = math.radians(-210.0 + k * (240.0 / 36.0))
        r0 = S * (0.35 if k % 6 == 0 else 0.38)
        r1 = S * 0.42
        w_t = 5 if k % 6 == 0 else 2
        col = (145, 38, 32) if k >= 28 else (44, 38, 34)
        dc.line([(cx + r0 * math.cos(ang), cy + r0 * math.sin(ang)), (cx + r1 * math.cos(ang), cy + r1 * math.sin(ang))], fill=col, width=w_t)
        dh.line([(cx + r0 * math.cos(ang), cy + r0 * math.sin(ang)), (cx + r1 * math.cos(ang), cy + r1 * math.sin(ang))], fill=185, width=w_t)
    # Salvaged weathered pre-Cataclysm technical stencil markings
    draw_stencil_text(dc, "FLUX", S * 0.34, S * 0.25, S * 0.085, (72, 66, 58), stroke_w=4)
    draw_stencil_text(dc, "0", S * 0.19, S * 0.64, S * 0.075, (72, 66, 58), stroke_w=3)
    draw_stencil_text(dc, "12", S * 0.71, S * 0.64, S * 0.075, (148, 42, 34), stroke_w=3)
    # Handwritten crimson-sepia Xanadui monk calibration labels + SEEN mark ◉
    seq = [("s", "i", None), ("t", "ā", XAN_RET), ("q", "o", None), ("l", None, None)]
    draw_xanadui_row(dc, seq, S * 0.24, S * 0.69, S * 0.13, (132, 34, 28), stroke_w=4, with_wheel=True)
    dc.ellipse([S * 0.46, S * 0.38, S * 0.54, S * 0.46], outline=(132, 34, 28), width=3)
    dc.ellipse([S * 0.49, S * 0.41, S * 0.51, S * 0.43], fill=(132, 34, 28))
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.65
    rgh[:] = 0.26
    met[:] = 0.0


def _paint_radio_faceplate(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Bakelite & brass radio transceiver panel: weathered 'FREQ / GAIN / TX / RX' + taped Xanadui callsign tags."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    mm = Image.new("L", (S, S), 0)
    dc, dh, dm = ImageDraw.Draw(im), ImageDraw.Draw(hm), ImageDraw.Draw(mm)
    dc.rectangle([12, 12, S - 12, S - 12], fill=(32, 29, 28), outline=(188, 146, 62), width=12)
    dm.rectangle([12, 12, S - 12, S - 12], outline=235, width=12)
    # Two upper vernier frequency dial windows + TX / RX etched brass badges
    for idx_d, (dx, lbl) in enumerate([(S * 0.27, "FREQ"), (S * 0.73, "GAIN")]):
        r_d = S * 0.16
        cy = S * 0.31
        dc.ellipse([dx - r_d, cy - r_d, dx + r_d, cy + r_d], fill=(224, 208, 168), outline=(196, 152, 64), width=8)
        dm.ellipse([dx - r_d, cy - r_d, dx + r_d, cy + r_d], outline=235, width=8)
        dh.ellipse([dx - r_d, cy - r_d, dx + r_d, cy + r_d], outline=210, width=8)
        for t in range(13):
            a = math.radians(-165 + t * 15)
            dc.line([(dx + r_d * 0.68 * math.cos(a), cy + r_d * 0.68 * math.sin(a)), (dx + r_d * 0.88 * math.cos(a), cy + r_d * 0.88 * math.sin(a))], fill=(40, 34, 28), width=2)
        dc.line([(dx, cy), (dx + r_d * 0.65 * math.cos(-0.9 + idx_d), cy + r_d * 0.65 * math.sin(-0.9 + idx_d))], fill=(168, 36, 28), width=4)
        draw_stencil_text(dc, lbl, dx - S * 0.11, S * 0.50, S * 0.075, (206, 188, 144), stroke_w=4)
    # Lower TX / RX brass indicator plates
    draw_stencil_text(dc, "TX", S * 0.14, S * 0.66, S * 0.085, (216, 168, 72), stroke_w=4)
    draw_stencil_text(dc, "RX", S * 0.36, S * 0.66, S * 0.085, (216, 168, 72), stroke_w=4)
    # Taped parchment strip with handwritten Xanadui callsign ('Oiḍõ-śip ☸')
    dc.rectangle([int(S * 0.54), int(S * 0.64), int(S * 0.92), int(S * 0.84)], fill=(236, 222, 188), outline=(188, 162, 112), width=3)
    draw_xanadui_row(
        dc,
        [("d", "o", XAN_RET), ("ś", "i", None), ("p", None, None)],
        S * 0.56, S * 0.66, S * 0.14, (54, 24, 22), stroke_w=4, with_wheel=True,
    )
    alb[:] = np.asarray(im, np.float32) / 255.0
    met[:] = np.asarray(mm, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.75
    rgh[:] = np.where(met > 0.5, 0.32, 0.44)


def _paint_evidence_tray(bg_rgb: Tuple[int, int, int], border_rgb: Tuple[int, int, int], mark_kind: str, seq: List[Tuple[str, Optional[str], Optional[str]]]):
    """Pure Xanadui + Historians' margin glyph (◉ SEEN / ◌ SAID / △ INFERRED) — ZERO English!"""
    def _fn(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        dc.rectangle([0, 0, S, S], fill=bg_rgb)
        dc.rectangle([18, 18, S - 18, S - 18], outline=border_rgb, width=14)
        dh.rectangle([18, 18, S - 18, S - 18], outline=215, width=14)
        # Canonical Historian evidence glyph (lore/tongues-of-krator.html lines 1748..1750)
        gx, gy, gr = S * 0.5, S * 0.34, S * 0.13
        if mark_kind == "seen":
            dc.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], outline=border_rgb, width=8)
            dc.ellipse([gx - gr * 0.42, gy - gr * 0.42, gx + gr * 0.42, gy + gr * 0.42], fill=border_rgb)
        elif mark_kind == "said":
            for a_deg in range(0, 360, 45):
                a0, a1 = math.radians(a_deg), math.radians(a_deg + 26)
                pts = [(gx + gr * math.cos(a0), gy + gr * math.sin(a0)), (gx + gr * math.cos(a1), gy + gr * math.sin(a1))]
                dc.line(pts, fill=border_rgb, width=8)
        else:
            pts = [(gx, gy - gr), (gx + gr * 0.95, gy + gr * 0.82), (gx - gr * 0.95, gy + gr * 0.82), (gx, gy - gr)]
            dc.line(pts, fill=border_rgb, width=8)
        draw_xanadui_row(dc, seq, S * 0.18, S * 0.58, S * 0.22, border_rgb, stroke_w=5, with_wheel=True)
        draw_xanadui_row(dh, seq, S * 0.18, S * 0.58, S * 0.22, 225, stroke_w=5, with_wheel=True)
        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.70
        rgh[:] = 0.28
        met[:] = 0.0
    return _fn


def _paint_archival_folio(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Open pre-Cataclysm reference folio w/ weathered ruled lines + Historians' ◉ ◌ △ & Xanadui glosses."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    dc = ImageDraw.Draw(im)
    dc.rectangle([16, 16, S - 16, S - 16], fill=(234, 220, 188), outline=(146, 114, 72), width=8)
    dc.line([(S // 2, 20), (S // 2, S - 20)], fill=(120, 92, 58), width=6)
    # Left page: faded pre-Cataclysm technical lines + schematic box
    draw_stencil_text(dc, "SPEC-04", S * 0.08, S * 0.10, S * 0.065, (92, 82, 70), stroke_w=3)
    dc.rectangle([int(S * 0.08), int(S * 0.22), int(S * 0.42), int(S * 0.48)], outline=(96, 86, 74), width=3)
    dc.ellipse([int(S * 0.16), int(S * 0.26), int(S * 0.34), int(S * 0.44)], outline=(96, 86, 74), width=3)
    for ry in range(int(S * 0.56), int(S * 0.86), int(S * 0.07)):
        dc.line([(int(S * 0.08), ry), (int(S * 0.43), ry)], fill=(112, 98, 82), width=3)
    # Right page: Xanadui Sound-Grid monk glosses + saffron ◉ / △ marks
    for idx_r, ry in enumerate([S * 0.14, S * 0.38, S * 0.62]):
        draw_xanadui_row(dc, [("x", "ā", None), ("n", "a", None), ("s", "i", None)], S * 0.55, ry, S * 0.14, (58, 26, 24), stroke_w=3, with_wheel=False)
        mx, my = S * 0.89, ry + S * 0.07
        if idx_r % 2 == 0:
            dc.ellipse([mx - 12, my - 12, mx + 12, my + 12], outline=(196, 108, 24), width=3)
            dc.ellipse([mx - 4, my - 4, mx + 4, my + 4], fill=(196, 108, 24))
        else:
            dc.line([(mx, my - 12), (mx + 12, my + 10), (mx - 12, my + 10), (mx, my - 12)], fill=(196, 108, 24), width=3)
    alb[:] = np.asarray(im, np.float32) / 255.0
    rgh[:] = 0.72
    met[:] = 0.0


def _paint_yuni_lodge_lintel(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """27-letter Yuni Gate-Capital carved stone & cobalt/gold lintel ('YUNI · AGGONMEKKI & LABBO', 0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    cobalt = (26, 74, 138)
    emerald = (28, 128, 96)
    gold = (228, 182, 56)
    dc.rectangle([14, 24, S - 14, S - 24], outline=cobalt, width=16)
    dc.rectangle([34, 44, S - 34, S - 44], outline=emerald, width=8)
    dh.rectangle([14, 24, S - 14, S - 24], outline=215, width=16)
    draw_stencil_text(dc, "YUNI · & · LABBO", S * 0.07, S * 0.16, S * 0.24, cobalt, stroke_w=max(6, S // 76))
    draw_stencil_text(dh, "YUNI · & · LABBO", S * 0.07, S * 0.16, S * 0.24, 72, stroke_w=max(6, S // 76))
    draw_stencil_text(dc, "AGGONMEKKI", S * 0.12, S * 0.56, S * 0.23, gold, stroke_w=max(6, S // 76))
    draw_stencil_text(dh, "AGGONMEKKI", S * 0.12, S * 0.56, S * 0.23, 220, stroke_w=max(6, S // 76))
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85
    rgh[:] = 0.48
    met[:] = 0.0


def _paint_geomantic_compass_floor(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Carved travertine & inlaid brass/cobalt/emerald 16-point geomantic compass rose floor (0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    mm = Image.new("L", (S, S), 0)
    dc, dh, dm = ImageDraw.Draw(im), ImageDraw.Draw(hm), ImageDraw.Draw(mm)
    cx, cy = S * 0.5, S * 0.5
    gold = (212, 168, 58)
    cobalt = (30, 82, 148)
    emerald = (32, 132, 98)
    for r_f, col, mw in [(0.46, cobalt, 0), (0.39, gold, 225), (0.28, emerald, 0), (0.14, gold, 230)]:
        rr = S * r_f
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=col, width=10)
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=195, width=10)
        if mw > 0:
            dm.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=mw, width=10)
    for k in range(16):
        a = k * TAU / 16.0
        r_tip = S * (0.45 if k % 2 == 0 else 0.36)
        a_l, a_r = a - 0.09, a + 0.09
        pts = [
            (cx + S * 0.14 * math.cos(a_l), cy + S * 0.14 * math.sin(a_l)),
            (cx + r_tip * math.cos(a), cy + r_tip * math.sin(a)),
            (cx + S * 0.14 * math.cos(a_r), cy + S * 0.14 * math.sin(a_r)),
        ]
        dc.polygon(pts, fill=gold if k % 2 == 0 else cobalt)
        if k % 2 == 0:
            dm.polygon(pts, fill=220)
        dh.polygon(pts, outline=210)
    alb[:] = np.asarray(im, np.float32) / 255.0
    met[:] = np.asarray(mm, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.80
    rgh[:] = np.where(met > 0.5, 0.32, 0.52)


def _paint_xanadui_banner(bg_rgb: Tuple[int, int, int], trim_rgb: Tuple[int, int, int], seq: List[Tuple[str, Optional[str], Optional[str]]]):
    """Silk standard / sutra / carpet border with 8-spoked wheel & Xanadui Sound-Grid aksaras (0 English!)."""
    def _fn(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        mm = Image.new("L", (S, S), 0)
        dc, dh, dm = ImageDraw.Draw(im), ImageDraw.Draw(hm), ImageDraw.Draw(mm)
        # Rich woven ground tint blend
        ov = Image.new("RGB", (S, S), bg_rgb)
        im = Image.blend(im, ov, 0.72)
        dc = ImageDraw.Draw(im)
        dc.rectangle([20, 20, S - 20, S - 20], outline=trim_rgb, width=14)
        dm.rectangle([20, 20, S - 20, S - 20], outline=210, width=14)
        draw_endless_knot_band(dc, 36, 92, S, trim_rgb, stroke_w=5)
        draw_endless_knot_band(dc, S - 92, S - 36, S, trim_rgb, stroke_w=5)
        draw_eight_wheel(dc, S * 0.5, S * 0.34, S * 0.14, trim_rgb, width=7)
        draw_eight_wheel(dm, S * 0.5, S * 0.34, S * 0.14, 225, width=7)
        draw_eight_wheel(dh, S * 0.5, S * 0.34, S * 0.14, 225, width=7)
        draw_xanadui_row(dc, seq, S * 0.14, S * 0.56, S * 0.20, trim_rgb, stroke_w=6, with_wheel=True)
        draw_xanadui_row(dh, seq, S * 0.14, S * 0.56, S * 0.20, 225, stroke_w=6, with_wheel=True)
        draw_xanadui_row(dm, seq, S * 0.14, S * 0.56, S * 0.20, 210, stroke_w=6, with_wheel=True)
        alb[:] = np.asarray(im, np.float32) / 255.0
        met[:] = np.asarray(mm, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.70
        rgh[:] = np.where(met > 0.5, 0.34, 0.68)
    return _fn


def _paint_bilingual_salvage_tag(eng_code: str, plate_metal: bool = True):
    """Salvaged pre-Cataclysm technical stencil ('SYNC / DRIFT' or 'MOD-IV') + Xanadui monk calibration tag."""
    def _fn(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        mm = Image.new("L", (S, S), 225 if plate_metal else 0)
        dc, dh, dm = ImageDraw.Draw(im), ImageDraw.Draw(hm), ImageDraw.Draw(mm)
        dc.rectangle([16, 16, S - 16, S - 16], outline=(58, 44, 28), width=12)
        dh.rectangle([16, 16, S - 16, S - 16], outline=210, width=12)
        draw_stencil_text(dc, eng_code, S * 0.08, S * 0.14, S * 0.22, (42, 36, 30), stroke_w=6)
        draw_stencil_text(dh, eng_code, S * 0.08, S * 0.14, S * 0.22, 80, stroke_w=6)
        # Handwritten parchment Xanadui calibration seal strip pasted below
        dc.rectangle([int(S * 0.08), int(S * 0.50), int(S * 0.92), int(S * 0.86)], fill=(236, 220, 182), outline=(168, 52, 36), width=6)
        dm.rectangle([int(S * 0.08), int(S * 0.50), int(S * 0.92), int(S * 0.86)], fill=0)
        draw_xanadui_row(
            dc,
            [("t", "i", XAN_RET), ("y", "o", None), ("d", "i", XAN_RET), ("g", "ā", None)],
            S * 0.12, S * 0.55, S * 0.23, (142, 32, 28), stroke_w=5, with_wheel=True,
        )
        alb[:] = np.asarray(im, np.float32) / 255.0
        met[:] = np.asarray(mm, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.75
        rgh[:] = np.where(met > 0.5, 0.34, 0.72)
    return _fn


def _paint_sutra_crate_stamp(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Pure Xanadui Order 8-spoked sigil + Sound-Grid sutra dispatch stencil on seasoned cedar (0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    crimson = (146, 28, 28)
    ink = (38, 22, 20)
    dc.rectangle([22, 22, S - 22, S - 22], outline=crimson, width=12)
    draw_eight_wheel(dc, S * 0.5, S * 0.34, S * 0.16, crimson, width=8)
    draw_eight_wheel(dh, S * 0.5, S * 0.34, S * 0.16, 90, width=8)
    draw_xanadui_row(
        dc,
        [("d", "o", XAN_RET), ("s", "u", None), ("t", "ā", None), ("r", None, None)],
        S * 0.12, S * 0.58, S * 0.22, ink, stroke_w=6, with_wheel=True,
    )
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.65
    rgh[:] = 0.68
    met[:] = 0.0


def build_material_specs() -> Dict[str, PBRMatSpec]:
    return {
        # Timbers & Lacquers
        "mahogany": PBRMatSpec("mahogany", "wood.mahogany", tint=(0.44, 0.22, 0.14), keep=0.40, rough_bias=-0.06, tile_m=0.85),
        "rosewood": PBRMatSpec("rosewood", "wood.carved.reddish", tint=(0.38, 0.16, 0.12), keep=0.42, rough_bias=-0.08, tile_m=0.75),
        "crimson_lacquer": PBRMatSpec("crimson_lacquer", "wood.lacquer.crimson", tint=(0.66, 0.12, 0.11), keep=0.45, rough_bias=-0.16, tile_m=0.80),
        "walnut_timber": PBRMatSpec("walnut_timber", "wood.timber", tint=(0.46, 0.31, 0.19), keep=0.45, rough_bias=0.0, tile_m=1.10),
        "cedar_crate": PBRMatSpec("cedar_crate", "wood.cedar.moorish", tint=(0.62, 0.42, 0.25), keep=0.45, rough_bias=0.02, tile_m=0.70),
        "weathered_plank": PBRMatSpec("weathered_plank", "wood.weathered_brown_planks", tint=(0.50, 0.38, 0.26), keep=0.50, rough_bias=0.05, tile_m=1.20),
        # Metals (strict metallic >= 0.86)
        "brass_polished": PBRMatSpec("brass_polished", "metal.gold", tint=(0.88, 0.69, 0.28), keep=0.32, rough_bias=-0.12, metallic=0.91, tile_m=0.65),
        "cast_bronze": PBRMatSpec("cast_bronze", "metal.bronze.cast", tint=(0.72, 0.48, 0.24), keep=0.42, rough_bias=-0.04, metallic=0.89, tile_m=0.75),
        "copper_spun": PBRMatSpec("copper_spun", "metal.copper.mantra", tint=(0.84, 0.45, 0.25), keep=0.38, rough_bias=-0.08, metallic=0.90, tile_m=0.65),
        "iron_riveted": PBRMatSpec("iron_riveted", "metal.steel.hammered", tint=(0.36, 0.39, 0.42), keep=0.45, rough_bias=0.02, metallic=0.88, tile_m=0.90),
        "paktong_alloy": PBRMatSpec("paktong_alloy", "metal.paktong.brushed", tint=(0.68, 0.74, 0.76), keep=0.40, rough_bias=-0.08, metallic=0.90, tile_m=0.65),
        # Stone, Plaster, Mosaic & Ceramics
        "granite_ashlar": PBRMatSpec("granite_ashlar", "rock.granite.tor", tint=(0.56, 0.55, 0.53), keep=0.52, rough_bias=0.04, tile_m=1.25),
        "basalt_dark": PBRMatSpec("basalt_dark", "stone.basalt.polished", tint=(0.24, 0.25, 0.28), keep=0.45, rough_bias=-0.08, tile_m=0.80),
        "ochre_plaster": PBRMatSpec("ochre_plaster", "plaster.ochre", tint=(0.86, 0.68, 0.38), keep=0.48, rough_bias=0.04, tile_m=1.80),
        "trencadis_mosaic": PBRMatSpec("trencadis_mosaic", "mosaic.trencadis", tint=(0.22, 0.56, 0.72), keep=0.68, rough_bias=-0.12, tile_m=0.95),
        "terracotta_dome": PBRMatSpec("terracotta_dome", "ceramic.terracotta", tint=(0.76, 0.42, 0.26), keep=0.48, rough_bias=0.0, tile_m=1.10),
        "travertine_stone": PBRMatSpec("travertine_stone", "stone.travertine", tint=(0.82, 0.76, 0.64), keep=0.50, rough_bias=0.0, tile_m=1.40),
        "porcelain_white": PBRMatSpec("porcelain_white", "ceramic.mask.porcelain", tint=(0.94, 0.94, 0.92), keep=0.35, rough_bias=-0.18, tile_m=0.45),
        "celadon_glaze": PBRMatSpec("celadon_glaze", "ceramic.celadon.crackle", tint=(0.64, 0.80, 0.72), keep=0.52, rough_bias=-0.14, tile_m=0.45),
        "bakelite_dark": PBRMatSpec("bakelite_dark", "plastic.moulded", tint=(0.16, 0.13, 0.12), keep=0.30, rough_bias=-0.14, tile_m=0.55),
        "quartz_glass": PBRMatSpec("quartz_glass", "glass.moonglass", tint=(0.76, 0.92, 0.96), keep=0.40, rough_bias=-0.22, tile_m=0.45),
        "emerald_phial": PBRMatSpec("emerald_phial", "glass.moonglass", tint=(0.24, 0.88, 0.62), keep=0.32, rough_bias=-0.22, emissive_factor=[0.14, 0.58, 0.38], tile_m=0.35),
        # Cloths, Carpets, Rope, Paper & Trade Goods
        "tent_cotton": PBRMatSpec("tent_cotton", "cloth.canvas.tent", tint=(0.93, 0.90, 0.83), keep=0.42, rough_bias=0.06, tile_m=1.20),
        "saffron_brocade": PBRMatSpec("saffron_brocade", "cloth.silk.golden_cable", tint=(0.90, 0.58, 0.14), keep=0.42, rough_bias=-0.04, tile_m=0.75),
        "crimson_brocade": PBRMatSpec("crimson_brocade", "cloth.brocade.damask", tint=(0.74, 0.14, 0.16), keep=0.42, rough_bias=-0.02, tile_m=0.75),
        "turquoise_silk": PBRMatSpec("turquoise_silk", "cloth.silk.slub", tint=(0.16, 0.66, 0.72), keep=0.38, rough_bias=-0.06, tile_m=0.75),
        "temple_carpet": PBRMatSpec("temple_carpet", "cloth.rug.temple", tint=(0.84, 0.44, 0.14), keep=0.58, rough_bias=0.06, tile_m=1.10),
        "burlap_sack": PBRMatSpec("burlap_sack", "cloth.weave.burlap", tint=(0.78, 0.68, 0.48), keep=0.48, rough_bias=0.08, tile_m=0.60),
        "hemp_rope": PBRMatSpec("hemp_rope", "fibre.rope.twist", tint=(0.74, 0.60, 0.38), keep=0.48, rough_bias=0.06, tile_m=0.35),
        "leather_tack": PBRMatSpec("leather_tack", "leather.cuir_bouilli", tint=(0.42, 0.25, 0.15), keep=0.45, rough_bias=0.0, tile_m=0.55),
        "parchment_pecha": PBRMatSpec("parchment_pecha", "paper.parchment", tint=(0.90, 0.83, 0.67), keep=0.45, rough_bias=0.04, tile_m=0.45),
        "wax_crimson": PBRMatSpec("wax_crimson", "wax.candle", tint=(0.76, 0.16, 0.14), keep=0.35, rough_bias=-0.08, tile_m=0.30),
        "yak_butter": PBRMatSpec("yak_butter", "wax.candle", tint=(0.94, 0.82, 0.42), keep=0.35, rough_bias=-0.10, tile_m=0.30),
        "water_trough": PBRMatSpec("water_trough", "glass.frosted", tint=(0.30, 0.54, 0.62), keep=0.30, rough_bias=-0.24, tile_m=0.80),
        # Emissive Light Sources
        "ember_glow": PBRMatSpec("ember_glow", "wax.candle", tint=(1.0, 0.46, 0.12), keep=0.20, rough_bias=-0.15, emissive_factor=[2.2, 0.85, 0.18], tile_m=0.35),
        "butter_flame": PBRMatSpec("butter_flame", "wax.candle", tint=(1.0, 0.78, 0.28), keep=0.18, rough_bias=-0.20, emissive_factor=[2.5, 1.65, 0.42], tile_m=0.25),
        "amber_beacon": PBRMatSpec("amber_beacon", "glass.moonglass", tint=(1.0, 0.42, 0.14), keep=0.22, rough_bias=-0.22, emissive_factor=[2.6, 0.78, 0.18], tile_m=0.35),
        "blue_flame": PBRMatSpec("blue_flame", "glass.moonglass", tint=(0.28, 0.78, 1.0), keep=0.22, rough_bias=-0.22, emissive_factor=[0.45, 1.75, 2.65], tile_m=0.35),
        # Non-tiling [0..1] Epigraphy, Dials, Trays, Banners & Plates
        "dial_anomaly": PBRMatSpec("dial_anomaly", "paper.parchment", tint=(0.92, 0.88, 0.76), keep=0.25, wrap_repeat=False, painter=_paint_anomaly_dial),
        "panel_radio": PBRMatSpec("panel_radio", "plastic.moulded", tint=(0.16, 0.14, 0.13), keep=0.20, wrap_repeat=False, painter=_paint_radio_faceplate),
        "tray_seen_gold": PBRMatSpec(
            "tray_seen_gold", "wood.lacquer.crimson", tint=(0.88, 0.68, 0.20), keep=0.18, wrap_repeat=False,
            painter=_paint_evidence_tray((204, 154, 38), (64, 36, 14), "seen", [("s", "i", None), ("n", None, None)]),
        ),
        "tray_said_azure": PBRMatSpec(
            "tray_said_azure", "wood.lacquer.crimson", tint=(0.18, 0.44, 0.76), keep=0.18, wrap_repeat=False,
            painter=_paint_evidence_tray((36, 96, 164), (228, 214, 176), "said", [("s", "e", None), ("q", "a", None)]),
        ),
        "tray_inferred_violet": PBRMatSpec(
            "tray_inferred_violet", "wood.lacquer.crimson", tint=(0.44, 0.22, 0.58), keep=0.18, wrap_repeat=False,
            painter=_paint_evidence_tray((96, 48, 128), (234, 206, 142), "inferred", [("t", "a", XAN_RET), ("r", "i", None)]),
        ),
        "folio_archival": PBRMatSpec("folio_archival", "paper.parchment", tint=(0.90, 0.84, 0.70), keep=0.25, wrap_repeat=False, painter=_paint_archival_folio),
        "lintel_yuni": PBRMatSpec("lintel_yuni", "stone.travertine", tint=(0.86, 0.78, 0.62), keep=0.35, wrap_repeat=False, painter=_paint_yuni_lodge_lintel),
        "compass_floor": PBRMatSpec("compass_floor", "stone.travertine", tint=(0.84, 0.78, 0.66), keep=0.38, wrap_repeat=False, painter=_paint_geomantic_compass_floor),
        "banner_fealty": PBRMatSpec(
            "banner_fealty", "cloth.brocade.damask", tint=(0.72, 0.12, 0.14), keep=0.35, wrap_repeat=False,
            painter=_paint_xanadui_banner((148, 24, 28), (238, 192, 68), [("s", "u", None), ("l", None, None), ("t", "ā", XAN_RET), ("n", None, None)]),
        ),
        "banner_esteem": PBRMatSpec(
            "banner_esteem", "cloth.silk.slub", tint=(0.14, 0.62, 0.68), keep=0.35, wrap_repeat=False,
            painter=_paint_xanadui_banner((28, 128, 144), (240, 208, 96), [("x", "ā", None), ("n", "a", None), ("d", "u", XAN_RET)]),
        ),
        "tag_procrastinator": PBRMatSpec("tag_procrastinator", "metal.gold", tint=(0.86, 0.68, 0.30), keep=0.28, metallic=0.88, wrap_repeat=False, painter=_paint_bilingual_salvage_tag("SYNC / 01", True)),
        "tag_deviser_crate": PBRMatSpec("tag_deviser_crate", "metal.paktong.brushed", tint=(0.72, 0.76, 0.78), keep=0.28, metallic=0.88, wrap_repeat=False, painter=_paint_bilingual_salvage_tag("MOD-04", True)),
        "stamp_sutra_crate": PBRMatSpec("stamp_sutra_crate", "wood.cedar.moorish", tint=(0.66, 0.46, 0.28), keep=0.38, wrap_repeat=False, painter=_paint_sutra_crate_stamp),
    }


# ==============================================================================
# 3. KIT 1: OPERATIONS WING (`godot/data/oidong/longsong_ops_kit.glb`)
# ==============================================================================

def build_ops_anomaly_meter(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """LizardmenAnomalyMeter (1.80 x 1.20 x 2.35 m): Mahogany & brass isolation pier combining
    'the needle, the chime, the slow pendulum', Socket_EmberGlow, OpsAnomalyCollider-convcolonly."""
    b = MultiMatMeshBuilder("OpsAnomalyBody", mats)
    # 1. Stepped granite & brass-leveled isolation plinth (1.80 x 1.20 m exact base at y = 0.000 m)
    b.add_box("granite_ashlar", (1.80, 0.16, 1.20), (0.0, 0.08, 0.0))
    b.add_box("mahogany", (1.62, 0.12, 1.04), (0.0, 0.22, 0.0))
    for sx in (-0.76, +0.76):
        for sz in (-0.48, +0.48):
            b.add_cylinder("brass_polished", 0.055, 0.045, 0.08, n_seg=12, center=(sx, 0.18, sz))

    # 2. Twin carved mahogany pier columns (x = +-0.64 m) + recessed rear spine (z = -0.22 m)
    for sx in (-0.64, +0.64):
        b.add_box("mahogany", (0.22, 1.66, 0.34), (sx, 1.11, -0.04))
        b.add_box("brass_polished", (0.25, 0.06, 0.37), (sx, 0.36, -0.04))
        b.add_box("brass_polished", (0.25, 0.06, 0.37), (sx, 1.88, -0.04))
    b.add_box("mahogany", (1.10, 1.56, 0.14), (0.0, 1.06, -0.24))
    # Crown entablature + pediment reaching exact y = 2.35 m
    b.add_box("mahogany", (1.68, 0.24, 0.56), (0.0, 2.04, -0.02))
    b.add_box("brass_polished", (1.72, 0.05, 0.60), (0.0, 2.18, -0.02))
    b.add_cylinder("brass_polished", 0.38, 0.38, 0.16, n_seg=24, axis="z", center=(0.0, 1.92, 0.06))
    b.add_cylinder("mahogany", 0.28, 0.08, 0.17, n_seg=16, center=(0.0, 2.265, -0.02))

    # 3. Quartz-glass & brass dial face at z = +0.165 (english scale + Xanadui monk notes)
    b.add_quad_panel("dial_anomaly", 0.62, 0.62, center=(0.0, 1.92, 0.155))
    b.add_torus("brass_polished", 0.33, 0.028, n_maj=24, n_min=10, axis="z", offset=(0.0, 1.92, 0.16))

    # 4. Left chime gantry bracket + right brass ember lamp bowl
    b.add_box("brass_polished", (0.38, 0.04, 0.28), (-0.34, 1.68, 0.16))
    b.add_tube_between("brass_polished", (0.64, 1.14, 0.14), (0.64, 1.14, 0.36), 0.022, 0.018, n_seg=10)
    b.add_lathe("brass_polished", [(0.0, 1.12), (0.08, 1.13), (0.11, 1.20), (0.06, 1.22)], n_seg=14, offset=(0.64, 0.0, 0.36))
    b.add_sphere("ember_glow", 0.045, center=(0.64, 1.22, 0.36), n_seg=12, n_rings=6)
    # Front brass guard rail keeping operators clear while framing the pendulum bay
    for sx in (-0.64, +0.64):
        b.add_cylinder("brass_polished", 0.024, 0.024, 0.44, n_seg=10, center=(sx, 0.50, 0.44))
    b.add_tube_between("brass_polished", (-0.64, 0.70, 0.44), (0.64, 0.70, 0.44), 0.020, 0.020, n_seg=10)

    # Child Pivot_FixedNeedle (>= 5.5 cm proud of dial plate at z = +0.22!)
    needle_vis = MultiMatMeshBuilder("OpsFixedNeedleMesh", mats)
    needle_vis.add_cylinder("brass_polished", 0.028, 0.022, 0.04, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))
    needle_vis.add_tube_between("copper_spun", (0.0, -0.06, 0.01), (0.0, +0.21, 0.01), 0.012, 0.003, n_seg=8)

    # Child Pivot_ChimeRack at (-0.38, 1.64, 0.22) (tuned bronze bell clearing pier & pendulum by >= 12 cm)
    chime_vis = MultiMatMeshBuilder("OpsChimeBellMesh", mats)
    chime_vis.add_tube_between("brass_polished", (0.0, 0.0, 0.0), (0.0, -0.08, 0.0), 0.008, 0.008, n_seg=8)
    chime_vis.add_lathe(
        "cast_bronze",
        [(0.02, -0.07), (0.075, -0.10), (0.095, -0.22), (0.125, -0.30), (0.105, -0.30), (0.075, -0.20)],
        n_seg=18,
    )

    # Sibling Pivot_ChimeStriker at (-0.17, 1.64, 0.22) (striker_z swings -Z toward bell rim w/ >= 5 cm clearance!)
    striker_vis = MultiMatMeshBuilder("OpsChimeStrikerMesh", mats)
    striker_vis.add_tube_between("brass_polished", (0.0, 0.0, 0.0), (0.0, -0.25, 0.0), 0.008, 0.007, n_seg=8)
    striker_vis.add_cylinder("brass_polished", 0.022, 0.022, 0.055, n_seg=10, axis="x", center=(-0.015, -0.25, 0.0))

    # Child Pivot_SlowPendulum at (+0.18, 1.56, +0.22) (clears rear spine z=-0.17 by 39 cm, plinth y=0.28 by 26 cm!)
    pend_vis = MultiMatMeshBuilder("OpsSlowPendulumMesh", mats)
    for rx_off in (-0.024, 0.0, +0.024):
        pend_vis.add_tube_between("brass_polished", (rx_off, 0.0, 0.0), (rx_off, -0.88, 0.0), 0.007, 0.007, n_seg=8)
    pend_vis.add_cylinder("paktong_alloy", 0.145, 0.145, 0.065, n_seg=24, axis="z", center=(0.0, -0.88, 0.0))
    pend_vis.add_torus("brass_polished", 0.145, 0.016, n_maj=24, n_min=8, axis="z", offset=(0.0, -0.88, 0.0))

    return PropNodeSpec(
        "LizardmenAnomalyMeter",
        children=[
            PropNodeSpec("OpsAnomalyPierMesh", visual=b),
            PropNodeSpec("Pivot_FixedNeedle", visual=needle_vis, translation=(0.0, 1.92, 0.22)),
            PropNodeSpec(
                "Pivot_ChimeRack",
                visual=chime_vis,
                translation=(-0.38, 1.64, 0.22),
                children=[
                    PropNodeSpec("Pivot_ChimeStriker", visual=striker_vis, translation=(0.21, 0.0, 0.0)),
                ],
            ),
            PropNodeSpec("Pivot_SlowPendulum", visual=pend_vis, translation=(0.18, 1.56, 0.22)),
            PropNodeSpec("Socket_EmberGlow", translation=(0.64, 1.25, 0.36)),
            PropNodeSpec("OpsAnomalyCollider-convcolonly", collider=build_convex_box_collider((1.74, 2.30, 1.14), y0=0.0)),
        ],
    )


def build_ops_radio_mast(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """RadioAerialMast (4.80 x 4.80 x 14.0 m): Lattice mast, twin 4.6 m spun-copper sausage cage
    dipoles at y=7.5m & 11.8m, porcelain insulators, AerialBeaconBulb at y=13.8m."""
    b = MultiMatMeshBuilder("OpsMastBody", mats)
    # 4 corner guy-anchor granite blocks spanning exact 4.80 x 4.80 m footprint at y = 0.000 m
    for sx in (-1.0, +1.0):
        for sz in (-1.0, +1.0):
            ax, az = sx * 2.24, sz * 2.24
            b.add_box("granite_ashlar", (0.32, 0.22, 0.32), (ax, 0.11, az))
            b.add_cylinder("brass_polished", 0.03, 0.02, 0.18, n_seg=8, center=(ax, 0.28, az))
            # Guy wires to y = 7.2 m and y = 11.4 m
            hw7, hw11 = 0.42, 0.25
            b.add_tube_between("paktong_alloy", (ax, 0.32, az), (sx * hw7, 7.20, sz * hw7), 0.012, 0.012, n_seg=6)
            b.add_tube_between("paktong_alloy", (ax, 0.32, az), (sx * hw11, 11.40, sz * hw11), 0.010, 0.010, n_seg=6)

    # Central riveted lattice mast (base 1.40 x 1.40 m -> top 0.34 x 0.34 m at y = 13.45 m)
    b.add_box("granite_ashlar", (1.64, 0.24, 1.64), (0.0, 0.12, 0.0))
    n_bays = 8
    y_levels = np.linspace(0.20, 13.45, n_bays + 1)
    hw_levels = np.linspace(0.68, 0.17, n_bays + 1)
    for sx in (-1.0, +1.0):
        for sz in (-1.0, +1.0):
            pts = [(float(sx * hw_levels[k]), float(y_levels[k]), float(sz * hw_levels[k])) for k in range(n_bays + 1)]
            b.add_polyline_taper("iron_riveted", pts, 0.042, 0.022, n_seg=8)

    for k in range(n_bays):
        y0, y1 = float(y_levels[k]), float(y_levels[k + 1])
        w0, w1 = float(hw_levels[k]), float(hw_levels[k + 1])
        for s in (-1.0, +1.0):
            # Horizontal girts + X-diagonals on all 4 faces
            b.add_tube_between("iron_riveted", (-w1, y1, s * w1), (+w1, y1, s * w1), 0.018, 0.018, n_seg=6)
            b.add_tube_between("iron_riveted", (s * w1, y1, -w1), (s * w1, y1, +w1), 0.018, 0.018, n_seg=6)
            b.add_tube_between("iron_riveted", (-w0, y0, s * w0), (+w1, y1, s * w1), 0.014, 0.014, n_seg=6)
            b.add_tube_between("iron_riveted", (+w0, y0, s * w0), (-w1, y1, s * w1), 0.014, 0.014, n_seg=6)
            b.add_tube_between("iron_riveted", (s * w0, y0, -w0), (s * w1, y1, +w1), 0.014, 0.014, n_seg=6)
            b.add_tube_between("iron_riveted", (s * w0, y0, +w0), (s * w1, y1, -w1), 0.014, 0.014, n_seg=6)

    # Twin spun-copper sausage cage dipoles (4.60 m span at y = 7.50 m along X & y = 11.80 m along Z!)
    for yd, along_x in [(7.50, True), (11.80, False)]:
        # Yardarm cross-boom + white porcelain strain insulators
        if along_x:
            b.add_tube_between("iron_riveted", (-2.34, yd + 0.28, 0.0), (+2.34, yd + 0.28, 0.0), 0.024, 0.024, n_seg=8)
        else:
            b.add_tube_between("iron_riveted", (0.0, yd + 0.28, -2.34), (0.0, yd + 0.28, +2.34), 0.024, 0.024, n_seg=8)
        for end_s in (-1.0, +1.0):
            # Each half-dipole cage: inner feed insulator at 0.22 m -> outer insulator at 2.30 m (total 4.60 m!)
            p_in = end_s * 0.24
            p_out = end_s * 2.30
            for p_ins in (p_in, p_out):
                ic = (p_ins, yd, 0.0) if along_x else (0.0, yd, p_ins)
                b.add_cylinder("porcelain_white", 0.055, 0.055, 0.18, n_seg=12, axis="x" if along_x else "z", center=ic)
            # Spun-copper hoop spreaders
            for frac in (0.28, 0.62, 0.86):
                hp = p_in + (p_out - p_in) * frac
                hc = (hp, yd, 0.0) if along_x else (0.0, yd, hp)
                b.add_torus("copper_spun", 0.20, 0.014, n_maj=16, n_min=6, axis="x" if along_x else "z", offset=hc)
            # 6 cage aerial wires converging to the porcelain end insulators
            for wi in range(6):
                ang = wi * TAU / 6.0
                rc_y, rc_lat = 0.20 * math.sin(ang), 0.20 * math.cos(ang)
                h0, h1 = p_in + (p_out - p_in) * 0.22, p_in + (p_out - p_in) * 0.88
                if along_x:
                    pts_w = [(p_in, yd, 0.0), (h0, yd + rc_y, rc_lat), (h1, yd + rc_y, rc_lat), (p_out, yd, 0.0)]
                else:
                    pts_w = [(0.0, yd, p_in), (rc_lat, yd + rc_y, h0), (rc_lat, yd + rc_y, h1), (0.0, yd, p_out)]
                b.add_polyline_tube("copper_spun", pts_w, 0.008, n_seg=6)

    # Braided copper twin-lead feeder down mast + top lightning arrester spire reaching y = 14.00 m
    b.add_tube_between("copper_spun", (0.08, 0.35, 0.14), (0.08, 11.80, 0.14), 0.014, 0.014, n_seg=6)
    b.add_box("brass_polished", (0.42, 0.06, 0.42), (0.0, 13.48, 0.0))
    # Offset copper lightning arrester rod to exact y = 14.00 m (clearing beacon globe at center)
    b.add_tube_between("copper_spun", (0.16, 13.48, 0.16), (0.16, 14.00, 0.16), 0.018, 0.004, n_seg=8)

    # Named MeshInstance3D AerialBeaconBulb at y = 13.80 m
    bulb = MultiMatMeshBuilder("OpsAerialBulbGeom", mats)
    bulb.add_cylinder("brass_polished", 0.09, 0.07, 0.12, n_seg=14, center=(0.0, -0.22, 0.0))
    bulb.add_sphere("amber_beacon", 0.13, center=(0.0, 0.0, 0.0), n_seg=16, n_rings=10, scale_xyz=(0.88, 1.18, 0.88))
    bulb.add_torus("brass_polished", 0.145, 0.010, n_maj=16, n_min=6, axis="y", offset=(0.0, 0.0, 0.0))

    return PropNodeSpec(
        "RadioAerialMast",
        children=[
            PropNodeSpec("OpsMastMesh", visual=b),
            PropNodeSpec("AerialBeaconBulb", visual=bulb, translation=(0.0, 13.80, 0.0)),
            PropNodeSpec("OpsMastCollider-convcolonly", collider=build_convex_box_collider((1.62, 13.80, 1.62), y0=0.0)),
        ],
    )


def build_ops_radio_console(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """RadioConsole (1.25 x 2.40 x 2.15 m — X depth 1.25 m x Z width 2.40 m): Salvaged brass &
    Bakelite transceiver, English FREQ/GAIN/TX/RX + Xanadui tags, SignalVacuumTube, Morse key, headphones."""
    b = MultiMatMeshBuilder("OpsRadioConsoleBody", mats)
    # Rear transceiver cabinet (x in [-0.08, +0.625], z in [-1.20, +1.20], y in [0.000, 2.150])
    b.add_box("iron_riveted", (0.70, 0.12, 2.40), (0.275, 0.06, 0.0))
    b.add_box("bakelite_dark", (0.66, 1.94, 2.34), (0.275, 1.09, 0.0))
    b.add_box("brass_polished", (0.70, 0.09, 2.38), (0.275, 2.105, 0.0))

    # Operator mahogany desk ledge along -X front (x in [-0.625, -0.04], y = 0.76 m) + side stanchions to y = 0
    b.add_box("mahogany", (0.60, 0.06, 2.36), (-0.325, 0.75, 0.0))
    for sz in (-1.12, 0.0, +1.12):
        b.add_box("mahogany", (0.56, 0.72, 0.08), (-0.32, 0.36, sz))
        b.add_box("brass_polished", (0.60, 0.05, 0.12), (-0.32, 0.025, sz))

    # Three side-by-side etched Bakelite/brass radio faceplates facing -X operator front (x = -0.062)
    for sz in (-0.74, 0.0, +0.74):
        b.add_quad_panel("panel_radio", 0.68, 0.64, center=(-0.062, 1.16, sz), rot=rot_y(-0.5 * math.pi))
        # Physical Bakelite vernier tuning knobs projecting toward -X
        for dz_k in (-0.18, +0.18):
            b.add_cylinder("brass_polished", 0.055, 0.050, 0.035, n_seg=14, axis="x", center=(-0.08, 1.30, sz + dz_k))
            b.add_cylinder("bakelite_dark", 0.042, 0.036, 0.045, n_seg=14, axis="x", center=(-0.10, 1.30, sz + dz_k))

    # Open brass-framed upper vacuum-tube bay (y = 1.54..1.98 m) + 4 companion tubes (center slot holds SignalVacuumTube!)
    b.add_box("brass_polished", (0.06, 0.04, 2.24), (-0.05, 1.54, 0.0))
    b.add_box("brass_polished", (0.06, 0.04, 2.24), (-0.05, 1.98, 0.0))
    for tz in (-0.84, -0.42, +0.42, +0.84):
        b.add_cylinder("brass_polished", 0.052, 0.048, 0.06, n_seg=12, center=(0.06, 1.59, tz))
        b.add_cylinder("quartz_glass", 0.044, 0.038, 0.22, n_seg=14, center=(0.06, 1.73, tz))
        b.add_cylinder("ember_glow", 0.018, 0.016, 0.13, n_seg=10, center=(0.06, 1.72, tz))

    # Brass Morse telegraph key at (-0.34, 0.78, -0.32)
    b.add_box("mahogany", (0.22, 0.025, 0.14), (-0.34, 0.792, -0.32))
    b.add_tube_between("brass_polished", (-0.28, 0.82, -0.32), (-0.43, 0.835, -0.32), 0.010, 0.008, n_seg=8)
    b.add_cylinder("bakelite_dark", 0.026, 0.024, 0.018, n_seg=12, center=(-0.43, 0.845, -0.32))

    # Operator headphones + Xanadui callsign ledger at (-0.34, 0.78, +0.36)
    b.add_quad_panel("folio_archival", 0.34, 0.26, center=(-0.34, 0.784, +0.05), rot=rot_x(-0.5 * math.pi))
    for hz_off in (-0.09, +0.09):
        b.add_cylinder("bakelite_dark", 0.052, 0.048, 0.032, n_seg=14, axis="z", center=(-0.34, 0.82, 0.48 + hz_off))
    b.add_torus("brass_polished", 0.09, 0.010, n_maj=16, n_min=6, axis="x", arc0=0.0, arc1=math.pi, offset=(-0.34, 0.82, 0.48))

    # Braided cloth cables draped down side of rack
    b.add_polyline_tube(
        "hemp_rope",
        [(-0.34, 0.80, 0.56), (-0.54, 0.58, 0.74), (-0.42, 0.28, 0.96), (-0.08, 0.14, 1.12)],
        0.016,
        n_seg=8,
    )

    # Named MeshInstance3D SignalVacuumTube at (0.06, 1.73, 0.0)
    sig_tube = MultiMatMeshBuilder("OpsSignalTubeGeom", mats)
    sig_tube.add_cylinder("brass_polished", 0.062, 0.056, 0.07, n_seg=14, center=(0.0, -0.13, 0.0))
    sig_tube.add_sphere("amber_beacon", 0.058, center=(0.0, 0.02, 0.0), n_seg=14, n_rings=10, scale_xyz=(1.0, 2.1, 1.0))

    return PropNodeSpec(
        "RadioConsole",
        children=[
            PropNodeSpec("OpsRadioConsoleMesh", visual=b),
            PropNodeSpec("SignalVacuumTube", visual=sig_tube, translation=(0.06, 1.73, 0.0)),
            PropNodeSpec("OpsConsoleCollider-convcolonly", collider=build_convex_box_collider((1.22, 2.12, 2.36), y0=0.0)),
        ],
    )


def build_ops_cipher_desk(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """CipherTriageDesk (1.15 x 2.20 x 1.45 m — X depth 1.15 m x Z width 2.20 m): Carved rosewood
    pigeonhole rack, 3-color lacquer Xanadui trays (SEEN/SAID/INFERRED), brass cipher wheel, wax brazier, folio."""
    b = MultiMatMeshBuilder("OpsCipherDeskBody", mats)
    # 6 turned rosewood legs resting at exact y = 0.000 m + stretcher rails + desktop (1.15 x 2.20 m at y = 0.78 m)
    for sx in (-0.51, +0.51):
        for sz in (-1.03, 0.0, +1.03):
            b.add_cylinder("brass_polished", 0.044, 0.040, 0.06, n_seg=10, center=(sx, 0.03, sz))
            b.add_cylinder("rosewood", 0.042, 0.048, 0.70, n_seg=12, center=(sx, 0.41, sz))
    b.add_box("rosewood", (1.02, 0.05, 2.08), (0.0, 0.22, 0.0))
    b.add_box("rosewood", (1.15, 0.07, 2.20), (0.0, 0.775, 0.0))

    # Carved rosewood 2-tier pigeonhole dispatch gallery along +X back (x in [+0.17, +0.57], y = 0.81..1.45 m)
    b.add_box("rosewood", (0.39, 0.64, 2.16), (0.37, 1.13, 0.0))
    b.add_box("brass_polished", (0.41, 0.03, 2.18), (0.37, 1.435, 0.0))
    # Pigeonhole dividers & rolled parchment scrolls facing -X
    for pz in np.linspace(-0.92, +0.92, 7):
        b.add_box("mahogany", (0.36, 0.56, 0.025), (0.35, 1.11, float(pz)))
        b.add_cylinder("parchment_pecha", 0.028, 0.028, 0.26, n_seg=10, axis="x", center=(0.24, 0.96, float(pz) + 0.08))
        b.add_cylinder("parchment_pecha", 0.025, 0.025, 0.24, n_seg=10, axis="x", center=(0.24, 1.24, float(pz) - 0.06))
    b.add_box("mahogany", (0.38, 0.028, 2.12), (0.35, 1.12, 0.0))

    # 3-Color Lacquer Evidence Trays (SEEN gold / SAID azure / INFERRED violet — pure Xanadui script!)
    trays = [
        (-0.42, "tray_seen_gold", "brass_polished"),
        (-0.04, "tray_said_azure", "turquoise_silk"),
        (+0.34, "tray_inferred_violet", "crimson_lacquer"),
    ]
    for tz, tray_mat, rim_mat in trays:
        b.add_box(rim_mat, (0.36, 0.045, 0.28), (-0.22, 0.832, tz))
        b.add_quad_panel(tray_mat, 0.31, 0.23, center=(-0.22, 0.857, tz), rot=rot_x(-0.5 * math.pi) @ rot_z(-0.5 * math.pi))

    # Brass cipher wheel cylinder at (-0.22, 0.90, +0.68)
    for dz_t in (-0.12, +0.12):
        b.add_box("brass_polished", (0.08, 0.16, 0.025), (-0.22, 0.89, 0.68 + dz_t))
    b.add_cylinder("brass_polished", 0.062, 0.062, 0.21, n_seg=20, axis="z", center=(-0.22, 0.92, 0.68))
    for dk in range(7):
        b.add_torus("copper_spun", 0.063, 0.005, n_maj=18, n_min=6, axis="z", offset=(-0.22, 0.92, 0.59 + dk * 0.03))

    # Wax seal stamp & miniature warming brazier at (-0.24, 0.81, +0.94)
    b.add_lathe("cast_bronze", [(0.0, 0.81), (0.065, 0.82), (0.075, 0.88), (0.055, 0.90)], n_seg=14, offset=(-0.24, 0.0, 0.94))
    b.add_sphere("ember_glow", 0.035, center=(-0.24, 0.90, 0.94), n_seg=10, n_rings=6)
    b.add_cylinder("brass_polished", 0.022, 0.014, 0.09, n_seg=10, center=(-0.38, 0.855, 0.92))
    b.add_box("wax_crimson", (0.09, 0.018, 0.025), (-0.38, 0.82, 0.84))

    # Open pre-Cataclysm reference folio at (-0.24, 0.815, -0.82)
    b.add_quad_panel("folio_archival", 0.36, 0.28, center=(-0.24, 0.816, -0.82), rot=rot_x(-0.5 * math.pi) @ rot_z(-0.5 * math.pi))

    return PropNodeSpec(
        "CipherTriageDesk",
        children=[
            PropNodeSpec("OpsCipherDeskMesh", visual=b),
            PropNodeSpec("OpsCipherCollider-convcolonly", collider=build_convex_box_collider((1.12, 1.42, 2.16), y0=0.0)),
        ],
    )


# ==============================================================================
# 4. KIT 2: SHINGKHA GEOMANCERS' LODGE (`godot/data/oidong/shingkha_geomancers_lodge.glb`)
# ==============================================================================

def build_shingkha_geomancers_lodge(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """ShingkhaGeomancersLodge (11.5 x 9.0 x 8.4 m w/ -0.25 m foundation skirt for valley slope):
    Ochre-plaster Yuni pavilion, cobalt/emerald trencadis frieze, carved geomantic compass floor,
    pendentive dome w/ Pivot_AstrolabeRing, hanging sighting plumbs, Yuni 27-letter lintel, Socket_BlueFlame."""
    b = MultiMatMeshBuilder("ShingkhaLodgeBody", mats)

    # 1. Foundation skirt from y = -0.250 m to +0.160 m (exact 11.50 x 9.00 m outer footprint!)
    b.add_box("granite_ashlar", (11.50, 0.41, 9.00), (0.0, -0.045, 0.0))
    b.add_box("travertine_stone", (10.70, 0.08, 8.20), (0.0, 0.18, 0.0))
    # Carved stone 16-point geomantic compass floor disk at y = 0.225 m (walkable!)
    b.add_quad_panel("compass_floor", 5.80, 5.80, center=(0.0, 0.226, 0.0), rot=rot_x(-0.5 * math.pi))

    # 2. Four massive ochre-plaster Yuni corner piers + parabolic arch spandrels (open walkable arches!)
    pier_positions = [(-4.45, -3.25), (+4.45, -3.25), (-4.45, +3.25), (+4.45, +3.25)]
    for px, pz in pier_positions:
        b.add_box("granite_ashlar", (1.60, 0.56, 1.60), (px, 0.48, pz))
        b.add_box("ochre_plaster", (1.42, 3.60, 1.42), (px, 2.52, pz))
        b.add_box("trencadis_mosaic", (1.52, 0.28, 1.52), (px, 4.18, pz))

    # Stepped arch voussoirs spanning front/back (+-Z) and left/right (+-X) leaving wide clear 3.9 m high portals
    for sz in (-3.25, +3.25):
        for k in range(9):
            a0 = math.pi * (k / 9.0)
            a1 = math.pi * ((k + 1) / 9.0)
            x0, y0 = -3.75 * math.cos(a0), 2.35 + 1.65 * math.sin(a0)
            x1, y1 = -3.75 * math.cos(a1), 2.35 + 1.65 * math.sin(a1)
            b.add_tube_between("ochre_plaster", (x0, y0, sz), (x1, y1, sz), 0.26, 0.26, n_seg=8)
    for sx in (-4.45, +4.45):
        for k in range(9):
            a0 = math.pi * (k / 9.0)
            a1 = math.pi * ((k + 1) / 9.0)
            z0, y0 = -2.55 * math.cos(a0), 2.35 + 1.55 * math.sin(a0)
            z1, y1 = -2.55 * math.cos(a1), 2.35 + 1.55 * math.sin(a1)
            b.add_tube_between("ochre_plaster", (sx, y0, z0), (sx, y1, z1), 0.26, 0.26, n_seg=8)

    # 3. Cobalt/emerald trencadis mosaic frieze & cornice entablature (y = 4.25..5.05 m)
    b.add_box("ochre_plaster", (10.50, 0.26, 8.00), (0.0, 4.38, 0.0))
    b.add_box("trencadis_mosaic", (10.68, 0.48, 8.18), (0.0, 4.74, 0.0))
    b.add_box("travertine_stone", (10.96, 0.18, 8.46), (0.0, 5.06, 0.0))

    # Yuni 27-letter Gate-Capital carved lintel proudly mounted on +Z & -Z arch entablatures (0 English!)
    b.add_quad_panel("lintel_yuni", 4.60, 0.62, center=(0.0, 4.68, +4.12))
    b.add_quad_panel("lintel_yuni", 4.60, 0.62, center=(0.0, 4.68, -4.12), rot=rot_y(math.pi))

    # 4. Octagonal tambour + pendentive terracotta/ochre dome (y = 5.14..7.02 m)
    b.add_cylinder("ochre_plaster", 3.45, 3.32, 0.72, n_seg=16, center=(0.0, 5.50, 0.0))
    b.add_cylinder("trencadis_mosaic", 3.40, 3.36, 0.24, n_seg=16, center=(0.0, 5.92, 0.0))
    dome_prof = [
        (3.32, 6.02),
        (3.12, 6.36),
        (2.62, 6.68),
        (1.78, 6.90),
        (0.68, 7.00),
        (0.0, 7.04),
    ]
    b.add_lathe("terracotta_dome", dome_prof, n_seg=24)
    b.add_cylinder("brass_polished", 0.36, 0.22, 0.16, n_seg=16, center=(0.0, 7.12, 0.0))

    # 5. Hanging brass sighting plumbs inside +Z and +-X archways (above head height y = 2.65..3.95 m!)
    for px_s, pz_s in [(-1.65, +3.25), (+1.65, +3.25), (0.0, -3.25)]:
        b.add_tube_between("brass_polished", (px_s, 4.10, pz_s), (px_s, 2.86, pz_s), 0.008, 0.008, n_seg=6)
        b.add_lathe(
            "brass_polished",
            [(0.0, 2.62), (0.065, 2.80), (0.055, 2.86), (0.0, 2.88)],
            n_seg=14,
            offset=(px_s, 0.0, pz_s),
        )

    # 6. Central geomancer blue-flame fumarole brazier bowl on compass hub
    b.add_cylinder("travertine_stone", 0.56, 0.46, 0.48, n_seg=12, center=(0.0, 0.46, 0.0))
    b.add_lathe("cast_bronze", [(0.0, 0.68), (0.48, 0.72), (0.54, 0.88), (0.42, 0.90)], n_seg=16)
    b.add_sphere("blue_flame", 0.22, center=(0.0, 0.98, 0.0), n_seg=14, n_rings=8, scale_xyz=(1.0, 1.35, 1.0))

    # Child Pivot_AstrolabeRing crowning dome at y = 7.73 m (reaches exact top y = 8.15 m -> 8.40 m total H w/ >= 11 cm clearance!)
    astro_vis = MultiMatMeshBuilder("ShingkhaAstrolabeMesh", mats)
    astro_vis.add_torus("brass_polished", 0.395, 0.025, n_maj=24, n_min=8, axis="z")
    astro_vis.add_torus("brass_polished", 0.34, 0.021, n_maj=24, n_min=8, axis="x")
    astro_vis.add_torus("copper_spun", 0.28, 0.017, n_maj=20, n_min=8, axis="y")
    astro_vis.add_tube_between("brass_polished", (-0.38, 0.0, 0.0), (+0.38, 0.0, 0.0), 0.012, 0.012, n_seg=8)
    astro_vis.add_sphere("quartz_glass", 0.080, center=(0.0, 0.0, 0.0), n_seg=12, n_rings=8)

    return PropNodeSpec(
        "ShingkhaGeomancersLodge",
        children=[
            PropNodeSpec("ShingkhaLodgeMesh", visual=b),
            PropNodeSpec("Pivot_AstrolabeRing", visual=astro_vis, translation=(0.0, 7.73, 0.0)),
            PropNodeSpec("Socket_BlueFlame", translation=(0.0, 1.08, 0.0)),
            # 4 separate corner pier colliders so walkers enter freely onto the compass floor!
            PropNodeSpec("ShingkhaLodgeCollider-convcolonly", collider=build_convex_box_collider((1.56, 4.50, 1.56), y0=-0.25, cx=+4.45, cz=+3.25)),
            PropNodeSpec("ShingkhaPierNW-convcolonly", collider=build_convex_box_collider((1.56, 4.50, 1.56), y0=-0.25, cx=-4.45, cz=+3.25)),
            PropNodeSpec("ShingkhaPierSE-convcolonly", collider=build_convex_box_collider((1.56, 4.50, 1.56), y0=-0.25, cx=+4.45, cz=-3.25)),
            PropNodeSpec("ShingkhaPierSW-convcolonly", collider=build_convex_box_collider((1.56, 4.50, 1.56), y0=-0.25, cx=-4.45, cz=-3.25)),
        ],
    )


# ==============================================================================
# 5. KIT 3: AFFAIRS, WORSHIP, DRILL & DIPLOMACY (`godot/data/oidong/longsong_affairs_kit.glb`)
# ==============================================================================

def build_affairs_incense_brazier(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """BronzeIncenseBrazier (1.45 x 1.45 x 1.65 m): Cloud-scroll tripod bronze brazier,
    pierced lotus lid, EmberGlowMesh + Socket_EmberGlow, AffBrazierCollider-convcolonly."""
    b = MultiMatMeshBuilder("AffBrazierBody", mats)
    # Octagonal carved lotus granite plinth spanning 1.45 x 1.45 m (r = 0.725 m at corners/handles)
    b.add_cylinder("granite_ashlar", 0.70, 0.66, 0.16, n_seg=16, center=(0.0, 0.08, 0.0))
    b.add_cylinder("travertine_stone", 0.60, 0.54, 0.10, n_seg=16, center=(0.0, 0.21, 0.0))

    # Three cast-bronze cloud-scroll tripod cabriole legs supporting deep cauldron belly
    for k in range(3):
        ang = k * TAU / 3.0 + math.pi / 6.0
        ca, sa = math.cos(ang), math.sin(ang)
        pts_leg = [
            (0.48 * ca, 0.25, 0.48 * sa),
            (0.54 * ca, 0.44, 0.54 * sa),
            (0.42 * ca, 0.68, 0.42 * sa),
        ]
        b.add_polyline_taper("cast_bronze", pts_leg, 0.085, 0.065, n_seg=10)
        b.add_sphere("brass_polished", 0.095, center=(0.53 * ca, 0.42, 0.53 * sa), n_seg=10, n_rings=6)

    # Relief-carved bronze cauldron belly + gilt rim
    cauldron_prof = [
        (0.0, 0.56),
        (0.32, 0.58),
        (0.54, 0.74),
        (0.56, 0.94),
        (0.48, 1.05),
        (0.53, 1.09),
        (0.44, 1.10),
    ]
    b.add_lathe("cast_bronze", cauldron_prof, n_seg=24)
    b.add_torus("brass_polished", 0.55, 0.025, n_maj=24, n_min=8, axis="y", offset=(0.0, 0.86, 0.0))

    # Twin cloud-scroll ear handles reaching exact 1.45 m X & Z envelope
    for sx in (-1.0, +1.0):
        b.add_torus("brass_polished", 0.145, 0.028, n_maj=14, n_min=8, axis="z", offset=(sx * 0.552, 0.96, 0.0))
        b.add_torus("cast_bronze", 0.135, 0.024, n_maj=14, n_min=8, axis="x", offset=(0.0, 0.94, sx * 0.566))

    # Raised pierced lotus-dome bronze lid supported on 4 short smoke-vent struts, crowned at exact y = 1.65 m
    for k in range(4):
        ang = k * math.pi * 0.5 + 0.4
        b.add_cylinder("brass_polished", 0.020, 0.020, 0.12, n_seg=8, center=(0.40 * math.cos(ang), 1.14, 0.40 * math.sin(ang)))
    lid_prof = [
        (0.48, 1.18),
        (0.44, 1.30),
        (0.30, 1.44),
        (0.12, 1.53),
        (0.03, 1.56),
    ]
    b.add_lathe("cast_bronze", lid_prof, n_seg=20)
    b.add_sphere("brass_polished", 0.065, center=(0.0, 1.585, 0.0), n_seg=12, n_rings=8)

    # Named MeshInstance3D EmberGlowMesh inside open smoke-vent gap
    ember = MultiMatMeshBuilder("AffBrazierEmberGeom", mats)
    ember.add_cylinder("ember_glow", 0.38, 0.34, 0.08, n_seg=16, center=(0.0, 0.0, 0.0))
    for k in range(6):
        ang = k * TAU / 6.0
        ember.add_sphere("butter_flame", 0.065, center=(0.18 * math.cos(ang), 0.04, 0.18 * math.sin(ang)), n_seg=10, n_rings=6)

    return PropNodeSpec(
        "BronzeIncenseBrazier",
        children=[
            PropNodeSpec("AffBrazierMesh", visual=b),
            PropNodeSpec("EmberGlowMesh", visual=ember, translation=(0.0, 1.07, 0.0)),
            PropNodeSpec("Socket_EmberGlow", translation=(0.0, 1.14, 0.0)),
            PropNodeSpec("AffBrazierCollider-convcolonly", collider=build_convex_box_collider((1.34, 1.60, 1.34), y0=0.0)),
        ],
    )


def build_affairs_butter_lamp_stand(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """TieredButterLampStand (1.85 x 0.65 x 1.75 m): 3-tier hammered brass altar shelf holding
    21 butter-lamp bowls with merged emissive ButterFlamesMesh + Socket_LampEmberGlow."""
    b = MultiMatMeshBuilder("AffLampStandBody", mats)
    # Carved crimson-lacquered & brass-shod altar cabinet base (1.85 x 0.65 m at y = 0.000 m)
    b.add_box("crimson_lacquer", (1.85, 0.12, 0.65), (0.0, 0.06, 0.0))
    b.add_box("crimson_lacquer", (1.76, 0.64, 0.58), (0.0, 0.44, 0.0))
    b.add_box("brass_polished", (1.82, 0.04, 0.62), (0.0, 0.77, 0.0))

    # 3 stepped hammered-brass offering tiers (z stepping back from +Z front toward -Z back)
    tier_specs = [
        (0.84, +0.16, 0.20),
        (1.08, -0.02, 0.20),
        (1.32, -0.20, 0.20),
    ]
    flames = MultiMatMeshBuilder("AffButterFlamesGeom", mats)
    for ty, tz, td in tier_specs:
        b.add_box("crimson_lacquer", (1.78, ty - 0.76, td), (0.0, 0.76 + 0.5 * (ty - 0.76), tz))
        b.add_box("brass_polished", (1.82, 0.035, td + 0.03), (0.0, ty, tz))
        # 7 turned brass butter-lamp chalices per tier (3 x 7 = 21 bowls!)
        for kx in np.linspace(-0.74, +0.74, 7):
            lx = float(kx)
            b.add_lathe(
                "brass_polished",
                [(0.0, ty + 0.015), (0.038, ty + 0.02), (0.018, ty + 0.055), (0.054, ty + 0.095), (0.048, ty + 0.115)],
                n_seg=12,
                offset=(lx, 0.0, tz),
            )
            b.add_cylinder("yak_butter", 0.044, 0.044, 0.016, n_seg=10, center=(lx, ty + 0.105, tz))
            flames.add_lathe(
                "butter_flame",
                [(0.0, 0.0), (0.018, 0.018), (0.012, 0.048), (0.0, 0.072)],
                n_seg=8,
                offset=(lx, ty + 0.112, tz),
            )

    # Carved crimson & gilt-brass back-screen crest reaching exact y = 1.75 m
    b.add_box("crimson_lacquer", (1.78, 0.34, 0.06), (0.0, 1.50, -0.28))
    b.add_torus("brass_polished", 0.14, 0.020, n_maj=18, n_min=8, axis="z", offset=(0.0, 1.60, -0.25))
    b.add_sphere("brass_polished", 0.04, center=(0.0, 1.71, -0.25), n_seg=10, n_rings=6)

    return PropNodeSpec(
        "TieredButterLampStand",
        children=[
            PropNodeSpec("AffLampStandMesh", visual=b),
            PropNodeSpec("ButterFlamesMesh", visual=flames),
            PropNodeSpec("Socket_LampEmberGlow", translation=(0.0, 1.24, 0.02)),
            PropNodeSpec("AffLampStandCollider-convcolonly", collider=build_convex_box_collider((1.82, 1.70, 0.62), y0=0.0)),
        ],
    )


def build_affairs_canonical_bell(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """CanonicalBellRoot (2.60 x 2.20 x 3.60 m): Crimson-lacquered timber yoke (AffBellCollider-convcolonly),
    Pivot_BellYoke (heavy cast-bronze temple bell w/ 8-spoke wheel relief), Pivot_StrikerBeam (>= 5 cm post clearance)."""
    b = MultiMatMeshBuilder("AffCanonicalBellFrame", mats)
    # 4 granite post plinths + battered crimson-lacquered timber belfry posts + striker outrigger
    for sx in (-0.98, +0.98):
        for sz in (-0.72, +0.72):
            b.add_box("granite_ashlar", (0.34, 0.24, 0.34), (sx, 0.12, sz))
            b.add_tube_between("crimson_lacquer", (sx, 0.22, sz), (sx * 0.90, 2.86, sz * 0.84), 0.095, 0.082, n_seg=12)
        # Side tie-beams & knee braces
        b.add_box("crimson_lacquer", (0.14, 0.16, 1.42), (sx * 0.92, 2.68, 0.0))

    # Main cross-lintels + forward striker outrigger gantry (reaching +Z = +1.06 m)
    b.add_box("crimson_lacquer", (2.18, 0.20, 0.22), (0.0, 2.78, -0.58))
    b.add_box("crimson_lacquer", (2.18, 0.20, 0.22), (0.0, 2.78, +0.58))
    for sx in (-0.78, +0.78):
        b.add_box("crimson_lacquer", (0.12, 0.14, 0.56), (sx, 2.72, +0.82))
    b.add_box("crimson_lacquer", (1.72, 0.14, 0.14), (0.0, 2.74, +1.02))

    # Upturned crimson & copper-hipped belfry canopy roof (2.60 m X x 2.20 m Z, ridge finial at exact y = 3.60 m!)
    b.add_box("crimson_lacquer", (2.60, 0.12, 2.20), (0.0, 2.94, 0.0))
    b.add_lathe(
        "copper_spun",
        [(1.28, 3.00), (0.98, 3.22), (0.52, 3.42), (0.12, 3.52), (0.0, 3.60)],
        n_seg=4,
        smooth_radial=False,
        rot=rot_y(math.pi * 0.25),
    )

    # Child Pivot_BellYoke at (0.0, 2.64, -0.06): cast-bronze temple bell w/ 8-spoke wheel reliefs (clears posts +-0.90 by 44 cm!)
    bell_vis = MultiMatMeshBuilder("AffBellYokeGeom", mats)
    bell_vis.add_box("crimson_lacquer", (1.28, 0.16, 0.20), (0.0, 0.0, 0.0))
    bell_vis.add_torus("brass_polished", 0.11, 0.028, n_maj=14, n_min=8, axis="z", offset=(0.0, -0.14, 0.0))
    bell_prof = [
        (0.08, -0.18),
        (0.28, -0.24),
        (0.34, -0.52),
        (0.39, -0.88),
        (0.46, -1.16),
        (0.41, -1.18),
        (0.33, -0.86),
    ]
    bell_vis.add_lathe("cast_bronze", bell_prof, n_seg=24)
    # Embossed 8-spoke wheel medallions on front & back of bronze bell
    for sz_m in (-1.0, +1.0):
        bell_vis.add_torus("brass_polished", 0.13, 0.015, n_maj=16, n_min=6, axis="z", offset=(0.0, -0.68, sz_m * 0.365))
        for k in range(8):
            a = k * math.pi / 4.0
            bell_vis.add_tube_between(
                "brass_polished",
                (0.0, -0.68, sz_m * 0.365),
                (0.12 * math.cos(a), -0.68 + 0.12 * math.sin(a), sz_m * 0.365),
                0.008,
                0.008,
                n_seg=6,
            )

    # Child Pivot_StrikerBeam at (0.0, 2.68, +0.80): suspended battering log (clears posts +-0.78 by 68 cm & bell rim z=+0.40 by >= 8 cm!)
    striker_vis = MultiMatMeshBuilder("AffStrikerBeamGeom", mats)
    for sz_r in (-0.16, +0.16):
        striker_vis.add_tube_between("hemp_rope", (-0.06, 0.0, sz_r), (0.0, -0.92, sz_r), 0.012, 0.012, n_seg=6)
        striker_vis.add_tube_between("hemp_rope", (+0.06, 0.0, sz_r), (0.0, -0.92, sz_r), 0.012, 0.012, n_seg=6)
    striker_vis.add_cylinder("walnut_timber", 0.088, 0.088, 0.56, n_seg=14, axis="z", center=(0.0, -0.94, 0.0))
    striker_vis.add_cylinder("brass_polished", 0.092, 0.092, 0.06, n_seg=14, axis="z", center=(0.0, -0.94, -0.26))

    return PropNodeSpec(
        "CanonicalBellRoot",
        children=[
            PropNodeSpec("AffCanonicalBellMesh", visual=b),
            PropNodeSpec("Pivot_BellYoke", visual=bell_vis, translation=(0.0, 2.64, -0.06)),
            PropNodeSpec("Pivot_StrikerBeam", visual=striker_vis, translation=(0.0, 2.68, +0.80)),
            PropNodeSpec("AffBellCollider-convcolonly", collider=build_convex_box_collider((2.16, 3.10, 1.68), y0=0.0)),
        ],
    )


def build_affairs_pilgrim_tent(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """FestivalPilgrimTent (5.20 x 4.60 x 3.00 m): Bleached white Tibetan cotton ridge tent with
    saffron/crimson endless-knot trim valances, poles, guy-ropes/pegs, bedrolls & stone tea-hearth."""
    b = MultiMatMeshBuilder("AffPilgrimTentBody", mats)
    # Twin vertical timber ridge poles reaching exact y = 3.00 m w/ brass finials + ridge beam
    for sx in (-1.85, +1.85):
        b.add_cylinder("walnut_timber", 0.065, 0.055, 2.86, n_seg=12, center=(sx, 1.43, -0.15))
        b.add_sphere("brass_polished", 0.075, center=(sx, 2.925, -0.15), n_seg=10, n_rings=8)
    b.add_cylinder("walnut_timber", 0.052, 0.052, 3.82, n_seg=12, axis="x", center=(0.0, 2.82, -0.15))

    # Bleached white Tibetan cotton catenary roof panels + vertical side walls
    n_strips = 8
    z_eave = 1.55
    y_eave = 1.18
    for s_side in (-1.0, +1.0):
        z_pts = np.linspace(0.0, s_side * z_eave, n_strips + 1)
        for i in range(n_strips):
            u0, u1 = i / n_strips, (i + 1) / n_strips
            # Catenary sag curve from ridge (y=2.82) to eave (y=1.18)
            y0 = 2.82 - (2.82 - y_eave) * (u0 ** 0.78)
            y1 = 2.82 - (2.82 - y_eave) * (u1 ** 0.78)
            z0, z1 = -0.15 + float(z_pts[i]), -0.15 + float(z_pts[i + 1])
            dz, dy = z1 - z0, y1 - y0
            seg_l = math.hypot(dz, dy)
            ang_x = math.atan2(-dy, abs(dz)) * (-1.0 if s_side > 0 else 1.0)
            b.add_box("tent_cotton", (3.86, 0.025, seg_l + 0.02), (0.0, 0.5 * (y0 + y1), 0.5 * (z0 + z1)), rot=rot_x(ang_x))
        # Saffron & crimson endless-knot eave valances
        b.add_box("saffron_brocade", (3.90, 0.24, 0.03), (0.0, y_eave - 0.10, -0.15 + s_side * z_eave))
        b.add_box("crimson_brocade", (3.92, 0.08, 0.035), (0.0, y_eave - 0.24, -0.15 + s_side * z_eave))

    # Tent rear wall (-Z) & side walls (+-X) + parted front entrance flaps (+Z)
    b.add_box("tent_cotton", (3.80, 1.16, 0.04), (0.0, 0.58, -1.68))
    for sx in (-1.88, +1.88):
        b.add_box("tent_cotton", (0.04, 1.16, 3.06), (sx, 0.58, -0.15))
        b.add_box("tent_cotton", (1.15, 1.16, 0.04), (sx * 0.68, 0.58, +1.38))

    # 6 taut hemp guy-ropes & wooden pegs spanning exact 5.20 x 4.60 m footprint at y = 0.000 m
    pegs = [
        (-2.56, -2.26), (+2.56, -2.26),
        (-2.56, +2.26), (+2.56, +2.26),
        (-2.56, -0.15), (+2.56, -0.15),
    ]
    for px, pz in pegs:
        b.add_cylinder("walnut_timber", 0.032, 0.018, 0.28, n_seg=8, center=(px, 0.14, pz))
        src_x = -1.88 if px < 0 else +1.88
        src_z = -0.15 if abs(pz + 0.15) < 0.5 else (-1.68 if pz < 0 else +1.38)
        b.add_tube_between("hemp_rope", (src_x, y_eave, src_z), (px, 0.20, pz), 0.012, 0.012, n_seg=6)

    # Interior floor rug + 2 pilgrim wool bedrolls
    b.add_box("temple_carpet", (2.80, 0.025, 2.20), (0.0, 0.0125, -0.25))
    for bx_r, mat_r in [(-0.92, "saffron_brocade"), (+0.92, "crimson_brocade")]:
        b.add_box(mat_r, (0.76, 0.10, 1.72), (bx_r, 0.06, -0.30))
        b.add_cylinder("tent_cotton", 0.13, 0.13, 0.74, n_seg=12, axis="x", center=(bx_r, 0.14, -1.02))

    # Foreground stone ring tea-hearth at (0.0, 0.0, +1.76) w/ glowing coals & brass tea-kettle
    for k in range(10):
        ang = k * TAU / 10.0
        b.add_rock_boulder("granite_ashlar", (0.11, 0.08, 0.10), 0.0, cx=0.34 * math.cos(ang), cz=1.76 + 0.34 * math.sin(ang), seed=40 + k, n_seg=8, n_rings=6)
    b.add_cylinder("ember_glow", 0.24, 0.22, 0.06, n_seg=12, center=(0.0, 0.03, 1.76))
    b.add_lathe("copper_spun", [(0.0, 0.06), (0.14, 0.08), (0.16, 0.20), (0.09, 0.28), (0.0, 0.30)], n_seg=14, offset=(0.0, 0.0, 1.76))

    return PropNodeSpec(
        "FestivalPilgrimTent",
        children=[
            PropNodeSpec("AffPilgrimTentMesh", visual=b),
            PropNodeSpec("Socket_TentEmberGlow", translation=(0.0, 0.22, 1.76)),
            PropNodeSpec("AffTentCollider-convcolonly", collider=build_convex_box_collider((3.90, 2.85, 3.15), y0=0.0, cx=0.0, cz=-0.15)),
        ],
    )


def build_affairs_debate_carpet(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """DebateSaffronCarpet (4.20 x 6.40 x 0.05 m, NO collider so walkers/dancers don't trip!):
    Woven Tibetan saffron/crimson geometric border runner + 4 paired debate cushions."""
    b = MultiMatMeshBuilder("AffDebateCarpetBody", mats)
    # Outer crimson border + inner saffron woven runner resting flush at y = 0.000 m
    b.add_box("crimson_brocade", (4.20, 0.014, 6.40), (0.0, 0.007, 0.0))
    b.add_box("temple_carpet", (3.72, 0.018, 5.88), (0.0, 0.009, 0.0))
    # 4 paired low quilted debate cushions (8 cushions total, max_y = 0.050 m!)
    for cz in (-2.10, -0.70, +0.70, +2.10):
        for sx, mat_c in [(-0.95, "saffron_brocade"), (+0.95, "crimson_brocade")]:
            b.add_box(mat_c, (0.68, 0.034, 0.68), (sx, 0.033, cz))
    return PropNodeSpec(
        "DebateSaffronCarpet",
        children=[PropNodeSpec("AffDebateCarpetMesh", visual=b)],
    )


def build_affairs_debate_bell_stand(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """DebateBellStand (0.95 x 0.75 x 1.55 m): Ornate tripod frame, brass debate bell,
    wooden striker & granite clapping-stone, AffDebateBellCollider-convcolonly."""
    b = MultiMatMeshBuilder("AffDebateBellBody", mats)
    # Polished grey granite clapping-stone plinth + 3 carved crimson-lacquer tripod legs (0.95 x 0.75 m)
    b.add_box("granite_ashlar", (0.62, 0.28, 0.52), (0.0, 0.14, 0.0))
    b.add_box("basalt_dark", (0.44, 0.06, 0.36), (0.0, 0.31, +0.04))
    leg_bases = [(-0.44, -0.34), (+0.44, -0.34), (0.0, +0.34)]
    for lx, lz in leg_bases:
        b.add_cylinder("brass_polished", 0.035, 0.030, 0.06, n_seg=10, center=(lx, 0.03, lz))
        b.add_tube_between("crimson_lacquer", (lx, 0.05, lz), (lx * 0.24, 1.42, lz * 0.24), 0.036, 0.028, n_seg=10)
    b.add_torus("brass_polished", 0.16, 0.022, n_maj=18, n_min=8, axis="y", offset=(0.0, 1.42, 0.0))
    b.add_sphere("brass_polished", 0.055, center=(0.0, 1.495, 0.0), n_seg=12, n_rings=8)

    # Suspended cast-brass debate bell + rosewood striker resting on side hook
    b.add_lathe(
        "brass_polished",
        [(0.02, 1.38), (0.09, 1.30), (0.13, 1.12), (0.17, 0.98), (0.15, 0.98)],
        n_seg=18,
    )
    b.add_cylinder("rosewood", 0.018, 0.024, 0.34, n_seg=10, center=(0.24, 1.08, -0.12))

    return PropNodeSpec(
        "DebateBellStand",
        children=[
            PropNodeSpec("AffDebateBellMesh", visual=b),
            PropNodeSpec("AffDebateBellCollider-convcolonly", collider=build_convex_box_collider((0.88, 1.50, 0.70), y0=0.0)),
        ],
    )


def build_affairs_sparring_post(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """WardenSparringPost (0.85 x 0.85 x 2.05 m): Granite base + hemp-rope-wrapped hardwood
    striking post (makiwara / muk-yan-jong arms), AffPostCollider-convcolonly."""
    b = MultiMatMeshBuilder("AffSparringPostBody", mats)
    # Octagonal granite base (0.85 x 0.85 x 0.28 m at y = 0.000 m) + ironwood trunk reaching y = 2.05 m
    b.add_cylinder("granite_ashlar", 0.425, 0.39, 0.28, n_seg=8, smooth=False, center=(0.0, 0.14, 0.0))
    b.add_cylinder("brass_polished", 0.15, 0.14, 0.08, n_seg=16, center=(0.0, 0.31, 0.0))
    b.add_cylinder("walnut_timber", 0.125, 0.118, 1.72, n_seg=16, center=(0.0, 1.17, 0.0))
    b.add_sphere("walnut_timber", 0.118, center=(0.0, 2.01, 0.0), n_seg=14, n_rings=8, scale_xyz=(1.0, 0.34, 1.0))

    # Two thick coiled hemp-rope makiwara striking pads
    for y_lo, y_hi in [(0.82, 1.16), (1.36, 1.68)]:
        for yr in np.linspace(y_lo, y_hi, 10):
            b.add_torus("hemp_rope", 0.126, 0.018, n_maj=18, n_min=6, axis="y", offset=(0.0, float(yr), 0.0))

    # Three mortised muk-yan-jong parrying arms + one low bent sweep-kick leg (within 0.85 x 0.85 m)
    b.add_tube_between("rosewood", (-0.10, 1.52, -0.18), (-0.28, 1.48, +0.38), 0.036, 0.026, n_seg=10)
    b.add_tube_between("rosewood", (+0.10, 1.46, -0.18), (+0.28, 1.42, +0.38), 0.036, 0.026, n_seg=10)
    b.add_tube_between("rosewood", (0.0, 1.18, -0.18), (0.0, 1.12, +0.40), 0.038, 0.028, n_seg=10)
    b.add_polyline_taper("rosewood", [(0.0, 0.62, 0.08), (0.0, 0.56, 0.28), (0.0, 0.38, 0.39)], 0.044, 0.032, n_seg=10)

    return PropNodeSpec(
        "WardenSparringPost",
        children=[
            PropNodeSpec("AffSparringPostMesh", visual=b),
            PropNodeSpec("AffPostCollider-convcolonly", collider=build_convex_box_collider((0.80, 2.02, 0.80), y0=0.0)),
        ],
    )


def build_affairs_polearm_rack(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """WardenPolearmRack (2.40 x 0.75 x 1.85 m): Timber A-frame rack holding Order staves,
    scripture-iron maces & halberds, AffRackCollider-convcolonly."""
    b = MultiMatMeshBuilder("AffPolearmRackBody", mats)
    # Mortised crimson & walnut A-frame end trestles spanning 2.40 x 0.75 m at y = 0.000 m
    for sx in (-1.12, +1.12):
        b.add_box("walnut_timber", (0.14, 0.08, 0.75), (sx, 0.04, 0.0))
        b.add_tube_between("crimson_lacquer", (sx, 0.06, -0.30), (sx, 1.38, -0.06), 0.042, 0.036, n_seg=8)
        b.add_tube_between("crimson_lacquer", (sx, 0.06, +0.30), (sx, 1.38, +0.06), 0.042, 0.036, n_seg=8)
    b.add_box("walnut_timber", (2.40, 0.08, 0.26), (0.0, 0.22, 0.0))
    b.add_box("crimson_lacquer", (2.40, 0.07, 0.16), (0.0, 1.24, 0.0))

    # 7 upright Order weapons (3 brass-ferruled staves, 2 scripture-iron maces, 2 halberds up to y = 1.85 m)
    xs = np.linspace(-0.90, +0.90, 7)
    for i, wx in enumerate(xs):
        xf = float(wx)
        if i in (0, 3, 6):
            # Brass-shod Order quarterstaff w/ 6-ring khakkhara/ferrule finial
            b.add_cylinder("rosewood", 0.020, 0.018, 1.56, n_seg=10, center=(xf, 0.98, 0.0))
            b.add_cylinder("brass_polished", 0.024, 0.022, 0.14, n_seg=10, center=(xf, 0.24, 0.0))
            b.add_torus("brass_polished", 0.052, 0.010, n_maj=14, n_min=6, axis="z", offset=(xf, 1.79, 0.0))
        elif i in (1, 5):
            # Octagonal scripture-iron flanged mace
            b.add_cylinder("walnut_timber", 0.020, 0.018, 1.36, n_seg=10, center=(xf, 0.88, 0.0))
            b.add_cylinder("iron_riveted", 0.056, 0.048, 0.24, n_seg=8, smooth=False, center=(xf, 1.66, 0.0))
            b.add_sphere("brass_polished", 0.028, center=(xf, 1.80, 0.0), n_seg=8, n_rings=6)
        else:
            # Monastery crescent halberd w/ crimson silk shaft tassel reaching exact y = 1.85 m
            b.add_cylinder("rosewood", 0.021, 0.019, 1.48, n_seg=10, center=(xf, 0.94, 0.0))
            b.add_cylinder("crimson_brocade", 0.042, 0.018, 0.10, n_seg=10, center=(xf, 1.52, 0.0))
            b.add_lathe("paktong_alloy", [(0.022, 1.56), (0.032, 1.68), (0.004, 1.85)], n_seg=8, offset=(xf, 0.0, 0.0))
            b.add_box("paktong_alloy", (0.14, 0.22, 0.012), (xf + (0.07 if i == 2 else -0.07), 1.66, 0.0))

    return PropNodeSpec(
        "WardenPolearmRack",
        children=[
            PropNodeSpec("AffPolearmRackMesh", visual=b),
            PropNodeSpec("AffRackCollider-convcolonly", collider=build_convex_box_collider((2.36, 1.80, 0.72), y0=0.0)),
        ],
    )


def build_affairs_diplomatic_pavilion(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """DiplomaticPavilion (6.40 x 6.40 x 4.60 m): Open-sided 4-column crimson/saffron/gold
    brocade reception canopy, floor rug, low lacquer tea table, envoy cushions & banner poles,
    pillar-only colliders so NPCs walk inside!"""
    b = MultiMatMeshBuilder("AffDiplomaticPavilionBody", mats)
    # Walkable woven reception carpet resting flush at y = 0.000 m
    b.add_box("crimson_brocade", (5.20, 0.016, 5.20), (0.0, 0.008, 0.0))
    b.add_box("temple_carpet", (4.60, 0.020, 4.60), (0.0, 0.010, 0.0))

    # 4 corner lotus stone bases + crimson-lacquered columns + silk tie-back curtains & corner banner poles
    col_xy = [(-2.65, -2.65), (+2.65, -2.65), (-2.65, +2.65), (+2.65, +2.65)]
    for cx, cz in col_xy:
        b.add_cylinder("travertine_stone", 0.26, 0.22, 0.22, n_seg=14, center=(cx, 0.11, cz))
        b.add_cylinder("crimson_lacquer", 0.14, 0.125, 2.96, n_seg=16, center=(cx, 1.68, cz))
        b.add_box("brass_polished", (0.38, 0.14, 0.38), (cx, 3.16, cz))
        # Tied saffron brocade drape swags around upper columns
        b.add_cylinder("saffron_brocade", 0.19, 0.15, 0.85, n_seg=12, center=(cx, 2.55, cz))
        # Corner ceremonial standard pole
        px, pz = cx * 1.12, cz * 1.12
        b.add_cylinder("brass_polished", 0.025, 0.020, 3.30, n_seg=8, center=(px, 1.65, pz))
        b.add_box("saffron_brocade", (0.22, 0.95, 0.02), (px, 2.55, pz))

    # Eave ring-beams + crimson/saffron/gold brocade lambrequin valances (clear walk height >= 2.75 m!)
    for s in (-2.65, +2.65):
        b.add_box("crimson_lacquer", (5.60, 0.18, 0.20), (0.0, 3.12, s))
        b.add_box("crimson_lacquer", (0.20, 0.18, 5.60), (s, 3.12, 0.0))
        b.add_box("crimson_brocade", (5.40, 0.28, 0.04), (0.0, 2.90, s))
        b.add_box("crimson_brocade", (0.04, 0.28, 5.40), (s, 2.90, 0.0))

    # 2-tier upturned golden/saffron/crimson canopy roof spanning exact 6.40 x 6.40 m, finial at y = 4.60 m
    b.add_box("crimson_lacquer", (6.40, 0.10, 6.40), (0.0, 3.26, 0.0))
    b.add_lathe(
        "saffron_brocade",
        [(3.18, 3.31), (2.20, 3.74), (1.85, 3.84)],
        n_seg=4,
        smooth_radial=False,
        rot=rot_y(math.pi * 0.25),
    )
    b.add_box("crimson_lacquer", (3.60, 0.12, 3.60), (0.0, 3.90, 0.0))
    b.add_lathe(
        "copper_spun",
        [(1.85, 3.96), (0.95, 4.30), (0.18, 4.46), (0.0, 4.60)],
        n_seg=4,
        smooth_radial=False,
        rot=rot_y(math.pi * 0.25),
    )

    # Interior low crimson-lacquer envoy tea table + celadon tea service + 4 silk envoy cushions
    b.add_box("crimson_lacquer", (1.28, 0.06, 0.76), (0.0, 0.34, 0.0))
    for tx in (-0.54, +0.54):
        for tz in (-0.30, +0.30):
            b.add_box("crimson_lacquer", (0.07, 0.30, 0.07), (tx, 0.16, tz))
    b.add_lathe("celadon_glaze", [(0.0, 0.37), (0.09, 0.39), (0.10, 0.48), (0.04, 0.53), (0.0, 0.55)], n_seg=14)
    for cx_c, cz_c in [(-0.34, -0.18), (+0.34, -0.18), (-0.34, +0.18), (+0.34, +0.18)]:
        b.add_cylinder("celadon_glaze", 0.035, 0.042, 0.05, n_seg=10, center=(cx_c, 0.395, cz_c))
    for ex, ez, emat in [(-1.25, 0.0, "saffron_brocade"), (+1.25, 0.0, "saffron_brocade"), (0.0, -1.05, "turquoise_silk"), (0.0, +1.05, "crimson_brocade")]:
        b.add_box(emat, (0.68, 0.10, 0.68), (ex, 0.065, ez))

    return PropNodeSpec(
        "DiplomaticPavilion",
        children=[
            PropNodeSpec("AffPavilionMesh", visual=b),
            # 4 separate pillar-only colliders so NPCs walk freely inside!
            PropNodeSpec("AffPavilionCollider-convcolonly", collider=build_convex_box_collider((0.42, 3.20, 0.42), y0=0.0, cx=+2.65, cz=+2.65)),
            PropNodeSpec("AffPavilionColNW-convcolonly", collider=build_convex_box_collider((0.42, 3.20, 0.42), y0=0.0, cx=-2.65, cz=+2.65)),
            PropNodeSpec("AffPavilionColSE-convcolonly", collider=build_convex_box_collider((0.42, 3.20, 0.42), y0=0.0, cx=+2.65, cz=-2.65)),
            PropNodeSpec("AffPavilionColSW-convcolonly", collider=build_convex_box_collider((0.42, 3.20, 0.42), y0=0.0, cx=-2.65, cz=-2.65)),
        ],
    )


# ==============================================================================
# 6. KIT 4: ECONOMY, SCRIPTORIUM, TRIBUTES & CART YARD (`longsong_econ_kit.glb`)
# ==============================================================================

def build_econ_chrono_workbench(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """ChronoArtisanWorkbench (2.40 x 0.95 x 1.65 m): Jeweler's mandrel lathe (Pivot_Flywheel,
    Pivot_ScrewBarrel), brass gear trays, articulating loupe arm, mainspring coils, Mini-Procrastinator casings."""
    b = MultiMatMeshBuilder("EconChronoBenchBody", mats)
    # Heavy walnut horologist bench (2.40 x 0.95 m, benchtop at y = 0.84 m, back tool-rack reaching y = 1.65 m)
    for sx in (-1.12, 0.0, +1.12):
        for sz in (-0.41, +0.41):
            b.add_box("walnut_timber", (0.09, 0.82, 0.09), (sx, 0.41, sz))
        b.add_box("walnut_timber", (0.08, 0.07, 0.78), (sx, 0.18, 0.0))
    b.add_box("walnut_timber", (2.28, 0.07, 0.08), (0.0, 0.18, -0.36))
    b.add_box("mahogany", (2.40, 0.07, 0.95), (0.0, 0.835, 0.0))
    b.add_box("mahogany", (2.24, 0.18, 0.72), (0.0, 0.71, -0.04))  # drawer apron

    # Back horologist tool rack along -Z (z = -0.42, reaching exact y = 1.65 m)
    b.add_box("mahogany", (2.36, 0.78, 0.08), (0.0, 1.26, -0.43))
    b.add_box("brass_polished", (2.38, 0.04, 0.12), (0.0, 1.63, -0.41))
    b.add_box("mahogany", (2.32, 0.04, 0.22), (0.0, 1.28, -0.34))

    # Left benchtop: Jeweler's mandrel lathe bed (x in [-0.96, -0.44])
    b.add_box("iron_riveted", (0.52, 0.05, 0.16), (-0.70, 0.895, -0.04))
    b.add_box("brass_polished", (0.07, 0.24, 0.14), (-0.78, 1.04, -0.04))  # headstock
    b.add_box("brass_polished", (0.06, 0.20, 0.12), (-0.48, 1.02, -0.04))  # tailstock

    # Center-left pedestal for Pivot_ScrewBarrel at (-0.16, 0.90, -0.04)
    b.add_cylinder("iron_riveted", 0.08, 0.06, 0.10, n_seg=12, center=(-0.16, 0.92, -0.04))

    # Articulating brass magnifying loupe arm at (+0.18, 0.87..1.28, -0.18 -> +0.08)
    b.add_cylinder("brass_polished", 0.05, 0.04, 0.06, n_seg=12, center=(0.18, 0.90, -0.22))
    b.add_polyline_tube("brass_polished", [(0.18, 0.92, -0.22), (0.18, 1.22, -0.14), (0.24, 1.16, +0.08)], 0.012, n_seg=8)
    b.add_torus("brass_polished", 0.065, 0.010, n_maj=16, n_min=6, axis="y", offset=(0.24, 1.15, +0.12))
    b.add_cylinder("quartz_glass", 0.058, 0.058, 0.012, n_seg=16, center=(0.24, 1.15, +0.12))

    # Compartmented brass gear trays + coiled mainsprings + 2 half-assembled Mini-Procrastinator casings
    b.add_box("brass_polished", (0.34, 0.035, 0.26), (0.48, 0.888, +0.12))
    for gx, gz in [(0.40, 0.06), (0.56, 0.06), (0.40, 0.18), (0.56, 0.18)]:
        b.add_torus("copper_spun", 0.038, 0.006, n_maj=12, n_min=6, axis="y", offset=(gx, 0.91, gz))
    for sx_c in (0.78, 1.02):
        # Half-assembled Mini-Procrastinator brass/quartz casing
        b.add_box("mahogany", (0.20, 0.04, 0.20), (sx_c, 0.89, 0.04))
        b.add_cylinder("quartz_glass", 0.065, 0.065, 0.16, n_seg=14, center=(sx_c, 0.99, 0.04))
        b.add_torus("brass_polished", 0.082, 0.010, n_maj=16, n_min=6, axis="z", offset=(sx_c, 0.99, 0.04))

    # Child Pivot_Flywheel at (-0.94, 1.12, -0.04) — YZ-plane spoked flywheel (clears benchtop 0.87 by 9 cm & headstock -0.78 by 12 cm!)
    fly_vis = MultiMatMeshBuilder("EconFlywheelGeom", mats)
    fly_vis.add_torus("brass_polished", 0.145, 0.018, n_maj=20, n_min=8, axis="x")
    fly_vis.add_cylinder("brass_polished", 0.032, 0.032, 0.06, n_seg=12, axis="x")
    for k in range(6):
        a = k * TAU / 6.0
        fly_vis.add_tube_between("brass_polished", (0.0, 0.0, 0.0), (0.0, 0.14 * math.sin(a), 0.14 * math.cos(a)), 0.009, 0.009, n_seg=6)

    # Child Pivot_ScrewBarrel at (-0.16, 1.11, -0.04) — axisymmetric Y-spin brass barrel (>= 6 cm clearance!)
    screw_vis = MultiMatMeshBuilder("EconScrewBarrelGeom", mats)
    screw_vis.add_cylinder("brass_polished", 0.068, 0.068, 0.16, n_seg=18, center=(0.0, 0.0, 0.0))
    for ry_t in (-0.05, 0.0, +0.05):
        screw_vis.add_torus("copper_spun", 0.070, 0.008, n_maj=18, n_min=6, axis="y", offset=(0.0, ry_t, 0.0))

    return PropNodeSpec(
        "ChronoArtisanWorkbench",
        children=[
            PropNodeSpec("EconChronoBenchMesh", visual=b),
            PropNodeSpec("Pivot_Flywheel", visual=fly_vis, translation=(-0.94, 1.12, -0.04)),
            PropNodeSpec("Pivot_ScrewBarrel", visual=screw_vis, translation=(-0.16, 1.11, -0.04)),
            PropNodeSpec("EconBenchCollider-convcolonly", collider=build_convex_box_collider((2.36, 1.58, 0.92), y0=0.0)),
        ],
    )


def build_econ_scriptorium_bench(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """ScriptoriumFolioBench (2.20 x 1.00 x 1.05 m): Low sloped red-lacquer desk, stacked
    woodblock pecha sutras, inkstone & brushes, EconFolioCollider-convcolonly."""
    b = MultiMatMeshBuilder("EconScriptoriumBody", mats)
    # Carved red-lacquer low monastic desk + scribe cushion (2.20 x 1.00 x 1.05 m)
    for sx in (-1.02, 0.0, +1.02):
        b.add_box("crimson_lacquer", (0.10, 0.72, 0.72), (sx, 0.36, -0.10))
        b.add_box("brass_polished", (0.12, 0.05, 0.76), (sx, 0.025, -0.10))
    # Flat rear gallery shelf reaching y = 1.05 m + sloped reading/copying plane
    b.add_box("crimson_lacquer", (2.20, 0.06, 0.28), (0.0, 0.88, -0.36))
    b.add_box("crimson_lacquer", (2.20, 0.16, 0.06), (0.0, 0.97, -0.47))
    b.add_box("crimson_lacquer", (2.20, 0.05, 0.56), (0.0, 0.78, +0.04), rot=rot_x(0.20))
    # Two saffron scribe kneeling cushions in front (+Z = +0.34, within z = +-0.50 m)
    for cx_s in (-0.55, +0.55):
        b.add_box("saffron_brocade", (0.58, 0.09, 0.32), (cx_s, 0.045, +0.34))

    # Stacked woodblock pecha sutra bundles wrapped in saffron silk + open pecha leaves
    for px in (-0.74, -0.26, +0.28):
        b.add_box("rosewood", (0.38, 0.025, 0.14), (px, 0.925, -0.35))
        b.add_box("parchment_pecha", (0.36, 0.075, 0.13), (px, 0.975, -0.35))
        b.add_box("saffron_brocade", (0.10, 0.095, 0.145), (px, 0.975, -0.35))
    # Basalt inkstone, brass water-dropper & bamboo calligraphy brushes at right (+0.76)
    b.add_box("basalt_dark", (0.18, 0.032, 0.13), (0.76, 0.926, -0.35))
    b.add_sphere("brass_polished", 0.035, center=(0.94, 0.945, -0.36), n_seg=10, n_rings=6)
    for bz in (-0.39, -0.33):
        b.add_cylinder("cedar_crate", 0.007, 0.005, 0.22, n_seg=8, axis="x", center=(0.76, 0.955, bz))

    return PropNodeSpec(
        "ScriptoriumFolioBench",
        children=[
            PropNodeSpec("EconScriptoriumMesh", visual=b),
            PropNodeSpec("EconFolioCollider-convcolonly", collider=build_convex_box_collider((2.16, 1.02, 0.96), y0=0.0)),
        ],
    )


def _build_silk_standard(
    root_name: str, mesh_name: str, col_name: str, banner_mat: str, pole_mat: str, trim_mat: str, mats: Dict[str, PBRMatSpec]
) -> PropNodeSpec:
    """Caravan Tribute Silk Standard (0.75 x 0.15 x 2.85 m, 0 English!)."""
    b = MultiMatMeshBuilder(mesh_name, mats)
    # Weighted bronze pedestal base (0.58 x 0.15 m at y = 0.000 m) + standard pole to y = 2.85 m
    b.add_box("cast_bronze", (0.58, 0.07, 0.15), (0.0, 0.035, 0.0))
    b.add_cylinder(pole_mat, 0.026, 0.020, 2.68, n_seg=12, center=(0.0, 1.38, -0.02))
    # Gilt wheel/lotus finial reaching exact y = 2.85 m + horizontal crossbar (0.75 m span!)
    b.add_torus("brass_polished", 0.068, 0.012, n_maj=16, n_min=6, axis="z", offset=(0.0, 2.77, -0.02))
    b.add_sphere("brass_polished", 0.022, center=(0.0, 2.835, -0.02), n_seg=8, n_rings=6)
    b.add_cylinder("brass_polished", 0.016, 0.016, 0.75, n_seg=10, axis="x", center=(0.0, 2.52, +0.02))
    # Double-sided silk brocade banner + weighted fringe bar & side tassels
    b.add_quad_panel(banner_mat, 0.68, 1.62, center=(0.0, 1.70, +0.025), double_sided=True)
    b.add_box(trim_mat, (0.70, 0.06, 0.025), (0.0, 0.87, +0.025))
    for sx in (-0.35, +0.35):
        b.add_cylinder("brass_polished", 0.018, 0.008, 0.18, n_seg=8, center=(sx, 2.40, +0.025))
    return PropNodeSpec(
        root_name,
        children=[
            PropNodeSpec(mesh_name, visual=b),
            PropNodeSpec(col_name, collider=build_convex_box_collider((0.46, 2.80, 0.15), y0=0.0)),
        ],
    )


def _build_tribute_chest(
    root_name: str, mesh_name: str, col_name: str, body_mat: str, trim_mat: str, plaque_mat: str, mats: Dict[str, PBRMatSpec]
) -> PropNodeSpec:
    """Tribute Chest (1.10 x 0.70 x 0.78 m, min_y = 0.000 m, 0 English!)."""
    b = MultiMatMeshBuilder(mesh_name, mats)
    # 4 corner bracket feet at y = 0.000 m + chest body + cambered pagoda lid reaching y = 0.78 m
    for sx in (-0.49, +0.49):
        for sz in (-0.29, +0.29):
            b.add_box(trim_mat, (0.12, 0.10, 0.12), (sx, 0.05, sz))
    b.add_box(body_mat, (1.06, 0.50, 0.66), (0.0, 0.33, 0.0))
    b.add_box(trim_mat, (1.10, 0.05, 0.70), (0.0, 0.59, 0.0))
    b.add_box(body_mat, (1.08, 0.12, 0.68), (0.0, 0.67, 0.0))
    b.add_box(trim_mat, (0.94, 0.05, 0.56), (0.0, 0.755, 0.0))
    # Metal reinforcing straps, side carrying rings & front Xanadui seal clasp
    for sx in (-0.34, +0.34):
        b.add_box(trim_mat, (0.055, 0.64, 0.69), (sx, 0.40, 0.0))
    for sx in (-1.0, +1.0):
        b.add_torus(trim_mat, 0.065, 0.012, n_maj=14, n_min=6, axis="x", offset=(sx * 0.54, 0.40, 0.0))
    b.add_quad_panel(plaque_mat, 0.28, 0.24, center=(0.0, 0.42, +0.346))
    return PropNodeSpec(
        root_name,
        children=[
            PropNodeSpec(mesh_name, visual=b),
            PropNodeSpec(col_name, collider=build_convex_box_collider((1.08, 0.76, 0.68), y0=0.0)),
        ],
    )


def build_econ_cart_yard_bay(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """CartYard_Bay (6.20 x 5.20 x 3.20 m): Timber hitching rails, stone water trough, yak-pack
    saddles, salt/tea/barley sacks, crane jib — center 3.8 m cart lane (x in [-1.95, +1.95]) collider-free!"""
    b = MultiMatMeshBuilder("EconCartYardBayBody", mats)

    # LEFT STRIP (x in [-3.10, -2.02], z in [-2.60, +2.60]):
    # 1. Timber hitching rails along outer edge (x = -3.02)
    for pz in (-2.52, -0.80, +0.90, +2.52):
        b.add_cylinder("walnut_timber", 0.078, 0.068, 1.18, n_seg=10, center=(-3.02, 0.59, pz))
        b.add_torus("iron_riveted", 0.048, 0.010, n_maj=12, n_min=6, axis="x", offset=(-2.94, 0.96, pz))
    b.add_cylinder("walnut_timber", 0.052, 0.052, 5.20, n_seg=10, axis="z", center=(-3.02, 1.04, 0.0))

    # 2. Chiseled granite watering trough at (-2.48, 0.0..0.58, -1.25)
    b.add_box("granite_ashlar", (0.78, 0.56, 1.85), (-2.46, 0.28, -1.25))
    b.add_box("water_trough", (0.58, 0.04, 1.64), (-2.46, 0.55, -1.25))

    # 3. Yak-pack saddle trestle & leather/wool pack saddles at (-2.48, 0.0..1.18, +1.30)
    for tz in (+0.55, +2.05):
        b.add_box("walnut_timber", (0.72, 0.05, 0.10), (-2.48, 0.025, tz))
        b.add_tube_between("walnut_timber", (-2.78, 0.04, tz), (-2.48, 0.96, tz), 0.045, 0.040, n_seg=8)
        b.add_tube_between("walnut_timber", (-2.18, 0.04, tz), (-2.48, 0.96, tz), 0.045, 0.040, n_seg=8)
    b.add_cylinder("walnut_timber", 0.048, 0.048, 1.66, n_seg=10, axis="z", center=(-2.48, 0.94, +1.30))
    for sz_s, smat in [(+0.92, "saffron_brocade"), (+1.68, "leather_tack")]:
        b.add_box(smat, (0.52, 0.28, 0.54), (-2.48, 1.02, sz_s))
        b.add_box("walnut_timber", (0.44, 0.18, 0.42), (-2.48, 1.18, sz_s))

    # RIGHT STRIP (x in [+2.02, +3.10], z in [-2.60, +2.60]):
    # 4. Dunnage timber pallet + stacked salt, brick-tea & highland barley sacks at (+2.54, 0.0..1.05, -1.05)
    b.add_box("weathered_plank", (1.04, 0.10, 2.30), (+2.56, 0.05, -1.10))
    sack_coords = [
        (2.36, 0.24, -1.75, "burlap_sack"), (2.76, 0.24, -1.75, "burlap_sack"),
        (2.36, 0.24, -1.10, "tent_cotton"), (2.76, 0.24, -1.10, "burlap_sack"),
        (2.56, 0.24, -0.45, "leather_tack"), (2.56, 0.52, -1.42, "burlap_sack"),
        (2.56, 0.52, -0.82, "tent_cotton"),
    ]
    for sx_k, sy_k, sz_k, kmat in sack_coords:
        b.add_sphere(kmat, 0.23, center=(sx_k, sy_k, sz_k), n_seg=12, n_rings=8, scale_xyz=(0.95, 0.65, 1.25))

    # 5. Braced timber loading crane post & high jib at (+2.76, 0.0..3.20, +1.45)
    b.add_box("granite_ashlar", (0.64, 0.24, 0.64), (+2.78, 0.12, +1.45))
    b.add_cylinder("walnut_timber", 0.11, 0.095, 3.00, n_seg=12, center=(+2.78, 1.70, +1.45))
    # Diagonal knee struts in Z + high crane jib staying above y = 2.75 m so cart lane is completely clear!
    b.add_tube_between("walnut_timber", (+2.78, 0.24, +0.75), (+2.78, 1.25, +1.45), 0.055, 0.050, n_seg=8)
    b.add_tube_between("walnut_timber", (+2.78, 0.24, +2.15), (+2.78, 1.25, +1.45), 0.055, 0.050, n_seg=8)
    b.add_tube_between("walnut_timber", (+2.82, 2.78, +1.45), (+1.98, 3.16, +1.45), 0.065, 0.052, n_seg=10)
    b.add_tube_between("iron_riveted", (+2.78, 3.16, +1.45), (+2.08, 3.14, +1.45), 0.016, 0.016, n_seg=6)
    b.add_torus("iron_riveted", 0.08, 0.018, n_maj=12, n_min=6, axis="z", offset=(+2.02, 2.96, +1.45))

    return PropNodeSpec(
        "CartYard_Bay",
        children=[
            PropNodeSpec("EconCartYardBayMesh", visual=b),
            # Left & Right side-strip colliders ONLY -> center 4.00 m lane [-2.00, +2.00] (> 3.80 m!) is 100% collider-free!
            PropNodeSpec("EconCartBayCollider-convcolonly", collider=build_convex_box_collider((1.08, 2.20, 5.10), y0=0.0, cx=-2.56, cz=0.0)),
            PropNodeSpec("EconCartBayRightCollider-convcolonly", collider=build_convex_box_collider((1.08, 2.80, 5.10), y0=0.0, cx=+2.56, cz=0.0)),
        ],
    )


def build_econ_customs_tally_desk(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """CartYard_CustomsTallyDesk (2.20 x 1.40 x 2.40 m): Canopied customs clerk counter,
    hanging brass steelyard scale, suanpan abacus, notched tally-stick rack & Xanadui placard."""
    b = MultiMatMeshBuilder("EconCustomsDeskBody", mats)
    # 4 corner canopy posts + sloped timber/copper weather awning (2.20 x 1.40 x 2.40 m)
    for sx in (-0.98, +0.98):
        for sz in (-0.58, +0.58):
            b.add_box("granite_ashlar", (0.20, 0.14, 0.20), (sx, 0.07, sz))
            h_p = 2.26 if sz < 0 else 2.04
            b.add_cylinder("crimson_lacquer", 0.055, 0.050, h_p, n_seg=10, center=(sx, 0.12 + 0.5 * h_p, sz))
    # Sloped canopy roof reaching exact y = 2.40 m
    b.add_box("walnut_timber", (2.20, 0.08, 1.40), (0.0, 2.24, 0.0), rot=rot_x(0.16))
    b.add_box("copper_spun", (2.20, 0.04, 1.40), (0.0, 2.29, 0.0), rot=rot_x(0.16))

    # Heavy customs counter + Xanadui Sound-Grid front tariff banner
    b.add_box("walnut_timber", (1.96, 0.88, 0.72), (0.0, 0.44, +0.10))
    b.add_box("mahogany", (2.06, 0.06, 0.84), (0.0, 0.90, +0.10))
    b.add_quad_panel("stamp_sutra_crate", 0.72, 0.52, center=(0.0, 0.48, +0.465))

    # Suanpan wooden abacus, notched tally-stick rack & hanging brass steelyard scale
    b.add_box("rosewood", (0.38, 0.03, 0.22), (-0.48, 0.945, +0.10))
    for rx_a in np.linspace(-0.62, -0.34, 7):
        b.add_cylinder("brass_polished", 0.008, 0.008, 0.18, n_seg=6, axis="z", center=(float(rx_a), 0.962, +0.10))
    b.add_box("cedar_crate", (0.44, 0.22, 0.16), (+0.52, 1.04, -0.14))
    for tx_s in np.linspace(0.36, 0.68, 6):
        b.add_cylinder("parchment_pecha", 0.010, 0.010, 0.28, n_seg=6, center=(float(tx_s), 1.12, -0.14))
    # Hanging brass steelyard balance from front eave
    b.add_tube_between("brass_polished", (0.0, 2.12, +0.38), (0.0, 1.62, +0.38), 0.008, 0.008, n_seg=6)
    b.add_tube_between("brass_polished", (-0.28, 1.62, +0.38), (+0.28, 1.62, +0.38), 0.012, 0.010, n_seg=8)
    b.add_lathe("brass_polished", [(0.0, 1.38), (0.14, 1.40), (0.16, 1.44)], n_seg=14, offset=(-0.22, 0.0, +0.38))

    return PropNodeSpec(
        "CartYard_CustomsTallyDesk",
        children=[
            PropNodeSpec("EconCustomsDeskMesh", visual=b),
            PropNodeSpec("EconCustomsDeskCollider-convcolonly", collider=build_convex_box_collider((2.12, 2.25, 1.32), y0=0.0)),
        ],
    )


# ==============================================================================
# 7. FOUR STANDALONE TRADE / CHRONO PROPS (`godot/data/props/trade/*.glb`)
#    Exact min_y = 0.00000 m, Socket_Emblem / Socket_Seal / Socket_Flourish!
# ==============================================================================

def _standard_trade_sockets(w: float, d: float, h: float) -> List[PropNodeSpec]:
    """Socket_Emblem (+Z front), Socket_Seal (+Y top), Socket_Flourish (+X/+Z corner), -1.5 mm seated."""
    return [
        PropNodeSpec(
            "Socket_Emblem",
            translation=(0.0, round(0.50 * h, 5), round(0.50 * d - 0.0015, 5)),
            rotation=socket_quat_from_normal((0.0, 0.0, 1.0), (0.0, 1.0, 0.0)),
        ),
        PropNodeSpec(
            "Socket_Seal",
            translation=(0.0, round(h - 0.0015, 5), 0.0),
            rotation=socket_quat_from_normal((0.0, 1.0, 0.0), (0.0, 0.0, -1.0)),
        ),
        PropNodeSpec(
            "Socket_Flourish",
            translation=(round(0.50 * w - 0.0015, 5), round(0.68 * h, 5), round(0.32 * d, 5)),
            rotation=socket_quat_from_normal((1.0, 0.0, 0.0), (0.0, 1.0, 0.0)),
        ),
    ]


def build_trade_mini_procrastinator(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """mini_procrastinator.glb (0.56 x 0.48 x 0.62 m): Ornate brass-and-quartz portable chrono-engine
    in open transit cradle with Pivot_MiniWheelDrum, copper coils, salvaged English + Xanadui gauge plate."""
    b = MultiMatMeshBuilder("MiniProcrastinatorBody", mats)
    # Mahogany & brass shock-mounted open transit cradle (exact 0.56 x 0.48 m base resting at y = 0.00000 m!)
    b.add_box("mahogany", (0.56, 0.06, 0.48), (0.0, 0.03, 0.0), rot=None)
    b.add_box("brass_polished", (0.52, 0.03, 0.44), (0.0, 0.075, 0.0))
    # 4 curved/chamfered brass cradle stanchions rising to top ring & handle at exact y = 0.620 m
    for sx in (-0.23, +0.23):
        for sz in (-0.19, +0.19):
            b.add_cylinder("brass_polished", 0.022, 0.018, 0.44, n_seg=10, center=(sx, 0.30, sz))
    b.add_box("brass_polished", (0.50, 0.035, 0.42), (0.0, 0.53, 0.0))
    b.add_torus("brass_polished", 0.075, 0.015, n_maj=16, n_min=8, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.53, 0.0))

    # Central quartz resonator column (offset front/back around spinning escapement drum) + twin copper coils
    for sz_q in (-0.13, +0.13):
        b.add_crystal_prism("quartz_glass", (0.0, 0.09, sz_q), (0.0, 1.0, 0.0), 0.042, 0.16, n_sides=6)
    for sx_c in (-0.17, +0.17):
        b.add_torus("copper_spun", 0.075, 0.024, n_maj=16, n_min=8, axis="x", offset=(sx_c, 0.24, 0.0))

    # Salvaged pre-Cataclysm English + Xanadui artisan gauge plate on +Z front apron
    b.add_quad_panel("tag_procrastinator", 0.22, 0.11, center=(0.0, 0.145, +0.222))

    # Child Pivot_MiniWheelDrum at (0.0, 0.36, 0.0) — X-axle spinning brass escapement wheel (r=0.095 m, >= 7 cm clearance!)
    drum_vis = MultiMatMeshBuilder("MiniWheelDrumGeom", mats)
    drum_vis.add_torus("brass_polished", 0.092, 0.012, n_maj=20, n_min=8, axis="x")
    drum_vis.add_cylinder("copper_spun", 0.035, 0.035, 0.07, n_seg=14, axis="x")
    for k in range(8):
        a = k * math.pi / 4.0
        drum_vis.add_tube_between("brass_polished", (0.0, 0.0, 0.0), (0.0, 0.09 * math.sin(a), 0.09 * math.cos(a)), 0.006, 0.006, n_seg=6)

    return PropNodeSpec(
        "MiniProcrastinator",
        children=[
            PropNodeSpec("MiniProcrastinatorMesh", visual=b),
            PropNodeSpec("Pivot_MiniWheelDrum", visual=drum_vis, translation=(0.0, 0.36, 0.0)),
            *_standard_trade_sockets(0.56, 0.48, 0.62),
        ],
    )


def build_trade_deviser_artifact_crate(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """theodiga_deviser_artifact_crate.glb (0.58 x 0.44 x 0.46 m): Paktong-bound cedar salvage crate
    with moonglass core inspection viewport & bilingual English + Xanadui archival tag."""
    b = MultiMatMeshBuilder("DeviserArtifactCrateBody", mats)
    # Bottom skids at exact y = 0.00000 m + cedar body + riveted paktong corner straps (0.58 x 0.44 x 0.46 m)
    for sx in (-0.21, +0.21):
        b.add_box("paktong_alloy", (0.08, 0.03, 0.44), (sx, 0.015, 0.0))
    b.add_box("cedar_crate", (0.56, 0.38, 0.42), (0.0, 0.22, 0.0))
    b.add_box("cedar_crate", (0.58, 0.05, 0.44), (0.0, 0.435, 0.0))
    for sx in (-0.26, +0.26):
        b.add_box("paktong_alloy", (0.05, 0.42, 0.435), (sx, 0.24, 0.0))
    # Top brass-bezel inspection porthole revealing glowing Ancient moonglass core
    b.add_torus("brass_polished", 0.09, 0.014, n_maj=16, n_min=6, axis="y", offset=(0.0, 0.452, 0.0))
    b.add_cylinder("blue_flame", 0.078, 0.078, 0.012, n_seg=14, center=(0.0, 0.454, 0.0))
    # Side rope handles + front salvaged bilingual tag
    for sx in (-1.0, +1.0):
        b.add_torus("hemp_rope", 0.055, 0.012, n_maj=12, n_min=6, axis="x", offset=(sx * 0.282, 0.26, 0.0))
    b.add_quad_panel("tag_deviser_crate", 0.24, 0.16, center=(0.0, 0.23, +0.214))

    return PropNodeSpec(
        "TheodigaDeviserArtifactCrate",
        children=[
            PropNodeSpec("DeviserArtifactCrateMesh", visual=b),
            *_standard_trade_sockets(0.58, 0.44, 0.46),
        ],
    )


def build_trade_reagent_case(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """theodiga_reagent_case.glb (0.52 x 0.38 x 0.42 m): Brass-bound mahogany apothecary/alchemical
    trunk with glowing glass phials, crystal resonators & schematic tubes (0 English!)."""
    b = MultiMatMeshBuilder("TheodigaReagentCaseBody", mats)
    # Brass-shod mahogany field trunk resting at exact y = 0.00000 m (0.52 x 0.38 x 0.42 m)
    b.add_box("brass_polished", (0.52, 0.03, 0.38), (0.0, 0.015, 0.0))
    b.add_box("mahogany", (0.50, 0.24, 0.36), (0.0, 0.15, 0.0))
    # Recessed upper apothecary display rack w/ beveled brass-framed glass hood reaching y = 0.42 m
    b.add_box("mahogany", (0.50, 0.15, 0.10), (0.0, 0.345, -0.13))
    b.add_box("brass_polished", (0.52, 0.03, 0.38), (0.0, 0.275, 0.0))
    # 5 glowing emerald & amber glass reagent phials + 2 quartz crystal resonators + 2 brass schematic tubes
    for ix, px in enumerate(np.linspace(-0.18, +0.18, 5)):
        pmat = "emerald_phial" if ix % 2 == 0 else "amber_beacon"
        b.add_cylinder(pmat, 0.024, 0.024, 0.11, n_seg=10, center=(float(px), 0.345, +0.02))
        b.add_cylinder("brass_polished", 0.016, 0.018, 0.025, n_seg=10, center=(float(px), 0.407, +0.02))
    for cx_r in (-0.14, +0.14):
        b.add_crystal_prism("quartz_glass", (cx_r, 0.29, +0.11), (0.08, 1.0, 0.05), 0.026, 0.11, n_sides=6)
    b.add_cylinder("brass_polished", 0.022, 0.022, 0.42, n_seg=12, axis="x", center=(0.0, 0.398, -0.12))

    return PropNodeSpec(
        "TheodigaReagentCase",
        children=[
            PropNodeSpec("TheodigaReagentCaseMesh", visual=b),
            *_standard_trade_sockets(0.52, 0.38, 0.42),
        ],
    )


def build_trade_sutra_crate(mats: Dict[str, PBRMatSpec]) -> PropNodeSpec:
    """chapterhouse_sutra_crate.glb (0.54 x 0.40 x 0.38 m): Wax-sealed timber dispatch crate
    stamped with Xanadui Order 8-spoked sigil (0 English!)."""
    b = MultiMatMeshBuilder("ChapterhouseSutraCrateBody", mats)
    # Seasoned cedar & crimson-lacquer corner-cleated dispatch crate resting at exact y = 0.00000 m
    for sx in (-0.21, +0.21):
        b.add_box("crimson_lacquer", (0.08, 0.03, 0.40), (sx, 0.015, 0.0))
    b.add_box("cedar_crate", (0.52, 0.31, 0.38), (0.0, 0.185, 0.0))
    b.add_box("crimson_lacquer", (0.54, 0.04, 0.40), (0.0, 0.36, 0.0))
    # Crossed hemp binding ropes + crimson Order wax seals on lid & front clasp
    for sx in (-0.16, +0.16):
        b.add_box("hemp_rope", (0.024, 0.355, 0.395), (sx, 0.202, 0.0))
    b.add_cylinder("wax_crimson", 0.042, 0.048, 0.016, n_seg=14, center=(0.0, 0.372, 0.0))
    b.add_quad_panel("stamp_sutra_crate", 0.26, 0.20, center=(0.0, 0.19, +0.193))

    return PropNodeSpec(
        "ChapterhouseSutraCrate",
        children=[
            PropNodeSpec("ChapterhouseSutraCrateMesh", visual=b),
            *_standard_trade_sockets(0.54, 0.40, 0.38),
        ],
    )


# ==============================================================================
# 8. DYNAMIC PIVOT CLEARANCE & ENVELOPE SELF-VERIFICATION
# ==============================================================================

def _verify_trade_resting_plane(stats: List[Tuple[str, int, np.ndarray, np.ndarray]], target_wdh: Tuple[float, float, float]) -> None:
    assert len(stats) == 1
    rname, _, bmin, bmax = stats[0]
    sz = bmax - bmin
    assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]:.6f} != 0.00000 m!"
    assert abs(float(bmin[0] + bmax[0]) * 0.5) <= 0.015, f"{rname}: off-center X!"
    assert abs(float(bmin[2] + bmax[2]) * 0.5) <= 0.015, f"{rname}: off-center Z!"
    tw, td, th = target_wdh
    assert abs(float(sz[0]) - tw) <= 0.03 and abs(float(sz[2]) - td) <= 0.03 and abs(float(sz[1]) - th) <= 0.03, (
        f"{rname}: size ({sz[0]:.3f}, {sz[2]:.3f}, {sz[1]:.3f}) outside target ({tw}, {td}, {th})"
    )


def main() -> None:
    mats = build_material_specs()

    # 1. Operations Wing Multi-Root Kit
    ops_roots = [
        build_ops_anomaly_meter(mats),
        build_ops_radio_mast(mats),
        build_ops_radio_console(mats),
        build_ops_cipher_desk(mats),
    ]
    ops_stats = export_props_glb(OUT_OIDONG_DIR / "longsong_ops_kit.glb", "LongsongOpsKit", ops_roots, mats)
    for rname, _, bmin, _ in ops_stats:
        assert bmin[1] >= -0.001, f"{rname}: min_y={bmin[1]}"

    # 2. Shingkha Geomancers' Lodge (-0.25 m slope skirt)
    shingkha_stats = export_props_glb(
        OUT_OIDONG_DIR / "shingkha_geomancers_lodge.glb",
        "ShingkhaGeomancersLodge",
        [build_shingkha_geomancers_lodge(mats)],
        mats,
    )
    assert abs(float(shingkha_stats[0][2][1]) - (-0.25)) <= 0.01, f"Shingkha skirt min_y={shingkha_stats[0][2][1]}"

    # 3. Affairs, Worship, Drill & Diplomacy Multi-Root Kit
    affairs_roots = [
        build_affairs_incense_brazier(mats),
        build_affairs_butter_lamp_stand(mats),
        build_affairs_canonical_bell(mats),
        build_affairs_pilgrim_tent(mats),
        build_affairs_debate_carpet(mats),
        build_affairs_debate_bell_stand(mats),
        build_affairs_sparring_post(mats),
        build_affairs_polearm_rack(mats),
        build_affairs_diplomatic_pavilion(mats),
    ]
    aff_stats = export_props_glb(OUT_OIDONG_DIR / "longsong_affairs_kit.glb", "LongsongAffairsKit", affairs_roots, mats)
    for rname, _, bmin, _ in aff_stats:
        assert bmin[1] >= -0.001, f"{rname}: min_y={bmin[1]}"

    # 4. Economy, Scriptorium, Tributes & Cart Yard Multi-Root Kit
    econ_roots = [
        build_econ_chrono_workbench(mats),
        build_econ_scriptorium_bench(mats),
        _build_silk_standard(
            "Banner_GiftsOfFealty", "EconBannerFealtyMesh", "EconBannerFealtyCollider-convcolonly",
            "banner_fealty", "crimson_lacquer", "brass_polished", mats,
        ),
        _build_silk_standard(
            "Banner_GiftsOfEsteem", "EconBannerEsteemMesh", "EconBannerEsteemCollider-convcolonly",
            "banner_esteem", "paktong_alloy", "turquoise_silk", mats,
        ),
        _build_tribute_chest(
            "Chest_FealtyTribute", "EconChestFealtyMesh", "EconChestFealtyCollider-convcolonly",
            "crimson_lacquer", "brass_polished", "banner_fealty", mats,
        ),
        _build_tribute_chest(
            "Chest_EsteemTribute", "EconChestEsteemMesh", "EconChestEsteemCollider-convcolonly",
            "cedar_crate", "paktong_alloy", "banner_esteem", mats,
        ),
        build_econ_cart_yard_bay(mats),
        build_econ_customs_tally_desk(mats),
    ]
    econ_stats = export_props_glb(OUT_OIDONG_DIR / "longsong_econ_kit.glb", "LongsongEconKit", econ_roots, mats)
    for rname, _, bmin, _ in econ_stats:
        assert bmin[1] >= -0.001, f"{rname}: min_y={bmin[1]}"

    # 5. Four Standalone Trade / Chrono Props in godot/data/props/trade/
    trade_jobs = [
        ("mini_procrastinator.glb", "MiniProcrastinator", build_trade_mini_procrastinator(mats), (0.56, 0.48, 0.62)),
        ("theodiga_deviser_artifact_crate.glb", "TheodigaDeviserArtifactCrate", build_trade_deviser_artifact_crate(mats), (0.58, 0.44, 0.46)),
        ("theodiga_reagent_case.glb", "TheodigaReagentCase", build_trade_reagent_case(mats), (0.52, 0.38, 0.42)),
        ("chapterhouse_sutra_crate.glb", "ChapterhouseSutraCrate", build_trade_sutra_crate(mats), (0.54, 0.40, 0.38)),
    ]
    for fn, sc_name, root_spec, target_wdh in trade_jobs:
        st = export_props_glb(OUT_TRADE_DIR / fn, sc_name, [root_spec], mats)
        _verify_trade_resting_plane(st, target_wdh)

    print("\n[OK] All 8 Longsong Batch 2 .glb files generated & verified 100% PBR!")


if __name__ == "__main__":
    main()
