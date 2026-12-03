#!/usr/bin/env python3
"""Cluster 2 — All 12 `catch_twins_caravaneers` 1K PBR Tiers + `hero_dalil_two_horns`
(`godot/tools/godot_native_garments/_c2_caravaneers.py`).

Ports all 10 legacy `catch_twins_caravaneers` tiers (`two_horns_guide` .. `gills_salt_peddler`) to bespoke
1K PBR M/F garments (`ctc_{m,f}_*`), adds 2 net-new Xanadu silk/tea corridor tiers (`xan_silk_karavan_bashi`,
`xan_oasis_serai_factor`), and builds `hero_dalil_two_horns` (`c2h_{m,f}_dalil_*`).
Eliminates 100% of legacy `112-vert` `_box()` blobs and `slot='back'` `pack_straps()`, replacing every backpack
with Layer-Audit-compliant two-surface `lib.dorsal_pack_pad` + sculpted 3D bevelled coffers, urns, hods & racks!
"""
from __future__ import annotations

import copy
from decimal import Decimal, ROUND_HALF_UP
import json
import math
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np

import arms_wardrobe_lib as lib
from garments import core
from garments.core import Part, J, L, R, spine_at, head_frame, chest_front
from garments.paint import P, B, PN, COTTON, WOOL
from garments.types.torso import torso_tube, stand_collar, pauldron
from garments.types.footwear import sandal
from garments.types.headgear import head_landmarks_exact, brim, crest, horn
from garments.types.accoutrements import blob, rosette

from chichani_native import (
    _spherical_skull_bowl,
    _extrude_nape_guard_from_bowl,
    _brow_band,
    _sealed_gloves,
)
from tabisti_native import _outside_in_litham_veil
from _c2_props_pbr import compile_c2_piece, GODOT_CHAR_DIR

CULTURE_CAR = "catch_twins_caravaneers"


# ===========================================================================================================
# 1. SCULPTED 3D BACKPACK / COFFER / URN PRIMITIVES (ZERO 112-VERT `_box()` BLOBS & ZERO `pack_straps`!)
# ===========================================================================================================

def sculpted_coffer_part(
    name: str,
    center: Sequence[float],
    width: float,
    height: float,
    depth: float,
    paint: Any,
    arch_lid: float = 0.016,
    n_ring: int = 24,
) -> Part:
    """Sculpted 24-col x 11-row chamfered chest/coffer/hod with vaulted lid & molded base plinth (`264` verts)."""
    cx, cy, cz = float(center[0]), float(center[1]), float(center[2])
    hw, hh, hd = 0.5 * float(width), 0.5 * float(height), 0.5 * float(depth)
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    ring_xz = np.zeros((n_ring, 2), dtype=np.float64)
    for j, an in enumerate(angs):
        ca, sa = math.cos(an), math.sin(an)
        denom = (abs(ca) ** 4.5 + abs(sa) ** 4.5) ** (1.0 / 4.5)
        ring_xz[j] = ((ca / max(denom, 1e-6)) * hw, (sa / max(denom, 1e-6)) * hd)

    prof = [
        (-hh, 0.03, 0.0),
        (-hh, 0.94, 0.0),
        (-hh * 0.86, 1.03, 0.0),
        (-hh * 0.45, 1.00, 0.0),
        (0.0, 1.00, 0.0),
        (hh * 0.45, 1.00, 0.0),
        (hh * 0.78, 1.04, 0.0),
        (hh * 0.88, 1.02, arch_lid * 0.55),
        (hh, 0.92, arch_lid),
        (hh, 0.35, arch_lid * 1.12),
        (hh, 0.03, arch_lid * 1.15),
    ]
    Q = np.zeros((len(prof), n_ring, 3), dtype=np.float64)
    for i, (dz, sc, dome) in enumerate(prof):
        for j in range(n_ring):
            x_rel = ring_xz[j, 0] * sc
            y_rel = ring_xz[j, 1] * sc
            lid_z = dome * max(0.0, 1.0 - (x_rel / max(hw, 1e-4)) ** 2)
            Q[i, j] = (cx + x_rel, cy + y_rel, cz + dz + lid_z)
    pt = Part(name, Q, True, ["body"] * len(prof), paint, rigid_joint="Spine2", role="accessory")
    pt.no_conform = True
    return pt


def sculpted_urn_part(
    name: str,
    base_pt: Sequence[float],
    height: float,
    r_max: float,
    paint: Any,
    n_ring: int = 20,
) -> Part:
    """Turned copper water-urn / samovar / amphora mounted on dorsal pad."""
    bx, by, bz = float(base_pt[0]), float(base_pt[1]), float(base_pt[2])
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    prof = [
        (0.00, 0.04), (0.03, 0.58), (0.10, 0.48), (0.32, 0.96), (0.54, 1.00),
        (0.72, 0.62), (0.84, 0.46), (0.94, 0.66), (0.98, 0.52), (1.00, 0.04),
    ]
    Q = np.zeros((len(prof), n_ring, 3), dtype=np.float64)
    for i, (uf, rf) in enumerate(prof):
        rr = float(r_max) * rf
        zz = bz + float(height) * uf
        for j, an in enumerate(angs):
            Q[i, j] = (bx + math.cos(an) * rr, by + math.sin(an) * rr, zz)
    pt = Part(name, Q, True, ["body"] * len(prof), paint, rigid_joint="Spine2", role="accessory")
    pt.no_conform = True
    return pt


def fingerless_work_gloves(gid: str, cuff_p: Any, palm_p: Any) -> List[Part]:
    """Fingerless tactile climbing/rope gloves (`is_arm=True`, no `hide_parts`)."""
    from garments.types.limbs import sleeve
    parts: List[Part] = []
    for s in (L, R):
        parts.append(sleeve(f"{gid}_cuff_{s[0]}", s, cuff_p, f0=0.70, f1=0.98, ease=0.013, flare=0.004, rows=5, n=20))
        w_pt = J(s + "Hand")
        idx1, pnk1 = J(s + "HandIndex1"), J(s + "HandPinky1")
        knuckles = 0.25 * (idx1 + J(s + "HandMiddle1") + J(s + "HandRing1") + pnk1)
        d_hand = knuckles - w_pt
        u_ax = d_hand / max(float(np.linalg.norm(d_hand)), 1e-8)
        x_ax = (idx1 - pnk1) - u_ax * float(np.dot(idx1 - pnk1, u_ax))
        x_ax /= max(float(np.linalg.norm(x_ax)), 1e-8)
        y_ax = np.cross(u_ax, x_ax)
        y_ax /= max(float(np.linalg.norm(y_ax)), 1e-8)
        rows_arr = []
        for t in np.linspace(0.0, 0.90, 5):
            cc = w_pt + d_hand * t
            rx, ry = 0.041 + 0.006 * t, 0.022 * (1.0 - 0.10 * t)
            rows_arr.append([
                cc + x_ax * (math.cos(an) * rx) + y_ax * (math.sin(an) * ry)
                for an in np.linspace(0.0, 2.0 * math.pi, 20, endpoint=False)
            ])
        palm = Part(f"{gid}_palm_{s[0]}", np.array(rows_arr), True, ["helper-tights"] * 5, palm_p, rigid_joint=s + "Hand", role="cuff", side=s[0])
        palm.is_arm = True
        parts.append(palm)
    return parts


def brow_goggles_on_head(gid: str, strap_p: Any, rim_p: Any, lens_p: Any, f_h: float = 0.74) -> List[Part]:
    """Compact sculptural snow/soda/lamp goggles seated flush on headgear."""
    a, b, _, bk, left, _, _, _, _, x_eye = head_landmarks_exact()
    band_g = _brow_band(f"{gid}_gstrap", strap_p, f0=f_h - 0.032, f1=f_h + 0.032, ease=0.024)
    pts: List[Part] = [band_g]
    c = a + (b - a) * f_h
    for k, sx in enumerate((-1.0, 1.0)):
        tgt = c + left * (x_eye * sx) - bk * 0.115
        anch, _ = lib.anchor_on_part(band_g, tgt, sink=-0.004)
        d = -bk + left * (0.14 * sx)
        d /= max(float(np.linalg.norm(d)), 1e-8)
        pts.append(rosette(f"{gid}_grim_{k}", anch, d, left, 0.024, rim_p, n=14, thick=0.008, rigid_joint="Head"))
        pts.append(rosette(f"{gid}_glens_{k}", anch + d * 0.005, d, left, 0.017, lens_p, n=12, thick=0.005, rigid_joint="Head"))
    return pts


