#!/usr/bin/env python3
"""
godot/tools/build_eternian_trailside.py
Deterministic 100%-1K-PBR Multi-Root Procedural Builder for 12 Trailside Setpieces
across the Eternal State (Eternia, Farside, Farport, Matok), Hayrant, The Veil,
The Blast Valley, Yusar (Carcosa), and Battered Isle:

  1. Eternia_ClosedEyeCanalLockMilestone           (`stone` carved way stone + 100% closed-eye medallion)
  2. Eternia_PneumaticBridgePipeSupportAndValve    (`office:letter` porcelain-vermilion plaque)
  3. Eternia_HouseholdDoorMaskRoadShrine           (100% closed-eye mask + `home` tablet)
  4. Farside_SprayCoralLimeKilnAndWrackRack        (coral-lime flare kiln + kelp rack + Farside click `sã-ma`)
  5. Farport_MaGeQuarantineBoundaryStele           (`office:market` + `no:go`!)
  6. Matok_GroundedShipHullTollCistern             (grounded riveted ship-hull rainwater cistern + `office:water`)
  7. Hayrant_SutarPiraRoadsideCyberTotem           (100% closed-eye Sutar-Pira cyber-totem + `~utari` `sã-ma`)
  8. Hayrant_PuMushroomBaffleStiltCache            (`house:mushroom` rat-baffle stilted cache!)
  9. Veil_DangerGateAntiTaintArchAndTally          (`beware:danger` + `no:home`!)
  10. Valley_VitrifiedBlastRimWarningPylon         (`beware:danger` vermilion blast-rim warning!)
  11. Yusar_CarcosaHVConduitLianaShrine            (Yusar `ISNESLAY / STILSTA` + Faraday liana HV shrine)
  12. BatteredIsle_ChiselledLintelAndDrawdownGongWell (chiselled-blank lintel + wide-open-eyed figurehead + tsunami gong!)

Outputs to: `godot/data/props/eternia_nw_valley_trailside_kit.glb`
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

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
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)
from _eternian_script_svg import (
    SCHEMES as ET_SCHEMES,
    draw_closed_eye_medallion_pil,
    draw_eternian_board_pil,
)

OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "eternia_nw_valley_trailside_kit.glb"


# ==============================================================================
# 1. CANONICAL 72-SIGN ETERNIAN, UTARI, YUSAR & BATTERED ISLE PLAQUE PAINTERS
# ==============================================================================

def _make_et_board_painter(
    items_top: Sequence[str],
    items_bot: Sequence[str] = (),
    scheme: str = "office",
    with_medallion: bool = True,
):
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        pal = ET_SCHEMES.get(scheme, ET_SCHEMES["office"])
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        dc.rectangle([16, 16, S - 16, S - 16], fill=pal["bg"], outline=pal["seal"], width=22)
        dc.rectangle([46, 46, S - 46, S - 46], outline=pal["ink"], width=8)
        dh.rectangle([16, 16, S - 16, S - 16], outline=224, width=22)
        y_top = 80
        if with_medallion:
            draw_closed_eye_medallion_pil(
                dc, dh, S * 0.5, S * 0.22, S * 0.12,
                rim_rgb=pal["gold"] if scheme == "heir" else pal["seal"],
                face_rgb=pal["bg"],
                slit_rgb=pal["ink"],
                h_val=228,
            )
            y_top = int(S * 0.38)
        if items_bot:
            mid = (y_top + S - 80) // 2
            draw_eternian_board_pil(dc, dh, items_top, (76, y_top, S - 76, mid - 12), direction="h", scheme=scheme, h_val=226)
            draw_eternian_board_pil(dc, dh, items_bot, (76, mid + 12, S - 76, S - 76), direction="h", scheme=scheme, h_val=226)
        else:
            draw_eternian_board_pil(dc, dh, items_top, (76, y_top, S - 76, S - 76), direction="h", scheme=scheme, h_val=226)
        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88
    return _paint


def _draw_latin_word(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, word: str,
                     box: Tuple[float, float, float, float], col: Tuple[int, int, int], h_val: int = 226) -> None:
    x0, y0, x1, y1 = box
    n = max(1, len(word))
    slot = (x1 - x0) / n
    ch_h = y1 - y0
    lw = max(4, int(round(min(slot, ch_h) * 0.16)))
    strokes = {
        "A": [((0.0, 1.0), (0.5, 0.0), (1.0, 1.0)), ((0.2, 0.62), (0.8, 0.62))],
        "C": [((1.0, 0.0), (0.0, 0.0), (0.0, 1.0), (1.0, 1.0))],
        "E": [((1.0, 0.0), (0.0, 0.0), (0.0, 1.0), (1.0, 1.0)), ((0.0, 0.5), (0.78, 0.5))],
        "F": [((1.0, 0.0), (0.0, 0.0), (0.0, 1.0)), ((0.0, 0.5), (0.78, 0.5))],
        "I": [((0.15, 0.0), (0.85, 0.0)), ((0.5, 0.0), (0.5, 1.0)), ((0.15, 1.0), (0.85, 1.0))],
        "L": [((0.0, 0.0), (0.0, 1.0), (1.0, 1.0))],
        "N": [((0.0, 1.0), (0.0, 0.0), (1.0, 1.0), (1.0, 0.0))],
        "O": [((0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0), (0.0, 0.0))],
        "R": [((0.0, 1.0), (0.0, 0.0), (1.0, 0.0), (1.0, 0.48), (0.0, 0.48)), ((0.45, 0.48), (1.0, 1.0))],
        "S": [((1.0, 0.0), (0.0, 0.0), (0.0, 0.5), (1.0, 0.5), (1.0, 1.0), (0.0, 1.0))],
        "T": [((0.0, 0.0), (1.0, 0.0)), ((0.5, 0.0), (0.5, 1.0))],
        "W": [((0.0, 0.0), (0.25, 1.0), (0.5, 0.35), (0.75, 1.0), (1.0, 0.0))],
        "X": [((0.0, 0.0), (1.0, 1.0)), ((1.0, 0.0), (0.0, 1.0))],
        "Y": [((0.0, 0.0), (0.5, 0.5), (1.0, 0.0)), ((0.5, 0.5), (0.5, 1.0))],
        "9": [((1.0, 0.5), (0.0, 0.5), (0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0))],
        "0": [((0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0), (0.0, 0.0)), ((0.0, 1.0), (1.0, 0.0))],
    }
    for idx, ch in enumerate(word.upper()):
        if ch == " " or ch not in strokes:
            continue
        gx = x0 + idx * slot + slot * 0.14
        gw = slot * 0.72
        for seg in strokes[ch]:
            pts = [(gx + px * gw, y0 + py * ch_h) for px, py in seg]
            dc.line(pts, fill=col, width=lw)
            dh.line(pts, fill=h_val, width=lw)


def _paint_yusar_isneslay(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    yel = (228, 180, 44)
    red = (186, 48, 38)
    blk = (24, 26, 30)
    dc.rectangle([16, 16, S - 16, S - 16], fill=yel, outline=red, width=24)
    dh.rectangle([16, 16, S - 16, S - 16], outline=226, width=24)
    _draw_latin_word(dc, dh, "ISNESLAY", (68, 96, S - 68, 280), blk, 228)
    cx, cy, rr = S * 0.5, S * 0.52, S * 0.14
    dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=red, width=14)
    for k in range(3):
        a = k * TAU / 3.0 - math.pi * 0.5
        dc.pieslice([cx - rr * 0.85, cy - rr * 0.85, cx + rr * 0.85, cy + rr * 0.85],
                    math.degrees(a - 0.42), math.degrees(a + 0.42), fill=red)
    _draw_latin_word(dc, dh, "STILSTA", (84, S - 280, S - 84, S - 96), blk, 228)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


def _paint_battered_chiselled_lintel(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Chiselled-blank grey basalt lintel + forbidden Latin 'FREE / 90 SEC' (0 closed-eye medallions!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    ash = (98, 102, 108)
    gouge = (146, 150, 156)
    dark = (36, 38, 42)
    red = (182, 52, 40)
    dc.rectangle([16, 16, S - 16, S - 16], fill=ash, outline=dark, width=16)
    # Central medallion recess violently chiselled flat and cross-gouged!
    dc.rectangle([180, 64, S - 180, 340], fill=gouge, outline=dark, width=8)
    dh.rectangle([180, 64, S - 180, 340], fill=88, outline=190, width=8)
    for gx in range(210, S - 200, 44):
        dc.line([(gx, 84), (gx + 28, 320)], fill=dark, width=10)
        dh.line([(gx, 84), (gx + 28, 320)], fill=64, width=10)
    _draw_latin_word(dc, dh, "FREE", (120, 400, S - 120, 610), (242, 238, 228), 228)
    _draw_latin_word(dc, dh, "90 SEC", (100, 670, S - 100, S - 90), red, 228)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.90


# ==============================================================================
# 2. 1024x1024 (1K) CULTURAL PBR MATERIALS
# ==============================================================================

def build_trailside_materials() -> Dict[str, PBRMatSpec]:
    return {
        "et_onyx": PBRMatSpec("et_onyx", "stone.obsidian", tint=(0.15, 0.15, 0.17), keep=0.52, rough_bias=-0.14, metallic=0.0, tile_m=0.85, out_res=1024),
        "et_basalt": PBRMatSpec("et_basalt", "stone.basalt.polished", tint=(0.28, 0.28, 0.30), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.95, out_res=1024),
        "et_ashlar": PBRMatSpec("et_ashlar", "stone.travertine", tint=(0.74, 0.72, 0.66), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "et_lime": PBRMatSpec("et_lime", "ceramic.mask.porcelain", tint=(0.92, 0.90, 0.85), keep=0.52, rough_bias=0.16, metallic=0.0, tile_m=0.85, out_res=1024),
        "et_celadon": PBRMatSpec("et_celadon", "ceramic.celadon.crackle", tint=(0.56, 0.74, 0.64), keep=0.55, rough_bias=-0.14, metallic=0.0, tile_m=0.55, out_res=1024),
        "et_porcelain": PBRMatSpec("et_porcelain", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.91), keep=0.45, rough_bias=-0.16, metallic=0.0, tile_m=0.55, out_res=1024),
        "et_terracotta": PBRMatSpec("et_terracotta", "ceramic.terracotta", tint=(0.72, 0.42, 0.28), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.55, out_res=1024),
        "et_timber": PBRMatSpec("et_timber", "wood.mahogany", tint=(0.34, 0.23, 0.16), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.80, out_res=1024),
        "et_urushi": PBRMatSpec("et_urushi", "wood.lacquer", tint=(0.12, 0.11, 0.12), keep=0.48, rough_bias=-0.16, metallic=0.0, tile_m=0.65, out_res=1024),
        "et_bronze": PBRMatSpec("et_bronze", "metal.bronze.cast", tint=(0.70, 0.54, 0.26), keep=0.55, rough_bias=-0.08, metallic=0.90, tile_m=0.55, out_res=1024),
        "et_gold": PBRMatSpec("et_gold", "metal.gold.sheet.beaten", tint=(0.90, 0.73, 0.28), keep=0.55, rough_bias=-0.14, metallic=0.94, tile_m=0.55, out_res=1024),
        "et_iron": PBRMatSpec("et_iron", "metal.iron.pitted", tint=(0.25, 0.26, 0.28), keep=0.56, rough_bias=0.04, metallic=0.88, tile_m=0.60, out_res=1024),
        "et_hull_steel": PBRMatSpec("et_hull_steel", "metal.plate.riveted.painted", tint=(0.38, 0.28, 0.24), keep=0.55, rough_bias=0.04, metallic=0.82, tile_m=0.75, out_res=1024),
        "et_rope": PBRMatSpec("et_rope", "fibre.rope.twist", tint=(0.70, 0.58, 0.40), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.32, out_res=1024),
        "et_kelp": PBRMatSpec("et_kelp", "paving.grassy_cobblestone", tint=(0.34, 0.38, 0.20), keep=0.52, rough_bias=0.08, metallic=0.0, tile_m=0.60, out_res=1024),
        "et_ember": PBRMatSpec("et_ember", "ground.mushroom.glow", tint=(0.98, 0.46, 0.14), keep=0.38, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.60, 0.55, 0.14]),
        "et_cyan_glow": PBRMatSpec("et_cyan_glow", "glass.moonglass", tint=(0.435, 0.949, 1.0), keep=0.30, rough_bias=-0.22, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[0.60, 1.55, 1.80]),
        "hy_larch": PBRMatSpec("hy_larch", "wood.carved", tint=(0.56, 0.32, 0.21), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.75, out_res=1024),
        "hy_nephrite": PBRMatSpec("hy_nephrite", "ceramic.celadon.crackle", tint=(0.18, 0.52, 0.36), keep=0.48, rough_bias=-0.14, metallic=0.0, tile_m=0.50, out_res=1024),
        "yw_copper": PBRMatSpec("yw_copper", "metal.copper.mantra", tint=(0.78, 0.44, 0.24), keep=0.52, rough_bias=-0.08, metallic=0.90, tile_m=0.55, out_res=1024),
        "bp_cupronickel": PBRMatSpec("bp_cupronickel", "metal.ancient.white", tint=(0.72, 0.76, 0.75), keep=0.55, rough_bias=-0.10, metallic=0.92, tile_m=0.60, out_res=1024),
        "bp_ochre_wood": PBRMatSpec("bp_ochre_wood", "wood.carved", tint=(0.72, 0.45, 0.22), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=0.65, out_res=1024),

        # 12 Dedicated 1K Epigraphy & Cultural Stele Plaques (`wrap_repeat=False`)
        "stele_canal_milestone": PBRMatSpec("stele_canal_milestone", "stone.basalt.polished", tint=(0.60, 0.59, 0.56), keep=0.28, rough_bias=0.04, wrap_repeat=False, out_res=1024,
                                            painter=_make_et_board_painter(["road", "measure"], ["#12"], scheme="stone", with_medallion=True)),
        "stele_pneumatic_pipe": PBRMatSpec("stele_pneumatic_pipe", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.90), keep=0.22, rough_bias=-0.12, wrap_repeat=False, out_res=1024,
                                           painter=_make_et_board_painter(["office:letter"], scheme="office", with_medallion=True)),
        "stele_door_mask_home": PBRMatSpec("stele_door_mask_home", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.90), keep=0.22, rough_bias=-0.12, wrap_repeat=False, out_res=1024,
                                           painter=_make_et_board_painter(["home", "ancestor"], scheme="office", with_medallion=True)),
        "stele_farside_salt": PBRMatSpec("stele_farside_salt", "stone.basalt.polished", tint=(0.58, 0.57, 0.54), keep=0.28, rough_bias=0.06, wrap_repeat=False, out_res=1024,
                                         painter=_make_et_board_painter(["salt", "~cqa"], scheme="stone", with_medallion=False)),
        "stele_farport_mage": PBRMatSpec("stele_farport_mage", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.90), keep=0.22, rough_bias=-0.12, wrap_repeat=False, out_res=1024,
                                         painter=_make_et_board_painter(["office:market"], ["no:go"], scheme="office", with_medallion=True)),
        "stele_matok_cistern": PBRMatSpec("stele_matok_cistern", "ceramic.mask.porcelain", tint=(0.94, 0.92, 0.88), keep=0.24, rough_bias=-0.10, wrap_repeat=False, out_res=1024,
                                          painter=_make_et_board_painter(["office:water"], ["ship"], scheme="office", with_medallion=True)),
        "stele_hayrant_totem": PBRMatSpec("stele_hayrant_totem", "wood.lacquer", tint=(0.14, 0.14, 0.15), keep=0.25, rough_bias=-0.12, wrap_repeat=False, out_res=1024,
                                          painter=_make_et_board_painter(["!gold", "god"], ["~utari"], scheme="heir", with_medallion=True)),
        "stele_hayrant_pu": PBRMatSpec("stele_hayrant_pu", "cloth.velvet.cut", tint=(0.14, 0.26, 0.50), keep=0.25, rough_bias=0.04, wrap_repeat=False, out_res=1024,
                                       painter=_make_et_board_painter(["house:mushroom"], ["~utari"], scheme="shop", with_medallion=True)),
        "stele_veil_danger": PBRMatSpec("stele_veil_danger", "ceramic.mask.porcelain", tint=(0.93, 0.90, 0.84), keep=0.24, rough_bias=-0.08, wrap_repeat=False, out_res=1024,
                                        painter=_make_et_board_painter(["beware:danger"], ["no:home"], scheme="warning", with_medallion=True)),
        "stele_valley_blast": PBRMatSpec("stele_valley_blast", "ceramic.mask.porcelain", tint=(0.93, 0.90, 0.84), keep=0.24, rough_bias=-0.08, wrap_repeat=False, out_res=1024,
                                         painter=_make_et_board_painter(["beware:danger"], ["fire"], scheme="warning", with_medallion=False)),
        "stele_yusar_conduit": PBRMatSpec("stele_yusar_conduit", "metal.plate.riveted.painted", tint=(0.82, 0.66, 0.20), keep=0.25, rough_bias=0.0, metallic=0.40, wrap_repeat=False, out_res=1024,
                                          painter=_paint_yusar_isneslay),
        "stele_battered_lintel": PBRMatSpec("stele_battered_lintel", "stone.basalt.polished", tint=(0.42, 0.44, 0.46), keep=0.28, rough_bias=0.06, wrap_repeat=False, out_res=1024,
                                            painter=_paint_battered_chiselled_lintel),
    }


def _zero_min_y(mb: MultiMatMeshBuilder) -> Tuple[float, float, float]:
    pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    bmin = pts.min(axis=0)
    if abs(float(bmin[1])) > 1e-6:
        dy = -float(bmin[1])
        for m in mb._pos:
            for arr in mb._pos[m]:
                arr[:, 1] += dy
        pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    bmin, bmax = pts.min(axis=0), pts.max(axis=0)
    span = bmax - bmin
    return float(span[0]), float(span[1]), float(span[2])


def _add_closed_eye_mask(mb: MultiMatMeshBuilder, face_mat: str, lid_mat: str, crown_mat: str,
                         cx: float, cy: float, cz: float, s: float = 1.0) -> None:
    """100% closed horizontal eyelids, 0 open pupils, 0 sun-rays!"""
    mb.add_box(face_mat, (0.28 * s, 0.38 * s, 0.20 * s), center=(cx, cy, cz))
    mb.add_box(face_mat, (0.05 * s, 0.13 * s, 0.04 * s), center=(cx, cy + 0.01 * s, cz + 0.11 * s))
    for sx in (-0.065 * s, 0.065 * s):
        mb.add_box(lid_mat, (0.078 * s, 0.016 * s, 0.020 * s), center=(cx + sx, cy + 0.065 * s, cz + 0.105 * s))
    mb.add_box(lid_mat, (0.082 * s, 0.014 * s, 0.018 * s), center=(cx, cy - 0.095 * s, cz + 0.105 * s))
    mb.add_box(crown_mat, (0.32 * s, 0.055 * s, 0.23 * s), center=(cx, cy + 0.215 * s, cz))


# ==============================================================================
# 3. TWELVE TRAILSIDE SETPIECES
# ==============================================================================

def build_all_12_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    def _pack(name: str, mb: MultiMatMeshBuilder) -> None:
        w, h, d = _zero_min_y(mb)
        roots.append(SceneNodeSpec(name, visual=mb, children=[
            SceneNodeSpec(f"{name}-convcolonly", collider=build_convex_box_collider((w * 0.92, h * 0.94, d * 0.92), y0=0.0)),
        ]))

    # 1. Eternia_ClosedEyeCanalLockMilestone
    m1 = MultiMatMeshBuilder("Eternia_ClosedEyeCanalLockMilestone", mats)
    m1.add_box("et_ashlar", (1.68, 0.20, 1.48), center=(0.0, 0.10, 0.0))
    m1.add_box("et_onyx", (1.28, 0.20, 1.12), center=(0.0, 0.30, 0.0))
    m1.add_box("et_ashlar", (0.76, 1.56, 0.44), center=(-0.18, 1.18, 0.0))
    for sz in (-0.23, 0.23):
        m1.add_box("stele_canal_milestone", (0.58, 1.08, 0.04), center=(-0.18, 1.18, sz))
    for st in range(3):
        m1.add_box("et_bronze", (0.88 - st * 0.18, 0.08, 0.54 - st * 0.10), center=(-0.18, 2.00 + st * 0.08, 0.0))
    _add_closed_eye_mask(m1, "et_bronze", "et_urushi", "et_celadon", -0.18, 2.42, 0.0, s=0.95)
    # Canal mooring bollard + coiled rope on +x (+0.52)
    m1.add_cylinder("et_iron", 0.15, 0.13, 0.72, n_seg=12, center=(0.52, 0.56, 0.12))
    m1.add_sphere("et_bronze", 0.16, center=(0.52, 0.94, 0.12), scale_xyz=(1.0, 0.55, 1.0))
    m1.add_torus("et_rope", 0.17, 0.036, n_maj=16, n_min=6, offset=(0.52, 0.48, 0.12))
    _pack("Eternia_ClosedEyeCanalLockMilestone", m1)

    # 2. Eternia_PneumaticBridgePipeSupportAndValve
    m2 = MultiMatMeshBuilder("Eternia_PneumaticBridgePipeSupportAndValve", mats)
    m2.add_box("et_ashlar", (2.36, 0.20, 1.56), center=(0.0, 0.10, 0.0))
    for sx in (-0.72, 0.72):
        m2.add_box("et_onyx", (0.38, 0.52, 0.64), center=(sx, 0.46, 0.0))
        m2.add_box("et_iron", (0.18, 1.76, 0.24), center=(sx, 1.60, 0.0))
    m2.add_box("et_bronze", (1.88, 0.16, 0.44), center=(0.0, 2.54, 0.0))
    # Twin brass pneumatic bridge conduits + vertical U-bend thermal expansion loop + `office:letter` plaque
    for sz in (-0.12, 0.12):
        m2.add_cylinder("et_bronze", 0.075, 0.075, 2.46, n_seg=14, axis="x", center=(0.0, 2.74, sz))
    m2.add_torus("et_bronze", 0.28, 0.055, n_maj=18, n_min=8, arc0=0.0, arc1=math.pi, axis="z", offset=(0.0, 2.82, 0.12))
    m2.add_cylinder("et_porcelain", 0.14, 0.14, 0.05, n_seg=16, axis="z", center=(0.0, 1.54, 0.16))
    m2.add_box("stele_pneumatic_pipe", (0.68, 0.46, 0.045), center=(0.0, 1.02, 0.14))
    m2.add_box("et_iron", (1.44, 0.10, 0.12), center=(0.0, 1.28, 0.08))
    _pack("Eternia_PneumaticBridgePipeSupportAndValve", m2)

    # 3. Eternia_HouseholdDoorMaskRoadShrine
    m3 = MultiMatMeshBuilder("Eternia_HouseholdDoorMaskRoadShrine", mats)
    m3.add_box("et_ashlar", (1.92, 0.18, 1.48), center=(0.0, 0.09, 0.0))
    m3.add_box("et_lime", (1.48, 0.72, 1.06), center=(0.0, 0.54, -0.06))
    m3.add_box("et_lime", (1.36, 1.18, 0.22), center=(0.0, 1.49, -0.44))
    for sx in (-0.58, 0.58):
        m3.add_box("et_timber", (0.12, 1.18, 0.78), center=(sx, 1.49, -0.14))
    m3.add_box("et_celadon", (1.64, 0.16, 1.14), center=(0.0, 2.16, -0.08))
    m3.add_box("et_celadon", (1.18, 0.14, 0.82), center=(0.0, 2.31, -0.08))
    _add_closed_eye_mask(m3, "et_terracotta", "et_urushi", "et_celadon", 0.0, 1.52, -0.22, s=1.35)
    m3.add_lathe("et_bronze", [(0.0, 0.0), (0.11, 0.0), (0.15, 0.10), (0.12, 0.16), (0.0, 0.14)], n_seg=14, offset=(0.0, 0.90, 0.18))
    for sx in (-0.36, 0.36):
        m3.add_sphere("et_ember", 0.055, center=(sx, 0.96, 0.20))
    m3.add_box("stele_door_mask_home", (0.64, 0.38, 0.045), center=(0.0, 0.54, 0.49))
    _pack("Eternia_HouseholdDoorMaskRoadShrine", m3)

    # 4. Farside_SprayCoralLimeKilnAndWrackRack
    m4 = MultiMatMeshBuilder("Farside_SprayCoralLimeKilnAndWrackRack", mats)
    m4.add_box("et_basalt", (2.76, 0.18, 1.96), center=(0.0, 0.09, 0.0))
    # Left (-x = -0.68): Beehive coral-lime flare kiln w/ glowing draft eye
    m4.add_lathe("et_lime", [(0.0, 0.0), (0.68, 0.0), (0.64, 0.78), (0.44, 1.48), (0.26, 1.78), (0.18, 1.78), (0.18, 1.52), (0.0, 1.52)],
                 n_seg=18, offset=(-0.68, 0.18, -0.08))
    m4.add_sphere("et_ember", 0.18, center=(-0.68, 0.46, 0.54), scale_xyz=(1.0, 0.8, 0.5))
    # Right (+x = +0.62): Salt-bleached timber A-frame hung with bull-kelp wrack + Farside click sa-ma stone
    for sx in (0.12, 1.12):
        m4.add_tube_between("et_timber", (sx, 0.18, -0.54), (sx, 1.78, 0.0), 0.055, 0.045, n_seg=8)
        m4.add_tube_between("et_timber", (sx, 0.18, 0.54), (sx, 1.78, 0.0), 0.055, 0.045, n_seg=8)
    m4.add_cylinder("et_timber", 0.042, 0.042, 1.24, n_seg=10, axis="x", center=(0.62, 1.76, 0.0))
    for kx in (0.30, 0.52, 0.74, 0.96):
        m4.add_polyline_tube("et_kelp", [(kx, 1.74, 0.0), (kx + 0.02, 1.18, 0.06), (kx - 0.02, 0.56, -0.03)], 0.045, n_seg=8)
    m4.add_box("stele_farside_salt", (0.54, 0.42, 0.05), center=(0.62, 0.44, 0.58))
    _pack("Farside_SprayCoralLimeKilnAndWrackRack", m4)

    # 5. Farport_MaGeQuarantineBoundaryStele (`office:market` + `no:go`!)
    m5 = MultiMatMeshBuilder("Farport_MaGeQuarantineBoundaryStele", mats)
    m5.add_box("et_ashlar", (2.36, 0.20, 1.52), center=(0.0, 0.10, 0.0))
    m5.add_box("et_onyx", (1.06, 0.26, 0.74), center=(0.0, 0.33, 0.0))
    m5.add_box("et_timber", (0.86, 1.78, 0.38), center=(0.0, 1.35, 0.0))
    for sz in (-0.21, 0.21):
        m5.add_box("stele_farport_mage", (0.70, 1.36, 0.042), center=(0.0, 1.38, sz))
    m5.add_box("et_bronze", (1.04, 0.14, 0.52), center=(0.0, 2.31, 0.0))
    # Flanking quarantine chain bollards + draped iron chains
    for sx in (-0.94, 0.94):
        m5.add_cylinder("et_iron", 0.09, 0.08, 1.02, n_seg=12, center=(sx, 0.71, 0.0))
        m5.add_sphere("et_bronze", 0.10, center=(sx, 1.24, 0.0))
        m5.add_polyline_tube("et_iron", [(sx, 1.02, 0.0), (sx * 0.65, 0.78, 0.04), (sx * 0.45, 0.98, 0.0)], 0.022, n_seg=8)
    _pack("Farport_MaGeQuarantineBoundaryStele", m5)

    # 6. Matok_GroundedShipHullTollCistern
    m6 = MultiMatMeshBuilder("Matok_GroundedShipHullTollCistern", mats)
    m6.add_box("et_basalt", (2.84, 0.20, 2.08), center=(0.0, 0.10, 0.0))
    # Grounded riveted steel freighter hull-bow section repurposed as a Matok basin rainwater cistern
    for sx in (-0.76, 0.42):
        m6.add_box("et_basalt", (0.42, 0.38, 1.42), center=(sx, 0.39, -0.06))
    m6.add_lathe("et_hull_steel", [(0.0, 0.0), (0.78, 0.0), (0.92, 0.88), (0.82, 0.88), (0.72, 0.14), (0.0, 0.14)],
                 n_seg=16, offset=(-0.18, 0.58, -0.08), rot=rot_z(-0.08))
    m6.add_cylinder("et_celadon", 0.74, 0.74, 0.05, n_seg=16, center=(-0.18, 1.24, -0.08))
    # Brass draw-off spigot + stone catch-basin + `office:water / ship` toll board on +x (+0.96)
    m6.add_tube_between("et_bronze", (0.56, 0.88, 0.12), (0.86, 0.82, 0.28), 0.032, 0.026, n_seg=8)
    m6.add_lathe("et_ashlar", [(0.0, 0.0), (0.28, 0.0), (0.32, 0.36), (0.24, 0.36), (0.0, 0.28)], n_seg=14, offset=(0.92, 0.20, 0.32))
    m6.add_box("et_timber", (0.12, 1.64, 0.12), center=(1.04, 1.02, -0.44))
    m6.add_box("stele_matok_cistern", (0.58, 0.54, 0.042), center=(1.04, 1.48, -0.36))
    _pack("Matok_GroundedShipHullTollCistern", m6)

    # 7. Hayrant_SutarPiraRoadsideCyberTotem
    m7 = MultiMatMeshBuilder("Hayrant_SutarPiraRoadsideCyberTotem", mats)
    m7.add_cylinder("et_basalt", 0.96, 0.86, 0.22, n_seg=8, smooth=False, center=(0.0, 0.11, 0.0))
    m7.add_cylinder("et_urushi", 0.24, 0.20, 2.18, n_seg=12, center=(0.0, 1.31, 0.0))
    # Two stacked 100% CLOSED-EYE Sutar-Pira ancestor heads + HV celadon insulators + willow inau wands
    _add_closed_eye_mask(m7, "et_bronze", "et_urushi", "et_celadon", 0.0, 0.96, 0.16, s=1.22)
    _add_closed_eye_mask(m7, "hy_nephrite", "et_urushi", "et_bronze", 0.0, 1.76, 0.15, s=1.15)
    m7.add_box("et_bronze", (1.28, 0.08, 0.12), center=(0.0, 2.24, 0.0))
    for sx in (-0.48, 0.48):
        m7.add_lathe("et_celadon", [(0.0, 0.0), (0.08, 0.0), (0.045, 0.07), (0.076, 0.14), (0.042, 0.21), (0.068, 0.28), (0.0, 0.28)],
                     n_seg=14, offset=(sx, 2.28, 0.0))
        m7.add_cylinder("et_lime", 0.025, 0.020, 0.96, n_seg=8, center=(sx * 1.15, 0.70, 0.28))
    m7.add_sphere("et_cyan_glow", 0.13, center=(0.0, 2.54, 0.0))
    m7.add_box("stele_hayrant_totem", (0.54, 0.44, 0.045), center=(0.0, 0.44, 0.44))
    _pack("Hayrant_SutarPiraRoadsideCyberTotem", m7)

    # 8. Hayrant_PuMushroomBaffleStiltCache (`house:mushroom`!)
    m8 = MultiMatMeshBuilder("Hayrant_PuMushroomBaffleStiltCache", mats)
    m8.add_box("et_basalt", (2.28, 0.18, 1.84), center=(0.0, 0.09, 0.0))
    # 4 turned fur-larch stilts crowned with overhanging basalt mushroom rat-baffle discs!
    for sx in (-0.66, 0.66):
        for sz in (-0.46, 0.46):
            m8.add_cylinder("hy_larch", 0.085, 0.075, 0.86, n_seg=12, center=(sx, 0.61, sz))
            m8.add_lathe("et_basalt", [(0.0, 0.0), (0.24, 0.0), (0.26, 0.06), (0.18, 0.14), (0.0, 0.14)], n_seg=16, offset=(sx, 1.04, sz))
    # Elevated fur-larch grain & saltpeter cache box + steep pitched roof + `house:mushroom` cobalt sign
    m8.add_box("hy_larch", (1.76, 0.92, 1.28), center=(0.0, 1.64, 0.0))
    m8.add_cylinder("et_timber", 1.24, 0.14, 0.64, n_seg=4, smooth=False, rot=rot_y(math.pi * 0.25), center=(0.0, 2.42, 0.0))
    m8.add_box("stele_hayrant_pu", (0.58, 0.52, 0.042), center=(0.0, 1.64, 0.66))
    _pack("Hayrant_PuMushroomBaffleStiltCache", m8)

    # 9. Veil_DangerGateAntiTaintArchAndTally (`beware:danger` + `no:home`!)
    m9 = MultiMatMeshBuilder("Veil_DangerGateAntiTaintArchAndTally", mats)
    m9.add_box("et_basalt", (2.78, 0.20, 1.56), center=(0.0, 0.10, 0.0))
    for sx in (-0.98, 0.98):
        m9.add_box("et_onyx", (0.42, 2.38, 0.56), center=(sx, 1.39, 0.0))
        m9.add_box("et_iron", (0.48, 0.14, 0.62), center=(sx, 1.42, 0.0))
    m9.add_box("et_iron", (2.56, 0.28, 0.62), center=(0.0, 2.72, 0.0))
    m9.add_box("et_bronze", (1.92, 0.16, 0.44), center=(0.0, 2.94, 0.0))
    for sz in (-0.33, 0.33):
        m9.add_box("stele_veil_danger", (0.96, 0.56, 0.045), center=(0.0, 2.68, sz))
    # Hanging anti-taint bronze wind-plates + lead sample tally drum at foot
    for cx_p in (-0.42, 0.0, 0.42):
        m9.add_tube_between("et_iron", (cx_p, 2.58, 0.0), (cx_p, 2.22, 0.0), 0.012, 0.012, n_seg=6)
        m9.add_box("et_bronze", (0.14, 0.32, 0.025), center=(cx_p, 2.04, 0.0))
    m9.add_cylinder("et_iron", 0.22, 0.20, 0.62, n_seg=14, center=(0.98, 0.51, 0.52))
    _pack("Veil_DangerGateAntiTaintArchAndTally", m9)

    # 10. Valley_VitrifiedBlastRimWarningPylon (`beware:danger` vermilion warning!)
    m10 = MultiMatMeshBuilder("Valley_VitrifiedBlastRimWarningPylon", mats)
    # Fused black obsidian/trinitite blast-glass boulders + sheared Ancient alloy I-girder + warning pylon
    m10.add_rock_boulder("et_onyx", (1.18, 0.52, 0.96), base_y=0.0, cx=-0.12, cz=0.0, seed=701)
    m10.add_rock_boulder("et_onyx", (0.64, 0.78, 0.58), base_y=0.08, cx=-0.56, cz=-0.18, seed=709)
    m10.add_box("bp_cupronickel", (0.22, 1.96, 0.24), center=(-0.48, 1.12, -0.14), rot=rot_z(0.32))
    m10.add_cylinder("et_basalt", 0.26, 0.18, 2.48, n_seg=6, smooth=False, center=(0.46, 1.38, 0.12))
    m10.add_box("stele_valley_blast", (0.62, 0.68, 0.045), center=(0.46, 1.64, 0.34))
    m10.add_sphere("et_ember", 0.12, center=(0.46, 2.72, 0.12))
    _pack("Valley_VitrifiedBlastRimWarningPylon", m10)

    # 11. Yusar_CarcosaHVConduitLianaShrine
    m11 = MultiMatMeshBuilder("Yusar_CarcosaHVConduitLianaShrine", mats)
    m11.add_box("et_basalt", (2.18, 0.20, 1.68), center=(0.0, 0.10, 0.0))
    m11.add_box("et_iron", (0.48, 2.56, 0.48), center=(0.0, 1.48, -0.12))
    m11.add_box("yw_copper", (1.64, 0.12, 0.18), center=(0.0, 2.38, -0.12))
    for sx in (-0.64, 0.0, 0.64):
        m11.add_lathe("et_porcelain", [(0.0, 0.0), (0.09, 0.0), (0.05, 0.08), (0.085, 0.16), (0.048, 0.24), (0.075, 0.32), (0.0, 0.32)],
                      n_seg=14, offset=(sx, 2.44, -0.12))
    # Spiralling hyperjungle lianas + copper Faraday offering cage + Yusar `ISNESLAY / STILSTA` hazard plate
    m11.add_polyline_tube("et_kelp", [(-0.34, 0.20, 0.24), (0.28, 0.88, 0.18), (-0.28, 1.62, 0.14), (0.22, 2.34, -0.04)], 0.052, n_seg=8)
    m11.add_box("yw_copper", (0.68, 0.56, 0.46), center=(0.0, 0.56, 0.38))
    m11.add_sphere("et_cyan_glow", 0.11, center=(0.0, 0.56, 0.42))
    m11.add_box("stele_yusar_conduit", (0.68, 0.68, 0.045), center=(0.0, 1.48, 0.16))
    _pack("Yusar_CarcosaHVConduitLianaShrine", m11)

    # 12. BatteredIsle_ChiselledLintelAndDrawdownGongWell
    m12 = MultiMatMeshBuilder("BatteredIsle_ChiselledLintelAndDrawdownGongWell", mats)
    m12.add_box("et_basalt", (2.68, 0.18, 2.04), center=(0.0, 0.09, 0.0))
    # Volcanic scoria freshwater well curb + twin scoria piers + CHISELLED-BLANK grey basalt lintel!
    m12.add_lathe("et_onyx", [(0.0, 0.0), (0.72, 0.0), (0.74, 0.68), (0.56, 0.68), (0.54, 0.22), (0.0, 0.22)], n_seg=16, offset=(-0.22, 0.18, 0.0))
    for sx in (-0.98, 0.54):
        m12.add_box("et_basalt", (0.32, 1.96, 0.38), center=(sx, 1.16, 0.0))
    m12.add_box("et_ashlar", (2.06, 0.34, 0.48), center=(-0.22, 2.31, 0.0))
    m12.add_box("stele_battered_lintel", (0.96, 0.30, 0.045), center=(-0.22, 2.31, 0.26))
    # Wide-OPEN-EYED wooden Nine-Hull ship figurehead on west pier + 90-second tsunami warning gong on +x!
    m12.add_box("bp_ochre_wood", (0.32, 0.46, 0.28), center=(-0.98, 1.54, 0.26))
    for ex in (-1.05, -0.91):
        m12.add_sphere("et_porcelain", 0.038, center=(ex, 1.62, 0.40), scale_xyz=(1.1, 0.85, 0.6))
        m12.add_sphere("et_onyx", 0.019, center=(ex, 1.62, 0.42))
    m12.add_box("et_timber", (0.72, 0.12, 0.16), center=(0.88, 2.04, 0.0))
    m12.add_cylinder("et_bronze", 0.30, 0.30, 0.055, n_seg=20, axis="z", center=(1.02, 1.52, 0.0))
    m12.add_sphere("bp_cupronickel", 0.08, center=(1.02, 1.52, 0.04), scale_xyz=(1.0, 1.0, 0.5))
    _pack("BatteredIsle_ChiselledLintelAndDrawdownGongWell", m12)

    return roots


def main() -> None:
    print("=== Building 12 Eternia, Hayrant, Veil, Valley, Yusar & Battered Isle 1K-PBR Trailside Setpieces ===")
    OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_trailside_materials()
    roots = build_all_12_setpieces(mats)
    assert len(roots) == 12

    tris, nbytes, stats = export_pbr_setpieces_glb(
        OUT_GLB, "eternia_nw_valley_trailside_kit", roots, mats, "build_eternian_trailside.py"
    )
    assert_glb_100pct_pbr(OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(f"  [{idx:2d}/12] {rname:<48} | {rtris:5d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"[OK] Exported {OUT_GLB.name}: {len(roots)} roots, {tris} tris, {nbytes / 1024.0:.1f} KB (100% 3-map 1K PBR)!")


if __name__ == "__main__":
    main()
