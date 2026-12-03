#!/usr/bin/env python3
"""
Longsong Monastery Batch 1 & §5 — Focal Hero Centerpieces & 2K/1K PBR Texture Generator
=======================================================================================
Outputs:
  A. 5 PBR Texture / Decal / Map Sets (15 PNGs) in `godot/data/oidong/tex/`:
     1. cataclysm_sand_mandala_{albedo,normal,orm}.png        (2048x2048 RGB — 0 English, pure Xanadui iconography)
     2. krator_world_map_{albedo,emissive,orm}.png            (2048x1024 RGB — canonical Krator landmass + Xanadui + subtle LAT/LON + glowing chapterhouse network)
     3. longsong_decal_xanadui_{albedo,orm,normal}.png        (1024x1024 RGBA albedo + RGB orm/normal — 0 English, Xanadui signage, sutra/Fealty stamps, Vault wards, Yuni compass)
     4. longsong_decal_salvaged_english_{albedo,orm,normal}.png (1024x1024 RGBA albedo + RGB orm/normal — weathered pre-Cataclysm plates + taped Xanadui calibration tags)
     5. longsong_brocade_trim_{albedo,normal,orm}.png         (1024x1024 RGB — Saffron, Crimson & Prismatic 8-Order woven gold-thread cloud/wheel brocade)

  B. 4 Focal Hero Centerpiece `.glb`s in `godot/data/oidong/`:
     1. longsong_procrastinator_wheel.glb  (19.6 x 19.6 x 26.0 m plinth/height, r=9.0m wheel + r=10.6m push-bars, AnimationPlayer clips)
     2. longsong_vault_seals_kit.glb       (multi-root kit: VaultLattice_Intact, VaultLattice_Breached, SealPedestal_Base, SealPlaque_LS001..LS008)
     3. longsong_krator_map_table.glb      (4.80 x 2.80 x 1.25 m, ReliefCraterSlab + 12 exact Pin_* theater markers)
     4. longsong_cham_stage.glb            (9.20 x 9.20 x 2.15 m, CataclysmSandMandala + CataclysmRitualBrazier + ActFlameCore + IncenseSmokePlume + Socket_EmberGlow)

Enforces strict Krator Coordinate & PBR Contracts:
  - +Y up, +Z forward, metres, exact resting floor `min_y = 0.000 m`.
  - Every mesh primitive carries `TEXCOORD_0` UVs, Lengyel `VEC4` `TANGENT`s, and real PBR textures
    (`baseColorTexture` + `metallicRoughnessTexture` + `normalTexture`, zero `COLOR_0` primitives).
  - Globally unique Node3D names across every `.glb`, zero `-convcolonly` colliders under `Pivot_*`,
    and >= 12 cm dynamic clearance everywhere on `Pivot_WheelDrum`.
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
MAT_PAT_DIR = REPO_ROOT / "core" / "materials" / "patterns"
SCALE_MODEL_DATA = REPO_ROOT / "tools" / "scale-model" / "model" / "data"
OIDONG_DIR = REPO_ROOT / "godot" / "data" / "oidong"
OIDONG_TEX_DIR = OIDONG_DIR / "tex"

TAU = 2.0 * math.pi


# ==============================================================================
# 1. CANONICAL XANADUI SOUND-GRID SYLLABARY, ORDER SIGIL & STENCIL VECTOR GLYPHS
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

# Clean stroke-vector font strictly for salvaged pre-Cataclysm plates & subtle map graticule glosses
STENCIL_GLYPHS: Dict[str, List[List[Tuple[float, float]]]] = {
    "A": [[(0.0, 1.0), (0.5, 0.0), (1.0, 1.0)], [(0.2, 0.62), (0.8, 0.62)]],
    "B": [[(0.0, 0.0), (0.0, 1.0)], [(0.0, 0.0), (0.75, 0.0), (0.95, 0.22), (0.75, 0.48), (0.0, 0.48)], [(0.75, 0.48), (1.0, 0.72), (0.78, 1.0), (0.0, 1.0)]],
    "C": [[(0.95, 0.18), (0.72, 0.0), (0.25, 0.0), (0.0, 0.25), (0.0, 0.75), (0.25, 1.0), (0.72, 1.0), (0.95, 0.82)]],
    "D": [[(0.0, 0.0), (0.0, 1.0)], [(0.0, 0.0), (0.68, 0.0), (1.0, 0.28), (1.0, 0.72), (0.68, 1.0), (0.0, 1.0)]],
    "E": [[(0.92, 0.0), (0.0, 0.0), (0.0, 1.0), (0.95, 1.0)], [(0.0, 0.48), (0.72, 0.48)]],
    "F": [[(0.95, 0.0), (0.0, 0.0), (0.0, 1.0)], [(0.0, 0.48), (0.72, 0.48)]],
    "G": [[(0.95, 0.18), (0.72, 0.0), (0.25, 0.0), (0.0, 0.25), (0.0, 0.75), (0.25, 1.0), (0.78, 1.0), (0.98, 0.78), (0.98, 0.52), (0.55, 0.52)]],
    "H": [[(0.0, 0.0), (0.0, 1.0)], [(1.0, 0.0), (1.0, 1.0)], [(0.0, 0.5), (1.0, 0.5)]],
    "I": [[(0.2, 0.0), (0.8, 0.0)], [(0.5, 0.0), (0.5, 1.0)], [(0.2, 1.0), (0.8, 1.0)]],
    "K": [[(0.0, 0.0), (0.0, 1.0)], [(0.95, 0.0), (0.08, 0.52), (0.98, 1.0)]],
    "L": [[(0.0, 0.0), (0.0, 1.0), (0.92, 1.0)]],
    "M": [[(0.0, 1.0), (0.0, 0.0), (0.5, 0.58), (1.0, 0.0), (1.0, 1.0)]],
    "N": [[(0.0, 1.0), (0.0, 0.0), (1.0, 1.0), (1.0, 0.0)]],
    "O": [[(0.25, 0.0), (0.75, 0.0), (1.0, 0.25), (1.0, 0.75), (0.75, 1.0), (0.25, 1.0), (0.0, 0.75), (0.0, 0.25), (0.25, 0.0)]],
    "P": [[(0.0, 1.0), (0.0, 0.0), (0.75, 0.0), (1.0, 0.22), (0.75, 0.50), (0.0, 0.50)]],
    "Q": [[(0.25, 0.0), (0.75, 0.0), (1.0, 0.25), (1.0, 0.75), (0.75, 1.0), (0.25, 1.0), (0.0, 0.75), (0.0, 0.25), (0.25, 0.0)], [(0.58, 0.65), (1.02, 1.04)]],
    "R": [[(0.0, 1.0), (0.0, 0.0), (0.75, 0.0), (0.98, 0.22), (0.75, 0.48), (0.0, 0.48)], [(0.55, 0.48), (1.0, 1.0)]],
    "S": [[(0.95, 0.16), (0.72, 0.0), (0.25, 0.0), (0.02, 0.22), (0.22, 0.46), (0.78, 0.54), (0.98, 0.78), (0.75, 1.0), (0.22, 1.0), (0.0, 0.82)]],
    "T": [[(0.0, 0.0), (1.0, 0.0)], [(0.5, 0.0), (0.5, 1.0)]],
    "U": [[(0.0, 0.0), (0.0, 0.75), (0.25, 1.0), (0.75, 1.0), (1.0, 0.75), (1.0, 0.0)]],
    "V": [[(0.0, 0.0), (0.5, 1.0), (1.0, 0.0)]],
    "W": [[(0.0, 0.0), (0.24, 1.0), (0.5, 0.42), (0.76, 1.0), (1.0, 0.0)]],
    "X": [[(0.0, 0.0), (1.0, 1.0)], [(1.0, 0.0), (0.0, 1.0)]],
    "Y": [[(0.0, 0.0), (0.5, 0.5), (1.0, 0.0)], [(0.5, 0.5), (0.5, 1.0)]],
    "Z": [[(0.0, 0.0), (1.0, 0.0), (0.0, 1.0), (1.0, 1.0)]],
    "0": [[(0.25, 0.0), (0.75, 0.0), (1.0, 0.25), (1.0, 0.75), (0.75, 1.0), (0.25, 1.0), (0.0, 0.75), (0.0, 0.25), (0.25, 0.0)], [(0.15, 0.82), (0.85, 0.18)]],
    "1": [[(0.22, 0.22), (0.52, 0.0), (0.52, 1.0)], [(0.20, 1.0), (0.84, 1.0)]],
    "2": [[(0.05, 0.22), (0.28, 0.0), (0.75, 0.0), (0.98, 0.22), (0.92, 0.46), (0.02, 1.0), (1.0, 1.0)]],
    "3": [[(0.05, 0.16), (0.28, 0.0), (0.75, 0.0), (0.96, 0.22), (0.72, 0.48), (0.38, 0.48)], [(0.72, 0.48), (1.0, 0.74), (0.75, 1.0), (0.25, 1.0), (0.04, 0.82)]],
    "4": [[(0.76, 1.0), (0.76, 0.0), (0.0, 0.68), (1.0, 0.68)]],
    "5": [[(0.95, 0.0), (0.08, 0.0), (0.04, 0.46), (0.75, 0.46), (0.98, 0.70), (0.75, 1.0), (0.22, 1.0), (0.02, 0.82)]],
    "6": [[(0.88, 0.14), (0.68, 0.0), (0.25, 0.0), (0.0, 0.28), (0.0, 0.78), (0.25, 1.0), (0.75, 1.0), (0.98, 0.75), (0.75, 0.48), (0.04, 0.48)]],
    "7": [[(0.0, 0.0), (1.0, 0.0), (0.38, 1.0)]],
    "8": [[(0.25, 0.0), (0.75, 0.0), (0.95, 0.22), (0.75, 0.48), (0.25, 0.48), (0.05, 0.22), (0.25, 0.0)], [(0.25, 0.48), (0.0, 0.74), (0.25, 1.0), (0.75, 1.0), (1.0, 0.74), (0.75, 0.48)]],
    "9": [[(0.96, 0.50), (0.25, 0.50), (0.02, 0.25), (0.25, 0.0), (0.75, 0.0), (1.0, 0.25), (1.0, 0.75), (0.72, 1.0), (0.22, 1.0)]],
    "-": [[(0.12, 0.50), (0.88, 0.50)]],
    "/": [[(0.10, 1.0), (0.90, 0.0)]],
    ":": [[(0.45, 0.25), (0.55, 0.25)], [(0.45, 0.75), (0.55, 0.75)]],
    ".": [[(0.42, 0.92), (0.58, 0.92)]],
    "°": [[(0.30, 0.05), (0.70, 0.05), (0.70, 0.35), (0.30, 0.35), (0.30, 0.05)]],
}


def draw_stencil_english(
    draw: ImageDraw.ImageDraw,
    text: str,
    x: float,
    y: float,
    char_h: float,
    color: Any,
    width: int = 2,
    tracking: float = 0.34,
) -> float:
    """Renders weathered pre-Cataclysm archival stencil lettering (ONLY used where permitted by Script Policy)."""
    char_w = char_h * 0.66
    cx = x
    for ch in text.upper():
        if ch == " ":
            cx += char_w * 0.75
            continue
        strokes = STENCIL_GLYPHS.get(ch)
        if strokes:
            for st in strokes:
                pts = [(cx + px * char_w, y + py * char_h) for px, py in st]
                draw.line(pts, fill=color, width=max(1, width))
        cx += char_w * (1.0 + tracking)
    return cx


def _sample_svg_path(path_str: str, tx: float, ty: float, sc: float, rot_rad: float = 0.0, rcx: float = 0.0, rcy: float = 0.0) -> List[List[Tuple[float, float]]]:
    tokens = re.findall(r"[MLQ]|-?\d+(?:\.\d+)?", path_str)
    strokes: List[List[Tuple[float, float]]] = []
    cur: List[Tuple[float, float]] = []
    i = 0
    cx, cy = 0.0, 0.0
    cr, sr = math.cos(rot_rad), math.sin(rot_rad)

    def _xf(px: float, py: float) -> Tuple[float, float]:
        ux, uy = tx + px * sc, ty + py * sc
        if abs(rot_rad) < 1e-6:
            return (ux, uy)
        dx, dy = ux - rcx, uy - rcy
        return (rcx + dx * cr - dy * sr, rcy + dx * sr + dy * cr)

    while i < len(tokens):
        cmd = tokens[i]
        if cmd == "M":
            if len(cur) >= 2:
                strokes.append(cur)
            cx, cy = float(tokens[i + 1]), float(tokens[i + 2])
            cur = [_xf(cx, cy)]
            i += 3
        elif cmd == "L":
            ex, ey = float(tokens[i + 1]), float(tokens[i + 2])
            cur.append(_xf(ex, ey))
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
                cur.append(_xf(px, py))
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
    color: Any = 255,
    width: int = 3,
    rot_rad: float = 0.0,
) -> None:
    sc = cell_h / 88.0
    entry = next((c for c in XAN_CONS if c[0] == cons_key), XAN_CONS[0])
    base_d = XAN_C[entry[1]]
    rcx, rcy = bx + 28.0 * sc, by + 44.0 * sc
    for nib_i in range(2):
        ox = bx + nib_i * 0.65 * sc
        oy = by - nib_i * 0.65 * sc
        for st in _sample_svg_path(base_d, ox, oy, sc, rot_rad, rcx, rcy):
            draw.line(st, fill=color, width=max(1, width))
        if entry[2]:
            for st in _sample_svg_path(entry[2], ox, oy, sc, rot_rad, rcx, rcy):
                draw.line(st, fill=color, width=max(1, width))
        if vowel and vowel in XAN_VS:
            for st in _sample_svg_path(XAN_VS[vowel], ox, oy, sc, rot_rad, rcx, rcy):
                draw.line(st, fill=color, width=max(1, width))
        elif vowel is None:
            for st in _sample_svg_path("M46 68 L56 80", ox, oy, sc, rot_rad, rcx, rcy):
                draw.line(st, fill=color, width=max(1, width))
    if nasal:
        nx, ny = bx + 36.0 * sc, by + 6.0 * sc
        if abs(rot_rad) >= 1e-6:
            dx, dy = nx - rcx, ny - rcy
            nx = rcx + dx * math.cos(rot_rad) - dy * math.sin(rot_rad)
            ny = rcy + dx * math.sin(rot_rad) + dy * math.cos(rot_rad)
        nr = max(1.5, 3.0 * sc)
        draw.ellipse([nx - nr, ny - nr, nx + nr, ny + nr], fill=color)


def draw_xanadui_word(
    draw: ImageDraw.ImageDraw,
    x: float,
    y: float,
    cell_h: float,
    seed: int,
    n_syl: int,
    color: Any,
    width: int = 3,
    headbar: bool = True,
) -> float:
    rng = np.random.default_rng(seed)
    vows = ["a", "ā", "i", "o", "u", "e", None, "ī"]
    step_x = cell_h * 0.66
    if headbar:
        hy = y + cell_h * (22.0 / 88.0)
        draw.line([(x, hy), (x + n_syl * step_x, hy)], fill=color, width=max(1, width - 1))
    for k in range(n_syl):
        ck = XAN_CONS[int(rng.integers(0, len(XAN_CONS)))][0]
        vw = vows[int(rng.integers(0, len(vows)))]
        nas = bool(rng.integers(0, 5) == 0)
        draw_xanadui_aksara(draw, x + k * step_x, y, cell_h, ck, vowel=vw, nasal=nas, color=color, width=width)
    return x + n_syl * step_x


def draw_order_sigil(
    draw: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    r: float,
    fg: Any,
    bg: Optional[Any] = None,
    width: int = 3,
) -> None:
    """Canonical Longsong Order sigil (settlements/longsong/src/63-ls-signs.js): 8-spoked wheel around an hourglass."""
    if bg is not None:
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=bg)
    r_out = r * 0.88
    r_in = r * 0.60
    draw.ellipse([cx - r_out, cy - r_out, cx + r_out, cy + r_out], outline=fg, width=max(2, width + 1))
    draw.ellipse([cx - r_in, cy - r_in, cx + r_in, cy + r_in], outline=fg, width=max(1, width))
    for i in range(8):
        a = i * TAU / 8.0
        ca, sa = math.cos(a), math.sin(a)
        draw.line([(cx + ca * r_in, cy + sa * r_in), (cx + ca * r_out, cy + sa * r_out)], fill=fg, width=max(1, width))
        pr = max(1.5, r * 0.055)
        mx, my = cx + ca * r * 0.74, cy + sa * r * 0.74
        draw.ellipse([mx - pr, my - pr, mx + pr, my + pr], fill=fg)
    # Central hourglass
    hg = [
        (cx - r * 0.28, cy - r * 0.38),
        (cx + r * 0.28, cy - r * 0.38),
        (cx + r * 0.04, cy),
        (cx + r * 0.28, cy + r * 0.38),
        (cx - r * 0.28, cy + r * 0.38),
        (cx - r * 0.04, cy),
        (cx - r * 0.28, cy - r * 0.38),
    ]
    draw.line(hg, fill=fg, width=max(1, width))
    sand_tri = [(cx - r * 0.18, cy + r * 0.33), (cx + r * 0.18, cy + r * 0.33), (cx, cy + r * 0.10)]
    draw.polygon(sand_tri, fill=fg)


# ==============================================================================
# 2. PBR MATERIAL SAMPLING & NORMAL / ORM UTILITY HELPERS
# ==============================================================================

def _hex(h: str) -> np.ndarray:
    s = h.lstrip("#")
    return np.array([int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16)], dtype=np.float32) / 255.0


def _load_map_rgb(rel_path: str, size_wh: Tuple[int, int]) -> Optional[np.ndarray]:
    base = (MAT_PAT_DIR / rel_path[len("patterns/"):]) if rel_path.startswith("patterns/") else (MAT_LIB_DIR / rel_path)
    for fn in ("albedo.jpg", "albedo.png", "map.jpg", "map.png"):
        p = base / fn
        if p.is_file() and os.path.getsize(p) > 1024:
            with Image.open(p) as im:
                im = im.convert("RGB").resize(size_wh, Image.Resampling.LANCZOS)
                return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _load_map_nrm(rel_path: str, size_wh: Tuple[int, int]) -> Optional[np.ndarray]:
    base = (MAT_PAT_DIR / rel_path[len("patterns/"):]) if rel_path.startswith("patterns/") else (MAT_LIB_DIR / rel_path)
    for fn in ("normal.jpg", "normal.png"):
        p = base / fn
        if p.is_file() and os.path.getsize(p) > 1024:
            with Image.open(p) as im:
                im = im.convert("RGB").resize(size_wh, Image.Resampling.LANCZOS)
                return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _load_map_rgh(rel_path: str, size_wh: Tuple[int, int]) -> Optional[np.ndarray]:
    base = (MAT_PAT_DIR / rel_path[len("patterns/"):]) if rel_path.startswith("patterns/") else (MAT_LIB_DIR / rel_path)
    for fn in ("roughness.png", "roughness.jpg"):
        p = base / fn
        if p.is_file() and os.path.getsize(p) > 1024:
            with Image.open(p) as im:
                im = im.convert("L").resize(size_wh, Image.Resampling.LANCZOS)
                return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _periodic_fbm_2d(h: int, w: int, freqs: List[int], amps: List[float], seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    yy = np.broadcast_to(np.arange(h, dtype=np.float32)[:, None] / float(h), (h, w))
    xx = np.broadcast_to(np.arange(w, dtype=np.float32)[None, :] / float(w), (h, w))
    acc = np.zeros((h, w), dtype=np.float32)
    for f, amp in zip(freqs, amps):
        for _ in range(4):
            kx = int(rng.integers(-f, f + 1))
            ky = int(rng.integers(-f, f + 1))
            if kx == 0 and ky == 0:
                kx = f
            ph = float(rng.uniform(0.0, TAU))
            acc += amp * 0.5 * np.cos(TAU * (kx * xx + ky * yy) + ph)
    mn, mx = float(acc.min()), float(acc.max())
    return (acc - mn) / (mx - mn) if (mx - mn) > 1e-6 else acc


def _height_to_normal(height: np.ndarray, strength: float = 2.6) -> np.ndarray:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx, ny = -dx, -dy
    nz = np.ones_like(height, dtype=np.float32)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    return np.clip(np.stack([nx * inv * 0.5 + 0.5, ny * inv * 0.5 + 0.5, nz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, weight: float = 0.45) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([weight, weight, 1.0], dtype=np.float32)
    rx, ry = b[..., 0] + d[..., 0], b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.25, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _save_png_rgb(path: Path, arr: np.ndarray) -> bytes:
    path.parent.mkdir(parents=True, exist_ok=True)
    im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="PNG", compress_level=6)
    raw = buf.getvalue()
    path.write_bytes(raw)
    return raw


def _save_png_rgba(path: Path, arr: np.ndarray) -> bytes:
    path.parent.mkdir(parents=True, exist_ok=True)
    im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGBA")
    buf = io.BytesIO()
    im.save(buf, format="PNG", compress_level=6)
    raw = buf.getvalue()
    path.write_bytes(raw)
    return raw


def _encode_jpeg_rgb(arr: np.ndarray, quality: int = 88) -> bytes:
    im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, optimize=True, subsampling=1)
    return buf.getvalue()


# ==============================================================================
# 3. SYNTHESIZE ALL 5 LONGSONG 2K/1K TEXTURE & DECAL SETS (15 PNG FILES)
# ==============================================================================

# Exact 12 theater pin coordinates on the 4.10 x 2.05 m ReliefCraterSlab:
THEATER_PINS: List[Tuple[str, float, float, str]] = [
    ("keepwell",       -0.8,  0.2, "#E8A838"),
    ("yuni",            0.1,  0.7, "#2E8BC0"),
    ("qiblai",         -0.4, -0.5, "#D96B27"),
    ("xanadu",         -0.9, -0.7, "#E5B83B"),
    ("white_gills",     0.5,  0.5, "#5CC8B8"),
    ("singing_gjar",    0.4, -0.3, "#B85D8E"),
    ("skywatch",       -1.5, -0.6, "#6CA6E8"),
    ("esper",           0.9,  0.6, "#88C454"),
    ("strongbow",      -0.2, -0.2, "#C84638"),
    ("ys",             -1.6,  0.5, "#42B8D4"),
    ("dalab",           1.4, -0.2, "#D49B38"),
    ("rift_lizardmen",  1.5,  0.8, "#3CC878"),
]
MAP_SLAB_W = 4.10
MAP_SLAB_D = 2.05


def build_01_cataclysm_sand_mandala() -> Dict[str, np.ndarray]:
    """
    2048x2048 Cataclysm Sand-Mandala PBR Set (0 English — pure Xanadui Sound-Grid & sacred geometry):
      - Outer ring: Shattered Firmament (fractured celestial vault arcs, falling star-shards, 64 lotus petals)
      - Cardinal torana palace gates (N, S, E, W)
      - 8 Containment Seals ring (7 warded obsidian/lapis/vermilion seals + 8th open bone-white sand seal)
      - Lesser Throne inner ring & central 8-spoked wheel in vermilion, saffron, lapis, turquoise, bone-white sand.
    """
    S = 2048
    print("[TEX 1/5] Generating 2048x2048 cataclysm_sand_mandala_{albedo,normal,orm}.png ...")

    sand_lib = _load_map_rgb("ground.sand.dune", (512, 512))
    slate_lib = _load_map_rgb("stone.basalt.polished", (512, 512))
    sand_tile = np.tile(sand_lib, (4, 4, 1)) if sand_lib is not None else np.full((S, S, 3), 0.75, np.float32)
    slate_tile = np.tile(slate_lib, (4, 4, 1)) if slate_lib is not None else np.full((S, S, 3), 0.22, np.float32)

    rng = np.random.default_rng(20261202)
    grain_fine = rng.normal(0.0, 1.0, size=(S, S)).astype(np.float32)
    grain_med = _periodic_fbm_2d(S, S, [8, 19, 41], [0.45, 0.35, 0.20], seed=71)

    # Vectorized polar grid
    c = (S - 1) * 0.5
    yy = np.broadcast_to((np.arange(S, dtype=np.float32)[:, None] - c) / c, (S, S))
    xx = np.broadcast_to((np.arange(S, dtype=np.float32)[None, :] - c) / c, (S, S))
    rr = np.hypot(xx, yy)
    ang = np.arctan2(yy, xx)

    # Color canvas via high-res PIL sacred geometry + radial numpy rings
    img = Image.new("RGB", (S, S), (34, 36, 42))
    drw = ImageDraw.Draw(img)
    h_img = Image.new("L", (S, S), 40)
    hdrw = ImageDraw.Draw(h_img)

    VERMILION = (202, 50, 34)
    SAFFRON = (232, 166, 38)
    LAPIS = (30, 68, 142)
    TURQUOISE = (38, 152, 158)
    BONE_SAND = (242, 234, 214)
    SLATE_DARK = (32, 34, 40)
    GOLD_SAND = (224, 184, 78)

    def _disc(r_norm: float, fill_c: Tuple[int, int, int], h_val: int, outline_c: Optional[Tuple[int, int, int]] = None, w: int = 4) -> None:
        rp = r_norm * c
        drw.ellipse([c - rp, c - rp, c + rp, c + rp], fill=fill_c, outline=outline_c, width=w)
        hdrw.ellipse([c - rp, c - rp, c + rp, c + rp], fill=h_val, outline=min(255, h_val + 45) if outline_c else None, width=w)

    # Base slate curb (r = 0.94..1.00) & concentric mandala sand beds
    _disc(0.985, (48, 50, 58), 85, outline_c=GOLD_SAND, w=8)
    _disc(0.945, LAPIS, 145, outline_c=BONE_SAND, w=6)

    # 1. Outer Ring of the Shattered Firmament (r = 0.80..0.94): fractured sky-vault segments & star shards
    for k in range(32):
        a0 = k * TAU / 32.0
        a1 = (k + 0.82) * TAU / 32.0
        am = 0.5 * (a0 + a1)
        r_in_s, r_out_s = 0.815 * c, 0.925 * c
        pts = [
            (c + math.cos(a0) * r_in_s, c + math.sin(a0) * r_in_s),
            (c + math.cos(a0 + 0.02) * r_out_s, c + math.sin(a0 + 0.02) * r_out_s),
            (c + math.cos(am) * (r_out_s + (14 if k % 3 == 0 else -10)), c + math.sin(am) * (r_out_s + (14 if k % 3 == 0 else -10))),
            (c + math.cos(a1 - 0.02) * r_out_s, c + math.sin(a1 - 0.02) * r_out_s),
            (c + math.cos(a1) * r_in_s, c + math.sin(a1) * r_in_s),
        ]
        shard_col = VERMILION if k % 4 == 0 else (SAFFRON if k % 4 == 2 else (24, 48, 108))
        drw.polygon(pts, fill=shard_col, outline=BONE_SAND)
        hdrw.polygon(pts, fill=185, outline=225)
        # Jagged firmament lightning/fracture crack
        f_pts = [
            (c + math.cos(am - 0.03) * (r_in_s + 8), c + math.sin(am - 0.03) * (r_in_s + 8)),
            (c + math.cos(am + 0.02) * (0.5 * (r_in_s + r_out_s)), c + math.sin(am + 0.02) * (0.5 * (r_in_s + r_out_s))),
            (c + math.cos(am - 0.01) * (r_out_s - 8), c + math.sin(am - 0.01) * (r_out_s - 8)),
        ]
        drw.line(f_pts, fill=BONE_SAND, width=3)
        hdrw.line(f_pts, fill=240, width=3)

    # 64 Lotus Petals ring (r = 0.72..0.81)
    _disc(0.805, SLATE_DARK, 110, outline_c=SAFFRON, w=5)
    for k in range(64):
        a0 = k * TAU / 64.0
        am = (k + 0.5) * TAU / 64.0
        a1 = (k + 1.0) * TAU / 64.0
        ri, ro = 0.725 * c, 0.798 * c
        petal = [
            (c + math.cos(a0) * ri, c + math.sin(a0) * ri),
            (c + math.cos(am - 0.018) * (ro - 14), c + math.sin(am - 0.018) * (ro - 14)),
            (c + math.cos(am) * ro, c + math.sin(am) * ro),
            (c + math.cos(am + 0.018) * (ro - 14), c + math.sin(am + 0.018) * (ro - 14)),
            (c + math.cos(a1) * ri, c + math.sin(a1) * ri),
        ]
        pcol = SAFFRON if k % 2 == 0 else VERMILION
        drw.polygon(petal, fill=pcol, outline=BONE_SAND)
        hdrw.polygon(petal, fill=195, outline=230)

    # Palace Mandala Square & 4 Cardinal Torana Gates (r = 0.72)
    _disc(0.722, (28, 54, 112), 130, outline_c=BONE_SAND, w=6)
    sq_half = 0.485 * c
    for pad, col_sq, hv in [(28, BONE_SAND, 210), (18, VERMILION, 195), (8, SAFFRON, 205), (0, SLATE_DARK, 125)]:
        s0 = sq_half + pad
        drw.rectangle([c - s0, c - s0, c + s0, c + s0], fill=col_sq, outline=GOLD_SAND, width=3)
        hdrw.rectangle([c - s0, c - s0, c + s0, c + s0], fill=hv, outline=235, width=3)

    # 4 Cardinal Torana T-Gates (N, S, E, W)
    for g_ang in (0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi):
        ca, sa = math.cos(g_ang), math.sin(g_ang)
        tx, ty = -sa, ca
        for w_mul, d0, d1, fcol in [(0.11, 0.48, 0.62, SAFFRON), (0.19, 0.58, 0.68, VERMILION), (0.14, 0.68, 0.71, BONE_SAND)]:
            hw = w_mul * c
            r0, r1 = d0 * c, d1 * c
            g_pts = [
                (c + ca * r0 - tx * hw, c + sa * r0 - ty * hw),
                (c + ca * r1 - tx * hw, c + sa * r1 - ty * hw),
                (c + ca * r1 + tx * hw, c + sa * r1 + ty * hw),
                (c + ca * r0 + tx * hw, c + sa * r0 + ty * hw),
            ]
            drw.polygon(g_pts, fill=fcol, outline=BONE_SAND)
            hdrw.polygon(g_pts, fill=208, outline=240)

    # 2. Ring of 8 Containment Seals (r_center = 0.46, 7 sealed + 8th open/unwritten bone-white sand!)
    _disc(0.465, LAPIS, 145, outline_c=GOLD_SAND, w=6)
    _disc(0.305, VERMILION, 165, outline_c=BONE_SAND, w=6)
    vows = ["a", "ā", "i", "o", "u", "e", "ī", None]
    for s_i in range(8):
        sa_ang = -0.5 * math.pi + s_i * TAU / 8.0
        scx = c + math.cos(sa_ang) * (0.385 * c)
        scy = c + math.sin(sa_ang) * (0.385 * c)
        sr = 0.068 * c
        is_open_eighth = (s_i == 7)
        bg_s = BONE_SAND if is_open_eighth else SLATE_DARK
        rim_s = VERMILION if s_i % 2 == 0 else SAFFRON
        drw.ellipse([scx - sr, scy - sr, scx + sr, scy + sr], fill=bg_s, outline=rim_s, width=6)
        hdrw.ellipse([scx - sr, scy - sr, scx + sr, scy + sr], fill=195 if is_open_eighth else 150, outline=238, width=6)
        drw.ellipse([scx - sr * 0.78, scy - sr * 0.78, scx + sr * 0.78, scy + sr * 0.78], outline=TURQUOISE if not is_open_eighth else (160, 146, 120), width=3)
        if not is_open_eighth:
            ck = XAN_CONS[(s_i * 5 + 3) % len(XAN_CONS)][0]
            draw_xanadui_aksara(drw, scx - sr * 0.36, scy - sr * 0.50, sr * 1.05, ck, vowel=vows[s_i], nasal=True, color=SAFFRON, width=5)
            draw_xanadui_aksara(hdrw, scx - sr * 0.36, scy - sr * 0.50, sr * 1.05, ck, vowel=vows[s_i], nasal=True, color=248, width=5)

    # 3. Lesser Throne Ring (r = 0.19..0.30): concentric stepped mountain-throne chevrons & Xanadui mantra ring
    for k in range(24):
        a = k * TAU / 24.0
        gx = c + math.cos(a) * (0.252 * c)
        gy = c + math.sin(a) * (0.252 * c)
        ck = XAN_CONS[(k * 3 + 1) % len(XAN_CONS)][0]
        draw_xanadui_aksara(drw, gx - 20, gy - 28, 56.0, ck, vowel=vows[k % 8], color=BONE_SAND, width=3, rot_rad=a + 0.5 * math.pi)
        draw_xanadui_aksara(hdrw, gx - 20, gy - 28, 56.0, ck, vowel=vows[k % 8], color=242, width=3, rot_rad=a + 0.5 * math.pi)

    _disc(0.195, TURQUOISE, 175, outline_c=GOLD_SAND, w=6)
    # Lesser Throne 8-pointed vajra/star polygon
    for rot_off, col_st in [(0.0, SAFFRON), (math.pi / 8.0, BONE_SAND)]:
        r_st = 0.175 * c
        pts_st = []
        for p_i in range(16):
            ra = r_st if p_i % 2 == 0 else r_st * 0.64
            pa = rot_off + p_i * TAU / 16.0
            pts_st.append((c + math.cos(pa) * ra, c + math.sin(pa) * ra))
        drw.polygon(pts_st, fill=col_st if rot_off == 0.0 else None, outline=VERMILION, width=4)
        hdrw.polygon(pts_st, fill=210 if rot_off == 0.0 else None, outline=245, width=4)

    # 4. Central 8-Spoked Wheel & Hourglass Heart (r = 0.00..0.125)
    draw_order_sigil(drw, c, c, 0.125 * c, fg=BONE_SAND, bg=LAPIS, width=7)
    draw_order_sigil(hdrw, c, c, 0.125 * c, fg=252, bg=165, width=7)

    # Convert to float PBR arrays and infuse granular poured-sand micro-relief
    alb_base = np.asarray(img, dtype=np.float32) / 255.0
    h_macro = np.asarray(h_img.filter(ImageFilter.GaussianBlur(radius=1.1)), dtype=np.float32) / 255.0

    is_sand = (rr < 0.945) & (h_macro > 0.52)
    sand_mod = 0.90 + 0.14 * (sand_tile.mean(axis=-1) - 0.5) + 0.065 * grain_fine + 0.05 * (grain_med - 0.5)
    slate_mod = 0.85 + 0.30 * slate_tile.mean(axis=-1)
    mod = np.where(is_sand, sand_mod, slate_mod)
    alb = np.clip(alb_base * mod[..., None], 0.02, 0.98)
    # Outside outer circle (corners of square UV) -> dressed dark slate plinth
    alb = np.where((rr > 0.988)[..., None], slate_tile * 0.55, alb)

    h_total = h_macro * 0.72 + np.where(is_sand, 0.18 * grain_fine + 0.10 * grain_med, 0.08 * grain_med)
    nrm = _height_to_normal(h_total, strength=3.4)

    ao = np.clip(0.76 + 0.24 * h_macro - 0.05 * np.abs(grain_fine), 0.48, 1.0)
    rgh = np.where(is_sand, np.clip(0.84 + 0.06 * grain_fine, 0.72, 0.94), np.clip(0.46 + 0.12 * grain_med, 0.34, 0.68))
    met = np.where((rr > 0.975) & (rr <= 0.988), 0.85, 0.0).astype(np.float32)
    orm = np.stack([ao, rgh, met], axis=-1)

    _save_png_rgb(OIDONG_TEX_DIR / "cataclysm_sand_mandala_albedo.png", alb)
    _save_png_rgb(OIDONG_TEX_DIR / "cataclysm_sand_mandala_normal.png", nrm)
    _save_png_rgb(OIDONG_TEX_DIR / "cataclysm_sand_mandala_orm.png", orm)
    return {"alb": alb, "nrm": nrm, "orm": orm}


def build_02_krator_world_map() -> Dict[str, np.ndarray]:
    """
    2048x1024 Canonical Krator Landmass World-Map Set:
      - Samples real 16-bit Krator continent elevation & Ring Sea / ocean mask from `tools/scale-model/model/data/h.png`
      - Parchment-gold Ring Sea & outer oceans, crisp sepia-ink coastlines, hypsometric relief (Central Throne, Rift, Catch-Bowl)
      - Primary Xanadui Sound-Grid region labels + subtle pre-Cataclysm English graticule/coordinate marks (`LAT / LON`)
      - Glowing chapterhouse radio/trade network & theater reticles in `emissive` aligned 1:1 with the 12 `Pin_*` coordinates!
    """
    W, H = 2048, 1024
    print("[TEX 2/5] Generating 2048x1024 krator_world_map_{albedo,emissive,orm}.png ...")

    parch_lib = _load_map_rgb("paper.parchment", (512, 512))
    parch = np.tile(parch_lib, (2, 4, 1)) if parch_lib is not None else np.full((H, W, 3), 0.84, np.float32)
    fbm = _periodic_fbm_2d(H, W, [3, 7, 15], [0.50, 0.32, 0.18], seed=99)

    # Decode canonical Krator heightmap & water mask (`tools/scale-model/model/data/h.png`, 1821x1723)
    h_png = SCALE_MODEL_DATA / "h.png"
    wl_png = SCALE_MODEL_DATA / "wl.png"
    assert h_png.is_file(), f"Missing canonical scale-model heightmap {h_png}"
    with Image.open(h_png) as im_h:
        im_h_r = im_h.convert("RGB")
        # Fit the 1821x1723 continental crater disk cleanly inside central 1540x940 region of the 2048x1024 ocean chart
        # while spanning wide enough to cover all 12 theater pins cleanly!
        im_fit = im_h_r.resize((1760, 940), Image.Resampling.BILINEAR)
        arr_h = np.asarray(im_fit, dtype=np.int32)
    elev_sub = (((arr_h[..., 0] << 8) | arr_h[..., 1]).astype(np.float32)) / 65535.0
    sea_sub = arr_h[..., 2] > 127
    if wl_png.is_file():
        with Image.open(wl_png) as im_wl:
            arr_wl = np.asarray(im_wl.convert("RGB").resize((1760, 940), Image.Resampling.BILINEAR), dtype=np.int32)
            sea_sub = sea_sub | (arr_wl[..., 2] > 127)

    elev = np.zeros((H, W), dtype=np.float32)
    water = np.ones((H, W), dtype=bool)
    x_off, y_off = (W - 1760) // 2, (H - 940) // 2
    elev[y_off : y_off + 940, x_off : x_off + 1760] = elev_sub
    water[y_off : y_off + 940, x_off : x_off + 1760] = sea_sub
    land = ~water

    # Hillshade from NW for tactile cartographic relief
    gy, gx = np.gradient(elev * 3.8)
    lx, ly, lz = -0.62, -0.58, 0.52
    norm_d = np.sqrt(gx * gx + gy * gy + 1.0)
    shade = np.clip((-gx * lx - gy * ly + lz) / norm_d, 0.15, 1.0)

    # Coastline detection (multi-pixel crisp ink + coastal bathymetric ripples)
    land_f = land.astype(np.float32)
    blur_1 = np.asarray(Image.fromarray((land_f * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(radius=1.4)), np.float32) / 255.0
    blur_6 = np.asarray(Image.fromarray((land_f * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(radius=7.0)), np.float32) / 255.0
    blur_16 = np.asarray(Image.fromarray((land_f * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(radius=18.0)), np.float32) / 255.0
    coast_ink = np.clip(1.0 - np.abs(blur_1 - 0.5) * 4.2, 0.0, 1.0)
    coastal_ripple = water.astype(np.float32) * (0.5 + 0.5 * np.cos(blur_16 * 28.0)) * np.clip(blur_16 * 2.5, 0.0, 1.0)

    # Parchment-gold Ring Sea & oceans + hypsometric landmass tinting
    parch_lum = 0.85 + 0.25 * (parch.mean(axis=-1) - 0.5) + 0.06 * (fbm - 0.5)
    sea_col = np.stack([0.84 * parch_lum, 0.72 * parch_lum, 0.44 * parch_lum], axis=-1)
    sea_col *= (1.0 - 0.10 * coastal_ripple[..., None] - 0.12 * (1.0 - blur_6)[..., None] * 0.25)

    low_land = _hex("#D8C690")
    mid_land = _hex("#B89862")
    high_throne = _hex("#8C5E3C")
    snow_peaks = _hex("#F2ECE0")

    e_norm = np.clip((elev - 0.18) / 0.62, 0.0, 1.0)
    land_col = (
        low_land[None, None, :] * np.clip(1.0 - e_norm * 2.0, 0.0, 1.0)[..., None]
        + mid_land[None, None, :] * np.clip(1.0 - np.abs(e_norm - 0.48) * 2.4, 0.0, 1.0)[..., None]
        + high_throne[None, None, :] * np.clip((e_norm - 0.42) * 2.2, 0.0, 1.0)[..., None] * np.clip(1.0 - (e_norm - 0.80) * 4.0, 0.0, 1.0)[..., None]
        + snow_peaks[None, None, :] * np.clip((e_norm - 0.78) * 4.5, 0.0, 1.0)[..., None]
    )
    w_sum = (
        np.clip(1.0 - e_norm * 2.0, 0.0, 1.0)
        + np.clip(1.0 - np.abs(e_norm - 0.48) * 2.4, 0.0, 1.0)
        + np.clip((e_norm - 0.42) * 2.2, 0.0, 1.0) * np.clip(1.0 - (e_norm - 0.80) * 4.0, 0.0, 1.0)
        + np.clip((e_norm - 0.78) * 4.5, 0.0, 1.0)
    )
    land_col = (land_col / np.maximum(w_sum[..., None], 1e-4)) * (0.68 + 0.46 * shade[..., None]) * parch_lum[..., None]

    alb = np.where(land[..., None], land_col, sea_col)
    ink_sepia = _hex("#231912")
    alb = alb * (1.0 - 0.82 * coast_ink[..., None]) + ink_sepia[None, None, :] * (0.82 * coast_ink[..., None])

    # Overlay cartographic graticule, Xanadui primary region labels, subtle LAT/LON pre-Cataclysm glosses, and emissive radio/trade lines
    ov_img = Image.fromarray(np.clip(np.round(alb * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    odrw = ImageDraw.Draw(ov_img)
    emi_img = Image.new("RGB", (W, H), (0, 0, 0))
    edrw = ImageDraw.Draw(emi_img)
    gilt_mask = Image.new("L", (W, H), 0)
    gdrw = ImageDraw.Draw(gilt_mask)

    INK_C = (38, 26, 18)
    SUBTLE_ENG = (86, 66, 44)
    GILT_C = (212, 168, 68)
    VERM_C = (176, 44, 32)

    # Outer brass-and-ink map border with degree ticks
    odrw.rectangle([14, 14, W - 15, H - 15], outline=INK_C, width=5)
    odrw.rectangle([28, 28, W - 29, H - 29], outline=GILT_C, width=3)
    gdrw.rectangle([28, 28, W - 29, H - 29], outline=220, width=4)

    # Pre-Cataclysm subtle LAT/LON coordinate grid & margin glosses
    lon_labels = ["LON 90°W", "LON 60°W", "LON 30°W", "00° MERIDIAN", "LON 30°E", "LON 60°E", "LON 90°E"]
    for i, gx_px in enumerate(np.linspace(190, W - 190, len(lon_labels)).astype(int)):
        odrw.line([(gx_px, 28), (gx_px, H - 28)], fill=(96, 78, 52), width=1)
        gdrw.line([(gx_px, 28), (gx_px, H - 28)], fill=95, width=1)
        draw_stencil_english(odrw, lon_labels[i], gx_px - 42, 36, 12.0, SUBTLE_ENG, width=1)
        draw_stencil_english(odrw, lon_labels[i], gx_px - 42, H - 48, 12.0, SUBTLE_ENG, width=1)

    lat_labels = ["LAT 45°N", "LAT 20°N", "EQ 00°", "LAT 20°S", "LAT 45°S"]
    for j, gy_px in enumerate(np.linspace(130, H - 130, len(lat_labels)).astype(int)):
        odrw.line([(28, gy_px), (W - 28, gy_px)], fill=(96, 78, 52), width=1)
        gdrw.line([(28, gy_px), (W - 28, gy_px)], fill=95, width=1)
        draw_stencil_english(odrw, lat_labels[j], 40, gy_px - 15, 12.0, SUBTLE_ENG, width=1)
        draw_stencil_english(odrw, lat_labels[j], W - 135, gy_px - 15, 12.0, SUBTLE_ENG, width=1)

    # Compass roses in NW & SE ocean corners + Order sigil cartouche
    for rcx, rcy in [(175, 835), (1870, 190)]:
        draw_order_sigil(odrw, rcx, rcy, 62.0, fg=INK_C, bg=(236, 214, 162), width=3)
        draw_order_sigil(gdrw, rcx, rcy, 62.0, fg=200, bg=0, width=3)

    # Primary Xanadui Sound-Grid region callouts (Central Throne, Ring Sea, Catch-Bowl, Great Rift, Oidong)
    region_callouts = [
        (1010, 470, 44.0, 5, 101, VERM_C, "CENTRAL THRONE"),
        (330,  195, 38.0, 4, 202, INK_C,  "RING SEA"),
        (980,  710, 38.0, 4, 303, INK_C,  "CATCH-BOWL"),
        (1690, 770, 38.0, 5, 404, VERM_C, "GREAT RIFT"),
        (640,  160, 36.0, 4, 505, INK_C,  "OIDONG"),
    ]
    for rx, ry, ch_sz, nsyl, rseed, rcol, eng_gloss in region_callouts:
        draw_xanadui_word(odrw, rx, ry, ch_sz, seed=rseed, n_syl=nsyl, color=rcol, width=3)
        # Subtle smaller weathered pre-Cataclysm coordinate gloss underneath primary Xanadui label
        draw_stencil_english(odrw, eng_gloss, rx + 4, ry + ch_sz * 0.92, 11.0, SUBTLE_ENG, width=1)

    # Map pin helper: converts local (x, z) on the 4.10 x 2.05 m slab to (px, py) on 2048x1024
    def _xz_to_px(lx: float, lz: float) -> Tuple[float, float]:
        u = (lx + 0.5 * MAP_SLAB_W) / MAP_SLAB_W
        v = (lz + 0.5 * MAP_SLAB_D) / MAP_SLAB_D
        return (u * W, v * H)

    # Longsong Monastery hub in Oidong Valley (just east of Xanadu (-0.9, -0.7))
    ls_px, ls_py = _xz_to_px(-0.74, -0.66)

    # Glowing chapterhouse radio & caravan routes in `emissive` + crisp gilt/vermilion lines in `albedo`
    radio_links = [
        ((-0.74, -0.66), (-0.9, -0.7),  (255, 196, 72)),   # Longsong <-> Xanadu
        ((-0.74, -0.66), (-0.4, -0.5),  (255, 180, 64)),   # Longsong <-> Qiblai
        ((-0.4, -0.5),   (-0.2, -0.2),  (255, 168, 58)),   # Qiblai <-> Strongbow
        ((-0.2, -0.2),   (0.4, -0.3),   (245, 160, 62)),   # Strongbow <-> Singing Gjar
        ((-0.74, -0.66), (0.1, 0.7),    (88, 214, 255)),   # Longsong <-> Yuni (Ear radio link!)
        ((-0.74, -0.66), (-1.5, -0.6),  (96, 224, 255)),   # Longsong <-> Skywatch
        ((-1.5, -0.6),   (-1.6, 0.5),   (88, 210, 245)),   # Skywatch <-> Ys
        ((-1.6, 0.5),    (-0.8, 0.2),   (240, 178, 72)),   # Ys <-> Keepwell
        ((-0.8, 0.2),    (0.1, 0.7),    (240, 178, 72)),   # Keepwell <-> Yuni
        ((0.1, 0.7),     (0.5, 0.5),    (110, 232, 220)),  # Yuni <-> White Gills
        ((0.5, 0.5),     (0.9, 0.6),    (140, 235, 150)),  # White Gills <-> Esper
        ((0.4, -0.3),    (1.4, -0.2),   (255, 175, 70)),   # Singing Gjar <-> Dalab
        ((1.4, -0.2),    (0.9, 0.6),    (110, 220, 255)),  # Dalab <-> Esper
        ((1.4, -0.2),    (1.5, 0.8),    (95, 245, 165)),   # Dalab <-> Rift Lizardmen watch
    ]
    for (ax, az), (bx, bz), ecol in radio_links:
        p0 = _xz_to_px(ax, az)
        p1 = _xz_to_px(bx, bz)
        # Slight great-circle arc midpoint
        mx = 0.5 * (p0[0] + p1[0])
        my = 0.5 * (p0[1] + p1[1]) - 0.06 * math.hypot(p1[0] - p0[0], p1[1] - p0[1])
        pts_arc = []
        for s in range(25):
            t = s / 24.0
            omt = 1.0 - t
            pts_arc.append((omt * omt * p0[0] + 2 * omt * t * mx + t * t * p1[0], omt * omt * p0[1] + 2 * omt * t * my + t * t * p1[1]))
        odrw.line(pts_arc, fill=GILT_C, width=3)
        gdrw.line(pts_arc, fill=235, width=4)
        edrw.line(pts_arc, fill=ecol, width=5)

    # Longsong hub + all 12 theater pin reticles & Xanadui micro-labels
    edrw.ellipse([ls_px - 16, ls_py - 16, ls_px + 16, ls_py + 16], outline=(255, 220, 110), fill=(255, 170, 48), width=4)
    odrw.ellipse([ls_px - 14, ls_py - 14, ls_px + 14, ls_py + 14], outline=VERM_C, fill=GILT_C, width=3)

    for idx_p, (pname, px_m, pz_m, phex) in enumerate(THEATER_PINS):
        ux, uy = _xz_to_px(px_m, pz_m)
        pc_rgb = tuple(int(c_v * 255) for c_v in _hex(phex))
        odrw.ellipse([ux - 15, uy - 15, ux + 15, uy + 15], outline=INK_C, fill=GILT_C, width=3)
        odrw.ellipse([ux - 8, uy - 8, ux + 8, uy + 8], fill=VERM_C)
        gdrw.ellipse([ux - 15, uy - 15, ux + 15, uy + 15], fill=245)
        edrw.ellipse([ux - 20, uy - 20, ux + 20, uy + 20], outline=pc_rgb, width=4)
        edrw.ellipse([ux - 9, uy - 9, ux + 9, uy + 9], fill=(255, 240, 195))
        draw_xanadui_word(odrw, ux + 18, uy - 16, 26.0, seed=700 + idx_p * 13, n_syl=3, color=INK_C, width=2)

    alb_final = np.asarray(ov_img, dtype=np.float32) / 255.0
    emi_blur = emi_img.filter(ImageFilter.GaussianBlur(radius=2.2))
    emi_final = np.clip((np.asarray(emi_img, np.float32) * 0.65 + np.asarray(emi_blur, np.float32) * 0.75) / 255.0, 0.0, 1.0)
    gilt_f = np.asarray(gilt_mask, dtype=np.float32) / 255.0

    ao = np.clip(0.88 - 0.18 * coast_ink + 0.08 * shade, 0.55, 1.0)
    rgh = np.clip(np.where(land, 0.44 - 0.14 * gilt_f, 0.32 - 0.10 * gilt_f) + 0.05 * (fbm - 0.5), 0.18, 0.65)
    met = np.clip(gilt_f * 0.88, 0.0, 0.92)
    orm_final = np.stack([ao, rgh, met], axis=-1)
    nrm_final = _height_to_normal(elev * 0.65 + gilt_f * 0.20 - coast_ink * 0.15, strength=2.4)

    _save_png_rgb(OIDONG_TEX_DIR / "krator_world_map_albedo.png", alb_final)
    _save_png_rgb(OIDONG_TEX_DIR / "krator_world_map_emissive.png", emi_final)
    _save_png_rgb(OIDONG_TEX_DIR / "krator_world_map_orm.png", orm_final)
    return {"alb": alb_final, "emi": emi_final, "orm": orm_final, "nrm": nrm_final, "elev": elev}


def build_03_decal_xanadui() -> Dict[str, np.ndarray]:
    """
    1024x1024 RGBA Alpha-Masked Xanadui Signage, Sutra/Fealty Stamps, Vault Seal Wards & Yuni Geomancy Compass Ring (0 English!).
      Q0 (0..512, 0..512): Carved crimson-lacquer & gilt Xanadui monastery signage plaque
      Q1 (512..1024, 0..512): Vermilion & saffron Sutra/Fealty seal stamps on deckle mulberry paper
      Q2 (0..512, 512..1024): Vault containment paper talisman strips + circular burning seal medallion
      Q3 (512..1024, 512..1024): Yuni geomancy bronze-and-nephrite compass ring
    """
    S = 1024
    print("[TEX 3/5] Generating 1024x1024 RGBA longsong_decal_xanadui_{albedo,orm,normal}.png ...")

    rgba_img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    drw = ImageDraw.Draw(rgba_img)
    h_img = Image.new("L", (S, S), 128)
    hdrw = ImageDraw.Draw(h_img)
    m_img = Image.new("L", (S, S), 0)
    mdrw = ImageDraw.Draw(m_img)

    GOLD = (224, 180, 74, 255)
    CRIMSON = (58, 22, 24, 255)
    VERM = (196, 46, 34, 255)
    PAPER = (242, 230, 202, 255)
    INK = (28, 24, 22, 255)
    BLUE_ORD = (42, 86, 152, 255)
    JADE = (58, 128, 108, 255)
    BRONZE = (168, 124, 58, 255)

    # --- Q0 (Top-Left): Monastery Carved Lacquer & Gilt Xanadui Tablet ---
    drw.rounded_rectangle([28, 76, 484, 436], radius=18, fill=CRIMSON, outline=GOLD, width=10)
    drw.rounded_rectangle([44, 92, 468, 420], radius=10, outline=VERM, width=4)
    hdrw.rounded_rectangle([28, 76, 484, 436], radius=18, fill=145, outline=235, width=10)
    mdrw.rounded_rectangle([28, 76, 484, 436], radius=18, fill=0, outline=235, width=10)

    draw_order_sigil(drw, 114, 256, 56.0, fg=GOLD, bg=BLUE_ORD, width=4)
    draw_order_sigil(hdrw, 114, 256, 56.0, fg=245, bg=160, width=4)
    draw_order_sigil(mdrw, 114, 256, 56.0, fg=235, bg=0, width=4)

    draw_xanadui_word(drw, 192, 138, 68.0, seed=11, n_syl=5, color=GOLD, width=4)
    draw_xanadui_word(hdrw, 192, 138, 68.0, seed=11, n_syl=5, color=240, width=4)
    draw_xanadui_word(mdrw, 192, 138, 68.0, seed=11, n_syl=5, color=230, width=4)

    draw_xanadui_word(drw, 192, 266, 54.0, seed=29, n_syl=6, color=PAPER, width=3)
    draw_xanadui_word(hdrw, 192, 266, 54.0, seed=29, n_syl=6, color=215, width=3)

    # --- Q1 (Top-Right): Sutra & Fealty Stamps (Square Cinnabar Seal + Round Saffron Wax Seal) ---
    # Left stamp: Square cinnabar sutra seal
    drw.rounded_rectangle([548, 64, 764, 280], radius=12, fill=PAPER, outline=VERM, width=12)
    drw.rectangle([568, 84, 744, 260], outline=VERM, width=5)
    hdrw.rounded_rectangle([548, 64, 764, 280], radius=12, fill=165, outline=215, width=12)
    for r_i in range(2):
        draw_xanadui_word(drw, 584, 96 + r_i * 76, 62.0, seed=41 + r_i * 7, n_syl=3, color=VERM, width=4)
        draw_xanadui_word(hdrw, 584, 96 + r_i * 76, 62.0, seed=41 + r_i * 7, n_syl=3, color=220, width=4)

    # Right/Lower stamp: Round Fealty wax/lacquer seal
    scx, scy, sr = 884, 344, 112
    drw.ellipse([scx - sr, scy - sr, scx + sr, scy + sr], fill=(178, 38, 28, 255), outline=GOLD, width=7)
    hdrw.ellipse([scx - sr, scy - sr, scx + sr, scy + sr], fill=180, outline=240, width=8)
    mdrw.ellipse([scx - sr, scy - sr, scx + sr, scy + sr], fill=0, outline=220, width=7)
    draw_order_sigil(drw, scx, scy, 78.0, fg=(250, 212, 118, 255), bg=None, width=4)
    draw_order_sigil(hdrw, scx, scy, 78.0, fg=245, bg=None, width=4)

    # --- Q2 (Bottom-Left): Vault Containment Talisman Strip + Glowing Ward Medallion ---
    # Vertical paper talisman seal strip (x = 44..188, y = 544..996)
    drw.rectangle([44, 544, 188, 996], fill=PAPER, outline=VERM, width=6)
    drw.rectangle([44, 544, 188, 566], fill=VERM)
    drw.rectangle([44, 974, 188, 996], fill=VERM)
    hdrw.rectangle([44, 544, 188, 996], fill=175, outline=205, width=6)
    draw_order_sigil(drw, 116, 616, 38.0, fg=PAPER, bg=BLUE_ORD, width=3)
    for k_i in range(5):
        ck = XAN_CONS[(k_i * 7 + 2) % len(XAN_CONS)][0]
        draw_xanadui_aksara(drw, 92, 668 + k_i * 58, 54.0, ck, vowel="o", nasal=(k_i % 2 == 0), color=INK, width=3)
        draw_xanadui_aksara(hdrw, 92, 668 + k_i * 58, 54.0, ck, vowel="o", nasal=(k_i % 2 == 0), color=215, width=3)

    # Circular Vault Containment Medallion (cx=352, cy=770, r=138)
    mcx, mcy, mr = 352, 770, 138
    drw.ellipse([mcx - mr, mcy - mr, mcx + mr, mcy + mr], fill=(32, 28, 34, 255), outline=GOLD, width=9)
    drw.ellipse([mcx - mr * 0.78, mcy - mr * 0.78, mcx + mr * 0.78, mcy + mr * 0.78], outline=(255, 206, 98, 255), width=4)
    hdrw.ellipse([mcx - mr, mcy - mr, mcx + mr, mcy - mr + 2 * mr], fill=155, outline=245, width=9)
    mdrw.ellipse([mcx - mr, mcy - mr, mcx + mr, mcy + mr], fill=185, outline=245, width=9)
    draw_order_sigil(drw, mcx, mcy, 62.0, fg=(255, 224, 128, 255), bg=BLUE_ORD, width=4)
    for k_i in range(8):
        a = k_i * TAU / 8.0
        gx = mcx + math.cos(a) * 98.0
        gy = mcy + math.sin(a) * 98.0
        ck = XAN_CONS[(k_i * 4 + 5) % len(XAN_CONS)][0]
        draw_xanadui_aksara(drw, gx - 16, gy - 22, 42.0, ck, vowel="ā", color=(255, 220, 120, 255), width=3, rot_rad=a + 0.5 * math.pi)
        draw_xanadui_aksara(hdrw, gx - 16, gy - 22, 42.0, ck, vowel="ā", color=248, width=3, rot_rad=a + 0.5 * math.pi)

    # --- Q3 (Bottom-Right): Yuni Geomancy Bronze & Nephrite Compass Ring ---
    gcx, gcy, gr_out, gr_in = 768, 768, 216, 68
    drw.ellipse([gcx - gr_out, gcy - gr_out, gcx + gr_out, gcy + gr_out], fill=BRONZE, outline=GOLD, width=8)
    drw.ellipse([gcx - 164, gcy - 164, gcx + 164, gcy + 164], fill=JADE, outline=GOLD, width=5)
    drw.ellipse([gcx - 116, gcy - 116, gcx + 116, gcy + 116], fill=BRONZE, outline=INK, width=4)
    # Alpha punch-out in center of ring so it reads as an authentic pierced compass ring!
    drw.ellipse([gcx - gr_in, gcy - gr_in, gcx + gr_in, gcy + gr_in], fill=(0, 0, 0, 0), outline=GOLD, width=6)

    hdrw.ellipse([gcx - gr_out, gcy - gr_out, gcx + gr_out, gcy + gr_out], fill=180, outline=242, width=8)
    hdrw.ellipse([gcx - 164, gcy - 164, gcx + 164, gcy + 164], fill=165, outline=232, width=5)
    hdrw.ellipse([gcx - gr_in, gcy - gr_in, gcx + gr_in, gcy + gr_in], fill=128, outline=238, width=6)
    mdrw.ellipse([gcx - gr_out, gcy - gr_out, gcx + gr_out, gcy + gr_out], fill=225)
    mdrw.ellipse([gcx - 164, gcy - 164, gcx + 164, gcy + 164], fill=0, outline=235, width=5)
    mdrw.ellipse([gcx - 116, gcy - 116, gcx + 116, gcy + 116], fill=225)
    mdrw.ellipse([gcx - gr_in, gcy - gr_in, gcx + gr_in, gcy + gr_in], fill=0, outline=235, width=6)

    # 24 Geomantic degree ticks & 8 Xanadui directional trigrams/syllables
    for t_i in range(24):
        a = t_i * TAU / 24.0
        ca, sa = math.cos(a), math.sin(a)
        drw.line([(gcx + ca * 166, gcy + sa * 166), (gcx + ca * 208, gcy + sa * 208)], fill=INK, width=3 if t_i % 3 == 0 else 2)
        hdrw.line([(gcx + ca * 166, gcy + sa * 166), (gcx + ca * 208, gcy + sa * 208)], fill=235, width=3)
    for d_i in range(8):
        a = d_i * TAU / 8.0
        gx = gcx + math.cos(a) * 140.0
        gy = gcy + math.sin(a) * 140.0
        ck = XAN_CONS[(d_i * 4 + 1) % len(XAN_CONS)][0]
        draw_xanadui_aksara(drw, gx - 14, gy - 20, 36.0, ck, vowel="i", color=GOLD, width=3, rot_rad=a + 0.5 * math.pi)
        draw_xanadui_aksara(hdrw, gx - 14, gy - 20, 36.0, ck, vowel="i", color=245, width=3, rot_rad=a + 0.5 * math.pi)
        draw_xanadui_aksara(mdrw, gx - 14, gy - 20, 36.0, ck, vowel="i", color=235, width=3, rot_rad=a + 0.5 * math.pi)

    alb_rgba = np.asarray(rgba_img, dtype=np.float32) / 255.0
    h_f = np.asarray(h_img.filter(ImageFilter.GaussianBlur(radius=0.8)), dtype=np.float32) / 255.0
    met_f = np.asarray(m_img, dtype=np.float32) / 255.0
    fbm = _periodic_fbm_2d(S, S, [5, 13, 29], [0.5, 0.3, 0.2], seed=55)

    # Subtle surface grain on opaque pixels
    rgb_grained = np.clip(alb_rgba[..., :3] * (0.92 + 0.16 * fbm[..., None]), 0.0, 1.0)
    alb_rgba = np.dstack([rgb_grained, alb_rgba[..., 3]])

    ao = np.clip(0.80 + 0.20 * h_f, 0.50, 1.0)
    rgh = np.clip(np.where(met_f > 0.4, 0.30, 0.68) + 0.10 * (fbm - 0.5), 0.22, 0.88)
    met = np.where(met_f > 0.4, 0.88, 0.0).astype(np.float32)
    orm = np.stack([ao, rgh, met], axis=-1)
    nrm = _height_to_normal(h_f + 0.08 * fbm, strength=2.8)

    _save_png_rgba(OIDONG_TEX_DIR / "longsong_decal_xanadui_albedo.png", alb_rgba)
    _save_png_rgb(OIDONG_TEX_DIR / "longsong_decal_xanadui_orm.png", orm)
    _save_png_rgb(OIDONG_TEX_DIR / "longsong_decal_xanadui_normal.png", nrm)
    return {"alb": alb_rgba, "orm": orm, "nrm": nrm}


def build_04_decal_salvaged_english() -> Dict[str, np.ndarray]:
    """
    1024x1024 RGBA Weathered Brass/Enamel Pre-Cataclysm Equipment Plates + Taped Handwritten Xanadui Calibration Tags!
      - Band 0 (y =  20..244): `PROCRASTINATOR MK-IV` chassis plate + taped saffron/mulberry Xanadui calibration tag
      - Band 1 (y = 268..492): `SYNC DRIFT` gauge bezel + `FREQ / GAIN / TX / RX` radio/chrono bus plate + Xanadui notes
      - Rows 2 & 3 (y = 520..1004, 4 cols x 2 rows): Individual `CONTAINMENT LS-001` .. `CONTAINMENT LS-008` plates
        each paired with a taped Xanadui calibration tag!
    """
    S = 1024
    print("[TEX 4/5] Generating 1024x1024 RGBA longsong_decal_salvaged_english_{albedo,orm,normal}.png ...")

    rgba_img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    drw = ImageDraw.Draw(rgba_img)
    h_img = Image.new("L", (S, S), 128)
    hdrw = ImageDraw.Draw(h_img)
    m_img = Image.new("L", (S, S), 0)
    mdrw = ImageDraw.Draw(m_img)

    BRASS_PLATE = (166, 130, 62, 255)
    BRASS_HI = (224, 186, 98, 255)
    ENAMEL_DARK = (32, 38, 44, 255)
    ENAMEL_TEAL = (34, 72, 78, 255)
    CREAM_STENCIL = (232, 224, 198, 255)
    TAPE_PAPER = (238, 222, 182, 255)
    TAPE_SAFF = (218, 162, 54, 235)
    INK_HAND = (36, 26, 20, 255)
    WARN_RED = (168, 44, 34, 255)

    def _rivets(x0: int, y0: int, x1: int, y1: int, pad: int = 16) -> None:
        for rx, ry in [(x0 + pad, y0 + pad), (x1 - pad, y0 + pad), (x0 + pad, y1 - pad), (x1 - pad, y1 - pad)]:
            drw.ellipse([rx - 7, ry - 7, rx + 7, ry + 7], fill=BRASS_HI, outline=(52, 40, 22, 255), width=2)
            hdrw.ellipse([rx - 7, ry - 7, rx + 7, ry + 7], fill=245)
            mdrw.ellipse([rx - 7, ry - 7, rx + 7, ry + 7], fill=245)

    def _taped_xanadui_tag(tx0: int, ty0: int, tw: int, th: int, seed: int, n_syl: int = 4) -> None:
        drw.rectangle([tx0, ty0, tx0 + tw, ty0 + th], fill=TAPE_PAPER, outline=(156, 134, 96, 255), width=2)
        # Saffron adhesive/wax tape tabs on left & right ends
        drw.rectangle([tx0 - 8, ty0 + th // 4, tx0 + 12, ty0 + 3 * th // 4], fill=TAPE_SAFF)
        drw.rectangle([tx0 + tw - 12, ty0 + th // 4, tx0 + tw + 8, ty0 + 3 * th // 4], fill=TAPE_SAFF)
        hdrw.rectangle([tx0, ty0, tx0 + tw, ty0 + th], fill=192)
        mdrw.rectangle([tx0 - 8, ty0, tx0 + tw + 8, ty0 + th], fill=0)
        draw_xanadui_word(drw, tx0 + 18, ty0 + 6, th * 0.80, seed=seed, n_syl=n_syl, color=INK_HAND, width=3)
        draw_xanadui_word(hdrw, tx0 + 18, ty0 + 6, th * 0.80, seed=seed, n_syl=n_syl, color=172, width=2)

    # --- Band 0 (y = 20..244): PROCRASTINATOR MK-IV Heavy Brass/Enamel Nameplate ---
    drw.rounded_rectangle([24, 20, 1000, 244], radius=14, fill=BRASS_PLATE, outline=BRASS_HI, width=6)
    drw.rectangle([48, 42, 680, 222], fill=ENAMEL_DARK, outline=BRASS_HI, width=4)
    hdrw.rounded_rectangle([24, 20, 1000, 244], radius=14, fill=180, outline=235, width=6)
    mdrw.rounded_rectangle([24, 20, 1000, 244], radius=14, fill=235)
    mdrw.rectangle([48, 42, 680, 222], fill=40, outline=235, width=4)
    _rivets(24, 20, 1000, 244, 18)

    draw_stencil_english(drw, "PROCRASTINATOR MK-IV", 64, 68, 31.0, BRASS_HI, width=4)
    draw_stencil_english(hdrw, "PROCRASTINATOR MK-IV", 64, 68, 31.0, 242, width=4)
    draw_stencil_english(mdrw, "PROCRASTINATOR MK-IV", 64, 68, 31.0, 240, width=4)
    drw.rectangle([72, 124, 652, 152], fill=WARN_RED)
    draw_stencil_english(drw, "CHRONO-STASIS RATIO 1:10000", 82, 129, 18.0, CREAM_STENCIL, width=2)
    draw_stencil_english(drw, "DO NOT DE-ENERGIZE SPINDLE", 82, 172, 20.0, CREAM_STENCIL, width=2)
    # Paired handwritten Xanadui calibration tag taped onto right side of chassis plate!
    _taped_xanadui_tag(706, 56, 266, 72, seed=801, n_syl=5)
    _taped_xanadui_tag(706, 146, 266, 68, seed=802, n_syl=4)

    # --- Band 1 (y = 268..492): SYNC DRIFT & FREQ / GAIN / TX / RX Instrument Bezels ---
    # Left half: SYNC DRIFT
    drw.rounded_rectangle([24, 268, 496, 492], radius=12, fill=ENAMEL_TEAL, outline=BRASS_HI, width=6)
    hdrw.rounded_rectangle([24, 268, 496, 492], radius=12, fill=170, outline=235, width=6)
    mdrw.rounded_rectangle([24, 268, 496, 492], radius=12, fill=55, outline=235, width=6)
    _rivets(24, 268, 496, 492, 16)
    draw_stencil_english(drw, "SYNC DRIFT", 58, 290, 34.0, CREAM_STENCIL, width=4)
    # Vernier arc ticks
    for t_i in range(21):
        tx = 64 + t_i * 19
        th = 28 if t_i % 5 == 0 else 15
        drw.line([(tx, 372 - th), (tx, 372)], fill=BRASS_HI if t_i == 10 else CREAM_STENCIL, width=3 if t_i % 5 == 0 else 2)
    _taped_xanadui_tag(64, 396, 384, 70, seed=811, n_syl=6)

    # Right half: FREQ / GAIN / TX / RX
    drw.rounded_rectangle([524, 268, 1000, 492], radius=12, fill=ENAMEL_DARK, outline=BRASS_HI, width=6)
    hdrw.rounded_rectangle([524, 268, 1000, 492], radius=12, fill=170, outline=235, width=6)
    mdrw.rounded_rectangle([524, 268, 1000, 492], radius=12, fill=55, outline=235, width=6)
    _rivets(524, 268, 1000, 492, 16)
    draw_stencil_english(drw, "FREQ / GAIN / TX / RX", 554, 292, 25.0, BRASS_HI, width=3)
    for k_b, lbl in enumerate(["FREQ", "GAIN", "TX", "RX"]):
        bx = 562 + k_b * 106
        drw.ellipse([bx, 336, bx + 52, 388], outline=BRASS_HI, fill=(22, 24, 28, 255), width=3)
        draw_stencil_english(drw, lbl, bx + 4, 394, 14.0, CREAM_STENCIL, width=2)
    _taped_xanadui_tag(558, 418, 404, 56, seed=822, n_syl=6)

    # --- Rows 2 & 3 (y = 512..1024): 8 Individual Serial Plates `CONTAINMENT LS-001..LS-008` (4 cols x 2 rows) ---
    cls_tags = ["HELD", "SLOWED", "SLOWED", "HELD", "STILL", "HELD", "HELD", "BLANK"]
    cls_cols = [WARN_RED, (186, 128, 36, 255), (186, 128, 36, 255), WARN_RED, (58, 118, 86, 255), WARN_RED, WARN_RED, (72, 68, 66, 255)]
    for idx_s in range(8):
        col_i = idx_s % 4
        row_i = idx_s // 4
        x0 = col_i * 256 + 10
        y0 = 512 + row_i * 256 + 10
        x1, y1 = x0 + 236, y0 + 236
        drw.rounded_rectangle([x0, y0, x1, y1], radius=10, fill=BRASS_PLATE, outline=BRASS_HI, width=5)
        drw.rectangle([x0 + 14, y0 + 14, x1 - 14, y0 + 142], fill=ENAMEL_DARK, outline=BRASS_HI, width=3)
        hdrw.rounded_rectangle([x0, y0, x1, y1], radius=10, fill=182, outline=238, width=5)
        mdrw.rounded_rectangle([x0, y0, x1, y1], radius=10, fill=235)
        mdrw.rectangle([x0 + 14, y0 + 14, x1 - 14, y0 + 142], fill=35, outline=230, width=3)
        _rivets(x0, y0, x1, y1, 11)

        drw.rectangle([x0 + 22, y0 + 22, x1 - 22, y0 + 48], fill=cls_cols[idx_s])
        draw_stencil_english(drw, "CONTAINMENT", x0 + 28, y0 + 26, 16.0, CREAM_STENCIL, width=2)
        serial_str = f"LS-00{idx_s + 1}"
        draw_stencil_english(drw, serial_str, x0 + 30, y0 + 62, 34.0, BRASS_HI, width=4)
        draw_stencil_english(hdrw, serial_str, x0 + 30, y0 + 62, 34.0, 245, width=4)
        draw_stencil_english(mdrw, serial_str, x0 + 30, y0 + 62, 34.0, 240, width=4)
        draw_stencil_english(drw, f"CLASS:{cls_tags[idx_s]}", x0 + 30, y0 + 110, 15.0, CREAM_STENCIL, width=2)

        # Handwritten Xanadui calibration tag taped along bottom of every LS-001..LS-008 plate!
        _taped_xanadui_tag(x0 + 22, y0 + 156, 192, 62, seed=900 + idx_s * 17, n_syl=3)

    # Weathering pass (edge chips, verdigris/soot patina, micro-scratches)
    alb_rgba = np.asarray(rgba_img, dtype=np.float32) / 255.0
    fbm_wear = _periodic_fbm_2d(S, S, [4, 11, 27, 53], [0.42, 0.28, 0.18, 0.12], seed=404)
    scratch = np.clip(np.abs(np.sin((np.arange(S)[:, None] * 0.37 + np.arange(S)[None, :] * 1.13) * 0.5 + fbm_wear * 5.0)) - 0.96, 0.0, 1.0) * 18.0
    patina = _hex("#4A5D52")[None, None, :]
    rgb_w = alb_rgba[..., :3] * (0.84 + 0.26 * fbm_wear[..., None])
    rgb_w = np.where((fbm_wear > 0.78)[..., None], rgb_w * 0.65 + patina * 0.35, rgb_w)
    rgb_w = np.clip(rgb_w + scratch[..., None] * 0.18, 0.0, 1.0)
    alb_rgba = np.dstack([rgb_w, alb_rgba[..., 3]])

    h_f = np.asarray(h_img.filter(ImageFilter.GaussianBlur(radius=0.7)), dtype=np.float32) / 255.0
    met_f = np.asarray(m_img, dtype=np.float32) / 255.0
    ao = np.clip(0.76 + 0.24 * h_f - 0.10 * (1.0 - fbm_wear), 0.45, 1.0)
    rgh = np.clip(np.where(met_f > 0.5, 0.36, 0.62) + 0.18 * (1.0 - fbm_wear) - 0.12 * scratch, 0.22, 0.90)
    met = np.clip(met_f * 0.92 + scratch * 0.35, 0.0, 0.95) * np.where(alb_rgba[..., 3] > 0.1, 1.0, 0.0)
    orm = np.stack([ao, rgh, met], axis=-1)
    nrm = _height_to_normal(h_f + 0.12 * fbm_wear - 0.08 * scratch, strength=3.0)

    _save_png_rgba(OIDONG_TEX_DIR / "longsong_decal_salvaged_english_albedo.png", alb_rgba)
    _save_png_rgb(OIDONG_TEX_DIR / "longsong_decal_salvaged_english_orm.png", orm)
    _save_png_rgb(OIDONG_TEX_DIR / "longsong_decal_salvaged_english_normal.png", nrm)
    return {"alb": alb_rgba, "orm": orm, "nrm": nrm}


def build_05_brocade_trim() -> Dict[str, np.ndarray]:
    """
    1024x1024 Horizontally-Tileable Woven Gold-Thread Brocade Trim Bands (0 English):
      - Band 0 (y =   0..340): Saffron Order brocade w/ woven gold cloud scrolls & 8-spoked wheels
      - Band 1 (y = 340..682): Red-Palace Crimson brocade w/ woven gold lotus & endless-knot scrollwork
      - Band 2 (y = 682..1024): Prismatic 8-Order ceremonial Cham brocade w/ jewel silk stripes & gold embroidery
    """
    S = 1024
    print("[TEX 5/5] Generating 1024x1024 longsong_brocade_trim_{albedo,normal,orm}.png ...")

    silk_lib = _load_map_rgb("cloth.silk.slub", (512, 512))
    silk = np.tile(silk_lib, (2, 2, 1)) if silk_lib is not None else np.full((S, S, 3), 0.75, np.float32)

    yy = np.broadcast_to(np.arange(S, dtype=np.float32)[:, None] / float(S), (S, S))
    xx = np.broadcast_to(np.arange(S, dtype=np.float32)[None, :] / float(S), (S, S))
    twill = 0.5 + 0.28 * np.sin(TAU * (xx * 128.0 + yy * 64.0)) + 0.22 * np.sin(TAU * (xx * 64.0 - yy * 128.0))

    # Build base silk bands
    alb = np.zeros((S, S, 3), dtype=np.float32)
    alb[:340] = _hex("#D88E22")[None, None, :]
    alb[340:682] = _hex("#821E20")[None, None, :]
    # Prismatic 8-Order stripes in bottom band [682..1024]
    order_8_cols = ["#D89624", "#1F4B94", "#A82824", "#28887A", "#6A3688", "#C86224", "#367A44", "#E6D8B4"]
    band_h3 = S - 682
    for o_i, hcol in enumerate(order_8_cols):
        y_a = 682 + (o_i * band_h3) // 8
        y_b = 682 + ((o_i + 1) * band_h3) // 8
        alb[y_a:y_b] = _hex(hcol)[None, None, :]

    silk_lum = 0.84 + 0.26 * (silk.mean(axis=-1) - 0.5) + 0.08 * (twill - 0.5)
    alb *= silk_lum[..., None]

    # Gold Zari embroidery mask (horizontally seamless: 8 repeats across S = 1024 -> period = 128 px!)
    zari_img = Image.new("L", (S, S), 0)
    zdrw = ImageDraw.Draw(zari_img)

    def _draw_cloud_scroll(cy: float, amp: float, width: int = 4) -> None:
        pts = []
        for px in range(S + 1):
            u = px / float(S)
            y_w = cy + amp * math.sin(TAU * u * 8.0) + 0.35 * amp * math.cos(TAU * u * 16.0)
            pts.append((float(px), y_w))
        zdrw.line(pts, fill=235, width=width)
        # Spiral cloud volutes at every 128px period
        for rep in range(8):
            cx_r = rep * 128.0 + 32.0
            for s_dir in (-1, 1):
                vcx = cx_r + (0.0 if s_dir > 0 else 64.0)
                vcy = cy + s_dir * amp * 0.55
                sp_pts = []
                for st in range(18):
                    ang_s = st * 0.52
                    rad_s = (18.0 - st * 0.85)
                    sp_pts.append((vcx + math.cos(ang_s) * rad_s, vcy + s_dir * math.sin(ang_s) * rad_s))
                zdrw.line(sp_pts, fill=245, width=max(2, width - 1))

    for band_y0, band_y1 in [(0, 340), (340, 682), (682, 1024)]:
        ym = 0.5 * (band_y0 + band_y1)
        # Woven gold-thread selvedge & pearl borders
        for by_off in (band_y0 + 12, band_y0 + 24, band_y1 - 24, band_y1 - 12):
            zdrw.line([(0, by_off), (S, by_off)], fill=250, width=5)
        for px in range(0, S, 16):
            zdrw.ellipse([px + 4, band_y0 + 30, px + 12, band_y0 + 38], fill=220)
            zdrw.ellipse([px + 4, band_y1 - 38, px + 12, band_y1 - 30], fill=220)
        # Cloud scrolls + 8-spoked Order wheels every 128 px
        _draw_cloud_scroll(ym - 58.0, 22.0, width=4)
        _draw_cloud_scroll(ym + 58.0, 22.0, width=4)
        for rep in range(8):
            wcx = rep * 128.0 + 64.0
            draw_order_sigil(zdrw, wcx, ym, 42.0, fg=255, bg=None, width=4)

    zari = np.asarray(zari_img.filter(ImageFilter.GaussianBlur(radius=0.55)), dtype=np.float32) / 255.0
    gold_thread_twist = 0.88 + 0.16 * np.sin(TAU * (xx * 256.0 - yy * 96.0))
    gold_rgb = _hex("#F2C654")[None, None, :] * gold_thread_twist[..., None]

    alb = np.clip(alb * (1.0 - zari[..., None]) + gold_rgb * zari[..., None], 0.02, 0.98)
    h_map = 0.25 * twill + 0.75 * zari * gold_thread_twist
    nrm = _height_to_normal(h_map, strength=3.1)
    ao = np.clip(0.82 + 0.18 * zari - 0.08 * (1.0 - twill), 0.55, 1.0)
    rgh = np.clip(0.76 * (1.0 - zari) + 0.26 * zari + 0.06 * (twill - 0.5), 0.20, 0.88)
    met = np.clip(zari * 0.90, 0.0, 0.92)
    orm = np.stack([ao, rgh, met], axis=-1)

    _save_png_rgb(OIDONG_TEX_DIR / "longsong_brocade_trim_albedo.png", alb)
    _save_png_rgb(OIDONG_TEX_DIR / "longsong_brocade_trim_normal.png", nrm)
    _save_png_rgb(OIDONG_TEX_DIR / "longsong_brocade_trim_orm.png", orm)
    return {"alb": alb, "nrm": nrm, "orm": orm}


# ==============================================================================
# 4. SHARED LONGSONG HERO PBR ATLAS (2048x2048, 16 QUADRANT/SUB-TILES + EMISSIVE)
# ==============================================================================

def synthesize_longsong_material_atlas() -> Dict[str, bytes]:
    """
    2048x2048 4x4 Tile PBR + Emissive Atlas (16 Longsong architectural & relic materials, 100% real PBR maps!):
      Row 0: (0,0) procrastinator_bronze  (1,0) gilt_brass         (2,0) dark_forged_iron   (3,0) charred_bronze
      Row 1: (0,1) glyph_band_burning     (1,1) glyph_band_charred (2,1) basalt_dressed     (3,1) obsidian_flaked
      Row 2: (0,2) oidong_teak            (1,2) crimson_lacquer    (2,2) vernier_brass_rule (3,2) verdigris_stasis
      Row 3: (0,3) glowing_seal_amber     (1,3) glowing_anomaly    (2,3) translucent_glass  (3,3) ember_charcoal
    """
    CELL, GUT = 512, 16
    S = CELL - 2 * GUT  # 480 px core + 16 px gutter
    print("[ATLAS] Synthesizing 2048x2048 Longsong Hero Centerpiece PBR + Emissive atlas ...")

    a_alb = np.zeros((2048, 2048, 3), dtype=np.float32)
    a_orm = np.zeros((2048, 2048, 3), dtype=np.float32)
    a_nrm = np.dstack([np.full((2048, 2048), 0.5, np.float32), np.full((2048, 2048), 0.5, np.float32), np.ones((2048, 2048), np.float32)])
    a_emi = np.zeros((2048, 2048, 3), dtype=np.float32)

    fbm1 = _periodic_fbm_2d(S, S, [2, 5, 11, 23], [0.46, 0.28, 0.16, 0.10], seed=31)
    fbm2 = _periodic_fbm_2d(S, S, [3, 8, 17, 35], [0.44, 0.30, 0.16, 0.10], seed=67)
    yy = np.broadcast_to(np.arange(S, dtype=np.float32)[:, None] / float(S), (S, S))
    xx = np.broadcast_to(np.arange(S, dtype=np.float32)[None, :] / float(S), (S, S))

    def _put(col: int, row: int, alb: np.ndarray, ao: Any, rgh: Any, met: Any, nrm: np.ndarray, emi: Optional[np.ndarray] = None, clamp_uv: bool = False) -> None:
        ao_a = np.broadcast_to(np.asarray(ao, np.float32), (S, S))
        rgh_a = np.broadcast_to(np.asarray(rgh, np.float32), (S, S))
        met_a = np.broadcast_to(np.asarray(met, np.float32), (S, S))
        orm = np.stack([np.clip(ao_a, 0.25, 1.0), np.clip(rgh_a, 0.10, 0.96), np.clip(met_a, 0.0, 0.98)], axis=-1)
        emi_a = np.zeros((S, S, 3), np.float32) if emi is None else np.broadcast_to(np.clip(emi, 0.0, 1.0).astype(np.float32), (S, S, 3))
        ix = np.clip(np.arange(CELL) - GUT, 0, S - 1) if clamp_uv else ((np.arange(CELL) - GUT) % S)
        iy = np.clip(np.arange(CELL) - GUT, 0, S - 1) if clamp_uv else ((np.arange(CELL) - GUT) % S)
        x0, y0 = col * CELL, row * CELL
        a_alb[y0 : y0 + CELL, x0 : x0 + CELL] = np.clip(alb[np.ix_(iy, ix)], 0.01, 0.99)
        a_orm[y0 : y0 + CELL, x0 : x0 + CELL] = orm[np.ix_(iy, ix)]
        a_nrm[y0 : y0 + CELL, x0 : x0 + CELL] = np.clip(nrm[np.ix_(iy, ix)], 0.0, 1.0)
        a_emi[y0 : y0 + CELL, x0 : x0 + CELL] = emi_a[np.ix_(iy, ix)]

    def _lib_tile(rel: str, hex_tint: str, keep: float = 0.45) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
        rgb = _load_map_rgb(rel, (S, S))
        nrm = _load_map_nrm(rel, (S, S))
        rgh = _load_map_rgh(rel, (S, S))
        tgt = _hex(hex_tint)[None, None, :]
        if rgb is not None:
            lum = rgb.mean(axis=-1, keepdims=True) / max(float(rgb.mean()), 0.12)
            out_rgb = rgb * keep + (tgt * np.clip(lum, 0.55, 1.45)) * (1.0 - keep)
        else:
            out_rgb = tgt * (0.85 + 0.30 * fbm1[..., None])
        out_nrm = nrm if nrm is not None else _height_to_normal(fbm1, 2.2)
        out_rgh = rgh if rgh is not None else (0.45 + 0.15 * (fbm2 - 0.5))
        return out_rgb, out_nrm, out_rgh

    # Row 0: Metals
    pb_rgb, pb_nrm, pb_rgh = _lib_tile("patterns/historians/procrastinator-bronze-etched", "#8A6838", keep=0.75)
    _put(0, 0, pb_rgb, 0.88, np.clip(pb_rgh, 0.24, 0.58), 0.90, pb_nrm)

    gb_rgb, gb_nrm, gb_rgh = _lib_tile("metal.gold.sheet.beaten", "#E6B84C", keep=0.35)
    _put(1, 0, gb_rgb, 0.95, np.clip(gb_rgh * 0.65, 0.16, 0.38), 0.95, gb_nrm)

    ir_rgb, ir_nrm, ir_rgh = _lib_tile("metal.steel.hammered", "#2E3238", keep=0.25)
    _put(2, 0, ir_rgb, 0.88, np.clip(ir_rgh, 0.38, 0.66), 0.88, ir_nrm)

    ch_rgb = pb_rgb * np.array([0.42, 0.34, 0.30], np.float32) * (0.75 + 0.45 * fbm2[..., None])
    _put(3, 0, ch_rgb, 0.72, 0.68 + 0.18 * fbm1, 0.62, _blend_normals(pb_nrm, _height_to_normal(fbm2, 3.2), 0.5))

    # Row 1: Incised Xanadui Glyph Bands (Burning Intact & Charred Fractured) + Basalt & Obsidian
    gb_img = Image.new("L", (S, S), 0)
    gbd = ImageDraw.Draw(gb_img)
    for b_r in range(3):
        y_top = b_r * (S / 3.0)
        bh = S / 3.0
        gbd.line([(0, int(y_top + 6)), (S, int(y_top + 6))], fill=215, width=4)
        gbd.line([(0, int(y_top + bh - 6)), (S, int(y_top + bh - 6))], fill=215, width=4)
        for c_i in range(8):
            cx_g = c_i * (S / 8.0) + 6.0
            if c_i == 3:
                draw_order_sigil(gbd, c_i * (S / 8.0) + (S / 16.0), y_top + bh * 0.5, bh * 0.34, fg=255, width=3)
            else:
                ck = XAN_CONS[(b_r * 7 + c_i * 3) % len(XAN_CONS)][0]
                draw_xanadui_aksara(gbd, cx_g, y_top + 14.0, bh * 0.76, ck, vowel="o" if c_i % 2 == 0 else "ā", nasal=(c_i % 3 == 0), color=255, width=3)
    glyph_mask = np.asarray(gb_img.filter(ImageFilter.GaussianBlur(radius=0.6)), np.float32) / 255.0

    # (0,1) glyph_band_burning: dark bronze housing + molten gold-amber incised burning Xanadui glyphs
    burn_alb = pb_rgb * 0.55 * (1.0 - glyph_mask[..., None]) + _hex("#FFE28A")[None, None, :] * glyph_mask[..., None]
    burn_emi = _hex("#FFA62B")[None, None, :] * (glyph_mask[..., None] * (0.82 + 0.18 * fbm1[..., None]))
    burn_nrm = _blend_normals(_height_to_normal(-0.75 * glyph_mask, 3.2), pb_nrm, 0.35)
    _put(0, 1, burn_alb, 0.85, 0.34 * (1.0 - glyph_mask) + 0.18 * glyph_mask, 0.88 * (1.0 - glyph_mask), burn_nrm, emi=burn_emi)

    # (1,1) glyph_band_charred: soot-blackened fractured band with faint dying ember flickers
    faint = glyph_mask * np.clip(fbm2 * 1.6 - 0.72, 0.0, 1.0)
    char_alb = ch_rgb * (1.0 - 0.5 * glyph_mask[..., None]) + _hex("#7A2814")[None, None, :] * faint[..., None]
    char_emi = _hex("#8C220C")[None, None, :] * (faint[..., None] * 0.45)
    _put(1, 1, char_alb, 0.68, 0.76, 0.48, burn_nrm, emi=char_emi)

    bas_rgb, bas_nrm, bas_rgh = _lib_tile("stone.basalt.polished", "#3B3E44", keep=0.35)
    _put(2, 1, bas_rgb, 0.90, np.clip(bas_rgh, 0.38, 0.68), 0.02, bas_nrm)

    obs_rgb, obs_nrm, obs_rgh = _lib_tile("stone.obsidian.pancake_flaked", "#1A1D24", keep=0.35)
    _put(3, 1, obs_rgb, 0.92, np.clip(obs_rgh * 0.55, 0.14, 0.34), 0.04, obs_nrm)

    # Row 2: Oidong Teak, Crimson Lacquer, Brass Vernier Scale, Verdigris Stasis Inlay
    tk_rgb, tk_nrm, tk_rgh = _lib_tile("wood.mahogany", "#5E3620", keep=0.40)
    _put(0, 2, tk_rgb, 0.90, np.clip(tk_rgh, 0.34, 0.58), 0.0, tk_nrm)

    lac_rgb, lac_nrm, lac_rgh = _lib_tile("wood.lacquer.crimson", "#7A1E1C", keep=0.45)
    _put(1, 2, lac_rgb, 0.92, np.clip(lac_rgh * 0.6, 0.18, 0.36), 0.02, lac_nrm)

    # (2,2) vernier_brass_rule: brushed brass coordinate rule with engraved degree ticks & Xanadui numerals
    vr_img = Image.new("L", (S, S), 0)
    vrd = ImageDraw.Draw(vr_img)
    for r_y in range(0, S, 120):
        vrd.line([(0, r_y + 8), (S, r_y + 8)], fill=220, width=3)
        for t_i in range(60):
            tx = int(t_i * S / 60.0)
            th = 36 if t_i % 10 == 0 else (24 if t_i % 5 == 0 else 13)
            vrd.line([(tx, r_y + 8), (tx, r_y + 8 + th)], fill=245, width=2 if t_i % 5 == 0 else 1)
        for g_i in range(6):
            ck = XAN_CONS[(g_i * 5) % len(XAN_CONS)][0]
            draw_xanadui_aksara(vrd, g_i * 80 + 18, r_y + 50, 44.0, ck, vowel="i", color=235, width=2)
    vr_m = np.asarray(vr_img, np.float32) / 255.0
    vr_alb = gb_rgb * (1.0 - 0.62 * vr_m[..., None]) + _hex("#241C14")[None, None, :] * (0.62 * vr_m[..., None])
    _put(2, 2, vr_alb, 0.92 - 0.25 * vr_m, 0.24 + 0.35 * vr_m, 0.92 * (1.0 - 0.5 * vr_m), _blend_normals(_height_to_normal(-0.5 * vr_m, 2.5), gb_nrm, 0.3))

    vd_rgb, vd_nrm, vd_rgh = _lib_tile("metal.bronze.verdigris", "#2E9A9E", keep=0.40)
    vd_emi = _hex("#20B8C4")[None, None, :] * (0.28 + 0.20 * fbm1[..., None])
    _put(3, 2, vd_rgb, 0.90, np.clip(vd_rgh, 0.26, 0.54), 0.55, vd_nrm, emi=vd_emi)

    # Row 3: Glowing Seal Amber, Glowing Anomaly Violet/Cyan, Protective Cobalt Glass, Glowing Ember Charcoal
    # (0,3) glowing_seal_amber (medallions & warm lotus heart)
    med_img = Image.new("L", (S, S), 40)
    md = ImageDraw.Draw(med_img)
    draw_order_sigil(md, S * 0.5, S * 0.5, S * 0.44, fg=255, bg=95, width=8)
    med_m = np.asarray(med_img.filter(ImageFilter.GaussianBlur(radius=0.8)), np.float32) / 255.0
    sa_alb = _hex("#3A2414")[None, None, :] * (1.0 - med_m[..., None]) + _hex("#FFE69C")[None, None, :] * med_m[..., None]
    sa_emi = _hex("#FFB838")[None, None, :] * (0.35 + 0.65 * med_m[..., None])
    _put(0, 3, sa_alb, 0.92, 0.24, 0.35, _height_to_normal(med_m, 2.6), emi=sa_emi, clamp_uv=True)

    # (1,3) glowing_anomaly (stasis sonic/void/crimson relic accents)
    an_alb = _hex("#7CC8FF")[None, None, :] * (0.75 + 0.25 * fbm1[..., None])
    an_emi = _hex("#5AB4FF")[None, None, :] * (0.65 + 0.35 * fbm2[..., None])
    _put(1, 3, an_alb, 0.95, 0.18, 0.10, _height_to_normal(fbm1, 1.4), emi=an_emi)

    # (2,3) translucent_glass (map cover & LS-006 blue keeper glass)
    gl_alb = _hex("#3868A8")[None, None, :] * (0.90 + 0.10 * fbm2[..., None])
    _put(2, 3, gl_alb, 0.98, 0.10, 0.08, _height_to_normal(fbm2 * 0.2, 0.8), emi=_hex("#183458")[None, None, :] * 0.25)

    # (3,3) ember_charcoal (smoldering juniper resin & glowing coals in ritual brazier)
    cracks = np.clip(1.0 - np.abs(fbm1 - 0.5) * 5.5, 0.0, 1.0)
    em_alb = _hex("#221C1A")[None, None, :] * (1.0 - cracks[..., None]) + _hex("#FF7A1C")[None, None, :] * cracks[..., None]
    em_emi = _hex("#FF5810")[None, None, :] * (cracks[..., None] * 0.95 + 0.08)
    _put(3, 3, em_alb, 0.72, 0.84 - 0.30 * cracks, 0.0, _height_to_normal(fbm2 - 0.5 * cracks, 3.2), emi=em_emi)

    return {
        "alb_jpg": _encode_jpeg_rgb(a_alb, 89),
        "orm_jpg": _encode_jpeg_rgb(a_orm, 85),
        "nrm_jpg": _encode_jpeg_rgb(a_nrm, 88),
        "emi_jpg": _encode_jpeg_rgb(a_emi, 88),
    }


# ==============================================================================
# 5. RIGHT-HANDED GLTF 2.0 MESH, COLLIDER, MULTI-ROOT & ANIMATION PACKER
# ==============================================================================

ATLAS_TILES: Dict[str, Tuple[int, int]] = {
    "procrastinator_bronze": (0, 0),
    "gilt_brass":            (1, 0),
    "dark_iron":             (2, 0),
    "charred_bronze":        (3, 0),
    "glyph_band_burning":    (0, 1),
    "glyph_band_charred":    (1, 1),
    "basalt_dressed":        (2, 1),
    "obsidian_flaked":       (3, 1),
    "oidong_teak":           (0, 2),
    "crimson_lacquer":       (1, 2),
    "vernier_brass":         (2, 2),
    "verdigris_stasis":      (3, 2),
    "glowing_seal_amber":    (0, 3),
    "glowing_anomaly":       (1, 3),
    "cobalt_glass":          (2, 3),
    "ember_charcoal":        (3, 3),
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


def _quat_axis_angle(axis: Tuple[float, float, float], angle_rad: float) -> Tuple[float, float, float, float]:
    ax = np.asarray(axis, dtype=np.float64)
    ax /= max(float(np.linalg.norm(ax)), 1e-12)
    h = 0.5 * angle_rad
    s = math.sin(h)
    return (float(ax[0] * s), float(ax[1] * s), float(ax[2] * s), float(math.cos(h)))


def _quat_to_mat3(q: Tuple[float, float, float, float]) -> np.ndarray:
    x, y, z, w = q
    return np.array([
        [1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y - z * w), 2.0 * (x * z + y * w)],
        [2.0 * (x * y + z * w), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z - x * w)],
        [2.0 * (x * z - y * w), 2.0 * (y * z + x * w), 1.0 - 2.0 * (x * x + y * y)],
    ], dtype=np.float32)


def _basis_from_dir(axis_dir: np.ndarray) -> np.ndarray:
    y_ax = axis_dir.astype(np.float64)
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-12)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-12)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


def _map_atlas_uv(uv01: np.ndarray, col: int, row: int) -> np.ndarray:
    u = np.mod(uv01[:, 0], 1.0)
    u = np.where((uv01[:, 0] > 0.9999) & (np.abs(u) < 1e-5), 1.0, u)
    v = np.mod(uv01[:, 1], 1.0)
    v = np.where((uv01[:, 1] > 0.9999) & (np.abs(v) < 1e-5), 1.0, v)
    out = np.empty_like(uv01, dtype=np.float32)
    out[:, 0] = (col * 512.0 + 16.0 + u * 480.0) / 2048.0
    out[:, 1] = (row * 512.0 + 16.0 + v * 480.0) / 2048.0
    return out


class HeroMeshBuilder:
    """Accumulates textured, Lengyel-tangent glTF 2.0 primitives with zero COLOR_0 vertices."""

    def __init__(self, name: str) -> None:
        self.name = name
        self._pos: Dict[str, List[np.ndarray]] = {}
        self._nrm: Dict[str, List[np.ndarray]] = {}
        self._uv: Dict[str, List[np.ndarray]] = {}
        self._idx: Dict[str, List[np.ndarray]] = {}
        self._vcount: Dict[str, int] = {}

    def add_raw(
        self,
        mat_or_tile: str,
        pos: np.ndarray,
        nrm: np.ndarray,
        uv: np.ndarray,
        idx: np.ndarray,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
        uv_rect: Optional[Tuple[float, float, float, float]] = None,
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
        n_len = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(n_len > 1e-8, n / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))

        if mat_or_tile in ATLAS_TILES:
            mat_name = "mat_cobalt_glass" if mat_or_tile == "cobalt_glass" else "mat_longsong_atlas"
            col, row = ATLAS_TILES[mat_or_tile]
            uv_mapped = _map_atlas_uv(uv, col, row)
        else:
            mat_name = mat_or_tile
            uv_mapped = uv.astype(np.float32, copy=True)
            if uv_rect is not None:
                u0, v0, u1, v1 = uv_rect
                uv_mapped[:, 0] = u0 + np.clip(uv_mapped[:, 0], 0.0, 1.0) * (u1 - u0)
                uv_mapped[:, 1] = v0 + np.clip(uv_mapped[:, 1], 0.0, 1.0) * (v1 - v0)

        tris = idx.reshape(-1, 3).astype(np.uint32, copy=True)
        v0, v1, v2 = p[tris[:, 0]], p[tris[:, 1]], p[tris[:, 2]]
        fn = np.cross(v1 - v0, v2 - v0)
        avg_n = n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]]
        flip = np.einsum("ij,ij->i", fn, avg_n) < 0.0
        if np.any(flip):
            tris[flip, 1], tris[flip, 2] = tris[flip, 2].copy(), tris[flip, 1].copy()

        base = self._vcount.get(mat_name, 0)
        self._pos.setdefault(mat_name, []).append(p)
        self._nrm.setdefault(mat_name, []).append(n)
        self._uv.setdefault(mat_name, []).append(uv_mapped)
        self._idx.setdefault(mat_name, []).append(tris.reshape(-1) + base)
        self._vcount[mat_name] = base + len(p)

    def add_box(
        self,
        mat_or_tile: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        uv_rect: Optional[Tuple[float, float, float, float]] = None,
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
        self.add_raw(mat_or_tile, pos, nrm, uv, idx, rot=rot, offset=center, uv_rect=uv_rect)

    def add_quad_panel(
        self,
        mat_or_tile: str,
        w: float,
        h: float,
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
        uv_rect: Optional[Tuple[float, float, float, float]] = None,
        double_sided: bool = False,
    ) -> None:
        hx, hy = 0.5 * w, 0.5 * h
        pos = np.array([(-hx, -hy, 0.0), (+hx, -hy, 0.0), (+hx, +hy, 0.0), (-hx, +hy, 0.0)], dtype=np.float32)
        nrm = np.tile(np.array([[0.0, 0.0, 1.0]], dtype=np.float32), (4, 1))
        uv = np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32)
        idx = np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32)
        self.add_raw(mat_or_tile, pos, nrm, uv, idx, rot=rot, offset=center, uv_rect=uv_rect)
        if double_sided:
            self.add_raw(mat_or_tile, pos, -nrm, uv, np.array([0, 2, 1, 0, 3, 2], dtype=np.uint32), rot=rot, offset=center, uv_rect=uv_rect)

    def add_lathe(
        self,
        mat_or_tile: str,
        profile_ra: List[Tuple[float, float]],
        n_seg: int = 32,
        axis: str = "y",
        u_panels: int = 4,
        theta0: float = 0.0,
        theta1: float = TAU,
        smooth_radial: bool = True,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
        uv_rect: Optional[Tuple[float, float, float, float]] = None,
    ) -> None:
        prof = np.asarray(profile_ra, dtype=np.float32)
        if len(prof) < 2:
            return
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        s_cum = np.concatenate([[0.0], np.cumsum(ds)])
        total_s = max(float(s_cum[-1]), 1e-5)
        seg_per_panel = max(1, n_seg // max(1, u_panels))

        for p_start in range(0, n_seg, seg_per_panel):
            p_end = min(n_seg, p_start + seg_per_panel)
            cols = p_end - p_start + 1
            ang = theta0 + (theta1 - theta0) * (np.arange(p_start, p_end + 1, dtype=np.float32) / float(n_seg))
            u_vals = np.linspace(0.0, 1.0, cols, dtype=np.float32)
            ca, sa = np.cos(ang), np.sin(ang)

            for i in range(len(prof) - 1):
                r0, a0 = float(prof[i, 0]), float(prof[i, 1])
                r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
                if r0 < 1e-6 and r1 < 1e-6:
                    continue
                v0, v1 = float(s_cum[i] / total_s), float(s_cum[i + 1] / total_s)
                dr, da = r1 - r0, a1 - a0
                sl = math.hypot(dr, da)
                if sl < 1e-7:
                    continue
                nr, na = da / sl, -dr / sl

                def _ring3(rv: float, av: float) -> Tuple[np.ndarray, np.ndarray]:
                    if axis == "y":
                        return np.column_stack([rv * sa, np.full(cols, av, np.float32), rv * ca]), np.column_stack([nr * sa, np.full(cols, na, np.float32), nr * ca])
                    elif axis == "x":
                        return np.column_stack([np.full(cols, av, np.float32), rv * ca, rv * sa]), np.column_stack([np.full(cols, na, np.float32), nr * ca, nr * sa])
                    else:
                        return np.column_stack([rv * ca, rv * sa, np.full(cols, av, np.float32)]), np.column_stack([nr * ca, nr * sa, np.full(cols, na, np.float32)])

                p_r0, n_r0 = _ring3(r0, a0)
                p_r1, n_r1 = _ring3(r1, a1)
                pos = np.vstack([p_r0, p_r1])
                nrm = np.vstack([n_r0, n_r1])
                uv = np.vstack([np.column_stack([u_vals, np.full(cols, v0, np.float32)]), np.column_stack([u_vals, np.full(cols, v1, np.float32)])])
                k = np.arange(cols - 1, dtype=np.uint32)
                tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
                self.add_raw(mat_or_tile, pos, nrm, uv, tris, rot=rot, offset=offset, uv_rect=uv_rect)

    def add_cylinder(
        self,
        mat_or_tile: str,
        r_bot: float,
        r_top: float,
        h: float,
        n_seg: int = 24,
        axis: str = "y",
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        cap_bot: bool = True,
        cap_top: bool = True,
        u_panels: int = 4,
        rot: Optional[np.ndarray] = None,
        uv_rect: Optional[Tuple[float, float, float, float]] = None,
    ) -> None:
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(mat_or_tile, prof, n_seg=n_seg, axis=axis, u_panels=u_panels, rot=rot, offset=center, uv_rect=uv_rect)

    def add_annulus(
        self,
        mat_or_tile: str,
        r_in: float,
        r_out: float,
        y0: float,
        y1: float,
        n_seg: int = 36,
        u_panels: int = 6,
        theta0: float = 0.0,
        theta1: float = TAU,
        bevel: float = 0.0,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        b = min(bevel, 0.28 * max(0.0, r_out - r_in), 0.28 * abs(y1 - y0))
        if b > 1e-3:
            prof = [(r_in, y0), (r_out - b, y0), (r_out, y0 + b), (r_out, y1 - b), (r_out - b, y1), (r_in, y1), (r_in, y0)]
        else:
            prof = [(r_in, y0), (r_out, y0), (r_out, y1), (r_in, y1), (r_in, y0)]
        self.add_lathe(mat_or_tile, prof, n_seg=n_seg, axis="y", u_panels=u_panels, theta0=theta0, theta1=theta1, rot=rot, offset=offset)

    def add_torus(
        self,
        mat_or_tile: str,
        r_major: float,
        r_minor: float,
        n_maj: int = 32,
        n_min: int = 10,
        axis: str = "y",
        arc0: float = 0.0,
        arc1: float = TAU,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(mat_or_tile, prof, n_seg=n_maj, axis=axis, u_panels=4, theta0=arc0, theta1=arc1, rot=rot, offset=offset)

    def add_sphere(
        self,
        mat_or_tile: str,
        radius: float,
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        n_seg: int = 20,
        n_rings: int = 10,
        scale_xyz: Tuple[float, float, float] = (1.0, 1.0, 1.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        phis = np.linspace(-0.5 * math.pi, 0.5 * math.pi, n_rings + 1, dtype=np.float32)
        prof = [(max(0.0, radius * float(math.cos(p))), radius * float(math.sin(p))) for p in phis]
        tmp = HeroMeshBuilder("_tmp_sph")
        tmp.add_lathe("basalt_dressed", prof, n_seg=n_seg, axis="y", u_panels=3)
        # Re-emit with XYZ scaling
        sx, sy, sz = scale_xyz
        ang = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        ca, sa = np.cos(ang), np.sin(ang)
        for i in range(len(phis) - 1):
            r0, y0 = prof[i]
            r1, y1 = prof[i + 1]
            p0 = np.column_stack([r0 * sa * sx, np.full(n_seg + 1, y0 * sy, np.float32), r0 * ca * sz])
            p1 = np.column_stack([r1 * sa * sx, np.full(n_seg + 1, y1 * sy, np.float32), r1 * ca * sz])
            n0 = np.column_stack([math.cos(phis[i]) * sa / max(sx, 1e-4), np.full(n_seg + 1, math.sin(phis[i]) / max(sy, 1e-4), np.float32), math.cos(phis[i]) * ca / max(sz, 1e-4)])
            n1 = np.column_stack([math.cos(phis[i + 1]) * sa / max(sx, 1e-4), np.full(n_seg + 1, math.sin(phis[i + 1]) / max(sy, 1e-4), np.float32), math.cos(phis[i + 1]) * ca / max(sz, 1e-4)])
            u = np.linspace(0.0, 1.0, n_seg + 1, dtype=np.float32)
            uv = np.vstack([np.column_stack([u, np.full(n_seg + 1, i / float(n_rings), np.float32)]), np.column_stack([u, np.full(n_seg + 1, (i + 1) / float(n_rings), np.float32)])])
            k = np.arange(n_seg, dtype=np.uint32)
            tris = np.column_stack([k, k + 1, k + n_seg + 2, k, k + n_seg + 2, k + n_seg + 1]).reshape(-1)
            self.add_raw(mat_or_tile, np.vstack([p0, p1]), np.vstack([n0, n1]), uv, tris, rot=rot, offset=center)

    def add_tube_between(
        self,
        mat_or_tile: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 12,
        caps: bool = True,
    ) -> None:
        a = np.asarray(p0, dtype=np.float32)
        b = np.asarray(p1, dtype=np.float32)
        d = b - a
        length = float(np.linalg.norm(d))
        if length < 1e-5:
            return
        self.add_cylinder(
            mat_or_tile, r0, r0 if r1 is None else r1, length,
            n_seg=n_seg, axis="y", center=0.5 * (a + b), cap_bot=caps, cap_top=caps, u_panels=2, rot=_basis_from_dir(d)
        )

    def add_planar_disc_y(
        self,
        mat_or_tile: str,
        radius: float,
        y: float,
        n_seg: int = 96,
    ) -> None:
        """Top-facing planar disc at height y with exact polar-to-square UV [0..1] (for CataclysmSandMandala!)."""
        ang = np.linspace(0.0, TAU, n_seg, endpoint=False, dtype=np.float32)
        ca, sa = np.cos(ang), np.sin(ang)
        # Concentric rings so normal & tangent fields are completely smooth across the 9.2m disc
        rings = [0.0, 0.25, 0.55, 0.82, 1.0]
        pos_l = [np.array([[0.0, y, 0.0]], dtype=np.float32)]
        uv_l = [np.array([[0.5, 0.5]], dtype=np.float32)]
        for rf in rings[1:]:
            pos_l.append(np.column_stack([radius * rf * ca, np.full(n_seg, y, np.float32), radius * rf * sa]))
            uv_l.append(np.column_stack([0.5 + 0.492 * rf * ca, 0.5 + 0.492 * rf * sa]))
        pos = np.vstack(pos_l)
        uv = np.vstack(uv_l)
        nrm = np.tile(np.array([[0.0, 1.0, 0.0]], dtype=np.float32), (len(pos), 1))
        tris: List[Tuple[int, int, int]] = []
        # Center fan (CCW around +Y: (0, k_next, k))
        for k in range(n_seg):
            kn = (k + 1) % n_seg
            tris.append((0, 1 + kn, 1 + k))
        for r_i in range(len(rings) - 2):
            b0 = 1 + r_i * n_seg
            b1 = 1 + (r_i + 1) * n_seg
            for k in range(n_seg):
                kn = (k + 1) % n_seg
                tris.append((b0 + k, b0 + kn, b1 + kn))
                tris.append((b0 + k, b1 + kn, b1 + k))
        self.add_raw(mat_or_tile, pos, nrm, uv, np.asarray(tris, dtype=np.uint32).reshape(-1))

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
            pos, nrm, uv = pos[first_idx], nrm[first_idx], uv[first_idx]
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

            assert np.all(np.isfinite(pos)) and np.all(np.isfinite(nrm)) and np.all(np.isfinite(tangent))
            out.append({"material": mat, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


def make_convex_cylinder_collider(radius: float, y0: float, y1: float, cx: float = 0.0, cz: float = 0.0, n_seg: int = 16) -> Dict[str, np.ndarray]:
    ang = np.linspace(0.0, TAU, n_seg, endpoint=False, dtype=np.float32)
    sa, ca = np.sin(ang), np.cos(ang)
    bot = np.column_stack([cx + radius * sa, np.full(n_seg, y0, np.float32), cz + radius * ca])
    top = np.column_stack([cx + radius * sa, np.full(n_seg, y1, np.float32), cz + radius * ca])
    pos = np.vstack([bot, top, [[cx, y0, cz]], [[cx, y1, cz]]]).astype(np.float32)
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


def make_convex_box_collider(size: Tuple[float, float, float], y0: float, cx: float = 0.0, cz: float = 0.0) -> Dict[str, np.ndarray]:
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


class NodeSpec:
    def __init__(
        self,
        name: str,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[Tuple[float, float, float, float]] = None,
        visual: Optional[HeroMeshBuilder] = None,
        collider: Optional[Dict[str, np.ndarray]] = None,
        children: Optional[List["NodeSpec"]] = None,
    ) -> None:
        self.name = name
        self.translation = translation
        self.rotation_quat = rotation_quat
        self.visual = visual
        self.collider = collider
        self.children: List["NodeSpec"] = children or []


def export_centerpiece_glb(
    out_path: Path,
    scene_name: str,
    roots: List[NodeSpec],
    atlas_blobs: Dict[str, bytes],
    extra_tex_sets: Optional[Dict[str, Dict[str, Tuple[bytes, str, str]]]] = None,
    animations_spec: Optional[List[Dict[str, Any]]] = None,
) -> Dict[str, Any]:
    """
    Packs single-root or multi-root NodeSpec hierarchies into a standalone binary glTF 2.0 (.glb).
    Verifies:
      - 100% globally unique Node3D names
      - Zero `-convcolonly` colliders under any `Pivot_*` branch
      - Every visual primitive has POSITION, NORMAL, TANGENT, TEXCOORD_0, real PBR textures, and zero COLOR_0
      - Exact `min_y = 0.000 m` on every root hierarchy!
    """
    seen_names: set[str] = set()

    def _audit(nd: NodeSpec, in_pivot: bool) -> None:
        assert nd.name not in seen_names, f"Duplicate Node3D name '{nd.name}' in {out_path.name}!"
        seen_names.add(nd.name)
        now_piv = in_pivot or nd.name.startswith("Pivot_")
        if nd.name.startswith("Pivot_"):
            assert nd.visual is None and nd.collider is None, f"Pivot '{nd.name}' must be an empty Node3D!"
        if nd.collider is not None or nd.name.endswith("-convcolonly"):
            assert not now_piv, f"Illegal collider '{nd.name}' placed under Pivot_*!"
        for ch in nd.children:
            _audit(ch, now_piv)

    for r in roots:
        _audit(r, False)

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
        arr_c = np.ascontiguousarray(arr)
        if np.issubdtype(arr_c.dtype, np.floating):
            assert np.all(np.isfinite(arr_c)), f"NaN/Inf in {out_path.name} accessor!"
        bv = _append_bv(arr_c.tobytes(), target=target)
        acc: Dict[str, Any] = {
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

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    # Sampler 0: CLAMP_TO_EDGE (for atlases, decals, maps, mandala), Sampler 1: REPEAT (for brocade trim)
    samplers = [
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071},
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 33071},
    ]

    def _add_tex(name: str, raw: bytes, mime: str, sampler_idx: int = 0) -> int:
        bv_i = _append_bv(raw, target=None)
        img_i = len(images)
        images.append({"name": name, "bufferView": bv_i, "mimeType": mime})
        t_i = len(textures)
        textures.append({"sampler": sampler_idx, "source": img_i})
        return t_i

    t_a_alb = _add_tex("longsong_atlas_albedo", atlas_blobs["alb_jpg"], "image/jpeg", 0)
    t_a_orm = _add_tex("longsong_atlas_orm", atlas_blobs["orm_jpg"], "image/jpeg", 0)
    t_a_nrm = _add_tex("longsong_atlas_normal", atlas_blobs["nrm_jpg"], "image/jpeg", 0)
    t_a_emi = _add_tex("longsong_atlas_emissive", atlas_blobs["emi_jpg"], "image/jpeg", 0)

    mat_defs: Dict[str, Dict[str, Any]] = {
        "mat_longsong_atlas": {
            "name": "mat_longsong_atlas",
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": t_a_alb},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": t_a_orm},
            },
            "normalTexture": {"index": t_a_nrm, "scale": 1.0},
            "occlusionTexture": {"index": t_a_orm, "strength": 0.85},
            "emissiveTexture": {"index": t_a_emi},
            "emissiveFactor": [1.8, 1.8, 1.8],
            "doubleSided": False,
        },
        "mat_cobalt_glass": {
            "name": "mat_cobalt_glass",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 0.42],
                "baseColorTexture": {"index": t_a_alb},
                "metallicFactor": 0.25,
                "roughnessFactor": 0.35,
                "metallicRoughnessTexture": {"index": t_a_orm},
            },
            "normalTexture": {"index": t_a_nrm, "scale": 0.5},
            "occlusionTexture": {"index": t_a_orm, "strength": 0.5},
            "emissiveTexture": {"index": t_a_emi},
            "emissiveFactor": [0.6, 0.6, 0.6],
        },
        "mat_clear_map_glass": {
            "name": "mat_clear_map_glass",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 0.06],
                "baseColorTexture": {"index": t_a_alb},
                "metallicFactor": 0.05,
                "roughnessFactor": 0.08,
                "metallicRoughnessTexture": {"index": t_a_orm},
            },
            "normalTexture": {"index": t_a_nrm, "scale": 0.12},
            "occlusionTexture": {"index": t_a_orm, "strength": 0.2},
        },
        "mat_ritual_flame_fallback": {
            "name": "mat_ritual_flame_fallback",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 0.72, 0.28, 0.86],
                "baseColorTexture": {"index": t_a_alb},
                "metallicFactor": 0.0,
                "roughnessFactor": 0.9,
                "metallicRoughnessTexture": {"index": t_a_orm},
            },
            "normalTexture": {"index": t_a_nrm, "scale": 0.3},
            "emissiveTexture": {"index": t_a_emi},
            "emissiveFactor": [2.8, 1.6, 0.5],
        },
        "mat_incense_smoke_fallback": {
            "name": "mat_incense_smoke_fallback",
            "alphaMode": "BLEND",
            "doubleSided": True,
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.82, 0.85, 0.92, 0.34],
                "baseColorTexture": {"index": t_a_alb},
                "metallicFactor": 0.0,
                "roughnessFactor": 0.95,
                "metallicRoughnessTexture": {"index": t_a_orm},
            },
            "normalTexture": {"index": t_a_nrm, "scale": 0.25},
        },
    }

    if extra_tex_sets:
        for mat_name, mspec in extra_tex_sets.items():
            samp_i = 1 if mspec.get("repeat") else 0  # type: ignore[arg-type]
            ta = _add_tex(f"{mat_name}_alb", mspec["alb"][0], mspec["alb"][1], samp_i)
            to = _add_tex(f"{mat_name}_orm", mspec["orm"][0], mspec["orm"][1], samp_i)
            tn = _add_tex(f"{mat_name}_nrm", mspec["nrm"][0], mspec["nrm"][1], samp_i)
            m_entry: Dict[str, Any] = {
                "name": mat_name,
                "pbrMetallicRoughness": {
                    "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                    "baseColorTexture": {"index": ta},
                    "metallicFactor": 1.0,
                    "roughnessFactor": 1.0,
                    "metallicRoughnessTexture": {"index": to},
                },
                "normalTexture": {"index": tn, "scale": 1.0},
                "occlusionTexture": {"index": to, "strength": 0.85},
                "doubleSided": bool(mspec.get("doubleSided", False)),
            }
            if "alphaMode" in mspec:
                m_entry["alphaMode"] = mspec["alphaMode"][0]  # type: ignore[index]
                if m_entry["alphaMode"] == "MASK":
                    m_entry["alphaCutoff"] = 0.35
            if "emi" in mspec:
                te = _add_tex(f"{mat_name}_emi", mspec["emi"][0], mspec["emi"][1], samp_i)
                m_entry["emissiveTexture"] = {"index": te}
                m_entry["emissiveFactor"] = [1.85, 1.85, 1.85]
            mat_defs[mat_name] = m_entry

    # Compile all visual meshes first so we only emit referenced materials
    compiled_vis: Dict[int, List[Dict[str, Any]]] = {}
    used_mat_names: List[str] = []

    def _collect_mats(nd: NodeSpec) -> None:
        if nd.visual is not None:
            prims = nd.visual.compile_primitives()
            compiled_vis[id(nd)] = prims
            for p in prims:
                mn = p["material"]
                assert mn in mat_defs, f"Unknown material '{mn}' in {out_path.name}!"
                if mn not in used_mat_names:
                    used_mat_names.append(mn)
        for ch in nd.children:
            _collect_mats(ch)

    for r in roots:
        _collect_mats(r)

    materials_list = [mat_defs[m] for m in used_mat_names]
    mat_idx_map = {m: i for i, m in enumerate(used_mat_names)}
    # Strict PBR invariant check: ZERO materials without baseColorTexture + metallicRoughnessTexture + normalTexture!
    for m_obj in materials_list:
        pbr = m_obj["pbrMetallicRoughness"]
        assert "baseColorTexture" in pbr and "metallicRoughnessTexture" in pbr and "normalTexture" in m_obj, (
            f"Material {m_obj['name']} missing full PBR texture trio!"
        )

    meshes: List[Dict[str, Any]] = []
    nodes: List[Dict[str, Any]] = []
    name_to_node_idx: Dict[str, int] = {}
    total_tris = 0
    root_bounds: Dict[str, Tuple[np.ndarray, np.ndarray]] = {}

    def _emit_subtree(spec: NodeSpec, p_rot: np.ndarray, p_pos: np.ndarray, pts_accum: List[np.ndarray]) -> int:
        nonlocal total_tris
        n_idx = len(nodes)
        name_to_node_idx[spec.name] = n_idx
        nd_json: Dict[str, Any] = {
            "name": spec.name,
            "translation": [round(float(v), 5) for v in spec.translation],
        }
        l_rot = np.eye(3, dtype=np.float32)
        if spec.rotation_quat is not None:
            nd_json["rotation"] = [round(float(v), 6) for v in spec.rotation_quat]
            l_rot = _quat_to_mat3(spec.rotation_quat)
        w_rot = p_rot @ l_rot
        w_pos = p_pos + p_rot @ np.asarray(spec.translation, dtype=np.float32)
        nodes.append(nd_json)

        if id(spec) in compiled_vis:
            prims = compiled_vis[id(spec)]
            if prims:
                g_prims: List[Dict[str, Any]] = []
                for p in prims:
                    pos, nrm, tan, uv, idx = p["pos"], p["nrm"], p["tan"], p["uv"], p["idx"]
                    pts_accum.append(pos @ w_rot.T + w_pos)
                    a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
                    a_nrm = _append_acc(nrm, 5126, "VEC3", 34962)
                    a_tan = _append_acc(tan, 5126, "VEC4", 34962)
                    a_uv = _append_acc(uv, 5126, "VEC2", 34962)
                    a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                    total_tris += len(idx) // 3
                    g_prims.append({
                        "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                        "indices": a_idx,
                        "material": mat_idx_map[p["material"]],
                        "mode": 4,
                    })
                nd_json["mesh"] = len(meshes)
                meshes.append({"name": f"{spec.name}_Mesh", "primitives": g_prims})
        elif spec.collider is not None:
            col = spec.collider
            a_pos = _append_acc(col["pos"], 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(col["nrm"], 5126, "VEC3", 34962)
            a_idx = _append_acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            total_tris += len(col["idx"]) // 3
            nd_json["mesh"] = len(meshes)
            meshes.append({"name": f"{spec.name}_ColMesh", "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm}, "indices": a_idx, "mode": 4}]})

        if spec.children:
            ch_indices = [_emit_subtree(ch, w_rot, w_pos, pts_accum) for ch in spec.children]
            nd_json["children"] = ch_indices
        return n_idx

    root_indices: List[int] = []
    for r in roots:
        r_pts: List[np.ndarray] = []
        ri = _emit_subtree(r, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32), r_pts)
        root_indices.append(ri)
        assert r_pts, f"Root '{r.name}' has zero visual vertices!"
        all_p = np.vstack(r_pts)
        bmin, bmax = all_p.min(axis=0), all_p.max(axis=0)
        assert abs(float(bmin[1])) <= 1.5e-3, f"{out_path.name} :: {r.name} min_y={bmin[1]:+.5f} != 0.000 m!"
        root_bounds[r.name] = (bmin, bmax)

    animations_gltf: List[Dict[str, Any]] = []
    if animations_spec:
        for anim in animations_spec:
            t_acc = _append_acc(np.asarray(anim["times"], dtype=np.float32), 5126, "SCALAR", None, with_minmax=True)
            a_samplers: List[Dict[str, Any]] = []
            a_channels: List[Dict[str, Any]] = []
            for target_node, quat_arr in anim.get("rotations", {}).items():
                q_acc = _append_acc(np.asarray(quat_arr, dtype=np.float32), 5126, "VEC4", None)
                s_idx = len(a_samplers)
                a_samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                a_channels.append({"sampler": s_idx, "target": {"node": name_to_node_idx[target_node], "path": "rotation"}})
            for target_node, trs_arr in anim.get("translations", {}).items():
                v_acc = _append_acc(np.asarray(trs_arr, dtype=np.float32), 5126, "VEC3", None, with_minmax=True)
                s_idx = len(a_samplers)
                a_samplers.append({"input": t_acc, "output": v_acc, "interpolation": "LINEAR"})
                a_channels.append({"sampler": s_idx, "target": {"node": name_to_node_idx[target_node], "path": "translation"}})
            animations_gltf.append({
                "name": anim["name"],
                "samplers": a_samplers,
                "channels": a_channels,
                "extras": {"loop": bool(anim.get("loop", False))},
            })

    gltf: Dict[str, Any] = {
        "asset": {"version": "2.0", "generator": "Krator build_longsong_centerpieces.py"},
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
    if animations_gltf:
        gltf["animations"] = animations_gltf

    json_bytes = json.dumps(gltf, separators=(",", ":"), allow_nan=False).encode("utf-8")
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

    return {
        "file": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
        "tris": total_tris,
        "mib": total_len / (1024.0 * 1024.0),
        "roots": root_bounds,
        "node_count": len(nodes),
        "animations": [a["name"] for a in animations_gltf],
    }


# ==============================================================================
# 6. BUILD THE 4 FOCAL HERO CENTERPIECE `.glb` ASSETS
# ==============================================================================

def build_glb_01_procrastinator_wheel(
    atlas_blobs: Dict[str, bytes],
    salvaged_png_rgba: bytes,
    salvaged_orm_jpg: bytes,
    salvaged_nrm_jpg: bytes,
) -> Dict[str, Any]:
    """
    1. `godot/data/oidong/longsong_procrastinator_wheel.glb`
       - Stepped basalt & dark-iron bearing plinth (`19.6 x 19.6 m`, `r = 9.80 m`) + central axle reaching `y = 26.00 m`
         + salvaged English/Xanadui chassis calibration plates (`PROCRASTINATOR MK-IV`, `SYNC DRIFT`).
       - `WheelPlinthCollider-convcolonly` on stationary root (`ProcrastinatorRoot`).
       - `Pivot_WheelDrum`:
           * `WheelIntactGroup`: `9.0 m` outer radius gilded-brass & dark-iron chrono-wheel, nested involute gear-teeth,
             12 dragon-scroll spokes, `GlyphBand_0..2` w/ emissive glow, and 3 keeper push-bars extending to `r = 10.6 m` at `y = 1.25 m`.
           * `WheelFracturedGroup`: canted/cracked bronze rim segments, jammed gear sector, snapped push-bar, dimmed/charred glyph bands.
       - Embedded `AnimationPlayer`: `wheel_intact_loop` & `wheel_fracture_halt` (`>= 12 cm` clearance everywhere!).
    """
    print("[GLB 1/4] Building longsong_procrastinator_wheel.glb ...")

    # --- A. Stationary Plinth, Central Axle & Salvaged Calibration Plates (`y = 0.000 .. 26.000 m`) ---
    static_mb = HeroMeshBuilder("PlinthAndAxleStatic")
    # Outer keeper walk-track basalt plinth (r = 5.00..9.80 m -> exact 19.60 m diameter, height y = 0.000..0.420 m)
    static_mb.add_annulus("basalt_dressed", 5.00, 9.80, 0.000, 0.420, n_seg=64, u_panels=8, bevel=0.06)
    static_mb.add_annulus("gilt_brass", 9.62, 9.80, 0.360, 0.435, n_seg=64, u_panels=8)
    # Stepped inner dark-iron & obsidian thrust-bearing pedestal (r = 0.90..5.10 m, y = 0.000..1.040 m)
    static_mb.add_annulus("obsidian_flaked", 3.40, 5.10, 0.420, 0.760, n_seg=48, u_panels=6, bevel=0.05)
    static_mb.add_annulus("dark_iron", 0.90, 3.55, 0.420, 1.040, n_seg=48, u_panels=6, bevel=0.05)
    static_mb.add_annulus("verdigris_stasis", 2.95, 3.35, 1.020, 1.055, n_seg=48, u_panels=6)

    # Central stationary forged dark-iron axle column (r = 0.90 m, y = 0.000..26.000 m)
    static_mb.add_cylinder("dark_iron", 0.90, 0.90, 26.000, n_seg=28, center=(0.0, 13.000, 0.0), cap_bot=True, cap_top=True, u_panels=4)
    # Upper vault-crown bearing collar & gilded finial cap (y = 24.550..26.000 m; >= 18 cm clear above rotating wheel top 24.35 m!)
    static_mb.add_annulus("dark_iron", 0.90, 3.30, 24.550, 25.350, n_seg=40, u_panels=6, bevel=0.06)
    static_mb.add_annulus("basalt_dressed", 0.90, 4.40, 25.350, 26.000, n_seg=48, u_panels=6, bevel=0.06)
    static_mb.add_annulus("gilt_brass", 3.20, 3.42, 24.520, 24.680, n_seg=40, u_panels=6)

    # 4 Stationary reaction-stator plinths with salvaged pre-Cataclysm `PROCRASTINATOR MK-IV` & `SYNC DRIFT` plates at r = 5.08 m (facing outward)
    for p_i in range(4):
        ang = p_i * 0.5 * math.pi
        ry = _rot_y(ang)
        px, pz = 4.88 * math.sin(ang), 4.88 * math.cos(ang)
        static_mb.add_box("dark_iron", (1.42, 0.52, 0.28), center=(px, 0.68, pz), rot=ry)
        # Mount salvaged decal quad 1.5 cm proud of front face (+Z outward along ang)
        qx, qz = 5.035 * math.sin(ang), 5.035 * math.cos(ang)
        uv_r = (0.02, 0.02, 0.98, 0.24) if p_i % 2 == 0 else (0.02, 0.26, 0.49, 0.48)
        static_mb.add_quad_panel("mat_salvaged_decal", 1.24, 0.34, center=(qx, 0.70, qz), rot=ry, uv_rect=uv_r)

    # --- B. `WheelIntactGroup` (`r_wheel = 9.0 m`, 3 keeper push-bars out to `r = 10.6 m` at `y = 1.25 m`, `y in [1.16..24.35 m]`) ---
    intact_body = HeroMeshBuilder("WheelIntactBody")
    # Central rotating bronze hub sleeve (r_in = 1.08 m -> 18 cm radial clearance around r=0.90 m axle; y = 1.18..24.20 m -> 14 cm above pedestal!)
    intact_body.add_annulus("procrastinator_bronze", 1.08, 1.85, 1.18, 24.20, n_seg=32, u_panels=4, bevel=0.05)
    for hy in (2.60, 12.60, 22.40):
        intact_body.add_annulus("gilt_brass", 1.08, 2.25, hy - 0.35, hy + 0.35, n_seg=32, u_panels=4, bevel=0.05)

    # Monumental 9.0 m outer radius Procrastinator chrono-drum shell (r = 8.45..8.96 m, y = 3.10..22.10 m)
    intact_body.add_annulus("procrastinator_bronze", 8.45, 8.96, 3.10, 22.10, n_seg=64, u_panels=12, bevel=0.06)
    # Heavy gilded-brass torus rims & cornice moldings at bottom (y=3.10), mid (y=9.4, 15.8), and top (y=22.10)
    for ry_m, r_maj, r_min in [(3.10, 9.00, 0.28), (9.40, 8.98, 0.16), (15.80, 8.98, 0.16), (22.10, 9.00, 0.28)]:
        intact_body.add_torus("gilt_brass", r_maj, r_min, n_maj=64, n_min=10, offset=(0.0, ry_m, 0.0))

    # Pagoda-stepped gilded bronze canopy crown (y = 22.10..24.35 m, r = 9.00 -> 1.85 m)
    intact_body.add_lathe(
        "gilt_brass",
        [(9.00, 22.15), (9.12, 22.35), (6.40, 23.15), (6.52, 23.30), (3.80, 23.95), (1.85, 24.35), (1.85, 22.15), (9.00, 22.15)],
        n_seg=64, axis="y", u_panels=8,
    )

    # Nested involute gear-teeth rings (lower planetary gear r = 7.45..7.95 m at y = 2.65 m, 48 teeth; upper gear r = 7.60..8.10 m at y = 22.45 m, 48 teeth)
    intact_body.add_annulus("dark_iron", 6.85, 7.55, 2.40, 2.90, n_seg=48, u_panels=8, bevel=0.03)
    intact_body.add_annulus("dark_iron", 7.00, 7.65, 22.20, 22.65, n_seg=48, u_panels=8, bevel=0.03)
    for t_i in range(48):
        ta = t_i * TAU / 48.0
        r_t = _rot_y(ta)
        intact_body.add_box("gilt_brass", (0.24, 0.42, 0.48), center=(7.72 * math.sin(ta), 2.65, 7.72 * math.cos(ta)), rot=r_t)
        intact_body.add_box("gilt_brass", (0.24, 0.38, 0.46), center=(7.85 * math.sin(ta), 22.42, 7.85 * math.cos(ta)), rot=r_t)

    # 12 Sculpted Dragon-Scroll Radial Spokes (at lower deck y = 2.65 m & upper deck y = 22.25 m + 12 vertical outer bronze pilasters!)
    for s_i in range(12):
        sa = s_i * TAU / 12.0
        rs = _rot_y(sa)
        # Lower & upper radial spokes + S-curved dragon-scroll brackets
        for sy in (2.65, 22.20):
            p_in = (1.95 * math.sin(sa), sy, 1.95 * math.cos(sa))
            p_out = (8.55 * math.sin(sa), sy, 8.55 * math.cos(sa))
            intact_body.add_tube_between("procrastinator_bronze", p_in, p_out, 0.19, 0.15, n_seg=10, caps=False)
            # Dragon-scroll volute arches along spoke
            for r_v, s_sign in [(3.6, 1.0), (5.8, -1.0)]:
                intact_body.add_torus("gilt_brass", 0.52, 0.08, n_maj=16, n_min=6, axis="x", arc0=0.0, arc1=1.45 * math.pi, rot=rs, offset=(r_v * math.sin(sa), sy + s_sign * 0.32, r_v * math.cos(sa)))
        # Outer drum vertical pilaster rib
        intact_body.add_box("gilt_brass", (0.26, 18.80, 0.24), center=(9.01 * math.sin(sa), 12.60, 9.01 * math.cos(sa)), rot=rs)

    # 3 Keeper Push-Bars extending radially out to r = 10.60 m at y = 1.25 m (angles 30°, 150°, 270° -> >= 74 cm vertical clearance above 0.42 m walk-plinth!)
    push_angles = [math.pi / 6.0, 5.0 * math.pi / 6.0, 1.5 * math.pi]
    for b_a in push_angles:
        rb = _rot_y(b_a)
        # Horizontal rosewood/teak & brass keeper push-beam from r = 6.30 m out to r = 10.60 m at y = 1.25 m
        p_in_b = (6.30 * math.sin(b_a), 1.25, 6.30 * math.cos(b_a))
        p_out_b = (10.52 * math.sin(b_a), 1.25, 10.52 * math.cos(b_a))
        intact_body.add_tube_between("oidong_teak", p_in_b, p_out_b, 0.095, 0.085, n_seg=12, caps=True)
        intact_body.add_sphere("gilt_brass", 0.11, center=(10.50 * math.sin(b_a), 1.25, 10.50 * math.cos(b_a)), n_seg=14, n_rings=8)
        # Twin cast-bronze drop-hangers descending cleanly from lower wheel rim (y = 2.85 m) to push-bar (y = 1.25 m)
        for r_st in (6.65, 8.65):
            intact_body.add_tube_between(
                "procrastinator_bronze",
                (r_st * math.sin(b_a), 2.85, r_st * math.cos(b_a)),
                (r_st * math.sin(b_a), 1.25, r_st * math.cos(b_a)),
                0.11, 0.095, n_seg=10, caps=True,
            )
            intact_body.add_torus("gilt_brass", 0.13, 0.035, n_maj=14, n_min=6, axis="z", rot=rb, offset=(r_st * math.sin(b_a), 1.25, r_st * math.cos(b_a)))

    # 3 Concentric Incised Xanadui Glyph Bands (`GlyphBand_0..2`) w/ Emissive Glow
    glyph_band_nodes: List[NodeSpec] = []
    band_specs = [
        ("GlyphBand_0", 5.20, 7.60, 8.96, 9.04),
        ("GlyphBand_1", 11.40, 13.80, 8.96, 9.04),
        ("GlyphBand_2", 17.60, 20.00, 8.96, 9.04),
    ]
    for gb_name, y_lo, y_hi, r_i, r_o in band_specs:
        gbm = HeroMeshBuilder(gb_name)
        gbm.add_annulus("glyph_band_burning", r_i, r_o, y_lo, y_hi, n_seg=64, u_panels=12, bevel=0.02)
        glyph_band_nodes.append(NodeSpec(gb_name, visual=gbm))

    # --- C. `WheelFracturedGroup` (for `--break-procrastinator`: canted/cracked rim segments, jammed gear sector, snapped push-bar, charred glyph bands) ---
    frac_body = HeroMeshBuilder("WheelFracturedBody")
    canted_rot = _rot_z(math.radians(3.4)) @ _rot_x(math.radians(-2.2))
    frac_center = np.array([0.0, 12.60, 0.0], dtype=np.float32)

    def _canted_pt(pt: Tuple[float, float, float]) -> np.ndarray:
        v = np.asarray(pt, dtype=np.float32) - frac_center
        return frac_center + canted_rot @ v

    # Hub & fractured 6-sector bronze drum (with cracked gap fractures between canted bronze rim sectors!)
    frac_body.add_annulus("charred_bronze", 1.12, 1.85, 1.25, 24.05, n_seg=28, u_panels=4, bevel=0.04)
    for sec_i in range(6):
        t0 = sec_i * TAU / 6.0 + 0.03
        t1 = (sec_i + 1) * TAU / 6.0 - 0.04
        sec_tilt = canted_rot @ _rot_x(0.025 if sec_i % 2 == 0 else -0.03)
        r_drop = -0.18 if sec_i == 2 else 0.0
        frac_body.add_annulus("charred_bronze", 8.40, 8.94, 3.20 + r_drop, 21.95 + r_drop, n_seg=12, u_panels=2, theta0=t0, theta1=t1, rot=sec_tilt)
        frac_body.add_torus("procrastinator_bronze", 8.98, 0.26, n_maj=12, n_min=8, arc0=t0, arc1=t1, rot=sec_tilt, offset=(0.0, 3.20 + r_drop, 0.0))
        frac_body.add_torus("procrastinator_bronze", 8.98, 0.26, n_maj=12, n_min=8, arc0=t0, arc1=t1, rot=sec_tilt, offset=(0.0, 21.95 + r_drop, 0.0))

    # Buckled upper canopy & jammed gear sector with sheared bronze teeth
    frac_body.add_lathe(
        "charred_bronze",
        [(8.92, 22.00), (6.30, 23.00), (3.70, 23.80), (1.85, 24.18), (1.85, 22.00), (8.92, 22.00)],
        n_seg=48, axis="y", u_panels=6, rot=canted_rot,
    )
    frac_body.add_annulus("dark_iron", 6.85, 7.55, 2.45, 2.92, n_seg=40, u_panels=6, rot=canted_rot)
    for t_i in range(40):
        if 12 <= t_i <= 16:
            continue  # Sheared-off gear sector!
        ta = t_i * TAU / 40.0
        frac_body.add_box("charred_bronze", (0.24, 0.38, 0.44), center=_canted_pt((7.70 * math.sin(ta), 2.68, 7.70 * math.cos(ta))), rot=canted_rot @ _rot_y(ta))
    # Jammed iron wedge bar caught in the sheared gear sector
    frac_body.add_box("dark_iron", (0.42, 0.55, 1.85), center=(7.45 * math.sin(2.2), 2.55, 7.45 * math.cos(2.2)), rot=_rot_y(2.2) @ _rot_x(0.35))

    # Fractured spokes + 2 intact push-bars & 1 snapped/splintered push-bar stub (staying >= 50 cm above 0.42 m plinth!)
    for s_i in range(12):
        sa = s_i * TAU / 12.0
        if s_i == 4:
            # Snapped spoke!
            frac_body.add_tube_between("charred_bronze", (1.95 * math.sin(sa), 2.70, 1.95 * math.cos(sa)), (5.20 * math.sin(sa), 2.45, 5.20 * math.cos(sa)), 0.18, 0.12, n_seg=8)
        else:
            frac_body.add_tube_between("charred_bronze", (1.95 * math.sin(sa), 2.70, 1.95 * math.cos(sa)), _canted_pt((8.48 * math.sin(sa), 2.75, 8.48 * math.cos(sa))), 0.18, 0.14, n_seg=8)
            frac_body.add_tube_between("charred_bronze", (1.95 * math.sin(sa), 22.05, 1.95 * math.cos(sa)), _canted_pt((8.48 * math.sin(sa), 22.05, 8.48 * math.cos(sa))), 0.18, 0.14, n_seg=8)

    for idx_b, b_a in enumerate(push_angles):
        if idx_b == 0:
            # Snapped keeper push-bar stub at r = 6.3..8.3 m (outer handle sheared off, >= 52 cm above outer plinth!)
            frac_body.add_tube_between("oidong_teak", (6.30 * math.sin(b_a), 1.28, 6.30 * math.cos(b_a)), (8.35 * math.sin(b_a), 0.96, 8.35 * math.cos(b_a)), 0.095, 0.055, n_seg=10)
            frac_body.add_tube_between("charred_bronze", (6.65 * math.sin(b_a), 2.85, 6.65 * math.cos(b_a)), (6.65 * math.sin(b_a), 1.26, 6.65 * math.cos(b_a)), 0.11, 0.095, n_seg=8)
        else:
            frac_body.add_tube_between("oidong_teak", (6.30 * math.sin(b_a), 1.32, 6.30 * math.cos(b_a)), (10.35 * math.sin(b_a), 1.32, 10.35 * math.cos(b_a)), 0.095, 0.085, n_seg=10)
            for r_st in (6.65, 8.55):
                frac_body.add_tube_between("charred_bronze", (r_st * math.sin(b_a), 2.88, r_st * math.cos(b_a)), (r_st * math.sin(b_a), 1.32, r_st * math.cos(b_a)), 0.11, 0.095, n_seg=8)

    frac_band_nodes: List[NodeSpec] = []
    for fb_i, (_, y_lo, y_hi, r_i, r_o) in enumerate(band_specs):
        fb_name = f"GlyphBandFractured_{fb_i}"
        fbm = HeroMeshBuilder(fb_name)
        fbm.add_annulus("glyph_band_charred", r_i - 0.02, r_o - 0.02, y_lo, y_hi, n_seg=48, u_panels=8, rot=canted_rot)
        frac_band_nodes.append(NodeSpec(fb_name, visual=fbm))

    # Stationary plinth collider (r = 8.40 m, y = 0.00..1.05 m so keepers can walk the outer r = 8.5..10.6 m push-bar track!)
    plinth_col = make_convex_cylinder_collider(8.40, 0.00, 1.05, n_seg=20)

    root = NodeSpec(
        "ProcrastinatorRoot",
        children=[
            NodeSpec("PlinthAndAxleStatic", visual=static_mb),
            NodeSpec("WheelPlinthCollider-convcolonly", collider=plinth_col),
            NodeSpec(
                "Pivot_WheelDrum",
                children=[
                    NodeSpec("WheelIntactGroup", children=[NodeSpec("WheelIntactBody", visual=intact_body), *glyph_band_nodes]),
                    NodeSpec("WheelFracturedGroup", children=[NodeSpec("WheelFracturedBody", visual=frac_body), *frac_band_nodes]),
                ],
            ),
        ],
    )

    # Embedded AnimationPlayer clips:
    # 1. `wheel_intact_loop` (20.0s full 360-deg clockwise/CCW steady turn, 9 keyframes so linear quat slerp is exact)
    n_k = 9
    loop_times = np.linspace(0.0, 20.0, n_k, dtype=np.float32)
    loop_quats = np.array([_quat_axis_angle((0.0, 1.0, 0.0), k * TAU / (n_k - 1)) for k in range(n_k)], dtype=np.float32)

    # 2. `wheel_fracture_halt` (2.2s violent gear-jam shudder & recoil stop)
    halt_times = np.array([0.0, 0.45, 0.62, 0.82, 1.05, 1.35, 1.75, 2.20], dtype=np.float32)
    halt_angs = [-0.28, 0.04, -0.045, 0.022, -0.012, 0.005, -0.002, 0.0]
    halt_quats = np.array([_quat_axis_angle((0.0, 1.0, 0.0), a) for a in halt_angs], dtype=np.float32)

    anims = [
        {"name": "wheel_intact_loop", "times": loop_times, "rotations": {"Pivot_WheelDrum": loop_quats}, "loop": True},
        {"name": "wheel_fracture_halt", "times": halt_times, "rotations": {"Pivot_WheelDrum": halt_quats}, "loop": False},
    ]

    extra = {
        "mat_salvaged_decal": {
            "alb": (salvaged_png_rgba, "image/png"),
            "orm": (salvaged_orm_jpg, "image/jpeg"),
            "nrm": (salvaged_nrm_jpg, "image/jpeg"),
            "alphaMode": ("MASK", ""),
        }
    }
    return export_centerpiece_glb(OIDONG_DIR / "longsong_procrastinator_wheel.glb", "LongsongProcrastinatorWheel", [root], atlas_blobs, extra_tex_sets=extra, animations_spec=anims)


def build_glb_02_vault_seals_kit(
    atlas_blobs: Dict[str, bytes],
    xanadui_png_rgba: bytes,
    xanadui_orm_jpg: bytes,
    xanadui_nrm_jpg: bytes,
    salvaged_png_rgba: bytes,
    salvaged_orm_jpg: bytes,
    salvaged_nrm_jpg: bytes,
) -> Dict[str, Any]:
    """
    2. `godot/data/oidong/longsong_vault_seals_kit.glb` (11 globally-unique multi-root assets):
       - `VaultLattice_Intact` (`7.60 x 0.60 x 11.00 m`, `min_y = 0.000 m`): wide-open center (`x in [-2.65, +2.65] m`, `y in [0.10, 9.10] m` 100% unobstructed!)
         + 3 glowing Xanadui seal medallions + `Socket_SealGlow_0..2` + `LS` containment tag plate + `VaultLatticeCollider-convcolonly`.
       - `VaultLattice_Breached` (`7.60 x 1.80 x 11.00 m`, `min_y = 0.000 m`): violently buckled/parted bars across `z in [-0.90, +0.90] m`.
       - `SealPedestal_Base` (`3.20 x 3.20 x 0.35 m`, `min_y = 0.000 m`): engraved obsidian/brass Krator seal floor medallion.
       - `SealPlaque_LS001`..`SealPlaque_LS008` (`min_y = 0.000 m`): exact `LS-001..LS-008` salvaged brass plates + Xanadui seal wards + subtle thematic plinth accents.
    """
    print("[GLB 2/4] Building longsong_vault_seals_kit.glb (11 multi-root nodes) ...")

    roots: List[NodeSpec] = []

    # --- Root 1: `VaultLattice_Intact` (exact 7.60 x 0.60 x 11.00 m, central 5.30 x 9.00 m portal 100% OPEN!) ---
    lat_i = HeroMeshBuilder("VaultLatticeIntactVisual")
    # Low bronze & obsidian threshold sill (7.60 x 0.09 x 0.60 m -> exact X=7.60, Z=0.60, min_y=0.000)
    lat_i.add_box("obsidian_flaked", (7.60, 0.09, 0.60), center=(0.0, 0.045, 0.0))
    # Twin sculpted obsidian & etched-bronze outer jamb piers (x = ±3.48 m, width 0.64 m -> outer edge ±3.80 m, inner edge ±3.16 m)
    for sx in (-1.0, 1.0):
        lat_i.add_box("obsidian_flaked", (0.64, 10.91, 0.58), center=(sx * 3.48, 5.545, 0.0))
        for ry_band in (1.80, 4.50, 7.20, 9.10):
            lat_i.add_box("gilt_brass", (0.68 * 0.94, 0.18, 0.60), center=(sx * 3.46, ry_band, 0.0))
        # Outer side-margin bronze containment bars ONLY at |x| = 2.76 m and 2.98 m (leaving [-2.68, +2.68] m 100% wide open!)
        for bx in (2.74, 2.98):
            lat_i.add_cylinder("procrastinator_bronze", 0.065, 0.065, 9.10, n_seg=12, center=(sx * bx, 4.64, 0.0))
        for ty in (2.40, 5.20, 8.00):
            lat_i.add_box("procrastinator_bronze", (0.58, 0.11, 0.14), center=(sx * 2.92, ty, 0.0))
        # Curved bronze arch spandrel knees at top corners (y = 8.20..9.20 m, |x| = 2.25..3.15 m)
        lat_i.add_tube_between("gilt_brass", (sx * 3.15, 8.15, 0.0), (sx * 2.15, 9.22, 0.0), 0.11, 0.09, n_seg=10)

    # Monumental upper containment lintel frieze (y = 9.15..11.00 m -> exact max_y = 11.000 m!)
    lat_i.add_box("procrastinator_bronze", (7.60, 0.42, 0.56), center=(0.0, 9.36, 0.0))
    lat_i.add_box("obsidian_flaked", (7.52, 1.12, 0.48), center=(0.0, 10.13, 0.0))
    lat_i.add_box("gilt_brass", (7.60, 0.31, 0.60), center=(0.0, 10.845, 0.0))
    # Short vertical upper-frieze dentil bars above y = 9.55 m
    for ux in np.linspace(-2.50, 2.50, 11):
        lat_i.add_cylinder("gilt_brass", 0.055, 0.055, 1.12, n_seg=10, center=(float(ux), 10.13, 0.22))

    # 3 Glowing Xanadui Seal Medallions on the upper lintel arch (at x = -2.10, 0.00, +2.10 m, y = 9.85..10.05 m)
    med_positions = [(-2.10, 9.90, 0.26), (0.00, 10.05, 0.27), (+2.10, 9.90, 0.26)]
    for mx, my, mz in med_positions:
        lat_i.add_cylinder("gilt_brass", 0.54, 0.52, 0.08, n_seg=28, axis="z", center=(mx, my, mz - 0.02))
        lat_i.add_cylinder("glowing_seal_amber", 0.45, 0.45, 0.05, n_seg=28, axis="z", center=(mx, my, mz + 0.01), u_panels=1)

    # Salvaged `LS` containment tag plate + paper Xanadui talisman seal strip on right jamb pier (+Z front face)
    lat_i.add_quad_panel("mat_salvaged_decal", 0.48, 0.48, center=(3.48, 2.15, 0.296), uv_rect=(0.01, 0.51, 0.24, 0.74))
    lat_i.add_quad_panel("mat_xanadui_decal", 0.26, 0.82, center=(-3.48, 2.15, 0.296), uv_rect=(0.03, 0.52, 0.19, 0.98))

    roots.append(
        NodeSpec(
            "VaultLattice_Intact",
            children=[
                NodeSpec("VaultLatticeIntactMesh", visual=lat_i),
                NodeSpec("Socket_SealGlow_0", translation=(-2.10, 9.90, 0.30)),
                NodeSpec("Socket_SealGlow_1", translation=(0.00, 10.05, 0.31)),
                NodeSpec("Socket_SealGlow_2", translation=(+2.10, 9.90, 0.30)),
                NodeSpec("VaultLatticeCollider-convcolonly", collider=make_convex_box_collider((7.60, 11.00, 0.56), 0.0)),
            ],
        )
    )

    # --- Root 2: `VaultLattice_Breached` (exact 7.60 x 1.80 x 11.00 m, buckled/parted bars across z in [-0.90, +0.90] m!) ---
    lat_b = HeroMeshBuilder("VaultLatticeBreachedVisual")
    # Cracked sill + debris blocks reaching exact z = -0.90..+0.90 m (`1.80 m` depth)
    lat_b.add_box("obsidian_flaked", (2.60, 0.10, 0.62), center=(-2.50, 0.05, 0.0))
    lat_b.add_box("obsidian_flaked", (2.60, 0.10, 0.62), center=(+2.50, 0.05, 0.0))
    lat_b.add_box("basalt_dressed", (0.72, 0.24, 0.46), center=(-1.15, 0.12, +0.67), rot=_rot_y(0.28))
    lat_b.add_box("basalt_dressed", (0.68, 0.20, 0.44), center=(+1.25, 0.10, -0.68), rot=_rot_y(-0.34))

    for sx in (-1.0, 1.0):
        lat_b.add_box("obsidian_flaked", (0.64, 10.91, 0.58), center=(sx * 3.48, 5.545, 0.0))
        # Violently bent/parted bronze containment bars wrenched outward (+0.90 m) and inward (-0.90 m)
        lat_b.add_tube_between("charred_bronze", (sx * 2.95, 0.10, 0.0), (sx * 2.60, 4.10, +0.84 * sx), 0.07, 0.055, n_seg=10)
        lat_b.add_tube_between("charred_bronze", (sx * 2.60, 4.10, +0.84 * sx), (sx * 3.05, 8.95, 0.08), 0.055, 0.065, n_seg=10)
        lat_b.add_tube_between("charred_bronze", (sx * 2.55, 0.10, -0.05), (sx * 1.95, 2.85, +0.83), 0.07, 0.045, n_seg=10)
        lat_b.add_tube_between("charred_bronze", (sx * 2.55, 9.15, 0.0), (sx * 2.05, 6.25, -0.83), 0.07, 0.045, n_seg=10)

    lat_b.add_box("charred_bronze", (7.60, 0.38, 0.56), center=(0.0, 9.35, 0.0))
    lat_b.add_box("obsidian_flaked", (7.52, 1.12, 0.48), center=(0.0, 10.13, 0.0))
    lat_b.add_box("charred_bronze", (7.60, 0.31, 0.60), center=(0.0, 10.845, 0.0))
    # Extinguished/shattered upper seal medallions
    for mx, my, mz in med_positions:
        lat_b.add_cylinder("charred_bronze", 0.52, 0.50, 0.07, n_seg=20, axis="z", center=(mx, my, mz), rot=_rot_z(0.25))

    roots.append(
        NodeSpec(
            "VaultLattice_Breached",
            children=[
                NodeSpec("VaultLatticeBreachedMesh", visual=lat_b),
                NodeSpec("VaultBreachedPierLCollider-convcolonly", collider=make_convex_box_collider((1.15, 11.00, 0.60), 0.0, cx=-3.22)),
                NodeSpec("VaultBreachedPierRCollider-convcolonly", collider=make_convex_box_collider((1.15, 11.00, 0.60), 0.0, cx=+3.22)),
            ],
        )
    )

    # --- Root 3: `SealPedestal_Base` (exact 3.20 x 3.20 x 0.35 m, min_y = 0.000 m) ---
    ped_mb = HeroMeshBuilder("SealPedestalBaseVisual")
    # Outer octagonal/circular obsidian curb inscribed in exact 3.20 x 3.20 m footprint
    ped_mb.add_box("obsidian_flaked", (3.20, 0.14, 2.26), center=(0.0, 0.07, 0.0))
    ped_mb.add_box("obsidian_flaked", (2.26, 0.14, 3.20), center=(0.0, 0.07, 0.0))
    ped_mb.add_annulus("procrastinator_bronze", 1.18, 1.54, 0.08, 0.24, n_seg=36, u_panels=6, bevel=0.03)
    ped_mb.add_annulus("verdigris_stasis", 0.92, 1.22, 0.20, 0.31, n_seg=36, u_panels=6)
    ped_mb.add_cylinder("obsidian_flaked", 0.96, 0.92, 0.35, n_seg=36, center=(0.0, 0.175, 0.0), u_panels=4)
    # 8 radial gilt-brass stasis spokes on pedestal top (y = 0.345..0.350 m)
    for k_s in range(8):
        sa = k_s * TAU / 8.0
        ped_mb.add_box("gilt_brass", (0.09, 0.02, 1.48), center=(0.74 * math.sin(sa), 0.34, 0.74 * math.cos(sa)), rot=_rot_y(sa))
    ped_mb.add_torus("gilt_brass", 0.92, 0.025, n_maj=36, n_min=8, offset=(0.0, 0.335, 0.0))

    roots.append(
        NodeSpec(
            "SealPedestal_Base",
            children=[
                NodeSpec("SealPedestalBaseMesh", visual=ped_mb),
                NodeSpec("SealPedestalCollider-convcolonly", collider=make_convex_cylinder_collider(1.56, 0.0, 0.35, n_seg=16)),
            ],
        )
    )

    # --- Roots 4..11: `SealPlaque_LS001` .. `SealPlaque_LS008` ---
    seal_forms = ["shade", "bell", "fire", "moth", "drop", "sun", "door", "empty"]
    for idx_s, form in enumerate(seal_forms):
        s_num = idx_s + 1
        root_nm = f"SealPlaque_LS00{s_num}"
        mesh_nm = f"SealPlaqueMesh_LS00{s_num}"
        pm = HeroMeshBuilder(mesh_nm)

        # Grounded bronze-and-obsidian register lectern stand at (+0.0, 0.0..1.16, +1.35 m) facing +Z
        pm.add_box("obsidian_flaked", (0.68, 0.10, 0.48), center=(0.0, 0.05, 1.35))
        pm.add_cylinder("procrastinator_bronze", 0.075, 0.060, 0.88, n_seg=12, center=(0.0, 0.49, 1.35))
        tilt_p = _rot_x(-0.42)
        pm.add_box("obsidian_flaked", (0.66, 0.56, 0.06), center=(0.0, 0.98, 1.35), rot=tilt_p)
        pm.add_box("gilt_brass", (0.70, 0.60, 0.04), center=(0.0, 0.98, 1.335), rot=tilt_p)

        # Exact UV tile for `CONTAINMENT LS-00{1..8}` in `longsong_decal_salvaged_english` (4 cols x 2 rows in lower half y=0.5..1.0)
        c_i, r_i = idx_s % 4, idx_s // 4
        u0, u1 = c_i * 0.25 + 0.008, (c_i + 1) * 0.25 - 0.008
        v0, v1 = 0.50 + r_i * 0.25 + 0.008, 0.50 + (r_i + 1) * 0.25 - 0.008
        pm.add_quad_panel("mat_salvaged_decal", 0.44, 0.44, center=(-0.08, 0.995, 1.388), rot=tilt_p, uv_rect=(u0, v0, u1, v1))
        # Paired Xanadui paper talisman seal ward strip beside the serial plate
        pm.add_quad_panel("mat_xanadui_decal", 0.13, 0.44, center=(+0.22, 0.995, 1.388), rot=tilt_p, uv_rect=(0.03, 0.52, 0.19, 0.98))

        # Subtle thematic plinth accents per `LS.SEALED` form (`min_y >= 0.000 m`, arranged around perimeter so center stays clear!)
        if form == "shade":  # LS-001: The Hungry Hour — obsidian shadow-shards & crimson eye-ward stones
            for sx in (-1.15, +1.15):
                pm.add_cylinder("obsidian_flaked", 0.14, 0.02, 0.72, n_seg=7, center=(sx, 0.40, 0.55), rot=_rot_z(-sx * 0.18))
                pm.add_sphere("glowing_seal_amber", 0.08, center=(sx * 0.95, 0.16, 0.85), n_seg=12, n_rings=6)
        elif form == "bell":  # LS-002: The Bell That Rings Backward — silent bronze clapper cradles & frozen sonic ring
            for sx in (-1.10, +1.10):
                pm.add_box("oidong_teak", (0.28, 0.46, 0.28), center=(sx, 0.23, 0.45))
            pm.add_torus("glowing_anomaly", 1.32, 0.025, n_maj=36, n_min=8, offset=(0.0, 0.48, 0.0))
        elif form == "fire":  # LS-003: The Unfinished Fire — twin bronze ash-cups & obsidian glass flame tongues
            for sx in (-1.12, +1.12):
                pm.add_cylinder("procrastinator_bronze", 0.16, 0.24, 0.28, n_seg=14, center=(sx, 0.14, 0.50))
                pm.add_cylinder("obsidian_flaked", 0.12, 0.01, 0.44, n_seg=7, center=(sx, 0.46, 0.50))
        elif form == "moth":  # LS-004: The Moth of Many Eyes — bronze ward censers & shed wing-scale relic plates
            for sx in (-1.15, +1.15):
                pm.add_cylinder("gilt_brass", 0.15, 0.18, 0.34, n_seg=14, center=(sx, 0.17, 0.55))
                pm.add_quad_panel("mat_xanadui_decal", 0.34, 0.34, center=(sx * 0.85, 0.38, 0.85), rot=_rot_x(-1.25), uv_rect=(0.20, 0.60, 0.49, 0.92), double_sided=True)
        elif form == "drop":  # LS-005: The Falling Drop — dry basalt catch-rim & brass hair-line vernier sight posts
            for sx in (-1.18, +1.18):
                pm.add_cylinder("vernier_brass", 0.05, 0.04, 0.92, n_seg=12, center=(sx, 0.46, 0.20))
            pm.add_tube_between("gilt_brass", (-1.18, 0.86, 0.20), (+1.18, 0.86, 0.20), 0.012, 0.012, n_seg=8)
        elif form == "sun":  # LS-006: The Second Sun — cobalt-blue keeper filter-glass screen on bronze stanchions
            for sx in (-1.15, +1.15):
                pm.add_cylinder("procrastinator_bronze", 0.07, 0.06, 1.12, n_seg=12, center=(sx, 0.56, 0.92))
            pm.add_box("cobalt_glass", (2.18, 0.84, 0.03), center=(0.0, 0.64, 0.92))
            pm.add_box("gilt_brass", (2.28, 0.05, 0.06), center=(0.0, 1.07, 0.92))
        elif form == "door":  # LS-007: The Smiling Door — bronze threshold bar, seal wedges & 4 talisman strips
            pm.add_box("procrastinator_bronze", (2.10, 0.10, 0.18), center=(0.0, 0.05, 0.82))
            for kx in (-0.75, -0.25, 0.25, 0.75):
                pm.add_quad_panel("mat_xanadui_decal", 0.14, 0.46, center=(kx, 0.105, 0.82), rot=_rot_x(-0.5 * math.pi), uv_rect=(0.03, 0.52, 0.19, 0.98), double_sided=True)
        else:  # LS-008: (left blank) — parted bronze shackle & 5 fallen paper talisman strips on the stone floor!
            pm.add_torus("charred_bronze", 0.42, 0.04, n_maj=18, n_min=8, arc0=0.2, arc1=1.65 * math.pi, offset=(-0.45, 0.04, 0.55))
            for f_i in range(5):
                fa = f_i * 1.15 + 0.3
                pm.add_quad_panel(
                    "mat_xanadui_decal", 0.16, 0.52,
                    center=(0.85 * math.cos(fa), 0.012 + 0.003 * f_i, 0.65 * math.sin(fa)),
                    rot=_rot_y(fa * 1.3) @ _rot_x(-0.5 * math.pi),
                    uv_rect=(0.03, 0.52, 0.19, 0.98),
                    double_sided=True,
                )

        roots.append(NodeSpec(root_nm, children=[NodeSpec(mesh_nm, visual=pm)]))

    extra = {
        "mat_xanadui_decal": {
            "alb": (xanadui_png_rgba, "image/png"),
            "orm": (xanadui_orm_jpg, "image/jpeg"),
            "nrm": (xanadui_nrm_jpg, "image/jpeg"),
            "alphaMode": ("MASK", ""),
            "doubleSided": True,
        },
        "mat_salvaged_decal": {
            "alb": (salvaged_png_rgba, "image/png"),
            "orm": (salvaged_orm_jpg, "image/jpeg"),
            "nrm": (salvaged_nrm_jpg, "image/jpeg"),
            "alphaMode": ("MASK", ""),
            "doubleSided": True,
        },
    }
    return export_centerpiece_glb(OIDONG_DIR / "longsong_vault_seals_kit.glb", "LongsongVaultSealsKit", roots, atlas_blobs, extra_tex_sets=extra)


def build_glb_03_krator_map_table(
    atlas_blobs: Dict[str, bytes],
    map_data: Dict[str, np.ndarray],
    xanadui_png_rgba: bytes,
    xanadui_orm_jpg: bytes,
    xanadui_nrm_jpg: bytes,
    brocade_alb_jpg: bytes,
    brocade_orm_jpg: bytes,
    brocade_nrm_jpg: bytes,
) -> Dict[str, Any]:
    """
    3. `godot/data/oidong/longsong_krator_map_table.glb` (`4.80 x 2.80 x 1.25 m`, `min_y = 0.000 m`)
       - Root `KratorWorldMapTable`
       - Carved Oidong teak & brass-bezel table (`MapTableCollider-convcolonly`)
       - Recessed backlit glass & 2K emissive Krator continent map (`ReliefCraterSlab`)
       - Brass coordinate vernier rules & goniometer bridge reaching exact `y = 1.250 m`
       - 12 named child `MeshInstance3D` theater pins at exact local `(x, y=1.02, z)` positions!
    """
    print("[GLB 3/4] Building longsong_krator_map_table.glb ...")

    cab = HeroMeshBuilder("MapTableCabinet")
    # 6 Turned Oidong teak & brass lotus-baluster legs (exact outer footprint 4.80 x 2.80 m, min_y = 0.000 m!)
    leg_prof = [
        (0.00, 0.000), (0.13, 0.000), (0.13, 0.060), (0.09, 0.110),
        (0.115, 0.320), (0.075, 0.520), (0.125, 0.720), (0.140, 0.840), (0.00, 0.840),
    ]
    for lx in (-2.24, 0.0, +2.24):
        for lz in (-1.24, +1.24):
            cab.add_lathe("oidong_teak", leg_prof, n_seg=18, axis="y", u_panels=3, offset=(lx, 0.0, lz))
            cab.add_torus("gilt_brass", 0.115, 0.018, n_maj=18, n_min=6, offset=(lx, 0.065, lz))
            cab.add_torus("gilt_brass", 0.105, 0.016, n_maj=18, n_min=6, offset=(lx, 0.720, lz))

    # Mortised perimeter stretchers & central cross-ties (`y = 0.18..0.25 m`)
    for lz in (-1.24, +1.24):
        cab.add_box("oidong_teak", (4.48, 0.07, 0.08), center=(0.0, 0.21, lz))
    for lx in (-2.24, 0.0, +2.24):
        cab.add_box("oidong_teak", (0.08, 0.07, 2.48), center=(lx, 0.21, 0.0))

    # Carved crimson-lacquer & teak map-drawer apron box (`y = 0.78..0.99 m`, `4.64 x 2.64 m`) + Saffron Order brocaderunner
    cab.add_box("oidong_teak", (4.66, 0.21, 2.66), center=(0.0, 0.885, 0.0))
    cab.add_box("crimson_lacquer", (4.58, 0.15, 2.70), center=(0.0, 0.885, 0.0))
    # Chart drawers + brass pulls along +Z & -Z sides
    for sz in (-1.355, +1.355):
        for dx in (-1.52, 0.0, +1.52):
            cab.add_box("oidong_teak", (1.16, 0.11, 0.025), center=(dx, 0.885, sz))
            cab.add_torus("gilt_brass", 0.045, 0.009, n_maj=12, n_min=6, axis="z", offset=(dx, 0.885, sz + (0.02 if sz > 0 else -0.02)))
    # Carved *dougong* eave brackets under table overhang (`4.80 x 2.80 m` exact outer cornice, top at y = 0.990 m below recessed 1.002..1.019 m map!)
    cab.add_box("oidong_teak", (4.80, 0.06, 2.80), center=(0.0, 0.96, 0.0))
    cab.add_box("mat_brocade_trim", (4.72, 0.08, 2.72), center=(0.0, 0.91, 0.0), uv_rect=(0.0, 0.02, 1.0, 0.31))

    # Recessed table coaming walls (`y = 0.99..1.08 m`) framing the `4.10 x 2.05 m` backlit map well
    # Outer width = 4.80 m, Outer depth = 2.80 m; inner well = 4.10 x 2.05 m
    for sz in (-1.2125, +1.2125):
        cab.add_box("oidong_teak", (4.80, 0.09, 0.375), center=(0.0, 1.035, sz))
        cab.add_box("vernier_brass", (4.26, 0.024, 0.14), center=(0.0, 1.082, -1.095 if sz < 0 else +1.095))
    for sx in (-2.225, +2.225):
        cab.add_box("oidong_teak", (0.35, 0.09, 2.05), center=(sx, 1.035, 0.0))
        cab.add_box("vernier_brass", (0.14, 0.024, 2.05), center=(-2.12 if sx < 0 else +2.12, 1.082, 0.0))
    # Corner brass bosses & Yuni geomancy compass inlay on NE bezel corner
    for sx in (-2.28, +2.28):
        for sz in (-1.28, +1.28):
            cab.add_box("gilt_brass", (0.24, 0.096, 0.24), center=(sx, 1.036, sz))
    cab.add_quad_panel("mat_xanadui_decal", 0.28, 0.28, center=(2.22, 1.086, 0.82), rot=_rot_x(-0.5 * math.pi), uv_rect=(0.52, 0.52, 0.98, 0.98))

    # Elevated Brass Coordinate Vernier Rail & Sliding Astrolabe Sighting Bridge along rear bezel reaching exact `max_y = 1.250 m`!
    for sx in (-2.12, +2.12):
        cab.add_cylinder("gilt_brass", 0.036, 0.030, 0.168, n_seg=14, center=(sx, 1.166, -1.16))
    cab.add_box("vernier_brass", (4.36, 0.032, 0.055), center=(0.0, 1.234, -1.16))
    # Vernier cursor carriage at x = -0.74 m (aligned with Longsong's meridian!) reaching exact y = 1.250 m
    cab.add_box("gilt_brass", (0.18, 0.044, 0.09), center=(-0.74, 1.228, -1.16))
    # Longsong Monastery golden stupa miniature at (-0.74, 1.02, -0.66) on the map
    cab.add_cylinder("gilt_brass", 0.032, 0.008, 0.075, n_seg=12, center=(-0.74, 1.056, -0.66))

    # --- `ReliefCraterSlab` (`4.10 x 2.05 m` subdivided topographic relief mesh at `y = 1.000..1.020 m` + protective glass pane) ---
    slab = HeroMeshBuilder("ReliefCraterSlab")
    nx_g, nz_g = 82, 42
    elev_grid = np.asarray(
        Image.fromarray((map_data["elev"] * 255.0).astype(np.uint8)).resize((nx_g + 1, nz_g + 1), Image.Resampling.BILINEAR),
        dtype=np.float32,
    ) / 255.0
    xs = np.linspace(-0.5 * MAP_SLAB_W, +0.5 * MAP_SLAB_W, nx_g + 1, dtype=np.float32)
    zs = np.linspace(-0.5 * MAP_SLAB_D, +0.5 * MAP_SLAB_D, nz_g + 1, dtype=np.float32)
    xx_m, zz_m = np.meshgrid(xs, zs, indexing="xy")
    # Subtle relief 1.002..1.019 m right under the 1.020 m pin bases!
    yy_m = 1.002 + 0.017 * elev_grid
    gy_s, gx_s = np.gradient(yy_m, zs[1] - zs[0], xs[1] - xs[0])
    nrm_grid = np.dstack([-gx_s, np.ones_like(yy_m), -gy_s])
    nrm_grid /= np.linalg.norm(nrm_grid, axis=-1, keepdims=True) + 1e-8

    u_grid = (xx_m + 0.5 * MAP_SLAB_W) / MAP_SLAB_W
    v_grid = (zz_m + 0.5 * MAP_SLAB_D) / MAP_SLAB_D
    pos_s = np.column_stack([xx_m.reshape(-1), yy_m.reshape(-1), zz_m.reshape(-1)])
    nrm_s = nrm_grid.reshape(-1, 3)
    uv_s = np.column_stack([u_grid.reshape(-1), v_grid.reshape(-1)])
    tris_s: List[Tuple[int, int, int]] = []
    stride = nx_g + 1
    for j in range(nz_g):
        for i in range(nx_g):
            v00 = j * stride + i
            v10 = v00 + 1
            v01 = (j + 1) * stride + i
            v11 = v01 + 1
            tris_s.append((v00, v01, v11))
            tris_s.append((v00, v11, v10))
    slab.add_raw("mat_krator_world_map", pos_s, nrm_s, uv_s, np.asarray(tris_s, dtype=np.uint32).reshape(-1))
    # Protective crystal-clear backlit glass cover pane at y = 1.021 m (above 1.019 m relief peaks, zero tint wash!)
    glass_uv = _map_atlas_uv(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), 2, 3)
    ghx, ghz = 0.5 * MAP_SLAB_W, 0.5 * MAP_SLAB_D
    g_pos = np.array([(-ghx, 1.0205, +ghz), (+ghx, 1.0205, +ghz), (+ghx, 1.0205, -ghz), (-ghx, 1.0205, -ghz)], dtype=np.float32)
    g_nrm = np.tile(np.array([[0.0, 1.0, 0.0]], dtype=np.float32), (4, 1))
    slab.add_raw("mat_clear_map_glass", g_pos, g_nrm, glass_uv, np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32))

    # --- 12 Named Child `MeshInstance3D` Theater Pins at EXACT local `(x, 1.02, z)` ---
    pin_nodes: List[NodeSpec] = []
    pin_prof = [
        (0.000, 0.000), (0.026, 0.000), (0.028, 0.012), (0.008, 0.018),
        (0.006, 0.125), (0.022, 0.142), (0.000, 0.162),
    ]
    for p_idx, (pname, px_m, pz_m, _) in enumerate(THEATER_PINS):
        node_nm = f"Pin_{pname}"
        pmb = HeroMeshBuilder(node_nm)
        pmb.add_lathe("gilt_brass", pin_prof, n_seg=12, axis="y", u_panels=2)
        finial_tile = "glowing_seal_amber" if p_idx % 2 == 0 else "glowing_anomaly"
        pmb.add_sphere(finial_tile, 0.018, center=(0.0, 0.145, 0.0), n_seg=10, n_rings=6)
        # Miniature enamelled brass theater flag pennant
        pmb.add_box("crimson_lacquer" if p_idx % 3 == 0 else "verdigris_stasis", (0.055, 0.032, 0.006), center=(0.030, 0.105, 0.0))
        pin_nodes.append(NodeSpec(node_nm, translation=(px_m, 1.02, pz_m), visual=pmb))

    root = NodeSpec(
        "KratorWorldMapTable",
        children=[
            NodeSpec("MapTableCabinet", visual=cab),
            NodeSpec("MapTableCollider-convcolonly", collider=make_convex_box_collider((4.76, 1.08, 2.76), 0.0)),
            NodeSpec("ReliefCraterSlab", visual=slab),
            *pin_nodes,
        ],
    )

    extra = {
        "mat_krator_world_map": {
            "alb": (_encode_jpeg_rgb(map_data["alb"], 91), "image/jpeg"),
            "orm": (_encode_jpeg_rgb(map_data["orm"], 86), "image/jpeg"),
            "nrm": (_encode_jpeg_rgb(map_data["nrm"], 88), "image/jpeg"),
            "emi": (_encode_jpeg_rgb(map_data["emi"], 90), "image/jpeg"),
        },
        "mat_xanadui_decal": {
            "alb": (xanadui_png_rgba, "image/png"),
            "orm": (xanadui_orm_jpg, "image/jpeg"),
            "nrm": (xanadui_nrm_jpg, "image/jpeg"),
            "alphaMode": ("MASK", ""),
        },
        "mat_brocade_trim": {
            "alb": (brocade_alb_jpg, "image/jpeg"),
            "orm": (brocade_orm_jpg, "image/jpeg"),
            "nrm": (brocade_nrm_jpg, "image/jpeg"),
            "repeat": (b"1", ""),
        },
    }
    return export_centerpiece_glb(OIDONG_DIR / "longsong_krator_map_table.glb", "LongsongKratorMapTable", [root], atlas_blobs, extra_tex_sets=extra)


def build_glb_04_cham_stage(
    atlas_blobs: Dict[str, bytes],
    mandala_data: Dict[str, np.ndarray],
    brocade_alb_jpg: bytes,
    brocade_orm_jpg: bytes,
    brocade_nrm_jpg: bytes,
) -> Dict[str, Any]:
    """
    4. `godot/data/oidong/longsong_cham_stage.glb` (`9.20 x 9.20 x 2.15 m`, `min_y = 0.000 m`)
       - Root `ChamFestivalStage`:
         * `CataclysmSandMandala` (`9.20 m` dia circular raised slate plinth `h = 0.08 m` mapped with 2K `cataclysm_sand_mandala` PBR set, zero collider!)
         * `CataclysmRitualBrazier` (`2.20 m` dia sculpted bronze lotus fire-brazier)
         * `BrazierCollider-convcolonly`
         * `ActFlameCore` (`MeshInstance3D`, `UV.y = 0..1` bottom-to-tip for `longsong_ritual_brazier.gdshader`)
         * `IncenseSmokePlume` (`MeshInstance3D`, curling helical ribbons reaching exact `y = 2.150 m` for `longsong_incense_smoke.gdshader`)
         * `Socket_EmberGlow` (`Node3D`)
    """
    print("[GLB 4/4] Building longsong_cham_stage.glb ...")

    # --- 1. `CataclysmSandMandala` (`9.20 m` outer diameter -> `r = 4.60 m`, `h = 0.080 m`, `y = 0.000..0.080 m`) ---
    mandala_mb = HeroMeshBuilder("CataclysmSandMandala")
    # Carved dressed-basalt outer plinth bevel & gilt-bronze curb ring (`r = 4.46..4.60 m`, `y = 0.000..0.080 m`)
    mandala_mb.add_lathe(
        "basalt_dressed",
        [(0.00, 0.000), (4.60, 0.000), (4.60, 0.052), (4.52, 0.080), (4.42, 0.080), (4.42, 0.072)],
        n_seg=96, axis="y", u_panels=12,
    )
    mandala_mb.add_torus("gilt_brass", 4.50, 0.016, n_maj=96, n_min=8, offset=(0.0, 0.070, 0.0))
    # Top 2K granular sand-mandala face (`r = 4.48 m` at `y = 0.080 m`)
    mandala_mb.add_planar_disc_y("mat_cataclysm_mandala", radius=4.48, y=0.080, n_seg=96)

    # --- 2. `CataclysmRitualBrazier` (`2.20 m` outer diameter -> `r = 1.10 m`, resting on mandala `y = 0.078..1.34 m`) ---
    braz_mb = HeroMeshBuilder("CataclysmRitualBrazier")
    # Stepped bronze & obsidian hearth foot-ring + 3 sculpted lion-paw tripod legs (`r <= 1.06 m`)
    braz_mb.add_annulus("obsidian_flaked", 0.55, 1.04, 0.078, 0.165, n_seg=36, u_panels=6, bevel=0.025)
    for leg_i in range(3):
        la = leg_i * TAU / 3.0
        rl = _rot_y(la)
        braz_mb.add_sphere("gilt_brass", 0.15, center=(0.86 * math.sin(la), 0.19, 0.86 * math.cos(la)), n_seg=14, n_rings=8, scale_xyz=(1.0, 0.75, 1.25), rot=rl)
        braz_mb.add_tube_between("procrastinator_bronze", (0.84 * math.sin(la), 0.22, 0.84 * math.cos(la)), (0.62 * math.sin(la), 0.64, 0.62 * math.cos(la)), 0.13, 0.10, n_seg=12)

    # Sculpted lathe bronze lotus pedestal, repoussé waist drum & flared fire-bowl (`r_outer = 1.10 m` -> exact `2.20 m` dia!)
    braz_prof = [
        (0.00, 0.16), (0.68, 0.16), (0.72, 0.26), (0.46, 0.42),
        (0.58, 0.62), (0.52, 0.76), (0.86, 0.96), (1.08, 1.18),
        (1.10, 1.28), (1.02, 1.32), (0.88, 1.18), (0.00, 1.14),
    ]
    braz_mb.add_lathe("procrastinator_bronze", braz_prof, n_seg=48, axis="y", u_panels=6)
    # Prismatic 8-Order ceremonial Cham brocade silk valance band around the waist (`y = 0.56..0.72 m`)
    braz_mb.add_cylinder("mat_brocade_trim", 0.59, 0.55, 0.16, n_seg=36, center=(0.0, 0.64, 0.0), cap_bot=False, cap_top=False, u_panels=4, uv_rect=(0.0, 0.68, 1.0, 0.99))
    # 16 Sculpted Gilt-Brass Open Lotus Petals crowning the 2.20 m fire-bowl rim (`y = 1.02..1.35 m`, staying <= 1.10 m radius!)
    for p_i in range(16):
        pa = p_i * TAU / 16.0
        rp = _rot_y(pa) @ _rot_x(0.36)
        braz_mb.add_sphere("gilt_brass", 0.19, center=(0.96 * math.sin(pa), 1.19, 0.96 * math.cos(pa)), n_seg=12, n_rings=8, scale_xyz=(0.82, 1.35, 0.24), rot=rp)
    # Glowing juniper-resin charcoal & ember mound inside the fire bowl (`y = 1.12..1.24 m`)
    braz_mb.add_sphere("ember_charcoal", 0.84, center=(0.0, 1.10, 0.0), n_seg=28, n_rings=10, scale_xyz=(1.0, 0.18, 1.0))

    # --- 3. `ActFlameCore` (`MeshInstance3D` at `(0, 1.16, 0)`, height `0.82 m` -> `y = 1.16..1.98 m`) ---
    # Custom multi-shell lotus flame crown + 3 crossed flame-tongue ribbons with UV.y = 0.0 at base -> 1.0 at tip!
    flame_mb = HeroMeshBuilder("ActFlameCore")
    for shell_r, shell_h, n_s in [(0.62, 0.64, 24), (0.38, 0.82, 20)]:
        n_v = 8
        pos_f, nrm_f, uv_f = [], [], []
        for iv in range(n_v + 1):
            t = iv / float(n_v)
            rad = shell_r * math.sin(math.pi * (0.15 + 0.83 * t)) * (1.0 - 0.55 * t)
            yv = shell_h * t
            for iu in range(n_s + 1):
                u = iu / float(n_s)
                az = u * TAU
                lobe = 1.0 + 0.14 * math.cos(8.0 * az) * math.sin(math.pi * t)
                px_f, pz_f = rad * lobe * math.sin(az), rad * lobe * math.cos(az)
                pos_f.append((px_f, yv, pz_f))
                nrm_f.append((math.sin(az), 0.25, math.cos(az)))
                uv_f.append((u, t))
        tris_f: List[Tuple[int, int, int]] = []
        st_f = n_s + 1
        for iv in range(n_v):
            for iu in range(n_s):
                a0 = iv * st_f + iu
                b0 = (iv + 1) * st_f + iu
                tris_f.extend([(a0, a0 + 1, b0 + 1), (a0, b0 + 1, b0)])
        flame_mb.add_raw("mat_ritual_flame_fallback", np.asarray(pos_f, np.float32), np.asarray(nrm_f, np.float32), np.asarray(uv_f, np.float32), np.asarray(tris_f, np.uint32).reshape(-1))

    # --- 4. `IncenseSmokePlume` (`MeshInstance3D` at `(0, 1.20, 0)`, rising `0.95 m` -> exact `max_y = 2.150 m`!) ---
    smoke_mb = HeroMeshBuilder("IncenseSmokePlume")
    plume_h = 0.950  # 1.200 + 0.950 == exact 2.150 m overall height!
    n_sv = 16
    for rib_i in range(4):
        base_a = rib_i * TAU / 4.0
        pos_r, nrm_r, uv_r = [], [], []
        for iv in range(n_sv + 1):
            t = iv / float(n_sv)
            yv = plume_h * t
            twist = base_a + t * 2.2
            radial = 0.22 + 0.28 * t
            half_w = 0.16 + 0.22 * math.sin(math.pi * (0.2 + 0.7 * t))
            cx_r, cz_r = radial * math.cos(twist), radial * math.sin(twist)
            tx_r, tz_r = -math.sin(twist), math.cos(twist)
            nx_r, nz_r = math.cos(twist), math.sin(twist)
            for iu, u_val in enumerate((0.0, 0.5, 1.0)):
                off = (u_val - 0.5) * 2.0 * half_w
                pos_r.append((cx_r + tx_r * off, yv, cz_r + tz_r * off))
                nrm_r.append((nx_r, 0.15, nz_r))
                uv_r.append((u_val, t))
        tris_r: List[Tuple[int, int, int]] = []
        for iv in range(n_sv):
            for iu in range(2):
                a0 = iv * 3 + iu
                b0 = (iv + 1) * 3 + iu
                tris_r.extend([(a0, a0 + 1, b0 + 1), (a0, b0 + 1, b0)])
        smoke_mb.add_raw("mat_incense_smoke_fallback", np.asarray(pos_r, np.float32), np.asarray(nrm_r, np.float32), np.asarray(uv_r, np.float32), np.asarray(tris_r, np.uint32).reshape(-1))

    root = NodeSpec(
        "ChamFestivalStage",
        children=[
            NodeSpec("CataclysmSandMandala", visual=mandala_mb),
            NodeSpec("CataclysmRitualBrazier", visual=braz_mb),
            NodeSpec("BrazierCollider-convcolonly", collider=make_convex_cylinder_collider(1.08, 0.00, 1.34, n_seg=18)),
            NodeSpec("ActFlameCore", translation=(0.0, 1.16, 0.0), visual=flame_mb),
            NodeSpec("IncenseSmokePlume", translation=(0.0, 1.20, 0.0), visual=smoke_mb),
            NodeSpec("Socket_EmberGlow", translation=(0.0, 1.38, 0.0)),
        ],
    )

    extra = {
        "mat_cataclysm_mandala": {
            "alb": (_encode_jpeg_rgb(mandala_data["alb"], 91), "image/jpeg"),
            "orm": (_encode_jpeg_rgb(mandala_data["orm"], 86), "image/jpeg"),
            "nrm": (_encode_jpeg_rgb(mandala_data["nrm"], 88), "image/jpeg"),
        },
        "mat_brocade_trim": {
            "alb": (brocade_alb_jpg, "image/jpeg"),
            "orm": (brocade_orm_jpg, "image/jpeg"),
            "nrm": (brocade_nrm_jpg, "image/jpeg"),
            "repeat": (b"1", ""),
        },
    }
    return export_centerpiece_glb(OIDONG_DIR / "longsong_cham_stage.glb", "LongsongChamFestivalStage", [root], atlas_blobs, extra_tex_sets=extra)


# ==============================================================================
# 7. MAIN PIPELINE & SELF-AUDIT
# ==============================================================================

def main() -> None:
    OIDONG_DIR.mkdir(parents=True, exist_ok=True)
    OIDONG_TEX_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Generate all 5 PBR texture / map / decal sets (15 PNG files)
    mandala_data = build_01_cataclysm_sand_mandala()
    map_data = build_02_krator_world_map()
    xan_decal = build_03_decal_xanadui()
    eng_decal = build_04_decal_salvaged_english()
    brocade_data = build_05_brocade_trim()

    # Pre-encode decal & brocade maps for GLB embedding
    xan_png_rgba = (OIDONG_TEX_DIR / "longsong_decal_xanadui_albedo.png").read_bytes()
    xan_orm_jpg = _encode_jpeg_rgb(xan_decal["orm"], 86)
    xan_nrm_jpg = _encode_jpeg_rgb(xan_decal["nrm"], 88)

    eng_png_rgba = (OIDONG_TEX_DIR / "longsong_decal_salvaged_english_albedo.png").read_bytes()
    eng_orm_jpg = _encode_jpeg_rgb(eng_decal["orm"], 86)
    eng_nrm_jpg = _encode_jpeg_rgb(eng_decal["nrm"], 88)

    broc_alb_jpg = _encode_jpeg_rgb(brocade_data["alb"], 89)
    broc_orm_jpg = _encode_jpeg_rgb(brocade_data["orm"], 86)
    broc_nrm_jpg = _encode_jpeg_rgb(brocade_data["nrm"], 88)

    # 2. Synthesize shared 2K Longsong architectural & relic material atlas
    atlas_blobs = synthesize_longsong_material_atlas()

    # 3. Build all 4 Focal Hero Centerpiece `.glb`s
    stats = [
        build_glb_01_procrastinator_wheel(atlas_blobs, eng_png_rgba, eng_orm_jpg, eng_nrm_jpg),
        build_glb_02_vault_seals_kit(atlas_blobs, xan_png_rgba, xan_orm_jpg, xan_nrm_jpg, eng_png_rgba, eng_orm_jpg, eng_nrm_jpg),
        build_glb_03_krator_map_table(atlas_blobs, map_data, xan_png_rgba, xan_orm_jpg, xan_nrm_jpg, broc_alb_jpg, broc_orm_jpg, broc_nrm_jpg),
        build_glb_04_cham_stage(atlas_blobs, mandala_data, broc_alb_jpg, broc_orm_jpg, broc_nrm_jpg),
    ]

    print("\n=== LONGSONG MONASTERY BATCH 1 & §5 BUILD SUMMARY ===")
    for st in stats:
        print(f"  * {st['file']:<48} | tris={st['tris']:>6d} | nodes={st['node_count']:>3d} | {st['mib']:.2f} MiB | anims={st['animations']}")
        for rname, (bmin, bmax) in st["roots"].items():
            sp = bmax - bmin
            print(f"      - {rname:<26} : W={sp[0]:6.2f} m x D={sp[2]:6.2f} m x H={sp[1]:6.2f} m  (min_y={bmin[1]:+.4f} m)")
    print("[OK] All 15 PNG textures/decals and 4 Hero Centerpiece .glb assets exported cleanly!")


if __name__ == "__main__":
    main()