def build_caravan_coat_torso(
    gid: str,
    label: str,
    culture: str,
    coat_p: Any,
    slv_p: Any,
    collar_p: Any,
    belt_p: Any,
    sash_p: Optional[Any] = None,
    cross_sash_p: Optional[Any] = None,
    pauldron_p: Optional[Any] = None,
    medallion_p: Optional[Any] = None,
    pouch_p: Optional[Any] = None,
    z_hem: Optional[float] = None,
    flare: float = 0.11,
    slv_end: str = "wrist",
) -> Dict[str, Any]:
    """Layer-Audit-clean single-wall caravan coat/tunic with pre-expanded armscyes & proud overlays."""
    TOP, CHEST, WAIST, CROTCH, KNEE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE
    zb = float(z_hem) if z_hem is not None else (KNEE + 0.04)
    trunk = torso_tube(
        f"{gid}_coat", TOP - 0.008, zb, 0.020, coat_p,
        n=48, rows=20, hang_from=WAIST - 0.02, flare=flare,
        group_below=CROTCH + 0.02, hull_from=CHEST + 0.02,
    )
    slvs = lib.tapered_sleeves(gid, slv_p, end=slv_end, ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(trunk, slvs)

    yoke = lib.proud_collar_shawl(f"{gid}_yoke", 0.108, collar_p, [trunk], drop=0.088)
    col = stand_collar(f"{gid}_col", collar_p, high=0.024)
    col.P[..., 2] = np.minimum(col.P[..., 2], TOP - 0.010)
    hosts: List[Part] = [trunk, yoke]
    parts: List[Part] = [trunk, slvs, yoke, col]

    if pauldron_p is not None:
        p_l = pauldron(f"{gid}_pld_L", L, pauldron_p, reach=0.32, ease=0.024, flare_end=0.96)
        p_r = pauldron(f"{gid}_pld_R", R, pauldron_p, reach=0.32, ease=0.024, flare_end=0.96)
        parts.extend([p_l, p_r])

    if sash_p is not None:
        s1 = lib.proud_sash_baldric(f"{gid}_sash_a", sash_p, host_parts=hosts, width=0.056, high=math.pi * 0.45)
        parts.append(s1)
        hosts.append(s1)
    if cross_sash_p is not None:
        s2 = lib.proud_sash_baldric(f"{gid}_sash_b", cross_sash_p, host_parts=hosts, width=0.052, high=-math.pi * 0.45)
        parts.append(s2)
        hosts.append(s2)

    belt = lib.proud_waist_belt(f"{gid}_belt", WAIST - 0.032, WAIST + 0.024, belt_p, host_parts=hosts)
    parts.append(belt)

    if medallion_p is not None:
        anch, out_n = lib.anchor_on_part(hosts, chest_front(CHEST + 0.015, 0.032), sink=0.002)
        med = blob(f"{gid}_badge", anch, (0.052, 0.016, 0.052), medallion_p, n=14, rows=5, out=out_n, role="trinket")
        med.no_conform = True
        parts.append(med)

    if pouch_p is not None:
        for k_p, ang_p in enumerate((-0.72, 0.72)):
            tgt = np.array([math.sin(ang_p) * 0.16, -math.cos(ang_p) * 0.14, WAIST - 0.008])
            pa, pn = lib.anchor_on_part(belt, tgt, sink=-0.006)
            pch = blob(f"{gid}_pouch_{k_p}", pa, (0.064, 0.034, 0.072), pouch_p, n=12, rows=5, out=pn, role="accessory")
            pch.no_conform = True
            parts.append(pch)

    return compile_c2_piece(culture, gid, label, "torso", parts)


# ===========================================================================================================
# 2. ALL 12 `catch_twins_caravaneers` M/F 1K PBR TIERS (`ctc_{m,f}_*`)
# ===========================================================================================================

def build_catch_caravaneers_12_for_sex(s: str) -> List[Dict[str, Any]]:
    from garments.types.limbs import trousers
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    p_brz = P("c2_tin_bronze", 0.03, fabric="metal.bronze")
    p_gilt = P("c2_xan_gilt", 0.02, fabric="metal.gold")
    p_iron = P("c2_charcoal", 0.04, fabric="metal.iron")
    p_saddle = P("c2_oiled_saddle", 0.05, fabric="leather.polished")

    # 1. `two_horns_guide`
    p_th_coat = P("c2_basalt", 0.06, [
        B("bottom", 0.0, 0.095, "c2_two_horns", "c2_saffron", "c2_basalt", 0.08),
    ], panels=[PN(0.12, 0.88, "c2_two_horns", "c2_saffron", "c2_charcoal", 0.22)], fabric=WOOL)
    p_th_fur = P("c2_snowleopard", 0.08, [B("bottom", 0.0, 0.018, "solid", "c2_saffron")], fabric="fur.yak")
    p_th_sash = P("c2_madder", 0.05, [B("bottom", 0.0, 0.012, "solid", "c2_saffron")], fabric=WOOL)
    h1_bowl = _spherical_skull_bowl(f"ctc_{s}_twohorns_hood_b", p_th_coat, f_brow=0.63, ease=0.019)
    h1_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_twohorns_hood_n", h1_bowl, p_th_fur, drop=0.072, flare=0.026)
    h1_gog = brow_goggles_on_head(f"ctc_{s}_twohorns_hood", p_saddle, p_brz, P("c2_brucite_white", 0.02, fabric="glass.moonglass.leaded"), f_h=0.75)
    h1_horns = [
        lib.capped_tube(f"ctc_{s}_twohorns_ibex_{tg}", [
            a + (b - a) * 0.78 + left * (sx * 0.070) - bk * 0.010,
            a + (b - a) * 0.94 + left * (sx * 0.092) + bk * 0.020,
            a + (b - a) * 1.05 + left * (sx * 0.058) + bk * 0.058,
        ], 0.014, 0.004, p_brz, n=10, rigid_joint="Head")
        for sx, tg in ((-1.0, "R"), (1.0, "L"))
    ]
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_twohorns_hood", "Two Horns Pass-Master Ibex-Crested Snow-Goggle Hood", "head", [h1_bowl, h1_nape, h1_gog, h1_horns], covers_hair=True))
    t1 = build_caravan_coat_torso(f"ctc_{s}_twohorns_coat", "Two Horns Reversible Basalt-Saffron Pass-Master Coat", CULTURE_CAR, p_th_coat, p_th_coat, p_th_fur, p_saddle, sash_p=p_th_sash, pauldron_p=p_th_fur, medallion_p=p_brz, pouch_p=p_saddle)
    items.append(t1)
    g1 = compile_c2_piece(CULTURE_CAR, f"ctc_{s}_twohorns_mitts", "Two Horns Boiled-Felt Fingerless Climbing Mitts", "gloves", fingerless_work_gloves(f"ctc_{s}_twohorns_mitts", P("c2_basalt", 0.06, fabric="cloth.felt.boiled"), P("c2_smoke_buck", 0.05, fabric="leather.buckskin")))
    g1.pop("hide_parts", None)
    items.append(g1)
    tr1, bt1 = lib.tucked_trousers_and_boots(f"ctc_{s}_twohorns_breeches", f"ctc_{s}_twohorns_boots", P("c2_basalt", 0.05, fabric="cloth.quilted.diamond"), p_iron, P("c2_charcoal", 0.05, fabric="leather.cuir_bouilli"), paint_cuff=p_th_fur, boot_top=0.46)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_twohorns_breeches", "Two Horns Quilted Pass-Climbing Breeches", "legs", tr1, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_twohorns_boots", "Two Horns Cramponed Mountaineering Boots", "feet", bt1))
    pad1, oc1 = lib.dorsal_pack_pad(f"ctc_{s}_twohorns_pack", t1, p_saddle)
    cof1 = sculpted_coffer_part(f"ctc_{s}_twohorns_pack_c", oc1 + np.array([0.0, 0.042, 0.0]), 0.23, 0.27, 0.095, P("c2_yak_brown", 0.06, [B("top", 0.0, 0.025, "solid", "c2_tin_bronze")], fabric="leather.cuir_bouilli"))
    rope1 = horn(f"ctc_{s}_twohorns_rope", [oc1 + np.array([math.cos(an) * 0.082, 0.092, math.sin(an) * 0.088]) for an in np.linspace(0.0, 2.0 * math.pi, 15)], 0.015, 0.015, P("c2_alkali_oat", 0.08, fabric=COTTON), n=10, rows=15, rigid_joint="Spine2")
    rope1.no_conform = True
    piton1 = lib.capped_tube(f"ctc_{s}_twohorns_piton", [oc1 + np.array([-0.11, 0.055, -0.17]), oc1 + np.array([0.11, 0.055, 0.19])], 0.011, 0.005, p_iron, n=10, rigid_joint="Spine2")
    piton1.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_twohorns_pack", "Two Horns Sculpted Timber Frame, Lifeline & Guide's Needle", "back", [pad1, cof1, rope1, piton1]))

    # 2. `jabal_salt_syndic`
    p_sy_coat = P("c2_dragon_crimson", 0.04, [
        B("bottom", 0.0, 0.088, "c2_juss_hirz", "c2_juss_chalk", "c2_ebad_indigo", 0.07),
    ], panels=[PN(0.10, 0.90, "c2_juss_hirz", "c2_xan_gilt", "c2_dragon_crimson", 0.20)], fabric="cloth.bazin.damask")
    p_sy_ind = P("c2_ebad_indigo", 0.04, [B("bottom", 0.0, 0.032, "c2_dasri_abjad", "c2_xan_gilt", "c2_ebad_indigo", 0.05)], fabric="cloth.silk")
    h2_bowl = _spherical_skull_bowl(f"ctc_{s}_syndic_turban_b", p_sy_ind, f_brow=0.63, ease=0.020, bulge=0.012)
    h2_fold = _brow_band(f"ctc_{s}_syndic_turban_f", p_sy_coat, f0=0.62, f1=0.82, ease=0.025, flare=0.008)
    h2_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_syndic_turban_n", h2_bowl, P("c2_juss_chalk", 0.04, fabric=COTTON), drop=0.072, flare=0.024)
    h2_brooch = rosette(f"ctc_{s}_syndic_brooch", a + (b - a) * 0.74 - bk * 0.124, -bk, up, 0.022, p_gilt, n=12, thick=0.008, rigid_joint="Head")
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_syndic_turban", "Jabal Salt-Syndic Mashadda Turban & Ibex Brooch", "head", [h2_bowl, h2_fold, h2_nape, h2_brooch], covers_hair=True))
    t2 = build_caravan_coat_torso(f"ctc_{s}_syndic_coat", "Jabal Salt-Syndic Juss-Qamariya Bazin Coat", CULTURE_CAR, p_sy_coat, p_sy_coat, p_sy_ind, p_sy_ind, sash_p=p_gilt, medallion_p=P("c2_halite_pink", 0.02, fabric="glass.moonglass.leaded"), flare=0.14)
    items.append(t2)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_syndic_gloves", "Jabal Salt-Syndic Kidskin Tally-Gloves", "gloves", _sealed_gloves(f"ctc_{s}_syndic_gloves", p_sy_ind, P("c2_juss_chalk", 0.03, fabric="leather.polished"), finger_paint=p_gilt)))
    tr2, bt2 = lib.tucked_trousers_and_boots(f"ctc_{s}_syndic_trousers", f"ctc_{s}_syndic_boots", P("c2_juss_chalk", 0.04, [B("bottom", 0.0, 0.045, "c2_juss_hirz", "c2_ebad_indigo", "c2_juss_chalk", 0.04)], fabric=COTTON), p_saddle, p_sy_coat, paint_cuff=p_gilt, bag=0.018, boot_top=0.42)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_syndic_trousers", "Jabal Salt-Syndic Gathered Juss-Linen Sirwal", "legs", tr2, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_syndic_boots", "Jabal Salt-Syndic Crimson & Brass Tower-Boots", "feet", bt2))
    pad2, oc2 = lib.dorsal_pack_pad(f"ctc_{s}_syndic_strongbox", t2, p_saddle)
    cof2 = sculpted_coffer_part(f"ctc_{s}_syndic_strongbox_c", oc2 + np.array([0.0, 0.046, 0.0]), 0.24, 0.28, 0.10, P("c2_oiled_saddle", 0.04, [B("top", 0.0, 0.026, "solid", "c2_xan_gilt"), B("bottom", 0.0, 0.026, "solid", "c2_xan_gilt")], panels=[PN(0.15, 0.85, "c2_juss_hirz", "c2_juss_chalk", "c2_ebad_indigo", 0.16)], fabric="leather.polished"))
    scrl2 = lib.capped_tube(f"ctc_{s}_syndic_scroll", [oc2 + np.array([-0.12, 0.048, 0.165]), oc2 + np.array([0.12, 0.048, 0.165])], 0.025, 0.025, p_sy_ind, n=14, rigid_joint="Spine2")
    scrl2.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_syndic_strongbox", "Jabal Salt-Syndic Cedar & Brass Salt-Ledger Strongbox", "back", [pad2, cof2, scrl2]))

    # 3. `jabal_camel_drover`
    p_dr_coat = P("c2_alkali_oat", 0.07, [
        B("bottom", 0.0, 0.14, "c2_salt_frost", "c2_brucite_white", "c2_alkali_oat", 0.12),
    ], panels=[PN(0.0, 1.0, "c2_salt_frost", "c2_halite_pink", "c2_alkali_oat", 0.34)], fabric="cloth.oiled.alkali")
    p_dr_hide = P("c2_smoke_buck", 0.06, [B("bottom", 0.0, 0.022, "c2_sadu_band", "c2_dragon_crimson", "c2_juss_chalk", 0.05)], fabric="leather.buckskin")
    h3_bowl = _spherical_skull_bowl(f"ctc_{s}_drover_litham_b", p_dr_coat, f_brow=0.64, ease=0.019)
    h3_veil = _outside_in_litham_veil(f"ctc_{s}_drover_litham_v", P("c2_ebad_indigo", 0.05, fabric=COTTON))
    h3_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_drover_litham_n", h3_bowl, p_dr_coat, drop=0.070, flare=0.024)
    h3_gog = brow_goggles_on_head(f"ctc_{s}_drover_litham", p_dr_hide, P("c2_juss_chalk", 0.03, fabric="armor.lamellar.horn"), P("c2_goat_black", 0.03, fabric="leather.polished"), f_h=0.55)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_drover_litham", "Catch Karaburan Litham Veil & Horn-Slit Soda Goggles", "head", [h3_bowl, h3_veil, h3_nape, h3_gog], covers_hair=True, covers_face=True))
    t3 = build_caravan_coat_torso(f"ctc_{s}_drover_coat", "Catch Salt-Frosted Teamster Coat & Rawhide Halite Yoke", CULTURE_CAR, p_dr_coat, p_dr_coat, p_dr_hide, p_dr_hide, pauldron_p=p_dr_hide, pouch_p=p_dr_hide)
    items.append(t3)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_drover_gloves", "Catch Salted-Rawhide Halite Gauntlets", "gloves", _sealed_gloves(f"ctc_{s}_drover_gloves", p_dr_hide, p_dr_hide)))
    tr3, bt3 = lib.tucked_trousers_and_boots(f"ctc_{s}_drover_trousers", f"ctc_{s}_drover_boots", p_dr_coat, P("c2_brucite_white", 0.06, fabric="leather.buckskin"), p_dr_hide, paint_cuff=p_dr_coat, bag=0.018, boot_top=0.46)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_drover_trousers", "Catch Wide Alkali-Frosted Teamster Trousers", "legs", tr3, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_drover_boots", "Catch Alkali-Waxed Rawhide-Sole Boots", "feet", bt3))
    pad3, oc3 = lib.dorsal_pack_pad(f"ctc_{s}_drover_hod", t3, p_dr_hide)
    hod3 = sculpted_coffer_part(f"ctc_{s}_drover_hod_c", oc3 + np.array([0.0, 0.038, -0.02]), 0.24, 0.24, 0.082, P("c2_oryx_umber", 0.06, fabric="leather.cuir_bouilli"), arch_lid=0.004)
    p_hal = P("c2_halite_pink", 0.02, [B("top", 0.0, 0.025, "solid", "c2_brucite_white")], fabric="glass.moonglass.leaded")
    sl1 = sculpted_coffer_part(f"ctc_{s}_drover_slab_0", oc3 + np.array([-0.056, 0.068, 0.055]), 0.094, 0.21, 0.044, p_hal, arch_lid=0.008, n_ring=16)
    sl2 = sculpted_coffer_part(f"ctc_{s}_drover_slab_1", oc3 + np.array([0.056, 0.068, 0.055]), 0.094, 0.21, 0.044, p_hal, arch_lid=0.008, n_ring=16)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_drover_hod", "Catch Sculpted Timber Salt-Hod & Twin Solta Halite Slabs", "back", [pad3, hod3, sl1, sl2]))

    # 4. `iziz_tube_packmaster`
    p_pm_coat = P("c2_crimson", 0.04, [
        B("bottom", 0.0, 0.085, "c2_iziz_mosaic", "c2_xan_gilt", "c2_charcoal", 0.07),
    ], panels=[PN(0.08, 0.92, "c2_iziz_mosaic", "c2_xan_gilt", "c2_crimson", 0.22)], fabric=WOOL)
    h4_bowl = _spherical_skull_bowl(f"ctc_{s}_packmaster_hat_b", p_pm_coat, f_brow=0.62, ease=0.019)
    h4_brim = brim(f"ctc_{s}_packmaster_hat_br", 0.61, 0.086, P("c2_charcoal", 0.04, [B("bottom", 0.0, 0.016, "solid", "c2_xan_gilt")], fabric="leather.polished"), ease=0.021, rows=5, n=40, droop=0.012, lift=0.006)
    h4_brim.rigid_joint = "Head"
    h4_lamp = rosette(f"ctc_{s}_packmaster_lamp", a + (b - a) * 0.77 - bk * 0.125, -bk, left, 0.022, P("c2_yuni_yellow", 0.02, fabric="glass.moonglass.leaded"), n=12, thick=0.012, rigid_joint="Head")
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_packmaster_hat", "Izani Dark-Tube Skiadion Hat & Carbide Brow-Lamp", "head", [h4_bowl, h4_brim, h4_lamp], covers_hair=True))
    t4 = build_caravan_coat_torso(f"ctc_{s}_packmaster_coat", "Izani Getmastarz-Goldanda Lava-Tube Coat & Lavacicle Pauldrons", CULTURE_CAR, p_pm_coat, P("c2_charcoal", 0.04, fabric="leather.polished"), p_brz, p_saddle, sash_p=p_gilt, pauldron_p=p_brz, medallion_p=p_gilt, pouch_p=p_pm_coat)
    items.append(t4)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_packmaster_gauntlets", "Izani Brass-Knuckled Dark-Tube Gauntlets", "gloves", _sealed_gloves(f"ctc_{s}_packmaster_gauntlets", p_pm_coat, p_saddle, finger_paint=p_brz)))
    tr4, bt4 = lib.tucked_trousers_and_boots(f"ctc_{s}_packmaster_breeches", f"ctc_{s}_packmaster_boots", P("c2_charcoal", 0.05, fabric="cloth.quilted.diamond"), p_iron, p_saddle, paint_cuff=p_brz, boot_top=0.45)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_packmaster_breeches", "Izani Quilted Lava-Tube Breeches", "legs", tr4, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_packmaster_boots", "Izani Hobnailed Lava-Scree Boots", "feet", bt4))
    pad4, oc4 = lib.dorsal_pack_pad(f"ctc_{s}_packmaster_pannier", t4, p_saddle)
    pan4 = sculpted_coffer_part(f"ctc_{s}_packmaster_pannier_c", oc4 + np.array([0.0, 0.044, -0.02]), 0.24, 0.25, 0.096, P("c2_oiled_saddle", 0.04, panels=[PN(0.15, 0.85, "c2_iziz_mosaic", "c2_xan_gilt", "c2_crimson", 0.16)], fabric="leather.polished"))
    cage4 = lib.capped_tube(f"ctc_{s}_packmaster_lichen", [oc4 + np.array([0.0, 0.046, 0.125]), oc4 + np.array([0.0, 0.046, 0.225])], 0.040, 0.038, P("c2_yuni_yellow", 0.03, [B("top", 0.0, 0.018, "solid", "c2_tin_bronze"), B("bottom", 0.0, 0.018, "solid", "c2_tin_bronze")], fabric="metal.brass"), n=14, rigid_joint="Spine2")
    cage4.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_packmaster_pannier", "Izani Sculpted Lava-Tube Pannier & H2S Canary-Lichen Cage", "back", [pad4, pan4, cage4]))

    # 5. `catch_outrider`
    p_or_coat = P("c2_crimson", 0.04, [B("bottom", 0.0, 0.080, "solid", "c2_basalt")], fabric="cloth.quilted.diamond")
    p_or_anc = P("c2_ancient_white", 0.02, [B("bottom", 0.0, 0.016, "solid", "c2_xan_gilt")], fabric="metal.steel.brushed")
    h5_bowl = _spherical_skull_bowl(f"ctc_{s}_outrider_casque_b", p_iron, f_brow=0.64, ease=0.0185)
    h5_veil = _outside_in_litham_veil(f"ctc_{s}_outrider_casque_m", p_iron)
    h5_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_outrider_casque_n", h5_bowl, p_or_coat, drop=0.072, flare=0.024)
    h5_comb = crest(f"ctc_{s}_outrider_comb", 0.024, p_gilt, host_part=h5_bowl)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_outrider_casque", "Catch Outrider Fluted Casque & Shrapnel Mask", "head", [h5_bowl, h5_veil, h5_nape, h5_comb], covers_hair=True, covers_face=True))
    t5 = build_caravan_coat_torso(f"ctc_{s}_outrider_khatangu", "Catch Outrider Stalker-Carapace Khatangu & Petard Bandolier", CULTURE_CAR, p_or_coat, P("c2_basalt", 0.04, fabric="cloth.quilted.diamond"), p_or_anc, p_saddle, sash_p=p_saddle, pauldron_p=p_or_anc, medallion_p=p_or_anc, pouch_p=p_or_anc)
    items.append(t5)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_outrider_gauntlets", "Catch Outrider Splinted Carapace Gauntlets", "gloves", _sealed_gloves(f"ctc_{s}_outrider_gauntlets", p_or_anc, P("c2_basalt", 0.04, fabric="leather.polished"), finger_paint=p_or_anc)))
    tr5, bt5 = lib.tucked_trousers_and_boots(f"ctc_{s}_outrider_breeches", f"ctc_{s}_outrider_boots", P("c2_basalt", 0.04, [B("bottom", 0.0, 0.035, "solid", "c2_crimson")], fabric="cloth.quilted.diamond"), p_iron, P("c2_basalt", 0.03, fabric="leather.polished"), paint_cuff=p_gilt, boot_top=0.48)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_outrider_breeches", "Catch Outrider Armored Riding Breeches", "legs", tr5, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_outrider_boots", "Catch Outrider High Stirrup Boots", "feet", bt5))
    pad5, oc5 = lib.dorsal_pack_pad(f"ctc_{s}_outrider_arsenal", t5, p_saddle)
    rack5 = sculpted_coffer_part(f"ctc_{s}_outrider_arsenal_c", oc5 + np.array([0.0, 0.040, 0.0]), 0.22, 0.26, 0.084, P("c2_basalt", 0.04, [B("top", 0.0, 0.024, "solid", "c2_xan_gilt")], fabric="leather.polished"))
    scab5 = lib.capped_tube(f"ctc_{s}_outrider_scab", [oc5 + np.array([-0.10, 0.062, -0.20]), oc5 + np.array([0.11, 0.062, 0.21])], 0.022, 0.034, p_saddle, n=12, rigid_joint="Spine2")
    scab5.no_conform = True
    pet5 = [lib.capped_tube(f"ctc_{s}_outrider_pet_{kp}", [oc5 + np.array([xp, 0.088, -0.07]), oc5 + np.array([xp, 0.088, 0.06])], 0.020, 0.020, P("c2_crimson", 0.03, [B("top", 0.0, 0.02, "solid", "c2_xan_gilt")], fabric="metal.bronze"), n=12, rigid_joint="Spine2") for kp, xp in enumerate((-0.062, 0.0, 0.062))]
    for pt_k in pet5:
        pt_k.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_outrider_arsenal", "Catch Outrider Sculpted Arsenal Rack & Anti-Stalker Petards", "back", [pad5, rack5, scab5, pet5]))

    # 6. `yuni_wagon_factor`
    p_yw_coat = P("c2_oiled_saddle", 0.04, [
        B("bottom", 0.0, 0.065, "c2_yuni_trenc", "c2_yuni_yellow", "c2_yuni_teal", 0.06),
    ], fabric="cloth.oiled.alkali")
    p_yw_teal = P("c2_yuni_teal", 0.04, [B("bottom", 0.0, 0.016, "solid", "c2_yuni_yellow")], fabric=WOOL)
    h6_bowl = _spherical_skull_bowl(f"ctc_{s}_wagon_hat_b", p_yw_coat, f_brow=0.61, ease=0.0185)
    h6_brim = brim(f"ctc_{s}_wagon_hat_br", 0.59, 0.098, p_yw_coat, ease=0.020, rows=5, n=40, droop=0.008, lift=0.010)
    h6_brim.rigid_joint = "Head"
    h6_gog = brow_goggles_on_head(f"ctc_{s}_wagon_hat", p_saddle, p_brz, P("c2_yuni_yellow", 0.02, fabric="beads.glass"), f_h=0.75)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_wagon_hat", "Yuni Wagon-Factor Oilskin Slouch Hat & Brow-Goggles", "head", [h6_bowl, h6_brim, h6_gog], covers_hair=True))
    t6 = build_caravan_coat_torso(f"ctc_{s}_wagon_duster", "Yuni Guild Oilskin Wagon-Duster & Waywiser Dial", CULTURE_CAR, p_yw_coat, p_yw_coat, P("c2_smoke_buck", 0.04, fabric="cloth.oiled.alkali"), p_yw_teal, sash_p=p_yw_teal, medallion_p=p_brz, flare=0.15)
    items.append(t6)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_wagon_gauntlets", "Yuni Oiled Six-Rein Driving Gauntlets", "gloves", _sealed_gloves(f"ctc_{s}_wagon_gauntlets", p_yw_coat, p_saddle)))
    tr6, bt6 = lib.tucked_trousers_and_boots(f"ctc_{s}_wagon_trousers", f"ctc_{s}_wagon_boots", P("c2_slate", 0.05, fabric=WOOL), P("c2_goat_black", 0.06, fabric="rubber.tyre"), p_yw_coat, paint_cuff=p_yw_teal, boot_top=0.44)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_wagon_trousers", "Yuni Over-Boot Wool Wagon Trousers", "legs", tr6, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_wagon_boots", "Yuni Waxed Geothermal Mud-Boots", "feet", bt6))
    pad6, oc6 = lib.dorsal_pack_pad(f"ctc_{s}_wagon_trunk", t6, p_saddle)
    trk6 = sculpted_coffer_part(f"ctc_{s}_wagon_trunk_c", oc6 + np.array([0.0, 0.045, 0.0]), 0.25, 0.27, 0.102, P("c2_yuni_teal", 0.04, [B("top", 0.0, 0.025, "solid", "c2_tin_bronze")], panels=[PN(0.14, 0.86, "c2_yuni_trenc", "c2_yuni_yellow", "c2_yuni_teal", 0.18)], fabric="cloth.quilted.diamond"))
    qib6 = lib.capped_tube(f"ctc_{s}_wagon_qibtube", [oc6 + np.array([-0.13, 0.048, 0.160]), oc6 + np.array([0.13, 0.048, 0.160])], 0.026, 0.026, P("c2_xan_lacquer", 0.03, [B("top", 0.0, 0.025, "solid", "c2_xan_gilt")], fabric="leather.polished"), n=14, rigid_joint="Spine2")
    qib6.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_wagon_trunk", "Yuni Sculpted Porcelain Sample Coffer & Qiblai Customs Tube", "back", [pad6, trk6, qib6]))

    # 7. `geo_convoy_blaster`
    p_gb_coat = P("c2_geo_deepgreen", 0.04, [
        B("bottom", 0.0, 0.065, "c2_geo_circuit", "c2_tin_bronze", "c2_geo_deepgreen", 0.06),
    ], panels=[PN(0.08, 0.92, "c2_geo_circuit", "c2_geo_teal", "c2_geo_deepgreen", 0.22)], fabric="cloth.lead.oiled")
    p_gb_cop = P("c2_nahhas_copper", 0.03, fabric="metal.bronze")
    h7_bowl = _spherical_skull_bowl(f"ctc_{s}_blaster_hood_b", p_gb_coat, f_brow=0.64, ease=0.019)
    h7_resp = _outside_in_litham_veil(f"ctc_{s}_blaster_hood_r", P("c2_slate", 0.04, fabric="rubber.tyre"))
    h7_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_blaster_hood_n", h7_bowl, p_gb_coat, drop=0.070, flare=0.024)
    h7_muffs = [rosette(f"ctc_{s}_blaster_muff_{tg}", a + (b - a) * 0.50 + left * (sx * 0.108), left * sx, up, 0.032, p_gb_cop, n=12, thick=0.016, rigid_joint="Head") for sx, tg in ((-1.0, "R"), (1.0, "L"))]
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_blaster_hood", "Geomancer Sapper Hood, Respirator & Acoustic Blast-Muffs", "head", [h7_bowl, h7_resp, h7_nape, h7_muffs], covers_hair=True, covers_face=True))
    t7 = build_caravan_coat_torso(f"ctc_{s}_blaster_coat", "Geomancer Sapper Topographic Blast-Coat & Twin Harnesses", CULTURE_CAR, p_gb_coat, p_gb_coat, P("c2_slate", 0.04, fabric="cloth.lead.oiled"), p_saddle, sash_p=p_saddle, cross_sash_p=p_saddle, pouch_p=p_gb_cop)
    items.append(t7)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_blaster_gloves", "Geomancer Non-Sparking Copper & Rubber Gauntlets", "gloves", _sealed_gloves(f"ctc_{s}_blaster_gloves", P("c2_slate", 0.04, fabric="rubber.tyre"), P("c2_charcoal", 0.04, fabric="rubber.tyre"), finger_paint=p_gb_cop)))
    tr7, bt7 = lib.tucked_trousers_and_boots(f"ctc_{s}_blaster_breeches", f"ctc_{s}_blaster_boots", P("c2_slate", 0.05, fabric="cloth.quilted.diamond"), P("c2_goat_black", 0.06, fabric="rubber.tyre"), P("c2_slate", 0.04, fabric="cloth.lead.oiled"), paint_cuff=p_gb_cop, boot_top=0.45)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_blaster_breeches", "Geomancer Sapper Lizard-Riding Padded Breeches", "legs", tr7, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_blaster_boots", "Geomancer Sapper Blast-Insulated Boots", "feet", bt7))
    pad7, oc7 = lib.dorsal_pack_pad(f"ctc_{s}_blaster_rack", t7, p_saddle)
    det7 = sculpted_coffer_part(f"ctc_{s}_blaster_rack_c", oc7 + np.array([0.0, 0.042, -0.02]), 0.22, 0.24, 0.088, p_saddle)
    pl_rod = lib.capped_tube(f"ctc_{s}_blaster_rod", [oc7 + np.array([0.0, 0.042, 0.10]), oc7 + np.array([0.0, 0.042, 0.195])], 0.010, 0.010, p_brz, n=10, rigid_joint="Spine2")
    pl_bar = lib.capped_tube(f"ctc_{s}_blaster_bar", [oc7 + np.array([-0.055, 0.042, 0.195]), oc7 + np.array([0.055, 0.042, 0.195])], 0.013, 0.013, p_gb_cop, n=10, rigid_joint="Spine2")
    pl_rod.no_conform = pl_bar.no_conform = True
    gels7 = [lib.capped_tube(f"ctc_{s}_blaster_gel_{kg}", [oc7 + np.array([xg, 0.090, -0.08]), oc7 + np.array([xg, 0.090, 0.06])], 0.016, 0.016, P("c2_madder", 0.03, [B("top", 0.0, 0.018, "solid", "c2_nahhas_copper")], fabric="cloth.oiled.alkali"), n=10, rigid_joint="Spine2") for kg, xg in enumerate((-0.068, -0.022, 0.022, 0.068))]
    for gl_k in gels7:
        gl_k.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_blaster_rack", "Geomancer Sapper Sculpted Detonator-Plunger & Gelatin Rack", "back", [pad7, det7, pl_rod, pl_bar, gels7]))

    # 8. `stair_oasis_bailiff`
    p_ba_vest = P("c2_juss_chalk", 0.04, [
        B("bottom", 0.0, 0.055, "c2_kilim_four_tongue", "c2_saffron", "c2_oasis_turq", 0.07),
    ], panels=[PN(0.08, 0.92, "c2_kilim_four_tongue", "c2_saffron", "c2_dragon_crimson", 0.24)], fabric=COTTON)
    p_ba_turq = P("c2_oasis_turq", 0.04, [B("bottom", 0.0, 0.018, "solid", "c2_saffron")], fabric=COTTON)
    h8_bowl = _spherical_skull_bowl(f"ctc_{s}_bailiff_hat_b", p_ba_turq, f_brow=0.62, ease=0.019, bulge=0.012)
    h8_brim = brim(f"ctc_{s}_bailiff_hat_br", 0.62, 0.105, P("c2_totora_reed", 0.06, [B("bottom", 0.0, 0.016, "solid", "c2_oasis_turq")], fabric="straw.reed.plaited"), ease=0.022, rows=5, n=40, droop=0.004, lift=0.014)
    h8_brim.rigid_joint = "Head"
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_bailiff_hat", "Stair Well-Bailiff Sun-Turban & Woven Tamarisk Shade-Brim", "head", [h8_bowl, h8_brim], covers_hair=True))
    t8 = build_caravan_coat_torso(f"ctc_{s}_bailiff_vest", "Stair Well-Bailiff Four-Tongue Kilim Waistcoat & Well Keys", CULTURE_CAR, p_ba_vest, P("c2_juss_chalk", 0.04, fabric=COTTON), p_ba_turq, p_saddle, pouch_p=p_saddle, z_hem=core.CROTCH - 0.06, flare=0.09, slv_end="elbow")
    items.append(t8)
    g8 = compile_c2_piece(CULTURE_CAR, f"ctc_{s}_bailiff_gloves", "Stair Well-Bailiff Fingerless Rope-Hauling Gloves", "gloves", fingerless_work_gloves(f"ctc_{s}_bailiff_gloves", p_ba_turq, P("c2_smoke_buck", 0.05, fabric="leather.buckskin")))
    g8.pop("hide_parts", None)
    items.append(g8)
    tr8 = list(trousers(f"ctc_{s}_bailiff_trousers", P("c2_juss_chalk", 0.04, [B("bottom", 0.0, 0.042, "c2_sadu_green", "c2_oasis_turq", "c2_totora_reed", 0.04)], fabric=COTTON), ease=0.016, ease_end=0.012, bag=0.016))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_bailiff_trousers", "Stair Oasis Drawstring Linen Trousers", "legs", tr8, legged=True))
    sd8 = sandal(f"ctc_{s}_bailiff_sandals", p_saddle, p_ba_turq, guard=True, laces=2)
    for pt_s in sd8:
        pt_s.role = "band"
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_bailiff_sandals", "Stair Oasis Closed-Heel Guard Sandals", "feet", sd8))
    pad8, oc8 = lib.dorsal_pack_pad(f"ctc_{s}_bailiff_urn", t8, p_saddle)
    urn8 = sculpted_urn_part(f"ctc_{s}_bailiff_urn_u", oc8 + np.array([0.0, 0.056, -0.14]), 0.29, 0.072, P("c2_nahhas_copper", 0.03, [B("top", 0.0, 0.025, "solid", "c2_tin_bronze")], fabric="metal.bronze"))
    beam8 = lib.capped_tube(f"ctc_{s}_bailiff_beam", [oc8 + np.array([-0.14, 0.048, 0.16]), oc8 + np.array([0.14, 0.048, 0.16])], 0.009, 0.009, p_brz, n=10, rigid_joint="Spine2")
    beam8.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_bailiff_urn", "Stair Well-Bailiff Hammered Copper Water-Urn & Steelyard", "back", [pad8, urn8, beam8]))

    # 9. `stair_bore_diver`
    p_bd_coat = P("c2_alkali_oat", 0.06, [B("bottom", 0.0, 0.032, "solid", "c2_charcoal")], fabric="cloth.weave.twill")
    p_bd_web = P("c2_steward_orange", 0.05, [B("bottom", 0.0, 0.010, "solid", "c2_charcoal")], fabric="cloth.weave.burlap")
    p_bd_cyan = P("c2_cyber_cyan", 0.01, fabric="glass.moonglass.leaded")
    h9_bowl = _spherical_skull_bowl(f"ctc_{s}_diver_casque_b", P("c2_charcoal", 0.04, fabric="rubber.tyre"), f_brow=0.64, ease=0.019)
    h9_mask = _outside_in_litham_veil(f"ctc_{s}_diver_casque_m", P("c2_slate", 0.04, fabric="rubber.tyre"))
    h9_gog = brow_goggles_on_head(f"ctc_{s}_diver_casque", p_bd_web, p_brz, p_bd_cyan, f_h=0.55)
    h9_lamp = rosette(f"ctc_{s}_diver_lamp", a + (b - a) * 0.78 - bk * 0.122, -bk, left, 0.020, p_bd_cyan, n=12, thick=0.012, rigid_joint="Head")
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_diver_casque", "Stair Dead-Bore Polymer Casque, Cell-Lamp & Spore Mask", "head", [h9_bowl, h9_mask, h9_gog, h9_lamp], covers_hair=True, covers_face=True))
    t9 = build_caravan_coat_torso(f"ctc_{s}_diver_coat", "Stair Bore-Diver Rappelling Coat, Alloy Pauldron & Deviser Disc", CULTURE_CAR, p_bd_coat, p_bd_coat, P("c2_charcoal", 0.04, fabric="rubber.tyre"), p_bd_web, sash_p=p_bd_web, cross_sash_p=p_bd_web, pauldron_p=p_or_anc, medallion_p=p_brz, z_hem=core.CROTCH - 0.06, flare=0.08)
    items.append(t9)
    g9 = compile_c2_piece(CULTURE_CAR, f"ctc_{s}_diver_gloves", "Stair Bore-Diver Tactile Salvage Gloves", "gloves", fingerless_work_gloves(f"ctc_{s}_diver_gloves", P("c2_charcoal", 0.04, fabric="rubber.tyre"), P("c2_ancient_white", 0.03, fabric="leather.buckskin")))
    g9.pop("hide_parts", None)
    items.append(g9)
    tr9, bt9 = lib.tucked_trousers_and_boots(f"ctc_{s}_diver_trousers", f"ctc_{s}_diver_boots", p_bd_coat, P("c2_goat_black", 0.06, fabric="rubber.tyre"), P("c2_charcoal", 0.04, fabric="rubber.tyre"), paint_cuff=p_bd_web, boot_top=0.45)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_diver_trousers", "Stair Bore-Diver Alloy-Knee Salvage Trousers", "legs", tr9, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_diver_boots", "Stair Bore-Diver Ancient Tyre-Sole Climbing Boots", "feet", bt9))
    pad9, oc9 = lib.dorsal_pack_pad(f"ctc_{s}_diver_frame", t9, p_bd_web)
    frm9 = sculpted_coffer_part(f"ctc_{s}_diver_frame_c", oc9 + np.array([0.0, 0.040, 0.0]), 0.23, 0.27, 0.082, p_iron, arch_lid=0.006)
    cells9 = [lib.capped_tube(f"ctc_{s}_diver_cell_{kc}", [oc9 + np.array([xc, 0.088, -0.08]), oc9 + np.array([xc, 0.088, 0.09])], 0.021, 0.021, p_bd_cyan, n=12, rigid_joint="Spine2") for kc, xc in enumerate((-0.066, 0.0, 0.066))]
    for c_k in cells9:
        c_k.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_diver_frame", "Stair Bore-Diver Sculpted 3-Cell Cyan Salvage Frame", "back", [pad9, frm9, cells9]))

    # 10. `gills_salt_peddler`
    p_gp_coat = P("c2_basalt", 0.06, [B("bottom", 0.0, 0.040, "c2_salt_frost", "c2_brucite_white", "c2_totora_green", 0.05)], fabric="cloth.felt.boiled")
    p_gp_moss = P("c2_totora_green", 0.06, [B("bottom", 0.0, 0.020, "solid", "c2_brucite_white")], fabric="cloth.felt.boiled")
    p_bruc = P("c2_brucite_white", 0.02, fabric="glass.moonglass.leaded")
    h10_bowl = _spherical_skull_bowl(f"ctc_{s}_peddler_cap_b", P("c2_yak_brown", 0.08, fabric="fur.yak"), f_brow=0.62, ease=0.019)
    h10_band = _brow_band(f"ctc_{s}_peddler_cap_r", P("c2_yak_dark", 0.08, fabric="fur.yak"), f0=0.60, f1=0.78, ease=0.023, flare=0.008)
    h10_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_peddler_cap_n", h10_bowl, p_gp_moss, drop=0.068, flare=0.022)
    h10_rings = [rosette(f"ctc_{s}_peddler_ring_{tg}", a + (b - a) * 0.66 + left * (sx * 0.098) - bk * 0.04, left * sx, up, 0.018, p_bruc, n=12, thick=0.006, rigid_joint="Head") for sx, tg in ((-1.0, "R"), (1.0, "L"))]
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_peddler_cap", "White Gills Four-Ear Yak-Fleece Cap & Brucite Rings", "head", [h10_bowl, h10_band, h10_nape, h10_rings], covers_hair=True))
    t10 = build_caravan_coat_torso(f"ctc_{s}_peddler_coat", "White Gills Reversible Felt Smuggler Coat & Lung-Salt Bandolier", CULTURE_CAR, p_gp_coat, p_gp_coat, p_gp_moss, P("c2_yak_brown", 0.06, fabric="leather.buckskin"), sash_p=P("c2_yak_brown", 0.06, fabric="leather.buckskin"), medallion_p=p_bruc, pouch_p=p_gp_moss)
    items.append(t10)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_peddler_mitts", "White Gills Patchwork Fleece Smuggler Mitts", "gloves", _sealed_gloves(f"ctc_{s}_peddler_mitts", p_gp_moss, P("c2_yak_brown", 0.07, fabric="cloth.felt.boiled"))))
    tr10, bt10 = lib.tucked_trousers_and_boots(f"ctc_{s}_peddler_trousers", f"ctc_{s}_peddler_boots", p_gp_coat, p_bruc, p_gp_coat, paint_cuff=p_gp_moss, boot_top=0.45)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_peddler_trousers", "White Gills Felted Scree Trousers", "legs", tr10, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_peddler_boots", "White Gills Muffled Felt-Soled Tollhouse-Smuggler Boots", "feet", bt10))
    pad10, oc10 = lib.dorsal_pack_pad(f"ctc_{s}_peddler_creel", t10, p_gp_moss)
    crl10 = sculpted_coffer_part(f"ctc_{s}_peddler_creel_c", oc10 + np.array([0.0, 0.044, -0.01]), 0.23, 0.26, 0.095, P("c2_totora_reed", 0.06, panels=[PN(0.0, 1.0, "c2_reed_lattice", "c2_yak_brown", "c2_totora_reed", 0.22)], fabric="straw.reed.plaited"))
    crystals10 = [blob(f"ctc_{s}_peddler_bruc_{kb}", oc10 + np.array([xb, 0.046, 0.145]), (0.078, 0.072, 0.068), p_bruc, n=10, rows=5, out=np.array([0.0, 0.0, 1.0]), rigid_joint="Spine2") for kb, xb in enumerate((-0.055, 0.0, 0.055))]
    for cr_k in crystals10:
        cr_k.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_peddler_creel", "White Gills Sculpted Wicker & Brucite Lung-Salt Creel", "back", [pad10, crl10, crystals10]))

    # 11. NEW `xan_silk_karavan_bashi`
    p_kb_chuba = P("c2_xan_lacquer", 0.04, [
        B("bottom", 0.0, 0.092, "c2_cholet", "c2_saffron", "c2_xan_turquoise", 0.08),
    ], panels=[PN(0.08, 0.92, "c2_khalat_wheel", "c2_xan_gilt", "c2_xan_lacquer", 0.24)], fabric="cloth.canvas.oiled")
    p_kb_fur = P("c2_yak_dark", 0.08, [B("bottom", 0.0, 0.018, "solid", "c2_xan_gilt")], fabric="fur.yak")
    p_kb_mirror = P("c2_xan_gilt", 0.02, panels=[PN(0.0, 1.0, "c2_char_aina", "c2_xan_gilt", "c2_charcoal", 0.20)], fabric="metal.gold")
    p_kb_cholet = P("c2_saffron", 0.04, [B("bottom", 0.0, 0.04, "c2_cholet", "c2_xan_turquoise", "c2_xan_lacquer", 0.05)], fabric="cloth.silk")
    h11_bowl = _spherical_skull_bowl(f"ctc_{s}_karavan_kalpak_b", p_kb_chuba, f_brow=0.63, ease=0.019, bulge=0.010)
    h11_cuff = _brow_band(f"ctc_{s}_karavan_kalpak_c", p_kb_fur, f0=0.61, f1=0.81, ease=0.024, flare=0.010)
    h11_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_karavan_kalpak_n", h11_bowl, p_kb_fur, drop=0.070, flare=0.024)
    h11_wheel = rosette(f"ctc_{s}_karavan_wheel", a + (b - a) * 0.75 - bk * 0.125, -bk, up, 0.025, p_kb_mirror, n=14, thick=0.008, rigid_joint="Head")
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_karavan_kalpak", "Qiblai Karavan-Bashi Yak-Fur Kalpak & Eight-Spoke Badge", "head", [h11_bowl, h11_cuff, h11_nape, h11_wheel], covers_hair=True))
    t11 = build_caravan_coat_torso(f"ctc_{s}_karavan_chuba", "Qiblai & Longsong Oiled Khalat-Brocade Caravan-Master Chuba", CULTURE_CAR, p_kb_chuba, p_kb_chuba, p_kb_fur, p_kb_cholet, sash_p=p_kb_cholet, pauldron_p=p_kb_mirror, medallion_p=p_kb_mirror, pouch_p=p_saddle, flare=0.14)
    items.append(t11)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_karavan_gauntlets", "Xanadu Silk-Lined Chahar-Aina Caravan Gauntlets", "gloves", _sealed_gloves(f"ctc_{s}_karavan_gauntlets", p_kb_mirror, p_saddle, finger_paint=p_gilt)))
    tr11, bt11 = lib.tucked_trousers_and_boots(f"ctc_{s}_karavan_breeches", f"ctc_{s}_karavan_lham", P("c2_xan_plum", 0.05, fabric="cloth.quilted.diamond"), p_kb_chuba, P("c2_xan_lacquer", 0.04, fabric="leather.polished"), paint_cuff=p_kb_cholet, boot_top=0.46)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_karavan_breeches", "Xanadu Quilted Silk-Train Riding Breeches", "legs", tr11, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_karavan_lham", "Xanadu Upturned Cholet-Trimmed Pass Lham Boots", "feet", bt11))
    pad11, oc11 = lib.dorsal_pack_pad(f"ctc_{s}_karavan_chest", t11, p_saddle)
    tea_ch11 = sculpted_coffer_part(f"ctc_{s}_karavan_tea_c", oc11 + np.array([0.0, 0.045, -0.02]), 0.25, 0.25, 0.102, P("c2_tea_brick", 0.05, [B("top", 0.0, 0.025, "solid", "c2_niello_silver"), B("bottom", 0.0, 0.025, "solid", "c2_niello_silver")], panels=[PN(0.12, 0.88, "c2_reed_lattice", "c2_totora_reed", "c2_tea_brick", 0.24)], fabric="straw.reed.plaited"))
    silk_r1 = lib.capped_tube(f"ctc_{s}_karavan_silk_0", [oc11 + np.array([-0.135, 0.045, 0.135]), oc11 + np.array([0.135, 0.045, 0.135])], 0.028, 0.028, p_kb_cholet, n=14, rigid_joint="Spine2")
    silk_r2 = lib.capped_tube(f"ctc_{s}_karavan_silk_1", [oc11 + np.array([-0.125, 0.082, 0.165]), oc11 + np.array([0.125, 0.082, 0.165])], 0.025, 0.025, P("c2_xan_turquoise", 0.03, [B("top", 0.0, 0.025, "solid", "c2_xan_gilt")], fabric="cloth.silk"), n=14, rigid_joint="Spine2")
    silk_r1.no_conform = silk_r2.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_karavan_chest", "Longsong Pewter-Seamed Brick-Tea Chest & Oiled Silk-Bolt Rolls", "back", [pad11, tea_ch11, silk_r1, silk_r2]))

    # 12. NEW `xan_oasis_serai_factor`
    p_sf_robe = P("c2_xan_plum", 0.03, [
        B("bottom", 0.0, 0.095, "c2_haft_rangi", "c2_xan_turquoise", "c2_xan_gilt", 0.08),
    ], panels=[PN(0.08, 0.92, "c2_xan_mosaic", "c2_xan_gilt", "c2_xan_plum", 0.24)], fabric="cloth.silk.shot")
    p_sf_turq = P("c2_xan_turquoise", 0.03, [B("bottom", 0.0, 0.036, "c2_xan_soundgrid", "c2_xan_gilt", "c2_xan_turquoise", 0.05)], fabric="cloth.silk")
    h12_bowl = _spherical_skull_bowl(f"ctc_{s}_serai_futou_b", p_sf_robe, f_brow=0.62, ease=0.019, bulge=0.014)
    h12_band = _brow_band(f"ctc_{s}_serai_futou_r", p_sf_turq, f0=0.61, f1=0.79, ease=0.023, flare=0.006)
    h12_nape = _extrude_nape_guard_from_bowl(f"ctc_{s}_serai_futou_n", h12_bowl, P("c2_juss_chalk", 0.04, fabric="cloth.cotton.muslin"), drop=0.072, flare=0.024)
    h12_pin = rosette(f"ctc_{s}_serai_opal_pin", a + (b - a) * 0.74 - bk * 0.124, -bk, up, 0.022, P("c2_brucite_white", 0.02, panels=[PN(0.0, 1.0, "c2_moonglass", "c2_xan_turquoise", "c2_brucite_white", 0.35)], fabric="stone.ammolite.opalshell"), n=14, thick=0.008, rigid_joint="Head")
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_serai_futou", "Xanadu Oasis Serai-Factor Silk Futou & Moonglass Brooch", "head", [h12_bowl, h12_band, h12_nape, h12_pin], covers_hair=True))
    t12 = build_caravan_coat_torso(f"ctc_{s}_serai_khalat", "Xanadu Oasis Serai-Factor Haft-Rangi Silk Samsarah Khalat", CULTURE_CAR, p_sf_robe, p_sf_turq, p_sf_turq, p_gilt, sash_p=p_sf_turq, medallion_p=p_gilt, pouch_p=p_sf_robe, flare=0.15)
    items.append(t12)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_serai_cuffs", "Xanadu Serai-Factor Embroidered Silk Cuffs & Signet Gloves", "gloves", _sealed_gloves(f"ctc_{s}_serai_cuffs", p_sf_turq, P("c2_juss_chalk", 0.03, fabric="leather.polished"), finger_paint=p_gilt)))
    tr12, bt12 = lib.tucked_trousers_and_boots(f"ctc_{s}_serai_shalwar", f"ctc_{s}_serai_boots", P("c2_juss_chalk", 0.04, [B("bottom", 0.0, 0.045, "c2_haft_rangi", "c2_xan_turquoise", "c2_xan_plum", 0.04)], fabric="cloth.cotton.muslin"), p_gilt, p_sf_robe, paint_cuff=p_sf_turq, bag=0.020, boot_top=0.40)
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_serai_shalwar", "Xanadu Serai-Factor Oasis Muslin & Haft-Rangi Shalwar", "legs", tr12, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_serai_boots", "Xanadu Serai-Factor Gilt-Embroidered Oasis Court Boots", "feet", bt12))
    pad12, oc12 = lib.dorsal_pack_pad(f"ctc_{s}_serai_coffer", t12, p_sf_robe)
    cof12 = sculpted_coffer_part(f"ctc_{s}_serai_coffer_c", oc12 + np.array([0.0, 0.045, 0.0]), 0.24, 0.27, 0.098, P("c2_xan_lacquer", 0.03, [B("top", 0.0, 0.026, "solid", "c2_xan_gilt"), B("bottom", 0.0, 0.026, "solid", "c2_xan_gilt")], panels=[PN(0.14, 0.86, "c2_haft_rangi", "c2_xan_turquoise", "c2_xan_plum", 0.22)], fabric="armor.lamellar.urushi"))
    seal12 = rosette(f"ctc_{s}_serai_lock", oc12 + np.array([0.0, 0.098, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.034, p_gilt, n=14, thick=0.010, rigid_joint="Spine2")
    seal12.no_conform = True
    items.append(compile_c2_piece(CULTURE_CAR, f"ctc_{s}_serai_coffer", "Xanadu Serai-Factor Urushi Treaty-Strongbox & Sample Coffer", "back", [pad12, cof12, seal12]))

    return items


# ===========================================================================================================
# 3. HERO #4: `catch_twins_caravaneers.hero_dalil_two_horns` — Grand Pass-Master of the Two Horns
# ===========================================================================================================

def build_dalil_hero_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a, b, _, bk, left = head_frame()
    p_broc = P("c2_basalt", 0.05, [
        B("bottom", 0.0, 0.11, "c2_two_horns", "c2_xan_gilt", "c2_madder", 0.08),
    ], panels=[PN(0.06, 0.94, "c2_two_horns", "c2_xan_gilt", "c2_basalt", 0.24)], fabric="cloth.brocade.damask")
    p_leop = P("c2_snowleopard", 0.08, [B("bottom", 0.0, 0.020, "solid", "c2_xan_gilt")], fabric="fur.yak")
    p_gilt = P("c2_xan_gilt", 0.02, panels=[PN(0.0, 1.0, "c2_char_aina", "c2_xan_gilt", "c2_basalt", 0.20)], fabric="metal.gold")
    p_kilim = P("c2_madder", 0.04, [B("bottom", 0.0, 0.045, "c2_kilim_four_tongue", "c2_saffron", "c2_oasis_turq", 0.06)], fabric="cloth.silk")

    hb = _spherical_skull_bowl(f"c2h_{s}_dalil_crown_b", p_broc, f_brow=0.63, ease=0.0195)
    hd = _brow_band(f"c2h_{s}_dalil_crown_d", p_gilt, f0=0.62, f1=0.78, ease=0.024, flare=0.008)
    hn = _extrude_nape_guard_from_bowl(f"c2h_{s}_dalil_crown_n", hb, p_leop, drop=0.078, flare=0.028)
    horns_d = [
        horn(f"c2h_{s}_dalil_horn_{tg}", [
            a + (b - a) * 0.76 + left * (sx * 0.072) - bk * 0.015,
            a + (b - a) * 0.94 + left * (sx * 0.105) + bk * 0.010,
            a + (b - a) * 1.10 + left * (sx * 0.088) + bk * 0.055,
            a + (b - a) * 1.18 + left * (sx * 0.042) + bk * 0.095,
        ], 0.018, 0.004, p_gilt, n=12, rows=12, rigid_joint="Head")
        for sx, tg in ((-1.0, "R"), (1.0, "L"))
    ]
    items.append(compile_c2_piece(CULTURE_CAR, f"c2h_{s}_dalil_crown_hood", "Grand Dalil Al-Qaranayn Gilt Twin-Horns Diadem-Hood", "head", [hb, hd, hn, horns_d], covers_hair=True))

    td = build_caravan_coat_torso(f"c2h_{s}_dalil_greatcoat", "Grand Dalil Two-Horns Brocade & Snow-Leopard Pass-Master Greatcoat", CULTURE_CAR, p_broc, p_broc, p_leop, p_gilt, sash_p=p_kilim, cross_sash_p=p_gilt, pauldron_p=p_gilt, medallion_p=p_gilt, pouch_p=p_kilim, flare=0.15)
    items.append(td)
    items.append(compile_c2_piece(CULTURE_CAR, f"c2h_{s}_dalil_gauntlets", "Grand Dalil Gilt-Bronze & Snow-Leopard Pass Gauntlets", "gloves", _sealed_gloves(f"c2h_{s}_dalil_gauntlets", p_gilt, P("c2_basalt", 0.04, fabric="leather.polished"), finger_paint=p_gilt)))
    trd, btd = lib.tucked_trousers_and_boots(f"c2h_{s}_dalil_breeches", f"c2h_{s}_dalil_boots", P("c2_basalt", 0.05, [B("bottom", 0.0, 0.045, "c2_two_horns", "c2_xan_gilt", "c2_madder", 0.05)], fabric="cloth.quilted.diamond"), p_gilt, p_broc, paint_cuff=p_leop, boot_top=0.48)
    items.append(compile_c2_piece(CULTURE_CAR, f"c2h_{s}_dalil_breeches", "Grand Dalil Two-Horns Quilted Pass-Master Breeches", "legs", trd, legged=True))
    items.append(compile_c2_piece(CULTURE_CAR, f"c2h_{s}_dalil_boots", "Grand Dalil Silver-Cramponed Ceremonial Pass-Boots", "feet", btd))
    cp_d = lib.dorsal_cloth_cape(f"c2h_{s}_dalil_mantle", td, p_broc, z_hem=core.KNEE + 0.04)
    items.append(compile_c2_piece(CULTURE_CAR, f"c2h_{s}_dalil_mantle", "Grand Dalil Two-Horns Sanctuary Sovereign Mantle", "back", cp_d))
    return items


# ===========================================================================================================
# 4. COMPLETE `catch_twins_caravaneers` PEOPLE DICTIONARY BUILDER (12 POSITIVE TIERS + 1 HERO LAST)
# ===========================================================================================================

CARAVAN_12_SPECS: List[Tuple[str, float, str, Callable[[str], Dict[str, Any]]]] = [
    ("two_horns_guide", 0.105, "Brotherhood of the Two Horns Pass-Master (Dalil al-Qaranayn)", lambda s: {
        "head": f"ctc_{s}_twohorns_hood", "torso": f"ctc_{s}_twohorns_coat", "gloves": f"ctc_{s}_twohorns_mitts",
        "legs": f"ctc_{s}_twohorns_breeches", "feet": f"ctc_{s}_twohorns_boots", "back": f"ctc_{s}_twohorns_pack",
        "hold": {"R": "twins_glyptodont_goad", "L": "car_two_horns_split_tally"},
    }),
    ("jabal_salt_syndic", 0.070, "Train of Jabal Salt-Syndic & Wakil (Dasri Salt Master)", lambda s: {
        "head": f"ctc_{s}_syndic_turban", "torso": f"ctc_{s}_syndic_coat", "gloves": f"ctc_{s}_syndic_gloves",
        "legs": f"ctc_{s}_syndic_trousers", "feet": f"ctc_{s}_syndic_boots", "back": f"ctc_{s}_syndic_strongbox",
        "hold": {"R": "dasri_qishr_jebena_pot", "L": "dasri_halite_slab"},
    }),
    ("jabal_camel_drover", 0.115, "Catch Halite-Pan & High-Wagon Teamster (Salt al-Ban)", lambda s: {
        "head": f"ctc_{s}_drover_litham", "torso": f"ctc_{s}_drover_coat", "gloves": f"ctc_{s}_drover_gloves",
        "legs": f"ctc_{s}_drover_trousers", "feet": f"ctc_{s}_drover_boots", "back": f"ctc_{s}_drover_hod",
        "beard": None, "hold": {"R": "dasri_halite_adze", "L": "dasri_halite_slab"},
    }),
    ("iziz_tube_packmaster", 0.085, "Izani Getmastarz / Goldanda Dark-Tube Pack-Master", lambda s: {
        "head": f"ctc_{s}_packmaster_hat", "torso": f"ctc_{s}_packmaster_coat", "gloves": f"ctc_{s}_packmaster_gauntlets",
        "legs": f"ctc_{s}_packmaster_breeches", "feet": f"ctc_{s}_packmaster_boots", "back": f"ctc_{s}_packmaster_pannier",
        "hold": {"R": "msh_caravan_packhook_partisane"},
    }),
    ("catch_outrider", 0.095, "Catch & Twins Caravan Outrider / Stalker-Watch Escort", lambda s: {
        "head": f"ctc_{s}_outrider_casque", "torso": f"ctc_{s}_outrider_khatangu", "gloves": f"ctc_{s}_outrider_gauntlets",
        "legs": f"ctc_{s}_outrider_breeches", "feet": f"ctc_{s}_outrider_boots", "back": f"ctc_{s}_outrider_arsenal",
        "beard": None, "hold": {"L": "msh_caravan_desert_bow"},
    }),
    ("yuni_wagon_factor", 0.085, "Yuni Merchants' Guild Oilskin-Wagon Factor", lambda s: {
        "head": f"ctc_{s}_wagon_hat", "torso": f"ctc_{s}_wagon_duster", "gloves": f"ctc_{s}_wagon_gauntlets",
        "legs": f"ctc_{s}_wagon_trousers", "feet": f"ctc_{s}_wagon_boots", "back": f"ctc_{s}_wagon_trunk",
        "hold": {"R": "msh_caravan_brass_blunderbuss"},
    }),
    ("geo_convoy_blaster", 0.070, "Geomancer Lizard-Patrol & Explosive-Escort Sapper", lambda s: {
        "head": f"ctc_{s}_blaster_hood", "torso": f"ctc_{s}_blaster_coat", "gloves": f"ctc_{s}_blaster_gloves",
        "legs": f"ctc_{s}_blaster_breeches", "feet": f"ctc_{s}_blaster_boots", "back": f"ctc_{s}_blaster_rack",
        "beard": None, "hold": {"R": "geo_seismic_blasting_charge", "L": "car_blaster_copper_cap_crimper"},
    }),
    ("stair_oasis_bailiff", 0.085, "Stair Polyglot Entrepot Factor & Well-Bailiff", lambda s: {
        "head": f"ctc_{s}_bailiff_hat", "torso": f"ctc_{s}_bailiff_vest", "gloves": f"ctc_{s}_bailiff_gloves",
        "legs": f"ctc_{s}_bailiff_trousers", "feet": f"ctc_{s}_bailiff_sandals", "back": f"ctc_{s}_bailiff_urn",
        "hold": {"L": "car_stair_water_clepsydra_board"},
    }),
    ("stair_bore_diver", 0.070, "Stair Hill-Arcology & Dead-Bore Salvage Diver", lambda s: {
        "head": f"ctc_{s}_diver_casque", "torso": f"ctc_{s}_diver_coat", "gloves": f"ctc_{s}_diver_gloves",
        "legs": f"ctc_{s}_diver_trousers", "feet": f"ctc_{s}_diver_boots", "back": f"ctc_{s}_diver_frame",
        "beard": None, "hold": {"R": "car_bore_diver_lamp_hook"},
    }),
    ("gills_salt_peddler", 0.075, "White Gills Lung-Salt Peddler & Lava-Tube Smuggler", lambda s: {
        "head": f"ctc_{s}_peddler_cap", "torso": f"ctc_{s}_peddler_coat", "gloves": f"ctc_{s}_peddler_mitts",
        "legs": f"ctc_{s}_peddler_trousers", "feet": f"ctc_{s}_peddler_boots", "back": f"ctc_{s}_peddler_creel",
        "hold": {"R": "strongbow_porter_yoke", "L": "car_lung_salt_chunk"},
    }),
    ("xan_silk_karavan_bashi", 0.075, "Qiblai & Longsong Silk & Brick-Tea Karavan-Bashi", lambda s: {
        "head": f"ctc_{s}_karavan_kalpak", "torso": f"ctc_{s}_karavan_chuba", "gloves": f"ctc_{s}_karavan_gauntlets",
        "legs": f"ctc_{s}_karavan_breeches", "feet": f"ctc_{s}_karavan_lham", "back": f"ctc_{s}_karavan_chest",
        "hold": {"R": "xan_caravan_route_prayer_pennant"},
    }),
    ("xan_oasis_serai_factor", 0.070, "Resident Xanadu Serai Factor (Stair, Mantis & Iziz)", lambda s: {
        "head": f"ctc_{s}_serai_futou", "torso": f"ctc_{s}_serai_khalat", "gloves": f"ctc_{s}_serai_cuffs",
        "legs": f"ctc_{s}_serai_shalwar", "feet": f"ctc_{s}_serai_boots", "back": f"ctc_{s}_serai_coffer",
        "hold": {"R": "xan_brick_tea_stamp_adze", "L": "xexp_concession_royalty_ledger"},
    }),
]


def build_catch_caravaneers_people_entry() -> Dict[str, Any]:
    """Build normalized `catch_twins_caravaneers` people entry (`sum(pos)==1.000000`, `hero_dalil_two_horns` `0.0` LAST)."""
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_p = copy.deepcopy(next(p for p in peoples_raw if p["id"] == CULTURE_CAR))

    q6 = Decimal("0.000001")
    decs = [Decimal(str(sh)).quantize(q6, rounding=ROUND_HALF_UP) for _, sh, _, _ in CARAVAN_12_SPECS]
    decs[2] += Decimal("1.000000") - sum(decs)
    assert sum(decs) == Decimal("1.000000")

    tiers_out: List[List[Any]] = []
    labels_out: Dict[str, str] = {}
    m_out: Dict[str, Dict[str, Any]] = {}
    f_out: Dict[str, Dict[str, Any]] = {}

    for idx, (tid, _, lbl, fn_o) in enumerate(CARAVAN_12_SPECS):
        tiers_out.append([tid, float(decs[idx])])
        labels_out[tid] = lbl
        m_out[tid] = fn_o("m")
        f_out[tid] = fn_o("f")

    def _dalil_out(s: str) -> Dict[str, Any]:
        return {
            "head": f"c2h_{s}_dalil_crown_hood",
            "torso": f"c2h_{s}_dalil_greatcoat",
            "gloves": f"c2h_{s}_dalil_gauntlets",
            "legs": f"c2h_{s}_dalil_breeches",
            "feet": f"c2h_{s}_dalil_boots",
            "back": f"c2h_{s}_dalil_mantle",
            "hold": {"R": "twins_glyptodont_goad", "L": "car_two_horns_split_tally"},
            "char_type": "important_npc",
            "type": "important_npc",
            "role": "important_npc",
            "ancestry": {"asian": 0.55, "caucasian": 0.35, "african": 0.10},
            "skin": ["#b58662"],
            "hair_colors": ["#c8c4bc"],
            "eye_colors": ["#4c3b28"],
            "morph": {"age": 0.58, "muscle": 0.56, "weight": 0.24, "proportion": 0.54},
        }

    tiers_out.append(["hero_dalil_two_horns", 0.0])
    labels_out["hero_dalil_two_horns"] = "Grand Dalil al-Qaranayn · Pass-Master of the Two Horns"
    m_out["hero_dalil_two_horns"] = _dalil_out("m")
    f_out["hero_dalil_two_horns"] = _dalil_out("f")

    base_p["tiers"] = tiers_out
    base_p["tier_labels"] = labels_out
    base_p["outfits"] = {"male": m_out, "female": f_out}
    base_p["godot_native"] = True
    return base_p
