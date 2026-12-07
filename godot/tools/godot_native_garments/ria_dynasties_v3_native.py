"""Godot-Native 1K PBR Wardrobe Builder v3 for Lower Ria & Upper Ria Dynasties.

Implements `ria_dynasties_garment_and_arms_scope.md`:
  - Shared Rian ethnicity (warm brown to deep dark brown `#7a4e34 .. #3b2215`)
  - Shared Southeast Asian x African aesthetic fusion:
      * Military: Mirror-gloss lacquered armor, upturned Saloy shoulder mantles,
        pleated chong kraben battle-trousers, knotted sashes, gilded war-masks,
        and Rank 1..4 wide-brimmed pinnacled helmets culminating in:
          - Lower Ria (Western Uktena Dynasty): 3D Sculpted 5-Headed Naga-Serpent Apex Helm
          - Upper Ria (Eastern Hongsa Dynasty): 3D Sculpted Arching Swan (Hamsa) Winged Apex Helm
      * Civilian / Noble / Ceremonial: Benin coral-bead & bronze-studded cuirasses,
        upward ivory-tooth collars, Royal Kente single-shoulder drapes + sun-disc pectorals,
        African Owa sculptural cowls, ochre geometric river-valley coats.
  - Twin-Dynasty Flourishes:
      * Lower Ria (`lower_ria`, 12 M+F tiers = 144 GLBs): Near Eastern tiraz sleeve-bands,
        draped turbans & under-helm wraps, crimson/ishtar-cobalt/teal lacquer & Owa weaves.
      * Upper Ria (`upper_ria`, 12 M+F tiers = 144 GLBs): Egyptian beaded usekh collars,
        striped nemes nape-cloths, Minoan 4-tiered flounced skirts, obsidian-black/mirror-gold/
        porphyry-silver lacquer & Royal Purple-Saffron-Emerald Kente weaves.
      * STRICT 0% FERROUS IRON LAW enforced on `compass_hills_lodestone_delver` & `pioneer_flux_technician`.

Outputs:
  - `godot/tools/godot_native_garments/out/lower_ria_v3_manifest.json`
  - `godot/tools/godot_native_garments/out/upper_ria_v3_manifest.json`
"""
from __future__ import annotations

import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"

for p in (str(HERE), str(CHAR_TOOLS)):
    if p not in sys.path:
        sys.path.insert(0, p)

from compiler import compile_godot_garment, register_palette, write_culture_manifest
import compiler as _compiler
from garments import core, paint as paint_mod
from garments.core import Part, set_body, spine_at
from garments.paint import P, B, PN, C
from garments.types.torso import torso_tube, stand_collar, band, cape
from garments.types.limbs import sleeves, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import crown_band, brim
from garments.types.accoutrements import rosette

import sculpted_hero_kit as shk
import sculpted_ria_kit as srk


# =============================================================================
# 1. PALETTE REGISTRATION (Lower Ria Near-Eastern/Cobalt-Crimson + Upper Ria Obsidian-Gold/Purple-Kente)
# =============================================================================
RIA_PALETTE_HEX: Dict[str, str] = {
    # Lower Ria (Vermilion-Crimson, Ishtar-Cobalt/Teal, Antique Gold, Owa Terracotta/Ochre, Benin Coral)
    "lri_vermilion_lac":   "#9E1E22",
    "lri_cobalt_lac":      "#163890",
    "lri_teal_glaze":      "#196B72",
    "lri_antique_gold":    "#D9A434",
    "lri_ivory_silk":      "#F0EAE0",
    "lri_owa_crimson":     "#A8282A",
    "lri_owa_charcoal":    "#2A2B30",
    "lri_owa_ochre":       "#C8822E",
    "lri_terracotta":      "#9E4C2C",
    "lri_benin_oxblood":   "#1D3866",
    "uri_benin_oxblood":   "#6E1C1A",
    "lri_coral_red":       "#D43428",
    "lri_ivory_tooth":     "#EDE4D0",
    "lri_amber_gem":       "#DF8218",
    "lri_turq_gem":        "#198F92",
    "lri_bronze_bell":     "#B87D38",
    "lri_dark_leather":    "#342218",
    # Upper Ria (Obsidian-Black, Mirror-Gold, Porphyry-Plum, Paktong-Silver, Royal Purple-Saffron Kente, Lapis/Malachite)
    "uri_obsidian_lac":    "#18181C",
    "uri_mirror_gold":     "#E5B83E",
    "uri_porphyry_lac":    "#981822",
    "uri_paktong_silver":  "#DCE2E8",
    "uri_kente_purple":    "#5A1A8A",
    "uri_kente_saffron":   "#E2A420",
    "uri_kente_emerald":   "#1A7A52",
    "uri_lapis_blue":      "#1B3E8C",
    "uri_malachite":       "#1E8A64",
    "uri_carnelian":       "#B82C24",
    "uri_dolomite_cream":  "#EDE6DA",
    "uri_tin_bronze":      "#BE8438",
    "uri_nephrite_jade":   "#287D5C",
    "uri_buckskin":        "#8B663E",
    "uri_indigo_slate":    "#3A3F5E",
    "uri_dark_leather":    "#2E1E1A",
}

