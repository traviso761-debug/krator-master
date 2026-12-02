#!/usr/bin/env python3
"""Cluster 2 — 10 Net-New Cultural Wardrobe Tiers (`dasri` +2, `tabisti` +5, `coyote_men` +3),
5 Remaining Named Heroes/Rulers/PC (`hero_king_of_coyote_canyon`, `pc_howl_trickster_runner`,
`hero_shaykh_of_jabal`, `hero_ahedman_of_liikofi`, `hero_headman_of_the_altar`), and Non-Destructive
Prop-Wiring `tier_patches` (`godot/tools/godot_native_garments/_c2_cultures_heroes.py`).
"""
from __future__ import annotations

import copy
import json
import math
from typing import Any, Callable, Dict, List, Tuple

import numpy as np

import arms_wardrobe_lib as lib
from garments import core
from garments.core import Part, J, L, R, spine_at, head_frame, chest_front
from garments.paint import P, B, PN, COTTON, WOOL
from garments.types.torso import torso_tube, stand_collar, pauldron
from garments.types.armor import hinged_tassets
from garments.types.limbs import trousers
from garments.types.footwear import sandal
from garments.types.headgear import brim, crest, horn
from garments.types.accoutrements import blob, rosette

from chichani_native import (
    _spherical_skull_bowl,
    _extrude_nape_guard_from_bowl,
    _brow_band,
    _sealed_gloves,
)
from tabisti_native import _outside_in_litham_veil
from coyote_men_arms_native import (
    _coyote_brow_circlet,
    _coyote_ear_notched_casque,
    _coyote_sacral_tunic,
    _coyote_open_pelt_harness,
    _dine_tail_clear_kilt,
    _digitigrade_hock_wraps,
    _coyote_vambraces,
    _coyote_ostrich_standards_back,
)
from _c2_props_pbr import (
    GODOT_CHAR_DIR,
    HERE,
    compile_c2_piece,
    pbr_tinmirror_ablacquer,
    pbr_salvage_container_laminar,
    pbr_zsolnay_silk_brocade,
    pbr_coyote_turquoise_emerald_mosaic,
)
from _c2_caravaneers import (
    sculpted_coffer_part,
    sculpted_urn_part,
    fingerless_work_gloves,
    build_caravan_coat_torso,
)


# ===========================================================================================================
# 1. VERLET OSTRICH PLUME TASSEL HELPER FOR `coyote_men` (`0` GOLDEN FEATHERS!)
# ===========================================================================================================

