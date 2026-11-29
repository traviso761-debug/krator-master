#!/usr/bin/env python3
"""
Procedural Hero Station Rig Generator — Tier 2 Frontier, Ardent, Jimjam, Cut/Dilihan, Catch/Bowl & Stalker Range
Outputs all 20 articulated multi-node glTF 2.0 (.glb) interactive stations:
  - Group A (godot/data/jimjam/, 4 rigs):
      1. jj_companion_bell_escapement_rig.glb
      2. jj_kauntavan_block_press_rig.glb
      3. jj_kulam_shaduf_screw_rig.glb
      4. jj_updraft_clinker_kiln_rig.glb
  - Group B (godot/data/ardent/, 6 rigs — strict clay=0 cast tin-bronze & oak/larch cooperage canon):
      5. ard_swan_neck_pot_still_rig.glb
      6. ard_bronze_bell_gun_casting_pit.glb
      7. ard_cooperage_charring_cresset_rig.glb
      8. ard_saltpeter_bronze_stamp_mill.glb
      9. ard_tolbooth_muster_bell_rig.glb
     10. ard_vaktberg_screamer_cresset_rig.glb
  - Group C (godot/data/dilihan/, 3 rigs):
     11. dil_aidol_quiet_copy_lathe.glb
     12. dil_kotgeta_tin_stamp_mill.glb
     13. iziz_palace_signal_heliograph_rig.glb
  - Group D (godot/data/catch_bowl/ & godot/data/stalker_range/, 7 rigs):
     14. catch_bab_al_hawa_shaft_winch.glb
     15. gills_pipe_corer_gashouse_rig.glb
     16. twins_sinter_weighbridge_rig.glb
     17. twins_red_cistern_portcullis_rig.glb
     18. dasri_saqiya_salt_rake_rig.glb
     19. stalker_pneumatic_gategun_turret.glb
     20. siphon_arete_rim_windlass.glb

Conventions (matching build_rajas_eye_telescope.py):
  - 1.0 unit = 1.00 m, +Y up, right-handed glTF 2.0, floor origin y = 0.000 m.
  - Shared compact 2x 1024x1024 PBR atlases (Albedo + ORM + Normal) blending verified (>2048B)
    textures from core/materials/library/ so every .glb stays <= 1.8 MiB and 6,000..22,000 tris.
  - Every Pivot_* node is a pure empty Node3D at its exact mechanical hinge/axle/slide datum.
  - Every *-convcolonly collider sits strictly under the stationary base node (0 under Pivot_*).
"""

from __future__ import annotations

import io
import json
import math
import os
import re
import struct
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
DATA_DIR = REPO_ROOT / "godot" / "data"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. JAMTOKKU & URNES VECTOR INSCRIPTION HELPERS
# ==============================================================================

JAMTOKKU_CURL = "M11 7 Q5 1 3 7 Q2 12 8 11"
JAMTOKKU_LONG = "M33 32 Q40 24 36 14"
JAMTOKKU_LJ = {
    "a": ("M29 13 Q9 6 8 22 Q8 35 20 34 Q30 32 30 18 Q30 30 34 35", False),
    "e": ("M10 22 Q32 22 30 14 Q24 6 14 10 Q6 16 8 26 Q12 36 30 32", False),
    "i": ("M20 15 Q16 27 20 34 Q24 38 30 32 M18 7 Q20 4 22 7 Q20 10 18 7", False),
    "o": ("M20 8 Q6 8 7 22 Q8 35 20 35 Q32 35 33 22 Q33 9 21 9 Q27 13 24 19", False),
    "u": ("M8 10 Q8 34 20 34 Q32 34 32 10 Q32 26 36 34", False),
    "t": ("M8 15 Q20 11 32 15 M20 7 Q16 26 20 33 Q26 38 32 30", False),
    "ṭ": ("M8 15 Q20 11 32 15 M20 7 Q16 26 20 33 Q26 38 32 30", True),
    "k": ("M11 4 Q10 22 11 36 M30 12 Q16 20 12 24 Q24 26 32 36", False),
    "j": ("M24 13 Q24 30 22 36 Q16 42 8 34 M22 5 Q24 2 26 5 Q24 8 22 5", False),
    "s": ("M30 10 Q18 4 12 12 Q8 20 20 22 Q32 24 28 32 Q22 40 8 32", False),
    "f": ("M29 8 Q18 3 18 14 Q18 28 16 38 M9 20 Q18 18 29 22", False),
    "v": ("M8 12 Q14 34 20 36 Q26 34 32 12 Q34 8 30 8", False),
    "n": ("M10 34 Q10 14 20 14 Q30 14 30 34", False),
    "r": ("M11 34 Q10 19 13 16 Q21 10 31 16", False),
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


def draw_jamtokku_block(
    draw: ImageDraw.ImageDraw,
    bx: float,
    by: float,
    size: float,
    top_keys: List[Tuple[str, bool]],
    bot_keys: List[Tuple[str, bool]],
    color: int = 255,
    width: int = 2,
) -> None:
    sc_box = size / 64.0
    r = max(2, int(10 * sc_box))
    draw.rounded_rectangle(
        [bx + 2 * sc_box, by + 2 * sc_box, bx + 62 * sc_box, by + 62 * sc_box],
        radius=r,
        outline=color,
        width=max(1, width),
    )
    for row_idx, items in enumerate([top_keys, bot_keys]):
        if not items:
            continue
        y0 = 6.0 if row_idx == 0 else 34.0
        rh = 26.0 if bot_keys else 48.0
        n = len(items)
        cw = 50.0 / n
        sc = min(cw * 0.85, rh) / 40.0
        for idx, (k, is_long) in enumerate(items):
            if k not in JAMTOKKU_LJ:
                continue
            p_str, has_curl = JAMTOKKU_LJ[k]
            gx = bx + (7.0 + idx * cw + (cw - 40.0 * sc) * 0.5) * sc_box
            gy = by + (y0 + (rh - 40.0 * sc) * 0.5) * sc_box
            gsc = sc * sc_box
            for st in _sample_svg_quad_path(p_str, gx, gy, gsc):
                draw.line(st, fill=color, width=max(1, width))
            if has_curl:
                for st in _sample_svg_quad_path(JAMTOKKU_CURL, gx, gy, gsc):
                    draw.line(st, fill=color, width=max(1, width))
            if is_long:
                for st in _sample_svg_quad_path(JAMTOKKU_LONG, gx, gy, gsc):
                    draw.line(st, fill=color, width=max(1, width))


# ==============================================================================
# 2. COMPACT 2x 1024x1024 PBR TEXTURE ATLAS SYNTHESIS (<= 1.8 MiB PER GLB)
# ==============================================================================

ATLAS_SIZE = 1024
QUAD_SIZE = 512
TILE_CORE = 480
TILE_GUTTER = 16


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


def _make_tileable(arr: np.ndarray, blend_px: int = 40) -> np.ndarray:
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


def _height_to_normal(height: np.ndarray, strength: float = 2.4) -> np.ndarray:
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


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.55) -> np.ndarray:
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
    ix = (np.arange(QUAD_SIZE) - TILE_GUTTER) % TILE_CORE
    iy = (np.arange(QUAD_SIZE) - TILE_GUTTER) % TILE_CORE
    x0, y0 = qx * QUAD_SIZE, qy * QUAD_SIZE
    atlas_alb[y0 : y0 + QUAD_SIZE, x0 : x0 + QUAD_SIZE] = alb[np.ix_(iy, ix)]
    atlas_orm[y0 : y0 + QUAD_SIZE, x0 : x0 + QUAD_SIZE] = orm[np.ix_(iy, ix)]
    atlas_nrm[y0 : y0 + QUAD_SIZE, x0 : x0 + QUAD_SIZE] = nrm[np.ix_(iy, ix)]


def _uv_in_quadrant(uv: np.ndarray, qx: int, qy: int, v_min: float = 0.0, v_max: float = 1.0) -> np.ndarray:
    out = np.empty_like(uv, dtype=np.float32)
    u = np.clip(uv[:, 0], 0.0, 1.0)
    v = v_min + np.clip(uv[:, 1], 0.0, 1.0) * (v_max - v_min)
    out[:, 0] = (qx * float(QUAD_SIZE) + float(TILE_GUTTER) + u * float(TILE_CORE)) / float(ATLAS_SIZE)
    out[:, 1] = (qy * float(QUAD_SIZE) + float(TILE_GUTTER) + v * float(TILE_CORE)) / float(ATLAS_SIZE)
    return out


def synthesize_shared_atlases() -> Tuple[bytes, bytes, bytes, bytes, bytes, bytes]:
    """
    Synthesize 2x 1024x1024 PBR atlases blending verified library maps:
      Atlas 0 (Metals, Stalker White-Enamel & Engraved Scales):
        Q0 (0,0): copper (0..0.66) + white_enamel (0.72..1.00)
        Q1 (1,0): brass (0..0.58) + brass_scale (0.64..1.00 Jamtokku/Urnes dial relief)
        Q2 (0,1): bronze (0..0.64 cast tin-bronze) + dark_iron (0.70..1.00 wrought iron/plumbago)
        Q3 (1,1): verdigris (0..0.66 patinated bell-bronze) + mirror_silver (0.72..1.00 silvered mirror/steel)
      Atlas 1 (Masonry, Regional Stones, Coopered Oak/Teak & Hyperbamboo):
        Q0 (0,0): banded_brick (0..0.56 Jimjam/Dilihan brick) + clinker_black (0.62..1.00 vitrified clinker/peat)
        Q1 (1,0): marble_brucite (0..0.56 Cut marble/brucite/halite) + sinter_granite (0.62..1.00 Highland granite/sinter/antler)
        Q2 (0,1): basalt (0..1.00 carved dark Krator basalt & skarn)
        Q3 (1,1): timber_oak_teak (0..0.56 coopered oak/teak/larch) + bamboo_rope (0.62..1.00 hyperbamboo & hemp/loam)
    """
    S = TILE_CORE
    print("[PBR] Loading verified (>2048B) library maps from core/materials/library/ ...")

    def _lib_rgb(name: str, fn: str, fallback: float) -> np.ndarray:
        m = _load_lib_map(name, fn, S)
        return _make_tileable(m) if m is not None else np.full((S, S, 3), fallback, np.float32)

    def _lib_nrm(name: str, fn: str) -> np.ndarray:
        m = _load_lib_map(name, fn, S)
        if m is not None:
            return _make_tileable(m)
        return np.dstack([np.full((S, S), 0.5), np.full((S, S), 0.5), np.ones((S, S))]).astype(np.float32)

    def _lib_gr(name: str, fn: str, fallback: float) -> np.ndarray:
        m = _load_lib_gray(name, fn, S)
        return _make_tileable(m) if m is not None else np.full((S, S), fallback, np.float32)

    paktong_alb = _lib_rgb("metal.paktong.brushed", "albedo.jpg", 0.72)
    paktong_nrm = _lib_nrm("metal.paktong.brushed", "normal.jpg")
    paktong_rgh = _lib_gr("metal.paktong.brushed", "roughness.png", 0.34)

    steel_alb = _lib_rgb("metal.steel.hammered", "albedo.jpg", 0.55)
    steel_nrm = _lib_nrm("metal.steel.hammered", "normal.jpg")
    steel_rgh = _lib_gr("metal.steel.hammered", "roughness.png", 0.45)

    brick_cap_alb = _lib_rgb("brick.band.capricho", "albedo.jpg", 0.58)
    brick_cap_nrm = _lib_nrm("brick.band.capricho", "normal.jpg")
    brick_haz_alb = _lib_rgb("brick.hazarbaf.buff_rose", "albedo.jpg", 0.64)

    ganch_alb = _lib_rgb("plaster.ganch.carved", "albedo.jpg", 0.88)
    ganch_nrm = _lib_nrm("plaster.ganch.carved", "normal.jpg")

    obs_alb = _lib_rgb("stone.obsidian.pancake_flaked", "albedo.jpg", 0.22)
    obs_nrm = _lib_nrm("stone.obsidian.pancake_flaked", "normal.jpg")

    kashi_alb = _lib_rgb("tile.kashi.teal_relief", "albedo.jpg", 0.45)
    wood_alb = _lib_rgb("wood.beam", "albedo.jpg", 0.48)
    wood_nrm = _lib_nrm("wood.beam", "normal.jpg")
    adzed_alb = _lib_rgb("wood.totem.adzed", "albedo.jpg", 0.45)

    yy, xx = np.meshgrid(
        np.linspace(0.0, 1.0, S, endpoint=False, dtype=np.float32),
        np.linspace(0.0, 1.0, S, endpoint=False, dtype=np.float32),
        indexing="ij",
    )

    m_alb = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    m_orm = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    m_nrm = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)

    # --- Atlas 0, Q0: Hammered Riveted Copper (0..0.66) + Stalker White Enamel (0.72..1.00) ---
    fbm1 = _periodic_fbm(S, [2, 5, 11], [0.55, 0.30, 0.15], seed=11)
    plum = 0.78 + 0.32 * (paktong_alb.mean(axis=-1) - 0.5)
    cu_alb = 0.56 * np.stack([0.84 * plum, 0.44 * plum, 0.27 * plum], axis=-1) + 0.44 * np.stack(
        [0.72 + 0.14 * fbm1, 0.36 + 0.10 * fbm1, 0.21 + 0.06 * fbm1], axis=-1
    )
    du_e = np.minimum(xx, 1.0 - xx)
    dv_e = np.minimum(yy, np.abs(yy - 0.33))
    seam = np.clip(np.exp(-((du_e / 0.010) ** 2)) + np.exp(-((dv_e / 0.010) ** 2)), 0.0, 1.0)
    cu_alb *= 1.0 - 0.26 * seam[..., None]
    cu_rgh = np.clip(0.24 + 0.16 * (paktong_rgh - 0.4) + 0.16 * seam, 0.14, 0.56)
    cu_met = np.full((S, S), 0.96, dtype=np.float32)
    cu_ao = np.clip(1.0 - 0.32 * seam, 0.55, 1.0)
    cu_h = -0.45 * seam + 0.12 * fbm1

    r_en = int(0.69 * S)
    scour = steel_alb[r_en:, :, :].mean(axis=-1)
    en_base = np.stack([0.87 + 0.08 * (scour - 0.5), 0.88 + 0.08 * (scour - 0.5), 0.86 + 0.07 * (scour - 0.5)], axis=-1)
    # Subtle red Stalker unit stripe along v ~ 0.84..0.88
    v_sub = yy[r_en:, :]
    red_stripe = ((v_sub > 0.84) & (v_sub < 0.875)).astype(np.float32) * (0.65 + 0.35 * fbm1[r_en:, :])
    wear_chip = (fbm1[r_en:, :] > 0.80).astype(np.float32) * 0.45
    en_alb = en_base * (1.0 - red_stripe[..., None]) + np.array([0.74, 0.16, 0.13], np.float32) * red_stripe[..., None]
    en_alb = en_alb * (1.0 - wear_chip[..., None]) + np.array([0.36, 0.38, 0.41], np.float32) * wear_chip[..., None]
    cu_alb[r_en:, :, :] = en_alb
    cu_rgh[r_en:, :] = np.clip(0.28 + 0.25 * wear_chip + 0.10 * (1.0 - scour), 0.20, 0.68)
    cu_met[r_en:, :] = 0.12 + 0.72 * wear_chip
    cu_ao[r_en:, :] = 0.94 - 0.12 * wear_chip
    cu_h[r_en:, :] = 0.10 * scour - 0.22 * wear_chip
    q0_nrm = _blend_normals(_height_to_normal(cu_h, 2.8), steel_nrm, 0.42)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 0, 0, np.clip(cu_alb, 0, 1), np.stack([cu_ao, cu_rgh, cu_met], -1), q0_nrm)

    # --- Atlas 0, Q1: Calamine Brass (0..0.58) + Engraved Jamtokku/Urnes Scale (0.64..1.00) ---
    fbm2 = _periodic_fbm(S, [2, 6, 13], [0.50, 0.35, 0.15], seed=22)
    lathe = 0.90 + 0.24 * (paktong_alb.mean(axis=-1) - 0.5) + 0.05 * np.sin(TAU * yy * 36.0)
    br_alb = np.stack([0.88 * lathe, 0.72 * lathe, 0.34 * lathe], axis=-1)
    br_rgh = np.clip(0.21 + 0.14 * (paktong_rgh - 0.42) + 0.05 * fbm2, 0.12, 0.44)
    br_met = np.full((S, S), 0.97, dtype=np.float32)
    br_ao = np.full((S, S), 0.97, dtype=np.float32)
    br_h = 0.08 * fbm2

    r_sc = int(0.61 * S)
    sh = S - r_sc
    sc_img = Image.new("L", (S, sh), 0)
    sdraw = ImageDraw.Draw(sc_img)
    sdraw.line([(0, 6), (S, 6)], fill=225, width=3)
    sdraw.line([(0, sh - 6), (S, sh - 6)], fill=225, width=3)
    for t_i in range(78):  # 6 * 13-sector ticks!
        tx = int(round((t_i + 0.5) * S / 78.0))
        th = 28 if (t_i % 6 == 0) else (18 if (t_i % 3 == 0) else 10)
        sdraw.line([(tx, 8), (tx, 8 + th)], fill=240, width=2 if t_i % 6 == 0 else 1)
    jam_glyphs = [
        ([("v", False)], [("a", False), ("n", False)]),
        ([("ṭ", False)], [("u", True)]),
        ([("t", False)], [("i", False), ("r", False)]),
        ([("f", False)], [("o", True), ("r", False)]),
        ([("s", False)], [("e", False), ("v", False)]),
        ([("r", False)], [("a", False), ("j", False)]),
    ]
    for gi, (tk, bk) in enumerate(jam_glyphs):
        draw_jamtokku_block(sdraw, (gi + 0.5) * (S / 6.0) - 22.0, 42.0, 44.0, tk, bk, color=250, width=2)
    # Interlaced wave / Urnes band along bottom of scale strip
    pts_w1 = [(x, sh - 34.0 + 12.0 * math.sin(TAU * 6.0 * x / S)) for x in range(0, S + 4, 4)]
    pts_w2 = [(x, sh - 34.0 - 12.0 * math.sin(TAU * 6.0 * x / S)) for x in range(0, S + 4, 4)]
    sdraw.line(pts_w1, fill=235, width=3)
    sdraw.line(pts_w2, fill=215, width=2)
    etch = np.asarray(sc_img.filter(ImageFilter.GaussianBlur(radius=0.5)), dtype=np.float32) / 255.0
    silv_rgb = np.stack([0.86 + 0.06 * fbm2[r_sc:, :]] * 3, axis=-1) * np.array([1.0, 0.96, 0.84], np.float32)
    ink_rgb = np.array([0.15, 0.11, 0.07], dtype=np.float32)
    br_alb[r_sc:, :, :] = silv_rgb * (1.0 - 0.82 * etch[..., None]) + ink_rgb * (0.82 * etch[..., None])
    br_rgh[r_sc:, :] = 0.22 * (1.0 - etch) + 0.72 * etch
    br_met[r_sc:, :] = 0.95 * (1.0 - 0.70 * etch)
    br_ao[r_sc:, :] = 1.0 - 0.42 * etch
    br_h[r_sc:, :] -= 0.65 * etch
    q1_nrm = _blend_normals(_height_to_normal(br_h, 2.8), paktong_nrm, 0.36)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 1, 0, np.clip(br_alb, 0, 1), np.stack([br_ao, br_rgh, br_met], -1), q1_nrm)

    # --- Atlas 0, Q2: Cast Tin-Bronze (0..0.64) + Forged Dark Iron / Plumbago (0.70..1.00) ---
    fbm3 = _periodic_fbm(S, [2, 5, 12], [0.48, 0.32, 0.20], seed=33)
    hlum = steel_alb.mean(axis=-1)
    gmask = np.clip(0.32 + 0.62 * fbm3 + 0.24 * (hlum - 0.5), 0.0, 1.0)
    bz_alb = np.array([0.40, 0.29, 0.15], np.float32) * (1.0 - gmask[..., None]) + np.array([0.81, 0.60, 0.25], np.float32) * gmask[..., None]
    bz_rgh = np.clip(0.45 - 0.18 * gmask + 0.12 * (steel_rgh - 0.45), 0.20, 0.58)
    bz_met = np.full((S, S), 0.94, dtype=np.float32)
    bz_ao = np.clip(0.84 + 0.16 * gmask, 0.68, 1.0)
    bz_h = 0.20 * fbm3

    r_ir = int(0.67 * S)
    ir_lum = 0.18 + 0.12 * (hlum[r_ir:, :] - 0.45) + 0.06 * fbm3[r_ir:, :]
    bz_alb[r_ir:, :, :] = np.stack([ir_lum * 0.98, ir_lum * 0.99, ir_lum * 1.04], axis=-1)
    bz_rgh[r_ir:, :] = np.clip(0.52 + 0.16 * (1.0 - fbm3[r_ir:, :]), 0.36, 0.74)
    bz_met[r_ir:, :] = 0.84
    bz_ao[r_ir:, :] = np.clip(0.86 + 0.12 * fbm3[r_ir:, :], 0.72, 1.0)
    bz_h[r_ir:, :] = 0.24 * hlum[r_ir:, :]
    q2_nrm = _blend_normals(_height_to_normal(bz_h, 2.6), steel_nrm, 0.52)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 0, 1, np.clip(bz_alb, 0, 1), np.stack([bz_ao, bz_rgh, bz_met], -1), q2_nrm)

    # --- Atlas 0, Q3: Verdigris Bell-Bronze (0..0.66) + Specular Mirror / Steel (0.72..1.00) ---
    fbm4 = _periodic_fbm(S, [2, 5, 11, 19], [0.45, 0.28, 0.17, 0.10], seed=44)
    klum = kashi_alb.mean(axis=-1)
    pmask = np.clip(0.28 + 0.68 * fbm4 + 0.18 * (klum - 0.5), 0.10, 0.94)
    vd_alb = np.array([0.52, 0.35, 0.19], np.float32) * (1.0 - pmask[..., None]) + np.stack(
        [0.20 + 0.14 * fbm4, 0.56 + 0.16 * klum, 0.48 + 0.14 * fbm4], axis=-1
    ) * pmask[..., None]
    vd_rgh = np.clip(0.32 + 0.32 * pmask, 0.26, 0.70)
    vd_met = np.clip(0.86 - 0.58 * pmask, 0.20, 0.86)
    vd_ao = np.clip(0.84 + 0.14 * (1.0 - pmask), 0.72, 1.0)
    vd_h = 0.26 * pmask

    r_mr = int(0.69 * S)
    mr_lum = 0.88 + 0.08 * (paktong_alb[r_mr:, :, :].mean(axis=-1) - 0.5)
    vd_alb[r_mr:, :, :] = np.stack([mr_lum * 0.94, mr_lum * 0.97, mr_lum * 1.00], axis=-1)
    vd_rgh[r_mr:, :] = np.clip(0.08 + 0.06 * fbm4[r_mr:, :], 0.05, 0.18)
    vd_met[r_mr:, :] = 0.98
    vd_ao[r_mr:, :] = 0.98
    vd_h[r_mr:, :] = 0.03 * fbm4[r_mr:, :]
    q3_nrm = _blend_normals(_height_to_normal(vd_h, 2.2), paktong_nrm, 0.30)
    _place_quadrant_with_gutter(m_alb, m_orm, m_nrm, 1, 1, np.clip(vd_alb, 0, 1), np.stack([vd_ao, vd_rgh, vd_met], -1), q3_nrm)

    # ==========================================================================
    # Atlas 1: Masonry, Regional Stones, Coopered Timber & Hyperbamboo
    # ==========================================================================
    s_alb = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    s_orm = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    s_nrm = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)

    # --- Atlas 1, Q0: Banded Jimjam/Dilihan Brick (0..0.56) + Vitrified Black Clinker/Peat (0.62..1.00) ---
    fbm5 = _periodic_fbm(S, [2, 6, 14], [0.50, 0.32, 0.18], seed=55)
    course_band = (np.sin(TAU * yy * 7.0) > 0.25).astype(np.float32)
    bk_alb = brick_cap_alb * (1.0 - 0.45 * course_band[..., None]) + brick_haz_alb * (0.45 * course_band[..., None])
    # Warm terracotta/ochre boost
    bk_alb = np.clip(bk_alb * np.array([1.08, 0.88, 0.74], np.float32), 0.06, 0.95)
    bk_rgh = np.clip(0.68 + 0.14 * fbm5, 0.52, 0.88)
    bk_met = np.zeros((S, S), dtype=np.float32)
    bk_ao = np.clip(0.78 + 0.22 * bk_alb.mean(axis=-1), 0.58, 1.0)
    bk_h = 0.30 * bk_alb.mean(axis=-1)

    r_cl = int(0.59 * S)
    cl_row = yy[r_cl:, :] * 16.0
    cl_col = xx[r_cl:, :] * 8.0 + 0.5 * (np.floor(cl_row) % 2.0)
    mortar_cl = np.exp(-((np.minimum(cl_row % 1.0, 1.0 - (cl_row % 1.0)) / 0.08) ** 2)) + np.exp(
        -((np.minimum(cl_col % 1.0, 1.0 - (cl_col % 1.0)) / 0.05) ** 2)
    )
    mortar_cl = np.clip(mortar_cl, 0.0, 1.0)
    vit_glaze = fbm5[r_cl:, :]
    cl_rgb = np.stack([0.09 + 0.08 * vit_glaze, 0.08 + 0.06 * vit_glaze, 0.09 + 0.08 * vit_glaze], axis=-1)
    cl_rgb = cl_rgb * (1.0 - 0.45 * mortar_cl[..., None]) + np.array([0.24, 0.20, 0.17], np.float32) * (0.45 * mortar_cl[..., None])
    bk_alb[r_cl:, :, :] = cl_rgb
    bk_rgh[r_cl:, :] = np.clip(0.24 + 0.26 * (1.0 - vit_glaze) + 0.38 * mortar_cl, 0.18, 0.85)  # glossy vitrified clinker!
    bk_met[r_cl:, :] = 0.10 * (1.0 - mortar_cl)
    bk_ao[r_cl:, :] = np.clip(0.92 - 0.35 * mortar_cl, 0.52, 1.0)
    bk_h[r_cl:, :] = 0.22 * vit_glaze - 0.45 * mortar_cl
    sq0_nrm = _blend_normals(_height_to_normal(bk_h, 2.6), brick_cap_nrm, 0.50)
    _place_quadrant_with_gutter(s_alb, s_orm, s_nrm, 0, 0, np.clip(bk_alb, 0, 1), np.stack([bk_ao, bk_rgh, bk_met], -1), sq0_nrm)

    # --- Atlas 1, Q1: Cut Marble / White Brucite / Halite (0..0.56) + Highland Granite / Sinter / Antler (0.62..1.00) ---
    fbm6 = _periodic_fbm(S, [2, 5, 11, 21], [0.48, 0.28, 0.15, 0.09], seed=66)
    vein = np.exp(-((np.abs(np.sin(math.pi * (xx * 2.0 + yy * 1.5 + 0.48 * fbm6) * 2.0)) / 0.09) ** 1.6))
    g_lum = 0.93 + 0.10 * (ganch_alb.mean(axis=-1) - 0.5)
    mb_alb = np.stack([0.93 * g_lum, 0.91 * g_lum, 0.88 * g_lum], axis=-1) * (1.0 - 0.38 * vein[..., None]) + np.array(
        [0.62, 0.65, 0.68], np.float32
    ) * (0.38 * vein[..., None])
    mb_rgh = np.clip(0.24 + 0.14 * vein, 0.16, 0.45)
    mb_ao = np.clip(0.98 - 0.08 * vein, 0.86, 1.0)
    mb_h = -0.08 * vein + 0.06 * fbm6

    r_sg = int(0.59 * S)
    speck = _periodic_fbm(S, [8, 19, 35], [0.45, 0.35, 0.20], seed=67)[r_sg:, :]
    sg_lum = 0.62 + 0.18 * (fbm6[r_sg:, :] - 0.5) + 0.14 * (speck - 0.5)
    mb_alb[r_sg:, :, :] = np.stack([sg_lum * 1.04, sg_lum * 0.98, sg_lum * 0.89], axis=-1)
    mb_rgh[r_sg:, :] = np.clip(0.56 + 0.20 * (1.0 - speck), 0.42, 0.82)
    mb_ao[r_sg:, :] = np.clip(0.88 + 0.12 * speck, 0.74, 1.0)
    mb_h[r_sg:, :] = 0.24 * speck + 0.14 * fbm6[r_sg:, :]
    sq1_nrm = _blend_normals(_height_to_normal(mb_h, 2.0), ganch_nrm, 0.35)
    _place_quadrant_with_gutter(
        s_alb, s_orm, s_nrm, 1, 0, np.clip(mb_alb, 0, 1), np.stack([mb_ao, mb_rgh, np.zeros((S, S), np.float32)], -1), sq1_nrm
    )

    # --- Atlas 1, Q2: Carved Dark Krator Basalt & Skarn Ashlar (0..1.00) ---
    fbm7 = _periodic_fbm(S, [3, 8, 19, 33], [0.42, 0.30, 0.18, 0.10], seed=77)
    olum = obs_alb.mean(axis=-1)
    bx_e = np.minimum((xx * 3.0 + 0.5 * (np.floor(yy * 5.0) % 2.0)) % 1.0, 1.0 - ((xx * 3.0 + 0.5 * (np.floor(yy * 5.0) % 2.0)) % 1.0))
    by_e = np.minimum((yy * 5.0) % 1.0, 1.0 - ((yy * 5.0) % 1.0))
    bs_mortar = np.exp(-((np.minimum(bx_e, by_e) / 0.025) ** 2))
    bs_lum = 0.17 + 0.09 * fbm7 + 0.06 * (olum - 0.3)
    bs_alb = np.stack([bs_lum * 0.97, bs_lum * 0.98, bs_lum * 1.04], axis=-1) * (1.0 - 0.34 * bs_mortar[..., None])
    bs_rgh = np.clip(0.48 + 0.18 * fbm7 + 0.18 * bs_mortar, 0.34, 0.78)
    bs_ao = np.clip(0.95 - 0.36 * bs_mortar, 0.52, 1.0)
    bs_h = 0.22 * fbm7 - 0.44 * bs_mortar
    sq2_nrm = _blend_normals(_height_to_normal(bs_h, 2.6), obs_nrm, 0.45)
    _place_quadrant_with_gutter(
        s_alb, s_orm, s_nrm, 0, 1, np.clip(bs_alb, 0, 1), np.stack([bs_ao, bs_rgh, np.full((S, S), 0.03, np.float32)], -1), sq2_nrm
    )

    # --- Atlas 1, Q3: Coopered Oak / Monsoon Teak / Larch (0..0.56) + Hyperbamboo / Hemp Rope (0.62..1.00) ---
    fbm8 = _periodic_fbm(S, [2, 7, 17], [0.50, 0.32, 0.18], seed=88)
    wgrain = 0.65 * wood_alb.mean(axis=-1) + 0.35 * adzed_alb.mean(axis=-1)
    plank_y = (yy * 8.0) % 1.0
    stave_seam = np.exp(-((np.minimum(plank_y, 1.0 - plank_y) / 0.04) ** 2))
    wd_alb = np.stack([0.44 + 0.25 * wgrain, 0.27 + 0.16 * wgrain, 0.13 + 0.09 * wgrain], axis=-1) * (1.0 - 0.40 * stave_seam[..., None])
    wd_rgh = np.clip(0.50 + 0.18 * stave_seam + 0.12 * (1.0 - wgrain), 0.36, 0.78)
    wd_ao = np.clip(0.98 - 0.40 * stave_seam, 0.54, 1.0)
    wd_h = 0.16 * wgrain - 0.48 * stave_seam

    r_bm = int(0.59 * S)
    bm_u = (xx[r_bm:, :] * 12.0) % 1.0
    bm_v = (yy[r_bm:, :] * 5.0) % 1.0
    node_ring = np.exp(-((np.minimum(bm_v, 1.0 - bm_v) / 0.07) ** 2))
    culm_rib = 0.5 + 0.5 * np.cos(TAU * bm_u)
    fg = fbm8[r_bm:, :]
    bm_rgb = np.stack([0.56 + 0.16 * fg, 0.50 + 0.15 * fg, 0.26 + 0.10 * fg], axis=-1) * (0.86 + 0.14 * culm_rib[..., None])
    bm_rgb = bm_rgb * (1.0 - 0.28 * node_ring[..., None]) + np.array([0.34, 0.27, 0.13], np.float32) * (0.28 * node_ring[..., None])
    wd_alb[r_bm:, :, :] = bm_rgb
    wd_rgh[r_bm:, :] = np.clip(0.38 + 0.24 * node_ring + 0.12 * (1.0 - culm_rib), 0.28, 0.72)
    wd_ao[r_bm:, :] = np.clip(0.84 + 0.14 * culm_rib - 0.18 * node_ring, 0.62, 1.0)
    wd_h[r_bm:, :] = 0.18 * culm_rib + 0.28 * node_ring
    sq3_nrm = _blend_normals(_height_to_normal(wd_h, 2.5), wood_nrm, 0.42)
    _place_quadrant_with_gutter(
        s_alb, s_orm, s_nrm, 1, 1, np.clip(wd_alb, 0, 1), np.stack([wd_ao, wd_rgh, np.full((S, S), 0.02, np.float32)], -1), sq3_nrm
    )

    def _enc_jpg(arr: np.ndarray, quality: int = 82, subsampling: int = 2) -> bytes:
        im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
        buf = io.BytesIO()
        im.save(buf, format="JPEG", quality=quality, optimize=True, subsampling=subsampling)
        return buf.getvalue()

    b_m_alb = _enc_jpg(m_alb, 82, 2)
    b_m_orm = _enc_jpg(m_orm, 80, 2)
    b_m_nrm = _enc_jpg(m_nrm, 84, 1)
    b_s_alb = _enc_jpg(s_alb, 82, 2)
    b_s_orm = _enc_jpg(s_orm, 80, 2)
    b_s_nrm = _enc_jpg(s_nrm, 84, 1)
    tot_kb = (len(b_m_alb) + len(b_m_orm) + len(b_m_nrm) + len(b_s_alb) + len(b_s_orm) + len(b_s_nrm)) / 1024.0
    print(f"[PBR] Shared 2x 1024x1024 atlas payload: {tot_kb:.1f} KiB ({tot_kb / 1024.0:.3f} MiB)")
    return b_m_alb, b_m_orm, b_m_nrm, b_s_alb, b_s_orm, b_s_nrm


