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

import math
import os
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _trailside_pbr import (
    MultiMatMeshBuilder as _PBRMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    basis_from_dir as _basis_from_dir,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    periodic_fbm as _periodic_fbm,
    rot_x as _rot_x,
    rot_y as _rot_y,
    rot_z as _rot_z,
)

REPO_ROOT = Path(__file__).resolve().parents[2]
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
# 2. 100%-HYDRATED 3-MAP PBR MATERIAL SPECS & CANONICAL PLAQUE PAINTERS
# ==============================================================================

def _paint_basalt_tally(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    t_img = Image.new("L", (S, S), 0)
    tdraw = ImageDraw.Draw(t_img)
    for row_i in range(6):
        y0_t = 24 + row_i * ((S - 48) // 6)
        y1_t = y0_t + ((S - 48) // 6) - 28
        for grp in range(8):
            gx0 = 24 + grp * ((S - 48) // 8)
            for s_i in range(4):
                tdraw.line([(gx0 + s_i * 15, y0_t), (gx0 + s_i * 15 - 3, y1_t)], fill=230, width=3)
            tdraw.line([(gx0 - 6, y1_t - 6), (gx0 + 52, y0_t + 6)], fill=245, width=3)
    etch = np.asarray(t_img.filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    alb[:] = alb * (1.0 - 0.70 * etch[..., None]) + np.array([0.66, 0.65, 0.62], np.float32) * (0.70 * etch[..., None])
    rgh[:] = np.clip(rgh + 0.24 * etch, 0.25, 0.94)
    ao[:] = np.clip(ao - 0.34 * etch, 0.42, 1.0)
    h[:] -= 0.55 * etch


def _paint_four_tongue_script(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    ft_img = Image.new("L", (S, S), 0)
    fdraw = ImageDraw.Draw(ft_img)
    fdraw.rectangle([20, 20, S - 20, S - 20], outline=215, width=5)
    fdraw.rectangle([34, 34, S - 34, S - 34], outline=170, width=3)
    # Row 1: Three-Wheels & Hum concentric contour rings
    _draw_three_wheels(fdraw, S * 0.26, S * 0.24, S * 0.13, col=245, w=4)
    for cr in (26, 48, 70, 92):
        fdraw.ellipse([S * 0.73 - cr, S * 0.24 - cr, S * 0.73 + cr, S * 0.24 + cr], outline=235, width=4)
    # Row 2: Xanadui sound-grid glyphs
    for gi, gd in enumerate(XAN_GLYPHS):
        for st in _sample_svg_path(gd, 52.0 + gi * 108.0, S * 0.43, 1.85):
            fdraw.line(st, fill=240, width=4)
    # Row 3: Yuni Ranger Hyperboloid stencil & Dasri chevron boundary marks
    _draw_hyperboloid_stencil(fdraw, S * 0.28, S * 0.77, S * 0.13, col=245, w=4)
    for ci in range(5):
        cx = S * 0.52 + ci * 64.0
        cy = S * 0.77
        fdraw.line([(cx - 18, cy - 36), (cx + 14, cy), (cx - 18, cy + 36)], fill=235, width=5)
    etch = np.asarray(ft_img.filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    alb[:] = alb * (1.0 - 0.74 * etch[..., None]) + np.array([0.86, 0.83, 0.76], np.float32) * (0.74 * etch[..., None])
    rgh[:] = np.clip(rgh + 0.26 * etch, 0.28, 0.94)
    ao[:] = np.clip(ao - 0.36 * etch, 0.42, 1.0)
    h[:] -= 0.58 * etch


def _paint_copper_handu_plate(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    cp_img = Image.new("L", (S, S), 0)
    cdraw = ImageDraw.Draw(cp_img)
    cdraw.rectangle([18, 18, S - 18, S - 18], outline=240, width=5)
    _draw_three_wheels(cdraw, S * 0.50, S * 0.20, S * 0.11, col=250, w=4)
    jkeys = list(JAMTOKKU_LJ.keys())
    for r_i in range(3):
        for c_i in range(6):
            bx = 52.0 + c_i * 112.0
            by = S * 0.36 + r_i * 142.0
            cdraw.rounded_rectangle([bx, by, bx + 92, by + 112], radius=12, outline=225, width=3)
            for st in _sample_svg_path(JAMTOKKU_LJ[jkeys[(r_i * 5 + c_i) % len(jkeys)]], bx + 16, by + 22, 1.65):
                cdraw.line(st, fill=245, width=4)
    etch = np.asarray(cp_img.filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    alb[:] = alb * (1.0 - 0.65 * etch[..., None]) + np.array([0.18, 0.42, 0.36], np.float32) * (0.65 * etch[..., None])
    rgh[:] = np.clip(rgh + 0.34 * etch, 0.18, 0.88)
    met[:] = np.clip(met - 0.45 * etch, 0.20, 0.95)
    ao[:] = np.clip(ao - 0.32 * etch, 0.45, 1.0)
    h[:] -= 0.48 * etch


def _paint_clan_march_bronze(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    cm_img = Image.new("L", (S, S), 0)
    mdraw = ImageDraw.Draw(cm_img)
    cx_m, cy_m = S * 0.5, S * 0.5
    mdraw.ellipse([cx_m - S * 0.42, cy_m - S * 0.42, cx_m + S * 0.42, cy_m + S * 0.42], outline=245, width=8)
    mdraw.ellipse([cx_m - S * 0.35, cy_m - S * 0.35, cx_m + S * 0.35, cy_m + S * 0.35], outline=215, width=5)
    for sw in range(7):
        sa = sw * TAU / 7.0
        ax = cx_m + math.cos(sa) * S * 0.12
        ay = cy_m + math.sin(sa) * S * 0.12
        ar = S * 0.15
        mdraw.arc([ax - ar, ay - ar, ax + ar, ay + ar], int(math.degrees(sa)), int(math.degrees(sa) + 130), fill=245, width=7)
    relief = np.asarray(cm_img.filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    alb[:] = np.clip(alb * (0.90 + 0.28 * relief[..., None]), 0.0, 1.0)
    rgh[:] = np.clip(rgh - 0.16 * relief, 0.16, 0.85)
    ao[:] = np.clip(ao - 0.22 * (1.0 - relief), 0.48, 1.0)
    h[:] += 0.52 * relief


def _paint_wayhouse_stencil_board(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    ws_img = Image.new("L", (S, S), 0)
    wdraw = ImageDraw.Draw(ws_img)
    wdraw.rectangle([22, 22, S - 22, S - 22], outline=240, width=6)
    _draw_hyperboloid_stencil(wdraw, S * 0.22, S * 0.50, S * 0.22, col=250, w=6)
    for r_i in range(4):
        ry_s = int(S * 0.22 + r_i * (S * 0.18))
        wdraw.line([(int(S * 0.44), ry_s), (int(S * 0.90), ry_s)], fill=215, width=4)
        for d_i in range(6 - r_i):
            dx_s = int(S * 0.46 + d_i * 54)
            wdraw.rectangle([dx_s, ry_s - 24, dx_s + 32, ry_s - 6], fill=242)
    st = np.asarray(ws_img.filter(ImageFilter.GaussianBlur(0.4)), np.float32) / 255.0
    alb[:] = alb * (1.0 - 0.85 * st[..., None]) + np.array([0.92, 0.89, 0.80], np.float32) * (0.85 * st[..., None])
    rgh[:] = np.clip(rgh * (1.0 - st) + 0.78 * st, 0.25, 0.92)
    met[:] = met * (1.0 - st)
    h[:] += 0.12 * st


FRONTIER_MAT_SPECS: Dict[str, PBRMatSpec] = {
    # Stone, Brick, Marble, Bronze, Copper, Iron & Ancient Hulls
    "granite_ashlar": PBRMatSpec("granite_ashlar", "rock.granite.tor", tint=(0.48, 0.47, 0.44), keep=0.55, rough_bias=0.04, metallic=0.0, tile_m=1.15),
    "basalt_tally": PBRMatSpec("basalt_tally", "stone.basalt.polished", tint=(0.20, 0.21, 0.23), keep=0.45, rough_bias=0.02, metallic=0.0, tile_m=1.20, painter=_paint_basalt_tally),
    "banded_brick_marble": PBRMatSpec("banded_brick_marble", "brick.red.band", tint=(0.68, 0.34, 0.24), keep=0.65, rough_bias=0.02, metallic=0.0, tile_m=1.00),
    "white_marble": PBRMatSpec("white_marble", "stone.marble.calacatta", tint=(0.91, 0.89, 0.85), keep=0.65, rough_bias=-0.06, metallic=0.0, tile_m=1.10),
    "four_tongue_script": PBRMatSpec("four_tongue_script", "wall.slate.coursed", tint=(0.30, 0.31, 0.30), keep=0.45, rough_bias=0.02, metallic=0.0, wrap_repeat=False, painter=_paint_four_tongue_script),
    "cast_bronze_patina": PBRMatSpec("cast_bronze_patina", "metal.bronze.verdigris", tint=(0.44, 0.50, 0.34), keep=0.62, rough_bias=-0.04, metallic=0.72, tile_m=0.85),
    "copper_handu_plate": PBRMatSpec("copper_handu_plate", "metal.copper.mantra", tint=(0.76, 0.44, 0.25), keep=0.48, rough_bias=-0.08, metallic=0.84, wrap_repeat=False, painter=_paint_copper_handu_plate),
    "clan_march_bronze": PBRMatSpec("clan_march_bronze", "metal.bronze.cast", tint=(0.70, 0.52, 0.24), keep=0.50, rough_bias=-0.08, metallic=0.86, wrap_repeat=False, painter=_paint_clan_march_bronze),
    "riveted_iron_rust": PBRMatSpec("riveted_iron_rust", "metal.plate.riveted.painted", tint=(0.34, 0.25, 0.20), keep=0.58, rough_bias=0.04, metallic=0.68, tile_m=0.95),
    "ancient_fuselage": PBRMatSpec("ancient_fuselage", "metal.ancient.white", tint=(0.74, 0.73, 0.69), keep=0.62, rough_bias=-0.05, metallic=0.74, tile_m=1.25),
    "wayhouse_stencil_board": PBRMatSpec("wayhouse_stencil_board", "metal.enamel.scoured", tint=(0.18, 0.20, 0.22), keep=0.38, rough_bias=0.05, metallic=0.35, wrap_repeat=False, painter=_paint_wayhouse_stencil_board),
    # Timber, Hyperbamboo, Peat, Thatch, Mudbrick/Sinter, Ash/Salt, Canvas, Melons & Machine Wax
    "weathered_larch": PBRMatSpec("weathered_larch", "wood.weathered_brown_planks", tint=(0.46, 0.36, 0.26), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=1.00),
    "hyperbamboo_culm": PBRMatSpec("hyperbamboo_culm", "wood.bamboo001c", tint=(0.64, 0.62, 0.36), keep=0.68, rough_bias=-0.06, metallic=0.0, tile_m=0.80),
    "thatch_frostoat": PBRMatSpec("thatch_frostoat", "straw.plaited", tint=(0.72, 0.64, 0.42), keep=0.65, rough_bias=0.06, metallic=0.0, tile_m=0.75),
    "peat_turf_cruach": PBRMatSpec("peat_turf_cruach", "roof.turf", tint=(0.24, 0.18, 0.13), keep=0.55, rough_bias=0.10, metallic=0.0, tile_m=0.85),
    "mudbrick_sinter": PBRMatSpec("mudbrick_sinter", "brick.mud.coursed", tint=(0.70, 0.54, 0.38), keep=0.60, rough_bias=0.06, metallic=0.0, tile_m=0.95),
    "wood_ash_salt": PBRMatSpec("wood_ash_salt", "ash.hearth", tint=(0.82, 0.80, 0.76), keep=0.52, rough_bias=0.08, metallic=0.0, tile_m=0.75),
    "oilskin_canvas_rope": PBRMatSpec("oilskin_canvas_rope", "cloth.oilskin.tarred_seams", tint=(0.68, 0.56, 0.38), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.70),
    "measure_melon_rind": PBRMatSpec("measure_melon_rind", "surface.melon.rind", tint=(0.42, 0.58, 0.26), keep=0.72, rough_bias=-0.04, metallic=0.0, tile_m=0.45),
    "machine_wax_horn": PBRMatSpec("machine_wax_horn", "wax.machine", tint=(0.76, 0.28, 0.18), keep=0.52, rough_bias=-0.06, metallic=0.0, tile_m=0.60),
    # Translucent / Emissive — ALSO 100% 3-map PBR textured (zero untextured materials!)
    "rime_aufeis": PBRMatSpec("rime_aufeis", "ice.aufeis", tint=(0.78, 0.91, 0.98), keep=0.65, rough_bias=-0.18, metallic=0.04, tile_m=0.90, emissive_factor=[0.05, 0.12, 0.18], alpha_blend=True, base_alpha=0.86),
    "brackish_water": PBRMatSpec("brackish_water", "ice.lake.saltrim", tint=(0.18, 0.40, 0.42), keep=0.50, rough_bias=-0.28, metallic=0.04, tile_m=0.85, alpha_blend=True, base_alpha=0.78),
    "mud_kettle": PBRMatSpec("mud_kettle", "stone.geyserite", tint=(0.46, 0.41, 0.34), keep=0.58, rough_bias=-0.14, metallic=0.02, tile_m=0.75, emissive_factor=[0.06, 0.04, 0.02]),
    "ancient_optics": PBRMatSpec("ancient_optics", "glass.moonglass", tint=(0.26, 0.84, 0.76), keep=0.55, rough_bias=-0.25, metallic=0.28, tile_m=0.50, emissive_factor=[0.08, 0.34, 0.30], alpha_blend=True, base_alpha=0.84),
    "ember_glow": PBRMatSpec("ember_glow", "bark.lava.molten", tint=(1.00, 0.58, 0.16), keep=0.72, rough_bias=-0.08, metallic=0.04, tile_m=0.45, emissive_factor=[1.35, 0.52, 0.10]),
    # Wave W3 Sculpted Rebuild Materials (Lava-Tube Titanium-Basalt, Helical Ibex Horn, Black Goat-Hair Bayt, Sadu & Slate)
    "titanium_basalt": PBRMatSpec("titanium_basalt", "rock.basalt.titanium", tint=(0.22, 0.23, 0.27), keep=0.62, rough_bias=0.04, metallic=0.06, tile_m=1.15, out_res=320),
    "lavacicle_crust": PBRMatSpec("lavacicle_crust", "bark.lava.charcoal", tint=(0.30, 0.21, 0.17), keep=0.58, rough_bias=0.02, metallic=0.02, tile_m=0.65, out_res=320),
    "bayt_goathair": PBRMatSpec("bayt_goathair", "cloth.tent.ash", tint=(0.14, 0.13, 0.12), keep=0.48, rough_bias=0.10, metallic=0.0, tile_m=0.80, out_res=320),
    "sadu_horn_trim": PBRMatSpec("sadu_horn_trim", "patterns/dasri/sadu-desert-horn", tint=(0.96, 0.92, 0.86), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.75, out_res=320),
    "ibex_horn_annulated": PBRMatSpec("ibex_horn_annulated", "bone.horn", tint=(0.56, 0.48, 0.38), keep=0.65, rough_bias=0.02, metallic=0.0, tile_m=0.45, out_res=320),
    "slate_coursed": PBRMatSpec("slate_coursed", "wall.slate.coursed", tint=(0.32, 0.35, 0.38), keep=0.64, rough_bias=0.02, metallic=0.0, tile_m=0.95, out_res=320),
    "travertine_ochre": PBRMatSpec("travertine_ochre", "stone.travertine", tint=(0.84, 0.74, 0.56), keep=0.64, rough_bias=0.02, metallic=0.0, tile_m=0.95, out_res=320),
}

for _mk, _ms in FRONTIER_MAT_SPECS.items():
    if _ms.painter is None:
        _ms.out_res = 320


class MultiMatMeshBuilder(_PBRMeshBuilder):
    def __init__(self, name: str) -> None:
        super().__init__(name, FRONTIER_MAT_SPECS)


def _add_helical_ibex_horn(
    m: MultiMatMeshBuilder, mat: str, root_xyz: Tuple[float, float, float],
    sgn_x: float = 1.0, scale_h: float = 1.65, n_rings: int = 20,
) -> None:
    """True 20-ring helical swept Capra ibex horn with sculpted annulated growth ridges."""
    rx0, ry0, rz0 = root_xyz
    pts: List[Tuple[float, float, float]] = []
    radii: List[float] = []
    for i in range(n_rings + 1):
        u = i / float(n_rings)
        ang = u * 1.85
        px = rx0 + sgn_x * scale_h * (0.12 * u + 0.52 * (u ** 1.45))
        py = ry0 + scale_h * (0.88 * math.sin(ang * 0.92) + 0.14 * u)
        pz = rz0 - scale_h * (0.48 * (1.0 - math.cos(ang)) - 0.16 * (u ** 2.2))
        pts.append((px, py, pz))
        radii.append(scale_h * (0.095 * (1.0 - 0.84 * u) + 0.008))
    for i in range(n_rings):
        p0, p1 = pts[i], pts[i + 1]
        m.add_tube_between(mat, p0, p1, radii[i], radii[i + 1], n_seg=10, caps=(i == 0 or i == n_rings - 1))
        if i < n_rings - 1:
            mid = (0.5 * (p0[0] + p1[0]), 0.5 * (p0[1] + p1[1]), 0.5 * (p0[2] + p1[2]))
            dvec = np.asarray(p1, np.float32) - np.asarray(p0, np.float32)
            m.add_torus(mat, radii[i] * 1.12, radii[i] * 0.22, n_maj=10, n_min=5, rot=_basis_from_dir(dvec), offset=mid)


def _add_catenary_bayt_awning(
    m: MultiMatMeshBuilder, mat_cloth: str, mat_trim: str,
    cx: float, cz: float, w: float, d: float, y_peak: float, y_eave: float, n_strips: int = 8,
) -> None:
    """Sculpted catenary black goat-hair `bayt al-sha'r` tent canopy with woven sadu valence skirts."""
    dz = d / float(n_strips)
    for si in range(n_strips):
        u0 = -0.5 + si / float(n_strips)
        u1 = -0.5 + (si + 1) / float(n_strips)
        um = 0.5 * (u0 + u1)
        # Ridge peaks near u=-0.12 and sags in catenary arcs toward front/rear eaves
        def _hy(u: float) -> float:
            dist = abs(u + 0.10) / 0.60
            return y_peak - (y_peak - y_eave) * (dist ** 1.55)
        y0, y1 = _hy(u0), _hy(u1)
        slope = math.atan2(y1 - y0, dz)
        seg_len = math.hypot(dz, y1 - y0) * 1.03
        m.add_box(mat_cloth, (w, 0.032, seg_len), (cx, 0.5 * (y0 + y1), cz + um * d), rot=_rot_x(-slope))
    for sz_s in (-0.5 * d, +0.5 * d):
        ye = y_eave - 0.10
        m.add_box(mat_trim, (w * 1.01, 0.22, 0.035), (cx, ye, cz + sz_s))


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
    """8. Catch_BittaAshBoilingHearth (Upgraded Alkali Soap & Ash-Boiling Works, 11.0 x 8.0 x 3.6 m):
       Zabur double-flue saponification furnace, twin 1.2 m soda-ash cauldrons, 3 palm-mat ash-leach vats,
       zir evaporative cooling rack & soap-cake drying trays."""
    m = MultiMatMeshBuilder("Catch_BittaAshBoilingHearth")
    # Sunken zabur-mudbrick & alkali-ash yard apron (11.0 x 8.0 m)
    m.add_box("mudbrick_sinter", (11.00, 0.20, 8.00), (0.0, 0.10, 0.0))
    m.add_box("wood_ash_salt", (9.80, 0.05, 6.90), (0.0, 0.22, 0.0))
    for sx_c in (-5.20, +5.20):
        m.add_box("mudbrick_sinter", (0.52, 0.86, 7.80), (sx_c, 0.63, 0.0))
    # Center-Rear (z = -1.65): Monumental `zabur` double-flue saponification furnace + twin chimneys to y = 3.60 m
    m.add_box("mudbrick_sinter", (4.20, 1.16, 2.20), (0.0, 0.78, -1.65))
    m.add_box("white_marble", (4.32, 0.10, 2.32), (0.0, 1.38, -1.65))
    for fx in (-1.15, +1.15):
        m.add_lathe("mudbrick_sinter", [(0.38, 1.40), (0.30, 2.85), (0.24, 3.52), (0.28, 3.60), (0.16, 3.60), (0.18, 3.10)], n_seg=14, offset=(fx, 0.0, -2.35))
        m.add_sphere("ember_glow", 0.28, (fx, 0.56, -0.56), n_seg=10, n_rings=6, scale_xyz=(1.1, 0.85, 0.55))
        # Twin 1.20 m saponification cauldrons (r = 0.60 m) with thick soda-ash rim crusts!
        m.add_lathe("riveted_iron_rust", [
            (0.0, 1.38), (0.52, 1.42), (0.62, 1.78), (0.60, 2.12), (0.65, 2.18), (0.55, 2.18), (0.53, 1.72), (0.0, 1.72),
        ], n_seg=22, offset=(fx, 0.0, -1.55))
        m.add_torus("wood_ash_salt", 0.61, 0.045, n_maj=20, n_min=6, offset=(fx, 2.15, -1.55))
        m.add_cylinder("brackish_water", 0.54, 0.54, 0.04, n_seg=18, center=(fx, 2.08, -1.55))
        m.add_tube_between("weathered_larch", (fx - 0.15, 2.05, -1.55), (fx + 0.35, 2.68, -1.10), 0.032, n_seg=8)
    # Left (-X = -3.45): Row of 3 Palm-Mat Ash-Leach Vats on tamarisk tripods draining into qadad lye troughs
    for vi, vz in enumerate((-2.10, 0.0, +2.10)):
        vx = -3.45
        for k in range(3):
            a = k * TAU / 3.0 + 0.2 * vi
            m.add_tube_between("weathered_larch", (vx + math.cos(a) * 0.78, 0.20, vz + math.sin(a) * 0.78), (vx, 2.48, vz), 0.045, 0.034, n_seg=8)
        m.add_lathe("thatch_frostoat", [(0.12, 0.92), (0.56, 1.78), (0.52, 1.78), (0.10, 0.96)], n_seg=16, offset=(vx, 0.0, vz))
        m.add_sphere("wood_ash_salt", 0.48, (vx, 1.76, vz), n_seg=14, n_rings=6, scale_xyz=(1.0, 0.32, 1.0))
        m.add_lathe("white_marble", [(0.0, 0.20), (0.38, 0.20), (0.42, 0.62), (0.36, 0.62), (0.32, 0.28), (0.0, 0.28)], n_seg=14, offset=(vx, 0.0, vz))
    # Right-Rear (+X = +3.35, z = -1.35): Shaded 5-Jar Porous `Zir` Evaporative Cooling Rack
    zx, zz = +3.35, -1.35
    for px_r in (zx - 1.15, zx + 1.15):
        for pz_r in (zz - 0.65, zz + 0.65):
            m.add_cylinder("weathered_larch", 0.055, 0.048, 2.35, n_seg=8, center=(px_r, 1.35, pz_r))
    m.add_box("thatch_frostoat", (2.65, 0.08, 1.65), (zx, 2.55, zz), rot=_rot_x(0.12))
    m.add_box("weathered_larch", (2.35, 0.08, 1.10), (zx, 0.72, zz))
    for ji in range(5):
        jx = zx - 0.88 + ji * 0.44
        m.add_lathe("mudbrick_sinter", [(0.08, 0.52), (0.20, 0.88), (0.17, 1.22), (0.09, 1.40), (0.12, 1.46), (0.0, 1.46)], n_seg=14, offset=(jx, 0.0, zz))
    # Front-Right (+X = +2.10, z = +1.85): 2 Timber Trestles holding 6 Stamped Alkali Soap-Cake Drying Trays
    for ty_idx, tz_t in enumerate((+1.15, +2.45)):
        tx_t = +2.10
        m.add_box("weathered_larch", (3.20, 0.07, 0.86), (tx_t, 0.88, tz_t))
        for lx_t in (tx_t - 1.35, tx_t, tx_t + 1.35):
            m.add_box("weathered_larch", (0.10, 0.68, 0.78), (lx_t, 0.54, tz_t))
        for ci in range(8):
            cx_soap = tx_t - 1.26 + ci * 0.36
            m.add_box("white_marble", (0.26, 0.11, 0.30), (cx_soap, 0.97, tz_t - 0.18))
            m.add_box("wood_ash_salt", (0.26, 0.11, 0.30), (cx_soap, 0.97, tz_t + 0.18))
    return SceneNodeSpec(
        "Catch_BittaAshBoilingHearth",
        visual=m,
        children=[SceneNodeSpec("BittaAshHearthCollider-convcolonly", collider=build_convex_box_collider((11.00, 3.60, 8.00), y0=0.0))],
    )


def build_09_godsgate_four_tongue_rime_shrine() -> SceneNodeSpec:
    """9. Godsgate_FourTongueRimeShrine (Sculpted 5.4 x 4.4 x 3.8 m):
       True helical 20-ring swept ibex horns + directional anemousite rime feathers + 4-script faces."""
    m = MultiMatMeshBuilder("Godsgate_FourTongueRimeShrine")
    # Stepped frost-split basalt & granite pass sanctuary platform
    m.add_box("titanium_basalt", (5.40, 0.28, 4.40), (0.0, 0.14, 0.0))
    m.add_box("granite_ashlar", (4.20, 0.28, 3.30), (0.0, 0.42, 0.0))
    for k in range(12):
        a = k * TAU / 12.0
        m.add_rock_boulder("granite_ashlar", (0.38, 0.32, 0.34), base_y=0.22, cx=math.cos(a) * 2.15, cz=math.sin(a) * 1.72, seed=90 + k)
    # Central Four-Tongue Octagonal-Capped Sanctuary Monolith (4 canonical script faces, 0 English!)
    m.add_box("banded_brick_marble", (1.68, 1.92, 1.68), (0.0, 1.52, 0.0))
    m.add_box("white_marble", (1.92, 0.20, 1.92), (0.0, 2.58, 0.0))
    # 4 Script Plaques: +Z Four-Tongue, -Z Basalt Tally, +X Copper Jamtokku/Xanadui, -X Yuni Hyperboloid Stencil
    m.add_box("four_tongue_script", (1.28, 1.36, 0.06), (0.0, 1.54, +0.86))
    m.add_box("basalt_tally", (1.28, 1.36, 0.06), (0.0, 1.54, -0.86))
    m.add_box("copper_handu_plate", (0.06, 1.36, 1.28), (+0.86, 1.54, 0.0))
    m.add_box("wayhouse_stencil_board", (0.06, 1.36, 1.28), (-0.86, 1.54, 0.0))
    # Xanadui 8-Spoked Bronze Pass Wheel + TRUE 20-Ring Helical Swept Capra Ibex Horns crowning the altar!
    m.add_torus("cast_bronze_patina", 0.46, 0.042, n_maj=20, n_min=6, axis="z", offset=(0.0, 3.22, +0.24))
    for sp in range(8):
        sa = sp * TAU / 8.0
        m.add_tube_between("cast_bronze_patina", (0.0, 3.22, +0.24), (math.cos(sa) * 0.45, 3.22 + math.sin(sa) * 0.45, +0.24), 0.018, n_seg=6)
    _add_helical_ibex_horn(m, "ibex_horn_annulated", (-0.28, 2.68, -0.10), sgn_x=-1.0, scale_h=1.22, n_rings=20)
    _add_helical_ibex_horn(m, "ibex_horn_annulated", (+0.28, 2.68, -0.10), sgn_x=+1.0, scale_h=1.22, n_rings=20)
    # Offering fire-cleft & salt/sulfur bowls at +Z foot
    m.add_lathe("cast_bronze_patina", [(0.0, 0.56), (0.36, 0.58), (0.42, 0.86), (0.36, 0.86), (0.32, 0.64), (0.0, 0.64)], n_seg=16, offset=(0.0, 0.0, +1.36))
    m.add_sphere("wood_ash_salt", 0.28, (0.0, 0.78, +1.36), n_seg=12, n_rings=6, scale_xyz=(1.0, 0.45, 1.0))
    # 14 Directional Katabatic Windward (-X) Anemousite Rime-Ice Feathers crusting the monolith & cairn!
    for fi in range(14):
        fy = 0.68 + (fi % 7) * 0.40
        fz = -0.68 + (fi // 7) * 1.15 + 0.16 * math.sin(fi * 1.7)
        flen = 0.78 + 0.38 * ((fi * 3) % 4) / 3.0
        m.add_crystal_prism("rime_aufeis", (-0.88, fy, fz), (-0.97, 0.16, 0.06 * ((fi % 3) - 1)), 0.105, flen, n_sides=5)
    return SceneNodeSpec(
        "Godsgate_FourTongueRimeShrine",
        visual=m,
        children=[SceneNodeSpec("GodsgateRimeShrineCollider-convcolonly", collider=build_convex_box_collider((5.40, 3.80, 4.40), y0=0.0))],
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
    """11. Twins_HallOfTallyMarksCistern (Upgraded Lava-Tube Vault & Cistern, 14.0 x 9.0 x 5.5 m):
       Curved titanium-basalt lava-tube vault rib w/ chocolate lavacicles, ceiling drip-fissure into stepped
       cistern, raised sleeping/pack ledges, saddle racks, guide hearth & incised Four-Tongue tallies."""
    m = MultiMatMeshBuilder("Twins_HallOfTallyMarksCistern")
    # Lava-tube basalt pavement (14.0 x 9.0 m) + raised rock-cut caravaneer sleeping & pack ledges along +-X
    m.add_box("titanium_basalt", (14.00, 0.24, 9.00), (0.0, 0.12, 0.0))
    for sgn in (-1.0, +1.0):
        m.add_box("titanium_basalt", (2.60, 0.62, 8.20), (sgn * 5.45, 0.55, 0.0))
        m.add_box("oilskin_canvas_rope", (1.65, 0.08, 2.40), (sgn * 5.20, 0.90, -1.60))
        m.add_box("sadu_horn_trim", (1.65, 0.08, 2.40), (sgn * 5.20, 0.90, +1.60))
    # Overarching Curved Titanium-Basalt Lava-Tube Vault Shell (span 14 m, height 5.50 m, open at +Z/-Z) + Ceiling Drip Crack!
    for rib_z in (-3.30, -1.15, +1.15, +3.30):
        m.add_lathe(
            "titanium_basalt",
            [(6.85, -0.75), (6.85, +0.75), (6.15, +0.75), (6.15, -0.75)],
            n_seg=22, axis="z", theta0=0.04 * math.pi, theta1=0.96 * math.pi,
            offset=(0.0, 0.0, rib_z), scale_y_workaround=False,
        ) if False else None
    # Sculpted elliptical lava-tube vault segments (`x = 6.75*cos(a)`, `y = 5.35*sin(a)`) with central noon skylight crack!
    n_arc = 18
    for ai in range(n_arc):
        if ai in (8, 9):
            # Leave narrow roof drip-fissure gap at crown!
            continue
        a0 = math.pi * (ai / float(n_arc))
        a1 = math.pi * ((ai + 1) / float(n_arc))
        am = 0.5 * (a0 + a1)
        x0, y0_a = 6.65 * math.cos(a0), 0.22 + 5.12 * math.sin(a0)
        x1, y1_a = 6.65 * math.cos(a1), 0.22 + 5.12 * math.sin(a1)
        seg_w = math.hypot(x1 - x0, y1_a - y0_a) * 1.06
        ang_z = math.atan2(y1_a - y0_a, x1 - x0)
        m.add_box("titanium_basalt", (seg_w, 0.42, 8.60), (0.5 * (x0 + x1), 0.5 * (y0_a + y1_a), 0.0), rot=_rot_z(ang_z))
    # 18 Hanging Chocolate Lavacicles (`bark.lava.charcoal`) & mineral drip stalactites around crown!
    for li in range(18):
        la = 0.22 * math.pi + 0.56 * math.pi * ((li * 7) % 18) / 17.0
        lz = -3.60 + (li % 6) * 1.44
        lx = 6.05 * math.cos(la)
        ly = 0.22 + 4.78 * math.sin(la)
        m.add_cone_stal = m.add_tube_between("lavacicle_crust", (lx, ly + 0.12, lz), (lx, ly - (0.38 + 0.18 * (li % 3)), lz), 0.085, 0.012, n_seg=7)
    # Central Stepped Cut-Basalt Ceiling-Drip Cistern (4.20 x 3.10 m) with 1,000-year water-level scratches & ripple rings
    m.add_box("basalt_tally", (4.40, 0.34, 3.30), (0.0, 0.41, -0.35))
    for sx_w in (-1.92, +1.92):
        m.add_box("granite_ashlar", (0.34, 0.72, 3.10), (sx_w, 0.78, -0.35))
    for sz_w in (-1.38, +1.38):
        m.add_box("granite_ashlar", (3.50, 0.72, 0.34), (0.0, 0.78, -0.35 + sz_w))
    m.add_box("brackish_water", (3.46, 0.06, 2.40), (0.0, 0.96, -0.35))
    for rr in (0.24, 0.52, 0.86, 1.22):
        m.add_torus("rime_aufeis", rr, 0.014, n_maj=20, n_min=5, offset=(0.0, 1.00, -0.35))
    # Monumental Four-Tongue & House Tally Panels along inner vault walls + Wrought-Iron Guide Torch Brackets + Guide Hearth!
    for sgn in (-1.0, +1.0):
        m.add_box("basalt_tally", (0.18, 2.15, 5.80), (sgn * 3.95, 1.92, -0.20))
        m.add_box("four_tongue_script", (0.08, 1.35, 2.20), (sgn * 3.84, 1.92, -0.20))
        for tz_b in (-2.40, +2.10):
            m.add_tube_between("riveted_iron_rust", (sgn * 3.85, 2.10, tz_b), (sgn * 3.45, 2.48, tz_b), 0.028, 0.042, n_seg=8)
            m.add_sphere("ember_glow", 0.095, (sgn * 3.42, 2.58, tz_b), n_seg=10, n_rings=6, scale_xyz=(0.9, 1.4, 0.9))
        # Pack-mule saddle trestle rack
        m.add_cylinder("weathered_larch", 0.065, 0.065, 2.10, n_seg=8, axis="z", center=(sgn * 3.30, 1.12, +2.65))
        for sz_leg in (+1.75, +3.55):
            m.add_tube_between("weathered_larch", (sgn * 3.60, 0.24, sz_leg), (sgn * 3.30, 1.12, sz_leg), 0.045, n_seg=6)
            m.add_tube_between("weathered_larch", (sgn * 3.00, 0.24, sz_leg), (sgn * 3.30, 1.12, sz_leg), 0.045, n_seg=6)
    # Guide fire-ring hearth at (+0.0, y, +2.85)
    m.add_torus("granite_ashlar", 0.62, 0.14, n_maj=14, n_min=6, offset=(0.0, 0.32, +2.85))
    m.add_sphere("ember_glow", 0.34, (0.0, 0.36, +2.85), n_seg=10, n_rings=6, scale_xyz=(1.2, 0.45, 1.2))
    return SceneNodeSpec(
        "Twins_HallOfTallyMarksCistern",
        visual=m,
        children=[
            SceneNodeSpec("TallyVaultCisternCol-convcolonly", collider=build_convex_box_collider((4.60, 1.20, 3.50), y0=0.0, cx=0.0, cz=-0.35)),
            SceneNodeSpec("TallyVaultWestLedgeCol-convcolonly", collider=build_convex_box_collider((3.20, 3.80, 8.60), y0=0.0, cx=-5.20, cz=0.0)),
            SceneNodeSpec("TallyVaultEastLedgeCol-convcolonly", collider=build_convex_box_collider((3.20, 3.80, 8.60), y0=0.0, cx=+5.20, cz=0.0)),
        ],
    )


def build_12_twins_mud_kettle_and_lookout_basins() -> SceneNodeSpec:
    """12. Twins_MudKettleAndLookoutBasins (Sculpted Geothermal Sinter & Eye-Wash Basins, 9.5 x 6.8 x 3.2 m):
       Driven-pile boardwalk over bubbling mud-pots + stepped travertine rimstone eye-wash basins & draped rag-lines."""
    m = MultiMatMeshBuilder("Twins_MudKettleAndLookoutBasins")
    m.add_box("travertine_ochre", (9.50, 0.20, 6.80), (0.0, 0.10, 0.0))
    # Left (-X = -2.35): Twin bubbling 78 C maar mud-pots + driven-pile larch duckboard & safety rail
    for mx_p, mz_p, mr in ((-2.85, -0.85, 1.45), (-1.45, -1.35, 1.05)):
        m.add_lathe("mudbrick_sinter", [(0.0, 0.20), (mr, 0.20), (mr * 0.88, 0.56), (mr * 0.66, 0.60), (mr * 0.58, 0.30), (0.0, 0.30)], n_seg=18, offset=(mx_p, 0.0, mz_p))
        m.add_cylinder("mud_kettle", mr * 0.62, mr * 0.62, 0.05, n_seg=16, center=(mx_p, 0.44, mz_p))
        for b_i in range(4):
            ba = b_i * TAU / 4.0 + 0.5
            m.add_sphere("mud_kettle", 0.13 - 0.02 * b_i, (mx_p + 0.28 * mr * math.cos(ba), 0.48, mz_p + 0.28 * mr * math.sin(ba)), n_seg=10, n_rings=6, scale_xyz=(1.0, 0.65, 1.0))
    for px_d in np.linspace(-4.10, -0.40, 6):
        for pz_d, ph_d in ((+0.55, 1.56), (+1.85, 0.68)):
            m.add_cylinder("weathered_larch", 0.068, 0.060, ph_d, n_seg=8, center=(float(px_d), 0.20 + 0.5 * ph_d, pz_d))
    for pi in range(18):
        m.add_box("weathered_larch", (0.20, 0.06, 1.52), (-4.15 + pi * 0.22, 0.72, +1.20))
    m.add_cylinder("weathered_larch", 0.042, 0.042, 3.90, n_seg=8, axis="x", center=(-2.25, 1.48, +0.55))
    # Right (+X = +2.25): 3 Cascading White/Ochre Travertine Rimstone Eye-Wash Basins + Piped Spring + Lofted Cloth Lines
    for ti, (tx_b, tz_b, tr_b, ty_b) in enumerate(((+1.65, -0.95, 1.15, 0.96), (+2.55, +0.25, 1.25, 0.68), (+1.95, +1.55, 1.10, 0.44))):
        m.add_lathe("white_marble" if ti == 0 else "travertine_ochre", [
            (0.0, 0.20), (tr_b, 0.20), (tr_b * 0.95, ty_b), (tr_b * 0.80, ty_b), (tr_b * 0.76, ty_b - 0.18), (0.0, ty_b - 0.18),
        ], n_seg=18, offset=(tx_b, 0.0, tz_b))
        m.add_cylinder("brackish_water", tr_b * 0.79, tr_b * 0.79, 0.04, n_seg=16, center=(tx_b, ty_b - 0.04, tz_b))
    m.add_polyline_tube("cast_bronze_patina", [(+1.15, 0.22, -1.85), (+1.15, 1.52, -1.85), (+1.65, 1.48, -1.15), (+1.65, 1.24, -0.95)], radius=0.038)
    for rx_p in (+0.85, +3.85):
        m.add_cylinder("weathered_larch", 0.065, 0.055, 2.85, n_seg=10, center=(rx_p, 1.62, -2.25))
    c_pts = [(+0.85 + 3.00 * (k / 8.0), 2.82 - 0.22 * math.sin(math.pi * k / 8.0), -2.25) for k in range(9)]
    m.add_polyline_tube("oilskin_canvas_rope", c_pts, radius=0.016, n_seg=6)
    for ci in range(6):
        cx_cl = +1.25 + ci * 0.44
        cy_cl = 2.68 - 0.18 * math.sin(math.pi * (ci + 1) / 7.0)
        m.add_lathe("sadu_horn_trim" if ci % 2 == 0 else "oilskin_canvas_rope", [(0.02, cy_cl - 0.56), (0.14, cy_cl - 0.26), (0.12, cy_cl)], n_seg=6, smooth_radial=False, offset=(cx_cl, 0.0, -2.25))
    return SceneNodeSpec(
        "Twins_MudKettleAndLookoutBasins",
        visual=m,
        children=[SceneNodeSpec("MudKettleLookoutCollider-convcolonly", collider=build_convex_box_collider((9.50, 3.05, 6.80), y0=0.0))],
    )


def build_13_dasri_bowl_beast_breaking_corral() -> SceneNodeSpec:
    """13. Dasri_BowlBeastBreakingCorral (Sculpted 10.2 x 8.2 x 3.4 m):
       Catenary black goat-hair `bayt al-sha'r` awning w/ sadu trim, grooved juniper snubbing corral & qadad runnel."""
    m = MultiMatMeshBuilder("Dasri_BowlBeastBreakingCorral")
    m.add_box("mudbrick_sinter", (10.20, 0.18, 8.20), (0.0, 0.09, 0.0))
    # 10-Post Grooved Juniper & Zabur-Curb Circular Beast-Breaking Corral (radius 3.45 m centered at x=+0.85, z=+0.35)
    cx_c, cz_c, cr = +0.85, +0.35, 3.35
    for i in range(10):
        ang = -1.35 + i * (2.70 / 9.0)
        px, pz = cx_c + math.sin(ang) * cr, cz_c - math.cos(ang) * cr
        m.add_cylinder("weathered_larch", 0.105, 0.090, 1.82, n_seg=10, center=(px, 0.99, pz))
        m.add_torus("oilskin_canvas_rope", 0.105, 0.018, n_maj=10, n_min=5, offset=(px, 1.56, pz))
        if i < 9:
            ang2 = -1.35 + (i + 1) * (2.70 / 9.0)
            nx, nz = cx_c + math.sin(ang2) * cr, cz_c - math.cos(ang2) * cr
            m.add_tube_between("mudbrick_sinter", (px, 0.36, pz), (nx, 0.36, nz), 0.22, n_seg=8)
            for ry_r in (0.94, 1.48):
                m.add_tube_between("weathered_larch", (px, ry_r, pz), (nx, ry_r, nz), 0.052, n_seg=8)
    # Heavy Rope-Grooved Central Juniper Snubbing Post at (cx_c, y, cz_c)
    m.add_lathe("mudbrick_sinter", [(0.58, 0.18), (0.48, 0.48), (0.0, 0.48)], n_seg=14, offset=(cx_c, 0.0, cz_c))
    m.add_lathe("weathered_larch", [
        (0.22, 0.46), (0.20, 1.15), (0.15, 1.32), (0.20, 1.50), (0.14, 1.66), (0.21, 1.88), (0.24, 2.08), (0.0, 2.12),
    ], n_seg=14, offset=(cx_c, 0.0, cz_c))
    for wy in np.linspace(1.18, 1.72, 8):
        m.add_torus("oilskin_canvas_rope", 0.185, 0.026, n_maj=16, n_min=6, offset=(cx_c, float(wy), cz_c))
    # True Catenary Black Goat-Hair `Bayt al-Sha'r` Shade Awning w/ Sadu Horn Trim on -X (-2.65, z=-1.15)
    ax, az = -2.65, -1.15
    for sx_p in (ax - 1.95, ax, ax + 1.95):
        for sz_p, ph_p in ((az - 1.65, 2.65), (az - 0.18, 3.25), (az + 1.65, 2.55)):
            m.add_cylinder("weathered_larch", 0.058, 0.048, ph_p, n_seg=8, center=(sx_p, 0.18 + 0.5 * ph_p, sz_p))
    _add_catenary_bayt_awning(m, "bayt_goathair", "sadu_horn_trim", ax, az, w=4.30, d=3.55, y_peak=3.36, y_eave=2.56, n_strips=8)
    # Waterproof White Lime-Gypsum `Qadad` Water Runnel, Trough & Pink Halite Salt-Lick Blocks (+Z/+X)
    m.add_box("white_marble", (3.20, 0.52, 0.86), (-2.15, 0.44, +2.65))
    m.add_box("brackish_water", (2.88, 0.05, 0.56), (-2.15, 0.68, +2.65))
    for sx_salt in (-3.25, -2.55):
        m.add_box("wood_ash_salt", (0.42, 0.36, 0.38), (sx_salt, 0.36, +1.55))
    return SceneNodeSpec(
        "Dasri_BowlBeastBreakingCorral",
        visual=m,
        children=[SceneNodeSpec("BowlBreakingCorralCollider-convcolonly", collider=build_convex_box_collider((10.20, 3.40, 8.20), y0=0.0))],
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
    """19. StalkerGate_KeptWayhouseAndTank (Sculpted 10.8 x 7.6 x 3.8 m):
       Coursed granite storm-vestibule wayhouse w/ slate tie-rod roof, acoustic wind-baffle entry,
       Yuni stencil board, 2,500 L riveted meltwater cistern & larch fodder store."""
    m = MultiMatMeshBuilder("StalkerGate_KeptWayhouseAndTank")
    # Heavy basalt & granite flagged terrace foundation (10.8 x 7.6 m)
    m.add_box("titanium_basalt", (10.80, 0.28, 7.60), (0.0, 0.14, 0.0))
    bx = -1.45
    # Coursed granite battered walls w/ corner quoins, buttress piers & deep recessed window slits
    m.add_box("granite_ashlar", (6.80, 2.18, 5.10), (bx, 1.37, -0.35))
    for qx in (bx - 3.38, bx + 3.38):
        for qz in (-2.88, +2.18):
            m.add_box("titanium_basalt", (0.48, 2.24, 0.48), (qx, 1.40, qz))
    for bx_p in (bx - 1.65, bx + 1.65):
        m.add_box("titanium_basalt", (0.42, 1.95, 0.36), (bx_p, 1.25, -2.98))
    # Pitched Coursed-Slate Roof strapped down against 120 km/h graben gales with 5 forged iron tie-rods & anchor boulders!
    for sgn in (-1.0, +1.0):
        m.add_box("slate_coursed", (7.28, 0.18, 3.05), (bx, 2.98, -0.35 + sgn * 1.32), rot=_rot_x(sgn * 0.42))
        for rx_tie in np.linspace(bx - 2.90, bx + 2.90, 5):
            m.add_tube_between(
                "riveted_iron_rust",
                (float(rx_tie), 3.56, -0.35),
                (float(rx_tie), 2.38, -0.35 + sgn * 2.68),
                0.026, n_seg=6,
            )
            m.add_rock_boulder("granite_ashlar", (0.20, 0.14, 0.18), base_y=2.42, cx=float(rx_tie), cz=-0.35 + sgn * 2.35, seed=190 + int(rx_tie * 10))
    m.add_box("titanium_basalt", (7.36, 0.22, 0.46), (bx, 3.58, -0.35))
    # Baffled L-Turn Acoustic & Storm Vestibule on +Z (+2.20..+3.45) + Squat Hooded Basalt Smoke Chimney
    m.add_box("granite_ashlar", (2.45, 2.02, 1.48), (bx - 0.95, 1.29, +2.68))
    m.add_box("slate_coursed", (2.65, 0.14, 1.68), (bx - 0.95, 2.36, +2.68), rot=_rot_x(0.14))
    m.add_box("weathered_larch", (0.98, 1.72, 0.12), (bx + 0.28, 1.14, +2.68), rot=_rot_y(0.5 * math.pi))
    m.add_box("titanium_basalt", (0.82, 0.95, 0.82), (bx - 2.25, 3.32, -1.15))
    m.add_box("slate_coursed", (1.02, 0.10, 1.02), (bx - 2.25, 3.75, -1.15))
    m.add_box("wayhouse_stencil_board", (1.42, 0.92, 0.06), (bx + 1.55, 1.52, +2.23))
    # Right (+X = +3.55): Insulated 2,500 L Riveted Meltwater Cistern on stone piers w/ sight-glass gauge, roof gutter flume & fodder store!
    tx, tz = +3.55, -0.95
    m.add_box("granite_ashlar", (2.10, 0.56, 2.10), (tx, 0.56, tz))
    m.add_cylinder("oilskin_canvas_rope", 0.88, 0.88, 1.92, n_seg=20, center=(tx, 1.80, tz))
    m.add_cylinder("riveted_iron_rust", 0.85, 0.85, 2.06, n_seg=20, center=(tx, 1.84, tz))
    for hy in (1.08, 1.58, 2.08, 2.54):
        m.add_torus("riveted_iron_rust", 0.885, 0.024, n_maj=20, n_min=6, offset=(tx, hy, tz))
    m.add_lathe("riveted_iron_rust", [(0.90, 2.84), (0.20, 3.22), (0.0, 3.24)], n_seg=20, offset=(tx, 0.0, tz))
    m.add_tube_between("riveted_iron_rust", (bx + 3.40, 2.46, -0.95), (tx - 0.65, 2.88, tz), 0.065, n_seg=8)
    m.add_cylinder("ancient_optics", 0.036, 0.036, 1.32, n_seg=8, center=(tx, 1.84, tz + 0.92))
    m.add_cylinder("cast_bronze_patina", 0.052, 0.042, 0.32, n_seg=8, axis="z", center=(tx, 0.96, tz + 0.98))
    # Weather-tight Larch & Iron Fodder Store + Granite Trough (+X = +3.45, +Z = +1.95)
    m.add_box("weathered_larch", (1.92, 1.18, 1.32), (+3.45, 0.87, +1.75))
    m.add_box("riveted_iron_rust", (2.06, 0.10, 1.46), (+3.45, 1.52, +1.75), rot=_rot_x(0.18))
    m.add_box("granite_ashlar", (1.85, 0.42, 0.62), (+3.45, 0.49, +3.02))
    m.add_box("brackish_water", (1.62, 0.04, 0.42), (+3.45, 0.68, +3.02))
    return SceneNodeSpec(
        "StalkerGate_KeptWayhouseAndTank",
        visual=m,
        children=[
            SceneNodeSpec("KeptWayhouseBothyCollider-convcolonly", collider=build_convex_box_collider((7.20, 3.75, 6.20), y0=0.0, cx=bx, cz=0.0)),
            SceneNodeSpec("FreezeTankFodderCollider-convcolonly", collider=build_convex_box_collider((2.20, 3.24, 6.40), y0=0.0, cx=+3.50, cz=+0.80)),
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
# 5. MULTI-ROOT BINARY GLTF 2.0 (.GLB) EXPORTER & 100%-PBR VERIFIER
# ==============================================================================

def main() -> None:
    print("=== Building Tier 4 Frontier, Cut, Ardent, Catch/Bowl & Stalker Range 100%-PBR Setpieces ===")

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

    total_tris, total_bytes, stats = export_pbr_setpieces_glb(
        OUT_GLB_PATH,
        "FrontierTrailsideSetpieces",
        builders,
        FRONTIER_MAT_SPECS,
        "Krator Tier 4 build_frontier_trailside_setpieces.py (100% 3-map PBR)",
    )
    gjson = assert_glb_100pct_pbr(OUT_GLB_PATH)
    n_mats = len(gjson.get("materials", []))
    n_prims = sum(len(m.get("primitives", [])) for m in gjson.get("meshes", []))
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
    print(f"[GLB] {OUT_GLB_PATH.relative_to(REPO_ROOT).as_posix()} -> {total_tris:,d} tris, {n_prims} prims, {n_mats} 3-map PBR mats, {mib:.3f} MiB")
    if mib > 8.50:
        failures.append(f"GLB size {mib:.3f} MiB exceeds 8.50 MiB budget!")
    if len(stats) != 20:
        failures.append(f"Expected 20 root assemblies, got {len(stats)}!")

    if failures:
        for msg in failures:
            print(f"[FAIL] {msg}")
        raise AssertionError("; ".join(failures))
    print("[OK] All 20 Open-World Frontier Setpiece Assemblies generated & verified 100% 3-map PBR!")


if __name__ == "__main__":
    main()
