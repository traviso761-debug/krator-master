#!/usr/bin/env python3
"""Godot-Native Named NPC Builder: Iziz Guild Members / Expats in Xanadu (`03`, `09`, `18`, `12`).

Builds 4 bespoke M+F 1K PBR named-NPC wardrobes (`4 x 6 slots x 2 bodies = 48` `.glb`s)
registered under `xanadu_expats` (`share: 0.0`, `role: "important_npc"`):
  1. `xan_iziz_guild_alchemist_03`:
       Plum-and-gold brocade turban w/ turquoise brooch, brass-rimmed cyan-glow goggles,
       diamond-quilted saffron-orange shoulder capelet, ribbed metallic collar-tube feeding
       a cylindrical brass pressurized back-tank, plum-and-gold embroidered split long robe
       over teal-and-gold central apron & indigo under-skirt, cream forearm wraps w/ gold cuffs,
       twin glowing cyan belt lantern-vials (L) + assay satchel & copper gourd (R), strapped boots.
  2. `xan_iziz_guild_archivist_09`:
       Plum-and-gold brocade turban over long flowing white hair & patriarchal white beard,
       crimson-plum draped shawl-collar, dark slate-indigo & gold-filigree long robe w/
       saffron-orange crossed chest harness, bronze-gold shoulder pauldrons, plum-and-gold
       embroidered split coat panels, twin glowing cyan belt vials (R) + thick crimson-and-gold
       bound ledger book (L), twin angled brass-capped scroll tubes on back, fingerless scholar gloves.
  3. `xan_iziz_guild_enforcer_18`:
       Muscular bare-headed build w/ high dreadlock ponytail, dark beard & gold hoop earrings,
       sleeveless diamond-quilted saffron-orange gambeson vest, crimson-plum diagonal chest sash,
       heavy gold-and-turquoise layered pauldrons, long quilted saffron front tasset-apron flanked
       by plum-and-gold side panels, hanging brass-caged cyan orb-lantern (R) & twin vials (L),
       compact brass-and-cyan back canister pack, gold/turquoise vambraces, brass-strapped shin boots.
  4. `xan_iziz_guild_apprentice_12`:
       Youthful bare-headed build w/ spiky brown short locs & brass-rimmed cyan-glow goggles,
       crimson-plum cowl/scarf, ivory-and-gold shoulder mantles, plum-and-gold 3/4-sleeved
       tunic-coat w/ crossed leather chest straps, open coat tails over diamond-quilted saffron
       lower skirt, 4 glowing cyan belt lantern-vials (2L + 2R), rear belt vial-holster & compass
       satchel, dark-leather & brass bracers, tall bronze-and-teal-inlaid greave-boots.

Strict Non-Interference:
  - Uses `tier_patches` -> `out/z_heroes_xanadu_iziz_guild_manifest.json`
  - Zero edits to `core/charactermodels/` or existing manifests.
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
from garments.types.limbs import sleeves, trousers, full_gloves, armbands  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import turban  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402
from garments.types import armor  # noqa: E402
from sculpted_hero_kit import draped_turban, open_split_coat, pointed_tasset_apron  # noqa: E402


GUILD_HEX: Dict[str, str] = {
    "xig_plum_deep":      "#4c2244",  # Deep Imperial plum brocade
    "xig_plum_crimson":   "#78243c",  # Rich crimson-plum cowl, sash & coat trim
    "xig_saffron_quilt":  "#de8422",  # Puffy quilted marigold-saffron silk
    "xig_saffron_dark":   "#b46116",  # Deeper amber-saffron harness & shade
    "xig_indigo_slate":   "#2d334c",  # Dark slate-indigo under-robes & trousers
    "xig_teal_panel":     "#266f73",  # Deep peacock-teal central apron & greave inlay
    "xig_gold_antique":   "#cfa044",  # Antique gold filigree, pauldrons & buckles
    "xig_brass_warm":     "#b28034",  # Turned warm brass canisters, tubes & fittings
    "xig_steel_dark":     "#545a66",  # Dark burnished steel collar-pipe & gauntlet core
    "xig_cyan_glow":      "#5cf2e6",  # Luminous cyan-turquoise lantern-vials & goggles
    "xig_turq_gem":       "#39c4bc",  # Turquoise cabochon & enamel inlay
    "xig_ivory_bone":     "#e2d5be",  # Ivory shoulder mantles, forearm wraps & parchment
    "xig_leather_warm":   "#6b4024",  # Warm tooled saddle-brown leather belts & boots
    "xig_leather_dark":   "#3b2418",  # Dark brown scholar gloves & boot soles
    "xig_copper_gourd":   "#c46a2c",  # Burnished copper/amber gourd flask
}

GUILD_PATTERNS: Dict[str, str] = {
    "xig_khalat":    "xanadu/khalat-wheel-brocade",
    "xig_mosaic":    "xanadu/xanadu-mosaic-brocade",
    "xig_peacock":   "xanadu/peacock-band",
    "xig_lozenge":   "xanadu/lozenge",
    "xig_scroll":    "iziz/agbada-scroll-bazin",
    "xig_gilt":      "iziz/gilt",
    "xig_damascene": "xanadu/chahar-aina-damascened",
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
        culture="xanadu_expats",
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
    thick: float = 0.0040,
) -> Part:
    """Build a thickened double-sided 6-col closed ribbon/panel/sash strip."""
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    R_n = len(c_arr)
    Q = np.zeros((R_n, 6, 3), dtype=np.float64)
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


def _cyl_part(
    name: str,
    p0: Sequence[float],
    p1: Sequence[float],
    r0: float,
    r1: float,
    paint: Any,
    n: int = 14,
    rigid_joint: str | None = None,
) -> Part:
    """Wrapper around `lib.capped_tube` for clean rigid cylinders/canisters/vials."""
    p0a = np.asarray(p0, dtype=np.float64)
    p1a = np.asarray(p1, dtype=np.float64)
    pm = 0.5 * (p0a + p1a)
    pt = lib.capped_tube(name, [p0a, pm, p1a], r0, r1, paint, n=n, rigid_joint=rigid_joint)
    pt.no_conform = True
    return pt


def _box_slab(
    name: str,
    center: Sequence[float],
    axis_u: Sequence[float],
    axis_v: Sequence[float],
    axis_w: Sequence[float],
    hu: float,
    hv: float,
    hw: float,
    paint: Any,
    rigid_joint: str | None = None,
) -> Part:
    """Rigid 3D rectangular prism (ledger book, assay satchel, buckle block)."""
    c = np.asarray(center, dtype=np.float64)
    u = np.asarray(axis_u, dtype=np.float64)
    u /= max(float(np.linalg.norm(u)), 1e-8)
    v = np.asarray(axis_v, dtype=np.float64)
    v /= max(float(np.linalg.norm(v)), 1e-8)
    w = np.asarray(axis_w, dtype=np.float64)
    w /= max(float(np.linalg.norm(w)), 1e-8)
    Q = np.zeros((4, 8, 3), dtype=np.float64)
    # 4 rows along w: bottom cap, lower rim, upper rim, top cap
    rows_w = [(-hw, 0.08), (-hw, 1.0), (hw, 1.0), (hw, 0.08)]
    ring_uv = [
        (-1.0, -1.0), (0.0, -1.0), (1.0, -1.0), (1.0, 0.0),
        (1.0, 1.0), (0.0, 1.0), (-1.0, 1.0), (-1.0, 0.0),
    ]
    for ri, (zw, sc) in enumerate(rows_w):
        for ci, (su, sv) in enumerate(ring_uv):
            Q[ri, ci] = c + u * (su * hu * sc) + v * (sv * hv * sc) + w * zw
    pt = Part(name, Q, True, ["body"] * 4, paint, rigid_joint=rigid_joint, role="band")
    pt.no_conform = True
    return pt


def _belt_lantern_vial(
    prefix: str,
    top_pt: Sequence[float],
    length: float,
    radius: float,
    p_brass: Any,
    p_cyan: Any,
    rigid_joint: str = "Hips",
) -> List[Part]:
    """Build a hanging brass-capped glowing cyan glass lantern-vial."""
    t = np.asarray(top_pt, dtype=np.float64)
    cap_h = length * 0.22
    parts = [
        # Top brass hanger collar
        _cyl_part(f"{prefix}_cap_top", t, t - np.array([0.0, 0.0, cap_h]), radius * 0.65, radius * 1.12, p_brass, n=12, rigid_joint=rigid_joint),
        # Glowing cyan glass core
        _cyl_part(f"{prefix}_glass", t - np.array([0.0, 0.0, cap_h * 0.90]), t - np.array([0.0, 0.0, length - cap_h * 0.90]), radius * 0.95, radius * 0.95, p_cyan, n=14, rigid_joint=rigid_joint),
        # Bottom brass base cap
        _cyl_part(f"{prefix}_cap_bot", t - np.array([0.0, 0.0, length - cap_h]), t - np.array([0.0, 0.0, length]), radius * 1.12, radius * 0.72, p_brass, n=12, rigid_joint=rigid_joint),
    ]
    return parts


def _brass_cyan_goggles(
    prefix: str,
    p_brass: Any,
    p_cyan: Any,
    p_leather: Any,
) -> List[Part]:
    """Sculpted brass-rimmed glowing cyan-lensed goggles resting cleanly over eyes."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    eye_z = a_mid + up * (0.48 * h_sp) + fwd * 0.124
    parts: List[Part] = []
    # Dual brass rim bezels + glowing cyan lenses
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        ec = eye_z + left * (sgn * 0.032)
        parts.append(rosette(f"{prefix}_rim_{tag}", ec - fwd * 0.002, fwd, left, 0.022, p_brass, n=14, thick=0.012, rigid_joint="Head"))
        parts.append(rosette(f"{prefix}_lens_{tag}", ec + fwd * 0.005, fwd, left, 0.016, p_cyan, n=14, thick=0.008, rigid_joint="Head"))
    # Nose bridge bar
    parts.append(_cyl_part(f"{prefix}_bridge", eye_z - left * 0.016 + fwd * 0.003, eye_z + left * 0.016 + fwd * 0.003, 0.0045, 0.0045, p_brass, n=8, rigid_joint="Head"))
    # Leather strap wrapping temples
    strap_pts = []
    for k in range(13):
        ang = -0.35 * math.pi + (1.70 * math.pi) * (k / 12.0)
        # Wrap around sides & back of head snugly
        sx = math.cos(ang) * 0.084
        sy = math.sin(ang) * 0.094
        if sy < -0.02:
            continue
        strap_pts.append(a_mid + up * (0.50 * h_sp) + left * sx + bk * (sy - 0.008))
    if len(strap_pts) >= 3:
        parts.append(lib.capped_tube(f"{prefix}_strap", strap_pts, 0.006, 0.006, p_leather, n=8, rigid_joint="Head"))
    return parts


