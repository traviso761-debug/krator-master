#!/usr/bin/env python3
"""Godot-Native 1K PBR Wardrobe Builder for:
  1. The Visionary Order of the Needle (`order_of_the_needle`, 7 symmetric M+F tiers = 84 `.glb`s, prefix `seer_`)
     - STRICT 0% FERROUS IRON LAW enforced via build-time assertion on every part & paint.
     - Writes `godot/tools/godot_native_garments/out/order_of_the_needle_manifest.json`.
  2. Court of the Amber Seal / Kuri-Ampala (`amber_seal`, 3 symmetric M+F tiers = 36 `.glb`s, prefix `as_`)
     - Deep Ishtar-cobalt & burgundy-velvet ledger coats, brushed paktong-silver trim,
       glowing fossil-amber bulla medallions, gold-embroidered tiraz cuffs, sculpted `draped_turban()`.
     - Writes `godot/tools/godot_native_garments/out/amber_seal_manifest.json`.

Total: 120 Godot-native 1K PBR `.glb` garments + `.gshapes.bin` files.
Zero edits to `core/charactermodels/`, `godot_native_peoples.json`, `kit_godot_native.json`,
`base_godot_native.gshapes.bin`, `godot_native_props.json`, or any other builder script.

Run standalone from workspace root:
    python -u godot/tools/godot_native_garments/seers_and_amber_seal_native.py
"""
from __future__ import annotations

import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Sequence

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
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
from garments.types.headgear import hood, sculpted_cranium, brim  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402
from garments.types import armor  # noqa: E402
from sculpted_hero_kit import draped_turban, open_split_coat, pointed_tasset_apron, sweeping_bell_gown  # noqa: E402


# ===========================================================================================================
# 1. PALETTE & CULTURAL PATTERN BINDINGS
# ===========================================================================================================

SAS_HEX: Dict[str, str] = {
    # --- Visionary Order of the Needle (strictly non-ferrous!) ---
    "seer_wax_linen":      "#cfc4ae",  # Waxed natural monastic linen
    "seer_linen_dark":     "#8e8473",  # Weathered waxed linen shadow/lining
    "seer_spider_silk":    "#2b384c",  # Deep dielectric Spider-Lake silk (indigo-slate)
    "seer_spider_pale":    "#5d7188",  # Pale silver-blue dielectric silk lining
    "seer_slate":          "#3a4250",  # Understated Vothic-mission slate dielectric cloth
    "seer_slate_dark":     "#242a34",  # Dark slate trousers & courier trim
    "seer_copper":         "#c46b38",  # Burnished non-ferrous copper rings, rivets & trim
    "seer_copper_dark":    "#8c4724",  # Aged copper fittings & clasps
    "seer_bronze":         "#b88a44",  # Non-ferrous bronze chimes, discs & buckles
    "seer_bronze_patina":  "#527a6c",  # Verdigris-touched non-ferrous bronze
    "seer_gold_mem":       "#d9b252",  # Memory-metal gold filigree & punch-tape spools
    "seer_ti_alloy":       "#8da2bc",  # Iridescent reworked Ancient titanium-vanadium alloy
    "seer_bismuth":        "#9076c4",  # Iridescent bismuth crystal (violet-teal sheen)
    "seer_bismuth_teal":   "#46a8a4",  # Secondary bismuth crystal facet
    "seer_nephrite":       "#2e7a5a",  # Deep nephrite jade tokens & plumb beads
    "seer_quartz_tint":    "#4c6878",  # Tinted smoky-quartz visor & beads
    "seer_quartz_pale":    "#cfdbe2",  # Translucent pale quartz veil beads
    "seer_voth_crimson":   "#7c2634",  # Subtle Vothic-dyed crimson diplomatic trim
    "seer_voth_ochre":     "#c48a34",  # Subtle Vothic-dyed ochre lining accent
    "seer_punch_ivory":    "#e8dec8",  # Archivist punch-tape sash parchment/ivory
    "seer_leather":        "#6a452c",  # Copper-riveted saddle leather
    "seer_leather_dark":   "#38251a",  # Dark waxed travel leather
    # --- Court of the Amber Seal / Kuri-Ampala ---
    "as_cobalt":           "#1b3366",  # Deep Ishtar-cobalt ledger velvet & brocade
    "as_cobalt_dark":      "#122246",  # Dark Ishtar-cobalt trousers & under-robes
    "as_burgundy":         "#641c2c",  # Rich burgundy-velvet court sash & lining
    "as_burgundy_deep":    "#42121d",  # Deep burgundy-velvet shadow
    "as_ivory":            "#ece2cc",  # Counting-house tailored ivory waistcoat & collar
    "as_oil_silk":         "#1e3e4c",  # Weatherproof dark marine oil-silk overcoat
    "as_paktong":          "#c8cfd6",  # Brushed paktong-silver cuirass, helm & trim
    "as_paktong_dark":     "#8e98a4",  # Shaded paktong-silver scale & greaves
    "as_amber_glow":       "#e89224",  # Glowing fossil-amber bulla medallions
    "as_amber_deep":       "#b65c14",  # Deep honey-amber wax seal
    "as_tiraz_gold":       "#d8a840",  # Gold-embroidered tiraz cuffs & brocade
    "as_brass":            "#b88c3a",  # Turned brass scroll-tubes & nautical buckles
    "as_leather_dark":     "#341e18",  # Polished burgundy-dark counting-house leather
}

SAS_PATTERNS: Dict[str, str] = {
    "sas_glyph_a":     "ancients/glyph-band",
    "sas_glyph_b":     "ancients/glyph-band-b",
    "sas_voth_crim":   "voth/filigree-crimson",
    "sas_voth_dia":    "voth/blitrit-diamond-brocade",
    "sas_cobalt_arab": "common/mosaic-arabesque-lapis",
    "sas_cobalt_star": "common/mosaic-star-lapis",
    "sas_tiraz_gilt":  "iziz/gilt",
    "sas_amber_broc":  "yonni/loni-amber-brocade",
    "sas_damasc":      "xanadu/chahar-aina-damascened",
    "sas_hist_man":    "historians/longsong-mandala-brocade",
    "sas_star_blue":   "common/medallion-star-blue",
}


# ===========================================================================================================
# 2. STRICT 0% FERROUS IRON ENFORCEMENT FOR ORDER OF THE NEEDLE
# ===========================================================================================================

FERROUS_FORBIDDEN_TOKENS = (
    "iron",
    "steel",
    "mail.hamata",
    "lorica",
    "slab_iron",
    "tread_plate",
    "cuirass_steel",
)

_SEER_VERIFIED_PARTS = 0


def _assert_paint_nonferrous(paint_obj: Any, context: str) -> None:
    if not isinstance(paint_obj, dict):
        return
    fab = str(paint_obj.get("fabric") or "").lower()
    for tok in FERROUS_FORBIDDEN_TOKENS:
        if tok in fab:
            raise AssertionError(
                f"FERROUS IRON VIOLATION in Order of the Needle ({context}): "
                f"fabric={fab!r} matches forbidden token {tok!r}"
            )


def _assert_zero_ferrous(parts: Sequence[Any], gid: str) -> None:
    global _SEER_VERIFIED_PARTS
    for idx, pt in enumerate(parts):
        paint_obj = getattr(pt, "paint", None)
        _assert_paint_nonferrous(paint_obj, f"{gid}[{idx}:{getattr(pt, 'name', '?')}]")
        _SEER_VERIFIED_PARTS += 1


# ===========================================================================================================
# 3. PAINT TABLES
# ===========================================================================================================

def _make_seer_paints() -> Dict[str, Any]:
    """Strictly non-ferrous 1K PBR paint dictionary for The Visionary Order of the Needle."""
    paints = {
        "wax_linen": P(
            "seer_wax_linen", 0.06,
            bands=[B("bottom", 0.0, 0.20, "sas_hist_man", "seer_copper", "seer_wax_linen", 0.16)],
            fabric="cloth.canvas.oiled",
        ),
        "wax_linen_plain": P("seer_wax_linen", 0.06, fabric="cloth.linen.sea"),
        "linen_dark": P("seer_linen_dark", 0.06, fabric="cloth.linen.sea"),
        "spider_silk": P(
            "seer_spider_silk", 0.04,
            bands=[B("bottom", 0.0, 0.24, "sas_star_blue", "seer_copper", "seer_spider_silk", 0.22)],
            fabric="cloth.silk.spider",
        ),
        "spider_silk_plain": P("seer_spider_silk", 0.04, fabric="cloth.silk.spider"),
        "spider_silk_gold": P(
            "seer_spider_silk", 0.04,
            bands=[B("bottom", 0.0, 0.26, "sas_glyph_b", "seer_gold_mem", "seer_spider_silk", 0.24)],
            fabric="cloth.silk.golden_cable",
        ),
        "spider_pale": P(
            "seer_spider_pale", 0.04,
            bands=[B("bottom", 0.0, 0.22, "sas_glyph_a", "seer_gold_mem", "seer_spider_pale", 0.18)],
            fabric="cloth.silk.shot",
        ),
        "slate_mantle": P(
            "seer_slate", 0.05,
            bands=[B("bottom", 0.0, 0.18, "sas_voth_crim", "seer_voth_crimson", "seer_slate", 0.20)],
            fabric="cloth.silk.spider",
        ),
        "slate_plain": P("seer_slate_dark", 0.05, fabric="cloth.silk.slub"),
        "voth_trim": P(
            "seer_voth_crimson", 0.05,
            bands=[B("bottom", 0.0, 0.26, "sas_voth_dia", "seer_voth_ochre", "seer_voth_crimson", 0.24)],
            fabric="cloth.brocade.damask",
        ),
        "punch_tape": P(
            "seer_punch_ivory", 0.04,
            bands=[B("bottom", 0.0, 0.24, "sas_glyph_b", "seer_copper", "seer_punch_ivory", 0.18)],
            fabric="cloth.silk",
        ),
        "copper": P("seer_copper", 0.04, fabric="metal.bronze"),
        "copper_dark": P("seer_copper_dark", 0.05, fabric="metal.bronze"),
        "bronze": P(
            "seer_bronze", 0.04,
            panels=[PN(0.05, 0.95, "sas_damasc", "seer_copper", "seer_bronze", 0.18)],
            fabric="metal.bronze",
        ),
        "bronze_verdigris": P("seer_bronze_patina", 0.05, fabric="metal.bronze.verdigris"),
        "gold_mem": P(
            "seer_gold_mem", 0.03,
            panels=[PN(0.05, 0.95, "sas_glyph_b", "seer_copper", "seer_gold_mem", 0.18)],
            fabric="metal.gold",
        ),
        "ti_alloy": P(
            "seer_ti_alloy", 0.03,
            panels=[PN(0.05, 0.95, "sas_glyph_a", "seer_bismuth", "seer_ti_alloy", 0.22)],
            fabric="armor.ancient.hex_weave",
        ),
        "ti_lamellar": P(
            "seer_ti_alloy", 0.04,
            panels=[PN(0.05, 0.95, "sas_glyph_a", "seer_bismuth_teal", "seer_ti_alloy", 0.20)],
            fabric="armor.lamellar.bronze",
        ),
        "paktong_nf": P("seer_ti_alloy", 0.04, fabric="metal.paktong.brushed"),
        "bismuth": P("seer_bismuth", 0.02, fabric="stone.ammolite.opalshell"),
        "bismuth_teal": P("seer_bismuth_teal", 0.02, fabric="stone.ammolite.opalshell"),
        "nephrite": P("seer_nephrite", 0.03, fabric="shell.nacre"),
        "quartz_visor": P("seer_quartz_tint", 0.02, fabric="glass.moonglass.leaded"),
        "quartz_bead": P("seer_quartz_pale", 0.03, fabric="beads.glass"),
        "leather": P(
            "seer_leather", 0.06,
            bands=[B("bottom", 0.0, 0.22, "sas_tiraz_gilt", "seer_copper", "seer_leather", 0.16)],
            fabric="leather.cuir_bouilli",
        ),
        "leather_dark": P("seer_leather_dark", 0.06, fabric="leather.polished"),
        "buckskin": P("seer_linen_dark", 0.06, fabric="leather.buckskin"),
    }
    for k, v in paints.items():
        _assert_paint_nonferrous(v, f"SEER_PAINTS[{k}]")
    return paints


