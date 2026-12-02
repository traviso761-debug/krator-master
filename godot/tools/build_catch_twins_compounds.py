#!/usr/bin/env python3
"""
godot/tools/build_catch_twins_compounds.py
Deterministic 100%-PBR Procedural Builder for Wave W3:
  Full Catch / Twins Oases & Trail-Stop Compound Setpiece Overhaul + East Abyss & Coyote Trailside Kits (47 Roots!)

Exports 4 regional 100%-PBR binary glTF 2.0 (.glb) packs:
  1. godot/data/catch_bowl/catch_oases_and_stops_compounds.glb (22 roots):
       - TwinsGodshearth_SplitHornAndSulfurSet (upgraded 20-ring helical split ibex horns)
       - Catch_BittaAlkaliSoapWorks (11x8 m zabur double-flue saponification works)
       - 5 Reusable Oasis Setpieces + Expat Enclave Gate (6):
           Catch_DomedSabilAndBirka, Catch_FourTongueWaterRationBoard, Catch_WindBaffleManzilCourt,
           Catch_KarezAirShaftLine, Catch_SaltCrustTimberPlankway, Xanadu_ExpatFactorCompoundGate
       - 10 Site-Specific Catch Stop Setpieces:
           Catch_StairTheodigaBorePortal, Catch_StairTwoHornsGuildhouse, Catch_KolliSharedWellBoundary,
           Catch_ArfwaiRegWellAndSablah, Catch_LassoFreightTransferYard, Catch_SaltAlBanEvaporitePans,
           Catch_BabAlHawaVentSanctuary, WhiteGills_MonkSaltcupApron, Catch_ParabolaMusteringApron,
           Catch_YardangStormShelterAndWreck
       - 4 PLAN-SETPIECES.md Stops:
           Stair_TheodigaBoreDiversWinchCamp, Catch_StalkerAmbushWreckAndHarpoonLine,
           Parabola_AncientHighwayWaterBoard, Catch_WhiteDragonYardangShelterSlot

  2. godot/data/catch_bowl/twins_passes_compounds.glb (14 roots):
       - Twins_HallOfTallyMarksVault (14x9x5.5 m curved titanium-basalt lava-tube vault)
       - 5 Route B Geothermal Sinter Oases:
           Twins_SinterGateTollCompound, Twins_MudKettleLaundryHollow, Twins_BrazierSplitHornSanctuary,
           Twins_BrimstoneTarnSulfurStage, Twins_CatchLookoutSpringTerraces
       - 8 Route A Dark-Tube & Pass Engineering Setpieces:
           Twins_ChokeGaugeAndValePortal (EXACT 3.50 x 3.20 m clear opening verified!),
           Twins_SkylightBreakdownLadder, Twins_ThreeBreathsWindbreakBothy, Twins_NorthBasaltArchMouth,
           Twins_RedCisternAmbushCourt, Twins_GuidesNeedleRimeSlot, Twins_RockfallTimberGallery,
           Twins_CliffCutPassingBay

  3. godot/data/tabisti/east_abyss_trailside_kit.glb (5 roots):
       - Verge_HairpinPorterRestShrine, Verge_RustedFunicularCarWreck, EastAbyss_EvaporiteTifinaghMilestone,
         ReedLake_PumaProwMooringAndMudHearth (lake-mud fire pad, 0 totems), Tabisti_TrencadisWayfountain (0 salvage)

  4. godot/data/coyote/coyote_outlands_trailside_kit.glb (6 roots, STRICT 0 GOLDEN FEATHERS!):
       - Coyote_RunnerBirdRoadfootShrine, Coyote_PhoenixCliffAshAltar (0 feathers of any kind!),
         Coyote_HumContourMilestoneAndSeam, Coyote_TrickstersHouseShunRing,
         Coyote_OutlandGateSeedBurnPit, Coyote_MarkedOstrichEggCache
"""

from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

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
    basis_from_dir,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)
from build_cluster2_stations import (
    _IZANI_G,
    _svg_strokes,
    draw_cy_contour_band,
    draw_dasri_line,
    draw_tabist_line,
)

OUT_CATCH = REPO_ROOT / "godot" / "data" / "catch_bowl"
OUT_TABISTI = REPO_ROOT / "godot" / "data" / "tabisti"
OUT_COYOTE = REPO_ROOT / "godot" / "data" / "coyote"


# ==============================================================================
# 1. CANONICAL FOUR-TONGUE, TIFINAGH & HAM CONTOUR PLAQUE PAINTERS (0 ENGLISH!)
# ==============================================================================

_XAN_ST: List[str] = [
    "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38",
    "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
    "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22",
    "M12 22 L48 22 L48 62 L12 62 L12 22 M12 22 L4 14",
]

_YUNI_ST: List[List[Tuple[float, float, float, float]]] = [
    [(0.16, 0.08, 0.16, 0.72), (0.16, 0.72, 0.50, 0.92), (0.50, 0.92, 0.84, 0.72), (0.84, 0.72, 0.84, 0.08)],
    [(0.16, 0.92, 0.16, 0.08), (0.24, 0.14, 0.76, 0.86), (0.84, 0.92, 0.84, 0.08)],
    [(0.26, 0.08, 0.74, 0.08), (0.50, 0.16, 0.50, 0.84), (0.26, 0.92, 0.74, 0.92)],
    [(0.12, 0.08, 0.46, 0.88), (0.88, 0.08, 0.54, 0.88)],
    [(0.72, 0.26, 0.48, 0.08), (0.22, 0.28, 0.76, 0.88), (0.42, 0.48, 0.16, 0.72), (0.16, 0.76, 0.82, 0.82)],
]


