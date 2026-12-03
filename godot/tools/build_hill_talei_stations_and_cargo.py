#!/usr/bin/env python3
"""
Hill Talei (Ausari) Hero Stations & Modular Trade Cargo Generator
Outputs 3 binary glTF 2.0 (.glb) assets with 100% real PBR textures, TEXCOORD_0 UVs, and Lengyel VEC4 TANGENTs:
  1. godot/data/hill_talei/htalei_burdinola_forge_station.glb (~2.10x1.80x1.55 m, min_y = 0.000)
     - Articulated Node_Bellows_L, Node_Bellows_R, Node_Hearth_Coals
     - Socket_EmberGlow, Anchor_Operator_0, Anchor_Operator_1, Anchor_Player
     - Clips: idle_loop, work_cycle, interact_burst
  2. godot/data/hill_talei/htalei_txalaparta_station.glb (~1.75x0.95x0.92 m, min_y = 0.000)
     - Woven chestnut baskets / timber trestles + folded ox-hide & corn-husk pads + Node_Plank_0..3
     - Anchor_Operator_0, Anchor_Operator_1 (facing each other across the planks), Anchor_Player
     - Clips: idle_loop, work_cycle, interact_burst
  3. godot/data/props/trade/iron_bloom_tally_bundle.glb (0.52x0.38x0.26 m, min_y = 0.00000, 280-650 tris)
     - Rawhide-and-iron-strapped oak cradle of forged Hill Talei iron tally bars & rough spongy bloom
     - Sockets: Socket_Emblem, Socket_Seal, Socket_Flourish (+ Socket_Emblem_Front, Socket_Seal_Top, Socket_Flourish_Tie)

Cultural Laws (kits/hill-talei/PLAN.md; godot/krator/kscript_plaques.gd):
  - ZERO CLAY POTTERY: dressed sandstone, granite, mortised oak/chestnut, tuned alder, wrought iron, bronze, ox-hide, wicker.
  - ZERO ENGLISH TEXT: canonical right-to-left angular Hill Talei cut capitals with two-dot word dividers + Basque lauburu swirls.
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
OUT_HILL_TALEI_DIR = REPO_ROOT / "godot" / "data" / "hill_talei"
OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"

TAU = 2.0 * math.pi
ATLAS_SIZE = 1024
TILE_CELL = 256
TILE_GUTTER = 12
TILE_CORE = TILE_CELL - 2 * TILE_GUTTER  # 232 px core + 12 px gutter


# ==============================================================================
# 1. MATH, QUATERNION & SURFACE-NORMAL HELPERS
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


def _quat_from_axis_angle(axis: Tuple[float, float, float], angle: float) -> List[float]:
    ax = np.asarray(axis, dtype=np.float64)
    n = float(np.linalg.norm(ax))
    if n < 1e-12:
        return [0.0, 0.0, 0.0, 1.0]
    ax /= n
    s = math.sin(0.5 * angle)
    return [float(ax[0] * s), float(ax[1] * s), float(ax[2] * s), float(math.cos(0.5 * angle))]


def _quat_mul(q1: List[float] | np.ndarray, q2: List[float] | np.ndarray) -> np.ndarray:
    x1, y1, z1, w1 = float(q1[0]), float(q1[1]), float(q1[2]), float(q1[3])
    x2, y2, z2, w2 = float(q2[0]), float(q2[1]), float(q2[2]), float(q2[3])
    q = np.array([
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
    ], dtype=np.float64)
    return q / max(float(np.linalg.norm(q)), 1e-12)


def _rot_from_quat(q: List[float] | np.ndarray) -> np.ndarray:
    x, y, z, w = float(q[0]), float(q[1]), float(q[2]), float(q[3])
    return np.array([
        [1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y - z * w), 2.0 * (x * z + y * w)],
        [2.0 * (x * y + z * w), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z - x * w)],
        [2.0 * (x * z - y * w), 2.0 * (y * z + x * w), 1.0 - 2.0 * (x * x + y * y)],
    ], dtype=np.float32)


def _basis_from_dir(axis_dir: np.ndarray | Tuple[float, float, float]) -> np.ndarray:
    y_ax = np.asarray(axis_dir, dtype=np.float64)
    n = float(np.linalg.norm(y_ax))
    if n < 1e-12:
        return np.eye(3, dtype=np.float32)
    y_ax /= n
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-9)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


def _quat_facing_xz(fwd_xz: Tuple[float, float]) -> List[float]:
    """Builds a Y-rotation quaternion whose local +Z faces (fx, 0, fz)."""
    yaw = math.atan2(fwd_xz[0], fwd_xz[1])
    return _quat_from_axis_angle((0.0, 1.0, 0.0), yaw)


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


# ==============================================================================
# 2. HILL TALEI CANONICAL SCRIPT & 1024x1024 PBR ATLAS SYNTHESIZER
# ==============================================================================

# Canonical Hill Talei angular cut-capital strokes (godot/krator/kscript_plaques.gd TALEI_GLYPHS):
# mirrored horizontally inside 60x80 cell (60 - x) to face left, written right-to-left, two-dot word dividers.
TALEI_GLYPHS: Dict[str, List[Tuple[float, float, float, float]]] = {
    "a": [(10, 70, 22, 10), (22, 10, 38, 10), (38, 10, 50, 70), (16, 44, 44, 44)],
    "e": [(46, 10, 12, 10), (12, 10, 12, 70), (12, 70, 46, 70), (12, 40, 34, 40)],
    "f": [(12, 70, 12, 10), (12, 10, 46, 10), (12, 36, 36, 36), (36, 36, 36, 48)],
    "i": [(22, 10, 38, 10), (30, 10, 30, 70), (22, 70, 38, 70)],
    "k": [(12, 10, 12, 70), (46, 10, 12, 44), (24, 34, 48, 70)],
    "l": [(12, 10, 12, 70), (12, 70, 48, 70), (48, 70, 48, 60)],
    "m": [(8, 70, 8, 10), (8, 10, 30, 40), (30, 40, 52, 10), (52, 10, 52, 70)],
    "n": [(12, 70, 12, 10), (12, 10, 48, 70), (48, 70, 48, 10)],
    "p": [(12, 70, 12, 10), (12, 10, 42, 10), (42, 10, 50, 18), (50, 18, 50, 34), (50, 34, 42, 42), (42, 42, 12, 42)],
    "r": [(12, 70, 12, 10), (12, 10, 42, 10), (42, 10, 50, 18), (50, 18, 50, 32), (50, 32, 42, 40), (42, 40, 12, 40), (30, 40, 50, 70)],
    "s": [(48, 10, 18, 10), (18, 10, 10, 18), (10, 18, 10, 32), (10, 32, 18, 40), (18, 40, 42, 40), (42, 40, 50, 48), (50, 48, 50, 62), (50, 62, 42, 70), (42, 70, 10, 70)],
    "t": [(8, 10, 52, 10), (30, 10, 30, 70), (22, 70, 38, 70)],
    "u": [(12, 10, 12, 58), (12, 58, 24, 70), (24, 70, 36, 70), (36, 70, 48, 58), (48, 58, 48, 10)],
    "x": [(10, 10, 50, 70), (50, 10, 10, 70), (18, 40, 42, 40)],
    "z": [(10, 10, 50, 10), (50, 10, 10, 70), (10, 70, 50, 70), (20, 40, 40, 40)],
    "tx": [(48, 10, 18, 10), (18, 10, 10, 18), (10, 18, 10, 62), (10, 62, 18, 70), (18, 70, 48, 70), (28, 26, 28, 54), (28, 54, 42, 54)],
}


def _parse_talei_words(text: str) -> List[List[str]]:
    out: List[List[str]] = []
    for raw in text.lower().split():
        w: List[str] = []
        i = 0
        while i < len(raw):
            if raw[i : i + 2] == "tx":
                w.append("tx")
                i += 2
                continue
            ch = raw[i]
            if ch in TALEI_GLYPHS:
                w.append(ch)
            i += 1
        if w:
            out.append(w)
    return out


def _draw_talei_rtl(draw: ImageDraw.ImageDraw, text: str, cx: float, cy: float, cap_h: float, col: Tuple[int, int, int], width: int = 3) -> None:
    words = _parse_talei_words(text)
    if not words:
        return
    sc = cap_h / 80.0
    cw = 62.0 * sc
    div = 22.0 * sc
    n_gl = sum(len(w) for w in words)
    total_w = n_gl * cw + max(0, len(words) - 1) * div
    x = cx + 0.5 * total_w
    y0 = cy - 40.0 * sc
    for wi, w in enumerate(words):
        for gl in w:
            x -= cw
            for x0, y_a, x1, y_b in TALEI_GLYPHS[gl]:
                draw.line([(x + (60.0 - x0) * sc, y0 + y_a * sc), (x + (60.0 - x1) * sc, y0 + y_b * sc)], fill=col, width=width)
        if wi < len(words) - 1:
            x -= div
            dx = x + 0.5 * div
            for dy in (28.0, 52.0):
                r = max(2.0, 3.8 * sc)
                draw.ellipse([dx - r, y0 + dy * sc - r, dx + r, y0 + dy * sc + r], fill=col)


def _draw_lauburu(draw: ImageDraw.ImageDraw, cx: float, cy: float, radius: float, col: Tuple[int, int, int]) -> None:
    for k in range(4):
        a0 = k * 0.5 * math.pi
        pts: List[Tuple[float, float]] = []
        for i in range(15):
            t = i / 14.0
            ang = a0 + t * math.pi * 1.05
            rr = radius * (0.08 + 0.86 * math.sin(t * math.pi * 0.72))
            pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
        for i in range(len(pts) - 1):
            w = max(2, int(round(radius * (0.12 + 0.26 * (i / len(pts))))))
            draw.line([pts[i], pts[i + 1]], fill=col, width=w)
    r0 = max(2.0, radius * 0.14)
    draw.ellipse([cx - r0, cy - r0, cx + r0, cy + r0], fill=col)


def _load_lib_map(mat_name: str, filename: str, size: int = TILE_CORE) -> Optional[np.ndarray]:
    p = MAT_LIB_DIR / mat_name / filename
    if p.is_file() and os.path.getsize(p) > 2048:
        with Image.open(p) as im:
            im = im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS)
            return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _make_tileable(arr: np.ndarray, blend_px: int = 24) -> np.ndarray:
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
    return np.clip(np.stack([nx * inv * 0.5 + 0.5, ny * inv * 0.5 + 0.5, nz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.45) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([detail_weight, detail_weight, 1.0], dtype=np.float32)
    rx, ry = b[..., 0] + d[..., 0], b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.25, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _put_tile(
    a_alb: np.ndarray,
    a_orm: np.ndarray,
    a_nrm: np.ndarray,
    a_emi: np.ndarray,
    col: int,
    row: int,
    alb: np.ndarray,
    ao: float | np.ndarray,
    rough: float | np.ndarray,
    metal: float | np.ndarray,
    nrm: np.ndarray,
    emi: Optional[np.ndarray] = None,
    clamp_gutter: bool = False,
) -> None:
    S = TILE_CORE
    G = TILE_GUTTER
    pad_mode = "edge" if clamp_gutter else "wrap"
    ao_a = np.broadcast_to(np.asarray(ao, dtype=np.float32), (S, S))
    rg_a = np.clip(np.broadcast_to(np.asarray(rough, dtype=np.float32), (S, S)), 0.22, 0.94)
    mt_a = np.clip(np.broadcast_to(np.asarray(metal, dtype=np.float32), (S, S)), 0.0, 1.0)
    orm = np.stack([np.clip(ao_a, 0.40, 1.0), rg_a, mt_a], axis=-1)
    emi_c = np.zeros((S, S, 3), dtype=np.float32) if emi is None else np.clip(emi, 0.0, 1.0).astype(np.float32)

    x0, y0 = col * TILE_CELL, row * TILE_CELL
    a_alb[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.pad(np.clip(alb, 0.0, 1.0), ((G, G), (G, G), (0, 0)), mode=pad_mode)
    a_orm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.pad(orm, ((G, G), (G, G), (0, 0)), mode=pad_mode)
    a_nrm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.pad(np.clip(nrm, 0.0, 1.0), ((G, G), (G, G), (0, 0)), mode=pad_mode)
    a_emi[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.pad(emi_c, ((G, G), (G, G), (0, 0)), mode=pad_mode)


def synthesize_hill_talei_atlas() -> Tuple[Tuple[bytes, bytes, bytes, bytes], Tuple[bytes, bytes, bytes, bytes]]:
    S = TILE_CORE
    a_alb = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    a_orm = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    a_nrm = np.dstack([np.full((ATLAS_SIZE, ATLAS_SIZE), 0.5), np.full((ATLAS_SIZE, ATLAS_SIZE), 0.5), np.ones((ATLAS_SIZE, ATLAS_SIZE))]).astype(np.float32)
    a_emi = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)

    f1 = _periodic_fbm(S, [2, 5, 11], [0.50, 0.32, 0.18], seed=701)
    f2 = _periodic_fbm(S, [4, 9, 19], [0.46, 0.34, 0.20], seed=709)
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S

    def _lib_pair(mat_name: str, fallback_rgb: Tuple[float, float, float]) -> Tuple[np.ndarray, np.ndarray]:
        alb = _load_lib_map(mat_name, "albedo.jpg", S)
        if alb is None:
            alb = _load_lib_map(mat_name, "albedo.png", S)
        nrm = _load_lib_map(mat_name, "normal.jpg", S)
        if nrm is None:
            nrm = _load_lib_map(mat_name, "normal.png", S)
        assert alb is not None, f"Missing verified library texture {mat_name}/albedo!"
        alb_t = _make_tileable(alb)
        nrm_t = _make_tileable(nrm) if nrm is not None else _height_to_normal(f1, 2.0)
        return alb_t, nrm_t

    sand_alb, sand_nrm = _lib_pair("stone.sandstone.ashlar", (0.71, 0.61, 0.47))
    gran_alb, gran_nrm = _lib_pair("stone.chiselled", (0.48, 0.47, 0.45))
    oak_alb, oak_nrm = _lib_pair("wood.totem.adzed", (0.42, 0.28, 0.17))
    carv_alb, carv_nrm = _lib_pair("wood.carved", (0.61, 0.48, 0.33))
    end_alb, end_nrm = _lib_pair("wood.endgrain", (0.58, 0.44, 0.30))
    hide_alb, hide_nrm = _lib_pair("leather.cuir_bouilli", (0.49, 0.33, 0.21))
    raw_alb, raw_nrm = _lib_pair("armor.lamellar.rawhide", (0.56, 0.41, 0.26))
    iron_alb, iron_nrm = _lib_pair("armor.uruk.slab_iron", (0.24, 0.22, 0.21))
    brz_alb, brz_nrm = _lib_pair("metal.bronze.leafscale", (0.65, 0.47, 0.22))
    rope_alb, rope_nrm = _lib_pair("fibre.rope", (0.65, 0.55, 0.38))
    ash_alb, ash_nrm = _lib_pair("ash.hearth", (0.18, 0.16, 0.15))

    # (0,0) ht_sandstone_ashlar — Dressed upland Hill Talei sandstone masonry
    s_rgb = (0.65 * sand_alb + 0.35 * np.array([0.71, 0.60, 0.46], np.float32)) * (0.88 + 0.22 * f1[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 0, s_rgb, 0.90, 0.76, 0.0, sand_nrm)

    # (1,0) ht_granite_dressed — Chiselled Basque grey granite quench-stone & plinths
    g_rgb = (0.60 * gran_alb + 0.40 * np.array([0.46, 0.45, 0.43], np.float32)) * (0.86 + 0.24 * f2[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 0, g_rgb, 0.88, 0.72, 0.0, gran_nrm)

    # (2,0) ht_oak_mortised — Heavy mortised dark chestnut & baserri oak timber
    o_rgb = np.clip(oak_alb * np.array([0.82, 0.64, 0.48], np.float32) * (0.86 + 0.22 * f1[..., None]), 0.06, 0.85)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 0, o_rgb, 0.90, 0.64, 0.0, oak_nrm)

    # (3,0) ht_alder_tuned — Seasoned tuned alder & beech txalaparta resonating planks with adze-marks
    plank_grain = 0.5 + 0.5 * np.sin(TAU * (yy * 14.0 + 0.18 * f1))
    al_rgb = (0.62 * carv_alb + 0.38 * np.array([0.68, 0.52, 0.35], np.float32)) * (0.88 + 0.18 * plank_grain[..., None])
    al_nrm = _blend_normals(carv_nrm, _height_to_normal(plank_grain, 1.8), 0.35)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 0, al_rgb, 0.94, 0.52, 0.0, al_nrm)

    # (0,1) ht_beech_endgrain — Cut hardwood log & plank endgrain
    eg_rgb = np.clip(end_alb * np.array([1.02, 0.90, 0.74], np.float32), 0.08, 0.90)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 1, eg_rgb, 0.90, 0.62, 0.0, end_nrm)

    # (1,1) ht_paint_iron_red — Etruscan/Tartessian iron-red painted timber with charcoal meander trim (zero clay!)
    pr_base = (0.45 * carv_alb + 0.55 * np.array([0.62, 0.20, 0.13], np.float32)) * (0.88 + 0.20 * f2[..., None])
    im_pr = Image.fromarray(np.clip(np.round(pr_base * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dpr = ImageDraw.Draw(im_pr)
    dpr.rectangle([0, 8, S, 24], fill=(38, 34, 31))
    dpr.rectangle([0, S - 24, S, S - 8], fill=(38, 34, 31))
    for mx in range(8, S - 24, 32):
        dpr.line([(mx, 22), (mx, 11), (mx + 20, 11), (mx + 20, 18)], fill=(231, 222, 201), width=2)
    _draw_lauburu(dpr, S * 0.5, S * 0.5, 34.0, (231, 222, 201))
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 1, np.asarray(im_pr, np.float32) / 255.0, 0.92, 0.56, 0.0, carv_nrm, clamp_gutter=True)

    # (2,1) ht_oxhide_bellows — Pleated greased ox-hide bellows & folded hide acoustic pad
    pleat = 0.5 + 0.5 * np.cos(TAU * yy * 7.0)
    ox_rgb = (0.65 * hide_alb + 0.35 * np.array([0.46, 0.30, 0.19], np.float32)) * (0.76 + 0.34 * pleat[..., None])
    ox_nrm = _blend_normals(hide_nrm, _height_to_normal(pleat, 3.0), 0.55)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 1, ox_rgb, 0.86, 0.58, 0.0, ox_nrm)

    # (3,1) ht_rawhide_strap — Heavy stitched rawhide cinch straps
    st_h = np.exp(-(((xx - 0.18) / 0.04) ** 2)) + np.exp(-(((xx - 0.82) / 0.04) ** 2))
    rw_rgb = (0.60 * raw_alb + 0.40 * np.array([0.55, 0.38, 0.23], np.float32)) * (0.88 + 0.18 * st_h[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 1, rw_rgb, 0.90, 0.56, 0.0, _blend_normals(raw_nrm, _height_to_normal(st_h, 2.2), 0.40))

    # (0,2) ht_wrought_iron — Hand-forged Hill Talei wrought iron, anvil & tally bars (real metallic >= 0.88)
    ir_rgb = (0.65 * iron_alb + 0.35 * np.array([0.26, 0.25, 0.24], np.float32)) * (0.85 + 0.26 * f2[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 2, ir_rgb, 0.88, 0.42 + 0.14 * f1, 0.90, iron_nrm)

    # (1,2) ht_iron_bloom — Spongy cellular Furtxa wrought-iron bloom & hammer-scale (metallic >= 0.86)
    cell_h = _periodic_fbm(S, [7, 15, 29], [0.48, 0.32, 0.20], seed=733)
    bl_rgb = (0.55 * iron_alb + 0.45 * np.array([0.22, 0.19, 0.17], np.float32)) * (0.72 + 0.44 * cell_h[..., None])
    bl_nrm = _blend_normals(iron_nrm, _height_to_normal(cell_h, 3.6), 0.65)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 2, bl_rgb, 0.78, 0.56 + 0.20 * (1.0 - cell_h), 0.88, bl_nrm)

    # (2,2) ht_bronze_boss — Hammered bronze bellows flap-valves & bosses (metallic = 0.92)
    bz_rgb = (0.60 * brz_alb + 0.40 * np.array([0.68, 0.49, 0.23], np.float32)) * (0.88 + 0.20 * f1[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 2, bz_rgb, 0.92, 0.34 + 0.10 * f2, 0.92, brz_nrm)

    # (3,2) ht_chestnut_wicker — Woven split-chestnut txalaparta otarreak basketwork & corn-husk pad
    wv_u = np.sin(TAU * xx * 12.0)
    wv_v = np.sin(TAU * yy * 12.0)
    weave = 0.5 + 0.25 * wv_u * np.sign(wv_v) + 0.25 * f2
    wk_rgb = (0.55 * rope_alb + 0.45 * np.array([0.58, 0.43, 0.25], np.float32)) * (0.78 + 0.34 * weave[..., None])
    wk_nrm = _blend_normals(rope_nrm, _height_to_normal(weave, 3.2), 0.60)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 2, wk_rgb, 0.84, 0.74, 0.0, wk_nrm)

    # (0,3) ht_hemp_cord — Braided mountain hemp pull-cords & lashings
    rp_rgb = np.clip(rope_alb * np.array([0.96, 0.88, 0.72], np.float32), 0.10, 0.90)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 3, rp_rgb, 0.88, 0.72, 0.0, rope_nrm)

    # (1,3) ht_hearth_coals — Glowing oak-charcoal bloomery forge bed (active Emissive map!)
    ember_mask = np.clip(0.35 + 0.65 * _periodic_fbm(S, [5, 11, 23], [0.50, 0.32, 0.18], seed=757), 0.0, 1.0)
    hot = np.power(ember_mask, 1.6)
    co_rgb = ash_alb * 0.35 + np.stack([0.96 * hot, 0.42 * hot, 0.09 * hot], axis=-1)
    co_emi = np.stack([0.98 * hot, 0.40 * hot, 0.06 * hot], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 3, co_rgb, 0.82, 0.84, 0.0, ash_nrm, emi=co_emi)

    # (2,3) ht_quench_water — Dark forge quench-trough water
    rip = 0.5 + 0.5 * np.sin(TAU * (xx * 5.0 + yy * 4.0 + 0.25 * f1))
    wt_rgb = np.stack([0.14 + 0.05 * rip, 0.22 + 0.06 * rip, 0.25 + 0.07 * rip], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 3, wt_rgb, 0.96, 0.24, 0.0, _height_to_normal(rip, 1.1))

    # (3,3) ht_talei_plaque — Carved sandstone & beechwood plaque with RTL Hill Talei script ("furtxa ausari") + lauburu!
    pl_base = (0.62 * sand_alb + 0.38 * np.array([0.76, 0.65, 0.49], np.float32)) * (0.90 + 0.16 * f1[..., None])
    im_pl = Image.fromarray(np.clip(np.round(pl_base * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dpl = ImageDraw.Draw(im_pl)
    dpl.rectangle([8, 8, S - 9, S - 9], outline=(46, 38, 32), width=4)
    _draw_lauburu(dpl, 42.0, 54.0, 24.0, (148, 45, 30))
    _draw_lauburu(dpl, S - 42.0, 54.0, 24.0, (148, 45, 30))
    _draw_talei_rtl(dpl, "furtxa", S * 0.5, 56.0, 34.0, (148, 45, 30), width=4)
    _draw_talei_rtl(dpl, "ausari meri", S * 0.5, 132.0, 32.0, (42, 36, 32), width=3)
    # Strokes-of-five tribute tally notches along bottom band
    for g_i in range(3):
        gx = 34 + g_i * 62
        for s_i in range(5):
            dpl.line([(gx + s_i * 8, 178), (gx + s_i * 8, 210)], fill=(148, 45, 30), width=3)
    pl_rgb = np.asarray(im_pl, np.float32) / 255.0
    pl_h = 1.0 - (0.299 * pl_rgb[..., 0] + 0.587 * pl_rgb[..., 1] + 0.114 * pl_rgb[..., 2])
    pl_nrm = _blend_normals(sand_nrm, _height_to_normal(pl_h, 2.8), 0.55)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 3, pl_rgb, 0.92, 0.66, 0.0, pl_nrm, clamp_gutter=True)

    def _enc_jpg(arr: np.ndarray, quality: int = 93, size: Optional[int] = None) -> bytes:
        buf = io.BytesIO()
        im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
        if size is not None and size != arr.shape[0]:
            im = im.resize((size, size), Image.Resampling.LANCZOS)
        im.save(buf, format="JPEG", quality=quality, subsampling=0, optimize=True)
        return buf.getvalue()

    def _enc_png(arr: np.ndarray, size: Optional[int] = None) -> bytes:
        buf = io.BytesIO()
        im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
        if size is not None and size != arr.shape[0]:
            im = im.resize((size, size), Image.Resampling.LANCZOS)
        im.save(buf, format="PNG", optimize=True)
        return buf.getvalue()

    station_atlas = (_enc_jpg(a_alb, 92), _enc_jpg(a_orm, 93), _enc_jpg(a_nrm, 94), _enc_jpg(a_emi, 88))
    cargo_atlas = (_enc_jpg(a_alb, 91, 512), _enc_png(a_orm, 512), _enc_png(a_nrm, 512), _enc_jpg(a_emi, 86, 512))
    return station_atlas, cargo_atlas


HT_TILES: Dict[str, Tuple[int, int]] = {
    "ht_sandstone": (0, 0),
    "ht_granite":   (1, 0),
    "ht_oak":       (2, 0),
    "ht_alder":     (3, 0),
    "ht_endgrain":  (0, 1),
    "ht_paint_red": (1, 1),
    "ht_oxhide":    (2, 1),
    "ht_rawhide":   (3, 1),
    "ht_iron":      (0, 2),
    "ht_bloom":     (1, 2),
    "ht_bronze":    (2, 2),
    "ht_wicker":    (3, 2),
    "ht_rope":      (0, 3),
    "ht_coals":     (1, 3),
    "ht_water":     (2, 3),
    "ht_plaque":    (3, 3),
}


def _uv_in_tile(uv: np.ndarray, col: int, row: int) -> np.ndarray:
    out = np.empty_like(uv, dtype=np.float32)
    u = np.clip(uv[:, 0], 0.0, 1.0)
    v = np.clip(uv[:, 1], 0.0, 1.0)
    out[:, 0] = (col * float(TILE_CELL) + float(TILE_GUTTER) + u * float(TILE_CORE)) / float(ATLAS_SIZE)
    out[:, 1] = (row * float(TILE_CELL) + float(TILE_GUTTER) + v * float(TILE_CORE)) / float(ATLAS_SIZE)
    return out


# ==============================================================================
# 3. MESH BUILDER WITH LENGYEL VEC4 TANGENTS & PBR COLLIDERS
# ==============================================================================

class HtMeshBuilder:
    def __init__(self, name: str) -> None:
        self.name = name
        self._pos: List[np.ndarray] = []
        self._nrm: List[np.ndarray] = []
        self._uv: List[np.ndarray] = []
        self._idx: List[np.ndarray] = []
        self._vcount = 0

    def add_raw(
        self,
        region: str,
        pos: np.ndarray,
        nrm: np.ndarray,
        uv01: np.ndarray,
        idx: np.ndarray,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        if len(idx) == 0:
            return
        col, row = HT_TILES[region]
        uv_mapped = _uv_in_tile(uv01.astype(np.float32), col, row)
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        n_len = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(n_len > 1e-8, n / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))

        tris = idx.reshape(-1, 3).astype(np.uint32, copy=True)
        v0, v1, v2 = p[tris[:, 0]], p[tris[:, 1]], p[tris[:, 2]]
        fn = np.cross(v1 - v0, v2 - v0)
        avg_n = n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]]
        flip = np.einsum("ij,ij->i", fn, avg_n) < 0.0
        if np.any(flip):
            tris[flip, 1], tris[flip, 2] = tris[flip, 2].copy(), tris[flip, 1].copy()

        self._pos.append(p)
        self._nrm.append(n)
        self._uv.append(uv_mapped)
        self._idx.append(tris.reshape(-1) + self._vcount)
        self._vcount += len(p)

    def add_box(
        self,
        region: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        hx, hy, hz = 0.5 * size[0], 0.5 * size[1], 0.5 * size[2]
        faces = [
            ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
            ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
            ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
            ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
            ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
            ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
        ]
        pos = np.array([v for f, _ in faces for v in f], dtype=np.float32)
        nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
        uv = np.tile(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_frustum_box(
        self,
        region: str,
        w_bot: float,
        d_bot: float,
        w_top: float,
        d_top: float,
        h: float,
        y0: float = 0.0,
        cx: float = 0.0,
        cz: float = 0.0,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        xb0, zb0 = 0.5 * w_bot, 0.5 * d_bot
        xt0, zt0 = 0.5 * w_top, 0.5 * d_top
        y1 = y0 + h
        quads = [
            [(+xb0, y0, +zb0), (+xb0, y0, -zb0), (+xt0, y1, -zt0), (+xt0, y1, +zt0)],
            [(-xb0, y0, -zb0), (-xb0, y0, +zb0), (-xt0, y1, +zt0), (-xt0, y1, -zt0)],
            [(-xt0, y1, +zt0), (+xt0, y1, +zt0), (+xt0, y1, -zt0), (-xt0, y1, -zt0)],
            [(-xb0, y0, -zb0), (+xb0, y0, -zb0), (+xb0, y0, +zb0), (-xb0, y0, +zb0)],
            [(-xb0, y0, +zb0), (+xb0, y0, +zb0), (+xt0, y1, +zt0), (-xt0, y1, +zt0)],
            [(+xb0, y0, -zb0), (-xb0, y0, -zb0), (-xt0, y1, -zt0), (+xt0, y1, -zt0)],
        ]
        pos_l, nrm_l = [], []
        for q in quads:
            qa = np.array(q, dtype=np.float32)
            fn = np.cross(qa[1] - qa[0], qa[3] - qa[0])
            fn /= max(float(np.linalg.norm(fn)), 1e-8)
            pos_l.append(qa)
            nrm_l.append(np.repeat(fn[None, :], 4, axis=0))
        uv = np.tile(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, np.vstack(pos_l), np.vstack(nrm_l), uv, idx, rot=rot, offset=(cx, 0.0, cz))

    def add_cylinder(
        self,
        region: str,
        r_bot: float,
        r_top: float,
        h: float,
        n_seg: int = 16,
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        caps: bool = True,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
    ) -> None:
        hy = 0.5 * h
        sx, sz = scale_xz
        ang = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        ca, sa = np.cos(ang), np.sin(ang)
        u = np.linspace(0.0, 1.0, n_seg + 1, dtype=np.float32)
        slope = (r_bot - r_top) / max(h, 1e-5)
        ny = slope / math.hypot(1.0, slope)
        nr = 1.0 / math.hypot(1.0, slope)

        p0 = np.column_stack([r_bot * sx * sa, np.full(n_seg + 1, -hy, np.float32), r_bot * sz * ca])
        p1 = np.column_stack([r_top * sx * sa, np.full(n_seg + 1, +hy, np.float32), r_top * sz * ca])
        n0 = np.column_stack([nr * sa / max(sx, 0.1), np.full(n_seg + 1, ny, np.float32), nr * ca / max(sz, 0.1)])
        pos = np.vstack([p0, p1])
        nrm = np.vstack([n0, n0])
        uv = np.vstack([np.column_stack([u, np.ones_like(u)]), np.column_stack([u, np.zeros_like(u)])])
        tris: List[Tuple[int, int, int]] = []
        for i in range(n_seg):
            b0, b1 = i, i + 1
            t0, t1 = n_seg + 1 + i, n_seg + 1 + i + 1
            tris.extend([(b0, b1, t1), (b0, t1, t0)])
        self.add_raw(region, pos, nrm, uv, np.asarray(tris, dtype=np.uint32).reshape(-1), rot=rot, offset=center)

        if caps:
            for r_c, y_c, ny_c in [(r_bot, -hy, -1.0), (r_top, +hy, +1.0)]:
                if r_c < 1e-5:
                    continue
                ang_c = np.linspace(0.0, TAU, n_seg, endpoint=False, dtype=np.float32)
                sa_c, ca_c = np.sin(ang_c), np.cos(ang_c)
                pc = np.vstack([
                    [[0.0, y_c, 0.0]],
                    np.column_stack([r_c * sx * sa_c, np.full(n_seg, y_c, np.float32), r_c * sz * ca_c]),
                ]).astype(np.float32)
                nc = np.tile(np.array([[0.0, ny_c, 0.0]], dtype=np.float32), (n_seg + 1, 1))
                uvc = np.vstack([[[0.5, 0.5]], np.column_stack([0.5 + 0.48 * sa_c, 0.5 + 0.48 * ca_c])]).astype(np.float32)
                tc = [(0, 1 + i, 1 + (i + 1) % n_seg) if ny_c > 0 else (0, 1 + (i + 1) % n_seg, 1 + i) for i in range(n_seg)]
                self.add_raw(region, pc, nc, uvc, np.asarray(tc, dtype=np.uint32).reshape(-1), rot=rot, offset=center)

    def add_rod(
        self,
        region: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 10,
        caps: bool = True,
    ) -> None:
        a, b = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
        d = b - a
        L = float(np.linalg.norm(d))
        if L < 1e-5:
            return
        self.add_cylinder(region, r0, r0 if r1 is None else r1, L, n_seg=n_seg, center=0.5 * (a + b), rot=_basis_from_dir(d), caps=caps)

    def add_beam(
        self,
        region: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        w: float,
        d_thick: float,
    ) -> None:
        a, b = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
        dv = b - a
        L = float(np.linalg.norm(dv))
        if L < 1e-5:
            return
        self.add_box(region, (w, L, d_thick), center=0.5 * (a + b), rot=_basis_from_dir(dv))

    def add_ellipsoid(
        self,
        region: str,
        radii: Tuple[float, float, float],
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        n_seg: int = 14,
        n_rings: int = 8,
        bump_amp: float = 0.0,
        seed: int = 1,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        rx, ry, rz = radii
        rng = np.random.default_rng(seed)
        verts: List[List[float]] = []
        nrms: List[List[float]] = []
        uvs: List[List[float]] = []
        for j in range(n_rings + 1):
            v = j / n_rings
            phi = v * math.pi
            sp, cp = math.sin(phi), math.cos(phi)
            row_jit = rng.uniform(-bump_amp, bump_amp, size=n_seg) if (bump_amp > 0.0 and 0 < j < n_rings) else np.zeros(n_seg)
            for i in range(n_seg + 1):
                u = i / n_seg
                th = u * TAU
                st, ct = math.sin(th), math.cos(th)
                k = 1.0 + float(row_jit[i % n_seg])
                verts.append([rx * k * sp * st, ry * k * cp, rz * k * sp * ct])
                nrms.append([sp * st / max(rx, 1e-4), cp / max(ry, 1e-4), sp * ct / max(rz, 1e-4)])
                uvs.append([u, v])
        tris: List[Tuple[int, int, int]] = []
        stride = n_seg + 1
        for j in range(n_rings):
            for i in range(n_seg):
                a0 = j * stride + i
                b0 = a0 + 1
                c0 = a0 + stride
                d0 = c0 + 1
                tris.extend([(a0, c0, b0), (b0, c0, d0)])
        self.add_raw(region, np.asarray(verts, np.float32), np.asarray(nrms, np.float32), np.asarray(uvs, np.float32),
                     np.asarray(tris, np.uint32).reshape(-1), rot=rot, offset=center)

    def add_panel_quad(
        self,
        region: str,
        w: float,
        h: float,
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        hx, hy = 0.5 * w, 0.5 * h
        pos = np.array([(-hx, -hy, 0.0), (+hx, -hy, 0.0), (+hx, +hy, 0.0), (-hx, +hy, 0.0)], dtype=np.float32)
        nrm = np.tile(np.array([[0.0, 0.0, 1.0]], dtype=np.float32), (4, 1))
        uv = np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32)
        idx = np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)

    def compile_primitive(self) -> Dict[str, np.ndarray]:
        assert len(self._pos) > 0, f"MeshBuilder {self.name} is empty!"
        pos = np.vstack(self._pos).astype(np.float32)
        nrm = np.vstack(self._nrm).astype(np.float32)
        uv = np.vstack(self._uv).astype(np.float32)
        idx = np.concatenate(self._idx).astype(np.uint32)

        key = np.hstack([
            np.round(pos * 10000.0).astype(np.int32),
            np.round(nrm * 1000.0).astype(np.int32),
            np.round(uv * 8192.0).astype(np.int32),
        ])
        _, first_idx, inv_map = np.unique(key, axis=0, return_index=True, return_inverse=True)
        pos = pos[first_idx]
        nrm = nrm[first_idx]
        uv = uv[first_idx]
        idx = inv_map[idx].astype(np.uint32)

        # Lengyel VEC4 tangent basis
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
        np.add.at(tan1, i0, sdir)
        np.add.at(tan1, i1, sdir)
        np.add.at(tan1, i2, sdir)
        np.add.at(tan2, i0, tdir)
        np.add.at(tan2, i1, tdir)
        np.add.at(tan2, i2, tdir)

        t_ortho = tan1 - nrm * np.einsum("ij,ij->i", nrm, tan1)[:, None]
        t_len = np.linalg.norm(t_ortho, axis=-1)
        fallback = np.cross(nrm, np.where(np.abs(nrm[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]).astype(np.float32))
        fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-6)
        t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
        handed = np.where(np.einsum("ij,ij->i", np.cross(nrm, t_unit), tan2) < 0.0, -1.0, 1.0).astype(np.float32)
        tangent = np.column_stack([t_unit, handed]).astype(np.float32)

        assert np.all(np.isfinite(pos)) and np.all(np.isfinite(nrm)) and np.all(np.isfinite(tangent)) and np.all(np.isfinite(uv))
        return {"pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx}


# ==============================================================================
# 4. MULTI-NODE GLTF 2.0 + ANIMATION + SOCKET SCENE ASSEMBLER
# ==============================================================================

# PoseValue: (delta_translation_or_None, delta_rotation_quat_or_None, abs_scale_or_None)
PoseValue = Tuple[Optional[Tuple[float, float, float]], Optional[List[float] | np.ndarray], Optional[Tuple[float, float, float]]]
PoseDict = Dict[str, PoseValue]


class GlbSceneAssembler:
    def __init__(self, root_name: str, scene_name: str) -> None:
        self.scene_name = scene_name
        self.nodes: List[Dict[str, object]] = [{"name": root_name, "translation": [0.0, 0.0, 0.0], "children": []}]
        self.meshes: List[Tuple[str, Dict[str, np.ndarray]]] = []
        self._node_mesh: Dict[int, int] = {}
        self._name_to_idx: Dict[str, int] = {root_name: 0}
        self._clips: List[Dict[str, object]] = []

    def _link(self, parent: int, child: int) -> None:
        ch = self.nodes[parent].setdefault("children", [])
        assert isinstance(ch, list)
        ch.append(child)

    def add_empty(
        self,
        name: str,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
        scale: Optional[Tuple[float, float, float]] = None,
    ) -> int:
        assert name not in self._name_to_idx, f"Duplicate node name {name}"
        idx = len(self.nodes)
        nd: Dict[str, object] = {
            "name": name,
            "translation": [float(x) for x in translation],
            "rotation": [0.0, 0.0, 0.0, 1.0] if rotation_quat is None else [float(x) for x in rotation_quat],
        }
        if scale is not None:
            nd["scale"] = [float(x) for x in scale]
        self.nodes.append(nd)
        self._name_to_idx[name] = idx
        self._link(parent, idx)
        return idx

    def add_mesh_node(
        self,
        name: str,
        mb: HtMeshBuilder,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        prim = mb.compile_primitive()
        m_idx = len(self.meshes)
        self.meshes.append((f"{name}Mesh", prim))
        n_idx = self.add_empty(name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        self._node_mesh[n_idx] = m_idx
        return n_idx

    def add_anim_node_with_geom(
        self,
        node_name: str,
        mb: HtMeshBuilder,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        n_idx = self.add_empty(node_name, parent=parent, translation=translation, rotation_quat=rotation_quat, scale=(1.0, 1.0, 1.0))
        self.add_mesh_node(f"{node_name}_Mesh", mb, parent=n_idx, translation=(0.0, 0.0, 0.0))
        return n_idx

    def add_clip(self, clip_name: str, duration: float, n_frames: int, loop: bool, pose_fn: Callable[[float], PoseDict]) -> None:
        times = np.linspace(0.0, duration, n_frames, dtype=np.float32)
        u_vals = np.linspace(0.0, 1.0, n_frames, dtype=np.float64)
        s0 = pose_fn(0.0)
        trs_tracks: Dict[str, List[np.ndarray]] = {}
        rot_tracks: Dict[str, List[np.ndarray]] = {}
        scl_tracks: Dict[str, List[np.ndarray]] = {}
        for nm, (dt0, dq0, sc0) in s0.items():
            assert nm in self._name_to_idx, f"Animated node {nm} missing!"
            if dt0 is not None:
                trs_tracks[nm] = []
            if dq0 is not None:
                rot_tracks[nm] = []
            if sc0 is not None:
                scl_tracks[nm] = []

        for u in u_vals:
            fr = pose_fn(float(u))
            for nm in s0:
                nd = self.nodes[self._name_to_idx[nm]]
                rest_t = np.asarray(nd["translation"], dtype=np.float64)  # type: ignore[arg-type]
                rest_q = np.asarray(nd["rotation"], dtype=np.float64)     # type: ignore[arg-type]
                dt, dq, sc = fr[nm]
                if nm in trs_tracks and dt is not None:
                    trs_tracks[nm].append((rest_t + np.asarray(dt, dtype=np.float64)).astype(np.float32))
                if nm in rot_tracks and dq is not None:
                    q_abs = _quat_mul(rest_q, dq)
                    if len(rot_tracks[nm]) > 0 and float(np.dot(rot_tracks[nm][-1], q_abs)) < 0.0:
                        q_abs = -q_abs
                    rot_tracks[nm].append(q_abs.astype(np.float32))
                if nm in scl_tracks and sc is not None:
                    scl_tracks[nm].append(np.asarray(sc, dtype=np.float32))

        self._clips.append({
            "name": clip_name,
            "loop": loop,
            "times": times,
            "trs": {k: np.vstack(v).astype(np.float32) for k, v in trs_tracks.items()},
            "rot": {k: np.vstack(v).astype(np.float32) for k, v in rot_tracks.items()},
            "scl": {k: np.vstack(v).astype(np.float32) for k, v in scl_tracks.items()},
        })

    def compute_world_bounds(self, include_colliders: bool = False) -> Tuple[np.ndarray, np.ndarray]:
        pts: List[np.ndarray] = []

        def _walk(n_i: int, p_rot: np.ndarray, p_pos: np.ndarray) -> None:
            nd = self.nodes[n_i]
            nm = str(nd["name"])
            if not include_colliders and nm.endswith("-convcolonly"):
                return
            tr = np.asarray(nd.get("translation", [0.0, 0.0, 0.0]), dtype=np.float32)
            rq = nd.get("rotation")
            sc = np.asarray(nd.get("scale", [1.0, 1.0, 1.0]), dtype=np.float32)
            l_rot = _rot_from_quat(rq) if isinstance(rq, list) else np.eye(3, dtype=np.float32)
            w_rot = p_rot @ l_rot
            w_pos = p_pos + p_rot @ tr
            if n_i in self._node_mesh:
                vp = self.meshes[self._node_mesh[n_i]][1]["pos"] * sc
                pts.append(vp @ w_rot.T + w_pos)
            for ch in nd.get("children", []):  # type: ignore[union-attr]
                _walk(int(ch), w_rot, w_pos)

        _walk(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
        all_p = np.vstack(pts)
        return all_p.min(axis=0), all_p.max(axis=0)

    def export_glb(self, out_path: Path, atlas_imgs: Tuple[bytes, bytes, bytes, bytes], include_emissive: bool = True) -> Dict[str, object]:
        # Snap min_y strictly to 0.00000 m on root mesh/animated children (leaving Anchor_* at floor y=0 untouched if already 0)
        w_min0, _ = self.compute_world_bounds(include_colliders=True)
        if abs(float(w_min0[1])) > 1e-6:
            dy = -float(w_min0[1])
            for ch in self.nodes[0].get("children", []):  # type: ignore[union-attr]
                c_nd = self.nodes[int(ch)]
                cnm = str(c_nd["name"])
                if cnm.startswith("Anchor_"):
                    continue
                tr = list(c_nd["translation"])  # type: ignore[arg-type]
                tr[1] = float(tr[1]) + dy
                c_nd["translation"] = tr
                for clip in self._clips:
                    trs_d: Dict[str, np.ndarray] = clip["trs"]  # type: ignore[assignment]
                    if cnm in trs_d:
                        trs_d[cnm][:, 1] += np.float32(dy)

        w_min, w_max = self.compute_world_bounds(include_colliders=True)
        vis_min, vis_max = self.compute_world_bounds(include_colliders=False)
        assert abs(float(w_min[1])) <= 1e-4, f"{out_path.name}: min_y={w_min[1]:+.6f} != 0.0"

        bin_chunks: List[bytes] = []
        buffer_views: List[Dict[str, object]] = []
        accessors: List[Dict[str, object]] = []
        byte_offset = 0

        def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
            nonlocal byte_offset
            pad = (4 - (len(raw) % 4)) % 4
            bv_idx = len(buffer_views)
            entry: Dict[str, object] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
            if target is not None:
                entry["target"] = target
            buffer_views.append(entry)
            bin_chunks.append(raw + (b"\x00" * pad))
            byte_offset += len(raw) + pad
            return bv_idx

        def _append_acc(arr: np.ndarray, comp_type: int, acc_type: str, target: Optional[int], with_minmax: bool = False) -> int:
            arr_c = np.ascontiguousarray(arr)
            if np.issubdtype(arr_c.dtype, np.floating):
                assert np.all(np.isfinite(arr_c)), "NaN/Inf in glTF accessor!"
            bv = _append_bv(arr_c.tobytes(), target=target)
            acc: Dict[str, object] = {
                "bufferView": bv,
                "byteOffset": 0,
                "componentType": comp_type,
                "count": int(len(arr_c)),
                "type": acc_type,
            }
            if with_minmax:
                flat = arr_c.reshape(len(arr_c), -1)
                if flat.shape[1] == 1:
                    acc["min"] = [float(flat[:, 0].min())]
                    acc["max"] = [float(flat[:, 0].max())]
                else:
                    acc["min"] = [float(x) for x in flat.min(axis=0)]
                    acc["max"] = [float(x) for x in flat.max(axis=0)]
            idx_a = len(accessors)
            accessors.append(acc)
            return idx_a

        alb_b, orm_b, nrm_b, emi_b = atlas_imgs
        orm_mime = "image/png" if orm_b[:4] == b"\x89PNG" else "image/jpeg"
        nrm_mime = "image/png" if nrm_b[:4] == b"\x89PNG" else "image/jpeg"
        tex_specs: List[Tuple[str, bytes, str]] = [
            ("hill_talei_albedo", alb_b, "image/jpeg"),
            ("hill_talei_orm", orm_b, orm_mime),
            ("hill_talei_normal", nrm_b, nrm_mime),
        ]
        if include_emissive:
            tex_specs.append(("hill_talei_emissive", emi_b, "image/jpeg"))

        images: List[Dict[str, object]] = []
        textures: List[Dict[str, object]] = []
        samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]
        for nm, raw_b, mime in tex_specs:
            bv_i = _append_bv(raw_b, target=None)
            i_idx = len(images)
            images.append({"name": nm, "bufferView": bv_i, "mimeType": mime})
            textures.append({"sampler": 0, "source": i_idx})

        mat_def: Dict[str, object] = {
            "name": "mat_hill_talei_pbr",
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": 0},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": 1},
            },
            "normalTexture": {"index": 2, "scale": 1.0},
            "occlusionTexture": {"index": 1, "strength": 0.85},
            "doubleSided": False,
        }
        if include_emissive:
            mat_def["emissiveTexture"] = {"index": 3}
            mat_def["emissiveFactor"] = [1.5, 1.5, 1.5]

        gltf_meshes: List[Dict[str, object]] = []
        total_tris = 0
        vis_tris = 0
        for m_i, (mname, prim) in enumerate(self.meshes):
            pos = prim["pos"]
            nrm = prim["nrm"]
            tan = prim["tan"]
            uv = prim["uv"]
            idx = prim["idx"]
            a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(nrm, 5126, "VEC3", 34962)
            a_tan = _append_acc(tan, 5126, "VEC4", 34962)
            a_uv = _append_acc(uv, 5126, "VEC2", 34962)
            a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
            nt = int(len(idx) // 3)
            total_tris += nt
            if "convcolonly" not in mname:
                vis_tris += nt
            # 100% of primitives carry material 0 (baseColorTexture + normalTexture + metallicRoughnessTexture), TEXCOORD_0 & TANGENT!
            gltf_meshes.append({
                "name": mname,
                "primitives": [{
                    "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                    "indices": a_idx,
                    "material": 0,
                    "mode": 4,
                }],
            })

        animations: List[Dict[str, object]] = []
        for clip in self._clips:
            t_acc = _append_acc(clip["times"], 5126, "SCALAR", None, with_minmax=True)  # type: ignore[arg-type]
            anim_samplers: List[Dict[str, object]] = []
            anim_channels: List[Dict[str, object]] = []
            for path_key, track_dict, gltf_path, acc_type, use_mm in [
                ("trs", clip["trs"], "translation", "VEC3", True),
                ("rot", clip["rot"], "rotation", "VEC4", False),
                ("scl", clip["scl"], "scale", "VEC3", True),
            ]:
                for nm, vals in track_dict.items():  # type: ignore[union-attr]
                    v_acc = _append_acc(vals, 5126, acc_type, None, with_minmax=use_mm)
                    s_i = len(anim_samplers)
                    anim_samplers.append({"input": t_acc, "output": v_acc, "interpolation": "LINEAR"})
                    anim_channels.append({"sampler": s_i, "target": {"node": self._name_to_idx[nm], "path": gltf_path}})
            animations.append({
                "name": str(clip["name"]),
                "samplers": anim_samplers,
                "channels": anim_channels,
                "extras": {"loop": bool(clip["loop"])},
            })

        out_nodes: List[Dict[str, object]] = []
        for n_i, nd in enumerate(self.nodes):
            nd_c = dict(nd)
            if "children" in nd_c and len(nd_c["children"]) == 0:  # type: ignore[arg-type]
                del nd_c["children"]
            if n_i in self._node_mesh:
                nd_c["mesh"] = self._node_mesh[n_i]
            out_nodes.append(nd_c)

        gltf_dict: Dict[str, object] = {
            "asset": {"version": "2.0", "generator": "Krator build_hill_talei_stations_and_cargo.py"},
            "scene": 0,
            "scenes": [{"name": self.scene_name, "nodes": [0]}],
            "nodes": out_nodes,
            "meshes": gltf_meshes,
            "materials": [mat_def],
            "textures": textures,
            "images": images,
            "samplers": samplers,
            "accessors": accessors,
            "bufferViews": buffer_views,
            "buffers": [{"byteLength": byte_offset}],
        }
        if animations:
            gltf_dict["animations"] = animations

        json_bytes = json.dumps(gltf_dict, separators=(",", ":"), allow_nan=False).encode("utf-8")
        j_pad = (4 - (len(json_bytes) % 4)) % 4
        json_chunk = json_bytes + (b" " * j_pad)
        bin_blob = b"".join(bin_chunks)
        total_len = 12 + 8 + len(json_chunk) + 8 + len(bin_blob)
        header = struct.pack("<III", 0x46546C67, 2, total_len)
        j_hdr = struct.pack("<II", len(json_chunk), 0x4E4F534A)
        b_hdr = struct.pack("<II", len(bin_blob), 0x004E4942)

        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_bytes(header + j_hdr + json_chunk + b_hdr + bin_blob)
        span = vis_max - vis_min
        return {
            "path": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
            "tris": vis_tris,
            "total_tris": total_tris,
            "min_y": float(w_min[1]),
            "size_wdh": (float(span[0]), float(span[2]), float(span[1])),
            "center_xz": (0.5 * float(vis_min[0] + vis_max[0]), 0.5 * float(vis_min[2] + vis_max[2])),
            "kib": out_path.stat().st_size / 1024.0,
            "clips": [str(c["name"]) for c in self._clips],
            "nodes": [str(n["name"]) for n in out_nodes],
        }


# ==============================================================================
# 5. ASSET 1: BURDINOLA IRON BLOOMERY FORGE HERO STATION
# ==============================================================================

def build_burdinola_forge_station(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    godot/data/hill_talei/htalei_burdinola_forge_station.glb (~2.10 x 1.80 x 1.55 m, min_y = 0.000)
    Articulated Node_Bellows_L, Node_Bellows_R, Node_Hearth_Coals + Socket_EmberGlow +
    Anchor_Operator_0 (bellows), Anchor_Operator_1 (anvil/hearth), Anchor_Player +
    clips idle_loop, work_cycle, interact_burst.
    """
    sc = GlbSceneAssembler("HtaleiBurdinolaForgeRoot", "HtaleiBurdinolaForgeStation")
    mb = HtMeshBuilder("BurdinolaStationBase")

    # 1. Grounded granite floor kerbs & mortised oak bellows frame (-X: -1.04 .. +0.10, Z: -0.62 .. +0.62)
    mb.add_frustum_box("ht_granite", 2.08, 1.78, 2.04, 1.74, 0.08, y0=0.0, cx=0.0, cz=0.0)
    for sx in (-0.92, -0.08):
        for sz in (-0.54, +0.54):
            mb.add_box("ht_oak", (0.10, 0.84, 0.10), center=(sx, 0.50, sz))
    # Overhead bellows rocker frame rising to y = 1.54 m
    for sz in (-0.54, +0.54):
        mb.add_box("ht_oak", (0.10, 0.62, 0.10), center=(-0.44, 1.23, sz))
        mb.add_beam("ht_oak", (-0.88, 0.86, sz), (-0.44, 1.48, sz), 0.065, 0.065)
    mb.add_cylinder("ht_iron", 0.028, 0.028, 1.18, n_seg=12, center=(-0.44, 1.44, 0.0), rot=_rot_x(0.5 * math.pi))
    # Bellows bed-table & lower concertina ox-hide pleats + converging forged-iron Y-blast pipes
    mb.add_box("ht_oak", (0.96, 0.07, 1.18), center=(-0.50, 0.64, 0.0))
    for side in (-1.0, +1.0):
        bz = side * 0.29
        mb.add_box("ht_alder", (0.76, 0.04, 0.42), center=(-0.48, 0.695, bz))
        for rib in range(2):
            ry = 0.74 + rib * 0.065
            mb.add_ellipsoid("ht_oxhide", (0.34 - rib * 0.02, 0.048, 0.19 - rib * 0.01), center=(-0.48, ry, bz), n_seg=14, n_rings=8)
        mb.add_rod("ht_iron", (-0.10, 0.71, bz), (+0.32, 0.67, side * 0.06), 0.036, 0.028, n_seg=10)
    mb.add_rod("ht_iron", (+0.26, 0.67, 0.0), (+0.52, 0.65, 0.0), 0.048, 0.038, n_seg=12)

    # 2. Dressed sandstone Burdinola bloomery furnace & tuyere breast-wall (+X: +0.26 .. +1.02, Z: -0.58 .. +0.34)
    mb.add_frustum_box("ht_sandstone", 0.78, 0.96, 0.72, 0.88, 0.64, y0=0.08, cx=+0.64, cz=-0.10)
    # Surrounded masonry hood cheeks & back wall + carved Hill Talei FURTXA lintel
    mb.add_box("ht_sandstone", (0.20, 0.68, 0.88), center=(+0.90, 1.06, -0.10))
    for sz_c in (-0.46, +0.26):
        mb.add_box("ht_sandstone", (0.68, 0.56, 0.14), center=(+0.64, 1.00, sz_c))
    mb.add_box("ht_paint_red", (0.74, 0.14, 0.92), center=(+0.64, 1.35, -0.10))
    mb.add_box("ht_sandstone", (0.78, 0.11, 0.96), center=(+0.64, 1.475, -0.10))
    # Carved Hill Talei script plaque on the furnace breast-lintel facing -X/+Z
    mb.add_panel_quad("ht_plaque", 0.62, 0.20, center=(+0.64, 0.44, +0.382))
    # Static charcoal hearth bed inside the bloomery basin
    mb.add_box("ht_coals", (0.48, 0.09, 0.56), center=(+0.58, 0.72, -0.10))

    # 3. Peeled oak stump with forged shrink-hoops & horned Basque bloomery anvil (+X/+Z: cx=+0.34, cz=+0.56)
    mb.add_cylinder("ht_oak", 0.24, 0.21, 0.58, n_seg=16, center=(+0.34, 0.37, +0.56))
    for hy in (0.22, 0.54):
        mb.add_cylinder("ht_iron", 0.232, 0.232, 0.036, n_seg=16, center=(+0.34, hy, +0.56))
    mb.add_frustum_box("ht_iron", 0.26, 0.18, 0.20, 0.14, 0.10, y0=0.66, cx=+0.34, cz=+0.56)
    mb.add_box("ht_iron", (0.36, 0.11, 0.16), center=(+0.34, 0.815, +0.56))
    mb.add_rod("ht_iron", (+0.16, 0.82, +0.56), (-0.02, 0.83, +0.56), 0.048, 0.016, n_seg=10)
    # Cross-peen hammer & smith's iron tongs resting on anvil & stump
    mb.add_rod("ht_alder", (+0.28, 0.885, +0.52), (+0.48, 0.905, +0.62), 0.015, 0.014, n_seg=8)
    mb.add_box("ht_iron", (0.055, 0.05, 0.10), center=(+0.28, 0.895, +0.52), rot=_rot_y(0.4))
    mb.add_rod("ht_iron", (+0.54, 0.62, +0.58), (+0.56, 0.20, +0.60), 0.012, 0.010, n_seg=8)

    # 4. Hollowed chiselled granite quench trough filled with water (-Z/+X: cx=+0.52, cz=-0.70)
    mb.add_box("ht_granite", (0.72, 0.12, 0.36), center=(+0.52, 0.14, -0.70))
    for sx_q in (+0.20, +0.84):
        mb.add_box("ht_granite", (0.08, 0.28, 0.36), center=(sx_q, 0.34, -0.70))
    for sz_q in (-0.84, -0.56):
        mb.add_box("ht_granite", (0.56, 0.28, 0.08), center=(+0.52, 0.34, sz_q))
    mb.add_box("ht_water", (0.56, 0.03, 0.20), center=(+0.52, 0.41, -0.70))

    base_idx = sc.add_mesh_node("BurdinolaStationBase", mb, parent=0)

    # Stationary convex collider with full PBR material + UVs + tangents!
    mb_col = HtMeshBuilder("BurdinolaCollider")
    mb_col.add_box("ht_granite", (2.02, 1.44, 1.72), center=(0.0, 0.73, 0.0))
    sc.add_mesh_node("BurdinolaCollider-convcolonly", mb_col, parent=base_idx)

    # 5. Articulated Node_Bellows_L & Node_Bellows_R (hinged at x = -0.12, y = 0.78, z = -0.29 / +0.29)
    for nm, side in [("Node_Bellows_L", -1.0), ("Node_Bellows_R", +1.0)]:
        mb_b = HtMeshBuilder(nm)
        # Upper concertina ox-hide fold, slanted top ashwood leaf, bronze air-flap boss, overhead rocker arm & pull-cord
        mb_b.add_ellipsoid("ht_oxhide", (0.31, 0.065, 0.175), center=(-0.36, 0.06, 0.0), n_seg=14, n_rings=8)
        mb_b.add_beam("ht_alder", (-0.74, 0.13, 0.0), (0.0, 0.03, 0.0), 0.042, 0.40)
        mb_b.add_cylinder("ht_bronze", 0.048, 0.044, 0.022, n_seg=12, center=(-0.44, 0.12, 0.0))
        mb_b.add_rod("ht_rope", (-0.54, 0.13, 0.0), (-0.54, 0.64, 0.0), 0.011, 0.011, n_seg=6)
        mb_b.add_beam("ht_alder", (-0.88, 0.62, 0.0), (-0.12, 0.68, 0.0), 0.05, 0.05)
        mb_b.add_rod("ht_rope", (-0.86, 0.62, 0.0), (-0.86, 0.24, 0.0), 0.012, 0.012, n_seg=6)
        mb_b.add_cylinder("ht_oak", 0.022, 0.022, 0.16, n_seg=8, center=(-0.86, 0.23, 0.0), rot=_rot_x(0.5 * math.pi))
        rest_ang = math.radians(+4.0 if side < 0 else -4.0)
        sc.add_anim_node_with_geom(nm, mb_b, parent=0, translation=(-0.12, 0.78, side * 0.29),
                                   rotation_quat=_quat_from_axis_angle((0.0, 0.0, 1.0), rest_ang))

    # 6. Articulated Node_Hearth_Coals (pulsing glowing charcoal dome & spongy white-hot Furtxa iron bloom!)
    mb_hc = HtMeshBuilder("Node_Hearth_Coals")
    mb_hc.add_ellipsoid("ht_coals", (0.21, 0.085, 0.23), center=(0.0, 0.03, 0.0), n_seg=16, n_rings=8, bump_amp=0.10, seed=17)
    mb_hc.add_ellipsoid("ht_bloom", (0.11, 0.075, 0.10), center=(-0.02, 0.09, +0.02), n_seg=14, n_rings=8, bump_amp=0.16, seed=29)
    sc.add_anim_node_with_geom("Node_Hearth_Coals", mb_hc, parent=0, translation=(+0.58, 0.76, -0.10))

    # 7. Emissive light socket & Operator / Player anchors
    sc.add_empty("Socket_EmberGlow", parent=0, translation=(+0.58, 0.90, -0.10))
    sc.add_empty("Anchor_Operator_0", parent=0, translation=(-1.12, 0.0, 0.0), rotation_quat=_quat_facing_xz((+1.0, 0.0)))
    sc.add_empty("Anchor_Operator_1", parent=0, translation=(+0.34, 0.0, +0.96), rotation_quat=_quat_facing_xz((0.0, -1.0)))
    sc.add_empty("Anchor_Player", parent=0, translation=(-0.10, 0.0, +1.08), rotation_quat=_quat_facing_xz((+0.35, -1.0)))

    # 8. Embedded glTF 2.0 AnimationPlayer clips: idle_loop, work_cycle, interact_burst
    sc.add_clip(
        "idle_loop", 3.6, 25, True,
        lambda u: {
            "Node_Bellows_L": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(3.2) * math.sin(TAU * u)), None),
            "Node_Bellows_R": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), -math.radians(3.2) * math.sin(TAU * u)), None),
            "Node_Hearth_Coals": ((0.0, 0.004 * (0.5 - 0.5 * math.cos(TAU * u)), 0.0), None,
                                  (1.0 + 0.02 * math.sin(TAU * u), 1.0 + 0.04 * math.sin(TAU * u), 1.0 + 0.02 * math.sin(TAU * u))),
        },
    )
    sc.add_clip(
        "work_cycle", 2.0, 29, True,
        lambda u: {
            "Node_Bellows_L": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(10.5) * math.sin(TAU * u)), None),
            "Node_Bellows_R": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), -math.radians(10.5) * math.sin(TAU * u)), None),
            "Node_Hearth_Coals": (
                (0.0, 0.014 * (0.5 - 0.5 * math.cos(TAU * 2.0 * u)), 0.0),
                None,
                (1.0 + 0.045 * (0.5 - 0.5 * math.cos(TAU * 2.0 * u)),
                 1.0 + 0.11 * (0.5 - 0.5 * math.cos(TAU * 2.0 * u)),
                 1.0 + 0.045 * (0.5 - 0.5 * math.cos(TAU * 2.0 * u))),
            ),
        },
    )
    sc.add_clip(
        "interact_burst", 1.6, 25, False,
        lambda u: {
            "Node_Bellows_L": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(13.0) * math.sin(TAU * 2.0 * u) * math.sin(math.pi * u)), None),
            "Node_Bellows_R": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), -math.radians(13.0) * math.sin(TAU * 2.0 * u) * math.sin(math.pi * u)), None),
            "Node_Hearth_Coals": (
                (0.0, 0.022 * math.sin(math.pi * u), 0.0),
                None,
                (1.0 + 0.07 * math.sin(math.pi * u), 1.0 + 0.16 * math.sin(math.pi * u), 1.0 + 0.07 * math.sin(math.pi * u)),
            ),
        },
    )

    return sc.export_glb(OUT_HILL_TALEI_DIR / "htalei_burdinola_forge_station.glb", atlas, include_emissive=True)


