#!/usr/bin/env python3
"""
Procedural Open-World Setpiece & Hazard Assembly Generator — Tier 4
(Broad Jimjam, Ardent/Free Clans, The Cut/Dilihan, Catch/Bowl, SE Outer Wall, Outlaws & Stalker Range)

Outputs a single multi-root binary glTF 2.0 (.glb) <= 4.0 MiB (1.0 unit = 1.00 m, +Y up, y = 0.000 m base):
  godot/data/frontier/frontier_trailside_setpieces.glb

Contains all 20 named root assemblies at local origin [0, 0, 0] with -convcolonly static colliders:
   1. Jimjam_HanduBoundaryAndVeilGnomon
   2. Cut_HyperbambooCampSet
   3. PortVisas_BreachedCraneAndListeningHorn
   4. Ardent_TolboothDuelingRing
   5. Ardent_PeatCruachAndTinBuddle
   6. Vaktberg_ScreamerAbatisAndHorn
   7. FreeClans_NineClanBoundaryPillar
   8. Catch_BittaAshBoilingHearth
   9. Godsgate_FourTongueRimeShrine
  10. WhiteGills_CoreArchiveAndBloomery
  11. Twins_HallOfTallyMarksCistern
  12. Twins_MudKettleAndLookoutBasins
  13. Dasri_BowlBeastBreakingCorral
  14. SEWall_GateBellFoghornCache
  15. SEWall_MirrorSlumpAndSeismoVault
  16. SEWall_CopperVeinFrozenStalker
  17. Outlaws_BrokenCountAndSaltThirsters
  18. Outlaws_GlassEatersAndTinSkulls
  19. StalkerGate_KeptWayhouseAndTank
  20. Frontier_RangersLastCairnAndSillStones

All carved/stencilled inscriptions use canonical Krator scripts from lore/tongues-of-krator.html
(Jamtokku syllabic blocks, Xanadui Tocharian sound-grid, Izani monumental strokes, Yuni Ranger
hyperboloid/Tiebele stencils, Dasri Himyaritic/chevron marks, and Ardent Urnes/Borjgali motifs —
zero English text or Label3D nodes).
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
OUT_GLB_PATH = REPO_ROOT / "godot" / "data" / "frontier" / "frontier_trailside_setpieces.glb"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. CANONICAL KRATOR SCRIPT & EMBLEM RASTERIZERS (lore/tongues-of-krator.html)
# ==============================================================================

JAMTOKKU_LJ: Dict[str, str] = {
    "a": "M29 13 Q9 6 8 22 Q8 35 20 34 Q30 32 30 18 Q30 30 34 35",
    "e": "M10 22 Q32 22 30 14 Q24 6 14 10 Q6 16 8 26 Q12 36 30 32",
    "o": "M20 8 Q6 8 7 22 Q8 35 20 35 Q32 35 33 22 Q33 9 21 9",
    "t": "M8 15 Q20 11 32 15 M20 7 Q16 26 20 33 Q26 38 32 30",
    "k": "M11 4 Q10 22 11 36 M30 12 Q16 20 12 24 Q24 26 32 36",
    "s": "M30 10 Q18 4 12 12 Q8 20 20 22 Q32 24 28 32 Q22 40 8 32",
    "n": "M10 34 Q10 14 20 14 Q30 14 30 34",
    "r": "M11 34 Q10 19 13 16 Q21 10 31 16",
}

XAN_GLYPHS: List[str] = [
    "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38",
    "M6 64 L26 22 L50 64 M18 22 L36 22",
    "M10 22 L46 22 M28 22 L28 50 Q28 62 40 62",
    "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
    "M28 22 Q8 22 8 42 Q8 62 28 62 Q48 62 48 42 Q48 22 28 22",
    "M6 62 L26 22 L48 62 M14 46 L40 46",
]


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
            for s in range(1, 9):
                t = s / 8.0
                omt = 1.0 - t
                cur.append((
                    tx + (omt * omt * cx + 2.0 * omt * t * qx + t * t * ex) * sc,
                    ty + (omt * omt * cy + 2.0 * omt * t * qy + t * t * ey) * sc,
                ))
            cx, cy = ex, ey
            i += 5
        else:
            i += 1
    if len(cur) >= 2:
        strokes.append(cur)
    return strokes


def _draw_three_wheels(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float, col: int = 240, w: int = 3) -> None:
    for k, sp in enumerate((8, 7, 13)):
        a = -0.5 * math.pi + k * TAU / 3.0
        wx, wy = cx + math.cos(a) * r * 0.52, cy + math.sin(a) * r * 0.52
        wr = r * 0.58
        draw.ellipse([wx - wr, wy - wr, wx + wr, wy + wr], outline=col, width=w)
        for s in range(sp):
            ba = s * TAU / sp
            draw.line([(wx, wy), (wx + math.cos(ba) * wr, wy + math.sin(ba) * wr)], fill=col, width=max(1, w - 1))


def _draw_hyperboloid_stencil(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float, col: int = 240, w: int = 3) -> None:
    hh = r * 0.85
    pts_l, pts_r = [], []
    for i in range(17):
        t = -1.0 + 2.0 * i / 16.0
        xw = r * 0.36 * math.sqrt(1.0 + 2.2 * t * t)
        pts_l.append((cx - xw, cy + t * hh))
        pts_r.append((cx + xw, cy + t * hh))
    draw.line(pts_l, fill=col, width=w)
    draw.line(pts_r, fill=col, width=w)
    draw.ellipse([cx - r * 0.68, cy - hh - r * 0.12, cx + r * 0.68, cy - hh + r * 0.12], outline=col, width=w)
    draw.ellipse([cx - r * 0.68, cy + hh - r * 0.12, cx + r * 0.68, cy + hh + r * 0.12], outline=col, width=w)
    for k in range(-2, 3):
        draw.line([(cx + k * r * 0.22, cy - hh), (cx - k * r * 0.22, cy + hh)], fill=col, width=max(1, w - 1))


# ==============================================================================
# 2. SHARED 2x 2048->1024 PBR TEXTURE ATLAS SYNTHESIZER (~0.85 MiB TOTAL)
# ==============================================================================

def _load_lib_map(mat_name: str, filename: str, size: int = 960) -> Optional[np.ndarray]:
    p = MAT_LIB_DIR / mat_name / filename
    if p.is_file() and os.path.getsize(p) > 2048:
        with Image.open(p) as im:
            im = im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS)
            return np.asarray(im, dtype=np.float32) / 255.0
    return None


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


def _make_tileable(arr: np.ndarray, blend_px: int = 64) -> np.ndarray:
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


def _height_to_normal(height: np.ndarray, strength: float = 2.5) -> np.ndarray:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx, ny = -dx, -dy
    nz = np.ones_like(height)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    return np.clip(np.stack([nx * inv * 0.5 + 0.5, ny * inv * 0.5 + 0.5, nz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.5) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([detail_weight, detail_weight, 1.0], dtype=np.float32)
    rx, ry = b[..., 0] + d[..., 0], b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.2, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _place_quadrant_with_gutter(
    atlas_alb: np.ndarray, atlas_orm: np.ndarray, atlas_nrm: np.ndarray,
    qx: int, qy: int, alb: np.ndarray, orm: np.ndarray, nrm: np.ndarray,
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


UV_REGION_SPEC: Dict[str, Tuple[int, int, int, float, float]] = {
    # Atlas 0: Stones, Brick, Marble, Bronze, Copper, Iron & Ancient Hulls
    "granite_ashlar": (0, 0, 0, 0.00, 0.48),
    "basalt_tally": (0, 0, 0, 0.52, 1.00),
    "banded_brick_marble": (0, 1, 0, 0.00, 0.48),
    "white_marble": (0, 1, 0, 0.52, 0.76),
    "four_tongue_script": (0, 1, 0, 0.80, 1.00),
    "cast_bronze_patina": (0, 0, 1, 0.00, 0.48),
    "copper_handu_plate": (0, 0, 1, 0.52, 0.76),
    "clan_march_bronze": (0, 0, 1, 0.80, 1.00),
    "riveted_iron_rust": (0, 1, 1, 0.00, 0.48),
    "ancient_fuselage": (0, 1, 1, 0.52, 0.76),
    "wayhouse_stencil_board": (0, 1, 1, 0.80, 1.00),
    # Atlas 1: Timber, Hyperbamboo, Peat, Thatch, Mudbrick/Sinter, Ash/Salt, Canvas & Melons
    "weathered_larch": (1, 0, 0, 0.00, 0.48),
    "hyperbamboo_culm": (1, 0, 0, 0.52, 1.00),
    "thatch_frostoat": (1, 1, 0, 0.00, 0.48),
    "peat_turf_cruach": (1, 1, 0, 0.52, 1.00),
    "mudbrick_sinter": (1, 0, 1, 0.00, 0.48),
    "wood_ash_salt": (1, 0, 1, 0.52, 1.00),
    "oilskin_canvas_rope": (1, 1, 1, 0.00, 0.48),
    "measure_melon_rind": (1, 1, 1, 0.52, 0.76),
    "machine_wax_horn": (1, 1, 1, 0.80, 1.00),
    # Dedicated translucent / emissive materials
    "rime_aufeis": (-1, 0, 0, 0.0, 1.0),
    "brackish_water": (-1, 0, 0, 0.0, 1.0),
    "mud_kettle": (-1, 0, 0, 0.0, 1.0),
    "ancient_optics": (-1, 0, 0, 0.0, 1.0),
    "ember_glow": (-1, 0, 0, 0.0, 1.0),
}

REGION_TO_MAT: Dict[str, str] = {
    k: (f"mat_{k}" if spec[0] < 0 else ("mat_atlas_minerals" if spec[0] == 0 else "mat_atlas_organics"))
    for k, spec in UV_REGION_SPEC.items()
}


def _encode_jpg_1024(arr2048: np.ndarray, quality: int = 86) -> bytes:
    u8 = np.clip(arr2048 * 255.0 + 0.5, 0.0, 255.0).astype(np.uint8)
    im = Image.fromarray(u8, mode="RGB").resize((1024, 1024), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, optimize=True)
    return buf.getvalue()


def synthesize_frontier_atlases() -> Tuple[bytes, bytes, bytes, bytes, bytes, bytes]:
    S = 960
    print("[PBR] Synthesizing shared 2048->1024 Frontier Setpieces PBR atlases ...")

    def _safe_rgb(mat: str, fn: str, default: float) -> np.ndarray:
        m = _load_lib_map(mat, fn, S)
        return _make_tileable(m) if m is not None else np.full((S, S, 3), default, np.float32)

    def _safe_nrm(mat: str, fn: str) -> np.ndarray:
        m = _load_lib_map(mat, fn, S)
        return _make_tileable(m) if m is not None else np.dstack([np.full((S, S), 0.5), np.full((S, S), 0.5), np.ones((S, S))]).astype(np.float32)

    tuff_alb, tuff_nrm = _safe_rgb("stone.tuff.hewn", "albedo.jpg", 0.50), _safe_nrm("stone.tuff.hewn", "normal.jpg")
    basalt_alb, basalt_nrm = _safe_rgb("stone.basalt.polished", "albedo.jpg", 0.18), _safe_nrm("stone.basalt.polished", "normal.jpg")
    slate_alb, slate_nrm = _safe_rgb("wall.slate.coursed", "albedo.jpg", 0.24), _safe_nrm("wall.slate.coursed", "normal.jpg")
    steel_alb, steel_nrm = _safe_rgb("metal.steel.hammered", "albedo.jpg", 0.40), _safe_nrm("metal.steel.hammered", "normal.jpg")
    paktong_alb, paktong_nrm = _safe_rgb("metal.paktong.brushed", "albedo.jpg", 0.68), _safe_nrm("metal.paktong.brushed", "normal.jpg")
    planks_alb, planks_nrm = _safe_rgb("wood.weathered_brown_planks", "albedo.jpg", 0.36), _safe_nrm("wood.weathered_brown_planks", "normal.jpg")
    bamboo_alb, bamboo_nrm = _safe_rgb("wood.bamboo001c", "albedo.jpg", 0.58), _safe_nrm("wood.bamboo001c", "normal.jpg")
    straw_alb, straw_nrm = _safe_rgb("straw.plaited", "albedo.jpg", 0.62), _safe_nrm("straw.plaited", "normal.jpg")
    sulph_alb, sulph_nrm = _safe_rgb("bark.sulphur.porous", "albedo.jpg", 0.70), _safe_nrm("bark.sulphur.porous", "normal.jpg")
    horn_alb, horn_nrm = _safe_rgb("bone.horn", "albedo.jpg", 0.26), _safe_nrm("bone.horn", "normal.jpg")

    fbm1 = _periodic_fbm(S, [2, 4, 8, 16], [0.45, 0.28, 0.17, 0.10], seed=701)
    fbm2 = _periodic_fbm(S, [3, 6, 12, 24], [0.42, 0.30, 0.18, 0.10], seed=709)
    fbm_fine = _periodic_fbm(S, [8, 16, 32, 48], [0.38, 0.28, 0.20, 0.14], seed=727)
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S

    # --- ATLAS 0 ---
    a0_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    a0_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    a0_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # A0 Q0: granite_ashlar [0..0.48] + basalt_tally [0.52..1.00]
    tl = tuff_alb.mean(axis=-1)
    lich = np.clip((fbm2 - 0.58) * 3.5, 0.0, 1.0)
    q0_alb = np.stack([0.46 + 0.18 * (tl - 0.5), 0.45 + 0.18 * (tl - 0.5), 0.43 + 0.16 * (tl - 0.5)], axis=-1)
    q0_alb = q0_alb * (1.0 - 0.55 * lich[..., None]) + np.array([0.42, 0.48, 0.30], np.float32) * (0.55 * lich[..., None])
    q0_rgh = np.clip(0.68 + 0.18 * fbm1, 0.45, 0.92)
    q0_met = np.full((S, S), 0.02, np.float32)
    q0_ao = np.clip(0.92 - 0.20 * fbm_fine, 0.58, 1.0)
    q0_h = 0.26 * fbm1

    r_bt = int(0.52 * S)
    sh_bt = S - r_bt
    bl = basalt_alb[r_bt:].mean(axis=-1)
    bs_base = np.stack([0.14 + 0.09 * bl, 0.14 + 0.09 * bl, 0.16 + 0.10 * bl], axis=-1)
    t_img = Image.new("L", (S, sh_bt), 0)
    tdraw = ImageDraw.Draw(t_img)
    for row_i in range(5):
        y0_t = 24 + row_i * (sh_bt // 5)
        y1_t = y0_t + (sh_bt // 5) - 28
        for grp in range(8):
            gx0 = 28 + grp * ((S - 56) // 8)
            for s_i in range(4):
                tdraw.line([(gx0 + s_i * 18, y0_t), (gx0 + s_i * 18 - 3, y1_t)], fill=230, width=3)
            tdraw.line([(gx0 - 6, y1_t - 6), (gx0 + 62, y0_t + 6)], fill=245, width=3)
    t_etch = np.asarray(t_img.filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    q0_alb[r_bt:] = bs_base * (1.0 - 0.72 * t_etch[..., None]) + np.array([0.66, 0.65, 0.62], np.float32) * (0.72 * t_etch[..., None])
    q0_rgh[r_bt:] = 0.50 + 0.32 * t_etch
    q0_ao[r_bt:] = 0.92 - 0.35 * t_etch
    q0_h[r_bt:] = 0.16 * bl - 0.55 * t_etch
    q0_nrm = _blend_normals(_height_to_normal(q0_h, 2.6), tuff_nrm, 0.42)
    q0_nrm[r_bt:] = _blend_normals(_height_to_normal(q0_h[r_bt:], 2.8), basalt_nrm[r_bt:], 0.40)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 0, np.clip(q0_alb, 0, 1), np.stack([q0_ao, q0_rgh, q0_met], -1), q0_nrm)

    # A0 Q1: banded_brick_marble [0..0.48] + white_marble [0.52..0.76] + four_tongue_script [0.80..1.00]
    course = (yy * 18.0) % 1.0
    mortar = ((course < 0.11) | (((xx * 8.0 + (np.floor(yy * 18.0) % 2) * 0.5) % 1.0) < 0.06)).astype(np.float32)
    yel_band = (((np.floor(yy * 18.0) % 5) == 2)).astype(np.float32)
    brk_red = np.stack([0.62 + 0.10 * fbm1, 0.21 + 0.06 * fbm2, 0.16 + 0.05 * fbm1], axis=-1)
    brk_yel = np.stack([0.82 + 0.08 * fbm1, 0.62 + 0.08 * fbm2, 0.24 + 0.05 * fbm1], axis=-1)
    q1_alb = brk_red * (1.0 - yel_band[..., None]) + brk_yel * yel_band[..., None]
    q1_alb = q1_alb * (1.0 - 0.78 * mortar[..., None]) + np.array([0.84, 0.80, 0.72], np.float32) * (0.78 * mortar[..., None])
    q1_rgh = np.clip(0.72 + 0.14 * fbm2, 0.50, 0.92)
    q1_met = np.full((S, S), 0.01, np.float32)
    q1_ao = np.clip(0.94 - 0.28 * mortar - 0.12 * fbm_fine, 0.55, 1.0)
    q1_h = 0.24 * fbm2 - 0.35 * mortar

    r_wm0, r_wm1 = int(0.52 * S), int(0.76 * S)
    vein = np.abs(np.sin(TAU * (xx * 2.0 + 0.35 * fbm1[r_wm0:r_wm1])))
    vein_m = np.clip(1.0 - vein * 5.0, 0.0, 1.0)
    q1_alb[r_wm0:r_wm1] = np.stack([0.92 - 0.14 * vein_m, 0.90 - 0.14 * vein_m, 0.86 - 0.12 * vein_m], axis=-1)
    q1_rgh[r_wm0:r_wm1] = 0.32 + 0.18 * vein_m
    q1_ao[r_wm0:r_wm1] = 0.96 - 0.08 * vein_m
    q1_h[r_wm0:r_wm1] = 0.08 * fbm_fine[r_wm0:r_wm1]

    r_ft = int(0.80 * S)
    sh_ft = S - r_ft
    ft_img = Image.new("L", (S, sh_ft), 0)
    fdraw = ImageDraw.Draw(ft_img)
    fdraw.rectangle([12, 10, S - 12, sh_ft - 10], outline=210, width=3)
    # 4-Tongue multilingual inscription & Hum concentric contour rings
    _draw_three_wheels(fdraw, 95.0, sh_ft * 0.5, 52.0, col=245, w=3)
    for gi, gd in enumerate(XAN_GLYPHS):
        for st in _sample_svg_path(gd, 185.0 + gi * 72.0, 22.0, 1.45):
            fdraw.line(st, fill=240, width=3)
    _draw_hyperboloid_stencil(fdraw, 700.0, sh_ft * 0.5, 54.0, col=245, w=3)
    for cr in (22, 38, 54, 70):
        fdraw.ellipse([855 - cr, sh_ft * 0.5 - cr, 855 + cr, sh_ft * 0.5 + cr], outline=235, width=3)
    ft_etch = np.asarray(ft_img.filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    sl_f = slate_alb[r_ft:].mean(axis=-1)
    q1_alb[r_ft:] = np.stack([0.28 + 0.14 * sl_f, 0.28 + 0.14 * sl_f, 0.27 + 0.13 * sl_f], axis=-1) * (1.0 - 0.75 * ft_etch[..., None]) + np.array([0.86, 0.83, 0.76], np.float32) * (0.75 * ft_etch[..., None])
    q1_rgh[r_ft:] = 0.48 + 0.30 * ft_etch
    q1_ao[r_ft:] = 0.94 - 0.36 * ft_etch
    q1_h[r_ft:] = 0.14 * sl_f - 0.55 * ft_etch
    q1_nrm = _blend_normals(_height_to_normal(q1_h, 2.5), slate_nrm, 0.35)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 0, np.clip(q1_alb, 0, 1), np.stack([q1_ao, q1_rgh, q1_met], -1), q1_nrm)

    # A0 Q2: cast_bronze_patina [0..0.48] + copper_handu_plate [0.52..0.76] + clan_march_bronze [0.80..1.00]
    pk = paktong_alb.mean(axis=-1)
    vdg = np.clip((fbm2 - 0.56) * 3.6, 0.0, 1.0)
    brz = np.stack([0.72 * pk + 0.16, 0.52 * pk + 0.10, 0.22 * pk + 0.05], axis=-1)
    q2_alb = brz * (1.0 - 0.72 * vdg[..., None]) + np.array([0.22, 0.52, 0.44], np.float32) * (0.72 * vdg[..., None])
    q2_rgh = np.clip(0.32 + 0.42 * vdg + 0.10 * fbm_fine, 0.22, 0.88)
    q2_met = np.clip(0.86 - 0.58 * vdg, 0.18, 0.92)
    q2_ao = np.clip(0.94 - 0.22 * vdg, 0.60, 1.0)
    q2_h = 0.20 * fbm_fine - 0.18 * vdg

    r_cp0, r_cp1 = int(0.52 * S), int(0.76 * S)
    sh_cp = r_cp1 - r_cp0
    cp_img = Image.new("L", (S, sh_cp), 0)
    cdraw = ImageDraw.Draw(cp_img)
    cdraw.rectangle([14, 12, S - 14, sh_cp - 12], outline=240, width=4)
    _draw_three_wheels(cdraw, 96.0, sh_cp * 0.5, 62.0, col=250, w=3)
    jkeys = list(JAMTOKKU_LJ.keys())
    for r_i in range(2):
        for c_i in range(8):
            bx = 196.0 + c_i * 90.0
            by = 22.0 + r_i * 96.0
            cdraw.rounded_rectangle([bx, by, bx + 74, by + 78], radius=10, outline=225, width=2)
            for st in _sample_svg_path(JAMTOKKU_LJ[jkeys[(r_i * 5 + c_i) % len(jkeys)]], bx + 12, by + 12, 1.35):
                cdraw.line(st, fill=245, width=3)
    cp_etch = np.asarray(cp_img.filter(ImageFilter.GaussianBlur(0.4)), np.float32) / 255.0
    cop = np.stack([0.78 + 0.08 * fbm1[r_cp0:r_cp1], 0.44 + 0.06 * fbm2[r_cp0:r_cp1], 0.24 + 0.04 * fbm1[r_cp0:r_cp1]], axis=-1)
    q2_alb[r_cp0:r_cp1] = cop * (1.0 - 0.65 * cp_etch[..., None]) + np.array([0.18, 0.36, 0.32], np.float32) * (0.65 * cp_etch[..., None])
    q2_rgh[r_cp0:r_cp1] = 0.26 + 0.38 * cp_etch
    q2_met[r_cp0:r_cp1] = 0.88 - 0.45 * cp_etch
    q2_ao[r_cp0:r_cp1] = 0.96 - 0.32 * cp_etch
    q2_h[r_cp0:r_cp1] = -0.45 * cp_etch

    r_cm = int(0.80 * S)
    sh_cm = S - r_cm
    cm_img = Image.new("L", (S, sh_cm), 0)
    mdraw = ImageDraw.Draw(cm_img)
    for d_i in range(3):
        cx_m = 160.0 + d_i * 320.0
        cy_m = sh_cm * 0.5
        mdraw.ellipse([cx_m - 72, cy_m - 72, cx_m + 72, cy_m + 72], outline=245, width=5)
        for sw in range(7):
            sa = sw * TAU / 7.0
            mdraw.arc([cx_m + math.cos(sa) * 24 - 28, cy_m + math.sin(sa) * 24 - 28, cx_m + math.cos(sa) * 24 + 28, cy_m + math.sin(sa) * 24 + 28], int(math.degrees(sa)), int(math.degrees(sa) + 125), fill=240, width=4)
    cm_etch = np.asarray(cm_img.filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    q2_alb[r_cm:] = np.stack([0.74 * pk[r_cm:] + 0.14, 0.55 * pk[r_cm:] + 0.10, 0.24 * pk[r_cm:] + 0.05], axis=-1) * (1.0 + 0.22 * cm_etch[..., None])
    q2_rgh[r_cm:] = 0.28 + 0.20 * (1.0 - cm_etch)
    q2_met[r_cm:] = 0.88
    q2_ao[r_cm:] = 0.92 - 0.25 * (1.0 - cm_etch)
    q2_h[r_cm:] = 0.45 * cm_etch
    q2_nrm = _blend_normals(_height_to_normal(q2_h, 2.4), paktong_nrm, 0.35)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 1, np.clip(q2_alb, 0, 1), np.stack([q2_ao, q2_rgh, q2_met], -1), q2_nrm)

    # A0 Q3: riveted_iron_rust [0..0.48] + ancient_fuselage [0.52..0.76] + wayhouse_stencil_board [0.80..1.00]
    st_l = steel_alb.mean(axis=-1)
    rust = np.clip((fbm1 - 0.50) * 3.2, 0.0, 1.0)
    seam = (((xx * 6.0) % 1.0 < 0.03) | ((yy * 12.0) % 1.0 < 0.04)).astype(np.float32)
    irn = np.stack([0.22 + 0.14 * st_l, 0.22 + 0.14 * st_l, 0.24 + 0.15 * st_l], axis=-1)
    rst_c = np.stack([0.48 + 0.14 * fbm2, 0.22 + 0.08 * fbm1, 0.11 + 0.05 * fbm2], axis=-1)
    q3_alb = irn * (1.0 - 0.75 * rust[..., None]) + rst_c * (0.75 * rust[..., None])
    q3_rgh = np.clip(0.42 + 0.42 * rust, 0.30, 0.92)
    q3_met = np.clip(0.84 - 0.65 * rust, 0.12, 0.90)
    q3_ao = np.clip(0.94 - 0.30 * seam - 0.14 * fbm_fine, 0.52, 1.0)
    q3_h = 0.20 * fbm_fine - 0.35 * seam

    r_af0, r_af1 = int(0.52 * S), int(0.76 * S)
    scorch = np.clip((fbm2[r_af0:r_af1] - 0.58) * 3.5, 0.0, 1.0)
    alu = np.stack([0.74 + 0.10 * st_l[r_af0:r_af1], 0.75 + 0.10 * st_l[r_af0:r_af1], 0.72 + 0.09 * st_l[r_af0:r_af1]], axis=-1)
    stripe_o = ((yy[r_af0:r_af1] > 0.61) & (yy[r_af0:r_af1] < 0.66)).astype(np.float32)[..., None]
    alu = alu * (1.0 - 0.80 * stripe_o) + np.array([0.78, 0.34, 0.14], np.float32) * (0.80 * stripe_o)
    q3_alb[r_af0:r_af1] = alu * (1.0 - 0.65 * scorch[..., None]) + np.array([0.18, 0.17, 0.16], np.float32) * (0.65 * scorch[..., None])
    q3_rgh[r_af0:r_af1] = 0.30 + 0.45 * scorch
    q3_met[r_af0:r_af1] = 0.78 - 0.50 * scorch
    q3_ao[r_af0:r_af1] = 0.94 - 0.20 * scorch
    q3_h[r_af0:r_af1] = 0.14 * fbm_fine[r_af0:r_af1]

    r_ws = int(0.80 * S)
    sh_ws = S - r_ws
    ws_img = Image.new("L", (S, sh_ws), 0)
    wdraw = ImageDraw.Draw(ws_img)
    wdraw.rectangle([16, 12, S - 16, sh_ws - 12], outline=240, width=4)
    _draw_hyperboloid_stencil(wdraw, 108.0, sh_ws * 0.5, 64.0, col=250, w=4)
    for r_i in range(3):
        ry_s = 36 + r_i * 48
        wdraw.line([(210, ry_s), (620, ry_s)], fill=215, width=3)
        for d_i in range(7 - r_i):
            dx_s = 230 + d_i * 52
            wdraw.rectangle([dx_s, ry_s - 16, dx_s + 28, ry_s - 4], fill=240)
    for ch_i in range(6):
        wdraw.line([(680 + ch_i * 36, 42), (674 + ch_i * 36, sh_ws - 42)], fill=245, width=4)
    ws_st = np.asarray(ws_img, np.float32) / 255.0
    q3_alb[r_ws:] = np.full((sh_ws, S, 3), 0.15, np.float32) * (1.0 - 0.85 * ws_st[..., None]) + np.array([0.92, 0.89, 0.80], np.float32) * (0.85 * ws_st[..., None])
    q3_rgh[r_ws:] = 0.62 + 0.22 * ws_st
    q3_met[r_ws:] = 0.25 * (1.0 - ws_st)
    q3_ao[r_ws:] = 0.94
    q3_h[r_ws:] = 0.08 * ws_st
    q3_nrm = _blend_normals(_height_to_normal(q3_h, 2.5), steel_nrm, 0.40)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 1, np.clip(q3_alb, 0, 1), np.stack([q3_ao, q3_rgh, q3_met], -1), q3_nrm)

    # --- ATLAS 1 ---
    a1_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    a1_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    a1_nrm = np.zeros((2048, 2048, 3), dtype=np.float32)

    # A1 Q0: weathered_larch [0..0.48] + hyperbamboo_culm [0.52..1.00]
    b0_alb = planks_alb * np.array([0.92, 0.84, 0.74], np.float32) * (0.86 + 0.26 * fbm1[..., None])
    b0_rgh = np.clip(0.72 + 0.16 * fbm2, 0.52, 0.94)
    b0_met = np.full((S, S), 0.01, np.float32)
    b0_ao = np.clip(0.92 - 0.22 * fbm_fine, 0.56, 1.0)
    b0_h = 0.26 * fbm2
    r_hb = int(0.52 * S)
    node_ring = (np.abs(((yy[r_hb:] * 14.0) % 1.0) - 0.5) < 0.055).astype(np.float32)
    hb_col = bamboo_alb[r_hb:] * np.array([0.96, 1.02, 0.72], np.float32)
    b0_alb[r_hb:] = hb_col * (1.0 - 0.38 * node_ring[..., None]) + np.array([0.38, 0.34, 0.20], np.float32) * (0.38 * node_ring[..., None])
    b0_rgh[r_hb:] = 0.34 + 0.32 * node_ring
    b0_ao[r_hb:] = 0.94 - 0.26 * node_ring
    b0_h[r_hb:] = 0.16 * fbm_fine[r_hb:] + 0.38 * node_ring
    b0_nrm = _blend_normals(_height_to_normal(b0_h, 2.4), planks_nrm, 0.45)
    b0_nrm[r_hb:] = _blend_normals(_height_to_normal(b0_h[r_hb:], 2.5), bamboo_nrm[r_hb:], 0.42)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 0, np.clip(b0_alb, 0, 1), np.stack([b0_ao, b0_rgh, b0_met], -1), b0_nrm)

    # A1 Q1: thatch_frostoat [0..0.48] + peat_turf_cruach [0.52..1.00]
    b1_alb = straw_alb * np.array([1.02, 0.96, 0.78], np.float32) * (0.88 + 0.24 * fbm2[..., None])
    b1_rgh = np.clip(0.80 + 0.12 * fbm1, 0.65, 0.96)
    b1_met = np.full((S, S), 0.01, np.float32)
    b1_ao = np.clip(0.88 - 0.24 * fbm_fine, 0.52, 1.0)
    b1_h = 0.34 * fbm_fine
    r_pt = int(0.52 * S)
    turf_row = ((yy[r_pt:] * 20.0) % 1.0 < 0.14).astype(np.float32)
    b1_alb[r_pt:] = np.stack([0.19 + 0.08 * fbm1[r_pt:], 0.14 + 0.06 * fbm2[r_pt:], 0.10 + 0.04 * fbm1[r_pt:]], axis=-1) * (1.0 - 0.35 * turf_row[..., None])
    b1_rgh[r_pt:] = 0.88
    b1_ao[r_pt:] = 0.86 - 0.32 * turf_row
    b1_h[r_pt:] = 0.30 * fbm2[r_pt:] - 0.36 * turf_row
    b1_nrm = _blend_normals(_height_to_normal(b1_h, 2.6), straw_nrm, 0.45)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 0, np.clip(b1_alb, 0, 1), np.stack([b1_ao, b1_rgh, b1_met], -1), b1_nrm)

    # A1 Q2: mudbrick_sinter [0..0.48] + wood_ash_salt [0.52..1.00]
    su = sulph_alb.mean(axis=-1)
    b2_alb = np.stack([0.74 + 0.16 * (su - 0.5), 0.56 + 0.14 * (su - 0.5), 0.36 + 0.12 * (su - 0.5)], axis=-1)
    b2_rgh = np.clip(0.76 + 0.16 * fbm1, 0.55, 0.95)
    b2_met = np.full((S, S), 0.01, np.float32)
    b2_ao = np.clip(0.90 - 0.20 * fbm_fine, 0.55, 1.0)
    b2_h = 0.28 * fbm1
    r_as = int(0.52 * S)
    b2_alb[r_as:] = np.stack([0.84 + 0.10 * fbm2[r_as:], 0.83 + 0.10 * fbm1[r_as:], 0.79 + 0.10 * fbm2[r_as:]], axis=-1)
    b2_rgh[r_as:] = 0.82
    b2_ao[r_as:] = 0.92 - 0.18 * fbm_fine[r_as:]
    b2_h[r_as:] = 0.24 * fbm_fine[r_as:]
    b2_nrm = _blend_normals(_height_to_normal(b2_h, 2.5), sulph_nrm, 0.42)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 1, np.clip(b2_alb, 0, 1), np.stack([b2_ao, b2_rgh, b2_met], -1), b2_nrm)

    # A1 Q3: oilskin_canvas_rope [0..0.48] + measure_melon_rind [0.52..0.76] + machine_wax_horn [0.80..1.00]
    weave = 0.5 + 0.25 * np.sin(TAU * xx * 96.0) + 0.25 * np.sin(TAU * yy * 96.0)
    b3_alb = np.stack([0.76 + 0.08 * fbm1, 0.64 + 0.08 * fbm2, 0.44 + 0.06 * fbm1], axis=-1) * (0.90 + 0.16 * weave[..., None])
    b3_rgh = np.clip(0.74 + 0.14 * weave, 0.55, 0.92)
    b3_met = np.full((S, S), 0.01, np.float32)
    b3_ao = np.clip(0.92 - 0.16 * (1.0 - weave), 0.65, 1.0)
    b3_h = 0.20 * weave

    r_mm0, r_mm1 = int(0.52 * S), int(0.76 * S)
    rib = 0.5 + 0.5 * np.cos(TAU * xx * 12.0)
    net = np.clip((fbm_fine[r_mm0:r_mm1] - 0.55) * 3.8, 0.0, 1.0)
    mel = np.stack([0.32 + 0.22 * rib + 0.34 * net, 0.52 + 0.16 * rib + 0.22 * net, 0.20 + 0.08 * rib + 0.18 * net], axis=-1)
    b3_alb[r_mm0:r_mm1] = mel
    b3_rgh[r_mm0:r_mm1] = 0.48 + 0.30 * net
    b3_ao[r_mm0:r_mm1] = 0.88 + 0.10 * rib
    b3_h[r_mm0:r_mm1] = 0.32 * rib + 0.24 * net

    r_mw = int(0.80 * S)
    red_sl = (xx > 0.52).astype(np.float32)
    wax_c = horn_alb[r_mw:] * np.array([1.15, 0.92, 0.58], np.float32)
    red_c = np.stack([0.76 + 0.10 * fbm1[r_mw:], 0.16 + 0.05 * fbm2[r_mw:], 0.13 + 0.04 * fbm1[r_mw:]], axis=-1)
    b3_alb[r_mw:] = wax_c * (1.0 - red_sl[..., None]) + red_c * red_sl[..., None]
    b3_rgh[r_mw:] = 0.36 * (1.0 - red_sl) + 0.78 * red_sl
    b3_ao[r_mw:] = 0.92
    b3_h[r_mw:] = 0.18 * fbm2[r_mw:]
    b3_nrm = _blend_normals(_height_to_normal(b3_h, 2.3), horn_nrm, 0.35)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 1, np.clip(b3_alb, 0, 1), np.stack([b3_ao, b3_rgh, b3_met], -1), b3_nrm)

    return (
        _encode_jpg_1024(a0_alb, 86), _encode_jpg_1024(a0_orm, 85), _encode_jpg_1024(a0_nrm, 86),
        _encode_jpg_1024(a1_alb, 86), _encode_jpg_1024(a1_orm, 85), _encode_jpg_1024(a1_nrm, 86),
    )


# ==============================================================================
# 3. GEOMETRY & COLLIDER BUILDERS (1.0 unit = 1.00 m, +Y up, y_min = 0.000 m)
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


def _basis_from_dir(axis_dir: np.ndarray) -> np.ndarray:
    y_ax = axis_dir.astype(np.float64)
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-8)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-8)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


class MultiMatMeshBuilder:
    def __init__(self, name: str) -> None:
        self.name = name
        self._pos: Dict[str, List[np.ndarray]] = {}
        self._nrm: Dict[str, List[np.ndarray]] = {}
        self._uv: Dict[str, List[np.ndarray]] = {}
        self._idx: Dict[str, List[np.ndarray]] = {}
        self._vcount: Dict[str, int] = {}

    def add_raw(
        self, region: str, pos: np.ndarray, nrm: np.ndarray, uv01: np.ndarray, idx: np.ndarray,
        rot: Optional[np.ndarray] = None, offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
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
        self, region: str, profile_ra: List[Tuple[float, float]], n_seg: int = 16, axis: str = "y",
        u_panels: int = 2, v_panels: int = 1, smooth_radial: bool = True, smooth_profile: bool = False,
        theta0: float = 0.0, theta1: float = TAU, rot: Optional[np.ndarray] = None,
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
                v1 = min(1.0, v0 + max(0.06, float(ds[i] / total_s) * v_panels))
                dr_seg, da_seg = r1 - r0, a1 - a0
                seg_len = math.hypot(dr_seg, da_seg)
                if seg_len < 1e-7:
                    continue
                nr0, na0 = da_seg / seg_len, -dr_seg / seg_len
                nr1, na1 = nr0, na0

                def _ring3(rv: float, av: float, nr: float, na: float) -> Tuple[np.ndarray, np.ndarray]:
                    if axis == "y":
                        return (np.column_stack([rv * sa, np.full(cols, av, np.float32), rv * ca]),
                                np.column_stack([nr * sa, np.full(cols, na, np.float32), nr * ca]))
                    if axis == "x":
                        return (np.column_stack([np.full(cols, av, np.float32), rv * ca, rv * sa]),
                                np.column_stack([np.full(cols, na, np.float32), nr * ca, nr * sa]))
                    return (np.column_stack([rv * ca, rv * sa, np.full(cols, av, np.float32)]),
                            np.column_stack([nr * ca, nr * sa, np.full(cols, na, np.float32)]))

                p_r0, n_r0 = _ring3(r0, a0, nr0, na0)
                p_r1, n_r1 = _ring3(r1, a1, nr1, na1)

                if smooth_radial:
                    pos = np.vstack([p_r0, p_r1])
                    nrm = np.vstack([n_r0, n_r1])
                    uv = np.vstack([np.column_stack([u_vals, np.full(cols, v0, np.float32)]),
                                    np.column_stack([u_vals, np.full(cols, v1, np.float32)])])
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
        self, region: str, r_bot: float, r_top: float, h: float, n_seg: int = 14, axis: str = "y",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), cap_bot: bool = True, cap_top: bool = True,
        smooth: bool = True, rot: Optional[np.ndarray] = None,
    ) -> None:
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, smooth_radial=smooth, rot=rot, offset=center)

    def add_sphere(
        self, region: str, radius: float, center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        n_seg: int = 14, n_rings: int = 8, scale_xyz: Tuple[float, float, float] = (1.0, 1.0, 1.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        phis = np.linspace(-0.5 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        sx, sy, sz = scale_xyz
        verts, nrms, uvs = [], [], []
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            for it, th in enumerate(thetas):
                ct, st = math.cos(float(th)), math.sin(float(th))
                ux, uy, uz = cp * st, sp, cp * ct
                verts.append((radius * sx * ux, radius * sy * uy, radius * sz * uz))
                nrms.append((ux / max(sx, 1e-4), uy / max(sy, 1e-4), uz / max(sz, 1e-4)))
                uvs.append((it / n_seg, ip / n_rings))
        tris = []
        stride = n_seg + 1
        for ip in range(n_rings):
            for it in range(n_seg):
                a = ip * stride + it
                tris.extend([a, a + 1, a + stride + 1, a, a + stride + 1, a + stride])
        self.add_raw(region, np.asarray(verts, np.float32), np.asarray(nrms, np.float32), np.asarray(uvs, np.float32), np.asarray(tris, np.uint32), rot=rot, offset=center)

    def add_rock_boulder(
        self, region: str, radii: Tuple[float, float, float], base_y: float, cx: float = 0.0, cz: float = 0.0,
        seed: int = 1, n_seg: int = 10, n_rings: int = 6, rot: Optional[np.ndarray] = None,
    ) -> None:
        rng = np.random.default_rng(seed)
        phis = np.linspace(-0.46 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        rx, ry, rz = radii
        k1 = rng.uniform(0.0, TAU, 3)
        verts = np.zeros(((n_rings + 1) * (n_seg + 1), 3), dtype=np.float32)
        uvs = np.zeros(((n_rings + 1) * (n_seg + 1), 2), dtype=np.float32)
        idx_v = 0
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            t_h = (sp - math.sin(-0.46 * math.pi)) / (1.0 - math.sin(-0.46 * math.pi))
            taper = 1.0 - 0.22 * (t_h ** 1.6)
            for it, th in enumerate(thetas):
                th_w = 0.0 if it == n_seg else float(th)
                ct, st = math.cos(th_w), math.sin(th_w)
                wob = 1.0 + 0.11 * math.cos(2.0 * th_w + float(k1[0])) * cp + 0.08 * math.sin(3.0 * th_w - 2.0 * float(ph) + float(k1[1]))
                px = rx * wob * cp * st * taper
                pz = rz * wob * cp * ct * taper
                py = 0.0 if ip == 0 else 2.0 * ry * t_h
                verts[idx_v] = (px, py, pz)
                uvs[idx_v] = (it / n_seg, ip / n_rings)
                idx_v += 1
        if rot is not None:
            verts = verts @ rot.T
            verts[:, 1] -= float(verts[:, 1].min())
        verts += np.array([cx, base_y, cz], dtype=np.float32)

        stride = n_seg + 1
        f_pos, f_nrm, f_uv, f_idx = [], [], [], []
        vc = 0
        for ip in range(n_rings):
            for it in range(n_seg):
                i0 = ip * stride + it
                va, vb, vc_p, vd = verts[i0], verts[i0 + 1], verts[i0 + stride + 1], verts[i0 + stride]
                fn = np.cross(vb - va, vd - va)
                if np.linalg.norm(fn) < 1e-8:
                    fn = np.cross(vc_p - vb, vd - vb)
                if np.linalg.norm(fn) < 1e-8:
                    continue
                fn /= np.linalg.norm(fn)
                mid = 0.25 * (va + vb + vc_p + vd) - np.array([cx, base_y + 0.7 * ry, cz], np.float32)
                if float(np.dot(fn, mid)) < 0.0:
                    fn = -fn
                f_pos.extend([va, vb, vc_p, vd])
                f_nrm.extend([fn, fn, fn, fn])
                f_uv.extend([uvs[i0], uvs[i0 + 1], uvs[i0 + stride + 1], uvs[i0 + stride]])
                f_idx.extend([vc, vc + 1, vc + 2, vc, vc + 2, vc + 3])
                vc += 4
        bc = np.array([cx, base_y, cz], dtype=np.float32)
        for it in range(n_seg):
            va, vb = verts[it + 1], verts[it]
            fn = np.array([0.0, -1.0, 0.0], dtype=np.float32)
            f_pos.extend([bc, va, vb])
            f_nrm.extend([fn, fn, fn])
            f_uv.extend([(0.5, 0.5), (1.0, 0.0), (0.0, 0.0)])
            f_idx.extend([vc, vc + 1, vc + 2])
            vc += 3
        self.add_raw(region, np.asarray(f_pos, np.float32), np.asarray(f_nrm, np.float32), np.asarray(f_uv, np.float32), np.asarray(f_idx, np.uint32))

    def add_crystal_prism(
        self, region: str, p_base: Tuple[float, float, float], axis_dir: Tuple[float, float, float],
        radius: float, length: float, n_sides: int = 6,
    ) -> None:
        rot = _basis_from_dir(np.asarray(axis_dir, dtype=np.float32))
        self.add_lathe(region, [(0.0, 0.0), (radius, 0.0), (radius * 0.92, 0.72 * length), (0.0, length)], n_seg=n_sides, smooth_radial=False, rot=rot, offset=p_base)

    def add_annulus(
        self, region: str, r_in: float, r_out: float, a0: float, a1: float, n_seg: int = 16,
        axis: str = "y", smooth: bool = True, rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        self.add_lathe(region, [(r_in, a0), (r_out, a0), (r_out, a1), (r_in, a1), (r_in, a0)], n_seg=n_seg, axis=axis, smooth_radial=smooth, rot=rot, offset=offset)

    def add_torus(
        self, region: str, r_major: float, r_minor: float, n_maj: int = 16, n_min: int = 8,
        axis: str = "y", arc0: float = 0.0, arc1: float = TAU, rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(region, prof, n_seg=n_maj, axis=axis, theta0=arc0, theta1=arc1, rot=rot, offset=offset)

    def add_tube_between(
        self, region: str, p0: Tuple[float, float, float] | np.ndarray, p1: Tuple[float, float, float] | np.ndarray,
        r0: float, r1: Optional[float] = None, n_seg: int = 10, caps: bool = True,
    ) -> None:
        p0_a, p1_a = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
        d = p1_a - p0_a
        length = float(np.linalg.norm(d))
        if length < 1e-5:
            return
        self.add_cylinder(region, r_bot=r0, r_top=r0 if r1 is None else r1, h=length, n_seg=n_seg, axis="y",
                          center=tuple(0.5 * (p0_a + p1_a)), cap_bot=caps, cap_top=caps, rot=_basis_from_dir(d))

    def add_polyline_tube(self, region: str, pts: List[Tuple[float, float, float]], radius: float, n_seg: int = 8) -> None:
        for i in range(len(pts) - 1):
            self.add_tube_between(region, pts[i], pts[i + 1], r0=radius, r1=radius, n_seg=n_seg, caps=(i == 0 or i == len(pts) - 2))

    def add_box(self, region: str, size: Tuple[float, float, float], center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None) -> None:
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
            key = np.hstack([np.round(pos * 10000.0).astype(np.int32), np.round(nrm * 1000.0).astype(np.int32), np.round(uv * 8192.0).astype(np.int32)])
            _, first_idx, inv_map = np.unique(key, axis=0, return_index=True, return_inverse=True)
            pos, nrm, uv = pos[first_idx], nrm[first_idx], uv[first_idx]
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
            assert not np.isnan(pos).any() and not np.isnan(nrm).any() and not np.isnan(tangent).any()
            out.append({"material": mat, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


def build_convex_box_collider(size: Tuple[float, float, float], y0: float = 0.0, cx: float = 0.0, cz: float = 0.0) -> Dict[str, np.ndarray]:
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
        self, name: str, translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        visual: Optional[MultiMatMeshBuilder] = None, collider: Optional[Dict[str, np.ndarray]] = None,
        children: Optional[List["SceneNodeSpec"]] = None,
    ) -> None:
        self.name = name
        self.translation = translation
        self.visual = visual
        self.collider = collider
        self.children: List["SceneNodeSpec"] = children or []


# ==============================================================================
# 4A. ASSEMBLIES 1..10
# ==============================================================================

def build_01_jimjam_handu_boundary_and_veil_gnomon() -> SceneNodeSpec:
    """1. Jimjam_HanduBoundaryAndVeilGnomon: Red-brick/Cut-marble cadastral copper-plate stele & +-50 deg Veil elongation gnomon."""
    m = MultiMatMeshBuilder("Jimjam_HanduBoundaryAndVeilGnomon")
    # Stepped Cut-marble & banded flood-brick plinth
    m.add_box("white_marble", (2.30, 0.16, 1.30), (0.0, 0.08, 0.0))
    m.add_box("banded_brick_marble", (0.92, 0.34, 0.82), (-0.58, 0.33, 0.0))
    # Cadastral Handu Boundary Stele (-X) with inlaid etched Jamtokku copper charter plate & lotus dome
    m.add_box("banded_brick_marble", (0.68, 1.48, 0.44), (-0.58, 1.24, 0.0))
    m.add_box("white_marble", (0.76, 0.10, 0.52), (-0.58, 2.03, 0.0))
    m.add_lathe("white_marble", [(0.0, 2.08), (0.26, 2.08), (0.20, 2.26), (0.05, 2.38), (0.0, 2.42)], n_seg=12, offset=(-0.58, 0.0, 0.0))
    m.add_sphere("cast_bronze_patina", 0.055, (-0.58, 2.47, 0.0), n_seg=12, n_rings=6)
    for sz in (-0.23, +0.23):
        m.add_box("copper_handu_plate", (0.50, 0.86, 0.025), (-0.58, 1.24, sz))
    # +-50 deg Veil Maximum Elongation Meridian Gnomon (+X)
    gx = +0.56
    m.add_box("banded_brick_marble", (0.86, 0.28, 0.86), (gx, 0.30, 0.0))
    m.add_lathe("white_marble", [(0.24, 0.44), (0.15, 2.04), (0.19, 2.12), (0.0, 2.12)], n_seg=8, smooth_radial=False, offset=(gx, 0.0, -0.18))
    # Semicircular +-50 deg brass elongation arc & sighting arms
    arc_rad = math.radians(50.0)
    m.add_torus("copper_handu_plate", 0.48, 0.022, n_maj=16, n_min=6, axis="z", arc0=0.5 * math.pi - arc_rad, arc1=0.5 * math.pi + arc_rad, offset=(gx, 1.72, +0.16))
    for sgn in (-1.0, 0.0, +1.0):
        ang = sgn * arc_rad
        m.add_tube_between("cast_bronze_patina", (gx, 1.72, +0.16), (gx + math.sin(ang) * 0.54, 1.72 + math.cos(ang) * 0.54, +0.16), 0.012, n_seg=8)
    m.add_torus("cast_bronze_patina", 0.11, 0.016, n_maj=14, n_min=6, axis="z", offset=(gx, 2.24, -0.18))
    return SceneNodeSpec(
        "Jimjam_HanduBoundaryAndVeilGnomon",
        visual=m,
        children=[SceneNodeSpec("HanduGnomonCollider-convcolonly", collider=build_convex_box_collider((2.30, 2.50, 1.30), y0=0.0))],
    )


def build_02_cut_hyperbamboo_camp_set() -> SceneNodeSpec:
    """2. Cut_HyperbambooCampSet: Quantized 8 m 3-tier hyperbamboo culm stack + A-frame bamboo-rice drying rack + measure-melon (0.24/0.34/0.46 m) scale stall."""
    m = MultiMatMeshBuilder("Cut_HyperbambooCampSet")
    # Rear (z = -0.95): Quantized 8.0 m 3-Tier Hyperbamboo Culm Stack on notched timber skids
    for sx in (-3.2, -1.1, +1.1, +3.2):
        m.add_box("weathered_larch", (0.18, 0.16, 1.16), (sx, 0.08, -0.95))
        for sz in (-1.45, -0.45):
            m.add_tube_between("hyperbamboo_culm", (sx, 0.08, sz), (sx, 0.96, sz), 0.04, n_seg=8)
    for tier, cnt, y_c in ((0, 5, 0.27), (1, 4, 0.46), (2, 3, 0.65)):
        for ci in range(cnt):
            zc = -0.95 + (ci - 0.5 * (cnt - 1)) * 0.22
            m.add_cylinder("hyperbamboo_culm", 0.105, 0.098, 8.00, n_seg=12, axis="x", center=(0.0, y_c, zc))
    # Front-Left (x = -1.65, z = +0.68): A-frame bamboo-rice sheaf drying rack
    rx, rz = -1.65, +0.68
    for dx in (-1.05, 0.0, +1.05):
        m.add_tube_between("hyperbamboo_culm", (rx + dx, 0.02, rz - 0.52), (rx + dx, 1.66, rz), 0.04, n_seg=8)
        m.add_tube_between("hyperbamboo_culm", (rx + dx, 0.02, rz + 0.52), (rx + dx, 1.66, rz), 0.04, n_seg=8)
    for ry_b, zo in ((1.64, 0.0), (1.12, 0.18), (0.64, 0.34)):
        m.add_cylinder("hyperbamboo_culm", 0.032, 0.032, 2.36, n_seg=10, axis="x", center=(rx, ry_b, rz + zo))
        if zo > 0:
            m.add_cylinder("hyperbamboo_culm", 0.032, 0.032, 2.36, n_seg=10, axis="x", center=(rx, ry_b, rz - zo))
    for si in range(7):
        sx_s = rx - 0.90 + si * 0.30
        m.add_cylinder("thatch_frostoat", 0.11, 0.07, 0.52, n_seg=8, center=(sx_s, 1.08, rz + 0.20), rot=_rot_x(-0.28))
        m.add_cylinder("thatch_frostoat", 0.11, 0.07, 0.52, n_seg=8, center=(sx_s, 1.08, rz - 0.20), rot=_rot_x(+0.28))
    # Front-Right (x = +1.65, z = +0.68): Calibrated Measure-Melon (diameters 0.24 / 0.34 / 0.46 m) Scale Stall
    mx, mz = +1.65, +0.68
    for lx in (mx - 0.95, mx + 0.95):
        for lz in (mz - 0.42, mz + 0.42):
            m.add_cylinder("hyperbamboo_culm", 0.045, 0.042, 0.78, n_seg=10, center=(lx, 0.39, lz))
    m.add_box("weathered_larch", (2.10, 0.06, 0.98), (mx, 0.78, mz))
    # Exact calibrated Measure-Melons: diameters 0.24 m (r=0.12), 0.34 m (r=0.17), 0.46 m (r=0.23)!
    for ox, diam in ((-0.68, 0.24), (-0.22, 0.34), (+0.32, 0.46)):
        r_m = 0.5 * diam
        m.add_annulus("oilskin_canvas_rope", r_m * 0.55, r_m * 0.72, 0.81, 0.84, n_seg=12, offset=(mx + ox, 0.0, mz))
        m.add_sphere("measure_melon_rind", r_m, (mx + ox, 0.81 + r_m * 0.95, mz), n_seg=14, n_rings=8, scale_xyz=(1.0, 0.96, 1.0))
    # Bamboo steelyard gallows on right end of stall
    m.add_cylinder("hyperbamboo_culm", 0.042, 0.038, 1.12, n_seg=10, center=(mx + 0.82, 1.34, mz - 0.22))
    m.add_tube_between("cast_bronze_patina", (mx + 0.42, 1.82, mz - 0.22), (mx + 1.12, 1.86, mz - 0.22), 0.016, n_seg=8)
    m.add_sphere("measure_melon_rind", 0.12, (mx + 0.46, 1.38, mz - 0.22), n_seg=12, n_rings=6)
    m.add_tube_between("oilskin_canvas_rope", (mx + 0.46, 1.82, mz - 0.22), (mx + 0.46, 1.50, mz - 0.22), 0.008, n_seg=6)
    return SceneNodeSpec(
        "Cut_HyperbambooCampSet",
        visual=m,
        children=[
            SceneNodeSpec("CulmStackCollider-convcolonly", collider=build_convex_box_collider((8.00, 0.95, 1.16), y0=0.0, cx=0.0, cz=-0.95)),
            SceneNodeSpec("CampRacksCollider-convcolonly", collider=build_convex_box_collider((5.40, 1.88, 1.12), y0=0.0, cx=0.0, cz=+0.68)),
        ],
    )


def build_03_port_visas_breached_crane_and_listening_horn() -> SceneNodeSpec:
    """3. PortVisas_BreachedCraneAndListeningHorn: Corroded bronze harbour crane jib, torn stone bollard & Guach-Roda parabolic Screamer-watch listening horn."""
    m = MultiMatMeshBuilder("PortVisas_BreachedCraneAndListeningHorn")
    # Cracked granite quay apron (-X = -0.85) with corroded bronze slewing crane post, gears & breached jib
    m.add_box("granite_ashlar", (3.60, 0.26, 2.20), (0.0, 0.13, 0.0))
    cx, cz = -0.95, -0.15
    m.add_lathe("cast_bronze_patina", [(0.42, 0.26), (0.34, 0.56), (0.26, 1.86), (0.30, 1.98), (0.0, 1.98)], n_seg=14, offset=(cx, 0.0, cz))
    m.add_annulus("riveted_iron_rust", 0.28, 0.44, 0.72, 0.82, n_seg=16, offset=(cx, 0.0, cz))
    # Torn / sagged bronze lattice jib slumping down to y = 0.34 m at (+0.85, +0.42)
    m.add_tube_between("cast_bronze_patina", (cx, 1.84, cz), (+0.78, 0.42, +0.48), 0.09, 0.065, n_seg=10)
    m.add_tube_between("cast_bronze_patina", (cx, 1.28, cz), (+0.12, 0.96, +0.20), 0.055, n_seg=8)
    m.add_polyline_tube("riveted_iron_rust", [(cx, 1.92, cz), (+0.45, 0.85, +0.34), (+0.62, 0.32, +0.52)], radius=0.018)
    m.add_torus("riveted_iron_rust", 0.12, 0.028, n_maj=12, n_min=6, arc0=0.0, arc1=1.4 * math.pi, offset=(+0.64, 0.32, +0.52))
    # Torn granite harbour bollard w/ snapped hawser (front-left)
    m.add_lathe("granite_ashlar", [(0.26, 0.26), (0.20, 0.68), (0.27, 0.84), (0.16, 0.94), (0.0, 0.94)], n_seg=12, rot=_rot_z(0.18), offset=(-1.35, 0.0, +0.62))
    m.add_torus("oilskin_canvas_rope", 0.24, 0.036, n_maj=14, n_min=6, offset=(-1.32, 0.48, +0.62))
    # Guach-Roda Parabolic Screamer-Watch Acoustic Listening Horn (+X = +0.98)
    hx, hz = +0.98, -0.10
    m.add_lathe("granite_ashlar", [(0.38, 0.26), (0.30, 0.78), (0.0, 0.78)], n_seg=8, smooth_radial=False, offset=(hx, 0.0, hz))
    for sy_f in (-0.34, +0.34):
        m.add_box("cast_bronze_patina", (0.08, 0.86, 0.14), (hx + sy_f, 1.18, hz))
    # Deep parabolic bronze dish & ear-tube aimed seaward (+Z/+X)
    dish_prof = [(0.04, -0.26), (0.28, -0.18), (0.56, 0.02), (0.76, 0.26), (0.72, 0.27), (0.26, -0.15), (0.04, -0.23)]
    m.add_lathe("cast_bronze_patina", dish_prof, n_seg=18, axis="z", rot=_rot_x(-0.22) @ _rot_y(0.32), offset=(hx, 1.56, hz))
    m.add_polyline_tube("copper_handu_plate", [(hx - 0.06, 1.48, hz - 0.24), (hx - 0.28, 1.24, hz - 0.36), (hx - 0.32, 1.32, hz - 0.44)], radius=0.022)
    return SceneNodeSpec(
        "PortVisas_BreachedCraneAndListeningHorn",
        visual=m,
        children=[SceneNodeSpec("PortVisasCraneHornCollider-convcolonly", collider=build_convex_box_collider((3.60, 2.35, 2.20), y0=0.0))],
    )


def build_04_ardent_tolbooth_dueling_ring() -> SceneNodeSpec:
    """4. Ardent_TolboothDuelingRing: 8.0 m octagonal granite kerb-ring inlaid with cast-bronze cindzal medallion, crossed witness-halbards & surgeon post."""
    m = MultiMatMeshBuilder("Ardent_TolboothDuelingRing")
    # 8.0 m across-flats octagonal granite kerb-ring & flagged dueling pavement
    r_out = 4.00 / math.cos(math.pi / 8.0)
    m.add_lathe("granite_ashlar", [(0.0, 0.0), (r_out * 0.94, 0.0), (r_out * 0.94, 0.10), (0.0, 0.10)], n_seg=8, smooth_radial=False)
    m.add_annulus("granite_ashlar", 3.55, r_out, 0.0, 0.28, n_seg=8, smooth=False)
    # 8 corner bronze boundary studs around kerb
    for k in range(8):
        a = (k + 0.5) * TAU / 8.0
        m.add_sphere("cast_bronze_patina", 0.075, (math.cos(a) * 3.76, 0.30, math.sin(a) * 3.76), n_seg=10, n_rings=6)
    # Central inlaid cast-bronze cindzal medallion (diameter 1.8 m) + sculpted dagger relief
    m.add_cylinder("clan_march_bronze", 0.92, 0.90, 0.04, n_seg=20, center=(0.0, 0.11, 0.0))
    m.add_box("copper_handu_plate", (0.14, 0.03, 1.24), (0.0, 0.135, 0.0))
    m.add_box("copper_handu_plate", (0.42, 0.035, 0.09), (0.0, 0.138, +0.36))
    # North (-Z = -3.72): Crossed Witness-Halbards on Tolbooth post + Surgeon's Oak Post & Bronze Basin (+X = +3.72)
    m.add_box("weathered_larch", (0.22, 1.95, 0.22), (0.0, 0.98, -3.72))
    m.add_cylinder("clan_march_bronze", 0.24, 0.24, 0.04, n_seg=14, axis="z", center=(0.0, 1.52, -3.59))
    for sgn in (-1.0, +1.0):
        m.add_tube_between("weathered_larch", (-0.65 * sgn, 0.28, -3.56), (+0.65 * sgn, 2.38, -3.56), 0.026, n_seg=8)
        m.add_box("cast_bronze_patina", (0.26, 0.36, 0.025), (+0.58 * sgn, 2.24, -3.54), rot=_rot_z(-0.52 * sgn))
    # Surgeon's post (+3.72, 0, 0): tarred larch post, bronze instrument tray, cautery brazier & linen roll
    sx = +3.68
    m.add_box("weathered_larch", (0.20, 1.54, 0.20), (sx, 0.77, 0.0))
    m.add_box("weathered_larch", (0.58, 0.06, 0.46), (sx - 0.18, 0.96, 0.0))
    m.add_lathe("cast_bronze_patina", [(0.10, 0.99), (0.16, 1.07), (0.14, 1.09), (0.0, 1.09)], n_seg=12, offset=(sx - 0.22, 0.0, -0.08))
    m.add_cylinder("oilskin_canvas_rope", 0.06, 0.06, 0.24, n_seg=10, axis="z", center=(sx - 0.20, 1.05, +0.14))
    return SceneNodeSpec(
        "Ardent_TolboothDuelingRing",
        visual=m,
        children=[SceneNodeSpec("TolboothDuelingRingCollider-convcolonly", collider=build_convex_box_collider((8.00, 0.32, 8.00), y0=0.0))],
    )


def build_05_ardent_peat_cruach_and_tin_buddle() -> SceneNodeSpec:
    """5. Ardent_PeatCruachAndTinBuddle: Thatched peat-drying cruach stack, timber hesje frostoat rack & inclined cassiterite tin-ore washing sluice."""
    m = MultiMatMeshBuilder("Ardent_PeatCruachAndTinBuddle")
    # Left (-X = -1.55): Battered Highland Peat-Turf Cruach Stack w/ frostoat thatch cap & weighted heather ropes
    px, pz = -1.55, -0.15
    m.add_box("granite_ashlar", (1.65, 0.16, 2.35), (px, 0.08, pz))
    for tier in range(4):
        s_f = 1.0 - tier * 0.11
        m.add_box("peat_turf_cruach", (1.52 * s_f, 0.30, 2.20 * s_f), (px, 0.31 + tier * 0.29, pz))
    # Pitched thatch ridge cap weighted with hanging granite clach-stones
    m.add_lathe("thatch_frostoat", [(0.0, 1.88), (0.76, 1.32), (0.0, 1.32)], n_seg=4, smooth_radial=False, rot=_rot_y(0.25 * math.pi), offset=(px, 0.0, pz))
    for sz in (-0.65, 0.0, +0.65):
        for sgn in (-1.0, +1.0):
            m.add_rock_boulder("granite_ashlar", (0.08, 0.07, 0.08), base_y=1.18, cx=px + sgn * 0.68, cz=pz + sz, seed=50 + int(sz * 10))
    # Rear-Center (x = +0.25, z = -0.82): Timber Hesje 4-rail Frostoat Drying Rack
    hx, hz = +0.25, -0.82
    for ox in (-1.10, 0.0, +1.10):
        m.add_cylinder("weathered_larch", 0.05, 0.045, 1.92, n_seg=8, center=(hx + ox, 0.96, hz))
        m.add_tube_between("weathered_larch", (hx + ox, 0.04, hz + 0.42), (hx + ox, 1.25, hz), 0.035, n_seg=8)
    for ry_h in (0.55, 0.98, 1.42, 1.80):
        m.add_cylinder("weathered_larch", 0.03, 0.03, 2.48, n_seg=8, axis="x", center=(hx, ry_h, hz))
        m.add_box("thatch_frostoat", (2.16, 0.26, 0.24), (hx, ry_h - 0.06, hz))
    # Front-Right (x = +1.05, z = +0.58): Inclined Cassiterite Tin-Ore Washing Buddle Sluice & Settling Tub
    bx, bz = +1.05, +0.58
    sluice_rot = _rot_z(-0.14)
    for lx, lh in ((-0.95, 0.98), (+0.85, 0.56)):
        for lz in (-0.28, +0.28):
            m.add_box("weathered_larch", (0.09, lh, 0.09), (bx + lx, 0.5 * lh, bz + lz))
    m.add_box("weathered_larch", (2.30, 0.06, 0.64), (bx, 0.82, bz), rot=sluice_rot)
    for sz in (-0.29, +0.29):
        m.add_box("weathered_larch", (2.30, 0.18, 0.05), (bx, 0.90, bz + sz), rot=sluice_rot)
    for rf in range(-3, 4):
        rx_r = rf * 0.28
        m.add_box("cast_bronze_patina", (0.04, 0.06, 0.54), (bx + rx_r, 0.87 - rx_r * 0.14, bz), rot=sluice_rot)
    m.add_box("brackish_water", (2.18, 0.02, 0.52), (bx, 0.86, bz), rot=sluice_rot)
    # Coopered larch cassiterite settling tub at foot of buddle
    m.add_lathe("weathered_larch", [(0.0, 0.0), (0.34, 0.0), (0.38, 0.44), (0.35, 0.44), (0.32, 0.05), (0.0, 0.05)], n_seg=14, offset=(bx + 1.32, 0.0, bz))
    m.add_cylinder("peat_turf_cruach", 0.33, 0.33, 0.04, n_seg=12, center=(bx + 1.32, 0.36, bz))
    return SceneNodeSpec(
        "Ardent_PeatCruachAndTinBuddle",
        visual=m,
        children=[SceneNodeSpec("PeatBuddleCollider-convcolonly", collider=build_convex_box_collider((4.85, 1.95, 2.65), y0=0.0))],
    )


def build_06_vaktberg_screamer_abatis_and_horn() -> SceneNodeSpec:
    """6. Vaktberg_ScreamerAbatisAndHorn: Dry-stone sangar, sharpened larch anti-Screamer abatis stakes & cast-bronze parabolic listening horn aimed at Hexahedron."""
    m = MultiMatMeshBuilder("Vaktberg_ScreamerAbatisAndHorn")
    # Curved dry-stone granite sangar breastwork
    for i in range(9):
        ang = -0.85 + i * (1.70 / 8.0)
        sx, sz = math.sin(ang) * 1.65, math.cos(ang) * 1.15 - 0.35
        m.add_rock_boulder("granite_ashlar", (0.36, 0.48, 0.30), base_y=0.0, cx=sx, cz=sz, seed=60 + i)
        m.add_rock_boulder("granite_ashlar", (0.30, 0.36, 0.26), base_y=0.52, cx=sx * 0.96, cz=sz * 0.96, seed=70 + i)
    # 7 Sharpened Larch & Iron-Shod Anti-Screamer Abatis Stakes bristling outward (+Z)
    for si in range(7):
        ax = -1.50 + si * 0.50
        p0 = (ax * 0.88, 0.08, +0.25)
        p1 = (ax * 1.06, 1.28 + (si % 2) * 0.14, +1.52)
        m.add_tube_between("weathered_larch", p0, p1, 0.075, 0.045, n_seg=8)
        p_tip = (ax * 1.10, 1.48 + (si % 2) * 0.14, +1.76)
        m.add_tube_between("riveted_iron_rust", p1, p_tip, 0.045, 0.004, n_seg=8)
    m.add_cylinder("weathered_larch", 0.06, 0.06, 3.20, n_seg=8, axis="x", center=(0.0, 0.52, +0.76))
    # Cast-Bronze Parabolic Listening Horn inside sangar aimed skyward toward the Hexahedron
    m.add_lathe("granite_ashlar", [(0.42, 0.0), (0.34, 0.68), (0.0, 0.68)], n_seg=8, smooth_radial=False, offset=(0.0, 0.0, -0.45))
    m.add_cylinder("cast_bronze_patina", 0.10, 0.09, 0.72, n_seg=12, center=(0.0, 1.02, -0.45))
    dish_prof = [(0.05, -0.28), (0.34, -0.18), (0.68, 0.05), (0.88, 0.30), (0.84, 0.31), (0.32, -0.15), (0.05, -0.25)]
    m.add_lathe("cast_bronze_patina", dish_prof, n_seg=18, axis="z", rot=_rot_x(-0.42), offset=(0.0, 1.58, -0.35))
    # Iron signal cresset basket beside sangar
    m.add_cylinder("riveted_iron_rust", 0.035, 0.03, 1.45, n_seg=8, center=(-1.35, 0.72, -0.55))
    m.add_lathe("riveted_iron_rust", [(0.10, 1.45), (0.20, 1.72), (0.18, 1.72), (0.09, 1.47)], n_seg=8, smooth_radial=False, offset=(-1.35, 0.0, -0.55))
    m.add_sphere("ember_glow", 0.12, (-1.35, 1.60, -0.55), n_seg=10, n_rings=6)
    return SceneNodeSpec(
        "Vaktberg_ScreamerAbatisAndHorn",
        visual=m,
        children=[SceneNodeSpec("VaktbergAbatisCollider-convcolonly", collider=build_convex_box_collider((3.60, 2.15, 2.65), y0=0.0))],
    )


def build_07_free_clans_nine_clan_boundary_pillar() -> SceneNodeSpec:
    """7. FreeClans_NineClanBoundaryPillar: Granite march-stone inlaid with cast-bronze Clan disc & BF-04 red-chalk slash warning."""
    m = MultiMatMeshBuilder("FreeClans_NineClanBoundaryPillar")
    # Dry-stone cairn skirt & tall rough-hewn granite march-stone monolith
    for k in range(7):
        a = k * TAU / 7.0
        m.add_rock_boulder("granite_ashlar", (0.28, 0.22, 0.26), base_y=0.0, cx=math.cos(a) * 0.56, cz=math.sin(a) * 0.56, seed=77 + k)
    m.add_rock_boulder("granite_ashlar", (0.42, 1.32, 0.30), base_y=0.0, cx=0.0, cz=0.0, seed=707, n_seg=10, n_rings=7)
    # Cast-bronze fir-cone summit finial
    m.add_lathe("cast_bronze_patina", [(0.0, 2.58), (0.14, 2.62), (0.17, 2.74), (0.10, 2.88), (0.0, 2.96)], n_seg=12)
    # Recessed Cast-Bronze Nine-Clan Medallion Disc (+Z face) + 9 surrounding clan boss studs
    m.add_cylinder("clan_march_bronze", 0.26, 0.25, 0.05, n_seg=16, axis="z", center=(0.0, 1.68, +0.26))
    for c_i in range(9):
        ca = c_i * TAU / 9.0
        m.add_sphere("cast_bronze_patina", 0.028, (math.cos(ca) * 0.32, 1.68 + math.sin(ca) * 0.32, +0.26), n_seg=8, n_rings=5)
    # BF-04 Outlaw Red-Chalk Slash Warning smeared diagonally across lower stone face & warning stake!
    m.add_box("machine_wax_horn", (0.62, 0.09, 0.025), (0.02, 0.98, +0.28), rot=_rot_z(-0.58))
    m.add_box("machine_wax_horn", (0.46, 0.07, 0.025), (-0.04, 0.84, +0.285), rot=_rot_z(-0.58))
    return SceneNodeSpec(
        "FreeClans_NineClanBoundaryPillar",
        visual=m,
        children=[SceneNodeSpec("NineClanPillarCollider-convcolonly", collider=build_convex_box_collider((1.65, 2.96, 1.65), y0=0.0))],
    )


def build_08_catch_bitta_ash_boiling_hearth() -> SceneNodeSpec:
    """8. Catch_BittaAshBoilingHearth: Wood-ash leaching tripod, crusted boil-cauldrons & cooling jars for brackish oasis water."""
    m = MultiMatMeshBuilder("Catch_BittaAshBoilingHearth")
    # Left (-X = -0.92): Tamarisk Tripod & Conical Canvas/Wicker Bitta Wood-Ash Leaching Hopper over catch-basin
    lx, lz = -0.92, 0.0
    for k in range(3):
        a = k * TAU / 3.0
        m.add_tube_between("weathered_larch", (lx + math.cos(a) * 0.68, 0.02, lz + math.sin(a) * 0.68), (lx, 1.98, lz), 0.036, 0.028, n_seg=8)
    m.add_lathe("oilskin_canvas_rope", [(0.06, 0.72), (0.44, 1.48), (0.41, 1.48), (0.05, 0.75)], n_seg=12, offset=(lx, 0.0, lz))
    m.add_sphere("wood_ash_salt", 0.38, (lx, 1.46, lz), n_seg=12, n_rings=6, scale_xyz=(1.0, 0.35, 1.0))
    m.add_lathe("mudbrick_sinter", [(0.0, 0.0), (0.28, 0.0), (0.34, 0.38), (0.30, 0.42), (0.0, 0.42)], n_seg=12, offset=(lx, 0.0, lz))
    # Center (x = +0.20): Mudbrick Twin Boil-Hearth with salt-crusted iron cauldrons & glowing embers
    hx = +0.20
    m.add_box("mudbrick_sinter", (1.28, 0.42, 0.88), (hx, 0.21, -0.08))
    m.add_box("wood_ash_salt", (1.32, 0.05, 0.92), (hx, 0.43, -0.08))
    for cx_k in (hx - 0.32, hx + 0.32):
        m.add_sphere("ember_glow", 0.16, (cx_k, 0.14, +0.34), n_seg=8, n_rings=5, scale_xyz=(1.0, 0.6, 0.6))
        m.add_lathe("riveted_iron_rust", [(0.14, 0.42), (0.28, 0.58), (0.26, 0.82), (0.29, 0.85), (0.0, 0.85)], n_seg=14, offset=(cx_k, 0.0, -0.08))
        m.add_annulus("wood_ash_salt", 0.25, 0.285, 0.68, 0.78, n_seg=14, offset=(cx_k, 0.0, -0.08))
        m.add_cylinder("brackish_water", 0.24, 0.24, 0.02, n_seg=12, center=(cx_k, 0.83, -0.08))
    # Right (+X = +1.28): 3 Porous Oasis Evaporative Cooling Amphorae in mud-ring stands
    for ji, (jx, jz, jh) in enumerate(((+1.22, -0.26, 0.88), (+1.46, +0.16, 0.78), (+1.08, +0.32, 0.72))):
        m.add_annulus("mudbrick_sinter", 0.12, 0.19, 0.0, 0.12, n_seg=10, offset=(jx, 0.0, jz))
        m.add_lathe("mudbrick_sinter", [(0.08, 0.08), (0.22, 0.34), (0.19, 0.58), (0.10, jh), (0.13, jh + 0.05), (0.0, jh + 0.05)], n_seg=12, offset=(jx, 0.0, jz))
    return SceneNodeSpec(
        "Catch_BittaAshBoilingHearth",
        visual=m,
        children=[SceneNodeSpec("BittaAshHearthCollider-convcolonly", collider=build_convex_box_collider((3.35, 2.00, 1.65), y0=0.0))],
    )


def build_09_godsgate_four_tongue_rime_shrine() -> SceneNodeSpec:
    """9. Godsgate_FourTongueRimeShrine: Combined Xanadui wheel + Izani cippus + Yuni stencil + Dasri horn cairn crusted in horizontal anemousite rime-ice feathers."""
    m = MultiMatMeshBuilder("Godsgate_FourTongueRimeShrine")
    # Wind-scoured basalt pass cairn base
    m.add_box("basalt_tally", (2.10, 0.24, 1.75), (0.0, 0.12, 0.0))
    for k in range(8):
        a = k * TAU / 8.0
        m.add_rock_boulder("granite_ashlar", (0.28, 0.26, 0.26), base_y=0.18, cx=math.cos(a) * 0.74, cz=math.sin(a) * 0.62, seed=90 + k)
    # 1) Izani Stepped Marble & Brick Cippus Altar (center-left)
    m.add_box("banded_brick_marble", (0.68, 1.18, 0.62), (-0.28, 0.83, -0.05))
    m.add_box("white_marble", (0.78, 0.12, 0.72), (-0.28, 1.48, -0.05))
    m.add_box("four_tongue_script", (0.56, 0.68, 0.04), (-0.28, 0.92, +0.27))
    # 2) Xanadui 8-Spoked Bronze Dharma/Pass Wheel crowning the cippus
    m.add_torus("cast_bronze_patina", 0.34, 0.032, n_maj=16, n_min=6, axis="z", offset=(-0.28, 1.94, -0.05))
    for sp in range(8):
        sa = sp * TAU / 8.0
        m.add_tube_between("cast_bronze_patina", (-0.28, 1.94, -0.05), (-0.28 + math.cos(sa) * 0.33, 1.94 + math.sin(sa) * 0.33, -0.05), 0.014, n_seg=6)
    # 3) Yuni Ranger Hyperboloid Stencil Iron Plate (+X front)
    m.add_box("wayhouse_stencil_board", (0.52, 0.88, 0.06), (+0.48, 0.72, +0.18), rot=_rot_y(-0.24))
    # 4) Dasri White-Gypsum Horned Cairn Pillar & Ibex Horns (+X rear)
    m.add_box("white_marble", (0.48, 1.24, 0.48), (+0.44, 0.86, -0.24))
    for sgn in (-1.0, +1.0):
        m.add_tube_between("machine_wax_horn", (+0.44 + 0.10 * sgn, 1.48, -0.24), (+0.44 + 0.34 * sgn, 2.02, -0.18), 0.055, 0.014, n_seg=8)
    # Horizontal Windward (-X -> +X) Anemousite Rime-Ice Feathers crusting every windward edge!
    for fi, (fy, fz, flen) in enumerate(((0.62, -0.18, 0.68), (0.96, +0.14, 0.82), (1.28, -0.08, 0.92), (1.62, +0.04, 0.76), (1.96, -0.05, 0.64), (1.12, -0.34, 0.70))):
        m.add_crystal_prism("rime_aufeis", (-0.58, fy, fz), (-0.98, 0.12, 0.05 * ((fi % 2) - 0.5)), 0.085, flen, n_sides=5)
    return SceneNodeSpec(
        "Godsgate_FourTongueRimeShrine",
        visual=m,
        children=[SceneNodeSpec("GodsgateRimeShrineCollider-convcolonly", collider=build_convex_box_collider((2.45, 2.32, 1.75), y0=0.0))],
    )


def build_10_white_gills_core_archive_and_bloomery() -> SceneNodeSpec:
    """10. WhiteGills_CoreArchiveAndBloomery: Slate-roofed 300-year brucite core-sample rack + pipe-crust bloomery hearth."""
    m = MultiMatMeshBuilder("WhiteGills_CoreArchiveAndBloomery")
    # Left (-X = -0.95): Slate-Roofed 300-Year Brucite Drill-Core Sample Archive Rack
    rx = -0.95
    for ox in (-0.88, +0.88):
        for oz in (-0.36, +0.36):
            m.add_box("weathered_larch", (0.10, 1.72, 0.10), (rx + ox, 0.86, oz))
    # Pitched coursed-slate roof
    for sgn in (-1.0, +1.0):
        m.add_box("basalt_tally", (2.06, 0.06, 0.62), (rx, 1.88, sgn * 0.24), rot=_rot_x(sgn * 0.42))
    # 4 shelves of cylindrical pale brucite/serpentinite geological drill cores
    for sy_s in (0.34, 0.74, 1.14, 1.52):
        m.add_box("weathered_larch", (1.84, 0.05, 0.68), (rx, sy_s, 0.0))
        for ci in range(6):
            cx_c = rx - 0.68 + ci * 0.27
            m.add_cylinder("wood_ash_salt", 0.048, 0.048, 0.58, n_seg=10, axis="z", center=(cx_c, sy_s + 0.075, 0.0))
    # Right (+X = +1.15): Hydrothermal Pipe-Crust Bloomery Smelting Shaft Hearth, Tuya Tuyere & Iron Bloom
    bx = +1.15
    m.add_box("granite_ashlar", (1.36, 0.26, 1.36), (bx, 0.13, 0.0))
    m.add_lathe("mudbrick_sinter", [(0.56, 0.26), (0.50, 0.92), (0.38, 1.78), (0.42, 1.88), (0.26, 1.88), (0.28, 1.50), (0.0, 1.50)], n_seg=14, offset=(bx, 0.0, 0.0))
    for hy in (0.58, 1.12, 1.62):
        m.add_annulus("riveted_iron_rust", 0.40 if hy > 1.2 else 0.50, 0.43 if hy > 1.2 else 0.53, hy - 0.02, hy + 0.02, n_seg=14, offset=(bx, 0.0, 0.0))
    # Glowing tap-arch, bellows tuyere pipe & spongy red-hot iron bloom on stone anvil
    m.add_sphere("ember_glow", 0.20, (bx, 0.42, +0.46), n_seg=10, n_rings=6)
    m.add_sphere("ember_glow", 0.24, (bx, 1.84, 0.0), n_seg=10, n_rings=6, scale_xyz=(1.0, 0.4, 1.0))
    m.add_tube_between("riveted_iron_rust", (bx + 0.44, 0.52, 0.0), (bx + 0.95, 0.74, 0.0), 0.05, 0.08, n_seg=8)
    m.add_rock_boulder("riveted_iron_rust", (0.18, 0.14, 0.16), base_y=0.26, cx=bx, cz=+0.76, seed=101)
    return SceneNodeSpec(
        "WhiteGills_CoreArchiveAndBloomery",
        visual=m,
        children=[SceneNodeSpec("WhiteGillsArchiveBloomeryCollider-convcolonly", collider=build_convex_box_collider((4.25, 2.08, 1.75), y0=0.0))],
    )


# ==============================================================================
# 4B. ASSEMBLIES 11..20
# ==============================================================================

def build_11_twins_hall_of_tally_marks_cistern() -> SceneNodeSpec:
    """11. Twins_HallOfTallyMarksCistern: Cut-basalt ceiling-drip cistern (3.0 x 2.2 m) + 1,000-year carved tally-wall slab & iron torch brackets."""
    m = MultiMatMeshBuilder("Twins_HallOfTallyMarksCistern")
    # Cut-basalt ceiling-drip cistern (3.00 x 2.20 m) centered at z = +0.25
    cz = +0.25
    m.add_box("basalt_tally", (3.00, 0.14, 2.20), (0.0, 0.07, cz))
    for sx in (-1.36, +1.36):
        m.add_box("granite_ashlar", (0.28, 0.56, 2.20), (sx, 0.42, cz))
    for sz in (-0.96, +0.96):
        m.add_box("granite_ashlar", (2.44, 0.56, 0.28), (0.0, 0.42, cz + sz))
    m.add_box("brackish_water", (2.42, 0.05, 1.62), (0.0, 0.52, cz))
    # Concentric ceiling-drip ripple rings & stone dipper steps
    for rr in (0.18, 0.36, 0.58):
        m.add_torus("rime_aufeis", rr, 0.010, n_maj=16, n_min=5, offset=(-0.22, 0.55, cz - 0.08))
    m.add_box("granite_ashlar", (0.72, 0.26, 0.34), (0.0, 0.13, cz + 1.24))
    # Rear (-Z = -0.98): Monumental 1,000-Year Carved Basalt Tally-Wall Slab & Flanking Wrought-Iron Torch Brackets
    m.add_box("basalt_tally", (2.96, 2.38, 0.26), (0.0, 1.19, -0.98))
    m.add_box("granite_ashlar", (3.08, 0.14, 0.34), (0.0, 2.42, -0.98))
    for tx in (-1.18, +1.18):
        m.add_box("riveted_iron_rust", (0.08, 0.34, 0.06), (tx, 1.62, -0.83))
        m.add_tube_between("riveted_iron_rust", (tx, 1.54, -0.82), (tx, 1.88, -0.62), 0.022, 0.036, n_seg=8)
        m.add_lathe("riveted_iron_rust", [(0.04, 1.86), (0.11, 1.98), (0.09, 1.98), (0.04, 1.88)], n_seg=8, offset=(tx, 0.0, -0.62))
        m.add_sphere("ember_glow", 0.085, (tx, 2.02, -0.62), n_seg=10, n_rings=6, scale_xyz=(0.9, 1.4, 0.9))
    return SceneNodeSpec(
        "Twins_HallOfTallyMarksCistern",
        visual=m,
        children=[SceneNodeSpec("TallyCisternCollider-convcolonly", collider=build_convex_box_collider((3.08, 2.49, 2.86), y0=0.0, cz=0.16))],
    )


def build_12_twins_mud_kettle_and_lookout_basins() -> SceneNodeSpec:
    """12. Twins_MudKettleAndLookoutBasins: Driven-post 78 C mud-pot boardwalk + Catch-Lookout piped stone eye-wash trough & rag-line."""
    m = MultiMatMeshBuilder("Twins_MudKettleAndLookoutBasins")
    # Left (-X = -0.95): Sinter-crusted 78 C geothermal mud-kettle crater + driven-post boardwalk & handrail
    kx, kz = -0.95, -0.10
    m.add_lathe("mudbrick_sinter", [(0.0, 0.0), (1.12, 0.0), (0.98, 0.32), (0.72, 0.36), (0.64, 0.16), (0.0, 0.16)], n_seg=16, offset=(kx, 0.0, kz))
    m.add_cylinder("mud_kettle", 0.65, 0.65, 0.04, n_seg=14, center=(kx, 0.24, kz))
    for bx_b, bz_b, br in ((-1.10, -0.18, 0.11), (-0.82, +0.06, 0.085), (-0.96, -0.26, 0.07)):
        m.add_sphere("mud_kettle", br, (bx_b, 0.26, bz_b), n_seg=10, n_rings=6, scale_xyz=(1.0, 0.65, 1.0))
    # Driven-pile timber boardwalk skirting +Z edge of mud-pot
    for px in (-1.85, -1.05, -0.25):
        for pz in (+0.62, +1.18):
            m.add_cylinder("weathered_larch", 0.055, 0.05, 0.46 if pz > 0.9 else 1.28, n_seg=8, center=(px, 0.23 if pz > 0.9 else 0.64, pz))
    for pi in range(9):
        m.add_box("weathered_larch", (0.18, 0.05, 0.68), (-1.85 + pi * 0.20, 0.46, +0.90))
    m.add_cylinder("weathered_larch", 0.032, 0.032, 1.76, n_seg=8, axis="x", center=(-1.05, 1.22, +0.62))
    # Right (+X = +1.15): Catch-Lookout Piped Basalt Alkali-Dust Eye-Wash Trough & Drying Rag-Line
    tx = +1.15
    m.add_box("granite_ashlar", (1.42, 0.72, 0.68), (tx, 0.36, +0.15))
    m.add_box("brackish_water", (1.20, 0.04, 0.46), (tx, 0.68, +0.15))
    m.add_polyline_tube("cast_bronze_patina", [(tx - 0.55, 0.02, -0.24), (tx - 0.55, 0.98, -0.24), (tx, 0.98, -0.12), (tx, 0.86, +0.04)], radius=0.028)
    # Rag-line between two tamarisk posts behind eye-wash basin with 4 alkali eye-cloths
    for rx_p in (tx - 0.68, tx + 0.68):
        m.add_cylinder("weathered_larch", 0.045, 0.04, 1.88, n_seg=8, center=(rx_p, 0.94, -0.45))
    m.add_tube_between("oilskin_canvas_rope", (tx - 0.68, 1.76, -0.45), (tx + 0.68, 1.72, -0.45), 0.010, n_seg=6)
    for ri in range(4):
        m.add_box("oilskin_canvas_rope", (0.22, 0.36, 0.02), (tx - 0.42 + ri * 0.28, 1.54, -0.45), rot=_rot_z(0.06 * ((ri % 2) - 0.5)))
    return SceneNodeSpec(
        "Twins_MudKettleAndLookoutBasins",
        visual=m,
        children=[SceneNodeSpec("MudKettleLookoutCollider-convcolonly", collider=build_convex_box_collider((4.05, 1.90, 2.45), y0=0.0))],
    )


def build_13_dasri_bowl_beast_breaking_corral() -> SceneNodeSpec:
    """13. Dasri_BowlBeastBreakingCorral: Tamarisk-post & mudbrick breaking-pen segment (snubbing post, shade fly & qadad water runnel)."""
    m = MultiMatMeshBuilder("Dasri_BowlBeastBreakingCorral")
    # Curved banco-mudbrick & lashed tamarisk-rail breaking corral arc
    for i in range(6):
        ang = -1.15 + i * (2.30 / 5.0)
        px, pz = math.sin(ang) * 2.15, -math.cos(ang) * 1.45 - 0.10
        m.add_cylinder("weathered_larch", 0.085, 0.072, 1.62, n_seg=8, center=(px, 0.81, pz))
        if i < 5:
            ang2 = -1.15 + (i + 1) * (2.30 / 5.0)
            nx, nz = math.sin(ang2) * 2.15, -math.cos(ang2) * 1.45 - 0.10
            m.add_tube_between("mudbrick_sinter", (px, 0.26, pz), (nx, 0.26, nz), 0.18, n_seg=6)
            for ry_r in (0.78, 1.24):
                m.add_tube_between("weathered_larch", (px, ry_r, pz), (nx, ry_r, nz), 0.045, n_seg=6)
    # Heavy Rope-Wrapped Central Snubbing Post at (0, 0, +0.15)
    m.add_lathe("mudbrick_sinter", [(0.42, 0.0), (0.36, 0.22), (0.0, 0.22)], n_seg=10, offset=(0.0, 0.0, +0.15))
    m.add_cylinder("weathered_larch", 0.15, 0.135, 1.74, n_seg=12, center=(0.0, 0.87, +0.15))
    for wy in np.linspace(0.75, 1.35, 7):
        m.add_torus("oilskin_canvas_rope", 0.152, 0.022, n_maj=14, n_min=6, offset=(0.0, float(wy), +0.15))
    # Slanted Oasis Canvas Shade Fly over rear-left quadrant
    for sx, sz, sh in ((-1.85, -0.85, 2.38), (-0.35, -1.48, 2.38), (-1.65, +0.55, 1.88), (-0.20, +0.25, 1.88)):
        m.add_cylinder("weathered_larch", 0.045, 0.04, sh, n_seg=8, center=(sx, 0.5 * sh, sz))
    m.add_box("oilskin_canvas_rope", (1.85, 0.03, 1.85), (-1.02, 2.14, -0.38), rot=_rot_x(0.24) @ _rot_z(-0.08))
    # Waterproof White Lime-Gypsum Qadad Water Runnel & Drinking Trough (+X = +1.35, +Z = +0.72)
    m.add_box("white_marble", (1.76, 0.38, 0.58), (+1.05, 0.19, +0.78))
    m.add_box("brackish_water", (1.52, 0.04, 0.36), (+1.05, 0.36, +0.78))
    m.add_box("white_marble", (0.95, 0.16, 0.24), (+2.15, 0.38, +0.78), rot=_rot_z(-0.14))
    return SceneNodeSpec(
        "Dasri_BowlBeastBreakingCorral",
        visual=m,
        children=[SceneNodeSpec("BowlBreakingCorralCollider-convcolonly", collider=build_convex_box_collider((4.75, 2.40, 3.05), y0=0.0))],
    )


def build_14_sewall_gate_bell_foghorn_cache() -> SceneNodeSpec:
    """14. SEWall_GateBellFoghornCache: Half-submerged toppled 4.5 m bronze Ancient acoustic fog-horn housing a Historian observation cache."""
    m = MultiMatMeshBuilder("SEWall_GateBellFoghornCache")
    # Tarn shoreline boulder & gravel bed with shallow tarn water skirt
    m.add_box("granite_ashlar", (4.80, 0.14, 2.60), (0.0, 0.07, 0.0))
    m.add_box("brackish_water", (2.60, 0.04, 2.30), (-1.00, 0.15, 0.0))
    for bi, (bx, bz) in enumerate(((-1.9, -0.8), (-0.6, +0.9), (+1.7, -0.7), (+1.9, +0.8))):
        m.add_rock_boulder("granite_ashlar", (0.42, 0.28, 0.36), base_y=0.0, cx=bx, cz=bz, seed=140 + bi)
    # Monumental Toppled 4.50 m Bronze Ancient Acoustic Exponential Fog-Horn (bell open toward +X)
    horn_prof = [
        (0.18, -2.25), (0.22, -1.55), (0.30, -0.75), (0.46, 0.05), (0.72, 0.85),
        (1.08, 1.65), (1.36, 2.25), (1.30, 2.25), (1.02, 1.65), (0.66, 0.85),
        (0.41, 0.05), (0.25, -0.75), (0.18, -2.20),
    ]
    # Tilted slightly so throat sits half-submerged at (-2.1, 0.42) and 2.7 m mouth opens at (+2.1, 1.38)
    m.add_lathe("cast_bronze_patina", horn_prof, n_seg=20, axis="x", rot=_rot_z(0.10), offset=(0.0, 1.16, 0.0))
    for rx_fl, rf_r in ((-1.45, 0.28), (-0.25, 0.48), (+0.95, 0.84)):
        m.add_annulus("copper_handu_plate", rf_r - 0.03, rf_r + 0.06, rx_fl - 0.04, rx_fl + 0.04, n_seg=18, axis="x", rot=_rot_z(0.10), offset=(0.0, 1.16, 0.0))
    # Sheltered Historian Observation Cache tucked inside the dry bronze horn mouth (+X = +1.35)
    m.add_box("weathered_larch", (0.95, 0.08, 1.10), (+1.32, 0.34, 0.0))
    m.add_box("oilskin_canvas_rope", (0.52, 0.28, 0.38), (+1.28, 0.52, -0.24))
    m.add_cylinder("copper_handu_plate", 0.08, 0.08, 0.44, n_seg=12, axis="z", center=(+1.42, 0.46, +0.22))
    m.add_sphere("ember_glow", 0.065, (+1.62, 0.48, +0.02), n_seg=10, n_rings=6)
    return SceneNodeSpec(
        "SEWall_GateBellFoghornCache",
        visual=m,
        children=[SceneNodeSpec("GateBellFoghornCollider-convcolonly", collider=build_convex_box_collider((4.80, 2.65, 2.75), y0=0.0))],
    )


def build_15_sewall_mirror_slump_and_seismo_vault() -> SceneNodeSpec:
    """15. SEWall_MirrorSlumpAndSeismoVault: Cantilevered Ancient laser-relay optical bunker module + Jade-Karst fractured seismograph vault w/ sealed Cataclysm cylinder."""
    m = MultiMatMeshBuilder("SEWall_MirrorSlumpAndSeismoVault")
    # Left (-X = -1.15): Slumped Cantilevered Ancient Laser-Relay Optical Bunker Module & Beryllium/Emerald Mirror
    m.add_rock_boulder("granite_ashlar", (1.05, 0.42, 0.95), base_y=0.0, cx=-1.15, cz=0.0, seed=151)
    b_rot = _rot_z(-0.18) @ _rot_x(0.10)
    m.add_box("ancient_fuselage", (1.76, 1.18, 1.48), (-1.10, 0.98, 0.0), rot=b_rot)
    m.add_annulus("riveted_iron_rust", 0.44, 0.56, 0.70, 0.84, n_seg=16, axis="z", rot=b_rot, offset=(-1.10, 0.98, 0.0))
    m.add_cylinder("ancient_optics", 0.44, 0.44, 0.06, n_seg=16, axis="z", center=(-1.04, 1.04, +0.76), rot=b_rot)
    # Right (+X = +1.25): Jade-Karst Fractured Seismograph Vault w/ Unbroken Sealed Cataclysm Recording Cylinder
    vx = +1.25
    m.add_box("basalt_tally", (1.68, 0.24, 1.56), (vx, 0.12, 0.0))
    for sx, sh in ((-0.68, 1.64), (+0.68, 1.32)):
        m.add_box("granite_ashlar", (0.26, sh, 1.48), (vx + sx, 0.24 + 0.5 * sh, 0.0))
    m.add_box("granite_ashlar", (1.68, 1.58, 0.26), (vx, 1.03, -0.62))
    # Fractured roof slab canted open to reveal intact precision bronze & glass Cataclysm seismograph drum
    m.add_box("granite_ashlar", (1.12, 0.16, 1.52), (vx - 0.28, 1.92, 0.0), rot=_rot_z(0.12))
    m.add_lathe("cast_bronze_patina", [(0.26, 0.24), (0.18, 0.72), (0.24, 0.78), (0.0, 0.78)], n_seg=12, offset=(vx, 0.0, +0.06))
    m.add_cylinder("copper_handu_plate", 0.16, 0.16, 0.52, n_seg=14, center=(vx, 1.08, +0.06))
    m.add_cylinder("ancient_optics", 0.23, 0.23, 0.68, n_seg=16, center=(vx, 1.12, +0.06))
    m.add_cylinder("cast_bronze_patina", 0.25, 0.25, 0.06, n_seg=16, center=(vx, 1.48, +0.06))
    return SceneNodeSpec(
        "SEWall_MirrorSlumpAndSeismoVault",
        visual=m,
        children=[SceneNodeSpec("MirrorSeismoCollider-convcolonly", collider=build_convex_box_collider((4.35, 2.15, 1.95), y0=0.0))],
    )


def build_16_sewall_copper_vein_frozen_stalker() -> SceneNodeSpec:
    """16. SEWall_CopperVeinFrozenStalker: Aufeis-encased frozen st_harpooner wreck + unlooted Geomancer battery-charging winch."""
    m = MultiMatMeshBuilder("SEWall_CopperVeinFrozenStalker")
    # Layered translucent Aufeis river-ice slab & frozen st_harpooner tripod walker wreck (-X = -0.75)
    m.add_box("granite_ashlar", (4.10, 0.12, 2.50), (0.0, 0.06, 0.0))
    m.add_box("rime_aufeis", (2.55, 0.42, 2.10), (-0.65, 0.33, 0.0))
    m.add_box("rime_aufeis", (1.90, 0.34, 1.55), (-0.70, 0.71, -0.05), rot=_rot_y(0.14))
    sx, sz = -0.72, 0.0
    # Canted armored Stalker carapace pod, red optic eye & 3 splayed jointed legs locked in ice + harpoon rail
    pod_rot = _rot_z(0.28) @ _rot_x(-0.16)
    m.add_sphere("riveted_iron_rust", 0.56, (sx, 1.34, sz), n_seg=12, n_rings=7, scale_xyz=(1.15, 0.82, 1.35), rot=pod_rot)
    m.add_sphere("ember_glow", 0.11, (sx + 0.14, 1.38, sz + 0.68), n_seg=10, n_rings=6)
    m.add_tube_between("riveted_iron_rust", (sx + 0.38, 1.48, sz - 0.45), (sx + 0.62, 1.98, sz + 1.05), 0.085, 0.055, n_seg=8)
    m.add_tube_between("cast_bronze_patina", (sx + 0.56, 1.85, sz + 0.68), (sx + 0.72, 2.18, sz + 1.38), 0.028, 0.006, n_seg=6)
    for la in (-2.1, 0.0, +2.0):
        kx, kz = sx + math.sin(la) * 0.88, sz - math.cos(la) * 0.82
        fx, fz = sx + math.sin(la) * 1.24, sz - math.cos(la) * 1.12
        m.add_tube_between("riveted_iron_rust", (sx, 1.18, sz), (kx, 1.46, kz), 0.075, 0.06, n_seg=8)
        m.add_tube_between("riveted_iron_rust", (kx, 1.46, kz), (fx, 0.24, fz), 0.06, 0.04, n_seg=8)
    # Encasing diagonal aufeis ice shards
    for ia in (0.4, 2.3, 4.4):
        m.add_crystal_prism("rime_aufeis", (sx + math.cos(ia) * 0.55, 0.45, sz + math.sin(ia) * 0.55), (0.25 * math.cos(ia), 0.92, 0.25 * math.sin(ia)), 0.22, 1.18, n_sides=6)
    # Right (+X = +1.32): Unlooted Geomancer Battery-Charging Winch Skid & Heavy Umbilical Cable
    wx = +1.32
    m.add_box("weathered_larch", (1.16, 0.14, 0.96), (wx, 0.19, +0.12))
    m.add_cylinder("copper_handu_plate", 0.26, 0.26, 0.56, n_seg=12, axis="z", center=(wx - 0.12, 0.58, +0.12))
    for dz in (-0.18, +0.42):
        m.add_cylinder("riveted_iron_rust", 0.34, 0.34, 0.05, n_seg=14, axis="z", center=(wx - 0.12, 0.58, dz))
    m.add_box("wayhouse_stencil_board", (0.38, 0.54, 0.52), (wx + 0.34, 0.53, +0.12))
    m.add_sphere("ancient_optics", 0.055, (wx + 0.34, 0.84, +0.12), n_seg=10, n_rings=6)
    m.add_polyline_tube("machine_wax_horn", [(wx - 0.12, 0.48, +0.12), (+0.42, 0.22, +0.34), (-0.18, 0.54, +0.26), (sx + 0.12, 1.14, sz + 0.18)], radius=0.032)
    return SceneNodeSpec(
        "SEWall_CopperVeinFrozenStalker",
        visual=m,
        children=[SceneNodeSpec("FrozenStalkerWinchCollider-convcolonly", collider=build_convex_box_collider((4.15, 2.22, 2.55), y0=0.0))],
    )


def build_17_outlaws_broken_count_and_salt_thirsters() -> SceneNodeSpec:
    """17. Outlaws_BrokenCountAndSaltThirsters: BF-02 81-wheel smashed ledger barricade + BF-05 culvert water-barrel toll-rack."""
    m = MultiMatMeshBuilder("Outlaws_BrokenCountAndSaltThirsters")
    # Left (-X = -1.10): BF-02 Broken-Count Outlaw Barricade — smashed tax-cart planks, impaled palm-leaf ledgers & 81-count wheel!
    bx = -1.10
    for si in range(5):
        sx = bx - 0.72 + si * 0.36
        m.add_tube_between("weathered_larch", (sx, 0.02, -0.35), (sx + 0.06, 1.38 + (si % 2) * 0.18, +0.42), 0.055, 0.035, n_seg=8)
    m.add_box("banded_brick_marble", (1.65, 0.48, 0.54), (bx, 0.24, -0.10))
    m.add_box("weathered_larch", (1.78, 0.24, 0.06), (bx, 0.78, +0.12), rot=_rot_z(0.08))
    # Smashed ledger bundles impaled on stakes + brazen 81-Count (9-spoke, 3-ring) Heresy Wheel!
    for lx_l in (bx - 0.48, bx + 0.44):
        m.add_box("thatch_frostoat", (0.34, 0.16, 0.24), (lx_l, 1.12, +0.28), rot=_rot_x(0.35))
    for wr in (0.58, 0.38):
        m.add_torus("copper_handu_plate", wr, 0.026, n_maj=18, n_min=6, axis="z", offset=(bx, 1.56, +0.18))
    for sp in range(9):
        sa = sp * TAU / 9.0
        m.add_tube_between("cast_bronze_patina", (bx, 1.56, +0.18), (bx + math.cos(sa) * 0.58, 1.56 + math.sin(sa) * 0.58, +0.18), 0.014, n_seg=6)
    # Right (+X = +1.15): BF-05 Salt-Thirsters Culvert Water-Barrel Toll-Rack & Locked Spigots
    tx = +1.15
    m.add_lathe("granite_ashlar", [(0.52, -0.68), (0.52, +0.68), (0.38, +0.68), (0.38, -0.68)], n_seg=12, axis="z", theta0=0.0, theta1=math.pi, offset=(tx, 0.0, 0.0))
    m.add_box("weathered_larch", (1.72, 0.12, 0.96), (tx, 0.58, 0.0))
    for cx_b in (tx - 0.46, tx + 0.46):
        m.add_cylinder("weathered_larch", 0.32, 0.32, 0.84, n_seg=12, axis="z", center=(cx_b, 0.96, 0.0))
        for hz in (-0.28, +0.28):
            m.add_annulus("riveted_iron_rust", 0.31, 0.335, hz - 0.02, hz + 0.02, n_seg=12, axis="z", offset=(cx_b, 0.96, 0.0))
        m.add_cylinder("cast_bronze_patina", 0.028, 0.022, 0.14, n_seg=8, axis="z", center=(cx_b, 0.84, +0.46))
    # Toll-gate drop-bar & red-chalk warning sign
    m.add_cylinder("weathered_larch", 0.055, 0.05, 1.62, n_seg=8, center=(tx + 0.86, 0.81, +0.38))
    m.add_box("machine_wax_horn", (0.48, 0.36, 0.04), (tx + 0.86, 1.38, +0.44))
    return SceneNodeSpec(
        "Outlaws_BrokenCountAndSaltThirsters",
        visual=m,
        children=[SceneNodeSpec("OutlawsBrokenSaltCollider-convcolonly", collider=build_convex_box_collider((4.30, 2.18, 1.55), y0=0.0))],
    )


def build_18_outlaws_glass_eaters_and_tin_skulls() -> SceneNodeSpec:
    """18. Outlaws_GlassEatersAndTinSkulls: BF-06 bootleg fireclay retort still & kerosene drums + BF-07 Tin-Skulls half-buried aircraft fuselage gate w/ Stalker scrap totems & machine-wax cauldron."""
    m = MultiMatMeshBuilder("Outlaws_GlassEatersAndTinSkulls")
    # Left (-X = -1.65): BF-06 Glass-Eaters Bootleg Fireclay Retort Still & Salvaged Kerosene Drums
    sx = -1.65
    m.add_box("mudbrick_sinter", (1.12, 0.56, 0.96), (sx, 0.28, -0.15))
    m.add_sphere("ember_glow", 0.18, (sx, 0.18, +0.32), n_seg=8, n_rings=5)
    m.add_lathe("mudbrick_sinter", [(0.26, 0.56), (0.36, 0.82), (0.20, 1.18), (0.08, 1.34), (0.0, 1.34)], n_seg=12, offset=(sx, 0.0, -0.15))
    m.add_polyline_tube("copper_handu_plate", [(sx, 1.30, -0.15), (sx + 0.38, 1.38, +0.05), (sx + 0.68, 0.94, +0.18)], radius=0.028)
    for dx, dz in ((sx + 0.68, +0.18), (sx - 0.54, +0.56)):
        m.add_cylinder("riveted_iron_rust", 0.28, 0.28, 0.86, n_seg=12, center=(dx, 0.43, dz))
        for ry_d in (0.28, 0.58):
            m.add_torus("riveted_iron_rust", 0.285, 0.016, n_maj=12, n_min=5, offset=(dx, ry_d, dz))
    # Right (+X = +0.75): BF-07 Tin-Skulls Half-Buried Ancient Aircraft Fuselage Arch Gate, Stalker Scrap Totems & Machine-Wax Cauldron!
    gx = +0.75
    # Half-cylindrical riveted duralumin aircraft fuselage arch forming a 2.6 m gateway!
    m.add_lathe("ancient_fuselage", [(1.35, -0.85), (1.35, +0.85), (1.22, +0.85), (1.22, -0.85)], n_seg=16, axis="z", theta0=0.0, theta1=math.pi, offset=(gx, 0.0, 0.0))
    for wz in (-0.38, +0.38):
        for wa in (0.55, 2.59):
            m.add_annulus("riveted_iron_rust", 0.16, 0.22, -0.04, +0.04, n_seg=10, axis="x", rot=_rot_z(wa - 0.5 * math.pi), offset=(gx + math.cos(wa) * 1.30, math.sin(wa) * 1.30, wz))
    # Flanking Stalker-Scrap Totem Poles & Bubbling Machine-Wax Offering Cauldron
    for tx_s in (gx - 1.48, gx + 1.48):
        m.add_cylinder("riveted_iron_rust", 0.06, 0.045, 2.38, n_seg=8, center=(tx_s, 1.19, +0.55))
        m.add_sphere("riveted_iron_rust", 0.22, (tx_s, 2.36, +0.55), n_seg=10, n_rings=6, scale_xyz=(0.9, 1.1, 1.2))
        m.add_sphere("ember_glow", 0.055, (tx_s, 2.36, +0.76), n_seg=8, n_rings=5)
    m.add_lathe("riveted_iron_rust", [(0.18, 0.0), (0.32, 0.24), (0.30, 0.52), (0.0, 0.52)], n_seg=12, offset=(gx, 0.0, +0.82))
    m.add_cylinder("machine_wax_horn", 0.27, 0.27, 0.04, n_seg=12, center=(gx, 0.51, +0.82))
    return SceneNodeSpec(
        "Outlaws_GlassEatersAndTinSkulls",
        visual=m,
        children=[
            SceneNodeSpec("GlassEatersStillCollider-convcolonly", collider=build_convex_box_collider((1.95, 1.45, 1.80), y0=0.0, cx=sx, cz=0.10)),
            SceneNodeSpec("TinSkullsGatePiersCollider-convcolonly", collider=build_convex_box_collider((3.20, 2.55, 1.85), y0=0.0, cx=gx, cz=0.0)),
        ],
    )


def build_19_stalker_gate_kept_wayhouse_and_tank() -> SceneNodeSpec:
    """19. StalkerGate_KeptWayhouseAndTank: Crouched drystone-basalt wind-slot bothy (6.5 x 4.5 x 3.2 m) + 2,500 L freeze-jacketed riveted iron water tank, fodder bin & stencil tally-board."""
    m = MultiMatMeshBuilder("StalkerGate_KeptWayhouseAndTank")
    # Crouched Battered Drystone-Basalt Bothy (6.50 x 4.50 x 3.20 m) centered at (-0.65, 0, 0)
    bx = -0.65
    m.add_box("basalt_tally", (6.50, 0.24, 4.50), (bx, 0.12, 0.0))
    # Thick battered drystone walls rising to eaves y = 2.15 m + heavy corbelled basalt-slab roof peaking at y = 3.20 m
    m.add_box("granite_ashlar", (6.24, 1.92, 4.24), (bx, 1.20, 0.0))
    for sgn in (-1.0, +1.0):
        m.add_box("basalt_tally", (6.50, 0.26, 2.48), (bx, 2.64, sgn * 1.04), rot=_rot_x(sgn * 0.44))
    m.add_box("granite_ashlar", (6.50, 0.22, 0.56), (bx, 3.09, 0.0))
    # Baffled Wind-Slot Entrance Vestibule on +Z wall & Squat Smoke-Flue Chimney
    m.add_box("granite_ashlar", (1.68, 1.86, 0.96), (bx - 0.85, 1.17, +2.38))
    m.add_box("weathered_larch", (0.86, 1.56, 0.10), (bx - 0.25, 1.02, +2.42))
    m.add_box("granite_ashlar", (0.68, 0.65, 0.68), (bx - 1.95, 3.05, -0.55))
    # Kept Wayhouse Stencil Tally-Board mounted beside entrance (+Z = +2.15)
    m.add_box("wayhouse_stencil_board", (1.28, 0.82, 0.06), (bx + 1.45, 1.38, +2.14))
    # Right (+X = +3.55): 2,500 L Freeze-Jacketed Riveted Iron Water Tank (~1.42 m diam x 1.70 m cylindrical shell) + Larch Fodder Bin!
    tx, tz = +3.55, -0.45
    m.add_box("granite_ashlar", (1.68, 0.42, 1.68), (tx, 0.21, tz))
    m.add_cylinder("oilskin_canvas_rope", 0.74, 0.74, 1.62, n_seg=16, center=(tx, 1.23, tz))
    m.add_cylinder("riveted_iron_rust", 0.71, 0.71, 1.78, n_seg=16, center=(tx, 1.25, tz))
    for hy in (0.64, 1.24, 1.84):
        m.add_annulus("riveted_iron_rust", 0.73, 0.765, hy - 0.025, hy + 0.025, n_seg=16, offset=(tx, 0.0, tz))
    m.add_lathe("riveted_iron_rust", [(0.74, 2.14), (0.14, 2.42), (0.0, 2.42)], n_seg=16, offset=(tx, 0.0, tz))
    m.add_cylinder("cast_bronze_patina", 0.045, 0.038, 0.28, n_seg=8, axis="z", center=(tx, 0.62, tz + 0.78))
    # Weather-tight Larch Fodder Bin (+X = +3.45, +Z = +1.35)
    m.add_box("weathered_larch", (1.48, 0.92, 1.06), (+3.45, 0.46, +1.35))
    m.add_box("riveted_iron_rust", (1.56, 0.08, 1.16), (+3.45, 0.98, +1.35), rot=_rot_x(0.16))
    return SceneNodeSpec(
        "StalkerGate_KeptWayhouseAndTank",
        visual=m,
        children=[
            SceneNodeSpec("KeptWayhouseBothyCollider-convcolonly", collider=build_convex_box_collider((6.50, 3.20, 4.75), y0=0.0, cx=bx, cz=0.0)),
            SceneNodeSpec("FreezeTankFodderCollider-convcolonly", collider=build_convex_box_collider((1.75, 2.42, 3.80), y0=0.0, cx=+3.50, cz=+0.45)),
        ],
    )


def build_20_frontier_rangers_last_cairn_and_sill_stones() -> SceneNodeSpec:
    """20. Frontier_RangersLastCairnAndSillStones: Wind-scoured Rangers' Last Cairn (cracked goggles, empty canisters & brass sighting-tube locked on Hub 01) + Great Chasm Sill Hum contour-carved boundary stone & Arete Way iron safety stanchions."""
    m = MultiMatMeshBuilder("Frontier_RangersLastCairnAndSillStones")
    # Center-Left (-X = -0.85): Wind-Scoured Rangers' Last Cairn w/ Brass Sighting-Tube locked on Hub 01, Cracked Goggles & Canisters
    cx = -0.85
    for tier, r_c, cnt in ((0, 0.72, 8), (1, 0.54, 7), (2, 0.36, 5), (3, 0.20, 3)):
        for k in range(cnt):
            a = k * TAU / cnt + tier * 0.4
            m.add_rock_boulder("granite_ashlar", (0.24 - tier * 0.03, 0.20, 0.22 - tier * 0.03), base_y=tier * 0.32, cx=cx + math.cos(a) * r_c, cz=math.sin(a) * r_c, seed=200 + tier * 10 + k)
    m.add_rock_boulder("basalt_tally", (0.28, 0.34, 0.26), base_y=1.12, cx=cx, cz=0.0, seed=240)
    # Locked Brass Ranger Sighting-Tube bolted atop cairn aimed straight along Hub 01 bearing
    m.add_box("riveted_iron_rust", (0.16, 0.26, 0.16), (cx, 1.82, 0.0))
    m.add_tube_between("copper_handu_plate", (cx - 0.12, 1.94, -0.44), (cx + 0.12, 2.04, +0.48), 0.055, 0.072, n_seg=12)
    m.add_cylinder("ancient_optics", 0.064, 0.064, 0.02, n_seg=12, axis="z", center=(cx + 0.12, 2.04, +0.48))
    # Cracked Ranger dust-goggles & 3 empty filter/oxygen canisters wedged into cairn stones
    for gx_g in (cx - 0.07, cx + 0.07):
        m.add_annulus("cast_bronze_patina", 0.038, 0.055, -0.02, +0.02, n_seg=10, axis="z", offset=(gx_g, 0.96, +0.52))
        m.add_cylinder("ancient_optics", 0.038, 0.038, 0.015, n_seg=10, axis="z", center=(gx_g, 0.96, +0.52))
    for ci, (can_x, can_z) in enumerate(((cx - 0.42, +0.58), (cx - 0.18, +0.68), (cx + 0.32, +0.56))):
        m.add_cylinder("riveted_iron_rust", 0.065, 0.065, 0.28, n_seg=10, axis="x", center=(can_x, 0.08, can_z), rot=_rot_y(0.35 * ci))
    # Center-Right (+X = +0.75): Great Chasm Sill Hum-Contour Carved Boundary Monolith
    sx = +0.75
    m.add_box("basalt_tally", (0.86, 0.20, 0.72), (sx, 0.10, -0.15))
    m.add_box("four_tongue_script", (0.64, 1.62, 0.36), (sx, 1.01, -0.15))
    for cr in (0.10, 0.18, 0.26):
        m.add_torus("cast_bronze_patina", cr, 0.010, n_maj=14, n_min=5, axis="z", offset=(sx, 1.22, +0.04))
    # Front (+Z = +0.92): Siphon Pits Arete Way Knife-Edge Forged Iron Safety Stanchions & Heavy Catenary Chain
    st_xs = (-1.65, 0.0, +1.65)
    for x_st in st_xs:
        m.add_box("granite_ashlar", (0.32, 0.14, 0.32), (x_st, 0.07, +0.92))
        m.add_cylinder("riveted_iron_rust", 0.042, 0.035, 1.12, n_seg=8, center=(x_st, 0.63, +0.92))
        m.add_torus("riveted_iron_rust", 0.055, 0.014, n_maj=10, n_min=5, axis="z", offset=(x_st, 1.22, +0.92))
    for seg_i in range(2):
        x0, x1 = st_xs[seg_i], st_xs[seg_i + 1]
        c_pts = [(x0 + (x1 - x0) * (k / 6.0), 1.20 - 0.18 * math.sin(math.pi * k / 6.0), +0.92) for k in range(7)]
        m.add_polyline_tube("riveted_iron_rust", c_pts, radius=0.018, n_seg=6)
    return SceneNodeSpec(
        "Frontier_RangersLastCairnAndSillStones",
        visual=m,
        children=[SceneNodeSpec("RangersCairnSillCollider-convcolonly", collider=build_convex_box_collider((3.65, 2.12, 2.05), y0=0.0))],
    )