def coyote_verlet_ostrich_tassels(gid: str, host_girdle: Part, plume_paint: Any, n_tassels: int = 4) -> List[Part]:
    """Build genuine 60 Hz Verlet-simulated black-and-white ostrich plume tassel strips (`closed=False`,
    `pt.cloth = {'start': 1, 'stiff': 0.18, 'layer': 2}`, `0` golden feathers!) anchored on hip girdle."""
    out: List[Part] = []
    R_h = host_girdle.P.shape[0]
    top_ring = host_girdle.P[R_h // 2]
    c2 = spine_at(core.WAIST)[:2]
    # Place plumes at front-left, hip-left, hip-right, front-right clearing sacral tail (`cos(an) > 0` is back)
    target_angs = (-0.72 * math.pi, -0.45 * math.pi, 0.45 * math.pi, 0.72 * math.pi)[:n_tassels]
    for kt, tan in enumerate(target_angs):
        udir = np.array([math.sin(tan), math.cos(tan)], dtype=np.float64)
        rel = top_ring[:, :2] - c2[None, :]
        scores = (rel @ udir) / np.maximum(np.hypot(rel[:, 0], rel[:, 1]), 1e-6)
        bj = int(np.argmax(scores))
        p_root = top_ring[bj].copy()
        tang = np.array([-udir[1], udir[0], 0.0], dtype=np.float64)
        out_n = np.array([udir[0], udir[1], 0.0], dtype=np.float64)
        Rn, Cn = 7, 5
        Q = np.zeros((Rn, Cn, 3), dtype=np.float64)
        for ri in range(Rn):
            vf = ri / float(Rn - 1)
            hw = 0.012 + 0.014 * math.sin(vf * math.pi * 0.85)
            zc = float(p_root[2]) - 0.175 * vf
            rc_push = 0.006 + 0.016 * vf
            ctr = np.array([p_root[0], p_root[1], zc], dtype=np.float64) + out_n * rc_push
            for cj in range(Cn):
                sf = (cj / float(Cn - 1)) * 2.0 - 1.0
                cup = 0.003 * (1.0 - sf * sf)
                Q[ri, cj] = ctr + tang * (sf * hw) + out_n * cup
        pt = Part(f"{gid}_verlet_plume_{kt}", Q, False, ["body", "body"] + ["helper-skirt"] * (Rn - 2), plume_paint, role="drape")
        pt.cloth = {"start": 1, "stiff": 0.18, "layer": 2}
        pt.no_conform = True
        out.append(pt)
    return out


# ===========================================================================================================
# 2. DASRI (+2 TIERS: `solta_brine_raker`, `jabal_nahhas_artisan`) + `hero_shaykh_of_jabal`
# ===========================================================================================================

def build_dasri_new_and_hero_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    p_chalk = P("c2_juss_chalk", 0.05, [B("bottom", 0.0, 0.045, "c2_sadu_band", "c2_dragon_crimson", "c2_goat_black", 0.05)], fabric=COTTON)
    p_brine = P("c2_alkali_oat", 0.07, [
        B("bottom", 0.0, 0.14, "c2_salt_frost", "c2_brucite_white", "c2_alkali_oat", 0.12),
    ], panels=[PN(0.0, 1.0, "c2_salt_frost", "c2_halite_pink", "c2_juss_chalk", 0.30)], fabric="cloth.oiled.alkali")
    p_reed = P("c2_totora_reed", 0.06, [B("bottom", 0.0, 0.018, "c2_sadu_band", "c2_dragon_crimson", "c2_totora_reed", 0.04)], fabric="straw.plaited")
    p_buck = P("c2_smoke_buck", 0.06, fabric="leather.buckskin")
    p_cop = P("c2_nahhas_copper", 0.03, fabric="metal.bronze")
    p_tincop = P("c2_tinned_copper", 0.03, panels=[PN(0.0, 1.0, "c2_juss_hirz", "c2_tinned_copper", "c2_nahhas_copper", 0.22)], fabric="metal.paktong.brushed")
    p_indigo = P("c2_ebad_indigo", 0.04, [
        B("bottom", 0.0, 0.055, "c2_dasri_abjad", "c2_xan_gilt", "c2_ebad_indigo", 0.05),
    ], panels=[PN(0.08, 0.92, "c2_juss_hirz", "c2_juss_chalk", "c2_ebad_indigo", 0.20)], fabric="cloth.bazin.damask")

    # --- Tier D1: `solta_brine_raker` ---
    hd1_b = _spherical_skull_bowl(f"dsw_{s}_raker_hat_b", p_chalk, f_brow=0.63, ease=0.019)
    hd1_br = brim(f"dsw_{s}_raker_hat_br", 0.62, 0.112, p_reed, ease=0.022, rows=5, n=40, droop=0.010, lift=0.010)
    hd1_br.rigid_joint = "Head"
    hd1_v = _outside_in_litham_veil(f"dsw_{s}_raker_hat_v", p_chalk)
    hd1_n = _extrude_nape_guard_from_bowl(f"dsw_{s}_raker_hat_n", hd1_b, p_chalk, drop=0.072, flare=0.026)
    items.append(compile_c2_piece("dasri", f"dsw_{s}_raker_sunhat", "Solta Brine-Raker Palm-Brim & Salt-Litham", "head", [hd1_b, hd1_br, hd1_v, hd1_n], covers_hair=True, covers_face=True))
    td1 = build_caravan_coat_torso(f"dsw_{s}_raker_tunic", "Solta Salt-Frosted Brine-Raker Tunic & Rawhide Apron-Belt", "dasri", p_brine, p_chalk, p_buck, p_buck, sash_p=p_reed, pouch_p=p_buck, z_hem=core.KNEE + 0.08, flare=0.10, slv_end="elbow")
    items.append(td1)
    gd1 = compile_c2_piece("dasri", f"dsw_{s}_raker_mitts", "Solta Salted-Rawhide Brine-Raker Mitts", "gloves", fingerless_work_gloves(f"dsw_{s}_raker_mitts", p_buck, p_brine))
    gd1.pop("hide_parts", None)
    items.append(gd1)
    trd1 = list(trousers(f"dsw_{s}_raker_sirwal", p_brine, ease=0.017, ease_end=0.012, bag=0.018))
    items.append(compile_c2_piece("dasri", f"dsw_{s}_raker_sirwal", "Solta Salt-Crusted Rolled Pan Sirwal", "legs", trd1, legged=True))
    sdd1 = sandal(f"dsw_{s}_raker_sandals", P("c2_oryx_umber", 0.05, fabric="leather.cuir_bouilli"), p_buck, guard=True, laces=2)
    for pt_s in sdd1:
        pt_s.role = "band"
    items.append(compile_c2_piece("dasri", f"dsw_{s}_raker_sandals", "Solta Thick-Hide Evaporite-Pan Sandals", "feet", sdd1))
    padd1, ocd1 = lib.dorsal_pack_pad(f"dsw_{s}_raker_basket", td1, p_buck)
    bsk1 = sculpted_coffer_part(f"dsw_{s}_raker_basket_c", ocd1 + np.array([0.0, 0.044, -0.01]), 0.24, 0.25, 0.096, p_reed)
    salt1 = blob(f"dsw_{s}_raker_halite", ocd1 + np.array([0.0, 0.046, 0.140]), (0.14, 0.075, 0.068), P("c2_halite_pink", 0.02, fabric="glass.moonglass.leaded"), n=12, rows=5, out=np.array([0.0, 0.0, 1.0]), rigid_joint="Spine2")
    salt1.no_conform = True
    items.append(compile_c2_piece("dasri", f"dsw_{s}_raker_basket", "Solta Woven-Palm Brine Drainage Basket & Pink Halite", "back", [padd1, bsk1, salt1]))

    # --- Tier D2: `jabal_nahhas_artisan` ---
    p_pig = P("c2_oryx_umber", 0.05, [B("bottom", 0.0, 0.024, "solid", "c2_nahhas_copper")], fabric="leather.foundry.pigskin")
    hd2_b = _spherical_skull_bowl(f"dsw_{s}_nahhas_cap_b", p_indigo, f_brow=0.63, ease=0.019)
    hd2_r = _brow_band(f"dsw_{s}_nahhas_cap_r", p_pig, f0=0.62, f1=0.78, ease=0.023)
    hd2_med = rosette(f"dsw_{s}_nahhas_cap_m", a + (b - a) * 0.74 - bk * 0.123, -bk, up, 0.022, p_cop, n=12, thick=0.008, rigid_joint="Head")
    items.append(compile_c2_piece("dasri", f"dsw_{s}_nahhas_cap", "Jabal Nahhas Coppersmith Indigo & Copper-Boss Cap", "head", [hd2_b, hd2_r, hd2_med], covers_hair=True))
    td2 = build_caravan_coat_torso(f"dsw_{s}_nahhas_apron", "Jabal Suq al-Nahhas Foundry-Pigskin & Indigo Artisan Jerkin", "dasri", p_pig, p_indigo, p_cop, p_tincop, sash_p=p_cop, medallion_p=p_tincop, pouch_p=p_pig, z_hem=core.KNEE + 0.06, flare=0.10)
    items.append(td2)
    items.append(compile_c2_piece("dasri", f"dsw_{s}_nahhas_gloves", "Jabal Foundry-Pigskin & Tinned-Copper Repousse Gauntlets", "gloves", _sealed_gloves(f"dsw_{s}_nahhas_gloves", p_tincop, p_pig, finger_paint=p_cop)))
    trd2, btd2 = lib.tucked_trousers_and_boots(f"dsw_{s}_nahhas_sirwal", f"dsw_{s}_nahhas_boots", p_indigo, p_pig, p_pig, paint_cuff=p_cop, bag=0.016, boot_top=0.42)
    items.append(compile_c2_piece("dasri", f"dsw_{s}_nahhas_sirwal", "Jabal Indigo Bazin Tower-Artisan Sirwal", "legs", trd2, legged=True))
    items.append(compile_c2_piece("dasri", f"dsw_{s}_nahhas_boots", "Jabal Copper-Toe Foundry Artisan Boots", "feet", btd2))
    padd2, ocd2 = lib.dorsal_pack_pad(f"dsw_{s}_nahhas_rack", td2, p_pig)
    ewr2 = sculpted_urn_part(f"dsw_{s}_nahhas_ewer", ocd2 + np.array([0.0, 0.055, -0.13]), 0.28, 0.068, p_tincop)
    pan2 = rosette(f"dsw_{s}_nahhas_tray", ocd2 + np.array([0.0, 0.032, 0.04]), np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.105, p_cop, n=18, thick=0.010, rigid_joint="Spine2")
    pan2.no_conform = True
    items.append(compile_c2_piece("dasri", f"dsw_{s}_nahhas_rack", "Jabal Hammered Tinned-Copper Alembic & Tray Sample Rack", "back", [padd2, pan2, ewr2]))

    # --- Hero #3: `dasri.hero_shaykh_of_jabal` ---
    p_sh_bisht = P("c2_ebad_indigo", 0.03, [
        B("bottom", 0.0, 0.11, "c2_dasri_abjad", "c2_niello_silver", "c2_dragon_crimson", 0.08),
    ], panels=[PN(0.06, 0.94, "c2_sadu_horn", "c2_xan_gilt", "c2_ebad_indigo", 0.24)], fabric="cloth.brocade.damask")
    p_sh_silv = P("c2_niello_silver", 0.02, panels=[PN(0.0, 1.0, "c2_juss_hirz", "c2_niello_silver", "c2_niello_black", 0.22)], fabric="metal.paktong.brushed")
    p_sh_crim = P("c2_dragon_crimson", 0.03, [B("bottom", 0.0, 0.045, "c2_dasri_abjad", "c2_xan_gilt", "c2_dragon_crimson", 0.05)], fabric="cloth.silk")

    hs_b = _spherical_skull_bowl(f"c2h_{s}_shaykh_imama_b", p_sh_bisht, f_brow=0.62, ease=0.020, bulge=0.016)
    hs_f = _brow_band(f"c2h_{s}_shaykh_imama_f", p_sh_crim, f0=0.61, f1=0.83, ease=0.025, flare=0.009)
    hs_n = _extrude_nape_guard_from_bowl(f"c2h_{s}_shaykh_imama_n", hs_b, p_chalk, drop=0.076, flare=0.026)
    hs_horns = [
        horn(f"c2h_{s}_shaykh_shurfat_{tg}", [
            a + (b - a) * 0.78 + left * (sx * 0.062) - bk * 0.035,
            a + (b - a) * 0.93 + left * (sx * 0.082) - bk * 0.010,
            a + (b - a) * 1.04 + left * (sx * 0.048) + bk * 0.025,
        ], 0.013, 0.004, p_sh_silv, n=10, rows=9, rigid_joint="Head")
        for sx, tg in ((-1.0, "R"), (1.0, "L"))
    ]
    items.append(compile_c2_piece("dasri", f"c2h_{s}_shaykh_imama", "Paramount Shaykh of Jabal Silver-Shurfat & Indigo Imama", "head", [hs_b, hs_f, hs_n, hs_horns], covers_hair=True))
    ts_h = build_caravan_coat_torso(f"c2h_{s}_shaykh_bisht", "Paramount Shaykh of Jabal Indigo-Brocade & Silver-Niello Bisht", "dasri", p_sh_bisht, p_sh_crim, p_sh_silv, p_sh_silv, sash_p=p_sh_crim, pauldron_p=p_sh_silv, medallion_p=P("c2_halite_pink", 0.01, fabric="glass.moonglass.leaded"), flare=0.16)
    items.append(ts_h)
    items.append(compile_c2_piece("dasri", f"c2h_{s}_shaykh_cuffs", "Paramount Shaykh Silver-Niello Filigree Signet Cuffs", "gloves", _sealed_gloves(f"c2h_{s}_shaykh_cuffs", p_sh_silv, P("c2_juss_chalk", 0.03, fabric="leather.polished"), finger_paint=p_sh_silv)))
    trs, bts = lib.tucked_trousers_and_boots(f"c2h_{s}_shaykh_sirwal", f"c2h_{s}_shaykh_boots", P("c2_juss_chalk", 0.04, [B("bottom", 0.0, 0.05, "c2_juss_hirz", "c2_ebad_indigo", "c2_juss_chalk", 0.05)], fabric="cloth.silk"), p_sh_silv, p_sh_crim, paint_cuff=p_sh_silv, bag=0.020, boot_top=0.44)
    items.append(compile_c2_piece("dasri", f"c2h_{s}_shaykh_sirwal", "Paramount Shaykh Embroidered Juss-Silk Sirwal", "legs", trs, legged=True))
    items.append(compile_c2_piece("dasri", f"c2h_{s}_shaykh_boots", "Paramount Shaykh Crimson & Silver-Niello Majlis Boots", "feet", bts))
    cp_s = lib.dorsal_cloth_cape(f"c2h_{s}_shaykh_mantle", ts_h, p_sh_bisht, z_hem=core.KNEE + 0.03)
    items.append(compile_c2_piece("dasri", f"c2h_{s}_shaykh_mantle", "Paramount Shaykh Sadu-and-Silver Sovereign Mantle", "back", cp_s))
    return items


# ===========================================================================================================
# 3. TABISTI (+5 TIERS) + `hero_ahedman_of_liikofi` (ZERO SALVAGE) + `hero_headman_of_the_altar` (TIN-MIRROR)
# ===========================================================================================================

def build_tabisti_new_and_heroes_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    p_sail = P("c2_sailcloth_ecru", 0.06, [
        B("bottom", 0.0, 0.048, "c2_chakana_uncu", "c2_liikofi_teal", "c2_sailcloth_ecru", 0.05),
    ], fabric="cloth.linen.sea")
    p_teal = P("c2_liikofi_teal", 0.04, [B("bottom", 0.0, 0.036, "c2_tifinagh_band", "c2_tin_mirror", "c2_liikofi_teal", 0.05)], fabric="cloth.bazin")
    p_mir = P("c2_tin_mirror", 0.02, panels=[PN(0.0, 1.0, "c2_tin_tizerzai", "c2_tin_mirror", "c2_ab_lacquer", 0.20)], fabric="metal.paktong.brushed")
    p_ablac = P("c2_ab_lacquer", 0.03, [B("bottom", 0.0, 0.028, "c2_tifinagh_band", "c2_tin_mirror", "c2_ab_lacquer", 0.05)], fabric="armor.lamellar.urushi")
    p_reed = P("c2_totora_reed", 0.06, [B("bottom", 0.0, 0.032, "c2_reed_band", "c2_chakana_red", "c2_totora_reed", 0.05)], panels=[PN(0.0, 1.0, "c2_reed_lattice", "c2_peat_umber", "c2_totora_reed", 0.20)], fabric="straw.reed.plaited")
    p_chak_r = P("c2_chakana_red", 0.05, [B("bottom", 0.0, 0.045, "c2_chakana", "c2_tin_bronze", "c2_chakana_red", 0.05)], panels=[PN(0.06, 0.94, "c2_chakana_red_p", "c2_tin_bronze", "c2_chakana_red", 0.22)], fabric=WOOL)
    p_chak_t = P("c2_chakana_terra", 0.05, [B("bottom", 0.0, 0.045, "c2_awayo", "c2_tin_bronze", "c2_chakana_terra", 0.05)], panels=[PN(0.06, 0.94, "c2_chakana_terra_p", "c2_tin_bronze", "c2_chakana_terra", 0.22)], fabric="cloth.quilted.diamond")
    p_brz = P("c2_tin_bronze", 0.03, fabric="metal.bronze")
    p_salv = P("c2_container_teal", 0.04, fabric="armor.salvage.tread_plate")

    # --- Tier T1: `abyss_salvage_scavenger` (Container/oil-drum laminar plates + weathered sailcloth) ---
    ht1_b = _spherical_skull_bowl(f"tbw_{s}_scav_helm_b", p_salv, f_brow=0.64, ease=0.0185)
    ht1_b.custom_pbr_fn = pbr_salvage_container_laminar(lames=4)
    ht1_v = _outside_in_litham_veil(f"tbw_{s}_scav_helm_v", p_sail)
    ht1_n = _extrude_nape_guard_from_bowl(f"tbw_{s}_scav_helm_n", ht1_b, p_sail, drop=0.068, flare=0.024)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_scav_helm", "East Abyss Container-Rib Salvage Casque & Sailcloth Veil", "head", [ht1_b, ht1_v, ht1_n], covers_hair=True, covers_face=True))

    tt1_trunk = torso_tube(f"tbw_{s}_scav_cuirass_t", core.TOP - 0.008, core.WAIST - 0.055, 0.021, p_salv, n=48, rows=16, hull_from=core.CHEST + 0.02)
    tt1_trunk.custom_pbr_fn = pbr_salvage_container_laminar(lames=6)
    tt1_slv = lib.tapered_sleeves(f"tbw_{s}_scav_cuirass", p_sail)
    lib.pre_expand_trunk_for_sleeves(tt1_trunk, tt1_slv)
    tt1_yoke = lib.proud_collar_shawl(f"tbw_{s}_scav_yoke", 0.108, p_sail, [tt1_trunk])
    tt1_pld = [pauldron(f"tbw_{s}_scav_pld_{sd[0]}", sd, p_salv, reach=0.32, ease=0.024) for sd in (L, R)]
    for p_k in tt1_pld:
        p_k.custom_pbr_fn = pbr_salvage_container_laminar(lames=3)
    tt1_blt = lib.proud_waist_belt(f"tbw_{s}_scav_belt", core.WAIST - 0.032, core.WAIST + 0.024, P("c2_peat_umber", 0.05, fabric="rubber.tyre"), [tt1_trunk, tt1_yoke])
    tt1 = compile_c2_piece("tabisti", f"tbw_{s}_scav_cuirass", "East Abyss Oil-Drum & Container Laminar Vest over Sailcloth", "torso", [tt1_trunk, tt1_slv, tt1_yoke, tt1_pld, tt1_blt])
    items.append(tt1)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_scav_bracers", "East Abyss Riveted Oil-Drum & Sailcloth Bracers", "gloves", _sealed_gloves(f"tbw_{s}_scav_bracers", p_salv, p_sail)))
    trt1, btt1 = lib.tucked_trousers_and_boots(f"tbw_{s}_scav_trousers", f"tbw_{s}_scav_boots", p_sail, P("c2_peat_umber", 0.06, fabric="rubber.tyre"), P("c2_container_rust", 0.05, fabric="leather.cuir_bouilli"), paint_cuff=p_sail, boot_top=0.44)
    tas_t1 = hinged_tassets(f"tbw_{s}_scav_tas", p_salv, trim_paint=p_sail, lames=2, ease=0.024)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_scav_trousers", "East Abyss Patched Sailcloth Trousers & Drum-Plate Tassets", "legs", [trt1, tas_t1], legged=True))
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_scav_boots", "East Abyss Tyre-Soled Brine-Dredger Boots", "feet", btt1))
    padt1, oct1 = lib.dorsal_pack_pad(f"tbw_{s}_scav_drum", tt1, p_sail)
    drm1 = lib.capped_tube(f"tbw_{s}_scav_drum_c", [oct1 + np.array([0.0, 0.056, -0.14]), oct1 + np.array([0.0, 0.056, 0.14])], 0.078, 0.078, p_salv, n=18, rigid_joint="Spine2")
    drm1.custom_pbr_fn = pbr_salvage_container_laminar(lames=4)
    drm1.no_conform = True
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_scav_drum", "East Abyss Cut-Drum Salvage Pannier", "back", [padt1, drm1]))

    # --- Tier T2: `abyss_sailcloth_townsfolk` ---
    ht2_b = _spherical_skull_bowl(f"tbw_{s}_town_turban_b", p_sail, f_brow=0.62, ease=0.019, bulge=0.010)
    ht2_r = _brow_band(f"tbw_{s}_town_turban_r", p_teal, f0=0.61, f1=0.79, ease=0.023, flare=0.007)
    ht2_n = _extrude_nape_guard_from_bowl(f"tbw_{s}_town_turban_n", ht2_b, p_sail, drop=0.072, flare=0.024)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_town_turban", "Abyssal Shore-Town Bleached Sailcloth & Teal Sun-Wrap", "head", [ht2_b, ht2_r, ht2_n], covers_hair=True))
    tt2 = build_caravan_coat_torso(f"tbw_{s}_town_tunic", "Abyssal Weathered Sailcloth & Liikofi-Teal Townsfolk Tunic", "tabisti", p_sail, p_sail, p_teal, p_teal, sash_p=p_teal, medallion_p=p_mir, z_hem=core.KNEE + 0.08, flare=0.11, slv_end="elbow")
    items.append(tt2)
    gt2 = compile_c2_piece("tabisti", f"tbw_{s}_town_wraps", "Abyssal Sailcloth & Teal Market Wrist-Wraps", "gloves", fingerless_work_gloves(f"tbw_{s}_town_wraps", p_teal, p_sail))
    gt2.pop("hide_parts", None)
    items.append(gt2)
    trt2 = list(trousers(f"tbw_{s}_town_serouel", p_sail, ease=0.018, ease_end=0.012, bag=0.020))
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_town_serouel", "Abyssal Breezy Sailcloth Shore-Market Serouel", "legs", trt2, legged=True))
    sdt2 = sandal(f"tbw_{s}_town_sandals", P("c2_peat_umber", 0.05, fabric="leather.polished"), p_teal, guard=True, laces=2)
    for pt_s in sdt2:
        pt_s.role = "band"
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_town_sandals", "Abyssal Tooled-Hide Shore-Town Sandals", "feet", sdt2))
    padt2, oct2 = lib.dorsal_pack_pad(f"tbw_{s}_town_qepi", tt2, p_teal)
    qep2 = sculpted_coffer_part(f"tbw_{s}_town_qepi_c", oct2 + np.array([0.0, 0.044, 0.0]), 0.23, 0.25, 0.092, p_sail)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_town_qepi", "Abyssal Sailcloth & Tocapu Market Q'epi Bundle", "back", [padt2, qep2]))

    # --- Tier T3: `abyss_tinmirror_archon` (`metal=0.90` mirror-scale mantle + deep `abLacquer`) ---
    ht3_b = _spherical_skull_bowl(f"tbw_{s}_archon_crown_b", p_ablac, f_brow=0.63, ease=0.0195, bulge=0.012)
    ht3_b.custom_pbr_fn = pbr_tinmirror_ablacquer(lames=5)
    ht3_r = _brow_band(f"tbw_{s}_archon_crown_r", p_mir, f0=0.62, f1=0.81, ease=0.024, flare=0.008)
    ht3_v = _outside_in_litham_veil(f"tbw_{s}_archon_crown_v", p_ablac)
    ht3_yaz = crest(f"tbw_{s}_archon_yaz", 0.032, p_mir, host_part=ht3_b)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_archon_crown", "Abyssal Tin-Mirror & Crimson-Lacquer Archon Crown-Litham", "head", [ht3_b, ht3_r, ht3_v, ht3_yaz], covers_hair=True, covers_face=True))

    tt3_trunk = torso_tube(f"tbw_{s}_archon_robe_t", core.TOP - 0.008, core.KNEE + 0.04, 0.020, p_ablac, n=48, rows=20, hang_from=core.WAIST - 0.02, flare=0.14, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    tt3_trunk.custom_pbr_fn = pbr_tinmirror_ablacquer(lames=9)
    tt3_slv = lib.tapered_sleeves(f"tbw_{s}_archon_robe", p_ablac)
    lib.pre_expand_trunk_for_sleeves(tt3_trunk, tt3_slv)
    tt3_yoke = lib.proud_collar_shawl(f"tbw_{s}_archon_yoke", 0.114, p_mir, [tt3_trunk])
    tt3_yoke.custom_pbr_fn = pbr_tinmirror_ablacquer(lames=4)
    tt3_blt = lib.proud_waist_belt(f"tbw_{s}_archon_belt", core.WAIST - 0.032, core.WAIST + 0.024, p_mir, [tt3_trunk, tt3_yoke])
    tt3 = compile_c2_piece("tabisti", f"tbw_{s}_archon_robe", "Abyssal Mirror-Scale & Crimson abLacquer Archon Vestment", "torso", [tt3_trunk, tt3_slv, tt3_yoke, tt3_blt])
    items.append(tt3)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_archon_gauntlets", "Abyssal Tin-Mirror & Crimson-Lacquer Splint Gauntlets", "gloves", _sealed_gloves(f"tbw_{s}_archon_gauntlets", p_mir, p_ablac, finger_paint=p_mir)))
    trt3, btt3 = lib.tucked_trousers_and_boots(f"tbw_{s}_archon_serouel", f"tbw_{s}_archon_boots", p_ablac, p_mir, p_ablac, paint_cuff=p_mir, bag=0.018, boot_top=0.45)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_archon_serouel", "Abyssal Crimson-Lacquer & Tifinagh Silk Serouel", "legs", trt3, legged=True))
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_archon_boots", "Abyssal Tin-Mirror & Crimson-Lacquer Archon Boots", "feet", btt3))
    cpt3 = lib.dorsal_cloth_cape(f"tbw_{s}_archon_mantle", tt3, p_mir, z_hem=core.KNEE + 0.04)
    cpt3[0].custom_pbr_fn = pbr_tinmirror_ablacquer(lames=10)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_archon_mantle", "Abyssal Hammered Tin-Mirror Scale & abLacquer Archon Mantle", "back", cpt3))

    # --- Tier T4: `reedlake_mudhif_elder` (*chakana* reed-weave + hammered bronze fish pectoral, 0 totems!) ---
    ht4_b = _spherical_skull_bowl(f"tbw_{s}_elder_montera_b", p_reed, f_brow=0.62, ease=0.019)
    ht4_br = brim(f"tbw_{s}_elder_montera_br", 0.62, 0.088, p_chak_r, ease=0.022, rows=5, n=40, droop=-0.012, lift=0.018)
    ht4_br.rigid_joint = "Head"
    ht4_n = _extrude_nape_guard_from_bowl(f"tbw_{s}_elder_montera_n", ht4_b, p_chak_r, drop=0.070, flare=0.024)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_elder_montera", "Reed-Lake Chakana & Plaited-Totora Mudhif Elder Montera", "head", [ht4_b, ht4_br, ht4_n], covers_hair=True))

    tt4_trunk = torso_tube(f"tbw_{s}_elder_uncu_t", core.TOP - 0.008, core.KNEE + 0.03, 0.020, p_chak_r, n=48, rows=20, hang_from=core.WAIST - 0.02, flare=0.13, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    tt4_slv = lib.tapered_sleeves(f"tbw_{s}_elder_uncu", p_reed, end="elbow")
    lib.pre_expand_trunk_for_sleeves(tt4_trunk, tt4_slv)
    tt4_yoke = lib.proud_collar_shawl(f"tbw_{s}_elder_yoke", 0.116, p_reed, [tt4_trunk])
    tt4_blt = lib.proud_waist_belt(f"tbw_{s}_elder_chumpi", core.WAIST - 0.032, core.WAIST + 0.024, P("c2_peat_umber", 0.05, [B("bottom", 0.0, 0.04, "c2_awayo", "c2_tin_bronze", "c2_chakana_red", 0.05)], fabric=WOOL), [tt4_trunk, tt4_yoke])
    # Sculpted 3D Hammered Bronze Reed-Lake Fish Pectoral (`body` + `forked tail` horizontal across sternum!)
    f_anch, f_nrm = lib.anchor_on_part([tt4_trunk, tt4_yoke], chest_front(core.CHEST + 0.012, 0.032), sink=0.002)
    fish_body = blob(f"tbw_{s}_elder_fish_b", f_anch - np.array([0.012, 0.0, 0.0]), (0.088, 0.018, 0.044), p_brz, n=16, rows=6, out=f_nrm, role="trinket")
    fish_tail = blob(f"tbw_{s}_elder_fish_t", f_anch + np.array([0.042, 0.0, 0.0]), (0.036, 0.015, 0.052), p_brz, n=12, rows=5, out=f_nrm, role="trinket")
    fish_body.no_conform = fish_tail.no_conform = True
    tt4 = compile_c2_piece("tabisti", f"tbw_{s}_elder_uncu", "Reed-Lake Chakana Mudhif Uncu & Hammered Bronze Fish Pectoral", "torso", [tt4_trunk, tt4_slv, tt4_yoke, tt4_blt, fish_body, fish_tail])
    items.append(tt4)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_elder_cuffs", "Reed-Lake Plaited-Totora & Bronze Elder Wristlets", "gloves", _sealed_gloves(f"tbw_{s}_elder_cuffs", p_brz, p_reed)))
    trt4, btt4 = lib.tucked_trousers_and_boots(f"tbw_{s}_elder_wara", f"tbw_{s}_elder_boots", P("c2_peat_umber", 0.05, [B("bottom", 0.0, 0.045, "c2_awayo", "c2_tin_bronze", "c2_chakana_red", 0.05)], fabric=WOOL), p_brz, p_reed, paint_cuff=p_chak_r, boot_top=0.40)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_elder_wara", "Reed-Lake Awayo-Bordered Ceremonial Wara Trousers", "legs", trt4, legged=True))
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_elder_boots", "Reed-Lake Woven-Totora & Bronze Mudhif Elder Boots", "feet", btt4))
    cpt4 = lib.dorsal_cloth_cape(f"tbw_{s}_elder_mantle", tt4, p_chak_r, z_hem=core.KNEE + 0.06)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_elder_mantle", "Reed-Lake Chakana & Reed-Fringe Mudhif Elder Mantle", "back", cpt4))

    # --- Tier T5: `reedlake_watchtower_guard` ---
    ht5_b = _spherical_skull_bowl(f"tbw_{s}_guard_helm_b", p_brz, f_brow=0.64, ease=0.0185)
    ht5_r = _brow_band(f"tbw_{s}_guard_helm_r", p_reed, f0=0.63, f1=0.79, ease=0.023)
    ht5_n = _extrude_nape_guard_from_bowl(f"tbw_{s}_guard_helm_n", ht5_b, p_reed, drop=0.070, flare=0.024)
    ht5_c = crest(f"tbw_{s}_guard_crest", 0.026, p_reed, host_part=ht5_b)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_guard_helm", "Reed-Lake Tin-Bronze & Plaited-Totora Watchtower Casque", "head", [ht5_b, ht5_r, ht5_n, ht5_c], covers_hair=True))
    tt5 = build_caravan_coat_torso(f"tbw_{s}_guard_uncu", "Reed-Lake Quilted Chakana & Totora-Laminar Watchtower Uncu", "tabisti", p_chak_t, p_reed, p_brz, p_reed, sash_p=p_chak_r, pauldron_p=p_brz, medallion_p=p_brz, z_hem=core.CROTCH - 0.05, flare=0.09)
    items.append(tt5)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_guard_vambraces", "Reed-Lake Tin-Bronze & Totora Watchtower Vambraces", "gloves", _sealed_gloves(f"tbw_{s}_guard_vambraces", p_brz, P("c2_peat_umber", 0.05, fabric="leather.cuir_bouilli"), finger_paint=p_brz)))
    trt5, btt5 = lib.tucked_trousers_and_boots(f"tbw_{s}_guard_trews", f"tbw_{s}_guard_greaves", p_chak_t, p_brz, p_brz, paint_cuff=p_reed, boot_top=0.46)
    tas_t5 = hinged_tassets(f"tbw_{s}_guard_tas", p_reed, trim_paint=p_brz, lames=3, ease=0.024)
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_guard_trews", "Reed-Lake Awayo Trews & Plaited-Totora Tassets", "legs", [trt5, tas_t5], legged=True))
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_guard_greaves", "Reed-Lake Bronze-Shod Marsh Watchtower Greave-Boots", "feet", btt5))
    items.append(compile_c2_piece("tabisti", f"tbw_{s}_guard_quiver", "Reed-Lake Plaited-Totora Javelin & Signal-Reed Quiver", "back", lib.build_quiver_or_case_back(f"tbw_{s}_guard_quiver", tt5, p_chak_t, p_reed, p_brz, fletch_paint=p_chak_r)))

    # --- Hero #5: `tabisti.hero_ahedman_of_liikofi` (STRICTLY ZERO SALVAGE! Zsolnay eosin glaze & silk brocade) ---
    p_ah_silk = P("c2_alasho_indigo", 0.03, [
        B("bottom", 0.0, 0.095, "c2_chakana_uncu", "c2_zsolnay_gold", "c2_zsolnay_eosin", 0.07),
    ], panels=[PN(0.06, 0.94, "c2_chakana_uncu", "c2_zsolnay_gold", "c2_alasho_indigo", 0.24)], fabric="cloth.silk.shot")
    p_ah_zsol = P("c2_zsolnay_eosin", 0.02, [B("bottom", 0.0, 0.020, "solid", "c2_zsolnay_gold")], fabric="ceramic.mask.porcelain")
    p_ah_gilt = P("c2_zsolnay_gold", 0.02, fabric="metal.gold")

    ha_b = _spherical_skull_bowl(f"c2h_{s}_ahedman_crown_b", p_ah_silk, f_brow=0.62, ease=0.020, bulge=0.015)
    ha_r = _brow_band(f"c2h_{s}_ahedman_crown_r", p_ah_zsol, f0=0.61, f1=0.83, ease=0.025, flare=0.008)
    ha_r.custom_pbr_fn = pbr_zsolnay_silk_brocade("#142352")
    ha_v = _outside_in_litham_veil(f"c2h_{s}_ahedman_crown_v", p_ah_silk)
    ha_fib = rosette(f"c2h_{s}_ahedman_fibula", a + (b - a) * 0.74 - bk * 0.125, -bk, up, 0.024, p_ah_gilt, n=14, thick=0.009, rigid_joint="Head")
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_ahedman_tagelmust", "Ahedman of Liikofi Zsolnay-Eosin & Alasho-Silk Tagelmust", "head", [ha_b, ha_r, ha_v, ha_fib], covers_hair=True, covers_face=True))

    ta_trunk = torso_tube(f"c2h_{s}_ahedman_khalat_t", core.TOP - 0.008, core.KNEE + 0.03, 0.020, p_ah_silk, n=48, rows=20, hang_from=core.WAIST - 0.02, flare=0.15, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    ta_trunk.custom_pbr_fn = pbr_zsolnay_silk_brocade("#142352")
    ta_slv = lib.tapered_sleeves(f"c2h_{s}_ahedman_khalat", p_ah_silk)
    lib.pre_expand_trunk_for_sleeves(ta_trunk, ta_slv)
    ta_yoke = lib.proud_collar_shawl(f"c2h_{s}_ahedman_yoke", 0.115, p_ah_zsol, [ta_trunk])
    ta_yoke.custom_pbr_fn = pbr_zsolnay_silk_brocade("#186458")
    ta_sash = lib.proud_sash_baldric(f"c2h_{s}_ahedman_sash", p_ah_gilt, [ta_trunk, ta_yoke], width=0.056)
    ta_blt = lib.proud_waist_belt(f"c2h_{s}_ahedman_belt", core.WAIST - 0.032, core.WAIST + 0.024, p_ah_gilt, [ta_trunk, ta_yoke, ta_sash])
    ta_h = compile_c2_piece("tabisti", f"c2h_{s}_ahedman_khalat", "Ahedman of Liikofi Zero-Salvage Zsolnay & Silk-Tocapu Khalat", "torso", [ta_trunk, ta_slv, ta_yoke, ta_sash, ta_blt])
    items.append(ta_h)
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_ahedman_cuffs", "Ahedman of Liikofi Eosin-Glazed Zsolnay & Gold Cuffs", "gloves", _sealed_gloves(f"c2h_{s}_ahedman_cuffs", p_ah_zsol, P("c2_zsolnay_ruby", 0.03, fabric="leather.polished"), finger_paint=p_ah_gilt)))
    tra, bta = lib.tucked_trousers_and_boots(f"c2h_{s}_ahedman_serouel", f"c2h_{s}_ahedman_boots", p_ah_silk, p_ah_gilt, P("c2_zsolnay_ruby", 0.03, fabric="leather.polished"), paint_cuff=p_ah_zsol, bag=0.020, boot_top=0.44)
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_ahedman_serouel", "Ahedman of Liikofi Voluminous Alasho-Silk Serouel", "legs", tra, legged=True))
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_ahedman_boots", "Ahedman of Liikofi Ruby-Tooled & Zsolnay Court Boots", "feet", bta))
    cp_a = lib.dorsal_cloth_cape(f"c2h_{s}_ahedman_burnous", ta_h, p_ah_silk, z_hem=core.KNEE + 0.04)
    cp_a[0].custom_pbr_fn = pbr_zsolnay_silk_brocade("#142352")
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_ahedman_burnous", "Ahedman of Liikofi Zsolnay-Bordered Silk Burnous", "back", cp_a))

    # --- Hero #6: `tabisti.hero_headman_of_the_altar` (Tin-mirror Vernacular Abyssal Headman) ---
    p_al_cyan = P("c2_cyber_cyan", 0.01, fabric="glass.moonglass.leaded")
    hl_b = _spherical_skull_bowl(f"c2h_{s}_altar_mitre_b", p_mir, f_brow=0.63, ease=0.0195, bulge=0.014)
    hl_b.custom_pbr_fn = pbr_tinmirror_ablacquer(lames=6)
    hl_r = _brow_band(f"c2h_{s}_altar_mitre_r", p_ablac, f0=0.62, f1=0.81, ease=0.024)
    hl_v = _outside_in_litham_veil(f"c2h_{s}_altar_mitre_v", p_mir)
    hl_gem = rosette(f"c2h_{s}_altar_crystal", a + (b - a) * 0.76 - bk * 0.125, -bk, up, 0.026, p_al_cyan, n=12, thick=0.012, rigid_joint="Head")
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_altar_mitre", "Headman of the Altar Tin-Mirror & Cyan-Halite Mitre", "head", [hl_b, hl_r, hl_v, hl_gem], covers_hair=True, covers_face=True))

    tl_trunk = torso_tube(f"c2h_{s}_altar_vestment_t", core.TOP - 0.008, core.KNEE + 0.04, 0.021, p_mir, n=48, rows=20, hang_from=core.WAIST - 0.02, flare=0.14, group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02)
    tl_trunk.custom_pbr_fn = pbr_tinmirror_ablacquer(lames=9, lacquer_hex="#590d14")
    tl_slv = lib.tapered_sleeves(f"c2h_{s}_altar_vestment", p_ablac)
    lib.pre_expand_trunk_for_sleeves(tl_trunk, tl_slv)
    tl_yoke = lib.proud_collar_shawl(f"c2h_{s}_altar_yoke", 0.116, p_ablac, [tl_trunk])
    tl_yoke.custom_pbr_fn = pbr_tinmirror_ablacquer(lames=4)
    tl_blt = lib.proud_waist_belt(f"c2h_{s}_altar_belt", core.WAIST - 0.032, core.WAIST + 0.024, p_mir, [tl_trunk, tl_yoke])
    al_anch, al_nrm = lib.anchor_on_part([tl_trunk, tl_yoke], chest_front(core.CHEST + 0.015, 0.032), sink=0.002)
    al_med = blob(f"c2h_{s}_altar_pectoral", al_anch, (0.058, 0.018, 0.058), p_al_cyan, n=14, rows=5, out=al_nrm, role="trinket")
    al_med.no_conform = True
    tl_h = compile_c2_piece("tabisti", f"c2h_{s}_altar_vestment", "Headman of the Altar Tin-Mirror & Crimson-Lacquer Vestment", "torso", [tl_trunk, tl_slv, tl_yoke, tl_blt, al_med])
    items.append(tl_h)
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_altar_gauntlets", "Headman of the Altar Hammered Tin-Mirror Gauntlets", "gloves", _sealed_gloves(f"c2h_{s}_altar_gauntlets", p_mir, p_ablac, finger_paint=p_mir)))
    trl, btl = lib.tucked_trousers_and_boots(f"c2h_{s}_altar_trousers", f"c2h_{s}_altar_greaves", p_ablac, p_mir, p_mir, paint_cuff=p_ablac, bag=0.016, boot_top=0.46)
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_altar_trousers", "Headman of the Altar Crimson abLacquer & Tifinagh Trousers", "legs", trl, legged=True))
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_altar_greaves", "Headman of the Altar Tin-Mirror Ceremonial Greave-Boots", "feet", btl))
    cp_l = lib.dorsal_cloth_cape(f"c2h_{s}_altar_mantle", tl_h, p_mir, z_hem=core.KNEE + 0.03)
    cp_l[0].custom_pbr_fn = pbr_tinmirror_ablacquer(lames=10, lacquer_hex="#590d14")
    items.append(compile_c2_piece("tabisti", f"c2h_{s}_altar_mantle", "Headman of the Altar Sacred Tin-Mirror Scale Mantle", "back", cp_l))
    return items


# ===========================================================================================================
# 4. COYOTE MEN (+3 DIGITIGRADE TIERS) + `hero_king_of_coyote_canyon` + `pc_howl_trickster_runner` (`0` GOLD!)
# ===========================================================================================================

def build_coyote_new_and_heroes_for_sex(s: str) -> List[Dict[str, Any]]:
    """STRICT TABOO: `0` golden feathers (`no-golden-feathers`), ear-notched `mod_head_coyote`, sacral-clear
    `mod_tail_coyote`, `legged=False` open-seat kilts & hock-free `mod_legs_coyote` digitigrade wraps!"""
    items: List[Dict[str, Any]] = []
    a, b, up, bk, _ = head_frame()
    p_ostrich = P("c2_ostrich_white", 0.08, panels=[PN(0.0, 1.0, "c2_ostrich_plume", "c2_ostrich_black", "c2_ostrich_white", 0.24)], fabric="plumage.feathers.raptor")
    p_turq = P("c2_coy_turq", 0.05, [B("bottom", 0.0, 0.30, "c2_coy_turq_mos", "c2_coy_jasper", "c2_coy_turq", 0.14)], panels=[PN(0.08, 0.92, "c2_coy_turq_mos", "c2_coy_emerald", "c2_coy_turq", 0.22)], fabric="stone.ammolite.opalshell")
    p_brz = P("c2_coy_bronze", 0.05, [B("bottom", 0.0, 0.26, "c2_coy_frieze", "c2_coy_malachite", "c2_coy_bronze", 0.14)], fabric="metal.bronze")
    p_buck = P("c2_coy_buckskin", 0.08, [B("bottom", 0.0, 0.24, "c2_coy_runner_wv", "c2_coy_turq", "c2_coy_buckskin", 0.14)], fabric="leather.buckskin")
    p_kilim = P("c2_coy_agave", 0.08, [B("bottom", 0.0, 0.24, "c2_hum_contour", "c2_coy_turq", "c2_saffron_lichen", 0.12)], panels=[PN(0.08, 0.92, "c2_coy_kilim", "c2_saffron_lichen", "c2_coy_agave", 0.24)], fabric="cloth.cotton.coarse")
    p_brig = P("c2_coy_jasper", 0.06, [B("bottom", 0.0, 0.22, "c2_coy_frieze", "c2_coy_turq", "c2_coy_bronze_dk", 0.14)], panels=[PN(0.08, 0.92, "c2_coy_jasper_br", "c2_coy_impactite", "c2_coy_jasper", 0.24)], fabric="armor.lamellar.rawhide")
    p_purp = P("c2_coy_purple", 0.06, [B("bottom", 0.0, 0.08, "c2_hum_contour", "c2_coy_turq", "c2_coy_purple", 0.06)], panels=[PN(0.06, 0.94, "c2_coy_frieze", "c2_coy_orchid", "c2_coy_purple", 0.22)], fabric="cloth.wool.hoar_orchil")

    # --- Tier C1: `ostrich_plume_herder` (with Verlet ostrich plume tassels, `0` golden feathers!) ---
    hc1_ring = _coyote_brow_circlet(f"cyw_{s}_herder_fillet_r", p_buck, f0=0.64, f1=0.74)
    p0_c1, _ = lib.anchor_on_part(hc1_ring, a + (b - a) * 0.70 + bk * 0.11, sink=0.003)
    hc1_pl = horn(f"cyw_{s}_herder_plume", [p0_c1, p0_c1 + up * 0.08 + bk * 0.025, p0_c1 + up * 0.15 + bk * 0.055], 0.019, 0.005, p_ostrich, n=10, rows=7, rigid_joint="Head")
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_herder_fillet", "Coyote Ostrich-Herder Ear-Clear Buckskin & Plume Fillet", "head", [hc1_ring, hc1_pl], coyote_beast=True))

    tc1_tr, tc1_col = _coyote_sacral_tunic(f"cyw_{s}_herder_tunic", p_kilim, p_turq)
    tc1_slv = lib.tapered_sleeves(f"cyw_{s}_herder_tunic", p_buck, end="elbow")
    lib.pre_expand_trunk_for_sleeves(tc1_tr, tc1_slv)
    tc1_yoke = lib.proud_collar_shawl(f"cyw_{s}_herder_yoke", 0.108, p_buck, [tc1_tr])
    tc1_blt = lib.proud_waist_belt(f"cyw_{s}_herder_belt", core.WAIST - 0.018, core.WAIST + 0.022, p_turq, [tc1_tr, tc1_yoke], sacral_arch=0.024)
    tc1 = compile_c2_piece("coyote_men", f"cyw_{s}_herder_tunic", "Coyote Ostrich-Herder Kilim & Buckskin Sacral-Clear Tunic", "torso", [tc1_tr, tc1_slv, tc1_col, tc1_yoke, tc1_blt], coyote_beast=True)
    items.append(tc1)
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_herder_wraps", "Coyote Ostrich-Herder Buckskin & Turquoise Wrist-Guards", "gloves", _coyote_vambraces(f"cyw_{s}_herder_wraps", p_buck, boss_paint=p_turq, ease=0.013), coyote_beast=True))
    kc1_parts = _dine_tail_clear_kilt(f"cyw_{s}_herder_kilt", p_buck, p_kilim, p_turq, boss_paint=p_brz)
    kc1_tassels = coyote_verlet_ostrich_tassels(f"cyw_{s}_herder_kilt", kc1_parts[0], p_ostrich, n_tassels=4)
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_herder_kilt", "Coyote Herder Split-Kilt with Verlet Ostrich-Plume Tassels", "legs", kc1_parts + kc1_tassels, coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_herder_greaves", "Coyote Herder Paw-Open Digitigrade Hock-Free Wraps", "feet", _digitigrade_hock_wraps(f"cyw_{s}_herder_greaves", p_buck, p_kilim), coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_herder_standards", "Coyote Herder Twin Dorsal Black-and-White Ostrich Standards", "back", _coyote_ostrich_standards_back(f"cyw_{s}_herder_standards", tc1, p_buck, p_brz, p_ostrich), coyote_beast=True))

    # --- Tier C2: `howl_relay_runner` ---
    hc2_ring = _coyote_brow_circlet(f"cyw_{s}_relay_fillet_r", p_turq, f0=0.65, f1=0.74)
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_relay_fillet", "Howl-Relay Runner Turquoise & Hum-Contour Brow-Fillet", "head", [hc2_ring], coyote_beast=True))
    tc2 = compile_c2_piece("coyote_men", f"cyw_{s}_relay_harness", "Howl-Relay Runner Open-Pelt Turquoise & Kilim Sprint Harness", "torso", _coyote_open_pelt_harness(f"cyw_{s}_relay_harness", p_turq, p_kilim, p_brz, p_kilim), open_torso=True, coyote_beast=True)
    items.append(tc2)
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_relay_bracers", "Howl-Relay Runner Lightweight Pronghorn Bracers", "gloves", _coyote_vambraces(f"cyw_{s}_relay_bracers", p_kilim, boss_paint=p_turq, ease=0.012), coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_relay_kilt", "Howl-Relay Runner Tail-Clear Turquoise Sprint Kilt", "legs", _dine_tail_clear_kilt(f"cyw_{s}_relay_kilt", p_turq, p_kilim, p_buck, boss_paint=p_turq, flare=0.072), coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_relay_wraps", "Howl-Relay Runner Hock-Free Digitigrade Sprint Wraps", "feet", _digitigrade_hock_wraps(f"cyw_{s}_relay_wraps", p_turq, p_buck, f_bot=0.18, f_top=0.56), coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_relay_case", "Howl-Relay Runner Dorsal Hum-Tablet & Signal-Horn Case", "back", lib.build_quiver_or_case_back(f"cyw_{s}_relay_case", tc2, p_buck, p_turq, p_brz, n_projectiles=0), coyote_beast=True))

    # --- Tier C3: `lok_gate_bronze_centurion` ---
    hc3_casq = _coyote_ear_notched_casque(f"cyw_{s}_centurion_helm_c", p_brz, ease=0.0085)
    p0_c3, _ = lib.anchor_on_part(hc3_casq, a + (b - a) * 0.72 + bk * 0.10, sink=0.003)
    hc3_pl = horn(f"cyw_{s}_centurion_crest", [p0_c3, p0_c3 + up * 0.09 + bk * 0.02, p0_c3 + up * 0.16 + bk * 0.06], 0.022, 0.006, p_ostrich, n=10, rows=7, rigid_joint="Head")
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_centurion_helm", "Lok-Hau Outland-Gate Ear-Notched Tin-Bronze Centurion Casque", "head", [hc3_casq, hc3_pl], coyote_beast=True))

    tc3_tr, tc3_col = _coyote_sacral_tunic(f"cyw_{s}_centurion_lorica", p_brz, p_turq)
    tc3_slv = lib.tapered_sleeves(f"cyw_{s}_centurion_lorica", p_brig, end="elbow")
    lib.pre_expand_trunk_for_sleeves(tc3_tr, tc3_slv)
    tc3_yoke = lib.proud_collar_shawl(f"cyw_{s}_centurion_yoke", 0.114, p_turq, [tc3_tr])
    tc3_pld = [pauldron(f"cyw_{s}_centurion_pld_{sd[0]}", sd, p_brz, reach=0.32, ease=0.024) for sd in (L, R)]
    tc3_blt = lib.proud_waist_belt(f"cyw_{s}_centurion_belt", core.WAIST - 0.018, core.WAIST + 0.022, p_brig, [tc3_tr, tc3_yoke], sacral_arch=0.024)
    tc3 = compile_c2_piece("coyote_men", f"cyw_{s}_centurion_lorica", "Lok-Hau Tin-Bronze & Jasper-Brigandine Gate Centurion Lorica", "torso", [tc3_tr, tc3_slv, tc3_col, tc3_yoke, tc3_pld, tc3_blt], coyote_beast=True)
    items.append(tc3)
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_centurion_vambraces", "Lok-Hau Tin-Bronze & Turquoise Gate Centurion Vambraces", "gloves", _coyote_vambraces(f"cyw_{s}_centurion_vambraces", p_brz, boss_paint=p_turq, ease=0.014), coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_centurion_pteruges", "Lok-Hau Tail-Clear Tin-Bronze Pteruges War-Kilt", "legs", _dine_tail_clear_kilt(f"cyw_{s}_centurion_pteruges", p_brz, p_brig, p_turq, boss_paint=p_brz), coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_centurion_greaves", "Lok-Hau Hock-Free Digitigrade Tin-Bronze Shin-Greaves", "feet", _digitigrade_hock_wraps(f"cyw_{s}_centurion_greaves", p_brz, p_turq, f_bot=0.16, f_top=0.60), coyote_beast=True))
    cpc3 = lib.dorsal_cloth_cape(f"cyw_{s}_centurion_cloak", tc3, p_purp, z_hem=core.CROTCH + 0.04)
    items.append(compile_c2_piece("coyote_men", f"cyw_{s}_centurion_cloak", "Lok-Hau Orchil-Purple & Frieze Centurion War-Cloak", "back", cpc3, coyote_beast=True))

    # --- Hero #1: `coyote_men.hero_king_of_coyote_canyon` (Purple wool megaron cloak & turquoise/emerald mosaic collar, `0` gold!) ---
    hk_casq = _coyote_ear_notched_casque(f"c2h_{s}_coyking_crown_c", p_brz, ease=0.0088)
    hk_casq.custom_pbr_fn = pbr_coyote_turquoise_emerald_mosaic("#a66636")
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_coyking_crown", "King of the Tiers Ear-Notched Emerald & Turquoise Mosaic Crown", "head", [hk_casq], coyote_beast=True))

    tk_tr, tk_col = _coyote_sacral_tunic(f"c2h_{s}_coyking_tunic", p_purp, p_turq)
    tk_slv = lib.tapered_sleeves(f"c2h_{s}_coyking_tunic", p_purp)
    lib.pre_expand_trunk_for_sleeves(tk_tr, tk_slv)
    tk_collar = lib.proud_collar_shawl(f"c2h_{s}_coyking_mosaic_collar", 0.122, p_turq, [tk_tr], drop=0.098)
    tk_collar.custom_pbr_fn = pbr_coyote_turquoise_emerald_mosaic("#a66636")
    tk_blt = lib.proud_waist_belt(f"c2h_{s}_coyking_belt", core.WAIST - 0.018, core.WAIST + 0.024, p_brz, [tk_tr, tk_collar], sacral_arch=0.024)
    tk_blt.custom_pbr_fn = pbr_coyote_turquoise_emerald_mosaic("#a66636")
    tk_h = compile_c2_piece("coyote_men", f"c2h_{s}_coyking_tunic", "King of Coyote Canyon Purple-Wool Tunic & Emerald-Turquoise Mosaic Collar", "torso", [tk_tr, tk_slv, tk_col, tk_collar, tk_blt], coyote_beast=True)
    items.append(tk_h)
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_coyking_vambraces", "King of Coyote Canyon Tin-Bronze & Emerald Mosaic Vambraces", "gloves", _coyote_vambraces(f"c2h_{s}_coyking_vambraces", p_brz, boss_paint=p_turq, ease=0.014), coyote_beast=True))
    kk_parts = _dine_tail_clear_kilt(f"c2h_{s}_coyking_kilt", p_brz, p_purp, p_turq, boss_paint=p_brz)
    kk_parts[2].custom_pbr_fn = pbr_coyote_turquoise_emerald_mosaic("#a66636")
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_coyking_kilt", "King of Coyote Canyon Purple-Wool & Emerald-Mosaic Royal Kilt", "legs", kk_parts, coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_coyking_greaves", "King of Coyote Canyon Hock-Free Bronze & Turquoise Royal Greaves", "feet", _digitigrade_hock_wraps(f"c2h_{s}_coyking_greaves", p_brz, p_turq), coyote_beast=True))
    cp_k = lib.dorsal_cloth_cape(f"c2h_{s}_coyking_cloak", tk_h, p_purp, z_hem=core.CROTCH + 0.02)
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_coyking_cloak", "King of Coyote Canyon Royal Orchil-Purple Wool Megaron Cloak", "back", cp_k, coyote_beast=True))

    # --- Hero #2: `coyote_men.pc_howl_trickster_runner` (First-ever recruitable `coyote_men` PC! `0` gold!) ---
    p_imp = P("c2_coy_impactite", 0.04, [B("bottom", 0.0, 0.22, "c2_hum_contour", "c2_coy_turq", "c2_coy_impactite", 0.14)], fabric="stone.obsidian.pancake_flaked")
    hp_ring = _coyote_ear_notched_casque(f"c2h_{s}_trickster_cowl_c", p_imp, ease=0.0082)
    p0_hp, _ = lib.anchor_on_part(hp_ring, a + (b - a) * 0.72 + bk * 0.11, sink=0.003)
    hp_pl = horn(f"c2h_{s}_trickster_plume", [p0_hp, p0_hp + up * 0.08 + bk * 0.03, p0_hp + up * 0.15 + bk * 0.06], 0.018, 0.005, p_ostrich, n=10, rows=7, rigid_joint="Head")
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_trickster_cowl", "Howl Trickster-Runner Ear-Notched Impactite & Turquoise Cowl", "head", [hp_ring, hp_pl], coyote_beast=True))

    tp_h = compile_c2_piece("coyote_men", f"c2h_{s}_trickster_harness", "Howl Trickster-Runner Impactite & Turquoise Pelt-Harness", "torso", _coyote_open_pelt_harness(f"c2h_{s}_trickster_harness", p_brig, p_turq, p_imp, p_purp), open_torso=True, coyote_beast=True)
    items.append(tp_h)
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_trickster_bracers", "Howl Trickster-Runner Impactite & Turquoise Duelist Bracers", "gloves", _coyote_vambraces(f"c2h_{s}_trickster_bracers", p_imp, boss_paint=p_turq, ease=0.013), coyote_beast=True))
    kp_parts = _dine_tail_clear_kilt(f"c2h_{s}_trickster_kilt", p_imp, p_brig, p_turq, boss_paint=p_brz)
    kp_tassels = coyote_verlet_ostrich_tassels(f"c2h_{s}_trickster_kilt", kp_parts[0], p_ostrich, n_tassels=2)
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_trickster_kilt", "Howl Trickster-Runner Verlet-Plumed Impactite Skirmisher Kilt", "legs", kp_parts + kp_tassels, coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_trickster_wraps", "Howl Trickster-Runner Hock-Free Impactite Sprint Wraps", "feet", _digitigrade_hock_wraps(f"c2h_{s}_trickster_wraps", p_imp, p_turq), coyote_beast=True))
    items.append(compile_c2_piece("coyote_men", f"c2h_{s}_trickster_quiver", "Howl Trickster-Runner Dorsal Bow-Quiver & Hum-Scroll Case", "back", lib.build_quiver_or_case_back(f"c2h_{s}_trickster_quiver", tp_h, p_brig, p_imp, p_turq, fletch_paint=p_ostrich), coyote_beast=True))
    return items


