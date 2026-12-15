#!/usr/bin/env python3
"""
Modular Pan-Cultural Trade Cargo, Bulk Storage Containers & Swappable Cultural Packaging Kit
Outputs 34 binary glTF 2.0 (.glb) assets into godot/data/props/trade/:
  - 25 Generic Pan-Cultural Base Trade Cargo & Treasury Parcels (<item>.glb, 250..900 tris)
  -  8 Generic Pan-Cultural Bulk Storage Containers (container_<kind>.glb, 300..1100 tris)
  -  1 Swappable Cultural Packaging & Emblem Kit (cultural_packaging_kit.glb, 45 root Node3Ds:
       Emblem_<culture>, Seal_<culture>, Flourish_<culture> across 15 Krator cultures, 40..180 tris each)

Coordinate & PBR Contract:
  - 1.0 Godot unit = 1.00 m, +Y up, +Z front clasp/label face.
  - Exact Bottom-Center Resting Plane on all 24 cargo props & 8 containers:
      min_y = 0.000 m (|min_y| <= 0.0015), center_x = 0.000 m, center_z = 0.000 m, exact [W, D, H].
  - Standardized Node3D sockets on every cargo prop & container:
      Socket_Emblem_Front, Socket_Seal_Top, Socket_Flourish_Tie (local +Z pointing outward from surface).
  - Lengyel VEC4 tangents, allow_nan=False, lossless PNG ORM + Normal + high-quality Albedo:
      * Strict 0.00 metalness across all dielectric materials and ALL pixels of Kimr!
      * Zero cloth & zero iron on Lizardmen!
      * Metallic >= 0.85 on brass/bronze/silver/gold/iron/tin/copper/lead hardware; Roughness in [0.30, 0.92].
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"

TAU = 2.0 * math.pi
TILE_CELL = 256
TILE_GUTTER = 12
TILE_CORE = TILE_CELL - 2 * TILE_GUTTER  # 232 px core + 12 px periodic/clamped gutter per side


# ==============================================================================
# 1. ROTATION, QUATERNION & SURFACE-NORMAL BASIS HELPERS
# ==============================================================================

def _rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float32)


def _rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float32)


def _rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float32)


def _basis_from_y(axis_dir: np.ndarray | Tuple[float, float, float]) -> np.ndarray:
    y_ax = np.asarray(axis_dir, dtype=np.float64)
    n = float(np.linalg.norm(y_ax))
    if n < 1e-9:
        return np.eye(3, dtype=np.float32)
    y_ax /= n
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-9)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


def _socket_quat_from_normal(
    outward_nrm: Tuple[float, float, float] | np.ndarray,
    up_hint: Tuple[float, float, float] | np.ndarray = (0.0, 1.0, 0.0),
) -> List[float]:
    """Builds a right-handed glTF rotation quaternion [qx, qy, qz, qw] whose local +Z = outward_nrm."""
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


def _hex_rgb(h: str) -> np.ndarray:
    s = h.lstrip("#")
    return np.array([int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16)], dtype=np.float32) / 255.0


# ==============================================================================
# 2. PBR TILE & 12-CULTURE RELIEF SYNTHESIZER
# ==============================================================================

class TileData:
    def __init__(self, name: str, is_metal: bool, alb: np.ndarray, orm: np.ndarray, nrm: np.ndarray) -> None:
        self.name = name
        self.is_metal = is_metal
        self.alb = np.clip(alb, 0.0, 1.0).astype(np.float32)
        orm_c = np.clip(orm, 0.0, 1.0).astype(np.float32)
        # Enforce PBR Roughness in [0.30, 0.92] and strict Metallic separation!
        orm_c[..., 0] = np.clip(orm_c[..., 0], 0.45, 1.00)
        orm_c[..., 1] = np.clip(orm_c[..., 1], 0.30, 0.92)
        if is_metal:
            orm_c[..., 2] = np.clip(orm_c[..., 2], 0.86, 0.96)
        else:
            orm_c[..., 2] = 0.0
        self.orm = orm_c
        self.nrm = np.clip(nrm, 0.0, 1.0).astype(np.float32)


def _load_lib_rgb(mat_name: str, fn: str = "albedo.jpg", size: int = TILE_CORE) -> Optional[np.ndarray]:
    base_dir = (REPO_ROOT / "core" / "materials" / mat_name) if mat_name.startswith("patterns/") else (MAT_LIB_DIR / mat_name)
    for cand_fn in (fn, fn.replace(".jpg", ".png"), fn.replace(".png", ".jpg")):
        p = base_dir / cand_fn
        if p.is_file() and os.path.getsize(p) > 2048:
            with Image.open(p) as im:
                im = im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS)
                return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _make_tileable(arr: np.ndarray, blend_px: int = 28) -> np.ndarray:
    h, w = arr.shape[:2]
    b = min(blend_px, h // 4, w // 4)
    shifted = np.roll(np.roll(arr, h // 2, axis=0), w // 2, axis=1)
    wy = np.ones(h, dtype=np.float32)
    wx = np.ones(w, dtype=np.float32)
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, math.pi, b, dtype=np.float32))
    wy[:b], wy[-b:] = ramp, ramp[::-1]
    wx[:b], wx[-b:] = ramp, ramp[::-1]
    mask = wy[:, None] * wx[None, :]
    if arr.ndim == 3:
        mask = mask[..., None]
    return arr * mask + shifted * (1.0 - mask)


def _periodic_fbm(size: int, freqs: List[int], amps: List[float], seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    y = np.arange(size, dtype=np.float32)[:, None] / size
    x = np.arange(size, dtype=np.float32)[None, :] / size
    acc = np.zeros((size, size), dtype=np.float32)
    for f, amp in zip(freqs, amps):
        for _ in range(4):
            kx = int(rng.integers(-f, f + 1))
            ky = int(rng.integers(-f, f + 1))
            if kx == 0 and ky == 0:
                kx = f
            ph = float(rng.uniform(0.0, TAU))
            acc += amp * 0.5 * np.cos(TAU * (kx * x + ky * y) + ph)
    mn, mx = float(acc.min()), float(acc.max())
    return (acc - mn) / (mx - mn) if mx - mn > 1e-6 else acc


def _height_to_normal(height: np.ndarray, strength: float = 2.6) -> np.ndarray:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx, ny = -dx, -dy
    nz = np.ones_like(height)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    return np.stack([nx * inv * 0.5 + 0.5, ny * inv * 0.5 + 0.5, nz * inv * 0.5 + 0.5], axis=-1)


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, weight: float = 0.45) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([weight, weight, 1.0], dtype=np.float32)
    rx, ry = b[..., 0] + d[..., 0], b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.25, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1)


def synthesize_tile_library() -> Dict[str, TileData]:
    S = TILE_CORE
    print("[PBR] Synthesizing pan-cultural cargo & 12-culture packaging PBR tiles ...")
    fbm_a = _periodic_fbm(S, [2, 4, 8, 16], [0.44, 0.28, 0.18, 0.10], seed=101)
    fbm_b = _periodic_fbm(S, [3, 6, 12, 24], [0.40, 0.30, 0.20, 0.10], seed=211)
    fbm_fine = _periodic_fbm(S, [8, 16, 32, 48], [0.38, 0.28, 0.20, 0.14], seed=307)
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S

    lib_cache: Dict[Tuple[str, str], Optional[np.ndarray]] = {}

    def _lib(mat: str, fn: str = "albedo.jpg") -> Optional[np.ndarray]:
        k = (mat, fn)
        if k not in lib_cache:
            m = _load_lib_rgb(mat, fn, S)
            lib_cache[k] = _make_tileable(m) if m is not None else None
        return lib_cache[k]

    def _make_surf(
        name: str, hex_col: str, rough_base: float, rough_var: float,
        is_metal: bool = False, met_val: float = 0.0,
        lib_mat: Optional[str] = None, proc_h: Optional[np.ndarray] = None,
        tint_strength: float = 0.72, nrm_strength: float = 2.4,
    ) -> TileData:
        target = _hex_rgb(hex_col)
        base_alb = _lib(lib_mat, "albedo.jpg") if lib_mat else None
        base_nrm = _lib(lib_mat, "normal.jpg") if lib_mat else None
        raw_h = proc_h if proc_h is not None else (0.55 * fbm_a + 0.45 * fbm_fine)
        h = np.broadcast_to(np.asarray(raw_h, dtype=np.float32), (S, S)).copy()
        if base_alb is not None:
            lum = base_alb.mean(axis=-1, keepdims=True)
            mean_l = max(float(lum.mean()), 0.12)
            rel = np.clip(lum / mean_l, 0.55, 1.45)
            alb = (target[None, None, :] * rel) * tint_strength + base_alb * (1.0 - tint_strength)
        else:
            mod = 0.86 + 0.28 * (0.6 * fbm_a + 0.4 * h)
            alb = target[None, None, :] * mod[..., None]
        ao = np.clip(0.94 - 0.22 * (1.0 - h), 0.58, 1.0)
        rgh = np.clip(rough_base + rough_var * (fbm_b - 0.5), 0.30, 0.92)
        met = np.full((S, S), met_val if is_metal else 0.0, dtype=np.float32)
        nrm = _height_to_normal(h, nrm_strength)
        if base_nrm is not None:
            nrm = _blend_normals(nrm, base_nrm, 0.45)
        return TileData(name, is_metal, alb, np.stack([ao, rgh, met], axis=-1), nrm)

    weave_coarse = 0.5 + 0.25 * np.sin(TAU * xx * 34.0) + 0.25 * np.sin(TAU * yy * 34.0)
    weave_fine = 0.5 + 0.25 * np.sin(TAU * xx * 56.0) + 0.25 * np.sin(TAU * yy * 56.0)
    rope_lay = 0.5 + 0.5 * np.sin(TAU * (xx * 18.0 + yy * 9.0))
    straw_rib = 0.5 + 0.38 * np.sin(TAU * xx * 42.0) + 0.12 * fbm_fine
    wicker_h = 0.5 + 0.30 * np.sin(TAU * xx * 20.0) * np.cos(TAU * yy * 10.0) + 0.20 * np.sin(TAU * yy * 24.0)
    wood_grain = 0.5 + 0.32 * np.sin(TAU * (xx * 14.0 + 0.25 * fbm_a)) + 0.18 * fbm_fine
    fleece_tuft = np.clip(0.55 * fbm_a + 0.45 * np.abs(np.sin(TAU * xx * 10.0) * np.sin(TAU * yy * 10.0)), 0.0, 1.0)

    tiles: Dict[str, TileData] = {}

    # --- A. Pan-Cultural Dielectric Materials (metallic == 0.00 strictly) ---
    tiles["burlap_natural"] = _make_surf("burlap_natural", "#E0D1A8", 0.86, 0.10, False, 0.0, "cloth.weave.burlap", weave_coarse, 0.78, 2.8)
    tiles["cotton_flour"] = _make_surf("cotton_flour", "#F0E6CC", 0.84, 0.10, False, 0.0, "cloth.cotton.coarse", weave_fine, 0.82, 2.2)
    tiles["white_flour"] = _make_surf("white_flour", "#FAF6EE", 0.90, 0.04, False, 0.0, "ground.salt", fbm_fine, 0.88, 1.8)
    tiles["hemp_rope"] = _make_surf("hemp_rope", "#BA9E6A", 0.82, 0.10, False, 0.0, "fibre.rope.twist", rope_lay, 0.75, 3.0)
    tiles["frostoat_straw"] = _make_surf("frostoat_straw", "#D1B261", 0.78, 0.12, False, 0.0, "straw.plaited", straw_rib, 0.78, 2.8)
    tiles["willow_wicker"] = _make_surf("willow_wicker", "#9A774E", 0.78, 0.12, False, 0.0, "fibre.wicker", wicker_h, 0.76, 3.0)
    tiles["snowpotato_skin"] = _make_surf("snowpotato_skin", "#BCA88A", 0.80, 0.10, False, 0.0, "earth.adobe.pale", fbm_a, 0.82, 2.2)
    tiles["halite_pink"] = _make_surf("halite_pink", "#F2ECE9", 0.40, 0.14, False, 0.0, "stone.alabaster", 0.5 * fbm_a + 0.5 * fbm_fine, 0.84, 2.4)
    tiles["reed_mat"] = _make_surf("reed_mat", "#C6AE76", 0.78, 0.10, False, 0.0, "fibre.reedmat", wicker_h, 0.76, 2.8)
    tiles["cedar_warm"] = _make_surf("cedar_warm", "#7A4E2D", 0.64, 0.14, False, 0.0, "wood.cedar.moorish", wood_grain, 0.76, 2.4)
    tiles["hardwood_dark"] = _make_surf("hardwood_dark", "#4E301E", 0.54, 0.14, False, 0.0, "wood.mahogany", wood_grain, 0.78, 2.2)
    tiles["timber_stave"] = _make_surf("timber_stave", "#845A36", 0.70, 0.14, False, 0.0, "wood.weathered_brown_planks", wood_grain, 0.72, 2.6)
    tiles["oak_keg"] = _make_surf("oak_keg", "#6E3F24", 0.62, 0.14, False, 0.0, "wood.carved.reddish", wood_grain, 0.78, 2.5)
    tiles["charred_oak"] = _make_surf("charred_oak", "#2D231E", 0.80, 0.12, False, 0.0, "bark.lava.charcoal", wood_grain, 0.80, 2.8)
    tiles["tea_leaves_dried"] = _make_surf("tea_leaves_dried", "#5C7A3D", 0.84, 0.10, False, 0.0, "foliage.tea.clipped", fbm_fine, 0.80, 2.8)
    tiles["kiln_charcoal"] = _make_surf("kiln_charcoal", "#332E2C", 0.88, 0.06, False, 0.0, "bark.char", 0.6 * wood_grain + 0.4 * fbm_fine, 0.84, 3.0)
    tiles["raw_cotton"] = _make_surf("raw_cotton", "#EDE8DB", 0.88, 0.06, False, 0.0, "wool.fleece", fleece_tuft, 0.86, 2.5)
    tiles["palm_folio"] = _make_surf("palm_folio", "#DBC794", 0.68, 0.10, False, 0.0, "bark.paperbark", 0.5 + 0.4 * np.sin(TAU * yy * 48.0), 0.84, 2.0)
    tiles["baize_felt"] = _make_surf("baize_felt", "#224B3D", 0.88, 0.06, False, 0.0, "cloth.felt", fbm_fine, 0.86, 1.8)
    tiles["optical_cyan_glass"] = _make_surf("optical_cyan_glass", "#8FDBF0", 0.30, 0.02, False, 0.0, None, 0.5 + 0.35 * np.cos(TAU * np.hypot(xx - 0.5, yy - 0.5) * 2.0), 1.0, 1.2)
    tiles["cloth_indigo"] = _make_surf("cloth_indigo", "#263B6A", 0.78, 0.10, False, 0.0, "cloth.bazin.damask", weave_fine, 0.80, 2.4)
    tiles["cloth_madder"] = _make_surf("cloth_madder", "#9E2A2E", 0.78, 0.10, False, 0.0, "cloth.bazin.damask", weave_fine, 0.80, 2.4)
    tiles["cloth_saffron"] = _make_surf("cloth_saffron", "#DA9B29", 0.76, 0.10, False, 0.0, "cloth.silk.slub", weave_fine, 0.82, 2.4)
    tiles["goldroot_rhizome"] = _make_surf("goldroot_rhizome", "#DBBD2E", 0.74, 0.12, False, 0.0, "bark.sulphur.porous", wood_grain, 0.84, 2.8)
    tiles["qiviut_fleece"] = _make_surf("qiviut_fleece", "#C29E6B", 0.88, 0.06, False, 0.0, "fur.muskox", fleece_tuft, 0.82, 3.0)
    tiles["rawhide_lash"] = _make_surf("rawhide_lash", "#73482A", 0.68, 0.12, False, 0.0, "leather.cuir_bouilli", rope_lay, 0.78, 2.2)
    tiles["birch_tar_pitch"] = _make_surf("birch_tar_pitch", "#241C19", 0.34, 0.08, False, 0.0, "wood.tarred", fbm_a, 0.84, 2.2)
    tiles["resin_bung"] = _make_surf("resin_bung", "#A85E24", 0.38, 0.08, False, 0.0, "wax.machine", fbm_a, 0.84, 1.8)
    tiles["ivanchai_brick"] = _make_surf("ivanchai_brick", "#4A2E2B", 0.76, 0.10, False, 0.0, "earth.peat.black", weave_coarse, 0.84, 2.8)
    tiles["birch_bark_pale"] = _make_surf("birch_bark_pale", "#E2D7C1", 0.68, 0.12, False, 0.0, "bark.birch", 0.5 + 0.3 * np.sin(TAU * yy * 16.0) + 0.2 * fbm_fine, 0.80, 2.2)
    tiles["winter_fur_lining"] = _make_surf("winter_fur_lining", "#CFC0A6", 0.86, 0.08, False, 0.0, "fur.caribou", fleece_tuft, 0.82, 2.4)
    tiles["amber_nodule"] = _make_surf("amber_nodule", "#E88A1A", 0.30, 0.02, False, 0.0, None, 0.5 + 0.3 * fbm_a, 1.0, 1.5)
    tiles["buckskin_tan"] = _make_surf("buckskin_tan", "#BE915C", 0.76, 0.10, False, 0.0, "leather.buckskin", fbm_fine, 0.80, 2.2)
    tiles["slate_pan"] = _make_surf("slate_pan", "#434950", 0.64, 0.12, False, 0.0, "stone.basalt.polished", 0.5 + 0.35 * np.cos(TAU * np.hypot(xx - 0.5, yy - 0.5) * 12.0), 0.78, 2.2)
    tiles["stoneware_glaze"] = _make_surf("stoneware_glaze", "#8C6D53", 0.40, 0.08, False, 0.0, "ceramic.terracotta", fbm_a, 0.80, 1.8)
    tiles["velvet_plum"] = _make_surf("velvet_plum", "#7B2331", 0.82, 0.08, False, 0.0, "cloth.velvet", weave_fine, 0.84, 2.0)
    tiles["oilskin_canvas"] = _make_surf("oilskin_canvas", "#B8A27A", 0.72, 0.12, False, 0.0, "cloth.canvas.oiled", weave_coarse, 0.78, 2.4)

    # --- B. Pan-Cultural Metallic Hardware Materials (metallic >= 0.86 strictly) ---
    tiles["brass_machined"] = _make_surf("brass_machined", "#DBA947", 0.34, 0.06, True, 0.91, "metal.gold", fbm_fine, 0.82, 1.6)
    tiles["tin_pewter"] = _make_surf("tin_pewter", "#A8B0B6", 0.40, 0.08, True, 0.88, "metal.pewter", fbm_fine, 0.80, 1.8)
    tiles["copper_hammered"] = _make_surf("copper_hammered", "#CC6E3B", 0.38, 0.08, True, 0.90, "metal.copper.mantra", fbm_a, 0.82, 2.2)
    tiles["oiled_iron"] = _make_surf("oiled_iron", "#555C63", 0.44, 0.08, True, 0.88, "metal.steel.hammered", fbm_a, 0.80, 2.2)
    tiles["bright_steel"] = _make_surf("bright_steel", "#A6AEB6", 0.34, 0.06, True, 0.91, "metal.steel.brushed", fbm_fine, 0.82, 1.6)
    tiles["cast_bronze"] = _make_surf("cast_bronze", "#CC8542", 0.38, 0.08, True, 0.88, "metal.bronze.cast", fbm_a, 0.84, 2.2)
    tiles["ancient_alloy"] = _make_surf("ancient_alloy", "#7A989E", 0.36, 0.08, True, 0.89, "metal.paktong.brushed", fbm_fine, 0.80, 1.8)
    tiles["verdigris_bronze"] = _make_surf("verdigris_bronze", "#528B78", 0.48, 0.10, True, 0.86, "metal.bronze.verdigris", fbm_a, 0.80, 2.4)
    tiles["placer_gold"] = _make_surf("placer_gold", "#F2C230", 0.30, 0.04, True, 0.95, "metal.gold.sheet.beaten", fbm_a, 0.88, 2.0)
    tiles["coin_silver"] = _make_surf("coin_silver", "#DCE0E8", 0.31, 0.04, True, 0.92, "metal.paktong.brushed", fbm_fine, 0.88, 1.6)
    tiles["coin_gold"] = _make_surf("coin_gold", "#F0C850", 0.31, 0.04, True, 0.92, "metal.gold", fbm_fine, 0.88, 1.6)
    tiles["lead_stamped"] = _make_surf("lead_stamped", "#6D737B", 0.48, 0.08, True, 0.87, "metal.lead.sheet", fbm_a, 0.82, 2.2)

    # --- C. Custom 12-Culture Emblem, Seal & Flourish Relief Tiles ---
    def _custom_relief_tile(
        name: str, bg_hex: str, fg_hex: str, acc_hex: str,
        rough: float, is_metal: bool, met_val: float,
        draw_fn: Callable[[ImageDraw.ImageDraw, ImageDraw.ImageDraw, int], None],
    ) -> TileData:
        col_im = Image.new("RGB", (S, S), tuple((_hex_rgb(bg_hex) * 255).astype(int)))
        h_im = Image.new("L", (S, S), 110)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        draw_fn(dc, dh, S)
        alb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb = np.clip(alb * (0.92 + 0.16 * fbm_fine[..., None]), 0.0, 1.0)
        h = np.asarray(h_im, dtype=np.float32) / 255.0 + 0.08 * fbm_fine
        ao = np.clip(0.95 - 0.25 * np.abs(h - 0.5), 0.58, 1.0)
        rgh = np.clip(rough + 0.08 * (fbm_b - 0.5), 0.30, 0.92)
        met = np.full((S, S), met_val if is_metal else 0.0, dtype=np.float32)
        nrm = _height_to_normal(h, 3.4)
        _ = (fg_hex, acc_hex)
        return TileData(name, is_metal, alb, np.stack([ao, rgh, met], axis=-1), nrm)

    def _rgb_t(hx: str) -> Tuple[int, int, int]:
        v = (_hex_rgb(hx) * 255.0 + 0.5).astype(int)
        return (int(v[0]), int(v[1]), int(v[2]))

    # 1. jimjam: Crimson wax Three-Wheels lotus + saffron-madder cord
    def _d_jimjam(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#E29A3B"), width=7)
        dh.ellipse([18, 18, s - 18, s - 18], outline=215, width=8)
        for p in range(12):
            a = p * TAU / 12.0
            px, py = c + math.cos(a) * 86, c + math.sin(a) * 86
            dc.ellipse([px - 14, py - 14, px + 14, py + 14], outline=_rgb_t("#D6383E"), width=4)
            dh.ellipse([px - 14, py - 14, px + 14, py + 14], outline=195, width=4)
        for k, sp in enumerate((8, 7, 9)):
            a = -0.5 * math.pi + k * TAU / 3.0
            wx, wy = c + math.cos(a) * 34, c + math.sin(a) * 34
            dc.ellipse([wx - 28, wy - 28, wx + 28, wy + 28], outline=_rgb_t("#F0B84B"), width=5)
            dh.ellipse([wx - 28, wy - 28, wx + 28, wy + 28], outline=240, width=5)
            for si in range(sp):
                ba = si * TAU / sp
                dc.line([(wx, wy), (wx + math.cos(ba) * 26, wy + math.sin(ba) * 26)], fill=_rgb_t("#F0B84B"), width=3)
                dh.line([(wx, wy), (wx + math.cos(ba) * 26, wy + math.sin(ba) * 26)], fill=230, width=3)

    tiles["cult_jimjam_wax"] = _custom_relief_tile("cult_jimjam_wax", "#9E1B22", "#F0B84B", "#D6383E", 0.38, False, 0.0, _d_jimjam)
    tiles["cult_jimjam_cord"] = _make_surf("cult_jimjam_cord", "#D9721E", 0.74, 0.10, False, 0.0, "cloth.silk.golden_cable", rope_lay, 0.80, 2.8)

    # 2. xanadu: Gilt-lacquer octagonal Prismarchy + celadon jade + crimson-viridian silk
    def _d_xanadu(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        oct_pts = [(c + 96 * math.cos(k * TAU / 8 + math.pi / 8), c + 96 * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
        dc.polygon(oct_pts, fill=_rgb_t("#8E171E"), outline=_rgb_t("#ECC052"))
        dh.polygon(oct_pts, fill=125, outline=235)
        for k in range(8):
            a = k * TAU / 8.0
            dc.line([(c, c), (c + 74 * math.cos(a), c + 74 * math.sin(a))], fill=_rgb_t("#ECC052"), width=4)
            dh.line([(c, c), (c + 74 * math.cos(a), c + 74 * math.sin(a))], fill=235, width=4)
        dc.regular_polygon((c, c, 36), 8, fill=_rgb_t("#221C1D"), outline=_rgb_t("#F4CC62"))
        dh.regular_polygon((c, c, 36), 8, fill=165, outline=245)

    tiles["cult_xanadu_lacquer"] = _custom_relief_tile("cult_xanadu_lacquer", "#23191A", "#ECC052", "#8E171E", 0.32, False, 0.0, _d_xanadu)
    tiles["cult_xanadu_jade"] = _make_surf("cult_xanadu_jade", "#8CB89C", 0.32, 0.06, False, 0.0, "stone.nephrite", fbm_a, 0.82, 2.0)
    tiles["cult_xanadu_viridian"] = _make_surf("cult_xanadu_viridian", "#1D6E57", 0.58, 0.10, False, 0.0, "cloth.silk", weave_fine, 0.84, 2.2)

    # 3. oidong: Hammered brass Endless-Knot + yak-hair cord
    def _d_oidong(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([18, 18, s - 18, s - 18], outline=_rgb_t("#F5D06B"), width=7)
        dh.rectangle([18, 18, s - 18, s - 18], outline=235, width=7)
        grid = [56, 92, 140, 176]
        for gx in grid:
            dc.line([(gx, 44), (gx, s - 44)], fill=_rgb_t("#F5D06B"), width=6)
            dc.line([(44, gx), (s - 44, gx)], fill=_rgb_t("#F5D06B"), width=6)
            dh.line([(gx, 44), (gx, s - 44)], fill=240, width=6)
            dh.line([(44, gx), (s - 44, gx)], fill=240, width=6)

    tiles["cult_oidong_brass"] = _custom_relief_tile("cult_oidong_brass", "#BA8A2E", "#F5D06B", "#7A5416", 0.36, True, 0.90, _d_oidong)
    tiles["cult_oidong_yakhair"] = _make_surf("cult_oidong_yakhair", "#2E2520", 0.86, 0.08, False, 0.0, "fur.yak", rope_lay, 0.82, 2.8)

    # 4. izani: Vermilion & gilt tabula ansata + terracotta sash
    def _d_izani(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([16, 28, s - 16, s - 28], fill=_rgb_t("#AD2A1E"), outline=_rgb_t("#E8BE4A"), width=7)
        dh.rectangle([16, 28, s - 16, s - 28], fill=120, outline=235, width=7)
        # Spread eagle wings + thunderbolt
        for sgn in (-1, 1):
            for w_i in range(4):
                dc.line([(c, c + 8), (c + sgn * (84 - w_i * 12), c - 34 + w_i * 14)], fill=_rgb_t("#F0CA58"), width=6)
                dh.line([(c, c + 8), (c + sgn * (84 - w_i * 12), c - 34 + w_i * 14)], fill=240, width=6)
        dc.ellipse([c - 16, c - 26, c + 16, c + 24], fill=_rgb_t("#F0CA58"))
        dh.ellipse([c - 16, c - 26, c + 16, c + 24], fill=245)

    tiles["cult_izani_vermilion"] = _custom_relief_tile("cult_izani_vermilion", "#AD2A1E", "#F0CA58", "#7A1812", 0.42, False, 0.0, _d_izani)
    tiles["cult_izani_sash"] = _make_surf("cult_izani_sash", "#B43726", 0.78, 0.10, False, 0.0, "cloth.wool.fulled", weave_fine, 0.84, 2.2)

    # 5. ardent: Cast-bronze Urnes knotwork + Falu-red & pine check wool
    def _d_ardent(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        for r, w in ((96, 8), (68, 6), (34, 7)):
            dc.ellipse([c - r, c - r, c + r, c + r], outline=_rgb_t("#DF9F52"), width=w)
            dh.ellipse([c - r, c - r, c + r, c + r], outline=235, width=w)
        for k in range(7):
            a = k * TAU / 7.0
            cx2, cy2 = c + 50 * math.cos(a), c + 50 * math.sin(a)
            dc.arc([cx2 - 28, cy2 - 28, cx2 + 28, cy2 + 28], 0, 270, fill=_rgb_t("#E6AC60"), width=5)
            dh.arc([cx2 - 28, cy2 - 28, cx2 + 28, cy2 + 28], 0, 270, fill=240, width=5)

    tiles["cult_ardent_bronze"] = _custom_relief_tile("cult_ardent_bronze", "#8E5A28", "#E6AC60", "#5A3616", 0.40, True, 0.89, _d_ardent)

    def _d_ardent_plaid(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        for band in range(0, s, 38):
            dc.rectangle([band, 0, band + 18, s], fill=_rgb_t("#24442E"))
            dc.line([(0, band + 9), (s, band + 9)], fill=_rgb_t("#24442E"), width=12)
            dc.line([(0, band + 26), (s, band + 26)], fill=_rgb_t("#D8B25C"), width=3)
            dh.line([(0, band + 9), (s, band + 9)], fill=150, width=8)

    tiles["cult_ardent_plaid"] = _custom_relief_tile("cult_ardent_plaid", "#8E291F", "#24442E", "#D8B25C", 0.82, False, 0.0, _d_ardent_plaid)

    # 6. iron_republic: Prussian-slate inspection plate + oiled leather
    def _d_iron_rep(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([14, 14, s - 14, s - 14], outline=_rgb_t("#DDB24C"), width=6)
        dh.rectangle([14, 14, s - 14, s - 14], outline=230, width=6)
        for k in range(3):
            a = -0.5 * math.pi + k * TAU / 3.0
            gx, gy = c + 40 * math.cos(a), c + 40 * math.sin(a)
            dc.ellipse([gx - 28, gy - 28, gx + 28, gy + 28], outline=_rgb_t("#E5BC56"), width=7)
            dh.ellipse([gx - 28, gy - 28, gx + 28, gy + 28], outline=240, width=7)
            for t_i in range(8):
                ta = t_i * TAU / 8.0
                dc.line([(gx + 24 * math.cos(ta), gy + 24 * math.sin(ta)), (gx + 34 * math.cos(ta), gy + 34 * math.sin(ta))], fill=_rgb_t("#E5BC56"), width=5)
                dh.line([(gx + 24 * math.cos(ta), gy + 24 * math.sin(ta)), (gx + 34 * math.cos(ta), gy + 34 * math.sin(ta))], fill=245, width=5)

    tiles["cult_iron_slate"] = _custom_relief_tile("cult_iron_slate", "#283D50", "#E5BC56", "#556878", 0.38, True, 0.88, _d_iron_rep)
    tiles["cult_iron_leather"] = _make_surf("cult_iron_leather", "#4A2C1D", 0.56, 0.10, False, 0.0, "leather.polished", fbm_fine, 0.82, 2.0)

    # 7. dasri: Carved halite-gypsum chevron + split-horn + indigo ikat
    def _d_dasri(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.polygon([(c, 16), (s - 16, c), (c, s - 16), (16, c)], outline=_rgb_t("#C2B298"), width=8)
        dh.polygon([(c, 16), (s - 16, c), (c, s - 16), (16, c)], outline=230, width=8)
        for r in (68, 40):
            dc.polygon([(c, c - r), (c + r, c), (c, c + r), (c - r, c)], outline=_rgb_t("#B59E7E"), width=6)
            dh.polygon([(c, c - r), (c + r, c), (c, c + r), (c - r, c)], outline=55, width=7)

    tiles["cult_dasri_gypsum"] = _custom_relief_tile("cult_dasri_gypsum", "#EDE5D6", "#B59E7E", "#D8CBB4", 0.62, False, 0.0, _d_dasri)
    tiles["cult_dasri_horn"] = _make_surf("cult_dasri_horn", "#3B2F26", 0.48, 0.10, False, 0.0, "bone.horn", wood_grain, 0.80, 2.4)

    def _d_dasri_ikat(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        for row in range(0, s, 46):
            for col in range(0, s, 46):
                cx2, cy2 = col + 23, row + 23
                dc.polygon([(cx2, cy2 - 18), (cx2 + 16, cy2), (cx2, cy2 + 18), (cx2 - 16, cy2)], fill=_rgb_t("#EDE6D8"), outline=_rgb_t("#7892B8"))
                dh.polygon([(cx2, cy2 - 18), (cx2 + 16, cy2), (cx2, cy2 + 18), (cx2 - 16, cy2)], fill=165)

    tiles["cult_dasri_ikat"] = _custom_relief_tile("cult_dasri_ikat", "#1D315C", "#EDE6D8", "#7892B8", 0.80, False, 0.0, _d_dasri_ikat)

    # 8. lizardmen (ZERO CLOTH, ZERO IRON!): Verdigris Shang taotie bronze + oracle bone + oxblood reed & chitin
    def _d_liz_taotie(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        # Bilateral Shang taotie horns, thunder-scroll leiwen & twin bossed eyes
        for sgn in (-1, 1):
            rx0, rx1 = sorted([c + sgn * 18, c + sgn * 72])
            dc.rectangle([rx0, c - 18, rx1, c + 24], outline=_rgb_t("#C99648"), width=6)
            dh.rectangle([rx0, c - 18, rx1, c + 24], outline=235, width=6)
            dc.ellipse([c + sgn * 46 - 14, c - 12, c + sgn * 46 + 14, c + 16], fill=_rgb_t("#D8A650"))
            dh.ellipse([c + sgn * 46 - 14, c - 12, c + sgn * 46 + 14, c + 16], fill=250)
            dc.line([(c + sgn * 14, c - 26), (c + sgn * 78, c - 68), (c + sgn * 88, c - 28)], fill=_rgb_t("#B88840"), width=9)
            dh.line([(c + sgn * 14, c - 26), (c + sgn * 78, c - 68), (c + sgn * 88, c - 28)], fill=235, width=9)
        dc.line([(c, 28), (c, s - 28)], fill=_rgb_t("#D8A650"), width=8)
        dh.line([(c, 28), (c, s - 28)], fill=245, width=8)

    tiles["cult_liz_taotie"] = _custom_relief_tile("cult_liz_taotie", "#457A66", "#D8A650", "#2E5648", 0.44, True, 0.88, _d_liz_taotie)

    def _d_liz_bone(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        for ry in (58, 116, 174):
            dc.line([(48, ry), (145, ry)], fill=_rgb_t("#9E241E"), width=4)
            dc.line([(96, ry), (96, ry + 28)], fill=_rgb_t("#9E241E"), width=4)
            dh.line([(48, ry), (145, ry)], fill=45, width=5)
            dh.line([(96, ry), (96, ry + 28)], fill=45, width=5)

    tiles["cult_liz_bone"] = _custom_relief_tile("cult_liz_bone", "#E2D5B7", "#9E241E", "#C4B490", 0.56, False, 0.0, _d_liz_bone)
    tiles["cult_liz_oxblood_reed"] = _make_surf("cult_liz_oxblood_reed", "#741814", 0.34, 0.06, False, 0.0, "straw.reed.plaited", wicker_h, 0.84, 2.6)
    tiles["cult_liz_chitin"] = _make_surf("cult_liz_chitin", "#243D32", 0.35, 0.06, False, 0.0, "chitin.millipede", fbm_a, 0.82, 2.2)

    # 9. dalab: Andesite + Eye of Dalab copper + clay tariff + striped Tiwanaku cord
    tiles["cult_dalab_andesite"] = _make_surf("cult_dalab_andesite", "#585C63", 0.74, 0.10, False, 0.0, "stone.tuff.hewn", fbm_a, 0.80, 2.6)

    def _d_dalab_eye(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.polygon([(c, 34), (s - 22, c), (c, s - 34), (22, c)], outline=_rgb_t("#F09A56"), width=8)
        dh.polygon([(c, 34), (s - 22, c), (c, s - 34), (22, c)], outline=240, width=8)
        dc.ellipse([c - 34, c - 34, c + 34, c + 34], fill=_rgb_t("#E88642"), outline=_rgb_t("#FFD08A"), width=5)
        dh.ellipse([c - 34, c - 34, c + 34, c + 34], fill=245)

    tiles["cult_dalab_copper"] = _custom_relief_tile("cult_dalab_copper", "#C66430", "#F09A56", "#8A3E1A", 0.36, True, 0.89, _d_dalab_eye)
    tiles["cult_dalab_clay"] = _make_surf("cult_dalab_clay", "#C47348", 0.78, 0.10, False, 0.0, "ceramic.terracotta", weave_coarse, 0.82, 2.6)

    def _d_dalab_cord(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        cols = [_rgb_t("#A8262B"), _rgb_t("#DC9E28"), _rgb_t("#287E78"), _rgb_t("#EFE5CE")]
        bh = s // 8
        for i in range(8):
            dc.rectangle([0, i * bh, s, (i + 1) * bh], fill=cols[i % 4])
            dh.line([(0, i * bh), (s, i * bh)], fill=70, width=3)

    tiles["cult_dalab_cord"] = _custom_relief_tile("cult_dalab_cord", "#A8262B", "#DC9E28", "#287E78", 0.78, False, 0.0, _d_dalab_cord)

    # 10. fellgangs: Cut yellow/red highway-sign diamond + red-primer rivet + Blakhed hawser
    def _d_fell_sign(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.polygon([(c, 14), (s - 14, c), (c, s - 14), (14, c)], outline=_rgb_t("#C62A22"), width=14)
        dh.polygon([(c, 14), (s - 14, c), (c, s - 14), (14, c)], outline=210, width=10)
        for off in (-36, 4, 44):
            dc.line([(48, c + off), (c, c + off - 34), (s - 48, c + off)], fill=_rgb_t("#22201E"), width=12)
            dh.line([(48, c + off), (c, c + off - 34), (s - 48, c + off)], fill=165, width=10)

    tiles["cult_fell_sign"] = _custom_relief_tile("cult_fell_sign", "#E8B923", "#C62A22", "#22201E", 0.42, True, 0.86, _d_fell_sign)
    tiles["cult_fell_primer"] = _make_surf("cult_fell_primer", "#9E3428", 0.50, 0.10, True, 0.88, "metal.painted.chipped", fbm_a, 0.80, 2.4)
    tiles["cult_fell_hawser"] = _make_surf("cult_fell_hawser", "#8C7250", 0.84, 0.08, False, 0.0, "fibre.rope", rope_lay, 0.80, 3.2)

    # 11. kimr (STRICT 0.00 METALNESS ACROSS ALL PIXELS!): Mammoth-ivory terrace + Mimbres sherd + turquoise + ochre rawhide
    def _d_kimr_ivory(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        # Stepped water-terrace & rain-spiral incisions in warm umber
        for step in range(4):
            inset = 26 + step * 18
            dc.rectangle([inset, c - 10 + step * 12, s - inset, s - 24], outline=_rgb_t("#5A3E2B"), width=5)
            dh.rectangle([inset, c - 10 + step * 12, s - inset, s - 24], outline=45, width=6)
        dc.arc([c - 48, 28, c + 48, 124], 0, 310, fill=_rgb_t("#5A3E2B"), width=6)
        dh.arc([c - 48, 28, c + 48, 124], 0, 310, fill=45, width=6)

    tiles["cult_kimr_ivory"] = _custom_relief_tile("cult_kimr_ivory", "#EFE6CF", "#5A3E2B", "#D8C9A8", 0.52, False, 0.0, _d_kimr_ivory)

    def _d_kimr_mimbres(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        for r in (96, 76, 54):
            dc.ellipse([c - r, c - r, c + r, c + r], outline=_rgb_t("#262220"), width=6)
            dh.ellipse([c - r, c - r, c + r, c + r], outline=80, width=5)
        for k in range(8):
            a = k * TAU / 8.0
            dc.polygon([
                (c + 54 * math.cos(a), c + 54 * math.sin(a)),
                (c + 94 * math.cos(a + 0.18), c + 94 * math.sin(a + 0.18)),
                (c + 94 * math.cos(a - 0.18), c + 94 * math.sin(a - 0.18)),
            ], fill=_rgb_t("#262220"))

    tiles["cult_kimr_mimbres"] = _custom_relief_tile("cult_kimr_mimbres", "#EDEAE0", "#262220", "#CFC8B8", 0.66, False, 0.0, _d_kimr_mimbres)
    tiles["cult_kimr_turquoise"] = _make_surf("cult_kimr_turquoise", "#36A2A4", 0.38, 0.08, False, 0.0, "rock.turquoise.vein", fbm_a, 0.84, 2.0)
    tiles["cult_kimr_rawhide"] = _make_surf("cult_kimr_rawhide", "#9E3E26", 0.72, 0.10, False, 0.0, "armor.lamellar.rawhide", rope_lay, 0.82, 2.4)
    tiles["cult_kimr_bone"] = _make_surf("cult_kimr_bone", "#E6DEC6", 0.58, 0.10, False, 0.0, "bone.ivory", fbm_fine, 0.84, 1.8)

    # 12. sasquatch: Adzed larchwood + white truce-quartz + antler tine + wallhemp
    tiles["cult_sas_larch"] = _make_surf("cult_sas_larch", "#8A5930", 0.72, 0.12, False, 0.0, "wood.totem.adzed", wood_grain, 0.78, 2.8)
    tiles["cult_sas_quartz"] = _make_surf("cult_sas_quartz", "#F2F5F8", 0.32, 0.04, False, 0.0, "stone.alabaster", fbm_a, 0.90, 2.0)
    tiles["cult_sas_antler"] = _make_surf("cult_sas_antler", "#DFD4BD", 0.62, 0.10, False, 0.0, "bone.antler", wood_grain, 0.82, 2.4)

    # Catch-Bowl frankincense cargo: woven palm-leaf matting + gleaming golden-white hojari resin tears
    tiles["palm_matting"] = _make_surf("palm_matting", "#C8AE76", 0.76, 0.10, False, 0.0, "straw.reed.plaited", wicker_h, 0.84, 3.0)

    def _d_frank_tears(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        pts_g = [(44, 48, 22), (108, 42, 26), (182, 54, 24), (66, 118, 28), (144, 114, 25), (206, 126, 20), (52, 188, 24), (122, 186, 27), (188, 192, 23)]
        for gx, gy, gr in pts_g:
            dc.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=_rgb_t("#E9C878"), outline=_rgb_t("#FAF6E6"), width=3)
            dh.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=235)
            dc.ellipse([gx - gr // 2, gy - gr // 2, gx + gr // 3, gy + gr // 3], fill=_rgb_t("#FCF9EE"))
            dh.ellipse([gx - gr // 2, gy - gr // 2, gx + gr // 3, gy + gr // 3], fill=252)

    tiles["frankincense_tears"] = _custom_relief_tile("frankincense_tears", "#EFE4B8", "#E9C878", "#D8A84E", 0.34, False, 0.0, _d_frank_tears)

    # 13. guari: Hammered copper/lime fanged owl-warrior plaque + dyed Qori khipu cords + cochineal-crimson wool tuft
    def _d_guari_owl(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([18, 18, s - 18, s - 18], outline=_rgb_t("#E2DFD5"), width=7)
        dh.rectangle([18, 18, s - 18, s - 18], outline=235, width=7)
        for sgn in (-1, 1):
            ex = c + sgn * 44
            dc.ellipse([ex - 26, c - 36, ex + 26, c + 16], outline=_rgb_t("#F4B874"), fill=_rgb_t("#D67A42"), width=6)
            dh.ellipse([ex - 26, c - 36, ex + 26, c + 16], fill=235)
            dc.line([(c, c - 22), (ex + sgn * 32, c - 68)], fill=_rgb_t("#E2DFD5"), width=8)
            dh.line([(c, c - 22), (ex + sgn * 32, c - 68)], fill=245, width=8)
        # Interlocking fanged warrior mouth
        for fx in (-36, -12, 12, 36):
            dc.polygon([(c + fx - 8, c + 30), (c + fx + 8, c + 30), (c + fx, c + 64)], fill=_rgb_t("#E2DFD5"))
            dh.polygon([(c + fx - 8, c + 30), (c + fx + 8, c + 30), (c + fx, c + 64)], fill=245)

    tiles["cult_guari_owl"] = _custom_relief_tile("cult_guari_owl", "#B85C2E", "#F4B874", "#E2DFD5", 0.38, True, 0.89, _d_guari_owl)

    def _d_guari_khipu(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        cols = [_rgb_t("#C98E32"), _rgb_t("#284A72"), _rgb_t("#A82430"), _rgb_t("#EAE0C8")]
        cw = s // 8
        for i in range(8):
            x0 = i * cw
            dc.rectangle([x0, 0, x0 + cw, s], fill=cols[i % 4])
            dh.line([(x0, 0), (x0, s)], fill=65, width=3)
            for ky in (56, 128, 196):
                dc.ellipse([x0 + 3, ky - 8, x0 + cw - 3, ky + 8], fill=_rgb_t("#F0E6D0"))
                dh.ellipse([x0 + 3, ky - 8, x0 + cw - 3, ky + 8], fill=230)

    tiles["cult_guari_khipu"] = _custom_relief_tile("cult_guari_khipu", "#C98E32", "#284A72", "#EAE0C8", 0.78, False, 0.0, _d_guari_khipu)
    tiles["cult_guari_cochineal"] = _make_surf("cult_guari_cochineal", "#AD1E32", 0.84, 0.08, False, 0.0, "cloth.wool", weave_coarse, 0.86, 2.4)

    # 14. hill_talei: Tartessian ox-hide bronze plaque + carved lauburu oak tally + dried golden Sanflauara thistle
    def _d_talei_oxhide(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        ox_p = [(22, 18), (c, 38), (s - 22, 18), (s - 38, c), (s - 22, s - 18), (c, s - 38), (22, s - 18), (38, c)]
        dc.polygon(ox_p, outline=_rgb_t("#DFB464"), width=8)
        dh.polygon(ox_p, outline=235, width=8)
        dc.ellipse([c - 36, c - 36, c + 36, c + 36], outline=_rgb_t("#DFB464"), width=6)
        dh.ellipse([c - 36, c - 36, c + 36, c + 36], outline=240, width=6)

    tiles["cult_talei_oxhide"] = _custom_relief_tile("cult_talei_oxhide", "#9E6E34", "#DFB464", "#6E4A20", 0.40, True, 0.88, _d_talei_oxhide)

    def _d_talei_oak(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#B88856"), width=7)
        dh.ellipse([18, 18, s - 18, s - 18], outline=220, width=7)
        for k in range(4):
            a = k * TAU / 4.0
            lx, ly = c + 34 * math.cos(a), c + 34 * math.sin(a)
            dc.ellipse([lx - 24, ly - 24, lx + 24, ly + 24], fill=_rgb_t("#B88856"))
            dh.ellipse([lx - 24, ly - 24, lx + 24, ly + 24], fill=235)

    tiles["cult_talei_oak"] = _custom_relief_tile("cult_talei_oak", "#684426", "#B88856", "#4A2E18", 0.66, False, 0.0, _d_talei_oak)

    def _d_talei_thistle(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        for k in range(16):
            a = k * TAU / 16.0
            dc.polygon([
                (c + 26 * math.cos(a - 0.16), c + 26 * math.sin(a - 0.16)),
                (c + 106 * math.cos(a), c + 106 * math.sin(a)),
                (c + 26 * math.cos(a + 0.16), c + 26 * math.sin(a + 0.16)),
            ], fill=_rgb_t("#E6BE52"))
            dh.polygon([
                (c + 26 * math.cos(a - 0.16), c + 26 * math.sin(a - 0.16)),
                (c + 106 * math.cos(a), c + 106 * math.sin(a)),
                (c + 26 * math.cos(a + 0.16), c + 26 * math.sin(a + 0.16)),
            ], fill=225)
        dc.ellipse([c - 38, c - 38, c + 38, c + 38], fill=_rgb_t("#BD7A22"))
        dh.ellipse([c - 38, c - 38, c + 38, c + 38], fill=248)

    tiles["cult_talei_sanflauara"] = _custom_relief_tile("cult_talei_sanflauara", "#C99A38", "#E6BE52", "#BD7A22", 0.68, False, 0.0, _d_talei_thistle)

    # 15. resinmongers: Izani Rrezinmongarz stamped brass incense-censer badge + crimson wax & lead seal + amber resin tear tag
    def _d_resin_censer(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([16, 16, s - 16, s - 16], outline=_rgb_t("#F4D072"), width=8)
        dh.ellipse([16, 16, s - 16, s - 16], outline=240, width=8)
        # Footed incense censer bowl + three chains + rising smoke curl
        dc.polygon([(c - 48, c + 12), (c + 48, c + 12), (c + 30, c + 52), (c - 30, c + 52)], fill=_rgb_t("#F4D072"))
        dh.polygon([(c - 48, c + 12), (c + 48, c + 12), (c + 30, c + 52), (c - 30, c + 52)], fill=245)
        for sx in (-38, 0, 38):
            dc.line([(c + sx, c + 10), (c, 42)], fill=_rgb_t("#F4D072"), width=5)
            dh.line([(c + sx, c + 10), (c, 42)], fill=235, width=5)

    tiles["cult_resin_censer"] = _custom_relief_tile("cult_resin_censer", "#CE9C38", "#F4D072", "#9A6E20", 0.34, True, 0.90, _d_resin_censer)

    def _d_resin_wax(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([22, 22, s - 22, s - 22], outline=_rgb_t("#CF3E34"), width=10)
        dh.ellipse([22, 22, s - 22, s - 22], outline=235, width=10)
        dc.polygon([(c, 52), (c + 44, c + 26), (c - 44, c + 26)], outline=_rgb_t("#CF3E34"), width=7)
        dh.polygon([(c, 52), (c + 44, c + 26), (c - 44, c + 26)], outline=240, width=7)

    tiles["cult_resin_wax"] = _custom_relief_tile("cult_resin_wax", "#981E1C", "#CF3E34", "#6E1210", 0.44, False, 0.0, _d_resin_wax)
    tiles["cult_resin_lead"] = _make_surf("cult_resin_lead", "#6C7076", 0.52, 0.08, True, 0.87, "metal.iron", fbm_fine, 0.82, 2.0)
    tiles["cult_resin_tear"] = _make_surf("cult_resin_tear", "#DC8A28", 0.32, 0.06, False, 0.0, "stone.alabaster", fbm_fine, 0.90, 1.8)

    # --- D. Cluster 1B/1C Cargo Materials & 4 Cultural Packaging Triads (yuni, geomancers, qiblai, compass_hills) ---
    tiles["olive_naphtha_drum"] = _make_surf("olive_naphtha_drum", "#3C4B38", 0.46, 0.10, True, 0.88, "metal.iron.pitted", fbm_a, 0.78, 2.2)
    tiles["white_ancient_metal"] = _make_surf("white_ancient_metal", "#E6EDF4", 0.32, 0.06, True, 0.93, "metal.ancient.white", fbm_fine, 0.65, 1.6)
    tiles["bitumen_seep"] = _make_surf("bitumen_seep", "#1C1816", 0.32, 0.06, False, 0.0, "ground.tar.seep", fbm_a, 0.78, 2.0)
    tiles["carboy_acid_glass"] = _make_surf("carboy_acid_glass", "#5EA878", 0.31, 0.03, False, 0.0, "glass.bottle", 0.5 + 0.3 * fbm_fine, 0.80, 1.4)
    tiles["machine_wax_block"] = _make_surf("machine_wax_block", "#E6AC38", 0.36, 0.06, False, 0.0, "wax.machine", fbm_a, 0.74, 1.8)
    tiles["cryo_elastomer"] = _make_surf("cryo_elastomer", "#485866", 0.68, 0.10, False, 0.0, "cloth.cryo.elastomer", weave_fine, 0.75, 2.2)
    tiles["spinner_cord_cable"] = _make_surf("spinner_cord_cable", "#9DB8CC", 0.38, 0.08, False, 0.0, "organic.cable.ironsilica", rope_lay, 0.72, 2.8)
    tiles["porcelain_glaze"] = _make_surf("porcelain_glaze", "#F3F5F8", 0.31, 0.03, False, 0.0, "ceramic.mask.porcelain", fbm_fine, 0.72, 1.4)
    # Strictly non-ferrous Compass Hills dielectric & bronze/copper tiles (0.00 iron/steel!)
    tiles["compass_cork_oak"] = _make_surf("compass_cork_oak", "#B08052", 0.78, 0.10, False, 0.0, "bark.cork", fbm_a, 0.70, 2.6)
    tiles["compass_fluxgrass"] = _make_surf("compass_fluxgrass", "#D4BC6A", 0.74, 0.10, False, 0.0, "straw.plaited", wicker_h, 0.72, 2.8)
    tiles["compass_nephrite"] = _make_surf("compass_nephrite", "#3D8E64", 0.32, 0.05, False, 0.0, "stone.nephrite", fbm_a, 0.72, 1.8)
    tiles["compass_celadon"] = _make_surf("compass_celadon", "#CEE0D2", 0.32, 0.04, False, 0.0, "ceramic.celadon.crackle", fbm_fine, 0.70, 1.6)
    tiles["lodestone_mineral"] = _make_surf("lodestone_mineral", "#35383E", 0.44, 0.08, False, 0.0, "rock.magnetite", fbm_a, 0.70, 2.4)

    # 16. yuni: Tiebele geometric chevron & 27-letter Gate-Capital `&` stencil + trencadis + eucalyptus bazin
    def _d_yuni_tiebele(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([14, 14, s - 14, s - 14], outline=_rgb_t("#F2EAD8"), width=8)
        dh.rectangle([14, 14, s - 14, s - 14], outline=235, width=8)
        for cx_v in range(28, s - 28, 46):
            pts_c = [(cx_v, s - 28), (cx_v + 23, 32), (cx_v + 46, s - 28)]
            dc.line(pts_c, fill=_rgb_t("#231F1D"), width=9)
            dh.line(pts_c, fill=215, width=9)
        # Central saffron-ochre 27th Gate-Capital '&' emblem (0 English prose!)
        dc.ellipse([c - 34, c - 34, c + 34, c + 34], fill=_rgb_t("#24201E"), outline=_rgb_t("#E8BE3C"), width=6)
        dh.ellipse([c - 34, c - 34, c + 34, c + 34], fill=165, outline=242, width=6)
        dc.line([(c + 16, c - 14), (c - 6, c - 20), (c - 14, c - 6), (c + 18, c + 20)], fill=_rgb_t("#E8BE3C"), width=6)
        dc.line([(c - 16, c + 8), (c + 4, c + 22), (c + 22, c + 6)], fill=_rgb_t("#E8BE3C"), width=6)
        dh.line([(c + 16, c - 14), (c - 6, c - 20), (c - 14, c - 6), (c + 18, c + 20)], fill=248, width=6)

    tiles["cult_yuni_tiebele"] = _custom_relief_tile("cult_yuni_tiebele", "#B64B26", "#F2EAD8", "#E8BE3C", 0.58, False, 0.0, _d_yuni_tiebele)
    tiles["cult_yuni_trencadis"] = _make_surf("cult_yuni_trencadis", "#E8DFC8", 0.34, 0.06, False, 0.0, "patterns/yuni/trencadis-academic-mosaic", fbm_fine, 0.35, 2.0)
    tiles["cult_yuni_bazin"] = _make_surf("cult_yuni_bazin", "#2C7E76", 0.62, 0.10, False, 0.0, "patterns/yuni/eucalyptus-opal-bazin", weave_fine, 0.45, 2.2)

    # 17. geomancers: 5-ray Starfish carbide bit & circuit-strata brass/alloy badge + machine-wax seal
    def _d_geom_starfish(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#ECC256"), width=8)
        dh.ellipse([18, 18, s - 18, s - 18], outline=235, width=8)
        for k in range(5):
            a = -0.5 * math.pi + k * TAU / 5.0
            pts_s = [
                (c + 88 * math.cos(a), c + 88 * math.sin(a)),
                (c + 26 * math.cos(a + 0.48), c + 26 * math.sin(a + 0.48)),
                (c + 26 * math.cos(a - 0.48), c + 26 * math.sin(a - 0.48)),
            ]
            dc.polygon(pts_s, fill=_rgb_t("#E8EEF4"), outline=_rgb_t("#ECC256"))
            dh.polygon(pts_s, fill=242, outline=250)

    tiles["cult_geom_starfish"] = _custom_relief_tile("cult_geom_starfish", "#3C464E", "#E8EEF4", "#ECC256", 0.36, True, 0.90, _d_geom_starfish)
    tiles["cult_geom_strata"] = _make_surf("cult_geom_strata", "#C8A662", 0.48, 0.08, False, 0.0, "patterns/geomancers/circuit-strata-trim", fbm_fine, 0.38, 2.2)

    # 18. qiblai: 8-spoked gilt Wheel of the Decree + crimson Tocharian Sound-Grid wax seal + saffron khata silk
    def _d_qiblai_wheel(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#F6D468"), width=10)
        dh.ellipse([18, 18, s - 18, s - 18], outline=242, width=10)
        dc.ellipse([c - 24, c - 24, c + 24, c + 24], outline=_rgb_t("#F6D468"), width=6)
        dh.ellipse([c - 24, c - 24, c + 24, c + 24], outline=245, width=6)
        for k in range(8):
            a = k * TAU / 8.0
            dc.line([(c + 22 * math.cos(a), c + 22 * math.sin(a)), (c + 92 * math.cos(a), c + 92 * math.sin(a))], fill=_rgb_t("#F6D468"), width=6)
            dh.line([(c + 22 * math.cos(a), c + 22 * math.sin(a)), (c + 92 * math.cos(a), c + 92 * math.sin(a))], fill=245, width=6)

    tiles["cult_qiblai_wheel"] = _custom_relief_tile("cult_qiblai_wheel", "#C69228", "#F6D468", "#7A1C20", 0.34, True, 0.92, _d_qiblai_wheel)

    def _d_qiblai_wax(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([20, 20, s - 20, s - 20], outline=_rgb_t("#E69C3A"), width=9)
        dh.ellipse([20, 20, s - 20, s - 20], outline=235, width=9)
        # Canonical Tocharian Sound-Grid syllable `Ḍi` + 8-dot mandala ring (0 English prose!)
        dc.line([(c - 28, c - 36), (c - 28, c + 38)], fill=_rgb_t("#F2BA52"), width=8)
        dc.arc([c - 48, c - 36, c + 36, c + 38], -90, 90, fill=_rgb_t("#F2BA52"), width=8)
        dc.line([(c - 28, c - 36), (c - 44, c - 52), (c - 24, c - 56)], fill=_rgb_t("#F2BA52"), width=6)
        dh.line([(c - 28, c - 36), (c - 28, c + 38)], fill=245, width=8)
        dh.arc([c - 48, c - 36, c + 36, c + 38], -90, 90, fill=245, width=8)

    tiles["cult_qiblai_wax"] = _custom_relief_tile("cult_qiblai_wax", "#7D191E", "#F2BA52", "#520E12", 0.40, False, 0.0, _d_qiblai_wax)
    tiles["cult_qiblai_khata"] = _make_surf("cult_qiblai_khata", "#EA9E28", 0.56, 0.08, False, 0.0, "cloth.silk", weave_fine, 0.78, 2.0)

    # 19. compass_hills: STRICT 0.00 FERROUS IRON/STEEL — Cast tin-bronze 8-point Compass-Rose + nephrite + porcelain + cork/fluxgrass!
    def _d_compass_rose(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([16, 16, s - 16, s - 16], outline=_rgb_t("#ECC06A"), width=9)
        dh.ellipse([16, 16, s - 16, s - 16], outline=238, width=9)
        for k in range(8):
            a = k * TAU / 8.0
            r_tip = 92 if k % 2 == 0 else 66
            pts_r = [
                (c + r_tip * math.cos(a), c + r_tip * math.sin(a)),
                (c + 18 * math.cos(a + 0.40), c + 18 * math.sin(a + 0.40)),
                (c + 18 * math.cos(a - 0.40), c + 18 * math.sin(a - 0.40)),
            ]
            dc.polygon(pts_r, fill=_rgb_t("#F0C874") if k % 2 == 0 else _rgb_t("#58927E"))
            dh.polygon(pts_r, fill=245 if k % 2 == 0 else 195)

    tiles["cult_compass_bronze"] = _custom_relief_tile("cult_compass_bronze", "#966530", "#F0C874", "#58927E", 0.36, True, 0.90, _d_compass_rose)

    # --- E. Upgraded Salt/Tea Tiles + Cluster 2 & 3 Cargo Materials & 9 Cultural Triads (20..28) ---
    tiles["solta_halite_crystal"] = _make_surf("solta_halite_crystal", "#F5DFE2", 0.34, 0.08, False, 0.0, "rock.halite.cut", 0.55 * fbm_a + 0.45 * fbm_fine, 0.72, 2.8)
    tiles["palm_bast_cord"] = _make_surf("palm_bast_cord", "#C4A364", 0.78, 0.10, False, 0.0, "fibre.rattan", rope_lay, 0.76, 3.2)
    tiles["rattan_cane"] = _make_surf("rattan_cane", "#B88C4E", 0.68, 0.10, False, 0.0, "fibre.rattan", wicker_h, 0.74, 2.8)

    def _d_tea_xanadui(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([16, 16, s - 16, s - 16], outline=_rgb_t("#8E1E22"), width=8)
        dh.rectangle([16, 16, s - 16, s - 16], outline=195, width=8)
        # 8-spoked Xanadui Wheel + Tocharian-weight Sound-Grid brick-tea seal (0 English!)
        dc.ellipse([c - 34, 34, c + 34, 102], outline=_rgb_t("#8E1E22"), width=6)
        dh.ellipse([c - 34, 34, c + 34, 102], outline=210, width=6)
        for k in range(8):
            a = k * TAU / 8.0
            dc.line([(c, 68), (c + 32 * math.cos(a), 68 + 32 * math.sin(a))], fill=_rgb_t("#8E1E22"), width=4)
        for col_x in (58, 118, 178):
            dc.line([(col_x, 126), (col_x, 206)], fill=_rgb_t("#2E2420"), width=6)
            dc.arc([col_x - 18, 134, col_x + 22, 188], -80, 110, fill=_rgb_t("#2E2420"), width=6)
            dh.line([(col_x, 126), (col_x, 206)], fill=75, width=7)

    tiles["tea_xanadui_stamp"] = _custom_relief_tile("tea_xanadui_stamp", "#D9C39A", "#8E1E22", "#2E2420", 0.64, False, 0.0, _d_tea_xanadui)

    # Cluster 2 & 3 cargo material tiles
    tiles["saltrice_grain"] = _make_surf("saltrice_grain", "#EFECE2", 0.62, 0.10, False, 0.0, "ground.salt", fbm_fine, 0.80, 2.4)
    tiles["ostrich_plume_ivory"] = _make_surf("ostrich_plume_ivory", "#F3EDE2", 0.78, 0.08, False, 0.0, "wool.fleece", straw_rib, 0.82, 2.4)
    tiles["ostrich_plume_charcoal"] = _make_surf("ostrich_plume_charcoal", "#322E2D", 0.78, 0.08, False, 0.0, "fur.sable.sheared", straw_rib, 0.80, 2.4)
    tiles["ostrich_plume_terracotta"] = _make_surf("ostrich_plume_terracotta", "#A84232", 0.78, 0.08, False, 0.0, "wool.fleece", straw_rib, 0.82, 2.4)
    tiles["schist_matrix"] = _make_surf("schist_matrix", "#3E4542", 0.68, 0.10, False, 0.0, "rock.schist.emerald", fbm_a, 0.72, 2.6)
    tiles["emerald_crystal"] = _make_surf("emerald_crystal", "#1E9E58", 0.31, 0.03, False, 0.0, "stone.nephrite", fbm_fine, 0.78, 1.8)
    tiles["saffron_stigma"] = _make_surf("saffron_stigma", "#D63E18", 0.76, 0.10, False, 0.0, "cloth.silk.slub", fbm_fine, 0.82, 2.6)
    tiles["orchil_lichen"] = _make_surf("orchil_lichen", "#74346C", 0.82, 0.08, False, 0.0, "cloth.wool.hoar_orchil", fbm_a, 0.76, 2.8)
    tiles["date_paste_amber"] = _make_surf("date_paste_amber", "#6A361C", 0.48, 0.10, False, 0.0, "wax.machine", fbm_a, 0.80, 2.2)
    tiles["dragonblood_resin"] = _make_surf("dragonblood_resin", "#AD1820", 0.34, 0.06, False, 0.0, "wax.candle", fbm_fine, 0.84, 1.8)
    tiles["golden_spider_silk"] = _make_surf("golden_spider_silk", "#EAC044", 0.38, 0.08, False, 0.0, "cloth.silk.golden_cable", rope_lay, 0.72, 2.8)
    tiles["gossamer_white_silk"] = _make_surf("gossamer_white_silk", "#F4F1E8", 0.36, 0.06, False, 0.0, "cloth.silk.spider", weave_fine, 0.74, 2.2)
    tiles["pigment_ochre_red"] = _make_surf("pigment_ochre_red", "#B83824", 0.86, 0.05, False, 0.0, "ground.salt.ochre", fbm_fine, 0.82, 2.2)
    tiles["pigment_celadonite"] = _make_surf("pigment_celadonite", "#468E76", 0.84, 0.06, False, 0.0, "rock.malachite", fbm_fine, 0.80, 2.2)
    tiles["rainbowfan_herb"] = _make_surf("rainbowfan_herb", "#3B8E7A", 0.66, 0.10, False, 0.0, "foliage.tea.clipped", straw_rib, 0.78, 2.6)
    tiles["ember_plum_gourd"] = _make_surf("ember_plum_gourd", "#B84C28", 0.44, 0.08, False, 0.0, "organic.gourd", fbm_a, 0.76, 2.2)
    tiles["rock_bottle_venom"] = _make_surf("rock_bottle_venom", "#363C32", 0.46, 0.10, False, 0.0, "organic.gourd", fbm_a, 0.76, 2.4)
    tiles["honeycomb_wax"] = _make_surf("honeycomb_wax", "#E4A628", 0.42, 0.08, False, 0.0, "organic.comb.bee", fbm_fine, 0.70, 2.8)
    tiles["cauldron_beast_pelt"] = _make_surf("cauldron_beast_pelt", "#B8782E", 0.78, 0.10, False, 0.0, "patterns/beast-riders/tiger-sabercat-pelt", fbm_fine, 0.45, 2.4)

    # 20. coyote: Cast-bronze Coyote-protome & Hām howl-sweep contour (`0` golden feathers!)
    def _d_coyote(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#E6AC58"), width=8)
        dh.ellipse([18, 18, s - 18, s - 18], outline=235, width=8)
        # Prick-eared coyote protome silhouette + upward Hām howl-sweep contour groove
        pts_head = [(c - 44, c + 28), (c - 38, c - 54), (c - 12, c - 18), (c + 14, c - 56), (c + 26, c - 12), (c + 56, c + 4), (c + 18, c + 30)]
        dc.polygon(pts_head, fill=_rgb_t("#E6AC58"))
        dh.polygon(pts_head, fill=242)
        howl = [(42, s - 56), (112, s - 52), (168, s - 68), (206, s - 112)]
        dc.line(howl, fill=_rgb_t("#38B2B4"), width=8)
        dh.line(howl, fill=220, width=8)

    tiles["cult_coyote_protome"] = _custom_relief_tile("cult_coyote_protome", "#8A5628", "#E6AC58", "#38B2B4", 0.38, True, 0.89, _d_coyote)
    tiles["cult_coyote_eggshell"] = _make_surf("cult_coyote_eggshell", "#F2EAD8", 0.46, 0.08, False, 0.0, "stone.alabaster", fbm_fine, 0.84, 2.0)
    tiles["cult_coyote_kilim"] = _make_surf("cult_coyote_kilim", "#6E2864", 0.78, 0.10, False, 0.0, "patterns/coyote/kilim", weave_coarse, 0.45, 2.4)

    # 21. eastabyss: Crimson `abLacquer` & bright hammered tin-mirror 8-ray Abyssal Star
    def _d_eastabyss(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        for k in range(8):
            a = k * TAU / 8.0
            pts = [(c + 96 * math.cos(a), c + 96 * math.sin(a)),
                   (c + 28 * math.cos(a + 0.38), c + 28 * math.sin(a + 0.38)),
                   (c + 28 * math.cos(a - 0.38), c + 28 * math.sin(a - 0.38))]
            dc.polygon(pts, fill=_rgb_t("#DCE2E8"))
            dh.polygon(pts, fill=242)
        dc.ellipse([c - 30, c - 30, c + 30, c + 30], fill=_rgb_t("#8E181E"), outline=_rgb_t("#DCE2E8"), width=6)

    tiles["cult_abyss_lacquer"] = _custom_relief_tile("cult_abyss_lacquer", "#7A141A", "#DCE2E8", "#B8242C", 0.34, False, 0.0, _d_eastabyss)

    # 22. tabisti: Zsolnay eosin-teal glaze & Tifinagh `ⵣ` Star (`0` scrap salvage!)
    def _d_tabisti(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#E8C258"), width=8)
        dh.ellipse([18, 18, s - 18, s - 18], outline=235, width=8)
        # Canonical Tabist Tifinagh geometric `ⵣ` (yaz) & 8-point star
        dc.line([(c, 44), (c, s - 44)], fill=_rgb_t("#E8C258"), width=10)
        dc.arc([c - 58, 42, c + 58, c - 8], 0, 180, fill=_rgb_t("#E8C258"), width=9)
        dc.arc([c - 58, c + 8, c + 58, s - 42], 180, 360, fill=_rgb_t("#E8C258"), width=9)
        dh.line([(c, 44), (c, s - 44)], fill=245, width=10)

    tiles["cult_tabisti_zsolnay"] = _custom_relief_tile("cult_tabisti_zsolnay", "#186E68", "#E8C258", "#2EA89A", 0.32, False, 0.0, _d_tabisti)
    tiles["cult_tabisti_ganch"] = _make_surf("cult_tabisti_ganch", "#F2EFE8", 0.58, 0.08, False, 0.0, "plaster.ganch.carved", fbm_fine, 0.65, 2.4)
    tiles["cult_tabisti_tocapu"] = _make_surf("cult_tabisti_tocapu", "#B8382E", 0.68, 0.10, False, 0.0, "patterns/tabisti/chakana-tocapu-uncu", weave_fine, 0.40, 2.2)

    # 23. reedlake: Plaited totora reed & stepped *chakana* Fish-sign (`0` totems/formlines!)
    def _d_reedlake(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([24, 24, s - 24, s - 24], outline=_rgb_t("#9E3024"), width=8)
        # Canonical Reed-Lake geometric Fish sign inside stepped *chakana* border
        fish = [(52, c), (c - 10, c - 38), (c + 52, c), (c + 82, c - 28), (c + 82, c + 28), (c + 52, c), (c - 10, c + 38)]
        dc.polygon(fish, fill=_rgb_t("#C66430"), outline=_rgb_t("#F2E4C4"))
        dh.polygon(fish, fill=235)

    tiles["cult_reedlake_chakana"] = _custom_relief_tile("cult_reedlake_chakana", "#D4BA78", "#C66430", "#9E3024", 0.68, False, 0.0, _d_reedlake)
    tiles["cult_reedlake_awayo"] = _make_surf("cult_reedlake_awayo", "#AD2C28", 0.76, 0.10, False, 0.0, "patterns/reedlake/awayo", weave_coarse, 0.42, 2.4)

    # 24. two_horns: The Two Horns (*shurfat* ibex horns) + joined RTL Dasrī stroke
    def _d_twohorns(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#ECC260"), width=8)
        for sgn in (-1, 1):
            pts_h = [(c + sgn * 10, c + 48), (c + sgn * 54, c + 6), (c + sgn * 62, c - 48), (c + sgn * 24, c - 72)]
            dc.line(pts_h, fill=_rgb_t("#F4D27A"), width=12)
            dh.line(pts_h, fill=245, width=12)

    tiles["cult_twohorns_crest"] = _custom_relief_tile("cult_twohorns_crest", "#9E6E2E", "#F4D27A", "#5A3C18", 0.36, True, 0.90, _d_twohorns)
    tiles["cult_twohorns_sadu"] = _make_surf("cult_twohorns_sadu", "#2A583E", 0.78, 0.10, False, 0.0, "patterns/nomad/sadu-band.green", weave_coarse, 0.42, 2.4)

    # 25. beast_riders: Green Three-Talon Claw Slash on bone-and-hide shield (`0` electricity!)
    def _d_br_claw(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#E4DAC2"), width=9)
        dh.ellipse([18, 18, s - 18, s - 18], outline=225, width=9)
        for off in (-46, 0, 46):
            pts = [(56 + off, 42), (124 + off, 128), (186 + off, 214)]
            dc.line(pts, fill=_rgb_t("#2FA852"), width=16)
            dh.line(pts, fill=240, width=16)

    tiles["cult_br_threeclaw"] = _custom_relief_tile("cult_br_threeclaw", "#4A3525", "#2FA852", "#E4DAC2", 0.62, False, 0.0, _d_br_claw)

    # 26. painted_men (STRICT 0.00 METALNESS, 0 POTTERY, 0 BAMBOO, 0 TLINGIT!): Stencilled Ochre Hand in Track-Rings
    def _d_pm_hand(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        for rr, col in ((102, "#EDE6D4"), (78, "#DF9E2C"), (56, "#448E76")):
            dc.ellipse([c - rr, c - rr, c + rr, c + rr], outline=_rgb_t(col), width=8)
            dh.ellipse([c - rr, c - rr, c + rr, c + rr], outline=210, width=8)
        dc.ellipse([c - 22, c - 10, c + 22, c + 32], fill=_rgb_t("#EDE6D4"))
        for fa in (-0.68, -0.32, 0.04, 0.38, 0.76):
            dc.line([(c + 8 * math.sin(fa), c - 4), (c + 44 * math.sin(fa), c - 44 * math.cos(fa))], fill=_rgb_t("#EDE6D4"), width=8)

    tiles["cult_pm_handring"] = _custom_relief_tile("cult_pm_handring", "#A83220", "#EDE6D4", "#DF9E2C", 0.78, False, 0.0, _d_pm_hand)
    tiles["cult_pm_rarrk"] = _make_surf("cult_pm_rarrk", "#B8522E", 0.72, 0.10, False, 0.0, "patterns/painted/rarrk-bark", weave_coarse, 0.35, 2.4)

    # 27. korona (STRICT 0.00 METALNESS, 0 IRON/COPPER, 0 LETTERS!): Tepui quartzite Hām 6-tone contour & vowel dots
    def _d_korona_hum(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.ellipse([18, 18, s - 18, s - 18], outline=_rgb_t("#8E2F4F"), width=10)
        dh.ellipse([18, 18, s - 18, s - 18], outline=220, width=10)
        for ry, dy, dcol in ((78, -22, "#D64438"), (132, 20, "#3EA888"), (184, -18, "#E8B834")):
            pts = [(48, ry), (112, ry + dy), (178, ry - dy), (194, ry - dy + 14)]
            dc.line(pts, fill=_rgb_t("#2C2428"), width=9)
            dh.line(pts, fill=52, width=10)
            dc.ellipse([106, ry + dy - 18, 122, ry + dy - 2], fill=_rgb_t(dcol))

    tiles["cult_korona_hum"] = _custom_relief_tile("cult_korona_hum", "#C8B4B6", "#2C2428", "#8E2F4F", 0.64, False, 0.0, _d_korona_hum)
    tiles["cult_korona_obsidian"] = _make_surf("cult_korona_obsidian", "#22252A", 0.32, 0.04, False, 0.0, "stone.obsidian.pancake_flaked", fbm_a, 0.75, 2.2)
    tiles["cult_korona_orchil"] = _make_surf("cult_korona_orchil", "#6E2868", 0.76, 0.08, False, 0.0, "cloth.wool.hoar_orchil", rope_lay, 0.74, 2.6)

    # 28. silkhead (STRICT 0.00 FERROUS IRON/STEEL!): Tin-bronze Spider-Web & Lodestone Rose + Gossamer silk
    def _d_silkhead(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        for rr in (96, 66, 36):
            dc.ellipse([c - rr, c - rr, c + rr, c + rr], outline=_rgb_t("#F2CA6B"), width=6)
            dh.ellipse([c - rr, c - rr, c + rr, c + rr], outline=235, width=6)
        for k in range(8):
            a = k * TAU / 8.0
            dc.line([(c, c), (c + 96 * math.cos(a), c + 96 * math.sin(a))], fill=_rgb_t("#F2CA6B"), width=5)
            dh.line([(c, c), (c + 96 * math.cos(a), c + 96 * math.sin(a))], fill=240, width=5)

    tiles["cult_silkhead_bronze"] = _custom_relief_tile("cult_silkhead_bronze", "#8E5E2B", "#F2CA6B", "#3D8E64", 0.36, True, 0.90, _d_silkhead)
    tiles["cult_silkhead_gossamer"] = _make_surf("cult_silkhead_gossamer", "#F4EFE2", 0.38, 0.06, False, 0.0, "cloth.silk.spider", weave_fine, 0.76, 2.2)

    # Hard assertion: Kimr, Painted Men, Tribal Korona & all non-metal tiles have exact 0.000000 metalness everywhere
    for k, td in tiles.items():
        assert float(td.orm[..., 1].min()) >= 0.299 and float(td.orm[..., 1].max()) <= 0.921, f"{k} roughness out of [0.30, 0.92]"
        if k.startswith(("cult_kimr_", "cult_pm_", "cult_korona_")) or not td.is_metal:
            assert float(td.orm[..., 2].max()) == 0.0, f"{k} expected strict 0.00 metalness!"
        else:
            assert float(td.orm[..., 2].min()) >= 0.855, f"{k} metalness < 0.85!"

    return tiles


# ==============================================================================
# 3. SCULPTURAL MESH BUILDER, SURFACE SNAP RAYCASTER & BINARY GLB EXPORTER
# ==============================================================================

class SocketSpec:
    def __init__(
        self,
        name: str,
        pos: Tuple[float, float, float],
        normal: Tuple[float, float, float] = (0.0, 0.0, 1.0),
        up_hint: Tuple[float, float, float] = (0.0, 1.0, 0.0),
        snap_to_mesh: bool = True,
    ) -> None:
        self.name = name
        self.pos = np.asarray(pos, dtype=np.float32)
        self.normal = np.asarray(normal, dtype=np.float32)
        self.up_hint = np.asarray(up_hint, dtype=np.float32)
        self.snap_to_mesh = snap_to_mesh


class PropMeshBuilder:
    def __init__(self, name: str) -> None:
        self.name = name
        self._pos: Dict[str, List[np.ndarray]] = {}
        self._nrm: Dict[str, List[np.ndarray]] = {}
        self._uv: Dict[str, List[np.ndarray]] = {}
        self._idx: Dict[str, List[np.ndarray]] = {}
        self._vc: Dict[str, int] = {}

    def add_raw(
        self,
        tile: str,
        pos: np.ndarray,
        nrm: np.ndarray,
        uv01: np.ndarray,
        idx: np.ndarray,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        if len(idx) == 0:
            return
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        nl = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(nl > 1e-8, n / np.maximum(nl, 1e-8), np.array([0.0, 1.0, 0.0], dtype=np.float32))
        uv = np.clip(uv01.astype(np.float32), 0.0, 1.0)

        tris = idx.reshape(-1, 3).astype(np.uint32, copy=True)
        v0, v1, v2 = p[tris[:, 0]], p[tris[:, 1]], p[tris[:, 2]]
        fn = np.cross(v1 - v0, v2 - v0)
        area2 = np.linalg.norm(fn, axis=-1)
        keep = area2 > 1e-10
        if not np.any(keep):
            return
        tris = tris[keep]
        fn = fn[keep]
        avg_n = n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]]
        flip = np.einsum("ij,ij->i", fn, avg_n) < 0.0
        if np.any(flip):
            tris[flip, 1], tris[flip, 2] = tris[flip, 2].copy(), tris[flip, 1].copy()

        base = self._vc.get(tile, 0)
        self._pos.setdefault(tile, []).append(p)
        self._nrm.setdefault(tile, []).append(n)
        self._uv.setdefault(tile, []).append(uv)
        self._idx.setdefault(tile, []).append(tris.reshape(-1) + base)
        self._vc[tile] = base + len(p)

    def tri_count(self) -> int:
        return sum(sum(len(ix) for ix in lst) // 3 for lst in self._idx.values())

    def add_box(
        self,
        tile: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        omit_top: bool = False,
        omit_bottom: bool = False,
    ) -> None:
        hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
        faces = [
            ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
            ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
            ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
            ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
        ]
        if not omit_top:
            faces.append(([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)))
        if not omit_bottom:
            faces.append(([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)))
        nf = len(faces)
        pos = np.array([v for f, _ in faces for v in f], dtype=np.float32)
        nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
        uv = np.tile(np.array([[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], dtype=np.float32), (nf, 1))
        k = np.arange(nf, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(tile, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_trapezoid_prism(
        self,
        tile: str,
        bot_wx_dz: Tuple[float, float],
        top_wx_dz: Tuple[float, float],
        height: float,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        bx, bz = bot_wx_dz[0] * 0.5, bot_wx_dz[1] * 0.5
        tx, tz = top_wx_dz[0] * 0.5, top_wx_dz[1] * 0.5
        hy = height * 0.5
        b = [(-bx, -hy, +bz), (+bx, -hy, +bz), (+bx, -hy, -bz), (-bx, -hy, -bz)]
        t = [(-tx, +hy, +tz), (+tx, +hy, +tz), (+tx, +hy, -tz), (-tx, +hy, -tz)]
        quads = [
            (b[0], b[1], t[1], t[0]),  # +Z
            (b[1], b[2], t[2], t[1]),  # +X
            (b[2], b[3], t[3], t[2]),  # -Z
            (b[3], b[0], t[0], t[3]),  # -X
            (t[0], t[1], t[2], t[3]),  # +Y
            (b[3], b[2], b[1], b[0]),  # -Y
        ]
        pos_l, nrm_l, uv_l, idx_l = [], [], [], []
        vc = 0
        for qa, qb, qc, qd in quads:
            va, vb, vc_p, vd = np.array(qa, np.float32), np.array(qb, np.float32), np.array(qc, np.float32), np.array(qd, np.float32)
            fn = np.cross(vb - va, vd - va)
            fn /= max(float(np.linalg.norm(fn)), 1e-8)
            pos_l.extend([va, vb, vc_p, vd])
            nrm_l.extend([fn, fn, fn, fn])
            uv_l.extend([(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)])
            idx_l.extend([vc, vc + 1, vc + 2, vc, vc + 2, vc + 3])
            vc += 4
        self.add_raw(tile, np.asarray(pos_l, np.float32), np.asarray(nrm_l, np.float32), np.asarray(uv_l, np.float32), np.asarray(idx_l, np.uint32), rot=rot, offset=center)

    def add_polygon_extrusion(
        self,
        tile: str,
        pts_xy: List[Tuple[float, float]],
        z0: float,
        z1: float,
        bevel: float = 0.0,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        """Extrudes a 2D convex/star polygon in XY along Z from z0 to z1 with optional front bevel (+Z outward)."""
        pts = np.asarray(pts_xy, dtype=np.float32)
        n = len(pts)
        cx, cy = float(pts[:, 0].mean()), float(pts[:, 1].mean())
        span_x = max(float(pts[:, 0].max() - pts[:, 0].min()), 1e-4)
        span_y = max(float(pts[:, 1].max() - pts[:, 1].min()), 1e-4)
        min_x, min_y = float(pts[:, 0].min()), float(pts[:, 1].min())

        def _uv_xy(x: float, y: float) -> Tuple[float, float]:
            return ((x - min_x) / span_x, 1.0 - (y - min_y) / span_y)

        pos_l, nrm_l, uv_l, idx_l = [], [], [], []
        vc = 0
        z_mid = z1 - bevel if bevel > 1e-5 else z1
        shrink = max(0.65, 1.0 - bevel / max(0.5 * min(span_x, span_y), 1e-3)) if bevel > 1e-5 else 1.0
        top_pts = np.column_stack([cx + (pts[:, 0] - cx) * shrink, cy + (pts[:, 1] - cy) * shrink]).astype(np.float32)

        # Back cap (-Z)
        c_back = np.array([cx, cy, z0], np.float32)
        for i in range(n):
            j = (i + 1) % n
            va = np.array([pts[j, 0], pts[j, 1], z0], np.float32)
            vb = np.array([pts[i, 0], pts[i, 1], z0], np.float32)
            fn = np.array([0.0, 0.0, -1.0], np.float32)
            pos_l.extend([c_back, va, vb])
            nrm_l.extend([fn, fn, fn])
            uv_l.extend([_uv_xy(cx, cy), _uv_xy(pts[j, 0], pts[j, 1]), _uv_xy(pts[i, 0], pts[i, 1])])
            idx_l.extend([vc, vc + 1, vc + 2])
            vc += 3

        # Side walls z0 -> z_mid
        for i in range(n):
            j = (i + 1) % n
            va = np.array([pts[i, 0], pts[i, 1], z0], np.float32)
            vb = np.array([pts[j, 0], pts[j, 1], z0], np.float32)
            vc_p = np.array([pts[j, 0], pts[j, 1], z_mid], np.float32)
            vd = np.array([pts[i, 0], pts[i, 1], z_mid], np.float32)
            fn = np.cross(vb - va, vd - va)
            if float(np.dot(fn[:2], 0.5 * (pts[i] + pts[j]) - np.array([cx, cy]))) < 0.0:
                fn = -fn
            fn /= max(float(np.linalg.norm(fn)), 1e-8)
            pos_l.extend([va, vb, vc_p, vd])
            nrm_l.extend([fn, fn, fn, fn])
            uv_l.extend([(0.0, 0.0), (1.0, 0.0), (1.0, 0.3), (0.0, 0.3)])
            idx_l.extend([vc, vc + 1, vc + 2, vc, vc + 2, vc + 3])
            vc += 4

        if bevel > 1e-5:
            for i in range(n):
                j = (i + 1) % n
                va = np.array([pts[i, 0], pts[i, 1], z_mid], np.float32)
                vb = np.array([pts[j, 0], pts[j, 1], z_mid], np.float32)
                vc_p = np.array([top_pts[j, 0], top_pts[j, 1], z1], np.float32)
                vd = np.array([top_pts[i, 0], top_pts[i, 1], z1], np.float32)
                fn = np.cross(vb - va, vd - va)
                if fn[2] < 0.0:
                    fn = -fn
                fn /= max(float(np.linalg.norm(fn)), 1e-8)
                pos_l.extend([va, vb, vc_p, vd])
                nrm_l.extend([fn, fn, fn, fn])
                uv_l.extend([_uv_xy(pts[i, 0], pts[i, 1]), _uv_xy(pts[j, 0], pts[j, 1]), _uv_xy(top_pts[j, 0], top_pts[j, 1]), _uv_xy(top_pts[i, 0], top_pts[i, 1])])
                idx_l.extend([vc, vc + 1, vc + 2, vc, vc + 2, vc + 3])
                vc += 4

        # Front face (+Z)
        c_front = np.array([cx, cy, z1], np.float32)
        for i in range(n):
            j = (i + 1) % n
            va = np.array([top_pts[i, 0], top_pts[i, 1], z1], np.float32)
            vb = np.array([top_pts[j, 0], top_pts[j, 1], z1], np.float32)
            fn = np.array([0.0, 0.0, 1.0], np.float32)
            pos_l.extend([c_front, va, vb])
            nrm_l.extend([fn, fn, fn])
            uv_l.extend([_uv_xy(cx, cy), _uv_xy(top_pts[i, 0], top_pts[i, 1]), _uv_xy(top_pts[j, 0], top_pts[j, 1])])
            idx_l.extend([vc, vc + 1, vc + 2])
            vc += 3

        self.add_raw(tile, np.asarray(pos_l, np.float32), np.asarray(nrm_l, np.float32), np.asarray(uv_l, np.float32), np.asarray(idx_l, np.uint32), rot=rot, offset=offset)

    def add_lathe(
        self,
        tile: str,
        profile_ra: List[Tuple[float, float]],
        n_seg: int = 14,
        axis: str = "y",
        smooth_radial: bool = True,
        theta0: float = 0.0,
        theta1: float = TAU,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        lobe_fn: Optional[Callable[[float, float], float]] = None,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        prof = np.asarray(profile_ra, dtype=np.float32)
        n_pts = len(prof)
        if n_pts < 2:
            return
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        s_cum = np.concatenate([[0.0], np.cumsum(ds)])
        total_s = max(float(s_cum[-1]), 1e-5)
        cols = n_seg + 1
        ang = theta0 + (theta1 - theta0) * (np.arange(cols, dtype=np.float32) / n_seg)
        u_vals = np.linspace(0.0, 1.0, cols, dtype=np.float32)
        ca, sa = np.cos(ang), np.sin(ang)
        sx, sz = scale_xz

        for i in range(n_pts - 1):
            r0, a0 = float(prof[i, 0]), float(prof[i, 1])
            r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
            if r0 < 1e-6 and r1 < 1e-6:
                continue
            v0 = float(s_cum[i] / total_s)
            v1 = float(s_cum[i + 1] / total_s)
            dr, da = r1 - r0, a1 - a0
            slen = math.hypot(dr, da)
            if slen < 1e-7:
                continue
            nr, na = da / slen, -dr / slen

            def _ring(rv: float, av: float) -> Tuple[np.ndarray, np.ndarray]:
                m = np.array([lobe_fn(float(th), av) for th in ang], dtype=np.float32) if lobe_fn is not None else np.ones(cols, dtype=np.float32)
                rr = rv * m
                if axis == "y":
                    p = np.column_stack([rr * sa * sx, np.full(cols, av, np.float32), rr * ca * sz])
                    n = np.column_stack([nr * sa / max(sx, 1e-4), np.full(cols, na, np.float32), nr * ca / max(sz, 1e-4)])
                elif axis == "x":
                    p = np.column_stack([np.full(cols, av, np.float32), rr * ca * sx, rr * sa * sz])
                    n = np.column_stack([np.full(cols, na, np.float32), nr * ca / max(sx, 1e-4), nr * sa / max(sz, 1e-4)])
                else:
                    p = np.column_stack([rr * ca * sx, rr * sa * sz, np.full(cols, av, np.float32)])
                    n = np.column_stack([nr * ca / max(sx, 1e-4), nr * sa / max(sz, 1e-4), np.full(cols, na, np.float32)])
                return p.astype(np.float32), n.astype(np.float32)

            p0, n0 = _ring(r0, a0)
            p1, n1 = _ring(r1, a1)
            if smooth_radial:
                pos = np.vstack([p0, p1])
                nrm = np.vstack([n0, n1])
                uv = np.vstack([np.column_stack([u_vals, np.full(cols, v0, np.float32)]), np.column_stack([u_vals, np.full(cols, v1, np.float32)])])
                k = np.arange(cols - 1, dtype=np.uint32)
                tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
                self.add_raw(tile, pos, nrm, uv, tris, rot=rot, offset=offset)
            else:
                q = cols - 1
                va, vb, vc_p, vd = p0[:-1], p0[1:], p1[1:], p1[:-1]
                fn = np.cross(vb - va, vd - va)
                low = np.linalg.norm(fn, axis=-1) < 1e-9
                if np.any(low):
                    fn[low] = np.cross(vc_p[low] - vb[low], vd[low] - vb[low])
                ref = 0.5 * (n0[:-1] + n1[1:])
                fn[np.einsum("ij,ij->i", fn, ref) < 0.0] *= -1.0
                pos = np.empty((q * 4, 3), dtype=np.float32)
                pos[0::4], pos[1::4], pos[2::4], pos[3::4] = va, vb, vc_p, vd
                nrm = np.repeat(fn, 4, axis=0)
                uv = np.empty((q * 4, 2), dtype=np.float32)
                uv[0::4] = np.column_stack([u_vals[:-1], np.full(q, v0, np.float32)])
                uv[1::4] = np.column_stack([u_vals[1:], np.full(q, v0, np.float32)])
                uv[2::4] = np.column_stack([u_vals[1:], np.full(q, v1, np.float32)])
                uv[3::4] = np.column_stack([u_vals[:-1], np.full(q, v1, np.float32)])
                bk = np.arange(q, dtype=np.uint32) * 4
                tris = np.column_stack([bk, bk + 1, bk + 2, bk, bk + 2, bk + 3]).reshape(-1)
                self.add_raw(tile, pos, nrm, uv, tris, rot=rot, offset=offset)

    def add_cylinder(
        self,
        tile: str,
        r_bot: float,
        r_top: float,
        h: float,
        n_seg: int = 12,
        axis: str = "y",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        cap_bot: bool = True,
        cap_top: bool = True,
        smooth: bool = True,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(tile, prof, n_seg=n_seg, axis=axis, smooth_radial=smooth, scale_xz=scale_xz, rot=rot, offset=center)

    def add_annulus(
        self,
        tile: str,
        r_in: float,
        r_out: float,
        a0: float,
        a1: float,
        n_seg: int = 16,
        axis: str = "y",
        smooth: bool = True,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        self.add_lathe(
            tile,
            [(r_in, a0), (r_out, a0), (r_out, a1), (r_in, a1), (r_in, a0)],
            n_seg=n_seg,
            axis=axis,
            smooth_radial=smooth,
            scale_xz=scale_xz,
            rot=rot,
            offset=offset,
        )

    def add_torus(
        self,
        tile: str,
        r_major: float,
        r_minor: float,
        n_maj: int = 14,
        n_min: int = 6,
        axis: str = "y",
        arc0: float = 0.0,
        arc1: float = TAU,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(tile, prof, n_seg=n_maj, axis=axis, theta0=arc0, theta1=arc1, scale_xz=scale_xz, rot=rot, offset=offset)

    def add_ellipsoid(
        self,
        tile: str,
        radii: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        n_seg: int = 12,
        n_rings: int = 7,
        wobble_seed: Optional[int] = None,
        wobble_amp: float = 0.08,
        flat_bottom: bool = False,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        rng = np.random.default_rng(wobble_seed) if wobble_seed is not None else None
        ph_k = rng.uniform(0.0, TAU, 3) if rng is not None else np.zeros(3)
        phis = np.linspace(-0.5 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        rx, ry, rz = radii
        verts, nrms, uvs = [], [], []
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            for it, th in enumerate(thetas):
                th_w = 0.0 if it == n_seg else float(th)
                ct, st = math.cos(th_w), math.sin(th_w)
                wob = 1.0
                if rng is not None:
                    wob += wobble_amp * (math.cos(2.0 * th_w + float(ph_k[0])) * cp + 0.7 * math.sin(3.0 * th_w - 2.0 * float(ph) + float(ph_k[1])))
                ux, uy, uz = cp * st, sp, cp * ct
                py = ry * uy * wob
                if flat_bottom and py < -0.78 * ry:
                    py = -0.78 * ry
                verts.append((rx * ux * wob, py, rz * uz * wob))
                nrms.append((ux / max(rx, 1e-4), uy / max(ry, 1e-4), uz / max(rz, 1e-4)))
                uvs.append((it / n_seg, ip / n_rings))
        tris = []
        stride = n_seg + 1
        for ip in range(n_rings):
            for it in range(n_seg):
                a = ip * stride + it
                tris.extend([a, a + 1, a + stride + 1, a, a + stride + 1, a + stride])
        self.add_raw(tile, np.asarray(verts, np.float32), np.asarray(nrms, np.float32), np.asarray(uvs, np.float32), np.asarray(tris, np.uint32), rot=rot, offset=center)

    def add_tube(
        self,
        tile: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 8,
        caps: bool = True,
    ) -> None:
        a, b = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
        d = b - a
        ln = float(np.linalg.norm(d))
        if ln < 1e-5:
            return
        self.add_cylinder(
            tile,
            r_bot=r0,
            r_top=r0 if r1 is None else r1,
            h=ln,
            n_seg=n_seg,
            axis="y",
            center=tuple(0.5 * (a + b)),
            cap_bot=caps,
            cap_top=caps,
            rot=_basis_from_y(d),
        )

    def add_polyline_tube(
        self,
        tile: str,
        pts: List[Tuple[float, float, float]],
        radius: float,
        n_seg: int = 6,
        taper_end: float = 1.0,
    ) -> None:
        m = len(pts) - 1
        for i in range(m):
            f0 = 1.0 - (1.0 - taper_end) * (i / max(1, m))
            f1 = 1.0 - (1.0 - taper_end) * ((i + 1) / max(1, m))
            self.add_tube(tile, pts[i], pts[i + 1], r0=radius * f0, r1=radius * f1, n_seg=n_seg, caps=(i == 0 or i == m - 1))

    @staticmethod
    def _geom_modules():
        import sys
        geom_dir = str(REPO_ROOT / "tools" / "geometry")
        if geom_dir not in sys.path:
            sys.path.insert(0, geom_dir)
        import manifold_csg as mcsg
        import cad_station_parts as ccad
        return mcsg, ccad

    def add_gear_wheel(
        self,
        tile: str,
        r_root: float,
        r_tip: float,
        thickness: float,
        n_teeth: int = 10,
        r_bore: float = 0.0,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        spokes: int = 5,
    ) -> None:
        nt = max(6, int(n_teeth))
        mod_m = float(r_tip) / (0.5 * float(nt) + 1.0)
        rp = 0.5 * float(nt) * mod_m
        rb = rp * math.cos(math.radians(20.0))
        ra = float(r_tip)
        rf = max(0.002, float(r_root))

        def _inv_pt(r_val: float) -> Tuple[float, float]:
            if r_val <= rb:
                return (r_val, 0.0)
            t = math.sqrt(max(0.0, (r_val / rb) ** 2 - 1.0))
            return (rb * (math.cos(t) + t * math.sin(t)), rb * (math.sin(t) - t * math.cos(t)))

        px_p, py_p = _inv_pt(rp)
        alpha_p = math.atan2(py_p, px_p)
        half_ang = (math.pi / (2.0 * float(nt))) + alpha_p

        r_samples = np.linspace(max(rf, rb * 0.98), ra, 3)
        flank_r = []
        for rv in r_samples:
            ix, iy = _inv_pt(float(rv))
            ang = math.atan2(iy, ix) - half_ang
            rad = math.hypot(ix, iy)
            flank_r.append((rad, ang))

        pts_xy: List[Tuple[float, float]] = []
        tooth_step = TAU / float(nt)
        for k in range(nt):
            base_a = k * tooth_step
            r_start_a = base_a + flank_r[0][1]
            if rf < rb:
                pts_xy.append((rf * math.cos(r_start_a), rf * math.sin(r_start_a)))
            for rad, ang in flank_r:
                a = base_a + ang
                pts_xy.append((rad * math.cos(a), rad * math.sin(a)))
            for rad, ang in reversed(flank_r):
                a = base_a - ang
                pts_xy.append((rad * math.cos(a), rad * math.sin(a)))
            if rf < rb:
                r_end_a = base_a - flank_r[0][1]
                pts_xy.append((rf * math.cos(r_end_a), rf * math.sin(r_end_a)))

        self.add_polygon_extrusion(tile, pts_xy, -0.5 * thickness, +0.5 * thickness, bevel=0.0, rot=rot, offset=center)
        hub_r = max(r_bore * 1.45, 0.36 * rf)
        if hub_r < 0.82 * rf:
            self.add_cylinder(tile, hub_r, hub_r, thickness * 1.28, n_seg=10, axis="z", center=center, rot=rot)
        if r_bore > 1e-4:
            self.add_cylinder("oiled_iron", r_bore, r_bore, thickness * 1.34, n_seg=10, axis="z", center=center, rot=rot)

    def add_manifold(
        self,
        tile: str,
        solid: Any,
        sharp_angle: float = 48.0,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> Dict[str, Any]:
        mcsg, _ = self._geom_modules()
        m = mcsg.manifold_to_uv_mesh(solid, sharp_angle=sharp_angle, uv_scale=2.2, uv_mode="unit01")
        self.add_raw(tile, m["P"], m["N"], m["UV"], m["T"].reshape(-1), rot=rot, offset=offset)
        return m

    def add_hollow_box_csg(
        self,
        tile: str,
        size: Tuple[float, float, float],
        wall_t: float = 0.022,
        open_face: str = "+y",
        bevel: float = 0.006,
        rabbet_lip: bool = True,
        keyhole_front: bool = False,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
    ) -> float:
        mcsg, _ = self._geom_modules()
        solid, holds_m3 = mcsg.build_hollow_box_csg(
            float(size[0]), float(size[1]), float(size[2]),
            wall_t=wall_t, open_face=open_face, bevel=bevel, rabbet_lip=rabbet_lip, keyhole_front=keyhole_front,
        )
        self.add_manifold(tile, solid, sharp_angle=48.0, rot=rot, offset=center)
        return holds_m3

    def add_pierced_jali_panel(
        self,
        tile: str,
        width: float,
        height: float,
        thickness: float = 0.024,
        frame_border: float = 0.036,
        hex_pitch: float = 0.072,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
    ) -> int:
        mcsg, _ = self._geom_modules()
        solid, n_cuts = mcsg.build_pierced_jali_screen(
            width=width, height=height, thickness=thickness, frame_border=frame_border, hex_pitch=hex_pitch,
        )
        self.add_manifold(tile, solid, sharp_angle=48.0, rot=rot, offset=center)
        return n_cuts

    def add_catenary_cable(
        self,
        tile: str,
        p0: Tuple[float, float, float],
        p1: Tuple[float, float, float],
        radius: float = 0.009,
        slack_ratio: float = 1.05,
        strands: int = 3,
        n_pts: int = 14,
        n_sides: int = 6,
    ) -> float:
        _, ccad = self._geom_modules()
        m = ccad.solve_catenary_3d_cable(
            p0, p1, radius=radius, slack_ratio=slack_ratio, n_pts=n_pts, n_sides=n_sides, strands=strands, uv_mode="unit01",
        )
        self.add_raw(tile, m["P"], m["N"], m["UV"], m["T"].reshape(-1))
        return float(m["arc_length_m"])

    def normalize_to_envelope(
        self,
        target_wdh: Tuple[float, float, float],
        sockets: List[SocketSpec],
    ) -> List[SocketSpec]:
        """Scales & aligns geometry so span == [W, D, H], min_y == 0.000, center_x == 0.0, center_z == 0.0,
        and ray-snaps sockets onto the exact outer surface!"""
        all_p = np.vstack([np.vstack(v) for v in self._pos.values()])
        bmin = all_p.min(axis=0)
        bmax = all_p.max(axis=0)
        span = np.maximum(bmax - bmin, 1e-5)
        tw, td, th = target_wdh
        scale = np.array([tw / span[0], th / span[1], td / span[2]], dtype=np.float32)
        old_center_xz_miny = np.array([0.5 * (bmin[0] + bmax[0]), bmin[1], 0.5 * (bmin[2] + bmax[2])], dtype=np.float32)

        inv_scale = 1.0 / np.maximum(scale, 1e-5)
        tri_v0, tri_v1, tri_v2 = [], [], []
        for tile in list(self._pos.keys()):
            new_p_list, new_n_list = [], []
            for p, n in zip(self._pos[tile], self._nrm[tile]):
                p2 = (p - old_center_xz_miny) * scale
                n2 = n * inv_scale
                nl = np.linalg.norm(n2, axis=-1, keepdims=True)
                n2 = np.where(nl > 1e-8, n2 / np.maximum(nl, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))
                new_p_list.append(p2.astype(np.float32))
                new_n_list.append(n2.astype(np.float32))
            self._pos[tile] = new_p_list
            self._nrm[tile] = new_n_list
            p_cat = np.vstack(new_p_list)
            idx_cat = np.concatenate(self._idx[tile]).reshape(-1, 3)
            tri_v0.append(p_cat[idx_cat[:, 0]])
            tri_v1.append(p_cat[idx_cat[:, 1]])
            tri_v2.append(p_cat[idx_cat[:, 2]])

        v0_all = np.vstack(tri_v0)
        v1_all = np.vstack(tri_v1)
        v2_all = np.vstack(tri_v2)

        snapped_sockets: List[SocketSpec] = []
        for sk in sockets:
            sp = (sk.pos - old_center_xz_miny) * scale
            sn = sk.normal * inv_scale
            sn /= max(float(np.linalg.norm(sn)), 1e-8)
            if sk.snap_to_mesh:
                # Cast ray from outside inward along -sn to find outermost surface hit
                ray_o = sp + sn * 0.45
                ray_d = -sn
                e1 = v1_all - v0_all
                e2 = v2_all - v0_all
                h_vec = np.cross(ray_d[None, :], e2)
                det = np.einsum("ij,ij->i", e1, h_vec)
                mask = np.abs(det) > 1e-8
                if np.any(mask):
                    inv_det = np.zeros_like(det)
                    inv_det[mask] = 1.0 / det[mask]
                    s_vec = ray_o[None, :] - v0_all
                    u_b = inv_det * np.einsum("ij,ij->i", s_vec, h_vec)
                    q_vec = np.cross(s_vec, e1)
                    v_b = inv_det * np.einsum("j,ij->i", ray_d, q_vec)
                    t_hit = inv_det * np.einsum("ij,ij->i", e2, q_vec)
                    valid = mask & (u_b >= -1e-4) & (v_b >= -1e-4) & (u_b + v_b <= 1.0002) & (t_hit > 0.0)
                    if np.any(valid):
                        best_t = float(t_hit[valid].min())
                        sp = ray_o + ray_d * best_t + sn * 0.0012
            if sk.name in ("Socket_Flourish_Tie", "Socket_Flourish"):
                sp[1] = max(float(sp[1]), min(0.085, 0.55 * th))
            snapped_sockets.append(SocketSpec(sk.name, tuple(sp.tolist()), tuple(sn.tolist()), tuple(sk.up_hint.tolist()), False))
        return snapped_sockets

    def compile_primitives(
        self,
        tile_uv_map: Dict[str, Tuple[str, int, int, int, int]],
    ) -> List[Dict[str, Any]]:
        """Groups geometry by glTF material ('mat_dielectric' vs 'mat_metallic'), remaps UVs into packed cells,
        and computes Lengyel VEC4 tangents with strict NaN assertions."""
        grouped_pos: Dict[str, List[np.ndarray]] = {}
        grouped_nrm: Dict[str, List[np.ndarray]] = {}
        grouped_uv: Dict[str, List[np.ndarray]] = {}
        grouped_idx: Dict[str, List[np.ndarray]] = {}
        grouped_vc: Dict[str, int] = {}

        for tile in sorted(self._pos.keys()):
            mat_name, cx, cy, w_px, h_px = tile_uv_map[tile]
            pos = np.vstack(self._pos[tile]).astype(np.float32)
            nrm = np.vstack(self._nrm[tile]).astype(np.float32)
            uv01 = np.vstack(self._uv[tile]).astype(np.float32)
            idx = np.concatenate(self._idx[tile]).astype(np.uint32)

            uv_m = np.empty_like(uv01)
            uv_m[:, 0] = (cx * TILE_CELL + TILE_GUTTER + np.clip(uv01[:, 0], 0.0, 1.0) * TILE_CORE) / float(w_px)
            uv_m[:, 1] = (cy * TILE_CELL + TILE_GUTTER + np.clip(uv01[:, 1], 0.0, 1.0) * TILE_CORE) / float(h_px)

            b = grouped_vc.get(mat_name, 0)
            grouped_pos.setdefault(mat_name, []).append(pos)
            grouped_nrm.setdefault(mat_name, []).append(nrm)
            grouped_uv.setdefault(mat_name, []).append(uv_m)
            grouped_idx.setdefault(mat_name, []).append(idx + b)
            grouped_vc[mat_name] = b + len(pos)

        out: List[Dict[str, Any]] = []
        for mat_name in sorted(grouped_pos.keys()):
            pos = np.vstack(grouped_pos[mat_name]).astype(np.float32)
            nrm = np.vstack(grouped_nrm[mat_name]).astype(np.float32)
            uv = np.vstack(grouped_uv[mat_name]).astype(np.float32)
            idx = np.concatenate(grouped_idx[mat_name]).astype(np.uint32)

            key = np.hstack([
                np.round(pos * 20000.0).astype(np.int32),
                np.round(nrm * 2000.0).astype(np.int32),
                np.round(uv * 16384.0).astype(np.int32),
            ])
            _, first_idx, inv_map = np.unique(key, axis=0, return_index=True, return_inverse=True)
            pos, nrm, uv = pos[first_idx], nrm[first_idx], uv[first_idx]
            idx = inv_map[idx].astype(np.uint32)

            # Lengyel VEC4 tangent space
            tan1 = np.zeros_like(pos)
            tan2 = np.zeros_like(pos)
            tris = idx.reshape(-1, 3)
            i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
            e1, e2 = pos[i1] - pos[i0], pos[i2] - pos[i0]
            duv1, duv2 = uv[i1] - uv[i0], uv[i2] - uv[i0]
            denom = duv1[:, 0] * duv2[:, 1] - duv2[:, 0] * duv1[:, 1]
            valid = np.abs(denom) > 1e-8
            r = np.where(valid, 1.0 / np.where(valid, denom, 1.0), 0.0)[:, None]
            sdir = (duv2[:, 1:2] * e1 - duv1[:, 1:2] * e2) * r
            tdir = (duv1[:, 0:1] * e2 - duv2[:, 0:1] * e1) * r
            for ii in (i0, i1, i2):
                np.add.at(tan1, ii, sdir)
                np.add.at(tan2, ii, tdir)
            t_ortho = tan1 - nrm * np.einsum("ij,ij->i", nrm, tan1)[:, None]
            t_len = np.linalg.norm(t_ortho, axis=-1)
            fallback = np.cross(nrm, np.where(np.abs(nrm[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]).astype(np.float32))
            fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-6)
            t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
            handed = np.where(np.einsum("ij,ij->i", np.cross(nrm, t_unit), tan2) < 0.0, -1.0, 1.0).astype(np.float32)
            tangent = np.column_stack([t_unit, handed]).astype(np.float32)
            assert not (np.isnan(pos).any() or np.isnan(nrm).any() or np.isnan(tangent).any() or np.isnan(uv).any())
            out.append({"material": mat_name, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


def _encode_png(arr01: np.ndarray) -> bytes:
    u8 = np.clip(arr01 * 255.0 + 0.5, 0.0, 255.0).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(u8, mode="RGB").save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def _encode_jpg(arr01: np.ndarray, quality: int = 92) -> bytes:
    u8 = np.clip(arr01 * 255.0 + 0.5, 0.0, 255.0).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(u8, mode="RGB").save(buf, format="JPEG", quality=quality, optimize=True)
    return buf.getvalue()


def _pack_tile_sheet(tile_names: List[str], tile_lib: Dict[str, TileData], mat_name: str) -> Tuple[bytes, bytes, bytes, Dict[str, Tuple[str, int, int, int, int]]]:
    k = len(tile_names)
    cols = max(1, int(math.ceil(math.sqrt(k))))
    rows = max(1, int(math.ceil(k / float(cols))))
    w_px, h_px = cols * TILE_CELL, rows * TILE_CELL
    alb = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.75
    orm[..., 2] = 0.90 if mat_name == "mat_metallic" else 0.0
    nrm = np.dstack([np.full((h_px, w_px), 0.5, np.float32), np.full((h_px, w_px), 0.5, np.float32), np.ones((h_px, w_px), np.float32)])

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    ix = (np.arange(TILE_CELL) - TILE_GUTTER) % TILE_CORE
    iy = (np.arange(TILE_CELL) - TILE_GUTTER) % TILE_CORE
    for idx_t, tname in enumerate(tile_names):
        cx, cy = idx_t % cols, idx_t // cols
        x0, y0 = cx * TILE_CELL, cy * TILE_CELL
        td = tile_lib[tname]
        alb[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = td.alb[np.ix_(iy, ix)]
        orm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = td.orm[np.ix_(iy, ix)]
        nrm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = td.nrm[np.ix_(iy, ix)]
        uv_map[tname] = (mat_name, cx, cy, w_px, h_px)

    if mat_name == "mat_dielectric":
        assert float(orm[..., 2].max()) == 0.0
    else:
        assert float(orm[..., 2].min()) >= 0.855

    return _encode_jpg(alb, 92), _encode_png(orm), _encode_png(nrm), uv_map


def export_single_prop_glb(
    out_path: Path,
    prop_name: str,
    mesh_builder: PropMeshBuilder,
    sockets: List[SocketSpec],
    tile_lib: Dict[str, TileData],
) -> Tuple[int, int, np.ndarray, np.ndarray]:
    used_tiles = sorted(mesh_builder._pos.keys())
    diel_tiles = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_tiles = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    tex_packs: List[Tuple[str, bool, bytes, bytes, bytes]] = []
    if diel_tiles:
        ab, ob, nb, m_d = _pack_tile_sheet(diel_tiles, tile_lib, "mat_dielectric")
        uv_map.update(m_d)
        tex_packs.append(("mat_dielectric", False, ab, ob, nb))
    if met_tiles:
        ab, ob, nb, m_m = _pack_tile_sheet(met_tiles, tile_lib, "mat_metallic")
        uv_map.update(m_m)
        tex_packs.append(("mat_metallic", True, ab, ob, nb))

    prims = mesh_builder.compile_primitives(uv_map)
    return _write_glb_scene(
        out_path=out_path,
        scene_name=prop_name,
        root_entries=[("prop_with_sockets", prop_name, prims, sockets)],
        tex_packs=tex_packs,
    )


def export_packaging_kit_glb(
    out_path: Path,
    kit_items: List[Tuple[str, PropMeshBuilder]],
    tile_lib: Dict[str, TileData],
) -> Tuple[int, int, Dict[str, Tuple[int, np.ndarray, np.ndarray]]]:
    used_tiles_set = set()
    for _, mb in kit_items:
        used_tiles_set.update(mb._pos.keys())
    used_tiles = sorted(used_tiles_set)
    diel_tiles = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_tiles = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    tex_packs: List[Tuple[str, bool, bytes, bytes, bytes]] = []
    if diel_tiles:
        ab, ob, nb, m_d = _pack_tile_sheet(diel_tiles, tile_lib, "mat_dielectric")
        uv_map.update(m_d)
        tex_packs.append(("mat_dielectric", False, ab, ob, nb))
    if met_tiles:
        ab, ob, nb, m_m = _pack_tile_sheet(met_tiles, tile_lib, "mat_metallic")
        uv_map.update(m_m)
        tex_packs.append(("mat_metallic", True, ab, ob, nb))

    root_entries = []
    per_item_stats: Dict[str, Tuple[int, np.ndarray, np.ndarray]] = {}
    for item_name, mb in kit_items:
        prims = mb.compile_primitives(uv_map)
        all_p = np.vstack([p["pos"] for p in prims])
        tris = sum(len(p["idx"]) // 3 for p in prims)
        per_item_stats[item_name] = (tris, all_p.min(axis=0), all_p.max(axis=0))
        root_entries.append(("kit_root_node3d", item_name, prims, []))

    tot_tris, tot_bytes, _, _ = _write_glb_scene(
        out_path=out_path,
        scene_name="CulturalPackagingKit",
        root_entries=root_entries,
        tex_packs=tex_packs,
    )
    return tot_tris, tot_bytes, per_item_stats


def _write_glb_scene(
    out_path: Path,
    scene_name: str,
    root_entries: List[Tuple[str, str, List[Dict[str, Any]], List[SocketSpec]]],
    tex_packs: List[Tuple[str, bool, bytes, bytes, bytes]],
) -> Tuple[int, int, np.ndarray, np.ndarray]:
    bin_chunks: List[bytes] = []
    buffer_views: List[Dict[str, Any]] = []
    accessors: List[Dict[str, Any]] = []
    byte_offset = 0

    def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        bv_idx = len(buffer_views)
        entry: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
        if target is not None:
            entry["target"] = target
        buffer_views.append(entry)
        bin_chunks.append(raw + (b"\x00" * pad))
        byte_offset += len(raw) + pad
        return bv_idx

    def _append_acc(arr: np.ndarray, comp_type: int, acc_type: str, target: Optional[int], with_minmax: bool = False) -> int:
        bv = _append_bv(arr.tobytes(), target=target)
        acc: Dict[str, Any] = {
            "bufferView": bv,
            "byteOffset": 0,
            "componentType": comp_type,
            "count": int(len(arr)),
            "type": acc_type,
        }
        if with_minmax:
            acc["min"] = [float(x) for x in arr.min(axis=0)]
            acc["max"] = [float(x) for x in arr.max(axis=0)]
        idx_a = len(accessors)
        accessors.append(acc)
        return idx_a

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    materials: List[Dict[str, Any]] = []
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]

    for mat_name, is_metal, alb_b, orm_b, nrm_b in tex_packs:
        tb = len(textures)
        for sfx, raw_b, mime in (("albedo", alb_b, "image/jpeg"), ("orm", orm_b, "image/png"), ("normal", nrm_b, "image/png")):
            bv_i = _append_bv(raw_b, None)
            img_i = len(images)
            images.append({"name": f"{mat_name}_{sfx}", "bufferView": bv_i, "mimeType": mime})
            textures.append({"sampler": 0, "source": img_i})
        materials.append({
            "name": mat_name,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tb + 0},
                "metallicFactor": 1.0 if is_metal else 0.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tb + 1},
            },
            "normalTexture": {"index": tb + 2, "scale": 1.0},
            "occlusionTexture": {"index": tb + 1, "strength": 0.85},
            "doubleSided": False,
        })
    mat_idx_map = {m["name"]: i for i, m in enumerate(materials)}

    meshes: List[Dict[str, Any]] = []
    nodes: List[Dict[str, Any]] = []
    scene_root_indices: List[int] = []
    total_tris = 0
    all_pts_list: List[np.ndarray] = []

    def _emit_mesh(mesh_name: str, prims: List[Dict[str, Any]]) -> int:
        nonlocal total_tris
        g_prims = []
        for p in prims:
            pos: np.ndarray = p["pos"]
            idx: np.ndarray = p["idx"]
            all_pts_list.append(pos)
            a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(p["nrm"], 5126, "VEC3", 34962)
            a_tan = _append_acc(p["tan"], 5126, "VEC4", 34962)
            a_uv = _append_acc(p["uv"], 5126, "VEC2", 34962)
            a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
            total_tris += len(idx) // 3
            g_prims.append({
                "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                "indices": a_idx,
                "material": mat_idx_map[str(p["material"])],
                "mode": 4,
            })
        m_i = len(meshes)
        meshes.append({"name": mesh_name, "primitives": g_prims})
        return m_i

    for mode, rname, prims, sockets in root_entries:
        if mode == "prop_with_sockets":
            # Emit Visual MeshInstance3D + Socket_* Node3Ds directly in scenes[0].nodes so
            # Godot's GLTFDocument.generate_scene() creates root Node3D '<rname>' with direct children:
            #   Visual, Socket_Emblem_Front, Socket_Seal_Top, Socket_Flourish_Tie!
            m_idx = _emit_mesh(f"{rname}Mesh", prims)
            vis_node_i = len(nodes)
            nodes.append({"name": "Visual", "translation": [0.0, 0.0, 0.0], "mesh": m_idx})
            scene_root_indices.append(vis_node_i)
            for sk in sockets:
                sk_i = len(nodes)
                quat = _socket_quat_from_normal(sk.normal, sk.up_hint)
                nodes.append({
                    "name": sk.name,
                    "translation": [round(float(sk.pos[0]), 5), round(float(sk.pos[1]), 5), round(float(sk.pos[2]), 5)],
                    "rotation": quat,
                })
                scene_root_indices.append(sk_i)
        else:
            # Cultural packaging kit: 36 named root Node3Ds at (0, 0, 0) with child MeshInstance3D
            m_idx = _emit_mesh(f"{rname}Mesh", prims)
            mesh_child_i = len(nodes)
            nodes.append({"name": f"{rname}_Visual", "translation": [0.0, 0.0, 0.0], "mesh": m_idx})
            root_i = len(nodes)
            nodes.append({"name": rname, "translation": [0.0, 0.0, 0.0], "children": [mesh_child_i]})
            scene_root_indices.append(root_i)

    gltf_dict = {
        "asset": {"version": "2.0", "generator": "Krator build_modular_trade_cargo_props.py"},
        "scene": 0,
        "scenes": [{"name": scene_name, "nodes": scene_root_indices}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials,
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

    pts_cat = np.vstack(all_pts_list)
    return total_tris, total_len, pts_cat.min(axis=0), pts_cat.max(axis=0)


# ==============================================================================
# 4. SWAPPABLE PAN-CULTURAL PACKAGING & EMBLEM KIT (12 CULTURES x 3 = 36 ROOTS)
#    Every piece is 40..180 tris, centered around (0, 0, 0) in XY, backplane near
#    z = -0.001 m, and sculpted front relief projecting along +Z outward normal!
# ==============================================================================

CULTURE_IDS: List[str] = [
    "jimjam",
    "xanadu",
    "oidong",
    "izani",
    "ardent",
    "iron_republic",
    "dasri",
    "lizardmen",
    "dalab",
    "fellgangs",
    "kimr",
    "sasquatch",
    "guari",
    "hill_talei",
    "resinmongers",
    "yuni",
    "geomancers",
    "qiblai",
    "compass_hills",
    "coyote",
    "eastabyss",
    "tabisti",
    "reedlake",
    "two_horns",
    "beast_riders",
    "painted_men",
    "korona",
    "silkhead",
]


def build_cultural_packaging_kit() -> List[Tuple[str, PropMeshBuilder]]:
    items: List[Tuple[str, PropMeshBuilder]] = []

    # --- 1. JIMJAM ---
    # Emblem_jimjam: Crimson wax Three-Wheels lotus medallion
    m = PropMeshBuilder("Emblem_jimjam")
    lotus_pts = [((0.062 if i % 2 == 0 else 0.052) * math.cos(i * TAU / 16.0), (0.062 if i % 2 == 0 else 0.052) * math.sin(i * TAU / 16.0)) for i in range(16)]
    m.add_polygon_extrusion("cult_jimjam_wax", lotus_pts, -0.001, 0.013, bevel=0.003)
    for k in range(3):
        a = 0.5 * math.pi + k * TAU / 3.0
        m.add_cylinder("cult_jimjam_wax", 0.017, 0.014, 0.007, n_seg=8, axis="z", center=(0.020 * math.cos(a), 0.020 * math.sin(a), 0.015))
    items.append(("Emblem_jimjam", m))

    # Seal_jimjam: Gilt-brass palm-folio tag + crimson wax stud
    m = PropMeshBuilder("Seal_jimjam")
    folio_pts = [(-0.050, -0.020), (0.050, -0.020), (0.056, 0.0), (0.050, 0.020), (-0.050, 0.020), (-0.056, 0.0)]
    m.add_polygon_extrusion("brass_machined", folio_pts, -0.001, 0.007, bevel=0.002)
    m.add_cylinder("cult_jimjam_wax", 0.013, 0.011, 0.008, n_seg=10, axis="z", center=(-0.024, 0.0, 0.010))
    m.add_torus("cult_jimjam_cord", 0.011, 0.003, n_maj=8, n_min=4, axis="z", offset=(0.038, 0.0, 0.009))
    items.append(("Seal_jimjam", m))

    # Flourish_jimjam: Saffron-madder cord tassel
    m = PropMeshBuilder("Flourish_jimjam")
    m.add_ellipsoid("cult_jimjam_cord", (0.020, 0.018, 0.014), center=(0.0, 0.036, 0.012), n_seg=8, n_rings=5)
    for sx in (-1.0, 1.0):
        m.add_tube("cult_jimjam_cord", (0.0, 0.036, 0.012), (sx * 0.024, 0.004, 0.014), 0.006, 0.005, n_seg=6)
        m.add_cylinder("cloth_madder", 0.007, 0.009, 0.014, n_seg=7, center=(sx * 0.025, -0.004, 0.015))
        m.add_cylinder("cloth_saffron", 0.016, 0.008, 0.048, n_seg=8, center=(sx * 0.027, -0.034, 0.015))
    items.append(("Flourish_jimjam", m))

    # --- 2. XANADU ---
    # Emblem_xanadu: Gilt-lacquer octagonal Prismarchy plaque
    m = PropMeshBuilder("Emblem_xanadu")
    oct_p = [(0.062 * math.cos(k * TAU / 8 + math.pi / 8), 0.062 * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
    oct_in = [(0.050 * math.cos(k * TAU / 8 + math.pi / 8), 0.050 * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
    m.add_polygon_extrusion("brass_machined", oct_p, -0.001, 0.009, bevel=0.002)
    m.add_polygon_extrusion("cult_xanadu_lacquer", oct_in, 0.006, 0.015, bevel=0.002)
    m.add_cylinder("brass_machined", 0.016, 0.010, 0.007, n_seg=8, axis="z", smooth=False, center=(0.0, 0.0, 0.017))
    items.append(("Emblem_xanadu", m))

    # Seal_xanadu: Celadon-jade square chop seal
    m = PropMeshBuilder("Seal_xanadu")
    m.add_trapezoid_prism("cult_xanadu_jade", (0.072, 0.014), (0.064, 0.014), 0.072, center=(0.0, 0.0, 0.007), rot=_rot_x(0.5 * math.pi))
    m.add_box("cult_xanadu_lacquer", (0.052, 0.052, 0.004), center=(0.0, 0.0, 0.015))
    m.add_torus("cult_xanadu_jade", 0.016, 0.005, n_maj=10, n_min=4, axis="x", arc0=-0.2, arc1=math.pi + 0.2, offset=(0.0, 0.0, 0.016))
    items.append(("Seal_xanadu", m))

    # Flourish_xanadu: Crimson-viridian silk pan-chang knot
    m = PropMeshBuilder("Flourish_xanadu")
    diam = [(0.0, 0.042), (0.032, 0.012), (0.0, -0.018), (-0.032, 0.012)]
    m.add_polygon_extrusion("cloth_madder", diam, 0.001, 0.015, bevel=0.003)
    for sx, sy in ((-1.0, 1.0), (1.0, 1.0), (-1.0, -1.0), (1.0, -1.0)):
        m.add_torus("cult_xanadu_viridian", 0.013, 0.004, n_maj=7, n_min=4, axis="z", offset=(sx * 0.025, 0.012 + sy * 0.022, 0.010))
    for sx in (-0.014, 0.014):
        m.add_tube("cult_xanadu_viridian" if sx > 0 else "cloth_madder", (sx * 0.5, -0.015, 0.010), (sx * 1.3, -0.062, 0.013), 0.005, 0.003, n_seg=6)
    items.append(("Flourish_xanadu", m))

    # --- 3. OIDONG ---
    # Emblem_oidong: Hammered brass Endless-Knot dharma plaque
    m = PropMeshBuilder("Emblem_oidong")
    cusp_pts = [(-0.048, -0.056), (0.0, -0.064), (0.048, -0.056), (0.056, 0.0), (0.048, 0.056), (0.0, 0.064), (-0.048, 0.056), (-0.056, 0.0)]
    m.add_polygon_extrusion("cult_oidong_brass", cusp_pts, -0.001, 0.013, bevel=0.003)
    for rx, ry in ((-0.018, 0.0), (0.018, 0.0), (0.0, -0.022), (0.0, 0.022)):
        m.add_box("brass_machined", (0.026, 0.026, 0.006), center=(rx, ry, 0.015), rot=_rot_z(0.25 * math.pi))
    items.append(("Emblem_oidong", m))

    # Seal_oidong: Stamped lead chronomonk two-lobe bulla
    m = PropMeshBuilder("Seal_oidong")
    m.add_cylinder("lead_stamped", 0.036, 0.032, 0.012, n_seg=12, axis="z", center=(0.0, -0.006, 0.006))
    m.add_cylinder("lead_stamped", 0.020, 0.018, 0.011, n_seg=10, axis="z", center=(0.0, 0.030, 0.006))
    m.add_gear_wheel("cult_oidong_brass", 0.018, 0.024, 0.005, n_teeth=8, center=(0.0, -0.006, 0.013))
    items.append(("Seal_oidong", m))

    # Flourish_oidong: Braided yak-hair & 3 fluttering prayer-rag strips
    m = PropMeshBuilder("Flourish_oidong")
    m.add_cylinder("cult_oidong_yakhair", 0.010, 0.010, 0.088, n_seg=8, axis="x", center=(0.0, 0.036, 0.010))
    m.add_ellipsoid("cult_oidong_yakhair", (0.018, 0.015, 0.014), center=(0.0, 0.036, 0.014), n_seg=8, n_rings=4)
    for ix, (xp, tl, ang) in enumerate(((-0.024, "cloth_saffron", -0.14), (0.0, "cloth_indigo", 0.04), (0.024, "cloth_madder", 0.15))):
        m.add_box(tl, (0.019, 0.072, 0.005), center=(xp, -0.006 - 0.004 * ix, 0.013), rot=_rot_z(ang))
    items.append(("Flourish_oidong", m))

    # --- 4. IZANI ---
    # Emblem_izani: Warm vermilion-and-gilt legionary eagle tabula ansata plaque
    m = PropMeshBuilder("Emblem_izani")
    m.add_box("brass_machined", (0.106, 0.072, 0.010), center=(0.0, 0.0, 0.004))
    m.add_box("cult_izani_vermilion", (0.092, 0.058, 0.006), center=(0.0, 0.0, 0.010))
    for sx in (-1.0, 1.0):
        ans_pts = [(sx * 0.050, -0.018), (sx * 0.074, -0.030), (sx * 0.074, 0.030), (sx * 0.050, 0.018)]
        if sx < 0:
            ans_pts = ans_pts[::-1]
        m.add_polygon_extrusion("brass_machined", ans_pts, -0.001, 0.009)
        m.add_box("brass_machined", (0.036, 0.014, 0.006), center=(sx * 0.022, 0.006, 0.015), rot=_rot_z(sx * 0.28))
    m.add_cylinder("brass_machined", 0.010, 0.007, 0.036, n_seg=8, center=(0.0, 0.0, 0.015))
    items.append(("Emblem_izani", m))

    # Seal_izani: Stamped lead bulla on twisted linen cord
    m = PropMeshBuilder("Seal_izani")
    m.add_cylinder("lead_stamped", 0.040, 0.036, 0.014, n_seg=14, axis="z", center=(0.0, 0.0, 0.007))
    m.add_annulus("brass_machined", 0.024, 0.033, 0.012, 0.016, n_seg=12, axis="z")
    m.add_cylinder("hemp_rope", 0.005, 0.005, 0.096, n_seg=6, center=(0.0, 0.0, 0.006))
    items.append(("Seal_izani", m))

    # Flourish_izani: Imperial terracotta-red sash tie
    m = PropMeshBuilder("Flourish_izani")
    m.add_box("cult_izani_sash", (0.030, 0.024, 0.018), center=(0.0, 0.028, 0.012))
    for sx in (-1.0, 1.0):
        m.add_trapezoid_prism("cult_izani_sash", (0.018, 0.012), (0.034, 0.014), 0.036, center=(sx * 0.030, 0.030, 0.011), rot=_rot_z(-sx * 0.45 * math.pi))
        tail = [(sx * 0.006, 0.020), (sx * 0.028, 0.020), (sx * 0.038, -0.056), (sx * 0.014, -0.046)]
        if sx < 0:
            tail = tail[::-1]
        m.add_polygon_extrusion("cult_izani_sash", tail, 0.003, 0.011)
    items.append(("Flourish_izani", m))

    # --- 5. ARDENT ---
    # Emblem_ardent: Cast-bronze Urnes knotwork clan disc
    m = PropMeshBuilder("Emblem_ardent")
    m.add_cylinder("cult_ardent_bronze", 0.062, 0.057, 0.012, n_seg=16, axis="z", center=(0.0, 0.0, 0.005))
    m.add_ellipsoid("cast_bronze", (0.022, 0.022, 0.010), center=(0.0, 0.0, 0.013), n_seg=10, n_rings=5)
    for k in range(4):
        a = (k + 0.5) * TAU / 4.0
        m.add_cylinder("cast_bronze", 0.006, 0.004, 0.006, n_seg=6, axis="z", center=(0.044 * math.cos(a), 0.044 * math.sin(a), 0.013))
    items.append(("Emblem_ardent", m))

    # Seal_ardent: Stamped octagonal excise bung-seal
    m = PropMeshBuilder("Seal_ardent")
    bung_oct = [(0.042 * math.cos(k * TAU / 8), 0.042 * math.sin(k * TAU / 8)) for k in range(8)]
    m.add_polygon_extrusion("tin_pewter", bung_oct, -0.001, 0.011, bevel=0.003)
    m.add_cylinder("cult_ardent_bronze", 0.024, 0.022, 0.005, n_seg=10, axis="z", center=(0.0, 0.0, 0.013))
    m.add_torus("copper_hammered", 0.014, 0.003, n_maj=8, n_min=4, axis="z", offset=(0.036, 0.0, 0.006))
    items.append(("Seal_ardent", m))

    # Flourish_ardent: Falu-red & pine check wool ribbon rosette
    m = PropMeshBuilder("Flourish_ardent")
    ros_pts = [((0.036 if i % 2 == 0 else 0.027) * math.cos(i * TAU / 12), 0.024 + (0.036 if i % 2 == 0 else 0.027) * math.sin(i * TAU / 12)) for i in range(12)]
    m.add_polygon_extrusion("cult_ardent_plaid", ros_pts, 0.002, 0.014, bevel=0.002)
    m.add_cylinder("cast_bronze", 0.011, 0.009, 0.006, n_seg=8, axis="z", center=(0.0, 0.024, 0.016))
    for sx in (-1.0, 1.0):
        m.add_box("cult_ardent_plaid", (0.022, 0.068, 0.006), center=(sx * 0.018, -0.020, 0.007), rot=_rot_z(sx * 0.20))
    items.append(("Flourish_ardent", m))

    # --- 6. IRON REPUBLIC ---
    # Emblem_iron_republic: Prussian-slate & machined brass gear-triskelion inspection plate
    m = PropMeshBuilder("Emblem_iron_republic")
    ch_rect = [(-0.056, -0.040), (0.048, -0.040), (0.056, -0.032), (0.056, 0.032), (0.048, 0.040), (-0.048, 0.040), (-0.056, 0.032), (-0.056, -0.032)]
    m.add_polygon_extrusion("cult_iron_slate", ch_rect, -0.001, 0.009, bevel=0.002)
    for k in range(3):
        a = 0.5 * math.pi + k * TAU / 3.0
        m.add_gear_wheel("brass_machined", 0.013, 0.018, 0.006, n_teeth=7, center=(0.017 * math.cos(a), 0.017 * math.sin(a), 0.012))
    items.append(("Emblem_iron_republic", m))

    # Seal_iron_republic: Leaded wire meter seal
    m = PropMeshBuilder("Seal_iron_republic")
    m.add_cylinder("lead_stamped", 0.028, 0.025, 0.013, n_seg=8, axis="z", smooth=False, center=(0.0, -0.010, 0.006))
    m.add_torus("bright_steel", 0.022, 0.0035, n_maj=12, n_min=4, axis="z", offset=(0.0, 0.016, 0.006))
    m.add_cylinder("brass_machined", 0.012, 0.012, 0.005, n_seg=8, axis="z", center=(0.0, -0.010, 0.014))
    items.append(("Seal_iron_republic", m))

    # Flourish_iron_republic: Oiled leather buckle strap
    m = PropMeshBuilder("Flourish_iron_republic")
    m.add_box("cult_iron_leather", (0.028, 0.118, 0.008), center=(0.0, 0.0, 0.005))
    m.add_box("cult_iron_leather", (0.088, 0.022, 0.007), center=(0.0, 0.020, 0.006))
    # Squared brass roller buckle frame + tongue
    for bx, by, sx, sy in ((0.0, 0.038, 0.040, 0.006), (0.0, 0.002, 0.040, 0.006), (-0.018, 0.020, 0.006, 0.040), (0.018, 0.020, 0.006, 0.040)):
        m.add_box("brass_machined", (sx, sy, 0.009), center=(bx, by, 0.012))
    m.add_box("bright_steel", (0.005, 0.024, 0.006), center=(0.0, 0.016, 0.015), rot=_rot_x(0.18))
    items.append(("Flourish_iron_republic", m))

    # --- 7. DASRI ---
    # Emblem_dasri: Carved halite-and-gypsum stepped geometric lozenge plaque
    m = PropMeshBuilder("Emblem_dasri")
    step_loz = [
        (0.0, 0.064), (0.024, 0.042), (0.044, 0.042), (0.044, 0.022), (0.064, 0.0),
        (0.044, -0.022), (0.044, -0.042), (0.024, -0.042), (0.0, -0.064),
        (-0.024, -0.042), (-0.044, -0.042), (-0.044, -0.022), (-0.064, 0.0),
        (-0.044, 0.022), (-0.044, 0.042), (-0.024, 0.042),
    ]
    m.add_polygon_extrusion("cult_dasri_gypsum", step_loz, -0.001, 0.013, bevel=0.003)
    m.add_box("halite_pink", (0.038, 0.038, 0.007), center=(0.0, 0.0, 0.015), rot=_rot_z(0.25 * math.pi))
    items.append(("Emblem_dasri", m))

    # Seal_dasri: Split-horn tally pair bound side-by-side
    m = PropMeshBuilder("Seal_dasri")
    for sx in (-1.0, 1.0):
        pts_h = [(sx * (0.011 + 0.006 * t), -0.044 + 0.088 * t, 0.008 + 0.004 * math.sin(math.pi * t)) for t in (0.0, 0.33, 0.67, 1.0)]
        m.add_polyline_tube("cult_dasri_horn", pts_h, radius=0.010, n_seg=7, taper_end=0.65)
    m.add_cylinder("hemp_rope", 0.024, 0.024, 0.016, n_seg=10, center=(0.0, -0.012, 0.009), scale_xz=(1.0, 0.58))
    items.append(("Seal_dasri", m))

    # Flourish_dasri: Indigo ikat band + twin desert wool pom-tassels
    m = PropMeshBuilder("Flourish_dasri")
    m.add_box("cult_dasri_ikat", (0.072, 0.026, 0.010), center=(0.0, 0.030, 0.007))
    for sx in (-1.0, 1.0):
        m.add_box("cult_dasri_ikat", (0.020, 0.048, 0.007), center=(sx * 0.018, 0.002, 0.008), rot=_rot_z(sx * 0.14))
        m.add_ellipsoid("cloth_indigo", (0.014, 0.014, 0.012), center=(sx * 0.022, -0.028, 0.010), n_seg=8, n_rings=4)
        m.add_cylinder("cotton_flour", 0.013, 0.007, 0.026, n_seg=7, center=(sx * 0.024, -0.046, 0.010))
    items.append(("Flourish_dasri", m))

    # --- 8. LIZARDMEN (STRICT: ZERO CLOTH, ZERO IRON!) ---
    # Emblem_lizardmen: Verdigris Shang taotie cast-bronze mask plaque
    m = PropMeshBuilder("Emblem_lizardmen")
    tao_pts = [
        (-0.046, -0.044), (0.0, -0.052), (0.046, -0.044), (0.062, -0.006),
        (0.068, 0.046), (0.032, 0.054), (0.0, 0.034), (-0.032, 0.054), (-0.068, 0.046), (-0.062, -0.006),
    ]
    m.add_polygon_extrusion("cult_liz_taotie", tao_pts, -0.001, 0.013, bevel=0.003)
    for sx in (-1.0, 1.0):
        m.add_cylinder("cast_bronze", 0.011, 0.008, 0.009, n_seg=8, axis="z", center=(sx * 0.026, 0.004, 0.016))
    m.add_box("cast_bronze", (0.010, 0.068, 0.008), center=(0.0, -0.004, 0.015))
    items.append(("Emblem_lizardmen", m))

    # Seal_lizardmen: Incised oracle-bone scapula tally + bronze split-ring
    m = PropMeshBuilder("Seal_lizardmen")
    bone_pts = [(-0.024, 0.048), (0.024, 0.048), (0.040, -0.014), (0.032, -0.048), (-0.032, -0.048), (-0.040, -0.014)]
    m.add_polygon_extrusion("cult_liz_bone", bone_pts, -0.001, 0.009, bevel=0.002)
    m.add_torus("verdigris_bronze", 0.013, 0.0035, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.040, 0.009))
    items.append(("Seal_lizardmen", m))

    # Flourish_lizardmen: Oxblood-lacquered split-reed & iridescent chitin scute lashing (zero cloth, zero iron!)
    m = PropMeshBuilder("Flourish_lizardmen")
    for ang in (-0.42, 0.42):
        m.add_box("cult_liz_oxblood_reed", (0.096, 0.015, 0.008), center=(0.0, 0.018, 0.007), rot=_rot_z(ang))
    for iy, yv in enumerate((0.030, 0.004, -0.022)):
        sc_w = 0.042 - 0.006 * iy
        m.add_trapezoid_prism("cult_liz_chitin", (sc_w, 0.010), (sc_w * 0.72, 0.008), 0.022, center=(0.0, yv, 0.014), rot=_rot_x(0.18))
    for sx in (-1.0, 1.0):
        m.add_tube("cult_liz_oxblood_reed", (sx * 0.012, -0.010, 0.008), (sx * 0.028, -0.056, 0.010), 0.005, 0.0025, n_seg=6)
    items.append(("Flourish_lizardmen", m))

    # --- 9. DALAB ---
    # Emblem_dalab: Andesite & hammered copper stepped-fret Eye of Dalab solar plaque
    m = PropMeshBuilder("Emblem_dalab")
    chakana = [
        (-0.022, 0.060), (0.022, 0.060), (0.022, 0.040), (0.040, 0.040), (0.040, 0.022), (0.060, 0.022),
        (0.060, -0.022), (0.040, -0.022), (0.040, -0.040), (0.022, -0.040), (0.022, -0.060), (-0.022, -0.060),
        (-0.022, -0.040), (-0.040, -0.040), (-0.040, -0.022), (-0.060, -0.022), (-0.060, 0.022),
        (-0.040, 0.022), (-0.040, 0.040), (-0.022, 0.040),
    ]
    m.add_polygon_extrusion("cult_dalab_andesite", chakana, -0.001, 0.011, bevel=0.002)
    eye_pts = [(0.0, 0.028), (0.040, 0.0), (0.0, -0.028), (-0.040, 0.0)]
    m.add_polygon_extrusion("cult_dalab_copper", eye_pts, 0.009, 0.017, bevel=0.002)
    m.add_cylinder("copper_hammered", 0.012, 0.010, 0.005, n_seg=10, axis="z", center=(0.0, 0.0, 0.019))
    items.append(("Emblem_dalab", m))

    # Seal_dalab: Duplicate clay tariff tablet with stepped audit break-line
    m = PropMeshBuilder("Seal_dalab")
    m.add_trapezoid_prism("cult_dalab_clay", (0.038, 0.013), (0.034, 0.011), 0.068, center=(-0.021, 0.0, 0.006), rot=_rot_z(0.04))
    m.add_trapezoid_prism("cult_dalab_clay", (0.038, 0.013), (0.034, 0.011), 0.068, center=(+0.021, 0.0, 0.006), rot=_rot_z(-0.04))
    m.add_box("copper_hammered", (0.068, 0.010, 0.015), center=(0.0, 0.014, 0.007))
    items.append(("Seal_dalab", m))

    # Flourish_dalab: Striped Tiwanaku khipu cord
    m = PropMeshBuilder("Flourish_dalab")
    m.add_cylinder("cult_dalab_cord", 0.009, 0.009, 0.092, n_seg=8, axis="x", center=(0.0, 0.036, 0.010))
    for xp, ln in ((-0.028, 0.072), (0.0, 0.088), (0.028, 0.076)):
        m.add_cylinder("cult_dalab_cord", 0.0055, 0.004, ln, n_seg=6, center=(xp, 0.036 - 0.5 * ln, 0.011))
        m.add_ellipsoid("cult_dalab_cord", (0.009, 0.007, 0.008), center=(xp, 0.012 - 0.15 * ln, 0.012), n_seg=6, n_rings=4)
    items.append(("Flourish_dalab", m))

    # --- 10. FELLGANGS ---
    # Emblem_fellgangs: Cut yellow/red pre-breach highway-sign diamond badge
    m = PropMeshBuilder("Emblem_fellgangs")
    sign_pts = [(0.0, 0.064), (0.058, 0.006), (0.044, -0.024), (0.0, -0.062), (-0.062, 0.0)]
    m.add_polygon_extrusion("cult_fell_sign", sign_pts, -0.001, 0.008, bevel=0.0015)
    for rx, ry in ((0.0, 0.046), (0.042, 0.0), (0.0, -0.044), (-0.044, 0.0)):
        m.add_cylinder("oiled_iron", 0.0055, 0.0045, 0.006, n_seg=6, axis="z", smooth=False, center=(rx, ry, 0.010))
    items.append(("Emblem_fellgangs", m))

    # Seal_fellgangs: Boatmurder BF-01 hexagonal red-primer hull-rivet token
    m = PropMeshBuilder("Seal_fellgangs")
    hex_p = [(0.042 * math.cos(k * TAU / 6), 0.042 * math.sin(k * TAU / 6)) for k in range(6)]
    m.add_polygon_extrusion("cult_fell_primer", hex_p, -0.001, 0.011, bevel=0.002)
    m.add_ellipsoid("oiled_iron", (0.020, 0.020, 0.011), center=(0.0, 0.0, 0.012), n_seg=10, n_rings=5)
    items.append(("Seal_fellgangs", m))

    # Flourish_fellgangs: Spliced 3-strand Blakhed hawser knot
    m = PropMeshBuilder("Flourish_fellgangs")
    m.add_torus("cult_fell_hawser", 0.022, 0.009, n_maj=10, n_min=5, axis="z", offset=(0.0, 0.024, 0.012))
    m.add_cylinder("birch_tar_pitch", 0.015, 0.015, 0.018, n_seg=8, center=(0.0, -0.002, 0.012))
    for sx in (-1.0, 1.0):
        m.add_tube("cult_fell_hawser", (sx * 0.008, -0.008, 0.012), (sx * 0.026, -0.056, 0.014), 0.008, 0.011, n_seg=7)
    items.append(("Flourish_fellgangs", m))

    # --- 11. KIMR (STRICT 0.00 METALNESS ACROSS ALL PIXELS!) ---
    # Emblem_kimr: Incised mammoth-ivory water-terrace plaque
    m = PropMeshBuilder("Emblem_kimr")
    iv_oval = [(0.062 * math.cos(k * TAU / 14), 0.048 * math.sin(k * TAU / 14)) for k in range(14)]
    m.add_polygon_extrusion("cult_kimr_ivory", iv_oval, -0.001, 0.012, bevel=0.003)
    for sx in (-0.044, 0.044):
        m.add_cylinder("cult_kimr_rawhide", 0.005, 0.005, 0.008, n_seg=6, axis="z", center=(sx, 0.0, 0.014))
    items.append(("Emblem_kimr", m))

    # Seal_kimr: Pierced Mimbres kill-hole sherd & turquoise bead (strict 0.00 metalness!)
    m = PropMeshBuilder("Seal_kimr")
    sherd_pts = [((0.044 if k % 2 == 0 else 0.039) * math.cos(k * TAU / 10 + 0.2), (0.044 if k % 2 == 0 else 0.039) * math.sin(k * TAU / 10 + 0.2)) for k in range(10)]
    m.add_polygon_extrusion("cult_kimr_mimbres", sherd_pts, -0.001, 0.009, bevel=0.002)
    m.add_ellipsoid("cult_kimr_turquoise", (0.012, 0.012, 0.009), center=(0.0, 0.0, 0.012), n_seg=8, n_rings=5)
    m.add_torus("cult_kimr_rawhide", 0.015, 0.0035, n_maj=8, n_min=4, axis="z", offset=(0.0, 0.0, 0.011))
    items.append(("Seal_kimr", m))

    # Flourish_kimr: Red-ochre rawhide thong & mammoth-bone toggle (strict 0.00 metalness!)
    m = PropMeshBuilder("Flourish_kimr")
    m.add_cylinder("cult_kimr_bone", 0.007, 0.005, 0.078, n_seg=8, axis="x", center=(0.0, 0.030, 0.013), rot=_rot_z(0.12))
    m.add_torus("cult_kimr_rawhide", 0.014, 0.005, n_maj=8, n_min=4, axis="z", offset=(0.0, 0.030, 0.010))
    for sx in (-1.0, 1.0):
        m.add_box("cult_kimr_rawhide", (0.012, 0.066, 0.005), center=(sx * 0.014, -0.014, 0.009), rot=_rot_z(sx * 0.18))
    items.append(("Flourish_kimr", m))

    # --- 12. SASQUATCH ---
    # Emblem_sasquatch: Carved larch-wood & inlaid white truce-quartz Silent-Moot clapper badge
    m = PropMeshBuilder("Emblem_sasquatch")
    clap_l = [(-0.004, 0.058), (-0.046, 0.038), (-0.054, -0.022), (-0.022, -0.058), (-0.004, -0.054)]
    clap_r = [(+0.004, -0.054), (+0.022, -0.058), (+0.054, -0.022), (+0.046, 0.038), (+0.004, 0.058)]
    m.add_polygon_extrusion("cult_sas_larch", clap_l, -0.001, 0.012, bevel=0.002)
    m.add_polygon_extrusion("cult_sas_larch", clap_r, -0.001, 0.012, bevel=0.002)
    q_pts = [(0.0, 0.030), (0.018, 0.0), (0.0, -0.030), (-0.018, 0.0)]
    m.add_polygon_extrusion("cult_sas_quartz", q_pts, 0.008, 0.019, bevel=0.004)
    items.append(("Emblem_sasquatch", m))

    # Seal_sasquatch: Amber-nodule & forked antler tine tally
    m = PropMeshBuilder("Seal_sasquatch")
    m.add_tube("cult_sas_antler", (-0.038, -0.032, 0.007), (0.016, 0.014, 0.008), 0.011, 0.008, n_seg=7)
    m.add_tube("cult_sas_antler", (0.002, 0.002, 0.008), (0.038, 0.036, 0.007), 0.008, 0.004, n_seg=6)
    m.add_tube("cult_sas_antler", (0.006, 0.004, 0.008), (0.042, -0.014, 0.007), 0.007, 0.0035, n_seg=6)
    m.add_ellipsoid("amber_nodule", (0.015, 0.012, 0.010), center=(-0.006, -0.004, 0.013), n_seg=8, n_rings=5)
    items.append(("Seal_sasquatch", m))

    # Flourish_sasquatch: Pitch-sealed birch-bark & wallhemp wrap
    m = PropMeshBuilder("Flourish_sasquatch")
    m.add_cylinder("birch_bark_pale", 0.022, 0.020, 0.082, n_seg=10, axis="x", center=(0.0, 0.018, 0.012), scale_xz=(0.55, 1.0))
    m.add_box("birch_tar_pitch", (0.084, 0.009, 0.006), center=(0.0, 0.018, 0.024))
    for xp in (-0.024, 0.024):
        m.add_torus("hemp_rope", 0.018, 0.004, n_maj=8, n_min=4, axis="x", scale_xz=(0.65, 1.05), offset=(xp, 0.018, 0.012))
        m.add_tube("hemp_rope", (xp, 0.004, 0.012), (xp * 1.15, -0.048, 0.012), 0.0045, 0.003, n_seg=5)
    items.append(("Flourish_sasquatch", m))

    # --- 13. GUARI ---
    # Emblem_guari: Hammered copper & white-lime fanged owl-warrior plaque
    m = PropMeshBuilder("Emblem_guari")
    owl_shield = [
        (-0.042, 0.056), (0.0, 0.046), (0.042, 0.056), (0.058, 0.024),
        (0.050, -0.032), (0.026, -0.056), (-0.026, -0.056), (-0.050, -0.032), (-0.058, 0.024),
    ]
    m.add_polygon_extrusion("cult_guari_owl", owl_shield, -0.001, 0.012, bevel=0.0025)
    for sx in (-0.022, 0.022):
        m.add_cylinder("cult_guari_owl", 0.014, 0.011, 0.008, n_seg=8, axis="z", center=(sx, 0.012, 0.014))
        m.add_box("cult_dasri_gypsum", (0.007, 0.018, 0.006), center=(sx * 0.65, -0.028, 0.014))
    items.append(("Emblem_guari", m))

    # Seal_guari: Dyed Qori knotted-cord khipu tally
    m = PropMeshBuilder("Seal_guari")
    m.add_cylinder("hardwood_dark", 0.006, 0.006, 0.086, n_seg=7, axis="x", center=(0.0, 0.026, 0.008))
    for i, kx in enumerate((-0.030, -0.015, 0.0, 0.015, 0.030)):
        pend_len = 0.058 + (i % 2) * 0.012
        m.add_tube("cult_guari_khipu", (kx, 0.026, 0.008), (kx * 1.08, 0.026 - pend_len, 0.009), 0.0042, 0.0032, n_seg=5)
        m.add_ellipsoid("cult_guari_khipu", (0.0065, 0.0055, 0.0055), center=(kx * 1.03, 0.004 - (i % 3) * 0.011, 0.010), n_seg=6, n_rings=4)
    items.append(("Seal_guari", m))

    # Flourish_guari: Cochineal-crimson alpaca wool tuft & braided Qori cord tie
    m = PropMeshBuilder("Flourish_guari")
    m.add_torus("cult_guari_khipu", 0.016, 0.0055, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.020, 0.010))
    m.add_ellipsoid("cult_guari_cochineal", (0.024, 0.022, 0.018), center=(0.0, 0.002, 0.015), n_seg=9, n_rings=5)
    for sx in (-0.014, 0.0, 0.014):
        m.add_cylinder("cult_guari_cochineal", 0.007, 0.012, 0.042, n_seg=6, center=(sx, -0.030, 0.012), rot=_rot_z(-sx * 4.5))
    items.append(("Flourish_guari", m))

    # --- 14. HILL TALEI ---
    # Emblem_hill_talei: Tartessian ox-hide ingot cast bronze plaque
    m = PropMeshBuilder("Emblem_hill_talei")
    oxhide_pts = [
        (-0.058, 0.046), (-0.020, 0.032), (0.020, 0.032), (0.058, 0.046),
        (0.042, 0.014), (0.042, -0.014), (0.058, -0.046), (0.020, -0.032),
        (-0.020, -0.032), (-0.058, -0.046), (-0.042, -0.014), (-0.042, 0.014),
    ]
    m.add_polygon_extrusion("cult_talei_oxhide", oxhide_pts, -0.001, 0.012, bevel=0.0025)
    m.add_cylinder("cult_talei_oxhide", 0.018, 0.014, 0.007, n_seg=10, axis="z", center=(0.0, 0.0, 0.014))
    items.append(("Emblem_hill_talei", m))

    # Seal_hill_talei: Carved lauburu four-comma Pyrenean oak tally
    m = PropMeshBuilder("Seal_hill_talei")
    oak_disc = [(0.044 * math.cos(k * TAU / 12), 0.044 * math.sin(k * TAU / 12)) for k in range(12)]
    m.add_polygon_extrusion("cult_talei_oak", oak_disc, -0.001, 0.009, bevel=0.002)
    for k in range(4):
        a = k * TAU / 4.0 + 0.35
        cx_l, cy_l = 0.016 * math.cos(a), 0.016 * math.sin(a)
        m.add_ellipsoid("cedar_warm", (0.013, 0.008, 0.005), center=(cx_l, cy_l, 0.011), n_seg=7, n_rings=4, rot=_rot_z(a + 0.6))
    m.add_torus("hemp_rope", 0.011, 0.0035, n_maj=8, n_min=4, axis="z", offset=(0.0, 0.042, 0.005))
    items.append(("Seal_hill_talei", m))

    # Flourish_hill_talei: Dried golden Sanflauara (eguzkilore) sun-thistle rosette
    m = PropMeshBuilder("Flourish_hill_talei")
    for k in range(10):
        a = k * TAU / 10.0
        ray = [
            (0.012 * math.cos(a - 0.25), 0.012 * math.sin(a - 0.25)),
            (0.052 * math.cos(a), 0.052 * math.sin(a)),
            (0.012 * math.cos(a + 0.25), 0.012 * math.sin(a + 0.25)),
        ]
        m.add_polygon_extrusion("cult_talei_sanflauara", ray, -0.001, 0.006, bevel=0.001)
    m.add_ellipsoid("cult_talei_sanflauara", (0.020, 0.020, 0.011), center=(0.0, 0.0, 0.009), n_seg=10, n_rings=5)
    m.add_torus("hemp_rope", 0.010, 0.0035, n_maj=8, n_min=4, axis="z", offset=(0.0, 0.036, 0.004))
    items.append(("Flourish_hill_talei", m))

    # --- 15. RESINMONGERS ---
    # Emblem_resinmongers: Izani Rrezinmongarz stamped brass incense-censer badge
    m = PropMeshBuilder("Emblem_resinmongers")
    cen_badge = [((0.058 if k % 2 == 0 else 0.050) * math.cos(k * TAU / 12), (0.058 if k % 2 == 0 else 0.050) * math.sin(k * TAU / 12)) for k in range(12)]
    m.add_polygon_extrusion("cult_resin_censer", cen_badge, -0.001, 0.011, bevel=0.0025)
    # 3D relief censer bowl & 3 suspension chains on front face
    m.add_trapezoid_prism("cult_resin_censer", (0.034, 0.008), (0.052, 0.010), 0.020, center=(0.0, -0.014, 0.014))
    for sx in (-0.020, 0.0, 0.020):
        m.add_tube("cult_resin_censer", (sx, -0.004, 0.014), (0.0, 0.032, 0.015), 0.003, 0.0025, n_seg=5)
    items.append(("Emblem_resinmongers", m))

    # Seal_resinmongers: Crimson wax & lead merchant bulla seal
    m = PropMeshBuilder("Seal_resinmongers")
    lead_rim = [(0.045 * math.cos(k * TAU / 12), 0.045 * math.sin(k * TAU / 12)) for k in range(12)]
    m.add_polygon_extrusion("cult_resin_lead", lead_rim, -0.001, 0.008, bevel=0.002)
    m.add_cylinder("cult_resin_wax", 0.033, 0.030, 0.008, n_seg=12, axis="z", center=(0.0, 0.0, 0.010))
    for sx in (-0.014, 0.014):
        m.add_box("hemp_rope", (0.009, 0.048, 0.004), center=(sx, -0.038, 0.003), rot=_rot_z(sx * 8.0))
    items.append(("Seal_resinmongers", m))

    # Flourish_resinmongers: Braided cord & brass cap suspending an amber resin tear tag + hojari pearls
    m = PropMeshBuilder("Flourish_resinmongers")
    m.add_torus("hemp_rope", 0.013, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.032, 0.008))
    m.add_cylinder("cult_resin_censer", 0.009, 0.012, 0.012, n_seg=8, center=(0.0, 0.014, 0.012))
    m.add_ellipsoid("cult_resin_tear", (0.018, 0.028, 0.015), center=(0.0, -0.014, 0.013), n_seg=10, n_rings=6)
    for sx in (-0.024, 0.024):
        m.add_ellipsoid("frankincense_tears", (0.009, 0.012, 0.008), center=(sx, -0.006, 0.011), n_seg=7, n_rings=4)
    items.append(("Flourish_resinmongers", m))

    # --- 16. YUNI ---
    # Emblem_yuni: Sahelian Tiebele black/chalk/ochre geometric shield w/ trencadis border & 27th Gate-Capital `&` brass stud
    m = PropMeshBuilder("Emblem_yuni")
    yuni_pts = [(-0.048, 0.056), (0.0, 0.064), (0.048, 0.056), (0.058, 0.0), (0.044, -0.052), (0.0, -0.064), (-0.044, -0.052), (-0.058, 0.0)]
    m.add_polygon_extrusion("cult_yuni_trencadis", yuni_pts, -0.001, 0.008, bevel=0.002)
    m.add_box("cult_yuni_tiebele", (0.076, 0.082, 0.007), center=(0.0, 0.0, 0.011))
    m.add_cylinder("brass_machined", 0.015, 0.012, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.016))
    items.append(("Emblem_yuni", m))

    # Seal_yuni: Trencadis mosaic & glazed porcelain seal disc w/ copper split-ring
    m = PropMeshBuilder("Seal_yuni")
    m.add_cylinder("cult_yuni_trencadis", 0.044, 0.040, 0.010, n_seg=14, axis="z", center=(0.0, 0.0, 0.005))
    m.add_cylinder("porcelain_glaze", 0.024, 0.021, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.012))
    m.add_torus("copper_hammered", 0.012, 0.0035, n_maj=8, n_min=4, axis="z", offset=(0.036, 0.0, 0.006))
    items.append(("Seal_yuni", m))

    # Flourish_yuni: Eucalyptus-opal bazin damask knot & saffron-indigo fringe tassels
    m = PropMeshBuilder("Flourish_yuni")
    m.add_ellipsoid("cult_yuni_bazin", (0.024, 0.018, 0.015), center=(0.0, 0.028, 0.012), n_seg=9, n_rings=5)
    for sx, tl in ((-1.0, "cloth_saffron"), (1.0, "cloth_indigo")):
        m.add_tube("cult_yuni_bazin", (0.0, 0.028, 0.011), (sx * 0.024, -0.004, 0.012), 0.006, 0.005, n_seg=6)
        m.add_cylinder(tl, 0.014, 0.007, 0.046, n_seg=8, center=(sx * 0.026, -0.030, 0.012), rot=_rot_z(sx * 0.14))
    items.append(("Flourish_yuni", m))

    # --- 17. GEOMANCERS ---
    # Emblem_geomancers: 5-ray Ancient Starfish carbide bit medallion over circuit-strata octagonal plate
    m = PropMeshBuilder("Emblem_geomancers")
    g_oct = [(0.060 * math.cos(k * TAU / 8 + math.pi / 8), 0.060 * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
    m.add_polygon_extrusion("cult_geom_strata", g_oct, -0.001, 0.009, bevel=0.002)
    m.add_cylinder("cult_geom_starfish", 0.044, 0.040, 0.007, n_seg=10, axis="z", center=(0.0, 0.0, 0.011))
    m.add_cylinder("white_ancient_metal", 0.015, 0.010, 0.007, n_seg=10, axis="z", center=(0.0, 0.0, 0.016))
    items.append(("Emblem_geomancers", m))

    # Seal_geomancers: Stamped golden-amber Siphon `machine-wax` bulla w/ copper wire loop
    m = PropMeshBuilder("Seal_geomancers")
    wax_hex = [(0.043 * math.cos(k * TAU / 6), 0.043 * math.sin(k * TAU / 6)) for k in range(6)]
    m.add_polygon_extrusion("machine_wax_block", wax_hex, -0.001, 0.011, bevel=0.0025)
    m.add_cylinder("brass_machined", 0.018, 0.016, 0.005, n_seg=10, axis="z", center=(0.0, 0.0, 0.013))
    m.add_torus("copper_hammered", 0.014, 0.0035, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.038, 0.006))
    items.append(("Seal_geomancers", m))

    # Flourish_geomancers: Spliced Loom-Chasm spinner-cord cable loop & stamped brass lease tag
    m = PropMeshBuilder("Flourish_geomancers")
    m.add_torus("spinner_cord_cable", 0.022, 0.006, n_maj=12, n_min=5, axis="z", offset=(0.0, 0.022, 0.010))
    m.add_trapezoid_prism("brass_machined", (0.032, 0.008), (0.024, 0.007), 0.048, center=(0.0, -0.024, 0.011))
    m.add_cylinder("copper_hammered", 0.009, 0.009, 0.012, n_seg=8, center=(0.0, 0.002, 0.012))
    items.append(("Flourish_geomancers", m))

    # --- 18. QIBLAI ---
    # Emblem_qiblai: Beaten-gold 8-spoked Wheel of the Decree & twin deer on monastic maroon plaque
    m = PropMeshBuilder("Emblem_qiblai")
    qb_pts = [(-0.056, -0.042), (0.056, -0.042), (0.062, 0.012), (0.0, 0.062), (-0.062, 0.012)]
    m.add_polygon_extrusion("cult_qiblai_wax", qb_pts, -0.001, 0.009, bevel=0.002)
    m.add_cylinder("cult_qiblai_wheel", 0.036, 0.034, 0.007, n_seg=16, axis="z", center=(0.0, 0.006, 0.012))
    for sx in (-0.038, 0.038):
        m.add_ellipsoid("coin_gold", (0.014, 0.010, 0.007), center=(sx, -0.018, 0.012), n_seg=8, n_rings=4)
    items.append(("Emblem_qiblai", m))

    # Seal_qiblai: Deep crimson sealing-wax Tocharian Sound-Grid (`Ḍikrī`) mandala chop
    m = PropMeshBuilder("Seal_qiblai")
    mandala_pts = [((0.046 if i % 2 == 0 else 0.039) * math.cos(i * TAU / 16), (0.046 if i % 2 == 0 else 0.039) * math.sin(i * TAU / 16)) for i in range(16)]
    m.add_polygon_extrusion("cult_qiblai_wax", mandala_pts, -0.001, 0.011, bevel=0.0025)
    m.add_annulus("coin_gold", 0.022, 0.030, 0.010, 0.014, n_seg=12, axis="z")
    items.append(("Seal_qiblai", m))

    # Flourish_qiblai: Pleated saffron & maroon kora silk khata ceremonial bow
    m = PropMeshBuilder("Flourish_qiblai")
    m.add_ellipsoid("cult_qiblai_khata", (0.022, 0.016, 0.014), center=(0.0, 0.028, 0.012), n_seg=8, n_rings=5)
    for sx in (-1.0, 1.0):
        m.add_torus("cult_qiblai_khata", 0.016, 0.005, n_maj=9, n_min=4, axis="z", offset=(sx * 0.022, 0.028, 0.010))
        m.add_box("cult_qiblai_khata" if sx > 0 else "cloth_madder", (0.020, 0.064, 0.006), center=(sx * 0.018, -0.018, 0.009), rot=_rot_z(sx * 0.16))
    items.append(("Flourish_qiblai", m))

    # --- 19. COMPASS HILLS (STRICT 0.00 FERROUS IRON/STEEL!) ---
    # Emblem_compass_hills: Cast tin-bronze 8-point Compass-Rose disc inlaid w/ green nephrite jade cabochon
    m = PropMeshBuilder("Emblem_compass_hills")
    ch_oct = [(0.058 * math.cos(k * TAU / 12), 0.058 * math.sin(k * TAU / 12)) for k in range(12)]
    m.add_polygon_extrusion("cult_compass_bronze", ch_oct, -0.001, 0.011, bevel=0.0025)
    m.add_ellipsoid("compass_nephrite", (0.020, 0.020, 0.009), center=(0.0, 0.0, 0.013), n_seg=10, n_rings=5)
    items.append(("Emblem_compass_hills", m))

    # Seal_compass_hills: Glazed celadon-crackle porcelain Third-Stone tablet w/ copper wire tie (0.00 iron!)
    m = PropMeshBuilder("Seal_compass_hills")
    cel_pts = [(-0.036, -0.044), (0.036, -0.044), (0.044, 0.0), (0.028, 0.044), (-0.028, 0.044), (-0.044, 0.0)]
    m.add_polygon_extrusion("compass_celadon", cel_pts, -0.001, 0.010, bevel=0.002)
    m.add_cylinder("compass_nephrite", 0.013, 0.011, 0.005, n_seg=10, axis="z", center=(0.0, -0.004, 0.012))
    m.add_torus("copper_hammered", 0.012, 0.0035, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.038, 0.006))
    items.append(("Seal_compass_hills", m))

    # Flourish_compass_hills: Braided golden `fluxgrass` cord & turned non-magnetic cork-oak toggle (0.00 iron!)
    m = PropMeshBuilder("Flourish_compass_hills")
    m.add_cylinder("compass_cork_oak", 0.009, 0.008, 0.082, n_seg=8, axis="x", center=(0.0, 0.028, 0.012), rot=_rot_z(-0.10))
    m.add_torus("compass_fluxgrass", 0.016, 0.0055, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.009))
    for sx in (-1.0, 1.0):
        m.add_tube("compass_fluxgrass", (sx * 0.010, 0.014, 0.009), (sx * 0.024, -0.048, 0.011), 0.0055, 0.0035, n_seg=6)
    items.append(("Flourish_compass_hills", m))

    # --- 20. COYOTE (STRICT: 0 GOLDEN FEATHERS!) ---
    m = PropMeshBuilder("Emblem_coyote")
    coy_pts = [(-0.048, -0.046), (0.048, -0.046), (0.058, 0.010), (0.032, 0.058), (0.0, 0.038), (-0.032, 0.058), (-0.058, 0.010)]
    m.add_polygon_extrusion("cult_coyote_protome", coy_pts, -0.001, 0.011, bevel=0.0025)
    m.add_ellipsoid("cult_kimr_turquoise", (0.016, 0.012, 0.008), center=(0.0, -0.016, 0.013), n_seg=8, n_rings=4)
    items.append(("Emblem_coyote", m))

    m = PropMeshBuilder("Seal_coyote")
    egg_pts = [(0.044 * math.cos(k * TAU / 12), 0.050 * math.sin(k * TAU / 12)) for k in range(12)]
    m.add_polygon_extrusion("cult_coyote_eggshell", egg_pts, -0.001, 0.009, bevel=0.002)
    m.add_cylinder("cast_bronze", 0.015, 0.012, 0.006, n_seg=8, axis="z", center=(0.0, 0.0, 0.011))
    m.add_torus("rawhide_lash", 0.012, 0.0035, n_maj=8, n_min=4, axis="z", offset=(0.0, 0.042, 0.006))
    items.append(("Seal_coyote", m))

    m = PropMeshBuilder("Flourish_coyote")
    m.add_box("cult_coyote_kilim", (0.068, 0.024, 0.010), center=(0.0, 0.028, 0.008))
    for sx, p_tile in ((-1.0, "ostrich_plume_ivory"), (1.0, "ostrich_plume_charcoal")):
        m.add_ellipsoid(p_tile, (0.016, 0.038, 0.007), center=(sx * 0.020, -0.016, 0.011), n_seg=8, n_rings=5, rot=_rot_z(sx * 0.22))
    items.append(("Flourish_coyote", m))

    # --- 21. EASTABYSS ---
    m = PropMeshBuilder("Emblem_eastabyss")
    ab_oct = [((0.060 if k % 2 == 0 else 0.042) * math.cos(k * TAU / 16), (0.060 if k % 2 == 0 else 0.042) * math.sin(k * TAU / 16)) for k in range(16)]
    m.add_polygon_extrusion("cult_abyss_lacquer", ab_oct, -0.001, 0.010, bevel=0.002)
    m.add_cylinder("tin_pewter", 0.026, 0.022, 0.007, n_seg=12, axis="z", center=(0.0, 0.0, 0.012))
    items.append(("Emblem_eastabyss", m))

    m = PropMeshBuilder("Seal_eastabyss")
    m.add_cylinder("cult_dasri_gypsum", 0.042, 0.038, 0.010, n_seg=12, axis="z", center=(0.0, 0.0, 0.005))
    m.add_annulus("brass_machined", 0.020, 0.032, 0.009, 0.014, n_seg=12, axis="z")
    items.append(("Seal_eastabyss", m))

    m = PropMeshBuilder("Flourish_eastabyss")
    m.add_box("oilskin_canvas", (0.064, 0.024, 0.009), center=(0.0, 0.026, 0.007))
    m.add_torus("copper_hammered", 0.015, 0.0045, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.026, 0.012))
    for sx in (-1.0, 1.0):
        m.add_box("oilskin_canvas", (0.018, 0.056, 0.006), center=(sx * 0.018, -0.016, 0.008), rot=_rot_z(sx * 0.16))
    items.append(("Flourish_eastabyss", m))

    # --- 22. TABISTI (0 SCRAP SALVAGE!) ---
    m = PropMeshBuilder("Emblem_tabisti")
    tb_star = [((0.060 if k % 2 == 0 else 0.046) * math.cos(k * TAU / 16), (0.060 if k % 2 == 0 else 0.046) * math.sin(k * TAU / 16)) for k in range(16)]
    m.add_polygon_extrusion("brass_machined", tb_star, -0.001, 0.008, bevel=0.002)
    m.add_cylinder("cult_tabisti_zsolnay", 0.042, 0.038, 0.007, n_seg=14, axis="z", center=(0.0, 0.0, 0.011))
    items.append(("Emblem_tabisti", m))

    m = PropMeshBuilder("Seal_tabisti")
    ganch_p = [(0.044 * math.cos(k * TAU / 8 + math.pi / 8), 0.044 * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
    m.add_polygon_extrusion("cult_tabisti_ganch", ganch_p, -0.001, 0.010, bevel=0.002)
    m.add_cylinder("copper_hammered", 0.014, 0.012, 0.005, n_seg=8, axis="z", center=(0.0, 0.0, 0.012))
    items.append(("Seal_tabisti", m))

    m = PropMeshBuilder("Flourish_tabisti")
    m.add_ellipsoid("cult_tabisti_tocapu", (0.024, 0.016, 0.013), center=(0.0, 0.028, 0.011), n_seg=8, n_rings=5)
    m.add_cylinder("brass_machined", 0.012, 0.003, 0.048, n_seg=8, center=(0.0, 0.008, 0.016))
    for sx in (-1.0, 1.0):
        m.add_box("cult_tabisti_tocapu", (0.020, 0.060, 0.006), center=(sx * 0.020, -0.016, 0.009), rot=_rot_z(sx * 0.18))
    items.append(("Flourish_tabisti", m))

    # --- 23. REEDLAKE (Sign: Fish + Chakana, 0 totems/formlines!) ---
    m = PropMeshBuilder("Emblem_reedlake")
    rl_pts = [
        (-0.024, 0.056), (0.024, 0.056), (0.024, 0.032), (0.056, 0.032),
        (0.056, -0.032), (0.024, -0.032), (0.024, -0.056), (-0.024, -0.056),
        (-0.024, -0.032), (-0.056, -0.032), (-0.056, 0.032), (-0.024, 0.032),
    ]
    m.add_polygon_extrusion("cult_reedlake_chakana", rl_pts, -0.001, 0.010, bevel=0.002)
    fish_p = [(-0.034, 0.0), (0.004, 0.020), (0.028, 0.0), (0.042, 0.014), (0.042, -0.014), (0.028, 0.0), (0.004, -0.020)]
    m.add_polygon_extrusion("copper_hammered", fish_p, 0.009, 0.016, bevel=0.0015)
    items.append(("Emblem_reedlake", m))

    m = PropMeshBuilder("Seal_reedlake")
    rl_sq = [(-0.034, -0.034), (0.034, -0.034), (0.034, 0.034), (-0.034, 0.034)]
    m.add_polygon_extrusion("cult_dalab_clay", rl_sq, -0.001, 0.010, bevel=0.002)
    m.add_torus("reed_mat", 0.015, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.026, 0.011))
    items.append(("Seal_reedlake", m))

    m = PropMeshBuilder("Flourish_reedlake")
    m.add_box("cult_reedlake_awayo", (0.072, 0.022, 0.009), center=(0.0, 0.028, 0.008))
    for sx in (-0.018, 0.0, 0.018):
        m.add_cylinder("reed_mat", 0.007, 0.011, 0.056, n_seg=7, center=(sx, -0.014, 0.010), rot=_rot_z(-sx * 3.5))
    items.append(("Flourish_reedlake", m))

    # --- 24. TWO_HORNS (Sign: Shurfat Ibex Two-Horns) ---
    m = PropMeshBuilder("Emblem_two_horns")
    th_pts = [(0.056 * math.cos(k * TAU / 12), 0.056 * math.sin(k * TAU / 12)) for k in range(12)]
    m.add_polygon_extrusion("cult_twohorns_crest", th_pts, -0.001, 0.010, bevel=0.002)
    for sx in (-1.0, 1.0):
        h_arc = [(sx * 0.008, -0.024, 0.013), (sx * 0.032, 0.004, 0.015), (sx * 0.026, 0.036, 0.014)]
        m.add_polyline_tube("cult_dasri_horn", h_arc, radius=0.007, n_seg=6, taper_end=0.45)
    items.append(("Emblem_two_horns", m))

    m = PropMeshBuilder("Seal_two_horns")
    m.add_cylinder("lead_stamped", 0.038, 0.034, 0.011, n_seg=12, axis="z", center=(0.0, 0.0, 0.005))
    for sx in (-0.012, 0.012):
        m.add_box("cult_dasri_horn", (0.012, 0.058, 0.007), center=(sx, 0.0, 0.012), rot=_rot_z(-sx * 5.0))
    items.append(("Seal_two_horns", m))

    m = PropMeshBuilder("Flourish_two_horns")
    m.add_box("cult_twohorns_sadu", (0.070, 0.024, 0.010), center=(0.0, 0.028, 0.008))
    m.add_ellipsoid("brass_machined", (0.014, 0.016, 0.014), center=(0.0, 0.004, 0.014), n_seg=9, n_rings=5)
    for sx in (-1.0, 1.0):
        m.add_box("cult_twohorns_sadu", (0.018, 0.052, 0.006), center=(sx * 0.020, -0.016, 0.008), rot=_rot_z(sx * 0.16))
    items.append(("Flourish_two_horns", m))

    # --- 25. BEAST_RIDERS (Sign: Green Three-Talon Claw Slash, 0 electricity!) ---
    m = PropMeshBuilder("Emblem_beast_riders")
    br_sh = [(-0.046, 0.054), (0.0, 0.062), (0.046, 0.054), (0.056, -0.006), (0.0, -0.062), (-0.056, -0.006)]
    m.add_polygon_extrusion("cult_br_threeclaw", br_sh, -0.001, 0.011, bevel=0.0025)
    for sx in (-0.024, 0.0, 0.024):
        m.add_tube("cult_kimr_bone", (sx - 0.010, 0.032, 0.013), (sx + 0.010, -0.032, 0.014), 0.0045, 0.0025, n_seg=6)
    items.append(("Emblem_beast_riders", m))

    m = PropMeshBuilder("Seal_beast_riders")
    ch_p = [(0.042 * math.cos(k * TAU / 8), 0.048 * math.sin(k * TAU / 8)) for k in range(8)]
    m.add_polygon_extrusion("cult_liz_chitin", ch_p, -0.001, 0.009, bevel=0.002)
    m.add_polyline_tube("cult_kimr_bone", [(-0.020, 0.022, 0.012), (0.008, 0.004, 0.015), (0.022, -0.026, 0.011)], radius=0.0065, n_seg=6, taper_end=0.35)
    items.append(("Seal_beast_riders", m))

    m = PropMeshBuilder("Flourish_beast_riders")
    m.add_torus("rawhide_lash", 0.020, 0.006, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.024, 0.010))
    for sx in (-1.0, 1.0):
        m.add_tube("golden_spider_silk", (sx * 0.008, 0.010, 0.011), (sx * 0.026, -0.052, 0.012), 0.006, 0.0035, n_seg=6)
    items.append(("Flourish_beast_riders", m))

    # --- 26. PAINTED_MEN (STRICT 0.00 METALNESS, 0 POTTERY, 0 BAMBOO, 0 TLINGIT!) ---
    m = PropMeshBuilder("Emblem_painted_men")
    pm_ov = [(0.052 * math.cos(k * TAU / 14), 0.064 * math.sin(k * TAU / 14)) for k in range(14)]
    m.add_polygon_extrusion("cult_pm_handring", pm_ov, -0.001, 0.011, bevel=0.0025)
    for sx in (-0.036, 0.036):
        m.add_cylinder("hemp_rope", 0.005, 0.005, 0.008, n_seg=6, axis="z", center=(sx, 0.0, 0.013))
    items.append(("Emblem_painted_men", m))

    m = PropMeshBuilder("Seal_painted_men")
    # Carved hardwood message-stick sealed w/ glossy pinyon pitch & teal celadonite cake (0 pottery, 0 metal!)
    m.add_cylinder("cult_pm_rarrk", 0.014, 0.012, 0.092, n_seg=8, axis="x", center=(0.0, 0.0, 0.009), rot=_rot_z(0.18))
    m.add_ellipsoid("birch_tar_pitch", (0.018, 0.016, 0.010), center=(0.0, 0.0, 0.013), n_seg=8, n_rings=4)
    m.add_ellipsoid("pigment_celadonite", (0.010, 0.009, 0.007), center=(0.0, 0.0, 0.018), n_seg=7, n_rings=4)
    items.append(("Seal_painted_men", m))

    m = PropMeshBuilder("Flourish_painted_men")
    m.add_torus("hemp_rope", 0.016, 0.005, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.026, 0.009))
    for sx, pt in ((-1.0, "pigment_ochre_red"), (0.0, "ostrich_plume_ivory"), (1.0, "pigment_celadonite")):
        m.add_ellipsoid(pt, (0.010, 0.032, 0.006), center=(sx * 0.018, -0.016, 0.011), n_seg=7, n_rings=4, rot=_rot_z(sx * 0.24))
    items.append(("Flourish_painted_men", m))

    # --- 27. KORONA (TRIBAL KT7: STRICT 0.00 METALNESS, 0 IRON/COPPER, 0 LETTERS!) ---
    m = PropMeshBuilder("Emblem_korona")
    kor_disc = [(0.058 * math.cos(k * TAU / 12), 0.058 * math.sin(k * TAU / 12)) for k in range(12)]
    m.add_polygon_extrusion("cult_korona_hum", kor_disc, -0.001, 0.011, bevel=0.0025)
    m.add_torus("golden_spider_silk", 0.048, 0.004, n_maj=12, n_min=4, axis="z", offset=(0.0, 0.0, 0.011))
    items.append(("Emblem_korona", m))

    m = PropMeshBuilder("Seal_korona")
    obs_pts = [(-0.038, -0.032), (0.012, -0.046), (0.044, -0.008), (0.028, 0.042), (-0.026, 0.038)]
    m.add_polygon_extrusion("cult_korona_obsidian", obs_pts, -0.001, 0.010, bevel=0.0025)
    m.add_ellipsoid("gossamer_white_silk", (0.015, 0.022, 0.010), center=(0.0, 0.0, 0.013), n_seg=8, n_rings=5)
    items.append(("Seal_korona", m))

    m = PropMeshBuilder("Flourish_korona")
    m.add_ellipsoid("cult_korona_orchil", (0.022, 0.016, 0.013), center=(0.0, 0.026, 0.011), n_seg=8, n_rings=5)
    for sx, st in ((-1.0, "golden_spider_silk"), (1.0, "cult_korona_orchil")):
        m.add_tube(st, (sx * 0.008, 0.018, 0.011), (sx * 0.026, -0.050, 0.012), 0.0065, 0.0035, n_seg=6)
    items.append(("Flourish_korona", m))

    # --- 28. SILKHEAD (KH6 GUILD: STRICT 0.00 FERROUS IRON/STEEL!) ---
    m = PropMeshBuilder("Emblem_silkhead")
    sh_oct = [(0.058 * math.cos(k * TAU / 8 + math.pi / 8), 0.058 * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
    m.add_polygon_extrusion("cult_silkhead_bronze", sh_oct, -0.001, 0.011, bevel=0.0025)
    m.add_ellipsoid("compass_nephrite", (0.018, 0.018, 0.008), center=(0.0, 0.0, 0.013), n_seg=9, n_rings=5)
    items.append(("Emblem_silkhead", m))

    m = PropMeshBuilder("Seal_silkhead")
    m.add_cylinder("compass_cork_oak", 0.042, 0.038, 0.010, n_seg=12, axis="z", center=(0.0, 0.0, 0.005))
    m.add_cylinder("copper_hammered", 0.024, 0.022, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.012))
    m.add_torus("golden_spider_silk", 0.013, 0.0035, n_maj=8, n_min=4, axis="z", offset=(0.0, 0.038, 0.006))
    items.append(("Seal_silkhead", m))

    m = PropMeshBuilder("Flourish_silkhead")
    m.add_torus("golden_spider_silk", 0.018, 0.006, n_maj=10, n_min=5, axis="z", offset=(0.0, 0.026, 0.011))
    for sx in (-1.0, 1.0):
        m.add_torus("cult_silkhead_gossamer", 0.016, 0.005, n_maj=9, n_min=4, axis="z", offset=(sx * 0.022, 0.026, 0.010))
        m.add_tube("golden_spider_silk", (sx * 0.010, 0.012, 0.010), (sx * 0.024, -0.052, 0.012), 0.006, 0.0035, n_seg=6)
    items.append(("Flourish_silkhead", m))

    return items


# ==============================================================================
# 5. ALL 24 GENERIC PAN-CULTURAL TRADE CARGO & TREASURY PROPS (250..900 TRIS)
# ==============================================================================

def _std_sockets(
    front_xyz: Tuple[float, float, float],
    top_xyz: Tuple[float, float, float],
    tie_xyz: Tuple[float, float, float],
    front_nrm: Tuple[float, float, float] = (0.0, 0.0, 1.0),
    top_nrm: Tuple[float, float, float] = (0.0, 1.0, 0.0),
    tie_nrm: Tuple[float, float, float] = (0.0, 0.0, 1.0),
    include_short_aliases: bool = False,
) -> List[SocketSpec]:
    out = [
        SocketSpec("Socket_Emblem_Front", front_xyz, front_nrm, (0.0, 1.0, 0.0), True),
        SocketSpec("Socket_Seal_Top", top_xyz, top_nrm, (0.0, 0.0, -1.0), True),
        SocketSpec("Socket_Flourish_Tie", tie_xyz, tie_nrm, (0.0, 1.0, 0.0), True),
    ]
    if include_short_aliases:
        out.extend([
            SocketSpec("Socket_Emblem", front_xyz, front_nrm, (0.0, 1.0, 0.0), True),
            SocketSpec("Socket_Seal", top_xyz, top_nrm, (0.0, 0.0, -1.0), True),
            SocketSpec("Socket_Flourish", tie_xyz, tie_nrm, (0.0, 1.0, 0.0), True),
        ])
    return out


def build_all_24_cargo_props() -> List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]]:
    props: List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]] = []

    # 1. rice_sack.glb ([0.42, 0.34, 0.48]): Plump woven unbleached burlap grain sack cinched at neck with natural hemp cord & gathered ears
    m = PropMeshBuilder("rice_sack")
    sack_prof = [
        (0.0, 0.0), (0.155, 0.0), (0.198, 0.06), (0.212, 0.16), (0.195, 0.27),
        (0.145, 0.34), (0.072, 0.375), (0.098, 0.425), (0.118, 0.455), (0.035, 0.468), (0.0, 0.462),
    ]
    m.add_lathe(
        "burlap_natural", sack_prof, n_seg=18, scale_xz=(1.0, 0.81),
        lobe_fn=lambda th, y: 1.0 + (0.045 * math.cos(6.0 * th) if y > 0.28 else 0.025 * math.cos(4.0 * th)),
    )
    for dy in (-0.010, 0.0, +0.010):
        m.add_torus("hemp_rope", 0.078, 0.0085, n_maj=14, n_min=5, scale_xz=(1.0, 0.84), offset=(0.0, 0.375 + dy, 0.0))
    for sx in (-1.0, 1.0):
        m.add_ellipsoid("burlap_natural", (0.046, 0.052, 0.030), center=(sx * 0.088, 0.442, 0.0), n_seg=8, n_rings=5, rot=_rot_z(-sx * 0.48))
    sk = m.normalize_to_envelope((0.42, 0.34, 0.48), _std_sockets(
        front_xyz=(0.0, 0.21, 0.17), top_xyz=(0.0, 0.47, 0.0), tie_xyz=(0.0, 0.375, 0.08),
        front_nrm=(0.0, 0.10, 1.0),
    ))
    props.append(("rice_sack", (0.42, 0.34, 0.48), m, sk))

    # 2. flour_sack.glb ([0.40, 0.32, 0.44]): Pale flour-dusted cotton miller's sack with rolled open cuff showing mounded white flour & twine cinch
    m = PropMeshBuilder("flour_sack")
    fl_prof = [
        (0.0, 0.0), (0.155, 0.0), (0.195, 0.06), (0.202, 0.17), (0.184, 0.27),
        (0.154, 0.325), (0.178, 0.355), (0.148, 0.375), (0.125, 0.335),
    ]
    m.add_lathe("cotton_flour", fl_prof, n_seg=18, scale_xz=(1.0, 0.80), lobe_fn=lambda th, _: 1.0 + 0.025 * math.cos(5.0 * th))
    # Rolled outer miller's cuff torus + mounded white flour cone inside + wooden scoop handle
    m.add_torus("cotton_flour", 0.156, 0.026, n_maj=16, n_min=6, scale_xz=(1.0, 0.80), offset=(0.0, 0.352, 0.0))
    m.add_torus("hemp_rope", 0.158, 0.008, n_maj=14, n_min=5, scale_xz=(1.0, 0.80), offset=(0.0, 0.318, 0.0))
    m.add_lathe("white_flour", [(0.135, 0.335), (0.112, 0.385), (0.060, 0.425), (0.0, 0.440)], n_seg=14, scale_xz=(1.0, 0.80))
    m.add_cylinder("cedar_warm", 0.011, 0.009, 0.11, n_seg=8, center=(0.055, 0.405, 0.02), rot=_rot_z(-0.55))
    sk = m.normalize_to_envelope((0.40, 0.32, 0.44), _std_sockets(
        front_xyz=(0.0, 0.19, 0.16), top_xyz=(0.0, 0.43, 0.0), tie_xyz=(0.0, 0.318, 0.13),
    ))
    props.append(("flour_sack", (0.40, 0.32, 0.44), m, sk))

    # 3. frostoat_sheaf.glb ([0.48, 0.36, 0.42]): Corded double sheaf of golden-amber grain stalks & bearded heads bound in braided straw
    m = PropMeshBuilder("frostoat_sheaf")
    for sx in (-1.0, 1.0):
        sh_prof = [
            (0.0, 0.0), (0.115, 0.0), (0.122, 0.08), (0.088, 0.21), (0.105, 0.30), (0.138, 0.38), (0.075, 0.42), (0.0, 0.41),
        ]
        m.add_lathe(
            "frostoat_straw", sh_prof, n_seg=12, scale_xz=(1.0, 1.22),
            lobe_fn=lambda th, _: 1.0 + 0.06 * math.cos(6.0 * th),
            rot=_rot_z(-sx * 0.09), offset=(sx * 0.105, 0.0, 0.0),
        )
        for k in range(4):
            a = k * TAU / 4.0 + (0.3 if sx > 0 else 0.0)
            m.add_ellipsoid(
                "frostoat_straw", (0.036, 0.062, 0.032),
                center=(sx * 0.115 + 0.055 * math.cos(a), 0.365, 0.065 * math.sin(a)),
                n_seg=7, n_rings=4, rot=_rot_z(-sx * 0.22),
            )
    # Twin braided straw waist cinches binding the double sheaf together
    for yb in (0.165, 0.245):
        m.add_torus("hemp_rope", 0.165, 0.013, n_maj=16, n_min=5, scale_xz=(1.18, 0.78), offset=(0.0, yb, 0.0))
    m.add_box("reed_mat", (0.11, 0.07, 0.012), center=(0.0, 0.205, 0.135))
    sk = m.normalize_to_envelope((0.48, 0.36, 0.42), _std_sockets(
        front_xyz=(0.0, 0.205, 0.15), top_xyz=(0.0, 0.40, 0.0), tie_xyz=(0.06, 0.245, 0.14),
    ))
    props.append(("frostoat_sheaf", (0.48, 0.36, 0.42), m, sk))

    # 4. snowpotato_basket.glb ([0.44, 0.44, 0.34]): Flared split-willow harvest pannier heaped with sculpted russet-pale tubers
    m = PropMeshBuilder("snowpotato_basket")
    bsk_prof = [(0.0, 0.0), (0.145, 0.0), (0.175, 0.11), (0.212, 0.24), (0.195, 0.24), (0.155, 0.05), (0.0, 0.05)]
    m.add_lathe("willow_wicker", bsk_prof, n_seg=16)
    m.add_torus("willow_wicker", 0.208, 0.015, n_maj=16, n_min=5, offset=(0.0, 0.242, 0.0))
    m.add_torus("hemp_rope", 0.178, 0.008, n_maj=14, n_min=4, offset=(0.0, 0.135, 0.0))
    for sx in (-1.0, 1.0):
        m.add_torus("willow_wicker", 0.042, 0.009, n_maj=8, n_min=4, axis="x", arc0=-0.2, arc1=math.pi + 0.2, offset=(sx * 0.205, 0.245, 0.0))
    # Heaped russet-pale snowpotato tubers inside pannier
    tuber_specs = [
        (0.0, 0.255, 0.0, 0.068, 0.048, 0.056, 11),
        (-0.085, 0.235, 0.045, 0.058, 0.042, 0.048, 12),
        (0.088, 0.238, 0.042, 0.060, 0.044, 0.046, 13),
        (-0.055, 0.235, -0.082, 0.058, 0.042, 0.052, 14),
        (0.068, 0.232, -0.078, 0.056, 0.040, 0.050, 15),
        (0.0, 0.245, 0.095, 0.055, 0.040, 0.046, 16),
        (-0.115, 0.222, -0.025, 0.050, 0.038, 0.045, 17),
        (0.112, 0.224, -0.020, 0.052, 0.038, 0.046, 18),
        (-0.032, 0.292, 0.028, 0.054, 0.038, 0.044, 19),
        (0.042, 0.288, -0.024, 0.052, 0.038, 0.045, 20),
    ]
    for tx, ty, tz, rx, ry, rz, sd in tuber_specs:
        m.add_ellipsoid("snowpotato_skin", (rx, ry, rz), center=(tx, ty, tz), n_seg=8, n_rings=5, wobble_seed=sd, wobble_amp=0.10)
    sk = m.normalize_to_envelope((0.44, 0.44, 0.34), _std_sockets(
        front_xyz=(0.0, 0.14, 0.19), top_xyz=(0.0, 0.32, 0.0), tie_xyz=(0.12, 0.14, 0.15),
        front_nrm=(0.0, -0.22, 1.0),
    ))
    props.append(("snowpotato_basket", (0.44, 0.44, 0.34), m, sk))

    # 5. salt_block.glb ([0.38, 0.30, 0.28]): UPGRADED — Crystalline Solta hopper-halite slabs + 3D helical palm-bast cordage!
    m = PropMeshBuilder("salt_block")
    # Plaited palm-matting base U-cradle & stitched end bolsters
    m.add_trapezoid_prism("palm_matting", (0.368, 0.288), (0.356, 0.278), 0.024, center=(0.0, 0.012, 0.0))
    for sx in (-0.176, 0.176):
        m.add_box("palm_matting", (0.018, 0.165, 0.268), center=(sx, 0.095, 0.0), rot=_rot_z(-sx * 0.15))
    # Lower & upper crystalline Solta halite quarry blocks + stepped cubic hopper-crystal cleavage terraces
    m.add_trapezoid_prism("solta_halite_crystal", (0.344, 0.264), (0.328, 0.250), 0.118, center=(0.0, 0.081, 0.0))
    m.add_trapezoid_prism("solta_halite_crystal", (0.316, 0.240), (0.294, 0.222), 0.112, center=(0.0, 0.194, 0.0), rot=_rot_y(0.045))
    for cx_h, cz_h, hw, hd, hh, hyaw in (
        (-0.082, 0.042, 0.092, 0.076, 0.032, 0.18),
        (0.076, -0.036, 0.086, 0.072, 0.036, -0.24),
        (0.012, 0.048, 0.068, 0.062, 0.028, 0.42),
        (-0.055, -0.052, 0.064, 0.058, 0.026, -0.12),
    ):
        m.add_trapezoid_prism("halite_pink", (hw, hd), (hw * 0.84, hd * 0.84), hh, center=(cx_h, 0.256, cz_h), rot=_rot_y(hyaw))
    # Sculpted 3D helical palm-bast twisted ropes wrapping X and Z loops + caravaneer toggle knot!
    for xp in (-0.096, 0.096):
        loop_pts = []
        for s_i in range(21):
            ang = s_i * TAU / 20.0
            tw = 0.0045 * math.sin(6.0 * ang)
            loop_pts.append((xp + tw, 0.140 + 0.136 * math.sin(ang), 0.148 * math.cos(ang)))
        m.add_polyline_tube("palm_bast_cord", loop_pts, radius=0.0095, n_seg=6)
    belly_pts = []
    for s_i in range(25):
        ang = s_i * TAU / 24.0
        tw = 0.0045 * math.cos(8.0 * ang)
        belly_pts.append((0.186 * math.sin(ang), 0.142 + tw, 0.148 * math.cos(ang)))
    m.add_polyline_tube("palm_bast_cord", belly_pts, radius=0.0095, n_seg=6)
    m.add_ellipsoid("palm_bast_cord", (0.024, 0.019, 0.019), center=(0.096, 0.142, 0.150), n_seg=8, n_rings=5)
    m.add_cylinder("cedar_warm", 0.008, 0.007, 0.068, n_seg=7, axis="x", center=(0.096, 0.142, 0.156), rot=_rot_z(0.28))
    sk = m.normalize_to_envelope((0.38, 0.30, 0.28), _std_sockets(
        front_xyz=(0.0, 0.14, 0.148), top_xyz=(0.0, 0.265, 0.0), tie_xyz=(0.095, 0.142, 0.15),
    ))
    props.append(("salt_block", (0.38, 0.30, 0.28), m, sk))

    # 6. tea_chest.glb ([0.44, 0.36, 0.36]): UPGRADED — Sculpted soldered pewter seam + 3D rattan bindings + Xanadui brick-tea stamp!
    m = PropMeshBuilder("tea_chest")
    m.add_box("cedar_warm", (0.408, 0.292, 0.328), center=(0.0, 0.152, 0.0), omit_top=True)
    # Recessed Xanadui Sound-Grid & 8-Spoke Wheel brick-tea shipping stamp panels on +Z/-Z (`0` English!)
    for sz in (-1.0, 1.0):
        m.add_box("tea_xanadui_stamp", (0.312, 0.212, 0.008), center=(0.0, 0.154, sz * 0.165))
        for sx in (-0.182, 0.182):
            m.add_box("hardwood_dark", (0.034, 0.292, 0.018), center=(sx, 0.152, sz * 0.166))
        for sy in (0.022, 0.282):
            m.add_box("hardwood_dark", (0.408, 0.030, 0.018), center=(0.0, sy, sz * 0.166))
    # Sculpted inner soldered pewter tea-foil lining w/ raised crimped seam ridge + compressed tea brick & dried leaves
    m.add_box("tin_pewter", (0.382, 0.036, 0.302), center=(0.0, 0.290, 0.0))
    m.add_polyline_tube("tin_pewter", [(-0.188, 0.310, 0.148), (0.188, 0.310, 0.148), (0.188, 0.310, -0.148), (-0.188, 0.310, -0.148), (-0.188, 0.310, 0.148)], radius=0.0075, n_seg=6)
    m.add_polyline_tube("tin_pewter", [(-0.180, 0.312, 0.0), (0.180, 0.312, 0.0)], radius=0.0065, n_seg=6)
    m.add_trapezoid_prism("ivanchai_brick", (0.155, 0.115), (0.145, 0.105), 0.034, center=(-0.065, 0.314, 0.015), rot=_rot_y(0.14))
    m.add_ellipsoid("tea_leaves_dried", (0.115, 0.038, 0.112), center=(0.068, 0.312, 0.010), n_seg=12, n_rings=5, wobble_seed=31, wobble_amp=0.08)
    # Slightly ajar cedar lid + pewter corner gussets + 3D split-rattan cane perimeter & cross-strap bindings!
    lid_rot = _rot_z(0.082) @ _rot_y(0.055)
    m.add_box("cedar_warm", (0.422, 0.034, 0.342), center=(-0.006, 0.334, -0.004), rot=lid_rot)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("tin_pewter", (0.040, 0.296, 0.040), center=(sx * 0.194, 0.150, sz * 0.154))
            m.add_box("tin_pewter", (0.048, 0.040, 0.048), center=(-0.006 + sx * 0.194, 0.334 + sx * 0.015, -0.004 + sz * 0.154), rot=lid_rot)
    for rx_b in (-0.128, 0.128):
        r_pts = []
        for si in range(17):
            a = si * TAU / 16.0
            r_pts.append((rx_b, 0.175 + 0.172 * math.sin(a), 0.174 * math.cos(a)))
        m.add_polyline_tube("rattan_cane", r_pts, radius=0.0075, n_seg=6)
    for ry_b in (0.072, 0.238):
        m.add_torus("rattan_cane", 0.206, 0.0075, n_maj=16, n_min=5, scale_xz=(1.04, 0.84), offset=(0.0, ry_b, 0.0))
    m.add_ellipsoid("rattan_cane", (0.020, 0.016, 0.016), center=(0.128, 0.238, 0.174), n_seg=8, n_rings=4)
    m.add_box("tin_pewter", (0.056, 0.046, 0.012), center=(0.0, 0.275, 0.174))
    sk = m.normalize_to_envelope((0.44, 0.36, 0.36), _std_sockets(
        front_xyz=(0.0, 0.165, 0.175), top_xyz=(0.0, 0.355, 0.0), tie_xyz=(0.14, 0.275, 0.175),
        top_nrm=(-0.08, 1.0, 0.0),
    ))
    props.append(("tea_chest", (0.44, 0.36, 0.36), m, sk))

    # 7. charcoal_bundle.glb ([0.50, 0.38, 0.36]): Woven split-reed cradle of matte black kiln-charcoal billets paired with a stoppered copper oil flask
    m = PropMeshBuilder("charcoal_bundle")
    # Split-reed U-cradle carrier + side ribs
    m.add_box("reed_mat", (0.48, 0.028, 0.35), center=(0.0, 0.014, 0.0))
    for sz in (-0.165, 0.165):
        m.add_box("willow_wicker", (0.47, 0.15, 0.022), center=(0.0, 0.09, sz), rot=_rot_x(0.12 if sz > 0 else -0.12))
    # 9 faceted matte-black kiln-charcoal billets stacked on -X..center side
    billet_coords = [
        (-0.08, 0.075, -0.09, 0.046), (-0.08, 0.075, 0.0, 0.048), (-0.08, 0.075, 0.09, 0.046),
        (-0.08, 0.158, -0.05, 0.045), (-0.08, 0.158, 0.05, 0.046), (-0.09, 0.236, 0.0, 0.044),
        (-0.07, 0.125, -0.12, 0.038), (-0.07, 0.125, 0.12, 0.038), (-0.08, 0.298, -0.02, 0.038),
    ]
    for bx, by, bz, br in billet_coords:
        m.add_cylinder("kiln_charcoal", br, br * 0.92, 0.31, n_seg=7, axis="x", smooth=False, center=(bx, by, bz), rot=_rot_y(0.04 * (by * 10)))
    for xp in (-0.19, 0.02):
        m.add_torus("hemp_rope", 0.155, 0.010, n_maj=14, n_min=4, axis="x", scale_xz=(0.95, 1.08), offset=(xp, 0.155, 0.0))
    # Stoppered hammered copper lamp-oil flask strapped on +X bay of cradle
    flask_prof = [(0.0, 0.028), (0.068, 0.028), (0.092, 0.10), (0.086, 0.19), (0.034, 0.255), (0.042, 0.285), (0.028, 0.31), (0.0, 0.31)]
    m.add_lathe("copper_hammered", flask_prof, n_seg=14, offset=(0.145, 0.0, 0.02))
    m.add_cylinder("resin_bung", 0.024, 0.029, 0.042, n_seg=10, center=(0.145, 0.328, 0.02))
    m.add_torus("copper_hammered", 0.028, 0.006, n_maj=8, n_min=4, axis="z", offset=(0.145, 0.255, 0.065))
    sk = m.normalize_to_envelope((0.50, 0.38, 0.36), _std_sockets(
        front_xyz=(0.0, 0.095, 0.18), top_xyz=(-0.08, 0.33, 0.0), tie_xyz=(0.02, 0.16, 0.17),
    ))
    props.append(("charcoal_bundle", (0.50, 0.38, 0.36), m, sk))

    # 8. cotton_bale.glb ([0.54, 0.42, 0.38]): Tightly compressed raw creamy fleece/cotton bale with 3 baling bands & bulging soft corners
    m = PropMeshBuilder("cotton_bale")
    # 4 plump pillowed cotton sections bulging between 3 indented baling straps!
    sec_xs = (-0.195, -0.065, 0.065, 0.195)
    for sx_c in sec_xs:
        m.add_ellipsoid("raw_cotton", (0.086, 0.188, 0.208), center=(sx_c, 0.19, 0.0), n_seg=10, n_rings=6, flat_bottom=True)
    # Burlap end/belly wrapper patches + 3 tight indented baling bands
    m.add_box("burlap_natural", (0.48, 0.22, 0.395), center=(0.0, 0.185, 0.0))
    for bx in (-0.13, 0.0, 0.13):
        m.add_box("rawhide_lash", (0.024, 0.358, 0.398), center=(bx, 0.185, 0.0))
        m.add_box("oiled_iron", (0.032, 0.038, 0.014), center=(bx, 0.195, 0.202))
    sk = m.normalize_to_envelope((0.54, 0.42, 0.38), _std_sockets(
        front_xyz=(0.0, 0.195, 0.205), top_xyz=(0.0, 0.37, 0.0), tie_xyz=(0.13, 0.195, 0.205),
    ))
    props.append(("cotton_bale", (0.54, 0.42, 0.38), m, sk))

    # 9. palm_paper_ream.glb ([0.40, 0.30, 0.24]): Two flat-strapped reams of golden paper/folios between chamfered hardwood press-boards + stoppered brass inkhorn
    m = PropMeshBuilder("palm_paper_ream")
    # Bottom board, Ream 1, Mid divider, Ream 2, Top press-board
    m.add_trapezoid_prism("hardwood_dark", (0.37, 0.28), (0.36, 0.27), 0.020, center=(-0.01, 0.010, 0.0))
    m.add_box("palm_folio", (0.345, 0.068, 0.252), center=(-0.01, 0.054, 0.0))
    m.add_box("cedar_warm", (0.36, 0.014, 0.268), center=(-0.01, 0.095, 0.0))
    m.add_box("palm_folio", (0.340, 0.066, 0.248), center=(-0.01, 0.135, 0.0), rot=_rot_y(0.03))
    m.add_trapezoid_prism("hardwood_dark", (0.36, 0.27), (0.345, 0.255), 0.022, center=(-0.01, 0.179, 0.0), rot=_rot_y(0.03))
    for xp in (-0.105, 0.085):
        m.add_box("cult_iron_leather", (0.022, 0.194, 0.284), center=(xp, 0.096, 0.0))
        m.add_box("brass_machined", (0.030, 0.028, 0.012), center=(xp, 0.096, 0.144))
    # Turned octagonal stoppered brass inkhorn perched on upper press-board + leather pen case
    ink_prof = [(0.0, 0.190), (0.034, 0.190), (0.038, 0.215), (0.022, 0.228), (0.026, 0.240), (0.0, 0.240)]
    m.add_lathe("brass_machined", ink_prof, n_seg=8, smooth_radial=False, offset=(0.125, 0.0, 0.055))
    m.add_cylinder("hardwood_dark", 0.012, 0.011, 0.22, n_seg=8, axis="x", center=(-0.04, 0.202, -0.05), rot=_rot_y(0.18))
    sk = m.normalize_to_envelope((0.40, 0.30, 0.24), _std_sockets(
        front_xyz=(-0.01, 0.096, 0.145), top_xyz=(-0.03, 0.192, 0.02), tie_xyz=(0.085, 0.096, 0.145),
    ))
    props.append(("palm_paper_ream", (0.40, 0.30, 0.24), m, sk))

    # 10. crown_flint_lens_case.glb ([0.42, 0.34, 0.24]): Hinged felt-lined walnut optician's case propped slightly ajar revealing 2 thick cyan-clear optical glass discs in brass bezels
    m = PropMeshBuilder("crown_flint_lens_case")
    # Lower walnut case walls + emerald baize felt bed
    m.add_box("hardwood_dark", (0.41, 0.115, 0.32), center=(0.0, 0.058, 0.01), omit_top=True)
    m.add_box("baize_felt", (0.382, 0.026, 0.292), center=(0.0, 0.098, 0.01))
    # 2 thick cyan-clear optical crown-flint lens blanks in machined brass bezels!
    for sx in (-0.095, 0.095):
        m.add_annulus("brass_machined", 0.068, 0.082, 0.102, 0.132, n_seg=16, offset=(sx, 0.0, 0.015))
        m.add_lathe("optical_cyan_glass", [(0.0, 0.104), (0.069, 0.108), (0.069, 0.128), (0.035, 0.138), (0.0, 0.141)], n_seg=14, offset=(sx, 0.0, 0.015))
    # Hinged walnut lid propped ajar (~24 deg) from rear (-Z) + brass quadrant stay & front clasps
    lid_r = _rot_x(-0.40)
    m.add_box("hardwood_dark", (0.412, 0.034, 0.322), center=(0.0, 0.180, -0.008), rot=lid_r)
    m.add_box("baize_felt", (0.376, 0.008, 0.286), center=(0.0, 0.164, -0.002), rot=lid_r)
    m.add_tube("brass_machined", (0.185, 0.108, 0.06), (0.185, 0.185, 0.03), 0.006, n_seg=6)
    for sx in (-1.0, 1.0):
        m.add_box("brass_machined", (0.036, 0.116, 0.036), center=(sx * 0.194, 0.058, 0.158))
    m.add_box("brass_machined", (0.064, 0.046, 0.012), center=(0.0, 0.068, 0.172))
    sk = m.normalize_to_envelope((0.42, 0.34, 0.24), _std_sockets(
        front_xyz=(0.0, 0.068, 0.175), top_xyz=(0.0, 0.20, -0.01), tie_xyz=(0.14, 0.068, 0.172),
        top_nrm=(0.0, 0.92, 0.39),
    ))
    props.append(("crown_flint_lens_case", (0.42, 0.34, 0.24), m, sk))

    # 11. precision_gearbox.glb ([0.42, 0.32, 0.26]): Oiled iron-bound instrument crate holding nested machined brass worm-gears, escapement wheels & steel micrometer screws
    m = PropMeshBuilder("precision_gearbox")
    # Heavy oiled-timber lower box + oiled-iron corner straps & open upper frame
    m.add_box("hardwood_dark", (0.40, 0.155, 0.30), center=(0.0, 0.078, 0.0), omit_top=True)
    m.add_box("charred_oak", (0.37, 0.02, 0.27), center=(0.0, 0.135, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("oiled_iron", (0.036, 0.245, 0.036), center=(sx * 0.192, 0.123, sz * 0.142))
        m.add_box("oiled_iron", (0.026, 0.024, 0.308), center=(sx * 0.195, 0.235, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("oiled_iron", (0.408, 0.024, 0.026), center=(0.0, 0.235, sz * 0.145))
    # Nested machined brass spur/escapement gears + worm gear + steel micrometer lead-screws
    m.add_gear_wheel("brass_machined", 0.068, 0.084, 0.024, n_teeth=12, r_bore=0.018, center=(-0.075, 0.168, 0.01), rot=_rot_x(0.5 * math.pi))
    m.add_gear_wheel("brass_machined", 0.048, 0.062, 0.022, n_teeth=10, r_bore=0.014, center=(0.068, 0.182, -0.02), rot=_rot_x(0.35 * math.pi) @ _rot_y(0.25))
    m.add_gear_wheel("brass_machined", 0.038, 0.048, 0.018, n_teeth=8, center=(0.01, 0.205, 0.045), rot=_rot_x(0.22))
    # Steel micrometer screw shaft + brass helical worm collars
    m.add_cylinder("bright_steel", 0.014, 0.014, 0.33, n_seg=10, axis="x", center=(0.0, 0.195, -0.065))
    for wx in (-0.045, -0.022, 0.0, 0.022, 0.045):
        m.add_torus("brass_machined", 0.020, 0.006, n_maj=10, n_min=4, axis="x", offset=(wx, 0.195, -0.065))
    m.add_box("oiled_iron", (0.095, 0.068, 0.012), center=(0.0, 0.085, 0.154))
    sk = m.normalize_to_envelope((0.42, 0.32, 0.26), _std_sockets(
        front_xyz=(0.0, 0.085, 0.158), top_xyz=(-0.075, 0.22, 0.01), tie_xyz=(0.14, 0.095, 0.155),
    ))
    props.append(("precision_gearbox", (0.42, 0.32, 0.26), m, sk))

    # 12. guild_tool_chest.glb ([0.46, 0.30, 0.28]): Fitted hardwood tool chest with brass carry handles, top tray showing files, calipers & tempered chisels
    m = PropMeshBuilder("guild_tool_chest")
    m.add_box("cedar_warm", (0.435, 0.215, 0.275), center=(0.0, 0.108, 0.0), omit_top=True)
    m.add_box("hardwood_dark", (0.445, 0.024, 0.285), center=(0.0, 0.012, 0.0))
    # Recessed tote tray at y = 0.185 + central brass/wood carry bar up to y = 0.275
    m.add_box("timber_stave", (0.405, 0.018, 0.245), center=(0.0, 0.182, 0.0))
    for sx in (-0.195, 0.195):
        m.add_trapezoid_prism("cedar_warm", (0.022, 0.25), (0.022, 0.09), 0.075, center=(sx, 0.238, 0.0))
    m.add_cylinder("hardwood_dark", 0.014, 0.014, 0.39, n_seg=10, axis="x", center=(0.0, 0.262, 0.0))
    # Side brass bail carry handles + front brass lockplate
    for sx in (-1.0, 1.0):
        m.add_torus("brass_machined", 0.036, 0.006, n_maj=10, n_min=4, axis="x", arc0=math.pi, arc1=TAU, offset=(sx * 0.224, 0.135, 0.0))
    m.add_box("brass_machined", (0.068, 0.056, 0.010), center=(0.0, 0.115, 0.142))
    # Tempered steel chisels, rasps & hinged brass divider caliper laid in top tray
    for z_ch, x_off in ((-0.075, -0.02), (-0.035, 0.02), (0.055, -0.03)):
        m.add_cylinder("hardwood_dark", 0.013, 0.010, 0.11, n_seg=8, axis="x", center=(x_off - 0.09, 0.202, z_ch))
        m.add_box("bright_steel", (0.15, 0.007, 0.018), center=(x_off + 0.04, 0.198, z_ch))
    # Brass divider caliper on +Z side of tray
    m.add_cylinder("brass_machined", 0.016, 0.016, 0.010, n_seg=10, center=(0.09, 0.200, 0.085))
    m.add_box("brass_machined", (0.13, 0.006, 0.010), center=(0.03, 0.200, 0.068), rot=_rot_y(0.18))
    m.add_box("brass_machined", (0.13, 0.006, 0.010), center=(0.03, 0.200, 0.102), rot=_rot_y(-0.18))
    sk = m.normalize_to_envelope((0.46, 0.30, 0.28), _std_sockets(
        front_xyz=(0.0, 0.115, 0.145), top_xyz=(0.0, 0.275, 0.0), tie_xyz=(0.15, 0.12, 0.142),
    ))
    props.append(("guild_tool_chest", (0.46, 0.30, 0.28), m, sk))

    props.extend(_build_cargo_props_13_to_24())
    return props


def _build_cargo_props_13_to_24() -> List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]]:
    props: List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]] = []

    # 13. bronze_ingot_stack.glb ([0.38, 0.28, 0.22]): Pyramid stack of 5 trapezoidal cast-bronze ingots (2+2+1) strapped to a charred oak skid
    m = PropMeshBuilder("bronze_ingot_stack")
    # Charred oak pallet skid: 2 longitudinal runners + 4 cross deck planks + bronze corner tie rings
    for sz in (-0.095, 0.095):
        m.add_box("charred_oak", (0.375, 0.032, 0.042), center=(0.0, 0.016, sz))
    for xp in (-0.135, -0.045, 0.045, 0.135):
        m.add_box("charred_oak", (0.068, 0.018, 0.275), center=(xp, 0.041, 0.0))
    # 5 trapezoidal cast-bronze ingots: Layer 1 (2 along Z), Layer 2 (2 crosswise along X), Top (1 crowned)
    for sz in (-0.064, 0.064):
        m.add_trapezoid_prism("cast_bronze", (0.315, 0.106), (0.275, 0.082), 0.056, center=(0.0, 0.078, sz))
    for sx in (-0.075, 0.075):
        m.add_trapezoid_prism("cast_bronze", (0.118, 0.225), (0.094, 0.195), 0.054, center=(sx, 0.133, 0.0))
    m.add_trapezoid_prism("cast_bronze", (0.245, 0.108), (0.208, 0.082), 0.056, center=(0.0, 0.188, 0.0))
    # Foundry pour-boss medallions on top ingot + twin hemp/iron strapping bands + 4 skid corner rings
    for bx in (-0.055, 0.055):
        m.add_cylinder("cast_bronze", 0.022, 0.018, 0.008, n_seg=10, center=(bx, 0.218, 0.0))
    for sx in (-0.085, 0.085):
        m.add_torus("hemp_rope", 0.118, 0.009, n_maj=14, n_min=5, axis="x", scale_xz=(0.88, 1.15), offset=(sx, 0.115, 0.0))
    for sx in (-0.16, 0.16):
        for sz in (-0.115, 0.115):
            m.add_torus("oiled_iron", 0.016, 0.004, n_maj=8, n_min=4, axis="z", offset=(sx, 0.032, sz))
    m.add_box("charred_oak", (0.11, 0.055, 0.014), center=(0.0, 0.078, 0.134))
    sk = m.normalize_to_envelope((0.38, 0.28, 0.22), _std_sockets(
        front_xyz=(0.0, 0.078, 0.14), top_xyz=(0.0, 0.218, 0.0), tie_xyz=(0.085, 0.115, 0.135),
    ))
    props.append(("bronze_ingot_stack", (0.38, 0.28, 0.22), m, sk))

    # 14. kalamkari_cloth_bolt.glb ([0.52, 0.34, 0.28]): Trio of rolled indigo, madder-crimson & saffron woven textile bolts tied cleanly with neutral cord
    m = PropMeshBuilder("kalamkari_cloth_bolt")
    bolt_defs = [
        ("cloth_indigo", -0.082, 0.078, 0.078),
        ("cloth_madder", +0.082, 0.078, 0.078),
        ("cloth_saffron", 0.0, 0.200, 0.076),
    ]
    for tile_b, bz, by, br in bolt_defs:
        m.add_cylinder(tile_b, br, br, 0.485, n_seg=16, axis="x", center=(0.0, by, bz))
        # Turned hardwood spindle core ends peeking cleanly from each textile roll
        m.add_cylinder("cedar_warm", 0.022, 0.020, 0.518, n_seg=10, axis="x", center=(0.0, by, bz))
    # Folded fabric drape tail on top bolt + twin neutral ecru binding cords & front bow knot
    m.add_box("cloth_saffron", (0.28, 0.010, 0.095), center=(0.0, 0.152, 0.098), rot=_rot_x(0.62))
    for xp in (-0.135, 0.135):
        m.add_torus("hemp_rope", 0.138, 0.009, n_maj=16, n_min=5, axis="x", scale_xz=(0.94, 1.16), offset=(xp, 0.132, 0.0))
    m.add_ellipsoid("hemp_rope", (0.022, 0.016, 0.016), center=(0.135, 0.125, 0.162), n_seg=8, n_rings=4)
    sk = m.normalize_to_envelope((0.52, 0.34, 0.28), _std_sockets(
        front_xyz=(-0.03, 0.095, 0.162), top_xyz=(0.0, 0.276, 0.0), tie_xyz=(0.135, 0.125, 0.165),
    ))
    props.append(("kalamkari_cloth_bolt", (0.52, 0.34, 0.28), m, sk))

    # 15. goldroot_bundle.glb ([0.38, 0.30, 0.26]): Cedar drying tray & twine-bound bunches of knotted saffron-gold alpine medicinal rhizomes
    m = PropMeshBuilder("goldroot_bundle")
    # Slatted red-cedar drying tray with corner feet & side handles
    m.add_box("cedar_warm", (0.375, 0.068, 0.022), center=(0.0, 0.046, 0.138))
    m.add_box("cedar_warm", (0.375, 0.068, 0.022), center=(0.0, 0.046, -0.138))
    for sx in (-0.176, 0.176):
        m.add_box("cedar_warm", (0.022, 0.088, 0.296), center=(sx, 0.056, 0.0))
    for zp in (-0.09, -0.03, 0.03, 0.09):
        m.add_box("timber_stave", (0.35, 0.014, 0.038), center=(0.0, 0.020, zp))
    # 4 twine-bound bunches of knotted saffron-gold medicinal rhizomes
    bunch_z = (-0.072, 0.0, 0.072)
    for idx_b, bz in enumerate(bunch_z):
        by = 0.085 + (0.055 if idx_b == 1 else 0.0)
        for dy, dz, ang in ((-0.018, -0.016, 0.08), (0.018, 0.014, -0.10), (0.0, -0.020, 0.14)):
            pts_r = [(-0.135, by + dy, bz + dz), (-0.04, by + dy + 0.018, bz + dz + 0.01), (0.05, by + dy - 0.012, bz + dz - 0.01), (0.135, by + dy + 0.015, bz + dz)]
            m.add_polyline_tube("goldroot_rhizome", pts_r, radius=0.021, n_seg=7, taper_end=0.62)
            _ = ang
        m.add_ellipsoid("goldroot_rhizome", (0.032, 0.026, 0.028), center=(-0.09, by + 0.02, bz), n_seg=7, n_rings=4)
        m.add_torus("hemp_rope", 0.042, 0.007, n_maj=10, n_min=4, axis="x", offset=(0.0, by, bz))
    sk = m.normalize_to_envelope((0.38, 0.30, 0.26), _std_sockets(
        front_xyz=(0.0, 0.048, 0.148), top_xyz=(0.0, 0.21, 0.0), tie_xyz=(0.0, 0.14, 0.11),
    ))
    props.append(("goldroot_bundle", (0.38, 0.30, 0.26), m, sk))

    # 16. qiviut_fleece_bale.glb ([0.54, 0.44, 0.42]): Plump rawhide-lashed musk-ox qiviut underwool bale with sculpted warm umber-taupe fleece tufts
    m = PropMeshBuilder("qiviut_fleece_bale")
    m.add_ellipsoid("qiviut_fleece", (0.245, 0.195, 0.198), center=(0.0, 0.198, 0.0), n_seg=14, n_rings=7, wobble_seed=61, wobble_amp=0.07, flat_bottom=True)
    # Cloud-like puffed qiviut wool lock tufts bulging softly around rawhide diamond net
    tuft_pts = [
        (-0.15, 0.25, 0.12, 0.085), (0.0, 0.27, 0.13, 0.090), (0.15, 0.24, 0.12, 0.085),
        (-0.14, 0.25, -0.12, 0.085), (0.0, 0.27, -0.13, 0.090), (0.15, 0.24, -0.12, 0.085),
        (-0.12, 0.34, 0.0, 0.088), (0.12, 0.34, 0.0, 0.088), (0.0, 0.36, 0.0, 0.092),
    ]
    for tx, ty, tz, tr in tuft_pts:
        m.add_ellipsoid("qiviut_fleece", (tr, tr * 0.78, tr * 0.85), center=(tx, ty, tz), n_seg=8, n_rings=5)
    # Criss-cross rawhide thong lashing harness (strict 0.00 metalness!)
    for xp in (-0.135, 0.135):
        m.add_torus("rawhide_lash", 0.202, 0.011, n_maj=16, n_min=4, axis="x", scale_xz=(0.98, 1.02), offset=(xp, 0.205, 0.0))
    m.add_torus("rawhide_lash", 0.248, 0.011, n_maj=18, n_min=4, axis="y", scale_xz=(1.02, 0.82), offset=(0.0, 0.205, 0.0))
    m.add_box("buckskin_tan", (0.12, 0.085, 0.014), center=(0.0, 0.205, 0.206))
    sk = m.normalize_to_envelope((0.54, 0.44, 0.42), _std_sockets(
        front_xyz=(0.0, 0.205, 0.215), top_xyz=(0.0, 0.41, 0.0), tie_xyz=(0.135, 0.205, 0.205),
    ))
    props.append(("qiviut_fleece_bale", (0.54, 0.44, 0.42), m, sk))

    # 17. ancient_salvage_crate.glb ([0.48, 0.38, 0.30]): Slatted salvage crate packed with brushed alloy valve housings, copper busbars & verdigris conduit
    m = PropMeshBuilder("ancient_salvage_crate")
    # Slatted timber salvage crate frame
    m.add_box("timber_stave", (0.46, 0.024, 0.36), center=(0.0, 0.012, 0.0))
    for sx in (-0.215, 0.215):
        for sz in (-0.165, 0.165):
            m.add_box("hardwood_dark", (0.032, 0.235, 0.032), center=(sx, 0.122, sz))
    for sy in (0.065, 0.175):
        for sz in (-0.172, 0.172):
            m.add_box("timber_stave", (0.468, 0.036, 0.016), center=(0.0, sy, sz))
        for sx in (-0.222, 0.222):
            m.add_box("timber_stave", (0.016, 0.036, 0.368), center=(sx, sy, 0.0))
    # Packed pre-breach salvage: flanged brushed white-alloy valve body, copper busbars & verdigris bronze conduit
    m.add_cylinder("ancient_alloy", 0.068, 0.068, 0.18, n_seg=12, axis="z", center=(-0.085, 0.165, 0.0), rot=_rot_y(0.25))
    m.add_annulus("ancient_alloy", 0.042, 0.092, 0.215, 0.242, n_seg=14, offset=(-0.085, 0.0, 0.0))
    for bz_bus in (-0.055, 0.0, 0.055):
        m.add_box("copper_hammered", (0.24, 0.016, 0.028), center=(0.065, 0.195 + 0.015 * abs(bz_bus * 10), bz_bus), rot=_rot_z(0.18))
    m.add_torus("verdigris_bronze", 0.075, 0.024, n_maj=10, n_min=6, axis="z", arc0=0.0, arc1=0.65 * math.pi, offset=(0.095, 0.185, 0.02))
    m.add_box("timber_stave", (0.14, 0.09, 0.016), center=(0.0, 0.12, 0.182))
    sk = m.normalize_to_envelope((0.48, 0.38, 0.30), _std_sockets(
        front_xyz=(0.0, 0.12, 0.188), top_xyz=(-0.085, 0.25, 0.0), tie_xyz=(0.16, 0.175, 0.182),
    ))
    props.append(("ancient_salvage_crate", (0.48, 0.38, 0.30), m, sk))

    # 18. birch_tar_cask.glb ([0.36, 0.36, 0.44]): Pitch-blackened bark & willow-hooped keg sealed with resin bung & glossy dark tar drip
    m = PropMeshBuilder("birch_tar_cask")
    cask_prof = [
        (0.0, 0.0), (0.146, 0.0), (0.168, 0.10), (0.176, 0.22), (0.168, 0.34),
        (0.148, 0.432), (0.132, 0.432), (0.132, 0.405), (0.0, 0.405),
    ]
    m.add_lathe("charred_oak", cask_prof, n_seg=18)
    # 4 split-willow hoops + raised golden-amber resin bung + glossy dark birch-tar drips down front-side
    for hy, hr in ((0.055, 0.158), (0.145, 0.174), (0.295, 0.174), (0.390, 0.156)):
        m.add_torus("willow_wicker", hr, 0.010, n_maj=18, n_min=5, offset=(0.0, hy, 0.0))
    m.add_cylinder("resin_bung", 0.036, 0.030, 0.036, n_seg=12, center=(0.0, 0.422, 0.0))
    m.add_lathe("birch_tar_pitch", [(0.0, 0.406), (0.085, 0.408), (0.055, 0.415), (0.0, 0.416)], n_seg=12, offset=(0.02, 0.0, 0.03))
    # Sculpted glossy tar trickle down +Z/+X stave
    drip_pts = [(0.055, 0.415, 0.138), (0.068, 0.355, 0.156), (0.072, 0.275, 0.164), (0.068, 0.215, 0.162)]
    m.add_polyline_tube("birch_tar_pitch", drip_pts, radius=0.012, n_seg=6, taper_end=1.25)
    m.add_ellipsoid("birch_tar_pitch", (0.018, 0.024, 0.014), center=(0.068, 0.205, 0.162), n_seg=8, n_rings=4)
    sk = m.normalize_to_envelope((0.36, 0.36, 0.44), _std_sockets(
        front_xyz=(0.0, 0.22, 0.176), top_xyz=(0.0, 0.44, 0.0), tie_xyz=(-0.06, 0.295, 0.165),
    ))
    props.append(("birch_tar_cask", (0.36, 0.36, 0.44), m, sk))

    # 19. ivanchai_brick_bundle.glb ([0.36, 0.28, 0.24]): Stack of 4 embossed dark-fermented compressed tea bricks wrapped in bark & cord
    m = PropMeshBuilder("ivanchai_brick_bundle")
    # Pale silver-birch bark lower/mid belly band wrapping 4 stacked dark-fermented compressed tea bricks
    m.add_box("birch_bark_pale", (0.24, 0.228, 0.274), center=(0.0, 0.114, 0.0))
    for bi in range(4):
        by = 0.032 + bi * 0.052
        m.add_trapezoid_prism("ivanchai_brick", (0.348, 0.258), (0.338, 0.248), 0.048, center=(0.0, by, 0.0), rot=_rot_y(0.02 * ((bi % 2) * 2 - 1)))
    # Embossed scoring waffle bosses on top brick
    for gx in (-0.11, -0.038, 0.038, 0.11):
        for gz in (-0.055, 0.055):
            m.add_trapezoid_prism("ivanchai_brick", (0.058, 0.082), (0.048, 0.070), 0.012, center=(gx, 0.214, gz))
    # Cross-lashed hemp merchant cord + knot
    for xp in (-0.085, 0.085):
        m.add_box("hemp_rope", (0.016, 0.236, 0.278), center=(xp, 0.118, 0.0))
    m.add_box("hemp_rope", (0.356, 0.016, 0.278), center=(0.0, 0.118, 0.0))
    m.add_ellipsoid("hemp_rope", (0.022, 0.016, 0.016), center=(0.085, 0.118, 0.140), n_seg=8, n_rings=4)
    sk = m.normalize_to_envelope((0.36, 0.28, 0.24), _std_sockets(
        front_xyz=(0.0, 0.118, 0.140), top_xyz=(0.0, 0.222, 0.0), tie_xyz=(0.085, 0.118, 0.140),
    ))
    props.append(("ivanchai_brick_bundle", (0.36, 0.28, 0.24), m, sk))

    # 20. north_rim_amber_strongbox.glb ([0.36, 0.28, 0.22]): Fur-lined cedar barter tray displaying 5 glowing honey-cognac fossil amber nodules
    m = PropMeshBuilder("north_rim_amber_strongbox")
    # Chamfered northern cedar barter coffer/tray + corner brass/bone reinforcements + soft winter fur bedding
    m.add_trapezoid_prism("cedar_warm", (0.356, 0.276), (0.342, 0.262), 0.128, center=(0.0, 0.064, 0.0))
    m.add_box("hardwood_dark", (0.348, 0.022, 0.268), center=(0.0, 0.125, 0.0))
    # Plush pale-taupe winter fur lining bed
    for fx, fz in ((-0.09, -0.05), (0.09, -0.05), (-0.09, 0.05), (0.09, 0.05), (0.0, 0.0)):
        m.add_ellipsoid("winter_fur_lining", (0.088, 0.026, 0.068), center=(fx, 0.136, fz), n_seg=8, n_rings=4)
    # 5 glowing honey-cognac fossil amber nodules (roughness 0.30, rich faceted organic silhouettes!)
    amber_defs = [
        (0.0, 0.172, 0.0, (0.058, 0.046, 0.048), 81),
        (-0.098, 0.162, 0.042, (0.046, 0.038, 0.040), 82),
        (0.098, 0.164, 0.040, (0.048, 0.040, 0.042), 83),
        (-0.082, 0.162, -0.052, (0.045, 0.036, 0.038), 84),
        (0.084, 0.160, -0.050, (0.044, 0.036, 0.038), 85),
    ]
    for ax, ay, az, arad, sd in amber_defs:
        m.add_ellipsoid("amber_nodule", arad, center=(ax, ay, az), n_seg=10, n_rings=5, wobble_seed=sd, wobble_amp=0.11)
    for sx in (-1.0, 1.0):
        m.add_torus("rawhide_lash", 0.028, 0.006, n_maj=8, n_min=4, axis="x", offset=(sx * 0.174, 0.072, 0.0))
    sk = m.normalize_to_envelope((0.36, 0.28, 0.22), _std_sockets(
        front_xyz=(0.0, 0.070, 0.138), top_xyz=(0.0, 0.215, 0.0), tie_xyz=(0.12, 0.088, 0.136),
    ))
    props.append(("north_rim_amber_strongbox", (0.36, 0.28, 0.22), m, sk))

    # 21. placer_gold_pouch.glb ([0.30, 0.26, 0.20]): Buckskin barter poke resting on a flat slate pan beside raw stream placer gold nuggets
    m = PropMeshBuilder("placer_gold_pouch")
    # Flat dark-grey riffled prospector's slate pan on bottom resting plane
    pan_prof = [(0.0, 0.0), (0.118, 0.0), (0.145, 0.042), (0.132, 0.046), (0.106, 0.016), (0.0, 0.016)]
    m.add_lathe("slate_pan", pan_prof, n_seg=18, scale_xz=(1.04, 0.90))
    # Plump buckskin barter poke pouch on -X side of pan + rawhide drawstring cinch
    poke_prof = [(0.0, 0.016), (0.068, 0.018), (0.078, 0.065), (0.062, 0.125), (0.028, 0.155), (0.044, 0.192), (0.015, 0.198), (0.0, 0.190)]
    m.add_lathe("buckskin_tan", poke_prof, n_seg=14, lobe_fn=lambda th, _: 1.0 + 0.05 * math.cos(5.0 * th), offset=(-0.038, 0.0, 0.0))
    m.add_torus("rawhide_lash", 0.032, 0.006, n_maj=12, n_min=4, offset=(-0.038, 0.155, 0.0))
    # 7 gleaming raw stream placer gold nuggets (metallic 0.95!) clustered on +X side of slate pan
    nuggets = [
        (0.058, 0.034, 0.015, (0.028, 0.019, 0.023), 91),
        (0.088, 0.030, -0.022, (0.022, 0.016, 0.019), 92),
        (0.042, 0.028, -0.042, (0.021, 0.015, 0.018), 93),
        (0.076, 0.028, 0.048, (0.020, 0.014, 0.017), 94),
        (0.032, 0.028, 0.055, (0.017, 0.013, 0.015), 95),
        (0.068, 0.048, -0.005, (0.018, 0.014, 0.016), 96),
        (0.098, 0.028, 0.016, (0.016, 0.012, 0.014), 97),
    ]
    for nx, ny, nz, nrad, sd in nuggets:
        m.add_ellipsoid("placer_gold", nrad, center=(nx, ny, nz), n_seg=8, n_rings=5, wobble_seed=sd, wobble_amp=0.14)
    sk = m.normalize_to_envelope((0.30, 0.26, 0.20), _std_sockets(
        front_xyz=(-0.038, 0.085, 0.085), top_xyz=(-0.038, 0.195, 0.0), tie_xyz=(-0.038, 0.155, 0.042),
    ))
    props.append(("placer_gold_pouch", (0.30, 0.26, 0.20), m, sk))

    # 22. spiced_arrack_keg.glb ([0.38, 0.34, 0.36]): Horizontal brass-hooped oak spirit keg on chocks with waxed bung & stoneware tasting cup
    m = PropMeshBuilder("spiced_arrack_keg")
    # Twin notched hardwood saddle chocks + stretcher rail
    for sx in (-0.115, 0.115):
        m.add_trapezoid_prism("hardwood_dark", (0.042, 0.31), (0.038, 0.26), 0.095, center=(sx, 0.048, 0.0))
    m.add_box("hardwood_dark", (0.31, 0.024, 0.28), center=(0.0, 0.018, 0.0))
    # Horizontal bilged oak spirit keg along X + 4 bright brass hoops
    keg_prof = [(0.0, -0.175), (0.122, -0.175), (0.148, -0.085), (0.156, 0.0), (0.148, 0.085), (0.122, 0.175), (0.0, 0.175)]
    m.add_lathe("oak_keg", keg_prof, n_seg=18, axis="x", offset=(0.0, 0.192, -0.012))
    for hx, hr in ((-0.145, 0.134), (-0.065, 0.152), (0.065, 0.152), (0.145, 0.134)):
        m.add_torus("brass_machined", hr, 0.0085, n_maj=18, n_min=5, axis="x", offset=(hx, 0.192, -0.012))
    # Top crimson-waxed bung + front brass spigot tap + glazed stoneware tasting cup on front-right chock
    m.add_cylinder("cult_jimjam_wax", 0.024, 0.020, 0.026, n_seg=10, center=(0.0, 0.352, -0.012))
    m.add_cylinder("brass_machined", 0.014, 0.012, 0.055, n_seg=8, axis="z", center=(0.0, 0.192, 0.152))
    m.add_box("brass_machined", (0.038, 0.010, 0.010), center=(0.0, 0.214, 0.168))
    cup_prof = [(0.0, 0.030), (0.028, 0.030), (0.036, 0.095), (0.029, 0.095), (0.022, 0.042), (0.0, 0.042)]
    m.add_lathe("stoneware_glaze", cup_prof, n_seg=12, offset=(0.115, 0.0, 0.125))
    sk = m.normalize_to_envelope((0.38, 0.34, 0.36), _std_sockets(
        front_xyz=(0.0, 0.192, 0.155), top_xyz=(0.0, 0.358, -0.012), tie_xyz=(-0.065, 0.192, 0.148),
    ))
    props.append(("spiced_arrack_keg", (0.38, 0.34, 0.36), m, sk))

    # 23. talent_coffer.glb ([0.38, 0.28, 0.24]): Iron-and-silver bound treasury coffer slightly open showing stacked silver coin rolls
    m = PropMeshBuilder("talent_coffer")
    # Dark oak & oiled-iron coffer body + gleaming silver corner plates & front silver lockplate
    m.add_box("charred_oak", (0.358, 0.138, 0.258), center=(0.0, 0.069, 0.008), omit_top=True)
    m.add_box("velvet_plum", (0.328, 0.020, 0.228), center=(0.0, 0.118, 0.008))
    for sx in (-1.0, 1.0):
        m.add_box("oiled_iron", (0.028, 0.142, 0.266), center=(sx * 0.115, 0.071, 0.008))
        for sz in (-1.0, 1.0):
            m.add_box("coin_silver", (0.036, 0.142, 0.036), center=(sx * 0.168, 0.071, 0.008 + sz * 0.118))
    m.add_box("coin_silver", (0.076, 0.064, 0.012), center=(0.0, 0.082, 0.142))
    # Stacked gleaming silver coin rolls & coin stacks inside open coffer (metallic 0.92!)
    for rx in (-0.095, -0.032, 0.032, 0.095):
        m.add_cylinder("coin_silver", 0.024, 0.024, 0.165, n_seg=12, axis="z", center=(rx, 0.136, 0.012))
    for cx, cz, ch in ((-0.06, 0.065, 0.036), (0.05, 0.068, 0.042), (0.0, -0.035, 0.032)):
        m.add_cylinder("coin_silver", 0.022, 0.022, ch, n_seg=12, center=(cx, 0.136 + 0.5 * ch, cz))
    # Slightly open iron-and-silver vaulted treasury lid (~22 deg)
    lid_c = _rot_x(-0.36)
    m.add_trapezoid_prism("oiled_iron", (0.364, 0.262), (0.332, 0.225), 0.046, center=(0.0, 0.188, -0.008), rot=lid_c)
    for sx in (-0.115, 0.0, 0.115):
        m.add_box("coin_silver", (0.026, 0.050, 0.266), center=(sx, 0.190, -0.008), rot=lid_c)
    sk = m.normalize_to_envelope((0.38, 0.28, 0.24), _std_sockets(
        front_xyz=(0.0, 0.082, 0.145), top_xyz=(0.0, 0.218, -0.01), tie_xyz=(0.115, 0.085, 0.145),
        top_nrm=(0.0, 0.94, 0.34),
    ))
    props.append(("talent_coffer", (0.38, 0.28, 0.24), m, sk))

    # 24. rupee_purse.glb ([0.26, 0.22, 0.18]): Plump velvet-and-leather coin drawstring pouch with brass clasp & spilled gold/silver coins
    m = PropMeshBuilder("rupee_purse")
    # Folded tanned leather merchant counting pad on resting plane
    m.add_trapezoid_prism("buckskin_tan", (0.255, 0.215), (0.242, 0.202), 0.016, center=(0.0, 0.008, 0.0))
    # Plump velvet-and-leather pouch tilted forward slightly + brass clasp collar & gathered ruffled crown
    purse_prof = [
        (0.0, 0.014), (0.072, 0.016), (0.088, 0.055), (0.076, 0.105),
        (0.036, 0.136), (0.052, 0.168), (0.018, 0.176), (0.0, 0.168),
    ]
    m.add_lathe("velvet_plum", purse_prof, n_seg=16, lobe_fn=lambda th, _: 1.0 + 0.05 * math.cos(6.0 * th), rot=_rot_x(0.16), offset=(-0.018, 0.0, -0.018))
    m.add_torus("brass_machined", 0.040, 0.0075, n_maj=14, n_min=5, rot=_rot_x(0.16), offset=(-0.018, 0.132, 0.004))
    m.add_ellipsoid("brass_machined", (0.014, 0.012, 0.012), center=(-0.018, 0.126, 0.046), n_seg=8, n_rings=4)
    # Spilled stacks & loose gleaming gold & silver rupee coins (metallic 0.92!)
    coin_spills = [
        ("coin_gold", 0.048, 0.028, 0.042, 0.020, 0.024, 0.0),
        ("coin_silver", 0.078, 0.024, 0.012, 0.019, 0.016, 0.0),
        ("coin_gold", 0.015, 0.022, 0.068, 0.019, 0.012, 0.12),
        ("coin_silver", -0.032, 0.021, 0.072, 0.018, 0.010, -0.15),
        ("coin_gold", 0.065, 0.020, 0.068, 0.018, 0.008, 0.08),
        ("coin_gold", 0.036, 0.020, 0.012, 0.018, 0.008, -0.22),
    ]
    for c_tile, cx, cy, cz, cr, ch, tilt in coin_spills:
        m.add_cylinder(c_tile, cr, cr, ch, n_seg=12, center=(cx, cy, cz), rot=_rot_z(tilt))
    sk = m.normalize_to_envelope((0.26, 0.22, 0.18), _std_sockets(
        front_xyz=(-0.018, 0.075, 0.075), top_xyz=(-0.018, 0.172, -0.005), tie_xyz=(-0.018, 0.126, 0.052),
    ))
    props.append(("rupee_purse", (0.26, 0.22, 0.18), m, sk))

    # 25. frankincense_resin_sack.glb ([0.46, 0.40, 0.36]): Stitched palm-matting & burlap camel sack with open/tied golden-white frankincense tear neck
    m = PropMeshBuilder("frankincense_resin_sack")
    # Outer stitched Catch-Bowl palm-matting camel protective cradle wrapping base & lower flanks
    mat_cradle = [
        (0.0, 0.0), (0.185, 0.0), (0.226, 0.055), (0.232, 0.145),
        (0.212, 0.215), (0.194, 0.215), (0.175, 0.04), (0.0, 0.04),
    ]
    m.add_lathe("palm_matting", mat_cradle, n_seg=14, scale_xz=(1.0, 0.87), lobe_fn=lambda th, _: 1.0 + 0.025 * math.cos(4.0 * th))
    # Plump inner sewn burlap sack rising to rolled open/cinched neck cuff
    in_sack = [
        (0.165, 0.035), (0.214, 0.12), (0.198, 0.215), (0.152, 0.268),
        (0.172, 0.302), (0.146, 0.318), (0.122, 0.278),
    ]
    m.add_lathe("burlap_natural", in_sack, n_seg=14, scale_xz=(1.0, 0.86), lobe_fn=lambda th, y: 1.0 + (0.04 * math.cos(6.0 * th) if y > 0.22 else 0.02 * math.cos(4.0 * th)))
    # Stitched hemp belly-bands, neck tie-cord & camel-loading ear lugs
    for hy, hr in ((0.120, 0.226), (0.208, 0.212), (0.270, 0.155)):
        m.add_torus("hemp_rope", hr, 0.0085, n_maj=12, n_min=4, scale_xz=(1.0, 0.87), offset=(0.0, hy, 0.0))
    for sx in (-1.0, 1.0):
        m.add_ellipsoid("palm_matting", (0.042, 0.048, 0.028), center=(sx * 0.168, 0.308, 0.0), n_seg=7, n_rings=4, rot=_rot_z(-sx * 0.42))
    # Brimming mound & sculpted droplets of golden-white hojari frankincense tears at open neck
    m.add_lathe("frankincense_tears", [(0.132, 0.278), (0.108, 0.318), (0.058, 0.348), (0.0, 0.358)], n_seg=12, scale_xz=(1.0, 0.86))
    for k in range(6):
        a = k * 2.39996
        rr = 0.024 + (k % 3) * 0.030
        ty = 0.346 - rr * 0.26
        m.add_ellipsoid("frankincense_tears", (0.022, 0.016, 0.018), center=(rr * math.cos(a), ty, rr * 0.86 * math.sin(a)), n_seg=6, n_rings=3, wobble_seed=30 + k, wobble_amp=0.12)
    sk = m.normalize_to_envelope((0.46, 0.40, 0.36), _std_sockets(
        front_xyz=(0.0, 0.155, 0.195), top_xyz=(0.0, 0.352, 0.0), tie_xyz=(0.0, 0.270, 0.142),
        front_nrm=(0.0, 0.08, 1.0),
    ))
    props.append(("frankincense_resin_sack", (0.46, 0.40, 0.36), m, sk))

    # 26. petroleum_naphtha_drum.glb ([0.42, 0.42, 0.48]): Ribbed dark-olive Locus riveted naphtha drum w/ brass flame-arrestor bung
    m = PropMeshBuilder("petroleum_naphtha_drum")
    drum_prof = [
        (0.0, 0.0), (0.196, 0.0), (0.204, 0.025), (0.196, 0.05),
        (0.196, 0.43), (0.204, 0.455), (0.196, 0.472), (0.182, 0.472), (0.182, 0.452), (0.0, 0.452),
    ]
    m.add_lathe("olive_naphtha_drum", drum_prof, n_seg=20)
    for hy in (0.155, 0.320):
        m.add_torus("brass_machined", 0.198, 0.012, n_maj=20, n_min=5, offset=(0.0, hy, 0.0))
    # Brass flame-arrestor bung & breather plug + front stencil placard
    m.add_cylinder("brass_machined", 0.034, 0.030, 0.028, n_seg=12, center=(-0.065, 0.466, 0.02))
    m.add_cylinder("copper_hammered", 0.018, 0.016, 0.022, n_seg=10, center=(+0.072, 0.463, -0.03))
    m.add_box("cult_geom_strata", (0.15, 0.11, 0.012), center=(0.0, 0.238, 0.198))
    sk = m.normalize_to_envelope((0.42, 0.42, 0.48), _std_sockets(
        front_xyz=(0.0, 0.238, 0.206), top_xyz=(0.0, 0.465, 0.0), tie_xyz=(0.095, 0.320, 0.185),
        include_short_aliases=True,
    ))
    props.append(("petroleum_naphtha_drum", (0.42, 0.42, 0.48), m, sk))

    # 27. bitumen_pitch_keg.glb ([0.40, 0.40, 0.44]): Coopered tar-stave pitch barrel w/ glossy black bitumen seep crest & wooden spatula
    m = PropMeshBuilder("bitumen_pitch_keg")
    pk_prof = [
        (0.0, 0.0), (0.162, 0.0), (0.192, 0.12), (0.198, 0.22), (0.188, 0.34),
        (0.168, 0.415), (0.152, 0.415), (0.152, 0.382), (0.0, 0.382),
    ]
    m.add_lathe("charred_oak", pk_prof, n_seg=14)
    for hy, hr in ((0.065, 0.175), (0.175, 0.196), (0.310, 0.192), (0.395, 0.174)):
        m.add_torus("willow_wicker", hr, 0.010, n_maj=14, n_min=4, offset=(0.0, hy, 0.0))
    # Glistening domed bitumen pitch pool + overflow drip down stave + wooden pitch paddle
    m.add_lathe("bitumen_seep", [(0.150, 0.382), (0.125, 0.418), (0.055, 0.436), (0.0, 0.440)], n_seg=12)
    m.add_polyline_tube("bitumen_seep", [(0.075, 0.412, 0.145), (0.088, 0.335, 0.184), (0.092, 0.245, 0.194)], radius=0.013, n_seg=5, taper_end=1.3)
    m.add_box("cedar_warm", (0.036, 0.18, 0.012), center=(-0.055, 0.412, -0.035), rot=_rot_z(0.32))
    sk = m.normalize_to_envelope((0.40, 0.40, 0.44), _std_sockets(
        front_xyz=(0.0, 0.22, 0.198), top_xyz=(0.0, 0.436, 0.0), tie_xyz=(-0.075, 0.310, 0.182),
        include_short_aliases=True,
    ))
    props.append(("bitumen_pitch_keg", (0.40, 0.40, 0.44), m, sk))

    # 28. rare_earth_carboy_crate.glb ([0.48, 0.44, 0.46]): Slatted cushioned wooden acid-carboy crate cradling a blown-glass leach carboy
    m = PropMeshBuilder("rare_earth_carboy_crate")
    m.add_box("hardwood_dark", (0.46, 0.024, 0.42), center=(0.0, 0.012, 0.0))
    for sx in (-0.218, 0.218):
        for sz in (-0.198, 0.198):
            m.add_box("hardwood_dark", (0.034, 0.31, 0.034), center=(sx, 0.165, sz))
    for sy in (0.085, 0.195, 0.295):
        for sz in (-0.206, 0.206):
            m.add_box("timber_stave", (0.472, 0.036, 0.016), center=(0.0, sy, sz))
        for sx in (-0.226, 0.226):
            m.add_box("timber_stave", (0.016, 0.036, 0.432), center=(sx, sy, 0.0))
    # Plaited straw shock-cushion + bulbous green-amber blown-glass rare-earth acid carboy w/ porcelain/wax stopper
    m.add_torus("frostoat_straw", 0.145, 0.045, n_maj=14, n_min=6, offset=(0.0, 0.105, 0.0))
    cb_prof = [
        (0.0, 0.055), (0.125, 0.065), (0.172, 0.165), (0.168, 0.275),
        (0.095, 0.355), (0.044, 0.395), (0.052, 0.430), (0.038, 0.435), (0.0, 0.435),
    ]
    m.add_lathe("carboy_acid_glass", cb_prof, n_seg=16)
    m.add_cylinder("porcelain_glaze", 0.036, 0.030, 0.035, n_seg=10, center=(0.0, 0.445, 0.0))
    m.add_torus("hemp_rope", 0.048, 0.008, n_maj=12, n_min=4, offset=(0.0, 0.405, 0.0))
    sk = m.normalize_to_envelope((0.48, 0.44, 0.46), _std_sockets(
        front_xyz=(0.0, 0.195, 0.216), top_xyz=(0.0, 0.458, 0.0), tie_xyz=(0.18, 0.295, 0.214),
        include_short_aliases=True,
    ))
    props.append(("rare_earth_carboy_crate", (0.48, 0.44, 0.46), m, sk))

    # 29. machine_wax_ingot_crate.glb ([0.50, 0.38, 0.30]): Open-top Siphon/Yuni crate packed w/ 6 golden-amber `machine-wax` ingots
    m = PropMeshBuilder("machine_wax_ingot_crate")
    m.add_box("cedar_warm", (0.48, 0.024, 0.36), center=(0.0, 0.012, 0.0))
    for sz in (-0.172, 0.172):
        m.add_box("cedar_warm", (0.495, 0.185, 0.024), center=(0.0, 0.105, sz))
    for sx in (-0.236, 0.236):
        m.add_box("hardwood_dark", (0.026, 0.205, 0.372), center=(sx, 0.115, 0.0))
        m.add_torus("hemp_rope", 0.042, 0.009, n_maj=10, n_min=4, axis="x", arc0=math.pi, arc1=TAU, offset=(sx * 1.04, 0.145, 0.0))
    # 6 trapezoidal golden-amber Siphon `machine-wax` ingots stacked in two courses reaching y = 0.30 m
    for ix in (-0.135, 0.0, 0.135):
        for iz in (-0.075, 0.075):
            m.add_trapezoid_prism("machine_wax_block", (0.122, 0.132), (0.102, 0.112), 0.095, center=(ix, 0.145, iz))
    for ix in (-0.075, 0.075):
        m.add_trapezoid_prism("machine_wax_block", (0.126, 0.235), (0.104, 0.205), 0.092, center=(ix, 0.242, 0.0))
    sk = m.normalize_to_envelope((0.50, 0.38, 0.30), _std_sockets(
        front_xyz=(0.0, 0.105, 0.186), top_xyz=(0.075, 0.292, 0.0), tie_xyz=(0.19, 0.165, 0.184),
        include_short_aliases=True,
    ))
    props.append(("machine_wax_ingot_crate", (0.50, 0.38, 0.30), m, sk))

    # 30. lodestone_cushioned_basket.glb ([0.46, 0.44, 0.36] — STRICT 0.00 FERROUS IRON/STEEL!):
    #     Plaited golden `fluxgrass` & thick cork-oak cushioned basket w/ cast tin-bronze rings & nephrite jade keepers cradling lodestone
    m = PropMeshBuilder("lodestone_cushioned_basket")
    bsk_prof = [
        (0.0, 0.0), (0.175, 0.0), (0.218, 0.085), (0.228, 0.215),
        (0.215, 0.255), (0.182, 0.255), (0.172, 0.135), (0.0, 0.135),
    ]
    m.add_lathe("compass_fluxgrass", bsk_prof, n_seg=18, scale_xz=(1.0, 0.95))
    # Thick cork-oak inner isolation ring & base bumpers + 4 cast tin-bronze lifting rings (0.00 iron!)
    m.add_torus("compass_cork_oak", 0.178, 0.036, n_maj=16, n_min=6, scale_xz=(1.0, 0.95), offset=(0.0, 0.225, 0.0))
    for sx in (-1.0, 1.0):
        m.add_torus("cast_bronze", 0.038, 0.009, n_maj=10, n_min=5, axis="x", offset=(sx * 0.222, 0.185, 0.0))
    # Faceted dark natural lodestone mineral boulder nestled on cork-oak pads + twin green nephrite flux-keeper bars!
    m.add_ellipsoid("lodestone_mineral", (0.125, 0.105, 0.115), center=(0.0, 0.245, 0.0), n_seg=12, n_rings=6, wobble_seed=108, wobble_amp=0.11)
    for sz_k in (-0.085, 0.085):
        m.add_box("compass_nephrite", (0.21, 0.026, 0.032), center=(0.0, 0.295, sz_k))
    m.add_box("compass_cork_oak", (0.13, 0.075, 0.016), center=(0.0, 0.145, 0.212))
    sk = m.normalize_to_envelope((0.46, 0.44, 0.36), _std_sockets(
        front_xyz=(0.0, 0.145, 0.218), top_xyz=(0.0, 0.348, 0.0), tie_xyz=(0.155, 0.225, 0.165),
        include_short_aliases=True,
    ))
    props.append(("lodestone_cushioned_basket", (0.46, 0.44, 0.36), m, sk))

    # 31. superconductor_cryo_case.glb ([0.52, 0.38, 0.32]): White Ancient-metal & cryo-elastomer Dewar transit case w/ cyan sight-port
    m = PropMeshBuilder("superconductor_cryo_case")
    m.add_trapezoid_prism("cryo_elastomer", (0.51, 0.37), (0.49, 0.35), 0.20, center=(0.0, 0.10, 0.0))
    # Ribbed white Ancient-metal vaulted cryo-vessel lid + copper busbar feedthroughs + cyan optical sight-dome
    m.add_cylinder("white_ancient_metal", 0.145, 0.145, 0.46, n_seg=16, axis="x", center=(0.0, 0.195, 0.0))
    for rx in (-0.18, -0.06, 0.06, 0.18):
        m.add_torus("white_ancient_metal", 0.150, 0.012, n_maj=16, n_min=5, axis="x", offset=(rx, 0.195, 0.0))
    m.add_cylinder("optical_cyan_glass", 0.052, 0.046, 0.026, n_seg=12, center=(0.0, 0.308, 0.0))
    for sx in (-0.14, 0.14):
        m.add_cylinder("copper_hammered", 0.022, 0.018, 0.052, n_seg=10, center=(sx, 0.296, -0.06))
        m.add_box("brass_machined", (0.036, 0.085, 0.018), center=(sx, 0.135, 0.182))
    sk = m.normalize_to_envelope((0.52, 0.38, 0.32), _std_sockets(
        front_xyz=(0.0, 0.135, 0.186), top_xyz=(0.0, 0.318, 0.0), tie_xyz=(0.14, 0.165, 0.186),
        include_short_aliases=True,
    ))
    props.append(("superconductor_cryo_case", (0.52, 0.38, 0.32), m, sk))

    # 32. spinner_cord_cable_reel.glb ([0.46, 0.42, 0.44]): Hardwood chock-cradle & flanged spool wound w/ Loom-Chasm `spinner-cord`
    m = PropMeshBuilder("spinner_cord_cable_reel")
    for sx in (-0.175, 0.175):
        m.add_box("hardwood_dark", (0.048, 0.055, 0.40), center=(sx, 0.028, 0.0))
        m.add_trapezoid_prism("hardwood_dark", (0.046, 0.24), (0.042, 0.10), 0.19, center=(sx, 0.145, 0.0))
    # Horizontal flanged hardwood spool + multi-turn ribbed `spinner-cord` lathe windings + bronze axle bearings
    m.add_cylinder("brass_machined", 0.034, 0.034, 0.44, n_seg=10, axis="x", center=(0.0, 0.235, 0.0))
    for sx_f in (-0.145, 0.145):
        m.add_cylinder("cedar_warm", 0.198, 0.198, 0.028, n_seg=16, axis="x", center=(sx_f, 0.235, 0.0))
        m.add_torus("cast_bronze", 0.196, 0.009, n_maj=16, n_min=4, axis="x", offset=(sx_f, 0.235, 0.0))
    wind_prof = [(0.144 + 0.014 * ((k % 2) * 2 - 1), -0.132 + 0.264 * (k / 12.0)) for k in range(13)]
    m.add_lathe("spinner_cord_cable", wind_prof, n_seg=16, axis="x", offset=(0.0, 0.235, 0.0))
    m.add_box("cedar_warm", (0.14, 0.075, 0.016), center=(0.0, 0.085, 0.198))
    sk = m.normalize_to_envelope((0.46, 0.42, 0.44), _std_sockets(
        front_xyz=(0.0, 0.085, 0.205), top_xyz=(0.0, 0.405, 0.0), tie_xyz=(0.145, 0.235, 0.198),
        include_short_aliases=True,
    ))
    props.append(("spinner_cord_cable_reel", (0.46, 0.42, 0.44), m, sk))

    # 33. electrics_dynamo_crate.glb ([0.54, 0.42, 0.38]): Bolted slatted crate housing a copper-wound dynamo armature & porcelain standoffs
    m = PropMeshBuilder("electrics_dynamo_crate")
    m.add_box("hardwood_dark", (0.52, 0.028, 0.40), center=(0.0, 0.014, 0.0))
    for sx in (-0.245, 0.245):
        for sz in (-0.185, 0.185):
            m.add_box("hardwood_dark", (0.036, 0.33, 0.036), center=(sx, 0.18, sz))
    for sy in (0.095, 0.285):
        for sz in (-0.195, 0.195):
            m.add_box("timber_stave", (0.532, 0.042, 0.018), center=(0.0, sy, sz))
        for sx in (-0.255, 0.255):
            m.add_box("timber_stave", (0.018, 0.042, 0.412), center=(sx, sy, 0.0))
    # Cast-iron/steel dynamo stator yoke + dense copper armature coils + brass commutator + 2 white-porcelain terminals
    m.add_cylinder("oiled_iron", 0.135, 0.135, 0.24, n_seg=16, axis="x", center=(-0.03, 0.185, 0.0))
    m.add_cylinder("copper_hammered", 0.115, 0.115, 0.31, n_seg=16, axis="x", center=(-0.02, 0.185, 0.0))
    m.add_cylinder("brass_machined", 0.068, 0.068, 0.085, n_seg=14, axis="x", center=(+0.155, 0.185, 0.0))
    for sz_p in (-0.075, 0.075):
        for rb in range(3):
            m.add_cylinder("porcelain_glaze", 0.032, 0.024, 0.028, n_seg=10, center=(-0.06, 0.315 + rb * 0.022, sz_p))
    sk = m.normalize_to_envelope((0.54, 0.42, 0.38), _std_sockets(
        front_xyz=(0.0, 0.185, 0.205), top_xyz=(-0.03, 0.365, 0.0), tie_xyz=(0.21, 0.285, 0.204),
        include_short_aliases=True,
    ))
    props.append(("electrics_dynamo_crate", (0.54, 0.42, 0.38), m, sk))

    # --- CLUSTER 2 CARGO PROPS (5: saltrice, ostrich_plume, emerald_turquoise, saffron_lichen, date_dragonblood) ---

    # 34. saltrice_reed_sack.glb ([0.44, 0.38, 0.46]): Plaited totora-reed & awayo-banded abyssal saltrice sack
    m = PropMeshBuilder("saltrice_reed_sack")
    sr_prof = [
        (0.0, 0.0), (0.172, 0.0), (0.214, 0.08), (0.222, 0.20),
        (0.204, 0.32), (0.162, 0.38), (0.184, 0.42), (0.148, 0.43), (0.125, 0.38),
    ]
    m.add_lathe("reed_mat", sr_prof, n_seg=18, scale_xz=(1.0, 0.86), lobe_fn=lambda th, _: 1.0 + 0.03 * math.cos(5.0 * th))
    m.add_annulus("cult_reedlake_awayo", 0.205, 0.224, 0.165, 0.235, n_seg=18, scale_xz=(1.0, 0.86))
    for hy, hr in ((0.105, 0.218), (0.375, 0.166)):
        m.add_torus("palm_bast_cord", hr, 0.009, n_maj=16, n_min=5, scale_xz=(1.0, 0.86), offset=(0.0, hy, 0.0))
    m.add_lathe("saltrice_grain", [(0.132, 0.38), (0.108, 0.425), (0.054, 0.452), (0.0, 0.460)], n_seg=14, scale_xz=(1.0, 0.86))
    for sx in (-1.0, 1.0):
        m.add_ellipsoid("reed_mat", (0.042, 0.048, 0.028), center=(sx * 0.162, 0.422, 0.0), n_seg=8, n_rings=4, rot=_rot_z(-sx * 0.38))
    sk = m.normalize_to_envelope((0.44, 0.38, 0.46), _std_sockets(
        front_xyz=(0.0, 0.20, 0.192), top_xyz=(0.0, 0.455, 0.0), tie_xyz=(0.0, 0.375, 0.152),
        include_short_aliases=True,
    ))
    props.append(("saltrice_reed_sack", (0.44, 0.38, 0.46), m, sk))

    # 35. ostrich_plume_case_bale.glb ([0.54, 0.36, 0.34] — STRICT 0 GOLDEN FEATHERS!): Coyote Outlands ostrich-plume transit case
    m = PropMeshBuilder("ostrich_plume_case_bale")
    m.add_trapezoid_prism("cedar_warm", (0.525, 0.345), (0.510, 0.332), 0.145, center=(0.0, 0.073, 0.010))
    m.add_box("cult_coyote_kilim", (0.485, 0.022, 0.305), center=(0.0, 0.142, 0.010))
    # Layered ivory-white, charcoal-tipped & terracotta-dyed ostrich plumes (`0` golden/yellow feathers!)
    plume_defs = [
        ("ostrich_plume_ivory", -0.09, 0.175, -0.05, 0.16, 0.045, 0.055, 0.10),
        ("ostrich_plume_charcoal", +0.02, 0.182, 0.00, 0.17, 0.042, 0.055, -0.08),
        ("ostrich_plume_ivory", -0.04, 0.195, +0.05, 0.16, 0.044, 0.052, 0.06),
        ("ostrich_plume_terracotta", +0.08, 0.188, -0.03, 0.15, 0.040, 0.050, -0.12),
        ("ostrich_plume_ivory", 0.00, 0.212, +0.01, 0.18, 0.045, 0.058, 0.02),
    ]
    for pt, px, py, pz, rx_p, ry_p, rz_p, pang in plume_defs:
        m.add_ellipsoid(pt, (rx_p, ry_p, rz_p), center=(px, py, pz), n_seg=10, n_rings=5, rot=_rot_y(pang) @ _rot_z(0.12))
    # Propped slatted buckskin-and-cedar lid + bronze corner clasps
    lid_o = _rot_x(-0.42)
    m.add_box("cedar_warm", (0.520, 0.026, 0.335), center=(0.0, 0.245, -0.018), rot=lid_o)
    for sx in (-0.17, 0.17):
        m.add_box("buckskin_tan", (0.030, 0.150, 0.348), center=(sx, 0.076, 0.010))
        m.add_box("cast_bronze", (0.038, 0.046, 0.014), center=(sx, 0.088, 0.182))
    sk = m.normalize_to_envelope((0.54, 0.36, 0.34), _std_sockets(
        front_xyz=(0.0, 0.085, 0.180), top_xyz=(0.0, 0.275, -0.02), tie_xyz=(0.17, 0.088, 0.182),
        top_nrm=(0.0, 0.91, 0.41), include_short_aliases=True,
    ))
    props.append(("ostrich_plume_case_bale", (0.54, 0.36, 0.34), m, sk))

    # 36. emerald_turquoise_ore_box.glb ([0.46, 0.36, 0.28]): Bronze-strapped Kām-Hau schist, hexagonal emerald & turquoise ore box
    m = PropMeshBuilder("emerald_turquoise_ore_box")
    m.add_trapezoid_prism("hardwood_dark", (0.448, 0.348), (0.428, 0.330), 0.178, center=(0.0, 0.089, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("cast_bronze", (0.038, 0.182, 0.038), center=(sx * 0.208, 0.092, sz * 0.158))
        m.add_torus("hemp_rope", 0.042, 0.009, n_maj=10, n_min=4, axis="x", arc0=math.pi, arc1=TAU, offset=(sx * 0.222, 0.115, 0.0))
    # Dark mica-schist bed + 5 hexagonal emerald prisms + 4 turquoise nodules!
    for ox, oz, sd in ((-0.10, -0.04, 101), (0.09, -0.03, 102), (0.0, 0.05, 103), (-0.08, 0.06, 104), (0.10, 0.05, 105)):
        m.add_ellipsoid("schist_matrix", (0.082, 0.045, 0.068), center=(ox, 0.172, oz), n_seg=8, n_rings=4, wobble_seed=sd)
    for ex, ey, ez, er, eh, etilt in (
        (-0.06, 0.218, 0.01, 0.032, 0.095, 0.28),
        (0.05, 0.224, -0.02, 0.035, 0.105, -0.22),
        (0.01, 0.212, 0.06, 0.028, 0.082, 0.35),
        (-0.12, 0.205, -0.04, 0.026, 0.075, -0.32),
    ):
        m.add_cylinder("emerald_crystal", er, er * 0.85, eh, n_seg=6, smooth=False, center=(ex, ey, ez), rot=_rot_z(etilt))
    for tx, tz in ((-0.02, -0.06), (0.11, 0.04), (-0.11, 0.05)):
        m.add_ellipsoid("cult_kimr_turquoise", (0.040, 0.032, 0.034), center=(tx, 0.204, tz), n_seg=8, n_rings=5, wobble_seed=111)
    m.add_box("cedar_warm", (0.14, 0.078, 0.014), center=(0.0, 0.092, 0.172))
    sk = m.normalize_to_envelope((0.46, 0.36, 0.28), _std_sockets(
        front_xyz=(0.0, 0.092, 0.178), top_xyz=(0.05, 0.272, -0.02), tie_xyz=(0.16, 0.115, 0.172),
        include_short_aliases=True,
    ))
    props.append(("emerald_turquoise_ore_box", (0.46, 0.36, 0.28), m, sk))

    # 37. saffron_lichen_dye_bale.glb ([0.48, 0.38, 0.34]): Divided wicker-and-burlap dyer's double pannier of saffron & orchil lichen
    m = PropMeshBuilder("saffron_lichen_dye_bale")
    m.add_trapezoid_prism("willow_wicker", (0.465, 0.365), (0.478, 0.376), 0.225, center=(0.0, 0.113, 0.0))
    m.add_box("cedar_warm", (0.024, 0.245, 0.368), center=(0.0, 0.125, 0.0))
    m.add_torus("willow_wicker", 0.228, 0.014, n_maj=18, n_min=5, scale_xz=(1.04, 0.82), offset=(0.0, 0.225, 0.0))
    # Left bay: vivid crimson-orange saffron stigma cakes; Right bay: purple-violet orchil dye-lichen rosettes
    for sz_d in (-0.065, 0.065):
        m.add_ellipsoid("saffron_stigma", (0.098, 0.068, 0.088), center=(-0.115, 0.258, sz_d), n_seg=10, n_rings=5, wobble_seed=121)
        m.add_ellipsoid("orchil_lichen", (0.102, 0.072, 0.090), center=(+0.115, 0.262, sz_d), n_seg=10, n_rings=5, wobble_seed=122)
    m.add_ellipsoid("saffron_stigma", (0.085, 0.058, 0.078), center=(-0.110, 0.302, 0.0), n_seg=9, n_rings=4)
    m.add_ellipsoid("orchil_lichen", (0.088, 0.060, 0.080), center=(+0.110, 0.305, 0.0), n_seg=9, n_rings=4)
    m.add_box("burlap_natural", (0.14, 0.085, 0.014), center=(0.0, 0.125, 0.186))
    sk = m.normalize_to_envelope((0.48, 0.38, 0.34), _std_sockets(
        front_xyz=(0.0, 0.125, 0.192), top_xyz=(-0.11, 0.332, 0.0), tie_xyz=(0.14, 0.225, 0.188),
        include_short_aliases=True,
    ))
    props.append(("saffron_lichen_dye_bale", (0.48, 0.38, 0.34), m, sk))

    # 38. date_dragonblood_fardel.glb ([0.48, 0.38, 0.36]): Stitched palm-frond fardel of pressed date-paste blocks & dragon's-blood resin
    m = PropMeshBuilder("date_dragonblood_fardel")
    m.add_ellipsoid("palm_matting", (0.235, 0.135, 0.185), center=(0.0, 0.135, 0.0), n_seg=16, n_rings=6, flat_bottom=True)
    # Pressed glossy date-paste loaf bricks on -X + stoppered stoneware jarlet overflowing w/ crimson dragon's-blood resin tears on +X
    for iy, dy in enumerate((0.225, 0.285)):
        m.add_trapezoid_prism("date_paste_amber", (0.195, 0.225), (0.178, 0.205), 0.058, center=(-0.078, dy, 0.0), rot=_rot_y(0.06 * iy))
    jar_p = [(0.0, 0.19), (0.078, 0.195), (0.098, 0.265), (0.072, 0.325), (0.082, 0.348), (0.0, 0.348)]
    m.add_lathe("stoneware_glaze", jar_p, n_seg=14, offset=(0.108, 0.0, 0.0))
    for rx_t, rz_t in ((0.08, 0.04), (0.13, -0.03), (0.10, 0.0), (0.06, -0.05)):
        m.add_ellipsoid("dragonblood_resin", (0.026, 0.022, 0.024), center=(rx_t, 0.350, rz_t), n_seg=8, n_rings=4)
    for xp in (-0.125, 0.108):
        m.add_torus("palm_bast_cord", 0.175, 0.010, n_maj=16, n_min=4, axis="x", scale_xz=(0.92, 1.05), offset=(xp, 0.165, 0.0))
    sk = m.normalize_to_envelope((0.48, 0.38, 0.36), _std_sockets(
        front_xyz=(0.0, 0.135, 0.188), top_xyz=(-0.078, 0.322, 0.0), tie_xyz=(0.108, 0.165, 0.182),
        include_short_aliases=True,
    ))
    props.append(("date_dragonblood_fardel", (0.48, 0.38, 0.36), m, sk))

    # --- CLUSTER 3 CARGO PROPS (6: spider_silk_hawser_reel, mineral_pigment_tus_pack, korona_reagent_herb_bale,
    #     canyon_poison_and_plum_gourds, combtree_honey_wax_firkin, ironwood_arena_beast_cage) ---

    # 39. spider_silk_hawser_reel.glb ([0.48, 0.42, 0.44]): Carved hardwood & bone spool of Golden-Cable & Gossamer spider silk
    m = PropMeshBuilder("spider_silk_hawser_reel")
    for sx in (-0.185, 0.185):
        m.add_box("hardwood_dark", (0.046, 0.052, 0.405), center=(sx, 0.026, 0.0))
        m.add_trapezoid_prism("cedar_warm", (0.044, 0.25), (0.040, 0.10), 0.195, center=(sx, 0.148, 0.0))
    m.add_cylinder("cult_kimr_bone", 0.032, 0.032, 0.455, n_seg=10, axis="x", center=(0.0, 0.238, 0.0))
    for sx_f in (-0.148, 0.148):
        m.add_cylinder("hardwood_dark", 0.198, 0.198, 0.026, n_seg=16, axis="x", center=(sx_f, 0.238, 0.0))
        m.add_torus("cult_kimr_bone", 0.196, 0.008, n_maj=16, n_min=4, axis="x", offset=(sx_f, 0.238, 0.0))
    silk_prof = [(0.146 + 0.015 * ((k % 2) * 2 - 1), -0.134 + 0.268 * (k / 12.0)) for k in range(13)]
    m.add_lathe("golden_spider_silk", silk_prof, n_seg=18, axis="x", offset=(0.0, 0.238, 0.0))
    # Draped pearlescent white Gossamer inspection hank over +X/+Z flange
    m.add_torus("gossamer_white_silk", 0.095, 0.022, n_maj=14, n_min=5, axis="z", offset=(0.065, 0.345, 0.085), rot=_rot_x(0.45))
    m.add_box("cedar_warm", (0.14, 0.075, 0.016), center=(0.0, 0.085, 0.198))
    sk = m.normalize_to_envelope((0.48, 0.42, 0.44), _std_sockets(
        front_xyz=(0.0, 0.085, 0.206), top_xyz=(0.0, 0.415, 0.0), tie_xyz=(0.148, 0.238, 0.198),
        include_short_aliases=True,
    ))
    props.append(("spider_silk_hawser_reel", (0.48, 0.42, 0.44), m, sk))

    # 40. mineral_pigment_tus_pack.glb ([0.46, 0.38, 0.36] — 0 bamboo, 0 pottery, 0.00 metalness!):
    #     Painted-Men willow & rawhide pack w/ pitch-sealed `tus` jug & 5 mineral pigment cakes in a burl `coolamon`
    m = PropMeshBuilder("mineral_pigment_tus_pack")
    m.add_trapezoid_prism("willow_wicker", (0.448, 0.368), (0.432, 0.352), 0.125, center=(0.0, 0.063, 0.0))
    # Pitch-coated woven willow `tus` binder jug on -X (0 pottery!)
    tus_p = [(0.0, 0.11), (0.095, 0.12), (0.125, 0.22), (0.068, 0.31), (0.082, 0.352), (0.0, 0.352)]
    m.add_lathe("willow_wicker", tus_p, n_seg=14, offset=(-0.105, 0.0, 0.0))
    m.add_lathe("birch_tar_pitch", [(0.066, 0.285), (0.086, 0.354), (0.0, 0.356)], n_seg=12, offset=(-0.105, 0.0, 0.0))
    # Carved hardwood burl `coolamon` dish on +X holding 5 canonical pigment cakes!
    m.add_ellipsoid("cedar_warm", (0.125, 0.045, 0.148), center=(0.095, 0.155, 0.0), n_seg=12, n_rings=5)
    cakes_5 = [
        ("pigment_ochre_red", 0.065, 0.205, -0.065),
        ("cloth_saffron", 0.135, 0.205, -0.055),
        ("white_flour", 0.065, 0.205, +0.065),
        ("kiln_charcoal", 0.135, 0.205, +0.055),
        ("pigment_celadonite", 0.098, 0.228, 0.0),
    ]
    for cmat, cx_k, cy_k, cz_k in cakes_5:
        m.add_cylinder(cmat, 0.042, 0.038, 0.036, n_seg=10, center=(cx_k, cy_k, cz_k))
    m.add_torus("rawhide_lash", 0.185, 0.009, n_maj=16, n_min=4, scale_xz=(1.15, 0.96), offset=(0.0, 0.115, 0.0))
    m.add_box("cult_pm_rarrk", (0.13, 0.075, 0.014), center=(0.0, 0.072, 0.182))
    sk = m.normalize_to_envelope((0.46, 0.38, 0.36), _std_sockets(
        front_xyz=(0.0, 0.072, 0.188), top_xyz=(-0.105, 0.356, 0.0), tie_xyz=(0.14, 0.115, 0.178),
        include_short_aliases=True,
    ))
    props.append(("mineral_pigment_tus_pack", (0.46, 0.38, 0.36), m, sk))

    # 41. korona_reagent_herb_bale.glb ([0.50, 0.38, 0.36]): Tepui rattan & silk press-bale of rainbowfan, orchil & numbthorn
    m = PropMeshBuilder("korona_reagent_herb_bale")
    m.add_box("rattan_cane", (0.485, 0.026, 0.365), center=(0.0, 0.013, 0.0))
    for sz in (-0.168, 0.168):
        m.add_box("rattan_cane", (0.485, 0.165, 0.022), center=(0.0, 0.095, sz))
    # Layered compressed iridescent `rainbowfan` fronds + purple `orchil` cushions + 2 stoppered `numbthorn` gourd phials
    m.add_ellipsoid("rainbowfan_herb", (0.225, 0.095, 0.155), center=(0.0, 0.145, 0.0), n_seg=14, n_rings=5)
    m.add_ellipsoid("orchil_lichen", (0.185, 0.075, 0.135), center=(-0.035, 0.245, 0.0), n_seg=12, n_rings=5)
    for gz in (-0.055, 0.055):
        m.add_lathe("ember_plum_gourd", [(0.0, 0.22), (0.045, 0.23), (0.052, 0.28), (0.022, 0.33), (0.028, 0.355), (0.0, 0.355)], n_seg=10, offset=(0.135, 0.0, gz))
    for xp in (-0.135, 0.115):
        m.add_torus("golden_spider_silk", 0.172, 0.010, n_maj=16, n_min=4, axis="x", scale_xz=(0.95, 1.05), offset=(xp, 0.168, 0.0))
    sk = m.normalize_to_envelope((0.50, 0.38, 0.36), _std_sockets(
        front_xyz=(0.0, 0.095, 0.184), top_xyz=(-0.035, 0.315, 0.0), tie_xyz=(0.115, 0.168, 0.182),
        include_short_aliases=True,
    ))
    props.append(("korona_reagent_herb_bale", (0.50, 0.38, 0.36), m, sk))

    # 42. canyon_poison_and_plum_gourds.glb ([0.46, 0.40, 0.38]): Rope-netted ironwood carrier of ember-plum & rock-bottle gourds
    m = PropMeshBuilder("canyon_poison_and_plum_gourds")
    m.add_box("hardwood_dark", (0.445, 0.024, 0.385), center=(0.0, 0.012, 0.0))
    for sx in (-0.208, 0.208):
        for sz in (-0.178, 0.178):
            m.add_box("hardwood_dark", (0.030, 0.225, 0.030), center=(sx, 0.125, sz))
    for sy in (0.085, 0.205):
        for sz in (-0.184, 0.184):
            m.add_box("cedar_warm", (0.452, 0.030, 0.016), center=(0.0, sy, sz))
        for sx in (-0.214, 0.214):
            m.add_box("cedar_warm", (0.016, 0.030, 0.392), center=(sx, sy, 0.0))
    m.add_ellipsoid("frostoat_straw", (0.195, 0.045, 0.165), center=(0.0, 0.065, 0.0), n_seg=12, n_rings=4)
    # 2 warm-orange `ember-plum` double-bulb gourds + 2 dark waxed `rock-bottle` poison calabashes
    for gx, gz, gmat in ((-0.098, -0.078, "ember_plum_gourd"), (0.098, 0.078, "ember_plum_gourd"),
                         (-0.098, 0.078, "rock_bottle_venom"), (0.098, -0.078, "rock_bottle_venom")):
        g_prof = [(0.0, 0.055), (0.078, 0.065), (0.092, 0.145), (0.052, 0.215), (0.068, 0.275), (0.028, 0.335), (0.0, 0.335)]
        m.add_lathe(gmat, g_prof, n_seg=12, offset=(gx, 0.0, gz))
        m.add_cylinder("resin_bung", 0.024, 0.020, 0.032, n_seg=8, center=(gx, 0.348, gz))
        m.add_torus("hemp_rope", 0.054, 0.007, n_maj=10, n_min=4, offset=(gx, 0.215, gz))
    sk = m.normalize_to_envelope((0.46, 0.40, 0.38), _std_sockets(
        front_xyz=(0.0, 0.145, 0.194), top_xyz=(0.098, 0.365, 0.078), tie_xyz=(0.16, 0.205, 0.194),
        include_short_aliases=True,
    ))
    props.append(("canyon_poison_and_plum_gourds", (0.46, 0.40, 0.38), m, sk))

    # 43. combtree_honey_wax_firkin.glb ([0.40, 0.40, 0.44]): Rattan-hooped ironbark honey firkin topped w/ golden beeswax comb slabs
    m = PropMeshBuilder("combtree_honey_wax_firkin")
    fk_prof = [
        (0.0, 0.0), (0.162, 0.0), (0.192, 0.12), (0.196, 0.24),
        (0.182, 0.36), (0.166, 0.40), (0.148, 0.40), (0.148, 0.365), (0.0, 0.365),
    ]
    m.add_lathe("oak_keg", fk_prof, n_seg=16)
    for hy, hr in ((0.065, 0.175), (0.185, 0.196), (0.315, 0.188)):
        m.add_torus("rattan_cane", hr, 0.011, n_maj=16, n_min=5, offset=(0.0, hy, 0.0))
    # Hexagonal golden beeswax comb slabs & amber honey bung on top head
    m.add_cylinder("resin_bung", 0.145, 0.145, 0.018, n_seg=14, center=(0.0, 0.372, 0.0))
    for cx_w, cz_w, wh, wyaw in ((-0.045, 0.02, 0.055, 0.2), (0.052, -0.025, 0.062, -0.3), (0.0, 0.055, 0.048, 0.5)):
        m.add_cylinder("honeycomb_wax", 0.058, 0.052, wh, n_seg=6, smooth=False, center=(cx_w, 0.382 + 0.5 * wh, cz_w), rot=_rot_y(wyaw))
    sk = m.normalize_to_envelope((0.40, 0.40, 0.44), _std_sockets(
        front_xyz=(0.0, 0.22, 0.196), top_xyz=(0.052, 0.436, -0.025), tie_xyz=(0.085, 0.315, 0.178),
        include_short_aliases=True,
    ))
    props.append(("combtree_honey_wax_firkin", (0.40, 0.40, 0.44), m, sk))

    # 44. ironwood_arena_beast_cage.glb ([0.58, 0.46, 0.46]): Heavy mortised ironwood & bronze-barred Drum "Cauldron" live beast cage
    m = PropMeshBuilder("ironwood_arena_beast_cage")
    m.add_box("hardwood_dark", (0.565, 0.032, 0.445), center=(0.0, 0.016, 0.0))
    m.add_box("hardwood_dark", (0.565, 0.032, 0.445), center=(0.0, 0.425, 0.0))
    for sx in (-0.262, 0.262):
        for sz in (-0.202, 0.202):
            m.add_box("hardwood_dark", (0.038, 0.435, 0.038), center=(sx, 0.222, sz))
            m.add_torus("rawhide_lash", 0.030, 0.008, n_maj=8, n_min=4, offset=(sx, 0.405, sz))
        m.add_torus("hemp_rope", 0.048, 0.010, n_maj=10, n_min=4, axis="x", arc0=math.pi, arc1=TAU, offset=(sx * 1.05, 0.24, 0.0))
    # Heavy bronze/hardwood prison bars around all 4 faces
    for bx in (-0.16, -0.08, 0.0, 0.08, 0.16):
        for sz in (-0.202, 0.202):
            m.add_cylinder("cast_bronze", 0.011, 0.011, 0.385, n_seg=7, center=(bx, 0.222, sz))
    for bz in (-0.11, 0.0, 0.11):
        for sx in (-0.262, 0.262):
            m.add_cylinder("cast_bronze", 0.011, 0.011, 0.385, n_seg=7, center=(sx, 0.222, bz))
    # Curled spotted Cauldron sabercat/raptor specimen & gnawed bone inside cage + front sliding-gate placard
    m.add_ellipsoid("frostoat_straw", (0.21, 0.028, 0.16), center=(0.0, 0.048, 0.0), n_seg=10, n_rings=4)
    m.add_ellipsoid("cauldron_beast_pelt", (0.145, 0.095, 0.115), center=(-0.02, 0.135, 0.0), n_seg=12, n_rings=6, wobble_seed=144)
    m.add_ellipsoid("cauldron_beast_pelt", (0.068, 0.062, 0.065), center=(0.095, 0.175, 0.035), n_seg=10, n_rings=5)
    m.add_cylinder("cult_kimr_bone", 0.014, 0.012, 0.14, n_seg=7, axis="x", center=(0.05, 0.062, -0.09), rot=_rot_y(0.4))
    m.add_box("cedar_warm", (0.14, 0.085, 0.016), center=(0.0, 0.235, 0.215))
    sk = m.normalize_to_envelope((0.58, 0.46, 0.46), _std_sockets(
        front_xyz=(0.0, 0.235, 0.224), top_xyz=(0.0, 0.448, 0.0), tie_xyz=(0.18, 0.385, 0.218),
        include_short_aliases=True,
    ))
    props.append(("ironwood_arena_beast_cage", (0.58, 0.46, 0.46), m, sk))

    return props



# ==============================================================================
# 6. ALL 8 GENERIC PAN-CULTURAL BULK STORAGE CONTAINERS (300..1100 TRIS)
#    Each has min_y = 0.000 m, recessed upper cargo bay at y ~ 0.60*H so
#    StoredContents nests naturally at y = 0.62*H, plus standardized sockets!
# ==============================================================================

def build_all_8_containers() -> List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]]:
    containers: List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]] = []

    # 1. container_grain_bin.glb (1.05 x 1.05 x 0.86 m chamfered timber stave granary bin)
    m = PropMeshBuilder("container_grain_bin")
    # Heavy corner skid sleepers + chamfered octagonal stave body with recessed grain bed at y = 0.52 m (0.605 * H)
    for sz in (-0.42, 0.42):
        m.add_box("hardwood_dark", (0.98, 0.065, 0.095), center=(0.0, 0.0325, sz))
    bin_prof = [
        (0.0, 0.065), (0.485, 0.065), (0.518, 0.42), (0.525, 0.855),
        (0.468, 0.855), (0.462, 0.515), (0.0, 0.515),
    ]
    m.add_lathe("timber_stave", bin_prof, n_seg=8, smooth_radial=False, rot=_rot_y(math.pi / 8.0))
    # Subtle settled golden grain bedding layer at y = 0.516 m + 2 heavy timber/iron tie-hoops + corner chamfer cleats
    m.add_cylinder("burlap_natural", 0.458, 0.458, 0.018, n_seg=8, smooth=False, center=(0.0, 0.518, 0.0), rot=_rot_y(math.pi / 8.0))
    for hy in (0.24, 0.64):
        m.add_annulus("oiled_iron", 0.485, 0.532, hy - 0.022, hy + 0.022, n_seg=8, smooth=False, rot=_rot_y(math.pi / 8.0))
    for k in range(8):
        a = k * TAU / 8.0 + math.pi / 8.0
        m.add_box("hardwood_dark", (0.055, 0.79, 0.045), center=(0.495 * math.cos(a), 0.46, 0.495 * math.sin(a)), rot=_rot_y(-a + 0.5 * math.pi))
    # Rear top rim tally-ledge & front inspection placard board
    m.add_box("cedar_warm", (0.42, 0.032, 0.16), center=(0.0, 0.844, -0.41))
    m.add_box("cedar_warm", (0.28, 0.18, 0.024), center=(0.0, 0.45, 0.492))
    sk = m.normalize_to_envelope((1.05, 1.05, 0.86), _std_sockets(
        front_xyz=(0.0, 0.45, 0.51), top_xyz=(0.0, 0.86, -0.41), tie_xyz=(0.20, 0.64, 0.49),
    ))
    containers.append(("container_grain_bin", (1.05, 1.05, 0.86), m, sk))

    # 2. container_banded_barrel.glb (0.68 x 0.68 x 0.88 m coopered stave cask)
    m = PropMeshBuilder("container_banded_barrel")
    cask_prof = [
        (0.0, 0.0), (0.278, 0.0), (0.326, 0.20), (0.340, 0.44), (0.326, 0.68),
        (0.286, 0.880), (0.256, 0.880), (0.268, 0.535), (0.0, 0.535),
    ]
    m.add_lathe("oak_keg", cask_prof, n_seg=20)
    # 4 riveted iron cooper's hoops + recessed coopered divider deck at y = 0.535 m (0.61 * H) + rear rim half-head
    for hy, hr in ((0.085, 0.296), (0.285, 0.336), (0.615, 0.334), (0.815, 0.298)):
        m.add_torus("oiled_iron", hr, 0.013, n_maj=20, n_min=5, offset=(0.0, hy, 0.0))
    for k in range(8):
        a = k * TAU / 8.0
        m.add_cylinder("oiled_iron", 0.011, 0.009, 0.014, n_seg=6, axis="z", center=(0.338 * math.sin(a), 0.615, 0.338 * math.cos(a)), rot=_rot_y(a))
    # Rear inspection bung-board across back 1/3 of top chime so Seal_Top sits cleanly at y = 0.88 m
    m.add_box("cedar_warm", (0.36, 0.026, 0.14), center=(0.0, 0.865, -0.18))
    m.add_cylinder("resin_bung", 0.032, 0.028, 0.024, n_seg=10, center=(0.0, 0.878, -0.18))
    sk = m.normalize_to_envelope((0.68, 0.68, 0.88), _std_sockets(
        front_xyz=(0.0, 0.46, 0.34), top_xyz=(0.0, 0.88, -0.18), tie_xyz=(0.14, 0.615, 0.31),
    ))
    containers.append(("container_banded_barrel", (0.68, 0.68, 0.88), m, sk))

    # 3. container_slatted_crate.glb (0.92 x 0.76 x 0.72 m heavy framed cargo crate)
    m = PropMeshBuilder("container_slatted_crate")
    # Pallet skids + lower enclosed core up to y = 0.43 m (0.60 * H) + open slatted upper bay up to y = 0.72 m
    for sz in (-0.28, 0.0, 0.28):
        m.add_box("hardwood_dark", (0.90, 0.048, 0.075), center=(0.0, 0.024, sz))
    m.add_box("timber_stave", (0.84, 0.382, 0.68), center=(0.0, 0.239, 0.0))
    # 4 corner posts + top & bottom perimeter collar rails + 3 horizontal slats per face + diagonal side braces
    for sx in (-0.435, 0.435):
        for sz in (-0.355, 0.355):
            m.add_box("hardwood_dark", (0.050, 0.672, 0.050), center=(sx, 0.384, sz))
            m.add_box("oiled_iron", (0.058, 0.058, 0.058), center=(sx, 0.691, sz))
    for sy in (0.11, 0.30, 0.50, 0.685):
        for sz in (-0.365, 0.365):
            m.add_box("timber_stave", (0.91, 0.055, 0.026), center=(0.0, sy, sz))
        for sx in (-0.445, 0.445):
            m.add_box("timber_stave", (0.026, 0.055, 0.75), center=(sx, sy, 0.0))
    for sx in (-0.448, 0.448):
        m.add_tube("hardwood_dark", (sx, 0.08, -0.33), (sx, 0.68, 0.33), 0.018, n_seg=6)
    # Front shipping placard board + rear top seal rail
    m.add_box("cedar_warm", (0.28, 0.18, 0.022), center=(0.0, 0.40, 0.378))
    m.add_box("cedar_warm", (0.34, 0.028, 0.14), center=(0.0, 0.706, -0.29))
    sk = m.normalize_to_envelope((0.92, 0.76, 0.72), _std_sockets(
        front_xyz=(0.0, 0.40, 0.385), top_xyz=(0.0, 0.72, -0.29), tie_xyz=(0.24, 0.50, 0.382),
    ))
    containers.append(("container_slatted_crate", (0.92, 0.76, 0.72), m, sk))

    # 4. container_optic_strongbox.glb (0.86 x 0.58 x 0.56 m brass-cornered instrument chest)
    m = PropMeshBuilder("container_optic_strongbox")
    # Dark mahogany chest body with green-baize padded recessed instrument deck at y = 0.335 m (0.60 * H)
    m.add_box("hardwood_dark", (0.835, 0.335, 0.555), center=(0.0, 0.168, 0.0))
    m.add_box("baize_felt", (0.785, 0.022, 0.505), center=(0.0, 0.340, 0.0))
    # Upper protective brass-bound coaming walls (y = 0.335..0.50 m) + raised rear almanac/lid rail to y = 0.56 m
    for sz in (-0.262, 0.262):
        m.add_box("hardwood_dark", (0.835, 0.165, 0.032), center=(0.0, 0.418, sz))
    for sx in (-0.402, 0.402):
        m.add_box("hardwood_dark", (0.032, 0.165, 0.555), center=(sx, 0.418, 0.0))
    m.add_box("hardwood_dark", (0.845, 0.065, 0.155), center=(0.0, 0.528, -0.205))
    # Machined brass corner straps, front lock-escutcheon, twin brass straps & side carry handles
    for sx in (-0.408, 0.408):
        for sz in (-0.268, 0.268):
            m.add_box("brass_machined", (0.046, 0.50, 0.046), center=(sx, 0.252, sz))
        m.add_torus("brass_machined", 0.058, 0.010, n_maj=12, n_min=5, axis="x", arc0=math.pi, arc1=TAU, offset=(sx * 1.03, 0.28, 0.0))
    for bx in (-0.24, 0.24):
        m.add_box("brass_machined", (0.038, 0.505, 0.568), center=(bx, 0.254, 0.0))
    m.add_box("brass_machined", (0.13, 0.11, 0.018), center=(0.0, 0.28, 0.284))
    sk = m.normalize_to_envelope((0.86, 0.58, 0.56), _std_sockets(
        front_xyz=(0.0, 0.28, 0.292), top_xyz=(0.0, 0.56, -0.205), tie_xyz=(0.24, 0.30, 0.290),
    ))
    containers.append(("container_optic_strongbox", (0.86, 0.58, 0.56), m, sk))

    # 5. container_corded_bale.glb (0.96 x 0.74 x 0.68 m canvas-wrapped corded master bale)
    m = PropMeshBuilder("container_corded_bale")
    # Timber base runners + plump oilskin-canvas lower master bale up to y = 0.41 m (0.60 * H)
    for sz in (-0.26, 0.26):
        m.add_box("timber_stave", (0.92, 0.042, 0.08), center=(0.0, 0.021, sz))
    m.add_ellipsoid("oilskin_canvas", (0.475, 0.235, 0.365), center=(0.0, 0.235, 0.0), n_seg=16, n_rings=7, flat_bottom=True)
    m.add_box("burlap_natural", (0.76, 0.035, 0.56), center=(0.0, 0.405, 0.0))
    # Rolled upper oilskin bolster rims around all 4 sides rising to y = 0.68 m (framing open central cargo saddle!)
    for sz in (-0.285, 0.285):
        m.add_cylinder("oilskin_canvas", 0.095, 0.092, 0.88, n_seg=12, axis="x", center=(0.0, 0.545, sz), scale_xz=(1.42, 0.85))
    for sx in (-0.395, 0.395):
        m.add_cylinder("oilskin_canvas", 0.092, 0.090, 0.56, n_seg=12, axis="z", center=(sx, 0.545, 0.0), scale_xz=(0.85, 1.42))
    # Heavy criss-crossing hemp caravan ropes + hardwood toggle pins
    for rx in (-0.26, 0.0, 0.26):
        m.add_torus("hemp_rope", 0.355, 0.015, n_maj=18, n_min=5, axis="x", scale_xz=(0.82, 1.04), offset=(rx, 0.33, 0.0))
    m.add_torus("hemp_rope", 0.465, 0.015, n_maj=20, n_min=5, axis="y", scale_xz=(1.02, 0.79), offset=(0.0, 0.32, 0.0))
    m.add_cylinder("hardwood_dark", 0.016, 0.014, 0.14, n_seg=8, axis="x", center=(0.26, 0.33, 0.368), rot=_rot_z(0.15))
    m.add_box("cult_iron_leather", (0.22, 0.15, 0.016), center=(0.0, 0.32, 0.366))
    sk = m.normalize_to_envelope((0.96, 0.74, 0.68), _std_sockets(
        front_xyz=(0.0, 0.32, 0.372), top_xyz=(0.0, 0.675, -0.285), tie_xyz=(0.26, 0.33, 0.370),
    ))
    containers.append(("container_corded_bale", (0.96, 0.74, 0.68), m, sk))

    # 6. container_larder_chest.glb (0.88 x 0.62 x 0.84 m ventilated pantry chest)
    m = PropMeshBuilder("container_larder_chest")
    # 4 raised corner stile legs + enclosed ventilated cupboard base up to y = 0.52 m (0.62 * H) + upper gallery rails to 0.84 m
    for sx in (-0.41, 0.41):
        for sz in (-0.28, 0.28):
            m.add_box("hardwood_dark", (0.055, 0.80, 0.055), center=(sx, 0.40, sz))
    m.add_box("cedar_warm", (0.82, 0.43, 0.56), center=(0.0, 0.295, 0.0))
    # Front & side ventilated louvre slats + carved brass/wood cupboard turn-button latch
    for ly in (0.16, 0.24, 0.32, 0.40):
        for sx_p in (-0.20, 0.20):
            m.add_box("hardwood_dark", (0.31, 0.026, 0.018), center=(sx_p, ly, 0.286), rot=_rot_x(0.32))
    m.add_box("cedar_warm", (0.08, 0.43, 0.024), center=(0.0, 0.295, 0.284))
    m.add_box("brass_machined", (0.095, 0.085, 0.014), center=(0.0, 0.31, 0.298))
    # Recessed upper pantry display shelf at y = 0.515 m + turned gallery spindles & raised rear pantry hood to y = 0.84 m
    m.add_box("timber_stave", (0.85, 0.028, 0.59), center=(0.0, 0.518, 0.0))
    m.add_box("cedar_warm", (0.86, 0.31, 0.04), center=(0.0, 0.675, -0.28))
    m.add_box("hardwood_dark", (0.88, 0.036, 0.16), center=(0.0, 0.822, -0.23))
    for sx in (-0.41, 0.41):
        m.add_box("hardwood_dark", (0.040, 0.036, 0.58), center=(sx, 0.70, 0.0))
    m.add_box("hardwood_dark", (0.85, 0.034, 0.038), center=(0.0, 0.66, 0.28))
    for sp_x in (-0.28, -0.14, 0.0, 0.14, 0.28):
        m.add_cylinder("cedar_warm", 0.012, 0.012, 0.13, n_seg=8, center=(sp_x, 0.59, 0.28))
    sk = m.normalize_to_envelope((0.88, 0.62, 0.84), _std_sockets(
        front_xyz=(0.0, 0.31, 0.305), top_xyz=(0.0, 0.84, -0.23), tie_xyz=(0.28, 0.66, 0.30),
    ))
    containers.append(("container_larder_chest", (0.88, 0.62, 0.84), m, sk))

    # 7. container_fuel_rick.glb (1.15 x 0.82 x 0.78 m timber-staked fuel rack)
    m = PropMeshBuilder("container_fuel_rick")
    # Twin heavy longitudinal sill beams + 3 cross bearers + 6 chamfered upright rick stakes with iron collars
    for sz in (-0.33, 0.33):
        m.add_box("hardwood_dark", (1.14, 0.085, 0.095), center=(0.0, 0.0425, sz))
    for xp in (-0.44, 0.0, 0.44):
        m.add_box("timber_stave", (0.09, 0.055, 0.80), center=(xp, 0.105, 0.0))
    for sx in (-0.51, 0.0, 0.51):
        for sz in (-0.365, 0.365):
            if sx == 0.0 and sz > 0:
                continue  # Keep front-center open & clean for placard!
            m.add_cylinder("hardwood_dark", 0.038, 0.030, 0.74, n_seg=8, smooth=False, center=(sx, 0.41, sz))
            m.add_torus("oiled_iron", 0.038, 0.008, n_maj=8, n_min=4, offset=(sx, 0.68, sz))
    # Lower stacked cedar & charcoal fuel billets up to y = 0.465 m (0.60 * H) so StoredContents rests cleanly on top!
    for layer_i, ly in enumerate((0.175, 0.275, 0.375, 0.455)):
        for bi in range(5):
            bz = -0.26 + bi * 0.13
            tile_f = "kiln_charcoal" if (layer_i + bi) % 2 == 0 else "cedar_warm"
            m.add_cylinder(tile_f, 0.052, 0.048, 0.98, n_seg=7, axis="x", smooth=False, center=(0.0, ly, bz))
    # Side retention rails + front tally placard board + rear stake cap rail
    for sx in (-0.515, 0.515):
        m.add_box("timber_stave", (0.032, 0.052, 0.74), center=(sx, 0.62, 0.0))
    m.add_box("cedar_warm", (0.30, 0.16, 0.024), center=(0.0, 0.34, 0.388))
    m.add_box("timber_stave", (0.36, 0.034, 0.12), center=(0.0, 0.763, -0.355))
    m.add_torus("hemp_rope", 0.052, 0.011, n_maj=10, n_min=4, axis="z", offset=(0.51, 0.62, 0.365))
    sk = m.normalize_to_envelope((1.15, 0.82, 0.78), _std_sockets(
        front_xyz=(0.0, 0.34, 0.40), top_xyz=(0.0, 0.78, -0.355), tie_xyz=(0.51, 0.62, 0.38),
    ))
    containers.append(("container_fuel_rick", (1.15, 0.82, 0.78), m, sk))

    # 8. container_treasury_coffer.glb (0.76 x 0.52 x 0.52 m banded iron-and-bronze strongbox)
    m = PropMeshBuilder("container_treasury_coffer")
    # Heavy banded oiled-iron & cast-bronze strongbox with crimson-velvet bullion bed at y = 0.312 m (0.60 * H)
    m.add_box("charred_oak", (0.72, 0.312, 0.48), center=(0.0, 0.156, 0.0))
    m.add_box("velvet_plum", (0.66, 0.022, 0.42), center=(0.0, 0.315, 0.0))
    # Studded iron & bronze upper strongbox coaming + raised rear vaulted strongbox hood to y = 0.52 m
    for sz in (-0.228, 0.228):
        m.add_box("oiled_iron", (0.73, 0.145, 0.034), center=(0.0, 0.382, sz))
    for sx in (-0.348, 0.348):
        m.add_box("oiled_iron", (0.034, 0.145, 0.48), center=(sx, 0.382, 0.0))
    m.add_trapezoid_prism("oiled_iron", (0.74, 0.16), (0.70, 0.12), 0.072, center=(0.0, 0.484, -0.165))
    # 4 heavy cast-bronze corner stanchions + 3 bronze vertical/top ribs + front bronze hasp lockplate + side carry rings
    for sx in (-0.355, 0.355):
        for sz in (-0.235, 0.235):
            m.add_box("cast_bronze", (0.048, 0.46, 0.048), center=(sx, 0.23, sz))
        m.add_torus("cast_bronze", 0.055, 0.011, n_maj=12, n_min=5, axis="x", offset=(sx * 1.03, 0.24, 0.0))
    for rx in (-0.21, 0.0, 0.21):
        m.add_box("cast_bronze", (0.038, 0.455, 0.502), center=(rx, 0.228, 0.0))
    m.add_box("brass_machined", (0.14, 0.12, 0.020), center=(0.0, 0.25, 0.252))
    sk = m.normalize_to_envelope((0.76, 0.52, 0.52), _std_sockets(
        front_xyz=(0.0, 0.25, 0.262), top_xyz=(0.0, 0.52, -0.165), tie_xyz=(0.21, 0.28, 0.256),
    ))
    containers.append(("container_treasury_coffer", (0.76, 0.52, 0.52), m, sk))

    return containers


# ==============================================================================
# 7. MAIN BUILDER & STRICT METRIC / TRIANGLE / PBR CONTRACT AUDITOR
# ==============================================================================

def main() -> None:
    print("=== Building Modular Pan-Cultural Trade Cargo, Bulk Containers & 15-Culture Packaging Kit ===")
    OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    tile_lib = synthesize_tile_library()

    failures: List[str] = []
    total_disk_bytes = 0

    # 1. Export all 44 Generic Pan-Cultural Cargo & Treasury Props (25 base [incl. upgraded salt_block & tea_chest] + 8 C1 + 5 C2 + 6 C3)
    cargo_specs = build_all_24_cargo_props()
    assert len(cargo_specs) == 44, f"Expected 44 cargo props, got {len(cargo_specs)}"
    cluster_short_socket_names = {
        "petroleum_naphtha_drum", "bitumen_pitch_keg", "rare_earth_carboy_crate", "machine_wax_ingot_crate",
        "lodestone_cushioned_basket", "superconductor_cryo_case", "spinner_cord_cable_reel", "electrics_dynamo_crate",
        "saltrice_reed_sack", "ostrich_plume_case_bale", "emerald_turquoise_ore_box", "saffron_lichen_dye_bale", "date_dragonblood_fardel",
        "spider_silk_hawser_reel", "mineral_pigment_tus_pack", "korona_reagent_herb_bale",
        "canyon_poison_and_plum_gourds", "combtree_honey_wax_firkin", "ironwood_arena_beast_cage",
    }
    print(f"\n{'#':>2} | {'Cargo Prop (.glb)':<32} | {'Tris':>5} | {'Actual W x D x H (m)':<23} | {'min_y (m)':>9} | {'KB':>6}")
    print("-" * 92)
    for idx, (pname, target_wdh, mb, sockets) in enumerate(cargo_specs, 1):
        out_p = OUT_TRADE_DIR / f"{pname}.glb"
        tris, nbytes, bmin, bmax = export_single_prop_glb(out_p, pname, mb, sockets, tile_lib)
        total_disk_bytes += nbytes
        span = bmax - bmin
        cx, cz = 0.5 * (bmin[0] + bmax[0]), 0.5 * (bmin[2] + bmax[2])
        print(
            f"{idx:>2} | {pname + '.glb':<32} | {tris:>5d} | "
            f"{span[0]:5.3f} x {span[2]:5.3f} x {span[1]:5.3f} m | {bmin[1]:+9.5f} | {nbytes / 1024.0:6.1f}"
        )
        if not (160 <= tris <= 1800):
            failures.append(f"{pname}: tris={tris} outside [160, 1800]")
        if abs(float(bmin[1])) > 0.0015:
            failures.append(f"{pname}: min_y={bmin[1]:.5f} violates |min_y| <= 0.0015")
        if abs(float(cx)) > 0.002 or abs(float(cz)) > 0.002:
            failures.append(f"{pname}: center_xz=({cx:.4f}, {cz:.4f}) off origin")
        if abs(float(span[0]) - target_wdh[0]) > 0.003 or abs(float(span[2]) - target_wdh[1]) > 0.003 or abs(float(span[1]) - target_wdh[2]) > 0.003:
            failures.append(f"{pname}: span=({span[0]:.3f},{span[2]:.3f},{span[1]:.3f}) != {target_wdh}")
        snames = {s.name for s in sockets}
        if not {"Socket_Emblem_Front", "Socket_Seal_Top", "Socket_Flourish_Tie"}.issubset(snames):
            failures.append(f"{pname}: missing standardized _Front/_Top/_Tie sockets")
        if pname in cluster_short_socket_names and not {"Socket_Emblem", "Socket_Seal", "Socket_Flourish"}.issubset(snames):
            failures.append(f"{pname}: missing Socket_Emblem / Socket_Seal / Socket_Flourish")
        if pname == "lodestone_cushioned_basket":
            for tl in mb._pos.keys():
                if any(bad in tl for bad in ("iron", "steel", "lead")):
                    failures.append(f"{pname}: violates Compass Hills 0.00 iron law with tile {tl}!")
        if pname == "ostrich_plume_case_bale":
            for tl in mb._pos.keys():
                if any(bad in tl for bad in ("gold", "saffron", "yellow", "phoenix")):
                    failures.append(f"{pname}: violates Coyote 0-golden-feathers law with tile {tl}!")
        if pname == "mineral_pigment_tus_pack":
            for tl in mb._pos.keys():
                if tile_lib[tl].is_metal or any(bad in tl for bad in ("stoneware", "porcelain", "bamboo")):
                    failures.append(f"{pname}: violates Painted Men 0-pottery/0-bamboo/0-metal law with tile {tl}!")

    # 2. Export all 8 Generic Pan-Cultural Bulk Storage Containers
    cont_specs = build_all_8_containers()
    assert len(cont_specs) == 8, f"Expected 8 containers, got {len(cont_specs)}"
    print(f"\n{'#':>2} | {'Storage Container (.glb)':<32} | {'Tris':>5} | {'Actual W x D x H (m)':<23} | {'min_y (m)':>9} | {'KB':>6}")
    print("-" * 92)
    for idx, (cname, target_wdh, mb, sockets) in enumerate(cont_specs, 1):
        out_p = OUT_TRADE_DIR / f"{cname}.glb"
        tris, nbytes, bmin, bmax = export_single_prop_glb(out_p, cname, mb, sockets, tile_lib)
        total_disk_bytes += nbytes
        span = bmax - bmin
        cx, cz = 0.5 * (bmin[0] + bmax[0]), 0.5 * (bmin[2] + bmax[2])
        print(
            f"{idx:>2} | {cname + '.glb':<32} | {tris:>5d} | "
            f"{span[0]:5.3f} x {span[2]:5.3f} x {span[1]:5.3f} m | {bmin[1]:+9.5f} | {nbytes / 1024.0:6.1f}"
        )
        if not (300 <= tris <= 1400):
            failures.append(f"{cname}: tris={tris} outside [300, 1400]")
        if abs(float(bmin[1])) > 0.0015:
            failures.append(f"{cname}: min_y={bmin[1]:.5f} violates |min_y| <= 0.0015")
        if abs(float(cx)) > 0.002 or abs(float(cz)) > 0.002:
            failures.append(f"{cname}: center_xz=({cx:.4f}, {cz:.4f}) off origin")
        if abs(float(span[0]) - target_wdh[0]) > 0.003 or abs(float(span[2]) - target_wdh[1]) > 0.003 or abs(float(span[1]) - target_wdh[2]) > 0.003:
            failures.append(f"{cname}: span=({span[0]:.3f},{span[2]:.3f},{span[1]:.3f}) != {target_wdh}")

    # 3. Export Swappable Pan-Cultural Packaging & Emblem Kit (84 root Node3Ds across 28 cultures)
    kit_items = build_cultural_packaging_kit()
    assert len(kit_items) == 84, f"Expected 84 cultural packaging nodes (28 cultures), got {len(kit_items)}"
    kit_path = OUT_TRADE_DIR / "cultural_packaging_kit.glb"
    kit_tris, kit_bytes, kit_stats = export_packaging_kit_glb(kit_path, kit_items, tile_lib)
    total_disk_bytes += kit_bytes

    print(f"\n{'#':>2} | {'Cultural Packaging Node3D':<28} | {'Tris':>4} | {'Span X x Y x Z (m)':<22} | {'Z Range (m)':<18}")
    print("-" * 86)
    for idx, (kname, kmb) in enumerate(kit_items, 1):
        ktris, kbmin, kbmax = kit_stats[kname]
        kspan = kbmax - kbmin
        print(
            f"{idx:>2} | {kname:<28} | {ktris:>4d} | "
            f"{kspan[0]:5.3f} x {kspan[1]:5.3f} x {kspan[2]:5.3f} m | [{kbmin[2]:+6.3f}, {kbmax[2]:+6.3f}]"
        )
        if not (32 <= ktris <= 400):
            failures.append(f"{kname}: tris={ktris} outside [32, 400]")
        # Enforce strict Kimr / Painted Men / Tribal Korona 0.00 metalness, Lizardmen zero-cloth/zero-iron,
        # Compass Hills & Silkhead zero-iron, and Coyote zero-golden-feathers!
        if kname.endswith(("_kimr", "_painted_men", "_korona")):
            for tl in kmb._pos.keys():
                if tile_lib[tl].is_metal or float(tile_lib[tl].orm[..., 2].max()) != 0.0:
                    failures.append(f"{kname}: uses metallic tile {tl}!")
        if kname.endswith("_lizardmen"):
            for tl in kmb._pos.keys():
                if "cloth" in tl or "iron" in tl or "steel" in tl or "sash" in tl or "plaid" in tl or "ikat" in tl:
                    failures.append(f"{kname}: violates Lizardmen zero-cloth/zero-iron with tile {tl}!")
        if kname.endswith(("_compass_hills", "_silkhead")):
            for tl in kmb._pos.keys():
                if any(bad in tl for bad in ("iron", "steel", "lead")):
                    failures.append(f"{kname}: violates 0.00 ferrous-iron law with tile {tl}!")
        if kname.endswith("_coyote"):
            for tl in kmb._pos.keys():
                if any(bad in tl for bad in ("gold", "phoenix")):
                    failures.append(f"{kname}: violates Coyote 0-golden-feathers law with tile {tl}!")

    print("-" * 86)
    print(
        f"[SUMMARY] Exported 53 .glb files (44 cargo + 8 containers + cultural_packaging_kit.glb = {kit_tris} kit tris), "
        f"total size = {total_disk_bytes / (1024.0 * 1024.0):.2f} MiB"
    )
    if failures:
        for fmsg in failures:
            print(f"[FAIL] {fmsg}")
        raise AssertionError("; ".join(failures))
    print("[OK] All 53 Modular Pan-Cultural Trade Cargo & 28-Culture Packaging .glb assets verified cleanly!")
    build_ringsea_throne_expansion(tile_lib)


# ==============================================================================
# 8. RING SEA & THRONE EXPANSION:
#    - 5 Cultural Packaging Triads (`43 -> 48` in `cultural_packaging_kit.glb`, non-destructive):
#        `zeijani` (STRICT 0% iron!), `islanders`, `hookfleet`, `hykkousoi`, `ring_sea_pirates`
#    - 10 Grounded (`min_y = 0.0000`) 1K PBR Trade Cargo `.glb`s (`1024x1024` JPEG Albedo +
#      `512x512` Normal + `512x512` 4:4:4 ORM + `TEXCOORD_0` + `TEXCOORD_1` + `TANGENT` + all Sockets)
# ==============================================================================

RINGSEA_THRONE_CULTURES: Tuple[str, ...] = (
    "zeijani",
    "islanders",
    "hookfleet",
    "hykkousoi",
    "ring_sea_pirates",
)

RINGSEA_THRONE_10_CARGO_IDS: Tuple[str, ...] = (
    "zeijani_alecap_fungal_crock_rack",
    "zeijani_silbaru_silver_tuff_coffer",
    "kautoa_shell_money_pearl_chest",
    "islander_hinggi_tapa_cloth_bale",
    "valapo_charcoal_iron_bloom_cradle",
    "port_mira_ranjrum_cask_pallet",
    "hookfleet_salvage_alloy_bundle",
    "throne_wild_ranj_resin_fardel",
    "pirate_prize_plunder_sea_chest",
    "smuggler_false_bottom_amphora_crate",
)


def _rst_rgb_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def _rst_compute_uv2(pos: np.ndarray, nrm: np.ndarray, idx: np.ndarray) -> np.ndarray:
    tris = idx.reshape(-1, 3)
    v0, v1, v2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-8)
    vn_diff = np.zeros(len(pos), dtype=np.float32)
    counts = np.zeros(len(pos), dtype=np.float32)
    for c in range(3):
        vi = tris[:, c]
        dots = np.clip(np.einsum("ij,ij->i", fn, nrm[vi]), -1.0, 1.0)
        np.add.at(vn_diff, vi, 1.0 - dots)
        np.add.at(counts, vi, 1.0)
    sharp = np.clip((vn_diff / np.maximum(counts, 1.0)) * 3.2, 0.0, 1.0)
    ymin, ymax = float(pos[:, 1].min()), float(pos[:, 1].max())
    vc = 2.0 * (pos[:, 1] - ymin) / max(ymax - ymin, 1e-5) - 1.0
    return np.column_stack([2.0 * sharp - 1.0, vc]).astype(np.float32)


def _rst_encode_jpg_q95(arr01: np.ndarray, subsampling: int, target_wh: Tuple[int, int]) -> bytes:
    u8 = np.clip(arr01 * 255.0 + 0.5, 0.0, 255.0).astype(np.uint8)
    im = Image.fromarray(u8, mode="RGB")
    if im.size != target_wh:
        im = im.resize(target_wh, Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=95, subsampling=subsampling, optimize=True)
    return buf.getvalue()


def _rst_pack_sheet_1k_512(
    tile_names: List[str],
    tile_lib: Dict[str, TileData],
    mat_name: str,
    emissive_tiles: Optional[Dict[str, Tuple[float, float, float]]] = None,
) -> Tuple[bytes, bytes, bytes, Optional[bytes], Dict[str, Tuple[str, int, int, int, int]]]:
    k = len(tile_names)
    cols = max(1, int(math.ceil(math.sqrt(k))))
    rows = max(1, int(math.ceil(k / float(cols))))
    w_px, h_px = cols * TILE_CELL, rows * TILE_CELL
    alb = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.72
    orm[..., 2] = 0.92 if mat_name.endswith("met") or mat_name == "mat_metallic" else 0.0
    nrm = np.dstack([np.full((h_px, w_px), 0.5, np.float32), np.full((h_px, w_px), 0.5, np.float32), np.ones((h_px, w_px), np.float32)])
    has_em = bool(emissive_tiles and any(tn in emissive_tiles for tn in tile_names))
    em = np.zeros((h_px, w_px, 3), dtype=np.float32) if has_em else None

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    ix = (np.arange(TILE_CELL) - TILE_GUTTER) % TILE_CORE
    iy = (np.arange(TILE_CELL) - TILE_GUTTER) % TILE_CORE
    for idx_t, tname in enumerate(tile_names):
        cx, cy = idx_t % cols, idx_t // cols
        x0, y0 = cx * TILE_CELL, cy * TILE_CELL
        td = tile_lib[tname]
        alb_cell = td.alb[np.ix_(iy, ix)]
        alb[y0:y0 + TILE_CELL, x0:x0 + TILE_CELL] = alb_cell
        orm[y0:y0 + TILE_CELL, x0:x0 + TILE_CELL] = td.orm[np.ix_(iy, ix)]
        nrm[y0:y0 + TILE_CELL, x0:x0 + TILE_CELL] = td.nrm[np.ix_(iy, ix)]
        if em is not None and emissive_tiles and tname in emissive_tiles:
            ec = np.asarray(emissive_tiles[tname], dtype=np.float32)
            em[y0:y0 + TILE_CELL, x0:x0 + TILE_CELL] = np.clip(alb_cell * ec[None, None, :], 0.0, 1.0)
        uv_map[tname] = (mat_name, cx, cy, w_px, h_px)

    em_b = _rst_encode_jpg_q95(em, 1, (512, 512)) if em is not None else None
    return (
        _rst_encode_jpg_q95(alb, 1, (1024, 1024)),
        _rst_encode_jpg_q95(orm, 0, (512, 512)),
        _rst_encode_jpg_q95(nrm, 1, (512, 512)),
        em_b,
        uv_map,
    )


def register_ringsea_throne_cargo_tiles(tile_lib: Dict[str, TileData]) -> Dict[str, Tuple[float, float, float]]:
    S = TILE_CORE
    fbm_f = _periodic_fbm(S, [6, 12, 24, 48], [0.40, 0.30, 0.18, 0.12], seed=953)
    fbm_m = _periodic_fbm(S, [3, 6, 12], [0.50, 0.32, 0.18], seed=977)
    emissive_tiles: Dict[str, Tuple[float, float, float]] = {}

    def _mk_tile(
        name: str, bg_hex: str, rough: float, is_metal: bool, met_val: float,
        draw_fn: Callable[[ImageDraw.ImageDraw, ImageDraw.ImageDraw, int], None],
        lib_mat: Optional[str] = None,
    ) -> TileData:
        col_im = Image.new("RGB", (S, S), _rst_rgb_u8(bg_hex))
        h_im = Image.new("L", (S, S), 122)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        draw_fn(dc, dh, S)
        alb = np.asarray(col_im, dtype=np.float32) / 255.0
        if lib_mat:
            base_alb = _load_lib_rgb(lib_mat, "albedo.jpg", S)
            if base_alb is not None:
                lum = base_alb.mean(axis=-1, keepdims=True)
                alb = np.clip(alb * (0.80 + 0.38 * lum), 0.0, 1.0)
        alb = np.clip(alb * (0.94 + 0.12 * fbm_f[..., None]), 0.0, 1.0)
        h = np.asarray(h_im, dtype=np.float32) / 255.0 + 0.05 * fbm_f
        ao = np.clip(0.95 - 0.24 * np.abs(h - 0.5), 0.56, 1.0)
        rgh = np.clip(rough + 0.06 * (fbm_m - 0.5), 0.30, 0.92)
        met = np.full((S, S), met_val if is_metal else 0.0, dtype=np.float32)
        nrm = _height_to_normal(h, 3.2)
        return TileData(name, is_metal, alb, np.stack([ao, rgh, met], axis=-1), nrm)

    # 1. `zeijani` (0% iron!): Hammered copper/bronze Spiral-in-Stepped-Arch, cuneiform tuff seal, cave-hemp, alecap glaze, Silbaru silver
    def _d_zeij_arch(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([10, 10, s - 10, s - 10], outline=_rst_rgb_u8("#DCE2EA"), width=6)
        dh.rectangle([10, 10, s - 10, s - 10], outline=236, width=6)
        for st_i, (inset, y_top) in enumerate(((26, 78), (46, 52), (66, 28))):
            dc.rectangle([inset, y_top, s - inset, s - 24], outline=_rst_rgb_u8("#E8A85C"), width=6)
            dh.rectangle([inset, y_top, s - inset, s - 24], outline=228, width=6)
        for r_sp in (44, 28, 13):
            dc.arc([c - r_sp, c - r_sp + 14, c + r_sp, c + r_sp + 14], 0, 310, fill=_rst_rgb_u8("#DCE2EA"), width=6)
            dh.arc([c - r_sp, c - r_sp + 14, c + r_sp, c + r_sp + 14], 0, 310, fill=245, width=6)

    tile_lib["zeij_spiral_arch_copper"] = _mk_tile("zeij_spiral_arch_copper", "#B86234", 0.34, True, 0.91, _d_zeij_arch, "metal.copper.mantra")

    def _d_zeij_tuff(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        dc.rectangle([12, 12, s - 12, s - 12], outline=_rst_rgb_u8("#8C2438"), width=6)
        dh.rectangle([12, 12, s - 12, s - 12], outline=85, width=6)
        for ry in (62, 116, 170):
            for cx in (56, 116, 176):
                dc.polygon([(cx - 16, ry - 9), (cx - 2, ry), (cx - 16, ry + 9)], fill=_rst_rgb_u8("#8C2438"))
                dc.line([(cx - 4, ry), (cx + 18, ry)], fill=_rst_rgb_u8("#8C2438"), width=4)
                dh.line([(cx - 4, ry), (cx + 18, ry)], fill=75, width=4)

    tile_lib["zeij_tuff_cuneiform_seal"] = _mk_tile("zeij_tuff_cuneiform_seal", "#E6DDD0", 0.64, False, 0.0, _d_zeij_tuff, "stone.tuff.hewn")
    tile_lib["zeij_cave_hemp"] = _mk_tile(
        "zeij_cave_hemp", "#C8BEA8", 0.78, False, 0.0,
        lambda dc, dh, s: [(dc.line([(0, yk), (s, yk)], fill=_rst_rgb_u8("#9876AB"), width=5), dh.line([(0, yk), (s, yk)], fill=195, width=5)) for yk in range(16, s, 28)],
        "fibre.rope.twist",
    )
    tile_lib["zeij_alecap_crock_glaze"] = _mk_tile(
        "zeij_alecap_crock_glaze", "#5E2874", 0.32, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, 28, s, 52], fill=_rst_rgb_u8("#9876AB")),
            dc.rectangle([0, s - 52, s, s - 28], fill=_rst_rgb_u8("#C99D94")),
            dh.rectangle([0, 28, s, 52], fill=208),
        ),
        "patterns/zeijani/alecap-labyrinth-velvet",
    )
    tile_lib["zeij_silbaru_silver"] = _mk_tile(
        "zeij_silbaru_silver", "#DCE2EA", 0.30, True, 0.94,
        lambda dc, dh, s: (dc.rectangle([16, 16, s - 16, s - 16], outline=_rst_rgb_u8("#F4F7FB"), width=6), dh.rectangle([16, 16, s - 16, s - 16], outline=236, width=6)),
        "metal.paktong.brushed",
    )

    # 2. `islanders`: Sumba gold/brass `mamuli` & white Hikau crescent-moon, royal nacre shell-disc seal, braided sennit & hinggi ikat
    def _d_isl_mamuli(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.rectangle([10, 10, s - 10, s - 10], outline=_rst_rgb_u8("#F0B628"), width=7)
        dh.rectangle([10, 10, s - 10, s - 10], outline=232, width=7)
        # White Hikau crescent moon above + golden Sumba mamuli omega below
        dc.arc([c - 64, 24, c + 64, 132], 200, 340, fill=_rst_rgb_u8("#F4F0E6"), width=14)
        dh.arc([c - 64, 24, c + 64, 132], 200, 340, fill=226, width=14)
        dc.polygon([(c, 88), (c + 54, 146), (c + 28, 198), (c - 28, 198), (c - 54, 146)], outline=_rst_rgb_u8("#F0B628"), width=8)
        dh.polygon([(c, 88), (c + 54, 146), (c + 28, 198), (c - 28, 198), (c - 54, 146)], outline=242, width=8)

    tile_lib["isl_mamuli_moon_plaque"] = _mk_tile("isl_mamuli_moon_plaque", "#52281C", 0.42, False, 0.0, _d_isl_mamuli, "wood.mahogany")
    tile_lib["isl_royal_nacre_seal"] = _mk_tile(
        "isl_royal_nacre_seal", "#F0EEE6", 0.30, False, 0.0,
        lambda dc, dh, s: (
            dc.ellipse([14, 14, s - 14, s - 14], outline=_rst_rgb_u8("#B8DDD6"), width=8),
            dc.ellipse([s // 2 - 26, s // 2 - 26, s // 2 + 26, s // 2 + 26], fill=_rst_rgb_u8("#BA2D22")),
            dh.ellipse([14, 14, s - 14, s - 14], outline=228, width=8),
        ),
        "shell.nacre",
    )
    tile_lib["isl_hinggi_ikat"] = _mk_tile(
        "isl_hinggi_ikat", "#A8261C", 0.68, False, 0.0,
        lambda dc, dh, s: (
            dc.rectangle([0, s // 4, s, s // 2], fill=_rst_rgb_u8("#223660")),
            dc.rectangle([0, s // 2, s, 3 * s // 4], fill=_rst_rgb_u8("#E5A426")),
            dh.line([(0, s // 2), (s, s // 2)], fill=212, width=6),
        ),
        "patterns/islander/kautoa-hinggi-ikat",
    )
    tile_lib["isl_tapa_barkcloth"] = _mk_tile(
        "isl_tapa_barkcloth", "#DFCEAF", 0.72, False, 0.0,
        lambda dc, dh, s: [
            (dc.polygon([(x0, 24), (x0 + 24, 68), (x0, 112), (x0 - 24, 68)], outline=_rst_rgb_u8("#4A2C1B"), width=4),
             dh.polygon([(x0, 24), (x0 + 24, 68), (x0, 112), (x0 - 24, 68)], outline=168, width=4))
            for x0 in (56, 116, 176)
        ],
        "patterns/islander/tapa",
    )

    # 3. `hookfleet`: Port Mira 50-km Truce brass compass-and-grapnel emblem, stamped brass truce-buoy seal, tarred hawser
    def _d_hf_compass(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([16, 16, s - 16, s - 16], outline=_rst_rgb_u8("#F6D472"), width=8)
        dh.ellipse([16, 16, s - 16, s - 16], outline=238, width=8)
        for k in range(8):
            a = k * TAU / 8.0
            rt = 88 if k % 2 == 0 else 56
            dc.line([(c, c), (c + math.cos(a) * rt, c + math.sin(a) * rt)], fill=_rst_rgb_u8("#F6D472"), width=6)
            dh.line([(c, c), (c + math.cos(a) * rt, c + math.sin(a) * rt)], fill=244, width=6)
        # 3-fluke salvage grapnel silhouette overlaid
        dc.arc([c - 44, c + 6, c + 44, c + 68], 0, 180, fill=_rst_rgb_u8("#FFF0B8"), width=7)
        dh.arc([c - 44, c + 6, c + 44, c + 68], 0, 180, fill=250, width=7)

    tile_lib["hf_truce_compass_plaque"] = _mk_tile("hf_truce_compass_plaque", "#C89432", 0.34, True, 0.91, _d_hf_compass, "metal.gold")
    tile_lib["hf_truce_buoy_seal"] = _mk_tile(
        "hf_truce_buoy_seal", "#9E2226", 0.40, False, 0.0,
        lambda dc, dh, s: (
            dc.ellipse([18, 18, s - 18, s - 18], outline=_rst_rgb_u8("#E8BE52"), width=9),
            dc.polygon([(s // 2, 38), (s - 48, s - 56), (48, s - 56)], fill=_rst_rgb_u8("#E8BE52")),
            dh.polygon([(s // 2, 38), (s - 48, s - 56), (48, s - 56)], fill=236),
        ),
    )
    tile_lib["hf_tarred_hawser"] = _mk_tile(
        "hf_tarred_hawser", "#2D2622", 0.68, False, 0.0,
        lambda dc, dh, s: [(dc.line([(0, yk), (s, yk + 18)], fill=_rst_rgb_u8("#4A3E36"), width=7), dh.line([(0, yk), (s, yk + 18)], fill=185, width=7)) for yk in range(0, s, 26)],
        "fibre.rope.twist",
    )

    # 4. `hykkousoi`: Iridescent nacre & bronze dolphin-trident emblem, murex-wax shell seal, kelp-twine & pearl flourish
    def _d_hyk_trident(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([14, 14, s - 14, s - 14], outline=_rst_rgb_u8("#CC8542"), width=8)
        dh.ellipse([14, 14, s - 14, s - 14], outline=235, width=8)
        # Trident prongs + flanking curved dolphins
        for dx in (-34, 0, 34):
            dc.line([(c + dx, 42), (c + dx, c + 12)], fill=_rst_rgb_u8("#CC8542"), width=7)
            dh.line([(c + dx, 42), (c + dx, c + 12)], fill=242, width=7)
        dc.line([(c - 34, c + 12), (c + 34, c + 12)], fill=_rst_rgb_u8("#CC8542"), width=7)
        dc.line([(c, c + 12), (c, s - 34)], fill=_rst_rgb_u8("#CC8542"), width=8)
        for sgn in (-1, 1):
            dc.arc([c + sgn * 48 - 28, c - 36, c + sgn * 48 + 28, c + 56], 60 if sgn > 0 else 120, 280 if sgn > 0 else 300, fill=_rst_rgb_u8("#348A84"), width=7)

    tile_lib["hyk_nacre_trident_plaque"] = _mk_tile("hyk_nacre_trident_plaque", "#EAF4F0", 0.30, False, 0.0, _d_hyk_trident, "shell.nacre")
    tile_lib["hyk_murex_wax_seal"] = _mk_tile(
        "hyk_murex_wax_seal", "#681C6E", 0.36, False, 0.0,
        lambda dc, dh, s: (
            dc.ellipse([16, 16, s - 16, s - 16], outline=_rst_rgb_u8("#E2B854"), width=7),
            dc.arc([52, 52, s - 52, s - 52], 0, 300, fill=_rst_rgb_u8("#E8D6E8"), width=9),
            dh.arc([52, 52, s - 52, s - 52], 0, 300, fill=232, width=9),
        ),
    )
    tile_lib["hyk_kelp_twine"] = _mk_tile(
        "hyk_kelp_twine", "#284636", 0.62, False, 0.0,
        lambda dc, dh, s: [(dc.line([(0, yk), (s, yk)], fill=_rst_rgb_u8("#3E6850"), width=6), dh.line([(0, yk), (s, yk)], fill=190, width=6)) for yk in range(14, s, 24)],
        "bark.kelp.stipe",
    )

    # 5. `ring_sea_pirates`: Gold-on-Black *Hooked Sun* skull-and-hook emblem, black pitch prize-court seal, tarred marline
    def _d_pir_hooked_sun(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, s: int) -> None:
        c = s * 0.5
        dc.ellipse([16, 16, s - 16, s - 16], outline=_rst_rgb_u8("#EAB838"), width=7)
        dh.ellipse([16, 16, s - 16, s - 16], outline=235, width=7)
        for k in range(8):
            a = k * TAU / 8.0
            p0 = (c + math.cos(a) * 44, c + math.sin(a) * 44)
            p1 = (c + math.cos(a + 0.22) * 92, c + math.sin(a + 0.22) * 92)
            p2 = (c + math.cos(a + 0.48) * 74, c + math.sin(a + 0.48) * 74)
            dc.line([p0, p1, p2], fill=_rst_rgb_u8("#EAB838"), width=6)
            dh.line([p0, p1, p2], fill=242, width=6)
        dc.ellipse([c - 32, c - 36, c + 32, c + 24], fill=_rst_rgb_u8("#EAB838"))
        dh.ellipse([c - 32, c - 36, c + 32, c + 24], fill=246)
        for sx in (-12, 12):
            dc.ellipse([c + sx - 7, c - 14, c + sx + 7, c], fill=_rst_rgb_u8("#161415"))
            dh.ellipse([c + sx - 7, c - 14, c + sx + 7, c], fill=80)

    tile_lib["pir_hooked_sun_plaque"] = _mk_tile("pir_hooked_sun_plaque", "#161415", 0.36, False, 0.0, _d_pir_hooked_sun, "wood.tarred")
    tile_lib["pir_black_pitch_seal"] = _mk_tile(
        "pir_black_pitch_seal", "#1C1819", 0.32, False, 0.0,
        lambda dc, dh, s: (
            dc.ellipse([18, 18, s - 18, s - 18], outline=_rst_rgb_u8("#D8A634"), width=7),
            dc.arc([58, 58, s - 58, s - 58], 30, 290, fill=_rst_rgb_u8("#D8A634"), width=10),
            dh.arc([58, 58, s - 58, s - 58], 30, 290, fill=236, width=10),
        ),
    )

    # Extra specialized cargo material tiles (`Ranj` bark/resin, `BT-10` contraband phials, Ancient hull plate)
    tile_lib["throne_ranj_bark"] = _mk_tile(
        "throne_ranj_bark", "#7E321C", 0.64, False, 0.0,
        lambda dc, dh, s: [(dc.line([(xk, 0), (xk, s)], fill=_rst_rgb_u8("#A84828"), width=7), dh.line([(xk, 0), (xk, s)], fill=202, width=7)) for xk in range(18, s, 28)],
        "bark.paperbark",
    )
    tile_lib["throne_ranj_amber_resin"] = _mk_tile(
        "throne_ranj_amber_resin", "#DF641E", 0.30, False, 0.0,
        lambda dc, dh, s: [(dc.ellipse([gx - 22, gy - 22, gx + 22, gy + 22], fill=_rst_rgb_u8("#F49638")), dh.ellipse([gx - 22, gy - 22, gx + 22, gy + 22], fill=232)) for gx, gy in ((60, 62), (160, 68), (112, 148))],
    )
    tile_lib["smuggler_bt10_phial"] = _mk_tile(
        "smuggler_bt10_phial", "#58E6D8", 0.30, False, 0.0,
        lambda dc, dh, s: (dc.rectangle([0, s // 3, s, 2 * s // 3], fill=_rst_rgb_u8("#A8FFF4")), dh.rectangle([0, s // 3, s, 2 * s // 3], fill=235)),
    )
    emissive_tiles["smuggler_bt10_phial"] = (0.35, 0.92, 0.86)
    return emissive_tiles


def build_ringsea_throne_packaging_triads() -> List[Tuple[str, PropMeshBuilder, PropMeshBuilder, PropMeshBuilder]]:
    triads: List[Tuple[str, PropMeshBuilder, PropMeshBuilder, PropMeshBuilder]] = []

    # 1. `zeijani` (STRICT 0% FERROUS IRON / LEAD!)
    m_em = PropMeshBuilder("Emblem_zeijani")
    step_arch = [
        (-0.056, -0.052), (0.056, -0.052), (0.056, 0.008), (0.040, 0.008), (0.040, 0.032),
        (0.022, 0.032), (0.022, 0.054), (-0.022, 0.054), (-0.022, 0.032), (-0.040, 0.032), (-0.040, 0.008), (-0.056, 0.008),
    ]
    m_em.add_polygon_extrusion("zeij_spiral_arch_copper", step_arch, -0.001, 0.010, bevel=0.002)
    m_em.add_torus("zeij_silbaru_silver", 0.022, 0.004, n_maj=12, n_min=4, axis="z", offset=(0.0, -0.008, 0.012))

    m_sl = PropMeshBuilder("Seal_zeijani")
    tuff_oct = [(0.044 * math.cos(k * TAU / 8.0 + math.pi / 8.0), 0.044 * math.sin(k * TAU / 8.0 + math.pi / 8.0)) for k in range(8)]
    m_sl.add_polygon_extrusion("zeij_tuff_cuneiform_seal", tuff_oct, -0.001, 0.009, bevel=0.002)
    m_sl.add_torus("copper_hammered", 0.014, 0.0038, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.034, 0.009))

    m_fl = PropMeshBuilder("Flourish_zeijani")
    m_fl.add_torus("copper_hammered", 0.015, 0.0042, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.009))
    for sx, ang in ((-0.015, 0.20), (0.015, -0.20)):
        m_fl.add_trapezoid_prism("zeij_cave_hemp", (0.016, 0.006), (0.022, 0.007), 0.046, center=(sx, -0.004, 0.011), rot=_rot_z(ang))
        m_fl.add_ellipsoid("zeij_alecap_crock_glaze", (0.011, 0.014, 0.008), center=(sx * 1.45, -0.032, 0.012), n_seg=8, n_rings=4)
    triads.append(("zeijani", m_em, m_sl, m_fl))

    # 2. `islanders`
    m_em = PropMeshBuilder("Emblem_islanders")
    isl_shd = [(0.056 * math.cos(k * TAU / 10.0), 0.050 * math.sin(k * TAU / 10.0)) for k in range(10)]
    m_em.add_polygon_extrusion("isl_mamuli_moon_plaque", isl_shd, -0.001, 0.009, bevel=0.002)
    m_em.add_torus("placer_gold", 0.022, 0.0045, n_maj=12, n_min=4, axis="z", arc0=0.35, arc1=TAU - 0.35, offset=(0.0, -0.006, 0.012))

    m_sl = PropMeshBuilder("Seal_islanders")
    nac_d = [(0.045 * math.cos(k * TAU / 12.0), 0.045 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_sl.add_polygon_extrusion("isl_royal_nacre_seal", nac_d, -0.001, 0.008, bevel=0.002)
    m_sl.add_torus("hemp_rope", 0.014, 0.0038, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.034, 0.009))

    m_fl = PropMeshBuilder("Flourish_islanders")
    m_fl.add_torus("hemp_rope", 0.016, 0.005, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.028, 0.010))
    for sx, ang in ((-0.015, 0.22), (0.015, -0.22)):
        m_fl.add_trapezoid_prism("isl_hinggi_ikat", (0.018, 0.006), (0.025, 0.006), 0.050, center=(sx, -0.006, 0.011), rot=_rot_z(ang))
    triads.append(("islanders", m_em, m_sl, m_fl))

    # 3. `hookfleet`
    m_em = PropMeshBuilder("Emblem_hookfleet")
    hf_oct = [(0.056 * math.cos(k * TAU / 8.0 + math.pi / 8.0), 0.056 * math.sin(k * TAU / 8.0 + math.pi / 8.0)) for k in range(8)]
    m_em.add_polygon_extrusion("hf_truce_compass_plaque", hf_oct, -0.001, 0.010, bevel=0.002)
    m_em.add_cylinder("brass_machined", 0.016, 0.012, 0.007, n_seg=8, axis="z", center=(0.0, 0.0, 0.013))

    m_sl = PropMeshBuilder("Seal_hookfleet")
    hf_d = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_sl.add_polygon_extrusion("hf_truce_buoy_seal", hf_d, -0.001, 0.008, bevel=0.002)
    m_sl.add_torus("brass_machined", 0.032, 0.0038, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.0, 0.010))

    m_fl = PropMeshBuilder("Flourish_hookfleet")
    m_fl.add_torus("hf_tarred_hawser", 0.020, 0.0065, n_maj=12, n_min=5, axis="z", offset=(0.0, 0.022, 0.011))
    m_fl.add_cylinder("brass_machined", 0.007, 0.007, 0.042, n_seg=8, axis="x", center=(0.0, 0.004, 0.012))
    for sx in (-0.014, 0.014):
        m_fl.add_tube("hf_tarred_hawser", (sx * 0.6, -0.002, 0.011), (sx * 1.6, -0.048, 0.012), 0.0065, 0.0085, n_seg=7)
    triads.append(("hookfleet", m_em, m_sl, m_fl))

    # 4. `hykkousoi`
    m_em = PropMeshBuilder("Emblem_hykkousoi")
    pelta = [(-0.056, 0.018), (-0.028, 0.052), (0.0, 0.032), (0.028, 0.052), (0.056, 0.018), (0.044, -0.038), (0.0, -0.054), (-0.044, -0.038)]
    m_em.add_polygon_extrusion("hyk_nacre_trident_plaque", pelta, -0.001, 0.010, bevel=0.002)
    m_em.add_torus("cast_bronze", 0.018, 0.0036, n_maj=10, n_min=4, axis="z", offset=(0.0, -0.006, 0.012))

    m_sl = PropMeshBuilder("Seal_hykkousoi")
    hyk_d = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_sl.add_polygon_extrusion("hyk_murex_wax_seal", hyk_d, -0.001, 0.009, bevel=0.002)
    m_sl.add_torus("cast_bronze", 0.013, 0.0036, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.035, 0.009))

    m_fl = PropMeshBuilder("Flourish_hykkousoi")
    m_fl.add_torus("hyk_kelp_twine", 0.016, 0.005, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.026, 0.010))
    for sx, py_p in ((-0.016, -0.004), (0.0, -0.016), (0.016, -0.004)):
        m_fl.add_ellipsoid("isl_royal_nacre_seal", (0.010, 0.010, 0.009), center=(sx, py_p, 0.014), n_seg=8, n_rings=5)
        m_fl.add_tube("hyk_kelp_twine", (sx * 0.6, 0.018, 0.010), (sx * 1.3, -0.044, 0.011), 0.0045, 0.003, n_seg=6)
    triads.append(("hykkousoi", m_em, m_sl, m_fl))

    # 5. `ring_sea_pirates`
    m_em = PropMeshBuilder("Emblem_ring_sea_pirates")
    pir_pts = [(-0.050, 0.052), (0.050, 0.052), (0.056, -0.006), (0.0, -0.058), (-0.056, -0.006)]
    m_em.add_polygon_extrusion("pir_hooked_sun_plaque", pir_pts, -0.001, 0.010, bevel=0.002)
    m_em.add_torus("brass_machined", 0.020, 0.0038, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.004, 0.012))

    m_sl = PropMeshBuilder("Seal_ring_sea_pirates")
    pir_d = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m_sl.add_polygon_extrusion("pir_black_pitch_seal", pir_d, -0.001, 0.009, bevel=0.002)
    m_sl.add_cylinder("brass_machined", 0.015, 0.012, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.011))

    m_fl = PropMeshBuilder("Flourish_ring_sea_pirates")
    m_fl.add_torus("hf_tarred_hawser", 0.016, 0.0055, n_maj=10, n_min=4, axis="z", offset=(0.0, 0.026, 0.010))
    # Miniature forged boarding-hook + twin tarred marline tails
    m_fl.add_torus("oiled_iron", 0.016, 0.0045, n_maj=10, n_min=4, axis="z", arc0=0.8, arc1=4.8, offset=(0.0, -0.018, 0.013))
    for sx in (-0.016, 0.016):
        m_fl.add_tube("hf_tarred_hawser", (sx * 0.5, 0.016, 0.010), (sx * 1.4, -0.046, 0.011), 0.005, 0.0035, n_seg=6)
    triads.append(("ring_sea_pirates", m_em, m_sl, m_fl))

    return triads


def append_ringsea_throne_triads_to_kit(
    kit_path: Path,
    triads: List[Tuple[str, PropMeshBuilder, PropMeshBuilder, PropMeshBuilder]],
    tile_lib: Dict[str, TileData],
) -> int:
    """Non-destructively append the 5 Ring Sea & Throne packaging triads to `cultural_packaging_kit.glb` (`43 -> 48`)."""
    import sys as _sys
    for _p in (str(REPO_ROOT / "godot" / "tools"), str(REPO_ROOT / "core" / "charactermodels" / "tools")):
        if _p not in _sys.path:
            _sys.path.insert(0, _p)
    import glbio  # type: ignore
    from _trailside_pbr import assert_glb_100pct_pbr  # type: ignore

    assert kit_path.is_file(), f"Missing {kit_path}"
    j_old, b_old = glbio.read_glb(kit_path.read_bytes())

    owned_names = {f"{pfx}{cid}" for cid, _, _, _ in triads for pfx in ("Emblem_", "Seal_", "Flourish_", "Tag_", "Cloth_")}
    new_bvs: List[Dict[str, Any]] = []
    new_blobs: List[bytes] = []
    for bv in j_old.get("bufferViews", []):
        raw = bytes(b_old[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
        nbv: Dict[str, Any] = {"buffer": 0, "byteOffset": 0, "byteLength": len(raw)}
        if "target" in bv:
            nbv["target"] = bv["target"]
        if "byteStride" in bv:
            nbv["byteStride"] = bv["byteStride"]
        new_bvs.append(nbv)
        new_blobs.append(raw)

    kept_scene_nodes = [
        ni for ni in j_old["scenes"][0]["nodes"]
        if j_old["nodes"][ni].get("name", "") not in owned_names
    ]
    j_old["materials"] = [m for m in j_old.get("materials", []) if not m.get("name", "").startswith("mat_rst_")]

    used_tiles = sorted({t for _, be, bs, bf in triads for mb in (be, bs, bf) for t in mb._pos.keys()})
    diel_t = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_t = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    mat_idx_by_name: Dict[str, int] = {}

    def _add_kit_mat(mname: str, is_met: bool, tlist: List[str]) -> None:
        ab, ob, nb, _, mp = _rst_pack_sheet_1k_512(tlist, tile_lib, mname)
        uv_map.update(mp)
        tb = len(j_old["textures"])
        for sfx, rb in (("albedo", ab), ("orm", ob), ("normal", nb)):
            bvi = len(new_bvs)
            new_bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(rb)})
            new_blobs.append(rb)
            imi = len(j_old["images"])
            j_old["images"].append({"name": f"{mname}_{sfx}", "bufferView": bvi, "mimeType": "image/jpeg"})
            j_old["textures"].append({"sampler": 0, "source": imi})
        mi = len(j_old["materials"])
        j_old["materials"].append({
            "name": mname,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tb + 0},
                "metallicFactor": 1.0 if is_met else 0.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tb + 1},
            },
            "normalTexture": {"index": tb + 2, "scale": 1.0},
            "occlusionTexture": {"index": tb + 1, "strength": 0.88},
            "doubleSided": False,
        })
        mat_idx_by_name[mname] = mi

    if diel_t:
        _add_kit_mat("mat_rst_diel", False, diel_t)
    if met_t:
        _add_kit_mat("mat_rst_met", True, met_t)

    def _put_acc(arr: np.ndarray, ctype: int, atype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bvi = len(new_bvs)
        new_bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        new_blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bvi, "byteOffset": 0, "componentType": ctype, "count": int(len(arr)), "type": atype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(j_old["accessors"])
        j_old["accessors"].append(a_obj)
        return ai

    def _compile_kit_mesh(mname: str, mb: PropMeshBuilder) -> int:
        prims = mb.compile_primitives(uv_map)
        g_prims = []
        for p in prims:
            pos = p["pos"]
            idx = p["idx"]
            uv2 = _rst_compute_uv2(pos, p["nrm"], idx)
            g_prims.append({
                "attributes": {
                    "POSITION": _put_acc(pos, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_acc(p["nrm"], 5126, "VEC3", 34962),
                    "TANGENT": _put_acc(p["tan"], 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_acc(p["uv"], 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_acc(uv2, 5126, "VEC2", 34962),
                },
                "indices": _put_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963),
                "material": mat_idx_by_name[p["material"]],
                "mode": 4,
            })
        mi = len(j_old["meshes"])
        j_old["meshes"].append({"name": f"{mname}_mesh", "primitives": g_prims})
        return mi

    for cid, mb_em, mb_sl, mb_fl in triads:
        if cid == "zeijani":
            for mb_z in (mb_em, mb_sl, mb_fl):
                for tl in mb_z._pos.keys():
                    assert not any(b in tl for b in ("iron", "steel", "lead")), f"Zeijani triad uses forbidden metal {tl}!"
        mi_em = _compile_kit_mesh(f"Emblem_{cid}", mb_em)
        mi_sl = _compile_kit_mesh(f"Seal_{cid}", mb_sl)
        mi_fl = _compile_kit_mesh(f"Flourish_{cid}", mb_fl)
        for n_name, m_idx in (
            (f"Emblem_{cid}", mi_em),
            (f"Seal_{cid}", mi_sl),
            (f"Flourish_{cid}", mi_fl),
            (f"Tag_{cid}", mi_em),
            (f"Cloth_{cid}", mi_fl),
        ):
            ni = len(j_old["nodes"])
            j_old["nodes"].append({"name": n_name, "mesh": m_idx})
            kept_scene_nodes.append(ni)

    j_old["scenes"][0]["nodes"] = kept_scene_nodes
    off = 0
    packed: List[bytes] = []
    for i, raw in enumerate(new_blobs):
        pad = (-off) % 4
        if pad:
            packed.append(b"\x00" * pad)
            off += pad
        new_bvs[i]["byteOffset"] = off
        new_bvs[i]["byteLength"] = len(raw)
        packed.append(raw)
        off += len(raw)
    tail = (-off) % 4
    if tail:
        packed.append(b"\x00" * tail)
        off += tail
    bin_final = b"".join(packed)
    j_old["bufferViews"] = new_bvs
    j_old["buffers"] = [{"byteLength": len(bin_final)}]
    js = json.dumps(j_old, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    kit_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(bin_final))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(bin_final), 0x004E4942) + bin_final
    )
    assert_glb_100pct_pbr(kit_path)
    emblem_cults = {
        j_old["nodes"][ni]["name"][len("Emblem_"):]
        for ni in kept_scene_nodes
        if j_old["nodes"][ni].get("name", "").startswith("Emblem_")
    }
    return len(emblem_cults)


def _rst_cargo_sockets(
    front_xyz: Tuple[float, float, float],
    top_xyz: Tuple[float, float, float],
    tie_xyz: Tuple[float, float, float],
) -> List[SocketSpec]:
    base = list(_std_sockets(front_xyz=front_xyz, top_xyz=top_xyz, tie_xyz=tie_xyz, include_short_aliases=True))
    by_nm = {s.name: s for s in base}
    f_sk, t_sk, c_sk = by_nm["Socket_Emblem_Front"], by_nm["Socket_Seal_Top"], by_nm["Socket_Flourish_Tie"]
    base.extend([
        SocketSpec("Socket_ShippingTag", tuple(f_sk.pos.tolist()), tuple(f_sk.normal.tolist()), tuple(f_sk.up_hint.tolist()), True),
        SocketSpec("Socket_CultureSeal", tuple(t_sk.pos.tolist()), tuple(t_sk.normal.tolist()), tuple(t_sk.up_hint.tolist()), True),
        SocketSpec("Socket_TrimCloth", tuple(c_sk.pos.tolist()), tuple(c_sk.normal.tolist()), tuple(c_sk.up_hint.tolist()), True),
    ])
    return base


def export_ringsea_throne_cargo_glb_1k(
    out_path: Path,
    prop_name: str,
    mb: PropMeshBuilder,
    sockets: List[SocketSpec],
    tile_lib: Dict[str, TileData],
    emissive_tiles: Dict[str, Tuple[float, float, float]],
) -> Tuple[int, int, np.ndarray, np.ndarray]:
    import sys as _sys
    for _p in (str(REPO_ROOT / "godot" / "tools"),):
        if _p not in _sys.path:
            _sys.path.insert(0, _p)
    from _trailside_pbr import assert_glb_100pct_pbr  # type: ignore

    used_tiles = sorted(mb._pos.keys())
    diel_tiles = [t for t in used_tiles if not tile_lib[t].is_metal]
    met_tiles = [t for t in used_tiles if tile_lib[t].is_metal]

    uv_map: Dict[str, Tuple[str, int, int, int, int]] = {}
    tex_packs: List[Tuple[str, bool, bytes, bytes, bytes, Optional[bytes]]] = []
    if diel_tiles:
        ab, ob, nb, eb, md = _rst_pack_sheet_1k_512(diel_tiles, tile_lib, "mat_dielectric", emissive_tiles=emissive_tiles)
        uv_map.update(md)
        tex_packs.append(("mat_dielectric", False, ab, ob, nb, eb))
    if met_tiles:
        ab, ob, nb, eb, mm_u = _rst_pack_sheet_1k_512(met_tiles, tile_lib, "mat_metallic", emissive_tiles=emissive_tiles)
        uv_map.update(mm_u)
        tex_packs.append(("mat_metallic", True, ab, ob, nb, eb))

    prims = mb.compile_primitives(uv_map)
    bin_chunks: List[bytes] = []
    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    byte_offset = 0

    def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        bv_idx = len(bvs)
        ent: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
        if target is not None:
            ent["target"] = target
        bvs.append(ent)
        bin_chunks.append(raw + (b"\x00" * pad))
        byte_offset += len(raw) + pad
        return bv_idx

    def _append_acc(arr: np.ndarray, ctype: int, atype: str, target: Optional[int], minmax: bool = False) -> int:
        bv = _append_bv(np.ascontiguousarray(arr).tobytes(), target=target)
        a: Dict[str, Any] = {"bufferView": bv, "byteOffset": 0, "componentType": ctype, "count": int(len(arr)), "type": atype}
        if minmax:
            a["min"] = [float(x) for x in arr.min(axis=0)]
            a["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a)
        return ai

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    materials: List[Dict[str, Any]] = []
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]

    for mat_name, is_metal, alb_b, orm_b, nrm_b, em_b in tex_packs:
        tb = len(textures)
        for sfx, raw_b in (("albedo", alb_b), ("orm", orm_b), ("normal", nrm_b)):
            bv_i = _append_bv(raw_b, None)
            im_i = len(images)
            images.append({"name": f"{mat_name}_{sfx}", "bufferView": bv_i, "mimeType": "image/jpeg"})
            textures.append({"sampler": 0, "source": im_i})
        mat_obj: Dict[str, Any] = {
            "name": mat_name,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tb + 0},
                "metallicFactor": 1.0 if is_metal else 0.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tb + 1},
            },
            "normalTexture": {"index": tb + 2, "scale": 1.0},
            "occlusionTexture": {"index": tb + 1, "strength": 0.88},
            "doubleSided": False,
        }
        if em_b is not None:
            bv_e = _append_bv(em_b, None)
            im_e = len(images)
            images.append({"name": f"{mat_name}_emissive", "bufferView": bv_e, "mimeType": "image/jpeg"})
            tx_e = len(textures)
            textures.append({"sampler": 0, "source": im_e})
            mat_obj["emissiveTexture"] = {"index": tx_e}
            mat_obj["emissiveFactor"] = [2.0, 2.0, 2.0]
        materials.append(mat_obj)
    mat_idx_map = {m["name"]: i for i, m in enumerate(materials)}

    g_prims = []
    all_pts = []
    total_tris = 0
    for p in prims:
        pos = p["pos"]
        idx = p["idx"]
        uv2 = _rst_compute_uv2(pos, p["nrm"], idx)
        all_pts.append(pos)
        total_tris += len(idx) // 3
        g_prims.append({
            "attributes": {
                "POSITION": _append_acc(pos, 5126, "VEC3", 34962, minmax=True),
                "NORMAL": _append_acc(p["nrm"], 5126, "VEC3", 34962),
                "TANGENT": _append_acc(p["tan"], 5126, "VEC4", 34962),
                "TEXCOORD_0": _append_acc(p["uv"], 5126, "VEC2", 34962),
                "TEXCOORD_1": _append_acc(uv2, 5126, "VEC2", 34962),
            },
            "indices": _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963),
            "material": mat_idx_map[p["material"]],
            "mode": 4,
        })

    nodes: List[Dict[str, Any]] = [{"name": prop_name, "mesh": 0}]
    child_indices = []
    for sk in sockets:
        ci = len(nodes)
        child_indices.append(ci)
        nodes.append({
            "name": sk.name,
            "translation": [round(float(v), 5) for v in sk.pos],
            "rotation": _socket_quat_from_normal(sk.normal, sk.up_hint),
        })
    if child_indices:
        nodes[0]["children"] = child_indices

    gltf_dict = {
        "asset": {"version": "2.0", "generator": "build_modular_trade_cargo_props.py (ringsea_throne_1k)"},
        "scene": 0,
        "scenes": [{"name": prop_name, "nodes": [0]}],
        "nodes": nodes,
        "meshes": [{"name": f"{prop_name}_mesh", "primitives": g_prims}],
        "materials": materials,
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accs,
        "bufferViews": bvs,
        "buffers": [{"byteLength": byte_offset}],
    }
    js = json.dumps(gltf_dict, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    bin_blob = b"".join(bin_chunks)
    total_len = 28 + len(js) + len(bin_blob)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, total_len)
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(bin_blob), 0x004E4942) + bin_blob
    )
    assert_glb_100pct_pbr(out_path)
    p_cat = np.vstack(all_pts)
    return total_tris, total_len, p_cat.min(axis=0), p_cat.max(axis=0)


def build_10_ringsea_throne_cargo_props() -> List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]]:
    specs: List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, List[SocketSpec]]] = []

    # 1. `zeijani_alecap_fungal_crock_rack.glb` (`0.50 x 0.42 x 0.40 m`, 0% iron!)
    m = PropMeshBuilder("zeijani_alecap_fungal_crock_rack")
    m.add_box("willow_wicker", (0.48, 0.032, 0.40), center=(0.0, 0.016, 0.0))
    for sx in (-0.224, 0.224):
        for sz in (-0.184, 0.184):
            m.add_box("cedar_warm", (0.030, 0.24, 0.030), center=(sx, 0.13, sz))
    for sy in (0.10, 0.22):
        for sz in (-0.192, 0.192):
            m.add_box("copper_hammered", (0.485, 0.024, 0.014), center=(0.0, sy, sz))
        for sx in (-0.232, 0.232):
            m.add_box("copper_hammered", (0.014, 0.024, 0.405), center=(sx, sy, 0.0))
    m.add_box("reed_mat", (0.020, 0.21, 0.39), center=(0.0, 0.125, 0.0))
    m.add_box("reed_mat", (0.47, 0.21, 0.020), center=(0.0, 0.125, 0.0))
    for cx_c in (-0.115, 0.115):
        for cz_c in (-0.095, 0.095):
            m.add_lathe("zeij_alecap_crock_glaze", [(0.0, 0.032), (0.072, 0.045), (0.088, 0.165), (0.078, 0.295), (0.056, 0.348), (0.064, 0.368), (0.0, 0.368)], n_seg=14, offset=(cx_c, 0.0, cz_c))
            m.add_cylinder("zeij_tuff_cuneiform_seal", 0.052, 0.046, 0.032, n_seg=12, center=(cx_c, 0.382, cz_c))
            m.add_torus("zeij_cave_hemp", 0.060, 0.008, n_maj=12, n_min=4, offset=(cx_c, 0.352, cz_c))
    m.add_box("zeij_tuff_cuneiform_seal", (0.14, 0.082, 0.015), center=(0.0, 0.16, 0.200))
    sk = m.normalize_to_envelope((0.50, 0.42, 0.40), _rst_cargo_sockets((0.0, 0.16, 0.206), (0.115, 0.396, 0.095), (0.21, 0.22, 0.195)))
    specs.append(("zeijani_alecap_fungal_crock_rack", (0.50, 0.42, 0.40), m, sk))

    # 2. `zeijani_silbaru_silver_tuff_coffer.glb` (`0.50 x 0.38 x 0.34 m`, 0% iron!)
    m = PropMeshBuilder("zeijani_silbaru_silver_tuff_coffer")
    m.add_trapezoid_prism("zeij_tuff_cuneiform_seal", (0.485, 0.365), (0.465, 0.348), 0.215, center=(0.0, 0.108, 0.0))
    for sx in (-0.228, 0.228):
        for sz in (-0.168, 0.168):
            m.add_box("cast_bronze", (0.038, 0.220, 0.038), center=(sx, 0.110, sz))
        m.add_torus("cast_bronze", 0.042, 0.009, n_maj=10, n_min=4, axis="x", arc0=math.pi, arc1=TAU, offset=(sx * 1.04, 0.125, 0.0))
    m.add_box("zeij_alecap_crock_glaze", (0.42, 0.022, 0.30), center=(0.0, 0.212, 0.0))
    for ix in (-0.115, 0.0, 0.115):
        m.add_trapezoid_prism("zeij_silbaru_silver", (0.092, 0.22), (0.076, 0.19), 0.056, center=(ix, 0.245, 0.015))
    for ix in (-0.062, 0.062):
        m.add_trapezoid_prism("zeij_silbaru_silver", (0.088, 0.20), (0.072, 0.17), 0.052, center=(ix, 0.295, 0.010))
    m.add_box("zeij_tuff_cuneiform_seal", (0.468, 0.032, 0.18), center=(0.0, 0.305, -0.095), rot=_rot_x(-0.34))
    m.add_box("zeij_spiral_arch_copper", (0.135, 0.092, 0.016), center=(0.0, 0.125, 0.182))
    sk = m.normalize_to_envelope((0.50, 0.38, 0.34), _rst_cargo_sockets((0.0, 0.125, 0.188), (0.0, 0.325, 0.010), (0.19, 0.16, 0.180)))
    specs.append(("zeijani_silbaru_silver_tuff_coffer", (0.50, 0.38, 0.34), m, sk))

    # 3. `kautoa_shell_money_pearl_chest.glb` (`0.50 x 0.38 x 0.36 m`)
    m = PropMeshBuilder("kautoa_shell_money_pearl_chest")
    m.add_trapezoid_prism("hardwood_dark", (0.485, 0.365), (0.468, 0.352), 0.225, center=(0.0, 0.113, 0.0))
    for sx in (-0.228, 0.228):
        for sz in (-0.168, 0.168):
            m.add_box("brass_machined", (0.034, 0.228, 0.034), center=(sx, 0.114, sz))
    m.add_box("isl_hinggi_ikat", (0.43, 0.024, 0.31), center=(0.0, 0.222, 0.0))
    # Coiled sennit & nacre shell-money hanks + lustrous pearls + gold mamuli atop velvet/ikat cushion!
    for cx_s, cz_s in ((-0.105, 0.02), (0.105, 0.02)):
        m.add_torus("isl_royal_nacre_seal", 0.072, 0.022, n_maj=16, n_min=6, offset=(cx_s, 0.252, cz_s))
        m.add_torus("hemp_rope", 0.048, 0.012, n_maj=12, n_min=4, offset=(cx_s, 0.272, cz_s))
    for px, pz, pr in ((0.0, 0.03, 0.026), (-0.032, 0.065, 0.020), (0.035, 0.062, 0.021), (0.0, -0.02, 0.022)):
        m.add_ellipsoid("isl_royal_nacre_seal", (pr, pr * 0.92, pr), center=(px, 0.256, pz), n_seg=10, n_rings=6)
    m.add_torus("placer_gold", 0.036, 0.008, n_maj=12, n_min=4, offset=(0.0, 0.278, 0.02), rot=_rot_x(0.35))
    m.add_box("hardwood_dark", (0.472, 0.030, 0.19), center=(0.0, 0.318, -0.095), rot=_rot_x(-0.38))
    m.add_box("isl_mamuli_moon_plaque", (0.14, 0.088, 0.015), center=(0.0, 0.125, 0.182))
    sk = m.normalize_to_envelope((0.50, 0.38, 0.36), _rst_cargo_sockets((0.0, 0.125, 0.188), (0.0, 0.342, -0.06), (0.19, 0.18, 0.180)))
    specs.append(("kautoa_shell_money_pearl_chest", (0.50, 0.38, 0.36), m, sk))

    # 4. `islander_hinggi_tapa_cloth_bale.glb` (`0.54 x 0.40 x 0.38 m`)
    m = PropMeshBuilder("islander_hinggi_tapa_cloth_bale")
    m.add_box("reed_mat", (0.52, 0.034, 0.38), center=(0.0, 0.017, 0.0))
    for bz, t_mat in ((-0.095, "isl_hinggi_ikat"), (0.095, "isl_tapa_barkcloth")):
        m.add_cylinder(t_mat, 0.086, 0.086, 0.49, n_seg=16, axis="x", center=(0.0, 0.118, bz))
    for bz, t_mat in ((-0.055, "isl_tapa_barkcloth"), (0.055, "isl_hinggi_ikat")):
        m.add_cylinder(t_mat, 0.078, 0.078, 0.46, n_seg=16, axis="x", center=(0.0, 0.258, bz))
    m.add_box("cedar_warm", (0.48, 0.024, 0.32), center=(0.0, 0.346, 0.0))
    for sx_b in (-0.155, 0.0, 0.155):
        m.add_torus("hemp_rope", 0.188, 0.011, n_maj=16, n_min=5, axis="x", scale_xz=(0.95, 1.02), offset=(sx_b, 0.188, 0.0))
    m.add_box("isl_mamuli_moon_plaque", (0.14, 0.085, 0.014), center=(0.0, 0.175, 0.190))
    sk = m.normalize_to_envelope((0.54, 0.40, 0.38), _rst_cargo_sockets((0.0, 0.175, 0.196), (0.0, 0.362, 0.0), (0.155, 0.335, 0.172)))
    specs.append(("islander_hinggi_tapa_cloth_bale", (0.54, 0.40, 0.38), m, sk))

    # 5. `valapo_charcoal_iron_bloom_cradle.glb` (`0.54 x 0.40 x 0.32 m`)
    m = PropMeshBuilder("valapo_charcoal_iron_bloom_cradle")
    for sz in (-0.152, 0.152):
        m.add_cylinder("frostoat_straw", 0.028, 0.028, 0.53, n_seg=12, axis="x", center=(0.0, 0.028, sz))
    for sx in (-0.215, 0.215):
        m.add_box("hardwood_dark", (0.048, 0.048, 0.38), center=(sx, 0.068, 0.0))
        m.add_torus("hemp_rope", 0.148, 0.011, n_maj=16, n_min=5, axis="x", scale_xz=(0.86, 1.04), offset=(sx * 0.72, 0.165, 0.0))
    # 5 heavy forged Valapo charcoal-iron blooms on bed of kiln charcoal!
    m.add_box("kiln_charcoal", (0.40, 0.036, 0.28), center=(0.0, 0.085, 0.0))
    for bz in (-0.095, 0.0, 0.095):
        m.add_trapezoid_prism("oiled_iron", (0.41, 0.078), (0.37, 0.064), 0.078, center=(0.0, 0.142, bz))
    for tz in (-0.052, 0.052):
        m.add_trapezoid_prism("oiled_iron", (0.38, 0.076), (0.34, 0.062), 0.076, center=(0.0, 0.218, tz))
    m.add_cylinder("frostoat_straw", 0.018, 0.018, 0.34, n_seg=10, axis="z", center=(0.0, 0.272, 0.0))
    m.add_box("isl_mamuli_moon_plaque", (0.14, 0.080, 0.014), center=(0.0, 0.135, 0.188))
    sk = m.normalize_to_envelope((0.54, 0.40, 0.32), _rst_cargo_sockets((0.0, 0.135, 0.194), (0.0, 0.292, 0.0), (0.155, 0.218, 0.172)))
    specs.append(("valapo_charcoal_iron_bloom_cradle", (0.54, 0.40, 0.32), m, sk))

    # 6. `port_mira_ranjrum_cask_pallet.glb` (`0.56 x 0.44 x 0.42 m`)
    m = PropMeshBuilder("port_mira_ranjrum_cask_pallet")
    m.add_box("hardwood_dark", (0.545, 0.032, 0.425), center=(0.0, 0.016, 0.0))
    for sx in (-0.135, 0.135):
        for sz in (-0.135, 0.135):
            m.add_trapezoid_prism("birch_tar_pitch", (0.095, 0.068), (0.055, 0.062), 0.055, center=(sx, 0.058, sz))
        # Coopered horizontal `ranjrum` hogshead cask w/ 4 brass hoops & brass bung!
        cask_p = [(0.0, -0.195), (0.112, -0.195), (0.136, -0.095), (0.142, 0.0), (0.136, 0.095), (0.112, 0.195), (0.0, 0.195)]
        m.add_lathe("oak_keg", cask_p, n_seg=18, axis="z", offset=(sx, 0.218, 0.0))
        for hz, hr in ((-0.155, 0.122), (-0.065, 0.138), (0.065, 0.138), (0.155, 0.122)):
            m.add_torus("brass_machined", hr, 0.0085, n_maj=18, n_min=4, axis="z", offset=(sx, 0.218, hz))
        m.add_cylinder("brass_machined", 0.022, 0.019, 0.022, n_seg=10, center=(sx, 0.365, 0.0))
    m.add_torus("hf_tarred_hawser", 0.245, 0.011, n_maj=20, n_min=5, axis="z", scale_xz=(1.12, 0.78), offset=(0.0, 0.205, 0.0))
    m.add_box("hf_truce_compass_plaque", (0.145, 0.088, 0.015), center=(0.0, 0.195, 0.208))
    sk = m.normalize_to_envelope((0.56, 0.44, 0.42), _rst_cargo_sockets((0.0, 0.195, 0.215), (0.135, 0.382, 0.0), (0.215, 0.225, 0.195)))
    specs.append(("port_mira_ranjrum_cask_pallet", (0.56, 0.44, 0.42), m, sk))

    # 7. `hookfleet_salvage_alloy_bundle.glb` (`0.56 x 0.40 x 0.34 m`)
    m = PropMeshBuilder("hookfleet_salvage_alloy_bundle")
    for sx in (-0.195, 0.195):
        m.add_box("hardwood_dark", (0.056, 0.048, 0.385), center=(sx, 0.024, 0.0))
    # Torch-cut Ancient hull plates + cupronickel high-pressure condenser pipes + brass valve wheel!
    for py_p, w_p, d_p in ((0.065, 0.51, 0.35), (0.098, 0.48, 0.32)):
        m.add_box("ancient_alloy", (w_p, 0.026, d_p), center=(0.0, py_p, 0.0))
    for pz_pipe in (-0.088, 0.0, 0.088):
        m.add_cylinder("tin_pewter", 0.038, 0.038, 0.53, n_seg=14, axis="x", center=(0.0, 0.156, pz_pipe))
        for sx_fl in (-0.252, 0.252):
            m.add_cylinder("brass_machined", 0.050, 0.050, 0.016, n_seg=12, axis="x", center=(sx_fl, 0.156, pz_pipe))
    for pz_up in (-0.046, 0.046):
        m.add_cylinder("copper_hammered", 0.034, 0.034, 0.49, n_seg=14, axis="x", center=(0.0, 0.225, pz_up))
    m.add_torus("brass_machined", 0.062, 0.010, n_maj=14, n_min=5, offset=(0.0, 0.285, 0.0))
    for sx_ch in (-0.155, 0.155):
        m.add_torus("oiled_iron", 0.162, 0.012, n_maj=16, n_min=5, axis="x", scale_xz=(0.86, 1.05), offset=(sx_ch, 0.155, 0.0))
    m.add_box("hf_truce_compass_plaque", (0.14, 0.082, 0.014), center=(0.0, 0.145, 0.188))
    sk = m.normalize_to_envelope((0.56, 0.40, 0.34), _rst_cargo_sockets((0.0, 0.145, 0.194), (0.0, 0.302, 0.0), (0.155, 0.225, 0.176)))
    specs.append(("hookfleet_salvage_alloy_bundle", (0.56, 0.40, 0.34), m, sk))

    # 8. `throne_wild_ranj_resin_fardel.glb` (`0.50 x 0.38 x 0.36 m`, 0% iron!)
    m = PropMeshBuilder("throne_wild_ranj_resin_fardel")
    m.add_ellipsoid("palm_matting", (0.242, 0.125, 0.182), center=(0.0, 0.125, 0.0), n_seg=16, n_rings=6, flat_bottom=True)
    m.add_box("buckskin_tan", (0.42, 0.030, 0.31), center=(0.0, 0.195, 0.0))
    # Bundled fumarole-cured `Ranj` bark quills along X + translucent amber `Ranj` resin blocks on top!
    for qz in (-0.088, -0.030, 0.030, 0.088):
        m.add_cylinder("throne_ranj_bark", 0.028, 0.026, 0.45, n_seg=12, axis="x", center=(0.0, 0.238, qz))
    for rx_b, rz_b in ((-0.085, -0.025), (0.085, 0.025), (0.0, 0.0)):
        m.add_trapezoid_prism("throne_ranj_amber_resin", (0.105, 0.095), (0.085, 0.078), 0.068, center=(rx_b, 0.298, rz_b), rot=_rot_y(0.18))
    for sx_l in (-0.135, 0.135):
        m.add_torus("rawhide_lash", 0.172, 0.010, n_maj=16, n_min=4, axis="x", scale_xz=(0.94, 1.04), offset=(sx_l, 0.168, 0.0))
    m.add_box("buckskin_tan", (0.135, 0.082, 0.014), center=(0.0, 0.135, 0.182))
    sk = m.normalize_to_envelope((0.50, 0.38, 0.36), _rst_cargo_sockets((0.0, 0.135, 0.188), (0.0, 0.338, 0.0), (0.135, 0.185, 0.178)))
    specs.append(("throne_wild_ranj_resin_fardel", (0.50, 0.38, 0.36), m, sk))

    # 9. `pirate_prize_plunder_sea_chest.glb` (`0.52 x 0.40 x 0.38 m`)
    m = PropMeshBuilder("pirate_prize_plunder_sea_chest")
    m.add_trapezoid_prism("charred_oak", (0.505, 0.385), (0.485, 0.368), 0.228, center=(0.0, 0.114, 0.0))
    for sx in (-0.238, 0.238):
        for sz in (-0.178, 0.178):
            m.add_box("oiled_iron", (0.036, 0.232, 0.036), center=(sx, 0.116, sz))
        m.add_torus("oiled_iron", 0.044, 0.009, n_maj=10, n_min=4, axis="x", arc0=math.pi, arc1=TAU, offset=(sx * 1.03, 0.135, 0.0))
    for bx_s in (-0.135, 0.135):
        m.add_box("oiled_iron", (0.028, 0.232, 0.382), center=(bx_s, 0.116, 0.0))
    # Overflowing captured bullion bars, gold/silver coins, & wax-sealed prize ledgers + propped iron-bound sea-chest lid!
    m.add_box("velvet_plum", (0.44, 0.022, 0.32), center=(0.0, 0.224, 0.0))
    for gx_i in (-0.11, -0.02):
        m.add_trapezoid_prism("placer_gold", (0.088, 0.18), (0.072, 0.15), 0.052, center=(gx_i, 0.258, 0.02))
    for cx_c, cz_c, c_tl in ((0.06, 0.06, "coin_gold"), (0.12, 0.04, "coin_silver"), (0.09, -0.02, "coin_gold")):
        m.add_cylinder(c_tl, 0.032, 0.032, 0.046, n_seg=12, center=(cx_c, 0.256, cz_c))
    m.add_box("cloth_madder", (0.13, 0.036, 0.18), center=(0.11, 0.268, 0.01), rot=_rot_z(-0.18))
    m.add_box("charred_oak", (0.488, 0.034, 0.20), center=(0.0, 0.328, -0.105), rot=_rot_x(-0.42))
    m.add_box("pir_hooked_sun_plaque", (0.14, 0.092, 0.016), center=(0.0, 0.132, 0.190))
    sk = m.normalize_to_envelope((0.52, 0.40, 0.38), _rst_cargo_sockets((0.0, 0.132, 0.196), (0.0, 0.352, -0.06), (0.19, 0.18, 0.188)))
    specs.append(("pirate_prize_plunder_sea_chest", (0.52, 0.40, 0.38), m, sk))

    # 10. `smuggler_false_bottom_amphora_crate.glb` (`0.50 x 0.42 x 0.44 m`)
    m = PropMeshBuilder("smuggler_false_bottom_amphora_crate")
    m.add_box("hardwood_dark", (0.48, 0.024, 0.38), center=(0.0, 0.012, -0.015))
    # Pried-open lower false-bottom smugglers' drawer jutting forward along `+Z` (`y = 0.02..0.115`) w/ glowing `BT-10` phials!
    m.add_box("cedar_warm", (0.43, 0.088, 0.34), center=(0.0, 0.064, 0.038))
    m.add_box("baize_felt", (0.39, 0.018, 0.29), center=(0.0, 0.098, 0.038))
    for px_p in (-0.12, -0.04, 0.04, 0.12):
        m.add_cylinder("smuggler_bt10_phial", 0.022, 0.022, 0.16, n_seg=12, axis="z", center=(px_p, 0.118, 0.055))
        m.add_cylinder("brass_machined", 0.024, 0.024, 0.024, n_seg=10, axis="z", center=(px_p, 0.118, 0.142))
    # Upper slatted olive-amphora crate deck (`y = 0.145..0.44`) cradling 2 terracotta amphorae in straw!
    m.add_box("timber_stave", (0.48, 0.024, 0.38), center=(0.0, 0.155, -0.015))
    for sx in (-0.228, 0.228):
        for sz in (-0.192, 0.162):
            m.add_box("hardwood_dark", (0.032, 0.27, 0.032), center=(sx, 0.285, sz))
    for sy in (0.225, 0.345):
        for sz in (-0.198, 0.168):
            m.add_box("timber_stave", (0.488, 0.034, 0.016), center=(0.0, sy, sz))
        for sx in (-0.234, 0.234):
            m.add_box("timber_stave", (0.016, 0.034, 0.382), center=(sx, sy, -0.015))
    for ax in (-0.108, 0.108):
        m.add_torus("frostoat_straw", 0.082, 0.024, n_maj=12, n_min=5, offset=(ax, 0.185, -0.015))
        m.add_lathe("stoneware_glaze", [(0.0, 0.168), (0.068, 0.195), (0.092, 0.295), (0.042, 0.385), (0.052, 0.425), (0.0, 0.425)], n_seg=14, offset=(ax, 0.0, -0.015))
        m.add_cylinder("resin_bung", 0.036, 0.030, 0.026, n_seg=10, center=(ax, 0.434, -0.015))
    m.add_box("pir_hooked_sun_plaque", (0.14, 0.078, 0.014), center=(0.0, 0.285, 0.178))
    sk = m.normalize_to_envelope((0.50, 0.42, 0.44), _rst_cargo_sockets((0.0, 0.285, 0.185), (0.108, 0.436, -0.015), (0.19, 0.345, 0.175)))
    specs.append(("smuggler_false_bottom_amphora_crate", (0.50, 0.42, 0.44), m, sk))

    return specs


def build_ringsea_throne_expansion(tile_lib: Optional[Dict[str, TileData]] = None) -> None:
    OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    if tile_lib is None:
        tile_lib = synthesize_tile_library()
    emissive_tiles = register_ringsea_throne_cargo_tiles(tile_lib)

    kit_path = OUT_TRADE_DIR / "cultural_packaging_kit.glb"
    triads = build_ringsea_throne_packaging_triads()
    n_cults = append_ringsea_throne_triads_to_kit(kit_path, triads, tile_lib)
    print(f"[PACKAGING] Appended 5 Ring Sea & Throne triads -> {n_cults} total Emblem_<c> cultures in {kit_path.name}")
    assert n_cults >= 48, f"Expected >= 48 packaging cultures in {kit_path}, got {n_cults}"

    specs = build_10_ringsea_throne_cargo_props()
    assert len(specs) == 10
    zero_iron_cargo = {
        "zeijani_alecap_fungal_crock_rack",
        "zeijani_silbaru_silver_tuff_coffer",
        "throne_wild_ranj_resin_fardel",
    }
    for idx, (pname, target_wdh, mb, sockets) in enumerate(specs, 1):
        if pname in zero_iron_cargo:
            for tl in mb._pos.keys():
                assert not any(bad in tl for bad in ("iron", "steel", "lead")), f"{pname} violates 0%-iron law with tile {tl}!"
        out_p = OUT_TRADE_DIR / f"{pname}.glb"
        tris, nbytes, bmin, bmax = export_ringsea_throne_cargo_glb_1k(out_p, pname, mb, sockets, tile_lib, emissive_tiles)
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 0.0005, f"{pname} min_y={bmin[1]} != 0.0"
        snames = {s.name for s in sockets}
        assert {"Socket_Emblem", "Socket_Seal", "Socket_Flourish", "Socket_Emblem_Front", "Socket_Seal_Top", "Socket_Flourish_Tie"}.issubset(snames)
        print(
            f"  [{idx:>2}/10] {pname + '.glb':<40} | {tris:>4d} tris | "
            f"{span[0]:.3f} x {span[2]:.3f} x {span[1]:.3f} m | min_y={bmin[1]:+.5f} | {nbytes / 1024.0:5.1f} KB"
        )


if __name__ == "__main__":
    import sys as _sys_cli
    if "--ringsea-throne" in _sys_cli.argv:
        build_ringsea_throne_expansion()
    else:
        main()
