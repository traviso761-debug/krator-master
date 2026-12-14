#!/usr/bin/env python3
"""
Procedural Hero Station Rig Generator — Wave 3 (Oidong, High Rift & Xanadu)
Outputs 8 articulated glTF 2.0 (.glb) hero station rigs (1.0 unit = 1.00 m, +Y up):
  1. godot/data/xanadu/theodiga_great_prayer_wheel.glb
  2. godot/data/xanadu/beacon_shutter_searchlight.glb
  3. godot/data/xanadu/flashing_eye_heliograph.glb
  4. godot/data/xanadu/gihon_qud_coin_press.glb
  5. godot/data/xanadu/gihon_fifth_bullion_scale.glb
  6. godot/data/xanadu/azure_dream_shutter_and_cot.glb
  7. godot/data/oidong/longsong_woodblock_press.glb
  8. godot/data/oidong/longsong_hall_of_hours_clocks.glb

Follows the exact architecture of build_rajas_eye_telescope.py:
- Shared 2048x2048 PBR texture atlases (Albedo + ORM + Normal) with 32px periodic gutters,
  blending verified (>2048B) maps from core/materials/library/ with canonical Xanadui
  Tocharian Sound-Grid calligraphy and Historians' book-hand + evidence marks (lore/tongues-of-krator.html).
- Articulated empty Pivot / sliding Node hierarchies for zero-allocation GDScript animation.
- Watertight -convcolonly static colliders strictly on stationary plinths/frames (zero colliders under Pivots).
"""

from __future__ import annotations

import io
import json
import math
import os
import re
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
XANADU_OUT_DIR = REPO_ROOT / "godot" / "data" / "xanadu"
OIDONG_OUT_DIR = REPO_ROOT / "godot" / "data" / "oidong"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. CANONICAL XANADUI TOCHARIAN SOUND-GRID & HISTORIANS' SCRIPT RASTERIZER
#    (Ported directly from lore/tongues-of-krator.html lines 4056..4136 & 1748..1758)
# ==============================================================================

XAN_ASP = "M44 62 Q58 60 56 72 Q53 82 43 76"
XAN_RET = "M14 22 Q4 16 8 8 L16 6"
XAN_C: Dict[str, str] = {
    "k": "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38 Q56 41 52 46",
    "g": "M6 64 L26 22 L50 64 M18 22 L36 22",
    "ṅ": "M8 22 L46 22 M26 22 Q12 38 26 44 Q42 50 38 60 L26 64",
    "q": "M12 22 L12 62 L46 62 L46 36 Q46 24 34 28 L22 40",
    "x": "M8 22 L48 64 M48 22 Q20 34 16 62",
    "c": "M48 22 L20 22 Q10 22 10 34 L10 50 Q10 62 22 62 L48 62 M30 62 L30 38",
    "j": "M46 22 L12 22 L12 42 L40 42 M12 42 L12 62 L46 62",
    "ñ": "M8 22 L8 62 M8 42 Q30 20 50 42 L50 62",
    "t": "M10 22 L46 22 M28 22 L28 50 Q28 62 40 62 Q50 60 48 50",
    "d": "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
    "n": "M6 62 L50 62 M28 62 L28 22 L16 22",
    "p": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22",
    "b": "M12 22 L48 22 L48 62 L12 62 L12 22 M12 22 L4 14",
    "m": "M8 22 Q28 70 50 22 M28 48 L28 62 M12 62 L44 62",
    "y": "M8 22 Q8 44 28 44 Q48 44 48 22 M28 22 L28 62",
    "r": "M38 16 Q14 30 28 42 Q42 54 22 66",
    "l": "M10 22 L10 50 Q10 62 22 62 L48 62 L48 40",
    "w": "M28 22 Q8 22 8 42 Q8 62 28 62 Q48 62 48 42 Q48 22 28 22 M28 22 L20 14",
    "ś": "M6 62 L26 22 L48 62 M14 46 L40 46 M26 22 L26 12",
    "s": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22 M46 40 L18 40",
}
XAN_CONS: List[Tuple[str, str, Optional[str]]] = [
    ("k", "k", None), ("kh", "k", XAN_ASP), ("g", "g", None), ("gh", "g", XAN_ASP), ("ṅ", "ṅ", None),
    ("c", "c", None), ("ch", "c", XAN_ASP), ("j", "j", None), ("jh", "j", XAN_ASP), ("ñ", "ñ", None),
    ("ṭ", "t", XAN_RET), ("th", "t", XAN_RET + " " + XAN_ASP), ("ḍ", "d", XAN_RET), ("dh", "d", XAN_RET + " " + XAN_ASP), ("ṇ", "n", XAN_RET),
    ("t", "t", None), ("th", "t", XAN_ASP), ("d", "d", None), ("dh", "d", XAN_ASP), ("n", "n", None),
    ("p", "p", None), ("ph", "p", XAN_ASP), ("b", "b", None), ("bh", "b", XAN_ASP), ("m", "m", None),
    ("y", "y", None), ("r", "r", None), ("l", "l", None), ("w", "w", None),
    ("ś", "ś", None), ("s", "s", None), ("q", "q", None), ("x", "x", None),
]
XAN_VS: Dict[str, str] = {
    "ā": "M50 22 L58 22 L58 38",
    "i": "M24 18 Q28 4 42 10",
    "ī": "M14 16 Q26 0 44 8 L48 16",
    "u": "M28 66 L28 78 L38 78",
    "e": "M20 18 L12 8",
    "o": "M20 18 L12 8 M50 22 L58 22 L58 38",
}


def _sample_svg_path(path_str: str, tx: float, ty: float, sc: float) -> List[List[Tuple[float, float]]]:
    tokens = re.findall(r"[MLQ]|-?\d+(?:\.\d+)?", path_str)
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
        elif cmd == "L":
            ex, ey = float(tokens[i + 1]), float(tokens[i + 2])
            cur.append((tx + ex * sc, ty + ey * sc))
            cx, cy = ex, ey
            i += 3
        elif cmd == "Q":
            qx, qy = float(tokens[i + 1]), float(tokens[i + 2])
            ex, ey = float(tokens[i + 3]), float(tokens[i + 4])
            for s in range(1, 11):
                t = s / 10.0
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


def draw_xanadui_aksara(
    draw: ImageDraw.ImageDraw,
    bx: float,
    by: float,
    cell_h: float,
    cons_key: str,
    vowel: Optional[str] = "a",
    nasal: bool = False,
    color: int = 255,
    width: int = 3,
) -> None:
    sc = cell_h / 88.0
    entry = next((c for c in XAN_CONS if c[0] == cons_key), XAN_CONS[0])
    base_d = XAN_C[entry[1]]
    # Tocharian slanted calligraphic nib (3 parallel nib offsets)
    for nib_i in range(3):
        ox = bx + nib_i * 0.7 * sc
        oy = by - nib_i * 0.7 * sc
        for st in _sample_svg_path(base_d, ox, oy, sc):
            draw.line(st, fill=color, width=max(1, width), joint="curve")
        if entry[2]:
            for st in _sample_svg_path(entry[2], ox, oy, sc):
                draw.line(st, fill=color, width=max(1, width), joint="curve")
        if vowel and vowel in XAN_VS:
            for st in _sample_svg_path(XAN_VS[vowel], ox, oy, sc):
                draw.line(st, fill=color, width=max(1, width), joint="curve")
        elif vowel is None:
            for st in _sample_svg_path("M46 68 L56 80", ox, oy, sc):
                draw.line(st, fill=color, width=max(1, width))
    if nasal:
        nx, ny, nr = bx + 36.0 * sc, by + 6.0 * sc, max(1.5, 3.2 * sc)
        draw.ellipse([nx - nr, ny - nr, nx + nr, ny + nr], fill=color)


def draw_eight_spoked_wheel(
    draw: ImageDraw.ImageDraw, cx: float, cy: float, r_out: float, color: int = 255, width: int = 2
) -> None:
    r_in = max(2.0, r_out * 0.26)
    draw.ellipse([cx - r_out, cy - r_out, cx + r_out, cy + r_out], outline=color, width=width)
    draw.ellipse([cx - r_in, cy - r_in, cx + r_in, cy + r_in], outline=color, width=max(1, width - 1))
    for k in range(8):
        a = k * math.pi / 4.0
        draw.line(
            [(cx + r_in * math.cos(a), cy + r_in * math.sin(a)), (cx + r_out * math.cos(a), cy + r_out * math.sin(a))],
            fill=color,
            width=max(1, width - 1),
        )


# ==============================================================================
# 2. SHARED 2x 2048x2048 PBR TEXTURE ATLAS SYNTHESIZER (16 SUB-REGIONS)
# ==============================================================================

def _load_lib_map(mat_name: str, filename: str, size: int = 960) -> Optional[np.ndarray]:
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
    if mx - mn > 1e-6:
        acc = (acc - mn) / (mx - mn)
    return acc


def _make_tileable(arr: np.ndarray, blend_px: int = 64) -> np.ndarray:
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
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx, ny = -dx, -dy
    nz = np.ones_like(height)
    inv_len = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    return np.clip(
        np.stack([nx * inv_len * 0.5 + 0.5, ny * inv_len * 0.5 + 0.5, nz * inv_len * 0.5 + 0.5], axis=-1),
        0.0,
        1.0,
    )


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.5) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([detail_weight, detail_weight, 1.0], dtype=np.float32)
    rx = b[..., 0] + d[..., 0]
    ry = b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.2, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(
        np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1),
        0.0,
        1.0,
    )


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
    S, G = 960, 32
    ix = (np.arange(1024) - G) % S
    iy = (np.arange(1024) - G) % S
    x0, y0 = qx * 1024, qy * 1024
    atlas_alb[y0 : y0 + 1024, x0 : x0 + 1024] = alb[np.ix_(iy, ix)]
    atlas_orm[y0 : y0 + 1024, x0 : x0 + 1024] = orm[np.ix_(iy, ix)]
    atlas_nrm[y0 : y0 + 1024, x0 : x0 + 1024] = nrm[np.ix_(iy, ix)]


def _uv_in_quadrant(uv: np.ndarray, qx: int, qy: int, v_min: float = 0.0, v_max: float = 1.0) -> np.ndarray:
    out = np.empty_like(uv, dtype=np.float32)
    u = np.clip(uv[:, 0], 0.0, 1.0)
    v = v_min + np.clip(uv[:, 1], 0.0, 1.0) * (v_max - v_min)
    out[:, 0] = (qx * 1024.0 + 32.0 + u * 960.0) / 2048.0
    out[:, 1] = (qy * 1024.0 + 32.0 + v * 960.0) / 2048.0
    return out


