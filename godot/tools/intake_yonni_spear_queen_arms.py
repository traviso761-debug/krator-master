#!/usr/bin/env python3
"""Additive Godot-Native 1K PBR Meshy Arsenal Intake Builder for the Yonni Spear-Queens
(`yonni` — Sfīra-Kandētæ) (`godot/tools/intake_yonni_spear_queen_arms.py`).

Ingests all 16 `spear_queens_*.glb` assets from `C:\\Users\\travi\\Downloads`, upgrades every primitive
to 100% PBR (`1024px` sRGB Albedo JPEG + `1024px` OpenGL Normal JPEG + `512px` glTF ORM
`R=AO, G=Roughness, B=Metallic` + analytical Lengyel `TANGENT`s, `<= 650 KB` per `.glb`, `0` untextured
primitives), strips static molded bowstrings while preserving tip collars, straightens out-of-plane warps,
attaches a 3-node Verlet `Tassel_0 -> Tassel_0_tip` crimson-and-gold plume to `msh_yonni_leaf_spear`,
splices textured rear shield handle bars with forearm camber clearance, and emits:
  - `godot/data/characters/pieces/props/msh_yonni_*.glb` (16 files)
  - `godot/tools/godot_native_garments/out/yonni_spear_queen_arms_manifest.json`

NEVER calls `import_arms.import_all()` and NEVER directly mutates `props.json` or `peoples.json`.
"""
from __future__ import annotations

import io
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[1]
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import glbio
from import_arms import connected_components_tris, rot_x, rot_y, rot_z, submesh
from intake_lower_upper_ria_arms import (
    MAX_GLB_BYTES,
    R_EDGE_NEG_Y,
    axis_at_y,
    compute_lengyel_tangents,
    decimate_adaptive_uv,
    extract_or_build_pbr_pil,
    find_gold_bronze_uv_patch,
    make_textured_tube,
    pack_ria_glb_bytes,
    profile_width_along_y,
    recompute_crease_normals,
    straighten_raw_z_warp,
)

DL_DIR = Path(r"C:\Users\travi\Downloads")
GODOT_PROPS_DIR = REPO_ROOT / "godot" / "data" / "characters" / "pieces" / "props"
OUT_MANIFEST = REPO_ROOT / "godot" / "tools" / "godot_native_garments" / "out" / "yonni_spear_queen_arms_manifest.json"

# Proper rotation mapping raw bow (+X/-X limbs, +Y riser belly, -Y siyah nocks/string, +Z flat face)
# -> (+Y/-Y limbs, +Z riser belly, -Z string side, +X flat face), det == +1.0:
R_YONNI_BOW = np.array([[0.0, 0.0, 1.0], [1.0, 0.0, 0.0], [0.0, 1.0, 0.0]], dtype=np.float64)


