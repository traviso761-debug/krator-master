"""Godot-Native 1K PBR Civilian Wardrobe Expansion for Lower Ria & Upper Ria Dynasties.

Adds 12 pure-civilian M+F tiers (6 Lower Ria + 6 Upper Ria, ZERO weapons in hand) inspired
directly by the African Owa, Warm Ochre River-Valley Coats, Royal Kente, SE Asian chong kraben,
Near Eastern (Lower Ria), and Egyptian/Minoan (Upper Ria) reference sheets:

Lower Ria (+6 civilian tiers):
  1. `lri_souk_silk_weaver`      — Owa B-style wide-sleeve crimson/teal poncho-mantle + standing cowl + wrap-skirt
  2. `lri_barge_porter_laborer`  — Everyday dock worker: ochre linen shirt, knotted indigo trousers, woven sun-hat
  3. `lri_malqaf_spice_merchant` — Terracotta/ivory V-neck tunic, wide crimson sash, flared ochre coat, draped turban
  4. `lri_glazed_tile_potter`    — Heartland ceramicist: cobalt/ochre apron-tunic, woven head-wrap, linen trousers
  5. `lri_canal_musician_dancer` — Festive Owa A-style sunburst shoulder mantle, crimson scarf, patterned trousers, headband
  6. `lri_shrine_scribe_hooded`  — Owa C-style tall architectural crimson/teal cowl-hood, gold disc necklace, open coat

Upper Ria (+6 civilian tiers):
  7. `uri_dolomite_quarry_mason` — Everyday karst worker: breathable cream linen tunic, pleated kilt-trousers, brow-band
  8. `uri_kente_silk_dyer`       — Saffron/emerald geometric-striped tunic, burgundy waist-sash, indigo headscarf
  9. `uri_minoan_terrace_lady`   — Minoan 4-tiered flounced lapis/malachite/saffron skirt, gold belt, bolero, usekh collar
 10. `uri_agbada_river_elder`    — Sweeping tiered wide-winged ochre-and-purple agbada robe over striped trousers, diadem
 11. `uri_karst_herbalist_healer`— Cream-and-malachite open flared linen coat, turquoise usekh collar, wide sun-hat
 12. `uri_palace_barge_steward`  — Tailored purple-and-ivory kente tunic, gold usekh trim, cream trousers, lapis nemes band

Outputs isolated patch manifests:
  - `out/lower_ria_civilians_manifest.json`
  - `out/upper_ria_civilians_manifest.json`
"""
from __future__ import annotations

import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"

for p in (str(HERE), str(CHAR_TOOLS)):
    if p not in sys.path:
        sys.path.insert(0, p)

import compiler as _compiler
from compiler import compile_godot_garment, register_palette, write_culture_manifest
from garments import core, paint as paint_mod
from garments.core import Part, set_body
from garments.paint import P, B
from garments.types.torso import torso_tube, band, cape
from garments.types.limbs import sleeves, trousers
from garments.types.footwear import boots
from garments.types.headgear import crown_band

import sculpted_hero_kit as shk
import sculpted_ria_kit as srk


CIV_PALETTE_HEX: Dict[str, str] = {
    # Lower Ria civilian palette (Owa crimson/teal, ochre/terracotta, cobalt, ivory, antique gold)
    "lrc_ochre":       "#C8822E",
    "lrc_terracotta":  "#9E4C2C",
    "lrc_ivory":       "#F0EAE0",
    "lrc_owa_crimson": "#A8282A",
    "lrc_owa_teal":    "#196B72",
    "lrc_cobalt":      "#1D46A8",
    "lrc_charcoal":    "#2A2B30",
    "lrc_indigo":      "#263458",
    "lrc_gold":        "#D9A434",
    "lrc_amber":       "#DF8218",
    "lrc_straw":       "#C8A86A",
    "lrc_leather":     "#4A2E1E",
    # Upper Ria civilian palette (dolomite cream, saffron, emerald, royal purple, lapis, malachite, carnelian)
    "urc_cream":       "#EDE6DA",
    "urc_saffron":     "#E2A420",
    "urc_emerald":     "#1A7A52",
    "urc_purple":      "#5A1A8A",
    "urc_burgundy":    "#781E2E",
    "urc_lapis":       "#1B3E8C",
    "urc_malachite":   "#1E8A64",
    "urc_carnelian":   "#B82C24",
    "urc_ochre":       "#B87628",
    "urc_slate":       "#3A3F5E",
    "urc_gold":        "#E5B83E",
    "urc_leather":     "#42281C",
}