def _make_amber_seal_paints() -> Dict[str, Any]:
    """1K PBR paint dictionary for Court of the Amber Seal (Kuri-Ampala)."""
    return {
        "cobalt_coat": P(
            "as_cobalt", 0.04,
            bands=[B("bottom", 0.0, 0.24, "sas_cobalt_arab", "as_tiraz_gold", "as_cobalt", 0.22)],
            fabric="cloth.velvet.cut",
        ),
        "cobalt_surcoat": P(
            "as_cobalt", 0.04,
            bands=[B("bottom", 0.0, 0.24, "sas_cobalt_star", "as_tiraz_gold", "as_cobalt_dark", 0.24)],
            fabric="cloth.velvet",
        ),
        "cobalt_dark": P("as_cobalt_dark", 0.05, fabric="cloth.wool.fulled"),
        "burgundy_velvet": P(
            "as_burgundy", 0.04,
            bands=[B("bottom", 0.0, 0.24, "sas_tiraz_gilt", "as_tiraz_gold", "as_burgundy", 0.22)],
            fabric="cloth.velvet",
        ),
        "burgundy_plain": P("as_burgundy_deep", 0.05, fabric="cloth.velvet"),
        "ivory_waistcoat": P(
            "as_ivory", 0.04,
            bands=[B("bottom", 0.0, 0.20, "sas_tiraz_gilt", "as_tiraz_gold", "as_ivory", 0.18)],
            fabric="cloth.silk",
        ),
        "oil_silk": P(
            "as_oil_silk", 0.05,
            bands=[B("bottom", 0.0, 0.22, "sas_amber_broc", "as_tiraz_gold", "as_burgundy", 0.22)],
            fabric="cloth.oiled",
        ),
        "oil_silk_plain": P("as_oil_silk", 0.05, fabric="cloth.canvas.oiled"),
        "tiraz_gold": P(
            "as_tiraz_gold", 0.04,
            panels=[PN(0.05, 0.95, "sas_amber_broc", "as_burgundy", "as_tiraz_gold", 0.22)],
            fabric="cloth.silk.golden_cable",
        ),
        "paktong": P(
            "as_paktong", 0.03,
            panels=[PN(0.05, 0.95, "sas_damasc", "as_paktong_dark", "as_paktong", 0.18)],
            fabric="metal.paktong.brushed",
        ),
        "paktong_scale": P(
            "as_paktong", 0.04,
            panels=[PN(0.05, 0.95, "sas_damasc", "as_paktong_dark", "as_paktong", 0.16)],
            fabric="armor.scale.squamata",
        ),
        "amber_glow": P("as_amber_glow", 0.02, fabric="stone.ammolite.opalshell"),
        "amber_wax": P("as_amber_deep", 0.03, fabric="ceramic.mask.porcelain"),
        "gold": P("as_tiraz_gold", 0.03, fabric="metal.gold"),
        "brass": P("as_brass", 0.04, fabric="metal.brass"),
        "leather_dark": P("as_leather_dark", 0.05, fabric="leather.polished"),
        "leather_wax": P("as_burgundy_deep", 0.06, fabric="leather.cuir_bouilli"),
    }


# ===========================================================================================================
# 4. GEOMETRY & COMPILER HELPERS
# ===========================================================================================================

def _compile_garment(
    gid: str,
    label: str,
    slot: str,
    parts: List[Any],
    culture: str,
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    enforce_nonferrous: bool = False,
) -> Dict[str, Any]:
    if enforce_nonferrous:
        _assert_zero_ferrous(parts, gid)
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


