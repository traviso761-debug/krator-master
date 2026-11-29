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

import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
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


def _draw_block_glyph(draw: ImageDraw.ImageDraw, ch: str, x: float, y: float, w: float, h: float, col: Any, stroke: int = 4) -> None:
    """Clean procedural 7-segment / geometric monospace & picket block-capital stroke font (zero OS font dependency)."""
    x0, y0, x1, y1 = x, y, x + w, y + h
    xm, ym = 0.5 * (x0 + x1), 0.5 * (y0 + y1)
    L = lambda p0, p1: draw.line([p0, p1], fill=col, width=stroke)
    c = ch.upper()
    if c == " ":
        return
    if c == ".":
        draw.rectangle([xm - stroke, y1 - stroke * 1.5, xm + stroke, y1], fill=col)
    elif c == ":":
        draw.rectangle([xm - stroke, y0 + 0.28 * h, xm + stroke, y0 + 0.28 * h + stroke * 1.4], fill=col)
        draw.rectangle([xm - stroke, y1 - 0.28 * h, xm + stroke, y1 - 0.28 * h + stroke * 1.4], fill=col)
    elif c == "&" or c == "+":
        L((xm, y0 + 0.1 * h), (xm, y1 - 0.1 * h)); L((x0, ym), (x1, ym))
    elif c == "-":
        L((x0, ym), (x1, ym))
    elif c == ">":
        L((x0, y0 + 0.15 * h), (x1, ym)); L((x1, ym), (x0, y1 - 0.15 * h))
    elif c == "_":
        L((x0, y1), (x1, y1))
    elif c == "A":
        L((x0, y1), (x0, y0 + 0.2 * h)); L((x0, y0 + 0.2 * h), (xm, y0)); L((xm, y0), (x1, y0 + 0.2 * h)); L((x1, y0 + 0.2 * h), (x1, y1)); L((x0, ym), (x1, ym))
    elif c == "B":
        L((x0, y0), (x0, y1)); L((x0, y0), (x1 - 0.15 * w, y0)); L((x1 - 0.15 * w, y0), (x1, y0 + 0.25 * h)); L((x1, y0 + 0.25 * h), (x0, ym))
        L((x0, ym), (x1, ym + 0.22 * h)); L((x1, ym + 0.22 * h), (x1 - 0.15 * w, y1)); L((x1 - 0.15 * w, y1), (x0, y1))
    elif c == "C":
        L((x1, y0 + 0.15 * h), (x0 + 0.15 * w, y0)); L((x0 + 0.15 * w, y0), (x0, y0 + 0.2 * h)); L((x0, y0 + 0.2 * h), (x0, y1 - 0.2 * h)); L((x0, y1 - 0.2 * h), (x0 + 0.15 * w, y1)); L((x0 + 0.15 * w, y1), (x1, y1 - 0.15 * h))
    elif c == "D":
        L((x0, y0), (x0, y1)); L((x0, y0), (x1 - 0.2 * w, y0)); L((x1 - 0.2 * w, y0), (x1, ym)); L((x1, ym), (x1 - 0.2 * w, y1)); L((x1 - 0.2 * w, y1), (x0, y1))
    elif c == "E":
        L((x1, y0), (x0, y0)); L((x0, y0), (x0, y1)); L((x0, y1), (x1, y1)); L((x0, ym), (x1 - 0.15 * w, ym))
    elif c == "F":
        L((x1, y0), (x0, y0)); L((x0, y0), (x0, y1)); L((x0, ym), (x1 - 0.15 * w, ym))
    elif c == "G":
        L((x1, y0 + 0.15 * h), (x0, y0)); L((x0, y0), (x0, y1)); L((x0, y1), (x1, y1)); L((x1, y1), (x1, ym)); L((xm, ym), (x1, ym))
    elif c == "H":
        L((x0, y0), (x0, y1)); L((x1, y0), (x1, y1)); L((x0, ym), (x1, ym))
    elif c == "I" or c == "1":
        L((x0 + 0.2 * w, y0), (x1 - 0.2 * w, y0)); L((xm, y0), (xm, y1)); L((x0 + 0.2 * w, y1), (x1 - 0.2 * w, y1))
    elif c == "K":
        L((x0, y0), (x0, y1)); L((x1, y0), (x0, ym)); L((x0, ym), (x1, y1))
    elif c == "L":
        L((x0, y0), (x0, y1)); L((x0, y1), (x1, y1))
    elif c == "M":
        L((x0, y1), (x0, y0)); L((x0, y0), (xm, ym + 0.1 * h)); L((xm, ym + 0.1 * h), (x1, y0)); L((x1, y0), (x1, y1))
    elif c == "N":
        L((x0, y1), (x0, y0)); L((x0, y0), (x1, y1)); L((x1, y1), (x1, y0))
    elif c == "O" or c == "0":
        draw.rectangle([x0, y0, x1, y1], outline=col, width=stroke)
    elif c == "P":
        L((x0, y1), (x0, y0)); L((x0, y0), (x1, y0)); L((x1, y0), (x1, ym)); L((x1, ym), (x0, ym))
    elif c == "R":
        L((x0, y1), (x0, y0)); L((x0, y0), (x1, y0)); L((x1, y0), (x1, ym)); L((x1, ym), (x0, ym)); L((xm, ym), (x1, y1))
    elif c == "S":
        L((x1, y0), (x0, y0)); L((x0, y0), (x0, ym)); L((x0, ym), (x1, ym)); L((x1, ym), (x1, y1)); L((x1, y1), (x0, y1))
    elif c == "T":
        L((x0, y0), (x1, y0)); L((xm, y0), (xm, y1))
    elif c == "U":
        L((x0, y0), (x0, y1)); L((x0, y1), (x1, y1)); L((x1, y1), (x1, y0))
    elif c == "V":
        L((x0, y0), (xm, y1)); L((xm, y1), (x1, y0))
    elif c == "W":
        L((x0, y0), (x0 + 0.22 * w, y1)); L((x0 + 0.22 * w, y1), (xm, ym)); L((xm, ym), (x1 - 0.22 * w, y1)); L((x1 - 0.22 * w, y1), (x1, y0))
    elif c == "Y":
        L((x0, y0), (xm, ym)); L((x1, y0), (xm, ym)); L((xm, ym), (xm, y1))
    else:
        draw.rectangle([x0, y0, x1, y1], outline=col, width=stroke)


def _draw_text_line(draw: ImageDraw.ImageDraw, text: str, x0: float, y0: float, total_w: float, h: float, col: Any, stroke: int = 4) -> None:
    n = max(1, len(text))
    pitch = total_w / n
    gw = pitch * 0.72
    for i, ch in enumerate(text):
        _draw_block_glyph(draw, ch, x0 + i * pitch + 0.14 * pitch, y0, gw, h, col, stroke=stroke)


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
# 2. SHARED PBR TEXTURE ATLAS UTILITIES & SYNTHESIZERS (2x 2048 -> 1024)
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


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.45) -> np.ndarray:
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
    atlas_alb[y0:y0 + 1024, x0:x0 + 1024] = alb[np.ix_(iy, ix)]
    atlas_orm[y0:y0 + 1024, x0:x0 + 1024] = orm[np.ix_(iy, ix)]
    atlas_nrm[y0:y0 + 1024, x0:x0 + 1024] = nrm[np.ix_(iy, ix)]


def _uv_in_quadrant(uv: np.ndarray, qx: int, qy: int, v_min: float = 0.0, v_max: float = 1.0) -> np.ndarray:
    out = np.empty_like(uv, dtype=np.float32)
    u = np.clip(uv[:, 0], 0.0, 1.0)
    v = v_min + np.clip(uv[:, 1], 0.0, 1.0) * (v_max - v_min)
    out[:, 0] = (qx * 1024.0 + 32.0 + u * 960.0) / 2048.0
    out[:, 1] = (qy * 1024.0 + 32.0 + v * 960.0) / 2048.0
    return out


def _encode_jpg(arr: np.ndarray, quality: int = 85, subsampling: int = 1, out_res: int = 1024) -> bytes:
    im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    if out_res != im.width:
        im = im.resize((out_res, out_res), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, optimize=True, subsampling=subsampling)
    return buf.getvalue()


def _load_common_sources(S: int = 960) -> Dict[str, np.ndarray]:
    def _rgb(mat: str, default: float) -> np.ndarray:
        m = _load_lib_map(mat, "albedo.jpg", S)
        return _make_tileable(m) if m is not None else np.full((S, S, 3), default, np.float32)

    def _nrm(mat: str) -> np.ndarray:
        m = _load_lib_map(mat, "normal.jpg", S)
        if m is not None:
            return _make_tileable(m)
        return np.dstack([np.full((S, S), 0.5), np.full((S, S), 0.5), np.ones((S, S))]).astype(np.float32)

    return {
        "basalt_alb": _rgb("stone.basalt.polished", 0.18),
        "basalt_nrm": _nrm("stone.basalt.polished"),
        "tuff_alb": _rgb("stone.tuff.hewn", 0.52),
        "tuff_nrm": _nrm("stone.tuff.hewn"),
        "slate_alb": _rgb("wall.slate.coursed", 0.24),
        "slate_nrm": _nrm("wall.slate.coursed"),
        "moss_alb": _rgb("bark.mossy", 0.30),
        "steel_alb": _rgb("metal.steel.hammered", 0.42),
        "steel_nrm": _nrm("metal.steel.hammered"),
        "planks_alb": _rgb("wood.weathered_brown_planks", 0.38),
        "planks_nrm": _nrm("wood.weathered_brown_planks"),
        "straw_alb": _rgb("straw.plaited", 0.64),
        "straw_nrm": _nrm("straw.plaited"),
        "ivory_alb": _rgb("bone.ivory", 0.82),
        "horn_alb": _rgb("bone.horn", 0.26),
        "horn_nrm": _nrm("bone.horn"),
    }


