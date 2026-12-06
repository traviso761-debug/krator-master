#!/usr/bin/env python3
"""Godot-Native Named NPC & PC Builder — Sheet 3 (`01`, `05`, `07`, `08`, `02`, `15`, `11`).

Builds 7 bespoke M+F 1K PBR wardrobes (`7 x 6 slots x 2 bodies = 84` `.glb`s) + 7 bespoke 1K PBR weapons/staves:
  1. `hero_heir_julian_01` (`upper_ria`, `0.0`, `important_npc`):
       Tall winged dark court cap w/ gold ear-tassels, gleaming gold court face-mask,
       turquoise/crimson/gold diamond-brocade wide-sleeved coat, solar chest medallion,
       magenta-plum pleated central apron, plum trousers + `s3_heir_julian_shamshir`.
  2. `hero_upper_ria_general_05` (`upper_ria`, `0.0`, `important_npc`):
       Gold-crested bronze helmet w/ winged dragon brow, sculpted gold dragon pauldrons,
       teal-steel & gold lamellar cuirass + fur-trimmed split tassets, crimson sash,
       sweeping gold-teal diamond-brocade cape, golden greaves + `s3_upper_ria_dragon_halberd`.
  3. `hero_upper_ria_general_07` (`upper_ria`, `0.0`, `important_npc`):
       Gold helmet crowned w/ dramatic flaming crimson-gold dragon-antler horns,
       golden dragon pauldrons, saffron quilted sleeves, teal-steel & gold lamellar armor,
       crimson sash & under-skirt, golden greaves + `s3_upper_ria_jade_arquebus`.
  4. `hero_chichani_priestess_08` (`chichani`, `0.0`, `important_npc`):
       Monumental 17-plume radial sun-burst feathered headdress (crimson/turquoise/saffron/gold),
       sweeping polychrome Chichani diamond-brocade ceremonial robe + `s3_chichani_sun_feather_staff`.
  5. `hero_upper_ria_noblewoman_02` (`upper_ria`, `0.0`, `important_npc`):
       Crimson-and-gold phoenix diadem w/ twin pearl temple tassels, sweeping crimson-gold
       brocade wide-sleeved mantle over teal-steel & gold lamellar court bodice & skirt + `s3_upper_ria_crimson_jian`.
  6. `hero_upper_ria_noblewoman_15` (`upper_ria`, `0.0`, `important_npc`):
       Golden crescent-moon & ruby imperial headdress w/ twin pearl tassels, crimson-saffron-gold
       brocade sweeping robe over emerald-teal under-gown & gold-jade front panel + `s3_upper_ria_crescent_staff`.
  7. `pc_scyvoi_flame_archer_11` (`scyvoi`, `0.0`, `pc` — enhanced flame & salamander motifs!):
       White fur-brimmed crimson-gold steppe cap w/ flame finial, plum/crimson/saffron lamellar
       riding coat woven w/ `scyvoi/medallion-salamander`, `scyvoi/salamander-ember` & `scyvoi/flame-zellige`,
       golden salamander-sun chest medallion, flame-edged pauldrons + `s3_scyvoi_flame_recurve_bow`.

Writes isolated `out/z_heroes_sheet3_ria_chichani_scyvoi_manifest.json` via `tier_patches` + `props`.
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
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import crown_band, sculpted_faceplate, sculpted_cranium  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402
from garments.types import armor  # noqa: E402
from sculpted_hero_kit import open_split_coat, pointed_tasset_apron, sweeping_bell_gown  # noqa: E402

from heroes_xanadu_iziz_guild_native import (  # noqa: E402
    _cyl_part,
    _ribbon_strip,
    _split_front_apron_and_skirts,
    _waist_belt_parts,
)


S3_HEX: Dict[str, str] = {
    "s3_gold":         "#d8a83c",
    "s3_gold_bright":  "#e8c258",
    "s3_brass":        "#ae7d30",
    "s3_crimson":      "#a82224",
    "s3_crimson_deep": "#781b28",
    "s3_magenta":      "#942c5c",
    "s3_plum":         "#542b4e",
    "s3_teal_steel":   "#3b6b6e",
    "s3_emerald":      "#1c6252",
    "s3_turq":         "#2eb8b0",
    "s3_saffron":      "#df8626",
    "s3_flame":        "#e85a1c",
    "s3_indigo_dark":  "#1f222c",
    "s3_fur_white":    "#eae4d6",
    "s3_pearl":        "#f2ede2",
    "s3_leather_dark": "#382318",
    "s3_silver":       "#cfd6de",
}

S3_PATTERNS: Dict[str, str] = {
    "s3_voth_dia":   "voth/blitrit-diamond-brocade",
    "s3_voth_jade":  "voth/inlay-jade-gold",
    "s3_voth_fil":   "voth/filigree-crimson",
    "s3_voth_kilim": "voth/kilim-star",
    "s3_xan_mosaic": "xanadu/xanadu-mosaic-brocade",
    "s3_xan_khalat": "xanadu/khalat-wheel-brocade",
    "s3_damasc":     "xanadu/chahar-aina-damascened",
    "s3_iziz_lam":   "iziz/lamellar-ancient-watch",
    "s3_iziz_gilt":  "iziz/gilt",
    "s3_scy_sal":    "scyvoi/medallion-salamander",
    "s3_scy_emb":    "scyvoi/salamander-ember",
    "s3_scy_flm":    "scyvoi/flame-zellige",
    "s3_scy_blm":    "scyvoi/fire-bloom",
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
        open_torso=False,
    )


def _make_paints() -> Dict[str, Any]:
    return {
        "julian_broc": P(
            "s3_teal_steel", 0.05,
            bands=[B("bottom", 0.0, 0.24, "s3_voth_fil", "s3_gold", "s3_crimson", 0.22)],
            panels=[PN(0.05, 0.95, "s3_voth_dia", "s3_gold", "s3_crimson", 0.28)],
            fabric="cloth.brocade.damask",
        ),
        "magenta_silk": P(
            "s3_magenta", 0.05,
            bands=[B("bottom", 0.0, 0.22, "s3_iziz_gilt", "s3_gold", "s3_magenta", 0.18)],
            fabric="cloth.silk.shot",
        ),
        "lamellar_teal": P(
            "s3_teal_steel", 0.04,
            bands=[B("bottom", 0.0, 0.20, "s3_iziz_gilt", "s3_gold", "s3_teal_steel", 0.16)],
            panels=[PN(0.05, 0.95, "s3_iziz_lam", "s3_gold", "s3_teal_steel", 0.22)],
            fabric="armor.lamellar.bronze",
        ),
        "crimson_broc": P(
            "s3_crimson", 0.05,
            bands=[B("bottom", 0.0, 0.26, "s3_voth_fil", "s3_gold_bright", "s3_crimson_deep", 0.24)],
            panels=[PN(0.06, 0.94, "s3_xan_khalat", "s3_gold_bright", "s3_crimson", 0.24)],
            fabric="cloth.brocade.damask",
        ),
        "chichani_poly": P(
            "s3_crimson", 0.05,
            bands=[B("bottom", 0.0, 0.26, "s3_voth_kilim", "s3_turq", "s3_saffron", 0.26)],
            panels=[PN(0.05, 0.95, "s3_voth_dia", "s3_gold_bright", "s3_turq", 0.30)],
            fabric="cloth.brocade.damask",
        ),
        "emerald_silk": P(
            "s3_emerald", 0.05,
            bands=[B("bottom", 0.0, 0.24, "s3_voth_jade", "s3_gold", "s3_emerald", 0.22)],
            fabric="cloth.silk.shot",
        ),
        "saffron_quilt": P("s3_saffron", 0.05, fabric="cloth.quilted.diamond"),
        "flame_red": P(
            "s3_flame", 0.04,
            panels=[PN(0.06, 0.94, "s3_scy_blm", "s3_gold_bright", "s3_crimson", 0.24)],
            fabric="cloth.silk.shot",
        ),
        "scyvoi_flame_coat": P(
            "s3_plum", 0.05,
            bands=[B("bottom", 0.0, 0.28, "s3_scy_flm", "s3_flame", "s3_gold_bright", 0.26)],
            panels=[PN(0.05, 0.95, "s3_scy_emb", "s3_saffron", "s3_crimson", 0.28)],
            fabric="cloth.brocade.damask",
        ),
        "scyvoi_salamander_lam": P(
            "s3_plum", 0.04,
            bands=[B("bottom", 0.0, 0.24, "s3_scy_sal", "s3_gold_bright", "s3_flame", 0.24)],
            panels=[PN(0.06, 0.94, "s3_scy_flm", "s3_saffron", "s3_plum", 0.26)],
            fabric="armor.lamellar.bronze",
        ),
        "gold": P(
            "s3_gold", 0.04,
            panels=[PN(0.05, 0.95, "s3_damasc", "s3_brass", "s3_gold_bright", 0.18)],
            fabric="metal.gold",
        ),
        "gold_mask": P("s3_gold_bright", 0.03, fabric="metal.gold"),
        "brass": P("s3_brass", 0.04, fabric="metal.bronze.cast"),
        "indigo_dark": P("s3_indigo_dark", 0.05, fabric="cloth.velvet"),
        "plum_trousers": P("s3_plum", 0.06, fabric="cloth.silk.slub"),
        "fur_white": P("s3_fur_white", 0.07, fabric="cloth.wool"),
        "pearl": P("s3_pearl", 0.03, fabric="rock.turquoise.vein"),
        "turq": P("s3_turq", 0.03, fabric="rock.turquoise.vein"),
        "turq_gem": P("s3_turq", 0.03, fabric="rock.turquoise.vein"),
        "leather": P("s3_leather_dark", 0.05, bands=[B("bottom", 0.0, 0.24, "s3_iziz_gilt", "s3_gold", "s3_leather_dark", 0.18)], fabric="leather.calf.tooled"),
        "leather_dark": P("s3_leather_dark", 0.06, fabric="leather.polished"),
    }


# ===========================================================================================================
# 0. BESPOKE 1K PBR WEAPONS & STAVES (7 PROPS FOR SHEET 3)
# ===========================================================================================================

def _prop_mats() -> List[Dict[str, Any]]:
    return [
        {"color": "#d8a83c", "metallic": 0.92, "roughness": 0.24, "pattern": "xanadu/chahar-aina-damascened", "pat_mix": 0.45},
        {"color": "#cfd6de", "metallic": 0.95, "roughness": 0.19, "relief": "watered_fluted"},
        {"color": "#a82224", "metallic": 0.04, "roughness": 0.65, "relief": "leather_grain"},
        {"color": "#1c6252", "metallic": 0.14, "roughness": 0.28, "pattern": "voth/inlay-jade-gold", "pat_mix": 0.45},
        {"color": "#4c301e", "metallic": 0.04, "roughness": 0.62, "relief": "leather_grain"},
        {"color": "#e85a1c", "metallic": 0.18, "roughness": 0.32, "pattern": "scyvoi/flame-zellige", "pat_mix": 0.50},
    ]


def build_sheet3_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []
    mats = _prop_mats()

    # 1. Heir Julian's Curved Shamshir (`s3_heir_julian_shamshir`, add_box uses half-extents!)
    m1 = gnat.NativePropMesh()
    m1.add_lathe([(-0.18, 0.011), (-0.15, 0.019), (-0.12, 0.012), (0.04, 0.013), (0.07, 0.016)], n_seg=14, mat_slot=2)
    m1.add_lathe([(-0.19, 0.004), (-0.16, 0.022), (-0.13, 0.013)], n_seg=14, mat_slot=0)
    m1.add_box((0.0, 0.075, 0.0), (0.011, 0.009, 0.072), mat_slot=0)  # flared gold crossguard
    blade_pts = [(0.08 + i * 0.068, 0.012 * (i ** 1.65) * 0.042, 0.015 * (1.0 - 0.055 * i)) for i in range(13)]
    for i in range(len(blade_pts) - 1):
        y0, z0, w0 = blade_pts[i]
        y1, z1, w1 = blade_pts[i + 1]
        m1.add_box((0.0, 0.5 * (y0 + y1), 0.5 * (z0 + z1)), (0.003, 0.5 * abs(y1 - y0) + 0.004, max(w0, 0.005)), mat_slot=1)
    props.append(gnat.export_native_prop_glb("s3_heir_julian_shamshir", m1, mats, {
        "label": "Heir Julian's Gold-Hilt Shamshir", "hand": "R", "kind": "sword", "grip": "fist", "people": "eternian",
    }))

    # 2. Upper Rian General #05 Dragon-Head Crescent Halberd (`s3_upper_ria_dragon_halberd` — true sweeping curved crescent guandao!)
    m2 = gnat.NativePropMesh()
    m2.add_lathe([(-0.80, 0.004), (-0.72, 0.016), (0.0, 0.014), (0.78, 0.016), (0.86, 0.026), (0.94, 0.018)], n_seg=16, mat_slot=0)
    m2.add_lathe([(0.66, 0.014), (0.73, 0.032), (0.78, 0.016)], n_seg=16, mat_slot=2)  # crimson tassel collar
    # Sculpted golden dragon-mouth socket & curved sweeping crescent halberd blade
    m2.add_box((0.0, 0.90, 0.015), (0.018, 0.042, 0.028), mat_slot=0)  # dragon head socket
    for k in range(8):
        u = k / 7.0
        ang = math.radians(-58.0 + 128.0 * u)
        by = 1.06 + math.sin(ang) * 0.165
        bz = 0.028 + math.cos(ang) * 0.072
        m2.add_box((0.0, by, bz), (0.004, 0.032, 0.022 * (1.0 - 0.35 * abs(u - 0.5))), mat_slot=0 if k < 3 else 1)
    # Sharp gold-edged spear finial rising above crescent
    m2.add_box((0.0, 1.25, 0.010), (0.004, 0.095, 0.016), mat_slot=1)
    m2.add_box((0.0, 1.35, 0.005), (0.003, 0.035, 0.008), mat_slot=1)
    props.append(gnat.export_native_prop_glb("s3_upper_ria_dragon_halberd", m2, mats, {
        "label": "Upper Rian Dragon-Head Crescent Halberd", "hand": "R", "kind": "polearm", "grip": "fist", "two_hand": True, "people": "upper_ria",
    }))

    # 3. Upper Rian General #07 Jade-and-Gold Filigree Arquebus (`s3_upper_ria_jade_arquebus`, contoured matchlock w/ gold barrel bands!)
    m3 = gnat.NativePropMesh()
    # Contoured tapered jade-lacquer buttstock (-Z) + gold buttplate
    m3.add_box((0.0, -0.020, -0.14), (0.016, 0.028, 0.11), mat_slot=3)
    m3.add_box((0.0, -0.032, -0.29), (0.017, 0.038, 0.11), mat_slot=3)
    m3.add_box((0.0, -0.036, -0.40), (0.019, 0.042, 0.014), mat_slot=0)
    # Gold lockplate + serpentine match-arm
    m3.add_box((0.019, 0.008, -0.02), (0.004, 0.018, 0.065), mat_slot=0)
    m3.add_box((0.023, 0.024, 0.01), (0.003, 0.022, 0.006), mat_slot=0)
    # Slender dark hardwood forestock + gilded bronze octagonal barrel (+Z) + 3 gold barrel bands
    m3.add_box((0.0, 0.008, 0.16), (0.014, 0.018, 0.22), mat_slot=4)
    m3.add_box((0.0, 0.026, 0.44), (0.010, 0.010, 0.44), mat_slot=0)
    for zb in (0.12, 0.36, 0.62, 0.86):
        m3.add_box((0.0, 0.024, zb), (0.015, 0.016, 0.014), mat_slot=0)
    props.append(gnat.export_native_prop_glb("s3_upper_ria_jade_arquebus", m3, mats, {
        "label": "Upper Rian Jade-and-Gold Filigree Arquebus", "hand": "R", "kind": "firearm", "grip": "trigger", "two_hand": True, "people": "upper_ria",
    }))

    # 4. Chichani Priestess #08 Radiant Sun-Feather Staff (`s3_chichani_sun_feather_staff`)
    m4 = gnat.NativePropMesh()
    m4.add_lathe([(-0.82, 0.005), (-0.75, 0.015), (0.0, 0.014), (0.78, 0.017), (0.88, 0.026)], n_seg=14, mat_slot=3)
    m4.add_lathe([(0.90, 0.018), (0.98, 0.068), (1.06, 0.018)], n_seg=16, mat_slot=0)  # central sun disc
    for k in range(12):
        ang = 2.0 * math.pi * (k / 12.0)
        dy = math.cos(ang) * 0.115
        dz = math.sin(ang) * 0.115
        m4.add_box((0.0, 0.98 + dy, dz), (0.005, 0.026, 0.010), mat_slot=2 if k % 2 == 0 else 5)
    props.append(gnat.export_native_prop_glb("s3_chichani_sun_feather_staff", m4, mats, {
        "label": "Chichani Radiant Sun-Feather Ceremonial Staff", "hand": "R", "kind": "staff", "grip": "fist", "people": "chichani",
    }))

    # 5. Upper Rian Noblewoman #02 Crimson-Tasseled Jian (`s3_upper_ria_crimson_jian`)
    m5 = gnat.NativePropMesh()
    m5.add_lathe([(-0.18, 0.005), (-0.15, 0.018), (-0.12, 0.011), (0.05, 0.012)], n_seg=14, mat_slot=2)
    m5.add_box((0.0, 0.065, 0.0), (0.010, 0.010, 0.058), mat_slot=0)
    m5.add_box((0.0, 0.46, 0.0), (0.0035, 0.39, 0.014), mat_slot=1)
    m5.add_box((0.0, 0.88, 0.0), (0.0025, 0.04, 0.007), mat_slot=1)
    props.append(gnat.export_native_prop_glb("s3_upper_ria_crimson_jian", m5, mats, {
        "label": "Upper Rian Crimson-Tasseled Imperial Jian", "hand": "R", "kind": "sword", "grip": "fist", "people": "upper_ria",
    }))

    # 6. Upper Rian Noblewoman #15 Golden Crescent-Moon Staff (`s3_upper_ria_crescent_staff`)
    m6 = gnat.NativePropMesh()
    m6.add_lathe([(-0.84, 0.005), (-0.76, 0.015), (0.0, 0.014), (0.82, 0.018), (0.90, 0.028)], n_seg=14, mat_slot=0)
    for k in range(9):
        ang = math.radians(-110.0 + 220.0 * (k / 8.0))
        cy = 1.04 + math.sin(ang) * 0.110
        cz = 0.03 + math.cos(ang) * 0.100
        m6.add_box((0.0, cy, cz), (0.007, 0.020, 0.020), mat_slot=0)
    m6.add_box((0.0, 0.80, 0.055), (0.008, 0.060, 0.008), mat_slot=2)
    m6.add_box((0.0, 0.80, -0.055), (0.008, 0.060, 0.008), mat_slot=2)
    props.append(gnat.export_native_prop_glb("s3_upper_ria_crescent_staff", m6, mats, {
        "label": "Upper Rian Golden Crescent-Moon Staff", "hand": "R", "kind": "staff", "grip": "fist", "people": "upper_ria",
    }))

    # 7. Scyvoi PC #11 Flame-Gilded Composite Recurve Bow (`s3_scyvoi_flame_recurve_bow`)
    m7 = gnat.NativePropMesh()
    for i in range(-8, 9):
        t = i / 8.0
        by = t * 0.65
        bz = 0.055 * (1.0 - t * t) - 0.105 * (abs(t) ** 2.6) + 0.055 * (abs(t) ** 4.0)
        slot_m = 0 if abs(t) < 0.25 else (5 if abs(t) > 0.72 else 4)
        m7.add_box((0.0, by, bz), (0.010, 0.046, 0.012), mat_slot=slot_m)
    props.append(gnat.export_native_prop_glb("s3_scyvoi_flame_recurve_bow", m7, mats, {
        "label": "Scyvoi Flame-Gilded Composite Recurve Bow",
        "hand": "L",
        "kind": "bow",
        "grip": "fist",
        "two_hand": True,
        "string": [0.0, 0.65, -0.10, 0.0, -0.65, -0.10],
        "people": "scyvoi",
    }))
    return props


# ===========================================================================================================
# 1. #01 — HEIR JULIAN (`hero_heir_julian_01`)
# ===========================================================================================================

def build_julian01(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s3j01_{s}"

    # HEAD: Tall winged dark court cap w/ gold ear-tassels + gleaming gold court face-mask
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd = [
        sculpted_faceplate(f"{pref}_gold_mask", pt["gold_mask"], ease=0.008),
        sculpted_cranium(f"{pref}_cap_base", pt["indigo_dark"], f_top=1.04, f_bot=0.46, ease=0.018),
        # Tall structured court cap crown rising above dome
        _cyl_part(f"{pref}_cap_tower", a_mid + up * (0.85 * h_sp), a_mid + up * (1.58 * h_sp) + bk * 0.015, 0.082, 0.096, pt["indigo_dark"], n=14, rigid_joint="Head"),
        rosette(f"{pref}_cap_crest", a_mid + up * (1.24 * h_sp) + fwd * 0.088, fwd, left, 0.022, pt["gold"], n=10, thick=0.008, rigid_joint="Head"),
    ]
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        # Winged ear-flaps & gold hanging temple tassels
        hd.append(_cyl_part(f"{pref}_wing_{tag}", a_mid + up * (1.42 * h_sp) + left * (sgn * 0.065), a_mid + up * (1.60 * h_sp) + left * (sgn * 0.135), 0.024, 0.010, pt["indigo_dark"], n=8, rigid_joint="Head"))
        hd.append(_cyl_part(f"{pref}_tassel_{tag}", a_mid + up * (0.62 * h_sp) + left * (sgn * 0.095), a_mid + up * (0.14 * h_sp) + left * (sgn * 0.105), 0.008, 0.011, pt["gold"], n=8, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", "Heir Julian's Winged Court Cap & Golden Mask (#01)", "head", hd, "eternian", covers_hair=True, covers_face=True))

    # TORSO: Turquoise/crimson/gold diamond-brocade wide-sleeved coat + golden solar chest disc + magenta pleated apron
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.16
    tp: List[Part] = [
        torso_tube(f"{pref}_coat_top", z_top, z_w - 0.02, ease=0.024, paint=pt["julian_broc"], n=48, rows=14),
        collar_disc(f"{pref}_collar", 0.125, pt["gold"], drop=0.055, rows=6, n=38),
    ]
    c_ch = spine_at(core.CHEST)
    tp.append(rosette(f"{pref}_solar_disc", [float(c_ch[0]), float(c_ch[1]) - 0.155, core.CHEST + 0.03], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.064, pt["gold"], n=18, thick=0.014, rigid_joint="Spine2"))
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.032, pt["julian_broc"], ease_end=0.060, rows=10, n=20, wide=True))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.034, pt))
    tp.append(open_split_coat(f"{pref}_coat_bot", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["julian_broc"], front_gap_rad=0.48, flare_bot=0.115))
    tp.append(pointed_tasset_apron(f"{pref}_apron", z_w + 0.005, z_bot + 0.04, y_offset=0.165, width_top=0.155, width_mid=0.185, paint=pt["magenta_silk"]))
    items.append(_c(f"{pref}_torso", "Heir Julian's Diamond-Brocade Court Coat (#01)", "torso", tp, "eternian"))

    gl = list(full_gloves(f"{pref}_glv", pt["indigo_dark"], pt["leather_dark"], f0=0.72, ease=0.014, ring_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", "Heir Julian's Gold-Trimmed Court Gloves (#01)", "gloves", gl, "eternian"))
    lg = list(trousers(f"{pref}_legs", pt["plum_trousers"], ease=0.032, bag=0.055))
    items.append(_c(f"{pref}_legs", "Heir Julian's Baggy Plum Court Trousers (#01)", "legs", lg, "eternian", legged=True))
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["indigo_dark"], top=0.30, wraps=2, wrap_paint=pt["gold"]))
    items.append(_c(f"{pref}_feet", "Heir Julian's Gilded Court Boots (#01)", "feet", ft, "eternian", legged=True))
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(f"{pref}_cape", [[float(c_bk[0]), float(c_bk[1]) + 0.12, z_top - 0.01], [float(c_bk[0]), float(c_bk[1]) + 0.16, z_w], [float(c_bk[0]), float(c_bk[1]) + 0.21, z_bot]], [0.30, 0.42, 0.54], [0.0, 1.0, 0.0], pt["julian_broc"], thick=0.006)]
    items.append(_c(f"{pref}_back", "Heir Julian's Diamond-Brocade Court Cape (#01)", "back", bp, "eternian"))
    return items


# ===========================================================================================================
# 2 & 3. #05 & #07 — UPPER RIAN GENERALS (`hero_upper_ria_general_05`, `hero_upper_ria_general_07`)
# ===========================================================================================================

def _dragon_head_pauldron(pref: str, side: str, pt: Dict[str, Any]) -> List[Part]:
    """Sculpted 3D Golden Dragon-Head Shoulder Pauldron (layered cup + projecting dragon snout, horns & mane)."""
    sgn = 1.0 if side == L else -1.0
    j_sh = np.asarray(J(side + "Arm"), dtype=np.float64)
    j_jt = side + "Arm"
    out = [
        armor.pauldron(f"{pref}_pld_{side}", side, pt["gold"], reach=0.44, ease=0.032, flare_end=1.20),
        # Sculpted projecting golden dragon snout curving outward & slightly forward
        _cyl_part(
            f"{pref}_drg_snout_{side}",
            j_sh + np.array([sgn * 0.055, -0.020, 0.045]),
            j_sh + np.array([sgn * 0.165, -0.055, 0.028]),
            0.044, 0.022, pt["gold_mask"], n=12, rigid_joint=j_jt,
        ),
        # Lower dragon jaw + roaring crimson mouth accent
        _cyl_part(
            f"{pref}_drg_jaw_{side}",
            j_sh + np.array([sgn * 0.065, -0.015, 0.012]),
            j_sh + np.array([sgn * 0.145, -0.045, -0.008]),
            0.030, 0.016, pt["brass"], n=10, rigid_joint=j_jt,
        ),
        # Sweeping golden dragon brow-horns rising above the shoulder
        lib.capped_tube(
            f"{pref}_drg_horn_{side}",
            [
                j_sh + np.array([sgn * 0.055, -0.015, 0.065]),
                j_sh + np.array([sgn * 0.095, 0.010, 0.118]),
                j_sh + np.array([sgn * 0.135, 0.035, 0.145]),
            ],
            0.016, 0.005, pt["gold_mask"], n=8, rigid_joint=j_jt,
        ),
        # Turquoise dragon eye jewel on the outer temple
        rosette(f"{pref}_drg_eye_{side}", j_sh + np.array([sgn * 0.105, -0.048, 0.052]), [sgn * 0.4, -0.9, 0.2], [0.0, 0.0, 1.0], 0.012, pt["turq"], n=8, thick=0.006, rigid_joint=j_jt),
    ]
    return out


def _build_ria_general(s: str, tag_num: str, pt: Dict[str, Any], flame_horns: bool) -> List[Dict[str, Any]]:
    """Intensive Quality Pass: Upper Rian Dragon-Lamellar Generals (#05 & #07)."""
    items: List[Dict[str, Any]] = []
    pref = f"s3g{tag_num}_{s}"

    # HEAD: Gold-crested bronze war-helm w/ sculpted winged dragon brow (#05) or branching 3-tined flaming crimson-gold dragon antlers (#07)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        sculpted_cranium(f"{pref}_helm_dome", pt["lamellar_teal"] if not flame_horns else pt["gold"], f_top=1.06, f_bot=0.50, ease=0.022),
        crown_band(f"{pref}_helm_rim", pt["gold"], ease=0.026),
        _cyl_part(f"{pref}_finial", a_mid + up * (1.02 * h_sp), a_mid + up * (1.55 * h_sp), 0.024, 0.006, pt["flame_red"] if flame_horns else pt["gold_mask"], n=10, rigid_joint="Head"),
        rosette(f"{pref}_brow_boss", a_mid + up * (0.76 * h_sp) + fwd * 0.122, fwd, left, 0.030, pt["gold_mask"], n=14, thick=0.014, rigid_joint="Head"),
        rosette(f"{pref}_brow_gem", a_mid + up * (0.76 * h_sp) + fwd * 0.132, fwd, left, 0.014, pt["flame_red"] if flame_horns else pt["turq"], n=10, thick=0.008, rigid_joint="Head"),
    ]
    for sgn, st in ((-1.0, "L"), (1.0, "R")):
        if flame_horns:
            # Dramatic branching 3-tined flaming crimson-gold dragon-antler horns
            h_pts = [
                a_mid + up * (0.80 * h_sp) + left * (sgn * 0.072) + fwd * 0.045,
                a_mid + up * (1.14 * h_sp) + left * (sgn * 0.145) + fwd * 0.025,
                a_mid + up * (1.56 * h_sp) + left * (sgn * 0.195) - fwd * 0.005,
                a_mid + up * (1.76 * h_sp) + left * (sgn * 0.165) - fwd * 0.020,
            ]
            hd.append(lib.capped_tube(f"{pref}_horn_main_{st}", h_pts, 0.022, 0.006, pt["flame_red"], n=10, rigid_joint="Head"))
            # Two flaming side tines branching off each antler
            hd.append(lib.capped_tube(f"{pref}_horn_tine1_{st}", [h_pts[1], h_pts[1] + left * (sgn * 0.075) + up * (0.20 * h_sp)], 0.014, 0.004, pt["gold_mask"], n=8, rigid_joint="Head"))
            hd.append(lib.capped_tube(f"{pref}_horn_tine2_{st}", [h_pts[2], h_pts[2] + left * (sgn * 0.055) + up * (0.18 * h_sp)], 0.012, 0.004, pt["flame_red"], n=8, rigid_joint="Head"))
        else:
            # Sweeping golden dragon-wing brow crests + ear-guards
            w_pts = [
                a_mid + up * (0.76 * h_sp) + left * (sgn * 0.055) + fwd * 0.065,
                a_mid + up * (1.02 * h_sp) + left * (sgn * 0.145) + fwd * 0.035,
                a_mid + up * (1.28 * h_sp) + left * (sgn * 0.168) - fwd * 0.010,
            ]
            hd.append(lib.capped_tube(f"{pref}_wing_{st}", w_pts, 0.020, 0.006, pt["gold_mask"], n=10, rigid_joint="Head"))
            hd.append(_cyl_part(f"{pref}_earguard_{st}", a_mid + up * (0.52 * h_sp) + left * (sgn * 0.105), a_mid + up * (0.18 * h_sp) + left * (sgn * 0.102), 0.024, 0.018, pt["gold"], n=8, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", f"Upper Rian General Dragon War-Helm (#{tag_num})", "head", hd, "upper_ria", covers_hair=False, covers_face=False))

    # TORSO: Multi-tiered teal-steel & gold lamellar cuirass + sculpted 3D dragon-head pauldrons + chest solar boss + split lamellar tassets + crimson sash ribbons
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_knee = core.KNEE + 0.04
    tp: List[Part] = [
        torso_tube(f"{pref}_cuirass", z_top, z_w - 0.02, ease=0.026, paint=pt["lamellar_teal"], n=48, rows=14),
        collar_disc(f"{pref}_gorget", 0.132, pt["gold"], drop=0.060, rows=7, n=40),
    ]
    # Raised horizontal gold-rimmed lamellar breastplate lames & central pectoral sun-boss
    for li, zf in enumerate((0.22, 0.46, 0.70)):
        zl = z_top - (z_top - z_w) * zf
        tp.append(torso_tube(f"{pref}_lame_{li}", zl + 0.014, zl - 0.014, ease=0.034, paint=pt["gold"], n=44, rows=4))
    c_ch = spine_at(core.CHEST)
    tp.append(rosette(f"{pref}_pectoral_gold", [float(c_ch[0]), float(c_ch[1]) - 0.164, core.CHEST + 0.03], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.054, pt["gold_mask"], n=16, thick=0.014, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_pectoral_core", [float(c_ch[0]), float(c_ch[1]) - 0.174, core.CHEST + 0.03], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.026, pt["crimson_broc"], n=12, thick=0.010, rigid_joint="Spine2"))
    # Sculpted 3D Golden Dragon-Head Pauldrons on both shoulders!
    for side in (L, R):
        tp.extend(_dragon_head_pauldron(pref, side, pt))
    slv_paint = pt["saffron_quilt"] if flame_horns else pt["lamellar_teal"]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.024, slv_paint, ease_end=0.020, rows=12, n=20))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.038, pt))
    # Crimson silk waist sash wrap over the belt
    tp.append(torso_tube(f"{pref}_crimson_sash", z_w + 0.026, z_w - 0.026, ease=0.044, paint=pt["crimson_broc"], n=44, rows=5))
    tp.append(open_split_coat(f"{pref}_tassets", z_w + 0.005, z_knee, ease=0.028, p_coat=pt["lamellar_teal"], front_gap_rad=0.50, flare_bot=0.095))
    tp.append(pointed_tasset_apron(f"{pref}_sash_tabard", z_w + 0.005, z_knee + 0.01, y_offset=0.174, width_top=0.125, width_mid=0.150, paint=pt["crimson_broc"]))
    if not flame_horns:
        # Clean plush white-fur hem-trim hugging the lower edge of General #05's lamellar skirt (smooth open-front ring!)
        tp.append(open_split_coat(f"{pref}_fur_hem", z_knee + 0.065, z_knee - 0.015, ease=0.036, p_coat=pt["fur_white"], front_gap_rad=0.46, flare_bot=0.105, thick=0.018))
    items.append(_c(f"{pref}_torso", f"Upper Rian General Dragon-Lamellar Armor (#{tag_num})", "torso", tp, "upper_ria"))

    gl = list(full_gloves(f"{pref}_glv", pt["gold"], pt["leather_dark"], f0=0.52, ease=0.020, knuckle_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", f"Upper Rian General Gold Vambraces (#{tag_num})", "gloves", gl, "upper_ria"))
    lg = list(trousers(f"{pref}_legs", pt["indigo_dark"], ease=0.024, bag=0.030))
    items.append(_c(f"{pref}_legs", f"Upper Rian General Under-Breeches (#{tag_num})", "legs", lg, "upper_ria", legged=True))
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["gold"], top=0.50, wraps=2, wrap_paint=pt["crimson_broc"], cuff_paint=pt["gold"]))
    items.append(_c(f"{pref}_feet", f"Upper Rian General Golden Shin-Greaves (#{tag_num})", "feet", ft, "upper_ria", legged=True))

    c_bk = spine_at(core.CHEST)
    z_cape_bot = core.ANKLE + 0.14 if not flame_horns else core.KNEE + 0.04
    cape_paint = pt["julian_broc"] if not flame_horns else pt["crimson_broc"]
    bp = [_ribbon_strip(f"{pref}_cape", [[float(c_bk[0]), float(c_bk[1]) + 0.13, z_top - 0.01], [float(c_bk[0]), float(c_bk[1]) + 0.18, z_w], [float(c_bk[0]), float(c_bk[1]) + 0.24, z_cape_bot]], [0.34, 0.48, 0.62], [0.0, 1.0, 0.0], cape_paint, thick=0.007)]
    items.append(_c(f"{pref}_back", f"Upper Rian General War-Cape (#{tag_num})", "back", bp, "upper_ria"))
    return items


# ===========================================================================================================
# 4. #08 — CHICHANI PRIESTESS (`hero_chichani_priestess_08`)
# ===========================================================================================================

def build_chichani08(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s3c08_{s}"

    # HEAD: Monumental 17-plume radial sun-burst feathered headdress
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        crown_band(f"{pref}_diadem", pt["gold"], ease=0.016),
    ]
    base_c = a_mid + up * (0.76 * h_sp) + bk * 0.010
    plume_paints = [pt["flame_red"], pt["turq"], pt["gold"], pt["crimson_broc"]]
    for k in range(15):
        ang = math.radians(-82.0 + 164.0 * (k / 14.0))
        d_vec = left * math.sin(ang) + up * math.cos(ang)
        p0 = base_c + d_vec * 0.095
        p1 = base_c + d_vec * (0.285 + 0.035 * math.cos(ang))
        hd.append(_cyl_part(f"{pref}_plume_{k}", p0, p1, 0.016, 0.005, plume_paints[k % 4], n=8, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", "Chichani Priestess Radiant Sun-Feather Headdress (#08)", "head", hd, "chichani", covers_hair=False, covers_face=False))

    # TORSO: Sweeping kaleidoscopic Chichani polychrome diamond-brocade robe w/ wide bell-sleeves
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_hem = core.ANKLE + 0.03
    tp: List[Part] = [
        torso_tube(f"{pref}_bodice", z_top, z_w - 0.01, ease=0.024, paint=pt["chichani_poly"], n=48, rows=14),
        collar_disc(f"{pref}_collar", 0.175, pt["gold"], drop=0.115, rows=8, n=44),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.036, pt["chichani_poly"], ease_end=0.074, rows=12, n=22, wide=True))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.034, pt))
    tp.extend(sweeping_bell_gown(f"{pref}_robe", z_w + 0.005, z_hem, ease=0.026, p_outer=pt["chichani_poly"], p_inner_panel=pt["chichani_poly"], flare_bot=0.195))
    items.append(_c(f"{pref}_torso", "Chichani Priestess Polychrome Ceremonial Robe (#08)", "torso", tp, "chichani"))

    gl = list(full_gloves(f"{pref}_glv", pt["gold"], pt["turq"], f0=0.80, ease=0.012, ring_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", "Chichani Priestess Beaded Cuffs (#08)", "gloves", gl, "chichani"))
    lg = list(trousers(f"{pref}_legs", pt["plum_trousers"], ease=0.020, bag=0.024))
    items.append(_c(f"{pref}_legs", "Chichani Priestess Under-Skirt (#08)", "legs", lg, "chichani", legged=True))
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["gold"], top=0.20, wraps=1, wrap_paint=pt["turq"]))
    items.append(_c(f"{pref}_feet", "Chichani Priestess Ceremonial Slippers (#08)", "feet", ft, "chichani", legged=True))
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(f"{pref}_train", [[float(c_bk[0]), float(c_bk[1]) + 0.125, z_top - 0.01], [float(c_bk[0]), float(c_bk[1]) + 0.19, z_w], [float(c_bk[0]), float(c_bk[1]) + 0.27, z_hem + 0.02]], [0.34, 0.50, 0.68], [0.0, 1.0, 0.0], pt["chichani_poly"], thick=0.007)]
    items.append(_c(f"{pref}_back", "Chichani Priestess Polychrome Robe Train (#08)", "back", bp, "chichani"))
    return items


# ===========================================================================================================
# 5 & 6. #02 & #15 — UPPER RIAN NOBLEWOMEN (`hero_upper_ria_noblewoman_02`, `hero_upper_ria_noblewoman_15`)
# ===========================================================================================================

def _build_ria_noblewoman(s: str, tag_num: str, pt: Dict[str, Any], crescent: bool) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s3n{tag_num}_{s}"

    # HEAD: Imperial phoenix diadem (#02) or monumental golden crescent-moon headdress (#15) + twin pearl temple tassels
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        crown_band(f"{pref}_diadem", pt["gold"], ease=0.016),
    ]
    if crescent:
        # Sweeping golden crescent-moon horns + central ruby jewel
        for sgn, st in ((-1.0, "L"), (1.0, "R")):
            c_pts = [
                a_mid + up * (0.94 * h_sp) + left * (sgn * 0.020) + fwd * 0.05,
                a_mid + up * (1.08 * h_sp) + left * (sgn * 0.145) + fwd * 0.04,
                a_mid + up * (1.42 * h_sp) + left * (sgn * 0.185) + fwd * 0.02,
            ]
            hd.append(lib.capped_tube(f"{pref}_cresc_{st}", c_pts, 0.022, 0.007, pt["gold"], n=12, rigid_joint="Head"))
        hd.append(rosette(f"{pref}_ruby", a_mid + up * (1.08 * h_sp) + fwd * 0.075, fwd, left, 0.032, pt["crimson_broc"], n=12, thick=0.014, rigid_joint="Head"))
    else:
        # Tall crimson-and-gold phoenix crown tower
        hd.append(_cyl_part(f"{pref}_crown_tower", a_mid + up * (0.86 * h_sp), a_mid + up * (1.42 * h_sp), 0.078, 0.046, pt["crimson_broc"], n=14, rigid_joint="Head"))
        hd.append(rosette(f"{pref}_crown_gem", a_mid + up * (1.14 * h_sp) + fwd * 0.068, fwd, left, 0.026, pt["gold"], n=12, thick=0.012, rigid_joint="Head"))
    for sgn, st in ((-1.0, "L"), (1.0, "R")):
        hd.append(_cyl_part(f"{pref}_pearl_tassel_{st}", a_mid + up * (0.72 * h_sp) + left * (sgn * 0.105), a_mid + up * (0.04 * h_sp) + left * (sgn * 0.115), 0.007, 0.009, pt["pearl"], n=8, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", f"Upper Rian Noblewoman Imperial Headdress (#{tag_num})", "head", hd, "upper_ria", covers_hair=False, covers_face=False))

    # TORSO: Crimson-gold sweeping brocade mantle over teal-lamellar (#02) or emerald-teal silk + gold panel (#15)
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_hem = core.ANKLE + 0.04
    inner_paint = pt["emerald_silk"] if crescent else pt["lamellar_teal"]
    center_paint = pt["gold"] if crescent else pt["lamellar_teal"]
    tp: List[Part] = [
        torso_tube(f"{pref}_bodice", z_top, z_w - 0.01, ease=0.022, paint=inner_paint, n=48, rows=14),
        collar_disc(f"{pref}_collar", 0.155, pt["crimson_broc"], drop=0.095, rows=7, n=42),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.036, pt["crimson_broc"], ease_end=0.074, rows=12, n=22, wide=True))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.032, pt))
    tp.extend(sweeping_bell_gown(f"{pref}_gown", z_w + 0.005, z_hem, ease=0.024, p_outer=pt["crimson_broc"], p_inner_panel=center_paint, flare_bot=0.185))
    items.append(_c(f"{pref}_torso", f"Upper Rian Noblewoman Brocade Court Robe (#{tag_num})", "torso", tp, "upper_ria"))

    gl = list(full_gloves(f"{pref}_glv", pt["gold"], pt["pearl"], f0=0.82, ease=0.012, ring_paint=pt["crimson_broc"]))
    items.append(_c(f"{pref}_gloves", f"Upper Rian Noblewoman Court Cuffs (#{tag_num})", "gloves", gl, "upper_ria"))
    lg = list(trousers(f"{pref}_legs", pt["emerald_silk"], ease=0.020, bag=0.024))
    items.append(_c(f"{pref}_legs", f"Upper Rian Noblewoman Silk Under-Skirt (#{tag_num})", "legs", lg, "upper_ria", legged=True))
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["gold"], top=0.18, wraps=1, wrap_paint=pt["crimson_broc"]))
    items.append(_c(f"{pref}_feet", f"Upper Rian Noblewoman Gilded Slippers (#{tag_num})", "feet", ft, "upper_ria", legged=True))
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(f"{pref}_train", [[float(c_bk[0]), float(c_bk[1]) + 0.125, z_top - 0.01], [float(c_bk[0]), float(c_bk[1]) + 0.19, z_w], [float(c_bk[0]), float(c_bk[1]) + 0.27, z_hem + 0.02]], [0.34, 0.48, 0.66], [0.0, 1.0, 0.0], pt["crimson_broc"], thick=0.007)]
    items.append(_c(f"{pref}_back", f"Upper Rian Noblewoman Crimson Brocade Train (#{tag_num})", "back", bp, "upper_ria"))
    return items