def synthesize_hero_atlases() -> Tuple[bytes, bytes, bytes, bytes, bytes, bytes]:
    """Synthesize two 2048x2048 PBR atlases (~880 KiB total) covering all 16 regional materials."""
    S = 960
    print("[PBR] Synthesizing shared 2048x2048 Xanadu & Oidong PBR atlases ...")

    def _safe_rgb(mat: str, fn: str, default: float) -> np.ndarray:
        m = _load_lib_map(mat, fn, S)
        return _make_tileable(m) if m is not None else np.full((S, S, 3), default, np.float32)

    def _safe_nrm(mat: str, fn: str) -> np.ndarray:
        m = _load_lib_map(mat, fn, S)
        if m is not None:
            return _make_tileable(m)
        return np.dstack([np.full((S, S), 0.5), np.full((S, S), 0.5), np.ones((S, S))]).astype(np.float32)

    def _safe_gray(mat: str, fn: str, default: float) -> np.ndarray:
        g = _load_lib_gray(mat, fn, S)
        return _make_tileable(g) if g is not None else np.full((S, S), default, np.float32)

    paktong_alb = _safe_rgb("metal.paktong.brushed", "albedo.jpg", 0.72)
    paktong_nrm = _safe_nrm("metal.paktong.brushed", "normal.jpg")
    paktong_rgh = _safe_gray("metal.paktong.brushed", "roughness.png", 0.32)

    steel_alb = _safe_rgb("metal.damascus.forged", "albedo.jpg", 0.52)
    steel_nrm = _safe_nrm("metal.damascus.forged", "normal.jpg")
    steel_rgh = _safe_gray("metal.damascus.forged", "roughness.png", 0.34)

    bronze_alb = _safe_rgb("metal.bronze.clockwork", "albedo.jpg", 0.58)
    bronze_nrm = _safe_nrm("metal.bronze.clockwork", "normal.jpg")

    porcelain_alb = _safe_rgb("ceramic.mask.porcelain", "albedo.jpg", 0.88)
    porcelain_nrm = _safe_nrm("ceramic.mask.porcelain", "normal.jpg")

    lead_alb = _safe_rgb("cloth.lead.oiled", "albedo.jpg", 0.30)
    lead_nrm = _safe_nrm("cloth.lead.oiled", "normal.jpg")

    ganch_alb = _safe_rgb("plaster.ganch.carved", "albedo.jpg", 0.80)
    ganch_nrm = _safe_nrm("plaster.ganch.carved", "normal.jpg")

    obsidian_alb = _safe_rgb("stone.obsidian.pancake_flaked", "albedo.jpg", 0.22)
    obsidian_nrm = _safe_nrm("stone.obsidian.pancake_flaked", "normal.jpg")

    kashi_alb = _safe_rgb("tile.kashi.teal_relief", "albedo.jpg", 0.45)
    kashi_nrm = _safe_nrm("tile.kashi.teal_relief", "normal.jpg")

    opal_alb = _safe_rgb("stone.ammolite.opalshell", "albedo.jpg", 0.55)
    velvet_alb = _safe_rgb("cloth.velvet.cut", "albedo.jpg", 0.30)
    velvet_nrm = _safe_nrm("cloth.velvet.cut", "normal.jpg")

    wood_alb = _safe_rgb("wood.beam", "albedo.jpg", 0.46)
    kundal_alb = _safe_rgb("wood.kundal.abysslac", "albedo.jpg", 0.36)
    kundal_nrm = _safe_nrm("wood.kundal.abysslac", "normal.jpg")

    tapa_alb = _safe_rgb("cloth.bark.tapa", "albedo.jpg", 0.82)
    tapa_nrm = _safe_nrm("cloth.bark.tapa", "normal.jpg")

    ramie_alb = _safe_rgb("cloth.ramie.stepped", "albedo.jpg", 0.65)
    ramie_nrm = _safe_nrm("cloth.ramie.stepped", "normal.jpg")

    quilt_alb = _safe_rgb("cloth.quilted.diamond", "albedo.jpg", 0.50)
    quilt_nrm = _safe_nrm("cloth.quilted.diamond", "normal.jpg")

    yy, xx = np.meshgrid(
        np.linspace(0.0, 1.0, S, endpoint=False, dtype=np.float32),
        np.linspace(0.0, 1.0, S, endpoint=False, dtype=np.float32),
        indexing="ij",
    )

    fbm1 = _periodic_fbm(S, [2, 5, 11], [0.55, 0.30, 0.15], seed=11)
    fbm2 = _periodic_fbm(S, [3, 8, 17], [0.50, 0.32, 0.18], seed=29)

    # ==========================================================================
    # ATLAS 0: METALS, TOCHARIAN COPPER-GILT DRUM, SPECULUM & ANCIENT HULL
    # ==========================================================================
    a0_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    a0_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    a0_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # --- A0 Q0: [0..0.64] copper_tocharian_drum, [0.68..1.00] copper_riveted ---
    lum_p = 0.80 + 0.30 * (paktong_alb.mean(axis=-1) - 0.5)
    cu_alb = np.stack([0.76 * lum_p, 0.39 * lum_p, 0.24 * lum_p], axis=-1) * (0.86 + 0.22 * fbm1[..., None])
    cu_rgh = np.clip(0.26 + 0.16 * (paktong_rgh - 0.4) + 0.08 * fbm1, 0.16, 0.54)
    cu_ao = np.full((S, S), 0.95, dtype=np.float32)
    cu_met = np.full((S, S), 0.97, dtype=np.float32)
    cu_h = 0.10 * fbm1

    # Repousse Gilt Tocharian Sound-Grid Prayer Drum Bands on top [0..0.64] (rows 0..614)
    r_drum = int(0.64 * S)
    drum_img = Image.new("L", (S, r_drum), 0)
    ddraw = ImageDraw.Draw(drum_img)
    n_bands = 4
    bh = r_drum / n_bands
    vow_cycle = ["a", "ā", "i", "o", "u", "e", None, "ī"]
    for b_idx in range(n_bands):
        y_top = b_idx * bh
        ddraw.line([(0, int(y_top + 6)), (S, int(y_top + 6))], fill=235, width=5)
        ddraw.line([(0, int(y_top + bh - 6)), (S, int(y_top + bh - 6))], fill=235, width=5)
        # Beaded pearl border
        for px_i in range(0, S, 16):
            ddraw.ellipse([px_i + 5, int(y_top + 13), px_i + 11, int(y_top + 19)], fill=195)
        # 12 Tocharian Sound-Grid syllables + 8-spoke wheel per band
        cols = 12
        cw = S / cols
        for c_idx in range(cols):
            cx_b = c_idx * cw + 10.0
            cy_b = y_top + 24.0
            if c_idx in (5, 11):
                draw_eight_spoked_wheel(ddraw, c_idx * cw + cw * 0.5, y_top + bh * 0.54, bh * 0.26, color=255, width=3)
            else:
                ck = XAN_CONS[(b_idx * 9 + c_idx * 3) % len(XAN_CONS)][0]
                vw = vow_cycle[(b_idx + c_idx) % len(vow_cycle)]
                nas = ((b_idx + c_idx) % 5 == 0)
                draw_xanadui_aksara(ddraw, cx_b, cy_b, bh * 0.68, ck, vowel=vw, nasal=nas, color=255, width=3)

    repousse = np.asarray(drum_img.filter(ImageFilter.GaussianBlur(radius=0.7)), dtype=np.float32) / 255.0
    gilt_col = np.array([0.95, 0.76, 0.29], dtype=np.float32)
    dark_patina = np.array([0.28, 0.15, 0.10], dtype=np.float32)
    # Darken recessed background around embossed gold glyphs
    cu_alb[:r_drum] = (
        cu_alb[:r_drum] * 0.72 * (1.0 - repousse[..., None])
        + dark_patina * 0.28 * (1.0 - repousse[..., None])
        + gilt_col * repousse[..., None]
    )
    cu_rgh[:r_drum] = np.clip(0.36 * (1.0 - repousse) + 0.16 * repousse, 0.14, 0.48)
    cu_ao[:r_drum] = np.clip(0.84 + 0.16 * repousse, 0.72, 1.0)
    cu_h[:r_drum] += 0.85 * repousse

    # Bottom [0.68..1.00]: riveted copper plate & radiator fins
    r_cu2 = int(0.68 * S)
    du_e = np.minimum(xx[r_cu2:], 1.0 - xx[r_cu2:])
    vy_rel = (yy[r_cu2:] - 0.68) / 0.32
    dv_e = np.minimum(vy_rel, 1.0 - vy_rel)
    seam = np.clip(np.exp(-((du_e / 0.010) ** 2)) + np.exp(-((dv_e / 0.018) ** 2)), 0.0, 1.0)
    cu_alb[r_cu2:] *= (1.0 - 0.30 * seam[..., None])
    cu_h[r_cu2:] -= 0.45 * seam
    cu_ao[r_cu2:] = np.clip(0.96 - 0.35 * seam, 0.55, 1.0)
    cu_nrm = _blend_normals(_height_to_normal(cu_h, strength=3.1), paktong_nrm, 0.40)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 0, np.clip(cu_alb, 0, 1), np.stack([cu_ao, cu_rgh, cu_met], -1), cu_nrm)

    # --- A0 Q1: [0..0.56] calamine_brass, [0.60..1.00] silvered_vernier_scale ---
    lathe = 0.90 + 0.16 * (paktong_alb.mean(axis=-1) - 0.5) + 0.05 * np.sin(TAU * yy * 40.0 + fbm2)
    br_alb = np.stack([0.89 * lathe, 0.72 * lathe, 0.34 * lathe], axis=-1)
    br_rgh = np.clip(0.20 + 0.12 * (paktong_rgh - 0.42) + 0.05 * fbm2, 0.12, 0.40)
    br_ao = np.full((S, S), 0.97, dtype=np.float32)
    br_met = np.full((S, S), 0.98, dtype=np.float32)
    br_h = 0.07 * fbm2

    r_sc = int(0.60 * S)
    sh = S - r_sc
    sc_img = Image.new("L", (S, sh), 0)
    sdraw = ImageDraw.Draw(sc_img)
    sdraw.line([(0, 8), (S, 8)], fill=230, width=4)
    sdraw.line([(0, sh - 8), (S, sh - 8)], fill=230, width=4)
    sdraw.line([(0, 62), (S, 62)], fill=185, width=2)
    for t_i in range(120):
        tx = int(round((t_i + 0.5) * S / 120.0))
        th = 48 if t_i % 10 == 0 else (34 if t_i % 5 == 0 else 20)
        tw = 3 if t_i % 10 == 0 else (2 if t_i % 5 == 0 else 1)
        sdraw.line([(tx, 10), (tx, 10 + th)], fill=250, width=tw)
        sdraw.line([(tx, sh - 10 - th // 2), (tx, sh - 10)], fill=215, width=max(1, tw - 1))
    # Alternate Xanadui Sound-Grid numerals & Historians' evidence marks (◉ seen, ◌ said, △ inferred)
    for b_i in range(12):
        cx_s = (b_i + 0.5) * (S / 12.0)
        draw_xanadui_aksara(sdraw, cx_s - 22.0, 74.0, 62.0, XAN_CONS[(b_i * 3) % len(XAN_CONS)][0], "ā" if b_i % 2 else "a", color=245, width=3)
        # Historians' margin / clock datum marks in lower row
        my = sh - 68.0
        if b_i % 3 == 0:  # ◉ seen
            sdraw.ellipse([cx_s - 14, my - 14, cx_s + 14, my + 14], outline=240, width=3)
            sdraw.ellipse([cx_s - 5, my - 5, cx_s + 5, my + 5], fill=240)
        elif b_i % 3 == 1:  # ◌ said
            sdraw.ellipse([cx_s - 13, my - 13, cx_s + 13, my + 13], outline=220, width=2)
        else:  # △ inferred
            sdraw.polygon([(cx_s, my - 14), (cx_s + 14, my + 12), (cx_s - 14, my + 12)], outline=235, width=3)

    etch = np.asarray(sc_img.filter(ImageFilter.GaussianBlur(radius=0.5)), dtype=np.float32) / 255.0
    silv_rgb = np.stack([lathe[r_sc:] * 0.94, lathe[r_sc:] * 0.93, lathe[r_sc:] * 0.89], axis=-1)
    ink_rgb = np.array([0.11, 0.09, 0.07], dtype=np.float32)
    br_alb[r_sc:] = silv_rgb * (1.0 - 0.86 * etch[..., None]) + ink_rgb * (0.86 * etch[..., None])
    br_rgh[r_sc:] = 0.18 * (1.0 - etch) + 0.72 * etch
    br_met[r_sc:] = 0.96 * (1.0 - 0.75 * etch)
    br_ao[r_sc:] = 1.0 - 0.42 * etch
    br_h[r_sc:] -= 0.70 * etch
    br_nrm = _blend_normals(_height_to_normal(br_h, strength=2.8), paktong_nrm, 0.35)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 0, np.clip(br_alb, 0, 1), np.stack([br_ao, br_rgh, br_met], -1), br_nrm)

    # --- A0 Q2: [0..0.52] gilt_bronze, [0.56..0.80] gold_bullion, [0.84..1.00] speculum_mirror ---
    bz_lum = bronze_alb.mean(axis=-1)
    gilt_m = np.clip(0.38 + 0.62 * fbm1 + 0.22 * (bz_lum - 0.5), 0.0, 1.0)
    bz_alb = np.array([0.42, 0.30, 0.14], np.float32) * (1.0 - gilt_m[..., None]) + np.array([0.88, 0.67, 0.25], np.float32) * gilt_m[..., None]
    bz_rgh = np.clip(0.44 - 0.22 * gilt_m + 0.10 * (steel_rgh - 0.45), 0.18, 0.54)
    bz_ao = np.clip(0.85 + 0.15 * gilt_m, 0.68, 1.0)
    bz_met = np.full((S, S), 0.96, dtype=np.float32)
    bz_h = 0.20 * fbm1

    r_gb0, r_gb1 = int(0.56 * S), int(0.80 * S)
    au_lum = 0.92 + 0.14 * (fbm2[r_gb0:r_gb1] - 0.5)
    bz_alb[r_gb0:r_gb1] = np.stack([0.99 * au_lum, 0.80 * au_lum, 0.27 * au_lum], axis=-1)
    bz_rgh[r_gb0:r_gb1] = np.clip(0.14 + 0.08 * fbm1[r_gb0:r_gb1], 0.10, 0.24)
    bz_met[r_gb0:r_gb1] = 0.99
    bz_ao[r_gb0:r_gb1] = 0.98
    bz_h[r_gb0:r_gb1] = 0.06 * fbm2[r_gb0:r_gb1]

    r_sp = int(0.84 * S)
    sp_lum = 0.95 + 0.06 * (paktong_alb[r_sp:].mean(axis=-1) - 0.5)
    bz_alb[r_sp:] = np.stack([0.95 * sp_lum, 0.94 * sp_lum, 0.91 * sp_lum], axis=-1)
    bz_rgh[r_sp:] = 0.055
    bz_met[r_sp:] = 0.995
    bz_ao[r_sp:] = 0.99
    bz_h[r_sp:] = 0.01 * fbm1[r_sp:]
    bz_nrm = _blend_normals(_height_to_normal(bz_h, strength=2.2), bronze_nrm, 0.35)
    bz_nrm[r_sp:] = np.array([0.5, 0.5, 1.0], dtype=np.float32)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 1, np.clip(bz_alb, 0, 1), np.stack([bz_ao, bz_rgh, bz_met], -1), bz_nrm)

    # --- A0 Q3: [0..0.52] ancient_white_hull, [0.56..0.80] wrought_steel, [0.84..1.00] dull_lead_shield ---
    p_lum = porcelain_alb.mean(axis=-1)
    panel_x = np.minimum((xx * 3.0) % 1.0, 1.0 - ((xx * 3.0) % 1.0))
    panel_y = np.minimum((yy * 4.0) % 1.0, 1.0 - ((yy * 4.0) % 1.0))
    p_seam = np.exp(-((np.minimum(panel_x, panel_y) / 0.012) ** 2))
    wh_alb = np.stack([0.88 + 0.08 * (p_lum - 0.5), 0.89 + 0.08 * (p_lum - 0.5), 0.91 + 0.07 * (p_lum - 0.5)], axis=-1)
    wh_alb = wh_alb * (0.94 + 0.06 * fbm1[..., None]) * (1.0 - 0.18 * p_seam[..., None])
    wh_rgh = np.clip(0.24 + 0.10 * fbm2 + 0.22 * p_seam, 0.18, 0.52)
    wh_met = np.full((S, S), 0.14, dtype=np.float32)
    wh_ao = np.clip(0.98 - 0.28 * p_seam, 0.65, 1.0)
    wh_h = 0.05 * fbm1 - 0.35 * p_seam

    r_st0, r_st1 = int(0.56 * S), int(0.80 * S)
    st_lum = 0.26 + 0.16 * (steel_alb[r_st0:r_st1].mean(axis=-1) - 0.5) + 0.06 * fbm2[r_st0:r_st1]
    wh_alb[r_st0:r_st1] = np.stack([st_lum * 0.96, st_lum * 0.99, st_lum * 1.05], axis=-1)
    wh_rgh[r_st0:r_st1] = np.clip(0.34 + 0.14 * fbm1[r_st0:r_st1], 0.22, 0.54)
    wh_met[r_st0:r_st1] = 0.91
    wh_ao[r_st0:r_st1] = 0.94
    wh_h[r_st0:r_st1] = 0.16 * fbm2[r_st0:r_st1]

    r_ld = int(0.84 * S)
    ld_lum = 0.24 + 0.10 * (lead_alb[r_ld:].mean(axis=-1) - 0.35) + 0.05 * fbm1[r_ld:]
    wh_alb[r_ld:] = np.stack([ld_lum * 0.95, ld_lum * 0.98, ld_lum * 1.06], axis=-1)
    wh_rgh[r_ld:] = np.clip(0.58 + 0.12 * fbm1[r_ld:], 0.46, 0.76)
    wh_met[r_ld:] = 0.72
    wh_ao[r_ld:] = 0.92
    wh_h[r_ld:] = 0.14 * fbm1[r_ld:]
    wh_nrm = _blend_normals(_height_to_normal(wh_h, strength=2.2), porcelain_nrm, 0.30)
    wh_nrm[r_st0:r_st1] = _blend_normals(_height_to_normal(wh_h[r_st0:r_st1], strength=2.4), steel_nrm[r_st0:r_st1], 0.45)
    wh_nrm[r_ld:] = _blend_normals(_height_to_normal(wh_h[r_ld:], strength=2.0), lead_nrm[r_ld:], 0.45)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 1, np.clip(wh_alb, 0, 1), np.stack([wh_ao, wh_rgh, wh_met], -1), wh_nrm)

    # ==========================================================================
    # ATLAS 1: STONE, TURQUOISE TILE, SLATE, WOODS, LACQUER, TEXTILES & PECHA
    # ==========================================================================
    a1_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    a1_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    a1_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # --- A1 Q0: [0..0.54] tibetan_granite, [0.58..1.00] turquoise_kashi_verd ---
    g_lum = ganch_alb.mean(axis=-1)
    ax_e = np.minimum((xx * 3.0) % 1.0, 1.0 - ((xx * 3.0) % 1.0))
    ay_e = np.minimum((yy * 6.0) % 1.0, 1.0 - ((yy * 6.0) % 1.0))
    mortar = np.exp(-((np.minimum(ax_e, ay_e) / 0.022) ** 2))
    gr_v = 0.52 + 0.14 * (g_lum - 0.65) + 0.10 * (fbm1 - 0.5)
    gr_alb = np.stack([gr_v * 1.02, gr_v * 0.99, gr_v * 0.94], axis=-1) * (1.0 - 0.30 * mortar[..., None])
    gr_rgh = np.clip(0.58 + 0.16 * fbm2 + 0.18 * mortar, 0.42, 0.86)
    gr_met = np.full((S, S), 0.02, dtype=np.float32)
    gr_ao = np.clip(0.96 - 0.36 * mortar, 0.52, 1.0)
    gr_h = 0.20 * fbm1 - 0.50 * mortar

    r_tk = int(0.58 * S)
    tk_lum = kashi_alb[r_tk:].mean(axis=-1)
    gr_alb[r_tk:] = 0.55 * kashi_alb[r_tk:] + 0.45 * np.stack(
        [0.10 + 0.14 * fbm1[r_tk:], 0.56 + 0.20 * tk_lum, 0.58 + 0.18 * fbm2[r_tk:]], axis=-1
    )
    gr_rgh[r_tk:] = np.clip(0.18 + 0.22 * (1.0 - tk_lum), 0.12, 0.46)
    gr_met[r_tk:] = 0.18
    gr_ao[r_tk:] = np.clip(0.82 + 0.18 * tk_lum, 0.68, 1.0)
    gr_h[r_tk:] = 0.30 * tk_lum
    gr_nrm = _blend_normals(_height_to_normal(gr_h, strength=2.6), ganch_nrm, 0.42)
    gr_nrm[r_tk:] = _blend_normals(_height_to_normal(gr_h[r_tk:], strength=2.4), kashi_nrm[r_tk:], 0.50)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 0, np.clip(gr_alb, 0, 1), np.stack([gr_ao, gr_rgh, gr_met], -1), gr_nrm)

    # --- A1 Q1: [0..0.54] carved_black_slate, [0.58..1.00] opal_velvet_tray ---
    ob_lum = obsidian_alb.mean(axis=-1)
    vein = np.exp(-((np.abs(np.sin(math.pi * (xx * 2.0 + yy * 1.5 + 0.38 * fbm1))) / 0.045) ** 2))
    sl_v = 0.13 + 0.07 * fbm2 + 0.05 * (ob_lum - 0.25)
    sl_alb = np.stack([sl_v * 0.96, sl_v * 0.99, sl_v * 1.06], axis=-1)
    sl_alb = sl_alb * (1.0 - 0.35 * vein[..., None]) + np.array([0.62, 0.50, 0.26], np.float32) * (0.35 * vein[..., None])
    sl_rgh = np.clip(0.26 + 0.14 * fbm1 - 0.06 * vein, 0.18, 0.48)
    sl_met = np.full((S, S), 0.05, dtype=np.float32)
    sl_ao = np.full((S, S), 0.95, dtype=np.float32)
    sl_h = 0.10 * fbm2

    r_op = int(0.58 * S)
    v_lum = velvet_alb[r_op:].mean(axis=-1)
    # Velvet plush mixed with iridescent fire/crystal opal cabochon shimmer
    opal_fire = opal_alb[r_op:]
    fire_mask = np.clip((fbm1[r_op:] - 0.52) * 3.2, 0.0, 1.0)
    velv_col = np.stack([0.14 + 0.18 * v_lum, 0.05 + 0.08 * v_lum, 0.22 + 0.24 * v_lum], axis=-1)
    irid_col = np.stack(
        [0.35 + 0.60 * opal_fire[..., 0], 0.55 + 0.42 * opal_fire[..., 1], 0.75 + 0.25 * fbm2[r_op:]], axis=-1
    )
    sl_alb[r_op:] = velv_col * (1.0 - 0.72 * fire_mask[..., None]) + irid_col * (0.72 * fire_mask[..., None])
    sl_rgh[r_op:] = 0.78 * (1.0 - fire_mask) + 0.12 * fire_mask
    sl_met[r_op:] = 0.04 * (1.0 - fire_mask) + 0.35 * fire_mask
    sl_ao[r_op:] = 0.90 + 0.09 * fire_mask
    sl_h[r_op:] = 0.12 * v_lum + 0.35 * fire_mask
    sl_nrm = _blend_normals(_height_to_normal(sl_h, strength=2.0), obsidian_nrm, 0.38)
    sl_nrm[r_op:] = _blend_normals(_height_to_normal(sl_h[r_op:], strength=2.2), velvet_nrm[r_op:], 0.45)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 0, np.clip(sl_alb, 0, 1), np.stack([sl_ao, sl_rgh, sl_met], -1), sl_nrm)

    # --- A1 Q2: [0..0.46] rosewood_cedar, [0.50..0.74] cinnabar_lacquer, [0.78..1.00] order_blue_lacquer ---
    w_grain = 0.5 * wood_alb.mean(axis=-1) + 0.5 * kundal_alb.mean(axis=-1)
    plank = np.exp(-((np.minimum((yy * 8.0) % 1.0, 1.0 - ((yy * 8.0) % 1.0)) / 0.035) ** 2))
    wd_alb = np.stack([0.36 + 0.24 * w_grain, 0.18 + 0.14 * w_grain, 0.10 + 0.08 * w_grain], axis=-1) * (1.0 - 0.32 * plank[..., None])
    wd_rgh = np.clip(0.36 + 0.18 * (1.0 - w_grain) + 0.14 * plank, 0.26, 0.68)
    wd_met = np.full((S, S), 0.03, dtype=np.float32)
    wd_ao = np.clip(0.96 - 0.32 * plank, 0.60, 1.0)
    wd_h = 0.16 * w_grain - 0.40 * plank

    r_cn0, r_cn1 = int(0.50 * S), int(0.74 * S)
    cg = w_grain[r_cn0:r_cn1]
    wd_alb[r_cn0:r_cn1] = np.stack([0.58 + 0.22 * cg, 0.11 + 0.07 * cg, 0.08 + 0.05 * cg], axis=-1)
    wd_rgh[r_cn0:r_cn1] = np.clip(0.24 + 0.14 * (1.0 - cg), 0.18, 0.44)
    wd_ao[r_cn0:r_cn1] = 0.95
    wd_h[r_cn0:r_cn1] = 0.08 * cg

    r_ob = int(0.78 * S)
    bg = w_grain[r_ob:]
    wd_alb[r_ob:] = np.stack([0.09 + 0.07 * bg, 0.18 + 0.13 * bg, 0.38 + 0.20 * bg], axis=-1)
    wd_rgh[r_ob:] = np.clip(0.30 + 0.16 * (1.0 - bg), 0.22, 0.52)
    wd_ao[r_ob:] = 0.95
    wd_h[r_ob:] = 0.09 * bg
    wd_nrm = _blend_normals(_height_to_normal(wd_h, strength=2.2), kundal_nrm, 0.42)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 1, np.clip(wd_alb, 0, 1), np.stack([wd_ao, wd_rgh, wd_met], -1), wd_nrm)

    # --- A1 Q3: [0..0.46] pecha_paper_script, [0.50..0.76] tul_reed_mat, [0.80..1.00] azure_quilted_blanket ---
    tp_lum = tapa_alb.mean(axis=-1)
    tx_alb = np.stack([0.90 + 0.08 * (tp_lum - 0.5), 0.85 + 0.08 * (tp_lum - 0.5), 0.73 + 0.08 * (tp_lum - 0.5)], axis=-1)
    tx_rgh = np.full((S, S), 0.72, dtype=np.float32)
    tx_met = np.zeros((S, S), dtype=np.float32)
    tx_ao = np.full((S, S), 0.96, dtype=np.float32)
    tx_h = 0.10 * fbm1

    # Print Historians' Pecha Folio Borders + Book-Hand Lines + Evidence Marks (◉ ◌ △) on [0..0.46]
    r_pp = int(0.46 * S)
    pp_img = Image.new("L", (S, r_pp), 0)
    pdraw = ImageDraw.Draw(pp_img)
    # Two pecha folio boxes stacked so oblong sheets map cleanly
    for f_idx in range(2):
        fy0 = int(f_idx * (r_pp / 2) + 18)
        fy1 = int((f_idx + 1) * (r_pp / 2) - 18)
        pdraw.rectangle([28, fy0, S - 28, fy1], outline=210, width=4)
        pdraw.rectangle([38, fy0 + 8, S - 38, fy1 - 8], outline=165, width=2)
        pdraw.line([(96, fy0 + 8), (96, fy1 - 8)], fill=180, width=2)
        pdraw.line([(S - 96, fy0 + 8), (S - 96, fy1 - 8)], fill=180, width=2)
        draw_eight_spoked_wheel(pdraw, 62.0, 0.5 * (fy0 + fy1), 20.0, color=215, width=2)
        # 5 lines of Historians' rounded book-hand calligraphy + right-margin ◉ ◌ △ marks!
        for ln in range(5):
            ly = int(fy0 + 24 + ln * ((fy1 - fy0 - 44) / 4.5))
            x_cur = 114
            rng_p = np.random.default_rng(700 + f_idx * 31 + ln)
            while x_cur < S - 135:
                w_len = int(rng_p.integers(22, 68))
                # Draw rounded book-hand ascenders/arches (zero English text, pure calligraphic strokes)
                pts = []
                for sx in range(0, w_len, 6):
                    sy = ly + int(4.5 * math.sin(sx * 0.42 + ln))
                    pts.append((x_cur + sx, sy))
                if len(pts) >= 2:
                    pdraw.line(pts, fill=235, width=3)
                x_cur += w_len + int(rng_p.integers(12, 22))
            mx, my = S - 62, ly
            if (ln + f_idx) % 3 == 0:
                pdraw.ellipse([mx - 9, my - 9, mx + 9, my + 9], outline=240, width=2)
                pdraw.ellipse([mx - 3, my - 3, mx + 3, my + 3], fill=240)
            elif (ln + f_idx) % 3 == 1:
                pdraw.ellipse([mx - 8, my - 8, mx + 8, my + 8], outline=215, width=2)
            else:
                pdraw.polygon([(mx, my - 9), (mx + 9, my + 8), (mx - 9, my + 8)], outline=230, width=2)

    ink_m = np.asarray(pp_img.filter(ImageFilter.GaussianBlur(radius=0.4)), dtype=np.float32) / 255.0
    tx_alb[:r_pp] = tx_alb[:r_pp] * (1.0 - 0.82 * ink_m[..., None]) + np.array([0.12, 0.09, 0.08], np.float32) * (0.82 * ink_m[..., None])
    tx_rgh[:r_pp] = 0.76 - 0.15 * ink_m
    tx_h[:r_pp] -= 0.18 * ink_m

    # [0.50..0.76]: Woven golden tul-reed mat
    r_tr0, r_tr1 = int(0.50 * S), int(0.76 * S)
    rm_lum = ramie_alb[r_tr0:r_tr1].mean(axis=-1)
    weave = 0.5 + 0.5 * np.sin(TAU * xx[r_tr0:r_tr1] * 48.0) * np.sin(TAU * yy[r_tr0:r_tr1] * 32.0)
    tx_alb[r_tr0:r_tr1] = np.stack(
        [0.68 + 0.18 * rm_lum + 0.08 * weave, 0.56 + 0.16 * rm_lum + 0.07 * weave, 0.30 + 0.10 * rm_lum], axis=-1
    )
    tx_rgh[r_tr0:r_tr1] = 0.68 + 0.12 * (1.0 - weave)
    tx_ao[r_tr0:r_tr1] = 0.82 + 0.16 * weave
    tx_h[r_tr0:r_tr1] = 0.28 * weave

    # [0.80..1.00]: Deep-azure quilted Dream-Cot blanket
    r_az = int(0.80 * S)
    ql_lum = quilt_alb[r_az:].mean(axis=-1)
    tx_alb[r_az:] = np.stack([0.07 + 0.08 * ql_lum, 0.19 + 0.18 * ql_lum, 0.46 + 0.26 * ql_lum], axis=-1)
    tx_rgh[r_az:] = 0.74 + 0.10 * (1.0 - ql_lum)
    tx_ao[r_az:] = 0.80 + 0.18 * ql_lum
    tx_h[r_az:] = 0.24 * ql_lum
    tx_nrm = _blend_normals(_height_to_normal(tx_h, strength=2.2), tapa_nrm, 0.35)
    tx_nrm[r_tr0:r_tr1] = _blend_normals(_height_to_normal(tx_h[r_tr0:r_tr1], strength=2.5), ramie_nrm[r_tr0:r_tr1], 0.45)
    tx_nrm[r_az:] = _blend_normals(_height_to_normal(tx_h[r_az:], strength=2.4), quilt_nrm[r_az:], 0.50)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 1, np.clip(tx_alb, 0, 1), np.stack([tx_ao, tx_rgh, tx_met], -1), tx_nrm)

    def _encode_jpg(arr: np.ndarray, quality: int = 82, subsampling: int = 2, out_res: int = 1024) -> bytes:
        im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
        if out_res != im.width:
            # 2x supersampled Lanczos downsample from 2048x2048 -> 1024x1024 (16px periodic gutter preserved!)
            im = im.resize((out_res, out_res), Image.Resampling.LANCZOS)
        buf = io.BytesIO()
        im.save(buf, format="JPEG", quality=quality, optimize=True, subsampling=subsampling)
        return buf.getvalue()

    b0_alb = _encode_jpg(a0_alb, quality=84, subsampling=1, out_res=1024)
    b0_orm = _encode_jpg(a0_orm, quality=80, subsampling=2, out_res=1024)
    b0_nrm = _encode_jpg(a0_nrm, quality=86, subsampling=1, out_res=1024)
    b1_alb = _encode_jpg(a1_alb, quality=84, subsampling=1, out_res=1024)
    b1_orm = _encode_jpg(a1_orm, quality=80, subsampling=2, out_res=1024)
    b1_nrm = _encode_jpg(a1_nrm, quality=86, subsampling=1, out_res=1024)
    kb = (len(b0_alb) + len(b0_orm) + len(b0_nrm) + len(b1_alb) + len(b1_orm) + len(b1_nrm)) / 1024.0
    print(f"[PBR] Shared 2x-supersampled 1024x1024 2-atlas payload: {kb:.1f} KiB ({kb / 1024.0:.3f} MiB)")
    return b0_alb, b0_orm, b0_nrm, b1_alb, b1_orm, b1_nrm


