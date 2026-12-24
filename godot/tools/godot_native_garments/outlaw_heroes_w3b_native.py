#!/usr/bin/env python3
"""W3 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, second batch: five band leaders at the hero bar (plan 2.2), on
W3a's rules (outlaw_heroes_w3a_native.py): one sex, the owner's answer to question 6 where the lore left it open; a
fixed face; a signature silhouette; 2K albedo and normal (1K ORM) on the signature piece, 1K elsewhere.

  boss_skein_cutter_bf04     Skein-Cutter (m), BF-04 Red-Chalk Reivers     signature: the captain's harness, the disc down
  boss_black_annis_bf08      Black Annis Twa-Horn (f), bigun t'Wildcat     signature: the earned aurochs-horn helm
  boss_aurel_stele_bf16      Aurel Stele, Lord Verdigris (m), BF-16        signature: struck regalia gone verdigris
  boss_kapitan_manua_pf02    Kapitan Manuʻa (m), PF-02 Tei Lete            signature: the royal drua pilot's cuirass
  boss_torva_lut_hand_pf07   Torva Lut-Hand, the Oar-King (f), PF-07       signature: the Oar-King's scale and the flag

Aurel is a True Heir: the face carries `skin_metallic` (KCharFigure._is_true_heir), as the Eternian heirs' outfits do.
Holds are the props session's hero props (the registry's `hold`), `hold_fallback` if one is missing. Black Annis holds
her lochaber axe one-handed with the aurochs horn in the left: the axe's `support` grip only engages on a hold with
`"both": true`. Writes only `bdt_*` pieces and `out/z_outlaw_w3b_heroes_manifest.json` (apply with
patch_native_overlay.py).

  python godot/tools/godot_native_garments/outlaw_heroes_w3b_native.py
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
from garments.core import Part, set_body, chest_front  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.headgear import brim, horn  # noqa: E402
from garments.types.limbs import full_gloves  # noqa: E402
from garments.types.footwear import sandal  # noqa: E402

HERO = w3a.HERO
hero_outfit = w3a.hero_outfit
leader_hold = w3a.leader_hold

ob.OUT_HEX.update({
    "hb_aurochs": "#d8c8a4",     # Black Annis's aurochs horn, smoke-yellowed at the base
    "hb_aurochs_dk": "#3a2e22",
    "hb_heir_copper": "#c48f5a", # Aurel's True Heir skin (the Eternian heirs' copper)
    "hb_heir_hair": "#4b6f5f",   # his hair gone the colour of his regalia
    "hb_pilot_red": "#c02a22",   # the royal drua fleet's lacquer, brighter than the band's
    "hb_cowrie": "#efe6cf",
})

HEROES: Dict[str, Tuple[str, str, str]] = {
    "boss_skein_cutter_bf04": ("BF-04", "m", "Skein-Cutter · Captain of the BF-04 Red-Chalk Reivers"),
    "boss_black_annis_bf08": ("BF-08", "f", "Black Annis Twa-Horn · Bigun t'Wildcat of the BF-08 Fellbands"),
    "boss_aurel_stele_bf16": ("BF-16", "m", "Aurel Stele, Lord Verdigris · the Struck Heir of the BF-16 Fourth Dynasty"),
    "boss_kapitan_manua_pf02": ("PF-02", "m", "Kapitan Manuʻa · Pilot of PF-02 Tei Lete"),
    "boss_torva_lut_hand_pf07": ("PF-07", "f", "Torva Lut-Hand, the Oar-King · PF-07 Lake Reavers"),
}


def _lock(parts: List[Any]) -> List[Any]:
    for o in parts:
        o.no_conform = True
        o.role = "drape"
        o.rigid_joint = "Spine2"
    return parts


def inverted_pennant(name: str, oc: np.ndarray, paint: Any, pole_paint: Any, x: float = 0.06) -> List[Any]:
    """A back-staff with the clan pennant hung upside down: narrow at the crossarm, wide and square at the foot."""
    y0 = float(oc[1]) + 0.040
    z_lo, z_hi = float(oc[2]) - 0.10, float(oc[2]) + 0.56
    mast = lib.capped_tube(f"{name}_mast", [np.array([x, y0, z_lo]), np.array([x, y0 + 0.012, z_hi])], 0.0085, 0.0075, pole_paint, n=8,
                           rigid_joint="Spine2")
    arm = lib.capped_tube(f"{name}_arm", [np.array([x, y0 + 0.012, z_hi - 0.01]), np.array([x - 0.15, y0 + 0.012, z_hi - 0.01])], 0.0060, 0.0060,
                          pole_paint, n=8, rigid_joint="Spine2")
    R, C = 10, 7
    Q = np.zeros((R, C, 3))
    for i in range(R):
        v = i / (R - 1.0)
        z = z_hi - 0.02 - 0.34 * v
        w = 0.035 + 0.11 * v               # the point up at the crossarm, the broad foot down: the pennant inverted
        for j in range(C):
            u = j / (C - 1.0)
            flutter = 0.006 * math.sin(v * math.pi) * math.sin(u * math.pi)
            Q[i, j] = [x - 0.008 - w * u, y0 + 0.016 + flutter, z]
    flag = Part(f"{name}_flag", Q, False, ["body"] * R, paint, rigid_joint="Spine2", role="drape")
    return _lock([mast, arm, flag])


def stick_chart(name: str, oc: np.ndarray, cane: Any, cowrie: Any, black: Any) -> List[Any]:
    """A Kautoan stick chart worn flat on the back: a split-cane frame, the swells as bent canes, cowries tied on for isles
    and one black shell for a drowned wreck."""
    y = float(oc[1]) + 0.044
    cx, cz = float(oc[0]), float(oc[2]) + 0.02
    hw, hh = 0.13, 0.15
    out = []
    corners = [(-hw, -hh), (hw, -hh), (hw, hh), (-hw, hh), (-hw, -hh)]
    for k in range(4):
        (x0, z0), (x1, z1) = corners[k], corners[k + 1]
        out.append(lib.capped_tube(f"{name}_frame{k}", [np.array([cx + x0, y, cz + z0]), np.array([cx + x1, y, cz + z1])], 0.0040, 0.0040, cane, n=6,
                                   rigid_joint="Spine2"))
    swell_zf = (-0.55, 0.0, 0.55)

    def on_swell(k: int, t: float) -> np.ndarray:
        return np.array([cx - hw + 2.0 * hw * t, y + 0.002, cz + hh * swell_zf[k] + 0.03 * math.sin(t * math.pi) * (1 if k % 2 else -1)])

    for k in range(3):  # the swells, bowed
        out.append(lib.capped_tube(f"{name}_swell{k}", [on_swell(k, t) for t in np.linspace(0.0, 1.0, 7)], 0.0030, 0.0030, cane, n=6,
                                   rigid_joint="Spine2"))
    out.append(lib.capped_tube(f"{name}_diag", [np.array([cx - hw, y + 0.004, cz - hh]), np.array([cx + hw, y + 0.004, cz + hh])], 0.0028, 0.0028, cane,
                               n=6, rigid_joint="Spine2"))
    n_out = np.array([0.0, 1.0, 0.0])
    # the isles and the wreck, tied onto the swells where they cross
    for k, (sw, t, p) in enumerate(((2, 0.22, cowrie), (2, 0.70, cowrie), (1, 0.55, cowrie), (0, 0.30, cowrie), (0, 0.82, black))):
        out.append(ob.seated_blob(f"{name}_shell{k}", on_swell(sw, t) + np.array([0.0, 0.006, 0.0]), n_out, (0.012, 0.007, 0.016), p, "Spine2"))
    return _lock(out)


def snapped_crown(name: str, paint: Any) -> List[Any]:
    """Aurel's struck crown: a verdigris circlet and its points, the middle one snapped off where the register struck him."""
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    band = ob.head_band(f"{name}_band", paint, f0=0.70, f1=0.77, ease=0.014)
    out = [band]
    fwd = -bk
    c = a + (b - a) * 0.77
    for k, ang in enumerate((-0.80, -0.40, 0.0, 0.40, 0.80)):
        d = fwd * math.cos(ang) + left * math.sin(ang)
        base = c + d * 0.090
        tall = 0.018 if k == 2 else 0.050      # the snapped point
        tip = base + up * tall + d * 0.006
        out.append(horn(f"{name}_pt{k}", [base, base + up * tall * 0.5 + d * 0.004, tip], 0.0085, 0.0070 if k == 2 else 0.0018, paint,
                        n=8, rows=6, rigid_joint="Head"))
    return out