# ===========================================================================================================
# 7. #11 — SCYVOI PC (`pc_scyvoi_flame_archer_11`, Enhanced Flame & Salamander Motifs!)
# ===========================================================================================================

def build_scyvoi11(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"s3s11_{s}"

    # HEAD: White fur-brimmed crimson-gold domed steppe cap topped w/ fiery flame-pommel finial
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        sculpted_cranium(f"{pref}_cap_dome", pt["flame_red"], f_top=1.06, f_bot=0.58, ease=0.022),
        crown_band(f"{pref}_fur_brim", pt["fur_white"], ease=0.032),
        rosette(f"{pref}_flame_pom", a_mid + up * (1.14 * h_sp), up, left, 0.034, pt["flame_red"], n=12, thick=0.034, rigid_joint="Head"),
        rosette(f"{pref}_gold_ring", a_mid + up * (1.06 * h_sp), up, left, 0.026, pt["gold"], n=12, thick=0.012, rigid_joint="Head"),
    ]
    items.append(_c(f"{pref}_head", "Scyvoi Flame-Finial Fur-Brimmed Steppe Cap (#11)", "head", hd, "scyvoi", covers_hair=False, covers_face=False))

    # TORSO: Plum/crimson/saffron salamander-flame lamellar riding coat + large golden salamander-sun chest medallion + flame-edged pauldrons
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_knee = core.KNEE + 0.02
    tp: List[Part] = [
        torso_tube(f"{pref}_coat_top", z_top, z_w - 0.02, ease=0.024, paint=pt["scyvoi_flame_coat"], n=48, rows=14),
        collar_disc(f"{pref}_flame_collar", 0.135, pt["flame_red"], drop=0.068, rows=6, n=40),
    ]
    c_ch = spine_at(core.CHEST)
    # Large golden salamander-sun pectoral medallion
    tp.append(rosette(f"{pref}_sal_medallion", [float(c_ch[0]), float(c_ch[1]) - 0.156, core.CHEST + 0.02], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.062, pt["gold"], n=18, thick=0.014, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_sal_ember", [float(c_ch[0]), float(c_ch[1]) - 0.166, core.CHEST + 0.02], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.032, pt["flame_red"], n=14, thick=0.010, rigid_joint="Spine2"))
    for side in (L, R):
        tp.append(armor.pauldron(f"{pref}_pld_{side}", side, pt["scyvoi_salamander_lam"], reach=0.38, ease=0.028, flare_end=1.12))
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.024, pt["scyvoi_flame_coat"], ease_end=0.020, rows=12, n=20))
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.036, pt))
    tp.append(open_split_coat(f"{pref}_coat_bot", z_w + 0.005, z_knee, ease=0.026, p_coat=pt["scyvoi_salamander_lam"], front_gap_rad=0.56, flare_bot=0.105))
    tp.append(pointed_tasset_apron(f"{pref}_flame_tabard", z_w + 0.005, z_knee + 0.02, y_offset=0.168, width_top=0.130, width_mid=0.155, paint=pt["scyvoi_flame_coat"]))
    items.append(_c(f"{pref}_torso", "Scyvoi Salamander & Flame Lamellar Riding Coat (#11)", "torso", tp, "scyvoi"))

    gl = list(full_gloves(f"{pref}_glv", pt["gold"], pt["leather_dark"], f0=0.58, ease=0.018, ring_paint=pt["flame_red"]))
    items.append(_c(f"{pref}_gloves", "Scyvoi Flame-Trimmed Archer Bracers (#11)", "gloves", gl, "scyvoi"))
    lg = list(trousers(f"{pref}_legs", pt["plum_trousers"], ease=0.026, bag=0.038))
    items.append(_c(f"{pref}_legs", "Scyvoi Plum Riding Trousers (#11)", "legs", lg, "scyvoi", legged=True))
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["gold"], top=0.44, wraps=2, wrap_paint=pt["flame_red"], cuff_paint=pt["brass"]))
    items.append(_c(f"{pref}_feet", "Scyvoi Embossed Golden Riding Boots (#11)", "feet", ft, "scyvoi", legged=True))

    # BACK: Cylindrical crimson-and-gold arrow quiver strapped diagonally across back
    c_bk = spine_at(core.CHEST)
    bx, by, bz = float(c_bk[0]), float(c_bk[1]) + 0.165, float(c_bk[2])
    bp = [
        _cyl_part(f"{pref}_quiver", [bx - 0.12, by, bz - 0.18], [bx + 0.14, by + 0.02, bz + 0.20], 0.044, 0.052, pt["crimson_broc"], n=14, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_quiver_rim", [bx + 0.10, by + 0.018, bz + 0.15], [bx + 0.15, by + 0.022, bz + 0.21], 0.056, 0.058, pt["gold"], n=14, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_fletch", [bx + 0.14, by + 0.02, bz + 0.20], [bx + 0.19, by + 0.025, bz + 0.29], 0.042, 0.048, pt["flame_red"], n=12, rigid_joint="Spine2"),
    ]
    items.append(_c(f"{pref}_back", "Scyvoi Flame-Fletched Back Quiver (#11)", "back", bp, "scyvoi"))
    return items


