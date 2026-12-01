#!/usr/bin/env python3
"""Godot-Native Recruitable PC Hero Suite (`heroes_dasri_silkhead_jimjam_native.py`).

Builds 4 complete M+F 1K PBR recruitable PC wardrobes (48 garments + 1 bespoke emissive prop):
  1. `pc_dasri_arcology_diver` (`dasri`, `0.0` `pc` + `dsn_arcology_beacon_staff`)
  2. `pc_kamal_dasri_bandit` (`dasri`, `0.0` `pc` with `msh_dasri_jezail_musket`)
  3. `pc_yuri_silkhead_mercenary` (`northern_pass_caravaneers`, `0.0` `pc` with `kur_rep_longsword` + `kur_rep_longsword_scabbard`)
  4. `pc_rolo_jimjam_thief` (`jimjam`, `0.0` `pc` with `msh_jimjam_katar_dagger`)

Writes isolated `out/z_heroes_dasri_silkhead_jimjam_manifest.json` via `tier_patches`.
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
from garments.types.limbs import limb_tube  # noqa: E402
from garments.types.headgear import turban, hood, sculpted_faceplate, head_rings, conical_hat  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


HERO_HEX = {
    # 1. Dasri Arcology Diver (`dsd_`)
    "dsd_sand_canvas":  "#bfa87e",
    "dsd_olive_slate":  "#4f594d",
    "dsd_dark_scale":   "#3b362e",
    "dsd_hose_black":   "#1c1d20",
    "dsd_pouch_brown":  "#634129",
    "dsd_amber_bulb":   "#ffb024",
    "dsd_cable_maroon": "#6e2824",
    # 2. Kamal, Dasri Bandit (`dsk_`)
    "dsk_bronze_cone":  "#8c683a",
    "dsk_keffiyeh_ecru":"#c9beab",
    "dsk_crimson_wrap": "#7a1f24",
    "dsk_leather_coat": "#4a3222",
    "dsk_brass_lame":   "#cca043",
    "dsk_sirwal_slate": "#272b36",
    "dsk_nazar_blue":   "#1f6ec9",
    # 3. Yuri, Silkhead Mercenary (`npc_yuri_`)
    "yur_silver_helm":  "#b8c0c9",
    "yur_gilt_trim":    "#cfa23e",
    "yur_brig_indigo":  "#1c2233",
    "yur_snow_fur":     "#e8e6df",
    "yur_saffron_cloak":"#cfa029",
    "yur_ring_green":   "#466e38",
    "yur_roundel_terra":"#b54824",
    "yur_emerald_gem":  "#209e52",
    # 4. Rolo, Jimjam Thief (`jjr_`)
    "jjr_ultra_indigo": "#182259",
    "jjr_midnight_hose":"#151a30",
    "jjr_maroon_slv":   "#611d29",
    "jjr_stole_cream":  "#dfd5be",
    "jjr_stole_terra":  "#b84a2b",
    "jjr_silver_tassel":"#dce0e6",
    "jjr_reed_bronze":  "#94733b",
    "jjr_thief_boot":   "#2e1f16",
}

HERO_PATTERNS = {
    "dsd_sadu":      "dasri/sadu-desert-horn",
    "dsd_hirz":      "dasri/juss-qamariya-hirz",
    "yur_borten":    "republic/saxon-borten-festive",
    "yur_ryasy":     "republic/streltsy-ryasy-braid",
    "jjr_stole":     "jimjam/jamtokku-palm-stole",
    "jjr_kavacha":   "jimjam/kavacha-clinker-scale",
    "jjr_coins":     "jimjam/zenana-coin-veil",
    "jjr_tracery":   "jimjam/shaft-tracery",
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


def _strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: str | None = None,
    role: str = "band",
    thick: float = 0.0040,
) -> Part:
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    Rn = len(c_arr)
    Q = np.zeros((Rn, 6, 3), dtype=np.float64)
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
# 0. BESPOKE PROP: Dasri Arcology Diver 5-Bulb Emissive Vacuum-Tube Beacon Staff (`dsn_arcology_beacon_staff`)
# ===========================================================================================================

def build_props() -> List[Dict[str, Any]]:
    m_st = gnat.NativePropMesh()
    # Olive-drab metal salvage shaft (-0.78 m to +0.86 m)
    m_st.add_lathe(
        [
            (-0.82, 0.005),
            (-0.76, 0.015),
            (-0.10, 0.015),
            (0.00, 0.017),
            (0.50, 0.018),
            (0.56, 0.030),  # dark coupling collar
            (0.84, 0.028),
            (0.89, 0.018),
        ],
        n_seg=14,
        mat_slot=0,
    )
    # Heavy rectangular vacuum-tube manifold housing at top (y = 0.60 .. 0.86)
    m_st.add_box((0.0, 0.73, 0.0), (0.026, 0.135, 0.032), mat_slot=1, bevel=0.004)
    m_st.add_box((0.0, 0.58, 0.0), (0.032, 0.025, 0.034), mat_slot=2, bevel=0.003)

    # 5 glowing amber vacuum-tube bulbs (3 on +Z side, 2 on -Z side, matching "Light keeper" concept art!)
    for yy in (0.65, 0.73, 0.81):
        m_st.add_box((0.0, yy, 0.082), (0.016, 0.020, 0.052), mat_slot=3, bevel=0.005)
        m_st.add_box((0.0, yy, 0.036), (0.019, 0.022, 0.010), mat_slot=2, bevel=0.002)
    for yy in (0.69, 0.78):
        m_st.add_box((0.0, yy, -0.076), (0.016, 0.020, 0.046), mat_slot=3, bevel=0.005)
        m_st.add_box((0.0, yy, -0.034), (0.019, 0.022, 0.010), mat_slot=2, bevel=0.002)

    # Looping maroon-red power cables draped along the staff!
    for k_c in range(10):
        t = k_c / 9.0
        yy = -0.18 + 0.74 * t
        zz = -0.025 - 0.115 * math.sin(math.pi * t)
        xx = 0.035 * math.sin(2.0 * math.pi * t)
        m_st.add_box((xx, yy, zz), (0.011, 0.044, 0.011), mat_slot=4, bevel=0.003)

    rec = gnat.export_native_prop_glb(
        "dsn_arcology_beacon_staff",
        m_st,
        [
            {"color": "#585c4a", "metallic": 0.65, "roughness": 0.45},
            {"color": "#6e5034", "metallic": 0.72, "roughness": 0.38},
            {"color": "#212328", "metallic": 0.82, "roughness": 0.40},
            {"color": "#ffb82e", "metallic": 0.0, "roughness": 0.12, "emissive": "#ffa619", "emissive_energy": 3.4},
            {"color": "#732622", "metallic": 0.0, "roughness": 0.56},
        ],
        {
            "label": "Dasri 5-Bulb Vacuum-Tube Arcology Beacon Staff",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "people": "dasri",
            "culture_label": "Dasri (Arcology Divers)",
        },
    )
    return [rec]


# ===========================================================================================================
# 1. DASRI ARCOLOGY DIVER (`pc_dasri_arcology_diver`)
# ===========================================================================================================

def build_diver_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "dasri"
    items: List[Dict[str, Any]] = []

    p_sand = P(
        "dsd_sand_canvas", 0.07,
        bands=[B("bottom", 0.0, 0.24, "dsd_sadu", "dsd_dark_scale", "dsd_sand_canvas", 0.26)],
        panels=[PN(0.08, 0.92, "dsd_hirz", "dsd_dark_scale", "dsd_sand_canvas", 0.20)],
        fabric="cloth.canvas.oiled",
    )
    p_olive = P("dsd_olive_slate", 0.08, fabric="cloth.canvas.duck.army")
    p_scale = P("dsd_dark_scale", 0.05, fabric="leather.calf.tooled")
    p_hose = P("dsd_hose_black", 0.05, fabric="leather.boot")
    p_pouch = P("dsd_pouch_brown", 0.06, fabric="leather.calf.tooled")
    p_amber = P("dsd_amber_bulb", 0.01, fabric="glass.moonglass.leaded")
    p_cable = P("dsd_cable_maroon", 0.06, fabric="leather.boot")

    # --- HEAD: Twisted Sand-Canvas Dasri Turban + Amber Vacuum-Tube + Multi-Lens Respirator Mask + Breathing Hose ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    h_parts = list(turban(f"dsd_{s}_diver_turban", p_sand, wrap_paint=p_olive, jewel_paint=p_scale, size=1.08, ribbons=4, f0=0.52, f1=1.10, bulge=0.044))
    # Top fabric knot + glowing amber vacuum-tube ampoule jutting from right brow of turban!
    bulb_p0 = a_mid + up * (0.94 * h_sp) + fwd * 0.095 - left * 0.042
    bulb_p1 = bulb_p0 + up * 0.052 - left * 0.068 + fwd * 0.024
    h_parts.append(lib.capped_tube(f"dsd_{s}_turban_bulb", [bulb_p0, bulb_p1], 0.018, 0.016, p_amber, n=10, rigid_joint="Head"))

    # Dark respirator faceplate + asymmetric glowing amber lenses (1 large left + 3 small right!)
    mask = sculpted_faceplate(f"dsd_{s}_respirator", p_scale, f_top=0.66, f_bot=-0.04, ease=0.018, span=0.45, rows=14, cols=21)
    h_parts.append(mask)
    h_parts.append(rosette(f"dsd_{s}_lens_big_L", a_mid + up * (0.48 * h_sp) + fwd * 0.126 + left * 0.036, fwd, left, 0.018, p_amber, n=12, thick=0.008, rigid_joint="Head"))
    for k_l, (du, dl) in enumerate(((0.52, -0.028), (0.45, -0.046), (0.42, -0.022))):
        h_parts.append(rosette(f"dsd_{s}_lens_sm_{k_l}", a_mid + up * (du * h_sp) + fwd * 0.125 + left * dl, fwd, left, 0.0085, p_amber, n=10, thick=0.007, rigid_joint="Head"))

    # Corrugated black respirator snout & upper collar hoses
    snout = a_mid + up * (0.20 * h_sp) + fwd * 0.138
    h_parts.append(lib.capped_tube(f"dsd_{s}_snout_filter", [snout - fwd * 0.02, snout + fwd * 0.025 - up * 0.02], 0.026, 0.022, p_hose, n=10, rigid_joint="Head"))

    items.append(_c(cid, f"dsd_{s}_diver_helm", "Amber-Tube Dasri Turban & Multi-Lens Arcology Respirator", "head", h_parts, covers_hair=True, covers_face=True))

    # --- TORSO: Olive-Slate Delver Coat + Ragged Dust-Capelet + Shoulder Amber Tubes + Diagonal Riveted Sand Sash + Breathing Trunk Hose ---
    coat = torso_tube(f"dsd_{s}_diver_coat", core.TOP - 0.012, core.WAIST - 0.054, ease=0.022, paint=p_olive, n=48, rows=20)
    slvs = lib.tapered_sleeves(f"dsd_{s}_diver_slv", p_hose, end="wrist", ease=0.016, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(coat, slvs)

    capelet = lib.proud_collar_shawl(f"dsd_{s}_dust_capelet", 0.122, p_olive, [coat], drop=0.098, clearance=0.011)
    sash = lib.proud_sash_baldric(f"dsd_{s}_riveted_sash", p_sand, [coat], width=0.074)
    belt = lib.proud_waist_belt(f"dsd_{s}_diver_belt", core.WAIST - 0.026, core.WAIST + 0.036, p_olive, [coat, sash])

    # Twin shoulder-mounted glowing amber vacuum-tubes + central black breathing hose looping down to hip scrubber!
    acc: List[Part] = []
    x_sh = abs(float(J("LeftArm")[0])) - 0.022
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        p0 = np.array([sgn * x_sh, -0.020, core.SHOULDER + 0.012])
        p1 = p0 + np.array([sgn * 0.038, -0.008, 0.032])
        tb = lib.capped_tube(f"dsd_{s}_sh_bulb_{tag}", [p0, p1], 0.014, 0.013, p_amber, n=10)
        tb.role = "band"
        tb.no_conform = True
        acc.append(tb)

    fy_b = float(belt.P[:, :, 1].min())
    hose_trunk = lib.capped_tube(
        f"dsd_{s}_chest_hose",
        [
            np.array([0.0, -0.118, core.TOP - 0.028]),
            np.array([0.015, -0.168, core.CHEST - 0.010]),
            np.array([0.068, fy_b - 0.018, core.WAIST + 0.010]),
            np.array([0.122, fy_b + 0.015, core.WAIST - 0.015]),
        ],
        0.015, 0.015, p_hose, n=10,
    )
    hose_trunk.role = "band"
    hose_trunk.no_conform = True
    acc.append(hose_trunk)

    for px_off, tag in ((-0.125, "R"), (0.015, "C"), (0.130, "L")):
        po = blob(f"dsd_{s}_pouch_{tag}", np.array([px_off, fy_b - 0.012, core.WAIST - 0.048]), (0.032, 0.024, 0.046), p_pouch, n=10, rows=5, role="band")
        po.no_conform = True
        acc.append(po)

    t_parts = [coat] + slvs + [capelet, sash, belt] + acc
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(cid, f"dsd_{s}_diver_coat", "Dasri Arcology Scrubber Harness & Riveted Sand-Canvas Sash", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Sand-Canvas Gauntlets with 3 Glowing Amber Vacuum-Tubes on Right Vambrace! ---
    glv_parts = list(pf.forged_plate_gauntlets(f"dsd_{s}_diver_gloves", p_sand, p_sand, finger_paint=p_scale, couter=False, f0=0.38))
    re_j, rh_j = J("RightForeArm"), J("RightHand")
    for k_v in range(3):
        u_v = 0.42 + 0.16 * k_v
        base_v = re_j + (rh_j - re_j) * u_v + np.array([-0.032, -0.022, 0.018])
        tip_v = base_v + np.array([-0.024, -0.018, 0.024])
        vb = lib.capped_tube(f"dsd_{s}_vamb_bulb_{k_v}", [base_v, tip_v], 0.009, 0.008, p_amber, n=8, rigid_joint="RightForeArm")
        vb.no_conform = True
        glv_parts.append(vb)
    items.append(_c(cid, f"dsd_{s}_diver_gloves", "3-Tube Amber Vacuum-Vambrace & Sand-Canvas Delver Gloves", "gloves", glv_parts))

    # --- LEGS & FEET: Olive-Slate Delver Skirt + Embossed Leather Scale-Plates + Riveted Sand-Canvas Left Apron ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"dsd_{s}_diver_skirt",
        f"dsd_{s}_diver_boots",
        p_olive,
        p_hose,
        p_scale,
        paint_cuff=p_olive,
        bag=0.020,
        boot_top=0.36,
    )
    skirts = pf.forged_pteruges_skirt(
        f"dsd_{s}_scale_apron",
        p_sand,
        p_olive,
        metal_trim_paint=p_scale,
        z_bot=core.ANKLE + 0.06,
        n_straps=10,
        with_tassets=True,
        tasset_paint=p_scale,
    )
    items.append(_c(cid, f"dsd_{s}_diver_skirt", "Riveted Sand-Canvas Apron, Tooled Scale-Tassets & Olive Delver Skirt", "legs", tr_l + skirts, legged=True))
    items.append(_c(cid, f"dsd_{s}_diver_boots", "Sealed Black-Rubberized Arcology Delver Boots", "feet", bt_f))

    # --- BACK: Dorsal Rebreather Filter Scrubber & Maroon Power-Hose Pack ---
    items.append(_c(
        cid,
        f"dsd_{s}_diver_scrubber",
        "Dorsal Arcology Air-Scrubber & Power-Hose Pack",
        "back",
        lib.build_quiver_or_case_back(f"dsd_{s}_diver_scrubber", torso_ent, p_olive, p_scale, p_cable, fletch_paint=p_amber, n_projectiles=2, tilt_x=0.04),
    ))
    return items


# ===========================================================================================================
# 2. KAMAL, DASRI BANDIT (`pc_kamal_dasri_bandit`)
# ===========================================================================================================

def build_kamal_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "dasri"
    items: List[Dict[str, Any]] = []

    p_cone = P("dsk_bronze_cone", 0.04, fabric="metal.bronze")
    p_keff = P(
        "dsk_keffiyeh_ecru", 0.07,
        bands=[B("bottom", 0.0, 0.28, "dsd_sadu", "dsk_crimson_wrap", "dsk_keffiyeh_ecru", 0.28)],
        fabric="cloth.linen.fine",
    )
    p_crim = P("dsk_crimson_wrap", 0.06, fabric="cloth.wool.fine")
    p_coat = P(
        "dsk_leather_coat", 0.06,
        bands=[B("bottom", 0.0, 0.22, "dsd_hirz", "dsk_bronze_cone", "dsk_leather_coat", 0.20)],
        fabric="leather.calf.tooled",
    )
    p_brass = P("dsk_brass_lame", 0.04, fabric="armor.lamellar.bronze")
    p_sirwal = P("dsk_sirwal_slate", 0.07, fabric="cloth.wool.broadcloth")
    p_nazar = P("dsk_nazar_blue", 0.02, fabric="glass.moonglass.leaded")

    # --- HEAD: Pointed Bronze Conical Cap + Patterned Crimson/Indigo Turban Coil + Neck Keffiyeh ---
    h_parts: List[Part] = []
    h_parts.append(conical_hat(f"dsk_{s}_bronze_cone", p_cone, f_base=0.64, f_top=1.22, r_base=0.125, r_top=0.010, rows=10, n=36))
    h_parts.extend(turban(f"dsk_{s}_bandit_turban", p_crim, wrap_paint=p_keff, jewel_paint=p_brass, size=0.98, ribbons=3, f0=0.54, f1=0.92, bulge=0.036))
    h_parts.append(head_rings(f"dsk_{s}_keffiyeh_hood", -0.08, 0.24, 0.026, p_keff, n=34, rows=5))
    items.append(_c(cid, f"dsk_{s}_kamal_turban", "Conical Bronze Cap, Crimson Turban & Highwayman Keffiyeh", "head", h_parts, covers_hair=True, covers_face=False))

    # --- TORSO: Tooled Leather Coat + Brass Lamellar Chest-Placard + Crossed Bandoliers + Nazar Amulet + Jambiya Sash ---
    coat = torso_tube(f"dsk_{s}_bandit_coat", core.TOP - 0.012, core.WAIST - 0.054, ease=0.022, paint=p_coat, n=48, rows=20)
    slvs = lib.tapered_sleeves(f"dsk_{s}_bandit_slv", p_coat, end="wrist", ease=0.017, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(coat, slvs)

    scarf = lib.proud_collar_shawl(f"dsk_{s}_keff_shawl", 0.108, p_keff, [coat], drop=0.086, clearance=0.010)
    pauldrons = pf.forged_pauldrons(f"dsk_{s}_leather_pads", p_coat, trim_paint=p_cone, lames=2, haute_piece=False, ease=0.026)
    bandolier = lib.proud_sash_baldric(f"dsk_{s}_bandolier", p_coat, [coat], width=0.058)
    kumash = lib.proud_waist_belt(f"dsk_{s}_crimson_kumash", core.WAIST - 0.028, core.WAIST + 0.038, p_crim, [coat, bandolier])

    # Asymmetrical gleaming brass lamellar left-chest placard (+X is Left in MPFB!) + blue evil-eye Nazar throat amulet!
    fy_c = float(coat.P[:, :, 1].min())
    nazar = rosette(f"dsk_{s}_nazar_eye", np.array([0.0, fy_c - 0.008, core.TOP - 0.048]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.018, p_nazar, n=12, thick=0.009)
    nazar.role = "band"
    nazar.no_conform = True

    placard_pts = [
        np.array([0.058, fy_c - 0.014, core.CHEST + 0.068]),
        np.array([0.062, fy_c - 0.018, core.CHEST + 0.005]),
        np.array([0.056, fy_c - 0.014, core.WAIST + 0.055]),
    ]
    placard = _strip(f"dsk_{s}_brass_lamellar", placard_pts, [0.095, 0.102, 0.088], [0.2, -1.0, 0.0], p_brass, role="band", thick=0.006)

    # Tucked curved jambiya hilt jutting above waist sash!
    fy_b = float(kumash.P[:, :, 1].min())
    jambiya = lib.capped_tube(
        f"dsk_{s}_tucked_jambiya",
        [np.array([0.035, fy_b - 0.012, core.WAIST + 0.010]), np.array([0.095, fy_b - 0.016, core.WAIST + 0.065])],
        0.015, 0.018, p_cone, n=8,
    )
    jambiya.role = "band"
    jambiya.no_conform = True

    t_parts = [coat] + slvs + [scarf] + pauldrons + [bandolier, kumash, nazar, placard, jambiya]
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(cid, f"dsk_{s}_kamal_coat", "Brass-Lamellar Placard, Nazar Talisman & Highwayman Bandolier Coat", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES, LEGS, FEET, BACK ---
    items.append(_c(
        cid,
        f"dsk_{s}_kamal_bracers",
        "Tooled Leather Highwayman Vambraces & Trailing Keffiyeh Wrap",
        "gloves",
        pf.forged_plate_gauntlets(f"dsk_{s}_kamal_bracers", p_coat, p_sirwal, finger_paint=p_coat, couter=True, f0=0.40),
    ))

    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"dsk_{s}_kamal_sirwal",
        f"dsk_{s}_kamal_boots",
        p_sirwal,
        p_coat,
        p_coat,
        paint_cuff=p_cone,
        bag=0.032,
        boot_top=0.38,
    )
    coat_skirts = pf.forged_pteruges_skirt(
        f"dsk_{s}_fringed_skirts",
        p_coat,
        p_crim,
        metal_trim_paint=p_cone,
        z_bot=core.KNEE - 0.06,
        n_straps=10,
        with_tassets=False,
    )
    items.append(_c(cid, f"dsk_{s}_kamal_sirwal", "Crimson-Fringed Tooled Leather Skirts & Baggy Slate Sirwal", "legs", tr_l + coat_skirts, legged=True))
    items.append(_c(cid, f"dsk_{s}_kamal_boots", "Dust-Worn Dasri Raider Riding Boots", "feet", bt_f))
    items.append(_c(
        cid,
        f"dsk_{s}_kamal_pack",
        "Bandit Powder-Horn & Shot-Pouch Dorsal Sling",
        "back",
        lib.build_quiver_or_case_back(f"dsk_{s}_kamal_pack", torso_ent, p_coat, p_crim, p_cone, fletch_paint=None, n_projectiles=0),
    ))
    return items


# ===========================================================================================================
# 3. YURI, SILKHEAD MERCENARY (`pc_yuri_silkhead_mercenary`, `northern_pass_caravaneers`)
# ===========================================================================================================

def build_yuri_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "northern_pass_caravaneers"
    items: List[Dict[str, Any]] = []

    p_silver = P("yur_silver_helm", 0.04, fabric="metal.steel.brushed")
    p_gilt = P("yur_gilt_trim", 0.04, fabric="metal.gold")
    p_brig = P(
        "yur_brig_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.24, "yur_ryasy", "yur_silver_helm", "yur_brig_indigo", 0.28)],
        panels=[PN(0.06, 0.94, "yur_borten", "yur_silver_helm", "yur_brig_indigo", 0.20)],
        fabric="armor.scale.squamata",
    )
    p_fur = P("yur_snow_fur", 0.12, fabric="fur.sheepskin")
    p_cloak = P(
        "yur_saffron_cloak", 0.06,
        bands=[B("bottom", 0.0, 0.22, "yur_borten", "yur_roundel_terra", "yur_saffron_cloak", 0.30)],
        panels=[PN(0.06, 0.94, "yur_borten", "yur_ring_green", "yur_saffron_cloak", 0.24)],
        fabric="cloth.wool.fine",
    )
    p_terra = P(
        "yur_roundel_terra", 0.06,
        bands=[B("bottom", 0.0, 0.30, "yur_borten", "yur_snow_fur", "yur_roundel_terra", 0.32)],
        fabric="leather.calf.tooled",
    )
    p_emerald = P("yur_emerald_gem", 0.02, fabric="glass.moonglass.leaded")

    # --- HEAD: Fluted Silver-and-Gilt Shishak Dome + Cross Finial + Snowy White Fur Brim + Russet Scale Aventail ---
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    h_parts: List[Part] = []
    h_parts.append(pf.forged_skull_bowl(f"yur_{s}_shishak_dome", p_silver, f_brow=0.62, f_low=-0.06, high=1.18, ease=0.018, medial_comb=0.005))
    h_parts.append(head_rings(f"yur_{s}_fur_brim", 0.56, 0.74, 0.032, p_fur, n=38, rows=5))
    fin_p0, _ = lib.anchor_on_part(h_parts[0], a_mid + up * 0.32, sink=0.004)
    h_parts.append(lib.capped_tube(f"yur_{s}_helm_finial", [fin_p0, fin_p0 + up * 0.068], 0.016, 0.004, p_gilt, n=10, rigid_joint="Head"))
    # Russet-gold scale aventail framing sides & nape (open bearded face!)
    av_grid = np.zeros((7, 15, 3), dtype=np.float64)
    for ri in range(7):
        v = ri / 6.0
        zc = float(a_mid[2]) + (0.52 - 0.74 * v) * h_sp
        rr = 0.114 + 0.036 * v
        for ci in range(15):
            ang = math.radians(-115.0 + 230.0 * (ci / 14.0))
            av_grid[ri, ci] = a_mid + np.array([math.sin(ang) * rr, math.cos(ang) * rr, zc - float(a_mid[2])])
    h_parts.append(pf.solidify_plate_grid(f"yur_{s}_aventail", av_grid, p_terra, thick=0.0038, rim_lip=0.0014, rigid_joint="Head", no_conform=True))

    items.append(_c(cid, f"yur_{s}_yuri_shishak", "Fur-Brimmed Silver-and-Gilt Silkhead Shishak & Scale Aventail", "head", h_parts, covers_hair=True, covers_face=False))

    # --- TORSO: Studded Indigo-Black Brigandine + Saffron/Terracotta Solar Shoulder-Mantle & Buckle-Baldric + Emerald Belt ---
    cui, fn_cui = pf.forged_cuirass(f"yur_{s}_kuyak", p_brig, trim_paint=p_silver, style="lorica", ease=0.024)
    slvs = lib.tapered_sleeves(f"yur_{s}_kuyak_slv", p_brig, end="wrist", ease=0.017, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui, slvs)

    # Terracotta-and-ivory Slavic/Silkhead solar shoulder-mantle + wide saffron buckle-baldric!
    shawl = lib.proud_collar_shawl(f"yur_{s}_solar_mantle", 0.124, p_terra, [cui], drop=0.096, clearance=0.012)
    baldric = lib.proud_sash_baldric(f"yur_{s}_buckle_strap", p_cloak, [cui], width=0.068)
    belt = lib.proud_waist_belt(f"yur_{s}_gilt_belt", core.WAIST - 0.028, core.WAIST + 0.040, p_gilt, [cui, baldric])

    # Double emerald-inlaid gold belt clasps + golden shoulder buckle!
    fy_b = float(belt.P[:, :, 1].min())
    em_top = rosette(f"yur_{s}_em_clasp_1", np.array([0.0, fy_b - 0.007, core.WAIST + 0.020]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.022, p_emerald, n=4, thick=0.012)
    em_bot = rosette(f"yur_{s}_em_clasp_2", np.array([0.0, fy_b - 0.007, core.WAIST - 0.010]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.022, p_emerald, n=4, thick=0.012)
    sh_bkl = rosette(f"yur_{s}_sh_buckle", np.array([-0.035, float(cui.P[:, :, 1].min()) - 0.016, core.SHOULDER - 0.018]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.028, p_gilt, n=12, thick=0.012)
    for pt_x in (em_top, em_bot, sh_bkl):
        pt_x.role = "band"
        pt_x.no_conform = True

    t_parts = [cui] + slvs + fn_cui(cui) + [shawl, baldric, belt, em_top, em_bot, sh_bkl]
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(cid, f"yur_{s}_yuri_brigandine", "Studded Indigo Kuyak Brigandine & Solar-Roundel Cloak-Strap", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Snowy White Fur-Cuffed Studded Indigo Gauntlets ---
    items.append(_c(
        cid,
        f"yur_{s}_yuri_gauntlets",
        "White-Fur-Cuffed Studded Silkhead Gauntlets",
        "gloves",
        pf.forged_plate_gauntlets(f"yur_{s}_yuri_gauntlets", p_fur, p_brig, finger_paint=p_silver, couter=False, f0=0.44),
    ))

    # --- LEGS & FEET: Fur-Hemmed Diamond-Tasset Brigandine Skirt + Scrollwork Russet/Silver Greaves & Sabatons ---
    tr_l, _ = lib.tucked_trousers_and_boots(
        f"yur_{s}_yuri_tassets",
        f"yur_{s}_tmp_bt",
        p_brig,
        p_terra,
        p_silver,
        bag=0.022,
    )
    skirts = pf.forged_pteruges_skirt(
        f"yur_{s}_diamond_skirt",
        p_terra,
        p_brig,
        metal_trim_paint=p_fur,
        z_bot=core.KNEE + 0.03,
        n_straps=12,
        with_tassets=True,
        tasset_paint=p_silver,
    )
    items.append(_c(cid, f"yur_{s}_yuri_tassets", "Fur-Hemmed Brigandine Diamond-Tassets & Bloused Breeches", "legs", tr_l + skirts, legged=True))

    items.append(_c(
        cid,
        f"yur_{s}_yuri_sabatons",
        "Russet-and-Silver Scrollwork Greaves & Riveted Steel Sabatons",
        "feet",
        pf.forged_greaves_and_sabatons(f"yur_{s}_yuri_sabatons", p_silver, trim_paint=p_terra, boot_leather_paint=p_terra, poleyn=True, sabatons=True),
    ))

    # --- BACK: Saffron-Mustard Green-Ring-Patterned Silkhead Captain's Cloak ---
    # Pass `None` to `dorsal_cloth_cape` and disable runtime cloth chain (`cp.cloth = None`) with monotonic dorsal clearance
    # over `cui`, `shawl`, `belt`, and `tr` so the cloak hangs smoothly without bunching or piling up in back!
    from scipy.spatial import cKDTree
    cape_pts = lib.dorsal_cloth_cape(f"yur_{s}_yuri_cloak", None, p_cloak, z_hem=core.ANKLE + 0.14)
    cp_y = cape_pts[0]
    Rc_y, Cc_y = cp_y.P.shape[:2]
    cp_y.cloth = None
    t_dense_y = lib.dense_surface_pts([cui, shawl, baldric, belt, *tr_l, *skirts])
    if t_dense_y is not None and len(t_dense_y):
        tb_back_y = t_dense_y[(t_dense_y[:, 1] > 0.020) & (t_dense_y[:, 1] < 0.25) & (np.abs(t_dense_y[:, 0]) <= 0.23)]
        if len(tb_back_y):
            tb_tree_y = cKDTree(tb_back_y[:, [0, 2]])
            for ri_y in range(1, Rc_y):
                w_ramp_y = min(1.0, ri_y / 2.0)
                for cj_y in range(Cc_y):
                    px_c, py_c, pz_c = float(cp_y.P[ri_y, cj_y, 0]), float(cp_y.P[ri_y, cj_y, 1]), float(cp_y.P[ri_y, cj_y, 2])
                    if pz_c <= core.SHOULDER - 0.020:
                        d_n, i_n = tb_tree_y.query([px_c, pz_c], k=min(24, len(tb_back_y)))
                        near_m = np.atleast_1d(i_n)[np.atleast_1d(d_n) <= 0.042]
                        if len(near_m):
                            y_req = min(float(tb_back_y[near_m, 1].max()) + 0.018, 0.255)
                            if py_c < y_req:
                                cp_y.P[ri_y, cj_y, 1] = py_c * (1.0 - w_ramp_y) + y_req * w_ramp_y
            for ri_y in range(1, Rc_y):
                cp_y.P[ri_y, :, 1] = np.minimum(np.maximum(cp_y.P[ri_y, :, 1], cp_y.P[ri_y - 1, :, 1] + 0.0008), 0.275)
    items.append(_c(
        cid,
        f"yur_{s}_yuri_cloak",
        "Saffron Green-Ringed Silkhead Caravan-Captain Cloak",
        "back",
        cape_pts,
    ))
    return items


# ===========================================================================================================
# 4. ROLO, JIMJAM THIEF (`pc_rolo_jimjam_thief`, `jimjam`)
# ===========================================================================================================

def build_rolo_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "jimjam"
    items: List[Dict[str, Any]] = []

    p_indigo = P(
        "jjr_ultra_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.22, "jjr_tracery", "jjr_silver_tassel", "jjr_ultra_indigo", 0.26)],
        panels=[PN(0.06, 0.94, "jjr_coins", "jjr_ultra_indigo", "jjr_midnight_hose", 0.18)],
        fabric="cloth.silk.shot",
    )
    p_hose = P("jjr_midnight_hose", 0.06, fabric="cloth.silk.slub")
    p_maroon = P("jjr_maroon_slv", 0.06, fabric="cloth.linen.fine")
    p_stole = P(
        "jjr_stole_cream", 0.06,
        bands=[B("bottom", 0.0, 0.36, "jjr_stole", "jjr_stole_terra", "jjr_stole_cream", 0.42)],
        panels=[PN(0.05, 0.95, "jjr_stole", "jjr_stole_terra", "jjr_stole_cream", 0.38)],
        fabric="cloth.linen.fine",
    )
    p_silver = P("jjr_silver_tassel", 0.03, fabric="metal.steel.brushed")
    p_reed = P(
        "jjr_reed_bronze", 0.04,
        panels=[PN(0.05, 0.95, "jjr_kavacha", "jjr_silver_tassel", "jjr_reed_bronze", 0.20)],
        fabric="armor.lamellar.bronze",
    )
    p_boot = P("jjr_thief_boot", 0.05, fabric="leather.calf.tooled")

    # --- HEAD: Open-Front Deep Ultramarine-Indigo Draped Cowl-Hood + Gold Brow-Chain & Beaded Temple Locks ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    h_parts: List[Part] = [hood(f"jjr_{s}_indigo_hood", p_indigo, ease=0.034, ease_low=0.052, open_front=0.96, low=-0.38, rows=14, n=36, peak=0.04, high=1.02)]
    # Gold brow-chain & white nose-bridge dots!
    brow_ch = [
        a_mid + up * (0.64 * h_sp) + fwd * 0.112 - left * 0.068,
        a_mid + up * (0.66 * h_sp) + fwd * 0.120,
        a_mid + up * (0.64 * h_sp) + fwd * 0.112 + left * 0.068,
    ]
    h_parts.append(lib.capped_tube(f"jjr_{s}_brow_chain", brow_ch, 0.0035, 0.0035, p_reed, n=6, rigid_joint="Head"))
    items.append(_c(cid, f"jjr_{s}_rolo_hood", "Ultramarine-Indigo Draped Cowl-Hood & Gold Brow-Chain", "head", h_parts, covers_hair=False, covers_face=False))

    # --- TORSO: Ribbed Dark Brigandine + Geometric Cream/Terracotta Stole Lapels + Asymmetric Indigo Cowl-Mantle w/ Silver Tassels ---
    brig = torso_tube(f"jjr_{s}_ribbed_vest", core.TOP - 0.012, core.WAIST - 0.054, ease=0.021, paint=p_boot, n=48, rows=20)
    slvs = lib.tapered_sleeves(f"jjr_{s}_maroon_slv", p_maroon, end="wrist", ease=0.018, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(brig, slvs)

    # Asymmetric ultramarine-indigo draped shoulder cowl-mantle + geometric Jimjam stole lapels!
    indigo_cowl = lib.proud_collar_shawl(f"jjr_{s}_indigo_cowl", 0.124, p_indigo, [brig], drop=0.100, clearance=0.012)
    stole_sash = lib.proud_sash_baldric(f"jjr_{s}_woven_stole", p_stole, [brig], width=0.072)
    black_sash = lib.proud_waist_belt(f"jjr_{s}_black_sash", core.WAIST - 0.026, core.WAIST + 0.036, p_boot, [brig, stole_sash])

    # Gold left-clavicle brooch + dangling silver-white diamond-topped ribbon tassels across left chest!
    fy_c = float(indigo_cowl.P[:, :, 1].min())
    brooch = rosette(f"jjr_{s}_gold_brooch", np.array([0.062, fy_c - 0.008, core.SHOULDER + 0.006]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.018, p_reed, n=12, thick=0.009)
    brooch.role = "band"
    brooch.no_conform = True

    tassels: List[Part] = [brooch]
    for k_t in range(4):
        tx = 0.025 + 0.036 * k_t
        tz_top = core.CHEST + 0.035 - 0.012 * k_t
        ty = fy_c - 0.012 + 0.010 * k_t
        ts = _strip(
            f"jjr_{s}_chest_tassel_{k_t}",
            [np.array([tx, ty, tz_top]), np.array([tx, ty - 0.004, tz_top - 0.088])],
            [0.016, 0.013],
            [0.0, -1.0, 0.0],
            p_silver,
            role="band",
        )
        tassels.append(ts)

    t_parts = [brig] + slvs + [indigo_cowl, stole_sash, black_sash] + tassels
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(cid, f"jjr_{s}_rolo_vest", "Woven Jamtokku-Stole Vest & Silver-Tasseled Ultramarine Cowl", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Cord-Wrapped Thief Bracers & Fingerless Lockpick Wraps ---
    items.append(_c(
        cid,
        f"jjr_{s}_rolo_wraps",
        "Cord-Wrapped Leather Thief Bracers & Fingerless Wraps",
        "gloves",
        pf.full_gloves(f"jjr_{s}_rolo_wraps", p_stole, p_boot, finger_paint=p_indigo, f0=0.42, knuckle_paint=p_reed),
    ))

    # --- LEGS & FEET: Baggy Midnight-Indigo Sirwal + Central Woven Tapestry Stole & Fluted Bronze Reed Hip-Tassets + Buckled Boots ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"jjr_{s}_rolo_sirwal",
        f"jjr_{s}_rolo_boots",
        p_hose,
        p_boot,
        p_boot,
        paint_cuff=p_silver,
        bag=0.038,
        boot_top=0.40,
    )
    hip_tassets = pf.forged_pteruges_skirt(
        f"jjr_{s}_stole_tassets",
        p_stole,
        p_indigo,
        metal_trim_paint=p_reed,
        z_bot=core.KNEE + 0.08,
        n_straps=8,
        with_tassets=True,
        tasset_paint=p_reed,
    )
    items.append(_c(cid, f"jjr_{s}_rolo_sirwal", "Baggy Midnight-Indigo Sirwal, Woven Stole & Bronze Reed-Tassets", "legs", tr_l + hip_tassets, legged=True))
    items.append(_c(cid, f"jjr_{s}_rolo_boots", "Silver-Corded Espresso Leather Jimjam Thief Boots", "feet", bt_f))

    # --- BACK: Sweeping Floor-Length Ultramarine-Indigo Thief's Cloak with Silver-White Fringe ---
    items.append(_c(
        cid,
        f"jjr_{s}_rolo_cloak",
        "Floor-Length Silver-Tasseled Ultramarine-Indigo Thief Cloak",
        "back",
        lib.dorsal_cloth_cape(f"jjr_{s}_rolo_cloak", torso_ent, p_indigo, z_hem=core.ANKLE + 0.05),
    ))
    return items


# ===========================================================================================================
# OUTFIT DICTIONARIES
# ===========================================================================================================

def diver_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"dsd_{s}_diver_helm",
        "torso": f"dsd_{s}_diver_coat",
        "gloves": f"dsd_{s}_diver_gloves",
        "legs": f"dsd_{s}_diver_skirt",
        "feet": f"dsd_{s}_diver_boots",
        "back": f"dsd_{s}_diver_scrubber",
        "hold": {"R": "dsn_arcology_beacon_staff"},
        "role": "pc",
        "ancestry": {"african": 0.30, "caucasian": 0.55, "asian": 0.15},
        "skin": ["#8f684d"],
        "hair_colors": ["#1e1815"],
        "eye_colors": ["#593a22"],
        "morph": {"muscle": 0.68, "weight": 0.52},
    }


def kamal_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"dsk_{s}_kamal_turban",
        "torso": f"dsk_{s}_kamal_coat",
        "gloves": f"dsk_{s}_kamal_bracers",
        "legs": f"dsk_{s}_kamal_sirwal",
        "feet": f"dsk_{s}_kamal_boots",
        "back": f"dsk_{s}_kamal_pack",
        "hold": {"R": "msh_dasri_jezail_musket"},
        "role": "pc",
        "ancestry": {"caucasian": 0.65, "african": 0.25, "asian": 0.10},
        "skin": ["#997052"],
        "hair_colors": ["#1c1715"],
        "eye_colors": ["#382419"],
        "morph": {"muscle": 0.78, "weight": 0.54, "age": 0.58},
    }
    if s == "m":
        out["beard"] = "beard_cm_02_full_swept_chevron"
    return out


def yuri_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"yur_{s}_yuri_shishak",
        "torso": f"yur_{s}_yuri_brigandine",
        "gloves": f"yur_{s}_yuri_gauntlets",
        "legs": f"yur_{s}_yuri_tassets",
        "feet": f"yur_{s}_yuri_sabatons",
        "back": f"yur_{s}_yuri_cloak",
        "hold": {"R": "kur_rep_longsword", "L": "kur_rep_longsword_scabbard"},
        "role": "pc",
        "ancestry": {"african": 0.85, "caucasian": 0.15},
        "skin": ["#2d221e"],
        "hair_colors": ["#171413"],
        "eye_colors": ["#36241b"],
        "sliders": {"shoulders": 0.72, "chest": 0.70, "build": 0.78},
        "morph": {"muscle": 0.86, "weight": 0.60, "proportion": 0.62},
    }
    if s == "m":
        out["beard"] = "beard_s5_04_burgher_round"
    return out


def rolo_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"jjr_{s}_rolo_hood",
        "torso": f"jjr_{s}_rolo_vest",
        "gloves": f"jjr_{s}_rolo_wraps",
        "legs": f"jjr_{s}_rolo_sirwal",
        "feet": f"jjr_{s}_rolo_boots",
        "back": f"jjr_{s}_rolo_cloak",
        "hold": {"R": "msh_jimjam_katar_dagger"},
        "role": "pc",
        "ancestry": {"african": 0.88, "caucasian": 0.12},
        "skin": ["#2b1e19"],
        "hair": "braided_curly_beads4",
        "hair_colors": ["#24201f"],
        "eye_colors": ["#dcd4c0"],
        "morph": {"muscle": 0.74, "weight": 0.48, "age": 0.60},
    }
    if s == "m":
        out["beard"] = "beard_s4_07_dagger_ducktail"
    return out


def main() -> None:
    t0 = time.perf_counter()
    props_list = build_props()

    with lib.cultural_motif_scope(HERO_HEX, HERO_PATTERNS):
        set_body("mpfb_male")
        male_items = (
            build_diver_for_sex("m")
            + build_kamal_for_sex("m")
            + build_yuri_for_sex("m")
            + build_rolo_for_sex("m")
        )
        set_body("mpfb_female")
        female_items = (
            build_diver_for_sex("f")
            + build_kamal_for_sex("f")
            + build_yuri_for_sex("f")
            + build_rolo_for_sex("f")
        )

    tier_patches = [
        {
            "people_id": "dasri",
            "tier_id": "pc_dasri_arcology_diver",
            "share": 0.0,
            "label": "Dasri Arcology Diver · Light-Keeper Delver (PC)",
            "male": diver_outfit("m"),
            "female": diver_outfit("f"),
        },
        {
            "people_id": "dasri",
            "tier_id": "pc_kamal_dasri_bandit",
            "share": 0.0,
            "label": "Kamal · Dasri Jezail Highwayman (PC)",
            "male": kamal_outfit("m"),
            "female": kamal_outfit("f"),
        },
        {
            "people_id": "northern_pass_caravaneers",
            "tier_id": "pc_yuri_silkhead_mercenary",
            "share": 0.0,
            "label": "Yuri · Silkhead Free-Company Captain (PC)",
            "male": yuri_outfit("m"),
            "female": yuri_outfit("f"),
        },
        {
            "people_id": "jimjam",
            "tier_id": "pc_rolo_jimjam_thief",
            "share": 0.0,
            "label": "Rolo · Indigo-Cloak Jimjam Master Thief (PC)",
            "male": rolo_outfit("m"),
            "female": rolo_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="dasri",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_dasri_silkhead_jimjam",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