# ==============================================================================
# 6. ASSET 2: BASQUE TXALAPARTA PERCUSSION HERO STATION
# ==============================================================================

def build_txalaparta_station(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    godot/data/hill_talei/htalei_txalaparta_station.glb (~1.75 x 0.95 x 0.92 m, min_y = 0.000)
    Two woven chestnut baskets / mortised timber trestles topped with folded ox-hide & corn-husk
    acoustic pads supporting 4 thick tuned alder/oak resonating planks (Node_Plank_0..3) +
    Anchor_Operator_0 & Anchor_Operator_1 facing each other across the planks + Anchor_Player +
    clips idle_loop, work_cycle, interact_burst.
    """
    sc = GlbSceneAssembler("HtaleiTxalapartaRoot", "HtaleiTxalapartaStation")
    mb = HtMeshBuilder("TxalapartaStationBase")

    # 1. Grounded mortised oak & sandstone base runners defining the ~1.75 x 0.95 m station footprint
    for sz in (-0.43, +0.43):
        mb.add_box("ht_oak", (1.36, 0.06, 0.08), center=(0.0, 0.03, sz))
    for sx in (-0.52, +0.52):
        mb.add_frustum_box("ht_sandstone", 0.44, 0.92, 0.40, 0.88, 0.07, y0=0.0, cx=sx, cz=0.0)
        # Inverted woven split-chestnut resonance basket (otarrea) framed by mortised oak trestle cheeks
        mb.add_cylinder("ht_wicker", 0.20, 0.165, 0.58, n_seg=18, center=(sx, 0.36, 0.0), scale_xz=(0.92, 1.95))
        for ry_h in (0.12, 0.38, 0.62):
            mb.add_cylinder("ht_oak", 0.205 - (ry_h - 0.12) * 0.06, 0.205 - (ry_h - 0.12) * 0.06, 0.032, n_seg=18,
                            center=(sx, ry_h, 0.0), scale_xz=(0.94, 1.97))
        # Mortised oak trestle cross-bearer & carved Hill Talei end-plaque
        mb.add_box("ht_oak", (0.16, 0.065, 0.78), center=(sx, 0.68, 0.0))
        mb.add_panel_quad("ht_plaque", 0.22, 0.12, center=(sx, 0.42, +0.39), rot=None)
        mb.add_panel_quad("ht_plaque", 0.22, 0.12, center=(sx, 0.42, -0.39), rot=_rot_y(math.pi))
        # Thick folded stitched ox-hide & dried corn-husk acoustic isolation pad on top of each basket!
        mb.add_box("ht_wicker", (0.20, 0.045, 0.74), center=(sx, 0.735, 0.0))
        mb.add_ellipsoid("ht_oxhide", (0.115, 0.034, 0.38), center=(sx, 0.775, 0.0), n_seg=14, n_rings=6)
        # Side rawhide loops holding spare vertical tapered beechwood makila striker batons (reaching h ~ 0.91 m)
        for sz_m in (-0.41, +0.41):
            if (sx < 0 and sz_m < 0) or (sx > 0 and sz_m > 0):
                mb.add_rod("ht_alder", (sx + (0.14 if sx > 0 else -0.14), 0.38, sz_m),
                           (sx + (0.16 if sx > 0 else -0.16), 0.91, sz_m), 0.024, 0.017, n_seg=10)
                mb.add_cylinder("ht_rawhide", 0.030, 0.030, 0.04, n_seg=10,
                                center=(sx + (0.15 if sx > 0 else -0.15), 0.64, sz_m))

    # Central mortised stretcher rail tying the two basket trestles together low above the ground
    mb.add_box("ht_paint_red", (0.86, 0.065, 0.08), center=(0.0, 0.22, 0.0))

    base_idx = sc.add_mesh_node("TxalapartaStationBase", mb, parent=0)

    # Stationary convex collider with full PBR material + UVs + Lengyel tangents
    mb_col = HtMeshBuilder("TxalapartaCollider")
    mb_col.add_box("ht_oak", (1.72, 0.86, 0.90), center=(0.0, 0.44, 0.0))
    sc.add_mesh_node("TxalapartaCollider-convcolonly", mb_col, parent=base_idx)

    # 2. Four thick tuned alder/oak/chestnut resonating planks: Node_Plank_0 .. Node_Plank_3
    plank_specs = [
        ("Node_Plank_0", -0.255, 1.75, "ht_alder"),
        ("Node_Plank_1", -0.085, 1.68, "ht_oak"),
        ("Node_Plank_2", +0.085, 1.62, "ht_alder"),
        ("Node_Plank_3", +0.255, 1.55, "ht_paint_red"),
    ]
    for idx_p, (p_name, pz, plen, preg) in enumerate(plank_specs):
        mb_p = HtMeshBuilder(p_name)
        mb_p.add_box(preg, (plen, 0.056, 0.135), center=(0.0, 0.028, 0.0))
        # Endgrain caps & incised tuning notches
        for sx_e in (-1.0, +1.0):
            mb_p.add_box("ht_endgrain", (0.012, 0.052, 0.130), center=(sx_e * (0.5 * plen - 0.004), 0.028, 0.0))
        mb_p.add_panel_quad("ht_plaque", 0.24, 0.09, center=(0.0, 0.057, 0.0), rot=_rot_x(-0.5 * math.pi))
        sc.add_anim_node_with_geom(p_name, mb_p, parent=0, translation=(0.0, 0.805, pz))

    # 3. Two operator anchors facing EACH OTHER across the planks + player anchor
    sc.add_empty("Anchor_Operator_0", parent=0, translation=(0.0, 0.0, -0.64), rotation_quat=_quat_facing_xz((0.0, +1.0)))
    sc.add_empty("Anchor_Operator_1", parent=0, translation=(0.0, 0.0, +0.64), rotation_quat=_quat_facing_xz((0.0, -1.0)))
    sc.add_empty("Anchor_Player", parent=0, translation=(+1.04, 0.0, 0.0), rotation_quat=_quat_facing_xz((-1.0, 0.0)))

    # 4. Syncopated Basque txakun / herrena strike recoil & vibration helper
    def _plank_hit(u: float, hit_u: float, amp_y: float, tilt_deg: float, sign_z: float) -> PoseValue:
        du = (u - hit_u) % 1.0
        if du < 0.22:
            t = du / 0.22
            env = math.exp(-5.0 * t)
            dy = -amp_y * math.sin(t * math.pi * 2.5) * env
            ang_z = math.radians(tilt_deg) * sign_z * math.sin(t * math.pi * 3.0) * env
            ang_x = math.radians(0.9 * tilt_deg) * math.sin(t * math.pi * 4.0) * env
            q = _quat_mul(_quat_from_axis_angle((0.0, 0.0, 1.0), ang_z), _quat_from_axis_angle((1.0, 0.0, 0.0), ang_x))
            return ((0.0, dy, 0.0), q.tolist(), (1.0, 1.0, 1.0))
        return ((0.0, 0.0, 0.0), [0.0, 0.0, 0.0, 1.0], (1.0, 1.0, 1.0))

    sc.add_clip(
        "idle_loop", 3.2, 21, True,
        lambda u: {
            f"Node_Plank_{i}": (
                (0.0, 0.0012 * math.sin(TAU * u + i * 0.9), 0.0),
                _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(0.25) * math.sin(TAU * u + i * 1.1)),
                (1.0, 1.0, 1.0),
            )
            for i in range(4)
        },
    )

    def _work_pose(u: float) -> PoseDict:
        # Interlocking txakun (player 0: two beats) + herrena (player 1: syncopated counter-beats) across the 4 planks!
        hits = [(0, 0.00, +1.0), (2, 0.16, -1.0), (1, 0.34, +1.0), (3, 0.50, -1.0), (0, 0.66, -1.0), (2, 0.82, +1.0)]
        out: PoseDict = {f"Node_Plank_{i}": ((0.0, 0.0, 0.0), [0.0, 0.0, 0.0, 1.0], (1.0, 1.0, 1.0)) for i in range(4)}
        for p_idx, h_u, sgn in hits:
            dt, dq, sc_v = _plank_hit(u, h_u, 0.014, 1.85, sgn)
            if abs(dt[1]) > abs(out[f"Node_Plank_{p_idx}"][0][1]):  # type: ignore[index]
                out[f"Node_Plank_{p_idx}"] = (dt, dq, sc_v)
        return out

    def _burst_pose(u: float) -> PoseDict:
        # Rapid rolling txalaparta flourish across all 4 planks settling back to rest at u = 1.0
        fade = math.sin(math.pi * min(1.0, u))
        out: PoseDict = {}
        for i in range(4):
            phase = TAU * (3.0 * u - 0.18 * i)
            dy = -0.016 * fade * max(0.0, math.sin(phase))
            rz = math.radians(2.2) * fade * math.sin(phase * 1.5) * (1.0 if i % 2 == 0 else -1.0)
            out[f"Node_Plank_{i}"] = ((0.0, dy, 0.0), _quat_from_axis_angle((0.0, 0.0, 1.0), rz), (1.0, 1.0, 1.0))
        return out

    sc.add_clip("work_cycle", 1.6, 33, True, _work_pose)
    sc.add_clip("interact_burst", 1.4, 29, False, _burst_pose)

    return sc.export_glb(OUT_HILL_TALEI_DIR / "htalei_txalaparta_station.glb", atlas, include_emissive=False)


# ==============================================================================
# 7. ASSET 3: HILL TALEI IRON BLOOM & TALLY BUNDLE TRADE CARGO
# ==============================================================================

def build_iron_bloom_tally_bundle(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    godot/data/props/trade/iron_bloom_tally_bundle.glb
    Exact dimensions: 0.52 x 0.38 x 0.26 m, min_y = 0.00000, 280-650 tris.
    Rawhide-and-iron-strapped oak cradle of forged Hill Talei iron tally bars & rough spongy bloom,
    with Socket_Emblem, Socket_Seal, Socket_Flourish (+ Socket_Emblem_Front, Socket_Seal_Top, Socket_Flourish_Tie).
    """
    sc = GlbSceneAssembler("IronBloomTallyBundleRoot", "IronBloomTallyBundle")
    mb = HtMeshBuilder("IronBloomTallyBundle")

    # 1. Exact 0.52 x 0.38 m notched oak dunnage skids & cradle side-cheeks (min_y = 0.000)
    for sz in (-0.135, +0.135):
        mb.add_box("ht_oak", (0.52, 0.036, 0.060), center=(0.0, 0.018, sz))
    for sx in (-0.19, +0.19):
        mb.add_box("ht_oak", (0.048, 0.028, 0.38), center=(sx, 0.050, 0.0))
        # Upright cradle end-cleats
        for sz_c in (-0.168, +0.168):
            mb.add_box("ht_oak", (0.046, 0.135, 0.040), center=(sx, 0.125, sz_c))

    # 2. Stacked forged Hill Talei pinched-end wrought-iron tribute tally bars (9 bars in 2 courses)
    for row_i, n_bars in enumerate([5, 4]):
        yb = 0.084 + row_i * 0.040
        z_start = -0.5 * (n_bars - 1) * 0.064
        for bi in range(n_bars):
            zb = z_start + bi * 0.064
            bar_len = 0.495 - 0.015 * row_i
            mb.add_box("ht_iron" if (bi + row_i) % 2 == 0 else "ht_bloom", (bar_len, 0.034, 0.052), center=(0.0, yb, zb))

    # 3. Rough cellular spongy Furtxa iron bloom crowning the bundle to exact h = 0.260 m!
    # Center y = 0.195 + ry = 0.065 -> top at y = 0.260 m!
    mb.add_ellipsoid("ht_bloom", (0.115, 0.065, 0.088), center=(-0.03, 0.195, -0.01), n_seg=10, n_rings=6, bump_amp=0.0, seed=41)
    mb.add_ellipsoid("ht_iron", (0.068, 0.046, 0.062), center=(+0.09, 0.172, +0.02), n_seg=8, n_rings=5, bump_amp=0.0, seed=53)

    # 4. Twin rawhide & forged-iron cinch straps + front carved Hill Talei tally plaque
    for sx_s in (-0.13, +0.13):
        mb.add_box("ht_rawhide", (0.034, 0.145, 0.325), center=(sx_s, 0.126, 0.0))
        mb.add_box("ht_iron", (0.042, 0.042, 0.016), center=(sx_s, 0.135, +0.166))
    mb.add_box("ht_alder", (0.18, 0.085, 0.018), center=(0.0, 0.115, +0.176))
    mb.add_panel_quad("ht_plaque", 0.16, 0.072, center=(0.0, 0.115, +0.186))

    sc.add_mesh_node("IronBloomTallyBundleBody", mb, parent=0)

    # 5. Cultural packaging sockets (both prompt-exact names & KratorItemCatalog standard names, +Z outward)
    q_front = _socket_quat_from_normal((0.0, 0.0, +1.0), (0.0, 1.0, 0.0))
    q_top = _socket_quat_from_normal((0.0, +1.0, 0.0), (0.0, 0.0, -1.0))
    q_tie = _socket_quat_from_normal((+0.7071, +0.7071, 0.0), (0.0, 1.0, 0.0))

    sc.add_empty("Socket_Emblem", parent=0, translation=(0.0, 0.115, +0.190), rotation_quat=q_front)
    sc.add_empty("Socket_Seal", parent=0, translation=(-0.03, 0.260, -0.01), rotation_quat=q_top)
    sc.add_empty("Socket_Flourish", parent=0, translation=(+0.13, 0.198, 0.0), rotation_quat=q_tie)

    sc.add_empty("Socket_Emblem_Front", parent=0, translation=(0.0, 0.115, +0.190), rotation_quat=q_front)
    sc.add_empty("Socket_Seal_Top", parent=0, translation=(-0.03, 0.260, -0.01), rotation_quat=q_top)
    sc.add_empty("Socket_Flourish_Tie", parent=0, translation=(+0.13, 0.198, 0.0), rotation_quat=q_tie)

    info = sc.export_glb(OUT_TRADE_DIR / "iron_bloom_tally_bundle.glb", atlas, include_emissive=False)
    assert 280 <= int(info["tris"]) <= 650, f"iron_bloom_tally_bundle.glb tris={info['tris']} outside [280, 650]!"
    return info


# ==============================================================================
# 8. MAIN ENTRYPOINT & STRICT GLB VERIFICATION
# ==============================================================================

def verify_glb_contract(glb_path: Path) -> Dict[str, object]:
    raw = glb_path.read_bytes()
    magic, ver, length = struct.unpack_from("<III", raw, 0)
    assert magic == 0x46546C67 and ver == 2 and length == len(raw), f"Malformed GLB header in {glb_path}"
    j_len, j_type = struct.unpack_from("<II", raw, 12)
    assert j_type == 0x4E4F534A
    g = json.loads(raw[20 : 20 + j_len].decode("utf-8"))

    mats = g.get("materials", [])
    assert len(mats) >= 1, f"{glb_path.name}: missing materials!"
    prim_count = 0
    for m in g.get("meshes", []):
        for p in m.get("primitives", []):
            prim_count += 1
            attrs = p.get("attributes", {})
            for req_a in ("POSITION", "NORMAL", "TEXCOORD_0", "TANGENT"):
                assert req_a in attrs, f"{glb_path.name} mesh {m.get('name')} missing {req_a}!"
            assert "material" in p, f"{glb_path.name} mesh {m.get('name')} has untextured primitive!"
            mat = mats[p["material"]]
            pbr = mat.get("pbrMetallicRoughness", {})
            assert "baseColorTexture" in pbr, f"{glb_path.name}: missing baseColorTexture!"
            assert "metallicRoughnessTexture" in pbr, f"{glb_path.name}: missing metallicRoughnessTexture!"
            assert "normalTexture" in mat, f"{glb_path.name}: missing normalTexture!"
    assert prim_count > 0
    return {
        "primitives": prim_count,
        "textures": len(g.get("textures", [])),
        "animations": [a["name"] for a in g.get("animations", [])],
        "nodes": [n["name"] for n in g.get("nodes", [])],
    }


def main() -> None:
    print("=== Building Hill Talei Hero Stations & Trade Cargo (.glb) ===")
    station_atlas, cargo_atlas = synthesize_hill_talei_atlas()
    print(
        f"  [PBR] Station 1024x1024 Atlas: {sum(len(b) for b in station_atlas) / 1024.0:.1f} KiB | "
        f"Cargo 512x512 Lossless ORM/NRM Atlas: {sum(len(b) for b in cargo_atlas) / 1024.0:.1f} KiB"
    )

    outputs = [
        build_burdinola_forge_station(station_atlas),
        build_txalaparta_station(station_atlas),
        build_iron_bloom_tally_bundle(cargo_atlas),
    ]
    for info in outputs:
        full_p = REPO_ROOT / str(info["path"])
        v = verify_glb_contract(full_p)
        w, d, h = info["size_wdh"]  # type: ignore[misc]
        print(
            f"  [OK] {info['path']:<56s} | {info['tris']:>5d} tris | {info['kib']:6.1f} KiB | "
            f"WDH={w:.3f}x{d:.3f}x{h:.3f} m | min_y={info['min_y']:+.5f} | "
            f"prims={v['primitives']} (100% PBR+UV+TAN) | clips={v['animations']}"
        )


if __name__ == "__main__":
    main()
