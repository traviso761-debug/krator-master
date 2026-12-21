#!/usr/bin/env python3
"""W3 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, third batch: three more band leaders at the hero bar (plan 2.2),
on W3a's rules (outlaw_heroes_w3a_native.py): a signature silhouette, 2K albedo and normal (1K ORM) on the signature
piece, 1K elsewhere, the props session's hero props in the hands (the registry's `hold`, `hold_fallback` if missing).

  boss_recurrent_interdictor_bf13  the Recurrent Interdictor, BF-13 Goldclaws (an Interpreter; both sexes)
        signature: the bronze gorget whose leiwen band lacks its seventh tooth (the plan's flaw `gorget-tooth-7`)
  boss_ostler_bf14                 the Ostler (m), BF-14 Ifrilen, as Mungo knows him: the caravanserai's stablemaster
        signature: the stablemaster's undyed robe, stable apron and the court's keys
  boss_ostler_night_bf14           the Ostler unmasked: the night rider, the same face
        signature: the crimson abyss-lac frilled coat and the great red scale, the indigo veil pulled down
  boss_ashkara_bf17                Ashkara, the One-Queen (f), BF-17 the Halved
        signature: the halved regalia: a Field-Queen's scale cut down the middle, her own half plum and gold, her dead
        twin's half ash and slate, the halved finial large at the seam

The Interdictor has no fixed face. The plan's default (question 8) is three seeded Interpreter bodies, one gorget: the
outfit is bodied from the lizardmen (`body_from`, their head and tail mods) and carries `incarnation_seeds`, the three
record seeds a spawn draws him from; the gorget and its missing tooth are the same in every body. His pieces go
through the lizardmen compiler (no iron, no woven cloth). The Ostler's two tiers share one face. Writes only `bdt_*`
pieces and `out/z_outlaw_w3c_heroes_manifest.json` (apply with patch_native_overlay.py).

  python godot/tools/godot_native_garments/outlaw_heroes_w3c_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import argparse
import math
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Any, Callable, Dict, List, Tuple

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import outlaw_heroes_w3a_native as w3a  # noqa: E402  (sets sys.path, the heroes' palette, HERO, holds, the audit)
import outlaw_bands_lib as ob  # noqa: E402
import outlaw_bands_w2_native as w2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import sculpted_hero_kit as shk  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments.core import set_body, chest_front  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.headgear import horn, turban  # noqa: E402
from garments.types.limbs import full_gloves  # noqa: E402
from garments.types.footwear import sandal  # noqa: E402

HERO = w3a.HERO
hero_outfit = w3a.hero_outfit
leader_hold = w3a.leader_hold

ob.OUT_HEX.update({
    "hb_yonni_gold": "#c9a040",  # Ashkara's own half: the Yonni queens' plum and gold
    "hb_stable_wool": "#d9ccb2", # the Ostler's undyed caravanserai robe
    "hb_stable_hide": "#8a6a48",
})

# (band code, sex: "m", "f" or "mf", label)
HEROES: Dict[str, Tuple[str, str, str]] = {
    "boss_recurrent_interdictor_bf13": ("BF-13", "mf", "the Recurrent Interdictor · Interpreter of the BF-13 Goldclaws"),
    "boss_ostler_bf14": ("BF-14", "m", "the Ostler · Stablemaster of Mungo's Caravanserai (BF-14 Ifrilen)"),
    "boss_ostler_night_bf14": ("BF-14", "m", "the Ostler Unmasked · Night Rider of the BF-14 Ifrilen"),
    "boss_ashkara_bf17": ("BF-17", "f", "Ashkara, the One-Queen · BF-17 the Halved"),
}

# the three Interpreter bodies the same mind has worn (record seeds), and the flaw cast in every gorget
INCARNATION_SEEDS = [1303, 2609, 3917]
GORGET_TEETH = 13
GORGET_MISSING = 6  # the seventh tooth (`gorget-tooth-7`, kits/lizardmen/PLAN-GOLDCLAWS.md)

OSTLER_FACE = {"ancestry": {"asian": 0.70, "caucasian": 0.20, "african": 0.10}, "skin": ["#aa7b54"], "hair": "hair_m_gp_shaggy_shoulder_part",
               "hair_colors": ["#2a2119"], "eye_colors": ["#2a1e14"], "beard": "Goatee",
               "morph": {"age": 0.58, "muscle": 0.50, "weight": 0.30, "proportions": 0.50}}


def _lock(parts: List[Any]) -> List[Any]:
    for o in parts:
        o.no_conform = True
        o.role = "drape"
        o.rigid_joint = "Spine2"
    return parts


# =================================================================================================================
# the Recurrent Interdictor (BF-13): an Interpreter who weighs each train; known in every body by the gorget
# =================================================================================================================
def _liz(gid: str, label: str, slot: str, parts: List[Any], sig: bool = False) -> Dict[str, Any]:
    """A Goldclaw hero piece through the lizardmen compiler (its taboos and tail- and snout-safe flags), filed under the
    bandits at the hero bar."""
    if sig:
        with w3a.tex_2k():
            ent = w2.liz_piece(gid, label, slot, parts)
        ent["signature"] = True
    else:
        ent = w2.liz_piece(gid, label, slot, parts)
    ent["role"] = "important_npc"
    return ent


def gorget_teeth(name: str, col: Any, lzm: Any, paint: Any) -> List[Any]:
    """The leiwen band's teeth across the gorget's front, one row up from its lower edge, the seventh left out."""
    Pm = np.asarray(col.P, dtype=np.float64)
    row = Pm[max(Pm.shape[0] - 3, 0)]
    front = sorted(range(row.shape[0]), key=lambda j: row[j][1])[:GORGET_TEETH + 4]
    front = sorted(front, key=lambda j: row[j][0])[2:2 + GORGET_TEETH]
    out = []
    for k, j in enumerate(front):
        if k == GORGET_MISSING:
            continue
        anch, n = lzm._anchor_on_part(col, row[j], sink=0.0015)
        n = np.asarray(n, dtype=np.float64)
        n /= max(float(np.linalg.norm(n)), 1e-6)
        t = ob.seated_blob(f"{name}_t{k}", anch + n * 0.003, n, (0.0075, 0.0045, 0.0095), paint, "Spine2")
        t.no_conform = True
        out.append(t)
    return out


def weighing_beam(name: str, pm: np.ndarray, bronze: Any, bone: Any) -> List[Any]:
    """The Interdictor's back: a bronze steelyard on a post, two bone pans hung from its ends (he weighs the train)."""
    post_top = pm + np.array([0.0, 0.040, 0.20])
    out = [lib.capped_tube(f"{name}_post", [pm + np.array([0.0, 0.030, -0.02]), post_top], 0.0080, 0.0070, bronze, n=8, rigid_joint="Spine2"),
           lib.capped_tube(f"{name}_beam", [post_top + np.array([-0.19, 0.0, -0.012]), post_top + np.array([0.19, 0.0, 0.012])], 0.0060, 0.0060, bronze,
                           n=8, rigid_joint="Spine2")]
    for k, sx in enumerate((-1.0, 1.0)):
        end = post_top + np.array([sx * 0.185, 0.0, sx * 0.012])
        pan_c = end + np.array([0.0, 0.0, -0.13])
        for c, dx in enumerate((-0.022, 0.022)):
            out.append(lib.capped_tube(f"{name}_cord{k}{c}", [end, pan_c + np.array([dx, 0.0, 0.006])], 0.0016, 0.0016, bronze, n=6, rigid_joint="Spine2"))
        out.append(ob.seated_blob(f"{name}_pan{k}", pan_c, np.array([0.0, 0.0, 1.0]), (0.032, 0.032, 0.007), bone, "Spine2"))
    return _lock(out)


