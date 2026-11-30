#!/usr/bin/env python3
"""
godot/tools/build_rift_labyrinth_trailside_kits.py
Tier 4 — Open-World Trailside Setpieces for Rift Lizardmen, Dalab, Fellgangs & Kimr.

Generates two multi-root binary glTF 2.0 (.glb) packs:
  1. godot/data/rift/rift_dalab_trailside_kit.glb (6 roots):
     - Liz_TurnedRetroactiveStelae      (2.20 x 1.50 x 2.65 m)
     - Liz_CoilWayhaltAndHaulSledge     (3.40 x 2.60 x 2.30 m)
     - Liz_LeySlotShrineMonolith        (1.80 x 3.20 x 3.40 m)
     - Dalab_FieldPromptSteleAndGodPost (2.10 x 1.40 x 2.95 m)
     - Dalab_RoadsideTollTrilithon      (3.80 x 1.90 x 3.60 m)
     - Dalab_ReformationMilestoneCairn  (1.50 x 1.50 x 2.40 m)
  2. godot/data/labyrinth/fellgang_kimr_trailside_kit.glb (6 roots):
     - Fell_LanternLobeliaAndPeaceCairn (1.90 x 1.60 x 2.65 m)
     - Fell_HighwayChokePicketBarricade (4.20 x 1.85 x 2.45 m)
     - Fell_KradzHiddenShaftWaymark     (2.10 x 1.90 x 1.75 m)
     - Kimr_CausewayHawrogSkullPole     (1.60 x 1.40 x 4.20 m — strict zero metal, skull at 3.60 m >> 1.50 m)
     - Kimr_CorridorTapuatRockArtPlinth (2.80 x 1.30 x 2.50 m — strict zero metal, 7-ring tapu'at + Awrog)
     - Kimr_TwoSnoutTabooWarningCairn   (1.85 x 1.65 x 2.15 m — strict zero metal, Twsnawd taboo + Melyn cache)

Conventions:
  - 1.0 unit = 1.00 m, +Y up, y_min = 0.000 m
  - 2048x2048 -> 1024x1024 supersampled PBR atlases (albedo, ORM, OpenGL normal)
  - Canonical procedural scripts/glyphs only, zero Label3D
  - Stationary `-convcolonly` convex colliders on every root assembly
  - <= 3.50 MiB per .glb
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _trailside_pbr import (
    MultiMatMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    periodic_fbm,
    rot_x as _rot_x,
    rot_y as _rot_y,
    rot_z as _rot_z,
)

REPO_ROOT = Path(__file__).resolve().parents[2]
RIFT_GLB_PATH = REPO_ROOT / "godot" / "data" / "rift" / "rift_dalab_trailside_kit.glb"
LAB_GLB_PATH = REPO_ROOT / "godot" / "data" / "labyrinth" / "fellgang_kimr_trailside_kit.glb"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. PROCEDURAL CANONICAL GLYPH, EPIGRAPHY & ROCK-ART PAINTERS
# ==============================================================================

def _draw_leiwen_band(draw: ImageDraw.ImageDraw, x0: int, y0: int, x1: int, y1: int, lie_idx: int = 2, col: int = 235) -> None:
    """Squared-spiral Shang leiwen meander with exactly ONE deliberate Lie fracture."""
    h = y1 - y0
    step = max(24, h - 8)
    n = max(3, (x1 - x0) // step)
    pad = ((x1 - x0) - n * step) // 2
    for i in range(n):
        cx = x0 + pad + i * step + step // 2
        cy = (y0 + y1) // 2
        r = step // 2 - 4
        if i == lie_idx:
            # Deliberate Lie fracture: broken asymmetric turn
            draw.line([(cx - r, cy - r), (cx + r, cy - r), (cx + r, cy + r // 2)], fill=col, width=4)
            draw.line([(cx + r // 2, cy + r), (cx - r, cy + r), (cx - r, cy - r // 3)], fill=col, width=4)
            draw.line([(cx - r // 2, cy), (cx + r // 3, cy - r // 3)], fill=col, width=4)
        else:
            pts = [
                (cx - r, cy + r), (cx - r, cy - r), (cx + r, cy - r),
                (cx + r, cy + r), (cx - r // 2, cy + r), (cx - r // 2, cy - r // 2),
                (cx + r // 2, cy - r // 2), (cx + r // 2, cy + r // 4), (cx, cy + r // 4),
            ]
            draw.line(pts, fill=col, width=4)


def _draw_lizard_base_glyph(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float, kind: int, col: int = 245) -> None:
    """Five canonical Lizardmen rectilinear Coil glyphs (DESIGN.md)."""
    w = max(3, int(r * 0.13))
    k = kind % 5
    if k == 0:  # The Coil (squared spiral)
        pts = [
            (cx - r, cy - r), (cx + r, cy - r), (cx + r, cy + r),
            (cx - r, cy + r), (cx - r, cy - 0.55 * r), (cx + 0.55 * r, cy - 0.55 * r),
            (cx + 0.55 * r, cy + 0.55 * r), (cx - 0.35 * r, cy + 0.55 * r), (cx - 0.35 * r, cy), (cx, cy),
        ]
        draw.line(pts, fill=col, width=w)
    elif k == 1:  # Caste Nested Triangle
        for s in (1.0, 0.62, 0.30):
            pts = [(cx, cy - r * s), (cx + 0.88 * r * s, cy + 0.82 * r * s), (cx - 0.88 * r * s, cy + 0.82 * r * s), (cx, cy - r * s)]
            draw.line(pts, fill=col, width=w)
    elif k == 2:  # Twin-Horned Watcher Eye
        draw.rectangle([cx - 0.85 * r, cy - 0.45 * r, cx + 0.85 * r, cy + 0.55 * r], outline=col, width=w)
        draw.ellipse([cx - 0.32 * r, cy - 0.25 * r, cx + 0.32 * r, cy + 0.35 * r], outline=col, width=w)
        draw.line([(cx - 0.7 * r, cy - 0.45 * r), (cx - 0.95 * r, cy - 0.95 * r), (cx - 0.4 * r, cy - 0.85 * r)], fill=col, width=w)
        draw.line([(cx + 0.7 * r, cy - 0.45 * r), (cx + 0.95 * r, cy - 0.95 * r), (cx + 0.4 * r, cy - 0.85 * r)], fill=col, width=w)
    elif k == 3:  # Ley Sightline Slot
        draw.line([(cx - 0.85 * r, cy + 0.9 * r), (cx - 0.25 * r, cy - 0.9 * r)], fill=col, width=w)
        draw.line([(cx + 0.85 * r, cy + 0.9 * r), (cx + 0.25 * r, cy - 0.9 * r)], fill=col, width=w)
        draw.line([(cx, cy - 0.95 * r), (cx, cy + 0.95 * r)], fill=col, width=w)
        draw.rectangle([cx - 0.9 * r, cy + 0.72 * r, cx + 0.9 * r, cy + 0.92 * r], outline=col, width=w)
    else:  # Allotment Stepped Cross
        for s in (0.92, 0.48):
            draw.rectangle([cx - s * r, cy - 0.32 * r, cx + s * r, cy + 0.32 * r], outline=col, width=w)
            draw.rectangle([cx - 0.32 * r, cy - s * r, cx + 0.32 * r, cy + s * r], outline=col, width=w)


def _draw_dalab_rayed_eye(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float, col: Any, pupil_col: Any) -> None:
    """Tiwanaku Rayed One-Eyed Avatar of Dalab."""
    for i in range(12):
        a = i * TAU / 12.0
        r0 = r * 0.62
        r1 = r * (1.02 if i % 2 == 0 else 0.84)
        draw.line([(cx + math.cos(a) * r0, cy + math.sin(a) * r0), (cx + math.cos(a) * r1, cy + math.sin(a) * r1)], fill=col, width=5)
        if i % 3 == 0:
            ex, ey = cx + math.cos(a) * (r1 + 8), cy + math.sin(a) * (r1 + 8)
            draw.rectangle([ex - 5, ey - 5, ex + 5, ey + 5], outline=col, width=3)
    # Stepped Tiwanaku lozenge eye
    pts = [(cx - 0.68 * r, cy), (cx - 0.28 * r, cy - 0.42 * r), (cx + 0.28 * r, cy - 0.42 * r),
           (cx + 0.68 * r, cy), (cx + 0.28 * r, cy + 0.42 * r), (cx - 0.28 * r, cy + 0.42 * r)]
    draw.polygon(pts, outline=col, fill=pupil_col)
    draw.ellipse([cx - 0.22 * r, cy - 0.22 * r, cx + 0.22 * r, cy + 0.22 * r], outline=col, width=5)
    draw.ellipse([cx - 0.08 * r, cy - 0.08 * r, cx + 0.08 * r, cy + 0.08 * r], fill=col)


def _draw_dalab_sacred_glyph_row(
    draw: ImageDraw.ImageDraw, glyphs: List[int], x0: float, y0: float, total_w: float, h: float, col: Any, stroke: int = 5,
    with_cursor: bool = False,
) -> None:
    """Canonical High-Tongue / Ancient / Dalab sacred terminal geometric glyphs (lore/tongues-of-krator.html — 0 English!)."""
    n = max(1, len(glyphs) + (1 if with_cursor else 0))
    pitch = total_w / n
    gw = pitch * 0.72
    L = lambda p0, p1: draw.line([p0, p1], fill=col, width=stroke)
    for i, gk in enumerate(glyphs):
        gx = x0 + i * pitch + 0.14 * pitch
        gy = y0
        xm, ym = gx + 0.5 * gw, gy + 0.5 * h
        k = gk % 7
        if k == 0:  # Lozenge Eye-Prompt
            draw.polygon([(gx, ym), (xm, gy), (gx + gw, ym), (xm, gy + h)], outline=col, width=stroke)
            draw.rectangle([xm - stroke, ym - stroke, xm + stroke, ym + stroke], fill=col)
        elif k == 1:  # Lineage Trident-Tree
            L((xm, gy), (xm, gy + h)); L((gx, gy + 0.35 * h), (xm, gy + 0.65 * h)); L((gx + gw, gy + 0.35 * h), (xm, gy + 0.65 * h)); L((gx + 0.15 * gw, gy), (gx + 0.85 * gw, gy))
        elif k == 2:  # Tenth-Part Stepped Gate
            L((gx, gy + h), (gx, gy)); L((gx, gy), (gx + gw, gy)); L((gx + gw, gy), (gx + gw, gy + h)); L((gx + 0.25 * gw, ym), (gx + 0.75 * gw, ym))
        elif k == 3:  # Sacred Chevron Prompt >
            L((gx + 0.1 * gw, gy + 0.15 * h), (gx + 0.85 * gw, ym)); L((gx + 0.85 * gw, ym), (gx + 0.1 * gw, gy + 0.85 * h))
        elif k == 4:  # Sun-Cross Tithe Seal
            draw.rectangle([gx, gy + 0.1 * h, gx + gw, gy + 0.9 * h], outline=col, width=stroke)
            L((gx, ym), (gx + gw, ym)); L((xm, gy + 0.1 * h), (xm, gy + 0.9 * h))
        elif k == 5:  # Dual-Bar Tally
            L((gx + 0.22 * gw, gy), (gx + 0.22 * gw, gy + h)); L((gx + 0.78 * gw, gy), (gx + 0.78 * gw, gy + h)); L((gx, gy + 0.25 * h), (gx + gw, gy + 0.25 * h))
        else:  # Stepped Pyramid Glyph
            L((gx, gy + h), (gx + gw, gy + h)); L((gx + 0.18 * gw, gy + 0.58 * h), (gx + 0.82 * gw, gy + 0.58 * h)); L((gx + 0.35 * gw, gy + 0.18 * h), (gx + 0.65 * gw, gy + 0.18 * h)); L((xm, gy + 0.18 * h), (xm, gy + h))
    if with_cursor:
        cx_cur = x0 + len(glyphs) * pitch + 0.18 * pitch
        draw.rectangle([cx_cur, y0 + 0.08 * h, cx_cur + gw * 0.68, y0 + 0.92 * h], fill=col)


def _draw_tungang_rune_row(
    draw: ImageDraw.ImageDraw, runes: List[int], x0: float, y0: float, total_w: float, h: float, col: Any, stroke: int = 8,
) -> None:
    """Canonical Tungang / Fellgang angular stencil runes & slash tallies (lore/tongues-of-krator.html — 0 English!)."""
    n = max(1, len(runes))
    pitch = total_w / n
    gw = pitch * 0.70
    L = lambda p0, p1: draw.line([p0, p1], fill=col, width=stroke)
    for i, rk in enumerate(runes):
        rx = x0 + i * pitch + 0.15 * pitch
        ry = y0
        xm, ym = rx + 0.5 * gw, ry + 0.5 * h
        k = rk % 6
        if k == 0:
            L((rx, ry + h), (rx, ry)); L((rx, ry), (rx + gw, ry + 0.42 * h)); L((rx + gw, ry + 0.42 * h), (rx, ry + 0.68 * h))
        elif k == 1:
            L((rx, ry), (rx + gw, ry + h)); L((rx + gw, ry), (rx, ry + h)); L((xm, ry), (xm, ry + h))
        elif k == 2:
            L((xm, ry), (xm, ry + h)); L((rx, ry + 0.32 * h), (rx + gw, ry + 0.10 * h)); L((rx, ry + 0.74 * h), (rx + gw, ry + 0.52 * h))
        elif k == 3:
            draw.polygon([(rx, ym), (xm, ry), (rx + gw, ym), (xm, ry + h)], outline=col, width=stroke)
        elif k == 4:
            L((rx, ry), (rx + gw, ry)); L((rx + gw, ry), (rx + 0.25 * gw, ry + h)); L((rx, ym), (rx + 0.85 * gw, ym))
        else:
            L((rx, ry + h), (xm, ry)); L((xm, ry), (rx + gw, ry + h)); L((rx + 0.2 * gw, ry + 0.65 * h), (rx + 0.8 * gw, ry + 0.65 * h))


def _draw_kimr_tapuat(draw: ImageDraw.ImageDraw, cx: float, cy: float, r_max: float, col_kaolin: Any, col_ochre: Any, col_char: Any) -> None:
    """Canonical Kimr 7-ring square-radial tapu'at labyrinth + lyre-horned Awrog head (NO Celtic spirals!)."""
    w = max(5, int(r_max * 0.032))
    # 7 concentric rectilinear labyrinth rings with alternating gated quadrants
    for ring_i in range(1, 8):
        rr = r_max * (0.28 + 0.72 * (ring_i / 7.0))
        col = col_kaolin if ring_i % 2 == 1 else col_ochre
        gate_side = ring_i % 4
        corners = [(cx - rr, cy - rr), (cx + rr, cy - rr), (cx + rr, cy + rr), (cx - rr, cy + rr)]
        for s in range(4):
            p0 = corners[s]
            p1 = corners[(s + 1) % 4]
            if s == gate_side:
                # Gate gap + radial cross-wall tying into inner ring
                gm0 = (p0[0] + 0.36 * (p1[0] - p0[0]), p0[1] + 0.36 * (p1[1] - p0[1]))
                gm1 = (p0[0] + 0.64 * (p1[0] - p0[0]), p0[1] + 0.64 * (p1[1] - p0[1]))
                draw.line([p0, gm0], fill=col, width=w)
                draw.line([gm1, p1], fill=col, width=w)
                if ring_i > 1:
                    r_prev = r_max * (0.28 + 0.72 * ((ring_i - 1) / 7.0))
                    ang_mid = (gm0[0] - cx, gm0[1] - cy)
                    scale = r_prev / max(rr, 1.0)
                    draw.line([gm0, (cx + ang_mid[0] * scale, cy + ang_mid[1] * scale)], fill=col_char, width=max(3, w - 1))
            else:
                draw.line([p0, p1], fill=col, width=w)

    # Central lyre-horned Awrog (giant Aurochs) head emblem
    rc = r_max * 0.20
    draw.polygon([(cx - 0.65 * rc, cy - 0.25 * rc), (cx + 0.65 * rc, cy - 0.25 * rc), (cx + 0.35 * rc, cy + 0.75 * rc), (cx - 0.35 * rc, cy + 0.75 * rc)], fill=col_kaolin, outline=col_char)
    # Sweeping lyre horns
    for sgn in (-1.0, 1.0):
        pts = [
            (cx + sgn * 0.45 * rc, cy - 0.25 * rc),
            (cx + sgn * 1.15 * rc, cy - 0.55 * rc),
            (cx + sgn * 1.25 * rc, cy - 1.15 * rc),
            (cx + sgn * 0.78 * rc, cy - 1.42 * rc),
        ]
        draw.line(pts, fill=col_ochre, width=w + 2)