def _ribbon_strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: str | None = None,
    role: str = "band",
    thick: float = 0.005,
    cloth_layer: int | None = None,
) -> Part:
    """Thickened double-sided 6-column ribbon/sash/cape/panel strip with automatic cloth sim when hanging low."""
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    r_n = len(c_arr)
    Q = np.zeros((r_n, 6, 3), dtype=np.float64)
    for i in range(r_n):
        if i == 0:
            tang = c_arr[1] - c_arr[0]
        elif i == r_n - 1:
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
    pt = Part(name, Q, True, ["body"] * r_n, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    z_min = float(np.min(c_arr[:, 2]))
    if rigid_joint is None and z_min < core.CROTCH - 0.065:
        pt.cloth = {"start": 1, "stiff": 0.20, "layer": 1 if cloth_layer is None else cloth_layer}
    return pt


def _cyl_part(
    name: str,
    p0: Sequence[float],
    p1: Sequence[float],
    r0: float,
    r1: float,
    paint: Any,
    n: int = 12,
    rigid_joint: str | None = None,
    role: str = "band",
) -> Part:
    """Capped rigid cylinder between p0 and p1."""
    a = np.asarray(p0, dtype=np.float64)
    b = np.asarray(p1, dtype=np.float64)
    axis = b - a
    L_ax = float(np.linalg.norm(axis))
    if L_ax < 1e-6:
        axis = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    else:
        axis /= L_ax
    ref = np.array([1.0, 0.0, 0.0], dtype=np.float64) if abs(axis[0]) < 0.85 else np.array([0.0, 1.0, 0.0], dtype=np.float64)
    u = np.cross(axis, ref)
    u /= max(float(np.linalg.norm(u)), 1e-8)
    v = np.cross(axis, u)
    v /= max(float(np.linalg.norm(v)), 1e-8)
    rows = 6
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    spec = [
        (a, r0 * 0.04),
        (a, r0),
        (a + (b - a) * 0.35, r0 * 0.65 + r1 * 0.35),
        (a + (b - a) * 0.65, r0 * 0.35 + r1 * 0.65),
        (b, r1),
        (b, r1 * 0.04),
    ]
    for ri, (cen, rad) in enumerate(spec):
        for ci in range(n):
            ang = 2.0 * math.pi * (ci / float(n))
            Q[ri, ci] = cen + u * (math.cos(ang) * rad) + v * (math.sin(ang) * rad)
    pt = Part(name, Q, True, ["body"] * rows, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


def _box_slab(
    name: str,
    center: Sequence[float],
    u_dir: Sequence[float],
    v_dir: Sequence[float],
    w_dir: Sequence[float],
    hu: float,
    hv: float,
    hw: float,
    paint: Any,
    rigid_joint: str | None = None,
    role: str = "band",
) -> Part:
    """Closed 3D rectangular slab (satchel, flux-notebook, ledger, cooling block)."""
    c = np.asarray(center, dtype=np.float64)
    u = np.asarray(u_dir, dtype=np.float64)
    u /= max(float(np.linalg.norm(u)), 1e-8)
    v = np.asarray(v_dir, dtype=np.float64)
    v /= max(float(np.linalg.norm(v)), 1e-8)
    w = np.asarray(w_dir, dtype=np.float64)
    w /= max(float(np.linalg.norm(w)), 1e-8)
    Q = np.zeros((6, 8, 3), dtype=np.float64)
    ring = [
        (-1.0, -1.0), (0.0, -1.04), (1.0, -1.0), (1.04, 0.0),
        (1.0, 1.0), (0.0, 1.04), (-1.0, 1.0), (-1.04, 0.0),
    ]
    z_levels = [(-1.0, 0.05), (-1.0, 0.96), (-0.4, 1.0), (0.4, 1.0), (1.0, 0.96), (1.0, 0.05)]
    for ri, (sv, sc) in enumerate(z_levels):
        for ci, (su, sw) in enumerate(ring):
            Q[ri, ci] = c + u * (su * hu * sc) + v * (sv * hv) + w * (sw * hw * sc)
    pt = Part(name, Q, True, ["body"] * 6, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


def _waist_belt(
    prefix: str,
    z_w: float,
    half_h: float,
    p_strap: Any,
    p_buckle: Any,
    p_gem: Any | None = None,
    ease: float = 0.036,
) -> List[Part]:
    """Sculpted waist belt band with front clasp/buckle medallion."""
    c_w = spine_at(z_w)
    cx, cy = float(c_w[0]), float(c_w[1])
    rows, cols = 4, 36
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    rx = 0.146 + ease
    ry = 0.132 + ease
    for ri in range(rows):
        s = (ri / float(rows - 1)) * 2.0 - 1.0
        z = z_w + s * half_h
        bulge = 1.0 + 0.025 * (1.0 - s * s)
        for ci in range(cols):
            ang = 2.0 * math.pi * (ci / float(cols))
            Q[ri, ci] = [cx + rx * bulge * math.cos(ang), cy + ry * bulge * math.sin(ang), z]
    pt_belt = Part(f"{prefix}_band", Q, True, ["body"] * rows, p_strap, role="belt")
    pt_belt.no_conform = True
    out: List[Part] = [
        pt_belt,
        rosette(f"{prefix}_buckle", [cx, cy - ry - 0.008, z_w], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], half_h * 1.15, p_buckle, n=14, thick=0.012, rigid_joint="Hips"),
    ]
    if p_gem is not None:
        out.append(rosette(f"{prefix}_gem", [cx, cy - ry - 0.015, z_w], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], half_h * 0.58, p_gem, n=10, thick=0.008, rigid_joint="Hips"))
    return out


def _torus_ring(
    name: str,
    center: Sequence[float],
    normal: Sequence[float],
    major_r: float,
    minor_r: float,
    paint: Any,
    rigid_joint: str | None = None,
    n_seg: int = 24,
    n_tube: int = 8,
) -> Part:
    """Closed 3D torus ring (superconductor cooling collar, floating halo ring, copper belt ring)."""
    c = np.asarray(center, dtype=np.float64)
    n = np.asarray(normal, dtype=np.float64)
    n /= max(float(np.linalg.norm(n)), 1e-8)
    ref = np.array([1.0, 0.0, 0.0], dtype=np.float64) if abs(n[0]) < 0.85 else np.array([0.0, 1.0, 0.0], dtype=np.float64)
    u = np.cross(n, ref)
    u /= max(float(np.linalg.norm(u)), 1e-8)
    v = np.cross(n, u)
    v /= max(float(np.linalg.norm(v)), 1e-8)
    pts = [
        c + u * (math.cos(2.0 * math.pi * k / float(n_seg)) * major_r) + v * (math.sin(2.0 * math.pi * k / float(n_seg)) * major_r)
        for k in range(n_seg + 1)
    ]
    pt = lib.capped_tube(name, pts, minor_r, minor_r, paint, n=n_tube, rigid_joint=rigid_joint)
    pt.no_conform = True
    return pt


# ===========================================================================================================
# 5. THE VISIONARY ORDER OF THE NEEDLE (`order_of_the_needle`, 7 M+F TIERS = 84 GLBs)
# ===========================================================================================================

def build_seer_flux_initiate(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 1: `seer_flux_initiate` — Waxed linen hooded robe, copper-ringed belt, lodestone pendant & flux-notebook."""
    items: List[Dict[str, Any]] = []
    pref = f"seer_{s}_init"
    cult = "order_of_the_needle"

    # HEAD: Waxed linen monastic hood + copper brow-band & nephrite temple drop
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        hood(f"{pref}_hood", pt["wax_linen"], ease=0.022),
        rosette(f"{pref}_brow_cu", a_mid + up * (0.64 * h_sp) + fwd * 0.112, fwd, left, 0.014, pt["copper"], n=10, thick=0.006, rigid_joint="Head"),
        rosette(f"{pref}_brow_jade", a_mid + up * (0.64 * h_sp) + fwd * 0.117, fwd, left, 0.008, pt["nephrite"], n=10, thick=0.005, rigid_joint="Head"),
    ]
    items.append(_compile_garment(f"{pref}_head", "Seer Flux-Initiate Waxed Linen Hood", "head", hd, cult, covers_hair=True, enforce_nonferrous=True))

    # TORSO: Waxed linen robe + copper-ringed belt + suspended lodestone pendant + flux-notebook at hip
    z_top = core.TOP - 0.012
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.14
    tp: List[Part] = [
        torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.024, paint=pt["wax_linen"], n=46, rows=14),
        collar_disc(f"{pref}_cowl", 0.140, pt["wax_linen_plain"], drop=0.090, rows=7, n=40),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.024, pt["wax_linen"], ease_end=0.022, rows=12, n=20))
    # Suspended lodestone pendant on chest (copper cord + bismuth/nephrite lodestone disc)
    c_ch = spine_at(core.CHEST)
    pend_c = np.array([float(c_ch[0]), float(c_ch[1]) - 0.150, core.CHEST - 0.015], dtype=np.float64)
    tp.append(_cyl_part(f"{pref}_cord_L", [float(c_ch[0]) + 0.055, float(c_ch[1]) - 0.105, z_top - 0.01], pend_c + [0.008, 0.004, 0.020], 0.004, 0.004, pt["copper"], n=6, rigid_joint="Spine2"))
    tp.append(_cyl_part(f"{pref}_cord_R", [float(c_ch[0]) - 0.055, float(c_ch[1]) - 0.105, z_top - 0.01], pend_c + [-0.008, 0.004, 0.020], 0.004, 0.004, pt["copper"], n=6, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_lode_ring", pend_c, [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.032, pt["copper"], n=14, thick=0.010, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_lode_core", pend_c + [0.0, -0.007, 0.0], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.017, pt["bismuth"], n=12, thick=0.009, rigid_joint="Spine2"))
    # Copper-ringed belt + 3 hanging copper flux-rings + flux-notebook on left hip
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.028, pt["leather"], pt["copper"], pt["nephrite"]))
    c_hip = spine_at(z_w)
    for k, ang_deg in enumerate((-42.0, 38.0, 68.0)):
        rad = math.radians(ang_deg)
        rc = [float(c_hip[0]) + math.sin(rad) * 0.180, float(c_hip[1]) - math.cos(rad) * 0.165, z_w - 0.036]
        tp.append(_torus_ring(f"{pref}_belt_ring_{k}", rc, [math.sin(rad), -math.cos(rad), 0.0], 0.022, 0.0045, pt["copper"], rigid_joint="Hips", n_seg=14, n_tube=6))
    # Flux-notebook bound in leather w/ copper spine clasp at left hip (+X)
    nb_c = [float(c_hip[0]) + 0.184, float(c_hip[1]) - 0.030, z_w - 0.105]
    tp.append(_box_slab(f"{pref}_notebook", nb_c, [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], [1.0, 0.0, 0.0], 0.056, 0.072, 0.018, pt["leather_dark"], rigid_joint="Hips"))
    tp.append(_box_slab(f"{pref}_nb_clasp", [nb_c[0] + 0.018, nb_c[1] - 0.040, nb_c[2]], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], [1.0, 0.0, 0.0], 0.012, 0.024, 0.008, pt["copper"], rigid_joint="Hips"))
    # Open split waxed-linen robe skirt (cloth sim active!)
    tp.append(open_split_coat(f"{pref}_robe", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["wax_linen"], front_gap_rad=0.46, flare_bot=0.125))
    tp.append(pointed_tasset_apron(f"{pref}_under_apron", z_w + 0.005, z_bot + 0.06, y_offset=0.160, width_top=0.125, width_mid=0.150, paint=pt["spider_silk"]))
    items.append(_compile_garment(f"{pref}_torso", "Seer Flux-Initiate Waxed Linen Robe & Flux-Notebook", "torso", tp, cult, enforce_nonferrous=True))

    # GLOVES: Linen wraps + buckskin gloves w/ copper wrist-rings
    gl = list(full_gloves(f"{pref}_glv", pt["wax_linen_plain"], pt["buckskin"], f0=0.62, ease=0.015, ring_paint=pt["copper"]))
    items.append(_compile_garment(f"{pref}_gloves", "Seer Flux-Initiate Copper-Ringed Cuffs", "gloves", gl, cult, enforce_nonferrous=True))

    # LEGS: Slate linen under-trousers
    lg = list(trousers(f"{pref}_legs", pt["slate_plain"], ease=0.022, bag=0.026))
    items.append(_compile_garment(f"{pref}_legs", "Seer Flux-Initiate Linen Under-Trousers", "legs", lg, cult, legged=True, enforce_nonferrous=True))

    # FEET: Waxed leather & copper-strapped abbey boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather"], top=0.34, wraps=2, wrap_paint=pt["copper"], cuff_paint=pt["wax_linen_plain"]))
    items.append(_compile_garment(f"{pref}_feet", "Seer Flux-Initiate Waxed Walking Boots", "feet", ft, cult, legged=True, enforce_nonferrous=True))

    # BACK: Draped waxed-linen hood-tail & copper-capped chart tube
    c_bk = spine_at(core.CHEST)
    bp: List[Part] = [
        _ribbon_strip(
            f"{pref}_capelet",
            [[float(c_bk[0]), float(c_bk[1]) + 0.118, z_top - 0.015], [float(c_bk[0]), float(c_bk[1]) + 0.148, core.CHEST - 0.06], [float(c_bk[0]), float(c_bk[1]) + 0.165, z_w - 0.06]],
            [0.24, 0.30, 0.32], [0.0, 1.0, 0.0], pt["wax_linen"], thick=0.006,
        ),
        _cyl_part(f"{pref}_tube", [float(c_bk[0]) - 0.10, float(c_bk[1]) + 0.138, z_w + 0.08], [float(c_bk[0]) + 0.10, float(c_bk[1]) + 0.138, z_w + 0.02], 0.022, 0.022, pt["copper"], n=12, rigid_joint="Spine1"),
    ]
    items.append(_compile_garment(f"{pref}_back", "Seer Flux-Initiate Cowl-Tail & Chart Tube", "back", bp, cult, enforce_nonferrous=True))
    return items


def build_seer_compass_pathfinder(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 2: `seer_compass_pathfinder` — Dielectric Spider-Lake silk-lined duster, broad-brimmed flux-visor hat, declination satchel."""
    items: List[Dict[str, Any]] = []
    pref = f"seer_{s}_path"
    cult = "order_of_the_needle"

    # HEAD: Broad-brimmed flux-visor hat (cranium + wide drooping brim + copper compass badge + tinted quartz visor)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        sculpted_cranium(f"{pref}_crown", pt["spider_silk_plain"], f_top=1.08, f_bot=0.52, ease=0.018),
        brim(f"{pref}_brim", 0.58, 0.135, pt["wax_linen"], ease=0.020, rows=6, n=42, droop=0.024),
        rosette(f"{pref}_hat_comp", a_mid + up * (0.74 * h_sp) + fwd * 0.122, fwd, left, 0.022, pt["copper"], n=14, thick=0.009, rigid_joint="Head"),
        rosette(f"{pref}_hat_jade", a_mid + up * (0.74 * h_sp) + fwd * 0.128, fwd, left, 0.010, pt["nephrite"], n=10, thick=0.006, rigid_joint="Head"),
        # Tinted smoky-quartz flip-down flux-visor bar beneath front brim
        _box_slab(f"{pref}_visor", a_mid + up * (0.50 * h_sp) + fwd * 0.128, left, up, fwd, 0.068, 0.018, 0.007, pt["quartz_visor"], rigid_joint="Head"),
    ]
    items.append(_compile_garment(f"{pref}_head", "Seer Pathfinder Broad-Brimmed Flux-Visor Hat", "head", hd, cult, covers_hair=True, enforce_nonferrous=True))

    # TORSO: Dielectric Spider-Lake silk-lined travel duster + declination scroll satchel + compass-rose belt
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.10
    tp: List[Part] = [
        torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.024, paint=pt["spider_silk"], n=48, rows=14),
        collar_disc(f"{pref}_collar", 0.145, pt["spider_pale"], drop=0.082, rows=7, n=42),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.024, pt["spider_silk"], ease_end=0.020, rows=12, n=20))
    # Crossed copper-buckled leather strap for declination scroll satchel
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    s_pts = [
        [float(c_ch[0]) + 0.125, float(c_ch[1]) - 0.102, z_top - 0.022],
        [float(c_ch[0]) + 0.010, float(c_ch[1]) - 0.148, core.CHEST - 0.010],
        [float(c_w[0]) - 0.125, float(c_w[1]) - 0.128, z_w + 0.022],
    ]
    tp.append(_ribbon_strip(f"{pref}_satchel_strap", s_pts, [0.040, 0.044, 0.040], [0.0, -1.0, 0.0], pt["leather"], thick=0.007))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.032, pt["leather"], pt["bronze"], pt["bismuth"]))
    # Sweeping open-front travel duster revealing dielectric pale silk inner lining
    tp.append(open_split_coat(f"{pref}_duster", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["spider_silk"], front_gap_rad=0.56, flare_bot=0.135))
    tp.append(pointed_tasset_apron(f"{pref}_lining", z_w + 0.005, z_bot + 0.10, y_offset=0.162, width_top=0.120, width_mid=0.145, paint=pt["spider_pale"]))
    # Declination scroll satchel + twin protruding silk scroll cylinders on right hip (-X)
    c_hip = spine_at(z_w)
    sx, sy, sz = float(c_hip[0]) - 0.182, float(c_hip[1]) - 0.022, z_w - 0.100
    tp.append(_box_slab(f"{pref}_satchel", [sx, sy, sz], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], [-1.0, 0.0, 0.0], 0.068, 0.075, 0.026, pt["leather"], rigid_joint="Hips"))
    tp.append(_cyl_part(f"{pref}_scroll1", [sx - 0.015, sy - 0.085, sz + 0.055], [sx - 0.015, sy + 0.085, sz + 0.055], 0.018, 0.018, pt["punch_tape"], n=10, rigid_joint="Hips"))
    tp.append(_cyl_part(f"{pref}_scroll2", [sx - 0.018, sy - 0.080, sz + 0.020], [sx - 0.018, sy + 0.080, sz + 0.020], 0.016, 0.016, pt["copper"], n=10, rigid_joint="Hips"))
    items.append(_compile_garment(f"{pref}_torso", "Seer Pathfinder Dielectric Silk Duster & Declination Satchel", "torso", tp, cult, enforce_nonferrous=True))

    # GLOVES: Dielectric-silk cuffs & buckskin pathfinder gauntlets
    gl = list(full_gloves(f"{pref}_glv", pt["spider_pale"], pt["leather"], f0=0.52, ease=0.016, knuckle_paint=pt["copper"], ring_paint=pt["copper"]))
    items.append(_compile_garment(f"{pref}_gloves", "Seer Pathfinder Silk-Cuffed Gauntlets", "gloves", gl, cult, enforce_nonferrous=True))

    # LEGS: Dark slate travel breeches
    lg = list(trousers(f"{pref}_legs", pt["slate_plain"], ease=0.022, bag=0.028))
    items.append(_compile_garment(f"{pref}_legs", "Seer Pathfinder Travel Breeches", "legs", lg, cult, legged=True, enforce_nonferrous=True))

    # FEET: Tall trail boots w/ bronze straps
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather"], top=0.42, wraps=3, wrap_paint=pt["bronze"], cuff_paint=pt["spider_pale"]))
    items.append(_compile_garment(f"{pref}_feet", "Seer Pathfinder Weather-Waxed Trail Boots", "feet", ft, cult, legged=True, enforce_nonferrous=True))

    # BACK: Copper-capped declination tube & folded dielectric shoulder-cape
    c_bk = spine_at(core.CHEST)
    bp: List[Part] = [
        _ribbon_strip(
            f"{pref}_mantle",
            [[float(c_bk[0]), float(c_bk[1]) + 0.120, z_top - 0.015], [float(c_bk[0]), float(c_bk[1]) + 0.155, core.CHEST - 0.08], [float(c_bk[0]), float(c_bk[1]) + 0.180, z_w - 0.04]],
            [0.28, 0.36, 0.40], [0.0, 1.0, 0.0], pt["spider_silk"], thick=0.006,
        ),
        _cyl_part(f"{pref}_scroll_case", [float(c_bk[0]) - 0.09, float(c_bk[1]) + 0.148, z_top - 0.06], [float(c_bk[0]) + 0.11, float(c_bk[1]) + 0.148, z_w + 0.04], 0.028, 0.028, pt["copper"], n=12, rigid_joint="Spine2"),
    ]
    items.append(_compile_garment(f"{pref}_back", "Seer Pathfinder Scroll Case & Rain-Mantle", "back", bp, cult, enforce_nonferrous=True))
    return items


