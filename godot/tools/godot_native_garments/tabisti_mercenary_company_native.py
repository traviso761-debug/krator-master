#!/usr/bin/env python3
"""Godot-Native Elite Tabisti Mercenary Company Battle Roster (`tabisti_mercenary_company_native.py`).

Builds a cohesive 4-tier symmetric M+F mercenary company battle roster on `tabisti`
(`24M + 24F = 48` 1K PBR garments + `4` bespoke company weapons/shields):
  1. `tab_merc_mirror_dervish` (`share: 0.05` — Ref #1: Plumed fluted silver-mirror visor helm, central solar
     mirror-disc breastplate & engraved left pauldron, splinted silver vambraces, billowing cream battle-kaftan,
     dual curved company falchions `tbm_company_falchion_r` + `tbm_company_falchion_l`)
  2. `tab_merc_striped_lancer` (`share: 0.05` — Ref #2: Gilded crested casque & pierced bronze visage mask,
     vertically striped saffron-gold & violet-plum surcoat & war-skirt, gilded laminar pauldrons, winged
     partisan spear `msh_caravan_packhook_partisane` + gilded forearm buckler `tbm_gilded_forearm_buckler`)
  3. `tab_merc_white_glaive` (`share: 0.05` — Ref #3 Center: White diamond-scale hood bound with crimson
     headband, ruby-gold diamond forehead clasp & long trailing red ribbons, white scale shoulder-mantle,
     crimson studded belt, gold-chevron brown vambraces, two-handed `tbm_company_war_glaive`)
  4. `tab_merc_white_pavise` (`share: 0.05` — Ref #3 Flanks: White diamond-scale hood with crimson headband &
     emerald-gold clasp, white scale phalanx gambeson & thigh-tassets, `tbm_company_falchion_r` + tall curved
     white-and-crimson `tbm_company_white_pavise` tower shield)

Writes isolated `out/z_tabisti_mercenary_company_manifest.json` via `tier_patches` (`positive sum == 1.000000`).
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
from garments.core import Part, J, L, R, set_body, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.headgear import hood, fan, sculpted_faceplate, head_rings  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


MERC_HEX = {
    # 1. Mirror Dervish
    "tbm_tin_silver":   "#c9cdd4",
    "tbm_ecru_linen":   "#ded6c1",
    "tbm_sand_wrap":    "#bfb08e",
    "tbm_dark_leather": "#3b3026",
    # 2. Striped Lancer
    "tbm_gilded_brz":   "#d4a23b",
    "tbm_saffron_gold": "#e0ad36",
    "tbm_plum_stripe":  "#6b4770",
    "tbm_pierced_mask": "#8f7556",
    # 3 & 4. White-Scale Phalanx
    "tbm_white_scale":  "#e6e8eb",
    "tbm_white_scarf":  "#f0eee9",
    "tbm_red_band":     "#b82b24",
    "tbm_ruby_gem":     "#c9182b",
    "tbm_emerald_gem":  "#1ea358",
    "tbm_vamb_brown":   "#613424",
    "tbm_khaki_breech": "#8c7a56",
}

MERC_PATTERNS = {
    "tbm_mirror": "tabisti/tin-mirror-tizerzai",
    "tbm_uncu":   "tabisti/chakana-tocapu-uncu",
}


def _c(
    gid: str,
    label: str,
    slot: str,
    parts: List[Any],
    covers_hair: bool = True,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    return gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture="tabisti",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=False,
    )


def _strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: str | None = None,
    role: str = "band",
) -> Part:
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    Rn = len(c_arr)
    Q = np.zeros((Rn, 6, 3), dtype=np.float64)
    thick = 0.0038
    for i in range(Rn):
        tang = (c_arr[1] - c_arr[0]) if i == 0 else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        side = np.cross(n_h, tang)
        side = (side / float(np.linalg.norm(side))) if float(np.linalg.norm(side)) >= 1e-5 else np.array([1.0, 0.0, 0.0])
        out = np.cross(tang, side)
        out /= max(float(np.linalg.norm(out)), 1e-8)
        if float(np.dot(out, n_h)) < 0.0:
            out = -out
        hw = 0.5 * float(widths[i])
        p = c_arr[i]
        Q[i, 0] = p - side * hw + out * (0.5 * thick)
        Q[i, 1] = p + out * (0.75 * thick)
        Q[i, 2] = p + side * hw + out * (0.5 * thick)
        Q[i, 3] = p + side * hw - out * (0.5 * thick)
        Q[i, 4] = p - out * (0.75 * thick)
        Q[i, 5] = p - side * hw - out * (0.5 * thick)
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 0. COMPANY WEAPONS & SHIELDS
# ===========================================================================================================

def build_company_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 1. Right-hand Heavy Cleaver-Falchion (`tbm_company_falchion_r`)
    m_fr = gnat.NativePropMesh()
    m_fr.add_lathe([(-0.14, 0.018), (-0.11, 0.013), (0.06, 0.014), (0.09, 0.020)], n_seg=12, mat_slot=1)
    m_fr.add_box((0.0, 0.085, 0.008), (0.014, 0.014, 0.072), mat_slot=1, bevel=0.003)
    m_fr.add_blade(
        [
            (0.09, 0.008, 0.046, 0.005),
            (0.26, 0.014, 0.056, 0.005),
            (0.46, 0.028, 0.072, 0.006),
            (0.62, 0.044, 0.084, 0.005),  # wide clipped cleaver swell!
            (0.74, 0.056, 0.048, 0.004),
            (0.80, 0.068, 0.010, 0.002),
        ],
        mat_slot=0,
    )
    props.append(gnat.export_native_prop_glb(
        "tbm_company_falchion_r",
        m_fr,
        [
            {"color": "#cfd6de", "metallic": 0.95, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#c99b38", "metallic": 0.92, "roughness": 0.28},
        ],
        {
            "label": "Tabisti Free-Company Cleaver-Falchion",
            "hand": "R",
            "kind": "scimitar",
            "grip": "fist",
            "people": "tabisti",
            "culture_label": "Tabisti (Mercenary Company)",
        },
    ))

    # 2. Left-hand Offhand Parrying Scimitar (`tbm_company_falchion_l` — Remember LeftHand -Y is thumb-side!)
    m_fl = gnat.NativePropMesh()
    m_fl.add_lathe([(-0.09, 0.020), (-0.06, 0.014), (0.11, 0.013), (0.14, 0.018)], n_seg=12, mat_slot=1)
    m_fl.add_box((0.0, -0.085, 0.008), (0.014, 0.014, 0.068), mat_slot=1, bevel=0.003)
    m_fl.add_blade(
        [
            (-0.09, 0.008, 0.044, 0.005),
            (-0.26, 0.015, 0.054, 0.005),
            (-0.46, 0.030, 0.068, 0.005),
            (-0.62, 0.046, 0.074, 0.005),
            (-0.75, 0.062, 0.012, 0.002),
        ],
        mat_slot=0,
    )
    props.append(gnat.export_native_prop_glb(
        "tbm_company_falchion_l",
        m_fl,
        [
            {"color": "#cfd6de", "metallic": 0.95, "roughness": 0.22, "relief": "watered_fluted"},
            {"color": "#45382b", "metallic": 0.30, "roughness": 0.52},
        ],
        {
            "label": "Tabisti Dervish Offhand Scimitar",
            "hand": "L",
            "kind": "shield",
            "grip": "fist",
            "low_turn": 0,
            "people": "tabisti",
            "culture_label": "Tabisti (Mercenary Company)",
        },
    ))

    # 3. Gilded Forearm Buckler (`tbm_gilded_forearm_buckler`, `L`)
    m_bk = gnat.NativePropMesh()
    m_bk.add_shield_dish(0.20, 0.18, dome_x=-0.045, thick=0.010, n_rings=6, n_seg=24, center=(-0.048, 0.0, 0.0), mat_front=0, mat_rim=1)
    m_bk.add_box((0.0, 0.0, 0.0), (0.025, 0.065, 0.014), mat_slot=1, bevel=0.003)
    props.append(gnat.export_native_prop_glb(
        "tbm_gilded_forearm_buckler",
        m_bk,
        [
            {"color": "#d9ab3e", "metallic": 0.94, "roughness": 0.24, "pattern": "tabisti/tin-mirror-tizerzai", "pat_mix": 0.45},
            {"color": "#946f24", "metallic": 0.90, "roughness": 0.32},
        ],
        {
            "label": "Tabisti Officer Gilded Forearm Buckler",
            "hand": "L",
            "kind": "shield",
            "grip": "fist",
            "low_turn": 90,
            "people": "tabisti",
            "culture_label": "Tabisti (Mercenary Company)",
        },
    ))

    # 4. Single-Edged Company War-Glaive (`tbm_company_war_glaive`, `R`, Ref #3 Center)
    m_gl = gnat.NativePropMesh()
    m_gl.add_lathe([(-0.78, 0.016), (0.00, 0.016), (0.58, 0.018), (0.68, 0.024)], n_seg=14, mat_slot=1)
    m_gl.add_lathe([(0.18, 0.019), (0.23, 0.019)], n_seg=14, mat_slot=2)
    m_gl.add_lathe([(0.54, 0.021), (0.62, 0.023)], n_seg=14, mat_slot=2)
    m_gl.add_blade(
        [
            (0.66, 0.010, 0.056, 0.006),
            (0.84, 0.016, 0.072, 0.006),
            (1.04, 0.028, 0.082, 0.006),
            (1.20, 0.042, 0.062, 0.005),
            (1.30, 0.055, 0.014, 0.002),
        ],
        mat_slot=0,
    )
    props.append(gnat.export_native_prop_glb(
        "tbm_company_war_glaive",
        m_gl,
        [
            {"color": "#d2d8e0", "metallic": 0.95, "roughness": 0.21, "relief": "watered_fluted"},
            {"color": "#26282e", "metallic": 0.25, "roughness": 0.56},
            {"color": "#d4a438", "metallic": 0.93, "roughness": 0.25},
        ],
        {
            "label": "Tabisti White-Scale Company War-Glaive",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "people": "tabisti",
            "culture_label": "Tabisti (Mercenary Company)",
        },
    ))

    # 5. Tall Curved White-Painted Company Tower-Pavise Shield (`tbm_company_white_pavise`, `L`, Ref #3 Flanks)
    m_pv = gnat.NativePropMesh()
    Rn, Cn = 11, 13
    for face_sgn, dx_off, m_slot in ((-1.0, -0.008, 0), (1.0, 0.008, 2)):
        pts = np.zeros((Rn, Cn, 3), dtype=np.float32)
        uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
        uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
        for ri in range(Rn):
            v = ri / float(Rn - 1)
            yv = -0.46 + 0.92 * v
            w_z = 0.255 * (1.0 - 0.14 * (v ** 2.0))
            for ci in range(Cn):
                u = (ci / float(Cn - 1)) * 2.0 - 1.0
                zv = u * w_z
                curve_x = -0.056 - 0.052 * (1.0 - u * u) + dx_off
                pts[ri, ci] = (curve_x, yv, zv)
                uvs[ri, ci] = (0.5 + 0.5 * u, v)
                uv2s[ri, ci] = (u, 2.0 * v - 1.0)
        m_pv._append_grid(pts, uvs, m_slot, flip=(face_sgn > 0), uv2s=uv2s)
    # Bold crimson heraldic emblem splashed on white front (-X face) + rear grip handle
    m_pv.add_box((-0.114, -0.04, 0.0), (0.006, 0.22, 0.042), mat_slot=1, bevel=0.002)
    m_pv.add_box((-0.110, -0.10, 0.075), (0.006, 0.045, 0.095), mat_slot=1, bevel=0.002)
    m_pv.add_box((0.0, 0.0, 0.0), (0.028, 0.080, 0.015), mat_slot=2, bevel=0.003)
    props.append(gnat.export_native_prop_glb(
        "tbm_company_white_pavise",
        m_pv,
        [
            {"color": "#e6e8ec", "metallic": 0.12, "roughness": 0.46, "pattern": "tabisti/tin-mirror-tizerzai", "pat_mix": 0.22},
            {"color": "#a83328", "metallic": 0.05, "roughness": 0.54},
            {"color": "#453426", "metallic": 0.0, "roughness": 0.65},
        ],
        {
            "label": "Tabisti White-Painted Company Tower-Pavise",
            "hand": "L",
            "kind": "shield",
            "grip": "fist",
            "low_turn": 90,
            "people": "tabisti",
            "culture_label": "Tabisti (Mercenary Company)",
        },
    ))
    return props


# ===========================================================================================================
# 4 ROSTER TIERS (`tab_merc_*`)
# ===========================================================================================================

def build_roster_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)

    p_tin = P("tbm_tin_silver", 0.04, panels=[PN(0.06, 0.94, "tbm_mirror", "tbm_ecru_linen", "tbm_tin_silver", 0.22)], fabric="metal.steel.brushed")
    p_ecru = P("tbm_ecru_linen", 0.07, bands=[B("bottom", 0.0, 0.22, "tbm_uncu", "tbm_sand_wrap", "tbm_ecru_linen", 0.18)], fabric="cloth.linen.fine")
    p_sand = P("tbm_sand_wrap", 0.08, fabric="cloth.canvas.oiled")
    p_dark = P("tbm_dark_leather", 0.06, fabric="leather.boot")

    p_gilt = P("tbm_gilded_brz", 0.04, panels=[PN(0.06, 0.94, "tbm_mirror", "tbm_saffron_gold", "tbm_gilded_brz", 0.20)], fabric="metal.gold")
    # Vertical saffron & plum striped cloth!
    p_striped = P(
        "tbm_saffron_gold", 0.06,
        bands=[B("bottom", 0.0, 0.26, "tbm_uncu", "tbm_plum_stripe", "tbm_saffron_gold", 0.42)],
        panels=[PN(0.04, 0.96, "tbm_uncu", "tbm_plum_stripe", "tbm_saffron_gold", 0.45)],
        fabric="cloth.silk",
    )
    p_plum = P("tbm_plum_stripe", 0.06, fabric="cloth.wool.fine")
    p_mask = P("tbm_pierced_mask", 0.04, fabric="metal.bronze")

    p_wscale = P(
        "tbm_white_scale", 0.04,
        panels=[PN(0.05, 0.95, "tbm_mirror", "tbm_tin_silver", "tbm_white_scale", 0.18)],
        fabric="armor.scale.squamata",
    )
    p_wscarf = P("tbm_white_scarf", 0.06, fabric="cloth.linen.fine")
    p_rband = P("tbm_red_band", 0.05, fabric="cloth.silk")
    p_ruby = P("tbm_ruby_gem", 0.02, fabric="glass.moonglass.leaded")
    p_emer = P("tbm_emerald_gem", 0.02, fabric="glass.moonglass.leaded")
    p_vamb = P("tbm_vamb_brown", 0.05, bands=[B("bottom", 0.0, 0.25, "tbm_uncu", "tbm_gilded_brz", "tbm_vamb_brown", 0.30)], fabric="leather.calf.tooled")
    p_khaki = P("tbm_khaki_breech", 0.07, fabric="cloth.canvas.duck.army")

    # -----------------------------------------------------------------------
    # TIER 1: `tab_merc_mirror_dervish` (Ref #1)
    # -----------------------------------------------------------------------
    h1 = list(pf.forged_galea(f"tbm_{s}_dervish_helm", p_tin, p_tin, visor_style="slit", visor_paint=p_tin, cheek_guards=True, neck_guard=True))
    ap1, _ = lib.anchor_on_part(h1[0], a_mid + up * 0.32, sink=0.004)
    h1.append(fan(
        f"tbm_{s}_dervish_plume", 0.02, 0.22, 1.05, p_ecru,
        rows=8, cols=15, tilt=0.38, back=0.05, curl=0.14,
        center=ap1, up_vec=up * 0.78 + left * 0.45 + bk * 0.40, side_vec=left * 0.75 - up * 0.35, rigid_joint="Head",
    ))
    items.append(_c(f"tbm_{s}_dervish_helm", "Plumed Fluted Tin-Mirror Visor Helm", "head", h1, covers_hair=True, covers_face=True))

    tr1 = torso_tube(f"tbm_{s}_dervish_tunic", core.TOP - 0.012, core.WAIST - 0.054, ease=0.022, paint=p_ecru, n=48, rows=20)
    sl1 = lib.tapered_sleeves(f"tbm_{s}_dervish_slv", p_ecru, end="wrist", ease=0.022, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr1, sl1)
    sh1 = lib.proud_collar_shawl(f"tbm_{s}_dervish_scarf", 0.112, p_sand, [tr1], drop=0.088, clearance=0.011)
    pd1 = pf.forged_pauldrons(f"tbm_{s}_dervish_pauldron", p_tin, trim_paint=p_tin, sides=("Left",), lames=4, haute_piece=True, ease=0.028)
    fy1 = float(tr1.P[:, :, 1].min())
    disc1 = rosette(f"tbm_{s}_mirror_disc", np.array([0.0, fy1 - 0.008, core.CHEST + 0.008]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.072, p_tin, n=20, thick=0.014)
    disc1.role = "band"
    disc1.no_conform = True
    bl1 = lib.proud_waist_belt(f"tbm_{s}_dervish_sash", core.WAIST - 0.026, core.WAIST + 0.034, p_sand, [tr1])
    tp1 = [tr1] + sl1 + [sh1] + pd1 + [disc1, bl1]
    for x in tp1:
        if getattr(x, "P", None) is not None:
            x.P[..., 2] = np.clip(x.P[..., 2], core.CROTCH - 0.018, core.TOP - 0.009)
    tent1 = _c(f"tbm_{s}_dervish_cuirass", "Tin-Mirror Tizerzai Pectoral & Engraved Left Pauldron", "torso", tp1)
    items.append(tent1)
    items.append(_c(f"tbm_{s}_dervish_vambraces", "Fluted Splinted Tin-Silver Vambraces", "gloves",
                    pf.forged_plate_gauntlets(f"tbm_{s}_dervish_vambraces", p_tin, p_dark, finger_paint=p_tin, couter=False, f0=0.38)))
    lg1, ft1 = lib.tucked_trousers_and_boots(f"tbm_{s}_dervish_kaftan", f"tbm_{s}_dervish_boots", p_sand, p_dark, p_dark, paint_cuff=p_tin, bag=0.024, boot_top=0.40)
    sk1 = pf.forged_pteruges_skirt(f"tbm_{s}_dervish_skirt", p_ecru, p_sand, metal_trim_paint=p_tin, z_bot=core.ANKLE + 0.10, n_straps=12)
    items.append(_c(f"tbm_{s}_dervish_kaftan", "Billowing Ecru Linen Dervish War-Skirt", "legs", lg1 + sk1, legged=True))
    items.append(_c(f"tbm_{s}_dervish_boots", "Wrapped Desert Skirmisher War-Boots", "feet", ft1))
    items.append(_c(f"tbm_{s}_dervish_cape", "Desert Wind-Scarf Mantle", "back", lib.dorsal_cloth_cape(f"tbm_{s}_dervish_cape", tent1, p_ecru, z_hem=core.CROTCH + 0.06)))

    # -----------------------------------------------------------------------
    # TIER 2: `tab_merc_striped_lancer` (Ref #2)
    # -----------------------------------------------------------------------
    h2: List[Part] = [
        pf.forged_skull_bowl(f"tbm_{s}_lancer_bowl", p_gilt, f_brow=0.60, f_low=-0.08, high=1.16, ease=0.018),
        sculpted_faceplate(f"tbm_{s}_lancer_mask", p_mask, f_top=0.62, f_bot=-0.04, ease=0.018, span=0.44),
    ]
    ap2, _ = lib.anchor_on_part(h2[0], a_mid + up * 0.32, sink=0.004)
    h2.append(lib.capped_tube(f"tbm_{s}_lancer_spike", [ap2, ap2 + up * 0.085], 0.016, 0.003, p_gilt, n=10, rigid_joint="Head"))
    items.append(_c(f"tbm_{s}_lancer_helm", "Gilded Crested Casque & Pierced Bronze Visage Mask", "head", h2, covers_hair=True, covers_face=True))

    tr2 = torso_tube(f"tbm_{s}_lancer_body", core.TOP - 0.012, core.WAIST - 0.054, ease=0.025, paint=p_striped, n=48, rows=20)
    sl2 = lib.tapered_sleeves(f"tbm_{s}_lancer_slv", p_striped, end="wrist", ease=0.022, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr2, sl2)
    sh2 = lib.proud_collar_shawl(f"tbm_{s}_lancer_yoke", 0.112, p_plum, [tr2], drop=0.084, clearance=0.011)
    pd2 = pf.forged_pauldrons(f"tbm_{s}_lancer_pauldrons", p_gilt, trim_paint=p_plum, lames=4, haute_piece=False, ease=0.028)
    bl2 = lib.proud_waist_belt(f"tbm_{s}_lancer_sash", core.WAIST - 0.028, core.WAIST + 0.040, p_gilt, [tr2])
    tp2 = [tr2] + sl2 + [sh2] + pd2 + [bl2]
    for x in tp2:
        if getattr(x, "P", None) is not None:
            x.P[..., 2] = np.clip(x.P[..., 2], core.CROTCH - 0.018, core.TOP - 0.009)
    tent2 = _c(f"tbm_{s}_lancer_surcoat", "Saffron-and-Plum Striped Officer Surcoat & Gilded Pauldrons", "torso", tp2)
    items.append(tent2)
    items.append(_c(f"tbm_{s}_lancer_gauntlets", "Gilded Laminar Officer Vambraces & Gauntlets", "gloves",
                    pf.forged_plate_gauntlets(f"tbm_{s}_lancer_gauntlets", p_gilt, p_dark, finger_paint=p_gilt, couter=True, f0=0.38)))
    lg2, ft2 = lib.tucked_trousers_and_boots(f"tbm_{s}_lancer_skirt", f"tbm_{s}_lancer_greaves", p_plum, p_dark, p_gilt, paint_cuff=p_gilt, bag=0.024, boot_top=0.42)
    sk2 = pf.forged_pteruges_skirt(f"tbm_{s}_striped_skirt", p_striped, p_plum, metal_trim_paint=p_gilt, z_bot=core.ANKLE + 0.08, n_straps=14)
    items.append(_c(f"tbm_{s}_lancer_skirt", "Billowing Saffron-and-Plum Striped Officer War-Skirt", "legs", lg2 + sk2, legged=True))
    items.append(_c(f"tbm_{s}_lancer_greaves", "Gilded Splinted Shin-Greaves & Desert Sabatons", "feet", ft2))
    items.append(_c(f"tbm_{s}_lancer_mantle", "Streaming Saffron-Gold Officer Mantle", "back", lib.dorsal_cloth_cape(f"tbm_{s}_lancer_mantle", tent2, p_striped, z_hem=core.KNEE + 0.04)))

    # -----------------------------------------------------------------------
    # TIER 3 (`tab_merc_white_glaive`) & TIER 4 (`tab_merc_white_pavise`) — Ref #3 Uniform White-Scale Livery!
    # -----------------------------------------------------------------------
    for u_tag, gem_paint, role_title, with_ribbons in (
        ("glaive", p_ruby, "White-Scale Glaive-Halberdier", True),
        ("pavise", p_emer, "White-Scale Tower-Pavise Breacher", False),
    ):
        px = f"tbm_{s}_{u_tag}"
        hh: List[Part] = [
            hood(f"{px}_scale_hood", p_wscale, ease=0.030, ease_low=0.046, open_front=0.92, low=-0.36, rows=14, n=36, peak=0.08, high=1.08),
            head_rings(f"{px}_red_headband", 0.58, 0.76, 0.033, p_rband, n=36, rows=5),
            head_rings(f"{px}_white_neckscarf", -0.10, 0.14, 0.028, p_wscarf, n=34, rows=4),
        ]
        clasp_pt, _ = lib.anchor_on_part(hh[1], a_mid + fwd * 0.20 + up * 0.10, sink=0.002)
        hh.append(rosette(f"{px}_forehead_clasp", clasp_pt + fwd * 0.006, fwd, left, 0.024, p_gilt, n=4, thick=0.012, rigid_joint="Head"))
        hh.append(rosette(f"{px}_forehead_gem", clasp_pt + fwd * 0.012, fwd, left, 0.013, gem_paint, n=4, thick=0.008, rigid_joint="Head"))
        if with_ribbons:
            rb_base, _ = lib.anchor_on_part(hh[1], a_mid + bk * 0.16 + up * 0.10, sink=0.002)
            for sgn, rtag in ((-1.0, "L"), (1.0, "R")):
                rpts = [
                    rb_base + left * (sgn * 0.02),
                    rb_base + bk * 0.12 + left * (sgn * 0.09) + up * 0.02,
                    rb_base + bk * 0.24 + left * (sgn * 0.18) - up * 0.05,
                ]
                hh.append(_strip(f"{px}_ribbon_{rtag}", rpts, [0.022, 0.026, 0.014], up, p_rband, rigid_joint="Head"))
        items.append(_c(f"{px}_hood", f"{role_title} Crimson-Bound Scale Hood", "head", hh, covers_hair=True, covers_face=False))

        tr_u = torso_tube(f"{px}_gambeson", core.TOP - 0.012, core.WAIST - 0.054, ease=0.022, paint=p_wscale, n=48, rows=20)
        sl_u = lib.tapered_sleeves(f"{px}_slv", p_wscarf, end="wrist", ease=0.020, ease_end=0.0078)
        lib.pre_expand_trunk_for_sleeves(tr_u, sl_u)
        sh_u = lib.proud_collar_shawl(f"{px}_neck_scarf", 0.116, p_wscarf, [tr_u], drop=0.090, clearance=0.011)
        pd_u = pf.forged_pauldrons(f"{px}_scale_mantle", p_wscale, trim_paint=p_dark, lames=3, haute_piece=False, ease=0.027)
        bl_u = lib.proud_waist_belt(f"{px}_red_belt", core.WAIST - 0.024, core.WAIST + 0.032, p_rband, [tr_u])
        fy_u = float(tr_u.P[:, :, 1].min())
        brooch_u = rosette(f"{px}_chest_gem", np.array([0.0, fy_u - 0.008, core.CHEST + 0.024]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, gem_paint, n=12, thick=0.010)
        brooch_u.role = "band"
        brooch_u.no_conform = True
        tp_u = [tr_u] + sl_u + [sh_u] + pd_u + [bl_u, brooch_u]
        for x in tp_u:
            if getattr(x, "P", None) is not None:
                x.P[..., 2] = np.clip(x.P[..., 2], core.CROTCH - 0.018, core.TOP - 0.009)
        tent_u = _c(f"{px}_scale", f"{role_title} Diamond-Scale Gambeson & Crimson Belt", "torso", tp_u)
        items.append(tent_u)

        items.append(_c(f"{px}_vambraces", f"{role_title} Gold-Chevron Brown Vambraces", "gloves",
                        pf.forged_plate_gauntlets(f"{px}_vambraces", p_vamb, p_dark, finger_paint=p_vamb, couter=False, f0=0.38)))
        lg_u, ft_u = lib.tucked_trousers_and_boots(f"{px}_breeches", f"{px}_boots", p_khaki, p_dark, p_vamb, paint_cuff=p_gilt, bag=0.024, boot_top=0.40)
        sk_u = pf.forged_pteruges_skirt(f"{px}_tassets", p_wscale, p_khaki, metal_trim_paint=p_dark, z_bot=core.KNEE + 0.04, n_straps=10, with_tassets=True, tasset_paint=p_wscale)
        items.append(_c(f"{px}_breeches", f"{role_title} White-Scale Thigh-Skirt & Khaki Breeches", "legs", lg_u + sk_u, legged=True))
        items.append(_c(f"{px}_boots", f"{role_title} Plated Desert Phalanx Boots", "feet", ft_u))
        items.append(_c(f"{px}_pack", f"{role_title} Campaign Scabbard & Ration Pack", "back",
                        lib.build_quiver_or_case_back(f"{px}_pack", tent_u, p_wscale, p_vamb, p_gilt, fletch_paint=None, n_projectiles=0)))

    return items


def main() -> None:
    t0 = time.perf_counter()
    props_list = build_company_props()

    with lib.cultural_motif_scope(MERC_HEX, MERC_PATTERNS):
        set_body("mpfb_male")
        male_items = build_roster_for_sex("m")
        set_body("mpfb_female")
        female_items = build_roster_for_sex("f")

    def _mk(s: str, tag: str, hold: Dict[str, str], h: str, t: str, g: str, l: str, f: str, b: str) -> Dict[str, Any]:
        return {
            "head": f"tbm_{s}_{h}",
            "torso": f"tbm_{s}_{t}",
            "gloves": f"tbm_{s}_{g}",
            "legs": f"tbm_{s}_{l}",
            "feet": f"tbm_{s}_{f}",
            "back": f"tbm_{s}_{b}",
            "hold": hold,
        }

    tier_patches = [
        {
            "people_id": "tabisti",
            "tier_id": "tab_merc_mirror_dervish",
            "share": 0.05,
            "label": "Free-Company Tin-Mirror Dual-Sabre Dervish",
            "male": _mk("m", "dervish", {"R": "tbm_company_falchion_r", "L": "tbm_company_falchion_l"},
                        "dervish_helm", "dervish_cuirass", "dervish_vambraces", "dervish_kaftan", "dervish_boots", "dervish_cape"),
            "female": _mk("f", "dervish", {"R": "tbm_company_falchion_r", "L": "tbm_company_falchion_l"},
                          "dervish_helm", "dervish_cuirass", "dervish_vambraces", "dervish_kaftan", "dervish_boots", "dervish_cape"),
        },
        {
            "people_id": "tabisti",
            "tier_id": "tab_merc_striped_lancer",
            "share": 0.05,
            "label": "Free-Company Saffron-Striped Partisan Officer",
            "male": _mk("m", "lancer", {"R": "msh_caravan_packhook_partisane", "L": "tbm_gilded_forearm_buckler"},
                        "lancer_helm", "lancer_surcoat", "lancer_gauntlets", "lancer_skirt", "lancer_greaves", "lancer_mantle"),
            "female": _mk("f", "lancer", {"R": "msh_caravan_packhook_partisane", "L": "tbm_gilded_forearm_buckler"},
                          "lancer_helm", "lancer_surcoat", "lancer_gauntlets", "lancer_skirt", "lancer_greaves", "lancer_mantle"),
        },
        {
            "people_id": "tabisti",
            "tier_id": "tab_merc_white_glaive",
            "share": 0.05,
            "label": "Free-Company White-Scale Glaive-Halberdier",
            "male": _mk("m", "glaive", {"R": "tbm_company_war_glaive"},
                        "glaive_hood", "glaive_scale", "glaive_vambraces", "glaive_breeches", "glaive_boots", "glaive_pack"),
            "female": _mk("f", "glaive", {"R": "tbm_company_war_glaive"},
                          "glaive_hood", "glaive_scale", "glaive_vambraces", "glaive_breeches", "glaive_boots", "glaive_pack"),
        },
        {
            "people_id": "tabisti",
            "tier_id": "tab_merc_white_pavise",
            "share": 0.05,
            "label": "Free-Company White-Scale Tower-Pavise Breacher",
            "male": _mk("m", "pavise", {"R": "tbm_company_falchion_r", "L": "tbm_company_white_pavise"},
                        "pavise_hood", "pavise_scale", "pavise_vambraces", "pavise_breeches", "pavise_boots", "pavise_pack"),
            "female": _mk("f", "pavise", {"R": "tbm_company_falchion_r", "L": "tbm_company_white_pavise"},
                          "pavise_hood", "pavise_scale", "pavise_vambraces", "pavise_breeches", "pavise_boots", "pavise_pack"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="tabisti",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_tabisti_mercenary_company",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
