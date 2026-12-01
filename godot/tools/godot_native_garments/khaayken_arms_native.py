"""Godot-Native Khaayken Arctic Yeti Arms-Matched Wardrobe Suite (`khaayken_arms_native.py`).

Preserves 100% of existing 12 `khaayken` tiers in `peoples.json` (`scale: 1.15`, `coat: 'pelt'`) and authors
4 bespoke M+F Arctic warrior tiers (`24M + 24F = 48` v2 1K PBR + `UV2` beveled pieces, prefix `khn_`)
equipping ALL 5 remaining `msh_khaayken_*` weapons, sheaths & shields (`msh_khaayken_knife`,
`msh_khaayken_knife_sheath`, `msh_khaayken_forearm_guard`, `msh_khaayken_oval_shield`,
`msh_khaayken_standing_shield`) in matching caribou-fur, qiviut, gutskin & carved walrus-ivory lamellar.

Writes `godot/tools/godot_native_garments/out/khaayken_manifest.json`.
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
from garments.core import Part, J, L, R, set_body, head_frame, chest_front  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import sleeve, full_gloves  # noqa: E402
from garments.types.headgear import crown_band, horn  # noqa: E402
from garments.types.accoutrements import blob  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402

CULTURE_ID = "khaayken"

KHK_HEX = {
    "khn_ivory":       "#d3a975",
    "khn_ivory_pale":  "#e6d7be",
    "khn_amber_horn":  "#ab7b3f",
    "khn_sheath_umb":  "#6a4310",
    "khn_sheath_dark": "#281f11",
    "khn_oval_tan":    "#916a41",
    "khn_stand_larch": "#7c5736",
    "khn_caribou":     "#4d3726",
    "khn_muskox":      "#1d1612",
    "khn_qiviut":      "#dfd4be",
    "khn_frostpelt":   "#d8dee4",
    "khn_bog_iron":    "#3b3e44",
    "khn_glacier_bl":  "#3b5368",
    "khn_bead_red":    "#9a3226",
}

KHK_PATTERNS = {
    "khn_ivory_lam":  "khaayken/ivory-bog-iron-lamellar",
    "khn_antler":     "khaayken/engraved-antler",
    "khn_fur_mos":    "khaayken/amur-scroll-fur-mosaic",
    "khn_gutskin":    "khaayken/gutskin-sewn-parka",
    "khn_amur":       "khaayken/amur-scroll",
    "khn_bead":       "khaayken/beadwork",
    "khn_ob_band":    "khaayken/ob-band",
}

REQUIRED_PROPS = [
    "msh_khaayken_knife",
    "msh_khaayken_knife_sheath",
    "msh_khaayken_forearm_guard",
    "msh_khaayken_oval_shield",
    "msh_khaayken_standing_shield",
]


def _compile_khk(gid: str, label: str, slot: str, parts: List[Any], covers_hair: bool = False, open_torso: bool = False, legged: bool = False) -> Dict[str, Any]:
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=False,
        legged=legged,
        open_torso=open_torso,
    )
    if slot == "torso" and open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
            if not ent["hide_parts"]:
                ent.pop("hide_parts", None)
    return ent


def _yeti_open_pelt_harness(gid: str, sash_paint: Any, belt_paint: Any, ivory_paint: Any, bandeau_paint: Any) -> List[Part]:
    """Open-torso Yeti pelt-displaying hunting harness (`open_torso=True`) with carved ivory clasp."""
    parts: List[Part] = []
    hosts: List[Part] = []
    if core.BODY_ID == "mpfb_female":
        bd = torso_tube(f"{gid}_bandeau", core.CHEST + 0.058, core.CHEST - 0.052, 0.017, bandeau_paint, n=44, rows=8)
        parts.append(bd)
        hosts.append(bd)
    s1 = lib.proud_sash_baldric(f"{gid}_sash_l", sash_paint, host_parts=hosts, width=0.072, high=math.pi * 0.44)
    s2 = lib.proud_sash_baldric(f"{gid}_sash_r", sash_paint, host_parts=hosts + [s1], width=0.068, high=-math.pi * 0.44)
    blt = lib.proud_waist_belt(f"{gid}_belt", core.WAIST - 0.020, core.WAIST + 0.024, belt_paint, host_parts=hosts + [s1, s2])
    anch, out_n = lib.anchor_on_part([s1, s2], chest_front(core.CHEST + 0.014, 0.034), sink=0.002)
    clasp = blob(f"{gid}_ivory_clasp", anch, (0.060, 0.020, 0.054), ivory_paint, n=14, rows=6, out=out_n, role="trinket")
    clasp.no_conform = True
    parts.extend([s1, s2, blt, clasp])
    return parts


def _chukchi_wing_shield_back(gid: str, torso_ent: Dict[str, Any], pad_paint: Any, slat_paint: Any, frame_paint: Any) -> List[Part]:
    """Dorsal Chukchi/Koryak carved ivory-and-larch wing-shield & spare javelin rack."""
    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.17, h_pad=0.19)
    parts: List[Part] = [pad]
    for sx, tag in ((-0.065, "L"), (0.065, "R")):
        p0 = oc + np.array([sx * 0.5, 0.016, -0.05], dtype=np.float64)
        p1 = oc + np.array([sx * 1.9, 0.036, 0.22], dtype=np.float64)
        spar = lib.capped_tube(f"{gid}_spar_{tag}", [p0, p1], 0.013, 0.009, frame_paint, n=10, rigid_joint="Spine2")
        spar.no_conform = True
        fin = horn(f"{gid}_wing_{tag}", [p0 + np.array([0.0, 0.006, 0.04]), p1, p1 + np.array([sx * 0.6, 0.02, 0.12])], 0.034, 0.010, slat_paint, n=10, rows=7, rigid_joint="Spine2")
        fin.no_conform = True
        parts.extend([spar, fin])
    return parts


def _build_khaayken_arms_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_ivory_lam = P("khn_ivory", 0.06, bands=[B("bottom", 0.0, 0.24, "khn_antler", "khn_sheath_dark", "khn_ivory", 0.14)], panels=[PN(0.08, 0.92, "khn_ivory_lam", "khn_bog_iron", "khn_ivory", 0.20)], fabric="armor.lamellar.horn")
    p_ivory_carv = P("khn_ivory_pale", 0.05, bands=[B("bottom", 0.0, 0.30, "khn_antler", "khn_sheath_dark", "khn_ivory_pale", 0.14)], fabric="armor.lamellar.horn")
    p_caribou = P("khn_caribou", 0.09, bands=[B("bottom", 0.0, 0.26, "khn_amur", "khn_qiviut", "khn_caribou", 0.15)], panels=[PN(0.10, 0.90, "khn_fur_mos", "khn_qiviut", "khn_caribou", 0.22)], fabric="fur.caribou")
    p_caribou["fur_hint"] = "trim"
    p_frost_fur = P("khn_frostpelt", 0.09, bands=[B("bottom", 0.0, 0.22, "khn_ob_band", "khn_glacier_bl", "khn_frostpelt", 0.14)], fabric="fur.muskox")
    p_bog_iron = P("khn_bog_iron", 0.07, bands=[B("bottom", 0.0, 0.22, "khn_antler", "khn_ivory", "khn_bog_iron", 0.14)], fabric="armor.lamellar.iron")

    # --- Tier 13: `khn_ivory_knife_stalker` (`msh_khaayken_knife` + `msh_khaayken_knife_sheath`) ---
    p_sheath_lth = P("khn_sheath_umb", 0.08, bands=[B("bottom", 0.0, 0.28, "khn_bead", "khn_ivory", "khn_sheath_umb", 0.14)], fabric="leather.cuir_bouilli")
    hb1 = crown_band(f"khn_{s}_knife_brow_band", p_ivory_carv, 0.62, 0.72, ease=0.019, flare=0.004, rows=5, n=40)
    items.append(_compile_khk(f"khn_{s}_knife_brow", "Engraved Walrus-Ivory & Sinew Stalker Brow-Band", "head", [hb1], covers_hair=False))
    t1 = _compile_khk(f"khn_{s}_knife_harness", "Caribou-Fur & Engraved Ivory Knife-Stalker Harness", "torso",
                      _yeti_open_pelt_harness(f"khn_{s}_knife_harness", p_sheath_lth, p_ivory_carv, p_ivory_lam, p_caribou), open_torso=True)
    items.append(t1)
    cuffs1 = [sleeve(f"khn_{s}_knife_cuffs_{sd[0]}", sd, p_ivory_carv, f0=0.38, f1=0.90, ease=0.014, flare=0.002, rows=8, n=24) for sd in (L, R)]
    items.append(_compile_khk(f"khn_{s}_knife_cuffs", "Sinew-Laced Walrus-Ivory Knife-Fighter Bracers", "gloves", cuffs1))
    tr1, bt1 = lib.tucked_trousers_and_boots(f"khn_{s}_knife_breeches", f"khn_{s}_knife_mukluks", p_caribou, p_sheath_lth, p_caribou, paint_cuff=p_frost_fur)
    items.append(_compile_khk(f"khn_{s}_knife_breeches", "Fur-Mosaic Caribou Hunting Breeches", "legs", tr1, legged=True))
    items.append(_compile_khk(f"khn_{s}_knife_mukluks", "Larch-Crampon & Frost-Fur Stalker Mukluks", "feet", bt1))
    items.append(_compile_khk(f"khn_{s}_knife_pack", "Coiled Sinew-Line & Ivory Tally Hunting Pack", "back",
                              lib.build_quiver_or_case_back(f"khn_{s}_knife_pack", t1, p_caribou, p_sheath_lth, p_ivory_carv, fletch_paint=None, n_projectiles=0)))

    # --- Tier 14: `khn_forearm_guard_duelist` (`msh_khaayken_axe` + `msh_khaayken_forearm_guard`) ---
    helm2 = pf.forged_galea(f"khn_{s}_forearm_helm", p_bog_iron, p_ivory_carv, cheek_guards=True, neck_guard=True, brow_peak=True, fur_band_paint=p_caribou)
    items.append(_compile_khk(f"khn_{s}_forearm_helm", "Conical Walrus-Ivory & Bog-Iron Spangenhelm", "head", helm2, covers_hair=True))
    tr2 = torso_tube(f"khn_{s}_forearm_corselet_trunk", core.TOP - 0.004, core.WAIST - 0.056, 0.025, p_ivory_lam, n=48, rows=16)
    col2 = stand_collar(f"khn_{s}_forearm_corselet", p_frost_fur, high=0.018)
    slv2 = lib.tapered_sleeves(f"khn_{s}_forearm_corselet", p_caribou, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr2, slv2)
    shw2 = lib.proud_collar_shawl(f"khn_{s}_forearm_yoke", 0.118, p_frost_fur, [tr2])
    blt2 = lib.proud_waist_belt(f"khn_{s}_forearm_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_sheath_lth, [tr2])
    t2 = _compile_khk(f"khn_{s}_forearm_corselet", "Carved Walrus-Ivory & Bog-Iron Lamellar Corselet", "torso", [tr2, col2] + slv2 + [shw2, blt2])
    items.append(t2)
    vam2 = list(full_gloves(f"khn_{s}_forearm_vambraces", p_ivory_lam, p_caribou, f0=0.40))
    items.append(_compile_khk(f"khn_{s}_forearm_vambraces", "Articulated Horn-Slat & Caribou Duelist Vambraces", "gloves", vam2))
    tr_l2, bt_f2 = lib.tucked_trousers_and_boots(f"khn_{s}_forearm_leggings", f"khn_{s}_forearm_boots",
                                                 P("khn_qiviut", 0.09, bands=[B("bottom", 0.0, 0.25, "khn_ob_band", "khn_bead_red", "khn_qiviut", 0.15)], fabric="cloth.wool.fulled"),
                                                 p_bog_iron, p_caribou, paint_cuff=p_ivory_carv)
    items.append(_compile_khk(f"khn_{s}_forearm_leggings", "Qiviut & Ob-Band Lamellar Skirmisher Hose", "legs", tr_l2, legged=True))
    items.append(_compile_khk(f"khn_{s}_forearm_boots", "Bog-Iron Crampon & Caribou War-Boots", "feet", bt_f2))
    items.append(_compile_khk(f"khn_{s}_forearm_wings", "Chukchi Carved-Ivory Dorsal Wing-Shield", "back",
                              _chukchi_wing_shield_back(f"khn_{s}_forearm_wings", t2, p_caribou, p_ivory_lam, p_sheath_lth)))

    # --- Tier 15: `khn_oval_shield_vanguard` (`msh_khaayken_spear` + `msh_khaayken_oval_shield`) ---
    p_gut_parka = P("khn_oval_tan", 0.07, bands=[B("bottom", 0.0, 0.24, "khn_amur", "khn_qiviut", "khn_oval_tan", 0.14)], panels=[PN(0.08, 0.92, "khn_gutskin", "khn_ivory", "khn_oval_tan", 0.22)], fabric="hide.gut")
    p_musk_fur = P("khn_muskox", 0.09, bands=[B("bottom", 0.0, 0.20, "khn_bead", "khn_bead_red", "khn_muskox", 0.14)], fabric="fur.muskox")
    helm3 = pf.forged_galea(f"khn_{s}_oval_helm", p_ivory_carv, p_bog_iron, cheek_guards=True, neck_guard=True, brow_peak=False, fur_band_paint=p_musk_fur)
    items.append(_compile_khk(f"khn_{s}_oval_helm", "Muskox-Trimmed Ivory & Bog-Iron Vanguard Bonnet", "head", helm3, covers_hair=True))
    tr3 = torso_tube(f"khn_{s}_oval_anorak_trunk", core.TOP - 0.004, core.WAIST - 0.058, 0.025, p_gut_parka, n=48, rows=16)
    col3 = stand_collar(f"khn_{s}_oval_anorak", p_musk_fur, high=0.018)
    slv3 = lib.tapered_sleeves(f"khn_{s}_oval_anorak", p_gut_parka, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr3, slv3)
    shw3 = lib.proud_collar_shawl(f"khn_{s}_oval_mantle", 0.120, p_musk_fur, [tr3])
    blt3 = lib.proud_waist_belt(f"khn_{s}_oval_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_ivory_lam, [tr3])
    t3 = _compile_khk(f"khn_{s}_oval_anorak", "Armored Gutskin & Muskox-Pelt Oval-Shield Anorak", "torso", [tr3, col3] + slv3 + [shw3, blt3])
    items.append(t3)
    glv3 = list(full_gloves(f"khn_{s}_oval_mitts", p_ivory_carv, p_musk_fur, f0=0.42))
    items.append(_compile_khk(f"khn_{s}_oval_mitts", "Muskox-Fur & Engraved Antler Vanguard Gauntlets", "gloves", glv3))
    tr_l3, bt_f3 = lib.tucked_trousers_and_boots(f"khn_{s}_oval_trousers", f"khn_{s}_oval_boots", p_caribou, p_musk_fur, p_gut_parka, paint_cuff=p_frost_fur)
    items.append(_compile_khk(f"khn_{s}_oval_trousers", "Pieced Caribou & Gutskin Vanguard Trousers", "legs", tr_l3, legged=True))
    items.append(_compile_khk(f"khn_{s}_oval_boots", "Frost-Trimmed Muskox & Ivory Crampon Mukluks", "feet", bt_f3))
    items.append(_compile_khk(f"khn_{s}_oval_quiver", "Larch Harpoon-Dart & Snowshoe Dorsal Rack", "back",
                              lib.build_quiver_or_case_back(f"khn_{s}_oval_quiver", t3, p_musk_fur, p_gut_parka, p_ivory_carv, fletch_paint=p_frost_fur, n_projectiles=3)))

    # --- Tier 16: `khn_standing_shield_bulwark` (`msh_khaayken_whale_harpoon` + `msh_khaayken_standing_shield`) ---
    p_larch_lam = P("khn_stand_larch", 0.07, bands=[B("bottom", 0.0, 0.24, "khn_antler", "khn_ivory_pale", "khn_stand_larch", 0.14)], panels=[PN(0.06, 0.94, "khn_ivory_lam", "khn_ivory", "khn_stand_larch", 0.20)], fabric="armor.lamellar.horn")
    helm4 = pf.forged_galea(f"khn_{s}_bulwark_helm", p_bog_iron, p_ivory_lam, crest_paint=p_frost_fur, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True)
    items.append(_compile_khk(f"khn_{s}_bulwark_helm", "Crowned Glacier-Iron & Walrus-Ivory Bulwark Helm", "head", helm4, covers_hair=True))
    tr4 = torso_tube(f"khn_{s}_bulwark_laminar_trunk", core.TOP - 0.004, core.WAIST - 0.056, 0.026, p_larch_lam, n=50, rows=17)
    col4 = stand_collar(f"khn_{s}_bulwark_laminar", p_frost_fur, high=0.018)
    slv4 = lib.tapered_sleeves(f"khn_{s}_bulwark_laminar", p_caribou, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr4, slv4)
    pau4 = pf.forged_pauldrons(f"khn_{s}_bulwark_pauldrons", p_bog_iron, trim_paint=p_ivory_carv, lames=3)
    gor4 = lib.proud_collar_shawl(f"khn_{s}_bulwark_collar", 0.120, p_frost_fur, [tr4])
    blt4 = lib.proud_waist_belt(f"khn_{s}_bulwark_belt", core.WAIST - 0.020, core.WAIST + 0.024, p_bog_iron, [tr4])
    t4 = _compile_khk(f"khn_{s}_bulwark_laminar", "Heavy Larch, Ivory & Bog-Iron Standing-Shield Laminar", "torso", [tr4, col4] + slv4 + pau4 + [gor4, blt4])
    items.append(t4)
    items.append(_compile_khk(f"khn_{s}_bulwark_gauntlets", "Bog-Iron & Walrus-Ivory Splint Bulwark Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"khn_{s}_bulwark_gauntlets", p_bog_iron, p_ivory_lam)))
    legs4 = pf.forged_pteruges_skirt(f"khn_{s}_bulwark_cuisses", p_larch_lam, p_caribou, metal_trim_paint=p_bog_iron, with_tassets=True, tasset_paint=p_ivory_lam)
    items.append(_compile_khk(f"khn_{s}_bulwark_cuisses", "Ivory-Slat Tassets & Caribou-Fur Bulwark Cuisses", "legs", legs4, legged=False))
    items.append(_compile_khk(f"khn_{s}_bulwark_boots", "Heavy Bog-Iron Glacier-Crampon Sabaton Mukluks", "feet",
                              pf.forged_greaves_and_sabatons(f"khn_{s}_bulwark_boots", p_bog_iron, trim_paint=p_ivory_carv, boot_leather_paint=p_musk_fur, sabatons=False)))
    items.append(_compile_khk(f"khn_{s}_bulwark_cape", "Shaggy White Frost-Pelt Bulwark Mantle", "back",
                              lib.dorsal_cloth_cape(f"khn_{s}_bulwark_cape", t4, p_frost_fur)))

    return items


NEW_TIERS = [
    ("khn_ivory_knife_stalker", 0.032),
    ("khn_forearm_guard_duelist", 0.030),
    ("khn_oval_shield_vanguard", 0.028),
    ("khn_standing_shield_bulwark", 0.024),
]

NEW_LABELS = {
    "khn_ivory_knife_stalker": "Leng Bone-Hilt Knife & Carved-Sheath Pelt Stalker",
    "khn_forearm_guard_duelist": "Cold Lake Ivory-Lamellar & Forearm-Shield Duelist",
    "khn_oval_shield_vanguard": "Khaayken Gutskin & Oval-Shield Spear Vanguard",
    "khn_standing_shield_bulwark": "Qoold Standing-Shield & Harpoon Glacier Bulwark",
}


def _new_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "khn_ivory_knife_stalker": {
            "head": f"khn_{s}_knife_brow",
            "torso": f"khn_{s}_knife_harness",
            "gloves": f"khn_{s}_knife_cuffs",
            "legs": f"khn_{s}_knife_breeches",
            "feet": f"khn_{s}_knife_mukluks",
            "back": f"khn_{s}_knife_pack",
            "hold": {"R": "msh_khaayken_knife", "L": "msh_khaayken_knife_sheath"},
        },
        "khn_forearm_guard_duelist": {
            "head": f"khn_{s}_forearm_helm",
            "torso": f"khn_{s}_forearm_corselet",
            "gloves": f"khn_{s}_forearm_vambraces",
            "legs": f"khn_{s}_forearm_leggings",
            "feet": f"khn_{s}_forearm_boots",
            "back": f"khn_{s}_forearm_wings",
            "hold": {"R": "msh_khaayken_axe", "L": "msh_khaayken_forearm_guard"},
        },
        "khn_oval_shield_vanguard": {
            "head": f"khn_{s}_oval_helm",
            "torso": f"khn_{s}_oval_anorak",
            "gloves": f"khn_{s}_oval_mitts",
            "legs": f"khn_{s}_oval_trousers",
            "feet": f"khn_{s}_oval_boots",
            "back": f"khn_{s}_oval_quiver",
            "hold": {"R": "msh_khaayken_spear", "L": "msh_khaayken_oval_shield"},
        },
        "khn_standing_shield_bulwark": {
            "head": f"khn_{s}_bulwark_helm",
            "torso": f"khn_{s}_bulwark_laminar",
            "gloves": f"khn_{s}_bulwark_gauntlets",
            "legs": f"khn_{s}_bulwark_cuisses",
            "feet": f"khn_{s}_bulwark_boots",
            "back": f"khn_{s}_bulwark_cape",
            "hold": {"R": "msh_khaayken_whale_harpoon", "L": "msh_khaayken_standing_shield"},
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(KHK_HEX, KHK_PATTERNS):
        set_body("mpfb_male")
        male_items = _build_khaayken_arms_for_sex("m")
        set_body("mpfb_female")
        female_items = _build_khaayken_arms_for_sex("f")

    people_entry = lib.merge_people_with_new_tiers(
        culture_id=CULTURE_ID,
        new_tier_weights=NEW_TIERS,
        new_tier_labels=NEW_LABELS,
        new_male_outfits=_new_outfits("m"),
        new_female_outfits=_new_outfits("f"),
        new_share_total=0.12,
    )
    lib.verify_props_and_outfits(CULTURE_ID, people_entry, male_items, female_items, REQUIRED_PROPS)

    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="khaayken",
    )


if __name__ == "__main__":
    main()
