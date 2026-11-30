#!/usr/bin/env python3
"""Additive, non-destructive 1K PBR Meshy Arsenal Intake Builder for Lower Ria & Upper Ria
(`godot/tools/intake_lower_upper_ria_arms.py`).

Ingests the 20 distinct Lower Ria (11) & Upper Ria (9) Meshy `.glb` files from `C:\\Users\\travi\\Downloads`
(explicitly skipping byte-identical `(1)` and `(2)` copies of `upper_ria_khmer_sword`), upgrades every
primitive to 100% PBR (`1024px` sRGB Albedo JPEG Q95 + `1024px` OpenGL Normal JPEG Q95 + `512px` glTF ORM
`R=AO, G=Roughness, B=Metallic` + analytical Lengyel `TANGENT`s, `<= 650 KB` per `.glb`), splices textured
rear shield handles, strips static bowstring chords before riser centering, attaches a 3-node Verlet
`Tassel_0 -> Tassel_0_tip` plume to the Lower Ria *ngao* elephant glaive, and writes:
  - `godot/data/characters/pieces/props/msh_{lower,upper}_ria_*.glb` (20 files)
  - `core/charactermodels/pieces/props/msh_{lower,upper}_ria_*.glb` (20 twin copies)
  - `godot/tools/godot_native_garments/out/lower_upper_ria_arms_manifest.json`

NEVER calls `import_arms.import_all()` and NEVER directly mutates `props.json` or `peoples.json`.
"""
from __future__ import annotations

import io
import json
import math
import os
import shutil
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageFilter

REPO_ROOT = Path(__file__).resolve().parents[2]
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import glbio
from import_arms import connected_components_tris, rot_x, rot_y, rot_z, submesh

DL_DIR = Path(r"C:\Users\travi\Downloads")
GODOT_PROPS_DIR = REPO_ROOT / "godot" / "data" / "characters" / "pieces" / "props"
CORE_PROPS_DIR = REPO_ROOT / "core" / "charactermodels" / "pieces" / "props"
OUT_MANIFEST = REPO_ROOT / "godot" / "tools" / "godot_native_garments" / "out" / "lower_upper_ria_arms_manifest.json"

MAX_GLB_BYTES = 650 * 1024

# Exact verified rotation matrices (all det == +1.0):
# Raw weapon along X (-X = tip/head, +X = pommel/butt):
#   R_EDGE_NEG_Y: -X_raw -> +Y_grip (tip), -Y_raw -> +Z_grip (convex edge / knuckles), +Z_raw -> +X_grip
R_EDGE_NEG_Y = np.array([[0.0, 0.0, 1.0], [-1.0, 0.0, 0.0], [0.0, -1.0, 0.0]], dtype=np.float64)
#   R_EDGE_POS_Y: -X_raw -> +Y_grip (tip), +Y_raw -> +Z_grip (convex edge / chape curve), -Z_raw -> +X_grip
R_EDGE_POS_Y = np.array([[0.0, 0.0, -1.0], [-1.0, 0.0, 0.0], [0.0, 1.0, 0.0]], dtype=np.float64)
#   R_MOUTH_POS_X: +X_raw -> +Y_grip (mouth), +Y_raw -> +Z_grip (chape curve / rings), +Z_raw -> +X_grip
R_MOUTH_POS_X = np.array([[0.0, 0.0, 1.0], [1.0, 0.0, 0.0], [0.0, 1.0, 0.0]], dtype=np.float64)
#   R_BOW_XY: +X_raw -> +Y_grip (limbs), +Y_raw -> -Z_grip (siyah nocks on string side), -Z_raw -> +X_grip
R_BOW_XY = np.array([[0.0, 0.0, -1.0], [1.0, 0.0, 0.0], [0.0, -1.0, 0.0]], dtype=np.float64)


# 20 Distinct Target Items (11 Lower Ria + 9 Upper Ria)
RIA_ITEMS: List[Dict[str, Any]] = [
    # ==================== LOWER RIA (11 items -> msh_lower_ria_*) ====================
    {
        "src": "Meshy_AI_lower_ria_daab_20261129_texture.glb",
        "id": "msh_lower_ria_daab",
        "label": "Lower Ria Gilded Uktena-Lotus Daab Sabre",
        "kind": "sword",
        "length": 0.96,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "sheath": "msh_lower_ria_daab_scabbard",
        "mode": "blade_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_lower_ria_daab_scabbard_20261129_texture.glb",
        "id": "msh_lower_ria_daab_scabbard",
        "label": "Lower Ria Cobalt-Enamel & Gold Filigree Daab Scabbard",
        "kind": "sheath",
        "length": 0.84,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "for_weapon": "msh_lower_ria_daab",
        "mode": "sheath_mouth_neg_x",
        "straighten_z_warp": True,
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_lower_ria_krabi_20261129_texture.glb",
        "id": "msh_lower_ria_krabi",
        "label": "Lower Ria Lotus-Guard Krabi Sabre",
        "kind": "sword",
        "length": 0.96,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "blade_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_lower_ria_ngao_polearm_20261129_texture.glb",
        "id": "msh_lower_ria_ngao_polearm",
        "label": "Lower Ria Royal Prasat Ngao Elephant Glaive",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.04,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "polearm_pos_y_edge",
        "add_tassel": True,
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_lower_ria_spear_20261129_texture.glb",
        "id": "msh_lower_ria_spear",
        "label": "Lower Ria Gilded Naga-Collar River Spear",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.00,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "polearm_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_lower_ria_bow_20261129_texture.glb",
        "id": "msh_lower_ria_bow",
        "label": "Lower Ria Cobalt-and-Gold Naga-Siyah Recurve Bow",
        "kind": "bow",
        "length": 1.44,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "bow_xy",
        "straighten_z_warp": True,
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_lower_ria_tower_shield_20261129_texture.glb",
        "id": "msh_lower_ria_tower_shield",
        "label": "Lower Ria Ishtar-Cobalt Five-Headed Uktena Tower Shield",
        "kind": "shield",
        "length": 1.06,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_lower_ria_buckler_shield_20261129_texture.glb",
        "id": "msh_lower_ria_buckler_shield",
        "label": "Lower Ria Cobalt-and-Gold Uktena Naga Buckler",
        "kind": "shield",
        "length": 0.58,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_lower_ria_oval_shield_20261129_texture.glb",
        "id": "msh_lower_ria_oval_shield",
        "label": "Lower Ria Prasat-and-Uktena Glazed Oval Shield",
        "kind": "shield",
        "length": 0.94,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_lower_ria_round_shield_remesh_20261129_texture_remesh_tri.glb",
        "id": "msh_lower_ria_round_shield",
        "label": "Lower Ria Five-Headed Uktena & Palm-Prasat Round Shield",
        "kind": "shield",
        "length": 0.84,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "shield",
        "target_tris": 2800,
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_lower_ria_curved_shield_remesh_20261129_texture_remesh_tri.glb",
        "id": "msh_lower_ria_curved_shield",
        "label": "Lower Ria Crescent-Crowned Uktena Curved Shield",
        "kind": "shield",
        "length": 0.86,
        "people": "shore_kin",
        "ria_branch": "lower_ria",
        "culture_label": "Lower Ria (Heartland & Ria Sound)",
        "subset": "Lower Ria Uktena-Serpent Arms",
        "mode": "shield",
        "target_tris": 2800,
        "has_bare_steel": False,
    },

    # ==================== UPPER RIA (9 items -> msh_upper_ria_*) ====================
    {
        "src": "Meshy_AI_upper_ria_khmer_sword_20261129_texture.glb",
        "id": "msh_upper_ria_khmer_sword",
        "label": "Upper Ria Hongsa-Guard Preah Khan Royal Sword",
        "kind": "sword",
        "length": 0.96,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "sheath": "msh_upper_ria_scabbard",
        "mode": "blade_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_upper_ria_scabbard_20261129_texture.glb",
        "id": "msh_upper_ria_scabbard",
        "label": "Upper Ria Porphyry-Lacquer & Hongsa Preah Khan Scabbard",
        "kind": "sheath",
        "length": 0.84,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "for_weapon": "msh_upper_ria_khmer_sword",
        "mode": "sheath_mouth_pos_x",
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_upper_ria_short_sword_20261129_texture.glb",
        "id": "msh_upper_ria_short_sword",
        "label": "Upper Ria Silver-Hongsa Guard Short Sword",
        "kind": "sword",
        "length": 0.72,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "mode": "blade_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_upper_ria_spear_20261129_texture.glb",
        "id": "msh_upper_ria_spear",
        "label": "Upper Ria Crimson-Lacquer Prang Lance Spear",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.00,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "mode": "polearm_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_upper_ria_staff_20261129_texture.glb",
        "id": "msh_upper_ria_staff",
        "label": "Upper Ria Gilded Prang-Lotus Archon Staff",
        "kind": "staff",
        "subkind": "polearm",
        "length": 1.92,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "mode": "polearm_neg_y",
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_upper_ria_crossbow_20261129_texture.glb",
        "id": "msh_upper_ria_crossbow",
        "label": "Upper Ria Porphyry-and-Gold Hongsa Stirrup Crossbow",
        "kind": "crossbow",
        "length": 0.88,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "mode": "crossbow",
        "has_bare_steel": True,
    },
    {
        "src": "Meshy_AI_upper_ria_curved_shield_20261129_texture.glb",
        "id": "msh_upper_ria_curved_shield",
        "label": "Upper Ria Winged Hongsa-Swan Curved Parrying Shield",
        "kind": "shield",
        "length": 0.82,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_upper_ria_oval_shield_20261129_texture.glb",
        "id": "msh_upper_ria_oval_shield",
        "label": "Upper Ria Twin-Hongsa & Angkor-Prang Roundel Shield",
        "kind": "shield",
        "length": 0.88,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "Meshy_AI_upper_ria_buckler_shield_20261129_texture.glb",
        "id": "msh_upper_ria_buckler_shield",
        "label": "Upper Ria Crested Hongsa-Swan & Lotus Buckler",
        "kind": "shield",
        "length": 0.58,
        "people": "shore_kin",
        "ria_branch": "upper_ria",
        "culture_label": "Upper Ria (Springhollows & Eastern Reach)",
        "subset": "Upper Ria Hongsa-Swan Arms",
        "mode": "shield",
        "has_bare_steel": False,
    },
]