CIV_EXTRA_FABRICS: Dict[str, Tuple[float, Dict[str, Any]]] = {
    "ceramic.glaze": (0.22, {"rough": 0.16, "metal": 0.00, "cc": (0.88, 0.08), "detail": -1, "bevel": 0.0068}),
}

register_palette(CIV_PALETTE_HEX)
for _fk, (_sc, _spec) in CIV_EXTRA_FABRICS.items():
    paint_mod.FABRIC[_fk] = _sc
    if hasattr(_compiler, "FABRIC_SPECS"):
        _compiler.FABRIC_SPECS[_fk] = _spec


def _pc(col: str, trim: str, fab: str = "cloth.linen") -> Any:
    return P(col, 0.15, fabric=fab, bands=[B("bottom", 0.0, 0.09, "stripe", trim, col)])


LOWER_CIV_TIERS: List[Dict[str, Any]] = [
    {"id": "lri_souk_silk_weaver",      "label": "Lower Ria Souk Silk-Weaver (Owa Poncho & Cowl)",         "weight": 0.08, "kind": "lri_owa_weaver"},
    {"id": "lri_barge_porter_laborer",  "label": "Lower Ria Canal Barge-Porter & Dock Laborer",            "weight": 0.10, "kind": "lri_porter"},
    {"id": "lri_malqaf_spice_merchant", "label": "Heartland Malqaf Spice & Silk Merchant",                 "weight": 0.08, "kind": "lri_merchant"},
    {"id": "lri_glazed_tile_potter",    "label": "Heartland Glazed-Tile Potter & Ceramicist",              "weight": 0.08, "kind": "lri_potter"},
    {"id": "lri_canal_musician_dancer", "label": "Lower Ria River-Festival Musician & Dancer (Owa)",       "weight": 0.06, "kind": "lri_musician"},
    {"id": "lri_shrine_scribe_hooded",  "label": "Lower Ria Glazed-Shrine Scribe & Ledger-Keeper",         "weight": 0.06, "kind": "lri_scribe"},
]

UPPER_CIV_TIERS: List[Dict[str, Any]] = [
    {"id": "uri_dolomite_quarry_mason",  "label": "Upper Ria Karst Dolomite-Quarry Mason & Worker",        "weight": 0.10, "kind": "uri_mason"},
    {"id": "uri_kente_silk_dyer",        "label": "Upper Ria Kente Loom-Weaver & Indigo Dyer",             "weight": 0.08, "kind": "uri_dyer"},
    {"id": "uri_minoan_terrace_lady",    "label": "Upper Ria Terrace Noble (Minoan Flounce & Usekh)",      "weight": 0.07, "kind": "uri_minoan"},
    {"id": "uri_agbada_river_elder",     "label": "Līwa-Tōga Clan Elder (Winged Ochre-Purple Agbada)",     "weight": 0.07, "kind": "uri_elder"},
    {"id": "uri_karst_herbalist_healer", "label": "Springhollows Karst Herbalist & Healer",                "weight": 0.08, "kind": "uri_herbalist"},
    {"id": "uri_palace_barge_steward",   "label": "Upper Ria Palace-Barge Household Steward",              "weight": 0.06, "kind": "uri_steward"},
]


