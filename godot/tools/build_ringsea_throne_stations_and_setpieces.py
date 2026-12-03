#!/usr/bin/env python3
"""
godot/tools/build_ringsea_throne_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for:
  A. 14 Multi-Node Animated Hero Stations (`godot/data/stations/ringsea_throne/*.glb`):
     - Zeijani (3, STRICT 0% FERROUS IRON / STEEL):
       1. zeijani_rolling_tuff_gate_counterweight_rig.glb
       2. zeijani_skylight_bronze_heliostat_rig.glb
       3. zeijani_alecap_copper_retort_still_rig.glb
     - Ring Sea Islanders (4):
       4. kautoa_royal_shell_mint_drill_rig.glb
       5. valapo_twin_bellows_iron_hearth_rig.glb
       6. hikau_stick_chart_outrigger_loft_rig.glb
       7. islander_ceremonial_kava_pounder_rig.glb
     - Hookfleet & Port Mira (3):
       8. port_mira_ranjrum_pot_still_rig.glb
       9. hookfleet_salvage_tug_careen_winch_rig.glb
      10. port_mira_truce_semaphore_chain_rig.glb
     - Throne Kipuka (1):
      11. throne_fumarole_ranj_steam_kiln_rig.glb
     - Ring Sea Sailors & Pirates (3):
      12. noahs_regret_lantaka_proofing_battery_rig.glb
      13. boiling_bay_false_beacon_brazier_rig.glb
      14. pirate_gibbet_prize_steelyard_rig.glb

  B. 14 Grounded Trailside & Coastal Setpieces (`godot/data/props/world/ringsea_throne_trailside_kit.glb`):
     - Zeijani (3, STRICT 0% FERROUS IRON / STEEL):
       1. Zeijani_BismuthThundereggKivaShrine
       2. Zeijani_LavaTubePoisonSallyMouth
       3. Zeijani_GlowFungusWedgeWayPillar
     - Ring Sea Islanders (4):
       4. Kautoa_SumbaMegalithicDolmenTomb
       5. Hikau_WhiteMoonMaraeAncestorPost
       6. Kautoa_SolarSaltPanAndGlasswortKiln
       7. Islander_NacrePearlLagoonMarker
     - Hookfleet & Hykkousoi (3):
       8. PortMira_FiftyKmTruceBoundaryBuoy
       9. Hookfleet_CutSubmarineConningWatchpost
      10. Hykkousoi_GrownNacreTideShrine
     - Throne Kipuka (1):
      11. Throne_DeadAirCanaryWarningCairn
     - Ring Sea Sailors & Pirates (3):
      12. NoahsRegret_HookedSunPrizeCacheCove
      13. BoilingBay_ScreamerDeadDropAltar
      14. Corsair_FalseLanternWreckerCrag

HARD CANON & TECHNICAL INVARIANTS:
  - Zeijani = 0% FERROUS IRON / STEEL (copper, bronze, Silbaru silver, cream/red tuff,
    obsidian, lamp-glass, bismuth crystal, glow-fungi, invented Lamp Mother / Hidden Ones
    stepped-arch spiral kiva motifs — never real Hopi katsinam).
  - 0% English prose on plaques/banners.
  - Grounded `min_y == 0.0000`, `Op_0` + `Anchor_Operator_0` + `Anchor_Player` markers,
    `*-convcolonly` colliders, 16-phase kinematic clearance (`min_clr >= 3.0 cm`),
    and `assert_glb_100pct_pbr()` on every exported `.glb`.
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Set, Tuple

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

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "ringsea_throne"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "ringsea_throne_trailside_kit.glb"

FERROUS_MAT_KEYS: Set[str] = {
    "iron_forged",
    "steel_ancient",
    "rust_iron",
}


# ==============================================================================
# 1. CANONICAL 1K EMBOSSED PLAQUE & BANNER PAINTERS (0% ENGLISH PROSE)
# ==============================================================================

def _paint_zeijani_lamp_mother_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Invented Zeijani Lamp-Mother & Hidden-Ones stepped-arch spiral kiva relief
    (0% English, 0% real Hopi katsinam, 0% ferrous pigments)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    tuff_bg = (218, 198, 166)
    red_oxide = (158, 58, 48)
    alecap = (98, 52, 118)
    bronze = (188, 142, 68)
    soot = (38, 32, 30)

    dc.rectangle([16, 16, S - 16, S - 16], fill=tuff_bg, outline=red_oxide, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=228, width=22)

    # Stepped-lintel subterranean kiva arch (3 concentric terraces)
    for step in range(3):
        inset_x = 130 + step * 72
        top_y = 110 + step * 68
        dc.rectangle([inset_x, top_y, S - inset_x, S - 120], outline=alecap if step == 1 else red_oxide, width=18)
        dh.rectangle([inset_x, top_y, S - inset_x, S - 120], outline=232, width=18)

    # Central Lamp-Mother flame-cup & descending spiral into the cavern sipapu
    cx, cy = S // 2, int(S * 0.56)
    pts = []
    for k in range(56):
        ang = k * 0.34
        rad = 18.0 + k * 2.8
        pts.append((cx + math.cos(ang) * rad, cy + math.sin(ang) * rad))
    dc.line(pts, fill=soot, width=14)
    dh.line(pts, fill=218, width=14)

    # Lamp-cup crescent & bronze flame-ray dots above spiral
    ly = int(S * 0.31)
    dc.arc([cx - 88, ly - 38, cx + 88, ly + 46], 10, 170, fill=bronze, width=18)
    dh.arc([cx - 88, ly - 38, cx + 88, ly + 46], 10, 170, fill=236, width=18)
    dc.ellipse([cx - 26, ly - 58, cx + 26, ly - 6], fill=bronze, outline=red_oxide, width=6)
    dh.ellipse([cx - 26, ly - 58, cx + 26, ly - 6], fill=240)

    # Wedge-script non-Latin Zeijani tally strokes along bottom plinth
    for i in range(7):
        wx = 156 + i * 118
        wy = S - 72
        dc.polygon([(wx - 18, wy - 18), (wx + 20, wy), (wx - 12, wy + 16)], fill=soot)
        dh.polygon([(wx - 18, wy - 18), (wx + 20, wy), (wx - 12, wy + 16)], fill=84)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


def _paint_islander_mamuli_moon_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Sikau/Hikau carved ironwood, white-moon & omega mamuli diamond chevron board (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    koa = (84, 48, 26)
    nacre = (238, 236, 228)
    mamuli = (206, 162, 62)
    red_earth = (158, 58, 42)

    dc.rectangle([16, 16, S - 16, S - 16], fill=koa, outline=mamuli, width=20)
    dh.rectangle([16, 16, S - 16, S - 16], outline=228, width=20)

    # Nested Sumba diamond & Hikau white-moon crest
    cx, cy = S // 2, S // 2
    for r_d, col in ((340, red_earth), (250, mamuli), (165, nacre)):
        poly = [(cx, cy - r_d), (cx + r_d, cy), (cx, cy + r_d), (cx - r_d, cy)]
        dc.polygon(poly, outline=col)
        dc.line(poly + [poly[0]], fill=col, width=16)
        dh.line(poly + [poly[0]], fill=232, width=16)

    dc.ellipse([cx - 82, cy - 82, cx + 82, cy + 82], fill=nacre, outline=mamuli, width=10)
    dh.ellipse([cx - 82, cy - 82, cx + 82, cy + 82], fill=238)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_hookfleet_truce_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Port Mira 50-km Truce concentric boundary compass & blue-white-brass signal stripes (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    blue = (32, 78, 122)
    white = (240, 238, 230)
    brass = (218, 174, 68)
    red = (184, 56, 42)

    dc.rectangle([0, 0, S, S], fill=blue)
    for k in range(0, S, 128):
        if (k // 128) % 2 == 1:
            dc.rectangle([0, k, S, min(S, k + 64)], fill=white)
    dc.rectangle([20, 20, S - 20, S - 20], outline=brass, width=24)
    dh.rectangle([20, 20, S - 20, S - 20], outline=232, width=24)

    cx, cy = S // 2, S // 2
    dc.ellipse([cx - 250, cy - 250, cx + 250, cy + 250], fill=blue, outline=brass, width=22)
    dh.ellipse([cx - 250, cy - 250, cx + 250, cy + 250], outline=236, width=22)
    dc.ellipse([cx - 165, cy - 165, cx + 165, cy + 165], outline=white, width=12)
    for i in range(8):
        a = i * (TAU / 8.0)
        dc.line([(cx, cy), (cx + math.cos(a) * 215, cy + math.sin(a) * 215)], fill=brass if i % 2 == 0 else red, width=14)
        dh.line([(cx, cy), (cx + math.cos(a) * 215, cy + math.sin(a) * 215)], fill=230, width=14)
    dc.ellipse([cx - 42, cy - 42, cx + 42, cy + 42], fill=brass)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_pirate_hooked_sun_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Noah's Regret Gold-on-Black Hooked-Sun corsair jack emblem (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    black = (24, 22, 20)
    gold = (232, 178, 52)
    crimson = (164, 42, 38)

    dc.rectangle([16, 16, S - 16, S - 16], fill=black, outline=gold, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=22)

    cx, cy = S // 2, S // 2
    for i in range(8):
        a = i * (TAU / 8.0)
        col = gold if i % 2 == 0 else crimson
        pts = [
            (cx + math.cos(a) * 110, cy + math.sin(a) * 110),
            (cx + math.cos(a + 0.24) * 245, cy + math.sin(a + 0.24) * 245),
            (cx + math.cos(a + 0.55) * 205, cy + math.sin(a + 0.55) * 205),
        ]
        dc.line(pts, fill=col, width=24)
        dh.line(pts, fill=236, width=24)

    dc.ellipse([cx - 125, cy - 125, cx + 125, cy + 125], fill=gold)
    dh.ellipse([cx - 125, cy - 125, cx + 125, cy + 125], fill=238)
    dc.ellipse([cx - 48, cy - 48, cx + 48, cy + 48], fill=black)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


# ==============================================================================
# 2. SHARED 1024x1024 (1K) PBR MATERIAL PALETTE
# ==============================================================================

def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # --- Non-Ferrous Metals (Zeijani-safe: Copper, Bronze, Silbaru Silver, Brass, Cupronickel, Gold) ---
        "copper_hammered": PBRMatSpec("copper_hammered", "metal.copper.mantra", tint=(0.78, 0.42, 0.25), keep=0.52, rough_bias=-0.08, metallic=0.92, tile_m=0.55, out_res=1024),
        "bronze_cast": PBRMatSpec("bronze_cast", "metal.bronze.cast", tint=(0.70, 0.53, 0.27), keep=0.55, rough_bias=-0.06, metallic=0.90, tile_m=0.55, out_res=1024),
        "bronze_mirror": PBRMatSpec("bronze_mirror", "metal.bronze", tint=(0.90, 0.74, 0.44), keep=0.42, rough_bias=-0.26, metallic=0.96, tile_m=0.50, out_res=1024),
        "bronze_verdigris": PBRMatSpec("bronze_verdigris", "metal.bronze.verdigris", tint=(0.42, 0.64, 0.54), keep=0.58, rough_bias=0.04, metallic=0.72, tile_m=0.55, out_res=1024),
        "silbaru_silver": PBRMatSpec("silbaru_silver", "metal.ancient.white", tint=(0.88, 0.90, 0.93), keep=0.45, rough_bias=-0.16, metallic=0.94, tile_m=0.50, out_res=1024),
        "brass_harbour": PBRMatSpec("brass_harbour", "metal.brass.braid", tint=(0.84, 0.67, 0.28), keep=0.52, rough_bias=-0.10, metallic=0.92, tile_m=0.48, out_res=1024),
        "cupronickel": PBRMatSpec("cupronickel", "metal.paktong.brushed", tint=(0.76, 0.81, 0.83), keep=0.55, rough_bias=-0.06, metallic=0.90, tile_m=0.55, out_res=1024),
        "gold_bullion": PBRMatSpec("gold_bullion", "metal.gold", tint=(0.95, 0.76, 0.26), keep=0.48, rough_bias=-0.16, metallic=0.96, tile_m=0.40, out_res=1024),

        # --- Ferrous Metals (FORBIDDEN on Zeijani; used ONLY on Valapo / Hookfleet / Pirates) ---
        "iron_forged": PBRMatSpec("iron_forged", "metal.iron.pitted", tint=(0.25, 0.25, 0.27), keep=0.58, rough_bias=0.04, metallic=0.86, tile_m=0.55, out_res=1024),
        "steel_ancient": PBRMatSpec("steel_ancient", "metal.ancient", tint=(0.46, 0.50, 0.54), keep=0.56, rough_bias=-0.02, metallic=0.88, tile_m=0.70, out_res=1024),
        "rust_iron": PBRMatSpec("rust_iron", "metal.rust.plate", tint=(0.48, 0.28, 0.19), keep=0.62, rough_bias=0.10, metallic=0.62, tile_m=0.65, out_res=1024),

        # --- Volcanic Tuffs, Basalts, Obsidian, Coral, Megaliths, Salt & Bismuth ---
        "tuff_cream": PBRMatSpec("tuff_cream", "stone.tuff.hewn", tint=(0.85, 0.78, 0.65), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=0.80, out_res=1024),
        "tuff_red": PBRMatSpec("tuff_red", "stone.tuff.polished", tint=(0.66, 0.31, 0.27), keep=0.54, rough_bias=-0.04, metallic=0.0, tile_m=0.75, out_res=1024),
        "tuff_brick": PBRMatSpec("tuff_brick", "ceramic.terracotta.sooty", tint=(0.56, 0.36, 0.28), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.60, out_res=1024),
        "basalt_throne": PBRMatSpec("basalt_throne", "rock.basalt.titanium", tint=(0.24, 0.26, 0.30), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "basalt_polished": PBRMatSpec("basalt_polished", "stone.basalt.polished", tint=(0.20, 0.22, 0.25), keep=0.55, rough_bias=-0.10, metallic=0.0, tile_m=0.70, out_res=1024),
        "obsidian_glass": PBRMatSpec("obsidian_glass", "stone.obsidian", tint=(0.12, 0.13, 0.16), keep=0.45, rough_bias=-0.26, metallic=0.08, tile_m=0.45, out_res=1024),
        "bismuth_crystal": PBRMatSpec("bismuth_crystal", "stone.geode.druze", tint=(0.46, 0.72, 0.84), keep=0.48, rough_bias=-0.18, metallic=0.78, tile_m=0.35, out_res=1024),
        "coral_limestone": PBRMatSpec("coral_limestone", "rock.coral_stone_wall", tint=(0.86, 0.82, 0.74), keep=0.56, rough_bias=0.06, metallic=0.0, tile_m=0.85, out_res=1024),
        "megalith_slab": PBRMatSpec("megalith_slab", "rock.granite.tor", tint=(0.58, 0.55, 0.50), keep=0.60, rough_bias=0.06, metallic=0.0, tile_m=0.95, out_res=1024),
        "salt_crust": PBRMatSpec("salt_crust", "ground.salt", tint=(0.95, 0.94, 0.90), keep=0.48, rough_bias=0.02, metallic=0.0, tile_m=0.65, out_res=1024),
        "sulfur_crust": PBRMatSpec("sulfur_crust", "ground.sulfur.crust", tint=(0.90, 0.80, 0.24), keep=0.55, rough_bias=0.04, metallic=0.0, tile_m=0.60, out_res=1024),

        # --- Woods, Bamboo, Shell, Nacre, Horn, Cordage & Canvas ---
        "koa_carved": PBRMatSpec("koa_carved", "wood.carved.reddish", tint=(0.48, 0.29, 0.17), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.75, out_res=1024),
        "ironwood_dark": PBRMatSpec("ironwood_dark", "wood.log.carved", tint=(0.26, 0.16, 0.11), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.70, out_res=1024),
        "ship_teak": PBRMatSpec("ship_teak", "wood.reclaimed", tint=(0.46, 0.31, 0.20), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.80, out_res=1024),
        "tarred_timber": PBRMatSpec("tarred_timber", "wood.tarred", tint=(0.20, 0.16, 0.13), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.80, out_res=1024),
        "bamboo_gold": PBRMatSpec("bamboo_gold", "wood.bamboo001c", tint=(0.74, 0.60, 0.32), keep=0.58, rough_bias=0.0, metallic=0.0, tile_m=0.55, out_res=1024),
        "bamboo_lattice": PBRMatSpec("bamboo_lattice", "fibre.bamboo.lattice", tint=(0.76, 0.64, 0.38), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024),
        "ranj_bark": PBRMatSpec("ranj_bark", "bark.bloodwood", tint=(0.56, 0.28, 0.18), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.50, out_res=1024),
        "nacre_pearl": PBRMatSpec("nacre_pearl", "shell.nacre", tint=(0.94, 0.92, 0.90), keep=0.52, rough_bias=-0.18, metallic=0.16, tile_m=0.40, out_res=1024),
        "nacre_ys": PBRMatSpec("nacre_ys", "shell.nacre.ys", tint=(0.86, 0.93, 0.94), keep=0.56, rough_bias=-0.16, metallic=0.18, tile_m=0.45, out_res=1024),
        "buffalo_horn": PBRMatSpec("buffalo_horn", "bone.horn", tint=(0.22, 0.20, 0.19), keep=0.56, rough_bias=-0.04, metallic=0.0, tile_m=0.45, out_res=1024),
        "bone_bleached": PBRMatSpec("bone_bleached", "bone.skull", tint=(0.90, 0.86, 0.78), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024),
        "sennit_rope": PBRMatSpec("sennit_rope", "fibre.rope.twist", tint=(0.68, 0.55, 0.35), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.30, out_res=1024),
        "truce_blue_cloth": PBRMatSpec("truce_blue_cloth", "cloth.canvas.sail", tint=(0.16, 0.36, 0.56), keep=0.52, rough_bias=0.06, metallic=0.0, tile_m=0.55, out_res=1024),
        "sail_canvas": PBRMatSpec("sail_canvas", "cloth.canvas", tint=(0.86, 0.82, 0.72), keep=0.54, rough_bias=0.06, metallic=0.0, tile_m=0.60, out_res=1024),
        "pirate_black_cloth": PBRMatSpec("pirate_black_cloth", "cloth.canvas.oiled", tint=(0.14, 0.13, 0.13), keep=0.50, rough_bias=0.04, metallic=0.0, tile_m=0.60, out_res=1024),

        # --- Glass & Emissives ---
        "lamp_glass": PBRMatSpec("lamp_glass", "glass.moonglass", tint=(0.72, 0.88, 0.90), keep=0.38, rough_bias=-0.22, metallic=0.0, tile_m=0.50, out_res=1024),
        "alecap_glow": PBRMatSpec("alecap_glow", "ground.mushroom.glow", tint=(0.66, 0.28, 0.86), keep=0.35, rough_bias=-0.08, metallic=0.0, tile_m=0.42, out_res=1024, emissive_factor=[1.05, 0.34, 1.55]),
        "cyan_fungus_glow": PBRMatSpec("cyan_fungus_glow", "ground.mushroom.glow", tint=(0.26, 0.92, 0.86), keep=0.35, rough_bias=-0.06, metallic=0.0, tile_m=0.42, out_res=1024, emissive_factor=[0.32, 1.48, 1.36]),
        "poison_fume_glow": PBRMatSpec("poison_fume_glow", "ground.mushroom.toxic", tint=(0.56, 0.88, 0.24), keep=0.40, rough_bias=0.04, metallic=0.0, tile_m=0.48, out_res=1024, emissive_factor=[0.65, 1.25, 0.22]),
        "ember_glow": PBRMatSpec("ember_glow", "ground.mushroom.glow", tint=(0.98, 0.46, 0.14), keep=0.38, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.65, 0.56, 0.14]),
        "sulfur_flare_glow": PBRMatSpec("sulfur_flare_glow", "ground.sulfur.crust", tint=(0.98, 0.88, 0.24), keep=0.35, rough_bias=-0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.75, 1.35, 0.22]),

        # --- Dedicated 1K Plaques (`wrap_repeat=False`, 0% English) ---
        "plaque_zeijani": PBRMatSpec("plaque_zeijani", "stone.tuff.polished", tint=(0.85, 0.78, 0.65), keep=0.22, rough_bias=0.02, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_zeijani_lamp_mother_plaque),
        "plaque_islander": PBRMatSpec("plaque_islander", "wood.carved", tint=(0.45, 0.28, 0.17), keep=0.24, rough_bias=0.02, metallic=0.06, wrap_repeat=False, out_res=1024, painter=_paint_islander_mamuli_moon_plaque),
        "plaque_hookfleet": PBRMatSpec("plaque_hookfleet", "metal.paktong.brushed", tint=(0.80, 0.84, 0.86), keep=0.20, rough_bias=-0.04, metallic=0.25, wrap_repeat=False, out_res=1024, painter=_paint_hookfleet_truce_plaque),
        "plaque_pirates": PBRMatSpec("plaque_pirates", "wood.tarred", tint=(0.18, 0.16, 0.15), keep=0.22, rough_bias=0.04, metallic=0.08, wrap_repeat=False, out_res=1024, painter=_paint_pirate_hooked_sun_plaque),
    }


def _spoked_wheel(
    mb: MultiMatMeshBuilder, rim_mat: str, spoke_mat: str, hub_mat: str,
    radius: float, rim_thick: float, axial_w: float, n_spokes: int = 6, axis: str = "z",
) -> None:
    mb.add_annulus(rim_mat, radius - rim_thick, radius, -0.5 * axial_w, +0.5 * axial_w, n_seg=22, axis=axis)
    mb.add_cylinder(hub_mat, min(0.10, radius * 0.24), min(0.10, radius * 0.24), axial_w * 1.35, n_seg=14, axis=axis)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        ca, sa = math.cos(a), math.sin(a)
        r_end = radius - rim_thick * 0.5
        if axis == "z":
            p0, p1 = (ca * 0.05, sa * 0.05, 0.0), (ca * r_end, sa * r_end, 0.0)
        elif axis == "y":
            p0, p1 = (ca * 0.05, 0.0, sa * 0.05), (ca * r_end, 0.0, sa * r_end)
        else:
            p0, p1 = (0.0, ca * 0.05, sa * 0.05), (0.0, ca * r_end, sa * r_end)
        mb.add_tube_between(spoke_mat, p0, p1, 0.018, 0.016, n_seg=8)


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    cx, cy, cz = col_size
    return [
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.45)),
        SceneNodeSpec(
            name=f"{sid}-convcolonly",
            collider=build_convex_box_collider((cx, cy, cz), y0=0.0, cx=0.0, cz=0.0),
        ),
    ]


# ==============================================================================
# 3. 14 ANIMATED HERO STATIONS (`godot/data/stations/ringsea_throne/*.glb`)
# ==============================================================================

def build_all_14_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, str, SceneNodeSpec]]:
    out: List[Tuple[str, str, SceneNodeSpec]] = []

    # 1. Zeijani: Rolling Tuff Gate & Bronze-Chain Counterweight Rig (0% IRON!)
    sid = "zeijani_rolling_tuff_gate_counterweight_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("tuff_cream", (3.80, 0.22, 1.90), (0.0, 0.11, 0.0))
    # Left & right stepped cream-tuff portal piers + stepped kiva arch lintel
    for sx in (-1.22, 0.68):
        st.add_box("tuff_cream", (0.58, 2.76, 0.78), (sx, 1.60, -0.10))
        st.add_box("tuff_red", (0.64, 0.16, 0.84), (sx, 2.90, -0.10))
    for k in range(3):
        st.add_box("tuff_cream", (2.68 - k * 0.36, 0.24, 0.86 - k * 0.08), (-0.27, 3.08 + k * 0.22, -0.10))
    st.add_quad_panel("plaque_zeijani", 0.78, 0.56, (-0.27, 3.30, 0.34))
    # Right bronze counterweight gallows post (x = +1.55)
    st.add_box("tuff_red", (0.46, 3.28, 0.46), (1.55, 1.86, -0.10))
    st.add_box("bronze_cast", (0.98, 0.14, 0.22), (1.18, 3.42, -0.10))

    pv_disc = MultiMatMeshBuilder("Mesh_RollingDisc", mats)
    pv_disc.add_cylinder("tuff_cream", 0.92, 0.92, 0.28, n_seg=28, axis="z", center=(0.0, 0.0, 0.0))
    pv_disc.add_annulus("bronze_cast", 0.22, 0.36, -0.16, 0.16, n_seg=18, axis="z", offset=(0.0, 0.0, 0.0))
    pv_disc.add_sphere("obsidian_glass", 0.14, center=(0.0, 0.0, 0.16), scale_xyz=(1.0, 1.0, 0.45))

    pv_sheave = MultiMatMeshBuilder("Mesh_Sheave", mats)
    _spoked_wheel(pv_sheave, "bronze_cast", "copper_hammered", "silbaru_silver", 0.24, 0.045, 0.08, n_spokes=6, axis="z")

    pv_basket = MultiMatMeshBuilder("Mesh_Basket", mats)
    pv_basket.add_cylinder("copper_hammered", 0.24, 0.28, 0.44, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_basket.add_sphere("tuff_red", 0.20, center=(0.0, 0.24, 0.0), scale_xyz=(1.0, 0.7, 1.0))
    pv_basket.add_tube_between("bronze_cast", (0.0, 0.22, 0.0), (0.0, 0.85, 0.0), 0.020, 0.020, n_seg=8)

    out.append(("zeijani", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CounterweightSlide", translation=(-0.28, 1.18, 0.48), visual=pv_disc),
            SceneNodeSpec(name="Pivot_SheavePulley", translation=(1.55, 3.42, 0.28), visual=pv_sheave),
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(1.55, 1.62, 0.48), visual=pv_basket),
            SceneNodeSpec(name="Socket_Uplight", translation=(-0.27, 2.85, 0.45)),
        ] + _op_children(sid, (0.95, 0.0, 1.38), (3.80, 3.65, 1.90))
    )))

    # 2. Zeijani: Skylight Bronze Heliostat & Obsidian Beam-Splitter Rig (0% IRON!)
    sid = "zeijani_skylight_bronze_heliostat_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("tuff_cream", 1.48, 1.38, 0.22, n_seg=8, smooth=False, center=(0.0, 0.11, 0.0))
    st.add_cylinder("tuff_red", 1.10, 1.00, 0.26, n_seg=8, smooth=False, center=(0.0, 0.35, 0.0))
    st.add_cylinder("basalt_polished", 0.44, 0.36, 0.88, n_seg=16, center=(0.0, 0.92, -0.18))
    st.add_annulus("silbaru_silver", 0.38, 0.48, -0.04, 0.04, n_seg=24, axis="y", offset=(0.0, 1.34, -0.18))
    st.add_quad_panel("plaque_zeijani", 0.52, 0.36, (0.0, 0.82, 0.22))
    # Front obsidian beam-splitter prism stand on separate tuff column
    st.add_cylinder("tuff_cream", 0.22, 0.18, 0.92, n_seg=12, center=(0.0, 0.94, 0.72))
    st.add_crystal_prism("obsidian_glass", (0.0, 1.42, 0.72), (0.0, 1.0, 0.18), 0.16, 0.36, n_sides=6)
    st.add_annulus("copper_hammered", 0.16, 0.21, -0.025, 0.025, n_seg=16, axis="y", offset=(0.0, 1.42, 0.72))

    pv_yoke = MultiMatMeshBuilder("Mesh_GimbalYoke", mats)
    pv_yoke.add_cylinder("bronze_cast", 0.18, 0.15, 0.16, n_seg=16, center=(0.0, 0.0, 0.0))
    for sx in (-1.0, 1.0):
        pv_yoke.add_polyline_tube("bronze_cast", [(sx * 0.12, 0.04, 0.0), (sx * 0.56, 0.32, 0.0), (sx * 0.62, 0.72, 0.0)], 0.042, n_seg=10)

    pv_mirror = MultiMatMeshBuilder("Mesh_HeliostatMirror", mats)
    pv_mirror.add_cylinder("bronze_mirror", 0.48, 0.48, 0.06, n_seg=28, axis="z", center=(0.0, 0.0, 0.0), rot=rot_x(-0.42))
    pv_mirror.add_annulus("copper_hammered", 0.46, 0.53, -0.04, 0.04, n_seg=28, axis="z", offset=(0.0, 0.0, 0.0), rot=rot_x(-0.42))

    pv_gear = MultiMatMeshBuilder("Mesh_VernierWheel", mats)
    _spoked_wheel(pv_gear, "bronze_cast", "silbaru_silver", "copper_hammered", 0.22, 0.036, 0.05, n_spokes=6, axis="z")

    out.append(("zeijani", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_AzimuthGimbal", translation=(0.0, 1.48, -0.18), visual=pv_yoke),
            SceneNodeSpec(name="Pivot_SpeculumMirror", translation=(0.0, 2.34, -0.18), visual=pv_mirror),
            SceneNodeSpec(name="Pivot_VernierGear", translation=(0.56, 1.12, 0.18), visual=pv_gear),
            SceneNodeSpec(name="BeamOriginMarker", translation=(0.0, 2.34, 0.02)),
            SceneNodeSpec(name="Socket_Uplight", translation=(0.0, 1.65, 0.72)),
        ] + _op_children(sid, (0.68, 0.0, 1.48), (2.96, 2.95, 2.96))
    )))

    # 3. Zeijani: Alecap Copper Retort Still & Glowing Carboy Rig (0% IRON!)
    sid = "zeijani_alecap_copper_retort_still_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("tuff_cream", (3.30, 0.18, 2.10), (0.0, 0.09, 0.0))
    # Brick-and-tuff cavern hearth + ember core + hammered copper onion alembic
    st.add_cylinder("tuff_brick", 0.68, 0.62, 0.84, n_seg=16, center=(-0.72, 0.60, -0.12))
    st.add_sphere("ember_glow", 0.20, center=(-0.72, 0.42, 0.48), scale_xyz=(1.1, 0.8, 0.5))
    st.add_lathe("copper_hammered", [(0.0, 0.0), (0.52, 0.06), (0.58, 0.36), (0.34, 0.68), (0.20, 0.92), (0.24, 0.98)], n_seg=22, offset=(-0.72, 1.02, -0.12))
    # Graceful copper swan-neck retort lyne arm arcing over to tuff condenser & glowing purple alecap carboy
    st.add_polyline_taper("copper_hammered", [(-0.72, 2.00, -0.12), (-0.42, 2.36, -0.12), (0.18, 2.18, -0.12), (0.68, 1.64, -0.12)], 0.095, 0.048, n_seg=12)
    st.add_cylinder("tuff_red", 0.46, 0.42, 1.12, n_seg=16, center=(0.68, 0.74, -0.12))
    st.add_tube_between("bronze_cast", (0.68, 0.54, 0.28), (0.98, 0.48, 0.52), 0.028, 0.024, n_seg=8)
    # Glowing purple alecap glass carboy in woven basket base
    st.add_lathe("lamp_glass", [(0.0, 0.0), (0.24, 0.04), (0.28, 0.28), (0.10, 0.48), (0.12, 0.56)], n_seg=18, offset=(1.06, 0.18, 0.56))
    st.add_sphere("alecap_glow", 0.22, center=(1.06, 0.40, 0.56), scale_xyz=(1.0, 0.85, 1.0))
    st.add_quad_panel("plaque_zeijani", 0.48, 0.34, (0.0, 0.86, 0.32))

    pv_stir = MultiMatMeshBuilder("Mesh_StirrerWheel", mats)
    pv_stir.add_cylinder("bronze_cast", 0.026, 0.026, 0.38, n_seg=10, center=(0.0, 0.19, 0.0))
    _spoked_wheel(pv_stir, "bronze_cast", "copper_hammered", "silbaru_silver", 0.28, 0.04, 0.05, n_spokes=6, axis="y")
    pv_stir.add_cylinder("bronze_verdigris", 0.04, 0.04, 0.06, n_seg=10, center=(0.0, 0.38, 0.0))

    pv_valve = MultiMatMeshBuilder("Mesh_CutValve", mats)
    _spoked_wheel(pv_valve, "copper_hammered", "bronze_cast", "silbaru_silver", 0.18, 0.03, 0.04, n_spokes=5, axis="z")

    out.append(("zeijani", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(-0.72, 2.48, -0.12), visual=pv_stir),
            SceneNodeSpec(name="Pivot_LyneValve", translation=(0.68, 1.06, 0.40), visual=pv_valve),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.72, 0.45, 0.55)),
            SceneNodeSpec(name="Socket_CyanGlow", translation=(1.06, 0.52, 0.56)),
        ] + _op_children(sid, (0.12, 0.0, 1.35), (3.30, 2.86, 2.10))
    )))

    # 4. Islanders: Kautoa Royal Shell-Mint Pump-Drill & Nacre Polishing Rig
    sid = "kautoa_royal_shell_mint_drill_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("koa_carved", (2.50, 0.14, 1.50), (0.0, 0.07, 0.0))
    for sx in (-0.98, 0.98):
        for sz in (-0.48, 0.48):
            st.add_cylinder("ironwood_dark", 0.065, 0.055, 0.74, n_seg=10, center=(sx, 0.51, sz))
            st.add_torus("sennit_rope", 0.068, 0.018, n_maj=12, n_min=6, offset=(sx, 0.80, sz))
    st.add_box("koa_carved", (2.28, 0.10, 1.18), (0.0, 0.92, 0.0))
    st.add_quad_panel("plaque_islander", 0.54, 0.34, (0.0, 0.64, 0.50))
    # Shell-blank anvil block on left (-0.48) & water gourd + nacre coin stacks
    st.add_cylinder("basalt_polished", 0.18, 0.16, 0.10, n_seg=14, center=(-0.48, 1.02, 0.0))
    for k in range(4):
        st.add_cylinder("nacre_pearl", 0.055, 0.055, 0.025, n_seg=12, center=(-0.10 + k * 0.12, 0.985, 0.24))
    # Polishing arbor stanchions on right (+0.58)
    for sx in (0.38, 0.78):
        st.add_box("ironwood_dark", (0.08, 0.36, 0.12), (sx, 1.15, 0.0))

    pv_drill = MultiMatMeshBuilder("Mesh_PumpDrill", mats)
    pv_drill.add_cylinder("ironwood_dark", 0.022, 0.016, 0.78, n_seg=10, center=(0.0, 0.39, 0.0))
    pv_drill.add_cylinder("coral_limestone", 0.19, 0.19, 0.06, n_seg=18, center=(0.0, 0.22, 0.0))
    pv_drill.add_box("bamboo_gold", (0.56, 0.045, 0.055), (0.0, 0.48, 0.0))
    for sx in (-0.24, 0.24):
        pv_drill.add_tube_between("sennit_rope", (sx, 0.48, 0.0), (0.0, 0.76, 0.0), 0.008, 0.008, n_seg=6)

    pv_wheel = MultiMatMeshBuilder("Mesh_PolishWheel", mats)
    pv_wheel.add_cylinder("coral_limestone", 0.26, 0.26, 0.08, n_seg=22, axis="x", center=(0.0, 0.0, 0.0))
    pv_wheel.add_annulus("nacre_pearl", 0.12, 0.24, -0.045, 0.045, n_seg=22, axis="x", offset=(0.0, 0.0, 0.0))

    out.append(("islanders", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Spindle", translation=(-0.48, 1.24, 0.0), visual=pv_drill),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.58, 1.38, 0.0), visual=pv_wheel),
        ] + _op_children(sid, (0.0, 0.0, 1.18), (2.50, 2.05, 1.50))
    )))

    # 5. Islanders: Valapo Twin-Bellows Charcoal Iron Hearth Rig
    sid = "valapo_twin_bellows_iron_hearth_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_throne", (2.80, 0.24, 2.20), (0.0, 0.12, 0.0))
    # Front charcoal bloomery hearth & glowing bed + basalt anvil on right
    st.add_cylinder("basalt_throne", 0.68, 0.58, 0.56, n_seg=14, center=(-0.22, 0.52, 0.28))
    st.add_sphere("ember_glow", 0.36, center=(-0.22, 0.82, 0.28), scale_xyz=(1.0, 0.45, 1.0))
    st.add_cylinder("koa_carved", 0.24, 0.20, 0.52, n_seg=12, center=(0.86, 0.50, 0.26))
    st.add_box("iron_forged", (0.38, 0.18, 0.18), (0.86, 0.85, 0.26))
    # Twin vertical giant-bamboo Valapo piston cylinders at rear (-0.54) + converging tuyeres
    for bx in (-0.58, 0.14):
        st.add_cylinder("bamboo_gold", 0.21, 0.21, 1.16, n_seg=16, center=(bx, 0.82, -0.54))
        st.add_torus("sennit_rope", 0.215, 0.018, n_maj=14, n_min=6, offset=(bx, 1.34, -0.54))
        st.add_tube_between("bamboo_gold", (bx, 0.38, -0.34), (-0.22, 0.42, -0.16), 0.042, 0.032, n_seg=8)
    st.add_box("koa_carved", (1.36, 0.10, 0.14), (-0.22, 1.28, -0.82))

    def _bellows_piston(nm: str) -> MultiMatMeshBuilder:
        mb = MultiMatMeshBuilder(nm, mats)
        mb.add_cylinder("ironwood_dark", 0.026, 0.026, 0.62, n_seg=10, center=(0.0, 0.31, 0.0))
        mb.add_cylinder("sail_canvas", 0.14, 0.16, 0.08, n_seg=14, center=(0.0, 0.04, 0.0))
        mb.add_box("koa_carved", (0.42, 0.05, 0.06), (0.0, 0.64, 0.0))
        return mb

    out.append(("islanders", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(-0.58, 1.62, -0.54), visual=_bellows_piston("Mesh_PistonL")),
            SceneNodeSpec(name="Pivot_BucketRope", translation=(0.14, 1.62, -0.54), visual=_bellows_piston("Mesh_PistonR")),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.22, 0.96, 0.28)),
        ] + _op_children(sid, (-0.22, 0.0, 1.48), (2.80, 2.42, 2.20))
    )))

    # 6. Islanders: Hikau Stick-Chart & Outrigger Float-Shaping Loft Rig
    sid = "hikau_stick_chart_outrigger_loft_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("koa_carved", (3.60, 0.16, 2.10), (0.0, 0.08, 0.0))
    for sx in (-1.45, 1.45):
        for sz in (-0.72, 0.72):
            st.add_cylinder("ironwood_dark", 0.085, 0.075, 2.58, n_seg=12, center=(sx, 1.45, sz))
        st.add_box("koa_carved", (0.14, 0.14, 1.64), (sx, 2.74, 0.0))
    # Soaring Hikau horned-saddle ridge beam + carved outrigger float (`oruwa`) on lower trestles
    st.add_polyline_tube("koa_carved", [(-1.75, 3.12, 0.0), (-0.65, 2.86, 0.0), (0.65, 2.86, 0.0), (1.75, 3.12, 0.0)], 0.075, n_seg=10)
    for sx in (-0.88, 0.88):
        st.add_box("ironwood_dark", (0.16, 0.62, 0.56), (sx, 0.47, 0.28))
    st.add_polyline_taper("koa_carved", [(-1.32, 0.92, 0.28), (0.0, 0.86, 0.28), (1.32, 0.96, 0.28)], 0.12, 0.09, n_seg=12)
    st.add_quad_panel("plaque_islander", 0.62, 0.40, (0.0, 0.58, -0.72))

    pv_chart = MultiMatMeshBuilder("Mesh_StickChartPendulum", mats)
    pv_chart.add_box("bamboo_gold", (1.32, 0.035, 0.035), (0.0, -0.22, 0.0))
    pv_chart.add_box("bamboo_gold", (1.32, 0.035, 0.035), (0.0, -0.96, 0.0))
    pv_chart.add_box("bamboo_gold", (0.035, 0.78, 0.035), (-0.64, -0.59, 0.0))
    pv_chart.add_box("bamboo_gold", (0.035, 0.78, 0.035), (0.64, -0.59, 0.0))
    pv_chart.add_tube_between("bamboo_gold", (-0.62, -0.24, 0.0), (0.62, -0.94, 0.0), 0.014, 0.014, n_seg=6)
    pv_chart.add_tube_between("bamboo_gold", (-0.62, -0.94, 0.0), (0.62, -0.24, 0.0), 0.014, 0.014, n_seg=6)
    for cx, cy in ((0.0, -0.59), (-0.34, -0.42), (0.34, -0.42), (-0.32, -0.76), (0.32, -0.76)):
        pv_chart.add_sphere("nacre_pearl", 0.042, center=(cx, cy, 0.0))

    pv_lever = MultiMatMeshBuilder("Mesh_LashCapstan", mats)
    pv_lever.add_cylinder("ironwood_dark", 0.09, 0.09, 0.26, n_seg=12, center=(0.0, 0.13, 0.0))
    pv_lever.add_tube_between("bamboo_gold", (-0.38, 0.22, 0.0), (0.38, 0.22, 0.0), 0.024, 0.024, n_seg=8)

    out.append(("islanders", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.0, 2.66, -0.28), visual=pv_chart),
            SceneNodeSpec(name="Pivot_CapstanBar", translation=(1.08, 0.92, -0.35), visual=pv_lever),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (3.60, 3.18, 2.10))
    )))

    # 7. Islanders: Ceremonial Sumba Kava Tanoa & Rhythmic Stone Pounder Rig
    sid = "islander_ceremonial_kava_pounder_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("koa_carved", (2.60, 0.18, 1.80), (0.0, 0.09, 0.0))
    # Four-legged ceremonial Sumba tanoa bowl on right (+0.48) & basalt pounding mortar on left (-0.54)
    for i in range(4):
        a = i * TAU / 4.0 + 0.4
        st.add_cylinder("ironwood_dark", 0.055, 0.048, 0.32, n_seg=10, center=(0.48 + math.cos(a) * 0.36, 0.34, math.sin(a) * 0.36))
    st.add_lathe("koa_carved", [(0.0, 0.0), (0.42, 0.06), (0.56, 0.24), (0.58, 0.30), (0.50, 0.30), (0.34, 0.10), (0.0, 0.08)], n_seg=24, offset=(0.48, 0.46, 0.0))
    st.add_annulus("nacre_pearl", 0.50, 0.58, 0.0, 0.018, n_seg=24, axis="y", offset=(0.48, 0.76, 0.0))
    # Basalt kava-root mortar & fulcrum post for rhythmic pounder arm
    st.add_cylinder("basalt_polished", 0.30, 0.26, 0.56, n_seg=16, center=(-0.54, 0.46, 0.0))
    for sz in (-0.28, 0.28):
        st.add_box("ironwood_dark", (0.12, 1.18, 0.10), (-1.06, 0.77, sz))
    # Overhead bamboo frame suspending hibiscus strainer ring above tanoa
    for sx in (0.02, 0.94):
        st.add_cylinder("bamboo_gold", 0.042, 0.038, 1.72, n_seg=10, center=(sx, 1.04, -0.52))
    st.add_box("bamboo_gold", (1.06, 0.07, 0.08), (0.48, 1.90, -0.52))
    st.add_box("bamboo_gold", (0.08, 0.07, 0.62), (0.48, 1.90, -0.24))

    pv_arm = MultiMatMeshBuilder("Mesh_PounderBeam", mats)
    pv_arm.add_box("koa_carved", (1.16, 0.09, 0.09), (0.34, 0.0, 0.0))
    pv_arm.add_cylinder("basalt_polished", 0.09, 0.11, 0.34, n_seg=12, center=(0.52, -0.20, 0.0))

    pv_strain = MultiMatMeshBuilder("Mesh_HibiscusStrainer", mats)
    pv_strain.add_torus("bamboo_gold", 0.24, 0.022, n_maj=18, n_min=6, offset=(0.0, 0.0, 0.0))
    pv_strain.add_cylinder("bamboo_lattice", 0.22, 0.14, 0.06, n_seg=16, center=(0.0, -0.03, 0.0))
    pv_strain.add_tube_between("sennit_rope", (0.0, 0.02, 0.0), (0.0, 0.48, 0.0), 0.012, 0.012, n_seg=6)

    out.append(("islanders", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(-1.06, 1.32, 0.0), visual=pv_arm),
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.48, 1.24, 0.0), visual=pv_strain),
        ] + _op_children(sid, (0.0, 0.0, 1.28), (2.60, 1.98, 1.80))
    )))

    # 8. Hookfleet: Port Mira Riveted Copper-and-Brass Ranjrum Pot Still Rig
    sid = "port_mira_ranjrum_pot_still_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("cupronickel", (3.50, 0.18, 2.20), (0.0, 0.09, 0.0))
    # Brick & cupronickel boiler furnace + riveted copper Ranjrum pot still
    st.add_cylinder("tuff_brick", 0.72, 0.68, 0.86, n_seg=16, center=(-0.78, 0.61, -0.10))
    st.add_sphere("ember_glow", 0.22, center=(-0.78, 0.44, 0.54), scale_xyz=(1.1, 0.8, 0.45))
    st.add_lathe("copper_hammered", [(0.0, 0.0), (0.60, 0.06), (0.64, 0.42), (0.36, 0.78), (0.22, 1.12), (0.26, 1.18)], n_seg=24, offset=(-0.78, 1.04, -0.10))
    st.add_annulus("brass_harbour", 0.58, 0.66, -0.03, 0.03, n_seg=24, axis="y", offset=(-0.78, 1.38, -0.10))
    st.add_polyline_taper("copper_hammered", [(-0.78, 2.22, -0.10), (-0.18, 2.52, -0.10), (0.76, 1.98, -0.10)], 0.11, 0.055, n_seg=12)
    # Coopered ship-teak cooling worm-tub on right (+0.76) + Ranjrum cask
    st.add_cylinder("ship_teak", 0.66, 0.60, 1.48, n_seg=20, center=(0.76, 0.92, -0.10))
    for hy in (0.42, 0.92, 1.42):
        st.add_annulus("brass_harbour", 0.60, 0.66, -0.025, 0.025, n_seg=20, axis="y", offset=(0.76, hy, -0.10))
    st.add_cylinder("ship_teak", 0.24, 0.24, 0.52, n_seg=16, axis="x", center=(0.02, 0.46, 0.56))
    st.add_quad_panel("plaque_hookfleet", 0.48, 0.48, (-0.78, 1.42, 0.58))

    pv_gauge = MultiMatMeshBuilder("Mesh_PressureGauge", mats)
    pv_gauge.add_annulus("brass_harbour", 0.16, 0.21, -0.03, 0.03, n_seg=20, axis="z", offset=(0.0, 0.0, 0.0))
    pv_gauge.add_box("copper_hammered", (0.03, 0.28, 0.025), (0.0, 0.05, 0.035))

    pv_worm = MultiMatMeshBuilder("Mesh_WormAgitator", mats)
    pv_worm.add_cylinder("brass_harbour", 0.03, 0.03, 0.34, n_seg=10, center=(0.0, 0.17, 0.0))
    _spoked_wheel(pv_worm, "brass_harbour", "cupronickel", "copper_hammered", 0.36, 0.045, 0.05, n_spokes=6, axis="y")

    out.append(("hookfleet", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_VernierGauge", translation=(0.76, 1.24, 0.64), visual=pv_gauge),
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(0.76, 1.82, -0.10), visual=pv_worm),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.78, 0.46, 0.62)),
        ] + _op_children(sid, (0.0, 0.0, 1.46), (3.50, 2.72, 2.20))
    )))

    # 9. Hookfleet: Salvage-Tug Ancient Steel Careen Winch & Cut-Hull Rig
    sid = "hookfleet_salvage_tug_careen_winch_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("steel_ancient", (3.80, 0.20, 2.60), (0.0, 0.10, 0.0))
    # Salvaged Ancient steel A-frame gantry legs & top box-girder
    for sx in (-1.42, 1.42):
        st.add_tube_between("steel_ancient", (sx, 0.20, -0.96), (sx * 0.88, 3.68, 0.0), 0.10, 0.09, n_seg=8)
        st.add_tube_between("steel_ancient", (sx, 0.20, 0.96), (sx * 0.88, 3.68, 0.0), 0.10, 0.09, n_seg=8)
    st.add_box("cupronickel", (3.10, 0.24, 0.32), (0.0, 3.74, 0.0))
    st.add_quad_panel("plaque_hookfleet", 0.56, 0.56, (-1.18, 1.65, 0.52))
    # Lower winch pillow-blocks at z = -0.52
    for sx in (-0.68, 0.68):
        st.add_box("steel_ancient", (0.18, 0.78, 0.36), (sx, 0.59, -0.52))

    pv_drum = MultiMatMeshBuilder("Mesh_CareenDrum", mats)
    pv_drum.add_cylinder("cupronickel", 0.24, 0.24, 0.96, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))
    for sx in (-0.46, 0.46):
        pv_drum.add_annulus("brass_harbour", 0.22, 0.38, -0.04, 0.04, n_seg=20, axis="x", offset=(sx, 0.0, 0.0))

    pv_plate = MultiMatMeshBuilder("Mesh_CutHullPlate", mats)
    pv_plate.add_box("steel_ancient", (1.16, 0.92, 0.10), (0.0, 0.0, 0.0))
    pv_plate.add_annulus("brass_harbour", 0.12, 0.20, -0.07, 0.07, n_seg=16, axis="z", offset=(0.0, 0.08, 0.0))
    pv_plate.add_sphere("lamp_glass", 0.12, center=(0.0, 0.08, 0.0), scale_xyz=(1.0, 1.0, 0.4))
    pv_plate.add_tube_between("iron_forged", (0.0, 0.46, 0.0), (0.0, 1.24, 0.0), 0.022, 0.022, n_seg=8)

    out.append(("hookfleet", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.0, 0.92, -0.52), visual=pv_drum),
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(0.0, 1.98, 0.38), visual=pv_plate),
        ] + _op_children(sid, (0.0, 0.0, 1.62), (3.80, 3.90, 2.60))
    )))

    # 10. Hookfleet: Port Mira Pharos Truce Semaphore & Harbor-Chain Windlass Rig
    sid = "port_mira_truce_semaphore_chain_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("coral_limestone", 1.52, 1.42, 0.28, n_seg=8, smooth=False, center=(0.0, 0.14, 0.0))
    st.add_cylinder("cupronickel", 0.20, 0.14, 3.85, n_seg=14, center=(0.0, 2.20, -0.32))
    st.add_annulus("brass_harbour", 0.16, 0.24, -0.05, 0.05, n_seg=16, axis="y", offset=(0.0, 2.60, -0.32))
    st.add_quad_panel("plaque_hookfleet", 0.52, 0.52, (0.0, 1.48, -0.10))
    # Lower brass windlass cheeks at z = +0.48
    for sx in (-0.58, 0.58):
        st.add_box("ship_teak", (0.14, 0.76, 0.32), (sx, 0.66, 0.48))

    pv_chain = MultiMatMeshBuilder("Mesh_ChainWindlass", mats)
    pv_chain.add_cylinder("brass_harbour", 0.18, 0.18, 0.84, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    for sx in (-0.42, 0.42):
        _spoked_wheel(pv_chain, "brass_harbour", "cupronickel", "copper_hammered", 0.34, 0.04, 0.05, n_spokes=6, axis="x")
    # Note: _spoked_wheel centers at origin; add side wheel rims cleanly
    pv_chain = MultiMatMeshBuilder("Mesh_ChainWindlass", mats)
    pv_chain.add_cylinder("brass_harbour", 0.18, 0.18, 0.82, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    for sx in (-0.44, 0.44):
        pv_chain.add_annulus("brass_harbour", 0.28, 0.34, sx - 0.03, sx + 0.03, n_seg=18, axis="x")
        pv_chain.add_box("cupronickel", (0.04, 0.62, 0.04), (sx, 0.0, 0.0))
        pv_chain.add_box("cupronickel", (0.04, 0.04, 0.62), (sx, 0.0, 0.0))

    pv_sem = MultiMatMeshBuilder("Mesh_SemaphoreArms", mats)
    pv_sem.add_box("brass_harbour", (1.96, 0.10, 0.06), (0.0, 0.0, 0.0))
    for sx in (-0.92, 0.92):
        pv_sem.add_box("truce_blue_cloth", (0.48, 0.22, 0.035), (sx, 0.14 * (1 if sx > 0 else -1), 0.04))
        pv_sem.add_box("sail_canvas", (0.20, 0.22, 0.04), (sx, 0.14 * (1 if sx > 0 else -1), 0.042))

    out.append(("hookfleet", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.0, 0.96, 0.48), visual=pv_chain),
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, 3.86, -0.08), visual=pv_sem),
        ] + _op_children(sid, (0.0, 0.0, 1.62), (3.04, 4.25, 3.04))
    )))

    # 11. Throne Kipuka: Natural Volcanic Fumarole Ranj-Bark Steam Kiln Rig
    sid = "throne_fumarole_ranj_steam_kiln_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("basalt_throne", 1.46, 1.32, 0.26, n_seg=10, smooth=False, center=(0.0, 0.13, 0.0))
    # Craggy titanium-basalt & sulfur-crusted fumarole chimney base
    st.add_lathe("basalt_throne", [(1.12, 0.0), (0.98, 0.42), (0.86, 0.88), (0.76, 1.06), (0.58, 1.06)], n_seg=14, smooth_radial=False, offset=(0.0, 0.26, 0.0))
    st.add_annulus("sulfur_crust", 0.56, 0.82, 0.0, 0.06, n_seg=16, axis="y", offset=(0.0, 1.32, 0.0))
    st.add_sphere("ember_glow", 0.42, center=(0.0, 1.22, 0.0), scale_xyz=(1.0, 0.35, 1.0))
    # Four tall outer bamboo curing-tower posts supporting top steam-hood ring
    for i in range(4):
        a = i * TAU / 4.0 + math.pi / 4.0
        st.add_cylinder("bamboo_gold", 0.055, 0.050, 2.30, n_seg=10, center=(math.cos(a) * 0.92, 1.41, math.sin(a) * 0.92))
    st.add_annulus("tuff_cream", 0.62, 0.98, 0.0, 0.14, n_seg=16, axis="y", offset=(0.0, 2.56, 0.0))

    pv_trays = MultiMatMeshBuilder("Mesh_RanjCuringTrays", mats)
    pv_trays.add_cylinder("bamboo_gold", 0.042, 0.042, 1.06, n_seg=10, center=(0.0, 0.53, 0.0))
    for ty in (0.18, 0.54, 0.90):
        pv_trays.add_cylinder("bamboo_lattice", 0.62, 0.62, 0.045, n_seg=18, center=(0.0, ty, 0.0))
        pv_trays.add_annulus("ranj_bark", 0.18, 0.54, 0.0, 0.035, n_seg=16, axis="y", offset=(0.0, ty + 0.03, 0.0))

    pv_baffle = MultiMatMeshBuilder("Mesh_SteamBaffle", mats)
    pv_baffle.add_cylinder("copper_hammered", 0.52, 0.12, 0.28, n_seg=16, center=(0.0, 0.14, 0.0))

    out.append(("throne", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(0.0, 1.44, 0.0), visual=pv_trays),
            SceneNodeSpec(name="Pivot_DraftShutter", translation=(0.0, 2.82, 0.0), visual=pv_baffle),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 1.36, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.62), (2.92, 3.15, 2.92))
    )))

    # 12. Pirates: Noah's Regret Sandbagged Bronze Sea-Dragon Lantaka Proofing Battery Rig
    sid = "noahs_regret_lantaka_proofing_battery_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("tarred_timber", (2.80, 0.18, 2.60), (0.0, 0.09, 0.0))
    # Front sandbagged parapet wall & shot garland
    for row in range(3):
        for col in range(-2, 3):
            st.add_sphere("sail_canvas", 0.24, center=(col * 0.42 + (row % 2) * 0.12, 0.30 + row * 0.20, 0.92), scale_xyz=(1.15, 0.52, 0.78))
    # Stepped tarred ship-timber naval gun carriage cheeks
    for sx in (-0.34, 0.34):
        st.add_box("ship_teak", (0.14, 0.64, 1.32), (sx, 0.50, -0.06))
        st.add_cylinder("tarred_timber", 0.18, 0.18, 0.10, n_seg=14, axis="x", center=(sx + (0.11 if sx > 0 else -0.11), 0.36, 0.34))
        st.add_cylinder("tarred_timber", 0.15, 0.15, 0.10, n_seg=14, axis="x", center=(sx + (0.11 if sx > 0 else -0.11), 0.33, -0.46))
    st.add_quad_panel("plaque_pirates", 0.46, 0.46, (-0.98, 0.56, 0.22))
    for k in range(4):
        st.add_sphere("iron_forged", 0.085, center=(0.94, 0.26, -0.36 + k * 0.20))

    pv_lantaka = MultiMatMeshBuilder("Mesh_LantakaBarrel", mats)
    pv_lantaka.add_polyline_taper("bronze_cast", [(0.0, 0.0, -0.78), (0.0, 0.0, 0.18), (0.0, 0.0, 0.96)], 0.135, 0.085, n_seg=16)
    pv_lantaka.add_annulus("bronze_verdigris", 0.08, 0.13, 0.88, 0.98, n_seg=16, axis="z")
    pv_lantaka.add_sphere("bronze_cast", 0.095, center=(0.0, 0.0, -0.86))
    pv_lantaka.add_box("gold_bullion", (0.06, 0.11, 0.28), (0.0, 0.13, 0.42))

    pv_quoin = MultiMatMeshBuilder("Mesh_QuoinWheel", mats)
    _spoked_wheel(pv_quoin, "bronze_cast", "iron_forged", "gold_bullion", 0.24, 0.038, 0.05, n_spokes=6, axis="x")

    out.append(("pirates", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_RecoilBarrel", translation=(0.0, 1.06, 0.08), visual=pv_lantaka),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.64, 0.72, -0.28), visual=pv_quoin),
        ] + _op_children(sid, (-0.18, 0.0, -1.48), (2.80, 1.38, 2.60))
    )))

    # 13. Pirates: Boiling Bay Cliffside Wrecker's False-Beacon Brazier Rig
    sid = "boiling_bay_false_beacon_brazier_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("basalt_throne", 1.56, 1.42, 0.26, n_seg=10, smooth=False, center=(0.0, 0.13, 0.0))
    # Heavy tarred-spar cliffside wrecker's tripod legs meeting at y = 2.86
    for i in range(3):
        a = i * TAU / 3.0 + math.pi / 3.0
        st.add_tube_between("tarred_timber", (math.cos(a) * 1.18, 0.24, math.sin(a) * 1.18), (0.0, 2.86, -0.22), 0.095, 0.075, n_seg=10)
    st.add_cylinder("iron_forged", 0.16, 0.14, 0.24, n_seg=12, center=(0.0, 2.94, -0.22))
    st.add_cylinder("ship_teak", 0.30, 0.26, 0.48, n_seg=14, center=(-0.78, 0.50, 0.42))
    st.add_sphere("sulfur_crust", 0.24, center=(-0.78, 0.76, 0.42), scale_xyz=(1.0, 0.45, 1.0))
    st.add_quad_panel("plaque_pirates", 0.48, 0.48, (0.76, 0.62, 0.46))

    pv_jib = MultiMatMeshBuilder("Mesh_BeaconBoom", mats)
    pv_jib.add_tube_between("tarred_timber", (0.0, 0.12, -0.35), (0.0, 0.36, 1.18), 0.075, 0.060, n_seg=10)
    pv_jib.add_tube_between("iron_forged", (0.0, 0.34, 1.12), (0.0, -0.38, 1.12), 0.018, 0.018, n_seg=8)
    pv_jib.add_cylinder("rust_iron", 0.28, 0.36, 0.44, n_seg=12, center=(0.0, -0.60, 1.12))
    pv_jib.add_sphere("sulfur_flare_glow", 0.24, center=(0.0, -0.52, 1.12))

    pv_vane = MultiMatMeshBuilder("Mesh_ShutterVane", mats)
    pv_vane.add_box("rust_iron", (0.64, 0.52, 0.04), (0.0, 0.0, 0.0))
    pv_vane.add_annulus("brass_harbour", 0.12, 0.18, -0.03, 0.03, n_seg=14, axis="z", offset=(0.0, 0.0, 0.025))

    out.append(("pirates", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_AzimuthJib", translation=(0.0, 3.16, -0.22), visual=pv_jib),
            SceneNodeSpec(name="Pivot_DraftShutter", translation=(0.0, 1.68, 0.92), visual=pv_vane),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 2.56, 0.90)),
            SceneNodeSpec(name="BeamOriginMarker", translation=(0.0, 2.56, 1.08)),
        ] + _op_children(sid, (0.0, 0.0, -1.62), (3.12, 3.65, 3.12))
    )))

    # 14. Pirates: Ship-Timber Gallows-Beam Prize Steelyard Scale Rig
    sid = "pirate_gibbet_prize_steelyard_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("tarred_timber", (3.40, 0.20, 2.00), (0.0, 0.10, 0.0))
    # Central gallows upright post + knee braces at z = -0.36
    st.add_box("tarred_timber", (0.26, 3.32, 0.26), (0.0, 1.86, -0.36))
    st.add_box("tarred_timber", (0.24, 0.22, 0.88), (0.0, 3.44, -0.02))
    st.add_tube_between("ship_teak", (0.0, 2.52, -0.32), (0.0, 3.38, 0.28), 0.065, 0.065, n_seg=8)
    st.add_quad_panel("plaque_pirates", 0.52, 0.52, (0.0, 1.56, -0.21))

    pv_beam = MultiMatMeshBuilder("Mesh_SteelyardBeam", mats)
    pv_beam.add_box("ship_teak", (2.36, 0.13, 0.11), (0.0, 0.0, 0.0))
    pv_beam.add_box("iron_forged", (0.18, 0.20, 0.15), (0.0, 0.02, 0.0))
    pv_beam.add_cylinder("bronze_cast", 0.04, 0.01, 0.34, n_seg=10, center=(0.0, 0.26, 0.0))

    pv_chest = MultiMatMeshBuilder("Mesh_PrizeChest", mats)
    pv_chest.add_box("ship_teak", (0.68, 0.44, 0.46), (0.0, 0.0, 0.0))
    for sx in (-0.24, 0.24):
        pv_chest.add_box("iron_forged", (0.05, 0.46, 0.48), (sx, 0.0, 0.0))
    pv_chest.add_box("gold_bullion", (0.10, 0.12, 0.03), (0.0, 0.04, 0.24))
    pv_chest.add_tube_between("iron_forged", (0.0, 0.22, 0.0), (0.0, 0.96, 0.0), 0.018, 0.018, n_seg=8)

    pv_shot = MultiMatMeshBuilder("Mesh_IronShotCounterweight", mats)
    pv_shot.add_cylinder("iron_forged", 0.30, 0.28, 0.06, n_seg=16, center=(0.0, -0.16, 0.0))
    for ang in (0.0, TAU / 3.0, 2.0 * TAU / 3.0):
        pv_shot.add_sphere("iron_forged", 0.12, center=(math.cos(ang) * 0.11, -0.02, math.sin(ang) * 0.11))
    pv_shot.add_sphere("gold_bullion", 0.09, center=(0.0, 0.14, 0.0))
    pv_shot.add_tube_between("iron_forged", (0.0, 0.22, 0.0), (0.0, 0.96, 0.0), 0.018, 0.018, n_seg=8)

    out.append(("pirates", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, 3.08, 0.36), visual=pv_beam),
            SceneNodeSpec(name="Pivot_PanPivot_Chest", translation=(-0.98, 1.48, 0.36), visual=pv_chest),
            SceneNodeSpec(name="Pivot_PanPivot_Shot", translation=(0.98, 1.48, 0.36), visual=pv_shot),
        ] + _op_children(sid, (0.0, 0.0, 1.36), (3.40, 3.58, 2.00))
    )))

    return out


# ==============================================================================
# 4. 14 TRAILSIDE & COASTAL SETPIECES (`ringsea_throne_trailside_kit.glb`)
# ==============================================================================

def _setpiece_node(name: str, mb: MultiMatMeshBuilder, col_size: Tuple[float, float, float]) -> SceneNodeSpec:
    pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    min_y = float(pts[:, 1].min())
    assert abs(min_y) <= 1e-4, f"{name}: min_y={min_y:.5f} != 0"
    cx, cy, cz = col_size
    return SceneNodeSpec(
        name=name,
        visual=mb,
        children=[
            SceneNodeSpec(
                name=f"{name}-convcolonly",
                collider=build_convex_box_collider((cx, cy, cz), y0=0.0, cx=0.0, cz=0.0),
            )
        ],
    )


def build_all_14_setpieces(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # 1. Zeijani_BismuthThundereggKivaShrine (0% IRON!)
    nm = "Zeijani_BismuthThundereggKivaShrine"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("tuff_cream", 1.56, 1.42, 0.24, n_seg=12, center=(0.0, 0.12, 0.0))
    mb.add_box("tuff_red", (1.96, 1.68, 0.92), (0.0, 1.08, -0.24))
    for k in range(3):
        mb.add_box("tuff_cream", (2.18 - k * 0.34, 0.22, 1.02 - k * 0.08), (0.0, 2.02 + k * 0.20, -0.24))
    # Split volcanic thunderegg geode lined with iridescent hopper bismuth crystals & copper offering lamp
    mb.add_sphere("basalt_polished", 0.58, center=(0.0, 1.18, 0.22), scale_xyz=(1.0, 1.15, 0.55))
    for k in range(7):
        ang = (k / 7.0) * TAU
        mb.add_crystal_prism("bismuth_crystal", (math.cos(ang) * 0.22, 1.12 + math.sin(ang) * 0.22, 0.36), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 1.0), 0.09, 0.28, n_sides=4)
    mb.add_quad_panel("plaque_zeijani", 0.62, 0.42, (0.0, 2.18, 0.28))
    for sx in (-0.82, 0.82):
        mb.add_lathe("copper_hammered", [(0.0, 0.0), (0.16, 0.04), (0.20, 0.14), (0.12, 0.18)], n_seg=14, offset=(sx, 0.24, 0.56))
        mb.add_sphere("alecap_glow", 0.09, center=(sx, 0.44, 0.56))
    out.append(("zeijani", _setpiece_node(nm, mb, (3.12, 2.55, 2.20))))

    # 2. Zeijani_LavaTubePoisonSallyMouth (0% IRON!)
    nm = "Zeijani_LavaTubePoisonSallyMouth"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_throne", 1.85, 1.68, 0.22, n_seg=12, smooth=False, center=(0.0, 0.11, 0.0))
    mb.add_rock_boulder("basalt_throne", (1.55, 1.12, 1.05), 0.18, cx=0.0, cz=-0.36, seed=17)
    # Concealed tuff sally-port lintel + bronze-grille poison-fume vent & obsidian warning spikes
    for sx in (-0.68, 0.68):
        mb.add_box("tuff_cream", (0.34, 1.48, 0.52), (sx, 0.96, 0.28))
    mb.add_box("tuff_red", (1.76, 0.28, 0.58), (0.0, 1.82, 0.28))
    for gx in (-0.36, -0.12, 0.12, 0.36):
        mb.add_cylinder("bronze_verdigris", 0.025, 0.025, 1.38, n_seg=8, center=(gx, 0.96, 0.32))
    mb.add_sphere("poison_fume_glow", 0.34, center=(0.0, 0.48, 0.36), scale_xyz=(1.4, 0.65, 0.8))
    for sx in (-1.06, 1.06):
        mb.add_crystal_prism("obsidian_glass", (sx, 0.22, 0.64), (sx * 0.2, 1.0, 0.3), 0.12, 0.68, n_sides=5)
    out.append(("zeijani", _setpiece_node(nm, mb, (3.60, 2.35, 2.60))))

    # 3. Zeijani_GlowFungusWedgeWayPillar (0% IRON!)
    nm = "Zeijani_GlowFungusWedgeWayPillar"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("tuff_cream", 0.96, 0.86, 0.24, n_seg=8, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_cylinder("tuff_red", 0.66, 0.58, 0.26, n_seg=8, smooth=False, center=(0.0, 0.37, 0.0))
    mb.add_box("tuff_cream", (0.64, 2.38, 0.64), (0.0, 1.69, 0.0))
    mb.add_box("tuff_red", (0.82, 0.20, 0.82), (0.0, 2.98, 0.0))
    mb.add_quad_panel("plaque_zeijani", 0.48, 0.68, (0.0, 1.72, 0.325))
    # Bronze lantern-cage crown housing bioluminescent cyan glow-fungus cap
    mb.add_annulus("bronze_cast", 0.26, 0.34, 0.0, 0.05, n_seg=16, axis="y", offset=(0.0, 3.08, 0.0))
    for i in range(4):
        a = i * TAU / 4.0 + math.pi / 4.0
        mb.add_cylinder("copper_hammered", 0.022, 0.022, 0.52, n_seg=8, center=(math.cos(a) * 0.28, 3.38, math.sin(a) * 0.28))
    mb.add_sphere("cyan_fungus_glow", 0.24, center=(0.0, 3.38, 0.0), scale_xyz=(1.15, 0.72, 1.15))
    mb.add_cylinder("tuff_cream", 0.40, 0.08, 0.28, n_seg=8, smooth=False, center=(0.0, 3.78, 0.0))
    out.append(("zeijani", _setpiece_node(nm, mb, (1.92, 3.92, 1.92))))

    # 4. Islanders: Kautoa_SumbaMegalithicDolmenTomb
    nm = "Kautoa_SumbaMegalithicDolmenTomb"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("coral_limestone", (3.60, 0.24, 2.80), (0.0, 0.12, 0.0))
    for sx in (-1.12, 1.12):
        for sz in (-0.68, 0.68):
            mb.add_box("megalith_slab", (0.38, 1.18, 0.42), (sx, 0.83, sz))
    # Massive overhanging Sumba cap-slab + carved ancestor penji stele w/ buffalo horns
    mb.add_box("megalith_slab", (3.24, 0.34, 2.28), (0.0, 1.59, 0.0))
    mb.add_box("coral_limestone", (0.52, 1.48, 0.26), (0.0, 2.50, 0.78))
    mb.add_quad_panel("plaque_islander", 0.42, 0.62, (0.0, 2.38, 0.915))
    for sx in (-1.0, 1.0):
        mb.add_polyline_taper("buffalo_horn", [(0.0, 3.16, 0.82), (sx * 0.42, 3.28, 0.86), (sx * 0.64, 3.58, 0.84)], 0.055, 0.018, n_seg=8)
    out.append(("islanders", _setpiece_node(nm, mb, (3.60, 3.62, 2.80))))

    # 5. Islanders: Hikau_WhiteMoonMaraeAncestorPost
    nm = "Hikau_WhiteMoonMaraeAncestorPost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_throne", 1.38, 1.24, 0.28, n_seg=10, smooth=False, center=(0.0, 0.14, 0.0))
    mb.add_cylinder("koa_carved", 0.24, 0.20, 3.18, n_seg=14, center=(0.0, 1.87, 0.0))
    for hy in (0.95, 1.85, 2.75):
        mb.add_torus("sennit_rope", 0.23, 0.025, n_maj=14, n_min=6, offset=(0.0, hy, 0.0))
    mb.add_quad_panel("plaque_islander", 0.38, 0.86, (0.0, 1.40, 0.23))
    # Luminous nacre White-Moon disc atop carved buffalo-horn cradle
    for sx in (-1.0, 1.0):
        mb.add_polyline_taper("buffalo_horn", [(0.0, 3.42, 0.0), (sx * 0.46, 3.58, 0.0), (sx * 0.58, 3.96, 0.0)], 0.052, 0.018, n_seg=8)
    mb.add_cylinder("nacre_pearl", 0.42, 0.42, 0.08, n_seg=24, axis="z", center=(0.0, 3.88, 0.0))
    out.append(("islanders", _setpiece_node(nm, mb, (2.76, 4.32, 2.76))))

    # 6. Islanders: Kautoa_SolarSaltPanAndGlasswortKiln
    nm = "Kautoa_SolarSaltPanAndGlasswortKiln"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("coral_limestone", (3.80, 0.22, 2.80), (0.0, 0.11, 0.0))
    # Twin terraced brine evaporation pans w/ glistening white salt crust
    for sx in (-0.86, 0.72):
        mb.add_box("salt_crust", (1.32, 0.06, 1.96), (sx, 0.25, 0.16))
    mb.add_box("coral_limestone", (0.14, 0.14, 2.10), (-0.07, 0.26, 0.16))
    # Conical coral-and-clay glasswort soda-ash kiln at rear-right + bamboo brine chute
    mb.add_lathe("tuff_brick", [(0.62, 0.0), (0.56, 0.48), (0.38, 1.06), (0.24, 1.38), (0.18, 1.38)], n_seg=16, offset=(1.12, 0.22, -0.78))
    mb.add_sphere("ember_glow", 0.18, center=(1.12, 0.42, -0.26), scale_xyz=(1.0, 0.8, 0.5))
    mb.add_tube_between("bamboo_gold", (-1.42, 0.88, -0.88), (-0.86, 0.42, -0.32), 0.055, 0.048, n_seg=10)
    out.append(("islanders", _setpiece_node(nm, mb, (3.80, 1.68, 2.80))))

    # 7. Islanders: Islander_NacrePearlLagoonMarker
    nm = "Islander_NacrePearlLagoonMarker"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("coral_limestone", 1.08, 0.92, 0.26, n_seg=10, smooth=False, center=(0.0, 0.13, 0.0))
    for i in range(3):
        a = i * TAU / 3.0
        mb.add_tube_between("bamboo_gold", (math.cos(a) * 0.68, 0.22, math.sin(a) * 0.68), (0.0, 2.96, 0.0), 0.052, 0.040, n_seg=10)
    mb.add_torus("sennit_rope", 0.14, 0.025, n_maj=14, n_min=6, offset=(0.0, 2.76, 0.0))
    # Strung giant pearl-oyster shells & glowing lagoon shell-lantern
    for k in range(3):
        mb.add_cylinder("nacre_pearl", 0.18 - k * 0.02, 0.18 - k * 0.02, 0.035, n_seg=16, axis="z", center=(0.0, 2.28 - k * 0.38, 0.0))
    mb.add_sphere("cyan_fungus_glow", 0.14, center=(0.0, 3.12, 0.0))
    out.append(("islanders", _setpiece_node(nm, mb, (2.16, 3.28, 2.16))))

    # 8. Hookfleet: PortMira_FiftyKmTruceBoundaryBuoy
    nm = "PortMira_FiftyKmTruceBoundaryBuoy"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_throne", 1.36, 1.24, 0.24, n_seg=12, center=(0.0, 0.12, 0.0))
    # Riveted cupronickel & truce-blue buoy float drum + brass lattice bell-tower + glowing beacon
    mb.add_lathe("cupronickel", [(0.68, 0.0), (0.98, 0.28), (1.02, 0.68), (0.76, 0.98), (0.28, 1.08)], n_seg=20, offset=(0.0, 0.24, 0.0))
    mb.add_annulus("truce_blue_cloth", 0.96, 1.04, -0.14, 0.14, n_seg=20, axis="y", offset=(0.0, 0.78, 0.0))
    for i in range(4):
        a = i * TAU / 4.0 + math.pi / 4.0
        mb.add_tube_between("brass_harbour", (math.cos(a) * 0.56, 1.22, math.sin(a) * 0.56), (math.cos(a) * 0.24, 3.12, math.sin(a) * 0.24), 0.036, 0.028, n_seg=8)
    mb.add_quad_panel("plaque_hookfleet", 0.58, 0.58, (0.0, 2.08, 0.42))
    mb.add_lathe("brass_harbour", [(0.22, 0.0), (0.16, 0.18), (0.08, 0.30), (0.0, 0.32)], n_seg=16, offset=(0.0, 2.48, 0.0))
    mb.add_sphere("lamp_glass", 0.22, center=(0.0, 3.32, 0.0))
    mb.add_sphere("ember_glow", 0.14, center=(0.0, 3.32, 0.0))
    out.append(("hookfleet", _setpiece_node(nm, mb, (2.72, 3.58, 2.72))))

    # 9. Hookfleet: Hookfleet_CutSubmarineConningWatchpost
    nm = "Hookfleet_CutSubmarineConningWatchpost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("coral_limestone", (3.20, 0.24, 2.60), (0.0, 0.12, 0.0))
    # Streamlined fairwater sail cut from a pre-Cataclysm Ancient submarine hull
    mb.add_cylinder("steel_ancient", 0.96, 0.84, 2.68, n_seg=18, center=(0.0, 1.58, 0.0), rot=None)
    mb.add_box("steel_ancient", (1.28, 2.64, 2.18), (0.0, 1.56, -0.12))
    # Bridge wings, brass periscope standards & armored glass portholes
    mb.add_box("cupronickel", (2.46, 0.46, 0.92), (0.0, 2.98, 0.18))
    for sx in (-0.42, 0.42):
        mb.add_annulus("brass_harbour", 0.14, 0.22, -0.04, 0.04, n_seg=16, axis="z", offset=(sx, 2.12, 0.98))
        mb.add_sphere("lamp_glass", 0.14, center=(sx, 2.12, 0.98), scale_xyz=(1.0, 1.0, 0.35))
    mb.add_cylinder("cupronickel", 0.055, 0.045, 1.24, n_seg=10, center=(-0.28, 3.68, -0.18))
    mb.add_box("brass_harbour", (0.18, 0.14, 0.26), (-0.28, 4.30, -0.10))
    mb.add_quad_panel("plaque_hookfleet", 0.56, 0.56, (0.0, 1.24, 0.99))
    out.append(("hookfleet", _setpiece_node(nm, mb, (3.20, 4.40, 2.60))))

    # 10. Hookfleet / Hykkousoi: Hykkousoi_GrownNacreTideShrine
    nm = "Hykkousoi_GrownNacreTideShrine"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("coral_limestone", 1.48, 1.32, 0.26, n_seg=16, center=(0.0, 0.13, 0.0))
    # Organic fluted Ys-lineage grown shell-nacre ribbed arch canopy + tide basin
    mb.add_lathe("nacre_ys", [(0.78, 0.0), (0.86, 0.24), (0.64, 0.52), (0.58, 0.56), (0.0, 0.42)], n_seg=22, offset=(0.0, 0.26, 0.18))
    for i in range(5):
        a = -0.85 + i * 0.425
        sx = math.sin(a) * 0.96
        sz = -0.28 - math.cos(a) * 0.42
        mb.add_polyline_taper("nacre_ys", [(sx, 0.24, sz), (sx * 0.82, 1.78, sz * 0.85), (0.0, 2.86, 0.08)], 0.13, 0.055, n_seg=12)
    mb.add_sphere("cyan_fungus_glow", 0.19, center=(0.0, 0.84, 0.18))
    mb.add_torus("brass_harbour", 0.24, 0.022, n_maj=18, n_min=6, offset=(0.0, 2.86, 0.08))
    out.append(("hookfleet", _setpiece_node(nm, mb, (2.96, 3.02, 2.96))))

    # 11. Throne Kipuka: Throne_DeadAirCanaryWarningCairn
    nm = "Throne_DeadAirCanaryWarningCairn"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_throne", 1.34, 1.18, 0.24, n_seg=10, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_rock_boulder("basalt_throne", (0.88, 0.72, 0.82), 0.20, cx=0.0, cz=-0.12, seed=31)
    mb.add_rock_boulder("tuff_red", (0.58, 0.52, 0.54), 1.08, cx=0.0, cz=-0.10, seed=42)
    mb.add_annulus("sulfur_crust", 0.62, 0.96, 0.0, 0.05, n_seg=14, axis="y", offset=(0.0, 0.24, 0.0))
    # Bamboo & bronze gallows arm holding LOW-HUNG dead-air CO2 warning lantern & canary-cage at knee/waist height!
    mb.add_cylinder("bamboo_gold", 0.055, 0.045, 2.38, n_seg=10, center=(-0.48, 1.42, 0.18))
    mb.add_box("bamboo_gold", (1.28, 0.07, 0.07), (0.06, 2.48, 0.18))
    # High safety reference cage (y=1.96) vs low CO2 sump canary-cage (y=0.68)
    for lx, ly in ((0.18, 1.96), (0.58, 0.68)):
        mb.add_tube_between("sennit_rope", (lx, 2.48, 0.18), (lx, ly + 0.22, 0.18), 0.010, 0.010, n_seg=6)
        mb.add_cylinder("bamboo_lattice", 0.16, 0.16, 0.32, n_seg=12, center=(lx, ly, 0.18))
        mb.add_sphere("sulfur_flare_glow" if ly > 1.0 else "ember_glow", 0.08, center=(lx, ly, 0.18))
    out.append(("throne", _setpiece_node(nm, mb, (2.68, 2.68, 2.40))))

    # 12. Pirates: NoahsRegret_HookedSunPrizeCacheCove
    nm = "NoahsRegret_HookedSunPrizeCacheCove"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("coral_limestone", 1.62, 1.48, 0.22, n_seg=12, smooth=False, center=(0.0, 0.11, 0.0))
    mb.add_rock_boulder("basalt_throne", (1.18, 0.86, 0.92), 0.18, cx=-0.42, cz=-0.46, seed=19)
    # Tarpaulin-draped iron-bound sea-chest, grog puncheons & Gold-on-Black Hooked-Sun jack banner on boat-hook spar
    mb.add_box("ship_teak", (0.96, 0.56, 0.62), (0.28, 0.50, 0.22), rot=rot_y(-0.22))
    mb.add_box("iron_forged", (1.00, 0.08, 0.66), (0.28, 0.76, 0.22), rot=rot_y(-0.22))
    mb.add_cylinder("ship_teak", 0.28, 0.28, 0.72, n_seg=16, center=(-0.68, 0.58, 0.36))
    mb.add_cylinder("tarred_timber", 0.045, 0.035, 3.12, n_seg=10, center=(0.86, 1.76, -0.24))
    mb.add_quad_panel("plaque_pirates", 0.88, 0.64, (0.40, 2.76, -0.22), double_sided=True)
    out.append(("pirates", _setpiece_node(nm, mb, (3.24, 3.36, 2.96))))

    # 13. Pirates: BoilingBay_ScreamerDeadDropAltar
    nm = "BoilingBay_ScreamerDeadDropAltar"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_throne", 1.38, 1.24, 0.24, n_seg=10, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_box("basalt_polished", (1.56, 0.82, 0.96), (0.0, 0.65, 0.0))
    mb.add_annulus("sulfur_crust", 0.42, 0.68, 0.0, 0.04, n_seg=14, axis="y", offset=(0.0, 1.06, 0.0))
    # Bleached skull-totem & rusted iron contraband lockbox + sulfur cresset
    for sx in (-0.54, 0.54):
        mb.add_cylinder("rust_iron", 0.045, 0.035, 1.56, n_seg=8, center=(sx, 1.84, -0.26))
        mb.add_sphere("bone_bleached", 0.16, center=(sx, 2.68, -0.26), scale_xyz=(0.88, 1.08, 0.96))
    mb.add_box("rust_iron", (0.58, 0.34, 0.40), (-0.18, 1.23, 0.08))
    mb.add_sphere("sulfur_flare_glow", 0.15, center=(0.44, 1.22, 0.16))
    mb.add_quad_panel("plaque_pirates", 0.52, 0.42, (0.0, 0.66, 0.49))
    out.append(("pirates", _setpiece_node(nm, mb, (2.76, 2.88, 2.48))))

    # 14. Pirates: Corsair_FalseLanternWreckerCrag
    nm = "Corsair_FalseLanternWreckerCrag"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_throne", 1.46, 1.32, 0.24, n_seg=10, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_rock_boulder("basalt_throne", (1.06, 1.24, 0.96), 0.18, cx=-0.18, cz=-0.16, seed=73)
    # Cantilevered broken ship-bowsprit spar projecting a hooded decoy storm-lantern over the surf
    mb.add_tube_between("tarred_timber", (-0.64, 1.48, -0.48), (0.86, 2.86, 0.72), 0.11, 0.065, n_seg=10)
    mb.add_tube_between("iron_forged", (0.82, 2.82, 0.68), (0.82, 2.18, 0.68), 0.018, 0.018, n_seg=8)
    mb.add_cylinder("rust_iron", 0.22, 0.26, 0.42, n_seg=12, center=(0.82, 1.96, 0.68))
    mb.add_sphere("sulfur_flare_glow", 0.18, center=(0.82, 1.94, 0.74))
    out.append(("pirates", _setpiece_node(nm, mb, (2.92, 3.05, 2.64))))

    return out


# ==============================================================================
# 5. KINEMATIC 16-PHASE SELF-CLIPPING & 0%-IRON ZEIJANI CANON AUDITS
# ==============================================================================

def _classify_mode_py(nm: str) -> str:
    low = nm.lower()
    if low == "pivot_platenblock":
        return "platen_drop_y"
    if "pullbar" in low or "capstanbar" in low:
        return "press_bar_y"
    if "wheelshaft" in low:
        return "spin_y"
    if "vernier" in low or "sheavepulley" in low or "lynevalve" in low:
        return "spin_z"
    if "spindle" in low:
        return "screw_press_y"
    if "flywheel" in low:
        return "spin_x"
    if "bellyoke" in low:
        return "bell_yoke_x"
    if "balancebeam" in low:
        return "lever_osc_z"
    if "counterweightblock" in low or "bucketrope" in low:
        return "hoist_y"
    if "panpivot" in low:
        return "scale_pan_y"
    if "recoil" in low:
        return "slide_z"
    if "counterweightslide" in low:
        return "slide_x"
    if "draftshutter" in low:
        return "door_flap_out_x"
    if "azimuth" in low or "jib" in low:
        return "yaw_osc_y"
    if "speculummirror" in low or "elevationtrunnion" in low:
        return "lever_osc_x_tiny"
    return "lever_osc_x"


def _gather_used_mats(node: SceneNodeSpec) -> Set[str]:
    used: Set[str] = set()
    if node.visual is not None:
        for mk in node.visual._pos.keys():
            used.add(mk.removeprefix("mat_"))
    for ch in node.children:
        used |= _gather_used_mats(ch)
    return used


def _assert_zero_ferrous_zeijani(label: str, node: SceneNodeSpec) -> None:
    used = _gather_used_mats(node)
    bad = used & FERROUS_MAT_KEYS
    assert not bad, f"CANON VIOLATION on Zeijani asset {label}: ferrous material(s) {sorted(bad)}!"


def audit_station_16_phases(sid: str, root: SceneNodeSpec) -> float:
    assert root.visual is not None
    static_pts = np.vstack([np.vstack(v) for v in root.visual._pos.values()])
    assert abs(float(static_pts[:, 1].min())) <= 1e-4, f"{sid}: static min_y={static_pts[:, 1].min():.5f} != 0"

    pivots = []
    for ch in root.children:
        if ch.name.startswith("Pivot_") and ch.visual is not None:
            pts = np.vstack([np.vstack(v) for v in ch.visual._pos.values()])
            pivots.append((ch.name, _classify_mode_py(ch.name), len(pivots), np.asarray(ch.translation, np.float32), pts))

    assert len(pivots) >= 2, f"{sid}: expected >= 2 animated Pivot_* nodes, got {len(pivots)}"

    def _sub(pts: np.ndarray, cap: int = 450) -> np.ndarray:
        return pts if len(pts) <= cap else pts[:: max(1, len(pts) // cap)]

    st_sub = _sub(static_pts, 650)
    worst_clr = 999.0

    for step_i in range(16):
        clock_sec = (step_i / 16.0) * TAU
        world_sets = []
        for nm, mode, idx, bpos, lpts in pivots:
            ph = clock_sec * 2.2 + float(idx) * 0.65
            rmat = np.eye(3, dtype=np.float32)
            pos = bpos.copy()
            if mode == "spin_y":
                rmat = rot_y(clock_sec * 1.35)
            elif mode == "spin_z":
                rmat = rot_z(clock_sec * 1.65)
            elif mode == "spin_x":
                rmat = rot_x(clock_sec * 1.85)
            elif mode == "platen_drop_y":
                pos[1] -= (0.5 - 0.5 * math.cos(clock_sec * 2.4)) * 0.08
            elif mode == "press_bar_y":
                rmat = rot_y(math.sin(clock_sec * 2.4) * 0.48)
            elif mode == "screw_press_y":
                cyc = math.sin(clock_sec * 2.4)
                rmat = rot_y(cyc * 1.6)
                pos[1] -= max(0.0, cyc) * 0.07
            elif mode == "bell_yoke_x":
                rmat = rot_x(math.sin(clock_sec * 2.6) * 0.14)
            elif mode == "hoist_y":
                pos[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.14
            elif mode == "scale_pan_y":
                sgn = 1.0 if (idx % 2) == 0 else -1.0
                pos[1] += sgn * math.sin(clock_sec * 1.9) * 0.045
            elif mode == "slide_z":
                pos[2] += math.sin(ph * 1.5) * 0.09
            elif mode == "slide_x":
                pos[0] += math.sin(ph * 1.1) * 0.10
            elif mode == "door_flap_out_x":
                rmat = rot_x(-(0.5 - 0.5 * math.cos(ph)) * 0.06)
            elif mode == "yaw_osc_y":
                rmat = rot_y(math.sin(ph * 0.65) * 0.34)
            elif mode == "lever_osc_z":
                rmat = rot_z(math.sin(ph) * 0.14)
            elif mode == "lever_osc_x_tiny":
                rmat = rot_x(math.sin(ph) * 0.05)
            else:
                rmat = rot_x(math.sin(ph) * 0.20)

            wpts = (lpts @ rmat.T) + pos
            assert float(wpts[:, 1].min()) >= 0.02, f"{sid}/{nm}: dips near/below ground ({wpts[:, 1].min():.3f} m)"
            wsub = _sub(wpts, 350)
            clr_st = float(np.linalg.norm(wsub[:, None, :] - st_sub[None, :, :], axis=-1).min())
            if clr_st < 0.030:
                raise AssertionError(f"{sid}: {nm} clips static Base at phase {step_i} (min_dist={clr_st:.4f} m < 0.030 m)")
            worst_clr = min(worst_clr, clr_st)
            world_sets.append((nm, wsub))

        for i in range(len(world_sets)):
            for j in range(i + 1, len(world_sets)):
                d_ij = float(np.linalg.norm(world_sets[i][1][:, None, :] - world_sets[j][1][None, :, :], axis=-1).min())
                if d_ij < 0.030:
                    raise AssertionError(f"{sid}: {world_sets[i][0]} clips {world_sets[j][0]} at phase {step_i} ({d_ij:.4f} m)")
                worst_clr = min(worst_clr, d_ij)

    return worst_clr


def main() -> None:
    print("=== Building 14 Ring-Sea & Throne 1K-PBR Hero Stations + 14 Trailside/Coastal Setpieces ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    stations = build_all_14_stations(mats)
    assert len(stations) == 14
    for idx, (cult, sid, root_spec) in enumerate(stations, 1):
        if cult == "zeijani":
            _assert_zero_ferrous_zeijani(sid, root_spec)
        min_clr = audit_station_16_phases(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_ringsea_throne_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx:2d}/14] {sid + '.glb':<48} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f} | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )

    setpieces = build_all_14_setpieces(mats)
    assert len(setpieces) == 14
    root_specs: List[SceneNodeSpec] = []
    for cult, sp_node in setpieces:
        if cult == "zeijani":
            _assert_zero_ferrous_zeijani(sp_node.name, sp_node)
        root_specs.append(sp_node)

    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB,
        "ringsea_throne_trailside_kit",
        root_specs,
        mats,
        "build_ringsea_throne_stations_and_setpieces.py",
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(
            f"  [Setpiece {idx:2d}/14] {rname:<44} | {rtris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}"
        )
    print(
        f"[OK] Exported {SETPIECE_OUT_GLB.name}: 14 roots, {sp_tris} tris, {sp_bytes / (1024.0 * 1024.0):.2f} MB (100% 1K PBR, 0% Zeijani iron)!"
    )


if __name__ == "__main__":
    main()