# ===========================================================================================================
# Mesh Hygiene, Decimation, Crease-Aware Normals & Analytical Lengyel Tangents
# ===========================================================================================================

def weld_exact_pos_uv(
    P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Compact split vertex buffers (`remesh_tri`) where identical `(pos, uv)` pairs were duplicated per-triangle."""
    q_p = np.rint(P * 20000.0).astype(np.int64)
    q_uv = np.rint(UV * 8192.0).astype(np.int64)
    keys = np.hstack([q_p, q_uv])
    _, first_idx, inv = np.unique(keys, axis=0, return_index=True, return_inverse=True)
    order = np.argsort(first_idx)
    remap = np.empty_like(order)
    remap[order] = np.arange(len(order))
    new_inv = remap[inv]
    n_u = len(order)
    P_u = P[first_idx[order]].copy()
    UV_u = UV[first_idx[order]].copy()
    N_u = np.zeros((n_u, 3), dtype=np.float64)
    np.add.at(N_u, new_inv, N)
    N_u /= np.maximum(np.linalg.norm(N_u, axis=1, keepdims=True), 1e-9)
    T_u = new_inv[T]
    non_deg = (T_u[:, 0] != T_u[:, 1]) & (T_u[:, 1] != T_u[:, 2]) & (T_u[:, 2] != T_u[:, 0])
    return P_u, N_u, UV_u, T_u[non_deg]


def decimate_adaptive_uv(
    pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, tri: np.ndarray, target_tris: int = 3400
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Surface-area adaptive UV-preserving vertex clustering decimator."""
    pos, nrm, uv, tri = weld_exact_pos_uv(pos, nrm, uv, tri)
    if len(tri) <= target_tris:
        return pos, nrm, uv, tri

    p_min = pos.min(axis=0)
    exts = np.ptp(pos, axis=0)
    span = float(np.max(exts))
    s_exts = np.sort(exts)
    approx_area = max(1e-6, 2.0 * (s_exts[2] * s_exts[1] + s_exts[2] * s_exts[0] + s_exts[1] * s_exts[0]))
    cell_lo = span / 950.0
    cell_hi = span / 18.0
    cell_size = float(np.clip(math.sqrt(approx_area / float(target_tris * 0.9)), cell_lo, cell_hi))

    best = (pos, nrm, uv, tri)
    best_err = abs(len(tri) - target_tris)

    for _ in range(10):
        q = np.clip(np.floor((pos - p_min) / cell_size).astype(np.int64), 0, 1020)
        uv_bin = np.floor(np.clip(uv, 0.0, 1.0) * 31.0).astype(np.int64)
        key = ((q[:, 0] * 1024 + q[:, 1]) * 1024 + q[:, 2]) * 1024 + (uv_bin[:, 0] * 32 + uv_bin[:, 1])
        u_keys, first_v, inv = np.unique(key, return_index=True, return_inverse=True)
        n_c = len(u_keys)
        counts = np.maximum(np.bincount(inv, minlength=n_c), 1)
        c_nrm = np.column_stack([np.bincount(inv, nrm[:, k], minlength=n_c) / counts for k in range(3)])
        c_nrm /= np.maximum(np.linalg.norm(c_nrm, axis=1, keepdims=True), 1e-9)
        c_uv = np.column_stack([np.bincount(inv, uv[:, k], minlength=n_c) / counts for k in range(2)]).astype(np.float32)

        q_key = (q[:, 0] * 1024 + q[:, 1]) * 1024 + q[:, 2]
        _, q_inv = np.unique(q_key, return_inverse=True)
        q_counts = np.maximum(np.bincount(q_inv), 1)
        q_pos = np.column_stack([np.bincount(q_inv, pos[:, k]) / q_counts for k in range(3)])
        c_pos = q_pos[q_inv[first_v]]

        tc = inv[tri]
        tq = q_inv[tri]
        non_deg = (tq[:, 0] != tq[:, 1]) & (tq[:, 1] != tq[:, 2]) & (tq[:, 2] != tq[:, 0])
        tc_nd = tc[non_deg]
        tq_nd = np.sort(tq[non_deg], axis=1)
        _, u_t = np.unique(tq_nd, axis=0, return_index=True)
        final_tri = tc_nd[np.sort(u_t)]
        n_t = len(final_tri)

        err = abs(n_t - target_tris)
        if n_t >= 400 and err < best_err:
            best_err = err
            best = (c_pos, c_nrm, c_uv, final_tri)
        if int(target_tris * 0.78) <= n_t <= int(target_tris * 1.25):
            best = (c_pos, c_nrm, c_uv, final_tri)
            break
        if n_t > target_tris:
            cell_lo = cell_size
            cell_size = min(cell_hi, cell_size * math.sqrt(n_t / float(target_tris)))
        else:
            cell_hi = cell_size
            cell_size = max(cell_lo, cell_size * max(0.55, math.sqrt(max(n_t, 50) / float(target_tris))))

    c_pos, c_nrm, c_uv, final_tri = best
    used_c, final_tri = np.unique(final_tri, return_inverse=True)
    return c_pos[used_c], c_nrm[used_c], c_uv[used_c], final_tri.reshape(-1, 3)


def recompute_crease_normals(P: np.ndarray, T: np.ndarray, crease_deg: float = 52.0) -> np.ndarray:
    """Recompute smooth area-weighted vertex normals across UV-split seams while keeping sharp blade/rim creases."""
    v0, v1, v2 = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    fn_raw = np.cross(v1 - v0, v2 - v0)
    fn_len = np.linalg.norm(fn_raw, axis=1, keepdims=True)
    fn_unit = fn_raw / np.maximum(fn_len, 1e-12)

    # Group coincident 3D positions so UV-seam vertices share smooth normals when face angles < crease_deg
    q_p = np.rint(P * 10000.0).astype(np.int64)
    _, p_inv = np.unique(q_p, axis=0, return_inverse=True)
    n_pos = int(p_inv.max()) + 1

    # First pass: average area-weighted normal per unique 3D position
    pos_nrm = np.zeros((n_pos, 3), dtype=np.float64)
    for k in range(3):
        np.add.at(pos_nrm, p_inv[T[:, k]], fn_raw)
    p_len = np.linalg.norm(pos_nrm, axis=1, keepdims=True)
    pos_nrm_u = pos_nrm / np.maximum(p_len, 1e-12)

    # Second pass: accumulate per-corner normals only when face agrees with position mean within crease_deg;
    # otherwise accumulate onto the vertex's own split normal so sharp blade edges & spine ridges stay crisp!
    cos_thr = math.cos(math.radians(crease_deg))
    smooth_pos = np.zeros((n_pos, 3), dtype=np.float64)
    sharp_vtx = np.zeros((len(P), 3), dtype=np.float64)
    use_smooth = np.zeros(len(P), dtype=bool)

    for k in range(3):
        vi = T[:, k]
        pi = p_inv[vi]
        dots = np.sum(fn_unit * pos_nrm_u[pi], axis=1)
        sm = dots >= cos_thr
        if sm.any():
            np.add.at(smooth_pos, pi[sm], fn_raw[sm])
            use_smooth[vi[sm]] = True
        sh = ~sm
        if sh.any():
            np.add.at(sharp_vtx, vi[sh], fn_raw[sh])

    out = np.where(use_smooth[:, None], smooth_pos[p_inv], sharp_vtx)
    n_len = np.linalg.norm(out, axis=1, keepdims=True)
    fallback = np.zeros_like(out)
    fallback[:, 2] = 1.0
    return np.where(n_len > 1e-10, out / np.maximum(n_len, 1e-10), fallback)


def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray) -> np.ndarray:
    """Analytical Lengyel tangent-space (`VEC4`: `xyz` unit tangent + `w` handedness `±1.0`)."""
    n_v = len(P)
    tan1 = np.zeros((n_v, 3), dtype=np.float64)
    tan2 = np.zeros((n_v, 3), dtype=np.float64)

    i0, i1, i2 = T[:, 0], T[:, 1], T[:, 2]
    v0, v1, v2 = P[i0].astype(np.float64), P[i1].astype(np.float64), P[i2].astype(np.float64)
    w0, w1, w2 = UV[i0].astype(np.float64), UV[i1].astype(np.float64), UV[i2].astype(np.float64)

    e1 = v1 - v0
    e2 = v2 - v0
    du1 = w1[:, 0] - w0[:, 0]
    dv1 = w1[:, 1] - w0[:, 1]
    du2 = w2[:, 0] - w0[:, 0]
    dv2 = w2[:, 1] - w0[:, 1]

    det = du1 * dv2 - du2 * dv1
    valid = np.abs(det) > 1e-10
    r = np.where(valid, 1.0 / np.where(valid, det, 1.0), 0.0)[:, None]
    sdir = (dv2[:, None] * e1 - dv1[:, None] * e2) * r
    tdir = (du1[:, None] * e2 - du2[:, None] * e1) * r

    for idx_arr in (i0, i1, i2):
        np.add.at(tan1, idx_arr, sdir)
        np.add.at(tan2, idx_arr, tdir)

    n_f64 = N.astype(np.float64)
    t_ortho = tan1 - n_f64 * np.sum(n_f64 * tan1, axis=1, keepdims=True)
    t_len = np.linalg.norm(t_ortho, axis=1, keepdims=True)
    fallback = np.where(np.abs(n_f64[:, 1:2]) < 0.9, np.array([[0.0, 1.0, 0.0]]), np.array([[1.0, 0.0, 0.0]]))
    fb_tan = np.cross(fallback, n_f64)
    fb_tan /= np.maximum(np.linalg.norm(fb_tan, axis=1, keepdims=True), 1e-8)
    t_unit = np.where(t_len > 1e-7, t_ortho / np.maximum(t_len, 1e-8), fb_tan)
    handed = np.where(np.sum(np.cross(n_f64, t_unit) * tan2, axis=1) < 0.0, -1.0, 1.0)
    return np.hstack([t_unit, handed[:, None]]).astype(np.float32)