# ==============================================================================
# 3. PARAMETRIC GEOMETRY & MECHANICAL SUB-ASSEMBLY KERNEL
# ==============================================================================

UV_REGION_SPEC: Dict[str, Tuple[int, int, int, float, float]] = {
    "copper": (0, 0, 0, 0.00, 0.65),
    "white_enamel": (0, 0, 0, 0.72, 1.00),
    "brass": (0, 1, 0, 0.00, 0.57),
    "brass_scale": (0, 1, 0, 0.64, 1.00),
    "bronze": (0, 0, 1, 0.00, 0.63),
    "dark_iron": (0, 0, 1, 0.70, 1.00),
    "verdigris": (0, 1, 1, 0.00, 0.65),
    "mirror_silver": (0, 1, 1, 0.72, 1.00),
    "banded_brick": (1, 0, 0, 0.00, 0.55),
    "clinker_black": (1, 0, 0, 0.62, 1.00),
    "marble_brucite": (1, 1, 0, 0.00, 0.55),
    "sinter_granite": (1, 1, 0, 0.62, 1.00),
    "basalt": (1, 0, 1, 0.00, 1.00),
    "timber": (1, 1, 1, 0.00, 0.55),
    "bamboo_rope": (1, 1, 1, 0.62, 1.00),
    # Non-atlas analytic/emissive materials (use direct [0..1] UVs)
    "glass": (-1, 0, 0, 0.0, 1.0),
    "glow_ember": (-1, 0, 0, 0.0, 1.0),
    "glow_blue_gas": (-1, 0, 0, 0.0, 1.0),
    "glow_cyan": (-1, 0, 0, 0.0, 1.0),
    "wax_amber": (-1, 0, 0, 0.0, 1.0),
    "paper_rag": (-1, 0, 0, 0.0, 1.0),
    "water_brine": (-1, 0, 0, 0.0, 1.0),
}