def build_seer_alloy_flux_smith(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 3: `seer_alloy_flux_smith` — Iridescent Ancient Ti-alloy lamellar apron, tinted quartz visor, bismuth gauntlets, cooling collar."""
    items: List[Dict[str, Any]] = []
    pref = f"seer_{s}_smith"
    cult = "order_of_the_needle"

    # HEAD: Dielectric cap + tinted smoky-quartz flux-visor framed in copper & reworked Ti-alloy rivets
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        sculpted_cranium(f"{pref}_cap", pt["ti_alloy"], f_top=1.04, f_bot=0.38, ease=0.016),
        _box_slab(f"{pref}_visor_frame", a_mid + up * (0.44 * h_sp) + fwd * 0.124, left, up, fwd, 0.084, 0.046, 0.014, pt["copper"], rigid_joint="Head"),
        _box_slab(f"{pref}_visor_glass", a_mid + up * (0.44 * h_sp) + fwd * 0.136, left, up, fwd, 0.072, 0.034, 0.008, pt["quartz_visor"], rigid_joint="Head"),
        rosette(f"{pref}_rivet_L", a_mid + up * (0.44 * h_sp) + fwd * 0.130 + left * (-0.082), -left, up, 0.014, pt["bismuth"], n=10, thick=0.008, rigid_joint="Head"),
        rosette(f"{pref}_rivet_R", a_mid + up * (0.44 * h_sp) + fwd * 0.130 + left * (0.082), left, up, 0.014, pt["bismuth"], n=10, thick=0.008, rigid_joint="Head"),
    ]
    items.append(_compile_garment(f"{pref}_head", "Seer Flux-Smith Tinted Quartz Visor Helm", "head", hd, cult, covers_hair=True, covers_face=True, enforce_nonferrous=True))

    # TORSO: Dielectric silk under-tunic + superconductor-coil cooling collar + Ti-alloy lamellar apron & hip flaps
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.KNEE + 0.04
    tp: List[Part] = [
        torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.024, paint=pt["spider_silk"], n=48, rows=14),
        armor.pauldron(f"{pref}_pld_L", L, pt["ti_alloy"], reach=0.34, ease=0.026, flare_end=1.08),
        armor.pauldron(f"{pref}_pld_R", R, pt["ti_alloy"], reach=0.34, ease=0.026, flare_end=1.08),
    ]
    tp.extend(sleeves(f"{pref}_slv", "elbow", 0.024, pt["spider_silk_plain"], ease_end=0.020, rows=8, n=18))
    # Superconductor-coil cooling collar (double stacked copper + Ti-alloy cooling coils around neck/clavicle)
    c_nk = spine_at(z_top + 0.01)
    tp.append(_torus_ring(f"{pref}_cool_coil1", [float(c_nk[0]), float(c_nk[1]) - 0.006, z_top + 0.018], [0.0, -0.15, 0.99], 0.118, 0.018, pt["copper"], rigid_joint="Spine2", n_seg=24, n_tube=10))
    tp.append(_torus_ring(f"{pref}_cool_coil2", [float(c_nk[0]), float(c_nk[1]) - 0.012, z_top - 0.014], [0.0, -0.18, 0.98], 0.145, 0.019, pt["ti_alloy"], rigid_joint="Spine2", n_seg=26, n_tube=10))
    # Chest lamellar bib plate + bismuth heat-sink core
    c_ch = spine_at(core.CHEST)
    tp.append(_box_slab(f"{pref}_bib", [float(c_ch[0]), float(c_ch[1]) - 0.142, core.CHEST - 0.015], [1.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0.0, -1.0, 0.0], 0.112, 0.118, 0.016, pt["ti_lamellar"], rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_heatsink", [float(c_ch[0]), float(c_ch[1]) - 0.158, core.CHEST + 0.010], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.032, pt["bismuth"], n=12, thick=0.012, rigid_joint="Spine2"))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.034, pt["leather"], pt["ti_alloy"], pt["bismuth_teal"]))
    # Iridescent Ti-alloy lamellar smithing apron + split dielectric under-coat
    tp.append(open_split_coat(f"{pref}_side_lames", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["ti_lamellar"], front_gap_rad=0.62, flare_bot=0.095))
    tp.append(pointed_tasset_apron(f"{pref}_lamellar_apron", z_w + 0.005, z_bot - 0.04, y_offset=0.165, width_top=0.155, width_mid=0.185, paint=pt["ti_lamellar"]))
    items.append(_compile_garment(f"{pref}_torso", "Seer Flux-Smith Ti-Alloy Lamellar Apron & Cooling Collar", "torso", tp, cult, enforce_nonferrous=True))

    # GLOVES: Heavy bismuth-inlaid non-ferrous gauntlets
    gl = list(full_gloves(f"{pref}_glv", pt["ti_alloy"], pt["leather_dark"], f0=0.40, ease=0.020, knuckle_paint=pt["bismuth"], ring_paint=pt["copper"]))
    items.append(_compile_garment(f"{pref}_gloves", "Seer Flux-Smith Bismuth-Inlaid Gauntlets", "gloves", gl, cult, enforce_nonferrous=True))

    # LEGS: Heavy dielectric-silk & leather foundry trousers
    lg = list(trousers(f"{pref}_legs", pt["spider_silk_plain"], ease=0.024, bag=0.030))
    items.append(_compile_garment(f"{pref}_legs", "Seer Flux-Smith Dielectric Foundry Trousers", "legs", lg, cult, legged=True, enforce_nonferrous=True))

    # FEET: Bronze-capped non-ferrous workshop boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["bronze"], top=0.40, wraps=2, wrap_paint=pt["copper"], cuff_paint=pt["ti_alloy"]))
    items.append(_compile_garment(f"{pref}_feet", "Seer Flux-Smith Bronze-Capped Boots", "feet", ft, cult, legged=True, enforce_nonferrous=True))

    # BACK: Twin copper-and-Ti superconductor cooling canisters
    c_bk = spine_at(core.CHEST)
    bx, by, bz = float(c_bk[0]), float(c_bk[1]) + 0.135, float(c_bk[2])
    bp: List[Part] = [
        _box_slab(f"{pref}_bk_frame", [bx, by - 0.010, bz], [1.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], 0.110, 0.125, 0.026, pt["leather_dark"], rigid_joint="Spine2"),
        _cyl_part(f"{pref}_can_L", [bx + 0.058, by + 0.024, bz + 0.115], [bx + 0.058, by + 0.024, bz - 0.115], 0.036, 0.036, pt["ti_alloy"], n=14, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_can_R", [bx - 0.058, by + 0.024, bz + 0.115], [bx - 0.058, by + 0.024, bz - 0.115], 0.036, 0.036, pt["copper"], n=14, rigid_joint="Spine2"),
        rosette(f"{pref}_can_bism", [bx, by + 0.038, bz], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0], 0.026, pt["bismuth"], n=12, thick=0.012, rigid_joint="Spine2"),
    ]
    items.append(_compile_garment(f"{pref}_back", "Seer Flux-Smith Superconductor Cooling Canisters", "back", bp, cult, enforce_nonferrous=True))
    return items


def build_seer_extraplanar_ward_hunter(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 4: `seer_extraplanar_ward_hunter` — Heavy bismuth-plated bronze & Ti-alloy breast-disc, quartz-bead face veil, phase-chime baldric."""
    items: List[Dict[str, Any]] = []
    pref = f"seer_{s}_ward"
    cult = "order_of_the_needle"

    # HEAD: Deep dielectric cowl + bismuth-bronze brow circlet + multi-strand quartz-bead face veil
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        hood(f"{pref}_cowl", pt["spider_silk"], ease=0.024),
        rosette(f"{pref}_circ_boss", a_mid + up * (0.66 * h_sp) + fwd * 0.118, fwd, left, 0.020, pt["bismuth"], n=12, thick=0.008, rigid_joint="Head"),
    ]
    # 7 vertical hanging quartz-bead veil strands across face
    for k in range(-3, 4):
        x_off = k * 0.020
        top_p = a_mid + up * (0.56 * h_sp) + fwd * (0.122 - abs(k) * 0.004) + left * x_off
        bot_p = a_mid + up * (0.12 * h_sp) + fwd * (0.126 - abs(k) * 0.004) + left * (x_off * 1.05)
        hd.append(_cyl_part(f"{pref}_veil_{k + 3}", top_p, bot_p, 0.0065, 0.0055, pt["quartz_bead"], n=8, rigid_joint="Head"))
    items.append(_compile_garment(f"{pref}_head", "Seer Ward-Hunter Cowl & Quartz-Bead Face Veil", "head", hd, cult, covers_hair=True, covers_face=True, enforce_nonferrous=True))

    # TORSO: Dielectric tunic + heavy bismuth-plated bronze & Ti-alloy breast-disc + superconducting phase-chime baldric
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.18
    tp: List[Part] = [
        torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.024, paint=pt["spider_silk"], n=48, rows=14),
        armor.pauldron(f"{pref}_pld_L", L, pt["bronze"], reach=0.36, ease=0.026, flare_end=1.10),
        armor.pauldron(f"{pref}_pld_R", R, pt["ti_alloy"], reach=0.36, ease=0.026, flare_end=1.10),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.022, pt["spider_silk_plain"], ease_end=0.018, rows=12, n=20))
    # Heavy bismuth-plated bronze & reworked-alloy breast-disc (3 concentric stepped layers)
    c_ch = spine_at(core.CHEST)
    disc_c = np.array([float(c_ch[0]), float(c_ch[1]) - 0.156, core.CHEST + 0.005], dtype=np.float64)
    tp.append(rosette(f"{pref}_bdisc_outer", disc_c, [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.095, pt["bronze"], n=20, thick=0.016, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_bdisc_mid", disc_c + [0.0, -0.010, 0.0], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.068, pt["ti_alloy"], n=18, thick=0.012, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_bdisc_bism", disc_c + [0.0, -0.018, 0.0], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.036, pt["bismuth"], n=14, thick=0.010, rigid_joint="Spine2"))
    # Superconducting phase-chime baldric (diagonal strap + 5 resonant tubular bronze/bismuth chimes)
    c_w = spine_at(z_w + 0.02)
    b_pts = [
        [float(c_ch[0]) - 0.130, float(c_ch[1]) - 0.095, z_top - 0.018],
        [float(c_ch[0]) - 0.020, float(c_ch[1]) - 0.150, core.CHEST - 0.025],
        [float(c_w[0]) + 0.125, float(c_w[1]) - 0.132, z_w + 0.020],
    ]
    tp.append(_ribbon_strip(f"{pref}_chime_baldric", b_pts, [0.046, 0.050, 0.046], [0.0, -1.0, 0.0], pt["leather_dark"], thick=0.007))
    for ci in range(5):
        u = 0.14 + 0.72 * (ci / 4.0)
        px = b_pts[0][0] * (1.0 - u) + b_pts[2][0] * u
        py = float(c_ch[1]) - 0.164
        pz = (z_top - 0.025) * (1.0 - u) + (z_w + 0.035) * u
        ch_len = 0.055 + 0.008 * (ci % 3)
        tp.append(_cyl_part(f"{pref}_chime_{ci}", [px, py, pz], [px, py, pz - ch_len], 0.008, 0.007, pt["bismuth_teal"] if ci % 2 else pt["bronze"], n=8, rigid_joint="Spine2"))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.034, pt["leather_dark"], pt["bronze"], pt["bismuth"]))
    tp.append(open_split_coat(f"{pref}_coat", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["spider_silk"], front_gap_rad=0.58, flare_bot=0.115))
    tp.append(pointed_tasset_apron(f"{pref}_tasset", z_w + 0.005, z_bot + 0.08, y_offset=0.166, width_top=0.135, width_mid=0.160, paint=pt["ti_lamellar"]))
    items.append(_compile_garment(f"{pref}_torso", "Seer Ward-Hunter Bismuth Breast-Disc & Phase-Chime Baldric", "torso", tp, cult, enforce_nonferrous=True))

    # GLOVES: Reworked-alloy & bismuth vambrace gauntlets
    gl = list(full_gloves(f"{pref}_glv", pt["ti_alloy"], pt["leather_dark"], f0=0.44, ease=0.018, knuckle_paint=pt["bismuth"], ring_paint=pt["bronze"]))
    items.append(_compile_garment(f"{pref}_gloves", "Seer Ward-Hunter Non-Ferrous Vambraces", "gloves", gl, cult, enforce_nonferrous=True))

    # LEGS: Reinforced dielectric-silk hunting trousers
    lg = list(trousers(f"{pref}_legs", pt["slate_plain"], ease=0.022, bag=0.026))
    items.append(_compile_garment(f"{pref}_legs", "Seer Ward-Hunter Dielectric Trousers", "legs", lg, cult, legged=True, enforce_nonferrous=True))

    # FEET: Tall bronze-greaved field boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["bronze"], top=0.48, wraps=2, wrap_paint=pt["ti_alloy"], cuff_paint=pt["bismuth"]))
    items.append(_compile_garment(f"{pref}_feet", "Seer Ward-Hunter Bronze Greave-Boots", "feet", ft, cult, legged=True, enforce_nonferrous=True))

    # BACK: Phase-chime resonance rack & flowing ward-hunter cloak
    c_bk = spine_at(core.CHEST)
    bp: List[Part] = [
        _ribbon_strip(
            f"{pref}_cloak",
            [
                [float(c_bk[0]), float(c_bk[1]) + 0.122, z_top - 0.015],
                [float(c_bk[0]), float(c_bk[1]) + 0.160, core.CHEST - 0.08],
                [float(c_bk[0]), float(c_bk[1]) + 0.200, z_w - 0.10],
                [float(c_bk[0]), float(c_bk[1]) + 0.235, z_bot + 0.02],
            ],
            [0.26, 0.36, 0.44, 0.52], [0.0, 1.0, 0.0], pt["spider_silk"], thick=0.007,
        ),
        _cyl_part(f"{pref}_rack_bar", [float(c_bk[0]) - 0.12, float(c_bk[1]) + 0.142, core.CHEST + 0.06], [float(c_bk[0]) + 0.12, float(c_bk[1]) + 0.142, core.CHEST + 0.06], 0.010, 0.010, pt["bronze"], n=8, rigid_joint="Spine2"),
    ]
    items.append(_compile_garment(f"{pref}_back", "Seer Ward-Hunter Cloak & Resonance Rack", "back", bp, cult, enforce_nonferrous=True))
    return items