# ==============================================================================
# 2A. RIFT + DALAB PBR ATLAS SYNTHESIS
# ==============================================================================

RIFT_DALAB_UV_SPEC: Dict[str, Tuple[int, int, int, float, float]] = {
    "rift_basalt": (0, 0, 0, 0.00, 0.46),
    "liz_stele_glyphs": (0, 0, 0, 0.50, 1.00),
    "dalab_andesite": (0, 1, 0, 0.00, 0.46),
    "dalab_prompt_stele": (0, 1, 0, 0.50, 1.00),
    "shang_bronze": (0, 0, 1, 0.00, 0.46),
    "dalab_terracotta": (0, 0, 1, 0.50, 0.74),
    "dalab_turquoise": (0, 0, 1, 0.78, 1.00),
    "rift_salt_crust": (0, 1, 1, 0.00, 0.46),
    "dalab_turf_earth": (0, 1, 1, 0.50, 1.00),
    "weathered_timber": (1, 0, 0, 0.00, 0.48),
    "reed_mat_woven": (1, 0, 0, 0.52, 1.00),
    "hexapod_bone": (1, 1, 0, 0.00, 0.48),
    "oxblood_lacquer": (1, 1, 0, 0.52, 0.76),
    "black_lacquer": (1, 1, 0, 0.80, 1.00),
    "cured_hide": (1, 0, 1, 0.00, 0.48),
    "gourd_amber": (1, 0, 1, 0.52, 1.00),
    "hemp_cord": (1, 1, 1, 0.00, 0.48),
    "cream_trim": (1, 1, 1, 0.52, 1.00),
    "dalab_god_teal": (-1, 0, 0, 0.0, 1.0),
    "bronze_eye_glow": (-1, 0, 0, 0.0, 1.0),
}