def _draw_ochre_handprint(draw: ImageDraw.ImageDraw, cx: float, cy: float, sz: float, col: Any, tilt: float = 0.0) -> None:
    """Kimr red-ochre / kaolin human handprint."""
    c, s = math.cos(tilt), math.sin(tilt)
    def T(dx: float, dy: float) -> Tuple[float, float]:
        return (cx + dx * c - dy * s, cy + dx * s + dy * c)
    palm = [T(-0.34 * sz, -0.15 * sz), T(0.34 * sz, -0.15 * sz), T(0.28 * sz, 0.38 * sz), T(-0.28 * sz, 0.38 * sz)]
    draw.polygon(palm, fill=col)
    fingers = [(-0.48, 0.05, -0.75, -0.35), (-0.26, -0.15, -0.36, -0.78), (-0.06, -0.18, -0.08, -0.88), (0.14, -0.16, 0.18, -0.82), (0.30, -0.10, 0.44, -0.64)]
    for x0, y0, x1, y1 in fingers:
        draw.line([T(x0 * sz, y0 * sz), T(x1 * sz, y1 * sz)], fill=col, width=max(4, int(sz * 0.13)))


# ==============================================================================
# 2. 100%-PBR PER-MATERIAL DEFINITIONS (REAL HYDRATED LIBRARY MAPS, ZERO ENGLISH)
# ==============================================================================