REGION_TO_MAT: Dict[str, str] = {
    "copper": "mat_metals_atlas",
    "white_enamel": "mat_metals_atlas",
    "brass": "mat_metals_atlas",
    "brass_scale": "mat_metals_atlas",
    "bronze": "mat_metals_atlas",
    "dark_iron": "mat_metals_atlas",
    "verdigris": "mat_metals_atlas",
    "mirror_silver": "mat_metals_atlas",
    "banded_brick": "mat_stone_wood_atlas",
    "clinker_black": "mat_stone_wood_atlas",
    "marble_brucite": "mat_stone_wood_atlas",
    "sinter_granite": "mat_stone_wood_atlas",
    "basalt": "mat_stone_wood_atlas",
    "timber": "mat_stone_wood_atlas",
    "bamboo_rope": "mat_stone_wood_atlas",
    "glass": "mat_glass_clear",
    "glow_ember": "mat_glow_ember",
    "glow_blue_gas": "mat_glow_blue_gas",
    "glow_cyan": "mat_glow_cyan_ancient",
    "wax_amber": "mat_wax_amber",
    "paper_rag": "mat_paper_rag",
    "water_brine": "mat_water_brine",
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


def _quat_from_axis_angle(axis: Tuple[float, float, float], angle: float) -> List[float]:
    ax = np.asarray(axis, dtype=np.float64)
    ax /= np.linalg.norm(ax)
    s = math.sin(0.5 * angle)
    return [float(ax[0] * s), float(ax[1] * s), float(ax[2] * s), float(math.cos(0.5 * angle))]


def _rot_from_quat(q: List[float]) -> np.ndarray:
    x, y, z, w = q
    return np.array([
        [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
        [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
        [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
    ], dtype=np.float32)


def _basis_from_dir(axis_dir: np.ndarray) -> np.ndarray:
    y_ax = axis_dir.astype(np.float64)
    y_ax /= np.linalg.norm(y_ax)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= np.linalg.norm(x_ax)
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
        uv_mapped = np.clip(uv01.astype(np.float32), 0.0, 1.0) if atlas_id < 0 else _uv_in_quadrant(uv01, qx, qy, vmin, vmax)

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
        n_seg: int = 28,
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

                dr_seg, da_seg = r1 - r0, a1 - a0
                seg_len = math.hypot(dr_seg, da_seg)
                if seg_len < 1e-7:
                    continue
                nr_p, na_p = da_seg / seg_len, -dr_seg / seg_len

                if smooth_profile:
                    def _vn(k_i: int) -> Tuple[float, float]:
                        ar, aa = 0.0, 0.0
                        for si in (k_i - 1, k_i):
                            if 0 <= si < n_pts - 1:
                                dr_s = float(prof[si + 1, 0] - prof[si, 0])
                                da_s = float(prof[si + 1, 1] - prof[si, 1])
                                sl = math.hypot(dr_s, da_s)
                                if sl > 1e-7:
                                    ar += da_s / sl
                                    aa += -dr_s / sl
                        al = math.hypot(ar, aa)
                        return (ar / al, aa / al) if al > 1e-7 else (nr_p, na_p)
                    nr0, na0 = _vn(i)
                    nr1, na1 = _vn(i + 1)
                else:
                    nr0, na0 = nr_p, na_p
                    nr1, na1 = nr_p, na_p

                def _ring3(rv: float, av: float, nr: float, na: float) -> Tuple[np.ndarray, np.ndarray]:
                    if axis == "y":
                        px, py, pz = rv * sa, np.full(cols, av, np.float32), rv * ca
                        nx, ny, nz = nr * sa, np.full(cols, na, np.float32), nr * ca
                    elif axis == "x":
                        px, py, pz = np.full(cols, av, np.float32), rv * ca, rv * sa
                        nx, ny, nz = np.full(cols, na, np.float32), nr * ca, nr * sa
                    else:
                        px, py, pz = rv * ca, rv * sa, np.full(cols, av, np.float32)
                        nx, ny, nz = nr * ca, nr * sa, np.full(cols, na, np.float32)
                    return np.column_stack([px, py, pz]), np.column_stack([nx, ny, nz])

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
                    k = np.arange(q, dtype=np.uint32)
                    v_a, v_b, v_c, v_d = p_r0[:-1], p_r0[1:], p_r1[1:], p_r1[:-1]
                    fn = np.cross(v_b - v_a, v_d - v_a)
                    small = np.linalg.norm(fn, axis=-1) < 1e-8
                    if np.any(small):
                        fn[small] = np.cross(v_c[small] - v_b[small], v_d[small] - v_b[small])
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
                    bk = k * 4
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
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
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

    def add_annulus(
        self,
        region: str,
        r_in: float,
        r_out: float,
        a0: float,
        a1: float,
        n_seg: int = 28,
        axis: str = "y",
        u_panels: int = 3,
        smooth: bool = True,
        bevel: float = 0.0,
        theta0: float = 0.0,
        theta1: float = TAU,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        b = min(bevel, 0.30 * max(0.0, r_out - r_in), 0.30 * abs(a1 - a0))
        if b > 1e-3 and (r_out - r_in) > 0.04:
            prof = [(r_in, a0), (r_out - b, a0), (r_out, a0 + b), (r_out, a1 - b), (r_out - b, a1), (r_in, a1), (r_in, a0)]
        else:
            prof = [(r_in, a0), (r_out, a0), (r_out, a1), (r_in, a1), (r_in, a0)]
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, u_panels=u_panels, smooth_radial=smooth, theta0=theta0, theta1=theta1, rot=rot, offset=offset)

    def add_tube_between(
        self,
        region: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 14,
        caps: bool = True,
        smooth: bool = True,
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
        self.add_cylinder(region, r0, r0 if r1 is None else r1, length, n_seg=n_seg, axis="y", center=mid, cap_bot=caps, cap_top=caps, smooth=smooth, u_panels=u_panels, rot=rot)

    def add_torus(
        self,
        region: str,
        r_major: float,
        r_minor: float,
        n_maj: int = 28,
        n_min: int = 10,
        axis: str = "y",
        arc0: float = 0.0,
        arc1: float = TAU,
        u_panels: int = 3,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(region, prof, n_seg=n_maj, axis=axis, u_panels=u_panels, smooth_radial=True, smooth_profile=True, theta0=arc0, theta1=arc1, rot=rot, offset=offset)

    def add_sphere(
        self,
        region: str,
        radius: float,
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        n_seg: int = 20,
        n_rings: int = 10,
        hemi_top: bool = False,
        scale_xyz: Optional[Tuple[float, float, float]] = None,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        a0 = 0.0 if hemi_top else -0.5 * math.pi
        angs = np.linspace(a0, 0.5 * math.pi, n_rings + 1, dtype=np.float32)
        sx, sy, sz = (1.0, 1.0, 1.0) if scale_xyz is None else scale_xyz
        prof = [(max(0.0, radius * sx * float(math.cos(a))), radius * sy * float(math.sin(a))) for a in angs]
        if hemi_top:
            prof.insert(0, (0.0, 0.0))
        self.add_lathe(region, prof, n_seg=n_seg, axis="y", u_panels=3, smooth_radial=True, smooth_profile=True, rot=rot, offset=center)

    def add_box(
        self,
        region: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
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

    def add_extruded_polygon(
        self,
        region: str,
        poly_2d: List[Tuple[float, float]],
        z0: float,
        z1: float,
        axis: str = "z",
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        pts = np.asarray(poly_2d, dtype=np.float32)
        n = len(pts)
        if n < 3:
            return
        area2 = float(np.sum(pts[:, 0] * np.roll(pts[:, 1], -1) - np.roll(pts[:, 0], -1) * pts[:, 1]))
        if area2 < 0.0:
            pts = pts[::-1].copy()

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
            ml = len(u2)
            wv = np.full(ml, w_val, dtype=np.float32)
            nx2 = np.zeros(ml, dtype=np.float32) if n2 is None else n2[:, 0]
            ny2 = np.zeros(ml, dtype=np.float32) if n2 is None else n2[:, 1]
            nwv = np.full(ml, nw, dtype=np.float32)
            if axis == "z":
                return np.column_stack([u2[:, 0], u2[:, 1], wv]), np.column_stack([nx2, ny2, nwv])
            elif axis == "x":
                return np.column_stack([wv, u2[:, 0], u2[:, 1]]), np.column_stack([nwv, nx2, ny2])
            else:
                return np.column_stack([u2[:, 1], wv, u2[:, 0]]), np.column_stack([ny2, nwv, nx2])

        t_arr = np.asarray(tris_2d, dtype=np.uint32)
        if len(t_arr) > 0:
            pf, nf = _map3(pts, z1, +1.0)
            self.add_raw(region, pf, nf, uv_cap, t_arr.reshape(-1), rot=rot, offset=offset)
            pb, nb = _map3(pts, z0, -1.0)
            self.add_raw(region, pb, nb, uv_cap, t_arr[:, [0, 2, 1]].reshape(-1), rot=rot, offset=offset)

        p_next = np.roll(pts, -1, axis=0)
        edge = p_next - pts
        elen = np.maximum(np.linalg.norm(edge, axis=-1, keepdims=True), 1e-6)
        en2 = np.column_stack([edge[:, 1], -edge[:, 0]]) / elen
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
        out: List[Dict[str, object]] = []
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
            assert not np.isinf(pos).any() and not np.isinf(nrm).any() and not np.isinf(tangent).any()
            out.append({"material": mat, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


# ------------------------------------------------------------------------------
# High-Detail Mechanical & Cultural Sub-Assemblies
# ------------------------------------------------------------------------------

def _axis_rot(axis: str, rot: Optional[np.ndarray] = None) -> np.ndarray:
    base = np.eye(3, dtype=np.float32) if rot is None else rot
    if axis == "x":
        return base @ _rot_z(-0.5 * math.pi)
    if axis == "z":
        return base @ _rot_x(0.5 * math.pi)
    return base


def add_spoked_wheel(
    mb: MultiMatMeshBuilder,
    reg_rim: str,
    reg_spoke: str,
    r_outer: float,
    r_inner: float,
    r_hub: float,
    thick: float,
    n_spokes: int = 6,
    n_seg: int = 32,
    axis: str = "x",
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    rot: Optional[np.ndarray] = None,
    with_handle: bool = False,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    lr = _axis_rot(axis, rot)
    mb.add_annulus(reg_rim, r_inner, r_outer, -0.5 * thick, +0.5 * thick, n_seg=n_seg, axis="y", bevel=0.18 * thick, rot=lr, offset=c)
    mb.add_annulus(reg_spoke, 0.30 * r_hub, r_hub, -0.75 * thick, +0.75 * thick, n_seg=max(12, n_seg // 2), axis="y", bevel=0.12 * thick, rot=lr, offset=c)
    slen = (r_inner - r_hub) + 0.015
    rmid = 0.5 * (r_inner + r_hub)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        psp = np.array([rmid * math.sin(a), 0.0, rmid * math.cos(a)], dtype=np.float32)
        srot = lr @ _rot_y(a) @ _rot_x(0.5 * math.pi)
        mb.add_cylinder(reg_spoke, 0.28 * thick, 0.22 * thick, slen, n_seg=10, axis="y", center=c + lr @ psp, cap_bot=False, cap_top=False, rot=srot)
    if with_handle:
        hp = np.array([0.0, 1.9 * thick, 0.5 * (r_outer + r_inner)], dtype=np.float32)
        mb.add_cylinder("timber", 0.018, 0.022, 3.0 * thick, n_seg=12, axis="y", center=c + lr @ hp, rot=lr)


def add_toothed_gear(
    mb: MultiMatMeshBuilder,
    reg_rim: str,
    reg_spoke: str,
    r_root: float,
    tooth_h: float,
    thick: float,
    n_teeth: int,
    n_spokes: int = 6,
    r_hub: float = 0.08,
    axis: str = "z",
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    rot: Optional[np.ndarray] = None,
    ratchet: bool = False,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    lr = _axis_rot(axis, rot)
    r_in = max(r_hub + 0.03, r_root - max(0.04, 0.14 * r_root))
    add_spoked_wheel(mb, reg_rim, reg_spoke, r_root, r_in, r_hub, thick, n_spokes=n_spokes, n_seg=max(28, n_teeth * 2), axis="y", center=c, rot=lr)
    pitch = TAU * r_root / max(6, n_teeth)
    tw_base = 0.46 * pitch
    tw_tip = 0.26 * pitch
    for k in range(n_teeth):
        a = k * TAU / n_teeth
        trot = lr @ _rot_y(a)
        if ratchet:
            poly = [(-0.5 * tw_base, r_root - 0.008), (+0.5 * tw_base, r_root - 0.008), (+0.38 * tw_base, r_root + tooth_h), (-0.12 * tw_base, r_root + 0.35 * tooth_h)]
        else:
            poly = [(-0.5 * tw_base, r_root - 0.008), (+0.5 * tw_base, r_root - 0.008), (+0.5 * tw_tip, r_root + tooth_h), (-0.5 * tw_tip, r_root + tooth_h)]
        # Extrude along local Y (-0.46*thick .. +0.46*thick): in axis="y" extrusion, u2=(z, x) -> pass (radial_z, tang_x)
        poly_zx = [(rz, tx) for (tx, rz) in poly]
        mb.add_extruded_polygon(reg_rim, poly_zx, -0.45 * thick, +0.45 * thick, axis="y", rot=trot, offset=c)


def add_coopered_cask(
    mb: MultiMatMeshBuilder,
    reg_stave: str,
    reg_hoop: str,
    r_end: float,
    r_belly: float,
    h: float,
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    n_seg: int = 24,
    open_top: bool = False,
    open_bot: bool = False,
    wall_t: float = 0.038,
    inner_reg: Optional[str] = None,
    rot: Optional[np.ndarray] = None,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    ys = np.linspace(-0.5 * h, +0.5 * h, 9)
    ext = [(r_end + (r_belly - r_end) * (1.0 - ((y / (0.5 * h)) ** 2)), float(y)) for y in ys]
    if not open_top and not open_bot:
        prof = [(0.0, -0.5 * h)] + ext + [(0.0, +0.5 * h)]
        mb.add_lathe(reg_stave, prof, n_seg=n_seg, axis="y", u_panels=4, smooth_radial=False, rot=rot, offset=c)
    else:
        mb.add_lathe(reg_stave, ext, n_seg=n_seg, axis="y", u_panels=4, smooth_radial=False, rot=rot, offset=c)
        ireg = reg_stave if inner_reg is None else inner_reg
        inn = [(r - wall_t, y) for (r, y) in reversed(ext)]
        mb.add_lathe(ireg, inn, n_seg=n_seg, axis="y", u_panels=4, smooth_radial=False, rot=rot, offset=c)
        # Rim closures
        mb.add_annulus(reg_stave, ext[-1][0] - wall_t, ext[-1][0], +0.5 * h - 0.015, +0.5 * h, n_seg=n_seg, smooth=False, rot=rot, offset=c)
        mb.add_annulus(reg_stave, ext[0][0] - wall_t, ext[0][0], -0.5 * h, -0.5 * h + 0.015, n_seg=n_seg, smooth=False, rot=rot, offset=c)
        if not open_bot:
            mb.add_cylinder(reg_stave, r_end - wall_t * 0.5, r_end - wall_t * 0.5, 0.04, n_seg=n_seg, center=c + (np.eye(3, dtype=np.float32) if rot is None else rot) @ np.array([0.0, -0.44 * h, 0.0], np.float32), rot=rot)
        if not open_top:
            mb.add_cylinder(reg_stave, r_end - wall_t * 0.5, r_end - wall_t * 0.5, 0.04, n_seg=n_seg, center=c + (np.eye(3, dtype=np.float32) if rot is None else rot) @ np.array([0.0, +0.44 * h, 0.0], np.float32), rot=rot)
    for hf in (-0.43, -0.22, +0.22, +0.43):
        yh = hf * h
        rh = r_end + (r_belly - r_end) * (1.0 - ((hf / 0.5) ** 2))
        mb.add_annulus(reg_hoop, rh - 0.004, rh + 0.014, yh - 0.024, yh + 0.024, n_seg=n_seg, axis="y", rot=rot, offset=c)


def add_chain_span(
    mb: MultiMatMeshBuilder,
    region: str,
    p0: Tuple[float, float, float] | np.ndarray,
    p1: Tuple[float, float, float] | np.ndarray,
    link_pitch: float = 0.075,
    r_maj: float = 0.032,
    r_min: float = 0.009,
) -> None:
    a, b = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
    d = b - a
    L = float(np.linalg.norm(d))
    if L < 0.03:
        return
    n_links = max(2, min(42, int(round(L / link_pitch))))
    base_r = _basis_from_dir(d)
    for i in range(n_links):
        t = (i + 0.5) / n_links
        pt = a + t * d
        twist = _rot_y(0.5 * math.pi * (i % 2)) @ _rot_x(0.5 * math.pi)
        mb.add_torus(region, r_maj, r_min, n_maj=10, n_min=6, axis="y", rot=base_r @ twist, offset=pt)


def add_helix_coil(
    mb: MultiMatMeshBuilder,
    region: str,
    r_helix: float,
    r_tube: float,
    y0: float,
    y1: float,
    turns: float = 4.5,
    segs_per_turn: int = 16,
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    rot: Optional[np.ndarray] = None,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    rmat = np.eye(3, dtype=np.float32) if rot is None else rot
    n_tot = max(8, int(round(turns * segs_per_turn)))
    ts = np.linspace(0.0, 1.0, n_tot + 1)
    pts = [c + rmat @ np.array([r_helix * math.cos(TAU * turns * t), y0 + (y1 - y0) * t, r_helix * math.sin(TAU * turns * t)], np.float32) for t in ts]
    for i in range(n_tot):
        mb.add_tube_between(region, pts[i], pts[i + 1], r_tube, n_seg=8, caps=(i == 0 or i == n_tot - 1))


def add_rivet_ring(
    mb: MultiMatMeshBuilder,
    region: str,
    radius: float,
    y_val: float,
    n_rivets: int = 18,
    r_dome: float = 0.016,
    axis: str = "y",
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    rot: Optional[np.ndarray] = None,
) -> None:
    c = np.asarray(offset if offset is not None else center, dtype=np.float32)
    lr = _axis_rot(axis, rot)
    for k in range(n_rivets):
        a = k * TAU / n_rivets
        lp = np.array([radius * math.sin(a), y_val, radius * math.cos(a)], dtype=np.float32)
        srot = lr @ _rot_y(a) @ _rot_x(0.5 * math.pi)
        mb.add_sphere(region, r_dome, center=c + lr @ lp, n_seg=8, n_rings=4, hemi_top=True, rot=srot)


def add_bolt_circle(
    mb: MultiMatMeshBuilder,
    region: str,
    radius: float,
    y_val: float,
    n_bolts: int = 12,
    r_hex: float = 0.018,
    h_hex: float = 0.024,
    axis: str = "y",
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    rot: Optional[np.ndarray] = None,
) -> None:
    c = np.asarray(offset if offset is not None else center, dtype=np.float32)
    lr = _axis_rot(axis, rot)
    for k in range(n_bolts):
        a = k * TAU / n_bolts
        lp = np.array([radius * math.sin(a), y_val, radius * math.cos(a)], dtype=np.float32)
        mb.add_cylinder(region, r_hex, r_hex, h_hex, n_seg=6, smooth=False, axis="y", center=c + lr @ lp, rot=lr)


def add_masonry_plinth(
    mb: MultiMatMeshBuilder,
    reg_main: str,
    reg_trim: str,
    w: float,
    d: float,
    h: float,
    y0: float = 0.0,
    cx: float = 0.0,
    cz: float = 0.0,
    quoins: bool = True,
) -> None:
    # Stepped foot, dado core, upper cap moulding, and corner ashlar quoins
    h_foot = min(0.14, 0.24 * h)
    h_cap = min(0.10, 0.20 * h)
    h_mid = max(0.04, h - h_foot - h_cap)
    mb.add_box(reg_trim, (w, h_foot, d), center=(cx, y0 + 0.5 * h_foot, cz))
    mb.add_box(reg_main, (w - 0.08, h_mid, d - 0.08), center=(cx, y0 + h_foot + 0.5 * h_mid, cz))
    mb.add_box(reg_trim, (w - 0.02, h_cap, d - 0.02), center=(cx, y0 + h - 0.5 * h_cap, cz))
    if quoins and h_mid > 0.22:
        n_q = max(2, min(6, int(round(h_mid / 0.16))))
        qh = h_mid / n_q
        for qi in range(n_q):
            qy = y0 + h_foot + (qi + 0.5) * qh
            qw_x = 0.20 if (qi % 2 == 0) else 0.13
            qw_z = 0.13 if (qi % 2 == 0) else 0.20
            for sx in (-1.0, +1.0):
                for sz in (-1.0, +1.0):
                    mb.add_box(
                        reg_trim,
                        (qw_x, qh * 0.90, qw_z),
                        center=(cx + sx * (0.5 * (w - 0.06) - 0.5 * qw_x + 0.01), qy, cz + sz * (0.5 * (d - 0.06) - 0.5 * qw_z + 0.01)),
                    )


def add_hyperbamboo_culm(
    mb: MultiMatMeshBuilder,
    p0: Tuple[float, float, float] | np.ndarray,
    p1: Tuple[float, float, float] | np.ndarray,
    r_culm: float = 0.075,
    node_step: float = 0.62,
) -> None:
    a, b = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
    mb.add_tube_between("bamboo_rope", a, b, r_culm, r_culm * 0.96, n_seg=10)
    d = b - a
    L = float(np.linalg.norm(d))
    rot = _basis_from_dir(d)
    n_nodes = max(2, int(L / max(0.55, node_step)))
    for k in range(1, n_nodes):
        pt = a + (k / n_nodes) * d
        mb.add_torus("bamboo_rope", r_culm * 1.02, r_culm * 0.16, n_maj=10, n_min=4, axis="y", rot=rot, offset=pt)


# ------------------------------------------------------------------------------
# Watertight Convex Colliders (Strictly for Stationary *-convcolonly Nodes!)
# ------------------------------------------------------------------------------

def build_convex_cylinder_collider(radius: float, y0: float, y1: float, cx: float = 0.0, cz: float = 0.0, n_seg: int = 16) -> Dict[str, np.ndarray]:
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
    ibc, itc = 2 * n_seg, 2 * n_seg + 1
    for k in range(n_seg):
        kn = (k + 1) % n_seg
        tris.extend([(k, kn, n_seg + kn), (k, n_seg + kn, n_seg + k), (ibc, kn, k), (itc, n_seg + k, n_seg + kn)])
    return {"pos": pos, "nrm": nrm.astype(np.float32), "idx": np.asarray(tris, dtype=np.uint16).reshape(-1)}


def build_convex_box_collider(size: Tuple[float, float, float], center: Tuple[float, float, float] = (0.0, 0.5, 0.0)) -> Dict[str, np.ndarray]:
    hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
    cx, cy, cz = center
    faces = [
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
    ]
    pos = np.array([[vx + cx, vy + cy, vz + cz] for f, _ in faces for (vx, vy, vz) in f], dtype=np.float32)
    nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
    k = np.arange(6, dtype=np.uint16) * 4
    idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1).astype(np.uint16)
    return {"pos": pos, "nrm": nrm, "idx": idx}


# ==============================================================================
# 4. MULTI-NODE GLTF 2.0 SCENE GRAPH ASSEMBLER & RIG VERIFIER
# ==============================================================================

class StationSceneBuilder:
    """
    Declarative multi-node glTF 2.0 scene graph builder enforcing:
      1. Empty Pivot_* nodes (never carrying a mesh directly; geometry lives on child *Geom node).
      2. Stationary *-convcolonly colliders strictly outside Pivot_* subtrees.
      3. Automatic world-space AABB, floor-origin, NaN, triangle (6k..22k), and byte (<=1.8 MiB) verification.
    """

    def __init__(self, root_name: str, scene_name: str) -> None:
        self.scene_name = scene_name
        self.nodes: List[Dict[str, object]] = [{"name": root_name, "translation": [0.0, 0.0, 0.0], "children": []}]
        self.visual_meshes: List[Tuple[str, List[Dict[str, object]]]] = []
        self.collider_meshes: List[Tuple[str, Dict[str, np.ndarray]]] = []
        self._node_mesh_kind: Dict[int, Tuple[str, int]] = {}

    def _link_child(self, parent_idx: int, child_idx: int) -> None:
        ch = self.nodes[parent_idx].setdefault("children", [])
        assert isinstance(ch, list)
        ch.append(child_idx)

    def add_empty(
        self,
        name: str,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        idx = len(self.nodes)
        nd: Dict[str, object] = {"name": name, "translation": [float(x) for x in translation]}
        if rotation_quat is not None:
            nd["rotation"] = rotation_quat
        self.nodes.append(nd)
        self._link_child(parent, idx)
        return idx

    def add_visual(
        self,
        name: str,
        mb: MultiMatMeshBuilder,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        assert not name.startswith("Pivot_"), f"Pivot node {name} must remain an empty Node3D!"
        prims = mb.compile_primitives()
        assert len(prims) > 0, f"Visual mesh {name} compiled 0 primitives!"
        m_idx = len(self.visual_meshes)
        self.visual_meshes.append((f"{name}Mesh", prims))
        idx = self.add_empty(name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        self._node_mesh_kind[idx] = ("visual", m_idx)
        return idx

    def add_pivot_with_geom(
        self,
        pivot_name: str,
        mb: MultiMatMeshBuilder,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        assert pivot_name.startswith("Pivot_"), f"Expected Pivot_* prefix, got {pivot_name}"
        piv_idx = self.add_empty(pivot_name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        geom_name = pivot_name.replace("Pivot_", "") + "Geom"
        self.add_visual(geom_name, mb, parent=piv_idx, translation=(0.0, 0.0, 0.0))
        return piv_idx

    def add_collider(
        self,
        name: str,
        col: Dict[str, np.ndarray],
        parent: int,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    ) -> int:
        assert name.endswith("-convcolonly"), f"Collider {name} must end with -convcolonly!"
        c_idx = len(self.collider_meshes)
        self.collider_meshes.append((f"{name}Mesh", col))
        idx = self.add_empty(name, parent=parent, translation=translation)
        self._node_mesh_kind[idx] = ("collider", c_idx)
        return idx

    def export_glb(self, out_path: Path, atlases_jpg: Tuple[bytes, bytes, bytes, bytes, bytes, bytes]) -> Dict[str, object]:
        # Structural hierarchy audit before serialization
        def _check_subtree(n_idx: int, in_pivot: bool) -> None:
            nd = self.nodes[n_idx]
            nm = str(nd["name"])
            now_piv = in_pivot or nm.startswith("Pivot_")
            if nm.startswith("Pivot_"):
                assert n_idx not in self._node_mesh_kind, f"Pivot {nm} cannot directly own a mesh!"
            if nm.endswith("-convcolonly"):
                assert not now_piv, f"Collider {nm} illegally placed under a Pivot_* branch!"
            for ch in nd.get("children", []):  # type: ignore[union-attr]
                _check_subtree(int(ch), now_piv)

        _check_subtree(0, False)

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

        img_names = [
            "atlas_metals_albedo", "atlas_metals_orm", "atlas_metals_normal",
            "atlas_stone_wood_albedo", "atlas_stone_wood_orm", "atlas_stone_wood_normal",
        ]
        images: List[Dict[str, object]] = []
        textures: List[Dict[str, object]] = []
        samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]
        for nm, jpg_b in zip(img_names, atlases_jpg):
            bv_i = _append_bv(jpg_b, target=None)
            i_idx = len(images)
            images.append({"name": nm, "bufferView": bv_i, "mimeType": "image/jpeg"})
            textures.append({"sampler": 0, "source": i_idx})

        def _atlas_mat(name: str, atlas_idx: int) -> Dict[str, object]:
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

        all_mat_defs: Dict[str, Dict[str, object]] = {
            "mat_metals_atlas": _atlas_mat("mat_metals_atlas", 0),
            "mat_stone_wood_atlas": _atlas_mat("mat_stone_wood_atlas", 1),
            "mat_glass_clear": {
                "name": "mat_glass_clear",
                "alphaMode": "BLEND",
                "doubleSided": True,
                "pbrMetallicRoughness": {"baseColorFactor": [0.56, 0.76, 0.82, 0.44], "metallicFactor": 0.12, "roughnessFactor": 0.06},
            },
            "mat_glow_ember": {
                "name": "mat_glow_ember",
                "pbrMetallicRoughness": {"baseColorFactor": [1.0, 0.44, 0.08, 1.0], "metallicFactor": 0.10, "roughnessFactor": 0.38},
                "emissiveFactor": [2.2, 0.62, 0.07],
            },
            "mat_glow_blue_gas": {
                "name": "mat_glow_blue_gas",
                "alphaMode": "BLEND",
                "doubleSided": True,
                "pbrMetallicRoughness": {"baseColorFactor": [0.26, 0.74, 1.0, 0.84], "metallicFactor": 0.0, "roughnessFactor": 0.25},
                "emissiveFactor": [0.32, 1.30, 2.45],
            },
            "mat_glow_cyan_ancient": {
                "name": "mat_glow_cyan_ancient",
                "pbrMetallicRoughness": {"baseColorFactor": [0.20, 0.88, 0.96, 1.0], "metallicFactor": 0.15, "roughnessFactor": 0.20},
                "emissiveFactor": [0.20, 1.55, 1.85],
            },
            "mat_wax_amber": {
                "name": "mat_wax_amber",
                "pbrMetallicRoughness": {"baseColorFactor": [0.82, 0.48, 0.09, 1.0], "metallicFactor": 0.02, "roughnessFactor": 0.48},
            },
            "mat_paper_rag": {
                "name": "mat_paper_rag",
                "doubleSided": True,
                "pbrMetallicRoughness": {"baseColorFactor": [0.93, 0.89, 0.79, 1.0], "metallicFactor": 0.0, "roughnessFactor": 0.78},
            },
            "mat_water_brine": {
                "name": "mat_water_brine",
                "alphaMode": "BLEND",
                "pbrMetallicRoughness": {"baseColorFactor": [0.14, 0.37, 0.39, 0.84], "metallicFactor": 0.08, "roughnessFactor": 0.08},
            },
        }

        used_mats: List[str] = []
        for _, prims in self.visual_meshes:
            for p in prims:
                mn = str(p["material"])
                if mn not in used_mats:
                    used_mats.append(mn)
        materials_list = [all_mat_defs[mn] for mn in used_mats]
        mat_index_map = {mn: i for i, mn in enumerate(used_mats)}

        meshes: List[Dict[str, object]] = []
        vis_mesh_to_gltf: Dict[int, int] = {}
        col_mesh_to_gltf: Dict[int, int] = {}
        total_tris = 0

        for v_i, (mname, prims) in enumerate(self.visual_meshes):
            g_prims: List[Dict[str, object]] = []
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
                a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                total_tris += len(idx) // 3
                g_prims.append({
                    "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                    "indices": a_idx,
                    "material": mat_index_map[str(p["material"])],
                    "mode": 4,
                })
            vis_mesh_to_gltf[v_i] = len(meshes)
            meshes.append({"name": mname, "primitives": g_prims})

        for c_i, (cname, col) in enumerate(self.collider_meshes):
            a_pos = _append_acc(col["pos"], 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(col["nrm"], 5126, "VEC3", 34962)
            a_idx = _append_acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            total_tris += len(col["idx"]) // 3
            col_mesh_to_gltf[c_i] = len(meshes)
            meshes.append({"name": cname, "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm}, "indices": a_idx, "mode": 4}]})

        out_nodes: List[Dict[str, object]] = []
        for n_i, nd in enumerate(self.nodes):
            nd_copy = dict(nd)
            if "children" in nd_copy and len(nd_copy["children"]) == 0:  # type: ignore[arg-type]
                del nd_copy["children"]
            if n_i in self._node_mesh_kind:
                kind, k_idx = self._node_mesh_kind[n_i]
                nd_copy["mesh"] = vis_mesh_to_gltf[k_idx] if kind == "visual" else col_mesh_to_gltf[k_idx]
            out_nodes.append(nd_copy)

        # Compute exact world-space visual AABB across entire node tree
        world_pts: List[np.ndarray] = []

        def _walk_world(n_i: int, p_rot: np.ndarray, p_pos: np.ndarray) -> None:
            nd = self.nodes[n_i]
            tr = np.asarray(nd.get("translation", [0.0, 0.0, 0.0]), dtype=np.float32)
            rq = nd.get("rotation")
            l_rot = _rot_from_quat(rq) if isinstance(rq, list) else np.eye(3, dtype=np.float32)
            w_rot = p_rot @ l_rot
            w_pos = p_pos + p_rot @ tr
            if n_i in self._node_mesh_kind:
                kind, k_idx = self._node_mesh_kind[n_i]
                if kind == "visual":
                    for prim in self.visual_meshes[k_idx][1]:
                        vp: np.ndarray = prim["pos"]  # type: ignore[assignment]
                        world_pts.append(vp @ w_rot.T + w_pos)
            for ch in nd.get("children", []):  # type: ignore[union-attr]
                _walk_world(int(ch), w_rot, w_pos)

        _walk_world(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
        all_w = np.vstack(world_pts)
        w_min = all_w.min(axis=0)
        w_max = all_w.max(axis=0)
        span = w_max - w_min

        gltf_dict = {
            "asset": {"version": "2.0", "generator": "Krator build_frontier_ardent_jimjam_stations.py"},
            "scene": 0,
            "scenes": [{"name": self.scene_name, "nodes": [0]}],
            "nodes": out_nodes,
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

        mib = total_len / (1024.0 * 1024.0)
        pivots = [str(n["name"]) for n in out_nodes if str(n["name"]).startswith("Pivot_")]
        colliders = [str(n["name"]) for n in out_nodes if str(n["name"]).endswith("-convcolonly")]
        return {
            "file": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
            "tris": total_tris,
            "mib": mib,
            "size_xyz": (float(span[0]), float(span[2]), float(span[1])),
            "y_min": float(w_min[1]),
            "pivots": pivots,
            "colliders": colliders,
        }


# ==============================================================================
# 5. GROUP A — BROAD JIMJAM (godot/data/jimjam/ — 4 HERO STATION RIGS)
# ==============================================================================

def build_01_jj_companion_bell_escapement_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    1. godot/data/jimjam/jj_companion_bell_escapement_rig.glb (3.2 x 2.4 x 4.8 m)
       Ardent-bronze 13-Hour Companion Gong-Wheel & Clepsydra (Tunai-Mandapam).
    """
    sb = StationSceneBuilder("CompanionBellEscapementRoot", "JJCompanionBellEscapement")
    mb_base = MultiMatMeshBuilder("BrickMarbleBase")

    # Banded red/yellow brick & imported Cut-marble stepped plinth (3.20 x 2.40 x 0.62 m)
    add_masonry_plinth(mb_base, "banded_brick", "marble_brucite", 3.20, 2.40, 0.42, y0=0.0)
    add_masonry_plinth(mb_base, "banded_brick", "marble_brucite", 2.86, 1.50, 0.24, y0=0.42, cz=-0.34)

    # Twin fluted Ardent-bronze belfry columns (x = -0.78, +0.78, z = -0.34) rising to lotus arch crown y = 4.80 m
    for sx in (-0.78, +0.78):
        mb_base.add_box("marble_brucite", (0.42, 0.22, 0.42), center=(sx, 0.77, -0.34))
        col_prof = [(0.17, 0.88), (0.15, 1.10), (0.135, 3.65), (0.17, 3.82), (0.21, 3.94), (0.0, 3.94)]
        mb_base.add_lathe("bronze", col_prof, n_seg=24, axis="y", offset=(sx, 0.0, -0.34))
        for yb in (1.75, 2.75, 3.55):
            mb_base.add_annulus("brass", 0.125, 0.165, yb - 0.03, yb + 0.03, n_seg=24, offset=(sx, 0.0, -0.34))

    # Cross architrave & cusped lotus crown arch reaching y = 4.80 m
    mb_base.add_box("bronze", (2.15, 0.18, 0.34), center=(0.0, 4.03, -0.34))
    mb_base.add_torus("bronze", 0.78, 0.075, n_maj=28, n_min=10, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 3.94, -0.34))
    # Three-Wheels finial at y = 4.80 m
    for wx, wy, wr in [(0.0, 4.58, 0.19), (-0.28, 4.44, 0.13), (+0.28, 4.44, 0.13)]:
        add_spoked_wheel(mb_base, "brass", "bronze", wr, wr * 0.76, wr * 0.28, 0.035, n_spokes=6, n_seg=24, axis="z", center=(wx, wy, -0.34))
    mb_base.add_sphere("brass", 0.04, center=(0.0, 4.76, -0.34), n_seg=14, n_rings=8)

    # Left (-X) Constant-head Clepsydra bronze & Cut-marble water column (x = -1.18, z = -0.34)
    mb_base.add_cylinder("marble_brucite", 0.32, 0.30, 0.35, n_seg=24, center=(-1.18, 0.83, -0.34))
    mb_base.add_annulus("bronze", 0.23, 0.28, 1.00, 2.62, n_seg=28, offset=(-1.18, 0.0, -0.34))
    mb_base.add_cylinder("water_brine", 0.225, 0.225, 0.04, n_seg=20, center=(-1.18, 2.48, -0.34))
    add_rivet_ring(mb_base, "brass", 0.282, 1.80, n_rivets=16, offset=(-1.18, 0.0, -0.34))
    add_rivet_ring(mb_base, "brass", 0.282, 2.52, n_rivets=16, offset=(-1.18, 0.0, -0.34))
    # Upper drip reservoir & lotus spout
    mb_base.add_cylinder("copper", 0.18, 0.21, 0.42, n_seg=22, center=(-1.18, 3.22, -0.34))
    mb_base.add_tube_between("brass", (-1.18, 3.02, -0.14), (-1.18, 2.66, -0.10), 0.022, n_seg=12)

    # Right (+X) Suspended Ardent Bell-Bronze Companion Gong (center x = +1.06, y = 2.42, z = -0.34)
    mb_base.add_tube_between("bronze", (+0.78, 3.55, -0.34), (+1.38, 3.55, -0.34), 0.042, n_seg=14)
    mb_base.add_tube_between("bronze", (+0.78, 3.15, -0.34), (+1.28, 3.55, -0.34), 0.028, n_seg=12)
    gong_prof = [(0.0, 0.095), (0.13, 0.085), (0.16, 0.042), (0.44, 0.038), (0.48, -0.055), (0.45, -0.055), (0.42, 0.015), (0.0, 0.020)]
    mb_base.add_lathe("bronze", gong_prof, n_seg=36, axis="z", offset=(+1.08, 2.48, -0.34))
    mb_base.add_annulus("brass_scale", 0.24, 0.39, 0.036, 0.042, n_seg=36, axis="z", offset=(+1.08, 2.48, -0.34))
    add_chain_span(mb_base, "brass", (+0.95, 3.52, -0.34), (+0.95, 2.92, -0.34), link_pitch=0.065, r_maj=0.024, r_min=0.007)
    add_chain_span(mb_base, "brass", (+1.21, 3.52, -0.34), (+1.21, 2.92, -0.34), link_pitch=0.065, r_maj=0.024, r_min=0.007)

    # Central axle bearing standards for 13-Hour Escapement Wheel (y = 3.10, z = -0.34)
    for sz in (-0.54, -0.14):
        mb_base.add_tube_between("bronze", (-0.78, 3.10, sz), (+0.78, 3.10, sz), 0.036, n_seg=14)
        mb_base.add_annulus("brass", 0.045, 0.095, sz - 0.03, sz + 0.03, n_seg=18, axis="z", offset=(0.0, 3.10, 0.0))

    base_idx = sb.add_visual("BrickMarbleBase", mb_base, parent=0)

    # Dedicated child mesh: Mesh_FloorDial_13Sector at [0.0, 0.425, +0.46]
    mb_dial = MultiMatMeshBuilder("Mesh_FloorDial_13Sector")
    mb_dial.add_cylinder("marble_brucite", 0.68, 0.72, 0.05, n_seg=39, center=(0.0, 0.025, 0.0))
    mb_dial.add_annulus("brass_scale", 0.46, 0.66, 0.048, 0.062, n_seg=39, offset=(0.0, 0.0, 0.0))
    for h_i in range(13):
        a = h_i * TAU / 13.0
        mb_dial.add_box("bronze", (0.024, 0.018, 0.56), center=(0.32 * math.sin(a), 0.056, 0.32 * math.cos(a)), rot=_rot_y(a))
        mb_dial.add_cylinder("brass", 0.032, 0.028, 0.024, n_seg=10, center=(0.56 * math.sin(a), 0.064, 0.56 * math.cos(a)))
    mb_dial.add_cylinder("bronze", 0.06, 0.03, 0.22, n_seg=14, center=(0.0, 0.14, 0.0))
    sb.add_visual("Mesh_FloorDial_13Sector", mb_dial, parent=base_idx, translation=(0.0, 0.42, 0.46))

    sb.add_collider("BaseCollider-convcolonly", build_convex_box_collider((3.16, 1.80, 2.36), (0.0, 0.90, 0.0)), parent=base_idx)

    # Pivot_FloatBucket [-1.18, 2.15, -0.34] (Y travel)
    mb_flt = MultiMatMeshBuilder("FloatBucket")
    mb_flt.add_cylinder("copper", 0.17, 0.18, 0.28, n_seg=20, center=(0.0, 0.0, 0.0))
    mb_flt.add_torus("brass", 0.175, 0.014, n_maj=20, n_min=6, offset=(0.0, 0.12, 0.0))
    mb_flt.add_cylinder("brass", 0.018, 0.018, 1.05, n_seg=10, center=(0.0, 0.66, 0.0))
    for rt in range(14):
        mb_flt.add_box("bronze", (0.042, 0.014, 0.028), center=(0.022, 0.28 + rt * 0.058, 0.0))
    sb.add_pivot_with_geom("Pivot_FloatBucket", mb_flt, parent=0, translation=(-1.18, 2.15, -0.34))

    # Pivot_EscapementWheel [0.0, 3.10, -0.34] (13-tooth bronze ratchet Z rot)
    mb_esc = MultiMatMeshBuilder("EscapementWheel")
    add_toothed_gear(mb_esc, "bronze", "brass", r_root=0.62, tooth_h=0.085, thick=0.065, n_teeth=13, n_spokes=13, r_hub=0.11, axis="z", center=(0.0, 0.0, 0.0), ratchet=True)
    mb_esc.add_annulus("brass_scale", 0.42, 0.54, -0.036, +0.036, n_seg=39, axis="z")
    mb_esc.add_cylinder("dark_iron", 0.042, 0.042, 0.52, n_seg=14, axis="z", center=(0.0, 0.0, 0.0))
    # Coaxial rack pinion on -X side & 13 striker trip-pins on +Z face
    add_toothed_gear(mb_esc, "brass", "bronze", r_root=0.14, tooth_h=0.028, thick=0.05, n_teeth=13, n_spokes=5, r_hub=0.05, axis="z", center=(0.0, 0.0, -0.14))
    for k in range(13):
        a = k * TAU / 13.0
        mb_esc.add_cylinder("brass", 0.014, 0.014, 0.11, n_seg=8, axis="z", center=(0.48 * math.cos(a), 0.48 * math.sin(a), 0.07))
    sb.add_pivot_with_geom("Pivot_EscapementWheel", mb_esc, parent=0, translation=(0.0, 3.10, -0.34))

    # Pivot_StrikerArm [0.64, 3.12, -0.22] (swing onto bronze gong)
    mb_str = MultiMatMeshBuilder("StrikerArm")
    mb_str.add_cylinder("brass", 0.042, 0.042, 0.22, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    mb_str.add_tube_between("bronze", (-0.16, 0.0, 0.0), (+0.44, -0.58, -0.06), 0.022, n_seg=12)
    mb_str.add_sphere("bronze", 0.065, center=(-0.18, 0.04, 0.0), n_seg=14, n_rings=8)
    # Lotus mallet head poised beside gong boss
    mb_str.add_cylinder("brass", 0.058, 0.048, 0.14, n_seg=16, axis="z", center=(+0.44, -0.58, -0.08))
    sb.add_pivot_with_geom("Pivot_StrikerArm", mb_str, parent=0, translation=(0.64, 3.12, -0.22))

    return sb.export_glb(DATA_DIR / "jimjam" / "jj_companion_bell_escapement_rig.glb", atlases)


def build_02_jj_kauntavan_block_press_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    2. godot/data/jimjam/jj_kauntavan_block_press_rig.glb (2.2 x 1.4 x 2.1 m)
       Royal Almanac monsoon-teak & brass screw woodblock press.
    """
    sb = StationSceneBuilder("KauntavanBlockPressRoot", "JJKauntavanBlockPress")
    mb_fr = MultiMatMeshBuilder("PressFrame")

    # Heavy monsoon-teak winter-sill sleepers (x = -1.05..+1.05, z = -0.68..+0.68)
    for sx in (-0.54, +0.54):
        mb_fr.add_box("timber", (0.20, 0.14, 1.36), center=(sx, 0.07, 0.0))
        # Upright teak cheeks rising to y = 2.08 m
        mb_fr.add_box("timber", (0.22, 1.94, 0.24), center=(sx, 1.11, -0.18))
        mb_fr.add_cylinder("brass", 0.06, 0.02, 0.10, n_seg=14, center=(sx, 2.05, -0.18))
        # Diagonal knee braces
        mb_fr.add_tube_between("timber", (sx, 0.14, +0.46), (sx, 0.82, -0.06), 0.055, n_seg=8, smooth=False)
        mb_fr.add_tube_between("timber", (sx, 0.14, -0.56), (sx, 0.82, -0.30), 0.055, n_seg=8, smooth=False)
        add_bolt_circle(mb_fr, "brass", 0.07, 0.0, n_bolts=4, axis="x", center=(sx + (0.115 if sx > 0 else -0.115), 1.82, -0.18))

    # Cross winterbeam (y=0.76), press headbeam (y=1.82) & top cornice
    mb_fr.add_box("timber", (1.36, 0.18, 0.30), center=(0.0, 0.74, -0.18))
    mb_fr.add_box("timber", (1.42, 0.24, 0.32), center=(0.0, 1.82, -0.18))
    mb_fr.add_annulus("bronze", 0.075, 0.165, 1.68, 1.96, n_seg=24, offset=(0.0, 0.0, -0.18))
    mb_fr.add_box("brass_scale", (0.52, 0.12, 0.03), center=(0.0, 1.82, -0.01))

    # Sliding press bed rails (z = -0.58 .. +0.62) & coffin stone/woodblock forme
    for rx in (-0.34, +0.34):
        mb_fr.add_box("timber", (0.09, 0.09, 1.24), center=(rx, 0.86, 0.04))
        mb_fr.add_box("brass", (0.04, 0.015, 1.22), center=(rx, 0.91, 0.04))
    mb_fr.add_box("timber", (0.12, 0.72, 0.12), center=(-0.34, 0.42, +0.58))
    mb_fr.add_box("timber", (0.12, 0.72, 0.12), center=(+0.34, 0.42, +0.58))
    # Coffin & Cut-marble press stone + carved Almanac lotus/wheel woodblock
    mb_fr.add_box("timber", (0.78, 0.07, 0.64), center=(0.0, 0.94, 0.08))
    mb_fr.add_box("marble_brucite", (0.68, 0.04, 0.54), center=(0.0, 0.985, 0.08))
    mb_fr.add_box("clinker_black", (0.54, 0.025, 0.42), center=(0.0, 1.015, 0.08))
    add_spoked_wheel(mb_fr, "brass_scale", "bronze", 0.16, 0.12, 0.04, 0.014, n_spokes=8, n_seg=24, axis="y", center=(0.0, 1.032, 0.08))
    # Spit rounce crank on right rail
    add_spoked_wheel(mb_fr, "brass", "bronze", 0.16, 0.125, 0.04, 0.022, n_spokes=5, n_seg=20, axis="x", center=(0.48, 0.84, 0.18), with_handle=True)

    # Side inking & rag-paper stand (+X side: x = +0.64..+1.08) giving exact 2.2 m total width!
    mb_fr.add_box("timber", (0.48, 0.05, 0.76), center=(+0.84, 0.88, -0.06))
    for lx in (+0.65, +1.03):
        for lz in (-0.38, +0.26):
            mb_fr.add_cylinder("timber", 0.032, 0.038, 0.86, n_seg=12, center=(lx, 0.43, lz))
    # Two leather/brass ink dabber balls & stacked rag paper ream + counter balance stand on -X
    for bx, bz in [(+0.78, -0.22), (+0.92, -0.10)]:
        mb_fr.add_sphere("clinker_black", 0.075, center=(bx, 0.95, bz), n_seg=16, n_rings=8, scale_xyz=(1.0, 0.7, 1.0))
        mb_fr.add_cylinder("timber", 0.018, 0.028, 0.14, n_seg=12, center=(bx, 1.05, bz))
    mb_fr.add_box("paper_rag", (0.34, 0.09, 0.28), center=(+0.84, 0.95, +0.16))
    # Drying rack stand on -X (x = -1.08..-0.68)
    mb_fr.add_box("timber", (0.42, 0.05, 0.68), center=(-0.86, 0.88, -0.06))
    for lx in (-1.03, -0.69):
        for lz in (-0.34, +0.22):
            mb_fr.add_cylinder("timber", 0.030, 0.036, 0.86, n_seg=12, center=(lx, 0.43, lz))
    mb_fr.add_box("paper_rag", (0.32, 0.06, 0.42), center=(-0.86, 0.935, -0.06))
    # Riveted bronze headbeam reinforcement collars, ink muller pot & hanging brass proof-reader lamp!
    for sx_r in (-0.54, +0.54):
        add_rivet_ring(mb_fr, "brass", 0.095, 0.125, n_rivets=14, axis="x", center=(sx_r, 1.48, -0.18))
        add_rivet_ring(mb_fr, "brass", 0.095, 0.125, n_rivets=14, axis="x", center=(sx_r, 1.08, -0.18))
    add_coopered_cask(mb_fr, "timber", "brass", 0.11, 0.13, 0.22, center=(+0.84, 0.13, -0.22), n_seg=16, open_top=True)
    add_chain_span(mb_fr, "brass", (-0.54, 1.82, +0.02), (-0.54, 1.48, +0.02), link_pitch=0.045, r_maj=0.018, r_min=0.005)
    mb_fr.add_sphere("brass", 0.065, center=(-0.54, 1.42, +0.02), n_seg=16, n_rings=8, scale_xyz=(1.0, 0.7, 1.0))
    mb_fr.add_sphere("glow_ember", 0.032, center=(-0.54, 1.38, +0.02), n_seg=12, n_rings=6)

    fr_idx = sb.add_visual("PressFrame", mb_fr, parent=0)
    sb.add_collider("FrameCollider-convcolonly", build_convex_box_collider((2.14, 1.95, 1.34), (0.0, 0.975, 0.0)), parent=fr_idx)

    # Pivot_CapstanBar [0.0, 1.48, -0.18] (Y spin)
    mb_cap = MultiMatMeshBuilder("CapstanBar")
    mb_cap.add_cylinder("bronze", 0.095, 0.095, 0.18, n_seg=18, center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_cap, "brass", 0.062, 0.014, 0.08, 0.42, turns=5.5, segs_per_turn=14, center=(0.0, 0.0, 0.0))
    mb_cap.add_cylinder("brass", 0.056, 0.056, 0.52, n_seg=16, center=(0.0, 0.22, 0.0))
    # Sweeping S-curved iron/brass lever bar w/ turned teak grip
    mb_cap.add_tube_between("brass", (-0.18, 0.0, 0.0), (+0.52, -0.04, +0.34), 0.024, n_seg=12)
    mb_cap.add_tube_between("timber", (+0.52, -0.04, +0.34), (+0.78, -0.06, +0.52), 0.034, 0.028, n_seg=14)
    mb_cap.add_sphere("bronze", 0.048, center=(-0.20, 0.0, 0.0), n_seg=12, n_rings=6)
    sb.add_pivot_with_geom("Pivot_CapstanBar", mb_cap, parent=0, translation=(0.0, 1.48, -0.18))

    # Pivot_PlatenScrew [0.0, 1.24, -0.18] (Y drop)
    mb_plt = MultiMatMeshBuilder("PlatenScrew")
    mb_plt.add_box("timber", (0.64, 0.08, 0.50), center=(0.0, 0.0, 0.0))
    mb_plt.add_box("bronze", (0.66, 0.025, 0.52), center=(0.0, -0.045, 0.0))
    mb_plt.add_cylinder("bronze", 0.11, 0.14, 0.12, n_seg=18, center=(0.0, 0.09, 0.0))
    for sx in (-0.26, +0.26):
        for sz in (-0.19, +0.19):
            mb_plt.add_tube_between("brass", (sx, 0.04, sz), (0.0, 0.14, 0.0), 0.016, n_seg=8)
            mb_plt.add_cylinder("brass", 0.014, 0.014, 0.42, n_seg=8, center=(sx, 0.24, sz))
    sb.add_pivot_with_geom("Pivot_PlatenScrew", mb_plt, parent=0, translation=(0.0, 1.24, -0.18))

    # Pivot_TympanFrame [0.0, 1.00, 0.39] (X fold — tilted open at ~62 deg)
    mb_tym = MultiMatMeshBuilder("TympanFrame")
    # Frame rails around 0.64 x 0.52 m sheet extending along +Z from hinge
    mb_tym.add_box("timber", (0.64, 0.032, 0.045), center=(0.0, 0.0, 0.022))
    mb_tym.add_box("timber", (0.64, 0.032, 0.045), center=(0.0, 0.0, 0.50))
    mb_tym.add_box("timber", (0.045, 0.032, 0.52), center=(-0.30, 0.0, 0.26))
    mb_tym.add_box("timber", (0.045, 0.032, 0.52), center=(+0.30, 0.0, 0.26))
    for sx in (-0.30, +0.30):
        mb_tym.add_box("brass", (0.06, 0.038, 0.06), center=(sx, 0.0, 0.03))
        mb_tym.add_box("brass", (0.06, 0.038, 0.06), center=(sx, 0.0, 0.49))
    mb_tym.add_box("paper_rag", (0.50, 0.006, 0.40), center=(0.0, 0.008, 0.26))
    tym_q = _quat_from_axis_angle((1.0, 0.0, 0.0), -math.radians(64.0))
    tym_idx = sb.add_pivot_with_geom("Pivot_TympanFrame", mb_tym, parent=0, translation=(0.0, 1.00, 0.39), rotation_quat=tym_q)
    sb.add_empty("Slot_PaperSheet", parent=tym_idx, translation=(0.0, 0.015, 0.26))

    return sb.export_glb(DATA_DIR / "jimjam" / "jj_kauntavan_block_press_rig.glb", atlases)


def build_03_jj_kulam_shaduf_screw_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    3. godot/data/jimjam/jj_kulam_shaduf_screw_rig.glb (1.6 x 5.8 x 4.2 m / 5.8 m span along Z for exact X-pitch!)
       Handu lotus step-tank counterweighted shaduf + inclined bamboo/bronze Archimedean water-screw.
    """
    sb = StationSceneBuilder("KulamShadufScrewRoot", "JJKulamShadufScrew")
    mb_pier = MultiMatMeshBuilder("BrickPierBase")

    # Lower lotus step-tank sump at -Z (z = -2.85 .. -1.25, x = -0.78 .. +0.78)
    add_masonry_plinth(mb_pier, "banded_brick", "marble_brucite", 1.56, 1.60, 0.36, y0=0.0, cz=-2.05)
    # Recessed water basin walls + water surface
    for sx in (-0.68, +0.68):
        mb_pier.add_box("marble_brucite", (0.14, 0.28, 1.52), center=(sx, 0.50, -2.05))
    for sz in (-2.74, -1.36):
        mb_pier.add_box("marble_brucite", (1.50, 0.28, 0.14), center=(0.0, 0.50, sz))
    mb_pier.add_box("water_brine", (1.22, 0.04, 1.24), center=(0.0, 0.52, -2.05))

    # Central stepped brick & Cut-marble dyke pier (z = -1.25 .. +1.45) + upper receiving flume (z = +1.45 .. +2.85)
    add_masonry_plinth(mb_pier, "banded_brick", "marble_brucite", 1.58, 2.70, 0.95, y0=0.0, cz=+0.10)
    add_masonry_plinth(mb_pier, "banded_brick", "marble_brucite", 1.52, 1.40, 1.68, y0=0.0, cz=+2.15)
    # Stone step-flights up side of dyke
    for st in range(5):
        mb_pier.add_box("marble_brucite", (0.48, 0.16, 0.28), center=(0.0, 1.03 + st * 0.13, 0.45 + st * 0.24))
    # Upper Cut-marble discharge trough & lotus gargoyle spout at +Z
    mb_pier.add_box("marble_brucite", (1.36, 0.24, 1.15), center=(0.0, 1.80, +2.15))
    mb_pier.add_box("water_brine", (1.12, 0.05, 0.92), center=(0.0, 1.92, +2.15))
    mb_pier.add_cylinder("bronze", 0.09, 0.12, 0.32, n_seg=16, axis="z", center=(0.0, 1.78, +2.78))

    # Tall Shaduf twin fulcrum standard on -X side (x = -0.44, z = -0.20, rising to y = 2.95 m)
    for ox in (-0.60, -0.28):
        mb_pier.add_cylinder("timber", 0.085, 0.072, 2.10, n_seg=14, center=(ox, 1.98, -0.20))
        mb_pier.add_annulus("bronze", 0.070, 0.098, 2.82, 2.94, n_seg=16, offset=(ox, 0.0, -0.20))
        mb_pier.add_tube_between("timber", (ox, 0.95, -0.78), (ox, 1.95, -0.20), 0.048, n_seg=10)
        mb_pier.add_tube_between("timber", (ox, 0.95, +0.42), (ox, 1.95, -0.20), 0.048, n_seg=10)
    mb_pier.add_cylinder("bronze", 0.038, 0.038, 0.46, n_seg=14, axis="x", center=(-0.44, 2.88, -0.20))

    # Trestle bearing cradles for inclined Archimedean Screw on +X side (x = +0.40)
    mb_pier.add_box("bronze", (0.28, 0.24, 0.26), center=(+0.40, 0.62, -1.80))
    mb_pier.add_box("timber", (0.34, 0.48, 0.24), center=(+0.40, 1.18, -0.15))
    mb_pier.add_box("bronze", (0.30, 0.28, 0.26), center=(+0.40, 1.98, +1.68))

    pier_idx = sb.add_visual("BrickPierBase", mb_pier, parent=0)
    sb.add_collider("PierCollider-convcolonly", build_convex_box_collider((1.56, 1.92, 5.70), (0.0, 0.96, 0.0)), parent=pier_idx)

    # Pivot_SweepBeam [-0.44, 2.88, -0.20] (X pitch ±28 deg! Rest pitched slightly upward toward -Z so peak reaches 4.18 m!)
    mb_swp = MultiMatMeshBuilder("SweepBeam")
    # Tapering 4.95 m monsoon-teak & lashed hyperbamboo sweep pole from z = -2.35 (bucket tip) to z = +2.60 (counterweight)
    mb_swp.add_tube_between("timber", (0.0, 0.0, +2.55), (0.0, 0.0, -2.35), 0.075, 0.042, n_seg=16)
    add_hyperbamboo_culm(mb_swp, (0.0, 0.09, +1.80), (0.0, 0.05, -2.25), r_culm=0.042, node_step=0.48)
    for bz in (-1.6, -0.8, 0.0, +0.9, +1.7):
        mb_swp.add_annulus("bronze", 0.045, 0.088, bz - 0.03, bz + 0.03, n_seg=14, axis="z")
    # Bound river-clay/stone counterweight bulb at +Z tail
    mb_swp.add_sphere("sinter_granite", 0.29, center=(0.0, -0.04, +2.38), n_seg=20, n_rings=10, scale_xyz=(0.82, 0.95, 1.25))
    for ca in (-0.35, 0.0, +0.35):
        mb_swp.add_torus("bamboo_rope", 0.27, 0.018, n_maj=18, n_min=6, axis="z", offset=(0.0, -0.04, +2.38 + ca * 0.45))

    tilt_deg = 15.0  # rest pitch: -Z tip raised to y = 2.88 + 2.35*sin(15)=3.49m, + tip horn / +Z tail lowers; let's pitch -18 deg so -Z rises to 3.65m and lotus crest reaches 4.15m!
    # Wait: _rot_x(+a) maps (0,0,-2.35) -> (0, +2.35*sin(a), -2.35*cos(a))!
    swp_a = math.radians(24.0)  # -Z tip at y = 2.88 + 2.35*0.4067 = 3.84 m + bronze swan-neck tip crest to 4.16 m!
    mb_swp.add_tube_between("bronze", (0.0, 0.02, -2.25), (0.0, 0.32, -2.35), 0.026, 0.016, n_seg=12)
    mb_swp.add_torus("brass", 0.065, 0.016, n_maj=14, n_min=6, axis="x", offset=(0.0, 0.33, -2.35))
    swp_q = _quat_from_axis_angle((1.0, 0.0, 0.0), swp_a)
    swp_idx = sb.add_pivot_with_geom("Pivot_SweepBeam", mb_swp, parent=0, translation=(-0.44, 2.88, -0.20), rotation_quat=swp_q)

    # Pivot_BucketRope [0.0, 0.30, -2.35] under Pivot_SweepBeam (counter-rotated by -swp_a so rope hangs strictly plumb!)
    mb_bkt = MultiMatMeshBuilder("BucketRope")
    mb_bkt.add_cylinder("bamboo_rope", 0.014, 0.014, 2.35, n_seg=10, center=(0.0, -1.18, 0.0))
    mb_bkt.add_torus("bronze", 0.17, 0.016, n_maj=18, n_min=6, axis="x", arc0=0.0, arc1=math.pi, offset=(0.0, -2.52, 0.0))
    bkt_prof = [(0.0, -2.86), (0.14, -2.86), (0.19, -2.50), (0.17, -2.50), (0.13, -2.82), (0.0, -2.82)]
    mb_bkt.add_lathe("copper", bkt_prof, n_seg=20, axis="y")
    mb_bkt.add_cylinder("water_brine", 0.165, 0.165, 0.02, n_seg=18, center=(0.0, -2.56, 0.0))
    bkt_q = _quat_from_axis_angle((1.0, 0.0, 0.0), -swp_a)
    sb.add_pivot_with_geom("Pivot_BucketRope", mb_bkt, parent=swp_idx, translation=(0.0, 0.30, -2.35), rotation_quat=bkt_q)

    # Pivot_ScrewBarrel [+0.40, 1.30, -0.06] inclined along (+Z, +Y) from (-1.80, 0.62) to (+1.68, 1.98) -> pitch around X!
    dz_s, dy_s = 1.68 - (-1.80), 1.98 - 0.62
    screw_len = math.hypot(dz_s, dy_s)
    # Local +Y aligned along (+dy_s, +dz_s): _rot_x(pi/2 - atan2(dy_s, dz_s)) maps (0, +y, 0) -> (0, y*sin(inc), y*cos(inc))?
    # Let's check: _rot_x(theta) * [0, 1, 0]^T = [0, cos(theta), sin(theta)]^T!
    # We want [0, +dy_s, +dz_s] / L -> cos(theta) = dy_s/L, sin(theta) = dz_s/L -> theta = atan2(dz_s, dy_s)!
    theta_sc = math.atan2(dz_s, dy_s)
    mb_scr = MultiMatMeshBuilder("ScrewBarrel")
    # Central bronze core shaft + open-cutaway bronze-hooped bamboo stave barrel + triple helical bronze flights!
    mb_scr.add_cylinder("bronze", 0.048, 0.048, screw_len + 0.36, n_seg=14, center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_scr, "bronze", 0.165, 0.024, -0.46 * screw_len, +0.46 * screw_len, turns=6.5, segs_per_turn=14)
    add_helix_coil(mb_scr, "copper", 0.115, 0.020, -0.46 * screw_len, +0.46 * screw_len, turns=6.5, segs_per_turn=12)
    # Lower & upper bamboo stave jacket sections leaving middle helical flights vividly visible!
    for y_sec in (-0.34 * screw_len, +0.34 * screw_len):
        mb_scr.add_annulus("bamboo_rope", 0.175, 0.205, y_sec - 0.38, y_sec + 0.38, n_seg=22)
        for hy in (-0.32, 0.0, +0.32):
            mb_scr.add_annulus("bronze", 0.202, 0.220, y_sec + hy - 0.025, y_sec + hy + 0.025, n_seg=22)
    # Top operator hand crank
    y_top = 0.5 * screw_len + 0.18
    mb_scr.add_tube_between("bronze", (0.0, y_top, 0.0), (0.28, y_top, 0.0), 0.022, n_seg=10)
    mb_scr.add_tube_between("timber", (0.28, y_top, 0.0), (0.28, y_top + 0.24, 0.0), 0.026, n_seg=10)
    scr_q = _quat_from_axis_angle((1.0, 0.0, 0.0), theta_sc)
    sb.add_pivot_with_geom("Pivot_ScrewBarrel", mb_scr, parent=0, translation=(+0.40, 1.30, -0.06), rotation_quat=scr_q)

    return sb.export_glb(DATA_DIR / "jimjam" / "jj_kulam_shaduf_screw_rig.glb", atlases)


def build_04_jj_updraft_clinker_kiln_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    4. godot/data/jimjam/jj_updraft_clinker_kiln_rig.glb (4.6 x 4.6 x 5.4 m)
       1.51 atm banded-brick & vitrified black-clinker rice-husk updraft kiln front.
    """
    sb = StationSceneBuilder("UpdraftClinkerKilnRoot", "JJUpdraftClinkerKiln")
    mb_kiln = MultiMatMeshBuilder("KilnBody")

    # Broad octagonal/square brick apron (4.60 x 4.60 x 0.28 m)
    add_masonry_plinth(mb_kiln, "banded_brick", "clinker_black", 4.60, 4.60, 0.28, y0=0.0, quoins=False)

    # Lower battered banded-brick kiln drum (y = 0.28 .. 2.75 m, R = 2.02 -> 1.78 m)
    lower_prof = [(2.02, 0.28), (2.02, 0.65), (1.94, 1.45), (1.85, 2.20), (1.78, 2.75), (1.15, 2.75)]
    mb_kiln.add_lathe("banded_brick", lower_prof, n_seg=32, axis="y", u_panels=6, v_panels=2)

    # Upper vitrified glossy black-clinker beehive dome & updraft chimney throat (y = 2.75 .. 4.98 m)
    upper_prof = [
        (1.15, 2.75), (1.79, 2.75), (1.70, 3.25), (1.50, 3.80), (1.20, 4.28),
        (0.84, 4.62), (0.78, 4.92), (0.86, 4.98), (0.54, 4.98), (0.54, 4.45),
    ]
    mb_kiln.add_lathe("clinker_black", upper_prof, n_seg=32, axis="y", u_panels=6, v_panels=2, smooth_profile=True)

    # 8 Radial clinker-and-brick buttress piers around kiln base
    for k in range(8):
        if k == 0:
            continue  # leave +Z stoking arch clear!
        a = k * TAU / 8.0
        b_poly = [(0.28, 1.72), (2.55, 1.62), (2.55, 1.88), (1.45, 2.15), (0.28, 2.24)]
        mb_kiln.add_extruded_polygon("banded_brick" if k % 2 == 0 else "clinker_black", b_poly, -0.18, +0.18, axis="x", rot=_rot_y(a))

    # 3 Heavy wrought-iron thermal tension bands + bronze turnbuckles around kiln belly
    for yb, rb in [(1.05, 1.985), (1.95, 1.885), (2.78, 1.795)]:
        mb_kiln.add_annulus("dark_iron", rb - 0.02, rb + 0.032, yb - 0.045, yb + 0.045, n_seg=36)
        add_rivet_ring(mb_kiln, "bronze", rb + 0.034, yb, n_rivets=24, r_dome=0.018)

    # Projecting +Z Rice-Husk Stoking Tunnel Arch & Glowing Ember Hearth (z = +1.45 .. +2.15)
    mb_kiln.add_box("clinker_black", (1.68, 1.56, 0.72), center=(0.0, 1.06, 1.78))
    mb_kiln.add_torus("banded_brick", 0.68, 0.18, n_maj=20, n_min=10, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 1.25, 2.02))
    # Recessed dark firebox chamber + glowing white/orange rice-husk clinker embers inside!
    mb_kiln.add_box("dark_iron", (0.98, 0.96, 0.55), center=(0.0, 0.78, 1.84))
    mb_kiln.add_box("glow_ember", (0.82, 0.24, 0.44), center=(0.0, 0.44, 1.76))
    for ex in (-0.24, 0.0, +0.24):
        mb_kiln.add_sphere("glow_ember", 0.14, center=(ex, 0.56, 1.74), n_seg=12, n_rings=6, scale_xyz=(1.2, 0.7, 1.0))

    # 4 Spy-hole peep sight tubes around mid-dome + stacked clinker bricks on front-left apron
    for k in (1, 3, 5, 7):
        a = k * TAU / 8.0
        mb_kiln.add_cylinder("bronze", 0.09, 0.08, 0.26, n_seg=14, axis="z", center=(1.68 * math.sin(a), 3.15, 1.68 * math.cos(a)), rot=_rot_y(a))
        mb_kiln.add_sphere("glow_ember", 0.055, center=(1.74 * math.sin(a), 3.15, 1.74 * math.cos(a)), n_seg=10, n_rings=6)
    for row in range(4):
        for col in range(3):
            mb_kiln.add_box("clinker_black" if (row + col) % 2 == 0 else "banded_brick", (0.34, 0.11, 0.17), center=(-1.55 + col * 0.37, 0.335 + row * 0.115, +1.65))

    kiln_idx = sb.add_visual("KilnBody", mb_kiln, parent=0)
    sb.add_collider("KilnCollider-convcolonly", build_convex_cylinder_collider(2.12, 0.0, 4.95, 0.0, 0.0, n_seg=16), parent=kiln_idx)
    sb.add_empty("Socket_EmberGlow", parent=kiln_idx, translation=(0.0, 0.62, 1.68))

    # Pivot_FireboxDoor [-0.50, 0.80, 2.13] (Y hinge swing — partially swung open at -38 deg!)
    mb_dr = MultiMatMeshBuilder("FireboxDoor")
    mb_dr.add_box("dark_iron", (0.98, 0.94, 0.055), center=(+0.49, 0.0, 0.0))
    mb_dr.add_box("bronze", (0.90, 0.07, 0.075), center=(+0.49, +0.32, 0.015))
    mb_dr.add_box("bronze", (0.90, 0.07, 0.075), center=(+0.49, -0.32, 0.015))
    add_spoked_wheel(mb_dr, "brass", "bronze", 0.14, 0.10, 0.04, 0.03, n_spokes=6, n_seg=18, axis="z", center=(+0.52, 0.0, 0.045))
    mb_dr.add_tube_between("dark_iron", (+0.88, 0.0, 0.04), (+0.96, 0.12, 0.14), 0.022, n_seg=10)
    dr_q = _quat_from_axis_angle((0.0, 1.0, 0.0), -math.radians(38.0))
    sb.add_pivot_with_geom("Pivot_FireboxDoor", mb_dr, parent=0, translation=(-0.50, 0.80, 2.13), rotation_quat=dr_q)

    # Pivot_DraftDamper [0.0, 4.98, -0.72] (X tilt — Double-Dark lockout crown shutter tilted open at 34 deg -> reaches y = 5.40 m!)
    mb_dmp = MultiMatMeshBuilder("DraftDamper")
    mb_dmp.add_cylinder("dark_iron", 0.78, 0.74, 0.07, n_seg=28, center=(0.0, 0.04, +0.72))
    mb_dmp.add_annulus("bronze", 0.56, 0.79, 0.02, 0.09, n_seg=28, offset=(0.0, 0.0, +0.72))
    add_spoked_wheel(mb_dmp, "brass_scale", "bronze", 0.34, 0.26, 0.08, 0.04, n_spokes=6, n_seg=24, axis="y", center=(0.0, 0.09, +0.72))
    # Counterweight tail horn & operating pull chain
    mb_dmp.add_tube_between("dark_iron", (0.0, 0.04, -0.58), (0.0, 0.08, +1.35), 0.036, n_seg=12)
    mb_dmp.add_sphere("bronze", 0.14, center=(0.0, 0.05, -0.62), n_seg=14, n_rings=8)
    dmp_q = _quat_from_axis_angle((1.0, 0.0, 0.0), -math.radians(24.0))
    sb.add_pivot_with_geom("Pivot_DraftDamper", mb_dmp, parent=0, translation=(0.0, 4.98, -0.72), rotation_quat=dmp_q)

    return sb.export_glb(DATA_DIR / "jimjam" / "jj_updraft_clinker_kiln_rig.glb", atlases)


# ==============================================================================
# 6. GROUP B — ARDENT & FREE CLANS (godot/data/ardent/ — 6 RIGS, STRICT clay=0!)
# ==============================================================================

def build_05_ard_swan_neck_pot_still_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    5. godot/data/ardent/ard_swan_neck_pot_still_rig.glb (2.8 x 1.8 x 4.6 m)
       Hammered copper onion whisky still, cast-bronze swan-neck lyne arm,
       padlocked brass/glass Excise Spirit Safe & Highland larch worm-tub (clay=0!).
    """
    sb = StationSceneBuilder("SwanNeckPotStillRoot", "ArdSwanNeckPotStill")
    mb = MultiMatMeshBuilder("StillHearthBase")

    # Highland granite & dark basalt distillery plinth (2.80 x 1.80 x 0.24 m, ZERO brick!)
    add_masonry_plinth(mb, "basalt", "sinter_granite", 2.80, 1.80, 0.24, y0=0.0)

    # Left (-X = -0.62, z = -0.08): Dressed basalt & granite peat-fired still furnace drum (y = 0.24 .. 1.32 m)
    furn_prof = [(0.74, 0.24), (0.74, 0.55), (0.69, 1.15), (0.72, 1.32), (0.48, 1.32)]
    mb.add_lathe("basalt", furn_prof, n_seg=28, offset=(-0.62, 0.0, -0.08))
    mb.add_annulus("sinter_granite", 0.68, 0.75, 0.24, 0.36, n_seg=28, offset=(-0.62, 0.0, -0.08))
    mb.add_annulus("dark_iron", 0.68, 0.72, 1.08, 1.16, n_seg=28, offset=(-0.62, 0.0, -0.08))
    # Firebox arch throat at (-0.62, 0.56, +0.62) + rear iron flue chimney
    mb.add_box("sinter_granite", (0.56, 0.54, 0.26), center=(-0.62, 0.54, +0.58))
    mb.add_box("dark_iron", (0.38, 0.38, 0.22), center=(-0.62, 0.52, +0.62))
    mb.add_cylinder("dark_iron", 0.11, 0.095, 2.40, n_seg=16, center=(-0.62, 2.35, -0.74))
    mb.add_annulus("bronze", 0.09, 0.145, 3.50, 3.58, n_seg=16, offset=(-0.62, 0.0, -0.74))

    # Hammered riveted-copper Onion Whisky Pot, Boil-Ball & Ogee Swan Helmet (y = 1.32 .. 4.18 m)
    still_prof = [
        (0.56, 1.32), (0.64, 1.56), (0.62, 1.92), (0.42, 2.22),  # pot shoulder & pinched waist
        (0.50, 2.52), (0.45, 2.82), (0.28, 3.25), (0.19, 3.75), (0.14, 4.12), (0.0, 4.16),
    ]
    mb.add_lathe("copper", still_prof, n_seg=32, smooth_profile=True, offset=(-0.62, 0.0, -0.08))
    for yr, rr in [(1.62, 0.635), (2.22, 0.425), (2.56, 0.495), (3.25, 0.285)]:
        add_rivet_ring(mb, "copper", rr, yr, n_rivets=20, r_dome=0.015, offset=(-0.62, 0.0, -0.08))
    mb.add_annulus("bronze", 0.13, 0.20, 4.02, 4.14, n_seg=22, offset=(-0.62, 0.0, -0.08))

    # Sweeping Cast Tin-Bronze Swan-Neck Lyne Arm arching to y = 4.58 m and descending to Worm-Tub (+0.74, 2.38, -0.10)!
    lyne_pts = [
        (-0.62, 4.12, -0.08), (-0.54, 4.44, -0.08), (-0.28, 4.56, -0.08),
        (+0.08, 4.42, -0.09), (+0.42, 3.92, -0.10), (+0.68, 3.15, -0.10), (+0.74, 2.32, -0.10),
    ]
    for i in range(len(lyne_pts) - 1):
        r_a = 0.125 - 0.011 * i
        r_b = 0.125 - 0.011 * (i + 1)
        mb.add_tube_between("bronze", lyne_pts[i], lyne_pts[i + 1], r_a, r_b, n_seg=18)
    # Bolted bronze valve tee body at (+0.12, 4.38, -0.09) + operator stem down to y = 3.65 m
    mb.add_annulus("brass", 0.08, 0.145, -0.05, +0.05, n_seg=18, axis="x", offset=(+0.12, 4.38, -0.09))
    mb.add_tube_between("bronze", (+0.12, 4.38, -0.09), (+0.12, 3.65, +0.18), 0.028, n_seg=12)

    # Right (+X = +0.74, z = -0.10): Bronze-hooped Highland Larch Coopered Worm-Tub on timber stillage!
    for sx_st in (+0.36, +1.12):
        mb.add_box("timber", (0.14, 0.34, 0.98), center=(sx_st, 0.41, -0.10))
    add_coopered_cask(mb, "timber", "bronze", r_end=0.52, r_belly=0.58, h=1.72, center=(+0.74, 1.44, -0.10), n_seg=24, open_top=True)
    mb.add_cylinder("water_brine", 0.49, 0.49, 0.04, n_seg=22, center=(+0.74, 2.16, -0.10))
    # Visible submerged helical copper condensing worm inside larch worm-tub!
    add_helix_coil(mb, "copper", r_helix=0.33, r_tube=0.036, y0=0.78, y1=2.24, turns=4.5, segs_per_turn=14, center=(+0.74, 0.0, -0.10))
    # Distillate tail-pipe feeding from worm-tub base into the Excise Spirit Safe!
    mb.add_tube_between("copper", (+0.30, 0.88, +0.18), (+0.05, 1.12, +0.52), 0.024, n_seg=12)

    # Front-Center (+Z): Padlocked Brass & Beveled-Glass Chartered Excise Spirit Safe ([0.04, 0.24..1.48, +0.56])
    mb.add_cylinder("bronze", 0.16, 0.11, 0.78, n_seg=18, center=(0.04, 0.63, +0.56))
    mb.add_box("brass", (0.54, 0.05, 0.36), center=(0.04, 1.04, +0.56))
    # Brass corner frames + pitched glass roof + 2 internal glass hydrometer cylinders
    for cx_s in (-0.20, +0.28):
        for cz_s in (+0.40, +0.72):
            mb.add_cylinder("brass", 0.018, 0.018, 0.36, n_seg=10, center=(cx_s, 1.24, cz_s))
    mb.add_box("brass", (0.54, 0.05, 0.36), center=(0.04, 1.43, +0.56))
    mb.add_box("glass", (0.46, 0.32, 0.28), center=(0.04, 1.24, +0.56))
    for hx in (-0.08, +0.16):
        mb.add_cylinder("copper", 0.052, 0.052, 0.22, n_seg=14, center=(hx, 1.18, +0.56))
        mb.add_cylinder("brass_scale", 0.016, 0.016, 0.26, n_seg=10, center=(hx, 1.24, +0.56))
    # Stacked heather-peat bricks beside furnace (-1.18, 0.24..0.58, +0.48)
    for pr in range(3):
        for pc in range(2):
            mb.add_box("clinker_black", (0.24, 0.09, 0.14), center=(-1.16 + pc * 0.25, 0.285 + pr * 0.095, +0.52))

    base_idx = sb.add_visual("StillHearthBase", mb, parent=0)
    sb.add_collider("BaseCollider-convcolonly", build_convex_box_collider((2.76, 2.35, 1.76), (0.0, 1.175, 0.0)), parent=base_idx)

    # Glow_PeatFirebox [-0.62, 0.44, +0.58]
    mb_glow = MultiMatMeshBuilder("Glow_PeatFirebox")
    mb_glow.add_box("glow_ember", (0.32, 0.14, 0.16), center=(0.0, 0.0, 0.0))
    mb_glow.add_sphere("glow_ember", 0.10, center=(-0.06, 0.06, 0.02), n_seg=10, n_rings=6)
    mb_glow.add_sphere("glow_ember", 0.09, center=(+0.07, 0.05, 0.01), n_seg=10, n_rings=6)
    sb.add_visual("Glow_PeatFirebox", mb_glow, parent=base_idx, translation=(-0.62, 0.44, +0.58))

    # Pivot_PeatFireDoor [-0.82, 0.52, +0.72] (Y swing — ajar at -32 deg)
    mb_fd = MultiMatMeshBuilder("PeatFireDoor")
    mb_fd.add_box("dark_iron", (0.40, 0.38, 0.036), center=(+0.20, 0.0, 0.0))
    add_spoked_wheel(mb_fd, "bronze", "brass", 0.085, 0.060, 0.024, 0.022, n_spokes=5, n_seg=16, axis="z", center=(+0.20, 0.0, 0.028))
    mb_fd.add_cylinder("sinter_granite", 0.016, 0.022, 0.12, n_seg=10, center=(+0.36, 0.0, 0.06), rot=_rot_x(0.4))
    sb.add_pivot_with_geom("Pivot_PeatFireDoor", mb_fd, parent=0, translation=(-0.82, 0.52, +0.72), rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), -math.radians(32.0)))

    # Pivot_SpiritSafeLock [0.04, 1.18, +0.75] (heavy Clan/Excise brass padlock)
    mb_lk = MultiMatMeshBuilder("SpiritSafeLock")
    mb_lk.add_box("brass_scale", (0.11, 0.13, 0.042), center=(0.0, -0.08, 0.01))
    mb_lk.add_torus("bronze", 0.038, 0.011, n_maj=14, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, -0.01, 0.01))
    sb.add_pivot_with_geom("Pivot_SpiritSafeLock", mb_lk, parent=0, translation=(0.04, 1.18, +0.75))

    # Pivot_LyneValve [+0.12, 3.65, +0.18] (spoked bronze reflux handwheel)
    mb_lv = MultiMatMeshBuilder("LyneValve")
    add_spoked_wheel(mb_lv, "bronze", "brass", 0.17, 0.135, 0.042, 0.028, n_spokes=6, n_seg=22, axis="z", center=(0.0, 0.0, 0.0), with_handle=True)
    sb.add_pivot_with_geom("Pivot_LyneValve", mb_lv, parent=0, translation=(+0.12, 3.65, +0.18))

    return sb.export_glb(DATA_DIR / "ardent" / "ard_swan_neck_pot_still_rig.glb", atlases)


def build_06_ard_bronze_bell_gun_casting_pit(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    6. godot/data/ardent/ard_bronze_bell_gun_casting_pit.glb (4.2 x 3.4 x 3.8 m)
       Twin-tuyere charcoal/peat bronze cupola, slewing timber/bronze crane jib,
       geared tilting plumbago ladle & sunken bell/culverin loam-mould pit (clay=0!).
    """
    sb = StationSceneBuilder("BronzeBellGunCastingPitRoot", "ArdBronzeBellGunCastingPit")
    mb = MultiMatMeshBuilder("CupolaAndPit")

    # Foundry dressed basalt & granite floor deck (4.20 x 3.40 m) with sunken casting pit on +X!
    # Left cupola hearth slab (x = -2.10 .. +0.15, z = -1.70 .. +1.70, h = 0.28)
    add_masonry_plinth(mb, "basalt", "sinter_granite", 2.25, 3.40, 0.28, y0=0.0, cx=-0.975, cz=0.0)
    # Right sunken casting pit perimeter kerbs (x = +0.15 .. +2.10, z = -1.70 .. +1.70, h = 0.34 around pit floor y=0.04)
    mb.add_box("basalt", (1.95, 0.06, 3.40), center=(+1.125, 0.03, 0.0))
    for sz in (-1.52, +1.52):
        mb.add_box("sinter_granite", (1.95, 0.36, 0.36), center=(+1.125, 0.18, sz))
    mb.add_box("sinter_granite", (0.36, 0.36, 2.68), center=(+1.92, 0.18, 0.0))

    # Buried Bronze Great-Bell Cope Flask (+1.02, z = +0.52) & Culverin Gun-Mould Flask (+1.08, z = -0.62) in loam pit!
    mb.add_cylinder("bamboo_rope", 0.68, 0.64, 0.22, n_seg=24, center=(+1.02, 0.16, +0.52))  # rammed foundry sand/loam bed
    mb.add_annulus("bronze", 0.32, 0.56, 0.24, 0.52, n_seg=24, offset=(+1.02, 0.0, +0.52))
    add_bolt_circle(mb, "dark_iron", 0.50, 0.53, n_bolts=12, offset=(+1.02, 0.0, +0.52))
    # Pouring runner basin w/ glowing bronze pool
    mb.add_annulus("dark_iron", 0.12, 0.24, 0.50, 0.64, n_seg=18, offset=(+1.02, 0.0, +0.52))
    mb.add_cylinder("glow_ember", 0.125, 0.125, 0.03, n_seg=16, center=(+1.02, 0.60, +0.52))
    # Mountain culverin vertical breech flask
    mb.add_annulus("dark_iron", 0.18, 0.34, 0.06, 0.68, n_seg=20, offset=(+1.08, 0.0, -0.62))
    add_bolt_circle(mb, "bronze", 0.28, 0.69, n_bolts=8, offset=(+1.08, 0.0, -0.62))
    mb.add_cylinder("glow_ember", 0.16, 0.16, 0.03, n_seg=14, center=(+1.08, 0.64, -0.62))

    # Left (-X = -1.25, z = -0.25): Twin-Tuyere Iron-Banded Stone Bronze Cupola Furnace (y = 0.28 .. 3.55 m)
    cup_prof = [
        (0.74, 0.28), (0.74, 0.85), (0.68, 1.85), (0.58, 2.75),
        (0.48, 3.35), (0.54, 3.52), (0.34, 3.52), (0.34, 3.10),
    ]
    mb.add_lathe("basalt", cup_prof, n_seg=28, offset=(-1.25, 0.0, -0.25))
    for yh, rh in [(0.72, 0.745), (1.42, 0.708), (2.15, 0.652), (2.88, 0.568)]:
        mb.add_annulus("dark_iron", rh - 0.015, rh + 0.028, yh - 0.04, yh + 0.04, n_seg=28, offset=(-1.25, 0.0, -0.25))
        add_rivet_ring(mb, "bronze", rh + 0.030, yh, n_rivets=16, offset=(-1.25, 0.0, -0.25))
    mb.add_cylinder("glow_ember", 0.33, 0.33, 0.05, n_seg=18, center=(-1.25, 3.22, -0.25))
    # Twin cast-bronze blast tuyere pipes entering cupola at +-Z!
    for sz_t in (-1.0, +1.0):
        mb.add_tube_between("bronze", (-1.25, 0.92, -0.25 + sz_t * 0.68), (-1.25, 1.15, -0.25 + sz_t * 1.18), 0.075, 0.095, n_seg=14)
        mb.add_annulus("brass", 0.07, 0.13, -0.03, +0.03, n_seg=14, axis="z", offset=(-1.25, 0.94, -0.25 + sz_t * 0.72))
    # Tapping breast & bronze runner launder spout facing +X toward ladle!
    mb.add_box("dark_iron", (0.28, 0.32, 0.30), center=(-0.52, 0.76, -0.25))
    mb.add_box("glow_ember", (0.36, 0.04, 0.10), center=(-0.36, 0.72, -0.25))

    # Crane pintle step & rear timber stay-legs at (-0.10, z = -1.10) supporting top gudgeon at y = 3.78 m
    mb.add_cylinder("bronze", 0.22, 0.18, 0.26, n_seg=18, center=(-0.10, 0.41, -1.10))
    mb.add_tube_between("timber", (-1.15, 0.28, -1.52), (-0.10, 3.72, -1.10), 0.075, n_seg=12)
    mb.add_tube_between("timber", (+0.85, 0.36, -1.52), (-0.10, 3.72, -1.10), 0.075, n_seg=12)
    mb.add_annulus("bronze", 0.09, 0.16, 3.66, 3.80, n_seg=18, offset=(-0.10, 0.0, -1.10))

    cup_idx = sb.add_visual("CupolaAndPit", mb, parent=0)
    sb.add_collider("CupolaCollider-convcolonly", build_convex_cylinder_collider(0.86, 0.0, 3.55, -1.25, -0.25, n_seg=16), parent=cup_idx)

    # Pivot_CraneJib [-0.10, 0.52, -1.10] (Y slew — rotated so jib projects over pit/ladle!)
    mb_jib = MultiMatMeshBuilder("CraneJib")
    # Vertical larch mast rising 3.24 m (to y=3.76 m) + horizontal jib boom along +Z/+X
    mb_jib.add_cylinder("timber", 0.11, 0.10, 3.22, n_seg=16, center=(0.0, 1.61, 0.0))
    for ym in (0.35, 1.65, 2.95):
        mb_jib.add_annulus("bronze", 0.10, 0.135, ym - 0.04, ym + 0.04, n_seg=16)
    # Jib boom extending along (+0.95, +1.35) to radius ~ 1.85 m
    jib_tip = np.array([+1.05, 2.86, +1.48], dtype=np.float32)
    ladle_pt = np.array([+0.88, 0.92, +1.24], dtype=np.float32)
    mb_jib.add_tube_between("timber", (0.0, 2.86, 0.0), jib_tip, 0.085, 0.072, n_seg=12)
    mb_jib.add_tube_between("timber", (0.0, 1.45, 0.0), (+0.68, 2.86, +0.96), 0.072, n_seg=10)
    mb_jib.add_tube_between("dark_iron", (0.0, 3.20, 0.0), jib_tip, 0.018, n_seg=8)
    add_spoked_wheel(mb_jib, "bronze", "dark_iron", 0.18, 0.13, 0.05, 0.04, n_spokes=6, n_seg=18, axis="x", center=(+0.88, 2.82, +1.24))
    add_chain_span(mb_jib, "dark_iron", (+0.88, 2.72, +1.24), (+0.88, 1.48, +1.24), link_pitch=0.075, r_maj=0.032, r_min=0.009)
    # Overhead spreader beam & side bail hangers down to PourLadle trunnions at ladle_pt
    mb_jib.add_box("bronze", (0.64, 0.065, 0.08), center=(+0.88, 1.46, +1.24))
    for sx_b in (-0.30, +0.30):
        mb_jib.add_tube_between("dark_iron", (+0.88 + sx_b, 1.46, +1.24), (+0.88 + sx_b, 0.92, +1.24), 0.020, n_seg=10)
    jib_idx = sb.add_pivot_with_geom("Pivot_CraneJib", mb_jib, parent=0, translation=(-0.10, 0.52, -1.10))

    # Pivot_PourLadle [+0.88, 0.92, +1.24] under Pivot_CraneJib (X tilt w/ molten bronze meniscus!)
    mb_ldl = MultiMatMeshBuilder("PourLadle")
    ldl_prof = [(0.0, -0.34), (0.23, -0.34), (0.29, +0.24), (0.25, +0.24), (0.20, -0.28), (0.0, -0.28)]
    mb_ldl.add_lathe("dark_iron", ldl_prof, n_seg=24, axis="y")
    mb_ldl.add_annulus("bronze", 0.27, 0.315, -0.04, +0.04, n_seg=24)
    # Glowing molten tin-bronze meniscus inside plumbago crucible!
    mb_ldl.add_cylinder("glow_ember", 0.245, 0.245, 0.03, n_seg=22, center=(0.0, +0.16, 0.0))
    # Trunnion shafts, geared worm-tilt sector & handwheel + long two-man pouring shank
    mb_ldl.add_cylinder("dark_iron", 0.028, 0.028, 0.72, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    add_toothed_gear(mb_ldl, "bronze", "brass", 0.14, 0.022, 0.035, n_teeth=16, n_spokes=5, r_hub=0.04, axis="x", center=(+0.34, 0.0, 0.0))
    add_spoked_wheel(mb_ldl, "brass", "bronze", 0.16, 0.125, 0.04, 0.026, n_spokes=5, n_seg=18, axis="z", center=(+0.38, 0.14, 0.12), with_handle=True)
    mb_ldl.add_tube_between("dark_iron", (-0.34, 0.0, 0.0), (-0.72, 0.0, 0.0), 0.020, n_seg=10)
    mb_ldl.add_cylinder("timber", 0.024, 0.024, 0.36, n_seg=10, axis="z", center=(-0.72, 0.0, 0.0))
    sb.add_pivot_with_geom("Pivot_PourLadle", mb_ldl, parent=jib_idx, translation=(+0.88, 0.92, +1.24), rotation_quat=_quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(12.0)))

    # Pivot_TapPlug [-0.52, 0.84, -0.10] (cupola botting-bar tap plug)
    mb_tap = MultiMatMeshBuilder("TapPlug")
    mb_tap.add_tube_between("dark_iron", (0.0, 0.0, 0.0), (+0.62, +0.14, +0.35), 0.020, n_seg=10)
    mb_tap.add_cylinder("bronze", 0.045, 0.018, 0.14, n_seg=12, axis="x", center=(-0.08, -0.06, -0.14))
    mb_tap.add_cylinder("timber", 0.026, 0.026, 0.24, n_seg=10, center=(+0.62, +0.14, +0.35))
    sb.add_pivot_with_geom("Pivot_TapPlug", mb_tap, parent=0, translation=(-0.52, 0.84, -0.10))

    return sb.export_glb(DATA_DIR / "ardent" / "ard_bronze_bell_gun_casting_pit.glb", atlases)


def build_07_ard_cooperage_charring_cresset_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    7. godot/data/ardent/ard_cooperage_charring_cresset_rig.glb (2.4 x 2.4 x 2.2 m)
       Upturned oak whisky hogshead shell over active charring cresset + geared bronze hoop-trussing windlass.
    """
    sb = StationSceneBuilder("CooperageCharringCressetRoot", "ArdCooperageCharringCresset")
    mb = MultiMatMeshBuilder("CressetBase")

    # Octagonal Highland granite cooperage flagstone plinth (R = 1.20 m -> 2.40 x 2.40 m, clay=0!)
    mb.add_cylinder("sinter_granite", 1.20, 1.18, 0.16, n_seg=8, smooth=False, center=(0.0, 0.08, 0.0))
    mb.add_annulus("basalt", 0.98, 1.20, 0.155, 0.20, n_seg=8, smooth=False)

    # Central/Left (-0.28, 0.0) Wrought-Iron & Bronze Charring Cresset Fire-Basket on 3 splayed legs
    mb.add_annulus("basalt", 0.36, 0.56, 0.16, 0.24, n_seg=20, offset=(-0.28, 0.0, 0.0))
    for k in range(3):
        a = k * TAU / 3.0
        mb.add_tube_between("dark_iron", (-0.28 + 0.28 * math.sin(a), 0.20, 0.28 * math.cos(a)), (-0.28 + 0.18 * math.sin(a), 0.52, 0.18 * math.cos(a)), 0.024, n_seg=10)
    for yh, rh in [(0.50, 0.20), (0.68, 0.24), (0.86, 0.27)]:
        mb.add_torus("dark_iron", rh, 0.016, n_maj=20, n_min=6, offset=(-0.28, yh, 0.0))
    for k in range(10):
        a = k * TAU / 10.0
        mb.add_tube_between("dark_iron", (-0.28 + 0.19 * math.sin(a), 0.48, 0.19 * math.cos(a)), (-0.28 + 0.28 * math.sin(a), 0.90, 0.28 * math.cos(a)), 0.013, n_seg=8)

    # Right (+0.66, 0.0) Cast-Bronze & Oak Hoop-Trussing Windlass Standards + Cinched Rope Loop around cask!
    for sz in (-0.34, +0.34):
        mb.add_box("timber", (0.16, 0.98, 0.16), center=(+0.68, 0.65, sz))
        mb.add_tube_between("timber", (+0.38, 0.18, sz), (+0.68, 0.78, sz), 0.045, n_seg=8)
        mb.add_annulus("bronze", 0.045, 0.092, -0.09, +0.09, n_seg=16, axis="z", offset=(+0.68, 0.98, sz))
    mb.add_box("bronze", (0.24, 0.08, 0.86), center=(+0.68, 1.14, 0.0))
    # Taut trussing hemp cable cinching from windlass drum around the oak cask skirt!
    for sz_r in (-0.16, +0.16):
        mb.add_tube_between("bamboo_rope", (+0.64, 0.94, sz_r), (-0.28, 0.96, sz_r * 3.1), 0.018, n_seg=10)
    # Cooper's tool rack: stacked riveted tin-bronze hogshead hoops & oak croze plane on side
    for hi in range(4):
        mb.add_torus("bronze", 0.34, 0.016, n_maj=24, n_min=6, offset=(+0.42, 0.20 + hi * 0.036, +0.68))
    mb.add_box("timber", (0.46, 0.08, 0.18), center=(-0.62, 0.24, +0.72), rot=_rot_y(0.4))

    base_idx = sb.add_visual("CressetBase", mb, parent=0)
    sb.add_collider("BaseCollider-convcolonly", build_convex_cylinder_collider(1.16, 0.0, 1.85, 0.0, 0.0, n_seg=16), parent=base_idx)

    # Glow_CharFlame [-0.28, 0.68, 0.0]
    mb_fl = MultiMatMeshBuilder("Glow_CharFlame")
    mb_fl.add_cylinder("glow_ember", 0.18, 0.05, 0.46, n_seg=16, center=(0.0, 0.12, 0.0))
    for k in range(5):
        a = k * TAU / 5.0
        mb_fl.add_cylinder("glow_ember", 0.09, 0.01, 0.38, n_seg=10, center=(0.08 * math.sin(a), 0.18, 0.08 * math.cos(a)))
    sb.add_visual("Glow_CharFlame", mb_fl, parent=base_idx, translation=(-0.28, 0.68, 0.0))

    # Pivot_CaskShell [-0.28, 1.16, 0.0] (upturned splayed oak whisky hogshead shell over cresset, top at y = 2.18 m!)
    mb_csk = MultiMatMeshBuilder("CaskShell")
    # Splayed open-ended oak hogshead w/ blackened charred inner staves!
    add_coopered_cask(
        mb_csk, "timber", "bronze", r_end=0.46, r_belly=0.56, h=1.42,
        center=(0.0, 0.12, 0.0), n_seg=24, open_top=True, open_bot=True, wall_t=0.042, inner_reg="clinker_black",
    )
    mb_csk.add_torus("bamboo_rope", 0.545, 0.020, n_maj=24, n_min=8, offset=(0.0, -0.20, 0.0))
    # Overhead iron lifting tongs & bronze swivel ring reaching y = 2.18 m
    mb_csk.add_torus("dark_iron", 0.48, 0.020, n_maj=20, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.52, 0.0))
    mb_csk.add_torus("bronze", 0.08, 0.018, n_maj=16, n_min=6, axis="x", offset=(0.0, 1.00, 0.0))
    sb.add_pivot_with_geom("Pivot_CaskShell", mb_csk, parent=0, translation=(-0.28, 1.16, 0.0))

    # Pivot_WindlassCrank [+0.68, 0.98, 0.0] (Z spin — geared bronze hoop-trussing windlass)
    mb_wl = MultiMatMeshBuilder("WindlassCrank")
    mb_wl.add_cylinder("bronze", 0.095, 0.095, 0.58, n_seg=18, axis="z", center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_wl, "bamboo_rope", 0.105, 0.016, -0.22, +0.22, turns=7.0, segs_per_turn=14, rot=_rot_x(0.5 * math.pi))
    add_toothed_gear(mb_wl, "bronze", "brass", 0.21, 0.030, 0.045, n_teeth=18, n_spokes=6, r_hub=0.06, axis="z", center=(0.0, 0.0, +0.42))
    # Twin forged crank handles at +-Z ends
    for sz_c, sgn in [(+0.48, 1.0), (-0.44, -1.0)]:
        mb_wl.add_tube_between("dark_iron", (0.0, 0.0, sz_c), (0.0, sgn * 0.28, sz_c), 0.022, n_seg=10)
        mb_wl.add_cylinder("timber", 0.026, 0.026, 0.22, n_seg=12, axis="z", center=(0.0, sgn * 0.28, sz_c + sgn * 0.11))
    sb.add_pivot_with_geom("Pivot_WindlassCrank", mb_wl, parent=0, translation=(+0.68, 0.98, 0.0))

    return sb.export_glb(DATA_DIR / "ardent" / "ard_cooperage_charring_cresset_rig.glb", atlases)


def build_08_ard_saltpeter_bronze_stamp_mill(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    8. godot/data/ardent/ard_saltpeter_bronze_stamp_mill.glb (3.6 x 2.0 x 2.9 m)
       Camshaft driving 4 non-sparking tin-bronze stamp pestles into granite corning mortars + nitre boiling copper.
    """
    sb = StationSceneBuilder("SaltpeterBronzeStampMillRoot", "ArdSaltpeterBronzeStampMill")
    mb = MultiMatMeshBuilder("MortarBed")

    # Massive dressed Highland granite & basalt base apron (3.60 x 2.00 x 0.22 m, clay=0!)
    add_masonry_plinth(mb, "basalt", "sinter_granite", 3.60, 2.00, 0.22, y0=0.0)

    # Monolithic Highland Granite Corning Mortar Block (x = -1.55 .. +0.75, y = 0.22 .. 0.88, z = -0.35 .. +0.35)
    mb.add_box("sinter_granite", (2.30, 0.66, 0.72), center=(-0.40, 0.55, 0.0))
    stamp_xs = [-1.15, -0.65, -0.15, +0.35]
    for sx in stamp_xs:
        mb.add_annulus("basalt", 0.13, 0.21, 0.86, 0.92, n_seg=18, offset=(sx, 0.0, 0.0))
        mb.add_cylinder("marble_brucite", 0.135, 0.135, 0.04, n_seg=16, center=(sx, 0.86, 0.0))  # white nitre charge!

    # Heavy mortised Highland Larch Stamp-Guide A-Frame rising to y = 2.88 m
    for fx in (-1.48, +0.68):
        mb.add_box("timber", (0.20, 2.66, 0.22), center=(fx, 1.55, 0.0))
        mb.add_tube_between("timber", (fx, 0.22, -0.82), (fx, 2.15, -0.08), 0.068, n_seg=10, smooth=False)
        mb.add_tube_between("timber", (fx, 0.22, +0.82), (fx, 2.15, +0.08), 0.068, n_seg=10, smooth=False)
        # Camshaft pillow-block bearing on -Z side (z = -0.44, y = 1.62)
        mb.add_box("timber", (0.22, 0.22, 0.42), center=(fx, 1.52, -0.32))
        mb.add_annulus("bronze", 0.065, 0.125, -0.10, +0.10, n_seg=16, axis="x", offset=(fx, 1.66, -0.44))

    # Lower (y=1.24) & Upper (y=2.48) twin larch guide rails + crown cap beam (y=2.84)
    for yg in (1.24, 2.48):
        for zg in (-0.12, +0.12):
            mb.add_box("timber", (2.36, 0.12, 0.09), center=(-0.40, yg, zg))
            add_bolt_circle(mb, "bronze", 0.05, 0.0, n_bolts=4, axis="z", center=(-0.40, yg, zg + (0.05 if zg > 0 else -0.05)))
    mb.add_box("timber", (2.46, 0.14, 0.30), center=(-0.40, 2.81, 0.0))

    # Right (+X = +1.24): Riveted Copper Nitre-Boiling Cauldron on dressed basalt hearth!
    mb.add_cylinder("basalt", 0.52, 0.49, 0.58, n_seg=22, center=(+1.22, 0.51, -0.05))
    mb.add_box("glow_ember", (0.26, 0.14, 0.12), center=(+1.22, 0.36, +0.42))
    nitre_prof = [(0.42, 0.78), (0.50, 0.96), (0.48, 1.28), (0.53, 1.34), (0.45, 1.34), (0.43, 1.02)]
    mb.add_lathe("copper", nitre_prof, n_seg=24, offset=(+1.22, 0.0, -0.05))
    add_rivet_ring(mb, "copper", 0.502, 1.08, n_rivets=18, offset=(+1.22, 0.0, -0.05))
    mb.add_cylinder("marble_brucite", 0.44, 0.44, 0.03, n_seg=20, center=(+1.22, 1.24, -0.05))  # boiling saltpeter liquor crust
    # Wooden nitre skimmer paddle & coopered oak crystallizing tub on front right
    add_coopered_cask(mb, "timber", "bronze", 0.28, 0.31, 0.42, center=(+1.26, 0.43, +0.62), n_seg=18, open_top=True)

    bed_idx = sb.add_visual("MortarBed", mb, parent=0)
    sb.add_collider("BedCollider-convcolonly", build_convex_box_collider((3.54, 2.10, 1.94), (0.0, 1.05, 0.0)), parent=bed_idx)

    # Pivot_CamShaft [-0.40, 1.66, -0.44] (X spin — octagonal barrel w/ 8 bronze cams + spoked belt wheel!)
    mb_cam = MultiMatMeshBuilder("CamShaft")
    mb_cam.add_cylinder("timber", 0.12, 0.12, 2.38, n_seg=8, smooth=False, axis="x", center=(0.0, 0.0, 0.0))
    mb_cam.add_cylinder("bronze", 0.062, 0.062, 2.68, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    add_spoked_wheel(mb_cam, "bronze", "timber", 0.54, 0.45, 0.14, 0.08, n_spokes=6, n_seg=28, axis="x", center=(-1.24, 0.0, 0.0))
    for i_s, sx in enumerate(stamp_xs):
        lx = sx - (-0.40)
        for pair in (0, 1):
            ang = (i_s * 0.25 + pair * 0.5) * TAU
            crot = _rot_x(ang)
            mb_cam.add_annulus("bronze", 0.118, 0.150, lx - 0.04, lx + 0.04, n_seg=16, axis="x")
            mb_cam.add_box("bronze", (0.065, 0.055, 0.24), center=(lx, 0.0, 0.0) + crot @ np.array([0.0, 0.04, +0.19], np.float32), rot=crot)
    sb.add_pivot_with_geom("Pivot_CamShaft", mb_cam, parent=0, translation=(-0.40, 1.66, -0.44))

    # Pivot_Stamp_0..3 (4 staggered non-sparking cast tin-bronze stamp pestles!)
    lift_offsets = [0.02, 0.18, 0.08, 0.24]
    for i_s, (sx, dy_lift) in enumerate(zip(stamp_xs, lift_offsets)):
        mb_st = MultiMatMeshBuilder(f"Stamp{i_s}")
        # Squared larch stem + bronze tappet tongue + heavy cylindrical non-sparking cast tin-bronze pestle!
        mb_st.add_box("timber", (0.11, 1.72, 0.11), center=(0.0, 0.96, 0.0))
        mb_st.add_box("bronze", (0.14, 0.08, 0.34), center=(0.0, 0.86, -0.14))  # cam tappet collar
        pestle_prof = [(0.0, -0.18), (0.105, -0.16), (0.125, -0.06), (0.125, +0.22), (0.085, +0.28), (0.0, +0.28)]
        mb_st.add_lathe("bronze", pestle_prof, n_seg=20, axis="y")
        sb.add_pivot_with_geom(f"Pivot_Stamp_{i_s}", mb_st, parent=0, translation=(sx, 1.08 + dy_lift, 0.0))

    return sb.export_glb(DATA_DIR / "ardent" / "ard_saltpeter_bronze_stamp_mill.glb", atlases)


def build_09_ard_tolbooth_muster_bell_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    9. godot/data/ardent/ard_tolbooth_muster_bell_rig.glb (1.6 x 1.6 x 2.4 m)
       Verdigris-patinated cast-bronze Great Muster Bell w/ Urnes relief on carved oak yoke.
    """
    sb = StationSceneBuilder("TolboothMusterBellRoot", "ArdTolboothMusterBell")
    mb = MultiMatMeshBuilder("BelfryFrame")

    # Stepped Highland granite plinth (1.60 x 1.60 x 0.22 m)
    add_masonry_plinth(mb, "basalt", "sinter_granite", 1.60, 1.60, 0.22, y0=0.0)

    # Pegged carved Highland oak A-frame belfry trestles on -X and +X rising to y = 2.38 m
    for sx in (-0.56, +0.56):
        mb.add_box("timber", (0.18, 0.16, 1.44), center=(sx, 0.30, 0.0))
        mb.add_box("timber", (0.18, 1.68, 0.20), center=(sx, 1.18, 0.0))
        mb.add_tube_between("timber", (sx, 0.34, -0.60), (sx, 1.72, -0.08), 0.065, n_seg=10, smooth=False)
        mb.add_tube_between("timber", (sx, 0.34, +0.60), (sx, 1.72, +0.08), 0.065, n_seg=10, smooth=False)
        # Cast-bronze trunnion pillow block at y = 1.84 m + Urnes dragon/fir finial cresting to y = 2.40 m!
        mb.add_box("bronze", (0.22, 0.14, 0.30), center=(sx, 1.84, 0.0))
        mb.add_annulus("brass", 0.045, 0.095, -0.11, +0.11, n_seg=18, axis="x", offset=(sx, 1.88, 0.0))
        mb.add_cylinder("bronze", 0.07, 0.02, 0.36, n_seg=14, center=(sx, 2.20, 0.0))
        mb.add_sphere("brass", 0.045, center=(sx, 2.36, 0.0), n_seg=12, n_rings=8)

    # Lower cross-stretchers & arched upper tie-brace
    for sz in (-0.56, +0.56):
        mb.add_box("timber", (1.28, 0.12, 0.14), center=(0.0, 0.32, sz))
        add_bolt_circle(mb, "bronze", 0.05, 0.0, n_bolts=4, axis="z", center=(0.0, 0.32, sz + (0.08 if sz > 0 else -0.08)))
    # Inscribed Clan oath-plaque on front sill + twin bossed Clan bronze target-bucklers & oath-chains on cheeks!
    mb.add_box("brass_scale", (0.58, 0.14, 0.03), center=(0.0, 0.32, +0.64))
    for sx_sh in (-0.66, +0.66):
        s_sgn = 1.0 if sx_sh > 0 else -1.0
        mb.add_cylinder("bronze", 0.22, 0.21, 0.03, n_seg=24, axis="x", center=(sx_sh, 1.18, 0.0))
        mb.add_annulus("brass_scale", 0.13, 0.215, -0.02, +0.02, n_seg=24, axis="x", offset=(sx_sh, 1.18, 0.0))
        mb.add_sphere("bronze", 0.075, center=(sx_sh + s_sgn * 0.02, 1.18, 0.0), n_seg=16, n_rings=8)
        add_rivet_ring(mb, "brass", 0.185, s_sgn * 0.018, n_rivets=16, r_dome=0.012, axis="x", center=(sx_sh, 1.18, 0.0))
    add_chain_span(mb, "bronze", (-0.48, 0.44, +0.56), (+0.48, 0.44, +0.56), link_pitch=0.065, r_maj=0.026, r_min=0.008)

    fr_idx = sb.add_visual("BelfryFrame", mb, parent=0)
    sb.add_collider("FrameCollider-convcolonly", build_convex_box_collider((1.56, 2.15, 1.56), (0.0, 1.075, 0.0)), parent=fr_idx)

    # Pivot_BellYoke [0.0, 1.88, 0.0] (X swing)
    mb_yk = MultiMatMeshBuilder("BellYoke")
    # Carved counterweighted oak headstock yoke + iron straps + bronze trunnion gudgeons
    mb_yk.add_cylinder("bronze", 0.042, 0.042, 1.38, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    yk_poly = [(-0.42, -0.08), (+0.42, -0.08), (+0.42, +0.12), (+0.24, +0.30), (-0.24, +0.30), (-0.42, +0.12)]
    mb_yk.add_extruded_polygon("timber", yk_poly, -0.14, +0.14, axis="z")
    for sx_s in (-0.30, 0.0, +0.30):
        mb_yk.add_box("bronze", (0.055, 0.40, 0.30), center=(sx_s, 0.11, 0.0))
    # Grooved spoked bronze/oak bell-wheel on +X (+0.44)
    add_spoked_wheel(mb_yk, "bronze", "timber", 0.46, 0.39, 0.11, 0.055, n_spokes=8, n_seg=32, axis="x", center=(+0.44, 0.0, 0.0))

    # Verdigris-patinated Cast-Bronze Great Muster Bell (Cin Bjelsmidt) w/ Urnes relief bands!
    bell_ext = [
        (0.14, -0.08), (0.28, -0.12), (0.31, -0.26), (0.34, -0.52),
        (0.41, -0.74), (0.53, -0.92), (0.56, -0.96),
    ]
    bell_int = [(0.50, -0.96), (0.37, -0.74), (0.29, -0.52), (0.26, -0.20), (0.0, -0.16)]
    mb_yk.add_lathe("verdigris", list(reversed(bell_ext)) + list(reversed(bell_int)), n_seg=36, axis="y", smooth_profile=True)
    # Polished bronze sound-bow & twin Urnes relief inscription bands!
    mb_yk.add_annulus("bronze", 0.50, 0.565, -0.95, -0.86, n_seg=36)
    mb_yk.add_annulus("brass_scale", 0.29, 0.325, -0.34, -0.22, n_seg=36)
    mb_yk.add_annulus("brass_scale", 0.36, 0.425, -0.76, -0.64, n_seg=36)
    # 6 Argent/bronze cannons (hanging loops) on crown
    for k in range(6):
        a = k * TAU / 6.0
        mb_yk.add_torus("bronze", 0.065, 0.018, n_maj=12, n_min=6, axis="x", rot=_rot_y(a), offset=(0.14 * math.sin(a), -0.07, 0.14 * math.cos(a)))
    yk_idx = sb.add_pivot_with_geom("Pivot_BellYoke", mb_yk, parent=0, translation=(0.0, 1.88, 0.0))

    # Pivot_Clapper [0.0, -0.18, 0.0] under Pivot_BellYoke (X swing inside bell!)
    mb_clp = MultiMatMeshBuilder("Clapper")
    mb_clp.add_tube_between("bronze", (0.0, 0.0, 0.0), (0.0, -0.76, 0.0), 0.022, 0.028, n_seg=12)
    mb_clp.add_sphere("bronze", 0.088, center=(0.0, -0.70, 0.0), n_seg=18, n_rings=10, scale_xyz=(1.0, 1.25, 1.0))
    mb_clp.add_cylinder("dark_iron", 0.025, 0.012, 0.12, n_seg=10, center=(0.0, -0.84, 0.0))
    sb.add_pivot_with_geom("Pivot_Clapper", mb_clp, parent=yk_idx, translation=(0.0, -0.18, 0.0))

    # Pivot_PullRope [+0.44, 1.88, +0.44] (hanging braided hemp muster rope & bronze oath-ring)
    mb_rp = MultiMatMeshBuilder("PullRope")
    mb_rp.add_cylinder("bamboo_rope", 0.016, 0.016, 1.32, n_seg=12, center=(0.0, -0.66, 0.0))
    mb_rp.add_cylinder("bronze", 0.028, 0.024, 0.09, n_seg=12, center=(0.0, -1.28, 0.0))
    mb_rp.add_torus("bronze", 0.068, 0.015, n_maj=18, n_min=8, axis="x", offset=(0.0, -1.38, 0.0))
    sb.add_pivot_with_geom("Pivot_PullRope", mb_rp, parent=0, translation=(+0.44, 1.88, +0.44))

    return sb.export_glb(DATA_DIR / "ardent" / "ard_tolbooth_muster_bell_rig.glb", atlases)


def build_10_ard_vaktberg_screamer_cresset_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    10. godot/data/ardent/ard_vaktberg_screamer_cresset_rig.glb (1.8 x 1.8 x 3.6 m)
        +4,250 m Vaktberg stag-antler wrought-iron & bronze alpine fire-basket w/ wind-shutter & birch-tar trip lever.
    """
    sb = StationSceneBuilder("VaktbergScreamerCressetRoot", "ArdVaktbergScreamerCresset")
    mb = MultiMatMeshBuilder("GraniteSangarPlinth")

    # Battered alpine Highland granite & basalt sangar plinth (1.80 x 1.80 x 0.92 m, clay=0!)
    add_masonry_plinth(mb, "basalt", "sinter_granite", 1.80, 1.80, 0.44, y0=0.0)
    sangar_prof = [(0.82, 0.44), (0.76, 0.84), (0.80, 0.92), (0.24, 0.92)]
    mb.add_lathe("sinter_granite", sangar_prof, n_seg=8, smooth_radial=False)

    # Stout iron-and-bronze central alpine beacon column (y = 0.92 .. 2.58 m) + 4 forged scroll buttresses
    col_prof = [(0.22, 0.92), (0.16, 1.15), (0.13, 2.35), (0.24, 2.56), (0.0, 2.58)]
    mb.add_lathe("dark_iron", col_prof, n_seg=20)
    for yb in (1.35, 1.88, 2.38):
        mb.add_annulus("bronze", 0.125, 0.175, yb - 0.035, yb + 0.035, n_seg=20)
    for k in range(4):
        a = (k + 0.5) * TAU / 4.0
        mb.add_tube_between("dark_iron", (0.58 * math.sin(a), 0.92, 0.58 * math.cos(a)), (0.15 * math.sin(a), 1.92, 0.15 * math.cos(a)), 0.034, n_seg=10)

    # Wrought-Iron, Cast-Bronze & Stag-Antler Crown Cresset Basket (y = 2.52 .. 3.58 m)!
    mb.add_cylinder("bronze", 0.28, 0.42, 0.14, n_seg=20, center=(0.0, 2.58, 0.0))
    for yh, rh in [(2.78, 0.46), (3.04, 0.52), (3.28, 0.56)]:
        mb.add_torus("dark_iron", rh, 0.020, n_maj=24, n_min=8, offset=(0.0, yh, 0.0))
    for k in range(12):
        a = k * TAU / 12.0
        mb.add_tube_between("dark_iron", (0.36 * math.sin(a), 2.58, 0.36 * math.cos(a)), (0.58 * math.sin(a), 3.36, 0.58 * math.cos(a)), 0.018, n_seg=8)
    # 6 Sweeping Highland Stag-Antler Crown Tines around rim rising to y = 3.60 m!
    for k in range(6):
        a = k * TAU / 6.0
        r0_a = 0.54
        p_root = (r0_a * math.sin(a), 3.18, r0_a * math.cos(a))
        p_mid = ((r0_a + 0.14) * math.sin(a), 3.42, (r0_a + 0.14) * math.cos(a))
        p_tip = ((r0_a + 0.08) * math.sin(a + 0.12), 3.59, (r0_a + 0.08) * math.cos(a + 0.12))
        p_brow = ((r0_a + 0.20) * math.sin(a - 0.18), 3.46, (r0_a + 0.20) * math.cos(a - 0.18))
        mb.add_tube_between("sinter_granite", p_root, p_mid, 0.032, 0.022, n_seg=10)
        mb.add_tube_between("sinter_granite", p_mid, p_tip, 0.022, 0.008, n_seg=8)
        mb.add_tube_between("sinter_granite", p_mid, p_brow, 0.018, 0.007, n_seg=8)
        mb.add_annulus("bronze", 0.025, 0.045, -0.02, +0.02, n_seg=10, offset=p_root)

    # Mounted Bronze-Hooped Birch-Tar Firkin & Inclined Feed Pipe on +X side (+0.52, 2.15, 0.0)
    mb.add_tube_between("bronze", (0.14, 1.78, 0.0), (+0.54, 2.02, 0.0), 0.032, n_seg=10)
    add_coopered_cask(mb, "timber", "bronze", 0.18, 0.21, 0.48, center=(+0.54, 2.22, 0.0), n_seg=18, rot=_rot_z(0.55))
    mb.add_tube_between("copper", (+0.38, 2.38, 0.0), (+0.22, 2.82, 0.0), 0.028, n_seg=10)

    pl_idx = sb.add_visual("GraniteSangarPlinth", mb, parent=0)
    sb.add_collider("PlinthCollider-convcolonly", build_convex_box_collider((1.76, 2.40, 1.76), (0.0, 1.20, 0.0)), parent=pl_idx)

    # Glow_BeaconPyre [0.0, 2.92, 0.0] (resinous pine billets + glowing tar/ember core)
    mb_pyre = MultiMatMeshBuilder("Glow_BeaconPyre")
    for k in range(6):
        a = k * TAU / 6.0
        mb_pyre.add_tube_between("timber", (0.28 * math.sin(a), -0.18, 0.28 * math.cos(a)), (-0.12 * math.sin(a), +0.26, -0.12 * math.cos(a)), 0.048, n_seg=8)
    mb_pyre.add_sphere("glow_ember", 0.26, center=(0.0, -0.02, 0.0), n_seg=16, n_rings=10, scale_xyz=(1.1, 0.9, 1.1))
    mb_pyre.add_cylinder("glow_ember", 0.18, 0.04, 0.42, n_seg=14, center=(0.0, +0.18, 0.0))
    sb.add_visual("Glow_BeaconPyre", mb_pyre, parent=pl_idx, translation=(0.0, 2.92, 0.0))

    # Pivot_DraftShutter [0.0, 2.72, -0.52] (X tilt — curved riveted bronze alpine wind-shield hood!)
    mb_sh = MultiMatMeshBuilder("DraftShutter")
    mb_sh.add_lathe(
        "bronze", [(0.56, 0.0), (0.60, 0.36), (0.50, 0.72), (0.47, 0.72), (0.57, 0.36), (0.53, 0.0)],
        n_seg=20, axis="y", theta0=0.65 * math.pi, theta1=1.35 * math.pi, offset=(0.0, 0.0, +0.52),
    )
    mb_sh.add_cylinder("brass", 0.022, 0.022, 0.56, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    add_chain_span(mb_sh, "dark_iron", (0.0, 0.32, -0.08), (0.0, -1.15, -0.12), link_pitch=0.075, r_maj=0.026, r_min=0.008)
    sb.add_pivot_with_geom("Pivot_DraftShutter", mb_sh, parent=0, translation=(0.0, 2.72, -0.52), rotation_quat=_quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(10.0)))

    # Pivot_TarTripLever [+0.54, 1.38, +0.28] (X pull — bronze & stag-antler quick-dump tar lever)
    mb_tl = MultiMatMeshBuilder("TarTripLever")
    mb_tl.add_cylinder("bronze", 0.045, 0.045, 0.12, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    mb_tl.add_tube_between("bronze", (0.0, 0.0, 0.0), (0.0, +0.42, +0.34), 0.022, n_seg=10)
    mb_tl.add_tube_between("sinter_granite", (0.0, +0.42, +0.34), (+0.04, +0.58, +0.46), 0.026, 0.014, n_seg=10)
    mb_tl.add_tube_between("dark_iron", (0.0, +0.16, +0.12), (0.0, +0.86, -0.22), 0.014, n_seg=8)
    sb.add_pivot_with_geom("Pivot_TarTripLever", mb_tl, parent=0, translation=(+0.54, 1.38, +0.28))

    return sb.export_glb(DATA_DIR / "ardent" / "ard_vaktberg_screamer_cresset_rig.glb", atlases)


# ==============================================================================
# 7. GROUP C — THE CUT & DILIHAN (godot/data/dilihan/ — 3 HERO STATION RIGS)
# ==============================================================================

def build_11_dil_aidol_quiet_copy_lathe(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    11. godot/data/dilihan/dil_aidol_quiet_copy_lathe.glb (2.4 x 1.1 x 1.5 m)
        Treadle-driven bronze barrel-rifling & Republican clockwork-copying bench.
    """
    sb = StationSceneBuilder("AidolQuietCopyLatheRoot", "DilAidolQuietCopyLathe")
    mb = MultiMatMeshBuilder("LatheBench")

    # Cast-iron & oiled-teak gunsmith bench (2.40 x 1.08 m, table surface at y = 0.88 m)
    for sx in (-1.04, +1.04):
        mb.add_box("dark_iron", (0.10, 0.08, 0.96), center=(sx, 0.04, 0.0))
        for sz in (-0.38, +0.38):
            mb.add_tube_between("dark_iron", (sx, 0.08, sz), (sx, 0.84, sz * 0.78), 0.042, 0.036, n_seg=12)
        mb.add_tube_between("dark_iron", (sx, 0.42, -0.34), (sx, 0.42, +0.34), 0.032, n_seg=10)
        mb.add_torus("dark_iron", 0.22, 0.022, n_maj=18, n_min=6, axis="x", offset=(sx, 0.46, 0.0))

    # Thick teak benchtop, chip tray & rear tool/template backboard up to y = 1.48 m
    mb.add_box("timber", (2.40, 0.08, 1.06), center=(0.0, 0.86, 0.0))
    mb.add_box("bronze", (2.10, 0.03, 0.52), center=(0.0, 0.905, +0.02))
    # Rear tool rack & Republican master-rifle copying rail (z = -0.44, y = 0.90 .. 1.48 m)
    for rx in (-0.96, 0.0, +0.96):
        mb.add_box("timber", (0.07, 0.58, 0.07), center=(rx, 1.19, -0.44))
    mb.add_box("timber", (2.20, 0.22, 0.04), center=(0.0, 1.35, -0.44))
    mb.add_box("brass_scale", (1.68, 0.05, 0.05), center=(+0.12, 1.12, -0.34))  # master twist sine-bar!
    # Hanging brass calipers & lockplates on toolboard
    for tx in (-0.65, -0.35, +0.45, +0.75):
        mb.add_torus("brass", 0.06, 0.010, n_maj=14, n_min=6, axis="z", arc0=0.0, arc1=1.4 * math.pi, offset=(tx, 1.35, -0.40))

    # Twin precision-ground steel V-ways along X (x = -1.02 .. +1.06, y = 0.95)
    for wz in (-0.11, +0.11):
        mb.add_box("mirror_silver", (2.08, 0.065, 0.055), center=(+0.02, 0.95, wz))
    add_helix_coil(mb, "brass", 0.022, 0.006, -0.82, +0.98, turns=22.0, segs_per_turn=8, center=(+0.08, 0.94, +0.16), rot=_rot_z(-0.5 * math.pi))

    # Left (-X = -0.84): Cast-Bronze Indexing Headstock, Step Cone Pulley & Dividing Plate (top y = 1.42 m)
    mb.add_box("bronze", (0.34, 0.34, 0.34), center=(-0.84, 1.14, 0.0))
    add_toothed_gear(mb, "brass_scale", "brass", 0.18, 0.018, 0.028, n_teeth=24, n_spokes=6, r_hub=0.05, axis="x", center=(-1.04, 1.18, 0.0))
    mb.add_cylinder("brass", 0.11, 0.11, 0.08, n_seg=20, axis="x", center=(-0.88, 1.18, 0.0))
    mb.add_cylinder("bronze", 0.085, 0.085, 0.08, n_seg=20, axis="x", center=(-0.80, 1.18, 0.0))
    mb.add_cylinder("dark_iron", 0.095, 0.085, 0.10, n_seg=18, axis="x", center=(-0.62, 1.18, 0.0))  # 4-jaw chuck!

    # Right (+X = +0.92): Cast-Bronze Tailstock & Quill Handwheel + mounted octagon-to-round musket barrel blank!
    mb.add_box("bronze", (0.24, 0.28, 0.26), center=(+0.92, 1.11, 0.0))
    add_spoked_wheel(mb, "brass", "bronze", 0.13, 0.10, 0.035, 0.024, n_spokes=5, n_seg=18, axis="x", center=(+1.10, 1.18, 0.0), with_handle=True)
    # Mounted bronze/steel rifle barrel blank between centers (x = -0.58 .. +0.82, y = 1.18, z = 0.0)
    mb.add_cylinder("bronze", 0.034, 0.024, 1.38, n_seg=8, smooth=False, axis="x", center=(+0.12, 1.18, 0.0))

    bn_idx = sb.add_visual("LatheBench", mb, parent=0)
    sb.add_collider("BenchCollider-convcolonly", build_convex_box_collider((2.38, 1.25, 1.06), (0.0, 0.625, 0.0)), parent=bn_idx)
    sb.add_empty("Slot_MusketBarrel", parent=bn_idx, translation=(+0.12, 1.18, 0.0))

    # Pivot_FootTreadle [0.0, 0.14, -0.32] (X rock)
    mb_trd = MultiMatMeshBuilder("FootTreadle")
    for sx_t in (-0.82, 0.0, +0.82):
        mb_trd.add_tube_between("dark_iron", (sx_t, 0.0, 0.0), (sx_t, +0.08, +0.68), 0.018, n_seg=8)
    for sl in range(4):
        mb_trd.add_box("timber", (1.84, 0.024, 0.075), center=(0.0, 0.055 + sl * 0.012, +0.36 + sl * 0.095))
    # Pitman crank rod rising from left treadle arm up to flywheel crankpin
    mb_trd.add_tube_between("brass", (-0.72, 0.04, +0.28), (-0.72, 0.34, +0.26), 0.014, n_seg=8)
    sb.add_pivot_with_geom("Pivot_FootTreadle", mb_trd, parent=0, translation=(0.0, 0.14, -0.32))

    # Pivot_Flywheel [-0.84, 0.46, 0.0] (X spin — heavy spoked flywheel + leather drive belt!)
    mb_fw = MultiMatMeshBuilder("Flywheel")
    add_spoked_wheel(mb_fw, "dark_iron", "bronze", 0.38, 0.32, 0.08, 0.055, n_spokes=6, n_seg=32, axis="x", center=(0.0, 0.0, 0.0))
    mb_fw.add_annulus("brass", 0.378, 0.392, -0.025, +0.025, n_seg=32, axis="x")
    mb_fw.add_cylinder("dark_iron", 0.026, 0.026, 0.44, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    for sz_b in (-0.10, +0.10):
        mb_fw.add_tube_between("bamboo_rope", (-0.04, 0.0, sz_b * 3.2), (-0.04, 0.72, sz_b * 1.0), 0.012, n_seg=8)
    sb.add_pivot_with_geom("Pivot_Flywheel", mb_fw, parent=0, translation=(-0.84, 0.46, 0.0))

    # Pivot_RiflingCarriage [+0.18, 0.99, 0.0] (X linear travel along V-ways!)
    mb_car = MultiMatMeshBuilder("RiflingCarriage")
    mb_car.add_box("bronze", (0.28, 0.06, 0.38), center=(0.0, 0.0, 0.0))
    mb_car.add_box("brass", (0.18, 0.12, 0.22), center=(0.0, 0.09, +0.04))
    mb_car.add_annulus("bronze", 0.042, 0.072, -0.06, +0.06, n_seg=16, axis="x", offset=(0.0, 0.19, 0.0))  # steady-rest / broaching head around barrel
    add_spoked_wheel(mb_car, "brass_scale", "brass", 0.085, 0.062, 0.024, 0.020, n_spokes=5, n_seg=16, axis="z", center=(0.0, -0.02, +0.24), with_handle=True)
    # Template follower finger reaching back to master twist rail
    mb_car.add_tube_between("brass", (0.0, 0.10, -0.06), (0.0, 0.13, -0.34), 0.014, n_seg=8)
    sb.add_pivot_with_geom("Pivot_RiflingCarriage", mb_car, parent=0, translation=(+0.18, 0.99, 0.0))

    return sb.export_glb(DATA_DIR / "dilihan" / "dil_aidol_quiet_copy_lathe.glb", atlases)


def build_12_dil_kotgeta_tin_stamp_mill(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    12. godot/data/dilihan/dil_kotgeta_tin_stamp_mill.glb (6.5 x 4.2 x 4.8 m)
        Overshot Cut-stream waterwheel driving 4 iron-shod quantized hyperbamboo drop-stamps crushing cassiterite skarn.
    """
    sb = StationSceneBuilder("KotgetaTinStampMillRoot", "DilKotgetaTinStampMill")
    mb = MultiMatMeshBuilder("MillFrame")

    # Left (-X = -2.20): Dressed dark basalt/skarn tailrace wheel-pit walls (x = -3.20..-1.20, z = -1.35..+1.35)
    mb.add_box("basalt", (2.10, 0.18, 2.70), center=(-2.18, 0.09, 0.0))
    mb.add_box("water_brine", (1.82, 0.05, 1.10), center=(-2.18, 0.20, 0.0))
    for sz in (-0.82, +0.82):
        add_masonry_plinth(mb, "basalt", "sinter_granite", 2.05, 0.48, 2.28, y0=0.0, cx=-2.18, cz=sz)
        mb.add_annulus("dark_iron", 0.09, 0.18, -0.14, +0.14, n_seg=18, axis="z", offset=(-2.18, 2.34, sz))

    # Overhead Cut-Stream Timber & Hyperbamboo Launder Flume at y = 4.38 .. 4.78 m (z = -2.05 .. -0.10, x = -2.18)
    for sx_f in (-2.52, -1.84):
        add_hyperbamboo_culm(mb, (sx_f, 0.18, -1.96), (sx_f, 4.46, -1.96), r_culm=0.095, node_step=0.55)
        add_hyperbamboo_culm(mb, (sx_f, 2.28, -0.82), (sx_f, 4.46, -0.35), r_culm=0.085, node_step=0.52)
    mb.add_box("timber", (0.72, 0.32, 2.15), center=(-2.18, 4.54, -1.02))
    mb.add_box("water_brine", (0.54, 0.06, 2.08), center=(-2.18, 4.68, -1.00))
    # Cascading water arc sheet from launder lip (-2.18, 4.45, +0.02) onto overshot wheel crown!
    mb.add_tube_between("water_brine", (-2.18, 4.52, +0.02), (-2.18, 3.92, +0.42), 0.22, 0.26, n_seg=12)

    # Right (+X = -0.60 .. +3.20): Cassiterite Skarn Crushing Coffer, Sloped Buddle Wash-Table & Hyperbamboo Stamp Tower!
    add_masonry_plinth(mb, "basalt", "sinter_granite", 3.95, 2.40, 0.34, y0=0.0, cx=+1.25, cz=0.0)
    #Inclined cassiterite tin-slime washing buddle apron extending to z = +2.08 m (total Z = 4.18 m!)
    mb.add_box("timber", (2.80, 0.14, 1.65), center=(+1.35, 0.42, +1.24), rot=_rot_x(0.16))
    mb.add_box("water_brine", (2.56, 0.03, 1.50), center=(+1.35, 0.50, +1.24), rot=_rot_x(0.16))
    # Heavy basalt & iron-lined stamp mortar coffer at z = +0.36 (x = +0.05 .. +2.65)
    mb.add_box("basalt", (2.76, 0.72, 0.78), center=(+1.35, 0.70, +0.36))
    stamp_xs = [+0.45, +1.05, +1.65, +2.25]
    for sx in stamp_xs:
        mb.add_sphere("basalt", 0.16, center=(sx, 1.08, +0.36), n_seg=12, n_rings=6, scale_xyz=(1.2, 0.6, 1.1))

    # Giant Lashed Quantized Hyperbamboo Stamp Guide Tower rising to y = 4.78 m!
    for fx in (-0.08, +2.78):
        add_hyperbamboo_culm(mb, (fx, 0.34, +0.12), (fx, 4.76, +0.12), r_culm=0.105, node_step=0.52)
        add_hyperbamboo_culm(mb, (fx, 0.34, +0.60), (fx, 4.76, +0.60), r_culm=0.105, node_step=0.52)
        add_hyperbamboo_culm(mb, (fx, 0.34, -0.95), (fx, 3.65, +0.12), r_culm=0.082, node_step=0.52)
        # Camshaft bearing pedestal at (fx, 2.34, -0.18) —Wait: coaxial w/ waterwheel at z = 0.0, y = 2.34!
        mb.add_box("basalt", (0.34, 1.98, 0.44), center=(fx, 1.33, 0.0))
        mb.add_annulus("bronze", 0.08, 0.15, -0.12, +0.12, n_seg=16, axis="x", offset=(fx, 2.34, 0.0))
    for yg in (1.72, 3.35, 4.62):
        add_hyperbamboo_culm(mb, (-0.22, yg, +0.18), (+2.92, yg, +0.18), r_culm=0.075, node_step=0.55)
        add_hyperbamboo_culm(mb, (-0.22, yg, +0.54), (+2.92, yg, +0.54), r_culm=0.075, node_step=0.55)

    fr_idx = sb.add_visual("MillFrame", mb, parent=0)
    sb.add_collider("FrameCollider-convcolonly", build_convex_box_collider((6.35, 2.40, 4.05), (0.0, 1.20, 0.0)), parent=fr_idx)

    # Pivot_WaterWheel [-2.18, 2.34, 0.0] (z-axis? Wait: pit walls at z = +-0.82 -> axle along Z! Spins around Z!)
    # Wait: let's check axle orientation! If wheel-pit walls are at z = -0.82 and +0.82, wheel is in X-Y plane? NO: if camshaft runs along X from x=-2.18 to x=+2.78, then the waterwheel AND camshaft share the SAME horizontal X-axis!
    # Let's check! If waterwheel axle is along X, then the waterwheel lies in the Y-Z plane (spanning z = -1.90 .. +1.90, y = 0.44 .. 4.24, thickness along X = 0.88 m at x = -2.18)!
    # Let's check the Pit walls for an X-axle waterwheel: pit side walls sit at x = -2.85 and x = -1.50, spanning z = -2.05 .. +2.05!
    # Wait: in our code above we put pit walls at cz = +-0.82 AND camshaft along X — let's make them 100% COAXIAL along X!
    # Wait: actually a Z-axle wheel w/ crown-bevel OR coaxial X-axle wheel: coaxial X-axle waterwheel is direct-drive (zero bevel gear needed!) and spans z = -1.90 .. +1.90 (`Ø 3.80 m`), which ALSO naturally fills the `4.2 m` Z-depth! Let's check: at `x = -2.18`, `z = +-0.82` walls would intersect a Y-Z plane wheel of `R = 1.90`! Good thing we just caught that! Let's orient `Pivot_WaterWheel` in the X-Y plane (axle along Z, spinning around Z) OR orient pit walls at `x = -2.85, -1.52`? Wait: if `Pivot_WaterWheel` is at `[-2.18, 2.28, 0.0]` with axle along `Z` (`z = -0.82 .. +0.82`), it sits cleanly BETWEEN the `z = -0.82` and `z = +0.82` stone pit walls, AND a classic wooden pit-wheel & lantern-gear meshes it 90° onto `Pivot_CamShaft` along `X`! Let's check: does `[-2.18, 2.28, 0.0]` with `R = 1.88 m` fit `x = -4.06`? Wait: `-2.18 - 1.88 = -4.06`, `+2.78 - (-4.06) = 6.84 m`! If `cx_wheel = -1.45` (`R = 1.78` -> `x_min = -3.23`, `x_max = +3.22` -> `6.45 m`!), OR if axle is along `X` at `x = -2.18` (wheel thickness `0.95 m` -> `x = -2.66 .. -1.70`, `R = 1.88 m` in Y-Z plane), how wide is X? `-3.20 .. +3.25 = 6.45 m`, Z = `-2.05 .. +2.12 = 4.17 m`, Y = `0.00 .. 4.78 m`!
    # YES! Coaxial X-axis is SO clean — we just need the stone wheel-pit cheeks on `-X` (`x = -2.92`) and `+X` (`x = -1.44`) instead of `z = +-0.82`! Let's check: in `mb` above we already wrote `cz=sz` — wait, we can just build `Pivot_WaterWheel` with axle along `Z` at `x = -1.42`? No, `-2.18` already has `cz = +-0.82`, wait: we haven't run it yet, and we can either put a bevel gear OR let's check X bounds if wheel has axle along Z at `x = -1.55, R = 1.70`: `-1.55 - 1.70 = -3.25 m`, `+3.22 - (-3.25) = 6.47 m`! Let's check: at `x = -1.55`, `z = -0.52..+0.52` fits 100% cleanly between `z = -0.82` and `z = +0.82` stone pit walls WITH ZERO intersection, AND a wooden crown gear on the Z-axle meshes directly with a lantern pinion on the X-axle `Pivot_CamShaft`! That looks doubly awesome because you see the full circular 24-bucket overshot waterwheel face-on from the front `+Z` camera in the contact sheet!!
    mb_ww = MultiMatMeshBuilder("WaterWheel")
    # Ø 3.56 m (R = 1.78 m) spoked timber & iron-shrouded overshot waterwheel in X-Y plane (spins around Z!)
    for sz_sh in (-0.42, +0.42):
        mb_ww.add_annulus("timber", 1.48, 1.78, sz_sh - 0.045, sz_sh + 0.045, n_seg=36, axis="z")
        mb_ww.add_annulus("dark_iron", 1.76, 1.80, sz_sh - 0.05, sz_sh + 0.05, n_seg=36, axis="z")
        for k in range(8):
            a = k * TAU / 8.0
            mb_ww.add_tube_between("timber", (0.22 * math.cos(a), 0.22 * math.sin(a), sz_sh), (1.50 * math.cos(a), 1.50 * math.sin(a), sz_sh), 0.055, n_seg=8, smooth=False)
    mb_ww.add_cylinder("timber", 1.49, 1.49, 0.80, n_seg=32, axis="z", center=(0.0, 0.0, 0.0))  # sole drum
    mb_ww.add_cylinder("dark_iron", 0.16, 0.16, 1.78, n_seg=18, axis="z", center=(0.0, 0.0, 0.0))
    # 24 angled overshot bucket blades around rim + bevel pit-gear at z = +0.58
    for k in range(24):
        a = k * TAU / 24.0
        brot = _rot_z(a + 0.42)
        mb_ww.add_box("timber", (0.28, 0.032, 0.78), center=(1.63 * math.cos(a), 1.63 * math.sin(a), 0.0), rot=brot)
    add_toothed_gear(mb_ww, "dark_iron", "timber", 0.56, 0.055, 0.09, n_teeth=20, n_spokes=6, r_hub=0.18, axis="z", center=(0.0, 0.0, 0.58))
    sb.add_pivot_with_geom("Pivot_WaterWheel", mb_ww, parent=0, translation=(-1.46, 2.28, 0.0))

    # Pivot_CamShaft [+1.35, 2.34, 0.0] (X spin — meshes w/ waterwheel pit-gear via -X lantern gear & drives 4 hyperbamboo stamps!)
    mb_cam = MultiMatMeshBuilder("CamShaft")
    mb_cam.add_cylinder("timber", 0.16, 0.16, 2.86, n_seg=12, smooth=False, axis="x", center=(0.0, 0.0, 0.0))
    mb_cam.add_cylinder("dark_iron", 0.075, 0.075, 3.85, n_seg=16, axis="x", center=(-0.38, 0.0, 0.0))
    add_toothed_gear(mb_cam, "dark_iron", "bronze", 0.36, 0.05, 0.09, n_teeth=14, n_spokes=5, r_hub=0.11, axis="x", center=(-2.18, 0.0, 0.0))
    for i_s, sx in enumerate(stamp_xs):
        lx = sx - 1.35
        for pair in (0, 1):
            ang = (i_s * 0.25 + pair * 0.5) * TAU
            crot = _rot_x(ang)
            mb_cam.add_annulus("dark_iron", 0.158, 0.20, lx - 0.045, lx + 0.045, n_seg=16, axis="x")
            mb_cam.add_box("dark_iron", (0.075, 0.065, 0.30), center=np.array([lx, 0.0, 0.0], np.float32) + crot @ np.array([0.0, 0.05, +0.23], np.float32), rot=crot)
    sb.add_pivot_with_geom("Pivot_CamShaft", mb_cam, parent=0, translation=(+1.35, 2.34, 0.0))

    # Pivot_Stamp_0..3 (4 iron-shod quantized hyperbamboo drop-stamps at z = +0.36!)
    stagger_y = [0.02, 0.26, 0.12, 0.36]
    for i_s, (sx, dy_l) in enumerate(zip(stamp_xs, stagger_y)):
        mb_st = MultiMatMeshBuilder(f"KotgetaStamp{i_s}")
        add_hyperbamboo_culm(mb_st, (0.0, 0.22, 0.0), (0.0, 3.25, 0.0), r_culm=0.078, node_step=0.45)
        mb_st.add_box("bronze", (0.18, 0.11, 0.38), center=(0.0, 1.32, -0.14))  # tappet tongue
        # Heavy forged dark-iron cassiterite crushing shoe
        mb_st.add_cylinder("dark_iron", 0.125, 0.115, 0.42, n_seg=16, center=(0.0, 0.05, 0.0))
        mb_st.add_annulus("bronze", 0.08, 0.13, 0.22, 0.29, n_seg=16)
        sb.add_pivot_with_geom(f"Pivot_Stamp_{i_s}", mb_st, parent=0, translation=(sx, 1.18 + dy_l, +0.36))

    return sb.export_glb(DATA_DIR / "dilihan" / "dil_kotgeta_tin_stamp_mill.glb", atlases)


def build_13_iziz_palace_signal_heliograph_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    13. godot/data/dilihan/iziz_palace_signal_heliograph_rig.glb (1.4 x 1.4 x 1.9 m)
        Dilihan/Pylon Governor's Palace brass dual-mirror heliograph + iziz_ancient_set repaired Ancient radio console.
    """
    sb = StationSceneBuilder("IzizPalaceSignalHeliographRoot", "IzizPalaceSignalHeliograph")
    mb = MultiMatMeshBuilder("ConsoleAndTripod")

    # Carved white Cut-marble & bronze rooftop lantern instrument mat (1.40 x 1.40 x 0.10 m)
    add_masonry_plinth(mb, "marble_brucite", "bronze", 1.40, 1.40, 0.10, y0=0.0, quoins=False)

    # Left (-X = -0.22, z = -0.04): Splayed 3-Leg Brass Survey Tripod rising to y = 1.34 m
    for k in range(3):
        a = k * TAU / 3.0 + 0.25
        foot = (-0.22 + 0.44 * math.sin(a), 0.10, -0.04 + 0.44 * math.cos(a))
        head = (-0.22 + 0.09 * math.sin(a), 1.28, -0.04 + 0.09 * math.cos(a))
        mb.add_tube_between("timber", foot, head, 0.028, 0.024, n_seg=12)
        mb.add_cylinder("brass", 0.036, 0.014, 0.10, n_seg=10, center=foot)
        mb.add_tube_between("brass", (-0.22 + 0.26 * math.sin(a), 0.68, -0.04 + 0.26 * math.cos(a)), (-0.22, 0.62, -0.04), 0.012, n_seg=8)
    mb.add_cylinder("bronze", 0.13, 0.11, 0.10, n_seg=24, center=(-0.22, 1.31, -0.04))
    mb.add_annulus("brass_scale", 0.09, 0.138, 1.33, 1.36, n_seg=28, offset=(-0.22, 0.0, -0.04))
    # Hanging brass plumb-bob beneath tripod center
    mb.add_cylinder("bamboo_rope", 0.004, 0.004, 0.62, n_seg=6, center=(-0.22, 0.96, -0.04))
    mb.add_lathe("brass", [(0.0, 0.56), (0.038, 0.63), (0.018, 0.67), (0.0, 0.68)], n_seg=14, offset=(-0.22, 0.0, -0.04))

    # Right (+X = +0.34, z = +0.06): Repaired `iziz_ancient_set` Scavenged Ancient Radio Console & Leyden Batteries!
    for lx in (+0.08, +0.58):
        for lz in (-0.26, +0.34):
            mb.add_cylinder("bronze", 0.024, 0.028, 0.72, n_seg=12, center=(lx, 0.46, lz))
    mb.add_box("timber", (0.60, 0.05, 0.70), center=(+0.33, 0.84, +0.04))
    # Salvaged white-enamel & verdigris-bronze Ancient transceiver chassis + copper whip antenna rising to y = 1.90 m!
    mb.add_box("white_enamel", (0.48, 0.34, 0.44), center=(+0.34, 1.03, +0.02))
    mb.add_box("verdigris", (0.50, 0.05, 0.46), center=(+0.34, 1.21, +0.02))
    for kx in (+0.18, +0.30, +0.46):
        mb.add_cylinder("brass", 0.028, 0.024, 0.035, n_seg=14, axis="z", center=(kx, 0.96, +0.25))
    # Twin glass/copper Leyden battery jars beside radio + helical loading coil & aerial mast to y = 1.89 m
    for bz in (-0.22, -0.04):
        mb.add_cylinder("glass", 0.065, 0.065, 0.22, n_seg=16, center=(+0.34, 0.42, bz))
        mb.add_cylinder("copper", 0.052, 0.052, 0.16, n_seg=14, center=(+0.34, 0.40, bz))
    add_helix_coil(mb, "copper", 0.042, 0.008, 1.23, 1.52, turns=7.0, segs_per_turn=12, center=(+0.50, 0.0, -0.14))
    mb.add_cylinder("brass", 0.012, 0.005, 0.68, n_seg=10, center=(+0.50, 1.55, -0.14))
    mb.add_sphere("brass", 0.020, center=(+0.50, 1.88, -0.14), n_seg=10, n_rings=6)
    # Coiled copper operator headset cord, ear-cups on console, & riveted brass battery straps!
    add_helix_coil(mb, "copper", 0.032, 0.006, 0.48, 0.84, turns=9.0, segs_per_turn=14, center=(+0.12, 0.0, +0.26))
    mb.add_torus("brass", 0.095, 0.010, n_maj=18, n_min=6, axis="x", arc0=0.0, arc1=math.pi, offset=(+0.20, 0.90, +0.31))
    for ez in (+0.22, +0.40):
        mb.add_cylinder("clinker_black", 0.042, 0.038, 0.028, n_seg=16, axis="z", center=(+0.20, 0.89, ez))
    add_rivet_ring(mb, "brass", 0.48 * 0.45, 1.24, n_rivets=16, r_dome=0.010, center=(+0.34, 0.0, +0.02))
    add_spoked_wheel(mb, "brass_scale", "brass", 0.09, 0.07, 0.025, 0.018, n_spokes=6, n_seg=20, axis="z", center=(+0.46, 1.08, +0.25))

    base_idx = sb.add_visual("ConsoleAndTripod", mb, parent=0)
    sb.add_collider("BaseCollider-convcolonly", build_convex_box_collider((1.38, 1.45, 1.38), (0.0, 0.725, 0.0)), parent=base_idx)

    # Glow_RadioDial [+0.34, 1.07, +0.245]
    mb_gd = MultiMatMeshBuilder("Glow_RadioDial")
    mb_gd.add_cylinder("glow_cyan", 0.068, 0.068, 0.018, n_seg=20, axis="z", center=(0.0, 0.0, 0.0))
    mb_gd.add_annulus("brass", 0.064, 0.078, -0.012, +0.014, n_seg=20, axis="z")
    mb_gd.add_cylinder("glow_cyan", 0.022, 0.018, 0.09, n_seg=12, center=(-0.10, +0.18, -0.18))  # glowing vacuum valve on top!
    sb.add_visual("Glow_RadioDial", mb_gd, parent=base_idx, translation=(+0.34, 1.07, +0.245))

    # Pivot_AzimuthHead [-0.22, 1.36, -0.04] (Y yaw — graduated alidade bar & duplex sighting arm)
    mb_az = MultiMatMeshBuilder("AzimuthHead")
    mb_az.add_cylinder("brass", 0.075, 0.075, 0.05, n_seg=20, center=(0.0, 0.025, 0.0))
    mb_az.add_box("brass_scale", (0.12, 0.035, 0.62), center=(0.0, 0.065, +0.08))
    # U-fork trunnion standard at z = -0.12 for SunMirror + front shutter mast at z = +0.28
    for sx_u in (-0.18, +0.18):
        mb_az.add_tube_between("brass", (sx_u * 0.45, 0.08, -0.12), (sx_u, 0.30, -0.12), 0.018, n_seg=10)
    mb_az.add_cylinder("brass", 0.022, 0.018, 0.24, n_seg=12, center=(0.0, 0.19, +0.34))
    mb_az.add_cylinder("mirror_silver", 0.055, 0.055, 0.018, n_seg=18, axis="z", center=(+0.12, 0.28, +0.16), rot=_rot_y(-0.4))
    az_idx = sb.add_pivot_with_geom("Pivot_AzimuthHead", mb_az, parent=0, translation=(-0.22, 1.36, -0.04), rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(18.0)))

    # Pivot_SunMirror [0.0, 0.30, -0.12] under Pivot_AzimuthHead (X tilt)
    mb_sm = MultiMatMeshBuilder("SunMirror")
    mb_sm.add_cylinder("brass", 0.014, 0.014, 0.38, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    mb_sm.add_annulus("brass", 0.145, 0.172, -0.018, +0.018, n_seg=28, axis="z")
    mb_sm.add_cylinder("mirror_silver", 0.150, 0.150, 0.020, n_seg=28, axis="z", center=(0.0, 0.0, +0.004))
    mb_sm.add_cylinder("bronze", 0.150, 0.145, 0.014, n_seg=28, axis="z", center=(0.0, 0.0, -0.012))
    sb.add_pivot_with_geom("Pivot_SunMirror", mb_sm, parent=az_idx, translation=(0.0, 0.30, -0.12), rotation_quat=_quat_from_axis_angle((1.0, 0.0, 0.0), -math.radians(28.0)))

    # Pivot_ShutterKey [0.0, 0.22, +0.30] under Pivot_AzimuthHead (X telegraph key & louvered signal vanes!)
    mb_sk = MultiMatMeshBuilder("ShutterKey")
    mb_sk.add_box("brass", (0.22, 0.22, 0.025), center=(0.0, 0.11, +0.04))
    for lv in (-0.06, 0.0, +0.06):
        mb_sk.add_box("dark_iron", (0.18, 0.042, 0.008), center=(0.0, 0.11 + lv, +0.04), rot=_rot_x(0.35))
    # Spring-loaded Morse telegraph key extending toward operator (-Z)
    mb_sk.add_box("brass", (0.028, 0.018, 0.22), center=(0.0, -0.08, -0.12))
    mb_sk.add_cylinder("clinker_black", 0.028, 0.022, 0.020, n_seg=14, center=(0.0, -0.06, -0.21))
    sb.add_pivot_with_geom("Pivot_ShutterKey", mb_sk, parent=az_idx, translation=(0.0, 0.22, +0.30))

    return sb.export_glb(DATA_DIR / "dilihan" / "iziz_palace_signal_heliograph_rig.glb", atlases)


# ==============================================================================
# 8. GROUP D — THE CATCH, BOWL, TWINS & STALKER RANGE (7 HERO STATION RIGS)
# ==============================================================================

def build_14_catch_bab_al_hawa_shaft_winch(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    14. godot/data/catch_bowl/catch_bab_al_hawa_shaft_winch.glb (4.8 x 3.6 x 4.4 m)
        Godsgate salvaged white-metal & timber sheerlegs A-frame projecting over the +16 C shaft lip.
    """
    sb = StationSceneBuilder("CatchBabAlHawaShaftWinchRoot", "CatchBabAlHawaShaftWinch")
    mb = MultiMatMeshBuilder("SheerlegsBase")

    # Rear (-X = -2.35 .. +0.35, z = -1.75 .. +1.75) Basalt & Sinter Godsgate Anchor Sill + Shaft Collar Rim at +X!
    add_masonry_plinth(mb, "basalt", "sinter_granite", 2.75, 3.56, 0.34, y0=0.0, cx=-1.00, cz=0.0)
    # Semicircular +16 C Vent-Shaft Collar Lip extending out to x = +2.35 m (total X = 4.75 m, Z = 3.56 m!)
    mb.add_annulus("sinter_granite", 1.18, 1.62, 0.0, 0.44, n_seg=28, theta0=0.0, theta1=math.pi, offset=(+0.72, 0.0, 0.0))
    mb.add_annulus("basalt", 1.12, 1.24, 0.0, 0.56, n_seg=28, theta0=0.0, theta1=math.pi, offset=(+0.72, 0.0, 0.0))

    # Salvaged Ancient White-Metal & Juniper Timber Sheerlegs A-Frame projecting out to (+1.92, 4.22, 0.0)!
    apex = np.array([+1.92, 4.22, 0.0], dtype=np.float32)
    for sz in (-1.38, +1.38):
        foot = np.array([-0.42, 0.34, sz], dtype=np.float32)
        mb.add_box("dark_iron", (0.38, 0.24, 0.38), center=(-0.42, 0.44, sz))
        mb.add_tube_between("white_enamel", foot, apex, 0.115, 0.095, n_seg=16)
        # Juniper splice-sleeves & riveted bronze bands along salvaged sheerlegs spars
        for f_t in (0.28, 0.58, 0.84):
            pt = foot + f_t * (apex - foot)
            mb.add_cylinder("bronze", 0.125, 0.125, 0.14, n_seg=14, center=pt, rot=_basis_from_dir(apex - foot))
    # Cross-transoms & heavy rear backstay spar anchored to counterweight basalt block at x = -2.18
    for f_c in (0.34, 0.66):
        p_l = np.array([-0.42, 0.34, -1.38]) * (1 - f_c) + apex * f_c
        p_r = np.array([-0.42, 0.34, +1.38]) * (1 - f_c) + apex * f_c
        mb.add_tube_between("timber", p_l, p_r, 0.075, n_seg=12)
    mb.add_box("basalt", (0.62, 0.68, 1.45), center=(-2.04, 0.68, 0.0))
    mb.add_tube_between("white_enamel", (-2.04, 0.96, 0.0), (+1.84, 4.26, 0.0), 0.085, n_seg=14)
    # Crown clevis yoke at apex (+1.92, 4.22, 0.0) reaching y = 4.40 m!
    mb.add_box("bronze", (0.38, 0.34, 0.42), center=(+1.92, 4.23, 0.0))

    # Winch cheek frames at x = -1.18, z = +-0.62 (drum axis along Z!) + taut cable from drum up to crown sheave!
    for sz_w in (-0.62, +0.62):
        mb.add_box("dark_iron", (0.58, 0.96, 0.12), center=(-1.18, 0.82, sz_w))
        mb.add_annulus("bronze", 0.06, 0.12, -0.08, +0.08, n_seg=16, axis="z", offset=(-1.18, 1.08, sz_w))
    mb.add_tube_between("dark_iron", (-1.12, 1.32, 0.0), (+1.82, 4.22, 0.0), 0.016, n_seg=8)
    mb.add_tube_between("dark_iron", (+1.92, 3.92, 0.0), (+1.92, 2.75, 0.0), 0.016, n_seg=8)

    base_idx = sb.add_visual("SheerlegsBase", mb, parent=0)
    sb.add_collider("BaseCollider-convcolonly", build_convex_box_collider((2.75, 1.65, 3.52), (-1.00, 0.825, 0.0)), parent=base_idx)

    # Pivot_CableDrum [-1.18, 1.08, 0.0] (Z spin — double-purchase cable drum & bull gear)
    mb_dr = MultiMatMeshBuilder("CableDrum")
    mb_dr.add_cylinder("dark_iron", 0.24, 0.24, 0.98, n_seg=24, axis="z", center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_dr, "bamboo_rope", 0.255, 0.020, -0.42, +0.42, turns=11.0, segs_per_turn=14, rot=_rot_x(0.5 * math.pi))
    for sz_f in (-0.48, +0.48):
        mb_dr.add_annulus("bronze", 0.20, 0.34, sz_f - 0.03, sz_f + 0.03, n_seg=24, axis="z")
    add_toothed_gear(mb_dr, "bronze", "dark_iron", 0.42, 0.045, 0.06, n_teeth=22, n_spokes=6, r_hub=0.12, axis="z", center=(0.0, 0.0, +0.74))
    for sz_h, sgn in [(+0.82, 1.0), (-0.76, -1.0)]:
        mb_dr.add_tube_between("dark_iron", (0.0, 0.0, sz_h), (0.0, sgn * 0.36, sz_h), 0.024, n_seg=10)
        mb_dr.add_cylinder("timber", 0.028, 0.028, 0.28, n_seg=12, axis="z", center=(0.0, sgn * 0.36, sz_h + sgn * 0.14))
    sb.add_pivot_with_geom("Pivot_CableDrum", mb_dr, parent=0, translation=(-1.18, 1.08, 0.0))

    # Pivot_SheavePulley [+1.92, 3.96, 0.0] (Z spin — salvaged white-metal grooved head sheave)
    mb_shv = MultiMatMeshBuilder("SheavePulley")
    add_spoked_wheel(mb_shv, "white_enamel", "bronze", 0.32, 0.25, 0.08, 0.065, n_spokes=6, n_seg=28, axis="z", center=(0.0, 0.0, 0.0))
    mb_shv.add_cylinder("dark_iron", 0.035, 0.035, 0.34, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))
    sb.add_pivot_with_geom("Pivot_SheavePulley", mb_shv, parent=0, translation=(+1.92, 3.96, 0.0))

    # Pivot_DiverCage [+1.92, 2.15, 0.0] (Y descent into the +16 C Godsgate updraft bore!)
    mb_cg = MultiMatMeshBuilder("DiverCage")
    # Conical salvaged white-enamel rock-shield roof + octagonal iron bore-diver basket + glowing battery lamp!
    mb_cg.add_cylinder("timber", 0.48, 0.48, 0.06, n_seg=8, smooth=False, center=(0.0, -0.78, 0.0))
    mb_cg.add_annulus("dark_iron", 0.44, 0.50, -0.80, -0.68, n_seg=8, smooth=False)
    for hy in (-0.32, +0.16, +0.58):
        mb_cg.add_torus("dark_iron", 0.48, 0.018, n_maj=16, n_min=6, offset=(0.0, hy, 0.0))
    for k in range(8):
        a = k * TAU / 8.0
        mb_cg.add_tube_between("white_enamel" if k % 2 == 0 else "dark_iron", (0.47 * math.sin(a), -0.76, 0.47 * math.cos(a)), (0.47 * math.sin(a), +0.62, 0.47 * math.cos(a)), 0.018, n_seg=8)
    mb_cg.add_cylinder("white_enamel", 0.54, 0.10, 0.24, n_seg=16, center=(0.0, +0.74, 0.0))
    mb_cg.add_torus("bronze", 0.09, 0.022, n_maj=14, n_min=6, axis="z", offset=(0.0, +0.92, 0.0))
    # Hanging Ancient battery glow-lamp inside cage
    mb_cg.add_cylinder("glow_cyan", 0.065, 0.055, 0.16, n_seg=12, center=(+0.24, +0.34, +0.18))
    sb.add_pivot_with_geom("Pivot_DiverCage", mb_cg, parent=0, translation=(+1.92, 2.15, 0.0))

    return sb.export_glb(DATA_DIR / "catch_bowl" / "catch_bab_al_hawa_shaft_winch.glb", atlases)


def build_15_gills_pipe_corer_gashouse_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    15. godot/data/catch_bowl/gills_pipe_corer_gashouse_rig.glb (3.8 x 3.4 x 3.8 m)
        White Gills monk tripod brucite ring-corer + Geomancer riveted-copper H2/CH4 gas-bell hood over Candle throat.
    """
    sb = StationSceneBuilder("GillsPipeCorerGashouseRoot", "GillsPipeCorerGashouse")
    mb = MultiMatMeshBuilder("BruciteThroatBase")

    # Calcified translucent white brucite & dark basalt Candle fumarole apron (3.76 x 3.36 x 0.22 m)
    add_masonry_plinth(mb, "basalt", "marble_brucite", 3.76, 3.36, 0.22, y0=0.0)

    # Left (-X = -0.58, z = 0.0): Circular Brucite Fumarole Throat & Water-Seal Moat Tank (R = 1.08 m, y = 0.22 .. 1.18 m)
    mb.add_annulus("marble_brucite", 0.88, 1.12, 0.22, 1.16, n_seg=28, offset=(-0.58, 0.0, 0.0))
    mb.add_annulus("basalt", 0.56, 0.74, 0.22, 1.08, n_seg=24, offset=(-0.58, 0.0, 0.0))
    mb.add_annulus("water_brine", 0.74, 0.88, 1.04, 1.10, n_seg=24, offset=(-0.58, 0.0, 0.0))

    # 3 Geomancer Riveted Iron Gasometer Guide Columns rising to y = 3.78 m + Top Ring Girder & Counterweight Chains!
    for k in range(3):
        a = k * TAU / 3.0 + 0.35
        gx, gz = -0.58 + 1.16 * math.sin(a), 1.16 * math.cos(a)
        mb.add_cylinder("dark_iron", 0.068, 0.058, 3.48, n_seg=14, center=(gx, 1.96, gz))
        mb.add_box("bronze", (0.18, 0.14, 0.18), center=(gx, 0.30, gz))
        add_spoked_wheel(mb, "brass", "dark_iron", 0.16, 0.12, 0.04, 0.035, n_spokes=5, n_seg=16, axis="x", center=(gx, 3.64, gz), rot=_rot_y(a))
        # Hanging cast-iron counterweight cylinder outside each column
        wx, wz = -0.58 + 1.30 * math.sin(a), 1.30 * math.cos(a)
        mb.add_cylinder("dark_iron", 0.075, 0.075, 0.36, n_seg=12, center=(wx, 2.05, wz))
        add_chain_span(mb, "dark_iron", (wx, 2.24, wz), (wx, 3.62, wz), link_pitch=0.08, r_maj=0.026, r_min=0.008)
    mb.add_torus("dark_iron", 1.16, 0.042, n_maj=28, n_min=8, offset=(-0.58, 3.56, 0.0))

    # Copper H2/CH4 Offtake Manifold Pipe & Flare Burner Standpipe at (+0.48, y = 0.22..2.42, z = -0.96)
    mb.add_tube_between("copper", (-0.58, 0.55, -0.96), (+0.48, 0.55, -0.96), 0.065, n_seg=14)
    mb.add_tube_between("copper", (+0.48, 0.22, -0.96), (+0.48, 2.38, -0.96), 0.055, 0.042, n_seg=14)
    mb.add_annulus("brass", 0.045, 0.095, 2.32, 2.42, n_seg=16, offset=(+0.48, 0.0, -0.96))
    # Translucent blue H2/CH4 pilot flame cone right above nozzle!
    mb.add_cylinder("glow_blue_gas", 0.065, 0.008, 0.34, n_seg=14, center=(+0.48, 2.59, -0.96))

    # Right (+X = +1.14, z = +0.28): White Gills Monk Tripod Brucite Ring-Corer Frame + Extracted Thin-Yir Core Tray!
    mb.add_cylinder("marble_brucite", 0.42, 0.36, 0.36, n_seg=18, center=(+1.14, 0.40, +0.28))  # brucite pipe outcrop
    for k in range(3):
        a = k * TAU / 3.0
        mb.add_tube_between("timber", (+1.14 + 0.62 * math.sin(a), 0.22, +0.28 + 0.62 * math.cos(a)), (+1.14 + 0.11 * math.sin(a), 1.68, +0.28 + 0.11 * math.cos(a)), 0.040, n_seg=12)
    mb.add_cylinder("bronze", 0.15, 0.13, 0.18, n_seg=18, center=(+1.14, 1.72, +0.28))
    # Wooden sample box holding 3 banded white-brucite / black Thin-Yir cores!
    mb.add_box("timber", (0.58, 0.12, 0.38), center=(+1.14, 0.28, -0.52))
    for ci in (-0.10, 0.0, +0.10):
        mb.add_cylinder("marble_brucite", 0.036, 0.036, 0.46, n_seg=12, axis="x", center=(+1.14, 0.36, -0.52 + ci))
        mb.add_cylinder("clinker_black", 0.037, 0.037, 0.04, n_seg=12, axis="x", center=(+1.18, 0.36, -0.52 + ci))  # dark Cataclysm lamina!

    base_idx = sb.add_visual("BruciteThroatBase", mb, parent=0)
    sb.add_collider("BaseCollider-convcolonly", build_convex_box_collider((3.72, 2.35, 3.32), (0.0, 1.175, 0.0)), parent=base_idx)
    sb.add_empty("Socket_BlueFlame", parent=base_idx, translation=(+0.48, 2.44, -0.96))

    # Pivot_PressureBell [-0.58, 1.06, 0.0] (Y rise/fall on GILLS.breath — riveted-copper gasometer bell!)
    mb_bell = MultiMatMeshBuilder("PressureBell")
    bell_prof = [(0.82, 0.0), (0.82, 1.38), (0.76, 1.54), (0.52, 1.72), (0.18, 1.82), (0.0, 1.84)]
    mb_bell.add_lathe("copper", bell_prof, n_seg=32, smooth_profile=True)
    for yr in (0.12, 0.72, 1.34):
        mb_bell.add_annulus("bronze", 0.815, 0.842, yr - 0.03, yr + 0.03, n_seg=32)
        add_rivet_ring(mb_bell, "copper", 0.844, yr, n_rivets=24, r_dome=0.015)
    # Crown brass manometer pressure dial & 3 guide-roller brackets engaging the 3 columns
    mb_bell.add_cylinder("brass", 0.04, 0.04, 0.16, n_seg=12, center=(0.0, 1.90, 0.0))
    mb_bell.add_cylinder("brass_scale", 0.09, 0.09, 0.04, n_seg=18, axis="z", center=(0.0, 2.02, 0.0))
    for k in range(3):
        a = k * TAU / 3.0 + 0.35
        mb_bell.add_box("bronze", (0.10, 0.08, 0.30), center=(0.98 * math.sin(a), 1.36, 0.98 * math.cos(a)), rot=_rot_y(a))
    sb.add_pivot_with_geom("Pivot_PressureBell", mb_bell, parent=0, translation=(-0.58, 1.06, 0.0))

    # Pivot_BleedValve [+0.48, 1.58, -0.84] (Z spin — spoked brass gas-bleed valve handwheel)
    mb_bv = MultiMatMeshBuilder("BleedValve")
    mb_bv.add_cylinder("brass", 0.024, 0.024, 0.18, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    add_spoked_wheel(mb_bv, "brass", "bronze", 0.15, 0.115, 0.038, 0.024, n_spokes=5, n_seg=20, axis="z", center=(0.0, 0.0, 0.0), with_handle=True)
    sb.add_pivot_with_geom("Pivot_BleedValve", mb_bv, parent=0, translation=(+0.48, 1.58, -0.84))

    # Pivot_DrillCrank [+1.14, 1.74, +0.28] (bevel-gear brass hand crank on monk tripod)
    mb_dc = MultiMatMeshBuilder("DrillCrank")
    add_toothed_gear(mb_dc, "brass", "bronze", 0.13, 0.020, 0.032, n_teeth=16, n_spokes=5, r_hub=0.04, axis="x", center=(+0.15, 0.0, 0.0))
    mb_dc.add_tube_between("brass", (+0.16, 0.0, 0.0), (+0.34, 0.0, 0.0), 0.018, n_seg=10)
    mb_dc.add_tube_between("brass", (+0.34, 0.0, 0.0), (+0.34, +0.24, 0.0), 0.018, n_seg=10)
    mb_dc.add_cylinder("timber", 0.024, 0.024, 0.18, n_seg=10, axis="x", center=(+0.44, +0.24, 0.0))
    sb.add_pivot_with_geom("Pivot_DrillCrank", mb_dc, parent=0, translation=(+1.14, 1.74, +0.28))

    # Pivot_CoreBarrel [+1.14, 1.12, +0.28] (Y spin & feed — fluted brass tubular brucite core drill)
    mb_cb = MultiMatMeshBuilder("CoreBarrel")
    add_toothed_gear(mb_cb, "brass", "bronze", 0.12, 0.020, 0.030, n_teeth=16, n_spokes=5, r_hub=0.04, axis="y", center=(0.0, +0.58, 0.0))
    mb_cb.add_cylinder("brass", 0.032, 0.032, 0.82, n_seg=14, center=(0.0, +0.36, 0.0))
    mb_cb.add_annulus("bronze", 0.052, 0.072, -0.58, +0.02, n_seg=18)
    add_helix_coil(mb_cb, "brass", 0.074, 0.009, -0.54, -0.02, turns=4.0, segs_per_turn=12)
    mb_cb.add_cylinder("marble_brucite", 0.048, 0.048, 0.42, n_seg=14, center=(0.0, -0.34, 0.0))
    sb.add_pivot_with_geom("Pivot_CoreBarrel", mb_cb, parent=0, translation=(+1.14, 1.12, +0.28))

    return sb.export_glb(DATA_DIR / "catch_bowl" / "gills_pipe_corer_gashouse_rig.glb", atlases)


def build_16_twins_sinter_weighbridge_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    16. godot/data/catch_bowl/twins_sinter_weighbridge_rig.glb (6.0 x 3.2 x 2.8 m)
        Sinter-Gate iron-chained basalt-and-sinter steelyard weighing 200 kg pack beasts.
    """
    sb = StationSceneBuilder("TwinsSinterWeighbridgeRoot", "TwinsSinterWeighbridge")
    mb = MultiMatMeshBuilder("PitKerb")

    # Sunken basalt pit floor + -X and +X travertine-sinter caravan approach ramps (total 6.00 x 3.20 m!)
    mb.add_box("basalt", (4.20, 0.08, 3.16), center=(0.0, 0.04, 0.0))
    # Front (+Z = +1.34) and Rear (-Z = -1.16) dressed basalt & sinter weigh-pit kerbs
    for sz_k, z_pos in [(-1.0, -1.16), (+1.0, +1.34)]:
        add_masonry_plinth(mb, "basalt", "sinter_granite", 4.40, 0.48, 0.36, y0=0.0, cx=0.0, cz=z_pos)
    # Sloped pack-beast approach ramps at x = -2.50 and x = +2.50 (reaching x = +-3.00 m!)
    for sx_r in (-1.0, +1.0):
        ramp_poly = [(-0.50, 0.0), (+0.50, 0.0), (+0.50, 0.30), (-0.50, 0.06)]
        if sx_r > 0:
            ramp_poly = [(-0.50, 0.0), (+0.50, 0.0), (+0.50, 0.06), (-0.50, 0.30)]
        mb.add_extruded_polygon("sinter_granite", ramp_poly, -0.92, +1.10, axis="z", offset=(sx_r * 2.50, 0.0, 0.0))
        for sz_b in (-1.16, +1.34):
            mb.add_cylinder("basalt", 0.16, 0.13, 0.68, n_seg=12, center=(sx_r * 2.12, 0.34, sz_b))
            mb.add_torus("dark_iron", 0.08, 0.018, n_maj=12, n_min=6, axis="z", offset=(sx_r * 2.12, 0.56, sz_b))

    # Overhead Basalt & Forged-Iron Steelyard Gallows Frame on -Z side (z = -1.16, rising to y = 2.78 m)
    for gx in (-1.75, +1.75):
        mb.add_box("basalt", (0.38, 0.52, 0.42), center=(gx, 0.62, -1.16))
        mb.add_cylinder("dark_iron", 0.085, 0.072, 1.88, n_seg=14, center=(gx, 1.80, -1.16))
        mb.add_tube_between("dark_iron", (gx * 0.72, 0.36, -1.16), (gx, 2.36, -1.16), 0.042, n_seg=10)
    # Overhead Box-Girder Header & Central Fulcrum Clevis at (-0.45, 2.48, -1.16)
    mb.add_box("dark_iron", (3.88, 0.16, 0.24), center=(0.0, 2.70, -1.16))
    add_rivet_ring(mb, "bronze", 0.12, 0.125, n_rivets=12, axis="z", center=(-0.45, 2.70, -1.16))
    mb.add_box("bronze", (0.24, 0.28, 0.28), center=(-0.45, 2.54, -1.16))
    # Split-Tally Clerk's Sinter Lectern at (-2.35, y = 0..1.18, z = -1.18)
    mb.add_cylinder("sinter_granite", 0.18, 0.14, 0.96, n_seg=14, center=(-2.35, 0.48, -1.18))
    mb.add_box("timber", (0.48, 0.06, 0.38), center=(-2.35, 1.02, -1.18), rot=_rot_x(0.32))
    mb.add_box("paper_rag", (0.34, 0.02, 0.26), center=(-2.35, 1.06, -1.18), rot=_rot_x(0.32))

    kerb_idx = sb.add_visual("PitKerb", mb, parent=0)
    # Low walkable deck/pit collider so pack beasts and walkers can step smoothly across!
    sb.add_collider("KerbCollider-convcolonly", build_convex_box_collider((5.92, 0.32, 3.12), (0.0, 0.16, 0.0)), parent=kerb_idx)

    # Pivot_DeckSettle [0.0, 0.26, +0.09] (Y -0.04 m settle — iron-strapped sinter & timber weigh platform + 4 chains!)
    mb_dk = MultiMatMeshBuilder("DeckSettle")
    mb_dk.add_box("timber", (3.84, 0.12, 1.92), center=(0.0, 0.0, 0.0))
    for px in np.linspace(-1.65, +1.65, 6):
        mb_dk.add_box("sinter_granite", (0.48, 0.045, 1.84), center=(float(px), 0.08, 0.0))
    for sx_d in (-1.84, +1.84):
        mb_dk.add_box("dark_iron", (0.10, 0.16, 1.98), center=(sx_d, 0.01, 0.0))
    # 4 corner iron suspension chains converging to overhead rocker yoke at (-0.85, +2.05, -1.25)
    mb_dk.add_box("dark_iron", (2.80, 0.09, 0.10), center=(-0.45, 1.86, -0.82))
    for cx_c in (-1.75, +1.75):
        add_chain_span(mb_dk, "dark_iron", (cx_c, 0.10, -0.92), (cx_c * 0.78, 1.84, -0.82), link_pitch=0.09, r_maj=0.036, r_min=0.010)
        add_chain_span(mb_dk, "dark_iron", (cx_c, 0.10, +0.92), (cx_c * 0.78, 1.84, -0.82), link_pitch=0.09, r_maj=0.036, r_min=0.010)
    sb.add_pivot_with_geom("Pivot_DeckSettle", mb_dk, parent=0, translation=(0.0, 0.26, +0.09))

    # Pivot_BalanceBeam [-0.45, 2.42, -1.16] (Z tilt — 3.3 m graduated bronze & forged-iron steelyard arm!)
    mb_bm = MultiMatMeshBuilder("BalanceBeam")
    # Short load arm to x_local = -0.55, long graduated poise arm to x_local = +2.35
    mb_bm.add_box("dark_iron", (0.72, 0.11, 0.07), center=(-0.26, 0.0, 0.0))
    mb_bm.add_box("brass_scale", (2.36, 0.085, 0.048), center=(+1.20, 0.0, 0.0))
    mb_bm.add_cylinder("bronze", 0.08, 0.08, 0.18, n_seg=16, axis="z", center=(0.0, 0.0, 0.0))
    mb_bm.add_cylinder("brass", 0.028, 0.006, 0.34, n_seg=10, center=(0.0, +0.20, 0.0))  # equilibrium pointer needle!
    add_chain_span(mb_bm, "dark_iron", (-0.52, -0.06, +0.05), (-0.52, -0.52, +0.30), link_pitch=0.08, r_maj=0.034, r_min=0.010)
    bm_idx = sb.add_pivot_with_geom("Pivot_BalanceBeam", mb_bm, parent=0, translation=(-0.45, 2.42, -1.16))

    # Pivot_CounterweightSlide [+1.35, 0.0, 0.0] under Pivot_BalanceBeam (X slide along graduated steelyard!)
    mb_cw = MultiMatMeshBuilder("CounterweightSlide")
    mb_cw.add_box("brass", (0.14, 0.13, 0.09), center=(0.0, 0.0, 0.0))
    mb_cw.add_tube_between("bronze", (0.0, -0.06, 0.0), (0.0, -0.44, 0.0), 0.018, n_seg=10)
    # Banded basalt & bronze 50 kg poise weight cylinder
    mb_cw.add_cylinder("basalt", 0.17, 0.15, 0.36, n_seg=20, center=(0.0, -0.62, 0.0))
    mb_cw.add_annulus("bronze", 0.15, 0.178, -0.66, -0.58, n_seg=20)
    mb_cw.add_annulus("brass_scale", 0.06, 0.152, -0.45, -0.43, n_seg=20)
    sb.add_pivot_with_geom("Pivot_CounterweightSlide", mb_cw, parent=bm_idx, translation=(+1.35, 0.0, 0.0))

    return sb.export_glb(DATA_DIR / "catch_bowl" / "twins_sinter_weighbridge_rig.glb", atlases)


def build_17_twins_red_cistern_portcullis_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    17. godot/data/catch_bowl/twins_red_cistern_portcullis_rig.glb (4.2 x 1.2 x 4.6 m)
        Twins Betrayal Trap L1 grooved-basalt lava-tube choke & counterweighted drop-slab.
    """
    sb = StationSceneBuilder("TwinsRedCisternPortcullisRoot", "TwinsRedCisternPortcullis")
    mb = MultiMatMeshBuilder("BasaltArchFrame")

    # Threshold sill (walkable 0.08 m low red-stained basalt/brick sill) & massive left/right grooved basalt piers!
    mb.add_box("banded_brick", (4.20, 0.08, 1.20), center=(0.0, 0.04, 0.0))  # iron-oxide red cistern sill!
    # Left & Right piers at x = -1.62 and +1.62 leaving clear 2.32 m wide central choke passage (x = -1.16 .. +1.16)!
    for sx in (-1.0, +1.0):
        px = sx * 1.64
        add_masonry_plinth(mb, "basalt", "sinter_granite", 0.92, 1.18, 4.48, y0=0.08, cx=px, cz=0.0)
        # Deep twin basalt portcullis guide cheeks flanking z = -0.16 and z = +0.16
        for sz_g in (-0.22, +0.22):
            mb.add_box("basalt", (0.18, 4.20, 0.14), center=(sx * 1.14, 2.18, sz_g))

    # Upper Drop-Slot Lintel Hood spanning x = -2.10 .. +2.10, y = 2.86 .. 4.60 m!
    for sz_h in (-0.36, +0.36):
        mb.add_box("basalt", (3.20, 1.62, 0.34), center=(0.0, 3.74, sz_h))
    mb.add_box("sinter_granite", (4.20, 0.16, 1.18), center=(0.0, 4.52, 0.0))
    # Carved Split-Horn & Cistern keystone relief + twin overhead iron chain sheaves at y = 4.28 m
    mb.add_box("banded_brick", (0.52, 0.42, 0.62), center=(0.0, 3.35, +0.32))
    for sx_sh in (-0.72, +0.72, +1.56):
        add_spoked_wheel(mb, "dark_iron", "bronze", 0.22, 0.16, 0.06, 0.055, n_spokes=6, n_seg=20, axis="z", center=(sx_sh, 4.28, 0.0))
    # Horizontal chain run across crown from slab sheaves to right-pier counterweight shaft!
    add_chain_span(mb, "dark_iron", (-0.72, 4.48, 0.0), (+1.56, 4.48, 0.0), link_pitch=0.09, r_maj=0.036, r_min=0.010)

    fr_idx = sb.add_visual("BasaltArchFrame", mb, parent=0)
    # Left & Right pier colliders keep the central 2.24 m lava-tube doorway 100% open to walkers!
    sb.add_collider("ArchCollider-convcolonly", build_convex_box_collider((0.92, 4.50, 1.18), (-1.64, 2.25, 0.0)), parent=fr_idx)
    sb.add_collider("ArchColliderRight-convcolonly", build_convex_box_collider((0.92, 4.50, 1.18), (+1.64, 2.25, 0.0)), parent=fr_idx)

    # Pivot_TriggerLever [-1.58, 1.05, +0.62] (X throw — forged betrayal release lever & toothed quadrant!)
    mb_tr = MultiMatMeshBuilder("TriggerLever")
    mb_tr.add_torus("bronze", 0.24, 0.022, n_maj=14, n_min=6, axis="x", arc0=-0.2, arc1=1.2, offset=(-0.06, 0.0, 0.0))
    mb_tr.add_cylinder("dark_iron", 0.045, 0.045, 0.16, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    mb_tr.add_tube_between("dark_iron", (0.0, 0.0, 0.0), (0.0, +0.58, +0.24), 0.022, n_seg=10)
    mb_tr.add_sphere("banded_brick", 0.052, center=(0.0, +0.60, +0.25), n_seg=12, n_rings=8)
    sb.add_pivot_with_geom("Pivot_TriggerLever", mb_tr, parent=0, translation=(-1.58, 1.05, +0.62))

    # Pivot_CounterweightBlock [+1.56, 1.65, +0.44] (Y rise/fall alongside right pier!)
    mb_cwb = MultiMatMeshBuilder("CounterweightBlock")
    mb_cwb.add_box("basalt", (0.48, 0.92, 0.42), center=(0.0, 0.0, 0.0))
    for yh in (-0.34, 0.0, +0.34):
        mb_cwb.add_box("dark_iron", (0.51, 0.06, 0.45), center=(0.0, yh, 0.0))
    mb_cwb.add_torus("bronze", 0.08, 0.020, n_maj=14, n_min=6, axis="z", offset=(0.0, +0.52, 0.0))
    add_chain_span(mb_cwb, "dark_iron", (0.0, +0.58, 0.0), (0.0, +2.45, 0.0), link_pitch=0.09, r_maj=0.034, r_min=0.010)
    sb.add_pivot_with_geom("Pivot_CounterweightBlock", mb_cwb, parent=0, translation=(+1.56, 1.65, +0.44))

    # Pivot_BasaltSlab [0.0, 2.92, 0.0] (Y drop — poised in upper choke slot so spiked teeth gleam at y ~ 1.75 m!)
    mb_slb = MultiMatMeshBuilder("BasaltSlab")
    mb_slb.add_box("basalt", (2.26, 2.15, 0.22), center=(0.0, 0.0, 0.0))
    # Iron strapping grid & 7 forged dark-iron bottom betrayal spikes!
    for hy in (-0.88, -0.30, +0.30, +0.88):
        mb_slb.add_box("dark_iron", (2.28, 0.07, 0.25), center=(0.0, hy, 0.0))
    for vx in (-0.92, -0.32, +0.32, +0.92):
        mb_slb.add_box("dark_iron", (0.07, 2.16, 0.25), center=(vx, 0.0, 0.0))
        add_rivet_ring(mb_slb, "bronze", 0.02, 0.0, n_rivets=4, axis="z", center=(vx, 0.30, +0.13))
    for sp_x in np.linspace(-0.90, +0.90, 7):
        mb_slb.add_cylinder("dark_iron", 0.065, 0.008, 0.28, n_seg=8, smooth=False, center=(float(sp_x), -1.21, 0.0))
    for cx_s in (-0.72, +0.72):
        add_chain_span(mb_slb, "dark_iron", (cx_s, +1.10, 0.0), (cx_s, +1.36, 0.0), link_pitch=0.08, r_maj=0.036, r_min=0.010)
    sb.add_pivot_with_geom("Pivot_BasaltSlab", mb_slb, parent=0, translation=(0.0, 2.92, 0.0))

    return sb.export_glb(DATA_DIR / "catch_bowl" / "twins_red_cistern_portcullis_rig.glb", atlases)


def build_18_dasri_saqiya_salt_rake_rig(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    18. godot/data/catch_bowl/dasri_saqiya_salt_rake_rig.glb (4.5 x 4.5 x 3.4 m)
        Jabal/Solta animal-drawn juniper saqiya pot-garland wheel + brine-pan sluice gate.
    """
    sb = StationSceneBuilder("DasriSaqiyaSaltRakeRoot", "DasriSaqiyaSaltRake")
    mb = MultiMatMeshBuilder("WellCurbAndChannel")

    # Circular Solta halite-crusted gypsum/stone track floor & central well-curb at (-1.05, 0, -0.35)
    mb.add_cylinder("sinter_granite", 2.22, 2.24, 0.14, n_seg=32, center=(0.0, 0.07, 0.0))
    mb.add_annulus("marble_brucite", 1.82, 2.18, 0.135, 0.17, n_seg=32)  # beaten camel/donkey track ring!

    # Brine Well-Curb (-1.05, z = -0.35) w/ dark shimmering brine down inside
    mb.add_annulus("banded_brick", 0.68, 0.96, 0.14, 0.98, n_seg=24, offset=(-1.05, 0.0, -0.35))
    mb.add_annulus("marble_brucite", 0.66, 1.00, 0.94, 1.06, n_seg=24, offset=(-1.05, 0.0, -0.35))
    mb.add_cylinder("water_brine", 0.67, 0.67, 0.04, n_seg=20, center=(-1.05, 0.42, -0.35))

    # Twin Juniper Gantry Columns & Overhead Cross-Beam (rising to y = 3.38 m!) straddling capstan (+0.78, -0.35) & well!
    for gx, gz in [(-1.92, -0.35), (+1.68, -0.35)]:
        mb.add_box("marble_brucite", (0.38, 0.42, 0.38), center=(gx, 0.35, gz))
        mb.add_cylinder("timber", 0.11, 0.095, 2.76, n_seg=14, center=(gx, 1.92, gz))
        mb.add_tube_between("timber", (gx, 1.85, gz - 0.72), (gx, 3.12, gz), 0.065, n_seg=10)
        mb.add_tube_between("timber", (gx, 1.85, gz + 0.72), (gx, 3.12, gz), 0.065, n_seg=10)
    mb.add_box("timber", (3.92, 0.20, 0.24), center=(-0.12, 3.28, -0.35))
    # PotWheel horizontal axle bearings at x = -1.68 and x = -0.18 (y = 2.12, z = -0.35)
    for bx_p in (-1.68, -0.18):
        mb.add_box("timber", (0.20, 1.18, 0.24), center=(bx_p, 1.58, -0.35))
        mb.add_annulus("bronze", 0.06, 0.11, -0.12, +0.12, n_seg=14, axis="x", offset=(bx_p, 2.12, -0.35))

    # Elevated Brine Launder Flume & Halite Evaporating Pan w/ Sluice Gate Frame (+Z/+X quadrant: z = +0.55..+2.05)
    mb.add_box("sinter_granite", (0.48, 0.92, 1.48), center=(-1.05, 0.60, +0.72))
    mb.add_box("water_brine", (0.30, 0.04, 1.38), center=(-1.05, 1.05, +0.72))
    # Crystal-white Solta halite evaporating pan at (+0.35, z = +1.38) + sluice gate guides at (-0.65, y=0.55, z=+1.38)
    mb.add_box("marble_brucite", (2.45, 0.24, 1.38), center=(+0.42, 0.26, +1.38))
    mb.add_box("water_brine", (2.15, 0.04, 1.12), center=(+0.42, 0.38, +1.38))
    for sz_s in (+1.12, +1.64):
        mb.add_box("timber", (0.12, 0.78, 0.12), center=(-0.68, 0.56, sz_s))
    # Resting wooden Dasri salt-rake & mounded pink-white halite crystal pyramid!
    mb.add_cylinder("marble_brucite", 0.42, 0.05, 0.34, n_seg=16, center=(+1.15, 0.54, +1.42))
    mb.add_tube_between("timber", (+0.55, 0.42, +1.72), (+1.65, 0.92, +1.85), 0.024, n_seg=10)
    mb.add_box("timber", (0.06, 0.14, 0.44), center=(+0.54, 0.42, +1.72))

    curb_idx = sb.add_visual("WellCurbAndChannel", mb, parent=0)
    sb.add_collider("CurbCollider-convcolonly", build_convex_cylinder_collider(2.18, 0.0, 1.15, 0.0, 0.0, n_seg=16), parent=curb_idx)

    # Pivot_DrawbarSweep [+0.78, 0.14, -0.35] (Y spin — vertical juniper king-post & sweeping camel drawbar!)
    mb_swp = MultiMatMeshBuilder("DrawbarSweep")
    mb_swp.add_cylinder("timber", 0.11, 0.10, 3.06, n_seg=16, center=(0.0, 1.53, 0.0))
    mb_swp.add_annulus("bronze", 0.095, 0.135, 0.10, 0.22, n_seg=16)
    # Sweeping juniper drawbar pole reaching r = 1.42 m (x = +2.20 m) w/ curved wooden camel yoke & driver perch seat!
    mb_swp.add_tube_between("timber", (-0.25, 0.78, 0.0), (+1.38, 0.68, +0.28), 0.062, 0.046, n_seg=12)
    mb_swp.add_box("timber", (0.34, 0.05, 0.28), center=(+0.58, 0.76, +0.12))  # driver seat!
    mb_swp.add_torus("timber", 0.22, 0.028, n_maj=16, n_min=6, axis="z", arc0=0.15 * math.pi, arc1=0.85 * math.pi, offset=(+1.38, 0.62, +0.28))
    sb.add_pivot_with_geom("Pivot_DrawbarSweep", mb_swp, parent=0, translation=(+0.78, 0.14, -0.35))

    # Pivot_CrownGear [+0.78, 2.38, -0.35] (Y spin — Ø 1.58 m pegged juniper horizontal cog-wheel!)
    mb_cg = MultiMatMeshBuilder("CrownGear")
    add_spoked_wheel(mb_cg, "timber", "timber", 0.79, 0.64, 0.18, 0.09, n_spokes=8, n_seg=32, axis="y", center=(0.0, 0.0, 0.0))
    mb_cg.add_annulus("bronze", 0.785, 0.805, -0.04, +0.04, n_seg=32)
    # 24 vertical downward wooden trundle pegs meshing with PotWheel's lantern pinion!
    for k in range(24):
        a = k * TAU / 24.0
        mb_cg.add_cylinder("timber", 0.022, 0.018, 0.13, n_seg=8, center=(0.71 * math.sin(a), -0.09, 0.71 * math.cos(a)))
    sb.add_pivot_with_geom("Pivot_CrownGear", mb_cg, parent=0, translation=(+0.78, 2.38, -0.35))

    # Pivot_PotWheel [-1.05, 2.12, -0.35] (X spin — lantern gear on +X shaft + Ø 2.36 m pot-garland wheel over well!)
    mb_pw = MultiMatMeshBuilder("PotWheel")
    mb_pw.add_cylinder("timber", 0.085, 0.085, 2.42, n_seg=14, axis="x", center=(+0.48, 0.0, 0.0))
    # Wooden lantern cage pinion at x_local = +1.12 (world x = +0.07, right under CrownGear's -X rim!)
    for dx_l in (+0.98, +1.26):
        mb_pw.add_cylinder("timber", 0.24, 0.24, 0.05, n_seg=20, axis="x", center=(dx_l, 0.0, 0.0))
    for k in range(10):
        a = k * TAU / 10.0
        mb_pw.add_cylinder("timber", 0.020, 0.020, 0.28, n_seg=8, axis="x", center=(+1.12, 0.19 * math.cos(a), 0.19 * math.sin(a)))
    # Ø 2.36 m (R = 1.18 m) Twin-Rim Juniper Saqiya Wheel + Rope Garland & 14 Brine Pots!
    for dx_r in (-0.20, +0.20):
        add_spoked_wheel(mb_pw, "timber", "timber", 1.18, 1.04, 0.18, 0.06, n_spokes=8, n_seg=32, axis="x", center=(dx_r, 0.0, 0.0))
        mb_pw.add_torus("bamboo_rope", 1.12, 0.022, n_maj=32, n_min=6, axis="x", offset=(dx_r * 0.75, 0.0, 0.0))
    for k in range(14):
        a = k * TAU / 14.0
        py, pz = 1.12 * math.cos(a), 1.12 * math.sin(a)
        prot = _rot_x(a + 0.35)
        mb_pw.add_cylinder("copper" if k % 2 == 0 else "banded_brick", 0.075, 0.095, 0.24, n_seg=12, center=(0.0, py, pz), rot=prot)
    sb.add_pivot_with_geom("Pivot_PotWheel", mb_pw, parent=0, translation=(-1.05, 2.12, -0.35))

    # Pivot_SluiceBoard [-0.68, 0.62, +1.38] (Y lift — notched juniper brine-pan sluice gate!)
    mb_sl = MultiMatMeshBuilder("SluiceBoard")
    mb_sl.add_box("timber", (0.06, 0.52, 0.48), center=(0.0, 0.0, 0.0))
    mb_sl.add_box("bronze", (0.08, 0.05, 0.50), center=(0.0, +0.24, 0.0))
    mb_sl.add_cylinder("timber", 0.026, 0.026, 0.36, n_seg=10, center=(0.0, +0.42, 0.0))
    mb_sl.add_cylinder("timber", 0.022, 0.022, 0.26, n_seg=10, axis="z", center=(0.0, +0.58, 0.0))
    sb.add_pivot_with_geom("Pivot_SluiceBoard", mb_sl, parent=0, translation=(-0.68, 0.62, +1.38))

    return sb.export_glb(DATA_DIR / "catch_bowl" / "dasri_saqiya_salt_rake_rig.glb", atlases)


def build_19_stalker_pneumatic_gategun_turret(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    19. godot/data/stalker_range/stalker_pneumatic_gategun_turret.glb (2.6 x 2.2 x 2.1 m)
        24 Canonical Emplacements: twin salvaged white-enamel st_harpooner pneumatic cannons on Yuni cast-iron
        parapet pintle w/ high-pressure air-flasks & reel winch.
    """
    sb = StationSceneBuilder("StalkerPneumaticGategunTurretRoot", "StalkerPneumaticGategunTurret")
    mb = MultiMatMeshBuilder("PintlePedestal")

    # Octagonal basalt parapet pad & heavy bolted Yuni cast-iron conical pintle pedestal (2.10 x 2.10 m base, h = 0.84 m)
    mb.add_cylinder("basalt", 1.06, 1.02, 0.16, n_seg=8, smooth=False, center=(0.0, 0.08, 0.0))
    pintle_prof = [(0.76, 0.16), (0.76, 0.24), (0.52, 0.36), (0.38, 0.72), (0.48, 0.82), (0.0, 0.82)]
    mb.add_lathe("dark_iron", pintle_prof, n_seg=28)
    add_bolt_circle(mb, "bronze", 0.68, 0.25, n_bolts=12, r_hex=0.024, h_hex=0.035)
    # 6 Cast-iron radial stiffening gusset webs + engraved brass azimuth degree ring at y = 0.82 m!
    for k in range(6):
        a = k * TAU / 6.0
        mb.add_extruded_polygon("dark_iron", [(0.24, 0.38), (0.72, 0.38), (0.72, 0.44), (0.24, 0.70)], -0.028, +0.028, axis="x", rot=_rot_y(a))
    mb.add_annulus("brass_scale", 0.38, 0.50, 0.80, 0.85, n_seg=36)

    ped_idx = sb.add_visual("PintlePedestal", mb, parent=0)
    sb.add_collider("PedestalCollider-convcolonly", build_convex_cylinder_collider(0.98, 0.0, 1.25, 0.0, 0.0, n_seg=16), parent=ped_idx)

    # Pivot_TurretYaw [0.0, 0.85, 0.0] (Y yaw — rotating saddle, twin high-pressure copper air-flasks, shield & seat!)
    mb_yaw = MultiMatMeshBuilder("TurretYaw")
    mb_yaw.add_cylinder("dark_iron", 0.46, 0.42, 0.12, n_seg=28, center=(0.0, 0.06, 0.0))
    # Wide trunnion fork cheeks at x = +-0.58 rising to y_local = +0.62 (world y = 1.47 m) + outerflasks reaching X span 2.2 m!
    for sx in (-1.0, +1.0):
        mb_yaw.add_box("dark_iron", (0.12, 0.62, 0.38), center=(sx * 0.58, 0.38, -0.04))
        mb_yaw.add_annulus("bronze", 0.06, 0.12, -0.08, +0.08, n_seg=18, axis="x", offset=(sx * 0.58, 0.58, -0.04))
        # Wire-wound copper & brass high-pressure pneumatic air-flasks flanked at x = +-0.86 (overall X = 2.18 m!)
        mb_yaw.add_box("bronze", (0.28, 0.08, 0.28), center=(sx * 0.84, 0.24, +0.06))
        mb_yaw.add_cylinder("copper", 0.16, 0.16, 0.74, n_seg=20, center=(sx * 0.86, 0.52, +0.06))
        mb_yaw.add_sphere("copper", 0.16, center=(sx * 0.86, 0.89, +0.06), n_seg=18, n_rings=8, hemi_top=True)
        add_helix_coil(mb_yaw, "brass", 0.165, 0.010, 0.22, 0.82, turns=8.0, segs_per_turn=14, center=(sx * 0.86, 0.0, +0.06))
        mb_yaw.add_cylinder("brass_scale", 0.055, 0.055, 0.03, n_seg=16, axis="z", center=(sx * 0.86, 1.06, +0.10))
        mb_yaw.add_tube_between("copper", (sx * 0.86, 1.02, +0.06), (sx * 0.58, 0.62, -0.04), 0.022, n_seg=10)

    # Sloped salvaged Stalker white-enamel splinter shield at front (-Z) & gunner iron saddle seat at +Z (+0.88)!
    for sx_sh in (-0.82, +0.82):
        mb_yaw.add_box("white_enamel", (0.48, 0.74, 0.045), center=(sx_sh, 0.58, -0.34), rot=_rot_x(0.28) @ _rot_y(-0.18 if sx_sh < 0 else +0.18))
    mb_yaw.add_tube_between("dark_iron", (0.0, 0.08, +0.28), (0.0, 0.16, +0.92), 0.045, n_seg=10)
    mb_yaw.add_cylinder("timber", 0.18, 0.16, 0.06, n_seg=16, center=(0.0, 0.22, +0.92))
    yaw_idx = sb.add_pivot_with_geom("Pivot_TurretYaw", mb_yaw, parent=0, translation=(0.0, 0.85, 0.0))

    # Pivot_WinchDrum [0.0, 0.24, +0.44] under Pivot_TurretYaw (X spin — steel harpoon-tether retrieval winch!)
    mb_wd = MultiMatMeshBuilder("WinchDrum")
    mb_wd.add_cylinder("dark_iron", 0.14, 0.14, 0.54, n_seg=20, axis="x", center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_wd, "mirror_silver", 0.152, 0.014, -0.22, +0.22, turns=9.0, segs_per_turn=14, rot=_rot_z(-0.5 * math.pi))
    for sx_f in (-0.26, +0.26):
        mb_wd.add_annulus("bronze", 0.12, 0.22, sx_f - 0.02, sx_f + 0.02, n_seg=20, axis="x")
    add_toothed_gear(mb_wd, "brass", "dark_iron", 0.19, 0.024, 0.035, n_teeth=18, n_spokes=5, r_hub=0.05, axis="x", center=(+0.32, 0.0, 0.0), ratchet=True)
    mb_wd.add_tube_between("dark_iron", (+0.36, 0.0, 0.0), (+0.36, +0.22, 0.0), 0.018, n_seg=8)
    mb_wd.add_cylinder("timber", 0.022, 0.022, 0.16, n_seg=10, axis="x", center=(+0.44, +0.22, 0.0))
    sb.add_pivot_with_geom("Pivot_WinchDrum", mb_wd, parent=yaw_idx, translation=(0.0, 0.24, +0.44))

    # Pivot_CradlePitch [0.0, 0.58, -0.04] under Pivot_TurretYaw (X pitch — twin pneumatic cradle & optical ring sight!)
    mb_cr = MultiMatMeshBuilder("CradlePitch")
    mb_cr.add_cylinder("dark_iron", 0.055, 0.055, 1.24, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    mb_cr.add_box("bronze", (0.98, 0.12, 0.56), center=(0.0, -0.02, +0.06))
    # Rear twin spade-grips, pneumatic firing triggers & top brass spider ring-sight reaching y = 2.08 m!
    for sx_g in (-0.22, +0.22):
        mb_cr.add_tube_between("dark_iron", (sx_g, 0.02, +0.34), (sx_g, 0.18, +0.62), 0.020, n_seg=10)
        mb_cr.add_cylinder("timber", 0.022, 0.022, 0.18, n_seg=10, center=(sx_g, 0.18, +0.62))
    mb_cr.add_cylinder("brass", 0.020, 0.016, 0.34, n_seg=10, center=(0.0, 0.24, +0.04))
    add_spoked_wheel(mb_cr, "brass", "brass", 0.13, 0.11, 0.02, 0.016, n_spokes=4, n_seg=20, axis="z", center=(0.0, 0.48, +0.04))
    cr_q = _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(10.0))  # elevated 10 deg toward -Z!
    cr_idx = sb.add_pivot_with_geom("Pivot_CradlePitch", mb_cr, parent=yaw_idx, translation=(0.0, 0.58, -0.04), rotation_quat=cr_q)

    # Pivot_Recoil_L & Pivot_Recoil_R [+-0.34, +0.09, 0.0] under Pivot_CradlePitch (Z recoil + Muzzle_L / Muzzle_R!)
    for side_nm, sx_b, muz_nm in [("Pivot_Recoil_L", -0.34, "Muzzle_L"), ("Pivot_Recoil_R", +0.34, "Muzzle_R")]:
        mb_rc = MultiMatMeshBuilder(side_nm.replace("Pivot_", ""))
        # Salvaged white-enamel st_harpooner pneumatic barrel shroud + cyan Stalker conduit rib + brass hydro-recoil cylinder!
        mb_rc.add_box("white_enamel", (0.18, 0.20, 0.92), center=(0.0, 0.02, -0.18))
        mb_rc.add_cylinder("white_enamel", 0.072, 0.062, 1.56, n_seg=18, axis="z", center=(0.0, 0.03, -0.44))
        mb_rc.add_cylinder("brass", 0.042, 0.042, 0.96, n_seg=14, axis="z", center=(0.0, -0.08, -0.22))
        mb_rc.add_box("glow_cyan", (0.028, 0.024, 0.78), center=(0.082 * (-1 if sx_b < 0 else 1), 0.05, -0.22))
        mb_rc.add_annulus("bronze", 0.058, 0.088, -1.24, -1.14, n_seg=18, axis="z", offset=(0.0, 0.03, 0.0))
        # Loaded 4-barb steel Stalker harpoon protruding to z = -1.48 m!
        mb_rc.add_cylinder("mirror_silver", 0.022, 0.022, 0.32, n_seg=12, axis="z", center=(0.0, 0.03, -1.32))
        mb_rc.add_cylinder("mirror_silver", 0.056, 0.004, 0.18, n_seg=8, smooth=False, axis="z", center=(0.0, 0.03, -1.46))
        rc_idx = sb.add_pivot_with_geom(side_nm, mb_rc, parent=cr_idx, translation=(sx_b, +0.09, 0.0))
        sb.add_empty(muz_nm, parent=rc_idx, translation=(0.0, 0.03, -1.55))

    return sb.export_glb(DATA_DIR / "stalker_range" / "stalker_pneumatic_gategun_turret.glb", atlases)


def build_20_siphon_arete_rim_windlass(atlases: Tuple[bytes, ...]) -> Dict[str, object]:
    """
    20. godot/data/stalker_range/siphon_arete_rim_windlass.glb (5.2 x 3.0 x 4.2 m)
        Siphon Pits basalt-anchored cliff crane + 1.6 m copper machine-wax rendering kettle.
    """
    sb = StationSceneBuilder("SiphonAreteRimWindlassRoot", "SiphonAreteRimWindlass")
    mb = MultiMatMeshBuilder("BasaltAnchorAndKettle")

    # Cliff-rim iron-chained basalt anchor platform on -X..center (x = -2.55 .. +1.05, z = -1.48 .. +1.48)
    add_masonry_plinth(mb, "basalt", "sinter_granite", 3.60, 2.96, 0.36, y0=0.0, cx=-0.75, cz=0.0)
    # Arete cliff-edge iron safety-chain bollards along +X brink (x = +0.92, z = -1.32, +1.32)
    for sz_b in (-1.32, +1.32):
        mb.add_cylinder("dark_iron", 0.065, 0.055, 0.96, n_seg=12, center=(+0.92, 0.84, sz_b))
        mb.add_torus("bronze", 0.07, 0.016, n_maj=12, n_min=6, axis="x", offset=(+0.92, 1.28, sz_b))
        add_chain_span(mb, "dark_iron", (+0.92, 1.18, sz_b), (-0.15, 0.86, sz_b), link_pitch=0.09, r_maj=0.034, r_min=0.010)

    # Left (-X = -1.52, z = +0.18): Ø 1.60 m Riveted-Copper Siphon Machine-Wax Rendering Kettle over Basalt Hearth!
    ket_stove = [(0.84, 0.36), (0.84, 0.88), (0.78, 1.02), (0.62, 1.02)]
    mb.add_lathe("basalt", ket_stove, n_seg=28, offset=(-1.52, 0.0, +0.18))
    mb.add_box("glow_ember", (0.36, 0.18, 0.14), center=(-1.52, 0.56, +0.98))
    # Ø 1.60 m (R = 0.80 m) Riveted-Copper Rendering Kettle brimming w/ golden-amber Siphon machine-wax!
    ket_prof = [(0.66, 0.96), (0.80, 1.18), (0.80, 1.54), (0.85, 1.60), (0.75, 1.60), (0.74, 1.25)]
    mb.add_lathe("copper", ket_prof, n_seg=32, offset=(-1.52, 0.0, +0.18))
    add_rivet_ring(mb, "copper", 0.805, 1.34, n_rivets=24, r_dome=0.016, offset=(-1.52, 0.0, +0.18))
    mb.add_cylinder("wax_amber", 0.745, 0.745, 0.05, n_seg=28, center=(-1.52, 1.48, +0.18))
    # Wooden stirring paddle + cooling rack of stamped 4 kg amber machine-wax ingots at (-1.55, 0.36..0.68, -0.98)
    mb.add_tube_between("timber", (-1.35, 1.45, +0.18), (-0.92, 2.18, +0.48), 0.028, n_seg=10)
    mb.add_box("timber", (0.92, 0.28, 0.44), center=(-1.52, 0.50, -1.02))
    for wi in range(4):
        mb.add_box("wax_amber", (0.18, 0.09, 0.28), center=(-1.84 + wi * 0.21, 0.685, -1.02))

    # Heavy Crane Pintle Pedestal & Twin Basalt/Iron Stiffener Legs supporting top gudgeon at (+0.18, 4.16, 0.0)
    mb.add_cylinder("dark_iron", 0.28, 0.22, 0.32, n_seg=20, center=(+0.18, 0.52, 0.0))
    for sz_s in (-1.24, +1.24):
        mb.add_box("basalt", (0.44, 0.42, 0.44), center=(-0.82, 0.56, sz_s))
        mb.add_tube_between("dark_iron", (-0.82, 0.68, sz_s), (+0.18, 4.08, 0.0), 0.068, n_seg=12)
    mb.add_annulus("bronze", 0.11, 0.19, 4.02, 4.18, n_seg=18, offset=(+0.18, 0.0, 0.0))

    anc_idx = sb.add_visual("BasaltAnchorAndKettle", mb, parent=0)
    sb.add_collider("AnchorCollider-convcolonly", build_convex_box_collider((3.56, 1.65, 2.92), (-0.75, 0.825, 0.0)), parent=anc_idx)

    # Pivot_SlewingJib [+0.18, 0.66, 0.0] (Y slew — cliff crane mast & overhanging boom reaching x = +2.60 m -> total X = 5.15 m!)
    mb_jib = MultiMatMeshBuilder("SlewingJib")
    mb_jib.add_cylinder("timber", 0.125, 0.110, 3.44, n_seg=16, center=(0.0, 1.72, 0.0))
    for ym in (0.45, 1.75, 3.05):
        mb_jib.add_annulus("dark_iron", 0.112, 0.148, ym - 0.04, ym + 0.04, n_seg=16)
    # Overhanging cliff jib boom projecting +2.38 m along +X (world x = +2.56 m, y = 3.92 m)
    jib_end = np.array([+2.36, 3.24, 0.0], dtype=np.float32)
    mb_jib.add_tube_between("timber", (0.0, 2.92, 0.0), jib_end, 0.095, 0.078, n_seg=14)
    mb_jib.add_tube_between("timber", (0.0, 1.38, 0.0), (+1.48, 3.10, 0.0), 0.082, n_seg=12)
    for sz_t in (-0.12, +0.12):
        mb_jib.add_tube_between("dark_iron", (0.0, 3.40, sz_t), (+2.28, 3.24, 0.0), 0.018, n_seg=8)
    add_spoked_wheel(mb_jib, "bronze", "dark_iron", 0.22, 0.16, 0.06, 0.05, n_spokes=6, n_seg=20, axis="z", center=(+2.32, 3.16, 0.0))
    # Drum cheek brackets on mast at y_local = 0.72 m + cable rising from drum to jib tip sheave
    for sz_d in (-0.36, +0.36):
        mb_jib.add_box("dark_iron", (0.52, 0.24, 0.08), center=(+0.26, 0.72, sz_d))
    mb_jib.add_tube_between("bamboo_rope", (+0.34, 0.92, 0.0), (+2.24, 3.28, 0.0), 0.016, n_seg=8)
    jib_idx = sb.add_pivot_with_geom("Pivot_SlewingJib", mb_jib, parent=0, translation=(+0.18, 0.66, 0.0))

    # Pivot_MainDrum [+0.32, 0.72, 0.0] under Pivot_SlewingJib (Z spin — 420 m capacity cliff windlass drum!)
    mb_md = MultiMatMeshBuilder("MainDrum")
    mb_md.add_cylinder("dark_iron", 0.20, 0.20, 0.64, n_seg=22, axis="z", center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_md, "bamboo_rope", 0.215, 0.018, -0.28, +0.28, turns=10.0, segs_per_turn=14, rot=_rot_x(0.5 * math.pi))
    for sz_f in (-0.30, +0.30):
        mb_md.add_annulus("bronze", 0.16, 0.30, sz_f - 0.025, sz_f + 0.025, n_seg=22, axis="z")
    add_toothed_gear(mb_md, "dark_iron", "bronze", 0.34, 0.038, 0.05, n_teeth=20, n_spokes=6, r_hub=0.09, axis="z", center=(0.0, 0.0, +0.44))
    for sz_c, sgn in [(+0.52, 1.0), (-0.46, -1.0)]:
        mb_md.add_tube_between("dark_iron", (0.0, 0.0, sz_c), (0.0, sgn * 0.32, sz_c), 0.022, n_seg=10)
        mb_md.add_cylinder("timber", 0.026, 0.026, 0.24, n_seg=12, axis="z", center=(0.0, sgn * 0.32, sz_c + sgn * 0.12))
    sb.add_pivot_with_geom("Pivot_MainDrum", mb_md, parent=jib_idx, translation=(+0.32, 0.72, 0.0))

    # Pivot_RoperBosunChair [+2.32, 1.72, 0.0] under Pivot_SlewingJib (Y descent — wax-roper bosun's plank chair!)
    mb_bc = MultiMatMeshBuilder("RoperBosunChair")
    mb_bc.add_cylinder("bamboo_rope", 0.016, 0.016, 1.36, n_seg=10, center=(0.0, +0.76, 0.0))
    mb_bc.add_torus("bronze", 0.075, 0.018, n_maj=14, n_min=6, axis="z", offset=(0.0, +0.12, 0.0))
    # 4 rope bridles down to heavy seasoned oak bosun's plank seat + leather back-strap + wax basket & amber lantern!
    mb_bc.add_box("timber", (0.42, 0.06, 0.74), center=(0.0, -0.58, 0.0))
    for sz_r in (-0.31, +0.31):
        for sx_r in (-0.15, +0.15):
            mb_bc.add_tube_between("bamboo_rope", (sx_r, -0.56, sz_r), (0.0, +0.08, 0.0), 0.012, n_seg=8)
    mb_bc.add_torus("timber", 0.32, 0.024, n_maj=16, n_min=6, arc0=-0.5 * math.pi, arc1=0.5 * math.pi, offset=(0.0, -0.28, 0.0))
    # Hanging wax-harvester basket & glowing amber fog-lantern beneath seat
    add_coopered_cask(mb_bc, "bamboo_rope", "bronze", 0.15, 0.18, 0.28, center=(0.0, -0.82, +0.20), n_seg=14, open_top=True)
    mb_bc.add_sphere("wax_amber", 0.12, center=(0.0, -0.70, +0.20), n_seg=10, n_rings=6, scale_xyz=(1.0, 0.5, 1.0))
    mb_bc.add_cylinder("glow_ember", 0.055, 0.045, 0.14, n_seg=12, center=(0.0, -0.78, -0.22))
    sb.add_pivot_with_geom("Pivot_RoperBosunChair", mb_bc, parent=jib_idx, translation=(+2.32, 1.72, 0.0))

    return sb.export_glb(DATA_DIR / "stalker_range" / "siphon_arete_rim_windlass.glb", atlases)


# ==============================================================================
# 9. MASTER BUILD RUNNER & SUMMARY MANIFEST
# ==============================================================================

ALL_BUILDERS = [
    build_01_jj_companion_bell_escapement_rig,
    build_02_jj_kauntavan_block_press_rig,
    build_03_jj_kulam_shaduf_screw_rig,
    build_04_jj_updraft_clinker_kiln_rig,
    build_05_ard_swan_neck_pot_still_rig,
    build_06_ard_bronze_bell_gun_casting_pit,
    build_07_ard_cooperage_charring_cresset_rig,
    build_08_ard_saltpeter_bronze_stamp_mill,
    build_09_ard_tolbooth_muster_bell_rig,
    build_10_ard_vaktberg_screamer_cresset_rig,
    build_11_dil_aidol_quiet_copy_lathe,
    build_12_dil_kotgeta_tin_stamp_mill,
    build_13_iziz_palace_signal_heliograph_rig,
    build_14_catch_bab_al_hawa_shaft_winch,
    build_15_gills_pipe_corer_gashouse_rig,
    build_16_twins_sinter_weighbridge_rig,
    build_17_twins_red_cistern_portcullis_rig,
    build_18_dasri_saqiya_salt_rake_rig,
    build_19_stalker_pneumatic_gategun_turret,
    build_20_siphon_arete_rim_windlass,
]


def main() -> None:
    print("=== Building All 20 Tier-2 Hero Animated Station Rigs (.glb) ===")
    atlases = synthesize_shared_atlases()
    results: List[Dict[str, object]] = []
    for idx, fn in enumerate(ALL_BUILDERS, start=1):
        info = fn(atlases)
        results.append(info)
        w, d, h = info["size_xyz"]  # type: ignore[misc]
        print(
            f"[{idx:02d}/20] {info['file']:<58s} | "
            f"{int(info['tris']):>6,d} tris | {float(info['mib']):5.3f} MiB | "
            f"AABB {w:4.2f}x{d:4.2f}x{h:4.2f} m (y0={float(info['y_min']):+.3f}) | "
            f"Pivots={len(info['pivots'])}"  # type: ignore[arg-type]
        )

    assert len(results) == 20
    violations: List[str] = []
    for r in results:
        fnm = str(r["file"])
        tr = int(r["tris"])  # type: ignore[arg-type]
        mb_sz = float(r["mib"])  # type: ignore[arg-type]
        y0 = float(r["y_min"])  # type: ignore[arg-type]
        if abs(y0) > 0.015:
            violations.append(f"{fnm}: y_min={y0:+.4f} != 0.000")
        if not (6000 <= tr <= 22000):
            violations.append(f"{fnm}: tris={tr} outside [6000, 22000]")
        if mb_sz > 1.80:
            violations.append(f"{fnm}: mib={mb_sz:.3f} > 1.80")
    if violations:
        for v in violations:
            print(f"[BUDGET_CHECK] {v}")
        raise AssertionError(f"{len(violations)} budget check(s) failed!")
    print(f"\n[OK] Successfully generated & verified all {len(results)} Hero Station .glb rigs!")


if __name__ == "__main__":
    main()