# ===========================================================================================================
# 1K PBR Texture Synthesis & Encoding (`1024px` BaseColor + `1024px` OpenGL Normal + `512px` glTF ORM)
# ===========================================================================================================

def synthesize_pbr_maps_from_albedo(
    alb_1024: Image.Image, has_bare_steel: bool = True
) -> Tuple[Image.Image, Image.Image]:
    """Derive crisp physically-grounded `1024x1024` OpenGL Normal + `512x512` glTF ORM (`R=AO, G=Rough, B=Metal`)
    when a Meshy `.glb` carries only `baseColorTexture`."""
    rgb_1k = np.asarray(alb_1024.convert("RGB"), dtype=np.float32) / 255.0
    r1, g1, b1 = rgb_1k[..., 0], rgb_1k[..., 1], rgb_1k[..., 2]
    cmax = np.maximum(np.maximum(r1, g1), b1)
    cmin = np.minimum(np.minimum(r1, g1), b1)
    chroma = cmax - cmin
    sat = np.where(cmax > 1e-4, chroma / np.maximum(cmax, 1e-4), 0.0)
    lum = 0.2126 * r1 + 0.7152 * g1 + 0.0722 * b1

    # Gold / brass / bronze filigree mask: warm yellow-gold where R > G > B and strong chroma
    gold_w = np.clip((r1 - b1 - 0.10) * 4.2, 0.0, 1.0) * np.clip((g1 - b1 - 0.03) * 4.5, 0.0, 1.0) * np.clip((lum - 0.22) * 3.5, 0.0, 1.0)
    # Neutral silver/steel mask (or white Hongsa shell/ivory inlay when has_bare_steel is False)
    neutral_w = np.clip((0.17 - sat) * 8.5, 0.0, 1.0) * np.clip((lum - 0.28) * 3.2, 0.0, 1.0)
    # Turquoise / celadon cabochon gem mask
    teal_w = np.clip((g1 - r1 - 0.06) * 5.0, 0.0, 1.0) * np.clip((b1 - r1 - 0.04) * 5.0, 0.0, 1.0) * np.clip((sat - 0.24) * 4.0, 0.0, 1.0)
    # Rich cobalt-lapis glaze (Lower Ria) or imperial porphyry crimson urushi lacquer (Upper Ria)
    cobalt_w = np.clip((b1 - r1 - 0.14) * 4.2, 0.0, 1.0) * np.clip((sat - 0.30) * 3.5, 0.0, 1.0)
    crimson_w = np.clip((r1 - g1 - 0.16) * 4.2, 0.0, 1.0) * np.clip((0.25 - np.abs(g1 - b1)) * 4.0, 0.0, 1.0) * np.clip((sat - 0.32) * 3.5, 0.0, 1.0)
    lacquer_w = np.maximum(cobalt_w, crimson_w)

    # 1024x1024 Multi-scale relief heightfield -> OpenGL Tangent-Space Normal Map (+X right, +Y up, +Z out)
    blur_med = np.asarray(alb_1024.convert("L").filter(ImageFilter.GaussianBlur(radius=3.0)), dtype=np.float32) / 255.0
    fine_hp = lum - blur_med
    hgt_1k = np.clip(0.45 + 0.34 * gold_w + 0.14 * teal_w + 0.42 * lum + 0.55 * fine_hp, 0.0, 1.0)

    hl = np.roll(hgt_1k, 1, axis=1)
    hr = np.roll(hgt_1k, -1, axis=1)
    hu = np.roll(hgt_1k, 1, axis=0)
    hd = np.roll(hgt_1k, -1, axis=0)
    dx = ((np.roll(hr, 1, axis=0) + 2.0 * hr + np.roll(hr, -1, axis=0))
          - (np.roll(hl, 1, axis=0) + 2.0 * hl + np.roll(hl, -1, axis=0))) * (0.125 * 2.85)
    dy = ((np.roll(hd, 1, axis=1) + 2.0 * hd + np.roll(hd, -1, axis=1))
          - (np.roll(hu, 1, axis=1) + 2.0 * hu + np.roll(hu, -1, axis=1))) * (0.125 * 2.85)
    n_xyz = np.dstack([-dx, -dy, np.ones_like(dx)])
    n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    nrm_pil = Image.fromarray(np.rint(np.clip(n_xyz * 0.5 + 0.5, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB")

    # 512x512 glTF ORM (R = Cavity AO, G = Roughness, B = Metallic)
    # Compute at 1024 then LANCZOS downsample to 512 for razor-clean anti-aliased material transitions
    blur_ao = np.asarray(alb_1024.convert("L").filter(ImageFilter.GaussianBlur(radius=6.0)), dtype=np.float32) / 255.0
    ao_1k = np.clip(0.88 + 0.45 * (lum - blur_ao) + 0.08 * gold_w, 0.58, 1.0)

    # Base wood/leather/horn substrate: roughness ~0.68, metallic ~0.02
    rgh_1k = np.clip(0.68 - 0.14 * (lum - 0.5), 0.52, 0.82)
    met_1k = np.full_like(lum, 0.02)

    # Lacquer / cobalt glaze: glossy urushi / kiln-glaze (roughness 0.24..0.34, metallic 0.04)
    rgh_1k = rgh_1k * (1.0 - lacquer_w) + np.clip(0.32 - 0.10 * lum, 0.20, 0.36) * lacquer_w
    met_1k = met_1k * (1.0 - lacquer_w) + 0.04 * lacquer_w

    # Turquoise / celadon cabochons: mirror cabochon polish (roughness 0.16, metallic 0.06)
    rgh_1k = rgh_1k * (1.0 - teal_w) + 0.16 * teal_w
    met_1k = met_1k * (1.0 - teal_w) + 0.06 * teal_w

    # Neutral bright pixels: forged watered steel on edged/lock weapons vs polished ivory/nacre Hongsa inlay on shields/scabbards
    if has_bare_steel:
        steel_rgh = np.clip(0.30 - 0.10 * (lum - 0.5), 0.18, 0.36)
        rgh_1k = rgh_1k * (1.0 - neutral_w) + steel_rgh * neutral_w
        met_1k = met_1k * (1.0 - neutral_w) + 0.90 * neutral_w
    else:
        ivory_rgh = np.clip(0.32 - 0.08 * lum, 0.22, 0.38)
        rgh_1k = rgh_1k * (1.0 - neutral_w) + ivory_rgh * neutral_w
        met_1k = met_1k * (1.0 - neutral_w) + 0.08 * neutral_w

    # Gilded bronze / gold filigree: gleaming royal gilding (roughness 0.24..0.35, metallic 0.91)
    gold_rgh = np.clip(0.33 - 0.11 * lum, 0.21, 0.37)
    rgh_1k = rgh_1k * (1.0 - gold_w) + gold_rgh * gold_w
    met_1k = met_1k * (1.0 - gold_w) + 0.91 * gold_w

    orm_1k = Image.fromarray(
        np.rint(np.clip(np.dstack([ao_1k, rgh_1k, met_1k]), 0.0, 1.0) * 255.0).astype(np.uint8), "RGB"
    )
    orm_512 = orm_1k.resize((512, 512), Image.LANCZOS)
    return nrm_pil, orm_512


def extract_or_build_pbr_pil(rig: Any, has_bare_steel: bool) -> Tuple[Image.Image, Image.Image, Image.Image]:
    """Return `(albedo_1024_pil, normal_1024_pil, orm_512_pil)` for any raw or remeshed Meshy `.glb`."""
    mat = rig.material
    pbr = mat.get("pbrMetallicRoughness", {})
    if "baseColorTexture" not in pbr:
        raise RuntimeError(f"{rig.path}: missing baseColorTexture")

    alb_pil = glbio.image(rig, pbr["baseColorTexture"]["index"]).convert("RGB")
    if alb_pil.size != (1024, 1024):
        alb_pil = alb_pil.resize((1024, 1024), Image.LANCZOS)

    if "normalTexture" in mat and "metallicRoughnessTexture" in pbr:
        nrm_pil = glbio.image(rig, mat["normalTexture"]["index"]).convert("RGB")
        if nrm_pil.size != (1024, 1024):
            nrm_pil = nrm_pil.resize((1024, 1024), Image.LANCZOS)
        mr_raw = np.asarray(
            glbio.image(rig, pbr["metallicRoughnessTexture"]["index"]).convert("RGB").resize((512, 512), Image.LANCZOS),
            dtype=np.float32,
        ) / 255.0
        # Ensure non-zero AO in R and physically bounded roughness [0.16..0.92] in G
        ao = np.where(mr_raw[..., 0] < 0.05, 0.92, np.clip(mr_raw[..., 0], 0.55, 1.0))
        rgh = np.where(mr_raw[..., 1] < 0.04, 0.34, np.clip(mr_raw[..., 1], 0.16, 0.92))
        met = np.clip(mr_raw[..., 2], 0.0, 1.0)
        orm_pil = Image.fromarray(np.rint(np.dstack([ao, rgh, met]) * 255.0).astype(np.uint8), "RGB")
        return alb_pil, nrm_pil, orm_pil

    nrm_pil, orm_pil = synthesize_pbr_maps_from_albedo(alb_pil, has_bare_steel=has_bare_steel)
    return alb_pil, nrm_pil, orm_pil


def find_gold_bronze_uv_patch(alb_pil: Image.Image) -> Tuple[float, float, float, float]:
    """Locate a clean 24x24 pixel gilded-bronze/teak swatch inside `alb_pil` so spliced shield handles & tassels
    sample authentic 1K PBR textures (`0` untextured primitives!)."""
    arr = np.asarray(alb_pil, dtype=np.float32) / 255.0
    # Downsample to 64x64 blocks to find uniform warm gold/bronze patch
    blk = arr.reshape(64, 16, 64, 16, 3).mean(axis=(1, 3))
    r, g, b = blk[..., 0], blk[..., 1], blk[..., 2]
    score = (r - b) * 2.0 + (g - b) - np.abs(r - 0.72) - np.abs(g - 0.54)
    by, bx = np.unravel_index(int(np.argmax(score)), score.shape)
    u0 = (bx * 16 + 3.0) / 1024.0
    v0 = (by * 16 + 3.0) / 1024.0
    u1 = ((bx + 1) * 16 - 3.0) / 1024.0
    v1 = ((by + 1) * 16 - 3.0) / 1024.0
    return (u0, v0, u1, v1)


def find_crimson_or_silk_uv_patch(alb_pil: Image.Image) -> Tuple[float, float, float, float]:
    """Locate a deep royal cobalt-lapis or crimson silk swatch (avoiding bright cyan gem highlights) for the Ngao tassel."""
    arr = np.asarray(alb_pil, dtype=np.float32) / 255.0
    blk = arr.reshape(64, 16, 64, 16, 3).mean(axis=(1, 3))
    r, g, b = blk[..., 0], blk[..., 1], blk[..., 2]
    # Prefer rich deep royal cobalt (high B, low G/R) or deep crimson, avoiding bright turquoise (high G & B)
    cobalt_s = (b - g) * 2.4 + (b - r) * 1.5 - np.abs(b - 0.52)
    by, bx = np.unravel_index(int(np.argmax(cobalt_s)), cobalt_s.shape)
    u0 = (bx * 16 + 3.0) / 1024.0
    v0 = (by * 16 + 3.0) / 1024.0
    u1 = ((bx + 1) * 16 - 3.0) / 1024.0
    v1 = ((by + 1) * 16 - 3.0) / 1024.0
    return (u0, v0, u1, v1)


# ===========================================================================================================
# Geometry Repair, Splicing & Grip Orientation Helpers
# ===========================================================================================================

def straighten_raw_z_warp(P: np.ndarray) -> np.ndarray:
    """Remove Meshy's out-of-plane Z(X) banana/V-warp on long flat props (`daab_scabbard`, `bow`)
    via smoothed piecewise-linear centerline subtraction while preserving 100% of local Z relief thickness."""
    P = P.copy()
    x = P[:, 0]
    x_lo, x_hi = float(x.min()), float(x.max())
    bins = np.linspace(x_lo, x_hi, 33)
    bx, bz = [], []
    for i in range(len(bins) - 1):
        m = (x >= bins[i]) & (x <= bins[i + 1])
        if m.sum() >= 4:
            bx.append(0.5 * (bins[i] + bins[i + 1]))
            bz.append(float(np.median(P[m, 2])))
    if len(bx) >= 5:
        bx_a = np.asarray(bx, dtype=np.float64)
        bz_a = np.asarray(bz, dtype=np.float64)
        # 3-tap box smooth on bin medians so local ornament bosses don't indent the centerline
        bz_sm = np.convolve(np.pad(bz_a, (1, 1), mode="edge"), [0.25, 0.50, 0.25], mode="valid")
        P[:, 2] -= np.interp(x, bx_a, bz_sm)
    return P


def strip_bowstring_raw(
    P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Strip any detached string component or welded chord triangles across the inner 80% of the bow BEFORE centering."""
    comps = connected_components_tris(P, T, min_tris=1)
    if len(comps) > 1:
        comps.sort(key=lambda c: -len(c))
        tmask = np.zeros(len(T), dtype=bool)
        tmask[comps[0]] = True
        P, N, UV, T = submesh(P, N, UV, T, tmask)

    # Raw bow limbs run along X; +Y_raw is siyah/string side
    half_L = 0.5 * float(np.ptp(P[:, 0]))
    riser_m = np.abs(P[:, 0]) < 0.14 * half_L
    tips_m = np.abs(P[:, 0]) > 0.80 * half_L
    if riser_m.any() and tips_m.any():
        riser_y = float(np.median(P[riser_m, 1]))
        tips_y = float(np.max(P[tips_m, 1]))
        y_span = max(1e-4, tips_y - riser_y)
        tc = P[T].mean(axis=1)
        chord_m = (
            (np.abs(tc[:, 0]) < 0.80 * half_L)
            & ((tc[:, 1] - riser_y) > 0.62 * y_span)
            & (np.abs(tc[:, 2]) < 0.018)
        )
        if chord_m.any():
            P, N, UV, T = submesh(P, N, UV, T, ~chord_m)
    return P, N, UV, T


def axis_at_y(P: np.ndarray, y: float, half: float = 0.035) -> Tuple[float, float]:
    m = np.abs(P[:, 1] - y) <= half
    if m.sum() < 4:
        m = np.abs(P[:, 1] - y) <= 3.5 * half
    if not m.any():
        return 0.0, 0.0
    return float(np.median(P[m, 0])), float(np.median(P[m, 2]))


def profile_width_along_y(P: np.ndarray, bin_m: float = 0.015) -> Tuple[np.ndarray, np.ndarray]:
    y0, y1 = float(P[:, 1].min()), float(P[:, 1].max())
    n = max(4, int(math.ceil((y1 - y0) / bin_m)))
    k = np.minimum(((P[:, 1] - y0) / bin_m).astype(int), n - 1)
    prof = np.zeros(n, dtype=np.float64)
    for i in range(n):
        m = k == i
        if m.any():
            prof[i] = max(float(np.ptp(P[m, 0])), float(np.ptp(P[m, 2])))
    return prof, y0 + (np.arange(n) + 0.5) * bin_m


def make_textured_tube(
    pts: List[List[float]],
    r_list: List[float],
    uv_rect: Tuple[float, float, float, float],
    n_sides: int = 12,
    cap_ends: bool = True,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Build a clean UV-mapped tube along `pts` so spliced shield handles & Verlet tassels have 100% PBR UVs."""
    pts_a = np.asarray(pts, dtype=np.float64)
    M = len(pts_a)
    u0, v0, u1, v1 = uv_rect
    P_rows, UV_rows = [], []
    for i in range(M):
        d = pts_a[min(M - 1, i + 1)] - pts_a[max(0, i - 1)]
        d /= max(np.linalg.norm(d), 1e-9)
        up = np.array([1.0, 0.0, 0.0]) if abs(d[0]) < 0.85 else np.array([0.0, 1.0, 0.0])
        e1 = np.cross(d, up)
        e1 /= max(np.linalg.norm(e1), 1e-9)
        e2 = np.cross(d, e1)
        vv = v0 + (i / max(M - 1, 1)) * (v1 - v0)
        r = r_list[i]
        for k in range(n_sides + 1):
            ang = (k % n_sides) * (2.0 * math.pi / n_sides)
            P_rows.append(pts_a[i] + r * (math.cos(ang) * e1 + math.sin(ang) * e2))
            UV_rows.append([u0 + (k / float(n_sides)) * (u1 - u0), vv])

    stride = n_sides + 1
    T_list = []
    for i in range(M - 1):
        b0, b1 = i * stride, (i + 1) * stride
        for k in range(n_sides):
            T_list.append([b0 + k, b1 + k, b1 + k + 1])
            T_list.append([b0 + k, b1 + k + 1, b0 + k + 1])

    if cap_ends:
        for end_i, flip in ((0, True), (M - 1, False)):
            c_idx = len(P_rows)
            P_rows.append(pts_a[end_i].copy())
            UV_rows.append([0.5 * (u0 + u1), v0 if end_i == 0 else v1])
            base = end_i * stride
            for k in range(n_sides):
                if flip:
                    T_list.append([c_idx, base + k + 1, base + k])
                else:
                    T_list.append([c_idx, base + k, base + k + 1])

    P_arr = np.asarray(P_rows, dtype=np.float64)
    UV_arr = np.asarray(UV_rows, dtype=np.float32)
    T_arr = np.asarray(T_list, dtype=np.int64)
    N_arr = recompute_crease_normals(P_arr, T_arr, crease_deg=65.0)
    return P_arr, N_arr, UV_arr, T_arr


def build_ngao_verlet_tassel(
    P_ngao: np.ndarray, uv_gold: Tuple[float, float, float, float], uv_silk: Tuple[float, float, float, float]
) -> Dict[str, Any]:
    """Build 3-node Verlet `Tassel_0 -> Tassel_0_tip` plume at the Ngao lotus collar socket (`-Z` spine side).
    Child `Tassel_0` geometry spans `[0,0,0]..[0,0,+l1]`; grandchild `Tassel_0_tip` spans `[0,0,0]..[0,0,+l2]`."""
    # Find the wide lotus guard collar right below the glaive blade (~y in [0.55, 0.95] after grip placement)
    prof, yc = profile_width_along_y(P_ngao, bin_m=0.02)
    collar_m = (yc > 0.35) & (yc < 1.05)
    collar_y = float(yc[collar_m][np.argmax(prof[collar_m])]) if collar_m.any() else 0.72
    cx, cz = axis_at_y(P_ngao, collar_y, half=0.03)
    # Attach just behind the collar on -Z spine side so it hangs freely clear of the +Z cutting edge
    m_col = np.abs(P_ngao[:, 1] - collar_y) < 0.035
    z_back = float(np.percentile(P_ngao[m_col, 2], 12)) if m_col.any() else (cz - 0.024)

    l1 = 0.130
    l2 = 0.195
    # Segment 1: gilded bell cap + braided silk cord [0,0,0] -> [0,0,l1]
    pts1 = [[0.0, 0.0, z] for z in (0.0, 0.018, 0.036, 0.082, l1)]
    r1 = [0.008, 0.018, 0.013, 0.010, 0.013]
    P1, N1, UV1, T1 = make_textured_tube(pts1, r1, uv_gold, n_sides=10, cap_ends=True)

    # Segment 2: flaring silk horsehair/peacock plume [0,0,0] -> [0,0,l2]
    pts2 = [[0.0, 0.0, z] for z in (0.0, 0.025, 0.075, 0.135, 0.175, l2)]
    r2 = [0.012, 0.022, 0.028, 0.025, 0.016, 0.004]
    P2, N2, UV2, T2 = make_textured_tube(pts2, r2, uv_silk, n_sides=12, cap_ends=True)

    return {
        "translation": [round(cx, 4), round(collar_y - 0.025, 4), round(z_back, 4)],
        "l1": l1,
        "l2": l2,
        "seg1": (P1, N1, UV1, T1),
        "seg2": (P2, N2, UV2, T2),
    }


def orient_ria_item(
    spec: Dict[str, Any],
    P: np.ndarray,
    N: np.ndarray,
    UV: np.ndarray,
    T: np.ndarray,
    uv_gold: Tuple[float, float, float, float],
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, Dict[str, Any]]:
    """Deterministic, zero-guesswork orientation & grip placement for all 20 Lower & Upper Ria items."""
    mode = spec["mode"]
    length = float(spec["length"])
    extra: Dict[str, Any] = {}

    if spec.get("straighten_z_warp"):
        P = straighten_raw_z_warp(P)

    if mode == "bow_xy":
        # 1. Strip static bowstring BEFORE centering [0,0,0] on the wooden riser!
        P, N, UV, T = strip_bowstring_raw(P, N, UV, T)
        P = P - 0.5 * (P.min(0) + P.max(0))
        P = P @ R_BOW_XY.T
        N = N @ R_BOW_XY.T
        P *= length / max(1e-4, float(np.ptp(P[:, 1])))
        # Center [0,0,0] directly on the central lotus riser wood
        gx, gz = axis_at_y(P, 0.0, half=0.055)
        P -= np.array([gx, 0.0, gz])
        # Compute siyah nock endpoints on -Z string side
        y_abs = np.abs(P[:, 1])
        y_max = float(y_abs.max())
        nock_m = (y_abs >= 0.89 * y_max) & (y_abs <= 0.95 * y_max)
        y_nock = round(float(np.median(y_abs[nock_m])), 3)
        # Pick string groove side (-Z) of the siyah nocks
        z_nock = round(float(np.percentile(P[nock_m, 2], 25)), 3)
        z_nock = min(z_nock, -0.065)
        extra["string"] = [0.0, y_nock, z_nock, 0.0, -y_nock, z_nock]
        extra["arrow"] = "arrow"
        extra["arrow_arm"] = 1.65
        return P, N, UV, T, extra

    if mode == "shield":
        P = P - 0.5 * (P.min(0) + P.max(0))
        # Raw Meshy shield has front heraldry on +Z and upright crest on +Y:
        # rot_y(-90) maps +Z (front) -> -X (outward from LeftForeArm), +Y (crest top) -> +Y, +X -> +Z.
        R_sh = rot_y(-90.0)
        P = P @ R_sh.T
        N = N @ R_sh.T
        span = max(1e-4, max(float(np.ptp(P[:, 1])), float(np.ptp(P[:, 2]))))
        P *= length / span

        # Ensure extreme wrap-around wings (e.g. upper_ria_curved_shield) never curve behind +X into LeftForeArm/knuckles
        if float(np.ptp(P[:, 0])) > 0.12:
            x_med = float(np.median(P[:, 0]))
            P[:, 0] = x_med + (P[:, 0] - x_med) * (0.095 / float(np.ptp(P[:, 0])))
            N = recompute_crease_normals(P, T, crease_deg=52.0)

        y_mid = 0.5 * (float(P[:, 1].min()) + float(P[:, 1].max()))
        z_mid = 0.5 * (float(P[:, 2].min()) + float(P[:, 2].max()))
        y_sp = float(np.ptp(P[:, 1]))
        z_sp = float(np.ptp(P[:, 2]))
        c_m = (np.abs(P[:, 1] - y_mid) < 0.22 * y_sp) & (np.abs(P[:, 2] - z_mid) < 0.22 * z_sp)
        board_back_c = float(np.percentile(P[c_m, 0], 90)) if c_m.sum() >= 15 else float(np.percentile(P[:, 0], 88))
        board_back = max(board_back_c, float(np.percentile(P[:, 0], 96)) - 0.012)

        # Splice sculpted UV-textured rear handle bar + bolster pads on +X back so LeftHand holds a real 3D bar
        hy = min(0.082, max(0.048, 0.20 * y_sp))
        h_pts = [
            [board_back - 0.006, y_mid - hy, z_mid],
            [board_back + 0.014, y_mid - hy * 0.88, z_mid],
            [board_back + 0.034, y_mid - hy * 0.55, z_mid],
            [board_back + 0.036, y_mid, z_mid],
            [board_back + 0.034, y_mid + hy * 0.55, z_mid],
            [board_back + 0.014, y_mid + hy * 0.88, z_mid],
            [board_back - 0.006, y_mid + hy, z_mid],
        ]
        h_rad = [0.016, 0.014, 0.0125, 0.0125, 0.0125, 0.014, 0.016]
        Ph, Nh, UVh, Th = make_textured_tube(h_pts, h_rad, uv_gold, n_sides=10, cap_ends=True)
        n0 = len(P)
        P = np.vstack([P, Ph])
        N = np.vstack([N, Nh])
        UV = np.vstack([UV, UVh])
        T = np.vstack([T, Th + n0])

        # Seat grip at rear handle bar (+0.044 behind inner board center so curved rims clear LeftForeArm!)
        grip = np.array([board_back + 0.044, y_mid, z_mid])
        P -= grip

        # Rotate 180 deg around X so crest top (+Y) maps to -Y (thumb-side upright on LeftHand!)
        Rx180 = rot_x(180.0)
        P = P @ Rx180.T
        N = N @ Rx180.T
        extra["low_turn"] = 90
        return P, N, UV, T, extra

    if mode in ("sheath_mouth_neg_x", "sheath_mouth_pos_x"):
        P = P - 0.5 * (P.min(0) + P.max(0))
        R_sc = R_EDGE_POS_Y if mode == "sheath_mouth_neg_x" else R_MOUTH_POS_X
        # Rotate 180 deg around Y so the scabbard's convex cutting-edge belly faces +Z (matching the +Z blade edge!)
        # and the two belt-suspension rings + upturned chape face -Z (top/belt-side under hipSheathGroup Rx(+0.68)!)
        R_sc = rot_y(180.0) @ R_sc
        P = P @ R_sc.T
        N = N @ R_sc.T
        P *= length / max(1e-4, float(np.ptp(P[:, 1])))
        # Place scabbard mouth near [0, 0.04, 0] (top rim at y = +0.055, throat collar centered at y = +0.04,
        # chape extending down -Y with convex belly toward +Z and suspension rings + upturned tip on -Z!)
        y_hi = float(P[:, 1].max())
        throat_y = y_hi - 0.018
        gx, gz = axis_at_y(P, throat_y, half=0.03)
        P -= np.array([gx, y_hi - 0.055, gz])
        y_lo2, y_hi2 = float(P[:, 1].min()), float(P[:, 1].max())
        L_s = y_hi2 - y_lo2
        z_chape = float(P[P[:, 1] < y_lo2 + 0.12 * L_s, 2].mean())
        z_mid = float(P[(P[:, 1] > y_lo2 + 0.40 * L_s) & (P[:, 1] < y_lo2 + 0.65 * L_s), 2].mean())
        assert z_mid > z_chape + 0.008, f"{spec['id']}: convex belly must face +Z and upturned chape/rings -Z (got z_chape={z_chape:.3f}, z_mid={z_mid:.3f})"
        return P, N, UV, T, extra

    if mode == "crossbow":
        P = P - 0.5 * (P.min(0) + P.max(0))
        # rot_y(+90): -X_raw (stirrup/prod) -> +Z, +X_raw (buttstock) -> -Z, +Y_raw (nut/sight) -> +Y, +-Z_raw -> +-X
        R_cb = rot_y(90.0)
        P = P @ R_cb.T
        N = N @ R_cb.T
        P *= length / max(1e-4, float(np.ptp(P[:, 2])))

        # Locate central wooden tiller near x ~ 0 behind prod: trigger sits right under the lock (~46% from butt)
        zlo, zhi = float(P[:, 2].min()), float(P[:, 2].max())
        L_z = zhi - zlo
        trig_z = zlo + 0.46 * L_z
        m_neck = (np.abs(P[:, 0]) < 0.045) & (np.abs(P[:, 2] - trig_z) < 0.06)
        y_neck_lo = float(np.percentile(P[m_neck, 1], 18)) if m_neck.sum() >= 6 else -0.02
        y_neck_hi = float(np.percentile(P[m_neck, 1], 88)) if m_neck.sum() >= 6 else 0.06
        # Seat [0,0,0] at trigger finger grip so bolt-track/nut is at +Y (~+0.065) and trigger lever is toward -Y
        grip_y = y_neck_lo + 0.30 * (y_neck_hi - y_neck_lo)
        P -= np.array([0.0, grip_y, trig_z])

        # Compute exact forestock underside support (+Z) and rear buttstock keep-out (-Z)
        m_fore = (np.abs(P[:, 0]) < 0.045) & (P[:, 2] > 0.08) & (P[:, 2] < 0.28)
        y_fore = round(float(np.percentile(P[m_fore, 1], 30)) if m_fore.sum() >= 6 else 0.035, 3)
        m_butt = (np.abs(P[:, 0]) < 0.05) & (P[:, 2] < -0.10)
        y_stk = round(float(np.median(P[m_butt, 1])) if m_butt.sum() >= 6 else 0.015, 3)
        z_butt_end = round(max(float(P[:, 2].min()) + 0.04, -0.38), 3)

        extra["grip"] = "trigger"
        extra["support"] = [0.0, y_fore, 0.10, 0.0, y_fore, 0.26]
        extra["stock"] = [0.0, y_stk, -0.11, 0.0, y_stk, z_butt_end, 0.035, 0.018, 0.046]
        return P, N, UV, T, extra

    # Swords & Polearms / Spears / Staffs:
    P = P - 0.5 * (P.min(0) + P.max(0))
    R_w = R_EDGE_POS_Y if mode == "polearm_pos_y_edge" else R_EDGE_NEG_Y
    P = P @ R_w.T
    N = N @ R_w.T
    P *= length / max(1e-4, float(np.ptp(P[:, 1])))

    ylo, yhi = float(P[:, 1].min()), float(P[:, 1].max())
    L_y = yhi - ylo
    prof, yc = profile_width_along_y(P, bin_m=0.015)

    if mode == "blade_neg_y":
        # Find cross-guard peak in the lower 38% of total sword length
        hilt_m = yc < ylo + 0.38 * L_y
        if hilt_m.any():
            guard_idx = int(np.where(hilt_m)[0][np.argmax(prof[hilt_m])])
            guard_y = float(yc[guard_idx])
        else:
            guard_y = ylo + 0.22 * L_y
        off = 0.062 if length < 0.80 else 0.078
        grip_y = max(ylo + 0.07 * L_y, min(ylo + 0.24 * L_y, guard_y - off))
        # Center grip on handle core (excluding any +Z knuckle-bow on krabi by taking median X and 35th-pct Z on D-guard)
        m_g = np.abs(P[:, 1] - grip_y) <= 0.032
        gx = float(np.median(P[m_g, 0])) if m_g.any() else 0.0
        # For krabi's wide +Z knuckle-bow, handle core sits toward the -Z half of [z_min, z_max] at grip_y
        if spec["id"] == "msh_lower_ria_krabi" and m_g.any():
            z_lo_g = float(np.percentile(P[m_g, 2], 10))
            gz = z_lo_g + 0.018
        else:
            gz = float(np.median(P[m_g, 2])) if m_g.any() else 0.0
        P -= np.array([gx, grip_y, gz])
        b0 = round(max(0.06, guard_y - grip_y + 0.02), 3)
        b1 = round(float(P[:, 1].max()), 3)
        extra["blade"] = [b0, b1]
        if length >= 0.85:
            extra["support"] = [0.0, -0.09, 0.0, 0.0, -0.09, 0.0]
        return P, N, UV, T, extra

    # Polearms (`ngao`, `spear`, `staff`):
    frac = 0.42 if spec["kind"] == "staff" else 0.36
    grip_y = ylo + frac * L_y
    gx, gz = axis_at_y(P, grip_y, half=0.045)
    P -= np.array([gx, grip_y, gz])
    y_top = float(P[:, 1].max())
    if spec["id"] == "msh_lower_ria_ngao_polearm":
        b0 = round(0.32 * L_y, 3)
        extra["blade"] = [b0, round(y_top, 3)]
        extra["support"] = [0.0, 0.24, 0.0, 0.0, round(b0 - 0.08, 3), 0.0]
    elif spec["kind"] == "staff":
        b0 = round(0.42 * L_y, 3)
        extra["blade"] = [b0, round(y_top, 3)]
        extra["support"] = [0.0, 0.24, 0.0, 0.0, 0.68, 0.0]
    else:
        b0 = round(0.44 * L_y, 3)
        extra["blade"] = [b0, round(y_top, 3)]
        extra["support"] = [0.0, 0.26, 0.0, 0.0, 0.86, 0.0]
    return P, N, UV, T, extra


# ===========================================================================================================
# Binary glTF 2.0 Exporter (`<= 650 KB`, 1K PBR + 512 ORM + Lengyel TANGENTs + Optional Verlet Tassel_0)
# ===========================================================================================================

def pack_ria_glb_bytes(
    pid: str,
    P: np.ndarray,
    N: np.ndarray,
    UV: np.ndarray,
    T: np.ndarray,
    alb_pil: Image.Image,
    nrm_pil: Image.Image,
    orm_pil: Image.Image,
    tassel_spec: Optional[Dict[str, Any]] = None,
    alb_q: int = 95,
    nrm_q: int = 95,
    orm_q: int = 95,
) -> bytes:
    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

    def put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        arr_c = np.ascontiguousarray(arr)
        raw = arr_c.tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr_c), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr_c.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr_c.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    def make_mesh_prim(mname: str, Pm: np.ndarray, Nm: np.ndarray, UVm: np.ndarray, Tm: np.ndarray) -> Dict[str, Any]:
        Pf = Pm.astype(np.float32)
        Nf = (Nm / np.maximum(np.linalg.norm(Nm, axis=1, keepdims=True), 1e-9)).astype(np.float32)
        UVf = UVm.astype(np.float32)
        Ti32 = Tm.astype(np.int32)
        TANf = compute_lengyel_tangents(Pf, Nf, UVf, Ti32)
        ai_p = put_arr(Pf, 5126, "VEC3", 34962, minmax=True)
        ai_n = put_arr(Nf, 5126, "VEC3", 34962)
        ai_t = put_arr(TANf, 5126, "VEC4", 34962)
        ai_u = put_arr(UVf, 5126, "VEC2", 34962)
        if len(Pf) < 65535:
            ai_i = put_arr(Tm.reshape(-1).astype(np.uint16), 5123, "SCALAR", 34963)
        else:
            ai_i = put_arr(Tm.reshape(-1).astype(np.uint32), 5125, "SCALAR", 34963)
        return {
            "name": mname,
            "primitives": [{
                "attributes": {"POSITION": ai_p, "NORMAL": ai_n, "TANGENT": ai_t, "TEXCOORD_0": ai_u},
                "indices": ai_i,
                "material": 0,
            }],
        }

    meshes = [make_mesh_prim(pid, P, N, UV, T)]
    if tassel_spec is None:
        nodes: List[Dict[str, Any]] = [{"name": pid, "mesh": 0}]
    else:
        P1, N1, UV1, T1 = tassel_spec["seg1"]
        P2, N2, UV2, T2 = tassel_spec["seg2"]
        l1 = float(tassel_spec["l1"])
        l2 = float(tassel_spec["l2"])
        meshes.append(make_mesh_prim("Tassel_0_mesh", P1, N1, UV1, T1))
        meshes.append(make_mesh_prim("Tassel_0_tip_mesh", P2, N2, UV2, T2))
        nodes = [
            {"name": pid, "mesh": 0, "children": [1]},
            {"name": "Tassel_0", "mesh": 1, "translation": list(tassel_spec["translation"]), "children": [2], "extras": {"l1": l1, "l2": l2}},
            {"name": "Tassel_0_tip", "mesh": 2, "translation": [0.0, 0.0, l1]},
        ]

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def put_jpg(im: Image.Image, q: int, tag: str) -> int:
        buf = io.BytesIO()
        im.save(buf, "JPEG", quality=q, optimize=True)
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{pid}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = put_jpg(alb_pil, alb_q, "baseColor")
    tx_orm = put_jpg(orm_pil, orm_q, "orm")
    tx_nrm = put_jpg(nrm_pil, nrm_q, "normal")

    mat_def = {
        "name": f"prop.{pid}",
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.92},
    }

    off = 0
    packed = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        if pad:
            packed.append(b"\0" * pad)
            off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed.append(raw)
        off += len(raw)
    binb = b"".join(packed) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "godot/tools/intake_lower_upper_ria_arms.py"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": [mat_def],
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    return (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A)
        + js
        + struct.pack("<II", len(binb), 0x004E4942)
        + binb
    )


def build_manifest_bindings() -> Tuple[Dict[str, Any], List[Dict[str, Any]]]:
    """Suggested `peoples.json` (`shore_kin` / Lower & Upper Ria) and `combat-links.json` fighter bindings."""
    peoples_bindings = {
        "shore_kin": {
            "note": "Ria Sound & Arch Half-Diver militias, barge marines, and Heartland/Upper-Ria trade escorts",
            "recommended_holds": {
                "ria_barge_marine": {"R": "msh_lower_ria_daab", "L": "msh_lower_ria_round_shield"},
                "ria_krabi_duelist": {"R": "msh_lower_ria_krabi", "L": "msh_lower_ria_buckler_shield"},
                "ria_elephant_halberdier": {"R": "msh_lower_ria_ngao_polearm", "both": True},
                "ria_prasat_spearman": {"R": "msh_lower_ria_spear", "L": "msh_lower_ria_tower_shield"},
                "ria_river_archer": {"L": "msh_lower_ria_bow"},
                "upper_ria_royal_swordsman": {"R": "msh_upper_ria_khmer_sword", "L": "msh_upper_ria_oval_shield"},
                "upper_ria_skirmisher": {"R": "msh_upper_ria_short_sword", "L": "msh_upper_ria_curved_shield"},
                "upper_ria_prang_lancer": {"R": "msh_upper_ria_spear", "L": "msh_upper_ria_buckler_shield"},
                "upper_ria_archon_lector": {"R": "msh_upper_ria_staff", "both": True},
                "upper_ria_crossbow_arbalester": {"R": "msh_upper_ria_crossbow", "both": True},
            },
        },
        "lower_ria": {
            "emblem": "5-Headed Gilded Uktena River-Serpent",
            "weapons": [
                "msh_lower_ria_daab",
                "msh_lower_ria_daab_scabbard",
                "msh_lower_ria_krabi",
                "msh_lower_ria_ngao_polearm",
                "msh_lower_ria_spear",
                "msh_lower_ria_bow",
            ],
            "shields": [
                "msh_lower_ria_tower_shield",
                "msh_lower_ria_buckler_shield",
                "msh_lower_ria_oval_shield",
                "msh_lower_ria_round_shield",
                "msh_lower_ria_curved_shield",
            ],
        },
        "upper_ria": {
            "emblem": "Crested Silver-White Hongsa Water-Swan",
            "weapons": [
                "msh_upper_ria_khmer_sword",
                "msh_upper_ria_scabbard",
                "msh_upper_ria_short_sword",
                "msh_upper_ria_spear",
                "msh_upper_ria_staff",
                "msh_upper_ria_crossbow",
            ],
            "shields": [
                "msh_upper_ria_curved_shield",
                "msh_upper_ria_oval_shield",
                "msh_upper_ria_buckler_shield",
            ],
        },
    }

    combat_fighters = [
        {
            "id": "lower_ria_prasat_guard",
            "label": "Lower Ria Uktena Prasat Sword-Guard",
            "short": "Ria Daab Guard",
            "style": "sword",
            "hold": {"R": "msh_lower_ria_daab", "L": "msh_lower_ria_round_shield"},
            "people": "shore_kin",
            "body": "mpfb_male",
            "stats": {"melee_atk": 66, "melee_def": 68, "martial_arts": 42, "dodge": 48, "toughness": 64, "strength": 60, "dexterity": 66},
        },
        {
            "id": "lower_ria_ngao_vanguard",
            "label": "Lower Ria Ngao Elephant-Glaive Vanguard",
            "short": "Ngao Vanguard",
            "style": "polearm",
            "hold": {"R": "msh_lower_ria_ngao_polearm", "both": True},
            "people": "shore_kin",
            "body": "mpfb_male",
            "stats": {"melee_atk": 72, "melee_def": 62, "martial_arts": 38, "dodge": 44, "toughness": 68, "strength": 70, "dexterity": 64},
        },
        {
            "id": "lower_ria_naga_archer",
            "label": "Lower Ria Naga-Bow River Marine",
            "short": "Ria Archer",
            "style": "ranged",
            "hold": {"L": "msh_lower_ria_bow"},
            "people": "shore_kin",
            "body": "mpfb_female",
            "stats": {"melee_atk": 48, "melee_def": 46, "martial_arts": 36, "dodge": 62, "toughness": 52, "strength": 54, "dexterity": 76},
        },
        {
            "id": "upper_ria_preah_khan_champion",
            "label": "Upper Ria Hongsa Preah-Khan Champion",
            "short": "Hongsa Champion",
            "style": "sword",
            "hold": {"R": "msh_upper_ria_khmer_sword", "L": "msh_upper_ria_oval_shield"},
            "people": "shore_kin",
            "body": "mpfb_female",
            "stats": {"melee_atk": 70, "melee_def": 70, "martial_arts": 44, "dodge": 54, "toughness": 64, "strength": 60, "dexterity": 70},
        },
        {
            "id": "upper_ria_hongsa_arbalester",
            "label": "Upper Ria Hongsa Stirrup-Crossbow Marksman",
            "short": "Hongsa Crossbow",
            "style": "ranged",
            "hold": {"R": "msh_upper_ria_crossbow", "both": True},
            "people": "shore_kin",
            "body": "mpfb_male",
            "stats": {"melee_atk": 50, "melee_def": 52, "martial_arts": 32, "dodge": 54, "toughness": 58, "strength": 60, "dexterity": 78},
        },
    ]
    return peoples_bindings, combat_fighters


def run_intake() -> None:
    t0 = time.perf_counter()
    GODOT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    has_core_props = CORE_PROPS_DIR.is_dir()
    OUT_MANIFEST.parent.mkdir(parents=True, exist_ok=True)

    # Verify duplicate files in Downloads are skipped and identical to canonical upper_ria_khmer_sword
    canon_khmer = DL_DIR / "Meshy_AI_upper_ria_khmer_sword_20261129_texture.glb"
    for dup_suffix in (" (1)", " (2)"):
        dup_p = DL_DIR / f"Meshy_AI_upper_ria_khmer_sword_20261129_texture{dup_suffix}.glb"
        if dup_p.exists():
            assert dup_p.stat().st_size == canon_khmer.stat().st_size, f"Unexpected size mismatch on {dup_p.name}"

    assert len(RIA_ITEMS) == 20, f"Expected 20 Ria items, got {len(RIA_ITEMS)}"
    props_records: List[Dict[str, Any]] = []
    total_bytes = 0

    print("=== Ingesting 20 Lower & Upper Ria Meshy Weapons, Scabbards & Shields (1K PBR + Lengyel TANGENTs) ===")
    for idx, spec in enumerate(RIA_ITEMS, 1):
        src_path = DL_DIR / spec["src"]
        if not src_path.is_file():
            raise FileNotFoundError(f"Missing source GLB: {src_path}")

        rig = glbio.read_mesh(str(src_path))
        alb_pil, nrm_pil, orm_pil = extract_or_build_pbr_pil(rig, has_bare_steel=bool(spec.get("has_bare_steel", True)))
        uv_gold = find_gold_bronze_uv_patch(alb_pil)
        uv_silk = find_crimson_or_silk_uv_patch(alb_pil)

        raw_tris = len(rig.tri)
        target_tris = int(spec.get("target_tris", 3800))
        P_d, N_d, UV_d, T_d = decimate_adaptive_uv(rig.pos, rig.nrm, rig.uv, rig.tri, target_tris=target_tris)
        # Recompute smooth crease-preserving normals so thin blades & curved shields never facet-chatter
        N_d = recompute_crease_normals(P_d, T_d, crease_deg=52.0)

        P_f, N_f, UV_f, T_f, extra = orient_ria_item(spec, P_d, N_d, UV_d, T_d, uv_gold=uv_gold)

        tassel_spec = None
        if spec.get("add_tassel"):
            tassel_spec = build_ngao_verlet_tassel(P_f, uv_gold=uv_gold, uv_silk=uv_silk)

        pid = spec["id"]
        # Pack at highest JPEG quality (starting at Q95/Q95/Q95) that fits strictly <= 650 KB
        # while keeping 1024x1024 baseColorTexture + 1024x1024 normalTexture + 512x512 metallicRoughnessTexture!
        q_ladder = [
            (95, 95, 95, 0.0),
            (93, 92, 90, 0.35),
            (90, 88, 86, 0.45),
            (87, 84, 82, 0.55),
            (84, 80, 78, 0.65),
            (81, 76, 75, 0.75),
            (78, 73, 72, 0.85),
            (75, 70, 70, 0.95),
        ]
        glb_bytes = b""
        used_q = q_ladder[0][:3]
        for qa, qn, qo, n_blur in q_ladder:
            nrm_cur = nrm_pil.filter(ImageFilter.GaussianBlur(radius=n_blur)) if n_blur > 0.0 else nrm_pil
            glb_bytes = pack_ria_glb_bytes(
                pid, P_f, N_f, UV_f, T_f, alb_pil, nrm_cur, orm_pil, tassel_spec=tassel_spec, alb_q=qa, nrm_q=qn, orm_q=qo
            )
            used_q = (qa, qn, qo)
            if len(glb_bytes) <= MAX_GLB_BYTES:
                break
        if len(glb_bytes) > MAX_GLB_BYTES:
            # Final fallback: decimate mesh slightly while preserving full 1024px+1024px+512px PBR maps
            for trial_t in (2200, 1750):
                P_2, N_2, UV_2, T_2 = decimate_adaptive_uv(rig.pos, rig.nrm, rig.uv, rig.tri, target_tris=trial_t)
                N_2 = recompute_crease_normals(P_2, T_2, crease_deg=52.0)
                P_f, N_f, UV_f, T_f, extra = orient_ria_item(spec, P_2, N_2, UV_2, T_2, uv_gold=uv_gold)
                if spec.get("add_tassel"):
                    tassel_spec = build_ngao_verlet_tassel(P_f, uv_gold=uv_gold, uv_silk=uv_silk)
                for qa, qn, qo, n_blur in q_ladder[3:]:
                    nrm_cur = nrm_pil.filter(ImageFilter.GaussianBlur(radius=n_blur))
                    glb_bytes = pack_ria_glb_bytes(
                        pid, P_f, N_f, UV_f, T_f, alb_pil, nrm_cur, orm_pil, tassel_spec=tassel_spec, alb_q=qa, nrm_q=qn, orm_q=qo
                    )
                    used_q = (qa, qn, qo)
                    if len(glb_bytes) <= MAX_GLB_BYTES:
                        break
                if len(glb_bytes) <= MAX_GLB_BYTES:
                    break
        assert len(glb_bytes) <= MAX_GLB_BYTES, f"{pid}.glb exceeded 650 KB ({len(glb_bytes) / 1024.0:.1f} KB)"

        godot_glb = GODOT_PROPS_DIR / f"{pid}.glb"
        godot_glb.write_bytes(glb_bytes)
        if has_core_props:
            shutil.copy2(godot_glb, CORE_PROPS_DIR / f"{pid}.glb")
        total_bytes += len(glb_bytes)

        kind = spec["kind"]
        hand = "L" if kind in ("shield", "bow", "sheath") else "R"
        rec: Dict[str, Any] = {
            "id": pid,
            "label": spec["label"],
            "name": spec["label"],
            "hand": hand,
            "kind": kind,
            "glb": f"pieces/props/{pid}.glb",
            "grip": extra.get("grip", "fist"),
            "people": spec["people"],
            "ria_branch": spec["ria_branch"],
            "culture_label": spec["culture_label"],
            "subset": spec["subset"],
            "src": spec["src"],
        }
        if "subkind" in spec:
            rec["subkind"] = spec["subkind"]
        if "sheath" in spec:
            rec["sheath"] = spec["sheath"]
        if "for_weapon" in spec:
            rec["for_weapon"] = spec["for_weapon"]
        for k_ex in ("support", "blade", "stock", "low_turn", "arrow_arm", "string", "arrow"):
            if k_ex in extra:
                rec[k_ex] = extra[k_ex]
        if tassel_spec is not None:
            rec["tassel"] = {"node": "Tassel_0", "tip": "Tassel_0_tip", "l1": tassel_spec["l1"], "l2": tassel_spec["l2"]}

        props_records.append(rec)
        kb = len(glb_bytes) / 1024.0
        sp = np.ptp(P_f, axis=0).round(3).tolist()
        t_note = " + Tassel_0" if tassel_spec else ""
        print(
            f"  [{idx:2d}/20] {pid:32s} | {hand} | {kind:8s} | raw={raw_tris:4d} -> {len(T_f):4d} tris{t_note} | span={sp} | {kb:5.1f} KB"
        )

    peoples_bindings, combat_fighters = build_manifest_bindings()
    elapsed = round(time.perf_counter() - t0, 2)
    manifest = {
        "about": "Additive Lower & Upper Ria 1K PBR Meshy Arsenal Manifest (20 items: 11 Lower Ria + 9 Upper Ria). Merge `props` into `godot/data/characters/props.json` and `core/charactermodels/data/props.json`.",
        "culture": "lower_and_upper_ria_arms",
        "compile_seconds": elapsed,
        "prop_count": len(props_records),
        "total_glb_mb": round(total_bytes / (1024.0 * 1024.0), 3),
        "props": props_records,
        "suggested_peoples_bindings": peoples_bindings,
        "suggested_combat_links_fighters": combat_fighters,
    }
    OUT_MANIFEST.write_text(json.dumps(manifest, indent=2), encoding="utf-8", newline="\n")
    print(
        f"=== Completed 20/20 Lower & Upper Ria PBR GLBs ({manifest['total_glb_mb']} MiB total, max <= 650 KB) in {elapsed:.2f}s -> {OUT_MANIFEST} ==="
    )


if __name__ == "__main__":
    run_intake()
