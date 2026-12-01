#!/usr/bin/env python3
"""Godot-Native Hero & PC Builder: Sultan of Xanadu & Samyu (Golden Tears Guildsman) (`heroes_xanadu_sultan_samyu_native.py`).

Builds:
  1. `sultan_of_xanadu` (`xanadu`, `0.0` hero tier):
       Corpulent Robert-Baratheon royal frame (`sliders` + `morph` + sculpted belly contour),
       monumental emerald-teal & gold brocade turban with giant golden fish-scale jiqa, moonglass gem,
       draped gold chains & sweeping plume, high-flared peacock-teal collar, flared gold-scale shoulder wings,
       strained multi-wrap belt, embossed gold vambraces, split brocade court skirts, and royal mantle.
  2. `pc_samyu_golden_tears` (`xanadu`, `0.0` recruitable PC tier):
       Fur-brimmed pale-gold pointed ogive eye-slit half-mask helm with emerald nape-veil, tall gold spire &
       flowing crimson silk pennant, bead-tipped braided beard-locks, pale-gold scroll pauldrons & vambraces,
       persimmon-orange puffed sleeves, gold-edged seafoam-teal surcoat, fur sporran with emerald medallion &
       feather charms, hip horn, fur-hemmed brown leather culottes over crimson trews, green-sashed fur-cuff boots,
       and bespoke 1K PBR `xng_samyu_golden_tears_greataxe`.
  3. Also publishes trimmed bowstring override for `msh_talovolci_celtic_bow_arrow` (`[0, ±0.628, -0.205]`).

Strict Non-Interference:
  - Uses `tier_patches` -> `out/z_heroes_xanadu_sultan_samyu_manifest.json`
  - Zero edits to `core/charactermodels/` or existing `xanadu` manifests.
"""
from __future__ import annotations

import copy
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, head_frame, first_hit  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, collar_disc  # noqa: E402
from garments.types.limbs import limb_tube, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import turban, brim, fan, sculpted_faceplate, head_rings  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


HERO_HEX = {
    # Sultan of Xanadu
    "xns_peacock_deep": "#11434a",
    "xns_peacock_mid":  "#1c5d63",
    "xns_turban_sage":  "#2d5248",
    "xns_royal_gold":   "#d4a642",
    "xns_antique_gold": "#9e782c",
    "xns_saffron_stole":"#d48224",
    "xns_moonglass":    "#86e33b",
    "xns_belt_leather": "#573922",
    "xns_plume_tan":    "#c9a777",
    "xns_dark_hose":    "#191b20",
    # Samyu (Golden Tears)
    "xng_electrum":     "#e8cf8c",
    "xng_gold_trim":    "#cfa23e",
    "xng_seafoam":      "#2e6e6c",
    "xng_emerald_veil": "#1c6b47",
    "xng_persimmon":    "#cc4d1b",
    "xng_crimson_rib":  "#b5241c",
    "xng_crimson_trew": "#7d1d1d",
    "xng_steppe_fur":   "#cbbba0",
    "xng_cuir_brown":   "#52321d",
    "xng_dark_boot":    "#362114",
    "xng_beard_dark":   "#2e231c",
    "xng_steel_edge":   "#aeb5bd",
    "xng_dark_iron":    "#2c2f36",
}

HERO_PATTERNS = {
    "xns_mosaic":    "xanadu/xanadu-mosaic-brocade",
    "xns_peacock":   "xanadu/peacock-band",
    "xns_khalat":    "xanadu/khalat-wheel-brocade",
    "xns_damascene": "xanadu/chahar-aina-damascened",
    "xng_horns":     "xanadu/two-horns-brocade",
    "xng_wheel":     "xanadu/prismarchy-eight-spoke",
    "xng_lozenge":   "xanadu/lozenge",
}


def _c(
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
        culture="xanadu",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=False,
    )


