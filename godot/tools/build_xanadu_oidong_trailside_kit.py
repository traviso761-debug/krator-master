#!/usr/bin/env python3
"""
Procedural Open-World Trailside Dressing Kit Generator — Wave 4 (Oidong, High Rift & Xanadu)
Outputs a single multi-root binary glTF 2.0 (.glb) <= 3.5 MiB (1.0 unit = 1.00 m, +Y up, y = 0.000 m base):
  godot/data/xanadu/xanadu_oidong_trailside_kit.glb

Contains 10 named root assemblies at local origin [0, 0, 0] with -convcolonly static colliders:
  1. SingingGjar_WindHarpPipes            (1.40 x 0.60 x 2.10 m)
  2. SingingGjar_FellgangVugShrine        (1.20 x 0.90 x 1.30 m)
  3. VeinCamp_CoppersaltTrough            (2.20 x 1.10 x 0.85 m)
  4. Oidong_ZenGraniteTriadAndManiWall    (2.80 x 1.60 x 1.90 m)
  5. Oidong_CourierRelayStele             (1.80 x 0.90 x 2.20 m)
  6. Darling_PaperDryingBoards            (2.40 x 1.50 x 1.75 m)
  7. Longsong_QuietVaultStele             (0.90 x 0.70 x 1.85 m)
  8. Laitwal_VeinRegisterAndMoonglassLamp (1.20 x 0.80 x 2.40 m)
  9. Laitwal_WetDrillAndPotchTable        (2.10 x 1.10 x 1.50 m)
 10. TwinsGodshearth_SplitHornAndSulfurSet(2.35 x 1.60 x 2.30 m: 1.6x1.6x2.3m Shrine + flanking sulfur/wax/hearthseed pallet)

All carved/painted inscriptions use canonical Xanadui Tocharian Sound-Grid calligraphy and
Historians' pecha ruling from lore/tongues-of-krator.html (zero English text or Label3D nodes).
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
OUT_GLB_PATH = REPO_ROOT / "godot" / "data" / "xanadu" / "xanadu_oidong_trailside_kit.glb"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. CANONICAL XANADUI TOCHARIAN SOUND-GRID SCRIPT RASTERIZER
#    (Ported directly from lore/tongues-of-krator.html lines 4056..4235)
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
    ("ṭ", "t", XAN_RET), ("ṭh", "t", XAN_RET + " " + XAN_ASP), ("ḍ", "d", XAN_RET), ("ḍh", "d", XAN_RET + " " + XAN_ASP), ("ṇ", "n", XAN_RET),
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
            for s in range(1, 10):
                t = s / 9.0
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
    for nib_i in range(2):
        ox = bx + nib_i * 0.8 * sc
        oy = by - nib_i * 0.8 * sc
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
        nx, ny, nr = bx + 36.0 * sc, by + 6.0 * sc, max(1.5, 3.0 * sc)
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


def draw_crossed_escapement_glyph(
    draw: ImageDraw.ImageDraw, cx: float, cy: float, r_out: float, color: int = 255, width: int = 3
) -> None:
    """Symbolic Longsong Quiet-Vault 'No Clocks Beyond This Threshold' barred escapement gear."""
    r_gear = r_out * 0.66
    r_hub = r_out * 0.20
    draw.ellipse([cx - r_out, cy - r_out, cx + r_out, cy + r_out], outline=color, width=width + 1)
    draw.ellipse([cx - r_gear, cy - r_gear, cx + r_gear, cy + r_gear], outline=color, width=width)
    draw.ellipse([cx - r_hub, cy - r_hub, cx + r_hub, cy + r_hub], outline=color, width=max(1, width - 1))
    for k in range(12):
        a = k * TAU / 12.0
        draw.line(
            [
                (cx + r_gear * math.cos(a), cy + r_gear * math.sin(a)),
                (cx + (r_gear + r_out * 0.14) * math.cos(a), cy + (r_gear + r_out * 0.14) * math.sin(a)),
            ],
            fill=color,
            width=max(2, width),
        )
    for k in range(4):
        a = k * math.pi * 0.5
        draw.line(
            [(cx + r_hub * math.cos(a), cy + r_hub * math.sin(a)), (cx + r_gear * math.cos(a), cy + r_gear * math.sin(a))],
            fill=color,
            width=max(1, width - 1),
        )
    # Diagonal prohibition bar across the gear
    d = r_out * 0.7071
    draw.line([(cx - d, cy - d), (cx + d, cy + d)], fill=color, width=width + 2)


# ==============================================================================
# 2. SHARED 2x 2048x2048 -> 1024x1024 PBR TEXTURE ATLAS SYNTHESIZER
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


def synthesize_trailside_atlases() -> Tuple[bytes, bytes, bytes, bytes, bytes, bytes]:
    """Synthesize two 2x-supersampled 1024x1024 PBR atlases (~800 KiB total) for all 10 trailside assemblies."""
    S = 960
    print("[PBR] Synthesizing shared 2048->1024 Xanadu/Oidong/Mara trailside PBR atlases ...")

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

    tuff_alb = _safe_rgb("stone.tuff.hewn", "albedo.jpg", 0.52)
    tuff_nrm = _safe_nrm("stone.tuff.hewn", "normal.jpg")
    moss_alb = _safe_rgb("bark.mossy", "albedo.jpg", 0.32)
    slate_alb = _safe_rgb("wall.slate.coursed", "albedo.jpg", 0.24)
    slate_nrm = _safe_nrm("wall.slate.coursed", "normal.jpg")
    basalt_alb = _safe_rgb("stone.basalt.polished", "albedo.jpg", 0.18)
    basalt_nrm = _safe_nrm("stone.basalt.polished", "normal.jpg")
    opal_alb = _safe_rgb("stone.ammolite.opalshell", "albedo.jpg", 0.55)
    druze_alb = _safe_rgb("stone.geode.druze", "albedo.jpg", 0.50)
    druze_nrm = _safe_nrm("stone.geode.druze", "normal.jpg")
    sulph_alb = _safe_rgb("bark.sulphur.porous", "albedo.jpg", 0.72)
    sulph_nrm = _safe_nrm("bark.sulphur.porous", "normal.jpg")
    paktong_alb = _safe_rgb("metal.paktong.brushed", "albedo.jpg", 0.70)
    paktong_nrm = _safe_nrm("metal.paktong.brushed", "normal.jpg")
    steel_alb = _safe_rgb("metal.steel.hammered", "albedo.jpg", 0.42)
    steel_nrm = _safe_nrm("metal.steel.hammered", "normal.jpg")
    kashi_alb = _safe_rgb("tile.kashi.teal_relief", "albedo.jpg", 0.35)
    kashi_nrm = _safe_nrm("tile.kashi.teal_relief", "normal.jpg")

    planks_alb = _safe_rgb("wood.weathered_brown_planks", "albedo.jpg", 0.38)
    planks_nrm = _safe_nrm("wood.weathered_brown_planks", "normal.jpg")
    bamboo_alb = _safe_rgb("wood.bamboo001c", "albedo.jpg", 0.58)
    bamboo_nrm = _safe_nrm("wood.bamboo001c", "normal.jpg")
    straw_alb = _safe_rgb("straw.plaited", "albedo.jpg", 0.64)
    straw_nrm = _safe_nrm("straw.plaited", "normal.jpg")
    ivory_alb = _safe_rgb("bone.ivory", "albedo.jpg", 0.82)
    horn_alb = _safe_rgb("bone.horn", "albedo.jpg", 0.28)
    horn_nrm = _safe_nrm("bone.horn", "normal.jpg")
    wax_alb = _safe_rgb("wax.candle", "albedo.jpg", 0.78)
    wax_nrm = _safe_nrm("wax.candle", "normal.jpg")

    fbm1 = _periodic_fbm(S, [2, 4, 8, 16], [0.45, 0.28, 0.16, 0.10], seed=401)
    fbm2 = _periodic_fbm(S, [3, 6, 12, 24], [0.42, 0.30, 0.18, 0.10], seed=409)
    fbm_fine = _periodic_fbm(S, [8, 16, 32, 48], [0.38, 0.28, 0.20, 0.14], seed=421)

    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S

    # ==========================================================================
    # ATLAS 0: MINERALS, STONES, METALS, ENAMEL PLAQUES, COPPERSALT & SULFUR
    # ==========================================================================
    a0_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    a0_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    a0_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # --- A0 Q0 (0,0): [0..0.48] mossy_granite, [0.52..1.00] mani_slate_script ---
    g_lum = tuff_alb.mean(axis=-1)
    moss_m = np.clip((fbm1 - 0.54) * 3.8 + 0.25 * (1.0 - yy * 2.0), 0.0, 1.0)
    gr_stone = np.stack([0.50 + 0.18 * (g_lum - 0.5), 0.49 + 0.17 * (g_lum - 0.5), 0.46 + 0.16 * (g_lum - 0.5)], axis=-1)
    moss_col = 0.55 * moss_alb + 0.45 * np.stack([0.18 + 0.12 * fbm2, 0.36 + 0.18 * fbm1, 0.12 + 0.08 * fbm2], axis=-1)
    q0_alb = gr_stone * (1.0 - 0.78 * moss_m[..., None]) + moss_col * (0.78 * moss_m[..., None])
    q0_rgh = np.clip(0.66 + 0.18 * fbm2 + 0.10 * moss_m, 0.48, 0.92)
    q0_met = np.full((S, S), 0.02, dtype=np.float32)
    q0_ao = np.clip(0.92 - 0.18 * fbm_fine, 0.62, 1.0)
    q0_h = 0.24 * fbm1 + 0.18 * moss_m

    r_ms = int(0.52 * S)
    sh_ms = S - r_ms
    sl_lum = slate_alb[r_ms:].mean(axis=-1)
    sl_base = np.stack([0.16 + 0.10 * sl_lum, 0.18 + 0.10 * sl_lum, 0.21 + 0.11 * sl_lum], axis=-1)
    # Carve 3 horizontal bands of canonical Xanadui Tocharian sound-grid mani-mantra syllables + 8-spoked wheels
    ms_img = Image.new("L", (S, sh_ms), 0)
    mdraw = ImageDraw.Draw(ms_img)
    for row_i in range(3):
        ry0 = int(row_i * (sh_ms / 3.0) + 12)
        ry1 = int((row_i + 1) * (sh_ms / 3.0) - 12)
        mdraw.rectangle([16, ry0, S - 16, ry1], outline=185, width=3)
        cy_r = 0.5 * (ry0 + ry1)
        draw_eight_spoked_wheel(mdraw, 56.0, cy_r, 26.0, color=235, width=3)
        draw_eight_spoked_wheel(mdraw, S - 56.0, cy_r, 26.0, color=235, width=3)
        for col_i in range(10):
            bx = 104.0 + col_i * ((S - 210.0) / 10.0)
            ck = XAN_CONS[(row_i * 7 + col_i * 3) % len(XAN_CONS)][0]
            vw = ["ā", "i", "o", "e", "u", "a"][(row_i + col_i) % 6]
            draw_xanadui_aksara(mdraw, bx, ry0 + 14.0, (ry1 - ry0) - 22.0, ck, vw, nasal=(col_i % 4 == 0), color=245, width=3)
    ms_etch = np.asarray(ms_img.filter(ImageFilter.GaussianBlur(radius=0.5)), dtype=np.float32) / 255.0
    chalk = np.array([0.78, 0.75, 0.68], dtype=np.float32)
    q0_alb[r_ms:] = sl_base * (1.0 - 0.78 * ms_etch[..., None]) + chalk * (0.78 * ms_etch[..., None])
    q0_rgh[r_ms:] = 0.42 + 0.34 * ms_etch
    q0_ao[r_ms:] = 0.94 - 0.36 * ms_etch
    q0_h[r_ms:] = 0.12 * sl_lum - 0.55 * ms_etch
    q0_nrm = _blend_normals(_height_to_normal(q0_h, strength=2.6), tuff_nrm, 0.40)
    q0_nrm[r_ms:] = _blend_normals(_height_to_normal(q0_h[r_ms:], strength=2.8), slate_nrm[r_ms:], 0.42)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 0, np.clip(q0_alb, 0, 1), np.stack([q0_ao, q0_rgh, q0_met], -1), q0_nrm)

    # --- A0 Q1 (1,0): [0..0.48] basalt_dark, [0.52..0.76] raked_gravel_sand, [0.80..1.00] potch_opal_bed ---
    bs_lum = basalt_alb.mean(axis=-1)
    q1_alb = np.stack([0.13 + 0.09 * bs_lum, 0.13 + 0.09 * bs_lum, 0.15 + 0.10 * bs_lum], axis=-1) * (0.88 + 0.24 * fbm1[..., None])
    q1_rgh = np.clip(0.56 + 0.22 * fbm2, 0.38, 0.86)
    q1_met = np.full((S, S), 0.04, dtype=np.float32)
    q1_ao = np.clip(0.92 - 0.22 * fbm_fine, 0.58, 1.0)
    q1_h = 0.28 * fbm1

    r_rg0, r_rg1 = int(0.52 * S), int(0.76 * S)
    rake_wave = 0.5 + 0.5 * np.sin(TAU * yy[r_rg0:r_rg1] * 44.0 + 0.35 * np.sin(TAU * xx * 3.0))
    grit = fbm_fine[r_rg0:r_rg1]
    rv = 0.72 + 0.12 * rake_wave + 0.08 * (grit - 0.5)
    q1_alb[r_rg0:r_rg1] = np.stack([rv * 1.01, rv * 0.99, rv * 0.95], axis=-1)
    q1_rgh[r_rg0:r_rg1] = 0.82 + 0.10 * (1.0 - rake_wave)
    q1_met[r_rg0:r_rg1] = 0.01
    q1_ao[r_rg0:r_rg1] = 0.76 + 0.22 * rake_wave
    q1_h[r_rg0:r_rg1] = 0.42 * rake_wave + 0.12 * grit

    r_op = int(0.80 * S)
    op_fire = opal_alb[r_op:]
    flash = np.clip((fbm_fine[r_op:] - 0.62) * 4.2, 0.0, 1.0)
    potch_base = np.stack([0.18 + 0.12 * fbm2[r_op:], 0.20 + 0.12 * fbm2[r_op:], 0.23 + 0.13 * fbm2[r_op:]], axis=-1)
    fire_col = np.stack([0.22 + 0.75 * op_fire[..., 0], 0.68 + 0.32 * op_fire[..., 1], 0.82 + 0.18 * fbm1[r_op:]], axis=-1)
    q1_alb[r_op:] = potch_base * (1.0 - 0.85 * flash[..., None]) + fire_col * (0.85 * flash[..., None])
    q1_rgh[r_op:] = 0.36 * (1.0 - flash) + 0.08 * flash
    q1_met[r_op:] = 0.06 + 0.38 * flash
    q1_ao[r_op:] = 0.88 + 0.10 * flash
    q1_h[r_op:] = 0.22 * fbm2[r_op:] + 0.30 * flash
    q1_nrm = _blend_normals(_height_to_normal(q1_h, strength=2.6), basalt_nrm, 0.42)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 0, np.clip(q1_alb, 0, 1), np.stack([q1_ao, q1_rgh, q1_met], -1), q1_nrm)

    # --- A0 Q2 (0,1): [0..0.46] brushed_brass, [0.50..0.74] wrought_iron, [0.78..1.00] lead_quiet_script ---
    pk_lum = paktong_alb.mean(axis=-1)
    lathe = 0.88 + 0.12 * np.sin(TAU * yy * 40.0 + 1.4 * fbm2)
    q2_alb = np.stack([0.85 * lathe, 0.66 * lathe, 0.27 * lathe], axis=-1) * (0.88 + 0.22 * pk_lum[..., None])
    q2_rgh = np.clip(0.22 + 0.14 * (1.0 - pk_lum), 0.15, 0.42)
    q2_met = np.full((S, S), 0.95, dtype=np.float32)
    q2_ao = np.full((S, S), 0.96, dtype=np.float32)
    q2_h = 0.10 * fbm2

    r_wi0, r_wi1 = int(0.50 * S), int(0.74 * S)
    st_lum = steel_alb[r_wi0:r_wi1].mean(axis=-1)
    iv = 0.19 + 0.12 * (st_lum - 0.4) + 0.05 * fbm1[r_wi0:r_wi1]
    q2_alb[r_wi0:r_wi1] = np.stack([iv * 0.98, iv * 0.99, iv * 1.04], axis=-1)
    q2_rgh[r_wi0:r_wi1] = np.clip(0.42 + 0.18 * fbm2[r_wi0:r_wi1], 0.28, 0.66)
    q2_met[r_wi0:r_wi1] = 0.88
    q2_ao[r_wi0:r_wi1] = 0.92
    q2_h[r_wi0:r_wi1] = 0.20 * fbm1[r_wi0:r_wi1]

    r_lq = int(0.78 * S)
    sh_lq = S - r_lq
    lv = 0.27 + 0.08 * fbm1[r_lq:]
    lead_base = np.stack([lv * 0.95, lv * 0.98, lv * 1.06], axis=-1)
    lq_img = Image.new("L", (S, sh_lq), 0)
    ldraw = ImageDraw.Draw(lq_img)
    ldraw.rectangle([18, 14, S - 18, sh_lq - 14], outline=210, width=4)
    # Rivet dots around perimeter + barred escapement gear + Xanadui Quiet-Vault warning glyph columns
    for rx_p in range(36, S - 30, 64):
        ldraw.ellipse([rx_p - 4, 22, rx_p + 4, 30], fill=180)
        ldraw.ellipse([rx_p - 4, sh_lq - 30, rx_p + 4, sh_lq - 22], fill=180)
    draw_crossed_escapement_glyph(ldraw, 96.0, 0.5 * sh_lq, 58.0, color=245, width=4)
    draw_crossed_escapement_glyph(ldraw, S - 96.0, 0.5 * sh_lq, 58.0, color=245, width=4)
    for k_i in range(8):
        bx = 185.0 + k_i * ((S - 370.0) / 8.0)
        draw_xanadui_aksara(ldraw, bx, 32.0, 72.0, XAN_CONS[(k_i * 5 + 2) % len(XAN_CONS)][0], "ā" if k_i % 2 == 0 else "o", color=245, width=3)
        draw_xanadui_aksara(ldraw, bx, 114.0, 68.0, XAN_CONS[(k_i * 3 + 9) % len(XAN_CONS)][0], "i" if k_i % 3 == 0 else None, nasal=(k_i % 2 == 1), color=235, width=3)
    lq_etch = np.asarray(lq_img.filter(ImageFilter.GaussianBlur(radius=0.4)), dtype=np.float32) / 255.0
    silv_inlay = np.array([0.84, 0.82, 0.76], dtype=np.float32)
    q2_alb[r_lq:] = lead_base * (1.0 - 0.80 * lq_etch[..., None]) + silv_inlay * (0.80 * lq_etch[..., None])
    q2_rgh[r_lq:] = 0.62 * (1.0 - lq_etch) + 0.24 * lq_etch
    q2_met[r_lq:] = 0.74 + 0.20 * lq_etch
    q2_ao[r_lq:] = 0.94 - 0.30 * lq_etch
    q2_h[r_lq:] = 0.12 * fbm2[r_lq:] - 0.45 * lq_etch
    q2_nrm = _blend_normals(_height_to_normal(q2_h, strength=2.4), paktong_nrm, 0.35)
    q2_nrm[r_wi0:r_wi1] = _blend_normals(_height_to_normal(q2_h[r_wi0:r_wi1], strength=2.4), steel_nrm[r_wi0:r_wi1], 0.45)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 1, np.clip(q2_alb, 0, 1), np.stack([q2_ao, q2_rgh, q2_met], -1), q2_nrm)

    # --- A0 Q3 (1,1): [0..0.34] enamel_vein_plaque, [0.38..0.68] coppersalt_crust, [0.72..1.00] godshearth_sulfur ---
    q3_alb = np.zeros((S, S, 3), dtype=np.float32)
    q3_rgh = np.full((S, S), 0.35, dtype=np.float32)
    q3_met = np.full((S, S), 0.12, dtype=np.float32)
    q3_ao = np.full((S, S), 0.94, dtype=np.float32)
    q3_h = np.zeros((S, S), dtype=np.float32)

    r_ep = int(0.34 * S)
    # Order cobalt-blue vitreous enamel with corner rust chips + white Xanadui vein-register inscription
    en_blue = np.stack([0.07 + 0.05 * fbm1[:r_ep], 0.20 + 0.08 * fbm1[:r_ep], 0.54 + 0.12 * fbm2[:r_ep]], axis=-1)
    edge_d = np.minimum(np.minimum(xx, 1.0 - xx), np.minimum(yy[:r_ep] / 0.34, 1.0 - yy[:r_ep] / 0.34))
    chip_m = np.clip((0.065 - edge_d) * 24.0 + 0.55 * (fbm_fine[:r_ep] - 0.55), 0.0, 1.0)
    rust_col = np.array([0.34, 0.16, 0.09], dtype=np.float32)
    ep_img = Image.new("L", (S, r_ep), 0)
    edraw = ImageDraw.Draw(ep_img)
    edraw.rectangle([22, 18, S - 22, r_ep - 18], outline=245, width=5)
    edraw.line([(22, int(0.42 * r_ep)), (S - 22, int(0.42 * r_ep))], fill=235, width=3)
    draw_eight_spoked_wheel(edraw, 78.0, int(0.22 * r_ep), 36.0, color=250, width=3)
    for k_i in range(9):
        bx = 148.0 + k_i * ((S - 190.0) / 9.0)
        draw_xanadui_aksara(edraw, bx, 28.0, 82.0, XAN_CONS[(k_i * 4 + 1) % len(XAN_CONS)][0], "o" if k_i % 2 else "ā", color=250, width=4)
        draw_xanadui_aksara(edraw, bx - 12.0, int(0.48 * r_ep), 92.0, XAN_CONS[(k_i * 6 + 3) % len(XAN_CONS)][0], "i" if k_i % 3 == 0 else "u", nasal=(k_i % 3 == 1), color=245, width=4)
    ep_wht = np.asarray(ep_img.filter(ImageFilter.GaussianBlur(radius=0.4)), dtype=np.float32) / 255.0
    en_surf = en_blue * (1.0 - 0.90 * ep_wht[..., None]) + np.array([0.94, 0.95, 0.97], np.float32) * (0.90 * ep_wht[..., None])
    q3_alb[:r_ep] = en_surf * (1.0 - chip_m[..., None]) + rust_col * chip_m[..., None]
    q3_rgh[:r_ep] = 0.14 * (1.0 - chip_m) + 0.78 * chip_m
    q3_met[:r_ep] = 0.08 * (1.0 - chip_m) + 0.45 * chip_m
    q3_ao[:r_ep] = 0.96 - 0.30 * chip_m
    q3_h[:r_ep] = 0.08 * ep_wht - 0.40 * chip_m

    r_cs0, r_cs1 = int(0.38 * S), int(0.68 * S)
    dr_lum = druze_alb[r_cs0:r_cs1].mean(axis=-1)
    xtal = np.clip(0.35 + 0.65 * fbm_fine[r_cs0:r_cs1], 0.0, 1.0)
    q3_alb[r_cs0:r_cs1] = np.stack([
        0.04 + 0.18 * xtal * dr_lum,
        0.42 + 0.38 * xtal,
        0.84 + 0.16 * dr_lum,
    ], axis=-1)
    q3_rgh[r_cs0:r_cs1] = np.clip(0.14 + 0.24 * (1.0 - xtal), 0.10, 0.42)
    q3_met[r_cs0:r_cs1] = 0.14
    q3_ao[r_cs0:r_cs1] = 0.76 + 0.24 * xtal
    q3_h[r_cs0:r_cs1] = 0.55 * xtal + 0.25 * dr_lum

    r_sf = int(0.72 * S)
    sf_lum = sulph_alb[r_sf:].mean(axis=-1)
    sf_xt = 0.5 * sf_lum + 0.5 * fbm_fine[r_sf:]
    q3_alb[r_sf:] = np.stack([
        0.86 + 0.13 * sf_xt,
        0.74 + 0.20 * sf_xt,
        0.10 + 0.16 * fbm2[r_sf:],
    ], axis=-1)
    q3_rgh[r_sf:] = np.clip(0.28 + 0.26 * (1.0 - sf_xt), 0.20, 0.58)
    q3_met[r_sf:] = 0.06
    q3_ao[r_sf:] = 0.80 + 0.18 * sf_xt
    q3_h[r_sf:] = 0.42 * sf_xt
    q3_nrm = _blend_normals(_height_to_normal(q3_h, strength=2.6), kashi_nrm, 0.30)
    q3_nrm[r_cs0:r_cs1] = _blend_normals(_height_to_normal(q3_h[r_cs0:r_cs1], strength=3.0), druze_nrm[r_cs0:r_cs1], 0.55)
    q3_nrm[r_sf:] = _blend_normals(_height_to_normal(q3_h[r_sf:], strength=2.6), sulph_nrm[r_sf:], 0.45)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 1, np.clip(q3_alb, 0, 1), np.stack([q3_ao, q3_rgh, q3_met], -1), q3_nrm)

    # ==========================================================================
    # ATLAS 1: HIGHLAND TIMBER, BAMBOO, WICKER, BONE/HORN, WAX & DAR-LING PECHA
    # ==========================================================================
    a1_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    a1_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    a1_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # --- A1 Q0 (0,0): [0..0.52] highland_timber, [0.56..1.00] bamboo_culm ---
    pl_lum = planks_alb.mean(axis=-1)
    plank_seam = np.broadcast_to(np.exp(-((np.minimum((yy * 7.0) % 1.0, 1.0 - ((yy * 7.0) % 1.0)) / 0.03) ** 2)), (S, S))
    b0_alb = np.stack([0.34 + 0.22 * pl_lum, 0.22 + 0.16 * pl_lum, 0.13 + 0.10 * pl_lum], axis=-1) * (1.0 - 0.30 * plank_seam[..., None])
    b0_rgh = np.clip(0.54 + 0.20 * (1.0 - pl_lum), 0.38, 0.82)
    b0_met = np.full((S, S), 0.02, dtype=np.float32)
    b0_ao = np.clip(0.95 - 0.32 * plank_seam, 0.58, 1.0).astype(np.float32).copy()
    b0_h = 0.22 * pl_lum - 0.38 * plank_seam

    r_bm = int(0.56 * S)
    bm_lum = bamboo_alb[r_bm:].mean(axis=-1)
    node_ring = np.broadcast_to(np.exp(-((np.minimum((yy[r_bm:] * 9.0) % 1.0, 1.0 - ((yy[r_bm:] * 9.0) % 1.0)) / 0.04) ** 2)), bm_lum.shape)
    b0_alb[r_bm:] = np.stack([
        0.48 + 0.22 * bm_lum - 0.12 * node_ring,
        0.54 + 0.20 * bm_lum - 0.12 * node_ring,
        0.26 + 0.14 * bm_lum - 0.08 * node_ring,
    ], axis=-1)
    b0_rgh[r_bm:] = np.clip(0.30 + 0.18 * (1.0 - bm_lum) + 0.16 * node_ring, 0.22, 0.58)
    b0_ao[r_bm:] = np.clip(0.94 - 0.24 * node_ring, 0.65, 1.0)
    b0_h[r_bm:] = 0.16 * bm_lum + 0.32 * node_ring
    b0_nrm = _blend_normals(_height_to_normal(b0_h, strength=2.4), planks_nrm, 0.45)
    b0_nrm[r_bm:] = _blend_normals(_height_to_normal(b0_h[r_bm:], strength=2.2), bamboo_nrm[r_bm:], 0.45)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 0, np.clip(b0_alb, 0, 1), np.stack([b0_ao, b0_rgh, b0_met], -1), b0_nrm)

    # --- A1 Q1 (1,0): [0..0.48] wicker_rope, [0.52..0.76] order_blue_lacquer, [0.80..1.00] cinnabar_seal_wax ---
    st_w = straw_alb.mean(axis=-1)
    braid = 0.5 + 0.5 * np.sin(TAU * xx * 36.0) * np.sin(TAU * yy * 28.0)
    b1_alb = np.stack([0.62 + 0.20 * st_w + 0.06 * braid, 0.49 + 0.16 * st_w + 0.05 * braid, 0.27 + 0.12 * st_w], axis=-1)
    b1_rgh = np.clip(0.68 + 0.16 * (1.0 - braid), 0.52, 0.88)
    b1_met = np.full((S, S), 0.02, dtype=np.float32)
    b1_ao = np.clip(0.76 + 0.22 * braid, 0.55, 1.0)
    b1_h = 0.34 * braid + 0.14 * st_w

    r_ob0, r_ob1 = int(0.52 * S), int(0.76 * S)
    ob_g = planks_alb[r_ob0:r_ob1].mean(axis=-1)
    b1_alb[r_ob0:r_ob1] = np.stack([0.08 + 0.06 * ob_g, 0.19 + 0.12 * ob_g, 0.44 + 0.20 * ob_g], axis=-1)
    b1_rgh[r_ob0:r_ob1] = np.clip(0.24 + 0.12 * (1.0 - ob_g), 0.18, 0.42)
    b1_met[r_ob0:r_ob1] = 0.06
    b1_ao[r_ob0:r_ob1] = 0.95
    b1_h[r_ob0:r_ob1] = 0.08 * ob_g

    r_cw = int(0.80 * S)
    wx_g = wax_alb[r_cw:].mean(axis=-1)
    b1_alb[r_cw:] = np.stack([0.68 + 0.18 * wx_g, 0.10 + 0.06 * wx_g, 0.08 + 0.05 * wx_g], axis=-1)
    b1_rgh[r_cw:] = np.clip(0.28 + 0.14 * fbm1[r_cw:], 0.20, 0.46)
    b1_met[r_cw:] = 0.04
    b1_ao[r_cw:] = 0.94
    b1_h[r_cw:] = 0.16 * fbm2[r_cw:]
    b1_nrm = _blend_normals(_height_to_normal(b1_h, strength=2.5), straw_nrm, 0.45)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 0, np.clip(b1_alb, 0, 1), np.stack([b1_ao, b1_rgh, b1_met], -1), b1_nrm)

    # --- A1 Q2 (0,1): [0..0.34] bone_tally, [0.38..0.64] dark_split_horn, [0.68..1.00] hearth_wax ---
    iv_g = ivory_alb.mean(axis=-1)
    notch = np.exp(-((np.minimum((xx * 18.0) % 1.0, 1.0 - ((xx * 18.0) % 1.0)) / 0.05) ** 2)) * (yy < 0.34)
    b2_alb = np.stack([0.84 + 0.10 * (iv_g - 0.5), 0.79 + 0.10 * (iv_g - 0.5), 0.67 + 0.09 * (iv_g - 0.5)], axis=-1) * (1.0 - 0.35 * notch[..., None])
    b2_rgh = np.clip(0.36 + 0.16 * fbm2 + 0.20 * notch, 0.26, 0.68)
    b2_met = np.full((S, S), 0.02, dtype=np.float32)
    b2_ao = np.clip(0.95 - 0.32 * notch, 0.58, 1.0)
    b2_h = 0.12 * iv_g - 0.38 * notch

    r_hn0, r_hn1 = int(0.38 * S), int(0.64 * S)
    hn_g = horn_alb[r_hn0:r_hn1].mean(axis=-1)
    ridge = 0.5 + 0.5 * np.sin(TAU * yy[r_hn0:r_hn1] * 38.0 + 0.6 * fbm1[r_hn0:r_hn1])
    b2_alb[r_hn0:r_hn1] = np.stack([0.20 + 0.14 * hn_g + 0.05 * ridge, 0.16 + 0.11 * hn_g + 0.04 * ridge, 0.12 + 0.08 * hn_g], axis=-1)
    b2_rgh[r_hn0:r_hn1] = np.clip(0.34 + 0.18 * (1.0 - ridge), 0.24, 0.56)
    b2_ao[r_hn0:r_hn1] = 0.84 + 0.14 * ridge
    b2_h[r_hn0:r_hn1] = 0.28 * ridge

    r_hw = int(0.68 * S)
    hw_g = wax_alb[r_hw:].mean(axis=-1)
    b2_alb[r_hw:] = np.stack([0.88 + 0.10 * (hw_g - 0.5), 0.72 + 0.14 * (hw_g - 0.5), 0.34 + 0.12 * fbm1[r_hw:]], axis=-1)
    b2_rgh[r_hw:] = np.clip(0.30 + 0.12 * fbm2[r_hw:], 0.22, 0.48)
    b2_ao[r_hw:] = 0.94
    b2_h[r_hw:] = 0.16 * fbm1[r_hw:]
    b2_nrm = _blend_normals(_height_to_normal(b2_h, strength=2.3), horn_nrm, 0.38)
    b2_nrm[r_hw:] = _blend_normals(_height_to_normal(b2_h[r_hw:], strength=2.0), wax_nrm[r_hw:], 0.40)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 1, np.clip(b2_alb, 0, 1), np.stack([b2_ao, b2_rgh, b2_met], -1), b2_nrm)

    # --- A1 Q3 (1,1): [0..0.52] darling_pecha_wet, [0.56..0.78] mist_frill_silk, [0.82..1.00] pulp_slurry ---
    b3_alb = np.stack([0.93 + 0.05 * (fbm_fine - 0.5), 0.91 + 0.05 * (fbm_fine - 0.5), 0.85 + 0.05 * (fbm1 - 0.5)], axis=-1)
    b3_rgh = np.full((S, S), 0.64, dtype=np.float32)
    b3_met = np.zeros((S, S), dtype=np.float32)
    b3_ao = np.full((S, S), 0.96, dtype=np.float32)
    b3_h = 0.12 * fbm_fine

    r_pp = int(0.52 * S)
    pp_img = Image.new("L", (S, r_pp), 0)
    pdraw = ImageDraw.Draw(pp_img)
    for f_i in range(2):
        fy0 = int(f_i * (r_pp / 2.0) + 14)
        fy1 = int((f_i + 1) * (r_pp / 2.0) - 14)
        pdraw.rectangle([20, fy0, S - 20, fy1], outline=120, width=3)
        for ln in range(4):
            ly = int(fy0 + 26 + ln * ((fy1 - fy0 - 44) / 3.5))
            pdraw.line([(44, ly), (S - 44, ly)], fill=85, width=2)
    pp_m = np.asarray(pp_img.filter(ImageFilter.GaussianBlur(radius=0.5)), dtype=np.float32) / 255.0
    b3_alb[:r_pp] = b3_alb[:r_pp] * (1.0 - 0.28 * pp_m[..., None]) + np.array([0.56, 0.52, 0.44], np.float32) * (0.28 * pp_m[..., None])
    b3_rgh[:r_pp] = 0.48 + 0.18 * fbm2[:r_pp]
    b3_h[:r_pp] -= 0.16 * pp_m

    r_mf0, r_mf1 = int(0.56 * S), int(0.78 * S)
    stripe = 0.5 + 0.5 * np.sin(TAU * yy[r_mf0:r_mf1] * 14.0)
    cyan_s = np.stack([0.24 + 0.14 * fbm1[r_mf0:r_mf1], 0.72 + 0.16 * fbm2[r_mf0:r_mf1], 0.84 + 0.12 * fbm1[r_mf0:r_mf1]], axis=-1)
    saff_s = np.stack([0.90 + 0.08 * fbm1[r_mf0:r_mf1], 0.64 + 0.14 * fbm2[r_mf0:r_mf1], 0.18 + 0.08 * fbm1[r_mf0:r_mf1]], axis=-1)
    b3_alb[r_mf0:r_mf1] = cyan_s * stripe[..., None] + saff_s * (1.0 - stripe[..., None])
    b3_rgh[r_mf0:r_mf1] = 0.42
    b3_ao[r_mf0:r_mf1] = 0.92
    b3_h[r_mf0:r_mf1] = 0.14 * np.sin(TAU * xx * 40.0)

    r_ps = int(0.82 * S)
    swirl = 0.5 + 0.5 * np.sin(TAU * (xx * 4.0 + 0.4 * fbm1[r_ps:]))
    b3_alb[r_ps:] = np.stack([0.88 + 0.08 * swirl, 0.87 + 0.08 * swirl, 0.81 + 0.08 * swirl], axis=-1)
    b3_rgh[r_ps:] = 0.16 + 0.14 * (1.0 - swirl)
    b3_h[r_ps:] = 0.22 * swirl
    b3_nrm = _height_to_normal(b3_h, strength=2.2)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 1, np.clip(b3_alb, 0, 1), np.stack([b3_ao, b3_rgh, b3_met], -1), b3_nrm)

    def _encode_jpg(arr: np.ndarray, quality: int = 84, subsampling: int = 1, out_res: int = 1024) -> bytes:
        im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
        if out_res != im.width:
            im = im.resize((out_res, out_res), Image.Resampling.LANCZOS)
        buf = io.BytesIO()
        im.save(buf, format="JPEG", quality=quality, optimize=True, subsampling=subsampling)
        return buf.getvalue()

    b0_alb_j = _encode_jpg(a0_alb, quality=85, subsampling=1, out_res=1024)
    b0_orm_j = _encode_jpg(a0_orm, quality=80, subsampling=2, out_res=1024)
    b0_nrm_j = _encode_jpg(a0_nrm, quality=85, subsampling=1, out_res=1024)
    b1_alb_j = _encode_jpg(a1_alb, quality=85, subsampling=1, out_res=1024)
    b1_orm_j = _encode_jpg(a1_orm, quality=80, subsampling=2, out_res=1024)
    b1_nrm_j = _encode_jpg(a1_nrm, quality=85, subsampling=1, out_res=1024)
    kb = (len(b0_alb_j) + len(b0_orm_j) + len(b0_nrm_j) + len(b1_alb_j) + len(b1_orm_j) + len(b1_nrm_j)) / 1024.0
    print(f"[PBR] Shared 1024x1024 2-atlas payload: {kb:.1f} KiB ({kb / 1024.0:.3f} MiB)")
    return b0_alb_j, b0_orm_j, b0_nrm_j, b1_alb_j, b1_orm_j, b1_nrm_j


# ==============================================================================
# 3. PARAMETRIC GEOMETRY KERNEL & MULTI-ROOT GLB PACKER
# ==============================================================================

UV_REGION_SPEC: Dict[str, Tuple[int, int, int, float, float]] = {
    "mossy_granite": (0, 0, 0, 0.00, 0.48),
    "mani_slate_script": (0, 0, 0, 0.52, 1.00),
    "basalt_dark": (0, 1, 0, 0.00, 0.48),
    "raked_gravel_sand": (0, 1, 0, 0.52, 0.76),
    "potch_opal_bed": (0, 1, 0, 0.80, 1.00),
    "brushed_brass": (0, 0, 1, 0.00, 0.46),
    "wrought_iron": (0, 0, 1, 0.50, 0.74),
    "lead_quiet_script": (0, 0, 1, 0.78, 1.00),
    "enamel_vein_plaque": (0, 1, 1, 0.00, 0.34),
    "coppersalt_crust": (0, 1, 1, 0.38, 0.68),
    "godshearth_sulfur": (0, 1, 1, 0.72, 1.00),
    "highland_timber": (1, 0, 0, 0.00, 0.52),
    "bamboo_culm": (1, 0, 0, 0.56, 1.00),
    "wicker_rope": (1, 1, 0, 0.00, 0.48),
    "order_blue_lacquer": (1, 1, 0, 0.52, 0.76),
    "cinnabar_seal_wax": (1, 1, 0, 0.80, 1.00),
    "bone_tally": (1, 0, 1, 0.00, 0.34),
    "dark_split_horn": (1, 0, 1, 0.38, 0.64),
    "hearth_wax": (1, 0, 1, 0.68, 1.00),
    "darling_pecha_wet": (1, 1, 1, 0.00, 0.52),
    "mist_frill_silk": (1, 1, 1, 0.56, 0.78),
    "pulp_slurry": (1, 1, 1, 0.82, 1.00),
    # Dielectric / translucent / emissive materials:
    "chalcedony_band": (-1, 0, 0, 0.0, 1.0),
    "amethyst_crystal": (-1, 0, 0, 0.0, 1.0),
    "moonglass_irid": (-1, 0, 0, 0.0, 1.0),
    "tarn_water": (-1, 0, 0, 0.0, 1.0),
    "vitriol_liquor": (-1, 0, 0, 0.0, 1.0),
    "flame_amber": (-1, 0, 0, 0.0, 1.0),
    "lamp_cobalt": (-1, 0, 0, 0.0, 1.0),
    "lamp_emerald": (-1, 0, 0, 0.0, 1.0),
    "lamp_cinnabar": (-1, 0, 0, 0.0, 1.0),
    "lamp_pearl": (-1, 0, 0, 0.0, 1.0),
}

REGION_TO_MAT: Dict[str, str] = {
    k: (
        "mat_atlas_minerals" if v[0] == 0
        else ("mat_atlas_organics" if v[0] == 1 else f"mat_{k}")
    )
    for k, v in UV_REGION_SPEC.items()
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
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-8)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-8)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


class MultiMatMeshBuilder:
    """Accumulates right-handed CCW triangles with Lengyel tangents grouped by glTF material."""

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
        n_seg: int = 24,
        axis: str = "y",
        u_panels: int = 2,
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
        n_seg: int = 20,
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
        n_seg: int = 20,
        n_rings: int = 10,
        scale_xyz: Tuple[float, float, float] = (1.0, 1.0, 1.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        phis = np.linspace(-0.5 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        sx, sy, sz = scale_xyz
        verts: List[Tuple[float, float, float]] = []
        nrms: List[Tuple[float, float, float]] = []
        uvs: List[Tuple[float, float]] = []
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            v = ip / n_rings
            for it, th in enumerate(thetas):
                ct, st = math.cos(float(th)), math.sin(float(th))
                ux, uy, uz = cp * st, sp, cp * ct
                verts.append((radius * sx * ux, radius * sy * uy, radius * sz * uz))
                nrms.append((ux / max(sx, 1e-4), uy / max(sy, 1e-4), uz / max(sz, 1e-4)))
                uvs.append((it / n_seg, v))
        tris: List[int] = []
        stride = n_seg + 1
        for ip in range(n_rings):
            for it in range(n_seg):
                a = ip * stride + it
                b = a + 1
                c = a + stride + 1
                d = a + stride
                tris.extend([a, b, c, a, c, d])
        self.add_raw(
            region,
            np.asarray(verts, np.float32),
            np.asarray(nrms, np.float32),
            np.asarray(uvs, np.float32),
            np.asarray(tris, np.uint32),
            rot=rot,
            offset=center,
        )

    def add_rock_boulder(
        self,
        region: str,
        radii: Tuple[float, float, float],
        base_y: float,
        cx: float = 0.0,
        cz: float = 0.0,
        seed: int = 1,
        n_seg: int = 14,
        n_rings: int = 9,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        """Faceted natural stone boulder / standing-stone monolith sitting cleanly on base_y."""
        rng = np.random.default_rng(seed)
        phis = np.linspace(-0.46 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        rx, ry, rz = radii
        # Periodic angular perturbation
        k1 = rng.uniform(0.0, TAU, 3)
        verts = np.zeros(((n_rings + 1) * (n_seg + 1), 3), dtype=np.float32)
        uvs = np.zeros(((n_rings + 1) * (n_seg + 1), 2), dtype=np.float32)
        idx_v = 0
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            for it, th in enumerate(thetas):
                th_w = 0.0 if it == n_seg else float(th)
                ct, st = math.cos(th_w), math.sin(th_w)
                wob = (
                    1.0
                    + 0.11 * math.cos(2.0 * th_w + float(k1[0])) * cp
                    + 0.08 * math.sin(3.0 * th_w - 2.0 * float(ph) + float(k1[1]))
                    + 0.05 * math.cos(5.0 * th_w + 3.0 * float(ph) + float(k1[2]))
                )
                px = rx * wob * cp * st
                py = ry * (0.5 + 0.5 * (sp + 0.992) / 1.992 * 2.0 - 0.0)
                # Map sp from [-sin(0.46pi), 1] -> [0, 2*ry]
                t_h = (sp - math.sin(-0.46 * math.pi)) / (1.0 - math.sin(-0.46 * math.pi))
                taper = 1.0 - 0.22 * (t_h ** 1.6)
                px *= taper
                pz = rz * wob * cp * ct * taper
                py = 2.0 * ry * t_h
                if ip == 0:
                    py = 0.0
                verts[idx_v] = (px, py, pz)
                uvs[idx_v] = (it / n_seg, ip / n_rings)
                idx_v += 1
        if rot is not None:
            verts = verts @ rot.T
            verts[:, 1] -= float(verts[:, 1].min())
        verts += np.array([cx, base_y, cz], dtype=np.float32)

        # Flat-shaded faceted rock quads
        stride = n_seg + 1
        f_pos: List[np.ndarray] = []
        f_nrm: List[np.ndarray] = []
        f_uv: List[np.ndarray] = []
        f_idx: List[int] = []
        vc = 0
        for ip in range(n_rings):
            for it in range(n_seg):
                i0 = ip * stride + it
                i1 = i0 + 1
                i2 = i0 + stride + 1
                i3 = i0 + stride
                va, vb, vc_p, vd = verts[i0], verts[i1], verts[i2], verts[i3]
                fn = np.cross(vb - va, vd - va)
                if np.linalg.norm(fn) < 1e-8:
                    fn = np.cross(vc_p - vb, vd - vb)
                if np.linalg.norm(fn) < 1e-8:
                    continue
                fn /= np.linalg.norm(fn)
                # Ensure outward wrt boulder center
                mid = 0.25 * (va + vb + vc_p + vd) - np.array([cx, base_y + 0.7 * ry, cz], np.float32)
                if float(np.dot(fn, mid)) < 0.0:
                    fn = -fn
                f_pos.extend([va, vb, vc_p, vd])
                f_nrm.extend([fn, fn, fn, fn])
                f_uv.extend([uvs[i0], uvs[i1], uvs[i2], uvs[i3]])
                f_idx.extend([vc, vc + 1, vc + 2, vc, vc + 2, vc + 3])
                vc += 4
        # Bottom cap
        bc = np.array([cx, base_y, cz], dtype=np.float32)
        for it in range(n_seg):
            va, vb = verts[it + 1], verts[it]
            fn = np.array([0.0, -1.0, 0.0], dtype=np.float32)
            f_pos.extend([bc, va, vb])
            f_nrm.extend([fn, fn, fn])
            f_uv.extend([(0.5, 0.5), (1.0, 0.0), (0.0, 0.0)])
            f_idx.extend([vc, vc + 1, vc + 2])
            vc += 3
        self.add_raw(
            region,
            np.asarray(f_pos, np.float32),
            np.asarray(f_nrm, np.float32),
            np.asarray(f_uv, np.float32),
            np.asarray(f_idx, np.uint32),
        )

    def add_crystal_prism(
        self,
        region: str,
        p_base: Tuple[float, float, float],
        axis_dir: Tuple[float, float, float],
        radius: float,
        length: float,
        n_sides: int = 6,
    ) -> None:
        """Faceted hexagonal quartz/amethyst/coppersalt crystal prism with pyramidal termination."""
        d = np.asarray(axis_dir, dtype=np.float32)
        rot = _basis_from_dir(d)
        h_shaft = 0.72 * length
        self.add_lathe(
            region,
            [(0.0, 0.0), (radius, 0.0), (radius * 0.94, h_shaft), (0.0, length)],
            n_seg=n_sides,
            axis="y",
            u_panels=1,
            smooth_radial=False,
            rot=rot,
            offset=p_base,
        )

    def add_annulus(
        self,
        region: str,
        r_in: float,
        r_out: float,
        a0: float,
        a1: float,
        n_seg: int = 24,
        axis: str = "y",
        u_panels: int = 2,
        smooth: bool = True,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        prof = [(r_in, a0), (r_out, a0), (r_out, a1), (r_in, a1), (r_in, a0)]
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, u_panels=u_panels, smooth_radial=smooth, rot=rot, offset=offset)

    def add_torus(
        self,
        region: str,
        r_major: float,
        r_minor: float,
        n_maj: int = 24,
        n_min: int = 10,
        axis: str = "y",
        arc0: float = 0.0,
        arc1: float = TAU,
        u_panels: int = 2,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(
            region, prof, n_seg=n_maj, axis=axis, u_panels=u_panels,
            smooth_radial=True, smooth_profile=True, theta0=arc0, theta1=arc1, rot=rot, offset=offset,
        )

    def add_tube_between(
        self,
        region: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 12,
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
            cap_bot=caps, cap_top=caps, rot=_basis_from_dir(d),
        )

    def add_polyline_tube(
        self,
        region: str,
        pts: List[Tuple[float, float, float]],
        radius: float,
        n_seg: int = 10,
    ) -> None:
        for i in range(len(pts) - 1):
            self.add_tube_between(region, pts[i], pts[i + 1], r0=radius, r1=radius, n_seg=n_seg, caps=(i == 0 or i == len(pts) - 2))

    def add_box(
        self,
        region: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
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


def build_convex_box_collider(
    size: Tuple[float, float, float], y0: float = 0.0, cx: float = 0.0, cz: float = 0.0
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
    def __init__(
        self,
        name: str,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        visual: Optional[MultiMatMeshBuilder] = None,
        collider: Optional[Dict[str, np.ndarray]] = None,
        children: Optional[List["SceneNodeSpec"]] = None,
    ) -> None:
        self.name = name
        self.translation = translation
        self.visual = visual
        self.collider = collider
        self.children: List["SceneNodeSpec"] = children or []


# ==============================================================================
# 4. THE 10 OPEN-WORLD TRAILSIDE ROOT ASSEMBLIES
# ==============================================================================

def build_01_singing_gjar_wind_harp() -> SceneNodeSpec:
    """1. SingingGjar_WindHarpPipes: Brass & chalcedony acoustic fissure tuning-pipes + wind-harp frame (1.4 x 0.6 x 2.1 m)."""
    m = MultiMatMeshBuilder("SingingGjar_WindHarpPipes")
    # Basalt fissure-rim collar plinth (1.40 x 0.22 x 0.60 m) with warm central acoustic vent slot
    m.add_box("basalt_dark", (1.40, 0.14, 0.60), (0.0, 0.07, 0.0))
    m.add_box("basalt_dark", (1.28, 0.10, 0.20), (0.0, 0.19, -0.17))
    m.add_box("basalt_dark", (1.28, 0.10, 0.20), (0.0, 0.19, +0.17))
    m.add_box("wrought_iron", (1.16, 0.03, 0.14), (0.0, 0.22, 0.0))
    for gx in np.linspace(-0.48, 0.48, 9):
        m.add_box("wrought_iron", (0.016, 0.035, 0.15), (float(gx), 0.225, 0.0))

    # Twin highland timber & wrought-iron wind-harp uprights rising to crown arch at y = 2.10 m
    for sx in (-0.58, +0.58):
        m.add_box("highland_timber", (0.10, 1.76, 0.12), (sx, 0.22 + 0.88, 0.0))
        m.add_box("wrought_iron", (0.13, 0.10, 0.16), (sx, 0.27, 0.0))
        m.add_box("wrought_iron", (0.12, 0.08, 0.14), (sx, 1.38, 0.0))
        # Diagonal iron wind-braces to plinth
        m.add_tube_between("wrought_iron", (sx, 0.72, -0.06), (sx * 0.88, 0.22, -0.24), 0.018, n_seg=10)
        m.add_tube_between("wrought_iron", (sx, 0.72, +0.06), (sx * 0.88, 0.22, +0.24), 0.018, n_seg=10)

    # Acoustic soundbox cross-chest at y = 1.38 m & arched crown beam peaking at y = 2.10 m
    m.add_box("highland_timber", (1.28, 0.14, 0.18), (0.0, 1.38, 0.0))
    m.add_box("order_blue_lacquer", (1.22, 0.06, 0.20), (0.0, 1.38, 0.0))
    m.add_box("highland_timber", (1.32, 0.10, 0.14), (0.0, 1.96, 0.0))
    m.add_torus("brushed_brass", 0.36, 0.032, n_maj=24, n_min=10, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 1.71, 0.0))
    m.add_sphere("chalcedony_band", 0.065, (0.0, 2.035, 0.0), n_seg=18, n_rings=10)

    # 9 Graduated Brass & Banded-Chalcedony Acoustic Fissure Organ Tuning-Pipes
    pipe_xs = np.linspace(-0.44, +0.44, 9)
    pipe_hs = [1.46, 1.58, 1.68, 1.76, 1.82, 1.72, 1.62, 1.50, 1.38]
    pipe_rs = [0.038, 0.035, 0.033, 0.031, 0.030, 0.031, 0.033, 0.035, 0.037]
    for px, ph, pr in zip(pipe_xs, pipe_hs, pipe_rs):
        xf = float(px)
        # Conical brass foot & labial whistle mouth
        m.add_cylinder("brushed_brass", pr * 0.55, pr, 0.24, n_seg=18, center=(xf, 0.34, 0.0))
        m.add_box("wrought_iron", (pr * 1.4, 0.035, pr * 0.6), (xf, 0.48, pr * 0.85))
        # Lower brass resonator tube
        lower_h = (ph - 0.46) * 0.54
        m.add_cylinder("brushed_brass", pr, pr, lower_h, n_seg=18, center=(xf, 0.46 + 0.5 * lower_h, 0.0))
        # Banded milky-blue chalcedony resonator sleeve in upper pipe section!
        chal_y0 = 0.46 + lower_h
        chal_h = (ph - 0.46) * 0.34
        m.add_cylinder("chalcedony_band", pr * 1.06, pr * 1.04, chal_h, n_seg=18, center=(xf, chal_y0 + 0.5 * chal_h, 0.0))
        m.add_annulus("brushed_brass", pr * 0.96, pr * 1.18, chal_y0 - 0.015, chal_y0 + 0.015, n_seg=18, offset=(xf, 0.0, 0.0))
        m.add_annulus("brushed_brass", pr * 0.96, pr * 1.18, chal_y0 + chal_h - 0.015, chal_y0 + chal_h + 0.015, n_seg=18, offset=(xf, 0.0, 0.0))
        # Sliding brass tuning crown at top
        top_y0 = chal_y0 + chal_h
        top_h = ph - top_y0 + 0.22
        m.add_cylinder("brushed_brass", pr, pr * 1.12, top_h, n_seg=18, center=(xf, top_y0 + 0.5 * top_h, 0.0), cap_top=False)

    # 7 Taut Aeolian Wind-Harp Strings + Brass Tuning Pegs across upper frame (z = +0.095 m)
    for si, sy in enumerate(np.linspace(1.48, 1.88, 7)):
        yf = float(sy)
        m.add_tube_between("brushed_brass", (-0.54, yf, +0.095), (+0.54, yf + (0.03 if si % 2 == 0 else -0.02), +0.095), 0.0035, n_seg=8)
        m.add_cylinder("brushed_brass", 0.010, 0.008, 0.05, n_seg=10, axis="z", center=(-0.58, yf, +0.09))
        m.add_cylinder("brushed_brass", 0.010, 0.008, 0.05, n_seg=10, axis="z", center=(+0.58, yf, +0.09))

    # Fluttering mist-frill telltale silk ribbons tied to outer uprights
    for sx, sgn in ((-0.63, -1.0), (+0.63, +1.0)):
        m.add_box("mist_frill_silk", (0.03, 0.44, 0.07), (sx + 0.02 * sgn, 1.62, 0.04), rot=_rot_z(0.14 * sgn))

    col = build_convex_box_collider((1.38, 2.08, 0.58), y0=0.0)
    return SceneNodeSpec("SingingGjar_WindHarpPipes", visual=m, children=[SceneNodeSpec("WindHarpCollider-convcolonly", collider=col)])


def build_02_fellgang_vug_shrine() -> SceneNodeSpec:
    """2. SingingGjar_FellgangVugShrine: Amethyst/quartz vug niche + Fowler vote-ropes, bone tallies, ribbons & tapers (1.2 x 0.9 x 1.3 m)."""
    m = MultiMatMeshBuilder("SingingGjar_FellgangVugShrine")
    # Basalt shrine apron & hollowed boulder grotto arch (1.20 x 0.90 x 1.30 m)
    m.add_box("basalt_dark", (1.16, 0.24, 0.86), (0.0, 0.12, 0.0))
    m.add_box("mani_slate_script", (0.98, 0.06, 0.46), (0.0, 0.27, +0.18))
    # Rear & flanking split-basalt boulder masses forming open vug pocket facing +Z
    m.add_rock_boulder("basalt_dark", (0.56, 0.64, 0.24), base_y=0.0, cx=0.0, cz=-0.20, seed=11)
    m.add_rock_boulder("basalt_dark", (0.24, 0.56, 0.30), base_y=0.0, cx=-0.38, cz=+0.00, seed=12)
    m.add_rock_boulder("basalt_dark", (0.24, 0.56, 0.30), base_y=0.0, cx=+0.38, cz=+0.00, seed=13)
    # Overhanging basalt vug hood peaking at y = 1.30 m
    m.add_rock_boulder("basalt_dark", (0.50, 0.22, 0.30), base_y=0.86, cx=0.0, cz=-0.05, seed=14)

    # Sparkling Amethyst & Milky-Chalcedony Crystal Druse Lining inside & framing the vug cavity!
    rng = np.random.default_rng(202)
    for ci in range(36):
        ang = -0.85 * math.pi + (ci / 35.0) * 0.70 * math.pi + float(rng.uniform(-0.06, 0.06))
        vy = float(rng.uniform(0.38, 0.94))
        vx = 0.28 * math.sin(ang * 0.95) + float(rng.uniform(-0.06, 0.06))
        vz = -0.04 + 0.12 * abs(math.sin(ang))
        dx = -0.35 * vx + float(rng.uniform(-0.12, 0.12))
        dy = (0.64 - vy) * 0.38 + float(rng.uniform(-0.08, 0.18))
        dz = 0.85
        reg = "chalcedony_band" if ci % 5 == 0 else "amethyst_crystal"
        m.add_crystal_prism(reg, (vx, vy, vz), (dx, dy, dz), float(rng.uniform(0.028, 0.052)), float(rng.uniform(0.15, 0.28)), n_sides=6)

    # 3 Untouched Coiled Fowler Vote-Ropes on the slate votive sill (y = 0.30 m)
    for rx, rz, n_k in ((-0.26, +0.20, 4), (0.0, +0.24, 5), (+0.25, +0.19, 3)):
        for ring_i in range(3):
            m.add_torus("wicker_rope", 0.085 - 0.018 * ring_i, 0.014, n_maj=20, n_min=8, offset=(rx, 0.314 + 0.022 * ring_i, rz))
        # Knotted vote-beads along trailing rope tail
        for k_i in range(n_k):
            m.add_sphere("wicker_rope", 0.015, (rx - 0.04 + 0.026 * k_i, 0.32, rz + 0.095), n_seg=10, n_rings=6)

    # 7 Carved Bone Tallies fanned & leaned on the altar sill
    for ti in range(7):
        tx = -0.34 + ti * 0.11
        m.add_box("bone_tally", (0.026, 0.16, 0.012), (tx, 0.37, +0.08), rot=_rot_x(-0.28) @ _rot_z(0.06 * (ti - 3)))

    # Mist-Frill Silk Votive Ribbons pinned across the vug brow
    for bx in (-0.36, -0.18, +0.18, +0.36):
        m.add_box("mist_frill_silk", (0.045, 0.32, 0.012), (bx, 0.86, +0.22), rot=_rot_z(0.09 if bx > 0 else -0.09))
        m.add_sphere("cinnabar_seal_wax", 0.018, (bx, 1.02, +0.22), n_seg=10, n_rings=6)

    # 5 Burning Hearth-Wax Tapers with melted drips & amber flame tips
    taper_pts = [(-0.40, +0.28, 0.16), (-0.14, +0.33, 0.12), (+0.13, +0.34, 0.15), (+0.39, +0.27, 0.18), (0.0, +0.14, 0.20)]
    for tx, tz, th in taper_pts:
        m.add_cylinder("hearth_wax", 0.028, 0.022, 0.024, n_seg=12, center=(tx, 0.312, tz))
        m.add_cylinder("hearth_wax", 0.016, 0.012, th, n_seg=12, center=(tx, 0.30 + 0.5 * th, tz))
        m.add_sphere("flame_amber", 0.014, (tx, 0.30 + th + 0.018, tz), n_seg=10, n_rings=8, scale_xyz=(0.8, 1.8, 0.8))

    col = build_convex_box_collider((1.18, 1.28, 0.88), y0=0.0)
    return SceneNodeSpec("SingingGjar_FellgangVugShrine", visual=m, children=[SceneNodeSpec("FellgangVugCollider-convcolonly", collider=col)])


def build_03_veincamp_coppersalt_trough() -> SceneNodeSpec:
    """3. VeinCamp_CoppersaltTrough: Timber settling trough crusted in electric-blue coppersalt + sulfur basket & rake (2.2 x 1.1 x 0.85 m)."""
    m = MultiMatMeshBuilder("VeinCamp_CoppersaltTrough")
    # Heavy adzed timber sleeper skids & cross-trestles (trough centered at x = -0.18, z = -0.06)
    tx0 = -0.21
    tz0 = -0.06
    for sx in (-0.72, 0.0, +0.72):
        m.add_box("highland_timber", (0.14, 0.16, 0.88), (tx0 + sx, 0.08, tz0))
        m.add_box("highland_timber", (0.10, 0.48, 0.08), (tx0 + sx, 0.40, tz0 - 0.38))
        m.add_box("highland_timber", (0.10, 0.48, 0.08), (tx0 + sx, 0.40, tz0 + 0.38))
        # Wrought-iron cross tie-rod above trough
        m.add_cylinder("wrought_iron", 0.012, 0.012, 0.86, n_seg=10, axis="z", center=(tx0 + sx, 0.62, tz0))

    # Trough floor & planked side/end walls (1.76 x 0.78 m outer, rim at y = 0.66 m)
    m.add_box("highland_timber", (1.76, 0.06, 0.78), (tx0, 0.19, tz0))
    m.add_box("highland_timber", (1.76, 0.44, 0.06), (tx0, 0.44, tz0 - 0.36))
    m.add_box("highland_timber", (1.76, 0.44, 0.06), (tx0, 0.44, tz0 + 0.36))
    m.add_box("highland_timber", (0.06, 0.44, 0.66), (tx0 - 0.85, 0.44, tz0))
    m.add_box("highland_timber", (0.06, 0.44, 0.66), (tx0 + 0.85, 0.44, tz0))
    # Internal wooden crystallization baffle weirs + drain spigot at -X end
    m.add_box("highland_timber", (0.04, 0.34, 0.66), (tx0 - 0.28, 0.39, tz0))
    m.add_box("highland_timber", (0.04, 0.34, 0.66), (tx0 + 0.28, 0.39, tz0))
    m.add_cylinder("highland_timber", 0.032, 0.026, 0.14, n_seg=12, axis="x", center=(tx0 - 0.92, 0.30, tz0))

    # Electric-blue vitriol mother-liquor plane at y = 0.56 m
    m.add_box("vitriol_liquor", (1.64, 0.03, 0.66), (tx0, 0.555, tz0))

    # Rich Electric-Blue Chalcanthite ('coppersalt') Sinter Rim & Triclinic Crystal Clusters!
    m.add_box("coppersalt_crust", (1.70, 0.05, 0.09), (tx0, 0.65, tz0 - 0.35))
    m.add_box("coppersalt_crust", (1.70, 0.05, 0.09), (tx0, 0.65, tz0 + 0.35))
    m.add_box("coppersalt_crust", (0.09, 0.05, 0.72), (tx0 - 0.84, 0.65, tz0))
    m.add_box("coppersalt_crust", (0.09, 0.05, 0.72), (tx0 + 0.84, 0.65, tz0))
    rng = np.random.default_rng(303)
    for k_i in range(34):
        side = k_i % 4
        if side == 0:
            cx, cz = tx0 + float(rng.uniform(-0.78, 0.78)), tz0 - 0.31
        elif side == 1:
            cx, cz = tx0 + float(rng.uniform(-0.78, 0.78)), tz0 + 0.31
        else:
            cx, cz = tx0 + (-0.28 if side == 2 else +0.28), tz0 + float(rng.uniform(-0.28, 0.28))
        m.add_crystal_prism(
            "coppersalt_crust",
            (cx, 0.55, cz),
            (float(rng.uniform(-0.35, 0.35)), 1.0, float(rng.uniform(-0.35, 0.35))),
            float(rng.uniform(0.025, 0.048)),
            float(rng.uniform(0.09, 0.17)),
            n_sides=5,
        )

    # Woven Wicker Sulfur Basket at (+0.82, 0.0, +0.16) heaped with bright yellow sulfur lumps
    bx, bz = +0.82, +0.16
    m.add_lathe(
        "wicker_rope",
        [(0.0, 0.0), (0.17, 0.0), (0.22, 0.22), (0.23, 0.40), (0.20, 0.42), (0.19, 0.10), (0.0, 0.10)],
        n_seg=18,
        offset=(bx, 0.0, bz),
    )
    m.add_torus("wicker_rope", 0.22, 0.020, n_maj=20, n_min=8, offset=(bx, 0.41, bz))
    for lx, lz, lr, ly in ((0.0, 0.0, 0.14, 0.40), (-0.07, 0.05, 0.09, 0.44), (+0.08, -0.04, 0.10, 0.43), (0.01, -0.07, 0.08, 0.46)):
        m.add_rock_boulder("godshearth_sulfur", (lr, lr * 0.75, lr * 0.9), base_y=ly - 0.06, cx=bx + lx, cz=bz + lz, seed=40 + int(lr * 100))

    # Long-handled Wooden Crystallization Scraper-Rake leaning from ground (+0.96, 0.02, -0.34) across trough to y = 0.85 m
    p_foot = (+0.98, 0.025, -0.36)
    p_head = (-0.28, 0.82, +0.26)
    m.add_tube_between("highland_timber", p_foot, p_head, 0.020, 0.018, n_seg=10)
    rake_rot = _rot_y(0.42) @ _rot_z(0.52)
    m.add_box("highland_timber", (0.05, 0.06, 0.38), p_head, rot=rake_rot)
    for rz_t in np.linspace(-0.15, +0.15, 6):
        t_off = rake_rot @ np.array([0.0, -0.06, float(rz_t)], dtype=np.float32)
        m.add_box("highland_timber", (0.018, 0.09, 0.018), tuple(np.asarray(p_head) + t_off), rot=rake_rot)

    col = build_convex_box_collider((2.16, 0.84, 1.06), y0=0.0)
    return SceneNodeSpec("VeinCamp_CoppersaltTrough", visual=m, children=[SceneNodeSpec("CoppersaltTroughCollider-convcolonly", collider=col)])


def build_04_oidong_zen_triad_and_mani_wall() -> SceneNodeSpec:
    """4. Oidong_ZenGraniteTriadAndManiWall: Mossy granite triad + Tocharian/Order slate mani-wall & stone lantern (2.8 x 1.6 x 1.9 m)."""
    m = MultiMatMeshBuilder("Oidong_ZenGraniteTriadAndManiWall")
    # Granite kerb & raked Zen white-quartz gravel terrace (2.80 x 1.60 x 0.11 m)
    m.add_box("raked_gravel_sand", (2.68, 0.09, 1.48), (0.0, 0.045, 0.0))
    m.add_box("mossy_granite", (2.80, 0.12, 0.10), (0.0, 0.06, -0.75))
    m.add_box("mossy_granite", (2.80, 0.12, 0.10), (0.0, 0.06, +0.75))
    m.add_box("mossy_granite", (0.10, 0.12, 1.40), (-1.35, 0.06, 0.0))
    m.add_box("mossy_granite", (0.10, 0.12, 1.40), (+1.35, 0.06, 0.0))

    # Grouped Mossy Granite Standing-Stone Triad on the left (Heaven 1.90 m, Earth 1.28 m, Man 0.78 m)
    m.add_rock_boulder("mossy_granite", (0.31, 0.91, 0.25), base_y=0.08, cx=-0.76, cz=-0.08, seed=51)
    m.add_rock_boulder("mossy_granite", (0.27, 0.60, 0.23), base_y=0.08, cx=-1.06, cz=+0.22, seed=52, rot=_rot_z(0.10))
    m.add_rock_boulder("mossy_granite", (0.24, 0.35, 0.22), base_y=0.08, cx=-0.42, cz=+0.28, seed=53)

    # Carved Tocharian / Order Syllabary Slate Mani-Wall Chest in centre-right (x = +0.22, z = -0.14)
    mx, mz = +0.22, -0.14
    m.add_box("mossy_granite", (1.28, 0.18, 0.58), (mx, 0.17, mz))
    m.add_box("mossy_granite", (1.18, 0.44, 0.48), (mx, 0.48, mz))
    m.add_box("mani_slate_script", (1.24, 0.08, 0.54), (mx, 0.74, mz))
    # Pitched rows of carved mani-slate votive tablets leaning back-to-back along ridge (reaching y = 1.14 m)
    for ti, tx_off in enumerate(np.linspace(-0.48, +0.48, 6)):
        xf = mx + float(tx_off)
        m.add_box("mani_slate_script", (0.18, 0.34, 0.04), (xf, 0.93, mz + 0.11), rot=_rot_x(-0.28))
        m.add_box("mani_slate_script", (0.18, 0.34, 0.04), (xf, 0.93, mz - 0.11), rot=_rot_x(+0.28))
    # Crown chorten finial stone on mani-wall centre
    m.add_lathe("mossy_granite", [(0.0, 1.08), (0.10, 1.08), (0.08, 1.18), (0.03, 1.26), (0.0, 1.30)], n_seg=8, smooth_radial=False, offset=(mx, 0.0, mz))

    # Carved Granite Zen Stone Lantern (Tōrō) on front-right gravel (x = +1.04, z = +0.26, h = 1.46 m)
    lx, lz = +1.04, +0.26
    m.add_lathe(
        "mossy_granite",
        [
            (0.0, 0.08), (0.24, 0.08), (0.21, 0.22), (0.11, 0.26),
            (0.10, 0.72), (0.22, 0.80), (0.22, 0.86), (0.0, 0.86),
        ],
        n_seg=6,
        smooth_radial=False,
        offset=(lx, 0.0, lz),
    )
    # Pierced hexagonal fire-box (hibukuro) with warm inner hearth-wax glow
    for k in range(6):
        a = k * TAU / 6.0
        m.add_cylinder("mossy_granite", 0.022, 0.022, 0.26, n_seg=8, center=(lx + 0.15 * math.sin(a), 0.99, lz + 0.15 * math.cos(a)))
    m.add_cylinder("flame_amber", 0.055, 0.045, 0.14, n_seg=12, center=(lx, 0.96, lz))
    # Hexagonal umbrella roof (kasa) + lotus jewel finial (hōju) peaking at y = 1.46 m
    m.add_lathe(
        "mossy_granite",
        [
            (0.0, 1.12), (0.30, 1.12), (0.31, 1.16), (0.14, 1.30),
            (0.08, 1.33), (0.09, 1.38), (0.04, 1.44), (0.0, 1.47),
        ],
        n_seg=6,
        smooth_radial=False,
        offset=(lx, 0.0, lz),
    )

    col = build_convex_box_collider((2.76, 1.88, 1.56), y0=0.0)
    return SceneNodeSpec("Oidong_ZenGraniteTriadAndManiWall", visual=m, children=[SceneNodeSpec("ZenTriadManiCollider-convcolonly", collider=col)])


def build_05_oidong_courier_relay_stele() -> SceneNodeSpec:
    """5. Oidong_CourierRelayStele: 25 km granite stele w/ Order blue-white band, hitching rail, dispatch lockbox & gong (1.8 x 0.9 x 2.2 m)."""
    m = MultiMatMeshBuilder("Oidong_CourierRelayStele")
    # 25 km Granite Road-Mile Stele at x = -0.52 (height = 2.20 m)
    sx = -0.52
    m.add_box("mossy_granite", (0.68, 0.20, 0.64), (sx, 0.10, 0.0))
    m.add_box("mossy_granite", (0.54, 0.16, 0.50), (sx, 0.28, 0.0))
    # Tapered granite stele obelisk shaft
    m.add_box("mossy_granite", (0.38, 1.54, 0.32), (sx, 0.36 + 0.77, 0.0))
    # Order Blue-and-White Glazed Porcelain Mile-Band wrapping upper shaft (y = 1.34 .. 1.72 m)
    m.add_box("enamel_vein_plaque", (0.41, 0.38, 0.35), (sx, 1.53, 0.0))
    m.add_box("brushed_brass", (0.42, 0.03, 0.36), (sx, 1.33, 0.0))
    m.add_box("brushed_brass", (0.42, 0.03, 0.36), (sx, 1.73, 0.0))
    # Hipped granite stele cap + bronze lotus finial peaking at y = 2.20 m
    m.add_lathe(
        "mossy_granite",
        [(0.0, 1.90), (0.30, 1.90), (0.31, 1.95), (0.12, 2.10), (0.0, 2.12)],
        n_seg=4,
        smooth_radial=False,
        rot=_rot_y(0.25 * math.pi),
        offset=(sx, 0.0, 0.0),
    )
    m.add_sphere("brushed_brass", 0.045, (sx, 2.155, 0.0), n_seg=14, n_rings=8)

    # Yak / Horse Timber Hitching Rail & Arrival Gong Gallows (x = -0.10 .. +0.82)
    m.add_box("mossy_granite", (0.28, 0.12, 0.28), (+0.02, 0.06, 0.0))
    m.add_box("mossy_granite", (0.28, 0.12, 0.28), (+0.74, 0.06, 0.0))
    m.add_box("highland_timber", (0.11, 1.18, 0.11), (+0.02, 0.65, 0.0))
    m.add_box("highland_timber", (0.11, 1.92, 0.11), (+0.74, 1.02, 0.0))
    # Horizontal yak/horse hitching pole at y = 1.06 m + iron tether rings & coiled lead rope
    m.add_cylinder("highland_timber", 0.042, 0.042, 0.96, n_seg=14, axis="x", center=(+0.38, 1.06, 0.0))
    for rx in (+0.18, +0.54):
        m.add_torus("wrought_iron", 0.048, 0.009, n_maj=16, n_min=8, axis="z", offset=(rx, 1.01, +0.045))
    m.add_torus("wicker_rope", 0.075, 0.016, n_maj=18, n_min=8, axis="z", offset=(+0.18, 0.94, +0.065))

    # Weatherproof Order Dispatch Lockbox mounted on centre bracket (x = +0.36, y = 1.14 .. 1.54 m)
    m.add_box("order_blue_lacquer", (0.36, 0.30, 0.26), (+0.36, 1.30, +0.10))
    # Pitched brass-sheathed weatherproof lid + hasp & crimson Order wax seal
    m.add_box("brushed_brass", (0.40, 0.04, 0.30), (+0.36, 1.47, +0.10), rot=_rot_x(0.12))
    m.add_box("brushed_brass", (0.05, 0.09, 0.02), (+0.36, 1.32, +0.24))
    m.add_cylinder("cinnabar_seal_wax", 0.024, 0.024, 0.012, n_seg=12, axis="z", center=(+0.36, 1.24, +0.24))

    # Cantilevered Gallows Arm & Hanging Hammered-Brass Arrival Gong (y = 1.54 .. 1.98 m)
    m.add_box("highland_timber", (0.58, 0.08, 0.09), (+0.52, 1.94, 0.0))
    m.add_tube_between("highland_timber", (+0.74, 1.66, 0.0), (+0.48, 1.92, 0.0), 0.026, n_seg=8)
    for cx_c in (+0.32, +0.48):
        m.add_tube_between("wrought_iron", (cx_c, 1.90, 0.0), (cx_c, 1.72, 0.0), 0.005, n_seg=8)
    # Hammered-brass arrival gong facing +Z/-Z with raised central boss
    m.add_cylinder("brushed_brass", 0.19, 0.18, 0.036, n_seg=28, axis="z", center=(+0.40, 1.64, 0.0))
    m.add_sphere("brushed_brass", 0.055, (+0.40, 1.64, +0.02), n_seg=16, n_rings=8, scale_xyz=(1.0, 1.0, 0.55))
    # Striker mallet hanging beside right post
    m.add_tube_between("wicker_rope", (+0.74, 1.72, +0.06), (+0.68, 1.54, +0.08), 0.004, n_seg=6)
    m.add_tube_between("highland_timber", (+0.68, 1.56, +0.08), (+0.68, 1.34, +0.08), 0.012, n_seg=8)
    m.add_cylinder("cinnabar_seal_wax", 0.032, 0.032, 0.075, n_seg=12, axis="x", center=(+0.68, 1.34, +0.08))

    col = build_convex_box_collider((1.76, 2.18, 0.72), y0=0.0)
    return SceneNodeSpec("Oidong_CourierRelayStele", visual=m, children=[SceneNodeSpec("CourierRelayCollider-convcolonly", collider=col)])


def build_06_darling_paper_drying_boards() -> SceneNodeSpec:
    """6. Darling_PaperDryingBoards: Bamboo-pulp soaking trough + angled sun-drying boards w/ wet pecha sheets (2.4 x 1.5 x 1.75 m)."""
    m = MultiMatMeshBuilder("Darling_PaperDryingBoards")
    # Three Angled Timber A-Frame Sun-Drying Boards across rear half (z = -0.22, spanning x in [-1.18, +1.18], h = 1.75 m)
    tilt = 0.24
    board_rot_f = _rot_x(-tilt)
    board_rot_b = _rot_x(+tilt)
    # Cross-rails & A-frame trestle legs
    for lx in (-1.04, 0.0, +1.04):
        m.add_tube_between("highland_timber", (lx, 0.02, -0.66), (lx, 1.72, -0.22), 0.032, n_seg=10)
        m.add_tube_between("highland_timber", (lx, 0.02, +0.16), (lx, 1.72, -0.22), 0.032, n_seg=10)
        m.add_tube_between("bamboo_culm", (lx, 0.56, -0.52), (lx, 0.56, +0.02), 0.024, n_seg=10)
    m.add_cylinder("bamboo_culm", 0.030, 0.030, 2.36, n_seg=14, axis="x", center=(0.0, 1.71, -0.22))

    for bx in (-0.76, 0.0, +0.76):
        # Smooth larch drying board leaning on front slope (+Z)
        bc = (bx, 0.92, -0.02)
        m.add_box("highland_timber", (0.70, 1.56, 0.035), bc, rot=board_rot_f)
        # Plastered wet white Dar-ling pecha sheets (4 stacked oblong sheets on front face!)
        for si, sy_loc in enumerate((-0.52, -0.17, +0.18, +0.53)):
            off = board_rot_f @ np.array([0.015 * ((si % 2) - 0.5), sy_loc, +0.021], dtype=np.float32)
            m.add_box("darling_pecha_wet", (0.58, 0.27, 0.006), tuple(np.asarray(bc) + off), rot=board_rot_f)
        # Rear counter-drying board on -Z slope with 3 drying sheets
        bc_b = (bx, 0.90, -0.42)
        m.add_box("highland_timber", (0.68, 1.50, 0.032), bc_b, rot=board_rot_b)
        for sy_loc in (-0.42, 0.0, +0.42):
            off_b = board_rot_b @ np.array([0.0, sy_loc, -0.020], dtype=np.float32)
            m.add_box("darling_pecha_wet", (0.56, 0.27, 0.006), tuple(np.asarray(bc_b) + off_b), rot=board_rot_b)

    # Bamboo-Pulp Soaking Trough in front (+Z = +0.44, 1.68 x 0.54 x 0.54 m)
    vx, vz = -0.16, +0.44
    m.add_box("highland_timber", (1.68, 0.08, 0.54), (vx, 0.06, vz))
    m.add_box("highland_timber", (1.68, 0.42, 0.05), (vx, 0.31, vz - 0.245))
    m.add_box("highland_timber", (1.68, 0.42, 0.05), (vx, 0.31, vz + 0.245))
    m.add_box("highland_timber", (0.05, 0.42, 0.44), (vx - 0.815, 0.31, vz))
    m.add_box("highland_timber", (0.05, 0.42, 0.44), (vx + 0.815, 0.31, vz))
    # Lashed green-bamboo reinforcing rails around vat rim
    for rz_b in (vz - 0.28, vz + 0.28):
        m.add_cylinder("bamboo_culm", 0.026, 0.026, 1.76, n_seg=12, axis="x", center=(vx, 0.50, rz_b))
    # Milky fibrous bamboo paper-pulp slurry filling vat
    m.add_box("pulp_slurry", (1.58, 0.03, 0.44), (vx, 0.45, vz))
    # Wooden bamboo-framed deckle mould screen resting diagonally across vat + stirring paddle
    m.add_box("bamboo_culm", (0.64, 0.03, 0.36), (vx + 0.32, 0.54, vz), rot=_rot_y(0.14))
    m.add_box("darling_pecha_wet", (0.56, 0.015, 0.28), (vx + 0.32, 0.55, vz), rot=_rot_y(0.14))
    m.add_tube_between("bamboo_culm", (vx - 0.55, 0.22, vz), (vx - 0.78, 0.86, vz + 0.16), 0.020, n_seg=10)

    # Stack of pressed damp pecha post-sheets on a bamboo stool at (+0.92, 0, +0.44)
    m.add_box("bamboo_culm", (0.42, 0.22, 0.34), (+0.92, 0.11, +0.44))
    m.add_box("darling_pecha_wet", (0.36, 0.16, 0.26), (+0.92, 0.30, +0.44))
    m.add_rock_boulder("mossy_granite", (0.09, 0.06, 0.08), base_y=0.38, cx=+0.92, cz=+0.44, seed=66)

    col = build_convex_box_collider((2.36, 1.74, 1.46), y0=0.0)
    return SceneNodeSpec("Darling_PaperDryingBoards", visual=m, children=[SceneNodeSpec("PaperDryingCollider-convcolonly", collider=col)])


def build_07_longsong_quiet_vault_stele() -> SceneNodeSpec:
    """7. Longsong_QuietVaultStele: Lead-sheathed octagonal warning stele + brass pull-bell & sand damping urn (0.9 x 0.7 x 1.85 m)."""
    m = MultiMatMeshBuilder("Longsong_QuietVaultStele")
    # Acoustic isolation dark-basalt plinth (0.88 x 0.16 x 0.66 m)
    m.add_box("basalt_dark", (0.88, 0.14, 0.66), (0.0, 0.07, 0.0))
    m.add_box("lead_quiet_script", (0.80, 0.04, 0.58), (0.0, 0.16, 0.0))

    # Lead-Sheathed Octagonal Acoustic Threshold Stele at x = -0.14 (rising to y = 1.85 m)
    sx = -0.14
    m.add_lathe(
        "lead_quiet_script",
        [
            (0.0, 0.18), (0.26, 0.18), (0.26, 0.30), (0.22, 0.34),
            (0.22, 1.56), (0.25, 1.60), (0.25, 1.65), (0.10, 1.80), (0.0, 1.85),
        ],
        n_seg=8,
        smooth_radial=False,
        offset=(sx, 0.0, -0.02),
    )
    # Framed Canonical Xanadui Warning Plaque ('NO CLOCKS BEYOND THIS THRESHOLD' + barred escapement glyph)
    m.add_box("brushed_brass", (0.31, 0.74, 0.03), (sx, 1.06, +0.20))
    m.add_box("lead_quiet_script", (0.27, 0.70, 0.035), (sx, 1.06, +0.205))
    m.add_box("mani_slate_script", (0.27, 0.32, 0.035), (sx, 0.52, +0.205))

    # Silent Damped Brass Wall/Post Pull-Bell on wrought-iron bracket at x = +0.25, y = 1.52 m
    bx = +0.25
    m.add_box("wrought_iron", (0.06, 1.46, 0.06), (bx, 0.18 + 0.73, -0.08))
    m.add_box("wrought_iron", (0.05, 0.04, 0.26), (bx, 1.58, +0.04))
    m.add_lathe(
        "brushed_brass",
        [(0.0, 1.56), (0.03, 1.56), (0.065, 1.48), (0.095, 1.38), (0.088, 1.38), (0.055, 1.47), (0.0, 1.54)],
        n_seg=20,
        offset=(bx, 0.0, +0.12),
    )
    # Braided pull-cord & wooden grip toggle
    m.add_tube_between("wicker_rope", (bx, 1.42, +0.12), (bx, 0.86, +0.12), 0.006, n_seg=8)
    m.add_cylinder("order_blue_lacquer", 0.018, 0.022, 0.09, n_seg=12, center=(bx, 0.82, +0.12))

    # Heavy Ribbed Acoustic Sand-Damping Urn at (+0.23, 0.18, +0.10) filled with quartz damping sand
    ux, uz = +0.23, +0.10
    m.add_lathe(
        "basalt_dark",
        [
            (0.0, 0.18), (0.13, 0.18), (0.18, 0.34), (0.19, 0.52),
            (0.15, 0.64), (0.17, 0.68), (0.14, 0.70), (0.13, 0.62), (0.0, 0.62),
        ],
        n_seg=20,
        offset=(ux, 0.0, uz),
    )
    m.add_annulus("lead_quiet_script", 0.175, 0.198, 0.44, 0.50, n_seg=20, offset=(ux, 0.0, uz))
    m.add_sphere("raked_gravel_sand", 0.135, (ux, 0.65, uz), n_seg=16, n_rings=8, scale_xyz=(1.0, 0.35, 1.0))

    col = build_convex_box_collider((0.88, 1.84, 0.68), y0=0.0)
    return SceneNodeSpec("Longsong_QuietVaultStele", visual=m, children=[SceneNodeSpec("QuietVaultSteleCollider-convcolonly", collider=col)])


def build_08_laitwal_vein_register_and_moonglass_lamp() -> SceneNodeSpec:
    """8. Laitwal_VeinRegisterAndMoonglassLamp: Order-blue enamel vein plaque + Cholet moonglass street lantern + 5-colour Lamp-Code (1.2 x 0.8 x 2.4 m)."""
    m = MultiMatMeshBuilder("Laitwal_VeinRegisterAndMoonglassLamp")
    # Collared basalt & iron-shod mine-timber post base (x = -0.22)
    px = -0.22
    m.add_box("basalt_dark", (0.64, 0.22, 0.64), (px, 0.11, 0.0))
    m.add_box("wrought_iron", (0.24, 0.18, 0.24), (px, 0.28, 0.0))
    m.add_box("highland_timber", (0.18, 2.12, 0.18), (px, 0.22 + 1.06, 0.0))
    m.add_lathe("brushed_brass", [(0.0, 2.28), (0.13, 2.28), (0.13, 2.33), (0.04, 2.39), (0.0, 2.40)], n_seg=4, smooth_radial=False, rot=_rot_y(0.25 * math.pi), offset=(px, 0.0, 0.0))

    # Chipped Order-Blue Vitreous-Enamel Adit Vein Register Plaque (y = 1.24 .. 1.70 m, facing +Z)
    m.add_box("highland_timber", (0.58, 0.50, 0.04), (px, 1.47, +0.11))
    m.add_box("enamel_vein_plaque", (0.54, 0.44, 0.025), (px, 1.47, +0.135))
    # 4 corner iron bolts + row of 5 hanging brass shift-tally discs below plaque
    for bx_c in (px - 0.23, px + 0.23):
        for by_c in (1.29, 1.65):
            m.add_cylinder("wrought_iron", 0.012, 0.012, 0.02, n_seg=8, axis="z", center=(bx_c, by_c, +0.15))
    for ti, tx_tag in enumerate(np.linspace(px - 0.18, px + 0.18, 5)):
        m.add_cylinder("brushed_brass", 0.024, 0.024, 0.008, n_seg=12, axis="z", center=(float(tx_tag), 1.18, +0.13))

    # Scrolled Wrought-Iron Swan-Neck Bracket & Pierced-Brass Cholet Moonglass Street Lantern (x = +0.30, y = 1.62 .. 2.38 m)
    m.add_box("wrought_iron", (0.56, 0.06, 0.06), (px + 0.28, 2.18, 0.0))
    m.add_torus("wrought_iron", 0.18, 0.016, n_maj=18, n_min=8, axis="z", arc0=0.0, arc1=math.pi, offset=(+0.12, 2.18, 0.0))
    m.add_tube_between("wrought_iron", (px + 0.08, 1.92, 0.0), (+0.18, 2.18, 0.0), 0.016, n_seg=8)
    lx = +0.30
    m.add_tube_between("brushed_brass", (lx, 2.18, 0.0), (lx, 2.08, 0.0), 0.012, n_seg=8)
    # Hexagonal pierced-brass Cholet lantern pagoda cap, base & 6 corner mullions enclosing milky iridescent moonglass!
    m.add_lathe(
        "brushed_brass",
        [(0.0, 1.96), (0.20, 1.96), (0.21, 1.99), (0.09, 2.08), (0.03, 2.12), (0.0, 2.14)],
        n_seg=6,
        smooth_radial=False,
        offset=(lx, 0.0, 0.0),
    )
    m.add_lathe(
        "brushed_brass",
        [(0.0, 1.60), (0.04, 1.64), (0.14, 1.68), (0.16, 1.72), (0.0, 1.72)],
        n_seg=6,
        smooth_radial=False,
        offset=(lx, 0.0, 0.0),
    )
    m.add_lathe("moonglass_irid", [(0.135, 1.72), (0.165, 1.96)], n_seg=6, smooth_radial=False, offset=(lx, 0.0, 0.0))
    for k in range(6):
        a = k * TAU / 6.0
        m.add_tube_between(
            "brushed_brass",
            (lx + 0.145 * math.sin(a), 1.72, 0.145 * math.cos(a)),
            (lx + 0.175 * math.sin(a), 1.96, 0.175 * math.cos(a)),
            0.009,
            n_seg=6,
        )

    # 5-Colour Tungang Lamp-Code Bulkhead Cluster mounted on lower post (y = 0.50 .. 1.08 m)
    m.add_box("wrought_iron", (0.26, 0.62, 0.12), (px, 0.79, +0.13))
    lamp_mats = ["lamp_cobalt", "lamp_emerald", "flame_amber", "lamp_cinnabar", "lamp_pearl"]
    for li, lmat in enumerate(lamp_mats):
        ly = 1.03 - li * 0.115
        m.add_annulus("brushed_brass", 0.032, 0.046, +0.18, +0.22, n_seg=16, axis="z", offset=(px, ly, 0.0))
        m.add_sphere(lmat, 0.034, (px, ly, +0.20), n_seg=14, n_rings=8, scale_xyz=(1.0, 1.0, 0.65))

    col = build_convex_box_collider((1.12, 2.38, 0.72), y0=0.0)
    return SceneNodeSpec("Laitwal_VeinRegisterAndMoonglassLamp", visual=m, children=[SceneNodeSpec("VeinRegisterLampCollider-convcolonly", collider=col)])


def build_09_laitwal_wet_drill_and_potch_table() -> SceneNodeSpec:
    """9. Laitwal_WetDrillAndPotchTable: Tarn-water gravity-drip barrel on trestle + wet slate potch/opal sorting bench (2.1 x 1.1 x 1.5 m)."""
    m = MultiMatMeshBuilder("Laitwal_WetDrillAndPotchTable")
    # Left (-X = -0.68): Raised Timber Trestle + Iron-Hooped Tarn-Water Gravity-Drip Barrel (top at y = 1.50 m)
    bx = -0.68
    for sx in (-0.24, +0.24):
        for sz in (-0.26, +0.26):
            m.add_tube_between("highland_timber", (bx + sx * 1.15, 0.02, sz * 1.15), (bx + sx * 0.85, 0.84, sz * 0.85), 0.036, n_seg=10)
    m.add_box("highland_timber", (0.62, 0.07, 0.62), (bx, 0.84, 0.0))
    m.add_tube_between("highland_timber", (bx - 0.25, 0.36, -0.26), (bx + 0.25, 0.36, -0.26), 0.026, n_seg=8)
    m.add_tube_between("highland_timber", (bx - 0.25, 0.36, +0.26), (bx + 0.25, 0.36, +0.26), 0.026, n_seg=8)

    # Coopered cedar water barrel (y = 0.87 .. 1.50 m) with 4 wrought-iron hoops & wooden lid
    m.add_lathe(
        "highland_timber",
        [(0.0, 0.87), (0.23, 0.87), (0.275, 1.06), (0.28, 1.24), (0.24, 1.48), (0.22, 1.50), (0.0, 1.50)],
        n_seg=22,
        offset=(bx, 0.0, 0.0),
    )
    for hy in (0.93, 1.08, 1.29, 1.44):
        hr = 0.252 if hy in (0.93, 1.44) else 0.282
        m.add_annulus("wrought_iron", hr - 0.01, hr + 0.008, hy - 0.016, hy + 0.016, n_seg=22, offset=(bx, 0.0, 0.0))
    # Brass gravity-drip stopcock & coiled copper/leather wet-drill suppression hose feeding table & rock drill!
    m.add_cylinder("brushed_brass", 0.022, 0.018, 0.12, n_seg=12, axis="x", center=(bx + 0.28, 0.96, +0.06))
    m.add_cylinder("brushed_brass", 0.008, 0.008, 0.08, n_seg=8, center=(bx + 0.32, 0.99, +0.06))
    m.add_polyline_tube(
        "cinnabar_seal_wax",
        [
            (bx + 0.33, 0.94, +0.06),
            (-0.24, 0.82, +0.16),
            (-0.12, 0.87, +0.10),
        ],
        radius=0.014,
    )
    # Two steel wet-core rock drills leaning against trestle
    m.add_tube_between("wrought_iron", (bx - 0.12, 0.02, +0.38), (bx - 0.02, 0.88, +0.26), 0.016, n_seg=10)
    m.add_tube_between("wrought_iron", (bx + 0.06, 0.02, +0.40), (bx + 0.12, 0.84, +0.27), 0.014, n_seg=10)

    # Right (+X = +0.36): Open Water-Filled Slate Potch & Precious-Opal Sorting Bench (1.34 x 0.92 m, rim y = 0.85 m)
    tx = +0.36
    for lx_t in (tx - 0.56, tx + 0.56):
        for lz_t in (-0.38, +0.38):
            m.add_box("highland_timber", (0.09, 0.76, 0.09), (lx_t, 0.38, lz_t))
        m.add_box("highland_timber", (0.07, 0.07, 0.76), (lx_t, 0.26, 0.0))
    m.add_box("highland_timber", (1.22, 0.07, 0.07), (tx, 0.26, -0.38))
    # Black-slate wet-sorting tray rim & bed
    m.add_box("mani_slate_script", (1.34, 0.06, 0.92), (tx, 0.77, 0.0))
    m.add_box("mani_slate_script", (1.34, 0.08, 0.06), (tx, 0.83, -0.43))
    m.add_box("mani_slate_script", (1.34, 0.08, 0.06), (tx, 0.83, +0.43))
    m.add_box("mani_slate_script", (0.06, 0.08, 0.80), (tx - 0.64, 0.83, 0.0))
    m.add_box("mani_slate_script", (0.06, 0.08, 0.80), (tx + 0.64, 0.83, 0.0))
    m.add_box("mani_slate_script", (0.04, 0.07, 0.80), (tx + 0.05, 0.825, 0.0))
    # Potch/opal gravel bed + clear tarn-water sheet
    m.add_box("potch_opal_bed", (1.22, 0.02, 0.80), (tx, 0.805, 0.0))
    m.add_box("tarn_water", (1.22, 0.015, 0.80), (tx, 0.835, 0.0))

    # Sorted grey potch lumps on left compartment, flashing iridescent precious-opal nodules + brass loupe on right!
    rng = np.random.default_rng(909)
    for pi in range(9):
        px_p = tx - 0.50 + (pi % 3) * 0.18 + float(rng.uniform(-0.03, 0.03))
        pz_p = -0.24 + (pi // 3) * 0.24 + float(rng.uniform(-0.03, 0.03))
        m.add_rock_boulder("basalt_dark", (0.045, 0.032, 0.040), base_y=0.81, cx=px_p, cz=pz_p, seed=90 + pi)
    for oi in range(8):
        ox_p = tx + 0.16 + (oi % 4) * 0.11
        oz_p = -0.20 + (oi // 4) * 0.26
        m.add_sphere("chalcedony_band" if oi % 2 == 0 else "moonglass_irid", 0.030, (ox_p, 0.83, oz_p), n_seg=12, n_rings=8, scale_xyz=(1.2, 0.65, 1.0))
    # Brass glazier's hand-loupe on front-right slate ledge + wooden potch discard bucket under bench
    m.add_annulus("brushed_brass", 0.025, 0.036, 0.87, 0.89, n_seg=16, offset=(tx + 0.48, 0.0, +0.43))
    m.add_lathe("highland_timber", [(0.0, 0.0), (0.15, 0.0), (0.19, 0.34), (0.17, 0.34), (0.14, 0.04), (0.0, 0.04)], n_seg=16, offset=(tx - 0.18, 0.0, +0.08))

    col = build_convex_box_collider((2.08, 1.48, 1.06), y0=0.0)
    return SceneNodeSpec("Laitwal_WetDrillAndPotchTable", visual=m, children=[SceneNodeSpec("WetDrillPotchCollider-convcolonly", collider=col)])


def build_10_twins_split_horn_and_sulfur_set() -> SceneNodeSpec:
    """10. TwinsGodshearth_SplitHornAndSulfurSet: Basalt Shrine of the Split Horn (1.6x1.6x2.3m) w/ 4%-bond tallies & horns + sulfur/wax/hearthseed pallet."""
    m = MultiMatMeshBuilder("TwinsGodshearth_SplitHornAndSulfurSet")
    # Basalt Shrine of the Split Horn centered at x = -0.38, z = 0.0 (shrine footprint 1.56 x 1.56 m, apex y = 2.30 m)
    sx = -0.38
    m.add_box("basalt_dark", (1.56, 0.24, 1.56), (sx, 0.12, 0.0))
    m.add_box("basalt_dark", (1.26, 0.28, 1.26), (sx, 0.38, 0.0))
    m.add_box("mani_slate_script", (1.02, 0.48, 1.02), (sx, 0.76, 0.0))
    m.add_box("basalt_dark", (1.12, 0.10, 1.12), (sx, 1.05, 0.0))
    # Central basalt brazier-pillar & monumental Twin Split Horns sweeping up to y = 2.30 m!
    m.add_lathe(
        "basalt_dark",
        [(0.0, 1.10), (0.34, 1.10), (0.28, 1.46), (0.36, 1.56), (0.0, 1.56)],
        n_seg=8,
        smooth_radial=False,
        offset=(sx, 0.0, 0.0),
    )
    for sgn in (-1.0, +1.0):
        horn_pts = [
            (sx + 0.08 * sgn, 1.52, 0.0),
            (sx + 0.26 * sgn, 1.72, +0.02),
            (sx + 0.42 * sgn, 1.98, +0.04),
            (sx + 0.34 * sgn, 2.28, +0.02),
        ]
        radii = [0.11, 0.085, 0.055, 0.018]
        for hi in range(len(horn_pts) - 1):
            m.add_tube_between("dark_split_horn", horn_pts[hi], horn_pts[hi + 1], radii[hi], radii[hi + 1], n_seg=14)
        # Gilt bronze bond-band clasping horn base
        m.add_torus("brushed_brass", 0.115, 0.016, n_maj=16, n_min=8, rot=_rot_z(-0.45 * sgn), offset=horn_pts[0])

    # Heaped Matched 4%-Bond Notched Wooden/Bone Tallies & Smaller Votive Horns around Shrine Ledge (y = 1.10 m)
    rng = np.random.default_rng(1010)
    for ti in range(22):
        ang = ti * TAU / 22.0
        rad = float(rng.uniform(0.34, 0.48))
        tx_t = sx + rad * math.sin(ang)
        tz_t = rad * math.cos(ang)
        m.add_box(
            "bone_tally" if ti % 2 == 0 else "highland_timber",
            (0.035, 0.22, 0.018),
            (tx_t, 1.18, tz_t),
            rot=_rot_y(ang) @ _rot_x(0.45),
        )
    for vh_a in (0.4, 1.9, 3.5, 5.0):
        vx_h = sx + 0.52 * math.sin(vh_a)
        vz_h = 0.52 * math.cos(vh_a)
        m.add_tube_between("dark_split_horn", (vx_h, 0.54, vz_h), (vx_h + 0.08 * math.sin(vh_a), 0.82, vz_h + 0.08 * math.cos(vh_a)), 0.042, 0.012, n_seg=10)

    # Flanking Godshearth Cargo Pallet at x = +0.78, z = +0.06 (0.76 x 1.18 m timber pallet):
    # Stacked Cast Yellow Godshearth Sulfur Loaves + Hearth-Wax Cakes + Wax-Sealed Dalab Hearthseed Cask!
    px, pz = +0.78, +0.06
    m.add_box("highland_timber", (0.76, 0.09, 1.18), (px, 0.045, pz))
    # 6 Cast Trapezoidal Yellow Godshearth Sulfur Loaves (3x2 pyramid stack at front of pallet)
    for row_s, sy_s, cnt_s in ((0, 0.15, 3), (1, 0.27, 2), (2, 0.39, 1)):
        for ci_s in range(cnt_s):
            lx_s = px - 0.16 * (cnt_s - 1) * 0.5 + ci_s * 0.17
            m.add_box("godshearth_sulfur", (0.15, 0.11, 0.30), (lx_s, sy_s, pz + 0.32))
    # Stack of Round Golden Hearth-Wax Cakes in middle of pallet
    for wi, (wx_o, wz_o, wy_o) in enumerate(((-0.12, -0.02, 0.13), (+0.14, -0.02, 0.13), (0.01, -0.02, 0.22), (0.01, -0.02, 0.31))):
        m.add_cylinder("hearth_wax", 0.115, 0.108, 0.085, n_seg=18, center=(px + wx_o, wy_o, pz + wz_o))
    # Heavy Iron-Hooped & Crimson-Wax-Sealed Dalab 'Hearthseed' Cask at rear of pallet (y = 0.09 .. 0.69 m)
    cx_k, cz_k = px, pz - 0.34
    m.add_lathe(
        "highland_timber",
        [(0.0, 0.09), (0.19, 0.09), (0.23, 0.28), (0.23, 0.48), (0.19, 0.67), (0.0, 0.67)],
        n_seg=20,
        offset=(cx_k, 0.0, cz_k),
    )
    for hy_k in (0.15, 0.32, 0.46, 0.61):
        hr_k = 0.205 if hy_k in (0.15, 0.61) else 0.235
        m.add_annulus("wrought_iron", hr_k - 0.008, hr_k + 0.008, hy_k - 0.014, hy_k + 0.014, n_seg=20, offset=(cx_k, 0.0, cz_k))
    # Thick Crimson Dalab Wax Bung Seal on top & side of Hearthseed Cask
    m.add_cylinder("cinnabar_seal_wax", 0.095, 0.085, 0.024, n_seg=16, center=(cx_k, 0.68, cz_k))
    m.add_cylinder("cinnabar_seal_wax", 0.045, 0.045, 0.020, n_seg=14, axis="x", center=(cx_k + 0.23, 0.39, cz_k))

    col_shrine = build_convex_box_collider((1.56, 2.28, 1.56), y0=0.0, cx=sx, cz=0.0)
    col_pallet = build_convex_box_collider((0.76, 0.70, 1.18), y0=0.0, cx=px, cz=pz)
    return SceneNodeSpec(
        "TwinsGodshearth_SplitHornAndSulfurSet",
        visual=m,
        children=[
            SceneNodeSpec("SplitHornShrineCollider-convcolonly", collider=col_shrine),
            SceneNodeSpec("GodshearthPalletCollider-convcolonly", collider=col_pallet),
        ],
    )


# ==============================================================================
# 5. MULTI-ROOT BINARY GLTF 2.0 (.GLB) EXPORTER & METRIC VERIFIER
# ==============================================================================

def export_trailside_kit_glb(
    out_path: Path,
    root_specs: List[SceneNodeSpec],
    atlases_jpg: Tuple[bytes, bytes, bytes, bytes, bytes, bytes],
) -> Tuple[int, int, List[Tuple[str, int, np.ndarray, np.ndarray]]]:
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
        "atlas_minerals_albedo", "atlas_minerals_orm", "atlas_minerals_normal",
        "atlas_organics_albedo", "atlas_organics_orm", "atlas_organics_normal",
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
        _atlas_mat("mat_atlas_minerals", 0),
        _atlas_mat("mat_atlas_organics", 1),
        {
            "name": "mat_chalcedony_band",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "emissiveFactor": [0.04, 0.09, 0.14],
            "pbrMetallicRoughness": {"baseColorFactor": [0.62, 0.82, 0.95, 0.86], "metallicFactor": 0.08, "roughnessFactor": 0.14},
        },
        {
            "name": "mat_amethyst_crystal",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "emissiveFactor": [0.09, 0.03, 0.15],
            "pbrMetallicRoughness": {"baseColorFactor": [0.50, 0.20, 0.78, 0.88], "metallicFactor": 0.14, "roughnessFactor": 0.08},
        },
        {
            "name": "mat_moonglass_irid",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "emissiveFactor": [0.34, 0.48, 0.66],
            "pbrMetallicRoughness": {"baseColorFactor": [0.80, 0.90, 0.99, 0.85], "metallicFactor": 0.10, "roughnessFactor": 0.12},
        },
        {
            "name": "mat_tarn_water",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {"baseColorFactor": [0.14, 0.38, 0.46, 0.62], "metallicFactor": 0.05, "roughnessFactor": 0.04},
        },
        {
            "name": "mat_vitriol_liquor",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "emissiveFactor": [0.02, 0.10, 0.20],
            "pbrMetallicRoughness": {"baseColorFactor": [0.06, 0.54, 0.90, 0.78], "metallicFactor": 0.08, "roughnessFactor": 0.06},
        },
        {
            "name": "mat_flame_amber",
            "emissiveFactor": [1.35, 0.68, 0.12],
            "pbrMetallicRoughness": {"baseColorFactor": [1.0, 0.76, 0.22, 1.0], "metallicFactor": 0.10, "roughnessFactor": 0.18},
        },
        {
            "name": "mat_lamp_cobalt",
            "emissiveFactor": [0.12, 0.38, 1.25],
            "pbrMetallicRoughness": {"baseColorFactor": [0.18, 0.46, 0.98, 1.0], "metallicFactor": 0.10, "roughnessFactor": 0.16},
        },
        {
            "name": "mat_lamp_emerald",
            "emissiveFactor": [0.10, 1.15, 0.42],
            "pbrMetallicRoughness": {"baseColorFactor": [0.16, 0.92, 0.46, 1.0], "metallicFactor": 0.10, "roughnessFactor": 0.16},
        },
        {
            "name": "mat_lamp_cinnabar",
            "emissiveFactor": [1.25, 0.16, 0.10],
            "pbrMetallicRoughness": {"baseColorFactor": [0.96, 0.22, 0.16, 1.0], "metallicFactor": 0.10, "roughnessFactor": 0.16},
        },
        {
            "name": "mat_lamp_pearl",
            "emissiveFactor": [0.95, 0.94, 0.88],
            "pbrMetallicRoughness": {"baseColorFactor": [0.98, 0.97, 0.93, 1.0], "metallicFactor": 0.10, "roughnessFactor": 0.16},
        },
    ]
    mat_index_map = {m["name"]: i for i, m in enumerate(materials_list)}

    meshes: List[Dict[str, Any]] = []
    nodes: List[Dict[str, Any]] = []
    total_tris = 0
    per_assembly_stats: List[Tuple[str, int, np.ndarray, np.ndarray]] = []

    def _emit_node(spec: SceneNodeSpec, acc_pts: List[np.ndarray], parent_pos: np.ndarray) -> Tuple[int, int]:
        nonlocal total_tris
        node_idx = len(nodes)
        w_pos = parent_pos + np.asarray(spec.translation, dtype=np.float32)
        nd: Dict[str, Any] = {
            "name": spec.name,
            "translation": [round(float(c), 5) for c in spec.translation],
        }
        nodes.append(nd)
        sub_tris = 0

        if spec.visual is not None:
            prims = spec.visual.compile_primitives()
            if prims:
                g_prims: List[Dict[str, Any]] = []
                for p in prims:
                    pos: np.ndarray = p["pos"]
                    idx: np.ndarray = p["idx"]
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
                    nt = len(idx) // 3
                    total_tris += nt
                    sub_tris += nt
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
            nt = len(col["idx"]) // 3
            total_tris += nt
            sub_tris += nt
            m_idx = len(meshes)
            meshes.append({
                "name": f"{spec.name}Mesh",
                "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm}, "indices": a_idx, "mode": 4}],
            })
            nd["mesh"] = m_idx

        if spec.children:
            ch_indices: List[int] = []
            for ch in spec.children:
                ci, ct = _emit_node(ch, acc_pts, w_pos)
                ch_indices.append(ci)
                sub_tris += ct
            nd["children"] = ch_indices
        return node_idx, sub_tris

    root_indices: List[int] = []
    for rspec in root_specs:
        pts_list: List[np.ndarray] = []
        r_idx, r_tris = _emit_node(rspec, pts_list, np.zeros(3, dtype=np.float32))
        root_indices.append(r_idx)
        all_pts = np.vstack(pts_list)
        per_assembly_stats.append((rspec.name, r_tris, all_pts.min(axis=0), all_pts.max(axis=0)))

    gltf_dict = {
        "asset": {"version": "2.0", "generator": "Krator Wave 4 build_xanadu_oidong_trailside_kit.py"},
        "scene": 0,
        "scenes": [{"name": "XanaduOidongTrailsideKit", "nodes": root_indices}],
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

    return total_tris, total_len, per_assembly_stats


def main() -> None:
    print("=== Building Wave 4 Xanadu, Oidong & Mara Glazier Open-World Trailside Kit ===")
    atlases_jpg = synthesize_trailside_atlases()

    builders = [
        build_01_singing_gjar_wind_harp(),
        build_02_fellgang_vug_shrine(),
        build_03_veincamp_coppersalt_trough(),
        build_04_oidong_zen_triad_and_mani_wall(),
        build_05_oidong_courier_relay_stele(),
        build_06_darling_paper_drying_boards(),
        build_07_longsong_quiet_vault_stele(),
        build_08_laitwal_vein_register_and_moonglass_lamp(),
        build_09_laitwal_wet_drill_and_potch_table(),
        build_10_twins_split_horn_and_sulfur_set(),
    ]

    total_tris, total_bytes, stats = export_trailside_kit_glb(OUT_GLB_PATH, builders, atlases_jpg)
    mib = total_bytes / (1024.0 * 1024.0)

    print(f"\n{'#':>2} | {'Root Assembly Name':<40} | {'Tris':>6} | {'Size W x D x H (m)':<22} | {'Y Range (m)':<18}")
    print("-" * 102)
    failures: List[str] = []
    for idx, (nm, tris, bmin, bmax) in enumerate(stats, 1):
        span = bmax - bmin
        print(
            f"{idx:>2} | {nm:<40} | {tris:>6,d} | "
            f"{span[0]:5.2f} x {span[2]:4.2f} x {span[1]:4.2f} m | [{bmin[1]:+6.3f}, {bmax[1]:+6.3f}]"
        )
        if abs(bmin[1]) > 0.025:
            failures.append(f"{nm} base y_min={bmin[1]:.3f} deviates from y=0.000 m!")

    print("-" * 102)
    print(f"[GLB] {OUT_GLB_PATH.relative_to(REPO_ROOT).as_posix()} -> {total_tris:,d} total triangles, {mib:.3f} MiB (limit <= 3.500 MiB)")
    if mib > 3.50:
        failures.append(f"GLB size {mib:.3f} MiB exceeds 3.50 MiB budget!")
    if len(stats) != 10:
        failures.append(f"Expected 10 root assemblies, got {len(stats)}!")

    if failures:
        for msg in failures:
            print(f"[FAIL] {msg}")
        raise AssertionError("; ".join(failures))
    print("[OK] All 10 Open-World Trailside Assemblies generated cleanly!")


if __name__ == "__main__":
    main()