# ==============================================================================
# 5. MULTI-ROOT BINARY GLTF 2.0 (.GLB) EXPORTER & METRIC VERIFIER
# ==============================================================================

def export_frontier_setpieces_glb(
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
            "name": "mat_rime_aufeis",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "emissiveFactor": [0.06, 0.14, 0.22],
            "pbrMetallicRoughness": {"baseColorFactor": [0.76, 0.90, 0.98, 0.84], "metallicFactor": 0.06, "roughnessFactor": 0.14},
        },
        {
            "name": "mat_brackish_water",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {"baseColorFactor": [0.15, 0.36, 0.38, 0.72], "metallicFactor": 0.05, "roughnessFactor": 0.06},
        },
        {
            "name": "mat_mud_kettle",
            "emissiveFactor": [0.08, 0.05, 0.02],
            "pbrMetallicRoughness": {"baseColorFactor": [0.46, 0.42, 0.36, 1.0], "metallicFactor": 0.02, "roughnessFactor": 0.24},
        },
        {
            "name": "mat_ancient_optics",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "emissiveFactor": [0.08, 0.38, 0.34],
            "pbrMetallicRoughness": {"baseColorFactor": [0.24, 0.82, 0.74, 0.82], "metallicFactor": 0.35, "roughnessFactor": 0.08},
        },
        {
            "name": "mat_ember_glow",
            "emissiveFactor": [1.45, 0.58, 0.10],
            "pbrMetallicRoughness": {"baseColorFactor": [1.0, 0.68, 0.18, 1.0], "metallicFactor": 0.08, "roughnessFactor": 0.22},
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
        nd: Dict[str, Any] = {"name": spec.name, "translation": [round(float(c), 5) for c in spec.translation]}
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
                    a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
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
        "asset": {"version": "2.0", "generator": "Krator Tier 4 build_frontier_trailside_setpieces.py"},
        "scene": 0,
        "scenes": [{"name": "FrontierTrailsideSetpieces", "nodes": root_indices}],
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
    print("=== Building Tier 4 Frontier, Cut, Ardent, Catch/Bowl & Stalker Range Setpieces ===")
    atlases_jpg = synthesize_frontier_atlases()

    builders = [
        build_01_jimjam_handu_boundary_and_veil_gnomon(),
        build_02_cut_hyperbamboo_camp_set(),
        build_03_port_visas_breached_crane_and_listening_horn(),
        build_04_ardent_tolbooth_dueling_ring(),
        build_05_ardent_peat_cruach_and_tin_buddle(),
        build_06_vaktberg_screamer_abatis_and_horn(),
        build_07_free_clans_nine_clan_boundary_pillar(),
        build_08_catch_bitta_ash_boiling_hearth(),
        build_09_godsgate_four_tongue_rime_shrine(),
        build_10_white_gills_core_archive_and_bloomery(),
        build_11_twins_hall_of_tally_marks_cistern(),
        build_12_twins_mud_kettle_and_lookout_basins(),
        build_13_dasri_bowl_beast_breaking_corral(),
        build_14_sewall_gate_bell_foghorn_cache(),
        build_15_sewall_mirror_slump_and_seismo_vault(),
        build_16_sewall_copper_vein_frozen_stalker(),
        build_17_outlaws_broken_count_and_salt_thirsters(),
        build_18_outlaws_glass_eaters_and_tin_skulls(),
        build_19_stalker_gate_kept_wayhouse_and_tank(),
        build_20_frontier_rangers_last_cairn_and_sill_stones(),
    ]

    total_tris, total_bytes, stats = export_frontier_setpieces_glb(OUT_GLB_PATH, builders, atlases_jpg)
    mib = total_bytes / (1024.0 * 1024.0)

    print(f"\n{'#':>2} | {'Root Assembly Name':<42} | {'Tris':>6} | {'Size W x D x H (m)':<22} | {'Y Range (m)':<18}")
    print("-" * 104)
    failures: List[str] = []
    for idx, (nm, tris, bmin, bmax) in enumerate(stats, 1):
        span = bmax - bmin
        print(
            f"{idx:>2} | {nm:<42} | {tris:>6,d} | "
            f"{span[0]:5.2f} x {span[2]:4.2f} x {span[1]:4.2f} m | [{bmin[1]:+6.3f}, {bmax[1]:+6.3f}]"
        )
        if abs(bmin[1]) > 0.025:
            failures.append(f"{nm} base y_min={bmin[1]:.3f} deviates from y=0.000 m!")

    print("-" * 104)
    print(f"[GLB] {OUT_GLB_PATH.relative_to(REPO_ROOT).as_posix()} -> {total_tris:,d} total triangles, {mib:.3f} MiB (limit <= 4.000 MiB)")
    if mib > 4.00:
        failures.append(f"GLB size {mib:.3f} MiB exceeds 4.00 MiB budget!")
    if len(stats) != 20:
        failures.append(f"Expected 20 root assemblies, got {len(stats)}!")

    if failures:
        for msg in failures:
            print(f"[FAIL] {msg}")
        raise AssertionError("; ".join(failures))
    print("[OK] All 20 Open-World Frontier Setpiece Assemblies generated cleanly!")


if __name__ == "__main__":
    main()
