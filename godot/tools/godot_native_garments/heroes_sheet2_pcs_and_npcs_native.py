#!/usr/bin/env python3
"""Godot-Native Named NPC & PC Builder — Sheet 2 (`13`, `15`, `06`, `18`, `11`, `08`).

Builds 6 bespoke M+F 1K PBR wardrobes (`6 x 6 slots x 2 bodies = 72` `.glb`s):
  1. `pc_yuni_alchemist_13` (`yuni`, `0.0`, `pc`):
       Large gold disc earrings, sleeveless ivory halter w/ crimson diagonal sash,
       turquoise arm bands, cream bracers, twin glowing cyan belt vials (L) + leather satchel (R),
       layered cream/teal/plum embroidered skirt, strapped sandals.
  2. `pc_voth_caravaneer_m_15` (`chichani`, `0.0`, `pc` — ethnically Chichani):
       Crimson cowl, ornate gold right pauldron, cream short-sleeved tunic w/ brown chest strap,
       dark slate forearm sleeves, gold-turquoise belt w/ circular sun-compass disc (L),
       crimson tabard over cream gold-embroidered split skirt, riding boots.
  3. `pc_voth_caravaneer_f_06` (`chichani`, `0.0`, `pc` — ethnically Chichani):
       Crimson cowl + flowing gold-hemmed crimson split back cape, sculpted ivory-and-gold
       enamel cuirass, layered pauldrons, vambraces & articulated greaves, circular gold-turquoise
       astrolabe hip disc (L), cream embroidered front tabard.
  4. `hero_izani_noblewoman_18` (`izani`, `0.0`, `important_npc`):
       Monumental golden sunburst/crescent halo-headdress inlaid w/ turquoise, crimson-plum & gold
       shoulder mantle over sweeping peacock-teal wide-sleeved court robe parted over an
       ivory-and-gold solar under-gown, gold-turquoise waist belt & court train.
  5. `pc_arcology_diver_11` (`catch_twins_caravaneers`, `0.0`, `pc`):
       Deep crimson hood over bronze/iron gas-mask respirator w/ 3 glowing cyan lenses,
       cream salvage coat w/ crossed leather harness & chest regulator, glowing cyan cylindrical
       forearm energy-coil gauntlet (R), 3 glowing cyan belt vials, split cream-and-plum coat.
  6. `pc_historian_monk_08` (`historians`, `0.0`, `pc`):
       Shaved bald head w/ turquoise brow/scalp runes & drop earrings, oversized 12-bead dark-bronze
       prayer-bead mala w/ turquoise medallion, sleeveless ivory monastic bodice w/ draped saffron
       shoulder shawl, glowing cyan-inlaid right bracer, purple-and-gold layered monastic skirt.

Writes isolated `out/z_heroes_sheet2_pcs_npcs_manifest.json` via `tier_patches`.
"""
from __future__ import annotations

import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Sequence

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, collar_disc  # noqa: E402
from garments.types.limbs import sleeves, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import hood, sculpted_faceplate  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402
from garments.types import armor  # noqa: E402
from sculpted_hero_kit import open_split_coat, pointed_tasset_apron, sweeping_bell_gown  # noqa: E402

from heroes_xanadu_iziz_guild_native import (  # noqa: E402
    _belt_lantern_vial,
    _box_slab,
    _cyl_part,
    _ribbon_strip,
    _split_front_apron_and_skirts,
    _waist_belt_parts,
)


S2_HEX: Dict[str, str] = {
    "s2_ivory":        "#ede3ce",
    "s2_cream_warm":   "#e2d2b3",
    "s2_crimson":      "#822338",
    "s2_plum":         "#56264a",
    "s2_purple":       "#5c3668",
    "s2_teal":         "#237074",
    "s2_teal_deep":    "#195058",
    "s2_indigo":       "#2d3246",
    "s2_saffron":      "#d99532",
    "s2_gold":         "#d4a644",
    "s2_brass":        "#ae7d34",
    "s2_bronze_dark":  "#4c3a2c",
    "s2_steel":        "#525964",
    "s2_cyan":         "#58f5e8",
    "s2_turq":         "#3bc6be",
    "s2_leather":      "#6e4326",
    "s2_leather_dark": "#3b2519",
    "s2_bead_dark":    "#3c312b",
}

S2_PATTERNS: Dict[str, str] = {
    "s2_sun":      "iziz/clavus-sun-orb",
    "s2_scroll":   "iziz/agbada-scroll-bazin",
    "s2_gilt":     "iziz/gilt",
    "s2_yuni":     "yuni/eucalyptus-opal-bazin",
    "s2_voth_fil": "voth/filigree-crimson",
    "s2_voth_dia": "voth/blitrit-diamond-brocade",
    "s2_hist_man": "historians/longsong-mandala-brocade",
    "s2_hist_kes": "historians/saffron-kesa-patchwork",
    "s2_xan_peac": "xanadu/peacock-band",
    "s2_damasc":   "xanadu/chahar-aina-damascened",
}


def _c(
    gid: str,
    label: str,
    slot: str,
    parts: List[Any],
    culture: str,
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    return gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=culture,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )


def _make_paints() -> Dict[str, Any]:
    return {
        "ivory_sun": P(
            "s2_ivory", 0.04,
            bands=[B("bottom", 0.0, 0.22, "s2_gilt", "s2_gold", "s2_ivory", 0.20)],
            fabric="cloth.silk",
        ),
        "ivory_plate": P(
            "s2_ivory", 0.04,
            bands=[B("bottom", 0.0, 0.18, "s2_gilt", "s2_gold", "s2_ivory", 0.16)],
            fabric="leather.cuir_bouilli",
        ),
        "cream_plain": P("s2_cream_warm", 0.05, fabric="cloth.silk.slub"),
        "crimson_broc": P(
            "s2_crimson", 0.05,
            bands=[B("bottom", 0.0, 0.24, "s2_voth_fil", "s2_gold", "s2_crimson", 0.22)],
            fabric="cloth.brocade.damask",
        ),
        "crimson_cowl": P("s2_crimson", 0.06, fabric="cloth.silk.shot"),
        "plum_robe": P(
            "s2_plum", 0.05,
            bands=[B("bottom", 0.0, 0.24, "s2_hist_man", "s2_gold", "s2_plum", 0.22)],
            fabric="cloth.brocade.damask",
        ),
        "purple_monk": P(
            "s2_purple", 0.05,
            bands=[B("bottom", 0.0, 0.26, "s2_hist_man", "s2_gold", "s2_purple", 0.24)],
            fabric="cloth.silk.shot",
        ),
        "teal_court": P(
            "s2_teal", 0.05,
            bands=[B("bottom", 0.0, 0.24, "s2_xan_peac", "s2_gold", "s2_teal_deep", 0.24)],
            fabric="cloth.silk.shot",
        ),
        "saffron_shawl": P(
            "s2_saffron", 0.05,
            bands=[B("bottom", 0.0, 0.24, "s2_hist_man", "s2_ivory", "s2_saffron", 0.20)],
            fabric="cloth.silk",
        ),
        "indigo": P("s2_indigo", 0.06, fabric="cloth.silk.slub"),
        "gold": P(
            "s2_gold", 0.04,
            panels=[PN(0.05, 0.95, "s2_damasc", "s2_brass", "s2_gold", 0.18)],
            fabric="metal.gold",
        ),
        "brass": P("s2_brass", 0.04, fabric="metal.bronze.cast"),
        "bronze_dark": P("s2_bronze_dark", 0.05, fabric="metal.bronze.cast"),
        "steel": P("s2_steel", 0.04, fabric="metal.steel.brushed"),
        "cyan_glow": P("s2_cyan", 0.02, fabric="glass.moonglass"),
        "turq_gem": P("s2_turq", 0.03, fabric="rock.turquoise.vein"),
        "leather": P(
            "s2_leather", 0.06,
            bands=[B("bottom", 0.0, 0.24, "s2_gilt", "s2_gold", "s2_leather", 0.16)],
            fabric="leather.calf.tooled",
        ),
        "leather_dark": P("s2_leather_dark", 0.06, fabric="leather.polished"),
        "bead_dark": P("s2_bead_dark", 0.05, fabric="metal.bronze.cast"),
    }


def _astrolabe_hip_disc(prefix: str, center: Sequence[float], normal: Sequence[float], pt: Dict[str, Any]) -> List[Part]:
    """Ornate circular gold-and-turquoise sun-compass / astrolabe disc hanging at hip."""
    c = np.asarray(center, dtype=np.float64)
    n = np.asarray(normal, dtype=np.float64)
    n /= max(float(np.linalg.norm(n)), 1e-8)
    u = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    return [
        rosette(f"{prefix}_disc_gold", c, n, u, 0.062, pt["gold"], n=18, thick=0.012, rigid_joint="Hips"),
        rosette(f"{prefix}_disc_turq", c + n * 0.008, n, u, 0.034, pt["turq_gem"], n=14, thick=0.008, rigid_joint="Hips"),
        rosette(f"{prefix}_disc_boss", c + n * 0.014, n, u, 0.014, pt["gold"], n=10, thick=0.006, rigid_joint="Hips"),
    ]


# ===========================================================================================================
# 1. #13 — YUNI PC (`pc_yuni_alchemist_13`)
# ===========================================================================================================

def build_yuni13(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s2y13_{s}"

    # HEAD: Large gold disc earrings + delicate brow-circlet
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = []
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        ec = a_mid + up * (0.28 * h_sp) + left * (sgn * 0.094) - bk * 0.004
        hd.append(rosette(f"{pref}_ear_{tag}", ec, left * sgn, up, 0.028, pt["gold"], n=14, thick=0.006, rigid_joint="Head"))
        hd.append(rosette(f"{pref}_ear_g_{tag}", ec + left * (sgn * 0.004), left * sgn, up, 0.012, pt["turq_gem"], n=10, thick=0.005, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", "Yuni PC Gold Disc Earrings (#13)", "head", hd, "yuni", covers_hair=False, covers_face=False))

    # TORSO: Sleeveless ivory bodice + crimson diagonal sash + belt + twin cyan vials (L) + satchel (R) + layered cream/teal/plum skirt
    z_top = core.TOP - 0.025
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.16
    tp: List[Part] = [
        torso_tube(f"{pref}_bodice", z_top, z_w - 0.02, ease=0.028, paint=pt["ivory_sun"], n=44, rows=14),
    ]
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    sash_pts = [
        [float(c_ch[0]) + 0.125, float(c_ch[1]) - 0.095, z_top - 0.008],
        [float(c_ch[0]) + 0.010, float(c_ch[1]) - 0.142, core.CHEST - 0.005],
        [float(c_w[0]) - 0.120, float(c_w[1]) - 0.125, z_w + 0.020],
    ]
    tp.append(_ribbon_strip(f"{pref}_sash", sash_pts, [0.068, 0.074, 0.064], [0.0, -1.0, 0.0], pt["crimson_broc"], thick=0.007))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.030, pt))
    tp.extend(sweeping_bell_gown(f"{pref}_skirt", z_w + 0.005, z_bot, ease=0.020, p_outer=pt["ivory_sun"], p_inner_panel=pt["teal_court"], flare_bot=0.140))
    # Plum flanking over-panels at hips
    c_hip = spine_at(z_w)
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        p_pts = [
            [float(c_hip[0]) + sgn * 0.155, float(c_hip[1]) - 0.02, z_w - 0.01],
            [float(c_hip[0]) + sgn * 0.215, float(c_hip[1]) - 0.01, z_w * 0.5 + z_bot * 0.5],
            [float(c_hip[0]) + sgn * 0.265, float(c_hip[1]) + 0.01, z_bot + 0.04],
        ]
        tp.append(_ribbon_strip(f"{pref}_hip_panel_{tag}", p_pts, [0.11, 0.14, 0.16], [sgn, 0.0, 0.0], pt["crimson_broc"], thick=0.006))
    # Twin glowing cyan vials on LEFT hip (+X) & leather assay satchel on RIGHT hip (-X)
    tp.extend(_belt_lantern_vial(f"{pref}_vial_L1", [float(c_hip[0]) + 0.155, float(c_hip[1]) - 0.062, z_w - 0.032], 0.132, 0.022, pt["brass"], pt["cyan_glow"]))
    tp.extend(_belt_lantern_vial(f"{pref}_vial_L2", [float(c_hip[0]) + 0.186, float(c_hip[1]) - 0.018, z_w - 0.036], 0.124, 0.021, pt["brass"], pt["cyan_glow"]))
    tp.append(_box_slab(f"{pref}_satchel_R", [float(c_hip[0]) - 0.175, float(c_hip[1]) - 0.025, z_w - 0.095], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], [-1.0, 0.0, 0.0], 0.055, 0.068, 0.025, pt["leather"], rigid_joint="Hips"))
    items.append(_c(f"{pref}_torso", "Yuni PC Embroidered Bodice, Sash & Vial Skirt (#13)", "torso", tp, "yuni", open_torso=True))

    # GLOVES: Cream forearm bracers w/ gold & turquoise cuff bands
    gl = list(full_gloves(f"{pref}_glv", pt["cream_plain"], pt["leather"], f0=0.58, ease=0.014, ring_paint=pt["turq_gem"]))
    items.append(_c(f"{pref}_gloves", "Yuni PC Cream & Turquoise Bracers (#13)", "gloves", gl, "yuni"))

    # LEGS: Teal-indigo cropped under-trousers
    lg = list(trousers(f"{pref}_legs", pt["teal_court"], ease=0.020, bag=0.025))
    items.append(_c(f"{pref}_legs", "Yuni PC Teal Under-Trousers (#13)", "legs", lg, "yuni", legged=True))

    # FEET: Strapped leather desert ankle-boots (zero shin-gap)
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather"], top=0.30, wraps=3, wrap_paint=pt["gold"], cuff_paint=pt["turq_gem"]))
    items.append(_c(f"{pref}_feet", "Yuni PC Strapped Desert Sandals (#13)", "feet", ft, "yuni", legged=True))

    # BACK: Draped crimson-plum shoulder scarf-tail
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(
        f"{pref}_scarf_tail",
        [[float(c_bk[0]) + 0.06, float(c_bk[1]) + 0.11, z_top - 0.01], [float(c_bk[0]) + 0.04, float(c_bk[1]) + 0.13, core.CHEST - 0.06], [float(c_bk[0]) + 0.02, float(c_bk[1]) + 0.14, z_w - 0.02]],
        [0.12, 0.15, 0.13], [0.0, 1.0, 0.0], pt["crimson_broc"], thick=0.006,
    )]
    items.append(_c(f"{pref}_back", "Yuni PC Draped Crimson Scarf-Tail (#13)", "back", bp, "yuni"))
    return items