def build_seer_vothic_delegation_attache(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 5: `seer_vothic_delegation_attache` — Officially unbadged slate-and-copper dielectric mantle w/ subtle Vothic crimson/ochre trim."""
    items: List[Dict[str, Any]] = []
    pref = f"seer_{s}_voth"
    cult = "order_of_the_needle"

    # HEAD: Officially unbadged subtle copper temple-pin (leaves hair open & diplomatic)
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        rosette(f"{pref}_pin_L", a_mid + up * (0.42 * h_sp) + left * (-0.090), -left, up, 0.010, pt["copper"], n=10, thick=0.005, rigid_joint="Head"),
        rosette(f"{pref}_pin_R", a_mid + up * (0.42 * h_sp) + left * (0.090), left, up, 0.010, pt["copper"], n=10, thick=0.005, rigid_joint="Head"),
    ]
    items.append(_compile_garment(f"{pref}_head", "Seer Vothic Attache Unbadged Copper Ear-Pins", "head", hd, cult, covers_hair=False, enforce_nonferrous=True))

    # TORSO: Slate-and-copper dielectric mantle lined with subtle Vothic crimson/ochre trim
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.14
    tp: List[Part] = [
        torso_tube(f"{pref}_tunic", z_top, z_w - 0.02, ease=0.022, paint=pt["slate_mantle"], n=48, rows=14),
        collar_disc(f"{pref}_mantle_col", 0.155, pt["slate_mantle"], drop=0.105, rows=8, n=44),
        collar_disc(f"{pref}_voth_piping", 0.162, pt["voth_trim"], drop=0.110, rows=4, n=44, z_off=-0.008),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.022, pt["slate_mantle"], ease_end=0.020, rows=12, n=20))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.028, pt["leather_dark"], pt["copper"], None))
    tp.append(open_split_coat(f"{pref}_coat", z_w + 0.005, z_bot, ease=0.024, p_coat=pt["slate_mantle"], front_gap_rad=0.48, flare_bot=0.118))
    tp.append(pointed_tasset_apron(f"{pref}_voth_lining", z_w + 0.005, z_bot + 0.08, y_offset=0.160, width_top=0.115, width_mid=0.135, paint=pt["voth_trim"]))
    # Slim diplomatic courier folio on left hip (+X)
    c_hip = spine_at(z_w)
    tp.append(_box_slab(f"{pref}_folio", [float(c_hip[0]) + 0.178, float(c_hip[1]) - 0.022, z_w - 0.095], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], [1.0, 0.0, 0.0], 0.058, 0.072, 0.015, pt["leather_dark"], rigid_joint="Hips"))
    items.append(_compile_garment(f"{pref}_torso", "Seer Vothic Attache Slate-Copper Diplomatic Mantle", "torso", tp, cult, enforce_nonferrous=True))

    # GLOVES: Fine slate silk & dark leather diplomatic gloves w/ copper cuffs
    gl = list(full_gloves(f"{pref}_glv", pt["slate_plain"], pt["leather_dark"], f0=0.68, ease=0.014, ring_paint=pt["copper"]))
    items.append(_compile_garment(f"{pref}_gloves", "Seer Vothic Attache Slate Diplomatic Gloves", "gloves", gl, cult, enforce_nonferrous=True))

    # LEGS: Tailored slate diplomatic trousers
    lg = list(trousers(f"{pref}_legs", pt["slate_plain"], ease=0.020, bag=0.022))
    items.append(_compile_garment(f"{pref}_legs", "Seer Vothic Attache Tailored Trousers", "legs", lg, cult, legged=True, enforce_nonferrous=True))

    # FEET: Low-profile polished dark leather court boots w/ copper trim
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather_dark"], top=0.30, wraps=2, wrap_paint=pt["copper"], cuff_paint=pt["voth_trim"]))
    items.append(_compile_garment(f"{pref}_feet", "Seer Vothic Attache Diplomatic Boots", "feet", ft, cult, legged=True, enforce_nonferrous=True))

    # BACK: Draped slate diplomatic mantle w/ subtle Vothic crimson-ochre trim
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(
        f"{pref}_mantle_bk",
        [
            [float(c_bk[0]), float(c_bk[1]) + 0.118, z_top - 0.015],
            [float(c_bk[0]), float(c_bk[1]) + 0.152, core.CHEST - 0.08],
            [float(c_bk[0]), float(c_bk[1]) + 0.185, z_w - 0.10],
            [float(c_bk[0]), float(c_bk[1]) + 0.210, z_bot + 0.06],
        ],
        [0.26, 0.34, 0.40, 0.46], [0.0, 1.0, 0.0], pt["slate_mantle"], thick=0.006,
    )]
    items.append(_compile_garment(f"{pref}_back", "Seer Vothic Attache Draped Diplomatic Mantle", "back", bp, cult, enforce_nonferrous=True))
    return items


def build_hero_seer_datacenter_archivist(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 6: `hero_seer_datacenter_archivist` — Flowing dielectric-silk & memory-metal filigree mantle, floating superconducting-ring & bismuth astrolabe circlet, punch-tape sash."""
    items: List[Dict[str, Any]] = []
    pref = f"seer_{s}_arch"
    cult = "order_of_the_needle"

    # HEAD: Floating superconducting-ring & bismuth astrolabe circlet (leaves hair visible)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    halo_c = a_mid + up * (0.82 * h_sp) + bk * 0.025
    hd: List[Part] = [
        # Brow circlet band + iridescent bismuth central astrolabe node
        _torus_ring(f"{pref}_circlet_band", a_mid + up * (0.68 * h_sp) - fwd * 0.004, up, 0.104, 0.008, pt["gold_mem"], rigid_joint="Head", n_seg=24, n_tube=8),
        rosette(f"{pref}_brow_gold", a_mid + up * (0.68 * h_sp) + fwd * 0.108, fwd, left, 0.018, pt["gold_mem"], n=12, thick=0.008, rigid_joint="Head"),
        rosette(f"{pref}_brow_bism", a_mid + up * (0.68 * h_sp) + fwd * 0.114, fwd, left, 0.010, pt["bismuth"], n=10, thick=0.006, rigid_joint="Head"),
        # Twin superconducting astrolabe rings behind crown, bridged cleanly by radial struts to circlet
        _torus_ring(f"{pref}_halo_outer", halo_c, fwd, 0.172, 0.009, pt["gold_mem"], rigid_joint="Head", n_seg=30, n_tube=8),
        _torus_ring(f"{pref}_halo_inner", halo_c + fwd * 0.006, fwd * 0.92 + up * 0.39, 0.130, 0.007, pt["ti_alloy"], rigid_joint="Head", n_seg=26, n_tube=8),
        _cyl_part(f"{pref}_strut_L", a_mid + up * (0.68 * h_sp) + left * (-0.102), halo_c + left * (-0.170), 0.005, 0.005, pt["gold_mem"], n=6, rigid_joint="Head"),
        _cyl_part(f"{pref}_strut_R", a_mid + up * (0.68 * h_sp) + left * (0.102), halo_c + left * (0.170), 0.005, 0.005, pt["gold_mem"], n=6, rigid_joint="Head"),
        _cyl_part(f"{pref}_strut_top", a_mid + up * (0.98 * h_sp) + bk * 0.015, halo_c + up * 0.170, 0.005, 0.005, pt["gold_mem"], n=6, rigid_joint="Head"),
    ]
    # 7 floating bismuth crystal nodes orbiting the outer superconducting ring
    for k in range(7):
        ang = math.radians(-84.0 + 168.0 * (k / 6.0))
        nc = halo_c + fwd * 0.008 + left * (math.sin(ang) * 0.175) + up * (math.cos(ang) * 0.175)
        hd.append(rosette(f"{pref}_node_{k}", nc, fwd, left, 0.016, pt["bismuth"] if k % 2 == 0 else pt["bismuth_teal"], n=10, thick=0.010, rigid_joint="Head"))
    items.append(_compile_garment(f"{pref}_head", "Datacenter Archivist Superconducting Astrolabe Circlet", "head", hd, cult, covers_hair=False, enforce_nonferrous=True))

    # TORSO: Flowing dielectric-silk & memory-metal filigree mantle + wide bell sleeves + sweeping gown + punch-tape sash
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_hem = core.ANKLE + 0.04
    tp: List[Part] = [
        torso_tube(f"{pref}_bodice", z_top, z_w - 0.02, ease=0.022, paint=pt["spider_silk_gold"], n=48, rows=14),
        collar_disc(f"{pref}_mantle", 0.178, pt["spider_silk_gold"], drop=0.135, rows=9, n=48),
        collar_disc(f"{pref}_filigree_rim", 0.186, pt["gold_mem"], drop=0.140, rows=4, n=48, z_off=-0.010),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.030, pt["spider_silk_gold"], ease_end=0.076, rows=14, n=24, wide=True))
    # Punch-tape sash crossing chest & cascading down front-left with copper reel-spools
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    tape_pts = [
        [float(c_ch[0]) + 0.130, float(c_ch[1]) - 0.098, z_top - 0.016],
        [float(c_ch[0]) + 0.010, float(c_ch[1]) - 0.150, core.CHEST - 0.010],
        [float(c_w[0]) - 0.110, float(c_w[1]) - 0.138, z_w + 0.020],
        [float(c_w[0]) - 0.125, float(c_w[1]) - 0.175, z_w - 0.28],
        [float(c_w[0]) - 0.138, float(c_w[1]) - 0.210, z_hem + 0.12],
    ]
    tp.append(_ribbon_strip(f"{pref}_punch_sash", tape_pts, [0.062, 0.066, 0.064, 0.068, 0.068], [0.0, -1.0, 0.0], pt["punch_tape"], thick=0.006, cloth_layer=2))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.030, pt["gold_mem"], pt["bismuth"], pt["nephrite"]))
    tp.extend(sweeping_bell_gown(f"{pref}_gown", z_w + 0.005, z_hem, ease=0.024, p_outer=pt["spider_silk_gold"], p_inner_panel=pt["spider_pale"], flare_bot=0.195))
    items.append(_compile_garment(f"{pref}_torso", "Datacenter Archivist Memory-Metal Filigree Mantle & Punch-Tape Sash", "torso", tp, cult, enforce_nonferrous=True))

    # GLOVES: Memory-metal filigree cuffs & fine dielectric-silk gloves
    gl = list(full_gloves(f"{pref}_glv", pt["gold_mem"], pt["spider_pale"], f0=0.72, ease=0.014, ring_paint=pt["bismuth"]))
    items.append(_compile_garment(f"{pref}_gloves", "Datacenter Archivist Filigree Cuffs", "gloves", gl, cult, enforce_nonferrous=True))

    # LEGS: Flowing dielectric-silk under-trousers
    lg = list(trousers(f"{pref}_legs", pt["spider_silk_plain"], ease=0.022, bag=0.026))
    items.append(_compile_garment(f"{pref}_legs", "Datacenter Archivist Silk Under-Trousers", "legs", lg, cult, legged=True, enforce_nonferrous=True))

    # FEET: Gilded copper-and-silk sanctum boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["gold_mem"], top=0.24, wraps=2, wrap_paint=pt["bismuth"], cuff_paint=pt["spider_silk_gold"]))
    items.append(_compile_garment(f"{pref}_feet", "Datacenter Archivist Sanctum Boots", "feet", ft, cult, legged=True, enforce_nonferrous=True))

    # BACK: Sweeping dielectric-silk & filigree train + twin vertical copper punch-tape spools
    c_bk = spine_at(core.CHEST)
    bp: List[Part] = [
        _ribbon_strip(
            f"{pref}_train",
            [
                [float(c_bk[0]), float(c_bk[1]) + 0.125, z_top - 0.015],
                [float(c_bk[0]), float(c_bk[1]) + 0.165, core.CHEST - 0.10],
                [float(c_bk[0]), float(c_bk[1]) + 0.215, z_w - 0.12],
                [float(c_bk[0]), float(c_bk[1]) + 0.280, z_hem + 0.02],
            ],
            [0.30, 0.44, 0.56, 0.70], [0.0, 1.0, 0.0], pt["spider_silk_gold"], thick=0.007,
        ),
        _cyl_part(f"{pref}_spool_L", [float(c_bk[0]) + 0.075, float(c_bk[1]) + 0.140, core.CHEST + 0.08], [float(c_bk[0]) + 0.075, float(c_bk[1]) + 0.140, core.CHEST - 0.06], 0.024, 0.024, pt["gold_mem"], n=12, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_spool_R", [float(c_bk[0]) - 0.075, float(c_bk[1]) + 0.140, core.CHEST + 0.08], [float(c_bk[0]) - 0.075, float(c_bk[1]) + 0.140, core.CHEST - 0.06], 0.024, 0.024, pt["gold_mem"], n=12, rigid_joint="Spine2"),
    ]
    items.append(_compile_garment(f"{pref}_back", "Datacenter Archivist Filigree Train & Tape Spools", "back", bp, cult, enforce_nonferrous=True))
    return items


def build_pc_seer_wayfinder(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 7: `pc_seer_wayfinder` — Playable Compass-Seer in copper-riveted leather & silk travel coat, non-ferrous bracers, bismuth plumb-bob baldric."""
    items: List[Dict[str, Any]] = []
    pref = f"seer_{s}_wayf"
    cult = "order_of_the_needle"

    # HEAD: Copper-ringed frontier circlet w/ nephrite declination drop (leaves PC hair fully visible)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        rosette(f"{pref}_brow_cu", a_mid + up * (0.64 * h_sp) + fwd * 0.112, fwd, left, 0.015, pt["copper"], n=12, thick=0.007, rigid_joint="Head"),
        rosette(f"{pref}_brow_jade", a_mid + up * (0.64 * h_sp) + fwd * 0.118, fwd, left, 0.009, pt["nephrite"], n=10, thick=0.006, rigid_joint="Head"),
        rosette(f"{pref}_ear_L", a_mid + up * (0.30 * h_sp) + left * (-0.090), -left, up, 0.012, pt["copper"], n=10, thick=0.005, rigid_joint="Head"),
        rosette(f"{pref}_ear_R", a_mid + up * (0.30 * h_sp) + left * (0.090), left, up, 0.012, pt["copper"], n=10, thick=0.005, rigid_joint="Head"),
    ]
    items.append(_compile_garment(f"{pref}_head", "Compass-Seer Wayfinder Copper & Nephrite Circlet", "head", hd, cult, covers_hair=False, enforce_nonferrous=True))

    # TORSO: Copper-riveted leather & dielectric silk travel coat + bismuth plumb-bob baldric + belt compass-case
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.14
    tp: List[Part] = [
        torso_tube(f"{pref}_coat_top", z_top, z_w - 0.02, ease=0.024, paint=pt["leather"], n=48, rows=14),
        collar_disc(f"{pref}_collar", 0.142, pt["spider_silk"], drop=0.088, rows=7, n=42),
        armor.pauldron(f"{pref}_pld_L", L, pt["ti_alloy"], reach=0.32, ease=0.026, flare_end=1.08),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.022, pt["spider_silk"], ease_end=0.018, rows=12, n=20))
    # Bismuth plumb-bob baldric across chest
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    b_pts = [
        [float(c_ch[0]) - 0.128, float(c_ch[1]) - 0.098, z_top - 0.020],
        [float(c_ch[0]) - 0.008, float(c_ch[1]) - 0.148, core.CHEST - 0.010],
        [float(c_w[0]) + 0.120, float(c_w[1]) - 0.130, z_w + 0.022],
    ]
    tp.append(_ribbon_strip(f"{pref}_baldric", b_pts, [0.044, 0.048, 0.044], [0.0, -1.0, 0.0], pt["leather_dark"], thick=0.007))
    # Hanging iridescent bismuth plumb-bob & copper astrolabe ring on chest
    pb_c = np.array([float(c_ch[0]) - 0.022, float(c_ch[1]) - 0.162, core.CHEST - 0.012], dtype=np.float64)
    tp.append(_torus_ring(f"{pref}_plumb_ring", pb_c + [0.0, 0.004, 0.028], [0.0, -1.0, 0.0], 0.024, 0.0045, pt["copper"], rigid_joint="Spine2", n_seg=16, n_tube=6))
    tp.append(_cyl_part(f"{pref}_plumb_bob", pb_c + [0.0, 0.0, 0.014], pb_c + [0.0, 0.0, -0.048], 0.020, 0.003, pt["bismuth"], n=10, rigid_joint="Spine2"))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.032, pt["leather_dark"], pt["copper"], pt["bismuth"]))
    tp.append(open_split_coat(f"{pref}_coat_bot", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["leather"], front_gap_rad=0.56, flare_bot=0.125))
    tp.append(pointed_tasset_apron(f"{pref}_silk_panel", z_w + 0.005, z_bot + 0.08, y_offset=0.162, width_top=0.128, width_mid=0.152, paint=pt["spider_silk"]))
    # Copper compass-case at left hip (+X)
    c_hip = spine_at(z_w)
    tp.append(rosette(f"{pref}_hip_comp", [float(c_hip[0]) + 0.178, float(c_hip[1]) - 0.035, z_w - 0.072], [0.95, -0.30, 0.0], [0.0, 0.0, 1.0], 0.046, pt["copper"], n=16, thick=0.014, rigid_joint="Hips"))
    tp.append(rosette(f"{pref}_hip_comp_b", [float(c_hip[0]) + 0.186, float(c_hip[1]) - 0.038, z_w - 0.072], [0.95, -0.30, 0.0], [0.0, 0.0, 1.0], 0.022, pt["bismuth_teal"], n=12, thick=0.010, rigid_joint="Hips"))
    items.append(_compile_garment(f"{pref}_torso", "Compass-Seer Wayfinder Riveted Coat & Plumb-Bob Baldric", "torso", tp, cult, enforce_nonferrous=True))

    # GLOVES: Reworked non-ferrous titanium-alloy & copper bracers over leather riding gloves
    gl = list(full_gloves(f"{pref}_glv", pt["ti_alloy"], pt["leather_dark"], f0=0.46, ease=0.018, knuckle_paint=pt["copper"], ring_paint=pt["bismuth"]))
    items.append(_compile_garment(f"{pref}_gloves", "Compass-Seer Wayfinder Non-Ferrous Bracers", "gloves", gl, cult, enforce_nonferrous=True))

    # LEGS: Rugged slate-and-leather frontier riding trousers
    lg = list(trousers(f"{pref}_legs", pt["slate_plain"], ease=0.022, bag=0.028))
    items.append(_compile_garment(f"{pref}_legs", "Compass-Seer Wayfinder Frontier Breeches", "legs", lg, cult, legged=True, enforce_nonferrous=True))

    # FEET: Copper-riveted leather frontier wayfinder boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather"], top=0.42, wraps=3, wrap_paint=pt["copper"], cuff_paint=pt["ti_alloy"]))
    items.append(_compile_garment(f"{pref}_feet", "Compass-Seer Wayfinder Riveted Boots", "feet", ft, cult, legged=True, enforce_nonferrous=True))

    # BACK: Compact copper-framed frontier pack + rolled dielectric bivouac-silk
    c_bk = spine_at(core.CHEST)
    bx, by, bz = float(c_bk[0]), float(c_bk[1]) + 0.142, float(c_bk[2])
    bp: List[Part] = [
        _box_slab(f"{pref}_pack", [bx, by, bz], [1.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], 0.105, 0.120, 0.042, pt["leather"], rigid_joint="Spine2"),
        _cyl_part(f"{pref}_bedroll", [bx - 0.125, by + 0.018, bz + 0.135], [bx + 0.125, by + 0.018, bz + 0.135], 0.036, 0.036, pt["spider_silk"], n=12, rigid_joint="Spine2"),
        rosette(f"{pref}_pack_clasp", [bx, by + 0.046, bz + 0.02], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0], 0.024, pt["copper"], n=12, thick=0.010, rigid_joint="Spine2"),
    ]
    items.append(_compile_garment(f"{pref}_back", "Compass-Seer Wayfinder Frontier Pack & Silk Roll", "back", bp, cult, enforce_nonferrous=True))
    return items


# ===========================================================================================================
# 6. COURT OF THE AMBER SEAL / KURI-AMPALA (`amber_seal`, 3 M+F TIERS = 36 GLBs)
# ===========================================================================================================

def build_as_seal_bank_actuary(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 1: `as_seal_bank_actuary` — Tailored cobalt-and-ivory double-breasted coat, amber bulla neck-seal, pleated trousers, draped banking turban."""
    items: List[Dict[str, Any]] = []
    pref = f"as_{s}_act"
    cult = "amber_seal"

    # HEAD: Sculpted draped banking turban (`draped_turban()` from sculpted_hero_kit.py!)
    hd = draped_turban(f"{pref}_turban", pt["cobalt_coat"], pt["burgundy_velvet"], pt["gold"], pt["amber_glow"], width_scale=1.06, height_scale=1.12)
    items.append(_compile_garment(f"{pref}_head", "Amber Seal Actuary Draped Banking Turban", "head", hd, cult, covers_hair=True))

    # TORSO: Tailored cobalt-and-ivory double-breasted counting-house coat + amber bulla neck-seal + tiraz arm-bands
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.16
    tp: List[Part] = [
        torso_tube(f"{pref}_coat_top", z_top, z_w - 0.02, ease=0.024, paint=pt["cobalt_coat"], n=48, rows=14),
        collar_disc(f"{pref}_ivory_lapel", 0.138, pt["ivory_waistcoat"], drop=0.088, rows=7, n=42),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.024, pt["cobalt_coat"], ease_end=0.022, rows=12, n=20))
    tp.extend(armbands(f"{pref}_tiraz", pt["tiraz_gold"], f=0.45, w=0.042))
    # Double-breasted paktong-silver button rows + glowing fossil-amber bulla neck-seal
    c_ch = spine_at(core.CHEST)
    for row_i, z_b in enumerate((core.CHEST + 0.04, core.CHEST - 0.02, core.CHEST - 0.08)):
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            tp.append(rosette(f"{pref}_btn_{row_i}_{tag}", [float(c_ch[0]) + sgn * 0.052, float(c_ch[1]) - 0.146, z_b], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.011, pt["paktong"], n=10, thick=0.006, rigid_joint="Spine2"))
    # Glowing fossil-amber bulla neck-seal medallion suspended on paktong chain
    bulla_c = np.array([float(c_ch[0]), float(c_ch[1]) - 0.156, core.CHEST + 0.032], dtype=np.float64)
    tp.append(rosette(f"{pref}_bulla_rim", bulla_c, [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.038, pt["paktong"], n=16, thick=0.014, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_bulla_amb", bulla_c + [0.0, -0.009, 0.0], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.026, pt["amber_glow"], n=14, thick=0.012, rigid_joint="Spine2"))
    tp.extend(_waist_belt(f"{pref}_sash", z_w, 0.034, pt["burgundy_velvet"], pt["paktong"], pt["amber_glow"]))
    tp.append(open_split_coat(f"{pref}_coat_bot", z_w + 0.005, z_bot, ease=0.026, p_coat=pt["cobalt_coat"], front_gap_rad=0.52, flare_bot=0.125))
    tp.append(pointed_tasset_apron(f"{pref}_ivory_panel", z_w + 0.005, z_bot + 0.14, y_offset=0.160, width_top=0.130, width_mid=0.148, paint=pt["ivory_waistcoat"]))
    # Slim ledger case on left hip
    c_hip = spine_at(z_w)
    tp.append(_box_slab(f"{pref}_ledger", [float(c_hip[0]) + 0.180, float(c_hip[1]) - 0.025, z_w - 0.095], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0], [1.0, 0.0, 0.0], 0.058, 0.074, 0.020, pt["burgundy_velvet"], rigid_joint="Hips"))
    items.append(_compile_garment(f"{pref}_torso", "Amber Seal Actuary Double-Breasted Coat & Bulla Seal", "torso", tp, cult))

    # GLOVES: Gold-embroidered tiraz cuffs & ivory counting-house gloves
    gl = list(full_gloves(f"{pref}_glv", pt["tiraz_gold"], pt["ivory_waistcoat"], f0=0.66, ease=0.015, ring_paint=pt["paktong"]))
    items.append(_compile_garment(f"{pref}_gloves", "Amber Seal Actuary Tiraz Cuffs & Gloves", "gloves", gl, cult))

    # LEGS: Pleated cobalt-slate banking trousers
    lg = list(trousers(f"{pref}_legs", pt["cobalt_dark"], ease=0.026, bag=0.042))
    items.append(_compile_garment(f"{pref}_legs", "Amber Seal Actuary Pleated Trousers", "legs", lg, cult, legged=True))

    # FEET: Polished burgundy-dark counting-house boots w/ paktong buckles
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["burgundy_plain"], top=0.32, wraps=2, wrap_paint=pt["paktong"], cuff_paint=pt["tiraz_gold"]))
    items.append(_compile_garment(f"{pref}_feet", "Amber Seal Actuary Counting-House Boots", "feet", ft, cult, legged=True))

    # BACK: Tailored cobalt-velvet half-capelet w/ gold tiraz border
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(
        f"{pref}_capelet",
        [[float(c_bk[0]), float(c_bk[1]) + 0.120, z_top - 0.015], [float(c_bk[0]), float(c_bk[1]) + 0.152, core.CHEST - 0.08], [float(c_bk[0]), float(c_bk[1]) + 0.175, z_w - 0.06]],
        [0.26, 0.34, 0.40], [0.0, 1.0, 0.0], pt["burgundy_velvet"], thick=0.006,
    )]
    items.append(_compile_garment(f"{pref}_back", "Amber Seal Actuary Burgundy-Velvet Capelet", "back", bp, cult))
    return items