# ==============================================================================
# 3. PARAMETRIC GEOMETRY KERNEL & SCENE-GRAPH GLB PACKER
# ==============================================================================

# (atlas_idx, qx, qy, v_min, v_max)
UV_REGION_SPEC: Dict[str, Tuple[int, int, int, float, float]] = {
    "copper_drum": (0, 0, 0, 0.00, 0.64),
    "copper": (0, 0, 0, 0.68, 1.00),
    "brass": (0, 1, 0, 0.00, 0.56),
    "brass_scale": (0, 1, 0, 0.60, 1.00),
    "gilt_bronze": (0, 0, 1, 0.00, 0.52),
    "gold_bullion": (0, 0, 1, 0.56, 0.80),
    "speculum": (0, 0, 1, 0.84, 1.00),
    "ancient_white": (0, 1, 1, 0.00, 0.52),
    "steel": (0, 1, 1, 0.56, 0.80),
    "lead": (0, 1, 1, 0.84, 1.00),
    "granite": (1, 0, 0, 0.00, 0.54),
    "turquoise_tile": (1, 0, 0, 0.58, 1.00),
    "black_slate": (1, 1, 0, 0.00, 0.54),
    "opal_velvet": (1, 1, 0, 0.58, 1.00),
    "rosewood": (1, 0, 1, 0.00, 0.46),
    "cinnabar": (1, 0, 1, 0.50, 0.74),
    "order_blue": (1, 0, 1, 0.78, 1.00),
    "pecha_paper": (1, 1, 1, 0.00, 0.46),
    "tul_reed": (1, 1, 1, 0.50, 0.76),
    "azure_blanket": (1, 1, 1, 0.80, 1.00),
    # Special non-atlas materials:
    "moonglass_blue": (-1, 0, 0, 0.0, 1.0),
    "clear_glass": (-1, 0, 0, 0.0, 1.0),
    "turquoise_glow": (-1, 0, 0, 0.0, 1.0),
    "hot_gold_glow": (-1, 0, 0, 0.0, 1.0),
}

