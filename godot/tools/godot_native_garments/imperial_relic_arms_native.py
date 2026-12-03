"""Godot-Native Specialist Arms-Matched Suites (`imperial_relic_arms_native.py`).

Compiles 4 focused specialist M+F wardrobes (`48M + 48F = 96` v2 1K PBR + `UV2` beveled garments)
and writes 4 separate non-destructive manifests:
  1. `yuni`       -> `out/yuni_manifest.json` (`14 -> 18` tiers, `48` pieces, prefix `yun_`):
       Equips ALL 4 `relic_*` trigger sci-fi firearms (`relic_futuristic_gun`, `relic_sniper_rifle`,
       `relic_missile_launcher`, `relic_scifi_turret_gun`) in Yuni desert-ochre & ceramic exo-armor.
  2. `jimjam`     -> `out/jimjam_arms_fits_manifest.json` (`28 -> 30` tiers, `24` pieces, prefix `jjn_`):
       Equips BOTH `R`-hand Concordance arms (`msh_jimjam_horological_wheellock`, `msh_jimjam_talwar_sabre`),
       keeps `0.0` `grand_dream_sibyl` & `raja_concordance` strictly LAST, and normalizes shares to `1.000000`.
  3. `historians` -> `out/historians_arms_fits_manifest.json` (`26 -> 27` tiers, `12` pieces, prefix `hsn_`,
       NEVER overwrites `out/historians_manifest.json`!):
       Equips `msh_hist_ink_hook_sword` (+ `msh_hist_mandala_buckler`).
  4. `eternian`   -> `out/eternian_manifest.json` (`25 -> 26` tiers, `12` pieces, prefix `etn_`, ZERO red / ZERO sun):
       Equips `msh_eternian_rounded_top_tate` (+ `msh_eternian_katana`).
"""
from __future__ import annotations

import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments.core import set_body  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


SHARED_HEX = {
    # --- Yuni (`yun_`) ---
    "yun_ochre_oil":    "#a87c42",
    "yun_butte_sand":   "#c7a774",
    "yun_eucalyptus":   "#526650",
    "yun_ceramic_grey": "#676765",
    "yun_gunmetal":     "#333338",
    "yun_ord_slate":    "#3e607b",
    "yun_ord_silver":   "#84857f",
    "yun_amber_lens":   "#d19228",
    # --- Jimjam (`jjn_`) ---
    "jjn_skarn_brass":  "#9d8a44",
    "jjn_gold_zari":    "#c99d3b",
    "jjn_frost_teal":   "#1b6e78",
    "jjn_clinker_blk":  "#242022",
    "jjn_walnut_stock": "#4c2515",
    "jjn_ruby_silk":    "#7a1b26",
    "jjn_crown_saff":   "#c87a1e",
    "jjn_steel_koft":   "#8a857e",
    "jjn_alabaster":    "#e8e1d1",
    # --- Historians (`hsn_`) ---
    "hsn_blued_steel":  "#21304f",
    "hsn_bright_edge":  "#c9d2e0",
    "hsn_order_blue":   "#2e4d8a",
    "hsn_monk_maroon":  "#5c1c22",
    "hsn_saffron":      "#b85a14",
    "hsn_proc_bronze":  "#8a6852",
    "hsn_god_teal":     "#3ca894",
    # --- Eternian (`etn_` — STRICTLY ZERO RED, ZERO SUN-RAYS!) ---
    "etn_tone_urushi":  "#1b1710",
    "etn_tate_bronze":  "#887249",
    "etn_tate_pale":    "#cbb58b",
    "etn_celadon":      "#7c9c88",
    "etn_state_green":  "#3b7a52",
    "etn_shutter_blue": "#5c7684",
    "etn_gunmetal_dk":  "#343840",
}

SHARED_PATTERNS = {
    # Yuni
    "yun_opal_bazin":   "yuni/eucalyptus-opal-bazin",
    "yun_paintcol":     "yuni/paintcol",
    "yun_trencadis":    "yuni/trencadis-academic-mosaic",
    "yun_relief":       "yuni/relief",
    # Jimjam
    "jjn_wheels":       "jimjam/three-wheels-zari",
    "jjn_kavacha":      "jimjam/kavacha-clinker-scale",
    "jjn_palm_stole":   "jimjam/jamtokku-palm-stole",
    "jjn_tracery":      "jimjam/shaft-tracery",
    # Historians
    "hsn_mandala":      "historians/longsong-mandala-brocade",
    "hsn_proc_brz":     "historians/procrastinator-bronze-etched",
    "hsn_kesa":         "historians/saffron-kesa-patchwork",
    "hsn_labyrinth":    "historians/labyrinth-panel",
    # Eternian (zero red, zero sun!)
    "etn_maze":         "eternian/circuit-maze",
    "etn_screen":       "eternian/screen-pierced",
    "etn_fish_scale":   "eternian/fish-scale-court",
    "etn_ancestors":    "eternian/closed-eye-ancestor-damask",
}


def _c(culture_id: str, gid: str, label: str, slot: str, parts: List[Any], covers_hair: bool = True, covers_face: bool = False, legged: bool = False) -> Dict[str, Any]:
    return gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=culture_id,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=False,
    )


# ===========================================================================================================
# 1. YUNI (`out/yuni_manifest.json` — 4 Relic Heavy Ordnance Tiers = 48 pieces)
# ===========================================================================================================