# ===========================================================================================================
# 8. OUTFIT RECORDS & MANIFEST EXPORT
# ===========================================================================================================

def _rec(
    pref: str,
    role: str,
    anc: Dict[str, float],
    skin: str,
    hc: str,
    ec: str,
    hair: str | None,
    beard: str | None,
    morph: Dict[str, float],
    hold: Dict[str, str],
) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"{pref}_head",
        "torso": f"{pref}_torso",
        "gloves": f"{pref}_gloves",
        "legs": f"{pref}_legs",
        "feet": f"{pref}_feet",
        "back": f"{pref}_back",
        "hold": hold,
        "role": role,
        "ancestry": anc,
        "skin": [skin],
        "hair_colors": [hc],
        "eye_colors": [ec],
        "morph": morph,
    }
    if hair is not None:
        out["hair"] = hair
    if beard is not None:
        out["beard"] = beard
    return out


def main() -> None:
    t0 = time.perf_counter()
    props_list = build_sheet3_props()

    with lib.cultural_motif_scope(S3_HEX, S3_PATTERNS):
        pt = _make_paints()
        set_body("mpfb_male")
        male_items = (
            build_julian01("m", pt)
            + _build_ria_general("m", "05", pt, flame_horns=False)
            + _build_ria_general("m", "07", pt, flame_horns=True)
            + build_chichani08("m", pt)
            + _build_ria_noblewoman("m", "02", pt, crescent=False)
            + _build_ria_noblewoman("m", "15", pt, crescent=True)
            + build_scyvoi11("m", pt)
        )
        set_body("mpfb_female")
        female_items = (
            build_julian01("f", pt)
            + _build_ria_general("f", "05", pt, flame_horns=False)
            + _build_ria_general("f", "07", pt, flame_horns=True)
            + build_chichani08("f", pt)
            + _build_ria_noblewoman("f", "02", pt, crescent=False)
            + _build_ria_noblewoman("f", "15", pt, crescent=True)
            + build_scyvoi11("f", pt)
        )

    tier_patches = [
        {
            "people_id": "eternian",
            "tier_id": "hero_heir_julian_01",
            "share": 0.0,
            "label": "Heir Julian · Masked Eternal State Court Heir (Named NPC · #01)",
            "male": _rec("s3j01_m", "important_npc", {"asian": 0.55, "caucasian": 0.45}, "#dbb65c", "#181616", "#3d2e20", None, None, {"weight": 0.50, "muscle": 0.54}, {"R": "s3_heir_julian_shamshir"}),
            "female": _rec("s3j01_f", "important_npc", {"asian": 0.55, "caucasian": 0.45}, "#dbb65c", "#181616", "#3d2e20", None, None, {"weight": 0.48, "muscle": 0.50}, {"R": "s3_heir_julian_shamshir"}),
        },
        {
            "people_id": "upper_ria",
            "tier_id": "hero_upper_ria_general_05",
            "share": 0.0,
            "label": "Upper Rian Dragon-Lamellar General (Named NPC · #05)",
            "male": _rec("s3g05_m", "important_npc", {"asian": 0.65, "caucasian": 0.35}, "#b48668", "#1a1715", "#3b2a1e", "hair_s1_06_long_flowing_waves", "beard_s4_02_medium_round", {"weight": 0.66, "muscle": 0.88}, {"R": "s3_upper_ria_dragon_halberd"}),
            "female": _rec("s3g05_f", "important_npc", {"asian": 0.65, "caucasian": 0.35}, "#b48668", "#1a1715", "#3b2a1e", "hair_f1_01_long_parted_waves", None, {"weight": 0.56, "muscle": 0.74}, {"R": "s3_upper_ria_dragon_halberd"}),
        },
        {
            "people_id": "upper_ria",
            "tier_id": "hero_upper_ria_general_07",
            "share": 0.0,
            "label": "Upper Rian Flame-Horned General (Named NPC · #07)",
            "male": _rec("s3g07_m", "important_npc", {"asian": 0.65, "caucasian": 0.35}, "#b88a6c", "#1a1715", "#3b2a1e", "hair_s1_06_long_flowing_waves", "beard_s4_08_long_patriarch", {"weight": 0.60, "muscle": 0.80}, {"R": "s3_upper_ria_jade_arquebus"}),
            "female": _rec("s3g07_f", "important_npc", {"asian": 0.65, "caucasian": 0.35}, "#b88a6c", "#1a1715", "#3b2a1e", "hair_f1_01_long_parted_waves", None, {"weight": 0.54, "muscle": 0.70}, {"R": "s3_upper_ria_jade_arquebus"}),
        },
        {
            "people_id": "chichani",
            "tier_id": "hero_chichani_priestess_08",
            "share": 0.0,
            "label": "Chichani Sun-Feather High Priestess (Named NPC · #08)",
            "male": _rec("s3c08_m", "important_npc", {"asian": 0.52, "caucasian": 0.30, "african": 0.18}, "#9e6e4f", "#181515", "#36251a", "hair_s1_06_long_flowing_waves", None, {"weight": 0.48, "muscle": 0.48}, {"R": "s3_chichani_sun_feather_staff"}),
            "female": _rec("s3c08_f", "important_npc", {"asian": 0.52, "caucasian": 0.30, "african": 0.18}, "#9e6e4f", "#181515", "#36251a", "hair_cf_01_sleek_long_straight", None, {"weight": 0.46, "muscle": 0.46}, {"R": "s3_chichani_sun_feather_staff"}),
        },
        {
            "people_id": "upper_ria",
            "tier_id": "hero_upper_ria_noblewoman_02",
            "share": 0.0,
            "label": "Upper Rian Phoenix-Crown Martial Noblewoman (#02)",
            "male": _rec("s3n02_m", "important_npc", {"asian": 0.72, "caucasian": 0.28}, "#cca286", "#181616", "#3a291e", "hair_s5_01_high_scholar_topknot", None, {"weight": 0.46, "muscle": 0.50}, {"R": "s3_upper_ria_crimson_jian"}),
            "female": _rec("s3n02_f", "important_npc", {"asian": 0.72, "caucasian": 0.28}, "#cca286", "#181616", "#3a291e", "hair_f3_01_high_coiled_top_bun", None, {"weight": 0.46, "muscle": 0.48}, {"R": "s3_upper_ria_crimson_jian"}),
        },
        {
            "people_id": "upper_ria",
            "tier_id": "hero_upper_ria_noblewoman_15",
            "share": 0.0,
            "label": "Upper Rian Crescent-Moon Court Noblewoman (#15)",
            "male": _rec("s3n15_m", "important_npc", {"asian": 0.72, "caucasian": 0.28}, "#cca286", "#181616", "#3a291e", "hair_s5_01_high_scholar_topknot", None, {"weight": 0.46, "muscle": 0.46}, {"R": "s3_upper_ria_crescent_staff"}),
            "female": _rec("s3n15_f", "important_npc", {"asian": 0.72, "caucasian": 0.28}, "#cca286", "#181616", "#3a291e", "hair_f3_01_high_coiled_top_bun", None, {"weight": 0.46, "muscle": 0.44}, {"R": "s3_upper_ria_crescent_staff"}),
        },
        {
            "people_id": "scyvoi",
            "tier_id": "pc_scyvoi_flame_archer_11",
            "share": 0.0,
            "label": "Scyvoi Salamander-Flame Archer (Recruitable PC · #11)",
            "male": _rec("s3s11_m", "pc", {"asian": 0.75, "caucasian": 0.25}, "#be9274", "#1b1816", "#3b2c20", "hair_s1_10_temple_braid_locks", None, {"weight": 0.50, "muscle": 0.62}, {"L": "s3_scyvoi_flame_recurve_bow"}),
            "female": _rec("s3s11_f", "pc", {"asian": 0.75, "caucasian": 0.25}, "#be9274", "#1b1816", "#3b2c20", "hair_f1_03_twin_shoulder_braids", None, {"weight": 0.48, "muscle": 0.58}, {"L": "s3_scyvoi_flame_recurve_bow"}),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="upper_ria",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_sheet3_ria_chichani_scyvoi",
        tier_patches=tier_patches,
    )
    print(f"[DONE] Sheet 3: Built {len(male_items)} M + {len(female_items)} F garments + {len(props_list)} props in {time.perf_counter() - t0:.1f}s")


if __name__ == "__main__":
    main()
