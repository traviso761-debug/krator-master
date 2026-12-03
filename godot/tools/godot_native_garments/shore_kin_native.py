#!/usr/bin/env python3
"""Godot-Native Shore-Kin (`shore_kin` · Arch Half-Divers & Client Villages) 1K PBR + `UV2`-Beveled Wardrobe Suite
(`godot/tools/godot_native_garments/shore_kin_native.py`).

Implements Lane FB2 (`fleet_born_and_deep_ward_scope.md` §1, §3.2, §3.3, §4.1):
  - `9` symmetric M+F tiers (`8` Arch Half-Diver & Hinterland Client crowd tiers summing to exact `Decimal("1.000000")`
    + `1` `0.0`-share Named Elder `npc_shorekin_byssus_syndic` *Jīn-Sīla Byssus-Hand* strictly LAST)
    = `54M + 54F = 108` rigged 1K PBR + `UV2`-beveled `.glb` + `.gshapes.bin` garments (`skn_{m,f}_*`).
  - Strict Half-Diver Canonical Doctrine:
      * Mixed Fleet-Born + Hueru-Kuran + Eternian Farside + Low-Ria coastal client lineage (`2–4 min` dive to `20–30 m`):
        EXPLICITLY OMITS `sclera_color`, `nictitating`, `lip_color`, `nail_color`, and `mod_cflit_valved_nostrils`
        (`"mods": []`, `0` `mod_gills`, `0` frog-webbed hands).
      * `0%` ferrous iron / rusty steel (`100%` `paktong`, `bronze`, `nephrite`, `whalebone`, `sea-byssus`,
        `ray-hide`, `pandan`, `kauri-bark`, `coir`).
      * Samples all 4 `core/materials/patterns/fleet-born/` PBR sets alongside Arch indigo, Hueru nautical totem,
        golden `sea-byssus` (`cloth.silk.golden_cable`), kauri canvas, laterite-and-teal sap wraps, and pandan basketry.
      * Equips all `5` doctrinal Shore-Kin / Half-Diver props (`sk_kauri_peavey_cant_hook`,
        `sk_barnacle_caulking_adze`, `sk_byssus_drop_spindle`, `sk_paktong_steelyard_scale`,
        `fb_paktong_toggle_harpoon`).

STRICT ISOLATION:
  - Writes ONLY `godot/tools/godot_native_garments/out/shore_kin_manifest.json` and
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/skn_*` (`.glb` + `.gshapes.bin`).
  - Does NOT touch `core/charactermodels/`, `peoples.json`, `kchar*.gd`, `item_catalog.gd`, `kits/`,
    or run `merge_native_overlay.py`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
import copy
from decimal import Decimal
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Tuple

HERE = Path(__file__).resolve().parent
GODOT_TOOLS_DIR = HERE.parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"

for _p in (str(HERE), str(GODOT_TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import compiler as gnat  # noqa: E402
from garments.core import set_body  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402

from cflit_qbon_native import (  # noqa: E402
    build_6slot_tier,
    fleetborn_pbr_scope,
    make_fleetborn_pattern_pbr_fn,
    verify_garment_batch,
)

CULTURE_ID = "shore_kin"
PREFIX = "skn"

REQUIRED_SK_PROPS: Dict[str, Tuple[str, ...]] = {
    "sk_kauri_peavey_cant_hook":   ("R",),
    "sk_barnacle_caulking_adze":   ("R",),
    "sk_byssus_drop_spindle":      ("R", "L"),
    "sk_paktong_steelyard_scale":  ("R", "L"),
    "fb_paktong_toggle_harpoon":   ("R",),
}


# ===========================================================================================================
# 1. ALL 9 `shore_kin` TIER SPECIFICATIONS (`8` CLIENT CROWD TIERS + `1` NAMED ELDER `0.0` STRICTLY LAST)
# ===========================================================================================================
def get_shore_kin_tier_specs() -> List[Tuple[str, str, str, Dict[str, Any]]]:
    p_paktong = P("fb_paktong", 0.02, fabric="metal.paktong.brushed")
    p_paktong_hi = P("fb_paktong_hi", 0.02, fabric="metal.paktong.brushed")
    p_bronze = P("fb_assay_bronze", 0.03, fabric="metal.bronze")
    p_nephrite = P("fb_nephrite", 0.02, fabric="stone.nephrite")
    p_whalebone = P("fb_whalebone", 0.04, fabric="organic.bone")
    p_shell_lime = P("sk_shell_lime", 0.03, fabric="shell.nacre")
    p_byssus = P("fb_byssus_gold", 0.03, fabric="cloth.silk.golden_cable")
    p_arch_indigo = P(
        "sk_arch_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.18, "sk_p_nacre_trim", "sk_shell_lime", "sk_arch_indigo", 0.25)],
        fabric="cloth.weave.twill",
    )
    p_creole_brocade = P(
        "sk_rian_cobalt", 0.04,
        panels=[PN(0.05, 0.95, "sk_p_hueru_totem", "fb_byssus_gold", "sk_rian_cobalt", 0.24)],
        fabric="cloth.brocade.damask",
    )
    p_kauri_canvas = P("sk_kauri_canvas", 0.05, fabric="cloth.canvas.oiled")
    p_kauri_bark = P("sk_kauri_bark", 0.06, fabric="cloth.bark.cedar")
    p_laterite = P(
        "sk_laterite_red", 0.05,
        bands=[B("bottom", 0.0, 0.22, "fb_p_seve_batik", "fb_seve_teal", "sk_laterite_red", 0.24)],
        fabric="cloth.cotton.coarse",
    )
    p_tar_hemp = P("sk_bitumen_tar", 0.05, fabric="cloth.oilskin.tarred_seams")
    p_brine_linen = P("sk_brine_linen", 0.05, fabric="cloth.linen.sea")
    p_pandan = P(
        "sk_pandan_straw", 0.05,
        bands=[B("bottom", 0.0, 0.16, "sk_p_basket", "fb_coir_rope", "sk_pandan_straw", 0.22)],
        fabric="straw.plaited",
    )
    p_coir = P("fb_coir_rope", 0.06, fabric="bark.coir")
    p_ray_hide = P("fb_ray_indigo", 0.04, fabric="leather.shagreen.rayskin")
    p_seal_oil = P("fb_seal_slick", 0.04, fabric="hide.sealslick.oiled")
    p_catechu = P(
        "fb_catechu_red", 0.04,
        bands=[B("bottom", 0.0, 0.22, "fb_p_catechu_rings", "fb_paktong_hi", "fb_catechu_red", 0.20)],
        fabric="cloth.canvas.oiled",
    )
    p_wave_scale = P(
        "fb_paktong", 0.03,
        panels=[PN(0.05, 0.95, "fb_p_wave_scale", "fb_paktong_hi", "fb_seve_teal", 0.18)],
        fabric="armor.paktong.wave_scale",
    )
    p_signal_flag = P(
        "fb_soap_linen", 0.05,
        panels=[PN(0.05, 0.95, "fb_p_signal_flags", "fb_catechu_red", "fb_seve_teal", 0.18)],
        fabric="cloth.canvas.oiled",
    )

    fn_catechu_creole = make_fleetborn_pattern_pbr_fn(
        "fleet-born/catechu-three-ring-border", rep_u=3.0, rep_v=2.0,
        tint_hex="#1d4c78", tint_mix=0.22, mode="catechu_rings", with_knot_tokens=True, with_byssus_trim=True,
    )
    fn_wave_scale = make_fleetborn_pattern_pbr_fn("fleet-born/paktong-wave-scale", rep_u=3.2, rep_v=2.2, mode="paktong_wave_scale")
    fn_laterite_seve = make_fleetborn_pattern_pbr_fn(
        "fleet-born/seve-bleue-batik", rep_u=2.8, rep_v=2.0, tint_hex="#983e28", tint_mix=0.42, mode="seve_batik",
    )
    fn_signal_patch = make_fleetborn_pattern_pbr_fn("fleet-born/signal-flag-patchwork", rep_u=2.5, rep_v=2.0, mode="signal_flags")

    return [
        # --- 8 ARCH HALF-DIVER & HINTERLAND CLIENT CROWD TIERS (EXACT SUM = 1.000000) ---
        ("sk_byssus_causeway_spinner", "0.165000", "Byssus-Causeway Golden Sea-Silk Spinner", {
            "slug": "byssus_spinner", "region": "fleetborn_cove",
            "hold": {"R": "sk_byssus_drop_spindle"},
            "head_style": "soft_cap", "with_brim": False, "p_head_main": p_pandan, "p_head_trim": p_byssus, "p_badge": p_shell_lime,
            "head_label": "Braided Pandan Sun-Kerchief & Byssus Thread-Pin",
            "torso_style": "robe", "slv_end": "elbow",
            "p_torso": p_arch_indigo, "p_sleeve": p_brine_linen, "p_trim": p_byssus, "p_belt": p_byssus,
            "with_plaque": True, "plaque_hw": 0.084, "plaque_hh": 0.090, "p_plaque": p_byssus,
            "torso_label": "Golden Sea-Byssus Work-Apron over Low-Ria/Arch Indigo Wrap",
            "p_glove_cuff": p_byssus, "p_glove_hand": p_shell_lime,
            "gloves_label": "Calcined Nacre Shell-Lime Carding Finger-Guards",
            "legs_style": "robeskirt", "p_legs": p_arch_indigo, "p_underlegs": p_brine_linen,
            "legs_label": "Arch Coastal Indigo Causeway Wrap-Skirt",
            "p_feet": p_pandan, "sandals": True,
            "feet_label": "Plaited Pandan Intertidal Causeway Sandals",
            "back_style": "basket_creel", "p_back": p_pandan, "p_back_accent": p_byssus,
            "back_label": "Woven Pandan Raw Mussel-Beard & Golden Byssus Creel",
        }),
        ("sk_kauri_chute_logger", "0.145000", "Kauri-Chute 529 m Spar & Timber Logger", {
            "slug": "kauri_logger", "region": "kauri_chute",
            "hold": {"R": "sk_kauri_peavey_cant_hook", "both": True},
            "head_style": "bare_circlet", "p_head_main": p_kauri_canvas, "p_head_trim": p_coir, "p_badge": p_bronze,
            "head_label": "Kauri-Chute Timberman Sweatband & Bronze Hook-Tally",
            "torso_style": "short_tunic", "slv_end": "elbow",
            "p_torso": p_kauri_canvas, "p_sleeve": p_brine_linen, "p_trim": p_kauri_bark, "p_belt": p_coir,
            "p_baldric": p_coir, "with_pauldrons": True, "p_pauldron": p_kauri_bark,
            "torso_label": "Kauri-Gum Waterproofed Canvas Jerkin & Coir Timber-Belt",
            "p_glove_cuff": p_kauri_bark, "p_glove_hand": p_seal_oil,
            "gloves_label": "Resin-Cured Leather & Bark Spar-Hauling Gauntlets",
            "p_legs": p_kauri_canvas, "with_tassets": True, "p_tasset": p_kauri_bark,
            "legs_label": "Kauri-Canvas Chute Breeches & Laced Bark Thigh-Guards",
            "plate_greaves": True, "poleyn": False, "sabatons": False, "p_feet": p_kauri_bark,
            "feet_label": "Laced Agathis-Bark Shin-Guards & Bronze-Calked Logger Boots",
            "back_style": "sounding_coil", "p_back": p_coir, "p_back_accent": p_bronze,
            "back_label": "Coiled Coir Timber-Snubbing Hawser & Pitch-Wedge Pack",
        }),
        ("sk_pycnandra_ash_kilner", "0.130000", "Pycnandra-Clamps Nickel Bio-Ash Kilner", {
            "slug": "pycnandra_kilner", "region": "pycnandra_clamps",
            "hold": {"R": "sk_barnacle_caulking_adze"},
            "head_style": "conical_hat", "r_hat": 0.220, "p_head_main": p_laterite, "p_head_trim": p_pandan,
            "head_label": "Heat-Shielded Woven Pandan Bio-Ash Kiln Cowl",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_laterite, "p_sleeve": p_kauri_canvas, "p_trim": p_paktong, "p_belt": p_seal_oil,
            "with_plaque": True, "p_plaque": p_seal_oil,
            "torso_pbr_fn": fn_laterite_seve,
            "torso_label": "Red-Laterite & Teal-Sap Stained Pycnandra Clamp-Kiln Tunic",
            "p_glove_cuff": p_seal_oil, "p_glove_hand": p_kauri_bark,
            "gloves_label": "Heavy Leather & Bark Calcining-Clamp Ash Gauntlets",
            "p_legs": p_laterite,
            "legs_label": "Ultramafic Red-Soil & Charcoal-Stained Kiln Trousers",
            "p_feet": p_seal_oil, "p_boot_shaft": p_kauri_canvas,
            "feet_label": "Thick-Soled Clamp-Ember Leather Kiln Boots",
            "back_style": "smelt_crucible", "p_back": p_pandan, "p_back_accent": p_paktong,
            "back_label": "Sealed Fireclay Nickel-Bioash Tithe Jar & Rake Pack",
        }),
        ("sk_pitch_ropewalk_twister", "0.125000", "Seep-Walk Bitumen-Pitch Ropewalk Twister", {
            "slug": "ropewalk_twister", "region": "seep_walk",
            "hold": {"R": "sk_byssus_drop_spindle"},
            "head_style": "soft_cap", "with_brim": True, "brim_w": 0.046, "p_head_main": p_tar_hemp, "p_head_trim": p_coir,
            "head_label": "Bitumen-Tarred Hemp Ropewalk Cap",
            "torso_style": "short_tunic", "slv_end": "wrist",
            "p_torso": p_tar_hemp, "p_sleeve": p_coir, "p_trim": p_coir, "p_belt": p_paktong,
            "p_baldric": p_coir,
            "torso_label": "Bitumen-Tarred Hemp Smock & Waist-Swivel Paktong Tow-Hook Belt",
            "p_glove_cuff": p_coir, "p_glove_hand": p_seal_oil,
            "gloves_label": "Rawhide & Paktong Strand-Laying Palm-Thimbles",
            "p_legs": p_tar_hemp, "bag": 0.014,
            "legs_label": "Pitch-Proofed Hemp Ropewalk Slops",
            "p_feet": p_seal_oil, "p_boot_shaft": p_coir,
            "feet_label": "Tarred-Cord & Seal-Hide Seep-Walk Work Shoes",
            "back_style": "sounding_coil", "p_back": p_coir, "p_back_accent": p_paktong,
            "back_label": "Three-Strand Tarred Anchor-Cable Hank & Swivel Rig",
        }),
        ("sk_saltery_sill_panner", "0.130000", "Sill-Pans Solar Brine & Mullet Salter", {
            "slug": "sill_panner", "region": "sill_pans",
            "hold": {"R": "sk_paktong_steelyard_scale"},
            "head_style": "conical_hat", "r_hat": 0.250, "p_head_main": p_brine_linen, "p_head_trim": p_pandan,
            "head_label": "Wide Conical Woven-Pandan Sill-Pans Sun-Hat",
            "torso_style": "short_tunic", "slv_end": "elbow",
            "p_torso": p_brine_linen, "p_sleeve": p_brine_linen, "p_trim": p_arch_indigo, "p_belt": p_pandan,
            "p_baldric": p_pandan,
            "torso_label": "Brine-Bleached Sea-Linen Tunic & Woven Salt-Basket Harness",
            "p_glove_cuff": p_pandan, "p_glove_hand": p_shell_lime,
            "gloves_label": "Brine-Cured Fish-Salting Wristlets",
            "p_legs": p_brine_linen, "bag": 0.018,
            "legs_label": "Brine-Bleached Rolled Knee-Trousers",
            "p_feet": p_pandan, "sandals": True,
            "feet_label": "Salt-Pan Raised Coir & Pandan Sandals",
            "back_style": "basket_creel", "p_back": p_pandan, "p_back_accent": p_arch_indigo,
            "back_label": "Solar-Crystallized Sea-Salt & Cured Mullet Pannier",
        }),
        ("sk_cradle_careening_wright", "0.120000", "Arcoforte & Deep-Ward Shallow Hull-Careening Wright", {
            "slug": "careening_wright", "region": "fleetborn_cove",
            "hold": {"R": "sk_barnacle_caulking_adze"},
            "head_style": "soft_cap", "with_brim": False, "p_head_main": p_signal_flag, "p_head_trim": p_bronze,
            "head_label": "Patchwork Sailcloth Careening-Yard Cap & Bronze Pin",
            "torso_style": "robe", "slv_end": "elbow",
            "p_torso": p_kauri_canvas, "p_sleeve": p_brine_linen, "p_trim": p_bronze, "p_belt": p_paktong,
            "p_baldric": p_coir, "with_plaque": True, "plaque_hw": 0.086, "plaque_hh": 0.092, "p_plaque": p_ray_hide,
            "torso_pbr_fn": fn_signal_patch,
            "torso_label": "Barnacle-Proof Ray-Hide Chest Apron, Oakum Sling & Paktong Tool-Belt",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_ray_hide, "p_glove_hand": p_seal_oil,
            "gloves_label": "Barnacle-Proof Stingray-Hide Hull-Scraping Bracers",
            "p_legs": p_tar_hemp, "with_tassets": True, "p_tasset": p_ray_hide,
            "legs_label": "Tarred Slipway Waders & Ray-Hide Kneeling Guards",
            "p_feet": p_bronze, "p_boot_shaft": p_seal_oil,
            "feet_label": "Bronze-Buckled Tidal-Gravel Careening Boots",
            "back_style": "sounding_coil", "p_back": p_coir, "p_back_accent": p_bronze,
            "back_label": "Spun Caulking-Oakum Coil & Kauri-Gum Pitch Pot Pack",
        }),
        ("sk_paktong_customs_weigher", "0.085000", "Rība Paktong-Tally · Four-Strand Arch Customs Weigher", {
            "slug": "customs_weigher", "region": "fleetborn_cove",
            "hold": {"R": "sk_paktong_steelyard_scale"},
            "head_style": "whalebone_miter", "p_head_main": p_creole_brocade, "p_head_trim": p_paktong_hi, "p_badge": p_nephrite,
            "head_label": "Four-Strand Arch Creole Brocade & Paktong Tally Cap",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_creole_brocade, "p_sleeve": p_brine_linen, "p_trim": p_catechu, "p_shawl": p_catechu,
            "p_baldric": p_byssus, "p_belt": p_paktong_hi,
            "torso_pbr_fn": fn_catechu_creole,
            "torso_label": "Four-Strand Arch Creole Brocade Vest & Knotted Catechu Tally-Cord Stole",
            "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_arch_indigo,
            "gloves_label": "Brushed-Paktong Steelyard Assay Cuffs",
            "legs_style": "robeskirt", "p_legs": p_arch_indigo, "p_underlegs": p_brine_linen,
            "legs_label": "Pleated Low-Ria/Arch Creole Factor Wrap-Trousers",
            "p_feet": p_seal_oil, "p_boot_shaft": p_arch_indigo,
            "feet_label": "Paktong-Buckled Harbour Work-Bench Shoes",
            "back_style": "knot_ledger", "p_back": p_catechu, "p_back_accent": p_paktong_hi,
            "back_label": "Tithe-Assay Slate & Four-Strand Knotted Token Frame",
        }),
        ("sk_half_diver_harbour_guard", "0.100000", "20-30 m Half-Diver Harbour Boom Guard", {
            "slug": "half_diver_guard", "region": "fleetborn_cove",
            "hold": {"R": "fb_paktong_toggle_harpoon"},
            "head_style": "bare_circlet", "with_nose_clip": True,
            "p_head_main": p_arch_indigo, "p_head_trim": p_paktong, "p_nose_clip": p_whalebone, "p_badge": p_paktong_hi,
            "head_label": "Half-Diver Brow-Band & Carved Whalebone Shallow-Dive Nose-Clip",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "elbow", "with_pauldrons": False,
            "p_torso": p_wave_scale, "p_sleeve": p_arch_indigo, "p_trim": p_paktong, "p_belt": p_coir,
            "torso_pbr_fn": fn_wave_scale,
            "torso_label": "Light Paktong-Ring Reinforced Leather Vest over Hueru/Rian Tunic",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_paktong, "p_glove_hand": p_seal_oil,
            "gloves_label": "Paktong-Splinted Harpoon-Cast Forearm Guards",
            "p_legs": p_arch_indigo, "with_tassets": True, "p_tasset": p_ray_hide,
            "legs_label": "Quick-Drying Coastal Indigo Breeches & Ray-Hide Tassets",
            "p_feet": p_coir, "sandals": True,
            "feet_label": "Laced Coir & Seal-Strap Jetty Guard Sandals",
            "back_style": "harpoon_quiver", "p_back": p_ray_hide, "p_back_accent": p_paktong,
            "back_label": "Shallow-Boom Toggle-Harpoon Quiver & Buoy-Line Strap",
        }),

        # --- 1 NAMED SHORE-KIN CLIENT ELDER (`0.0` STRICTLY LAST!) ---
        ("npc_shorekin_byssus_syndic", "0.0", "Jīn-Sīla Byssus-Hand · Elder of the Five Shore-Kin Client Villages (NPC)", {
            "slug": "npc_jin_sila", "region": "fleetborn_cove",
            "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
            "hold": {"R": "sk_byssus_drop_spindle"},
            "head_style": "whalebone_miter", "p_head_main": p_byssus, "p_head_trim": p_shell_lime, "p_badge": p_nephrite,
            "head_label": "Jīn-Sīla's Golden Sea-Byssus & Iridescent Nacre Five-Village Coronet",
            "torso_style": "robe", "slv_end": "wrist", "slv_ease": 0.022,
            "p_torso": p_byssus, "p_sleeve": p_creole_brocade, "p_trim": p_catechu, "p_shawl": p_byssus,
            "p_baldric": p_catechu, "p_belt": p_paktong_hi,
            "with_plaque": True, "p_plaque": p_catechu, "plaque_pbr_fn": fn_catechu_creole,
            "torso_label": "Jīn-Sīla's Shimmering Golden Sea-Byssus Master-Weaver Robe & Creole Stole",
            "p_glove_cuff": p_byssus, "p_glove_hand": p_shell_lime,
            "gloves_label": "Jīn-Sīla's Nacre-Inlaid Master Byssus-Spinner Cuffs",
            "legs_style": "robeskirt", "p_legs": p_creole_brocade, "p_underlegs": p_byssus, "legs_pbr_fn": fn_catechu_creole,
            "legs_label": "Jīn-Sīla's Four-Strand Creole & Golden Sea-Byssus Ceremonial Skirt",
            "p_feet": p_paktong_hi, "p_boot_shaft": p_byssus,
            "feet_label": "Jīn-Sīla's Paktong & Sea-Byssus Harbour-Moot Shoes",
            "back_style": "cape", "p_back": p_byssus,
            "back_label": "Jīn-Sīla's Master-Weaver Shimmering Golden Sea-Byssus Mantle",
        }),
    ]


# ===========================================================================================================
# 2. PARALLEL SHARD COMPILER, PEOPLE BUILDER & VERIFICATION
# ===========================================================================================================
SHARD_RANGES: Dict[str, Tuple[str, int, int]] = {
    "skn_m_0": ("m", 0, 5),
    "skn_m_1": ("m", 5, 9),
    "skn_f_0": ("f", 0, 5),
    "skn_f_1": ("f", 5, 9),
}


def _run_shore_kin_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    sex, idx0, idx1 = SHARD_RANGES[shard_id]
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    items_out: List[Dict[str, Any]] = []
    outfits_out: Dict[str, Dict[str, Any]] = {}

    with fleetborn_pbr_scope():
        set_body(body_id)
        specs = get_shore_kin_tier_specs()
        for tid, _sh, _lbl, spec in specs[idx0:idx1]:
            # Explicitly pass `outfit_mods=None` -> `shore_kin` half-divers NEVER equip `mod_cflit_valved_nostrils`!
            its, outf = build_6slot_tier(CULTURE_ID, PREFIX, sex, tid, spec, outfit_mods=None)
            items_out.extend(its)
            outfits_out[tid] = outf

    return shard_id, items_out, outfits_out, round(time.perf_counter() - t0, 2)


def build_shore_kin_people_entry(
    m_outfits: Dict[str, Dict[str, Any]],
    f_outfits: Dict[str, Dict[str, Any]],
) -> Dict[str, Any]:
    specs = get_shore_kin_tier_specs()
    tiers: List[List[Any]] = [[tid, float(Decimal(sh))] for tid, sh, _, _ in specs]
    labels: Dict[str, str] = {tid: lbl for tid, _, lbl, _ in specs}

    return {
        "id": "shore_kin",
        "name": "Shore-Kin (the Arch Half-Divers)",
        "note": (
            "Four-strand Arch creole coastal villagers & harbour-yard clients of the five Shore-Kin hinterland "
            "villages (Pycnandra-Clamps, Kauri-Chute, Seep-Walk, Dyke-Roast, Sill-Pans) and Fleetborn Cove / "
            "Arcoforte: mixed Fleet-Born, Hueru-Kuran, Eternian Farside, and Low-Ria 'half-divers' (2-4 min "
            "breath-hold to 20-30 m) lacking plum-indigo sclerae, nictitating inner lids, and valved nostrils "
            "(mods: [], 0% ferrous iron/steel; 9 v2 1K PBR + UV2-beveled M+F tiers; "
            "godot/tools/godot_native_garments/shore_kin_native.py)."
        ),
        "ancestry": {"african": [0.10, 0.35], "asian": [0.45, 0.75], "caucasian": [0.10, 0.35]},
        "skin": ["#d4ad8c", "#b88963", "#966948", "#754e35"],
        "hair": ["#0f0c0a", "#1a1410", "#2a2018", "#3a2b1f"],
        "eyes": ["#2a1a10", "#3b2414", "#4a3520", "#38323e"],
        "grey": 0.48,
        "beard": 0.28,
        "mods": [],
        "morph": {
            "weight": [-0.05, 0.45],
            "muscle": [0.00, 0.50],
            "cheek-bones-decr-incr": [0.00, 0.40],
        },
        "styles": {
            "male": [
                "short02",
                "short04",
                "Low_Fade",
                "ponytail01",
                "braid01",
                "hair_s5_02_compact_martial_bun",
            ],
            "female": [
                "braid01",
                "elvs_braid_bun",
                "o4saken_chinesebob01",
                "ponytail01",
                "short03",
                "hair_f1_05_braided_low_chignon",
            ],
        },
        "tiers": tiers,
        "tier_labels": labels,
        "outfits": {
            "male": copy.deepcopy(m_outfits),
            "female": copy.deepcopy(f_outfits),
        },
        "godot_native": True,
    }


def main() -> None:
    t0 = time.perf_counter()
    shards = list(SHARD_RANGES.keys())
    print(f"[shore_kin_native] Compiling 108 M+F 1K PBR Shore-Kin garments (9 tiers x 6 slots x 2) across {len(shards)} workers...")

    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=min(4, len(shards))) as pool:
        for sid, items_out, outfits_out, sec_s in pool.map(_run_shore_kin_shard, shards):
            shard_items[sid] = items_out
            shard_outfits[sid] = outfits_out
            print(f"  [shard {sid:<8}] compiled {len(items_out):>3} garments in {sec_s:>6.2f}s")

    male_items = shard_items["skn_m_0"] + shard_items["skn_m_1"]
    female_items = shard_items["skn_f_0"] + shard_items["skn_f_1"]

    m_outfits: Dict[str, Dict[str, Any]] = {}
    f_outfits: Dict[str, Dict[str, Any]] = {}
    for k in range(2):
        m_outfits.update(shard_outfits[f"skn_m_{k}"])
        f_outfits.update(shard_outfits[f"skn_f_{k}"])

    people_entry = build_shore_kin_people_entry(m_outfits, f_outfits)
    verify_garment_batch(
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        expected_tiers=9,
        prefix=PREFIX,
        allowed_props=REQUIRED_SK_PROPS,
        must_equip_props=list(REQUIRED_SK_PROPS.keys()),
        require_cflit_dive_anatomy=False,
    )

    elapsed = time.perf_counter() - t0
    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="shore_kin",
    )


if __name__ == "__main__":
    main()