def synthesize_rift_dalab_atlases(src: Dict[str, np.ndarray]) -> Tuple[bytes, bytes, bytes, bytes, bytes, bytes]:
    S = 960
    print("[PBR] Synthesizing Rift Lizardmen + Dalab 2048->1024 PBR atlases ...")
    fbm1 = _periodic_fbm(S, [2, 4, 8, 16], [0.45, 0.28, 0.16, 0.11], seed=701)
    fbm2 = _periodic_fbm(S, [3, 6, 12, 24], [0.42, 0.30, 0.18, 0.10], seed=709)
    fbm_fine = _periodic_fbm(S, [8, 16, 32, 48], [0.38, 0.28, 0.20, 0.14], seed=719)
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S

    a0_alb = np.zeros((2048, 2048, 3), np.float32)
    a0_orm = np.zeros((2048, 2048, 3), np.float32)
    a0_nrm = np.zeros((2048, 2048, 3), np.float32)

    # A0 Q0 (0,0): rift_basalt + liz_stele_glyphs (5 base glyphs + leiwen w/ 1 Lie break)
    bs_lum = src["basalt_alb"].mean(axis=-1)
    q0_alb = np.stack([0.11 + 0.08 * bs_lum, 0.14 + 0.09 * bs_lum, 0.13 + 0.09 * bs_lum], axis=-1) * (0.86 + 0.26 * fbm1[..., None])
    q0_rgh = np.clip(0.50 + 0.22 * fbm2, 0.34, 0.82)
    q0_met = np.full((S, S), 0.04, np.float32)
    q0_ao = np.clip(0.92 - 0.20 * fbm_fine, 0.58, 1.0)
    q0_h = 0.24 * fbm1

    r_lz = int(0.50 * S)
    sh_lz = S - r_lz
    lz_img = Image.new("L", (S, sh_lz), 0)
    ldraw = ImageDraw.Draw(lz_img)
    ldraw.rectangle([18, 14, S - 18, sh_lz - 14], outline=215, width=6)
    _draw_leiwen_band(ldraw, 30, 26, S - 30, 108, lie_idx=2, col=240)
    _draw_leiwen_band(ldraw, 30, sh_lz - 108, S - 30, sh_lz - 26, lie_idx=4, col=240)
    for gi in range(5):
        gx = 112.0 + gi * ((S - 224.0) / 4.0)
        _draw_lizard_base_glyph(ldraw, gx, 0.50 * sh_lz, 68.0, gi, col=250)
    lz_etch = np.asarray(lz_img.filter(ImageFilter.GaussianBlur(radius=0.5)), np.float32) / 255.0
    verd_inlay = np.array([0.46, 0.68, 0.52], np.float32)
    q0_alb[r_lz:] = q0_alb[r_lz:] * (1.0 - 0.85 * lz_etch[..., None]) + verd_inlay * (0.85 * lz_etch[..., None])
    q0_rgh[r_lz:] = 0.34 * lz_etch + q0_rgh[r_lz:] * (1.0 - lz_etch)
    q0_met[r_lz:] = 0.04 + 0.62 * lz_etch
    q0_ao[r_lz:] = np.clip(0.94 - 0.35 * lz_etch, 0.52, 1.0)
    q0_h[r_lz:] -= 0.52 * lz_etch
    q0_nrm = _blend_normals(_height_to_normal(q0_h, 2.7), src["basalt_nrm"], 0.42)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 0, np.clip(q0_alb, 0, 1), np.stack([q0_ao, q0_rgh, q0_met], -1), q0_nrm)

    # A0 Q1 (1,0): dalab_andesite + dalab_prompt_stele (Rayed Eye + monospace High-Tongue prompt)
    tf_lum = src["tuff_alb"].mean(axis=-1)
    q1_alb = np.stack([0.48 + 0.16 * (tf_lum - 0.5), 0.46 + 0.15 * (tf_lum - 0.5), 0.43 + 0.14 * (tf_lum - 0.5)], axis=-1)
    q1_rgh = np.clip(0.58 + 0.18 * fbm2, 0.40, 0.84)
    q1_met = np.full((S, S), 0.02, np.float32)
    q1_ao = np.clip(0.94 - 0.18 * fbm_fine, 0.62, 1.0)
    q1_h = 0.22 * fbm1

    r_dp = int(0.50 * S)
    sh_dp = S - r_dp
    dp_col = Image.new("RGB", (S, sh_dp), (166, 70, 44))
    ddraw = ImageDraw.Draw(dp_col)
    ddraw.rectangle([16, 12, S - 16, sh_dp - 12], outline=(238, 226, 200), width=8)
    ddraw.rectangle([34, 28, S - 34, sh_dp - 28], outline=(46, 152, 142), width=5)
    _draw_dalab_rayed_eye(ddraw, S * 0.5, 118.0, 74.0, col=(244, 232, 204), pupil_col=(42, 142, 134))
    # Dark monospace terminal-tablet field with sacred fixed-width prompt
    ddraw.rectangle([56, 212, S - 56, sh_dp - 46], fill=(32, 34, 38), outline=(216, 168, 56), width=4)
    _draw_text_line(ddraw, "PLEASE ANSWER CAREFULLY.", 78, 234, S - 156, 40, (116, 240, 224), stroke=5)
    _draw_text_line(ddraw, "STATE LINEAGE & TOLL:", 78, 300, S - 156, 40, (242, 234, 214), stroke=5)
    _draw_text_line(ddraw, "> TENTH PART DUE HERE_", 78, 366, S - 156, 40, (116, 240, 224), stroke=5)
    dp_arr = np.asarray(dp_col, np.float32) / 255.0
    q1_alb[r_dp:] = dp_arr * (0.92 + 0.12 * fbm_fine[r_dp:, :, None])
    q1_rgh[r_dp:] = 0.38 + 0.14 * fbm2[r_dp:]
    q1_h[r_dp:] = 0.25 * dp_arr.mean(axis=-1)
    q1_nrm = _blend_normals(_height_to_normal(q1_h, 2.6), src["tuff_nrm"], 0.38)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 0, np.clip(q1_alb, 0, 1), np.stack([q1_ao, q1_rgh, q1_met], -1), q1_nrm)

    # A0 Q2 (0,1): shang_bronze + dalab_terracotta + dalab_turquoise
    st_lum = src["steel_alb"].mean(axis=-1)
    patina = np.clip((fbm2 - 0.56) * 3.4, 0.0, 1.0)
    brz_base = np.stack([0.62 + 0.18 * st_lum, 0.48 + 0.15 * st_lum, 0.22 + 0.10 * st_lum], axis=-1)
    verd_col = np.stack([0.24 + 0.12 * fbm1, 0.58 + 0.16 * fbm2, 0.46 + 0.12 * fbm1], axis=-1)
    q2_alb = brz_base * (1.0 - 0.65 * patina[..., None]) + verd_col * (0.65 * patina[..., None])
    q2_rgh = np.clip(0.28 + 0.36 * patina, 0.22, 0.72)
    q2_met = np.clip(0.90 - 0.52 * patina, 0.25, 0.94)
    q2_ao = np.clip(0.94 - 0.20 * fbm_fine, 0.64, 1.0)
    q2_h = 0.18 * st_lum - 0.16 * patina

    r_tc0, r_tc1 = int(0.50 * S), int(0.74 * S)
    fret = ((np.floor(xx * 16.0) + np.floor(yy[r_tc0:r_tc1] * 24.0)) % 2 == 0).astype(np.float32) * 0.10
    q2_alb[r_tc0:r_tc1] = np.stack([0.68 + 0.10 * fbm1[r_tc0:r_tc1] + fret, 0.27 + 0.06 * fbm2[r_tc0:r_tc1], 0.17 + 0.05 * fbm2[r_tc0:r_tc1]], axis=-1)
    q2_rgh[r_tc0:r_tc1] = 0.62
    q2_met[r_tc0:r_tc1] = 0.03
    q2_h[r_tc0:r_tc1] = 0.22 * fbm1[r_tc0:r_tc1] + 0.35 * fret

    r_tq = int(0.78 * S)
    sh_tq = S - r_tq
    tq_img = Image.new("RGB", (S, sh_tq), (42, 146, 138))
    tdraw = ImageDraw.Draw(tq_img)
    tdraw.rectangle([12, 10, S - 12, sh_tq - 10], outline=(218, 170, 58), width=6)
    for k_i in range(4):
        _draw_dalab_rayed_eye(tdraw, 120.0 + k_i * 240.0, 0.5 * sh_tq, 64.0, col=(238, 222, 184), pupil_col=(26, 94, 90))
    tq_arr = np.asarray(tq_img, np.float32) / 255.0
    q2_alb[r_tq:] = tq_arr * (0.90 + 0.15 * fbm_fine[r_tq:, :, None])
    q2_rgh[r_tq:] = 0.26 + 0.12 * fbm2[r_tq:]
    q2_met[r_tq:] = 0.12
    q2_h[r_tq:] = 0.24 * tq_arr.mean(axis=-1)
    q2_nrm = _blend_normals(_height_to_normal(q2_h, 2.5), src["steel_nrm"], 0.35)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 1, np.clip(q2_alb, 0, 1), np.stack([q2_ao, q2_rgh, q2_met], -1), q2_nrm)

    # A0 Q3 (1,1): rift_salt_crust + dalab_turf_earth
    xtal = 0.5 * fbm_fine + 0.5 * fbm1
    q3_alb = np.stack([0.87 + 0.11 * xtal, 0.86 + 0.11 * xtal, 0.82 + 0.12 * xtal], axis=-1)
    q3_rgh = np.clip(0.36 + 0.28 * (1.0 - xtal), 0.24, 0.68)
    q3_met = np.full((S, S), 0.02, np.float32)
    q3_ao = np.clip(0.84 + 0.15 * xtal, 0.65, 1.0)
    q3_h = 0.38 * xtal

    r_te = int(0.50 * S)
    ms_alb = src["moss_alb"][r_te:]
    grass_m = np.clip(0.45 + 0.55 * (fbm1[r_te:] - 0.25), 0.0, 1.0)
    earth_c = np.stack([0.44 + 0.10 * fbm2[r_te:], 0.31 + 0.08 * fbm2[r_te:], 0.20 + 0.06 * fbm2[r_te:]], axis=-1)
    turf_c = 0.5 * ms_alb + 0.5 * np.stack([0.24 + 0.12 * fbm1[r_te:], 0.44 + 0.16 * fbm2[r_te:], 0.16 + 0.08 * fbm1[r_te:]], axis=-1)
    q3_alb[r_te:] = earth_c * (1.0 - grass_m[..., None]) + turf_c * grass_m[..., None]
    q3_rgh[r_te:] = 0.82
    q3_ao[r_te:] = np.clip(0.88 - 0.18 * fbm_fine[r_te:], 0.62, 1.0)
    q3_h[r_te:] = 0.32 * fbm1[r_te:] + 0.18 * fbm_fine[r_te:]
    q3_nrm = _blend_normals(_height_to_normal(q3_h, 2.6), src["tuff_nrm"], 0.38)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 1, np.clip(q3_alb, 0, 1), np.stack([q3_ao, q3_rgh, q3_met], -1), q3_nrm)

    # ATLAS 1: ORGANICS (weathered_timber, reed_mat_woven, hexapod_bone, lacquers, hide, gourd, cord, cream_trim)
    a1_alb = np.zeros((2048, 2048, 3), np.float32)
    a1_orm = np.zeros((2048, 2048, 3), np.float32)
    a1_nrm = np.zeros((2048, 2048, 3), np.float32)

    pl_lum = src["planks_alb"].mean(axis=-1)
    b0_alb = np.stack([0.36 + 0.20 * pl_lum, 0.25 + 0.15 * pl_lum, 0.15 + 0.10 * pl_lum], axis=-1)
    b0_rgh = np.clip(0.58 + 0.18 * (1.0 - pl_lum), 0.42, 0.84)
    b0_met = np.full((S, S), 0.02, np.float32)
    b0_ao = np.clip(0.92 - 0.18 * fbm_fine, 0.64, 1.0)
    b0_h = 0.24 * pl_lum

    r_rm = int(0.52 * S)
    st_w = src["straw_alb"][r_rm:].mean(axis=-1)
    weave = 0.5 + 0.5 * np.sin(TAU * xx * 34.0) * np.sin(TAU * yy[r_rm:] * 30.0)
    b0_alb[r_rm:] = np.stack([0.58 + 0.20 * st_w + 0.07 * weave, 0.49 + 0.17 * st_w + 0.05 * weave, 0.28 + 0.12 * st_w], axis=-1)
    b0_rgh[r_rm:] = np.clip(0.68 + 0.14 * (1.0 - weave), 0.52, 0.88)
    b0_ao[r_rm:] = np.clip(0.76 + 0.22 * weave, 0.56, 1.0)
    b0_h[r_rm:] = 0.36 * weave + 0.14 * st_w
    b0_nrm = _blend_normals(_height_to_normal(b0_h, 2.5), src["planks_nrm"], 0.42)
    b0_nrm[r_rm:] = _blend_normals(_height_to_normal(b0_h[r_rm:], 2.6), src["straw_nrm"][r_rm:], 0.45)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 0, np.clip(b0_alb, 0, 1), np.stack([b0_ao, b0_rgh, b0_met], -1), b0_nrm)

    # A1 Q1 (1,0): hexapod_bone + oxblood_lacquer + black_lacquer
    iv_g = src["ivory_alb"].mean(axis=-1)
    b1_alb = np.stack([0.85 + 0.10 * (iv_g - 0.5), 0.81 + 0.10 * (iv_g - 0.5), 0.70 + 0.09 * (iv_g - 0.5)], axis=-1)
    b1_rgh = np.clip(0.34 + 0.16 * fbm2, 0.24, 0.58)
    b1_met = np.full((S, S), 0.02, np.float32)
    b1_ao = np.full((S, S), 0.94, np.float32)
    b1_h = 0.14 * iv_g
    r_ox0, r_ox1 = int(0.52 * S), int(0.76 * S)
    b1_alb[r_ox0:r_ox1] = np.stack([0.52 + 0.12 * fbm1[r_ox0:r_ox1], 0.11 + 0.04 * fbm2[r_ox0:r_ox1], 0.08 + 0.03 * fbm2[r_ox0:r_ox1]], axis=-1)
    b1_rgh[r_ox0:r_ox1] = 0.18 + 0.08 * fbm2[r_ox0:r_ox1]
    b1_met[r_ox0:r_ox1] = 0.05
    r_bk = int(0.80 * S)
    b1_alb[r_bk:] = np.stack([0.08 + 0.04 * fbm1[r_bk:], 0.08 + 0.04 * fbm1[r_bk:], 0.09 + 0.04 * fbm1[r_bk:]], axis=-1)
    b1_rgh[r_bk:] = 0.16 + 0.08 * fbm2[r_bk:]
    b1_met[r_bk:] = 0.06
    b1_nrm = _blend_normals(_height_to_normal(b1_h, 2.0), src["horn_nrm"], 0.30)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 0, np.clip(b1_alb, 0, 1), np.stack([b1_ao, b1_rgh, b1_met], -1), b1_nrm)

    # A1 Q2 (0,1): cured_hide + gourd_amber
    b2_alb = np.stack([0.48 + 0.14 * fbm1, 0.36 + 0.12 * fbm2, 0.24 + 0.09 * fbm1], axis=-1)
    b2_rgh = np.clip(0.68 + 0.16 * fbm_fine, 0.52, 0.88)
    b2_met = np.full((S, S), 0.01, np.float32)
    b2_ao = np.clip(0.92 - 0.14 * fbm_fine, 0.70, 1.0)
    b2_h = 0.22 * fbm_fine
    r_gd = int(0.52 * S)
    rib = 0.5 + 0.5 * np.sin(TAU * xx * 14.0)
    b2_alb[r_gd:] = np.stack([0.74 + 0.14 * fbm1[r_gd:] + 0.05 * rib, 0.52 + 0.14 * fbm2[r_gd:] + 0.04 * rib, 0.20 + 0.08 * fbm1[r_gd:]], axis=-1)
    b2_rgh[r_gd:] = 0.34 + 0.14 * (1.0 - rib)
    b2_h[r_gd:] = 0.26 * rib
    b2_nrm = _height_to_normal(b2_h, 2.3)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 1, np.clip(b2_alb, 0, 1), np.stack([b2_ao, b2_rgh, b2_met], -1), b2_nrm)

    # A1 Q3 (1,1): hemp_cord + cream_trim
    twist = 0.5 + 0.5 * np.sin(TAU * (xx * 28.0 + yy * 18.0))
    b3_alb = np.stack([0.62 + 0.14 * twist, 0.53 + 0.12 * twist, 0.35 + 0.09 * twist], axis=-1)
    b3_rgh = np.full((S, S), 0.78, np.float32)
    b3_met = np.full((S, S), 0.01, np.float32)
    b3_ao = np.clip(0.76 + 0.22 * twist, 0.58, 1.0)
    b3_h = 0.34 * twist
    r_ct = int(0.52 * S)
    b3_alb[r_ct:] = np.stack([0.88 + 0.07 * (tf_lum[r_ct:] - 0.5), 0.83 + 0.07 * (tf_lum[r_ct:] - 0.5), 0.72 + 0.07 * (tf_lum[r_ct:] - 0.5)], axis=-1)
    b3_rgh[r_ct:] = 0.52
    b3_ao[r_ct:] = 0.94
    b3_h[r_ct:] = 0.14 * tf_lum[r_ct:]
    b3_nrm = _height_to_normal(b3_h, 2.3)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 1, np.clip(b3_alb, 0, 1), np.stack([b3_ao, b3_rgh, b3_met], -1), b3_nrm)

    return (
        _encode_jpg(a0_alb, 85, 1), _encode_jpg(a0_orm, 80, 2), _encode_jpg(a0_nrm, 85, 1),
        _encode_jpg(a1_alb, 85, 1), _encode_jpg(a1_orm, 80, 2), _encode_jpg(a1_nrm, 85, 1),
    )