def _build_civ_slots(kind: str, sex: str) -> Dict[str, Tuple[List[Part], Dict[str, Any]]]:
    is_f = (sex == "female")
    slots: Dict[str, Tuple[List[Part], Dict[str, Any]]] = {}

    # Lower Ria paints
    p_ochre = _pc("lrc_ochre", "lrc_terracotta", "cloth.linen")
    p_terra = _pc("lrc_terracotta", "lrc_gold", "cloth.linen")
    p_ivory = _pc("lrc_ivory", "lrc_ochre", "cloth.linen")
    p_crim  = _pc("lrc_owa_crimson", "lrc_gold", "cloth.wool")
    p_teal  = _pc("lrc_owa_teal", "lrc_gold", "cloth.silk")
    p_cob   = _pc("lrc_cobalt", "lrc_gold", "cloth.linen")
    p_char  = _pc("lrc_charcoal", "lrc_ochre", "cloth.linen")
    p_ind   = _pc("lrc_indigo", "lrc_ivory", "cloth.linen")
    p_gold  = P("lrc_gold", 0.12, fabric="metal.gold")
    p_amb   = P("lrc_amber", 0.12, fabric="ceramic.glaze")
    p_straw = P("lrc_straw", 0.18, fabric="cloth.linen")
    p_boot  = P("lrc_leather", 0.16, fabric="leather.tooled")

    # Upper Ria paints
    u_cream = _pc("urc_cream", "urc_gold", "cloth.linen")
    u_saff  = _pc("urc_saffron", "urc_burgundy", "cloth.silk")
    u_emr   = _pc("urc_emerald", "urc_gold", "cloth.silk")
    u_purp  = _pc("urc_purple", "urc_saffron", "cloth.silk")
    u_burg  = _pc("urc_burgundy", "urc_gold", "cloth.silk")
    u_lapis = _pc("urc_lapis", "urc_gold", "cloth.silk")
    u_mal   = _pc("urc_malachite", "urc_gold", "cloth.silk")
    u_carn  = P("urc_carnelian", 0.14, fabric="ceramic.glaze")
    u_ochre = _pc("urc_ochre", "urc_purple", "cloth.wool")
    u_slate = _pc("urc_slate", "urc_saffron", "cloth.linen")
    u_gold  = P("urc_gold", 0.12, fabric="metal.gold")
    u_boot  = P("urc_leather", 0.16, fabric="leather.tooled")

    # ---- LOWER RIA CIVILIANS ----
    if kind == "lri_owa_weaver":
        # Owa B-style wide-sleeve crimson & teal poncho-mantle + standing teal cowl + wrap trousers
        t_parts = [
            torso_tube("blouse", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_ivory),
            *sleeves("slv", "elbow", 0.024, p_teal),
            *srk.owa_sculptural_cowl("cowl", p_crim, p_teal, p_gold),
            band("sash", core.WAIST - 0.04, core.WAIST + 0.04, 0.08, 0.022, p_crim),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_char, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("sandal", p_boot, p_boot, top=0.22), {})
        slots["head"] = ([crown_band("band", p_teal)], {})

    elif kind == "lri_porter":
        # Everyday river-dock worker: rolled-sleeve ivory/ochre linen shirt + indigo work trousers + straw sun-hat
        t_parts = [
            torso_tube("shirt", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_ivory),
            *sleeves("slv", "elbow", 0.016, p_ivory),
            band("belt", core.WAIST - 0.03, core.WAIST + 0.03, 0.06, 0.020, p_terra),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_ind, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("sandal", p_boot, p_boot, top=0.22), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("sunhat", 1, "lower", p_straw, p_terra, p_ochre, p_ind), {})

    elif kind == "lri_merchant":
        # Ref #14: Terracotta/ivory V-neck tunic + wide crimson sash + flared ochre open-front coat + plush turban
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_ivory),
            *sleeves("slv", "wrist", 0.018, p_ochre),
            shk.open_split_coat("coat", core.WAIST + 0.04, core.ANKLE + 0.08, 0.024, p_ochre, front_gap_rad=0.46, flare_bot=0.060),
            band("sash", core.WAIST - 0.04, core.WAIST + 0.04, 0.08, 0.024, p_crim),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_terra, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("bt", p_boot, p_boot, top=0.28), {})
        slots["head"] = (shk.draped_turban("turb", p_ochre, p_crim, p_gold, p_amb, width_scale=0.98, height_scale=0.96), {})

    elif kind == "lri_potter":
        # Heartland ceramicist: cobalt/ochre work apron-tunic + rolled sleeves + head-wrap
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_cob),
            *sleeves("slv", "elbow", 0.016, p_ivory),
            band("sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.022, p_ochre),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_char, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("sandal", p_boot, p_boot, top=0.22), {})
        slots["head"] = ([crown_band("wrap", p_ochre)], {})

    elif kind == "lri_musician":
        # Ref #13A: Festive Owa A-style sunburst shoulder wrap + crimson scarf + patterned wide trousers + headband
        t_parts = [
            *srk.kente_single_shoulder_drape("wrap", p_crim, p_gold, p_amb),
            *srk.owa_sculptural_cowl("scarf", p_crim, p_ochre, p_gold),
        ]
        slots["torso"] = (t_parts, {"open_torso": True})
        slots["legs"] = (trousers("tr", p_crim, ease=0.022, bag=0.018), {"legged": True})
        slots["feet"] = (boots("sandal", p_boot, p_boot, top=0.22), {})
        slots["head"] = ([crown_band("headband", p_ochre)], {})

    elif kind == "lri_scribe":
        # Ref #13C: Owa C-style tall architectural crimson/teal cowl + gold pectoral + open coat
        t_parts = [
            torso_tube("under", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, p_ivory),
            *sleeves("slv", "wrist", 0.018, p_crim),
            *srk.owa_sculptural_cowl("cowl", p_crim, p_teal, p_gold),
            shk.open_split_coat("coat", core.WAIST + 0.04, core.KNEE - 0.06, 0.024, p_crim, front_gap_rad=0.46, flare_bot=0.055),
            band("sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, p_gold),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", p_char, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("sandal", p_boot, p_boot, top=0.24), {})
        slots["head"] = (shk.draped_turban("turb", p_crim, p_teal, p_gold, p_amb, width_scale=0.90, height_scale=0.92), {})

    # ---- UPPER RIA CIVILIANS ----
    elif kind == "uri_mason":
        # Everyday karst worker: breathable cream dolomite-linen tunic + pleated linen trousers + brow-band
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, u_cream),
            *sleeves("slv", "elbow", 0.015, u_cream),
            band("belt", core.WAIST - 0.03, core.WAIST + 0.03, 0.06, 0.020, u_ochre),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", u_slate, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("sandal", u_boot, u_boot, top=0.22), {})
        slots["head"] = ([crown_band("brow", u_lapis)], {})

    elif kind == "uri_dyer":
        # Saffron & emerald geometric-striped tunic + burgundy waist-sash + rolled trousers + indigo wrap
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, u_saff),
            *sleeves("slv", "elbow", 0.016, u_emr),
            band("sash", core.WAIST - 0.04, core.WAIST + 0.04, 0.08, 0.022, u_burg),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", u_slate, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("sandal", u_boot, u_boot, top=0.22), {})
        slots["head"] = ([crown_band("scarf", u_lapis)], {})

    elif kind == "uri_minoan":
        # Minoan 4-tiered flounced skirt (lapis/malachite/saffron) + elbow-sleeve bolero + beaded usekh collar
        t_parts = [
            torso_tube("bolero", core.TOP - 0.02, core.WAIST + 0.03, 0.018, u_lapis),
            *sleeves("slv", "elbow", 0.016, u_lapis),
            *srk.egyptian_usekh_collar("usekh", u_gold, u_mal, u_carn),
        ]
        slots["torso"] = (t_parts, {})
        if is_f:
            slots["legs"] = (
                [
                    *trousers("under", u_slate, ease=0.014, bag=0.010),
                    *srk.minoan_flounced_skirt("flounce", core.WAIST + 0.02, core.ANKLE + 0.05, u_lapis, u_gold, u_saff),
                ],
                {"legged": True},
            )
        else:
            slots["legs"] = (
                [
                    *trousers("under", u_cream, ease=0.016, bag=0.012),
                    *shk.sweeping_bell_gown("kilt", core.WAIST + 0.02, core.ANKLE + 0.06, 0.022, u_lapis, u_saff),
                ],
                {"legged": True},
            )
        slots["feet"] = (boots("sandal", u_gold, u_gold, top=0.22), {})
        slots["head"] = ([crown_band("diadem", u_gold)], {})

    elif kind == "uri_elder":
        # Ref #14 top-row #3: Sweeping tiered wide-winged ochre-and-purple agbada robe over striped trousers
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, u_ochre),
            *sleeves("slv", "wrist", 0.022, u_ochre),
            *srk.saloy_winged_mantle("agbada_wings", u_ochre, u_gold, tiers=2),
            shk.open_split_coat("agbada", core.WAIST + 0.04, core.ANKLE + 0.06, 0.026, u_ochre, front_gap_rad=0.44, flare_bot=0.070),
            band("sash", core.WAIST - 0.04, core.WAIST + 0.04, 0.08, 0.024, u_purp),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", u_purp, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("bt", u_boot, u_boot, top=0.26), {})
        slots["head"] = ([crown_band("diadem", u_gold)], {})
        slots["back"] = ([cape("cape", core.ANKLE + 0.16, u_purp)], {})

    elif kind == "uri_herbalist":
        # Ref #14 top-row #4: Cream & malachite open flared linen coat + turquoise usekh collar + wide sun-hat
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, u_cream),
            *sleeves("slv", "elbow", 0.016, u_cream),
            *srk.egyptian_usekh_collar("usekh", u_gold, u_mal, u_saff),
            shk.open_split_coat("coat", core.WAIST + 0.04, core.ANKLE + 0.08, 0.024, u_mal, front_gap_rad=0.46, flare_bot=0.065),
            band("sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.024, u_burg),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", u_cream, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("sandal", u_boot, u_boot, top=0.24), {})
        slots["head"] = (srk.wide_brimmed_pinnacle_helm("sunhat", 1, "upper", p_straw, u_gold, u_mal, u_cream), {})

    elif kind == "uri_steward":
        # Royal household steward: tailored purple-and-ivory kente tunic, gold usekh trim, cream trousers, lapis band
        t_parts = [
            torso_tube("tunic", core.TOP - 0.02, core.CROTCH + 0.04, 0.018, u_purp),
            *sleeves("slv", "wrist", 0.017, u_cream),
            *srk.egyptian_usekh_collar("usekh", u_gold, u_lapis, u_emr),
            band("sash", core.WAIST - 0.035, core.WAIST + 0.035, 0.07, 0.022, u_saff),
        ]
        slots["torso"] = (t_parts, {})
        slots["legs"] = (trousers("tr", u_cream, ease=0.018, bag=0.014), {"legged": True})
        slots["feet"] = (boots("bt", u_boot, u_boot, top=0.26), {})
        slots["head"] = ([crown_band("nemes_band", u_lapis)], {})

    return slots