def _make_paints() -> Dict[str, Any]:
    """Shared Iziz-in-Xanadu guild 1K PBR paint palette."""
    return {
        "plum_robe": P(
            "xig_plum_deep", 0.05,
            bands=[B("bottom", 0.0, 0.26, "xig_scroll", "xig_gold_antique", "xig_plum_deep", 0.22)],
            fabric="cloth.brocade.damask",
        ),
        "plum_turban": P(
            "xig_plum_crimson", 0.05,
            bands=[B("bottom", 0.0, 0.28, "xig_peacock", "xig_gold_antique", "xig_plum_deep", 0.20)],
            fabric="cloth.silk.shot",
        ),
        "crimson_cowl": P(
            "xig_plum_crimson", 0.06,
            bands=[B("bottom", 0.0, 0.18, "xig_gilt", "xig_gold_antique", "xig_plum_crimson", 0.14)],
            fabric="cloth.silk.shot",
        ),
        "saffron_quilt": P(
            "xig_saffron_quilt", 0.05,
            fabric="cloth.quilted.diamond",
        ),
        "saffron_strap": P(
            "xig_saffron_dark", 0.05,
            bands=[B("bottom", 0.0, 0.28, "xig_gilt", "xig_gold_antique", "xig_saffron_dark", 0.18)],
            fabric="leather.calf.tooled",
        ),
        "indigo_robe": P(
            "xig_indigo_slate", 0.05,
            bands=[B("bottom", 0.0, 0.22, "xig_scroll", "xig_gold_antique", "xig_indigo_slate", 0.18)],
            panels=[PN(0.08, 0.92, "xig_lozenge", "xig_gold_antique", "xig_indigo_slate", 0.20)],
            fabric="cloth.silk",
        ),
        "indigo_trousers": P("xig_indigo_slate", 0.06, fabric="cloth.silk.slub"),
        "teal_apron": P(
            "xig_teal_panel", 0.05,
            bands=[B("bottom", 0.0, 0.24, "xig_peacock", "xig_gold_antique", "xig_teal_panel", 0.20)],
            panels=[PN(0.06, 0.94, "xig_scroll", "xig_gold_antique", "xig_teal_panel", 0.24)],
            fabric="cloth.brocade.damask",
        ),
        "gold": P(
            "xig_gold_antique", 0.04,
            panels=[PN(0.05, 0.95, "xig_damascene", "xig_brass_warm", "xig_gold_antique", 0.18)],
            fabric="metal.gold",
        ),
        "brass": P("xig_brass_warm", 0.04, fabric="metal.bronze.cast"),
        "steel": P("xig_steel_dark", 0.04, fabric="metal.steel.brushed"),
        "cyan_glow": P("xig_cyan_glow", 0.02, fabric="glass.moonglass"),
        "turq_gem": P("xig_turq_gem", 0.03, fabric="rock.turquoise.vein"),
        "ivory": P(
            "xig_ivory_bone", 0.05,
            bands=[B("bottom", 0.0, 0.20, "xig_gilt", "xig_gold_antique", "xig_ivory_bone", 0.14)],
            fabric="cloth.silk.slub",
        ),
        "leather": P(
            "xig_leather_warm", 0.06,
            bands=[B("bottom", 0.0, 0.24, "xig_gilt", "xig_gold_antique", "xig_leather_warm", 0.18)],
            fabric="leather.calf.tooled",
        ),
        "leather_dark": P("xig_leather_dark", 0.06, fabric="leather.polished"),
        "copper": P("xig_copper_gourd", 0.04, fabric="metal.bronze.cast"),
    }