def _paint_liz_stele_glyphs(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    lz_img = Image.new("L", (S, S), 0)
    ldraw = ImageDraw.Draw(lz_img)
    ldraw.rectangle([18, 18, S - 18, S - 18], outline=220, width=7)
    _draw_leiwen_band(ldraw, 34, 30, S - 34, 128, lie_idx=2, col=242)
    _draw_leiwen_band(ldraw, 34, S - 128, S - 34, S - 30, lie_idx=4, col=242)
    for row_i, gy in enumerate((0.36 * S, 0.64 * S)):
        for gi in range(3):
            gx = 148.0 + gi * ((S - 296.0) / 2.0)
            _draw_lizard_base_glyph(ldraw, gx, gy, 74.0, row_i * 2 + gi, col=250)
    etch = np.asarray(lz_img.filter(ImageFilter.GaussianBlur(radius=0.6)), np.float32) / 255.0
    verd_inlay = np.array([0.42, 0.68, 0.52], np.float32)
    alb[:] = alb * (1.0 - 0.85 * etch[..., None]) + verd_inlay * (0.85 * etch[..., None])
    rgh[:] = 0.32 * etch + rgh * (1.0 - etch)
    met[:] = 0.04 + 0.64 * etch
    ao[:] = np.clip(ao - 0.32 * etch, 0.45, 1.0)
    h[:] -= 0.55 * etch


def _paint_dalab_prompt_stele(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    fbm_f = periodic_fbm(S, [8, 16, 32], [0.45, 0.35, 0.20], seed=733)
    dp_col = Image.new("RGB", (S, S), (166, 70, 44))
    ddraw = ImageDraw.Draw(dp_col)
    ddraw.rectangle([18, 16, S - 18, S - 16], outline=(238, 226, 200), width=9)
    ddraw.rectangle([38, 36, S - 38, S - 36], outline=(46, 152, 142), width=6)
    _draw_dalab_rayed_eye(ddraw, S * 0.5, S * 0.25, S * 0.145, col=(244, 232, 204), pupil_col=(42, 142, 134))
    # Dark sacred terminal slate field with 3 canonical High-Tongue geometric glyph rows (0 English!)
    ddraw.rectangle([58, int(S * 0.45), S - 58, S - 58], fill=(28, 32, 36), outline=(216, 168, 56), width=5)
    _draw_dalab_sacred_glyph_row(ddraw, [0, 4, 1, 2, 5, 6, 0, 2], 78, S * 0.49, S - 156, S * 0.09, (116, 240, 224), stroke=6)
    _draw_dalab_sacred_glyph_row(ddraw, [1, 5, 4, 6, 2, 1, 5], 78, S * 0.63, S - 156, S * 0.09, (242, 234, 214), stroke=6)
    _draw_dalab_sacred_glyph_row(ddraw, [3, 2, 5, 4, 0, 6], 78, S * 0.77, S - 156, S * 0.09, (116, 240, 224), stroke=6, with_cursor=True)
    dp_arr = np.asarray(dp_col, np.float32) / 255.0
    alb[:] = np.clip(dp_arr * (0.88 + 0.22 * alb.mean(axis=-1, keepdims=True)) * (0.94 + 0.10 * fbm_f[..., None]), 0.0, 1.0)
    rgh[:] = np.clip(0.36 + 0.22 * rgh, 0.20, 0.75)
    met[:] = 0.04
    h[:] += 0.28 * dp_arr.mean(axis=-1)


def _paint_dalab_terracotta(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S
    fret = ((np.floor(xx * 12.0) + np.floor(yy * 12.0)) % 2 == 0).astype(np.float32) * 0.10
    alb[:] = np.clip(alb + np.stack([fret, 0.3 * fret, 0.2 * fret], axis=-1), 0.0, 1.0)
    h[:] += 0.30 * fret


def _paint_dalab_turquoise(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    tq_img = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    tdraw = ImageDraw.Draw(tq_img)
    tdraw.rectangle([14, 14, S - 14, S - 14], outline=(218, 170, 58), width=8)
    for ky in (0.30 * S, 0.70 * S):
        for kx in (0.30 * S, 0.70 * S):
            _draw_dalab_rayed_eye(tdraw, kx, ky, S * 0.16, col=(238, 222, 184), pupil_col=(22, 86, 82))
    tq_arr = np.asarray(tq_img, np.float32) / 255.0
    alb[:] = tq_arr
    rgh[:] = np.clip(rgh * 0.75, 0.16, 0.55)
    met[:] = 0.08
    h[:] += 0.24 * tq_arr.mean(axis=-1)


def _paint_fell_picket_sign(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Fellgang highway toll picket sign: barred-wheel halt octagon + Tungang stencil runes + 5-bar toll tallies (0 English!)."""
    S = alb.shape[0]
    fbm_r = periodic_fbm(S, [6, 14, 28], [0.45, 0.35, 0.20], seed=841)
    ps_img = Image.new("RGB", (S, S), (214, 148, 30))
    pdraw = ImageDraw.Draw(ps_img)
    pdraw.rectangle([16, 16, S - 16, S - 16], outline=(28, 30, 32), width=12)
    # Left crimson octagon with white barred-wheel & halt chevron pictograph (0 English!)
    cx_o, cy_o, ro = S * 0.23, S * 0.50, S * 0.165
    oct_pts = [(cx_o + ro * math.cos(k * TAU / 8 + math.pi / 8), cy_o + ro * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
    pdraw.polygon(oct_pts, fill=(176, 34, 28), outline=(242, 238, 228))
    rw = ro * 0.58
    pdraw.ellipse([cx_o - rw, cy_o - rw, cx_o + rw, cy_o + rw], outline=(245, 242, 234), width=8)
    for sp in range(6):
        a = sp * TAU / 6.0
        pdraw.line([(cx_o, cy_o), (cx_o + math.cos(a) * rw, cy_o + math.sin(a) * rw)], fill=(245, 242, 234), width=6)
    pdraw.line([(cx_o - ro * 0.72, cy_o - ro * 0.72), (cx_o + ro * 0.72, cy_o + ro * 0.72)], fill=(245, 242, 234), width=10)
    # Upper right row: angular Tungang stencil runes
    _draw_tungang_rune_row(pdraw, [0, 2, 1, 4, 3, 5], S * 0.43, S * 0.16, S * 0.51, S * 0.24, (24, 24, 26), stroke=10)
    pdraw.line([(S * 0.43, S * 0.48), (S * 0.93, S * 0.48)], fill=(24, 24, 26), width=9)
    # Lower right row: crimson toll coin-rings + 5-bar gate tally strokes + return hook-arrow
    for g0 in range(2):
        bx = S * (0.45 + g0 * 0.20)
        by = S * 0.57
        bh = S * 0.24
        for t in range(4):
            pdraw.line([(bx + t * 22, by), (bx + t * 22 - 4, by + bh)], fill=(158, 26, 22), width=8)
        pdraw.line([(bx - 10, by + bh * 0.82), (bx + 78, by + bh * 0.18)], fill=(158, 26, 22), width=9)
    ax0, ay0 = S * 0.86, S * 0.69
    pdraw.arc([ax0 - 44, ay0 - 48, ax0 + 44, ay0 + 48], 210, 90, fill=(24, 24, 26), width=10)
    pdraw.polygon([(ax0 - 54, ay0 + 6), (ax0 - 24, ay0 - 20), (ax0 - 22, ay0 + 24)], fill=(24, 24, 26))

    ps_arr = np.asarray(ps_img, np.float32) / 255.0
    rust_m = np.clip((fbm_r - 0.64) * 3.4, 0.0, 1.0)
    grain = 0.85 + 0.30 * alb.mean(axis=-1, keepdims=True)
    alb[:] = np.clip(ps_arr * grain * (1.0 - 0.68 * rust_m[..., None]) + np.array([0.36, 0.17, 0.09], np.float32) * (0.68 * rust_m[..., None]), 0.0, 1.0)
    rgh[:] = 0.32 * (1.0 - rust_m) + 0.82 * rust_m
    met[:] = 0.56 * (1.0 - 0.5 * rust_m)
    h[:] += 0.16 * ps_arr.mean(axis=-1) - 0.32 * rust_m


def _paint_kradz_chalk_rock(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    fbm_f = periodic_fbm(S, [8, 18, 36], [0.45, 0.35, 0.20], seed=853)
    kr_img = Image.new("L", (S, S), 0)
    kdraw = ImageDraw.Draw(kr_img)
    ym = S // 2
    kdraw.line([(85, ym), (410, ym)], fill=245, width=22)
    kdraw.line([(310, ym - 105), (425, ym), (310, ym + 105)], fill=245, width=22)
    for ti in range(4):
        tx = 480 + ti * 44
        kdraw.line([(tx, ym - 92), (tx - 8, ym + 92)], fill=240, width=14)
    kdraw.line([(465, ym + 68), (640, ym - 68)], fill=245, width=15)
    kdraw.polygon([(695, ym - 78), (748, ym), (695, ym + 78), (642, ym)], outline=235, width=12)
    kr_m = (np.asarray(kr_img.filter(ImageFilter.GaussianBlur(radius=1.1)), np.float32) / 255.0) * (0.78 + 0.22 * fbm_f)
    alb[:] = alb * (1.0 - 0.88 * kr_m[..., None]) + np.array([0.92, 0.93, 0.90], np.float32) * (0.88 * kr_m[..., None])
    rgh[:] = np.clip(rgh + 0.18 * kr_m, 0.42, 0.95)


def _paint_enamel_shaft_warn(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Pre-Collapse scoured enamel hazard sign: chevron border + abyss-shaft drop pictograph (0 English!)."""
    S = alb.shape[0]
    fbm_c = periodic_fbm(S, [5, 12, 24], [0.50, 0.30, 0.20], seed=859)
    ew_img = Image.new("RGB", (S, S), (224, 182, 34))
    edraw = ImageDraw.Draw(ew_img)
    for sx_i in range(-S, S * 2, 92):
        edraw.polygon([(sx_i, 0), (sx_i + 46, 0), (sx_i - 140 + 46, S), (sx_i - 140, S)], fill=(28, 28, 30))
    edraw.rectangle([68, 68, S - 68, S - 68], fill=(228, 188, 38), outline=(24, 24, 26), width=10)
    # Hazard warning triangle + vertical shaft walls + twin downward drop arrows (zero English text!)
    cx, cy = S * 0.5, S * 0.48
    tri = [(cx, S * 0.14), (S * 0.84, S * 0.78), (S * 0.16, S * 0.78)]
    edraw.polygon(tri, fill=(236, 198, 46), outline=(24, 24, 26))
    edraw.line(tri + [tri[0]], fill=(24, 24, 26), width=14)
    # Shaft mouth & deep drop arrows inside triangle
    edraw.rectangle([cx - 68, S * 0.42, cx - 44, S * 0.73], fill=(24, 24, 26))
    edraw.rectangle([cx + 44, S * 0.42, cx + 68, S * 0.73], fill=(24, 24, 26))
    for ox in (-18, 18):
        edraw.line([(cx + ox, S * 0.34), (cx + ox, S * 0.68)], fill=(168, 28, 22), width=11)
        edraw.polygon([(cx + ox - 20, S * 0.62), (cx + ox + 20, S * 0.62), (cx + ox, S * 0.73)], fill=(168, 28, 22))
    # Depth gauge bars along bottom plate
    for bi in range(6):
        bx = S * 0.20 + bi * (S * 0.105)
        edraw.rectangle([bx, S * 0.82, bx + S * 0.065, S * 0.87], fill=(168, 28, 22) if bi % 2 == 0 else (24, 24, 26))

    ew_arr = np.asarray(ew_img, np.float32) / 255.0
    chip = np.clip((fbm_c - 0.62) * 3.4, 0.0, 1.0)
    grain = 0.86 + 0.28 * alb.mean(axis=-1, keepdims=True)
    alb[:] = np.clip(ew_arr * grain * (1.0 - 0.72 * chip[..., None]) + np.array([0.32, 0.16, 0.10], np.float32) * (0.72 * chip[..., None]), 0.0, 1.0)
    rgh[:] = 0.22 * (1.0 - chip) + 0.82 * chip
    met[:] = 0.44
    h[:] -= 0.30 * chip


def _paint_vulcan_tyre(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S
    tread = ((np.sin(TAU * xx * 16.0) * np.sin(TAU * yy * 12.0)) > 0.0).astype(np.float32)
    alb[:] = np.clip(alb * (0.78 + 0.35 * tread[..., None]), 0.04, 0.22)
    rgh[:] = np.clip(0.86 - 0.10 * tread, 0.65, 0.94)
    ao[:] = np.clip(ao * (0.72 + 0.28 * tread), 0.45, 1.0)
    h[:] += 0.48 * tread


def _paint_kimr_tapuat_rockart(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    tp_base = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    tdraw = ImageDraw.Draw(tp_base)
    _draw_kimr_tapuat(tdraw, S * 0.36, S * 0.50, S * 0.34, (238, 230, 212), (168, 56, 32), (34, 28, 24))
    for hi in range(3):
        hx = S * 0.76
        hy = S * (0.24 + hi * 0.26)
        tdraw.ellipse([hx - 44, hy - 22, hx + 40, hy + 22], fill=(164, 54, 30) if hi % 2 == 0 else (36, 30, 26))
        for lx in (-30, -12, 12, 28):
            tdraw.line([(hx + lx, hy + 18), (hx + lx - 4, hy + 52)], fill=(36, 30, 26), width=6)
        tdraw.line([(hx + 34, hy - 14), (hx + 62, hy - 42), (hx + 48, hy - 66)], fill=(238, 230, 212), width=6)
    _draw_ochre_handprint(tdraw, S * 0.89, S * 0.16, 58.0, (168, 56, 32), tilt=0.18)
    _draw_ochre_handprint(tdraw, S * 0.89, S * 0.84, 56.0, (238, 230, 212), tilt=-0.15)
    alb[:] = np.asarray(tp_base, np.float32) / 255.0
    met[:] = 0.0


def _paint_kimr_ochre_hands(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    oh_img = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    odraw = ImageDraw.Draw(oh_img)
    odraw.rectangle([0, int(S * 0.06), S, int(S * 0.15)], fill=(166, 54, 30))
    odraw.rectangle([0, int(S * 0.85), S, int(S * 0.94)], fill=(166, 54, 30))
    for hi in range(6):
        hx = S * (0.11 + hi * 0.155)
        hy = S * (0.42 if hi % 2 == 0 else 0.58)
        col = (166, 54, 30) if hi % 3 != 2 else (238, 230, 212)
        _draw_ochre_handprint(odraw, hx, hy, 74.0, col, tilt=(-0.22 if hi % 2 else 0.20))
    alb[:] = np.asarray(oh_img, np.float32) / 255.0
    met[:] = 0.0


def _paint_kimr_twsnawd_taboo(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    tw_img = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    wdraw = ImageDraw.Draw(tw_img)
    wdraw.rectangle([34, 34, S - 34, S - 34], fill=(234, 224, 204), outline=(168, 54, 30), width=14)
    cx_t, cy_t = S * 0.5, S * 0.48
    wdraw.ellipse([cx_t - 96, cy_t - 78, cx_t + 96, cy_t + 62], fill=(34, 28, 24))
    wdraw.line([(cx_t - 40, cy_t + 32), (cx_t - 130, cy_t + 108), (cx_t - 205, cy_t + 62), (cx_t - 185, cy_t + 14)], fill=(34, 28, 24), width=24)
    wdraw.line([(cx_t + 40, cy_t + 32), (cx_t + 130, cy_t + 108), (cx_t + 205, cy_t + 62), (cx_t + 185, cy_t + 14)], fill=(34, 28, 24), width=24)
    wdraw.line([(cx_t - 68, cy_t + 14), (cx_t - 150, cy_t - 44)], fill=(168, 54, 30), width=14)
    wdraw.line([(cx_t + 68, cy_t + 14), (cx_t + 150, cy_t - 44)], fill=(168, 54, 30), width=14)
    for x_a, x_b in ((64, 185), (S - 185, S - 64)):
        wdraw.line([(x_a, 62), (x_b, 168)], fill=(168, 54, 30), width=15)
        wdraw.line([(x_b, 62), (x_a, 168)], fill=(168, 54, 30), width=15)
    alb[:] = (np.asarray(tw_img, np.float32) / 255.0) * (0.90 + 0.16 * alb.mean(axis=-1, keepdims=True))
    alb[:] = np.clip(alb, 0.0, 1.0)
    met[:] = 0.0


def _paint_mimbres_pottery(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    mp_img = Image.new("RGB", (S, S), (238, 232, 216))
    mdraw = ImageDraw.Draw(mp_img)
    for by in (48, S - 72):
        mdraw.line([(0, by), (S, by)], fill=(30, 26, 24), width=12)
        mdraw.line([(0, by + 22), (S, by + 22)], fill=(30, 26, 24), width=6)
    step_w = S // 5
    ym = S // 2
    for si in range(5):
        sx0 = si * step_w
        pts = [(sx0 + 10, ym + 90), (sx0 + 10, ym + 26), (sx0 + 44, ym + 26),
               (sx0 + 44, ym - 28), (sx0 + 78, ym - 28), (sx0 + 78, ym - 88),
               (sx0 + step_w - 12, ym - 88), (sx0 + step_w - 12, ym + 90)]
        mdraw.polygon(pts, fill=(30, 26, 24))
    alb[:] = np.clip((np.asarray(mp_img, np.float32) / 255.0) * (0.90 + 0.16 * alb.mean(axis=-1, keepdims=True)), 0.0, 1.0)
    rgh[:] = np.clip(rgh * 0.72, 0.28, 0.62)
    met[:] = 0.0


def _paint_maud_plaid(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S
    plaid = 0.5 * ((np.sin(TAU * xx * 8.0) > 0.0).astype(np.float32) + (np.sin(TAU * yy * 8.0) > 0.0).astype(np.float32))
    alb[:] = np.clip(alb * (0.72 + 0.56 * plaid[..., None]), 0.0, 1.0)
    met[:] = 0.0


def _paint_melyn_rind(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    fbm_m = periodic_fbm(S, [3, 6, 12], [0.5, 0.3, 0.2], seed=877)
    xx = np.arange(S, dtype=np.float32)[None, :] / S
    stripe = 0.5 + 0.5 * np.sin(TAU * xx * 8.0 + 1.6 * fbm_m)
    alb[:] = np.clip(alb * (0.68 + 0.54 * stripe[..., None]), 0.0, 1.0)
    h[:] += 0.22 * stripe
    met[:] = 0.0


RIFT_DALAB_UV_SPEC: Dict[str, PBRMatSpec] = {
    "rift_basalt": PBRMatSpec("rift_basalt", "rock.basalt.vesicular", tint=(0.18, 0.21, 0.20), keep=0.38, metallic=0.0, tile_m=1.10),
    "liz_stele_glyphs": PBRMatSpec("liz_stele_glyphs", "stone.basalt.polished", tint=(0.17, 0.20, 0.19), keep=0.30, metallic=0.04, wrap_repeat=False, painter=_paint_liz_stele_glyphs),
    "dalab_andesite": PBRMatSpec("dalab_andesite", "stone.tuff.hewn", tint=(0.50, 0.48, 0.44), keep=0.42, metallic=0.0, tile_m=1.15),
    "dalab_prompt_stele": PBRMatSpec("dalab_prompt_stele", "stone.tuff.hewn", tint=(0.56, 0.32, 0.24), keep=0.20, metallic=0.04, wrap_repeat=False, painter=_paint_dalab_prompt_stele),
    "shang_bronze": PBRMatSpec("shang_bronze", "metal.bronze.verdigris", tint=(0.48, 0.58, 0.42), keep=0.65, rough_bias=-0.08, metallic=0.78, tile_m=0.65),
    "dalab_terracotta": PBRMatSpec("dalab_terracotta", "ceramic.terracotta", tint=(0.72, 0.30, 0.20), keep=0.45, metallic=0.0, tile_m=0.75, painter=_paint_dalab_terracotta),
    "dalab_turquoise": PBRMatSpec("dalab_turquoise", "rock.turquoise.vein", tint=(0.20, 0.62, 0.58), keep=0.55, rough_bias=-0.10, metallic=0.04, wrap_repeat=False, painter=_paint_dalab_turquoise),
    "rift_salt_crust": PBRMatSpec("rift_salt_crust", "ice.lake.saltrim", tint=(0.88, 0.87, 0.82), keep=0.50, metallic=0.0, tile_m=0.90),
    "dalab_turf_earth": PBRMatSpec("dalab_turf_earth", "bark.mossy", tint=(0.36, 0.44, 0.24), keep=0.55, metallic=0.0, tile_m=1.10),
    "weathered_timber": PBRMatSpec("weathered_timber", "wood.weathered_brown_planks", tint=(0.44, 0.32, 0.20), keep=0.52, metallic=0.0, tile_m=0.95),
    "reed_mat_woven": PBRMatSpec("reed_mat_woven", "reed.mat.woven", tint=(0.68, 0.58, 0.34), keep=0.58, metallic=0.0, tile_m=0.55),
    "hexapod_bone": PBRMatSpec("hexapod_bone", "bone.ivory", tint=(0.86, 0.82, 0.70), keep=0.55, metallic=0.0, tile_m=0.50),
    "oxblood_lacquer": PBRMatSpec("oxblood_lacquer", "wood.lacquer.crimson", tint=(0.56, 0.13, 0.09), keep=0.60, rough_bias=-0.12, metallic=0.0, tile_m=0.60),
    "black_lacquer": PBRMatSpec("black_lacquer", "wood.lacquer", tint=(0.12, 0.11, 0.12), keep=0.35, rough_bias=-0.14, metallic=0.0, tile_m=0.60),
    "cured_hide": PBRMatSpec("cured_hide", "leather.cuir_bouilli", tint=(0.52, 0.38, 0.25), keep=0.50, metallic=0.0, tile_m=0.65),
    "gourd_amber": PBRMatSpec("gourd_amber", "fruit.husk", tint=(0.78, 0.56, 0.22), keep=0.45, rough_bias=-0.10, metallic=0.0, tile_m=0.45),
    "hemp_cord": PBRMatSpec("hemp_cord", "fibre.rope", tint=(0.66, 0.56, 0.38), keep=0.58, metallic=0.0, tile_m=0.30),
    "cream_trim": PBRMatSpec("cream_trim", "plaster.white_stucco_02", tint=(0.88, 0.83, 0.72), keep=0.45, metallic=0.0, tile_m=0.85),
    "dalab_god_teal": PBRMatSpec("dalab_god_teal", "glass.moonglass", tint=(0.55, 0.96, 0.92), keep=0.35, rough_bias=-0.18, metallic=0.0, tile_m=0.45, emissive_factor=[0.35, 1.35, 1.25]),
    "bronze_eye_glow": PBRMatSpec("bronze_eye_glow", "metal.gold", tint=(0.95, 0.74, 0.28), keep=0.55, rough_bias=-0.14, metallic=0.45, tile_m=0.35, emissive_factor=[1.15, 0.72, 0.18]),
}

FELL_KIMR_UV_SPEC: Dict[str, PBRMatSpec] = {
    "fell_drystone": PBRMatSpec("fell_drystone", "wall.slate.coursed", tint=(0.34, 0.36, 0.36), keep=0.52, metallic=0.0, tile_m=1.10),
    "fell_picket_sign": PBRMatSpec("fell_picket_sign", "metal.painted.chipped", tint=(0.84, 0.58, 0.14), keep=0.25, metallic=0.48, wrap_repeat=False, painter=_paint_fell_picket_sign),
    "kradz_chalk_rock": PBRMatSpec("kradz_chalk_rock", "stone.basalt.polished", tint=(0.20, 0.21, 0.23), keep=0.38, metallic=0.0, wrap_repeat=False, painter=_paint_kradz_chalk_rock),
    "enamel_shaft_warn": PBRMatSpec("enamel_shaft_warn", "metal.enamel.scoured", tint=(0.88, 0.72, 0.16), keep=0.25, metallic=0.42, wrap_repeat=False, painter=_paint_enamel_shaft_warn),
    "rusted_rebar_tin": PBRMatSpec("rusted_rebar_tin", "metal.corrugated.rusty", tint=(0.46, 0.32, 0.24), keep=0.65, metallic=0.62, tile_m=0.85),
    "vulcan_tyre": PBRMatSpec("vulcan_tyre", "rock.basalt.vesicular", tint=(0.12, 0.12, 0.13), keep=0.25, rough_bias=0.12, metallic=0.0, tile_m=0.50, painter=_paint_vulcan_tyre),
    # Strict Kimr zero-metal materials (metallic = 0.00 everywhere!)
    "kimr_megabreccia": PBRMatSpec("kimr_megabreccia", "stone.tuff.hewn", tint=(0.58, 0.40, 0.28), keep=0.42, metallic=0.0, tile_m=1.10),
    "kimr_tapuat_rockart": PBRMatSpec("kimr_tapuat_rockart", "earth.adobe", tint=(0.58, 0.40, 0.28), keep=0.38, metallic=0.0, wrap_repeat=False, painter=_paint_kimr_tapuat_rockart),
    "peeled_larch": PBRMatSpec("peeled_larch", "wood.weathered_brown_planks", tint=(0.66, 0.52, 0.34), keep=0.48, metallic=0.0, tile_m=0.90),
    "kimr_ochre_hands": PBRMatSpec("kimr_ochre_hands", "wood.weathered_brown_planks", tint=(0.66, 0.52, 0.34), keep=0.42, metallic=0.0, wrap_repeat=False, painter=_paint_kimr_ochre_hands),
    "kimr_twsnawd_taboo": PBRMatSpec("kimr_twsnawd_taboo", "earth.adobe", tint=(0.56, 0.38, 0.26), keep=0.35, metallic=0.0, wrap_repeat=False, painter=_paint_kimr_twsnawd_taboo),
    "mimbres_pottery": PBRMatSpec("mimbres_pottery", "ceramic.terracotta", tint=(0.88, 0.84, 0.76), keep=0.25, metallic=0.0, wrap_repeat=False, painter=_paint_mimbres_pottery),
    "mammoth_bone": PBRMatSpec("mammoth_bone", "bone.ivory", tint=(0.86, 0.81, 0.69), keep=0.58, metallic=0.0, tile_m=0.50),
    "awrog_dark_horn": PBRMatSpec("awrog_dark_horn", "bone.horn", tint=(0.22, 0.18, 0.15), keep=0.48, rough_bias=-0.08, metallic=0.0, tile_m=0.45),
    "maud_plaid_hemp": PBRMatSpec("maud_plaid_hemp", "cloth.wool.fulled", tint=(0.48, 0.38, 0.28), keep=0.35, metallic=0.0, tile_m=0.45, painter=_paint_maud_plaid),
    "melyn_rind_turf": PBRMatSpec("melyn_rind_turf", "bark.mossy", tint=(0.38, 0.56, 0.22), keep=0.42, metallic=0.0, tile_m=0.50, painter=_paint_melyn_rind),
    "lobelia_blue_bell": PBRMatSpec("lobelia_blue_bell", "organic.chalicecap", tint=(0.28, 0.62, 0.98), keep=0.35, rough_bias=-0.12, metallic=0.0, tile_m=0.35, emissive_factor=[0.16, 0.56, 1.48]),
    "cybercyan_fungus": PBRMatSpec("cybercyan_fungus", "organic.fungus.cap", tint=(0.22, 0.94, 0.98), keep=0.35, rough_bias=-0.10, metallic=0.0, tile_m=0.35, emissive_factor=[0.08, 1.28, 1.38]),
}


def _finalize_root(m: MultiMatMeshBuilder, w: float, d: float, h: float) -> SceneNodeSpec:
    m.fit_envelope(w, d, h)
    col = build_convex_box_collider((w * 0.96, h * 0.96, d * 0.96), y0=0.0)
    return SceneNodeSpec(m.name, visual=m, children=[SceneNodeSpec(f"{m.name}Collider-convcolonly", collider=col)])


# ==============================================================================
# 4A. KIT 1: 6 RIFT LIZARDMEN & DALAB TRAILSIDE ROOTS
# ==============================================================================

def _add_bronze_spiral_eye(m: MultiMatMeshBuilder, cx: float, cy: float, cz: float, r: float, rot: Optional[np.ndarray] = None) -> None:
    m.add_cylinder("shang_bronze", r, r * 0.92, 0.04, n_seg=16, axis="z", center=(cx, cy, cz), rot=rot)
    m.add_cylinder("black_lacquer", r * 0.62, r * 0.58, 0.048, n_seg=14, axis="z", center=(cx, cy, cz), rot=rot)
    m.add_sphere("bronze_eye_glow", r * 0.28, (cx, cy, cz + (0.02 if rot is None else 0.0)), n_seg=12, n_rings=6)


def build_rift_01_turned_stelae() -> SceneNodeSpec:
    """1. Liz_TurnedRetroactiveStelae (2.20 x 1.50 x 2.65 m): upright 5-glyph basalt stele + toppled face-down reed-mat-bound twin."""
    m = MultiMatMeshBuilder("Liz_TurnedRetroactiveStelae", RIFT_DALAB_UV_SPEC)
    # Stepped polygonal basalt plinth
    m.add_box("rift_basalt", (2.20, 0.14, 1.50), (0.0, 0.07, 0.0))
    m.add_box("rift_basalt", (1.96, 0.10, 1.28), (0.0, 0.19, 0.0))
    # Left upright 5-glyph basalt stele (x = -0.54, peaking at 2.65 m)
    for k in range(5):
        t = k / 4.0
        w_k = 0.68 - 0.14 * t
        d_k = 0.34 - 0.06 * t
        m.add_box("rift_basalt", (w_k, 0.44, d_k), (-0.54, 0.44 + k * 0.42, -0.06), rot=_rot_y(0.03 * (k - 2)))
    m.add_box("rift_basalt", (0.48, 0.32, 0.24), (-0.54, 2.49, -0.06))
    # Front 5-glyph carved bronze/verdigris panel + spiral-eye crown
    m.add_quad_panel("liz_stele_glyphs", 0.54, 1.68, (-0.54, 1.28, 0.115))
    _add_bronze_spiral_eye(m, -0.54, 2.34, 0.08, 0.14)
    # 3 horn buttresses (odd) clasping base of upright stele
    for sx, sz, yaw in ((-0.88, -0.06, -1.57), (-0.20, -0.06, 1.57), (-0.54, -0.34, 3.14)):
        m.add_polyline_taper("hexapod_bone", [(sx, 0.22, sz), (sx * 0.94, 0.65, sz * 0.85), (-0.54 + (sx + 0.54) * 0.55, 1.08, -0.06 + (sz + 0.06) * 0.55)], 0.065, 0.018, n_seg=8)

    # Right toppled face-down retroactive twin stele wrapped in woven reed mats & hemp cords
    m.add_rock_boulder("rift_basalt", (0.24, 0.16, 0.22), base_y=0.22, cx=0.44, cz=-0.28, seed=21)
    tilt = _rot_y(-0.22) @ _rot_x(0.18)
    m.add_box("rift_basalt", (0.62, 0.28, 1.32), (0.44, 0.44, 0.06), rot=tilt)
    # Reed-mat shroud bands + 5 hemp cord lashings (odd) hiding superseded glyphs face-down
    m.add_box("reed_mat_woven", (0.65, 0.31, 0.88), (0.44, 0.45, 0.06), rot=tilt)
    for cz_off in (-0.34, -0.17, 0.0, 0.17, 0.34):
        m.add_box("hemp_cord", (0.68, 0.33, 0.045), (0.44 - 0.04 * cz_off, 0.45 - 0.03 * cz_off, 0.06 + cz_off), rot=tilt)
    return _finalize_root(m, 2.20, 1.50, 2.65)


def build_rift_02_coil_wayhalt_sledge() -> SceneNodeSpec:
    """2. Liz_CoilWayhaltAndHaulSledge (3.40 x 2.60 x 2.30 m): twisted 7-course basalt milestone, 7-rib shade screen & haul sledge."""
    m = MultiMatMeshBuilder("Liz_CoilWayhaltAndHaulSledge", RIFT_DALAB_UV_SPEC)
    # Roadbed pad
    m.add_box("rift_basalt", (3.40, 0.08, 2.60), (0.0, 0.04, 0.0))
    # 7-course twisted basalt Coil milestone on -X/-Z (odd = 7, peaking at 2.30 m)
    mx, mz = -1.05, -0.58
    m.add_box("rift_basalt", (1.04, 0.16, 1.04), (mx, 0.16, mz))
    for i in range(7):
        w_i = 0.84 * (0.91 ** i)
        y_i = 0.24 + i * 0.25 + 0.125
        ry = _rot_y(i * 0.13)
        reg = "shang_bronze" if i == 2 else "rift_basalt"
        m.add_box(reg, (w_i, 0.25, w_i), (mx, y_i, mz), rot=ry)
        if i == 4:
            m.add_quad_panel("liz_stele_glyphs", w_i * 0.82, 0.21, (mx, y_i, mz + w_i * 0.51))
    m.add_cylinder("shang_bronze", 0.26, 0.02, 0.31, n_seg=4, center=(mx, 2.145, mz), rot=_rot_y(0.4))
    _add_bronze_spiral_eye(m, mx, 1.82, mz + 0.26, 0.10)

    # 7-rib hexapod-bone & reed-mat water-jar shade screen on -X/+Z
    sx0, sz0 = -0.86, 0.56
    for ri in range(7):
        rx = sx0 - 0.66 + ri * 0.22
        pts = [(rx, 0.08, sz0 - 0.52), (rx, 0.92, sz0 - 0.44), (rx, 1.48, sz0), (rx, 0.92, sz0 + 0.44), (rx, 0.08, sz0 + 0.52)]
        m.add_polyline_taper("hexapod_bone", pts, 0.036, 0.024, n_seg=8)
    m.add_box("reed_mat_woven", (1.46, 0.04, 0.94), (sx0, 1.38, sz0), rot=_rot_x(0.08))
    # 3 stoppered oxblood-lacquer & bronze Coil ration/water jars underneath (odd: 3)
    for ji, jx in enumerate((-1.22, -0.86, -0.50)):
        reg = "oxblood_lacquer" if ji != 1 else "black_lacquer"
        m.add_lathe(reg, [(0.0, 0.08), (0.13, 0.08), (0.19, 0.26), (0.16, 0.50), (0.10, 0.62), (0.12, 0.66), (0.0, 0.66)], n_seg=14, offset=(jx, 0.0, sz0))

    # Wooden-runner salt & Shang-bronze haul sledge on +X
    hx, hz = 0.78, 0.08
    s_rot = _rot_y(-0.16)
    for rx_s in (-0.44, +0.44):
        # Timber runner + upturned bone prow
        m.add_box("weathered_timber", (0.10, 0.12, 1.86), (hx + rx_s, 0.14, hz), rot=s_rot)
        m.add_polyline_taper("hexapod_bone", [(hx + rx_s, 0.14, hz + 0.88), (hx + rx_s, 0.34, hz + 1.06), (hx + rx_s, 0.56, hz + 1.12)], 0.055, 0.022, n_seg=8)
    for cz_s in np.linspace(-0.76, 0.76, 7):
        m.add_box("weathered_timber", (1.04, 0.05, 0.11), (hx, 0.22, hz + float(cz_s)), rot=s_rot)
    # Cargo: crystalline sabkha salt blocks + Shang bronze outward-gift ingots + lashed hide cover
    for bx, bz in ((-0.20, -0.32), (0.20, -0.32), (0.0, -0.32)):
        m.add_box("rift_salt_crust", (0.34, 0.28, 0.46), (hx + bx, 0.38, hz + bz), rot=s_rot)
    for r_i in range(3):
        m.add_box("shang_bronze", (0.58 - r_i * 0.12, 0.10, 0.44), (hx, 0.29 + r_i * 0.10, hz + 0.30), rot=s_rot)
    m.add_box("cured_hide", (0.86, 0.10, 0.56), (hx, 0.56, hz - 0.30), rot=s_rot)
    m.add_tube_between("hemp_cord", (hx - 0.46, 0.22, hz - 0.30), (hx + 0.46, 0.58, hz - 0.30), 0.018, n_seg=8)
    return _finalize_root(m, 3.40, 2.60, 2.30)


def build_rift_03_ley_slot_monolith() -> SceneNodeSpec:
    """3. Liz_LeySlotShrineMonolith (1.80 x 3.20 x 3.40 m): razor-straight sightline slot-monolith w/ nested 1.25x caste apertures."""
    m = MultiMatMeshBuilder("Liz_LeySlotShrineMonolith", RIFT_DALAB_UV_SPEC)
    # Razor-straight basalt sightline causeway + bronze verdigris ley bar along Z
    m.add_box("rift_basalt", (1.80, 0.16, 3.20), (0.0, 0.08, 0.0))
    m.add_box("shang_bronze", (0.11, 0.03, 3.16), (0.0, 0.175, 0.0))

    # 6 nested 1.25x triangular caste portal frames stepping down along Z (Bulwark -> Tender sightline slot!)
    zs = np.linspace(1.26, -1.26, 6)
    for c_idx, zf in enumerate(zs):
        scale = (1.0 / 1.25) ** c_idx
        ap_h = 2.65 * scale + 0.35
        ap_w = 1.18 * scale + 0.18
        reg = "shang_bronze" if c_idx in (0, 5) else ("oxblood_lacquer" if c_idx == 2 else "rift_basalt")
        # Outer monolith cheek piers on either side of triangular caste slot
        m.add_box("rift_basalt", (0.42, 3.04 - c_idx * 0.08, 0.38), (-0.66, 0.16 + 0.5 * (3.04 - c_idx * 0.08), float(zf)))
        m.add_box("rift_basalt", (0.42, 3.04 - c_idx * 0.08, 0.38), (+0.66, 0.16 + 0.5 * (3.04 - c_idx * 0.08), float(zf)))
        # Triangular sloping jambs meeting at apex
        m.add_tube_between(reg, (-0.5 * ap_w, 0.16, float(zf)), (0.0, 0.16 + ap_h, float(zf)), 0.065, 0.048, n_seg=6)
        m.add_tube_between(reg, (+0.5 * ap_w, 0.16, float(zf)), (0.0, 0.16 + ap_h, float(zf)), 0.065, 0.048, n_seg=6)

    # Massive lintel capstone bridging the twin monolith cheeks + 5 carved basalt horns (odd) + bronze spiral eyes
    m.add_box("rift_basalt", (1.66, 0.34, 2.86), (0.0, 3.02, 0.0))
    m.add_quad_panel("liz_stele_glyphs", 1.36, 0.28, (0.0, 3.02, +1.44))
    m.add_quad_panel("liz_stele_glyphs", 1.36, 0.28, (0.0, 3.02, -1.44), rot=_rot_y(math.pi))
    _add_bronze_spiral_eye(m, 0.0, 2.74, +1.42, 0.16)
    _add_bronze_spiral_eye(m, 0.0, 2.74, -1.42, 0.16, rot=_rot_y(math.pi))
    for hx in np.linspace(-0.62, 0.62, 5):
        m.add_polyline_taper("rift_basalt", [(float(hx), 3.16, 0.0), (float(hx) * 1.06, 3.30, 0.06), (float(hx) * 0.96, 3.40, 0.14)], 0.055, 0.015, n_seg=6)
    return _finalize_root(m, 1.80, 3.20, 3.40)


def build_dalab_04_field_prompt_stele() -> SceneNodeSpec:
    """4. Dalab_FieldPromptSteleAndGodPost (2.10 x 1.40 x 2.95 m): Tiwanaku prompt stele + One-Eyed Avatar + cold-teal God-post."""
    m = MultiMatMeshBuilder("Dalab_FieldPromptSteleAndGodPost", RIFT_DALAB_UV_SPEC)
    # Three-course Tiwanaku cream & andesite stepped base
    m.add_box("dalab_andesite", (2.10, 0.12, 1.40), (0.0, 0.06, 0.0))
    m.add_box("cream_trim", (1.88, 0.10, 1.20), (0.0, 0.17, 0.0))
    m.add_box("dalab_andesite", (1.68, 0.08, 1.02), (0.0, 0.26, 0.0))

    # Left-centre Tiwanaku prompt stele (x = -0.34, y = 0.30..2.58 m)
    sx = -0.34
    m.add_box("dalab_andesite", (1.02, 1.92, 0.36), (sx, 1.26, -0.06))
    m.add_box("dalab_terracotta", (1.10, 0.18, 0.42), (sx, 0.39, -0.06))
    m.add_box("cream_trim", (1.16, 0.12, 0.46), (sx, 2.26, -0.06))
    m.add_box("dalab_turquoise", (0.96, 0.14, 0.40), (sx, 2.39, -0.06))
    # Stepped Tiwanaku temple-crest crown
    m.add_box("dalab_terracotta", (0.68, 0.12, 0.30), (sx, 2.52, -0.06))
    # Front sacred monospace High-Tongue prompt + One-Eyed Avatar panel
    m.add_quad_panel("dalab_prompt_stele", 0.90, 1.62, (sx, 1.32, +0.125))
    # Offering shelf + 3 painted amber gourds
    m.add_box("cream_trim", (0.96, 0.08, 0.34), (sx, 0.44, +0.26))
    for gx in (-0.60, -0.34, -0.08):
        m.add_lathe("gourd_amber", [(0.0, 0.48), (0.08, 0.48), (0.11, 0.56), (0.06, 0.66), (0.08, 0.72), (0.03, 0.78), (0.0, 0.78)], n_seg=12, offset=(gx, 0.0, +0.26))

    # Right tall God-Post with cantilevered cold-teal night lantern (x = +0.66, peaking at 2.95 m)
    px = +0.66
    m.add_box("dalab_terracotta", (0.34, 0.36, 0.34), (px, 0.48, -0.04))
    m.add_cylinder("dalab_andesite", 0.105, 0.085, 2.18, n_seg=12, center=(px, 1.75, -0.04))
    m.add_box("dalab_turquoise", (0.24, 0.18, 0.24), (px, 2.10, -0.04))
    m.add_box("shang_bronze", (0.10, 0.08, 0.56), (px, 2.84, +0.16))
    m.add_sphere("shang_bronze", 0.065, (px, 2.91, -0.04), n_seg=12, n_rings=6)
    # Suspended cold-teal God-lamp prism cage
    lx, lz = px, +0.36
    m.add_cylinder("shang_bronze", 0.015, 0.015, 0.22, n_seg=8, center=(lx, 2.71, lz))
    m.add_cylinder("shang_bronze", 0.16, 0.06, 0.10, n_seg=8, center=(lx, 2.58, lz))
    m.add_sphere("dalab_god_teal", 0.12, (lx, 2.44, lz), n_seg=14, n_rings=8, scale_xyz=(0.95, 1.25, 0.95))
    m.add_cylinder("shang_bronze", 0.08, 0.14, 0.08, n_seg=8, center=(lx, 2.30, lz))
    return _finalize_root(m, 2.10, 1.40, 2.95)


def build_dalab_05_roadside_toll_trilithon() -> SceneNodeSpec:
    """5. Dalab_RoadsideTollTrilithon (3.80 x 1.90 x 3.60 m): Cahokian/Tiwanaku toll gatelet w/ turquoise lintel, weigh-beam & 10% jars."""
    m = MultiMatMeshBuilder("Dalab_RoadsideTollTrilithon", RIFT_DALAB_UV_SPEC)
    # Paved stone threshold road apron
    m.add_box("dalab_andesite", (3.80, 0.14, 1.90), (0.0, 0.07, 0.0))
    # Twin battered stone-and-earth pylons
    for sx in (-1.28, +1.28):
        m.add_box("dalab_terracotta", (0.92, 0.48, 1.12), (sx, 0.38, 0.0))
        m.add_box("dalab_andesite", (0.82, 1.86, 0.98), (sx, 1.55, 0.0))
        m.add_box("cream_trim", (0.94, 0.16, 1.08), (sx, 2.56, 0.0))
        m.add_quad_panel("dalab_turquoise", 0.62, 0.62, (sx, 1.62, +0.50))

    # Monolithic Tiwanaku trilithon lintel + turquoise Eye frieze + stepped crest peaking at 3.60 m
    m.add_box("dalab_andesite", (3.56, 0.44, 1.16), (0.0, 2.86, 0.0))
    m.add_quad_panel("dalab_turquoise", 3.24, 0.32, (0.0, 2.86, +0.59))
    m.add_quad_panel("dalab_turquoise", 3.24, 0.32, (0.0, 2.86, -0.59), rot=_rot_y(math.pi))
    m.add_box("cream_trim", (3.68, 0.12, 1.24), (0.0, 3.14, 0.0))
    m.add_box("dalab_terracotta", (2.10, 0.18, 0.72), (0.0, 3.29, 0.0))
    m.add_box("dalab_terracotta", (1.16, 0.16, 0.56), (0.0, 3.46, 0.0))
    m.add_sphere("shang_bronze", 0.08, (0.0, 3.56, 0.0), n_seg=12, n_rings=6)

    # Pivoted merchant weigh-beam suspended inside the trilithon + bronze scale pan + counterweight
    bx = 0.32
    m.add_cylinder("shang_bronze", 0.025, 0.025, 0.56, n_seg=8, center=(bx, 2.38, 0.10))
    m.add_box("weathered_timber", (1.24, 0.07, 0.07), (bx, 2.10, 0.10), rot=_rot_z(-0.08))
    # Scale pan on left end of beam
    px_pan = bx - 0.54
    for ang in (0.0, 2.09, 4.19):
        m.add_tube_between("hemp_cord", (px_pan, 2.13, 0.10), (px_pan + 0.18 * math.cos(ang), 1.62, 0.10 + 0.18 * math.sin(ang)), 0.009, n_seg=6)
    m.add_cylinder("shang_bronze", 0.22, 0.24, 0.05, n_seg=14, center=(px_pan, 1.60, 0.10))
    # Stone counterweight on right end
    m.add_cylinder("hemp_cord", 0.012, 0.012, 0.32, n_seg=6, center=(bx + 0.54, 1.90, 0.10))
    m.add_box("dalab_andesite", (0.20, 0.22, 0.20), (bx + 0.54, 1.66, 0.10))

    # Three 10% roadside tithe/toll terracotta jars + tally table on -X side
    m.add_box("cream_trim", (0.72, 0.54, 0.52), (-0.66, 0.41, -0.32))
    for ji, (jx, jz, jh) in enumerate([(0.72, 0.48, 0.68), (0.98, 0.66, 0.58), (0.52, 0.72, 0.52)]):
        reg = "dalab_terracotta" if ji != 1 else "gourd_amber"
        m.add_lathe(reg, [(0.0, 0.14), (0.14, 0.14), (0.21, 0.32), (0.18, 0.14 + jh * 0.75), (0.11, 0.14 + jh), (0.0, 0.14 + jh)], n_seg=14, offset=(jx, 0.0, jz))
    return _finalize_root(m, 3.80, 1.90, 3.60)


def build_dalab_06_reformation_cairn() -> SceneNodeSpec:
    """6. Dalab_ReformationMilestoneCairn (1.50 x 1.50 x 2.40 m): turfed mini-mound wayside shrine w/ terracotta niche, gourds & Eye frieze."""
    m = MultiMatMeshBuilder("Dalab_ReformationMilestoneCairn", RIFT_DALAB_UV_SPEC)
    # Octagonal/square andesite retaining curb
    m.add_box("dalab_andesite", (1.50, 0.22, 1.50), (0.0, 0.11, 0.0))
    m.add_box("cream_trim", (1.38, 0.08, 1.38), (0.0, 0.26, 0.0))
    # Turfed Cahokian stepped mini-mound rising to 1.82 m
    m.add_lathe("dalab_turf_earth", [(0.0, 0.28), (0.68, 0.28), (0.62, 0.76), (0.50, 1.24), (0.34, 1.66), (0.22, 1.82), (0.0, 1.82)], n_seg=16)
    # Summit terracotta & turquoise Eye stele finial peaking at 2.40 m
    m.add_box("cream_trim", (0.48, 0.10, 0.36), (0.0, 1.86, 0.0))
    m.add_box("dalab_terracotta", (0.38, 0.44, 0.24), (0.0, 2.13, 0.0))
    m.add_quad_panel("dalab_turquoise", 0.32, 0.32, (0.0, 2.13, +0.125))
    m.add_sphere("shang_bronze", 0.055, (0.0, 2.38, 0.0), n_seg=12, n_rings=6)

    # Recessed terracotta front offering niche cut into mound skirt (+Z)
    m.add_box("dalab_terracotta", (0.78, 0.86, 0.34), (0.0, 0.72, +0.42))
    m.add_quad_panel("black_lacquer", 0.54, 0.56, (0.0, 0.76, +0.595))
    m.add_box("cream_trim", (0.68, 0.08, 0.22), (0.0, 0.44, +0.62))
    m.add_box("cream_trim", (0.86, 0.10, 0.42), (0.0, 1.18, +0.44))
    m.add_quad_panel("dalab_turquoise", 0.74, 0.18, (0.0, 1.30, +0.62))
    # 5 offering gourds + small cold-teal God-prism sitting proudly on the niche shelf
    for gi, gx in enumerate((-0.23, -0.115, 0.0, +0.115, +0.23)):
        if gi == 2:
            m.add_sphere("dalab_god_teal", 0.068, (gx, 0.56, +0.64), n_seg=12, n_rings=6, scale_xyz=(0.9, 1.35, 0.9))
        else:
            m.add_sphere("gourd_amber", 0.062, (gx, 0.54, +0.64), n_seg=10, n_rings=6, scale_xyz=(1.0, 1.3, 1.0))
    return _finalize_root(m, 1.50, 1.50, 2.40)


# ==============================================================================
# 4B. KIT 2: 6 FELLGANGS & KIMR TRAILSIDE ROOTS (KIMR = STRICT ZERO METAL!)
# ==============================================================================

def build_fell_07_lobelia_peace_cairn() -> SceneNodeSpec:
    """7. Fell_LanternLobeliaAndPeaceCairn (1.90 x 1.60 x 2.65 m): bell-fir pole w/ spiked-tin hood over glowing blue lobelia bells + cairn."""
    m = MultiMatMeshBuilder("Fell_LanternLobeliaAndPeaceCairn", FELL_KIMR_UV_SPEC)
    # Mossy slate drystone base pad
    m.add_box("fell_drystone", (1.86, 0.14, 1.56), (0.0, 0.07, 0.0))
    # Stepped drystone peace cairn on -X (y = 0.12..1.52 m) + maud plaid truce band
    for ci, (rx, ry, rz, by) in enumerate([(0.48, 0.24, 0.46, 0.12), (0.38, 0.22, 0.36, 0.48), (0.28, 0.20, 0.28, 0.80), (0.18, 0.18, 0.18, 1.08)]):
        m.add_rock_boulder("fell_drystone", (rx, ry, rz), base_y=by, cx=-0.38, cz=-0.06, seed=70 + ci)
    m.add_cylinder("maud_plaid_hemp", 0.24, 0.22, 0.12, n_seg=12, center=(-0.38, 0.84, -0.06))

    # Tall peeled bell-fir post on +X rising to 2.65 m + sheared highway-sign fingerboard
    px, pz = 0.36, -0.08
    m.add_cylinder("peeled_larch", 0.11, 0.08, 2.52, n_seg=12, center=(px, 1.36, pz))
    m.add_box("fell_picket_sign", (0.76, 0.26, 0.04), (px - 0.28, 1.72, pz + 0.10), rot=_rot_z(0.05))
    # Cantilevered iron-strapped arm + spiked tin rain hood
    m.add_box("peeled_larch", (0.82, 0.09, 0.09), (px - 0.28, 2.42, pz + 0.18), rot=_rot_y(0.25))
    m.add_tube_between("rusted_rebar_tin", (px, 2.02, pz), (px - 0.46, 2.40, pz + 0.28), 0.022, n_seg=8)
    hx, hz = px - 0.56, pz + 0.32
    m.add_lathe("rusted_rebar_tin", [(0.0, 2.56), (0.06, 2.50), (0.30, 2.30), (0.34, 2.26), (0.31, 2.26)], n_seg=14, offset=(hx, 0.0, hz))
    # Spiked tin crown points around hood rim
    for si in range(8):
        a = si * TAU / 8.0
        m.add_polyline_taper("rusted_rebar_tin", [(hx + 0.31 * math.cos(a), 2.27, hz + 0.31 * math.sin(a)), (hx + 0.36 * math.cos(a), 2.18, hz + 0.36 * math.sin(a))], 0.022, 0.004, n_seg=5)
    # 7 glowing blue lantern-lobelia bells clustered under the tin hood
    bell_offs = [(0.0, 0.0, 2.10), (-0.11, 0.06, 2.04), (0.11, 0.05, 2.05), (-0.07, -0.10, 2.02), (0.08, -0.09, 2.03), (0.0, 0.11, 1.96), (-0.02, -0.02, 1.92)]
    for bx_o, bz_o, by_o in bell_offs:
        m.add_tube_between("melyn_rind_turf", (hx, 2.30, hz), (hx + bx_o, by_o + 0.08, hz + bz_o), 0.008, n_seg=6)
        m.add_lathe("lobelia_blue_bell", [(0.0, 0.09), (0.025, 0.08), (0.048, 0.03), (0.072, 0.0), (0.064, 0.0)], n_seg=10, offset=(hx + bx_o, by_o, hz + bz_o))
    return _finalize_root(m, 1.90, 1.60, 2.65)


def build_fell_08_highway_picket_barricade() -> SceneNodeSpec:
    """8. Fell_HighwayChokePicketBarricade (4.20 x 1.85 x 2.45 m): cut car doors, truck tyres, rebar chevrons, STOP buckler & NO SKABS plate."""
    m = MultiMatMeshBuilder("Fell_HighwayChokePicketBarricade", FELL_KIMR_UV_SPEC)
    # Three stacked vulcanized truck-tyre & drystone ballast cribs across 4.20 m width
    for tx in (-1.48, 0.0, +1.48):
        for ty_i in range(3):
            m.add_lathe("vulcan_tyre", [(0.24, 0.0), (0.46, 0.0), (0.48, 0.13), (0.46, 0.26), (0.24, 0.26), (0.24, 0.0)], n_seg=16, offset=(tx + (0.04 if ty_i == 1 else 0.0), ty_i * 0.25, -0.10))
        m.add_rock_boulder("fell_drystone", (0.34, 0.22, 0.34), base_y=0.0, cx=tx, cz=+0.48, seed=int(85 + tx * 10))

    # Timber & rusted-rebar A-frame barricade spine + spiked rebar chevrons peaking at 2.45 m
    m.add_cylinder("peeled_larch", 0.07, 0.07, 3.88, n_seg=10, axis="x", center=(0.0, 0.96, 0.05))
    m.add_cylinder("peeled_larch", 0.065, 0.065, 3.72, n_seg=10, axis="x", center=(0.0, 1.58, -0.06))
    for rx in np.linspace(-1.72, 1.72, 9):
        xf = float(rx)
        m.add_polyline_taper("rusted_rebar_tin", [(xf, 0.02, -0.56), (xf, 1.25, 0.02), (xf, 2.38 if abs(xf) < 0.6 else 2.16, +0.46)], 0.028, 0.010, n_seg=7)
        m.add_polyline_taper("rusted_rebar_tin", [(xf, 0.02, +0.58), (xf, 1.52, -0.10), (xf, 2.22, -0.44)], 0.024, 0.010, n_seg=7)

    # Two welded salvage car-door shields flanking central NO SKABS / PAY OR GO BACK toll plate
    for sx, yaw in ((-1.18, 0.14), (+1.18, -0.14)):
        rot_d = _rot_y(yaw) @ _rot_x(-0.14)
        # Lower door skin + upper window frame bars
        m.add_box("rusted_rebar_tin", (0.98, 0.78, 0.07), (sx, 0.86, +0.20), rot=rot_d)
        m.add_box("rusted_rebar_tin", (0.92, 0.07, 0.06), (sx, 1.58, +0.11), rot=rot_d)
        m.add_box("rusted_rebar_tin", (0.07, 0.36, 0.06), (sx - 0.42, 1.40, +0.14), rot=rot_d)
        m.add_box("rusted_rebar_tin", (0.07, 0.36, 0.06), (sx + 0.42, 1.40, +0.14), rot=rot_d)

    # Central wide NO SKABS / PAY OR GO BACK sheared highway sign + octagonal STOP buckler
    m.add_box("rusted_rebar_tin", (1.68, 0.94, 0.05), (0.0, 1.34, +0.24), rot=_rot_x(-0.10))
    m.add_quad_panel("fell_picket_sign", 1.62, 0.88, (0.0, 1.34, +0.272), rot=_rot_x(-0.10))
    m.add_cylinder("rusted_rebar_tin", 0.34, 0.34, 0.04, n_seg=8, axis="z", center=(-1.56, 1.72, +0.28))
    return _finalize_root(m, 4.20, 1.85, 2.45)


def build_fell_09_kradz_shaft_waymark() -> SceneNodeSpec:
    """9. Fell_KradzHiddenShaftWaymark (2.10 x 1.90 x 1.75 m): disguised vent-shaft lip w/ Kradz chalk arrow, enamel plate, hemp coil & glow-fungus."""
    m = MultiMatMeshBuilder("Fell_KradzHiddenShaftWaymark", FELL_KIMR_UV_SPEC)
    # Disguised turf-and-slate vent-shaft rim collar (dark sunken opening in centre)
    m.add_lathe("fell_drystone", [(0.42, 0.0), (0.98, 0.0), (0.94, 0.44), (0.52, 0.52), (0.42, 0.12), (0.42, 0.0)], n_seg=16, offset=(0.0, 0.0, +0.08))
    m.add_cylinder("awrog_dark_horn", 0.44, 0.44, 0.06, n_seg=14, center=(0.0, 0.08, +0.08))
    # Overhanging turf-capped disguise boulder behind/over the shaft peaking at 1.75 m
    m.add_rock_boulder("fell_drystone", (0.86, 0.78, 0.62), base_y=0.0, cx=-0.06, cz=-0.28, seed=91)
    m.add_rock_boulder("melyn_rind_turf", (0.76, 0.24, 0.54), base_y=1.24, cx=-0.06, cz=-0.26, seed=92)
    # Front Kradz white-chalk directional arrow + turn-tallies boulder slab
    m.add_box("fell_drystone", (0.96, 0.58, 0.22), (-0.18, 0.72, +0.22), rot=_rot_x(-0.18))
    m.add_quad_panel("kradz_chalk_rock", 0.88, 0.50, (-0.18, 0.74, +0.34), rot=_rot_x(-0.18))

    # Scratched pre-Collapse yellow/black enamel warning plate wedged in stones (+X/+Z)
    w_rot = _rot_y(-0.34) @ _rot_x(-0.28)
    m.add_box("rusted_rebar_tin", (0.58, 0.42, 0.03), (+0.58, 0.46, +0.48), rot=w_rot)
    m.add_quad_panel("enamel_shaft_warn", 0.54, 0.38, (+0.57, 0.47, +0.50), rot=w_rot)

    # Coiled hemp descent rope on -X/+Z
    for ri in range(4):
        r_c = 0.22 - ri * 0.025
        m.add_lathe("maud_plaid_hemp", [(r_c - 0.035, 0.0), (r_c + 0.035, 0.0), (r_c + 0.035, 0.055), (r_c - 0.035, 0.055), (r_c - 0.035, 0.0)], n_seg=14, offset=(-0.58, 0.36 + ri * 0.048, +0.46))

    # Bioluminescent cybercyan glow-fungus shelf caps clustered along damp shaft lip
    for fx, fy, fz, fr in [(-0.24, 0.52, +0.52, 0.095), (-0.08, 0.48, +0.56, 0.080), (+0.12, 0.53, +0.54, 0.090), (+0.26, 0.46, +0.46, 0.072), (-0.34, 0.44, +0.42, 0.068)]:
        m.add_cylinder("peeled_larch", 0.016, 0.012, 0.07, n_seg=6, center=(fx, fy - 0.03, fz))
        m.add_sphere("cybercyan_fungus", fr, (fx, fy, fz), n_seg=12, n_rings=6, scale_xyz=(1.25, 0.44, 1.25))
    return _finalize_root(m, 2.10, 1.90, 1.75)


def _add_kimr_awrog_skull(m: MultiMatMeshBuilder, cx: float, cy: float, cz: float, scale: float = 1.0) -> None:
    """Zero-metal carved mammoth/Awrog bull skull + sweeping lyre horns (KIMR.md rule: >= 1.5 m on poles!)."""
    s = scale
    # Cranium, brow ridge & nasal bridge (mammoth_bone)
    m.add_sphere("mammoth_bone", 0.22 * s, (cx, cy + 0.06 * s, cz + 0.04 * s), n_seg=14, n_rings=8, scale_xyz=(0.88, 1.05, 1.22))
    m.add_sphere("mammoth_bone", 0.13 * s, (cx, cy - 0.14 * s, cz + 0.20 * s), n_seg=12, n_rings=7, scale_xyz=(0.68, 0.95, 1.35))
    # Dark orbital sockets
    for sx in (-1.0, +1.0):
        m.add_sphere("awrog_dark_horn", 0.055 * s, (cx + sx * 0.14 * s, cy + 0.08 * s, cz + 0.14 * s), n_seg=8, n_rings=6)
        # Sweeping lyre horns rising high to crown
        pts = [
            (cx + sx * 0.16 * s, cy + 0.14 * s, cz + 0.02 * s),
            (cx + sx * 0.48 * s, cy + 0.22 * s, cz + 0.08 * s),
            (cx + sx * 0.68 * s, cy + 0.44 * s, cz + 0.10 * s),
            (cx + sx * 0.56 * s, cy + 0.62 * s, cz + 0.02 * s),
        ]
        m.add_polyline_taper("awrog_dark_horn", pts, 0.078 * s, 0.014 * s, n_seg=9)


def build_kimr_10_hawrog_skull_pole() -> SceneNodeSpec:
    """10. Kimr_CausewayHawrogSkullPole (1.60 x 1.40 x 4.20 m): ZERO-METAL 4.2 m peeled larch pole w/ Awrog skull at 3.60 m >> 1.5 m."""
    m = MultiMatMeshBuilder("Kimr_CausewayHawrogSkullPole", FELL_KIMR_UV_SPEC)
    # Chaos-megabreccia cairn socket & flat offering slab (zero metal)
    m.add_box("kimr_megabreccia", (1.56, 0.16, 1.36), (0.0, 0.08, 0.0))
    for bi, (bx, bz, rx, ry, rz) in enumerate([(-0.34, -0.18, 0.36, 0.30, 0.34), (0.34, -0.16, 0.34, 0.28, 0.32), (0.0, -0.32, 0.38, 0.34, 0.30), (-0.28, 0.24, 0.28, 0.22, 0.26), (0.30, 0.22, 0.30, 0.24, 0.26)]):
        m.add_rock_boulder("kimr_megabreccia", (rx, ry, rz), base_y=0.14, cx=bx, cz=bz, seed=101 + bi)

    # Tall 4.20 m zero-metal peeled larch pole daubed with red-ochre handprints + sinew lashings
    m.add_cylinder("peeled_larch", 0.135, 0.115, 1.30, n_seg=14, center=(0.0, 0.79, -0.06))
    m.add_cylinder("kimr_ochre_hands", 0.115, 0.095, 1.50, n_seg=14, center=(0.0, 2.19, -0.06))
    m.add_cylinder("peeled_larch", 0.095, 0.078, 0.96, n_seg=14, center=(0.0, 3.42, -0.06))
    # Sinew cross-pegs below skull mount
    m.add_cylinder("peeled_larch", 0.032, 0.032, 0.68, n_seg=8, axis="x", center=(0.0, 3.32, -0.06))

    # Sacred Awrog skull mounted high at y = 3.60 m (>> 1.50 m rule!), lyre horns peaking at 4.20 m
    _add_kimr_awrog_skull(m, 0.0, 3.58, +0.06, scale=1.02)

    # Base offering ledge: Mimbres black-on-white bowl pierced with central kill-hole + dark horn cup
    m.add_box("kimr_megabreccia", (0.78, 0.14, 0.52), (0.0, 0.23, +0.38))
    m.add_lathe("mimbres_pottery", [(0.038, 0.30), (0.14, 0.31), (0.22, 0.44), (0.20, 0.45), (0.12, 0.33), (0.038, 0.32), (0.038, 0.30)], n_seg=16, offset=(-0.16, 0.0, +0.38))
    m.add_cylinder("awrog_dark_horn", 0.018, 0.018, 0.03, n_seg=10, center=(-0.16, 0.315, +0.38))  # dark kill-hole
    m.add_polyline_taper("awrog_dark_horn", [(0.18, 0.30, +0.36), (0.22, 0.44, +0.38), (0.16, 0.54, +0.42)], 0.055, 0.028, n_seg=10)
    return _finalize_root(m, 1.60, 1.40, 4.20)


def build_kimr_11_tapuat_rockart_plinth() -> SceneNodeSpec:
    """11. Kimr_CorridorTapuatRockArtPlinth (2.80 x 1.30 x 2.50 m): chaos-megabreccia boulder w/ 7-ring tapu'at + lyre Awrog, herd row & rubbing stone."""
    m = MultiMatMeshBuilder("Kimr_CorridorTapuatRockArtPlinth", FELL_KIMR_UV_SPEC)
    # Megabreccia base shelf
    m.add_box("kimr_megabreccia", (2.76, 0.18, 1.26), (0.0, 0.09, 0.0))
    # Main split-face chaos-megabreccia rock-art monolith peaking at 2.50 m (rear crown sits cleanly behind +Z slab!)
    m.add_rock_boulder("kimr_megabreccia", (1.12, 1.16, 0.30), base_y=0.16, cx=0.0, cz=-0.26, seed=112, n_seg=14, n_rings=9)
    m.add_box("kimr_megabreccia", (1.96, 1.62, 0.36), (0.0, 1.18, +0.04), rot=_rot_x(-0.05))
    # Crisp painted 7-ring tapu'at labyrinth + lyre Awrog head + herd row panel on +Z face
    m.add_quad_panel("kimr_tapuat_rockart", 1.84, 1.48, (0.0, 1.19, +0.232), rot=_rot_x(-0.05))

    # Flanking ochre-handprint shoulder boulders
    m.add_rock_boulder("kimr_megabreccia", (0.36, 0.56, 0.34), base_y=0.16, cx=-1.08, cz=-0.02, seed=114)
    m.add_box("kimr_megabreccia", (0.44, 0.56, 0.22), (-1.06, 0.56, +0.16), rot=_rot_y(0.18))
    m.add_quad_panel("kimr_ochre_hands", 0.38, 0.48, (-1.04, 0.56, +0.278), rot=_rot_y(0.18))
    m.add_rock_boulder("kimr_megabreccia", (0.36, 0.54, 0.34), base_y=0.16, cx=+1.08, cz=+0.06, seed=115)

    # Polished dark traveller's rubbing-stone worn glossy at foot (+Z) + Mimbres sherd offering
    m.add_sphere("awrog_dark_horn", 0.24, (0.0, 0.28, +0.44), n_seg=16, n_rings=8, scale_xyz=(1.45, 0.62, 0.95))
    m.add_lathe("mimbres_pottery", [(0.0, 0.18), (0.12, 0.18), (0.17, 0.28), (0.0, 0.28)], n_seg=12, offset=(-0.56, 0.0, +0.42))
    return _finalize_root(m, 2.80, 1.30, 2.50)


def build_kimr_12_twosnout_taboo_cairn() -> SceneNodeSpec:
    """12. Kimr_TwoSnoutTabooWarningCairn (1.85 x 1.65 x 2.15 m): chaos-stone & mammoth-rib nogo cairn w/ Twsnawd sign, bone-shards & Melyn cache."""
    m = MultiMatMeshBuilder("Kimr_TwoSnoutTabooWarningCairn", FELL_KIMR_UV_SPEC)
    # Chaos-stone cairn base with shaded front cleft cache for wild Melyn water-melons
    m.add_box("kimr_megabreccia", (1.82, 0.16, 1.62), (0.0, 0.08, 0.0))
    m.add_rock_boulder("kimr_megabreccia", (0.44, 0.46, 0.44), base_y=0.14, cx=-0.46, cz=-0.12, seed=121)
    m.add_rock_boulder("kimr_megabreccia", (0.44, 0.46, 0.44), base_y=0.14, cx=+0.46, cz=-0.12, seed=122)
    m.add_rock_boulder("kimr_megabreccia", (0.52, 0.56, 0.42), base_y=0.14, cx=0.0, cz=-0.32, seed=123)
    # Cleft lintel slab sheltering 4 striped green-and-gold wild Melyn melons
    m.add_box("kimr_megabreccia", (0.98, 0.14, 0.56), (0.0, 0.58, +0.26))
    for mx, mz, mr in [(-0.22, +0.28, 0.13), (0.02, +0.34, 0.14), (0.24, +0.26, 0.12), (-0.08, +0.16, 0.11)]:
        m.add_sphere("melyn_rind_turf", mr, (mx, 0.16 + mr * 0.85, mz), n_seg=12, n_rings=7, scale_xyz=(1.15, 0.88, 1.05))

    # Central tilted slab painted with bifurcated two-trunked Twsnawd taboo warning sign
    t_rot = _rot_x(-0.14)
    m.add_box("kimr_megabreccia", (0.96, 0.78, 0.16), (0.0, 1.12, +0.06), rot=t_rot)
    m.add_quad_panel("kimr_twsnawd_taboo", 0.88, 0.70, (0.0, 1.13, +0.15), rot=t_rot)

    # Two great overarching mammoth ribs crossing above the cairn to 2.15 m
    for sgn in (-1.0, +1.0):
        rib_pts = [
            (sgn * 0.82, 0.16, +0.16),
            (sgn * 0.86, 0.98, +0.08),
            (sgn * 0.56, 1.72, +0.02),
            (-sgn * 0.22, 2.12, -0.02),
        ]
        m.add_polyline_taper("mammoth_bone", rib_pts, 0.068, 0.020, n_seg=9)

    # 5 hung clattering bone-shards suspended from upper rib arch on sinew cords
    for bi, bx in enumerate((-0.44, -0.22, 0.0, +0.22, +0.44)):
        top_y = 1.72 + (0.20 if abs(bx) < 0.25 else 0.0)
        m.add_cylinder("peeled_larch", 0.007, 0.007, 0.22, n_seg=5, center=(bx, top_y - 0.11, +0.04))
        m.add_box("mammoth_bone", (0.045, 0.18 + (bi % 2) * 0.04, 0.022), (bx, top_y - 0.28, +0.04), rot=_rot_y(0.35 * bi))
    return _finalize_root(m, 1.85, 1.65, 2.15)


# ==============================================================================
# 5. GLB EXPORTER & AUTOMATED 100%-PBR VALIDATION DRIVER
# ==============================================================================

def main() -> None:
    print("=== Building Tier 4 Rift/Dalab & Fellgang/Kimr 100%-PBR Trailside Setpiece Kits ===")

    # 1. Rift + Dalab Kit (6 roots)
    rift_roots = [
        build_rift_01_turned_stelae(),
        build_rift_02_coil_wayhalt_sledge(),
        build_rift_03_ley_slot_monolith(),
        build_dalab_04_field_prompt_stele(),
        build_dalab_05_roadside_toll_trilithon(),
        build_dalab_06_reformation_cairn(),
    ]
    r_tris, r_bytes, r_stats = export_pbr_setpieces_glb(
        RIFT_GLB_PATH,
        "RiftDalabTrailsideKit",
        rift_roots,
        RIFT_DALAB_UV_SPEC,
        "Krator Tier 4 build_rift_labyrinth_trailside_kits.py (100% 3-map PBR)",
    )

    # 2. Fellgangs + Kimr Kit (6 roots)
    lab_roots = [
        build_fell_07_lobelia_peace_cairn(),
        build_fell_08_highway_picket_barricade(),
        build_fell_09_kradz_shaft_waymark(),
        build_kimr_10_hawrog_skull_pole(),
        build_kimr_11_tapuat_rockart_plinth(),
        build_kimr_12_twosnout_taboo_cairn(),
    ]
    l_tris, l_bytes, l_stats = export_pbr_setpieces_glb(
        LAB_GLB_PATH,
        "FellgangKimrTrailsideKit",
        lab_roots,
        FELL_KIMR_UV_SPEC,
        "Krator Tier 4 build_rift_labyrinth_trailside_kits.py (100% 3-map PBR, Kimr 0.00 metal)",
    )

    for label, path_p, tris, nbytes, st in [
        ("Rift & Dalab", RIFT_GLB_PATH, r_tris, r_bytes, r_stats),
        ("Fellgang & Kimr", LAB_GLB_PATH, l_tris, l_bytes, l_stats),
    ]:
        gjson = assert_glb_100pct_pbr(path_p)
        mib = nbytes / (1024.0 * 1024.0)
        n_mats = len(gjson.get("materials", []))
        n_prims = sum(len(m.get("primitives", [])) for m in gjson.get("meshes", []))
        print(f"\n--- {label}: {path_p.relative_to(REPO_ROOT).as_posix()} ({tris:,d} tris, {n_prims} prims, {n_mats} 3-map PBR mats, {mib:.3f} MiB) ---")
        assert len(st) == 6, f"Expected 6 roots in {path_p}, got {len(st)}"
        assert mib <= 6.00, f"{path_p} exceeds 6.00 MiB ({mib:.3f} MiB)"
        for i, (nm, rt, bmin, bmax) in enumerate(st, 1):
            sp = bmax - bmin
            print(f"  {i}. {nm:<36} | {rt:>5,d} tris | {sp[0]:.2f} x {sp[2]:.2f} x {sp[1]:.2f} m | y=[{bmin[1]:+.3f}, {bmax[1]:+.3f}]")
            assert abs(bmin[1]) <= 0.005, f"{nm} y_min={bmin[1]}"

    print("\n[OK] All 12 Tier 4 Rift/Dalab & Fellgang/Kimr Trailside Setpieces built & verified 100% 3-map PBR!")


if __name__ == "__main__":
    main()