def build_civ_expansion(dynasty: str) -> None:
    is_lower = (dynasty == "lower")
    culture_id = "lower_ria" if is_lower else "upper_ria"
    pfx = "lrciv" if is_lower else "urciv"
    tiers = LOWER_CIV_TIERS if is_lower else UPPER_CIV_TIERS

    t0 = time.time()
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    tier_patches: List[Dict[str, Any]] = []
    compiled = 0

    for tier in tiers:
        tid = tier["id"]
        patch: Dict[str, Any] = {
            "people_id": culture_id,
            "tier_id": tid,
            "label": tier["label"],
            "share": tier["weight"],
            "male": {},
            "female": {},
        }
        for sex, body_id in (("male", "mpfb_male"), ("female", "mpfb_female")):
            set_body(body_id)
            sx = "m" if sex == "male" else "f"
            target_list = male_items if sex == "male" else female_items
            slots = _build_civ_slots(tier["kind"], sex)
            outfit_rec: Dict[str, Any] = {}
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                pts, kw = slots.get(sl, ([], {}))
                if not pts:
                    continue
                gid = f"{pfx}_{sx}_{tid}_{sl}"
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
                compiled += 1
            patch[sex] = outfit_rec
        tier_patches.append(patch)

    out_path = write_culture_manifest(
        culture_id,
        None,
        male_items,
        female_items,
        [],
        time.time() - t0,
        manifest_stem=f"{culture_id}_civilians",
        tier_patches=tier_patches,
    )
    print(f"[{culture_id}_civilians] Compiled {compiled} GLBs across {len(tiers)} M+F civilian tiers in {time.time() - t0:.1f}s -> {out_path}")


if __name__ == "__main__":
    build_civ_expansion("lower")
    build_civ_expansion("upper")
