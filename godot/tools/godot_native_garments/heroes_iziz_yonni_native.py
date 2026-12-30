#!/usr/bin/env python3
"""Godot-Native Hero & PC Builder: Iziz Geomancer, Rigo Musketeer, Yonni Twinless Maiden & War Mistress of Arkerum.

Builds 4 complete M+F 1K PBR hero wardrobes (48 garments + 2 bespoke hero props):
  1. `iziz_chapter_geomancer` (`geomancers`, `0.0` `important_npc` + `gmi_iziz_arc_staff`)
  2. `pc_rigo_iziz_musketeer` (`izani`, `0.0` `pc` with `msh_izani_aidol_voltigeur_musket`)
  3. `pc_yonni_twinless_maiden` (`yonni`, `0.0` `pc` combining 4 user refs: gold/plum/ivory palette, open-face crescent crown, long black braid, prominent gold pauldrons & scale tassets)
  4. `war_mistress_of_arkerum` (`yonni`, `0.0` `important_npc` + `yoa_arkerum_eagle_kite_shield` + `msh_yonni_crescent_spear`)

Writes isolated `out/z_heroes_iziz_yonni_manifest.json` via `tier_patches`.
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
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube  # noqa: E402
from garments.types.headgear import brim, fan, crown_band, wing, head_rings  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


HERO_HEX = {
    # 1. Iziz Chapter Master Geomancer (`gmi_`)
    "gmi_violet_plate": "#5f2c8c",
    "gmi_violet_lite":  "#8c4cd6",
    "gmi_terracotta":   "#b84a27",
    "gmi_ice_sleeve":   "#cfd6e3",
    "gmi_indigo_cloth": "#22294a",
    "gmi_obsidian":     "#1a1b22",
    "gmi_cyan_glow":    "#2ee6ff",
    "gmi_brass_tech":   "#b89248",
    "gmi_hemp_rope":    "#b8a47e",
    "gmi_straw_kasa":   "#9e7d47",
    "gmi_leather_bag":  "#634128",
    "gmi_red_bead":     "#a82622",
    # 2. Rigo, Iziz Mercenary Musketeer (`izr_`)
    "izr_steel_helm":   "#8e959e",
    "izr_brig_olive":   "#6b5335",
    "izr_gold_dragon":  "#cfa23c",
    "izr_crisp_white":  "#eae8e1",
    "izr_cerulean":     "#19678a",
    "izr_saffron_lining":"#d99626",
    "izr_crimson_plume":"#b81d24",
    "izr_tan_boot":     "#7d603c",
    "izr_puttee_dark":  "#2b2c30",
    "izr_jade_charm":   "#2ca87a",
    # 3. Yonni Bereaved Dyad Warrior Maiden (`yom_`)
    "yom_solar_gold":   "#d6a438",
    "yom_pale_gold":    "#ebd086",
    "yom_amethyst_plum":"#3d1f3d",
    "yom_ivory_silk":   "#ede6d8",
    "yom_carnelian":    "#ad1d28",
    "yom_dark_brocade": "#241c18",
    # 4. War Mistress of Arkerum (`yoa_`)
    "yoa_burnished_gold":"#b88732",
    "yoa_bright_gold":  "#e0b658",
    "yoa_slate_teal":   "#284a52",
    "yoa_white_feather":"#ebeef2",
    "yoa_cheek_slate":  "#526b7a",
    "yoa_nacre_gem":    "#a8d0e6",
}

HERO_PATTERNS = {
    "gmi_circuit":  "geomancers/circuit-strata-trim",
    "izr_lamellar": "iziz/lamellar-ancient-watch",
    "izr_gilt":     "iziz/gilt",
    "izr_sun":      "iziz/clavus-sun-orb",
    "yom_scale":    "yonni/dyad-bronze-slate-scale",
    "yom_brocade":  "yonni/loni-amber-brocade",
    "yom_kilim":    "yonni/sister-cup-kilim",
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
    thick: float = 0.0042,
) -> Part:
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    Rn = len(c_arr)
    Q = np.zeros((Rn, 6, 3), dtype=np.float64)
    for i in range(Rn):
        if i == 0:
            tang = c_arr[1] - c_arr[0]
        elif i == Rn - 1:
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
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 0. BESPOKE PROPS: Geomancer Emissive Arc-Ring Staff + Arkerum Winged Golden Kite-Shield
# ===========================================================================================================

def build_props() -> List[Dict[str, Any]]:
    props_out: List[Dict[str, Any]] = []

    # 0A. `gmi_iziz_arc_staff` (RightHand Telluric Arc-Ring Staff with Emissive Plasma Core!)
    m_staff = gnat.NativePropMesh()
    # Hardwood & brass shaft (-0.82 m ferrule to +0.58 m head base = 1.72 m overall with ring!)
    m_staff.add_lathe(
        [
            (-0.88, 0.004),
            (-0.82, 0.022),  # fluted brass butt-spike
            (-0.75, 0.015),
            (-0.18, 0.015),
            (0.00, 0.016),   # grip
            (0.38, 0.017),
            (0.46, 0.028),   # violet capacitor collar
            (0.56, 0.032),
            (0.60, 0.020),
        ],
        n_seg=14,
        mat_slot=0,
    )
    # Brass D-knuckle bow-guard around grip (+Z side)
    for k in range(7):
        t = k / 6.0
        yy = -0.18 + 0.34 * t
        zz = 0.016 + 0.056 * math.sin(math.pi * t)
        m_staff.add_box((0.0, yy, zz), (0.009, 0.032, 0.011), mat_slot=1, bevel=0.003)
    # Violet lower collar + central brass fork
    m_staff.add_lathe([(0.44, 0.028), (0.56, 0.035), (0.62, 0.018)], n_seg=12, mat_slot=2)
    m_staff.add_box((0.0, 0.68, 0.0), (0.018, 0.065, 0.048), mat_slot=1, bevel=0.004)

    # Large toothed brass telluric ring + twin violet outer crescent arcs (center y=0.78, radius=0.185)
    cy_ring = 0.78
    r_ring = 0.185
    for k in range(20):
        ang = 2.0 * math.pi * k / 20.0
        ry = cy_ring + math.cos(ang) * r_ring
        rz = math.sin(ang) * r_ring
        m_staff.add_box((0.0, ry, rz), (0.016, 0.026, 0.026), mat_slot=1, bevel=0.004)
        if k % 2 == 0 and abs(math.sin(ang)) > 0.35:
            m_staff.add_box((0.0, cy_ring + math.cos(ang) * (r_ring + 0.028), math.sin(ang) * (r_ring + 0.028)), (0.018, 0.018, 0.018), mat_slot=2, bevel=0.003)
    # Top spire & lateral violet stabilizer wings
    m_staff.add_lathe([(0.95, 0.032), (1.02, 0.016), (1.10, 0.004)], n_seg=10, mat_slot=1)
    for sgn in (-1.0, 1.0):
        m_staff.add_box((0.0, 0.72, sgn * 0.245), (0.012, 0.020, 0.068), mat_slot=2, bevel=0.003)
        m_staff.add_box((0.0, 0.72, sgn * 0.195), (0.018, 0.014, 0.014), mat_slot=4, bevel=0.002)  # cyan node!
    # Blazing golden-white emissive plasma core + arc filaments inside the ring!
    m_staff.add_lathe([(0.72, 0.008), (0.78, 0.056), (0.84, 0.008)], n_seg=14, mat_slot=3)
    for k in range(6):
        ang = math.pi * k / 3.0
        m_staff.add_box((0.0, cy_ring + 0.09 * math.cos(ang), 0.09 * math.sin(ang)), (0.008, 0.038, 0.008), mat_slot=3, bevel=0.002)

    staff_rec = gnat.export_native_prop_glb(
        "gmi_iziz_arc_staff",
        m_staff,
        [
            {"color": "#543322", "metallic": 0.0, "roughness": 0.58},
            {"color": "#cca252", "metallic": 0.94, "roughness": 0.24, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.35},
            {"color": "#6a309c", "metallic": 0.42, "roughness": 0.30, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.55},
            {"color": "#ffe27a", "metallic": 0.0, "roughness": 0.15, "emissive": "#ffd452", "emissive_energy": 3.2},
            {"color": "#33ecff", "metallic": 0.0, "roughness": 0.15, "emissive": "#29e3ff", "emissive_energy": 2.8},
        ],
        {
            "label": "Iziz Chapter Telluric Arc-Ring Staff",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "people": "geomancers",
            "culture_label": "Geomancers (Iziz Chapter)",
        },
    )
    props_out.append(staff_rec)

    # 0B. `yoa_arkerum_eagle_kite_shield` (LeftHand Sculpted Golden Winged Kite-Shield!
    # Remember SKILL rule: LeftHand shield front faces -X or +X? Wait: check compiler.py line 1634 & existing native shields!)
    # Let's check existing native shield orientation: `add_shield_dish` builds front at `center=(0.045,0,0)` or `-X`?
    # Wait: let's add rear handle + elongated eagle-wing kite body symmetrical & clean, matching `kur_rep_tall_rect_shield`!
    m_sh = gnat.NativePropMesh()
    # Sculpted curved golden kite-shield dish (`-Y` is top thumb-side on L when `low_turn: 90`! Wait: check `add_shield_dish`!)
    # `add_shield_dish` builds symmetrical oval `(radius_y=0.46, radius_z=0.25)` at `center=(-0.045, 0.0, 0.0)` facing `-X` outward from left forearm!
    # Let's build custom curved kite grid at `x = -0.055` (outward `-X` from left forearm!), top at `-Y` (`y = -0.44`), pointed tail at `+Y` (`y = +0.52`)!
    Rn, Cn = 13, 15
    for face_sgn, dx_off, m_slot in ((-1.0, -0.007, 0), (1.0, 0.007, 1)):
        pts = np.zeros((Rn, Cn, 3), dtype=np.float32)
        uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
        uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
        for ri in range(Rn):
            v = ri / float(Rn - 1)  # 0 = top (-Y), 1 = pointed bottom (+Y)
            yv = -0.44 + 0.96 * v
            # Winged top shoulders tapering to sharp kite point at bottom!
            w_z = 0.27 * (math.sin(math.pi * min(0.98, 0.18 + 0.80 * v)) ** 0.72) * (1.0 - 0.86 * (v ** 2.2)) + 0.018
            top_wing = -0.055 * (1.0 - v) ** 3.0
            for ci in range(Cn):
                u = (ci / float(Cn - 1)) * 2.0 - 1.0  # -1..+1 across width
                zv = u * w_z
                yc = yv + top_wing * (abs(u) ** 1.6)
                curve_x = -0.052 - 0.048 * (1.0 - u * u) * (1.0 - 0.45 * v) + dx_off
                # Sculpted central eagle-spine keel & swept chevron wing ribs directly into front (-X) shell!
                if face_sgn < 0:
                    keel = -0.014 * math.exp(-((u / 0.16) ** 2)) * (1.0 - 0.5 * v)
                    wing_rib = -0.009 * math.exp(-(((v - (0.28 - 0.16 * abs(u))) / 0.08) ** 2))
                    curve_x += keel + wing_rib
                pts[ri, ci] = (curve_x, yc, zv)
                uvs[ri, ci] = (0.5 + 0.5 * u, v)
                uv2s[ri, ci] = (u, 2.0 * v - 1.0)
        m_sh._append_grid(pts, uvs, m_slot, flip=(face_sgn > 0), uv2s=uv2s)
    m_sh.add_box((0.0, 0.0, 0.0), (0.028, 0.075, 0.014), mat_slot=2, bevel=0.003)

    sh_rec = gnat.export_native_prop_glb(
        "yoa_arkerum_eagle_kite_shield",
        m_sh,
        [
            {"color": "#c9963b", "metallic": 0.94, "roughness": 0.24, "pattern": "yonni/loni-amber-brocade", "pat_mix": 0.48},
            {"color": "#e6be67", "metallic": 0.96, "roughness": 0.20, "relief": "watered_fluted"},
            {"color": "#38281c", "metallic": 0.0, "roughness": 0.65},
        ],
        {
            "label": "Arkerum Golden Eagle-Wing Kite Shield",
            "hand": "L",
            "kind": "shield",
            "grip": "fist",
            "low_turn": 90,
            "people": "yonni",
            "culture_label": "Yonni (Arkerum)",
        },
    )
    props_out.append(sh_rec)
    return props_out


# ===========================================================================================================
# 1. IZIZ CHAPTER MASTER GEOMANCER (`iziz_chapter_geomancer`)
# ===========================================================================================================

def build_geomancer_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "geomancers"
    items: List[Dict[str, Any]] = []

    p_violet = P(
        "gmi_violet_plate", 0.04,
        bands=[B("bottom", 0.0, 0.26, "gmi_circuit", "gmi_violet_lite", "gmi_violet_plate", 0.26)],
        panels=[PN(0.08, 0.92, "gmi_circuit", "gmi_violet_lite", "gmi_violet_plate", 0.24)],
        fabric="armor.ancient.hex_weave",
    )
    p_terra = P(
        "gmi_terracotta", 0.06,
        bands=[B("bottom", 0.0, 0.22, "gmi_circuit", "gmi_brass_tech", "gmi_terracotta", 0.18)],
        fabric="leather.calf.tooled",
    )
    p_sleeve = P("gmi_ice_sleeve", 0.06, fabric="cloth.linen.fine")
    p_indigo = P(
        "gmi_indigo_cloth", 0.07,
        bands=[B("bottom", 0.0, 0.20, "gmi_circuit", "gmi_violet_lite", "gmi_indigo_cloth", 0.18)],
        fabric="cloth.canvas.duck.army",
    )
    p_obs = P("gmi_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")
    p_cyan = P("gmi_cyan_glow", 0.01, fabric="glass.moonglass.leaded")
    p_brass = P("gmi_brass_tech", 0.04, fabric="metal.brass")
    p_rope = P("gmi_hemp_rope", 0.11, fabric="cloth.canvas.oiled")
    p_kasa = P("gmi_straw_kasa", 0.10, fabric="straw.woven")
    p_bag = P("gmi_leather_bag", 0.07, fabric="leather.calf.tooled")
    p_rbead = P("gmi_red_bead", 0.03, fabric="beads.glass")

    # --- HEAD: Shaved Skull with 6 Glowing Cyan Neural Studs + Armored Violet/Brass Temple Implants ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    head_v = core.CO[core.CO[:, 2] >= float(core.NECK[2])]

    def _snap_head(pt_q: np.ndarray, push: float = 0.002) -> np.ndarray:
        idx = int(np.argmin(np.linalg.norm(head_v - pt_q[None, :], axis=1)))
        v_hit = head_v[idx].copy()
        d_v = v_hit - a_mid
        d_n = float(np.linalg.norm(d_v))
        return v_hit + (d_v / max(d_n, 1e-6)) * push

    h_parts: List[Part] = []
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        # 3 glowing cyan neural studs along each frontal-parietal ridge
        for k_i, (fu, ff) in enumerate(((0.76, 0.108), (0.88, 0.088), (0.97, 0.056))):
            c_st = _snap_head(a_mid + up * (fu * h_sp) + fwd * ff + left * (sgn * 0.026), 0.002)
            h_parts.append(rosette(f"gmi_{s}_stud_{tag}_{k_i}", c_st, up * 0.65 + fwd * 0.75, left, 0.0085, p_cyan, n=10, thick=0.007, rigid_joint="Head"))
        # Cybernetic violet-and-brass temple/ear transceiver module
        ear_c = _snap_head(a_mid + up * (0.48 * h_sp) + left * (sgn * 0.098) + bk * 0.008, 0.003)
        h_parts.append(blob(f"gmi_{s}_implant_{tag}", ear_c, (0.018, 0.034, 0.040), p_violet, n=12, rows=6, rigid_joint="Head"))
        h_parts.append(rosette(f"gmi_{s}_implant_jack_{tag}", ear_c + left * (sgn * 0.012), left * sgn, fwd, 0.011, p_cyan, n=10, thick=0.008, rigid_joint="Head"))

    items.append(_c(cid, f"gmi_{s}_geomancer_implants", "Glowing Cyan Cranial Neural Studs & Temple Implants", "head", h_parts, covers_hair=True, covers_face=False))

    # --- TORSO: Segmented Violet Archaeotech Breastplate + High Reactor Collar + Ice-Grey Sleeves + Obsidian Beads & Rope ---
    cui, fn_cui = pf.forged_cuirass(f"gmi_{s}_breastplate", p_violet, trim_paint=p_terra, style="ancient_hex", ease=0.024)
    slvs = lib.tapered_sleeves(f"gmi_{s}_ice_slv", p_sleeve, end="wrist", ease=0.024, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui, slvs)

    # High industrial violet-and-terracotta reactor collar (`role='band'`, clamped below TOP - 0.010)
    collar = lib.proud_collar_shawl(f"gmi_{s}_reactor_collar", 0.118, p_terra, [cui], drop=0.088, clearance=0.012)
    # 5-port violet shoulder pads over ice-grey sleeves
    pauldrons = pf.forged_pauldrons(f"gmi_{s}_port_pads", p_violet, trim_paint=p_obsidian if False else p_obs, lames=2, haute_piece=False, ease=0.028)
    # Diagonal leather survey-pouch baldric
    baldric = lib.proud_sash_baldric(f"gmi_{s}_survey_baldric", p_bag, [cui], width=0.056)
    pouch = blob(f"gmi_{s}_chest_pouch", np.array([-0.068, -0.145, core.CHEST + 0.010]), (0.036, 0.024, 0.046), p_bag, n=12, rows=6, role="band")
    pouch.no_conform = True
    # Terracotta waist sash
    belt = lib.proud_waist_belt(f"gmi_{s}_terra_sash", core.WAIST - 0.024, core.WAIST + 0.034, p_terra, [cui, baldric])

    # Oversized black obsidian capacitor prayer-beads with glowing cyan cores at neck AND front waist!
    bead_parts: List[Part] = []
    for k_b in range(5):
        ang = math.radians(-46.0 + 23.0 * k_b)
        bx = math.sin(ang) * 0.088
        by = -math.cos(ang) * 0.118 - 0.018
        bz = core.TOP - 0.038 - 0.012 * math.cos(ang * 1.4)
        b_pt = blob(f"gmi_{s}_neck_bead_{k_b}", np.array([bx, by, bz]), (0.018, 0.018, 0.018), p_obs, n=10, rows=5, role="band")
        b_pt.no_conform = True
        c_pt = rosette(f"gmi_{s}_neck_ring_{k_b}", np.array([bx, by - 0.015, bz]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.009, p_cyan, n=10, thick=0.006)
        c_pt.role = "band"
        c_pt.no_conform = True
        bead_parts.extend([b_pt, c_pt])

    fy_b = float(belt.P[:, :, 1].min())
    for k_w in range(5):
        ang = math.radians(-38.0 + 19.0 * k_w)
        wx = math.sin(ang) * 0.135
        wy = fy_b * math.cos(ang * 0.5) - 0.012
        wz = core.WAIST - 0.012
        wb = blob(f"gmi_{s}_waist_bead_{k_w}", np.array([wx, wy, wz]), (0.024, 0.024, 0.024), p_obs, n=12, rows=6, role="band")
        wb.no_conform = True
        wc = rosette(f"gmi_{s}_waist_ring_{k_w}", np.array([wx, wy - 0.020, wz]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.011, p_cyan, n=10, thick=0.007)
        wc.role = "band"
        wc.no_conform = True
        bead_parts.extend([wb, wc])

    # Thick knotted hemp survey rope loop coiled at right hip (stays above CROTCH - 0.04 on torso!)
    rx_b = float(belt.P[:, :, 0].min()) + 0.025
    rope_loop = lib.capped_tube(
        f"gmi_{s}_hemp_rope",
        [
            np.array([rx_b, fy_b + 0.015, core.WAIST + 0.005]),
            np.array([rx_b - 0.018, fy_b - 0.010, core.WAIST - 0.055]),
            np.array([rx_b + 0.015, fy_b - 0.012, core.WAIST - 0.048]),
        ],
        0.019, 0.016, p_rope, n=10,
    )
    rope_loop.role = "band"
    rope_loop.no_conform = True

    t_parts = [cui] + slvs + [collar] + pauldrons + [baldric, pouch, belt, rope_loop] + bead_parts
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.clip(tp.P[..., 2], core.CROTCH - 0.018, core.TOP - 0.009)
    torso_ent = _c(cid, f"gmi_{s}_geomancer_cuirass", "Iziz Chapter Violet Archaeotech Breastplate & Capacitor Beads", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Indigo Forearm Wraps + Red Carnelian Wrist Prayer-Beads ---
    items.append(_c(
        cid,
        f"gmi_{s}_geomancer_wraps",
        "Indigo Forearm Bracers & Red Prayer-Beads",
        "gloves",
        pf.full_gloves(f"gmi_{s}_geomancer_wraps", p_indigo, p_bag, finger_paint=p_sleeve, f0=0.45, knuckle_paint=p_rbead, ring_paint=p_brass),
    ))

    # --- LEGS & FEET: Bloused Indigo Breeches + Plated Violet Circuit Front Tasset + Shin-Greaves & Tabi/Waraji ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"gmi_{s}_geomancer_breeches",
        f"gmi_{s}_geomancer_greaves",
        p_indigo,
        p_sleeve,
        p_bag,
        paint_cuff=p_brass,
        bag=0.026,
        boot_top=0.44,
    )
    tassets = pf.forged_pteruges_skirt(
        f"gmi_{s}_violet_tasset",
        p_violet,
        p_indigo,
        metal_trim_paint=p_terra,
        z_bot=core.KNEE + 0.04,
        n_straps=8,
        with_tassets=True,
        tasset_paint=p_violet,
    )
    items.append(_c(cid, f"gmi_{s}_geomancer_breeches", "Bloused Indigo Breeches & Violet Circuit Tasset-Apron", "legs", tr_l + tassets, legged=True))
    items.append(_c(cid, f"gmi_{s}_geomancer_greaves", "Bronze-Studded Shin-Greaves & Tabi-Waraji Sandals", "feet", bt_f))

    # --- BACK: Dorsal Woven Straw Kasa Hat + Angled Purple-Hilt Blade Scabbard ---
    pad, oc = lib.dorsal_pack_pad(f"gmi_{s}_back", torso_ent, p_bag, w_pad=0.17, h_pad=0.19)
    kasa = rosette(f"gmi_{s}_dorsal_kasa", oc + np.array([0.02, 0.022, 0.02]), np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.185, p_kasa, n=22, thick=0.032, rigid_joint="Spine2")
    kasa.no_conform = True
    scab = lib.capped_tube(
        f"gmi_{s}_dorsal_blade",
        [
            oc + np.array([0.09, 0.018, -0.15]),
            oc + np.array([-0.06, 0.022, 0.14]),
            oc + np.array([-0.14, 0.025, 0.30]),
        ],
        0.022, 0.018, p_violet, n=10, rigid_joint="Spine2",
    )
    scab.no_conform = True
    items.append(_c(cid, f"gmi_{s}_geomancer_kasa_pack", "Dorsal Straw Kasa Hat & Lithomancer Field-Blade", "back", [pad, kasa, scab]))
    return items


# ===========================================================================================================
# 2. RIGO, IZIZ MERCENARY MUSKETEER (`pc_rigo_iziz_musketeer`)
# ===========================================================================================================

def build_rigo_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "izani"
    items: List[Dict[str, Any]] = []

    p_steel = P("izr_steel_helm", 0.04, fabric="metal.steel.brushed")
    p_brig = P(
        "izr_brig_olive", 0.05,
        bands=[B("bottom", 0.0, 0.24, "izr_gilt", "izr_gold_dragon", "izr_brig_olive", 0.30)],
        panels=[PN(0.06, 0.94, "izr_lamellar", "izr_gold_dragon", "izr_brig_olive", 0.22)],
        fabric="leather.calf.tooled",
    )
    p_gold = P("izr_gold_dragon", 0.04, fabric="metal.gold")
    p_white = P("izr_crisp_white", 0.05, fabric="cloth.linen.fine")
    p_teal = P("izr_cerulean", 0.06, fabric="cloth.silk")
    p_cape = P(
        "izr_cerulean", 0.06,
        bands=[B("bottom", 0.0, 0.24, "izr_sun", "izr_saffron_lining", "izr_cerulean", 0.34)],
        fabric="cloth.wool.fine",
    )
    p_plume = P("izr_crimson_plume", 0.06, fabric="cloth.silk.shot")
    p_boot = P("izr_tan_boot", 0.06, fabric="leather.boot")
    p_puttee = P("izr_puttee_dark", 0.08, fabric="cloth.canvas.oiled")
    p_jade = P("izr_jade_charm", 0.02, fabric="glass.moonglass.leaded")

    # --- HEAD: Brimmed Brushed-Steel Kettle-Morion + Finial Spike & Crimson Plume + Cerulean Lower-Face Scarf ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    h_parts: List[Part] = []
    h_parts.append(pf.forged_skull_bowl(f"izr_{s}_kettle_bowl", p_steel, f_brow=0.64, f_low=-0.04, high=1.14, ease=0.019))
    h_parts.append(brim(f"izr_{s}_kettle_brim", 0.64, 0.062, p_steel, ease=0.020, rows=5, n=42, droop=0.018))
    sp_top, _ = lib.anchor_on_part(h_parts[0], a_mid + up * 0.32, sink=0.004)
    h_parts.append(lib.capped_tube(f"izr_{s}_helm_spike", [sp_top, sp_top + up * 0.075], 0.018, 0.004, p_steel, n=10, rigid_joint="Head"))
    h_parts.append(fan(
        f"izr_{s}_red_plume",
        0.015, 0.18, 0.92, p_plume,
        rows=8, cols=13, tilt=0.52, back=0.08, curl=0.16,
        center=sp_top + up * 0.045,
        up_vec=bk * 0.75 + left * 0.45 + up * 0.45,
        side_vec=left * 0.75 - bk * 0.45,
        rigid_joint="Head",
    ))
    # Keep morion crisp & open without deformed conformed chin-rings (`no_conform=True` on all head parts)
    for hp in h_parts:
        hp.no_conform = True

    items.append(_c(cid, f"izr_{s}_rigo_morion", "Red-Plumed Steel Kettle-Morion", "head", h_parts, covers_hair=False, covers_face=False))

    # --- TORSO: Studded Olive-Brown Brigandine Cuirass + White Billowing Shirt Sleeves + Powder Bandolier & Cartridge Belt ---
    cui, fn_cui = pf.forged_cuirass(f"izr_{s}_brigandine", p_brig, trim_paint=p_gold, style="lorica", ease=0.023)
    slvs = lib.tapered_sleeves(f"izr_{s}_white_slv", p_white, end="wrist", ease=0.025, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui, slvs)

    # Smooth sculpted toroidal cerulean silk neck-kerchief (`no_conform=True`, generous clearance outside neck & cuirass rim)
    R_nk, C_nk = 7, 40
    Q_nk = np.zeros((R_nk, C_nk, 3), dtype=np.float64)
    angs_nk = np.linspace(0.0, 2.0 * math.pi, C_nk, endpoint=False)
    z_nk_top = core.TOP - 0.026
    z_nk_bot = core.SHOULDER - 0.018
    cui_pts = cui.P.reshape(-1, 3)
    for ri_n in range(R_nk):
        vf_n = ri_n / float(R_nk - 1)
        pz_n = z_nk_top + (z_nk_bot - z_nk_top) * vf_n
        c_sp_n = spine_at(min(pz_n, core.TOP - 0.014))
        roll_r = 0.009 * math.sin(vf_n * math.pi)
        for cj_n, an_n in enumerate(angs_nk):
            # Angled V-drape in front (`-Y` is chest front in MPFB coords!)
            front_w = max(0.0, -math.sin(an_n))
            pz_ang = pz_n - 0.032 * (vf_n ** 1.2) * (front_w ** 1.6)
            c_use = spine_at(min(pz_ang, core.TOP - 0.014))
            ux_n, uy_n = math.cos(an_n), math.sin(an_n)
            h_sk_n = core.first_hit(c_use, np.array([ux_n, uy_n, 0.0]), bvh=core.BVH_T) or 0.068
            r_need = float(h_sk_n) + 0.016 + roll_r + 0.018 * vf_n
            near_c = cui_pts[np.abs(cui_pts[:, 2] - pz_ang) <= 0.022]
            if len(near_c):
                dv_c = near_c[:, :2] - c_use[:2][None, :]
                proj_c = dv_c[:, 0] * ux_n + dv_c[:, 1] * uy_n
                lat_c = np.abs(-dv_c[:, 0] * uy_n + dv_c[:, 1] * ux_n)
                hit_c = proj_c[lat_c <= 0.025]
                if len(hit_c):
                    r_need = max(r_need, float(hit_c.max()) + 0.008 + 0.5 * roll_r)
            Q_nk[ri_n, cj_n] = [c_use[0] + ux_n * r_need, c_use[1] + uy_n * r_need, pz_ang]
    neck_kerchief = Part(f"izr_{s}_neck_kerchief", Q_nk, True, ["body"] * R_nk, p_teal, role="band")
    neck_kerchief.no_conform = True
    pauldrons = pf.forged_pauldrons(f"izr_{s}_brig_pads", p_brig, trim_paint=p_gold, lames=2, haute_piece=False, ease=0.026)
    bandolier = lib.proud_sash_baldric(f"izr_{s}_powder_bandolier", p_boot, [cui], width=0.050)
    belt = lib.proud_waist_belt(f"izr_{s}_cartridge_belt", core.WAIST - 0.024, core.WAIST + 0.032, p_boot, [cui, bandolier])

    # 3 black powder-flask spheres along chest bandolier + wooden cartridge tubes & jade charm on belt!
    # Each flask hangs on the sash: the sash's front point nearest the flask's place (x, height), the flask's
    # radius in front of it. A fixed depth (y = -0.152) left the middle flask 2 cm off the chest (outfit audit).
    acc_parts: List[Part] = []
    band_pts = bandolier.P.reshape(-1, 3)
    band_front = band_pts[band_pts[:, 1] < float(np.median(band_pts[:, 1]))]
    for k_p in range(3):
        u_p = -0.04 + 0.045 * k_p
        z_p = core.CHEST - 0.025 + 0.032 * k_p
        q_p = band_front[int(np.argmin((band_front[:, 0] - u_p) ** 2 + (band_front[:, 2] - z_p) ** 2))]
        fl = blob(f"izr_{s}_flask_{k_p}", np.array([q_p[0], q_p[1] - 0.016, q_p[2]]), (0.020, 0.020, 0.022), p_puttee, n=10, rows=5, role="band")
        fl.no_conform = True
        acc_parts.append(fl)

    fy_b = float(belt.P[:, :, 1].min())
    for k_c in range(7):
        ang = math.radians(-54.0 + 18.0 * k_c)
        cx = math.sin(ang) * 0.132
        cy = fy_b * math.cos(ang * 0.45) - 0.006
        tube_pt = lib.capped_tube(
            f"izr_{s}_cart_{k_c}",
            [np.array([cx, cy, core.WAIST + 0.024]), np.array([cx, cy, core.WAIST - 0.022])],
            0.0085, 0.0085, p_gold, n=8,
        )
        tube_pt.role = "band"
        tube_pt.no_conform = True
        acc_parts.append(tube_pt)

    jade = rosette(f"izr_{s}_jade_pendant", np.array([0.025, fy_b - 0.012, core.WAIST - 0.055]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.018, p_jade, n=12, thick=0.008)
    jade.role = "band"
    jade.no_conform = True
    acc_parts.append(jade)

    t_parts = [cui] + slvs + [neck_kerchief] + pauldrons + [bandolier, belt] + acc_parts
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.clip(tp.P[..., 2], core.CROTCH - 0.018, core.TOP - 0.009)
    torso_ent = _c(cid, f"izr_{s}_rigo_brigandine", "Studded Olive-Brown Iziz Musketeer Brigandine & Cartridge Rig", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Splinted Steel & Crimson-Lacquer Forearm Bracers ---
    items.append(_c(
        cid,
        f"izr_{s}_rigo_bracers",
        "Splinted Steel & Crimson-Lacquer Sharpshooter Bracers",
        "gloves",
        pf.forged_plate_gauntlets(f"izr_{s}_rigo_bracers", p_steel, p_puttee, finger_paint=p_plume, couter=False, f0=0.40),
    ))

    # --- LEGS & FEET: Long Split Gold-Dragon Brigandine Tasset-Skirts over White Pleated Skirt & Teal Breeches ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"izr_{s}_rigo_skirts",
        f"izr_{s}_rigo_boots",
        p_teal,
        p_boot,
        p_puttee,
        paint_cuff=p_boot,
        bag=0.020,
        boot_top=0.38,
    )
    skirts = pf.forged_pteruges_skirt(
        f"izr_{s}_brig_tassets",
        p_brig,
        p_white,
        metal_trim_paint=p_gold,
        z_bot=core.KNEE - 0.08,
        n_straps=10,
        with_tassets=True,
        tasset_paint=p_brig,
    )
    items.append(_c(cid, f"izr_{s}_rigo_skirts", "Dragon-Bordered Brigandine Tassets, White Underskirt & Teal Breeches", "legs", tr_l + skirts, legged=True))
    items.append(_c(cid, f"izr_{s}_rigo_boots", "Dark Wrapped Puttees & Buckled Tan Musketeer Boots", "feet", bt_f))

    # --- BACK: Bicolor Cerulean-Blue & Saffron-Gold Mercenary Cape ---
    items.append(_c(
        cid,
        f"izr_{s}_rigo_cape",
        "Cerulean-Blue & Saffron-Gold Lined Iziz Musketeer Cape",
        "back",
        lib.dorsal_cloth_cape(f"izr_{s}_rigo_cape", torso_ent, p_cape, z_hem=core.KNEE - 0.04),
    ))
    return items


# ===========================================================================================================
# 3. YONNI BEREAVED DYAD WARRIOR MAIDEN (`pc_yonni_twinless_maiden`)
# ===========================================================================================================

def build_yonni_maiden_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "yonni"
    items: List[Dict[str, Any]] = []

    p_gold = P(
        "yom_solar_gold", 0.04,
        bands=[B("bottom", 0.0, 0.24, "yom_brocade", "yom_pale_gold", "yom_solar_gold", 0.22)],
        panels=[PN(0.06, 0.94, "yom_brocade", "yom_pale_gold", "yom_solar_gold", 0.24)],
        fabric="metal.gold",
    )
    p_scale = P(
        "yom_solar_gold", 0.04,
        panels=[PN(0.05, 0.95, "yom_scale", "yom_pale_gold", "yom_solar_gold", 0.24)],
        fabric="armor.scale.squamata",
    )
    p_plum = P(
        "yom_amethyst_plum", 0.05,
        bands=[B("bottom", 0.0, 0.22, "yom_kilim", "yom_solar_gold", "yom_amethyst_plum", 0.26)],
        fabric="cloth.velvet",
    )
    p_ivory = P(
        "yom_ivory_silk", 0.05,
        bands=[B("bottom", 0.0, 0.18, "yom_brocade", "yom_solar_gold", "yom_ivory_silk", 0.22)],
        fabric="cloth.silk",
    )
    p_ruby = P("yom_carnelian", 0.02, fabric="glass.moonglass.leaded")
    p_brocade = P(
        "yom_dark_brocade", 0.05,
        panels=[PN(0.05, 0.95, "yom_brocade", "yom_solar_gold", "yom_dark_brocade", 0.34)],
        fabric="cloth.silk.shot",
    )

    # --- HEAD (#2, NO MASK!): Open-Face Pierced Golden Fenestrated Crescent-Arc Crown + Earrings (#3) ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    h_parts: List[Part] = []
    h_parts.append(crown_band(f"yom_{s}_diadem_band", p_gold, f0=0.58, f1=0.78, ease=0.017, flare=0.014, rows=6, n=38))
    rb_pt, _ = lib.anchor_on_part(h_parts[0], a_mid + up * (0.68 * h_sp) + fwd * 0.15, sink=0.001)
    h_parts.append(rosette(f"yom_{s}_brow_ruby", rb_pt + fwd * 0.005, fwd, left, 0.018, p_ruby, n=12, thick=0.010, rigid_joint="Head"))

    head_v = core.CO[core.CO[:, 2] >= float(core.NECK[2])]
    # Twin fenestrated crescent-arc sun halos arching above & curving down beside cheeks (open face!)
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        inner_arc = []
        outer_arc = []
        for k_a in range(9):
            t_a = k_a / 8.0
            ang = math.radians(8.0 + 132.0 * t_a)  # from near crown zenith (8 deg) sweeping down past temple (140 deg)!
            r_in = 0.118 + 0.016 * math.sin(math.pi * t_a)
            r_out = 0.182 + 0.024 * math.sin(math.pi * t_a) * (1.0 - 0.32 * t_a)
            cz_base = a_mid + up * (0.58 * h_sp) + fwd * 0.032
            dir_v = up * math.cos(ang) + left * (sgn * math.sin(ang)) + fwd * (0.12 * math.sin(math.pi * t_a))
            inner_arc.append(cz_base + dir_v * r_in)
            outer_arc.append(cz_base + dir_v * r_out)
        h_parts.append(_strip(f"yom_{s}_halo_in_{tag}", inner_arc, [0.014] * 9, fwd, p_gold, rigid_joint="Head"))
        h_parts.append(_strip(f"yom_{s}_halo_out_{tag}", outer_arc, [0.022, 0.024, 0.024, 0.022, 0.020, 0.018, 0.015, 0.011, 0.005], fwd, p_gold, rigid_joint="Head"))
        # 4 radial fenestration spokes bridging inner & outer crescent arcs (just like #2!)
        for idx_sp in (0, 2, 4, 6):
            h_parts.append(_strip(f"yom_{s}_spoke_{tag}_{idx_sp}", [inner_arc[idx_sp], outer_arc[idx_sp]], [0.013, 0.013], fwd, p_gold, rigid_joint="Head"))
        # struts from the diadem band (at the temples) and the crown of the head (near the top) up to the inner arc: without
        # them the halos stood 3 cm off the head with nothing holding them, the owner's review of 2026-12-14 "crown floats"
        for idx_st in (1, 4, 6):
            tip = inner_arc[idx_st]
            toward = tip - a_mid
            if idx_st == 1:
                root = head_v[int(np.argmin(np.linalg.norm(head_v - (a_mid + toward * 0.80)[None, :], axis=1)))].copy()
                root = root + (root - a_mid) / max(float(np.linalg.norm(root - a_mid)), 1e-6) * 0.004
            else:
                root, _ = lib.anchor_on_part(h_parts[0], tip - (tip - cz_base) / max(float(np.linalg.norm(tip - cz_base)), 1e-6) * 0.04, sink=0.002)
            h_parts.append(lib.capped_tube(f"yom_{s}_strut_{tag}_{idx_st}", [root, root * 0.5 + tip * 0.5, tip], 0.0045, 0.0040, p_gold, n=8, rigid_joint="Head"))
        # Dangling 3-drop golden disc earring (#3) snapped to earlobe!
        q_ear = a_mid + up * (0.34 * h_sp) + left * (sgn * 0.094) + fwd * 0.010
        ear_lobe = head_v[int(np.argmin(np.linalg.norm(head_v - q_ear[None, :], axis=1)))].copy()
        h_parts.append(rosette(f"yom_{s}_earring_{tag}", ear_lobe - up * 0.012, left * sgn, fwd, 0.015, p_gold, n=12, thick=0.006, rigid_joint="Head"))
        h_parts.append(lib.capped_tube(f"yom_{s}_eardrop_{tag}", [ear_lobe - up * 0.016, ear_lobe - up * 0.048], 0.004, 0.003, p_gold, n=6, rigid_joint="Head"))

    items.append(_c(cid, f"yom_{s}_maiden_crown", "Pierced Golden Fenestrated Crescent-Arc Dyad Crown", "head", h_parts, covers_hair=False, covers_face=False))

    # --- TORSO (#4 + #1): Embossed Gold Roundel Cuirass + Prominent Upturned Winged Gold Pauldrons + Twin's Keepsake Pouch ---
    cui, fn_cui = pf.forged_cuirass(f"yom_{s}_cuirass", p_gold, trim_paint=p_plum, style="musculata", ease=0.023, plackart=True)
    slvs = lib.tapered_sleeves(f"yom_{s}_scale_slv", p_scale, end="wrist", ease=0.016, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui, slvs)

    # Ivory-cream & plum crossed inner collar + prominent solar-gold roundel boss on sternum (#4)
    collar = lib.proud_collar_shawl(f"yom_{s}_ivory_collar", 0.092, p_ivory, [cui], drop=0.068, clearance=0.009)
    sternum_y = float(cui.P[:, :, 1].min()) - 0.004
    roundel = rosette(f"yom_{s}_chest_roundel", np.array([0.0, sternum_y, core.CHEST + 0.012]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.056, p_gold, n=18, thick=0.014)
    roundel.role = "band"
    roundel.no_conform = True
    ruby_heart = rosette(f"yom_{s}_roundel_ruby", np.array([0.0, sternum_y - 0.008, core.CHEST + 0.012]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.018, p_ruby, n=12, thick=0.010)
    ruby_heart.role = "band"
    ruby_heart.no_conform = True

    # PROMINENT upturned winged multi-lame repousse gold pauldrons (#4 & #1)!
    pauldrons = pf.forged_pauldrons(f"yom_{s}_winged_pauldrons", p_gold, trim_paint=p_plum, lames=5, haute_piece=True, ease=0.032, dr=0.0145)
    for pd_pt in pauldrons:
        if getattr(pd_pt, "P", None) is not None and pd_pt.P.ndim == 3:
            # Flare outer shoulder tips upward & outward into #1/#4's dramatic upturned golden shoulder wings!
            ax = np.abs(pd_pt.P[..., 0])
            x_sh = abs(float(J("LeftArm")[0]))
            flare_u = np.clip((ax - x_sh) / 0.11, 0.0, 1.0)
            pd_pt.P[..., 0] += np.sign(pd_pt.P[..., 0]) * (0.032 * flare_u)
            pd_pt.P[..., 2] = np.minimum(core.TOP - 0.010, pd_pt.P[..., 2] + 0.038 * (flare_u ** 1.4))

    belt = lib.proud_waist_belt(f"yom_{s}_plum_belt", core.WAIST - 0.022, core.WAIST + 0.028, p_plum, [cui])
    fy_b = float(belt.P[:, :, 1].min())
    clasp = rosette(f"yom_{s}_filigree_clasp", np.array([0.0, fy_b - 0.006, core.WAIST + 0.004]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.028, p_gold, n=4, thick=0.014)
    clasp.role = "band"
    clasp.no_conform = True

    # Fallen Twin's plum-and-gold keepsake pouch + mourning half-dyad gold medallion (#4)!
    pouch = blob(f"yom_{s}_twin_pouch", np.array([-0.088, fy_b - 0.012, core.WAIST - 0.072]), (0.036, 0.024, 0.048), p_plum, n=12, rows=6, role="band")
    pouch.no_conform = True
    med = rosette(f"yom_{s}_dyad_medallion", np.array([-0.042, fy_b - 0.012, core.WAIST - 0.068]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_gold, n=14, thick=0.008)
    med.role = "band"
    med.no_conform = True

    t_parts = [cui] + slvs + [collar, roundel, ruby_heart] + pauldrons + [belt, clasp, pouch, med]
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.clip(tp.P[..., 2], core.CROTCH - 0.018, core.TOP - 0.009)
    torso_ent = _c(cid, f"yom_{s}_maiden_cuirass", "Solar-Gold Roundel Cuirass & Prominent Winged Dyad Pauldrons", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Ornate Repousse Gold Vambraces & Articulated Finger-Gauntlets ---
    items.append(_c(
        cid,
        f"yom_{s}_maiden_gauntlets",
        "Repousse Solar-Gold Vambraces & Dyad Gauntlets",
        "gloves",
        pf.forged_plate_gauntlets(f"yom_{s}_maiden_gauntlets", p_gold, p_plum, finger_paint=p_gold, couter=True, f0=0.38),
    ))

    # --- LEGS & FEET: Layered Long Golden Scale-Tasset Aprons over Ivory-Cream & Plum Brocade Floor Skirt ---
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"yom_{s}_maiden_tassets",
        f"yom_{s}_maiden_sabatons",
        p_plum,
        p_plum,
        p_gold,
        paint_cuff=p_gold,
        bag=0.016,
        boot_top=0.42,
    )
    skirts = pf.forged_pteruges_skirt(
        f"yom_{s}_scale_aprons",
        p_scale,
        p_ivory,
        metal_trim_paint=p_gold,
        z_bot=core.ANKLE + 0.08,
        n_straps=12,
        with_tassets=True,
        tasset_paint=p_gold,
    )
    tassets_ent = _c(cid, f"yom_{s}_maiden_tassets", "Layered Solar-Gold Scale Tassets & Ivory-Plum Pleated Skirt", "legs", tr_l + skirts, legged=True)
    items.append(tassets_ent)
    items.append(_c(cid, f"yom_{s}_maiden_sabatons", "Laminar Gold Greaves & Amethyst-Plum War-Sabatons", "feet", bt_f))

    # --- BACK: Floor-Sweeping Gold-Brocade & Deep Amethyst-Plum Royal War-Cloak (#4 & #1) ---
    # Clear both `torso_ent` and `tassets_ent` via `natural_drape=True` with `cloth = None` (`KCharCape` sheet sim,
    # whose 4 mm backstop keeps the cloak outside her golden scale skirt while eliminating the 1.57 m cumulative flare).
    maiden_cape = lib.dorsal_cloth_cape(
        f"yom_{s}_maiden_cloak",
        torso_ent,
        p_brocade,
        z_hem=core.ANKLE + 0.04,
        under_ents=[tassets_ent],
        natural_drape=True,
    )
    maiden_cape[0].cloth = None
    items.append(_c(
        cid,
        f"yom_{s}_maiden_cloak",
        "Floor-Sweeping Solar-Gold & Amethyst-Plum Dyad War-Cloak",
        "back",
        maiden_cape,
    ))
    return items


# ===========================================================================================================
# 4. WAR MISTRESS OF ARKERUM (`war_mistress_of_arkerum`, Ruler NPC of Arkerum, `yonni`)
# ===========================================================================================================

def build_war_mistress_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "yonni"
    items: List[Dict[str, Any]] = []

    p_gold = P(
        "yoa_burnished_gold", 0.04,
        bands=[B("bottom", 0.0, 0.24, "yom_scale", "yoa_bright_gold", "yoa_burnished_gold", 0.20)],
        panels=[PN(0.06, 0.94, "yom_brocade", "yoa_bright_gold", "yoa_burnished_gold", 0.22)],
        fabric="metal.gold",
    )
    p_bright = P("yoa_bright_gold", 0.03, fabric="metal.gold")
    p_teal = P("yoa_slate_teal", 0.05, fabric="cloth.silk")
    p_feather = P("yoa_white_feather", 0.10, fabric="fur.sheepskin")
    p_cheek = P("yoa_cheek_slate", 0.03, fabric="ceramic.mask.porcelain")
    p_gem = P("yoa_nacre_gem", 0.02, fabric="shell.nacre")

    # --- HEAD: Twin-Spired & Swept-Winged 24k Gold Valkyrie War-Diadem + Blue-Grey Cheek Markings ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    head_v_a = core.CO[core.CO[:, 2] >= float(core.NECK[2])]
    h_parts: List[Part] = []
    h_parts.append(crown_band(f"yoa_{s}_valk_band", p_gold, f0=0.56, f1=0.78, ease=0.016, flare=0.014, rows=6, n=38))
    b_anc, _ = lib.anchor_on_part(h_parts[0], a_mid + up * (0.64 * h_sp) + fwd * 0.15, sink=0.002)
    brow_pk = [
        b_anc,
        b_anc + up * (0.22 * h_sp) + fwd * 0.006,
        b_anc + up * (0.42 * h_sp) - fwd * 0.004,
    ]
    h_parts.append(_strip(f"yoa_{s}_brow_spire", brow_pk, [0.038, 0.024, 0.006], fwd, p_bright, rigid_joint="Head"))
    h_parts.append(rosette(f"yoa_{s}_brow_nacre", b_anc + up * 0.012 + fwd * 0.006, fwd, left, 0.015, p_gem, n=12, thick=0.008, rigid_joint="Head"))

    # Swept golden temple wings + razor-tall twin vertical golden horns/spires + geometric cheek markings!
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        h_parts.append(wing(f"yoa_{s}_wing_{tag}", sgn, 0.145, 0.135, p_bright, rows=7, cols=10, rise=0.075, curl=0.04, f=0.62))
        sp_anc, _ = lib.anchor_on_part(h_parts[0], a_mid + up * (0.68 * h_sp) + left * (sgn * 0.10) + fwd * 0.05, sink=0.002)
        spire_pts = [
            sp_anc,
            sp_anc + up * (0.46 * h_sp) + left * (sgn * 0.018) - fwd * 0.015,
            sp_anc + up * (0.90 * h_sp) + left * (sgn * 0.032) - fwd * 0.038,
        ]
        h_parts.append(_strip(f"yoa_{s}_horn_spire_{tag}", spire_pts, [0.026, 0.016, 0.003], left * sgn, p_bright, rigid_joint="Head"))
        # Geometric slate-blue cheek-frame line marking snapped directly to outer cheek!
        chk_pts = []
        for q_c in (
            a_mid + up * (0.44 * h_sp) + left * (sgn * 0.072) + fwd * 0.088,
            a_mid + up * (0.24 * h_sp) + left * (sgn * 0.068) + fwd * 0.094,
            a_mid + up * (0.12 * h_sp) + left * (sgn * 0.048) + fwd * 0.105,
        ):
            vh = head_v_a[int(np.argmin(np.linalg.norm(head_v_a - q_c[None, :], axis=1)))].copy()
            chk_pts.append(vh + fwd * 0.002 + left * (sgn * 0.002))
        h_parts.append(_strip(f"yoa_{s}_cheek_mark_{tag}", chk_pts, [0.006, 0.006, 0.004], fwd + left * (sgn * 0.5), p_cheek, rigid_joint="Head", thick=0.0024))

    items.append(_c(cid, f"yoa_{s}_arkerum_diadem", "Twin-Spired Winged Gold Valkyrie Diadem of Arkerum", "head", h_parts, covers_hair=False, covers_face=False))

    # --- TORSO: Sculpted Burnished-Gold Plate Panoply + White-Feathered Winged Pauldrons + Slate-Teal Sash ---
    cui, fn_cui = pf.forged_cuirass(f"yoa_{s}_gold_cuirass", p_gold, trim_paint=p_bright, style="musculata", ease=0.022, keel=0.019, plackart=True)
    slvs = lib.tapered_sleeves(f"yoa_{s}_gold_slv", p_gold, end="wrist", ease=0.014, ease_end=0.0076)
    lib.pre_expand_trunk_for_sleeves(cui, slvs)

    gorget = pf.forged_gorget(f"yoa_{s}_gold_gorget", p_gold, p_bright, [cui], width=0.110, drop=0.082, v_point=True)
    chest_sash = lib.proud_sash_baldric(f"yoa_{s}_teal_chest_sash", p_teal, [cui], width=0.058)

    # White feather/fur shoulder trim underneath sharp horizontal winged gold pauldrons!
    fur_pads = pf.forged_pauldrons(f"yoa_{s}_white_plumage", p_feather, trim_paint=p_feather, lames=3, haute_piece=False, ease=0.026, dr=0.012)
    gold_wings = pf.forged_pauldrons(f"yoa_{s}_wing_pauldrons", p_gold, trim_paint=p_bright, lames=3, haute_piece=True, ease=0.036, dr=0.013)
    for gw in gold_wings:
        if getattr(gw, "P", None) is not None and gw.P.ndim == 3:
            ax = np.abs(gw.P[..., 0])
            x_sh = abs(float(J("LeftArm")[0]))
            fu = np.clip((ax - x_sh) / 0.11, 0.0, 1.0)
            gw.P[..., 0] += np.sign(gw.P[..., 0]) * (0.042 * fu)
            gw.P[..., 2] = np.minimum(core.TOP - 0.010, gw.P[..., 2] + 0.028 * fu)

    waist_sash = lib.proud_waist_belt(f"yoa_{s}_teal_waist_sash", core.WAIST - 0.022, core.WAIST + 0.028, p_teal, [cui, chest_sash])

    t_parts = [cui] + slvs + [gorget, chest_sash] + fur_pads + gold_wings + [waist_sash]
    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.clip(tp.P[..., 2], core.CROTCH - 0.018, core.TOP - 0.009)
    torso_ent = _c(cid, f"yoa_{s}_arkerum_cuirass", "Burnished-Gold Plate Cuirass & White-Feathered Wing Pauldrons", "torso", t_parts)
    items.append(torso_ent)

    # --- GLOVES: Sleek Pointed-Cuff Burnished-Gold Plate Gauntlets ---
    items.append(_c(
        cid,
        f"yoa_{s}_arkerum_gauntlets",
        "Pointed-Cuff Burnished-Gold Plate Gauntlets",
        "gloves",
        pf.forged_plate_gauntlets(f"yoa_{s}_arkerum_gauntlets", p_gold, p_bright, finger_paint=p_gold, couter=True, f0=0.38),
    ))

    # --- LEGS & FEET: Articulated Gold Plate Cuisses + Leaf Tassets & Slate-Teal Sash + Winged Gold Greaves & Sabatons ---
    tr_l, _ = lib.tucked_trousers_and_boots(
        f"yoa_{s}_arkerum_cuisses",
        f"yoa_{s}_tmp_boots",
        p_gold,
        p_gold,
        p_gold,
        bag=0.008,
    )
    leaf_tassets = pf.forged_pteruges_skirt(
        f"yoa_{s}_leaf_tassets",
        p_gold,
        p_teal,
        metal_trim_paint=p_bright,
        z_bot=core.KNEE + 0.05,
        n_straps=8,
        with_tassets=True,
        tasset_paint=p_gold,
    )
    items.append(_c(cid, f"yoa_{s}_arkerum_cuisses", "Articulated Gold Plate Cuisses, Leaf Tassets & Slate-Teal Sash", "legs", tr_l + leaf_tassets, legged=True))

    items.append(_c(
        cid,
        f"yoa_{s}_arkerum_sabatons",
        "Winged-Poleyn Burnished-Gold Plate Greaves & War-Sabatons",
        "feet",
        pf.forged_greaves_and_sabatons(f"yoa_{s}_arkerum_sabatons", p_gold, trim_paint=p_bright, boot_leather_paint=p_teal, poleyn=True, sabatons=True),
    ))

    # --- BACK: Mid-Calf Slate-Teal Silk War-Cape ---
    items.append(_c(
        cid,
        f"yoa_{s}_arkerum_cape",
        "Mid-Calf Slate-Teal Silk War-Mistress Cape",
        "back",
        lib.dorsal_cloth_cape(f"yoa_{s}_arkerum_cape", torso_ent, p_teal, z_hem=core.ANKLE + 0.14),
    ))
    return items


# ===========================================================================================================
# OUTFIT DICTIONARIES
# ===========================================================================================================

def geomancer_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"gmi_{s}_geomancer_implants",
        "torso": f"gmi_{s}_geomancer_cuirass",
        "gloves": f"gmi_{s}_geomancer_wraps",
        "legs": f"gmi_{s}_geomancer_breeches",
        "feet": f"gmi_{s}_geomancer_greaves",
        "back": f"gmi_{s}_geomancer_kasa_pack",
        "hold": {"R": "gmi_iziz_arc_staff"},
        "role": "important_npc",
        "ancestry": {"caucasian": 0.65, "asian": 0.35},
        "skin": ["#c99673"],
        "hair_colors": ["#c94118"],
        "eye_colors": ["#4fa3b8"],
        "sliders": {"build": 1.08, "shoulders": 0.78, "chest": 0.78, "belly": 0.55},
        "morph": {"muscle": 0.92, "weight": 0.86, "age": 0.72},
    }
    if s == "m":
        out["beard"] = "beard_s4_05_wavy_wedge"
    return out


def rigo_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"izr_{s}_rigo_morion",
        "torso": f"izr_{s}_rigo_brigandine",
        "gloves": f"izr_{s}_rigo_bracers",
        "legs": f"izr_{s}_rigo_skirts",
        "feet": f"izr_{s}_rigo_boots",
        "back": f"izr_{s}_rigo_cape",
        "hold": {"R": "msh_izani_aidol_voltigeur_musket"},
        "role": "pc",
        "ancestry": {"asian": 0.76, "caucasian": 0.24},
        "skin": ["#d6ab8b"],
        "hair": "hair_f4_06_thick_left_shoulder_plait" if s == "f" else "hair_s3_10_long_back_plait",
        "hair_colors": ["#1e1816"],
        "eye_colors": ["#3b281e"],
        "morph": {"muscle": 0.68, "weight": 0.46, "proportion": 0.54},
    }


def yonni_maiden_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"yom_{s}_maiden_crown",
        "torso": f"yom_{s}_maiden_cuirass",
        "gloves": f"yom_{s}_maiden_gauntlets",
        "legs": f"yom_{s}_maiden_tassets",
        "feet": f"yom_{s}_maiden_sabatons",
        "back": f"yom_{s}_maiden_cloak",
        "hold": {"R": "msh_yonni_curved_sabre"},
        "role": "pc",
        "ancestry": {"asian": 0.82, "caucasian": 0.18},
        "skin": ["#e0bfa6"],
        "hair": "hair_f4_06_thick_left_shoulder_plait" if s == "f" else "hair_ea_05_sleek_low_over_shoulder_plait",
        "hair_colors": ["#171416"],
        "eye_colors": ["#2e221d"],
        "morph": {"muscle": 0.78, "weight": 0.48, "proportion": 0.58},
    }


def war_mistress_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"yoa_{s}_arkerum_diadem",
        "torso": f"yoa_{s}_arkerum_cuirass",
        "gloves": f"yoa_{s}_arkerum_gauntlets",
        "legs": f"yoa_{s}_arkerum_cuisses",
        "feet": f"yoa_{s}_arkerum_sabatons",
        "back": f"yoa_{s}_arkerum_cape",
        "hold": {"R": "msh_yonni_crescent_spear", "L": "yoa_arkerum_eagle_kite_shield"},
        "role": "important_npc",
        "ancestry": {"asian": 0.45, "caucasian": 0.55},
        "skin": ["#e8ded8"],
        "hair": "hair_f3_01_high_coiled_top_bun" if s == "f" else "hair_s5_01_high_scholar_topknot",
        "hair_colors": ["#14151c"],
        "eye_colors": ["#d49e35"],
        "morph": {"muscle": 0.82, "weight": 0.46, "proportion": 0.62},
    }


def main() -> None:
    t0 = time.perf_counter()
    props_list = build_props()

    with lib.cultural_motif_scope(HERO_HEX, HERO_PATTERNS):
        set_body("mpfb_male")
        male_items = (
            build_geomancer_for_sex("m")
            + build_rigo_for_sex("m")
            + build_yonni_maiden_for_sex("m")
            + build_war_mistress_for_sex("m")
        )
        set_body("mpfb_female")
        female_items = (
            build_geomancer_for_sex("f")
            + build_rigo_for_sex("f")
            + build_yonni_maiden_for_sex("f")
            + build_war_mistress_for_sex("f")
        )

    tier_patches = [
        {
            "people_id": "geomancers",
            "tier_id": "iziz_chapter_geomancer",
            "share": 0.0,
            "label": "Master Geomancer of the Iziz Chapter · Telluric Rector",
            "male": geomancer_outfit("m"),
            "female": geomancer_outfit("f"),
        },
        {
            "people_id": "izani",
            "tier_id": "pc_rigo_iziz_musketeer",
            "share": 0.0,
            "label": "Rigo · Iziz Mercenary Musketeer (PC)",
            "male": rigo_outfit("m"),
            "female": rigo_outfit("f"),
        },
        {
            "people_id": "yonni",
            "tier_id": "pc_yonni_twinless_maiden",
            "share": 0.0,
            "label": "Zeni · Twinless Spear-Sister (PC)",
            "male": yonni_maiden_outfit("m"),
            "female": yonni_maiden_outfit("f"),
        },
        {
            "people_id": "yonni",
            "tier_id": "war_mistress_of_arkerum",
            "share": 0.0,
            "label": "War Mistress of Arkerum · Sovereign Archon of Matron's Coast",
            "male": war_mistress_outfit("m"),
            "female": war_mistress_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="yonni",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_iziz_yonni",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
