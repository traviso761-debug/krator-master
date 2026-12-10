#!/usr/bin/env python3
"""
godot/tools/build_south_rim_extraplanar_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for Subagent 4:

  A1. 7 South Rim (`warden`) & Kraghoul (`kraghoul`) Animated Hero Stations
      (`godot/data/stations/south_rim/<sid>.glb`):
      1. wdn_cliff_counterweight_basket_derrick_rig.glb
      2. wdn_octagon_mist_tea_rolling_roaster_rig.glb
      3. wdn_wallhemp_cliff_rope_laying_jack_rig.glb
      4. wdn_draco_watch_raid_gong_brazier_rig.glb
      5. krg_melinbru_melon_mash_press_vat_rig.glb
      6. krg_giant_refugee_scrap_bellows_forge_rig.glb
      7. krg_notch_gate_tusk_portcullis_winch_rig.glb

  A2. 8 Extraplanar & Basin Anomaly Animated Hero Stations
      (`godot/data/stations/extraplanar/<sid>.glb`):
      1. ext_ophanim_celestial_armillary_shrine_rig.glb
      2. ext_noh_porcelain_seven_mask_chorus_altar_rig.glb
      3. ext_ley_chord_tuning_fork_resonator_rig.glb
      4. ext_phase_anchor_tesseract_pylon_rig.glb
      5. anom_dorado_portal_iris_lock_gantry_rig.glb
      6. anom_stilled_ground_chrono_obelisk_rig.glb
      7. anom_babel_house_non_euclidean_door_rig.glb
      8. anom_lake_that_falls_inverse_siphon_rig.glb

  B. 12 Grounded Trailside & Basin Setpieces
      (`godot/data/props/world/south_rim_extraplanar_trailside_kit.glb`):
      - Warden_BenchLipOctagonWayshrine, Warden_LizardmanRaidHornLookout,
        Warden_HallOfHeroesCivicBierCairn, Warden_SpireLedgeTungangBarterPost
      - Kraghoul_ObsidianAndCarapaceSaddleBarricade, Sunstep_MelinbruOrchardAndDroverTrough
      - Anom_StandaloneFieldPortalDoor, Anom_StilledGroundFrozenCascadeShrine,
        Anom_ThePressPancakedColumnAndPlumb, Anom_BrokenCountryEscherStairFragment,
        Extraplanar_OphanimBrassEyedMonolith, Ley_WaystoneCalibrationCairn

  C. 2 Grounded Modular Trade Cargo GLBs (`godot/data/props/trade/*.glb`):
      - warden_mist_tea_and_saffron_pannier.glb
      - kraghoul_melinbru_and_obsidian_cask.glb

HARD CANON & STRUCTURAL CONTINUITY LAWS:
  - 0% phonetic writing on Warden, Kraghoul, and Extraplanar works!
  - Every station passes `audit_station_16_phases_connected(sid, root)` AND `assert_glb_100pct_pbr()`.
  - Zero disconnected floating pivots or floating static sub-parts on any station or setpiece!
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _station_joint_audit import audit_station_16_phases_connected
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

SOUTH_RIM_STATION_DIR = REPO_ROOT / "godot" / "data" / "stations" / "south_rim"
EXTRAPLANAR_STATION_DIR = REPO_ROOT / "godot" / "data" / "stations" / "extraplanar"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "south_rim_extraplanar_trailside_kit.glb"
TRADE_OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"

EXPECTED_SOUTH_RIM_STATIONS = [
    "wdn_cliff_counterweight_basket_derrick_rig",
    "wdn_octagon_mist_tea_rolling_roaster_rig",
    "wdn_wallhemp_cliff_rope_laying_jack_rig",
    "wdn_draco_watch_raid_gong_brazier_rig",
    "krg_melinbru_melon_mash_press_vat_rig",
    "krg_giant_refugee_scrap_bellows_forge_rig",
    "krg_notch_gate_tusk_portcullis_winch_rig",
]

EXPECTED_EXTRAPLANAR_STATIONS = [
    "ext_ophanim_celestial_armillary_shrine_rig",
    "ext_noh_porcelain_seven_mask_chorus_altar_rig",
    "ext_ley_chord_tuning_fork_resonator_rig",
    "ext_phase_anchor_tesseract_pylon_rig",
    "anom_dorado_portal_iris_lock_gantry_rig",
    "anom_stilled_ground_chrono_obelisk_rig",
    "anom_babel_house_non_euclidean_door_rig",
    "anom_lake_that_falls_inverse_siphon_rig",
]

EXPECTED_12_SETPIECES = [
    "Warden_BenchLipOctagonWayshrine",
    "Warden_LizardmanRaidHornLookout",
    "Warden_HallOfHeroesCivicBierCairn",
    "Warden_SpireLedgeTungangBarterPost",
    "Kraghoul_ObsidianAndCarapaceSaddleBarricade",
    "Sunstep_MelinbruOrchardAndDroverTrough",
    "Anom_StandaloneFieldPortalDoor",
    "Anom_StilledGroundFrozenCascadeShrine",
    "Anom_ThePressPancakedColumnAndPlumb",
    "Anom_BrokenCountryEscherStairFragment",
    "Extraplanar_OphanimBrassEyedMonolith",
    "Ley_WaystoneCalibrationCairn",
]


# ==============================================================================
# 1. 0%-PHONETIC EPIGRAPHY & ROSE-GLASS 1K PAINTERS
# ==============================================================================

def _paint_warden_tapuat_tally(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Warden Tribe carved sandstone & madder plaque: Kimr tapuat square labyrinth meander,
    step-cloud waterfall terrace band, & notched willow hoist-load tally bars (0% letters!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    sand = (206, 156, 102)
    madder = (146, 52, 34)
    verdigris = (68, 162, 136)
    ochre = (222, 164, 48)
    char = (44, 34, 28)

    dc.rectangle([16, 16, S - 16, S - 16], fill=sand, outline=madder, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=22)

    # Top step-cloud & waterfall cascade frieze
    step_w = S // 6
    for i in range(6):
        x0 = 28 + i * (step_w - 8)
        col = madder if i % 2 == 0 else ochre
        for st_i in range(3):
            sw = int((step_w - 16) * (1.0 - st_i * 0.28))
            sh = int(34 * (st_i + 1))
            bx = x0 + ((step_w - 16) - sw) // 2
            dc.rectangle([bx, 138 - sh, bx + sw, 138], fill=col)
            dh.rectangle([bx, 138 - sh, bx + sw, 138], fill=216)

    # Central square-and-cross Hopi/Kimr tapuat labyrinth (never a spiral, 0% phonetic script)
    cx, cy = S // 2, int(S * 0.48)
    for k in range(1, 6):
        rr = k * 42
        dc.rectangle([cx - rr, cy - rr, cx + rr, cy + rr], outline=madder if k % 2 else char, width=10)
        dh.rectangle([cx - rr, cy - rr, cx + rr, cy + rr], outline=228, width=10)
    # Cross entry channels
    dc.rectangle([cx - 10, cy - 220, cx + 10, cy], fill=sand)
    dc.line([(cx, cy - 210), (cx, cy + 40)], fill=verdigris, width=12)
    dc.line([(cx - 84, cy), (cx + 84, cy)], fill=verdigris, width=12)

    # Bottom notched hoist-tally bars
    y_bar = S - 122
    dc.rectangle([58, y_bar, S - 58, y_bar + 54], fill=madder, outline=char, width=6)
    for nx in range(88, S - 80, 44):
        dc.line([(nx, y_bar + 8), (nx, y_bar + 46)], fill=ochre, width=10)
        dh.line([(nx, y_bar + 8), (nx, y_bar + 46)], fill=84, width=10)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_kraghoul_tapuat_hide(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Kraghoul Pueblo painted tusker-rawhide emblem: tapuat labyrinth, obsidian chevron border,
    and notched melinbru cask tallies (0% phonetic script!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    hide = (188, 152, 108)
    ochre_red = (156, 56, 34)
    obsidian = (28, 28, 34)
    kaolin = (234, 226, 206)

    dc.rectangle([14, 14, S - 14, S - 14], fill=hide, outline=obsidian, width=20)
    dh.rectangle([14, 14, S - 14, S - 14], outline=224, width=20)

    # Obsidian sawtooth triangles top & bottom
    for ix in range(8):
        x0 = 32 + ix * ((S - 64) // 8)
        xm = x0 + ((S - 64) // 16)
        x1 = x0 + ((S - 64) // 8)
        dc.polygon([(x0, 34), (x1, 34), (xm, 104)], fill=obsidian if ix % 2 == 0 else ochre_red)
        dc.polygon([(x0, S - 34), (x1, S - 34), (xm, S - 104)], fill=ochre_red if ix % 2 == 0 else obsidian)

    cx, cy = S // 2, S // 2
    for k in range(1, 6):
        rr = k * 38
        dc.arc([cx - rr, cy - rr, cx + rr, cy + rr], start=-70, end=250, fill=obsidian if k % 2 else ochre_red, width=11)
        dh.arc([cx - rr, cy - rr, cx + rr, cy + rr], start=-70, end=250, fill=232, width=11)
    # Frontal lyre-horned Awrog crest above labyrinth
    dc.polygon([(cx - 32, cy - 210), (cx + 32, cy - 210), (cx + 18, cy - 155), (cx - 18, cy - 155)], fill=kaolin, outline=obsidian)
    dc.arc([cx - 120, cy - 260, cx - 10, cy - 170], start=90, end=260, fill=kaolin, width=12)
    dc.arc([cx + 10, cy - 260, cx + 120, cy - 170], start=280, end=90, fill=kaolin, width=12)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.82


def _paint_extraplanar_astrolabe_oculus(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Extraplanar & Valley Anomaly geometric plaque: astrolabe rings, concentric oculi,
    wave-interference circles, and 4D hypercube Schlegel projection (0% human alphabets!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    obs = (22, 24, 32)
    brass = (216, 170, 68)
    gold = (244, 204, 86)
    cyan = (88, 236, 252)
    porc = (238, 234, 226)

    dc.rectangle([16, 16, S - 16, S - 16], fill=obs, outline=brass, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=236, width=22)
    cx, cy = S // 2, S // 2

    # Wave-interference twin offset ring sets
    for ox in (-74, 74):
        for rr in (120, 185, 250):
            dc.ellipse([cx + ox - rr, cy - rr, cx + ox + rr, cy + rr], outline=brass, width=5)

    # Outer graduated geometric astrolabe ring (ticks only, 0% digits/letters!)
    for rr, col, w in ((310, gold, 14), (235, porc, 8), (92, cyan, 12)):
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=col, width=w)
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=238, width=w)
    for ti in range(24):
        ang = ti * TAU / 24.0
        r0 = 282 if ti % 3 == 0 else 294
        p0 = (cx + math.cos(ang) * r0, cy + math.sin(ang) * r0)
        p1 = (cx + math.cos(ang) * 310, cy + math.sin(ang) * 310)
        dc.line([p0, p1], fill=gold, width=6)

    # Central 4D hypercube Schlegel projection + central oculus pupil
    s_o, s_i = 148, 66
    dc.rectangle([cx - s_o, cy - s_o, cx + s_o, cy + s_o], outline=gold, width=9)
    dc.rectangle([cx - s_i, cy - s_i, cx + s_i, cy + s_i], outline=cyan, width=9)
    for sx in (-1, 1):
        for sy in (-1, 1):
            dc.line([(cx + sx * s_o, cy + sy * s_o), (cx + sx * s_i, cy + sy * s_i)], fill=brass, width=7)
    dc.ellipse([cx - 28, cy - 28, cx + 28, cy + 28], fill=cyan, outline=porc, width=6)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


def _paint_stained_rose_window(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Leaded polychrome Extraplanar rose-window glass (0% human letters)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    lead = (38, 40, 46)
    cols = [(204, 44, 82), (56, 118, 214), (228, 158, 42), (146, 68, 198)]
    dc.rectangle([0, 0, S, S], fill=lead)
    cx, cy = S // 2, S // 2
    for k in range(12):
        a0 = k * 30
        dc.pieslice([cx - 340, cy - 340, cx + 340, cy + 340], start=a0, end=a0 + 30, fill=cols[k % 4], outline=lead, width=12)
        dh.pieslice([cx - 340, cy - 340, cx + 340, cy + 340], start=a0, end=a0 + 30, outline=238, width=12)
    for rr, fc in ((190, (82, 224, 242)), (95, (242, 196, 72))):
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=fc, outline=lead, width=14)
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=240, width=14)

    alb[:] = np.asarray(im, np.float32) / 255.0
    rgh[:] = 0.14
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.80


def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Warden Tribe (South Rim 3-Way Synthesis)
        "wdn_sandstone": PBRMatSpec("wdn_sandstone", "wall.warden.carved_chaitya_sandstone", tint=(0.82, 0.62, 0.42), keep=0.58, rough_bias=0.04, metallic=0.00, tile_m=0.85, out_res=1024),
        "wdn_ochre_tile": PBRMatSpec("wdn_ochre_tile", "roof.warden.ochre_glazed_tile", tint=(0.88, 0.62, 0.18), keep=0.52, rough_bias=-0.12, metallic=0.04, tile_m=0.65, out_res=1024),
        "wdn_cedar_red": PBRMatSpec("wdn_cedar_red", "wood.warden.lacquer_cedar_eave", tint=(0.62, 0.22, 0.15), keep=0.52, rough_bias=-0.04, metallic=0.00, tile_m=0.70, out_res=1024),
        "wdn_verdigris": PBRMatSpec("wdn_verdigris", "metal.bronze.verdigris", tint=(0.32, 0.68, 0.58), keep=0.56, rough_bias=-0.04, metallic=0.68, tile_m=0.55, out_res=1024),
        "wdn_bronze": PBRMatSpec("wdn_bronze", "metal.bronze.cast", tint=(0.76, 0.56, 0.26), keep=0.54, rough_bias=-0.08, metallic=0.90, tile_m=0.50, out_res=1024),
        "wdn_bamboo": PBRMatSpec("wdn_bamboo", "wood.bamboo001c", tint=(0.58, 0.68, 0.38), keep=0.58, rough_bias=-0.04, metallic=0.00, tile_m=0.50, out_res=1024),
        "wdn_willow": PBRMatSpec("wdn_willow", "straw.reed.plaited", tint=(0.76, 0.64, 0.42), keep=0.58, rough_bias=0.06, metallic=0.00, tile_m=0.45, out_res=1024),
        "wdn_rope": PBRMatSpec("wdn_rope", "bark.cord.braided", tint=(0.72, 0.60, 0.40), keep=0.60, rough_bias=0.08, metallic=0.00, tile_m=0.35, out_res=1024),
        "wdn_tar_shingle": PBRMatSpec("wdn_tar_shingle", "wood.tarred", tint=(0.24, 0.19, 0.16), keep=0.56, rough_bias=0.02, metallic=0.00, tile_m=0.65, out_res=1024),
        "wdn_conch": PBRMatSpec("wdn_conch", "shell.conch", tint=(0.92, 0.88, 0.78), keep=0.55, rough_bias=-0.10, metallic=0.04, tile_m=0.45, out_res=1024),
        "wdn_saffron_cloth": PBRMatSpec("wdn_saffron_cloth", "cloth.canvas.sail", tint=(0.88, 0.54, 0.16), keep=0.48, rough_bias=0.06, metallic=0.00, tile_m=0.55, out_res=1024),
        # Kraghoul Raider Pueblo (Kimr Megafauna + Fellgang Salvage + Melinbru)
        "krg_basalt": PBRMatSpec("krg_basalt", "rock.granite.tor", tint=(0.36, 0.34, 0.32), keep=0.62, rough_bias=0.08, metallic=0.00, tile_m=0.85, out_res=1024),
        "krg_obsidian": PBRMatSpec("krg_obsidian", "stone.obsidian.pancake_flaked", tint=(0.12, 0.13, 0.16), keep=0.48, rough_bias=-0.22, metallic=0.08, tile_m=0.45, out_res=1024),
        "krg_carapace": PBRMatSpec("krg_carapace", "shell.glyptodont", tint=(0.58, 0.50, 0.38), keep=0.62, rough_bias=0.02, metallic=0.00, tile_m=0.55, out_res=1024),
        "krg_ivory": PBRMatSpec("krg_ivory", "bone.ivory", tint=(0.90, 0.85, 0.74), keep=0.56, rough_bias=-0.06, metallic=0.00, tile_m=0.50, out_res=1024),
        "krg_salvage": PBRMatSpec("krg_salvage", "armor.salvage.tread_plate", tint=(0.38, 0.41, 0.44), keep=0.56, rough_bias=-0.04, metallic=0.86, tile_m=0.60, out_res=1024),
        "krg_rust": PBRMatSpec("krg_rust", "metal.rust.plate", tint=(0.48, 0.26, 0.18), keep=0.60, rough_bias=0.08, metallic=0.58, tile_m=0.60, out_res=1024),
        "krg_larch": PBRMatSpec("krg_larch", "wood.totem.adzed", tint=(0.52, 0.36, 0.22), keep=0.58, rough_bias=0.06, metallic=0.00, tile_m=0.65, out_res=1024),
        "krg_rawhide": PBRMatSpec("krg_rawhide", "leather.buckskin", tint=(0.60, 0.44, 0.28), keep=0.56, rough_bias=0.04, metallic=0.00, tile_m=0.50, out_res=1024),
        "krg_melon": PBRMatSpec("krg_melon", "surface.melon.rind", tint=(0.30, 0.46, 0.24), keep=0.62, rough_bias=-0.06, metallic=0.00, tile_m=0.35, out_res=1024),
        "firebrick": PBRMatSpec("firebrick", "ceramic.terracotta.sooty", tint=(0.62, 0.32, 0.22), keep=0.60, rough_bias=0.10, metallic=0.00, tile_m=0.60, out_res=1024),
        # Extraplanar & Basin Anomalies
        "ext_brass": PBRMatSpec("ext_brass", "metal.brass.burnished", tint=(0.84, 0.66, 0.26), keep=0.50, rough_bias=-0.12, metallic=0.94, tile_m=0.50, out_res=1024),
        "ext_gold": PBRMatSpec("ext_gold", "metal.gold", tint=(0.95, 0.78, 0.30), keep=0.46, rough_bias=-0.18, metallic=0.97, tile_m=0.40, out_res=1024),
        "ext_porcelain": PBRMatSpec("ext_porcelain", "metal.chrome.porcelain", tint=(0.95, 0.94, 0.91), keep=0.45, rough_bias=-0.22, metallic=0.04, tile_m=0.60, out_res=1024),
        "ext_alabaster": PBRMatSpec("ext_alabaster", "stone.alabaster", tint=(0.90, 0.87, 0.82), keep=0.55, rough_bias=-0.08, metallic=0.00, tile_m=0.70, out_res=1024),
        "ext_obsidian": PBRMatSpec("ext_obsidian", "stone.obsidian", tint=(0.10, 0.11, 0.15), keep=0.42, rough_bias=-0.26, metallic=0.36, tile_m=0.60, out_res=1024),
        "ext_basalt_polished": PBRMatSpec("ext_basalt_polished", "stone.basalt.polished", tint=(0.20, 0.22, 0.26), keep=0.55, rough_bias=-0.02, metallic=0.00, tile_m=0.80, out_res=1024),
        "ext_lead": PBRMatSpec("ext_lead", "metal.lead.sheet", tint=(0.34, 0.37, 0.42), keep=0.56, rough_bias=0.02, metallic=0.84, tile_m=0.55, out_res=1024),
        # Emissives
        "ember_glow": PBRMatSpec("ember_glow", "ground.mushroom.glow", tint=(0.96, 0.50, 0.14), keep=0.35, rough_bias=-0.14, metallic=0.00, emissive_factor=[1.65, 0.58, 0.14], tile_m=0.40, out_res=1024),
        "ley_cyan_glow": PBRMatSpec("ley_cyan_glow", "ground.mushroom.glow", tint=(0.42, 0.94, 0.98), keep=0.32, rough_bias=-0.28, metallic=0.06, emissive_factor=[0.42, 1.55, 1.68], tile_m=0.40, out_res=1024),
        "corona_amber_glow": PBRMatSpec("corona_amber_glow", "ground.mushroom.glow", tint=(0.98, 0.72, 0.22), keep=0.34, rough_bias=-0.24, metallic=0.08, emissive_factor=[1.52, 0.92, 0.20], tile_m=0.40, out_res=1024),
        # Custom 0%-phonetic plaques & stained glass
        "plaque_warden": PBRMatSpec("plaque_warden", "wall.warden.carved_chaitya_sandstone", tint=(0.85, 0.85, 0.85), keep=0.18, rough_bias=0.02, metallic=0.04, wrap_repeat=False, out_res=1024, painter=_paint_warden_tapuat_tally),
        "plaque_kraghoul": PBRMatSpec("plaque_kraghoul", "leather.buckskin", tint=(0.85, 0.85, 0.85), keep=0.18, rough_bias=0.05, metallic=0.00, wrap_repeat=False, out_res=1024, painter=_paint_kraghoul_tapuat_hide),
        "plaque_extraplanar": PBRMatSpec("plaque_extraplanar", "metal.brass.burnished", tint=(0.85, 0.85, 0.85), keep=0.18, rough_bias=-0.08, metallic=0.42, wrap_repeat=False, out_res=1024, painter=_paint_extraplanar_astrolabe_oculus),
        "rose_stained_glass": PBRMatSpec("rose_stained_glass", "stone.alabaster", tint=(0.9, 0.9, 0.9), keep=0.12, rough_bias=-0.25, metallic=0.08, emissive_factor=[0.45, 0.32, 0.42], wrap_repeat=False, out_res=1024, painter=_paint_stained_rose_window),
    }


def _ground_min_y_zero(mb: MultiMatMeshBuilder) -> None:
    all_p = np.vstack([np.vstack(v) for v in mb._pos.values()])
    min_y = float(all_p[:, 1].min())
    if abs(min_y) > 1e-7:
        for mat in mb._pos:
            for arr in mb._pos[mat]:
                arr[:, 1] -= min_y


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    col = build_convex_box_collider(col_size, 0.0)
    return [
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=col),
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.35)),
    ]


# ==============================================================================
# 2. 7 SOUTH RIM (`warden`) & KRAGHOUL (`kraghoul`) HERO STATIONS
# ==============================================================================

def build_south_rim_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # 1. wdn_cliff_counterweight_basket_derrick_rig
    sid = "wdn_cliff_counterweight_basket_derrick_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("wdn_sandstone", (2.60, 0.22, 2.00), (0.0, 0.11, 0.0))
    # Twin cave-madder cedar A-frame derrick legs + crosshead + octagonal ochre-glazed cap & verdigris kalasha
    for sx in (-0.86, 0.86):
        st.add_tube_between("wdn_cedar_red", (sx, 0.20, -0.58), (sx * 0.55, 2.58, 0.05), 0.085, 0.070, n_seg=10)
        st.add_tube_between("wdn_cedar_red", (sx, 0.20, 0.58), (sx * 0.55, 2.58, 0.05), 0.085, 0.070, n_seg=10)
    st.add_box("wdn_cedar_red", (1.42, 0.18, 0.24), (0.0, 2.62, 0.05))
    st.add_cylinder("wdn_ochre_tile", 0.72, 0.12, 0.34, n_seg=8, smooth=False, center=(0.0, 2.88, 0.05))
    st.add_lathe("wdn_verdigris", [(0.0, 3.05), (0.10, 3.12), (0.04, 3.24), (0.0, 3.30)], n_seg=14, offset=(0.0, 0.0, 0.05))
    # Z-bearing hanger bracket at x=0.0, y=2.20, z=-0.12 + clevis eye at x=0.38, y=2.52
    st.add_box("wdn_bronze", (0.14, 0.42, 0.08), (0.0, 2.36, -0.14))
    st.add_cylinder("wdn_bronze", 0.075, 0.075, 0.08, n_seg=12, center=(0.38, 2.52, 0.05))
    st.add_quad_panel("plaque_warden", 0.44, 0.44, (-0.68, 1.18, 0.42))
    _ground_min_y_zero(st)

    pv_sheave = MultiMatMeshBuilder("Mesh_SheavePulley", mats)
    pv_sheave.add_cylinder("wdn_bronze", 0.045, 0.045, 0.22, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    pv_sheave.add_annulus("wdn_bronze", 0.14, 0.22, -0.030, 0.030, n_seg=22, axis="z", offset=(0.0, 0.0, 0.05))
    pv_sheave.add_box("wdn_bronze", (0.38, 0.04, 0.025), (0.0, 0.0, 0.05))

    pv_basket = MultiMatMeshBuilder("Mesh_HoistBasket", mats)
    # Central taut wallhemp cable (r=0.020 <= 0.065) engaging crosshead at y=2.54!
    pv_basket.add_cylinder("wdn_rope", 0.020, 0.020, 1.36, n_seg=8, center=(0.0, 0.56, 0.0))
    pv_basket.add_cylinder("wdn_willow", 0.22, 0.26, 0.42, n_seg=12, center=(0.0, -0.32, 0.0))
    pv_basket.add_annulus("wdn_cedar_red", 0.24, 0.28, -0.03, 0.03, n_seg=12, offset=(0.0, -0.10, 0.0))

    pv_cwt = MultiMatMeshBuilder("Mesh_Counterweight", mats)
    pv_cwt.add_cylinder("wdn_rope", 0.022, 0.022, 1.28, n_seg=8, center=(0.0, 0.50, 0.0))
    pv_cwt.add_box("wdn_sandstone", (0.32, 0.36, 0.32), (0.0, -0.28, 0.0))
    pv_cwt.add_box("wdn_bronze", (0.34, 0.05, 0.34), (0.0, -0.14, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_SheavePulley", translation=(0.0, 2.20, -0.02), visual=pv_sheave),
            SceneNodeSpec(name="Pivot_BucketRope", translation=(-0.38, 1.32, 0.05), visual=pv_basket),
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(0.38, 1.42, 0.05), visual=pv_cwt),
        ] + _op_children(sid, (0.0, 0.0, 1.45), (2.60, 3.30, 2.00))
    )))

    # 2. wdn_octagon_mist_tea_rolling_roaster_rig
    sid = "wdn_octagon_mist_tea_rolling_roaster_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("wdn_sandstone", 1.32, 1.24, 0.20, n_seg=8, smooth=False, center=(0.0, 0.10, 0.0))
    # Brick tea-firing hearth base + glowing ember bed + twin X-journal cheeks at x = ±0.66
    st.add_box("firebrick", (1.10, 0.56, 0.86), (0.0, 0.48, -0.08))
    st.add_sphere("ember_glow", 0.24, center=(0.0, 0.78, -0.08), scale_xyz=(1.3, 0.35, 0.9))
    for sx in (-0.68, 0.68):
        st.add_box("wdn_cedar_red", (0.12, 1.10, 0.20), (sx, 0.75, -0.08))
        st.add_cylinder("wdn_bronze", 0.075, 0.075, 0.14, n_seg=12, axis="x", center=(sx, 1.22, -0.08))
    # Rear cooling tray & trunnion cheeks at z = +0.54, y = 0.96
    st.add_box("wdn_bamboo", (1.06, 0.10, 0.42), (0.0, 0.68, 0.54))
    for sx in (-0.58, 0.58):
        st.add_box("wdn_cedar_red", (0.10, 0.68, 0.14), (sx, 0.54, 0.54))
    st.add_quad_panel("plaque_warden", 0.42, 0.34, (0.0, 0.48, 0.38))
    _ground_min_y_zero(st)

    pv_drum = MultiMatMeshBuilder("Mesh_TeaRoastDrum", mats)
    # X-axle shaft (r=0.042 <= 0.095) engages cheeks at x = ±0.68; octagonal drum spans x = -0.48..+0.48!
    pv_drum.add_cylinder("wdn_bronze", 0.042, 0.042, 1.44, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_drum.add_cylinder("wdn_verdigris", 0.26, 0.26, 0.92, n_seg=8, axis="x", smooth=False, center=(0.0, 0.0, 0.0))
    for sx_b in (-0.44, 0.0, 0.44):
        pv_drum.add_annulus("wdn_bronze", 0.25, 0.29, -0.025, 0.025, n_seg=8, axis="x", smooth=False, offset=(sx_b, 0.0, 0.0))

    pv_rake = MultiMatMeshBuilder("Mesh_TeaRakeSweep", mats)
    pv_rake.add_cylinder("wdn_bronze", 0.036, 0.036, 1.22, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_rake.add_box("wdn_bamboo", (0.82, 0.05, 0.18), (0.0, 0.18, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Drum", translation=(0.0, 1.22, -0.08), visual=pv_drum),
            SceneNodeSpec(name="Pivot_SweepBeam", translation=(0.0, 0.88, 0.54), visual=pv_rake),
            SceneNodeSpec(name="Socket_HearthGlow", translation=(0.0, 0.88, -0.08)),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (2.64, 1.65, 2.40))
    )))

    # 3. wdn_wallhemp_cliff_rope_laying_jack_rig
    sid = "wdn_wallhemp_cliff_rope_laying_jack_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("wdn_sandstone", (2.50, 0.20, 1.70), (0.0, 0.10, 0.0))
    # Left ropewalk twisting head post (x = -0.68, z = -0.18) + birch-tar pot in center + right reel stanchions (x = 0.52..0.98)
    st.add_box("wdn_cedar_red", (0.28, 1.38, 0.26), (-0.68, 0.89, -0.18))
    st.add_cylinder("wdn_bronze", 0.075, 0.075, 0.12, n_seg=12, axis="z", center=(-0.68, 1.34, -0.02))
    st.add_cylinder("wdn_tar_shingle", 0.26, 0.22, 0.44, n_seg=14, center=(-0.05, 0.42, 0.05))
    st.add_quad_panel("plaque_warden", 0.38, 0.38, (-0.68, 0.72, -0.04))
    for sx in (0.42, 1.04):
        st.add_box("wdn_cedar_red", (0.12, 1.18, 0.20), (sx, 0.79, 0.0))
        st.add_cylinder("wdn_bronze", 0.068, 0.068, 0.12, n_seg=12, axis="x", center=(sx, 1.20, 0.0))
    _ground_min_y_zero(st)

    pv_whirl = MultiMatMeshBuilder("Mesh_TwistingWhirl", mats)
    pv_whirl.add_cylinder("wdn_bronze", 0.042, 0.042, 0.20, n_seg=12, axis="z", center=(0.0, 0.0, -0.08))
    pv_whirl.add_annulus("wdn_bronze", 0.14, 0.24, -0.03, 0.03, n_seg=20, axis="z", offset=(0.0, 0.0, 0.04))
    pv_whirl.add_box("wdn_verdigris", (0.44, 0.05, 0.03), (0.0, 0.0, 0.04))
    pv_whirl.add_box("wdn_verdigris", (0.05, 0.44, 0.03), (0.0, 0.0, 0.04))

    pv_reel = MultiMatMeshBuilder("Mesh_CableTakeupReel", mats)
    pv_reel.add_cylinder("wdn_bronze", 0.040, 0.040, 0.68, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_reel.add_cylinder("wdn_rope", 0.20, 0.20, 0.36, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    for sx_f in (-0.20, 0.20):
        pv_reel.add_annulus("wdn_cedar_red", 0.16, 0.32, -0.025, 0.025, n_seg=16, axis="x", offset=(sx_f, 0.0, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_MainDrum", translation=(-0.68, 1.34, 0.10), visual=pv_whirl),
            SceneNodeSpec(name="Pivot_Wheel", translation=(0.73, 1.20, 0.0), visual=pv_reel),
        ] + _op_children(sid, (-0.15, 0.0, 1.32), (2.50, 1.72, 1.70))
    )))

    # 4. wdn_draco_watch_raid_gong_brazier_rig
    sid = "wdn_draco_watch_raid_gong_brazier_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("wdn_sandstone", (2.70, 0.22, 1.85), (0.0, 0.11, 0.0))
    # Left: Chaitya-arched & 8-sided ochre-roofed gong frame (x = -0.45)
    for sx in (-1.05, 0.15):
        st.add_cylinder("wdn_cedar_red", 0.095, 0.085, 2.26, n_seg=12, center=(sx, 1.35, -0.05))
    st.add_box("wdn_cedar_red", (1.44, 0.16, 0.22), (-0.45, 2.52, -0.05))
    st.add_cylinder("wdn_ochre_tile", 0.78, 0.14, 0.34, n_seg=8, smooth=False, center=(-0.45, 2.76, -0.05))
    st.add_lathe("wdn_verdigris", [(0.0, 2.93), (0.10, 3.00), (0.04, 3.12), (0.0, 3.18)], n_seg=12, offset=(-0.45, 0.0, -0.05))
    # Outrigger beam forward (+Z = +0.40) holding the suspended ram-striker clevis!
    st.add_box("wdn_cedar_red", (0.36, 0.12, 0.56), (-0.45, 2.48, 0.22))
    # Right: Draco-Wall signal brazier pedestal (x = +0.86)
    st.add_cylinder("wdn_sandstone", 0.36, 0.28, 0.92, n_seg=8, smooth=False, center=(0.86, 0.68, 0.0))
    st.add_lathe("wdn_verdigris", [(0.16, 1.14), (0.42, 1.28), (0.46, 1.42), (0.38, 1.42), (0.14, 1.22)], n_seg=8, smooth_radial=False, offset=(0.86, 0.0, 0.0))
    st.add_sphere("ember_glow", 0.24, center=(0.86, 1.38, 0.0), scale_xyz=(1.0, 0.55, 1.0))
    st.add_quad_panel("plaque_warden", 0.40, 0.40, (0.86, 0.68, 0.34))
    _ground_min_y_zero(st)

    pv_gong = MultiMatMeshBuilder("Mesh_RaidGong", mats)
    # Top yoke hangers at y = -0.08..+0.02 engage beam at y=2.44; octagonal verdigris gong hangs at y = -0.58!
    for sx_h in (-0.18, 0.18):
        pv_gong.add_tube_between("wdn_rope", (sx_h, 0.02, 0.0), (sx_h, -0.34, 0.0), 0.014, 0.014, n_seg=8)
    pv_gong.add_cylinder("wdn_verdigris", 0.36, 0.36, 0.06, n_seg=8, axis="z", smooth=False, center=(0.0, -0.58, 0.0))
    pv_gong.add_cylinder("wdn_bronze", 0.12, 0.12, 0.09, n_seg=16, axis="z", center=(0.0, -0.58, 0.0))

    pv_striker = MultiMatMeshBuilder("Mesh_GongStriker", mats)
    pv_striker.add_tube_between("wdn_rope", (0.0, 0.02, 0.0), (0.0, -0.52, 0.0), 0.014, 0.014, n_seg=8)
    pv_striker.add_cylinder("wdn_tar_shingle", 0.075, 0.075, 0.34, n_seg=12, axis="z", center=(0.0, -0.56, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BellYoke", translation=(-0.45, 2.44, -0.05), visual=pv_gong),
            SceneNodeSpec(name="Pivot_ChimeStriker", translation=(-0.45, 2.42, 0.42), visual=pv_striker),
            SceneNodeSpec(name="Socket_BrazierGlow", translation=(0.86, 1.56, 0.0)),
        ] + _op_children(sid, (0.10, 0.0, 1.40), (2.70, 3.20, 1.85))
    )))

    # 5. krg_melinbru_melon_mash_press_vat_rig (decoupled Pivot_PlatenBlock + Pivot_PullBar!)
    sid = "krg_melinbru_melon_mash_press_vat_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("krg_basalt", (2.30, 0.20, 1.90), (0.0, 0.10, 0.0))
    # Coopered larch & salvaged-iron hooped melinbru mash vat (r=0.56, y=0.20..0.92)
    st.add_cylinder("krg_larch", 0.56, 0.58, 0.72, n_seg=18, center=(0.0, 0.56, 0.0))
    for yh in (0.34, 0.68, 0.88):
        st.add_annulus("krg_salvage", 0.57, 0.61, -0.025, 0.025, n_seg=18, offset=(0.0, yh, 0.0))
    st.add_cylinder("krg_melon", 0.50, 0.50, 0.06, n_seg=16, center=(0.0, 0.88, 0.0))
    # Twin mammoth-ivory & iron-strapped press uprights at x = ±0.72 + heavy crosshead at y = 1.96
    for sx in (-0.72, 0.72):
        st.add_box("krg_larch", (0.14, 1.80, 0.18), (sx, 1.10, 0.0))
        st.add_polyline_tube("krg_ivory", [(sx * 0.94, 0.25, 0.12), (sx * 0.98, 1.15, 0.16), (sx * 0.88, 1.90, 0.08)], 0.042, n_seg=10)
    st.add_box("krg_larch", (1.66, 0.20, 0.26), (0.0, 1.96, 0.0))
    st.add_cylinder("krg_salvage", 0.12, 0.12, 0.10, n_seg=14, center=(0.0, 2.10, 0.0))
    st.add_quad_panel("plaque_kraghoul", 0.42, 0.42, (0.0, 0.56, 0.62))
    _ground_min_y_zero(st)

    pv_platen = MultiMatMeshBuilder("Mesh_MelinbruPlaten", mats)
    # Central screw column (r=0.042 <= 0.065) engages crosshead at y=1.88; platen disc (r=0.40) sits at y=1.18 (>0.92+0.08)!
    pv_platen.add_cylinder("krg_salvage", 0.042, 0.042, 0.72, n_seg=12, center=(0.0, 0.36, 0.0))
    pv_platen.add_cylinder("krg_carapace", 0.40, 0.40, 0.10, n_seg=16, center=(0.0, 0.0, 0.0))

    pv_bar = MultiMatMeshBuilder("Mesh_MelinbruPullBar", mats)
    pv_bar.add_cylinder("krg_salvage", 0.085, 0.085, 0.08, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_bar.add_tube_between("krg_ivory", (0.0, 0.0, 0.0), (0.0, 0.0, 0.62), 0.032, 0.024, n_seg=10)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.0, 1.22, 0.0), visual=pv_platen),
            SceneNodeSpec(name="Pivot_PullBar", translation=(0.0, 2.18, 0.0), visual=pv_bar),
        ] + _op_children(sid, (0.0, 0.0, 1.38), (2.30, 2.30, 1.90))
    )))

    # 6. krg_giant_refugee_scrap_bellows_forge_rig
    sid = "krg_giant_refugee_scrap_bellows_forge_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("krg_basalt", (2.90, 0.22, 2.10), (0.0, 0.11, 0.0))
    # Center-left: massive chaos-basalt & salvaged-plate forge hearth (x = -0.35, z = -0.20)
    st.add_cylinder("krg_basalt", 0.68, 0.60, 0.84, n_seg=12, smooth=False, center=(-0.35, 0.64, -0.20))
    st.add_sphere("ember_glow", 0.32, center=(-0.35, 1.06, -0.20), scale_xyz=(1.1, 0.45, 1.1))
    # Right: Giant-scaled salvaged Ancient bulkhead anvil on mammoth-vertebra plinth (x = +0.78, z = +0.18)
    st.add_cylinder("krg_ivory", 0.32, 0.28, 0.56, n_seg=10, center=(0.78, 0.50, 0.18))
    st.add_box("krg_salvage", (0.68, 0.34, 0.36), (0.78, 0.94, 0.18))
    st.add_quad_panel("plaque_kraghoul", 0.42, 0.42, (0.78, 0.52, 0.52))
    # Left-rear bellows fulcrum stanchions (x = -1.12, y = 1.46, z = 0.22) + right-rear blower wheel stanchion (x = +0.78, y = 1.32, z = -0.58)
    for sx_b in (-1.28, -0.96):
        st.add_box("krg_salvage", (0.08, 1.34, 0.14), (sx_b, 0.89, 0.22))
    st.add_box("krg_rawhide", (0.44, 0.46, 0.58), (-1.12, 0.45, 0.22))
    for sx_w in (0.56, 1.00):
        st.add_box("krg_salvage", (0.08, 1.20, 0.14), (sx_w, 0.82, -0.58))
    _ground_min_y_zero(st)

    pv_bellows = MultiMatMeshBuilder("Mesh_GiantBellowsBeam", mats)
    pv_bellows.add_cylinder("krg_salvage", 0.042, 0.042, 0.38, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_bellows.add_box("krg_carapace", (0.24, 0.10, 0.78), (0.0, 0.14, 0.24))

    pv_wheel = MultiMatMeshBuilder("Mesh_ScrapBlowerWheel", mats)
    pv_wheel.add_cylinder("krg_salvage", 0.042, 0.042, 0.50, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_wheel.add_annulus("krg_rust", 0.22, 0.32, -0.03, 0.03, n_seg=18, axis="x", offset=(0.0, 0.0, 0.0))
    pv_wheel.add_box("krg_salvage", (0.04, 0.58, 0.05), (0.0, 0.0, 0.0))
    pv_wheel.add_box("krg_salvage", (0.04, 0.05, 0.58), (0.0, 0.0, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BellowsBeam", translation=(-1.12, 1.48, 0.22), visual=pv_bellows),
            SceneNodeSpec(name="Pivot_Wheel", translation=(0.78, 1.32, -0.58), visual=pv_wheel),
            SceneNodeSpec(name="Socket_ForgeGlow", translation=(-0.35, 1.22, -0.20)),
        ] + _op_children(sid, (0.20, 0.0, 1.48), (2.90, 1.95, 2.10))
    )))

    # 7. krg_notch_gate_tusk_portcullis_winch_rig
    sid = "krg_notch_gate_tusk_portcullis_winch_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("krg_basalt", (2.80, 0.22, 1.80), (0.0, 0.11, 0.0))
    # Twin fortified notch piers (x = ±0.98) + salvaged-plate & mammoth-tusk lintel at y = 2.68
    for sx in (-0.98, 0.98):
        st.add_box("krg_basalt", (0.48, 2.48, 0.56), (sx, 1.46, 0.0))
        st.add_box("krg_salvage", (0.52, 0.14, 0.60), (sx, 2.64, 0.0))
        st.add_polyline_tube("krg_ivory", [(sx, 2.35, 0.28), (sx * 0.72, 2.85, 0.44), (sx * 0.42, 3.08, 0.36)], 0.055, n_seg=10)
    st.add_box("krg_larch", (2.46, 0.24, 0.48), (0.0, 2.82, 0.0))
    # Side windlass Z-bearing bracket on right pier front (x = +0.98, y = 1.24, z = +0.34)
    st.add_box("krg_salvage", (0.24, 0.24, 0.14), (0.98, 1.24, 0.34))
    st.add_quad_panel("plaque_kraghoul", 0.42, 0.42, (-0.98, 1.42, 0.30))
    _ground_min_y_zero(st)

    pv_winch = MultiMatMeshBuilder("Mesh_NotchWinchDrum", mats)
    pv_winch.add_cylinder("krg_salvage", 0.045, 0.045, 0.22, n_seg=12, axis="z", center=(0.0, 0.0, -0.08))
    pv_winch.add_cylinder("krg_larch", 0.15, 0.15, 0.14, n_seg=14, axis="z", center=(0.0, 0.0, 0.08))
    pv_winch.add_annulus("krg_salvage", 0.16, 0.26, -0.025, 0.025, n_seg=16, axis="z", offset=(0.0, 0.0, 0.16))
    pv_winch.add_box("krg_ivory", (0.52, 0.045, 0.04), (0.0, 0.0, 0.18))

    pv_gate = MultiMatMeshBuilder("Mesh_TuskPortcullis", mats)
    # Central suspension chain (r=0.024 <= 0.065) engages lintel at y=2.72; portcullis spans x=-0.58..+0.58, y=0.58..1.98!
    pv_gate.add_cylinder("krg_salvage", 0.024, 0.024, 0.92, n_seg=8, center=(0.0, 0.72, 0.0))
    for yb in (-0.18, 0.24):
        pv_gate.add_box("krg_salvage", (1.14, 0.08, 0.09), (0.0, yb, 0.0))
    for gx in (-0.44, -0.22, 0.0, 0.22, 0.44):
        pv_gate.add_cylinder("krg_ivory", 0.028, 0.042, 0.88, n_seg=10, center=(gx, -0.06, 0.0))
        pv_gate.add_crystal_prism("krg_obsidian", (gx, -0.48, 0.0), (0.0, -1.0, 0.0), 0.036, 0.16, n_sides=5)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CableDrum", translation=(0.98, 1.24, 0.46), visual=pv_winch),
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(0.0, 1.56, 0.0), visual=pv_gate),
        ] + _op_children(sid, (0.98, 0.0, 1.38), (2.80, 3.12, 1.80))
    )))

    return out


# ==============================================================================
# 3. 8 EXTRAPLANAR & BASIN ANOMALY HERO STATIONS (0% human alphabets!)
# ==============================================================================

def build_extraplanar_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # 1. ext_ophanim_celestial_armillary_shrine_rig
    sid = "ext_ophanim_celestial_armillary_shrine_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("ext_obsidian", 1.32, 1.20, 0.22, n_seg=8, smooth=False, center=(0.0, 0.11, 0.0))
    st.add_cylinder("ext_porcelain", 0.94, 0.86, 0.22, n_seg=8, smooth=False, center=(0.0, 0.33, 0.0))
    st.add_cylinder("ext_brass", 0.28, 0.22, 0.62, n_seg=16, center=(0.0, 0.75, 0.0))
    # Outer fixed meridian cradle ring (r=0.98, y=1.82) physically joined to base pedestal & side X-bosses for inner wheel!
    st.add_annulus("ext_brass", 0.94, 1.04, -0.06, 0.06, n_seg=32, axis="z", offset=(0.0, 1.82, 0.0))
    st.add_cylinder("ext_gold", 0.08, 0.08, 0.16, n_seg=14, center=(0.0, 0.92, 0.0))
    st.add_quad_panel("plaque_extraplanar", 0.44, 0.44, (0.0, 0.68, 0.28))
    # Side pedestal at x = +0.96, z = +0.42 holding auxiliary astrolabe wheel on X-axle
    st.add_cylinder("ext_porcelain", 0.16, 0.12, 1.18, n_seg=12, center=(0.92, 0.80, 0.42))
    st.add_cylinder("ext_brass", 0.065, 0.065, 0.12, n_seg=12, axis="x", center=(0.92, 1.42, 0.42))
    _ground_min_y_zero(st)

    pv_oph1 = MultiMatMeshBuilder("Mesh_OphanimOuterWheel", mats)
    # Y-spindle (r=0.040 <= 0.095) touches bottom meridian bearing at y=-0.88 & top meridian at y=+0.92!
    pv_oph1.add_cylinder("ext_gold", 0.038, 0.038, 1.80, n_seg=12, center=(0.0, 0.02, 0.0))
    pv_oph1.add_annulus("ext_brass", 0.64, 0.74, -0.04, 0.04, n_seg=28, axis="z", offset=(0.0, 0.0, 0.0))
    pv_oph1.add_annulus("ext_gold", 0.46, 0.54, -0.035, 0.035, n_seg=24, axis="x", offset=(0.0, 0.0, 0.0))
    pv_oph1.add_sphere("ley_cyan_glow", 0.18, center=(0.0, 0.0, 0.0))

    pv_oph2 = MultiMatMeshBuilder("Mesh_OphanimSideChariotWheel", mats)
    pv_oph2.add_cylinder("ext_gold", 0.038, 0.038, 0.18, n_seg=12, axis="x", center=(-0.06, 0.0, 0.0))
    pv_oph2.add_annulus("ext_brass", 0.18, 0.26, -0.025, 0.025, n_seg=20, axis="x", offset=(0.06, 0.0, 0.0))
    pv_oph2.add_sphere("corona_amber_glow", 0.07, center=(0.06, 0.0, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Globe", translation=(0.0, 1.82, 0.0), visual=pv_oph1),
            SceneNodeSpec(name="Pivot_Wheel", translation=(1.02, 1.42, 0.42), visual=pv_oph2),
            SceneNodeSpec(name="Socket_OphanimGlow", translation=(0.0, 1.82, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.52), (2.70, 2.95, 2.60))
    )))

    # 2. ext_noh_porcelain_seven_mask_chorus_altar_rig
    sid = "ext_noh_porcelain_seven_mask_chorus_altar_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("ext_obsidian", (2.70, 0.22, 1.80), (0.0, 0.11, 0.0))
    st.add_box("ext_alabaster", (2.30, 0.62, 1.12), (0.0, 0.53, -0.18))
    # Semicircular stepped backdrop holding 7 glazed white Noh-porcelain exo-masks + stained-glass rose arch
    st.add_box("ext_obsidian", (2.10, 1.68, 0.22), (0.0, 1.68, -0.62))
    st.add_quad_panel("rose_stained_glass", 1.10, 1.10, (0.0, 1.82, -0.49))
    for mi in range(7):
        ang = -0.95 + mi * (1.90 / 6.0)
        mx = math.sin(ang) * 0.88
        my = 1.42 + 0.34 * math.cos(ang * 1.2)
        st.add_sphere("ext_porcelain", 0.11, center=(mx, my, -0.40), scale_xyz=(0.82, 1.18, 0.55))
        st.add_box("ext_gold", (0.12, 0.02, 0.07), (mx, my + 0.02, -0.35))
    # Overhead brass bell-hanger cantilever at x = -0.78, y = 2.48, z = +0.18 + clevis collar
    st.add_cylinder("ext_brass", 0.06, 0.05, 1.66, n_seg=12, center=(-0.78, 1.67, 0.18))
    st.add_box("ext_brass", (0.36, 0.08, 0.12), (-0.64, 2.48, 0.18))
    st.add_cylinder("ext_gold", 0.065, 0.065, 0.08, n_seg=12, center=(-0.54, 2.44, 0.18))
    # Central turntable bearing boss at (0.28, 0.88, 0.04)
    st.add_cylinder("ext_gold", 0.18, 0.16, 0.08, n_seg=18, center=(0.28, 0.88, 0.04))
    st.add_quad_panel("plaque_extraplanar", 0.42, 0.36, (0.0, 0.54, 0.40))
    _ground_min_y_zero(st)

    pv_lotus = MultiMatMeshBuilder("Mesh_ChorusLotusCarousel", mats)
    pv_lotus.add_cylinder("ext_brass", 0.075, 0.075, 0.08, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_lotus.add_annulus("ext_porcelain", 0.18, 0.32, 0.06, 0.12, n_seg=16, offset=(0.0, 0.0, 0.0))
    pv_lotus.add_crystal_prism("ley_cyan_glow", (0.0, 0.10, 0.0), (0.0, 1.0, 0.0), 0.09, 0.34, n_sides=6)

    pv_bell = MultiMatMeshBuilder("Mesh_SanctusChorusBell", mats)
    pv_bell.add_cylinder("ext_gold", 0.055, 0.055, 0.06, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_bell.add_tube_between("ext_gold", (0.0, 0.02, 0.0), (0.0, -0.28, 0.0), 0.012, 0.012, n_seg=8)
    pv_bell.add_lathe("ext_porcelain", [(0.02, -0.26), (0.12, -0.34), (0.18, -0.52), (0.16, -0.52)], n_seg=20)
    pv_bell.add_sphere("corona_amber_glow", 0.045, center=(0.0, -0.54, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CrownGear", translation=(0.28, 0.94, 0.04), visual=pv_lotus),
            SceneNodeSpec(name="Pivot_BellYoke", translation=(-0.54, 2.44, 0.18), visual=pv_bell),
            SceneNodeSpec(name="Socket_ChorusGlow", translation=(0.28, 1.24, 0.04)),
        ] + _op_children(sid, (0.0, 0.0, 1.38), (2.70, 2.60, 1.80))
    )))

    # 3. ext_ley_chord_tuning_fork_resonator_rig
    sid = "ext_ley_chord_tuning_fork_resonator_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("ext_obsidian", (2.40, 0.20, 1.70), (0.0, 0.10, 0.0))
    st.add_box("ext_alabaster", (1.68, 0.72, 0.96), (0.0, 0.56, -0.06))
    st.add_cylinder("ext_brass", 0.22, 0.18, 0.10, n_seg=18, center=(-0.28, 0.97, -0.06))
    # Right arch holding balanced striker mallet (x = +0.58, y = 2.08)
    for sz_a in (-0.28, 0.18):
        st.add_cylinder("ext_brass", 0.055, 0.048, 1.18, n_seg=10, center=(0.58, 1.50, sz_a))
    st.add_box("ext_brass", (0.18, 0.10, 0.62), (0.58, 2.10, -0.05))
    st.add_quad_panel("plaque_extraplanar", 0.48, 0.42, (0.0, 0.56, 0.44))
    _ground_min_y_zero(st)

    pv_forks = MultiMatMeshBuilder("Mesh_LeyTuningForks", mats)
    pv_forks.add_cylinder("ext_gold", 0.075, 0.075, 0.08, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_forks.add_annulus("ext_brass", 0.18, 0.26, 0.06, 0.11, n_seg=20, offset=(0.0, 0.0, 0.0))
    for k in range(4):
        ang = k * TAU / 4.0
        fx, fz = math.cos(ang) * 0.21, math.sin(ang) * 0.21
        pv_forks.add_cylinder("ext_obsidian", 0.024, 0.020, 0.78, n_seg=10, center=(fx, 0.48, fz))
    pv_forks.add_crystal_prism("ley_cyan_glow", (0.0, 0.08, 0.0), (0.0, 1.0, 0.0), 0.08, 0.62, n_sides=6)

    pv_mallet = MultiMatMeshBuilder("Mesh_ResonanceStriker", mats)
    pv_mallet.add_tube_between("ext_gold", (0.0, 0.02, 0.0), (0.0, -0.58, 0.0), 0.014, 0.014, n_seg=8)
    pv_mallet.add_cylinder("corona_amber_glow", 0.065, 0.065, 0.22, n_seg=14, axis="x", center=(0.0, -0.62, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CrownGear", translation=(-0.28, 1.04, -0.06), visual=pv_forks),
            SceneNodeSpec(name="Pivot_ChimeStriker", translation=(0.58, 2.04, -0.05), visual=pv_mallet),
            SceneNodeSpec(name="Socket_LeyGlow", translation=(-0.28, 1.52, -0.06)),
        ] + _op_children(sid, (0.0, 0.0, 1.35), (2.40, 2.22, 1.70))
    )))

    # 4. ext_phase_anchor_tesseract_pylon_rig
    sid = "ext_phase_anchor_tesseract_pylon_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("ext_obsidian", 1.28, 1.14, 0.24, n_seg=8, smooth=False, center=(0.0, 0.12, 0.0))
    st.add_cylinder("ext_porcelain", 0.42, 0.32, 0.68, n_seg=8, smooth=False, center=(0.0, 0.58, 0.0))
    # Four wide-bowed celestial-brass gimbal buttresses rising cleanly outside tesseract sweep to upper crown at y = 2.68
    for k in range(4):
        ang = k * TAU / 4.0 + math.pi * 0.25
        bx0, bz0 = math.cos(ang) * 0.96, math.sin(ang) * 0.96
        bx1, bz1 = math.cos(ang) * 1.04, math.sin(ang) * 1.04
        bx2, bz2 = math.cos(ang) * 0.24, math.sin(ang) * 0.24
        st.add_polyline_tube("ext_brass", [(bx0, 0.22, bz0), (bx1, 2.28, bz1), (bx2, 2.68, bz2)], 0.050, n_seg=10)
    st.add_cylinder("ext_gold", 0.28, 0.24, 0.12, n_seg=20, center=(0.0, 2.68, 0.0))
    # Front phase-vernier Z-boss at (0.0, 0.62, 0.40)
    st.add_cylinder("ext_brass", 0.065, 0.065, 0.14, n_seg=12, axis="z", center=(0.0, 0.62, 0.38))
    _ground_min_y_zero(st)

    pv_tess = MultiMatMeshBuilder("Mesh_TesseractCage", mats)
    # Central Y-gimbal shaft (r=0.042 <= 0.095) engages lower pedestal (y=-0.86) and upper crown (y=+0.88)!
    pv_tess.add_cylinder("ext_gold", 0.042, 0.042, 1.76, n_seg=12, center=(0.0, 0.01, 0.0))
    so, si = 0.32, 0.15
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            pv_tess.add_box("ext_obsidian", (0.036, 0.036, so * 2.0), (sx * so, sy * so, 0.0))
            pv_tess.add_box("ext_obsidian", (0.036, so * 2.0, 0.036), (sx * so, 0.0, sy * so))
            pv_tess.add_box("ext_obsidian", (so * 2.0, 0.036, 0.036), (0.0, sx * so, sy * so))
            for sz in (-1.0, 1.0):
                pv_tess.add_tube_between("ext_gold", (sx * so, sy * so, sz * so), (sx * si, sy * si, sz * si), 0.016, 0.012, n_seg=6)
    pv_tess.add_box("ley_cyan_glow", (si * 2.0, si * 2.0, si * 2.0), (0.0, 0.0, 0.0))

    pv_vern = MultiMatMeshBuilder("Mesh_PhaseVernier", mats)
    pv_vern.add_cylinder("ext_gold", 0.040, 0.040, 0.16, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    pv_vern.add_annulus("ext_brass", 0.16, 0.25, -0.025, 0.025, n_seg=22, axis="z", offset=(0.0, 0.0, 0.05))
    pv_vern.add_box("ext_porcelain", (0.46, 0.04, 0.03), (0.0, 0.0, 0.05))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Globe", translation=(0.0, 1.78, 0.0), visual=pv_tess),
            SceneNodeSpec(name="Pivot_Vernier", translation=(0.0, 0.62, 0.50), visual=pv_vern),
            SceneNodeSpec(name="Socket_TesseractGlow", translation=(0.0, 1.78, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.48), (2.56, 2.80, 2.56))
    )))

    # 5. anom_dorado_portal_iris_lock_gantry_rig
    sid = "anom_dorado_portal_iris_lock_gantry_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("ext_obsidian", (2.80, 0.22, 1.60), (0.0, 0.11, 0.0))
    # Heavy obsidian-chrome & lead portal gantry arch (jambs at x = ±0.96, header at y = 2.86)
    for sx in (-0.96, 0.96):
        st.add_box("ext_obsidian", (0.34, 2.66, 0.44), (sx, 1.55, 0.0))
        st.add_box("ext_gold", (0.38, 0.08, 0.48), (sx, 1.55, 0.0))
    st.add_box("ext_obsidian", (2.36, 0.28, 0.48), (0.0, 2.92, 0.0))
    # Central rear spider-hub strut on Z-axis at (0.0, 1.62, -0.18) supporting the rotating iris wheel!
    st.add_tube_between("ext_brass", (-0.82, 1.62, -0.18), (0.82, 1.62, -0.18), 0.042, 0.042, n_seg=10)
    st.add_cylinder("ext_gold", 0.085, 0.085, 0.14, n_seg=14, axis="z", center=(0.0, 1.62, -0.14))
    # Right jamb handwheel bearing at (0.96, 1.18, 0.28)
    st.add_cylinder("ext_brass", 0.065, 0.065, 0.12, n_seg=12, axis="z", center=(0.96, 1.18, 0.26))
    st.add_quad_panel("plaque_extraplanar", 0.34, 0.34, (-0.96, 1.24, 0.24))
    _ground_min_y_zero(st)

    pv_iris = MultiMatMeshBuilder("Mesh_PortalIrisWheel", mats)
    # Z-axle hub (r=0.045 <= 0.095) touches spider-hub at z=-0.06; iris ring (r=0.52..0.66) spins cleanly at z=+0.08!
    pv_iris.add_cylinder("ext_gold", 0.045, 0.045, 0.18, n_seg=14, axis="z", center=(0.0, 0.0, -0.04))
    pv_iris.add_annulus("ext_brass", 0.50, 0.64, 0.04, 0.10, n_seg=28, axis="z", offset=(0.0, 0.0, 0.0))
    for k in range(6):
        ang = k * TAU / 6.0
        pv_iris.add_tube_between("ext_gold", (0.0, 0.0, 0.07), (math.cos(ang) * 0.56, math.sin(ang) * 0.56, 0.07), 0.022, 0.022, n_seg=8)
    pv_iris.add_cylinder("ley_cyan_glow", 0.16, 0.16, 0.06, n_seg=18, axis="z", center=(0.0, 0.0, 0.08))

    pv_crank = MultiMatMeshBuilder("Mesh_IrisHandwheel", mats)
    pv_crank.add_cylinder("ext_brass", 0.040, 0.040, 0.16, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    pv_crank.add_annulus("ext_porcelain", 0.15, 0.21, -0.02, 0.02, n_seg=18, axis="z", offset=(0.0, 0.0, 0.06))
    pv_crank.add_box("ext_gold", (0.38, 0.035, 0.03), (0.0, 0.0, 0.06))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_EscapementWheel", translation=(0.0, 1.62, 0.0), visual=pv_iris),
            SceneNodeSpec(name="Pivot_WindlassCrank", translation=(0.96, 1.18, 0.38), visual=pv_crank),
            SceneNodeSpec(name="Socket_PortalGlow", translation=(0.0, 1.62, 0.16)),
        ] + _op_children(sid, (0.45, 0.0, 1.35), (2.80, 3.10, 1.60))
    )))

    # 6. anom_stilled_ground_chrono_obelisk_rig
    sid = "anom_stilled_ground_chrono_obelisk_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("ext_basalt_polished", 1.24, 1.12, 0.22, n_seg=8, smooth=False, center=(0.0, 0.11, 0.0))
    # Twin split alabaster obelisk piers (x = ±0.78) + celestial-brass bridge lintel at y = 2.74
    for sx in (-0.78, 0.78):
        st.add_box("ext_alabaster", (0.30, 2.48, 0.34), (sx, 1.46, 0.0))
        # Tethered frozen crystal droplets anchored via brass arcs directly to each pier!
        st.add_tube_between("ext_brass", (sx, 1.52, 0.16), (sx * 0.56, 1.68, 0.34), 0.016, 0.012, n_seg=8)
        st.add_sphere("ley_cyan_glow", 0.075, center=(sx * 0.54, 1.68, 0.35), scale_xyz=(0.8, 1.35, 0.8))
    st.add_box("ext_brass", (1.92, 0.18, 0.38), (0.0, 2.76, 0.0))
    # Right pier escapement Z-bearing at (0.78, 1.12, 0.22)
    st.add_cylinder("ext_gold", 0.062, 0.062, 0.12, n_seg=12, axis="z", center=(0.78, 1.12, 0.20))
    st.add_quad_panel("plaque_extraplanar", 0.28, 0.48, (-0.78, 1.12, 0.19))
    _ground_min_y_zero(st)

    pv_pend = MultiMatMeshBuilder("Mesh_ChronoPendulum", mats)
    pv_pend.add_tube_between("ext_gold", (0.0, 0.02, 0.0), (0.0, -1.48, 0.0), 0.016, 0.016, n_seg=8)
    pv_pend.add_annulus("ext_brass", 0.16, 0.23, -0.03, 0.03, n_seg=20, axis="z", offset=(0.0, -1.56, 0.0))
    pv_pend.add_sphere("corona_amber_glow", 0.12, center=(0.0, -1.56, 0.0))

    pv_esc = MultiMatMeshBuilder("Mesh_ChronoEscapement", mats)
    pv_esc.add_cylinder("ext_gold", 0.038, 0.038, 0.16, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    pv_esc.add_annulus("ext_brass", 0.16, 0.24, -0.02, 0.02, n_seg=18, axis="z", offset=(0.0, 0.0, 0.06))
    pv_esc.add_box("ext_gold", (0.46, 0.035, 0.025), (0.0, 0.0, 0.06))
    pv_esc.add_box("ext_gold", (0.035, 0.46, 0.025), (0.0, 0.0, 0.06))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.0, 2.66, 0.0), visual=pv_pend),
            SceneNodeSpec(name="Pivot_EscapementWheel", translation=(0.78, 1.12, 0.32), visual=pv_esc),
            SceneNodeSpec(name="Socket_ChronoGlow", translation=(0.0, 1.10, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (2.48, 2.90, 2.48))
    )))

    # 7. anom_babel_house_non_euclidean_door_rig
    sid = "anom_babel_house_non_euclidean_door_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("ext_basalt_polished", (2.50, 0.14, 1.40), (0.0, 0.07, 0.0))
    # Stark dark corridor doorway frame (jamb inner faces at x = ±0.56, lintel underside at y = 2.22)
    for sx in (-0.74, 0.74):
        st.add_box("ext_obsidian", (0.36, 2.24, 0.34), (sx, 1.26, 0.0))
    st.add_box("ext_obsidian", (1.88, 0.24, 0.38), (0.0, 2.46, 0.0))
    st.add_quad_panel("plaque_extraplanar", 0.56, 0.20, (0.0, 2.46, 0.20))
    # Left jamb hinge pintle sleeves at x = -0.50, y = 0.20 & 2.16; right jamb survey-reel Z-bracket at (0.74, 1.24, 0.22)
    st.add_cylinder("ext_brass", 0.055, 0.055, 0.08, n_seg=12, center=(-0.50, 0.20, 0.0))
    st.add_cylinder("ext_brass", 0.055, 0.055, 0.08, n_seg=12, center=(-0.50, 2.16, 0.0))
    st.add_cylinder("ext_lead", 0.062, 0.062, 0.12, n_seg=12, axis="z", center=(0.74, 1.24, 0.20))
    _ground_min_y_zero(st)

    pv_door = MultiMatMeshBuilder("Mesh_BabelThresholdDoor", mats)
    # Hinge spine at x=0, z=0 (hypot(x,z) <= 0.05 <= 0.165) engages pintles; door leaf spans x = +0.06..+0.88 (clears right jamb at +1.06)!
    pv_door.add_cylinder("ext_brass", 0.042, 0.042, 1.94, n_seg=12, center=(0.0, 0.0, 0.0))
    pv_door.add_box("ext_lead", (0.80, 1.80, 0.07), (0.46, 0.0, 0.0))
    pv_door.add_box("ext_brass", (0.56, 0.56, 0.09), (0.46, 0.34, 0.0))
    pv_door.add_sphere("ley_cyan_glow", 0.055, center=(0.76, -0.06, 0.06))

    pv_reel = MultiMatMeshBuilder("Mesh_NavidsonTapeReel", mats)
    pv_reel.add_cylinder("ext_brass", 0.040, 0.040, 0.16, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    pv_reel.add_cylinder("ext_lead", 0.16, 0.16, 0.09, n_seg=18, axis="z", center=(0.0, 0.0, 0.06))
    pv_reel.add_annulus("ext_gold", 0.14, 0.20, 0.09, 0.12, n_seg=18, axis="z", offset=(0.0, 0.0, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_DoorAzimuth", translation=(-0.50, 1.18, 0.0), visual=pv_door),
            SceneNodeSpec(name="Pivot_MainDrum", translation=(0.74, 1.24, 0.32), visual=pv_reel),
            SceneNodeSpec(name="Socket_ThresholdGlow", translation=(0.0, 1.24, -0.18)),
        ] + _op_children(sid, (0.0, 0.0, 1.32), (2.50, 2.62, 1.40))
    )))

    # 8. anom_lake_that_falls_inverse_siphon_rig
    sid = "anom_lake_that_falls_inverse_siphon_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("ext_obsidian", 1.32, 1.20, 0.22, n_seg=8, smooth=False, center=(0.0, 0.11, 0.0))
    st.add_annulus("ext_alabaster", 0.72, 0.98, 0.22, 0.64, n_seg=16, offset=(0.0, 0.0, 0.0))
    # Twin brass siphon columns rising to upper crown arch at y = 2.58 + glowing inverse-fall water core!
    for sx in (-0.68, 0.68):
        st.add_cylinder("ext_brass", 0.075, 0.065, 2.36, n_seg=12, center=(sx, 1.40, 0.0))
    st.add_box("ext_brass", (1.64, 0.16, 0.30), (0.0, 2.62, 0.0))
    st.add_cylinder("ley_cyan_glow", 0.12, 0.16, 1.90, n_seg=14, center=(-0.36, 1.18, -0.16))
    # Front-left Z-bearing stanchion at (-0.36, 1.32, 0.32) for inverse waterwheel
    st.add_box("ext_brass", (0.20, 1.18, 0.16), (-0.36, 0.81, 0.28))
    st.add_cylinder("ext_gold", 0.065, 0.065, 0.12, n_seg=12, axis="z", center=(-0.36, 1.32, 0.36))
    st.add_quad_panel("plaque_extraplanar", 0.36, 0.36, (0.36, 0.44, 0.96))
    _ground_min_y_zero(st)

    pv_wheel = MultiMatMeshBuilder("Mesh_InverseWaterWheel", mats)
    pv_wheel.add_cylinder("ext_gold", 0.042, 0.042, 0.18, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    pv_wheel.add_annulus("ext_brass", 0.24, 0.34, 0.04, 0.12, n_seg=20, axis="z", offset=(0.0, 0.0, 0.0))
    for k in range(8):
        ang = k * TAU / 8.0
        pv_wheel.add_box("ext_porcelain", (0.08, 0.04, 0.10), (math.cos(ang) * 0.36, math.sin(ang) * 0.36, 0.08), rot=rot_z(ang))

    pv_bell = MultiMatMeshBuilder("Mesh_BuoyantHydrometer", mats)
    pv_bell.add_cylinder("ext_gold", 0.022, 0.022, 1.24, n_seg=8, center=(0.0, 0.52, 0.0))
    pv_bell.add_lathe("ext_alabaster", [(0.04, -0.34), (0.18, -0.22), (0.18, -0.04), (0.05, 0.06)], n_seg=16)
    pv_bell.add_annulus("ext_brass", 0.17, 0.21, -0.16, -0.10, n_seg=16, offset=(0.0, 0.0, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WaterWheel", translation=(-0.36, 1.32, 0.46), visual=pv_wheel),
            SceneNodeSpec(name="Pivot_BucketRope", translation=(0.28, 1.44, 0.0), visual=pv_bell),
            SceneNodeSpec(name="Socket_SiphonGlow", translation=(-0.36, 1.48, -0.16)),
        ] + _op_children(sid, (0.0, 0.0, 1.52), (2.64, 2.76, 2.64))
    )))

    return out


# ==============================================================================
# 4. 12 TRAILSIDE & BASIN SETPIECES (grounded min_y == 0.0000, zero floating!)
# ==============================================================================

def build_12_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    out: List[SceneNodeSpec] = []

    def _finish(nm: str, mb: MultiMatMeshBuilder, col_sz: Tuple[float, float, float]) -> None:
        _ground_min_y_zero(mb)
        col = build_convex_box_collider(col_sz, 0.0)
        out.append(SceneNodeSpec(name=nm, visual=mb, children=[SceneNodeSpec(name=f"{nm}-convcolonly", collider=col)]))

    # 1. Warden_BenchLipOctagonWayshrine
    m = MultiMatMeshBuilder("Warden_BenchLipOctagonWayshrine", mats)
    m.add_cylinder("wdn_sandstone", 1.55, 1.42, 0.36, n_seg=8, smooth=False, center=(0.0, 0.18, 0.0))
    for k in range(8):
        ang = k * TAU / 8.0 + math.pi / 8.0
        m.add_cylinder("wdn_cedar_red", 0.085, 0.075, 1.86, n_seg=10, center=(math.cos(ang) * 1.12, 1.29, math.sin(ang) * 1.12))
    # Central carved chaitya horseshoe shrine block + 2-tier 8-sided ochre-glazed roof & verdigris kalasha
    m.add_box("wdn_sandstone", (0.76, 1.18, 0.62), (0.0, 0.95, -0.10))
    m.add_torus("wdn_cedar_red", 0.28, 0.055, n_maj=16, n_min=8, axis="z", arc0=0.0, arc1=math.pi * 1.2, offset=(0.0, 1.12, 0.22))
    m.add_quad_panel("plaque_warden", 0.42, 0.42, (0.0, 0.86, 0.23))
    m.add_cylinder("wdn_ochre_tile", 1.62, 0.58, 0.56, n_seg=8, smooth=False, center=(0.0, 2.46, 0.0))
    m.add_cylinder("wdn_ochre_tile", 0.86, 0.14, 0.44, n_seg=8, smooth=False, center=(0.0, 2.94, 0.0))
    m.add_lathe("wdn_verdigris", [(0.0, 3.16), (0.14, 3.28), (0.05, 3.48), (0.0, 3.56)], n_seg=14)
    _finish("Warden_BenchLipOctagonWayshrine", m, (3.20, 3.58, 3.20))

    # 2. Warden_LizardmanRaidHornLookout
    m = MultiMatMeshBuilder("Warden_LizardmanRaidHornLookout", mats)
    m.add_box("wdn_sandstone", (2.40, 0.82, 1.70), (0.0, 0.41, 0.0))
    m.add_box("wdn_sandstone", (2.40, 0.44, 0.28), (0.0, 1.04, 0.71))
    # Mounted giant raid-alarm conch horn on bronze gimbal fork + pitch beacon brazier
    m.add_cylinder("wdn_cedar_red", 0.08, 0.07, 0.92, n_seg=10, center=(-0.56, 1.28, 0.15))
    m.add_polyline_taper("wdn_conch", [(-0.56, 1.72, -0.25), (-0.56, 1.78, 0.15), (-0.56, 1.88, 0.58)], 0.04, 0.22, n_seg=16)
    m.add_annulus("wdn_verdigris", 0.20, 0.25, -0.02, 0.02, n_seg=18, axis="z", offset=(-0.56, 1.88, 0.58))
    m.add_cylinder("wdn_verdigris", 0.30, 0.22, 0.52, n_seg=8, smooth=False, center=(0.64, 1.08, 0.10))
    m.add_sphere("ember_glow", 0.20, center=(0.64, 1.36, 0.10), scale_xyz=(1.0, 0.5, 1.0))
    m.add_quad_panel("plaque_warden", 0.52, 0.36, (0.0, 0.96, 0.86))
    _finish("Warden_LizardmanRaidHornLookout", m, (2.44, 2.12, 1.76))

    # 3. Warden_HallOfHeroesCivicBierCairn
    m = MultiMatMeshBuilder("Warden_HallOfHeroesCivicBierCairn", mats)
    m.add_cylinder("wdn_sandstone", 1.48, 1.34, 0.48, n_seg=16, center=(0.0, 0.24, 0.0))
    m.add_cylinder("wdn_sandstone", 1.08, 1.02, 0.34, n_seg=16, center=(0.0, 0.65, 0.0))
    # Civic hero cedar bier on twin carrying poles draped with saffron cloth + 4 posts supporting 8-sided lantern hood
    for sz in (-0.32, 0.32):
        m.add_cylinder("wdn_cedar_red", 0.042, 0.042, 2.24, n_seg=10, axis="x", center=(0.0, 0.96, sz))
    m.add_box("wdn_saffron_cloth", (1.42, 0.32, 0.68), (0.0, 1.14, 0.0))
    m.add_quad_panel("plaque_warden", 0.62, 0.26, (0.0, 1.14, 0.35))
    for sx in (-0.78, 0.78):
        for sz in (-0.52, 0.52):
            m.add_cylinder("wdn_cedar_red", 0.055, 0.050, 1.32, n_seg=10, center=(sx, 1.48, sz))
    m.add_cylinder("wdn_ochre_tile", 1.12, 0.16, 0.42, n_seg=8, smooth=False, center=(0.0, 2.34, 0.0))
    m.add_lathe("wdn_verdigris", [(0.0, 2.55), (0.10, 2.64), (0.0, 2.82)], n_seg=12)
    _finish("Warden_HallOfHeroesCivicBierCairn", m, (2.96, 2.84, 2.96))

    # 4. Warden_SpireLedgeTungangBarterPost
    m = MultiMatMeshBuilder("Warden_SpireLedgeTungangBarterPost", mats)
    m.add_box("wdn_sandstone", (2.60, 0.20, 1.65), (0.0, 0.10, 0.0))
    for sx in (-1.08, 1.08):
        m.add_cylinder("wdn_cedar_red", 0.075, 0.068, 1.96, n_seg=10, center=(sx, 1.18, -0.35))
    # Sloped ochre-shingled trade shelter eave + barter bench with Warden tea/rope & Pile Tungang bronze sheaves
    m.add_box("wdn_tar_shingle", (2.56, 0.12, 1.52), (0.0, 2.18, -0.05), rot=rot_x(0.22))
    m.add_box("wdn_cedar_red", (2.16, 0.68, 0.78), (0.0, 0.54, 0.05))
    for tx in (-0.72, -0.38):
        m.add_cylinder("wdn_ochre_tile", 0.14, 0.12, 0.32, n_seg=8, smooth=False, center=(tx, 1.04, 0.05))
    m.add_torus("wdn_rope", 0.18, 0.055, n_maj=16, n_min=8, offset=(0.05, 0.94, 0.08))
    for px_s in (0.52, 0.82):
        m.add_annulus("wdn_bronze", 0.08, 0.18, -0.04, 0.04, n_seg=18, offset=(px_s, 0.94, 0.05))
    m.add_quad_panel("plaque_warden", 0.48, 0.36, (0.0, 0.56, 0.45))
    _finish("Warden_SpireLedgeTungangBarterPost", m, (2.62, 2.38, 1.70))

    # 5. Kraghoul_ObsidianAndCarapaceSaddleBarricade
    m = MultiMatMeshBuilder("Kraghoul_ObsidianAndCarapaceSaddleBarricade", mats)
    m.add_box("krg_basalt", (2.90, 0.24, 1.40), (0.0, 0.12, 0.0))
    # Crossed larch beams, 3 domed Doedicurus glyptodont carapaces, Fellgang salvage plates, & obsidian/tusk spikes
    m.add_cylinder("krg_larch", 0.08, 0.08, 2.76, n_seg=10, axis="x", center=(0.0, 0.78, -0.08))
    for cx_s in (-0.88, 0.0, 0.88):
        m.add_sphere("krg_carapace", 0.46, center=(cx_s, 0.76, 0.12), scale_xyz=(1.0, 0.95, 0.52))
        m.add_box("krg_salvage", (0.58, 0.16, 0.08), (cx_s, 0.78, 0.36))
        m.add_polyline_taper("krg_ivory", [(cx_s, 0.24, -0.22), (cx_s, 0.96, 0.22), (cx_s, 1.48, 0.56)], 0.065, 0.015, n_seg=10)
        m.add_crystal_prism("krg_obsidian", (cx_s * 0.65, 0.92, 0.24), (0.0, 0.65, 0.75), 0.075, 0.44, n_sides=5)
    m.add_quad_panel("plaque_kraghoul", 0.42, 0.42, (0.0, 0.76, 0.42))
    _finish("Kraghoul_ObsidianAndCarapaceSaddleBarricade", m, (2.94, 1.62, 1.52))

    # 6. Sunstep_MelinbruOrchardAndDroverTrough
    m = MultiMatMeshBuilder("Sunstep_MelinbruOrchardAndDroverTrough", mats)
    m.add_box("krg_basalt", (2.60, 0.18, 1.75), (0.0, 0.09, 0.0))
    # Chiseled basalt drover watering trough + coopered melinbru melon-beer tun + striped Sunstep melons + skull post
    m.add_box("krg_basalt", (1.46, 0.52, 0.68), (-0.42, 0.44, 0.18))
    m.add_cylinder("krg_larch", 0.42, 0.44, 0.78, n_seg=16, center=(0.74, 0.57, -0.14))
    m.add_annulus("krg_salvage", 0.43, 0.46, -0.025, 0.025, n_seg=16, offset=(0.74, 0.76, -0.14))
    for mx, mz in ((0.48, 0.42), (0.78, 0.46), (0.64, 0.38)):
        m.add_sphere("krg_melon", 0.16, center=(mx, 0.32, mz), scale_xyz=(1.15, 0.88, 1.0))
    m.add_cylinder("krg_larch", 0.075, 0.065, 1.88, n_seg=10, center=(-0.96, 1.12, -0.46))
    m.add_sphere("krg_ivory", 0.18, center=(-0.96, 2.02, -0.40), scale_xyz=(0.85, 1.10, 0.75))
    for sx_h in (-1.0, 1.0):
        m.add_polyline_taper("krg_ivory", [(-0.96, 2.08, -0.40), (-0.96 + sx_h * 0.34, 2.24, -0.34), (-0.96 + sx_h * 0.42, 2.46, -0.38)], 0.045, 0.012, n_seg=8)
    _finish("Sunstep_MelinbruOrchardAndDroverTrough", m, (2.62, 2.50, 1.78))

    # 7. Anom_StandaloneFieldPortalDoor
    m = MultiMatMeshBuilder("Anom_StandaloneFieldPortalDoor", mats)
    m.add_box("ext_basalt_polished", (2.20, 0.22, 1.20), (0.0, 0.11, 0.0))
    for sx in (-0.68, 0.68):
        m.add_box("ext_obsidian", (0.28, 2.42, 0.30), (sx, 1.43, 0.0))
        m.add_box("ext_gold", (0.31, 0.06, 0.33), (sx, 1.43, 0.0))
    m.add_box("ext_obsidian", (1.76, 0.26, 0.34), (0.0, 2.74, 0.0))
    m.add_annulus("ext_brass", 0.42, 0.54, -0.04, 0.04, n_seg=24, axis="z", offset=(0.0, 2.88, 0.0))
    # Shimmering Cherenkov field-portal membrane inside the freestanding doorframe!
    m.add_box("ley_cyan_glow", (1.06, 2.36, 0.05), (0.0, 1.40, 0.0))
    m.add_quad_panel("plaque_extraplanar", 0.48, 0.22, (0.0, 2.74, 0.18))
    _finish("Anom_StandaloneFieldPortalDoor", m, (2.22, 3.42, 1.24))

    # 8. Anom_StilledGroundFrozenCascadeShrine
    m = MultiMatMeshBuilder("Anom_StilledGroundFrozenCascadeShrine", mats)
    m.add_rock_boulder("ext_basalt_polished", (1.15, 0.72, 0.92), 0.0, cx=-0.22, cz=-0.12, seed=41)
    m.add_rock_boulder("ext_alabaster", (0.68, 0.42, 0.62), 0.0, cx=0.58, cz=0.22, seed=42)
    # Continuous frozen cyan crystal cascade arcing from boulder lip directly into catch pool (zero floating!)
    m.add_polyline_taper("ley_cyan_glow", [(-0.34, 1.28, -0.18), (0.06, 1.34, 0.12), (0.34, 0.96, 0.26), (0.48, 0.32, 0.28)], 0.18, 0.26, n_seg=12)
    # Brass calibration ring & plumb-caliper bolted to rock face
    m.add_tube_between("ext_brass", (-0.18, 0.92, -0.05), (0.22, 1.08, 0.18), 0.032, 0.028, n_seg=8)
    m.add_annulus("ext_gold", 0.26, 0.33, -0.03, 0.03, n_seg=22, axis="x", offset=(0.22, 1.08, 0.18), rot=rot_z(-0.45))
    _finish("Anom_StilledGroundFrozenCascadeShrine", m, (2.56, 1.62, 2.04))

    # 9. Anom_ThePressPancakedColumnAndPlumb
    m = MultiMatMeshBuilder("Anom_ThePressPancakedColumnAndPlumb", mats)
    m.add_cylinder("ext_basalt_polished", 1.36, 1.24, 0.20, n_seg=12, center=(0.0, 0.10, 0.0))
    # Squat 3g-compressed buckled alabaster column drums bulging outward under immense downward gravity
    for yi, r_mid in ((0.32, 0.68), (0.58, 0.76), (0.84, 0.72), (1.08, 0.64)):
        m.add_lathe("ext_alabaster", [(r_mid * 0.84, -0.13), (r_mid, 0.0), (r_mid * 0.84, 0.13)], n_seg=20, offset=(-0.32, yi, -0.08))
    m.add_box("ext_obsidian", (1.28, 0.16, 1.28), (-0.32, 1.28, -0.08))
    # Heavy 3-legged lead & brass plumb tripod standing beside the crushed column
    apex = (0.68, 1.56, 0.22)
    for k in range(3):
        ang = k * TAU / 3.0
        m.add_tube_between("ext_lead", (0.68 + math.cos(ang) * 0.42, 0.18, 0.22 + math.sin(ang) * 0.42), apex, 0.038, 0.028, n_seg=8)
    m.add_tube_between("ext_gold", apex, (0.68, 0.48, 0.22), 0.012, 0.012, n_seg=6)
    m.add_sphere("ext_obsidian", 0.11, center=(0.68, 0.44, 0.22))
    _finish("Anom_ThePressPancakedColumnAndPlumb", m, (2.72, 1.68, 2.52))

    # 10. Anom_BrokenCountryEscherStairFragment (100% structurally interlocked flights!)
    m = MultiMatMeshBuilder("Anom_BrokenCountryEscherStairFragment", mats)
    m.add_box("ext_basalt_polished", (2.60, 0.24, 2.20), (0.0, 0.12, 0.0))
    # Flight 1: normal ascending basalt/alabaster steps along +X
    for si in range(5):
        m.add_box("ext_alabaster", (0.34, 0.24 * (si + 1), 0.78), (-0.76 + si * 0.32, 0.24 + 0.12 * (si + 1), -0.28))
    # Central monolithic obsidian-chrome corner pier anchoring Flight 2 (sideways gravity!) & Flight 3 (inverted arch!)
    m.add_box("ext_obsidian", (0.72, 2.28, 0.72), (0.68, 1.38, -0.28))
    for si in range(4):
        m.add_box("ext_alabaster", (0.68, 0.28, 0.24 * (si + 1)), (0.68, 1.32 + si * 0.28, 0.18 + 0.12 * si))
    m.add_tube_between("ext_brass", (-0.68, 0.24, 0.44), (0.68, 2.24, 0.36), 0.048, 0.048, n_seg=10)
    m.add_quad_panel("plaque_extraplanar", 0.44, 0.44, (0.68, 1.42, -0.65))
    _finish("Anom_BrokenCountryEscherStairFragment", m, (2.62, 2.56, 2.24))

    # 11. Extraplanar_OphanimBrassEyedMonolith
    m = MultiMatMeshBuilder("Extraplanar_OphanimBrassEyedMonolith", mats)
    m.add_cylinder("ext_obsidian", 1.24, 1.08, 0.26, n_seg=8, smooth=False, center=(0.0, 0.13, 0.0))
    m.add_cylinder("ext_porcelain", 0.42, 0.24, 2.86, n_seg=8, smooth=False, center=(0.0, 1.68, 0.0))
    # Three tilted celestial-brass eyed Ophanim rings bolted via gold radial trunnion struts to the porcelain spire!
    for yh, tx, tz in ((1.22, 0.32, 0.15), (1.92, -0.36, 0.22), (2.56, 0.25, -0.34)):
        r_mat = rot_x(tx) @ rot_z(tz)
        m.add_annulus("ext_brass", 0.62, 0.74, -0.04, 0.04, n_seg=28, offset=(0.0, yh, 0.0), rot=r_mat)
        m.add_box("ext_gold", (1.42, 0.05, 0.05), (0.0, yh, 0.0), rot=r_mat)
    m.add_sphere("ley_cyan_glow", 0.22, center=(0.0, 3.24, 0.0))
    m.add_annulus("ext_gold", 0.20, 0.30, -0.03, 0.03, n_seg=22, axis="z", offset=(0.0, 3.24, 0.0))
    _finish("Extraplanar_OphanimBrassEyedMonolith", m, (2.48, 3.62, 2.48))

    # 12. Ley_WaystoneCalibrationCairn
    m = MultiMatMeshBuilder("Ley_WaystoneCalibrationCairn", mats)
    for yi, ri, hi in ((0.18, 0.96, 0.36), (0.52, 0.76, 0.34), (0.84, 0.58, 0.30)):
        m.add_cylinder("ext_basalt_polished", ri, ri * 0.88, hi, n_seg=7, smooth=False, center=(0.0, yi, 0.0))
    # Pierced basalt sighting eye-stone + inset celestial-brass astrolabe ring & glowing LEY bore crystal
    m.add_annulus("ext_obsidian", 0.32, 0.58, -0.14, 0.14, n_seg=18, axis="z", offset=(0.0, 1.52, 0.0))
    m.add_box("ext_obsidian", (0.64, 0.42, 0.32), (0.0, 1.12, 0.0))
    m.add_annulus("ext_brass", 0.22, 0.33, -0.05, 0.05, n_seg=22, axis="z", offset=(0.0, 1.52, 0.0))
    m.add_crystal_prism("ley_cyan_glow", (0.0, 1.38, 0.0), (0.0, 1.0, 0.0), 0.08, 0.28, n_sides=6)
    _finish("Ley_WaystoneCalibrationCairn", m, (1.96, 2.14, 1.96))

    return out


# ==============================================================================
# 5. 2 GROUNDED MODULAR TRADE CARGO GLBS (`min_y == 0.000`, full socket suite!)
# ==============================================================================

def _cargo_sockets(
    front: Tuple[float, float, float],
    top: Tuple[float, float, float],
    tie: Tuple[float, float, float],
) -> List[SceneNodeSpec]:
    return [
        SceneNodeSpec(name="Socket_Emblem_Front", translation=front),
        SceneNodeSpec(name="Socket_Emblem", translation=front),
        SceneNodeSpec(name="Socket_ShippingTag", translation=front),
        SceneNodeSpec(name="Socket_Seal_Top", translation=top),
        SceneNodeSpec(name="Socket_Seal", translation=top),
        SceneNodeSpec(name="Socket_CultureSeal", translation=top),
        SceneNodeSpec(name="Socket_Flourish_Tie", translation=tie),
        SceneNodeSpec(name="Socket_Flourish", translation=tie),
        SceneNodeSpec(name="Socket_TrimCloth", translation=tie),
    ]


def build_2_trade_cargo_glbs(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, Path, SceneNodeSpec]]:
    out: List[Tuple[str, Path, SceneNodeSpec]] = []

    # 1. warden_mist_tea_and_saffron_pannier.glb (~0.50 x 0.40 x 0.42 m cart-bed unit)
    cid = "warden_mist_tea_and_saffron_pannier"
    m = MultiMatMeshBuilder(cid, mats)
    for sz in (-0.14, 0.14):
        m.add_box("wdn_cedar_red", (0.50, 0.036, 0.052), (0.0, 0.018, sz))
    m.add_box("wdn_willow", (0.46, 0.24, 0.36), (0.0, 0.156, 0.0))
    for sx in (-0.21, 0.21):
        m.add_box("wdn_bamboo", (0.034, 0.26, 0.376), (sx, 0.166, 0.0))
    # Two octagonal ochre-glazed mist-tea canisters + saffron silk casket strapped on top
    for tx in (-0.11, 0.11):
        m.add_cylinder("wdn_ochre_tile", 0.082, 0.076, 0.14, n_seg=8, smooth=False, center=(tx, 0.34, -0.04))
        m.add_cylinder("wdn_verdigris", 0.056, 0.052, 0.024, n_seg=8, smooth=False, center=(tx, 0.418, -0.04))
    m.add_box("wdn_saffron_cloth", (0.22, 0.09, 0.12), (0.0, 0.32, 0.09))
    m.add_torus("wdn_rope", 0.18, 0.012, n_maj=16, n_min=6, axis="x", offset=(0.0, 0.20, 0.0))
    m.add_quad_panel("plaque_warden", 0.14, 0.11, (0.0, 0.16, 0.184))
    _ground_min_y_zero(m)
    out.append((cid, TRADE_OUT_DIR / f"{cid}.glb", SceneNodeSpec(
        name=cid, visual=m, children=_cargo_sockets((0.0, 0.16, 0.188), (-0.11, 0.432, -0.04), (0.18, 0.28, 0.16))
    )))

    # 2. kraghoul_melinbru_and_obsidian_cask.glb (~0.52 x 0.42 x 0.40 m cart-bed unit)
    cid = "kraghoul_melinbru_and_obsidian_cask"
    m = MultiMatMeshBuilder(cid, mats)
    for sx in (-0.18, 0.18):
        m.add_box("krg_larch", (0.06, 0.05, 0.40), (sx, 0.025, 0.0))
    m.add_box("krg_larch", (0.50, 0.04, 0.36), (0.0, 0.065, 0.0))
    # Horizontal coopered melinbru melon-beer cask on left/back + glyptodont-scute obsidian blade box on front-right
    m.add_lathe("krg_larch", [(0.0, -0.21), (0.12, -0.21), (0.145, 0.0), (0.12, 0.21), (0.0, 0.21)],
                n_seg=18, axis="x", offset=(-0.03, 0.225, -0.04))
    for hx in (-0.16, 0.10):
        m.add_annulus("krg_salvage", 0.135, 0.152, -0.018, 0.018, n_seg=18, axis="x", offset=(hx, 0.225, -0.04))
    m.add_cylinder("krg_ivory", 0.028, 0.024, 0.032, n_seg=12, center=(-0.03, 0.378, -0.04))
    # Side carapace box with knapped obsidian blade tips
    m.add_box("krg_carapace", (0.20, 0.13, 0.14), (0.12, 0.15, 0.11))
    for ox in (0.07, 0.12, 0.17):
        m.add_crystal_prism("krg_obsidian", (ox, 0.21, 0.11), (0.0, 1.0, 0.0), 0.022, 0.09, n_sides=5)
    m.add_quad_panel("plaque_kraghoul", 0.12, 0.10, (0.12, 0.15, 0.184))
    _ground_min_y_zero(m)
    out.append((cid, TRADE_OUT_DIR / f"{cid}.glb", SceneNodeSpec(
        name=cid, visual=m, children=_cargo_sockets((0.12, 0.15, 0.188), (-0.03, 0.395, -0.04), (-0.18, 0.26, 0.10))
    )))

    return out


def main() -> None:
    print("=== Building 15 Hero Stations (7 South Rim/Kraghoul + 8 Extraplanar) + 12 Setpieces + 2 Trade Cargo ===")
    SOUTH_RIM_STATION_DIR.mkdir(parents=True, exist_ok=True)
    EXTRAPLANAR_STATION_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    TRADE_OUT_DIR.mkdir(parents=True, exist_ok=True)

    mats = build_materials()

    sr_stations = build_south_rim_stations(mats)
    assert [s[0] for s in sr_stations] == EXPECTED_SOUTH_RIM_STATIONS
    for idx, (sid, root_spec) in enumerate(sr_stations, 1):
        jgap, mclr = audit_station_16_phases_connected(sid, root_spec)
        out_p = SOUTH_RIM_STATION_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root_spec], mats, "build_south_rim_extraplanar_stations_and_setpieces.py")
        _, _, bmin, bmax = stats[0]
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]}"
        assert_glb_100pct_pbr(out_p)
        print(f"  [SouthRim {idx}/7] {sid:<45} | {tris:5d} tris | gap={jgap*100:.1f}cm clr={mclr*100:.1f}cm | {nbytes/1024:.1f} KB")

    ex_stations = build_extraplanar_stations(mats)
    assert [s[0] for s in ex_stations] == EXPECTED_EXTRAPLANAR_STATIONS
    for idx, (sid, root_spec) in enumerate(ex_stations, 1):
        jgap, mclr = audit_station_16_phases_connected(sid, root_spec)
        out_p = EXTRAPLANAR_STATION_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root_spec], mats, "build_south_rim_extraplanar_stations_and_setpieces.py")
        _, _, bmin, bmax = stats[0]
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]}"
        assert_glb_100pct_pbr(out_p)
        print(f"  [Extrapln {idx}/8] {sid:<45} | {tris:5d} tris | gap={jgap*100:.1f}cm clr={mclr*100:.1f}cm | {nbytes/1024:.1f} KB")

    setpieces = build_12_setpieces(mats)
    assert [sp.name for sp in setpieces] == EXPECTED_12_SETPIECES
    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB, "south_rim_extraplanar_trailside_kit", setpieces, mats, "build_south_rim_extraplanar_stations_and_setpieces.py"
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]}"
        span = bmax - bmin
        print(f"  [Setpiece {idx:2d}/12] {rname:<44} | {rtris:5d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}")

    cargos = build_2_trade_cargo_glbs(mats)
    for idx, (cid, out_p, rspec) in enumerate(cargos, 1):
        ctris, cbytes, cstats = export_pbr_setpieces_glb(out_p, cid, [rspec], mats, "build_south_rim_extraplanar_stations_and_setpieces.py")
        _, _, bmin, bmax = cstats[0]
        assert abs(float(bmin[1])) <= 1e-4, f"{cid}: min_y={bmin[1]}"
        assert_glb_100pct_pbr(out_p)
        span = bmax - bmin
        print(f"  [Cargo {idx}/2] {cid:<49} | {ctris:5d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f} | {cbytes/1024:.1f} KB")

    print("[OK] All 15 Hero Stations + 12 Trailside Setpieces + 2 Trade Cargo GLBs passed connected 16-phase & 100% PBR audits!")


if __name__ == "__main__":
    main()
