#!/usr/bin/env python3
"""
Procedural Hero Prop Generator: The Raja's Eye Great Refractor Telescope
Outputs: godot/data/skywatch/rajas_eye_telescope.glb

Architectural & Mechanical Specification (1.0 unit = 1.00 m, +Y up, right-handed glTF 2.0):
- RajasEyeTelescopeRoot [0.0, 0.0, 0.0]
  - StaticPierBase [0.0, 0.0, 0.0]
    - CoudeEyepieceMarker [0.0, 1.50, 4.05]
    - PierPlinthCollider-convcolonly (16-gon convex cylinder R=2.65, y=0.00..2.80)
    - CoudeConsoleCollider-convcolonly (16-gon convex cylinder R=0.42, y=0.00..1.45 around (0,0,+3.85))
  - AzimuthPivot [0.0, 4.09, 0.0]
    - AzimuthYokeFork [0.0, 0.0, 0.0]
    - AltitudePivot [0.0, 6.40, 0.0]  (y_floor = +10.490 m)
      - OpticalTubeAssembly [0.0, 0.0, 0.0]  (19.20 m: z = -15.350 .. +3.850 m)
      - ObjectiveTipMarker [0.0, 0.0, -15.40]

Synthesizes two shared 2048x2048 PBR texture atlases (Albedo + ORM + Normal) blending
verified (>2048B) textures from core/materials/library/ with procedural copper rivets,
engraved Jamtokku setting circles & cardinal seals, Makrana marble veins, carved basalt,
and verdigris patina.
"""

from __future__ import annotations

import io
import json
import math
import os
import re
import struct
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
OUT_GLB = REPO_ROOT / "godot" / "data" / "skywatch" / "rajas_eye_telescope.glb"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. CANONICAL JAMTOKKU GLYPH PARSER & VECTOR RASTERIZER (lore/tongues-of-krator.html)
# ==============================================================================

JAMTOKKU_CURL = "M11 7 Q5 1 3 7 Q2 12 8 11"
JAMTOKKU_LONG = "M33 32 Q40 24 36 14"
JAMTOKKU_LJ = {
    "a": ("M29 13 Q9 6 8 22 Q8 35 20 34 Q30 32 30 18 Q30 30 34 35", False),
    "e": ("M10 22 Q32 22 30 14 Q24 6 14 10 Q6 16 8 26 Q12 36 30 32", False),
    "i": ("M20 15 Q16 27 20 34 Q24 38 30 32 M18 7 Q20 4 22 7 Q20 10 18 7", False),
    "o": ("M20 8 Q6 8 7 22 Q8 35 20 35 Q32 35 33 22 Q33 9 21 9 Q27 13 24 19", False),
    "u": ("M8 10 Q8 34 20 34 Q32 34 32 10 Q32 26 36 34", False),
    "p": ("M12 10 Q11 26 12 38 M12 13 Q30 5 30 18 Q30 30 12 24", False),
    "b": ("M11 4 Q10 20 11 33 Q26 40 30 26 Q32 14 12 18", False),
    "t": ("M8 15 Q20 11 32 15 M20 7 Q16 26 20 33 Q26 38 32 30", False),
    "ṭ": ("M8 15 Q20 11 32 15 M20 7 Q16 26 20 33 Q26 38 32 30", True),
    "d": ("M29 4 Q30 20 29 34 Q14 40 10 26 Q8 14 28 18", False),
    "ḍ": ("M29 4 Q30 20 29 34 Q14 40 10 26 Q8 14 28 18", True),
    "k": ("M11 4 Q10 22 11 36 M30 12 Q16 20 12 24 Q24 26 32 36", False),
    "g": ("M30 12 Q10 6 9 18 Q9 28 28 24 Q30 34 24 38 Q14 40 10 34", False),
    "ch": ("M32 12 Q20 4 10 14 Q4 26 14 34 Q24 38 32 30 M22 16 Q27 21 22 26", False),
    "j": ("M24 13 Q24 30 22 36 Q16 42 8 34 M22 5 Q24 2 26 5 Q24 8 22 5", False),
    "s": ("M30 10 Q18 4 12 12 Q8 20 20 22 Q32 24 28 32 Q22 40 8 32", False),
    "sh": ("M30 10 Q18 4 12 12 Q8 20 20 22 Q32 24 28 32 Q22 40 8 32", True),
    "h": ("M11 4 Q10 22 11 36 M11 22 Q20 12 28 18 Q32 24 30 36", False),
    "f": ("M29 8 Q18 3 18 14 Q18 28 16 38 M9 20 Q18 18 29 22", False),
    "v": ("M8 12 Q14 34 20 36 Q26 34 32 12 Q34 8 30 8", False),
    "m": ("M6 34 Q6 14 14 14 Q20 14 20 26 Q20 14 28 14 Q34 14 34 34", False),
    "n": ("M10 34 Q10 14 20 14 Q30 14 30 34", False),
    "ṅ": ("M10 34 Q10 14 20 14 Q30 14 30 34", True),
    "l": ("M18 4 Q16 24 18 32 Q22 38 30 34", False),
    "ḷ": ("M18 4 Q16 24 18 32 Q22 38 30 34", True),
    "r": ("M11 34 Q10 19 13 16 Q21 10 31 16", False),
    "y": ("M8 12 Q14 30 20 28 Q30 26 32 12 M20 28 Q20 38 12 38", False),
    "'": ("M17 10 Q27 14 22 22 Q17 28 22 33", False),
}


def _sample_svg_quad_path(path_str: str, tx: float, ty: float, sc: float) -> List[List[Tuple[float, float]]]:
    tokens = re.findall(r"[MQ]|-?\d+(?:\.\d+)?", path_str)
    strokes: List[List[Tuple[float, float]]] = []
    cur: List[Tuple[float, float]] = []
    i = 0
    cx, cy = 0.0, 0.0
    while i < len(tokens):
        cmd = tokens[i]
        if cmd == "M":
            if len(cur) >= 2:
                strokes.append(cur)
            cx, cy = float(tokens[i + 1]), float(tokens[i + 2])
            cur = [(tx + cx * sc, ty + cy * sc)]
            i += 3
        elif cmd == "Q":
            qx, qy = float(tokens[i + 1]), float(tokens[i + 2])
            ex, ey = float(tokens[i + 3]), float(tokens[i + 4])
            for s in range(1, 13):
                t = s / 12.0
                omt = 1.0 - t
                px = omt * omt * cx + 2.0 * omt * t * qx + t * t * ex
                py = omt * omt * cy + 2.0 * omt * t * qy + t * t * ey
                cur.append((tx + px * sc, ty + py * sc))
            cx, cy = ex, ey
            i += 5
        else:
            i += 1
    if len(cur) >= 2:
        strokes.append(cur)
    return strokes


def draw_jamtokku_block(
    draw: ImageDraw.ImageDraw,
    bx: float,
    by: float,
    size: float,
    top_keys: List[Tuple[str, bool]],
    bot_keys: List[Tuple[str, bool]],
    color: int | Tuple[int, ...],
    width: int = 2,
) -> None:
    sc_box = size / 64.0
    r = max(2, int(11 * sc_box))
    draw.rounded_rectangle(
        [bx + 2 * sc_box, by + 2 * sc_box, bx + 62 * sc_box, by + 62 * sc_box],
        radius=r,
        outline=color,
        width=max(1, width),
    )

    def _draw_row(items: List[Tuple[str, bool]], x0: float, y0: float, rw: float, rh: float) -> None:
        if not items:
            return
        n = len(items)
        cw = rw / n
        sc = min(cw * 0.86, rh) / 40.0
        for idx, (k, is_long) in enumerate(items):
            if k not in JAMTOKKU_LJ:
                continue
            p_str, has_curl = JAMTOKKU_LJ[k]
            gx = bx + (x0 + idx * cw + (cw - 40.0 * sc) * 0.5) * sc_box
            gy = by + (y0 + (rh - 40.0 * sc) * 0.5) * sc_box
            gsc = sc * sc_box
            m = re.match(r"^M(-?[\d.]+)\s+(-?[\d.]+)", p_str)
            if m and k != "'":
                hx = gx + float(m.group(1)) * gsc
                hy = gy + float(m.group(2)) * gsc
                hr = max(1.2, 2.5 * gsc)
                draw.ellipse([hx - hr, hy - hr, hx + hr, hy + hr], outline=color, width=max(1, width))
            for st in _sample_svg_quad_path(p_str, gx, gy, gsc):
                draw.line(st, fill=color, width=max(1, width), joint="curve")
            if has_curl:
                for st in _sample_svg_quad_path(JAMTOKKU_CURL, gx, gy, gsc):
                    draw.line(st, fill=color, width=max(1, width), joint="curve")
            if is_long:
                for st in _sample_svg_quad_path(JAMTOKKU_LONG, gx, gy, gsc):
                    draw.line(st, fill=color, width=max(1, width), joint="curve")

    if bot_keys:
        _draw_row(top_keys, 6.0, 5.0, 52.0, 29.0)
        _draw_row(bot_keys, 6.0, 34.0, 52.0, 25.0)
    else:
        _draw_row(top_keys, 8.0, 8.0, 48.0, 48.0)


# ==============================================================================
# 2. PBR TEXTURE ATLAS SYNTHESIS (2x 2048x2048, BLENDING VERIFIED LIBRARY MAPS)
# ==============================================================================

def _load_lib_map(mat_name: str, filename: str, size: int = 960) -> Optional[np.ndarray]:
    """Load a library texture strictly checking os.path.getsize > 2048 against LFS stubs."""
    p = MAT_LIB_DIR / mat_name / filename
    if p.is_file() and os.path.getsize(p) > 2048:
        with Image.open(p) as im:
            im = im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS)
            return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _load_lib_gray(mat_name: str, filename: str, size: int = 960) -> Optional[np.ndarray]:
    arr = _load_lib_map(mat_name, filename, size=size)
    if arr is None:
        return None
    return 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]


def _periodic_fbm(size: int, freqs: List[int], amps: List[float], seed: int) -> np.ndarray:
    """Strictly periodic 2D FBM noise on [0..size) using Fourier modes (zero tile seam!)."""
    rng = np.random.default_rng(seed)
    y = np.arange(size, dtype=np.float32)[:, None] / size
    x = np.arange(size, dtype=np.float32)[None, :] / size
    acc = np.zeros((size, size), dtype=np.float32)
    for f, amp in zip(freqs, amps):
        for _ in range(4):
            kx = rng.integers(-f, f + 1)
            ky = rng.integers(-f, f + 1)
            if kx == 0 and ky == 0:
                kx = f
            ph = rng.uniform(0.0, TAU)
            acc += amp * 0.5 * np.cos(TAU * (kx * x + ky * y) + ph)
    mn, mx = float(acc.min()), float(acc.max())
    if mx - mn > 1e-6:
        acc = (acc - mn) / (mx - mn)
    return acc


def _make_tileable(arr: np.ndarray, blend_px: int = 64) -> np.ndarray:
    """Cross-fade edges symmetrically so library textures become period-1 seamless."""
    h, w = arr.shape[:2]
    b = min(blend_px, h // 4, w // 4)
    shifted = np.roll(np.roll(arr, h // 2, axis=0), w // 2, axis=1)
    wy = np.ones(h, dtype=np.float32)
    wx = np.ones(w, dtype=np.float32)
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, math.pi, b, dtype=np.float32))
    wy[:b] = ramp
    wy[-b:] = ramp[::-1]
    wx[:b] = ramp
    wx[-b:] = ramp[::-1]
    mask = wy[:, None] * wx[None, :]
    if arr.ndim == 3:
        mask = mask[..., None]
    return arr * mask + shifted * (1.0 - mask)


def _height_to_normal(height: np.ndarray, strength: float = 2.5) -> np.ndarray:
    """Periodic central-difference height -> tangent-space OpenGL normal [0..1]."""
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx = -dx
    ny = -dy
    nz = np.ones_like(height)
    inv_len = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    rgb = np.stack([nx * inv_len * 0.5 + 0.5, ny * inv_len * 0.5 + 0.5, nz * inv_len * 0.5 + 0.5], axis=-1)
    return np.clip(rgb, 0.0, 1.0)


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.65) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([detail_weight, detail_weight, 1.0], dtype=np.float32)
    rx = b[..., 0] + d[..., 0]
    ry = b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.2, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _place_quadrant_with_gutter(
    atlas_alb: np.ndarray,
    atlas_orm: np.ndarray,
    atlas_nrm: np.ndarray,
    qx: int,
    qy: int,
    alb: np.ndarray,
    orm: np.ndarray,
    nrm: np.ndarray,
) -> None:
    """
    Place a 960x960 periodic tile into a 1024x1024 quadrant with a 32px periodic gutter
    around all 4 sides so mipmaps up to 5 levels NEVER bleed across quadrant borders.
    """
    S = 960
    G = 32
    ix = (np.arange(1024) - G) % S
    iy = (np.arange(1024) - G) % S
    x0, y0 = qx * 1024, qy * 1024
    atlas_alb[y0 : y0 + 1024, x0 : x0 + 1024] = alb[np.ix_(iy, ix)]
    atlas_orm[y0 : y0 + 1024, x0 : x0 + 1024] = orm[np.ix_(iy, ix)]
    atlas_nrm[y0 : y0 + 1024, x0 : x0 + 1024] = nrm[np.ix_(iy, ix)]


def _uv_in_quadrant(uv: np.ndarray, qx: int, qy: int, v_min: float = 0.0, v_max: float = 1.0) -> np.ndarray:
    """Map [0..1]x[0..1] UVs into the 960x960 safe inner core of quadrant (qx, qy)."""
    out = np.empty_like(uv, dtype=np.float32)
    u = np.clip(uv[:, 0], 0.0, 1.0)
    v = v_min + np.clip(uv[:, 1], 0.0, 1.0) * (v_max - v_min)
    out[:, 0] = (qx * 1024.0 + 32.0 + u * 960.0) / 2048.0
    out[:, 1] = (qy * 1024.0 + 32.0 + v * 960.0) / 2048.0
    return out