def _waist_belt_parts(prefix: str, z_w: float, ease: float, pt: Dict[str, Any]) -> List[Part]:
    """Ornate leather-and-gold guild waist belt with central turquoise cabochon buckle."""
    parts: List[Part] = []
    belt = torso_tube(f"{prefix}_belt", z_w + 0.040, z_w - 0.040, ease=ease, paint=pt["leather"], n=44, rows=6)
    parts.append(belt)
    # Central turquoise-and-gold front buckle rosette
    c_sp = spine_at(z_w)
    r_front = float(np.min(belt.P[:, :, 1]))
    b_pt = np.array([float(c_sp[0]), r_front - 0.004, z_w], dtype=np.float64)
    parts.append(rosette(f"{prefix}_buckle_gold", b_pt, [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.034, pt["gold"], n=14, thick=0.012, rigid_joint="Hips"))
    parts.append(rosette(f"{prefix}_buckle_gem", b_pt + np.array([0.0, -0.008, 0.0]), [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.018, pt["turq_gem"], n=12, thick=0.008, rigid_joint="Hips"))
    return parts


def _split_front_apron_and_skirts(
    prefix: str,
    z_top: float,
    z_bot: float,
    ease: float,
    p_coat: Any,
    p_center: Any,
    split_gap: float = 0.055,
) -> List[Part]:
    """Long split-front guild coat skirt + ornate central hanging tabard/apron panel."""
    parts: List[Part] = []
    coat = torso_tube(f"{prefix}_skirt", z_top, z_bot, ease=ease, paint=p_coat, n=52, rows=16)
    # Gently flare skirt outward toward hem
    Rs, Cs = coat.P.shape[:2]
    for ri in range(Rs):
        u = ri / max(Rs - 1, 1)
        flare = 0.065 * (u ** 1.25)
        zr = float(coat.P[ri, :, 2].mean())
        csp = spine_at(min(max(zr, core.CROTCH), core.TOP))
        for ci in range(Cs):
            dx = float(coat.P[ri, ci, 0]) - float(csp[0])
            dy = float(coat.P[ri, ci, 1]) - float(csp[1])
            rad = max(math.hypot(dx, dy), 1e-5)
            coat.P[ri, ci, 0] += (dx / rad) * flare
            coat.P[ri, ci, 1] += (dy / rad) * flare
    parts.append(coat)

    # Central hanging embroidered front panel (cleanly forward of skirt, zero z-clip!)
    c_sp = spine_at(z_top)
    y_front = float(np.min(coat.P[0, :, 1])) - 0.022
    y_bot = float(np.min(coat.P[-1, :, 1])) - 0.026
    pts = [
        [float(c_sp[0]), y_front, z_top - 0.01],
        [float(c_sp[0]), y_front - 0.018, z_top * 0.65 + z_bot * 0.35],
        [float(c_sp[0]), y_bot - 0.012, z_top * 0.30 + z_bot * 0.70],
        [float(c_sp[0]), y_bot - 0.008, z_bot + 0.02],
    ]
    parts.append(_ribbon_strip(
        f"{prefix}_center_apron",
        pts,
        [split_gap * 2.2, split_gap * 2.5, split_gap * 2.8, split_gap * 2.4],
        [0.0, -1.0, 0.0],
        p_center,
        thick=0.006,
    ))
    return parts


# ===========================================================================================================
# 1. NPC #03 — IZIZ GUILD ALCHEMICAL FACTOR (`xan_iziz_guild_alchemist_03`)
# ===========================================================================================================

def build_npc03_for_sex(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"xig03_{s}"

    # --- HEAD: Plush rounded Mughal/Persian draped brocade turban + brass-rimmed cyan goggles ---
    hd = draped_turban(f"{pref}_turban", pt["plum_turban"], pt["plum_robe"], pt["gold"], pt["turq_gem"], width_scale=1.08, height_scale=1.14)
    hd.extend(_brass_cyan_goggles(f"{pref}_gog", pt["brass"], pt["cyan_glow"], pt["leather_dark"]))
    items.append(_c(f"{pref}_head", "Iziz Guild Alchemist Draped Turban & Cyan Goggles (#03)", "head", hd, covers_hair=True, covers_face=False))

    # --- TORSO: Quilted saffron shoulder capelet + ribbed metallic collar-tube + open parted plum-gold robe + teal apron + belt vials ---
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_ankle = core.ANKLE + 0.12
    tp: List[Part] = []

    # Under-robe torso + genuine OPEN-FRONT parted plum-gold robe + pointed teal central apron
    tp.append(torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.024, paint=pt["plum_robe"], n=48, rows=16))
    tp.append(open_split_coat(f"{pref}_coat", z_w + 0.01, z_ankle, ease=0.024, p_coat=pt["plum_robe"], front_gap_rad=0.46, flare_bot=0.110))
    tp.append(pointed_tasset_apron(f"{pref}_apron", z_w + 0.005, z_ankle + 0.03, y_offset=0.168, width_top=0.125, width_mid=0.155, paint=pt["teal_apron"]))

    # Puffy diamond-quilted saffron-orange shoulder capelet/mantle
    cape_z0 = z_top - 0.005
    cape_z1 = z_top - 0.255
    cape = torso_tube(f"{pref}_saffron_capelet", cape_z0, cape_z1, ease=0.044, paint=pt["saffron_quilt"], n=48, rows=12)
    Rc, Cc = cape.P.shape[:2]
    for ri in range(Rc):
        u = ri / max(Rc - 1, 1)
        puff = 0.022 * math.sin(math.pi * u) + 0.042 * (u ** 1.1)
        zr = float(cape.P[ri, :, 2].mean())
        csp = spine_at(min(zr, core.TOP))
        for ci in range(Cc):
            dx = float(cape.P[ri, ci, 0]) - float(csp[0])
            dy = float(cape.P[ri, ci, 1]) - float(csp[1])
            rad = max(math.hypot(dx, dy), 1e-5)
            cape.P[ri, ci, 0] += (dx / rad) * puff
            cape.P[ri, ci, 1] += (dy / rad) * puff * 0.72
    tp.append(cape)

    # Full sleeves in plum brocade meeting forearm wraps cleanly
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.022, pt["plum_robe"], ease_end=0.018, rows=12, n=20))

    # Thick ribbed metallic collar-tube curving around front of neck toward back tank
    c_neck = spine_at(z_top)
    tube_pts = []
    for k in range(15):
        ang = -0.15 * math.pi + (1.30 * math.pi) * (k / 14.0)
        tx = float(c_neck[0]) + math.cos(ang) * 0.118
        ty = float(c_neck[1]) - math.sin(ang) * 0.112
        tz = z_top - 0.032 - 0.035 * math.sin(ang)
        tube_pts.append([tx, ty, tz])
    tp.append(lib.capped_tube(f"{pref}_collar_tube", tube_pts, 0.020, 0.020, pt["steel"], n=12, rigid_joint="Spine2"))

    # Belt + buckle
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.034, pt))

    # Twin glowing cyan lantern-vials on left hip (+X)
    c_hip = spine_at(z_w)
    tp.extend(_belt_lantern_vial(f"{pref}_vial_L1", [float(c_hip[0]) + 0.165, float(c_hip[1]) - 0.065, z_w - 0.035], 0.145, 0.026, pt["brass"], pt["cyan_glow"]))
    tp.extend(_belt_lantern_vial(f"{pref}_vial_L2", [float(c_hip[0]) + 0.198, float(c_hip[1]) - 0.015, z_w - 0.040], 0.135, 0.024, pt["brass"], pt["cyan_glow"]))

    # Leather assay satchel & amber-copper gourd flask on right hip (-X)
    tp.append(_box_slab(
        f"{pref}_satchel_R",
        [float(c_hip[0]) - 0.185, float(c_hip[1]) - 0.015, z_w - 0.095],
        [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], [-1.0, 0.0, 0.0],
        0.055, 0.072, 0.026, pt["leather"], rigid_joint="Hips",
    ))
    tp.append(_cyl_part(
        f"{pref}_gourd_R",
        [float(c_hip[0]) - 0.140, float(c_hip[1]) - 0.095, z_w - 0.045],
        [float(c_hip[0]) - 0.148, float(c_hip[1]) - 0.105, z_w - 0.165],
        0.014, 0.034, pt["copper"], n=12, rigid_joint="Hips",
    ))
    items.append(_c(f"{pref}_torso", "Iziz Guild Alchemist Quilted Capelet & Robe (#03)", "torso", tp))

    # --- GLOVES: Cream forearm wraps w/ gold cuffs + leather work gloves ---
    gl = list(full_gloves(f"{pref}_glv", pt["ivory"], pt["leather_dark"], f0=0.52, ease=0.015, ring_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", "Iziz Guild Alchemist Wrapped Cuffs & Gloves (#03)", "gloves", gl))

    # --- LEGS: Dark indigo-slate under-trousers ---
    lg = list(trousers(f"{pref}_legs", pt["indigo_trousers"], ease=0.020, bag=0.028))
    items.append(_c(f"{pref}_legs", "Iziz Guild Indigo Under-Trousers (#03)", "legs", lg, legged=True))

    # --- FEET: Strapped brown leather & brass-buckled ankle boots ---
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather"], top=0.32, wraps=2, wrap_paint=pt["gold"], cuff_paint=pt["brass"]))
    items.append(_c(f"{pref}_feet", "Iziz Guild Strapped Leather Boots (#03)", "feet", ft, legged=True))

    # --- BACK: Cylindrical brass pressurized backpack canister w/ hoop bands & copper feed pipes ---
    c_bk = spine_at(core.CHEST)
    bk_x, bk_y, bk_z = float(c_bk[0]), float(c_bk[1]) + 0.195, float(c_bk[2])
    bp: List[Part] = [
        # Main vertical brass cylinder tank
        _cyl_part(f"{pref}_tank_body", [bk_x, bk_y, bk_z + 0.18], [bk_x, bk_y, bk_z - 0.18], 0.088, 0.088, pt["brass"], n=20, rigid_joint="Spine2"),
        # Top & bottom dome caps
        _cyl_part(f"{pref}_tank_top", [bk_x, bk_y, bk_z + 0.225], [bk_x, bk_y, bk_z + 0.175], 0.042, 0.090, pt["gold"], n=16, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_tank_bot", [bk_x, bk_y, bk_z - 0.175], [bk_x, bk_y, bk_z - 0.220], 0.090, 0.045, pt["gold"], n=16, rigid_joint="Spine2"),
        # Two raised dark-steel pressure bands
        _cyl_part(f"{pref}_tank_band1", [bk_x, bk_y, bk_z + 0.095], [bk_x, bk_y, bk_z + 0.065], 0.095, 0.095, pt["steel"], n=20, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_tank_band2", [bk_x, bk_y, bk_z - 0.065], [bk_x, bk_y, bk_z - 0.095], 0.095, 0.095, pt["steel"], n=20, rigid_joint="Spine2"),
        # Glowing cyan sight-glass gauge on rear of tank
        _cyl_part(f"{pref}_tank_gauge", [bk_x, bk_y + 0.086, bk_z + 0.05], [bk_x, bk_y + 0.086, bk_z - 0.05], 0.016, 0.016, pt["cyan_glow"], n=10, rigid_joint="Spine2"),
        # Overhead curved brass feed-pipe into left shoulder
        lib.capped_tube(
            f"{pref}_tank_pipe",
            [[bk_x + 0.03, bk_y, bk_z + 0.21], [bk_x + 0.09, bk_y - 0.04, bk_z + 0.24], [bk_x + 0.12, bk_y - 0.14, bk_z + 0.15]],
            0.015, 0.015, pt["brass"], n=10, rigid_joint="Spine2",
        ),
    ]
    items.append(_c(f"{pref}_back", "Iziz Guild Pressurized Brass Back-Tank (#03)", "back", bp))
    return items


# ===========================================================================================================
# 2. NPC #09 — IZIZ GUILD MASTER ARCHIVIST (`xan_iziz_guild_archivist_09`)
# ===========================================================================================================

def build_npc09_for_sex(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"xig09_{s}"

    # --- HEAD: Plush rounded Mughal/Persian draped brocade turban (`covers_hair=False` so white hair flows!) ---
    hd = draped_turban(f"{pref}_turban", pt["plum_turban"], pt["crimson_cowl"], pt["gold"], pt["turq_gem"], width_scale=1.10, height_scale=1.14)
    items.append(_c(f"{pref}_head", "Iziz Guild Archivist Draped Brocade Turban (#09)", "head", hd, covers_hair=False, covers_face=False))

    # --- TORSO: Crimson cowl + indigo-gold long robe + saffron crossed chest harness + pauldrons + ledger + vials ---
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_ankle = core.ANKLE + 0.10
    tp: List[Part] = []

    # Indigo-slate & gold-filigree under-robe + genuine OPEN-FRONT parted crimson-plum elder coat
    tp.append(torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.024, paint=pt["indigo_robe"], n=48, rows=16))
    tp.append(open_split_coat(f"{pref}_coat", z_w + 0.01, z_ankle, ease=0.026, p_coat=pt["plum_robe"], front_gap_rad=0.52, flare_bot=0.120))
    tp.append(pointed_tasset_apron(f"{pref}_under_panel", z_w + 0.005, z_ankle + 0.04, y_offset=0.160, width_top=0.150, width_mid=0.185, paint=pt["indigo_robe"]))

    # Crimson-plum draped cowl/shawl collar
    tp.append(collar_disc(f"{pref}_cowl", 0.135, pt["crimson_cowl"], drop=0.085, rows=7, n=40))

    # Saffron-orange crossed chest harness straps
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        s_pts = [
            [float(c_ch[0]) + sgn * 0.135, float(c_ch[1]) - 0.105, z_top - 0.03],
            [float(c_ch[0]) + sgn * 0.020, float(c_ch[1]) - 0.155, core.CHEST - 0.02],
            [float(c_w[0]) - sgn * 0.115, float(c_w[1]) - 0.135, z_w + 0.03],
        ]
        tp.append(_ribbon_strip(f"{pref}_harness_{tag}", s_pts, [0.044, 0.048, 0.044], [0.0, -1.0, 0.0], pt["saffron_strap"], thick=0.007))

    # Sculpted bronze-gold shoulder pauldrons + full flared indigo sleeves
    for side in (L, R):
        tp.append(armor.pauldron(f"{pref}_pld_{side}", side, pt["gold"], reach=0.34, ease=0.026, flare_end=1.08))
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.026, pt["indigo_robe"], ease_end=0.024, rows=12, n=20))

    # Belt + buckle
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.035, pt))

    # Twin glowing cyan lantern-vials on RIGHT hip (-X)
    c_hip = spine_at(z_w)
    tp.extend(_belt_lantern_vial(f"{pref}_vial_R1", [float(c_hip[0]) - 0.165, float(c_hip[1]) - 0.065, z_w - 0.035], 0.145, 0.025, pt["brass"], pt["cyan_glow"]))
    tp.extend(_belt_lantern_vial(f"{pref}_vial_R2", [float(c_hip[0]) - 0.198, float(c_hip[1]) - 0.015, z_w - 0.040], 0.135, 0.023, pt["brass"], pt["cyan_glow"]))

    # Thick crimson-and-gold bound ledger/grimoire book on LEFT hip (+X)
    book_c = np.array([float(c_hip[0]) + 0.185, float(c_hip[1]) - 0.055, z_w - 0.115], dtype=np.float64)
    tp.append(_box_slab(f"{pref}_ledger_cover", book_c, [0.35, 0.94, 0.0], [0.0, 0.0, 1.0], [0.94, -0.35, 0.0], 0.072, 0.095, 0.028, pt["crimson_cowl"], rigid_joint="Hips"))
    tp.append(_box_slab(f"{pref}_ledger_pages", book_c + np.array([0.002, -0.008, 0.0]), [0.35, 0.94, 0.0], [0.0, 0.0, 1.0], [0.94, -0.35, 0.0], 0.064, 0.088, 0.022, pt["ivory"], rigid_joint="Hips"))
    tp.append(rosette(f"{pref}_ledger_clasp", book_c + np.array([0.032, -0.012, 0.0]), [0.94, -0.35, 0.0], [0.0, 0.0, 1.0], 0.022, pt["gold"], n=10, thick=0.008, rigid_joint="Hips"))
    items.append(_c(f"{pref}_torso", "Iziz Guild Archivist Robe, Harness & Ledger (#09)", "torso", tp))

    # --- GLOVES: Dark leather scholar gloves w/ ivory under-cuffs & engraved brass rings ---
    gl = list(full_gloves(f"{pref}_glv", pt["ivory"], pt["leather_dark"], f0=0.60, ease=0.016, ring_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", "Iziz Guild Archivist Brass-Cuffed Gloves (#09)", "gloves", gl))

    # --- LEGS: Dark indigo-slate under-trousers ---
    lg = list(trousers(f"{pref}_legs", pt["indigo_trousers"], ease=0.020, bag=0.026))
    items.append(_c(f"{pref}_legs", "Iziz Guild Indigo Under-Trousers (#09)", "legs", lg, legged=True))

    # --- FEET: Dark strapped leather boots ---
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather_dark"], top=0.30, wraps=2, wrap_paint=pt["brass"], cuff_paint=pt["gold"]))
    items.append(_c(f"{pref}_feet", "Iziz Guild Strapped Scholar Boots (#09)", "feet", ft, legged=True))

    # --- BACK: Twin angled brass-capped leather scroll/map cylinders w/ protruding parchment ---
    c_bk = spine_at(core.CHEST)
    bx, by, bz = float(c_bk[0]), float(c_bk[1]) + 0.175, float(c_bk[2])
    bp: List[Part] = []
    # Two angled cylindrical scroll cases sticking up past the right shoulder (-X) & center-back
    scroll_specs = [
        ("sc1", [bx - 0.13, by + 0.01, bz - 0.16], [bx - 0.25, by + 0.03, bz + 0.26], 0.044),
        ("sc2", [bx - 0.05, by + 0.03, bz - 0.18], [bx - 0.14, by + 0.06, bz + 0.22], 0.040),
    ]
    for tag, p0, p1, rad in scroll_specs:
        p0a = np.asarray(p0, dtype=np.float64)
        p1a = np.asarray(p1, dtype=np.float64)
        d = p1a - p0a
        bp.append(_cyl_part(f"{pref}_{tag}_case", p0a, p0a + d * 0.72, rad, rad, pt["leather"], n=16, rigid_joint="Spine2"))
        bp.append(_cyl_part(f"{pref}_{tag}_band1", p0a + d * 0.18, p0a + d * 0.28, rad * 1.12, rad * 1.12, pt["gold"], n=16, rigid_joint="Spine2"))
        bp.append(_cyl_part(f"{pref}_{tag}_band2", p0a + d * 0.62, p0a + d * 0.72, rad * 1.12, rad * 1.12, pt["gold"], n=16, rigid_joint="Spine2"))
        bp.append(_cyl_part(f"{pref}_{tag}_parch", p0a + d * 0.68, p1a, rad * 0.86, rad * 0.88, pt["ivory"], n=14, rigid_joint="Spine2"))
    items.append(_c(f"{pref}_back", "Iziz Guild Twin Angled Scroll Cylinders (#09)", "back", bp))
    return items


# ===========================================================================================================
# 3. NPC #18 — IZIZ GUILD HEAVY ENFORCER (`xan_iziz_guild_enforcer_18`)
# ===========================================================================================================

def build_npc18_for_sex(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"xig18_{s}"

    # --- HEAD: Bare-headed (`covers_hair=False`) with subtle gold hoop earrings ---
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = []
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        ear_c = a_mid + up * (0.34 * h_sp) + left * (sgn * 0.088) - bk * 0.005
        hd.append(rosette(f"{pref}_earring_{tag}", ear_c, left * sgn, up, 0.012, pt["gold"], n=10, thick=0.004, rigid_joint="Head"))
    items.append(_c(f"{pref}_head", "Iziz Guild Enforcer Gold Ear-Rings (#18)", "head", hd, covers_hair=False, covers_face=False))

    # --- TORSO: Sleeveless quilted saffron gambeson + crimson sash + heavy gold/turquoise pauldrons + quilted front tasset + orb-lantern ---
    z_top = core.TOP - 0.015
    z_w = core.WAIST
    z_knee = core.KNEE + 0.04
    tp: List[Part] = []

    # Sleeveless puffy diamond-quilted saffron gambeson vest (generous ease for zero RED skin poke-through)
    tp.append(torso_tube(f"{pref}_gambeson", z_top, z_w - 0.03, ease=0.036, paint=pt["saffron_quilt"], n=48, rows=16))

    # Crimson-plum diagonal chest sash (left shoulder to right hip)
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    sash_pts = [
        [float(c_ch[0]) + 0.145, float(c_ch[1]) - 0.110, z_top - 0.015],
        [float(c_ch[0]) + 0.015, float(c_ch[1]) - 0.168, core.CHEST + 0.015],
        [float(c_w[0]) - 0.140, float(c_w[1]) - 0.145, z_w + 0.025],
    ]
    tp.append(_ribbon_strip(f"{pref}_sash", sash_pts, [0.082, 0.092, 0.078], [0.0, -1.0, 0.0], pt["crimson_cowl"], thick=0.009))

    # Heavy asymmetric gold-and-turquoise-inlaid shoulder pauldrons (larger right pauldron, steel+gold left cap)
    tp.append(armor.pauldron(f"{pref}_pld_R", R, pt["gold"], reach=0.46, ease=0.034, flare_end=1.18))
    tp.append(armor.pauldron(f"{pref}_pld_L", L, pt["steel"], reach=0.28, ease=0.022, flare_end=1.02))
    # Turquoise gem boss on the big right pauldron
    j_rs = J("RightShoulder")
    tp.append(rosette(f"{pref}_pld_gem_R", [float(j_rs[0]) - 0.135, float(j_rs[1]) - 0.015, float(j_rs[2]) + 0.025], [-1.0, 0.0, 0.15], [0.0, 1.0, 0.0], 0.030, pt["turq_gem"], n=12, thick=0.012, rigid_joint="RightArm"))

    # Belt + heavy gold-turquoise buckle
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.036, pt))

    # Wide pointed diamond-quilted saffron front tasset + open-front burgundy hip lappets (revealing baggy trousers!)
    tp.append(open_split_coat(f"{pref}_hip_lappets", z_w + 0.005, z_knee + 0.04, ease=0.028, p_coat=pt["plum_robe"], front_gap_rad=0.68, flare_bot=0.085))
    tp.append(pointed_tasset_apron(f"{pref}_saffron_tasset", z_w + 0.005, z_knee - 0.02, y_offset=0.172, width_top=0.175, width_mid=0.220, paint=pt["saffron_quilt"], thick=0.012))

    # Hanging brass-caged glowing cyan orb-lantern on RIGHT hip (-X) + twin small vials on LEFT hip (+X)
    c_hip = spine_at(z_w)
    orb_c = np.array([float(c_hip[0]) - 0.185, float(c_hip[1]) - 0.060, z_w - 0.115], dtype=np.float64)
    tp.append(_cyl_part(f"{pref}_orb_cap", orb_c + [0, 0, 0.065], orb_c + [0, 0, 0.032], 0.022, 0.044, pt["gold"], n=12, rigid_joint="Hips"))
    tp.append(_cyl_part(f"{pref}_orb_glow", orb_c + [0, 0, 0.035], orb_c - [0, 0, 0.035], 0.042, 0.042, pt["cyan_glow"], n=14, rigid_joint="Hips"))
    tp.append(_cyl_part(f"{pref}_orb_bot", orb_c - [0, 0, 0.032], orb_c - [0, 0, 0.062], 0.044, 0.020, pt["gold"], n=12, rigid_joint="Hips"))
    tp.extend(_belt_lantern_vial(f"{pref}_vial_L1", [float(c_hip[0]) + 0.178, float(c_hip[1]) - 0.055, z_w - 0.035], 0.115, 0.020, pt["brass"], pt["cyan_glow"]))
    tp.extend(_belt_lantern_vial(f"{pref}_vial_L2", [float(c_hip[0]) + 0.205, float(c_hip[1]) - 0.010, z_w - 0.040], 0.110, 0.019, pt["brass"], pt["cyan_glow"]))

    items.append(_c(f"{pref}_torso", "Iziz Guild Enforcer Quilted Gambeson & Pauldrons (#18)", "torso", tp))

    # --- GLOVES: Heavy gold, turquoise-enamel & steel vambraces + gauntlets ---
    gl = list(full_gloves(f"{pref}_glv", pt["gold"], pt["leather_dark"], f0=0.48, ease=0.022, knuckle_paint=pt["steel"], ring_paint=pt["turq_gem"]))
    items.append(_c(f"{pref}_gloves", "Iziz Guild Enforcer Gold & Turquoise Vambraces (#18)", "gloves", gl))

    # --- LEGS: Baggy dark indigo-slate trousers ---
    lg = list(trousers(f"{pref}_legs", pt["indigo_trousers"], ease=0.030, bag=0.045))
    items.append(_c(f"{pref}_legs", "Iziz Guild Enforcer Baggy Trousers (#18)", "legs", lg, legged=True))

    # --- FEET: Heavy brass-strapped leather shin-guard boots ---
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather"], top=0.44, wraps=3, wrap_paint=pt["gold"], cuff_paint=pt["brass"]))
    items.append(_c(f"{pref}_feet", "Iziz Guild Enforcer Heavy Shin-Guard Boots (#18)", "feet", ft, legged=True))

    # --- BACK: Compact brass-and-cyan cylindrical lantern/fuel canister pack ---
    c_bk = spine_at(core.CHEST - 0.04)
    bx, by, bz = float(c_bk[0]), float(c_bk[1]) + 0.185, float(c_bk[2])
    bp: List[Part] = [
        _cyl_part(f"{pref}_can_top", [bx, by, bz + 0.15], [bx, by, bz + 0.02], 0.068, 0.072, pt["brass"], n=18, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_can_glow", [bx, by, bz + 0.02], [bx, by, bz - 0.12], 0.066, 0.066, pt["cyan_glow"], n=18, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_can_bot", [bx, by, bz - 0.12], [bx, by, bz - 0.17], 0.074, 0.058, pt["gold"], n=18, rigid_joint="Spine2"),
    ]
    items.append(_c(f"{pref}_back", "Iziz Guild Enforcer Cyan-Core Back Canister (#18)", "back", bp))
    return items


# ===========================================================================================================
# 4. NPC #12 — IZIZ GUILD JUNIOR APPRENTICE (`xan_iziz_guild_apprentice_12`)
# ===========================================================================================================

def build_npc12_for_sex(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    pref = f"xig12_{s}"

    # --- HEAD: Bare-headed (`covers_hair=False`) + brass-rimmed cyan-glow goggles ---
    hd = _brass_cyan_goggles(f"{pref}_gog", pt["brass"], pt["cyan_glow"], pt["leather_dark"])
    items.append(_c(f"{pref}_head", "Iziz Guild Apprentice Cyan Goggles (#12)", "head", hd, covers_hair=False, covers_face=False))

    # --- TORSO: Crimson cowl + ivory/gold shoulder mantles + plum-gold 3/4-sleeve tunic + crossed leather straps + saffron lower skirt + 4 cyan vials ---
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_knee = core.KNEE + 0.02
    tp: List[Part] = []

    # Plum-gold tunic + open-front parted coat tails over quilted saffron lower hip-skirt (revealing indigo trousers & tall greaves!)
    tp.append(torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.022, paint=pt["plum_robe"], n=48, rows=14))
    tp.append(open_split_coat(f"{pref}_saffron_skirt", z_w + 0.005, z_knee - 0.03, ease=0.022, p_coat=pt["saffron_quilt"], front_gap_rad=0.58, flare_bot=0.080))
    tp.append(open_split_coat(f"{pref}_coat_tails", z_w + 0.01, z_knee + 0.02, ease=0.034, p_coat=pt["plum_robe"], front_gap_rad=0.44, flare_bot=0.105))

    # Crimson-plum draped cowl/hood-scarf
    tp.append(collar_disc(f"{pref}_cowl", 0.125, pt["crimson_cowl"], drop=0.075, rows=6, n=38))

    # Ivory-and-gold trimmed shoulder pauldrons/mantles + 3/4-length plum brocade sleeves
    for side in (L, R):
        tp.append(armor.pauldron(f"{pref}_pld_{side}", side, pt["ivory"], reach=0.32, ease=0.024, flare_end=1.08))
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.022, pt["plum_robe"], ease_end=0.018, rows=10, n=20))

    # Crossed dark-leather chest straps
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        s_pts = [
            [float(c_ch[0]) + sgn * 0.125, float(c_ch[1]) - 0.098, z_top - 0.025],
            [float(c_ch[0]) + sgn * 0.015, float(c_ch[1]) - 0.145, core.CHEST - 0.015],
            [float(c_w[0]) - sgn * 0.105, float(c_w[1]) - 0.125, z_w + 0.030],
        ]
        tp.append(_ribbon_strip(f"{pref}_xstrap_{tag}", s_pts, [0.032, 0.034, 0.032], [0.0, -1.0, 0.0], pt["leather"], thick=0.006))

    # Belt + buckle + 4 glowing cyan lantern-vials (2 left, 2 right)
    tp.extend(_waist_belt_parts(f"{pref}_belt", z_w, 0.035, pt))
    c_hip = spine_at(z_w)
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        tp.extend(_belt_lantern_vial(f"{pref}_vial_{tag}1", [float(c_hip[0]) + sgn * 0.155, float(c_hip[1]) - 0.068, z_w - 0.032], 0.125, 0.021, pt["brass"], pt["cyan_glow"]))
        tp.extend(_belt_lantern_vial(f"{pref}_vial_{tag}2", [float(c_hip[0]) + sgn * 0.188, float(c_hip[1]) - 0.020, z_w - 0.038], 0.118, 0.020, pt["brass"], pt["cyan_glow"]))

    items.append(_c(f"{pref}_torso", "Iziz Guild Apprentice Tunic, Cowl & Vial Belt (#12)", "torso", tp))

    # --- GLOVES: Dark leather & brass wrist bracers ---
    gl = list(full_gloves(f"{pref}_glv", pt["leather_dark"], pt["leather_dark"], f0=0.68, ease=0.015, ring_paint=pt["gold"]))
    items.append(_c(f"{pref}_gloves", "Iziz Guild Apprentice Leather & Brass Bracers (#12)", "gloves", gl))

    # --- LEGS: Baggy dark indigo-plum trousers ---
    lg = list(trousers(f"{pref}_legs", pt["indigo_trousers"], ease=0.024, bag=0.036))
    items.append(_c(f"{pref}_legs", "Iziz Guild Apprentice Trousers (#12)", "legs", lg, legged=True))

    # --- FEET: Tall ornate bronze-and-teal-inlaid greave-boots ---
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["brass"], top=0.50, wraps=3, wrap_paint=pt["teal_apron"], cuff_paint=pt["gold"]))
    items.append(_c(f"{pref}_feet", "Iziz Guild Apprentice Bronze & Teal Greave-Boots (#12)", "feet", ft, legged=True))

    # --- BACK: Rear belt-mounted twin cyan vial-holster & brass compass satchel ---
    c_bk = spine_at(z_w + 0.02)
    bx, by, bz = float(c_bk[0]), float(c_bk[1]) + 0.155, float(c_bk[2])
    bp: List[Part] = [
        _box_slab(f"{pref}_rear_satchel", [bx, by, bz - 0.04], [1.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], 0.075, 0.062, 0.032, pt["leather"], rigid_joint="Hips"),
        rosette(f"{pref}_rear_disc", [bx, by + 0.036, bz - 0.04], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0], 0.026, pt["turq_gem"], n=12, thick=0.010, rigid_joint="Hips"),
    ]
    bp.extend(_belt_lantern_vial(f"{pref}_rear_vial_L", [bx + 0.095, by + 0.005, bz - 0.01], 0.115, 0.020, pt["brass"], pt["cyan_glow"]))
    bp.extend(_belt_lantern_vial(f"{pref}_rear_vial_R", [bx - 0.095, by + 0.005, bz - 0.01], 0.115, 0.020, pt["brass"], pt["cyan_glow"]))
    items.append(_c(f"{pref}_back", "Iziz Guild Apprentice Rear Vial-Holster & Satchel (#12)", "back", bp))
    return items