def build_as_bottomry_underwriter(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 2: `as_bottomry_underwriter` — Weatherproof oil-silk maritime overcoat w/ crimson-gold tiraz trim, brass scroll-tubes & wax-seal baldric."""
    items: List[Dict[str, Any]] = []
    pref = f"as_{s}_und"
    cult = "amber_seal"

    # HEAD: Sculpted draped maritime turban (`draped_turban()` from sculpted_hero_kit.py!)
    hd = draped_turban(f"{pref}_turban", pt["burgundy_velvet"], pt["cobalt_coat"], pt["gold"], pt["amber_glow"], width_scale=1.08, height_scale=1.10)
    items.append(_compile_garment(f"{pref}_head", "Amber Seal Underwriter Draped Maritime Turban", "head", hd, cult, covers_hair=True))

    # TORSO: Weatherproof oil-silk overcoat w/ crimson-gold tiraz trim + wax-seal baldric + hip brass scroll-tubes
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.10
    tp: List[Part] = [
        torso_tube(f"{pref}_overcoat", z_top, z_w - 0.02, ease=0.026, paint=pt["oil_silk"], n=48, rows=14),
        collar_disc(f"{pref}_storm_col", 0.152, pt["burgundy_velvet"], drop=0.095, rows=8, n=44),
        collar_disc(f"{pref}_tiraz_rim", 0.160, pt["tiraz_gold"], drop=0.100, rows=4, n=44, z_off=-0.008),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.026, pt["oil_silk"], ease_end=0.022, rows=12, n=20))
    tp.extend(armbands(f"{pref}_tiraz_arm", pt["tiraz_gold"], f=0.42, w=0.045))
    # Wax-seal baldric studded with 3 hanging fossil-amber wax bullae
    c_ch = spine_at(core.CHEST)
    c_w = spine_at(z_w + 0.02)
    b_pts = [
        [float(c_ch[0]) + 0.130, float(c_ch[1]) - 0.098, z_top - 0.020],
        [float(c_ch[0]) + 0.012, float(c_ch[1]) - 0.152, core.CHEST - 0.010],
        [float(c_w[0]) - 0.125, float(c_w[1]) - 0.132, z_w + 0.022],
    ]
    tp.append(_ribbon_strip(f"{pref}_wax_baldric", b_pts, [0.048, 0.052, 0.048], [0.0, -1.0, 0.0], pt["leather_wax"], thick=0.007))
    for wi in range(3):
        u = 0.22 + 0.56 * (wi / 2.0)
        wx = b_pts[0][0] * (1.0 - u) + b_pts[2][0] * u
        wy = float(c_ch[1]) - 0.162
        wz = (z_top - 0.024) * (1.0 - u) + (z_w + 0.030) * u
        tp.append(rosette(f"{pref}_bulla_ring_{wi}", [wx, wy, wz], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.026, pt["brass"], n=14, thick=0.010, rigid_joint="Spine2"))
        tp.append(rosette(f"{pref}_bulla_wax_{wi}", [wx, wy - 0.008, wz], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.018, pt["amber_glow"] if wi == 1 else pt["amber_wax"], n=12, thick=0.009, rigid_joint="Spine2"))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.034, pt["leather_dark"], pt["brass"], pt["amber_glow"]))
    tp.append(open_split_coat(f"{pref}_coat_bot", z_w + 0.005, z_bot, ease=0.028, p_coat=pt["oil_silk"], front_gap_rad=0.54, flare_bot=0.135))
    tp.append(pointed_tasset_apron(f"{pref}_tiraz_front", z_w + 0.005, z_bot + 0.12, y_offset=0.164, width_top=0.130, width_mid=0.155, paint=pt["burgundy_velvet"]))
    # Twin horizontal brass charter scroll-tubes at right hip (-X)
    c_hip = spine_at(z_w)
    tp.append(_cyl_part(f"{pref}_hip_tube1", [float(c_hip[0]) - 0.184, float(c_hip[1]) - 0.095, z_w - 0.068], [float(c_hip[0]) - 0.184, float(c_hip[1]) + 0.095, z_w - 0.068], 0.022, 0.022, pt["brass"], n=12, rigid_joint="Hips"))
    tp.append(_cyl_part(f"{pref}_hip_tube2", [float(c_hip[0]) - 0.188, float(c_hip[1]) - 0.088, z_w - 0.118], [float(c_hip[0]) - 0.188, float(c_hip[1]) + 0.088, z_w - 0.118], 0.020, 0.020, pt["paktong"], n=12, rigid_joint="Hips"))
    items.append(_compile_garment(f"{pref}_torso", "Amber Seal Underwriter Oil-Silk Overcoat & Wax-Seal Baldric", "torso", tp, cult))

    # GLOVES: Weatherproof oiled-leather gloves w/ crimson-gold tiraz cuffs
    gl = list(full_gloves(f"{pref}_glv", pt["tiraz_gold"], pt["leather_dark"], f0=0.56, ease=0.016, ring_paint=pt["brass"]))
    items.append(_compile_garment(f"{pref}_gloves", "Amber Seal Underwriter Tiraz Maritime Gauntlets", "gloves", gl, cult))

    # LEGS: Deep cobalt weatherproof oil-silk trousers
    lg = list(trousers(f"{pref}_legs", pt["cobalt_dark"], ease=0.024, bag=0.032))
    items.append(_compile_garment(f"{pref}_legs", "Amber Seal Underwriter Oil-Silk Trousers", "legs", lg, cult, legged=True))

    # FEET: Tall maritime waxed-leather & brass-buckled deck boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["leather_wax"], top=0.42, wraps=3, wrap_paint=pt["brass"], cuff_paint=pt["tiraz_gold"]))
    items.append(_compile_garment(f"{pref}_feet", "Amber Seal Underwriter Maritime Deck Boots", "feet", ft, cult, legged=True))

    # BACK: Twin angled brass scroll-tubes over weatherproof oil-silk shoulder cape
    c_bk = spine_at(core.CHEST)
    bp: List[Part] = [
        _ribbon_strip(
            f"{pref}_cape",
            [[float(c_bk[0]), float(c_bk[1]) + 0.122, z_top - 0.015], [float(c_bk[0]), float(c_bk[1]) + 0.158, core.CHEST - 0.08], [float(c_bk[0]), float(c_bk[1]) + 0.185, z_w - 0.06]],
            [0.28, 0.36, 0.42], [0.0, 1.0, 0.0], pt["oil_silk"], thick=0.006,
        ),
        _cyl_part(f"{pref}_bk_tube1", [float(c_bk[0]) - 0.09, float(c_bk[1]) + 0.152, z_top - 0.05], [float(c_bk[0]) + 0.11, float(c_bk[1]) + 0.152, z_w + 0.04], 0.025, 0.025, pt["brass"], n=12, rigid_joint="Spine2"),
        _cyl_part(f"{pref}_bk_tube2", [float(c_bk[0]) - 0.11, float(c_bk[1]) + 0.152, z_top - 0.11], [float(c_bk[0]) + 0.09, float(c_bk[1]) + 0.152, z_w - 0.02], 0.023, 0.023, pt["brass"], n=12, rigid_joint="Spine2"),
    ]
    items.append(_compile_garment(f"{pref}_back", "Amber Seal Underwriter Brass Scroll-Tubes & Oil-Silk Cape", "back", bp, cult))
    return items


def build_as_paktong_vault_warden(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tier 3: `as_paktong_vault_warden` — Brushed paktong-silver scale cuirass over deep cobalt-velvet surcoat, wide-brimmed paktong-and-amber sentinel helm, armored gauntlets."""
    items: List[Dict[str, Any]] = []
    pref = f"as_{s}_wrd"
    cult = "amber_seal"

    # HEAD: Wide-brimmed paktong-and-amber sentinel helm
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    hd: List[Part] = [
        sculpted_cranium(f"{pref}_helm_dome", pt["paktong"], f_top=1.08, f_bot=0.46, ease=0.018),
        brim(f"{pref}_helm_brim", 0.52, 0.115, pt["paktong"], ease=0.020, rows=6, n=42, droop=0.032),
        rosette(f"{pref}_crest_gold", a_mid + up * (0.76 * h_sp) + fwd * 0.122, fwd, left, 0.028, pt["gold"], n=14, thick=0.012, rigid_joint="Head"),
        rosette(f"{pref}_crest_amb", a_mid + up * (0.76 * h_sp) + fwd * 0.130, fwd, left, 0.018, pt["amber_glow"], n=12, thick=0.010, rigid_joint="Head"),
    ]
    # Paktong cheek-guards flanking jaw
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        cg = a_mid + up * (0.28 * h_sp) + left * (sgn * 0.095) + fwd * 0.022
        hd.append(_box_slab(f"{pref}_cheek_{tag}", cg, fwd, up, left * sgn, 0.032, 0.052, 0.008, pt["paktong"], rigid_joint="Head"))
    items.append(_compile_garment(f"{pref}_head", "Amber Seal Vault Warden Paktong-Amber Sentinel Helm", "head", hd, cult, covers_hair=True))

    # TORSO: Brushed paktong-silver scale cuirass + gorget + pauldrons over deep cobalt-velvet surcoat
    z_top = core.TOP - 0.010
    z_w = core.WAIST
    z_bot = core.ANKLE + 0.18
    tp: List[Part] = [
        torso_tube(f"{pref}_cuirass", z_top, z_w - 0.02, ease=0.026, paint=pt["paktong_scale"], n=48, rows=14),
        armor.gorget_guard(f"{pref}_gorget", pt["paktong"], pt["gold"], ease=0.026),
        armor.pauldron(f"{pref}_pld_L", L, pt["paktong"], reach=0.38, ease=0.028, flare_end=1.12),
        armor.pauldron(f"{pref}_pld_R", R, pt["paktong"], reach=0.38, ease=0.028, flare_end=1.12),
    ]
    tp.extend(sleeves(f"{pref}_slv", "wrist", 0.022, pt["cobalt_surcoat"], ease_end=0.018, rows=12, n=20))
    # Chest Amber-Seal bulla boss riveted onto paktong scale cuirass
    c_ch = spine_at(core.CHEST)
    tp.append(rosette(f"{pref}_chest_gold", [float(c_ch[0]), float(c_ch[1]) - 0.156, core.CHEST + 0.015], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.044, pt["gold"], n=16, thick=0.014, rigid_joint="Spine2"))
    tp.append(rosette(f"{pref}_chest_amb", [float(c_ch[0]), float(c_ch[1]) - 0.165, core.CHEST + 0.015], [0.0, -1.0, 0.0], [1.0, 0.0, 0.0], 0.028, pt["amber_glow"], n=14, thick=0.012, rigid_joint="Spine2"))
    tp.extend(_waist_belt(f"{pref}_belt", z_w, 0.036, pt["leather_dark"], pt["paktong"], pt["amber_glow"]))
    # Deep cobalt-velvet split surcoat + burgundy-gold tiraz front tabard
    tp.append(open_split_coat(f"{pref}_surcoat", z_w + 0.005, z_bot, ease=0.028, p_coat=pt["cobalt_surcoat"], front_gap_rad=0.58, flare_bot=0.118))
    tp.append(pointed_tasset_apron(f"{pref}_tabard", z_w + 0.005, z_bot + 0.06, y_offset=0.166, width_top=0.142, width_mid=0.168, paint=pt["burgundy_velvet"]))
    items.append(_compile_garment(f"{pref}_torso", "Amber Seal Vault Warden Paktong Scale Cuirass & Cobalt Surcoat", "torso", tp, cult))

    # GLOVES: Armored brushed paktong-silver gauntlets w/ gold knuckle ridges
    gl = list(full_gloves(f"{pref}_glv", pt["paktong"], pt["leather_dark"], f0=0.40, ease=0.020, knuckle_paint=pt["gold"], ring_paint=pt["amber_glow"]))
    items.append(_compile_garment(f"{pref}_gloves", "Amber Seal Vault Warden Paktong Armored Gauntlets", "gloves", gl, cult))

    # LEGS: Deep cobalt-velvet armored breeches
    lg = list(trousers(f"{pref}_legs", pt["cobalt_dark"], ease=0.024, bag=0.028))
    items.append(_compile_garment(f"{pref}_legs", "Amber Seal Vault Warden Cobalt Breeches", "legs", lg, cult, legged=True))

    # FEET: Tall brushed paktong-silver greave-boots
    ft = list(boots(f"{pref}_boots", pt["leather_dark"], paint_upper=pt["paktong"], top=0.50, wraps=2, wrap_paint=pt["gold"], cuff_paint=pt["burgundy_velvet"]))
    items.append(_compile_garment(f"{pref}_feet", "Amber Seal Vault Warden Paktong Greave-Boots", "feet", ft, cult, legged=True))

    # BACK: Deep burgundy-velvet sentinel cloak w/ paktong shoulder clasps
    c_bk = spine_at(core.CHEST)
    bp = [_ribbon_strip(
        f"{pref}_cloak",
        [
            [float(c_bk[0]), float(c_bk[1]) + 0.125, z_top - 0.015],
            [float(c_bk[0]), float(c_bk[1]) + 0.162, core.CHEST - 0.08],
            [float(c_bk[0]), float(c_bk[1]) + 0.205, z_w - 0.10],
            [float(c_bk[0]), float(c_bk[1]) + 0.245, z_bot + 0.02],
        ],
        [0.28, 0.38, 0.48, 0.56], [0.0, 1.0, 0.0], pt["burgundy_velvet"], thick=0.007,
    )]
    items.append(_compile_garment(f"{pref}_back", "Amber Seal Vault Warden Burgundy Sentinel Cloak", "back", bp, cult))
    return items


# ===========================================================================================================
# 7. PEOPLE ENTRIES & ISOLATED MANIFEST EXPORTS
# ===========================================================================================================

def _outfit_rec(pref: str, hold: Dict[str, Any], role: str | None = None) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"{pref}_head",
        "torso": f"{pref}_torso",
        "gloves": f"{pref}_gloves",
        "legs": f"{pref}_legs",
        "feet": f"{pref}_feet",
        "back": f"{pref}_back",
        "hold": hold,
    }
    if role is not None:
        out["role"] = role
    return out