# ===========================================================================================================
# 5. NON-DESTRUCTIVE `tier_patches` BUILDER (WIRES ALL NEW/REPLACEMENT PROPS + NEW TIERS + 5 HEROES/PC)
# ===========================================================================================================

def build_all_c2_tier_patches() -> List[Dict[str, Any]]:
    """Build `tier_patches` for `xanadu_expats`, `northern_pass_caravaneers`, `dasri`, `tabisti`, and `coyote_men`.
    Every `people_id` keeps `0 < sum(positive patch shares) < 0.95` (even combined with existing `out/*.json`
    patches like `z_tabisti_mercenary_company_manifest.json`!) and places all `0.0` heroes/PCs strictly LAST."""
    patches: List[Dict[str, Any]] = []
    peoples_doc = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]}
    out_dir = HERE / "out"

    # -------------------------------------------------------------------------------------------------------
    # A. `xanadu_expats` prop-slot upgrades (eliminates borrowed foreign props; sum = 0.48 < 0.95)
    # -------------------------------------------------------------------------------------------------------
    zyq_p = out_dir / "z_yuni_qiblai_full_manifest.json"
    xe_src = json.loads(zyq_p.read_text(encoding="utf-8"))["people"] if zyq_p.exists() else peoples_doc["xanadu_expats"]
    xe_weights = {tid: float(w) for tid, w in xe_src["tiers"]}
    xe_hold_updates = {
        "xan_yuni_envoy":     {"R": "soundgrid_stylus", "L": "xexp_yuni_credential_volt_scroll"},
        "xan_geo_concession": {"R": "xexp_crude_hydrometer_thief", "L": "xexp_concession_royalty_ledger"},
        "xan_izani_banker":   {"R": "xexp_serai_treaty_touchstone_case", "L": "xan_mint_assay_balance"},
        "xan_pearl_comprador": {"R": "celadon_tea_bowl", "L": "xexp_ring_sea_pearl_casket"},
        "xan_citadel_envoy":  {"R": "xexp_eternian_ambassador_paiza"},
    }
    for tid, new_hold in xe_hold_updates.items():
        mo = copy.deepcopy(xe_src["outfits"]["male"][tid])
        fo = copy.deepcopy(xe_src["outfits"]["female"][tid])
        mo["hold"] = copy.deepcopy(new_hold)
        fo["hold"] = copy.deepcopy(new_hold)
        patches.append({
            "people_id": "xanadu_expats",
            "tier_id": tid,
            "share": xe_weights[tid],
            "label": str(xe_src["tier_labels"][tid]),
            "male": mo,
            "female": fo,
        })

    # -------------------------------------------------------------------------------------------------------
    # B. `northern_pass_caravaneers` 5 placeholder prop replacements (`lantern`/`goad`/`scroll`/`feedbag`/`sack`; sum = 0.60 < 0.95)
    # -------------------------------------------------------------------------------------------------------
    npc_src = peoples_doc["northern_pass_caravaneers"]
    npc_weights = {tid: float(w) for tid, w in npc_src["tiers"]}
    npc_hold_updates = {
        "royal_subsidy_purser":    {"L": "abacus_ledger", "R": "car_horn_pane_storm_lantern"},
        "cempu_yak_teamster":      {"R": "car_brass_ring_yak_goad", "L": "car_woven_nosebag_oats"},
        "serai_soda_factor":       {"L": "salt_assay_scale", "R": "car_brass_ring_yak_goad"},
        "leng_qiviut_outlander":   {"R": "msh_khaayken_spear", "L": "car_horn_pane_storm_lantern"},
        "pioneer_line_courier":    {"R": "car_horn_pane_storm_lantern", "L": "car_waxed_waybill_scroll_tube"},
        "cut_contraband_smuggler": {"R": "car_brass_ring_yak_goad", "L": "car_corded_burlap_bale_sack"},
    }
    for tid, new_hold in npc_hold_updates.items():
        mo = copy.deepcopy(npc_src["outfits"]["male"][tid])
        fo = copy.deepcopy(npc_src["outfits"]["female"][tid])
        mo["hold"] = copy.deepcopy(new_hold)
        fo["hold"] = copy.deepcopy(new_hold)
        patches.append({
            "people_id": "northern_pass_caravaneers",
            "tier_id": tid,
            "share": npc_weights[tid],
            "label": str(npc_src["tier_labels"][tid]),
            "male": mo,
            "female": fo,
        })

    # -------------------------------------------------------------------------------------------------------
    # C. `dasri`: wire `dasri_herd_goad_stick` on `clan_herder` + 2 new tiers (`sum = 0.17 < 0.95`)
    # -------------------------------------------------------------------------------------------------------
    dsr_src = json.loads((out_dir / "dasri_manifest.json").read_text(encoding="utf-8"))["people"]
    dsr_weights = {tid: float(w) for tid, w in dsr_src["tiers"]}
    for tid, nh in (("clan_herder", {"R": "dasri_herd_goad_stick", "L": "msh_dasri_oryx_buckler"}),):
        mo = copy.deepcopy(dsr_src["outfits"]["male"][tid])
        fo = copy.deepcopy(dsr_src["outfits"]["female"][tid])
        mo["hold"] = copy.deepcopy(nh)
        fo["hold"] = copy.deepcopy(nh)
        patches.append({"people_id": "dasri", "tier_id": tid, "share": round(dsr_weights[tid] * 0.90, 6), "label": str(dsr_src["tier_labels"][tid]), "male": mo, "female": fo})

    dasri_new_specs = [
        ("solta_brine_raker", 0.04, "SoltaSabkha Evaporite-Pan Brine-Raker", lambda s: {
            "head": f"dsw_{s}_raker_sunhat", "torso": f"dsw_{s}_raker_tunic", "gloves": f"dsw_{s}_raker_mitts",
            "legs": f"dsw_{s}_raker_sirwal", "feet": f"dsw_{s}_raker_sandals", "back": f"dsw_{s}_raker_basket",
            "hold": {"R": "dasri_halite_adze", "L": "dasri_tannur_date_flatbread"},
        }),
        ("jabal_nahhas_artisan", 0.04, "Jabal Suq al-Nahhas Tinned-Copper & Jambiya Artisan", lambda s: {
            "head": f"dsw_{s}_nahhas_cap", "torso": f"dsw_{s}_nahhas_apron", "gloves": f"dsw_{s}_nahhas_gloves",
            "legs": f"dsw_{s}_nahhas_sirwal", "feet": f"dsw_{s}_nahhas_boots", "back": f"dsw_{s}_nahhas_rack",
            "hold": {"R": "msh_dasri_silver_jambiya", "L": "msh_dasri_jambiya_sheath"},
        }),
    ]
    for tid, sh, lbl, fn_o in dasri_new_specs:
        patches.append({"people_id": "dasri", "tier_id": tid, "share": sh, "label": lbl, "male": fn_o("m"), "female": fn_o("f")})

    # -------------------------------------------------------------------------------------------------------
    # D. `tabisti`: wire unarmed legacy craft/altar tiers + 5 new tiers (`0.20 mercs + 0.36 = 0.56 < 0.95`!)
    # -------------------------------------------------------------------------------------------------------
    tab_src = json.loads((out_dir / "tabisti_manifest.json").read_text(encoding="utf-8"))["people"]
    tab_weights = {tid: float(w) for tid, w in tab_src["tiers"]}
    tab_hold_updates = {
        "reed_weaver":  {"R": "reed_totora_punt_pole"},
        "tin_smith":    {"R": "abyss_tinmirror_rivet_hammer"},
        "altar_priest": {"L": "abyss_crystal_altar_censer"},
    }
    for tid, nh in tab_hold_updates.items():
        mo = copy.deepcopy(tab_src["outfits"]["male"][tid])
        fo = copy.deepcopy(tab_src["outfits"]["female"][tid])
        mo["hold"] = copy.deepcopy(nh)
        fo["hold"] = copy.deepcopy(nh)
        patches.append({"people_id": "tabisti", "tier_id": tid, "share": round(tab_weights[tid] * 0.85, 6), "label": str(tab_src["tier_labels"][tid]), "male": mo, "female": fo})

    tabisti_new_specs = [
        ("abyss_salvage_scavenger", 0.03, "East Abyss Container-Laminar & Sailcloth Relic Scavenger", lambda s: {
            "head": f"tbw_{s}_scav_helm", "torso": f"tbw_{s}_scav_cuirass", "gloves": f"tbw_{s}_scav_bracers",
            "legs": f"tbw_{s}_scav_trousers", "feet": f"tbw_{s}_scav_boots", "back": f"tbw_{s}_scav_drum",
            "hold": {"R": "abyss_tinmirror_rivet_hammer", "L": "abyss_saltrice_fish_skewer"},
        }),
        ("abyss_sailcloth_townsfolk", 0.03, "Ibisen & Mungo Bleached-Sailcloth Shore Townsfolk", lambda s: {
            "head": f"tbw_{s}_town_turban", "torso": f"tbw_{s}_town_tunic", "gloves": f"tbw_{s}_town_wraps",
            "legs": f"tbw_{s}_town_serouel", "feet": f"tbw_{s}_town_sandals", "back": f"tbw_{s}_town_qepi",
            "hold": {"R": "abyss_palm_toddy_calabash", "L": "abyss_saltrice_fish_skewer"},
        }),
        ("abyss_tinmirror_archon", 0.03, "Vernacular Abyssal Tin-Mirror & Crimson-Lacquer Archon", lambda s: {
            "head": f"tbw_{s}_archon_crown", "torso": f"tbw_{s}_archon_robe", "gloves": f"tbw_{s}_archon_gauntlets",
            "legs": f"tbw_{s}_archon_serouel", "feet": f"tbw_{s}_archon_boots", "back": f"tbw_{s}_archon_mantle",
            "hold": {"R": "msh_tabisti_takouba_sword", "L": "abyss_crystal_altar_censer"},
        }),
        ("reedlake_mudhif_elder", 0.03, "Reed-Lake Chakana & Bronze-Fish Mudhif Council Elder", lambda s: {
            "head": f"tbw_{s}_elder_montera", "torso": f"tbw_{s}_elder_uncu", "gloves": f"tbw_{s}_elder_cuffs",
            "legs": f"tbw_{s}_elder_wara", "feet": f"tbw_{s}_elder_boots", "back": f"tbw_{s}_elder_mantle",
            "hold": {"R": "reed_totora_punt_pole"},
        }),
        ("reedlake_watchtower_guard", 0.03, "Reed-Lake Totora-Laminar Marsh Watchtower Guard", lambda s: {
            "head": f"tbw_{s}_guard_helm", "torso": f"tbw_{s}_guard_uncu", "gloves": f"tbw_{s}_guard_vambraces",
            "legs": f"tbw_{s}_guard_trews", "feet": f"tbw_{s}_guard_greaves", "back": f"tbw_{s}_guard_quiver",
            "hold": {"R": "reed_harvesting_sickle", "L": "msh_tabisti_inka_square_shield"},
        }),
    ]
    for tid, sh, lbl, fn_o in tabisti_new_specs:
        patches.append({"people_id": "tabisti", "tier_id": tid, "share": sh, "label": lbl, "male": fn_o("m"), "female": fn_o("f")})

    # -------------------------------------------------------------------------------------------------------
    # E. `coyote_men`: replace borrowed props on 5 legacy tiers + 3 new digitigrade tiers (`sum = 0.445 < 0.95`)
    # -------------------------------------------------------------------------------------------------------
    coy_src = json.loads((out_dir / "coyote_men_manifest.json").read_text(encoding="utf-8"))["people"]
    coy_weights = {tid: float(w) for tid, w in coy_src["tiers"]}
    coy_hold_updates = {
        "tong_sunrise_antelope_runner": {"R": "coy_ostrich_egg_spout_flask", "L": "coy_snout_mutton_fungus_skewer"},
        "kam_peak_bronze_delver":       {"R": "coy_bronze_socketed_axe", "L": "coy_turquoise_contour_tablet"},
        "mesa_potter_mason":            {"R": "coy_contour_chisel_and_mallet", "L": "coy_turquoise_contour_tablet"},
        "lok_tierhound_gate_warden":    {"R": "coy_bronze_socketed_axe", "L": "msh_coyoteman_small_round_shield"},
        "hum_contour_singer_priest":    {"R": "coy_sacred_runner_plume_staff", "L": "coy_turquoise_contour_tablet"},
    }
    for tid, nh in coy_hold_updates.items():
        mo = copy.deepcopy(coy_src["outfits"]["male"][tid])
        fo = copy.deepcopy(coy_src["outfits"]["female"][tid])
        mo["hold"] = copy.deepcopy(nh)
        fo["hold"] = copy.deepcopy(nh)
        patches.append({"people_id": "coyote_men", "tier_id": tid, "share": round(coy_weights[tid] * 0.88, 6), "label": str(coy_src["tier_labels"][tid]), "male": mo, "female": fo})

    coyote_new_specs = [
        ("ostrich_plume_herder", 0.04, "Outlands Verlet-Plumed Pack-Ostrich Herder", lambda s: {
            "head": f"cyw_{s}_herder_fillet", "torso": f"cyw_{s}_herder_tunic", "gloves": f"cyw_{s}_herder_wraps",
            "legs": f"cyw_{s}_herder_kilt", "feet": f"cyw_{s}_herder_greaves", "back": f"cyw_{s}_herder_standards",
            "hold": {"R": "coy_bronze_harvest_sickle", "L": "coy_snout_mutton_fungus_skewer"},
        }),
        ("howl_relay_runner", 0.04, "Outlands Hum-Contour Howl-Relay Courier Runner", lambda s: {
            "head": f"cyw_{s}_relay_fillet", "torso": f"cyw_{s}_relay_harness", "gloves": f"cyw_{s}_relay_bracers",
            "legs": f"cyw_{s}_relay_kilt", "feet": f"cyw_{s}_relay_wraps", "back": f"cyw_{s}_relay_case",
            "hold": {"R": "coy_ostrich_egg_spout_flask", "L": "coy_snout_mutton_fungus_skewer"},
        }),
        ("lok_gate_bronze_centurion", 0.04, "Lok-Hau Outland-Gate Tin-Bronze Centurion", lambda s: {
            "head": f"cyw_{s}_centurion_helm", "torso": f"cyw_{s}_centurion_lorica", "gloves": f"cyw_{s}_centurion_vambraces",
            "legs": f"cyw_{s}_centurion_pteruges", "feet": f"cyw_{s}_centurion_greaves", "back": f"cyw_{s}_centurion_cloak",
            "hold": {"R": "coy_bronze_socketed_axe", "L": "coyote_ornate_shield"},
        }),
    ]
    for tid, sh, lbl, fn_o in coyote_new_specs:
        patches.append({"people_id": "coyote_men", "tier_id": tid, "share": sh, "label": lbl, "male": fn_o("m"), "female": fn_o("f")})

    # -------------------------------------------------------------------------------------------------------
    # F. 5 Zero-Share Named Heroes, Rulers & First-Ever Coyote Recruitable PC (STRICTLY LAST!)
    # (`hero_dalil_two_horns` is already placed last on `catch_twins_caravaneers` `people`!)
    # -------------------------------------------------------------------------------------------------------
    def _coy_king(s: str) -> Dict[str, Any]:
        return {
            "head": f"c2h_{s}_coyking_crown", "torso": f"c2h_{s}_coyking_tunic", "gloves": f"c2h_{s}_coyking_vambraces",
            "legs": f"c2h_{s}_coyking_kilt", "feet": f"c2h_{s}_coyking_greaves", "back": f"c2h_{s}_coyking_cloak",
            "hold": {"R": "msh_coyoteman_impactite_macana", "L": "coyote_ornate_shield"},
            "char_type": "important_npc", "type": "important_npc", "role": "important_npc",
            "morph": {"age": 0.52, "muscle": 0.68, "weight": 0.34, "proportion": 0.58},
        }

    def _coy_pc(s: str) -> Dict[str, Any]:
        return {
            "head": f"c2h_{s}_trickster_cowl", "torso": f"c2h_{s}_trickster_harness", "gloves": f"c2h_{s}_trickster_bracers",
            "legs": f"c2h_{s}_trickster_kilt", "feet": f"c2h_{s}_trickster_wraps", "back": f"c2h_{s}_trickster_quiver",
            "hold": {"R": "msh_coyoteman_impactite_macana", "L": "msh_coyoteman_small_round_shield"},
            "char_type": "pc", "type": "pc", "role": "pc",
            "morph": {"age": 0.28, "muscle": 0.64, "weight": 0.22, "proportion": 0.56},
        }

    def _shaykh_hero(s: str) -> Dict[str, Any]:
        return {
            "head": f"c2h_{s}_shaykh_imama", "torso": f"c2h_{s}_shaykh_bisht", "gloves": f"c2h_{s}_shaykh_cuffs",
            "legs": f"c2h_{s}_shaykh_sirwal", "feet": f"c2h_{s}_shaykh_boots", "back": f"c2h_{s}_shaykh_mantle",
            "hold": {"R": "msh_dasri_silver_jambiya", "L": "msh_dasri_jambiya_sheath"},
            "char_type": "important_npc", "type": "important_npc", "role": "important_npc",
            "ancestry": {"caucasian": 0.62, "african": 0.30, "asian": 0.08},
            "skin": ["#a8744e"], "hair_colors": ["#d4d0c8"], "eye_colors": ["#3c2a1e"],
            "morph": {"age": 0.62, "muscle": 0.38, "weight": 0.28, "proportion": 0.54},
        }

    def _ahedman_hero(s: str) -> Dict[str, Any]:
        return {
            "head": f"c2h_{s}_ahedman_tagelmust", "torso": f"c2h_{s}_ahedman_khalat", "gloves": f"c2h_{s}_ahedman_cuffs",
            "legs": f"c2h_{s}_ahedman_serouel", "feet": f"c2h_{s}_ahedman_boots", "back": f"c2h_{s}_ahedman_burnous",
            "hold": {"R": "msh_tabisti_takouba_sword", "L": "msh_tabisti_adarga"},
            "char_type": "important_npc", "type": "important_npc", "role": "important_npc",
            "ancestry": {"african": 0.48, "caucasian": 0.38, "asian": 0.14},
            "skin": ["#8e5e3e"], "hair_colors": ["#1e1a18"], "eye_colors": ["#38281c"],
            "morph": {"age": 0.50, "muscle": 0.44, "weight": 0.20, "proportion": 0.55},
        }

    def _altar_hero(s: str) -> Dict[str, Any]:
        return {
            "head": f"c2h_{s}_altar_mitre", "torso": f"c2h_{s}_altar_vestment", "gloves": f"c2h_{s}_altar_gauntlets",
            "legs": f"c2h_{s}_altar_trousers", "feet": f"c2h_{s}_altar_greaves", "back": f"c2h_{s}_altar_mantle",
            "hold": {"R": "msh_tabisti_star_mace", "L": "abyss_crystal_altar_censer"},
            "char_type": "important_npc", "type": "important_npc", "role": "important_npc",
            "ancestry": {"african": 0.42, "asian": 0.34, "caucasian": 0.24},
            "skin": ["#986848"], "hair_colors": ["#2a2420"], "eye_colors": ["#2e4a52"],
            "morph": {"age": 0.56, "muscle": 0.46, "weight": 0.22, "proportion": 0.53},
        }

    patches.extend([
        {"people_id": "coyote_men", "tier_id": "hero_king_of_coyote_canyon", "share": 0.0, "label": "The King of Coyote Canyon · Sovereign of the Five Fires", "male": _coy_king("m"), "female": _coy_king("f")},
        {"people_id": "coyote_men", "tier_id": "pc_howl_trickster_runner", "share": 0.0, "label": "Howl Trickster-Runner · Outlands Scout-Duelist (PC)", "male": _coy_pc("m"), "female": _coy_pc("f")},
        {"people_id": "dasri", "tier_id": "hero_shaykh_of_jabal", "share": 0.0, "label": "The Paramount Shaykh of Jabal · Master of the Salt Trains", "male": _shaykh_hero("m"), "female": _shaykh_hero("f")},
        {"people_id": "tabisti", "tier_id": "hero_ahedman_of_liikofi", "share": 0.0, "label": "The Ahedman of Liikofi · Zsolnay-and-Silk Shore Sovereign", "male": _ahedman_hero("m"), "female": _ahedman_hero("f")},
        {"people_id": "tabisti", "tier_id": "hero_headman_of_the_altar", "share": 0.0, "label": "The Headman of the Altar · Keeper of the Tin-Mirror & Crystal Fire", "male": _altar_hero("m"), "female": _altar_hero("f")},
    ])
    return patches