# ===========================================================================================================
# 5. OUTFIT RECORDS & MANIFEST EXPORT
# ===========================================================================================================

def _outfit_03(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"xig03_{s}_head",
        "torso": f"xig03_{s}_torso",
        "gloves": f"xig03_{s}_gloves",
        "legs": f"xig03_{s}_legs",
        "feet": f"xig03_{s}_feet",
        "back": f"xig03_{s}_back",
        "role": "important_npc",
        "ancestry": {"caucasian": 0.45, "african": 0.35, "asian": 0.20},
        "skin": ["#7a523c"],
        "hair_colors": ["#1e1a18"],
        "eye_colors": ["#443124"],
        "morph": {"weight": 0.72, "muscle": 0.66, "age": 0.56},
    }
    if s == "m":
        out["beard"] = "beard_s4_02_medium_round"
    return out


def _outfit_09(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"xig09_{s}_head",
        "torso": f"xig09_{s}_torso",
        "gloves": f"xig09_{s}_gloves",
        "legs": f"xig09_{s}_legs",
        "feet": f"xig09_{s}_feet",
        "back": f"xig09_{s}_back",
        "role": "important_npc",
        "ancestry": {"caucasian": 0.72, "asian": 0.28},
        "skin": ["#c69c82"],
        "hair_colors": ["#e8e6e0"],
        "eye_colors": ["#5a6068"],
        "hair": "hair_s1_06_long_flowing_waves" if s == "m" else "hair_f1_01_long_parted_waves",
        "morph": {"weight": 0.52, "muscle": 0.45, "age": 0.88},
    }
    if s == "m":
        out["beard"] = "beard_s4_08_long_patriarch"
    return out