REGION_TO_MAT: Dict[str, str] = {
    "copper_drum": "mat_atlas_metals",
    "copper": "mat_atlas_metals",
    "brass": "mat_atlas_metals",
    "brass_scale": "mat_atlas_metals",
    "gilt_bronze": "mat_atlas_metals",
    "gold_bullion": "mat_atlas_metals",
    "speculum": "mat_atlas_metals",
    "ancient_white": "mat_atlas_metals",
    "steel": "mat_atlas_metals",
    "lead": "mat_atlas_metals",
    "granite": "mat_atlas_surfaces",
    "turquoise_tile": "mat_atlas_surfaces",
    "black_slate": "mat_atlas_surfaces",
    "opal_velvet": "mat_atlas_surfaces",
    "rosewood": "mat_atlas_surfaces",
    "cinnabar": "mat_atlas_surfaces",
    "order_blue": "mat_atlas_surfaces",
    "pecha_paper": "mat_atlas_surfaces",
    "tul_reed": "mat_atlas_surfaces",
    "azure_blanket": "mat_atlas_surfaces",
    "moonglass_blue": "mat_moonglass_blue",
    "clear_glass": "mat_clear_draft_glass",
    "turquoise_glow": "mat_turquoise_glow",
    "hot_gold_glow": "mat_hot_gold_glow",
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
    y_ax = axis_dir.astype(np.float64)
    y_ax /= np.linalg.norm(y_ax)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= np.linalg.norm(x_ax)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


class MultiMatMeshBuilder:
    """Accumulates right-handed CCW triangles with auto-Lengyel tangents grouped by glTF material."""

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
        atlas_id, qx, qy, vmin, vmax = UV_REGION_SPEC[region]
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        n_len = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(n_len > 1e-8, n / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))
        uv_mapped = uv01.astype(np.float32) if atlas_id < 0 else _uv_in_quadrant(uv01, qx, qy, vmin, vmax)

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
    ) -> None:
        prof = np.asarray(profile_ra, dtype=np.float32)
        n_pts = len(prof)
        if n_pts < 2:
            return
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        s_cum = np.concatenate([[0.0], np.cumsum(ds)])
        total_s = max(float(s_cum[-1]), 1e-5)
        seg_per_panel = max(1, n_seg // max(1, u_panels))

        for p_start in range(0, n_seg, seg_per_panel):
            p_end = min(n_seg, p_start + seg_per_panel)
            cols = p_end - p_start + 1
            ang = theta0 + (theta1 - theta0) * (np.arange(p_start, p_end + 1, dtype=np.float32) / n_seg)
            u_vals = np.linspace(0.0, 1.0, cols, dtype=np.float32)
            ca, sa = np.cos(ang), np.sin(ang)

            for i in range(n_pts - 1):
                r0, a0 = float(prof[i, 0]), float(prof[i, 1])
                r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
                if r0 < 1e-6 and r1 < 1e-6:
                    continue
                v0 = ((s_cum[i] / total_s) * v_panels) % 1.0
                v1_raw = (s_cum[i + 1] / total_s) * v_panels
                if int(v1_raw) > int((s_cum[i] / total_s) * v_panels) and abs(v1_raw - round(v1_raw)) < 1e-5:
                    v1 = 1.0
                else:
                    v1 = v1_raw % 1.0
                    if v1 <= v0:
                        v1 = min(1.0, v0 + max(0.05, float(ds[i] / total_s) * v_panels))

                dr_seg = r1 - r0
                da_seg = a1 - a0
                seg_len = math.hypot(dr_seg, da_seg)
                if seg_len < 1e-7:
                    continue
                nr_p = da_seg / seg_len
                na_p = -dr_seg / seg_len

                if smooth_profile:
                    def _vn(k_idx: int) -> Tuple[float, float]:
                        ar, aa = 0.0, 0.0
                        for s_i in (k_idx - 1, k_idx):
                            if 0 <= s_i < n_pts - 1:
                                dr_i = float(prof[s_i + 1, 0] - prof[s_i, 0])
                                da_i = float(prof[s_i + 1, 1] - prof[s_i, 1])
                                sl = math.hypot(dr_i, da_i)
                                if sl > 1e-7:
                                    ar += da_i / sl
                                    aa += -dr_i / sl
                        al = math.hypot(ar, aa)
                        return (ar / al, aa / al) if al > 1e-7 else (nr_p, na_p)
                    nr0, na0 = _vn(i)
                    nr1, na1 = _vn(i + 1)
                else:
                    nr0, na0 = nr_p, na_p
                    nr1, na1 = nr_p, na_p

                def _ring3(rv: float, av: float, nr: float, na: float) -> Tuple[np.ndarray, np.ndarray]:
                    if axis == "y":
                        return (
                            np.column_stack([rv * sa, np.full(cols, av, np.float32), rv * ca]),
                            np.column_stack([nr * sa, np.full(cols, na, np.float32), nr * ca]),
                        )
                    elif axis == "x":
                        return (
                            np.column_stack([np.full(cols, av, np.float32), rv * ca, rv * sa]),
                            np.column_stack([np.full(cols, na, np.float32), nr * ca, nr * sa]),
                        )
                    else:
                        return (
                            np.column_stack([rv * ca, rv * sa, np.full(cols, av, np.float32)]),
                            np.column_stack([nr * ca, nr * sa, np.full(cols, na, np.float32)]),
                        )

                p_r0, n_r0 = _ring3(r0, a0, nr0, na0)
                p_r1, n_r1 = _ring3(r1, a1, nr1, na1)

                if smooth_radial:
                    pos = np.vstack([p_r0, p_r1])
                    nrm = np.vstack([n_r0, n_r1])
                    uv = np.vstack([
                        np.column_stack([u_vals, np.full(cols, v0, np.float32)]),
                        np.column_stack([u_vals, np.full(cols, v1, np.float32)]),
                    ])
                    k = np.arange(cols - 1, dtype=np.uint32)
                    tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
                    self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)
                else:
                    q = cols - 1
                    v_a, v_b, v_c, v_d = p_r0[:-1], p_r0[1:], p_r1[1:], p_r1[:-1]
                    fn = np.cross(v_b - v_a, v_d - v_a)
                    low_fn = np.linalg.norm(fn, axis=-1) < 1e-9
                    if np.any(low_fn):
                        fn[low_fn] = np.cross(v_c[low_fn] - v_b[low_fn], v_d[low_fn] - v_b[low_fn])
                    ref_n = 0.5 * (n_r0[:-1] + n_r1[1:])
                    fn[np.einsum("ij,ij->i", fn, ref_n) < 0.0] *= -1.0
                    pos = np.empty((q * 4, 3), dtype=np.float32)
                    pos[0::4], pos[1::4], pos[2::4], pos[3::4] = v_a, v_b, v_c, v_d
                    nrm = np.repeat(fn, 4, axis=0)
                    uv = np.empty((q * 4, 2), dtype=np.float32)
                    uv[0::4] = np.column_stack([u_vals[:-1], np.full(q, v0, np.float32)])
                    uv[1::4] = np.column_stack([u_vals[1:], np.full(q, v0, np.float32)])
                    uv[2::4] = np.column_stack([u_vals[1:], np.full(q, v1, np.float32)])
                    uv[3::4] = np.column_stack([u_vals[:-1], np.full(q, v1, np.float32)])
                    bk = np.arange(q, dtype=np.uint32) * 4
                    tris = np.column_stack([bk, bk + 1, bk + 2, bk, bk + 2, bk + 3]).reshape(-1)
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
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, u_panels=u_panels, smooth_radial=smooth, rot=rot, offset=center)

    def add_sphere(
        self,
        region: str,
        radius: float,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        n_seg: int = 28,
        n_rings: int = 14,
        phi0: float = -0.5 * math.pi,
        phi1: float = +0.5 * math.pi,
    ) -> None:
        phis = np.linspace(phi0, phi1, n_rings + 1, dtype=np.float32)
        prof = [(max(0.0, radius * float(math.cos(p))), radius * float(math.sin(p))) for p in phis]
        self.add_lathe(region, prof, n_seg=n_seg, axis="y", u_panels=4, smooth_radial=True, smooth_profile=True, offset=center)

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
        b = min(bevel, 0.30 * (r_out - r_in), 0.30 * abs(a1 - a0))
        if b > 1e-3 and (r_out - r_in) > 0.02:
            prof = [
                (r_in, a0), (r_out - b, a0), (r_out, a0 + b),
                (r_out, a1 - b), (r_out - b, a1), (r_in, a1), (r_in, a0),
            ]
        else:
            prof = [(r_in, a0), (r_out, a0), (r_out, a1), (r_in, a1), (r_in, a0)]
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, u_panels=u_panels, smooth_radial=smooth, rot=rot, offset=offset)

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
            region, prof, n_seg=n_maj, axis=axis, u_panels=u_panels,
            smooth_radial=True, smooth_profile=True, theta0=arc0, theta1=arc1, rot=rot, offset=offset
        )

    def add_tube_between(
        self,
        region: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 14,
        caps: bool = True,
    ) -> None:
        p0_a = np.asarray(p0, dtype=np.float32)
        p1_a = np.asarray(p1, dtype=np.float32)
        d = p1_a - p0_a
        length = float(np.linalg.norm(d))
        if length < 1e-5:
            return
        self.add_cylinder(
            region, r_bot=r0, r_top=r0 if r1 is None else r1, h=length,
            n_seg=n_seg, axis="y", center=tuple(0.5 * (p0_a + p1_a)),
            cap_bot=caps, cap_top=caps, rot=_basis_from_dir(d)
        )

    def add_box(
        self,
        region: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        bevel: float = 0.0,
    ) -> None:
        hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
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
        uv = np.tile(np.array([[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)
        if bevel > 1e-4:
            # Subtle decorative edge trim molding along top/bottom perimeter if requested
            b = min(bevel, 0.15 * min(size))
            self.add_box(region, (size[0] + 2 * b, b, size[2] + 2 * b), (center[0], center[1] + hy - 0.5 * b, center[2]), rot=rot)

    def add_chain_between(
        self,
        region: str,
        p0: Tuple[float, float, float],
        p1: Tuple[float, float, float],
        n_links: int = 9,
        link_r: float = 0.016,
        wire_r: float = 0.0045,
    ) -> None:
        """Interlocking alternating-90-deg Torus links (pitfalls.md §7)."""
        a = np.asarray(p0, dtype=np.float32)
        b = np.asarray(p1, dtype=np.float32)
        rot_dir = _basis_from_dir(b - a)
        for i in range(n_links):
            t = (i + 0.5) / n_links
            c = a * (1.0 - t) + b * t
            r_link = rot_dir @ (_rot_x(0.5 * math.pi) if i % 2 == 0 else (_rot_y(0.5 * math.pi) @ _rot_x(0.5 * math.pi)))
            self.add_torus(region, link_r, wire_r, n_maj=12, n_min=6, axis="y", u_panels=2, rot=r_link, offset=c)

    def add_spoked_wheel(
        self,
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
        c_arr = np.asarray(center, dtype=np.float32)
        r_mat = np.eye(3, dtype=np.float32) if rot is None else rot
        if axis == "x":
            local_r = r_mat @ _rot_z(-0.5 * math.pi)
        elif axis == "z":
            local_r = r_mat @ _rot_x(0.5 * math.pi)
        else:
            local_r = r_mat
        self.add_annulus(region_rim, r_inner_rim, r_outer, -0.5 * thick, +0.5 * thick, n_seg=n_seg, axis="y", bevel=0.18 * thick, rot=local_r, offset=c_arr)
        self.add_annulus(region_spoke, 0.30 * r_hub, r_hub, -0.75 * thick, +0.75 * thick, n_seg=max(12, n_seg // 2), axis="y", bevel=0.12 * thick, rot=local_r, offset=c_arr)
        spoke_len = (r_inner_rim - r_hub) + 0.015
        r_mid = 0.5 * (r_inner_rim + r_hub)
        for k in range(n_spokes):
            a = k * TAU / n_spokes
            p_sp = np.array([r_mid * math.sin(a), 0.0, r_mid * math.cos(a)], dtype=np.float32)
            sp_rot = local_r @ _rot_y(a) @ _rot_x(0.5 * math.pi)
            self.add_cylinder(
                region_spoke, r_bot=0.28 * thick, r_top=0.22 * thick, h=spoke_len,
                n_seg=10, axis="y", center=tuple(c_arr + local_r @ p_sp), cap_bot=False, cap_top=False, rot=sp_rot
            )
        if with_handle:
            hp = np.array([0.0, 1.8 * thick, 0.5 * (r_outer + r_inner_rim)], dtype=np.float32)
            self.add_cylinder("rosewood", r_bot=0.014, r_top=0.018, h=3.4 * thick, n_seg=12, axis="y", center=tuple(c_arr + local_r @ hp), rot=local_r)

    def compile_primitives(self) -> List[Dict[str, Any]]:
        out: List[Dict[str, Any]] = []
        for mat in sorted(self._pos.keys()):
            pos = np.vstack(self._pos[mat]).astype(np.float32)
            nrm = np.vstack(self._nrm[mat]).astype(np.float32)
            uv = np.vstack(self._uv[mat]).astype(np.float32)
            idx = np.concatenate(self._idx[mat]).astype(np.uint32)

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

            assert not np.isnan(pos).any() and not np.isnan(nrm).any() and not np.isnan(tangent).any()
            out.append({"material": mat, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


def build_convex_cylinder_collider(
    radius: float, y0: float, y1: float, cx: float = 0.0, cz: float = 0.0, n_seg: int = 16
) -> Dict[str, np.ndarray]:
    ang = np.linspace(0.0, TAU, n_seg, endpoint=False, dtype=np.float32)
    sa, ca = np.sin(ang), np.cos(ang)
    bot_ring = np.column_stack([cx + radius * sa, np.full(n_seg, y0, np.float32), cz + radius * ca])
    top_ring = np.column_stack([cx + radius * sa, np.full(n_seg, y1, np.float32), cz + radius * ca])
    pos = np.vstack([bot_ring, top_ring, [[cx, y0, cz]], [[cx, y1, cz]]]).astype(np.float32)
    nrm = np.zeros_like(pos)
    nrm[:n_seg] = np.column_stack([sa, np.full(n_seg, -0.3, np.float32), ca])
    nrm[n_seg : 2 * n_seg] = np.column_stack([sa, np.full(n_seg, +0.3, np.float32), ca])
    nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True) + 1e-8
    nrm[2 * n_seg] = [0.0, -1.0, 0.0]
    nrm[2 * n_seg + 1] = [0.0, +1.0, 0.0]
    tris: List[Tuple[int, int, int]] = []
    ibc, itc = 2 * n_seg, 2 * n_seg + 1
    for k in range(n_seg):
        kn = (k + 1) % n_seg
        tris.append((k, kn, n_seg + kn))
        tris.append((k, n_seg + kn, n_seg + k))
        tris.append((ibc, kn, k))
        tris.append((itc, n_seg + k, n_seg + kn))
    return {"pos": pos, "nrm": nrm.astype(np.float32), "idx": np.asarray(tris, dtype=np.uint16).reshape(-1)}


def build_convex_box_collider(
    size: Tuple[float, float, float], y0: float, cx: float = 0.0, cz: float = 0.0
) -> Dict[str, np.ndarray]:
    hx, hy, hz = 0.5 * size[0], 0.5 * size[1], 0.5 * size[2]
    cy = y0 + hy
    faces = [
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
    ]
    pos = np.array([v for f, _ in faces for v in f], dtype=np.float32) + np.array([cx, cy, cz], dtype=np.float32)
    nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
    k = np.arange(6, dtype=np.uint16) * 4
    idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
    return {"pos": pos, "nrm": nrm, "idx": idx}


class SceneNodeSpec:
    """Declarative glTF 2.0 node with optional visual MultiMatMeshBuilder or convex collider."""

    def __init__(
        self,
        name: str,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[Tuple[float, float, float, float]] = None,
        visual: Optional[MultiMatMeshBuilder] = None,
        collider: Optional[Dict[str, np.ndarray]] = None,
        children: Optional[List["SceneNodeSpec"]] = None,
    ) -> None:
        self.name = name
        self.translation = translation
        self.rotation_quat = rotation_quat
        self.visual = visual
        self.collider = collider
        self.children: List["SceneNodeSpec"] = children or []


def export_hero_glb(
    out_path: Path,
    scene_name: str,
    root_node: SceneNodeSpec,
    atlases_jpg: Tuple[bytes, bytes, bytes, bytes, bytes, bytes],
) -> Tuple[int, int, Tuple[np.ndarray, np.ndarray]]:
    """Pack a SceneNodeSpec hierarchy into a standalone binary glTF 2.0 (.glb) and audit bounds & Pivots."""
    # Safety check: zero -convcolonly colliders allowed anywhere inside a Pivot or moving branch!
    def _audit_tree(n: SceneNodeSpec, under_moving: bool) -> None:
        is_moving = under_moving or ("Pivot" in n.name) or n.name.endswith(("RamNode", "CarriageNode", "PlatenBlockNode")) or n.name.startswith("LouvreBlade_")
        if n.collider is not None or n.name.endswith("-convcolonly"):
            assert not is_moving, f"Illegal collider '{n.name}' placed under moving Pivot branch!"
        for ch in n.children:
            _audit_tree(ch, is_moving)

    _audit_tree(root_node, False)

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

    img_names = [
        "atlas_metals_albedo", "atlas_metals_orm", "atlas_metals_normal",
        "atlas_surfaces_albedo", "atlas_surfaces_orm", "atlas_surfaces_normal",
    ]
    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]
    for nm, jpg_b in zip(img_names, atlases_jpg):
        bv_i = _append_bv(jpg_b, target=None)
        img_i = len(images)
        images.append({"name": nm, "bufferView": bv_i, "mimeType": "image/jpeg"})
        textures.append({"sampler": 0, "source": img_i})

    def _atlas_mat(name: str, atlas_idx: int) -> Dict[str, Any]:
        tb = atlas_idx * 3
        return {
            "name": name,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tb + 0},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tb + 1},
            },
            "normalTexture": {"index": tb + 2, "scale": 1.0},
            "occlusionTexture": {"index": tb + 1, "strength": 0.85},
            "doubleSided": False,
        }

    materials_list: List[Dict[str, Any]] = [
        _atlas_mat("mat_atlas_metals", 0),
        _atlas_mat("mat_atlas_surfaces", 1),
        {
            "name": "mat_moonglass_blue",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "emissiveFactor": [0.05, 0.14, 0.28],
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.16, 0.44, 0.76, 0.78],
                "metallicFactor": 0.10,
                "roughnessFactor": 0.12,
            },
        },
        {
            "name": "mat_clear_draft_glass",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.72, 0.86, 0.92, 0.13],
                "metallicFactor": 0.04,
                "roughnessFactor": 0.08,
            },
        },
        {
            "name": "mat_turquoise_glow",
            "emissiveFactor": [0.22, 1.25, 1.15],
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.20, 0.92, 0.88, 1.0],
                "metallicFactor": 0.15,
                "roughnessFactor": 0.14,
            },
        },
        {
            "name": "mat_hot_gold_glow",
            "emissiveFactor": [1.30, 0.58, 0.08],
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.00, 0.72, 0.18, 1.0],
                "metallicFactor": 0.65,
                "roughnessFactor": 0.20,
            },
        },
    ]
    mat_index_map = {m["name"]: i for i, m in enumerate(materials_list)}

    meshes: List[Dict[str, Any]] = []
    nodes: List[Dict[str, Any]] = []
    total_tris = 0
    world_pts: List[np.ndarray] = []

    def _quat_to_mat3(q: Tuple[float, float, float, float]) -> np.ndarray:
        x, y, z, w = q
        return np.array([
            [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
            [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
            [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
        ], dtype=np.float32)

    def _emit_node(spec: SceneNodeSpec, parent_rot: np.ndarray, parent_pos: np.ndarray) -> int:
        nonlocal total_tris
        node_idx = len(nodes)
        nd: Dict[str, Any] = {
            "name": spec.name,
            "translation": [round(float(c), 5) for c in spec.translation],
        }
        loc_rot = np.eye(3, dtype=np.float32)
        if spec.rotation_quat is not None:
            nd["rotation"] = [round(float(c), 6) for c in spec.rotation_quat]
            loc_rot = _quat_to_mat3(spec.rotation_quat)
        w_rot = parent_rot @ loc_rot
        w_pos = parent_pos + parent_rot @ np.asarray(spec.translation, dtype=np.float32)

        nodes.append(nd)

        if spec.visual is not None:
            prims = spec.visual.compile_primitives()
            if prims:
                g_prims: List[Dict[str, Any]] = []
                for p in prims:
                    pos: np.ndarray = p["pos"]
                    idx: np.ndarray = p["idx"]
                    world_pts.append(pos @ w_rot.T + w_pos)
                    a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
                    a_nrm = _append_acc(p["nrm"], 5126, "VEC3", 34962)
                    a_tan = _append_acc(p["tan"], 5126, "VEC4", 34962)
                    a_uv = _append_acc(p["uv"], 5126, "VEC2", 34962)
                    a_idx = (
                        _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963)
                        if len(pos) <= 65535
                        else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                    )
                    total_tris += len(idx) // 3
                    g_prims.append({
                        "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                        "indices": a_idx,
                        "material": mat_index_map[str(p["material"])],
                        "mode": 4,
                    })
                m_idx = len(meshes)
                meshes.append({"name": f"{spec.name}Mesh", "primitives": g_prims})
                nd["mesh"] = m_idx
        elif spec.collider is not None:
            col = spec.collider
            a_pos = _append_acc(col["pos"], 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(col["nrm"], 5126, "VEC3", 34962)
            a_idx = _append_acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            total_tris += len(col["idx"]) // 3
            m_idx = len(meshes)
            meshes.append({
                "name": f"{spec.name}Mesh",
                "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm}, "indices": a_idx, "mode": 4}],
            })
            nd["mesh"] = m_idx

        if spec.children:
            ch_indices = [_emit_node(ch, w_rot, w_pos) for ch in spec.children]
            nd["children"] = ch_indices
        return node_idx

    _emit_node(root_node, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))

    gltf_dict = {
        "asset": {"version": "2.0", "generator": "Krator Wave 3 build_xanadu_oidong_hero_stations.py"},
        "scene": 0,
        "scenes": [{"name": scene_name, "nodes": [0]}],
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

    all_w = np.vstack(world_pts)
    return total_tris, total_len, (all_w.min(axis=0), all_w.max(axis=0))


# ==============================================================================
# 4. HERO STATION RIG BUILDERS (1..4)
# ==============================================================================

def build_theodiga_great_prayer_wheel() -> SceneNodeSpec:
    """
    1. godot/data/xanadu/theodiga_great_prayer_wheel.glb
       Envelope: Ø 2.60 m frame (r <= 1.30 m) x 5.50 m H (y in [0.000, 5.500]).
    """
    # --- Stationary StonePenstockPlinth (y = 0.000 .. 0.850 m) ---
    plinth = MultiMatMeshBuilder("StonePenstockPlinth")
    # Stepped octagonal-faceted Tibetan granite base ring (hollow turbine chamber r_in = 0.62 m)
    plinth.add_annulus("granite", 0.62, 1.25, 0.00, 0.16, n_seg=16, smooth=False, bevel=0.025)
    # Glazed turquoise Kashi-tile dado band
    plinth.add_annulus("turquoise_tile", 0.62, 1.18, 0.16, 0.30, n_seg=16, smooth=False, bevel=0.015)
    # Penstock race side piers (leaving Z water-race arch open on -Z and +Z between x in [-0.42, +0.42], y=0.16..0.64!)
    for sx in (-1.0, +1.0):
        plinth.add_box("granite", (0.38, 0.42, 1.92), (sx * 0.78, 0.51, 0.0))
        plinth.add_box("turquoise_tile", (0.40, 0.08, 1.96), (sx * 0.78, 0.69, 0.0))
    # Penstock arch Voussoir lintels on -Z and +Z
    for sz in (-1.0, +1.0):
        plinth.add_box("granite", (1.20, 0.16, 0.36), (0.0, 0.68, sz * 0.80))
        # Bronze tailrace trash-rack bars across the water-race arch
        for bx in np.linspace(-0.34, 0.34, 6):
            plinth.add_cylinder("gilt_bronze", 0.012, 0.012, 0.44, n_seg=8, center=(float(bx), 0.38, sz * 0.88))
        # Curved stone arch ring
        plinth.add_torus("turquoise_tile", 0.40, 0.045, n_maj=18, n_min=8, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.36, sz * 0.94))
    # Upper dressed granite deck cap (y = 0.72 .. 0.85 m) with central open bearing well (r_in = 0.56 m)
    plinth.add_annulus("granite", 0.56, 1.16, 0.72, 0.82, n_seg=16, smooth=False, bevel=0.02)
    plinth.add_annulus("gilt_bronze", 0.14, 0.58, 0.80, 0.85, n_seg=32, bevel=0.012)
    # 4 bronze spider arms supporting lower shaft step-bearing inside well
    for k in range(4):
        a = k * 0.5 * math.pi + 0.25 * math.pi
        plinth.add_box("gilt_bronze", (0.07, 0.06, 0.96), (0.0, 0.81, 0.0), rot=_rot_y(a))

    col_plinth = build_convex_cylinder_collider(radius=1.22, y0=0.00, y1=0.85, n_seg=16)

    # --- Stationary TopCanopyFrame (Ø 2.60 m outer eave span, y up to 5.500 m) ---
    canopy = MultiMatMeshBuilder("TopCanopyFrame")
    col_r = 1.13
    for k in range(4):
        a = (k + 0.5) * 0.5 * math.pi
        cx, cz = col_r * math.sin(a), col_r * math.cos(a)
        # Gilt-bronze lotus column base (y = 0.82 .. 1.06)
        canopy.add_lathe("gilt_bronze", [
            (0.135, 0.82), (0.145, 0.88), (0.115, 0.95), (0.125, 1.01), (0.092, 1.06)
        ], n_seg=20, offset=(cx, 0.0, cz))
        # Turned rosewood shaft (y = 1.06 .. 4.30) with gilt mid-bands
        canopy.add_cylinder("rosewood", 0.086, 0.076, 3.24, n_seg=20, center=(cx, 2.68, cz), cap_bot=False, cap_top=False)
        for by in (1.85, 2.75, 3.65):
            canopy.add_torus("gilt_bronze", 0.086, 0.014, n_maj=20, n_min=8, offset=(cx, by, cz))
        # Tibetan bowu bracket capital (y = 4.30 .. 4.56)
        canopy.add_lathe("cinnabar", [(0.078, 4.30), (0.135, 4.42), (0.155, 4.50), (0.120, 4.56)], n_seg=16, offset=(cx, 0.0, cz))
        canopy.add_box("gilt_bronze", (0.36, 0.10, 0.14), (cx, 4.52, cz), rot=_rot_y(a))
        canopy.add_box("gilt_bronze", (0.14, 0.10, 0.36), (cx, 4.52, cz), rot=_rot_y(a))

    # Cross-beams & upper shaft bearing collar at y = 4.58 m
    for a in (0.25 * math.pi, 0.75 * math.pi):
        canopy.add_box("rosewood", (0.14, 0.14, 2.24), (0.0, 4.60, 0.0), rot=_rot_y(a))
    canopy.add_annulus("gilt_bronze", 0.09, 0.24, 4.50, 4.66, n_seg=24, bevel=0.02)

    # Octagonal Rosewood & Gilt-Crown Lotus Eave Canopy (max radius = 1.300 m -> exact Ø 2.60 m, apex = 5.500 m!)
    canopy.add_annulus("rosewood", 0.86, 1.22, 4.64, 4.78, n_seg=8, smooth=False, bevel=0.02)
    canopy.add_annulus("cinnabar", 0.78, 1.26, 4.78, 4.88, n_seg=8, smooth=False, bevel=0.015)
    canopy.add_lathe("gilt_bronze", [
        (1.300, 4.86), (1.230, 4.94), (0.980, 5.08), (0.680, 5.20),
        (0.740, 5.23), (0.420, 5.34), (0.160, 5.40), (0.085, 5.45), (0.0, 5.500),
    ], n_seg=16, smooth_radial=False, u_panels=4)
    # 8 upturned gilt makara corner ribs
    for k in range(8):
        a = k * TAU / 8.0
        canopy.add_tube_between(
            "gilt_bronze",
            (0.68 * math.sin(a), 5.20, 0.68 * math.cos(a)),
            (1.29 * math.sin(a), 4.88, 1.29 * math.cos(a)),
            r0=0.022, r1=0.016, n_seg=10
        )

    # Stationary Hanging Bronze Temple Bell under +X eave beam (rung by ChimeStrikerPivot!)
    bell_x, bell_z = 1.10, 0.0
    canopy.add_chain_between("brass", (bell_x, 4.64, bell_z), (bell_x, 4.30, bell_z), n_links=5, link_r=0.018, wire_r=0.005)
    canopy.add_lathe("gilt_bronze", [
        (0.115, 4.02), (0.125, 4.04), (0.098, 4.12), (0.082, 4.22), (0.055, 4.28), (0.0, 4.30),
    ], n_seg=24, offset=(bell_x, 0.0, bell_z))
    canopy.add_sphere("brass", 0.026, center=(bell_x, 4.01, bell_z), n_seg=14, n_rings=8)

    # --- Articulated WheelShaftPivot at (0, 0.85, 0) (rotates around +Y!) ---
    drum = MultiMatMeshBuilder("GreatPrayerWheelDrum")
    # Central forged bronze shaft from y_local = -0.58 m (in water race) to +3.75 m (in canopy bearing)
    drum.add_cylinder("gilt_bronze", 0.082, 0.078, 4.33, n_seg=24, center=(0.0, 1.585, 0.0))

    # Bronze Water-Turbine Paddles below in penstock well (y_local = -0.48 .. -0.14 m, r_out = 0.50 m)
    drum.add_annulus("gilt_bronze", 0.082, 0.20, -0.48, -0.14, n_seg=24, bevel=0.015)
    drum.add_annulus("brass", 0.46, 0.50, -0.48, -0.42, n_seg=28)
    drum.add_annulus("brass", 0.46, 0.50, -0.20, -0.14, n_seg=28)
    for k in range(12):
        a = k * TAU / 12.0
        # Curved Pelton/Francis bronze water blade angled at 32 deg to catch penstock jet
        r_bl = _rot_y(a) @ _rot_y(0.55)
        drum.add_box("copper", (0.022, 0.28, 0.28), (0.33 * math.sin(a), -0.31, 0.33 * math.cos(a)), rot=r_bl)

    # Ø 1.85 m x 3.40 m Repousse Copper-and-Gold 8-Spoke Prayer Drum (r = 0.925 m, y_local = 0.20 .. 3.60 m)
    r_d = 0.925
    drum.add_cylinder("copper_drum", r_d, r_d, 3.40, n_seg=48, center=(0.0, 1.90, 0.0), cap_bot=False, cap_top=False, u_panels=6)

    # Bottom & Top 8-Spoked Cast Gilt-Bronze Wheel Crowns & Lotus Rims
    for y_end, sgn in ((0.20, -1.0), (3.60, +1.0)):
        drum.add_spoked_wheel("gilt_bronze", "gilt_bronze", r_outer=0.955, r_inner_rim=0.83, r_hub=0.18, thick=0.075, n_spokes=8, n_seg=40, axis="y", center=(0.0, y_end, 0.0))
        drum.add_lathe("turquoise_tile", [
            (0.84, y_end + sgn * 0.035), (0.945, y_end + sgn * 0.055), (0.910, y_end + sgn * 0.11), (0.72, y_end + sgn * 0.14), (0.08, y_end + sgn * 0.15)
        ][::(1 if sgn > 0 else -1)], n_seg=36)

    # 5 Raised Corded Gilt-Bronze Moulding Rings dividing the Tocharian Sound-Grid bands
    for y_band in (0.88, 1.56, 2.24, 2.92):
        drum.add_torus("gilt_bronze", r_d + 0.012, 0.022, n_maj=44, n_min=10, offset=(0.0, y_band, 0.0))

    # 8 Vertical Gilt-Bronze Rib Straps studded with Turquoise Cabochons
    for k in range(8):
        a = k * TAU / 8.0
        rx, rz = (r_d + 0.014) * math.sin(a), (r_d + 0.014) * math.cos(a)
        drum.add_box("gilt_bronze", (0.042, 3.34, 0.026), (rx, 1.90, rz), rot=_rot_y(a))
        for yb in (0.54, 1.22, 1.90, 2.58, 3.26):
            drum.add_sphere("turquoise_tile", 0.024, center=((r_d + 0.026) * math.sin(a), yb, (r_d + 0.026) * math.cos(a)), n_seg=12, n_rings=6)

    # Articulated ChimeStrikerPivot at (0.93, 3.18, 0.0) under WheelShaftPivot (shortened reach to clear columns & drum)
    striker = MultiMatMeshBuilder("ChimeStrikerArm")
    striker.add_cylinder("brass", 0.022, 0.022, 0.08, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))
    striker.add_tube_between("gilt_bronze", (0.0, 0.0, 0.0), (0.07, 0.04, 0.0), r0=0.010, r1=0.008, n_seg=10)
    striker.add_sphere("brass", 0.020, center=(0.075, 0.042, 0.0), n_seg=14, n_rings=8)

    return SceneNodeSpec(
        "GreatWheelRoot",
        children=[
            SceneNodeSpec(
                "StonePenstockPlinth",
                visual=plinth,
                children=[SceneNodeSpec("PlinthCollider-convcolonly", collider=col_plinth)],
            ),
            SceneNodeSpec("TopCanopyFrame", visual=canopy),
            SceneNodeSpec(
                "WheelShaftPivot",
                translation=(0.0, 0.85, 0.0),
                children=[
                    SceneNodeSpec("GreatPrayerWheelDrum", visual=drum),
                    SceneNodeSpec("ChimeStrikerPivot", translation=(0.93, 3.18, 0.0), visual=striker),
                ],
            ),
        ],
    )


def build_beacon_shutter_searchlight() -> SceneNodeSpec:
    """
    2. godot/data/xanadu/beacon_shutter_searchlight.glb
       Envelope: 2.40 m drum, 3.10 m H (y in [0.000, 3.100]).
       AzimuthYokePivot (0, 1.15, 0) -> ElevationTrunnionPivot (0, 0.95, 0) -> AncientWhiteHullDrum
       + SoundGridShutterPivot + BeamOriginMarker (-Z).
    """
    ped = MultiMatMeshBuilder("BatteredStonePedestal")
    # Battered cliff-watch stone pedestal (y = 0.000 .. 1.06 m) + cast-iron azimuth ring (1.06 .. 1.15 m)
    ped.add_lathe("granite", [
        (0.96, 0.00), (0.96, 0.14), (0.90, 0.20), (0.76, 0.94), (0.82, 1.00), (0.82, 1.06), (0.0, 1.06)
    ], n_seg=16, smooth_radial=False)
    ped.add_annulus("steel", 0.18, 0.78, 1.06, 1.12, n_seg=32, bevel=0.015)
    ped.add_annulus("brass_scale", 0.62, 0.75, 1.12, 1.15, n_seg=36)

    # Armoured Geomancer power conduit & knife-switch box on +Z side of pedestal
    ped.add_box("gilt_bronze", (0.34, 0.44, 0.18), (0.0, 0.64, 0.88))
    ped.add_box("black_slate", (0.28, 0.36, 0.03), (0.0, 0.64, 0.97))
    # Porcelain insulators + copper busbars + ammeter dial
    for ix in (-0.08, +0.08):
        ped.add_cylinder("ancient_white", 0.026, 0.022, 0.09, n_seg=12, axis="z", center=(ix, 0.76, 1.00))
        ped.add_box("copper", (0.022, 0.14, 0.018), (ix, 0.64, 1.01), rot=_rot_x(-0.35))
    ped.add_box("rosewood", (0.18, 0.032, 0.032), (0.0, 0.56, 1.06))
    ped.add_cylinder("brass_scale", 0.055, 0.055, 0.03, n_seg=18, axis="z", center=(0.0, 0.50, 0.99))
    # Ribbed armoured power conduit descending to floor
    for cy in np.linspace(0.06, 0.40, 8):
        ped.add_torus("copper", 0.038, 0.010, n_maj=14, n_min=6, offset=(-0.12, float(cy), 0.90))
    ped.add_cylinder("steel", 0.032, 0.032, 0.44, n_seg=12, center=(-0.12, 0.22, 0.90))

    col_ped = build_convex_cylinder_collider(radius=0.98, y0=0.00, y1=1.14, n_seg=16)

    # --- AzimuthYokePivot at (0, 1.15, 0) ---
    yoke = MultiMatMeshBuilder("AzimuthSteelUYoke")
    yoke.add_cylinder("steel", 0.70, 0.66, 0.08, n_seg=32, center=(0.0, 0.04, 0.0))
    yoke.add_box("steel", (1.96, 0.08, 0.34), (0.0, 0.10, 0.0))
    for sx in (-1.0, +1.0):
        # Swept riveted steel U-yoke arms rising to trunnions at y_local = 1.01 m (x = +-0.98 m)
        yoke.add_tube_between("steel", (sx * 0.84, 0.10, 0.0), (sx * 0.98, 1.01, 0.0), r0=0.11, r1=0.095, n_seg=16)
        yoke.add_box("steel", (0.12, 0.90, 0.26), (sx * 0.93, 0.56, 0.0), rot=_rot_z(-sx * 0.14))
        # Gilt-bronze trunnion pillow-block bearing cap at y_local = 0.95 m
        yoke.add_cylinder("gilt_bronze", 0.115, 0.115, 0.18, n_seg=20, axis="x", center=(sx * 0.98, 0.95, 0.0))
        # Rivet studs up outer yoke web
        for ry_i in np.linspace(0.24, 0.82, 6):
            yoke.add_sphere("brass", 0.016, center=(sx * (0.87 + 0.12 * ry_i), float(ry_i), 0.13), n_seg=8, n_rings=6)
    # Elevation handwheel & worm gear on +X trunnion arm
    yoke.add_spoked_wheel("brass", "brass", 0.20, 0.165, 0.045, 0.032, n_spokes=6, n_seg=24, axis="x", center=(1.12, 0.62, 0.18), with_handle=True)
    yoke.add_annulus("brass_scale", 0.18, 0.26, -0.02, +0.02, n_seg=28, axis="x", offset=(0.88, 0.95, 0.0))

    # --- ElevationTrunnionPivot at (0, 0.95, 0) -> world y = 2.10 m! ---
    # 2.40 m AncientWhiteHullDrum (z = -1.24 .. +1.16 m -> exact 2.40 m length; top ventilator at y_local = +1.00 m -> exact 3.10 m H!)
    drum = MultiMatMeshBuilder("AncientWhiteHullDrum")
    r_out, r_in = 0.82, 0.75
    # Outer scoured ghost-white Ancient alloy barrel + rear parabolic breech dome + open -Z mouth!
    drum.add_lathe("ancient_white", [
        (0.0, +1.16), (0.38, +1.14), (0.66, +1.04), (0.80, +0.86),
        (r_out, +0.62), (r_out, -1.20), (r_in, -1.20), (r_in, +0.46),
    ], n_seg=40, axis="z", u_panels=4, smooth_profile=True)

    # Concave Mirror-Polished Silvered Parabolic Reflector inside rear of drum!
    drum.add_lathe("speculum", [
        (r_in, +0.46), (0.62, +0.62), (0.40, +0.74), (0.18, +0.81), (0.0, +0.83),
    ], n_seg=36, axis="z", u_panels=4, smooth_profile=True)

    # Xanadui Gilt-Iron Circumferential Straps & Riveted Bands refitting the Ancient hull
    for zp in (-1.14, -0.62, -0.05, +0.52):
        drum.add_annulus("gilt_bronze", r_out - 0.005, r_out + 0.028, zp - 0.035, zp + 0.035, n_seg=40, axis="z", bevel=0.008)
    # Trunnion stub axles seating flush inside yoke cheeks
    drum.add_cylinder("steel", 0.075, 0.075, 1.84, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))

    # Top Beacon Arc-Ventilator Hood & Sighting Alidade Crest reaching exact y_local = +0.940 m (y_world = 3.100 m!)
    drum.add_cylinder("gilt_bronze", 0.22, 0.19, 0.12, n_seg=20, center=(0.0, 0.84, -0.08))
    drum.add_lathe("copper", [
        (0.26, 0.88), (0.22, 0.91), (0.08, 0.935), (0.0, 0.940),
    ], n_seg=20, offset=(0.0, 0.0, -0.08))
    # Twin brass sighting tubes on top
    drum.add_cylinder("brass", 0.028, 0.024, 0.62, n_seg=14, axis="z", center=(0.26, 0.85, -0.25))

    # Focal Carbon/Ancient Arc Emitter Core at z = -0.22 m supported by 3 radial brass struts
    for k in range(3):
        a = k * TAU / 3.0 + 0.5 * math.pi
        drum.add_tube_between("brass", (0.0, 0.0, -0.22), (r_in * math.cos(a), r_in * math.sin(a), -0.28), r0=0.018, n_seg=10)
    drum.add_cylinder("copper", 0.068, 0.052, 0.34, n_seg=18, axis="z", center=(0.0, 0.0, -0.22))
    drum.add_sphere("turquoise_glow", 0.062, center=(0.0, 0.0, -0.38), n_seg=18, n_rings=10)

    # Front Sound-Grid Shutter Bezel Ring at z = -1.20 .. -1.24 m
    drum.add_annulus("brass", 0.72, 0.86, -1.24, -1.18, n_seg=40, axis="z", bevel=0.012)

    # --- SoundGridShutterPivot at (0, 0, -1.21): 8 linked brass Venetian shutter louvres + manual side lever! ---
    shutter = MultiMatMeshBuilder("SoundGridShutterAssembly")
    louvre_ys = np.linspace(-0.60, +0.60, 8)
    r_ap = 0.71
    tilt_louvre = _rot_x(0.46)  # 26 deg open so parabolic mirror & glowing arc core shine through!
    for ly in louvre_ys:
        half_chord = math.sqrt(max(0.04, r_ap * r_ap - float(ly) * float(ly)))
        shutter.add_box("brass", (2.0 * half_chord, 0.016, 0.155), (0.0, float(ly), 0.0), rot=tilt_louvre)
        # Pivot pins & vertical linkage clevis at +X/+X-inner
        shutter.add_cylinder("gilt_bronze", 0.010, 0.010, 2.0 * half_chord + 0.04, n_seg=8, axis="x", center=(0.0, float(ly), 0.0))
    # Vertical brass gang-bar linking all 8 Venetian louvres + manual operating signal lever on +X side!
    shutter.add_box("brass", (0.024, 1.26, 0.024), (0.52, 0.0, -0.05))
    shutter.add_tube_between("brass", (0.84, 0.0, 0.0), (1.06, -0.18, +0.24), r0=0.018, r1=0.016, n_seg=12)
    shutter.add_cylinder("rosewood", 0.024, 0.020, 0.16, n_seg=12, axis="z", center=(1.08, -0.20, +0.30))

    return SceneNodeSpec(
        "BeaconSearchlightRoot",
        children=[
            SceneNodeSpec(
                "BatteredStonePedestal",
                visual=ped,
                children=[SceneNodeSpec("PedestalCollider-convcolonly", collider=col_ped)],
            ),
            SceneNodeSpec(
                "AzimuthYokePivot",
                translation=(0.0, 1.15, 0.0),
                children=[
                    SceneNodeSpec("AzimuthSteelUYoke", visual=yoke),
                    SceneNodeSpec(
                        "ElevationTrunnionPivot",
                        translation=(0.0, 1.01, 0.0),
                        children=[
                            SceneNodeSpec("AncientWhiteHullDrum", visual=drum),
                            SceneNodeSpec("SoundGridShutterPivot", translation=(0.0, 0.0, -1.21), visual=shutter),
                            SceneNodeSpec("BeamOriginMarker", translation=(0.0, 0.0, -1.30)),
                        ],
                    ),
                ],
            ),
        ],
    )


