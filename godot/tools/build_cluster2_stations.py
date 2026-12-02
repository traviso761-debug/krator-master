#!/usr/bin/env python3
"""
godot/tools/build_cluster2_stations.py
Deterministic 100%-PBR Procedural Builder + 3D Dynamic Clearance Verifier for Wave W3 (Cluster 2):
  8 Animated Multi-Node Hero Stations (.glb) with embedded `idle_loop`, `work_cycle`, `interact_burst`
  clips, `*-convcolonly` StaticBody3D colliders, `Anchor_Operator_*` & `Anchor_Player` markers,
  globally unique node names per `.glb`, exact `min_y = +0.00000 m`, and `>= 5.0 cm` dynamic clearance!

Exported Hero Stations:
  1. godot/data/dasri/mantis_resin_steelyard_winnow_rig.glb        (3.60 x 2.40 x 2.90 m — Resinmonger Estates)
  2. godot/data/dasri/dasri_copper_mezcal_alembic_rig.glb          (3.20 x 2.20 x 2.60 m — Jabal, Arfwai, Shade)
  3. godot/data/tabisti/abyss_salt_crystal_altar_rig.glb           (4.40 x 4.40 x 3.40 m — East Abyss Altar)
  4. godot/data/tabisti/tabisti_zsolnay_windtower_shadirvan_rig.glb(3.40 x 3.40 x 4.50 m — Urban Tabisti, 0 salvage)
  5. godot/data/coyote/coyote_gate_protome_toll_scale_rig.glb      (3.80 x 2.40 x 3.20 m — Outland Gate, >2.0m clear)
  6. godot/data/coyote/coyote_peak_emerald_sluice_rig.glb          (3.40 x 1.80 x 1.90 m — Kam-Hau Gem Washing)
  7. godot/data/coyote/coyote_hum_contour_resonator_rig.glb        (2.60 x 2.20 x 2.80 m — 0 golden feathers!)
  8. godot/data/catch_bowl/catch_bitta_alkali_ash_leach_mill.glb   (3.80 x 2.80 x 2.70 m — Bitta Oasis)
"""

from __future__ import annotations

import json
import math
import re
import struct
import sys
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Set, Tuple

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (
    TAU,
    MultiMatMeshBuilder,
    PBRMatSpec,
    REPO_ROOT,
    assert_glb_100pct_pbr,
    bake_pbr_textures,
    build_convex_box_collider,
    rot_x,
    rot_y,
    rot_z,
)

OUT_DASRI = REPO_ROOT / "godot" / "data" / "dasri"
OUT_TABISTI = REPO_ROOT / "godot" / "data" / "tabisti"
OUT_COYOTE = REPO_ROOT / "godot" / "data" / "coyote"
OUT_CATCH = REPO_ROOT / "godot" / "data" / "catch_bowl"


# ==============================================================================
# 1. CANONICAL KRATOR EPIGRAPHY PAINTERS (`lore/tongues-of-krator.html`, 0 ENGLISH!)
#    - Dasri Caravan Abjad (`D`)
#    - Tabist Salt-Marks / Tifinagh (`A`)
#    - Izani Cut Capitals (`Z`)
#    - Ham (`cyContour`) Pitch-Contour Grooves w/ Coyote Upward Howl Sweep (`0` letters)
# ==============================================================================

_DASRI_TOOTH = "M0 60 L7 60 L7 51 M7 60 L10 60"
_DASRI_G: Dict[str, Tuple[float, str, List[Tuple[float, float]]]] = {
    "a": (8, "M0 60 L4 60 L4 24", []),
    "b": (10, _DASRI_TOOTH, [(7, 67)]),
    "t": (10, _DASRI_TOOTH, [(4, 44), (10, 44)]),
    "n": (10, _DASRI_TOOTH, [(7, 43)]),
    "j": (18, "M0 60 Q10 52 16 56 Q20 60 14 72 Q8 82 2 76", [(9, 68)]),
    "h": (18, "M0 60 Q10 52 16 56 Q20 60 14 72 Q8 82 2 76", []),
    "d": (12, "M0 60 L10 60 Q12 52 5 47", []),
    "r": (9, "M0 60 Q8 60 8 67 Q6 75 0 77", []),
    "s": (20, "M0 60 L4 60 L4 53 M4 60 L10 60 L10 53 M10 60 L16 60 L16 53 M16 60 L20 60", []),
    "sh": (20, "M0 60 L4 60 L4 53 M4 60 L10 60 L10 53 M10 60 L16 60 L16 53 M16 60 L20 60", [(4, 44), (10, 44), (16, 44)]),
    "T": (22, "M0 60 L4 60 Q6 48 16 50 Q22 54 16 60 L22 60 M8 52 L8 24", []),
    "q": (14, "M0 60 L4 60 Q2 48 10 50 Q14 56 8 60 L14 60", [(5, 41), (11, 41)]),
    "l": (11, "M0 60 L8 60 L8 24 Q8 18 12 20", []),
    "m": (14, "M0 60 Q4 66 10 64 Q14 60 10 56 Q6 54 6 60 L14 60", []),
    "w": (12, "M0 60 Q2 50 8 52 Q12 56 8 60 Q6 68 0 74", []),
}

_TABIST_G: Dict[str, str] = {
    "a": "M8 58 L20 14 L32 58|D20 66",
    "b": "C20 36 16|M20 20 L20 52",
    "d": "M12 18 Q36 18 36 36 Q36 54 12 54",
    "h": "M12 16 L12 56 M28 16 L28 56|D20 36",
    "i": "M20 14 L20 58",
    "l": "M10 14 L10 56 L32 56",
    "m": "M6 16 L6 56 L34 56 L34 16 M20 56 L20 28",
    "n": "M8 58 L8 14 L32 58 L32 14",
    "q": "C20 36 16|D20 36",
    "r": "M8 58 L8 34 Q8 16 20 16 Q32 16 32 34 L32 58",
    "s": "M32 16 L8 16 L32 56 L8 56",
    "t": "M20 12 L20 60 M4 36 L36 36",
    "T": "C20 36 18|M20 18 L20 54 M2 36 L38 36",
    "z": "M20 10 L20 62 M6 18 Q20 34 34 18 M6 54 Q20 38 34 54",
}

_IZANI_G: List[str] = [
    "M10 70 L22 10 L38 10 L50 70 M16 44 L44 44",
    "M46 10 L12 10 L12 70 L46 70 M12 40 L34 40",
    "M12 10 L12 70 L38 70 L50 58 L50 22 L38 10 L12 10",
    "M48 10 L18 10 L10 18 L10 32 L18 40 L42 40 L50 48 L50 62 L42 70 L10 70",
    "M22 10 L38 10 M30 10 L30 70 M22 70 L38 70",
    "M10 10 L50 10 L10 70 L50 70 M20 40 L40 40",
]


def _svg_strokes(path_str: str, tx: float, ty: float, sc: float) -> List[List[Tuple[float, float]]]:
    tokens = re.findall(r"[MLQ]|-?\d+(?:\.\d+)?", path_str)
    out: List[List[Tuple[float, float]]] = []
    cur: List[Tuple[float, float]] = []
    i, cx, cy = 0, 0.0, 0.0
    while i < len(tokens):
        t = tokens[i]
        if t == "M":
            if len(cur) >= 2:
                out.append(cur)
            cx, cy = float(tokens[i + 1]), float(tokens[i + 2])
            cur = [(tx + cx * sc, ty + cy * sc)]
            i += 3
        elif t == "L":
            ex, ey = float(tokens[i + 1]), float(tokens[i + 2])
            cur.append((tx + ex * sc, ty + ey * sc))
            cx, cy = ex, ey
            i += 3
        elif t == "Q":
            qx, qy, ex, ey = float(tokens[i + 1]), float(tokens[i + 2]), float(tokens[i + 3]), float(tokens[i + 4])
            for s in range(1, 9):
                u = s / 8.0
                ou = 1.0 - u
                cur.append((
                    tx + (ou * ou * cx + 2 * ou * u * qx + u * u * ex) * sc,
                    ty + (ou * ou * cy + 2 * ou * u * qy + u * u * ey) * sc,
                ))
            cx, cy = ex, ey
            i += 5
        else:
            i += 1
    if len(cur) >= 2:
        out.append(cur)
    return out


def draw_dasri_line(
    draw: ImageDraw.ImageDraw, tokens: List[str], x0: float, y0: float, sc: float,
    col: Tuple[int, int, int] | int, w: int = 4,
) -> None:
    cx = x0
    for tk in tokens:
        if tk == " ":
            cx += 14.0 * sc
            continue
        gw, gpath, gdots = _DASRI_G.get(tk, _DASRI_G["m"])
        for st in _svg_strokes(gpath, cx, y0, sc):
            draw.line(st, fill=col, width=w)
        for dx, dy in gdots:
            px, py = cx + dx * sc, y0 + dy * sc
            r = max(2.0, 2.5 * sc)
            draw.polygon([(px, py - r), (px + r, py), (px, py + r), (px - r, py)], fill=col)
        cx += (gw + 2.0) * sc


def draw_tabist_line(
    draw: ImageDraw.ImageDraw, keys: str, x0: float, y0: float, sc: float,
    col: Tuple[int, int, int] | int, w: int = 4,
) -> None:
    cx = x0
    for ch in keys:
        if ch == " ":
            cx += 18.0 * sc
            continue
        spec = _TABIST_G.get(ch, _TABIST_G["z"])
        for part in spec.split("|"):
            if part.startswith("C"):
                xs, ys, rs = part[1:].strip().split()
                px, py, rr = cx + float(xs) * sc, y0 + float(ys) * sc, float(rs) * sc
                draw.ellipse([px - rr, py - rr, px + rr, py + rr], outline=col, width=w)
            elif part.startswith("D"):
                xs, ys = part[1:].strip().split()
                px, py, rr = cx + float(xs) * sc, y0 + float(ys) * sc, max(2.5, 3.6 * sc)
                draw.ellipse([px - rr, py - rr, px + rr, py + rr], fill=col)
            else:
                for st in _svg_strokes(part, cx, y0, sc):
                    draw.line(st, fill=col, width=w)
        cx += 44.0 * sc