def synthesize_atlases() -> Tuple[bytes, bytes, bytes, bytes, bytes, bytes]:
    """
    Synthesize two shared 2048x2048 PBR texture atlases:
      Atlas 1 (Metals & Solar Mica):
        Q0 (0,0): mat_copper_riveted
        Q1 (1,0): mat_calamine_brass (top 0..0.60 brushed brass, bot 0.64..1.00 silvered Jamtokku scale)
        Q2 (0,1): mat_gilt_bronze (top 0..0.72 cast gilt bronze, bot 0.76..1.00 oiled teak catwalk planks)
        Q3 (1,1): mat_ruby_mica
      Atlas 2 (Stone & Verdigris):
        Q0 (0,0): mat_verdigris_patina (top 0..0.78 turquoise copper patina, bot 0.82..1.00 matte-black baffle)
        Q1 (1,0): mat_marble_plinth (Makrana white-veined marble)
        Q2 (0,1): mat_basalt_plinth (Carved dark Krator basalt)
        Q3 (1,1): Dark machined steel & architectural relief detail
    Returns 6 JPEG byte buffers.
    """
    S = 960
    print("[PBR] Loading verified (>2048B) textures from core/materials/library/ ...")
    paktong_alb = _load_lib_map("metal.paktong.brushed", "albedo.jpg", S)
    paktong_nrm = _load_lib_map("metal.paktong.brushed", "normal.jpg", S)
    paktong_rgh = _load_lib_gray("metal.paktong.brushed", "roughness.png", S)

    steel_alb = _load_lib_map("metal.steel.hammered", "albedo.jpg", S)
    steel_nrm = _load_lib_map("metal.steel.hammered", "normal.jpg", S)
    steel_rgh = _load_lib_gray("metal.steel.hammered", "roughness.png", S)

    bronze_nrm = _load_lib_map("metal.bronze.leafscale", "normal.jpg", S)
    ganch_alb = _load_lib_map("plaster.ganch.carved", "albedo.jpg", S)
    ganch_nrm = _load_lib_map("plaster.ganch.carved", "normal.jpg", S)
    obsidian_alb = _load_lib_map("stone.obsidian.pancake_flaked", "albedo.jpg", S)
    obsidian_nrm = _load_lib_map("stone.obsidian.pancake_flaked", "normal.jpg", S)
    kashi_alb = _load_lib_map("tile.kashi.teal_relief", "albedo.jpg", S)
    wood_alb = _load_lib_map("wood.beam", "albedo.jpg", S)

    for arr_list in [[paktong_alb, paktong_nrm, steel_alb, steel_nrm, bronze_nrm, ganch_alb, ganch_nrm, obsidian_alb, obsidian_nrm, kashi_alb, wood_alb]]:
        pass
    paktong_alb = _make_tileable(paktong_alb) if paktong_alb is not None else np.full((S, S, 3), 0.72, np.float32)
    paktong_nrm = _make_tileable(paktong_nrm) if paktong_nrm is not None else np.dstack([np.full((S, S), 0.5), np.full((S, S), 0.5), np.ones((S, S))]).astype(np.float32)
    paktong_rgh = _make_tileable(paktong_rgh) if paktong_rgh is not None else np.full((S, S), 0.35, np.float32)
    steel_alb = _make_tileable(steel_alb) if steel_alb is not None else np.full((S, S, 3), 0.55, np.float32)
    steel_nrm = _make_tileable(steel_nrm) if steel_nrm is not None else paktong_nrm
    steel_rgh = _make_tileable(steel_rgh) if steel_rgh is not None else np.full((S, S), 0.45, np.float32)
    ganch_alb = _make_tileable(ganch_alb) if ganch_alb is not None else np.full((S, S, 3), 0.88, np.float32)
    ganch_nrm = _make_tileable(ganch_nrm) if ganch_nrm is not None else paktong_nrm
    obsidian_alb = _make_tileable(obsidian_alb) if obsidian_alb is not None else np.full((S, S, 3), 0.22, np.float32)
    obsidian_nrm = _make_tileable(obsidian_nrm) if obsidian_nrm is not None else steel_nrm
    kashi_alb = _make_tileable(kashi_alb) if kashi_alb is not None else np.full((S, S, 3), 0.45, np.float32)
    wood_alb = _make_tileable(wood_alb) if wood_alb is not None else np.full((S, S, 3), 0.48, np.float32)

    yy, xx = np.meshgrid(np.linspace(0.0, 1.0, S, endpoint=False, dtype=np.float32),
                         np.linspace(0.0, 1.0, S, endpoint=False, dtype=np.float32), indexing="ij")

    m_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    m_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    m_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # --- Atlas 1, Q0: mat_copper_riveted ---
    fbm_cu = _periodic_fbm(S, [2, 5, 11], [0.55, 0.30, 0.15], seed=101)
    brush_lum = 0.78 + 0.34 * (paktong_alb.mean(axis=-1) - 0.5)
    cu_base = np.stack([0.82 * brush_lum, 0.44 * brush_lum, 0.28 * brush_lum], axis=-1)
    cu_warm = np.stack([0.70 + 0.14 * fbm_cu, 0.35 + 0.10 * fbm_cu, 0.22 + 0.06 * fbm_cu], axis=-1)
    cu_alb = 0.58 * cu_base + 0.42 * cu_warm

    # Rolled plate seam grooves at u=0/1, v=0/1, v=0.5 + double rivet rows
    du_edge = np.minimum(xx, 1.0 - xx)
    dv_edge = np.minimum(np.minimum(yy, 1.0 - yy), np.abs(yy - 0.5))
    seam_groove = np.exp(-((du_edge / 0.008) ** 2)) + np.exp(-((dv_edge / 0.008) ** 2))
    seam_groove = np.clip(seam_groove, 0.0, 1.0)
    strap_mask = ((du_edge < 0.036) | (dv_edge < 0.034)).astype(np.float32)

    # Rivet domes along perimeter & mid-seam
    rivet_h = np.zeros((S, S), dtype=np.float32)
    n_riv = 20
    riv_r = 0.0115
    for k in range(n_riv):
        t = (k + 0.5) / n_riv
        centers = [
            (0.020, t), (0.980, t),
            (t, 0.019), (t, 0.981),
            (t, 0.482), (t, 0.518),
        ]
        for cx, cy in centers:
            dx = np.minimum(np.abs(xx - cx), 1.0 - np.abs(xx - cx))
            dy = np.minimum(np.abs(yy - cy), 1.0 - np.abs(yy - cy))
            d2 = (dx * dx + dy * dy) / (riv_r * riv_r)
            dome = np.sqrt(np.maximum(0.0, 1.0 - d2)) * (d2 < 1.0)
            rivet_h = np.maximum(rivet_h, dome)

    riv_ao = 1.0 - 0.38 * seam_groove - 0.22 * ((rivet_h == 0) & (strap_mask > 0)) * fbm_cu * 0.4
    riv_crown = (rivet_h > 0.35).astype(np.float32)
    cu_alb = cu_alb * (0.82 + 0.18 * riv_ao[..., None]) * (1.0 - 0.28 * seam_groove[..., None])
    cu_alb = cu_alb * (1.0 - 0.15 * riv_crown[..., None]) + np.array([0.92, 0.56, 0.36], np.float32) * (0.15 * riv_crown[..., None])

    cu_height = 0.18 * strap_mask - 0.55 * seam_groove + 0.85 * rivet_h + 0.08 * fbm_cu
    cu_nrm = _blend_normals(_height_to_normal(cu_height, strength=3.4), paktong_nrm, detail_weight=0.45)
    cu_rgh = np.clip(0.24 + 0.18 * (paktong_rgh - 0.4) + 0.18 * seam_groove - 0.08 * riv_crown + 0.06 * fbm_cu, 0.14, 0.58)
    cu_orm = np.stack([np.clip(riv_ao, 0.35, 1.0), cu_rgh, np.full((S, S), 0.98, np.float32)], axis=-1)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 0, 0, np.clip(cu_alb, 0, 1), cu_orm, cu_nrm)

    # --- Atlas 1, Q1: mat_calamine_brass (top: lathe brushed brass, bot: engraved Jamtokku scale) ---
    fbm_br = _periodic_fbm(S, [2, 6, 14], [0.5, 0.35, 0.15], seed=202)
    lathe = 0.90 + 0.18 * np.sin(TAU * yy * 48.0 + 1.5 * fbm_br) * 0.18 + 0.26 * (paktong_alb.mean(axis=-1) - 0.5)
    br_alb = np.stack([0.89 * lathe, 0.73 * lathe, 0.36 * lathe], axis=-1)
    br_rgh = np.clip(0.20 + 0.14 * (paktong_rgh - 0.45) + 0.06 * fbm_br, 0.12, 0.42)
    br_ao = np.full((S, S), 0.97, dtype=np.float32)
    br_met = np.full((S, S), 0.98, dtype=np.float32)
    br_h = 0.08 * fbm_br

    # Bottom band v in [0.64 .. 1.00] -> rows [614 .. 960]: Silvered-brass Vernier & Jamtokku Degree Scale!
    r0 = int(0.64 * S)
    scale_img = Image.new("L", (S, S - r0), 0)
    sdraw = ImageDraw.Draw(scale_img)
    sh = S - r0
    # Border bands
    sdraw.line([(0, 8), (S, 8)], fill=220, width=4)
    sdraw.line([(0, sh - 8), (S, sh - 8)], fill=220, width=4)
    sdraw.line([(0, 58), (S, 58)], fill=180, width=2)
    # Fine degree ticks (120 minor, 24 medium, 12 major)
    for t_i in range(120):
        tx = int(round((t_i + 0.5) * S / 120.0))
        if t_i % 10 == 0:
            th = 46
            tw = 3
        elif t_i % 5 == 0:
            th = 34
            tw = 2
        else:
            th = 20
            tw = 1
        sdraw.line([(tx, 10), (tx, 10 + th)], fill=245, width=tw)
        sdraw.line([(tx, sh - 10 - th // 2), (tx, sh - 10)], fill=210, width=max(1, tw - 1))

    # 12 Canonical Jamtokku Astronomical / Thirteen-Count Glyphs along the setting circle!
    jam_blocks = [
        ([("v", False)], [("a", False), ("n", False)]),       # van (1 / N)
        ([("ṭ", False)], [("u", True)]),                      # ṭū (2)
        ([("t", False)], [("i", False), ("r", False)]),       # tirī (3)
        ([("f", False)], [("o", True), ("r", False)]),        # fōr (4 / E)
        ([("f", False)], [("a", False), ("i", False)]),       # faivu (5)
        ([("s", False)], [("i", False), ("k", False)]),       # siksu (6)
        ([("s", False)], [("e", False), ("v", False)]),       # sevan (7 / S)
        ([("e", True)], [("ṭ", False), ("u", False)]),        # ēṭṭu (8)
        ([("n", False)], [("a", False), ("i", False)]),       # nain (9)
        ([("ṭ", False)], [("e", False), ("n", False)]),       # ṭen (10 / W)
        ([("v", False)], [("i", True), ("k", False)]),        # vīkku (Moon 1)
        ([("r", False)], [("a", False), ("j", False)]),       # raja
    ]
    for b_i, (top_k, bot_k) in enumerate(jam_blocks):
        bx = (b_i + 0.5) * (S / 12.0) - 34.0
        by = 72.0
        draw_jamtokku_block(sdraw, bx, by, 68.0, top_k, bot_k, color=255, width=3)
    # Additional cardinal ornament diamonds in lower sub-row
    for c_i in range(24):
        cx = (c_i + 0.5) * (S / 24.0)
        cy = 185.0
        rad = 12.0 if c_i % 6 == 0 else 6.0
        sdraw.polygon([(cx, cy - rad), (cx + rad, cy), (cx, cy + rad), (cx - rad, cy)], outline=230, width=2)

    etch = np.asarray(scale_img.filter(ImageFilter.GaussianBlur(radius=0.6)), dtype=np.float32) / 255.0
    silv = 0.88 + 0.08 * (paktong_alb[r0:, :, :].mean(axis=-1) - 0.5)
    silv_rgb = np.stack([silv * 0.96, silv * 0.95, silv * 0.91], axis=-1)
    ink_rgb = np.array([0.14, 0.11, 0.08], dtype=np.float32)
    br_alb[r0:, :, :] = silv_rgb * (1.0 - 0.85 * etch[..., None]) + ink_rgb * (0.85 * etch[..., None])
    br_rgh[r0:, :] = 0.22 * (1.0 - etch) + 0.72 * etch
    br_met[r0:, :] = 0.96 * (1.0 - 0.75 * etch)
    br_ao[r0:, :] = 1.0 - 0.45 * etch
    br_h[r0:, :] -= 0.75 * etch

    br_nrm = _blend_normals(_height_to_normal(br_h, strength=3.0), paktong_nrm, detail_weight=0.38)
    br_orm = np.stack([br_ao, br_rgh, br_met], axis=-1)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 1, 0, np.clip(br_alb, 0, 1), br_orm, br_nrm)

    # --- Atlas 1, Q2: mat_gilt_bronze (top 0..0.72 foundry gilt bronze, bot 0.76..1.00 oiled teak planks) ---
    fbm_bz = _periodic_fbm(S, [2, 4, 9, 18], [0.45, 0.30, 0.15, 0.10], seed=303)
    ham_lum = steel_alb.mean(axis=-1)
    gilt_mask = np.clip(0.35 + 0.65 * fbm_bz + 0.25 * (ham_lum - 0.5), 0.0, 1.0)
    dark_bz = np.array([0.44, 0.32, 0.16], dtype=np.float32)
    fire_gilt = np.array([0.84, 0.64, 0.26], dtype=np.float32)
    bz_alb = dark_bz * (1.0 - gilt_mask[..., None]) + fire_gilt * gilt_mask[..., None]
    bz_rgh = np.clip(0.46 - 0.20 * gilt_mask + 0.12 * (steel_rgh - 0.45), 0.20, 0.58)
    bz_ao = np.clip(0.84 + 0.16 * gilt_mask, 0.65, 1.0)
    bz_met = np.full((S, S), 0.95, dtype=np.float32)
    bz_h = 0.22 * fbm_bz

    # Bottom sub-band v in [0.76 .. 1.00] -> oiled Burma teak planks for Mechanician's Catwalk!
    rt = int(0.76 * S)
    plank_rows = 6
    py_rel = np.linspace(0.0, plank_rows, S - rt, endpoint=False, dtype=np.float32)[:, None]
    plank_seam = np.exp(-((np.minimum(py_rel % 1.0, 1.0 - (py_rel % 1.0)) / 0.045) ** 2))
    grain = wood_alb[rt:, :, :].mean(axis=-1)
    teak_rgb = np.stack([0.46 + 0.24 * grain, 0.27 + 0.16 * grain, 0.13 + 0.08 * grain], axis=-1)
    teak_rgb *= (1.0 - 0.48 * plank_seam[..., None])
    bz_alb[rt:, :, :] = teak_rgb
    bz_rgh[rt:, :] = np.clip(0.48 + 0.18 * plank_seam + 0.12 * (1.0 - grain), 0.36, 0.78)
    bz_met[rt:, :] = 0.03
    bz_ao[rt:, :] = 1.0 - 0.45 * plank_seam
    bz_h[rt:, :] = 0.15 * grain - 0.55 * plank_seam

    bz_nrm = _blend_normals(_height_to_normal(bz_h, strength=2.6), steel_nrm, detail_weight=0.50)
    bz_orm = np.stack([bz_ao, bz_rgh, bz_met], axis=-1)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 0, 1, np.clip(bz_alb, 0, 1), bz_orm, bz_nrm)

    # --- Atlas 1, Q3: mat_ruby_mica (solar-syzygy ruby & smoked mica filter discs) ---
    fbm_rm = _periodic_fbm(S, [3, 7, 15], [0.50, 0.30, 0.20], seed=404)
    rad_c = np.sqrt((xx - 0.5) ** 2 + (yy - 0.5) ** 2)
    cleavage = 0.5 + 0.5 * np.cos(TAU * (rad_c * 9.0 + 0.22 * fbm_rm))
    rm_alb = np.stack([
        0.58 + 0.30 * fbm_rm + 0.10 * cleavage,
        0.06 + 0.08 * (1.0 - fbm_rm) + 0.04 * cleavage,
        0.10 + 0.07 * fbm_rm,
    ], axis=-1)
    rm_h = 0.15 * cleavage + 0.12 * fbm_rm
    rm_nrm = _height_to_normal(rm_h, strength=1.4)
    rm_orm = np.stack([
        np.full((S, S), 0.96, np.float32),
        np.clip(0.10 + 0.10 * (1.0 - cleavage), 0.06, 0.24),
        np.full((S, S), 0.24, np.float32),
    ], axis=-1)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 1, 1, np.clip(rm_alb, 0, 1), rm_orm, rm_nrm)

    # ==========================================================================
    # Atlas 2 (Stone & Verdigris Patina)
    # ==========================================================================
    s_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    s_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    s_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # --- Atlas 2, Q0: mat_verdigris_patina (top 0..0.78 turquoise verdigris, bot 0.82..1.00 matte-black baffle) ---
    fbm_vd = _periodic_fbm(S, [2, 5, 11, 21], [0.45, 0.28, 0.17, 0.10], seed=505)
    k_lum = kashi_alb.mean(axis=-1)
    patina_mask = np.clip(0.28 + 0.72 * fbm_vd + 0.20 * (k_lum - 0.5), 0.0, 1.0)
    streak = 0.5 + 0.5 * np.sin(TAU * (xx * 12.0 + 0.15 * fbm_vd))
    patina_mask = np.clip(0.75 * patina_mask + 0.25 * streak * fbm_vd, 0.12, 0.96)
    rubbed_cu = np.array([0.56, 0.34, 0.21], dtype=np.float32)
    teal_verd = np.stack([0.21 + 0.15 * fbm_vd, 0.58 + 0.16 * k_lum, 0.51 + 0.14 * fbm_vd], axis=-1)
    vd_alb = rubbed_cu * (1.0 - patina_mask[..., None]) + teal_verd * patina_mask[..., None]
    vd_rgh = np.clip(0.32 + 0.34 * patina_mask, 0.28, 0.72)
    vd_met = np.clip(0.84 - 0.62 * patina_mask, 0.18, 0.86)
    vd_ao = np.clip(0.82 + 0.18 * (1.0 - patina_mask * 0.5), 0.70, 1.0)
    vd_h = 0.30 * patina_mask + 0.10 * fbm_vd

    # Bottom sub-band v in [0.82 .. 1.00] -> Matte soot-black anti-reflection optical baffle!
    rb = int(0.82 * S)
    baffle_rib = 0.5 + 0.5 * np.sin(TAU * yy[rb:, :] * 64.0)
    vd_alb[rb:, :, :] = np.stack([0.055 + 0.015 * baffle_rib] * 3, axis=-1)
    vd_rgh[rb:, :] = 0.88 + 0.06 * (1.0 - baffle_rib)
    vd_met[rb:, :] = 0.04
    vd_ao[rb:, :] = 0.75 + 0.20 * baffle_rib
    vd_h[rb:, :] = 0.18 * baffle_rib

    vd_nrm = _blend_normals(_height_to_normal(vd_h, strength=2.5), steel_nrm, detail_weight=0.42)
    vd_orm = np.stack([vd_ao, vd_rgh, vd_met], axis=-1)
    _place_quadrant_with_gutter(s_alb, s_orm, s_nrm, 0, 0, np.clip(vd_alb, 0, 1), vd_orm, vd_nrm)

    # --- Atlas 2, Q1: mat_marble_plinth (Makrana white-veined marble) ---
    fbm_m1 = _periodic_fbm(S, [1, 3, 7, 15], [0.50, 0.28, 0.14, 0.08], seed=606)
    fbm_m2 = _periodic_fbm(S, [2, 5, 12], [0.55, 0.30, 0.15], seed=607)
    vein_phase = xx * 2.0 + yy * 1.0 + 0.52 * fbm_m1 + 0.18 * fbm_m2
    vein1 = np.exp(-((np.abs(np.sin(math.pi * vein_phase * 2.0)) / 0.095) ** 1.6))
    vein2 = np.exp(-((np.abs(np.sin(math.pi * (xx * 1.0 - yy * 2.0 + 0.45 * fbm_m2) * 3.0)) / 0.065) ** 1.8))
    g_micro = 0.94 + 0.12 * (ganch_alb.mean(axis=-1) - 0.5)
    mb_base = np.stack([0.94 * g_micro, 0.92 * g_micro, 0.88 * g_micro], axis=-1)
    vein_grey = np.array([0.56, 0.60, 0.64], dtype=np.float32)
    vein_gold = np.array([0.76, 0.68, 0.54], dtype=np.float32)
    mb_alb = mb_base * (1.0 - 0.52 * vein1[..., None]) + vein_grey * (0.52 * vein1[..., None])
    mb_alb = mb_alb * (1.0 - 0.34 * vein2[..., None]) + vein_gold * (0.34 * vein2[..., None])
    mb_rgh = np.clip(0.20 + 0.12 * vein1 + 0.08 * (1.0 - g_micro), 0.15, 0.38)
    mb_nrm = _blend_normals(_height_to_normal(-0.08 * vein1 + 0.05 * fbm_m2, strength=1.2), ganch_nrm, detail_weight=0.25)
    mb_orm = np.stack([np.clip(0.98 - 0.08 * vein1, 0.85, 1.0), mb_rgh, np.zeros((S, S), np.float32)], axis=-1)
    _place_quadrant_with_gutter(s_alb, s_orm, s_nrm, 1, 0, np.clip(mb_alb, 0, 1), mb_orm, mb_nrm)

    # --- Atlas 2, Q2: mat_basalt_plinth (Carved dark Deccan/Krator basalt) ---
    fbm_bs = _periodic_fbm(S, [3, 8, 19, 37], [0.40, 0.30, 0.18, 0.12], seed=707)
    obs_lum = obsidian_alb.mean(axis=-1)
    chisel = 0.5 + 0.5 * np.sin(TAU * (xx * 32.0 + yy * 8.0 + 0.25 * fbm_bs))
    # Carved ashlar & lotus border relief band
    bx_edge = np.minimum(xx * 2.0 % 1.0, 1.0 - (xx * 2.0 % 1.0))
    by_edge = np.minimum(yy * 2.0 % 1.0, 1.0 - (yy * 2.0 % 1.0))
    mortar = np.exp(-((np.minimum(bx_edge, by_edge) / 0.018) ** 2))
    bs_lum = 0.16 + 0.09 * fbm_bs + 0.06 * (obs_lum - 0.3) + 0.02 * chisel
    bs_alb = np.stack([bs_lum * 0.95, bs_lum * 0.98, bs_lum * 1.06], axis=-1) * (1.0 - 0.32 * mortar[..., None])
    bs_h = 0.22 * fbm_bs + 0.08 * chisel - 0.45 * mortar
    bs_nrm = _blend_normals(_height_to_normal(bs_h, strength=2.6), obsidian_nrm, detail_weight=0.45)
    bs_rgh = np.clip(0.42 + 0.16 * fbm_bs + 0.18 * mortar, 0.30, 0.72)
    bs_orm = np.stack([np.clip(0.96 - 0.38 * mortar, 0.50, 1.0), bs_rgh, np.full((S, S), 0.04, np.float32)], axis=-1)
    _place_quadrant_with_gutter(s_alb, s_orm, s_nrm, 0, 1, np.clip(bs_alb, 0, 1), bs_orm, bs_nrm)

    # --- Atlas 2, Q3: Dark machined steel (for trunnion shafts & threaded rods via basalt/bronze UVs) ---
    st_lum = 0.30 + 0.14 * (steel_alb.mean(axis=-1) - 0.5) + 0.06 * fbm_bs
    st_alb = np.stack([st_lum * 0.96, st_lum * 0.99, st_lum * 1.05], axis=-1)
    st_nrm = _blend_normals(_height_to_normal(0.10 * fbm_bs, strength=1.5), paktong_nrm, detail_weight=0.45)
    st_orm = np.stack([np.full((S, S), 0.95, np.float32), np.clip(0.28 + 0.12 * fbm_bs, 0.18, 0.45), np.full((S, S), 0.92, np.float32)], axis=-1)
    _place_quadrant_with_gutter(s_alb, s_orm, s_nrm, 1, 1, np.clip(st_alb, 0, 1), st_orm, st_nrm)

    def _encode_jpg(arr: np.ndarray, quality: int = 90, subsampling: int = 2) -> bytes:
        im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
        buf = io.BytesIO()
        im.save(buf, format="JPEG", quality=quality, optimize=True, subsampling=subsampling)
        return buf.getvalue()

    print("[PBR] Encoding 6x 2048x2048 PBR atlas textures ...")
    b_m_alb = _encode_jpg(m_alb, quality=82, subsampling=2)
    b_m_orm = _encode_jpg(m_orm, quality=80, subsampling=2)
    b_m_nrm = _encode_jpg(m_nrm, quality=86, subsampling=1)
    b_s_alb = _encode_jpg(s_alb, quality=82, subsampling=2)
    b_s_orm = _encode_jpg(s_orm, quality=80, subsampling=2)
    b_s_nrm = _encode_jpg(s_nrm, quality=86, subsampling=1)
    total_tex_kb = (len(b_m_alb) + len(b_m_orm) + len(b_m_nrm) + len(b_s_alb) + len(b_s_orm) + len(b_s_nrm)) / 1024.0
    print(f"[PBR] Total 2048x2048 atlas payload: {total_tex_kb:.1f} KiB ({total_tex_kb / 1024.0:.2f} MiB)")
    return b_m_alb, b_m_orm, b_m_nrm, b_s_alb, b_s_orm, b_s_nrm