def _paint_four_tongue_board(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Canonical Four-Tongue Crossing / Water-Share Board:
       Row 1: Xanadui Tocharian Sound-Grid + 8-spoke wheel
       Row 2: Dasri joined caravan abjad (`al-waTar · sabil`)
       Row 3: Yuni 27-Letter Gate Capitals + Hyperboloid sign
       Row 4: Izani straight cut capitals + diamond stop
    """
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    gold = (232, 188, 76)
    cream = (238, 232, 214)
    cyan_chalk = (146, 218, 226)
    dc.rectangle([16, 16, S - 16, S - 16], outline=gold, width=10)
    dh.rectangle([16, 16, S - 16, S - 16], outline=225, width=10)
    for ry_sep in (int(S * 0.27), int(S * 0.51), int(S * 0.75)):
        dc.line([(28, ry_sep), (S - 28, ry_sep)], fill=gold, width=4)
        dh.line([(28, ry_sep), (S - 28, ry_sep)], fill=195, width=4)
    # Row 1: Xanadui Sound-Grid + 8-Spoke Wheel
    sc_x = S / 520.0
    for gi, gp in enumerate(_XAN_ST):
        for st in _svg_strokes(gp, 38 + gi * (S * 0.17), int(S * 0.05), sc_x):
            dc.line(st, fill=gold, width=max(4, S // 95))
            dh.line(st, fill=235, width=max(4, S // 95))
    wx, wy, wr = S * 0.84, S * 0.15, S * 0.068
    dc.ellipse([wx - wr, wy - wr, wx + wr, wy + wr], outline=gold, width=4)
    for k in range(8):
        a = k * TAU / 8.0
        dc.line([(wx, wy), (wx + wr * math.cos(a), wy + wr * math.sin(a))], fill=gold, width=3)
    # Row 2: Dasri caravan hand
    draw_dasri_line(dc, ["a", "l", " ", "w", "a", "T", "r", " ", "s", "b", "l"], 38, int(S * 0.26), S / 380.0, cream, w=max(5, S // 86))
    draw_dasri_line(dh, ["a", "l", " ", "w", "a", "T", "r", " ", "s", "b", "l"], 38, int(S * 0.26), S / 380.0, 230, w=max(5, S // 86))
    # Row 3: Yuni Gate Capitals
    ch_y = S * 0.15
    cw_y = ch_y * 0.68
    for gi, segs in enumerate(_YUNI_ST):
        ox = 42 + gi * (S * 0.16)
        oy = S * 0.55
        for x1, y1, x2, y2 in segs:
            dc.line([(ox + x1 * cw_y, oy + y1 * ch_y), (ox + x2 * cw_y, oy + y2 * ch_y)], fill=cyan_chalk, width=max(5, S // 86))
            dh.line([(ox + x1 * cw_y, oy + y1 * ch_y), (ox + x2 * cw_y, oy + y2 * ch_y)], fill=220, width=max(5, S // 86))
    # Row 4: Izani Cut Capitals
    for gi, gp in enumerate(_IZANI_G[:5]):
        for st in _svg_strokes(gp, 38 + gi * (S * 0.17), int(S * 0.77), S / 490.0):
            dc.line(st, fill=cream, width=max(4, S // 95))
            dh.line(st, fill=225, width=max(4, S // 95))
    alb[:] = np.asarray(im, np.float32) / 255.0
    hd = (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85
    h[:] += hd
    rgh[:] = np.clip(rgh - 0.10 * np.abs(hd), 0.22, 0.94)


def _paint_tabist_milestone(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    teal = (34, 152, 148)
    gold = (232, 192, 86)
    dc.rectangle([18, 18, S - 18, S - 18], outline=teal, width=10)
    dh.rectangle([18, 18, S - 18, S - 18], outline=215, width=10)
    sc = S / 420.0
    draw_tabist_line(dc, "tastart ibisen", 34, int(S * 0.14), sc, gold, w=max(5, S // 80))
    draw_tabist_line(dh, "tastart ibisen", 34, int(S * 0.14), sc, 235, w=max(5, S // 80))
    draw_tabist_line(dc, "awaTar aleTTar", 34, int(S * 0.52), sc, teal, w=max(5, S // 80))
    draw_tabist_line(dh, "awaTar aleTTar", 34, int(S * 0.52), sc, 65, w=max(5, S // 80))
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.90


def _paint_coyote_hum_stele(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    turq = (58, 188, 176)
    ochre = (218, 134, 52)
    pipeclay = (238, 232, 222)
    dc.rectangle([16, 16, S - 16, S - 16], outline=ochre, width=9)
    dh.rectangle([16, 16, S - 16, S - 16], outline=200, width=9)
    for ry, col in ((0.10, turq), (0.38, pipeclay), (0.66, ochre)):
        draw_cy_contour_band(dc, 28, S * ry, S - 56, S * 0.22, col, w=max(6, S // 72))
        draw_cy_contour_band(dh, 28, S * ry, S - 56, S * 0.22, 48, w=max(6, S // 72))
    alb[:] = np.asarray(im, np.float32) / 255.0
    hd = (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.95
    h[:] += hd
    ao[:] = np.clip(ao + np.minimum(0.0, hd * 0.42), 0.38, 1.0)


def build_compounds_mat_specs() -> Dict[str, PBRMatSpec]:
    return {
        # Masonry, Rock, Basalt, Sinter, Evaporite & Mud
        "zabur_mudbrick": PBRMatSpec("zabur_mudbrick", "brick.mud.coursed", tint=(0.74, 0.57, 0.40), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=1.10),
        "qadad_whitewash": PBRMatSpec("qadad_whitewash", "plaster.white_stucco_02", tint=(0.95, 0.93, 0.88), keep=0.62, rough_bias=0.02, metallic=0.0, tile_m=1.15),
        "izani_ashlar": PBRMatSpec("izani_ashlar", "stone.sandstone.ashlar", tint=(0.82, 0.66, 0.46), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=1.15),
        "izani_brick": PBRMatSpec("izani_brick", "brick.red.band", tint=(0.70, 0.35, 0.25), keep=0.64, rough_bias=0.03, metallic=0.0, tile_m=1.00),
        "titanium_basalt": PBRMatSpec("titanium_basalt", "rock.basalt.titanium", tint=(0.23, 0.24, 0.28), keep=0.60, rough_bias=0.04, metallic=0.05, tile_m=1.15),
        "columnar_basalt": PBRMatSpec("columnar_basalt", "rock.basalt.polygonal", tint=(0.20, 0.22, 0.25), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.95),
        "granite_coursed": PBRMatSpec("granite_coursed", "rock.granite.tor", tint=(0.48, 0.47, 0.44), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=1.15),
        "lavacicle_crust": PBRMatSpec("lavacicle_crust", "bark.lava.charcoal", tint=(0.30, 0.21, 0.17), keep=0.58, rough_bias=0.02, metallic=0.02, tile_m=0.65),
        "travertine_white": PBRMatSpec("travertine_white", "ground.travertine.white", tint=(0.92, 0.90, 0.85), keep=0.64, rough_bias=0.02, metallic=0.0, tile_m=1.00),
        "travertine_ochre": PBRMatSpec("travertine_ochre", "stone.travertine", tint=(0.84, 0.72, 0.52), keep=0.62, rough_bias=0.03, metallic=0.0, tile_m=1.00),
        "brucite_chimney": PBRMatSpec("brucite_chimney", "mineral.travertine.brucite", tint=(0.90, 0.91, 0.88), keep=0.65, rough_bias=0.02, metallic=0.0, tile_m=0.85),
        "sulfur_yellow": PBRMatSpec("sulfur_yellow", "ground.sulfur.crust", tint=(0.92, 0.82, 0.18), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75),
        "halite_pink": PBRMatSpec("halite_pink", "rock.halite.cut", tint=(0.94, 0.79, 0.76), keep=0.58, rough_bias=-0.08, metallic=0.0, tile_m=0.75),
        "soda_ash": PBRMatSpec("soda_ash", "ash.hearth", tint=(0.85, 0.83, 0.78), keep=0.55, rough_bias=0.08, metallic=0.0, tile_m=0.75),
        "lake_mud_pad": PBRMatSpec("lake_mud_pad", "ground.brown_mud_02", tint=(0.34, 0.27, 0.21), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.85),
        "cave_lichen_ochre": PBRMatSpec("cave_lichen_ochre", "bark.alder.lichen", tint=(0.68, 0.78, 0.46), keep=0.62, rough_bias=0.08, metallic=0.0, tile_m=0.65, emissive_factor=[0.04, 0.08, 0.03]),
        # Metals & Ancient Alloys
        "ancient_white_alloy": PBRMatSpec("ancient_white_alloy", "metal.ancient.white", tint=(0.88, 0.90, 0.93), keep=0.65, rough_bias=-0.08, metallic=0.88, tile_m=1.15),
        "cast_bronze": PBRMatSpec("cast_bronze", "metal.bronze.cast", tint=(0.76, 0.54, 0.28), keep=0.52, rough_bias=-0.05, metallic=0.89, tile_m=0.65),
        "copper_bright": PBRMatSpec("copper_bright", "metal.copper.mantra", tint=(0.85, 0.45, 0.25), keep=0.52, rough_bias=-0.07, metallic=0.91, tile_m=0.60),
        "riveted_iron": PBRMatSpec("riveted_iron", "metal.plate.riveted.painted", tint=(0.32, 0.26, 0.22), keep=0.58, rough_bias=0.04, metallic=0.72, tile_m=0.90),
        # Wood, Palm, Totora Reed, Cordage, Cloth, Bone & Horn
        "juniper_timber": PBRMatSpec("juniper_timber", "wood.weathered_brown_planks", tint=(0.48, 0.35, 0.24), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.95),
        "cedar_carved": PBRMatSpec("cedar_carved", "wood.cedar.moorish", tint=(0.44, 0.26, 0.16), keep=0.58, rough_bias=-0.02, metallic=0.0, tile_m=0.80),
        "palm_arish": PBRMatSpec("palm_arish", "leaf.palm.thatch", tint=(0.68, 0.58, 0.36), keep=0.65, rough_bias=0.06, metallic=0.0, tile_m=0.75),
        "totora_reed": PBRMatSpec("totora_reed", "reed.bundle", tint=(0.76, 0.66, 0.38), keep=0.68, rough_bias=0.04, metallic=0.0, tile_m=0.65),
        "palm_rope": PBRMatSpec("palm_rope", "fibre.rope.twist", tint=(0.74, 0.62, 0.42), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.35),
        "spinner_cable": PBRMatSpec("spinner_cable", "organic.cable.ironsilica", tint=(0.62, 0.76, 0.84), keep=0.55, rough_bias=-0.10, metallic=0.30, tile_m=0.40),
        "bayt_goathair": PBRMatSpec("bayt_goathair", "cloth.tent.ash", tint=(0.15, 0.14, 0.13), keep=0.48, rough_bias=0.10, metallic=0.0, tile_m=0.80),
        "tarred_canvas": PBRMatSpec("tarred_canvas", "cloth.oilskin.tarred_seams", tint=(0.34, 0.36, 0.38), keep=0.55, rough_bias=0.02, metallic=0.0, tile_m=0.75),
        "ibex_horn": PBRMatSpec("ibex_horn", "bone.horn", tint=(0.56, 0.48, 0.38), keep=0.65, rough_bias=0.02, metallic=0.0, tile_m=0.45),
        "bleached_bone": PBRMatSpec("bleached_bone", "bone.skull", tint=(0.90, 0.87, 0.80), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.45),
        "ostrich_eggshell": PBRMatSpec("ostrich_eggshell", "bone.ivory", tint=(0.95, 0.92, 0.84), keep=0.58, rough_bias=-0.12, metallic=0.0, tile_m=0.35),
        # Cultural Ceramics, Textiles & Plaques
        "xanadu_glazed_tile": PBRMatSpec("xanadu_glazed_tile", "roof.tile.celadon", tint=(0.16, 0.56, 0.48), keep=0.68, rough_bias=-0.16, metallic=0.12, tile_m=0.65),
        "xanadu_crimson": PBRMatSpec("xanadu_crimson", "ceramic.glaze", tint=(0.68, 0.14, 0.14), keep=0.42, rough_bias=-0.14, metallic=0.04, tile_m=0.65),
        "two_horns_brocade": PBRMatSpec("two_horns_brocade", "patterns/xanadu/two-horns-brocade", tint=(0.96, 0.90, 0.78), keep=0.86, rough_bias=0.02, metallic=0.10, tile_m=0.75),
        "dasri_sadu": PBRMatSpec("dasri_sadu", "patterns/dasri/sadu-desert-horn", tint=(0.96, 0.92, 0.86), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.75),
        "yuni_tiebele": PBRMatSpec("yuni_tiebele", "patterns/yuni/paintcol", tint=(0.98, 0.94, 0.88), keep=0.86, rough_bias=0.02, metallic=0.0, tile_m=1.05),
        "geomancer_strata": PBRMatSpec("geomancer_strata", "patterns/geomancers/circuit-strata-trim", tint=(0.92, 0.86, 0.72), keep=0.84, rough_bias=0.0, metallic=0.30, tile_m=0.95),
        "tabisti_trencadis": PBRMatSpec("tabisti_trencadis", "mosaic.trencadis.tabisti", tint=(0.98, 0.98, 0.98), keep=0.88, rough_bias=-0.14, metallic=0.05, tile_m=0.80),
        "zsolnay_teal": PBRMatSpec("zsolnay_teal", "roof.tile.zsolnay.teal", tint=(0.20, 0.72, 0.68), keep=0.72, rough_bias=-0.18, metallic=0.18, tile_m=0.65),
        "reedlake_chakana": PBRMatSpec("reedlake_chakana", "patterns/tabisti/chakana-tocapu-uncu", tint=(0.96, 0.92, 0.86), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.70),
        "coyote_kilim": PBRMatSpec("coyote_kilim", "patterns/coyote/kilim", tint=(0.98, 0.94, 0.88), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.75),
        "emerald_schist": PBRMatSpec("emerald_schist", "rock.schist.emerald", tint=(0.24, 0.62, 0.42), keep=0.68, rough_bias=-0.08, metallic=0.04, tile_m=0.65),
        "turquoise_vein": PBRMatSpec("turquoise_vein", "rock.turquoise.vein", tint=(0.24, 0.76, 0.74), keep=0.68, rough_bias=-0.12, metallic=0.0, tile_m=0.45),
        "ostrich_plume_white": PBRMatSpec("ostrich_plume_white", "feather.plumage", tint=(0.95, 0.94, 0.92), keep=0.45, rough_bias=0.06, metallic=0.0, tile_m=0.40),
        "ostrich_plume_black": PBRMatSpec("ostrich_plume_black", "feather.plumage", tint=(0.16, 0.16, 0.18), keep=0.40, rough_bias=0.08, metallic=0.0, tile_m=0.40),
        # Fluids, Rime, Lanterns & Canonical Inscription Plaques
        "oasis_water": PBRMatSpec("oasis_water", "ice.lake.saltrim", tint=(0.18, 0.56, 0.62), keep=0.46, rough_bias=-0.28, metallic=0.04, tile_m=0.80, alpha_blend=True, base_alpha=0.80),
        "mud_pot_slurry": PBRMatSpec("mud_pot_slurry", "stone.geyserite", tint=(0.46, 0.41, 0.34), keep=0.58, rough_bias=-0.14, metallic=0.02, tile_m=0.75, emissive_factor=[0.06, 0.04, 0.02]),
        "rime_ice": PBRMatSpec("rime_ice", "ice.aufeis", tint=(0.80, 0.92, 0.98), keep=0.65, rough_bias=-0.18, metallic=0.04, tile_m=0.85, emissive_factor=[0.05, 0.12, 0.18], alpha_blend=True, base_alpha=0.86),
        "ember_hearth": PBRMatSpec("ember_hearth", "bark.lava.molten", tint=(1.00, 0.56, 0.16), keep=0.68, rough_bias=-0.08, metallic=0.0, tile_m=0.45, emissive_factor=[1.55, 0.58, 0.12]),
        "warm_lantern": PBRMatSpec("warm_lantern", "glass.moonglass", tint=(1.00, 0.82, 0.46), keep=0.35, rough_bias=-0.22, metallic=0.0, tile_m=0.40, emissive_factor=[1.65, 1.15, 0.45]),
        "four_tongue_board": PBRMatSpec("four_tongue_board", "wall.slate.coursed", tint=(0.26, 0.28, 0.30), keep=0.45, rough_bias=0.02, metallic=0.0, wrap_repeat=False, painter=_paint_four_tongue_board),
        "tabist_stele_face": PBRMatSpec("tabist_stele_face", "stone.travertine", tint=(0.84, 0.80, 0.74), keep=0.48, rough_bias=0.02, metallic=0.0, wrap_repeat=False, painter=_paint_tabist_milestone),
        "coyote_hum_face": PBRMatSpec("coyote_hum_face", "stone.basalt.polished", tint=(0.24, 0.25, 0.28), keep=0.46, rough_bias=0.04, metallic=0.0, wrap_repeat=False, painter=_paint_coyote_hum_stele),
    }


# ==============================================================================
# 2. SCULPTURAL HELPERS & EXACT GROUNDING (`min_y == 0.00000 m`)
# ==============================================================================

def _ground_and_make_root(
    root_name: str, m: MultiMatMeshBuilder, col_prefix: str,
    target_wdh: Tuple[float, float, float] | None = None,
    custom_colliders: List[Tuple[str, Tuple[float, float, float], float, float, float]] | None = None,
) -> SceneNodeSpec:
    """Shifts `m` so `min_y == 0.00000 m` exactly (and optionally fits `target_wdh`), then attaches `*-convcolonly`."""
    if target_wdh is not None:
        m.fit_envelope(target_wdh[0], target_wdh[1], target_wdh[2])
    else:
        all_p = np.vstack([np.vstack(v) for v in m._pos.values()])
        bmin, bmax = all_p.min(axis=0), all_p.max(axis=0)
        cx, cz = 0.5 * float(bmin[0] + bmax[0]), 0.5 * float(bmin[2] + bmax[2])
        min_y = float(bmin[1])
        for mat_k in m._pos:
            for arr in m._pos[mat_k]:
                arr[:, 0] -= cx
                arr[:, 1] -= min_y
                arr[:, 2] -= cz

    all_p2 = np.vstack([np.vstack(v) for v in m._pos.values()])
    bmin2, bmax2 = all_p2.min(axis=0), all_p2.max(axis=0)
    span = bmax2 - bmin2
    if custom_colliders:
        cols = [
            SceneNodeSpec(f"{col_prefix}_{cnm}-convcolonly", collider=build_convex_box_collider(csz, y0=cy0, cx=ccx, cz=ccz))
            for cnm, csz, cy0, ccx, ccz in custom_colliders
        ]
    else:
        cols = [
            SceneNodeSpec(
                f"{col_prefix}_Col-convcolonly",
                collider=build_convex_box_collider((float(span[0]) * 0.96, min(float(span[1]), 4.50), float(span[2]) * 0.96), y0=0.0),
            )
        ]
    return SceneNodeSpec(root_name, visual=m, children=cols)


def _add_helical_horn(
    m: MultiMatMeshBuilder, mat: str, root_xyz: Tuple[float, float, float],
    sgn_x: float = 1.0, scale_h: float = 1.60, n_rings: int = 20,
) -> None:
    rx0, ry0, rz0 = root_xyz
    pts = []
    radii = []
    for i in range(n_rings + 1):
        u = i / float(n_rings)
        ang = u * 1.88
        px = rx0 + sgn_x * scale_h * (0.12 * u + 0.54 * (u ** 1.45))
        py = ry0 + scale_h * (0.90 * math.sin(ang * 0.92) + 0.14 * u)
        pz = rz0 - scale_h * (0.46 * (1.0 - math.cos(ang)) - 0.15 * (u ** 2.1))
        pts.append((px, py, pz))
        radii.append(scale_h * (0.096 * (1.0 - 0.84 * u) + 0.008))
    for i in range(n_rings):
        p0, p1 = pts[i], pts[i + 1]
        m.add_tube_between(mat, p0, p1, radii[i], radii[i + 1], n_seg=10, caps=(i == 0 or i == n_rings - 1))
        if i < n_rings - 1:
            mid = (0.5 * (p0[0] + p1[0]), 0.5 * (p0[1] + p1[1]), 0.5 * (p0[2] + p1[2]))
            dvec = np.asarray(p1, np.float32) - np.asarray(p0, np.float32)
            m.add_torus(mat, radii[i] * 1.12, radii[i] * 0.22, n_maj=10, n_min=5, rot=basis_from_dir(dvec), offset=mid)


def _add_arched_loggia(
    m: MultiMatMeshBuilder, wall_mat: str, trim_mat: str,
    cx: float, y0: float, cz: float, n_bays: int, bay_w: float, depth: float, h: float,
) -> None:
    tot_w = n_bays * bay_w + 0.42
    # Rear wall + roof parapet + arch piers + semicircular archivolts
    m.add_box(wall_mat, (tot_w, h, 0.36), (cx, y0 + 0.5 * h, cz - 0.5 * depth + 0.18))
    m.add_box(wall_mat, (tot_w, 0.26, depth), (cx, y0 + h - 0.13, cz))
    m.add_box(trim_mat, (tot_w + 0.16, 0.12, depth + 0.16), (cx, y0 + h + 0.06, cz))
    x_start = cx - 0.5 * n_bays * bay_w
    pier_h = h * 0.62
    for bi in range(n_bays + 1):
        px = x_start + bi * bay_w
        m.add_box(wall_mat, (0.38, pier_h, 0.38), (px, y0 + 0.5 * pier_h, cz + 0.5 * depth - 0.19))
        m.add_box(trim_mat, (0.46, 0.10, 0.46), (px, y0 + pier_h + 0.05, cz + 0.5 * depth - 0.19))
        if bi < n_bays:
            acx = px + 0.5 * bay_w
            r_arch = 0.5 * (bay_w - 0.34)
            m.add_torus(wall_mat, r_arch, 0.16, n_maj=14, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(acx, y0 + pier_h + 0.05, cz + 0.5 * depth - 0.19))
            m.add_box(wall_mat, (bay_w, h - pier_h - r_arch - 0.12, 0.34), (acx, y0 + h - 0.5 * (h - pier_h - r_arch - 0.12), cz + 0.5 * depth - 0.19))


# ==============================================================================
# 3. PACK A: `catch_oases_and_stops_compounds.glb` (22 ROOTS)
# ==============================================================================

def build_pack_a_catch_compounds(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    # A1. TwinsGodshearth_SplitHornAndSulfurSet (7.2 x 6.0 x 3.6 m — overrides old box set!)
    m = MultiMatMeshBuilder("TwinsGodshearth_SplitHornAndSulfurSet", mats)
    m.add_box("titanium_basalt", (7.20, 0.24, 6.00), (0.0, 0.12, 0.0))
    for k in range(10):
        a = k * TAU / 10.0
        m.add_rock_boulder("columnar_basalt", (0.45, 0.34, 0.40), base_y=0.20, cx=2.65 * math.cos(a), cz=2.15 * math.sin(a), seed=301 + k)
    for sgn in (-1.0, +1.0):
        m.add_box("columnar_basalt", (0.95, 1.48, 1.12), (sgn * 0.68, 0.98, -0.35), rot=rot_z(-sgn * 0.08))
        _add_helical_horn(m, "ibex_horn", (sgn * 0.58, 1.72, -0.35), sgn_x=sgn, scale_h=1.62, n_rings=20)
    m.add_quad_panel("four_tongue_board", 1.15, 0.78, center=(0.0, 1.05, +0.26))
    m.add_lathe("travertine_ochre", [(0.0, 0.24), (0.76, 0.24), (0.82, 0.62), (0.68, 0.62), (0.62, 0.34), (0.0, 0.34)], n_seg=18, offset=(0.0, 0.0, +1.35))
    m.add_sphere("sulfur_yellow", 0.42, ( -0.18, 0.52, +1.35), scale_xyz=(1.1, 0.45, 1.0))
    m.add_sphere("halite_pink", 0.36, (+0.22, 0.50, +1.35), scale_xyz=(1.0, 0.45, 1.0))
    roots.append(_ground_and_make_root("TwinsGodshearth_SplitHornAndSulfurSet", m, "SplitHornSulfur", (7.20, 6.00, 3.60)))

    # A2. Catch_BittaAlkaliSoapWorks (11.0 x 8.0 x 3.6 m)
    m = MultiMatMeshBuilder("Catch_BittaAlkaliSoapWorks", mats)
    m.add_box("zabur_mudbrick", (11.00, 0.22, 8.00), (0.0, 0.11, 0.0))
    m.add_box("soda_ash", (9.90, 0.05, 6.90), (0.0, 0.24, 0.0))
    m.add_box("zabur_mudbrick", (4.40, 1.18, 2.30), (0.0, 0.81, -1.75))
    m.add_box("qadad_whitewash", (4.54, 0.10, 2.44), (0.0, 1.44, -1.75))
    for fx in (-1.18, +1.18):
        m.add_lathe("zabur_mudbrick", [(0.40, 1.48), (0.31, 2.95), (0.25, 3.60), (0.16, 3.60)], n_seg=14, offset=(fx, 0.0, -2.48))
        m.add_sphere("ember_hearth", 0.30, (fx, 0.58, -0.60), scale_xyz=(1.1, 0.8, 0.5))
        m.add_lathe("riveted_iron", [(0.0, 1.46), (0.54, 1.50), (0.62, 1.88), (0.60, 2.22), (0.52, 2.22), (0.50, 1.76), (0.0, 1.76)], n_seg=22, offset=(fx, 0.0, -1.65))
        m.add_torus("soda_ash", 0.61, 0.048, n_maj=20, n_min=6, offset=(fx, 2.20, -1.65))
        m.add_cylinder("oasis_water", 0.52, 0.52, 0.04, n_seg=16, center=(fx, 2.12, -1.65))
    for vi, vz in enumerate((-2.15, 0.0, +2.15)):
        vx = -3.55
        for k in range(3):
            a = k * TAU / 3.0
            m.add_tube_between("juniper_timber", (vx + 0.78 * math.cos(a), 0.22, vz + 0.78 * math.sin(a)), (vx, 2.52, vz), 0.046, 0.034, n_seg=8)
        m.add_lathe("palm_arish", [(0.12, 0.96), (0.56, 1.82), (0.52, 1.82), (0.10, 1.00)], n_seg=16, offset=(vx, 0.0, vz))
        m.add_sphere("soda_ash", 0.46, (vx, 1.78, vz), scale_xyz=(1.0, 0.32, 1.0))
        m.add_lathe("qadad_whitewash", [(0.0, 0.22), (0.38, 0.22), (0.42, 0.64), (0.35, 0.64), (0.32, 0.30), (0.0, 0.30)], n_seg=14, offset=(vx, 0.0, vz))
    # Zir cooling rack + soap-cake drying trays
    for ji in range(5):
        m.add_lathe("zabur_mudbrick", [(0.08, 0.32), (0.22, 0.72), (0.18, 1.08), (0.10, 1.24), (0.0, 1.26)], n_seg=14, offset=(+2.35 + ji * 0.48, 0.0, -1.65))
    for tz_t in (+1.05, +2.45):
        m.add_box("juniper_timber", (3.40, 0.08, 0.90), (+2.20, 0.88, tz_t))
        for lx_t in (+0.75, +2.20, +3.65):
            m.add_box("juniper_timber", (0.10, 0.66, 0.80), (lx_t, 0.55, tz_t))
        for ci in range(8):
            m.add_box("qadad_whitewash", (0.28, 0.12, 0.32), (+0.88 + ci * 0.38, 0.98, tz_t - 0.18))
            m.add_box("soda_ash", (0.28, 0.12, 0.32), (+0.88 + ci * 0.38, 0.98, tz_t + 0.18))
    roots.append(_ground_and_make_root("Catch_BittaAlkaliSoapWorks", m, "BittaSoapWorks", (11.00, 8.00, 3.60)))

    # A3. Catch_DomedSabilAndBirka (7.5 x 6.5 x 5.8 m)
    m = MultiMatMeshBuilder("Catch_DomedSabilAndBirka", mats)
    m.add_box("zabur_mudbrick", (7.50, 0.26, 6.50), (0.0, 0.13, 0.0))
    # Whitewashed qadad domed sabil pavilion (-X = -1.25)
    m.add_box("qadad_whitewash", (3.80, 2.85, 3.80), (-1.25, 1.68, -0.55))
    m.add_box("dasri_sadu", (3.92, 0.22, 3.92), (-1.25, 3.18, -0.55))
    m.add_lathe("qadad_whitewash", [(1.78, 3.28), (1.66, 4.15), (1.18, 5.05), (0.42, 5.58), (0.0, 5.66)], n_seg=22, offset=(-1.25, 0.0, -0.55))
    m.add_sphere("cast_bronze", 0.12, (-1.25, 5.74, -0.55))
    m.add_torus("izani_ashlar", 0.72, 0.14, n_maj=16, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(-1.25, 1.56, +1.36))
    m.add_quad_panel("four_tongue_board", 1.10, 0.62, center=(-1.25, 2.62, +1.37))
    # Sunken birka settling tank (+X) & long 6.2 m watering trough (+Z)
    m.add_box("qadad_whitewash", (2.60, 1.05, 3.40), (+2.15, 0.78, -0.55))
    m.add_box("oasis_water", (2.10, 0.06, 2.90), (+2.15, 1.24, -0.55))
    m.add_box("qadad_whitewash", (6.60, 0.68, 1.05), (0.0, 0.60, +2.35))
    m.add_box("oasis_water", (6.15, 0.05, 0.68), (0.0, 0.90, +2.35))
    roots.append(_ground_and_make_root("Catch_DomedSabilAndBirka", m, "DomedSabilBirka", (7.50, 6.50, 5.80)))

    # A4. Catch_FourTongueWaterRationBoard (4.2 x 2.2 x 3.1 m)
    m = MultiMatMeshBuilder("Catch_FourTongueWaterRationBoard", mats)
    m.add_box("zabur_mudbrick", (4.20, 0.24, 2.20), (0.0, 0.12, 0.0))
    for sx_p in (-1.68, +1.68):
        m.add_box("zabur_mudbrick", (0.38, 2.48, 0.42), (sx_p, 1.48, -0.25))
    m.add_box("palm_arish", (4.16, 0.18, 1.95), (0.0, 2.92, -0.05), rot=rot_x(0.16))
    m.add_box("cedar_carved", (3.05, 1.58, 0.14), (0.0, 1.72, -0.25))
    m.add_quad_panel("four_tongue_board", 2.82, 1.38, center=(0.0, 1.72, -0.16))
    # Sinking copper tasa clepsydra water-timer basin at +Z foot!
    m.add_lathe("qadad_whitewash", [(0.0, 0.24), (0.48, 0.24), (0.54, 0.88), (0.45, 0.88), (0.42, 0.34), (0.0, 0.34)], n_seg=18, offset=(0.0, 0.0, +0.52))
    m.add_cylinder("oasis_water", 0.44, 0.44, 0.04, n_seg=16, center=(0.0, 0.82, +0.52))
    m.add_lathe("copper_bright", [(0.0, 0.78), (0.14, 0.79), (0.17, 0.87), (0.15, 0.87), (0.0, 0.80)], n_seg=14, offset=(0.0, 0.0, +0.52))
    roots.append(_ground_and_make_root("Catch_FourTongueWaterRationBoard", m, "WaterRationBoard", (4.20, 2.20, 3.10)))

    # A5. Catch_WindBaffleManzilCourt (18.0 x 14.0 x 3.8 m)
    m = MultiMatMeshBuilder("Catch_WindBaffleManzilCourt", mats)
    m.add_box("zabur_mudbrick", (18.00, 0.24, 14.00), (0.0, 0.12, 0.0))
    # Half-sunken storm-baffle perimeter walls w/ L-turn windbreak entry on +Z
    m.add_box("zabur_mudbrick", (17.60, 2.45, 0.65), (0.0, 1.46, -6.60))
    for sx_w in (-8.50, +8.50):
        m.add_box("zabur_mudbrick", (0.65, 2.25, 13.40), (sx_w, 1.36, 0.0))
    m.add_box("zabur_mudbrick", (6.40, 2.05, 0.65), (-5.40, 1.26, +6.60))
    m.add_box("zabur_mudbrick", (6.40, 2.05, 0.65), (+5.40, 1.26, +6.60))
    m.add_box("zabur_mudbrick", (4.80, 2.15, 0.65), (0.0, 1.31, +4.45))
    # 6 Stone-curbed `munakh` camel-kneeling pads + rear palm-frond `arish` shade pergolas
    for row_z in (-2.40, +1.20):
        for col_x in (-5.20, 0.0, +5.20):
            m.add_box("izani_ashlar", (3.20, 0.16, 2.20), (col_x, 0.32, row_z))
            m.add_torus("cast_bronze", 0.09, 0.02, n_maj=10, n_min=5, offset=(col_x, 0.44, row_z - 0.92))
    for px_a in np.linspace(-7.20, +7.20, 7):
        m.add_cylinder("juniper_timber", 0.075, 0.065, 3.35, n_seg=8, center=(float(px_a), 1.91, -4.20))
    m.add_box("palm_arish", (15.40, 0.16, 4.20), (0.0, 3.62, -4.90), rot=rot_x(0.08))
    roots.append(_ground_and_make_root(
        "Catch_WindBaffleManzilCourt", m, "WindBaffleManzil", (18.00, 14.00, 3.80),
        custom_colliders=[
            ("NorthWall", (17.60, 2.65, 0.75), 0.0, 0.0, -6.60),
            ("WestWall", (0.75, 2.45, 13.40), 0.0, -8.50, 0.0),
            ("EastWall", (0.75, 2.45, 13.40), 0.0, +8.50, 0.0),
        ],
    ))

    # A6. Catch_KarezAirShaftLine (14.0 x 5.2 x 2.8 m)
    m = MultiMatMeshBuilder("Catch_KarezAirShaftLine", mats)
    m.add_box("zabur_mudbrick", (14.00, 0.16, 5.20), (0.0, 0.08, 0.0))
    for si, sx_k in enumerate((-4.60, 0.0, +4.60)):
        # Raised foggara spoil-ring crater + dark shaft throat
        m.add_lathe("zabur_mudbrick", [
            (0.0, 0.16), (2.15, 0.16), (1.62, 0.88), (0.98, 0.94), (0.82, 0.24), (0.0, 0.24),
        ], n_seg=20, offset=(sx_k, 0.0, 0.0))
        if si == 1:
            # Central silt-cleaning windlass tripod & leather bucket
            for k in range(3):
                a = k * TAU / 3.0
                m.add_tube_between("juniper_timber", (sx_k + 1.35 * math.cos(a), 0.72, 1.35 * math.sin(a)), (sx_k, 2.74, 0.0), 0.055, 0.042, n_seg=8)
            m.add_cylinder("cedar_carved", 0.14, 0.14, 1.15, n_seg=12, axis="z", center=(sx_k, 1.68, 0.0))
            m.add_tube_between("palm_rope", (sx_k, 2.66, 0.0), (sx_k, 1.12, 0.0), 0.018, n_seg=6)
            m.add_lathe("tarred_canvas", [(0.0, 0.86), (0.20, 0.88), (0.24, 1.14), (0.0, 1.14)], n_seg=12, offset=(sx_k, 0.0, 0.0))
    roots.append(_ground_and_make_root("Catch_KarezAirShaftLine", m, "KarezShaftLine", (14.00, 5.20, 2.80)))

    # A7. Catch_SaltCrustTimberPlankway (12.0 x 3.8 x 1.1 m)
    m = MultiMatMeshBuilder("Catch_SaltCrustTimberPlankway", mats)
    m.add_box("halite_pink", (12.00, 0.14, 3.80), (0.0, 0.07, 0.0))
    for sz_s in (-1.05, +1.05):
        m.add_box("juniper_timber", (11.60, 0.18, 0.22), (0.0, 0.23, sz_s))
    for pi in range(28):
        px_p = -5.65 + pi * 0.418
        m.add_box("juniper_timber", (0.34, 0.08, 2.85), (px_p, 0.36, 0.0))
    for gx in (-5.20, -1.75, +1.75, +5.20):
        for gz in (-1.52, +1.52):
            m.add_cylinder("juniper_timber", 0.055, 0.045, 0.96, n_seg=8, center=(gx, 0.62, gz))
            m.add_torus("halite_pink", 0.12, 0.04, n_maj=10, n_min=5, offset=(gx, 0.18, gz))
    roots.append(_ground_and_make_root("Catch_SaltCrustTimberPlankway", m, "SaltPlankway", (12.00, 3.80, 1.10)))

    # A8. Xanadu_ExpatFactorCompoundGate (8.5 x 4.5 x 5.2 m)
    m = MultiMatMeshBuilder("Xanadu_ExpatFactorCompoundGate", mats)
    m.add_box("izani_ashlar", (8.50, 0.26, 4.50), (0.0, 0.13, 0.0))
    for sx_p in (-2.65, +2.65):
        m.add_box("zabur_mudbrick", (1.95, 3.45, 2.40), (sx_p, 1.98, 0.0))
        m.add_box("qadad_whitewash", (1.75, 2.65, 2.46), (sx_p, 2.02, 0.0))
        # Swept crimson house lanterns hanging from eaves!
        m.add_sphere("xanadu_crimson", 0.24, (sx_p * 0.66, 3.18, +1.42), scale_xyz=(0.85, 1.25, 0.85))
        m.add_sphere("warm_lantern", 0.14, (sx_p * 0.66, 3.18, +1.62))
    # Swept celadon-glazed Xanadu curved roof hood + cloud brackets + bilingual plaque + bronze tea/silk weigh-beam!
    m.add_box("xanadu_crimson", (7.40, 0.36, 2.65), (0.0, 3.88, 0.0))
    for ri, (rw, rh, ry_r) in enumerate(((8.40, 0.24, 4.28), (7.60, 0.26, 4.58), (6.40, 0.28, 4.88))):
        m.add_box("xanadu_glazed_tile", (rw, rh, 3.40 - ri * 0.55), (0.0, ry_r, 0.0))
    m.add_torus("cast_bronze", 0.22, 0.04, n_maj=14, n_min=5, axis="z", offset=(0.0, 5.12, 0.0))
    m.add_quad_panel("four_tongue_board", 1.85, 0.68, center=(0.0, 3.88, +1.35))
    m.add_quad_panel("two_horns_brocade", 1.35, 1.95, center=(-2.65, 2.08, +1.25))
    m.add_cylinder("cast_bronze", 0.036, 0.030, 1.75, n_seg=10, axis="x", center=(+0.65, 2.88, +1.45))
    roots.append(_ground_and_make_root(
        "Xanadu_ExpatFactorCompoundGate", m, "XanaduExpatGate", (8.50, 4.50, 5.20),
        custom_colliders=[
            ("WestPier", (2.10, 3.80, 2.60), 0.0, -2.65, 0.0),
            ("EastPier", (2.10, 3.80, 2.60), 0.0, +2.65, 0.0),
        ],
    ))

    # A9. Catch_StairTheodigaBorePortal (16.0 x 14.0 x 10.0 m — replaces the 5 Lambert boxes!)
    m = MultiMatMeshBuilder("Catch_StairTheodigaBorePortal", mats)
    m.add_box("titanium_basalt", (16.00, 0.36, 14.00), (0.0, 0.18, 0.0))
    # Colossal Ancient seamed white-alloy & bronze-ringed bore portal arch embedded in rock embankment (-Z)
    m.add_box("granite_coursed", (15.60, 8.80, 5.40), (0.0, 4.76, -4.10))
    m.add_lathe("ancient_white_alloy", [(4.90, -2.60), (4.90, +2.80), (4.05, +2.80), (4.05, -2.60)], n_seg=28, axis="z", theta0=0.0, theta1=math.pi, offset=(0.0, 0.36, -1.80))
    m.add_torus("cast_bronze", 4.52, 0.24, n_maj=28, n_min=8, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.36, +0.96))
    m.add_box("ancient_white_alloy", (12.80, 0.72, 2.20), (0.0, 9.60, -2.40))
    # Collapsed megabreccia rubble seal choking the bore throat + salvaged narrow-gauge handcar rails & alloy crates!
    for bi in range(14):
        bx_r = -3.10 + (bi % 5) * 1.55 + 0.25 * (bi // 5)
        bz_r = -2.40 + (bi // 5) * 0.95
        m.add_rock_boulder("titanium_basalt", (0.95, 0.82 + 0.25 * (bi % 3), 0.85), base_y=0.36, cx=bx_r, cz=bz_r, seed=410 + bi)
    for sx_rl in (-0.68, +0.68):
        m.add_box("riveted_iron", (0.10, 0.12, 9.80), (sx_rl, 0.44, +1.85))
    for ti in range(14):
        m.add_box("juniper_timber", (1.95, 0.08, 0.22), (0.0, 0.39, -2.40 + ti * 0.72))
    m.add_box("ancient_white_alloy", (1.45, 0.88, 1.05), (+4.20, 0.80, +3.40))
    m.add_quad_panel("four_tongue_board", 1.85, 1.15, center=(-5.20, 2.15, +1.25))
    roots.append(_ground_and_make_root("Catch_StairTheodigaBorePortal", m, "StairBorePortal", (16.00, 14.00, 10.00)))

    # A10. Catch_StairTwoHornsGuildhouse (14.0 x 11.0 x 6.5 m)
    m = MultiMatMeshBuilder("Catch_StairTwoHornsGuildhouse", mats)
    m.add_box("izani_ashlar", (14.00, 0.28, 11.00), (0.0, 0.14, 0.0))
    m.add_box("zabur_mudbrick", (12.80, 4.60, 6.20), (0.0, 2.58, -1.80))
    _add_arched_loggia(m, "qadad_whitewash", "izani_ashlar", 0.0, 0.28, +2.65, n_bays=4, bay_w=2.85, depth=3.10, h=3.95)
    # Monumental Split-Horn parapet crest reaching y = 6.50 m + notched juniper tally racks inside loggia!
    m.add_box("qadad_whitewash", (3.60, 1.10, 1.40), (0.0, 5.38, -1.10))
    _add_helical_horn(m, "ibex_horn", (-0.42, 5.65, -1.10), sgn_x=-1.0, scale_h=1.35, n_rings=20)
    _add_helical_horn(m, "ibex_horn", (+0.42, 5.65, -1.10), sgn_x=+1.0, scale_h=1.35, n_rings=20)
    m.add_quad_panel("two_horns_brocade", 2.20, 1.40, center=(0.0, 2.45, +1.28))
    roots.append(_ground_and_make_root("Catch_StairTwoHornsGuildhouse", m, "StairTwoHornsGuild", (14.00, 11.00, 6.50)))

    # A11. Catch_KolliSharedWellBoundary (14.0 x 10.0 x 4.8 m)
    m = MultiMatMeshBuilder("Catch_KolliSharedWellBoundary", mats)
    m.add_box("izani_ashlar", (14.00, 0.24, 10.00), (0.0, 0.12, 0.0))
    # Shared central snowmelt stone well-curb
    m.add_lathe("izani_ashlar", [(0.0, 0.24), (1.85, 0.24), (1.92, 1.18), (1.58, 1.18), (1.52, 0.42), (0.0, 0.42)], n_seg=22)
    m.add_cylinder("oasis_water", 1.54, 1.54, 0.06, n_seg=20, center=(0.0, 0.96, 0.0))
    # Rival Getmastarz (-X) & Goldanda (+X) boundary stelae + twin counterweighted shaduf sweeps!
    for sgn, smat in ((-1.0, "izani_brick"), (+1.0, "izani_ashlar")):
        m.add_box(smat, (0.95, 2.85, 0.65), (sgn * 3.65, 1.66, -1.85))
        m.add_quad_panel("four_tongue_board", 0.72, 1.45, center=(sgn * 3.65, 1.72, -1.50))
        # Shaduf A-frame & counterweighted sweep beam reaching y = 4.80 m
        m.add_cylinder("juniper_timber", 0.095, 0.080, 3.15, n_seg=10, center=(sgn * 4.45, 1.81, +0.85))
        m.add_tube_between("juniper_timber", (sgn * 5.85, 2.35, +0.85), (sgn * 0.85, 4.65, +0.25), 0.075, 0.048, n_seg=10)
        m.add_rock_boulder("granite_coursed", (0.38, 0.34, 0.34), base_y=2.05, cx=sgn * 5.85, cz=+0.85, seed=500 + int(sgn + 2))
        m.add_tube_between("palm_rope", (sgn * 0.92, 4.62, +0.25), (sgn * 0.92, 1.45, +0.25), 0.016, n_seg=6)
    roots.append(_ground_and_make_root("Catch_KolliSharedWellBoundary", m, "KolliSharedWell", (14.00, 10.00, 4.80)))

    # A12. Catch_ArfwaiRegWellAndSablah (15.0 x 11.0 x 4.4 m)
    m = MultiMatMeshBuilder("Catch_ArfwaiRegWellAndSablah", mats)
    m.add_box("zabur_mudbrick", (15.00, 0.22, 11.00), (0.0, 0.11, 0.0))
    _add_arched_loggia(m, "zabur_mudbrick", "qadad_whitewash", +2.20, 0.22, -2.45, n_bays=3, bay_w=2.95, depth=3.60, h=3.85)
    # Deep rope-grooved reg stone wellhead (-X = -4.25) + graduated cast-bronze drought-level pillar!
    m.add_lathe("granite_coursed", [(0.0, 0.22), (1.72, 0.22), (1.62, 1.12), (1.28, 1.12), (1.22, 0.36), (0.0, 0.36)], n_seg=20, offset=(-4.25, 0.0, +0.85))
    m.add_cylinder("cast_bronze", 0.14, 0.11, 4.15, n_seg=14, center=(-4.25, 2.29, -1.25))
    for gy in np.linspace(0.95, 3.95, 7):
        m.add_torus("copper_bright", 0.155, 0.020, n_maj=14, n_min=5, offset=(-4.25, float(gy), -1.25))
    m.add_box("qadad_whitewash", (4.80, 0.56, 0.92), (-1.20, 0.50, +2.85))
    m.add_box("oasis_water", (4.35, 0.05, 0.58), (-1.20, 0.76, +2.85))
    roots.append(_ground_and_make_root("Catch_ArfwaiRegWellAndSablah", m, "ArfwaiWellSablah", (15.00, 11.00, 4.40)))

    # A13. Catch_LassoFreightTransferYard (18.0 x 12.0 x 5.2 m)
    m = MultiMatMeshBuilder("Catch_LassoFreightTransferYard", mats)
    m.add_box("izani_ashlar", (18.00, 0.26, 12.00), (0.0, 0.13, 0.0))
    # Left (-X = -3.85): Yuni Heavy Timber/Iron Wagon-Jacking Gantry (h = 4.95 m)
    for sx_g in (-6.40, -1.30):
        for sz_g in (-2.20, +2.20):
            m.add_tube_between("juniper_timber", (sx_g, 0.26, sz_g), (sx_g, 4.78, sz_g * 0.32), 0.13, 0.10, n_seg=8)
    m.add_box("riveted_iron", (5.80, 0.34, 0.48), (-3.85, 4.86, 0.0))
    for cx_h in (-5.10, -2.60):
        m.add_cylinder("cast_bronze", 0.26, 0.26, 0.14, n_seg=14, axis="z", center=(cx_h, 4.52, 0.0))
        m.add_tube_between("spinner_cable", (cx_h, 4.52, 0.0), (cx_h, 2.25, 0.0), 0.022, n_seg=6)
    m.add_box("cedar_carved", (3.60, 0.18, 1.55), (-3.85, 2.18, 0.0))
    # Right (+X = +4.25): Earth-bermed Geomancer Explosives Magazine + 5.2 m Copper Lightning Rod!
    m.add_lathe("zabur_mudbrick", [(0.0, 0.26), (3.85, 0.26), (2.95, 2.45), (0.0, 2.45)], n_seg=12, offset=(+4.25, 0.0, -0.45))
    m.add_box("granite_coursed", (2.60, 2.25, 3.10), (+4.25, 1.38, +0.45))
    m.add_quad_panel("geomancer_strata", 1.85, 0.65, center=(+4.25, 1.95, +2.02))
    m.add_cylinder("copper_bright", 0.048, 0.012, 2.75, n_seg=10, center=(+4.25, 3.82, -0.45))
    roots.append(_ground_and_make_root("Catch_LassoFreightTransferYard", m, "LassoTransferYard", (18.00, 12.00, 5.20)))

    # A14. Catch_SaltAlBanEvaporitePans (16.0 x 14.0 x 3.2 m)
    m = MultiMatMeshBuilder("Catch_SaltAlBanEvaporitePans", mats)
    m.add_box("zabur_mudbrick", (16.00, 0.18, 14.00), (0.0, 0.09, 0.0))
    # 4 Diked pink-white halite crystallizing pans
    for px_pan in (-4.10, +1.85):
        for pz_pan in (-3.30, +3.10):
            m.add_box("zabur_mudbrick", (5.40, 0.36, 5.60), (px_pan, 0.36, pz_pan))
            m.add_box("halite_pink", (4.85, 0.08, 5.05), (px_pan, 0.54, pz_pan))
            m.add_box("oasis_water", (4.40, 0.04, 4.60), (px_pan, 0.58, pz_pan))
    # Inclined wooden `tambour` Archimedes brine screw + 3 palm-thatched conical salt heaps (+X = +6.15)
    m.add_cylinder("cedar_carved", 0.28, 0.28, 4.40, n_seg=14, axis="x", center=(-1.10, 0.96, 0.0), rot=rot_z(0.24))
    for sz_cone, ch_c in ((-4.10, 3.20), (0.0, 2.85), (+4.10, 3.05)):
        m.add_lathe("halite_pink", [(0.0, 0.18), (1.35, 0.18), (0.20, ch_c * 0.85), (0.0, ch_c * 0.88)], n_seg=18, offset=(+6.15, 0.0, sz_cone))
        m.add_lathe("palm_arish", [(1.42, ch_c * 0.45), (0.18, ch_c), (0.0, ch_c)], n_seg=14, offset=(+6.15, 0.0, sz_cone))
    roots.append(_ground_and_make_root("Catch_SaltAlBanEvaporitePans", m, "SaltAlBanPans", (16.00, 14.00, 3.20)))

    # A15. Catch_BabAlHawaVentSanctuary (26.0 x 22.0 x 9.0 m)
    m = MultiMatMeshBuilder("Catch_BabAlHawaVentSanctuary", mats)
    m.add_box("titanium_basalt", (26.00, 0.36, 22.00), (0.0, 0.18, 0.0))
    # Parabolic Cyclopean Dry-Stone Wind-Baffle Crescent rising to y = 9.00 m on upwind (-Z) arc!
    for seg_i in range(14):
        ang = -0.78 * math.pi + (1.56 * math.pi) * (seg_i / 13.0)
        rx_c, rz_c = 11.20 * math.sin(ang), -8.40 * math.cos(ang) - 0.80
        wh = 4.20 + 4.80 * max(0.0, math.cos(ang * 0.85))
        m.add_box("granite_coursed", (3.20, wh, 1.85), (rx_c, 0.36 + 0.5 * wh, rz_c), rot=rot_y(-ang))
    # Ancient Seamed White-Alloy & Bronze Grated Air-Shaft Collar (outer r = 5.80 m) in sheltered court!
    m.add_lathe("ancient_white_alloy", [(0.0, 0.36), (5.80, 0.36), (5.60, 1.48), (4.65, 1.48), (4.50, 0.48), (0.0, 0.48)], n_seg=28, offset=(0.0, 0.0, +2.40))
    m.add_torus("cast_bronze", 5.15, 0.18, n_maj=28, n_min=6, offset=(0.0, 1.48, +2.40))
    for gi in range(-3, 4):
        gx_b = gi * 1.15
        span_z = 2.0 * math.sqrt(max(0.2, 4.55 ** 2 - gx_b ** 2))
        m.add_box("riveted_iron", (0.14, 0.16, span_z), (gx_b, 1.38, +2.40))
    # Four-Tongue Sanctuary Shrines & Tether Bollards around sunken apron
    for k in range(4):
        a = -0.65 + k * 0.44
        bx_s, bz_s = 7.60 * math.sin(a), -5.20 * math.cos(a)
        m.add_box("izani_ashlar", (1.10, 2.35, 0.85), (bx_s, 1.52, bz_s), rot=rot_y(-a))
        m.add_quad_panel("four_tongue_board", 0.82, 1.25, center=(bx_s * 0.96, 1.65, bz_s * 0.94), rot=rot_y(-a))
    roots.append(_ground_and_make_root(
        "Catch_BabAlHawaVentSanctuary", m, "BabAlHawaVent", (26.00, 22.00, 9.00),
        custom_colliders=[
            ("NorthCrescent", (22.00, 8.80, 3.20), 0.0, 0.0, -8.50),
            ("ShaftCollar", (11.60, 1.55, 11.60), 0.0, 0.0, +2.40),
        ],
    ))

    # A16. WhiteGills_MonkSaltcupApron (14.0 x 10.0 x 4.2 m)
    m = MultiMatMeshBuilder("WhiteGills_MonkSaltcupApron", mats)
    m.add_box("titanium_basalt", (14.00, 0.26, 10.00), (0.0, 0.13, 0.0))
    # 5 Cascading White Brucite Condensation Salt-Cup Basins + Breath-Pipe Stub (-X)
    m.add_lathe("brucite_chimney", [(1.45, 0.26), (1.18, 2.65), (1.35, 4.10), (0.85, 4.20), (0.72, 2.40), (0.0, 2.40)], n_seg=20, offset=(-4.65, 0.0, -2.10))
    for ci, (cx_cup, cz_cup, cr_cup, cy_cup) in enumerate(((-2.85, -1.45, 1.45, 1.65), (-1.45, -0.35, 1.55, 1.25), (-0.15, +0.95, 1.40, 0.92), (-2.35, +1.65, 1.25, 0.68))):
        m.add_lathe("brucite_chimney", [(0.0, 0.26), (cr_cup, 0.26), (cr_cup * 0.94, cy_cup), (cr_cup * 0.78, cy_cup), (cr_cup * 0.74, cy_cup - 0.22), (0.0, cy_cup - 0.22)], n_seg=18, offset=(cx_cup, 0.0, cz_cup))
        m.add_cylinder("oasis_water", cr_cup * 0.76, cr_cup * 0.76, 0.04, n_seg=16, center=(cx_cup, cy_cup - 0.04, cz_cup))
    # History Monk `Lag Solt` Lung-Salt Cleaving Bench + `Thin-Yir` Dated Drill-Core Rack (+X = +3.95)
    m.add_box("cedar_carved", (2.80, 0.88, 1.15), (+3.65, 0.70, +1.85))
    for si in range(4):
        m.add_crystal_prism("brucite_chimney", (+2.75 + si * 0.58, 1.14, +1.85), (0.08, 0.98, 0.0), 0.18, 0.42, n_sides=6)
    m.add_box("xanadu_glazed_tile", (3.60, 0.22, 1.45), (+3.95, 3.25, -2.15), rot=rot_x(0.22))
    for sx_r in (+2.35, +5.55):
        m.add_box("cedar_carved", (0.18, 2.95, 1.15), (sx_r, 1.72, -2.15))
    for sy_sh in (0.95, 1.65, 2.35):
        m.add_box("cedar_carved", (3.15, 0.07, 1.05), (+3.95, sy_sh, -2.15))
        for ki in range(7):
            m.add_cylinder("brucite_chimney", 0.065, 0.065, 0.88, n_seg=10, axis="z", center=(+2.65 + ki * 0.42, sy_sh + 0.10, -2.15))
    roots.append(_ground_and_make_root("WhiteGills_MonkSaltcupApron", m, "WhiteGillsSaltcup", (14.00, 10.00, 4.20)))

    # A17. Catch_ParabolaMusteringApron (18.0 x 14.0 x 5.4 m)
    m = MultiMatMeshBuilder("Catch_ParabolaMusteringApron", mats)
    m.add_box("izani_ashlar", (18.00, 0.28, 14.00), (0.0, 0.14, 0.0))
    # Repurposed Ancient Parabolic Guideway Hitch-Piers + Bronze Tether Rings
    for px_h in (-6.20, 0.0, +6.20):
        m.add_lathe("ancient_white_alloy", [(1.15, 0.28), (0.78, 3.45), (1.05, 5.20), (0.0, 5.40)], n_seg=12, offset=(px_h, 0.0, -3.85))
        m.add_torus("cast_bronze", 0.92, 0.055, n_maj=16, n_min=6, offset=(px_h, 1.65, -3.85))
    # Master Four-Tongue Crossing Status Board + Izani Mustering Water Troughs (+Z)
    m.add_box("izani_brick", (5.40, 3.85, 0.55), (0.0, 2.20, +0.45))
    m.add_quad_panel("four_tongue_board", 4.60, 2.40, center=(0.0, 2.35, +0.76))
    for tx_m in (-4.80, +4.80):
        m.add_box("izani_ashlar", (4.60, 0.68, 1.10), (tx_m, 0.62, +4.60))
        m.add_box("oasis_water", (4.15, 0.05, 0.72), (tx_m, 0.94, +4.60))
    roots.append(_ground_and_make_root("Catch_ParabolaMusteringApron", m, "ParabolaMustering", (18.00, 14.00, 5.40)))

    # A18. Catch_YardangStormShelterAndWreck (14.0 x 10.0 x 4.6 m)
    m = MultiMatMeshBuilder("Catch_YardangStormShelterAndWreck", mats)
    m.add_box("zabur_mudbrick", (14.00, 0.20, 10.00), (0.0, 0.10, 0.0))
    # Streamlined wind-carved silt yardang ridge (-Z) + dry-stone shelter wall + sand-scoured dray wreck (+X)
    for yi in range(6):
        yx = -4.50 + yi * 1.80
        m.add_rock_boulder("travertine_ochre", (1.65, 2.20 - 0.18 * abs(yi - 2.5), 1.35), base_y=0.18, cx=yx, cz=-2.65, seed=610 + yi)
    m.add_box("granite_coursed", (5.60, 1.65, 0.58), (-2.10, 1.02, +0.85))
    m.add_sphere("ember_hearth", 0.34, (-2.10, 0.32, -0.35), scale_xyz=(1.2, 0.4, 1.2))
    # Half-buried tilted wooden salt-dray wreck seated cleanly on ground!
    m.add_box("juniper_timber", (3.60, 0.24, 1.65), (+3.65, 0.68, +1.65), rot=rot_z(0.22) @ rot_x(-0.12))
    m.add_torus("juniper_timber", 0.72, 0.075, n_maj=16, n_min=6, axis="z", offset=(+2.85, 0.76, +2.48), rot=rot_x(0.28))
    roots.append(_ground_and_make_root("Catch_YardangStormShelterAndWreck", m, "YardangShelterWreck", (14.00, 10.00, 4.60)))

    # A19. Stair_TheodigaBoreDiversWinchCamp (12.0 x 10.0 x 4.4 m)
    m = MultiMatMeshBuilder("Stair_TheodigaBoreDiversWinchCamp", mats)
    m.add_box("titanium_basalt", (12.00, 0.22, 10.00), (0.0, 0.11, 0.0))
    # Bore-shaft collar + heavy 3-leg timber diving windlass reaching y = 4.40 m
    m.add_lathe("ancient_white_alloy", [(0.0, 0.22), (2.35, 0.22), (2.20, 0.92), (1.72, 0.92), (1.68, 0.30), (0.0, 0.30)], n_seg=20, offset=(-2.35, 0.0, -0.85))
    for k in range(3):
        a = k * TAU / 3.0
        m.add_tube_between("juniper_timber", (-2.35 + 2.60 * math.cos(a), 0.22, -0.85 + 2.60 * math.sin(a)), (-2.35, 4.32, -0.85), 0.095, 0.072, n_seg=8)
    m.add_cylinder("riveted_iron", 0.28, 0.28, 1.65, n_seg=14, axis="z", center=(-2.35, 1.85, -0.85))
    # Divers' tarred tent + unrusted bright Ancient alloy salvage crates + missing-divers tally board!
    m.add_lathe("tarred_canvas", [(2.25, 0.22), (0.18, 2.65), (0.0, 2.72)], n_seg=6, smooth_radial=False, offset=(+3.10, 0.0, -1.95))
    for ci, (cx_a, cz_a) in enumerate(((+1.85, +2.15), (+3.45, +2.35), (+2.65, +3.35))):
        m.add_box("ancient_white_alloy", (1.25, 0.78, 0.92), (cx_a, 0.61, cz_a), rot=rot_y(0.18 * ci))
    m.add_quad_panel("four_tongue_board", 1.45, 1.05, center=(+0.45, 1.42, -3.45))
    roots.append(_ground_and_make_root("Stair_TheodigaBoreDiversWinchCamp", m, "StairDiversCamp", (12.00, 10.00, 4.40)))

    # A20. Catch_StalkerAmbushWreckAndHarpoonLine (13.0 x 9.0 x 3.2 m)
    m = MultiMatMeshBuilder("Catch_StalkerAmbushWreckAndHarpoonLine", mats)
    m.add_box("travertine_ochre", (13.00, 0.16, 9.00), (0.0, 0.08, 0.0))
    # Overturned splintered caravan high-wagon + taut barbed Stalker harpoon cable plunging into drift sand + bleached ribs!
    m.add_box("juniper_timber", (4.10, 1.65, 1.85), (-2.15, 1.05, -0.45), rot=rot_x(1.38) @ rot_y(0.24))
    for wx_w, wz_w in ((-3.45, -1.35), (-0.85, -1.25)):
        m.add_torus("juniper_timber", 0.86, 0.08, n_maj=18, n_min=6, offset=(wx_w, 1.98, wz_w), rot=rot_x(0.32))
    # Barbed Ancient-alloy harpoon spearhead impaled in wagon + taut cable anchored deep in sand at (+4.85, 0.16, +2.65)
    m.add_tube_between("ancient_white_alloy", (-1.65, 1.42, -0.15), (-0.65, 1.18, +0.35), 0.055, 0.012, n_seg=8)
    m.add_tube_between("spinner_cable", (-1.55, 1.38, -0.10), (+4.95, 0.16, +2.75), 0.024, n_seg=8)
    for ri in range(6):
        rx_b = +1.45 + ri * 0.28
        m.add_torus("bleached_bone", 0.48, 0.032, n_maj=12, n_min=5, axis="x", arc0=0.1 * math.pi, arc1=0.9 * math.pi, offset=(rx_b, 0.16, -1.65))
    roots.append(_ground_and_make_root("Catch_StalkerAmbushWreckAndHarpoonLine", m, "StalkerAmbushWreck", (13.00, 9.00, 3.20)))

    # A21. Parabola_AncientHighwayWaterBoard (11.0 x 6.5 x 4.2 m)
    m = MultiMatMeshBuilder("Parabola_AncientHighwayWaterBoard", mats)
    m.add_box("ancient_white_alloy", (11.00, 0.34, 6.50), (0.0, 0.17, 0.0))
    # Twin broken 30 m Ancient highway guideway stubs + roofed Four-Tongue oasis water-state board!
    for sz_gw in (-2.15, +2.15):
        m.add_box("ancient_white_alloy", (9.80, 0.68, 0.58), (-0.40, 0.68, sz_gw))
    for sx_p in (-2.20, +2.20):
        m.add_box("izani_ashlar", (0.44, 3.45, 0.44), (sx_p, 2.06, -0.25))
    m.add_box("izani_brick", (5.20, 0.26, 1.95), (0.0, 3.98, -0.25), rot=rot_x(0.14))
    m.add_quad_panel("four_tongue_board", 3.85, 2.15, center=(0.0, 2.25, -0.22))
    roots.append(_ground_and_make_root("Parabola_AncientHighwayWaterBoard", m, "ParabolaWaterBoard", (11.00, 6.50, 4.20)))

    # A22. Catch_WhiteDragonYardangShelterSlot (15.0 x 11.0 x 5.2 m)
    m = MultiMatMeshBuilder("Catch_WhiteDragonYardangShelterSlot", mats)
    m.add_box("travertine_white", (15.00, 0.22, 11.00), (0.0, 0.11, 0.0))
    # Twin parallel pale castellated White Dragon yardang fins sheltering central storm-slot!
    for sgn in (-1.0, +1.0):
        for seg in range(5):
            zx = -5.20 + seg * 2.60
            yh = 3.80 + 1.25 * (1.0 - abs(seg - 2.0) / 3.0)
            m.add_rock_boulder("travertine_white", (2.10, 0.5 * yh, 1.45), base_y=0.20, cx=zx, cz=sgn * 3.45, seed=720 + seg + (10 if sgn > 0 else 0))
    # Wind-break stacked wall + 100 caravans' fire-scar hearth + traveller inscriptions
    m.add_box("granite_coursed", (0.62, 2.05, 4.40), (-5.80, 1.24, 0.0))
    m.add_sphere("ember_hearth", 0.46, (-1.20, 0.30, 0.0), scale_xyz=(1.4, 0.35, 1.1))
    m.add_quad_panel("tabist_stele_face", 1.85, 0.95, center=(+1.40, 1.35, -2.05))
    roots.append(_ground_and_make_root(
        "Catch_WhiteDragonYardangShelterSlot", m, "WhiteDragonSlot", (15.00, 11.00, 5.20),
        custom_colliders=[
            ("NorthYardangFin", (13.80, 4.80, 2.80), 0.0, 0.0, -3.45),
            ("SouthYardangFin", (13.80, 4.80, 2.80), 0.0, 0.0, +3.45),
        ],
    ))

    return roots


# ==============================================================================
# 4. PACK B: `twins_passes_compounds.glb` (14 ROOTS)
# ==============================================================================

def build_pack_b_twins_compounds(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    # B1. Twins_HallOfTallyMarksVault (14.0 x 9.0 x 5.5 m)
    m = MultiMatMeshBuilder("Twins_HallOfTallyMarksVault", mats)
    m.add_box("titanium_basalt", (14.00, 0.24, 9.00), (0.0, 0.12, 0.0))
    for sgn in (-1.0, +1.0):
        m.add_box("titanium_basalt", (2.65, 0.64, 8.30), (sgn * 5.45, 0.56, 0.0))
        m.add_box("dasri_sadu", (1.70, 0.08, 2.50), (sgn * 5.20, 0.92, -1.70))
        m.add_box("two_horns_brocade", (1.70, 0.08, 2.50), (sgn * 5.20, 0.92, +1.70))
    for ai in range(18):
        if ai in (8, 9):
            continue
        a0, a1 = math.pi * (ai / 18.0), math.pi * ((ai + 1) / 18.0)
        x0, y0_a = 6.68 * math.cos(a0), 0.24 + 5.14 * math.sin(a0)
        x1, y1_a = 6.68 * math.cos(a1), 0.24 + 5.14 * math.sin(a1)
        seg_w = math.hypot(x1 - x0, y1_a - y0_a) * 1.06
        m.add_box("titanium_basalt", (seg_w, 0.42, 8.65), (0.5 * (x0 + x1), 0.5 * (y0_a + y1_a), 0.0), rot=rot_z(math.atan2(y1_a - y0_a, x1 - x0)))
    for li in range(20):
        la = 0.20 * math.pi + 0.60 * math.pi * ((li * 7) % 20) / 19.0
        lz = -3.70 + (li % 5) * 1.85
        lx, ly = 6.05 * math.cos(la), 0.24 + 4.78 * math.sin(la)
        m.add_tube_between("lavacicle_crust", (lx, ly + 0.10, lz), (lx, ly - (0.42 + 0.16 * (li % 3)), lz), 0.085, 0.012, n_seg=7)
    m.add_box("columnar_basalt", (4.50, 0.36, 3.40), (0.0, 0.42, -0.35))
    for sx_w in (-1.96, +1.96):
        m.add_box("granite_coursed", (0.36, 0.74, 3.20), (sx_w, 0.80, -0.35))
    for sz_w in (-1.42, +1.42):
        m.add_box("granite_coursed", (3.56, 0.74, 0.36), (0.0, 0.80, -0.35 + sz_w))
    m.add_box("oasis_water", (3.52, 0.06, 2.48), (0.0, 0.98, -0.35))
    for sgn in (-1.0, +1.0):
        m.add_quad_panel("four_tongue_board", 2.80, 1.45, center=(sgn * 3.92, 1.95, -0.20), rot=rot_y(-sgn * 0.5 * math.pi))
    m.add_sphere("ember_hearth", 0.38, (0.0, 0.36, +2.85), scale_xyz=(1.2, 0.4, 1.2))
    roots.append(_ground_and_make_root(
        "Twins_HallOfTallyMarksVault", m, "HallOfTallyMarksVault", (14.00, 9.00, 5.50),
        custom_colliders=[
            ("CisternCurb", (4.60, 1.20, 3.50), 0.0, 0.0, -0.35),
            ("WestWall", (3.10, 3.80, 8.60), 0.0, -5.30, 0.0),
            ("EastWall", (3.10, 3.80, 8.60), 0.0, +5.30, 0.0),
        ],
    ))

    # B2. Twins_SinterGateTollCompound (18.0 x 14.0 x 7.5 m)
    m = MultiMatMeshBuilder("Twins_SinterGateTollCompound", mats)
    m.add_box("travertine_white", (18.00, 0.28, 14.00), (0.0, 0.14, 0.0))
    # Trail-straddling horned basalt/travertine toll arch (clear span 4.8 m, height 7.50 m)
    for sx_p in (-3.65, +3.65):
        m.add_box("titanium_basalt", (2.30, 5.40, 3.20), (sx_p, 2.98, -1.80))
    m.add_box("travertine_ochre", (9.80, 1.15, 3.40), (0.0, 6.12, -1.80))
    _add_helical_horn(m, "ibex_horn", (-0.55, 6.45, -1.80), sgn_x=-1.0, scale_h=1.15, n_rings=20)
    _add_helical_horn(m, "ibex_horn", (+0.55, 6.45, -1.80), sgn_x=+1.0, scale_h=1.15, n_rings=20)
    m.add_quad_panel("four_tongue_board", 2.85, 0.92, center=(0.0, 6.12, -0.08))
    # Split-Tally office (-X = -6.40) + `+18 C` steaming sinter beast corral (+X = +5.20, +Z)
    m.add_box("titanium_basalt", (3.80, 3.25, 5.40), (-6.40, 1.90, +1.60))
    m.add_box("travertine_white", (4.05, 0.24, 5.65), (-6.40, 3.64, +1.60))
    for cx_w, cz_w, cw_x, cw_z in ((+5.20, +5.85, 6.80, 0.55), (+8.35, +2.40, 0.55, 6.90), (+2.05, +2.40, 0.55, 6.90)):
        m.add_box("travertine_ochre", (cw_x, 1.25, cw_z), (cx_w, 0.90, cz_w))
    m.add_box("travertine_white", (4.20, 0.58, 0.95), (+5.20, 0.57, +2.40))
    m.add_box("oasis_water", (3.80, 0.05, 0.62), (+5.20, 0.84, +2.40))
    roots.append(_ground_and_make_root(
        "Twins_SinterGateTollCompound", m, "SinterGateToll", (18.00, 14.00, 7.50),
        custom_colliders=[
            ("TollWestPier", (5.80, 5.60, 5.80), 0.0, -5.40, 0.0),
            ("TollEastCorral", (6.80, 2.20, 8.00), 0.0, +5.20, +2.00),
        ],
    ))

    # B3. Twins_MudKettleLaundryHollow (13.0 x 10.0 x 4.2 m)
    m = MultiMatMeshBuilder("Twins_MudKettleLaundryHollow", mats)
    m.add_box("travertine_ochre", (13.00, 0.22, 10.00), (0.0, 0.11, 0.0))
    for mx_p, mz_p, mr in ((-3.45, -1.65, 2.15), (-0.35, -2.35, 1.65), (-3.85, +2.15, 1.45)):
        m.add_lathe("travertine_white", [(0.0, 0.22), (mr, 0.22), (mr * 0.88, 0.68), (mr * 0.68, 0.72), (mr * 0.62, 0.32), (0.0, 0.32)], n_seg=20, offset=(mx_p, 0.0, mz_p))
        m.add_cylinder("mud_pot_slurry", mr * 0.65, mr * 0.65, 0.06, n_seg=18, center=(mx_p, 0.52, mz_p))
    # Driven-pile duckboard walk + stacked-slab steam bath/laundry pavilion (+X = +3.65) + lofted cloth lines!
    for pi in range(24):
        m.add_box("juniper_timber", (0.28, 0.07, 1.65), (-5.60 + pi * 0.38, 0.86, +0.25))
    for px_d in np.linspace(-5.40, +2.80, 7):
        m.add_cylinder("juniper_timber", 0.075, 0.065, 1.65, n_seg=8, center=(float(px_d), 1.04, -0.52))
    m.add_cylinder("juniper_timber", 0.045, 0.045, 8.40, n_seg=8, axis="x", center=(-1.30, 1.78, -0.52))
    m.add_box("titanium_basalt", (4.20, 2.65, 3.80), (+3.95, 1.54, -1.85))
    m.add_box("travertine_white", (4.50, 0.24, 4.10), (+3.95, 2.98, -1.85), rot=rot_x(0.10))
    for px_l in (+1.85, +5.85):
        m.add_cylinder("juniper_timber", 0.075, 0.065, 3.85, n_seg=10, center=(px_l, 2.14, +2.85))
    m.add_tube_between("palm_rope", (+1.85, 3.88, +2.85), (+5.85, 3.82, +2.85), 0.018, n_seg=6)
    for ci in range(6):
        m.add_box("dasri_sadu" if ci % 2 == 0 else "two_horns_brocade", (0.48, 0.92, 0.04), (+2.35 + ci * 0.62, 3.32, +2.85), rot=rot_z(0.06 * (ci - 2.5)))
    roots.append(_ground_and_make_root("Twins_MudKettleLaundryHollow", m, "MudKettleLaundry", (13.00, 10.00, 4.20)))

    # B4. Twins_BrazierSplitHornSanctuary (16.0 x 14.0 x 6.2 m)
    m = MultiMatMeshBuilder("Twins_BrazierSplitHornSanctuary", mats)
    m.add_box("titanium_basalt", (16.00, 0.30, 14.00), (0.0, 0.15, 0.0))
    m.add_box("columnar_basalt", (8.20, 0.56, 7.20), (0.0, 0.58, -1.20))
    m.add_box("columnar_basalt", (5.40, 0.62, 4.80), (0.0, 1.17, -1.20))
    for sgn in (-1.0, +1.0):
        m.add_box("titanium_basalt", (1.25, 2.25, 1.35), (sgn * 0.92, 2.60, -1.45), rot=rot_z(-sgn * 0.06))
        _add_helical_horn(m, "ibex_horn", (sgn * 0.85, 3.68, -1.45), sgn_x=sgn, scale_h=2.40, n_rings=20)
    # Bronze "Second Coin" offering cauldron & 7 rime-crusted fallen guides' cairn-graves facing the col!
    m.add_lathe("cast_bronze", [(0.0, 1.48), (0.78, 1.54), (0.92, 2.08), (0.82, 2.08), (0.74, 1.66), (0.0, 1.66)], n_seg=20, offset=(0.0, 0.0, +0.45))
    m.add_sphere("ember_hearth", 0.58, (0.0, 1.98, +0.45), scale_xyz=(1.1, 0.45, 1.1))
    for gi in range(7):
        gx_c = -6.00 + gi * 2.00
        m.add_rock_boulder("columnar_basalt", (0.58, 0.72, 0.52), base_y=0.28, cx=gx_c, cz=+4.65, seed=810 + gi)
        m.add_crystal_prism("rime_ice", (gx_c - 0.32, 0.92, +4.65), (-0.92, 0.25, 0.0), 0.14, 0.78, n_sides=5)
    roots.append(_ground_and_make_root("Twins_BrazierSplitHornSanctuary", m, "BrazierSanctuary", (16.00, 14.00, 6.20)))

    # B5. Twins_BrimstoneTarnSulfurStage (14.0 x 11.0 x 4.0 m)
    m = MultiMatMeshBuilder("Twins_BrimstoneTarnSulfurStage", mats)
    m.add_box("sulfur_yellow", (14.00, 0.22, 11.00), (0.0, 0.11, 0.0))
    m.add_box("oasis_water", (8.20, 0.06, 9.60), (-2.40, 0.24, 0.0))
    # Stilted clean-water timber jetty extending out past yellow sulfur crust (-X)
    for px_j in np.linspace(+2.20, -5.60, 7):
        for pz_j in (-0.95, +0.95):
            m.add_cylinder("juniper_timber", 0.085, 0.075, 1.45, n_seg=8, center=(float(px_j), 0.88, pz_j))
    m.add_box("juniper_timber", (8.40, 0.12, 2.25), (-1.70, 1.56, 0.0))
    # Four-Tongue "boil no tea" warning stele + cut brimstone block cutting stage & barrow (+X = +4.35)
    m.add_box("columnar_basalt", (1.25, 3.65, 0.55), (+2.85, 2.04, -3.45))
    m.add_quad_panel("four_tongue_board", 0.98, 2.10, center=(+2.85, 2.20, -3.15))
    m.add_box("juniper_timber", (3.60, 0.58, 4.20), (+4.55, 0.51, +1.65))
    for bi in range(9):
        bx_s = +3.35 + (bi % 3) * 1.05
        bz_s = +0.35 + (bi // 3) * 1.15
        m.add_box("sulfur_yellow", (0.78, 0.52, 0.72), (bx_s, 1.06, bz_s))
    roots.append(_ground_and_make_root("Twins_BrimstoneTarnSulfurStage", m, "BrimstoneTarnStage", (14.00, 11.00, 4.00)))

    # B6. Twins_CatchLookoutSpringTerraces (15.0 x 12.0 x 4.5 m)
    m = MultiMatMeshBuilder("Twins_CatchLookoutSpringTerraces", mats)
    m.add_box("travertine_ochre", (15.00, 0.24, 12.00), (0.0, 0.12, 0.0))
    # 3 Cascading white/ochre travertine rimstone pools (drinking -> alkali eye-wash -> hoof-soaking)
    for ti, (tx_p, tz_p, tr_p, th_p, tmat) in enumerate((
        (-3.20, -2.10, 2.45, 1.75, "travertine_white"),
        (-0.45, +0.35, 2.75, 1.22, "travertine_ochre"),
        (+2.45, +2.65, 2.60, 0.76, "travertine_white"),
    )):
        m.add_lathe(tmat, [(0.0, 0.24), (tr_p, 0.24), (tr_p * 0.94, th_p), (tr_p * 0.80, th_p), (tr_p * 0.76, th_p - 0.24), (0.0, th_p - 0.24)], n_seg=22, offset=(tx_p, 0.0, tz_p))
        m.add_cylinder("oasis_water", tr_p * 0.78, tr_p * 0.78, 0.05, n_seg=20, center=(tx_p, th_p - 0.04, tz_p))
    # Sulfur-crowned Lookout Cairn (+X = +5.20, -Z = -3.40, h = 4.50 m) & knotted face-rag post!
    for tier, rc, cnt in ((0, 1.45, 9), (1, 1.05, 7), (2, 0.68, 5)):
        for k in range(cnt):
            a = k * TAU / cnt
            m.add_rock_boulder("columnar_basalt", (0.42, 0.46, 0.38), base_y=0.24 + tier * 0.88, cx=+5.10 + rc * math.cos(a), cz=-3.25 + rc * math.sin(a), seed=910 + tier * 10 + k)
    m.add_rock_boulder("sulfur_yellow", (0.52, 0.82, 0.48), base_y=2.86, cx=+5.10, cz=-3.25, seed=945)
    for px_r in (-5.65, -2.65):
        m.add_cylinder("juniper_timber", 0.075, 0.065, 3.45, n_seg=8, center=(px_r, 1.96, +3.65))
    m.add_tube_between("palm_rope", (-5.65, 3.52, +3.65), (-2.65, 3.48, +3.65), 0.018, n_seg=6)
    for ri in range(6):
        m.add_box("dasri_sadu", (0.36, 0.68, 0.035), (-5.25 + ri * 0.46, 3.12, +3.65))
    roots.append(_ground_and_make_root("Twins_CatchLookoutSpringTerraces", m, "CatchLookoutTerraces", (15.00, 12.00, 4.50)))

    # B7. Twins_ChokeGaugeAndValePortal (11.0 x 8.5 x 5.2 m — EXACT 3.50 m W x 3.20 m H CLEAR GAUGE!)
    # NOTE: Built at exact 1:1 world metres WITHOUT `fit_envelope` scaling so the 3.50 x 3.20 m clear opening is exact to the millimetre!
    m = MultiMatMeshBuilder("Twins_ChokeGaugeAndValePortal", mats)
    # Flanking rubble/basalt portal buttresses OUTSIDE x = +-2.05 m (leaving central floor at y = 0.000 m!)
    for sgn in (-1.0, +1.0):
        m.add_box("titanium_basalt", (3.45, 5.20, 8.50), (sgn * 3.775, 2.60, 0.0))
        # Sooty lamp niche & Two-Horns emblem on portal cheeks
        m.add_sphere("warm_lantern", 0.14, (sgn * 1.98, 1.85, +3.25))
    # Top basalt portal crown ABOVE y = 3.85 m..5.20 m
    m.add_box("titanium_basalt", (4.10, 1.35, 8.50), (0.0, 4.525, 0.0))
    _add_helical_horn(m, "ibex_horn", (-0.36, 4.25, +4.10), sgn_x=-1.0, scale_h=0.82, n_rings=20)
    _add_helical_horn(m, "ibex_horn", (+0.36, 4.25, +4.10), sgn_x=+1.0, scale_h=0.82, n_rings=20)
    # Exact 3.50 m x 3.20 m Timber & Iron Clearance Gauge Frame at z = +2.80 m:
    # Inner faces of vertical posts sit at EXACTLY x = -1.750 m and x = +1.750 m (clear width = 3.500 m)!
    # Bottom face of dangling iron strike-bar sits at EXACTLY y = +3.200 m above ground y = 0.000 m!
    for sgn in (-1.0, +1.0):
        # Post width 0.24 m centered at x = sgn * 1.870 -> inner face at +-1.750 m!
        m.add_box("juniper_timber", (0.24, 3.85, 0.26), (sgn * 1.870, 1.925, +2.80))
        m.add_tube_between("riveted_iron", (sgn * 1.35, 3.85, +2.80), (sgn * 1.35, 3.32, +2.80), 0.018, n_seg=6)
    # Dangling Strike-Bar: height 0.12 m centered at y = 3.260 -> bottom face at EXACTLY y = 3.200 m!
    m.add_box("riveted_iron", (3.44, 0.12, 0.14), (0.0, 3.260, +2.80))
    m.add_quad_panel("four_tongue_board", 1.85, 0.56, center=(0.0, 4.35, +4.28))

    # Programmatic verification of exact 3.50 x 3.20 m clear passage before grounding!
    all_choke_pts = np.vstack([np.vstack(v) for v in m._pos.values()])
    in_opening = (np.abs(all_choke_pts[:, 0]) < 1.745) & (all_choke_pts[:, 1] > 0.005) & (all_choke_pts[:, 1] < 3.195)
    assert not np.any(in_opening), f"Twins_ChokeGaugeAndValePortal: {int(in_opening.sum())} vertices intrude into 3.50x3.20 m clear gauge!"
    roots.append(_ground_and_make_root(
        "Twins_ChokeGaugeAndValePortal", m, "ChokeGaugePortal", None,
        custom_colliders=[
            ("WestCheek", (3.50, 5.20, 8.50), 0.0, -3.75, 0.0),
            ("EastCheek", (3.50, 5.20, 8.50), 0.0, +3.75, 0.0),
        ],
    ))

    # B8. Twins_SkylightBreakdownLadder (12.0 x 8.0 x 9.0 m)
    m = MultiMatMeshBuilder("Twins_SkylightBreakdownLadder", mats)
    m.add_box("titanium_basalt", (12.00, 0.28, 8.00), (0.0, 0.14, 0.0))
    # Collapsed skylight breakdown rubble cone + ochre/green cave-lichen rim collar at y = 8.40..9.00 m
    for ri in range(18):
        ang = ri * TAU / 18.0
        rad = 2.85 - (ri % 3) * 0.72
        m.add_rock_boulder("columnar_basalt", (1.15, 0.95 + 0.45 * (ri % 3), 1.05), base_y=0.24, cx=rad * math.cos(ang) - 1.15, cz=rad * math.sin(ang) * 0.75, seed=1010 + ri)
    m.add_torus("titanium_basalt", 3.45, 0.58, n_maj=22, n_min=8, offset=(0.0, 8.42, 0.0))
    m.add_torus("cave_lichen_ochre", 2.98, 0.24, n_maj=22, n_min=6, offset=(0.0, 8.28, 0.0))
    # Multi-stage notched juniper mule-ramp & 8.6 m timber skylight ladder!
    m.add_box("juniper_timber", (6.80, 0.22, 1.85), (+1.45, 2.35, +1.85), rot=rot_z(0.54))
    for sx_st in (-0.42, +0.42):
        m.add_tube_between("juniper_timber", (+2.65, 0.28, sx_st - 0.85), (-0.85, 8.55, sx_st - 0.85), 0.075, 0.065, n_seg=8)
    for rk in range(22):
        u = (rk + 0.5) / 22.0
        lx = 2.65 + (-0.85 - 2.65) * u
        ly = 0.28 + (8.55 - 0.28) * u
        m.add_cylinder("juniper_timber", 0.036, 0.036, 0.92, n_seg=8, axis="z", center=(lx, ly, -0.85))
    roots.append(_ground_and_make_root("Twins_SkylightBreakdownLadder", m, "SkylightLadder", (12.00, 8.00, 9.00)))

    # B9. Twins_ThreeBreathsWindbreakBothy (13.0 x 8.0 x 3.8 m)
    m = MultiMatMeshBuilder("Twins_ThreeBreathsWindbreakBothy", mats)
    m.add_box("titanium_basalt", (13.00, 0.24, 8.00), (0.0, 0.12, 0.0))
    # Upwind stacked basalt windbreak wall w/ directional rime feathers + boulder-chained storm bothy + mule bone cairn!
    m.add_box("columnar_basalt", (11.80, 2.55, 0.78), (0.0, 1.51, -3.20))
    for fi in range(10):
        m.add_crystal_prism("rime_ice", (-4.80 + fi * 1.06, 1.35 + 0.22 * (fi % 3), -3.58), (0.0, 0.18, -0.98), 0.12, 0.88, n_sides=5)
    m.add_box("granite_coursed", (5.80, 2.45, 3.60), (-1.85, 1.46, +0.55))
    m.add_box("titanium_basalt", (6.20, 0.34, 3.95), (-1.85, 2.86, +0.55), rot=rot_x(0.12))
    for cx_ch in (-3.85, -1.85, +0.15):
        m.add_tube_between("riveted_iron", (cx_ch, 3.10, +0.55), (cx_ch, 0.45, +2.85), 0.034, n_seg=6)
        m.add_rock_boulder("columnar_basalt", (0.45, 0.38, 0.42), base_y=0.22, cx=cx_ch, cz=+2.95, seed=1110 + int(cx_ch * 10))
    for bi in range(8):
        m.add_rock_boulder("bleached_bone", (0.28, 0.20, 0.24), base_y=0.22 + 0.12 * (bi // 4), cx=+4.15 + 0.35 * (bi % 3), cz=+1.25 + 0.32 * (bi // 3), seed=1150 + bi)
    roots.append(_ground_and_make_root("Twins_ThreeBreathsWindbreakBothy", m, "ThreeBreathsBothy", (13.00, 8.00, 3.80)))

    # B10. Twins_NorthBasaltArchMouth (22.0 x 10.0 x 18.0 m)
    m = MultiMatMeshBuilder("Twins_NorthBasaltArchMouth", mats)
    m.add_box("titanium_basalt", (22.00, 0.45, 10.00), (0.0, 0.225, 0.0))
    # Monumental 18 m Hexagonal Columnar-Basalt Lava-Tube North Arch Portal!
    for ai in range(20):
        a0, a1 = math.pi * (ai / 20.0), math.pi * ((ai + 1) / 20.0)
        x0, y0_a = 9.40 * math.cos(a0), 0.40 + 16.40 * math.sin(a0)
        x1, y1_a = 9.40 * math.cos(a1), 0.40 + 16.40 * math.sin(a1)
        seg_w = math.hypot(x1 - x0, y1_a - y0_a) * 1.12
        m.add_box("columnar_basalt", (seg_w, 1.85, 8.60), (0.5 * (x0 + x1), 0.5 * (y0_a + y1_a), -0.40), rot=rot_z(math.atan2(y1_a - y0_a, x1 - x0)))
    # Organ-pipe hexagonal basalt columns flanking the mouth + threshold cairn!
    for sgn in (-1.0, +1.0):
        for ci in range(6):
            ch = 5.50 + ci * 1.85
            m.add_cylinder("columnar_basalt", 0.58, 0.56, ch, n_seg=6, smooth=False, center=(sgn * (10.20 - ci * 0.48), 0.45 + 0.5 * ch, +3.60 - ci * 0.35))
    m.add_rock_boulder("travertine_ochre", (0.95, 1.45, 0.85), base_y=0.42, cx=+4.85, cz=+3.85, seed=1201)
    roots.append(_ground_and_make_root(
        "Twins_NorthBasaltArchMouth", m, "NorthBasaltArch", (22.00, 10.00, 18.00),
        custom_colliders=[
            ("WestArchPier", (4.20, 8.50, 9.20), 0.0, -8.80, 0.0),
            ("EastArchPier", (4.20, 8.50, 9.20), 0.0, +8.80, 0.0),
        ],
    ))

    # B11. Twins_RedCisternAmbushCourt (14.0 x 11.0 x 5.0 m)
    m = MultiMatMeshBuilder("Twins_RedCisternAmbushCourt", mats)
    m.add_box("titanium_basalt", (14.00, 0.26, 11.00), (0.0, 0.13, 0.0))
    # Fortified murder-slit basalt parapet walls + Red Cistern basin + counterfeit tally post & pried-open strongboxes!
    for sgn in (-1.0, +1.0):
        m.add_box("izani_brick", (0.85, 4.70, 9.80), (sgn * 6.35, 2.61, 0.0))
        for mz in (-3.20, 0.0, +3.20):
            m.add_box("titanium_basalt", (0.95, 1.25, 0.42), (sgn * 6.35, 3.15, mz))
    m.add_box("izani_brick", (5.20, 0.82, 3.80), (0.0, 0.67, -2.65))
    m.add_box("oasis_water", (4.40, 0.06, 3.00), (0.0, 1.04, -2.65))
    m.add_cylinder("juniper_timber", 0.095, 0.080, 3.25, n_seg=8, center=(-3.45, 1.88, +2.45))
    for cx_sb, cz_sb in ((+2.45, +1.85), (+3.95, +2.75)):
        m.add_box("riveted_iron", (1.05, 0.58, 0.72), (cx_sb, 0.55, cz_sb))
        m.add_box("riveted_iron", (1.05, 0.08, 0.72), (cx_sb, 1.02, cz_sb - 0.28), rot=rot_x(-0.85))
    roots.append(_ground_and_make_root(
        "Twins_RedCisternAmbushCourt", m, "RedCisternAmbush", (14.00, 11.00, 5.00),
        custom_colliders=[
            ("WestParapet", (1.10, 4.80, 9.80), 0.0, -6.35, 0.0),
            ("EastParapet", (1.10, 4.80, 9.80), 0.0, +6.35, 0.0),
        ],
    ))

    # B12. Twins_GuidesNeedleRimeSlot (11.0 x 8.5 x 5.6 m)
    m = MultiMatMeshBuilder("Twins_GuidesNeedleRimeSlot", mats)
    m.add_box("titanium_basalt", (11.00, 0.24, 8.50), (0.0, 0.12, 0.0))
    # Narrow 1.2 m rime-encrusted basalt cleft slot with a wedged, frost-locked high-wagon!
    for sgn in (-1.0, +1.0):
        m.add_box("columnar_basalt", (4.65, 5.35, 8.10), (sgn * 2.95, 2.91, 0.0))
        for fi in range(6):
            m.add_crystal_prism("rime_ice", (sgn * 0.65, 1.25 + fi * 0.68, -2.80 + fi * 1.10), (-sgn * 0.92, 0.22, 0.10), 0.14, 0.62, n_sides=5)
    m.add_box("cedar_carved", (1.52, 1.38, 3.60), (0.0, 1.85, +0.45), rot=rot_z(0.18) @ rot_x(-0.08))
    m.add_box("tarred_canvas", (0.78, 0.56, 0.88), (+0.12, 0.52, +2.85))
    roots.append(_ground_and_make_root("Twins_GuidesNeedleRimeSlot", m, "GuidesNeedleSlot", (11.00, 8.50, 5.60)))

    # B13. Twins_RockfallTimberGallery (13.0 x 7.5 x 4.8 m)
    m = MultiMatMeshBuilder("Twins_RockfallTimberGallery", mats)
    m.add_box("titanium_basalt", (13.00, 0.26, 7.50), (0.0, 0.13, 0.0))
    # Cliff basalt wall (-Z) + heavy slanted larch/juniper avalanche shed gallery w/ cushioned rockfall boulders on roof!
    m.add_box("columnar_basalt", (12.80, 4.54, 1.45), (0.0, 2.53, -2.95))
    for px_g in np.linspace(-5.60, +5.60, 7):
        m.add_box("juniper_timber", (0.28, 3.35, 0.28), (float(px_g), 1.93, +2.45))
        m.add_tube_between("juniper_timber", (float(px_g), 1.65, +2.45), (float(px_g), 3.65, +0.25), 0.11, n_seg=8)
    m.add_box("juniper_timber", (12.80, 0.32, 5.85), (0.0, 4.02, -0.15), rot=rot_x(0.24))
    for bi in range(9):
        bx_r = -4.80 + bi * 1.20
        m.add_rock_boulder("granite_coursed", (0.48, 0.36, 0.44), base_y=4.05, cx=bx_r, cz=-0.45 + 0.35 * ((bi % 3) - 1), seed=1310 + bi)
    roots.append(_ground_and_make_root(
        "Twins_RockfallTimberGallery", m, "RockfallGallery", (13.00, 7.50, 4.80),
        custom_colliders=[("CliffBackWall", (12.80, 4.70, 1.60), 0.0, 0.0, -2.95)],
    ))

    # B14. Twins_CliffCutPassingBay (14.0 x 6.5 x 4.2 m)
    m = MultiMatMeshBuilder("Twins_CliffCutPassingBay", mats)
    m.add_box("titanium_basalt", (14.00, 0.28, 6.50), (0.0, 0.14, 0.0))
    # Hand-chiseled cliff overhang (-Z) + outer dry-stone retaining parapet (+Z) w/ iron mule tether rings & distance bollard!
    m.add_box("columnar_basalt", (13.80, 3.92, 1.35), (0.0, 2.24, -2.55))
    m.add_box("granite_coursed", (12.60, 1.12, 0.68), (0.0, 0.84, +2.85))
    for tx_r in np.linspace(-4.80, +4.80, 6):
        m.add_torus("riveted_iron", 0.11, 0.024, n_maj=12, n_min=5, axis="z", offset=(float(tx_r), 1.45, -1.82))
    m.add_lathe("izani_ashlar", [(0.36, 0.28), (0.28, 1.95), (0.0, 2.15)], n_seg=8, smooth_radial=False, offset=(+5.85, 0.0, +2.45))
    m.add_quad_panel("four_tongue_board", 1.35, 0.85, center=(0.0, 1.85, -1.84))
    roots.append(_ground_and_make_root("Twins_CliffCutPassingBay", m, "CliffPassingBay", (14.00, 6.50, 4.20)))

    return roots


# ==============================================================================
# 5. PACK C: `east_abyss_trailside_kit.glb` (5 ROOTS)
# ==============================================================================

def build_pack_c_east_abyss_trailside(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    # C1. Verge_HairpinPorterRestShrine (5.8 x 4.2 x 3.4 m)
    m = MultiMatMeshBuilder("Verge_HairpinPorterRestShrine", mats)
    m.add_box("izani_ashlar", (5.80, 0.24, 4.20), (0.0, 0.12, 0.0))
    # Shoulder-height stone & timber porter pack-resting ledge (y = 1.15 m) + hyperbaric damped brass shrine lamp!
    m.add_box("granite_coursed", (3.60, 0.92, 0.72), (-0.85, 0.70, -0.85))
    m.add_box("cedar_carved", (3.76, 0.10, 0.82), (-0.85, 1.20, -0.85))
    m.add_box("yuni_tiebele", (1.45, 2.65, 1.25), (+1.85, 1.56, -0.65))
    m.add_box("zsolnay_teal", (1.68, 0.28, 1.48), (+1.85, 3.02, -0.65))
    m.add_cylinder("cast_bronze", 0.14, 0.12, 0.36, n_seg=12, center=(+1.85, 3.32, -0.65))
    m.add_sphere("warm_lantern", 0.14, (+1.85, 2.05, +0.05))
    m.add_quad_panel("tabist_stele_face", 0.92, 1.10, center=(+1.85, 1.45, -0.01))
    roots.append(_ground_and_make_root("Verge_HairpinPorterRestShrine", m, "VergePorterShrine", (5.80, 4.20, 3.40)))

    # C2. Verge_RustedFunicularCarWreck (7.2 x 4.6 x 3.8 m)
    m = MultiMatMeshBuilder("Verge_RustedFunicularCarWreck", mats)
    m.add_box("titanium_basalt", (7.20, 0.24, 4.60), (0.0, 0.12, 0.0))
    # Canted incline funicular steel cable-car body seated firmly on crushed rubble bed + snapped spinner-cord hawser!
    c_rot = rot_z(-0.22) @ rot_x(0.08)
    m.add_box("riveted_iron", (4.40, 2.25, 2.35), (-0.55, 1.58, 0.0), rot=c_rot)
    for wx_f in (-2.15, +1.05):
        m.add_torus("riveted_iron", 0.42, 0.065, n_maj=14, n_min=6, axis="z", offset=(wx_f, 0.64, +1.22))
        m.add_torus("riveted_iron", 0.42, 0.065, n_maj=14, n_min=6, axis="z", offset=(wx_f, 0.64, -1.22))
    m.add_polyline_tube("spinner_cable", [(-2.65, 2.45, 0.0), (+0.85, 1.15, +0.65), (+2.95, 0.32, +1.25)], radius=0.038)
    for dx_d, dz_d in ((+2.45, -0.85), (+2.95, +0.15)):
        m.add_cylinder("riveted_iron", 0.30, 0.30, 0.88, n_seg=12, center=(dx_d, 0.68, dz_d))
    roots.append(_ground_and_make_root("Verge_RustedFunicularCarWreck", m, "VergeFunicularWreck", (7.20, 4.60, 3.80)))

    # C3. EastAbyss_EvaporiteTifinaghMilestone (3.8 x 3.2 x 3.6 m)
    m = MultiMatMeshBuilder("EastAbyss_EvaporiteTifinaghMilestone", mats)
    m.add_box("titanium_basalt", (3.80, 0.24, 3.20), (0.0, 0.12, 0.0))
    m.add_lathe("halite_pink", [(0.82, 0.24), (0.68, 1.65), (0.52, 3.12), (0.0, 3.25)], n_seg=8, smooth_radial=False, offset=(-0.35, 0.0, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        m.add_quad_panel("tabist_stele_face", 0.64, 1.35, center=(-0.35 + 0.62 * math.sin(a), 1.65, 0.62 * math.cos(a)), rot=rot_y(a))
    # Tabist Star бронze finial + damped hyperbaric brass shroud-lantern!
    m.add_torus("cast_bronze", 0.26, 0.035, n_maj=16, n_min=5, axis="z", offset=(-0.35, 3.45, 0.0))
    m.add_cylinder("cast_bronze", 0.065, 0.055, 2.15, n_seg=10, center=(+1.05, 1.31, +0.35))
    m.add_sphere("warm_lantern", 0.15, (+1.05, 2.48, +0.35))
    roots.append(_ground_and_make_root("EastAbyss_EvaporiteTifinaghMilestone", m, "EvaporiteMilestone", (3.80, 3.20, 3.60)))

    # C4. ReedLake_PumaProwMooringAndMudHearth (8.5 x 6.2 x 3.4 m — mandatory lake-mud fire pad, 0 totems!)
    m = MultiMatMeshBuilder("ReedLake_PumaProwMooringAndMudHearth", mats)
    m.add_box("totora_reed", (8.50, 0.26, 6.20), (0.0, 0.13, 0.0))
    # Bundled totora-reed skiff w/ curved raised puma-prow moored alongside reed island (+Z)
    prow_pts = [(-3.10 + 5.80 * (k / 10.0), 0.56 + 1.35 * ((k / 10.0) ** 2.6), +1.95) for k in range(11)]
    for rz_off in (-0.36, 0.0, +0.36):
        m.add_polyline_tube("totora_reed", [(x, y, z + rz_off) for x, y, z in prow_pts], radius=0.24 if rz_off != 0 else 0.18, n_seg=10)
    # Chakana-banded mooring posts (0 totems/formlines!) + mandatory raised lake-mud fire pad (`lake_mud_pad`)!
    for px_m in (-2.45, +1.85):
        m.add_cylinder("juniper_timber", 0.12, 0.10, 2.95, n_seg=10, center=(px_m, 1.72, +0.65))
        m.add_cylinder("reedlake_chakana", 0.13, 0.13, 0.55, n_seg=12, center=(px_m, 2.35, +0.65))
    m.add_cylinder("lake_mud_pad", 1.45, 1.28, 0.34, n_seg=18, center=(-0.45, 0.43, -1.45))
    m.add_torus("lake_mud_pad", 0.78, 0.14, n_maj=16, n_min=6, offset=(-0.45, 0.62, -1.45))
    m.add_sphere("ember_hearth", 0.42, (-0.45, 0.66, -1.45), scale_xyz=(1.1, 0.4, 1.1))
    roots.append(_ground_and_make_root("ReedLake_PumaProwMooringAndMudHearth", m, "ReedLakeMooringHearth", (8.50, 6.20, 3.40)))

    # C5. Tabisti_TrencadisWayfountain (5.6 x 4.8 x 4.2 m — strictly 0 scrap salvage!)
    m = MultiMatMeshBuilder("Tabisti_TrencadisWayfountain", mats)
    m.add_box("tabisti_trencadis", (5.60, 0.24, 4.80), (0.0, 0.12, 0.0))
    m.add_box("qadad_whitewash", (3.60, 2.85, 1.65), (0.0, 1.66, -0.85))
    m.add_lathe("zsolnay_teal", [(2.15, 3.08), (1.68, 3.72), (0.58, 4.12), (0.0, 4.20)], n_seg=16, offset=(0.0, 0.0, -0.55))
    m.add_quad_panel("tabist_stele_face", 2.25, 1.25, center=(0.0, 2.15, +0.01))
    m.add_lathe("tabisti_trencadis", [(0.0, 0.24), (1.45, 0.24), (1.52, 0.88), (1.28, 0.88), (1.22, 0.38), (0.0, 0.38)], n_seg=16, offset=(0.0, 0.0, +0.95))
    m.add_cylinder("oasis_water", 1.26, 1.26, 0.05, n_seg=16, center=(0.0, 0.82, +0.95))
    m.add_cylinder("cast_bronze", 0.055, 0.038, 0.36, n_seg=10, axis="z", center=(0.0, 1.28, +0.16))
    m.add_sphere("warm_lantern", 0.14, (+1.48, 2.45, +0.12))
    roots.append(_ground_and_make_root("Tabisti_TrencadisWayfountain", m, "TabistiWayfountain", (5.60, 4.80, 4.20)))

    return roots


# ==============================================================================
# 6. PACK D: `coyote_outlands_trailside_kit.glb` (6 ROOTS — STRICT 0 GOLDEN FEATHERS!)
# ==============================================================================

def build_pack_d_coyote_trailside(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    # D1. Coyote_RunnerBirdRoadfootShrine (5.4 x 4.4 x 3.6 m — Runner-Bird effigy + white/black ostrich plumes ONLY!)
    m = MultiMatMeshBuilder("Coyote_RunnerBirdRoadfootShrine", mats)
    m.add_box("zabur_mudbrick", (5.40, 0.24, 4.40), (0.0, 0.12, 0.0))
    m.add_box("coyote_kilim", (3.80, 0.08, 2.80), (0.0, 0.28, +0.20))
    m.add_box("columnar_basalt", (1.85, 1.65, 1.35), (0.0, 1.06, -0.65))
    m.add_quad_panel("coyote_hum_face", 1.48, 1.15, center=(0.0, 1.10, +0.05))
    # Sculpted Cast-Bronze Cursorial Runner-Bird Effigy atop altar (long legs, forward sprint neck, crest)!
    for sx_l in (-0.12, +0.12):
        m.add_tube_between("cast_bronze", (sx_l, 1.88, -0.65), (sx_l, 2.48, -0.58), 0.028, n_seg=8)
    m.add_sphere("cast_bronze", 0.28, (0.0, 2.62, -0.62), scale_xyz=(0.72, 0.78, 1.45))
    m.add_tube_between("cast_bronze", (0.0, 2.74, -0.32), (0.0, 3.26, +0.05), 0.065, 0.042, n_seg=8)
    m.add_tube_between("cast_bronze", (0.0, 3.26, +0.05), (0.0, 3.22, +0.34), 0.042, 0.008, n_seg=8)
    m.add_box("cast_bronze", (0.04, 0.22, 0.58), (0.0, 2.72, -1.12), rot=rot_x(0.24))
    # Flanking priest standards with strictly white & black ostrich plumes (0 golden feathers!)
    for sgn in (-1.0, +1.0):
        m.add_cylinder("cedar_carved", 0.065, 0.052, 2.95, n_seg=10, center=(sgn * 1.85, 1.72, -0.65))
        for pi in range(4):
            pa = pi * TAU / 4.0
            pmat = "ostrich_plume_white" if pi % 2 == 0 else "ostrich_plume_black"
            m.add_box(pmat, (0.12, 0.36, 0.022), (sgn * 1.85 + 0.09 * math.sin(pa), 3.36, -0.65 + 0.09 * math.cos(pa)), rot=rot_y(pa) @ rot_x(0.25))
    roots.append(_ground_and_make_root("Coyote_RunnerBirdRoadfootShrine", m, "CoyoteRunnerShrine", (5.40, 4.40, 3.60)))

    # D2. Coyote_PhoenixCliffAshAltar (6.0 x 4.8 x 3.2 m — STRICTLY 0 FEATHERS OF ANY KIND!)
    m = MultiMatMeshBuilder("Coyote_PhoenixCliffAshAltar", mats)
    m.add_box("columnar_basalt", (6.00, 0.28, 4.80), (0.0, 0.14, 0.0))
    # Stepped high-cliff ash & mutton/seed offering slab + averted-eyes kneeling stones + Ham taboo monolith (0 feathers!)
    m.add_lathe("titanium_basalt", [(0.0, 0.28), (1.95, 0.28), (1.72, 1.05), (1.35, 1.08), (1.28, 0.62), (0.0, 0.62)], n_seg=12, offset=(0.0, 0.0, -0.55))
    m.add_cylinder("soda_ash", 1.28, 1.28, 0.08, n_seg=14, center=(0.0, 0.72, -0.55))
    for bx_o in (-0.85, +0.85):
        m.add_lathe("emerald_schist", [(0.0, 0.76), (0.28, 0.78), (0.34, 0.96), (0.0, 0.96)], n_seg=12, offset=(bx_o, 0.0, -0.55))
    m.add_lathe("columnar_basalt", [(0.68, 0.28), (0.52, 2.85), (0.32, 3.18), (0.0, 3.20)], n_seg=8, smooth_radial=False, offset=(0.0, 0.0, -1.85))
    m.add_quad_panel("coyote_hum_face", 0.88, 1.45, center=(0.0, 1.85, -1.28))
    roots.append(_ground_and_make_root("Coyote_PhoenixCliffAshAltar", m, "CoyotePhoenixAshAltar", (6.00, 4.80, 3.20)))

    # D3. Coyote_HumContourMilestoneAndSeam (4.2 x 3.2 x 3.1 m)
    m = MultiMatMeshBuilder("Coyote_HumContourMilestoneAndSeam", mats)
    m.add_box("columnar_basalt", (4.20, 0.24, 3.20), (0.0, 0.12, 0.0))
    m.add_rock_boulder("emerald_schist", (1.25, 0.95, 0.95), base_y=0.22, cx=+0.95, cz=-0.20, seed=1401)
    m.add_box("turquoise_vein", (1.45, 0.18, 0.22), (+0.95, 0.95, +0.42), rot=rot_z(0.32))
    m.add_lathe("columnar_basalt", [(0.62, 0.24), (0.50, 2.75), (0.28, 3.08), (0.0, 3.10)], n_seg=6, smooth_radial=False, offset=(-0.85, 0.0, 0.0))
    m.add_quad_panel("coyote_hum_face", 0.72, 1.65, center=(-0.85, 1.68, +0.52))
    roots.append(_ground_and_make_root("Coyote_HumContourMilestoneAndSeam", m, "CoyoteHumMilestone", (4.20, 3.20, 3.10)))

    # D4. Coyote_TrickstersHouseShunRing (8.0 x 8.0 x 3.2 m — 0 feathers!)
    m = MultiMatMeshBuilder("Coyote_TrickstersHouseShunRing", mats)
    m.add_cylinder("zabur_mudbrick", 4.00, 3.92, 0.18, n_seg=20, center=(0.0, 0.09, 0.0))
    # Central half-buried taboo Ancient white-alloy ruin shard ringed by 7 inward-leaning horned bucranium shun stakes!
    m.add_box("ancient_white_alloy", (1.35, 2.15, 0.42), (0.0, 1.15, 0.0), rot=rot_z(0.28) @ rot_x(-0.18))
    for k in range(7):
        a = k * TAU / 7.0
        px_s, pz_s = 3.15 * math.sin(a), 3.15 * math.cos(a)
        m.add_tube_between("columnar_basalt", (px_s, 0.16, pz_s), (px_s * 0.84, 2.65, pz_s * 0.84), 0.14, 0.10, n_seg=6)
        m.add_sphere("bleached_bone", 0.18, (px_s * 0.84, 2.72, pz_s * 0.84), scale_xyz=(0.85, 1.1, 1.2))
        for sgn in (-1.0, +1.0):
            _add_helical_horn(m, "ibex_horn", (px_s * 0.84 + sgn * 0.08 * math.cos(a), 2.78, pz_s * 0.84 - sgn * 0.08 * math.sin(a)), sgn_x=sgn, scale_h=0.45, n_rings=12)
    roots.append(_ground_and_make_root("Coyote_TrickstersHouseShunRing", m, "CoyoteShunRing", (8.00, 8.00, 3.20)))

    # D5. Coyote_OutlandGateSeedBurnPit (6.4 x 5.4 x 2.9 m — 0 feathers!)
    m = MultiMatMeshBuilder("Coyote_OutlandGateSeedBurnPit", mats)
    m.add_box("columnar_basalt", (6.40, 0.22, 5.40), (0.0, 0.11, 0.0))
    m.add_lathe("granite_coursed", [(0.0, 0.22), (1.85, 0.22), (1.72, 0.92), (1.35, 0.92), (1.28, 0.36), (0.0, 0.36)], n_seg=18, offset=(-0.55, 0.0, +0.20))
    m.add_cylinder("ember_hearth", 1.28, 1.28, 0.08, n_seg=16, center=(-0.55, 0.56, +0.20))
    # Pelt-combing & quarantine inspection gallows w/ bronze hooks (+X = +2.05)
    for sz_p in (-1.65, +1.65):
        m.add_box("cedar_carved", (0.20, 2.55, 0.20), (+2.05, 1.49, sz_p))
    m.add_box("cedar_carved", (0.24, 0.20, 3.65), (+2.05, 2.80, 0.0))
    for hz in (-1.10, -0.35, +0.40, +1.15):
        m.add_torus("cast_bronze", 0.09, 0.02, n_maj=10, n_min=5, axis="x", offset=(+2.05, 2.58, hz))
    m.add_quad_panel("coyote_hum_face", 1.15, 0.78, center=(-0.55, 0.95, -2.15))
    roots.append(_ground_and_make_root("Coyote_OutlandGateSeedBurnPit", m, "CoyoteSeedBurnPit", (6.40, 5.40, 2.90)))

    # D6. Coyote_MarkedOstrichEggCache (4.4 x 3.8 x 2.4 m — 0 feathers!)
    m = MultiMatMeshBuilder("Coyote_MarkedOstrichEggCache", mats)
    m.add_box("zabur_mudbrick", (4.40, 0.20, 3.80), (0.0, 0.10, 0.0))
    # Half-sunken stoneslab cist + kilim/arish sun-hood sheltering 8 wax-stoppered ivory ostrich-egg canteens!
    m.add_box("columnar_basalt", (2.65, 0.72, 2.15), (0.0, 0.56, 0.0))
    m.add_box("soda_ash", (2.15, 0.08, 1.65), (0.0, 0.86, 0.0))
    for ei in range(8):
        ex = -0.78 + (ei % 4) * 0.52
        ez = -0.38 + (ei // 4) * 0.76
        m.add_sphere("ostrich_eggshell", 0.14, (ex, 1.02, ez), scale_xyz=(0.88, 1.18, 0.88))
        m.add_cylinder("turquoise_vein", 0.032, 0.026, 0.06, n_seg=8, center=(ex, 1.20, ez))
    for sx_h in (-1.45, +1.45):
        for sz_h, hh in ((-1.15, 2.15), (+1.15, 1.65)):
            m.add_cylinder("juniper_timber", 0.055, 0.048, hh, n_seg=8, center=(sx_h, 0.20 + 0.5 * hh, sz_h))
    m.add_box("coyote_kilim", (3.30, 0.08, 2.75), (0.0, 2.12, 0.0), rot=rot_x(0.20))
    m.add_quad_panel("coyote_hum_face", 0.85, 0.55, center=(0.0, 0.58, +1.10))
    roots.append(_ground_and_make_root("Coyote_MarkedOstrichEggCache", m, "CoyoteEggCache", (4.40, 3.80, 2.40)))

    return roots


# ==============================================================================
# 7. EXPORT & VERIFY ALL 4 PACKS (47 ROOTS TOTAL)
# ==============================================================================

def _export_and_verify_pack(
    out_path: Path, scene_name: str, roots: List[SceneNodeSpec],
    mats: Dict[str, PBRMatSpec], is_coyote: bool = False,
) -> Dict[str, Any]:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    tot_tris, tot_bytes, stats = export_pbr_setpieces_glb(
        out_path, scene_name, roots, mats, f"Krator build_catch_twins_compounds.py#{scene_name}"
    )
    gjson = assert_glb_100pct_pbr(out_path)
    all_node_names = [n.get("name", "") for n in gjson["nodes"]]
    assert len(all_node_names) == len(set(all_node_names)), f"{out_path.name}: duplicate node names!"

    for nm, tris, bmin, bmax in stats:
        assert abs(float(bmin[1])) <= 0.005, f"{out_path.name}/{nm}: min_y={bmin[1]:.5f} violates 0.000!"

    if is_coyote:
        # Enforce 0 golden feathers across the entire pack AND 0 feathers of any kind on Coyote_PhoenixCliffAshAltar!
        mats_g = gjson["materials"]
        meshes_g = gjson["meshes"]
        nodes_g = gjson["nodes"]
        for mrec in mats_g:
            mnm = mrec["name"].lower()
            assert "gold" not in mnm and "phoenix" not in mnm, f"Taboo golden material {mnm} in {out_path.name}!"
        for rn_i in gjson["scenes"][0]["nodes"]:
            rn = nodes_g[rn_i]
            if rn["name"] == "Coyote_PhoenixCliffAshAltar":
                if "mesh" in rn:
                    for pr in meshes_g[rn["mesh"]]["primitives"]:
                        mnm = mats_g[pr["material"]]["name"].lower()
                        assert "plume" not in mnm and "feather" not in mnm, (
                            f"Coyote_PhoenixCliffAshAltar used taboo feather material {mnm}!"
                        )

    return {
        "path": out_path.relative_to(REPO_ROOT).as_posix(),
        "roots": len(stats),
        "tris": tot_tris,
        "mib": round(tot_bytes / (1024.0 * 1024.0), 3),
        "stats": stats,
    }


def main() -> None:
    print("=== Building Wave W3: Catch/Twins Compounds + East Abyss & Coyote Trailside Packs (47 Roots, 100% PBR) ===")
    mats = build_compounds_mat_specs()

    packs = [
        _export_and_verify_pack(
            OUT_CATCH / "catch_oases_and_stops_compounds.glb",
            "CatchOasesAndStopsCompounds",
            build_pack_a_catch_compounds(mats),
            mats,
        ),
        _export_and_verify_pack(
            OUT_CATCH / "twins_passes_compounds.glb",
            "TwinsPassesCompounds",
            build_pack_b_twins_compounds(mats),
            mats,
        ),
        _export_and_verify_pack(
            OUT_TABISTI / "east_abyss_trailside_kit.glb",
            "EastAbyssTrailsideKit",
            build_pack_c_east_abyss_trailside(mats),
            mats,
        ),
        _export_and_verify_pack(
            OUT_COYOTE / "coyote_outlands_trailside_kit.glb",
            "CoyoteOutlandsTrailsideKit",
            build_pack_d_coyote_trailside(mats),
            mats,
            is_coyote=True,
        ),
    ]

    grand_roots = 0
    grand_tris = 0
    for pk in packs:
        grand_roots += pk["roots"]
        grand_tris += pk["tris"]
        print(f"\n[PACK] {pk['path']} -> {pk['roots']} roots, {pk['tris']:,d} tris, {pk['mib']:.3f} MiB")
        for nm, tr, bmin, bmax in pk["stats"]:
            sp = bmax - bmin
            print(f"   - {nm:<42s} | {tr:6,d} tris | {sp[0]:5.2f} x {sp[2]:5.2f} x {sp[1]:5.2f} m | min_y={bmin[1]:+.5f}")

    assert grand_roots == 47, f"Expected 47 roots across 4 packs, got {grand_roots}"
    print(f"\n[SUCCESS] All {grand_roots} Compound & Trailside Setpiece Roots built & verified 100% 3-map PBR ({grand_tris:,d} tris)!")


if __name__ == "__main__":
    main()
