#!/usr/bin/env python3
"""W2 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md: the outlaw bands' rank tiers, Godot-native 1K PBR, batched by
home people (the plan's order). Each batch writes its own `out/z_outlaw_w2_<batch>_manifest.json`: `bdt_*` garments for
both sexes and `tier_patches` on the `bandits` people (shares ~0.012 rank and file, ~0.006 specialist, ~0.003
lieutenant), every outfit with its band's `region` and `body_from` (godot/data/characters/outlaw_bands.json).

  python godot/tools/godot_native_garments/outlaw_bands_w2_native.py --batch highlanders
  python godot/tools/godot_native_garments/patch_native_overlay.py out/z_outlaw_w2_highlanders_manifest.json

Batches: highlanders (BF-04 Red-Chalk Reivers, PF-07 Lake Reavers, PF-08 Bargewreckers). Writes only `bdt_*` pieces
and its own manifest; touches no merged JSON (apply with patch_native_overlay.py).
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import argparse
import json
import math
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Any, Callable, Dict, List, Sequence, Tuple

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bandits_cluster2_native as b8  # noqa: E402  (sets sys.path for garments/)
import outlaw_bands_lib as ob  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import L, R, set_body, spine_at, chest_front  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.headgear import brim, horn, turban  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.limbs import trousers, full_gloves  # noqa: E402
from garments.types.accoutrements import blob  # noqa: E402

GCD = b8.GODOT_CHAR_DIR
REGISTRY = GCD / "outlaw_bands.json"
PIECE = ob.compile_piece

# tier id -> (share, label); region and body_from come from the registry by the tier's band
TIERS: Dict[str, Tuple[float, str]] = {}


def _band_of(tid: str) -> Dict[str, Any]:
    reg = json.loads(REGISTRY.read_text(encoding="utf-8"))
    for band in reg["bands"]:
        for lst in (band.get("ranks") or {}).values():
            if tid in lst:
                return band
    raise KeyError(f"tier {tid} is in no band of {REGISTRY.name}")


def legs_boots(gid: str, p_legs: Any, p_vamp: Any, p_shaft: Any, p_cuff: Any = None, top: float = 0.42,
               ease_top: float = 0.016) -> Tuple[List[Any], List[Any]]:
    """Trousers tucked into boots whose shaft stands clear of them (the W1 layer audit found W8's matched pair let the
    trousers through the shaft at the knee bend: the boots here sit 16 mm off at the top, the trousers bag less).
    `top` is a fraction of foot-to-knee; a shaft reaching the calf's swell (top past ~0.45) wants more `ease_top`."""
    tr = list(trousers(f"{gid}_legs", p_legs, ease=0.012, ease_end=0.0072, bag=0.006, cuff=core.ANKLE + 0.024))
    bt = list(boots(f"{gid}_boots", p_vamp, p_shaft, top=top, cuff_paint=p_cuff or p_vamp, ease_top=ease_top))
    return tr, bt


def outfit(tid: str, s: str, head: str, torso: str, gloves: str, legs: str, feet: str, back: str, hold: Dict[str, str],
           beard: bool = True) -> Dict[str, Any]:
    band = _band_of(tid)
    o = {"region": band["id"], "label": TIERS[tid][1], "head": head, "torso": torso, "gloves": gloves, "legs": legs,
         "feet": feet, "back": back, "hold": hold, "body_from": band["body_from"]}
    if not beard and s == "m":
        o["beard"] = None
    return o


# =================================================================================================================
# BF-04 the Red-Chalk Reivers (rustic_clansmen): smoked wool with the sett cut away, red raddle bands, the clan's
# bronze disc worn face-down (its dull back shown, the boss turned in), chalk on the hands
# =================================================================================================================
TIERS.update({
    "bf04_reiver": (0.012, "BF-04 Red-Chalk Reiver (Smoked Wool, Raddle Bands, the Turned Disc)"),
    "bf04_tollman": (0.006, "BF-04 Red-Chalk Toll-Man (the Steelyard and the Toll Purse)"),
    "bf04_sergeant": (0.003, "BF-04 Red-Chalk Company Sergeant (Raddle-Banded Helm, Brigandine)"),
})


def turned_disc(name: str, hosts: Sequence[Any], side: str = "L", r: float = 0.040) -> List[Any]:
    """The Reivers' mark: the clan disc face-down, its plain dark back out and a raddle-red stroke across it."""
    p_back = P("rv_bronze_dk", 0.03, [B("top", 0.0, 0.010, "solid", "rv_raddle")], fabric="metal.bronze.verdigris")
    return ob.disc(name, hosts, ob.shoulder_front(side), r, p_back, joint="Spine2", thick=0.007,
                   boss_paint=P("rv_raddle", 0.02, fabric="leather.cuir_bouilli"), boss_r=0.012)


