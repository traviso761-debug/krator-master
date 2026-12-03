#!/usr/bin/env python3
"""Godot-Native Hookfleet of Port Mira (`hookfleet`) 1K PBR Wardrobe Suite
(`godot/tools/godot_native_garments/hookfleet_native.py`).

Builds `8` symmetric M+F v2 1K PBR + `UV2`-beveled tiers (`48` `mpfb_male` + `48` `mpfb_female` = `96` unique
`.glb` + `.gshapes.bin` garments, prefix `hf_`) for the polyglot `Hykkousik` + `Izani` + `Hikau` 50-km Truce
thalassocracy at `Port Mira` (`865, 895`), `Karena` drydocks & `Pharos` lighthouse (`RING-SEA-SCOPE.md` Ruling #12):
  1. `hf_karena_careen_rigger`        (`0.200000`) — Hikau-styled Karena drydock scraper & sennit rigger
  2. `hf_ranjrum_pot_distiller`       (`0.180000`) — Port Mira copper-still ranjrum distiller & cooper
  3. `hf_salvage_tug_cutter`          (`0.170000`) — Ancient-hull cutting-torch welder & tug salvager
  4. `hf_pharos_semaphore_watch`      (`0.160000`, `gill_safe`) — Pharos lighthouse semaphore lookout
  5. `hf_prize_court_broker`          (`0.150000`) — Port Mira neutral 50-km Truce prize-court factor
  6. `hf_truce_line_gunner`           (`0.140000`, `gill_safe`) — 50-km Truce cupronickel & nacre boarding marine
  7. `hero_port_mira_harbourmaster`   (`0.000000`, `gill_safe`) — Grand Truce-Arbiter of Port Mira (`important_npc`)
  8. `pc_salvage_tug_skipper`         (`0.000000`) — Playable Hookfleet Salvage & Contraband Tug Captain (`playable_preset`)

Enforces:
  - Signature `maritime/mira-truce-signal` blue-verdigris-white-brass truce pennants, `maritime/lanong-patched-prize`,
    `maritime/smuggler-cove-tapa`, salvaged Ancient cupronickel/titanium hardware, and `ranjrum` cooperage.
  - `GILL_SAFE` Law (`LORE.md:760`): open-sided lateral-slit `open_torso=True` thorax/tabards and `"gill_safe": True`
    metadata on all Hykkousoi-blooded `mod_gills` tiers (`hf_pharos_semaphore_watch`, `hf_truce_line_gunner`,
    `hero_port_mira_harbourmaster`).
  - Exact `1024x1024` JPEG Albedo + `512x512` JPEG Normal + `512x512` 4:4:4 JPEG ORM + `TEXCOORD_1` bevels.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
import copy
from decimal import Decimal
import json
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

from garments import core  # noqa: E402
from garments.core import set_body  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402

from ring_sea_mariners_native import (  # noqa: E402
    build_maritime_6slot_tier,
    make_emissive_lantern_or_arc_pbr_fn,
    make_maritime_pattern_pbr_fn,
    maritime_pbr_scope,
    verify_maritime_wardrobe_batch,
)

CULTURE_ID = "hookfleet"
PREFIX = "hf"


# ===========================================================================================================
# 1. ALL 8 `hookfleet` TIER SPECIFICATIONS (`6` CROWD TIERS SUMMING TO `1.000000` + `2` `0.0` HERO/PC LAST)
# ===========================================================================================================
def get_hookfleet_tier_specs() -> List[Tuple[str, str, str, Dict[str, Any]]]:
    p_truce_navy = P(
        "hf_truce_navy", 0.04,
        bands=[B("bottom", 0.0, 0.16, "pat_marr_compass", "hf_mira_brass", "hf_truce_navy", 0.22)],
        fabric="cloth.wool.fulled",
    )
    p_truce_white = P("hf_truce_white", 0.04, fabric="cloth.linen.sea")
    p_truce_verd = P("hf_truce_verdigris", 0.04, fabric="cloth.bazin.damask")
    p_terracotta = P("hf_truce_terracotta", 0.05, fabric="cloth.weave.twill")
    p_mira_brass = P("hf_mira_brass", 0.03, fabric="metal.brass")
    p_still_copper = P("hf_still_copper", 0.03, fabric="metal.bronze")
    p_cupro = P("rsm_cupronickel", 0.03, fabric="metal.paktong.brushed")
    p_titanium = P("rsm_ancient_titanium", 0.02, fabric="metal.steel.brushed")
    p_nacre = P(
        "hf_nacre_pearl", 0.03,
        panels=[PN(0.05, 0.95, "pat_hyk_nacre_scale", "hf_nacre_aqua", "hf_mira_brass", 0.18)],
        fabric="shell.nacre",
    )
    p_verdigris_brz = P("hf_bronze_verdigris", 0.04, fabric="metal.bronze.verdigris")
    p_barnacle = P("rsm_barnacle_chalk", 0.05, fabric="armor.salvage.ark_barnacle")
    p_sennit = P("hf_hikau_sennit", 0.06, fabric="straw.plaited")
    p_tar_canvas = P("rsm_tar_pitch", 0.05, fabric="cloth.oilskin.tarred_seams")
    p_sealion = P("rsm_sealion_hide", 0.05, fabric="leather.cuir_bouilli")
    p_oil_ochre = P("rsm_oilskin_ochre", 0.04, fabric="cloth.kelp.oilskin")

    p_mira_sig = P(
        "hf_truce_verdigris", 0.04,
        panels=[PN(0.04, 0.96, "pat_mira_signal", "hf_mira_brass", "hf_truce_navy", 0.20)],
        fabric="cloth.bazin.damask",
    )
    p_lanong_patch = P(
        "rsm_rattan_tan", 0.05,
        panels=[PN(0.04, 0.96, "pat_lanong_prize", "hf_truce_white", "hf_truce_terracotta", 0.20)],
        fabric="cloth.slops.abaca_stripe",
    )
    p_cove_tapa = P(
        "rsm_cove_kelp", 0.05,
        panels=[PN(0.04, 0.96, "pat_smuggler_tapa", "hf_truce_terracotta", "rsm_tar_pitch", 0.20)],
        fabric="cloth.bark.tapa",
    )

    fn_mira = make_maritime_pattern_pbr_fn("maritime/mira-truce-signal", rep_u=3.0, rep_v=2.0, mode="mira_signal")
    fn_mira_navy = make_maritime_pattern_pbr_fn("maritime/mira-truce-signal", rep_u=2.8, rep_v=2.0, tint_hex="#16263b", tint_mix=0.22, mode="mira_signal")
    fn_lanong = make_maritime_pattern_pbr_fn("maritime/lanong-patched-prize", rep_u=2.6, rep_v=2.0, mode="lanong_prize")
    fn_tapa = make_maritime_pattern_pbr_fn("maritime/smuggler-cove-tapa", rep_u=2.8, rep_v=2.0, mode="smuggler_tapa")
    fn_arc_glow = make_emissive_lantern_or_arc_pbr_fn("#16263b", "#52e8ff", energy=2.3)
    fn_pharos_glow = make_emissive_lantern_or_arc_pbr_fn("#c89b3c", "#ffb82e", energy=2.2)

    return [
        # --- 1. hf_karena_careen_rigger (`0.200000`) ---
        ("hf_karena_careen_rigger", "0.200000", "Karena Drydock Hikau Careen-Scraper & Rigger", {
            "slug": "karena_rigger", "region": "karena_drydocks",
            "hold": {"R": "Bite_HookfleetPickledKelpBiscuit"},
            "head_style": "bandana", "p_head_main": p_lanong_patch, "p_head_trim": p_sennit, "p_badge": p_nacre,
            "head_pbr_fn": fn_lanong,
            "head_label": "Hikau Sennit & Patched-Sail Karena Careening Headband",
            "torso_style": "smock", "slv_end": "elbow",
            "p_torso": p_truce_white, "p_sleeve": p_truce_white, "p_trim": p_sennit, "p_belt": p_tar_canvas, "p_baldric": p_sennit,
            "torso_label": "Hikau Sennit Tool-Harness & Pitch-Brushed Careening Smock",
            "p_glove_cuff": p_sennit, "p_glove_hand": p_tar_canvas,
            "gloves_label": "Coir-Sennit & Pitch Hull-Scraper Wraps",
            "legs_style": "kilt_skirt", "p_legs": p_tar_canvas, "p_underlegs": p_lanong_patch, "legs_pbr_fn": fn_lanong,
            "plate_greaves": True, "p_feet": p_barnacle,
            "legs_label": "Pitch-Stained Canvas Careening Kilt & Sennit Apron",
            "feet_label": "Calcified Barnacle-Guard Shin-Wraps & Drydock Sandals",
            "back_style": "rope_coil", "p_back": p_sennit, "p_back_accent": p_cupro,
            "back_label": "Braided Hikau Careening Hawser & Copper Scraper Rig",
        }),
        # --- 2. hf_ranjrum_pot_distiller (`0.180000`) ---
        ("hf_ranjrum_pot_distiller", "0.180000", "Port Mira Copper-Still Ranjrum Pot-Distiller", {
            "slug": "ranjrum_distiller", "region": "port_mira_stills",
            "hold": {"R": "Sip_HookfleetRanjrumTotMug"},
            "head_style": "watch_beanie", "p_head_main": p_terracotta, "p_head_trim": p_truce_navy,
            "head_label": "Rolled Ranj-Dyed Still-House Watch-Cap",
            "torso_style": "smock", "slv_end": "elbow", "front_addon": "apron", "p_addon": p_sealion,
            "pod_kind": "phials", "pod_count": 3, "p_pod": p_still_copper,
            "p_torso": p_mira_sig, "p_sleeve": p_truce_white, "p_trim": p_still_copper, "p_belt": p_mira_brass,
            "torso_pbr_fn": fn_mira,
            "torso_label": "Copper-Riveted Leather Still-Apron over Mira-Truce-Signal Vest & Hydrometer Belt",
            "p_glove_cuff": p_sealion, "p_glove_hand": p_still_copper,
            "gloves_label": "Heat-Quilted Copper-Still & Cooperage Mitts",
            "p_legs": p_truce_navy, "p_feet": p_sealion, "p_boot_shaft": p_tar_canvas,
            "legs_label": "Molasses-and-Brine Proofed Still-Tender Trousers",
            "feet_label": "Copper-Buckled Cooperage Clog-Boots",
            "back_style": "twin_kegs", "p_back": p_sealion, "p_back_accent": p_still_copper,
            "back_label": "Twin Bonded Port Mira Ranjrum Proof-Rundlets",
        }),
        # --- 3. hf_salvage_tug_cutter (`0.170000`) ---
        ("hf_salvage_tug_cutter", "0.170000", "Hookfleet Ancient-Hull Salvage-Tug Cutter", {
            "slug": "salvage_cutter", "region": "mira_salvage_slips",
            "hold": {"R": "hf_salvage_cutting_torch"},
            "head_style": "brow_goggles_cap", "p_head_main": p_tar_canvas, "p_head_trim": p_mira_brass,
            "p_lens": P("hf_torch_arc", 0.02, fabric="glass.moonglass.leaded"),
            "head_label": "Dark Brass-Goggle Ancient-Hull Welder & Salvage Cap",
            "torso_style": "plate_cuirass", "cuirass_style": "laminar", "slv_end": "wrist",
            "p_torso": p_sealion, "p_sleeve": p_tar_canvas, "p_trim": p_cupro, "p_belt": p_mira_brass,
            "p_pauldron": p_titanium, "p_baldric": p_mira_sig, "baldric_pbr_fn": fn_mira,
            "torso_label": "Heat-Shielded Leather & Salvaged Ancient-Plate Cutter Vest",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_titanium, "p_glove_hand": p_sealion,
            "gloves_label": "Heavy Slag-Shielded Ancient-Alloy & Pigskin Cutter Gauntlets",
            "p_legs": p_tar_canvas, "with_tassets": True, "p_tasset": p_titanium,
            "plate_greaves": True, "poleyn": True, "p_feet": p_titanium,
            "legs_label": "Spark-Proofed Oilskin Breeches & Salvage-Plate Tassets",
            "feet_label": "Steel-Toed Breaker-Slip Salvage Boots",
            "back_style": "beacon_gaff", "p_back": p_still_copper, "p_back_accent": p_cupro,
            "back_glow_pbr_fn": fn_arc_glow,
            "back_label": "Pressurized Oxy-Naphtha Cutting-Torch Cylinder & Hose Rig",
        }),
        # --- 4. hf_pharos_semaphore_watch (`0.160000`, `gill_safe: True`) ---
        ("hf_pharos_semaphore_watch", "0.160000", "Pharos Lighthouse Gill-Safe Semaphore Lookout", {
            "slug": "pharos_watch", "region": "pharos_headland",
            "gill_safe": True, "mods": ["mod_gills"],
            "skin": ["#b89272", "#8e887e", "#76868e"],
            "hold": {"R": "rsm_brass_mariner_octant"},
            "head_style": "souwester", "p_head_main": p_oil_ochre, "p_head_trim": p_mira_brass, "p_badge": p_mira_brass,
            "head_label": "Brass-Visored Pharos Storm Hood & Glare-Shield",
            "torso_style": "gill_safe_thorax", "with_barnacle_pauldrons": False,
            "p_torso": p_mira_sig, "p_sleeve": p_truce_white, "p_trim": p_mira_brass, "p_belt": p_truce_navy,
            "p_baldric": p_sealion, "torso_pbr_fn": fn_mira,
            "torso_label": "Lateral-Vented Gill-Safe Mira-Truce-Signal Semaphore Tabard",
            "p_glove_cuff": p_mira_sig, "p_glove_hand": p_sealion,
            "gloves_label": "Signal-Halyard Kidskin & Brass Cuff Bracers",
            "legs_style": "kilt_skirt", "p_legs": p_mira_sig, "p_underlegs": p_truce_white, "legs_pbr_fn": fn_mira,
            "sandals": True, "p_feet": p_sealion,
            "legs_label": "Checker-Bordered Truce-Linen Watch Kilt",
            "feet_label": "Braided Sea-Leather Pharos Stair Sandals",
            "back_style": "chart_tube", "p_back": p_mira_brass, "p_back_accent": p_truce_navy,
            "back_label": "Slung Brass Pharos Spyglass & Truce-Flag Pennant Case",
        }),
        # --- 5. hf_prize_court_broker (`0.150000`) ---
        ("hf_prize_court_broker", "0.150000", "Port Mira Neutral 50-km Truce Prize-Court Factor", {
            "slug": "prize_broker", "region": "port_mira_court",
            "hold": {"L": "hf_port_mira_truce_charter_seal"},
            "head_style": "cocked_bicorne", "p_head_main": p_truce_navy, "p_head_trim": p_mira_brass, "p_badge": p_nacre,
            "head_pbr_fn": fn_mira_navy,
            "head_label": "Izani-Cut Truce-Court Factor Bicorne & Nacre Seal-Pin",
            "torso_style": "frock_coat", "slv_end": "wrist", "shawl_w": 0.114, "p_shawl": p_mira_brass,
            "front_addon": "plaque", "p_addon": p_mira_sig, "addon_pbr_fn": fn_mira,
            "p_torso": p_mira_sig, "p_sleeve": p_truce_white, "p_trim": p_mira_brass, "p_belt": p_mira_brass,
            "p_baldric": p_truce_navy, "torso_pbr_fn": fn_mira_navy,
            "torso_label": "Crisp Izani-Cut Mira-Truce-Signal Brocade Coat & Brass Charter-Chain Collar",
            "p_glove_cuff": p_truce_verd, "p_glove_hand": p_truce_white,
            "gloves_label": "Bleached Sea-Linen & Brass Signet Factor Gloves",
            "p_legs": p_truce_white, "with_tassets": True, "p_tasset": p_mira_sig, "tasset_pbr_fn": fn_mira,
            "p_feet": p_sealion, "p_boot_shaft": p_truce_navy,
            "legs_label": "Bleached Truce-Linen Factor Breeches & Signal-Brocade Skirts",
            "feet_label": "Polished Brass-Buckled Prize-Court Sea-Boots",
            "back_style": "strongbox", "p_back": p_cupro, "p_back_accent": p_mira_brass,
            "back_label": "Cupronickel-Bound Prize-Adjudication Ledger & Charter Coffer",
        }),
        # --- 6. hf_truce_line_gunner (`0.140000`, `gill_safe: True`) ---
        ("hf_truce_line_gunner", "0.140000", "Hookfleet 50-km Truce-Line Gill-Safe Patrol Marine", {
            "slug": "truce_gunner", "region": "mira_truce_patrol",
            "gill_safe": True, "mods": ["mod_gills"],
            "skin": ["#8e969c", "#788690", "#a68a72"],
            "hold": {"R": "msh_hykkousoi_boarding_drepane", "L": "msh_hykkousoi_thureos_shield"},
            "head_style": "kettle_morion", "p_head_main": p_mira_brass, "p_head_trim": p_cupro, "p_badge": p_nacre,
            "head_label": "Burnished Brass & Cupronickel Port Mira Morion Sea-Helm",
            "torso_style": "gill_safe_thorax", "with_barnacle_pauldrons": True, "p_pauldron": p_nacre,
            "p_torso": p_cupro, "p_sleeve": p_truce_white, "p_trim": p_nacre, "p_belt": p_mira_brass,
            "p_baldric": p_mira_sig, "baldric_pbr_fn": fn_mira,
            "torso_label": "Lateral-Slit Gill-Safe Cupronickel & Grown-Nacre Truce Boarding Cuirass",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_cupro, "p_glove_hand": p_nacre,
            "gloves_label": "Cupronickel & Nacre-Inlaid Boarding Vambraces",
            "legs_style": "kilt_skirt", "p_legs": p_mira_sig, "p_underlegs": p_truce_navy, "legs_pbr_fn": fn_mira,
            "with_tassets": True, "p_tasset": p_cupro, "plate_greaves": True, "p_feet": p_mira_brass,
            "legs_label": "Mira-Truce-Signal Marine Pteruges & Cupronickel Tassets",
            "feet_label": "Sculpted Brass & Cupronickel Patrol-Galley Greaves",
            "back_style": "grapnel_axes", "p_back": p_truce_navy, "p_back_accent": p_cupro,
            "back_label": "50-km Truce-Buoy Grapnel & Boarding-Pike Quiver",
        }),
        # --- 7. hero_port_mira_harbourmaster (`0.000000`, `gill_safe: True`, `important_npc`) ---
        ("hero_port_mira_harbourmaster", "0.000000", "Grand Truce-Arbiter & Harbourmaster of Port Mira", {
            "slug": "mira_harbourmaster", "type": "important_npc", "region": "port_mira_citadel",
            "gill_safe": True, "mods": ["mod_gills"],
            "skin": ["#84929a", "#9aa4a8", "#b4947a"],
            "hold": {"R": "msh_hykkousoi_xiphos", "L": "hf_port_mira_truce_charter_seal"},
            "head_style": "pharos_lantern_helm", "p_head_main": p_mira_brass, "p_head_trim": p_nacre,
            "p_badge": p_cupro, "p_lens": P("rsm_beacon_glow", 0.02, fabric="glass.moonglass.leaded"),
            "lens_pbr_fn": fn_pharos_glow,
            "head_label": "Crowned Brass-and-Nacre Pharos-Lantern Helm of the Harbourmaster",
            "torso_style": "gill_safe_thorax", "with_barnacle_pauldrons": True, "p_pauldron": p_mira_brass,
            "p_torso": p_nacre, "p_sleeve": p_truce_white, "p_trim": p_mira_brass, "p_belt": p_cupro,
            "p_baldric": p_mira_sig, "baldric_pbr_fn": fn_mira,
            "torso_label": "Gill-Safe Brass-and-Nacre 50-km Compass Thorax & Tri-Script Truce Sash",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_mira_brass, "p_glove_hand": p_nacre,
            "gloves_label": "Grown-Nacre & Burnished-Brass Truce-Arbiter Gauntlets",
            "legs_style": "kilt_skirt", "p_legs": p_mira_sig, "p_underlegs": p_truce_white, "legs_pbr_fn": fn_mira,
            "with_tassets": True, "p_tasset": p_nacre, "plate_greaves": True, "p_feet": p_mira_brass,
            "legs_label": "Ceremonial Mira-Truce-Signal Vesture & Nacre-Inlaid Tassets",
            "feet_label": "Burnished Brass & Pearl-Mosaic Harbourmaster Greaves",
            "back_style": "cape", "p_back": p_mira_sig, "back_pbr_fn": fn_mira, "cape_hem": core.KNEE + 0.02,
            "back_label": "Ceremonial 50-km Compass-Rose & Mira-Truce-Signal Mantle",
        }),
        # --- 8. pc_salvage_tug_skipper (`0.000000`, `playable_preset`) ---
        ("pc_salvage_tug_skipper", "0.000000", "Playable Hookfleet Salvage & Contraband Tug Skipper", {
            "slug": "tug_skipper", "type": "playable_preset", "region": "port_mira_tugs",
            "hold": {"R": "hf_salvage_cutting_torch"},
            "head_style": "peaked_visor_cap", "p_head_main": p_truce_navy, "p_head_trim": p_mira_brass, "p_badge": p_mira_brass,
            "head_label": "Salt-Weathered Hookfleet Tug-Captain Peaked Cap",
            "torso_style": "frock_coat", "slv_end": "wrist", "with_pauldrons": True, "p_pauldron": p_cupro,
            "pod_kind": "pistols", "pod_count": 2, "p_pod": p_mira_brass,
            "p_torso": p_sealion, "p_sleeve": p_cove_tapa, "p_trim": p_mira_sig, "p_belt": p_mira_brass,
            "p_baldric": p_mira_sig, "shawl_pbr_fn": fn_mira, "baldric_pbr_fn": fn_mira,
            "torso_label": "Weathered Sea-Leather Bridge Coat w/ Mira-Truce-Signal Sash & Sextant-Grapple Harness",
            "p_glove_cuff": p_mira_sig, "p_glove_hand": p_sealion,
            "gloves_label": "Mira-Signal Armband & Oiled Sea-Leather Bridge Gloves",
            "p_legs": p_cove_tapa, "legs_pbr_fn": fn_tapa, "with_tassets": True, "p_tasset": p_sealion,
            "p_feet": p_sealion, "p_boot_shaft": p_truce_navy,
            "legs_label": "Smuggler-Tapa & Oiled-Canvas Tug-Skipper Deck Breeches",
            "feet_label": "Brass-Buckled Salvage-Bridge Sea-Boots",
            "back_style": "rope_coil", "p_back": p_sennit, "p_back_accent": p_mira_brass,
            "back_label": "Coiled Tow-Hawser, Brass Sextant Case & Salvage Grapple Rig",
        }),
    ]


# ===========================================================================================================
# 2. PARALLEL SHARD COMPILER, STANDALONE `hookfleet` PEOPLE ENTRY & STAGE MERGER
# ===========================================================================================================
HF_SHARD_RANGES: Dict[str, Tuple[str, int, int]] = {
    "hf_m_0": ("m", 0, 4),
    "hf_m_1": ("m", 4, 8),
    "hf_f_0": ("f", 0, 4),
    "hf_f_1": ("f", 4, 8),
}


def _run_hf_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    sex, idx0, idx1 = HF_SHARD_RANGES[shard_id]
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    items_out: List[Dict[str, Any]] = []
    outfits_out: Dict[str, Dict[str, Any]] = {}

    with maritime_pbr_scope():
        set_body(body_id)
        specs = get_hookfleet_tier_specs()
        for tid, _sh, _lbl, spec in specs[idx0:idx1]:
            its, outf = build_maritime_6slot_tier(CULTURE_ID, PREFIX, sex, tid, spec)
            items_out.extend(its)
            outfits_out[tid] = outf

    return shard_id, items_out, outfits_out, round(time.perf_counter() - t0, 2)


def build_hookfleet_people_entry(
    m_outfits: Dict[str, Dict[str, Any]],
    f_outfits: Dict[str, Dict[str, Any]],
) -> Dict[str, Any]:
    specs = get_hookfleet_tier_specs()
    tiers: List[List[Any]] = [[tid, float(Decimal(sh))] for tid, sh, _, _ in specs]
    labels: Dict[str, str] = {tid: lbl for tid, _, lbl, _ in specs}

    return {
        "id": "hookfleet",
        "name": "Hookfleet of Port Mira",
        "godot_native": True,
        "note": (
            "Polyglot Hykkousik + Izani + Hikau 50-km Truce thalassocracy at Port Mira (865, 895, ~6,000 pop), Karena "
            "careening drydocks & Pharos lighthouse (RING-SEA-SCOPE.md Ruling #12): neutral prize-court brokers, "
            "copper-still ranjrum distillers, Ancient-hull cutting-torch salvagers, Hikau careen-riggers, and gill-safe "
            "Hykkousoi-blooded truce marines & Grand Harbourmaster (8 v2 1K PBR + UV2-beveled M+F tiers = 96 `hf_*` pieces)."
        ),
        "phenotype_pool": [
            ["hykkousoi", 0.36],
            ["izani", 0.34],
            ["islanders", 0.30],
        ],
        "ancestry": {
            "african": [0.12, 0.42],
            "asian": [0.25, 0.58],
            "caucasian": [0.22, 0.56],
        },
        "skin": [
            "#d6ad88",
            "#b88a62",
            "#966c48",
            "#828e96",
            "#6e7c86",
        ],
        "hair": [
            "#161210",
            "#281e16",
            "#463222",
            "#684a2e",
        ],
        "eyes": [
            "#3b2414",
            "#5a3a22",
            "#3d5e5e",
            "#4a6a7c",
        ],
        "grey": 0.48,
        "beard": 0.48,
        "morph": {
            "muscle": [0.10, 0.62],
            "weight": [-0.22, 0.32],
        },
        "styles": {
            "male": [
                "short02",
                "cortu_short_messy_hair",
                "long01",
                "ponytail01",
                "braid01",
            ],
            "female": [
                "braid01",
                "ponytail01",
                "punkduck_alpha7_curly",
                "rehmanpolanski_hair_bun_brown",
                "long01",
            ],
        },
        "tiers": tiers,
        "tier_labels": labels,
        "outfits": {
            "male": copy.deepcopy(m_outfits),
            "female": copy.deepcopy(f_outfits),
        },
    }


def compile_all_hookfleet() -> Tuple[Dict[str, Any], List[Dict[str, Any]], List[Dict[str, Any]], float]:
    t0 = time.perf_counter()
    shards = list(HF_SHARD_RANGES.keys())
    print(f"[hookfleet_native] Compiling 96 M+F 1K PBR garments (8 tiers x 6 slots x 2) across {len(shards)} workers...")

    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=min(4, len(shards))) as pool:
        for sid, items_out, outfits_out, sec_s in pool.map(_run_hf_shard, shards):
            shard_items[sid] = items_out
            shard_outfits[sid] = outfits_out
            print(f"  [shard {sid:<8}] compiled {len(items_out):>3} garments in {sec_s:>6.2f}s")

    male_items = shard_items["hf_m_0"] + shard_items["hf_m_1"]
    female_items = shard_items["hf_f_0"] + shard_items["hf_f_1"]

    m_outfits: Dict[str, Dict[str, Any]] = {}
    f_outfits: Dict[str, Dict[str, Any]] = {}
    for k in range(2):
        m_outfits.update(shard_outfits[f"hf_m_{k}"])
        f_outfits.update(shard_outfits[f"hf_f_{k}"])

    people_entry = build_hookfleet_people_entry(m_outfits, f_outfits)
    verify_maritime_wardrobe_batch(
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        expected_tiers=8,
        prefix=PREFIX,
        required_gill_safe_tiers=(
            "hf_pharos_semaphore_watch",
            "hf_truce_line_gunner",
            "hero_port_mira_harbourmaster",
        ),
    )
    elapsed = round(time.perf_counter() - t0, 2)
    return people_entry, male_items, female_items, elapsed


def main() -> None:
    people_entry, male_items, female_items, elapsed = compile_all_hookfleet()
    clean_m = [{k: v for k, v in it.items() if k != "_body"} for it in male_items]
    clean_f = [{k: v for k, v in it.items() if k != "_body"} for it in female_items]
    stage_path = HERE / "_stage_r3_peoples.json"
    existing: Dict[str, Any] = {}
    if stage_path.exists():
        try:
            existing = json.loads(stage_path.read_text(encoding="utf-8"))
        except Exception:
            existing = {}

    peoples_map = {str(p["id"]): p for p in existing.get("peoples", []) if isinstance(p, dict) and p.get("id")}
    peoples_map["hookfleet"] = people_entry

    m_map = {str(it["id"]): it for it in existing.get("male_items", []) if isinstance(it, dict) and it.get("id")}
    for it in clean_m:
        m_map[str(it["id"])] = it
    f_map = {str(it["id"]): it for it in existing.get("female_items", []) if isinstance(it, dict) and it.get("id")}
    for it in clean_f:
        f_map[str(it["id"])] = it

    ordered_ids = [pid for pid in ("ring_sea_mariners", "hookfleet") if pid in peoples_map] + [
        pid for pid in peoples_map if pid not in ("ring_sea_mariners", "hookfleet")
    ]
    payload: Dict[str, Any] = {
        "peoples": [peoples_map[pid] for pid in ordered_ids],
    }
    for pid in ordered_ids:
        payload[pid] = peoples_map[pid]
    payload["male_items"] = list(m_map.values())
    payload["female_items"] = list(f_map.values())
    stage_path.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")
    print(f"[STAGE R3 OK] Updated {stage_path} with hookfleet ({len(clean_m)}M + {len(clean_f)}F items) in {elapsed:.2f}s.")


if __name__ == "__main__":
    main()