YONNI_ITEMS: List[Dict[str, Any]] = [
    {
        "src": "spear_queens_hook_gla.glb",
        "id": "msh_yonni_hook_glaive",
        "label": "Yonni Celestial Star-and-Emerald Hook Glaive",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.04,
        "mode": "vert_polearm_neg_x_edge",
        "has_bare_steel": True,
    },
    {
        "src": "spear_queens_trident.glb",
        "id": "msh_yonni_trident",
        "label": "Yonni Sfira-Kandetae Three-Tined Emerald Trident",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.04,
        "mode": "vert_polearm_neg_x_edge",
        "has_bare_steel": True,
    },
    {
        "src": "spear_queens_spike_sp.glb",
        "id": "msh_yonni_spike_spear",
        "label": "Yonni Scoured-Hills Armor-Piercing Spike Spear",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.02,
        "mode": "vert_polearm_neg_x_edge",
        "has_bare_steel": True,
    },
    {
        "src": "spear_queens_crescent.glb",
        "id": "msh_yonni_crescent_spear",
        "label": "Yonni Starry-Moon Crescent Glaive Spear",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.02,
        "mode": "vert_polearm_neg_x_edge",
        "has_bare_steel": True,
    },
    {
        "src": "spear_queens_leaf_spe.glb",
        "id": "msh_yonni_leaf_spear",
        "label": "Yonni Twin-Born Broad Leaf Spear",
        "kind": "spear",
        "subkind": "polearm",
        "length": 2.02,
        "mode": "vert_polearm_neg_x_edge",
        "add_tassel": True,
        "has_bare_steel": True,
    },
    {
        "src": "spear_queens_staff.glb",
        "id": "msh_yonni_staff",
        "label": "Yonni Twin-Emerald & Crimson-Ribbon Martial Staff",
        "kind": "staff",
        "subkind": "polearm",
        "length": 1.92,
        "mode": "horiz_staff",
        "straighten_z_warp": True,
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_curved_s.glb",
        "id": "msh_yonni_curved_sabre",
        "label": "Yonni Sun-Guard Emerald Curved Sabre",
        "kind": "sword",
        "length": 0.96,
        "sheath": "msh_yonni_scabbard",
        "mode": "horiz_blade_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "spear_queens_scabbard.glb",
        "id": "msh_yonni_scabbard",
        "label": "Yonni Solar-Burst & Starry-Cobalt Sabre Scabbard",
        "kind": "sheath",
        "length": 0.84,
        "for_weapon": "msh_yonni_curved_sabre",
        "mode": "yonni_sheath",
        "straighten_z_warp": True,
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_dagger.glb",
        "id": "msh_yonni_dagger",
        "label": "Yonni Ruby-Hilt Twin-Born Sidearm Dagger",
        "kind": "sword",
        "subkind": "dagger",
        "length": 0.52,
        "mode": "horiz_blade_neg_y",
        "has_bare_steel": True,
    },
    {
        "src": "spear_queens_chakram.glb",
        "id": "msh_yonni_chakram",
        "label": "Yonni Four-Ruby Celestial Wave War Chakram",
        "kind": "sword",
        "subkind": "chakram",
        "length": 0.42,
        "mode": "open_ring_chakram",
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_bow.glb",
        "id": "msh_yonni_bow",
        "label": "Yonni Emerald-Riser Celestial Recurve Bow",
        "kind": "bow",
        "length": 1.46,
        "mode": "yonni_bow",
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_tower_sh.glb",
        "id": "msh_yonni_tower_shield",
        "label": "Yonni Crimson-Sun & Star-Wave Scutum Tower Shield",
        "kind": "shield",
        "length": 1.06,
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_buckler_.glb",
        "id": "msh_yonni_buckler_shield",
        "label": "Yonni Eight-Rayed Compass-Star Buckler",
        "kind": "shield",
        "length": 0.58,
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_rectangu.glb",
        "id": "msh_yonni_rectangular_shield",
        "label": "Yonni Rising-Sun & Sea-Wave Rectangular Parrying Shield",
        "kind": "shield",
        "length": 0.86,
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_oval_shi.glb",
        "id": "msh_yonni_oval_shield",
        "label": "Yonni Solar-Eclipse & Star-Wave Vesica Oval Shield",
        "kind": "shield",
        "length": 0.96,
        "mode": "shield",
        "has_bare_steel": False,
    },
    {
        "src": "spear_queens_round_sh.glb",
        "id": "msh_yonni_round_shield",
        "label": "Yonni Sixteen-Rayed Sun-Boss Round Shield",
        "kind": "shield",
        "length": 0.84,
        "mode": "shield",
        "has_bare_steel": False,
    },
]


def find_yonni_crimson_silk_uv(alb_pil: Image.Image) -> Tuple[float, float, float, float]:
    """Locate a rich Yonni crimson silk swatch inside `alb_pil` for `msh_yonni_leaf_spear`'s Verlet tassel."""
    arr = np.asarray(alb_pil, dtype=np.float32) / 255.0
    blk = arr.reshape(64, 16, 64, 16, 3).mean(axis=(1, 3))
    r, g, b = blk[..., 0], blk[..., 1], blk[..., 2]
    crimson_s = (r - g) * 2.4 + (r - b) * 1.8 - np.abs(r - 0.62)
    by, bx = np.unravel_index(int(np.argmax(crimson_s)), crimson_s.shape)
    u0 = (bx * 16 + 3.0) / 1024.0
    v0 = (by * 16 + 3.0) / 1024.0
    u1 = ((bx + 1) * 16 - 3.0) / 1024.0
    v1 = ((by + 1) * 16 - 3.0) / 1024.0
    return (u0, v0, u1, v1)