# =================================================================================================================
# Skein-Cutter (BF-04): a Free-Clan captain's harness; the company pennant worn upside down (the employer's debt
# unpaid), the disc face-down at the breast and the shoulder, red chalk on the hands
# =================================================================================================================
def build_skein_cutter(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_skein"
    p_smoke = P("rv_smoke", 0.06, [B("bottom", 0.0, 0.05, "solid", "rv_raddle"), B("bottom", 0.075, 0.095, "solid", "rv_raddle")],
                [PN(0.40, 0.60, "ob_tartan", "rv_smoke_dk", "rv_smoke", 0.30)], fabric="cloth.wool.fulled")
    p_brig = P("rv_oxblood", 0.04, [B("bottom", 0.0, 0.03, "solid", "rv_raddle")], [PN(0.0, 1.0, "lamellar_scale", "rv_bronze", "rv_oxblood", 0.06)],
               fabric="leather.cuir_bouilli")
    p_leather = P("rv_leather", 0.04, fabric="leather.polished")
    p_raddle = P("rv_raddle", 0.05, fabric="cloth.wool.fulled")
    p_bronze = P("rv_bronze", 0.03, fabric="metal.bronze")
    p_chalk = P("rv_oatmeal", 0.04, [B("bottom", 0.0, 0.08, "solid", "rv_raddle")], fabric="leather.buckskin")
    items: List[Dict[str, Any]] = []

    items.append(HERO(f"{px}_captain_helm", "Skein-Cutter's Crested Bronze Captain's Helm & Raddle Band", "head",
                      [ob.helm(f"{px}_helm", P("rv_bronze", 0.03, [B("bottom", 0.0, 0.03, "solid", "rv_bronze_dk")], fabric="metal.bronze"), comb=0.007),
                       ob.head_band(f"{px}_helm_band", p_raddle, f0=0.70, f1=0.77, ease=0.030)], covers_hair=True))

    # signature (2K): the captain's harness: oxblood brigandine on smoked wool, the raddle mantle, the harness straps, the
    # great disc face-down at the breast and the small one at the shoulder
    tr, slv = ob.tunic(f"{px}", p_smoke, hem="thigh")
    brig = ob.chest_plate(f"{px}_brig", tr, p_brig, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    skirt = shk.open_split_coat(f"{px}_skirt", core.WAIST + 0.02, core.KNEE + 0.06, 0.046, p_smoke, front_gap_rad=0.50, flare_bot=0.070)
    shawl = lib.proud_collar_shawl(f"{px}_mantle", 0.124, p_raddle, [tr, brig], drop=0.100)
    harness = lib.proud_sash_baldric(f"{px}_harness", p_leather, [tr, brig], width=0.040)
    bl = ob.belt(f"{px}_belt", p_leather, [tr, brig, skirt, harness])
    shoulder_disc = w2.turned_disc(f"{px}_disc_shoulder", [brig, shawl], r=0.040)
    breast = ob.disc(f"{px}_disc_breast", [brig], chest_front(core.CHEST - 0.03, 0.03, x=0.0), 0.058,
                     P("rv_bronze_dk", 0.03, [B("top", 0.0, 0.012, "solid", "rv_raddle")], fabric="metal.bronze.verdigris"), thick=0.008,
                     boss_paint=P("rv_raddle", 0.02, fabric="leather.cuir_bouilli"), boss_r=0.016)
    torso = HERO(f"{px}_captain_harness", "Skein-Cutter's Captain's Harness: Oxblood Brigandine, Raddle Mantle & the Disc Face-Down", "torso",
                 [tr, slv, brig, skirt, shawl, harness, bl] + shoulder_disc + breast, sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_chalked_gauntlets", "Skein-Cutter's Bronze-Cuffed Gauntlets over Red-Chalked Hands", "gloves",
                      pf.forged_plate_gauntlets(f"{px}_glv", p_bronze, p_chalk, couter=True, f0=0.46)))
    legs, feet = w2.legs_boots(px, P("rv_smoke_dk", 0.06, [B("bottom", 0.0, 0.03, "solid", "rv_raddle")], fabric="cloth.wool.fulled"),
                               p_leather, p_leather, p_raddle, top=0.42)
    items.append(HERO(f"{px}_trews", "Skein-Cutter's Smoked-Wool Trews", "legs", legs, legged=True))
    items.append(HERO(f"{px}_boots", "Skein-Cutter's Raddle-Cuffed Riding Boots", "feet", feet))
    pk, oc = ob.pack(f"{px}_pack", torso, p_leather, P("rv_smoke_dk", 0.06, fabric="cloth.wool.fulled"))
    pennant = inverted_pennant(f"{px}_pennant", oc, P("rv_raddle", 0.05, [], [PN(0.0, 1.0, "ob_tartan", "rv_smoke_dk", "rv_raddle", 0.25)],
                                                       fabric="cloth.wool.fulled"), P("rv_leather", 0.04, fabric="wood.timber"))
    items.append(HERO(f"{px}_pennant_staff", "Skein-Cutter's Company Pennant, Worn Upside Down", "back", ob.lock_back(pk + pennant)))
    face = {"ancestry": {"caucasian": 0.90, "asian": 0.07, "african": 0.03}, "skin": ["#d2a787"], "hair": "hair_s3_01_short_wavy_crop",
            "hair_colors": ["#7a4a2a"], "eye_colors": ["#5a6a52"], "beard": "rehmanpolanski_beard_viking",
            "morph": {"age": 0.48, "muscle": 0.70, "weight": 0.32, "proportions": 0.55}}
    out = hero_outfit("BF-04", HEROES["boss_skein_cutter_bf04"][2],
                      {"head": f"{px}_captain_helm", "torso": f"{px}_captain_harness", "gloves": f"{px}_chalked_gauntlets", "legs": f"{px}_trews",
                       "feet": f"{px}_boots", "back": f"{px}_pennant_staff"},
                      leader_hold("BF-04"), face)
    return items, {"boss_skein_cutter_bf04": out}


# =================================================================================================================
# Black Annis Twa-Horn (BF-08), bigun t'Wildcat: the aurochs-horn helm she earned by Deeds, the notched red Feather,
# whitened hide plates under a muskox mantle
# =================================================================================================================
def build_black_annis(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_f_hero_annis"
    p_hide = P("fg_hide", 0.05, [B("bottom", 0.0, 0.06, "ob_daub", "fg_daub", "fg_hide", 0.12)], fabric="leather.buckskin")
    p_hide_plain = P("fg_hide", 0.05, [B("bottom", 0.0, 0.03, "solid", "fg_soot")], fabric="leather.buckskin")
    p_white = P("fg_white_plate", 0.04, [B("bottom", 0.0, 0.03, "ob_daub", "fg_daub", "fg_white_plate", 0.10)], fabric="armor.lamellar.rawhide")
    p_musk = P("fg_fur", 0.07, [B("bottom", 0.0, 0.04, "solid", "fg_soot")], fabric="fur.muskox")
    p_wool = P("fg_wool", 0.06, [B("bottom", 0.0, 0.04, "solid", "fg_soot")], fabric="cloth.wool.fulled")
    p_leather = P("fg_soot", 0.04, fabric="leather.polished")
    p_horn = P("hb_aurochs", 0.03, [B("top", 0.0, 0.22, "solid", "hb_aurochs_dk")], fabric="armor.lamellar.horn")
    items: List[Dict[str, Any]] = []

    # signature (2K): the earned helm: whitened hide over a bronze-rimmed bowl, the two aurochs horns sweeping out,
    # forward and up, a muskox band, the Feather at the left temple
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    fwd = -bk
    horns = []
    for sx in (-1.0, 1.0):
        b0 = a + (b - a) * 0.84 + left * (sx * 0.072)
        horns.append(horn(f"{px}_horn_{'L' if sx > 0 else 'R'}",
                          [b0, b0 + left * sx * 0.10 + up * 0.01, b0 + left * sx * 0.17 + up * 0.07 + fwd * 0.05, b0 + left * sx * 0.16 + up * 0.15 + fwd * 0.08],
                          0.026, 0.005, p_horn, n=12, rows=12, rigid_joint="Head"))
    feather_base = a + (b - a) * 0.80 + left * 0.085 + bk * 0.02
    feather = [lib.capped_tube(f"{px}_quill", [feather_base, feather_base + up * 0.11 + bk * 0.04], 0.0022, 0.0014,
                               P("fg_bone", 0.02, fabric="leather.buckskin"), n=6, rigid_joint="Head"),
               horn(f"{px}_vane", [feather_base + up * 0.03 + bk * 0.012, feather_base + up * 0.075 + bk * 0.028, feather_base + up * 0.115 + bk * 0.042],
                    0.010, 0.003, P("rv_raddle", 0.03, [B("top", 0.0, 0.05, "solid", "fg_soot")], fabric="leather.buckskin"), n=6, rows=6, rigid_joint="Head")]
    items.append(HERO(f"{px}_twa_horn_helm", "Black Annis's Earned Aurochs-Horn Helm & the Notched Feather", "head",
                      [ob.helm(f"{px}_helm", P("fg_white_plate", 0.03, [B("bottom", 0.0, 0.03, "solid", "rv_bronze")], fabric="armor.lamellar.rawhide"), comb=0.004),
                       ob.head_band(f"{px}_band", p_musk, f0=0.68, f1=0.75, ease=0.034)] + horns + feather, sig=True, covers_hair=True))

    tr, slv = ob.tunic(f"{px}", p_hide, hem="knee")
    plate = ob.chest_plate(f"{px}_plates", tr, p_white, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    fur = lib.proud_collar_shawl(f"{px}_fur", 0.125, p_musk, [tr, plate], drop=0.102)
    bl = ob.belt(f"{px}_belt", p_leather, [tr, plate])
    torso = HERO(f"{px}_bigun_plates", "Black Annis's Whitened Hide Plates, Muskox Collar & Wildcat's Feather", "torso",
                 [tr, slv, plate, fur, bl] + w2.fell_token(f"{px}_tok", "feather", [plate], chest_front(core.CHEST - 0.01, 0.03, x=0.0))
                 + w2.fell_token(f"{px}_tok2", "feather", [plate, fur], ob.shoulder_front("R", dz=-0.02)))
    items.append(torso)
    items.append(HERO(f"{px}_gauntlets", "Black Annis's Whitened Plate Gauntlets & Fur Cuffs", "gloves",
                      pf.forged_plate_gauntlets(f"{px}_glv", p_white, p_hide_plain, couter=True, f0=0.46)))
    legs, feet = w2.legs_boots(px, p_wool, p_hide_plain, p_hide_plain, p_musk, top=0.40)
    items.append(HERO(f"{px}_trews", "Black Annis's Sooted Wool Trews", "legs", legs, legged=True))
    items.append(HERO(f"{px}_brogues", "Black Annis's Fur-Topped Hide Brogues", "feet", feet))
    items.append(HERO(f"{px}_muskox_mantle", "Black Annis's Muskox Mantle", "back", ob.lock_back(ob.cape_over(f"{px}_mt", torso, p_musk))))
    face = {"ancestry": {"caucasian": 0.84, "asian": 0.10, "african": 0.06}, "skin": ["#c99d7c"], "hair": "hair_f1_02_single_back_braid",
            "hair_colors": ["#2e221a"], "eye_colors": ["#3a4a3a"],
            "morph": {"age": 0.44, "muscle": 0.78, "weight": 0.34, "proportions": 0.40}}
    out = hero_outfit("BF-08", HEROES["boss_black_annis_bf08"][2],
                      {"head": f"{px}_twa_horn_helm", "torso": f"{px}_bigun_plates", "gloves": f"{px}_gauntlets", "legs": f"{px}_trews",
                       "feet": f"{px}_brogues", "back": f"{px}_muskox_mantle"},
                      leader_hold("BF-08"), face)
    return items, {"boss_black_annis_bf08": out}


# =================================================================================================================
# Aurel Stele, Lord Verdigris (BF-16): a True Heir struck from the register; his court regalia kept and gone green.
# A copper heir's skin, a snapped verdigris crown, the long robe of state under a fish-scale cuirass of verdigris
# =================================================================================================================
def build_aurel(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_aurel"
    p_court = P("fd_court", 0.04, [B("bottom", 0.0, 0.07, "ob_fishscale", "fd_verdigris", "fd_court_dk", 0.12), B("top", 0.10, 0.13, "solid", "fd_lime")],
                fabric="cloth.silk.slub")
    p_robe = P("fd_court_dk", 0.04, [B("bottom", 0.0, 0.05, "ob_fishscale", "fd_verdigris", "fd_court_dk", 0.10), B("bottom", 0.05, 0.058, "solid", "fd_bronze")],
               fabric="cloth.silk.slub")
    p_vg = P("fd_verdigris", 0.03, [B("bottom", 0.0, 0.03, "solid", "fd_bronze")], fabric="metal.bronze.verdigris")
    p_scale = P("fd_verdigris", 0.03, [B("bottom", 0.0, 0.03, "solid", "fd_bronze")], [PN(0.0, 1.0, "ob_fishscale", "fd_bronze", "fd_verdigris", 0.10)],
                fabric="armor.scale.squamata")
    p_ink = P("fd_ink", 0.04, fabric="leather.polished")
    p_wax = P("fd_wax", 0.04, fabric="straw.plaited")
    items: List[Dict[str, Any]] = []

    items.append(HERO(f"{px}_struck_crown", "Aurel Stele's Struck Verdigris Crown (the Middle Point Snapped)", "head", snapped_crown(f"{px}_crown", p_vg)))

    # signature (2K): the regalia of state gone verdigris: the robe to the shin, the fish-scale cuirass, the lime collar,
    # the seal cords, the great plaque of the Court of Torque
    tr, slv = ob.tunic(f"{px}", p_court, hem="thigh")
    robe = shk.open_split_coat(f"{px}_robe", core.WAIST + 0.02, core.KNEE - 0.06, 0.050, p_robe, front_gap_rad=0.55, flare_bot=0.090)
    sc = ob.chest_plate(f"{px}_scale", tr, p_scale, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.20 * math.pi, 1.80 * math.pi), clearance=0.0105)
    collar = lib.proud_collar_shawl(f"{px}_collar", 0.120, P("fd_lime", 0.04, [B("bottom", 0.0, 0.02, "solid", "fd_verdigris")], fabric="cloth.silk.slub"),
                                    [tr, sc], drop=0.092)
    cords = lib.proud_sash_baldric(f"{px}_cords", p_wax, [tr, sc], width=0.030)
    bl = ob.belt(f"{px}_belt", p_ink, [tr, sc, robe, cords])
    torso = HERO(f"{px}_verdigris_regalia", "Aurel Stele's Regalia Gone Verdigris: Robe of State, Fish-Scale Cuirass & the Plaque of Torque", "torso",
                 [tr, slv, robe, sc, collar, cords, bl] + w2.verdigris_plaque(f"{px}_plaque", [sc], chest_front(core.CHEST - 0.02, 0.03, x=0.0), r=0.052),
                 sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_court_gloves", "Aurel Stele's Verdigris-Cuffed Court Gloves", "gloves",
                      full_gloves(f"{px}_glv", p_vg, P("fd_lime", 0.04, [B("bottom", 0.0, 0.03, "solid", "fd_ink")], fabric="leather.buckskin"), f0=0.56,
                                  ease=0.012)))
    legs, feet = w2.legs_boots(px, P("fd_court_dk", 0.05, [B("bottom", 0.0, 0.03, "solid", "fd_verdigris")], fabric="cloth.silk.slub"),
                               p_ink, p_ink, p_vg, top=0.40)
    items.append(HERO(f"{px}_trousers", "Aurel Stele's Dulled Court Trousers", "legs", legs, legged=True))
    items.append(HERO(f"{px}_boots", "Aurel Stele's Verdigris-Cuffed Court Boots", "feet", feet))
    items.append(HERO(f"{px}_state_cape", "Aurel Stele's Cape of State, Fish-Scale Hem", "back",
                      ob.lock_back(ob.cape_over(f"{px}_ck", torso, P("fd_court_dk", 0.05, [B("bottom", 0.0, 0.07, "ob_fishscale", "fd_verdigris", "fd_court_dk", 0.10)],
                                                                       fabric="cloth.silk.slub")))))
    face = {"ancestry": {"caucasian": 0.70, "asian": 0.22, "african": 0.08}, "skin": ["#c48f5a"], "skin_metallic": 0.78,
            "hair": "hair_s4_01_feathered_caesar_crop", "hair_colors": ["#4b6f5f"], "eye_colors": ["#2f5c4c"], "beard": None,
            "morph": {"age": 0.52, "muscle": 0.48, "weight": 0.22, "proportions": 0.66}}
    out = hero_outfit("BF-16", HEROES["boss_aurel_stele_bf16"][2],
                      {"head": f"{px}_struck_crown", "torso": f"{px}_verdigris_regalia", "gloves": f"{px}_court_gloves", "legs": f"{px}_trousers",
                       "feet": f"{px}_boots", "back": f"{px}_state_cape"},
                      leader_hold("BF-16"), face)
    return items, {"boss_aurel_stele_bf16": out}


# =================================================================================================================
# Kapitan Manuʻa (PF-02): a former pilot of Kautoa's royal drua fleet, the band's chart-maker. The royal pilot's
# red-lacquered rattan cuirass inlaid with shell, kept after he left; a pandanus sea hat with red-tail plumes; the stick
# chart on his back
# =================================================================================================================
def build_manua(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_manua"
    p_tapa = P("tl_tapa", 0.05, [B("bottom", 0.0, 0.06, "ob_tapa", "tl_tapa_dk", "tl_tapa", 0.12)], fabric="cloth.bark.tapa")
    p_rattan = P("hb_pilot_red", 0.04, [B("bottom", 0.0, 0.03, "solid", "tl_red_dk")], [PN(0.0, 1.0, "checks", "tl_red_dk", "hb_pilot_red", 0.05)],
                 fabric="straw.reed.plaited")
    p_shell = P("tl_white", 0.02, fabric="shell.nacre")
    p_pandanus = P("tl_rattan", 0.05, [B("bottom", 0.0, 0.02, "solid", "tl_red")], fabric="straw.plaited")
    p_cord = P("tl_rattan", 0.04, fabric="straw.plaited")
    items: List[Dict[str, Any]] = []

    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    plumes = []
    for k, sx in enumerate((-1.0, 0.0, 1.0)):
        b0 = a + (b - a) * 0.86 + bk * 0.07 + left * (sx * 0.03)
        plumes.append(horn(f"{px}_plume{k}", [b0, b0 + up * 0.06 + bk * 0.05 + left * sx * 0.02, b0 + up * 0.10 + bk * 0.12 + left * sx * 0.04],
                           0.008, 0.002, P("tl_red", 0.03, [B("top", 0.0, 0.10, "solid", "tl_white")], fabric="leather.buckskin"), n=6, rows=7,
                           rigid_joint="Head"))
    items.append(HERO(f"{px}_pilot_hat", "Kapitan Manuʻa's Pandanus Sea Hat, Shell Band & Red-Tail Plumes", "head",
                      [ob.cap(f"{px}_crown", p_pandanus, f_brow=0.66, ease=0.020), brim(f"{px}_brim", 0.66, 0.085, p_pandanus, ease=0.022, droop=0.016),
                       ob.head_band(f"{px}_band", p_shell, f0=0.66, f1=0.70, ease=0.024)] + plumes, covers_hair=True))

    # signature (2K): the royal pilot's cuirass: red-lacquered rattan inlaid with shell, the White Moon with its red tail
    # large at the breast, a red tapa mantle, a cowrie baldric
    tr, slv = ob.tunic(f"{px}", p_tapa, hem="thigh", sleeves="elbow")
    cui = ob.chest_plate(f"{px}_cuirass", tr, p_rattan, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    mant = lib.proud_collar_shawl(f"{px}_mantle", 0.120, P("tl_red", 0.04, [B("bottom", 0.0, 0.03, "solid", "tl_white")], fabric="cloth.bark.tapa"),
                                  [tr, cui], drop=0.096)
    cowries = lib.proud_sash_baldric(f"{px}_cowries", P("hb_cowrie", 0.03, [], [PN(0.0, 1.0, "checks", "tl_tapa_dk", "hb_cowrie", 0.05)], fabric="shell.nacre"),
                                     [tr, cui], width=0.034)
    bl = ob.belt(f"{px}_belt", p_cord, [tr, cui, cowries])
    torso = HERO(f"{px}_pilot_cuirass", "Kapitan Manuʻa's Royal Pilot's Cuirass: Red Rattan, Shell Inlay & the White Moon", "torso",
                 [tr, slv, cui, mant, cowries, bl] + w2.white_moon(f"{px}_moon", [cui], chest_front(core.CHEST - 0.02, 0.03, x=0.0), scale=1.6),
                 sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_sail_wraps", "Kapitan Manuʻa's Red Tapa Hand-Wraps", "gloves",
                      full_gloves(f"{px}_glv", P("tl_red", 0.04, fabric="cloth.bark.tapa"), P("tl_tapa", 0.04, fabric="leather.buckskin"), f0=0.64, ease=0.011)))
    items.append(HERO(f"{px}_tapa_wrap", "Kapitan Manuʻa's Red-Bordered Tapa Wrap", "legs",
                      [ob.kilt(f"{px}_kilt", P("tl_tapa", 0.05, [B("bottom", 0.0, 0.08, "solid", "tl_red")], fabric="cloth.bark.tapa"), length=0.04, flare=0.07)],
                      legged=False))
    items.append(HERO(f"{px}_sandals", "Kapitan Manuʻa's Reef Sandals", "feet", list(sandal(f"{px}_sandal", P("tl_tapa_dk", 0.04, fabric="leather.buckskin"), p_cord))))
    pk, oc = ob.pack(f"{px}_pack", torso, p_cord, p_tapa, w=0.20, h=0.22)
    chart = stick_chart(f"{px}_chart", oc, P("tl_rattan", 0.04, fabric="straw.reed.plaited"), P("hb_cowrie", 0.02, fabric="shell.nacre"),
                        P("fd_ink", 0.02, fabric="shell.nacre"))
    items.append(HERO(f"{px}_stick_chart", "Kapitan Manuʻa's Stick Chart (Swells, Isles and a Drowned Wreck)", "back", ob.lock_back(pk + chart)))
    face = {"ancestry": {"asian": 0.46, "african": 0.40, "caucasian": 0.14}, "skin": ["#8a5c3c"], "hair": "hair_s5_02_compact_martial_bun",
            "hair_colors": ["#16110e"], "eye_colors": ["#24180f"], "beard": "Goatee",
            "morph": {"age": 0.50, "muscle": 0.62, "weight": 0.30, "proportions": 0.55}}
    out = hero_outfit("PF-02", HEROES["boss_kapitan_manua_pf02"][2],
                      {"head": f"{px}_pilot_hat", "torso": f"{px}_pilot_cuirass", "gloves": f"{px}_sail_wraps", "legs": f"{px}_tapa_wrap",
                       "feet": f"{px}_sandals", "back": f"{px}_stick_chart"},
                      leader_hold("PF-02"), face)
    return items, {"boss_kapitan_manua_pf02": out}


# =================================================================================================================
# Torva Lut-Hand, the Oar-King (PF-07): a Kopardal daughter whose bronze oar-blade is nailed to the Law-Hall door. The
# Oar-King's verdigris bronze scale over a lye-grey long coat, the white-fir mantle, the flag (a white fir over a bronze
# oar on lye-grey) as the great badge, the disc face-up; lye-white hands under bronze
# =================================================================================================================
def build_torva(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_f_hero_torva"
    p_lye = P("lr_lyegrey", 0.06, [B("bottom", 0.0, 0.06, "solid", "lr_tar"), B("bottom", 0.07, 0.085, "solid", "lr_firwhite")], fabric="cloth.wool.fulled")
    p_lye_plain = P("lr_wool", 0.06, [B("bottom", 0.0, 0.05, "solid", "lr_tar")], fabric="cloth.wool.fulled")
    p_scale = P("lr_bronze", 0.03, [B("bottom", 0.0, 0.03, "solid", "lr_verdigris")], [PN(0.0, 1.0, "lamellar_scale", "lr_verdigris", "lr_bronze", 0.12)],
                fabric="armor.lamellar.bronze")
    p_fir = P("lr_firwhite", 0.05, [B("bottom", 0.0, 0.02, "solid", "lr_lyegrey")], fabric="cloth.wool.fulled")
    p_tar = P("lr_tar", 0.04, fabric="leather.polished")
    p_oil = P("lr_oilskin", 0.05, [B("bottom", 0.0, 0.05, "solid", "lr_tar")], fabric="cloth.oilskin.tarred_seams")
    p_rope = P("lr_rope", 0.04, fabric="straw.plaited")
    p_white = P("lr_lyewhite", 0.05, [B("bottom", 0.0, 0.03, "solid", "lr_rope")], fabric="leather.buckskin")
    p_bronze = P("lr_bronze", 0.03, [B("bottom", 0.0, 0.03, "solid", "lr_verdigris")], fabric="metal.bronze")
    items: List[Dict[str, Any]] = []

    items.append(HERO(f"{px}_oar_king_helm", "Torva Lut-Hand's Bronze Helm & White-Fir Band", "head",
                      [ob.helm(f"{px}_helm", p_bronze, comb=0.006), ob.head_band(f"{px}_band", p_fir, f0=0.70, f1=0.76, ease=0.030)], covers_hair=True))

    # signature (2K): the Oar-King's scale and the flag
    tr, slv = ob.tunic(f"{px}", p_lye, hem="thigh")
    coat = shk.open_split_coat(f"{px}_coat", core.WAIST + 0.02, core.KNEE - 0.02, 0.048, p_lye, front_gap_rad=0.50, flare_bot=0.080)
    sc = ob.chest_plate(f"{px}_scale", tr, p_scale, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.22 * math.pi, 1.78 * math.pi), clearance=0.0105)
    mantle = lib.proud_collar_shawl(f"{px}_mantle", 0.126, p_fir, [tr, sc], drop=0.102)
    bl = ob.belt(f"{px}_belt", p_tar, [tr, sc, coat])
    torso = HERO(f"{px}_oar_king_scale", "Torva Lut-Hand's Verdigris Scale, White-Fir Mantle & the Flag of the Oar", "torso",
                 [tr, slv, coat, sc, mantle, bl] + w2.fir_oar_badge(f"{px}_flag", [sc], chest_front(core.CHEST - 0.02, 0.03, x=0.0), scale=1.6)
                 + w2.face_up_disc(f"{px}_disc", [sc, mantle], side="R", r=0.046), sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_gauntlets", "Torva Lut-Hand's Bronze Gauntlets over Lye-White Hands", "gloves",
                      pf.forged_plate_gauntlets(f"{px}_glv", p_bronze, p_white, couter=True, f0=0.46)))
    legs, feet = w2.legs_boots(px, p_lye_plain, p_tar, p_oil, p_rope, top=0.44)
    items.append(HERO(f"{px}_trews", "Torva Lut-Hand's Tar-Hemmed Lye-Grey Trews", "legs", legs, legged=True))
    items.append(HERO(f"{px}_lake_boots", "Torva Lut-Hand's Tarred Oilskin Lake Boots", "feet", feet))
    items.append(HERO(f"{px}_lye_cloak", "Torva Lut-Hand's Lye-Grey Cloak, White-Fir Hem", "back",
                      ob.lock_back(ob.cape_over(f"{px}_ck", torso, P("lr_lyegrey", 0.06, [B("bottom", 0.0, 0.08, "solid", "lr_firwhite")],
                                                                       fabric="cloth.wool.fulled")))))
    face = {"ancestry": {"caucasian": 0.92, "asian": 0.06, "african": 0.02}, "skin": ["#e0bfa4"], "hair": "hair_f1_03_twin_shoulder_braids",
            "hair_colors": ["#c8b48a"], "eye_colors": ["#5a7484"],
            "morph": {"age": 0.30, "muscle": 0.70, "weight": 0.26, "proportions": 0.50}}
    out = hero_outfit("PF-07", HEROES["boss_torva_lut_hand_pf07"][2],
                      {"head": f"{px}_oar_king_helm", "torso": f"{px}_oar_king_scale", "gloves": f"{px}_gauntlets", "legs": f"{px}_trews",
                       "feet": f"{px}_lake_boots", "back": f"{px}_lye_cloak"},
                      leader_hold("PF-07"), face)
    return items, {"boss_torva_lut_hand_pf07": out}


BUILDERS: Dict[str, Callable[[str], Tuple[List[Dict[str, Any]], Dict[str, Any]]]] = {
    "boss_skein_cutter_bf04": build_skein_cutter,
    "boss_black_annis_bf08": build_black_annis,
    "boss_aurel_stele_bf16": build_aurel,
    "boss_kapitan_manua_pf02": build_manua,
    "boss_torva_lut_hand_pf07": build_torva,
}


def _worker(tid: str):
    s = HEROES[tid][1]
    with ob.scope():
        set_body("mpfb_male" if s == "m" else "mpfb_female")
        return BUILDERS[tid](s)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--only", nargs="*", default=None)
    opt = ap.parse_args(argv)
    t0 = time.perf_counter()
    tids = [t for t in HEROES if not opt.only or t in opt.only]
    res: Dict[str, Any] = {}
    with ProcessPoolExecutor(max_workers=opt.workers) as ex:
        futs = {ex.submit(_worker, t): t for t in tids}
        for fu, t in futs.items():
            res[t] = fu.result()
    w3a.HEROES.update(HEROES)  # W3a's audit reads its own table: give it this batch's
    w3a.audit(res)
    for tid in tids:
        o = res[tid][1][tid]
        assert all(k in (o.get("morph") or {}) for k in ("age", "muscle", "weight", "proportions")), f"{tid}: morph keys"
    items = {"m": [], "f": []}
    patches = []
    for tid in tids:
        code, s, label = HEROES[tid]
        it, outs = res[tid]
        items[s] += it
        patches.append({"people_id": "bandits", "tier_id": tid, "share": 0.0, "label": label,
                        ("male" if s == "m" else "female"): outs[tid]})
    gnat.write_culture_manifest(culture_id="bandits", people_entry=None, male_items=items["m"], female_items=items["f"],
                                props_list=[], elapsed_sec=time.perf_counter() - t0,
                                manifest_stem="z_outlaw_w3b_heroes", tier_patches=patches)
    return 0


if __name__ == "__main__":
    sys.exit(main())
