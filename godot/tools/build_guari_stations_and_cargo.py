#!/usr/bin/env python3
"""
Procedural Guari Hero Station Rigs & Trade Cargo Generator
Outputs 4 binary glTF 2.0 (.glb) assets for the Principality of Tiguantin (kits/guari/PLAN.md):

  Hero Stations (godot/data/guari/):
    1. guari_blowpipe_furnace_station.glb (~1.80 x 1.80 x 1.45 m, min_y = 0.00000)
       - Articulated perforated clay-and-tuff huayra silver-smelting furnace with Moche owl-warrior &
         frost-scroll reliefs, Node_EmberBed (+ Socket_EmberGlow), Node_CrucibleGlow (+ Socket_CrucibleGlow),
         3 hinged Node_TuyereShutter_0..2 draft shutters & copper-tipped cane pucuna blowpipes,
         embedded glTF animations: idle_loop, work_cycle, interact_burst,
         plus Anchor_Operator_0..2 (120 deg inward) and Anchor_Player.
    2. guari_backstrap_loom_station.glb (~1.10 x 1.90 x 1.35 m, min_y = 0.00000)
       - Post-anchored diagonal Moche/Guari backstrap loom with carved ragbark post in plastered ashlar base,
         angled cochineal-crimson & silver-cream frost-scroll warp sheet, animated Node_HeddleRod,
         Node_ShedStick, Node_BattenSword, embedded animations: idle_loop, work_cycle, interact_burst,
         plus Anchor_Operator_0 (floor weaver seat) and Anchor_Player.

  Trade Cargo Parcels (godot/data/props/trade/):
    3. stone_honey_jar_crate.glb (0.50 x 0.44 x 0.38 m, min_y = 0.00000, 300..750 tris)
       - Slatted highland ragbark & rope carrier holding 4 wax-sealed carved-stone stirrup-spout
         tower-honey jars nestled in ichu straw, with Socket_Emblem (+Z), Socket_Seal (top),
         Socket_Flourish (corner) + KratorItemCatalog aliases.
    4. sulfur_block_stack.glb (0.48 x 0.44 x 0.34 m, min_y = 0.00000, 300..700 tris)
       - Cord-lashed highland timber pallet/cradle of rough crystalline volcanic yellow Lesser-Throne
         sulfur blocks & crystal spires, with Socket_Emblem, Socket_Seal, Socket_Flourish + aliases.

Strict Invariants:
  - ZERO untextured or vertex-color primitives: every primitive carries TEXCOORD_0, Lengyel VEC4 TANGENT,
    and real PBR textures (baseColorTexture + normalTexture + metallicRoughnessTexture sampled from
    core/materials/library/ blended with canonical Moche/Qori motifs; zero English text, zero Tabisti motifs).
  - Exact resting floor plane min_y = 0.00000 m (|min_y| <= 1e-4).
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
OUT_GUARI_DIR = REPO_ROOT / "godot" / "data" / "guari"
OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"

TAU = 2.0 * math.pi
ATLAS_SIZE = 1024
TILE_CELL = 256
TILE_GUTTER = 12
TILE_CORE = TILE_CELL - 2 * TILE_GUTTER  # 232 px core + 12 px gutter per side


# ==============================================================================
# 1. MATH, QUATERNION & BASIS HELPERS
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
    """Builds right-handed glTF quaternion [qx, qy, qz, qw] with local +Z = outward_nrm and +Y upright."""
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
# 2. LIBRARY PBR SAMPLING & CANONICAL GUARI MOCHE / QORI ATLAS SYNTHESIS
# ==============================================================================

def _load_lib_map(mat_name: str, filename: str, size: int = TILE_CORE) -> Optional[np.ndarray]:
    p = MAT_LIB_DIR / mat_name / filename
    if p.is_file() and os.path.getsize(p) > 2048:
        with Image.open(p) as im:
            im = im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS)
            return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _load_lib_gray(mat_name: str, filename: str, size: int = TILE_CORE) -> Optional[np.ndarray]:
    arr = _load_lib_map(mat_name, filename, size=size)
    if arr is None:
        return None
    return 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]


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
    y = np.broadcast_to(np.arange(size, dtype=np.float32)[:, None] / size, (size, size))
    x = np.broadcast_to(np.arange(size, dtype=np.float32)[None, :] / size, (size, size))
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


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, weight: float = 0.45) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([weight, weight, 1.0], dtype=np.float32)
    rx, ry = b[..., 0] + d[..., 0], b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.25, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


class LibBank:
    def __init__(self, size: int = TILE_CORE) -> None:
        self.S = size
        self._cache: Dict[Tuple[str, str], np.ndarray] = {}

    def rgb(self, mat_name: str, fallback: Tuple[float, float, float] = (0.5, 0.5, 0.5)) -> np.ndarray:
        key = (mat_name, "alb")
        if key not in self._cache:
            m = _load_lib_map(mat_name, "albedo.jpg", self.S)
            if m is None:
                m = _load_lib_map(mat_name, "albedo.png", self.S)
            assert m is not None, f"Missing library albedo for {mat_name}"
            self._cache[key] = _make_tileable(m)
        return self._cache[key].copy()

    def nrm(self, mat_name: str) -> np.ndarray:
        key = (mat_name, "nrm")
        if key not in self._cache:
            m = _load_lib_map(mat_name, "normal.jpg", self.S)
            if m is None:
                m = _load_lib_map(mat_name, "normal.png", self.S)
            assert m is not None, f"Missing library normal for {mat_name}"
            self._cache[key] = _make_tileable(m)
        return self._cache[key].copy()

    def rgh(self, mat_name: str, fallback: float = 0.65) -> np.ndarray:
        key = (mat_name, "rgh")
        if key not in self._cache:
            g = _load_lib_gray(mat_name, "roughness.png", self.S)
            if g is None:
                g = _load_lib_gray(mat_name, "roughness.jpg", self.S)
            self._cache[key] = _make_tileable(g) if g is not None else np.full((self.S, self.S), fallback, np.float32)
        return self._cache[key].copy()


def _draw_frost_scroll_row(draw: ImageDraw.ImageDraw, S: int, y0: int, bh: int, col_wave: Tuple[int, int, int], col_ink: Tuple[int, int, int]) -> None:
    """Curvilinear Moche wave / highland frost-scroll band (zero step-fret, zero chakana)."""
    draw.line([(0, y0 + 2), (S, y0 + 2)], fill=col_ink, width=2)
    draw.line([(0, y0 + bh - 2), (S, y0 + bh - 2)], fill=col_ink, width=2)
    step = max(24, int(bh * 1.15))
    for x in range(-step, S + step, step):
        pts = []
        for k in range(14):
            t = k / 13.0
            ang = -0.3 + t * math.pi * 1.65
            rad = bh * (0.36 - 0.20 * t)
            px = x + step * 0.52 + math.cos(ang) * rad
            py = y0 + bh * 0.54 - math.sin(ang) * rad
            pts.append((px, py))
        draw.line([(x, y0 + bh - 4), (x + step * 0.30, y0 + bh * 0.22), pts[0]], fill=col_wave, width=max(2, bh // 6))
        draw.line(pts, fill=col_wave, width=max(2, bh // 6))


def _draw_owl_warrior_emblem(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float) -> None:
    """Canonical Guari fanged owl-warrior face of the Lesser Throne Apu (red/ochre/cream/black/brucite-teal)."""
    red = (168, 44, 34)
    ochre = (208, 146, 46)
    cream = (242, 235, 220)
    blk = (34, 29, 26)
    teal = (46, 126, 122)

    # Crescent headdress crown above head
    cres_pts = [(cx + math.cos(a) * r * 0.92, cy - r * 0.24 - math.sin(a) * r * 0.68) for a in np.linspace(0.15, math.pi - 0.15, 15)]
    cres_pts.append((cx, cy - r * 0.20))
    draw.polygon(cres_pts, fill=ochre, outline=blk)
    # Turquoise ear spools
    for sx in (-1.0, 1.0):
        ex = cx + sx * r * 0.78
        ey = cy + r * 0.08
        draw.ellipse([ex - r * 0.18, ey - r * 0.18, ex + r * 0.18, ey + r * 0.18], fill=teal, outline=blk, width=2)
        draw.ellipse([ex - r * 0.06, ey - r * 0.06, ex + r * 0.06, ey + r * 0.06], fill=cream)
    # Owl-warrior shield mask
    face_poly = [(cx - r * 0.58, cy - r * 0.26), (cx + r * 0.58, cy - r * 0.26), (cx + r * 0.52, cy + r * 0.48), (cx, cy + r * 0.64), (cx - r * 0.52, cy + r * 0.48)]
    draw.polygon(face_poly, fill=red, outline=blk)
    # Concentric owl eyes & brow plumes
    for sx in (-1.0, 1.0):
        ox = cx + sx * r * 0.26
        oy = cy - r * 0.02
        draw.ellipse([ox - r * 0.18, oy - r * 0.18, ox + r * 0.18, oy + r * 0.18], fill=cream, outline=blk, width=2)
        draw.ellipse([ox - r * 0.08, oy - r * 0.08, ox + r * 0.08, oy + r * 0.08], fill=blk)
        draw.line([(cx, cy - r * 0.06), (cx + sx * r * 0.32, cy - r * 0.30), (cx + sx * r * 0.56, cy - r * 0.16)], fill=blk, width=3)
    # Hooked beak & crescent nose ornament
    draw.polygon([(cx - r * 0.12, cy + r * 0.04), (cx + r * 0.12, cy + r * 0.04), (cx, cy + r * 0.24)], fill=ochre, outline=blk)
    # Bared mouth with interlocking Moche deity fangs
    mx0, my0, mx1, my1 = cx - r * 0.34, cy + r * 0.30, cx + r * 0.34, cy + r * 0.52
    draw.rectangle([mx0, my0, mx1, my1], fill=blk)
    for fx in (-0.20, 0.20):
        draw.polygon([(cx + fx * r - r * 0.06, my0), (cx + fx * r + r * 0.06, my0), (cx + fx * r, my1 - 2)], fill=cream)
    for fx in (-0.07, 0.07):
        draw.polygon([(cx + fx * r - r * 0.05, my1), (cx + fx * r + r * 0.05, my1), (cx + fx * r, my0 + 4)], fill=cream)


def _draw_qori_khipu_frieze(draw: ImageDraw.ImageDraw, S: int, y0: int, bh: int) -> None:
    """Canonical Qori knotted-cord khipu script (kscript_plaques.gd): zero Latin/English characters."""
    ink = (38, 24, 20)
    dyes = [(184, 135, 46), (163, 54, 31), (61, 135, 130)]  # ochre a, cochineal i, teal u
    my = y0 + int(bh * 0.18)
    draw.line([(12, my), (S - 12, my)], fill=ink, width=3)
    for i in range(8):
        px = 22 + i * 26
        if i == 4:
            draw.ellipse([px - 4, my - 4, px + 4, my + 4], fill=ink)
            continue
        dye = dyes[i % 3]
        plen = int(bh * (0.45 if i == 6 else 0.76))
        draw.line([(px, my), (px, my + plen)], fill=dye, width=3)
        for k in range(1 + (i % 3)):
            ky = my + 12 + k * 11
            draw.ellipse([px - 3, ky - 3, px + 3, ky + 3], fill=ink)


GUARI_TILES: Dict[str, Tuple[int, int]] = {
    "gu_tuff_ashlar": (0, 0),
    "gu_carbonate_ashlar": (1, 0),
    "gu_moche_plaster_relief": (2, 0),
    "gu_huayra_terracotta": (3, 0),
    "gu_ragbark_timber": (0, 1),
    "gu_cane_bamboo": (1, 1),
    "gu_ichu_straw": (2, 1),
    "gu_hemp_cordage": (3, 1),
    "gu_sheet_silver": (0, 2),
    "gu_copper_tuyere": (1, 2),
    "gu_kaolin_royal": (2, 2),
    "gu_turquoise_inlay": (3, 2),
    "gu_loom_warp_textile": (0, 3),
    "gu_crimson_wool": (1, 3),
    "gu_ember_glow": (2, 3),
    "gu_leather_bone": (3, 3),
}


def synthesize_guari_station_atlas(bank: LibBank) -> Tuple[bytes, bytes, bytes, bytes]:
    """Synthesizes 1024x1024 PBR Albedo + ORM + Normal + Emissive atlas for Guari hero stations."""
    S = TILE_CORE
    a_alb = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    a_orm = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    a_nrm = np.dstack([np.full((ATLAS_SIZE, ATLAS_SIZE), 0.5, np.float32), np.full((ATLAS_SIZE, ATLAS_SIZE), 0.5, np.float32), np.ones((ATLAS_SIZE, ATLAS_SIZE), np.float32)])
    a_emi = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)

    yy = np.broadcast_to(np.linspace(0, 1, S, endpoint=False, dtype=np.float32)[:, None], (S, S))
    xx = np.broadcast_to(np.linspace(0, 1, S, endpoint=False, dtype=np.float32)[None, :], (S, S))
    f1 = _periodic_fbm(S, [2, 5, 11], [0.50, 0.32, 0.18], seed=601)
    f2 = _periodic_fbm(S, [3, 7, 15], [0.46, 0.34, 0.20], seed=602)

    def put(col: int, row: int, alb: np.ndarray, ao: np.ndarray | float, rgh: np.ndarray | float, met: np.ndarray | float, nrm: np.ndarray, emi: Optional[np.ndarray] = None, clamp: bool = False) -> None:
        ao_a = np.full((S, S), ao, np.float32) if isinstance(ao, (int, float)) else ao.astype(np.float32)
        rgh_a = np.full((S, S), rgh, np.float32) if isinstance(rgh, (int, float)) else rgh.astype(np.float32)
        met_a = np.full((S, S), met, np.float32) if isinstance(met, (int, float)) else met.astype(np.float32)
        orm = np.stack([np.clip(ao_a, 0.35, 1.0), np.clip(rgh_a, 0.20, 0.94), np.clip(met_a, 0.0, 1.0)], axis=-1)
        emi_a = np.zeros((S, S, 3), np.float32) if emi is None else np.clip(emi.astype(np.float32), 0.0, 1.0)
        ix = np.clip(np.arange(TILE_CELL) - TILE_GUTTER, 0, S - 1) if clamp else ((np.arange(TILE_CELL) - TILE_GUTTER) % S)
        iy = np.clip(np.arange(TILE_CELL) - TILE_GUTTER, 0, S - 1) if clamp else ((np.arange(TILE_CELL) - TILE_GUTTER) % S)
        x0, y0 = col * TILE_CELL, row * TILE_CELL
        a_alb[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.clip(alb[np.ix_(iy, ix)], 0.02, 0.98)
        a_orm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = orm[np.ix_(iy, ix)]
        a_nrm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.clip(nrm[np.ix_(iy, ix)], 0.0, 1.0)
        a_emi[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = emi_a[np.ix_(iy, ix)]

    # (0,0) gu_tuff_ashlar — Dark volcanic outland tuff masonry
    tuff_rgb = bank.rgb("stone.tuff.hewn") * np.array([0.82, 0.78, 0.74], np.float32)
    put(0, 0, tuff_rgb, 0.90, bank.rgh("stone.tuff.hewn") * 0.8 + 0.16, 0.0, bank.nrm("stone.tuff.hewn"))

    # (1,0) gu_carbonate_ashlar — Warm highland carbonate-shelf ashlar
    ash_rgb = bank.rgb("stone.sandstone.ashlar") * np.array([1.02, 0.98, 0.92], np.float32)
    put(1, 0, ash_rgb, 0.92, bank.rgh("stone.sandstone.ashlar") * 0.75 + 0.18, 0.0, bank.nrm("stone.sandstone.ashlar"))

    # (2,0) gu_moche_plaster_relief — Lime-plastered fanged owl-warrior + frost-scroll + Qori khipu frieze
    pl_base = bank.rgb("plaster.white_stucco_02") * np.array([0.98, 0.94, 0.86], np.float32)
    im_pl = Image.fromarray(np.clip(pl_base * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    d_pl = ImageDraw.Draw(im_pl)
    _draw_frost_scroll_row(d_pl, S, 6, 36, (168, 44, 34), (34, 29, 26))
    _draw_owl_warrior_emblem(d_pl, S * 0.5, S * 0.48, 56.0)
    _draw_qori_khipu_frieze(d_pl, S, S - 60, 54)
    pl_rgb = np.asarray(im_pl, dtype=np.float32) / 255.0
    pl_h = 1.0 - (0.299 * pl_rgb[..., 0] + 0.587 * pl_rgb[..., 1] + 0.114 * pl_rgb[..., 2])
    put(2, 0, pl_rgb, 0.92, 0.78, 0.0, _blend_normals(bank.nrm("plaster.white_stucco_02"), _height_to_normal(pl_h * 0.6, 2.4), 0.5), clamp=True)

    # (3,0) gu_huayra_terracotta — Fired refractory clay-and-tuff smelter wall with heat-soot gradient
    tc_rgb = bank.rgb("ceramic.terracotta") * (0.72 + 0.34 * (1.0 - 0.35 * f1[..., None]))
    put(3, 0, tc_rgb, 0.88, 0.76, 0.0, bank.nrm("ceramic.terracotta"))

    # (0,1) gu_ragbark_timber — Seasoned highland ragbark & carved hardwood
    wd_rgb = (0.65 * bank.rgb("wood.carved") + 0.35 * bank.rgb("bark.ragbark")) * np.array([0.86, 0.68, 0.52], np.float32)
    put(0, 1, wd_rgb, 0.90, 0.62, 0.0, bank.nrm("wood.carved"))

    # (1,1) gu_cane_bamboo — Golden highland reed/cane pucuna blowpipe & shed stick
    cn_stripes = 0.88 + 0.12 * np.cos(TAU * xx * 10.0)
    cn_rgb = bank.rgb("straw.plaited") * np.array([1.06, 0.94, 0.66], np.float32) * cn_stripes[..., None]
    put(1, 1, cn_rgb, 0.92, 0.46, 0.0, bank.nrm("straw.plaited"))

    # (2,1) gu_ichu_straw — Golden high-puna ichu bunchgrass mat
    st_rgb = bank.rgb("straw.bedding") * np.array([1.04, 0.94, 0.66], np.float32)
    put(2, 1, st_rgb, 0.86, 0.84, 0.0, bank.nrm("straw.bedding"))

    # (3,1) gu_hemp_cordage — Braided cairn-nettle & hemp rope lashing
    rp_rgb = bank.rgb("fibre.rope") * np.array([0.98, 0.88, 0.70], np.float32)
    put(3, 1, rp_rgb, 0.88, 0.78, 0.0, bank.nrm("fibre.rope"))

    # (0,2) gu_sheet_silver — Hammered sheet-silver ("the Apu's sweat")
    sv_lum = 0.82 + 0.16 * (bank.rgb("metal.pewter").mean(-1) - 0.5) + 0.06 * f2
    sv_rgb = np.stack([sv_lum * 0.98, sv_lum * 0.99, np.clip(sv_lum * 1.02, 0, 1)], axis=-1)
    put(0, 2, sv_rgb, 0.94, 0.28 + 0.10 * f1, 0.92, bank.nrm("metal.pewter"))

    # (1,2) gu_copper_tuyere — Hammered gilded-copper & bronze blowpipe tuyere nozzles
    cu_rgb = bank.rgb("metal.bronze.leafscale") * np.array([1.18, 0.78, 0.50], np.float32)
    put(1, 2, cu_rgb, 0.92, 0.34 + 0.12 * f2, 0.90, bank.nrm("metal.bronze.leafscale"))

    # (2,2) gu_kaolin_royal — Lesser-Throne white kaolin crucible & fine-line slip
    ka_rgb = bank.rgb("bone.ivory") * np.array([1.05, 1.02, 0.96], np.float32)
    put(2, 2, ka_rgb, 0.95, 0.42, 0.0, bank.nrm("bone.ivory"))

    # (3,2) gu_turquoise_inlay — Veined highland turquoise & brucite teal
    tq_rgb = bank.rgb("rock.turquoise.vein") * np.array([0.85, 1.06, 1.02], np.float32)
    put(3, 2, tq_rgb, 0.94, 0.32, 0.0, bank.nrm("rock.turquoise.vein"))

    # (0,3) gu_loom_warp_textile — Woven Moche crimson, silver-cream & sulfur-yellow frost-scroll warp cloth
    wl_base = bank.rgb("cloth.wool.fulled")
    im_tx = Image.new("RGB", (S, S), (235, 227, 208))
    d_tx = ImageDraw.Draw(im_tx)
    # Upper half: bare vertical cairn-nettle warp threads; lower half: woven crimson & frost-scroll cloth!
    for wx in range(0, S, 4):
        col_w = (210, 196, 164) if (wx // 4) % 2 == 0 else (168, 42, 34)
        d_tx.line([(wx, 0), (wx, S // 2)], fill=col_w, width=2)
    d_tx.rectangle([0, S // 2, S, S], fill=(158, 36, 32))
    _draw_frost_scroll_row(d_tx, S, S // 2 + 10, 38, (238, 230, 212), (34, 29, 26))
    _draw_frost_scroll_row(d_tx, S, S - 54, 38, (218, 180, 42), (34, 29, 26))
    tx_arr = (np.asarray(im_tx, np.float32) / 255.0) * (0.78 + 0.34 * wl_base.mean(-1)[..., None])
    warp_rib = 0.5 + 0.5 * np.cos(TAU * xx * 28.0)
    put(0, 3, tx_arr, 0.92, 0.80, 0.0, _blend_normals(bank.nrm("cloth.wool.fulled"), _height_to_normal(warp_rib * 0.35, 2.2), 0.45), clamp=True)

    # (1,3) gu_crimson_wool — Cochineal-crimson & llama-pelt cushion wool
    cw_rgb = bank.rgb("cloth.wool.fulled") * np.array([1.15, 0.28, 0.25], np.float32)
    put(1, 3, cw_rgb, 0.90, 0.84, 0.0, bank.nrm("cloth.wool.fulled"))

    # (2,3) gu_ember_glow — Glowing white-orange charcoal embers & molten silver-slag bath
    eb_heat = np.clip(0.35 + 0.65 * f1, 0.0, 1.0)
    eb_rgb = np.stack([0.25 + 0.75 * eb_heat, 0.08 + 0.58 * (eb_heat ** 1.6), 0.04 + 0.22 * (eb_heat ** 2.6)], axis=-1)
    eb_emi = np.stack([0.95 * eb_heat, 0.48 * (eb_heat ** 1.5), 0.14 * (eb_heat ** 2.4)], axis=-1)
    put(2, 3, eb_rgb, 0.95, 0.65, 0.0, _height_to_normal(f1 * 0.65, 2.8), emi=eb_emi)

    # (3,3) gu_leather_bone — Cuir-bouilli backstrap leather & polished bone wich'una tool
    lb_rgb = bank.rgb("leather.cuir_bouilli") * np.array([0.88, 0.62, 0.42], np.float32)
    put(3, 3, lb_rgb, 0.90, 0.52, 0.0, bank.nrm("leather.cuir_bouilli"))

    def _jpg(arr: np.ndarray, q: int = 90, sub: int = 0) -> bytes:
        buf = io.BytesIO()
        Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB").save(buf, format="JPEG", quality=q, subsampling=sub, optimize=True)
        return buf.getvalue()

    return _jpg(a_alb, 90, 1), _jpg(a_orm, 88, 1), _jpg(a_nrm, 92, 0), _jpg(a_emi, 88, 1)


def synthesize_guari_cargo_tiles(bank: LibBank) -> Dict[str, Tuple[np.ndarray, np.ndarray, np.ndarray]]:
    """Synthesizes crisp 232px dielectric PBR tiles (Albedo, ORM, Normal) for Guari trade cargo."""
    S = TILE_CORE
    f1 = _periodic_fbm(S, [2, 6, 14], [0.50, 0.32, 0.18], seed=701)
    f2 = _periodic_fbm(S, [3, 9, 19], [0.46, 0.34, 0.20], seed=702)
    tiles: Dict[str, Tuple[np.ndarray, np.ndarray, np.ndarray]] = {}

    def add_t(name: str, alb: np.ndarray, ao: float | np.ndarray, rgh: float | np.ndarray, nrm: np.ndarray) -> None:
        ao_a = np.full((S, S), ao, np.float32) if isinstance(ao, (int, float)) else ao.astype(np.float32)
        rgh_a = np.full((S, S), rgh, np.float32) if isinstance(rgh, (int, float)) else rgh.astype(np.float32)
        orm = np.stack([np.clip(ao_a, 0.45, 1.0), np.clip(rgh_a, 0.30, 0.92), np.zeros((S, S), np.float32)], axis=-1)
        tiles[name] = (np.clip(alb, 0.02, 0.98).astype(np.float32), orm, np.clip(nrm, 0.0, 1.0).astype(np.float32))

    # 1. Ragbark crate timber
    add_t("ragbark_crate", bank.rgb("wood.beam") * np.array([0.84, 0.66, 0.48], np.float32), 0.90, 0.68, bank.nrm("wood.beam"))
    # 2. Braided hemp rope
    add_t("hemp_rope", bank.rgb("fibre.rope") * np.array([1.02, 0.90, 0.70], np.float32), 0.86, 0.80, bank.nrm("fibre.rope"))
    # 3. Ichu packing straw
    add_t("ichu_straw", bank.rgb("straw.bedding") * np.array([1.06, 0.95, 0.64], np.float32), 0.84, 0.86, bank.nrm("straw.bedding"))
    # 4. Carved carbonate stone honey jar
    st_alb = bank.rgb("stone.sandstone.ashlar") * np.array([0.96, 0.93, 0.88], np.float32) * (0.90 + 0.16 * f1[..., None])
    add_t("carved_stone_jar", st_alb, 0.92, 0.56, bank.nrm("stone.sandstone.ashlar"))
    # 5. Golden tower-honey beeswax seal
    wx_alb = bank.rgb("wax.candle") * np.array([1.08, 0.82, 0.28], np.float32)
    add_t("honey_beeswax", wx_alb, 0.95, 0.38, bank.nrm("wax.candle"))
    # 6. Cochineal crimson tie band
    add_t("crimson_tie", bank.rgb("cloth.wool.fulled") * np.array([1.12, 0.26, 0.24], np.float32), 0.90, 0.82, bank.nrm("cloth.wool.fulled"))
    # 7. Crystalline Lesser-Throne volcanic yellow sulfur
    sul_tex = bank.rgb("wood.sulphur")
    cryst = np.abs(np.cos(TAU * (f1 * 2.5 + f2 * 1.5)))
    sul_alb = (0.42 * sul_tex + 0.58 * np.array([0.95, 0.86, 0.16], np.float32)) * (0.82 + 0.28 * cryst[..., None])
    sul_nrm = _blend_normals(bank.nrm("stone.tuff.hewn"), _height_to_normal(cryst * 0.75, 3.0), 0.60)
    add_t("volcanic_sulfur", sul_alb, 0.88 + 0.10 * cryst, 0.36 + 0.24 * (1.0 - cryst), sul_nrm)

    return tiles


# ==============================================================================
# 3. UV-MAPPED + LENGYEL-TANGENT MESH BUILDER
# ==============================================================================

def _uv_in_atlas(uv01: np.ndarray, col: int, row: int, atlas_w: int = ATLAS_SIZE, atlas_h: int = ATLAS_SIZE) -> np.ndarray:
    u = np.clip(uv01[:, 0], 0.0, 1.0)
    v = np.clip(uv01[:, 1], 0.0, 1.0)
    x_px = col * TILE_CELL + TILE_GUTTER + u * TILE_CORE
    y_px = row * TILE_CELL + TILE_GUTTER + v * TILE_CORE
    return np.column_stack([x_px / float(atlas_w), y_px / float(atlas_h)]).astype(np.float32)


def _compute_lengyel_tangents(pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, idx: np.ndarray) -> np.ndarray:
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
    assert np.all(np.isfinite(tangent)), "NaN in Lengyel tangent!"
    return tangent


class MeshBuilder:
    def __init__(self, tile_map: Dict[str, Tuple[int, int]], atlas_wh: Tuple[int, int] = (ATLAS_SIZE, ATLAS_SIZE)) -> None:
        self.tile_map = tile_map
        self.atlas_wh = atlas_wh
        self._pos: List[np.ndarray] = []
        self._nrm: List[np.ndarray] = []
        self._uv: List[np.ndarray] = []
        self._idx: List[np.ndarray] = []
        self._vc: int = 0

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
        col, row = self.tile_map[tile]
        uv_m = _uv_in_atlas(uv01, col, row, self.atlas_wh[0], self.atlas_wh[1])
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        nl = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(nl > 1e-8, n / np.maximum(nl, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))

        tris = idx.reshape(-1, 3).astype(np.uint32, copy=True)
        fn = np.cross(p[tris[:, 1]] - p[tris[:, 0]], p[tris[:, 2]] - p[tris[:, 0]])
        avg_n = n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]]
        flip = np.einsum("ij,ij->i", fn, avg_n) < 0.0
        if np.any(flip):
            tris[flip, 1], tris[flip, 2] = tris[flip, 2].copy(), tris[flip, 1].copy()

        self._pos.append(p)
        self._nrm.append(n)
        self._uv.append(uv_m)
        self._idx.append(tris.reshape(-1) + self._vc)
        self._vc += len(p)

    def add_box(
        self,
        tile: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        omit_bottom: bool = False,
    ) -> None:
        hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
        faces = [
            ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
            ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
            ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
            ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
            ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
        ]
        if not omit_bottom:
            faces.append(([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)))
        nf = len(faces)
        pos = np.array([v for f, _ in faces for v in f], dtype=np.float32)
        nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
        uv = np.tile(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), (nf, 1))
        k = np.arange(nf, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(tile, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_frustum_box(
        self,
        tile: str,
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
        xb, zb = 0.5 * w_bot, 0.5 * d_bot
        xt, zt = 0.5 * w_top, 0.5 * d_top
        y1 = y0 + h
        quads = [
            [(+xb, y0, +zb), (+xb, y0, -zb), (+xt, y1, -zt), (+xt, y1, +zt)],
            [(-xb, y0, -zb), (-xb, y0, +zb), (-xt, y1, +zt), (-xt, y1, -zt)],
            [(-xt, y1, +zt), (+xt, y1, +zt), (+xt, y1, -zt), (-xt, y1, -zt)],
            [(-xb, y0, -zb), (+xb, y0, -zb), (+xb, y0, +zb), (-xb, y0, +zb)],
            [(-xb, y0, +zb), (+xb, y0, +zb), (+xt, y1, +zt), (-xt, y1, +zt)],
            [(+xb, y0, -zb), (-xb, y0, -zb), (-xt, y1, -zt), (+xt, y1, -zt)],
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
        self.add_raw(tile, np.vstack(pos_l), np.vstack(nrm_l), uv, idx, rot=rot, offset=(cx, 0.0, cz))

    def add_lathe(
        self,
        tile: str,
        profile_ra: List[Tuple[float, float]],
        n_seg: int = 16,
        axis: str = "y",
        smooth: bool = True,
        theta0: float = 0.0,
        theta1: float = TAU,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        prof = np.asarray(profile_ra, dtype=np.float32)
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        s_cum = np.concatenate([[0.0], np.cumsum(ds)])
        tot_s = max(float(s_cum[-1]), 1e-5)
        cols = n_seg + 1
        ang = theta0 + (theta1 - theta0) * (np.arange(cols, dtype=np.float32) / n_seg)
        u_vals = np.linspace(0.0, 1.0, cols, dtype=np.float32)
        ca, sa = np.cos(ang), np.sin(ang)
        sx, sz = scale_xz

        for i in range(len(prof) - 1):
            r0, a0 = float(prof[i, 0]), float(prof[i, 1])
            r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
            if r0 < 1e-6 and r1 < 1e-6:
                continue
            v0, v1 = float(s_cum[i] / tot_s), float(s_cum[i + 1] / tot_s)
            dr, da = r1 - r0, a1 - a0
            sl = math.hypot(dr, da)
            if sl < 1e-7:
                continue
            nr, na = da / sl, -dr / sl

            def _ring(rv: float, av: float) -> Tuple[np.ndarray, np.ndarray]:
                if axis == "y":
                    p = np.column_stack([rv * sa * sx, np.full(cols, av, np.float32), rv * ca * sz])
                    n = np.column_stack([nr * sa / max(sx, 1e-4), np.full(cols, na, np.float32), nr * ca / max(sz, 1e-4)])
                elif axis == "x":
                    p = np.column_stack([np.full(cols, av, np.float32), rv * ca * sx, rv * sa * sz])
                    n = np.column_stack([np.full(cols, na, np.float32), nr * ca / max(sx, 1e-4), nr * sa / max(sz, 1e-4)])
                else:
                    p = np.column_stack([rv * ca * sx, rv * sa * sz, np.full(cols, av, np.float32)])
                    n = np.column_stack([nr * ca / max(sx, 1e-4), nr * sa / max(sz, 1e-4), np.full(cols, na, np.float32)])
                return p.astype(np.float32), n.astype(np.float32)

            p0, n0 = _ring(r0, a0)
            p1, n1 = _ring(r1, a1)
            if smooth:
                pos = np.vstack([p0, p1])
                nrm = np.vstack([n0, n1])
                uv = np.vstack([np.column_stack([u_vals, np.full(cols, 1.0 - v0, np.float32)]), np.column_stack([u_vals, np.full(cols, 1.0 - v1, np.float32)])])
                k = np.arange(cols - 1, dtype=np.uint32)
                tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
                self.add_raw(tile, pos, nrm, uv, tris, rot=rot, offset=offset)
            else:
                q = cols - 1
                va, vb, vc_p, vd = p0[:-1], p0[1:], p1[1:], p1[:-1]
                fn = np.cross(vb - va, vd - va)
                ref = 0.5 * (n0[:-1] + n1[1:])
                fn[np.einsum("ij,ij->i", fn, ref) < 0.0] *= -1.0
                pos = np.empty((q * 4, 3), dtype=np.float32)
                pos[0::4], pos[1::4], pos[2::4], pos[3::4] = va, vb, vc_p, vd
                nrm = np.repeat(fn, 4, axis=0)
                uv = np.empty((q * 4, 2), dtype=np.float32)
                uv[0::4] = np.column_stack([u_vals[:-1], np.full(q, 1.0 - v0, np.float32)])
                uv[1::4] = np.column_stack([u_vals[1:], np.full(q, 1.0 - v0, np.float32)])
                uv[2::4] = np.column_stack([u_vals[1:], np.full(q, 1.0 - v1, np.float32)])
                uv[3::4] = np.column_stack([u_vals[:-1], np.full(q, 1.0 - v1, np.float32)])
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
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        cap_bot: bool = True,
        cap_top: bool = True,
        smooth: bool = True,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(tile, prof, n_seg=n_seg, axis=axis, smooth=smooth, rot=rot, offset=center)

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
        self.add_cylinder(tile, r0, r0 if r1 is None else r1, ln, n_seg=n_seg, axis="y", center=0.5 * (a + b), cap_bot=caps, cap_top=caps, rot=_basis_from_dir(d))

    def add_polyline_tube(self, tile: str, pts: List[Tuple[float, float, float]], radius: float, n_seg: int = 6, caps: bool = True) -> None:
        m = len(pts) - 1
        for i in range(m):
            self.add_tube(tile, pts[i], pts[i + 1], radius, radius, n_seg=n_seg, caps=caps and (i == 0 or i == m - 1))

    def add_annulus(self, tile: str, r_in: float, r_out: float, y0: float, y1: float, n_seg: int = 18, offset: Tuple[float, float, float] = (0.0, 0.0, 0.0)) -> None:
        self.add_lathe(tile, [(r_in, y0), (r_out, y0), (r_out, y1), (r_in, y1), (r_in, y0)], n_seg=n_seg, axis="y", smooth=True, offset=offset)

    def compile_primitive(self, mat_index: int = 0) -> Dict[str, Any]:
        pos = np.vstack(self._pos).astype(np.float32)
        nrm = np.vstack(self._nrm).astype(np.float32)
        uv = np.vstack(self._uv).astype(np.float32)
        idx = np.concatenate(self._idx).astype(np.uint32)

        key = np.hstack([
            np.round(pos * 16000.0).astype(np.int32),
            np.round(nrm * 2000.0).astype(np.int32),
            np.round(uv * 16384.0).astype(np.int32),
        ])
        _, first_idx, inv_map = np.unique(key, axis=0, return_index=True, return_inverse=True)
        pos, nrm, uv = pos[first_idx], nrm[first_idx], uv[first_idx]
        idx = inv_map[idx].astype(np.uint32)
        tan = _compute_lengyel_tangents(pos, nrm, uv, idx)
        assert np.all(np.isfinite(pos)) and np.all(np.isfinite(nrm)) and np.all(np.isfinite(uv))
        return {"material": mat_index, "pos": pos, "nrm": nrm, "tan": tan, "uv": uv, "idx": idx}


# ==============================================================================
# 4. MULTI-NODE ANIMATED HERO STATION SCENE BUILDER
# ==============================================================================

PoseTrack = Dict[str, Tuple[Optional[Tuple[float, float, float]], Optional[List[float]], Optional[Tuple[float, float, float]]]]


class GuariStationScene:
    def __init__(self, root_name: str, scene_name: str) -> None:
        self.scene_name = scene_name
        self.nodes: List[Dict[str, Any]] = [{
            "name": root_name,
            "translation": [0.0, 0.0, 0.0],
            "rotation": [0.0, 0.0, 0.0, 1.0],
            "scale": [1.0, 1.0, 1.0],
            "children": [],
        }]
        self.meshes: List[Tuple[str, Dict[str, Any]]] = []
        self._node_to_mesh: Dict[int, int] = {}
        self._name_to_idx: Dict[str, int] = {root_name: 0}
        self._clips: List[Dict[str, Any]] = []

    def add_empty(
        self,
        name: str,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        assert name not in self._name_to_idx, f"Duplicate node {name}"
        idx = len(self.nodes)
        self.nodes.append({
            "name": name,
            "translation": [float(x) for x in translation],
            "rotation": [0.0, 0.0, 0.0, 1.0] if rotation_quat is None else [float(x) for x in rotation_quat],
            "scale": [1.0, 1.0, 1.0],
        })
        self._name_to_idx[name] = idx
        self.nodes[parent].setdefault("children", []).append(idx)
        return idx

    def add_mesh_node(
        self,
        name: str,
        mb: MeshBuilder,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        prim = mb.compile_primitive(mat_index=0)
        m_idx = len(self.meshes)
        self.meshes.append((f"{name}Mesh", prim))
        n_idx = self.add_empty(name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        self._node_to_mesh[n_idx] = m_idx
        return n_idx

    def add_clip(self, clip_name: str, duration: float, n_frames: int, loop: bool, pose_fn: Callable[[float], PoseTrack]) -> None:
        times = np.linspace(0.0, duration, n_frames, dtype=np.float32)
        u_vals = np.linspace(0.0, 1.0, n_frames, dtype=np.float64)
        s0 = pose_fn(0.0)
        trs_t: Dict[str, List[np.ndarray]] = {}
        rot_t: Dict[str, List[np.ndarray]] = {}
        scl_t: Dict[str, List[np.ndarray]] = {}
        for nm, (dt, dq, ds) in s0.items():
            assert nm in self._name_to_idx, f"Animated node {nm} missing"
            if dt is not None:
                trs_t[nm] = []
            if dq is not None:
                rot_t[nm] = []
            if ds is not None:
                scl_t[nm] = []

        for u in u_vals:
            fr = pose_fn(float(u))
            for nm in s0.keys():
                nd = self.nodes[self._name_to_idx[nm]]
                rest_t = np.asarray(nd["translation"], dtype=np.float64)
                rest_q = np.asarray(nd["rotation"], dtype=np.float64)
                rest_s = np.asarray(nd["scale"], dtype=np.float64)
                dt, dq, ds = fr[nm]
                if nm in trs_t and dt is not None:
                    trs_t[nm].append((rest_t + np.asarray(dt, dtype=np.float64)).astype(np.float32))
                if nm in rot_t and dq is not None:
                    qa = _quat_mul(rest_q, dq)
                    if rot_t[nm] and float(np.dot(rot_t[nm][-1], qa)) < 0.0:
                        qa = -qa
                    rot_t[nm].append(qa.astype(np.float32))
                if nm in scl_t and ds is not None:
                    scl_t[nm].append((rest_s * np.asarray(ds, dtype=np.float64)).astype(np.float32))

        self._clips.append({
            "name": clip_name,
            "loop": loop,
            "times": times,
            "trs": {k: np.vstack(v) for k, v in trs_t.items()},
            "rot": {k: np.vstack(v) for k, v in rot_t.items()},
            "scl": {k: np.vstack(v) for k, v in scl_t.items()},
        })

    def _compute_visual_bounds(self) -> Tuple[np.ndarray, np.ndarray]:
        pts: List[np.ndarray] = []

        def _walk(ni: int, pr: np.ndarray, pp: np.ndarray) -> None:
            nd = self.nodes[ni]
            nm = str(nd["name"])
            if nm.endswith("-convcolonly"):
                return
            tr = np.asarray(nd["translation"], dtype=np.float32)
            lr = _rot_from_quat(nd["rotation"])
            wr = pr @ lr
            wp = pp + pr @ tr
            if ni in self._node_to_mesh:
                vp = self.meshes[self._node_to_mesh[ni]][1]["pos"]
                pts.append(vp @ wr.T + wp)
            for ch in nd.get("children", []):
                _walk(int(ch), wr, wp)

        _walk(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
        all_p = np.vstack(pts)
        return all_p.min(axis=0), all_p.max(axis=0)

    def export_glb(self, out_path: Path, atlas_blobs: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, Any]:
        assert [c["name"] for c in self._clips] == ["idle_loop", "work_cycle", "interact_burst"]
        bmin0, _ = self._compute_visual_bounds()
        if abs(float(bmin0[1])) > 1e-6:
            dy = -float(bmin0[1])
            for ch in self.nodes[0].get("children", []):
                cnd = self.nodes[int(ch)]
                if str(cnd["name"]).startswith("Anchor_"):
                    continue
                cnd["translation"][1] = float(cnd["translation"][1]) + dy
                cnm = str(cnd["name"])
                for clip in self._clips:
                    if cnm in clip["trs"]:
                        clip["trs"][cnm][:, 1] += np.float32(dy)

        bmin, bmax = self._compute_visual_bounds()
        assert abs(float(bmin[1])) <= 1e-4, f"{out_path.name} min_y={bmin[1]}"

        bin_chunks: List[bytes] = []
        buffer_views: List[Dict[str, Any]] = []
        accessors: List[Dict[str, Any]] = []
        byte_offset = 0

        def _bv(raw: bytes, target: Optional[int] = None) -> int:
            nonlocal byte_offset
            pad = (4 - (len(raw) % 4)) % 4
            idx = len(buffer_views)
            e: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
            if target is not None:
                e["target"] = target
            buffer_views.append(e)
            bin_chunks.append(raw + (b"\x00" * pad))
            byte_offset += len(raw) + pad
            return idx

        def _acc(arr: np.ndarray, comp: int, atype: str, target: Optional[int], minmax: bool = False) -> int:
            ac = np.ascontiguousarray(arr)
            if np.issubdtype(ac.dtype, np.floating):
                assert np.all(np.isfinite(ac))
            bv = _bv(ac.tobytes(), target=target)
            entry: Dict[str, Any] = {"bufferView": bv, "byteOffset": 0, "componentType": comp, "count": int(len(ac)), "type": atype}
            if minmax:
                fl = ac.reshape(len(ac), -1)
                entry["min"] = [float(fl[:, 0].min())] if fl.shape[1] == 1 else [float(x) for x in fl.min(axis=0)]
                entry["max"] = [float(fl[:, 0].max())] if fl.shape[1] == 1 else [float(x) for x in fl.max(axis=0)]
            idx = len(accessors)
            accessors.append(entry)
            return idx

        img_defs = [
            ("guari_albedo", atlas_blobs[0], "image/jpeg"),
            ("guari_orm", atlas_blobs[1], "image/jpeg"),
            ("guari_normal", atlas_blobs[2], "image/jpeg"),
            ("guari_emissive", atlas_blobs[3], "image/jpeg"),
        ]
        images, textures = [], []
        for nm, blob, mime in img_defs:
            bvi = _bv(blob, None)
            images.append({"name": nm, "bufferView": bvi, "mimeType": mime})
            textures.append({"sampler": 0, "source": len(images) - 1})

        materials = [{
            "name": "mat_guari_pbr",
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": 0},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": 1},
            },
            "normalTexture": {"index": 2, "scale": 1.0},
            "occlusionTexture": {"index": 1, "strength": 0.85},
            "emissiveTexture": {"index": 3},
            "emissiveFactor": [1.5, 1.5, 1.5],
            "doubleSided": True,
        }]

        gltf_meshes: List[Dict[str, Any]] = []
        vis_tris = 0
        for mname, p in self.meshes:
            ap = _acc(p["pos"], 5126, "VEC3", 34962, minmax=True)
            an = _acc(p["nrm"], 5126, "VEC3", 34962)
            at = _acc(p["tan"], 5126, "VEC4", 34962)
            au = _acc(p["uv"], 5126, "VEC2", 34962)
            ai = _acc(p["idx"].astype(np.uint16), 5123, "SCALAR", 34963) if len(p["pos"]) <= 65535 else _acc(p["idx"].astype(np.uint32), 5125, "SCALAR", 34963)
            if not mname.endswith("-convcolonlyMesh"):
                vis_tris += len(p["idx"]) // 3
            gltf_meshes.append({
                "name": mname,
                "primitives": [{
                    "attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au},
                    "indices": ai,
                    "material": 0,
                    "mode": 4,
                }],
            })

        animations: List[Dict[str, Any]] = []
        for clip in self._clips:
            ta = _acc(clip["times"], 5126, "SCALAR", None, minmax=True)
            samplers_a, channels_a = [], []
            for nm, vals in clip["trs"].items():
                va = _acc(vals, 5126, "VEC3", None, minmax=True)
                samplers_a.append({"input": ta, "output": va, "interpolation": "LINEAR"})
                channels_a.append({"sampler": len(samplers_a) - 1, "target": {"node": self._name_to_idx[nm], "path": "translation"}})
            for nm, vals in clip["rot"].items():
                qa = _acc(vals, 5126, "VEC4", None)
                samplers_a.append({"input": ta, "output": qa, "interpolation": "LINEAR"})
                channels_a.append({"sampler": len(samplers_a) - 1, "target": {"node": self._name_to_idx[nm], "path": "rotation"}})
            for nm, vals in clip["scl"].items():
                sa = _acc(vals, 5126, "VEC3", None, minmax=True)
                samplers_a.append({"input": ta, "output": sa, "interpolation": "LINEAR"})
                channels_a.append({"sampler": len(samplers_a) - 1, "target": {"node": self._name_to_idx[nm], "path": "scale"}})
            animations.append({
                "name": clip["name"],
                "samplers": samplers_a,
                "channels": channels_a,
                "extras": {"loop": bool(clip["loop"])},
            })

        out_nodes = []
        for ni, nd in enumerate(self.nodes):
            nc = dict(nd)
            if not nc.get("children"):
                nc.pop("children", None)
            if ni in self._node_to_mesh:
                nc["mesh"] = self._node_to_mesh[ni]
            out_nodes.append(nc)

        gltf = {
            "asset": {"version": "2.0", "generator": "Krator build_guari_stations_and_cargo.py"},
            "scene": 0,
            "scenes": [{"name": self.scene_name, "nodes": [0]}],
            "nodes": out_nodes,
            "meshes": gltf_meshes,
            "materials": materials,
            "textures": textures,
            "images": images,
            "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}],
            "animations": animations,
            "accessors": accessors,
            "bufferViews": buffer_views,
            "buffers": [{"byteLength": byte_offset}],
        }
        _write_glb_binary(out_path, gltf, bin_chunks, byte_offset)
        span = bmax - bmin
        return {
            "path": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
            "tris": vis_tris,
            "size_wdh": (round(float(span[0]), 3), round(float(span[2]), 3), round(float(span[1]), 3)),
            "min_y": round(float(bmin[1]), 6),
            "clips": [a["name"] for a in animations],
            "kb": round(out_path.stat().st_size / 1024.0, 1),
        }


def _write_glb_binary(out_path: Path, gltf_dict: Dict[str, Any], bin_chunks: List[bytes], byte_offset: int) -> None:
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


# ==============================================================================
# 5. BUILD HERO STATION 1: guari_blowpipe_furnace_station.glb
# ==============================================================================

def build_guari_blowpipe_furnace_station(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, Any]:
    """
    Qoripata / Guari articulated huayra blowpipe silver-smelting furnace (~1.80 x 1.80 x 1.45 m, min_y = 0.000).
    """
    sc = GuariStationScene("GuariBlowpipeFurnaceRoot", "GuariBlowpipeFurnaceStation")
    mb = MeshBuilder(GUARI_TILES)

    # 1. Octagonal battered volcanic-tuff & carbonate-ashlar smelter hearth dais (~1.80 x 1.80 m)
    mb.add_lathe("gu_tuff_ashlar", [(0.0, 0.0), (0.86, 0.0), (0.80, 0.18), (0.76, 0.24), (0.0, 0.24)], n_seg=8, smooth=False)
    mb.add_annulus("gu_carbonate_ashlar", 0.42, 0.78, 0.24, 0.30, n_seg=8)
    # 3 Moche owl-warrior & frost-scroll lime-plastered curb panels between the 3 operator stations
    for k in range(3):
        ang = math.radians(60.0 + k * 120.0)
        px, pz = 0.74 * math.sin(ang), 0.74 * math.cos(ang)
        mb.add_box("gu_moche_plaster_relief", (0.52, 0.18, 0.06), center=(px, 0.15, pz), rot=_rot_y(ang))
        # Low drystone smith's kneeling/perch block at each 120-deg operator position
        ang_op = math.radians(k * 120.0)
        sx, sz = 0.76 * math.sin(ang_op), 0.76 * math.cos(ang_op)
        mb.add_frustum_box("gu_carbonate_ashlar", 0.36, 0.28, 0.32, 0.24, 0.22, y0=0.0, cx=sx, cz=sz, rot=_rot_y(ang_op))
        mb.add_box("gu_crimson_wool", (0.30, 0.04, 0.22), center=(sx, 0.24, sz), rot=_rot_y(ang_op))

    # 2. Perforated flaring clay-and-tuff huayra wind-furnace chimney stack (reaching y = 1.45 m)
    mb.add_lathe("gu_huayra_terracotta", [
        (0.46, 0.28), (0.50, 0.50), (0.44, 0.80), (0.39, 1.08), (0.46, 1.28), (0.43, 1.34),
        (0.35, 1.34), (0.32, 1.08), (0.36, 0.76), (0.36, 0.34), (0.0, 0.34)
    ], n_seg=18, smooth=True)
    # Hammered copper & carbonate reinforcing collar bands + 6 Moche stepped owl-crest merlons reaching y = 1.45 m
    mb.add_annulus("gu_copper_tuyere", 0.445, 0.468, 0.76, 0.81, n_seg=18)
    for m_i in range(6):
        ma = m_i * TAU / 6.0
        mx, mz = 0.39 * math.sin(ma), 0.39 * math.cos(ma)
        mb.add_frustum_box("gu_huayra_terracotta", 0.14, 0.09, 0.09, 0.07, 0.11, y0=1.34, cx=mx, cz=mz, rot=_rot_y(ma))

    # 3. Side stone rack with spare cane blowpipe, ore basket & cooled sheet-silver "Apu's sweat" ingots
    mb.add_box("gu_tuff_ashlar", (0.28, 0.34, 0.22), center=(-0.56, 0.44, 0.32), rot=_rot_y(0.5))
    for si in range(3):
        mb.add_cylinder("gu_sheet_silver", 0.055, 0.048, 0.028, n_seg=12, center=(-0.58 + si * 0.06, 0.625 + (si % 2) * 0.025, 0.30 + si * 0.03))
    mb.add_cylinder("gu_turquoise_inlay", 0.035, 0.024, 0.04, n_seg=8, center=(0.54, 0.32, -0.34))
    mb.add_lathe("gu_ichu_straw", [(0.13, 0.28), (0.17, 0.38), (0.16, 0.50), (0.13, 0.50), (0.11, 0.34), (0.0, 0.34)], n_seg=12, offset=(0.52, 0.0, 0.36))
    for oi in range(4):
        oa = oi * 1.5
        mb.add_cylinder("gu_sheet_silver", 0.045, 0.030, 0.055, n_seg=7, smooth=False, center=(0.52 + 0.05 * math.cos(oa), 0.48, 0.36 + 0.05 * math.sin(oa)))

    base_idx = sc.add_mesh_node("HuayraSmelterBase", mb, parent=0)

    # Convex colliders under stationary base (also UV+tangent mapped so 100% of glTF primitives carry PBR textures!)
    mb_c1 = MeshBuilder(GUARI_TILES)
    mb_c1.add_cylinder("gu_tuff_ashlar", 0.86, 0.82, 0.30, n_seg=12, center=(0.0, 0.15, 0.0), smooth=False)
    sc.add_mesh_node("HearthCollider-convcolonly", mb_c1, parent=base_idx)
    mb_c2 = MeshBuilder(GUARI_TILES)
    mb_c2.add_cylinder("gu_huayra_terracotta", 0.48, 0.45, 1.15, n_seg=12, center=(0.0, 0.86, 0.0), smooth=False)
    sc.add_mesh_node("ChimneyCollider-convcolonly", mb_c2, parent=base_idx)

    # Animated Node 1: Node_EmberBed (pulsing charcoal & ember bed inside grate + real-time light socket)
    n_ember = sc.add_empty("Node_EmberBed", parent=0, translation=(0.0, 0.56, 0.0))
    mb_emb = MeshBuilder(GUARI_TILES)
    mb_emb.add_lathe("gu_ember_glow", [(0.0, -0.06), (0.34, -0.06), (0.35, 0.06), (0.24, 0.14), (0.0, 0.18)], n_seg=16)
    for gd in range(6):
        ga = gd * TAU / 6.0
        mb_emb.add_box("gu_ember_glow", (0.09, 0.12, 0.06), center=(0.43 * math.sin(ga), 0.04, 0.43 * math.cos(ga)), rot=_rot_y(ga))
    sc.add_mesh_node("EmberBedGeom", mb_emb, parent=n_ember)
    sc.add_empty("Socket_EmberGlow", parent=n_ember, translation=(0.0, 0.24, 0.0))

    # Animated Node 2: Node_CrucibleGlow (white-kaolin crucible brimming with molten silver & slag at top)
    n_cruc = sc.add_empty("Node_CrucibleGlow", parent=0, translation=(0.0, 1.12, 0.0))
    mb_cr = MeshBuilder(GUARI_TILES)
    mb_cr.add_lathe("gu_kaolin_royal", [(0.0, -0.10), (0.16, -0.08), (0.22, 0.06), (0.20, 0.16), (0.17, 0.16), (0.15, 0.04), (0.0, 0.04)], n_seg=16)
    mb_cr.add_lathe("gu_ember_glow", [(0.0, 0.08), (0.165, 0.08), (0.175, 0.14), (0.09, 0.21), (0.0, 0.25)], n_seg=14)
    mb_cr.add_annulus("gu_sheet_silver", 0.04, 0.13, 0.135, 0.155, n_seg=14)
    sc.add_mesh_node("CrucibleGlowGeom", mb_cr, parent=n_cruc)
    sc.add_empty("Socket_CrucibleGlow", parent=n_cruc, translation=(0.0, 0.22, 0.0))

    # Animated Nodes 3..5: Node_TuyereShutter_0..2 (hinged draft tuyere shutters & copper-tipped cane blowpipes at 120 deg)
    shutter_names = []
    for k in range(3):
        ang = math.radians(k * 120.0)
        hx, hz = 0.46 * math.sin(ang), 0.46 * math.cos(ang)
        sname = f"Node_TuyereShutter_{k}"
        shutter_names.append(sname)
        ns = sc.add_empty(sname, parent=0, translation=(hx, 0.88, hz), rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), ang))
        mb_sh = MeshBuilder(GUARI_TILES)
        # Hinge bar at local (0,0,0), shutter flap hanging down, and angled cane blowpipe w/ copper tuyere nozzle
        mb_sh.add_cylinder("gu_copper_tuyere", 0.018, 0.018, 0.18, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))
        mb_sh.add_box("gu_huayra_terracotta", (0.15, 0.18, 0.032), center=(0.0, -0.09, 0.018))
        mb_sh.add_box("gu_copper_tuyere", (0.11, 0.12, 0.038), center=(0.0, -0.09, 0.022))
        # Copper tuyere cone + cane pucuna blowpipe extending outward toward operator
        mb_sh.add_tube("gu_copper_tuyere", (0.0, -0.10, -0.04), (0.0, -0.04, 0.16), 0.030, 0.022, n_seg=10)
        mb_sh.add_tube("gu_cane_bamboo", (0.0, -0.04, 0.15), (0.0, 0.12, 0.44), 0.018, 0.016, n_seg=8)
        mb_sh.add_annulus("gu_hemp_cordage", 0.017, 0.024, -0.01, 0.02, n_seg=8, offset=(0.0, 0.04, 0.29))
        sc.add_mesh_node(f"TuyereShutterGeom_{k}", mb_sh, parent=ns)

    # Operator Anchors (3 smiths spaced at 120 deg facing inward toward (0,0,0)) + Anchor_Player
    for k in range(3):
        ang = math.radians(k * 120.0)
        ox, oz = 0.88 * math.sin(ang), 0.88 * math.cos(ang)
        inward_yaw = ang + math.pi
        sc.add_empty(f"Anchor_Operator_{k}", parent=0, translation=(ox, 0.0, oz), rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), inward_yaw))
    sc.add_empty("Anchor_Player", parent=0, translation=(0.0, 0.0, 1.12), rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), math.pi))

    # 3 Embedded glTF Animations: idle_loop, work_cycle, interact_burst
    def pose_idle(u: float) -> PoseTrack:
        ph = TAU * u
        emb_s = 1.0 + 0.035 * math.sin(ph)
        out: PoseTrack = {
            "Node_EmberBed": ((0.0, 0.008 * math.sin(ph), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), 0.04 * math.sin(ph)), (emb_s, 1.0 + 0.06 * math.sin(ph), emb_s)),
            "Node_CrucibleGlow": ((0.0, 0.006 * math.sin(ph + 1.1), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), -0.03 * math.sin(ph)), (1.0, 1.0 + 0.04 * math.sin(ph + 0.7), 1.0)),
        }
        for k, sn in enumerate(shutter_names):
            flap = -0.10 - 0.06 * (0.5 - 0.5 * math.cos(ph + k * TAU / 3.0))
            out[sn] = (None, _quat_from_axis_angle((1.0, 0.0, 0.0), flap), None)
        return out

    def pose_work(u: float) -> PoseTrack:
        ph = TAU * u
        blast = 0.5 - 0.5 * math.cos(2.0 * ph)
        out: PoseTrack = {
            "Node_EmberBed": ((0.0, 0.032 * blast, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), 0.14 * math.sin(ph)), (1.0 + 0.07 * blast, 1.0 + 0.18 * blast, 1.0 + 0.07 * blast)),
            "Node_CrucibleGlow": ((0.0, 0.025 * blast, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), 0.18 * math.sin(ph)), (1.0 + 0.05 * blast, 1.0 + 0.16 * blast, 1.0 + 0.05 * blast)),
        }
        for k, sn in enumerate(shutter_names):
            breath = max(0.0, math.sin(ph + k * TAU / 3.0))
            out[sn] = ((0.0, 0.008 * breath, -0.018 * breath), _quat_from_axis_angle((1.0, 0.0, 0.0), -0.16 - 0.34 * breath), None)
        return out

    def pose_burst(u: float) -> PoseTrack:
        env = math.sin(math.pi * u) ** 1.4
        ripple = math.sin(TAU * 3.0 * u) * env
        out: PoseTrack = {
            "Node_EmberBed": ((0.0, 0.055 * env, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), 0.28 * ripple), (1.0 + 0.10 * env, 1.0 + 0.28 * env, 1.0 + 0.10 * env)),
            "Node_CrucibleGlow": ((0.0, 0.048 * env, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), -0.22 * ripple), (1.0 + 0.08 * env, 1.0 + 0.26 * env, 1.0 + 0.08 * env)),
        }
        for k, sn in enumerate(shutter_names):
            out[sn] = ((0.0, 0.012 * env, -0.024 * env), _quat_from_axis_angle((1.0, 0.0, 0.0), -0.52 * env + 0.08 * ripple), None)
        return out

    sc.add_clip("idle_loop", 4.0, 25, True, pose_idle)
    sc.add_clip("work_cycle", 2.8, 25, True, pose_work)
    sc.add_clip("interact_burst", 2.0, 21, False, pose_burst)

    return sc.export_glb(OUT_GUARI_DIR / "guari_blowpipe_furnace_station.glb", atlas)


# ==============================================================================
# 6. BUILD HERO STATION 2: guari_backstrap_loom_station.glb
# ==============================================================================

def build_guari_backstrap_loom_station(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, Any]:
    """
    Post-anchored diagonal Moche/Guari backstrap loom (~1.10 x 1.90 x 1.35 m, min_y = 0.000).
    """
    sc = GuariStationScene("GuariBackstrapLoomRoot", "GuariBackstrapLoomStation")
    mb = MeshBuilder(GUARI_TILES)

    # 1. Rear battered ashlar & Moche owl-warrior lime-plastered anchor plinth + carved ragbark post (h = 1.35 m)
    mb.add_frustum_box("gu_tuff_ashlar", 0.56, 0.48, 0.48, 0.42, 0.28, y0=0.0, cx=0.0, cz=-0.71)
    mb.add_box("gu_moche_plaster_relief", (0.44, 0.20, 0.04), center=(0.0, 0.14, -0.46))
    mb.add_cylinder("gu_ragbark_timber", 0.068, 0.056, 1.24, n_seg=14, center=(0.0, 0.66, -0.74))
    # Carved Moche owl-head finial & sheet-silver collar at top of loom post (reaching y = 1.35 m)
    mb.add_annulus("gu_sheet_silver", 0.055, 0.072, 1.16, 1.22, n_seg=14, offset=(0.0, 0.0, -0.74))
    mb.add_frustum_box("gu_ragbark_timber", 0.14, 0.13, 0.11, 0.10, 0.11, y0=1.24, cx=0.0, cz=-0.74)
    mb.add_box("gu_turquoise_inlay", (0.145, 0.03, 0.03), center=(0.0, 1.30, -0.68))

    # 2. Weaver's floor ichu-thatch mat & crimson llama-wool seat cushion at +Z (z = +0.58..+0.95)
    mb.add_box("gu_ichu_straw", (1.08, 0.035, 0.88), center=(0.0, 0.0175, 0.51))
    mb.add_frustum_box("gu_crimson_wool", 0.56, 0.44, 0.50, 0.38, 0.085, y0=0.035, cx=0.0, cz=0.66)

    # 3. Diagonal loom geometry: top warp beam at (0, 1.04, -0.50) lashed to post -> lower cloth beam at (0, 0.34, +0.46)
    p_top = np.array([0.0, 1.04, -0.50], dtype=np.float32)
    p_bot = np.array([0.0, 0.34, +0.46], dtype=np.float32)
    warp_vec = p_bot - p_top
    warp_len = float(np.linalg.norm(warp_vec))
    warp_pitch = math.atan2(float(p_top[1] - p_bot[1]), float(p_bot[2] - p_top[2]))  # ~36.1 deg
    warp_rot = _rot_x(warp_pitch)

    # Braided hemp Y-rope lashing from post (0, 1.20, -0.74) to ends of upper warp beam
    for sx in (-0.36, 0.36):
        mb.add_tube("gu_hemp_cordage", (0.0, 1.20, -0.74), (sx, float(p_top[1]), float(p_top[2])), 0.012, 0.012, n_seg=8)
    mb.add_cylinder("gu_ragbark_timber", 0.026, 0.026, 0.86, n_seg=12, axis="x", center=p_top)
    mb.add_cylinder("gu_ragbark_timber", 0.026, 0.026, 0.86, n_seg=12, axis="x", center=p_bot)
    mb.add_cylinder("gu_cane_bamboo", 0.016, 0.016, 0.82, n_seg=10, axis="x", center=p_bot + np.array([0.0, 0.035, -0.045], np.float32))

    # Diagonal crimson-and-cream Moche frost-scroll warp & cloth sheet
    warp_mid = 0.5 * (p_top + p_bot)
    mb.add_box("gu_loom_warp_textile", (0.72, 0.014, warp_len), center=warp_mid, rot=warp_rot)
    # Upper & lower warp selvedge cords for 3D depth
    for sx in (-0.365, 0.365):
        mb.add_tube("gu_crimson_wool", (sx, float(p_top[1]), float(p_top[2])), (sx, float(p_bot[1]), float(p_bot[2])), 0.010, 0.010, n_seg=6)

    # Cuir-bouilli leather backstrap harness (mecapal) looping behind the weaver's waist at +Z
    strap_pts = [(-0.40, 0.34, 0.46), (-0.34, 0.28, 0.72), (-0.18, 0.26, 0.88), (0.0, 0.26, 0.92), (0.18, 0.26, 0.88), (0.34, 0.28, 0.72), (0.40, 0.34, 0.46)]
    mb.add_polyline_tube("gu_leather_bone", strap_pts, 0.016, n_seg=8)
    mb.add_box("gu_leather_bone", (0.38, 0.09, 0.022), center=(0.0, 0.26, 0.91))

    # Side basket of spun crimson, cream & turquoise yarn cones + dye bowl + bone wich'una pick
    mb.add_lathe("gu_ichu_straw", [(0.13, 0.0), (0.18, 0.10), (0.17, 0.22), (0.14, 0.22), (0.12, 0.06), (0.0, 0.06)], n_seg=12, offset=(-0.36, 0.0, 0.02))
    for ci, ttile in enumerate(["gu_crimson_wool", "gu_kaolin_royal", "gu_turquoise_inlay"]):
        ca = ci * TAU / 3.0 + 0.3
        mb.add_cylinder(ttile, 0.048, 0.012, 0.16, n_seg=10, center=(-0.36 + 0.06 * math.cos(ca), 0.18, 0.02 + 0.06 * math.sin(ca)))
    mb.add_tube("gu_leather_bone", (0.36, 0.045, 0.34), (0.46, 0.055, 0.48), 0.012, 0.004, n_seg=8)

    base_idx = sc.add_mesh_node("BackstrapLoomBase", mb, parent=0)

    # Stationary convex colliders
    mb_c1 = MeshBuilder(GUARI_TILES)
    mb_c1.add_box("gu_tuff_ashlar", (0.56, 1.34, 0.48), center=(0.0, 0.67, -0.71))
    sc.add_mesh_node("LoomPostCollider-convcolonly", mb_c1, parent=base_idx)
    mb_c2 = MeshBuilder(GUARI_TILES)
    mb_c2.add_box("gu_ragbark_timber", (0.86, 0.96, 1.25), center=(0.0, 0.48, 0.02))
    sc.add_mesh_node("LoomWarpCollider-convcolonly", mb_c2, parent=base_idx)

    # Normal & tangent unit vectors of the diagonal warp plane
    u_along = warp_vec / warp_len  # downward toward weaver (+Z, -Y)
    u_perp = np.array([0.0, math.cos(warp_pitch), math.sin(warp_pitch)], dtype=np.float32)  # perpendicular up-front from warp

    def _pt_on_warp(frac: float, lift: float) -> Tuple[float, float, float]:
        p = p_top + frac * warp_vec + lift * u_perp
        return (float(p[0]), float(p[1]), float(p[2]))

    q_warp = _quat_from_axis_angle((1.0, 0.0, 0.0), warp_pitch)

    # Animated Node 1: Node_HeddleRod (suspended wooden rod + string heddle loops at frac = 0.48)
    n_heddle = sc.add_empty("Node_HeddleRod", parent=0, translation=_pt_on_warp(0.48, 0.055), rotation_quat=q_warp)
    mb_hd = MeshBuilder(GUARI_TILES)
    mb_hd.add_cylinder("gu_ragbark_timber", 0.018, 0.018, 0.84, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    for hi in range(-7, 8):
        hx = hi * 0.046
        mb_hd.add_box("gu_hemp_cordage", (0.008, 0.055, 0.010), center=(hx, -0.028, 0.0))
    sc.add_mesh_node("HeddleRodGeom", mb_hd, parent=n_heddle)

    # Animated Node 2: Node_ShedStick (thick bamboo shed roll bar at frac = 0.30)
    n_shed = sc.add_empty("Node_ShedStick", parent=0, translation=_pt_on_warp(0.30, 0.028), rotation_quat=q_warp)
    mb_sd = MeshBuilder(GUARI_TILES)
    mb_sd.add_cylinder("gu_cane_bamboo", 0.030, 0.030, 0.84, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    for sx in (-0.38, 0.38):
        mb_sd.add_annulus("gu_crimson_wool", 0.029, 0.034, -0.02, 0.02, n_seg=10, offset=(sx, 0.0, 0.0))
    sc.add_mesh_node("ShedStickGeom", mb_sd, parent=n_shed)

    # Animated Node 3: Node_BattenSword (polished hardwood kallwa weaving sword + bobbin shuttle at frac = 0.66)
    n_sword = sc.add_empty("Node_BattenSword", parent=0, translation=_pt_on_warp(0.66, 0.022), rotation_quat=q_warp)
    mb_sw = MeshBuilder(GUARI_TILES)
    mb_sw.add_box("gu_ragbark_timber", (0.90, 0.012, 0.068), center=(0.0, 0.0, 0.0))
    for sx in (-1.0, 1.0):
        mb_sw.add_frustum_box("gu_ragbark_timber", 0.012, 0.064, 0.008, 0.020, 0.09, y0=0.0, cx=0.0, cz=0.0, rot=_rot_z(-sx * 0.5 * math.pi))
        mb_sw.add_cylinder("gu_ragbark_timber", 0.010, 0.006, 0.08, n_seg=8, axis="x", center=(sx * 0.49, 0.0, 0.0))
    sc.add_mesh_node("BattenSwordGeom", mb_sw, parent=n_sword)

    # Operator & Player Anchors
    sc.add_empty("Anchor_Operator_0", parent=0, translation=(0.0, 0.0, 0.66), rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), math.pi))
    sc.add_empty("Anchor_Player", parent=0, translation=(0.62, 0.0, 0.16), rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), -0.5 * math.pi))

    def _world_delta(along_d: float, perp_d: float, slide_x: float = 0.0) -> Tuple[float, float, float]:
        v = along_d * u_along + perp_d * u_perp + np.array([slide_x, 0.0, 0.0], dtype=np.float32)
        return (float(v[0]), float(v[1]), float(v[2]))

    def pose_idle(u: float) -> PoseTrack:
        ph = TAU * u
        breeze = 0.008 * math.sin(ph)
        return {
            "Node_HeddleRod": (_world_delta(0.0, breeze), _quat_from_axis_angle((0.0, 0.0, 1.0), 0.015 * math.sin(ph)), None),
            "Node_ShedStick": (_world_delta(0.006 * math.sin(ph + 1.0), 0.0), _quat_from_axis_angle((1.0, 0.0, 0.0), 0.08 * math.sin(ph)), None),
            "Node_BattenSword": (_world_delta(0.0, 0.004 * math.cos(ph), 0.012 * math.sin(ph)), _quat_from_axis_angle((1.0, 0.0, 0.0), 0.04 * math.sin(ph)), None),
        }

    def pose_work(u: float) -> PoseTrack:
        ph = TAU * u
        # 1st half: lift heddle rod & slide batten sword in + beat down; 2nd half: roll shed stick down & beat again
        heddle_lift = 0.055 * max(0.0, math.sin(ph))
        shed_slide = 0.09 * max(0.0, -math.sin(ph))
        beat_down = 0.11 * (0.5 - 0.5 * math.cos(2.0 * ph))
        sword_edge = 0.85 * max(0.0, math.sin(2.0 * ph))
        sword_x = 0.07 * math.sin(ph)
        return {
            "Node_HeddleRod": (_world_delta(0.0, heddle_lift), _quat_from_axis_angle((0.0, 0.0, 1.0), 0.03 * math.sin(ph)), None),
            "Node_ShedStick": (_world_delta(shed_slide, 0.012 * max(0.0, -math.sin(ph))), _quat_from_axis_angle((1.0, 0.0, 0.0), -1.4 * shed_slide / 0.09), None),
            "Node_BattenSword": (_world_delta(beat_down, 0.018 * math.sin(2.0 * ph), sword_x), _quat_from_axis_angle((1.0, 0.0, 0.0), sword_edge), None),
        }

    def pose_burst(u: float) -> PoseTrack:
        env = math.sin(math.pi * u)
        beat = math.sin(TAU * 2.0 * u) * env
        return {
            "Node_HeddleRod": (_world_delta(0.0, 0.068 * env), _quat_from_axis_angle((0.0, 0.0, 1.0), 0.04 * beat), None),
            "Node_ShedStick": (_world_delta(0.08 * env, 0.015 * env), _quat_from_axis_angle((1.0, 0.0, 0.0), -1.2 * env), None),
            "Node_BattenSword": (_world_delta(0.13 * abs(beat), 0.022 * env, 0.10 * beat), _quat_from_axis_angle((1.0, 0.0, 0.0), 1.10 * env), None),
        }

    sc.add_clip("idle_loop", 4.2, 25, True, pose_idle)
    sc.add_clip("work_cycle", 3.0, 29, True, pose_work)
    sc.add_clip("interact_burst", 2.1, 23, False, pose_burst)

    return sc.export_glb(OUT_GUARI_DIR / "guari_backstrap_loom_station.glb", atlas)


# ==============================================================================
# 7. TRADE CARGO PACKING & EXPORT (stone_honey_jar_crate.glb & sulfur_block_stack.glb)
# ==============================================================================

def _pack_cargo_atlas(tile_names: List[str], tile_bank: Dict[str, Tuple[np.ndarray, np.ndarray, np.ndarray]]) -> Tuple[bytes, bytes, bytes, Dict[str, Tuple[int, int]], Tuple[int, int]]:
    k = len(tile_names)
    cols = max(1, int(math.ceil(math.sqrt(k))))
    rows = max(1, int(math.ceil(k / float(cols))))
    w_px, h_px = cols * TILE_CELL, rows * TILE_CELL
    alb = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm = np.zeros((h_px, w_px, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.75
    nrm = np.dstack([np.full((h_px, w_px), 0.5, np.float32), np.full((h_px, w_px), 0.5, np.float32), np.ones((h_px, w_px), np.float32)])
    tmap: Dict[str, Tuple[int, int]] = {}
    ix = (np.arange(TILE_CELL) - TILE_GUTTER) % TILE_CORE
    iy = (np.arange(TILE_CELL) - TILE_GUTTER) % TILE_CORE
    for idx_t, tname in enumerate(tile_names):
        cx, cy = idx_t % cols, idx_t // cols
        x0, y0 = cx * TILE_CELL, cy * TILE_CELL
        ta, to, tn = tile_bank[tname]
        alb[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = ta[np.ix_(iy, ix)]
        orm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = to[np.ix_(iy, ix)]
        nrm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = tn[np.ix_(iy, ix)]
        tmap[tname] = (cx, cy)

    assert float(orm[..., 2].max()) == 0.0
    b_alb, b_orm, b_nrm = io.BytesIO(), io.BytesIO(), io.BytesIO()
    Image.fromarray(np.clip(alb * 255.0 + 0.5, 0, 255).astype(np.uint8), "RGB").save(b_alb, format="JPEG", quality=92, optimize=True)
    Image.fromarray(np.clip(orm * 255.0 + 0.5, 0, 255).astype(np.uint8), "RGB").save(b_orm, format="PNG", optimize=True)
    Image.fromarray(np.clip(nrm * 255.0 + 0.5, 0, 255).astype(np.uint8), "RGB").save(b_nrm, format="PNG", optimize=True)
    return b_alb.getvalue(), b_orm.getvalue(), b_nrm.getvalue(), tmap, (w_px, h_px)


def _export_cargo_prop_glb(
    out_path: Path,
    prop_name: str,
    target_wdh: Tuple[float, float, float],
    prim: Dict[str, Any],
    sockets: List[Tuple[str, Tuple[float, float, float], Tuple[float, float, float], Tuple[float, float, float]]],
    tex_blobs: Tuple[bytes, bytes, bytes],
) -> Dict[str, Any]:
    # Normalize exact [W, D, H] envelope with min_y = 0.00000 and center_xz = (0, 0)
    pos = prim["pos"].copy()
    nrm = prim["nrm"].copy()
    bmin = pos.min(axis=0)
    bmax = pos.max(axis=0)
    span0 = np.maximum(bmax - bmin, 1e-5)
    tw, td, th = target_wdh
    scale = np.array([tw / span0[0], th / span0[1], td / span0[2]], dtype=np.float32)
    origin_shift = np.array([0.5 * (bmin[0] + bmax[0]), bmin[1], 0.5 * (bmin[2] + bmax[2])], dtype=np.float32)

    pos = (pos - origin_shift) * scale
    pos[:, 1] -= float(pos[:, 1].min())  # exact min_y = 0.00000
    nrm = nrm / np.maximum(scale, 1e-5)
    nrm /= np.maximum(np.linalg.norm(nrm, axis=-1, keepdims=True), 1e-8)
    tan = _compute_lengyel_tangents(pos, nrm, prim["uv"], prim["idx"])

    bin_chunks: List[bytes] = []
    buffer_views: List[Dict[str, Any]] = []
    accessors: List[Dict[str, Any]] = []
    byte_offset = 0

    def _bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        idx = len(buffer_views)
        e: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
        if target is not None:
            e["target"] = target
        buffer_views.append(e)
        bin_chunks.append(raw + (b"\x00" * pad))
        byte_offset += len(raw) + pad
        return idx

    def _acc(arr: np.ndarray, comp: int, atype: str, target: Optional[int], minmax: bool = False) -> int:
        ac = np.ascontiguousarray(arr)
        bv = _bv(ac.tobytes(), target=target)
        entry: Dict[str, Any] = {"bufferView": bv, "byteOffset": 0, "componentType": comp, "count": int(len(ac)), "type": atype}
        if minmax:
            entry["min"] = [float(x) for x in ac.min(axis=0)]
            entry["max"] = [float(x) for x in ac.max(axis=0)]
        idx = len(accessors)
        accessors.append(entry)
        return idx

    images = [
        {"name": f"{prop_name}_albedo", "bufferView": _bv(tex_blobs[0], None), "mimeType": "image/jpeg"},
        {"name": f"{prop_name}_orm", "bufferView": _bv(tex_blobs[1], None), "mimeType": "image/png"},
        {"name": f"{prop_name}_normal", "bufferView": _bv(tex_blobs[2], None), "mimeType": "image/png"},
    ]
    textures = [{"sampler": 0, "source": 0}, {"sampler": 0, "source": 1}, {"sampler": 0, "source": 2}]
    materials = [{
        "name": "mat_dielectric",
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": 0},
            "metallicFactor": 0.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": 1},
        },
        "normalTexture": {"index": 2, "scale": 1.0},
        "occlusionTexture": {"index": 1, "strength": 0.85},
        "doubleSided": False,
    }]

    ap = _acc(pos, 5126, "VEC3", 34962, minmax=True)
    an = _acc(nrm, 5126, "VEC3", 34962)
    at = _acc(tan, 5126, "VEC4", 34962)
    au = _acc(prim["uv"], 5126, "VEC2", 34962)
    ai = _acc(prim["idx"].astype(np.uint16), 5123, "SCALAR", 34963)

    nodes: List[Dict[str, Any]] = [
        {"name": prop_name, "mesh": 0, "translation": [0.0, 0.0, 0.0], "children": list(range(1, 1 + len(sockets)))}
    ]
    for s_name, s_pos, s_nrm, s_up in sockets:
        nodes.append({
            "name": s_name,
            "translation": [round(float(s_pos[0]), 5), round(float(s_pos[1]), 5), round(float(s_pos[2]), 5)],
            "rotation": _socket_quat_from_normal(s_nrm, s_up),
        })

    gltf = {
        "asset": {"version": "2.0", "generator": "Krator build_guari_stations_and_cargo.py"},
        "scene": 0,
        "scenes": [{"name": prop_name, "nodes": [0]}],
        "nodes": nodes,
        "meshes": [{"name": f"{prop_name}Mesh", "primitives": [{"attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au}, "indices": ai, "material": 0, "mode": 4}]}],
        "materials": materials,
        "textures": textures,
        "images": images,
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}],
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": byte_offset}],
    }
    _write_glb_binary(out_path, gltf, bin_chunks, byte_offset)
    fmin, fmax = pos.min(axis=0), pos.max(axis=0)
    tris = len(prim["idx"]) // 3
    return {
        "path": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
        "tris": tris,
        "size_wdh": (round(float(fmax[0] - fmin[0]), 4), round(float(fmax[2] - fmin[2]), 4), round(float(fmax[1] - fmin[1]), 4)),
        "min_y": round(float(fmin[1]), 6),
        "sockets": [s[0] for s in sockets],
        "kb": round(out_path.stat().st_size / 1024.0, 1),
    }


def build_stone_honey_jar_crate(tile_bank: Dict[str, Tuple[np.ndarray, np.ndarray, np.ndarray]]) -> Dict[str, Any]:
    """
    stone_honey_jar_crate.glb: 0.50 x 0.44 x 0.38 m, min_y = 0.00000, 300..750 tris.
    Slatted highland ragbark & rope carrier holding 4 wax-sealed carved-stone stirrup-spout tower-honey jars in ichu straw.
    """
    used = ["ragbark_crate", "hemp_rope", "ichu_straw", "carved_stone_jar", "honey_beeswax", "crimson_tie"]
    ab, ob, nb, tmap, wh = _pack_cargo_atlas(used, tile_bank)
    mb = MeshBuilder(tmap, wh)

    # Slatted highland ragbark timber carrier (0.50 x 0.44, frame height 0.25 m, jars rising to 0.38 m)
    for sx in (-0.23, 0.23):
        for sz in (-0.20, 0.20):
            mb.add_box("ragbark_crate", (0.04, 0.25, 0.04), center=(sx, 0.125, sz))
    # Bottom floor slats
    for sz in (-0.15, 0.0, 0.15):
        mb.add_box("ragbark_crate", (0.48, 0.022, 0.08), center=(0.0, 0.011, sz))
    # Lower & upper perimeter slats + interior cross-divider
    for ry in (0.075, 0.215):
        for sz in (-0.205, 0.205):
            mb.add_box("ragbark_crate", (0.50, 0.042, 0.022), center=(0.0, ry, sz))
        for sx in (-0.235, 0.235):
            mb.add_box("ragbark_crate", (0.022, 0.042, 0.44), center=(sx, ry, 0.0))
    mb.add_box("ragbark_crate", (0.46, 0.15, 0.018), center=(0.0, 0.12, 0.0), omit_bottom=True)
    mb.add_box("ragbark_crate", (0.018, 0.15, 0.40), center=(0.0, 0.12, 0.0), omit_bottom=True)

    # Nestled golden ichu bunchgrass straw cushion inside compartments
    mb.add_frustum_box("ichu_straw", 0.44, 0.38, 0.45, 0.39, 0.09, y0=0.022, cx=0.0, cz=0.0)

    # Braided hemp rope carrying handles on -X and +X ends
    for sx in (-0.246, 0.246):
        s = 1.0 if sx > 0 else -1.0
        mb.add_polyline_tube("hemp_rope", [(sx, 0.20, -0.09), (sx + s * 0.022, 0.16, 0.0), (sx, 0.20, 0.09)], 0.012, n_seg=4, caps=False)

    # 4 Carved-stone stirrup-spout tower-honey jars sealed with golden beeswax & crimson tie
    for jx in (-0.115, 0.115):
        for jz in (-0.098, 0.098):
            # Lathe stone jar body (n_seg=6 for crisp ~620-tri cart cargo budget)
            mb.add_lathe("carved_stone_jar", [
                (0.055, 0.06), (0.088, 0.13), (0.084, 0.22), (0.048, 0.265), (0.0, 0.27)
            ], n_seg=6, smooth=True, offset=(jx, 0.0, jz))
            # Carved stirrup arch + central spout
            mb.add_tube("carved_stone_jar", (jx - 0.048, 0.245, jz), (jx - 0.018, 0.325, jz), 0.012, 0.011, n_seg=4, caps=False)
            mb.add_tube("carved_stone_jar", (jx + 0.048, 0.245, jz), (jx + 0.018, 0.325, jz), 0.012, 0.011, n_seg=4, caps=False)
            mb.add_tube("carved_stone_jar", (jx - 0.022, 0.322, jz), (jx + 0.022, 0.322, jz), 0.012, 0.012, n_seg=4, caps=False)
            mb.add_cylinder("crimson_tie", 0.020, 0.019, 0.028, n_seg=5, center=(jx, 0.340, jz), cap_bot=False, cap_top=False)
            # Thick golden tower-honey beeswax cap reaching y = 0.38 m
            mb.add_lathe("honey_beeswax", [(0.024, 0.348), (0.025, 0.366), (0.0, 0.380)], n_seg=5, smooth=True, offset=(jx, 0.0, jz))

    prim = mb.compile_primitive(0)
    assert 300 <= len(prim["idx"]) // 3 <= 750, f"Honey crate tris={len(prim['idx'])//3} out of [300, 750]!"

    sockets = [
        ("Socket_Emblem", (0.0, 0.19, 0.2185), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0)),
        ("Socket_Seal", (0.115, 0.3785, 0.098), (0.0, 1.0, 0.0), (0.0, 0.0, -1.0)),
        ("Socket_Flourish", (0.245, 0.215, 0.215), (0.7071, 0.0, 0.7071), (0.0, 1.0, 0.0)),
        ("Socket_Emblem_Front", (0.0, 0.19, 0.2185), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0)),
        ("Socket_Seal_Top", (0.115, 0.3785, 0.098), (0.0, 1.0, 0.0), (0.0, 0.0, -1.0)),
        ("Socket_Flourish_Tie", (0.245, 0.215, 0.215), (0.7071, 0.0, 0.7071), (0.0, 1.0, 0.0)),
    ]
    return _export_cargo_prop_glb(
        OUT_TRADE_DIR / "stone_honey_jar_crate.glb",
        "StoneHoneyJarCrate",
        (0.50, 0.44, 0.38),
        prim,
        sockets,
        (ab, ob, nb),
    )


def build_sulfur_block_stack(tile_bank: Dict[str, Tuple[np.ndarray, np.ndarray, np.ndarray]]) -> Dict[str, Any]:
    """
    sulfur_block_stack.glb: 0.48 x 0.44 x 0.34 m, min_y = 0.00000, 300..700 tris.
    Cord-lashed highland timber pallet/cradle of rough crystalline volcanic yellow Lesser-Throne sulfur blocks.
    """
    used = ["ragbark_crate", "hemp_rope", "ichu_straw", "volcanic_sulfur", "crimson_tie"]
    ab, ob, nb, tmap, wh = _pack_cargo_atlas(used, tile_bank)
    mb = MeshBuilder(tmap, wh)

    # Ragbark timber skids, slatted deck & 4 corner cradle stakes
    for sx in (-0.18, 0.18):
        mb.add_box("ragbark_crate", (0.045, 0.032, 0.42), center=(sx, 0.016, 0.0))
    for sz in (-0.16, -0.053, 0.053, 0.16):
        mb.add_box("ragbark_crate", (0.46, 0.020, 0.068), center=(0.0, 0.042, sz))
    for sx in (-0.22, 0.22):
        for sz in (-0.195, 0.195):
            mb.add_cylinder("ragbark_crate", 0.018, 0.015, 0.26, n_seg=6, smooth=False, center=(sx, 0.16, sz))
    # Thin ichu straw cushion pad under brittle sulfur blocks
    mb.add_box("ichu_straw", (0.42, 0.018, 0.36), center=(0.0, 0.060, 0.0), omit_bottom=True)

    # Lower course: 4 rough faceted volcanic yellow Lesser-Throne sulfur blocks
    lower_blocks = [
        (-0.10, -0.085, 0.20, 0.16, 0.115, 0.06),
        (+0.105, -0.080, 0.19, 0.165, 0.120, -0.08),
        (-0.095, +0.085, 0.195, 0.16, 0.118, -0.05),
        (+0.10, +0.085, 0.20, 0.16, 0.112, 0.07),
    ]
    for bx, bz, bw, bd, bh, yaw in lower_blocks:
        mb.add_frustum_box("volcanic_sulfur", bw, bd, bw * 0.88, bd * 0.86, bh, y0=0.068, cx=bx, cz=bz, rot=_rot_y(yaw))

    # Upper course: 3 rough crystalline sulfur blocks + 8 hexagonal prismatic sulfur crystal spires reaching y = 0.34 m
    upper_blocks = [
        (-0.09, -0.01, 0.18, 0.24, 0.105, 0.10),
        (+0.095, -0.05, 0.175, 0.16, 0.100, -0.12),
        (+0.085, +0.09, 0.165, 0.14, 0.095, 0.08),
    ]
    for bx, bz, bw, bd, bh, yaw in upper_blocks:
        mb.add_frustum_box("volcanic_sulfur", bw, bd, bw * 0.82, bd * 0.80, bh, y0=0.180, cx=bx, cz=bz, rot=_rot_y(yaw))

    spires = [
        (-0.11, 0.275, -0.04, 0.036, 0.065, 0.15, 0.08),
        (-0.06, 0.275, +0.03, 0.030, 0.058, -0.18, -0.06),
        (+0.09, 0.270, -0.05, 0.034, 0.068, 0.10, -0.12),
        (+0.12, 0.268, -0.01, 0.026, 0.052, -0.12, 0.16),
        (+0.07, 0.265, +0.09, 0.032, 0.060, 0.08, 0.14),
        (-0.14, 0.175, +0.11, 0.028, 0.055, -0.20, 0.10),
        (+0.15, 0.175, +0.10, 0.026, 0.050, 0.22, -0.08),
        (0.00, 0.278, +0.01, 0.035, 0.062, 0.04, -0.05),
    ]
    for cx_s, cy_s, cz_s, r_s, h_s, rx_a, rz_a in spires:
        mb.add_lathe(
            "volcanic_sulfur",
            [(r_s, 0.0), (r_s * 0.86, h_s * 0.68), (0.0, h_s)],
            n_seg=5,
            smooth=False,
            rot=_rot_x(rx_a) @ _rot_z(rz_a),
            offset=(cx_s, cy_s, cz_s),
        )

    # Braided hemp cross-lashing ropes binding the sulfur blocks to the pallet + crimson Qori tally band on front
    for rx in (-0.10, 0.10):
        mb.add_polyline_tube(
            "hemp_rope",
            [(rx, 0.04, -0.21), (rx, 0.20, -0.19), (rx, 0.292, -0.02), (rx, 0.20, 0.19), (rx, 0.04, 0.21)],
            0.010,
            n_seg=4,
            caps=False,
        )
    mb.add_polyline_tube(
        "hemp_rope",
        [(-0.235, 0.14, -0.195), (0.235, 0.14, -0.195), (0.235, 0.14, 0.195), (-0.235, 0.14, 0.195), (-0.235, 0.14, -0.195)],
        0.009,
        n_seg=4,
        caps=False,
    )
    mb.add_box("ragbark_crate", (0.16, 0.075, 0.016), center=(0.0, 0.14, 0.212))
    mb.add_box("crimson_tie", (0.14, 0.018, 0.018), center=(0.0, 0.165, 0.213))

    prim = mb.compile_primitive(0)
    assert 300 <= len(prim["idx"]) // 3 <= 700, f"Sulfur stack tris={len(prim['idx'])//3} out of [300, 700]!"

    sockets = [
        ("Socket_Emblem", (0.0, 0.14, 0.2185), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0)),
        ("Socket_Seal", (0.0, 0.292, -0.02), (0.0, 1.0, 0.0), (0.0, 0.0, -1.0)),
        ("Socket_Flourish", (0.228, 0.22, 0.202), (0.7071, 0.0, 0.7071), (0.0, 1.0, 0.0)),
        ("Socket_Emblem_Front", (0.0, 0.14, 0.2185), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0)),
        ("Socket_Seal_Top", (0.0, 0.292, -0.02), (0.0, 1.0, 0.0), (0.0, 0.0, -1.0)),
        ("Socket_Flourish_Tie", (0.228, 0.22, 0.202), (0.7071, 0.0, 0.7071), (0.0, 1.0, 0.0)),
    ]
    return _export_cargo_prop_glb(
        OUT_TRADE_DIR / "sulfur_block_stack.glb",
        "SulfurBlockStack",
        (0.48, 0.44, 0.34),
        prim,
        sockets,
        (ab, ob, nb),
    )


# ==============================================================================
# 8. INDEPENDENT GLB BINARY INSPECTOR & ENTRYPOINT
# ==============================================================================

def inspect_and_verify_glb(glb_path: Path, expect_clips: Optional[List[str]] = None, expect_sockets: Optional[List[str]] = None) -> Dict[str, Any]:
    raw = glb_path.read_bytes()
    magic, version, total_len = struct.unpack_from("<III", raw, 0)
    assert magic == 0x46546C67 and version == 2 and total_len == len(raw), f"Bad GLB header in {glb_path}"
    j_len, j_type = struct.unpack_from("<II", raw, 12)
    assert j_type == 0x4E4F534A
    gltf = json.loads(raw[20 : 20 + j_len].decode("utf-8"))
    b_off = 20 + j_len
    b_len, b_type = struct.unpack_from("<II", raw, b_off)
    assert b_type == 0x004E4942
    bin_buf = raw[b_off + 8 : b_off + 8 + b_len]

    mats = gltf.get("materials", [])
    assert len(mats) >= 1
    for m in mats:
        pbr = m.get("pbrMetallicRoughness", {})
        assert "baseColorTexture" in pbr, f"{glb_path.name} missing baseColorTexture"
        assert "metallicRoughnessTexture" in pbr, f"{glb_path.name} missing metallicRoughnessTexture"
        assert "normalTexture" in m, f"{glb_path.name} missing normalTexture"

    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            attrs = prim.get("attributes", {})
            assert "POSITION" in attrs and "NORMAL" in attrs and "TANGENT" in attrs and "TEXCOORD_0" in attrs, (
                f"{glb_path.name} primitive missing PBR attributes: {attrs}"
            )
            assert "COLOR_0" not in attrs, f"{glb_path.name} has bare vertex-color COLOR_0!"
            assert "material" in prim, f"{glb_path.name} primitive missing material!"

    # Walk scene tree to verify world min_y == 0.00000
    nodes = gltf["nodes"]
    meshes = gltf["meshes"]
    accs = gltf["accessors"]
    bvs = gltf["bufferViews"]

    def _read_vec3(acc_i: int) -> np.ndarray:
        ac = accs[acc_i]
        bv = bvs[ac["bufferView"]]
        start = bv.get("byteOffset", 0) + ac.get("byteOffset", 0)
        cnt = ac["count"]
        return np.frombuffer(bin_buf, dtype=np.float32, count=cnt * 3, offset=start).reshape(cnt, 3)

    w_pts = []

    def _walk(ni: int, pr: np.ndarray, pp: np.ndarray) -> None:
        nd = nodes[ni]
        if str(nd.get("name", "")).endswith("-convcolonly"):
            return
        tr = np.asarray(nd.get("translation", [0.0, 0.0, 0.0]), dtype=np.float32)
        rq = nd.get("rotation", [0.0, 0.0, 0.0, 1.0])
        sc_v = np.asarray(nd.get("scale", [1.0, 1.0, 1.0]), dtype=np.float32)
        wr = pr @ (_rot_from_quat(rq) * sc_v[None, :])
        wp = pp + pr @ tr
        if "mesh" in nd:
            for prm in meshes[nd["mesh"]]["primitives"]:
                vp = _read_vec3(prm["attributes"]["POSITION"])
                w_pts.append(vp @ wr.T + wp)
        for ch in nd.get("children", []):
            _walk(int(ch), wr, wp)

    for rn in gltf["scenes"][0]["nodes"]:
        _walk(int(rn), np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
    all_w = np.vstack(w_pts)
    min_y = float(all_w[:, 1].min())
    assert abs(min_y) <= 1e-4, f"{glb_path.name} world min_y={min_y} > 1e-4"

    node_names = {str(n.get("name", "")) for n in nodes}
    anim_names = [str(a.get("name", "")) for a in gltf.get("animations", [])]
    if expect_clips:
        for c in expect_clips:
            assert c in anim_names, f"{glb_path.name} missing clip {c} (got {anim_names})"
    if expect_sockets:
        for s in expect_sockets:
            assert s in node_names, f"{glb_path.name} missing socket {s} (got {sorted(node_names)})"

    return {
        "file": glb_path.name,
        "min_y": round(min_y, 6),
        "span_wdh": [round(float(np.ptp(all_w[:, 0])), 3), round(float(np.ptp(all_w[:, 2])), 3), round(float(np.ptp(all_w[:, 1])), 3)],
        "nodes": len(nodes),
        "anims": anim_names,
    }


def main() -> None:
    print("[Guari] Loading core/materials/library PBR textures & synthesizing Guari Moche/Qori atlases ...")
    bank = LibBank(TILE_CORE)
    station_atlas = synthesize_guari_station_atlas(bank)
    cargo_tiles = synthesize_guari_cargo_tiles(bank)

    r1 = build_guari_blowpipe_furnace_station(station_atlas)
    r2 = build_guari_backstrap_loom_station(station_atlas)
    r3 = build_stone_honey_jar_crate(cargo_tiles)
    r4 = build_sulfur_block_stack(cargo_tiles)

    for r in (r1, r2, r3, r4):
        print(f"  [OK] {r['path']:52s} | tris={r['tris']:4d} | WDH={r['size_wdh']} | min_y={r['min_y']:+.5f} | {r['kb']} KB")

    v1 = inspect_and_verify_glb(OUT_GUARI_DIR / "guari_blowpipe_furnace_station.glb", expect_clips=["idle_loop", "work_cycle", "interact_burst"], expect_sockets=["Anchor_Operator_0", "Anchor_Operator_1", "Anchor_Operator_2", "Anchor_Player"])
    v2 = inspect_and_verify_glb(OUT_GUARI_DIR / "guari_backstrap_loom_station.glb", expect_clips=["idle_loop", "work_cycle", "interact_burst"], expect_sockets=["Node_HeddleRod", "Node_ShedStick", "Node_BattenSword", "Anchor_Operator_0", "Anchor_Player"])
    v3 = inspect_and_verify_glb(OUT_TRADE_DIR / "stone_honey_jar_crate.glb", expect_sockets=["Socket_Emblem", "Socket_Seal", "Socket_Flourish", "Socket_Emblem_Front", "Socket_Seal_Top", "Socket_Flourish_Tie"])
    v4 = inspect_and_verify_glb(OUT_TRADE_DIR / "sulfur_block_stack.glb", expect_sockets=["Socket_Emblem", "Socket_Seal", "Socket_Flourish", "Socket_Emblem_Front", "Socket_Seal_Top", "Socket_Flourish_Tie"])
    print("[Verify] Independent binary GLB audit PASSED for all 4 Guari assets:")
    for v in (v1, v2, v3, v4):
        print(" ", v)


if __name__ == "__main__":
    main()