def _ribbon_strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: str | None = None,
    role: str = "band",
) -> Part:
    """Build a thickened double-sided 6-col closed ribbon/tabard/pennant strip."""
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    R_n = len(c_arr)
    Q = np.zeros((R_n, 6, 3), dtype=np.float64)
    thick = 0.0036
    for i in range(R_n):
        if i == 0:
            tang = c_arr[1] - c_arr[0]
        elif i == R_n - 1:
            tang = c_arr[-1] - c_arr[-2]
        else:
            tang = c_arr[i + 1] - c_arr[i - 1]
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        side = np.cross(n_h, tang)
        if float(np.linalg.norm(side)) < 1e-5:
            side = np.array([1.0, 0.0, 0.0], dtype=np.float64)
        else:
            side /= float(np.linalg.norm(side))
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
    pt = Part(name, Q, True, ["body"] * R_n, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 1. PROPS: Trimmed Talovolci Bowstring + Samyu's Gold-Scroll Bearded Greataxe
# ===========================================================================================================

def build_props() -> List[Dict[str, Any]]:
    props_out: List[Dict[str, Any]] = []

    # 1A. Trimmed bowstring override for `msh_talovolci_celtic_bow_arrow`
    base_props = json.loads((lib.GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    tlv_bow = next((copy.deepcopy(p) for p in base_props if p["id"] == "msh_talovolci_celtic_bow_arrow"), None)
    if tlv_bow is not None:
        tlv_bow["string"] = [0.0, 0.628, -0.205, 0.0, -0.628, -0.205]
        tlv_bow["godot_native"] = True
        props_out.append(tlv_bow)

    # 1B. Samyu's Gold-Scroll Inlaid Bearded Greataxe (`xng_samyu_golden_tears_greataxe`)
    # Watertight single-piece forged crescent-bearded tabarzin/bardiche head wrapping cleanly around a turned brass/iron
    # socket eye (`z = 0`), with raised 24k gold arabesque cheek inlays & counterbalanced royal poll spike (`-Z`).
    mesh = gnat.NativePropMesh()
    # Turned hardwood & leather-wrapped long shaft (-0.44 m below grip to +0.84 m finial = 1.28 m total)
    mesh.add_lathe(
        [
            (-0.45, 0.003),
            (-0.415, 0.023),
            (-0.380, 0.0145),
            (-0.355, 0.0175),
            (-0.335, 0.0150),
            (0.000, 0.0160),
            (0.450, 0.0170),
            (0.510, 0.0205),
            (0.755, 0.0210),
            (0.805, 0.0255),
            (0.865, 0.0040),
        ],
        n_seg=18,
        scale_xz=(0.88, 1.10),
        mat_slot=0,
    )
    # Gilded brass & dark-steel pommel, grip rings, socket eye sleeve, and top spear-finial
    mesh.add_lathe([(-0.455, 0.002), (-0.415, 0.0245), (-0.378, 0.0160)], n_seg=12, mat_slot=2)
    for yg_r in (-0.12, 0.0, 0.12, 0.34):
        mesh.add_lathe([(yg_r - 0.008, 0.0172), (yg_r, 0.0195), (yg_r + 0.008, 0.0172)], n_seg=16, scale_xz=(0.90, 1.12), mat_slot=1)
    mesh.add_lathe([(0.525, 0.0235), (0.560, 0.0265), (0.695, 0.0270), (0.730, 0.0240)], n_seg=18, scale_xz=(0.92, 1.18), mat_slot=2)
    mesh.add_lathe([(0.515, 0.0250), (0.535, 0.0275)], n_seg=18, scale_xz=(0.94, 1.20), mat_slot=1)
    mesh.add_lathe([(0.720, 0.0275), (0.742, 0.0250)], n_seg=18, scale_xz=(0.94, 1.20), mat_slot=1)
    mesh.add_lathe([(0.785, 0.0220), (0.810, 0.0270), (0.845, 0.0135), (0.895, 0.0025)], n_seg=12, mat_slot=1)

    # Sculpted curved rear poll spike / counterbalance fluke (-Z side, anchored into socket eye)
    poll_rows = [
        (0.565, -0.018, -0.042, 0.009),
        (0.605, -0.016, -0.088, 0.012),
        (0.630, -0.016, -0.128, 0.010),
        (0.655, -0.016, -0.092, 0.012),
        (0.695, -0.018, -0.044, 0.009),
    ]
    P_poll = np.zeros((len(poll_rows), 7, 3), dtype=np.float32)
    UV_poll = np.zeros((len(poll_rows), 7, 2), dtype=np.float32)
    for ir, (yp, z_in, z_tip, tx_p) in enumerate(poll_rows):
        vp = ir / float(len(poll_rows) - 1)
        zm = 0.5 * (z_in + z_tip)
        ring_p = [
            (0.0, yp, z_tip),
            (tx_p * 0.65, yp, zm),
            (tx_p, yp, z_in),
            (0.0, yp, z_in + 0.008),
            (-tx_p, yp, z_in),
            (-tx_p * 0.65, yp, zm),
            (0.0, yp, z_tip),
        ]
        for jc in range(7):
            P_poll[ir, jc] = ring_p[jc]
            UV_poll[ir, jc] = (jc / 6.0, vp)
    mesh._append_grid(P_poll, UV_poll, mat_slot=1)

    # Continuous Watertight Crescent-Bearded Wedge Axe Head (`z_back` hugs socket `0.014` at y=0.53..0.72, hooks into deep beard!)
    axe_stations = [
        (0.325, 0.142, 0.158, 0.0025),
        (0.365, 0.118, 0.178, 0.0065),
        (0.420, 0.092, 0.198, 0.0095),
        (0.478, 0.058, 0.212, 0.0120),
        (0.535, 0.012, 0.222, 0.0145),
        (0.615, 0.010, 0.228, 0.0155),
        (0.705, 0.012, 0.220, 0.0140),
        (0.768, 0.056, 0.204, 0.0110),
        (0.822, 0.104, 0.184, 0.0075),
        (0.862, 0.146, 0.164, 0.0025),
    ]
    Rn_a, Cn_a = len(axe_stations), 9
    P_head = np.zeros((Rn_a, Cn_a, 3), dtype=np.float32)
    UV_head = np.zeros((Rn_a, Cn_a, 2), dtype=np.float32)
    UV2_head = np.zeros((Rn_a, Cn_a, 2), dtype=np.float32)
    for ia, (ya, zb, ze, txa) in enumerate(axe_stations):
        va = ia / float(Rn_a - 1)
        span_z = max(0.014, ze - zb)
        z_bev = ze - min(0.046, 0.34 * span_z)
        z_mid = zb + 0.42 * span_z
        ring_a = [
            (0.0, ya, ze),
            (txa * 0.48, ya, z_bev),
            (txa, ya, z_mid),
            (txa * 0.86, ya, zb + 0.006),
            (0.0, ya, zb),
            (-txa * 0.86, ya, zb + 0.006),
            (-txa, ya, z_mid),
            (-txa * 0.48, ya, z_bev),
            (0.0, ya, ze),
        ]
        for ja in range(Cn_a):
            P_head[ia, ja] = ring_a[ja]
            UV_head[ia, ja] = (ja / float(Cn_a - 1), va)
            UV2_head[ia, ja] = (2.0 * (ja / float(Cn_a - 1)) - 1.0, 2.0 * va - 1.0)
    mesh._append_grid(P_head, UV_head, mat_slot=3, uv2s=UV2_head)

    # Raised 24k Gold-Scroll Inlaid Cheek Plates (`±X` sides of the axe head, framed cleanly inside the bright steel bevel!)
    inlay_rows = axe_stations[1:-1]
    for sgn_in in (1.0, -1.0):
        P_in = np.zeros((len(inlay_rows), 4, 3), dtype=np.float32)
        UV_in = np.zeros((len(inlay_rows), 4, 2), dtype=np.float32)
        for ii, (yi, zbi, zei, txi) in enumerate(inlay_rows):
            vi = ii / float(len(inlay_rows) - 1)
            sp_i = max(0.014, zei - zbi)
            z0_i = zbi + 0.014
            z1_i = zei - min(0.048, 0.36 * sp_i)
            zm_i = 0.5 * (z0_i + z1_i)
            P_in[ii, 0] = (sgn_in * (txi * 0.84 + 0.0012), yi, z0_i)
            P_in[ii, 1] = (sgn_in * (txi + 0.0016), yi, zm_i - 0.15 * (z1_i - z0_i))
            P_in[ii, 2] = (sgn_in * (txi * 0.82 + 0.0016), yi, zm_i + 0.22 * (z1_i - z0_i))
            P_in[ii, 3] = (sgn_in * (txi * 0.50 + 0.0012), yi, z1_i)
            for ji in range(4):
                UV_in[ii, ji] = (ji / 3.0, vi)
        mesh._append_grid(P_in, UV_in, mat_slot=1, flip=(sgn_in < 0))

    slot_mats = [
        {"color": "#4e2d18", "metallic": 0.0, "roughness": 0.62, "relief": "leather_grain"},
        {"color": "#c99a38", "metallic": 0.92, "roughness": 0.28, "pattern": "xanadu/two-horns-brocade", "pat_mix": 0.55},
        {"color": "#2d3036", "metallic": 0.88, "roughness": 0.38},
        {"color": "#bfc7d1", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted"},
    ]
    axe_rec = gnat.export_native_prop_glb(
        "xng_samyu_golden_tears_greataxe",
        mesh,
        slot_mats,
        {
            "label": "Golden Tears Gold-Scroll Bearded Greataxe",
            "hand": "R",
            "kind": "axe",
            "grip": "fist",
            "two_hand": True,
            "people": "xanadu",
            "culture_label": "Xanadu (House of the Golden Tears)",
        },
    )
    props_out.append(axe_rec)
    return props_out


# ===========================================================================================================
# 2. THE SULTAN OF XANADU (`sultan_of_xanadu`, Corpulent Royal Build)
# ===========================================================================================================

def build_sultan_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_peacock = P(
        "xns_peacock_deep", 0.05,
        bands=[B("bottom", 0.0, 0.26, "xns_peacock", "xns_royal_gold", "xns_peacock_deep", 0.18)],
        panels=[PN(0.06, 0.94, "xns_mosaic", "xns_royal_gold", "xns_peacock_mid", 0.26)],
        fabric="cloth.silk.shot",
    )
    p_turban = P(
        "xns_turban_sage", 0.06,
        bands=[B("bottom", 0.0, 0.30, "xns_peacock", "xns_royal_gold", "xns_turban_sage", 0.20)],
        panels=[PN(0.05, 0.95, "xns_khalat", "xns_royal_gold", "xns_turban_sage", 0.24)],
        fabric="cloth.silk",
    )
    p_gold = P(
        "xns_royal_gold", 0.04,
        bands=[B("bottom", 0.0, 0.22, "xns_damascene", "xns_antique_gold", "xns_royal_gold", 0.16)],
        fabric="metal.gold",
    )
    p_gold_scale = P(
        "xns_royal_gold", 0.04,
        panels=[PN(0.05, 0.95, "xns_damascene", "xns_antique_gold", "xns_royal_gold", 0.20)],
        fabric="armor.scale.squamata",
    )
    p_saffron = P("xns_saffron_stole", 0.05, fabric="cloth.silk")
    p_gem = P("xns_moonglass", 0.02, fabric="glass.moonglass.leaded")
    p_belt = P(
        "xns_belt_leather", 0.06,
        bands=[B("bottom", 0.0, 0.32, "xns_peacock", "xns_royal_gold", "xns_belt_leather", 0.22)],
        fabric="leather.calf.tooled",
    )
    p_plume = P("xns_plume_tan", 0.07, fabric="cloth.silk.slub")
    p_hose = P("xns_dark_hose", 0.06, fabric="cloth.velvet")

    # --- HEAD: Giant Bulbous Coiled Emerald-Teal & Gold Imperial Turban + Fish-Scale Jiqa + Plume + Chains ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    tb_parts = list(turban(
        f"xns_{s}_sultan_turban",
        p_turban,
        wrap_paint=p_peacock,
        jewel_paint=p_gold,
        size=1.34,
        ribbons=5,
        f0=0.54,
        f1=1.24,
        bulge=0.068,
        ease=0.020,
        rows=14,
        n=40,
    ))
    # Giant golden fish-scale imperial jiqa plaque on front of turban (#2)
    jiqa_c = [
        a_mid + up * (0.64 * h_sp) + fwd * 0.138,
        a_mid + up * (0.88 * h_sp) + fwd * 0.162,
        a_mid + up * (1.18 * h_sp) + fwd * 0.148,
        a_mid + up * (1.46 * h_sp) + fwd * 0.118,
    ]
    tb_parts.append(_ribbon_strip(f"xns_{s}_jiqa_spire", jiqa_c, [0.048, 0.088, 0.056, 0.012], fwd, p_gold_scale, rigid_joint="Head"))
    # Flanking horned gold crescent wings on jiqa (#2)
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        wc = [
            a_mid + up * (0.72 * h_sp) + fwd * 0.148 + left * (sgn * 0.020),
            a_mid + up * (0.86 * h_sp) + fwd * 0.154 + left * (sgn * 0.068),
            a_mid + up * (1.08 * h_sp) + fwd * 0.138 + left * (sgn * 0.086),
        ]
        tb_parts.append(_ribbon_strip(f"xns_{s}_jiqa_wing_{tag}", wc, [0.026, 0.028, 0.010], fwd, p_gold, rigid_joint="Head"))
    # Central glowing green moonglass cabochon
    tb_parts.append(rosette(f"xns_{s}_jiqa_gem", a_mid + up * (0.74 * h_sp) + fwd * 0.166, fwd, left, 0.020, p_gem, n=12, thick=0.012, rigid_joint="Head"))
    # Sweeping golden-tan imperial plume fan (#1)
    tb_parts.append(fan(
        f"xns_{s}_sultan_plume",
        0.02, 0.21, 1.05, p_plume,
        rows=9, cols=15, tilt=0.45, back=0.06, curl=0.14,
        center=a_mid + up * (1.16 * h_sp) + fwd * 0.105 + left * 0.035,
        up_vec=up * 0.80 + left * 0.60,
        side_vec=left * 0.60 - up * 0.30 - fwd * 0.35,
        rigid_joint="Head",
    ))
    # Draped gold festoon chains across bulbous turban (#2)
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        ch_pts = [
            a_mid + up * (0.72 * h_sp) + fwd * 0.156 + left * (sgn * 0.018),
            a_mid + up * (0.60 * h_sp) + fwd * 0.142 + left * (sgn * 0.078),
            a_mid + up * (0.66 * h_sp) + fwd * 0.080 + left * (sgn * 0.145),
        ]
        tb_parts.append(lib.capped_tube(f"xns_{s}_turban_chain_{tag}", ch_pts, 0.005, 0.005, p_gold, n=8, rigid_joint="Head"))

    items.append(_c(f"xns_{s}_sultan_turban", "Imperial Moonglass & Scale-Jiqa Bulbous Turban", "head", tb_parts, covers_hair=False, covers_face=False))

    # --- TORSO: Corpulent Peacock-Teal & Gold Brocade Kaftan + Flared Collar + Scale Epaulettes + Strained Belt ---
    z_top_k = core.TOP - 0.012
    z_bot_k = core.WAIST - 0.056
    kaftan = torso_tube(f"xns_{s}_kaftan_body", z_top_k, z_bot_k, ease=0.026, paint=p_peacock, n=52, rows=22)
    # Sculpt proud Baratheon barrel-chest & protruding royal paunch contour cleanly on front (-Y)!
    Rk, Ck = kaftan.P.shape[:2]
    for ri in range(Rk):
        zr = float(kaftan.P[ri, :, 2].mean())
        # Peak paunch right around WAIST + 0.055, tapering to 0 at collar (z_top_k)
        u_top = float(np.clip((z_top_k - zr) / max(z_top_k - (core.WAIST + 0.055), 0.08), 0.0, 1.0))
        belly_swell = 0.026 * math.sin(0.5 * math.pi * u_top) ** 1.4
        for ci in range(Ck):
            px, py, pz = float(kaftan.P[ri, ci, 0]), float(kaftan.P[ri, ci, 1]), float(kaftan.P[ri, ci, 2])
            c_sp = spine_at(min(pz, core.TOP))
            dx, dy = px - float(c_sp[0]), py - float(c_sp[1])
            rr = math.hypot(dx, dy)
            if rr > 1e-6:
                front_k = max(0.0, -dy / rr)  # +1 straight front (-Y)
                side_k = abs(dx / rr)
                add_r = belly_swell * (front_k ** 1.35) + 0.010 * belly_swell * (side_k ** 2.0)
                sc = (rr + add_r) / rr
                kaftan.P[ri, ci, 0] = float(c_sp[0]) + dx * sc
                kaftan.P[ri, ci, 1] = float(c_sp[1]) + dy * sc

    slvs = lib.tapered_sleeves(f"xns_{s}_sultan_slv", p_peacock, end="wrist", ease=0.022, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(kaftan, slvs)

    # High flared open-front peacock-teal collar (`role='band'`, strictly <= core.TOP - 0.010 so 0 Head weights!)
    flared_shawl = lib.proud_collar_shawl(f"xns_{s}_flared_collar", 0.122, p_peacock, [kaftan], drop=0.095, clearance=0.012)
    # Golden fish-scale shoulder epaulettes + broad upturned brocade shoulder-wings (#1 & #2)
    pauldrons = pf.forged_pauldrons(f"xns_{s}_scale_epaulettes", p_gold_scale, trim_paint=p_gold, lames=3, haute_piece=True, ease=0.030)
    # Saffron silk stolebaldric (#2)
    stole = lib.proud_sash_baldric(f"xns_{s}_saffron_stole", p_saffron, [kaftan], width=0.062)
    # Wide strained multi-wrap royal belt (#1 & #3)
    belt = lib.proud_waist_belt(f"xns_{s}_royal_belt", core.WAIST - 0.028, core.WAIST + 0.042, p_belt, [kaftan, stole])
    # Hanging Baratheon studded belt-tongue & jeweled clasp on front of belt
    b_front_y = float(belt.P[:, :, 1].min()) - 0.006
    clasp = rosette(f"xns_{s}_belt_clasp", np.array([0.0, b_front_y, core.WAIST + 0.008]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.032, p_gold, n=14, thick=0.014)
    clasp.role = "band"
    clasp.no_conform = True

    t_parts = [kaftan] + slvs + [flared_shawl] + pauldrons + [stole, belt, clasp]
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(f"xns_{s}_sultan_kaftan", "Corpulent Peacock-Teal & Gold Brocade Imperial Kaftan", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Embossed Repousse Gold Court Vambraces & Ringed Gloves ---
    items.append(_c(
        f"xns_{s}_sultan_vambraces",
        "Repousse Gold Damascened Imperial Vambraces",
        "gloves",
        pf.forged_plate_gauntlets(f"xns_{s}_sultan_vambraces", p_gold, p_peacock, finger_paint=p_gold, couter=False, f0=0.38),
    ))

    # --- LEGS: Layered Split Peacock & Gold Brocade Court Apron-Skirts over Dark Silk Shalwar ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"xns_{s}_sultan_skirts",
        f"xns_{s}_sultan_boots",
        p_hose,
        p_belt,
        p_belt,
        paint_cuff=p_gold,
        bag=0.022,
        boot_top=0.38,
    )
    kilt_parts = pf.forged_pteruges_skirt(
        f"xns_{s}_brocade_aprons",
        p_peacock,
        p_turban,
        metal_trim_paint=p_gold,
        z_bot=core.ANKLE + 0.09,
        n_straps=12,
        with_tassets=True,
        tasset_paint=p_gold_scale,
    )
    items.append(_c(f"xns_{s}_sultan_skirts", "Split Gold-Brocade Imperial Kaftan Skirts & Silk Shalwar", "legs", tr_l + kilt_parts, legged=True))
    items.append(_c(f"xns_{s}_sultan_boots", "Gilt-Buckled Xanadui Court Riding Boots", "feet", bt_f))

    # --- BACK: Floor-Sweeping Peacock-Teal & Gold-Bordered Sovereign Mantle ---
    items.append(_c(
        f"xns_{s}_sultan_mantle",
        "Floor-Sweeping Peacock-Teal & Gold Sovereign Mantle",
        "back",
        lib.dorsal_cloth_cape(f"xns_{s}_sultan_mantle", torso_ent, p_peacock, z_hem=core.ANKLE + 0.05),
    ))
    return items


# ===========================================================================================================
# 3. SAMYU, GOLDEN TEARS GUILDSMAN & RECRUITABLE PC (`pc_samyu_golden_tears`)
# ===========================================================================================================

def build_samyu_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_electrum = P(
        "xng_electrum", 0.04,
        bands=[B("bottom", 0.0, 0.24, "xng_wheel", "xng_gold_trim", "xng_electrum", 0.18)],
        panels=[PN(0.08, 0.92, "xns_damascene", "xng_gold_trim", "xng_electrum", 0.18)],
        fabric="metal.gold",
    )
    p_gold = P("xng_gold_trim", 0.04, fabric="metal.gold")
    p_seafoam = P(
        "xng_seafoam", 0.06,
        bands=[
            B("bottom", 0.0, 0.16, "xng_horns", "xng_gold_trim", "xng_seafoam", 0.28),
            B("top", 0.0, 0.10, "xng_lozenge", "xng_gold_trim", "xng_seafoam", 0.24),
        ],
        panels=[PN(0.08, 0.92, "xng_horns", "xng_gold_trim", "xng_seafoam", 0.14)],
        fabric="cloth.silk",
    )
    p_persimmon = P("xng_persimmon", 0.07, fabric="cloth.wool.fine")
    p_veil = P(
        "xng_emerald_veil", 0.06,
        bands=[B("bottom", 0.0, 0.18, "xng_lozenge", "xng_gold_trim", "xng_emerald_veil", 0.24)],
        fabric="cloth.silk",
    )
    p_ribbon = P("xng_crimson_rib", 0.05, fabric="cloth.silk.shot")
    p_trews = P("xng_crimson_trew", 0.07, fabric="cloth.wool.broadcloth")
    p_fur = P("xng_steppe_fur", 0.12, fabric="fur.sheepskin")
    p_leather = P("xng_cuir_brown", 0.07, fabric="leather.calf.tooled")
    p_boot = P("xng_dark_boot", 0.06, fabric="leather.boot")
    p_beard = P("xng_beard_dark", 0.09, fabric="fur.pelt")
    p_iron = P("xng_dark_iron", 0.05, fabric="metal.iron")

    # --- HEAD: Fur-Brimmed Steppe Cap + Pointed Pale-Gold Ogive Half-Mask + Spire & Crimson Pennant + Braids ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    h_parts: List[Part] = []
    # Spherical skull cap + fluffy steppe fur brim
    h_parts.append(pf.forged_skull_bowl(f"xng_{s}_bowl", p_electrum, f_brow=0.60, f_low=-0.08, high=1.16, ease=0.018))
    h_parts.append(head_rings(f"xng_{s}_fur_trim", 0.54, 0.86, 0.036, p_fur, n=36, rows=6))
    # Emerald-green silk nape/shoulder veil framing sides/back of helm
    veil_grid = np.zeros((7, 15, 3), dtype=np.float64)
    for ri in range(7):
        v = ri / 6.0
        zc = float(a_mid[2]) + (0.58 - 0.88 * v) * h_sp
        flare_r = 0.118 + 0.058 * v
        for ci in range(15):
            ang = math.radians(-108.0 + 216.0 * (ci / 14.0))  # rear + both sides!
            veil_grid[ri, ci] = a_mid + np.array([
                math.sin(ang) * flare_r,
                math.cos(ang) * flare_r + 0.018 * v,
                zc - float(a_mid[2]),
            ])
    veil_pt = pf.solidify_plate_grid(f"xng_{s}_nape_veil", veil_grid, p_veil, thick=0.0032, rim_lip=0.0012, rigid_joint="Head", no_conform=True)
    h_parts.append(veil_pt)

    # Pointed pale-gold ogive half-mask (brow/apex down to upper lip, dark horizontal eye slits!)
    mask_face = sculpted_faceplate(
        f"xng_{s}_half_mask",
        p_electrum,
        f_top=0.88,
        f_bot=0.22,
        ease=0.019,
        span=0.44,
        rows=14,
        cols=23,
        brow_relief=0.014,
        nose_relief=0.022,
        cheek_relief=0.010,
        chin_relief=0.004,
    )
    # Give top center of faceplate the distinctive pointed ogive peak from concept art!
    Cm = mask_face.P.shape[1]
    for ci in range(Cm):
        u_c = abs((ci / float(Cm - 1)) * 2.0 - 1.0)
        ogive_lift = 0.068 * max(0.0, 1.0 - u_c * 1.25) ** 1.35
        mask_face.P[0, ci] += up * ogive_lift + fwd * (0.008 * (1.0 - u_c))
        mask_face.P[1, ci] += up * (0.55 * ogive_lift)
    h_parts.append(mask_face)

    # Dark horizontal eye-slit recesses on the pale-gold half-mask
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        slit_c = [
            a_mid + up * (0.50 * h_sp) + fwd * 0.128 + left * (sgn * 0.018),
            a_mid + up * (0.505 * h_sp) + fwd * 0.122 + left * (sgn * 0.048),
        ]
        h_parts.append(_ribbon_strip(f"xng_{s}_eye_slit_{tag}", slit_c, [0.008, 0.007], fwd, p_iron, rigid_joint="Head"))

    # Tall golden finial rod + long sinuous crimson silk pennant ribbon!
    spire_base = a_mid + up * (1.08 * h_sp) + bk * 0.01
    spire_tip = spire_base + up * 0.145
    h_parts.append(lib.capped_tube(f"xng_{s}_finial", [spire_base, spire_tip], 0.016, 0.008, p_electrum, n=10, rigid_joint="Head"))
    h_parts.append(rosette(f"xng_{s}_finial_ball", spire_tip, up, left, 0.013, p_gold, n=10, thick=0.012, rigid_joint="Head"))

    pennant_pts = [
        spire_tip,
        spire_tip + bk * 0.09 + left * 0.07 + up * 0.02,
        spire_tip + bk * 0.16 + left * 0.15 - up * 0.10,
        spire_tip + bk * 0.12 + left * 0.09 - up * 0.24,
        spire_tip + bk * 0.18 + left * 0.17 - up * 0.40,
        spire_tip + bk * 0.22 + left * 0.14 - up * 0.56,
    ]
    h_parts.append(_ribbon_strip(f"xng_{s}_crimson_pennant", pennant_pts, [0.014, 0.024, 0.022, 0.018, 0.014, 0.006], left, p_ribbon, rigid_joint="Head"))

    # Twin long bead-tipped braided side-locks + central braided beard lock right under the half-mask!
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        b_pts = [
            a_mid + up * (0.24 * h_sp) + fwd * 0.092 + left * (sgn * 0.056),
            a_mid + up * (0.00 * h_sp) + fwd * 0.102 + left * (sgn * 0.064),
            a_mid - up * (0.28 * h_sp) + fwd * 0.114 + left * (sgn * 0.072),
            a_mid - up * (0.52 * h_sp) + fwd * 0.120 + left * (sgn * 0.078),
        ]
        h_parts.append(lib.capped_tube(f"xng_{s}_braid_{tag}", b_pts, 0.016, 0.011, p_beard, n=8, rigid_joint="Head"))
        h_parts.append(rosette(f"xng_{s}_braid_bead_{tag}", b_pts[-1], fwd, left, 0.014, p_electrum, n=10, thick=0.014, rigid_joint="Head"))
    c_beard = [
        a_mid + up * (0.18 * h_sp) + fwd * 0.112,
        a_mid - up * (0.06 * h_sp) + fwd * 0.118,
        a_mid - up * (0.28 * h_sp) + fwd * 0.115,
    ]
    h_parts.append(lib.capped_tube(f"xng_{s}_center_braid", c_beard, 0.026, 0.014, p_beard, n=8, rigid_joint="Head"))
    h_parts.append(rosette(f"xng_{s}_center_bead", c_beard[-1], fwd, left, 0.012, p_gold, n=10, thick=0.012, rigid_joint="Head"))

    items.append(_c(
        f"xng_{s}_samyu_mask_helm",
        "Golden Tears Pale-Gold Ogive Half-Mask & Crimson-Pennant Fur Helm",
        "head",
        h_parts,
        covers_hair=True,
        covers_face=True,
    ))

    # --- TORSO: Seafoam-Teal Gold-Bordered Surcoat + Persimmon Puffed Sleeves + Pale-Gold Pauldrons + Sporran & Horn ---
    bodice = torso_tube(f"xng_{s}_surcoat_body", core.TOP - 0.012, core.WAIST - 0.054, ease=0.022, paint=p_seafoam, n=48, rows=20)
    # Voluminous persimmon-orange puffed sleeves tapering cleanly into pale-gold vambraces!
    slvs: List[Part] = []
    for side_nm in (L, R):
        a_j, e_j, h_j = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        path = [a_j, e_j, e_j + (h_j - e_j) * 0.84]
        sp = limb_tube(
            f"xng_{s}_persimmon_slv_{side_nm[0]}",
            None, None, 0.028, p_persimmon,
            n=24, rows=12, ease_end=0.0078, start_back=0.052,
            path=path, bvh=core.BVH_A, rmax=0.145, role="sleeve", side=side_nm[0],
        )
        # Puff upper & mid sleeve subtly like Samyu's billowing orange sleeves
        for ri in range(2, 8):
            puff = 1.0 + 0.16 * math.sin(math.pi * (ri - 1) / 7.0)
            c_r = sp.P[ri].mean(axis=0)
            sp.P[ri] = c_r[None, :] + (sp.P[ri] - c_r[None, :]) * puff
        slvs.append(sp)

    lib.pre_expand_trunk_for_sleeves(bodice, slvs)
    gorget_band = lib.proud_collar_shawl(f"xng_{s}_surcoat_trim", 0.088, p_gold, [bodice], drop=0.068, clearance=0.009)
    pauldrons = pf.forged_pauldrons(f"xng_{s}_gold_pauldrons", p_electrum, trim_paint=p_gold, lames=3, haute_piece=True, ease=0.026)
    belt = lib.proud_waist_belt(f"xng_{s}_belt", core.WAIST - 0.022, core.WAIST + 0.026, p_leather, [bodice])

    # Front gold buckle + fluffy fur sporran pouch + emerald medallion + feather charms!
    fy_belt = float(belt.P[:, :, 1].min())
    buckle = rosette(f"xng_{s}_buckle", np.array([0.0, fy_belt - 0.006, core.WAIST + 0.004]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.028, p_electrum, n=14, thick=0.014)
    buckle.role = "band"
    buckle.no_conform = True

    sporran = blob(
        f"xng_{s}_fur_sporran",
        np.array([0.0, fy_belt - 0.018, core.WAIST - 0.062]),
        (0.058, 0.032, 0.068),
        p_fur,
        n=14,
        rows=7,
        role="band",
    )
    sporran.no_conform = True
    sp_med = rosette(f"xng_{s}_sporran_emerald", np.array([0.0, fy_belt - 0.044, core.WAIST - 0.042]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_veil, n=12, thick=0.010)
    sp_med.role = "band"
    sp_med.no_conform = True

    # Curved ridged prospectors' horn on right hip (-X in MPFB character coords is RightHip!)
    rx_hip = float(belt.P[:, :, 0].min()) - 0.012
    horn_pts = [
        np.array([rx_hip + 0.010, -0.045, core.WAIST - 0.010]),
        np.array([rx_hip - 0.022, 0.010, core.WAIST - 0.085]),
        np.array([rx_hip - 0.034, 0.068, core.WAIST - 0.145]),
        np.array([rx_hip - 0.012, 0.115, core.WAIST - 0.125]),
    ]
    hip_horn = lib.capped_tube(f"xng_{s}_hip_horn", horn_pts, 0.018, 0.036, p_leather, n=10)
    hip_horn.role = "band"
    hip_horn.no_conform = True

    t_parts = [bodice] + slvs + [gorget_band] + pauldrons + [belt, buckle, sporran, sp_med, hip_horn]
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.009)
    torso_ent = _c(f"xng_{s}_samyu_surcoat", "Seafoam-Teal & Persimmon Golden Tears Guildsman Surcoat", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Pale-Gold Scroll-Engraved Forearm Vambraces over Dark Brown Leather Gloves ---
    items.append(_c(
        f"xng_{s}_samyu_vambraces",
        "Scroll-Engraved Pale-Gold Vambraces & Leather Gauntlets",
        "gloves",
        pf.forged_plate_gauntlets(f"xng_{s}_samyu_vambraces", p_electrum, p_leather, finger_paint=p_leather, couter=True, f0=0.36),
    ))

    # --- LEGS: Crimson Quilted Trews + Fur-Hemmed Brown Leather Culottes + Long Seafoam Gold-Edged Tabard Panels ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"xng_{s}_samyu_trews",
        f"xng_{s}_samyu_boots",
        p_trews,
        p_boot,
        p_boot,
        paint_cuff=p_fur,
        bag=0.016,
        boot_top=0.40,
    )
    # Brown leather knee-culottes + fur cuff at knee + long seafoam-teal front/back split tabard skirt!
    culotte_skirt = pf.forged_pteruges_skirt(
        f"xng_{s}_tabard_skirt",
        p_seafoam,
        p_leather,
        metal_trim_paint=p_gold,
        z_bot=core.KNEE - 0.09,
        n_straps=8,
        with_tassets=False,
    )
    items.append(_c(f"xng_{s}_samyu_trews", "Seafoam Surcoat-Skirt, Fur-Hemmed Leather Culottes & Crimson Trews", "legs", tr_l + culotte_skirt, legged=True))

    # Add emerald-green sash wraps right below the fur boot cuffs!
    for side_nm in (L, R):
        kj, aj = J(side_nm + "Leg"), J(side_nm + "Foot")
        p_top_b = kj + (aj - kj) * 0.56
        p_bot_b = kj + (aj - kj) * 0.66
        bt_f.append(limb_tube(
            f"xng_{s}_boot_sash_{side_nm[0]}",
            None, None, 0.016, p_veil,
            n=20, rows=4, path=[p_top_b, p_bot_b], bvh=None, role="band", side=side_nm[0],
        ))
    items.append(_c(f"xng_{s}_samyu_boots", "Fur-Cuffed & Emerald-Sashed Steppe Assay Boots", "feet", bt_f))

    # --- BACK: Flowing Emerald-Green & Gold-Edged Shoulder Veil-Mantle ---
    items.append(_c(
        f"xng_{s}_samyu_mantle",
        "Emerald-Green & Gold-Bordered Golden Tears Shoulder Veil",
        "back",
        lib.dorsal_cloth_cape(f"xng_{s}_samyu_mantle", torso_ent, p_veil, z_hem=core.CROTCH + 0.06),
    ))
    return items


def sultan_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"xns_{s}_sultan_turban",
        "torso": f"xns_{s}_sultan_kaftan",
        "gloves": f"xns_{s}_sultan_vambraces",
        "legs": f"xns_{s}_sultan_skirts",
        "feet": f"xns_{s}_sultan_boots",
        "back": f"xns_{s}_sultan_mantle",
        "hold": {"R": "msh_xanadu_mace", "L": "msh_xanadu_shamshir_scabbard"},
        "role": "important_npc",
        "ancestry": {"caucasian": 0.68, "asian": 0.22, "african": 0.10},
        "skin": ["#c99e7e"],
        "hair_colors": ["#57524c"],
        "eye_colors": ["#4f6370"],
        "sliders": {
            "belly": 1.38,
            "build": 1.18,
            "chest": 0.88,
            "shoulders": 0.68,
            "hips": 0.92,
            "neckgirth": 1.24,
            "jaw": 0.90,
            "facewidth": 0.88,
            "cheeks": 0.96,
        },
        "morph": {
            "weight": 1.48,
            "muscle": 0.66,
            "age": 0.88,
            "head-fat-decr-incr": 1.30,
            "cheek-volume-decr-incr": 1.25,
            "measure-neck-circ-decr-incr": 1.30,
            "eye-bag-decr-incr": 0.85,
        },
    }
    if s == "m":
        out["hair"] = "hair_s3_03_shoulder_bell_waves"
        out["beard"] = "grinsegold_full_beard"
    else:
        out["hair"] = "hair_f4_01_voluminous_dark_waves"
    return out


def samyu_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"xng_{s}_samyu_mask_helm",
        "torso": f"xng_{s}_samyu_surcoat",
        "gloves": f"xng_{s}_samyu_vambraces",
        "legs": f"xng_{s}_samyu_trews",
        "feet": f"xng_{s}_samyu_boots",
        "back": f"xng_{s}_samyu_mantle",
        "hold": {"R": "xng_samyu_golden_tears_greataxe"},
        "role": "pc",
        "ancestry": {"asian": 0.62, "caucasian": 0.38},
        "skin": ["#b88d6b"],
        "hair_colors": ["#2e231c"],
        "eye_colors": ["#5c4028"],
        "morph": {
            "muscle": 0.82,
            "weight": 0.62,
            "proportion": 0.56,
        },
    }
    if s == "m":
        out["beard"] = "beard_s1_01_twin_braids"
    return out


def main() -> None:
    t0 = time.perf_counter()
    props_list = build_props()

    with lib.cultural_motif_scope(HERO_HEX, HERO_PATTERNS):
        set_body("mpfb_male")
        male_items = build_sultan_for_sex("m") + build_samyu_for_sex("m")
        set_body("mpfb_female")
        female_items = build_sultan_for_sex("f") + build_samyu_for_sex("f")

    tier_patches = [
        {
            "people_id": "xanadu",
            "tier_id": "sultan_of_xanadu",
            "share": 0.0,
            "label": "The Sultan of Xanadu · Sovereign of the Decree",
            "male": sultan_outfit("m"),
            "female": sultan_outfit("f"),
        },
        {
            "people_id": "xanadu",
            "tier_id": "pc_samyu_golden_tears",
            "share": 0.0,
            "label": "Samyu · House of the Golden Tears Guildsman (PC)",
            "male": samyu_outfit("m"),
            "female": samyu_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="xanadu",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_xanadu_sultan_samyu",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