def strip_yonni_bowstring_preserving_collars(
    P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Strip static molded bowstring cylinder + string knots (`y_max <= -0.074` or wide thin chord)
    while preserving the 4 ornate golden siyah tip collars (`comp[1..4]`)."""
    comps = connected_components_tris(P, T, min_tris=1)
    if len(comps) > 1:
        keep_mask = np.zeros(len(T), dtype=bool)
        full_x = float(np.ptp(P[:, 0]))
        for c in comps:
            vc = P[T[c].reshape(-1)]
            dx = float(np.ptp(vc[:, 0]))
            dy = float(np.ptp(vc[:, 1]))
            dz = float(np.ptp(vc[:, 2]))
            y_hi_c = float(vc[:, 1].max())
            # Drop wide thin chord spanning middle (`dx > 0.35 * full_x` and `dy < 0.015`)
            if dx > 0.35 * full_x and dy < 0.015 and len(c) < 250:
                continue
            # Drop tiny string knot loops hanging below the siyah nock (`y_hi_c <= -0.074` and `dz < 0.008`)
            if y_hi_c <= -0.074 and dz < 0.008 and len(c) < 150:
                continue
            keep_mask[c] = True
        if keep_mask.any():
            P, N, UV, T = submesh(P, N, UV, T, keep_mask)

    # Also guard against any welded chord triangles across the inner 76% of limb span
    half_L = 0.5 * float(np.ptp(P[:, 0]))
    tc = P[T].mean(axis=1)
    welded_chord = (np.abs(tc[:, 0]) < 0.76 * half_L) & (tc[:, 1] < -0.055) & (np.abs(tc[:, 2]) < 0.010)
    if welded_chord.any():
        P, N, UV, T = submesh(P, N, UV, T, ~welded_chord)
    return P, N, UV, T


def build_leaf_spear_verlet_tassel(
    P_spear: np.ndarray, uv_gold: Tuple[float, float, float, float], uv_crimson: Tuple[float, float, float, float]
) -> Dict[str, Any]:
    """Build 3-node Verlet `Tassel_0 -> Tassel_0_tip` crimson-and-gold plume below the Leaf Spear's emerald guard."""
    prof, yc = profile_width_along_y(P_spear, bin_m=0.02)
    collar_m = (yc > 0.55) & (yc < 1.10)
    collar_y = float(yc[collar_m][np.argmax(prof[collar_m])]) if collar_m.any() else 0.82
    cx, cz = axis_at_y(P_spear, collar_y - 0.03, half=0.025)
    m_col = np.abs(P_spear[:, 1] - (collar_y - 0.03)) < 0.03
    z_back = float(np.percentile(P_spear[m_col, 2], 12)) if m_col.any() else (cz - 0.022)

    l1 = 0.130
    l2 = 0.195
    pts1 = [[0.0, 0.0, z] for z in (0.0, 0.018, 0.036, 0.082, l1)]
    r1 = [0.008, 0.017, 0.013, 0.010, 0.013]
    P1, N1, UV1, T1 = make_textured_tube(pts1, r1, uv_gold, n_sides=10, cap_ends=True)

    pts2 = [[0.0, 0.0, z] for z in (0.0, 0.025, 0.075, 0.135, 0.175, l2)]
    r2 = [0.012, 0.022, 0.028, 0.025, 0.016, 0.004]
    P2, N2, UV2, T2 = make_textured_tube(pts2, r2, uv_crimson, n_sides=12, cap_ends=True)

    return {
        "translation": [round(cx, 4), round(collar_y - 0.035, 4), round(z_back, 4)],
        "l1": l1,
        "l2": l2,
        "seg1": (P1, N1, UV1, T1),
        "seg2": (P2, N2, UV2, T2),
    }


def orient_yonni_item(
    spec: Dict[str, Any],
    P: np.ndarray,
    N: np.ndarray,
    UV: np.ndarray,
    T: np.ndarray,
    uv_gold: Tuple[float, float, float, float],
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, Dict[str, Any]]:
    """Exact geometry-verified orientation & grip seating for all 16 Yonni Spear-Queen props."""
    mode = spec["mode"]
    length = float(spec["length"])
    extra: Dict[str, Any] = {}

    if mode == "yonni_bow":
        # 1. Strip static bowstring + knots FIRST while keeping the 4 golden siyah collars, then straighten Z(X) warp
        P, N, UV, T = strip_yonni_bowstring_preserving_collars(P, N, UV, T)
        P = straighten_raw_z_warp(P)
        P = P - 0.5 * (P.min(0) + P.max(0))
        P = P @ R_YONNI_BOW.T
        N = N @ R_YONNI_BOW.T
        P *= length / max(1e-4, float(np.ptp(P[:, 1])))
        # Center [0,0,0] on the emerald-studded central riser
        gx, gz = axis_at_y(P, 0.0, half=0.055)
        P -= np.array([gx, 0.0, gz])
        # Compute nock points right at the golden siyah collars (~85%..90% of y_max) on -Z string side
        y_abs = np.abs(P[:, 1])
        y_max = float(y_abs.max())
        nock_m = (y_abs >= 0.84 * y_max) & (y_abs <= 0.90 * y_max)
        y_nock = round(float(np.median(y_abs[nock_m])), 3)
        z_nock = round(float(np.percentile(P[nock_m, 2], 18)), 3)
        z_nock = min(z_nock, -0.075)
        extra["string"] = [0.0, y_nock, z_nock, 0.0, -y_nock, z_nock]
        extra["arrow"] = "arrow"
        extra["arrow_arm"] = 1.65
        return P, N, UV, T, extra

    if mode == "shield":
        P = P - 0.5 * (P.min(0) + P.max(0))
        # Raw Yonni shields all face +Z with upright sun/star crest at +Y (including wide rectangular_shield!):
        R_sh = rot_y(-90.0)
        P = P @ R_sh.T
        N = N @ R_sh.T
        span = max(1e-4, max(float(np.ptp(P[:, 1])), float(np.ptp(P[:, 2]))))
        P *= length / span

        # Relax extreme V-camber on tower/oval shields so outer wings never intersect LeftForeArm
        if float(np.ptp(P[:, 0])) > 0.115:
            x_med = float(np.median(P[:, 0]))
            P[:, 0] = x_med + (P[:, 0] - x_med) * (0.092 / float(np.ptp(P[:, 0])))
            N = recompute_crease_normals(P, T, crease_deg=52.0)

        y_mid = 0.5 * (float(P[:, 1].min()) + float(P[:, 1].max()))
        z_mid = 0.5 * (float(P[:, 2].min()) + float(P[:, 2].max()))
        y_sp = float(np.ptp(P[:, 1]))
        z_sp = float(np.ptp(P[:, 2]))
        c_m = (np.abs(P[:, 1] - y_mid) < 0.22 * y_sp) & (np.abs(P[:, 2] - z_mid) < 0.22 * z_sp)
        board_back_c = float(np.percentile(P[c_m, 0], 90)) if c_m.sum() >= 15 else float(np.percentile(P[:, 0], 88))
        board_back = max(board_back_c, float(np.percentile(P[:, 0], 96)) - 0.012)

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

        P -= np.array([board_back + 0.044, y_mid, z_mid])
        Rx180 = rot_x(180.0)
        P = P @ Rx180.T
        N = N @ Rx180.T
        extra["low_turn"] = 90
        return P, N, UV, T, extra

    if mode == "open_ring_chakram":
        P = P - 0.5 * (P.min(0) + P.max(0))
        # Rotate 45 deg in XY so the 4 sharp ruby-star points sit at diagonals, giving a smooth inner-rim grip segment!
        # Then rot_y(+90) places the chakram flat in the (Y, Z) blade plane (X thin).
        R_ck = rot_y(90.0) @ rot_z(45.0)
        P = P @ R_ck.T
        N = N @ R_ck.T
        span = max(1e-4, max(float(np.ptp(P[:, 1])), float(np.ptp(P[:, 2]))))
        P *= length / span

        # Measure inner radius of the open ring in (Y, Z)
        radii = np.hypot(P[:, 1], P[:, 2])
        r_inner = float(np.percentile(radii, 6))
        r_grip = r_inner + 0.016
        # Place [0,0,0] on the rear-lower inner rim (angle = -112 deg in Y,Z -> ring center shifts forward-up to +Y, +Z!)
        # That puts the entire 0.42 m razor ring ahead of the fist (+Y in [-0.03, +0.39], +Z forward) with ZERO wrist/forearm overlap!
        ang_g = math.radians(-112.0)
        grip_pt = np.array([0.0, r_grip * math.sin(ang_g), r_grip * math.cos(ang_g)])
        P -= grip_pt
        extra["blade"] = [0.05, round(float(P[:, 1].max()), 3)]
        return P, N, UV, T, extra

    if mode == "yonni_sheath":
        if spec.get("straighten_z_warp"):
            P = straighten_raw_z_warp(P)
        P = P - 0.5 * (P.min(0) + P.max(0))
        # Raw scabbard: -X_raw = mouth, +X_raw = upturned chape, -Y_raw = convex belly + throat tassel, +Y_raw = 2 gold rings + chape sweep
        # R_EDGE_NEG_Y maps: -X_raw -> +Y_grip (mouth), -Y_raw -> +Z_grip (convex belly), +Y_raw -> -Z_grip (suspension rings on -Z upper spine!)
        P = P @ R_EDGE_NEG_Y.T
        N = N @ R_EDGE_NEG_Y.T
        P *= length / max(1e-4, float(np.ptp(P[:, 1])))

        y_hi = float(P[:, 1].max())
        throat_y = y_hi - 0.022
        # Exclude the dangling crimson throat tassel (+Z > median + 0.03) when finding the scabbard tube axis!
        m_th = np.abs(P[:, 1] - throat_y) <= 0.032
        if m_th.any():
            z_lo_t = float(np.percentile(P[m_th, 2], 12))
            m_tube = m_th & (P[:, 2] <= z_lo_t + 0.065)
            gx = float(np.median(P[m_tube, 0])) if m_tube.any() else 0.0
            gz = float(np.median(P[m_tube, 2])) if m_tube.any() else 0.0
        else:
            gx = gz = 0.0
        P -= np.array([gx, y_hi - 0.055, gz])
        return P, N, UV, T, extra

    if mode == "vert_polearm_neg_x_edge":
        # Raw polearms 1..5 stand along +Y_raw (+Y = head, -X = silver convex cutting arc / prong plane):
        # rot_y(+90) maps +Y_raw -> +Y_grip, -X_raw -> +Z_grip (convex cutting edge / prong plane), +Z_raw -> +X_grip.
        P = P - 0.5 * (P.min(0) + P.max(0))
        R_vp = rot_y(90.0)
        P = P @ R_vp.T
        N = N @ R_vp.T
        P *= length / max(1e-4, float(np.ptp(P[:, 1])))
        ylo, yhi = float(P[:, 1].min()), float(P[:, 1].max())
        L_y = yhi - ylo
        grip_y = ylo + 0.36 * L_y
        gx, gz = axis_at_y(P, grip_y, half=0.045)
        P -= np.array([gx, grip_y, gz])
        b0 = round(0.36 * L_y, 3)
        extra["blade"] = [b0, round(float(P[:, 1].max()), 3)]
        extra["support"] = [0.0, 0.25, 0.0, 0.0, round(max(0.56, b0 - 0.08), 3), 0.0]
        return P, N, UV, T, extra

    if mode == "horiz_staff":
        if spec.get("straighten_z_warp"):
            P = straighten_raw_z_warp(P)
        P = P - 0.5 * (P.min(0) + P.max(0))
        P = P @ R_EDGE_NEG_Y.T
        N = N @ R_EDGE_NEG_Y.T
        P *= length / max(1e-4, float(np.ptp(P[:, 1])))
        ylo, yhi = float(P[:, 1].min()), float(P[:, 1].max())
        L_y = yhi - ylo
        grip_y = ylo + 0.44 * L_y
        # Central wooden shaft sits near grip_y (free of the end ribbons)
        gx, gz = axis_at_y(P, grip_y, half=0.04)
        P -= np.array([gx, grip_y, gz])
        extra["blade"] = [round(0.40 * L_y, 3), round(float(P[:, 1].max()), 3)]
        extra["support"] = [0.0, 0.24, 0.0, 0.0, 0.68, 0.0]
        return P, N, UV, T, extra

    # mode == "horiz_blade_neg_y" (`curved_sabre`, `dagger`):
    P = P - 0.5 * (P.min(0) + P.max(0))
    P = P @ R_EDGE_NEG_Y.T
    N = N @ R_EDGE_NEG_Y.T
    P *= length / max(1e-4, float(np.ptp(P[:, 1])))
    ylo, yhi = float(P[:, 1].min()), float(P[:, 1].max())
    L_y = yhi - ylo

    # Exclude dangling pommel tassels (+Z > +0.045 in lower 22% of length) when measuring guard & cylindrical handle core!
    core_m = ~((P[:, 1] < ylo + 0.24 * L_y) & (P[:, 2] > float(np.median(P[:, 2])) + 0.035))
    P_core = P[core_m] if core_m.sum() >= 50 else P
    prof, yc = profile_width_along_y(P_core, bin_m=0.012)
    ylo_c = float(P_core[:, 1].min())
    L_c = float(P_core[:, 1].max()) - ylo_c
    hilt_m = (yc >= ylo_c + 0.12 * L_c) & (yc <= ylo_c + 0.42 * L_c)
    guard_y = float(yc[hilt_m][np.argmax(prof[hilt_m])]) if hilt_m.any() else (ylo_c + 0.25 * L_c)
    off = 0.048 if length < 0.65 else 0.076
    grip_y = max(ylo_c + 0.08 * L_c, min(ylo_c + 0.26 * L_c, guard_y - off))

    m_g = core_m & (np.abs(P[:, 1] - grip_y) <= 0.025)
    gx = float(np.median(P[m_g, 0])) if m_g.sum() >= 4 else 0.0
    gz = float(np.median(P[m_g, 2])) if m_g.sum() >= 4 else 0.0
    P -= np.array([gx, grip_y, gz])
    b0 = round(max(0.05, guard_y - grip_y + 0.015), 3)
    b1 = round(float(P[:, 1].max()), 3)
    extra["blade"] = [b0, b1]
    if length >= 0.80:
        extra["support"] = [0.0, -0.09, 0.0, 0.0, -0.09, 0.0]
    return P, N, UV, T, extra


def build_yonni_manifest_bindings() -> Tuple[Dict[str, Any], List[Dict[str, Any]]]:
    """Suggested `yonni` (`mpfb_female` Spear-Queen) tier hold bindings & `combat-links.json` archetypes."""
    peoples_bindings = {
        "yonni": {
            "name": "Yonni Spear-Queens (Sfira-Kandetae)",
            "female_dimorphism_scale": 1.10,
            "male_dimorphism_scale": 0.92,
            "tier_holds_female": {
                "spear_queen_phalanx": {"R": "msh_yonni_spike_spear", "L": "msh_yonni_tower_shield"},
                "twin_born_halberdier": {"R": "msh_yonni_hook_glaive", "both": True},
                "crescent_moon_warden": {"R": "msh_yonni_crescent_spear", "both": True},
                "trident_reef_champion": {"R": "msh_yonni_trident", "L": "msh_yonni_oval_shield"},
                "leaf_spear_captain": {"R": "msh_yonni_leaf_spear", "L": "msh_yonni_round_shield"},
                "solar_sabre_matriarch": {"R": "msh_yonni_curved_sabre", "L": "msh_yonni_buckler_shield"},
                "chakram_skirmisher": {"R": "msh_yonni_chakram", "L": "msh_yonni_rectangular_shield"},
                "scoured_hills_dagger_scout": {"R": "msh_yonni_dagger", "L": "msh_yonni_buckler_shield"},
                "sfira_temple_lector": {"R": "msh_yonni_staff", "both": True},
                "celestial_bow_huntress": {"L": "msh_yonni_bow"},
            },
        }
    }

    combat_fighters = [
        {
            "id": "yonni_twin_spear_queen",
            "label": "Yonni Sfira-Kandetae Leaf-Spear Queen",
            "short": "Spear-Queen",
            "style": "polearm",
            "hold": {"R": "msh_yonni_leaf_spear", "L": "msh_yonni_tower_shield"},
            "people": "yonni",
            "body": "mpfb_female",
            "scale": 1.10,
            "stats": {"melee_atk": 74, "melee_def": 72, "martial_arts": 48, "dodge": 54, "toughness": 72, "strength": 72, "dexterity": 68},
        },
        {
            "id": "yonni_crescent_glaive_sister",
            "label": "Yonni Crescent-Moon Glaive Vanguard",
            "short": "Crescent Sister",
            "style": "polearm",
            "hold": {"R": "msh_yonni_crescent_spear", "both": True},
            "people": "yonni",
            "body": "mpfb_female",
            "scale": 1.10,
            "stats": {"melee_atk": 76, "melee_def": 66, "martial_arts": 46, "dodge": 58, "toughness": 68, "strength": 74, "dexterity": 70},
        },
        {
            "id": "yonni_solar_sabre_duelist",
            "label": "Yonni Sun-Guard Sabre & Buckler Champion",
            "short": "Yonni Sabre",
            "style": "sword",
            "hold": {"R": "msh_yonni_curved_sabre", "L": "msh_yonni_buckler_shield"},
            "people": "yonni",
            "body": "mpfb_female",
            "scale": 1.10,
            "stats": {"melee_atk": 72, "melee_def": 70, "martial_arts": 50, "dodge": 62, "toughness": 66, "strength": 66, "dexterity": 74},
        },
        {
            "id": "yonni_chakram_dancer",
            "label": "Yonni Four-Ruby Chakram & Wave-Shield Skirmisher",
            "short": "Chakram Sister",
            "style": "sword",
            "hold": {"R": "msh_yonni_chakram", "L": "msh_yonni_rectangular_shield"},
            "people": "yonni",
            "body": "mpfb_female",
            "scale": 1.10,
            "stats": {"melee_atk": 68, "melee_def": 66, "martial_arts": 56, "dodge": 70, "toughness": 62, "strength": 64, "dexterity": 78},
        },
        {
            "id": "yonni_emerald_bow_huntress",
            "label": "Yonni Scoured-Hills Recurve Bow Huntress",
            "short": "Yonni Huntress",
            "style": "ranged",
            "hold": {"L": "msh_yonni_bow"},
            "people": "yonni",
            "body": "mpfb_female",
            "scale": 1.10,
            "stats": {"melee_atk": 54, "melee_def": 52, "martial_arts": 44, "dodge": 66, "toughness": 60, "strength": 64, "dexterity": 80},
        },
    ]
    return peoples_bindings, combat_fighters


def run_intake() -> None:
    t0 = time.perf_counter()
    GODOT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    OUT_MANIFEST.parent.mkdir(parents=True, exist_ok=True)

    assert len(YONNI_ITEMS) == 16, f"Expected 16 Yonni items, got {len(YONNI_ITEMS)}"
    props_records: List[Dict[str, Any]] = []
    total_bytes = 0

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

    print("=== Ingesting 16 Yonni Spear-Queen Meshy Weapons, Scabbard & Shields (1K PBR + Lengyel TANGENTs) ===")
    for idx, spec in enumerate(YONNI_ITEMS, 1):
        src_path = DL_DIR / spec["src"]
        if not src_path.is_file():
            raise FileNotFoundError(f"Missing source GLB: {src_path}")

        rig = glbio.read_mesh(str(src_path))
        alb_pil, nrm_pil, orm_pil = extract_or_build_pbr_pil(rig, has_bare_steel=bool(spec.get("has_bare_steel", True)))
        uv_gold = find_gold_bronze_uv_patch(alb_pil)
        uv_crimson = find_yonni_crimson_silk_uv(alb_pil)

        raw_tris = len(rig.tri)
        P_d, N_d, UV_d, T_d = decimate_adaptive_uv(rig.pos, rig.nrm, rig.uv, rig.tri, target_tris=3600)
        N_d = recompute_crease_normals(P_d, T_d, crease_deg=52.0)

        P_f, N_f, UV_f, T_f, extra = orient_yonni_item(spec, P_d, N_d, UV_d, T_d, uv_gold=uv_gold)

        tassel_spec = None
        if spec.get("add_tassel"):
            tassel_spec = build_leaf_spear_verlet_tassel(P_f, uv_gold=uv_gold, uv_crimson=uv_crimson)

        pid = spec["id"]
        glb_bytes = b""
        for qa, qn, qo, n_blur in q_ladder:
            nrm_cur = nrm_pil.filter(ImageFilter.GaussianBlur(radius=n_blur)) if n_blur > 0.0 else nrm_pil
            glb_bytes = pack_ria_glb_bytes(
                pid, P_f, N_f, UV_f, T_f, alb_pil, nrm_cur, orm_pil, tassel_spec=tassel_spec, alb_q=qa, nrm_q=qn, orm_q=qo
            )
            if len(glb_bytes) <= MAX_GLB_BYTES:
                break
        if len(glb_bytes) > MAX_GLB_BYTES:
            for trial_t in (2200, 1750):
                P_2, N_2, UV_2, T_2 = decimate_adaptive_uv(rig.pos, rig.nrm, rig.uv, rig.tri, target_tris=trial_t)
                N_2 = recompute_crease_normals(P_2, T_2, crease_deg=52.0)
                P_f, N_f, UV_f, T_f, extra = orient_yonni_item(spec, P_2, N_2, UV_2, T_2, uv_gold=uv_gold)
                if spec.get("add_tassel"):
                    tassel_spec = build_leaf_spear_verlet_tassel(P_f, uv_gold=uv_gold, uv_crimson=uv_crimson)
                for qa, qn, qo, n_blur in q_ladder[3:]:
                    nrm_cur = nrm_pil.filter(ImageFilter.GaussianBlur(radius=n_blur))
                    glb_bytes = pack_ria_glb_bytes(
                        pid, P_f, N_f, UV_f, T_f, alb_pil, nrm_cur, orm_pil, tassel_spec=tassel_spec, alb_q=qa, nrm_q=qn, orm_q=qo
                    )
                    if len(glb_bytes) <= MAX_GLB_BYTES:
                        break
                if len(glb_bytes) <= MAX_GLB_BYTES:
                    break

        assert len(glb_bytes) <= MAX_GLB_BYTES, f"{pid}.glb exceeded 650 KB ({len(glb_bytes) / 1024.0:.1f} KB)"
        (GODOT_PROPS_DIR / f"{pid}.glb").write_bytes(glb_bytes)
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
            "people": "yonni",
            "culture_label": "Yonni Spear-Queens (Sfira-Kandetae)",
            "subset": "Yonni Spear-Queen Celestial Panoply",
            "src": spec["src"],
            "godot_native": True,
        }
        if "subkind" in spec:
            rec["subkind"] = spec["subkind"]
        if "sheath" in spec:
            rec["sheath"] = spec["sheath"]
        if "for_weapon" in spec:
            rec["for_weapon"] = spec["for_weapon"]
        for k_ex in ("support", "blade", "low_turn", "arrow_arm", "string", "arrow"):
            if k_ex in extra:
                rec[k_ex] = extra[k_ex]
        if tassel_spec is not None:
            rec["tassel"] = {"node": "Tassel_0", "tip": "Tassel_0_tip", "l1": tassel_spec["l1"], "l2": tassel_spec["l2"]}

        props_records.append(rec)
        kb = len(glb_bytes) / 1024.0
        sp = np.ptp(P_f, axis=0).round(3).tolist()
        t_note = " + Tassel_0" if tassel_spec else ""
        print(
            f"  [{idx:2d}/16] {pid:32s} | {hand} | {kind:8s} | raw={raw_tris:4d} -> {len(T_f):4d} tris{t_note} | span={sp} | {kb:5.1f} KB"
        )

    peoples_bindings, combat_fighters = build_yonni_manifest_bindings()
    elapsed = round(time.perf_counter() - t0, 2)
    manifest = {
        "about": "Additive Yonni Spear-Queens (Sfira-Kandetae) 1K PBR Meshy Arsenal Manifest (16 items).",
        "culture": "yonni_arms",
        "compile_seconds": elapsed,
        "prop_count": len(props_records),
        "total_glb_mb": round(total_bytes / (1024.0 * 1024.0), 3),
        "props": props_records,
        "suggested_peoples_bindings": peoples_bindings,
        "suggested_combat_links_fighters": combat_fighters,
    }
    OUT_MANIFEST.write_text(json.dumps(manifest, indent=2), encoding="utf-8", newline="\n")
    print(
        f"=== Completed 16/16 Yonni Spear-Queen PBR GLBs ({manifest['total_glb_mb']} MiB total, max <= 650 KB) in {elapsed:.2f}s -> {OUT_MANIFEST} ==="
    )


if __name__ == "__main__":
    run_intake()