# ===========================================================================================================
# 2. #15 — VOTHIC CARAVANEER PC MALE (`pc_voth_caravaneer_m_15`, Ethnically Chichani)
# ===========================================================================================================

def build_voth15(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s2v15_{s}"

    # HEAD: Minimal gold ear-studs (leaves black Chichani topknot exposed)
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd = [
        rosette(f"{pref}_ear_L", a_mid + up * (0.34 * h_sp) + left * (-0.086), -left, up, 0.008, pt["gold"], n=8, thick=0.004, rigid_joint="Head"),
        rosette(f"{pref}_ear_R", a_mid + up * (0.34 * h_sp) + left * (0.086), left, up, 0.008, pt["gold"], n=8, thick=0.004, rigid_joint="Head"),
    ]
    items.append(_c(f"{pref}_head", "Vothic Caravaneer Gold Ear-Studs (#15)", "head", hd, "chichani", covers_hair=False, covers_face=False))

    # TORSO: Crimson cowl + gold single right pauldron + cream short-sleeve tunic + diagonal strap + astrolabe hip disc + crimson tabard over cream skirt
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.16
    tp: List[Part] = [
        torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.022, paint=pt["ivory_sun"], n=48, rows=14),
        collar_disc(f"{pref}_cowl", 0.135, pt["crimson_cowl"], drop=0.085, rows=7, n=40),
        armor.pauldron(f"{pref}_pld_R", R, pt["gold"], reach=0.36, ease=0.026, flare_end=1.10),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.022, pt["ivory_sun"], ease_end=0.018, rows=10, n=20))
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    strap_pts = [
        [float(c_ch[0]) - 0.125, float(c_ch[1]) - 0.100, z_top - 0.020],
        [float(c_ch[0]) - 0.010, float(c_ch[1]) - 0.148, core.CHEST - 0.010],
        [float(c_w[0]) + 0.115, float(c_w[1]) - 0.130, z_w + 0.025],
    ]
    tp.append(_ribbon_strip(f"{pref}_strap", strap_pts, [0.044, 0.048, 0.044], [0.0, -1.0, 0.0], pt["leather"], thick=0.007))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.034, pt))
    tp.append(open_split_coat(f"{pref}_skirt", z_w + 0.005, z_bot, ease=0.024, p_coat=pt["ivory_sun"], front_gap_rad=0.58, flare_bot=0.115))
    tp.append(pointed_tasset_apron(f"{pref}_tabard", z_w + 0.005, z_bot + 0.08, y_offset=0.165, width_top=0.135, width_mid=0.165, paint=pt["crimson_broc"]))
    c_hip = spine_at(z_w)
    tp.extend(_astrolabe_hip_disc(f"{pref}_astro", [float(c_hip[0]) + 0.175, float(c_hip[1]) - 0.035, z_w - 0.075], [0.95, -0.30, 0.0], pt))
    items.append(_c(f"{pref}_torso", "Vothic Caravaneer Tunic, Pauldron & Tabard (#15)", "torso", tp, "chichani"))

    # GLOVES: Dark slate forearm sleeves + gold-rimmed riding gloves
    gl = list(full_gloves(f"{pref}_glv", pt["indigo"], pt["leather_dark"], f0=0.40, ease=0.016, ring_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", "Vothic Caravaneer Slate Bracers & Gloves (#15)", "gloves", gl, "chichani"))

    # LEGS: Dark indigo riding breeches
    lg = list(trousers(f"{pref}_legs", pt["indigo"], ease=0.022, bag=0.030))
    items.append(_c(f"{pref}_legs", "Vothic Caravaneer Riding Breeches (#15)", "legs", lg, "chichani", legged=True))

    # FEET: Brown leather riding boots w/ gold straps
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather"], top=0.40, wraps=2, wrap_paint=pt["gold"], cuff_paint=pt["brass"]))
    items.append(_c(f"{pref}_feet", "Vothic Caravaneer Riding Boots (#15)", "feet", ft, "chichani", legged=True))

    # BACK: Draped crimson-plum shoulder capelet tail
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(
        f"{pref}_cape",
        [[float(c_bk[0]), float(c_bk[1]) + 0.115, z_top - 0.02], [float(c_bk[0]), float(c_bk[1]) + 0.145, core.CHEST - 0.06], [float(c_bk[0]), float(c_bk[1]) + 0.165, z_w - 0.08]],
        [0.24, 0.30, 0.34], [0.0, 1.0, 0.0], pt["crimson_broc"], thick=0.006,
    )]
    items.append(_c(f"{pref}_back", "Vothic Caravaneer Crimson Capelet (#15)", "back", bp, "chichani"))
    return items


# ===========================================================================================================
# 3. #06 — VOTHIC CARAVANEER PC FEMALE (`pc_voth_caravaneer_f_06`, Ethnically Chichani)
# ===========================================================================================================

def build_voth06(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s2v06_{s}"

    # HEAD: Delicate gold brow-band & beaded crown-pin (leaves high Chichani ponytail exposed)
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd = [
        rosette(f"{pref}_brow_gem", a_mid + up * (0.64 * h_sp) - bk * 0.106, -bk, left, 0.014, pt["gold"], n=10, thick=0.006, rigid_joint="Head"),
        rosette(f"{pref}_brow_turq", a_mid + up * (0.64 * h_sp) - bk * 0.111, -bk, left, 0.008, pt["turq_gem"], n=10, thick=0.005, rigid_joint="Head"),
    ]
    items.append(_c(f"{pref}_head", "Vothic Caravaneer Gold Hair-Circlet (#06)", "head", hd, "chichani", covers_hair=False, covers_face=False))

    # TORSO: Crimson cowl + sculpted ivory-and-gold enamel breastplate + layered ivory/gold pauldrons + astrolabe hip disc + ivory-gold tabard
    z_top = core.TOP - 0.014
    z_w = core.WAIST
    z_knee = core.KNEE + 0.06
    tp: List[Part] = [
        torso_tube(f"{pref}_cuirass", z_top, z_w - 0.02, ease=0.022, paint=pt["ivory_plate"], n=48, rows=14),
        collar_disc(f"{pref}_cowl", 0.130, pt["crimson_cowl"], drop=0.080, rows=7, n=40),
    ]
    for side in (L, R):
        tp.append(armor.pauldron(f"{pref}_pld_{side}", side, pt["ivory_plate"], reach=0.38, ease=0.026, flare_end=1.10))
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.020, pt["crimson_cowl"], ease_end=0.016, rows=10, n=18))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.032, pt))
    tp.append(open_split_coat(f"{pref}_tassets", z_w + 0.005, z_knee + 0.02, ease=0.024, p_coat=pt["ivory_sun"], front_gap_rad=0.68, flare_bot=0.085))
    tp.append(pointed_tasset_apron(f"{pref}_tabard", z_w + 0.005, z_knee - 0.02, y_offset=0.162, width_top=0.135, width_mid=0.155, paint=pt["ivory_sun"]))
    c_hip = spine_at(z_w)
    tp.extend(_astrolabe_hip_disc(f"{pref}_astro", [float(c_hip[0]) + 0.172, float(c_hip[1]) - 0.045, z_w - 0.070], [0.92, -0.38, 0.0], pt))
    items.append(_c(f"{pref}_torso", "Vothic Caravaneer Ivory-Gold Cuirass & Pauldrons (#06)", "torso", tp, "chichani"))

    # GLOVES: Ivory-and-gold enameled vambraces & riding gauntlets
    gl = list(full_gloves(f"{pref}_glv", pt["ivory_plate"], pt["leather_dark"], f0=0.48, ease=0.018, knuckle_paint=pt["gold"], ring_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", "Vothic Caravaneer Ivory-Gold Vambraces (#06)", "gloves", gl, "chichani"))

    # LEGS: Dark indigo under-trousers
    lg = list(trousers(f"{pref}_legs", pt["indigo"], ease=0.020, bag=0.022))
    items.append(_c(f"{pref}_legs", "Vothic Caravaneer Under-Trousers (#06)", "legs", lg, "chichani", legged=True))

    # FEET: Tall ivory-and-gold articulated greave-boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["ivory_plate"], top=0.52, wraps=2, wrap_paint=pt["gold"], cuff_paint=pt["crimson_cowl"]))
    items.append(_c(f"{pref}_feet", "Vothic Caravaneer Ivory-Gold Greave-Boots (#06)", "feet", ft, "chichani", legged=True))

    # BACK: Long flowing crimson-plum split back cape w/ gold hem
    c_bk = spine_at(core.CHEST)
    z_cape_bot = core.ANKLE + 0.18
    bp = [_ribbon_strip(
        f"{pref}_cape",
        [
            [float(c_bk[0]), float(c_bk[1]) + 0.120, z_top - 0.015],
            [float(c_bk[0]), float(c_bk[1]) + 0.155, core.CHEST - 0.08],
            [float(c_bk[0]), float(c_bk[1]) + 0.195, z_w - 0.10],
            [float(c_bk[0]), float(c_bk[1]) + 0.240, z_cape_bot],
        ],
        [0.26, 0.36, 0.46, 0.56], [0.0, 1.0, 0.0], pt["crimson_broc"], thick=0.007,
    )]
    items.append(_c(f"{pref}_back", "Vothic Caravaneer Flowing Crimson Cape (#06)", "back", bp, "chichani"))
    return items


# ===========================================================================================================
# 4. #18 — IZANI NOBLEWOMAN (`hero_izani_noblewoman_18`)
# ===========================================================================================================

def build_izani18(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Intensive Quality Pass: Izani Solar-Halo Noblewoman (#18)."""
    items: List[Dict[str, Any]] = []
    pref = f"s2i18_{s}"

    # Pure bright ivory & rich peacock-teal court paints specifically tuned for #18
    p_ivory_pure = P("s2_ivory", 0.02, bands=[B("bottom", 0.0, 0.20, "s2_gilt", "s2_gold", "s2_ivory", 0.18)], fabric="cloth.silk")
    p_teal_rich = P("s2_teal", 0.04, bands=[B("bottom", 0.0, 0.22, "s2_xan_peac", "s2_gold", "s2_teal_deep", 0.22)], fabric="cloth.silk.shot")

    # HEAD: Intricate Openwork Golden Sunburst Halo Headdress w/ 11 radial spokes, recessed dark-teal arc & 9 beaded turquoise cabochons
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    halo_c = a_mid + up * (0.76 * h_sp) + bk * 0.022
    hd: List[Part] = [
        # Recessed inner deep-indigo/teal crescent backing
        rosette(f"{pref}_halo_back", halo_c, fwd, left, 0.162, pt["indigo"], n=28, thick=0.012, rigid_joint="Head"),
        rosette(f"{pref}_halo_inner_gold", halo_c + fwd * 0.008, fwd, left, 0.112, pt["gold"], n=22, thick=0.010, rigid_joint="Head"),
        # Delicate jeweled brow diadem + central forehead drop
        rosette(f"{pref}_brow_drop", a_mid + up * (0.64 * h_sp) + fwd * 0.114, fwd, left, 0.014, pt["gold"], n=10, thick=0.008, rigid_joint="Head"),
        rosette(f"{pref}_brow_turq", a_mid + up * (0.64 * h_sp) + fwd * 0.119, fwd, left, 0.008, pt["turq_gem"], n=10, thick=0.006, rigid_joint="Head"),
    ]
    # Thick sculpted outer golden halo arch rim
    rim_pts = []
    for k in range(25):
        ang = math.radians(-105.0 + 210.0 * (k / 24.0))
        rim_pts.append(halo_c + fwd * 0.010 + left * (math.sin(ang) * 0.172) + up * (math.cos(ang) * 0.172))
    hd.append(lib.capped_tube(f"{pref}_halo_outer_rim", rim_pts, 0.013, 0.013, pt["gold"], n=10, rigid_joint="Head"))
    # 11 radial golden sunburst spokes fanning from inner ring to outer arch
    for k in range(11):
        ang = math.radians(-90.0 + 180.0 * (k / 10.0))
        d_v = left * math.sin(ang) + up * math.cos(ang)
        hd.append(_cyl_part(f"{pref}_spoke_{k}", halo_c + fwd * 0.012 + d_v * 0.104, halo_c + fwd * 0.012 + d_v * 0.172, 0.006, 0.005, pt["gold"], n=8, rigid_joint="Head"))
    # 9 gleaming turquoise cabochons framed in gold bezels arcing across the halo rim
    for k in range(9):
        ang = math.radians(-82.0 + 164.0 * (k / 8.0))
        gc = halo_c + fwd * 0.018 + left * (math.sin(ang) * 0.152) + up * (math.cos(ang) * 0.152)
        hd.append(rosette(f"{pref}_gem_bezel_{k}", gc, fwd, left, 0.017, pt["gold"], n=10, thick=0.009, rigid_joint="Head"))
        hd.append(rosette(f"{pref}_gem_turq_{k}", gc + fwd * 0.005, fwd, left, 0.011, pt["turq_gem"], n=10, thick=0.007, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", "Izani Noblewoman Openwork Golden Sunburst Halo (#18)", "head", hd, "izani", covers_hair=False, covers_face=False))

    # TORSO: Crimson-gold scalloped shoulder mantle + jeweled indigo V-plastron + sweeping peacock-teal wide bell-sleeve court robe over pure ivory solar gown
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_hem = core.ANKLE + 0.03
    tp: List[Part] = [
        torso_tube(f"{pref}_bodice", z_top, z_w - 0.01, ease=0.020, paint=pt["indigo"], n=48, rows=14),
        collar_disc(f"{pref}_mantle", 0.175, pt["crimson_broc"], drop=0.135, rows=9, n=48),
        collar_disc(f"{pref}_mantle_gold_rim", 0.184, pt["gold"], drop=0.140, rows=4, n=48, z_off=-0.010),
    ]
    # Sculpted golden solar chest medallion & V-shaped gold plastron trim
    c_ch = spine_at(core.CHEST)
    tp.append(rosette(f"{pref}_chest_sun", [float(c_ch[0]), float(c_ch[1]) - 0.148, core.CHEST + 0.035], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.036, pt["gold"], n=16, thick=0.012, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_chest_turq", [float(c_ch[0]), float(c_ch[1]) - 0.156, core.CHEST + 0.035], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.018, pt["turq_gem"], n=12, thick=0.008, rigid_joint="Spine2"))
    # Dramatic wide sweeping peacock-teal bell-sleeves
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.030, p_teal_rich, ease_end=0.082, rows=14, n=24, wide=True))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.030, pt))
    tp.extend(sweeping_bell_gown(f"{pref}_gown", z_w + 0.005, z_hem, ease=0.022, p_outer=p_teal_rich, p_inner_panel=p_ivory_pure, flare_bot=0.210))
    # Raised golden solar-orb emblem stitched cleanly onto the front ivory gown panel
    c_hip = spine_at(z_w - 0.24)
    tp.append(rosette(f"{pref}_gown_sun_ring", [float(c_hip[0]), float(c_hip[1]) - 0.195, z_w - 0.24], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.058, pt["gold"], n=18, thick=0.007, rigid_joint="Hips"))
    tp.append(rosette(f"{pref}_gown_sun_core", [float(c_hip[0]), float(c_hip[1]) - 0.200, z_w - 0.24], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.024, pt["turq_gem"], n=14, thick=0.006, rigid_joint="Hips"))
    items.append(_c(f"{pref}_torso", "Izani Noblewoman Peacock-Teal & Solar Ivory Court Gown (#18)", "torso", tp, "izani"))

    # GLOVES: Delicate gold wrist-cuffs & ivory court sleeves
    gl = list(full_gloves(f"{pref}_glv", pt["gold"], p_ivory_pure, f0=0.80, ease=0.012, ring_paint=pt["turq_gem"]))
    items.append(_c(f"{pref}_gloves", "Izani Noblewoman Gold Court Cuffs (#18)", "gloves", gl, "izani"))

    # LEGS: Ivory silk under-skirt lining
    lg = list(trousers(f"{pref}_legs", pt["cream_plain"], ease=0.020, bag=0.024))
    items.append(_c(f"{pref}_legs", "Izani Noblewoman Silk Under-Skirt (#18)", "legs", lg, "izani", legged=True))

    # FEET: Gold-piped court slippers
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["gold"], top=0.18, wraps=1, wrap_paint=p_teal_rich))
    items.append(_c(f"{pref}_feet", "Izani Noblewoman Gilded Court Slippers (#18)", "feet", ft, "izani", legged=True))

    # BACK: Sweeping peacock-teal & gold court train
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(
        f"{pref}_train",
        [
            [float(c_bk[0]), float(c_bk[1]) + 0.125, z_top - 0.015],
            [float(c_bk[0]), float(c_bk[1]) + 0.165, core.CHEST - 0.10],
            [float(c_bk[0]), float(c_bk[1]) + 0.215, z_w - 0.12],
            [float(c_bk[0]), float(c_bk[1]) + 0.285, z_hem + 0.02],
        ],
        [0.32, 0.46, 0.60, 0.76], [0.0, 1.0, 0.0], p_teal_rich, thick=0.007,
    )]
    items.append(_c(f"{pref}_back", "Izani Noblewoman Peacock-Teal Court Train (#18)", "back", bp, "izani"))
    return items


# ===========================================================================================================
# 5. #11 — ARCOLOGY DIVER (`pc_arcology_diver_11`)
# ===========================================================================================================

def build_diver11(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s2d11_{s}"

    # HEAD: Deep crimson hood + sculpted bronze/dark-iron respirator mask w/ 3 glowing cyan lenses
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd = [hood(f"{pref}_hood", pt["crimson_cowl"], ease=0.022)]
    hd.append(sculpted_faceplate(f"{pref}_mask", pt["bronze_dark"], ease=0.012))
    # 3 glowing cyan respirator lenses (2 eyes + lower mouth filter, cleanly in front of faceplate)
    eye_z = a_mid + up * (0.48 * h_sp) + fwd * 0.126
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        ec = eye_z + left * (sgn * 0.030)
        hd.append(rosette(f"{pref}_lens_rim_{tag}", ec - fwd * 0.002, fwd, left, 0.020, pt["brass"], n=12, thick=0.012, rigid_joint="Head"))
        hd.append(rosette(f"{pref}_lens_glow_{tag}", ec + fwd * 0.005, fwd, left, 0.015, pt["cyan_glow"], n=12, thick=0.008, rigid_joint="Head"))
    mouth_c = a_mid + up * (0.24 * h_sp) + fwd * 0.130
    hd.append(rosette(f"{pref}_mouth_rim", mouth_c - fwd * 0.002, fwd, left, 0.025, pt["brass"], n=12, thick=0.014, rigid_joint="Head"))
    hd.append(rosette(f"{pref}_mouth_glow", mouth_c + fwd * 0.006, fwd, left, 0.017, pt["cyan_glow"], n=12, thick=0.009, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", "Arcology Diver Crimson Hood & 3-Lens Cyan Respirator (#11)", "head", hd, "catch_twins_caravaneers", covers_hair=True, covers_face=True))

    # TORSO: Cream salvage coat + crossed leather harness w/ bronze chest regulator + ivory left pauldron + 3 cyan belt vials + split cream/plum coat
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.15
    tp: List[Part] = [
        torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.024, paint=pt["ivory_sun"], n=48, rows=14),
        collar_disc(f"{pref}_cowl", 0.125, pt["crimson_cowl"], drop=0.075, rows=6, n=38),
        armor.pauldron(f"{pref}_pld_R", R, pt["ivory_plate"], reach=0.34, ease=0.026, flare_end=1.08),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.024, pt["ivory_sun"], ease_end=0.020, rows=12, n=20))
    # Crossed leather harness + central bronze chest regulator disc
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        s_pts = [
            [float(c_ch[0]) + sgn * 0.125, float(c_ch[1]) - 0.100, z_top - 0.025],
            [float(c_ch[0]) + sgn * 0.010, float(c_ch[1]) - 0.150, core.CHEST - 0.010],
            [float(c_w[0]) - sgn * 0.110, float(c_w[1]) - 0.130, z_w + 0.025],
        ]
        tp.append(_ribbon_strip(f"{pref}_harn_{tag}", s_pts, [0.036, 0.040, 0.036], [0.0, -1.0, 0.0], pt["leather"], thick=0.007))
    tp.append(rosette(f"{pref}_reg_chest", [float(c_ch[0]), float(c_ch[1]) - 0.158, core.CHEST + 0.01], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.038, pt["brass"], n=14, thick=0.014, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_reg_gem", [float(c_ch[0]), float(c_ch[1]) - 0.168, core.CHEST + 0.01], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.016, pt["crimson_cowl"], n=10, thick=0.008, rigid_joint="Spine2"))

    # Glowing cyan cylindrical energy-coil sleeve mounted around RIGHT upper forearm!
    j_re = J("RightForeArm")
    j_rw = J("RightHand")
    r_dir = j_rw - j_re
    p_coil0 = j_re + r_dir * 0.08
    p_coil1 = j_re + r_dir * 0.56
    tp.append(_cyl_part(f"{pref}_coil_cap0", j_re + r_dir * 0.02, p_coil0, 0.068, 0.072, pt["brass"], n=16, rigid_joint="RightForeArm"))
    tp.append(_cyl_part(f"{pref}_coil_glow", p_coil0, p_coil1, 0.066, 0.066, pt["cyan_glow"], n=18, rigid_joint="RightForeArm"))
    tp.append(_cyl_part(f"{pref}_coil_cap1", p_coil1, j_re + r_dir * 0.62, 0.072, 0.066, pt["brass"], n=16, rigid_joint="RightForeArm"))

    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.036, pt))
    tp.append(open_split_coat(f"{pref}_coat", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["ivory_sun"], front_gap_rad=0.52, flare_bot=0.115))
    tp.append(pointed_tasset_apron(f"{pref}_lappet", z_w + 0.005, z_bot + 0.04, y_offset=0.165, width_top=0.130, width_mid=0.155, paint=pt["plum_robe"]))
    # 3 glowing cyan energy-vials on front-left belt (+X) + salvage pouch
    c_hip = spine_at(z_w)
    tp.extend(_belt_lantern_vial(f"{pref}_vial_1", [float(c_hip[0]) + 0.075, float(c_hip[1]) - 0.135, z_w - 0.032], 0.145, 0.023, pt["brass"], pt["cyan_glow"]))
    tp.extend(_belt_lantern_vial(f"{pref}_vial_2", [float(c_hip[0]) + 0.130, float(c_hip[1]) - 0.105, z_w - 0.036], 0.135, 0.021, pt["brass"], pt["cyan_glow"]))
    tp.extend(_belt_lantern_vial(f"{pref}_vial_3", [float(c_hip[0]) + 0.175, float(c_hip[1]) - 0.055, z_w - 0.040], 0.125, 0.020, pt["brass"], pt["cyan_glow"]))
    items.append(_c(f"{pref}_torso", "Arcology Diver Salvage Coat, Energy-Coil & Vial Belt (#11)", "torso", tp, "catch_twins_caravaneers"))

    # GLOVES: Salvage work gloves w/ brass cuffs
    gl = list(full_gloves(f"{pref}_glv", pt["ivory_plate"], pt["leather_dark"], f0=0.66, ease=0.016, ring_paint=pt["brass"]))
    items.append(_c(f"{pref}_gloves", "Arcology Diver Insulated Salvage Gloves (#11)", "gloves", gl, "catch_twins_caravaneers"))

    # LEGS: Dark slate trousers
    lg = list(trousers(f"{pref}_legs", pt["indigo"], ease=0.024, bag=0.030))
    items.append(_c(f"{pref}_legs", "Arcology Diver Slate Salvage Trousers (#11)", "legs", lg, "catch_twins_caravaneers", legged=True))

    # FEET: Heavy dark-iron & leather salvage boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["bronze_dark"], top=0.40, wraps=2, wrap_paint=pt["brass"], cuff_paint=pt["steel"]))
    items.append(_c(f"{pref}_feet", "Arcology Diver Reinforced Salvage Boots (#11)", "feet", ft, "catch_twins_caravaneers", legged=True))

    # BACK: Compact brass salvage regulator & spare cyan cell on back
    c_bk = spine_at(core.CHEST)
    bx, by, bz = float(c_bk[0]), float(c_bk[1]) + 0.165, float(c_bk[2])
    bp = [
        _box_slab(f"{pref}_bk_pack", [bx, by, bz], [1.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], 0.095, 0.115, 0.036, pt["leather"], rigid_joint="Spine2"),
        _cyl_part(f"{pref}_bk_cell", [bx, by + 0.045, bz + 0.07], [bx, by + 0.045, bz - 0.07], 0.024, 0.024, pt["cyan_glow"], n=12, rigid_joint="Spine2"),
    ]
    items.append(_c(f"{pref}_back", "Arcology Diver Back Salvage Cell-Pack (#11)", "back", bp, "catch_twins_caravaneers"))
    return items


# ===========================================================================================================
# 6. #08 — HISTORY MONK RECRUITABLE PC (`pc_historian_monk_08`)
# ===========================================================================================================

def build_monk08(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s2h08_{s}"

    # HEAD: Shaved bald head (`covers_hair=True`) w/ turquoise brow/scalp rune medallions & drop earrings
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        rosette(f"{pref}_rune_brow", a_mid + up * (0.62 * h_sp) + fwd * 0.104, fwd, left, 0.015, pt["turq_gem"], n=10, thick=0.004, rigid_joint="Head"),
        rosette(f"{pref}_rune_crown", a_mid + up * (0.86 * h_sp) + fwd * 0.068, fwd * 0.6 + up * 0.8, left, 0.018, pt["turq_gem"], n=10, thick=0.004, rigid_joint="Head"),
    ]
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        ec = a_mid + up * (0.28 * h_sp) + left * (sgn * 0.088)
        hd.append(rosette(f"{pref}_ear_{tag}", ec, left * sgn, up, 0.012, pt["turq_gem"], n=8, thick=0.005, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", "History Monk Turquoise Brow-Runes & Drop Earrings (#08)", "head", hd, "historians", covers_hair=True, covers_face=False))

    # TORSO: Sleeveless ivory monastic bodice + giant 12-bead dark-bronze mala w/ turquoise medallion + purple-gold layered monastic skirt + ivory solar front panel
    z_top = core.TOP - 0.022
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.15
    tp: List[Part] = [
        torso_tube(f"{pref}_bodice", z_top, z_w - 0.02, ease=0.028, paint=pt["ivory_sun"], n=44, rows=14),
    ]
    # Oversized 12-bead prayer mala draping around neck & chest
    c_nk = spine_at(z_top)
    n_beads = 12
    for bi in range(n_beads):
        ang = 2.0 * math.pi * (bi / float(n_beads))
        bx = float(c_nk[0]) + math.sin(ang) * 0.128
        by = float(c_nk[1]) - math.cos(ang) * 0.132 - 0.015
        bz = z_top - 0.020 - 0.075 * max(0.0, math.cos(ang))
        is_center = (bi == 0)
        b_rad = 0.032 if is_center else 0.025
        b_paint = pt["turq_gem"] if is_center else pt["bead_dark"]
        tp.append(rosette(f"{pref}_mala_{bi}", [bx, by, bz], [math.sin(ang), -math.cos(ang), -0.2], [0.0, 0.0, 1.0], b_rad, b_paint, n=12, thick=0.030, rigid_joint="Spine2"))

    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.030, pt))
    tp.extend(sweeping_bell_gown(f"{pref}_skirt", z_w + 0.005, z_bot, ease=0.022, p_outer=pt["purple_monk"], p_inner_panel=pt["ivory_sun"], flare_bot=0.150))
    c_hip = spine_at(z_w)
    tp.extend(_astrolabe_hip_disc(f"{pref}_astro", [float(c_hip[0]) - 0.172, float(c_hip[1]) - 0.020, z_w - 0.075], [-0.96, -0.25, 0.0], pt))
    items.append(_c(f"{pref}_torso", "History Monk Giant Mala, Ivory Bodice & Purple Skirt (#08)", "torso", tp, "historians", open_torso=True))

    # GLOVES: Glowing cyan-inlaid bronze right bracer + purple monastic left bracer
    gl = list(full_gloves(f"{pref}_glv", pt["purple_monk"], pt["leather_dark"], f0=0.56, ease=0.015, ring_paint=pt["cyan_glow"]))
    j_re = J("RightForeArm")
    j_rw = J("RightHand")
    r_d = j_rw - j_re
    gl.append(_cyl_part(f"{pref}_cyan_strip", j_re + r_d * 0.25 + [0, -0.035, 0], j_re + r_d * 0.72 + [0, -0.030, 0], 0.014, 0.012, pt["cyan_glow"], n=10, rigid_joint="RightForeArm"))
    items.append(_c(f"{pref}_gloves", "History Monk Cyan-Inlaid Bracer & Cuffs (#08)", "gloves", gl, "historians"))

    # LEGS: Deep purple monastic under-trousers
    lg = list(trousers(f"{pref}_legs", pt["purple_monk"], ease=0.020, bag=0.024))
    items.append(_c(f"{pref}_legs", "History Monk Purple Under-Trousers (#08)", "legs", lg, "historians", legged=True))

    # FEET: Dark monastic strapped ankle-boots (zero shin-gap)
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather_dark"], top=0.30, wraps=3, wrap_paint=pt["brass"], cuff_paint=pt["gold"]))
    items.append(_c(f"{pref}_feet", "History Monk Monastic Sandals (#08)", "feet", ft, "historians", legged=True))

    # BACK: Draped saffron-and-ivory monastic shawl cascading off left shoulder
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(
        f"{pref}_shawl",
        [
            [float(c_bk[0]) + 0.125, float(c_bk[1]) + 0.085, z_top - 0.015],
            [float(c_bk[0]) + 0.160, float(c_bk[1]) + 0.110, core.CHEST - 0.08],
            [float(c_bk[0]) + 0.180, float(c_bk[1]) + 0.125, z_w + 0.030],
            [float(c_bk[0]) + 0.190, float(c_bk[1]) + 0.135, z_w - 0.035],
        ],
        # tucked under the belt: run on to the ankle 13-15 cm behind the spine, it lay inside the bell skirt (whose back
        # stands 24 cm out from the hip down) and the walk swung the skirt through it (the owner's review of 2026-12-14,
        # Monk 08 "sash clips robe")
        [0.14, 0.18, 0.20, 0.20], [0.25, 0.95, 0.0], pt["saffron_shawl"], thick=0.006,
    )]
    items.append(_c(f"{pref}_back", "History Monk Saffron Monastic Shawl (#08)", "back", bp, "historians"))
    return items


# ===========================================================================================================
# 7. OUTFIT RECORDS & MANIFEST EXPORT
# ===========================================================================================================

def _rec(pref: str, role: str, anc: Dict[str, float], skin: str, hc: str, ec: str, hair: str | None, morph: Dict[str, float]) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"{pref}_head",
        "torso": f"{pref}_torso",
        "gloves": f"{pref}_gloves",
        "legs": f"{pref}_legs",
        "feet": f"{pref}_feet",
        "back": f"{pref}_back",
        "role": role,
        "ancestry": anc,
        "skin": [skin],
        "hair_colors": [hc],
        "eye_colors": [ec],
        "morph": morph,
    }
    if hair is not None:
        out["hair"] = hair
    return out


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(S2_HEX, S2_PATTERNS):
        pt = _make_paints()
        set_body("mpfb_male")
        male_items = (
            build_yuni13("m", pt)
            + build_voth15("m", pt)
            + build_voth06("m", pt)
            + build_izani18("m", pt)
            + build_diver11("m", pt)
            + build_monk08("m", pt)
        )
        set_body("mpfb_female")
        female_items = (
            build_yuni13("f", pt)
            + build_voth15("f", pt)
            + build_voth06("f", pt)
            + build_izani18("f", pt)
            + build_diver11("f", pt)
            + build_monk08("f", pt)
        )

    tier_patches = [
        {
            "people_id": "yuni",
            "tier_id": "pc_yuni_alchemist_13",
            "share": 0.0,
            "label": "Yuni Alchemist-Factor (Recruitable PC · #13)",
            "male": _rec("s2y13_m", "pc", {"african": 0.78, "caucasian": 0.22}, "#6a4532", "#1c1714", "#3b281c", "afro01", {"weight": 0.48, "muscle": 0.56}),
            "female": _rec("s2y13_f", "pc", {"african": 0.78, "caucasian": 0.22}, "#6a4532", "#1c1714", "#3b281c", "hair_f3_02_twin_side_buns", {"weight": 0.48, "muscle": 0.56}),
        },
        {
            "people_id": "chichani",
            "tier_id": "pc_voth_caravaneer_m_15",
            "share": 0.0,
            "label": "Vothic Caravaneer Scout (Chichani PC · #15)",
            "male": _rec("s2v15_m", "pc", {"asian": 0.52, "caucasian": 0.30, "african": 0.18}, "#9e6e4f", "#181616", "#3a271a", "hair_s5_02_compact_martial_bun", {"weight": 0.54, "muscle": 0.72}),
            "female": _rec("s2v15_f", "pc", {"asian": 0.52, "caucasian": 0.30, "african": 0.18}, "#9e6e4f", "#181616", "#3a271a", "hair_f3_01_high_coiled_top_bun", {"weight": 0.50, "muscle": 0.64}),
        },
        {
            "people_id": "chichani",
            "tier_id": "pc_voth_caravaneer_f_06",
            "share": 0.0,
            "label": "Vothic Caravaneer Outrider (Chichani PC · #06)",
            "male": _rec("s2v06_m", "pc", {"asian": 0.52, "caucasian": 0.30, "african": 0.18}, "#9e6e4f", "#181616", "#3a271a", "hair_meso_11_tzintzun_ringed_ponytail", {"weight": 0.52, "muscle": 0.68}),
            "female": _rec("s2v06_f", "pc", {"asian": 0.52, "caucasian": 0.30, "african": 0.18}, "#9e6e4f", "#181616", "#3a271a", "hair_cf_07_high_cascade_ponytail_bangs", {"weight": 0.48, "muscle": 0.64}),
        },
        {
            "people_id": "izani",
            "tier_id": "hero_izani_noblewoman_18",
            "share": 0.0,
            "label": "Izani Solar-Halo Noblewoman (Named NPC · #18)",
            "male": _rec("s2i18_m", "important_npc", {"caucasian": 0.68, "asian": 0.32}, "#c89b7e", "#201a16", "#4c3828", "hair_s1_04_wavy_low_bun", {"weight": 0.46, "muscle": 0.44}),
            "female": _rec("s2i18_f", "important_npc", {"caucasian": 0.68, "asian": 0.32}, "#c89b7e", "#201a16", "#4c3828", "hair_f2_03_braided_nape_chignon", {"weight": 0.46, "muscle": 0.44}),
        },
        {
            "people_id": "catch_twins_caravaneers",
            "tier_id": "pc_arcology_diver_11",
            "share": 0.0,
            "label": "Arcology Salvage Diver (Recruitable PC · #11)",
            "male": _rec("s2d11_m", "pc", {"caucasian": 0.50, "asian": 0.30, "african": 0.20}, "#a0765c", "#261d17", "#483526", None, {"weight": 0.56, "muscle": 0.66}),
            "female": _rec("s2d11_f", "pc", {"caucasian": 0.50, "asian": 0.30, "african": 0.20}, "#a0765c", "#261d17", "#483526", None, {"weight": 0.52, "muscle": 0.60}),
        },
        {
            "people_id": "historians",
            "tier_id": "pc_historian_monk_08",
            "share": 0.0,
            "label": "History Monk Chronicler (Recruitable PC · #08)",
            "male": _rec("s2h08_m", "pc", {"caucasian": 0.55, "asian": 0.45}, "#c49478", "#201a16", "#4b3b2c", None, {"weight": 0.46, "muscle": 0.62}),
            "female": _rec("s2h08_f", "pc", {"caucasian": 0.55, "asian": 0.45}, "#c49478", "#201a16", "#4b3b2c", None, {"weight": 0.46, "muscle": 0.62}),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="xanadu_expats",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_sheet2_pcs_npcs",
        tier_patches=tier_patches,
    )
    print(f"[DONE] Sheet 2: Built {len(male_items)} M + {len(female_items)} F garments in {time.perf_counter() - t0:.1f}s")


if __name__ == "__main__":
    main()