def build_interdictor(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    lzm = w2._lzm()
    px = f"bdt_{s}_hero_interdictor"
    p_lac = P("lf_lac", 0.03, [B("top", 0.0, 0.08, "solid", "lf_reed"), B("bottom", 0.0, 0.08, "solid", "lf_oxblood")],
              [PN(0.0, 1.0, "lzn_shang_lam", "lf_reed", "lf_lac", 0.16)], fabric="armor.lamellar.urushi")
    p_bone = P("lf_bone", 0.04, [B("top", 0.0, 0.06, "solid", "lf_oxblood")], [PN(0.0, 1.0, "lzn_leiwen", "lf_reed", "lf_bone", 0.22)],
               fabric="armor.osteoderm.scute")
    p_bone_plain = P("lf_bone", 0.03, fabric="armor.osteoderm.scute")
    p_reed = P("lf_reed", 0.06, [B("top", 0.0, 0.08, "solid", "lf_lac"), B("bottom", 0.0, 0.08, "solid", "lf_oxblood")],
               [PN(0.0, 1.0, "lzn_glyph_band_b", "lf_lac", "lf_reed", 0.22)], fabric="straw.reed.plaited")
    p_gorget = P("lf_bronze", 0.03, [B("bottom", 0.0, 0.10, "lzn_leiwen", "lf_verdigris", "lf_bronze", 0.18), B("top", 0.0, 0.05, "solid", "lf_verdigris")],
                 [PN(0.0, 1.0, "lzn_leiwen", "lf_verdigris", "lf_bronze", 0.14)], fabric="metal.bronze")
    p_verd = P("lf_verdigris", 0.04, [B("top", 0.0, 0.08, "solid", "lf_bronze")], [PN(0.0, 1.0, "lzn_leiwen", "lf_bronze", "lf_verdigris", 0.20)],
               fabric="metal.bronze.verdigris")
    p_bronze = P("lf_bronze", 0.03, fabric="metal.bronze")
    p_ox = P("lf_oxblood", 0.03, [B("top", 0.0, 0.08, "solid", "lf_bronze")], fabric="armor.lamellar.urushi")
    items: List[Dict[str, Any]] = []

    # the Interpreter's casque: black lacquer on a verdigris brow, a tall bone crest swept back
    casque = lzm._saurian_cranial_band(f"{px}_casque", p_verd, f_bot=0.64, f_top=0.86, ease=0.021, flare=0.012)
    crest = lzm.crest(f"{px}_crest", 0.105, p_bone, rows=6, cols=17, sweep=0.075, a0=-0.60, a1=1.55, thick=0.010, host_part=casque)
    items.append(_liz(f"{px}_casque", "the Interdictor's Verdigris Casque & Bone Crest", "head", [casque, crest]))

    # signature (2K): the gorget, its leiwen band one tooth short; oxblood cross-bands, the oracle bone face down
    col = lzm._dorsal_open_collar(f"{px}_gorget", p_gorget, drop=0.118, ease=0.025, rows=11)
    bl = lzm._proud_liz_band(f"{px}_bl", p_ox, host_parts=[col], high=math.pi * 0.45, width=0.050)
    br = lzm._proud_liz_band(f"{px}_br", p_ox, host_parts=[col, bl], high=-math.pi * 0.45, width=0.050, clearance=0.011)
    wb = lzm._proud_liz_belt(f"{px}_wb", core.WAIST - 0.022, core.WAIST + 0.025, p_lac, [bl, br])
    teeth = gorget_teeth(f"{px}_leiwen", col, lzm, P("lf_bronze", 0.02, [], [PN(0.0, 1.0, "lzn_leiwen", "lf_verdigris", "lf_bronze", 0.20)],
                                                       fabric="metal.bronze"))
    assert len(teeth) == GORGET_TEETH - 1, f"gorget teeth {len(teeth)}"
    items.append(_liz(f"{px}_gorget", "the Interdictor's Bronze Gorget (the Leiwen Band's Seventh Tooth Missing) & the Oracle Bone", "torso",
                      [col, bl, br, wb] + teeth + w2.oracle_bone_face_down(f"{px}_mark", br, lzm), sig=True))

    items.append(_liz(f"{px}_cuffs", "the Interdictor's Verdigris & Bone Oracle Cuffs", "gloves",
                      lzm._claw_cuffs(f"{px}_cuff", p_verd, boss_paint=p_bone_plain, f0=0.40, f1=0.91, pattern="lizardmen/leiwen")))
    items.append(_liz(f"{px}_apron", "the Interdictor's Black-Lacquer & Reed Split Apron, Bone Plaque", "legs",
                      lzm._tail_safe_kilt(f"{px}_kilt", p_lac, p_reed, core.KNEE + 0.03, flare=0.085, front_plaque_paint=p_bone_plain,
                                          pat_kilt="lizardmen/leiwen")))
    items.append(_liz(f"{px}_sandals", "the Interdictor's Bone-Ringed Sandals", "feet", sandal(f"{px}_snd", p_reed, p_bone_plain, guard=True, laces=3)))
    pad, pm = lzm._dorsal_pad(f"{px}_pad", p_reed, size=(0.16, 0.042, 0.20))
    items.append(_liz(f"{px}_steelyard", "the Interdictor's Bronze Steelyard & Bone Pans", "back",
                      lzm._lock_dorsal([*pad, *weighing_beam(f"{px}_beam", pm, p_bronze, p_bone_plain)])))
    out = hero_outfit("BF-13", HEROES["boss_recurrent_interdictor_bf13"][2],
                      {"head": f"{px}_casque", "torso": f"{px}_gorget", "gloves": f"{px}_cuffs", "legs": f"{px}_apron",
                       "feet": f"{px}_sandals", "back": f"{px}_steelyard"},
                      leader_hold("BF-13"), {"body_from": "lizardmen", "incarnation_seeds": list(INCARNATION_SEEDS), "beard": None})
    return items, {"boss_recurrent_interdictor_bf13": out}


# =================================================================================================================
# the Ostler (BF-14): by day Mungo's respected stablemaster; by night the Ifrilen's rider. One face, two outfits
# =================================================================================================================
def _ostler_turban(px: str, cloth: Any, wrap: Any, jewel: Any, label: str) -> Dict[str, Any]:
    trb = turban(f"{px}_turban", cloth, wrap_paint=wrap, jewel_paint=jewel, f0=0.60, f1=1.06, bulge=0.024, ease=0.020)
    return HERO(f"{px}_turban", label, "head", list(trb) if isinstance(trb, list) else [trb], covers_hair=True)


def build_ostler_stable(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_ostler_day"
    p_robe = P("hb_stable_wool", 0.06, [B("bottom", 0.0, 0.04, "solid", "if_indigo"), B("bottom", 0.055, 0.065, "solid", "if_indigo")],
               fabric="cloth.wool.fulled")
    p_apron = P("hb_stable_hide", 0.05, [B("bottom", 0.0, 0.03, "solid", "if_black")], fabric="leather.buckskin")
    p_black = P("if_black", 0.04, fabric="leather.polished")
    p_tin = P("if_tin", 0.03, fabric="metal.bronze")
    p_indigo = P("if_indigo", 0.05, [B("bottom", 0.0, 0.02, "solid", "if_tin")], fabric="cloth.weave.plain")
    items: List[Dict[str, Any]] = []

    items.append(_ostler_turban(px, P("hb_stable_wool", 0.05, fabric="cloth.weave.plain"), p_indigo, p_tin,
                                "the Ostler's Undyed Turban & Indigo Wrap (as Mungo Knows Him)"))

    # signature (2K): the stablemaster's long undyed robe, the hide stable apron and the court's keys at the hip
    tr, slv = ob.tunic(f"{px}", p_robe, hem="knee")
    apron = ob.torso_tube(f"{px}_apron", core.CHEST - 0.02, core.KNEE + 0.04, 0.034, p_apron, n=40, rows=16,
                          hang_from=core.WAIST - 0.02, flare=0.05, arc=(0.64 * math.pi, 1.36 * math.pi))
    sash = lib.proud_collar_shawl(f"{px}_shawl", 0.118, p_indigo, [tr, apron], drop=0.088)
    bl = ob.belt(f"{px}_belt", p_black, [tr, apron])
    c, n, side, up = w2.chest_mark_axes([apron, bl], chest_front(core.WAIST - 0.06, 0.03, x=0.10))
    keys = [lib.capped_tube(f"{px}_keyring", [c + n * 0.004 + up * 0.012 + side * dx for dx in (-0.012, 0.0, 0.012)], 0.0022, 0.0022, p_tin, n=6,
                            rigid_joint="Spine2")]
    for k, dx in enumerate((-0.010, 0.0, 0.010)):
        keys.append(ob.seated_blob(f"{px}_key{k}", c + n * 0.004 + side * dx - up * (0.014 + 0.004 * k), n, (0.004, 0.003, 0.018), p_tin, "Spine2"))
    for o in keys:
        o.no_conform = True
    torso = HERO(f"{px}_robe", "the Ostler's Undyed Stablemaster's Robe, Hide Stable Apron & the Caravanserai Keys", "torso",
                 [tr, slv, apron, sash, bl] + keys, sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_work_gloves", "the Ostler's Worn Buckskin Stable Gloves", "gloves",
                      full_gloves(f"{px}_glv", p_apron, p_black, f0=0.66, ease=0.011)))
    legs, feet = w2.legs_boots(px, P("hb_stable_wool", 0.06, [B("bottom", 0.0, 0.03, "solid", "if_indigo")], fabric="cloth.wool.fulled"),
                               p_black, p_apron, p_indigo, top=0.30)
    items.append(HERO(f"{px}_trousers", "the Ostler's Undyed Wool Trousers", "legs", legs, legged=True))
    items.append(HERO(f"{px}_yard_boots", "the Ostler's Low Yard Boots", "feet", feet))
    pk, oc = ob.pack(f"{px}_pack", torso, p_black, p_robe)
    items.append(HERO(f"{px}_halters", "the Ostler's Halter Coils & Saddle Blanket", "back",
                      ob.lock_back(pk + [ob.bedroll(f"{px}_blanket", oc, P("if_indigo", 0.05, [], [PN(0.0, 1.0, "ob_tocapu", "if_tin", "if_indigo", 0.14)],
                                                                                 fabric="cloth.wool.fulled")),
                                         ob.coil(f"{px}_halter", oc, P("if_hide", 0.04, fabric="straw.plaited"))])))
    hold = leader_hold("BF-14")
    day_hold = {"R": hold["R"]} if "R" in hold else {}   # the red scale stays hidden in Mungo: the goad alone
    out = hero_outfit("BF-14", HEROES["boss_ostler_bf14"][2],
                      {"head": f"{px}_turban", "torso": f"{px}_robe", "gloves": f"{px}_work_gloves", "legs": f"{px}_trousers",
                       "feet": f"{px}_yard_boots", "back": f"{px}_halters"}, day_hold, dict(OSTLER_FACE))
    return items, {"boss_ostler_bf14": out}


def build_ostler_night(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_ostler_night"
    p_frill = P("if_crimson", 0.04, [B("bottom", 0.0, 0.03, "solid", "if_crimson_dk"), B("bottom", 0.10, 0.125, "solid", "if_crimson_dk"),
                                      B("bottom", 0.20, 0.225, "solid", "if_crimson_dk"), B("top", 0.08, 0.11, "ob_tocapu", "if_tin", "if_indigo", 0.10)],
                fabric="leather.polished")
    p_coat = P("if_crimson", 0.04, [B("bottom", 0.0, 0.03, "solid", "if_crimson_dk"), B("bottom", 0.07, 0.09, "solid", "if_crimson_dk"),
                                     B("bottom", 0.14, 0.16, "solid", "if_crimson_dk"), B("bottom", 0.21, 0.23, "solid", "if_crimson_dk")],
               fabric="leather.polished")
    p_lam = P("if_crimson", 0.03, [B("bottom", 0.0, 0.03, "solid", "if_crimson_dk")], [PN(0.0, 1.0, "lamellar_scale", "if_crimson_dk", "if_crimson", 0.10)],
              fabric="armor.lamellar.urushi")
    p_veil = P("if_indigo", 0.04, [B("bottom", 0.0, 0.03, "solid", "if_tin")], [PN(0.0, 1.0, "ob_tinmirror", "if_tin", "if_indigo", 0.14)],
               fabric="cloth.wool.fulled")
    p_wool = P("if_wool", 0.06, [B("bottom", 0.0, 0.04, "solid", "if_indigo")], fabric="cloth.wool.fulled")
    p_black = P("if_black", 0.04, fabric="leather.polished")
    p_hide = P("if_hide", 0.05, [B("bottom", 0.0, 0.03, "solid", "if_crimson")], fabric="leather.buckskin")
    items: List[Dict[str, Any]] = []

    items.append(_ostler_turban(px, P("if_indigo", 0.05, fabric="cloth.weave.plain"), P("if_crimson", 0.04, fabric="cloth.weave.plain"),
                                P("if_crimson", 0.02, fabric="armor.scale.squamata"), "the Ostler's Indigo Night Turban, Red-Scale Jewel"))

    # signature (2K): the great frilled coat in crimson abyss-lac, lacquer lamellar, the veil pulled down to a mantle
    # (unmasked), the great red scale at the breast
    tr, slv = ob.tunic(f"{px}", p_frill, hem="thigh")
    coat = shk.open_split_coat(f"{px}_coat", core.WAIST + 0.02, core.KNEE - 0.04, 0.048, p_coat, front_gap_rad=0.50, flare_bot=0.085)
    lam = ob.chest_plate(f"{px}_lam", tr, p_lam, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    veil = lib.proud_collar_shawl(f"{px}_veil_down", 0.124, p_veil, [tr, lam], drop=0.100)
    bl = ob.belt(f"{px}_belt", p_black, [tr, lam, coat])
    torso = HERO(f"{px}_frill_coat", "the Ostler Unmasked: Crimson Abyss-Lac Frilled Coat, the Veil Pulled Down & the Great Red Scale", "torso",
                 [tr, slv, coat, lam, veil, bl] + w2.red_scale(f"{px}_mark", [lam], chest_front(core.CHEST - 0.02, 0.03, x=0.0), scale=1.7), sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_lac_gloves", "the Ostler's Crimson-Lacquered Riding Gloves", "gloves",
                      full_gloves(f"{px}_glv", P("if_crimson", 0.03, fabric="leather.polished"), p_black, f0=0.58, ease=0.013)))
    legs, feet = w2.legs_boots(px, p_wool, p_black, p_hide, P("if_crimson", 0.03, fabric="leather.polished"), top=0.44, ease_top=0.020)
    items.append(HERO(f"{px}_breeches", "the Ostler's Undyed Wool Riding Breeches", "legs", legs, legged=True))
    items.append(HERO(f"{px}_riding_boots", "the Ostler's Crimson-Cuffed Riding Boots", "feet", feet))
    items.append(HERO(f"{px}_cloak", "the Ostler's Indigo Night Cloak, Tin-Mirror Hem", "back",
                      ob.lock_back(ob.cape_over(f"{px}_ck", torso, P("if_indigo", 0.05, [B("bottom", 0.0, 0.07, "ob_tinmirror", "if_tin", "if_indigo", 0.10)],
                                                                       fabric="cloth.wool.fulled")))))
    out = hero_outfit("BF-14", HEROES["boss_ostler_night_bf14"][2],
                      {"head": f"{px}_turban", "torso": f"{px}_frill_coat", "gloves": f"{px}_lac_gloves", "legs": f"{px}_breeches",
                       "feet": f"{px}_riding_boots", "back": f"{px}_cloak"}, leader_hold("BF-14"), dict(OSTLER_FACE))
    return items, {"boss_ostler_night_bf14": out}


# =================================================================================================================
# Ashkara, the One-Queen (BF-17): a Field-Queen whose Hearth-Queen twin the Eternians killed on the Farport coast
# =================================================================================================================
def broken_twin_spear(name: str, oc: np.ndarray, shaft: Any, blade: Any) -> List[Any]:
    """Her twin's crescent spear carried on the back, the shaft snapped in two and lashed, the blade at the top."""
    y = float(oc[1]) + 0.042
    p0 = np.array([-0.15, y, float(oc[2]) - 0.30])
    p1 = np.array([0.02, y + 0.004, float(oc[2]) + 0.08])
    p2 = np.array([0.04, y + 0.004, float(oc[2]) + 0.12])
    p3 = np.array([0.13, y + 0.008, float(oc[2]) + 0.42])
    d = (p3 - p2) / np.linalg.norm(p3 - p2)
    sd = np.array([d[2], 0.0, -d[0]])
    out = [lib.capped_tube(f"{name}_lower", [p0, p1], 0.0090, 0.0085, shaft, n=8, rigid_joint="Spine2"),
           lib.capped_tube(f"{name}_upper", [p2, p3], 0.0085, 0.0080, shaft, n=8, rigid_joint="Spine2"),
           lib.capped_tube(f"{name}_lash", [p1 - d * 0.03, p2 + d * 0.03], 0.0125, 0.0125, P("kh_plum", 0.04, fabric="cloth.wool.fulled"), n=8,
                           rigid_joint="Spine2")]
    for k, sx in enumerate((-1.0, 1.0)):   # the crescent: two horns sweeping up from the socket
        out.append(horn(f"{name}_horn{k}", [p3, p3 + sd * sx * 0.045 + d * 0.015, p3 + sd * sx * 0.060 + d * 0.065], 0.010, 0.0015, blade, n=8,
                        rows=7, rigid_joint="Spine2"))
    out.append(horn(f"{name}_tip", [p3, p3 + d * 0.050, p3 + d * 0.100], 0.008, 0.0015, blade, n=8, rows=7, rigid_joint="Spine2"))
    return _lock(out)


def twin_spire_circlet(name: str, paint: Any, ash: Any) -> List[Any]:
    """The One-Queen's circlet over the veil: two spear-point spires at the brow, the left one snapped (the halved finial)."""
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    band = ob.head_band(f"{name}_band", paint, f0=0.70, f1=0.74, ease=0.036)
    out = [band]
    c = a + (b - a) * 0.74
    fwd = -bk
    for k, sx in enumerate((1.0, -1.0)):
        ang = 0.30 * sx
        dvec = fwd * math.cos(ang) + left * math.sin(ang)
        base = c + dvec * 0.118
        tall = 0.026 if sx > 0 else 0.072        # her left spire snapped short
        out.append(horn(f"{name}_spire{k}", [base, base + up * tall * 0.5 + dvec * 0.004, base + up * tall + dvec * 0.006], 0.0095,
                        0.0075 if sx > 0 else 0.0018, ash if sx > 0 else paint, n=8, rows=6, rigid_joint="Head"))
    return out


def build_ashkara(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_f_hero_ashkara"
    p_veil = P("kh_plum", 0.04, [B("bottom", 0.0, 0.06, "ob_dyad", "hb_yonni_gold", "kh_plum", 0.12)], fabric="cloth.silk.slub")
    p_gold = P("hb_yonni_gold", 0.03, fabric="metal.bronze")
    p_ashm = P("kh_ash", 0.03, fabric="metal.bronze.verdigris")
    p_tunic = P("kh_plum", 0.04, [B("bottom", 0.0, 0.06, "ob_sister_kilim", "hb_yonni_gold", "kh_plum", 0.12)], fabric="cloth.silk.slub")
    p_own = P("kh_plum", 0.03, [B("bottom", 0.0, 0.03, "solid", "hb_yonni_gold")], [PN(0.0, 1.0, "ob_dyad", "hb_yonni_gold", "kh_plum", 0.10)],
              fabric="armor.scale.squamata")
    p_twin = P("kh_ash", 0.03, [B("bottom", 0.0, 0.03, "solid", "kh_slate")], [PN(0.0, 1.0, "ob_dyad", "kh_slate", "kh_ash", 0.10)],
               fabric="armor.scale.squamata")
    p_slate = P("kh_slate", 0.05, [B("bottom", 0.0, 0.03, "solid", "kh_soot")], fabric="cloth.wool.fulled")
    p_leather = P("kh_soot", 0.04, fabric="leather.polished")
    items: List[Dict[str, Any]] = []

    items.append(HERO(f"{px}_circlet", "Ashkara's Plum Veil & Twin-Spire Circlet (the Left Spire Snapped)", "head",
                      [ob.hood_up(f"{px}_veil", p_veil, open_front=0.92, low=-0.12)] + twin_spire_circlet(f"{px}_crown", p_gold, p_ashm),
                      covers_hair=True))

    # signature (2K): the halved regalia: the scale cut down the middle, her half plum and gold, her twin's ash and
    # slate; a gold-and-ash mantle; the halved finial large at the seam
    tr, slv = ob.tunic(f"{px}", p_tunic, hem="knee")
    own = ob.chest_plate(f"{px}_own", tr, p_own, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(1.00 * math.pi, 1.78 * math.pi), clearance=0.0105)
    twin = ob.chest_plate(f"{px}_twin", tr, p_twin, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.00 * math.pi), clearance=0.0105)
    mant = lib.proud_collar_shawl(f"{px}_mantle", 0.120, P("hb_yonni_gold", 0.04, [B("bottom", 0.0, 0.03, "solid", "kh_ash")], fabric="cloth.silk.slub"),
                                  [tr, own, twin], drop=0.094)
    bl = ob.belt(f"{px}_belt", p_leather, [tr, own, twin])
    torso = HERO(f"{px}_halved_regalia", "Ashkara's Halved Regalia: Her Half Plum and Gold, Her Twin's Ash, the Halved Finial", "torso",
                 [tr, slv, own, twin, mant, bl] + w2.halved_finial(f"{px}_mark", [own, twin], chest_front(core.CHEST - 0.01, 0.03, x=0.0), scale=1.7),
                 sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_gloves", "Ashkara's Slate Wraps, Gold Cuff and Ash Cuff", "gloves",
                      full_gloves(f"{px}_glv", p_slate, p_gold, f0=0.60, ease=0.012)))
    legs, feet = w2.legs_boots(px, p_slate, p_leather, p_leather, P("kh_plum", 0.04, fabric="cloth.wool.fulled"), top=0.40)
    items.append(HERO(f"{px}_trousers", "Ashkara's Slate Wool Trousers", "legs", legs, legged=True))
    items.append(HERO(f"{px}_boots", "Ashkara's Sooted Plum-Cuffed Boots", "feet", feet))
    pk, oc = ob.pack(f"{px}_pack", torso, p_leather, p_slate)
    items.append(HERO(f"{px}_twin_spear", "Ashkara's Twin's Crescent Spear, Snapped and Lashed", "back",
                      ob.lock_back(pk + broken_twin_spear(f"{px}_spear", oc, P("kh_soot", 0.04, fabric="wood.timber"), p_ashm))))
    face = {"ancestry": {"asian": 0.62, "caucasian": 0.32, "african": 0.06}, "skin": ["#cda07b"], "hair": "hair_f1_02_single_back_braid",
            "hair_colors": ["#151110"], "eye_colors": ["#3a2a1e"],
            "morph": {"age": 0.42, "muscle": 0.74, "weight": 0.24, "proportions": 0.55}}
    out = hero_outfit("BF-17", HEROES["boss_ashkara_bf17"][2],
                      {"head": f"{px}_circlet", "torso": f"{px}_halved_regalia", "gloves": f"{px}_gloves", "legs": f"{px}_trousers",
                       "feet": f"{px}_boots", "back": f"{px}_twin_spear"}, leader_hold("BF-17"), face)
    return items, {"boss_ashkara_bf17": out}


BUILDERS: Dict[str, Callable[[str], Tuple[List[Dict[str, Any]], Dict[str, Any]]]] = {
    "boss_recurrent_interdictor_bf13": build_interdictor,
    "boss_ostler_bf14": build_ostler_stable,
    "boss_ostler_night_bf14": build_ostler_night,
    "boss_ashkara_bf17": build_ashkara,
}


def _worker(job: Tuple[str, str]):
    tid, s = job
    with ob.scope():
        set_body("mpfb_male" if s == "m" else "mpfb_female")
        if BUILDERS[tid] is build_interdictor:
            with w2._lzm().lizardmen_motif_scope():
                return BUILDERS[tid](s)
        return BUILDERS[tid](s)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--only", nargs="*", default=None)
    opt = ap.parse_args(argv)
    t0 = time.perf_counter()
    tids = [t for t in HEROES if not opt.only or t in opt.only]
    jobs = [(t, s) for t in tids for s in HEROES[t][1]]
    res: Dict[Tuple[str, str], Any] = {}
    with ProcessPoolExecutor(max_workers=opt.workers) as ex:
        futs = {ex.submit(_worker, j): j for j in jobs}
        for fu, j in futs.items():
            res[j] = fu.result()
    for (tid, s), r in res.items():   # W3a's audit reads its own table, one sex per tier: give it each build in turn
        w3a.HEROES[tid] = (HEROES[tid][0], s, HEROES[tid][2])
        w3a.audit({tid: r})
        o = r[1][tid]
        if o.get("body_from") != "lizardmen":
            assert all(k in (o.get("morph") or {}) for k in ("age", "muscle", "weight", "proportions")), f"{tid}: morph keys"
    items = {"m": [], "f": []}
    patches = []
    for tid in tids:
        code, sexes, label = HEROES[tid]
        pt = {"people_id": "bandits", "tier_id": tid, "share": 0.0, "label": label}
        for s in sexes:
            it, outs = res[(tid, s)]
            items[s] += it
            pt["male" if s == "m" else "female"] = outs[tid]
        patches.append(pt)
    gnat.write_culture_manifest(culture_id="bandits", people_entry=None, male_items=items["m"], female_items=items["f"],
                                props_list=[], elapsed_sec=time.perf_counter() - t0,
                                manifest_stem="z_outlaw_w3c_heroes", tier_patches=patches)
    return 0


if __name__ == "__main__":
    sys.exit(main())