def _outfit_18(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"xig18_{s}_head",
        "torso": f"xig18_{s}_torso",
        "gloves": f"xig18_{s}_gloves",
        "legs": f"xig18_{s}_legs",
        "feet": f"xig18_{s}_feet",
        "back": f"xig18_{s}_back",
        "role": "important_npc",
        "ancestry": {"african": 0.72, "caucasian": 0.28},
        "skin": ["#68422e"],
        "hair_colors": ["#1c1714"],
        "eye_colors": ["#3c2a1e"],
        "hair": "hair_sp_f08_cornrow_high_dread_tail",
        "morph": {"muscle": 1.28, "weight": 0.78, "height": 1.08},
    }
    if s == "m":
        out["beard"] = "beard_s4_01_short_boxed"
    return out


def _outfit_12(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"xig12_{s}_head",
        "torso": f"xig12_{s}_torso",
        "gloves": f"xig12_{s}_gloves",
        "legs": f"xig12_{s}_legs",
        "feet": f"xig12_{s}_feet",
        "back": f"xig12_{s}_back",
        "role": "important_npc",
        "ancestry": {"caucasian": 0.55, "african": 0.25, "asian": 0.20},
        "skin": ["#b07d5c"],
        "hair_colors": ["#543622"],
        "eye_colors": ["#58402e"],
        "hair": "hair_sp_m04_radial_star_spikes",
        "morph": {"age": 0.22, "weight": 0.38, "muscle": 0.46, "height": 0.96},
    }
    return out