RIA_EXTRA_FABRICS: Dict[str, Tuple[float, Dict[str, Any]]] = {
    "ceramic.glaze":           (0.22, {"rough": 0.16, "metal": 0.00, "cc": (0.88, 0.08), "detail": -1, "bevel": 0.0068}),
    "stone.nephrite":          (0.20, {"rough": 0.20, "metal": 0.00, "cc": (0.84, 0.09), "detail": -1, "bevel": 0.0062}),
    "metal.paktong.brushed":   (0.24, {"rough": 0.22, "metal": 0.94, "aniso": 0.35, "detail": 2, "bevel": 0.0064}),
}

register_palette(RIA_PALETTE_HEX)
for _fk, (_sc, _spec) in RIA_EXTRA_FABRICS.items():
    paint_mod.FABRIC[_fk] = _sc
    if hasattr(_compiler, "FABRIC_SPECS"):
        _compiler.FABRIC_SPECS[_fk] = _spec


# =============================================================================
# 2. PAINT HELPERS
# =============================================================================

def _bp(paint):
    return paint

def _p_lac(col: str, trim: str) -> Any:
    return P(col, 0.14, fabric="armor.lamellar.urushi", bands=[B("bottom", 0.0, 0.08, "stripe", trim, col)])

def _p_cloth(col: str, trim: str, fab: str = "cloth.silk") -> Any:
    return P(col, 0.16, fabric=fab, bands=[B("bottom", 0.0, 0.09, "stripe", trim, col)])

def _p_leather(col: str, trim: str = "lri_bronze_bell") -> Any:
    return P(col, 0.16, fabric="leather.tooled", bands=[B("bottom", 0.0, 0.07, "stripe", trim, col)])

def _p_metal(col: str, fab: str = "metal.gold") -> Any:
    return P(col, 0.14, fabric=fab)


# =============================================================================
# 3. TIER DEFINITIONS (12 Lower Ria + 12 Upper Ria)
# =============================================================================
LOWER_RIA_TIERS: List[Dict[str, Any]] = [
    {
        "id": "heartland_malqaf_citizen",
        "label": "Heartland Malqaf Mansion & Glazed-Souk Citizen",
        "weight": 0.14,
        "kind": "citizen_ochre",
        "hold": {},
    },
    {
        "id": "ria_sound_bluff_pilot",
        "label": "Ria Sound (+65m) Tsunami-Bluff Pilot & Warden",
        "weight": 0.10,
        "kind": "owa_pilot",
        "hold": {"R": "msh_lower_ria_daab", "L": "msh_lower_ria_curved_shield"},
    },
    {
        "id": "arcflow_veche_bell_smith",
        "label": "Arcflow Veche Republic Bell-Assembly Smith",
        "weight": 0.08,
        "kind": "bell_smith",
        "hold": {},
    },
    {
        "id": "amber_seal_bank_syndic",
        "label": "Court of the Amber Seal Bond & Bottomry Syndic",
        "weight": 0.08,
        "kind": "khalat_syndic",
        "hold": {"R": "msh_lower_ria_daab", "L": "msh_lower_ria_daab_scabbard"},
    },
    {
        "id": "river_shrine_herald",
        "label": "Lower Ria River-Shrine Coral & Sun-Disc Herald",
        "weight": 0.07,
        "kind": "ritual_herald",
        "hold": {"R": "ria_ceremonial_eben_blade"},
    },
    {
        "id": "lower_ria_court_noble",
        "label": "Lower Ria Court Noble (Owa & Near-Eastern Khalat)",
        "weight": 0.07,
        "kind": "court_noble_lower",
        "hold": {"L": "msh_lower_ria_daab_scabbard"},
    },
    {
        "id": "uktena_naga_river_archer",
        "label": "Lower Ria Uktena Riverine Archer (Rank 1 Helm)",
        "weight": 0.10,
        "kind": "mil_r1_archer",
        "hold": {"L": "msh_lower_ria_bow"},
    },
    {
        "id": "naga_collar_spear_levy",
        "label": "Lower Ria Coral-Studded Spear Levy (Rank 1-2 Helm)",
        "weight": 0.10,
        "kind": "mil_benin_levy",
        "hold": {"R": "msh_lower_ria_spear", "L": "msh_lower_ria_oval_shield"},
    },
    {
        "id": "krabi_buckler_barge_marine",
        "label": "Lower Ria Tiraz-Sleeved Barge Marine (Rank 2 Helm)",
        "weight": 0.08,
        "kind": "mil_r2_marine",
        "hold": {"R": "msh_lower_ria_krabi", "L": "msh_lower_ria_buckler_shield"},
    },
    {
        "id": "daab_round_prasat_guard",
        "label": "Heartland Prasat Masked Lacquer Guard (Rank 3 Helm)",
        "weight": 0.07,
        "kind": "mil_r3_masked_guard",
        "hold": {"R": "msh_lower_ria_daab", "L": "ria_wicker_gold_round_shield"},
    },
    {
        "id": "ishtar_tower_shield_warden",
        "label": "Strategion Ishtar-Cobalt Phalanx Warden (Rank 3 Helm)",
        "weight": 0.06,
        "kind": "mil_r3_ishtar",
        "hold": {"R": "msh_lower_ria_krabi", "L": "msh_lower_ria_tower_shield"},
    },
    {
        "id": "royal_ngao_palace_champion",
        "label": "Lower Ria Supreme Naga-Crested General (Rank 4 Apex)",
        "weight": 0.05,
        "kind": "mil_r4_naga_apex",
        "hold": {"R": "msh_lower_ria_ngao_polearm", "both": True},
    },
]