def draw_cy_contour_band(
    draw: ImageDraw.ImageDraw, x0: float, y0: float, span_w: float, band_h: float,
    col: Tuple[int, int, int] | int, w: int = 5,
) -> None:
    """Canonical Coyote/Ham `cyContour` tonal pitch-contour groove with vowel dots + upward howl sweep (`0` letters!)."""
    mid_y = y0 + 0.54 * band_h
    draw.line([(x0, mid_y), (x0 + span_w * 0.90, mid_y)], fill=col, width=max(2, w // 2))
    tones = [(-0.22, -0.22, [(0.45, -1)]), (+0.18, -0.06, [(0.35, 1), (0.70, 1)]), (-0.26, +0.12, []), (+0.22, -0.18, [(0.50, -1)]), (-0.10, -0.28, [(0.40, 1)])]
    n_seg = len(tones)
    seg_w = (span_w * 0.84) / n_seg
    pts: List[Tuple[float, float]] = []
    for i, (ya, yb, dots) in enumerate(tones):
        sx0 = x0 + 8.0 + i * seg_w
        sx1 = sx0 + seg_w * 0.86
        py0, py1 = mid_y + ya * band_h, mid_y + yb * band_h
        pts.extend([(sx0, py0), (sx1, py1)])
        for du, side in dots:
            dx = sx0 + (sx1 - sx0) * du
            dy = py0 + (py1 - py0) * du + side * 0.16 * band_h
            rr = max(2.5, w * 0.75)
            draw.ellipse([dx - rr, dy - rr, dx + rr, dy + rr], fill=col)
    draw.line(pts, fill=col, width=w)
    # Upward Coyote howl sweep termination (`cyContour`)
    hx0, hy0 = pts[-1]
    howl_pts = [
        (hx0 + seg_w * 0.35 * (k / 8.0), hy0 - band_h * 0.38 * ((k / 8.0) ** 1.7))
        for k in range(9)
    ]
    draw.line(howl_pts, fill=col, width=w + 1)


def _paint_dasri_plaque(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    ink = (42, 28, 18)
    gold = (212, 168, 66)
    dc.rectangle([18, 18, S - 18, S - 18], outline=gold, width=10)
    dh.rectangle([18, 18, S - 18, S - 18], outline=220, width=10)
    # Two-Horns crescent crest + Dasri caravan hand + Izani register
    cx = S * 0.5
    for sgn in (-1.0, 1.0):
        pts = [(cx + sgn * (12 + 88 * (k / 10.0)), 96 - 58 * math.sin(math.pi * 0.75 * (k / 10.0))) for k in range(11)]
        dc.line(pts, fill=gold, width=9)
        dh.line(pts, fill=235, width=9)
    sc = S / 320.0
    seq1 = ["a", "l", " ", "q", "m", "w", "l", " ", "w", "a", "T", "r"]
    seq2 = ["j", "b", "l", " ", "sh", "a", "y", "d", " ", "s", "l", "T"]
    draw_dasri_line(dc, seq1, 36, int(S * 0.24), sc, ink, w=max(5, S // 80))
    draw_dasri_line(dh, seq1, 36, int(S * 0.24), sc, 70, w=max(5, S // 80))
    draw_dasri_line(dc, seq2, 36, int(S * 0.50), sc, ink, w=max(5, S // 80))
    draw_dasri_line(dh, seq2, 36, int(S * 0.50), sc, 70, w=max(5, S // 80))
    for gi, gp in enumerate(_IZANI_G):
        for st in _svg_strokes(gp, 38 + gi * (S * 0.14), int(S * 0.74), sc * 0.62):
            dc.line(st, fill=gold, width=max(4, S // 96))
            dh.line(st, fill=215, width=max(4, S // 96))
    alb[:] = np.asarray(im, np.float32) / 255.0
    hd = (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85
    h[:] += hd
    rgh[:] = np.clip(rgh - 0.10 * np.abs(hd), 0.20, 0.94)


def _paint_tabist_frieze(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    teal = (28, 148, 144)
    gold = (238, 198, 92)
    cream = (242, 236, 220)
    dc.rectangle([16, 16, S - 16, S - 16], outline=gold, width=10)
    dh.rectangle([16, 16, S - 16, S - 16], outline=230, width=10)
    # Tabist 8-pointed Star sign (`Tastart`) at top center
    cx, cy, r_o, r_i = S * 0.5, S * 0.23, S * 0.11, S * 0.048
    star_pts = []
    for k in range(16):
        a = k * TAU / 16.0 - math.pi * 0.5
        rr = r_o if k % 2 == 0 else r_i
        star_pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    dc.polygon(star_pts, fill=gold, outline=teal)
    dh.polygon(star_pts, fill=240, outline=190)
    sc = S / 440.0
    draw_tabist_line(dc, "aleTTar tastart", 34, int(S * 0.42), sc, cream, w=max(5, S // 82))
    draw_tabist_line(dh, "aleTTar tastart", 34, int(S * 0.42), sc, 235, w=max(5, S // 82))
    draw_tabist_line(dc, "ibisen ahedman", 42, int(S * 0.68), sc, gold, w=max(5, S // 82))
    draw_tabist_line(dh, "ibisen ahedman", 42, int(S * 0.68), sc, 225, w=max(5, S // 82))
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.90
    rgh[:] = np.clip(rgh - 0.14, 0.12, 0.85)


def _paint_coyote_contour_stone(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    turq = (62, 186, 174)
    ochre = (216, 138, 56)
    dc.rectangle([14, 14, S - 14, S - 14], outline=ochre, width=8)
    dh.rectangle([14, 14, S - 14, S - 14], outline=195, width=8)
    for ry, col in ((0.12, turq), (0.40, ochre), (0.68, turq)):
        draw_cy_contour_band(dc, 28, S * ry, S - 56, S * 0.22, col, w=max(6, S // 72))
        draw_cy_contour_band(dh, 28, S * ry, S - 56, S * 0.22, 52, w=max(6, S // 72))
    alb[:] = np.asarray(im, np.float32) / 255.0
    hd = (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.95
    h[:] += hd
    ao[:] = np.clip(ao + np.minimum(0.0, hd * 0.45), 0.40, 1.0)
    rgh[:] = np.clip(rgh - 0.08 * np.abs(hd), 0.22, 0.94)


def build_cluster2_mat_specs() -> Dict[str, PBRMatSpec]:
    return {
        # Dasri / Mantis / Bitta
        "zabur_mudbrick": PBRMatSpec("zabur_mudbrick", "brick.mud.coursed", tint=(0.74, 0.57, 0.40), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=1.05),
        "juss_whitewash": PBRMatSpec("juss_whitewash", "plaster.white_stucco_02", tint=(0.95, 0.93, 0.88), keep=0.62, rough_bias=0.02, metallic=0.0, tile_m=1.10),
        "dasri_qamariya": PBRMatSpec("dasri_qamariya", "patterns/dasri/juss-qamariya-hirz", tint=(0.98, 0.96, 0.92), keep=0.86, rough_bias=-0.04, metallic=0.0, tile_m=0.85),
        "dasri_sadu": PBRMatSpec("dasri_sadu", "patterns/dasri/sadu-desert-horn", tint=(0.96, 0.92, 0.88), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.75),
        "dasri_plaque": PBRMatSpec("dasri_plaque", "stone.travertine", tint=(0.86, 0.80, 0.68), keep=0.48, rough_bias=0.02, metallic=0.0, wrap_repeat=False, painter=_paint_dasri_plaque),
        "teak_carved": PBRMatSpec("teak_carved", "wood.cedar.moorish", tint=(0.44, 0.27, 0.16), keep=0.58, rough_bias=-0.02, metallic=0.0, tile_m=0.80),
        "tamarisk_timber": PBRMatSpec("tamarisk_timber", "wood.weathered_brown_planks", tint=(0.50, 0.36, 0.24), keep=0.58, rough_bias=0.05, metallic=0.0, tile_m=0.95),
        "palm_mat_sieve": PBRMatSpec("palm_mat_sieve", "straw.reed.plaited", tint=(0.78, 0.66, 0.42), keep=0.65, rough_bias=0.04, metallic=0.0, tile_m=0.45),
        "palm_cordage": PBRMatSpec("palm_cordage", "fibre.rope.twist", tint=(0.74, 0.61, 0.40), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.35),
        "dragonblood_resin": PBRMatSpec("dragonblood_resin", "bark.amber", tint=(0.72, 0.14, 0.10), keep=0.48, rough_bias=-0.18, metallic=0.0, tile_m=0.40, emissive_factor=[0.12, 0.02, 0.01]),
        "frankincense_tears": PBRMatSpec("frankincense_tears", "wax.machine", tint=(0.94, 0.84, 0.56), keep=0.52, rough_bias=-0.12, metallic=0.0, tile_m=0.40),
        "copper_repousse": PBRMatSpec("copper_repousse", "metal.copper.mantra", tint=(0.86, 0.46, 0.25), keep=0.52, rough_bias=-0.08, metallic=0.92, tile_m=0.55),
        "cast_bronze": PBRMatSpec("cast_bronze", "metal.bronze.cast", tint=(0.78, 0.56, 0.28), keep=0.52, rough_bias=-0.05, metallic=0.90, tile_m=0.60),
        "brass_bright": PBRMatSpec("brass_bright", "metal.gold", tint=(0.88, 0.69, 0.28), keep=0.46, rough_bias=-0.10, metallic=0.92, tile_m=0.55),
        "goat_hide_bellows": PBRMatSpec("goat_hide_bellows", "hide.fur.brown", tint=(0.30, 0.22, 0.17), keep=0.48, rough_bias=0.04, metallic=0.0, tile_m=0.55),
        "soda_ash_crust": PBRMatSpec("soda_ash_crust", "ash.hearth", tint=(0.86, 0.84, 0.79), keep=0.55, rough_bias=0.08, metallic=0.0, tile_m=0.70),
        "lye_liquor": PBRMatSpec("lye_liquor", "ice.lake.saltrim", tint=(0.56, 0.48, 0.28), keep=0.45, rough_bias=-0.24, metallic=0.04, tile_m=0.65, alpha_blend=True, base_alpha=0.82),
        # East Abyss & Tabisti
        "halite_cyan_glow": PBRMatSpec("halite_cyan_glow", "rock.halite.cut", tint=(0.38, 0.90, 0.96), keep=0.48, rough_bias=-0.20, metallic=0.04, tile_m=0.55, emissive_factor=[0.32, 1.05, 1.25], alpha_blend=True, base_alpha=0.88),
        "halite_pink": PBRMatSpec("halite_pink", "rock.halite.cut", tint=(0.94, 0.80, 0.78), keep=0.58, rough_bias=-0.10, metallic=0.0, tile_m=0.65),
        "tin_mirror": PBRMatSpec("tin_mirror", "patterns/tabisti/tin-mirror-tizerzai", tint=(0.90, 0.93, 0.96), keep=0.72, rough_bias=-0.18, metallic=0.91, tile_m=0.55),
        "abyss_crimson_lacquer": PBRMatSpec("abyss_crimson_lacquer", "ceramic.glaze", tint=(0.64, 0.11, 0.13), keep=0.38, rough_bias=-0.18, metallic=0.06, tile_m=0.65),
        "zsolnay_teal": PBRMatSpec("zsolnay_teal", "roof.tile.zsolnay.teal", tint=(0.20, 0.72, 0.68), keep=0.72, rough_bias=-0.18, metallic=0.18, tile_m=0.65),
        "zsolnay_eosin": PBRMatSpec("zsolnay_eosin", "roof.tile.zsolnay.fine", tint=(0.82, 0.64, 0.26), keep=0.70, rough_bias=-0.18, metallic=0.28, tile_m=0.60),
        "tabisti_trencadis": PBRMatSpec("tabisti_trencadis", "mosaic.trencadis.tabisti", tint=(0.98, 0.98, 0.98), keep=0.88, rough_bias=-0.14, metallic=0.05, tile_m=0.80),
        "tabist_frieze_tile": PBRMatSpec("tabist_frieze_tile", "tile.kashi.teal_relief", tint=(0.22, 0.56, 0.58), keep=0.52, rough_bias=-0.12, metallic=0.08, wrap_repeat=False, painter=_paint_tabist_frieze),
        "clear_fountain_water": PBRMatSpec("clear_fountain_water", "ice.clear", tint=(0.24, 0.72, 0.78), keep=0.42, rough_bias=-0.28, metallic=0.04, tile_m=0.70, alpha_blend=True, base_alpha=0.78),
        "warm_electric_bulb": PBRMatSpec("warm_electric_bulb", "glass.moonglass", tint=(1.00, 0.84, 0.52), keep=0.35, rough_bias=-0.22, metallic=0.0, tile_m=0.40, emissive_factor=[1.55, 1.12, 0.48]),
        "ember_fire": PBRMatSpec("ember_fire", "bark.lava.molten", tint=(1.00, 0.56, 0.16), keep=0.68, rough_bias=-0.08, metallic=0.0, tile_m=0.45, emissive_factor=[1.65, 0.64, 0.14]),
        # Coyote Outlands (STRICT 0 GOLDEN FEATHERS!)
        "basalt_dressed": PBRMatSpec("basalt_dressed", "stone.basalt.polished", tint=(0.26, 0.28, 0.31), keep=0.56, rough_bias=0.06, metallic=0.0, tile_m=1.05),
        "basalt_columnar": PBRMatSpec("basalt_columnar", "rock.basalt.polygonal", tint=(0.22, 0.24, 0.27), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.90),
        "coyote_contour_slab": PBRMatSpec("coyote_contour_slab", "stone.basalt.polished", tint=(0.24, 0.25, 0.28), keep=0.46, rough_bias=0.04, metallic=0.0, wrap_repeat=False, painter=_paint_coyote_contour_stone),
        "coyote_kilim": PBRMatSpec("coyote_kilim", "patterns/coyote/kilim", tint=(0.98, 0.94, 0.88), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.75),
        "coyote_frieze": PBRMatSpec("coyote_frieze", "patterns/coyote/frieze", tint=(0.96, 0.92, 0.86), keep=0.86, rough_bias=0.04, metallic=0.0, tile_m=0.85),
        "emerald_schist": PBRMatSpec("emerald_schist", "rock.schist.emerald", tint=(0.24, 0.62, 0.42), keep=0.68, rough_bias=-0.08, metallic=0.04, tile_m=0.65),
        "emerald_crystal": PBRMatSpec("emerald_crystal", "glass.moonglass", tint=(0.14, 0.82, 0.46), keep=0.45, rough_bias=-0.22, metallic=0.05, tile_m=0.35, emissive_factor=[0.04, 0.22, 0.10]),
        "turquoise_inlay": PBRMatSpec("turquoise_inlay", "rock.turquoise.vein", tint=(0.24, 0.76, 0.74), keep=0.68, rough_bias=-0.12, metallic=0.0, tile_m=0.45),
        # White & Charcoal-Black Ostrich Plumes ONLY (strictly 0 gold/yellow!)
        "ostrich_plume_white": PBRMatSpec("ostrich_plume_white", "feather.plumage", tint=(0.95, 0.94, 0.92), keep=0.45, rough_bias=0.06, metallic=0.0, tile_m=0.40),
        "ostrich_plume_black": PBRMatSpec("ostrich_plume_black", "feather.plumage", tint=(0.16, 0.16, 0.18), keep=0.40, rough_bias=0.08, metallic=0.0, tile_m=0.40),
    }


# ==============================================================================
# 2. QUATERNION MATH, MULTI-NODE RIG COMPILER & 3D DYNAMIC CLEARANCE VERIFIER
# ==============================================================================

def _quat_axis_angle(axis: Tuple[float, float, float], angle: float) -> List[float]:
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


PoseDict = Dict[str, Tuple[Optional[Tuple[float, float, float]], Optional[List[float]]]]


def _sample_prims_points(prims: List[Dict[str, Any]], max_pts: int = 420) -> np.ndarray:
    chunks: List[np.ndarray] = []
    for p in prims:
        pos = p["pos"]
        idx = p["idx"].reshape(-1, 3)
        cents = (pos[idx[:, 0]] + pos[idx[:, 1]] + pos[idx[:, 2]]) / 3.0
        mids = 0.5 * (pos[idx[:, 0]] + pos[idx[:, 1]])
        chunks.extend([pos, cents, mids])
    all_pts = np.vstack(chunks).astype(np.float32)
    if len(all_pts) > max_pts:
        step = max(1, len(all_pts) // max_pts)
        all_pts = all_pts[::step][:max_pts]
    return all_pts


class AnimatedRigScene:
    def __init__(self, root_name: str, mat_specs: Dict[str, PBRMatSpec]) -> None:
        self.root_name = root_name
        self.mat_specs = mat_specs
        self.nodes: List[Dict[str, Any]] = [{
            "name": root_name,
            "translation": [0.0, 0.0, 0.0],
            "rotation": [0.0, 0.0, 0.0, 1.0],
            "children": [],
        }]
        self._name_to_idx: Dict[str, int] = {root_name: 0}
        self._parent_of: Dict[int, int] = {}
        self._visual_builders: Dict[int, MultiMatMeshBuilder] = {}
        self._collider_specs: Dict[int, Tuple[Tuple[float, float, float], float, float, float]] = {}
        self._clips: List[Dict[str, Any]] = []

    def new_mesh(self, label: str) -> MultiMatMeshBuilder:
        return MultiMatMeshBuilder(label, self.mat_specs)

    def add_empty(
        self, name: str, parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
        extras: Optional[Dict[str, Any]] = None,
    ) -> int:
        assert name not in self._name_to_idx, f"Duplicate node name {name!r} in {self.root_name}"
        ni = len(self.nodes)
        nd: Dict[str, Any] = {
            "name": name,
            "translation": [float(c) for c in translation],
            "rotation": [0.0, 0.0, 0.0, 1.0] if rotation_quat is None else [float(c) for c in rotation_quat],
        }
        if extras:
            nd["extras"] = extras
        self.nodes.append(nd)
        self._name_to_idx[name] = ni
        self._parent_of[ni] = parent
        self.nodes[parent].setdefault("children", []).append(ni)
        return ni

    def add_visual(
        self, name: str, builder: MultiMatMeshBuilder, parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        ni = self.add_empty(name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        self._visual_builders[ni] = builder
        return ni

    def add_collider_box(
        self, name: str, size_whd: Tuple[float, float, float],
        y0: float = 0.0, cx: float = 0.0, cz: float = 0.0, parent: int = 0,
    ) -> int:
        assert name.lower().endswith("-convcolonly"), f"Collider node {name!r} must end with -convcolonly"
        ni = self.add_empty(name, parent=parent)
        self._collider_specs[ni] = (size_whd, y0, cx, cz)
        return ni

    def add_clip(self, clip_name: str, duration: float, n_frames: int, loop: bool, pose_fn: Callable[[float], PoseDict]) -> None:
        self._clips.append({"name": clip_name, "duration": duration, "n_frames": n_frames, "loop": loop, "pose_fn": pose_fn})

    def _world_visual_points(self, compiled: Dict[int, List[Dict[str, Any]]]) -> np.ndarray:
        pts: List[np.ndarray] = []

        def _walk(ni: int, pr: np.ndarray, pp: np.ndarray) -> None:
            nd = self.nodes[ni]
            tr = np.asarray(nd["translation"], dtype=np.float32)
            wr = pr @ _rot_from_quat(nd["rotation"])
            wp = pp + pr @ tr
            if ni in compiled:
                for p in compiled[ni]:
                    pts.append(p["pos"] @ wr.T + wp)
            for ch in nd.get("children", []):
                _walk(int(ch), wr, wp)

        _walk(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
        return np.vstack(pts)

    def fit_to_target_wdh(self, target_wdh: Tuple[float, float, float]) -> None:
        tmp_compiled = {ni: b.compile_primitives() for ni, b in self._visual_builders.items()}
        all_p = self._world_visual_points(tmp_compiled)
        bmin, bmax = all_p.min(axis=0), all_p.max(axis=0)
        span = np.maximum(bmax - bmin, 1e-5)
        tw, td, th = target_wdh
        sx, sy, sz = tw / float(span[0]), th / float(span[1]), td / float(span[2])
        scale = np.array([sx, sy, sz], dtype=np.float32)
        inv_s = np.array([1.0 / sx, 1.0 / sy, 1.0 / sz], dtype=np.float32)
        cx, cz = 0.5 * float(bmin[0] + bmax[0]), 0.5 * float(bmin[2] + bmax[2])
        shift0 = np.array([-cx, -float(bmin[1]), -cz], dtype=np.float32)

        for ni, b in self._visual_builders.items():
            for m in b._pos:
                for i in range(len(b._pos[m])):
                    b._pos[m][i] = b._pos[m][i] * scale
                    n = b._nrm[m][i] * inv_s
                    nl = np.linalg.norm(n, axis=-1, keepdims=True)
                    b._nrm[m][i] = np.where(nl > 1e-8, n / np.maximum(nl, 1e-8), n)

        root_children = set(self.nodes[0].get("children", []))
        for ni in range(1, len(self.nodes)):
            nd = self.nodes[ni]
            nm = str(nd["name"])
            if nm.startswith("Anchor_"):
                continue
            t = np.asarray(nd["translation"], dtype=np.float32)
            t = (t + shift0) * scale if ni in root_children else t * scale
            nd["translation"] = [float(t[0]), float(t[1]), float(t[2])]

        re_compiled = {ni: b.compile_primitives() for ni, b in self._visual_builders.items()}
        p2 = self._world_visual_points(re_compiled)
        dy_fix = -float(p2[:, 1].min())
        if abs(dy_fix) > 1e-6:
            for ch in self.nodes[0].get("children", []):
                nm = str(self.nodes[ch]["name"])
                if not nm.startswith("Anchor_") and ch not in self._collider_specs:
                    self.nodes[ch]["translation"][1] += dy_fix

    def verify_dynamic_clearance(self, compiled: Dict[int, List[Dict[str, Any]]], min_clearance_m: float = 0.050) -> Tuple[float, float]:
        """Samples 3D surface point clouds across 12 phases of every clip and verifies:
           1. Zero dynamic ground penetration (`min_dyn_y >= -0.002 m`)
           2. Non-parent-child moving vs static & moving vs moving clearance `>= min_clearance_m` (`5.0 cm`),
              filtering out intentional rest-pose bearing/hinge contact (`rest_dist < min_clearance_m` must NOT get closer!).
        """
        local_samples = {ni: _sample_prims_points(prims) for ni, prims in compiled.items()}
        anim_names: Set[str] = set()
        for cl in self._clips:
            anim_names.update(cl["pose_fn"](0.0).keys())

        def _pose_world_pts(pose_over: Optional[PoseDict]) -> Dict[int, np.ndarray]:
            out: Dict[int, np.ndarray] = {}

            def _walk(ni: int, pr: np.ndarray, pp: np.ndarray) -> None:
                nd = self.nodes[ni]
                nm = str(nd["name"])
                tr = np.asarray(nd["translation"], dtype=np.float64)
                rq = np.asarray(nd["rotation"], dtype=np.float64)
                if pose_over and nm in pose_over:
                    dt, dq = pose_over[nm]
                    if dt is not None:
                        tr = tr + np.asarray(dt, dtype=np.float64)
                    if dq is not None:
                        rq = _quat_mul(rq, dq)
                wr = pr @ _rot_from_quat(rq)
                wp = pp + pr @ tr.astype(np.float32)
                if ni in local_samples:
                    out[ni] = local_samples[ni] @ wr.T + wp
                for ch in nd.get("children", []):
                    _walk(int(ch), wr, wp)

            _walk(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
            return out

        rest_pts = _pose_world_pts(None)
        vis_nis = sorted(local_samples.keys())

        def _is_related(a: int, b: int) -> bool:
            # Direct parent-child shares a joint bearing by design
            return self._parent_of.get(a) == b or self._parent_of.get(b) == a

        def _has_anim_ancestor(ni: int) -> bool:
            cur: Optional[int] = ni
            while cur is not None and cur != 0:
                if str(self.nodes[cur]["name"]) in anim_names:
                    return True
                cur = self._parent_of.get(cur)
            return False

        # Compute rest-pose pairwise minimum distances for pairs where at least one node moves
        pairs: List[Tuple[int, int, float]] = []
        for idx_a, na in enumerate(vis_nis):
            for nb in vis_nis[idx_a + 1:]:
                if _is_related(na, nb):
                    continue
                if not (_has_anim_ancestor(na) or _has_anim_ancestor(nb)):
                    continue
                pa, pb = rest_pts[na], rest_pts[nb]
                dmat = np.linalg.norm(pa[:, None, :] - pb[None, :, :], axis=-1)
                pairs.append((na, nb, float(dmat.min())))

        worst_clearance = 999.0
        worst_pair = ""
        min_dyn_y = 999.0
        for cl in self._clips:
            for u in np.linspace(0.0, 1.0, 12):
                p_pts = _pose_world_pts(cl["pose_fn"](float(u)))
                for pts in p_pts.values():
                    min_dyn_y = min(min_dyn_y, float(pts[:, 1].min()))
                for na, nb, d_rest in pairs:
                    d_now = float(np.linalg.norm(p_pts[na][:, None, :] - p_pts[nb][None, :, :], axis=-1).min())
                    if d_now < worst_clearance:
                        worst_clearance = d_now
                        worst_pair = f"{self.nodes[na]['name']}<->{self.nodes[nb]['name']}@{cl['name']}(u={u:.2f})"
                    assert d_now >= min_clearance_m, (
                        f"{self.root_name}: dynamic self-clipping {d_now*100:.2f} cm < {min_clearance_m*100:.1f} cm "
                        f"on {self.nodes[na]['name']} vs {self.nodes[nb]['name']} in {cl['name']} u={u:.2f} (rest={d_rest*100:.2f} cm)"
                    )
        assert min_dyn_y >= -0.002, f"{self.root_name}: animated part penetrates ground (min_dyn_y={min_dyn_y:.4f} m)!"
        return worst_clearance, min_dyn_y

    def export_glb(
        self, out_path: Path, target_wdh: Tuple[float, float, float],
        expected_clips: Optional[List[str]] = None,
    ) -> Dict[str, Any]:
        self.fit_to_target_wdh(target_wdh)

        compiled: Dict[int, List[Dict[str, Any]]] = {}
        used_mats: List[str] = []
        used_set: Set[str] = set()
        for ni, b in self._visual_builders.items():
            prims = b.compile_primitives()
            compiled[ni] = prims
            for pr in prims:
                mn = str(pr["material"])
                if mn not in used_set:
                    used_set.add(mn)
                    used_mats.append(mn)
        assert used_mats, f"{out_path}: no visual materials"

        pts_final = self._world_visual_points(compiled)
        bmin, bmax = pts_final.min(axis=0), pts_final.max(axis=0)
        assert abs(float(bmin[1])) <= 1e-4, f"{out_path.name}: min_y={bmin[1]} violates 0.00000"

        min_clr, min_dyn_y = self.verify_dynamic_clearance(compiled, min_clearance_m=0.050)

        spec_by_mname = {f"mat_{s.name}": s for s in self.mat_specs.values()}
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
                assert np.all(np.isfinite(ac)), f"NaN/Inf in {out_path.name}"
            bv_i = _bv(ac.tobytes(), target=target)
            entry: Dict[str, Any] = {"bufferView": bv_i, "byteOffset": 0, "componentType": comp, "count": int(len(ac)), "type": atype}
            if minmax:
                fl = ac.reshape(len(ac), -1)
                entry["min"] = [float(fl[:, 0].min())] if fl.shape[1] == 1 else [float(x) for x in fl.min(axis=0)]
                entry["max"] = [float(fl[:, 0].max())] if fl.shape[1] == 1 else [float(x) for x in fl.max(axis=0)]
            idx = len(accessors)
            accessors.append(entry)
            return idx

        samplers = [
            {"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497},
            {"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071},
        ]
        images, textures, materials_list = [], [], []
        mat_idx_map: Dict[str, int] = {}
        img_dedup: Dict[bytes, int] = {}
        tex_dedup: Dict[Tuple[int, int], int] = {}

        for mname in used_mats:
            mspec = spec_by_mname[mname]
            alb_jpg, orm_jpg, nrm_jpg = bake_pbr_textures(mspec)
            samp_i = 0 if mspec.wrap_repeat else 1
            t_ids = []
            for sfx, jb in (("albedo", alb_jpg), ("orm", orm_jpg), ("normal", nrm_jpg)):
                ii = img_dedup.get(jb)
                if ii is None:
                    ii = len(images)
                    images.append({"name": f"{mspec.name}_{sfx}", "bufferView": _bv(jb, None), "mimeType": "image/jpeg"})
                    img_dedup[jb] = ii
                tk = (samp_i, ii)
                ti = tex_dedup.get(tk)
                if ti is None:
                    ti = len(textures)
                    textures.append({"sampler": samp_i, "source": ii})
                    tex_dedup[tk] = ti
                t_ids.append(ti)

            me: Dict[str, Any] = {
                "name": mname,
                "pbrMetallicRoughness": {
                    "baseColorFactor": [1.0, 1.0, 1.0, float(mspec.base_alpha)],
                    "baseColorTexture": {"index": t_ids[0]},
                    "metallicFactor": 1.0,
                    "roughnessFactor": 1.0,
                    "metallicRoughnessTexture": {"index": t_ids[1]},
                },
                "normalTexture": {"index": t_ids[2], "scale": 1.0},
                "occlusionTexture": {"index": t_ids[1], "strength": 0.85},
                "doubleSided": bool(mspec.double_sided),
            }
            if mspec.alpha_blend:
                me["alphaMode"] = "BLEND"
            if mspec.emissive_factor is not None:
                me["emissiveFactor"] = [float(x) for x in mspec.emissive_factor]
                me["emissiveTexture"] = {"index": t_ids[0]}
            mat_idx_map[mname] = len(materials_list)
            materials_list.append(me)

        meshes_list: List[Dict[str, Any]] = []
        vis_tris = 0
        out_nodes = [json.loads(json.dumps(nd)) for nd in self.nodes]

        for ni, prims in compiled.items():
            g_prims = []
            for p in prims:
                pos, idx = p["pos"], p["idx"]
                ap = _acc(pos, 5126, "VEC3", 34962, minmax=True)
                an = _acc(p["nrm"], 5126, "VEC3", 34962)
                at = _acc(p["tan"], 5126, "VEC4", 34962)
                au = _acc(p["uv"], 5126, "VEC2", 34962)
                ai = _acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                vis_tris += len(idx) // 3
                g_prims.append({
                    "attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au},
                    "indices": ai,
                    "material": mat_idx_map[str(p["material"])],
                    "mode": 4,
                })
            mi = len(meshes_list)
            meshes_list.append({"name": f"{out_nodes[ni]['name']}Mesh", "primitives": g_prims})
            out_nodes[ni]["mesh"] = mi

        for ni, (sz_whd, cy0, ccx, ccz) in self._collider_specs.items():
            col = build_convex_box_collider(sz_whd, y0=cy0, cx=ccx, cz=ccz)
            ap = _acc(col["pos"], 5126, "VEC3", 34962, minmax=True)
            an = _acc(col["nrm"], 5126, "VEC3", 34962)
            at = _acc(col["tan"], 5126, "VEC4", 34962)
            au = _acc(col["uv"], 5126, "VEC2", 34962)
            ai = _acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            mi = len(meshes_list)
            meshes_list.append({
                "name": f"{out_nodes[ni]['name']}Mesh",
                "primitives": [{"attributes": {"POSITION": ap, "NORMAL": an, "TANGENT": at, "TEXCOORD_0": au}, "indices": ai, "material": 0, "mode": 4}],
            })
            out_nodes[ni]["mesh"] = mi

        for nd in out_nodes:
            if not nd.get("children"):
                nd.pop("children", None)

        animations: List[Dict[str, Any]] = []
        for cl in self._clips:
            n_fr = int(cl["n_frames"])
            times = np.linspace(0.0, float(cl["duration"]), n_fr, dtype=np.float32)
            u_vals = np.linspace(0.0, 1.0, n_fr, dtype=np.float64)
            pose_fn = cl["pose_fn"]
            s0 = pose_fn(0.0)
            trs_map: Dict[str, List[np.ndarray]] = {nm: [] for nm, (dt, _) in s0.items() if dt is not None}
            rot_map: Dict[str, List[np.ndarray]] = {nm: [] for nm, (_, dq) in s0.items() if dq is not None}

            for u in u_vals:
                fr = pose_fn(float(u))
                for nm in s0:
                    ni = self._name_to_idx[nm]
                    rt = np.asarray(out_nodes[ni]["translation"], dtype=np.float64)
                    rq = np.asarray(out_nodes[ni]["rotation"], dtype=np.float64)
                    dt, dq = fr[nm]
                    if nm in trs_map and dt is not None:
                        trs_map[nm].append((rt + np.asarray(dt, dtype=np.float64)).astype(np.float32))
                    if nm in rot_map and dq is not None:
                        qa = _quat_mul(rq, dq)
                        if rot_map[nm] and float(np.dot(rot_map[nm][-1], qa)) < 0.0:
                            qa = -qa
                        rot_map[nm].append(qa.astype(np.float32))

            ta = _acc(times, 5126, "SCALAR", None, minmax=True)
            samps, chans = [], []
            for nm, arr_l in trs_map.items():
                va = _acc(np.vstack(arr_l), 5126, "VEC3", None, minmax=True)
                samps.append({"input": ta, "output": va, "interpolation": "LINEAR"})
                chans.append({"sampler": len(samps) - 1, "target": {"node": self._name_to_idx[nm], "path": "translation"}})
            for nm, arr_l in rot_map.items():
                qa = _acc(np.vstack(arr_l), 5126, "VEC4", None)
                samps.append({"input": ta, "output": qa, "interpolation": "LINEAR"})
                chans.append({"sampler": len(samps) - 1, "target": {"node": self._name_to_idx[nm], "path": "rotation"}})
            animations.append({"name": cl["name"], "samplers": samps, "channels": chans, "extras": {"loop": bool(cl["loop"])}})

        if expected_clips is not None:
            assert [a["name"] for a in animations] == expected_clips, f"{out_path.name}: clips mismatch"

        gltf: Dict[str, Any] = {
            "asset": {"version": "2.0", "generator": "Krator build_cluster2_stations.py"},
            "scene": 0,
            "scenes": [{"name": self.root_name, "nodes": [0]}],
            "nodes": out_nodes,
            "meshes": meshes_list,
            "materials": materials_list,
            "textures": textures,
            "images": images,
            "samplers": samplers,
            "accessors": accessors,
            "bufferViews": buffer_views,
            "buffers": [{"byteLength": byte_offset}],
            "animations": animations,
        }

        jb = json.dumps(gltf, separators=(",", ":"), allow_nan=False).encode("utf-8")
        jb += b" " * ((4 - (len(jb) % 4)) % 4)
        bb = b"".join(bin_chunks)
        total_len = 12 + 8 + len(jb) + 8 + len(bb)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        with open(out_path, "wb") as f:
            f.write(struct.pack("<III", 0x46546C67, 2, total_len))
            f.write(struct.pack("<II", len(jb), 0x4E4F534A))
            f.write(jb)
            f.write(struct.pack("<II", len(bb), 0x004E4942))
            f.write(bb)

        gjson = assert_glb_100pct_pbr(out_path)
        all_names = [n.get("name", "") for n in gjson["nodes"]]
        assert len(all_names) == len(set(all_names)), f"{out_path.name}: duplicate node names {all_names}"
        span = bmax - bmin
        return {
            "path": out_path.relative_to(REPO_ROOT).as_posix(),
            "tris": vis_tris,
            "wdh": (round(float(span[0]), 3), round(float(span[2]), 3), round(float(span[1]), 3)),
            "min_y": round(float(bmin[1]), 6),
            "min_clr_cm": round(min_clr * 100.0, 2),
            "min_dyn_y": round(min_dyn_y, 5),
            "kb": round(total_len / 1024.0, 1),
            "mats": [m["name"] for m in gjson["materials"]],
        }


def _add_tri_clips(
    rig: AnimatedRigScene,
    idle_fn: Callable[[float], PoseDict],
    work_fn: Callable[[float], PoseDict],
    burst_fn: Callable[[float], PoseDict],
    durs: Tuple[float, float, float] = (4.2, 2.6, 2.0),
) -> None:
    rig.add_clip("idle_loop", durs[0], 25, True, idle_fn)
    rig.add_clip("work_cycle", durs[1], 29, True, work_fn)
    rig.add_clip("interact_burst", durs[2], 25, False, burst_fn)


# ==============================================================================
# 3. BUILD ALL 8 CLUSTER 2 HERO STATIONS
# ==============================================================================

def build_all_cluster2_stations(mats: Dict[str, PBRMatSpec]) -> List[Dict[str, Any]]:
    results: List[Dict[str, Any]] = []
    req_clips = ["idle_loop", "work_cycle", "interact_burst"]

    # --------------------------------------------------------------------------
    # 1. mantis_resin_steelyard_winnow_rig (3.60 x 2.40 x 2.90 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("mantis_resin_steelyard_winnow_rig", mats)
    base = rig.new_mesh("MantisResinBase")
    # Stepped Socotran limestone/zabur & carved teak sorting plinth (3.60 x 2.40 m)
    base.add_box("zabur_mudbrick", (3.60, 0.22, 2.40), center=(0.0, 0.11, 0.0))
    base.add_box("juss_whitewash", (3.32, 0.14, 2.12), center=(0.0, 0.29, 0.0))
    # Left (-X = -0.82): Tall carved teak & cast-bronze steelyard gallows post rising to y = 2.90 m
    base.add_box("teak_carved", (0.34, 2.48, 0.34), center=(-0.82, 1.60, -0.52))
    base.add_box("teak_carved", (0.58, 0.18, 0.58), center=(-0.82, 2.81, -0.52))
    base.add_tube_between("teak_carved", (-0.82, 2.15, -0.46), (-0.82, 2.68, +0.18), 0.055, n_seg=8)
    base.add_box("cast_bronze", (0.18, 0.24, 0.92), center=(-0.82, 2.72, -0.10))
    # Resin grading bench & tear-resin bowls under steelyard (-X)
    base.add_box("teak_carved", (1.36, 0.62, 0.88), center=(-0.82, 0.67, -0.52))
    base.add_quad_panel("dasri_sadu", 1.18, 0.42, center=(-0.82, 0.68, -0.07))
    for bx_r, rmat in ((-1.18, "dragonblood_resin"), (-0.46, "frankincense_tears")):
        base.add_lathe("copper_repousse", [(0.0, 0.98), (0.19, 1.00), (0.24, 1.12), (0.21, 1.12), (0.16, 1.02), (0.0, 1.02)], n_seg=14, offset=(bx_r, 0.0, -0.52))
        base.add_sphere(rmat, 0.15, center=(bx_r, 1.06, -0.52), scale_xyz=(1.0, 0.45, 1.0))
    # Right (+X = +0.92): Trestle stand & graded chute for the rotary palm-mat winnowing sieve
    for sz_t in (-0.64, +0.64):
        base.add_box("teak_carved", (0.18, 1.32, 0.18), center=(+0.92, 1.02, sz_t))
        base.add_tube_between("tamarisk_timber", (+0.42, 0.36, sz_t), (+0.92, 1.56, sz_t), 0.045, n_seg=8)
        base.add_tube_between("tamarisk_timber", (+1.42, 0.36, sz_t), (+0.92, 1.56, sz_t), 0.045, n_seg=8)
    base.add_box("teak_carved", (0.98, 0.08, 1.06), center=(+0.92, 0.72, 0.0), rot=rot_z(-0.18))
    base.add_sphere("dragonblood_resin", 0.22, center=(+1.36, 0.46, 0.0), scale_xyz=(1.0, 0.42, 1.2))
    base.add_quad_panel("dasri_plaque", 0.68, 0.46, center=(0.0, 0.64, -0.98))
    rig.add_visual("MantisResinFrame", base)

    # Articulated Bronze Steelyard Beam at (-0.82, 2.54, +0.26) — well clear in +Z of gallows post at z=-0.52!
    sbeam = rig.new_mesh("SteelyardBeam")
    sbeam.add_cylinder("cast_bronze", 0.032, 0.024, 1.54, n_seg=12, axis="x", center=(+0.12, 0.0, 0.0))
    sbeam.add_sphere("brass_bright", 0.068, center=(0.0, 0.0, 0.0))
    sbeam.add_lathe("cast_bronze", [(0.0, -0.06), (0.09, -0.02), (0.04, +0.08), (0.0, +0.10)], n_seg=10, offset=(-0.62, 0.0, 0.0))
    nb_beam = rig.add_visual("Node_SteelyardBeam", sbeam, translation=(-0.82, 2.54, +0.26))

    # Child Sliding Poise Weight on +X arm of steelyard beam (parent=nb_beam)
    poise = rig.new_mesh("PoiseWeight")
    poise.add_cylinder("brass_bright", 0.052, 0.052, 0.08, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    poise.add_tube_between("palm_cordage", (0.0, -0.04, 0.0), (0.0, -0.26, 0.0), 0.012, n_seg=6)
    poise.add_lathe("cast_bronze", [(0.0, -0.50), (0.11, -0.44), (0.09, -0.28), (0.0, -0.26)], n_seg=12)
    rig.add_visual("Node_PoiseWeight", poise, parent=nb_beam, translation=(+0.46, 0.0, 0.0))

    # Child Suspended Copper Resin Scale Pan at (-0.54, 0.0, 0.0) of beam, counter-rotated so pan stays plumb!
    span_m = rig.new_mesh("ResinScalePan")
    for k_c in range(3):
        a = k_c * TAU / 3.0
        span_m.add_tube_between("palm_cordage", (0.0, 0.0, 0.0), (0.24 * math.cos(a), -0.78, 0.24 * math.sin(a)), 0.010, n_seg=6)
    span_m.add_lathe("copper_repousse", [(0.0, -0.84), (0.26, -0.82), (0.29, -0.75), (0.25, -0.75), (0.22, -0.80), (0.0, -0.80)], n_seg=16)
    span_m.add_sphere("frankincense_tears", 0.16, center=(0.0, -0.77, 0.0), scale_xyz=(1.0, 0.42, 1.0))
    rig.add_visual("Node_ResinScalePan", span_m, parent=nb_beam, translation=(-0.54, 0.0, 0.0))

    # Articulated Rotary Palm-Mat Winnowing Sieve Drum at (+0.92, 1.56, 0.0), r=0.40 clear of trestles at z=+-0.64 and chute at y=0.72!
    sieve = rig.new_mesh("WinnowSieveDrum")
    sieve.add_cylinder("cast_bronze", 0.036, 0.036, 1.58, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    sieve.add_cylinder("palm_mat_sieve", 0.38, 0.36, 0.88, n_seg=16, axis="z", center=(0.0, 0.0, 0.0))
    for sz_r in (-0.42, 0.0, +0.42):
        sieve.add_torus("teak_carved", 0.385, 0.024, n_maj=16, n_min=6, axis="z", offset=(0.0, 0.0, sz_r))
    # Crank arm on +Z end (+0.82) clear of +0.64 post by 18 cm!
    sieve.add_box("brass_bright", (0.06, 0.34, 0.04), center=(0.0, 0.15, +0.82))
    sieve.add_cylinder("teak_carved", 0.028, 0.028, 0.18, n_seg=8, axis="z", center=(0.0, 0.30, +0.91))
    rig.add_visual("Node_WinnowSieveDrum", sieve, translation=(+0.92, 1.56, 0.0))

    rig.add_collider_box("MantisResinCol-convcolonly", (3.45, 2.75, 2.25), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.10, 0.0, 1.45))
    rig.add_empty("Anchor_Player", translation=(-0.75, 0.0, 1.48))

    def _mantis_pose(tilt_amp: float, poise_dx: float, turns: int):
        def _fn(u: float) -> PoseDict:
            ang = tilt_amp * math.sin(TAU * u)
            dx = poise_dx * math.sin(TAU * u)
            return {
                "Node_SteelyardBeam": (None, _quat_axis_angle((0.0, 0.0, 1.0), ang)),
                "Node_ResinScalePan": (None, _quat_axis_angle((0.0, 0.0, 1.0), -ang)),
                "Node_PoiseWeight": ((dx, 0.0, 0.0), None),
                "Node_WinnowSieveDrum": (None, _quat_axis_angle((0.0, 0.0, 1.0), TAU * turns * u)),
            }
        return _fn

    _add_tri_clips(rig, _mantis_pose(0.05, 0.03, 1), _mantis_pose(0.14, 0.14, 2), _mantis_pose(0.22, 0.22, 3))
    results.append(rig.export_glb(OUT_DASRI / "mantis_resin_steelyard_winnow_rig.glb", (3.60, 2.40, 2.90), req_clips))

    # --------------------------------------------------------------------------
    # 2. dasri_copper_mezcal_alembic_rig (3.20 x 2.20 x 2.60 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("dasri_copper_mezcal_alembic_rig", mats)
    base = rig.new_mesh("DasriAlembicBase")
    # Coursed zabur mudbrick & juss plaster platform (3.20 x 2.20 m)
    base.add_box("zabur_mudbrick", (3.20, 0.22, 2.20), center=(0.0, 0.11, 0.0))
    # Main domed furnace hearth at (-0.30, y, -0.18) + glowing ember arch
    base.add_cylinder("zabur_mudbrick", 0.68, 0.62, 0.86, n_seg=18, center=(-0.30, 0.65, -0.18))
    base.add_annulus("juss_whitewash", 0.56, 0.66, 1.04, 1.12, n_seg=18, offset=(-0.30, 0.0, -0.18))
    base.add_box("ember_fire", (0.34, 0.28, 0.10), center=(-0.30, 0.46, +0.42))
    # Hammered repousse copper onion pot + towering swan-neck `al-inbiq` cap reaching y = 2.60 m!
    base.add_lathe("copper_repousse", [
        (0.0, 1.08), (0.54, 1.12), (0.64, 1.42), (0.48, 1.76), (0.24, 1.92),
        (0.34, 2.12), (0.26, 2.38), (0.10, 2.56), (0.0, 2.60),
    ], n_seg=22, offset=(-0.30, 0.0, -0.18))
    # Lyne arm curving into stone-curbed condensing worm tub on +X (+0.98, y, -0.18)
    base.add_polyline_tube("copper_repousse", [
        (-0.22, 2.46, -0.18), (+0.32, 2.52, -0.18), (+0.86, 2.02, -0.18), (+0.98, 1.48, -0.18),
    ], radius=0.052, n_seg=10)
    base.add_lathe("juss_whitewash", [(0.0, 0.22), (0.50, 0.22), (0.54, 1.42), (0.46, 1.42), (0.44, 0.34), (0.0, 0.34)], n_seg=18, offset=(+0.98, 0.0, -0.18))
    base.add_cylinder("clear_fountain_water", 0.45, 0.45, 0.04, n_seg=16, center=(+0.98, 1.34, -0.18))
    for cy_w in (0.68, 0.92, 1.16):
        base.add_torus("copper_repousse", 0.28, 0.026, n_maj=16, n_min=6, offset=(+0.98, cy_w, -0.18))
    # Distillate spout & glazed ceramic spirit-receiver jar at (+0.98, y, +0.58)
    base.add_tube_between("brass_bright", (+0.98, 0.62, +0.32), (+0.98, 0.56, +0.58), 0.026, n_seg=8)
    base.add_lathe("zsolnay_teal", [(0.0, 0.22), (0.16, 0.24), (0.22, 0.42), (0.12, 0.54), (0.0, 0.54)], n_seg=14, offset=(+0.98, 0.0, +0.62))
    # Side qishr coffee-husk roaster cradle on -X (-1.18, y, +0.28)
    for sz_q in (-0.06, +0.62):
        base.add_box("zabur_mudbrick", (0.44, 0.46, 0.12), center=(-1.18, 0.45, sz_q))
    base.add_box("ember_fire", (0.32, 0.08, 0.46), center=(-1.18, 0.28, +0.28))
    # Tuyere stand on front-left & Dasri plaque
    base.add_box("zabur_mudbrick", (0.40, 0.24, 0.40), center=(-0.48, 0.34, +0.72))
    base.add_quad_panel("dasri_plaque", 0.58, 0.38, center=(-0.30, 0.68, -0.86), rot=rot_y(math.pi))
    rig.add_visual("DasriAlembicHearth", base)

    # Articulated Concertina Goat-Hide Bellows Top Leaf at (-0.48, 0.74, +0.72) — >= 12 cm clear of stand, hearth & roaster!
    bel = rig.new_mesh("AlembicBellows")
    bel.add_box("teak_carved", (0.36, 0.045, 0.48), center=(0.0, +0.08, +0.14))
    bel.add_cylinder("goat_hide_bellows", 0.15, 0.18, 0.12, n_seg=12, center=(0.0, 0.0, +0.16))
    bel.add_tube_between("teak_carved", (0.0, +0.09, +0.34), (0.0, +0.14, +0.56), 0.026, n_seg=8)
    bel.add_tube_between("brass_bright", (0.0, +0.02, -0.04), (+0.08, -0.02, -0.14), 0.022, n_seg=8)
    rig.add_visual("Node_AlembicBellows", bel, translation=(-0.48, 0.74, +0.72))

    # Articulated Perforated Copper Qishr Roaster Drum at (-1.18, 1.06, +0.28) — >= 16 cm above cradle walls across 360 crank!
    qdrum = rig.new_mesh("QishrRoasterDrum")
    qdrum.add_cylinder("cast_bronze", 0.026, 0.026, 0.96, n_seg=10, axis="z", center=(0.0, 0.0, +0.08))
    qdrum.add_cylinder("copper_repousse", 0.18, 0.18, 0.46, n_seg=14, axis="z", center=(0.0, 0.0, 0.0))
    for sz_b in (-0.18, +0.18):
        qdrum.add_torus("brass_bright", 0.186, 0.016, n_maj=14, n_min=5, axis="z", offset=(0.0, 0.0, sz_b))
    qdrum.add_box("brass_bright", (0.045, 0.20, 0.035), center=(0.0, 0.08, +0.52))
    qdrum.add_cylinder("teak_carved", 0.024, 0.024, 0.14, n_seg=8, axis="z", center=(0.0, 0.16, +0.60))
    rig.add_visual("Node_QishrRoasterDrum", qdrum, translation=(-1.18, 1.06, +0.28))

    # Articulated Spirit-Safe Brass Valve Wheel at (+0.98, 0.96, +0.52) — >= 14 cm proud of worm tub!
    swheel = rig.new_mesh("SpiritCutWheel")
    swheel.add_torus("brass_bright", 0.16, 0.020, n_maj=14, n_min=5, axis="z")
    for k in range(5):
        a = k * TAU / 5.0
        swheel.add_tube_between("copper_repousse", (0.0, 0.0, 0.0), (0.15 * math.cos(a), 0.15 * math.sin(a), 0.0), 0.014, n_seg=6)
    rig.add_visual("Node_SpiritCutWheel", swheel, translation=(+0.98, 0.96, +0.52))

    rig.add_collider_box("DasriAlembicCol-convcolonly", (3.05, 2.45, 2.05), y0=0.0)
    rig.add_empty("Socket_EmberGlow", translation=(-0.30, 0.48, +0.48))
    rig.add_empty("Anchor_Operator_0", translation=(-0.45, 0.0, 1.38))
    rig.add_empty("Anchor_Player", translation=(+0.45, 0.0, 1.42))

    def _alembic_pose(pump_ang: float, turns: int, valve_ang: float):
        def _fn(u: float) -> PoseDict:
            pump = pump_ang * (0.5 - 0.5 * math.cos(TAU * 2.0 * u))
            return {
                "Node_AlembicBellows": (None, _quat_axis_angle((1.0, 0.0, 0.0), pump)),
                "Node_QishrRoasterDrum": (None, _quat_axis_angle((0.0, 0.0, 1.0), TAU * turns * u)),
                "Node_SpiritCutWheel": (None, _quat_axis_angle((0.0, 0.0, 1.0), valve_ang * math.sin(TAU * u))),
            }
        return _fn

    _add_tri_clips(rig, _alembic_pose(0.06, 1, 0.15), _alembic_pose(0.20, 2, 0.95), _alembic_pose(0.28, 3, 2.10))
    results.append(rig.export_glb(OUT_DASRI / "dasri_copper_mezcal_alembic_rig.glb", (3.20, 2.20, 2.60), req_clips))

    # --------------------------------------------------------------------------
    # 3. abyss_salt_crystal_altar_rig (4.40 x 4.40 x 3.40 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("abyss_salt_crystal_altar_rig", mats)
    base = rig.new_mesh("AbyssSaltAltarBase")
    # Stepped octagonal basalt & pink-halite sanctuary dais (4.40 x 4.40 m)
    base.add_lathe("basalt_dressed", [(0.0, 0.0), (2.20, 0.0), (2.14, 0.24), (0.0, 0.24)], n_seg=8, smooth_radial=False)
    base.add_lathe("halite_pink", [(0.0, 0.24), (1.76, 0.24), (1.68, 0.50), (0.0, 0.50)], n_seg=8, smooth_radial=False)
    base.add_lathe("abyss_crimson_lacquer", [(0.0, 0.50), (1.32, 0.50), (1.26, 0.72), (0.0, 0.72)], n_seg=8, smooth_radial=False)
    # 4 Crimson-lacquer & basalt outer corner columns at radius 1.72 m supporting top arch crown at y = 3.25..3.40 m
    for k in range(4):
        a = (k + 0.5) * TAU / 4.0
        px, pz = 1.62 * math.cos(a), 1.62 * math.sin(a)
        base.add_cylinder("abyss_crimson_lacquer", 0.13, 0.11, 2.55, n_seg=12, center=(px, 1.52, pz))
        base.add_torus("cast_bronze", 0.145, 0.022, n_maj=12, n_min=5, offset=(px, 2.75, pz))
        base.add_tube_between("cast_bronze", (px, 2.78, pz), (0.38 * math.cos(a), 3.32, 0.38 * math.sin(a)), 0.055, 0.042, n_seg=8)
    base.add_torus("cast_bronze", 0.40, 0.048, n_maj=18, n_min=6, offset=(0.0, 3.34, 0.0))
    # Central hyperbaric damped brass-and-basalt oil fire-bowl (y = 0.72..1.32 m, max r = 0.62 m)
    base.add_lathe("cast_bronze", [(0.34, 0.72), (0.28, 0.96), (0.62, 1.18), (0.56, 1.28), (0.48, 1.28), (0.44, 1.14), (0.0, 1.14)], n_seg=18)
    base.add_cylinder("ember_fire", 0.45, 0.45, 0.06, n_seg=16, center=(0.0, 1.18, 0.0))
    # 4 Tabist Tifinagh Star plaques around the octagonal step
    for k in range(4):
        a = k * TAU / 4.0
        base.add_quad_panel("tabist_frieze_tile", 0.68, 0.38, center=(1.30 * math.sin(a), 0.62, 1.30 * math.cos(a)), rot=rot_y(a))
    rig.add_visual("AbyssAltarPlinth", base)

    # Articulated Pulsing/Levitating Cyan Halite Crystal Crown at (0.0, 2.08, 0.0) — r <= 0.44 m, y in [1.62..2.65 m]
    crown = rig.new_mesh("HaliteCrystalCrown")
    crown.add_torus("tin_mirror", 0.30, 0.028, n_maj=16, n_min=6)
    crown.add_crystal_prism("halite_cyan_glow", (0.0, -0.32, 0.0), (0.0, 1.0, 0.0), 0.16, 0.86, n_sides=6)
    for k in range(6):
        a = k * TAU / 6.0
        crown.add_crystal_prism(
            "halite_cyan_glow",
            (0.18 * math.cos(a), -0.14, 0.18 * math.sin(a)),
            (0.42 * math.cos(a), 0.90, 0.42 * math.sin(a)),
            0.095, 0.54, n_sides=6,
        )
    rig.add_visual("Node_HaliteCrystalCrown", crown, translation=(0.0, 2.08, 0.0))

    # Articulated Inner Counter-Rotating Tin-Mirror Prayer-Vane Ring at (0.0, 2.06, 0.0) — radius = 0.78 m (>= 24 cm clear of crown!)
    ivanes = rig.new_mesh("InnerMirrorVanes")
    ivanes.add_torus("cast_bronze", 0.78, 0.022, n_maj=22, n_min=6)
    for k in range(8):
        a = k * TAU / 8.0
        vx, vz = 0.78 * math.sin(a), 0.78 * math.cos(a)
        ivanes.add_box("tin_mirror", (0.18, 0.42, 0.020), center=(vx, 0.0, vz), rot=rot_y(a + 0.35))
        ivanes.add_torus("brass_bright", 0.065, 0.012, n_maj=10, n_min=5, axis="z", offset=(vx, 0.25, vz), rot=rot_y(a))
    rig.add_visual("Node_InnerMirrorVanes", ivanes, translation=(0.0, 2.06, 0.0))

    # Articulated Outer Rotating Tin-Mirror Prayer-Vane Ring at (0.0, 1.88, 0.0) — radius = 1.18 m (>= 30 cm clear of inner & >= 36 cm inside columns!)
    ovanes = rig.new_mesh("OuterMirrorVanes")
    ovanes.add_torus("abyss_crimson_lacquer", 1.18, 0.026, n_maj=26, n_min=6)
    for k in range(10):
        a = k * TAU / 10.0
        vx, vz = 1.18 * math.sin(a), 1.18 * math.cos(a)
        ovanes.add_box("tin_mirror", (0.22, 0.48, 0.022), center=(vx, 0.0, vz), rot=rot_y(a - 0.35))
    rig.add_visual("Node_OuterMirrorVanes", ovanes, translation=(0.0, 1.88, 0.0))

    rig.add_collider_box("AbyssSaltAltarCol-convcolonly", (3.90, 3.10, 3.90), y0=0.0)
    rig.add_empty("Socket_BlueFlame", translation=(0.0, 2.15, 0.0))
    rig.add_empty("Socket_EmberGlow", translation=(0.0, 1.32, 0.0))
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 2.35))
    rig.add_empty("Anchor_Player", translation=(1.45, 0.0, 2.10))

    def _altar_pose(turns_in: int, turns_out: int, bob_y: float):
        def _fn(u: float) -> PoseDict:
            dy = bob_y * math.sin(TAU * 2.0 * u)
            return {
                "Node_HaliteCrystalCrown": ((0.0, dy, 0.0), _quat_axis_angle((0.0, 1.0, 0.0), TAU * u)),
                "Node_InnerMirrorVanes": (None, _quat_axis_angle((0.0, 1.0, 0.0), TAU * turns_in * u)),
                "Node_OuterMirrorVanes": (None, _quat_axis_angle((0.0, 1.0, 0.0), -TAU * turns_out * u)),
            }
        return _fn

    _add_tri_clips(rig, _altar_pose(1, 1, 0.04), _altar_pose(2, 1, 0.10), _altar_pose(3, 2, 0.16), durs=(4.8, 3.0, 2.2))
    results.append(rig.export_glb(OUT_TABISTI / "abyss_salt_crystal_altar_rig.glb", (4.40, 4.40, 3.40), req_clips))

    # --------------------------------------------------------------------------
    # 4. tabisti_zsolnay_windtower_shadirvan_rig (3.40 x 3.40 x 4.50 m, 0 salvage!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("tabisti_zsolnay_windtower_shadirvan_rig", mats)
    base = rig.new_mesh("TabistiShadirvanBase")
    # Octagonal trencadis & Zsolnay cooling fountain basin (3.40 x 3.40 m)
    base.add_lathe("tabisti_trencadis", [(0.0, 0.0), (1.70, 0.0), (1.64, 0.20), (0.0, 0.20)], n_seg=8, smooth_radial=False)
    base.add_lathe("zsolnay_teal", [
        (0.0, 0.20), (1.38, 0.20), (1.44, 0.72), (1.28, 0.78), (1.20, 0.34), (0.0, 0.34),
    ], n_seg=8, smooth_radial=False)
    base.add_cylinder("clear_fountain_water", 1.24, 1.24, 0.05, n_seg=16, center=(0.0, 0.68, 0.0))
    # 4 Bronze Yaz water-spouts around basin rim + 4 damped warm Geomancer electric uplight sconces!
    for k in range(4):
        a = k * TAU / 4.0
        sx, sz = 1.38 * math.sin(a), 1.38 * math.cos(a)
        base.add_cylinder("cast_bronze", 0.048, 0.032, 0.22, n_seg=10, axis="z", center=(sx, 0.54, sz), rot=rot_y(a))
        lx, lz = 1.16 * math.sin(a + math.pi * 0.25), 1.16 * math.cos(a + math.pi * 0.25)
        base.add_cylinder("brass_bright", 0.065, 0.085, 0.14, n_seg=10, center=(lx, 0.82, lz))
        base.add_sphere("warm_electric_bulb", 0.062, center=(lx, 0.92, lz))
    # 4 Carved Moorish cedar & Zsolnay columns at (+-0.96, y, +-0.96) supporting badgir wind-tower shaft (y = 2.35..3.95 m)
    for sx_c in (-0.96, +0.96):
        for sz_c in (-0.96, +0.96):
            base.add_cylinder("zsolnay_eosin", 0.15, 0.13, 0.26, n_seg=12, center=(sx_c, 0.33, sz_c))
            base.add_cylinder("teak_carved", 0.11, 0.10, 1.88, n_seg=12, center=(sx_c, 1.40, sz_c))
            # Windtower corner piers from y=2.34..3.68
            base.add_box("juss_whitewash", (0.28, 1.34, 0.28), center=(sx_c * 0.88, 3.01, sz_c * 0.88))
    base.add_box("tabisti_trencadis", (2.08, 0.22, 2.08), center=(0.0, 2.34, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        base.add_quad_panel("tabist_frieze_tile", 1.36, 0.26, center=(0.0, 3.56, 0.98) if k == 0 else (0.98 * math.sin(a), 3.56, 0.98 * math.cos(a)), rot=rot_y(a))
    # Sculpted Zsolnay teal & eosin dome cupola rising from y = 3.68..4.02 m
    base.add_lathe("zsolnay_teal", [
        (1.06, 3.68), (0.92, 3.84), (0.58, 3.96), (0.18, 4.02), (0.0, 4.02),
    ], n_seg=16)
    # Stationary central fountain column (y = 0.34..1.14 m)
    base.add_lathe("zsolnay_eosin", [(0.26, 0.34), (0.16, 0.94), (0.22, 1.14), (0.0, 1.14)], n_seg=16)
    rig.add_visual("TabistiShadirvanTower", base)

    # Articulated Fluted Zsolnay Water-Cascade Bell at (0.0, 1.44, 0.0) — >= 16 cm above central column!
    cbell = rig.new_mesh("CascadeBell")
    cbell.add_lathe("zsolnay_eosin", [(0.06, -0.12), (0.42, 0.02), (0.36, 0.18), (0.12, 0.26), (0.0, 0.28)], n_seg=16)
    cbell.add_torus("brass_bright", 0.42, 0.018, n_maj=16, n_min=5, offset=(0.0, 0.02, 0.0))
    rig.add_visual("Node_CascadeBell", cbell, translation=(0.0, 1.44, 0.0))

    # Articulated Balanced Wind-Louvers in +Z (+0.84) and -Z (-0.84) openings at y = 2.98 m (>= 16 cm clear of corner piers!)
    for nm_l, lz_p in (("Node_WindLouverSouth", +0.84), ("Node_WindLouverNorth", -0.84)):
        lv = rig.new_mesh(nm_l)
        lv.add_box("teak_carved", (1.16, 0.38, 0.045), center=(0.0, 0.0, 0.0))
        lv.add_cylinder("brass_bright", 0.024, 0.024, 1.24, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))
        rig.add_visual(nm_l, lv, translation=(0.0, 2.98, lz_p))

    # Articulated Gilded-Bronze Yaz Weather-Cock Finial at (0.0, 4.28, 0.0) reaching apex y = 4.50 m (>= 14 cm above dome)!
    yaz = rig.new_mesh("BronzeYazCock")
    yaz.add_cylinder("brass_bright", 0.028, 0.022, 0.20, n_seg=10, center=(0.0, 0.02, 0.0))
    yaz.add_sphere("zsolnay_eosin", 0.095, center=(0.0, 0.08, 0.0), scale_xyz=(0.75, 0.95, 1.45))
    yaz.add_box("brass_bright", (0.026, 0.18, 0.26), center=(0.0, 0.14, -0.16), rot=rot_x(0.32))
    yaz.add_lathe("brass_bright", [(0.0, 0.12), (0.045, 0.14), (0.0, 0.22)], n_seg=10, offset=(0.0, 0.0, +0.12))
    rig.add_visual("Node_BronzeYazCock", yaz, translation=(0.0, 4.28, 0.0))

    rig.add_collider_box("TabistiShadirvanCol-convcolonly", (3.20, 4.10, 3.20), y0=0.0)
    rig.add_empty("Socket_EmberGlow", translation=(0.0, 1.05, 0.0))
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 1.95))
    rig.add_empty("Anchor_Player", translation=(1.35, 0.0, 1.65))

    def _shadirvan_pose(louver_ang: float, yaz_ang: float, turns: int):
        def _fn(u: float) -> PoseDict:
            la = louver_ang * math.sin(TAU * u)
            ya = yaz_ang * math.sin(TAU * u)
            return {
                "Node_CascadeBell": (None, _quat_axis_angle((0.0, 1.0, 0.0), TAU * turns * u)),
                "Node_WindLouverSouth": (None, _quat_axis_angle((1.0, 0.0, 0.0), la)),
                "Node_WindLouverNorth": (None, _quat_axis_angle((1.0, 0.0, 0.0), -la)),
                "Node_BronzeYazCock": (None, _quat_axis_angle((0.0, 1.0, 0.0), ya)),
            }
        return _fn

    _add_tri_clips(rig, _shadirvan_pose(0.14, 0.22, 1), _shadirvan_pose(0.38, 0.85, 2), _shadirvan_pose(0.54, 1.85, 3))
    results.append(rig.export_glb(OUT_TABISTI / "tabisti_zsolnay_windtower_shadirvan_rig.glb", (3.40, 3.40, 4.50), req_clips))

    # --------------------------------------------------------------------------
    # 5. coyote_gate_protome_toll_scale_rig (3.80 x 2.40 x 3.20 m, >2.0 m clear, 0 feathers!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("coyote_gate_protome_toll_scale_rig", mats)
    base = rig.new_mesh("CoyoteGateTollBase")
    # Flanking Hattusa-style cyclopean basalt piers leaving a wide 2.16 m x 2.45 m ear-safe clear gateway!
    for sx_p in (-1.42, +1.42):
        base.add_box("basalt_dressed", (0.96, 2.58, 1.80), center=(sx_p, 1.29, -0.18))
        base.add_box("zabur_mudbrick", (0.86, 0.42, 1.66), center=(sx_p, 2.78, -0.18))
        # Sculpted Hattusa-style snarling Coyote Protome projecting from +Z pier face at y = 1.92 m!
        base.add_sphere("cast_bronze", 0.24, center=(sx_p, 1.92, +0.76), scale_xyz=(0.88, 0.92, 1.28))
        base.add_tube_between("cast_bronze", (sx_p, 1.88, +0.92), (sx_p, 1.82, +1.18), 0.12, 0.075, n_seg=10)
        for se in (-0.11, +0.11):
            base.add_tube_between("cast_bronze", (sx_p + se, 2.08, +0.74), (sx_p + se * 1.35, 2.38, +0.78), 0.055, 0.015, n_seg=8)
            base.add_sphere("turquoise_inlay", 0.032, center=(sx_p + se * 0.95, 1.98, +0.96))
    # Heavy corbelled basalt lintel spanning top from y = 2.68..3.20 m (clear passage underneath = 2.68 m > 2.0 m!)
    base.add_box("basalt_dressed", (3.80, 0.52, 1.62), center=(0.0, 2.94, -0.18))
    base.add_quad_panel("coyote_contour_slab", 2.30, 0.38, center=(0.0, 2.94, +0.64))
    # Drop-bar pivot stanchions placed well forward at z = +1.34 (>= 16 cm in front of protome snouts!)
    base.add_box("basalt_dressed", (0.34, 0.94, 0.30), center=(-1.52, 0.47, +1.34))
    base.add_box("basalt_dressed", (0.28, 0.94, 0.28), center=(+1.52, 0.47, +1.34))
    rig.add_visual("CoyoteProtomeArch", base)

    # Articulated Cast-Bronze Customs Balance Beam suspended at (0.0, 2.36, -0.18) (>= 16 cm below lintel & >= 38 cm inside piers!)
    cbeam = rig.new_mesh("CustomsBalanceBeam")
    cbeam.add_cylinder("cast_bronze", 0.034, 0.028, 1.16, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    cbeam.add_tube_between("cast_bronze", (0.0, 0.0, 0.0), (0.0, +0.16, 0.0), 0.024, n_seg=8)
    cbeam.add_torus("turquoise_inlay", 0.080, 0.016, n_maj=12, n_min=5, axis="z")
    nb_cbeam = rig.add_visual("Node_CustomsBalanceBeam", cbeam, translation=(0.0, 2.36, -0.18))

    for p_nm, px_off, is_wt in (("Node_TollPanLeft", -0.52, False), ("Node_TollPanRight", +0.52, True)):
        pm = rig.new_mesh(p_nm)
        for k_c in range(3):
            a = k_c * TAU / 3.0
            pm.add_tube_between("palm_cordage", (0.0, 0.0, 0.0), (0.19 * math.cos(a), -0.54, 0.19 * math.sin(a)), 0.010, n_seg=6)
        pm.add_lathe("cast_bronze", [(0.0, -0.60), (0.22, -0.58), (0.24, -0.52), (0.0, -0.52)], n_seg=14)
        if is_wt:
            pm.add_cylinder("basalt_columnar", 0.10, 0.085, 0.13, n_seg=8, center=(0.0, -0.45, 0.0))
        else:
            pm.add_sphere("emerald_schist", 0.11, center=(0.0, -0.46, 0.0), scale_xyz=(1.0, 0.65, 1.0))
        rig.add_visual(p_nm, pm, parent=nb_cbeam, translation=(px_off, 0.0, 0.0))

    # Articulated Customs Drop Bar at (-1.52, 1.24, +1.34), resting horizontally >= 16 cm above stanchions!
    dbar = rig.new_mesh("CustomsDropBar")
    dbar.add_box("teak_carved", (2.92, 0.09, 0.08), center=(+1.26, +0.06, 0.0))
    dbar.add_box("basalt_dressed", (0.34, 0.22, 0.20), center=(-0.22, +0.06, 0.0))
    for stripe_x in (0.45, 1.15, 1.85, 2.45):
        dbar.add_box("coyote_kilim", (0.18, 0.10, 0.09), center=(stripe_x, +0.06, 0.0))
    rig.add_visual("Node_CustomsDropBar", dbar, translation=(-1.52, 1.24, +1.34))

    rig.add_collider_box("CoyoteGateTollCol-convcolonly", (3.70, 3.10, 2.20), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(-0.95, 0.0, 1.55))
    rig.add_empty("Anchor_Player", translation=(+0.65, 0.0, 1.65))

    def _coy_gate_pose(scale_ang: float, bar_lift: float):
        def _fn(u: float) -> PoseDict:
            sa = scale_ang * math.sin(TAU * u)
            bl = bar_lift * (0.5 - 0.5 * math.cos(TAU * u))
            return {
                "Node_CustomsBalanceBeam": (None, _quat_axis_angle((0.0, 0.0, 1.0), sa)),
                "Node_TollPanLeft": (None, _quat_axis_angle((0.0, 0.0, 1.0), -sa)),
                "Node_TollPanRight": (None, _quat_axis_angle((0.0, 0.0, 1.0), -sa)),
                "Node_CustomsDropBar": (None, _quat_axis_angle((0.0, 0.0, 1.0), bl)),
            }
        return _fn

    _add_tri_clips(rig, _coy_gate_pose(0.06, 0.04), _coy_gate_pose(0.16, 0.42), _coy_gate_pose(0.24, 0.72))
    results.append(rig.export_glb(OUT_COYOTE / "coyote_gate_protome_toll_scale_rig.glb", (3.80, 2.40, 3.20), req_clips))

    # --------------------------------------------------------------------------
    # 6. coyote_peak_emerald_sluice_rig (3.40 x 1.80 x 1.90 m, 0 feathers!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("coyote_peak_emerald_sluice_rig", mats)
    base = rig.new_mesh("EmeraldSluiceBase")
    # Schist & timber washing floor skids (3.40 x 1.80 m)
    for sz_s in (-0.76, +0.76):
        base.add_box("tamarisk_timber", (3.36, 0.16, 0.18), center=(0.0, 0.08, sz_s))
    for sx_s in (-1.42, 0.0, +1.42):
        base.add_box("tamarisk_timber", (0.18, 0.14, 1.68), center=(sx_s, 0.07, 0.0))
    # Left (-X = -1.25): Dressed emerald-schist header water tank & copper feed flume rising to y = 1.90 m
    base.add_box("emerald_schist", (0.82, 1.48, 1.18), center=(-1.25, 0.90, 0.0))
    base.add_box("coyote_frieze", (0.86, 0.18, 1.22), center=(-1.25, 1.72, 0.0))
    base.add_cylinder("clear_fountain_water", 0.34, 0.34, 0.04, n_seg=12, center=(-1.25, 1.68, 0.0))
    base.add_box("copper_repousse", (0.56, 0.10, 0.34), center=(-0.74, 1.48, 0.0), rot=rot_z(-0.16))
    # Tailings settling basin at +X (+1.38, y, 0.0)
    base.add_lathe("basalt_dressed", [(0.0, 0.14), (0.36, 0.14), (0.40, 0.52), (0.34, 0.52), (0.30, 0.22), (0.0, 0.22)], n_seg=14, offset=(+1.38, 0.0, 0.0))
    base.add_cylinder("clear_fountain_water", 0.32, 0.32, 0.03, n_seg=12, center=(+1.38, 0.44, 0.0))
    # Dipper wheel bearing post at (-1.25, y, -0.76)
    base.add_box("teak_carved", (0.16, 1.76, 0.16), center=(-1.25, 1.02, -0.76))
    rig.add_visual("EmeraldSluiceTrestle", base)

    # Articulated Kam-Hau Rocking Gem-Washing Cradle at (+0.18, 0.98, 0.0) — >= 14 cm clear of floor skids, header & tailings!
    cradle = rig.new_mesh("EmeraldRiffleCradle")
    for sx_r in (-0.54, +0.54):
        cradle.add_torus("teak_carved", 0.44, 0.042, n_maj=14, n_min=6, axis="x", arc0=math.pi * 1.20, arc1=math.pi * 1.80, offset=(sx_r, -0.18, 0.0))
    cradle.add_box("teak_carved", (1.56, 0.10, 0.72), center=(0.0, -0.08, 0.0), rot=rot_z(-0.10))
    for sz_w in (-0.34, +0.34):
        cradle.add_box("teak_carved", (1.56, 0.26, 0.06), center=(0.0, +0.06, sz_w), rot=rot_z(-0.10))
    for rf in range(-2, 3):
        rx_f = rf * 0.26
        cradle.add_box("cast_bronze", (0.04, 0.08, 0.62), center=(rx_f, 0.0 - rx_f * 0.10, 0.0), rot=rot_z(-0.10))
    for ex_c, ez_c in ((-0.34, -0.12), (-0.08, +0.14), (+0.20, -0.08), (+0.42, +0.10)):
        cradle.add_crystal_prism("emerald_crystal", (ex_c, -0.02 - ex_c * 0.10, ez_c), (0.15, 0.98, 0.10), 0.055, 0.14, n_sides=6)
    # Upright rocker handle attached directly to cradle so they rock together cleanly!
    cradle.add_tube_between("teak_carved", (-0.44, +0.14, +0.34), (-0.44, +0.76, +0.46), 0.032, n_seg=8)
    cradle.add_cylinder("cast_bronze", 0.034, 0.034, 0.26, n_seg=8, axis="x", center=(-0.44, +0.76, +0.46))
    rig.add_visual("Node_EmeraldRiffleCradle", cradle, translation=(+0.18, 0.98, 0.0))

    # Articulated Water-Feed Dipper Wheel at (-1.25, 1.38, -0.92) — 16 cm outside the -0.76 bearing post!
    fwheel = rig.new_mesh("FeedDipperWheel")
    fwheel.add_torus("cast_bronze", 0.44, 0.028, n_maj=18, n_min=6, axis="z")
    for k in range(6):
        a = k * TAU / 6.0
        fwheel.add_tube_between("teak_carved", (0.0, 0.0, 0.0), (0.43 * math.cos(a), 0.43 * math.sin(a), 0.0), 0.020, n_seg=6)
        fwheel.add_cylinder("copper_repousse", 0.055, 0.045, 0.12, n_seg=8, axis="z", center=(0.44 * math.cos(a), 0.44 * math.sin(a), -0.06))
    rig.add_visual("Node_FeedDipperWheel", fwheel, translation=(-1.25, 1.38, -0.94))

    rig.add_collider_box("EmeraldSluiceCol-convcolonly", (3.30, 1.85, 1.70), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(-0.30, 0.0, 1.18))
    rig.add_empty("Anchor_Player", translation=(+0.45, 0.0, 1.22))

    def _sluice_pose(rock_ang: float, turns: int):
        def _fn(u: float) -> PoseDict:
            ra = rock_ang * math.sin(TAU * 2.0 * u)
            return {
                "Node_EmeraldRiffleCradle": (None, _quat_axis_angle((1.0, 0.0, 0.0), ra)),
                "Node_FeedDipperWheel": (None, _quat_axis_angle((0.0, 0.0, 1.0), TAU * turns * u)),
            }
        return _fn

    _add_tri_clips(rig, _sluice_pose(0.05, 1), _sluice_pose(0.16, 2), _sluice_pose(0.24, 3))
    results.append(rig.export_glb(OUT_COYOTE / "coyote_peak_emerald_sluice_rig.glb", (3.40, 1.80, 1.90), req_clips))

    # --------------------------------------------------------------------------
    # 7. coyote_hum_contour_resonator_rig (2.60 x 2.20 x 2.80 m, STRICT 0 GOLDEN FEATHERS!)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("coyote_hum_contour_resonator_rig", mats)
    base = rig.new_mesh("CoyoteResonatorBase")
    # Stepped basalt & Coyote kilim acoustic dais (2.60 x 2.20 m)
    base.add_box("basalt_dressed", (2.60, 0.20, 2.20), center=(0.0, 0.10, 0.0))
    base.add_box("coyote_kilim", (2.10, 0.08, 1.68), center=(0.0, 0.24, 0.0))
    # Twin carved cedar acoustic gallows at x = +-0.96, z = -0.18 supporting 6 graduated cyContour basalt lithophone slabs!
    for sx_g in (-0.96, +0.96):
        base.add_box("teak_carved", (0.20, 2.22, 0.24), center=(sx_g, 1.35, -0.18))
        base.add_sphere("turquoise_inlay", 0.075, center=(sx_g, 2.52, -0.18))
    base.add_box("teak_carved", (2.22, 0.16, 0.22), center=(0.0, 2.38, -0.18))
    # 6 Graduated carved basalt `cyContour` lithophone slabs suspended at z = -0.18 (x = -0.68..+0.68, y = 0.88..2.12)
    for si in range(6):
        sx_l = -0.65 + si * 0.26
        sh_l = 1.18 - si * 0.10
        base.add_tube_between("palm_cordage", (sx_l, 2.30, -0.18), (sx_l, 2.12, -0.18), 0.012, n_seg=6)
        base.add_box("coyote_contour_slab", (0.18, sh_l, 0.075), center=(sx_l, 2.12 - 0.5 * sh_l, -0.18))
    # Sacred Runner-Priest Ostrich-Plume Post on -X (-1.12, y, +0.68) crowned ONLY with white & black ostrich plumes (0 golden feathers!)
    base.add_cylinder("teak_carved", 0.075, 0.058, 2.32, n_seg=10, center=(-1.12, 1.36, +0.68))
    base.add_torus("turquoise_inlay", 0.095, 0.022, n_maj=12, n_min=5, offset=(-1.12, 2.46, +0.68))
    for pi in range(6):
        pa = pi * TAU / 6.0
        pmat = "ostrich_plume_white" if pi % 2 == 0 else "ostrich_plume_black"
        base.add_box(pmat, (0.11, 0.34, 0.022), center=(-1.12 + 0.10 * math.sin(pa), 2.64, +0.68 + 0.10 * math.cos(pa)), rot=rot_y(pa) @ rot_x(0.28))
    # Striker stand rail out front at z = +0.58 (76 cm in front of slabs at z = -0.18, rail at y=1.06 >= 18 cm below strikers!)
    for sx_r in (-0.58, +0.58):
        base.add_box("basalt_columnar", (0.18, 0.84, 0.18), center=(sx_r, 0.62, +0.58))
    base.add_cylinder("cast_bronze", 0.030, 0.030, 1.32, n_seg=10, axis="x", center=(0.0, 1.04, +0.58))
    # Support post for wind spinner (placed before rig.add_visual!)
    base.add_cylinder("teak_carved", 0.068, 0.055, 2.02, n_seg=10, center=(+1.08, 1.21, +0.68))
    rig.add_visual("CoyoteResonatorFrame", base)

    # Articulated Ostrich-Plume Acoustic Wind Spinner at (+1.08, 2.48, +0.68) — white/black ostrich vanes ONLY!
    wspin = rig.new_mesh("OstrichWindSpinner")
    wspin.add_cylinder("cast_bronze", 0.045, 0.045, 0.20, n_seg=10, center=(0.0, 0.0, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        pmat = "ostrich_plume_white" if k % 2 == 0 else "ostrich_plume_black"
        wspin.add_tube_between("teak_carved", (0.0, 0.04, 0.0), (0.28 * math.sin(a), 0.04, 0.28 * math.cos(a)), 0.016, n_seg=6)
        wspin.add_box(pmat, (0.12, 0.24, 0.020), center=(0.30 * math.sin(a), 0.04, 0.30 * math.cos(a)), rot=rot_y(a + 0.45))
    rig.add_visual("Node_OstrichWindSpinner", wspin, translation=(+1.08, 2.48, +0.68))

    # Twin Articulated Bronze-Headed Lithophone Striker Arms at (-0.28 / +0.28, 1.30, +0.58), swinging forward/back cleanly (>= 14 cm clear of slabs & rail!)
    for s_nm, sx_m in (("Node_LithoStrikerLow", -0.28), ("Node_LithoStrikerHigh", +0.28)):
        stm = rig.new_mesh(s_nm)
        stm.add_tube_between("teak_carved", (0.0, 0.0, 0.0), (0.0, +0.34, -0.44), 0.022, n_seg=8)
        stm.add_sphere("cast_bronze", 0.058, center=(0.0, +0.35, -0.46))
        rig.add_visual(s_nm, stm, translation=(sx_m, 1.30, +0.58))

    rig.add_collider_box("CoyoteResonatorCol-convcolonly", (2.48, 2.65, 2.05), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(0.0, 0.0, 1.38))
    rig.add_empty("Anchor_Player", translation=(+0.78, 0.0, 1.42))

    def _litho_pose(str_amp: float, turns: int):
        def _fn(u: float) -> PoseDict:
            s1 = -str_amp * (0.5 - 0.5 * math.cos(TAU * 2.0 * u))
            s2 = -str_amp * (0.5 - 0.5 * math.cos(TAU * 2.0 * (u + 0.25)))
            return {
                "Node_OstrichWindSpinner": (None, _quat_axis_angle((0.0, 1.0, 0.0), TAU * turns * u)),
                "Node_LithoStrikerLow": (None, _quat_axis_angle((1.0, 0.0, 0.0), s1)),
                "Node_LithoStrikerHigh": (None, _quat_axis_angle((1.0, 0.0, 0.0), s2)),
            }
        return _fn

    _add_tri_clips(rig, _litho_pose(0.06, 1), _litho_pose(0.18, 2), _litho_pose(0.25, 3))
    results.append(rig.export_glb(OUT_COYOTE / "coyote_hum_contour_resonator_rig.glb", (2.60, 2.20, 2.80), req_clips))

    # --------------------------------------------------------------------------
    # 8. catch_bitta_alkali_ash_leach_mill (3.80 x 2.80 x 2.70 m)
    # --------------------------------------------------------------------------
    rig = AnimatedRigScene("catch_bitta_alkali_ash_leach_mill", mats)
    base = rig.new_mesh("BittaAshMillBase")
    # Oasis zabur & alkali-travertine plinth (3.80 x 2.80 m)
    base.add_box("zabur_mudbrick", (3.80, 0.20, 2.80), center=(0.0, 0.10, 0.0))
    # Left (-X = -0.58): Circular edge-runner ash-crushing stone pan (outer r = 1.18 m, bed top = 0.58 m) + overhead gantry to y = 2.70 m
    base.add_lathe("zabur_mudbrick", [
        (0.0, 0.20), (1.18, 0.20), (1.18, 0.78), (1.02, 0.78), (0.98, 0.56), (0.0, 0.56),
    ], n_seg=24, offset=(-0.58, 0.0, 0.0))
    base.add_cylinder("soda_ash_crust", 0.97, 0.97, 0.04, n_seg=22, center=(-0.58, 0.58, 0.0))
    for sz_p in (-1.22, +1.22):
        base.add_box("tamarisk_timber", (0.20, 2.38, 0.20), center=(-0.58, 1.39, sz_p))
    base.add_box("tamarisk_timber", (0.28, 0.20, 2.68), center=(-0.58, 2.60, 0.0))
    # Right (+X = +1.18): Coopered wooden lye standpipe barrel + qadad settling vat + pump fulcrum post!
    base.add_lathe("tamarisk_timber", [(0.0, 0.20), (0.30, 0.20), (0.32, 1.36), (0.26, 1.36), (0.24, 0.30), (0.0, 0.30)], n_seg=16, offset=(+1.18, 0.0, -0.22))
    for hy in (0.48, 0.88, 1.22):
        base.add_torus("cast_bronze", 0.322, 0.016, n_maj=16, n_min=5, offset=(+1.18, hy, -0.22))
    base.add_tube_between("copper_repousse", (+1.18, 1.12, +0.08), (+1.18, 1.04, +0.48), 0.042, n_seg=8)
    base.add_box("juss_whitewash", (0.96, 0.62, 0.84), center=(+1.18, 0.51, +0.78))
    base.add_box("lye_liquor", (0.76, 0.04, 0.64), center=(+1.18, 0.78, +0.78))
    base.add_box("teak_carved", (0.18, 1.62, 0.18), center=(+1.18, 1.01, -0.82))
    base.add_quad_panel("dasri_plaque", 0.58, 0.38, center=(+1.18, 0.52, +1.21))
    rig.add_visual("BittaAshMillFrame", base)

    # Articulated Edge-Runner King-Post & Sweep Yoke at (-0.58, 1.16, 0.0) — wheel sits at r=0.56 m, 42 cm clear inside curb r=1.02 m!
    yoke = rig.new_mesh("EdgeRunnerYoke")
    yoke.add_cylinder("teak_carved", 0.085, 0.075, 1.22, n_seg=12, center=(0.0, +0.20, 0.0))
    yoke.add_cylinder("tamarisk_timber", 0.048, 0.042, 1.56, n_seg=10, axis="x", center=(+0.22, -0.02, 0.0))
    nb_yoke = rig.add_visual("Node_EdgeRunnerYoke", yoke, translation=(-0.58, 1.16, 0.0))

    # Child Rolling Dressed-Basalt Millstone Wheel at (+0.52, -0.12, 0.0) of yoke (bottom y = 1.04 - 0.36 = 0.68 m >= 8 cm above ash bed!)
    mstone = rig.new_mesh("AshMillstoneWheel")
    mstone.add_cylinder("basalt_dressed", 0.36, 0.36, 0.22, n_seg=20, axis="x", center=(0.0, 0.0, 0.0))
    mstone.add_torus("soda_ash_crust", 0.362, 0.018, n_maj=20, n_min=5, axis="x")
    mstone.add_cylinder("cast_bronze", 0.095, 0.095, 0.26, n_seg=12, axis="x")
    rig.add_visual("Node_AshMillstoneWheel", mstone, parent=nb_yoke, translation=(+0.52, -0.12, 0.0))

    # Articulated Reciprocating Wooden Lye Pump Lever at (+1.18, 1.88, -0.82) & Vertical Plunger Rod at (+1.18, 1.62, -0.22)
    plev = rig.new_mesh("LyePumpLever")
    plev.add_box("teak_carved", (0.10, 0.11, 1.48), center=(0.0, +0.08, +0.42))
    plev.add_cylinder("cast_bronze", 0.032, 0.032, 0.32, n_seg=8, axis="x", center=(0.0, +0.08, +1.12))
    rig.add_visual("Node_LyePumpLever", plev, translation=(+1.18, 1.88, -0.82))

    prod = rig.new_mesh("LyePlungerRod")
    prod.add_cylinder("teak_carved", 0.036, 0.036, 0.62, n_seg=10, center=(0.0, -0.15, 0.0))
    prod.add_cylinder("cast_bronze", 0.14, 0.14, 0.08, n_seg=12, center=(0.0, -0.44, 0.0))
    rig.add_visual("Node_LyePlungerRod", prod, translation=(+1.18, 1.58, -0.22))

    rig.add_collider_box("BittaAshMillCol-convcolonly", (3.65, 2.55, 2.65), y0=0.0)
    rig.add_empty("Anchor_Operator_0", translation=(+1.18, 0.0, 1.55))
    rig.add_empty("Anchor_Player", translation=(-0.58, 0.0, 1.65))

    def _bitta_pose(turns: int, pump_ang: float):
        def _fn(u: float) -> PoseDict:
            ph = TAU * turns * u
            pa = pump_ang * math.sin(TAU * 2.0 * u)
            # Lever pivots around X at z=-0.82; plunger at z=-0.22 (dz=+0.60) moves dy = -0.60*sin(pa)
            dy_p = -0.60 * math.sin(pa)
            return {
                "Node_EdgeRunnerYoke": (None, _quat_axis_angle((0.0, 1.0, 0.0), ph)),
                "Node_AshMillstoneWheel": (None, _quat_axis_angle((1.0, 0.0, 0.0), -2.2 * ph)),
                "Node_LyePumpLever": (None, _quat_axis_angle((1.0, 0.0, 0.0), pa)),
                "Node_LyePlungerRod": ((0.0, dy_p, 0.0), None),
            }
        return _fn

    _add_tri_clips(rig, _bitta_pose(1, 0.06), _bitta_pose(1, 0.18), _bitta_pose(2, 0.25), durs=(4.8, 3.0, 2.2))
    results.append(rig.export_glb(OUT_CATCH / "catch_bitta_alkali_ash_leach_mill.glb", (3.80, 2.80, 2.70), req_clips))

    # Strict Coyote Golden-Feather Taboo Check on all Coyote stations!
    for r in results:
        if "/coyote/" in r["path"]:
            for mnm in r["mats"]:
                assert "gold" not in mnm.lower() and "phoenix" not in mnm.lower(), f"Taboo golden material {mnm} in {r['path']}!"

    return results


def main() -> None:
    print("=== Building Wave W3: 8 Cluster 2 Animated Hero Stations (100% 3-Map PBR + >= 5.0 cm Dynamic Clearance) ===")
    mats = build_cluster2_mat_specs()
    res = build_all_cluster2_stations(mats)
    print("\n# | Exported Hero Station .glb                                      | Tris | Envelope W x D x H (m) | min_y    | MinClr (cm) | Size")
    print("-" * 124)
    for i, r in enumerate(res, 1):
        w, d, h = r["wdh"]
        print(
            f"{i} | {r['path']:63s} | {r['tris']:4d} | {w:4.2f} x {d:4.2f} x {h:4.2f} m   | "
            f"{r['min_y']:+8.5f} | {r['min_clr_cm']:8.2f} cm | {r['kb']:6.1f} KB"
        )
    print("-" * 124)
    print(f"[SUCCESS] All {len(res)}/8 Cluster 2 Hero Stations built, verified 100% PBR, min_y=0.000, and >= 5.0 cm dynamic clearance!")


if __name__ == "__main__":
    main()