def build_bf04(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf04"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_smoke = P("rv_smoke", 0.06, [B("bottom", 0.0, 0.05, "solid", "rv_raddle"), B("bottom", 0.075, 0.095, "solid", "rv_raddle"),
                                    B("top", 0.10, 0.13, "solid", "rv_raddle")],
                [PN(0.40, 0.60, "ob_tartan", "rv_smoke_dk", "rv_smoke", 0.30)], fabric="cloth.wool.fulled")
    p_smoke_plain = P("rv_smoke_dk", 0.06, [B("bottom", 0.0, 0.03, "solid", "rv_raddle")], fabric="cloth.wool.fulled")
    p_oat = P("rv_oatmeal", 0.06, fabric="cloth.weave.twill")
    p_leather = P("rv_leather", 0.04, fabric="leather.polished")
    p_raddle = P("rv_raddle", 0.05, fabric="cloth.wool.fulled")
    p_bronze = P("rv_bronze", 0.03, fabric="metal.bronze")
    p_chalk = P("rv_oatmeal", 0.04, [B("bottom", 0.0, 0.05, "solid", "rv_raddle")], fabric="leather.buckskin")
    p_bonnet = P("rv_smoke_dk", 0.05, [B("bottom", 0.0, 0.03, "solid", "rv_raddle")], fabric="cloth.felt")
    p_bedroll = P("rv_smoke", 0.06, [], [PN(0.0, 1.0, "ob_tartan", "rv_fir", "rv_smoke_dk", 0.25)], fabric="cloth.wool.fulled")
    p_rope = P("rv_oatmeal", 0.04, fabric="straw.plaited")

    # ---- shared slots: chalked buckskin gloves, trews and brogue boots -------------------------------------------
    items.append(PIECE(f"{px}_chalked_gloves", "Red-Chalk Reiver's Chalked Buckskin Gloves (Raddle-Stained Cuffs)", "gloves",
                       full_gloves(f"{px}_glv", p_raddle, p_chalk, f0=0.60, ease=0.013)))
    legs, feet = legs_boots(px, p_smoke_plain, p_leather, p_leather, p_raddle, top=0.40)
    items.append(PIECE(f"{px}_smoked_trews", "Red-Chalk Reiver's Smoked-Wool Trews", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_brogue_boots", "Red-Chalk Reiver's Raddle-Cuffed Brogue Boots", "feet", feet))

    # ---- reiver -----------------------------------------------------------------------------------------------
    items.append(PIECE(f"{px}_raddle_bonnet", "Red-Chalk Reiver's Smoked Bonnet & Raddle Band", "head",
                       [ob.cap(f"{px}_bonnet", p_bonnet, f_brow=0.70), ob.head_band(f"{px}_bonnet_band", p_raddle, f0=0.66, f1=0.72, ease=0.020)],
                       covers_hair=True))
    tr, slv = ob.tunic(f"{px}_rv", p_smoke, hem="thigh")
    bl = ob.belt(f"{px}_rv_belt", p_leather, [tr])
    torso_rv = PIECE(f"{px}_raddle_tunic", "Red-Chalk Reiver's Cut-Sett Smoked Tunic, Raddle Bands & the Turned Disc", "torso",
                     [tr, slv, bl] + turned_disc(f"{px}_rv_disc", [tr]))
    items.append(torso_rv)
    pk, oc = ob.pack(f"{px}_rv_pack", torso_rv, p_leather, p_smoke_plain)
    items.append(PIECE(f"{px}_raid_roll", "Red-Chalk Reiver's Plaid Bedroll & Raiding Rope", "back",
                       ob.lock_back(pk + [ob.bedroll(f"{px}_rv_roll", oc, p_bedroll), ob.coil(f"{px}_rv_rope", oc, p_rope)])))
    outs["bf04_reiver"] = outfit("bf04_reiver", s, f"{px}_raddle_bonnet", f"{px}_raddle_tunic", f"{px}_chalked_gloves",
                                 f"{px}_smoked_trews", f"{px}_brogue_boots", f"{px}_raid_roll",
                                 {"R": "bdt_rv_free_clan_broadsword", "L": "clan_turned_bronze_disc"})

    # ---- toll-man ---------------------------------------------------------------------------------------------
    p_hat = P("rv_smoke_dk", 0.05, [B("bottom", 0.0, 0.02, "solid", "rv_raddle")], fabric="cloth.felt.boiled")
    items.append(PIECE(f"{px}_toll_hat", "Red-Chalk Toll-Man's Broad Felt Hat & Raddle Cord", "head",
                       [ob.cap(f"{px}_hat_crown", p_hat, f_brow=0.66, ease=0.020), brim(f"{px}_hat_brim", 0.66, 0.065, p_hat, ease=0.022, droop=0.012),
                        ob.head_band(f"{px}_hat_cord", p_raddle, f0=0.67, f1=0.71, ease=0.026)], covers_hair=True))
    tr2, slv2 = ob.tunic(f"{px}_tm", p_smoke, hem="knee")
    bl2 = ob.belt(f"{px}_tm_belt", p_leather, [tr2])
    sash = lib.proud_sash_baldric(f"{px}_tm_sash", p_raddle, [tr2], width=0.058)
    purse_p, purse_n = ob.on_surface([bl2], spine_at(core.WAIST - 0.01) + np.array([0.12, -0.08, 0.0]))
    purse = ob.seated_blob(f"{px}_tm_purse", purse_p, purse_n, (0.050, 0.030, 0.062), p_leather, "Hips")
    torso_tm = PIECE(f"{px}_toll_coat", "Red-Chalk Toll-Man's Smoked Coat, Raddle Sash, Toll Purse & the Turned Disc", "torso",
                     [tr2, slv2, bl2, sash, purse] + turned_disc(f"{px}_tm_disc", [tr2, sash], side="L"))
    items.append(torso_tm)
    pk2, oc2 = ob.pack(f"{px}_tm_pack", torso_tm, p_leather, p_smoke_plain, w=0.18, h=0.20)
    ledger = ob.on_pack(f"{px}_tm_ledger", oc2, 0.0, 0.02, (0.10, 0.035, 0.12), p_leather)
    items.append(PIECE(f"{px}_toll_box", "Red-Chalk Toll-Man's Toll Box & Plaid Roll", "back",
                       ob.lock_back(pk2 + [ledger, ob.bedroll(f"{px}_tm_roll", oc2, p_bedroll, dz=0.13)])))
    outs["bf04_tollman"] = outfit("bf04_tollman", s, f"{px}_toll_hat", f"{px}_toll_coat", f"{px}_chalked_gloves",
                                  f"{px}_smoked_trews", f"{px}_brogue_boots", f"{px}_toll_box",
                                  {"R": "sk_paktong_steelyard_scale", "L": "bdt_rv_tolled_bale"})

    # ---- company sergeant -------------------------------------------------------------------------------------
    p_steel = P("rv_smoke_dk", 0.03, [B("bottom", 0.0, 0.03, "solid", "rv_bronze")], fabric="metal.steel.hammered")
    items.append(PIECE(f"{px}_raddle_helm", "Red-Chalk Sergeant's Bronze-Rimmed Helm & Raddle Band", "head",
                       [ob.helm(f"{px}_helm", p_steel, comb=0.003), ob.head_band(f"{px}_helm_band", p_raddle, f0=0.70, f1=0.76, ease=0.030)],
                       covers_hair=True))
    tr3, slv3 = ob.tunic(f"{px}_sg", p_smoke, hem="thigh")
    brig = ob.chest_plate(f"{px}_sg_brig", tr3, P("rv_oxblood", 0.04, [B("bottom", 0.0, 0.03, "solid", "rv_raddle")], fabric="leather.cuir_bouilli"),
                          core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.25 * math.pi, 1.75 * math.pi), clearance=0.0105)
    shawl = lib.proud_collar_shawl(f"{px}_sg_shawl", 0.122, p_raddle, [tr3, brig], drop=0.098)
    bl3 = ob.belt(f"{px}_sg_belt", p_leather, [tr3, brig])
    items.append(PIECE(f"{px}_sergeant_brig", "Red-Chalk Sergeant's Oxblood Brigandine, Raddle Mantle & the Turned Disc", "torso",
                       [tr3, slv3, brig, shawl, bl3] + turned_disc(f"{px}_sg_disc", [brig, shawl], r=0.046)))
    torso_sg = items[-1]
    pk3, oc3 = ob.pack(f"{px}_sg_pack", torso_sg, p_leather, p_smoke_plain)
    items.append(PIECE(f"{px}_sergeant_roll", "Red-Chalk Sergeant's Plaid Roll & Pennant Case", "back",
                       ob.lock_back(pk3 + [ob.bedroll(f"{px}_sg_roll", oc3, p_bedroll),
                                           lib.capped_tube(f"{px}_sg_case", [oc3 + np.array([0.07, 0.032, -0.10]), oc3 + np.array([0.11, 0.032, 0.20])],
                                                           0.020, 0.018, p_raddle, n=10, rigid_joint="Spine2")])))
    items.append(PIECE(f"{px}_sergeant_gauntlets", "Red-Chalk Sergeant's Bronze-Cuffed Gauntlets", "gloves",
                       pf.forged_plate_gauntlets(f"{px}_sg_glv", p_bronze, p_chalk, couter=False, f0=0.46)))
    outs["bf04_sergeant"] = outfit("bf04_sergeant", s, f"{px}_raddle_helm", f"{px}_sergeant_brig", f"{px}_sergeant_gauntlets",
                                   f"{px}_smoked_trews", f"{px}_brogue_boots", f"{px}_sergeant_roll",
                                   {"R": "bdt_rv_free_clan_broadsword", "L": "bdt_rv_red_chalk_skein"})
    return items, outs


# =================================================================================================================
# PF-07 the Lake Reavers (rustic_clansmen): lye-grey wool, oilskin and tar, rope, bronze; lye-white hands; the disc
# worn face-up; the flag a white fir over a bronze oar on lye-grey
# =================================================================================================================
TIERS.update({
    "pf07_oarsman": (0.012, "PF-07 Lake Reaver Oarsman (Lye-Grey, Lye-White Hands, the Disc Face-Up)"),
    "pf07_steersman": (0.006, "PF-07 Lake Reaver Lye-Boat Steersman (Oilskin Coat, the Fir-and-Oar Badge)"),
    "pf07_oar_thane": (0.003, "PF-07 Lake Reaver Oar-Thane (Verdigris Scale, White-Fir Mantle)"),
})


def fir_oar_badge(name: str, hosts: Sequence[Any], target: np.ndarray, scale: float = 1.0) -> List[Any]:
    """The Lake Reavers' flag as a badge: a lye-grey roundel, a bronze oar across it, a white fir upright over it."""
    p_grey = P("lr_lyegrey", 0.03, fabric="cloth.felt")
    p_white = P("lr_firwhite", 0.03, fabric="cloth.felt")
    p_bronze = P("lr_bronze", 0.03, fabric="metal.bronze")
    p, n = ob.on_surface(hosts, target)
    side = np.cross(n, np.array([0.0, 0.0, 1.0]))
    side /= max(float(np.linalg.norm(side)), 1e-6)
    up = np.cross(side, n)
    c = p + n * 0.004
    rd = 0.036 * scale
    out = ob.disc(f"{name}_field", hosts, target, rd, p_grey, thick=0.006)
    lift = n * 0.0075
    out.append(lib.capped_tube(f"{name}_oar", [c + lift - side * rd * 0.85 - up * rd * 0.55, c + lift + side * rd * 0.85 + up * rd * 0.55],
                               0.0040 * scale, 0.0055 * scale, p_bronze, n=8, rigid_joint="Spine2"))
    trunk = [c + lift * 1.6 - up * rd * 0.70, c + lift * 1.6 + up * rd * 0.80]
    out.append(lib.capped_tube(f"{name}_fir", trunk, 0.0032 * scale, 0.0032 * scale, p_white, n=6, rigid_joint="Spine2"))
    for k, (h, w) in enumerate(((0.45, 0.55), (0.05, 0.42), (-0.35, 0.28))):
        y = c + lift * 1.6 + up * rd * h
        out.append(lib.capped_tube(f"{name}_fir_{k}", [y - side * rd * w, y + side * rd * w], 0.0030 * scale, 0.0030 * scale, p_white, n=6,
                                   rigid_joint="Spine2"))
    for o in out:
        o.no_conform = True
    return out


def face_up_disc(name: str, hosts: Sequence[Any], side: str = "R", r: float = 0.040) -> List[Any]:
    """The clan disc worn face-up: bright turned bronze, its boss out."""
    return ob.disc(name, hosts, ob.shoulder_front(side), r, P("lr_bronze", 0.03, fabric="metal.bronze"), thick=0.007,
                   boss_paint=P("lr_verdigris", 0.02, fabric="metal.bronze.verdigris"), boss_r=0.013)


def build_pf07(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_pf07"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_lye = P("lr_lyegrey", 0.06, [B("bottom", 0.0, 0.06, "solid", "lr_tar"), B("top", 0.10, 0.12, "solid", "lr_lyewhite")], fabric="cloth.wool.fulled")
    p_lye_plain = P("lr_wool", 0.06, [B("bottom", 0.0, 0.05, "solid", "lr_tar")], fabric="cloth.wool.fulled")
    p_oil = P("lr_oilskin", 0.05, [B("bottom", 0.0, 0.05, "solid", "lr_tar")], fabric="cloth.oilskin.tarred_seams")
    p_tar = P("lr_tar", 0.04, fabric="leather.polished")
    p_rope = P("lr_rope", 0.04, fabric="straw.plaited")
    p_white = P("lr_lyewhite", 0.05, [B("bottom", 0.0, 0.03, "solid", "lr_rope")], fabric="leather.buckskin")
    p_bronze = P("lr_bronze", 0.03, fabric="metal.bronze")
    p_cap = P("lr_lyegrey", 0.05, [B("bottom", 0.0, 0.025, "solid", "lr_lyewhite")], fabric="cloth.felt")

    # lye-white hands: bleached buckskin gloves, rope-bound at the wrist (the band's own scar read at 30 m)
    items.append(PIECE(f"{px}_lye_hands", "Lake Reaver's Lye-Bleached Hand-Skins & Rope Wrist-Bindings", "gloves",
                       full_gloves(f"{px}_glv", p_rope, p_white, f0=0.62, ease=0.012)))
    legs, feet = legs_boots(px, p_lye_plain, p_tar, p_oil, p_rope, top=0.44)
    items.append(PIECE(f"{px}_tarred_trews", "Lake Reaver's Tar-Hemmed Lye-Grey Trews", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_oilskin_boots", "Lake Reaver's Tarred Oilskin Lake Boots", "feet", feet))

    # ---- oarsman ----------------------------------------------------------------------------------------------
    items.append(PIECE(f"{px}_lye_cap", "Lake Reaver Oarsman's Lye-Grey Felt Cap", "head",
                       [ob.cap(f"{px}_cap", p_cap, f_brow=0.70)], covers_hair=True))
    tr, slv = ob.tunic(f"{px}_oa", p_lye, hem="thigh", sleeves=0.62)
    bl = ob.belt(f"{px}_oa_belt", p_rope, [tr])
    torso_oa = PIECE(f"{px}_oar_smock", "Lake Reaver Oarsman's Lye-Grey Smock, Rope Belt & the Disc Face-Up", "torso",
                     [tr, slv, bl] + face_up_disc(f"{px}_oa_disc", [tr]))
    items.append(torso_oa)
    pk, oc = ob.pack(f"{px}_oa_pack", torso_oa, p_tar, p_lye_plain)
    items.append(PIECE(f"{px}_oilskin_roll", "Lake Reaver Oarsman's Oilskin Roll & Mooring Rope", "back",
                       ob.lock_back(pk + [ob.bedroll(f"{px}_oa_roll", oc, p_oil), ob.coil(f"{px}_oa_rope", oc, p_rope)])))
    outs["pf07_oarsman"] = outfit("pf07_oarsman", s, f"{px}_lye_cap", f"{px}_oar_smock", f"{px}_lye_hands",
                                  f"{px}_tarred_trews", f"{px}_oilskin_boots", f"{px}_oilskin_roll", {"R": "bdt_lr_lye_hook"})

    # ---- steersman --------------------------------------------------------------------------------------------
    items.append(PIECE(f"{px}_oilskin_hood", "Lake Reaver Steersman's Tarred Oilskin Hood", "head",
                       [ob.hood_up(f"{px}_hood", p_oil, open_front=0.86, low=-0.16, ease=0.022, ease_low=0.036)], covers_hair=True))
    tr2, slv2 = ob.tunic(f"{px}_st", p_oil, hem="knee")
    bl2 = ob.belt(f"{px}_st_belt", p_tar, [tr2])
    torso_st = PIECE(f"{px}_steer_coat", "Lake Reaver Steersman's Oilskin Coat & the White-Fir-and-Oar Badge", "torso",
                     [tr2, slv2, bl2] + fir_oar_badge(f"{px}_st_badge", [tr2], ob.shoulder_front("L")) + face_up_disc(f"{px}_st_disc", [tr2]))
    items.append(torso_st)
    pk2, oc2 = ob.pack(f"{px}_st_pack", torso_st, p_tar, p_lye_plain)
    lamp = ob.on_pack(f"{px}_st_lamp", oc2, 0.0, -0.02, (0.050, 0.045, 0.080), p_bronze)
    items.append(PIECE(f"{px}_lamp_pack", "Lake Reaver Steersman's Bronze Night-Lamp & Oilskin Roll", "back",
                       ob.lock_back(pk2 + [lamp, ob.bedroll(f"{px}_st_roll", oc2, p_oil, dz=0.12)])))
    outs["pf07_steersman"] = outfit("pf07_steersman", s, f"{px}_oilskin_hood", f"{px}_steer_coat", f"{px}_lye_hands",
                                    f"{px}_tarred_trews", f"{px}_oilskin_boots", f"{px}_lamp_pack",
                                    {"R": "bdt_lr_lye_hook", "L": "bdt_lr_oar_badge"})

    # ---- oar-thane --------------------------------------------------------------------------------------------
    p_scale = P("lr_bronze", 0.03, [B("bottom", 0.0, 0.03, "solid", "lr_verdigris")], [PN(0.0, 1.0, "lamellar_scale", "lr_verdigris", "lr_bronze", 0.12)],
                fabric="armor.lamellar.bronze")
    p_fir = P("lr_firwhite", 0.05, [B("bottom", 0.0, 0.02, "solid", "lr_lyegrey")], fabric="cloth.wool.fulled")
    items.append(PIECE(f"{px}_thane_helm", "Oar-Thane's Bronze Helm & White-Fir Band", "head",
                       [ob.helm(f"{px}_helm", P("lr_bronze", 0.03, [B("bottom", 0.0, 0.03, "solid", "lr_verdigris")], fabric="metal.bronze"), comb=0.004),
                        ob.head_band(f"{px}_helm_band", p_fir, f0=0.70, f1=0.75, ease=0.030)], covers_hair=True))
    tr3, slv3 = ob.tunic(f"{px}_th", p_lye, hem="thigh")
    scale_pl = ob.chest_plate(f"{px}_th_scale", tr3, p_scale, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    mantle = lib.proud_collar_shawl(f"{px}_th_mantle", 0.124, p_fir, [tr3, scale_pl], drop=0.100)
    bl3 = ob.belt(f"{px}_th_belt", p_tar, [tr3, scale_pl])
    torso_th = PIECE(f"{px}_thane_scale", "Oar-Thane's Verdigris Bronze Scale, White-Fir Mantle & Badges", "torso",
                     [tr3, slv3, scale_pl, mantle, bl3] + face_up_disc(f"{px}_th_disc", [scale_pl, mantle], side="R", r=0.046)
                     + fir_oar_badge(f"{px}_th_badge", [scale_pl], chest_front(core.CHEST - 0.02, 0.03, x=0.0), scale=1.2))
    items.append(torso_th)
    items.append(PIECE(f"{px}_thane_gauntlets", "Oar-Thane's Bronze Gauntlets over Lye-White Hands", "gloves",
                       pf.forged_plate_gauntlets(f"{px}_th_glv", p_bronze, p_white, couter=False, f0=0.46)))
    items.append(PIECE(f"{px}_thane_cape", "Oar-Thane's Lye-Grey Cape, White-Fir Hem", "back",
                       ob.lock_back(ob.cape_over(f"{px}_th", torso_th, P("lr_lyegrey", 0.06, [B("bottom", 0.0, 0.08, "solid", "lr_firwhite")], fabric="cloth.wool.fulled")))))
    outs["pf07_oar_thane"] = outfit("pf07_oar_thane", s, f"{px}_thane_helm", f"{px}_thane_scale", f"{px}_thane_gauntlets",
                                    f"{px}_tarred_trews", f"{px}_oilskin_boots", f"{px}_thane_cape",
                                    {"R": "bdt_lr_lye_hook", "L": "bdt_lr_oar_badge"})
    return items, outs


# =================================================================================================================
# PF-08 the Bargewreckers (iron_republic and rustic_clansmen): fishers by day, wreckers by night (each rank twice:
# unmasked and masked); the mark an oar across a hung net
# =================================================================================================================
TIERS.update({
    "pf08_fisher": (0.006, "PF-08 Bargewrecker Fisher (by day: Gansey, Tarred Apron, the Oar-and-Net)"),
    "pf08_wrecker": (0.006, "PF-08 Bargewrecker Wrecker (by night: Tarred Hood and Mask)"),
    "pf08_hookman": (0.003, "PF-08 Bargewrecker Net-and-Hook Man (by day)"),
    "pf08_hookman_night": (0.003, "PF-08 Bargewrecker Net-and-Hook Man (by night, masked)"),
    "pf08_speaker": (0.0015, "PF-08 Bargewrecker Speaker of the Thing (by day)"),
    "pf08_speaker_night": (0.0015, "PF-08 Bargewrecker Speaker of the Thing (by night, masked)"),
})


def oar_net_mark(name: str, oc: np.ndarray, w: float = 0.16, h: float = 0.18) -> List[Any]:
    """The Bargewreckers' mark on the pack: a hung net (a hemp mesh panel) with an oar across it."""
    p_net = P("bw_hemp", 0.04, [], [PN(0.0, 1.0, "net_mesh", "bw_hemp", "bw_tar", 0.10)], fabric="cloth.weave.burlap")
    p_oar = P("bw_oar", 0.04, fabric="cloth.bark.cedar")
    net = ob.on_pack(f"{name}_net", oc, 0.0, -0.01, (0.5 * w, 0.020, 0.5 * h), p_net)
    oar = lib.capped_tube(f"{name}_oar", [oc + np.array([-0.17, 0.016, -0.13]), oc + np.array([0.17, 0.016, 0.15])], 0.012, 0.012, p_oar, n=10, rigid_joint="Spine2")
    blade = ob.seated_blob(f"{name}_blade", oc + np.array([0.19, 0.016, 0.17]), ob.BACK_DIR, (0.050, 0.010, 0.085), p_oar, "Spine2")
    return [net, oar, blade]


def build_pf08(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_pf08"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_gansey = P("bw_fisher", 0.05, [B("bottom", 0.0, 0.04, "solid", "bw_fisher_dk"), B("top", 0.10, 0.16, "checks", "bw_fisher_dk", "bw_fisher", 0.05)],
                 fabric="cloth.gansey.sea_knit")
    p_canvas = P("bw_canvas", 0.06, [B("bottom", 0.0, 0.05, "solid", "bw_tar")], fabric="cloth.canvas.oiled")
    p_tar = P("bw_tar", 0.04, fabric="cloth.oilskin.tarred_seams")
    p_night = P("bw_night", 0.06, [B("bottom", 0.0, 0.03, "solid", "bw_tar")], fabric="cloth.oilskin.tarred_seams")
    p_leather = P("bw_tar", 0.04, fabric="leather.polished")
    p_hemp = P("bw_hemp", 0.04, fabric="straw.plaited")
    p_wool = P("bw_fisher_dk", 0.06, [B("bottom", 0.0, 0.04, "solid", "bw_tar")], fabric="cloth.wool.fulled")
    p_knit = P("bw_fisher_dk", 0.05, [B("bottom", 0.0, 0.03, "solid", "bw_rep_red")], fabric="cloth.gansey.sea_knit")
    p_rep = P("bw_fisher_dk", 0.05, [B("bottom", 0.0, 0.06, "ob_rep_braid", "bw_rep_red", "bw_fisher_dk", 0.10)], fabric="cloth.wool.fulled")

    items.append(PIECE(f"{px}_net_mitts", "Bargewrecker's Tarred Net-Hauling Mitts", "gloves",
                       full_gloves(f"{px}_glv", p_hemp, p_leather, f0=0.62, ease=0.013)))
    legs, feet = legs_boots(px, p_wool, p_leather, p_tar, p_hemp, top=0.46)
    items.append(PIECE(f"{px}_wool_breeks", "Bargewrecker's Tar-Hemmed Wool Breeks", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_wading_boots", "Bargewrecker's Tarred Wading Boots", "feet", feet))

    # heads: by day the knit cap or the sou'wester; by night the tarred hood and the cloth mask below the eyes
    items.append(PIECE(f"{px}_knit_cap", "Bargewrecker's Sea-Knit Cap", "head", [ob.cap(f"{px}_cap", p_knit, f_brow=0.70)], covers_hair=True))
    items.append(PIECE(f"{px}_souwester", "Bargewrecker Hook-Man's Tarred Sou'wester", "head",
                       [ob.cap(f"{px}_sw_crown", p_tar, f_brow=0.64, ease=0.020), brim(f"{px}_sw_brim", 0.64, 0.055, p_tar, ease=0.022, droop=0.028)],
                       covers_hair=True))
    mask, _q = ob.veil(f"{px}_mask", p_night)
    items.append(PIECE(f"{px}_night_mask", "Bargewrecker's Night Hood & Wrecker's Mask", "head",
                       [ob.hood_up(f"{px}_nhood", p_night, open_front=0.84, low=-0.16), mask], covers_hair=True, covers_face=True))
    items.append(PIECE(f"{px}_speaker_cap", "Bargewrecker Speaker's Republic Felt Cap & Oar Badge", "head",
                       [ob.cap(f"{px}_sp_cap", P("bw_rep_red", 0.05, [B("bottom", 0.0, 0.02, "solid", "bw_fisher_dk")], fabric="cloth.felt"), f_brow=0.68),
                        ob.head_band(f"{px}_sp_band", p_hemp, f0=0.66, f1=0.70, ease=0.020)], covers_hair=True))

    # ---- fisher / wrecker: one gansey and apron, one oar-and-net pack -----------------------------------------
    tr, slv = ob.tunic(f"{px}_fi", p_gansey, hem="thigh")
    apron = ob.torso_tube(f"{px}_fi_apron", core.CHEST - 0.02, core.KNEE + 0.06, 0.036, p_canvas, n=40, rows=16,
                          hang_from=core.WAIST - 0.02, flare=0.06, arc=(0.62 * math.pi, 1.38 * math.pi))
    bl = ob.belt(f"{px}_fi_belt", p_hemp, [tr, apron])
    torso_fi = PIECE(f"{px}_gansey_apron", "Bargewrecker's Fisher Gansey & Tarred Canvas Apron", "torso", [tr, slv, apron, bl])
    items.append(torso_fi)
    pk, oc = ob.pack(f"{px}_fi_pack", torso_fi, p_leather, p_canvas)
    items.append(PIECE(f"{px}_oar_net_pack", "Bargewrecker's Hung Net & Oar (the Band's Mark)", "back", ob.lock_back(pk + oar_net_mark(f"{px}_fi_mark", oc))))
    for tid, head, beard in (("pf08_fisher", f"{px}_knit_cap", True), ("pf08_wrecker", f"{px}_night_mask", False)):
        outs[tid] = outfit(tid, s, head, f"{px}_gansey_apron", f"{px}_net_mitts", f"{px}_wool_breeks", f"{px}_wading_boots",
                           f"{px}_oar_net_pack",
                           {"L": "bdt_bw_weighted_net"} if tid == "pf08_fisher" else {"R": "bdt_bw_barge_hook", "L": "bdt_bw_weighted_net"},
                           beard=beard)

    # ---- net-and-hook man -------------------------------------------------------------------------------------
    tr2, slv2 = ob.tunic(f"{px}_hk", p_canvas, hem="knee")
    bald = lib.proud_sash_baldric(f"{px}_hk_rope", p_hemp, [tr2], width=0.040)
    bl2 = ob.belt(f"{px}_hk_belt", p_leather, [tr2, bald])
    torso_hk = PIECE(f"{px}_hook_coat", "Bargewrecker Hook-Man's Tarred Canvas Coat & Rope Baldric", "torso", [tr2, slv2, bald, bl2])
    items.append(torso_hk)
    pk2, oc2 = ob.pack(f"{px}_hk_pack", torso_hk, p_leather, p_canvas, w=0.18, h=0.20)
    hooks = [lib.capped_tube(f"{px}_hk_hook_{k}", [oc2 + np.array([x, 0.010, 0.12]), oc2 + np.array([x, 0.010, -0.02]), oc2 + np.array([x + 0.03, 0.014, -0.05])],
                             0.0055, 0.0045, P("bw_iron", 0.03, fabric="metal.iron"), n=8, rigid_joint="Spine2") for k, x in enumerate((-0.05, 0.05))]
    items.append(PIECE(f"{px}_net_hook_pack", "Bargewrecker Hook-Man's Net Bundle, Wrecking Hooks & Oar Mark", "back",
                       ob.lock_back(pk2 + oar_net_mark(f"{px}_hk_mark", oc2, w=0.18, h=0.20) + hooks)))
    for tid, head, beard in (("pf08_hookman", f"{px}_souwester", True), ("pf08_hookman_night", f"{px}_night_mask", False)):
        outs[tid] = outfit(tid, s, head, f"{px}_hook_coat", f"{px}_net_mitts", f"{px}_wool_breeks", f"{px}_wading_boots",
                           f"{px}_net_hook_pack", {"R": "bdt_bw_barge_hook", "L": "bdt_bw_weighted_net"}, beard=beard)

    # ---- speaker of the Thing ---------------------------------------------------------------------------------
    tr3, slv3 = ob.tunic(f"{px}_sp", p_rep, hem="knee")
    shawl = lib.proud_collar_shawl(f"{px}_sp_net", 0.118, P("bw_hemp", 0.04, [], [PN(0.0, 1.0, "net_mesh", "bw_hemp", "bw_tar", 0.08)], fabric="cloth.weave.burlap"),
                                   [tr3], drop=0.092)
    bl3 = ob.belt(f"{px}_sp_belt", p_leather, [tr3])
    torso_sp = PIECE(f"{px}_speaker_coat", "Bargewrecker Speaker's Republic-Braided Coat & Net Mantle", "torso",
                     [tr3, slv3, shawl, bl3] + ob.disc(f"{px}_sp_disc", [tr3, shawl], ob.shoulder_front("L"), 0.040,
                                                      P("rv_bronze", 0.03, fabric="metal.bronze"), thick=0.007,
                                                      boss_paint=P("rv_bronze_dk", 0.03, fabric="metal.bronze.verdigris"), boss_r=0.012))
    items.append(torso_sp)
    items.append(PIECE(f"{px}_speaker_cloak", "Bargewrecker Speaker's Tarred Cloak (the Oar-and-Net Painted)", "back",
                       ob.lock_back(ob.cape_over(f"{px}_sp", torso_sp, P("bw_night", 0.06, [B("bottom", 0.0, 0.06, "net_mesh", "bw_hemp", "bw_night", 0.10)],
                                                                             fabric="cloth.oilskin.tarred_seams")))))
    for tid, head, beard in (("pf08_speaker", f"{px}_speaker_cap", True), ("pf08_speaker_night", f"{px}_night_mask", False)):
        outs[tid] = outfit(tid, s, head, f"{px}_speaker_coat", f"{px}_net_mitts", f"{px}_wool_breeks", f"{px}_wading_boots",
                           f"{px}_speaker_cloak", {"R": "bdt_bw_barge_hook"}, beard=beard)
    return items, outs


# =================================================================================================================
# BF-12 the Dust-Devils (dasri, the Free): buckskin, sewn hide, black goat-hair cloth, horn; the mark red-ochre horns
# over the painted rock's open red hand
# =================================================================================================================
TIERS.update({
    "bf12_raider": (0.012, "BF-12 Dust-Devil Raider (Buckskin, Goat-Hair Headcloth, the Red Hand)"),
    "bf12_scout": (0.006, "BF-12 Dust-Devil Scout (Litham, Long Gun Case)"),
    "bf12_war_party_leader": (0.003, "BF-12 Dust-Devil War-Party Leader (Ochre Horns, Goat-Hair Cloak)"),
})


def red_hand_mark(name: str, hosts: Sequence[Any], target: np.ndarray, scale: float = 1.0) -> List[Any]:
    """The Dust-Devils' mark: an open red hand (a palm and five fingers in ochre) under two red-ochre horns."""
    p_ochre = P("dd_ochre", 0.03, fabric="leather.buckskin")
    p_horn = P("dd_horn", 0.03, [B("top", 0.0, 0.04, "solid", "dd_ochre")], fabric="armor.lamellar.horn")
    p, n = ob.on_surface(hosts, target)
    side = np.cross(n, np.array([0.0, 0.0, 1.0]))
    side /= max(float(np.linalg.norm(side)), 1e-6)
    up = np.cross(side, n)
    c = p + n * 0.006
    k = 0.032 * scale
    out = ob.disc(f"{name}_palm", hosts, target, 0.62 * k, p_ochre, thick=0.006)
    for i, a in enumerate((-0.62, -0.30, 0.0, 0.30, 0.70)):
        base = c + n * 0.003 + up * (0.45 * k) + side * (0.42 * k * math.sin(a))
        tip = base + (up * math.cos(a) + side * math.sin(a)) * (0.75 * k if i in (1, 2, 3) else 0.55 * k)
        out.append(lib.capped_tube(f"{name}_finger_{i}", [base, tip], 0.0045 * scale, 0.0040 * scale, p_ochre, n=6, rigid_joint="Spine2"))
    for sx in (-1.0, 1.0):
        b0 = c + n * 0.004 + up * (1.45 * k) + side * (sx * 0.35 * k)
        out.append(horn(f"{name}_horn_{'L' if sx > 0 else 'R'}", [b0, b0 + up * 0.35 * k + side * sx * 0.45 * k, b0 + up * 0.90 * k + side * sx * 0.30 * k],
                        0.0070 * scale, 0.0020 * scale, p_horn, n=8, rows=6, rigid_joint="Spine2"))
    for o in out:
        o.no_conform = True
    return out


def build_bf12(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf12"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_buck = P("dd_buck", 0.05, [B("bottom", 0.0, 0.07, "ob_sadu", "dd_ochre", "dd_goathair", 0.12)], fabric="leather.buckskin")
    p_buck_plain = P("dd_buck_dk", 0.05, [B("bottom", 0.0, 0.03, "solid", "dd_ochre")], fabric="leather.buckskin")
    p_goat = P("dd_goathair", 0.07, [B("bottom", 0.0, 0.03, "solid", "dd_ochre")], fabric="cloth.tent.black")
    p_cord = P("dd_ochre", 0.04, fabric="straw.plaited")
    p_wool = P("dd_wool", 0.06, [B("top", 0.0, 0.05, "ob_sadu", "dd_ochre", "dd_goathair", 0.10)], fabric="cloth.wool.fulled")

    items.append(PIECE(f"{px}_buck_gloves", "Dust-Devil's Ochre-Cuffed Buckskin Gloves", "gloves",
                       full_gloves(f"{px}_glv", P("dd_ochre", 0.04, fabric="leather.buckskin"), p_buck_plain, f0=0.60, ease=0.012)))
    legs, feet = legs_boots(px, p_buck_plain, p_buck_plain, p_buck_plain, p_cord, top=0.36)
    items.append(PIECE(f"{px}_buck_leggings", "Dust-Devil's Sewn-Hide Leggings", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_hide_boots", "Dust-Devil's Soft Hide Desert Boots", "feet", feet))

    # ---- raider -----------------------------------------------------------------------------------------------
    items.append(PIECE(f"{px}_goathair_headcloth", "Dust-Devil's Black Goat-Hair Headcloth & Ochre Cord", "head",
                       [ob.hood_up(f"{px}_kef", p_goat, open_front=0.90, low=-0.20), ob.head_band(f"{px}_agal", p_cord, f0=0.70, f1=0.75, ease=0.034)],
                       covers_hair=True))
    tr, slv = ob.tunic(f"{px}_rd", p_buck, hem="knee")
    bl = ob.belt(f"{px}_rd_belt", p_cord, [tr])
    torso_rd = PIECE(f"{px}_buck_shirt", "Dust-Devil Raider's Buckskin Shirt, Sadu Hem & the Red Hand", "torso",
                     [tr, slv, bl] + red_hand_mark(f"{px}_rd_mark", [tr], chest_front(core.CHEST + 0.01, 0.03, x=0.0)))
    items.append(torso_rd)
    pk, oc = ob.pack(f"{px}_rd_pack", torso_rd, p_buck_plain, p_goat)
    skin = ob.on_pack(f"{px}_rd_skin", oc, 0.0, -0.03, (0.070, 0.045, 0.085), P("dd_buck_dk", 0.05, fabric="leather.buckskin"))
    items.append(PIECE(f"{px}_raid_pack", "Dust-Devil Raider's Waterskin & Goat-Hair Roll", "back",
                       ob.lock_back(pk + [skin, ob.bedroll(f"{px}_rd_roll", oc, p_goat, dz=0.12)])))
    outs["bf12_raider"] = outfit("bf12_raider", s, f"{px}_goathair_headcloth", f"{px}_buck_shirt", f"{px}_buck_gloves",
                                 f"{px}_buck_leggings", f"{px}_hide_boots", f"{px}_raid_pack",
                                 {"R": "msh_dasri_silver_jambiya", "L": "bdt_ddv_painted_hand"})

    # ---- scout ------------------------------------------------------------------------------------------------
    lith, _q = ob.veil(f"{px}_lith", p_goat)
    items.append(PIECE(f"{px}_litham", "Dust-Devil Scout's Goat-Hair Headcloth & Litham", "head",
                       [ob.hood_up(f"{px}_sc_kef", p_goat, open_front=0.88, low=-0.18), lith], covers_hair=True, covers_face=True))
    tr2, slv2 = ob.tunic(f"{px}_sc", p_wool, hem="thigh")
    bl2 = ob.belt(f"{px}_sc_belt", p_cord, [tr2])
    torso_sc = PIECE(f"{px}_scout_shirt", "Dust-Devil Scout's Sadu-Banded Wool Shirt & the Red Hand", "torso",
                     [tr2, slv2, bl2] + red_hand_mark(f"{px}_sc_mark", [tr2], ob.shoulder_front("L"), scale=0.8))
    items.append(torso_sc)
    case = lib.build_quiver_or_case_back(f"{px}_sc_case", torso_sc, p_buck_plain, p_goat, p_cord, fletch_paint=p_buck, n_projectiles=1, tilt_x=0.16)
    items.append(PIECE(f"{px}_gun_case", "Dust-Devil Scout's Fringed Long-Gun Case", "back", ob.lock_back(case)))
    outs["bf12_scout"] = outfit("bf12_scout", s, f"{px}_litham", f"{px}_scout_shirt", f"{px}_buck_gloves",
                                f"{px}_buck_leggings", f"{px}_hide_boots", f"{px}_gun_case", {"R": "bdt_ddv_trade_musket"}, beard=False)

    # ---- war-party leader -------------------------------------------------------------------------------------
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    p_horn = P("dd_horn", 0.03, [B("top", 0.0, 0.05, "solid", "dd_ochre")], fabric="armor.lamellar.horn")
    hh = []
    for sx in (-1.0, 1.0):
        b0 = a + (b - a) * 0.86 + left * (sx * 0.055)
        hh.append(horn(f"{px}_wl_horn_{'L' if sx > 0 else 'R'}", [b0, b0 + up * 0.05 + left * sx * 0.07, b0 + up * 0.13 + left * sx * 0.06 - bk * 0.02],
                       0.016, 0.004, p_horn, n=10, rows=8, rigid_joint="Head"))
    items.append(PIECE(f"{px}_horned_cap", "Dust-Devil War-Leader's Ochre-Tipped Horns on a Goat-Hair Cap", "head",
                       [ob.cap(f"{px}_wl_cap", p_goat, f_brow=0.70), ob.head_band(f"{px}_wl_band", p_cord, f0=0.68, f1=0.73, ease=0.022)] + hh,
                       covers_hair=True))
    tr3, slv3 = ob.tunic(f"{px}_wl", p_buck, hem="knee")
    shawl = lib.proud_collar_shawl(f"{px}_wl_shawl", 0.120, P("dd_wool", 0.05, [], [PN(0.0, 1.0, "ob_sadu", "dd_ochre", "dd_goathair", 0.16)], fabric="cloth.wool.fulled"),
                                   [tr3], drop=0.096)
    bl3 = ob.belt(f"{px}_wl_belt", p_cord, [tr3])
    torso_wl = PIECE(f"{px}_war_shirt", "Dust-Devil War-Leader's Buckskin War Shirt, Sadu Mantle & the Great Red Hand", "torso",
                     [tr3, slv3, shawl, bl3] + red_hand_mark(f"{px}_wl_mark", [tr3], chest_front(core.CHEST - 0.01, 0.03, x=0.0), scale=1.3))
    items.append(torso_wl)
    items.append(PIECE(f"{px}_goathair_cloak", "Dust-Devil War-Leader's Black Goat-Hair Cloak", "back",
                       ob.lock_back(ob.cape_over(f"{px}_wl", torso_wl, p_goat))))
    outs["bf12_war_party_leader"] = outfit("bf12_war_party_leader", s, f"{px}_horned_cap", f"{px}_war_shirt", f"{px}_buck_gloves",
                                           f"{px}_buck_leggings", f"{px}_hide_boots", f"{px}_goathair_cloak",
                                           {"R": "msh_dasri_silver_jambiya", "L": "bdt_ddv_painted_hand"})
    return items, outs


# =================================================================================================================
# BF-11 the Black Ninth (xanadu): black-dyed silk, yak-hair veils over turbans, shrine gilt, black yak fur, crimson
# lacquer; the mark the eight-spoked wheel inverted and blacked
# =================================================================================================================
TIERS.update({
    "bf11_shadow": (0.008, "BF-11 Black Ninth Shadow (Black Silk, Yak-Hair Veil, Rope)"),
    "bf11_shadow_pilgrim": (0.004, "BF-11 Black Ninth Shadow in a Pilgrim's Disguise"),
    "bf11_ronin_warden": (0.006, "BF-11 Black Ninth Ronin Warden (an Unpaid Road Warden's Coat, Seal and Musket)"),
    "bf11_sworn": (0.003, "BF-11 Sworn of the Ninth (Black Yak Fur, Crimson-Laced Black Lamellar)"),
})


def blacked_wheel(name: str, hosts: Sequence[Any], target: np.ndarray, r: float = 0.038) -> List[Any]:
    """The Black Ninth's mark: the eight-spoked wheel, upside down and blacked, a thin gilt rim left showing."""
    # plain black lacquer: the spokes below draw the wheel (the Tocharian wheel motif is Xanadu's own, not an outlaw's)
    p_disc = P("xb_black", 0.03, [B("bottom", 0.0, 0.004, "solid", "xb_gilt")], fabric="armor.lamellar.urushi")
    p_gilt = P("xb_gilt", 0.02, fabric="metal.gold")
    out = ob.disc(name, hosts, target, r, p_disc, thick=0.007, boss_paint=p_gilt, boss_r=0.008)
    p, n = ob.on_surface(hosts, target)
    side = np.cross(n, np.array([0.0, 0.0, 1.0]))
    side /= max(float(np.linalg.norm(side)), 1e-6)
    up = np.cross(side, n)
    c = p + n * 0.009
    for k in range(8):
        a = math.pi * (k / 4.0) + math.pi / 8.0
        d = side * math.cos(a) + up * math.sin(a)
        out.append(lib.capped_tube(f"{name}_spoke_{k}", [c + d * r * 0.22, c + d * r * 0.86], 0.0024, 0.0024, P("xb_ash", 0.02, fabric="metal.iron"),
                                   n=6, rigid_joint="Spine2"))
    for o in out:
        o.no_conform = True
    return out


def build_bf11(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf11"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_silk = P("xb_black_silk", 0.04, [B("bottom", 0.0, 0.03, "solid", "xb_ash")], fabric="cloth.silk.slub")
    p_yak = P("xb_yak", 0.07, fabric="fur.yak")
    p_leather = P("xb_black", 0.04, fabric="leather.polished")
    p_lac = P("xb_lac", 0.03, fabric="armor.lamellar.urushi")
    p_rope = P("xb_ash", 0.04, fabric="straw.plaited")
    p_silk_legs = P("xb_black", 0.05, fabric="cloth.silk.slub")

    items.append(PIECE(f"{px}_black_gloves", "Black Ninth Black Silk-Wrapped Gloves", "gloves",
                       full_gloves(f"{px}_glv", p_silk, p_leather, f0=0.60, ease=0.012)))
    legs, feet = legs_boots(px, p_silk_legs, p_leather, p_leather, p_silk, top=0.40)
    items.append(PIECE(f"{px}_black_trousers", "Black Ninth Black Silk Trousers", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_felt_boots", "Black Ninth Black Felt-Soled Boots", "feet", feet))

    # ---- shadow -----------------------------------------------------------------------------------------------
    veil_s, _q = ob.veil(f"{px}_sh_veil", P("xb_yak", 0.07, fabric="cloth.tent.black"))
    trb = turban(f"{px}_sh_turban", p_silk, f0=0.60, f1=1.08, bulge=0.026, ease=0.018)
    items.append(PIECE(f"{px}_yak_veil_turban", "Black Ninth Shadow's Black Silk Turban & Yak-Hair Veil", "head",
                       ([trb] if not isinstance(trb, list) else trb) + [veil_s], covers_hair=True, covers_face=True))
    tr, slv = ob.tunic(f"{px}_sh", p_silk, hem="thigh")
    bl = ob.belt(f"{px}_sh_belt", p_rope, [tr])
    torso_sh = PIECE(f"{px}_shadow_silk", "Black Ninth Shadow's Black Silk Jacket, Rope Belt & the Blacked Wheel", "torso",
                     [tr, slv, bl] + blacked_wheel(f"{px}_sh_mark", [tr], ob.shoulder_front("L")))
    items.append(torso_sh)
    pk, oc = ob.pack(f"{px}_sh_pack", torso_sh, p_leather, p_silk)
    bag = ob.on_pack(f"{px}_sh_caltrops", oc, 0.06, -0.06, (0.040, 0.030, 0.050), p_leather)
    items.append(PIECE(f"{px}_rope_pack", "Black Ninth Shadow's Climbing Rope & Caltrop Bag", "back",
                       ob.lock_back(pk + [ob.coil(f"{px}_sh_rope", oc, p_rope, r_ring=0.080), bag])))
    outs["bf11_shadow"] = outfit("bf11_shadow", s, f"{px}_yak_veil_turban", f"{px}_shadow_silk", f"{px}_black_gloves",
                                 f"{px}_black_trousers", f"{px}_felt_boots", f"{px}_rope_pack",
                                 {"R": "ord_violet_dao", "L": "bdt_xb_caltrop_pouch"}, beard=False)

    # ---- the pilgrim disguise (the shadow's second outfit) -----------------------------------------------------
    p_pil = P("xb_pilgrim", 0.06, [B("bottom", 0.0, 0.06, "ob_xan_cholet", "xb_pilgrim_red", "xb_pilgrim", 0.12)], fabric="cloth.wool.fulled")
    p_straw = P("xb_pilgrim", 0.05, fabric="straw.plaited")
    items.append(PIECE(f"{px}_pilgrim_hat", "Pilgrim's Broad Straw Hat (the Black Ninth's Disguise)", "head",
                       [ob.cap(f"{px}_pg_crown", p_straw, f_brow=0.64, ease=0.022), brim(f"{px}_pg_brim", 0.64, 0.085, p_straw, ease=0.024, droop=0.020)],
                       covers_hair=True))
    tr2, slv2 = ob.tunic(f"{px}_pg", p_pil, hem="knee")
    sash = lib.proud_sash_baldric(f"{px}_pg_sash", P("xb_pilgrim_red", 0.05, fabric="cloth.wool.fulled"), [tr2], width=0.050)
    bl2 = ob.belt(f"{px}_pg_belt", p_rope, [tr2, sash])
    # the mark hidden in plain sight: a small blacked wheel at the belt, where a pilgrim keeps a prayer token
    wheel_tgt = spine_at(core.WAIST) + np.array([-0.11, -0.09, 0.0])
    torso_pg = PIECE(f"{px}_pilgrim_robe", "Pilgrim's Robe & Red Sash, a Blacked Wheel Token at the Belt", "torso",
                     [tr2, slv2, sash, bl2] + blacked_wheel(f"{px}_pg_mark", [bl2], wheel_tgt, r=0.026))
    items.append(torso_pg)
    pk2, oc2 = ob.pack(f"{px}_pg_pack", torso_pg, p_leather, p_pil)
    items.append(PIECE(f"{px}_pilgrim_bundle", "Pilgrim's Bedroll Bundle (a Shadow's Rope Inside)", "back",
                       ob.lock_back(pk2 + [ob.bedroll(f"{px}_pg_roll", oc2, p_pil, r=0.055)])))
    outs["bf11_shadow_pilgrim"] = outfit("bf11_shadow_pilgrim", s, f"{px}_pilgrim_hat", f"{px}_pilgrim_robe", f"{px}_black_gloves",
                                         f"{px}_black_trousers", f"{px}_felt_boots", f"{px}_pilgrim_bundle",
                                         {"R": "pil_lacquered_pilgrim_gourd", "L": "bdt_xb_tea_brick"})

    # ---- ronin warden -----------------------------------------------------------------------------------------
    p_ward = P("xb_warden", 0.06, [B("bottom", 0.0, 0.05, "solid", "xb_black"), B("top", 0.10, 0.12, "solid", "xb_gilt")], fabric="cloth.wool.fulled")
    p_hat = P("xb_black", 0.05, [B("bottom", 0.0, 0.02, "solid", "xb_lac")], fabric="cloth.felt.boiled")
    items.append(PIECE(f"{px}_warden_hat", "Ronin Warden's Black Felt Road Hat", "head",
                       [ob.cap(f"{px}_wd_crown", p_hat, f_brow=0.66, ease=0.020), brim(f"{px}_wd_brim", 0.66, 0.070, p_hat, ease=0.022, droop=0.010)],
                       covers_hair=True))
    tr3, slv3 = ob.tunic(f"{px}_wd", p_ward, hem="knee")
    bl3 = ob.belt(f"{px}_wd_belt", p_leather, [tr3])
    seal_p, seal_n = ob.on_surface([tr3], chest_front(core.CHEST - 0.03, 0.03, x=-0.04))
    seal = ob.seated_blob(f"{px}_wd_seal", seal_p, seal_n, (0.026, 0.016, 0.034), P("xb_gilt", 0.03, fabric="metal.bronze"), "Spine2")
    torso_wd = PIECE(f"{px}_warden_coat", "Ronin Warden's Faded Road-Warden Coat, Unpaid Seal & the Blacked Wheel", "torso",
                     [tr3, slv3, bl3, seal] + blacked_wheel(f"{px}_wd_mark", [tr3], ob.shoulder_front("L")))
    items.append(torso_wd)
    case = lib.build_quiver_or_case_back(f"{px}_wd_case", torso_wd, p_leather, p_silk, p_lac, fletch_paint=p_ward, n_projectiles=1, tilt_x=0.14)
    items.append(PIECE(f"{px}_musket_case", "Ronin Warden's Lacquered Musket Case", "back", ob.lock_back(case)))
    outs["bf11_ronin_warden"] = outfit("bf11_ronin_warden", s, f"{px}_warden_hat", f"{px}_warden_coat", f"{px}_black_gloves",
                                       f"{px}_black_trousers", f"{px}_felt_boots", f"{px}_musket_case",
                                       {"R": "bdt_xb_dung_smoke_pot", "L": "bdt_xb_blacked_wheel"})

    # ---- sworn of the Ninth -----------------------------------------------------------------------------------
    veil_w, _q2 = ob.veil(f"{px}_sw_veil", P("xb_yak", 0.07, fabric="cloth.tent.black"))
    trb2 = turban(f"{px}_sw_turban", p_silk, wrap_paint=P("xb_lac", 0.04, fabric="cloth.silk.slub"), jewel_paint=P("xb_gilt", 0.02, fabric="metal.gold"),
                  f0=0.60, f1=1.10, bulge=0.030, ease=0.018)
    items.append(PIECE(f"{px}_sworn_turban", "Sworn of the Ninth's Crimson-Wrapped Black Turban, Gilt Brooch & Yak Veil", "head",
                       ([trb2] if not isinstance(trb2, list) else trb2) + [veil_w], covers_hair=True, covers_face=True))
    p_lam = P("xb_black", 0.03, [B("bottom", 0.0, 0.03, "solid", "xb_lac")], [PN(0.0, 1.0, "lamellar_scale", "xb_lac", "xb_black", 0.10)],
              fabric="armor.lamellar.urushi")
    tr4, slv4 = ob.tunic(f"{px}_sw", p_silk, hem="knee")
    lam = ob.chest_plate(f"{px}_sw_lam", tr4, p_lam, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    fur = lib.proud_collar_shawl(f"{px}_sw_fur", 0.124, p_yak, [tr4, lam], drop=0.100)
    bl4 = ob.belt(f"{px}_sw_belt", p_lac, [tr4, lam])
    torso_sw = PIECE(f"{px}_sworn_lamellar", "Sworn of the Ninth's Black Lamellar, Black Yak Mantle & the Blacked Wheel", "torso",
                     [tr4, slv4, lam, fur, bl4] + blacked_wheel(f"{px}_sw_mark", [lam], chest_front(core.CHEST - 0.01, 0.03, x=0.0), r=0.046))
    items.append(torso_sw)
    items.append(PIECE(f"{px}_sworn_gauntlets", "Sworn of the Ninth's Lacquered Gauntlets", "gloves",
                       pf.forged_plate_gauntlets(f"{px}_sw_glv", p_lac, p_leather, couter=False, f0=0.46)))
    items.append(PIECE(f"{px}_yak_cloak", "Sworn of the Ninth's Black Yak-Fur Cloak", "back",
                       ob.lock_back(ob.cape_over(f"{px}_sw", torso_sw, P("xb_yak", 0.07, [B("bottom", 0.0, 0.04, "solid", "xb_lac")], fabric="fur.yak")))))
    outs["bf11_sworn"] = outfit("bf11_sworn", s, f"{px}_sworn_turban", f"{px}_sworn_lamellar", f"{px}_sworn_gauntlets",
                                f"{px}_black_trousers", f"{px}_felt_boots", f"{px}_yak_cloak",
                                {"R": "ord_violet_dao", "L": "ord_violet_recurve_bow"}, beard=False)
    return items, outs


# =================================================================================================================
# BF-06 the Glass-Eaters (yuni): sooted canvas, oilskin, fireclay, sulfur stains; smoked retort glass on the ranks above
# the raider; the mark the retort daubed black with a white crack stroke (bf_retort_raider is W8's, bodied yuni there)
# =================================================================================================================
TIERS.update({
    "bf06_apprentice": (0.006, "BF-06 Glass-Eater Apprentice (Sooted Apron, Fireclay Jars, the Daubed Retort)"),
    "bf06_lieutenant": (0.003, "BF-06 Glass-Eater Lieutenant (Smoked-Glass Goggles, Retort-Glass Trencadis)"),
})


def daubed_retort(name: str, hosts: Sequence[Any], target: np.ndarray, scale: float = 1.0) -> List[Any]:
    """The Glass-Eaters' mark: a retort's round belly daubed black, its bent neck, and a white crack stroke across it."""
    p_black = P("ge_soot", 0.03, fabric="cloth.canvas.oiled")
    p_white = P("ge_crack_white", 0.02, fabric="cloth.canvas.oiled")
    p, n = ob.on_surface(hosts, target)
    side = np.cross(n, np.array([0.0, 0.0, 1.0]))
    side /= max(float(np.linalg.norm(side)), 1e-6)
    up = np.cross(side, n)
    r = 0.030 * scale
    out = ob.disc(f"{name}_belly", hosts, target, r, p_black, thick=0.006)
    c = p + n * 0.007
    out.append(lib.capped_tube(f"{name}_neck", [c + up * r * 0.8, c + up * r * 1.45 + side * r * 0.35, c + up * r * 1.6 + side * r * 1.3],
                               0.0075 * scale, 0.0045 * scale, p_black, n=8, rigid_joint="Spine2"))
    crack = [c + n * 0.003 + side * r * dx + up * r * dz for dx, dz in ((-0.85, 0.45), (-0.30, 0.10), (-0.05, 0.38), (0.35, -0.12), (0.80, -0.40))]
    out.append(lib.capped_tube(f"{name}_crack", crack, 0.0032 * scale, 0.0026 * scale, p_white, n=6, rigid_joint="Spine2"))
    for o in out:
        o.no_conform = True
    return out


def build_bf06(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf06"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_canvas = P("ge_canvas", 0.06, [B("bottom", 0.0, 0.08, "solid", "ge_soot"), B("top", 0.10, 0.12, "solid", "ge_sulfur")], fabric="cloth.canvas.oiled")
    p_canvas_plain = P("ge_canvas", 0.06, [B("bottom", 0.0, 0.05, "solid", "ge_soot")], fabric="cloth.canvas.oiled")
    p_oil = P("ge_oilskin", 0.05, [B("bottom", 0.0, 0.04, "solid", "ge_soot")], fabric="cloth.oilskin.tarred_seams")
    p_leather = P("ge_soot", 0.04, fabric="leather.polished")
    p_clay = P("ge_fireclay", 0.05, [B("top", 0.0, 0.02, "solid", "ge_soot")], fabric="leather.cuir_bouilli")
    p_sulfur = P("ge_sulfur", 0.05, fabric="cloth.wool.fulled")
    p_glass = P("ge_soot", 0.02, [B("top", 0.0, 0.006, "solid", "ge_fireclay"), B("bottom", 0.0, 0.006, "solid", "ge_fireclay")],
                fabric="glass.moonglass.leaded")

    items.append(PIECE(f"{px}_retort_gloves", "Glass-Eater's Sooted Retort Gauntlet-Gloves", "gloves",
                       full_gloves(f"{px}_glv", p_clay, p_leather, f0=0.56, ease=0.013)))
    legs, feet = legs_boots(px, p_canvas_plain, p_leather, p_leather, p_sulfur, top=0.40)
    items.append(PIECE(f"{px}_sooted_trousers", "Glass-Eater's Sooted Canvas Trousers", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_kiln_boots", "Glass-Eater's Kiln-Scorched Boots", "feet", feet))

    # ---- apprentice -------------------------------------------------------------------------------------------
    rag, _q = ob.veil(f"{px}_ap_rag", P("ge_sulfur", 0.06, [B("bottom", 0.0, 0.03, "solid", "ge_soot")], fabric="cloth.weave.plain"))
    items.append(PIECE(f"{px}_rag_cap", "Glass-Eater Apprentice's Sooted Cap & Sulfur Rag Mask", "head",
                       [ob.cap(f"{px}_ap_cap", P("ge_soot", 0.05, fabric="cloth.felt"), f_brow=0.70), rag], covers_hair=True, covers_face=True))
    tr, slv = ob.tunic(f"{px}_ap", p_canvas, hem="thigh", sleeves=0.70)
    apron = ob.torso_tube(f"{px}_ap_apron", core.CHEST - 0.02, core.KNEE + 0.08, 0.036, p_clay, n=40, rows=16,
                          hang_from=core.WAIST - 0.02, flare=0.05, arc=(0.62 * math.pi, 1.38 * math.pi))
    bl = ob.belt(f"{px}_ap_belt", p_leather, [tr, apron])
    torso_ap = PIECE(f"{px}_apprentice_apron", "Glass-Eater Apprentice's Fireclay Apron & the Daubed Retort", "torso",
                     [tr, slv, apron, bl] + daubed_retort(f"{px}_ap_mark", [tr], ob.shoulder_front("L"), scale=0.9))
    items.append(torso_ap)
    pk, oc = ob.pack(f"{px}_ap_pack", torso_ap, p_leather, p_oil)
    jars = [ob.on_pack(f"{px}_ap_jar_{k}", oc, dx, dz, (0.060, 0.055, 0.090), p_clay) for k, (dx, dz) in enumerate(((-0.055, -0.03), (0.055, -0.03)))]
    items.append(PIECE(f"{px}_jar_frame", "Glass-Eater Apprentice's Fireclay Naphtha Jars", "back", ob.lock_back(pk + jars)))
    outs["bf06_apprentice"] = outfit("bf06_apprentice", s, f"{px}_rag_cap", f"{px}_apprentice_apron", f"{px}_retort_gloves",
                                     f"{px}_sooted_trousers", f"{px}_kiln_boots", f"{px}_jar_frame", {"R": "bdt_naphtha_fire_pot"}, beard=False)

    # ---- lieutenant -------------------------------------------------------------------------------------------
    f_eyes = ob.head_landmarks_exact()[6]
    # smoked retort-glass goggles: an outside-in band of leaded smoked glass across the eyes, rimmed in fireclay
    goggles, _g = ob.faceplate(f"{px}_lt_goggles", p_glass, f_top=f_eyes + 0.045, f_bot=f_eyes - 0.035, az_max=0.30 * math.pi, offset_m=0.0150)
    hood_lt = ob.hood_up(f"{px}_lt_hood", p_oil, open_front=0.88, low=-0.18)
    items.append(PIECE(f"{px}_smoked_goggles", "Glass-Eater Lieutenant's Oilskin Hood & Smoked Retort-Glass Goggles", "head",
                       [hood_lt, goggles], covers_hair=True))
    p_trenc = P("ge_soot", 0.03, [B("bottom", 0.0, 0.03, "solid", "ge_fireclay")], [PN(0.0, 1.0, "dots", "ge_cullet", "ge_soot", 0.06)],
                fabric="armor.lamellar.rawhide")
    tr2, slv2 = ob.tunic(f"{px}_lt", p_oil, hem="knee")
    plate = ob.chest_plate(f"{px}_lt_trenc", tr2, p_trenc, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.25 * math.pi, 1.75 * math.pi), clearance=0.0105)
    band = lib.proud_sash_baldric(f"{px}_lt_cullet", P("ge_sulfur", 0.04, [], [PN(0.0, 1.0, "dots", "ge_cullet", "ge_sulfur", 0.05)], fabric="cloth.wool.fulled"),
                                  [tr2, plate], width=0.050)
    bl2 = ob.belt(f"{px}_lt_belt", p_leather, [tr2, plate, band])
    torso_lt = PIECE(f"{px}_trencadis_coat", "Glass-Eater Lieutenant's Oilskin Coat, Retort-Glass Trencadis & Cullet Bandolier", "torso",
                     [tr2, slv2, plate, band, bl2] + daubed_retort(f"{px}_lt_mark", [plate], chest_front(core.CHEST - 0.01, 0.03, x=0.0), scale=1.25))
    items.append(torso_lt)
    pk2, oc2 = ob.pack(f"{px}_lt_pack", torso_lt, p_leather, p_oil)
    still = lib.capped_tube(f"{px}_lt_still", [oc2 + np.array([0.0, 0.020, -0.10]), oc2 + np.array([0.0, 0.040, 0.06]), oc2 + np.array([0.08, 0.048, 0.16])],
                            0.040, 0.010, p_clay, n=12, rigid_joint="Spine2")
    items.append(PIECE(f"{px}_field_still", "Glass-Eater Lieutenant's Field Retort & Oilskin Roll", "back",
                       ob.lock_back(pk2 + [still, ob.bedroll(f"{px}_lt_roll", oc2, p_oil, dz=0.15)])))
    outs["bf06_lieutenant"] = outfit("bf06_lieutenant", s, f"{px}_smoked_goggles", f"{px}_trencadis_coat", f"{px}_retort_gloves",
                                     f"{px}_sooted_trousers", f"{px}_kiln_boots", f"{px}_field_still",
                                     {"R": "bdt_naphtha_fire_pot", "L": "bdt_ge_cracked_lens"})
    return items, outs


# =================================================================================================================
# BF-08 the Fellbands (fellgangs): Wildcat's Pack, the Hornbairns, the Crag Drove: one set for the three bands, told
# apart by the token worn on the chest (Wildcat's notched red Feather, the Hornbairns' ivory ring, the Crag Drove's
# horn tip); hide, fur, daub, bone, soot
# =================================================================================================================
FELL_BANDS = (("bf08_wildcat", "Wildcat's Pack", "feather"), ("bf08b_hornbairn", "the Hornbairns", "ring"),
              ("bf08c_crag_drove", "the Crag Drove", "horn"))
for _pre, _nm, _tok in FELL_BANDS:
    TIERS.update({
        f"{_pre}_hand": (0.004, f"BF-08 {_nm}: a Hand (Daubed Hide, Fur Collar, the {_tok.title()} Token)"),
        f"{_pre}_deeds_holder": (0.002, f"BF-08 {_nm}: the Deeds-Holder (Boast-Tally Case, the {_tok.title()} Token)"),
        f"{_pre}_lieutenant": (0.001, f"BF-08 {_nm}: the Bigun's Lieutenant (Whitened Hide Plates, Fur Mantle)"),
    })


def fell_token(name: str, kind: str, hosts: Sequence[Any], target: np.ndarray) -> List[Any]:
    p, n = ob.on_surface(hosts, target)
    side = np.cross(n, np.array([0.0, 0.0, 1.0]))
    side /= max(float(np.linalg.norm(side)), 1e-6)
    up = np.cross(side, n)
    c = p + n * 0.006
    if kind == "feather":
        p_red = P("bdt_raddle_red" if "bdt_raddle_red" in ob.OUT_HEX else "rv_raddle", 0.03, [B("top", 0.0, 0.012, "solid", "fg_soot")], fabric="leather.buckskin")
        out = [lib.capped_tube(f"{name}_quill", [c - up * 0.040, c + up * 0.045], 0.0022, 0.0016, P("fg_bone", 0.02, fabric="leather.buckskin"), n=6, rigid_joint="Spine2")]
        vane = ob.seated_blob(f"{name}_vane", p + up * 0.010, n, (0.022, 0.010, 0.070), p_red, "Spine2")
        out.append(vane)
        # the notch: a soot nick across the vane
        out.append(lib.capped_tube(f"{name}_notch", [c + n * 0.004 + up * 0.012 - side * 0.011, c + n * 0.004 + up * 0.004 + side * 0.002], 0.0020, 0.0020,
                                   P("fg_soot", 0.02, fabric="leather.buckskin"), n=6, rigid_joint="Spine2"))
    elif kind == "ring":
        ring = [c + (side * math.cos(a) + up * math.sin(a)) * 0.020 for a in np.linspace(0.0, 2.0 * math.pi, 17)]
        out = [lib.capped_tube(f"{name}_ring", ring, 0.0045, 0.0045, P("fg_bone", 0.02, fabric="leather.cuir_bouilli"), n=8, rigid_joint="Spine2"),
               lib.capped_tube(f"{name}_cord", [c + up * 0.020, c + up * 0.055 - side * 0.02], 0.0018, 0.0018, P("fg_hide", 0.03, fabric="straw.plaited"),
                               n=6, rigid_joint="Spine2")]
    else:
        out = [horn(f"{name}_tip", [c - up * 0.020 + side * 0.006, c + side * 0.004, c + up * 0.030 - side * 0.008], 0.010, 0.0025,
                    P("fg_bone", 0.03, [B("top", 0.0, 0.03, "solid", "fg_soot")], fabric="armor.lamellar.horn"), n=8, rows=6, rigid_joint="Spine2")]
    for o in out:
        o.no_conform = True
    return out


def build_bf08(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf08"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_hide = P("fg_hide", 0.05, [B("bottom", 0.0, 0.06, "ob_daub", "fg_daub", "fg_hide", 0.12), B("top", 0.10, 0.13, "solid", "fg_soot")], fabric="leather.buckskin")
    p_hide_plain = P("fg_hide", 0.05, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="leather.buckskin")
    p_fur = P("fg_fur", 0.07, fabric="fur.wolf")
    p_wool = P("fg_wool", 0.06, [B("bottom", 0.0, 0.04, "solid", "fg_soot")], fabric="cloth.wool.fulled")
    p_leather = P("fg_soot", 0.04, fabric="leather.polished")
    p_white = P("fg_white_plate", 0.04, [B("bottom", 0.0, 0.03, "ob_daub", "fg_daub", "fg_white_plate", 0.10)], fabric="armor.lamellar.rawhide")
    p_bone = P("fg_bone", 0.03, fabric="armor.lamellar.horn")

    items.append(PIECE(f"{px}_hide_mitts", "Fellband Fur-Cuffed Hide Mitts", "gloves", full_gloves(f"{px}_glv", p_fur, p_hide_plain, f0=0.60, ease=0.014)))
    legs, feet = legs_boots(px, p_wool, p_hide_plain, p_hide_plain, p_fur, top=0.40)
    items.append(PIECE(f"{px}_wool_trews", "Fellband Sooted Wool Trews", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_fur_brogues", "Fellband Fur-Topped Hide Brogues", "feet", feet))
    items.append(PIECE(f"{px}_fur_cap", "Fellband Fur Cap", "head", [ob.cap(f"{px}_cap", p_fur, f_brow=0.70, ease=0.022)], covers_hair=True))
    items.append(PIECE(f"{px}_daub_hood", "Fellband Deeds-Holder's Daubed Hide Hood", "head",
                       [ob.hood_up(f"{px}_hood", p_hide, open_front=0.90, low=-0.20)], covers_hair=True))
    items.append(PIECE(f"{px}_bone_helm", "Fellband Lieutenant's Bone-Combed Hide Helm", "head",
                       [ob.helm(f"{px}_helm", P("fg_white_plate", 0.03, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="armor.lamellar.rawhide"), comb=0.004),
                        ob.head_band(f"{px}_helm_band", p_fur, f0=0.68, f1=0.74, ease=0.032)], covers_hair=True))

    fell_lt_tokens = {
        "bf08_wildcat": "bdt_fg_wildcat_feather",
        "bf08b_hornbairn": "bdt_fg_hornbairn_ivory_ring",
        "bf08c_crag_drove": "bdt_fg_crag_drove_horn_tip",
    }
    for pre, nm, tok in FELL_BANDS:
        sfx = pre.split("_", 1)[1]
        # ---- the hand ----
        tr, slv = ob.tunic(f"{px}_{sfx}_hd", p_hide, hem="thigh")
        col = lib.proud_collar_shawl(f"{px}_{sfx}_hd_fur", 0.100, p_fur, [tr], drop=0.070)
        bl = ob.belt(f"{px}_{sfx}_hd_belt", p_leather, [tr])
        torso = PIECE(f"{px}_{sfx}_hand_jerkin", f"Fellband Hand's Daubed Hide Jerkin & Fur Collar ({nm}'s {tok.title()})", "torso",
                      [tr, slv, col, bl] + fell_token(f"{px}_{sfx}_hd_tok", tok, [tr], ob.shoulder_front("L", dz=-0.02)))
        items.append(torso)
        if sfx == "wildcat":
            pk, oc = ob.pack(f"{px}_hd_pack", torso, p_leather, p_hide_plain)
            items.append(PIECE(f"{px}_raid_roll", "Fellband Hand's Fur Roll & Hide Satchel", "back",
                               ob.lock_back(pk + [ob.bedroll(f"{px}_hd_roll", oc, p_fur)])))
            pk2, oc2 = ob.pack(f"{px}_dh_pack", torso, p_leather, p_hide_plain, w=0.18, h=0.20)
            tally = lib.capped_tube(f"{px}_dh_case", [oc2 + np.array([-0.03, 0.030, -0.12]), oc2 + np.array([0.03, 0.030, 0.18])], 0.032, 0.030,
                                    P("fg_bone", 0.04, [B("top", 0.0, 0.03, "solid", "fg_soot")], fabric="leather.cuir_bouilli"), n=12, rigid_joint="Spine2")
            items.append(PIECE(f"{px}_deeds_case", "Fellband Deeds-Holder's Bone-Capped Boast-Tally Case", "back",
                               ob.lock_back(pk2 + [tally, ob.bedroll(f"{px}_dh_roll", oc2, p_fur, dz=0.10, r=0.045)])))
            items.append(PIECE(f"{px}_lt_mantle", "Fellband Lieutenant's Wolf-Fur Mantle", "back",
                               ob.lock_back(ob.cape_over(f"{px}_lt", torso, P("fg_fur", 0.07, [B("bottom", 0.0, 0.04, "solid", "fg_soot")], fabric="fur.wolf")))))
        outs[f"{pre}_hand"] = outfit(f"{pre}_hand", s, f"{px}_fur_cap", f"{px}_{sfx}_hand_jerkin", f"{px}_hide_mitts", f"{px}_wool_trews",
                                     f"{px}_fur_brogues", f"{px}_raid_roll", {"R": "msh_fell_lochaber_axe", "L": "msh_fell_slate_targe"})
        # ---- the deeds-holder ----
        tr2, slv2 = ob.tunic(f"{px}_{sfx}_dh", p_wool, hem="knee")
        sash = lib.proud_sash_baldric(f"{px}_{sfx}_dh_sash", p_hide, [tr2], width=0.052)
        bl2 = ob.belt(f"{px}_{sfx}_dh_belt", p_leather, [tr2, sash])
        items.append(PIECE(f"{px}_{sfx}_deeds_coat", f"Fellband Deeds-Holder's Sooted Wool Coat & Daubed Sash ({nm}'s {tok.title()})", "torso",
                           [tr2, slv2, sash, bl2] + fell_token(f"{px}_{sfx}_dh_tok", tok, [tr2, sash], ob.shoulder_front("R", dz=-0.02))))
        outs[f"{pre}_deeds_holder"] = outfit(f"{pre}_deeds_holder", s, f"{px}_daub_hood", f"{px}_{sfx}_deeds_coat", f"{px}_hide_mitts",
                                             f"{px}_wool_trews", f"{px}_fur_brogues", f"{px}_deeds_case", {"R": "msh_fell_blakhed_cliff_crossbow"})
        # ---- the bigun's lieutenant ----
        tr3, slv3 = ob.tunic(f"{px}_{sfx}_lt", p_hide, hem="thigh")
        plate = ob.chest_plate(f"{px}_{sfx}_lt_plate", tr3, p_white, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.25 * math.pi, 1.75 * math.pi),
                               clearance=0.0105)
        fur = lib.proud_collar_shawl(f"{px}_{sfx}_lt_fur", 0.122, p_fur, [tr3, plate], drop=0.098)
        bl3 = ob.belt(f"{px}_{sfx}_lt_belt", p_leather, [tr3, plate])
        items.append(PIECE(f"{px}_{sfx}_lt_plates", f"Fellband Lieutenant's Whitened Hide Plates & Fur Mantle ({nm}'s {tok.title()})", "torso",
                           [tr3, slv3, plate, fur, bl3] + fell_token(f"{px}_{sfx}_lt_tok", tok, [plate], chest_front(core.CHEST - 0.01, 0.03, x=0.0))))
        outs[f"{pre}_lieutenant"] = outfit(f"{pre}_lieutenant", s, f"{px}_bone_helm", f"{px}_{sfx}_lt_plates", f"{px}_hide_mitts",
                                           f"{px}_wool_trews", f"{px}_fur_brogues", f"{px}_lt_mantle",
                                           {"R": "msh_fell_icecutter_war_pick", "L": fell_lt_tokens[pre]})
    return items, outs


from garments.types.footwear import sandal  # noqa: E402


def chest_mark_axes(hosts: Sequence[Any], target: np.ndarray) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """The seat of a chest mark: the surface point lifted, the outward normal, and the side and up vectors in its plane."""
    p, n = ob.on_surface(hosts, target)
    side = np.cross(n, np.array([0.0, 0.0, 1.0]))
    side /= max(float(np.linalg.norm(side)), 1e-6)
    return p + n * 0.006, n, side, np.cross(side, n)


def _no_conform(parts: List[Any]) -> List[Any]:
    for o in parts:
        o.no_conform = True
    return parts


# =================================================================================================================
# BF-14 the Ifrilen (tabisti): crimson abyss-lac frills, tin mirrors, Tabisti indigo and undyed wool; the mark a red
# lacquered scale
# =================================================================================================================
TIERS.update({
    "bf14_rider": (0.012, "BF-14 Ifrilen Rider (Crimson Abyss-Lac Frills, Indigo Veil, the Red Scale)"),
    "bf14_breaker": (0.006, "BF-14 Ifrilen Breaker (Rawhide Breeches, Lead Ropes, Tin Mirrors)"),
    "bf14_lieutenant": (0.003, "BF-14 Ifrilen Lieutenant (Crimson Lacquer Lamellar, Tin-Mirror Mantle)"),
})


def red_scale(name: str, hosts: Sequence[Any], target: np.ndarray, scale: float = 1.0) -> List[Any]:
    """The Ifrilen mark: one big lizard scale lacquered red, hung point-down on a cord."""
    c, n, side, up = chest_mark_axes(hosts, target)
    sc = ob.seated_blob(f"{name}_scale", c - up * 0.008 * scale - n * 0.006, n, (0.040 * scale, 0.010, 0.052 * scale),
                        P("if_crimson", 0.02, [B("bottom", 0.0, 0.010, "solid", "if_crimson_dk")], fabric="armor.scale.squamata"), "Spine2")
    cord = lib.capped_tube(f"{name}_cord", [c + up * 0.018 * scale - side * 0.012, c + up * 0.040 * scale, c + up * 0.018 * scale + side * 0.012],
                           0.0018, 0.0018, P("if_black", 0.03, fabric="straw.plaited"), n=6, rigid_joint="Spine2")
    return _no_conform([sc, cord])


def build_bf14(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf14"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_frill = P("if_crimson", 0.04, [B("bottom", 0.0, 0.03, "solid", "if_crimson_dk"), B("bottom", 0.10, 0.125, "solid", "if_crimson_dk"),
                                      B("bottom", 0.20, 0.225, "solid", "if_crimson_dk"), B("top", 0.08, 0.11, "ob_tocapu", "if_tin", "if_indigo", 0.10)],
                fabric="leather.polished")
    p_wool = P("if_wool", 0.06, [B("bottom", 0.0, 0.04, "solid", "if_indigo")], fabric="cloth.wool.fulled")
    p_indigo = P("if_indigo", 0.05, [B("bottom", 0.0, 0.02, "solid", "if_tin")], fabric="cloth.weave.plain")
    p_hide = P("if_hide", 0.05, [B("bottom", 0.0, 0.03, "solid", "if_crimson")], fabric="leather.buckskin")
    p_black = P("if_black", 0.04, fabric="leather.polished")
    p_mirror = P("if_indigo", 0.04, [], [PN(0.0, 1.0, "ob_tinmirror", "if_tin", "if_indigo", 0.14)], fabric="cloth.wool.fulled")

    items.append(PIECE(f"{px}_lac_gloves", "Ifrilen Crimson-Lacquered Riding Gloves", "gloves",
                       full_gloves(f"{px}_glv", P("if_crimson", 0.03, fabric="leather.polished"), p_black, f0=0.58, ease=0.013)))
    legs, feet = legs_boots(px, p_wool, p_black, p_hide, P("if_crimson", 0.03, fabric="leather.polished"), top=0.46)
    items.append(PIECE(f"{px}_wool_breeches", "Ifrilen Undyed Wool Riding Breeches", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_riding_boots", "Ifrilen Crimson-Cuffed Riding Boots", "feet", feet))

    veil, _q = ob.veil(f"{px}_veil", p_indigo)
    trb = turban(f"{px}_turban", p_indigo, f0=0.58, f1=1.08, bulge=0.026, ease=0.018)
    items.append(PIECE(f"{px}_indigo_veil", "Ifrilen Indigo Headwrap & Veil", "head", ([trb] if not isinstance(trb, list) else trb) + [veil],
                       covers_hair=True, covers_face=True))

    # ---- rider ----
    tr, slv = ob.tunic(f"{px}_rd", p_frill, hem="thigh")
    bl = ob.belt(f"{px}_rd_belt", p_black, [tr])
    torso_rd = PIECE(f"{px}_frill_jacket", "Ifrilen Rider's Crimson Abyss-Lac Frilled Jacket & the Red Scale", "torso",
                     [tr, slv, bl] + red_scale(f"{px}_rd_mark", [tr], chest_front(core.CHEST + 0.01, 0.03, x=0.0)))
    items.append(torso_rd)
    pk, oc = ob.pack(f"{px}_rd_pack", torso_rd, p_black, p_wool)
    items.append(PIECE(f"{px}_saddle_roll", "Ifrilen Rider's Saddle Roll & Lead Rope", "back",
                       ob.lock_back(pk + [ob.bedroll(f"{px}_rd_roll", oc, p_mirror), ob.coil(f"{px}_rd_rope", oc, P("if_hide", 0.04, fabric="straw.plaited"))])))
    outs["bf14_rider"] = outfit("bf14_rider", s, f"{px}_indigo_veil", f"{px}_frill_jacket", f"{px}_lac_gloves", f"{px}_wool_breeches",
                                f"{px}_riding_boots", f"{px}_saddle_roll",
                                {"R": "bdt_ifr_lizard_lance", "L": "tbm_gilded_forearm_buckler"}, beard=False)

    # ---- breaker ----
    items.append(PIECE(f"{px}_mirror_cap", "Ifrilen Breaker's Tin-Mirror Felt Cap", "head",
                       [ob.cap(f"{px}_bk_cap", p_mirror, f_brow=0.68), ob.head_band(f"{px}_bk_band", P("if_crimson", 0.03, fabric="leather.polished"), f0=0.66, f1=0.70, ease=0.020)],
                       covers_hair=True))
    tr2, slv2 = ob.tunic(f"{px}_bk", p_hide, hem="waist", sleeves="elbow")
    bald = lib.proud_sash_baldric(f"{px}_bk_rope", P("if_hide", 0.04, fabric="straw.plaited"), [tr2], width=0.036)
    bl2 = ob.belt(f"{px}_bk_belt", p_black, [tr2, bald])
    torso_bk = PIECE(f"{px}_breaker_jerkin", "Ifrilen Breaker's Rawhide Jerkin, Lead-Rope Baldric & the Red Scale", "torso",
                     [tr2, slv2, bald, bl2] + red_scale(f"{px}_bk_mark", [tr2], ob.shoulder_front("L"), scale=0.8))
    items.append(torso_bk)
    pk2, oc2 = ob.pack(f"{px}_bk_pack", torso_bk, p_black, p_wool)
    items.append(PIECE(f"{px}_rope_pack", "Ifrilen Breaker's Coiled Lunge Lines", "back",
                       ob.lock_back(pk2 + [ob.coil(f"{px}_bk_rope_a", oc2, P("if_hide", 0.04, fabric="straw.plaited"), r_ring=0.082, turns=3)])))
    outs["bf14_breaker"] = outfit("bf14_breaker", s, f"{px}_mirror_cap", f"{px}_breaker_jerkin", f"{px}_lac_gloves", f"{px}_wool_breeches",
                                  f"{px}_riding_boots", f"{px}_rope_pack",
                                  {"R": "bdt_ifr_riding_goad", "L": "bdt_ifr_red_lacquer_scale"})

    # ---- lieutenant ----
    p_lam = P("if_crimson", 0.03, [B("bottom", 0.0, 0.03, "solid", "if_crimson_dk")], [PN(0.0, 1.0, "lamellar_scale", "if_crimson_dk", "if_crimson", 0.10)],
              fabric="armor.lamellar.urushi")
    tr3, slv3 = ob.tunic(f"{px}_lt", p_wool, hem="knee")
    lam = ob.chest_plate(f"{px}_lt_lam", tr3, p_lam, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    mant = lib.proud_collar_shawl(f"{px}_lt_mantle", 0.122, p_mirror, [tr3, lam], drop=0.098)
    bl3 = ob.belt(f"{px}_lt_belt", p_black, [tr3, lam])
    torso_lt = PIECE(f"{px}_lac_lamellar", "Ifrilen Lieutenant's Crimson Lacquer Lamellar & Tin-Mirror Mantle", "torso",
                     [tr3, slv3, lam, mant, bl3] + red_scale(f"{px}_lt_mark", [lam], chest_front(core.CHEST - 0.02, 0.03, x=0.0), scale=1.3))
    items.append(torso_lt)
    items.append(PIECE(f"{px}_indigo_cloak", "Ifrilen Lieutenant's Indigo Riding Cloak", "back",
                       ob.lock_back(ob.cape_over(f"{px}_lt", torso_lt, P("if_indigo", 0.05, [B("bottom", 0.0, 0.06, "ob_tinmirror", "if_tin", "if_indigo", 0.10)],
                                                                             fabric="cloth.wool.fulled")))))
    outs["bf14_lieutenant"] = outfit("bf14_lieutenant", s, f"{px}_indigo_veil", f"{px}_lac_lamellar", f"{px}_lac_gloves", f"{px}_wool_breeches",
                                     f"{px}_riding_boots", f"{px}_indigo_cloak",
                                     {"R": "bdt_ifr_lizard_lance", "L": "bdt_ifr_red_lacquer_scale"}, beard=False)
    return items, outs


# =================================================================================================================
# BF-16 the Fourth Dynasty (eternian): struck court silk gone dull, green-glazed verdigris on the regalia, pale lime,
# seal-wax red, ink
# =================================================================================================================
TIERS.update({
    "bf16_struck_preceptor": (0.012, "BF-16 Fourth Dynasty Struck Preceptor (Dulled Court Robe, Verdigris Plaque)"),
    "bf16_failed_candidate": (0.006, "BF-16 Fourth Dynasty Failed Examination Candidate (Ink-Stained Hemp, Cap)"),
    "bf16_court_officer": (0.003, "BF-16 Fourth Dynasty Court Officer (Verdigris Fish-Scale, Seal Cords)"),
})


def verdigris_plaque(name: str, hosts: Sequence[Any], target: np.ndarray, r: float = 0.032) -> List[Any]:
    """The Fourth Dynasty's mark: a struck court plaque, green-glazed verdigris over bronze, a seal-wax cord through it."""
    out = ob.disc(name, hosts, target, r, P("fd_verdigris", 0.03, [], [PN(0.0, 1.0, "ob_et_maze", "fd_bronze", "fd_verdigris", 0.30)],
                                               fabric="metal.bronze.verdigris"),
                  thick=0.007, boss_paint=P("fd_wax", 0.02, fabric="leather.cuir_bouilli"), boss_r=0.009)
    c, n, side, up = chest_mark_axes(hosts, target)
    out.append(lib.capped_tube(f"{name}_cord", [c + n * 0.004 + up * r * 0.9 - side * r * 0.7, c + n * 0.006 + up * r * 1.4, c + n * 0.004 + up * r * 0.9 + side * r * 0.7],
                               0.0022, 0.0022, P("fd_wax", 0.03, fabric="straw.plaited"), n=6, rigid_joint="Spine2"))
    return _no_conform(out)


def build_bf16(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf16"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_court = P("fd_court", 0.04, [B("bottom", 0.0, 0.06, "ob_fishscale", "fd_verdigris", "fd_court_dk", 0.12), B("top", 0.10, 0.13, "solid", "fd_lime")],
                fabric="cloth.silk.slub")
    p_court_plain = P("fd_court_dk", 0.05, [B("bottom", 0.0, 0.03, "solid", "fd_verdigris")], fabric="cloth.silk.slub")
    p_hemp = P("fd_hemp", 0.06, [B("bottom", 0.0, 0.05, "solid", "fd_ink"), B("top", 0.10, 0.12, "solid", "fd_ink")], fabric="cloth.weave.plain")
    p_ink = P("fd_ink", 0.04, fabric="leather.polished")
    p_lime = P("fd_lime", 0.05, fabric="cloth.weave.plain")

    items.append(PIECE(f"{px}_court_gloves", "Fourth Dynasty Ink-Stained Court Gloves", "gloves",
                       full_gloves(f"{px}_glv", P("fd_court_dk", 0.04, fabric="cloth.silk.slub"), P("fd_lime", 0.04, [B("bottom", 0.0, 0.04, "solid", "fd_ink")],
                                                                                                   fabric="leather.buckskin"), f0=0.60, ease=0.012)))
    legs, feet = legs_boots(px, p_court_plain, p_ink, p_ink, p_lime, top=0.38)
    items.append(PIECE(f"{px}_court_trousers", "Fourth Dynasty Dulled Court Trousers", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_court_boots", "Fourth Dynasty Black Court Boots", "feet", feet))

    p_cap = P("fd_ink", 0.04, [B("bottom", 0.0, 0.02, "solid", "fd_verdigris")], fabric="cloth.felt.boiled")
    items.append(PIECE(f"{px}_struck_cap", "Fourth Dynasty Struck Court Cap (the Wings Snapped Off)", "head",
                       [ob.cap(f"{px}_cap", p_cap, f_brow=0.68, ease=0.018), ob.head_band(f"{px}_cap_band", P("fd_verdigris", 0.03, fabric="metal.bronze.verdigris"),
                                                                                         f0=0.67, f1=0.71, ease=0.022)], covers_hair=True))
    items.append(PIECE(f"{px}_exam_cap", "Failed Candidate's Hemp Examination Cap", "head",
                       [ob.cap(f"{px}_ex_cap", P("fd_hemp", 0.05, [B("bottom", 0.0, 0.02, "solid", "fd_ink")], fabric="cloth.felt"), f_brow=0.70)], covers_hair=True))

    # ---- struck preceptor ----
    tr, slv = ob.tunic(f"{px}_pr", p_court, hem="knee", flare=0.14)
    sash = lib.proud_sash_baldric(f"{px}_pr_sash", P("fd_lime", 0.04, [B("bottom", 0.0, 0.02, "solid", "fd_wax")], fabric="cloth.silk.slub"), [tr], width=0.050)
    bl = ob.belt(f"{px}_pr_belt", p_ink, [tr, sash])
    torso_pr = PIECE(f"{px}_struck_robe", "Struck Preceptor's Dulled Court Robe & the Verdigris Plaque", "torso",
                     [tr, slv, sash, bl] + verdigris_plaque(f"{px}_pr_mark", [tr], ob.shoulder_front("R")))
    items.append(torso_pr)
    pk, oc = ob.pack(f"{px}_pr_pack", torso_pr, p_ink, p_court_plain)
    case = lib.capped_tube(f"{px}_pr_case", [oc + np.array([-0.04, 0.030, -0.12]), oc + np.array([0.02, 0.030, 0.20])], 0.030, 0.028,
                           P("fd_verdigris", 0.03, fabric="metal.bronze.verdigris"), n=12, rigid_joint="Spine2")
    items.append(PIECE(f"{px}_memorial_case", "Struck Preceptor's Verdigris Memorial Case", "back", ob.lock_back(pk + [case])))
    outs["bf16_struck_preceptor"] = outfit("bf16_struck_preceptor", s, f"{px}_struck_cap", f"{px}_struck_robe", f"{px}_court_gloves",
                                           f"{px}_court_trousers", f"{px}_court_boots", f"{px}_memorial_case",
                                           {"R": "etn_farport_seal_pike", "L": "bdt_fdy_forged_pass"})

    # ---- failed candidate ----
    tr2, slv2 = ob.tunic(f"{px}_fc", p_hemp, hem="knee")
    bl2 = ob.belt(f"{px}_fc_belt", P("fd_hemp", 0.04, fabric="straw.plaited"), [tr2])
    torso_fc = PIECE(f"{px}_candidate_robe", "Failed Candidate's Ink-Stained Hemp Robe & a Cracked Plaque", "torso",
                     [tr2, slv2, bl2] + verdigris_plaque(f"{px}_fc_mark", [tr2], ob.shoulder_front("R"), r=0.026))
    items.append(torso_fc)
    pk2, oc2 = ob.pack(f"{px}_fc_pack", torso_fc, p_ink, p_hemp)
    box = ob.on_pack(f"{px}_fc_box", oc2, 0.0, 0.0, (0.13, 0.050, 0.15), P("fd_ink", 0.03, [B("top", 0.0, 0.02, "solid", "fd_wax")], fabric="armor.lamellar.urushi"))
    items.append(PIECE(f"{px}_book_box", "Failed Candidate's Lacquered Book Box", "back", ob.lock_back(pk2 + [box])))
    outs["bf16_failed_candidate"] = outfit("bf16_failed_candidate", s, f"{px}_exam_cap", f"{px}_candidate_robe", f"{px}_court_gloves",
                                           f"{px}_court_trousers", f"{px}_court_boots", f"{px}_book_box",
                                           {"R": "bdt_warrant_signet", "L": "bdt_fdy_forged_pass"})

    # ---- court officer ----
    p_scale = P("fd_verdigris", 0.03, [B("bottom", 0.0, 0.03, "solid", "fd_bronze")], [PN(0.0, 1.0, "ob_fishscale", "fd_bronze", "fd_verdigris", 0.10)],
                fabric="armor.scale.squamata")
    items.append(PIECE(f"{px}_officer_helm", "Fourth Dynasty Court Officer's Verdigris Helm", "head",
                       [ob.helm(f"{px}_helm", P("fd_verdigris", 0.03, [B("bottom", 0.0, 0.03, "solid", "fd_bronze")], fabric="metal.bronze.verdigris"), comb=0.004),
                        ob.head_band(f"{px}_helm_band", P("fd_wax", 0.04, fabric="cloth.silk.slub"), f0=0.70, f1=0.74, ease=0.030)], covers_hair=True))
    tr3, slv3 = ob.tunic(f"{px}_co", p_court, hem="knee")
    sc = ob.chest_plate(f"{px}_co_scale", tr3, p_scale, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    bl3 = ob.belt(f"{px}_co_belt", p_ink, [tr3, sc])
    cords = lib.proud_sash_baldric(f"{px}_co_cords", P("fd_wax", 0.04, fabric="straw.plaited"), [tr3, sc], width=0.030)
    torso_co = PIECE(f"{px}_officer_scale", "Court Officer's Verdigris Fish-Scale, Seal Cords & the Plaque", "torso",
                     [tr3, slv3, sc, bl3, cords] + verdigris_plaque(f"{px}_co_mark", [sc], chest_front(core.CHEST - 0.02, 0.03, x=0.0), r=0.040))
    items.append(torso_co)
    items.append(PIECE(f"{px}_officer_cape", "Court Officer's Dulled Silk Cape", "back",
                       ob.lock_back(ob.cape_over(f"{px}_co", torso_co, P("fd_court_dk", 0.05, [B("bottom", 0.0, 0.06, "ob_fishscale", "fd_verdigris", "fd_court_dk", 0.10)],
                                                                             fabric="cloth.silk.slub")))))
    items.append(PIECE(f"{px}_officer_gauntlets", "Court Officer's Verdigris Gauntlets", "gloves",
                       pf.forged_plate_gauntlets(f"{px}_co_glv", P("fd_verdigris", 0.03, fabric="metal.bronze.verdigris"), p_ink, couter=False, f0=0.46)))
    outs["bf16_court_officer"] = outfit("bf16_court_officer", s, f"{px}_officer_helm", f"{px}_officer_scale", f"{px}_officer_gauntlets",
                                        f"{px}_court_trousers", f"{px}_court_boots", f"{px}_officer_cape",
                                        {"R": "etn_farport_seal_pike", "L": "bdt_fdy_forged_pass"})
    return items, outs


# =================================================================================================================
# BF-17 the Halved (yonni, women): Yonni plum and gold gone to ash and slate; the halved finial (a twin-spear finial
# with one point broken); the chosen-sister Dyad as two matched outfits
# =================================================================================================================
TIERS.update({
    "bf17_halved_spear": (0.012, "BF-17 Halved Spear-Woman (Ash-Slate Scale, the Halved Finial)"),
    "bf17_powder_cook": (0.006, "BF-17 Halved Nitre & Powder Cook (Nitre-Crusted Apron, Powder Gourds)"),
    "bf17_dyad_sister_sun": (0.0015, "BF-17 Halved Chosen-Sister of the Dyad: Sun (Ivory and Bronze)"),
    "bf17_dyad_sister_moon": (0.0015, "BF-17 Halved Chosen-Sister of the Dyad: Moon (Slate and Plum)"),
})


def halved_finial(name: str, hosts: Sequence[Any], target: np.ndarray, scale: float = 1.0) -> List[Any]:
    """The Halved's mark: a bronze twin-spear finial, its left point snapped short."""
    c, n, side, up = chest_mark_axes(hosts, target)
    pb = P("kh_bronze", 0.03, fabric="metal.bronze")
    k = scale
    base = c - up * 0.030 * k
    fork = c + up * 0.005 * k
    out = [lib.capped_tube(f"{name}_shaft", [base, fork], 0.0040 * k, 0.0040 * k, pb, n=8, rigid_joint="Spine2"),
           lib.capped_tube(f"{name}_bar", [fork - side * 0.016 * k, fork + side * 0.016 * k], 0.0035 * k, 0.0035 * k, pb, n=8, rigid_joint="Spine2"),
           horn(f"{name}_whole", [fork + side * 0.014 * k, fork + side * 0.016 * k + up * 0.020 * k, fork + side * 0.012 * k + up * 0.040 * k],
                0.0045 * k, 0.0012 * k, pb, n=8, rows=6, rigid_joint="Spine2"),
           horn(f"{name}_broken", [fork - side * 0.014 * k, fork - side * 0.016 * k + up * 0.012 * k], 0.0045 * k, 0.0032 * k,
                P("kh_ash", 0.03, fabric="metal.bronze.verdigris"), n=8, rows=4, rigid_joint="Spine2")]
    return _no_conform(out)


def build_bf17(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_bf17"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_ash = P("kh_ash", 0.05, [B("bottom", 0.0, 0.05, "ob_sister_kilim", "kh_plum", "kh_slate", 0.12)], fabric="cloth.wool.fulled")
    p_slate = P("kh_slate", 0.05, [B("bottom", 0.0, 0.03, "solid", "kh_soot")], fabric="cloth.wool.fulled")
    p_leather = P("kh_soot", 0.04, fabric="leather.polished")
    p_scale = P("kh_slate", 0.03, [B("bottom", 0.0, 0.03, "solid", "kh_bronze")], [PN(0.0, 1.0, "ob_dyad", "kh_bronze", "kh_slate", 0.12)],
                fabric="armor.scale.squamata")

    items.append(PIECE(f"{px}_wrap_gloves", "Halved Ash-Wrapped Gloves", "gloves", full_gloves(f"{px}_glv", p_slate, p_leather, f0=0.62, ease=0.012)))
    legs, feet = legs_boots(px, p_slate, p_leather, p_leather, P("kh_plum", 0.04, fabric="cloth.wool.fulled"), top=0.40)
    items.append(PIECE(f"{px}_slate_trousers", "Halved Slate Wool Trousers", "legs", legs, legged=True))
    items.append(PIECE(f"{px}_soot_boots", "Halved Sooted Boots", "feet", feet))
    items.append(PIECE(f"{px}_ash_scarf", "Halved Ash Headscarf & Plum Band", "head",
                       [ob.hood_up(f"{px}_scarf", p_ash, open_front=0.92, low=-0.12), ob.head_band(f"{px}_scarf_band", P("kh_plum", 0.04, fabric="cloth.wool.fulled"),
                                                                                                  f0=0.68, f1=0.72, ease=0.034)], covers_hair=True))

    # ---- spear-woman ----
    tr, slv = ob.tunic(f"{px}_sp", p_ash, hem="thigh")
    sc = ob.chest_plate(f"{px}_sp_scale", tr, p_scale, core.TOP - 0.030, core.WAIST + 0.020, ang_span=(0.25 * math.pi, 1.75 * math.pi), clearance=0.0105)
    bl = ob.belt(f"{px}_sp_belt", p_leather, [tr, sc])
    torso_sp = PIECE(f"{px}_scale_vest", "Halved Spear-Woman's Ash-Slate Scale Vest & the Halved Finial", "torso",
                     [tr, slv, sc, bl] + halved_finial(f"{px}_sp_mark", [sc], chest_front(core.CHEST + 0.01, 0.03, x=0.0)))
    items.append(torso_sp)
    pk, oc = ob.pack(f"{px}_sp_pack", torso_sp, p_leather, p_slate)
    items.append(PIECE(f"{px}_kilim_roll", "Halved Spear-Woman's Sister-Kilim Roll", "back",
                       ob.lock_back(pk + [ob.bedroll(f"{px}_sp_roll", oc, P("kh_plum", 0.05, [], [PN(0.0, 1.0, "ob_sister_kilim", "kh_ash", "kh_plum", 0.25)],
                                                                             fabric="cloth.wool.fulled"))])))
    outs["bf17_halved_spear"] = outfit("bf17_halved_spear", s, f"{px}_ash_scarf", f"{px}_scale_vest", f"{px}_wrap_gloves", f"{px}_slate_trousers",
                                       f"{px}_soot_boots", f"{px}_kilim_roll",
                                       {"R": "msh_yonni_crescent_spear", "L": "bdt_khv_halved_finial_charm"})

    # ---- powder cook ----
    p_nitre = P("kh_nitre", 0.06, [B("bottom", 0.0, 0.06, "solid", "kh_soot")], fabric="leather.buckskin")
    rag, _q = ob.veil(f"{px}_pc_rag", P("kh_nitre", 0.06, fabric="cloth.weave.plain"))
    items.append(PIECE(f"{px}_powder_rag", "Halved Powder Cook's Headscarf & Nitre Rag", "head",
                       [ob.hood_up(f"{px}_pc_scarf", p_slate, open_front=0.90, low=-0.12), rag], covers_hair=True, covers_face=True))
    tr2, slv2 = ob.tunic(f"{px}_pc", p_slate, hem="thigh", sleeves="elbow")
    apron = ob.torso_tube(f"{px}_pc_apron", core.CHEST - 0.02, core.KNEE + 0.06, 0.036, p_nitre, n=40, rows=16,
                          hang_from=core.WAIST - 0.02, flare=0.05, arc=(0.62 * math.pi, 1.38 * math.pi))
    bl2 = ob.belt(f"{px}_pc_belt", p_leather, [tr2, apron])
    torso_pc = PIECE(f"{px}_nitre_apron", "Halved Powder Cook's Nitre-Crusted Apron & the Halved Finial", "torso",
                     [tr2, slv2, apron, bl2] + halved_finial(f"{px}_pc_mark", [tr2], ob.shoulder_front("L"), scale=0.8))
    items.append(torso_pc)
    pk2, oc2 = ob.pack(f"{px}_pc_pack", torso_pc, p_leather, p_slate)
    gourds = [ob.on_pack(f"{px}_pc_gourd_{k}", oc2, dx, -0.03, (0.055, 0.050, 0.080), P("kh_ivory", 0.04, [B("top", 0.0, 0.02, "solid", "kh_soot")],
                                                                                           fabric="leather.cuir_bouilli")) for k, dx in enumerate((-0.05, 0.05))]
    items.append(PIECE(f"{px}_powder_gourds", "Halved Powder Cook's Powder Gourds", "back", ob.lock_back(pk2 + gourds)))
    outs["bf17_powder_cook"] = outfit("bf17_powder_cook", s, f"{px}_powder_rag", f"{px}_nitre_apron", f"{px}_wrap_gloves", f"{px}_slate_trousers",
                                      f"{px}_soot_boots", f"{px}_powder_gourds",
                                      {"R": "msh_yonni_dagger", "L": "bdt_khv_nitre_twist"}, beard=False)

    # ---- the Dyad's chosen sisters: one cut, two palettes ----
    for tid, nm, c_main, c_trim, c_mantle in (("bf17_dyad_sister_sun", "Sun", "kh_ivory", "kh_bronze", "kh_bronze"),
                                               ("bf17_dyad_sister_moon", "Moon", "kh_slate", "kh_plum", "kh_plum")):
        k = nm.lower()
        p_main = P(c_main, 0.04, [B("bottom", 0.0, 0.06, "ob_dyad", c_trim, c_main, 0.12)], fabric="cloth.silk.slub")
        p_trim = P(c_trim, 0.03, fabric="metal.bronze" if c_trim == "kh_bronze" else "cloth.silk.slub")
        items.append(PIECE(f"{px}_{k}_circlet", f"Chosen-Sister of the {nm}'s Veil & Circlet", "head",
                           [ob.hood_up(f"{px}_{k}_veil", p_main, open_front=0.92, low=-0.12),
                            ob.head_band(f"{px}_{k}_circlet_band", P(c_trim, 0.03, fabric="metal.bronze") if c_trim == "kh_bronze" else p_trim, f0=0.70, f1=0.73, ease=0.034)],
                           covers_hair=True))
        tr3, slv3 = ob.tunic(f"{px}_{k}", p_main, hem="knee")
        sc3 = ob.chest_plate(f"{px}_{k}_scale", tr3, P(c_main, 0.03, [B("bottom", 0.0, 0.03, "solid", c_trim)], [PN(0.0, 1.0, "ob_dyad", c_trim, c_main, 0.10)],
                                                       fabric="armor.scale.squamata"),
                             core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
        mant = lib.proud_collar_shawl(f"{px}_{k}_mantle", 0.118, P(c_mantle, 0.04, fabric="cloth.silk.slub"), [tr3, sc3], drop=0.094)
        bl3 = ob.belt(f"{px}_{k}_belt", p_leather, [tr3, sc3])
        torso = PIECE(f"{px}_{k}_dyad_scale", f"Chosen-Sister of the {nm}'s Dyad Scale & the Halved Finial", "torso",
                      [tr3, slv3, sc3, mant, bl3] + halved_finial(f"{px}_{k}_mark", [sc3], chest_front(core.CHEST - 0.01, 0.03, x=0.0), scale=1.2))
        items.append(torso)
        items.append(PIECE(f"{px}_{k}_cloak", f"Chosen-Sister of the {nm}'s Cloak", "back",
                           ob.lock_back(ob.cape_over(f"{px}_{k}", torso, P(c_mantle, 0.05, [B("bottom", 0.0, 0.06, "ob_dyad", c_main, c_mantle, 0.10)],
                                                                                 fabric="cloth.wool.fulled")))))
        outs[tid] = outfit(tid, s, f"{px}_{k}_circlet", f"{px}_{k}_dyad_scale", f"{px}_wrap_gloves", f"{px}_slate_trousers", f"{px}_soot_boots",
                           f"{px}_{k}_cloak", {"R": "msh_yonni_crescent_spear", "L": "bdt_khv_halved_finial_charm"})
    return items, outs


# =================================================================================================================
# PF-02 Tei Lete (islanders, Kautoa): tapa, pandanus, red-lacquered rattan, shell; the White Moon with a red tail
# =================================================================================================================
TIERS.update({
    "pf02_rover": (0.012, "PF-02 Tei Lete Rover (Tapa Wrap, Ikat Vest, the White Moon)"),
    "pf02_pilot": (0.006, "PF-02 Tei Lete Pilot (Red-Lacquered Rattan Guard, Pandanus Hat)"),
    "pf02_lieutenant": (0.003, "PF-02 Tei Lete Lieutenant (Shell-Plated Rattan Cuirass, Red Mantle)"),
})


def white_moon(name: str, hosts: Sequence[Any], target: np.ndarray, scale: float = 1.0) -> List[Any]:
    """Tei Lete's mark: a white shell moon with a red tail sweeping down from it."""
    out = ob.disc(name, hosts, target, 0.026 * scale, P("tl_white", 0.02, fabric="shell.nacre"), thick=0.007)
    c, n, side, up = chest_mark_axes(hosts, target)
    k = 0.026 * scale
    tail = [c + n * 0.004 - up * k * 0.6 + side * k * 0.6, c + n * 0.004 - up * k * 1.5 + side * k * 0.2, c + n * 0.003 - up * k * 2.3 - side * k * 0.6]
    out.append(horn(f"{name}_tail", tail, 0.0070 * scale, 0.0015 * scale, P("tl_red", 0.03, fabric="leather.cuir_bouilli"), n=8, rows=6, rigid_joint="Spine2"))
    return _no_conform(out)


def build_pf02(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    px = f"bdt_{s}_pf02"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_tapa = P("tl_tapa", 0.05, [B("bottom", 0.0, 0.06, "ob_tapa", "tl_tapa_dk", "tl_tapa", 0.12)], fabric="cloth.bark.tapa")
    p_ikat = P("tl_indigo", 0.05, [B("bottom", 0.0, 0.04, "solid", "tl_red")], [PN(0.30, 0.70, "ob_ikat", "tl_white", "tl_indigo", 0.20)], fabric="cloth.weave.plain")
    p_rattan = P("tl_red", 0.04, [B("bottom", 0.0, 0.03, "solid", "tl_red_dk")], [PN(0.0, 1.0, "checks", "tl_red_dk", "tl_red", 0.05)], fabric="straw.reed.plaited")
    p_pandanus = P("tl_rattan", 0.05, [B("bottom", 0.0, 0.02, "solid", "tl_red")], fabric="straw.plaited")
    p_cord = P("tl_rattan", 0.04, fabric="straw.plaited")

    items.append(PIECE(f"{px}_sail_gloves", "Tei Lete Sail-Hauling Wraps", "gloves",
                       full_gloves(f"{px}_glv", P("tl_red", 0.04, fabric="cloth.bark.tapa"), P("tl_tapa", 0.04, fabric="leather.buckskin"), f0=0.66, ease=0.011)))
    items.append(PIECE(f"{px}_tapa_wrap", "Tei Lete Tapa Wrap Kilt", "legs", [ob.kilt(f"{px}_kilt", p_tapa, length=0.02, flare=0.06)], legged=False))
    items.append(PIECE(f"{px}_reef_sandals", "Tei Lete Reef Sandals", "feet", list(sandal(f"{px}_sandal", P("tl_tapa_dk", 0.04, fabric="leather.buckskin"), p_cord))))
    items.append(PIECE(f"{px}_red_band", "Tei Lete Rover's Red Headband", "head",
                       [ob.head_band(f"{px}_band", P("tl_red", 0.04, fabric="cloth.bark.tapa"), f0=0.64, f1=0.74, ease=0.016)]))
    items.append(PIECE(f"{px}_pandanus_hat", "Tei Lete Pilot's Pandanus Sea Hat", "head",
                       [ob.cap(f"{px}_hat_crown", p_pandanus, f_brow=0.66, ease=0.020), brim(f"{px}_hat_brim", 0.66, 0.080, p_pandanus, ease=0.022, droop=0.016)],
                       covers_hair=True))

    # ---- rover ----
    tr, _slv = ob.tunic(f"{px}_rv", p_ikat, hem="waist", sleeves=None)
    bl = ob.belt(f"{px}_rv_belt", p_cord, [tr])
    torso_rv = PIECE(f"{px}_ikat_vest", "Tei Lete Rover's Ikat Vest & the White Moon", "torso",
                     [tr, bl] + white_moon(f"{px}_rv_mark", [tr], ob.shoulder_front("L")), open_torso=True)
    items.append(torso_rv)
    pk, oc = ob.pack(f"{px}_rv_pack", torso_rv, p_cord, p_tapa)
    items.append(PIECE(f"{px}_sail_roll", "Tei Lete Rover's Pandanus Sail Roll & Lashing", "back",
                       ob.lock_back(pk + [ob.bedroll(f"{px}_rv_roll", oc, p_pandanus), ob.coil(f"{px}_rv_rope", oc, p_cord)])))
    outs["pf02_rover"] = outfit("pf02_rover", s, f"{px}_red_band", f"{px}_ikat_vest", f"{px}_sail_gloves", f"{px}_tapa_wrap",
                                f"{px}_reef_sandals", f"{px}_sail_roll",
                                {"R": "msh_isl_tebutebu_sword", "L": "bdt_kr_white_moon_shell"})

    # ---- pilot ----
    tr2, slv2 = ob.tunic(f"{px}_pl", p_ikat, hem="thigh", sleeves="elbow")
    guard = ob.chest_plate(f"{px}_pl_guard", tr2, p_rattan, core.TOP - 0.040, core.WAIST + 0.040, ang_span=(0.30 * math.pi, 1.70 * math.pi), clearance=0.0105)
    bl2 = ob.belt(f"{px}_pl_belt", p_cord, [tr2, guard])
    torso_pl = PIECE(f"{px}_rattan_guard", "Tei Lete Pilot's Red-Lacquered Rattan Guard & the White Moon", "torso",
                     [tr2, slv2, guard, bl2] + white_moon(f"{px}_pl_mark", [guard], chest_front(core.CHEST, 0.03, x=0.0)))
    items.append(torso_pl)
    pk2, oc2 = ob.pack(f"{px}_pl_pack", torso_pl, p_cord, p_tapa)
    chart = lib.capped_tube(f"{px}_pl_chart", [oc2 + np.array([-0.10, 0.030, 0.06]), oc2 + np.array([0.10, 0.030, 0.10])], 0.026, 0.026,
                            P("tl_rattan", 0.04, [B("top", 0.0, 0.02, "solid", "tl_red")], fabric="straw.reed.plaited"), n=12, rigid_joint="Spine2")
    items.append(PIECE(f"{px}_stick_chart", "Tei Lete Pilot's Rolled Stick-Chart & Pandanus Bag", "back",
                       ob.lock_back(pk2 + [chart, ob.on_pack(f"{px}_pl_bag", oc2, 0.0, -0.05, (0.10, 0.040, 0.09), p_pandanus)])))
    outs["pf02_pilot"] = outfit("pf02_pilot", s, f"{px}_pandanus_hat", f"{px}_rattan_guard", f"{px}_sail_gloves", f"{px}_tapa_wrap",
                                f"{px}_reef_sandals", f"{px}_stick_chart",
                                {"R": "bdt_kr_boarding_axe", "L": "isl_hikau_wave_stick_chart"})

    # ---- lieutenant ----
    p_shell = P("tl_shell", 0.03, [B("bottom", 0.0, 0.03, "solid", "tl_red")], [PN(0.0, 1.0, "lamellar_scale", "tl_red_dk", "tl_shell", 0.10)], fabric="shell.nacre")
    items.append(PIECE(f"{px}_rattan_helm", "Tei Lete Lieutenant's Red Rattan Helm", "head",
                       [ob.helm(f"{px}_helm", P("tl_red", 0.03, [B("bottom", 0.0, 0.03, "solid", "tl_red_dk")], fabric="armor.lamellar.rawhide"), comb=0.004),
                        ob.head_band(f"{px}_helm_band", P("tl_white", 0.03, fabric="shell.nacre"), f0=0.70, f1=0.74, ease=0.030)], covers_hair=True))
    tr3, slv3 = ob.tunic(f"{px}_lt", p_tapa, hem="thigh")
    cui = ob.chest_plate(f"{px}_lt_cui", tr3, p_shell, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    mant = lib.proud_collar_shawl(f"{px}_lt_mantle", 0.118, P("tl_red", 0.04, [B("bottom", 0.0, 0.03, "solid", "tl_white")], fabric="cloth.bark.tapa"), [tr3, cui], drop=0.094)
    bl3 = ob.belt(f"{px}_lt_belt", p_cord, [tr3, cui])
    torso_lt = PIECE(f"{px}_shell_cuirass", "Tei Lete Lieutenant's Shell-Plated Cuirass, Red Mantle & the White Moon", "torso",
                     [tr3, slv3, cui, mant, bl3] + white_moon(f"{px}_lt_mark", [cui], chest_front(core.CHEST - 0.02, 0.03, x=0.0), scale=1.3))
    items.append(torso_lt)
    items.append(PIECE(f"{px}_tapa_cloak", "Tei Lete Lieutenant's Tapa Cloak (the Red Tail)", "back",
                       ob.lock_back(ob.cape_over(f"{px}_lt", torso_lt, P("tl_tapa", 0.05, [B("bottom", 0.0, 0.08, "solid", "tl_red")], fabric="cloth.bark.tapa")))))
    outs["pf02_lieutenant"] = outfit("pf02_lieutenant", s, f"{px}_rattan_helm", f"{px}_shell_cuirass", f"{px}_sail_gloves", f"{px}_tapa_wrap",
                                     f"{px}_reef_sandals", f"{px}_tapa_cloak",
                                     {"R": "bdt_kr_boarding_axe", "L": "bdt_kr_white_moon_shell"})
    return items, outs


# =================================================================================================================
# BF-13 the Goldclaws (lizardmen castes): bone white, reed ochre, black lacquer, verdigris; no iron, no woven cloth
# (the lizardmen builder's taboo check runs on every piece); the mark the oracle bone left face down
# =================================================================================================================
TIERS.update({
    "bf13_line_warrior": (0.012, "BF-13 Goldclaw Line Warrior (Black-Lacquer Lamellar, the Face-Down Oracle Bone)"),
    "bf13_drover": (0.006, "BF-13 Goldclaw Drover (Chitin Vest, Reed Cuffs, Sledge Goad)"),
    "bf13_tender": (0.003, "BF-13 Goldclaw Tender (Bone Tallies, Reed Mantle, Verdigris Casque)"),
})


def _lzm():
    import lizardmen_native as lzm
    return lzm


def liz_piece(gid: str, label: str, slot: str, parts: Sequence[Any]) -> Dict[str, Any]:
    """A Goldclaw piece through the lizardmen compiler (its saurian fabric taboos, tail- and snout-safe flags), filed
    under the bandits."""
    ent = _lzm()._lzn_compile(gid, label, slot, parts)
    assert gid.startswith("bdt_")
    ent["culture"] = "bandits"
    ent["role"] = "outlaw"
    return ent


def oracle_bone_face_down(name: str, host: Any, lzm: Any) -> List[Any]:
    """The Goldclaws' mark: a scapula oracle bone hung face down (its plain back out), two burn-cracks across it."""
    p_bone = P("lf_bone", 0.03, [B("top", 0.0, 0.01, "solid", "lf_oxblood")], fabric="armor.osteoderm.scute")
    p_crack = P("lf_lac", 0.02, fabric="armor.lamellar.urushi")
    anch, out = lzm._anchor_on_part(host, chest_front(core.CHEST + 0.010, 0.030), sink=0.002)
    out = np.asarray(out, dtype=np.float64)
    out /= max(float(np.linalg.norm(out)), 1e-6)
    bone = blob(f"{name}_bone", anch, (0.050, 0.018, 0.070), p_bone, n=14, rows=6, out=out, role="trinket")
    side = np.cross(out, np.array([0.0, 0.0, 1.0]))
    side /= max(float(np.linalg.norm(side)), 1e-6)
    up = np.cross(side, out)
    c = anch + out * 0.010
    cracks = [lib.capped_tube(f"{name}_crack_{k}", [c + side * a + up * b0, c + side * (a + 0.006) + up * (b0 - 0.012), c + side * (a - 0.004) + up * (b0 - 0.026)],
                              0.0018, 0.0014, p_crack, n=6, rigid_joint="Spine2") for k, (a, b0) in enumerate(((-0.010, 0.016), (0.010, 0.010)))]
    for o in [bone] + cracks:
        o.no_conform = True
    return [bone] + cracks


def build_bf13(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    lzm = _lzm()
    from garments.types import armor as garmor
    px = f"bdt_{s}_bf13"
    items: List[Dict[str, Any]] = []
    outs: Dict[str, Dict[str, Any]] = {}
    p_lac = P("lf_lac", 0.03, [B("top", 0.0, 0.08, "solid", "lf_reed"), B("bottom", 0.0, 0.08, "solid", "lf_oxblood")],
              [PN(0.0, 1.0, "lzn_shang_lam", "lf_reed", "lf_lac", 0.16)], fabric="armor.lamellar.urushi")
    p_bone = P("lf_bone", 0.04, [B("top", 0.0, 0.06, "solid", "lf_oxblood")], [PN(0.0, 1.0, "lzn_leiwen", "lf_reed", "lf_bone", 0.22)],
               fabric="armor.osteoderm.scute")
    p_reed = P("lf_reed", 0.06, [B("top", 0.0, 0.08, "solid", "lf_lac"), B("bottom", 0.0, 0.08, "solid", "lf_oxblood")],
               [PN(0.0, 1.0, "lzn_glyph_band_b", "lf_lac", "lf_reed", 0.22)], fabric="straw.reed.plaited")
    p_verd = P("lf_verdigris", 0.04, [B("top", 0.0, 0.08, "solid", "lf_bronze")], [PN(0.0, 1.0, "lzn_leiwen", "lf_bronze", "lf_verdigris", 0.20)],
               fabric="metal.bronze.verdigris")
    p_bronze = P("lf_bronze", 0.03, fabric="metal.bronze")
    p_chit = P("lf_lac", 0.04, [B("top", 0.0, 0.08, "solid", "lf_verdigris")], [PN(0.0, 1.0, "lzn_shang_lam", "lf_verdigris", "lf_lac", 0.22)],
               fabric="leather.chitin.carapace")
    p_hide = leathery_p = P("lf_reed", 0.05, [], [PN(0.0, 1.0, "lzn_glyph_band", "lf_bronze", "lf_reed", 0.22)], fabric="leather.reptile.scute")

    # shared: the reed-and-bone split apron and the bone-ringed sandals
    items.append(liz_piece(f"{px}_split_apron", "Goldclaw Reed & Black-Lacquer Split Apron", "legs",
                           lzm._tail_safe_kilt(f"{px}_apron", p_hide, p_reed, core.CROTCH - 0.12, flare=0.070, jagged=0.04, front_plaque_paint=p_bone,
                                               pat_kilt="lizardmen/glyph-band-b")))
    items.append(liz_piece(f"{px}_bone_sandals", "Goldclaw Bone-Ringed Marsh Sandals", "feet", sandal(f"{px}_snd", p_reed, p_bone, guard=False, laces=2)))
    items.append(liz_piece(f"{px}_reed_cuffs", "Goldclaw Plaited Reed Forearm Cuffs", "gloves",
                           lzm._claw_cuffs(f"{px}_cuff", p_reed, f0=0.58, f1=0.91, pattern="lizardmen/glyph-band-b")))

    # ---- line warrior ----
    bowl = lzm._saurian_cranial_band(f"{px}_lw_bowl", p_lac, f_bot=0.635, f_top=1.02, ease=0.025, flare=0.010, closed_dome=True)
    cr = lzm.crest(f"{px}_lw_crest", 0.080, p_bone, rows=5, cols=15, sweep=0.050, a0=-0.60, a1=1.50, thick=0.010, host_part=bowl)
    items.append(liz_piece(f"{px}_lacquer_casque", "Goldclaw Line Warrior's Black-Lacquer Casque & Bone Crest", "head", [bowl, cr]))
    cuir = lzm._cervical_slotted_cuirass(f"{px}_lw_cuir", p_lac, P("lf_oxblood", 0.03, fabric="armor.lamellar.urushi"), style="lamellar", ease=0.030, keel=0.016)
    belt = lzm._proud_liz_belt(f"{px}_lw_wb", core.WAIST - 0.045, core.WAIST + 0.024, P("lf_oxblood", 0.03, fabric="armor.lamellar.urushi"), cuir)
    items.append(liz_piece(f"{px}_lacquer_lamellar", "Goldclaw Line Warrior's Black-Lacquer Lamellar & the Face-Down Oracle Bone", "torso",
                           [*cuir, belt] + oracle_bone_face_down(f"{px}_lw_mark", cuir[0], lzm)))
    vamb = garmor.sculpted_vambraces(f"{px}_lw_vamb", p_lac, trim_paint=p_bronze, couter=True, ease=0.0155)
    lzm._restore_paint(vamb, p_lac)
    items.append(liz_piece(f"{px}_lacquer_vambraces", "Goldclaw Line Warrior's Lacquered Vambraces", "gloves", vamb))
    pad, pm = lzm._dorsal_pad(f"{px}_lw_pad", p_hide, size=(0.16, 0.042, 0.20), host_torso=cuir)
    shield, _ = lzm._mount_blob_on_pad(f"{px}_lw_shield", pm, 0.0, 0.0, (0.20, 0.050, 0.26), p_lac)
    items.append(liz_piece(f"{px}_slung_shield", "Goldclaw Line Warrior's Slung Lacquered Hide Shield", "back", lzm._lock_dorsal([*pad, shield])))
    outs["bf13_line_warrior"] = outfit("bf13_line_warrior", s, f"{px}_lacquer_casque", f"{px}_lacquer_lamellar", f"{px}_lacquer_vambraces",
                                       f"{px}_split_apron", f"{px}_bone_sandals", f"{px}_slung_shield",
                                       {"R": "lzw_bronze_ji", "L": "bdt_lf_oracle_bone"})

    # ---- drover ----
    band = lzm._saurian_cranial_band(f"{px}_dr_band", p_reed, f_bot=0.66, f_top=0.79, ease=0.019)
    items.append(liz_piece(f"{px}_reed_band", "Goldclaw Drover's Plaited Reed Brow-Band", "head", [band]))
    col = lzm._dorsal_open_collar(f"{px}_dr_col", p_chit, drop=0.098, ease=0.025)
    sash = lzm._proud_liz_band(f"{px}_dr_sash", p_hide, host_parts=[col], width=0.050)
    wb = lzm._proud_liz_belt(f"{px}_dr_wb", core.WAIST - 0.020, core.WAIST + 0.024, p_hide, [sash])
    items.append(liz_piece(f"{px}_chitin_collar", "Goldclaw Drover's Chitin Collar, Drover's Sash & the Oracle Bone", "torso",
                           [col, sash, wb] + oracle_bone_face_down(f"{px}_dr_mark", sash, lzm)))
    pad2, pm2 = lzm._dorsal_pad(f"{px}_dr_pad", p_hide, size=(0.16, 0.040, 0.19))
    creel, _ = lzm._mount_blob_on_pad(f"{px}_dr_creel", pm2, 0.0, 0.0, (0.16, 0.090, 0.20), p_reed)
    items.append(liz_piece(f"{px}_fodder_creel", "Goldclaw Drover's Reed Fodder Creel", "back", lzm._lock_dorsal([*pad2, creel])))
    outs["bf13_drover"] = outfit("bf13_drover", s, f"{px}_reed_band", f"{px}_chitin_collar", f"{px}_reed_cuffs",
                                 f"{px}_split_apron", f"{px}_bone_sandals", f"{px}_fodder_creel", {"R": "lzw_catch_pole"})

    # ---- tender (the band's lieutenant: the Tally-Bone's caste) ----
    casque = lzm._saurian_cranial_band(f"{px}_td_casque", p_verd, f_bot=0.66, f_top=0.86, ease=0.020)
    cr2 = lzm.crest(f"{px}_td_quills", 0.070, p_bone, rows=5, cols=15, sweep=0.055, a0=-0.55, a1=1.45, thick=0.009, host_part=casque)
    items.append(liz_piece(f"{px}_verdigris_casque", "Goldclaw Tender's Verdigris Casque & Bone Quills", "head", [casque, cr2]))
    col3 = lzm._dorsal_open_collar(f"{px}_td_col", p_reed, drop=0.100, ease=0.025)
    sash3 = lzm._proud_liz_band(f"{px}_td_sash", p_bone, host_parts=[col3], width=0.054)
    wb3 = lzm._proud_liz_belt(f"{px}_td_wb", core.WAIST - 0.020, core.WAIST + 0.024, p_hide, [sash3])
    tallies = []
    for k, (x, dz) in enumerate(((-0.06, -0.02), (0.06, -0.04))):
        anch, out_v = lzm._anchor_on_part(wb3, spine_at(core.WAIST) + np.array([x, -0.14, dz]), sink=0.002)
        t = blob(f"{px}_td_tally_{k}", anch, (0.020, 0.012, 0.060), p_bone, n=10, rows=5, out=out_v, role="trinket")
        t.no_conform = True
        tallies.append(t)
    items.append(liz_piece(f"{px}_bone_tallies", "Goldclaw Tender's Reed Mantle, Bone Tallies & the Oracle Bone", "torso",
                           [col3, sash3, wb3] + tallies + oracle_bone_face_down(f"{px}_td_mark", sash3, lzm)))
    pad3, pm3 = lzm._dorsal_pad(f"{px}_td_pad", p_hide, size=(0.16, 0.040, 0.19))
    urn, _ = lzm._mount_blob_on_pad(f"{px}_td_urn", pm3, 0.0, 0.0, (0.12, 0.085, 0.16), p_verd)
    items.append(liz_piece(f"{px}_egg_urn", "Goldclaw Tender's Verdigris Egg-Urn Cradle", "back", lzm._lock_dorsal([*pad3, urn])))
    outs["bf13_tender"] = outfit("bf13_tender", s, f"{px}_verdigris_casque", f"{px}_bone_tallies", f"{px}_reed_cuffs",
                                 f"{px}_split_apron", f"{px}_bone_sandals", f"{px}_egg_urn",
                                 {"R": "bdt_lf_bone_spear", "L": "bdt_lf_oracle_bone"})
    return items, outs


BATCHES: Dict[str, List[Callable[[str], Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]]]] = {
    "highlanders": [build_bf04, build_pf07, build_pf08],
    "desert_xanadu": [build_bf12, build_bf11],
    "glass_fell": [build_bf06, build_bf08],
    "court_coast": [build_bf14, build_bf16, build_bf17, build_pf02],
    "goldclaws": [build_bf13],
}


def _worker(batch: str, k: int, s: str):
    fn = BATCHES[batch][k]
    with ob.scope():
        set_body("mpfb_male" if s == "m" else "mpfb_female")
        if fn is build_bf13:
            # the lizardmen palette, patterns and LFS-safe loaders on top of the outlaw scope
            with _lzm().lizardmen_motif_scope():
                return fn(s)
        return fn(s)


def audit(batch: str, outs_m: Dict[str, Any], outs_f: Dict[str, Any], items_m: List[Dict[str, Any]], items_f: List[Dict[str, Any]]) -> None:
    props = {}
    for f in ("props.json", "godot_native_props.json"):
        for p in json.loads((GCD / f).read_text(encoding="utf-8")).get("props", []):
            props[p["id"]] = p
    for sex, outs, items in (("male", outs_m, items_m), ("female", outs_f, items_f)):
        imap = {it["id"]: it for it in items}
        assert len(imap) == len(items), f"duplicate item ids ({sex})"
        for tid, o in outs.items():
            assert tid in TIERS, tid
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o[sl]
                assert gid in imap and imap[gid]["slot"] == sl, f"{sex}.{tid}.{sl}={gid}"
                assert gid.startswith("bdt_")
            for hk, pid in (o.get("hold") or {}).items():
                assert pid in props and ob.hand_fits(props[pid], hk), f"hold {sex}.{tid}.{hk}={pid}"
        tot = 0
        for it in items:
            gp = GCD / it["glb"]
            assert gp.exists() and gp.with_suffix(".gshapes.bin").exists(), gp
            tot += gp.stat().st_size
            j, b = glbio.read_glb(gp.read_bytes())
            pr = j["meshes"][0]["primitives"][0]
            for a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert a in pr["attributes"], f"{it['id']} lacks {a}"
        print(f"[audit] {batch} {sex}: {len(outs)} tiers, {len(items)} garments, avg {tot / 1024.0 / max(1, len(items)):.1f} KB")
    assert set(outs_m) == set(outs_f), "M/F tier parity"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--batch", required=True, choices=sorted(BATCHES))
    ap.add_argument("--workers", type=int, default=6)
    opt = ap.parse_args(argv)
    t0 = time.perf_counter()
    jobs = [(k, s) for s in ("m", "f") for k in range(len(BATCHES[opt.batch]))]
    res: Dict[Tuple[int, str], Any] = {}
    with ProcessPoolExecutor(max_workers=opt.workers) as ex:
        futs = {ex.submit(_worker, opt.batch, k, s): (k, s) for k, s in jobs}
        for fu, key in futs.items():
            res[key] = fu.result()
    items = {"m": [], "f": []}
    outs = {"m": {}, "f": {}}
    for (k, s), (it, ou) in sorted(res.items()):
        items[s] += it
        outs[s].update(ou)
    audit(opt.batch, outs["m"], outs["f"], items["m"], items["f"])
    patches = []
    for tid in sorted(outs["m"], key=lambda t: (-TIERS[t][0], t)):
        patches.append({"people_id": "bandits", "tier_id": tid, "share": TIERS[tid][0], "label": TIERS[tid][1],
                        "male": outs["m"][tid], "female": outs["f"][tid]})
    gnat.write_culture_manifest(culture_id="bandits", people_entry=None, male_items=items["m"], female_items=items["f"],
                                props_list=[], elapsed_sec=time.perf_counter() - t0,
                                manifest_stem=f"z_outlaw_w2_{opt.batch}", tier_patches=patches)
    return 0


if __name__ == "__main__":
    sys.exit(main())
