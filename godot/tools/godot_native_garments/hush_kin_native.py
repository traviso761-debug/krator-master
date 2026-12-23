#!/usr/bin/env python3
"""Godot-Native Hush-Kin (`hush_kin` · Handspeak Sanctuary Tribes of the Silent Vales) 1K PBR Wardrobe Suite
(`godot/tools/godot_native_garments/hush_kin_native.py`).

Implements the canonical Handspeak Sanctuary culture (`core/region/CROOK-RIA-SCOPE.md` §3.1, `kits/hush-kin/PLAN.md`):
  - `9` symmetric M+F tiers (`8` Silent-Vale Sanctuary crowd tiers summing to exact `Decimal("1.000000")`
    + `1` `0.0`-share Named Sanctuary Elder `npc_hushkin_bell_keeper` strictly LAST)
    = `54M + 54F = 108` rigged 1K PBR + `UV2`-beveled `.glb` + `.gshapes.bin` garments (`hsk_{m,f}_*`).
  - Strict Handspeak & Acoustic-Damping Dress Doctrine:
      * Sound-damping boiled/fulled wool (`cloth.felt.boiled`, `cloth.wool.fulled`), diamond-quilted felt wraps
        (`cloth.quilted.diamond`), and soft silk-lined collars/cuffs (`cloth.silk.slub`).
      * Fingerless / open-palm signing cuffs (`f0=0.56..0.97` forearm-to-wrist wraps with silk wrist-bands leaving
        all ten fingers and palms uncovered for fluent two-handed *Handspeak* signing).
      * Soft felt-soled silent shoes and quilted valley boots (`cloth.felt.boiled` + `leather.buckskin`).
      * Sawn nephrite lithophone chimes, clapperless *bianzhong* acoustic bells, snow-white milky truce-quartz tokens,
        and the Hush-Kin `hush-kin/open-palm-granite` cultural motif (`core/materials/patterns/hush-kin/open-palm-granite`).
      * `0%` noisy chainmail (`armor.mail.*`) and `0%` clanking iron/steel plate armor!

STRICT ISOLATION:
  - Writes ONLY `godot/tools/godot_native_garments/out/hush_kin_manifest.json` and
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/hsk_*` (`.glb` + `.gshapes.bin`).
  - Apply to overlay via `python3 godot/tools/godot_native_garments/patch_native_overlay.py out/hush_kin_manifest.json`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
import copy
from decimal import Decimal
import json
import math
from pathlib import Path
import sys
import time
from typing import Any, Dict, List, Sequence, Tuple

import numpy as np

HERE = Path(__file__).resolve().parent
GODOT_TOOLS_DIR = HERE.parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(GODOT_TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import bandits_cluster2_native as b8  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
import outlaw_bands_lib as ob  # noqa: E402
import sculpted_hero_kit as shk  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, chest_front, set_body, spine_at  # noqa: E402
from garments.paint import B, P, PN  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import brim  # noqa: E402
from garments.types.limbs import sleeve, trousers  # noqa: E402

CULTURE_ID = "hush_kin"
PREFIX = "hsk"

HSK_HEX: Dict[str, str] = {
    "hsk_mist_slate":   "#596570",
    "hsk_slate_dk":     "#39424b",
    "hsk_lichen_sage":  "#6f7e6c",
    "hsk_moss_dk":      "#475446",
    "hsk_hearth_oat":   "#cfc5b2",
    "hsk_felt_cream":   "#e5dfd2",
    "hsk_heather_ind":  "#454f6b",
    "hsk_dusk_plum":    "#634b5c",
    "hsk_silk_ivory":   "#ede8dc",
    "hsk_silk_teal":    "#557a7c",
    "hsk_silk_amber":   "#c79c5e",
    "hsk_nephrite":     "#3f7358",
    "hsk_nephrite_lt":  "#6da184",
    "hsk_truce_quartz": "#f2f1ec",
    "hsk_bell_bronze":  "#9e7b47",
    "hsk_soft_suede":   "#6b5848",
    "hsk_suede_dk":     "#493b30",
}

HSK_PATTERNS: Dict[str, str] = {
    "hsk_open_palm":  "hush-kin/open-palm-granite",
    "hsk_wave_quilt": "eternian/circuit-maze",
    "hsk_soft_band":  "common/mudcloth",
}

ALLOWED_HSK_PROPS: Dict[str, str] = {
    "fb_phonolite_lithophone_mallet": "R",
    "etn_calling_tuning_stave":       "R",
    "scv_felt_fulling_beater":        "R",
    "dlv_tungang_code_shutter_lamp":  "R",
    "kl_ikki_uncrowned_bell":         "R",
}

FORBIDDEN_NOISY_FABRICS = (
    "armor.mail",
    "metal.steel",
    "metal.iron",
    "armor.plate",
)


def compile_hsk_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    role: str = "civilian",
) -> Dict[str, Any]:
    assert gid.startswith("hsk_"), f"Hush-Kin piece ID must start with hsk_, got {gid}"
    for pt in parts:
        fab = str((getattr(pt, "paint", None) or {}).get("fabric", ""))
        for bad in FORBIDDEN_NOISY_FABRICS:
            assert bad not in fab, f"Forbidden noisy fabric '{fab}' on Hush-Kin piece {gid}!"
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=list(parts),
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
    )
    ent["role"] = role
    return ent


def open_palm_signing_cuffs(gid: str, p_wrap: Any, p_silk_band: Any, p_token: Any = None) -> List[Part]:
    """Fingerless, open-palm Handspeak signing cuffs: quilted/felted forearm wraps (`f0=0.56..0.94`) edged with a
    high-contrast silk wrist-band (`f0=0.88..0.97`) so hand shapes read crisply at signing range while leaving
    100% of the palms and fingers uncovered."""
    out: List[Part] = []
    for side_nm in (core.L, core.R):
        tag = side_nm[0]
        out.append(sleeve(f"{gid}_wrap_{tag}", side_nm, p_wrap, f0=0.56, f1=0.94, ease=0.012, flare=0.001, rows=7, n=20))
        out.append(sleeve(f"{gid}_silk_{tag}", side_nm, p_silk_band, f0=0.87, f1=0.97, ease=0.0145, flare=0.001, rows=4, n=20))
    return out


def sanctuary_token(name: str, hosts: Sequence[Part], target: np.ndarray, p_stone: Any, p_rim: Any, r: float = 0.030) -> List[Any]:
    """Flat soundless truce-quartz or sawn-nephrite open-palm medallion seated flush on felt/wool chest."""
    return ob.disc(name, hosts, target, r, p_stone, joint="Spine2", thick=0.006, boss_paint=p_rim, boss_r=r * 0.36)


def silent_legs_and_felt_shoes(
    gid: str,
    p_legs: Any,
    p_sole: Any,
    p_upper: Any,
    p_cuff: Any,
    wide_pleated: bool = False,
    boot_top: float = 0.34,
) -> Tuple[List[Part], List[Part]]:
    if wide_pleated:
        lg = shk.divided_skirt(f"{gid}_hak", p_legs, z_top=core.WAIST - 0.036, z_bot=core.ANKLE + 0.125, ease_waist=0.019, flare=0.048, pleat_amp=0.009)
        ft = list(boots(f"{gid}_shoes", p_sole, p_upper, top=0.30, cuff_paint=p_cuff, ease_top=0.013))
        return lg, ft
    lg = list(trousers(f"{gid}_legs", p_legs, ease=0.014, ease_end=0.008, bag=0.010, cuff=core.ANKLE + 0.026))
    ft = list(boots(f"{gid}_shoes", p_sole, p_upper, top=boot_top, cuff_paint=p_cuff, ease_top=0.017))
    return lg, ft


def lithophone_pack(name: str, torso_ent: Dict[str, Any], p_pad: Any, p_roll: Any, p_stone: Any, p_cord: Any, n_bars: int = 4) -> List[Any]:
    """Felt-padded dorsal frame carrying sawn nephrite lithophone bars cushioned in wool (zero clatter)."""
    pk, oc = ob.pack(f"{name}_pad", torso_ent, p_cord, p_pad, w=0.17, h=0.19)
    bars: List[Any] = []
    for k in range(n_bars):
        dz = -0.055 + 0.038 * k
        hw = 0.095 - 0.010 * k
        bars.append(ob.on_pack(f"{name}_bar_{k}", oc, 0.0, dz, (hw, 0.018, 0.022), p_stone))
    bars.append(ob.bedroll(f"{name}_felt_roll", oc, p_roll, dz=0.125, r=0.044))
    return ob.lock_back(pk + bars)


def bianzhong_chime_pack(name: str, torso_ent: Dict[str, Any], p_pad: Any, p_wood: Any, p_bronze: Any, p_neph: Any) -> List[Any]:
    """Felt-damped dorsal rack suspending clapperless almond-section *bianzhong* bells (struck only by wooden mallet)."""
    pk, oc = ob.pack(f"{name}_pad", torso_ent, p_wood, p_pad, w=0.18, h=0.20)
    beam = lib.capped_tube(f"{name}_beam", [oc + np.array([-0.105, 0.026, 0.075]), oc + np.array([0.105, 0.026, 0.075])],
                           0.011, 0.011, p_wood, n=10, rigid_joint="Spine2")
    beam.no_conform = True
    bells = [
        ob.on_pack(f"{name}_bell_L", oc, -0.052, 0.005, (0.042, 0.034, 0.082), p_bronze),
        ob.on_pack(f"{name}_bell_C", oc,  0.000, 0.005, (0.046, 0.036, 0.090), p_neph),
        ob.on_pack(f"{name}_bell_R", oc,  0.052, 0.005, (0.042, 0.034, 0.082), p_bronze),
    ]
    return ob.lock_back(pk + [beam] + bells)


TIER_META: List[Tuple[str, str, str]] = [
    ("hsk_handspeak_hearth_weaver",      "0.185000", "Handspeak Sanctuary Quilted-Wool Hearth Weaver"),
    ("hsk_nephrite_lithophone_tuner",    "0.145000", "Silent-Vale Sawn-Nephrite Lithophone Carver & Tuner"),
    ("hsk_bianzhong_chime_ringer",       "0.130000", "Sanctuary Clapperless Bianzhong Bell-Frame Keeper"),
    ("hsk_truce_quartz_waywarden",       "0.135000", "Snow-White Truce-Cairn & Sanctuary Boundary Waywarden"),
    ("hsk_vale_felt_fuller",             "0.125000", "Silent-Vale Sound-Damping Boiled-Felt Fuller"),
    ("hsk_heliograph_ridge_watcher",     "0.105000", "Silent-Vale Shutter-Mirror & Sign-Relay Watcher"),
    ("hsk_refuge_herb_steward",          "0.100000", "Handspeak Refuge Apothecary & Sanctuary Host"),
    ("hsk_handspeak_chorus_interpreter", "0.075000", "Handspeak Two-Handed Sanctuary Diplomatic Interpreter"),
    ("npc_hushkin_bell_keeper",          "0.000000", "Elder Sūn-Mì · Keeper of the Clapperless Sanctuary Bells"),
]


def build_hush_kin_tiers_for_sex(s: str, idx0: int, idx1: int) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"hsk_{s}"
    items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Any]] = {}

    p_slate_wool = P("hsk_mist_slate", 0.05, [B("bottom", 0.0, 0.08, "hsk_open_palm", "hsk_silk_ivory", "hsk_mist_slate", 0.18)], fabric="cloth.wool.fulled")
    p_sage_felt = P("hsk_lichen_sage", 0.05, [B("bottom", 0.0, 0.07, "hsk_open_palm", "hsk_felt_cream", "hsk_lichen_sage", 0.16)], fabric="cloth.felt.boiled")
    p_oat_quilt = P("hsk_hearth_oat", 0.05, [B("bottom", 0.0, 0.06, "solid", "hsk_silk_teal")], fabric="cloth.quilted.diamond")
    p_indigo_quilt = P("hsk_heather_ind", 0.04, [B("bottom", 0.0, 0.08, "hsk_open_palm", "hsk_silk_ivory", "hsk_heather_ind", 0.20)], fabric="cloth.quilted.diamond")
    p_plum_wool = P("hsk_dusk_plum", 0.05, [B("bottom", 0.0, 0.07, "hsk_open_palm", "hsk_silk_amber", "hsk_dusk_plum", 0.18)], fabric="cloth.wool.fulled")
    p_cream_felt = P("hsk_felt_cream", 0.04, [B("bottom", 0.0, 0.05, "solid", "hsk_lichen_sage")], fabric="cloth.felt.boiled")
    p_silk_ivory = P("hsk_silk_ivory", 0.03, fabric="cloth.silk.slub")
    p_silk_teal = P("hsk_silk_teal", 0.03, [B("top", 0.0, 0.05, "solid", "hsk_silk_ivory")], fabric="cloth.silk.slub")
    p_silk_amber = P("hsk_silk_amber", 0.03, fabric="cloth.silk.slub")
    p_nephrite = P("hsk_nephrite", 0.02, [B("bottom", 0.0, 0.04, "solid", "hsk_nephrite_lt")], fabric="shell.nacre")
    p_quartz = P("hsk_truce_quartz", 0.02, fabric="shell.nacre")
    p_bronze = P("hsk_bell_bronze", 0.03, fabric="metal.bronze")
    p_suede = P("hsk_soft_suede", 0.04, fabric="leather.buckskin")
    p_suede_dk = P("hsk_suede_dk", 0.04, fabric="leather.buckskin")

    for idx in range(idx0, idx1):
        tid, _sh, lbl = TIER_META[idx]
        is_elder = (tid == "npc_hushkin_bell_keeper")
        role = "important_npc" if is_elder else "civilian"

        if tid == "hsk_handspeak_hearth_weaver":
            h_id = f"{px}_weaver_headband"
            items.append(compile_hsk_piece(h_id, "Handspeak Hearth-Weaver's Felted Wool Headband & Quartz Pin", "head",
                                           [ob.head_band(f"{px}_wv_hb", p_silk_teal, f0=0.63, f1=0.73, ease=0.017)], covers_hair=False, role=role))
            tr, slv = ob.tunic(f"{px}_wv", p_oat_quilt, hem="thigh", sleeves="elbow", sleeve_paint=p_silk_ivory)
            shawl = lib.proud_collar_shawl(f"{px}_wv_shawl", 0.114, p_slate_wool, [tr], drop=0.088)
            bl = ob.belt(f"{px}_wv_belt", p_silk_teal, [tr])
            tok = sanctuary_token(f"{px}_wv_tok", [tr, shawl], ob.shoulder_front("L"), p_quartz, p_nephrite, r=0.026)
            torso_ent = compile_hsk_piece(f"{px}_weaver_quilted_wrap", "Hearth-Weaver's Quilted Wool Wrap & Silk-Lined Collar", "torso",
                                          [tr, slv, shawl, bl] + tok, role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_weaver_signing_cuffs", "Hearth-Weaver's Open-Palm Silk-Edged Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_wv_cf", p_slate_wool, p_silk_ivory), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_wv", p_slate_wool, p_suede_dk, p_cream_felt, p_silk_teal)
            items.append(compile_hsk_piece(f"{px}_weaver_trousers", "Hearth-Weaver's Fulled Mist-Slate Wool Trousers", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_weaver_felt_shoes", "Hearth-Weaver's Soft Felt-Soled Sanctuary Shoes", "feet", ft, role=role))
            pk, oc = ob.pack(f"{px}_wv_pk", torso_ent, p_suede, p_oat_quilt, w=0.16, h=0.17)
            items.append(compile_hsk_piece(f"{px}_weaver_yarn_pack", "Hearth-Weaver's Sound-Damped Wool & Silk Skein Bundle", "back",
                                           ob.lock_back(pk + [ob.bedroll(f"{px}_wv_rl", oc, p_silk_teal, r=0.044)]), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_weaver_signing_cuffs",
                            "legs": f"{px}_weaver_trousers", "feet": f"{px}_weaver_felt_shoes", "back": f"{px}_weaver_yarn_pack"}

        elif tid == "hsk_nephrite_lithophone_tuner":
            h_id = f"{px}_tuner_cap"
            items.append(compile_hsk_piece(h_id, "Lithophone Tuner's Boiled-Felt Acoustic Cap", "head",
                                           [ob.cap(f"{px}_tn_cap", p_sage_felt, f_brow=0.69, ease=0.019),
                                            ob.head_band(f"{px}_tn_band", p_silk_ivory, f0=0.66, f1=0.71, ease=0.021)],
                                           covers_hair=True, role=role))
            tr, slv = ob.tunic(f"{px}_tn", p_sage_felt, hem="knee", sleeves="elbow", sleeve_paint=p_cream_felt)
            apron = shk.pointed_tasset_apron(f"{px}_tn_ap", core.WAIST - 0.02, core.KNEE + 0.08, -0.155, 0.21, 0.25, p_suede, thick=0.006)
            bl = ob.belt(f"{px}_tn_belt", p_suede_dk, [tr])
            tok = sanctuary_token(f"{px}_tn_tok", [tr], ob.shoulder_front("R"), p_nephrite, p_quartz, r=0.028)
            torso_ent = compile_hsk_piece(f"{px}_tuner_coat", "Lithophone Tuner's Lichen-Felt Coat & Suede Lap-Apron", "torso",
                                          [tr, slv, apron, bl] + tok, role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_tuner_signing_cuffs", "Lithophone Tuner's Open-Palm Nephrite-Pip Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_tn_cf", p_sage_felt, p_silk_amber), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_tn", P("hsk_moss_dk", 0.05, fabric="cloth.wool.fulled"), p_suede_dk, p_sage_felt, p_cream_felt)
            items.append(compile_hsk_piece(f"{px}_tuner_trousers", "Lithophone Tuner's Moss-Wool Valley Trousers", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_tuner_boots", "Lithophone Tuner's Thick Felt-Soled Workshop Boots", "feet", ft, role=role))
            items.append(compile_hsk_piece(f"{px}_tuner_lithophone_rack", "Cushioned Dorsal Frame of Sawn Nephrite Lithophone Bars", "back",
                                           lithophone_pack(f"{px}_tn_lp", torso_ent, p_cream_felt, p_sage_felt, p_nephrite, p_suede, n_bars=4), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_tuner_signing_cuffs",
                            "legs": f"{px}_tuner_trousers", "feet": f"{px}_tuner_boots", "back": f"{px}_tuner_lithophone_rack",
                            "hold": {"R": "fb_phonolite_lithophone_mallet"}}

        elif tid == "hsk_bianzhong_chime_ringer":
            h_id = f"{px}_chime_hood"
            items.append(compile_hsk_piece(h_id, "Bianzhong Keeper's Silk-Lined Dusk-Wool Hood", "head",
                                           [ob.hood_up(f"{px}_ch_hd", p_plum_wool, open_front=0.90, low=-0.16)], covers_hair=True, role=role))
            tr, slv = ob.tunic(f"{px}_ch", p_plum_wool, hem="thigh", sleeves="elbow", sleeve_paint=p_silk_ivory)
            sash = lib.proud_sash_baldric(f"{px}_ch_sash", p_silk_amber, [tr], width=0.052)
            bl = ob.belt(f"{px}_ch_belt", p_silk_amber, [tr, sash])
            tok = sanctuary_token(f"{px}_ch_tok", [tr, sash], chest_front(core.CHEST + 0.01, 0.03, x=0.0), p_bronze, p_nephrite, r=0.030)
            torso_ent = compile_hsk_piece(f"{px}_chime_tunic", "Bianzhong Keeper's Dusk-Mulberry Wool Tunic & Silk Sash", "torso",
                                          [tr, slv, sash, bl] + tok, role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_chime_signing_cuffs", "Bianzhong Keeper's Open-Palm Amber-Silk Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_ch_cf", p_plum_wool, p_silk_amber), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_ch", p_indigo_quilt, p_suede_dk, p_plum_wool, p_silk_amber, wide_pleated=True)
            items.append(compile_hsk_piece(f"{px}_chime_hakama", "Bianzhong Keeper's Pleated Sanctuary Divided Skirt", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_chime_slippers", "Bianzhong Keeper's Silent Felt-Soled Bell-Pavilion Boots", "feet", ft, role=role))
            items.append(compile_hsk_piece(f"{px}_chime_bell_frame", "Felt-Damped Dorsal Rack of Clapperless Bianzhong Chimes", "back",
                                           bianzhong_chime_pack(f"{px}_ch_bp", torso_ent, p_cream_felt, p_suede_dk, p_bronze, p_nephrite), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_chime_signing_cuffs",
                            "legs": f"{px}_chime_hakama", "feet": f"{px}_chime_slippers", "back": f"{px}_chime_bell_frame"}

        elif tid == "hsk_truce_quartz_waywarden":
            h_id = f"{px}_warden_hat"
            items.append(compile_hsk_piece(h_id, "Truce-Cairn Waywarden's Broad Boiled-Felt Mist Hat & Quartz Disc", "head",
                                           [ob.cap(f"{px}_wd_cr", p_cream_felt, f_brow=0.66, ease=0.020),
                                            brim(f"{px}_wd_br", 0.66, 0.068, p_slate_wool, ease=0.022, droop=0.014),
                                            ob.head_band(f"{px}_wd_bd", p_silk_teal, f0=0.66, f1=0.70, ease=0.024)],
                                           covers_hair=True, role=role))
            tr, slv = ob.tunic(f"{px}_wd", p_indigo_quilt, hem="thigh", sleeves="elbow", sleeve_paint=p_slate_wool)
            skirt = shk.open_split_coat(f"{px}_wd_sk", core.WAIST + 0.015, core.KNEE + 0.01, 0.046, p_indigo_quilt, front_gap_rad=0.52, flare_bot=0.080)
            mantle = lib.proud_collar_shawl(f"{px}_wd_mt", 0.120, p_cream_felt, [tr], drop=0.094)
            bl = ob.belt(f"{px}_wd_bl", p_suede_dk, [tr, skirt])
            tok = sanctuary_token(f"{px}_wd_tok", [tr, mantle], ob.shoulder_front("L"), p_quartz, p_quartz, r=0.034)
            torso_ent = compile_hsk_piece(f"{px}_warden_quilted_coat", "Waywarden's Diamond-Quilted Acoustic Coat & Truce-Quartz Roundel", "torso",
                                          [tr, slv, skirt, mantle, bl] + tok, role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_warden_signing_cuffs", "Waywarden's Open-Palm White-Silk Boundary Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_wd_cf", p_indigo_quilt, p_silk_ivory), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_wd", p_slate_wool, p_suede_dk, p_suede, p_cream_felt, boot_top=0.40)
            items.append(compile_hsk_piece(f"{px}_warden_trews", "Waywarden's Mist-Slate Fulled Wool Ridge Trews", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_warden_boots", "Waywarden's Felt-Cushioned Pass-Walking Boots", "feet", ft, role=role))
            cloak = ob.cape_over(f"{px}_wd_ck", torso_ent, p_cream_felt)
            items.append(compile_hsk_piece(f"{px}_warden_truce_cloak", "Waywarden's Snow-White Boiled-Felt Sanctuary Truce Cloak", "back",
                                           ob.lock_back(cloak), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_warden_signing_cuffs",
                            "legs": f"{px}_warden_trews", "feet": f"{px}_warden_boots", "back": f"{px}_warden_truce_cloak",
                            "hold": {"R": "etn_calling_tuning_stave"}}

        elif tid == "hsk_vale_felt_fuller":
            h_id = f"{px}_fuller_wrap"
            items.append(compile_hsk_piece(h_id, "Boiled-Felt Fuller's Rolled Oatmeal Wool Head-Wrap", "head",
                                           [ob.cap(f"{px}_fl_cp", p_oat_quilt, f_brow=0.70, ease=0.019),
                                            ob.head_band(f"{px}_fl_bd", p_sage_felt, f0=0.66, f1=0.73, ease=0.022)],
                                           covers_hair=True, role=role))
            tr, slv = ob.tunic(f"{px}_fl", p_cream_felt, hem="thigh", sleeves="elbow")
            vest = ob.chest_plate(f"{px}_fl_vst", tr, p_oat_quilt, core.TOP - 0.028, core.WAIST + 0.014,
                                  ang_span=(0.26 * math.pi, 1.74 * math.pi), clearance=0.0095)
            vest.paint = p_oat_quilt
            bl = ob.belt(f"{px}_fl_bl", p_suede, [tr, vest])
            torso_ent = compile_hsk_piece(f"{px}_fuller_vest", "Felt-Fuller's Quilted Steaming-Jerkin & Oatmeal Felt Smock", "torso",
                                          [tr, slv, vest, bl], role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_fuller_signing_cuffs", "Felt-Fuller's Open-Palm Lanolin-Wool Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_fl_cf", p_cream_felt, p_silk_teal), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_fl", p_sage_felt, p_suede_dk, p_oat_quilt, p_sage_felt)
            items.append(compile_hsk_piece(f"{px}_fuller_breeches", "Felt-Fuller's Lichen-Sage Fulled Breeches", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_fuller_clogs", "Felt-Fuller's Soft Suede & Layered-Felt Vat Shoes", "feet", ft, role=role))
            pk, oc = ob.pack(f"{px}_fl_pk", torso_ent, p_suede, p_cream_felt, w=0.17, h=0.19)
            bales = [ob.bedroll(f"{px}_fl_b0", oc, p_oat_quilt, dz=0.09, r=0.050),
                     ob.bedroll(f"{px}_fl_b1", oc, p_slate_wool, dz=-0.06, r=0.046)]
            items.append(compile_hsk_piece(f"{px}_fuller_felt_bales", "Rolled Acoustic-Damping Boiled-Felt Bales", "back",
                                           ob.lock_back(pk + bales), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_fuller_signing_cuffs",
                            "legs": f"{px}_fuller_breeches", "feet": f"{px}_fuller_clogs", "back": f"{px}_fuller_felt_bales",
                            "hold": {"R": "scv_felt_fulling_beater"}}

        elif tid == "hsk_heliograph_ridge_watcher":
            h_id = f"{px}_watcher_hood"
            items.append(compile_hsk_piece(h_id, "Ridge-Watcher's Wind-Damping Slate Hood & Quartz Brow-Disc", "head",
                                           [ob.hood_up(f"{px}_rw_hd", p_slate_wool, open_front=0.88, low=-0.18),
                                            ob.head_band(f"{px}_rw_bd", p_silk_ivory, f0=0.69, f1=0.73, ease=0.034)],
                                           covers_hair=True, role=role))
            tr, slv = ob.tunic(f"{px}_rw", p_slate_wool, hem="knee", sleeves="elbow", sleeve_paint=p_indigo_quilt)
            bald = lib.proud_sash_baldric(f"{px}_rw_bd2", p_silk_ivory, [tr], width=0.048)
            bl = ob.belt(f"{px}_rw_bl", p_suede_dk, [tr, bald])
            tok = sanctuary_token(f"{px}_rw_tok", [tr, bald], ob.shoulder_front("R"), p_quartz, p_bronze, r=0.029)
            torso_ent = compile_hsk_piece(f"{px}_watcher_parka", "Ridge-Watcher's Fulled Mist-Slate Coat & Heliograph Baldric", "torso",
                                          [tr, slv, bald, bl] + tok, role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_watcher_signing_cuffs", "Ridge-Watcher's High-Visibility Ivory-Silk Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_rw_cf", p_slate_wool, p_silk_ivory), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_rw", P("hsk_slate_dk", 0.05, fabric="cloth.wool.fulled"), p_suede_dk, p_slate_wool, p_silk_ivory, boot_top=0.42)
            items.append(compile_hsk_piece(f"{px}_watcher_trews", "Ridge-Watcher's Deep-Slate Windproof Wool Trews", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_watcher_boots", "Ridge-Watcher's Quilted Felt Crag-Walking Boots", "feet", ft, role=role))
            pk, oc = ob.pack(f"{px}_rw_pk", torso_ent, p_suede_dk, p_slate_wool, w=0.17, h=0.19)
            mirror_disc = ob.on_pack(f"{px}_rw_mir", oc, 0.0, 0.01, (0.095, 0.024, 0.095), p_quartz)
            items.append(compile_hsk_piece(f"{px}_watcher_mirror_case", "Felt-Padded Quartz Heliograph Shutter-Mirror Pack", "back",
                                           ob.lock_back(pk + [mirror_disc]), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_watcher_signing_cuffs",
                            "legs": f"{px}_watcher_trews", "feet": f"{px}_watcher_boots", "back": f"{px}_watcher_mirror_case",
                            "hold": {"R": "dlv_tungang_code_shutter_lamp"}}

        elif tid == "hsk_refuge_herb_steward":
            h_id = f"{px}_steward_kerchief"
            items.append(compile_hsk_piece(h_id, "Sanctuary Host's Silk-Trimmed Lichen Soft Cap", "head",
                                           [ob.cap(f"{px}_st_cp", p_cream_felt, f_brow=0.70, ease=0.018),
                                            ob.head_band(f"{px}_st_bd", p_silk_teal, f0=0.66, f1=0.71, ease=0.020)],
                                           covers_hair=True, role=role))
            tr, slv = ob.tunic(f"{px}_st", p_sage_felt, hem="thigh", sleeves="elbow", sleeve_paint=p_silk_ivory)
            shawl = lib.proud_collar_shawl(f"{px}_st_sh", 0.116, p_silk_teal, [tr], drop=0.090)
            bl = ob.belt(f"{px}_st_bl", p_suede, [tr])
            pouch_p, pouch_n = ob.on_surface([bl], spine_at(core.WAIST - 0.01) + np.array([0.12, -0.08, 0.0]))
            pouch = ob.seated_blob(f"{px}_st_pch", pouch_p, pouch_n, (0.048, 0.030, 0.058), p_cream_felt, "Hips")
            torso_ent = compile_hsk_piece(f"{px}_steward_robe", "Sanctuary Host's Lichen-Felt Tunic, Silk Shawl & Herb Satchel", "torso",
                                          [tr, slv, shawl, bl, pouch], role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_steward_signing_cuffs", "Sanctuary Host's Open-Palm Teal-Silk Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_st_cf", p_cream_felt, p_silk_teal), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_st", p_oat_quilt, p_suede, p_cream_felt, p_silk_teal, wide_pleated=True)
            items.append(compile_hsk_piece(f"{px}_steward_skirt", "Sanctuary Host's Pleated Oatmeal-Felt Divided Skirt", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_steward_shoes", "Sanctuary Host's Silent Boiled-Felt Slippers", "feet", ft, role=role))
            pk, oc = ob.pack(f"{px}_st_pk", torso_ent, p_suede, p_sage_felt, w=0.16, h=0.18)
            jars = [ob.on_pack(f"{px}_st_j0", oc, -0.045, -0.02, (0.045, 0.040, 0.070), p_cream_felt),
                    ob.on_pack(f"{px}_st_j1", oc,  0.045, -0.02, (0.045, 0.040, 0.070), p_nephrite)]
            items.append(compile_hsk_piece(f"{px}_steward_pannier", "Felt-Wrapped Sanctuary Herb & Salve Pannier", "back",
                                           ob.lock_back(pk + jars), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_steward_signing_cuffs",
                            "legs": f"{px}_steward_skirt", "feet": f"{px}_steward_shoes", "back": f"{px}_steward_pannier"}

        elif tid == "hsk_handspeak_chorus_interpreter":
            h_id = f"{px}_chorus_circlet"
            items.append(compile_hsk_piece(h_id, "Handspeak Interpreter's Silk & Sawn-Nephrite Brow Band", "head",
                                           [ob.head_band(f"{px}_ci_hb", p_silk_ivory, f0=0.64, f1=0.73, ease=0.017)],
                                           covers_hair=False, role=role))
            tr, slv = ob.tunic(f"{px}_ci", p_indigo_quilt, hem="thigh", sleeves="elbow", sleeve_paint=p_silk_teal)
            coat = shk.open_split_coat(f"{px}_ci_ct", core.WAIST + 0.015, core.KNEE - 0.01, 0.046, p_plum_wool, front_gap_rad=0.55, flare_bot=0.090)
            shawl = lib.proud_collar_shawl(f"{px}_ci_sh", 0.118, p_silk_ivory, [tr], drop=0.092)
            bl = ob.belt(f"{px}_ci_bl", p_silk_amber, [tr, coat])
            tok = sanctuary_token(f"{px}_ci_tok", [tr, shawl], chest_front(core.CHEST + 0.015, 0.03, x=0.0), p_quartz, p_nephrite, r=0.032)
            torso_ent = compile_hsk_piece(f"{px}_chorus_signing_coat", "Handspeak Interpreter's Contrast-Lined Signing Coat & Quartz Seal", "torso",
                                          [tr, slv, coat, shawl, bl] + tok, role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_chorus_signing_cuffs", "Handspeak Interpreter's High-Contrast Ivory & Amber Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_ci_cf", p_plum_wool, p_silk_ivory), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_ci", p_indigo_quilt, p_suede_dk, p_cream_felt, p_silk_amber, wide_pleated=True)
            items.append(compile_hsk_piece(f"{px}_chorus_divided_skirt", "Handspeak Interpreter's Wide-Pleated Heather-Wool Divided Skirt", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_chorus_shoes", "Handspeak Interpreter's Soft Felt-Soled Council Shoes", "feet", ft, role=role))
            cape = ob.cape_over(f"{px}_ci_cp", torso_ent, p_plum_wool)
            items.append(compile_hsk_piece(f"{px}_chorus_mantle", "Handspeak Interpreter's Silk-Bordered Acoustic Wool Mantle", "back",
                                           ob.lock_back(cape), role=role))
            outfits[tid] = {"label": lbl, "head": h_id, "torso": torso_ent["id"], "gloves": f"{px}_chorus_signing_cuffs",
                            "legs": f"{px}_chorus_divided_skirt", "feet": f"{px}_chorus_shoes", "back": f"{px}_chorus_mantle"}

        else:  # npc_hushkin_bell_keeper (0.0-share Named Sanctuary Elder strictly LAST)
            h_id = f"{px}_elder_turban"
            trb = shk.draped_turban(f"{px}_el_trb", p_cream_felt, p_silk_teal, p_silk_amber, p_gem=p_nephrite, width_scale=1.02, height_scale=0.98)
            items.append(compile_hsk_piece(h_id, "Elder Sūn-Mì's Draped White-Felt Sanctuary Crown & Nephrite Cabochon", "head",
                                           trb, covers_hair=True, role=role))
            tr, slv = ob.tunic(f"{px}_el", p_cream_felt, hem="thigh", sleeves="elbow", sleeve_paint=p_silk_teal)
            coat = shk.open_split_coat(f"{px}_el_ct", core.WAIST + 0.018, core.ANKLE + 0.14, 0.048, p_indigo_quilt, front_gap_rad=0.52, flare_bot=0.105)
            shawl = lib.proud_collar_shawl(f"{px}_el_sh", 0.124, p_silk_amber, [tr], drop=0.098)
            bl = ob.belt(f"{px}_el_bl", p_silk_teal, [tr, coat])
            tok_l = sanctuary_token(f"{px}_el_tkL", [tr, shawl], ob.shoulder_front("L"), p_quartz, p_nephrite, r=0.032)
            tok_r = sanctuary_token(f"{px}_el_tkR", [tr, shawl], ob.shoulder_front("R"), p_nephrite, p_quartz, r=0.032)
            torso_ent = compile_hsk_piece(f"{px}_elder_bell_robe", "Elder Sūn-Mì's Quilted Sanctuary Robe, Silk Mantle & Twin Truce Seals", "torso",
                                          [tr, slv, coat, shawl, bl] + tok_l + tok_r, role=role)
            items.append(torso_ent)
            items.append(compile_hsk_piece(f"{px}_elder_signing_cuffs", "Elder Sūn-Mì's Open-Palm Nephrite-Silk Master Signing Cuffs", "gloves",
                                           open_palm_signing_cuffs(f"{px}_el_cf", p_indigo_quilt, p_silk_amber), role=role))
            lg, ft = silent_legs_and_felt_shoes(f"{px}_el", p_cream_felt, p_suede_dk, p_cream_felt, p_silk_amber, wide_pleated=True)
            items.append(compile_hsk_piece(f"{px}_elder_hakama", "Elder Sūn-Mì's Pleated Snow-Felt Sanctuary Divided Skirt", "legs", lg, legged=True, role=role))
            items.append(compile_hsk_piece(f"{px}_elder_shoes", "Elder Sūn-Mì's Silent White-Felt Pavilion Boots", "feet", ft, role=role))
            items.append(compile_hsk_piece(f"{px}_elder_bianzhong_rack", "Elder Sūn-Mì's Master Bianzhong & Nephrite Lithophone Sanctuary Frame", "back",
                                           bianzhong_chime_pack(f"{px}_el_bp", torso_ent, p_cream_felt, p_suede_dk, p_bronze, p_nephrite), role=role))
            outfits[tid] = {
                "type": "important_npc",
                "char_type": "important_npc",
                "role": "important_npc",
                "label": lbl,
                "head": h_id,
                "torso": torso_ent["id"],
                "gloves": f"{px}_elder_signing_cuffs",
                "legs": f"{px}_elder_hakama",
                "feet": f"{px}_elder_shoes",
                "back": f"{px}_elder_bianzhong_rack",
                "hold": {"R": "kl_ikki_uncrowned_bell"},
            }

    return items, outfits


SHARDS: Dict[str, Tuple[str, int, int]] = {
    "hsk_m_0": ("m", 0, 5),
    "hsk_m_1": ("m", 5, 9),
    "hsk_f_0": ("f", 0, 5),
    "hsk_f_1": ("f", 5, 9),
}


def _run_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    s, i0, i1 = SHARDS[shard_id]
    with b8._protect_core_writes(), lib.cultural_motif_scope(HSK_HEX, HSK_PATTERNS):
        set_body("mpfb_male" if s == "m" else "mpfb_female")
        its, outs = build_hush_kin_tiers_for_sex(s, i0, i1)
    return shard_id, its, outs, round(time.perf_counter() - t0, 2)


def assemble_hush_kin_people(m_outfits: Dict[str, Dict[str, Any]], f_outfits: Dict[str, Dict[str, Any]]) -> Dict[str, Any]:
    base_doc = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    ppl = next(copy.deepcopy(p) for p in base_doc["peoples"] if p.get("id") == CULTURE_ID)
    ppl["tiers"] = [[tid, float(Decimal(sh))] for tid, sh, _ in TIER_META]
    ppl["tier_labels"] = {tid: lbl for tid, _, lbl in TIER_META}
    ppl["outfits"] = {
        "male": copy.deepcopy(m_outfits),
        "female": copy.deepcopy(f_outfits),
    }
    ppl["godot_native"] = True
    return ppl


def audit_hush_kin(people_entry: Dict[str, Any], male_items: Sequence[Dict[str, Any]], female_items: Sequence[Dict[str, Any]]) -> None:
    pos = [Decimal(str(w)) for _, w in people_entry["tiers"] if float(w) > 0.0]
    assert len(pos) == 8 and sum(pos) == Decimal("1.000000"), f"Bad positive shares: {pos}"
    assert people_entry["tiers"][-1] == ["npc_hushkin_bell_keeper", 0.0], "0.0-share elder must be strictly last!"
    assert "morph" in people_entry and "ancestry" in people_entry, "Missing morph or ancestry on hush_kin"

    gn_props = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "godot_native_props.json").read_text(encoding="utf-8"))["props"]}
    m_map = {it["id"]: it for it in male_items}
    f_map = {it["id"]: it for it in female_items}
    assert len(m_map) == 54 and len(f_map) == 54, f"Expected 54M + 54F garments, got {len(m_map)}M + {len(f_map)}F"

    for sex_k, imap in (("male", m_map), ("female", f_map)):
        for tid, _ in people_entry["tiers"]:
            o = people_entry["outfits"][sex_k][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                assert gid in imap and imap[gid]["slot"] == sl and gid.startswith("hsk_"), f"{sex_k}.{tid}.{sl}={gid}"
            for hk, pid in (o.get("hold") or {}).items():
                assert pid in ALLOWED_HSK_PROPS and pid in gn_props, f"Unverified prop {pid}"
                assert (GODOT_CHAR_DIR / gn_props[pid]["glb"]).exists(), f"Missing prop GLB for {pid}"

    tot_bytes = 0
    for it in list(male_items) + list(female_items):
        gp = GODOT_CHAR_DIR / it["glb"]
        assert gp.exists() and gp.with_suffix(".gshapes.bin").exists(), f"Missing {gp}"
        tot_bytes += gp.stat().st_size
        jg, bg = glbio.read_glb(gp.read_bytes())
        pr = jg["meshes"][0]["primitives"][0]
        for attr in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
            assert attr in pr["attributes"], f"Missing {attr} on {it['id']}"
        mg = jg["materials"][0]
        assert "baseColorTexture" in mg["pbrMetallicRoughness"]
        assert "metallicRoughnessTexture" in mg["pbrMetallicRoughness"]
        assert "normalTexture" in mg and "occlusionTexture" in mg
        Pv = glbio.accessor(jg, bg, pr["attributes"]["POSITION"])
        assert len(Pv) >= 24 and np.isfinite(Pv).all(), f"Invalid vertices on {it['id']}"

    avg_kb = tot_bytes / 1024.0 / 108.0
    assert avg_kb < 350.0, f"Average garment size {avg_kb:.1f} KB exceeds 350 KB cap"
    print(f"[AUDIT PASS] hush_kin: 54M + 54F = 108 `hsk_*` 1K PBR garments (avg {avg_kb:.1f} KB), 8 crowd tiers + 1 elder OK!")


def main() -> None:
    t0 = time.perf_counter()
    print("[hush_kin_native] Compiling 108 M+F 1K PBR Hush-Kin Sanctuary garments across 4 workers...")
    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=4) as ex:
        for sid, its, outs, dt in ex.map(_run_shard, list(SHARDS.keys())):
            shard_items[sid] = its
            shard_outfits[sid] = outs
            print(f"  [{sid}] {len(its)} garments in {dt:.2f}s")

    male_items = shard_items["hsk_m_0"] + shard_items["hsk_m_1"]
    female_items = shard_items["hsk_f_0"] + shard_items["hsk_f_1"]
    m_outfits = {**shard_outfits["hsk_m_0"], **shard_outfits["hsk_m_1"]}
    f_outfits = {**shard_outfits["hsk_f_0"], **shard_outfits["hsk_f_1"]}

    people_entry = assemble_hush_kin_people(m_outfits, f_outfits)
    audit_hush_kin(people_entry, male_items, female_items)

    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="hush_kin",
    )


if __name__ == "__main__":
    main()