def _build_yuni_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "yuni"
    items: List[Dict[str, Any]] = []
    p_ochre = P("yun_ochre_oil", 0.07, bands=[B("bottom", 0.0, 0.24, "yun_relief", "yun_butte_sand", "yun_ochre_oil", 0.14)], panels=[PN(0.08, 0.92, "yun_opal_bazin", "yun_butte_sand", "yun_ochre_oil", 0.22)], fabric="cloth.canvas.oiled")
    p_camo = P("yun_eucalyptus", 0.08, bands=[B("bottom", 0.0, 0.24, "yun_paintcol", "yun_butte_sand", "yun_eucalyptus", 0.14)], panels=[PN(0.08, 0.92, "yun_paintcol", "yun_ochre_oil", "yun_eucalyptus", 0.22)], fabric="cloth.canvas.duck.army")
    p_ceram = P("yun_ceramic_grey", 0.05, bands=[B("bottom", 0.0, 0.24, "yun_relief", "yun_amber_lens", "yun_ceramic_grey", 0.14)], panels=[PN(0.10, 0.90, "yun_relief", "yun_ord_silver", "yun_ceramic_grey", 0.18)], fabric="armor.ancient.hex_weave")
    p_ord_bl = P("yun_ord_slate", 0.05, bands=[B("bottom", 0.0, 0.24, "yun_trencadis", "yun_ord_silver", "yun_ord_slate", 0.14)], panels=[PN(0.08, 0.92, "yun_trencadis", "yun_butte_sand", "yun_ord_slate", 0.20)], fabric="armor.ancient.hex_weave")
    p_gunm = P("yun_gunmetal", 0.05, bands=[B("bottom", 0.0, 0.24, "yun_relief", "yun_amber_lens", "yun_gunmetal", 0.14)], fabric="metal.steel.brushed")
    p_lens = P("yun_amber_lens", 0.04, fabric="glass.moonglass.leaded")

    # 1. `yun_relic_pulse_trooper` (`relic_futuristic_gun`)
    items.append(_c(cid, f"yun_{s}_pulse_helm", "Yuni Ballistic Optic-Goggle Pulse Trooper Helm", "head",
                    pf.forged_galea(f"yun_{s}_pulse_helm", p_ceram, p_gunm, brim_w=0.042, cheek_guards=True, neck_guard=True, goggles_lens_paint=p_lens)))
    cui1, fn1 = pf.forged_cuirass(f"yun_{s}_pulse_rig", p_ceram, trim_paint=p_gunm, style="ancient_hex")
    slv1 = lib.tapered_sleeves(f"yun_{s}_pulse_rig", p_ochre, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui1, slv1)
    sash1 = lib.proud_sash_baldric(f"yun_{s}_pulse_bandolier", p_ochre, [cui1])
    blt1 = lib.proud_waist_belt(f"yun_{s}_pulse_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_gunm, [cui1, sash1])
    t1 = _c(cid, f"yun_{s}_pulse_rig", "Desert-Ochre Oilskin & Ceramic Pulse-Rifle Chest-Rig", "torso", [cui1] + slv1 + fn1(cui1) + [sash1, blt1])
    items.append(t1)
    items.append(_c(cid, f"yun_{s}_pulse_gloves", "Insulated Ceramic-Knuckle Pulse Gunner Gloves", "gloves",
                    pf.forged_plate_gauntlets(f"yun_{s}_pulse_gloves", p_ceram, p_gunm)))
    tr_l1, bt_f1 = lib.tucked_trousers_and_boots(f"yun_{s}_pulse_breeches", f"yun_{s}_pulse_boots", p_ochre, p_gunm, p_ceram, paint_cuff=p_ochre)
    items.append(_c(cid, f"yun_{s}_pulse_breeches", "Outback Reinforced Oilskin Tactical Breeches", "legs", tr_l1, legged=True))
    items.append(_c(cid, f"yun_{s}_pulse_boots", "Dust-Gaiter Ceramic Exo-Trooper Boots", "feet", bt_f1))
    items.append(_c(cid, f"yun_{s}_pulse_pack", "Dorsal Relic Pulse-Capacitor Cell Pack", "back",
                    lib.build_quiver_or_case_back(f"yun_{s}_pulse_pack", t1, p_ochre, p_ceram, p_gunm, fletch_paint=None, n_projectiles=0)))

    # 2. `yun_relic_sniper_overwatch` (`relic_sniper_rifle`)
    items.append(_c(cid, f"yun_{s}_sniper_hat", "Wide-Brim Optical Rangefinder Overwatch Casque", "head",
                    pf.forged_galea(f"yun_{s}_sniper_hat", p_gunm, p_ochre, brim_w=0.058, cocked=True, cheek_guards=False, neck_guard=True, goggles_lens_paint=p_lens)))
    tr2 = torso_tube(f"yun_{s}_sniper_duster_trunk", core.TOP - 0.004, core.WAIST - 0.058, 0.024, p_camo, n=48, rows=16)
    col2 = stand_collar(f"yun_{s}_sniper_duster", p_ochre, high=0.018)
    slv2 = lib.tapered_sleeves(f"yun_{s}_sniper_duster", p_camo, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr2, slv2)
    shw2 = lib.proud_collar_shawl(f"yun_{s}_sniper_mantle", 0.118, p_ochre, [tr2])
    blt2 = lib.proud_waist_belt(f"yun_{s}_sniper_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_ceram, [tr2])
    t2 = _c(cid, f"yun_{s}_sniper_duster", "Eucalyptus-Camo & Butte-Ochre Sniper Overwatch Duster", "torso", [tr2, col2] + slv2 + [shw2, blt2])
    items.append(t2)
    items.append(_c(cid, f"yun_{s}_sniper_vambraces", "Recoil-Damped Marksman Stabilizer Bracers", "gloves",
                    pf.forged_vambraces(f"yun_{s}_sniper_vambraces", p_gunm, trim_paint=p_ceram)))
    tr_l2, bt_f2 = lib.tucked_trousers_and_boots(f"yun_{s}_sniper_trousers", f"yun_{s}_sniper_boots", p_camo, p_gunm, p_ochre, paint_cuff=p_ceram)
    items.append(_c(cid, f"yun_{s}_sniper_trousers", "Padded-Knee Butte Overwatch Cargo Trousers", "legs", tr_l2, legged=True))
    items.append(_c(cid, f"yun_{s}_sniper_boots", "Cleated Butte-Crag Overwatch Anchor Boots", "feet", bt_f2))
    items.append(_c(cid, f"yun_{s}_sniper_cloak", "Eucalyptus Scrub-Camo Overwatch Cloak", "back",
                    lib.dorsal_cloth_cape(f"yun_{s}_sniper_cloak", t2, p_camo)))

    # 3. `yun_relic_missile_ordnance` (`relic_missile_launcher`)
    items.append(_c(cid, f"yun_{s}_missile_helm", "Blast-Visored Relic Ordnance Bombardier Helm", "head",
                    pf.forged_galea(f"yun_{s}_missile_helm", p_ord_bl, p_ceram, visor_style="siege_slit", visor_paint=p_gunm, cheek_guards=False, neck_guard=True), covers_face=True))
    cui3, fn3 = pf.forged_cuirass(f"yun_{s}_missile_exo", p_ord_bl, trim_paint=p_ceram, style="uruk_slab", plackart=True)
    slv3 = lib.tapered_sleeves(f"yun_{s}_missile_exo", p_ochre, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui3, slv3)
    pau3 = pf.forged_pauldrons(f"yun_{s}_missile_pauldrons", p_ord_bl, trim_paint=p_ceram, lames=3)
    gor3 = pf.forged_gorget(f"yun_{s}_missile_gorget", p_ceram, p_ord_bl, [cui3])
    blt3 = lib.proud_waist_belt(f"yun_{s}_missile_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_gunm, [cui3])
    t3 = _c(cid, f"yun_{s}_missile_exo", "Blast-Baffled Slate-Ceramic Guided-Ordnance Cuirass", "torso", [cui3] + slv3 + fn3(cui3) + pau3 + [gor3, blt3])
    items.append(t3)
    items.append(_c(cid, f"yun_{s}_missile_gauntlets", "Backblast-Shielded Ceramic Ordnance Gauntlets", "gloves",
                    pf.forged_plate_gauntlets(f"yun_{s}_missile_gauntlets", p_ord_bl, p_ceram)))
    legs3 = pf.forged_pteruges_skirt(f"yun_{s}_missile_cuisses", p_ochre, p_camo, metal_trim_paint=p_ceram, with_tassets=True, tasset_paint=p_ord_bl)
    items.append(_c(cid, f"yun_{s}_missile_cuisses", "Blast-Apron & Slate-Ceramic Tasset Cuisses", "legs", legs3, legged=False))
    items.append(_c(cid, f"yun_{s}_missile_boots", "Heavy Recoil-Spade Ordnance Greave-Boots", "feet",
                    pf.forged_greaves_and_sabatons(f"yun_{s}_missile_boots", p_ord_bl, trim_paint=p_ceram, boot_leather_paint=p_ochre)))
    items.append(_c(cid, f"yun_{s}_missile_rack", "Spare Guided-Ordnance Munition Canister Pack", "back",
                    lib.build_quiver_or_case_back(f"yun_{s}_missile_rack", t3, p_ochre, p_ord_bl, p_ceram, fletch_paint=p_lens, n_projectiles=2)))

    # 4. `yun_relic_turret_gunner` (`relic_scifi_turret_gun`)
    items.append(_c(cid, f"yun_{s}_turret_helm", "Servo-Linked Twin-Autocannon Heavy Gunner Helm", "head",
                    pf.forged_galea(f"yun_{s}_turret_helm", p_gunm, p_ceram, visor_style="knight_bellows", visor_paint=p_ceram, cheek_guards=False, neck_guard=True), covers_face=True))
    cui4, fn4 = pf.forged_cuirass(f"yun_{s}_turret_chassis", p_gunm, trim_paint=p_ceram, style="ancient_hex", plackart=True)
    slv4 = lib.tapered_sleeves(f"yun_{s}_turret_chassis", p_ochre, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui4, slv4)
    pau4 = pf.forged_pauldrons(f"yun_{s}_turret_pauldrons", p_gunm, trim_paint=p_lens, lames=4)
    blt4 = lib.proud_waist_belt(f"yun_{s}_turret_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_ceram, [cui4])
    t4 = _c(cid, f"yun_{s}_turret_chassis", "Heavy Gunmetal Exo-Harness Autocannon Cuirass", "torso", [cui4] + slv4 + fn4(cui4) + pau4 + [blt4])
    items.append(t4)
    items.append(_c(cid, f"yun_{s}_turret_gauntlets", "Hydraulic-Splint Autocannon Exo-Gauntlets", "gloves",
                    pf.forged_plate_gauntlets(f"yun_{s}_turret_gauntlets", p_gunm, p_ceram)))
    legs4 = pf.forged_pteruges_skirt(f"yun_{s}_turret_tassets", p_gunm, p_ochre, metal_trim_paint=p_ceram, with_tassets=True, tasset_paint=p_gunm)
    items.append(_c(cid, f"yun_{s}_turret_tassets", "Servo-Braced Gunmetal Heavy Gunner Tassets", "legs", legs4, legged=False))
    items.append(_c(cid, f"yun_{s}_turret_sabatons", "Planted Siege-Frame Gunmetal Sabatons", "feet",
                    pf.forged_greaves_and_sabatons(f"yun_{s}_turret_sabatons", p_gunm, trim_paint=p_ceram, boot_leather_paint=p_ochre)))
    items.append(_c(cid, f"yun_{s}_turret_ammopack", "Autocannon Rotary Drum & Heat-Sink Dorsal Pack", "back",
                    lib.build_quiver_or_case_back(f"yun_{s}_turret_ammopack", t4, p_ceram, p_gunm, p_lens, fletch_paint=None, n_projectiles=0)))

    return items


# ===========================================================================================================
# 2. JIMJAM (`out/jimjam_arms_fits_manifest.json` — 2 Concordance Tiers = 24 pieces)
# ===========================================================================================================

def _build_jimjam_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "jimjam"
    items: List[Dict[str, Any]] = []
    p_brass = P("jjn_skarn_brass", 0.05, bands=[B("bottom", 0.0, 0.26, "jjn_tracery", "jjn_clinker_blk", "jjn_skarn_brass", 0.14)], fabric="metal.brass")
    p_teal_scale = P("jjn_frost_teal", 0.06, bands=[B("bottom", 0.0, 0.24, "jjn_wheels", "jjn_gold_zari", "jjn_frost_teal", 0.14)], panels=[PN(0.08, 0.92, "jjn_kavacha", "jjn_skarn_brass", "jjn_frost_teal", 0.20)], fabric="armor.scale.squamata")
    p_wheels_broc = P("jjn_ruby_silk", 0.07, bands=[B("bottom", 0.0, 0.24, "jjn_palm_stole", "jjn_gold_zari", "jjn_ruby_silk", 0.14)], panels=[PN(0.08, 0.92, "jjn_wheels", "jjn_gold_zari", "jjn_ruby_silk", 0.22)], fabric="cloth.silk.golden_cable")
    p_walnut = P("jjn_walnut_stock", 0.08, bands=[B("bottom", 0.0, 0.24, "jjn_tracery", "jjn_skarn_brass", "jjn_walnut_stock", 0.14)], fabric="leather.cuir_bouilli")
    p_koft = P("jjn_steel_koft", 0.05, bands=[B("bottom", 0.0, 0.24, "jjn_wheels", "jjn_gold_zari", "jjn_steel_koft", 0.14)], fabric="metal.steel.brushed")

    # 1. `jjn_concordance_wheellock_marksman` (`msh_jimjam_horological_wheellock` solo `R`)
    items.append(_c(cid, f"jjn_{s}_wheellock_pagri", "School-of-the-Wheel Collimator Marksman Pagri-Helm", "head",
                    pf.forged_galea(f"jjn_{s}_wheellock_pagri", p_brass, p_koft, fur_band_paint=p_wheels_broc, goggles_lens_paint=P("jjn_frost_teal", 0.04, fabric="glass.moonglass.leaded"), cheek_guards=True, neck_guard=True)))
    tr1 = torso_tube(f"jjn_{s}_wheellock_angarkha_trunk", core.TOP - 0.004, core.WAIST - 0.058, 0.024, p_wheels_broc, n=48, rows=16)
    col1 = stand_collar(f"jjn_{s}_wheellock_angarkha", p_brass, high=0.018)
    slv1 = lib.tapered_sleeves(f"jjn_{s}_wheellock_angarkha", p_wheels_broc, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr1, slv1)
    sash1 = lib.proud_sash_baldric(f"jjn_{s}_wheellock_bandolier", p_walnut, [tr1])
    blt1 = lib.proud_waist_belt(f"jjn_{s}_wheellock_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_brass, [tr1, sash1])
    t1 = _c(cid, f"jjn_{s}_wheellock_angarkha", "Thirteen-Wheel Zari & Cartridge-Bandolier Angarkha", "torso", [tr1, col1] + slv1 + [sash1, blt1])
    items.append(t1)
    items.append(_c(cid, f"jjn_{s}_wheellock_cuffs", "Horological Gear-Braced Marksman Bazubands", "gloves",
                    pf.forged_vambraces(f"jjn_{s}_wheellock_cuffs", p_brass, trim_paint=p_koft)))
    tr_l1, bt_f1 = lib.tucked_trousers_and_boots(f"jjn_{s}_wheellock_churidar", f"jjn_{s}_wheellock_mojri",
                                                 P("jjn_alabaster", 0.08, bands=[B("bottom", 0.0, 0.24, "jjn_palm_stole", "jjn_crown_saff", "jjn_alabaster", 0.14)], fabric="cloth.cotton.muslin"),
                                                 p_walnut, p_brass, paint_cuff=p_brass)
    items.append(_c(cid, f"jjn_{s}_wheellock_churidar", "Sunboll-Alabaster & Saffron Marksman Churidar", "legs", tr_l1, legged=True))
    items.append(_c(cid, f"jjn_{s}_wheellock_mojri", "Skarn-Brass Buckled Horological Marksman Mojri", "feet", bt_f1))
    items.append(_c(cid, f"jjn_{s}_wheellock_pack", "Brass Spring-Spanner & Priming-Flask Case", "back",
                    lib.build_quiver_or_case_back(f"jjn_{s}_wheellock_pack", t1, p_walnut, p_brass, p_teal_scale, fletch_paint=None, n_projectiles=0)))

    # 2. `jjn_concordance_talwar_sabreur` (`msh_jimjam_talwar_sabre` + `msh_jimjam_dhal_shield`)
    items.append(_c(cid, f"jjn_{s}_talwar_kulah", "Teal-Enamel & Koftgari Gear-Crested Talwar Kulah", "head",
                    pf.forged_galea(f"jjn_{s}_talwar_kulah", p_koft, p_brass, crest_paint=p_teal_scale, cheek_guards=True, neck_guard=True, brow_peak=True)))
    cui2, fn2 = pf.forged_cuirass(f"jjn_{s}_talwar_kavacha", p_teal_scale, trim_paint=p_brass, style="musculata", plackart=True)
    slv2 = lib.tapered_sleeves(f"jjn_{s}_talwar_kavacha", p_wheels_broc, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui2, slv2)
    gor2 = pf.forged_gorget(f"jjn_{s}_talwar_gorget", p_brass, p_koft, [cui2])
    blt2 = lib.proud_waist_belt(f"jjn_{s}_talwar_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_wheels_broc, [cui2])
    t2 = _c(cid, f"jjn_{s}_talwar_kavacha", "Teal-Enamel & Skarn-Brass Kavacha Sabreur Cuirass", "torso", [cui2] + slv2 + fn2(cui2) + [gor2, blt2])
    items.append(t2)
    items.append(_c(cid, f"jjn_{s}_talwar_gauntlets", "Koftgari Steel & Brass Talwar Duelist Gauntlets", "gloves",
                    pf.forged_plate_gauntlets(f"jjn_{s}_talwar_gauntlets", p_koft, p_brass)))
    tr_l2, bt_f2 = lib.tucked_trousers_and_boots(f"jjn_{s}_talwar_shalwar", f"jjn_{s}_talwar_jutti", p_wheels_broc, p_brass, p_koft, paint_cuff=p_teal_scale, bag=0.015)
    items.append(_c(cid, f"jjn_{s}_talwar_shalwar", "Ruby Three-Wheels Zari Sabreur Shalwar", "legs", tr_l2, legged=True))
    items.append(_c(cid, f"jjn_{s}_talwar_jutti", "Armored Skarn-Brass & Teal-Enamel War-Jutti", "feet", bt_f2))
    items.append(_c(cid, f"jjn_{s}_talwar_dupatta", "Three-Wheels Zari & Teal-Enamel Sabreur Dupatta", "back",
                    lib.dorsal_cloth_cape(f"jjn_{s}_talwar_dupatta", t2, p_wheels_broc)))

    return items


# ===========================================================================================================
# 3. HISTORIANS (`out/historians_arms_fits_manifest.json` — 1 Hook-Sword Tier = 12 pieces)
# ===========================================================================================================

def _build_historians_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "historians"
    items: List[Dict[str, Any]] = []
    p_blued = P("hsn_blued_steel", 0.05, bands=[B("bottom", 0.0, 0.24, "hsn_proc_brz", "hsn_bright_edge", "hsn_blued_steel", 0.14)], panels=[PN(0.08, 0.92, "hsn_labyrinth", "hsn_bright_edge", "hsn_blued_steel", 0.18)], fabric="metal.steel.brushed")
    p_brz = P("hsn_proc_bronze", 0.05, bands=[B("bottom", 0.0, 0.26, "hsn_proc_brz", "hsn_god_teal", "hsn_proc_bronze", 0.14)], fabric="metal.bronze")
    p_kesa = P("hsn_monk_maroon", 0.08, bands=[B("bottom", 0.0, 0.25, "hsn_mandala", "hsn_saffron", "hsn_monk_maroon", 0.14)], panels=[PN(0.08, 0.92, "hsn_kesa", "hsn_saffron", "hsn_monk_maroon", 0.22)], fabric="cloth.brocade.damask")
    p_oblue = P("hsn_order_blue", 0.08, bands=[B("bottom", 0.0, 0.24, "hsn_labyrinth", "hsn_saffron", "hsn_order_blue", 0.14)], panels=[PN(0.08, 0.92, "hsn_mandala", "hsn_proc_bronze", "hsn_order_blue", 0.22)], fabric="cloth.wool.fulled")

    items.append(_c(cid, f"hsn_{s}_hooksword_casque", "Longsong Blued-Steel & Evidential-Bronze Martial Casque", "head",
                    pf.forged_galea(f"hsn_{s}_hooksword_casque", p_blued, p_brz, crest_paint=p_kesa, cheek_guards=True, neck_guard=True, brow_peak=True)))
    cui, fn_c = pf.forged_cuirass(f"hsn_{s}_hooksword_kesa", p_blued, trim_paint=p_brz, style="musculata")
    slv = lib.tapered_sleeves(f"hsn_{s}_hooksword_kesa", p_kesa, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui, slv)
    gor = pf.forged_gorget(f"hsn_{s}_hooksword_melong", p_brz, p_blued, [cui])
    sash = lib.proud_sash_baldric(f"hsn_{s}_hooksword_stole", p_kesa, [cui])
    blt = lib.proud_waist_belt(f"hsn_{s}_hooksword_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_brz, [cui, sash])
    t1 = _c(cid, f"hsn_{s}_hooksword_kesa", "Blued-Steel Brigandine & Saffron-Maroon Martial Kesa", "torso", [cui] + slv + fn_c(cui) + [gor, sash, blt])
    items.append(t1)
    items.append(_c(cid, f"hsn_{s}_hooksword_vambraces", "Blued-Steel Hook-Deflecting Monastic Vambraces", "gloves",
                    pf.forged_vambraces(f"hsn_{s}_hooksword_vambraces", p_blued, trim_paint=p_brz)))
    tr_l, bt_f = lib.tucked_trousers_and_boots(f"hsn_{s}_hooksword_breeches", f"hsn_{s}_hooksword_boots", p_oblue, p_blued, p_kesa, paint_cuff=p_brz, bag=0.014)
    items.append(_c(cid, f"hsn_{s}_hooksword_breeches", "Order-Blue Mandala-Woven Martial Breeches", "legs", tr_l, legged=True))
    items.append(_c(cid, f"hsn_{s}_hooksword_boots", "Blued-Steel & Saffron Puttee Monastic Boots", "feet", bt_f))
    items.append(_c(cid, f"hsn_{s}_hooksword_scrollpack", "Lacquered Chronicle Scroll-Tube & Inkstone Pack", "back",
                    lib.build_quiver_or_case_back(f"hsn_{s}_hooksword_scrollpack", t1, p_kesa, p_blued, p_brz, fletch_paint=None, n_projectiles=0)))
    return items


# ===========================================================================================================
# 4. ETERNIAN (`out/eternian_manifest.json` — 1 Rounded-Tate Guard Tier = 12 pieces, ZERO RED / ZERO SUN!)
# ===========================================================================================================

def _build_eternian_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "eternian"
    items: List[Dict[str, Any]] = []
    p_urushi = P("etn_tone_urushi", 0.04, bands=[B("bottom", 0.0, 0.25, "etn_maze", "etn_tate_pale", "etn_tone_urushi", 0.14)], panels=[PN(0.08, 0.92, "etn_screen", "etn_tate_bronze", "etn_tone_urushi", 0.20)], fabric="armor.lamellar.urushi")
    p_tate_brz = P("etn_tate_bronze", 0.05, bands=[B("bottom", 0.0, 0.24, "etn_maze", "etn_celadon", "etn_tate_bronze", 0.14)], panels=[PN(0.08, 0.92, "etn_fish_scale", "etn_tate_pale", "etn_tate_bronze", 0.18)], fabric="metal.bronze")
    p_celadon = P("etn_celadon", 0.05, bands=[B("bottom", 0.0, 0.24, "etn_maze", "etn_tone_urushi", "etn_celadon", 0.14)], panels=[PN(0.08, 0.92, "etn_ancestors", "etn_tate_pale", "etn_celadon", 0.20)], fabric="ceramic.mask.porcelain")
    p_shutter = P("etn_shutter_blue", 0.08, bands=[B("bottom", 0.0, 0.24, "etn_maze", "etn_tate_pale", "etn_shutter_blue", 0.14)], fabric="cloth.wool.fulled")

    items.append(_c(cid, f"etn_{s}_citadel_tate_helm", "Tone-Urushi & Bronze-Tracery Rounded-Tate Kabuto", "head",
                    pf.forged_galea(f"etn_{s}_citadel_tate_helm", p_urushi, p_tate_brz, brim_w=0.036, cheek_guards=True, squared_cheeks=True, neck_guard=True)))
    cui, fn_c = pf.forged_cuirass(f"etn_{s}_citadel_tate_cuirass", p_urushi, trim_paint=p_tate_brz, style="musculata", plackart=False)
    slv = lib.tapered_sleeves(f"etn_{s}_citadel_tate_cuirass", p_shutter, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui, slv)
    gor = pf.forged_gorget(f"etn_{s}_citadel_tate_gorget", p_celadon, p_tate_brz, [cui])
    blt = lib.proud_waist_belt(f"etn_{s}_citadel_tate_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_tate_brz, [cui])
    t1 = _c(cid, f"etn_{s}_citadel_tate_cuirass", "Tone-Urushi, Celadon & Bronze Rounded-Tate Cuirass", "torso", [cui] + slv + fn_c(cui) + [gor, blt])
    items.append(t1)
    items.append(_c(cid, f"etn_{s}_citadel_tate_kote", "Pierced-Bronze & Urushi Rounded-Tate Kote Vambraces", "gloves",
                    pf.forged_vambraces(f"etn_{s}_citadel_tate_kote", p_urushi, trim_paint=p_tate_brz)))
    legs = pf.forged_pteruges_skirt(f"etn_{s}_citadel_tate_breeches", p_urushi, p_shutter, metal_trim_paint=p_tate_brz, with_tassets=True, tasset_paint=p_tate_brz)
    items.append(_c(cid, f"etn_{s}_citadel_tate_breeches", "Canal-Slate Breeches & Bronze Kusazuri Tassets", "legs", legs, legged=False))
    items.append(_c(cid, f"etn_{s}_citadel_tate_greaves", "Tone-Urushi & Cast-Bronze Suneate Greave-Boots", "feet",
                    pf.forged_greaves_and_sabatons(f"etn_{s}_citadel_tate_greaves", p_tate_brz, trim_paint=p_celadon, boot_leather_paint=p_urushi)))
    items.append(_c(cid, f"etn_{s}_citadel_tate_pack", "Canal-Citadel Pneumatic Dispatch & Celadon Seal Case", "back",
                    lib.build_quiver_or_case_back(f"etn_{s}_citadel_tate_pack", t1, p_shutter, p_urushi, p_celadon, fletch_paint=None, n_projectiles=0)))
    return items


# ===========================================================================================================
# OUTFIT & TIER TABLES FOR ALL 4 SUITES
# ===========================================================================================================

def _yuni_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "yun_relic_pulse_trooper": {
            "head": f"yun_{s}_pulse_helm", "torso": f"yun_{s}_pulse_rig", "gloves": f"yun_{s}_pulse_gloves",
            "legs": f"yun_{s}_pulse_breeches", "feet": f"yun_{s}_pulse_boots", "back": f"yun_{s}_pulse_pack",
            "hold": {"R": "relic_futuristic_gun"},
        },
        "yun_relic_sniper_overwatch": {
            "head": f"yun_{s}_sniper_hat", "torso": f"yun_{s}_sniper_duster", "gloves": f"yun_{s}_sniper_vambraces",
            "legs": f"yun_{s}_sniper_trousers", "feet": f"yun_{s}_sniper_boots", "back": f"yun_{s}_sniper_cloak",
            "hold": {"R": "relic_sniper_rifle"},
        },
        "yun_relic_missile_ordnance": {
            "head": f"yun_{s}_missile_helm", "torso": f"yun_{s}_missile_exo", "gloves": f"yun_{s}_missile_gauntlets",
            "legs": f"yun_{s}_missile_cuisses", "feet": f"yun_{s}_missile_boots", "back": f"yun_{s}_missile_rack",
            "hold": {"R": "relic_missile_launcher"},
        },
        "yun_relic_turret_gunner": {
            "head": f"yun_{s}_turret_helm", "torso": f"yun_{s}_turret_chassis", "gloves": f"yun_{s}_turret_gauntlets",
            "legs": f"yun_{s}_turret_tassets", "feet": f"yun_{s}_turret_sabatons", "back": f"yun_{s}_turret_ammopack",
            "hold": {"R": "relic_scifi_turret_gun"},
        },
    }


def _jimjam_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "jjn_concordance_wheellock_marksman": {
            "head": f"jjn_{s}_wheellock_pagri", "torso": f"jjn_{s}_wheellock_angarkha", "gloves": f"jjn_{s}_wheellock_cuffs",
            "legs": f"jjn_{s}_wheellock_churidar", "feet": f"jjn_{s}_wheellock_mojri", "back": f"jjn_{s}_wheellock_pack",
            "hold": {"R": "msh_jimjam_horological_wheellock"},
        },
        "jjn_concordance_talwar_sabreur": {
            "head": f"jjn_{s}_talwar_kulah", "torso": f"jjn_{s}_talwar_kavacha", "gloves": f"jjn_{s}_talwar_gauntlets",
            "legs": f"jjn_{s}_talwar_shalwar", "feet": f"jjn_{s}_talwar_jutti", "back": f"jjn_{s}_talwar_dupatta",
            "hold": {"R": "msh_jimjam_talwar_sabre", "L": "msh_jimjam_dhal_shield"},
        },
    }


def _historians_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "hsn_ink_hooksword_chronicler": {
            "head": f"hsn_{s}_hooksword_casque", "torso": f"hsn_{s}_hooksword_kesa", "gloves": f"hsn_{s}_hooksword_vambraces",
            "legs": f"hsn_{s}_hooksword_breeches", "feet": f"hsn_{s}_hooksword_boots", "back": f"hsn_{s}_hooksword_scrollpack",
            "hold": {"R": "msh_hist_ink_hook_sword", "L": "msh_hist_mandala_buckler"},
        },
    }


def _eternian_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "etn_rounded_tate_citadel_guard": {
            "head": f"etn_{s}_citadel_tate_helm", "torso": f"etn_{s}_citadel_tate_cuirass", "gloves": f"etn_{s}_citadel_tate_kote",
            "legs": f"etn_{s}_citadel_tate_breeches", "feet": f"etn_{s}_citadel_tate_greaves", "back": f"etn_{s}_citadel_tate_pack",
            "hold": {"R": "msh_eternian_katana", "L": "msh_eternian_rounded_top_tate"},
        },
    }


def main() -> None:
    only = set(sys.argv[1:]) if len(sys.argv) > 1 else {"yuni", "jimjam", "historians", "eternian"}
    with lib.cultural_motif_scope(SHARED_HEX, SHARED_PATTERNS):
        # 1. Yuni
        if "yuni" in only:
            t0 = time.perf_counter()
            set_body("mpfb_male")
            yun_m = _build_yuni_for_sex("m")
            set_body("mpfb_female")
            yun_f = _build_yuni_for_sex("f")
            yun_ppl = lib.merge_people_with_new_tiers(
                "yuni",
                [("yun_relic_pulse_trooper", 0.030), ("yun_relic_sniper_overwatch", 0.028),
                 ("yun_relic_missile_ordnance", 0.024), ("yun_relic_turret_gunner", 0.022)],
                {
                    "yun_relic_pulse_trooper": "Yuni Relic Pulse-Blaster Heavy Trooper",
                    "yun_relic_sniper_overwatch": "Yuni Ancient-Relic Sniper Overwatch Ranger",
                    "yun_relic_missile_ordnance": "Yuni Guided-Ordnance Missile Bombardier",
                    "yun_relic_turret_gunner": "Yuni Twin-Autocannon Exo-Harness Gunner",
                },
                _yuni_outfits("m"), _yuni_outfits("f"), new_share_total=0.104,
            )
            lib.verify_props_and_outfits("yuni", yun_ppl, yun_m, yun_f,
                                         ["relic_futuristic_gun", "relic_sniper_rifle", "relic_missile_launcher", "relic_scifi_turret_gun"])
            gnat.write_culture_manifest("yuni", yun_ppl, yun_m, yun_f, [], time.perf_counter() - t0, manifest_stem="yuni")

        # 2. Jimjam
        if "jimjam" in only:
            t0 = time.perf_counter()
            set_body("mpfb_male")
            jjn_m = _build_jimjam_for_sex("m")
            set_body("mpfb_female")
            jjn_f = _build_jimjam_for_sex("f")
            jjn_ppl = lib.merge_people_with_new_tiers(
                "jimjam",
                [("jjn_concordance_wheellock_marksman", 0.032), ("jjn_concordance_talwar_sabreur", 0.032)],
                {
                    "jjn_concordance_wheellock_marksman": "Concordance Scoped Horological Wheellock Marksman",
                    "jjn_concordance_talwar_sabreur": "Concordance Teal-Enamel Talwar & Dhal Sabreur",
                },
                _jimjam_outfits("m"), _jimjam_outfits("f"), new_share_total=0.064,
            )
            assert [x[0] for x in jjn_ppl["tiers"][-2:]] == ["grand_dream_sibyl", "raja_concordance"], "Jimjam 0.0 tiers must sit strictly LAST!"
            lib.verify_props_and_outfits("jimjam", jjn_ppl, jjn_m, jjn_f,
                                         ["msh_jimjam_horological_wheellock", "msh_jimjam_talwar_sabre"])
            gnat.write_culture_manifest("jimjam", jjn_ppl, jjn_m, jjn_f, [], time.perf_counter() - t0, manifest_stem="jimjam_arms_fits")

        # 3. Historians (`out/historians_arms_fits_manifest.json` — DO NOT overwrite `out/historians_manifest.json`!)
        if "historians" in only:
            t0 = time.perf_counter()
            set_body("mpfb_male")
            hsn_m = _build_historians_for_sex("m")
            set_body("mpfb_female")
            hsn_f = _build_historians_for_sex("f")
            hsn_ppl = lib.merge_people_with_new_tiers(
                "historians",
                [("hsn_ink_hooksword_chronicler", 0.028)],
                {"hsn_ink_hooksword_chronicler": "Longsong Blued-Steel Hook-Sword Martial Chronicler"},
                _historians_outfits("m"), _historians_outfits("f"), new_share_total=0.028,
            )
            lib.verify_props_and_outfits("historians", hsn_ppl, hsn_m, hsn_f, ["msh_hist_ink_hook_sword"])
            gnat.write_culture_manifest("historians", hsn_ppl, hsn_m, hsn_f, [], time.perf_counter() - t0, manifest_stem="historians_arms_fits")

        # 4. Eternian (`out/eternian_manifest.json` — preserves both `etn_rounded_tate_citadel_guard` AND `eternian_primarch`!)
        if "eternian" in only:
            t0 = time.perf_counter()
            set_body("mpfb_male")
            etn_m = _build_eternian_for_sex("m")
            set_body("mpfb_female")
            etn_f = _build_eternian_for_sex("f")
            etn_ppl = lib.merge_people_with_new_tiers(
                "eternian",
                [("etn_rounded_tate_citadel_guard", 0.024)],
                {"etn_rounded_tate_citadel_guard": "Canal-Citadel Rounded-Tate & Katana Shield-Guard"},
                _eternian_outfits("m"), _eternian_outfits("f"), new_share_total=0.024,
            )
            lib.verify_props_and_outfits("eternian", etn_ppl, etn_m, etn_f, ["msh_eternian_rounded_top_tate"])
            import eternian_primarch_native as epn
            epn.compile_and_merge_eternian_primarch(
                existing_male_items=etn_m,
                existing_female_items=etn_f,
                existing_people=etn_ppl,
                t0_override=t0,
            )


if __name__ == "__main__":
    main()