UPPER_RIA_TIERS: List[Dict[str, Any]] = [
    {
        "id": "springhollows_boatlift_tender",
        "label": "Springhollows Karst Boat-Lift Tender (Usekh & Linen)",
        "weight": 0.12,
        "kind": "upper_linen_worker",
        "hold": {},
    },
    {
        "id": "compass_hills_lodestone_delver",
        "label": "Compass Hills Non-Ferrous Tin-Bronze Lodestone Delver",
        "weight": 0.09,
        "kind": "nonferrous_delver",
        "non_ferrous": True,
        "hold": {},
    },
    {
        "id": "weeping_fort_sap_breaker",
        "label": "Weeping Fort Sap-Breaker & Studded-Leather Chemist",
        "weight": 0.08,
        "kind": "sap_breaker",
        "hold": {"R": "msh_upper_ria_short_sword"},
    },
    {
        "id": "pioneer_flux_technician",
        "label": "Society of the Needle Non-Ferrous 85mT Flux Technician",
        "weight": 0.08,
        "kind": "nonferrous_pioneer",
        "non_ferrous": True,
        "hold": {"R": "msh_upper_ria_staff", "both": True},
    },
    {
        "id": "upper_ria_kente_courtier",
        "label": "Upper Ria Royal Kente & Minoan-Flounce Courtier",
        "weight": 0.08,
        "kind": "kente_minoan_court",
        "hold": {},
    },
    {
        "id": "benin_leopard_warden",
        "label": "Upper Ria Coral-Bead & Ivory-Tooth Temple Warden",
        "weight": 0.07,
        "kind": "benin_coral_warden",
        "hold": {"R": "msh_upper_ria_spear"},
    },
    {
        "id": "hongsa_stirrup_arbalester",
        "label": "Upper Ria Sukhothai Black-Gold Arquebusier (Rank 2 Helm)",
        "weight": 0.10,
        "kind": "upper_r2_gunner",
        "hold": {"R": "ria_triple_barrel_arquebus", "both": True},
    },
    {
        "id": "prang_crimson_lance_guard",
        "label": "Upper Ria Porphyry-Gold Prang Lance Guard (Rank 2 Helm)",
        "weight": 0.09,
        "kind": "upper_r2_lance",
        "hold": {"R": "msh_upper_ria_spear", "L": "msh_upper_ria_curved_shield"},
    },
    {
        "id": "silver_hongsa_buckler_duelist",
        "label": "Upper Ria Sukhothai Obsidian-Gold Duelist (Rank 3 Helm)",
        "weight": 0.08,
        "kind": "upper_r3_sukhothai",
        "hold": {"R": "msh_upper_ria_short_sword", "L": "msh_upper_ria_buckler_shield"},
    },
    {
        "id": "preah_khan_oval_champion",
        "label": "Upper Ria Polychrome Masked Palace Champion (Rank 3 Helm)",
        "weight": 0.08,
        "kind": "upper_r3_masked",
        "hold": {"R": "msh_upper_ria_khmer_sword", "L": "ria_polychrome_tiger_shield"},
    },
    {
        "id": "silver_swan_barge_captain",
        "label": "Upper Ria Paktong-Silver Barge Captain (Rank 3-4 Helm)",
        "weight": 0.07,
        "kind": "upper_r3_paktong",
        "hold": {"R": "msh_upper_ria_khmer_sword", "L": "msh_upper_ria_scabbard"},
    },
    {
        "id": "akwala_liwayi_prang_archon",
        "label": "Upper Ria Supreme Swan-Crested Archon (Rank 4 Apex)",
        "weight": 0.06,
        "kind": "upper_r4_swan_apex",
        "hold": {"R": "msh_upper_ria_staff", "both": True},
    },
]