def _build_seer_people_entry() -> Dict[str, Any]:
    tier_defs = [
        ("seer_flux_initiate", 0.26, "Order of the Needle Flux-Initiate", "init", {"R": "seer_bismuth_diamagnetic_plumb"}, None),
        ("seer_compass_pathfinder", 0.24, "Order of the Needle Compass-Pathfinder", "path", {"R": "seer_silk_flux_declination_scroll"}, None),
        ("seer_alloy_flux_smith", 0.18, "Order of the Needle Alloy Flux-Smith", "smith", {"R": "seer_nonferrous_flux_anneal_tongs", "L": "seer_alloy_resonance_chisel"}, None),
        ("seer_extraplanar_ward_hunter", 0.18, "Order of the Needle Extraplanar Ward-Hunter", "ward", {"R": "seer_extraplanar_phase_ward_rod", "both": True}, None),
        ("seer_vothic_delegation_attache", 0.14, "Order of the Needle Vothic Delegation Attache", "voth", {"R": "seer_sealed_vothic_dispatch_tube"}, None),
        ("hero_seer_datacenter_archivist", 0.0, "Datacenter Archivist of the Inner Sanctum (Named NPC)", "arch", {"R": "seer_context_window_punch_reel"}, "important_npc"),
        ("pc_seer_wayfinder", 0.0, "Frontier Compass-Seer Wayfinder (Recruitable PC)", "wayf", {"R": "seer_floating_lodestone_staff", "L": "seer_future_flux_hand_receiver"}, "pc"),
    ]
    return {
        "id": "order_of_the_needle",
        "aliases": ["seers", "visionary_order", "compass_seers", "needle_order"],
        "name": "The Visionary Order of the Needle",
        "godot_native": True,
        "note": (
            "Strictly 0%-ferrous-iron monastic-scientific order of magnetic-flux diviners, "
            "reworked Ancient titanium-vanadium alloy smiths, extraplanar ward-hunters, "
            "Vothic envoys, and prediction-engine archivists (7 symmetric M+F Godot-native v2 1K PBR tiers)."
        ),
        "ancestry": {"african": [0.15, 0.45], "asian": [0.25, 0.55], "caucasian": [0.25, 0.60]},
        "skin": ["#d2b094", "#be9272", "#9e7054", "#7a523c"],
        "hair": ["#1e1b18", "#352922", "#5a4638", "#b8b4ac"],
        "eyes": ["#4c5e6e", "#3c4b3f", "#5e4632", "#788896"],
        "grey": 0.25,
        "beard": 0.35,
        "styles": {
            "male": ["Low_Fade", "short01", "hair_s1_04_wavy_low_bun", "hair_s5_02_compact_martial_bun"],
            "female": ["hair_f2_03_braided_nape_chignon", "hair_f3_01_high_coiled_top_bun", "hair_s3_01_short_wavy_crop"],
        },
        "style_share": 1,
        "tiers": [[tid, w] for tid, w, _, _, _, _ in tier_defs],
        "tier_labels": {tid: lbl for tid, _, lbl, _, _, _ in tier_defs},
        "outfits": {
            "male": {tid: _outfit_rec(f"seer_m_{tag}", hold, role) for tid, _, _, tag, hold, role in tier_defs},
            "female": {tid: _outfit_rec(f"seer_f_{tag}", hold, role) for tid, _, _, tag, hold, role in tier_defs},
        },
    }


