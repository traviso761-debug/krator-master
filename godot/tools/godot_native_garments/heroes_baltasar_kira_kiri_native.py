#!/usr/bin/env python3
"""Godot-Native Recruitable PC Builder: Baltasar (Jimjam) & Twin Sisters Kira and Kiri (Yonni) (`heroes_baltasar_kira_kiri_native.py`).

Builds 3 complete M+F 1K PBR recruitable PC wardrobes (36 garments):
  1. `pc_baltasar_jimjam_warrior` (`jimjam`, `0.0` `pc` — Prussian-indigo gold-bordered tunic, fringed cream neck-scarf,
     X-laced mahogany leather pauldrons, 5-coil brass-ringed leather vambraces + white hand wraps, 3-buckle leather
     corset belt, baggy charcoal sirwal, cross-strapped warrior boots, `msh_jimjam_talwar_sabre`)
  2. `pc_kira_yonni_twin` (`yonni`, `0.0` `pc` — Greatblade Sun-Dyad Sister: draped ivory head-veil + gold brow-circlet,
     violet eyes, gold-riveted ivory gambeson, embossed golden lotus pectoral disc, asymmetrical sculpted golden
     face-pauldron on LEFT shoulder, royal-indigo silk waist-sash + gold medallion belt, pointed ivory/gold groin
     tasset over riveted chainmail skirt & white shalwar, embossed gold greaves + indigo pointed shoes, `kur_rep_longsword`)
  3. `pc_kiri_yonni_twin` (`yonni`, `0.0` `pc` — Mirror Spear-Sabre Moon-Dyad Sister: matching ivory head-veil + gold
     circlet & violet eyes, mirrored sculpted golden face-pauldron on RIGHT shoulder, silvered steel right arm-harness
     & blue-gold left bracer, matching mail-and-ivory dyad panoply, `msh_yonni_curved_sabre` + `msh_yonni_buckler_shield`)

Writes isolated `out/z_heroes_baltasar_kira_kiri_manifest.json` via `tier_patches`.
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
from garments.core import Part, J, L, R, set_body, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube  # noqa: E402
from garments.types.headgear import hood, crown_band, head_rings  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


HERO_HEX = {
    # Baltasar (`jjb_`)
    "jjb_prussian":     "#1c2f4d",
    "jjb_cream_scarf":  "#dfd8c8",
    "jjb_mahogany":     "#4d2d1c",
    "jjb_dark_belt":    "#332016",
    "jjb_brass_coil":   "#cca246",
    "jjb_charcoal_hose":"#1f2024",
    # Kira & Kiri (`yok_`)
    "yok_ivory_cloth":  "#ebe5d8",
    "yok_lotus_gold":   "#d6a438",
    "yok_pale_gold":    "#ebd28a",
    "yok_royal_indigo": "#33448a",
    "yok_deep_cape":    "#23294a",
    "yok_chainmail":    "#8c929c",
    "yok_studded_hem":  "#2e2b26",
}

HERO_PATTERNS = {
    "jjb_chevron":  "jimjam/shaft-chevron",
    "jjb_stole":    "jimjam/jamtokku-palm-stole",
    "yok_brocade":  "yonni/loni-amber-brocade",
    "yok_kilim":    "yonni/sister-cup-kilim",
    "yok_scale":    "yonni/dyad-bronze-slate-scale",
}


def _c(
    cid: str,
    gid: str,
    label: str,
    slot: str,
    parts: List[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    return gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=cid,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=False,
    )


# ===========================================================================================================
# 1. BALTASAR, JIMJAM WARRIOR (`pc_baltasar_jimjam_warrior`)
# ===========================================================================================================

def build_baltasar_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "jimjam"
    items: List[Dict[str, Any]] = []

    p_blue = P(
        "jjb_prussian", 0.06,
        bands=[
            B("bottom", 0.0, 0.22, "jjb_chevron", "jjb_brass_coil", "jjb_prussian", 0.32),
            B("top", 0.0, 0.14, "jjb_chevron", "jjb_brass_coil", "jjb_prussian", 0.28),
        ],
        panels=[PN(0.08, 0.92, "jjb_chevron", "jjb_brass_coil", "jjb_prussian", 0.14)],
        fabric="cloth.wool.fine",
    )
    p_scarf = P(
        "jjb_cream_scarf", 0.07,
        bands=[B("bottom", 0.0, 0.18, "jjb_stole", "jjb_prussian", "jjb_cream_scarf", 0.20)],
        fabric="cloth.linen.fine",
    )
    p_lthr = P("jjb_mahogany", 0.06, fabric="leather.calf.tooled")
    p_belt = P("jjb_dark_belt", 0.05, fabric="leather.boot")
    p_brass = P("jjb_brass_coil", 0.04, fabric="metal.brass")
    p_hose = P("jjb_charcoal_hose", 0.07, fabric="cloth.wool.broadcloth")

    # --- HEAD: Low Fringed Cream Neck-Scarf Coil (leaves spiky short locs & face 100% uncovered!) ---
    h_parts = [head_rings(f"jjb_{s}_neck_wrap", -0.14, 0.06, 0.026, p_scarf, n=34, rows=5)]
    items.append(_c(cid, f"jjb_{s}_baltasar_scarf", "Fringed Cream Linen Jimjam Warrior Neck-Wrap", "head", h_parts, covers_hair=False, covers_face=False))

    # --- TORSO: Prussian-Indigo Embroidered Tunic + Cream Scarf Tail + Laced Leather Pauldrons + 3-Buckle Belt ---
    tunic = torso_tube(f"jjb_{s}_tunic_body", core.TOP - 0.012, core.WAIST - 0.054, ease=0.021, paint=p_blue, n=48, rows=20)
    slvs = lib.tapered_sleeves(f"jjb_{s}_indigo_slv", p_blue, end="wrist", ease=0.017, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tunic, slvs)

    shawl = lib.proud_collar_shawl(f"jjb_{s}_cream_shawl", 0.106, p_scarf, [tunic], drop=0.088, clearance=0.011)
    pauldrons = pf.forged_pauldrons(f"jjb_{s}_laced_pauldrons", p_lthr, trim_paint=p_scarf, lames=4, haute_piece=False, ease=0.026)
    baldric = lib.proud_sash_baldric(f"jjb_{s}_pouch_baldric", p_lthr, [tunic], width=0.056)
    belt = lib.proud_waist_belt(f"jjb_{s}_corset_belt", core.WAIST - 0.032, core.WAIST + 0.046, p_belt, [tunic, baldric])

    # 3 vertical brass corset-belt buckles + right-hip leather utility pouch + hanging right-chest scarf tail!
    fy_b = float(belt.P[:, :, 1].min())
    acc: List[Part] = []
    for k_bk, dz in enumerate((-0.018, 0.008, 0.032)):
        bkl = rosette(f"jjb_{s}_bkl_{k_bk}", np.array([0.0, fy_b - 0.006, core.WAIST + dz]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.016, p_brass, n=4, thick=0.010)
        bkl.role = "band"
        bkl.no_conform = True
        acc.append(bkl)

    rx_b = float(belt.P[:, :, 0].min())
    pouch = blob(f"jjb_{s}_hip_pouch", np.array([rx_b - 0.010, -0.025, core.WAIST - 0.038]), (0.032, 0.042, 0.052), p_lthr, n=12, rows=6, role="band")
    pouch.no_conform = True
    acc.append(pouch)

    t_parts = [tunic] + slvs + [shawl] + pauldrons + [baldric, belt] + acc
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(cid, f"jjb_{s}_baltasar_tunic", "Prussian-Indigo Tunic, Laced Leather Pauldrons & 3-Buckle Belt", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Dark Leather Vambraces with 5 Stacked Brass Coils + White Hand Wraps ---
    glv = list(pf.forged_plate_gauntlets(f"jjb_{s}_baltasar_vambraces", p_lthr, p_scarf, finger_paint=p_scarf, couter=False, f0=0.38))
    for side_nm in (L, R):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        p0 = ej + (hj - ej) * 0.62
        p1 = ej + (hj - ej) * 0.84
        glv.append(limb_tube(f"jjb_{s}_brass_rings_{side_nm[0]}", None, None, 0.016, p_brass, n=20, rows=5, path=[p0, p1], bvh=core.BVH_A, role="sleeve", side=side_nm[0]))
    items.append(_c(cid, f"jjb_{s}_baltasar_vambraces", "Brass-Coiled Leather Vambraces & Linen Hand-Wraps", "gloves", glv))

    # --- LEGS, FEET, BACK ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"jjb_{s}_baltasar_skirts",
        f"jjb_{s}_baltasar_boots",
        p_hose,
        p_belt,
        p_lthr,
        paint_cuff=p_lthr,
        bag=0.030,
        boot_top=0.42,
    )
    skirts = pf.forged_pteruges_skirt(
        f"jjb_{s}_indigo_skirts",
        p_blue,
        p_scarf,
        metal_trim_paint=p_brass,
        z_bot=core.KNEE - 0.06,
        n_straps=8,
        with_tassets=False,
    )
    items.append(_c(cid, f"jjb_{s}_baltasar_skirts", "Gold-Bordered Split Indigo Tunic-Skirts & Baggy Charcoal Sirwal", "legs", tr_l + skirts, legged=True))
    items.append(_c(cid, f"jjb_{s}_baltasar_boots", "Cross-Strapped Mahogany Leather Warrior Boots", "feet", bt_f))
    items.append(_c(
        cid,
        f"jjb_{s}_baltasar_pack",
        "Jimjam Mercenary Scabbard-Sling & Travel Harness",
        "back",
        lib.build_quiver_or_case_back(f"jjb_{s}_baltasar_pack", torso_ent, p_lthr, p_belt, p_brass, fletch_paint=None, n_projectiles=0, tilt_x=-0.10),
    ))
    return items


# ===========================================================================================================
# 2 & 3. KIRA & KIRI, TWIN YONNI MERCENARIES (`pc_kira_yonni_twin` & `pc_kiri_yonni_twin`)
# ===========================================================================================================

def build_yonni_twin_for_sex(s: str, twin_tag: str, gold_pauldron_side: str) -> List[Dict[str, Any]]:
    """Build Kira (`kira`, Left gold face-pauldron) or Kiri (`kiri`, Right mirrored gold face-pauldron)."""
    cid = "yonni"
    items: List[Dict[str, Any]] = []
    px = f"yok_{twin_tag}_{s}"

    p_ivory = P(
        "yok_ivory_cloth", 0.05,
        bands=[B("bottom", 0.0, 0.20, "yok_brocade", "yok_lotus_gold", "yok_ivory_cloth", 0.24)],
        fabric="cloth.linen.fine",
    )
    p_gold = P(
        "yok_lotus_gold", 0.04,
        bands=[B("bottom", 0.0, 0.24, "yok_brocade", "yok_pale_gold", "yok_lotus_gold", 0.22)],
        panels=[PN(0.06, 0.94, "yok_brocade", "yok_pale_gold", "yok_lotus_gold", 0.24)],
        fabric="metal.gold",
    )
    p_indigo = P(
        "yok_royal_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.26, "yok_kilim", "yok_pale_gold", "yok_royal_indigo", 0.28)],
        fabric="cloth.silk",
    )
    p_cape = P("yok_deep_cape", 0.06, fabric="cloth.wool.fine")
    p_mail = P("yok_chainmail", 0.04, fabric="armor.mail.hamata")
    p_hem = P(
        "yok_studded_hem", 0.05,
        bands=[B("bottom", 0.0, 0.30, "yok_scale", "yok_lotus_gold", "yok_studded_hem", 0.32)],
        fabric="leather.calf.tooled",
    )

    # --- HEAD: Draped Ivory Linen Head-Veil + Delicate Golden Filigree Brow-Circlet (open face & flowing black waves!) ---
    h_parts: List[Part] = [
        hood(f"{px}_veil_hood", p_ivory, ease=0.036, ease_low=0.058, open_front=0.98, low=-0.34, rows=14, n=36, peak=0.02, high=1.00),
        crown_band(f"{px}_gold_circlet", p_gold, f0=0.62, f1=0.72, ease=0.018, flare=0.008, rows=4, n=36),
    ]
    items.append(_c(cid, f"{px}_veil", f"Draped Ivory Linen Veil & Golden Dyad Circlet ({twin_tag.capitalize()})", "head", h_parts, covers_hair=False, covers_face=False))

    # --- TORSO: Gold-Studded Ivory Gambeson + Embossed Golden Lotus Pectoral + Asymmetrical Dyad Face-Pauldron + Indigo Sash ---
    gambeson = torso_tube(f"{px}_gambeson", core.TOP - 0.012, core.WAIST - 0.054, ease=0.021, paint=p_ivory, n=48, rows=20)
    # Asymmetrical sleeves: billowed white linen on sword arm, articulated steel mail/plate on guard arm!
    other_side = "Right" if gold_pauldron_side == "Left" else "Left"
    slvs: List[Part] = []
    for side_nm in (L, R):
        a_j, e_j, h_j = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        is_plate_arm = (side_nm.strip() == gold_pauldron_side)
        sp_paint = p_mail if is_plate_arm else p_ivory
        sp_ease = 0.016 if is_plate_arm else 0.026
        slvs.append(limb_tube(
            f"{px}_slv_{side_nm[0]}",
            None, None, sp_ease, sp_paint,
            n=24, rows=11, ease_end=0.0078, start_back=0.052,
            path=[a_j, e_j, e_j + (h_j - e_j) * 0.85], bvh=core.BVH_A, rmax=0.140, role="sleeve", side=side_nm[0],
        ))
    lib.pre_expand_trunk_for_sleeves(gambeson, slvs)

    cowl = lib.proud_collar_shawl(f"{px}_ivory_cowl", 0.098, p_ivory, [gambeson], drop=0.076, clearance=0.010)
    # Prominent sculpted 24k gold Dyad Face-Pauldron on `gold_pauldron_side` + smaller indigo/gold guard on `other_side`!
    big_pauldron = pf.forged_pauldrons(f"{px}_dyad_pauldron", p_gold, trim_paint=p_gold, sides=(gold_pauldron_side,), lames=5, haute_piece=True, ease=0.032, dr=0.0135)
    sm_pauldron = pf.forged_pauldrons(f"{px}_guard_pauldron", p_indigo, trim_paint=p_gold, sides=(other_side,), lames=3, haute_piece=False, ease=0.024, dr=0.010)

    # Large embossed golden lotus pectoral mirror-disc strapped over sternum!
    fy_g = float(gambeson.P[:, :, 1].min())
    pectoral = rosette(f"{px}_lotus_pectoral", np.array([0.0, fy_g - 0.008, core.CHEST + 0.016]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.058, p_gold, n=18, thick=0.014)
    pectoral.role = "band"
    pectoral.no_conform = True

    sash = lib.proud_waist_belt(f"{px}_indigo_sash", core.WAIST - 0.028, core.WAIST + 0.038, p_indigo, [gambeson])
    fy_s = float(sash.P[:, :, 1].min())
    clasp = rosette(f"{px}_belt_medallion", np.array([0.0, fy_s - 0.007, core.WAIST + 0.006]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.028, p_gold, n=16, thick=0.013)
    clasp.role = "band"
    clasp.no_conform = True

    t_parts = [gambeson] + slvs + [cowl] + big_pauldron + sm_pauldron + [pectoral, sash, clasp]
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(cid, f"{px}_cuirass", f"Ivory Gambeson, Golden Lotus Pectoral & {gold_pauldron_side} Dyad Pauldron", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Indigo-and-Gold Embroidered Cuff & Articulated Steel Gauntlet ---
    items.append(_c(
        cid,
        f"{px}_gauntlets",
        f"Asymmetric Indigo-Gold Bracer & Steel Dyad Gauntlet ({twin_tag.capitalize()})",
        "gloves",
        pf.forged_plate_gauntlets(f"{px}_gauntlets", p_indigo, p_mail, finger_paint=p_mail, couter=True, f0=0.40),
    ))

    # --- LEGS & FEET: Pointed Ivory/Gold Tasset over Studded-Hem Chainmail Skirt & White Shalwar + Gold Greaves & Indigo Shoes ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"{px}_mail_skirt",
        f"{px}_greaves",
        p_ivory,
        p_indigo,
        p_gold,
        paint_cuff=p_gold,
        bag=0.034,
        boot_top=0.42,
    )
    mail_skirt = pf.forged_pteruges_skirt(
        f"{px}_hauberk_skirt",
        p_mail,
        p_indigo,
        metal_trim_paint=p_hem,
        z_bot=core.KNEE - 0.04,
        n_straps=12,
        with_tassets=True,
        tasset_paint=p_ivory,
    )
    items.append(_c(cid, f"{px}_mail_skirt", "Ivory-Gold Tasset, Riveted Chainmail Skirt & Billowing White Shalwar", "legs", tr_l + mail_skirt, legged=True))
    items.append(_c(cid, f"{px}_greaves", "Embossed 24k Gold Shin-Greaves & Pointed Royal-Indigo Shoes", "feet", bt_f))

    # --- BACK: Flowing Deep-Indigo Mercenary Cloak ---
    items.append(_c(
        cid,
        f"{px}_cloak",
        f"Deep-Indigo Yonni Twin Mercenary Cloak ({twin_tag.capitalize()})",
        "back",
        lib.dorsal_cloth_cape(f"{px}_cloak", torso_ent, p_cape, z_hem=core.ANKLE + 0.10),
    ))
    return items


def baltasar_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"jjb_{s}_baltasar_scarf",
        "torso": f"jjb_{s}_baltasar_tunic",
        "gloves": f"jjb_{s}_baltasar_vambraces",
        "legs": f"jjb_{s}_baltasar_skirts",
        "feet": f"jjb_{s}_baltasar_boots",
        "back": f"jjb_{s}_baltasar_pack",
        "hold": {"R": "msh_jimjam_talwar_sabre"},
        "role": "pc",
        "ancestry": {"african": 0.86, "caucasian": 0.14},
        "skin": ["#422b1e"],
        "hair": "Dreads_with_Fade" if s == "m" else "afro01",
        "hair_colors": ["#141212"],
        "eye_colors": ["#2e1f18"],
        "morph": {"muscle": 0.86, "weight": 0.56, "proportion": 0.58},
    }
    if s == "m":
        out["beard"] = "beard_s6_01_musketeer_vandyke"
    return out


def yonni_twin_outfit(s: str, twin_tag: str, hold: Dict[str, str]) -> Dict[str, Any]:
    px = f"yok_{twin_tag}_{s}"
    return {
        "head": f"{px}_veil",
        "torso": f"{px}_cuirass",
        "gloves": f"{px}_gauntlets",
        "legs": f"{px}_mail_skirt",
        "feet": f"{px}_greaves",
        "back": f"{px}_cloak",
        "hold": hold,
        "role": "pc",
        "ancestry": {"caucasian": 0.52, "asian": 0.28, "african": 0.20},
        "skin": ["#b87d56"],
        "hair": "hair_f4_01_voluminous_dark_waves" if s == "f" else "hair_s1_06_long_flowing_waves",
        "hair_colors": ["#171518"],
        "eye_colors": ["#4d2ce6"],
        "morph": {"muscle": 0.72, "weight": 0.48, "proportion": 0.56},
    }


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(HERO_HEX, HERO_PATTERNS):
        set_body("mpfb_male")
        male_items = (
            build_baltasar_for_sex("m")
            + build_yonni_twin_for_sex("m", "kira", "Left")
            + build_yonni_twin_for_sex("m", "kiri", "Right")
        )
        set_body("mpfb_female")
        female_items = (
            build_baltasar_for_sex("f")
            + build_yonni_twin_for_sex("f", "kira", "Left")
            + build_yonni_twin_for_sex("f", "kiri", "Right")
        )

    tier_patches = [
        {
            "people_id": "jimjam",
            "tier_id": "pc_baltasar_jimjam_warrior",
            "share": 0.0,
            "label": "Baltasar · Jimjam Sabre-Sworn Warrior (PC)",
            "male": baltasar_outfit("m"),
            "female": baltasar_outfit("f"),
        },
        {
            "people_id": "yonni",
            "tier_id": "pc_kira_yonni_twin",
            "share": 0.0,
            "label": "Kira · Twin Yonni Greatblade Mercenary (PC)",
            "male": yonni_twin_outfit("m", "kira", {"R": "kur_rep_longsword", "L": "kur_rep_longsword_scabbard"}),
            "female": yonni_twin_outfit("f", "kira", {"R": "kur_rep_longsword", "L": "kur_rep_longsword_scabbard"}),
        },
        {
            "people_id": "yonni",
            "tier_id": "pc_kiri_yonni_twin",
            "share": 0.0,
            "label": "Kiri · Twin Yonni Mirror-Dyad Mercenary (PC)",
            "male": yonni_twin_outfit("m", "kiri", {"R": "msh_yonni_curved_sabre", "L": "msh_yonni_buckler_shield"}),
            "female": yonni_twin_outfit("f", "kiri", {"R": "msh_yonni_curved_sabre", "L": "msh_yonni_buckler_shield"}),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="yonni",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_baltasar_kira_kiri",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