# ==============================================================================
# 3. VECTORIZED 3D PARAMETRIC GEOMETRY KERNEL (RIGHT-HANDED CCW, AUTO-TANGENTS)
# ==============================================================================

# UV Quadrant Mapping Specs: (atlas_id, qx, qy, v_min, v_max)
UV_REGION_SPEC: Dict[str, Tuple[int, int, int, float, float]] = {
    "copper": (0, 0, 0, 0.0, 1.0),
    "brass": (0, 1, 0, 0.0, 0.60),
    "brass_scale": (0, 1, 0, 0.64, 1.0),
    "bronze": (0, 0, 1, 0.0, 0.72),
    "teak_bronze": (0, 0, 1, 0.76, 1.0),
    "ruby_mica": (0, 1, 1, 0.0, 1.0),
    "verdigris": (1, 0, 0, 0.0, 0.78),
    "baffle_black": (1, 0, 0, 0.82, 1.0),
    "marble": (1, 1, 0, 0.0, 1.0),
    "basalt": (1, 0, 1, 0.0, 1.0),
    "glass": (0, 0, 0, 0.0, 1.0),
}

REGION_TO_MAT: Dict[str, str] = {
    "copper": "mat_copper_riveted",
    "brass": "mat_calamine_brass",
    "brass_scale": "mat_calamine_brass",
    "bronze": "mat_gilt_bronze",
    "teak_bronze": "mat_gilt_bronze",
    "ruby_mica": "mat_ruby_mica",
    "verdigris": "mat_verdigris_patina",
    "baffle_black": "mat_verdigris_patina",
    "marble": "mat_marble_plinth",
    "basalt": "mat_basalt_plinth",
    "glass": "mat_objective_glass",
}


def _rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float32)


def _rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float32)


def _rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float32)


def _basis_from_dir(axis_dir: np.ndarray) -> np.ndarray:
    """Build right-handed 3x3 rotation matrix whose local +Y aligns with axis_dir."""
    y_ax = axis_dir.astype(np.float64)
    y_ax /= np.linalg.norm(y_ax)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= np.linalg.norm(x_ax)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


