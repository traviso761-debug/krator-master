"""Godot-Native Xanadu Timurid/Persian Arms-Matched Wardrobe Suite (`xanadu_arms_native.py`).

Preserves 100% of existing 26 `xanadu` tiers in `peoples.json` and authors 5 bespoke M+F Timurid/Persian
gilt-turquoise brocade & mirror *chahar-aina* steel warrior tiers (`30M + 30F = 60` v2 1K PBR + `UV2`
beveled pieces, prefix `xnn_`) equipping ALL 7 remaining `msh_xanadu_*` weapons & shields:
  - `msh_xanadu_composite_bow`
  - `msh_xanadu_shamshir` + `msh_xanadu_sipar`
  - `msh_xanadu_mace` + `msh_xanadu_round_shield`
  - `msh_xanadu_rectangular_shield` (+ `msh_xanadu_straight_sword`)
  - `msh_xanadu_tall_shield` (+ `msh_xanadu_spear`)

Writes `godot/tools/godot_native_garments/out/xanadu_arms_fits_manifest.json`
(DOES NOT overwrite `out/xanadu_manifest.json`!).
"""
from __future__ import annotations

import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments.core import J, L, R, set_body, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import sleeve  # noqa: E402
from garments.types.headgear import horn  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402

CULTURE_ID = "xanadu"

XAN_HEX = {
    "xnn_gilt_gold":    "#d4a868",
    "xnn_brass_warm":   "#bb9054",
    "xnn_turq_dome":    "#1c8b8e",
    "xnn_lapis":        "#1a356e",
    "xnn_crimson":      "#7c1d24",
    "xnn_violet":       "#4c2463",
    "xnn_mirror_steel": "#98886e",
    "xnn_dark_steel":   "#362926",
    "xnn_sable":        "#1e1614",
    "xnn_saffron":      "#d99426",
    "xnn_ivory_silk":   "#ece3cf",
    "xnn_bow_horn":     "#736550",
}

XAN_PATTERNS = {
    "xnn_char_aina":   "xanadu/chahar-aina-damascened",
    "xnn_wheel_broc":  "xanadu/khalat-wheel-brocade",
    "xnn_mosaic_broc": "xanadu/xanadu-mosaic-brocade",
    "xnn_haft_rangi":  "xanadu/haft-rangi",
    "xnn_zellige":     "xanadu/zellige-star",
    "xnn_peacock":     "xanadu/peacock-band",
    "xnn_prism_wheel": "xanadu/prismarchy-eight-spoke",
    "xnn_cholet":      "xanadu/cholet-pangden-stripe",
}

REQUIRED_PROPS = [
    "msh_xanadu_composite_bow",
    "msh_xanadu_mace",
    "msh_xanadu_rectangular_shield",
    "msh_xanadu_round_shield",
    "msh_xanadu_shamshir",
    "msh_xanadu_sipar",
    "msh_xanadu_tall_shield",
]


def _compile_xan(gid: str, label: str, slot: str, parts: List[Any], covers_hair: bool = True, legged: bool = False) -> Dict[str, Any]:
    return gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=False,
        legged=legged,
        open_torso=False,
    )


def _kulah_khud_helm(gid: str, bowl_paint: Any, gilt_paint: Any, turban_paint: Any = None, plume_paint: Any = None) -> List[Any]:
    """Timurid/Persian spired *kulah-khud* hemispherical steel bowl + gilt brow + apex finial spike."""
    parts = pf.forged_galea(gid, bowl_paint, gilt_paint, cheek_guards=True, neck_guard=True, brow_peak=True, fur_band_paint=turban_paint)
    a, b, up, bk, _ = head_frame()
    p0, _ = lib.anchor_on_part(parts[0], a + (b - a) * 0.96, sink=0.003)
    finial = lib.capped_tube(f"{gid}_spike", [p0, p0 + up * 0.085], 0.014, 0.003, gilt_paint, n=10, rigid_joint="Head")
    parts.append(finial)
    if plume_paint is not None:
        pl = horn(f"{gid}_aigrette", [p0 + up * 0.02, p0 + up * 0.11 + bk * 0.03, p0 + up * 0.17 + bk * 0.07], 0.015, 0.004, plume_paint, n=10, rows=7, rigid_joint="Head")
        parts.append(pl)
    return parts