def _build_amber_seal_people_entry() -> Dict[str, Any]:
    tier_defs = [
        ("as_seal_bank_actuary", 0.42, "Court of the Amber Seal Counting-House Actuary", "act", {"R": "as_amber_nephrite_bond_tally"}),
        ("as_bottomry_underwriter", 0.34, "Court of the Amber Seal Maritime Bottomry Underwriter", "und", {"R": "as_seal_bank_wax_matrix"}),
        ("as_paktong_vault_warden", 0.24, "Court of the Amber Seal Paktong Vault Warden", "wrd", {"R": "as_paktong_escrow_strongbox"}),
    ]
    return {
        "id": "amber_seal",
        "aliases": ["court_of_the_amber_seal", "kuri_ampala", "amber_seal_bank"],
        "name": "Court of the Amber Seal · Kūri-Āmpala",
        "godot_native": True,
        "note": (
            "Neutral northern banking, maritime bottomry insurance & sovereign bond house "
            "(Court of the Amber Seal / Kuri-Ampala): deep Ishtar-cobalt & burgundy-velvet ledger coats, "
            "brushed paktong-silver trim, glowing fossil-amber bulla medallions, gold-embroidered tiraz cuffs, "
            "and sculpted draped turbans (3 symmetric M+F Godot-native v2 1K PBR tiers)."
        ),
        "ancestry": {"african": [0.10, 0.35], "asian": [0.20, 0.50], "caucasian": [0.35, 0.70]},
        "skin": ["#d6b496", "#c09674", "#9c7052", "#e0c4aa"],
        "hair": ["#1c1714", "#2e221b", "#4c382c", "#9c968e"],
        "eyes": ["#4c3824", "#5c4a2e", "#3c5264", "#2c3e32"],
        "grey": 0.30,
        "beard": 0.45,
        "styles": {
            "male": ["Low_Fade", "short01", "hair_s1_04_wavy_low_bun"],
            "female": ["hair_f2_03_braided_nape_chignon", "hair_f3_01_high_coiled_top_bun"],
        },
        "style_share": 1,
        "tiers": [[tid, w] for tid, w, _, _, _ in tier_defs],
        "tier_labels": {tid: lbl for tid, _, lbl, _, _ in tier_defs},
        "outfits": {
            "male": {tid: _outfit_rec(f"as_m_{tag}", hold) for tid, _, _, tag, hold in tier_defs},
            "female": {tid: _outfit_rec(f"as_f_{tag}", hold) for tid, _, _, tag, hold in tier_defs},
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(SAS_HEX, SAS_PATTERNS):
        seer_pt = _make_seer_paints()
        as_pt = _make_amber_seal_paints()

        # --- 1. Build The Visionary Order of the Needle (7 tiers x 6 slots x 2 bodies = 84 GLBs) ---
        t_seer = time.perf_counter()
        set_body("mpfb_male")
        seer_male = (
            build_seer_flux_initiate("m", seer_pt)
            + build_seer_compass_pathfinder("m", seer_pt)
            + build_seer_alloy_flux_smith("m", seer_pt)
            + build_seer_extraplanar_ward_hunter("m", seer_pt)
            + build_seer_vothic_delegation_attache("m", seer_pt)
            + build_hero_seer_datacenter_archivist("m", seer_pt)
            + build_pc_seer_wayfinder("m", seer_pt)
        )
        set_body("mpfb_female")
        seer_female = (
            build_seer_flux_initiate("f", seer_pt)
            + build_seer_compass_pathfinder("f", seer_pt)
            + build_seer_alloy_flux_smith("f", seer_pt)
            + build_seer_extraplanar_ward_hunter("f", seer_pt)
            + build_seer_vothic_delegation_attache("f", seer_pt)
            + build_hero_seer_datacenter_archivist("f", seer_pt)
            + build_pc_seer_wayfinder("f", seer_pt)
        )
        dt_seer = time.perf_counter() - t_seer
        assert len(seer_male) == 42 and len(seer_female) == 42, f"Expected 42M+42F Seer items, got {len(seer_male)}M+{len(seer_female)}F"
        assert all(it["id"].startswith("seer_") for it in seer_male + seer_female), "All Seer IDs must start with seer_"
        seer_manifest = gnat.write_culture_manifest(
            culture_id="order_of_the_needle",
            people_entry=_build_seer_people_entry(),
            male_items=seer_male,
            female_items=seer_female,
            props_list=[],
            elapsed_sec=dt_seer,
            manifest_stem="order_of_the_needle",
        )
        print(
            f"[DONE] order_of_the_needle: {len(seer_male)}M + {len(seer_female)}F = {len(seer_male) + len(seer_female)} GLBs "
            f"({_SEER_VERIFIED_PARTS} parts verified 0% ferrous iron) in {dt_seer:.1f}s -> {seer_manifest}"
        )

        # --- 2. Build Court of the Amber Seal (3 tiers x 6 slots x 2 bodies = 36 GLBs) ---
        t_as = time.perf_counter()
        set_body("mpfb_male")
        as_male = (
            build_as_seal_bank_actuary("m", as_pt)
            + build_as_bottomry_underwriter("m", as_pt)
            + build_as_paktong_vault_warden("m", as_pt)
        )
        set_body("mpfb_female")
        as_female = (
            build_as_seal_bank_actuary("f", as_pt)
            + build_as_bottomry_underwriter("f", as_pt)
            + build_as_paktong_vault_warden("f", as_pt)
        )
        dt_as = time.perf_counter() - t_as
        assert len(as_male) == 18 and len(as_female) == 18, f"Expected 18M+18F Amber Seal items, got {len(as_male)}M+{len(as_female)}F"
        assert all(it["id"].startswith("as_") for it in as_male + as_female), "All Amber Seal IDs must start with as_"
        as_manifest = gnat.write_culture_manifest(
            culture_id="amber_seal",
            people_entry=_build_amber_seal_people_entry(),
            male_items=as_male,
            female_items=as_female,
            props_list=[],
            elapsed_sec=dt_as,
            manifest_stem="amber_seal",
        )
        print(
            f"[DONE] amber_seal: {len(as_male)}M + {len(as_female)}F = {len(as_male) + len(as_female)} GLBs "
            f"in {dt_as:.1f}s -> {as_manifest}"
        )

    print(
        f"[TOTAL] Compiled {len(seer_male) + len(seer_female) + len(as_male) + len(as_female)} GLBs "
        f"(84 Seers + 36 Amber Seal) in {time.perf_counter() - t0:.1f}s | 0 ferrous iron assertions."
    )


if __name__ == "__main__":
    main()