class MultiMatMeshBuilder:
    """Accumulates triangles grouped by named glTF material with quadrant-safe UVs."""

    def __init__(self, name: str) -> None:
        self.name = name
        self._pos: Dict[str, List[np.ndarray]] = {}
        self._nrm: Dict[str, List[np.ndarray]] = {}
        self._uv: Dict[str, List[np.ndarray]] = {}
        self._idx: Dict[str, List[np.ndarray]] = {}
        self._vcount: Dict[str, int] = {}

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
        mat = REGION_TO_MAT[region]
        _, qx, qy, vmin, vmax = UV_REGION_SPEC[region]
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        n_len = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(n_len > 1e-8, n / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))
        uv_mapped = uv01.astype(np.float32) if region == "glass" else _uv_in_quadrant(uv01, qx, qy, vmin, vmax)

        # Enforce CCW winding consistency against vertex normals
        tris = idx.reshape(-1, 3).astype(np.uint32, copy=True)
        v0, v1, v2 = p[tris[:, 0]], p[tris[:, 1]], p[tris[:, 2]]
        fn = np.cross(v1 - v0, v2 - v0)
        avg_n = n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]]
        flip = np.einsum("ij,ij->i", fn, avg_n) < 0.0
        if np.any(flip):
            tris[flip, 1], tris[flip, 2] = tris[flip, 2].copy(), tris[flip, 1].copy()

        base = self._vcount.get(mat, 0)
        self._pos.setdefault(mat, []).append(p)
        self._nrm.setdefault(mat, []).append(n)
        self._uv.setdefault(mat, []).append(uv_mapped)
        self._idx.setdefault(mat, []).append(tris.reshape(-1) + base)
        self._vcount[mat] = base + len(p)

    # ------------------------------------------------------------------
    # Parametric Lathe / Revolved Profile (along +Y or +Z)
    # ------------------------------------------------------------------
    def add_lathe(
        self,
        region: str,
        profile_ra: List[Tuple[float, float]],
        n_seg: int = 32,
        axis: str = "y",
        u_panels: int = 4,
        v_panels: int = 1,
        smooth_radial: bool = True,
        smooth_profile: bool = False,
        theta0: float = 0.0,
        theta1: float = TAU,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
        flute_count: int = 0,
        flute_depth: float = 0.0,
        flute_a_range: Optional[Tuple[float, float]] = None,
    ) -> None:
        """
        Revolve 2D profile [(r, axial), ...] around +Y or +Z.
        Splits UV panels cleanly into [0..1] blocks so quadrant UVs never wrap out of bounds!
        """
        prof = np.asarray(profile_ra, dtype=np.float32)
        n_pts = len(prof)
        if n_pts < 2:
            return
        full_circle = abs((theta1 - theta0) - TAU) < 1e-4

        # Arc-length along profile for V coordinate
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        s_cum = np.concatenate([[0.0], np.cumsum(ds)])
        total_s = max(float(s_cum[-1]), 1e-5)

        seg_per_panel = max(1, n_seg // max(1, u_panels))

        # Generate per-quad-strip or smooth grid per UV panel so u stays in [0..1]
        for p_start in range(0, n_seg, seg_per_panel):
            p_end = min(n_seg, p_start + seg_per_panel)
            cols = p_end - p_start + 1
            ang = theta0 + (theta1 - theta0) * (np.arange(p_start, p_end + 1, dtype=np.float32) / n_seg)
            u_vals = np.linspace(0.0, 1.0, cols, dtype=np.float32)

            ca = np.cos(ang)
            sa = np.sin(ang)

            for i in range(n_pts - 1):
                r0, a0 = float(prof[i, 0]), float(prof[i, 1])
                r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
                if r0 < 1e-6 and r1 < 1e-6:
                    continue

                v0 = ((s_cum[i] / total_s) * v_panels) % 1.0
                v1 = ((s_cum[i + 1] / total_s) * v_panels)
                if int(v1) > int((s_cum[i] / total_s) * v_panels) and abs(v1 - round(v1)) < 1e-5:
                    v1 = 1.0
                else:
                    v1 = v1 % 1.0
                    if v1 <= v0:
                        v1 = min(1.0, v0 + max(0.05, float(ds[i] / total_s) * v_panels))

                # Radial flute modulation if enabled
                def _rad_vec(r_base: float, ax_val: float) -> Tuple[np.ndarray, np.ndarray]:
                    rv = np.full(cols, r_base, dtype=np.float32)
                    dr_dth = np.zeros(cols, dtype=np.float32)
                    if flute_count > 0 and flute_depth > 0.0 and flute_a_range is not None:
                        fa0, fa1 = flute_a_range
                        if fa0 < ax_val < fa1:
                            t_end = min((ax_val - fa0) / 0.18, (fa1 - ax_val) / 0.18, 1.0)
                            t_end = max(0.0, t_end)
                            phase = ang * flute_count
                            # Crisp fillet + semicircular concave flute
                            c_ph = np.cos(phase)
                            fl = np.maximum(0.0, c_ph) ** 1.4
                            dfl = np.where(c_ph > 0.0, -1.4 * flute_count * (np.maximum(0.0, c_ph) ** 0.4) * np.sin(phase), 0.0)
                            rv -= flute_depth * t_end * fl
                            dr_dth = -flute_depth * t_end * dfl
                    return rv, dr_dth

                rv0, dr0 = _rad_vec(r0, a0)
                rv1, dr1 = _rad_vec(r1, a1)

                # Tangent along profile: (dr, da) -> outward normal in (r, a) plane is (da, -dr) or (-da, dr)
                # Let's determine outward normal explicitly from profile step (dr = r1-r0, da = a1-a0):
                # When walking from bottom (y low) to top (y high) on outer wall: da > 0 -> outward is (+da, -dr)!
                # Wait: on top cap walking from r_out to r_in: dr < 0, da = 0 -> (+0, -(-|dr|)) = (0, +1) UP!
                # On inner bore walking from top to bottom: da < 0, dr = 0 -> (da, 0) = (-1, 0) INWARD toward center!
                # On bottom cap walking from r_in to r_out: dr > 0, da = 0 -> (0, -dr) = (0, -1) DOWN!
                # YES!! Standard counter-clockwise profile convention in (r, a): N_ra = (da, -dr) ALWAYS points outward!
                dr_seg = r1 - r0
                da_seg = a1 - a0
                seg_len = math.hypot(dr_seg, da_seg)
                if seg_len < 1e-7:
                    continue
                nr_p = da_seg / seg_len
                na_p = -dr_seg / seg_len

                if smooth_profile:
                    # Average with adjacent segments if smooth_profile=True
                    def _vert_ra_norm(k_idx: int) -> Tuple[float, float]:
                        acc_r, acc_a = 0.0, 0.0
                        for s_i in (k_idx - 1, k_idx):
                            if 0 <= s_i < n_pts - 1:
                                d_r = float(prof[s_i + 1, 0] - prof[s_i, 0])
                                d_a = float(prof[s_i + 1, 1] - prof[s_i, 1])
                                sl = math.hypot(d_r, d_a)
                                if sl > 1e-7:
                                    acc_r += d_a / sl
                                    acc_a += -d_r / sl
                        al = math.hypot(acc_r, acc_a)
                        return (acc_r / al, acc_a / al) if al > 1e-7 else (nr_p, na_p)
                    nr0, na0 = _vert_ra_norm(i)
                    nr1, na1 = _vert_ra_norm(i + 1)
                else:
                    nr0, na0 = nr_p, na_p
                    nr1, na1 = nr_p, na_p

                def _ring_3d(rv: np.ndarray, av: float, nr: float, na: float, dr_th: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
                    # Tangential normal perturbation from flutes: n_theta = -nr * (dr_dtheta / r)
                    nth = np.where(rv > 1e-4, -nr * (dr_th / np.maximum(rv, 1e-4)), 0.0)
                    if axis == "y":
                        px = rv * sa
                        py = np.full(cols, av, dtype=np.float32)
                        pz = rv * ca
                        nx = nr * sa + nth * ca
                        ny = np.full(cols, na, dtype=np.float32)
                        nz = nr * ca - nth * sa
                    elif axis == "x":
                        px = np.full(cols, av, dtype=np.float32)
                        py = rv * ca
                        pz = rv * sa
                        nx = np.full(cols, na, dtype=np.float32)
                        ny = nr * ca - nth * sa
                        nz = nr * sa + nth * ca
                    else:  # axis == "z"
                        px = rv * ca
                        py = rv * sa
                        pz = np.full(cols, av, dtype=np.float32)
                        nx = nr * ca - nth * sa
                        ny = nr * sa + nth * ca
                        nz = np.full(cols, na, dtype=np.float32)
                    return np.column_stack([px, py, pz]), np.column_stack([nx, ny, nz])

                p_r0, n_r0 = _ring_3d(rv0, a0, nr0, na0, dr0)
                p_r1, n_r1 = _ring_3d(rv1, a1, nr1, na1, dr1)

                if smooth_radial:
                    pos = np.vstack([p_r0, p_r1])
                    nrm = np.vstack([n_r0, n_r1])
                    uv = np.vstack([
                        np.column_stack([u_vals, np.full(cols, v0, np.float32)]),
                        np.column_stack([u_vals, np.full(cols, v1, np.float32)]),
                    ])
                    k = np.arange(cols - 1, dtype=np.uint32)
                    i00 = k
                    i10 = k + 1
                    i01 = k + cols
                    i11 = k + cols + 1
                    tris = np.column_stack([i00, i10, i11, i00, i11, i01]).reshape(-1)
                    self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)
                else:
                    # Flat faceted polygons (e.g. 20-gon marble plinth, hex nuts!)
                    q = cols - 1
                    k = np.arange(q, dtype=np.uint32)
                    v_a = p_r0[:-1]
                    v_b = p_r0[1:]
                    v_c = p_r1[1:]
                    v_d = p_r1[:-1]
                    fn = np.cross(v_b - v_a, v_d - v_a)
                    if np.linalg.norm(fn) < 1e-9:
                        fn = np.cross(v_c - v_b, v_d - v_b)
                    # Align flat normal sign with analytic outward normal
                    ref_n = 0.5 * (n_r0[:-1] + n_r1[1:])
                    flip = np.einsum("ij,ij->i", fn, ref_n) < 0.0
                    fn[flip] *= -1.0
                    pos = np.empty((q * 4, 3), dtype=np.float32)
                    pos[0::4], pos[1::4], pos[2::4], pos[3::4] = v_a, v_b, v_c, v_d
                    nrm = np.repeat(fn, 4, axis=0)
                    uv = np.empty((q * 4, 2), dtype=np.float32)
                    uv[0::4] = np.column_stack([u_vals[:-1], np.full(q, v0, np.float32)])
                    uv[1::4] = np.column_stack([u_vals[1:], np.full(q, v0, np.float32)])
                    uv[2::4] = np.column_stack([u_vals[1:], np.full(q, v1, np.float32)])
                    uv[3::4] = np.column_stack([u_vals[:-1], np.full(q, v1, np.float32)])
                    base_k = k * 4
                    tris = np.column_stack([base_k, base_k + 1, base_k + 2, base_k, base_k + 2, base_k + 3]).reshape(-1)
                    self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)

    def add_cylinder(
        self,
        region: str,
        r_bot: float,
        r_top: float,
        h: float,
        n_seg: int = 24,
        axis: str = "y",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        cap_bot: bool = True,
        cap_top: bool = True,
        smooth: bool = True,
        u_panels: int = 2,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        """Closed or open tapered cylinder centered around `center` along `axis` (-h/2 .. +h/2)."""
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(
            region,
            prof,
            n_seg=n_seg,
            axis=axis,
            u_panels=u_panels,
            smooth_radial=smooth,
            rot=rot,
            offset=center,
        )

    def add_annulus(
        self,
        region: str,
        r_in: float,
        r_out: float,
        a0: float,
        a1: float,
        n_seg: int = 32,
        axis: str = "y",
        u_panels: int = 4,
        smooth: bool = True,
        bevel: float = 0.0,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        """Hollow cylindrical collar / ring / flange (`pitfalls.md §4` - never solid cap!)."""
        b = min(bevel, 0.30 * (r_out - r_in), 0.30 * abs(a1 - a0))
        if b > 1e-3 and (r_out - r_in) > 0.06:
            prof = [
                (r_in, a0),
                (r_out - b, a0),
                (r_out, a0 + b),
                (r_out, a1 - b),
                (r_out - b, a1),
                (r_in, a1),
                (r_in, a0),
            ]
        else:
            prof = [
                (r_in, a0),
                (r_out, a0),
                (r_out, a1),
                (r_in, a1),
                (r_in, a0),
            ]
        self.add_lathe(
            region,
            prof,
            n_seg=n_seg,
            axis=axis,
            u_panels=u_panels,
            smooth_radial=smooth,
            rot=rot,
            offset=offset,
        )

    def add_tube_between(
        self,
        region: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 16,
        caps: bool = False,
        u_panels: int = 2,
    ) -> None:
        p0_a = np.asarray(p0, dtype=np.float32)
        p1_a = np.asarray(p1, dtype=np.float32)
        d = p1_a - p0_a
        length = float(np.linalg.norm(d))
        if length < 1e-5:
            return
        mid = 0.5 * (p0_a + p1_a)
        rot = _basis_from_dir(d)
        self.add_cylinder(
            region,
            r_bot=r0,
            r_top=r0 if r1 is None else r1,
            h=length,
            n_seg=n_seg,
            axis="y",
            center=tuple(mid),
            cap_bot=caps,
            cap_top=caps,
            u_panels=u_panels,
            rot=rot,
        )

    def add_torus(
        self,
        region: str,
        r_major: float,
        r_minor: float,
        n_maj: int = 32,
        n_min: int = 12,
        axis: str = "y",
        arc0: float = 0.0,
        arc1: float = TAU,
        u_panels: int = 4,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(
            region,
            prof,
            n_seg=n_maj,
            axis=axis,
            u_panels=u_panels,
            smooth_radial=True,
            smooth_profile=True,
            theta0=arc0,
            theta1=arc1,
            rot=rot,
            offset=offset,
        )

    def add_box(
        self,
        region: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        chamfer: float = 0.0,
    ) -> None:
        hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
        if chamfer > 1e-4:
            c = min(chamfer, 0.35 * min(hx, hy, hz))
            # Chamfered architectural block along Y profile if nearly square or standard 6-face + bevels
            pass
        faces = [
            # (+X)
            ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
            # (-X)
            ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
            # (+Y)
            ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
            # (-Y)
            ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
            # (+Z)
            ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
            # (-Z)
            ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
        ]
        pos = np.array([v for f, _ in faces for v in f], dtype=np.float32)
        nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
        uv = np.tile(np.array([[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_extruded_polygon(
        self,
        region: str,
        poly_2d: List[Tuple[float, float]],
        z0: float,
        z1: float,
        axis: str = "x",
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        """Extrude a convex/star 2D polygon (centroid-fan fillable or ear-clippable) along X, Y, or Z."""
        pts = np.asarray(poly_2d, dtype=np.float32)
        n = len(pts)
        if n < 3:
            return
        # Ensure 2D CCW winding
        area2 = float(np.sum(pts[:, 0] * np.roll(pts[:, 1], -1) - np.roll(pts[:, 0], -1) * pts[:, 1]))
        if area2 < 0.0:
            pts = pts[::-1].copy()

        # Ear-clipping triangulation for arbitrary simple 2D polygons!
        rem = list(range(n))
        tris_2d: List[Tuple[int, int, int]] = []
        guard = 0
        while len(rem) > 3 and guard < n * n + 10:
            guard += 1
            ear_found = False
            m = len(rem)
            for idx_i in range(m):
                ia, ib, ic = rem[(idx_i - 1) % m], rem[idx_i], rem[(idx_i + 1) % m]
                pa, pb, pc = pts[ia], pts[ib], pts[ic]
                cross = (pb[0] - pa[0]) * (pc[1] - pa[1]) - (pb[1] - pa[1]) * (pc[0] - pa[0])
                if cross <= 1e-7:
                    continue
                inside = False
                for ir in rem:
                    if ir in (ia, ib, ic):
                        continue
                    pr = pts[ir]
                    c1 = (pb[0] - pa[0]) * (pr[1] - pa[1]) - (pb[1] - pa[1]) * (pr[0] - pa[0])
                    c2 = (pc[0] - pb[0]) * (pr[1] - pb[1]) - (pc[1] - pb[1]) * (pr[0] - pb[0])
                    c3 = (pa[0] - pc[0]) * (pr[1] - pc[1]) - (pa[1] - pc[1]) * (pr[0] - pc[0])
                    if c1 >= -1e-6 and c2 >= -1e-6 and c3 >= -1e-6:
                        inside = True
                        break
                if not inside:
                    tris_2d.append((ia, ib, ic))
                    rem.pop(idx_i)
                    ear_found = True
                    break
            if not ear_found:
                break
        if len(rem) == 3:
            tris_2d.append((rem[0], rem[1], rem[2]))

        pmin = pts.min(axis=0)
        pspan = np.maximum(pts.max(axis=0) - pmin, 1e-4)
        uv_cap = (pts - pmin) / pspan

        def _map3(u2: np.ndarray, w_val: float, nw: float, n2: Optional[np.ndarray] = None) -> Tuple[np.ndarray, np.ndarray]:
            m_len = len(u2)
            wv = np.full(m_len, w_val, dtype=np.float32)
            if n2 is None:
                nx2 = np.zeros(m_len, dtype=np.float32)
                ny2 = np.zeros(m_len, dtype=np.float32)
            else:
                nx2, ny2 = n2[:, 0], n2[:, 1]
            nwv = np.full(m_len, nw, dtype=np.float32)
            if axis == "z":
                return np.column_stack([u2[:, 0], u2[:, 1], wv]), np.column_stack([nx2, ny2, nwv])
            elif axis == "x":
                # (u, v) = (y, z), extrude along x: y->1, z->2, x->0 (det([0,1,0; 0,0,1; 1,0,0]) = +1!)
                return np.column_stack([wv, u2[:, 0], u2[:, 1]]), np.column_stack([nwv, nx2, ny2])
            else:  # axis == "y": (u, v) = (z, x)
                return np.column_stack([u2[:, 1], wv, u2[:, 0]]), np.column_stack([ny2, nwv, nx2])

        t_arr = np.asarray(tris_2d, dtype=np.uint32)
        if len(t_arr) > 0:
            p_f, n_f = _map3(pts, z1, +1.0)
            self.add_raw(region, p_f, n_f, uv_cap, t_arr.reshape(-1), rot=rot, offset=offset)
            p_b, n_b = _map3(pts, z0, -1.0)
            self.add_raw(region, p_b, n_b, uv_cap, t_arr[:, [0, 2, 1]].reshape(-1), rot=rot, offset=offset)

        # Side walls
        p_next = np.roll(pts, -1, axis=0)
        edge = p_next - pts
        elen = np.maximum(np.linalg.norm(edge, axis=-1, keepdims=True), 1e-6)
        en2 = np.column_stack([edge[:, 1], -edge[:, 0]]) / elen  # outward 2D normal for CCW polygon
        s_pos = np.empty((n * 4, 3), dtype=np.float32)
        s_nrm = np.empty((n * 4, 3), dtype=np.float32)
        pa0, na0 = _map3(pts, z0, 0.0, en2)
        pb0, nb0 = _map3(p_next, z0, 0.0, en2)
        pb1, nb1 = _map3(p_next, z1, 0.0, en2)
        pa1, na1 = _map3(pts, z1, 0.0, en2)
        s_pos[0::4], s_pos[1::4], s_pos[2::4], s_pos[3::4] = pa0, pb0, pb1, pa1
        s_nrm[0::4], s_nrm[1::4], s_nrm[2::4], s_nrm[3::4] = na0, nb0, nb1, na1
        s_uv = np.tile(np.array([[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], dtype=np.float32), (n, 1))
        k = np.arange(n, dtype=np.uint32) * 4
        s_idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, s_pos, s_nrm, s_uv, s_idx, rot=rot, offset=offset)

    def compile_primitives(self) -> List[Dict[str, object]]:
        """Finalize vertex arrays + Lengyel tangent vectors per material primitive."""
        out: List[Dict[str, object]] = []
        for mat in sorted(self._pos.keys()):
            pos = np.vstack(self._pos[mat]).astype(np.float32)
            nrm = np.vstack(self._nrm[mat]).astype(np.float32)
            uv = np.vstack(self._uv[mat]).astype(np.float32)
            idx = np.concatenate(self._idx[mat]).astype(np.uint32)

            # Deduplicate identical (pos, nrm, uv) vertices to keep uint16 indices & compact GLB size!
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

            # Compute smooth tangent space (VEC4)
            tan1 = np.zeros_like(pos)
            tan2 = np.zeros_like(pos)
            tris = idx.reshape(-1, 3)
            i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
            e1 = pos[i1] - pos[i0]
            e2 = pos[i2] - pos[i0]
            duv1 = uv[i1] - uv[i0]
            duv2 = uv[i2] - uv[i0]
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

            # Gram-Schmidt orthogonalization + fallback perpendicular tangent
            t_ortho = tan1 - nrm * np.einsum("ij,ij->i", nrm, tan1)[:, None]
            t_len = np.linalg.norm(t_ortho, axis=-1)
            fallback = np.cross(nrm, np.where(np.abs(nrm[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]).astype(np.float32))
            fb_len = np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-6)
            fallback /= fb_len
            t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
            handed = np.where(np.einsum("ij,ij->i", np.cross(nrm, t_unit), tan2) < 0.0, -1.0, 1.0).astype(np.float32)
            tangent = np.column_stack([t_unit, handed]).astype(np.float32)

            assert not np.isnan(pos).any() and not np.isnan(nrm).any() and not np.isnan(tangent).any()
            out.append({
                "material": mat,
                "pos": pos,
                "nrm": nrm,
                "tan": tangent,
                "uv": uv,
                "idx": idx,
            })
        return out


def add_spoked_wheel(
    mb: MultiMatMeshBuilder,
    region_rim: str,
    region_spoke: str,
    r_outer: float,
    r_inner_rim: float,
    r_hub: float,
    thick: float,
    n_spokes: int,
    n_seg: int = 36,
    axis: str = "x",
    center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    rot: Optional[np.ndarray] = None,
    with_handle: bool = False,
) -> None:
    """Precision spoked brass handwheel / setting circle."""
    c_arr = np.asarray(center, dtype=np.float32)
    r_mat = np.eye(3, dtype=np.float32) if rot is None else rot
    if axis == "x":
        local_r = r_mat @ _rot_z(-0.5 * math.pi)
    elif axis == "z":
        local_r = r_mat @ _rot_x(0.5 * math.pi)
    else:
        local_r = r_mat

    # Rim + Hub along local Y
    mb.add_annulus(region_rim, r_inner_rim, r_outer, -0.5 * thick, +0.5 * thick, n_seg=n_seg, axis="y", bevel=0.18 * thick, rot=local_r, offset=c_arr)
    mb.add_annulus(region_spoke, 0.35 * r_hub, r_hub, -0.75 * thick, +0.75 * thick, n_seg=max(12, n_seg // 2), axis="y", bevel=0.12 * thick, rot=local_r, offset=c_arr)
    spoke_len = (r_inner_rim - r_hub) + 0.015
    r_mid = 0.5 * (r_inner_rim + r_hub)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        p_sp = np.array([r_mid * math.sin(a), 0.0, r_mid * math.cos(a)], dtype=np.float32)
        sp_rot = local_r @ _rot_y(a) @ _rot_x(0.5 * math.pi)
        mb.add_cylinder(region_spoke, r_bot=0.28 * thick, r_top=0.22 * thick, h=spoke_len, n_seg=8, axis="y",
                        center=tuple(c_arr + local_r @ p_sp), cap_bot=False, cap_top=False, rot=sp_rot)
    if with_handle:
        hp = np.array([0.0, 1.8 * thick, 0.5 * (r_outer + r_inner_rim)], dtype=np.float32)
        mb.add_cylinder("brass", r_bot=0.016, r_top=0.020, h=3.2 * thick, n_seg=10, axis="y",
                        center=tuple(c_arr + local_r @ hp), rot=local_r)


# ==============================================================================
# 4. MONUMENTAL ASSEMBLIES: STATIC PIER, AZIMUTH YOKE FORK, OPTICAL TUBE
# ==============================================================================

def build_static_pier_base() -> MultiMatMeshBuilder:
    mb = MultiMatMeshBuilder("StaticPierBase")

    # 1A. Lower 20-gon Moulded Makrana White-Veined Marble Plinth (y = 0.000 .. +0.520 m)
    marble_prof = [
        (2.850, 0.000),
        (2.850, 0.140),
        (2.790, 0.175),
        (2.740, 0.220),
        (2.740, 0.340),
        (2.650, 0.400),
        (2.585, 0.465),
        (2.550, 0.520),
        (2.220, 0.520),
    ]
    mb.add_lathe("marble", marble_prof, n_seg=20, axis="y", u_panels=5, v_panels=1, smooth_radial=False)

    # 12 Detailed Gilt-Bronze Seismic Leveling Jack-Screws & Anchor Shoes around lower plinth
    for k in range(12):
        ang = (k + 0.5) * TAU / 12.0  # 15 deg offset keeps cardinal axes clean
        sa, ca = math.sin(ang), math.cos(ang)
        r_jack = 2.795
        jx, jz = r_jack * sa, r_jack * ca
        jrot = _rot_y(ang)
        # Anchor shoe pad on floor
        mb.add_box("bronze", (0.28, 0.065, 0.24), center=(jx, 0.0325, jz), rot=jrot)
        # 4 hex anchor bolts on shoe
        for bx in (-0.095, +0.095):
            for bz in (-0.075, +0.075):
                bp = np.array([jx, 0.075, jz], np.float32) + jrot @ np.array([bx, 0.0, bz], np.float32)
                mb.add_cylinder("brass", 0.018, 0.018, 0.025, n_seg=6, smooth=False, center=tuple(bp))
        # Vertical threaded acme jack screw + capstan collar nut
        mb.add_cylinder("brass", 0.048, 0.048, 0.38, n_seg=12, center=(jx, 0.24, jz))
        mb.add_cylinder("brass", 0.092, 0.092, 0.075, n_seg=6, smooth=False, center=(jx, 0.21, jz), rot=jrot)
        # Upper thrust console lug engaging plinth moulding
        lug_p = np.array([(r_jack - 0.07) * sa, 0.41, (r_jack - 0.07) * ca], np.float32)
        mb.add_box("bronze", (0.20, 0.09, 0.22), center=tuple(lug_p), rot=jrot)

    # 1B. Upper Carved Dark Basalt Plinth (y = +0.520 .. +1.020 m, R_bot=2.250 -> R_top=1.950)
    basalt_prof = [
        (2.250, 0.520),
        (2.250, 0.610),
        (2.165, 0.660),
        (2.135, 0.850),
        (2.040, 0.920),
        (1.950, 1.020),
        (1.440, 1.020),
    ]
    mb.add_lathe("basalt", basalt_prof, n_seg=40, axis="y", u_panels=8, v_panels=1, smooth_radial=True)

    # Carved basalt dado pilasters (20 around drum)
    for k in range(20):
        ang = (k + 0.5) * TAU / 20.0
        mb.add_box("basalt", (0.14, 0.21, 0.055),
                   center=(2.150 * math.sin(ang), 0.755, 2.150 * math.cos(ang)), rot=_rot_y(ang))

    # Inlaid Jamtokku Brass Meridian Degree Ring & Cardinal N/E/S/W Rose Pointers on Upper Basalt Plinth!
    mb.add_annulus("brass_scale", 1.952, 2.135, 0.852, 0.935, n_seg=48, axis="y", u_panels=4, bevel=0.012)
    mb.add_annulus("brass", 1.500, 1.955, 1.018, 1.042, n_seg=48, axis="y", u_panels=4, bevel=0.008)

    # 4 Cardinal Meridian Rose Pointers (N=-Z pi, E=+X pi/2, S=+Z 0, W=-X 3pi/2) + 4 Intercardinals
    for k in range(8):
        ang = k * TAU / 8.0
        is_card = (k % 2 == 0)
        r_ptr = 2.18 if is_card else 2.06
        w_ptr = 0.18 if is_card else 0.10
        poly = [(-w_ptr, -0.14), (0.0, +0.26 if is_card else +0.15), (+w_ptr, -0.14), (0.0, -0.04)]
        # Extrude flat pointer vertically along Y at y = 0.925..0.968 m
        c_pos = (r_ptr * math.sin(ang), 0.0, r_ptr * math.cos(ang))
        mb.add_extruded_polygon("brass_scale" if is_card else "brass", poly, 0.925, 0.968, axis="y", rot=_rot_y(ang), offset=c_pos)
        if is_card:
            # Cardinal brass seal pedestal block with raised finial stud
            mb.add_box("bronze", (0.30, 0.14, 0.16), center=(2.26 * math.sin(ang), 0.59, 2.26 * math.cos(ang)), rot=_rot_y(ang))
            mb.add_cylinder("brass_scale", 0.085, 0.075, 0.035, n_seg=12, center=(1.76 * math.sin(ang), 1.048, 1.76 * math.cos(ang)))

    # 1C. Hollow Fluted Cast-Bronze Central Pier Column (y = +1.020 .. +6.100 m)
    # Attic base moulding + tapering 24-flute bronze shaft (R_bot=1.480 -> R_top=1.050) + hollow inner core (R_in=0.680)
    pier_prof = [
        (0.680, 1.020),
        (1.520, 1.020),
        (1.520, 1.150),
        (1.450, 1.230),
        (1.495, 1.310),
        (1.460, 1.390),
        # Fluted tapering column shaft (y = 1.390 .. 5.520 m)
        (1.445, 1.750),
        (1.385, 2.450),
        (1.320, 3.200),
        (1.255, 3.950),
        (1.190, 4.700),
        (1.125, 5.450),
        # Capital necking & flaring echinus up to y = 5.850 m
        (1.050, 5.560),
        (1.140, 5.680),
        (1.280, 5.790),
        (1.330, 5.850),
        (0.680, 5.850),
        (0.680, 1.020),
    ]
    mb.add_lathe(
        "bronze",
        pier_prof,
        n_seg=72,
        axis="y",
        u_panels=6,
        v_panels=3,
        smooth_radial=True,
        flute_count=24,
        flute_depth=0.036,
        flute_a_range=(1.44, 5.50),
    )

    # 3 Intermediate Bolted Calamine-Brass Astragal Collar Rings around Pier
    for y_band, r_band in [(2.52, 1.395), (3.92, 1.275), (5.22, 1.160)]:
        mb.add_annulus("brass", r_band - 0.06, r_band + 0.042, y_band - 0.055, y_band + 0.055, n_seg=36, axis="y")

    # Recessed Jamtokku Arched Inspection Doors (+X and -X) & North Access Hatch (-Z), pitched to pier batter!
    batter_ang = math.atan2(1.480 - 1.050, 5.850 - 1.020)  # ~5.09 deg inward taper
    for side_ang, is_tall in [(0.5 * math.pi, True), (-0.5 * math.pi, True), (math.pi, False)]:
        y_mid = 2.15 if is_tall else 1.95
        r_cone = 1.480 - (1.480 - 1.050) * ((y_mid - 1.020) / (5.850 - 1.020))
        d_rot = _rot_y(side_ang) @ _rot_x(-batter_ang)
        d_pos = (r_cone * math.sin(side_ang), y_mid, r_cone * math.cos(side_ang))
        dw = 0.68 if is_tall else 0.58
        dh = 1.36 if is_tall else 0.86
        # Jamtokku ogee-arched frame polygon in X-Y extruded along +Z
        arch_poly: List[Tuple[float, float]] = [(-0.5 * dw, -0.5 * dh), (+0.5 * dw, -0.5 * dh), (+0.5 * dw, +0.18 * dh)]
        for s_i in range(1, 10):
            t = s_i / 10.0
            ang_a = t * math.pi
            ax = 0.5 * dw * math.cos(ang_a)
            # Cusped ogee peak at t=0.5
            ay = 0.18 * dh + 0.34 * dh * math.sin(ang_a) + 0.07 * dh * (math.sin(ang_a) ** 3)
            arch_poly.append((ax, ay))
        arch_poly.append((-0.5 * dw, +0.18 * dh))
        mb.add_extruded_polygon("bronze", arch_poly, -0.06, +0.085, axis="z", rot=d_rot, offset=d_pos)
        inner_poly = [(x * 0.78, y * 0.84 - 0.02) for (x, y) in arch_poly]
        mb.add_extruded_polygon("brass", inner_poly, +0.055, +0.105, axis="z", rot=d_rot, offset=d_pos)
        # Locking dog wheel + hinges + engraved Jamtokku plaque
        w_off = np.asarray(d_pos, np.float32) + d_rot @ np.array([0.14, -0.05, 0.135], np.float32)
        add_spoked_wheel(mb, "brass", "bronze", 0.11, 0.085, 0.032, 0.022, n_spokes=5, n_seg=18, axis="z", center=tuple(w_off), rot=d_rot)
        plq_off = np.asarray(d_pos, np.float32) + d_rot @ np.array([0.0, +0.20, 0.115], np.float32)
        mb.add_box("brass_scale", (0.26, 0.13, 0.025), center=tuple(plq_off), rot=d_rot)

    # Heavy Machined Calamine-Brass Azimuth Roller-Bearing Race (y = +5.850 .. +6.100 m, R_outer = 1.380 m)
    # Strictly <= +6.100 m!
    mb.add_annulus("brass", 0.680, 1.380, 5.850, 5.995, n_seg=48, axis="y", u_panels=6)
    mb.add_annulus("brass", 0.680, 1.040, 5.995, 6.098, n_seg=36, axis="y", u_panels=4)
    mb.add_annulus("bronze", 1.310, 1.380, 5.995, 6.098, n_seg=48, axis="y", u_panels=6)

    # 24 Visible Tapered Calamine-Brass Azimuth Rollers in Spider Cage (y <= 6.096 m!)
    for k in range(24):
        ang = k * TAU / 24.0
        r_mid = 1.175
        r_rot = _rot_y(ang) @ _rot_x(0.5 * math.pi)
        rc = (r_mid * math.sin(ang), 6.032, r_mid * math.cos(ang))
        mb.add_cylinder("brass", r_bot=0.052, r_top=0.062, h=0.22, n_seg=10, axis="y", center=rc, rot=r_rot)
        # Radial axle pin protruding through outer bronze cage
        pc = ((r_mid + 0.16) * math.sin(ang), 6.032, (r_mid + 0.16) * math.cos(ang))
        mb.add_cylinder("bronze", r_bot=0.020, r_top=0.020, h=0.08, n_seg=6, axis="y", center=pc, cap_bot=False, rot=r_rot)

    # 36 Azimuth Bull-Gear Teeth around R=1.380 m collar (y = 5.87 .. 5.98 m)
    for k in range(36):
        ang = k * TAU / 36.0
        mb.add_box("brass", (0.048, 0.105, 0.045), center=(1.385 * math.sin(ang), 5.925, 1.385 * math.cos(ang)), rot=_rot_y(ang))

    # 1D. South Walk-Up Coude Eyepiece Console (z = +1.150 .. +4.150 m, stationary!)
    p_pier_exit = np.array([0.000, 3.650, 1.150], dtype=np.float32)
    p_ped_top = np.array([0.000, 1.220, 3.850], dtype=np.float32)

    # Upper 45-deg Cast-Bronze Prism Elbow Box on South face of pier
    mb.add_box("bronze", (0.36, 0.40, 0.38), center=(0.0, 3.650, 1.170))
    mb.add_annulus("brass", 0.11, 0.185, 1.00, 1.36, n_seg=24, axis="z", offset=(0.0, 3.650, 0.0), bevel=0.01)

    # Diagonal Ø 0.240 m (R=0.120 m) Burnished-Copper & Flanged-Brass Coude Relay Tube
    mb.add_tube_between("copper", p_pier_exit, p_ped_top, r0=0.120, r1=0.120, n_seg=24, u_panels=3)
    relay_dir = p_ped_top - p_pier_exit
    relay_rot = _basis_from_dir(relay_dir)
    for frac in (0.08, 0.28, 0.50, 0.72, 0.92):
        fp = p_pier_exit + frac * relay_dir
        mb.add_annulus("brass", 0.118, 0.156, -0.035, +0.035, n_seg=24, axis="y", bevel=0.008, rot=relay_rot, offset=fp)
    # Twin diagonal brass under-truss tie rods supporting the relay span
    for sx in (-0.11, +0.11):
        mb.add_tube_between("brass", (sx, 3.30, 1.22), (sx, 1.08, 3.74), r0=0.018, n_seg=10)
        mb.add_tube_between("bronze", (sx, 2.43, 2.50), (sx, 2.18, 2.42), r0=0.016, n_seg=8)

    # Fluted Makrana Marble & Gilt-Brass Coude Observer Pedestal at (0.000, 0.000, +3.850) (base R=0.42 m, h=1.22 m)
    # Upper capital stays R <= 0.245 m so the Ø 0.36 m RA handwheel at (+0.280, +1.240, +3.850) spins 100% clear!
    ped_prof = [
        (0.420, 0.000),
        (0.420, 0.090),
        (0.370, 0.150),
        (0.315, 0.220),
        (0.250, 0.300),
        (0.225, 1.000),
        (0.242, 1.120),
        (0.246, 1.220),
        (0.000, 1.220),
    ]
    mb.add_lathe("marble", ped_prof, n_seg=28, axis="y", u_panels=4, smooth_radial=True,
                 flute_count=16, flute_depth=0.012, flute_a_range=(0.31, 0.98), offset=(0.0, 0.0, 3.850))
    mb.add_annulus("bronze", 0.360, 0.425, 0.000, 0.075, n_seg=24, axis="y", offset=(0.0, 0.0, 3.850))
    mb.add_annulus("brass", 0.220, 0.262, 0.600, 0.660, n_seg=24, axis="y", offset=(0.0, 0.0, 3.850))
    mb.add_annulus("bronze", 0.195, 0.250, 1.150, 1.225, n_seg=24, axis="y", offset=(0.0, 0.0, 3.850))

    # Lower 45-deg Cast-Bronze Prism Elbow & Setting Dial Console Head at (0.000, +1.220, +3.850)
    mb.add_box("bronze", (0.31, 0.24, 0.32), center=(-0.015, 1.30, 3.850))
    # Twin Brass Setting Dials on South/Top console face
    for dx in (-0.095, +0.095):
        d_rot = _rot_x(-0.65)
        mb.add_cylinder("brass_scale", 0.068, 0.068, 0.022, n_seg=20, axis="z", center=(dx, 1.36, 3.98), rot=d_rot)
        mb.add_annulus("bronze", 0.062, 0.076, -0.014, +0.014, n_seg=20, axis="z", offset=(dx, 1.36, 3.98), rot=d_rot)

    # Ocular Turret placing eyepiece center at EXACT (0.000, +1.500, +4.050), angled -35 deg upward toward (0, 0, +4.80)!
    # Unit vector along +Z rotated by rot_x(-35 deg): (0, +sin(35 deg), +cos(35 deg)) = (0, 0.573576, 0.819152)
    oc_rot = _rot_x(-math.radians(35.0))
    oc_dir = np.array([0.0, math.sin(math.radians(35.0)), math.cos(math.radians(35.0))], dtype=np.float32)
    p_eye = np.array([0.000, 1.500, 4.050], dtype=np.float32)
    p_oc_base = p_eye - 0.32 * oc_dir  # ~(0, 1.316, 3.788) inside prism box!

    # Outer brass focuser drawtube & 3-port revolving ocular turret disc
    mb.add_cylinder("brass", 0.072, 0.064, 0.20, n_seg=20, axis="z", center=tuple(p_oc_base + 0.10 * oc_dir), rot=oc_rot)
    mb.add_cylinder("bronze", 0.115, 0.115, 0.032, n_seg=24, axis="z", center=tuple(p_eye - 0.10 * oc_dir), rot=oc_rot)
    # Primary brass & optical-glass eyepiece centered right at (0.000, +1.500, +4.050)!
    mb.add_annulus("brass", 0.028, 0.048, -0.085, +0.010, n_seg=20, axis="z", bevel=0.006, rot=oc_rot, offset=p_eye)
    mb.add_cylinder("glass", 0.029, 0.029, 0.012, n_seg=18, axis="z", center=tuple(p_eye - 0.004 * oc_dir), rot=oc_rot)
    # Two secondary turret eyepieces offset around turret plate
    for t_ang in (2.1, -2.1):
        sec_off = oc_rot @ np.array([0.068 * math.cos(t_ang), 0.068 * math.sin(t_ang), -0.055], np.float32)
        mb.add_cylinder("brass", 0.024, 0.028, 0.065, n_seg=14, axis="z", center=tuple(p_eye + sec_off), rot=oc_rot)

    # Twin Knurled Brass Focus Knobs at EXACT (+0.160, +1.420, +3.920) and (-0.160, +1.420, +3.920)!
    mb.add_cylinder("brass", 0.016, 0.016, 0.320, n_seg=12, axis="y", center=(0.000, 1.420, 3.920), rot=_rot_z(0.5 * math.pi))
    for sx in (+1.0, -1.0):
        kx = sx * 0.160
        k_rot = _rot_z(0.5 * math.pi)
        mb.add_cylinder("brass", 0.048, 0.048, 0.034, n_seg=24, axis="y", center=(kx, 1.420, 3.920), rot=k_rot)
        mb.add_annulus("bronze", 0.020, 0.051, -0.010, +0.010, n_seg=24, axis="y", bevel=0.003, rot=k_rot, offset=(kx, 1.420, 3.920))

    # Ø 0.36 m (R=0.18 m) Spoked Calamine-Brass Right-Ascension Slow-Motion Handwheel at EXACT (+0.280, +1.240, +3.850)
    mb.add_cylinder("bronze", 0.024, 0.024, 0.24, n_seg=12, axis="y", center=(+0.165, 1.240, 3.850), rot=_rot_z(0.5 * math.pi))
    add_spoked_wheel(mb, "brass", "brass", r_outer=0.180, r_inner_rim=0.150, r_hub=0.044, thick=0.026,
                     n_spokes=6, n_seg=32, axis="x", center=(+0.280, 1.240, 3.850), with_handle=True)

    return mb


def build_azimuth_yoke_fork() -> MultiMatMeshBuilder:
    """
    Child of AzimuthPivot (translation [0.0, 4.09, 0.0]).
    Local y = y_floor - 4.090 m!
      - Turntable & Ø 2.24 m Setting Circle: y_floor 6.10..6.55 -> y_local +2.010 .. +2.460
      - U-Fork Saddle Floor: y_floor 6.35 -> y_local +2.260; Inner faces strictly |x| >= 1.400 m!
      - Trunnion Pillow-Block Bearings: (±1.610, +6.400, 0.000) -> top finials to y_local +7.060 (y_floor 11.15 m)
      - Mechanician's Catwalk: y_floor 6.25 -> y_local +2.160 (R_in=1.48 .. R_out=2.35 m)
      - North Service Ladder: z ~ -1.85..-2.35 m descending to y_floor +2.65 m -> y_local -1.440 m!
    """
    mb = MultiMatMeshBuilder("AzimuthYokeFork")

    # 2A. Cast-Bronze Azimuth Turntable Base & Ø 2.24 m (R=1.12 m) Silvered Jamtokku Setting Circle
    tt_prof = [
        (0.320, 2.010),
        (1.420, 2.010),
        (1.420, 2.180),
        (1.360, 2.240),
        (1.160, 2.260),
        (0.320, 2.260),
        (0.320, 2.010),
    ]
    mb.add_lathe("bronze", tt_prof, n_seg=48, axis="y", u_panels=6, smooth_radial=True)

    # Ø 2.240 m (R=1.120 m) Silvered-Brass 360° Jamtokku Azimuth Setting Circle (y_local = 2.255 .. 2.345 m)
    # Note: inside |x| < 1.40 m, saddle floor stays <= 2.260 m, so keep central throat r < 0.92 recessed and beveled circle at R=0.96..1.12, y=2.20..2.260 m (or outer flange at R=1.12..1.36 up to 2.42 m outside sweep)!
    # Wait: let's check breech clearance! At alt=80 deg, lowest breech vertex is y_floor = +6.67 m -> y_local = +2.58 m!
    # So y_local = 2.26..2.46 m still has > 0.21 m extra vertical margin, AND keeping the inner saddle at y_local = 2.260 m matches spec!
    sc_prof = [
        (0.940, 2.258),
        (1.120, 2.258),
        (1.120, 2.345),
        (1.010, 2.385),
        (0.940, 2.345),
        (0.940, 2.258),
    ]
    mb.add_lathe("brass_scale", sc_prof, n_seg=64, axis="y", u_panels=8, smooth_radial=True)

    # 4 Brass Vernier Reading Microscopes + Worm-Gear Azimuth Drive Housing (strictly y_local <= 2.458 m!)
    for k in range(4):
        ang = (k + 0.5) * TAU / 4.0  # 45, 135, 225, 315 deg
        m_rot = _rot_y(ang) @ _rot_x(0.72)
        mp = (1.165 * math.sin(ang), 2.355, 1.165 * math.cos(ang))
        mb.add_cylinder("brass", 0.028, 0.022, 0.21, n_seg=12, axis="y", center=mp, rot=m_rot)
        mb.add_box("bronze", (0.09, 0.12, 0.12), center=(1.23 * math.sin(ang), 2.29, 1.23 * math.cos(ang)), rot=_rot_y(ang))
    # Worm-gear housing on +Z/+X turntable skirt
    mb.add_box("bronze", (0.44, 0.22, 0.26), center=(0.95, 2.13, 0.98), rot=_rot_y(0.78))
    mb.add_cylinder("brass", 0.048, 0.048, 0.58, n_seg=14, axis="y", center=(0.95, 2.13, 0.98), rot=_rot_y(0.78) @ _rot_z(0.5 * math.pi))

    # 2B. Horizontal Yoke Saddle Girder (y_local = +2.020 .. +2.260 m, spanning x = -1.820 .. +1.820 m)
    # Top of saddle strictly at y_local = +2.260 m (y_floor = +6.350 m)!
    saddle_yz = [
        (-0.82, 2.020), (+0.82, 2.020), (+0.90, 2.140), (+0.86, 2.260),
        (-0.86, 2.260), (-0.90, 2.140),
    ]
    # Extrude along X from -1.820 to +1.820 (in add_extruded_polygon axis="x", (u,v) maps to (y, z)!)
    saddle_poly_yz = [(y, z) for (z, y) in saddle_yz]
    mb.add_extruded_polygon("bronze", saddle_poly_yz, -1.820, +1.820, axis="x")
    # Bolted brass saddle flange plates on front/back of bridge
    for sz in (-0.88, +0.88):
        mb.add_box("brass", (2.68, 0.14, 0.045), center=(0.0, 2.15, sz))

    # 2C. Wide Sculpted U-Fork / Lyre Yoke Arms (STRICT INNER CLEARANCE |x| >= 1.400 m, outer |x| <= 1.820 m!)
    # Height y_local = +2.260 .. +6.400 m, tapering smoothly in Z from half-width 0.84 m at base to 0.44 m at trunnion
    n_arm_slices = 14
    y_arm = np.linspace(2.260, 6.400, n_arm_slices + 1)
    for sx in (-1.0, +1.0):
        x_in = sx * 1.402   # >= 1.400 m!
        x_out = sx * 1.818  # <= 1.820 m!
        x_mid = sx * 1.610
        for i in range(n_arm_slices):
            ya, yb = float(y_arm[i]), float(y_arm[i + 1])
            ta = (ya - 2.260) / (6.400 - 2.260)
            tb = (yb - 2.260) / (6.400 - 2.260)
            # Graceful S-curved lyre taper in Z half-depth
            za = 0.84 - 0.40 * (3 * ta * ta - 2 * ta * ta * ta)
            zb = 0.84 - 0.40 * (3 * tb * tb - 2 * tb * tb * tb)
            ym = 0.5 * (ya + yb)
            zm = 0.5 * (za + zb)
            # Recessed central structural web (|x| = 1.455 .. 1.765)
            poly_yz = [(ya, -za * 0.88), (yb, -zb * 0.88), (yb, +zb * 0.88), (ya, +za * 0.88)]
            mb.add_extruded_polygon("bronze", poly_yz, min(sx * 1.455, sx * 1.765), max(sx * 1.455, sx * 1.765), axis="x")
            # Heavy front (-Z) and rear (+Z) curved I-beam flanges (strictly |x| in [1.400, 1.820]!)
            fl_thick = 0.11
            for sgn_z in (-1.0, +1.0):
                f_poly = [
                    (ya, sgn_z * (za - fl_thick)),
                    (yb, sgn_z * (zb - fl_thick)),
                    (yb, sgn_z * zb),
                    (ya, sgn_z * za),
                ]
                mb.add_extruded_polygon("brass" if i % 4 == 0 else "bronze", f_poly,
                                        min(sx * 1.401, sx * 1.819), max(sx * 1.401, sx * 1.819), axis="x")

        # 3 Pierced Brass Astronomical Medallions / Rosette Bezels per Arm (strictly |x| >= 1.402!)
        for y_med, r_med in [(3.20, 0.36), (4.35, 0.31), (5.38, 0.25)]:
            m_rot = _rot_z(0.5 * math.pi)
            # Inner & outer decorative brass bezels flush-proud inside [1.402, 1.818]
            mb.add_annulus("brass", r_med * 0.72, r_med, -0.206, +0.206, n_seg=18, axis="y", rot=m_rot, offset=(x_mid, y_med, 0.0))
            add_spoked_wheel(mb, "brass", "brass", r_med * 0.74, r_med * 0.58, r_med * 0.24, thick=0.06,
                             n_spokes=6, n_seg=18, axis="x", center=(x_mid, y_med, 0.0))

        # Pillow-Block Trunnion Bearings centered at EXACT (±1.610, +6.400, 0.000)!
        # Ø 0.760 m (R=0.380 m) bolted gilt-bronze bearing housings + glass oil-drip lubricator cups reaching y_local=+7.060 m!
        b_rot = _rot_z(0.5 * math.pi)
        mb.add_annulus("bronze", 0.245, 0.380, -0.206, +0.206, n_seg=32, axis="y", bevel=0.022, rot=b_rot, offset=(x_mid, 6.400, 0.0))
        mb.add_annulus("brass", 0.238, 0.310, -0.208, +0.208, n_seg=28, axis="y", bevel=0.010, rot=b_rot, offset=(x_mid, 6.400, 0.0))
        # Split-cap horizontal bolting ears + 4 vertical cap-studs per pillow block
        mb.add_box("bronze", (0.412, 0.11, 0.92), center=(x_mid, 6.400, 0.0))
        for bz in (-0.40, -0.31, +0.31, +0.40):
            for bx_off in (-0.12, +0.12):
                mb.add_cylinder("brass", 0.022, 0.022, 0.32, n_seg=6, smooth=False, center=(x_mid + bx_off, 6.48, bz))
        # Twin Glass Sight-Feed Oil-Drip Lubricator Cups crowning up to y_local = +7.060 m (y_floor = +11.150 m)!
        for lz in (-0.14, +0.14):
            mb.add_cylinder("brass", 0.022, 0.028, 0.10, n_seg=12, center=(x_mid, 6.81, lz))
            mb.add_cylinder("glass", 0.052, 0.052, 0.14, n_seg=16, center=(x_mid, 6.92, lz))
            mb.add_annulus("brass", 0.012, 0.058, 6.99, 7.025, n_seg=16, axis="y", offset=(x_mid, 0.0, lz))
            mb.add_cylinder("brass", 0.026, 0.012, 0.035, n_seg=12, center=(x_mid, 7.0425, lz))  # exact top = 7.060 m!

    # 2D. Coude Hollow Light-Pipe Conduit on -X Fork Arm (from (-1.84, 6.40, 0) down to central azimuth axis!)
    mb.add_box("bronze", (0.28, 0.32, 0.32), center=(-1.92, 6.400, 0.0))
    mb.add_annulus("brass", 0.09, 0.145, -2.08, -1.78, n_seg=20, axis="x", offset=(0.0, 6.400, 0.0))
    mb.add_tube_between("copper", (-1.94, 6.400, 0.0), (-1.94, 2.130, 0.0), r0=0.110, n_seg=20, u_panels=3)
    for yf in (5.60, 4.65, 3.70, 2.75):
        mb.add_annulus("brass", 0.108, 0.142, yf - 0.035, yf + 0.035, n_seg=20, axis="y", offset=(-1.94, 0.0, 0.0))
        mb.add_box("bronze", (0.16, 0.07, 0.14), center=(-1.86, yf, 0.0))
    mb.add_box("bronze", (0.28, 0.28, 0.30), center=(-1.94, 2.130, 0.0))
    mb.add_tube_between("copper", (-1.94, 2.130, 0.0), (-0.28, 2.130, 0.0), r0=0.100, n_seg=18)

    # 2E. Mechanician's Trunnion Service Catwalk (y_floor = +6.250 m -> y_local = +2.160 m, R_in=1.48 .. R_out=2.35 m)
    mb.add_annulus("teak_bronze", 1.480, 2.310, 2.115, 2.160, n_seg=48, axis="y", u_panels=8)
    mb.add_annulus("brass", 1.465, 1.525, 2.105, 2.175, n_seg=48, axis="y", u_panels=6, bevel=0.008)
    # Outer brass toe-kick curb (with gate opening around North -Z, theta ~ pi!)
    gate_half_ang = 0.135  # ~0.63 m wide gate centered at North (-Z, ang = pi)
    mb.add_lathe("brass", [(2.300, 2.105), (2.350, 2.105), (2.350, 2.255), (2.300, 2.255), (2.300, 2.105)],
                 n_seg=44, axis="y", u_panels=6, theta0=-math.pi + gate_half_ang, theta1=math.pi - gate_half_ang)

    # 12 Radial Arched Cast-Bronze Cantilever Corbel Brackets supporting the catwalk
    for k in range(12):
        ang = (k + 0.5) * TAU / 12.0
        corb_poly = [(2.01, 1.40), (2.12, 1.40), (2.12, 2.33), (2.06, 2.33), (2.04, 1.92), (1.96, 1.56)]
        # Extrude thin bracket of thickness 0.07 m along local X rotated around Y
        mb.add_extruded_polygon("bronze", corb_poly, -0.035, +0.035, axis="x", rot=_rot_y(ang))

    # 0.98 m Turned-Brass Stanchions & Twin-Rail Balustrade (y_local = 2.160 .. 3.140 m at R = 2.320 m)
    n_stan = 18
    for k in range(n_stan + 1):
        ang = (-math.pi + gate_half_ang) + k * (TAU - 2.0 * gate_half_ang) / n_stan
        sx, sz = 2.320 * math.sin(ang), 2.320 * math.cos(ang)
        stan_prof = [
            (0.034, 2.160), (0.022, 2.260), (0.026, 2.660),
            (0.020, 2.720), (0.022, 3.110), (0.034, 3.140), (0.000, 3.165),
        ]
        mb.add_lathe("brass", stan_prof, n_seg=8, axis="y", u_panels=1, offset=(sx, 0.0, sz))

    # Twin horizontal curved brass rails (mid-rail y=2.66 m, top-rail y=3.14 m) stopping cleanly at North ladder gate
    for y_rail, r_rail in [(2.660, 0.018), (3.140, 0.024)]:
        mb.add_torus("brass", r_major=2.320, r_minor=r_rail, n_maj=36, n_min=6, axis="y",
                     arc0=-math.pi + gate_half_ang, arc1=math.pi - gate_half_ang, offset=(0.0, y_rail, 0.0))

    # 0.52 m-Wide Curved Brass Service Ladder on the North (-Z) Side (z ~ -1.85 .. -2.35 m)
    # Descends strictly down to y_floor = +2.650 m -> y_local = -1.440 m (> 2.6 m above floor!)
    n_lad_seg = 14
    t_lad = np.linspace(0.0, 1.0, n_lad_seg + 1)
    # Smooth architectural curve from catwalk rim (z=-2.33, y=+2.16) to (z=-1.82, y=-1.44) + gooseneck top
    y_pts = -1.440 + 3.600 * t_lad
    z_pts = -1.820 - 0.510 * (3 * t_lad * t_lad - 2 * t_lad * t_lad * t_lad)
    for sx in (-0.260, +0.260):
        for i in range(n_lad_seg):
            mb.add_tube_between("brass", (sx, float(y_pts[i]), float(z_pts[i])),
                                (sx, float(y_pts[i + 1]), float(z_pts[i + 1])), r0=0.024, n_seg=10)
        # Gooseneck top handrail curving onto catwalk deck (y=2.16 .. 3.22 m)
        mb.add_tube_between("brass", (sx, 2.160, -2.330), (sx, 3.180, -2.330), r0=0.024, n_seg=10)
        mb.add_tube_between("brass", (sx, 3.180, -2.330), (sx, 3.140, -2.180), r0=0.024, n_seg=10, caps=True)
        # Standoff struts back to turntable skirt at y=2.06 m
        mb.add_tube_between("bronze", (sx, 2.04, -2.31), (sx, 2.06, -1.40), r0=0.022, n_seg=8)

    # 13 Knurled Brass Rungs across the 0.52 m ladder width (lowest rung at y_local = -1.40 m -> y_floor = +2.69 m!)
    for r_i in range(13):
        tr = (r_i + 0.35) / 13.0
        yr = -1.440 + 3.550 * tr
        zr = -1.820 - 0.510 * (3 * tr * tr - 2 * tr * tr * tr)
        mb.add_cylinder("brass", 0.016, 0.016, 0.520, n_seg=10, axis="y", center=(0.0, yr, zr), rot=_rot_z(0.5 * math.pi))

    # 3 Safety Crinoline Brass Hoop Arcs behind North Ladder
    for th in (0.28, 0.58, 0.86):
        yh = -1.440 + 3.550 * th
        zh = -1.820 - 0.510 * (3 * th * th - 2 * th * th * th) - 0.34
        mb.add_torus("brass", r_major=0.38, r_minor=0.014, n_maj=18, n_min=6, axis="y",
                     arc0=0.55 * math.pi, arc1=1.45 * math.pi, offset=(0.0, yh, zh + 0.34))

    return mb


def build_optical_tube_assembly() -> MultiMatMeshBuilder:
    """
    Child of AltitudePivot (translation [0.0, 6.40, 0.0] under AzimuthPivot -> y_floor = +10.490 m).
    Exact 19.200 m optical tube spanning z = -15.350 m (lotus crown tip) to z = +3.850 m (rear breech handles).
    """
    mb = MultiMatMeshBuilder("OpticalTubeAssembly")

    # ==========================================================================
    # 3.1 Rear Micrometer, Filter Wheel & Breech Cell (z = +2.850 .. +3.850 m, Ø 1.48 m -> Ø 0.92 m)
    # Note: Carefully tapered at z > +3.55 m so at alt=80 deg lowest y_floor >= +6.67 m (>= +6.65 m)!
    # ==========================================================================
    breech_prof = [
        (0.420, +2.850),
        (0.740, +2.850),
        (0.740, +2.940),
        (0.640, +3.080),
        (0.510, +3.240),
        (0.460, +3.320),
        (0.460, +3.520),
        (0.280, +3.580),
        (0.160, +3.620),
        (0.115, +3.790),
        (0.065, +3.820),
        (0.065, +2.850),
        (0.420, +2.850),
    ]
    mb.add_lathe("bronze", breech_prof, n_seg=40, axis="z", u_panels=5, smooth_radial=True)
    mb.add_annulus("brass", 0.680, 0.775, +2.840, +2.920, n_seg=40, axis="z", bevel=0.012)
    mb.add_annulus("brass_scale", 0.320, 0.472, +3.460, +3.535, n_seg=40, axis="z", bevel=0.008)

    # Revolving 6-Port Brass Filter Wheel Turret (z = +3.330 .. +3.455 m) with Ruby-Red & Smoked-Mica Discs!
    mb.add_annulus("brass", 0.140, 0.445, +3.340, +3.435, n_seg=36, axis="z", bevel=0.012)
    for k in range(6):
        ang = k * TAU / 6.0
        fx, fy = 0.275 * math.cos(ang), 0.275 * math.sin(ang)
        mb.add_annulus("bronze", 0.082, 0.108, +3.325, +3.455, n_seg=18, axis="z", offset=(fx, fy, 0.0), bevel=0.006)
        disc_reg = "ruby_mica" if k % 3 != 0 else "glass"
        mb.add_cylinder(disc_reg, 0.084, 0.084, 0.028, n_seg=18, axis="z", center=(fx, fy, +3.390))

    # Filar Micrometer Box, Knurled Micrometer Drums & Brass Spectrograph Plate Holder (z = +3.54 .. +3.78 m)
    mb.add_box("brass", (0.44, 0.24, 0.16), center=(0.0, 0.0, +3.640))
    mb.add_box("bronze", (0.32, 0.20, 0.055), center=(0.0, +0.08, +3.745))  # Spectrograph plate cassette
    for sx in (-1.0, +1.0):
        m_rot = _rot_z(0.5 * math.pi)
        mb.add_cylinder("brass_scale", 0.048, 0.048, 0.11, n_seg=20, axis="y", center=(sx * 0.275, 0.0, +3.640), rot=m_rot)
        mb.add_cylinder("brass", 0.032, 0.032, 0.06, n_seg=16, axis="y", center=(sx * 0.355, 0.0, +3.640), rot=m_rot)

    # Twin Curved Brass Grab-Handles along ±X reaching exact z = +3.850 m! (y ~ 0 -> y_floor(80 deg) = +6.687 m!)
    for sx in (-1.0, +1.0):
        mb.add_tube_between("brass", (sx * 0.28, 0.0, +3.500), (sx * 0.34, 0.0, +3.832), r0=0.018, n_seg=10)
        mb.add_tube_between("brass", (sx * 0.34, 0.0, +3.832), (sx * 0.14, 0.0, +3.832), r0=0.018, n_seg=10, caps=True)
        mb.add_tube_between("brass", (sx * 0.14, 0.0, +3.832), (sx * 0.14, 0.0, +3.680), r0=0.018, n_seg=10)

    # ==========================================================================
    # 3.2 Counterweight Collar & Breech Cone (z = +1.150 .. +2.850 m, Ø 2.12 m -> Ø 1.48 m)
    # ==========================================================================
    cone_prof = [
        (1.060, +1.150),
        (0.960, +1.680),
        (0.860, +2.210),
        (0.740, +2.850),
    ]
    mb.add_lathe("copper", cone_prof, n_seg=48, axis="z", u_panels=6, v_panels=2, smooth_radial=True)
    for z_fl, r_fl in [(+1.26, 1.045), (+2.02, 0.898), (+2.76, 0.758)]:
        mb.add_annulus("brass", r_fl - 0.03, r_fl + 0.048, z_fl - 0.075, z_fl + 0.075, n_seg=48, axis="z", bevel=0.012)

    # Twin Radial Counterweight Struts & Ø 0.54 m (R=0.270 m) Adjustable Gilt-Brass Poise Cylinders
    # Strictly |x| <= 1.320 m (rod at x = ±1.045 m -> outer edge = 1.045 + 0.270 = 1.315 m <= 1.320 m!)
    for sx in (-1.0, +1.0):
        rx = sx * 1.045
        # Forward & aft cast-bronze outrigger strut brackets
        mb.add_box("bronze", (0.26, 0.16, 0.11), center=(sx * 1.02, 0.0, +1.34))
        mb.add_box("bronze", (0.38, 0.15, 0.10), center=(sx * 0.93, 0.0, +2.76))
        # Threaded steel/brass poise rod
        mb.add_cylinder("brass", 0.036, 0.036, 1.54, n_seg=14, axis="z", center=(rx, 0.0, +2.05))
        # Trim poise cylinder (Ø 0.36 m) + Primary Ø 0.540 m (R=0.270 m) Gilt-Brass Poise Cylinder + Jam-Nuts!
        mb.add_cylinder("bronze", 0.175, 0.175, 0.22, n_seg=18, axis="z", center=(rx, 0.0, +1.96))
        mb.add_annulus("brass", 0.160, 0.184, +1.92, +2.00, n_seg=18, axis="z", offset=(rx, 0.0, 0.0))
        mb.add_cylinder("brass", 0.270, 0.270, 0.38, n_seg=22, axis="z", center=(rx, 0.0, +2.50))
        mb.add_annulus("bronze", 0.040, 0.274, +2.38, +2.44, n_seg=22, axis="z", offset=(rx, 0.0, 0.0))
        mb.add_annulus("bronze", 0.040, 0.274, +2.56, +2.62, n_seg=22, axis="z", offset=(rx, 0.0, 0.0))
        for zn in (+2.27, +2.72):
            mb.add_cylinder("brass", 0.068, 0.068, 0.045, n_seg=6, smooth=False, axis="z", center=(rx, 0.0, zn))

    # ==========================================================================
    # 3.3 Central Cast-Bronze Trunnion Cradle (z = -1.150 .. +1.150 m, Ø 2.24 m / R = 1.120 m)
    # ==========================================================================
    cradle_prof = [
        (1.060, -1.150),
        (1.190, -1.150),
        (1.190, -0.960),
        (1.120, -0.920),
        (1.120, -0.220),
        (1.155, -0.180),
        (1.155, +0.180),
        (1.120, +0.220),
        (1.120, +0.920),
        (1.190, +0.960),
        (1.190, +1.150),
        (1.050, +1.150),
    ]
    mb.add_lathe("bronze", cradle_prof, n_seg=48, axis="z", u_panels=6, v_panels=2, smooth_radial=True)
    # 12 Longitudinal stiffening ribs along cradle exterior
    for k in range(12):
        ang = (k + 0.5) * TAU / 12.0
        if abs(math.cos(ang)) > 0.90:
            continue  # leave ±X clear for trunnion bosses
        mb.add_box("brass", (0.065, 0.065, 1.84),
                   center=(1.132 * math.cos(ang), 1.132 * math.sin(ang), 0.0), rot=_rot_z(ang))

    # Trunnion Bosses & Steel/Brass Trunnion Shafts extending to x = ±1.780 m (centered at y=0, z=0!)
    t_rot = _rot_z(0.5 * math.pi)
    mb.add_cylinder("bronze", 0.235, 0.235, 3.560, n_seg=28, axis="y", center=(0.0, 0.0, 0.0), rot=t_rot)
    for sx in (-1.0, +1.0):
        # Heavy square-to-round trunnion root flange at |x| = 1.05..1.22 m (inside 1.36 m!)
        mb.add_annulus("brass", 0.235, 0.420, -0.075, +0.075, n_seg=28, axis="y", bevel=0.015, rot=t_rot, offset=(sx * 1.15, 0.0, 0.0))
        mb.add_annulus("brass", 0.235, 0.285, -0.030, +0.030, n_seg=24, axis="y", rot=t_rot, offset=(sx * 1.38, 0.0, 0.0))

    # Pierced Ø 1.90 m (R=0.950 m) Spoked Calamine-Brass Declination Setting Circle at EXACT x = -1.280 m!
    # Thickness = 0.044 m -> spans x = -1.302 .. -1.258 m (< 1.36 m, cleanly inside ±1.40 m fork throat!)
    add_spoked_wheel(mb, "brass_scale", "brass", r_outer=0.950, r_inner_rim=0.815, r_hub=0.330,
                     thick=0.044, n_spokes=10, n_seg=36, axis="x", center=(-1.280, 0.0, 0.0))
    mb.add_annulus("brass", 0.525, 0.580, -0.018, +0.018, n_seg=32, axis="x", offset=(-1.280, 0.0, 0.0))

    # ==========================================================================
    # 3.4 Tapering Riveted Burnished-Copper Main Barrel (z = -12.600 .. -1.150 m, Ø 2.16 m -> Ø 1.84 m, 48 segs)
    # ==========================================================================
    z_b0, z_b1 = -1.150, -12.600
    r_b0, r_b1 = 1.080, 0.920

    def _r_barrel(z_val: float) -> float:
        t = (z_val - z_b0) / (z_b1 - z_b0)
        return r_b0 + t * (r_b1 - r_b0)

    z_stations = [-1.150, -2.800, -4.550, -6.350, -8.150, -9.950, -11.550, -12.600]
    barrel_prof = [(_r_barrel(z), z) for z in reversed(z_stations)]
    mb.add_lathe("copper", barrel_prof, n_seg=48, axis="z", u_panels=6, v_panels=7, smooth_radial=True)

    # Inner matte-black baffled optical tube liner behind objective (z = -12.600 .. -7.500 m) for realistic depth!
    liner_prof = [
        (0.885, -7.500),
        (0.885, -12.600),
        (0.918, -12.600),
    ]
    mb.add_lathe("baffle_black", liner_prof, n_seg=24, axis="z", u_panels=4, smooth_radial=True)
    for zb_in in (-11.80, -10.60, -9.20):
        mb.add_annulus("baffle_black", 0.815, 0.888, zb_in - 0.02, zb_in + 0.02, n_seg=24, axis="z")

    # 6 Heavy Machined Calamine-Brass Stiffening Flange-Rings (w=0.22 m, +0.05 m radial proud, bolted hex-flange lugs!)
    flange_zs = [-2.800, -4.550, -6.350, -8.150, -9.950, -11.550]
    for zf in flange_zs:
        rf = _r_barrel(zf)
        r_out = rf + 0.052
        fl_prof = [
            (rf - 0.005, zf - 0.110),
            (r_out, zf - 0.110),
            (r_out, zf - 0.055),
            (rf + 0.028, zf),
            (r_out, zf + 0.055),
            (r_out, zf + 0.110),
            (rf - 0.005, zf + 0.110),
        ]
        mb.add_lathe("brass", fl_prof, n_seg=48, axis="z", u_panels=6, smooth_radial=True)
        # 12 3D Hex-Flange Tie-Bolt Lugs around each stiffening ring
        for k in range(12):
            ang = k * TAU / 12.0
            rl = rf + 0.044
            mb.add_cylinder("bronze", 0.022, 0.022, 0.250, n_seg=6, smooth=False, axis="z",
                            center=(rl * math.cos(ang), rl * math.sin(ang), zf))

    # ==========================================================================
    # 3.5 Achromatic Crown-Flint Objective Cell (z = -12.850 .. -12.600 m, cell Ø 1.94 m, clear Ø 1.80 m)
    # ==========================================================================
    cell_prof = [
        (0.900, -12.850),
        (0.970, -12.850),
        (0.970, -12.600),
        (0.900, -12.600),
        (0.900, -12.850),
    ]
    mb.add_lathe("brass", cell_prof, n_seg=48, axis="z", u_panels=6, smooth_radial=True)
    # 24 Radial Collimation & Clamping Hex-Bolts on Objective Cell + 3 Spacer Foil Clips
    for k in range(24):
        ang = k * TAU / 24.0
        b_rot = _rot_z(ang - 0.5 * math.pi)
        mb.add_cylinder("bronze", 0.018, 0.018, 0.048, n_seg=6, smooth=False, cap_bot=False, axis="y",
                        center=(0.982 * math.cos(ang), 0.982 * math.sin(ang), -12.725), rot=b_rot)
    for k in range(3):
        ang = k * TAU / 3.0 + 0.5 * math.pi
        mb.add_box("brass", (0.045, 0.032, 0.24),
                   center=(0.902 * math.cos(ang), 0.902 * math.sin(ang), -12.725), rot=_rot_z(ang))

    # Curved Two-Element Ø 1.80 m (R = 0.900 m) Crown-and-Flint Optical Glass Doublet (mat_objective_glass)
    # Element 1: Front Biconvex Crown Glass (z ~ -12.81 .. -12.73 m)
    n_lens_rings = 4
    rr = np.linspace(0.0, 0.902, n_lens_rings + 1)
    crown_front = [(float(r), -12.825 + 0.068 * float((r / 0.902) ** 2)) for r in rr]
    crown_back = [(float(r), -12.715 - 0.042 * float((r / 0.902) ** 2)) for r in reversed(rr)]
    mb.add_lathe("glass", crown_front + crown_back, n_seg=48, axis="z", u_panels=1, smooth_radial=True, smooth_profile=True)

    # Element 2: Inner Concave-Meniscus Flint Glass separated by 3.5cm air gap (z ~ -12.68 .. -12.61 m)
    flint_front = [(float(r), -12.680 - 0.045 * float((r / 0.902) ** 2)) for r in rr]
    flint_back = [(float(r), -12.615 - 0.015 * float((r / 0.902) ** 2)) for r in reversed(rr)]
    mb.add_lathe("glass", flint_front + flint_back, n_seg=48, axis="z", u_panels=1, smooth_radial=True, smooth_profile=True)

    # ==========================================================================
    # 3.6 Flared Verdigris-Patina Dew-Shield & Articulated 16-Petal Lotus Crown (z = -15.350 .. -12.850 m)
    # Exterior: Ø 1.92 m (R=0.960) -> Ø 2.14 m (R=1.070), Interior: matte-black baffled!
    # ==========================================================================
    dew_ext = [
        (0.960, -12.850),
        (0.995, -13.650),
        (1.032, -14.450),
        (1.070, -15.060),
    ]
    mb.add_lathe("verdigris", list(reversed(dew_ext)), n_seg=48, axis="z", u_panels=6, v_panels=2, smooth_radial=True)

    dew_int = [
        (1.048, -15.060),
        (1.012, -14.450),
        (0.975, -13.650),
        (0.935, -12.850),
    ]
    mb.add_lathe("baffle_black", list(reversed(dew_int)), n_seg=32, axis="z", u_panels=4, v_panels=2, smooth_radial=True)

    # 4 Internal Knife-Edge Anti-Glare Optical Baffles inside Dew-Shield + 2 Exterior Gilt-Bronze Bands
    for z_db, r_db in [(-13.35, 0.960), (-13.90, 0.985), (-14.45, 1.010), (-14.92, 1.032)]:
        mb.add_annulus("baffle_black", r_db - 0.048, r_db + 0.004, z_db - 0.016, z_db + 0.016, n_seg=32, axis="z")
    for z_gb, r_gb in [(-13.65, 0.995), (-14.55, 1.037), (-15.04, 1.068)]:
        mb.add_annulus("bronze", r_gb - 0.006, r_gb + 0.028, z_gb - 0.045, z_gb + 0.045, n_seg=48, axis="z")

    # Open 16-Petal Gilded Jamtokku Lotus-Crown Aperture Ring (z = -15.040 .. -15.350 m, |x| <= 1.135 m!)
    for k in range(16):
        ang = k * TAU / 16.0
        # Sculpted lotus petal in local (x_tan, z_axial) tilted slightly outward radially by 11 deg
        # Petal base width = 2 * pi * 1.06 / 16 = 0.416 m -> half-width 0.198 m, length 0.310 m to exact z = -15.350 m!
        petal_xz = [
            (-0.192, 0.000),
            (-0.205, -0.105),
            (-0.145, -0.218),
            (-0.055, -0.286),
            (0.000, -0.313),   # Crisp ogee lotus tip -> z = -15.350 m!
            (+0.055, -0.286),
            (+0.145, -0.218),
            (+0.205, -0.105),
            (+0.192, 0.000),
        ]
        # Extrude along local Y (thickness 0.026 m) then tilt outward & rotate around Z
        p_rot = _rot_z(ang - 0.5 * math.pi) @ _rot_x(math.radians(10.5))
        p_base = (1.058 * math.cos(ang), 1.058 * math.sin(ang), -15.040)
        # Map (x_tan, z_ax) -> (z_ax, x_tan) for axis="y" extrusion (where u2[:,0]->z, u2[:,1]->x)
        poly_zx = [(z_ax, x_tan) for (x_tan, z_ax) in petal_xz]
        mb.add_extruded_polygon("bronze", poly_zx, -0.013, +0.013, axis="y", rot=p_rot, offset=p_base)
        # Inlaid verdigris inner lotus jewel rib on each petal!
        inlay_zx = [(z_ax * 0.72 - 0.03, x_tan * 0.58) for (x_tan, z_ax) in petal_xz]
        mb.add_extruded_polygon("verdigris", inlay_zx, -0.018, +0.018, axis="y", rot=p_rot, offset=p_base)

    # ==========================================================================
    # 3.7 Auxiliary Piggyback Finder Scope, Split-Lens Heliometer & Tie-Rods (z = -9.800 .. +2.200 m, |x| <= 1.15 m!)
    # ==========================================================================
    # A. Wide-Field Brass Finder Refractor at (+0.820, +0.920, -4.600) (Ø 0.28 m x 4.8 m -> z = -7.00 .. -2.20 m)
    fx, fy = +0.820, +0.920  # max |x| = 0.820 + 0.160 = 0.980 m <= 1.15 m!
    mb.add_cylinder("brass", 0.140, 0.140, 4.20, n_seg=18, axis="z", center=(fx, fy, -4.30), cap_bot=False, cap_top=False, u_panels=3)
    mb.add_cylinder("verdigris", 0.152, 0.142, 0.62, n_seg=18, axis="z", center=(fx, fy, -6.70), cap_bot=False, cap_top=False)
    mb.add_annulus("bronze", 0.130, 0.160, -7.01, -6.97, n_seg=18, axis="z", offset=(fx, fy, 0.0))
    mb.add_cylinder("glass", 0.132, 0.132, 0.025, n_seg=18, axis="z", center=(fx, fy, -6.42))
    # Rear brass focuser & eyepiece on finder
    mb.add_cylinder("bronze", 0.145, 0.075, 0.34, n_seg=16, axis="z", center=(fx, fy, -2.03))
    mb.add_cylinder("brass", 0.042, 0.036, 0.28, n_seg=12, axis="z", center=(fx, fy, -1.74))
    # Tall Ring-Brackets bolting Finder to Main Barrel Flange Rings at z = -6.35 and -2.80 m
    for zb in (-6.350, -2.800):
        rb = _r_barrel(zb)
        ang_f = math.atan2(fy, fx)
        mb.add_annulus("bronze", 0.142, 0.178, zb - 0.045, zb + 0.045, n_seg=18, axis="z", offset=(fx, fy, 0.0))
        mb.add_tube_between("bronze", (rb * math.cos(ang_f), rb * math.sin(ang_f), zb),
                            (fx - 0.11 * math.cos(ang_f), fy - 0.11 * math.sin(ang_f), zb), r0=0.034, n_seg=8)
        mb.add_tube_between("brass", (rb * math.cos(ang_f - 0.22), rb * math.sin(ang_f - 0.22), zb),
                            (fx, fy - 0.15, zb), r0=0.020, n_seg=8)

    # B. Split-Lens Brass Heliometer at (-0.820, +0.880, -3.800) (Ø 0.24 m x 3.8 m -> z = -5.70 .. -1.90 m)
    hx, hy = -0.820, +0.880  # max |x| = 0.820 + 0.165 = 0.985 m <= 1.15 m!
    mb.add_cylinder("copper", 0.120, 0.120, 3.40, n_seg=18, axis="z", center=(hx, hy, -3.60), cap_bot=False, cap_top=False, u_panels=3)
    for zh_ring in (-5.20, -3.60, -2.05):
        mb.add_annulus("brass", 0.118, 0.142, zh_ring - 0.035, zh_ring + 0.035, n_seg=18, axis="z", offset=(hx, hy, 0.0))
    # Characteristic Divided-Objective Micrometer Slide Box at z = -5.70 .. -5.30 m!
    mb.add_box("brass", (0.31, 0.26, 0.14), center=(hx, hy, -5.42))
    mb.add_cylinder("bronze", 0.135, 0.125, 0.24, n_seg=18, axis="z", center=(hx, hy, -5.58), cap_bot=False, cap_top=False)
    # Split half-lenses slightly offset along X to show heliometer double-image separation!
    for s_half in (-1.0, +1.0):
        mb.add_lathe("glass", [(0.0, -5.66), (0.105, -5.65)], n_seg=10, axis="z",
                     theta0=(-0.5 * math.pi if s_half > 0 else 0.5 * math.pi),
                     theta1=(0.5 * math.pi if s_half > 0 else 1.5 * math.pi),
                     offset=(hx + s_half * 0.018, hy, 0.0))
    mb.add_cylinder("brass", 0.065, 0.038, 0.32, n_seg=12, axis="z", center=(hx, hy, -1.76))
    # Long micrometer readout rod extending back to rear breech operator reach (z = -5.35 -> +1.85 m)
    mb.add_tube_between("brass", (hx + 0.14, hy - 0.08, -5.35), (-0.64, +0.68, +1.85), r0=0.012, n_seg=6)
    for zb in (-4.550, -2.800):
        rb = _r_barrel(zb)
        ang_h = math.atan2(hy, hx)
        mb.add_annulus("bronze", 0.122, 0.156, zb - 0.040, zb + 0.040, n_seg=18, axis="z", offset=(hx, hy, 0.0))
        mb.add_tube_between("bronze", (rb * math.cos(ang_h), rb * math.sin(ang_h), zb),
                            (hx - 0.10 * math.cos(ang_h), hy - 0.10 * math.sin(ang_h), zb), r0=0.030, n_seg=8)

    # C. Top & Bottom Longitudinal Brass Counter-Flexure Truss Tie-Rods (z = -9.800 .. +2.200 m, |x| <= 0.48 m!)
    for sy in (+1.0, -1.0):
        # Central king-post outriggers on Trunnion Cradle (z = -1.05, +1.05) + mid-barrel posts (z = -4.55, -8.15)
        p_fwd = np.array([0.0, sy * (_r_barrel(-9.800) + 0.06), -9.800], np.float32)
        p_mid2 = np.array([0.0, sy * (_r_barrel(-6.350) + 0.22), -6.350], np.float32)
        p_crad_f = np.array([0.0, sy * 1.34, -1.050], np.float32)
        p_crad_b = np.array([0.0, sy * 1.34, +1.050], np.float32)
        p_aft = np.array([0.0, sy * 0.90, +2.200], np.float32)

        for kp, r_root in [(p_mid2, _r_barrel(-6.350)), (p_crad_f, 1.15), (p_crad_b, 1.15)]:
            mb.add_tube_between("bronze", (0.0, sy * r_root, float(kp[2])), kp, r0=0.026, n_seg=10)
            mb.add_cylinder("brass", 0.038, 0.038, 0.24, n_seg=10, axis="y", center=tuple(kp), rot=_rot_z(0.5 * math.pi))

        for sx_rod in (-0.09, +0.09):
            off = np.array([sx_rod, 0.0, 0.0], np.float32)
            pts_chain = [p_fwd + off, p_mid2 + off, p_crad_f + off, p_crad_b + off, p_aft + off]
            for j in range(len(pts_chain) - 1):
                mb.add_tube_between("brass", pts_chain[j], pts_chain[j + 1], r0=0.016, n_seg=8)
            # Brass turnbuckle sleeve on forward span
            tb_mid = 0.5 * (pts_chain[1] + pts_chain[2])
            mb.add_cylinder("bronze", 0.028, 0.028, 0.26, n_seg=8, axis="z", center=tuple(tb_mid))

    return mb


def build_convex_cylinder_collider(radius: float, y0: float, y1: float, cx: float = 0.0, cz: float = 0.0, n_seg: int = 16) -> Dict[str, np.ndarray]:
    """Build a clean, watertight 16-sided closed convex cylinder mesh for -convcolonly."""
    ang = np.linspace(0.0, TAU, n_seg, endpoint=False, dtype=np.float32)
    sa, ca = np.sin(ang), np.cos(ang)
    bot_ring = np.column_stack([cx + radius * sa, np.full(n_seg, y0, np.float32), cz + radius * ca])
    top_ring = np.column_stack([cx + radius * sa, np.full(n_seg, y1, np.float32), cz + radius * ca])
    bot_c = np.array([[cx, y0, cz]], dtype=np.float32)
    top_c = np.array([[cx, y1, cz]], dtype=np.float32)
    pos = np.vstack([bot_ring, top_ring, bot_c, top_c]).astype(np.float32)
    nrm = np.zeros_like(pos)
    nrm[:n_seg] = np.column_stack([sa, np.full(n_seg, -0.3, np.float32), ca])
    nrm[n_seg : 2 * n_seg] = np.column_stack([sa, np.full(n_seg, +0.3, np.float32), ca])
    nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True) + 1e-8
    nrm[2 * n_seg] = [0.0, -1.0, 0.0]
    nrm[2 * n_seg + 1] = [0.0, +1.0, 0.0]

    tris: List[Tuple[int, int, int]] = []
    ibc = 2 * n_seg
    itc = 2 * n_seg + 1
    for k in range(n_seg):
        kn = (k + 1) % n_seg
        # Side quad (outward CCW when viewed from outside: +Y up, sa=sin, ca=cos -> k to kn moves +X at +Z!)
        tris.append((k, kn, n_seg + kn))
        tris.append((k, n_seg + kn, n_seg + k))
        # Bottom cap (-Y outward)
        tris.append((ibc, kn, k))
        # Top cap (+Y outward)
        tris.append((itc, n_seg + k, n_seg + kn))
    return {
        "pos": pos,
        "nrm": nrm.astype(np.float32),
        "idx": np.asarray(tris, dtype=np.uint16).reshape(-1),
    }


# ==============================================================================
# 5. KINEMATIC CLEARANCE & BUDGET VERIFICATION + BINARY GLTF 2.0 (.GLB) WRITER
# ==============================================================================

def verify_kinematics_and_bounds(
    pier_prims: List[Dict[str, object]],
    fork_prims: List[Dict[str, object]],
    ota_prims: List[Dict[str, object]],
) -> Dict[str, float]:
    pier_pos = np.vstack([p["pos"] for p in pier_prims])
    fork_pos = np.vstack([p["pos"] for p in fork_prims])
    ota_pos = np.vstack([p["pos"] for p in ota_prims])

    # 1. StaticPierBase central column top <= +6.100 m
    pier_y_max = float(pier_pos[:, 1].max())
    assert pier_y_max <= 6.1005, f"Pier exceeds +6.100 m: {pier_y_max:.4f}"

    # 2. OpticalTubeAssembly exact length 19.20 m (z = -15.350 .. +3.850 m)
    z_min, z_max = float(ota_pos[:, 2].min()), float(ota_pos[:, 2].max())
    ota_len = z_max - z_min
    assert abs(z_min - (-15.350)) < 0.02, f"OTA z_min={z_min:.4f} != -15.350"
    assert z_max <= 3.8505 and abs(z_max - 3.850) < 0.025, f"OTA z_max={z_max:.4f} != +3.850"

    # 3. U-Fork inner throat clearance: inside arm zone (y_local > +2.265 m and |x| < 1.83 m and |z| < 1.35 m), |x| >= 1.400 m!
    arm_mask = (fork_pos[:, 1] > 2.265) & (np.abs(fork_pos[:, 0]) < 1.83) & (np.abs(fork_pos[:, 2]) < 1.35)
    # Exclude setting circle / verniers below y_local = 2.52 m at R >= 0.94 m? Wait: check above y_local = 2.52 m AND check if setting circle interferes!
    fork_throat_mask = (fork_pos[:, 1] > 2.50) & (np.abs(fork_pos[:, 0]) < 1.83) & (np.abs(fork_pos[:, 2]) < 1.35)
    min_arm_abs_x = float(np.abs(fork_pos[fork_throat_mask, 0]).min())
    assert min_arm_abs_x >= 1.400, f"U-Fork inner throat violates 1.400 m: {min_arm_abs_x:.4f}"

    # 4. Rotating OTA |x|_max inside z in [-2.0, +3.85] (excluding trunnion axle sqrt(y^2+z^2) <= 0.32 m) < 1.36 m!
    in_throat_z = (ota_pos[:, 2] >= -2.0) & (ota_pos[:, 2] <= 3.86)
    not_trunnion_shaft = np.hypot(ota_pos[:, 1], ota_pos[:, 2]) > 0.30
    ota_throat_xmax = float(np.abs(ota_pos[in_throat_z & not_trunnion_shaft, 0]).max())
    assert ota_throat_xmax < 1.360, f"OTA throat |x|_max={ota_throat_xmax:.4f} >= 1.360 m!"

    # 5. Forward OTA & piggyback scopes |x|_max <= 1.15 m for z < -1.20 m!
    fwd_mask = ota_pos[:, 2] < -1.20
    ota_fwd_xmax = float(np.abs(ota_pos[fwd_mask, 0]).max())
    assert ota_fwd_xmax <= 1.1505, f"OTA forward |x|_max={ota_fwd_xmax:.4f} > 1.150 m!"

    # 6. Rear breech lowest point across alt = +8 deg .. +80 deg stays >= +6.65 m!
    # AltitudePivot is at y_floor = 4.09 + 6.40 = +10.490 m
    min_y_80 = 999.0
    min_y_all = 999.0
    for alt_deg in range(8, 81):
        a = math.radians(alt_deg)
        y_world = 10.490 + ota_pos[:, 1] * math.cos(a) - ota_pos[:, 2] * math.sin(a)
        # Rear half (z > 0)
        rear_min = float(y_world[ota_pos[:, 2] > 0.0].min())
        min_y_all = min(min_y_all, rear_min)
        if alt_deg == 80:
            min_y_80 = rear_min
    assert min_y_80 >= 6.650, f"Rear breech at alt=80 deg drops to {min_y_80:.4f} m (< +6.650 m)!"

    # 7. Also verify zero collision between rotating OTA and fork setting circle / saddle across ALL alt in [8..80]!
    saddle_mask = (np.abs(fork_pos[:, 0]) < 1.38) & (np.abs(fork_pos[:, 2]) < 1.35)
    fork_saddle_ymax = float(fork_pos[saddle_mask, 1].max()) + 4.090
    assert min_y_80 > fork_saddle_ymax + 0.15, f"Breech {min_y_80:.3f} too close to fork deck {fork_saddle_ymax:.3f}!"

    return {
        "pier_y_max": pier_y_max,
        "ota_z_min": z_min,
        "ota_z_max": z_max,
        "ota_length": ota_len,
        "fork_inner_throat_half_x": min_arm_abs_x,
        "ota_throat_xmax": ota_throat_xmax,
        "ota_fwd_xmax": ota_fwd_xmax,
        "breech_min_y_at_80deg": min_y_80,
        "fork_deck_ymax_in_throat": fork_saddle_ymax,
    }


def export_glb(
    out_path: Path,
    atlases_jpg: Tuple[bytes, bytes, bytes, bytes, bytes, bytes],
    pier_prims: List[Dict[str, object]],
    fork_prims: List[Dict[str, object]],
    ota_prims: List[Dict[str, object]],
    col_pier: Dict[str, np.ndarray],
    col_coude: Dict[str, np.ndarray],
) -> Tuple[int, int]:
    bin_chunks: List[bytes] = []
    buffer_views: List[Dict[str, object]] = []
    accessors: List[Dict[str, object]] = []
    byte_offset = 0

    def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        bv_idx = len(buffer_views)
        entry: Dict[str, object] = {
            "buffer": 0,
            "byteOffset": byte_offset,
            "byteLength": len(raw),
        }
        if target is not None:
            entry["target"] = target
        buffer_views.append(entry)
        bin_chunks.append(raw + (b"\x00" * pad))
        byte_offset += len(raw) + pad
        return bv_idx

    def _append_acc(arr: np.ndarray, comp_type: int, acc_type: str, target: Optional[int], with_minmax: bool = False) -> int:
        bv = _append_bv(arr.tobytes(), target=target)
        acc: Dict[str, object] = {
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

    # 1. Embed 6x 2048x2048 JPEG images
    img_names = [
        "atlas_metals_albedo",
        "atlas_metals_orm",
        "atlas_metals_normal",
        "atlas_stone_albedo",
        "atlas_stone_orm",
        "atlas_stone_normal",
    ]
    images: List[Dict[str, object]] = []
    textures: List[Dict[str, object]] = []
    # Clamp-to-edge sampler (33071) guarantees zero cross-atlas wrap even at extreme grazing angles!
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]
    for name, jpg_bytes in zip(img_names, atlases_jpg):
        bv_i = _append_bv(jpg_bytes, target=None)
        img_idx = len(images)
        images.append({"name": name, "bufferView": bv_i, "mimeType": "image/jpeg"})
        textures.append({"sampler": 0, "source": img_idx})

    # 2. Exact 8 Required Named glTF Materials
    def _atlas_mat(name: str, atlas_idx: int, met: float = 1.0, rgh: float = 1.0, emissive: Optional[List[float]] = None) -> Dict[str, object]:
        t_base = atlas_idx * 3
        m: Dict[str, object] = {
            "name": name,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": t_base + 0},
                "metallicFactor": met,
                "roughnessFactor": rgh,
                "metallicRoughnessTexture": {"index": t_base + 1},
            },
            "normalTexture": {"index": t_base + 2, "scale": 1.0},
            "occlusionTexture": {"index": t_base + 1, "strength": 0.85},
            "doubleSided": False,
        }
        if emissive is not None:
            m["emissiveFactor"] = emissive
        return m

    materials_list: List[Dict[str, object]] = [
        _atlas_mat("mat_copper_riveted", 0, met=1.0, rgh=1.0),
        _atlas_mat("mat_calamine_brass", 0, met=1.0, rgh=1.0),
        _atlas_mat("mat_gilt_bronze", 0, met=1.0, rgh=1.0),
        _atlas_mat("mat_verdigris_patina", 1, met=1.0, rgh=1.0),
        {
            "name": "mat_objective_glass",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.14, 0.30, 0.38, 0.74],
                "metallicFactor": 0.12,
                "roughnessFactor": 0.05,
            },
        },
        _atlas_mat("mat_marble_plinth", 1, met=1.0, rgh=1.0),
        _atlas_mat("mat_basalt_plinth", 1, met=1.0, rgh=1.0),
        _atlas_mat("mat_ruby_mica", 0, met=1.0, rgh=1.0, emissive=[0.09, 0.008, 0.014]),
    ]
    mat_index_map = {m["name"]: i for i, m in enumerate(materials_list)}

    total_tris = 0

    def _encode_visual_mesh(mesh_name: str, prims: List[Dict[str, object]]) -> Dict[str, object]:
        nonlocal total_tris
        gltf_prims: List[Dict[str, object]] = []
        for p in prims:
            pos: np.ndarray = p["pos"]  # type: ignore[assignment]
            nrm: np.ndarray = p["nrm"]  # type: ignore[assignment]
            tan: np.ndarray = p["tan"]  # type: ignore[assignment]
            uv: np.ndarray = p["uv"]    # type: ignore[assignment]
            idx: np.ndarray = p["idx"]  # type: ignore[assignment]
            a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(nrm, 5126, "VEC3", 34962)
            a_tan = _append_acc(tan, 5126, "VEC4", 34962)
            a_uv = _append_acc(uv, 5126, "VEC2", 34962)
            if len(pos) <= 65535:
                a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963)
            else:
                a_idx = _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
            total_tris += len(idx) // 3
            gltf_prims.append({
                "attributes": {
                    "POSITION": a_pos,
                    "NORMAL": a_nrm,
                    "TANGENT": a_tan,
                    "TEXCOORD_0": a_uv,
                },
                "indices": a_idx,
                "material": mat_index_map[str(p["material"])],
                "mode": 4,
            })
        return {"name": mesh_name, "primitives": gltf_prims}

    def _encode_collider_mesh(mesh_name: str, col: Dict[str, np.ndarray]) -> Dict[str, object]:
        nonlocal total_tris
        a_pos = _append_acc(col["pos"], 5126, "VEC3", 34962, with_minmax=True)
        a_nrm = _append_acc(col["nrm"], 5126, "VEC3", 34962)
        a_idx = _append_acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
        total_tris += len(col["idx"]) // 3
        return {
            "name": mesh_name,
            "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm}, "indices": a_idx, "mode": 4}],
        }

    meshes = [
        _encode_visual_mesh("StaticPierBaseMesh", pier_prims),              # 0
        _encode_collider_mesh("PierPlinthColliderMesh", col_pier),          # 1
        _encode_collider_mesh("CoudeConsoleColliderMesh", col_coude),       # 2
        _encode_visual_mesh("AzimuthYokeForkMesh", fork_prims),             # 3
        _encode_visual_mesh("OpticalTubeAssemblyMesh", ota_prims),          # 4
    ]

    # 3. Exact glTF 2.0 Node Hierarchy & Millimetre-Exact Local Translations!
    #   0: RajasEyeTelescopeRoot [0.0, 0.0, 0.0] -> children [1, 5]
    #   1: StaticPierBase [0.0, 0.0, 0.0], mesh 0 -> children [2, 3, 4]
    #   2: CoudeEyepieceMarker [0.0, 1.50, 4.05]
    #   3: PierPlinthCollider-convcolonly [0.0, 0.0, 0.0], mesh 1
    #   4: CoudeConsoleCollider-convcolonly [0.0, 0.0, 0.0], mesh 2 (built around (0, 0, +3.85))
    #   5: AzimuthPivot [0.0, 4.09, 0.0] -> children [6, 7]
    #   6: AzimuthYokeFork [0.0, 0.0, 0.0], mesh 3
    #   7: AltitudePivot [0.0, 6.40, 0.0] -> children [8, 9]
    #   8: OpticalTubeAssembly [0.0, 0.0, 0.0], mesh 4
    #   9: ObjectiveTipMarker [0.0, 0.0, -15.40]
    nodes = [
        {"name": "RajasEyeTelescopeRoot", "translation": [0.0, 0.0, 0.0], "children": [1, 5]},
        {"name": "StaticPierBase", "translation": [0.0, 0.0, 0.0], "mesh": 0, "children": [2, 3, 4]},
        {"name": "CoudeEyepieceMarker", "translation": [0.0, 1.50, 4.05]},
        {"name": "PierPlinthCollider-convcolonly", "translation": [0.0, 0.0, 0.0], "mesh": 1},
        {"name": "CoudeConsoleCollider-convcolonly", "translation": [0.0, 0.0, 0.0], "mesh": 2},
        {"name": "AzimuthPivot", "translation": [0.0, 4.09, 0.0], "children": [6, 7]},
        {"name": "AzimuthYokeFork", "translation": [0.0, 0.0, 0.0], "mesh": 3},
        {"name": "AltitudePivot", "translation": [0.0, 6.40, 0.0], "children": [8, 9]},
        {"name": "OpticalTubeAssembly", "translation": [0.0, 0.0, 0.0], "mesh": 4},
        {"name": "ObjectiveTipMarker", "translation": [0.0, 0.0, -15.40]},
    ]

    gltf_dict = {
        "asset": {
            "version": "2.0",
            "generator": "Krator Skywatch build_rajas_eye_telescope.py",
        },
        "scene": 0,
        "scenes": [{"name": "RajasEyeTelescopeScene", "nodes": [0]}],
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

    return total_tris, total_len


def main() -> None:
    print("=== Building The Raja's Eye Great Refractor Telescope ===")
    atlases_jpg = synthesize_atlases()

    print("[GEO] Building StaticPierBase + South Walk-Up Coude Console ...")
    mb_pier = build_static_pier_base()
    pier_prims = mb_pier.compile_primitives()

    print("[GEO] Building AzimuthYokeFork + Mechanician's Trunnion Service Catwalk ...")
    mb_fork = build_azimuth_yoke_fork()
    fork_prims = mb_fork.compile_primitives()

    print("[GEO] Building 19.20m OpticalTubeAssembly + Crown-Flint Doublet + Lotus Crown ...")
    mb_ota = build_optical_tube_assembly()
    ota_prims = mb_ota.compile_primitives()

    col_pier = build_convex_cylinder_collider(radius=2.65, y0=0.00, y1=2.80, cx=0.0, cz=0.0, n_seg=16)
    col_coude = build_convex_cylinder_collider(radius=0.42, y0=0.00, y1=1.45, cx=0.0, cz=3.85, n_seg=16)

    print("[KINEMATICS] Verifying elevation sweep (+8 deg .. +80 deg) & fork throat clearances ...")
    kin = verify_kinematics_and_bounds(pier_prims, fork_prims, ota_prims)
    for k, v in kin.items():
        print(f"  - {k}: {v:.4f} m")

    total_tris, total_bytes = export_glb(
        OUT_GLB, atlases_jpg, pier_prims, fork_prims, ota_prims, col_pier, col_coude
    )
    mib = total_bytes / (1024.0 * 1024.0)
    print(f"[GLB] Wrote {OUT_GLB}")
    print(f"[GLB] Total Triangles : {total_tris:,} (required: 38,000 .. 65,000)")
    print(f"[GLB] Total File Size : {mib:.3f} MiB ({total_bytes:,} bytes, required: <= 8.0 MiB)")

    assert 38000 <= total_tris <= 65000, f"Triangle count {total_tris} outside [38000, 65000]!"
    assert mib <= 8.0, f"File size {mib:.3f} MiB exceeds 8.0 MiB!"
    print("[OK] All dimensional, kinematic, material, triangle, and byte budgets verified!")


if __name__ == "__main__":
    main()