# ==============================================================================
# 2B. FELLGANGS + KIMR PBR ATLAS SYNTHESIS (KIMR REGIONS = 0.00 METALLIC!)
# ==============================================================================

FELL_KIMR_UV_SPEC: Dict[str, Tuple[int, int, int, float, float]] = {
    "fell_drystone": (0, 0, 0, 0.00, 0.46),
    "fell_picket_sign": (0, 0, 0, 0.50, 1.00),
    "kradz_chalk_rock": (0, 1, 0, 0.00, 0.46),
    "enamel_shaft_warn": (0, 1, 0, 0.50, 1.00),
    "rusted_rebar_tin": (0, 0, 1, 0.00, 0.46),
    "vulcan_tyre": (0, 0, 1, 0.50, 1.00),
    "kimr_megabreccia": (0, 1, 1, 0.00, 0.46),
    "kimr_tapuat_rockart": (0, 1, 1, 0.50, 1.00),
    "peeled_larch": (1, 0, 0, 0.00, 0.46),
    "kimr_ochre_hands": (1, 0, 0, 0.50, 1.00),
    "kimr_twsnawd_taboo": (1, 1, 0, 0.00, 0.46),
    "mimbres_pottery": (1, 1, 0, 0.50, 1.00),
    "mammoth_bone": (1, 0, 1, 0.00, 0.46),
    "awrog_dark_horn": (1, 0, 1, 0.50, 1.00),
    "maud_plaid_hemp": (1, 1, 1, 0.00, 0.46),
    "melyn_rind_turf": (1, 1, 1, 0.50, 1.00),
    "lobelia_blue_bell": (-1, 0, 0, 0.0, 1.0),
    "cybercyan_fungus": (-1, 0, 0, 0.0, 1.0),
}