# =============================================================================
# 4. BUILDERS PER TIER KIND (All 6 Slots, Strict Sleeves & Cloth Contracts)
# =============================================================================
def _build_tier_slots(dynasty: str, tier: Dict[str, Any], sex: str, pfx: str) -> Dict[str, Tuple[List[Part], Dict[str, Any]]]:
    """Return dict of slot -> (parts, compile_kwargs)."""
    kind = tier["kind"]
    is_f = (sex == "female")
    slots: Dict[str, Tuple[List[Part], Dict[str, Any]]] = {}

    # Shared paints by dynasty
    if dynasty == "lower":
        p_lac_a = _p_lac("lri_vermilion_lac", "lri_antique_gold")
        p_lac_b = _p_lac("lri_cobalt_lac", "lri_antique_gold")
        p_teal  = _p_lac("lri_teal_glaze", "lri_antique_gold")
        p_gold  = _p_metal("lri_antique_gold", "metal.gold")
        p_bronze = _p_metal("lri_bronze_bell", "metal.bronze")
        p_silk  = _p_cloth("lri_ivory_silk", "lri_antique_gold", "cloth.silk")
        p_owa   = _p_cloth("lri_owa_crimson", "lri_owa_ochre", "cloth.wool")
        p_ochre = _p_cloth("lri_owa_ochre", "lri_terracotta", "cloth.linen")
        p_dark  = _p_cloth("lri_owa_charcoal", "lri_antique_gold", "cloth.linen")
        p_oxb   = _p_leather("lri_benin_oxblood", "lri_bronze_bell")
        p_coral = P("lri_coral_red", 0.14, fabric="ceramic.glaze")
        p_ivory = P("lri_ivory_tooth", 0.14, fabric="bone")
        p_gem   = P("lri_turq_gem", 0.14, fabric="ceramic.glaze")
        p_boot  = _p_leather("lri_dark_leather", "lri_antique_gold")
    else:
        p_lac_a = _p_lac("uri_obsidian_lac", "uri_mirror_gold")
        p_lac_b = _p_lac("uri_porphyry_lac", "uri_mirror_gold")
        p_teal  = _p_metal("uri_paktong_silver", "metal.paktong.brushed")
        p_gold  = _p_metal("uri_mirror_gold", "metal.gold")
        p_bronze = _p_metal("uri_tin_bronze", "metal.bronze")
        p_silk  = _p_cloth("uri_dolomite_cream", "uri_mirror_gold", "cloth.silk")
        p_owa   = _p_cloth("uri_kente_purple", "uri_kente_saffron", "cloth.silk")
        p_ochre = _p_cloth("uri_buckskin", "uri_tin_bronze", "leather.suede")
        p_dark  = _p_cloth("uri_indigo_slate", "uri_mirror_gold", "cloth.linen")
        p_oxb   = _p_leather("uri_benin_oxblood", "uri_tin_bronze")
        p_coral = P("lri_coral_red", 0.14, fabric="ceramic.glaze")
        p_ivory = P("lri_ivory_tooth", 0.14, fabric="bone")
        p_gem   = P("uri_nephrite_jade", 0.14, fabric="stone.nephrite")
        p_lapis = P("uri_lapis_blue", 0.14, fabric="ceramic.glaze")
        p_carn  = P("uri_carnelian", 0.14, fabric="ceramic.glaze")
        p_emr   = P("uri_kente_emerald", 0.14, fabric="cloth.silk")
        p_boot  = _p_leather("uri_dark_leather", "uri_mirror_gold")

    # ---- LOWER RIA KINDS ----
    if kind == "citizen_ochre":
        # Warm ochre geometric river-valley tunic + striped waist sash + ballooned trousers
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_ochre),
            *sleeves("slv", "elbow", 0.016, p_ochre),
            *srk.chong_kraben_sash_apron("sash", p_owa, p_gold, z_hem=core.KNEE + 0.04),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = ([], {})
        slots["head"] = (shk.draped_turban("turb", p_ochre, p_owa, p_gold, p_gem, width_scale=0.92, height_scale=0.88), {})
        slots["back"] = ([], {})

    elif kind == "owa_pilot":
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.020, p_lac_b),
            *sleeves("slv", "elbow", 0.018, p_teal),
            *srk.owa_sculptural_cowl("cowl", p_teal, p_gold, p_gold),
            *srk.chong_kraben_sash_apron("sash", p_silk, p_gold, z_hem=core.KNEE + 0.06),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_boot), _bp(p_boot)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 1, "lower", p_teal, p_gold, p_owa, p_dark), {})
        slots["back"] = ([], {})

    elif kind == "bell_smith":
        t_parts = [
            torso_tube("apron", core.TOP - 0.02, core.CROTCH + 0.04, 0.022, p_oxb),
            *sleeves("slv", "elbow", 0.016, p_ochre),
            band("belt", core.WAIST - 0.03, core.WAIST + 0.03, 0.06, 0.028, p_bronze),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_oxb), _bp(p_oxb)), {})
        slots["head"] = ([crown_band("band", p_owa)], {})
        slots["back"] = ([], {})

    elif kind == "khalat_syndic":
        # Near Eastern open-front khalat coat + draped silk turban + amber brooch
        t_parts = [
            torso_tube("under", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_silk),
            *sleeves("slv", "wrist", 0.018, p_lac_b),
            shk.open_split_coat("khalat", core.WAIST + 0.04, core.ANKLE + 0.08, 0.026, p_lac_b, front_gap_rad=0.46),
            *srk.owa_sculptural_cowl("cowl", p_teal, p_gold, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_boot), _bp(p_boot)), {})
        slots["head"] = (shk.draped_turban("turb", p_lac_b, p_teal, p_gold, P("lri_amber_gem", 0.14, fabric="ceramic.glaze")), {})
        slots["back"] = ([cape("cape", core.KNEE - 0.06, p_teal)], {})

    elif kind == "ritual_herald":
        # Bare-shoulder African ritual herald: asymmetric wrap + coral choker + sun-disc pectoral
        t_parts = [
            *srk.kente_single_shoulder_drape("herald", p_owa, p_gold, p_coral),
            *srk.benin_coral_cuirass_addons("coral", p_coral, p_ivory, p_bronze),
        ]
        slots["torso"] = (t_parts, {"open_torso": True})
        slots["legs"] = ([
            *trousers("under_tr", p_dark, ease=0.016),
            *srk.chong_kraben_sash_apron("kilt", p_ochre, p_gold, z_hem=core.KNEE - 0.02),
        ], {})
        slots["feet"] = (boots("sandal", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = ([], {})
        slots["head"] = ([crown_band("crown", p_gold)], {})
        slots["back"] = ([], {})

    elif kind == "court_noble_lower":
        # Flared turquoise-teal, cobalt & gold Near Eastern ceremonial court coat/gown
        t_parts = [
            torso_tube("bodice", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_teal),
            *sleeves("slv", "wrist", 0.020, p_teal),
            *srk.saloy_winged_mantle("mantle", p_lac_b, p_gold, tiers=1),
            *([shk.open_split_coat("coat", core.WAIST + 0.04, core.ANKLE + 0.05, 0.028, p_lac_b, front_gap_rad=0.46, flare_bot=0.055)] if not is_f else shk.sweeping_bell_gown("gown", core.WAIST + 0.02, core.ANKLE + 0.04, 0.024, p_teal, p_silk)),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = ([], {})
        slots["head"] = (shk.draped_turban("turb", p_teal, p_lac_b, p_gold, p_gem, width_scale=1.05, height_scale=1.10), {})
        slots["back"] = ([cape("cape", core.ANKLE + 0.14, p_lac_b)], {})

    elif kind == "mil_r1_archer":
        t_parts = [
            torso_tube("vest", core.TOP - 0.02, core.CROTCH + 0.04, 0.022, p_lac_b),
            *sleeves("slv", "wrist", 0.016, p_teal),
            *srk.chong_kraben_sash_apron("sash", p_silk, p_gold, z_hem=core.KNEE + 0.04),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_boot), _bp(p_boot)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 1, "lower", p_lac_b, p_gold, p_owa, p_dark), {})
        slots["back"] = ([], {})

    elif kind == "mil_benin_levy":
        # Benin bronze-studded oxblood cuirass + upward ivory-tooth collar + Rank 1-2 brimmed helm
        t_parts = [
            torso_tube("cuirass", core.TOP - 0.02, core.CROTCH + 0.04, 0.024, p_oxb),
            *sleeves("slv", "wrist", 0.018, p_oxb),
            *srk.benin_coral_cuirass_addons("benin", p_coral, p_ivory, p_bronze),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = ([
            *trousers("tr", p_silk, ease=0.018, bag=0.014),
            *srk.chong_kraben_sash_apron("wrap", p_silk, p_bronze, z_hem=core.KNEE - 0.02),
        ], {})
        slots["feet"] = (boots("greave", _bp(p_oxb), _bp(p_oxb), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_oxb), _bp(p_oxb)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 2, "lower", p_lac_b, p_gold, p_gem, p_teal), {})
        slots["back"] = ([], {})

    elif kind == "mil_r2_marine":
        t_parts = [
            torso_tube("brig", core.TOP - 0.02, core.CROTCH + 0.04, 0.024, p_teal),
            *sleeves("slv", "wrist", 0.018, p_lac_b),
            *srk.saloy_winged_mantle("saloy", p_teal, p_gold, tiers=1),
            *srk.chong_kraben_sash_apron("sash", p_silk, p_gold, z_hem=core.KNEE + 0.02),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_b), _bp(p_lac_b), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_lac_b), _bp(p_lac_b)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 2, "lower", p_teal, p_gold, p_lac_b, p_silk), {})
        slots["back"] = ([], {})

    elif kind == "mil_r3_masked_guard":
        # Teal-cobalt-gold masked Prasat guard (matches Lower Ria blue/teal/gold shields!)
        t_parts = [
            torso_tube("cuirass", core.TOP - 0.02, core.CROTCH + 0.04, 0.026, p_teal),
            *sleeves("slv", "wrist", 0.019, p_lac_b),
            *srk.saloy_winged_mantle("saloy", p_lac_b, p_gold, tiers=2),
            shk.open_split_coat("tassets", core.WAIST + 0.02, core.KNEE - 0.08, 0.028, p_teal, front_gap_rad=0.44, flare_bot=0.055),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_b), _bp(p_lac_b), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_gold), _bp(p_gold)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 3, "lower", p_lac_b, p_gold, p_teal, p_teal, masked=True), {})
        slots["back"] = ([cape("cape", core.KNEE - 0.08, p_lac_b)], {})

    elif kind == "mil_r3_ishtar":
        t_parts = [
            torso_tube("cuirass", core.TOP - 0.02, core.CROTCH + 0.04, 0.028, p_lac_b),
            *sleeves("slv", "wrist", 0.020, p_lac_b),
            *srk.saloy_winged_mantle("saloy", p_lac_b, p_gold, tiers=2),
            shk.open_split_coat("tassets", core.WAIST + 0.02, core.KNEE - 0.05, 0.030, p_lac_b, front_gap_rad=0.44, flare_bot=0.055),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_b), _bp(p_lac_b), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_gold), _bp(p_gold)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 3, "lower", p_lac_b, p_gold, p_gem, p_silk, masked=False), {})
        slots["back"] = ([cape("cape", core.KNEE - 0.10, p_lac_b)], {})

    elif kind == "mil_r4_naga_apex":
        # SUPREME LOWER RIA GENERAL: Ishtar-Cobalt, Teal & Gold + Rank 4 3D Naga-Serpent Apex Helm!
        t_parts = [
            torso_tube("imperial", core.TOP - 0.02, core.CROTCH + 0.04, 0.028, p_lac_b),
            *sleeves("slv", "wrist", 0.020, p_teal),
            *srk.saloy_winged_mantle("saloy", p_lac_b, p_gold, tiers=3),
            shk.open_split_coat("tassets", core.WAIST + 0.02, core.KNEE - 0.10, 0.030, p_lac_b, front_gap_rad=0.44, flare_bot=0.055),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_teal, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_b), _bp(p_lac_b), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_gold), _bp(p_gold)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 4, "lower", p_lac_b, p_gold, p_gem, p_teal, masked=False), {})
        slots["back"] = ([cape("cape", core.ANKLE + 0.16, p_teal)], {})

    # ---- UPPER RIA KINDS ----
    elif kind == "upper_linen_worker":
        # Egyptian pleated dolomite-linen + broad beaded usekh collar
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_silk),
            *sleeves("slv", "elbow", 0.015, p_silk),
            *srk.egyptian_usekh_collar("usekh", p_gold, p_lac_a, p_silk),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_silk, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("sandal", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = ([], {})
        slots["head"] = ([crown_band("kerchief", p_lapis)], {})
        slots["back"] = ([], {})

    elif kind == "nonferrous_delver":
        # STRICT 0% FERROUS IRON: tin-bronze + nephrite jade + ochre buckskin
        t_parts = [
            torso_tube("coat", core.TOP - 0.02, core.CROTCH + 0.04, 0.022, p_ochre),
            *sleeves("slv", "wrist", 0.018, p_ochre),
            band("belt", core.WAIST - 0.03, core.WAIST + 0.03, 0.06, 0.028, p_bronze),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_ochre, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_ochre), _bp(p_ochre)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 1, "upper", p_bronze, p_bronze, p_gem, p_silk), {})
        slots["back"] = ([], {})

    elif kind == "sap_breaker":
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.020, p_ochre),
            *sleeves("slv", "wrist", 0.017, p_dark),
            band("belt", core.WAIST - 0.03, core.WAIST + 0.03, 0.06, 0.026, p_bronze),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_oxb), _bp(p_oxb)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 1, "upper", p_ochre, p_bronze, p_gem, p_silk), {})
        slots["back"] = ([], {})

    elif kind == "nonferrous_pioneer":
        # STRICT 0% FERROUS IRON: cream silk + tin-bronze + nephrite jade + Minoan belt + usekh
        t_parts = [
            torso_tube("robe", core.TOP - 0.02, core.CROTCH + 0.04, 0.020, p_silk),
            *sleeves("slv", "wrist", 0.018, p_lac_b),
            *srk.egyptian_usekh_collar("usekh", p_bronze, p_gem, p_carn),
            shk.open_split_coat("coat", core.WAIST + 0.03, core.ANKLE + 0.08, 0.026, p_silk, front_gap_rad=0.42),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("bt", _bp(p_boot), _bp(p_boot), top=0.28), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_bronze), _bp(p_bronze)), {})
        slots["head"] = ([crown_band("circlet", p_gem)], {})
        slots["back"] = ([cape("cape", core.KNEE - 0.05, p_lac_b)], {})

    elif kind == "kente_minoan_court":
        # Royal Purple-Saffron-Emerald Kente single-shoulder drape (M) / Minoan 4-tiered flounced skirt (F)
        if is_f:
            t_parts = [
                torso_tube("bolero", core.TOP - 0.02, core.WAIST + 0.03, 0.018, p_owa),
                *sleeves("slv", "elbow", 0.016, p_owa),
                *srk.egyptian_usekh_collar("usekh", p_gold, p_lapis, p_emr),
            ]
            slots["torso"] = (t_parts, {})
            slots["legs"] = ([
                *trousers("under", p_dark, ease=0.014),
                *srk.minoan_flounced_skirt("flounce", core.WAIST + 0.02, core.ANKLE + 0.04, p_owa, p_gold, p_emr),
            ], {})
        else:
            t_parts = [
                *srk.kente_single_shoulder_drape("kente", p_owa, p_gold, p_emr),
            ]
            slots["torso"] = (t_parts, {"open_torso": True})
            slots["legs"] = ([
                *trousers("under", p_dark, ease=0.016),
                *shk.sweeping_bell_gown("wrap", core.WAIST + 0.02, core.ANKLE + 0.05, 0.022, p_owa, p_emr),
            ], {})
        slots["feet"] = (boots("sandal", _bp(p_gold), _bp(p_gold), top=0.28), {})
        slots["gloves"] = ([], {})
        slots["head"] = ([crown_band("diadem", p_gold)], {})
        slots["back"] = ([], {})

    elif kind == "benin_coral_warden":
        # Benin coral-bead & ivory-tooth temple warden (ref #12!)
        t_parts = [
            torso_tube("harness", core.TOP - 0.02, core.CROTCH + 0.04, 0.022, p_oxb),
            *srk.benin_coral_cuirass_addons("coral", p_coral, p_ivory, p_bronze),
        ]
        slots["torso"] = (t_parts, {"open_torso": True})
        slots["legs"] = ([
            *trousers("under", p_dark, ease=0.016),
            *srk.chong_kraben_sash_apron("kilt", p_oxb, p_bronze, z_hem=core.KNEE),
        ], {})
        slots["feet"] = (boots("anklet", _bp(p_bronze), _bp(p_bronze), top=0.28), {})
        slots["gloves"] = ([], {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("cap", 1, "upper", p_coral, p_gold, p_bronze, p_oxb), {})
        slots["back"] = ([], {})

    elif kind == "upper_r2_gunner":
        # Sukhothai black-gold arquebusier (refs #2 & #7!) + Rank 2 pinnacled helm + nemes nape
        t_parts = [
            torso_tube("brig", core.TOP - 0.02, core.CROTCH + 0.04, 0.024, p_lac_a),
            *sleeves("slv", "wrist", 0.018, p_lac_a),
            *srk.saloy_winged_mantle("saloy", p_lac_a, p_gold, tiers=1),
            *srk.chong_kraben_sash_apron("sash", p_lac_b, p_gold, z_hem=core.KNEE + 0.02),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_lac_b, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_a), _bp(p_lac_a), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_lac_a), _bp(p_lac_a)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 2, "upper", p_lac_a, p_gold, p_lac_b, p_silk), {})
        slots["back"] = ([], {})

    elif kind == "upper_r2_lance":
        t_parts = [
            torso_tube("cuirass", core.TOP - 0.02, core.CROTCH + 0.04, 0.024, p_lac_b),
            *sleeves("slv", "wrist", 0.018, p_lac_b),
            *srk.egyptian_usekh_collar("usekh", p_gold, p_lac_a, p_silk),
            *srk.saloy_winged_mantle("saloy", p_lac_b, p_gold, tiers=1),
            *srk.chong_kraben_sash_apron("sash", p_silk, p_gold, z_hem=core.KNEE + 0.02),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_b), _bp(p_lac_b), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_gold), _bp(p_gold)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 2, "upper", p_lac_b, p_gold, p_teal, p_silk), {})
        slots["back"] = ([], {})

    elif kind == "upper_r3_sukhothai":
        # Sukhothai obsidian-black & mirror-gold articulated lamellar duelist (ref #2!)
        t_parts = [
            torso_tube("cuirass", core.TOP - 0.02, core.CROTCH + 0.04, 0.026, p_lac_a),
            *sleeves("slv", "wrist", 0.019, p_lac_a),
            *srk.saloy_winged_mantle("saloy", p_lac_a, p_gold, tiers=2),
            shk.open_split_coat("tassets", core.WAIST + 0.02, core.KNEE - 0.06, 0.028, p_lac_a, front_gap_rad=0.46, flare_bot=0.055),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_lac_b, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_a), _bp(p_lac_a), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_lac_a), _bp(p_lac_a)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 3, "upper", p_lac_a, p_gold, p_lac_b, p_silk, masked=False), {})
        slots["back"] = ([], {})

    elif kind == "upper_r3_masked":
        # Polychrome lacquered masked palace champion (refs #5 & #10!)
        t_parts = [
            torso_tube("cuirass", core.TOP - 0.02, core.CROTCH + 0.04, 0.026, p_lac_b),
            *sleeves("slv", "wrist", 0.019, p_lac_a),
            *srk.saloy_winged_mantle("saloy", p_lac_b, p_gold, tiers=2),
            shk.open_split_coat("tassets", core.WAIST + 0.02, core.KNEE - 0.08, 0.028, p_lac_a, front_gap_rad=0.44, flare_bot=0.055),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_lac_a), _bp(p_lac_a), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_gold), _bp(p_gold)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 3, "upper", p_lac_b, p_gold, p_silk, p_lac_a, masked=True), {})
        slots["back"] = ([cape("cape", core.KNEE - 0.08, p_lac_b)], {})

    elif kind == "upper_r3_paktong":
        # Brushed paktong-silver & porphyry-plum barge captain
        t_parts = [
            torso_tube("cuirass", core.TOP - 0.02, core.CROTCH + 0.04, 0.026, p_teal),
            *sleeves("slv", "wrist", 0.019, p_lac_b),
            *srk.saloy_winged_mantle("saloy", p_teal, p_gold, tiers=2),
            shk.open_split_coat("tassets", core.WAIST + 0.02, core.KNEE - 0.08, 0.028, p_lac_b, front_gap_rad=0.44, flare_bot=0.055),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_dark, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_teal), _bp(p_teal), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_teal), _bp(p_teal)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 3, "upper", p_lac_b, p_gold, p_teal, p_silk, masked=False), {})
        slots["back"] = ([cape("cape", core.ANKLE + 0.14, p_lac_b)], {})

    elif kind == "upper_r4_swan_apex":
        # SUPREME UPPER RIA ARCHON: Full hammered-gold & obsidian scale + Rank 4 3D Sculpted Swan (Hamsa) Apex Helm!
        t_parts = [
            torso_tube("imperial", core.TOP - 0.02, core.CROTCH + 0.04, 0.028, p_gold),
            *sleeves("slv", "wrist", 0.020, p_lac_a),
            *srk.saloy_winged_mantle("saloy", p_gold, p_teal, tiers=3),
            *srk.egyptian_usekh_collar("usekh", p_gold, p_lac_b, p_silk),
            shk.open_split_coat("tassets", core.WAIST + 0.02, core.ANKLE + 0.08, 0.030, p_gold, front_gap_rad=0.44, flare_bot=0.055),
            band("waist_sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_lac_a, ease=0.018, bag=0.014), {})
        slots["feet"] = (boots("greave", _bp(p_gold), _bp(p_gold), top=0.72), {})
        slots["gloves"] = (full_gloves("glv", _bp(p_gold), _bp(p_gold)), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("helm", 4, "upper", p_lac_a, p_gold, p_teal, p_lac_b, masked=False), {})
        slots["back"] = ([cape("cape", core.ANKLE + 0.14, p_gold)], {})

    # Strict 0% ferrous iron assertion for non-ferrous tiers
    if tier.get("non_ferrous"):
        for sl, (pts, _) in slots.items():
            for pt in pts:
                s = repr(pt.paint).lower()
                assert "iron" not in s and "steel" not in s, f"FERROUS VIOLATION on {tier['id']}.{sl}: {s}"

    return slots


def build_dynasty(dynasty: str) -> None:
    is_lower = (dynasty == "lower")
    culture_id = "lower_ria" if is_lower else "upper_ria"
    pfx = "lri3" if is_lower else "uri3"
    tiers = LOWER_RIA_TIERS if is_lower else UPPER_RIA_TIERS
    out_manifest = HERE / "out" / f"{culture_id}_v3_manifest.json"

    t0 = time.time()
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Dict[str, Any]]] = {"male": {}, "female": {}}
    compiled_count = 0

    for sex, body_id in (("male", "mpfb_male"), ("female", "mpfb_female")):
        set_body(body_id)
        sx = "m" if sex == "male" else "f"
        target_list = male_items if sex == "male" else female_items
        for tier in tiers:
            tid = tier["id"]
            slots = _build_tier_slots(dynasty, tier, sex, pfx)
            outfit_rec: Dict[str, Any] = {}
            if tier.get("hold"):
                outfit_rec["hold"] = dict(tier["hold"])
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                pts, kw = slots.get(sl, ([], {}))
                if not pts:
                    continue
                gid = f"{pfx}_{sx}_{tid}_{sl}"
                if sl == "legs" and "legged" not in kw:
                    kw = dict(kw, legged=True)
                entry = compile_godot_garment(
                    gid=gid,
                    label=f"{tier['label']} ({sl})",
                    slot=sl,
                    parts=pts,
                    culture=culture_id,
                    **kw,
                )
                target_list.append(entry)
                outfit_rec[sl] = gid
                compiled_count += 1
            outfits[sex][tid] = outfit_rec

    people_entry: Dict[str, Any] = {
        "id": culture_id,
        "name": "Lower Ria · Western Uktena Dynasty" if is_lower else "Upper Ria · Eastern Hongsa Dynasty",
        "godot_native": True,
        "skin": ["#7d5035", "#684029", "#52311f", "#3d2316"] if is_lower else ["#7a4e34", "#653e28", "#4f2f1e", "#3b2215"],
        "hair": ["#110e0d", "#1b1512", "#281e18", "#38281e", "#4a3324", "#5c3119"] if is_lower else ["#110e0d", "#1b1512", "#281e18", "#38281e", "#4a3324"],
        "beard": 0.80,
        "styles": {
            "male": [
                "hair_cm_07_full_dread_braid_curtain",
                "hair_ea_06_full_cornrow_braid_locks",
                "hair_s5_01_high_scholar_topknot",
                "hair_s5_02_compact_martial_bun",
                "hair_meso_04_stepped_three_tier_male",
                "hair_s1_05_fillet_ringlets",
                "hair_s1_08_half_up_crown_braids",
                "hair_s3_03_shoulder_bell_waves",
            ],
            "female": [
                "hair_f3_01_high_coiled_top_bun",
                "hair_f3_08_sleek_high_pillbox_bun",
                "hair_cf_08_multi_braid_low_rosette",
                "hair_f5_05_quad_braid_flowing_waves",
                "hair_f5_03_crown_braid_temple_plaits",
                "hair_meso_06_stepped_three_tier_female",
                "hair_f2_09_braided_diadem_waves",
                "hair_f5_01_sculpted_shoulder_curls",
            ],
        },
        "tiers": [[t["id"], t["weight"]] for t in tiers],
        "tier_labels": {t["id"]: t["label"] for t in tiers},
        "outfits": outfits,
    }

    out_path = write_culture_manifest(
        culture_id,
        people_entry,
        male_items,
        female_items,
        [],
        time.time() - t0,
        manifest_stem=f"{culture_id}_v3_manifest",
    )
    print(f"[{culture_id}] Compiled {compiled_count} GLBs across {len(tiers)} M+F tiers in {time.time() - t0:.1f}s -> {out_path}")


if __name__ == "__main__":
    build_dynasty("lower")
    build_dynasty("upper")