def main() -> None:
    t0 = time.perf_counter()

    with lib.cultural_motif_scope(GUILD_HEX, GUILD_PATTERNS):
        pt = _make_paints()
        set_body("mpfb_male")
        male_items = (
            build_npc03_for_sex("m", pt)
            + build_npc09_for_sex("m", pt)
            + build_npc18_for_sex("m", pt)
            + build_npc12_for_sex("m", pt)
        )
        set_body("mpfb_female")
        female_items = (
            build_npc03_for_sex("f", pt)
            + build_npc09_for_sex("f", pt)
            + build_npc18_for_sex("f", pt)
            + build_npc12_for_sex("f", pt)
        )

    tier_patches = [
        {
            "people_id": "xanadu_expats",
            "tier_id": "xan_iziz_guild_alchemist_03",
            "share": 0.0,
            "label": "Iziz Guild Alchemical Factor (#03 · Xanadu Expat)",
            "male": _outfit_03("m"),
            "female": _outfit_03("f"),
        },
        {
            "people_id": "xanadu_expats",
            "tier_id": "xan_iziz_guild_archivist_09",
            "share": 0.0,
            "label": "Iziz Guild Master Archivist (#09 · Xanadu Expat)",
            "male": _outfit_09("m"),
            "female": _outfit_09("f"),
        },
        {
            "people_id": "xanadu_expats",
            "tier_id": "xan_iziz_guild_enforcer_18",
            "share": 0.0,
            "label": "Iziz Guild Heavy Enforcer (#18 · Xanadu Expat)",
            "male": _outfit_18("m"),
            "female": _outfit_18("f"),
        },
        {
            "people_id": "xanadu_expats",
            "tier_id": "xan_iziz_guild_apprentice_12",
            "share": 0.0,
            "label": "Iziz Guild Junior Apprentice (#12 · Xanadu Expat)",
            "male": _outfit_12("m"),
            "female": _outfit_12("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="xanadu_expats",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_xanadu_iziz_guild",
        tier_patches=tier_patches,
    )
    print(f"[DONE] Built {len(male_items)} M + {len(female_items)} F garments in {time.perf_counter() - t0:.1f}s")


if __name__ == "__main__":
    main()