def synthesize_fell_kimr_atlases(src: Dict[str, np.ndarray]) -> Tuple[bytes, bytes, bytes, bytes, bytes, bytes]:
    S = 960
    print("[PBR] Synthesizing Fellgangs + Kimr (strict zero-metal) 2048->1024 PBR atlases ...")
    fbm1 = _periodic_fbm(S, [2, 4, 8, 16], [0.45, 0.28, 0.16, 0.11], seed=811)
    fbm2 = _periodic_fbm(S, [3, 6, 12, 24], [0.42, 0.30, 0.18, 0.10], seed=823)
    fbm_fine = _periodic_fbm(S, [8, 16, 32, 48], [0.38, 0.28, 0.20, 0.14], seed=829)
    yy = np.arange(S, dtype=np.float32)[:, None] / S
    xx = np.arange(S, dtype=np.float32)[None, :] / S

    a0_alb = np.zeros((2048, 2048, 3), np.float32)
    a0_orm = np.zeros((2048, 2048, 3), np.float32)
    a0_nrm = np.zeros((2048, 2048, 3), np.float32)

    # A0 Q0 (0,0): fell_drystone + fell_picket_sign (NO SKABS / PAY OR GO BACK + STOP shield)
    sl_lum = src["slate_alb"].mean(axis=-1)
    lich = np.clip((fbm1 - 0.58) * 3.6, 0.0, 1.0)
    q0_alb = np.stack([0.28 + 0.14 * sl_lum, 0.30 + 0.14 * sl_lum, 0.32 + 0.14 * sl_lum], axis=-1)
    q0_alb = q0_alb * (1.0 - 0.60 * lich[..., None]) + np.stack([0.32 + 0.10 * fbm2, 0.44 + 0.14 * fbm1, 0.22 + 0.08 * fbm2], axis=-1) * (0.60 * lich[..., None])
    q0_rgh = np.clip(0.68 + 0.18 * fbm2, 0.50, 0.90)
    q0_met = np.full((S, S), 0.02, np.float32)
    q0_ao = np.clip(0.92 - 0.22 * fbm_fine, 0.58, 1.0)
    q0_h = 0.28 * sl_lum

    r_ps = int(0.50 * S)
    sh_ps = S - r_ps
    ps_img = Image.new("RGB", (S, sh_ps), (214, 148, 30))
    pdraw = ImageDraw.Draw(ps_img)
    pdraw.rectangle([14, 12, S - 14, sh_ps - 12], outline=(28, 30, 32), width=10)
    # Red STOP octagon emblem on left + raw Fellgang block-capital picket slogans
    oct_pts = [(135 + 92 * math.cos(k * TAU / 8 + math.pi / 8), 0.5 * sh_ps + 92 * math.sin(k * TAU / 8 + math.pi / 8)) for k in range(8)]
    pdraw.polygon(oct_pts, fill=(176, 34, 28), outline=(242, 238, 228))
    _draw_text_line(pdraw, "STOP", 68, 0.5 * sh_ps - 28, 134, 56, (245, 242, 234), stroke=6)
    _draw_text_line(pdraw, "NO SKABS", 268, 72, S - 310, 118, (24, 24, 26), stroke=10)
    pdraw.line([(262, 226), (S - 38, 226)], fill=(24, 24, 26), width=8)
    _draw_text_line(pdraw, "PAY OR GO BACK", 264, 268, S - 304, 96, (158, 26, 22), stroke=8)
    ps_arr = np.asarray(ps_img, np.float32) / 255.0
    rust_m = np.clip((fbm_fine[r_ps:] - 0.68) * 3.8, 0.0, 1.0)
    q0_alb[r_ps:] = ps_arr * (1.0 - 0.70 * rust_m[..., None]) + np.array([0.36, 0.17, 0.09], np.float32) * (0.70 * rust_m[..., None])
    q0_rgh[r_ps:] = 0.28 * (1.0 - rust_m) + 0.78 * rust_m
    q0_met[r_ps:] = 0.58
    q0_h[r_ps:] = 0.14 * ps_arr.mean(axis=-1) - 0.30 * rust_m
    q0_nrm = _blend_normals(_height_to_normal(q0_h, 2.5), src["slate_nrm"], 0.42)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 0, np.clip(q0_alb, 0, 1), np.stack([q0_ao, q0_rgh, q0_met], -1), q0_nrm)

    # A0 Q1 (1,0): kradz_chalk_rock + enamel_shaft_warn
    bs_lum = src["basalt_alb"].mean(axis=-1)
    q1_alb = np.stack([0.16 + 0.10 * bs_lum, 0.17 + 0.10 * bs_lum, 0.19 + 0.11 * bs_lum], axis=-1)
    q1_rgh = np.clip(0.62 + 0.20 * fbm2, 0.44, 0.88)
    q1_met = np.full((S, S), 0.03, np.float32)
    q1_ao = np.clip(0.92 - 0.20 * fbm_fine, 0.60, 1.0)
    q1_h = 0.26 * fbm1

    r_kr = int(0.46 * S)
    kr_img = Image.new("L", (S, r_kr), 0)
    kdraw = ImageDraw.Draw(kr_img)
    # Bold white-chalk Kradz shaft arrow + 4-bar & slash turn-tallies + safe-vent diamond
    kdraw.line([(110, r_kr // 2), (520, r_kr // 2)], fill=245, width=22)
    kdraw.line([(390, r_kr // 2 - 105), (535, r_kr // 2), (390, r_kr // 2 + 105)], fill=245, width=22)
    for ti in range(4):
        tx = 610 + ti * 52
        kdraw.line([(tx, r_kr // 2 - 90), (tx - 8, r_kr // 2 + 90)], fill=240, width=14)
    kdraw.line([(590, r_kr // 2 + 65), (795, r_kr // 2 - 65)], fill=245, width=15)
    kdraw.polygon([(865, r_kr // 2 - 75), (925, r_kr // 2), (865, r_kr // 2 + 75), (805, r_kr // 2)], outline=235, width=12)
    kr_m = np.asarray(kr_img.filter(ImageFilter.GaussianBlur(radius=1.2)), np.float32) / 255.0 * (0.78 + 0.22 * fbm_fine[:r_kr])
    q1_alb[:r_kr] = q1_alb[:r_kr] * (1.0 - 0.88 * kr_m[..., None]) + np.array([0.92, 0.93, 0.90], np.float32) * (0.88 * kr_m[..., None])
    q1_rgh[:r_kr] = np.clip(q1_rgh[:r_kr] + 0.20 * kr_m, 0.45, 0.95)

    r_ew = int(0.50 * S)
    sh_ew = S - r_ew
    ew_img = Image.new("RGB", (S, sh_ew), (224, 182, 34))
    edraw = ImageDraw.Draw(ew_img)
    for sx_i in range(-sh_ew, S + sh_ew, 96):
        edraw.polygon([(sx_i, 0), (sx_i + 48, 0), (sx_i - 120 + 48, sh_ew), (sx_i - 120, sh_ew)], fill=(28, 28, 30))
    edraw.rectangle([72, 64, S - 72, sh_ew - 64], fill=(228, 188, 38), outline=(24, 24, 26), width=8)
    _draw_text_line(edraw, "VENT SHAFT", 112, 118, S - 224, 110, (24, 24, 26), stroke=9)
    _draw_text_line(edraw, "DEEP DROP", 132, 262, S - 264, 92, (168, 28, 22), stroke=8)
    ew_arr = np.asarray(ew_img, np.float32) / 255.0
    chip = np.clip((fbm1[r_ew:] - 0.62) * 3.5, 0.0, 1.0)
    q1_alb[r_ew:] = ew_arr * (1.0 - 0.72 * chip[..., None]) + np.array([0.32, 0.16, 0.10], np.float32) * (0.72 * chip[..., None])
    q1_rgh[r_ew:] = 0.22 * (1.0 - chip) + 0.80 * chip
    q1_met[r_ew:] = 0.42
    q1_nrm = _blend_normals(_height_to_normal(q1_h, 2.5), src["basalt_nrm"], 0.40)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 0, np.clip(q1_alb, 0, 1), np.stack([q1_ao, q1_rgh, q1_met], -1), q1_nrm)

    # A0 Q2 (0,1): rusted_rebar_tin + vulcan_tyre
    st_lum = src["steel_alb"].mean(axis=-1)
    rust_p = np.clip((fbm1 - 0.48) * 2.8, 0.0, 1.0)
    tin_c = np.stack([0.46 + 0.18 * st_lum, 0.47 + 0.18 * st_lum, 0.49 + 0.18 * st_lum], axis=-1)
    rst_c = np.stack([0.42 + 0.14 * fbm2, 0.20 + 0.08 * fbm1, 0.10 + 0.05 * fbm2], axis=-1)
    q2_alb = tin_c * (1.0 - 0.68 * rust_p[..., None]) + rst_c * (0.68 * rust_p[..., None])
    q2_rgh = np.clip(0.34 + 0.46 * rust_p, 0.28, 0.88)
    q2_met = np.clip(0.84 - 0.54 * rust_p, 0.22, 0.88)
    q2_ao = np.clip(0.92 - 0.20 * fbm_fine, 0.62, 1.0)
    q2_h = 0.24 * st_lum

    r_vt = int(0.50 * S)
    tread = ((np.sin(TAU * xx * 22.0) * np.sin(TAU * yy[r_vt:] * 16.0)) > 0.0).astype(np.float32)
    q2_alb[r_vt:] = np.stack([0.09 + 0.04 * tread + 0.03 * fbm2[r_vt:], 0.09 + 0.04 * tread + 0.03 * fbm2[r_vt:], 0.10 + 0.04 * tread + 0.03 * fbm2[r_vt:]], axis=-1)
    q2_rgh[r_vt:] = 0.86 - 0.08 * tread
    q2_met[r_vt:] = 0.02
    q2_ao[r_vt:] = 0.68 + 0.28 * tread
    q2_h[r_vt:] = 0.48 * tread
    q2_nrm = _blend_normals(_height_to_normal(q2_h, 2.8), src["steel_nrm"], 0.38)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 0, 1, np.clip(q2_alb, 0, 1), np.stack([q2_ao, q2_rgh, q2_met], -1), q2_nrm)

    # A0 Q3 (1,1): kimr_megabreccia + kimr_tapuat_rockart (STRICT ZERO METAL: metallic = 0.00!)
    tf_lum = src["tuff_alb"].mean(axis=-1)
    clast = np.clip((fbm_fine - 0.56) * 4.5, 0.0, 1.0)
    q3_alb = np.stack([0.56 + 0.18 * (tf_lum - 0.5), 0.37 + 0.14 * (tf_lum - 0.5), 0.25 + 0.10 * (tf_lum - 0.5)], axis=-1)
    q3_alb = q3_alb * (1.0 - 0.45 * clast[..., None]) + np.stack([0.74, 0.66, 0.54], axis=-1)[None, None, :] * (0.45 * clast[..., None])
    q3_rgh = np.clip(0.74 + 0.16 * fbm2, 0.56, 0.94)
    q3_met = np.zeros((S, S), np.float32)  # STRICT ZERO METAL
    q3_ao = np.clip(0.92 - 0.22 * fbm_fine, 0.58, 1.0)
    q3_h = 0.32 * fbm1 + 0.20 * clast

    r_tp = int(0.50 * S)
    sh_tp = S - r_tp
    tp_base = Image.fromarray(np.clip(q3_alb[r_tp:] * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    tdraw = ImageDraw.Draw(tp_base)
    _draw_kimr_tapuat(tdraw, S * 0.36, sh_tp * 0.50, sh_tp * 0.42, (238, 230, 212), (168, 56, 32), (34, 28, 24))
    # Running herd row of Awrog bulls & mammoths on right flank + ochre handprints
    for hi in range(3):
        hx = S * 0.74
        hy = 105.0 + hi * 135.0
        tdraw.ellipse([hx - 48, hy - 22, hx + 42, hy + 24], fill=(164, 54, 30) if hi % 2 == 0 else (36, 30, 26))
        for lx in (-34, -14, 14, 30):
            tdraw.line([(hx + lx, hy + 18), (hx + lx - 4, hy + 54)], fill=(36, 30, 26), width=6)
        tdraw.line([(hx + 36, hy - 14), (hx + 66, hy - 44), (hx + 52, hy - 68)], fill=(238, 230, 212), width=6)
    _draw_ochre_handprint(tdraw, S * 0.88, 92.0, 62.0, (168, 56, 32), tilt=0.18)
    _draw_ochre_handprint(tdraw, S * 0.88, sh_tp - 92.0, 58.0, (238, 230, 212), tilt=-0.15)
    q3_alb[r_tp:] = np.asarray(tp_base, np.float32) / 255.0
    q3_nrm = _blend_normals(_height_to_normal(q3_h, 2.7), src["tuff_nrm"], 0.45)
    _place_quadrant_with_gutter(a0_alb, a0_orm, a0_nrm, 1, 1, np.clip(q3_alb, 0, 1), np.stack([q3_ao, q3_rgh, q3_met], -1), q3_nrm)

    # ATLAS 1: ALL KIMR & ORGANIC REGIONS = 0.00 METALLIC!
    a1_alb = np.zeros((2048, 2048, 3), np.float32)
    a1_orm = np.zeros((2048, 2048, 3), np.float32)
    a1_nrm = np.zeros((2048, 2048, 3), np.float32)

    # A1 Q0 (0,0): peeled_larch + kimr_ochre_hands
    pl_lum = src["planks_alb"].mean(axis=-1)
    b0_alb = np.stack([0.66 + 0.18 * (pl_lum - 0.5), 0.53 + 0.16 * (pl_lum - 0.5), 0.34 + 0.12 * (pl_lum - 0.5)], axis=-1)
    b0_rgh = np.clip(0.56 + 0.18 * (1.0 - pl_lum), 0.42, 0.82)
    b0_met = np.zeros((S, S), np.float32)
    b0_ao = np.clip(0.94 - 0.16 * fbm_fine, 0.68, 1.0)
    b0_h = 0.22 * pl_lum

    r_oh = int(0.50 * S)
    sh_oh = S - r_oh
    oh_img = Image.fromarray(np.clip(b0_alb[r_oh:] * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    odraw = ImageDraw.Draw(oh_img)
    # Ochre rings + 6 human handprints (red ochre & white kaolin)
    odraw.rectangle([0, 28, S, 76], fill=(166, 54, 30))
    odraw.rectangle([0, sh_oh - 76, S, sh_oh - 28], fill=(166, 54, 30))
    for hi in range(6):
        hx = 95.0 + hi * 154.0
        hy = sh_oh * (0.42 if hi % 2 == 0 else 0.58)
        col = (166, 54, 30) if hi % 3 != 2 else (238, 230, 212)
        _draw_ochre_handprint(odraw, hx, hy, 78.0, col, tilt=(-0.22 if hi % 2 else 0.20))
    b0_alb[r_oh:] = np.asarray(oh_img, np.float32) / 255.0
    b0_nrm = _blend_normals(_height_to_normal(b0_h, 2.4), src["planks_nrm"], 0.42)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 0, np.clip(b0_alb, 0, 1), np.stack([b0_ao, b0_rgh, b0_met], -1), b0_nrm)

    # A1 Q1 (1,0): kimr_twsnawd_taboo + mimbres_pottery
    b1_alb = np.stack([0.54 + 0.16 * (tf_lum - 0.5), 0.36 + 0.12 * (tf_lum - 0.5), 0.24 + 0.09 * (tf_lum - 0.5)], axis=-1)
    b1_rgh = np.full((S, S), 0.72, np.float32)
    b1_met = np.zeros((S, S), np.float32)
    b1_ao = np.full((S, S), 0.92, np.float32)
    b1_h = 0.24 * fbm1

    r_tw = int(0.46 * S)
    tw_img = Image.fromarray(np.clip(b1_alb[:r_tw] * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    wdraw = ImageDraw.Draw(tw_img)
    # Kaolin warning field + bifurcated two-trunked Twsnawd (Two-Snout) monster taboo sign + ochre X bar
    wdraw.rectangle([38, 24, S - 38, r_tw - 24], fill=(234, 224, 204), outline=(168, 54, 30), width=14)
    cx_t, cy_t = S * 0.5, r_tw * 0.48
    wdraw.ellipse([cx_t - 110, cy_t - 85, cx_t + 110, cy_t + 65], fill=(34, 28, 24))
    # Two curling bifurcated trunks (Two-Snout) + tusks
    wdraw.line([(cx_t - 45, cy_t + 35), (cx_t - 145, cy_t + 110), (cx_t - 235, cy_t + 65), (cx_t - 210, cy_t + 15)], fill=(34, 28, 24), width=26)
    wdraw.line([(cx_t + 45, cy_t + 35), (cx_t + 145, cy_t + 110), (cx_t + 235, cy_t + 65), (cx_t + 210, cy_t + 15)], fill=(34, 28, 24), width=26)
    wdraw.line([(cx_t - 75, cy_t + 15), (cx_t - 165, cy_t - 45)], fill=(168, 54, 30), width=14)
    wdraw.line([(cx_t + 75, cy_t + 15), (cx_t + 165, cy_t - 45)], fill=(168, 54, 30), width=14)
    # Taboo nogo red-ochre cross-bars at corners
    wdraw.line([(68, 52), (210, 165)], fill=(168, 54, 30), width=16)
    wdraw.line([(210, 52), (68, 165)], fill=(168, 54, 30), width=16)
    wdraw.line([(S - 210, 52), (S - 68, 165)], fill=(168, 54, 30), width=16)
    wdraw.line([(S - 68, 52), (S - 210, 165)], fill=(168, 54, 30), width=16)
    b1_alb[:r_tw] = np.asarray(tw_img, np.float32) / 255.0

    r_mp = int(0.50 * S)
    sh_mp = S - r_mp
    mp_img = Image.new("RGB", (S, sh_mp), (238, 232, 216))
    mdraw = ImageDraw.Draw(mp_img)
    for by in (36, sh_mp - 60):
        mdraw.line([(0, by), (S, by)], fill=(30, 26, 24), width=10)
        mdraw.line([(0, by + 18), (S, by + 18)], fill=(30, 26, 24), width=5)
    # Mimbres stepped-terrace geometric band
    for si in range(6):
        sx0 = si * 160
        pts = [(sx0 + 10, sh_mp // 2 + 70), (sx0 + 10, sh_mp // 2 + 20), (sx0 + 45, sh_mp // 2 + 20),
               (sx0 + 45, sh_mp // 2 - 25), (sx0 + 80, sh_mp // 2 - 25), (sx0 + 80, sh_mp // 2 - 70),
               (sx0 + 145, sh_mp // 2 - 70), (sx0 + 145, sh_mp // 2 + 70)]
        mdraw.polygon(pts, fill=(30, 26, 24))
    b1_alb[r_mp:] = (np.asarray(mp_img, np.float32) / 255.0) * (0.92 + 0.10 * fbm_fine[r_mp:, :, None])
    b1_rgh[r_mp:] = 0.44
    b1_nrm = _height_to_normal(b1_h, 2.2)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 0, np.clip(b1_alb, 0, 1), np.stack([b1_ao, b1_rgh, b1_met], -1), b1_nrm)

    # A1 Q2 (0,1): mammoth_bone + awrog_dark_horn
    iv_g = src["ivory_alb"].mean(axis=-1)
    b2_alb = np.stack([0.86 + 0.10 * (iv_g - 0.5), 0.81 + 0.10 * (iv_g - 0.5), 0.69 + 0.09 * (iv_g - 0.5)], axis=-1)
    b2_rgh = np.clip(0.38 + 0.16 * fbm2, 0.26, 0.62)
    b2_met = np.zeros((S, S), np.float32)
    b2_ao = np.full((S, S), 0.94, np.float32)
    b2_h = 0.16 * iv_g

    r_ah = int(0.50 * S)
    hn_g = src["horn_alb"][r_ah:].mean(axis=-1)
    ridge = 0.5 + 0.5 * np.sin(TAU * yy[r_ah:] * 36.0)
    b2_alb[r_ah:] = np.stack([0.18 + 0.12 * hn_g + 0.04 * ridge, 0.15 + 0.10 * hn_g + 0.03 * ridge, 0.12 + 0.08 * hn_g], axis=-1)
    b2_rgh[r_ah:] = np.clip(0.26 + 0.18 * (1.0 - ridge), 0.18, 0.52)
    b2_h[r_ah:] = 0.28 * ridge
    b2_nrm = _blend_normals(_height_to_normal(b2_h, 2.2), src["horn_nrm"], 0.36)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 0, 1, np.clip(b2_alb, 0, 1), np.stack([b2_ao, b2_rgh, b2_met], -1), b2_nrm)

    # A1 Q3 (1,1): maud_plaid_hemp + melyn_rind_turf
    chk_x = (np.sin(TAU * xx * 12.0) > 0.0).astype(np.float32)
    chk_y = (np.sin(TAU * yy * 12.0) > 0.0).astype(np.float32)
    plaid = 0.5 * (chk_x + chk_y)
    b3_alb = np.stack([0.36 + 0.28 * plaid, 0.30 + 0.16 * plaid, 0.22 + 0.10 * plaid], axis=-1) * (0.86 + 0.20 * fbm_fine[..., None])
    b3_rgh = np.full((S, S), 0.80, np.float32)
    b3_met = np.zeros((S, S), np.float32)
    b3_ao = np.full((S, S), 0.90, np.float32)
    b3_h = 0.24 * fbm_fine

    r_ml = int(0.50 * S)
    stripe = 0.5 + 0.5 * np.sin(TAU * xx * 10.0 + 1.8 * fbm1[r_ml:])
    b3_alb[r_ml:] = np.stack([0.24 + 0.38 * stripe, 0.46 + 0.24 * stripe, 0.16 + 0.08 * stripe], axis=-1)
    b3_rgh[r_ml:] = 0.42 + 0.22 * (1.0 - stripe)
    b3_h[r_ml:] = 0.20 * stripe
    b3_nrm = _height_to_normal(b3_h, 2.2)
    _place_quadrant_with_gutter(a1_alb, a1_orm, a1_nrm, 1, 1, np.clip(b3_alb, 0, 1), np.stack([b3_ao, b3_rgh, b3_met], -1), b3_nrm)

    return (
        _encode_jpg(a0_alb, 85, 1), _encode_jpg(a0_orm, 80, 2), _encode_jpg(a0_nrm, 85, 1),
        _encode_jpg(a1_alb, 85, 1), _encode_jpg(a1_orm, 80, 2), _encode_jpg(a1_nrm, 85, 1),
    )


# ==============================================================================
# 3. PARAMETRIC GEOMETRY KERNEL & MULTI-ROOT GLB EXPORTER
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
    def __init__(self, name: str, uv_spec: Dict[str, Tuple[int, int, int, float, float]]) -> None:
        self.name = name
        self.uv_spec = uv_spec
        self._pos: Dict[str, List[np.ndarray]] = {}
        self._nrm: Dict[str, List[np.ndarray]] = {}
        self._uv: Dict[str, List[np.ndarray]] = {}
        self._idx: Dict[str, List[np.ndarray]] = {}
        self._vcount: Dict[str, int] = {}

    def _mat_of(self, region: str) -> str:
        aid = self.uv_spec[region][0]
        return "mat_atlas_minerals" if aid == 0 else ("mat_atlas_organics" if aid == 1 else f"mat_{region}")

    def add_raw(
        self, region: str, pos: np.ndarray, nrm: np.ndarray, uv01: np.ndarray, idx: np.ndarray,
        rot: Optional[np.ndarray] = None, offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        if len(idx) == 0:
            return
        mat = self._mat_of(region)
        atlas_id, qx, qy, vmin, vmax = self.uv_spec[region]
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

    def add_box(
        self, region: str, size: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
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
        # Note glTF UV V=0 is top of image, V=1 is bottom
        pos = np.array([v for f, _ in faces for v in f], dtype=np.float32)
        nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
        uv = np.tile(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_quad_panel(
        self, region: str, w: float, h: float,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
        double_sided: bool = False,
    ) -> None:
        hw, hh = 0.5 * w, 0.5 * h
        pos = np.array([(-hw, -hh, 0.0), (+hw, -hh, 0.0), (+hw, +hh, 0.0), (-hw, +hh, 0.0)], dtype=np.float32)
        nrm = np.tile(np.array([[0.0, 0.0, 1.0]], dtype=np.float32), (4, 1))
        uv = np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32)
        idx = np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)
        if double_sided:
            self.add_raw(region, pos, -nrm, uv, np.array([0, 2, 1, 0, 3, 2], dtype=np.uint32), rot=rot, offset=center)

    def add_lathe(
        self, region: str, profile_ra: List[Tuple[float, float]], n_seg: int = 20, axis: str = "y",
        smooth_radial: bool = True, theta0: float = 0.0, theta1: float = TAU,
        rot: Optional[np.ndarray] = None, offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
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

        for i in range(n_pts - 1):
            r0, a0 = float(prof[i, 0]), float(prof[i, 1])
            r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
            if r0 < 1e-6 and r1 < 1e-6:
                continue
            v0, v1 = 1.0 - float(s_cum[i] / total_s), 1.0 - float(s_cum[i + 1] / total_s)
            dr_s, da_s = r1 - r0, a1 - a0
            sl = math.hypot(dr_s, da_s)
            if sl < 1e-7:
                continue
            nr, na = da_s / sl, -dr_s / sl
            if axis == "y":
                p_r0 = np.column_stack([r0 * sa, np.full(cols, a0, np.float32), r0 * ca])
                p_r1 = np.column_stack([r1 * sa, np.full(cols, a1, np.float32), r1 * ca])
                n_r0 = np.column_stack([nr * sa, np.full(cols, na, np.float32), nr * ca])
                n_r1 = n_r0.copy()
            elif axis == "x":
                p_r0 = np.column_stack([np.full(cols, a0, np.float32), r0 * ca, r0 * sa])
                p_r1 = np.column_stack([np.full(cols, a1, np.float32), r1 * ca, r1 * sa])
                n_r0 = np.column_stack([np.full(cols, na, np.float32), nr * ca, nr * sa])
                n_r1 = n_r0.copy()
            else:
                p_r0 = np.column_stack([r0 * ca, r0 * sa, np.full(cols, a0, np.float32)])
                p_r1 = np.column_stack([r1 * ca, r1 * sa, np.full(cols, a1, np.float32)])
                n_r0 = np.column_stack([nr * ca, nr * sa, np.full(cols, na, np.float32)])
                n_r1 = n_r0.copy()

            pos = np.vstack([p_r0, p_r1])
            nrm = np.vstack([n_r0, n_r1])
            uv = np.vstack([np.column_stack([u_vals, np.full(cols, v0, np.float32)]), np.column_stack([u_vals, np.full(cols, v1, np.float32)])])
            k = np.arange(cols - 1, dtype=np.uint32)
            tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
            self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)

    def add_cylinder(
        self, region: str, r_bot: float, r_top: float, h: float, n_seg: int = 16, axis: str = "y",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), cap_bot: bool = True, cap_top: bool = True,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, rot=rot, offset=center)

    def add_tube_between(
        self, region: str, p0: Tuple[float, float, float], p1: Tuple[float, float, float],
        r0: float, r1: Optional[float] = None, n_seg: int = 10, caps: bool = True,
    ) -> None:
        a = np.asarray(p0, dtype=np.float32)
        b = np.asarray(p1, dtype=np.float32)
        d = b - a
        ln = float(np.linalg.norm(d))
        if ln < 1e-5:
            return
        self.add_cylinder(region, r0, r0 if r1 is None else r1, ln, n_seg=n_seg, center=tuple(0.5 * (a + b)), cap_bot=caps, cap_top=caps, rot=_basis_from_dir(d))

    def add_polyline_taper(
        self, region: str, pts: List[Tuple[float, float, float]], r_start: float, r_end: float, n_seg: int = 10,
    ) -> None:
        n = len(pts) - 1
        for i in range(n):
            ra = r_start + (r_end - r_start) * (i / n)
            rb = r_start + (r_end - r_start) * ((i + 1) / n)
            self.add_tube_between(region, pts[i], pts[i + 1], ra, rb, n_seg=n_seg, caps=(i == 0 or i == n - 1))

    def add_sphere(
        self, region: str, radius: float, center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        n_seg: int = 16, n_rings: int = 8, scale_xyz: Tuple[float, float, float] = (1.0, 1.0, 1.0),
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
                uvs.append((it / n_seg, 1.0 - ip / n_rings))
        tris = []
        stride = n_seg + 1
        for ip in range(n_rings):
            for it in range(n_seg):
                a = ip * stride + it
                tris.extend([a, a + 1, a + stride + 1, a, a + stride + 1, a + stride])
        self.add_raw(region, np.asarray(verts, np.float32), np.asarray(nrms, np.float32), np.asarray(uvs, np.float32), np.asarray(tris, np.uint32), rot=rot, offset=center)

    def add_rock_boulder(
        self, region: str, radii: Tuple[float, float, float], base_y: float,
        cx: float = 0.0, cz: float = 0.0, seed: int = 1, n_seg: int = 12, n_rings: int = 8,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        rng = np.random.default_rng(seed)
        phis = np.linspace(-0.45 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        rx, ry, rz = radii
        k1 = rng.uniform(0.0, TAU, 3)
        verts = np.zeros(((n_rings + 1) * (n_seg + 1), 3), dtype=np.float32)
        uvs = np.zeros(((n_rings + 1) * (n_seg + 1), 2), dtype=np.float32)
        idx_v = 0
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            t_h = (sp - math.sin(-0.45 * math.pi)) / (1.0 - math.sin(-0.45 * math.pi))
            taper = 1.0 - 0.22 * (t_h ** 1.6)
            for it, th in enumerate(thetas):
                th_w = 0.0 if it == n_seg else float(th)
                ct, st = math.cos(th_w), math.sin(th_w)
                wob = 1.0 + 0.11 * math.cos(2.0 * th_w + float(k1[0])) * cp + 0.07 * math.sin(3.0 * th_w - 2.0 * float(ph) + float(k1[1]))
                px = rx * wob * cp * st * taper
                pz = rz * wob * cp * ct * taper
                py = 0.0 if ip == 0 else 2.0 * ry * t_h
                verts[idx_v] = (px, py, pz)
                uvs[idx_v] = (it / n_seg, 1.0 - ip / n_rings)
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

    def fit_envelope(self, target_w: float, target_d: float, target_h: float) -> None:
        """Grounds y_min = 0.000 m, centres X/Z, and normalizes outer bounds cleanly to target (W, D, H)."""
        all_p = np.vstack([np.vstack(v) for v in self._pos.values()])
        bmin, bmax = all_p.min(axis=0), all_p.max(axis=0)
        cx, cz = 0.5 * (bmin[0] + bmax[0]), 0.5 * (bmin[2] + bmax[2])
        sx = target_w / max(float(bmax[0] - bmin[0]), 1e-4)
        sy = target_h / max(float(bmax[1] - bmin[1]), 1e-4)
        sz = target_d / max(float(bmax[2] - bmin[2]), 1e-4)
        scale = np.array([sx, sy, sz], dtype=np.float32)
        inv_s = np.array([1.0 / sx, 1.0 / sy, 1.0 / sz], dtype=np.float32)
        for mat in self._pos:
            for i in range(len(self._pos[mat])):
                p = self._pos[mat][i]
                p[:, 0] = (p[:, 0] - cx) * scale[0]
                p[:, 1] = (p[:, 1] - bmin[1]) * scale[1]
                p[:, 2] = (p[:, 2] - cz) * scale[2]
                n = self._nrm[mat][i] * inv_s
                nl = np.linalg.norm(n, axis=-1, keepdims=True)
                self._nrm[mat][i] = np.where(nl > 1e-8, n / np.maximum(nl, 1e-8), n)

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
            np.add.at(tan1, i0, sdir); np.add.at(tan1, i1, sdir); np.add.at(tan1, i2, sdir)
            np.add.at(tan2, i0, tdir); np.add.at(tan2, i1, tdir); np.add.at(tan2, i2, tdir)
            t_ortho = tan1 - nrm * np.einsum("ij,ij->i", nrm, tan1)[:, None]
            t_len = np.linalg.norm(t_ortho, axis=-1)
            fallback = np.cross(nrm, np.where(np.abs(nrm[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]).astype(np.float32))
            fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-6)
            t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
            handed = np.where(np.einsum("ij,ij->i", np.cross(nrm, t_unit), tan2) < 0.0, -1.0, 1.0).astype(np.float32)
            tangent = np.column_stack([t_unit, handed]).astype(np.float32)
            out.append({"material": mat, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


def build_convex_box_collider(size: Tuple[float, float, float], y0: float = 0.0) -> Dict[str, np.ndarray]:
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
    pos = np.array([v for f, _ in faces for v in f], dtype=np.float32) + np.array([0.0, cy, 0.0], dtype=np.float32)
    nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
    k = np.arange(6, dtype=np.uint16) * 4
    idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
    return {"pos": pos, "nrm": nrm, "idx": idx}


class SceneNodeSpec:
    def __init__(
        self, name: str, visual: Optional[MultiMatMeshBuilder] = None,
        collider: Optional[Dict[str, np.ndarray]] = None, children: Optional[List["SceneNodeSpec"]] = None,
    ) -> None:
        self.name = name
        self.visual = visual
        self.collider = collider
        self.children = children or []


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
# 5. GLB EXPORTER & VALIDATION DRIVER
# ==============================================================================

def export_kit_glb(
    out_path: Path,
    scene_name: str,
    root_specs: List[SceneNodeSpec],
    atlases_jpg: Tuple[bytes, bytes, bytes, bytes, bytes, bytes],
    extra_materials: List[Dict[str, Any]],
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
        acc: Dict[str, Any] = {"bufferView": bv, "byteOffset": 0, "componentType": comp_type, "count": int(len(arr)), "type": acc_type}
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
    images, textures = [], []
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
            "doubleSided": True,
        }

    materials_list = [_atlas_mat("mat_atlas_minerals", 0), _atlas_mat("mat_atlas_organics", 1)] + extra_materials
    mat_index_map = {m["name"]: i for i, m in enumerate(materials_list)}

    meshes: List[Dict[str, Any]] = []
    nodes: List[Dict[str, Any]] = []
    total_tris = 0
    stats: List[Tuple[str, int, np.ndarray, np.ndarray]] = []

    def _emit_node(spec: SceneNodeSpec, acc_pts: List[np.ndarray]) -> Tuple[int, int]:
        nonlocal total_tris
        node_idx = len(nodes)
        nd: Dict[str, Any] = {"name": spec.name, "translation": [0.0, 0.0, 0.0]}
        nodes.append(nd)
        sub_tris = 0

        if spec.visual is not None:
            prims = spec.visual.compile_primitives()
            g_prims = []
            for p in prims:
                pos, idx = p["pos"], p["idx"]
                acc_pts.append(pos)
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
            meshes.append({"name": f"{spec.name}Mesh", "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm}, "indices": a_idx, "mode": 4}]})
            nd["mesh"] = m_idx

        if spec.children:
            ch_indices = []
            for ch in spec.children:
                ci, ct = _emit_node(ch, acc_pts)
                ch_indices.append(ci)
                sub_tris += ct
            nd["children"] = ch_indices
        return node_idx, sub_tris

    root_indices = []
    for rspec in root_specs:
        pts_list: List[np.ndarray] = []
        r_idx, r_tris = _emit_node(rspec, pts_list)
        root_indices.append(r_idx)
        all_pts = np.vstack(pts_list)
        stats.append((rspec.name, r_tris, all_pts.min(axis=0), all_pts.max(axis=0)))

    gltf_dict = {
        "asset": {"version": "2.0", "generator": "Krator Tier 4 build_rift_labyrinth_trailside_kits.py"},
        "scene": 0,
        "scenes": [{"name": scene_name, "nodes": root_indices}],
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
    total_len = 12 + 8 + len(json_chunk) + 8 + len(bin_blob)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with open(out_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total_len))
        f.write(struct.pack("<II", len(json_chunk), 0x4E4F534A))
        f.write(json_chunk)
        f.write(struct.pack("<II", len(bin_blob), 0x004E4942))
        f.write(bin_blob)
    return total_tris, total_len, stats


def main() -> None:
    print("=== Building Tier 4 Rift/Dalab & Fellgang/Kimr Trailside Setpiece Kits ===")
    src = _load_common_sources(960)

    # 1. Rift + Dalab Kit (6 roots)
    rift_atlases = synthesize_rift_dalab_atlases(src)
    rift_roots = [
        build_rift_01_turned_stelae(),
        build_rift_02_coil_wayhalt_sledge(),
        build_rift_03_ley_slot_monolith(),
        build_dalab_04_field_prompt_stele(),
        build_dalab_05_roadside_toll_trilithon(),
        build_dalab_06_reformation_cairn(),
    ]
    rift_extra_mats = [
        {
            "name": "mat_dalab_god_teal",
            "emissiveFactor": [0.35, 1.35, 1.25],
            "pbrMetallicRoughness": {"baseColorFactor": [0.55, 0.96, 0.92, 1.0], "metallicFactor": 0.05, "roughnessFactor": 0.14},
        },
        {
            "name": "mat_bronze_eye_glow",
            "emissiveFactor": [1.15, 0.72, 0.18],
            "pbrMetallicRoughness": {"baseColorFactor": [0.95, 0.74, 0.28, 1.0], "metallicFactor": 0.35, "roughnessFactor": 0.18},
        },
    ]
    r_tris, r_bytes, r_stats = export_kit_glb(RIFT_GLB_PATH, "RiftDalabTrailsideKit", rift_roots, rift_atlases, rift_extra_mats)

    # 2. Fellgangs + Kimr Kit (6 roots)
    lab_atlases = synthesize_fell_kimr_atlases(src)
    lab_roots = [
        build_fell_07_lobelia_peace_cairn(),
        build_fell_08_highway_picket_barricade(),
        build_fell_09_kradz_shaft_waymark(),
        build_kimr_10_hawrog_skull_pole(),
        build_kimr_11_tapuat_rockart_plinth(),
        build_kimr_12_twosnout_taboo_cairn(),
    ]
    lab_extra_mats = [
        {
            "name": "mat_lobelia_blue_bell",
            "doubleSided": True,
            "emissiveFactor": [0.16, 0.56, 1.48],
            "pbrMetallicRoughness": {"baseColorFactor": [0.22, 0.58, 0.98, 1.0], "metallicFactor": 0.02, "roughnessFactor": 0.22},
        },
        {
            "name": "mat_cybercyan_fungus",
            "doubleSided": True,
            "emissiveFactor": [0.08, 1.28, 1.38],
            "pbrMetallicRoughness": {"baseColorFactor": [0.18, 0.94, 0.98, 1.0], "metallicFactor": 0.02, "roughnessFactor": 0.24},
        },
    ]
    l_tris, l_bytes, l_stats = export_kit_glb(LAB_GLB_PATH, "FellgangKimrTrailsideKit", lab_roots, lab_atlases, lab_extra_mats)

    for label, path_p, tris, nbytes, st in [
        ("Rift & Dalab", RIFT_GLB_PATH, r_tris, r_bytes, r_stats),
        ("Fellgang & Kimr", LAB_GLB_PATH, l_tris, l_bytes, l_stats),
    ]:
        mib = nbytes / (1024.0 * 1024.0)
        print(f"\n--- {label}: {path_p.relative_to(REPO_ROOT).as_posix()} ({tris:,d} tris, {mib:.3f} MiB) ---")
        assert len(st) == 6, f"Expected 6 roots in {path_p}, got {len(st)}"
        assert mib <= 3.50, f"{path_p} exceeds 3.50 MiB ({mib:.3f} MiB)"
        for i, (nm, rt, bmin, bmax) in enumerate(st, 1):
            sp = bmax - bmin
            print(f"  {i}. {nm:<36} | {rt:>5,d} tris | {sp[0]:.2f} x {sp[2]:.2f} x {sp[1]:.2f} m | y=[{bmin[1]:+.3f}, {bmax[1]:+.3f}]")
            assert abs(bmin[1]) <= 0.005, f"{nm} y_min={bmin[1]}"

    print("\n[OK] All 12 Tier 4 Rift/Dalab & Fellgang/Kimr Trailside Setpieces built cleanly!")


if __name__ == "__main__":
    main()