def build_flashing_eye_heliograph() -> SceneNodeSpec:
    """
    3. godot/data/xanadu/flashing_eye_heliograph.glb
       Envelope: 1.65 m H (y in [0.000, 1.650]), Ø 0.60 m mirror.
       BronzeTripodBase + TripodCollider-convcolonly + AzimuthRingPivot (0, 1.12, 0)
       -> SightingVaneArm (-Z) + SpeculumMirrorPivot (0, 0.26, 0) + KeyLeverPivot.
    """
    tripod = MultiMatMeshBuilder("BronzeTripodBase")
    # Tribrach head at y = 1.02 .. 1.12 m
    tripod.add_cylinder("gilt_bronze", 0.165, 0.150, 0.06, n_seg=24, center=(0.0, 1.05, 0.0))
    tripod.add_annulus("brass", 0.06, 0.155, 1.09, 1.12, n_seg=28, bevel=0.006)
    # 3 knurled brass levelling thumbscrews
    for k in range(3):
        a = k * TAU / 3.0
        lx, lz = 0.125 * math.sin(a), 0.125 * math.cos(a)
        tripod.add_cylinder("brass", 0.024, 0.024, 0.04, n_seg=16, center=(lx, 1.085, lz))

    # 3 splayed crimson-lacquered twin-strut surveyor legs with spiked bronze cliff-cleat feet (y = 0.000 .. 1.04 m)
    for k in range(3):
        a = k * TAU / 3.0 + math.pi / 3.0
        sa, ca = math.sin(a), math.cos(a)
        tx, tz = -ca, sa
        foot = np.array([0.52 * sa, 0.05, 0.52 * ca], dtype=np.float32)
        top_c = np.array([0.13 * sa, 1.03, 0.13 * ca], dtype=np.float32)
        for side in (-0.032, +0.032):
            off = np.array([tx * side, 0.0, tz * side], dtype=np.float32)
            tripod.add_tube_between("cinnabar", foot + off * 0.4, top_c + off, r0=0.018, r1=0.022, n_seg=14)
        # Bronze cliff spike & shoe plate touching exact y = 0.000 m
        tripod.add_cylinder("gilt_bronze", 0.004, 0.030, 0.08, n_seg=14, center=(0.53 * sa, 0.04, 0.53 * ca))
        tripod.add_annulus("brass", 0.015, 0.052, 0.045, 0.062, n_seg=16, offset=(0.52 * sa, 0.0, 0.52 * ca))
        # Mid folding stretcher brace to central ring at y = 0.52 m
        tripod.add_tube_between("brass", (0.34 * sa, 0.50, 0.34 * ca), (0.07 * sa, 0.52, 0.07 * ca), r0=0.011, n_seg=10)

    tripod.add_annulus("gilt_bronze", 0.035, 0.082, 0.50, 0.54, n_seg=20)
    # Brass plumb-bob & cliff-wind stabilizing chain down center + auxiliary signal code dispatch cylinder & wing-nuts
    tripod.add_chain_between("brass", (0.0, 1.02, 0.0), (0.0, 0.36, 0.0), n_links=14, link_r=0.013, wire_r=0.004)
    tripod.add_lathe("brass", [(0.0, 0.22), (0.038, 0.30), (0.034, 0.34), (0.0, 0.36)], n_seg=24)
    # Crimson Order cliff-watch dispatch tube & spare filter case slung from tripod spider
    tripod.add_cylinder("cinnabar", 0.045, 0.045, 0.34, n_seg=24, center=(0.12, 0.56, -0.10), rot=_rot_z(0.25))
    tripod.add_torus("gilt_bronze", 0.047, 0.008, n_maj=24, n_min=8, offset=(0.08, 0.70, -0.10), rot=_rot_z(0.25))
    tripod.add_torus("gilt_bronze", 0.047, 0.008, n_maj=24, n_min=8, offset=(0.16, 0.42, -0.10), rot=_rot_z(0.25))
    for k in range(3):
        a = k * TAU / 3.0 + math.pi / 3.0
        sa, ca = math.sin(a), math.cos(a)
        tripod.add_torus("brass", 0.028, 0.007, n_maj=20, n_min=8, axis="x", offset=(0.32 * sa, 0.54, 0.32 * ca), rot=_rot_y(a))
        tripod.add_spoked_wheel("brass", "gilt_bronze", 0.048, 0.036, 0.014, 0.012, n_spokes=4, n_seg=20, axis="z", center=(0.13 * sa, 1.03, 0.13 * ca), rot=_rot_y(a))

    col_tripod = build_convex_cylinder_collider(radius=0.52, y0=0.00, y1=1.10, n_seg=16)

    # --- AzimuthRingPivot at (0, 1.12, 0) ---
    az_ring = MultiMatMeshBuilder("AzimuthDegreeFork")
    # Graduated silvered-brass degree circle (R = 0.22 m) + vernier micrometer screw + spirit level
    az_ring.add_annulus("brass_scale", 0.13, 0.225, 0.00, 0.028, n_seg=40, bevel=0.005)
    az_ring.add_cylinder("brass", 0.135, 0.115, 0.045, n_seg=28, center=(0.0, 0.035, 0.0))
    az_ring.add_cylinder("clear_glass", 0.010, 0.010, 0.09, n_seg=12, axis="x", center=(0.0, 0.058, 0.09))
    # Tangent slow-motion screw
    az_ring.add_cylinder("brass", 0.012, 0.012, 0.16, n_seg=12, axis="x", center=(0.14, 0.022, 0.18))
    az_ring.add_cylinder("rosewood", 0.022, 0.022, 0.035, n_seg=14, axis="x", center=(0.23, 0.022, 0.18))

    # Gimballing U-fork arms rising to SpeculumMirrorPivot at y_local = +0.26 m (world y = 1.38 m), x = +-0.335 m
    az_ring.add_box("gilt_bronze", (0.68, 0.034, 0.075), (0.0, 0.055, 0.0))
    for sx in (-1.0, +1.0):
        az_ring.add_tube_between("gilt_bronze", (sx * 0.31, 0.055, 0.0), (sx * 0.335, 0.26, 0.0), r0=0.024, r1=0.020, n_seg=14)
        az_ring.add_annulus("brass", 0.012, 0.034, -0.018, +0.018, n_seg=18, axis="x", offset=(sx * 0.335, 0.26, 0.0))

    # Telegraph key anvil mount on +Z tail of alidade
    az_ring.add_box("brass", (0.09, 0.022, 0.24), (0.0, 0.038, +0.19))

    # --- SightingVaneArm aiming -Z at (0, 0.05, -0.16) ---
    vane = MultiMatMeshBuilder("SightingVaneArm")
    vane.add_tube_between("brass", (0.0, 0.0, 0.0), (0.0, 0.0, -0.46), r0=0.015, r1=0.013, n_seg=14)
    # Upright sighting post & shadow-spot target vane aligned with mirror center (y_local_vane = +0.21 -> y_az = +0.26!)
    vane.add_cylinder("brass", 0.012, 0.010, 0.22, n_seg=14, center=(0.0, 0.11, -0.45))
    vane.add_annulus("cinnabar", 0.032, 0.052, -0.008, +0.008, n_seg=24, axis="z", offset=(0.0, 0.21, -0.45))
    vane.add_cylinder("ancient_white", 0.033, 0.033, 0.006, n_seg=20, axis="z", center=(0.0, 0.21, -0.45))
    # Cross-hairs
    vane.add_box("brass", (0.064, 0.003, 0.008), (0.0, 0.21, -0.45))
    vane.add_box("brass", (0.003, 0.064, 0.008), (0.0, 0.21, -0.45))

    # --- SpeculumMirrorPivot at (0, 0.26, 0) -> world y = 1.38 m! ---
    # Ø 0.60 m mirror (R = 0.300 m -> top rim at 1.38 + 0.30 = 1.68 if unclipped, wait: envelope is 1.65 m H!)
    # Let's check: 1.12 + 0.26 = 1.38 m; if mirror Ø = 0.60 m (R = 0.30 m) tilted at 28 deg elevation toward sun/sky,
    # its world Y span is 1.38 +- 0.30 * cos(28 deg) = 1.38 +- 0.265 m -> top = 1.645 m + bezel = exact 1.650 m H!!
    mirror = MultiMatMeshBuilder("SpeculumMirrorDisc")
    tilt_m = _rot_x(-0.49)  # Pitched 28 deg upward to catch Rift-rim sun & flash toward -Z!
    # Optical Ø 0.60 m mirror-polished speculum bronze front face (R = 0.300 m)
    mirror.add_cylinder("speculum", 0.300, 0.300, 0.018, n_seg=44, axis="z", center=(0.0, 0.0, 0.0), rot=tilt_m)
    # Unsilvered center peephole spot
    mirror.add_cylinder("black_slate", 0.016, 0.016, 0.020, n_seg=14, axis="z", center=(0.0, 0.0, 0.0), rot=tilt_m)
    # Crimson & gilt-brass bezel cell (R_out = 0.306 m -> top = 1.38 + 0.306 * cos(0.49) = 1.650 m!)
    mirror.add_annulus("gilt_bronze", 0.288, 0.306, -0.016, +0.016, n_seg=44, axis="z", bevel=0.005, rot=tilt_m)
    # Rear crimson-lacquered stiffener spider & flash-rod clevis lug
    mirror.add_cylinder("cinnabar", 0.288, 0.260, 0.014, n_seg=36, axis="z", center=(0.0, 0.0, +0.014), rot=tilt_m)
    for k in range(6):
        a = k * TAU / 6.0
        mirror.add_box("brass", (0.018, 0.27, 0.014), (0.13 * math.cos(a), 0.13 * math.sin(a), +0.024), rot=tilt_m @ _rot_z(a - 0.5 * math.pi))
    mirror.add_cylinder("brass", 0.014, 0.014, 0.69, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    mirror.add_box("brass", (0.028, 0.032, 0.055), (0.0, -0.18, +0.11))

    # --- KeyLeverPivot at (0, 0.06, +0.20) (Telegraph-style spring flash key!) ---
    key = MultiMatMeshBuilder("FlashKeyLever")
    key.add_box("brass", (0.024, 0.018, 0.24), (0.0, 0.0, +0.04))
    # Rosewood telegraph operator button at +Z end
    key.add_lathe("rosewood", [(0.0, 0.0), (0.032, 0.004), (0.034, 0.016), (0.018, 0.022), (0.0, 0.024)], n_seg=20, offset=(0.0, 0.012, +0.14))
    # Coiled brass return spring (stacked fine torus rings) + vertical push-rod to mirror lug
    for sy in np.linspace(-0.018, 0.0, 5):
        key.add_torus("brass", 0.015, 0.003, n_maj=14, n_min=6, offset=(0.0, float(sy), +0.08))
    key.add_tube_between("brass", (0.0, 0.0, -0.07), (0.0, +0.12, -0.09), r0=0.007, n_seg=10)

    return SceneNodeSpec(
        "HeliographRoot",
        children=[
            SceneNodeSpec(
                "BronzeTripodBase",
                visual=tripod,
                children=[SceneNodeSpec("TripodCollider-convcolonly", collider=col_tripod)],
            ),
            SceneNodeSpec(
                "AzimuthRingPivot",
                translation=(0.0, 1.12, 0.0),
                children=[
                    SceneNodeSpec("AzimuthDegreeFork", visual=az_ring),
                    SceneNodeSpec("SightingVaneArm", translation=(0.0, 0.05, -0.16), visual=vane),
                    SceneNodeSpec("SpeculumMirrorPivot", translation=(0.0, 0.26, 0.0), visual=mirror),
                    SceneNodeSpec("KeyLeverPivot", translation=(0.0, 0.06, 0.20), visual=key),
                ],
            ),
        ],
    )


def build_gihon_qud_coin_press() -> SceneNodeSpec:
    """
    4. godot/data/xanadu/gihon_qud_coin_press.glb
       Envelope: 2.20 m W (across fly-bar x in [-1.100, +1.100]) x 2.35 m H (y in [0.000, 2.350]).
       GraniteAnvilBed + CastBronzeArchFrame + PressCollider-convcolonly
       + FlyBarPivot (0, 1.72, 0) + ScrewRamNode (0, 1.25, 0).
    """
    anvil = MultiMatMeshBuilder("GraniteAnvilBed")
    # Stepped dressed granite anvil plinth (y = 0.000 .. 0.820 m) strapped with wrought-iron tension bands
    anvil.add_box("granite", (1.14, 0.18, 0.92), (0.0, 0.09, 0.0))
    anvil.add_box("granite", (1.02, 0.56, 0.80), (0.0, 0.46, 0.0))
    anvil.add_box("black_slate", (1.06, 0.08, 0.84), (0.0, 0.78, 0.0))
    for yb in (0.28, 0.62):
        anvil.add_box("steel", (1.045, 0.045, 0.825), (0.0, yb, 0.0))
    # Coining bolster, hardened steel lower die & glowing hot 1g gold qud blank at center (y = 0.82..0.88 m)!
    anvil.add_cylinder("steel", 0.16, 0.14, 0.05, n_seg=24, center=(0.0, 0.845, 0.0))
    anvil.add_cylinder("steel", 0.065, 0.058, 0.035, n_seg=8, smooth=False, center=(0.0, 0.885, 0.0))
    anvil.add_cylinder("hot_gold_glow", 0.032, 0.032, 0.010, n_seg=20, center=(0.0, 0.907, 0.0))

    # Mint coiner's accessories on front/side anvil ledge: copper dish of freshly struck gold qud coins + tongs!
    anvil.add_lathe("copper", [(0.0, 0.82), (0.11, 0.82), (0.14, 0.86), (0.125, 0.86), (0.095, 0.83), (0.0, 0.83)], n_seg=24, offset=(-0.34, 0.0, 0.24))
    for ci, (cx, cz, cy) in enumerate([(-0.34, 0.24, 0.838), (-0.31, 0.26, 0.844), (-0.36, 0.22, 0.844), (-0.33, 0.21, 0.850), (-0.35, 0.26, 0.852)]):
        anvil.add_cylinder("gold_bullion", 0.024, 0.024, 0.008, n_seg=16, center=(cx, cy, cz))
    # Brass coining tongs on right ledge + watertight manifold3d CSG blank catch box
    anvil.add_tube_between("brass", (0.28, 0.83, 0.30), (0.12, 0.83, 0.10), r0=0.007, n_seg=8)
    anvil.add_tube_between("brass", (0.33, 0.83, 0.28), (0.14, 0.83, 0.09), r0=0.007, n_seg=8)
    import sys as _sys
    _geom_dir = str(REPO_ROOT / "tools" / "geometry")
    if _geom_dir not in _sys.path:
        _sys.path.insert(0, _geom_dir)
    import manifold_csg as _mcsg
    import cad_station_parts as _ccad
    _tray_solid, _ = _mcsg.build_hollow_box_csg(0.22, 0.045, 0.16, wall_t=0.016, bevel=0.004, rabbet_lip=False)
    _tm = _mcsg.manifold_to_uv_mesh(_tray_solid, sharp_angle=48.0, uv_mode="unit01")
    anvil.add_raw("rosewood", _tm["P"], _tm["N"], _tm["UV"], _tm["T"].reshape(-1), offset=(0.33, 0.842, -0.22))
    for bx_i, (bx, bz) in enumerate([(0.30, -0.22), (0.35, -0.20), (0.33, -0.24)]):
        anvil.add_cylinder("gold_bullion", 0.022, 0.022, 0.008, n_seg=14, center=(bx, 0.840 + 0.004 * bx_i, bz))

    # --- CastBronzeArchFrame (y = 0.820 .. 2.350 m) ---
    arch = MultiMatMeshBuilder("CastBronzeArchFrame")
    for sx in (-1.0, +1.0):
        # Anchor foot flanges bolted to granite bed
        arch.add_box("gilt_bronze", (0.24, 0.09, 0.44), (sx * 0.34, 0.865, 0.0))
        for bz in (-0.15, +0.15):
            arch.add_cylinder("steel", 0.022, 0.022, 0.12, n_seg=8, smooth=False, center=(sx * 0.38, 0.88, bz))
        # Heavy curved cast-bronze O-arch cheeks rising to central mother-nut boss (y = 1.54 .. 1.92 m)
        arch.add_tube_between("gilt_bronze", (sx * 0.34, 0.90, 0.0), (sx * 0.29, 1.50, 0.0), r0=0.105, r1=0.095, n_seg=18)
        arch.add_box("gilt_bronze", (0.15, 0.66, 0.28), (sx * 0.31, 1.22, 0.0), rot=_rot_z(sx * 0.08))
        arch.add_tube_between("gilt_bronze", (sx * 0.29, 1.50, 0.0), (sx * 0.16, 1.88, 0.0), r0=0.095, r1=0.085, n_seg=16)
        # Prismatic ram guide brackets at y = 1.22 m
        arch.add_box("brass", (0.18, 0.18, 0.22), (sx * 0.17, 1.24, 0.0))

    # Central mother-nut boss (y = 1.48 .. 1.94 m, clearing FlyBarPivot at 1.72? Wait: FlyBarPivot is at y = 1.72!
    # In a real fly-screw press, the arch crown nut sits at y = 1.44 .. 1.66 m, and the FlyBar sits ABOVE the arch crown at y = 1.72..2.05 m,
    # OR an upper imperial crest arch bridges over at y = 2.05 .. 2.35 m! Let's check clearance:
    # If FlyBar sweeps 360 deg around +Y at y = 1.72 m with R = 1.10 m, NOTHING stationary can stand at y in [1.62, 1.92] outside R = 0.12 m!!
    # AHA!! Catching that kinematic clearance right now is HUGE!!
    # Let's check: if the main cast-bronze O-arch bridges across at y = 1.42 .. 1.62 m (BELOW FlyBarPivot y = 1.72 m!),
    # then FlyBarPivot at y = 1.72 m has 100% unobstructed 360-degree sweep across all 2.20 m!
    # AND at the center spindle top (above the FlyBar hub, non-interfering axial finial spindle or slender central imperial standard rising to y = 2.350 m, OR twin outer finial standards? No, outer standards at R < 1.10 m would hit the spinning 2.20 m fly-bar! Whereas a central imperial crown finial / oil-cup reservoir standard rising coaxially above the screw hub to y = 2.350 m NEVER collides with the spinning fly-bar!))
    arch = MultiMatMeshBuilder("CastBronzeArchFrame")
    for sx in (-1.0, +1.0):
        arch.add_box("gilt_bronze", (0.24, 0.09, 0.44), (sx * 0.36, 0.865, 0.0))
        for bz in (-0.15, +0.15):
            arch.add_cylinder("steel", 0.022, 0.022, 0.12, n_seg=8, smooth=False, center=(sx * 0.39, 0.88, bz))
        # Massive cast-bronze arch cheeks rising cleanly from y = 0.88 m to arch bridge at y = 1.56 m (well below FlyBar y = 1.72 m!)
        arch.add_tube_between("gilt_bronze", (sx * 0.36, 0.88, 0.0), (sx * 0.30, 1.38, 0.0), r0=0.11, r1=0.098, n_seg=18)
        arch.add_box("gilt_bronze", (0.16, 0.54, 0.30), (sx * 0.33, 1.15, 0.0), rot=_rot_z(sx * 0.10))
        arch.add_tube_between("gilt_bronze", (sx * 0.30, 1.38, 0.0), (sx * 0.14, 1.56, 0.0), r0=0.098, r1=0.090, n_seg=16)
        # Inner prismatic anti-rotation guide bars for ScrewRamNode at y = 1.18 m
        arch.add_box("brass", (0.19, 0.14, 0.22), (sx * 0.17, 1.18, 0.0))

    # Heavy Arch Bridge & Bronze Mother-Nut Collar at y = 1.44 .. 1.63 m (clears FlyBarPivot y = 1.72 m!)
    arch.add_box("gilt_bronze", (0.62, 0.18, 0.32), (0.0, 1.52, 0.0))
    arch.add_annulus("brass", 0.068, 0.165, 1.42, 1.65, n_seg=28, bevel=0.015)

    col_press = build_convex_box_collider((1.14, 1.64, 0.92), y0=0.00)

    # --- FlyBarPivot at (0, 1.72, 0) (360-deg unobstructed +Y sweep, exact 2.20 m W, apex finial at 2.350 m H!) ---
    fly = MultiMatMeshBuilder("FlyScrewArms")
    # Central square-clamped wrought-iron hub (y_local = -0.05 .. +0.10 m)
    fly.add_box("steel", (0.20, 0.13, 0.20), (0.0, 0.02, 0.0))
    # Coaxial Imperial 8-Spoked Sultanate Mint Crest & Oil-Cup Finial rising to y_local = +0.630 m -> exact y_world = 2.350 m!
    fly.add_lathe("gilt_bronze", [
        (0.085, 0.08), (0.065, 0.16), (0.095, 0.24), (0.045, 0.34), (0.032, 0.44), (0.0, 0.46)
    ], n_seg=20)
    fly.add_spoked_wheel("gold_bullion", "gilt_bronze", 0.11, 0.085, 0.030, 0.024, n_spokes=8, n_seg=28, axis="z", center=(0.0, 0.52, 0.0))
    fly.add_sphere("gold_bullion", 0.022, center=(0.0, 0.608, 0.0), n_seg=14, n_rings=8)  # 1.72 + 0.630 = 2.350 m exact!

    # Swept S-curved wrought-iron fly-bar arms out to twin gilded lead-bronze inertia spheres (exact x in [-1.100, +1.100] = 2.20 m W!)
    for sx in (-1.0, +1.0):
        pts_arm = [
            (sx * 0.08, 0.02, 0.0),
            (sx * 0.38, 0.05, sx * 0.10),
            (sx * 0.72, 0.03, sx * 0.14),
            (sx * 0.96, 0.00, 0.0),
        ]
        for p0, p1 in zip(pts_arm[:-1], pts_arm[1:]):
            fly.add_tube_between("steel", p0, p1, r0=0.034, r1=0.028, n_seg=14)
        # Heavy Ø 0.28 m Gilded Lead-Bronze Inertia Sphere centered at x = +-0.960 m -> outer edge = +-1.100 m (exact 2.200 m W!)
        fly.add_sphere("gilt_bronze", 0.140, center=(sx * 0.960, 0.0, 0.0), n_seg=28, n_rings=14)
        fly.add_torus("gold_bullion", 0.141, 0.012, n_maj=28, n_min=8, offset=(sx * 0.960, 0.0, 0.0))
        # Pressman's vertical leather-wrapped pull handle hanging beneath arm at x = +-0.80 m
        fly.add_cylinder("order_blue", 0.020, 0.018, 0.24, n_seg=12, center=(sx * 0.80, -0.13, sx * 0.08))

    # --- ScrewRamNode at (0, 1.25, 0) (Translates -Y on strike!) ---
    ram = MultiMatMeshBuilder("ScrewRamMesh")
    # Multi-start threaded steel spindle (y_local = +0.06 .. +0.46 m -> enters mother nut up to y=1.71 m)
    ram.add_cylinder("steel", 0.056, 0.056, 0.42, n_seg=20, center=(0.0, 0.25, 0.0))
    for ty in np.linspace(0.08, 0.42, 11):
        ram.add_torus("brass", 0.058, 0.008, n_maj=20, n_min=6, offset=(0.0, float(ty), 0.0))
    # Prismatic guided ram block & hardened octagonal steel qud upper die (bottom at y_local = -0.30 m -> y_world = 0.95 m, 4cm above gold blank!)
    ram.add_box("steel", (0.18, 0.22, 0.18), (0.0, -0.04, 0.0))
    ram.add_cylinder("brass", 0.095, 0.085, 0.05, n_seg=20, center=(0.0, -0.175, 0.0))
    ram.add_cylinder("steel", 0.068, 0.056, 0.10, n_seg=8, smooth=False, center=(0.0, -0.25, 0.0))

    return SceneNodeSpec(
        "CoinPressRoot",
        children=[
            SceneNodeSpec(
                "GraniteAnvilBed",
                visual=anvil,
                children=[SceneNodeSpec("PressCollider-convcolonly", collider=col_press)],
            ),
            SceneNodeSpec("CastBronzeArchFrame", visual=arch),
            SceneNodeSpec("FlyBarPivot", translation=(0.0, 1.72, 0.0), visual=fly),
            SceneNodeSpec("ScrewRamNode", translation=(0.0, 1.25, 0.0), visual=ram),
        ],
    )


# ==============================================================================
# 5. HERO STATION RIG BUILDERS (5..8) + VERIFICATION RUNNER
# ==============================================================================

def build_gihon_fifth_bullion_scale() -> SceneNodeSpec:
    """
    5. godot/data/xanadu/gihon_fifth_bullion_scale.glb
       Envelope: 1.85 m W x 0.90 m D x 1.65 m H (y in [0.000, 1.650]).
       CarvedSlateTable + TableCollider-convcolonly + BeamTiltPivot (0, 1.42, 0)
       -> LeftBullionPanPivot (-0.50, 0, 0) & RightStandardPanPivot (+0.50, 0, 0).
    """
    tbl = MultiMatMeshBuilder("CarvedSlateTable")
    # Inlaid Black-Slate & Gilt-Rosewood Assessor's Table (1.85 m W x 0.90 m D, top at y = 0.80 m)
    tbl.add_box("rosewood", (1.85, 0.065, 0.90), (0.0, 0.755, 0.0))
    tbl.add_box("black_slate", (1.77, 0.030, 0.82), (0.0, 0.790, 0.0))
    tbl.add_box("gilt_bronze", (1.81, 0.018, 0.86), (0.0, 0.785, 0.0))
    # Carved lotus apron & 6 turned rosewood legs (y = 0.000 .. 0.73 m) + brass stretchers
    tbl.add_box("rosewood", (1.72, 0.10, 0.76), (0.0, 0.68, 0.0))
    leg_xs = (-0.84, 0.0, +0.84)
    leg_zs = (-0.37, +0.37)
    for lx in leg_xs:
        for lz in leg_zs:
            tbl.add_lathe("rosewood", [
                (0.038, 0.02), (0.046, 0.08), (0.032, 0.22), (0.048, 0.42), (0.036, 0.56), (0.052, 0.68), (0.0, 0.68)
            ], n_seg=16, offset=(lx, 0.0, lz))
            tbl.add_cylinder("gilt_bronze", 0.042, 0.040, 0.02, n_seg=16, center=(lx, 0.01, lz))
        tbl.add_cylinder("brass", 0.016, 0.016, 0.74, n_seg=10, axis="z", center=(lx, 0.16, 0.0))
    for lz in leg_zs:
        tbl.add_cylinder("brass", 0.016, 0.016, 1.68, n_seg=10, axis="x", center=(0.0, 0.16, lz))

    # Left Tabletop: Stacked Sultan's Fifth Gold Bullion Ingots (-0.74, 0.80, -0.05)
    ingot_offsets = [
        (-0.78, 0.822, -0.10), (-0.68, 0.822, -0.10), (-0.73, 0.822, +0.04),
        (-0.73, 0.860, -0.10), (-0.73, 0.898, -0.10),
    ]
    for ix, iy, iz in ingot_offsets:
        tbl.add_box("gold_bullion", (0.082, 0.038, 0.165), (ix, iy, iz), rot=_rot_y(0.08))

    # Front-Right Tabletop: Velvet Opal-Grading Tray (+0.68, 0.815, +0.20) with Iridescent Cabochons
    tbl.add_box("gilt_bronze", (0.30, 0.026, 0.22), (0.69, 0.815, 0.20), rot=_rot_y(-0.12))
    tbl.add_box("opal_velvet", (0.26, 0.018, 0.18), (0.69, 0.826, 0.20), rot=_rot_y(-0.12))
    for ox, oz in [(0.62, 0.17), (0.68, 0.21), (0.74, 0.18), (0.65, 0.24), (0.73, 0.23)]:
        tbl.add_sphere("turquoise_tile", 0.016, center=(ox, 0.838, oz), n_seg=12, n_rings=6)

    # Rear-Right Tabletop: Imperial Wax-Seal Lever Press (+0.74, 0.80, -0.18)
    tbl.add_box("black_slate", (0.18, 0.03, 0.22), (0.74, 0.82, -0.18))
    tbl.add_tube_between("cinnabar", (0.74, 0.83, -0.25), (0.74, 1.04, -0.18), r0=0.024, r1=0.020, n_seg=12)
    tbl.add_cylinder("brass", 0.018, 0.018, 0.16, n_seg=12, center=(0.74, 0.96, -0.15))
    tbl.add_tube_between("brass", (0.74, 1.04, -0.15), (0.74, 1.12, -0.02), r0=0.011, n_seg=10)
    tbl.add_sphere("gilt_bronze", 0.020, center=(0.74, 1.125, -0.01), n_seg=12, n_rings=8)
    tbl.add_cylinder("cinnabar", 0.026, 0.026, 0.008, n_seg=14, center=(0.74, 0.838, -0.15))  # Red wax seal!

    # Center Glazed Brass Draft-Case (x in [-0.62, +0.62], z in [-0.30, +0.30], y = 0.80 .. 1.650 m!)
    cw_h, cd_h = 0.62, 0.30
    # Brass base curb & top cornice frame (y = 1.56 .. 1.60 m) + gilt imperial finial reaching exact y = 1.650 m!
    for fy in (0.815, 1.575):
        tbl.add_box("brass", (2 * cw_h, 0.026, 0.026), (0.0, fy, -cd_h))
        tbl.add_box("brass", (2 * cw_h, 0.026, 0.026), (0.0, fy, +cd_h))
        tbl.add_box("brass", (0.026, 0.026, 2 * cd_h), (-cw_h, fy, 0.0))
        tbl.add_box("brass", (0.026, 0.026, 2 * cd_h), (+cw_h, fy, 0.0))
    for sx in (-cw_h, +cw_h):
        for sz in (-cd_h, +cd_h):
            tbl.add_cylinder("brass", 0.015, 0.015, 0.76, n_seg=12, center=(sx, 1.195, sz))
    # Clear leaded glass panels on back, left, right, top, and half-raised front sash!
    tbl.add_box("clear_glass", (2 * cw_h - 0.04, 0.74, 0.006), (0.0, 1.195, -cd_h))
    tbl.add_box("clear_glass", (0.006, 0.74, 2 * cd_h - 0.04), (-cw_h, 1.195, 0.0))
    tbl.add_box("clear_glass", (0.006, 0.74, 2 * cd_h - 0.04), (+cw_h, 1.195, 0.0))
    tbl.add_box("clear_glass", (2 * cw_h - 0.04, 0.006, 2 * cd_h - 0.04), (0.0, 1.575, 0.0))
    tbl.add_box("clear_glass", (2 * cw_h - 0.04, 0.28, 0.006), (0.0, 1.43, +cd_h))
    tbl.add_box("brass", (2 * cw_h, 0.018, 0.018), (0.0, 1.29, +cd_h))
    # Top brass finial on draft-case roof reaching exact y = 1.650 m
    tbl.add_lathe("gilt_bronze", [(0.06, 1.58), (0.04, 1.61), (0.022, 1.635), (0.0, 1.650)], n_seg=18)

    # Central Fluted Gilt-Bronze Balance Pillar inside draft-case (y = 0.80 .. 1.44 m)
    tbl.add_lathe("gilt_bronze", [
        (0.11, 0.805), (0.095, 0.85), (0.045, 0.92), (0.036, 1.34), (0.062, 1.40), (0.048, 1.44), (0.0, 1.44)
    ], n_seg=20)
    # Zero-index ivory/silvered degree arc near pillar base (y = 0.96 m)
    tbl.add_box("brass_scale", (0.18, 0.055, 0.014), (0.0, 0.96, +0.045))

    col_tbl = build_convex_box_collider((1.85, 0.82, 0.90), y0=0.00)

    # --- BeamTiltPivot at (0, 1.42, 0) -> 1.10 m Gilt-Bronze Balance Beam! ---
    beam = MultiMatMeshBuilder("GiltBalanceBeam")
    # 1.10 m diamond-truss gilt-bronze balance beam (x in [-0.55, +0.55])
    beam.add_tube_between("gilt_bronze", (-0.54, 0.0, 0.0), (0.0, +0.055, 0.0), r0=0.011, r1=0.016, n_seg=12)
    beam.add_tube_between("gilt_bronze", (+0.54, 0.0, 0.0), (0.0, +0.055, 0.0), r0=0.011, r1=0.016, n_seg=12)
    beam.add_tube_between("gilt_bronze", (-0.55, 0.0, 0.0), (+0.55, 0.0, 0.0), r0=0.012, n_seg=12)
    beam.add_annulus("brass", 0.018, 0.048, -0.018, +0.018, n_seg=20, axis="z")
    # Downward pointer needle toward zero-index scale
    beam.add_cylinder("brass", 0.003, 0.008, 0.44, n_seg=10, center=(0.0, -0.22, +0.035))
    for sx in (-0.50, +0.50):
        beam.add_torus("brass", 0.022, 0.005, n_maj=16, n_min=6, axis="z", offset=(sx, -0.018, 0.0))

    def _build_scale_pan(name: str, with_bullion: bool) -> MultiMatMeshBuilder:
        pan = MultiMatMeshBuilder(name)
        y_pan = -0.42  # y_world = 1.42 - 0.42 = 1.00 m (20 cm above slate tabletop!)
        r_pan = 0.125
        # Triple brass suspension chains!
        for k in range(3):
            a = k * TAU / 3.0
            pan.add_chain_between(
                "brass",
                (0.0, -0.02, 0.0),
                ((r_pan - 0.012) * math.sin(a), y_pan + 0.015, (r_pan - 0.012) * math.cos(a)),
                n_links=8, link_r=0.012, wire_r=0.0035,
            )
        # Dished hammered brass scale pan
        pan.add_lathe("brass", [
            (0.0, y_pan - 0.018), (0.095, y_pan - 0.012), (r_pan, y_pan + 0.016),
            (r_pan - 0.008, y_pan + 0.016), (0.090, y_pan - 0.006), (0.0, y_pan - 0.010),
        ], n_seg=28)
        if with_bullion:
            # Gold bullion bars & nuggets being weighed
            pan.add_box("gold_bullion", (0.068, 0.030, 0.12), (-0.025, y_pan + 0.008, 0.0), rot=_rot_y(0.2))
            pan.add_box("gold_bullion", (0.058, 0.026, 0.10), (+0.035, y_pan + 0.006, 0.01), rot=_rot_y(-0.3))
            pan.add_sphere("gold_bullion", 0.020, center=(0.0, y_pan + 0.032, -0.01), n_seg=12, n_rings=8)
        else:
            # Imperial octagonal standard weights
            pan.add_cylinder("gilt_bronze", 0.038, 0.034, 0.052, n_seg=8, smooth=False, center=(-0.025, y_pan + 0.018, 0.0))
            pan.add_sphere("brass", 0.014, center=(-0.025, y_pan + 0.052, 0.0), n_seg=10, n_rings=6)
            pan.add_cylinder("gilt_bronze", 0.026, 0.023, 0.038, n_seg=8, smooth=False, center=(+0.038, y_pan + 0.011, 0.015))
            pan.add_cylinder("brass", 0.018, 0.016, 0.026, n_seg=8, smooth=False, center=(+0.022, y_pan + 0.005, -0.035))
        return pan

    return SceneNodeSpec(
        "BullionScaleRoot",
        children=[
            SceneNodeSpec(
                "CarvedSlateTable",
                visual=tbl,
                children=[SceneNodeSpec("TableCollider-convcolonly", collider=col_tbl)],
            ),
            SceneNodeSpec(
                "BeamTiltPivot",
                translation=(0.0, 1.42, 0.0),
                visual=beam,
                children=[
                    SceneNodeSpec("LeftBullionPanPivot", translation=(-0.50, 0.0, 0.0), visual=_build_scale_pan("LeftBullionPan", True)),
                    SceneNodeSpec("RightStandardPanPivot", translation=(+0.50, 0.0, 0.0), visual=_build_scale_pan("RightStandardPan", False)),
                ],
            ),
        ],
    )


def build_azure_dream_shutter_and_cot() -> SceneNodeSpec:
    """
    6. godot/data/xanadu/azure_dream_shutter_and_cot.glb
       AzureDreamStationRoot ->
         DreamCotAssembly (0.82 m W x 1.96 m L x 0.52 m H + 1.20 m H sound-grid headboard screen,
           tul-reed mat, azure folded blanket, brass waking-bell & low scribe desk + SleepAnchorMarker (0, 0.44, 0) + CotCollider-convcolonly)
         StationShutterRig (2.40 m W x 2.80 m H cedar & blue-moonglass clerestory window frame
           + ShutterWinchPivot + LouvreBlade_0..5 + BrakedWheelPivot).
    """
    # --- Sub-Assembly A: DreamCotAssembly (local origin = cot center on floor y=0.000 m!) ---
    cot = MultiMatMeshBuilder("DreamCotMesh")
    cw, cl = 0.82, 1.96
    # Joined Himalayan cedar cot frame (rails at y = 0.30..0.38 m, 4 turned legs y = 0.00..0.38 m + 12 gallery spindles)
    cot.add_box("rosewood", (cw, 0.075, cl), (0.0, 0.34, 0.0))
    for sx in (-0.36, +0.36):
        cot.add_cylinder("rosewood", 0.018, 0.018, 1.78, n_seg=14, axis="z", center=(sx, 0.16, 0.0))
        for sz_sp in np.linspace(-0.75, +0.75, 7):
            cot.add_lathe("rosewood", [
                (0.012, 0.16), (0.020, 0.21), (0.011, 0.26), (0.018, 0.31)
            ], n_seg=14, offset=(sx, 0.0, float(sz_sp)))
        for sz in (-0.91, +0.91):
            cot.add_lathe("rosewood", [
                (0.036, 0.00), (0.044, 0.08), (0.032, 0.20), (0.046, 0.32), (0.0, 0.32)
            ], n_seg=18, offset=(sx, 0.0, sz))
    # Woven golden tul-reed sleeping mat (top at exact y = 0.440 m -> matches SleepAnchorMarker (0, 0.44, 0)!)
    cot.add_box("tul_reed", (0.78, 0.062, 1.90), (0.0, 0.409, 0.0))
    # Cylindrical woven reed & linen head-bolster at -Z head end
    cot.add_cylinder("pecha_paper", 0.075, 0.075, 0.68, n_seg=18, axis="x", center=(0.0, 0.485, -0.74))
    # Deep-azure folded quilted blanket at +Z foot end (reaching exact cot bedding height y = 0.520 m!)
    cot.add_box("azure_blanket", (0.80, 0.080, 0.72), (0.0, 0.480, +0.52))
    cot.add_cylinder("azure_blanket", 0.042, 0.042, 0.80, n_seg=14, axis="x", center=(0.0, 0.480, +0.16))

    # 1.20 m H Tocharian Sound-Grid Turning Headboard Screen at z = -0.98 m (y = 0.000 .. 1.200 m)
    cot.add_box("rosewood", (0.86, 0.055, 0.055), (0.0, 1.172, -0.98))
    cot.add_box("rosewood", (0.86, 0.055, 0.055), (0.0, 0.42, -0.98))
    for sx in (-0.41, +0.41):
        cot.add_cylinder("rosewood", 0.028, 0.026, 1.20, n_seg=14, center=(sx, 0.60, -0.98))
    # Revolving Tocharian Sound-Grid copper-gilt prayer tablet panel in the headboard!
    cot.add_box("copper_drum", (0.70, 0.66, 0.028), (0.0, 0.80, -0.98))
    cot.add_box("order_blue", (0.74, 0.70, 0.018), (0.0, 0.80, -0.98))

    # Low Waking-Scribe Desk beside the cot (+X = +0.76 m, z = -0.30 m) + Brass Waking-Bell & Wax Diptych!
    dx, dz = 0.76, -0.28
    cot.add_box("order_blue", (0.52, 0.04, 0.74), (dx, 0.50, dz))
    for lx in (dx - 0.22, dx + 0.22):
        for lz in (dz - 0.32, dz + 0.32):
            cot.add_cylinder("rosewood", 0.022, 0.018, 0.50, n_seg=10, center=(lx, 0.25, lz))
    # Open hinged walnut/blue-wax Tocharian tablet diptych + brass stylus
    cot.add_box("rosewood", (0.16, 0.014, 0.22), (dx - 0.06, 0.528, dz + 0.06), rot=_rot_y(0.15))
    cot.add_box("order_blue", (0.14, 0.016, 0.20), (dx - 0.06, 0.530, dz + 0.06), rot=_rot_y(0.15))
    cot.add_cylinder("brass", 0.005, 0.002, 0.17, n_seg=8, axis="z", center=(dx + 0.08, 0.526, dz + 0.08), rot=_rot_y(-0.3))
    # Arched Brass Waking-Bell on desk
    cot.add_cylinder("brass", 0.055, 0.048, 0.02, n_seg=16, center=(dx + 0.08, 0.53, dz - 0.20))
    cot.add_torus("brass", 0.065, 0.007, n_maj=16, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(dx + 0.08, 0.62, dz - 0.20))
    cot.add_lathe("gilt_bronze", [(0.042, 0.56), (0.036, 0.60), (0.018, 0.63), (0.0, 0.64)], n_seg=18, offset=(dx + 0.08, 0.0, dz - 0.20))
    # Hooded Azure Keeper Lamp (downward-shaded zero upward glare!)
    cot.add_lathe("brass", [(0.045, 0.52), (0.030, 0.56), (0.048, 0.62), (0.072, 0.66), (0.018, 0.70), (0.0, 0.71)], n_seg=18, offset=(dx - 0.12, 0.0, dz - 0.22))
    cot.add_cylinder("moonglass_blue", 0.042, 0.036, 0.06, n_seg=14, center=(dx - 0.12, 0.60, dz - 0.22))

    col_cot = build_convex_box_collider((0.84, 0.52, 1.98), y0=0.00)

    # --- Sub-Assembly B: StationShutterRig (2.40 m W x 2.80 m H Clerestory Shutter Bay!) ---
    frame = MultiMatMeshBuilder("ClerestoryFrameMesh")
    # Lower dressed masonry & turquoise-tile dado sill wall (2.40 m W x 0.84 m H x 0.32 m D)
    frame.add_box("granite", (2.40, 0.76, 0.30), (0.0, 0.38, 0.0))
    frame.add_box("turquoise_tile", (2.42, 0.08, 0.34), (0.0, 0.80, 0.0))
    # Twin carved cedar jamb piers & lintel cornice reaching exact 2.800 m H!
    for sx in (-1.0, +1.0):
        frame.add_box("rosewood", (0.28, 1.84, 0.30), (sx * 1.06, 1.76, 0.0))
        frame.add_box("order_blue", (0.18, 1.70, 0.32), (sx * 1.06, 1.76, 0.0))
    frame.add_box("rosewood", (2.40, 0.12, 0.34), (0.0, 2.74, 0.0))  # Top at exact y = 2.800 m!
    frame.add_box("gilt_bronze", (2.36, 0.04, 0.36), (0.0, 2.66, 0.0))

    # Leaded Blue-Moonglass Clerestory Window Panes + Mullions inside bay (x in [-0.92, +0.92], y in [0.84, 2.64])
    frame.add_box("moonglass_blue", (1.84, 1.80, 0.016), (0.0, 1.74, -0.06))
    for mx in (-0.46, 0.0, +0.46):
        frame.add_box("brass", (0.028, 1.80, 0.036), (mx, 1.74, -0.06))
    for my in (1.29, 1.74, 2.19):
        frame.add_box("brass", (1.84, 0.024, 0.036), (0.0, my, -0.06))

    # Stationary Wall-Brackets + Stitched Oiled-Leather Friction Brake Band around silent kora wheel (-X pier, x=-1.04, y=1.32, z=+0.22)!
    for dy in (-0.28, +0.28):
        frame.add_box("gilt_bronze", (0.08, 0.04, 0.20), (-1.04, 1.32 + dy, +0.16))
    # Visible leather friction-brake strap hugging the silent prayer wheel drum so it never clicks!
    frame.add_torus("order_blue", 0.146, 0.016, n_maj=24, n_min=8, arc0=-0.65 * math.pi, arc1=+0.65 * math.pi, offset=(-1.04, 1.32, +0.22))
    # Winch bracket on +X pier (x = +1.04, y = 1.24, z = +0.18) + interlocking brass shutter pull-chains & rosettes
    frame.add_box("gilt_bronze", (0.14, 0.18, 0.16), (+1.04, 1.24, +0.16))
    frame.add_chain_between("brass", (+0.92, 1.24, +0.12), (+0.92, 2.52, +0.10), n_links=18, link_r=0.014, wire_r=0.004)
    frame.add_chain_between("brass", (-0.90, 1.24, +0.10), (-0.90, 2.52, +0.10), n_links=16, link_r=0.013, wire_r=0.004)
    # 4 Gilt-bronze 8-spoke Station-Pass medallions along upper clerestory frieze
    for mx_r in (-0.72, -0.24, +0.24, +0.72):
        frame.add_spoked_wheel("gilt_bronze", "brass", 0.075, 0.058, 0.020, 0.016, n_spokes=8, n_seg=24, axis="z", center=(mx_r, 2.54, +0.16))

    col_shutter = build_convex_box_collider((2.40, 2.80, 0.32), y0=0.00)

    # ShutterWinchPivot at (+1.04, 1.24, +0.22)
    winch = MultiMatMeshBuilder("ShutterWinchMesh")
    winch.add_cylinder("brass", 0.065, 0.065, 0.10, n_seg=20, axis="x", center=(0.0, 0.0, 0.0))
    winch.add_spoked_wheel("gilt_bronze", "brass", 0.13, 0.105, 0.032, 0.020, n_spokes=6, n_seg=24, axis="x", center=(0.07, 0.0, 0.0), with_handle=True)

    # 6 Articulated LouvreBlade_0..5 Pivots spanning the clerestory window (y = 1.00 .. 2.45 m)
    louvre_nodes: List[SceneNodeSpec] = []
    for li in range(6):
        ly = 1.00 + li * 0.29
        lb = MultiMatMeshBuilder(f"LouvreBlade_{li}")
        r_lv = _rot_x(0.42)  # Partially angled Station-Pass shutter blades!
        lb.add_box("rosewood", (1.80, 0.024, 0.29), (0.0, 0.0, 0.0), rot=r_lv)
        lb.add_box("order_blue", (1.74, 0.028, 0.22), (0.0, 0.0, 0.0), rot=r_lv)
        lb.add_cylinder("brass", 0.010, 0.010, 1.84, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
        louvre_nodes.append(SceneNodeSpec(f"LouvreBlade_{li}", translation=(0.0, ly, +0.06), visual=lb))

    # BrakedWheelPivot at (-1.04, 1.32, +0.22) (Leather-band-braked silent kora prayer wheel!)
    kora = MultiMatMeshBuilder("BrakedWheelMesh")
    kora.add_cylinder("brass", 0.016, 0.016, 0.58, n_seg=14, center=(0.0, 0.0, 0.0))
    kora.add_cylinder("copper_drum", 0.138, 0.138, 0.44, n_seg=28, center=(0.0, 0.0, 0.0), u_panels=3)
    for ky in (-0.21, +0.21):
        kora.add_annulus("gilt_bronze", 0.02, 0.148, ky - 0.015, ky + 0.015, n_seg=28, bevel=0.005)

    return SceneNodeSpec(
        "AzureDreamStationRoot",
        children=[
            SceneNodeSpec(
                "DreamCotAssembly",
                translation=(-0.28, 0.0, +0.44),
                visual=cot,
                children=[
                    SceneNodeSpec("SleepAnchorMarker", translation=(0.0, 0.44, 0.0)),
                    SceneNodeSpec("CotCollider-convcolonly", collider=col_cot),
                ],
            ),
            SceneNodeSpec(
                "StationShutterRig",
                translation=(0.0, 0.0, -0.92),
                visual=frame,
                children=[
                    SceneNodeSpec("ShutterWallCollider-convcolonly", collider=col_shutter),
                    SceneNodeSpec("ShutterWinchPivot", translation=(+1.04, 1.24, +0.22), visual=winch),
                    *louvre_nodes,
                    SceneNodeSpec("BrakedWheelPivot", translation=(-1.04, 1.32, +0.22), visual=kora),
                ],
            ),
        ],
    )


def build_longsong_woodblock_press() -> SceneNodeSpec:
    """
    7. godot/data/oidong/longsong_woodblock_press.glb
       Envelope: 1.85 m L (along Z) x 1.15 m W (across X) x 2.10 m H (y in [0.000, 2.100]).
       GraniteAndTimberFrame + PressFrameCollider-convcolonly
       + CoffinCarriageNode + PullBarPivot (0, 1.32, 0.22) -> ScrewSpindlePivot -> PlatenBlockNode.
    """
    frm = MultiMatMeshBuilder("GraniteAndTimberFrame")
    # Dressed Oidong grey-granite foundation slabs (y = 0.000 .. 0.200 m, Z = -0.90 .. +0.90)
    frm.add_box("granite", (0.96, 0.20, 1.84), (-0.06, 0.10, 0.0))

    # Twin massive Order-blue & Cinnabar painted highland timber cheeks at z = +0.22 m (x = +-0.38 m, y = 0.20 .. 1.88 m)
    for sx in (-1.0, +1.0):
        frm.add_box("cinnabar", (0.14, 1.66, 0.26), (sx * 0.38, 1.03, +0.22))
        frm.add_box("order_blue", (0.15, 1.46, 0.18), (sx * 0.38, 1.03, +0.22))
        frm.add_box("gilt_bronze", (0.16, 0.10, 0.28), (sx * 0.38, 1.76, +0.22))
        # Diagonal mortised timber braces along Z
        frm.add_tube_between("cinnabar", (sx * 0.38, 0.22, -0.35), (sx * 0.38, 0.78, +0.16), r0=0.045, n_seg=10)
        frm.add_tube_between("cinnabar", (sx * 0.38, 0.22, +0.78), (sx * 0.38, 0.78, +0.28), r0=0.045, n_seg=10)

    # Heavy Head-Beam (y = 1.64 .. 1.84 m) & Winter-Beam (y = 0.72 .. 0.82 m) at z = +0.22 m
    frm.add_box("cinnabar", (0.96, 0.18, 0.30), (0.0, 1.73, +0.22))
    frm.add_box("gilt_bronze", (0.30, 0.20, 0.32), (0.0, 1.73, +0.22))
    frm.add_annulus("brass", 0.05, 0.12, 1.60, 1.66, n_seg=20, offset=(0.0, 0.0, +0.22))

    # Full 1.85 m Horizontal Carriage Rail Bed (z in [-0.925, +0.925], y = 0.74 .. 0.80 m) + end trestle legs
    frm.add_box("rosewood", (0.72, 0.08, 1.85), (0.0, 0.74, 0.0))
    for sx in (-0.26, +0.26):
        frm.add_box("steel", (0.035, 0.025, 1.82), (sx, 0.79, 0.0))
        frm.add_cylinder("cinnabar", 0.048, 0.044, 0.54, n_seg=12, center=(sx, 0.47, -0.80))
        frm.add_cylinder("cinnabar", 0.048, 0.044, 0.54, n_seg=12, center=(sx, 0.47, +0.80))
    # Rounce spit crank under rail bed on -X side
    frm.add_cylinder("rosewood", 0.055, 0.055, 0.52, n_seg=16, axis="x", center=(-0.12, 0.64, -0.10))
    frm.add_spoked_wheel("brass", "steel", 0.12, 0.095, 0.03, 0.02, n_spokes=5, n_seg=20, axis="x", center=(-0.44, 0.64, -0.10), with_handle=True)

    # Ink-Stone Side Bench on +X side (within 1.15 m W: x in [+0.28, +0.575], z in [-0.62, -0.02], y = 0.78 m)
    frm.add_box("order_blue", (0.29, 0.05, 0.62), (+0.43, 0.78, -0.32))
    for lz in (-0.58, -0.06):
        frm.add_cylinder("rosewood", 0.030, 0.026, 0.76, n_seg=10, center=(+0.52, 0.38, lz))
    # Glistening black-slate ink slab + copper water pot + twin felt/horsehair ink brayers (baren)!
    frm.add_box("black_slate", (0.20, 0.024, 0.28), (+0.44, 0.815, -0.40))
    frm.add_lathe("copper", [(0.0, 0.805), (0.042, 0.805), (0.052, 0.84), (0.032, 0.87), (0.0, 0.875)], n_seg=16, offset=(+0.45, 0.0, -0.14))
    for bz in (-0.22, -0.10):
        frm.add_cylinder("rosewood", 0.042, 0.046, 0.032, n_seg=16, center=(+0.39, 0.82, bz))
        frm.add_torus("tul_reed", 0.028, 0.010, n_maj=14, n_min=6, axis="x", arc0=0.0, arc1=math.pi, offset=(+0.39, 0.836, bz))

    # Overhead Drying Cord Standards reaching exact y = 2.100 m + 6 Freshly Printed Dar-ling Pecha Sheets!
    for sz in (-0.82, +0.76):
        frm.add_cylinder("order_blue", 0.022, 0.018, 1.32, n_seg=16, center=(+0.38, 1.44, sz))
        frm.add_sphere("gilt_bronze", 0.026, center=(+0.38, 2.074, sz), n_seg=18, n_rings=10)  # Top = 2.100 m exact!
    # Braided brass drying line + spring clips + rounce drive chains + stacked sutra pecha bundle on bench!
    frm.add_chain_between("brass", (+0.38, 2.05, -0.80), (+0.38, 2.05, +0.74), n_links=22, link_r=0.013, wire_r=0.0035)
    frm.add_chain_between("steel", (-0.12, 0.69, -0.10), (-0.12, 0.77, -0.78), n_links=14, link_r=0.013, wire_r=0.004)
    frm.add_chain_between("steel", (-0.12, 0.69, -0.10), (-0.12, 0.77, +0.68), n_links=14, link_r=0.013, wire_r=0.004)
    # Stacked finished pecha bundle clamped between carved cinnabar boards on side bench (+0.44, 0.84, +0.08)
    frm.add_box("order_blue", (0.28, 0.05, 0.50), (+0.43, 0.78, +0.20))
    frm.add_cylinder("rosewood", 0.030, 0.026, 0.76, n_seg=12, center=(+0.52, 0.38, +0.40))
    frm.add_box("cinnabar", (0.14, 0.016, 0.36), (+0.43, 0.814, +0.20))
    frm.add_box("pecha_paper", (0.12, 0.065, 0.34), (+0.43, 0.854, +0.20))
    frm.add_box("cinnabar", (0.14, 0.016, 0.36), (+0.43, 0.895, +0.20))
    frm.add_torus("gold_bullion", 0.062, 0.008, n_maj=20, n_min=8, axis="z", offset=(+0.43, 0.854, +0.20))
    for i, pz in enumerate(np.linspace(-0.68, +0.62, 6)):
        # Oblong Dar-ling pecha sheets draped over the drying line with bronze pinch-clips
        sway = _rot_z(0.06 * ((-1) ** i))
        frm.add_box("pecha_paper", (0.006, 0.16, 0.19), (+0.38, 1.97, float(pz)), rot=sway)
        frm.add_torus("brass", 0.014, 0.004, n_maj=14, n_min=6, axis="z", offset=(+0.38, 2.05, float(pz)))

    col_frm = build_convex_box_collider((1.14, 1.84, 1.84), y0=0.00)

    # --- CoffinCarriageNode at (0, 0.80, -0.28) (Slides along Z rails under platen at z = +0.22!) ---
    coffin = MultiMatMeshBuilder("CoffinCarriageMesh")
    coffin.add_box("rosewood", (0.58, 0.055, 0.68), (0.0, 0.028, 0.0))
    coffin.add_box("black_slate", (0.50, 0.026, 0.58), (0.0, 0.065, 0.0))
    # Carved Pearwood Sutra Woodblock Matrix (inked raised relief) + brass corner chase wedges
    coffin.add_box("rosewood", (0.42, 0.034, 0.18), (0.0, 0.092, +0.06))
    coffin.add_box("black_slate", (0.39, 0.008, 0.15), (0.0, 0.111, +0.06))
    # Angled Open Tympan & Frisket Frame holding a cream Dar-ling pecha sheet ready to fold down!
    tymp_r = _rot_x(-0.88)
    coffin.add_box("cinnabar", (0.52, 0.018, 0.46), (0.0, 0.22, -0.44), rot=tymp_r)
    coffin.add_box("pecha_paper", (0.42, 0.006, 0.16), (0.0, 0.23, -0.44), rot=tymp_r)

    # --- PullBarPivot at exact (0, 1.32, 0.22) -> ScrewSpindlePivot ; Pivot_PlatenBlock moves purely vertically ---
    pull = MultiMatMeshBuilder("PullBarArmMesh")
    pull.add_box("steel", (0.13, 0.08, 0.13), (0.0, 0.0, 0.0))
    # Curved wrought-iron pull bar + turned pearwood grip aimed into open +Z operator front sector
    pull.add_tube_between("steel", (0.0, 0.0, 0.0), (-0.04, -0.02, 0.26), r0=0.022, r1=0.018, n_seg=12)
    pull.add_tube_between("rosewood", (-0.04, -0.02, 0.26), (-0.08, -0.02, 0.46), r0=0.026, r1=0.022, n_seg=14)

    spindle = MultiMatMeshBuilder("ScrewSpindleMesh")
    spindle.add_cylinder("gilt_bronze", 0.048, 0.048, 0.56, n_seg=20, center=(0.0, +0.08, 0.0))
    for sy in np.linspace(-0.14, +0.30, 10):
        spindle.add_torus("brass", 0.050, 0.007, n_maj=18, n_min=6, offset=(0.0, float(sy), 0.0))

    platen = MultiMatMeshBuilder("PlatenBlockMesh")
    # Heavy iron-bound seasoned pearwood platen block suspended on 4 equalizing brass hooks
    platen.add_box("rosewood", (0.52, 0.09, 0.34), (0.0, 0.0, 0.0))
    platen.add_box("steel", (0.54, 0.025, 0.36), (0.0, -0.038, 0.0))
    platen.add_cylinder("brass", 0.075, 0.060, 0.06, n_seg=18, center=(0.0, +0.07, 0.0))
    for sx in (-0.21, +0.21):
        for sz in (-0.12, +0.12):
            platen.add_cylinder("brass", 0.009, 0.009, 0.22, n_seg=8, center=(sx, +0.14, sz))

    return SceneNodeSpec(
        "WoodblockPressRoot",
        children=[
            SceneNodeSpec(
                "GraniteAndTimberFrame",
                visual=frm,
                children=[SceneNodeSpec("PressFrameCollider-convcolonly", collider=col_frm)],
            ),
            SceneNodeSpec("CoffinCarriageNode", translation=(0.0, 0.80, -0.28), visual=coffin),
            SceneNodeSpec(
                "PullBarPivot",
                translation=(0.0, 1.32, 0.22),
                visual=pull,
                children=[
                    SceneNodeSpec(
                        "ScrewSpindlePivot",
                        translation=(0.0, 0.0, 0.0),
                        visual=spindle,
                    ),
                ],
            ),
            SceneNodeSpec("Pivot_PlatenBlock", translation=(0.0, 1.06, 0.22), visual=platen),
        ],
    )


def build_longsong_hall_of_hours_clocks() -> SceneNodeSpec:
    """
    8. godot/data/oidong/longsong_hall_of_hours_clocks.glb
       Envelope: 3.20 m W x 1.40 m D x 3.80 m H (y in [0.000, 3.800]).
       GraniteDaisPlinth + DaisCollider-convcolonly:
         Left (-0.82 m): 3.80 m H Song/Tibetan Bronze Escapement Water-Clock
           (ClepsydraTower -> CelestialGlobePivot, EscapementWaterWheelPivot, HourJackTrackPivot)
         Right (+0.88 m): 2.10 m H Lead-Shielded Ancient Atomic Phase-Clock
           (AncientChronometer -> VernierDriftDialPivot)
    """
    dais = MultiMatMeshBuilder("GraniteDaisPlinth")
    # 3.20 m W x 1.40 m D x 0.34 m H Moulded Oidong Granite & Cinnabar Roof-Hall Dais
    dais.add_box("granite", (3.20, 0.14, 1.40), (0.0, 0.07, 0.0))
    dais.add_box("cinnabar", (3.10, 0.10, 1.30), (0.0, 0.19, 0.0))
    dais.add_box("granite", (3.16, 0.10, 1.36), (0.0, 0.29, 0.0))
    # Brass & copper synchronous comparison conduit linking the two clocks across the dais!
    dais.add_box("copper", (1.60, 0.025, 0.06), (0.03, 0.352, -0.18))
    dais.add_cylinder("brass_scale", 0.09, 0.08, 0.06, n_seg=20, center=(0.05, 0.37, +0.28))

    col_dais = build_convex_box_collider((3.20, 0.36, 1.40), y0=0.00)

    # ==========================================================================
    # LEFT (-X = -0.82 m): 3.80 m H Song/Tibetan Bronze Escapement Clepsydra Tower
    # Local y = 0.000 sits at dais top y_world = 0.340 m -> local top = +3.460 m (world 3.800 m!)
    # ==========================================================================
    clep = MultiMatMeshBuilder("ClepsydraTowerMesh")
    # 4 Cinnabar & Gilt-Bronze Pagoda Corner Columns (x_loc = +-0.54, z_loc = +-0.46, y_loc = 0.00 .. 2.86 m)
    for sx in (-0.54, +0.54):
        for sz in (-0.46, +0.46):
            clep.add_lathe("gilt_bronze", [(0.075, 0.00), (0.065, 0.08), (0.048, 0.14)], n_seg=14, offset=(sx, 0.0, sz))
            clep.add_cylinder("cinnabar", 0.044, 0.038, 2.72, n_seg=14, center=(sx, 1.50, sz), cap_bot=False, cap_top=False)
            for gy in (0.98, 2.18, 2.84):
                clep.add_torus("gilt_bronze", 0.048, 0.010, n_maj=14, n_min=6, offset=(sx, gy, sz))

    # Gallery Decks (hollow/open centers for shafts & escapement wheel!)
    for gy, col_r in ((0.98, "rosewood"), (2.22, "cinnabar"), (2.86, "gilt_bronze")):
        clep.add_box(col_r, (1.20, 0.06, 1.04), (0.0, gy, 0.0))
    # Upturned Tibetan Gilt-Copper Eave Cornice Crown around top observatory platform (y_loc = 2.88 .. 3.00)
    clep.add_annulus("turquoise_tile", 0.36, 0.68, 2.89, 2.96, n_seg=8, smooth=False, bevel=0.015)

    # 3 Cascading Constant-Head Bronze Clepsydra Water Cisterns on -X/-Z tier + Dragon Spouts!
    for ti, (tx, ty, tz, tr) in enumerate([(-0.32, 2.50, -0.22, 0.17), (-0.30, 2.08, -0.18, 0.15), (-0.24, 1.78, -0.06, 0.13)]):
        clep.add_lathe("copper", [
            (0.0, ty - 0.12), (tr * 0.85, ty - 0.10), (tr, ty + 0.08), (tr + 0.018, ty + 0.10), (tr - 0.015, ty + 0.10), (tr - 0.02, ty - 0.06), (0.0, ty - 0.08)
        ], n_seg=20, offset=(tx, 0.0, tz))
        clep.add_tube_between("gilt_bronze", (tx + tr * 0.8, ty - 0.06, tz), (tx + tr + 0.09, ty - 0.14, tz + 0.06), r0=0.016, r1=0.011, n_seg=8)
    # Bottom sump basin receiving water from escapement scoops
    clep.add_annulus("copper", 0.02, 0.42, 0.02, 0.18, n_seg=24, bevel=0.015)
    # Su Song Heavenly-Balance Escapement Trip-Lever Fork above water wheel
    clep.add_box("gilt_bronze", (0.62, 0.028, 0.032), (0.06, 2.12, +0.10), rot=_rot_z(-0.14))
    clep.add_sphere("brass", 0.038, center=(0.36, 2.08, +0.10), n_seg=12, n_rings=8)
    # Central vertical bronze drive shaft linking water wheel -> jack carousel (stopped below top gallery deck so globe clears)
    clep.add_cylinder("brass", 0.024, 0.022, 2.66, n_seg=14, center=(0.0, 1.48, -0.10))
    import sys as _sys
    _geom_dir = str(REPO_ROOT / "tools" / "geometry")
    if _geom_dir not in _sys.path:
        _sys.path.insert(0, _geom_dir)
    import cad_station_parts as _ccad
    # OpenCASCADE B-Rep journal pillow blocks + transverse axle beams supporting EscapementWaterWheelPivot (0, 1.58, +0.10)
    _pb_part = _ccad.build_bearing_pillow_block(bore_r=0.025, width=0.14, center_h=0.068, thickness=0.044)
    _pbm = _ccad.brep_to_uv_mesh(_pb_part, tol=0.012, uv_mode="unit01")
    for _zb in (-0.06, +0.24):
        clep.add_box("rosewood", (1.08, 0.055, 0.068), (0.0, 1.485, _zb))
        clep.add_raw("gilt_bronze", _pbm["P"], _pbm["N"], _pbm["UV"], _pbm["T"].reshape(-1), offset=(0.0, 1.58, _zb))
    # Horizontal B-Rep 16T bevel/crown gear on the central vertical shaft at y_loc = 1.47 m
    _g_vert = _ccad.build_involute_spur_gear(n_teeth=16, module_m=0.0105, thickness=0.024, bore_r=0.023, spokes=0, n_flank=2)
    _gvm = _ccad.brep_to_uv_mesh(_g_vert, tol=0.009, uv_mode="unit01")
    clep.add_raw("brass", _gvm["P"], _gvm["N"], _gvm["UV"], _gvm["T"].reshape(-1), rot=_rot_x(-0.5 * math.pi), offset=(0.0, 1.47, -0.10))

    # 1. CelestialGlobePivot at (0, 3.19, 0) -> bottom 2.924 > 2.89 gallery deck, top 3.456 -> world 3.796 m H
    globe = MultiMatMeshBuilder("CelestialGlobeMesh")
    globe.add_sphere("turquoise_tile", 0.19, center=(0.0, 0.0, 0.0), n_seg=22, n_rings=12)
    # Outer vertical meridian ring (R_outer = 0.250 + 0.016 = 0.266 m; clears cornice bore r_in=0.36 and top deck!)
    globe.add_torus("gilt_bronze", 0.250, 0.016, n_maj=28, n_min=8, axis="z")
    # Horizon & tilted ecliptic rings
    globe.add_torus("brass_scale", 0.236, 0.014, n_maj=28, n_min=7, axis="y")
    globe.add_torus("gold_bullion", 0.205, 0.011, n_maj=26, n_min=7, axis="y", rot=_rot_z(0.41))

    # 2. EscapementWaterWheelPivot at (0, 1.58, +0.10) (Spoked Ø 0.88 m bronze wheel + 12 tipping scoops + B-Rep 16T pinion & 12T Su Song ratchet!)
    wwheel = MultiMatMeshBuilder("EscapementWaterWheelMesh")
    wwheel.add_cylinder("steel", 0.024, 0.024, 0.36, n_seg=12, axis="z", center=(0.0, 0.0, +0.02))
    wwheel.add_spoked_wheel("gilt_bronze", "brass", 0.40, 0.35, 0.075, 0.038, n_spokes=8, n_seg=28, axis="z")
    _ratch_part, _ = _ccad.build_ratchet_wheel_and_pawl(n_teeth=12, outer_r=0.185, inner_r=0.150, thickness=0.022, bore_r=0.025)
    _rm = _ccad.brep_to_uv_mesh(_ratch_part, tol=0.009, uv_mode="unit01")
    wwheel.add_raw("brass", _rm["P"], _rm["N"], _rm["UV"], _rm["T"].reshape(-1), offset=(0.0, 0.0, +0.065))
    wwheel.add_raw("gilt_bronze", _gvm["P"], _gvm["N"], _gvm["UV"], _gvm["T"].reshape(-1), offset=(0.0, 0.0, -0.095))
    for k in range(12):
        a = k * TAU / 12.0
        sx_w, sy_w = 0.43 * math.cos(a), 0.43 * math.sin(a)
        # Open-topped bronze scoop bucket around rim
        wwheel.add_lathe("copper", [
            (0.0, -0.04), (0.036, -0.035), (0.045, +0.035), (0.038, +0.035), (0.030, -0.025), (0.0, -0.03)
        ], n_seg=10, rot=_rot_z(a - 0.35), offset=(sx_w, sy_w, 0.0))

    # 3. HourJackTrackPivot at (0, 0.56, +0.10) (Revolving carousel of 8 painted monastic hour-tablet figurines + B-Rep 18T drive ring!)
    jacks = MultiMatMeshBuilder("HourJackTrackMesh")
    jacks.add_annulus("brass_scale", 0.24, 0.34, -0.02, +0.02, n_seg=26, bevel=0.005)
    _g_jack = _ccad.build_involute_spur_gear(n_teeth=18, module_m=0.011, thickness=0.022, bore_r=0.024, spokes=0, n_flank=2)
    _gjm = _ccad.brep_to_uv_mesh(_g_jack, tol=0.009, uv_mode="unit01")
    jacks.add_raw("gilt_bronze", _gjm["P"], _gjm["N"], _gjm["UV"], _gjm["T"].reshape(-1), rot=_rot_x(-0.5 * math.pi), offset=(0.0, -0.028, 0.0))
    for k in range(8):
        a = k * TAU / 8.0
        jx, jz = 0.29 * math.sin(a), 0.29 * math.cos(a)
        r_j = _rot_y(a)
        col_robe = "cinnabar" if k % 2 == 0 else "order_blue"
        jacks.add_cylinder(col_robe, 0.032, 0.022, 0.16, n_seg=10, center=(jx, 0.10, jz))
        jacks.add_sphere("gold_bullion", 0.022, center=(jx, 0.205, jz), n_seg=10, n_rings=6)
        # Raised gilt hour-tablet held in front of chest!
        jacks.add_box("gold_bullion", (0.036, 0.068, 0.010), (0.325 * math.sin(a), 0.13, 0.325 * math.cos(a)), rot=r_j)

    # ==========================================================================
    # RIGHT (+X = +0.88 m): 2.10 m H Sealed Ancient Atomic Phase-Clock
    # Local y = 0.000 sits at dais top y_world = 0.340 m -> local top = +1.760 m (exact 2.100 m H!)
    # ==========================================================================
    anc = MultiMatMeshBuilder("AncientChronometerMesh")
    # Dull Octagonal Lead Containment Base & Waist Bands (y_loc = 0.00 .. 1.760 m)
    anc.add_lathe("lead", [
        (0.46, 0.00), (0.46, 0.22), (0.41, 0.28), (0.41, 0.54), (0.37, 0.58), (0.0, 0.58)
    ], n_seg=8, smooth_radial=False)
    # Ghost-White Ancient Ceramic Core Monolith (chamfered octagonal precision housing, y_loc = 0.58 .. 1.66 m)
    anc.add_lathe("ancient_white", [
        (0.35, 0.58), (0.36, 0.62), (0.36, 1.54), (0.31, 1.64), (0.18, 1.72), (0.0, 1.760)
    ], n_seg=8, smooth_radial=False)
    # Upper Lead Radiation Collar & Order Wax-Seal Containment Padlock on front
    anc.add_annulus("lead", 0.34, 0.385, 1.42, 1.52, n_seg=8, smooth=False, bevel=0.01)
    anc.add_box("gilt_bronze", (0.08, 0.11, 0.04), (-0.22, 0.42, +0.39))
    anc.add_torus("brass", 0.025, 0.006, n_maj=12, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(-0.22, 0.49, +0.39))
    anc.add_cylinder("cinnabar", 0.026, 0.026, 0.012, n_seg=14, axis="z", center=(-0.22, 0.34, +0.39))

    # 11 Stacked Radial Copper Heat-Pipe Cooling Fins around mid-upper core (y_loc = 1.08 .. 1.38 m)
    for fy in np.linspace(1.10, 1.36, 11):
        anc.add_annulus("copper", 0.35, 0.435, float(fy) - 0.005, float(fy) + 0.005, n_seg=16)
    for k in range(4):
        a = (k + 0.5) * 0.5 * math.pi
        anc.add_cylinder("copper", 0.018, 0.018, 0.96, n_seg=10, center=(0.39 * math.sin(a), 0.92, 0.39 * math.cos(a)))

    # Glowing Turquoise Phase-Lock Status Eye at y_loc = 1.48 m, z_loc = +0.35 m
    anc.add_annulus("brass", 0.052, 0.078, +0.33, +0.37, n_seg=24, axis="z", bevel=0.006, offset=(0.0, 1.48, 0.0))
    anc.add_sphere("turquoise_glow", 0.054, center=(0.0, 1.48, +0.35), n_seg=20, n_rings=10)

    # Recessed Silvered Vernier Time-Slip Dial Bezel at y_loc = 0.84 m, z_loc = +0.35 m
    anc.add_annulus("gilt_bronze", 0.175, 0.215, +0.33, +0.38, n_seg=32, axis="z", bevel=0.008, offset=(0.0, 0.84, 0.0))
    anc.add_cylinder("brass_scale", 0.178, 0.178, 0.016, n_seg=32, axis="z", center=(0.0, 0.84, +0.345))
    anc.add_cylinder("clear_glass", 0.176, 0.176, 0.006, n_seg=28, axis="z", center=(0.0, 0.84, +0.376))

    # VernierDriftDialPivot at (0, 0.84, +0.362) (Microsecond LS-nnn time-slip needle!)
    needle = MultiMatMeshBuilder("VernierDriftNeedleMesh")
    needle.add_cylinder("brass", 0.018, 0.014, 0.016, n_seg=16, axis="z")
    needle.add_tube_between("steel", (0.0, -0.045, 0.0), (0.0, +0.155, 0.0), r0=0.006, r1=0.002, n_seg=8)
    needle.add_annulus("gold_bullion", 0.008, 0.018, -0.004, +0.004, n_seg=14, axis="z", offset=(0.0, -0.038, 0.0))

    return SceneNodeSpec(
        "HallOfHoursRoot",
        children=[
            SceneNodeSpec(
                "GraniteDaisPlinth",
                visual=dais,
                children=[SceneNodeSpec("DaisCollider-convcolonly", collider=col_dais)],
            ),
            SceneNodeSpec(
                "ClepsydraTower",
                translation=(-0.82, 0.34, 0.0),
                visual=clep,
                children=[
                    SceneNodeSpec("CelestialGlobePivot", translation=(0.0, 3.19, 0.0), visual=globe),
                    SceneNodeSpec("EscapementWaterWheelPivot", translation=(0.0, 1.58, +0.10), visual=wwheel),
                    SceneNodeSpec("HourJackTrackPivot", translation=(0.0, 0.56, +0.10), visual=jacks),
                ],
            ),
            SceneNodeSpec(
                "AncientChronometer",
                translation=(+0.88, 0.34, 0.0),
                visual=anc,
                children=[
                    SceneNodeSpec("VernierDriftDialPivot", translation=(0.0, 0.84, +0.362), visual=needle),
                ],
            ),
        ],
    )


def main() -> None:
    print("=== Building All 8 Xanadu & Oidong Hero Animated Station Rigs ===")
    atlases_jpg = synthesize_hero_atlases()

    manifest = [
        (XANADU_OUT_DIR / "theodiga_great_prayer_wheel.glb", "TheodigaGreatPrayerWheel", build_theodiga_great_prayer_wheel, 5.50),
        (XANADU_OUT_DIR / "beacon_shutter_searchlight.glb", "BeaconShutterSearchlight", build_beacon_shutter_searchlight, 3.10),
        (XANADU_OUT_DIR / "flashing_eye_heliograph.glb", "FlashingEyeHeliograph", build_flashing_eye_heliograph, 1.65),
        (XANADU_OUT_DIR / "gihon_qud_coin_press.glb", "GihonQudCoinPress", build_gihon_qud_coin_press, 2.35),
        (XANADU_OUT_DIR / "gihon_fifth_bullion_scale.glb", "GihonFifthBullionScale", build_gihon_fifth_bullion_scale, 1.65),
        (XANADU_OUT_DIR / "azure_dream_shutter_and_cot.glb", "AzureDreamShutterAndCot", build_azure_dream_shutter_and_cot, 2.80),
        (OIDONG_OUT_DIR / "longsong_woodblock_press.glb", "LongsongWoodblockPress", build_longsong_woodblock_press, 2.10),
        (OIDONG_OUT_DIR / "longsong_hall_of_hours_clocks.glb", "LongsongHallOfHoursClocks", build_longsong_hall_of_hours_clocks, 3.80),
    ]

    print(f"\n{'Asset Path':<52} | {'Tris':>7} | {'MiB':>6} | {'Bounds X (m)':<17} | {'Bounds Y (m)':<17} | {'Bounds Z (m)':<17}")
    print("-" * 128)
    failures: List[str] = []
    for out_path, scene_name, builder_fn, target_h in manifest:
        spec = builder_fn()
        tris, nbytes, (bmin, bmax) = export_hero_glb(out_path, scene_name, spec, atlases_jpg)
        mib = nbytes / (1024.0 * 1024.0)
        rel = out_path.relative_to(REPO_ROOT).as_posix()
        print(
            f"{rel:<52} | {tris:>7,d} | {mib:>6.3f} | "
            f"[{bmin[0]:+6.2f}, {bmax[0]:+6.2f}] | [{bmin[1]:+6.3f}, {bmax[1]:+6.3f}] | [{bmin[2]:+6.2f}, {bmax[2]:+6.2f}]"
        )
        if mib > 2.50:
            failures.append(f"{rel} size {mib:.3f} MiB exceeds 2.50 MiB limit!")
        if not (8000 <= tris <= 28000):
            failures.append(f"{rel} triangle count {tris} outside [8000, 28000]!")
        if abs(bmin[1]) > 0.03:
            failures.append(f"{rel} floor y_min={bmin[1]:.3f} deviates from y=0.000 m!")
        if abs(bmax[1] - target_h) > 0.04:
            failures.append(f"{rel} height y_max={bmax[1]:.3f} deviates from target {target_h:.2f} m!")

    if failures:
        for f_msg in failures:
            print(f"[FAIL] {f_msg}")
        raise AssertionError("; ".join(failures))

    print("\n[OK] All 8 Xanadu & Oidong Hero Station .glb rigs generated and verified!")


if __name__ == "__main__":
    main()
