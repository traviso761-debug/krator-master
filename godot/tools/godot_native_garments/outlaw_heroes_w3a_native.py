#!/usr/bin/env python3
"""W3 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, first batch: four band leaders at the hero bar (plan 2.2), each in
the one sex the lore gives, a fixed face (ancestry, skin, hair, beard, build), a signature silhouette, and 2K albedo and
normal (1K ORM) on the one signature piece; everything else 1K PBR as the compiler gives.

  boss_shadow_abbot_bf11     the Shadow Abbot (m), BF-11 Black Ninth      signature: the black veil and the blacked wheel
  boss_old_woman_crow_bf12   Old Woman Crow (f), BF-12 Dust-Devils        signature: the black-tent regalia gown
  boss_laughs_at_walls_bf12  Laughs-at-Walls (m), her son, the war leader signature: the horned crow-feather war crest
  boss_brann_pf08            Brann Twice-Turned, the Lake-Speaker (m)     signature: the speaker's coat, two discs

Holds are each leader's hero props from the props session's contract (the registry's `hold`; Laughs-at-Walls the war lance
and the painted hand), falling back to `hold_fallback` when one is missing from the props registry or disk.
Writes only `bdt_*` pieces and `out/z_outlaw_w3a_heroes_manifest.json` (apply with patch_native_overlay.py).

  python godot/tools/godot_native_garments/outlaw_heroes_w3a_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import argparse
import contextlib
import json
import math
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Any, Callable, Dict, Iterator, List, Tuple

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bandits_cluster2_native as b8  # noqa: E402  (sets sys.path for garments/)
import outlaw_bands_lib as ob  # noqa: E402
import outlaw_bands_w2_native as w2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import sculpted_hero_kit as shk  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import set_body, spine_at, chest_front  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.headgear import brim, horn, turban  # noqa: E402
from garments.types.limbs import full_gloves  # noqa: E402

GCD = b8.GODOT_CHAR_DIR
REGISTRY = GCD / "outlaw_bands.json"
PIECE = ob.compile_piece

# the heroes' own colours, on top of the outlaw palettes
ob.OUT_HEX.update({
    "hb_violet": "#4a2a6c",      # Violet Storm silk, the Abbot's old school, kept as a lining only
    "hb_violet_dk": "#2a1840",
    "hb_crow": "#141218",        # crow-black feathers and tent cloth
    "hb_crow_sheen": "#2c3340",
    "hb_silver": "#b9b6ab",      # Old Woman Crow's coin silver
    "hb_bone": "#d9cdb0",
    "hb_rep_blue": "#2f4660",    # Brann's turned-coat Republic blue
})


@contextlib.contextmanager
def tex_2k() -> Iterator[None]:
    """The signature piece's bake at 2K albedo and normal (1K ORM): the compiler reads TEX_NATIVE / TEX_ORM at call time."""
    old = (gnat.TEX_NATIVE, gnat.TEX_ORM)
    gnat.TEX_NATIVE, gnat.TEX_ORM = 2048, 1024
    try:
        yield
    finally:
        gnat.TEX_NATIVE, gnat.TEX_ORM = old


def HERO(gid: str, label: str, slot: str, parts: List[Any], sig: bool = False, **kw: Any) -> Dict[str, Any]:
    kw.setdefault("role", "important_npc")
    if sig:
        with tex_2k():
            ent = PIECE(gid, label, slot, parts, **kw)
        ent["signature"] = True
        return ent
    return PIECE(gid, label, slot, parts, **kw)


def _band(code: str) -> Dict[str, Any]:
    for band in json.loads(REGISTRY.read_text(encoding="utf-8"))["bands"]:
        if band["code"] == code:
            return band
    raise KeyError(code)


def _props() -> Dict[str, Dict[str, Any]]:
    out: Dict[str, Dict[str, Any]] = {}
    for f in ("props.json", "godot_native_props.json"):
        for p in json.loads((GCD / f).read_text(encoding="utf-8")).get("props", []):
            out[p["id"]] = p
    return out