def _build_xanadu_arms_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_gilt = P("xnn_gilt_gold", 0.05, bands=[B("bottom", 0.0, 0.28, "xnn_peacock", "xnn_turq_dome", "xnn_gilt_gold", 0.14)], fabric="metal.gold")
    p_char_aina = P("xnn_mirror_steel", 0.05, bands=[B("bottom", 0.0, 0.24, "xnn_char_aina", "xnn_gilt_gold", "xnn_mirror_steel", 0.14)], panels=[PN(0.08, 0.92, "xnn_char_aina", "xnn_gilt_gold", "xnn_mirror_steel", 0.18)], fabric="metal.steel.brushed")
    p_dark_steel = P("xnn_dark_steel", 0.06, bands=[B("bottom", 0.0, 0.24, "xnn_char_aina", "xnn_gilt_gold", "xnn_dark_steel", 0.14)], panels=[PN(0.10, 0.90, "xnn_char_aina", "xnn_brass_warm", "xnn_dark_steel", 0.18)], fabric="metal.steel.hammered")
    p_turq_broc = P("xnn_turq_dome", 0.07, bands=[B("bottom", 0.0, 0.24, "xnn_peacock", "xnn_gilt_gold", "xnn_turq_dome", 0.14)], panels=[PN(0.08, 0.92, "xnn_wheel_broc", "xnn_gilt_gold", "xnn_turq_dome", 0.22)], fabric="cloth.brocade.damask")
    p_lapis_broc = P("xnn_lapis", 0.07, bands=[B("bottom", 0.0, 0.24, "xnn_zellige", "xnn_gilt_gold", "xnn_lapis", 0.14)], panels=[PN(0.08, 0.92, "xnn_mosaic_broc", "xnn_turq_dome", "xnn_lapis", 0.22)], fabric="cloth.silk.golden_cable")
    p_crim_broc = P("xnn_crimson", 0.07, bands=[B("bottom", 0.0, 0.24, "xnn_peacock", "xnn_gilt_gold", "xnn_crimson", 0.14)], panels=[PN(0.08, 0.92, "xnn_haft_rangi", "xnn_gilt_gold", "xnn_crimson", 0.22)], fabric="cloth.quilted.diamond")
    p_sable = P("xnn_sable", 0.09, bands=[B("bottom", 0.0, 0.20, "xnn_peacock", "xnn_gilt_gold", "xnn_sable", 0.14)], fabric="fur.sable.sheared")

    # --- Tier 27: `xnn_kaman_horse_archer` (`msh_xanadu_composite_bow` solo `L`) ---
    items.append(_compile_xan(f"xnn_{s}_kaman_helm", "Timurid Turquoise-Banded Archer Kulah-Khud", "head",
                              _kulah_khud_helm(f"xnn_{s}_kaman_helm", p_char_aina, p_gilt, turban_paint=p_turq_broc, plume_paint=p_crim_broc)))
    tr1 = torso_tube(f"xnn_{s}_kaman_qaba_trunk", core.TOP - 0.004, core.WAIST - 0.058, 0.024, p_turq_broc, n=48, rows=16)
    col1 = stand_collar(f"xnn_{s}_kaman_qaba", p_gilt, high=0.018)
    slv1 = lib.tapered_sleeves(f"xnn_{s}_kaman_qaba", p_lapis_broc, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr1, slv1)
    sash1 = lib.proud_sash_baldric(f"xnn_{s}_kaman_baldric", p_gilt, [tr1])
    blt1 = lib.proud_waist_belt(f"xnn_{s}_kaman_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_crim_broc, [tr1, sash1])
    t1 = _compile_xan(f"xnn_{s}_kaman_qaba", "Gilt-Turquoise Silk Qaba & Archer Baldric", "torso", [tr1, col1] + slv1 + [sash1, blt1])
    items.append(t1)
    items.append(_compile_xan(f"xnn_{s}_kaman_bazuband", "Damascened Thumb-Ring Archer Bazuband Bracers", "gloves",
                              pf.forged_vambraces(f"xnn_{s}_kaman_bazuband", p_char_aina, trim_paint=p_gilt)))
    tr_l1, bt_f1 = lib.tucked_trousers_and_boots(f"xnn_{s}_kaman_shalwar", f"xnn_{s}_kaman_boots", p_crim_broc, p_gilt, p_crim_broc, bag=0.016)
    items.append(_compile_xan(f"xnn_{s}_kaman_shalwar", "Haft-Rangi Quilted Horse-Archer Shalwar", "legs", tr_l1, legged=True))
    items.append(_compile_xan(f"xnn_{s}_kaman_boots", "Gilded Morocco-Leather Cavalry Riding Boots", "feet", bt_f1))
    items.append(_compile_xan(f"xnn_{s}_kaman_sadaq", "Gilded Timurid Sadaq Bowcase & Arrow Quiver", "back",
                              lib.build_quiver_or_case_back(f"xnn_{s}_kaman_sadaq", t1, p_crim_broc, p_gilt, p_turq_broc, fletch_paint=p_crim_broc, n_projectiles=5)))

    # --- Tier 28: `xnn_shamshir_sipar_fencer` (`msh_xanadu_shamshir` + `msh_xanadu_sipar`) ---
    items.append(_compile_xan(f"xnn_{s}_sipar_helm", "Lapis-Turbaned Damascened Sipar Duelist Helm", "head",
                              _kulah_khud_helm(f"xnn_{s}_sipar_helm", p_dark_steel, p_gilt, turban_paint=p_lapis_broc)))
    cui2, fn2 = pf.forged_cuirass(f"xnn_{s}_sipar_cuirass", p_char_aina, trim_paint=p_gilt, style="musculata", plackart=True)
    slv2 = lib.tapered_sleeves(f"xnn_{s}_sipar_cuirass", p_crim_broc, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui2, slv2)
    gor2 = pf.forged_gorget(f"xnn_{s}_sipar_gorget", p_gilt, p_char_aina, [cui2])
    blt2 = lib.proud_waist_belt(f"xnn_{s}_sipar_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_turq_broc, [cui2])
    t2 = _compile_xan(f"xnn_{s}_sipar_cuirass", "Four-Mirror Chahar-Aina & Crimson Alkhalig Cuirass", "torso", [cui2] + slv2 + fn2(cui2) + [gor2, blt2])
    items.append(t2)
    items.append(_compile_xan(f"xnn_{s}_sipar_vambraces", "Koftgari Gold-Inlaid Shamshir Duelist Bazubands", "gloves",
                              pf.forged_plate_gauntlets(f"xnn_{s}_sipar_vambraces", p_dark_steel, p_gilt)))
    tr_l2, bt_f2 = lib.tucked_trousers_and_boots(f"xnn_{s}_sipar_shalwar", f"xnn_{s}_sipar_boots", p_lapis_broc, p_dark_steel, p_lapis_broc, paint_cuff=p_gilt, bag=0.016)
    items.append(_compile_xan(f"xnn_{s}_sipar_shalwar", "Royal Lapis Mosaic-Brocade Duelist Shalwar", "legs", tr_l2, legged=True))
    items.append(_compile_xan(f"xnn_{s}_sipar_boots", "Damascened Steel-Cuffed Sipar Fencer Boots", "feet", bt_f2))
    items.append(_compile_xan(f"xnn_{s}_sipar_mantle", "Gilt-Turquoise Wheel-Brocade Duelist Mantle", "back",
                              lib.dorsal_cloth_cape(f"xnn_{s}_sipar_mantle", t2, p_turq_broc)))

    # --- Tier 29: `xnn_shishpar_round_cataphract` (`msh_xanadu_mace` + `msh_xanadu_round_shield`) ---
    items.append(_compile_xan(f"xnn_{s}_mace_helm", "Spired Gold-Damascened Shishpar Cataphract Helm", "head",
                              _kulah_khud_helm(f"xnn_{s}_mace_helm", p_char_aina, p_gilt, turban_paint=p_sable, plume_paint=p_turq_broc)))
    cui3, fn3 = pf.forged_cuirass(f"xnn_{s}_mace_cataphract", p_dark_steel, trim_paint=p_gilt, style="segmentata", plackart=True)
    slv3 = lib.tapered_sleeves(f"xnn_{s}_mace_cataphract", p_turq_broc, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui3, slv3)
    pau3 = pf.forged_pauldrons(f"xnn_{s}_mace_pauldrons", p_char_aina, trim_paint=p_gilt, lames=4)
    gor3 = pf.forged_gorget(f"xnn_{s}_mace_gorget", p_char_aina, p_gilt, [cui3])
    blt3 = lib.proud_waist_belt(f"xnn_{s}_mace_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_gilt, [cui3])
    t3 = _compile_xan(f"xnn_{s}_mace_cataphract", "Heavy Timurid Mirror-Laminar Cataphract Panoply", "torso", [cui3] + slv3 + fn3(cui3) + pau3 + [gor3, blt3])
    items.append(t3)
    items.append(_compile_xan(f"xnn_{s}_mace_gauntlets", "Fluted Gilt-Steel Shishpar Mace Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"xnn_{s}_mace_gauntlets", p_char_aina, p_gilt)))
    legs3 = pf.forged_pteruges_skirt(f"xnn_{s}_mace_cuisses", p_crim_broc, p_lapis_broc, metal_trim_paint=p_gilt, with_tassets=True, tasset_paint=p_char_aina)
    items.append(_compile_xan(f"xnn_{s}_mace_cuisses", "Damascened Steel Tassets & Haft-Rangi War-Kilt", "legs", legs3, legged=False))
    items.append(_compile_xan(f"xnn_{s}_mace_greaves", "Gilded Steel & Crimson Cataphract Greave-Sabatons", "feet",
                              pf.forged_greaves_and_sabatons(f"xnn_{s}_mace_greaves", p_char_aina, trim_paint=p_gilt, boot_leather_paint=p_crim_broc)))
    items.append(_compile_xan(f"xnn_{s}_mace_cape", "Sable-Trimmed Crimson Haft-Rangi Cataphract Cloak", "back",
                              lib.dorsal_cloth_cape(f"xnn_{s}_mace_cape", t3, p_crim_broc)))

    # --- Tier 30: `xnn_citadel_rect_shieldbearer` (`msh_xanadu_straight_sword` + `msh_xanadu_rectangular_shield`) ---
    p_zel_brig = P("xnn_lapis", 0.07, bands=[B("bottom", 0.0, 0.25, "xnn_cholet", "xnn_saffron", "xnn_lapis", 0.14)], panels=[PN(0.08, 0.92, "xnn_zellige", "xnn_turq_dome", "xnn_lapis", 0.20)], fabric="cloth.brocade.damask")
    items.append(_compile_xan(f"xnn_{s}_rect_helm", "Dzong Citadel Zellige-Banded Rectangular-Shield Casque", "head",
                              pf.forged_galea(f"xnn_{s}_rect_helm", p_dark_steel, p_gilt, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True)))
    tr4 = torso_tube(f"xnn_{s}_rect_brigandine_trunk", core.TOP - 0.004, core.WAIST - 0.056, 0.025, p_zel_brig, n=48, rows=16)
    col4 = stand_collar(f"xnn_{s}_rect_brigandine", p_gilt, high=0.018)
    slv4 = lib.tapered_sleeves(f"xnn_{s}_rect_brigandine", p_zel_brig, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr4, slv4)
    gor4 = lib.proud_collar_shawl(f"xnn_{s}_rect_gorget", 0.118, p_gilt, [tr4])
    blt4 = lib.proud_waist_belt(f"xnn_{s}_rect_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_char_aina, [tr4])
    t4 = _compile_xan(f"xnn_{s}_rect_brigandine", "Dzong Gate Lapis-Zellige & Gilt-Studded Brigandine", "torso", [tr4, col4] + slv4 + [gor4, blt4])
    items.append(t4)
    items.append(_compile_xan(f"xnn_{s}_rect_vambraces", "Bronze-Rimed Steel Citadel Gate Vambraces", "gloves",
                              pf.forged_vambraces(f"xnn_{s}_rect_vambraces", p_dark_steel, trim_paint=p_gilt)))
    tr_l4, bt_f4 = lib.tucked_trousers_and_boots(f"xnn_{s}_rect_trousers", f"xnn_{s}_rect_boots",
                                                 P("xnn_violet", 0.08, bands=[B("bottom", 0.0, 0.25, "xnn_cholet", "xnn_saffron", "xnn_violet", 0.15)], fabric="cloth.wool.fulled"),
                                                 p_dark_steel, p_sable, paint_cuff=p_gilt)
    items.append(_compile_xan(f"xnn_{s}_rect_trousers", "Cholet-Striped Violet Garrison Breeches", "legs", tr_l4, legged=True))
    items.append(_compile_xan(f"xnn_{s}_rect_boots", "Gilt-Cuffed Dzong Citadel Garrison Boots", "feet", bt_f4))
    items.append(_compile_xan(f"xnn_{s}_rect_pack", "Dzong Watch Brass Decree-Tube & Supply Pack", "back",
                              lib.build_quiver_or_case_back(f"xnn_{s}_rect_pack", t4, p_zel_brig, p_gilt, p_turq_broc, fletch_paint=None, n_projectiles=0)))

    # --- Tier 31: `xnn_pavise_tall_warden` (`msh_xanadu_spear` + `msh_xanadu_tall_shield`) ---
    p_prism_khalat = P("xnn_violet", 0.07, bands=[B("bottom", 0.0, 0.26, "xnn_peacock", "xnn_gilt_gold", "xnn_violet", 0.14)], panels=[PN(0.08, 0.92, "xnn_prism_wheel", "xnn_gilt_gold", "xnn_violet", 0.20)], fabric="cloth.silk.golden_cable")
    items.append(_compile_xan(f"xnn_{s}_tall_helm", "Pleasure-Dome Tall-Shield Warden Visored Kulah", "head",
                              pf.forged_galea(f"xnn_{s}_tall_helm", p_char_aina, p_gilt, visor_style="barbute_t", visor_paint=p_gilt, cheek_guards=False, neck_guard=True)))
    cui5, fn5 = pf.forged_cuirass(f"xnn_{s}_tall_laminar", p_char_aina, trim_paint=p_gilt, style="musculata", plackart=True)
    slv5 = lib.tapered_sleeves(f"xnn_{s}_tall_laminar", p_prism_khalat, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui5, slv5)
    pau5 = pf.forged_pauldrons(f"xnn_{s}_tall_pauldrons", p_gilt, trim_paint=p_char_aina, lames=3)
    shw5 = lib.proud_collar_shawl(f"xnn_{s}_tall_sable_yoke", 0.118, p_sable, [cui5])
    blt5 = lib.proud_waist_belt(f"xnn_{s}_tall_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_gilt, [cui5])
    t5 = _compile_xan(f"xnn_{s}_tall_laminar", "Prismarchy Eight-Spoke & Sable Tall-Shield Panoply", "torso", [cui5] + slv5 + fn5(cui5) + pau5 + [shw5, blt5])
    items.append(t5)
    items.append(_compile_xan(f"xnn_{s}_tall_gauntlets", "Gilded Mirror-Steel Tall-Shield Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"xnn_{s}_tall_gauntlets", p_gilt, p_char_aina)))
    legs5 = pf.forged_pteruges_skirt(f"xnn_{s}_tall_kilt", p_prism_khalat, p_turq_broc, metal_trim_paint=p_gilt, with_tassets=True, tasset_paint=p_gilt)
    items.append(_compile_xan(f"xnn_{s}_tall_kilt", "Eight-Spoke Brocade & Gilt-Tasset Siege Kilt", "legs", legs5, legged=False))
    items.append(_compile_xan(f"xnn_{s}_tall_sabatons", "Pleasure-Dome Gilded Greaves & Sabatons", "feet",
                              pf.forged_greaves_and_sabatons(f"xnn_{s}_tall_sabatons", p_gilt, trim_paint=p_char_aina, boot_leather_paint=p_sable)))
    items.append(_compile_xan(f"xnn_{s}_tall_javelins", "Dorsal Pavise-Prop & Gilded Javelin Case", "back",
                              lib.build_quiver_or_case_back(f"xnn_{s}_tall_javelins", t5, p_sable, p_prism_khalat, p_gilt, fletch_paint=p_turq_broc, n_projectiles=3)))

    return items


NEW_TIERS = [
    ("xnn_kaman_horse_archer", 0.024),
    ("xnn_shamshir_sipar_fencer", 0.022),
    ("xnn_shishpar_round_cataphract", 0.020),
    ("xnn_citadel_rect_shieldbearer", 0.020),
    ("xnn_pavise_tall_warden", 0.018),
]

NEW_LABELS = {
    "xnn_kaman_horse_archer": "Xanadu Composite-Bow Gilt-Turquoise Horse-Archer",
    "xnn_shamshir_sipar_fencer": "Chahar-Aina Shamshir & Sipar Buckler Duelist",
    "xnn_shishpar_round_cataphract": "Timurid Flanged-Mace & Round-Shield Cataphract",
    "xnn_citadel_rect_shieldbearer": "Dzong Citadel Rectangular-Shield & Sword Guard",
    "xnn_pavise_tall_warden": "Pleasure-Dome Tall-Shield & Spear Siege Warden",
}


def _new_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "xnn_kaman_horse_archer": {
            "head": f"xnn_{s}_kaman_helm",
            "torso": f"xnn_{s}_kaman_qaba",
            "gloves": f"xnn_{s}_kaman_bazuband",
            "legs": f"xnn_{s}_kaman_shalwar",
            "feet": f"xnn_{s}_kaman_boots",
            "back": f"xnn_{s}_kaman_sadaq",
            "hold": {"L": "msh_xanadu_composite_bow"},
        },
        "xnn_shamshir_sipar_fencer": {
            "head": f"xnn_{s}_sipar_helm",
            "torso": f"xnn_{s}_sipar_cuirass",
            "gloves": f"xnn_{s}_sipar_vambraces",
            "legs": f"xnn_{s}_sipar_shalwar",
            "feet": f"xnn_{s}_sipar_boots",
            "back": f"xnn_{s}_sipar_mantle",
            "hold": {"R": "msh_xanadu_shamshir", "L": "msh_xanadu_sipar"},
        },
        "xnn_shishpar_round_cataphract": {
            "head": f"xnn_{s}_mace_helm",
            "torso": f"xnn_{s}_mace_cataphract",
            "gloves": f"xnn_{s}_mace_gauntlets",
            "legs": f"xnn_{s}_mace_cuisses",
            "feet": f"xnn_{s}_mace_greaves",
            "back": f"xnn_{s}_mace_cape",
            "hold": {"R": "msh_xanadu_mace", "L": "msh_xanadu_round_shield"},
        },
        "xnn_citadel_rect_shieldbearer": {
            "head": f"xnn_{s}_rect_helm",
            "torso": f"xnn_{s}_rect_brigandine",
            "gloves": f"xnn_{s}_rect_vambraces",
            "legs": f"xnn_{s}_rect_trousers",
            "feet": f"xnn_{s}_rect_boots",
            "back": f"xnn_{s}_rect_pack",
            "hold": {"R": "msh_xanadu_straight_sword", "L": "msh_xanadu_rectangular_shield"},
        },
        "xnn_pavise_tall_warden": {
            "head": f"xnn_{s}_tall_helm",
            "torso": f"xnn_{s}_tall_laminar",
            "gloves": f"xnn_{s}_tall_gauntlets",
            "legs": f"xnn_{s}_tall_kilt",
            "feet": f"xnn_{s}_tall_sabatons",
            "back": f"xnn_{s}_tall_javelins",
            "hold": {"R": "msh_xanadu_spear", "L": "msh_xanadu_tall_shield"},
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(XAN_HEX, XAN_PATTERNS):
        set_body("mpfb_male")
        male_items = _build_xanadu_arms_for_sex("m")
        set_body("mpfb_female")
        female_items = _build_xanadu_arms_for_sex("f")

    people_entry = lib.merge_people_with_new_tiers(
        culture_id=CULTURE_ID,
        new_tier_weights=NEW_TIERS,
        new_tier_labels=NEW_LABELS,
        new_male_outfits=_new_outfits("m"),
        new_female_outfits=_new_outfits("f"),
        new_share_total=0.104,
    )
    lib.verify_props_and_outfits(CULTURE_ID, people_entry, male_items, female_items, REQUIRED_PROPS)

    # CRITICAL: Write `out/xanadu_arms_fits_manifest.json`, NEVER overwrite `out/xanadu_manifest.json`!
    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="xanadu_arms_fits",
    )


if __name__ == "__main__":
    main()