def final_hold(hold: Dict[str, str], fallback: Dict[str, str]) -> Dict[str, str]:
    """The leader's hero props (the props session's contract) when every one is registered for its hand and its GLB is
    on disk, else the fallback of existing props."""
    props = _props()
    ok = bool(hold) and all(pid in props and ob.hand_fits(props[pid], hk) and (GCD / str(props[pid].get("glb", ""))).is_file()
                            for hk, pid in hold.items())
    return dict(hold) if ok else dict(fallback)


def leader_hold(code: str) -> Dict[str, str]:
    L = _band(code)["leader"]
    return final_hold(L.get("hold") or {}, L.get("hold_fallback") or {})


def hero_outfit(code: str, label: str, slots: Dict[str, str], hold: Dict[str, str], face: Dict[str, Any]) -> Dict[str, Any]:
    o = {"type": "important_npc", "char_type": "important_npc", "role": "important_npc", "region": _band(code)["id"],
         "label": label, "hold": hold}
    o.update(slots)
    o.update(face)
    return o


# (tier id, band code, sex, label)
HEROES: Dict[str, Tuple[str, str, str]] = {
    "boss_shadow_abbot_bf11": ("BF-11", "m", "the Shadow Abbot · Master of the BF-11 Black Ninth"),
    "boss_old_woman_crow_bf12": ("BF-12", "f", "Old Woman Crow · Elder of the BF-12 Dust-Devils"),
    "boss_laughs_at_walls_bf12": ("BF-12", "m", "Laughs-at-Walls · War Leader of the BF-12 Dust-Devils"),
    "boss_brann_pf08": ("PF-08", "m", "Brann Twice-Turned, the Lake-Speaker · PF-08 Bargewreckers"),
}


# =================================================================================================================
# the Shadow Abbot (BF-11): an expelled Violet Storm sword master. Black silk over black lacquer, the violet of his old
# school left only in the coat's lining; shrine gilt on the fittings; the long black veil and the blacked wheel on the brow
# =================================================================================================================
def build_shadow_abbot(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_abbot"
    p_silk = P("xb_black_silk", 0.04, [B("bottom", 0.0, 0.03, "solid", "xb_gilt")], fabric="cloth.silk.slub")
    p_lac = P("xb_black", 0.03, [B("bottom", 0.0, 0.02, "solid", "xb_gilt")], [PN(0.0, 1.0, "lamellar_scale", "xb_lac", "xb_black", 0.08)],
              fabric="armor.lamellar.urushi")
    p_leather = P("xb_black", 0.04, fabric="leather.polished")
    p_gilt = P("xb_gilt", 0.02, fabric="metal.gold")
    p_coat = P("xb_black_silk", 0.04, [B("bottom", 0.0, 0.05, "solid", "hb_violet_dk"), B("bottom", 0.05, 0.058, "solid", "xb_gilt")],
               fabric="cloth.silk.slub")
    p_veil = P("hb_crow", 0.06, [B("bottom", 0.0, 0.02, "solid", "xb_gilt")], fabric="cloth.tent.black")
    items: List[Dict[str, Any]] = []

    # signature (2K): a tall black hood-turban, the long veil to the collar, the blacked wheel at the brow in gilt
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    hood = ob.hood_up(f"{px}_hood", p_silk, open_front=0.86, low=-0.20, ease=0.024, ease_low=0.040)
    trb = turban(f"{px}_turban", p_silk, wrap_paint=P("xb_black", 0.04, fabric="cloth.silk.slub"), jewel_paint=p_gilt,
                 f0=0.62, f1=1.10, bulge=0.026, ease=0.030)
    veil, _q = ob.veil(f"{px}_veil", p_veil)
    brow = list(trb) if isinstance(trb, list) else [trb]
    wheel_t = a + (b - a) * 0.80 - bk * 0.11
    wheel = w2.blacked_wheel(f"{px}_brow_wheel", brow, wheel_t, r=0.026)
    for o in wheel:
        o.rigid_joint = "Head"
    items.append(HERO(f"{px}_veil_wheel", "the Shadow Abbot's Black Veil, Hood-Turban & the Blacked Wheel", "head",
                      [hood] + brow + [veil] + wheel, sig=True, covers_hair=True, covers_face=True))

    tr, slv = ob.tunic(f"{px}", p_silk, hem="thigh")
    lam = ob.chest_plate(f"{px}_lam", tr, p_lac, core.TOP - 0.028, core.WAIST + 0.016, ang_span=(0.20 * math.pi, 1.80 * math.pi), clearance=0.0105)
    coat = shk.open_split_coat(f"{px}_coat", core.WAIST + 0.02, core.KNEE - 0.04, 0.050, p_coat, front_gap_rad=0.60, flare_bot=0.080)
    sash = lib.proud_sash_baldric(f"{px}_sash", P("xb_lac", 0.04, fabric="cloth.silk.slub"), [tr, lam], width=0.046)
    bl = ob.belt(f"{px}_belt", p_lac, [tr, lam, coat, sash])
    torso = HERO(f"{px}_lamellar_coat", "the Shadow Abbot's Black Lamellar, Violet-Lined Split Coat & the Great Blacked Wheel", "torso",
                 [tr, slv, lam, coat, sash, bl] + w2.blacked_wheel(f"{px}_mark", [lam], chest_front(core.CHEST - 0.01, 0.03, x=0.0), r=0.058))
    items.append(torso)
    items.append(HERO(f"{px}_gauntlets", "the Shadow Abbot's Gilt-Cuffed Lacquer Gauntlets", "gloves",
                      pf.forged_plate_gauntlets(f"{px}_glv", p_lac, p_gilt, couter=True, f0=0.46)))
    legs, feet = w2.legs_boots(px, P("xb_black", 0.05, fabric="cloth.silk.slub"), p_leather, p_leather, p_gilt, top=0.42)
    items.append(HERO(f"{px}_trousers", "the Shadow Abbot's Black Silk Hakama-Trousers", "legs", legs, legged=True))
    items.append(HERO(f"{px}_boots", "the Shadow Abbot's Gilt-Toed Black Boots", "feet", feet))
    case = lib.build_quiver_or_case_back(f"{px}_bow", torso, p_lac, p_silk, p_gilt, fletch_paint=P("hb_violet", 0.04, fabric="cloth.silk.slub"),
                                         n_projectiles=7, tilt_x=0.12)
    items.append(HERO(f"{px}_quiver", "the Shadow Abbot's Gilt-Mounted Black Lacquer Quiver (Violet Storm Fletching)", "back", ob.lock_back(case)))
    face = {"ancestry": {"asian": 0.58, "caucasian": 0.32, "african": 0.10}, "skin": ["#b48a63"], "hair": "hair_m_gp_undercut_crop",
            "hair_colors": ["#1b1715"], "eye_colors": ["#3a2a1e"], "beard": None,
            "morph": {"age": 0.62, "muscle": 0.58, "weight": 0.18, "proportions": 0.62}}
    out = hero_outfit("BF-11", HEROES["boss_shadow_abbot_bf11"][2],
                      {"head": f"{px}_veil_wheel", "torso": f"{px}_lamellar_coat", "gloves": f"{px}_gauntlets", "legs": f"{px}_trousers",
                       "feet": f"{px}_boots", "back": f"{px}_quiver"},
                      leader_hold("BF-11"), face)
    return items, {"boss_shadow_abbot_bf11": out}


# =================================================================================================================
# Old Woman Crow (BF-12): an elder, not a fighter. A floor-length gown of black tent goat-hair, the sadu bands of the
# black tent at the hem and the inner panel, coin silver at the brow, a crow-feather crest, the painted hand at the breast
# =================================================================================================================
def crow_feathers(name: str, base: np.ndarray, up: np.ndarray, side: np.ndarray, bk: np.ndarray, n: int, length: float, joint: str,
                  spread: float = 0.55) -> List[Any]:
    p_f = P("hb_crow", 0.03, [B("top", 0.0, 0.10, "solid", "hb_crow_sheen")], fabric="leather.polished")
    out = []
    for k in range(n):
        t = (k / max(1, n - 1)) - 0.5
        d = up * math.cos(spread * t * math.pi) + side * math.sin(spread * t * math.pi) + bk * 0.25
        d /= float(np.linalg.norm(d))
        b0 = base + side * (t * 0.05)
        out.append(horn(f"{name}_{k}", [b0, b0 + d * length * 0.5 + bk * 0.01, b0 + d * length], 0.0065, 0.0015, p_f, n=6, rows=6, rigid_joint=joint))
    return out


def build_old_woman_crow(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_f_hero_crow"
    p_goat = P("hb_crow", 0.07, [B("bottom", 0.0, 0.09, "ob_sadu", "dd_ochre", "hb_crow", 0.14)], fabric="cloth.tent.black")
    p_panel = P("dd_wool", 0.05, [], [PN(0.0, 1.0, "ob_sadu", "dd_ochre", "hb_crow", 0.18)], fabric="cloth.wool.fulled")
    p_buck = P("dd_buck_dk", 0.05, [B("bottom", 0.0, 0.03, "solid", "dd_ochre")], fabric="leather.buckskin")
    p_silver = P("hb_silver", 0.02, fabric="metal.paktong.brushed")  # coin silver: the library's nickel-silver
    p_cord = P("dd_ochre", 0.04, fabric="straw.plaited")
    items: List[Dict[str, Any]] = []

    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    crown = a + (b - a) * 0.96 + bk * 0.03
    head = [ob.hood_up(f"{px}_kef", P("hb_crow", 0.07, [B("bottom", 0.0, 0.03, "solid", "dd_ochre")], fabric="cloth.tent.black"),
                       open_front=0.90, low=-0.22),
            ob.head_band(f"{px}_coins", p_silver, f0=0.70, f1=0.74, ease=0.036)]
    head += crow_feathers(f"{px}_crest", crown, up, left, bk, 7, 0.12, "Head")
    items.append(HERO(f"{px}_crow_headcloth", "Old Woman Crow's Black Headcloth, Coin Band & Crow Crest", "head", head, covers_hair=True))

    # signature (2K): the black-tent regalia gown over a sadu inner panel, a cord belt, the painted hand at the breast
    tr, slv = ob.tunic(f"{px}", p_goat, hem="thigh")
    gown = shk.sweeping_bell_gown(f"{px}_gown", core.WAIST + 0.02, core.ANKLE + 0.06, 0.040, p_goat, p_panel, flare_bot=0.130)
    shawl = lib.proud_collar_shawl(f"{px}_shawl", 0.118, p_panel, [tr], drop=0.090)
    bl = ob.belt(f"{px}_belt", p_cord, [tr] + list(gown))
    items.append(HERO(f"{px}_tent_gown", "Old Woman Crow's Black-Tent Regalia Gown, Sadu Panel & the Painted Hand", "torso",
                      [tr, slv, shawl, bl] + list(gown) + w2.red_hand_mark(f"{px}_mark", [tr], chest_front(core.CHEST - 0.01, 0.03, x=0.0), scale=1.1),
                      sig=True))
    items.append(HERO(f"{px}_gloves", "Old Woman Crow's Ochre-Stained Hide Hand-Wraps", "gloves",
                      full_gloves(f"{px}_glv", P("dd_ochre", 0.04, fabric="leather.buckskin"), p_buck, f0=0.58, ease=0.012)))
    legs, feet = w2.legs_boots(px, p_buck, p_buck, p_buck, p_cord, top=0.30)
    items.append(HERO(f"{px}_leggings", "Old Woman Crow's Hide Leggings", "legs", legs, legged=True))
    items.append(HERO(f"{px}_slippers", "Old Woman Crow's Soft Hide Boots", "feet", feet))
    torso_ent = items[1]
    pk, oc = ob.pack(f"{px}_bundle", torso_ent, p_buck, p_goat, w=0.16, h=0.18)
    pouch = ob.on_pack(f"{px}_ochre_pouch", oc, -0.04, -0.05, (0.040, 0.030, 0.050), P("dd_ochre", 0.04, fabric="leather.buckskin"))
    items.append(HERO(f"{px}_medicine_bundle", "Old Woman Crow's Ochre Pouch & Tent-Cloth Bundle", "back",
                      ob.lock_back(pk + [pouch, ob.bedroll(f"{px}_roll", oc, p_goat, r=0.050)])))
    face = {"ancestry": {"caucasian": 0.62, "african": 0.24, "asian": 0.14}, "skin": ["#8f6440"], "hair": "braid01",
            "hair_colors": ["#9a958c"], "eye_colors": ["#2a1d14"],
            "morph": {"age": 0.94, "muscle": 0.20, "weight": 0.30, "proportions": 0.42}}
    out = hero_outfit("BF-12", HEROES["boss_old_woman_crow_bf12"][2],
                      {"head": f"{px}_crow_headcloth", "torso": f"{px}_tent_gown", "gloves": f"{px}_gloves", "legs": f"{px}_leggings",
                       "feet": f"{px}_slippers", "back": f"{px}_medicine_bundle"},
                      leader_hold("BF-12"), face)
    return items, {"boss_old_woman_crow_bf12": out}


# =================================================================================================================
# Laughs-at-Walls (BF-12): her son, the war leader. A buckskin war shirt with the great red hand, a sadu bandolier, the
# goat-hair mantle; the signature a horned war crest of his mother's crow feathers between two ochre horns
# =================================================================================================================
def build_laughs_at_walls(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_laughs"
    p_buck = P("dd_buck", 0.05, [B("bottom", 0.0, 0.07, "ob_sadu", "dd_ochre", "dd_goathair", 0.12)], fabric="leather.buckskin")
    p_buck_plain = P("dd_buck_dk", 0.05, [B("bottom", 0.0, 0.03, "solid", "dd_ochre")], fabric="leather.buckskin")
    p_goat = P("dd_goathair", 0.07, [B("bottom", 0.0, 0.03, "solid", "dd_ochre")], fabric="cloth.tent.black")
    p_horn = P("dd_horn", 0.03, [B("top", 0.0, 0.06, "solid", "dd_ochre")], fabric="armor.lamellar.horn")
    p_cord = P("dd_ochre", 0.04, fabric="straw.plaited")
    items: List[Dict[str, Any]] = []

    # signature (2K): the horned crow-feather war crest on a goat-hair cap, a bone-and-silver brow band
    a, b, up, bk, left, *_ = ob.head_landmarks_exact()
    hh = []
    for sx in (-1.0, 1.0):
        b0 = a + (b - a) * 0.84 + left * (sx * 0.060)
        hh.append(horn(f"{px}_horn_{'L' if sx > 0 else 'R'}", [b0, b0 + up * 0.06 + left * sx * 0.09, b0 + up * 0.17 + left * sx * 0.07 - bk * 0.03],
                       0.020, 0.004, p_horn, n=10, rows=9, rigid_joint="Head"))
    crest = crow_feathers(f"{px}_crest", a + (b - a) * 0.95 + bk * 0.04, up, left, bk, 9, 0.16, "Head", spread=0.40)
    items.append(HERO(f"{px}_war_crest", "Laughs-at-Walls' Horned War Crest of Crow Feathers", "head",
                      [ob.cap(f"{px}_cap", p_goat, f_brow=0.70), ob.head_band(f"{px}_brow", P("hb_bone", 0.03, fabric="armor.lamellar.horn"), f0=0.67, f1=0.72, ease=0.022)]
                      + hh + crest, sig=True, covers_hair=True))

    tr, slv = ob.tunic(f"{px}", p_buck, hem="knee")
    band = lib.proud_sash_baldric(f"{px}_bandolier", P("dd_wool", 0.05, [], [PN(0.0, 1.0, "ob_sadu", "dd_ochre", "dd_goathair", 0.16)], fabric="cloth.wool.fulled"),
                                  [tr], width=0.052)
    bl = ob.belt(f"{px}_belt", p_cord, [tr, band])
    torso = HERO(f"{px}_war_shirt", "Laughs-at-Walls' Buckskin War Shirt, Sadu Bandolier & the Great Red Hand", "torso",
                 [tr, slv, band, bl] + w2.red_hand_mark(f"{px}_mark", [tr], chest_front(core.CHEST - 0.01, 0.03, x=0.03), scale=1.45))
    items.append(torso)
    items.append(HERO(f"{px}_gauntlets", "Laughs-at-Walls' Horn-Plated Buckskin Gauntlets", "gloves",
                      pf.forged_plate_gauntlets(f"{px}_glv", p_horn, p_buck_plain, couter=False, f0=0.48)))
    legs, feet = w2.legs_boots(px, p_buck_plain, p_buck_plain, p_buck_plain, p_cord, top=0.38)
    items.append(HERO(f"{px}_leggings", "Laughs-at-Walls' Fringed Hide Leggings", "legs", legs, legged=True))
    items.append(HERO(f"{px}_boots", "Laughs-at-Walls' Ochre-Cuffed Hide Boots", "feet", feet))
    items.append(HERO(f"{px}_mantle", "Laughs-at-Walls' Black Goat-Hair Mantle", "back", ob.lock_back(ob.cape_over(f"{px}_mt", torso, p_goat))))
    face = {"ancestry": {"caucasian": 0.58, "african": 0.27, "asian": 0.15}, "skin": ["#9a6e48"], "hair": "hair_m_gp_warrior_mane_braids",
            "hair_colors": ["#1c1612"], "eye_colors": ["#2a1d14"], "beard": None,
            "morph": {"age": 0.40, "muscle": 0.80, "weight": 0.28, "proportions": 0.60}}
    out = hero_outfit("BF-12", HEROES["boss_laughs_at_walls_bf12"][2],
                      {"head": f"{px}_war_crest", "torso": f"{px}_war_shirt", "gloves": f"{px}_gauntlets", "legs": f"{px}_leggings",
                       "feet": f"{px}_boots", "back": f"{px}_mantle"},
                      final_hold({"R": "bdt_ddv_war_lance", "L": "bdt_ddv_painted_hand"}, {"R": "msh_dasri_camel_lance"}), face)
    return items, {"boss_laughs_at_walls_bf12": out}


# =================================================================================================================
# Brann Twice-Turned, the Lake-Speaker (PF-08): a Republic coat turned (the blue inside out, the braid on the lining),
# a long split skirt, the hung-net mantle, and the clan disc twice at the breast: the dull back (turned down) and above it
# the bright face (turned up again); the oar across the net on his cloak
# =================================================================================================================
def build_brann(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    px = "bdt_m_hero_brann"
    p_coat = P("hb_rep_blue", 0.05, [B("bottom", 0.0, 0.06, "ob_rep_braid", "bw_rep_red", "hb_rep_blue", 0.10)], fabric="cloth.wool.fulled")
    p_skirt = P("hb_rep_blue", 0.05, [B("bottom", 0.0, 0.05, "ob_rep_braid", "bw_rep_red", "hb_rep_blue", 0.10)], fabric="cloth.wool.fulled")
    p_tar = P("bw_tar", 0.04, fabric="cloth.oilskin.tarred_seams")
    p_leather = P("bw_tar", 0.04, fabric="leather.polished")
    p_hemp = P("bw_hemp", 0.04, fabric="straw.plaited")
    p_bronze = P("rv_bronze", 0.03, fabric="metal.bronze")
    p_bronze_dk = P("rv_bronze_dk", 0.03, fabric="metal.bronze.verdigris")
    items: List[Dict[str, Any]] = []

    items.append(HERO(f"{px}_speaker_hat", "Brann's Tarred Felt Speaker's Hat & Hemp Band", "head",
                      [ob.cap(f"{px}_crown", P("bw_fisher_dk", 0.05, fabric="cloth.felt"), f_brow=0.66, ease=0.020),
                       brim(f"{px}_brim", 0.66, 0.050, p_tar, ease=0.022, droop=0.014),
                       ob.head_band(f"{px}_band", p_hemp, f0=0.66, f1=0.70, ease=0.024)], covers_hair=True))

    # signature (2K): the turned Republic coat with its split skirt, the hung-net mantle, the disc twice turned
    tr, slv = ob.tunic(f"{px}", p_coat, hem="thigh")
    skirt = shk.open_split_coat(f"{px}_skirt", core.WAIST + 0.02, core.KNEE - 0.02, 0.048, p_skirt, front_gap_rad=0.50, flare_bot=0.085)
    shawl = lib.proud_collar_shawl(f"{px}_net", 0.120, P("bw_hemp", 0.04, [], [PN(0.0, 1.0, "net_mesh", "bw_hemp", "bw_tar", 0.08)], fabric="cloth.weave.burlap"),
                                   [tr], drop=0.098)
    bl = ob.belt(f"{px}_belt", p_leather, [tr, skirt])
    disc_down = ob.disc(f"{px}_disc_down", [tr, shawl], chest_front(core.CHEST - 0.04, 0.03, x=-0.075), 0.040,
                        P("rv_bronze_dk", 0.03, [B("top", 0.0, 0.010, "solid", "rv_raddle")], fabric="metal.bronze.verdigris"), thick=0.007,
                        boss_paint=p_bronze_dk, boss_r=0.012)
    disc_up = ob.disc(f"{px}_disc_up", [tr, shawl], ob.shoulder_front("L"), 0.042, p_bronze, thick=0.007, boss_paint=p_bronze, boss_r=0.014)
    torso = HERO(f"{px}_turned_coat", "Brann's Turned Republic Coat, Hung-Net Mantle & the Disc Twice Turned", "torso",
                 [tr, slv, skirt, shawl, bl] + disc_down + disc_up, sig=True)
    items.append(torso)
    items.append(HERO(f"{px}_mitts", "Brann's Tarred Net-Hauling Gauntlets", "gloves",
                      full_gloves(f"{px}_glv", p_hemp, p_leather, f0=0.56, ease=0.013)))
    legs, feet = w2.legs_boots(px, P("bw_fisher_dk", 0.06, [B("bottom", 0.0, 0.04, "solid", "bw_tar")], fabric="cloth.wool.fulled"),
                               p_leather, p_tar, p_hemp, top=0.48, ease_top=0.022)
    items.append(HERO(f"{px}_breeks", "Brann's Tar-Hemmed Wool Breeks", "legs", legs, legged=True))
    items.append(HERO(f"{px}_wading_boots", "Brann's Tarred Thigh-High Wading Boots", "feet", feet))
    cloak = ob.cape_over(f"{px}_ck", torso, P("bw_night", 0.06, [B("bottom", 0.0, 0.06, "net_mesh", "bw_hemp", "bw_night", 0.10)],
                                               fabric="cloth.oilskin.tarred_seams"))
    items.append(HERO(f"{px}_speaker_cloak", "Brann's Tarred Speaker's Cloak", "back", ob.lock_back(cloak)))
    face = {"ancestry": {"caucasian": 0.86, "asian": 0.10, "african": 0.04}, "skin": ["#d9b49a"], "hair": "elvs_grump_hair",
            "hair_colors": ["#6a5a48"], "eye_colors": ["#4b6070"], "beard": "beard_s4_05_wavy_wedge",
            "morph": {"age": 0.66, "muscle": 0.62, "weight": 0.52, "proportions": 0.50}}
    out = hero_outfit("PF-08", HEROES["boss_brann_pf08"][2],
                      {"head": f"{px}_speaker_hat", "torso": f"{px}_turned_coat", "gloves": f"{px}_mitts", "legs": f"{px}_breeks",
                       "feet": f"{px}_wading_boots", "back": f"{px}_speaker_cloak"},
                      leader_hold("PF-08"), face)
    return items, {"boss_brann_pf08": out}


BUILDERS: Dict[str, Callable[[str], Tuple[List[Dict[str, Any]], Dict[str, Any]]]] = {
    "boss_shadow_abbot_bf11": build_shadow_abbot,
    "boss_old_woman_crow_bf12": build_old_woman_crow,
    "boss_laughs_at_walls_bf12": build_laughs_at_walls,
    "boss_brann_pf08": build_brann,
}


def _worker(tid: str):
    s = HEROES[tid][1]
    with ob.scope():
        set_body("mpfb_male" if s == "m" else "mpfb_female")
        return BUILDERS[tid](s)


def audit(res: Dict[str, Tuple[List[Dict[str, Any]], Dict[str, Any]]]) -> None:
    props = {}
    for f in ("props.json", "godot_native_props.json"):
        for p in json.loads((GCD / f).read_text(encoding="utf-8")).get("props", []):
            props[p["id"]] = p
    for tid, (items, outs) in res.items():
        code, s, _label = HEROES[tid]
        band = _band(code)
        assert tid in band["ranks"]["boss"], f"{tid} is not a boss tier of {code} in the registry"
        imap = {it["id"]: it for it in items}
        assert len(imap) == len(items), f"duplicate ids in {tid}"
        o = outs[tid]
        sig = [it for it in items if it.get("signature")]
        assert len(sig) == 1, f"{tid}: {len(sig)} signature pieces"
        for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
            assert o[sl] in imap and imap[o[sl]]["slot"] == sl and o[sl].startswith(f"bdt_{s}_hero_"), f"{tid}.{sl}"
        for hk, pid in (o.get("hold") or {}).items():
            assert pid in props and ob.hand_fits(props[pid], hk), f"hold {tid}.{hk}={pid}"
        for it in items:
            gp = GCD / it["glb"]
            assert gp.exists() and gp.with_suffix(".gshapes.bin").exists(), gp
            j, b = glbio.read_glb(gp.read_bytes())
            pr = j["meshes"][0]["primitives"][0]
            for a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0"):
                assert a in pr["attributes"], f"{it['id']} lacks {a}"
            sizes = []
            for im in j.get("images", []):
                v = j["bufferViews"][im["bufferView"]]
                o = v.get("byteOffset", 0)
                sizes.append(tuple(glbio.Image.open(glbio.io.BytesIO(b[o:o + v["byteLength"]])).size))
            if it.get("signature"):
                assert sizes and max(w for w, _h in sizes) == 2048, f"{it['id']}: signature textures {sizes}"
                print(f"[audit] {tid}: signature {it['id']} images {sizes}")
            else:
                assert not sizes or max(w for w, _h in sizes) <= 1024, f"{it['id']}: textures {sizes}"
        print(f"[audit] {tid} ({s}): {len(items)} pieces OK")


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
    audit(res)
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
                                manifest_stem="z_outlaw_w3a_heroes", tier_patches=patches)
    return 0


if __name__ == "__main__":
    sys.exit(main())
