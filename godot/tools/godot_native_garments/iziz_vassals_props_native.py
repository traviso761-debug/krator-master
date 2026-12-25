#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for Wave #3 — Empire of Iziz & Vassals
(`godot/tools/godot_native_garments/iziz_vassals_props_native.py`).

Builds all 69 1K PBR props & progressive edibles:
  - Part A (48 Core Props, preserving 100% of `core/charactermodels/data/props.json` metadata):
      * Izani & Legion (17 — skips `msh_izani_aidol_voltigeur_musket`, owned by Wave #1):
        `msh_izani_crab_boarding_corvus_pike`, `msh_izani_gladius`, `msh_izani_hasta`,
        `msh_izani_pilum`, `msh_izani_plumbata`, `msh_izani_pugio`, `msh_izani_legion_clipeus`,
        `msh_izani_legion_gladius`, `msh_izani_legion_hasta`, `msh_izani_legion_hexagonal_shield`,
        `msh_izani_legion_manuballista`, `msh_izani_legion_oval_shield`, `msh_izani_legion_parma`,
        `msh_izani_legion_pilum`, `msh_izani_legion_plumbata`, `msh_izani_legion_pugio`,
        `msh_izani_legion_scutum`
      * Talia Damascene-Niello (12):
        `msh_iziz_talia_baton`, `msh_iziz_talia_buckler`, `msh_iziz_talia_clipeus`,
        `msh_iziz_talia_gladius`, `msh_iziz_talia_oval_shield`, `msh_iziz_talia_pilum`,
        `msh_iziz_talia_pugio`, `msh_iziz_talia_pugio_scabbard`, `msh_iziz_talia_scutum`,
        `msh_iziz_talia_spatha`, `msh_iziz_talia_spatha_scabbard`, `msh_iziz_talia_tower_shield`
      * Centurion, Ornate & Chevron Auxiliary (10):
        `msh_centurion_shield`, `msh_centurion_sword`, `iziz_ornate_shield`, `iziz_ornate_sword`,
        `msh_chevron_composite_bow`, `msh_chevron_curved_saber`, `msh_chevron_mace`,
        `msh_chevron_scabbard`, `msh_chevron_spear`, `msh_chevron_straight_sword`
      * Exclave, Cut, Bowl & Maritime (9):
        `dil_aidol_caliper_lockplate`, `dil_zeer_porous_cooler_jar`, `cut_hyperbamboo_billhook`,
        `cut_measure_melon_half`, `bowl_brinelamp_gourd`, `brass_astrolabe`, `brass_spyglass`,
        `pleasure_banquet_tray`, `pleasure_sorbet_goblet`
  - Part B (21 Net-New Props & Progressive `Vessel` + `Bite_0..2`/`Sip_0..2` Edibles):
      * `izn_watch_charter_truncheon`, `izn_forgemaster_actuator_spanner`,
        `izn_sun_orb_libation_patera`, `izn_sidkin_ivory_seal_scroll`
      * `marr_greta_charta_divider_case`, `marr_xedaz_smuggler_shutter_lantern`,
        `marr_azulejo_chocolate_molinillo_pot`, `marr_garita_speaking_trumpet`
      * `pyl_monolith_arc_cutter_torch`, `pyl_salvage_tithe_lead_tally`,
        `tal_university_armillary_quadrant`, `tal_niello_customs_steelyard`
      * `dil_salpan_potash_assay_scoop`, `shl_debt_peon_indenture_board`,
        `shl_landcrab_carapace_horn`, `eid_sky_poppy_infirmary_ampoule`
      * `Bite_IzizGarumOliveFocaccia`, `Bite_MarrPlantainCrabEmpanada`,
        `Bite_TaliaHoneyPistachioBaklava`, `Sip_MarrSpicedCacaoRromCup`,
        `Sip_DilihanCitronZeerCooler`

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/iziz_vassals_props_manifest.json`
    and `godot/data/characters/pieces/props/<id>.glb` for the 69 owned Wave #3 props.
  - Touches ZERO shared files (`godot_native_props.json`, `activities.json`, etc.).
  - 0% English on everyday surfaces (Izani monumental straight-stroke capitals with Roman
    interpuncts `·` & Sun-Orb terminals, plus rounded Jamtokku strokes on Dilihan bilingual plaques).
"""
from __future__ import annotations

import copy
import gc
import io
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
CORE_PROPS_JSON = REPO_ROOT / "core" / "charactermodels" / "data" / "props.json"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"
MANIFEST_OUT = HERE / "out" / "iziz_vassals_props_manifest.json"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import bandits_screamers_mercs_props_native as bsmp  # noqa: E402
from _trailside_pbr import TAU, assert_glb_100pct_pbr  # noqa: E402

gnat = bsmp.gnat
lib = bsmp.lib
_add_lathe_y = bsmp._add_lathe_y
_add_lathe_z = bsmp._add_lathe_z
_add_swept_tube = bsmp._add_swept_tube
_add_helical_cord = bsmp._add_helical_cord


PART_A_48_CORE: List[str] = [
    # Izani & Legion (17)
    "msh_izani_crab_boarding_corvus_pike",
    "msh_izani_gladius",
    "msh_izani_hasta",
    "msh_izani_pilum",
    "msh_izani_plumbata",
    "msh_izani_pugio",
    "msh_izani_legion_clipeus",
    "msh_izani_legion_gladius",
    "msh_izani_legion_hasta",
    "msh_izani_legion_hexagonal_shield",
    "msh_izani_legion_manuballista",
    "msh_izani_legion_oval_shield",
    "msh_izani_legion_parma",
    "msh_izani_legion_pilum",
    "msh_izani_legion_plumbata",
    "msh_izani_legion_pugio",
    "msh_izani_legion_scutum",
    # Talia Damascene-Niello (12)
    "msh_iziz_talia_baton",
    "msh_iziz_talia_buckler",
    "msh_iziz_talia_clipeus",
    "msh_iziz_talia_gladius",
    "msh_iziz_talia_oval_shield",
    "msh_iziz_talia_pilum",
    "msh_iziz_talia_pugio",
    "msh_iziz_talia_pugio_scabbard",
    "msh_iziz_talia_scutum",
    "msh_iziz_talia_spatha",
    "msh_iziz_talia_spatha_scabbard",
    "msh_iziz_talia_tower_shield",
    # Centurion, Ornate & Chevron Auxiliary (10)
    "msh_centurion_shield",
    "msh_centurion_sword",
    "iziz_ornate_shield",
    "iziz_ornate_sword",
    "msh_chevron_composite_bow",
    "msh_chevron_curved_saber",
    "msh_chevron_mace",
    "msh_chevron_scabbard",
    "msh_chevron_spear",
    "msh_chevron_straight_sword",
    # Exclave, Cut, Bowl & Maritime (9)
    "dil_aidol_caliper_lockplate",
    "dil_zeer_porous_cooler_jar",
    "cut_hyperbamboo_billhook",
    "cut_measure_melon_half",
    "bowl_brinelamp_gourd",
    "brass_astrolabe",
    "brass_spyglass",
    "pleasure_banquet_tray",
    "pleasure_sorbet_goblet",
]

PART_B_21_NEW: List[str] = [
    "izn_watch_charter_truncheon",
    "izn_forgemaster_actuator_spanner",
    "izn_sun_orb_libation_patera",
    "izn_sidkin_ivory_seal_scroll",
    "marr_greta_charta_divider_case",
    "marr_xedaz_smuggler_shutter_lantern",
    "marr_azulejo_chocolate_molinillo_pot",
    "marr_garita_speaking_trumpet",
    "pyl_monolith_arc_cutter_torch",
    "pyl_salvage_tithe_lead_tally",
    "tal_university_armillary_quadrant",
    "tal_niello_customs_steelyard",
    "dil_salpan_potash_assay_scoop",
    "shl_debt_peon_indenture_board",
    "shl_landcrab_carapace_horn",
    "eid_sky_poppy_infirmary_ampoule",
    "Bite_IzizGarumOliveFocaccia",
    "Bite_MarrPlantainCrabEmpanada",
    "Bite_TaliaHoneyPistachioBaklava",
    "Sip_MarrSpicedCacaoRromCup",
    "Sip_DilihanCitronZeerCooler",
]

EXPECTED_69_PROPS: List[str] = PART_A_48_CORE + PART_B_21_NEW
assert len(EXPECTED_69_PROPS) == 69 and len(set(EXPECTED_69_PROPS)) == 69
assert "msh_izani_aidol_voltigeur_musket" not in EXPECTED_69_PROPS


def _hex_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _load_core_prop_meta() -> Dict[str, Dict[str, Any]]:
    raw = json.loads(CORE_PROPS_JSON.read_text(encoding="utf-8"))
    items = raw["props"] if isinstance(raw, dict) and "props" in raw else raw
    out: Dict[str, Dict[str, Any]] = {}
    for entry in items:
        if isinstance(entry, dict) and "id" in entry:
            out[str(entry["id"])] = copy.deepcopy(entry)
    for pid in PART_A_48_CORE:
        assert pid in out, f"Missing core prop metadata for {pid} in {CORE_PROPS_JSON}"
    return out


# ===========================================================================================================
# 1. CANONICAL EPIGRAPHIC & CULTURAL 1K PBR STRIP PAINTERS (0% ENGLISH!)
# ===========================================================================================================

def _draw_izani_epigraphy_pil(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    x0: float,
    x1: float,
    yc: float,
    cap_h: float,
    col: Tuple[int, int, int],
    h_val: int = 228,
    seed: int = 7,
) -> None:
    """Monumental straight-stroke Izani capitals + Roman interpuncts `·` + Sun-Orb terminal (0% English)."""
    if cap_h < 5.0 or (x1 - x0) < 18.0:
        return
    sw = max(1, int(round(cap_h * 0.14)))
    step = cap_h * 0.92
    n_glyphs = max(2, int((x1 - x0) / max(step, 4.0)))
    span = min(x1 - x0, n_glyphs * step)
    sx = 0.5 * (x0 + x1 - span)
    y_top, y_bot = yc - 0.5 * cap_h, yc + 0.5 * cap_h

    for gi in range(n_glyphs):
        gx0 = sx + gi * step
        gx1 = gx0 + cap_h * 0.54
        gxm = 0.5 * (gx0 + gx1)
        if gi == n_glyphs - 1:
            # Terminal Sun-Orb sign (circle + central solar point)
            r_orb = 0.36 * cap_h
            dc.ellipse([gxm - r_orb, yc - r_orb, gxm + r_orb, yc + r_orb], outline=col, width=sw)
            dh.ellipse([gxm - r_orb, yc - r_orb, gxm + r_orb, yc + r_orb], outline=h_val, width=sw)
            pr = max(1.5, 0.11 * cap_h)
            dc.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=col)
            dh.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=h_val)
            continue
        if gi % 3 == 1:
            # Roman interpunct `·`
            pr = max(1.5, 0.11 * cap_h)
            dc.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=col)
            dh.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=h_val)
            continue
        kind = (gi * 5 + seed) % 6
        segs: List[Tuple[Tuple[float, float], Tuple[float, float]]] = []
        if kind == 0:  # Straight hasta + serif bars
            segs = [((gxm, y_top), (gxm, y_bot)), ((gx0, y_top), (gx1, y_top)), ((gx0, y_bot), (gx1, y_bot))]
        elif kind == 1:  # Chevron V-wedge + top bar
            segs = [((gx0, y_top), (gxm, y_bot)), ((gx1, y_top), (gxm, y_bot)), ((gx0, y_top), (gx1, y_top))]
        elif kind == 2:  # Crossed X-saltire
            segs = [((gx0, y_top), (gx1, y_bot)), ((gx1, y_top), (gx0, y_bot))]
        elif kind == 3:  # Monumental square gate + mid-stroke
            segs = [((gx0, y_top), (gx0, y_bot)), ((gx1, y_top), (gx1, y_bot)), ((gx0, y_top), (gx1, y_top)), ((gx0, yc), (gx1, yc))]
        elif kind == 4:  # Lambda A-chevron without English crossbar
            segs = [((gx0, y_bot), (gxm, y_top)), ((gx1, y_bot), (gxm, y_top)), ((gxm, yc), (gxm, y_bot))]
        else:  # Trident T-standard
            segs = [((gxm, y_top), (gxm, y_bot)), ((gx0, y_top), (gx1, y_top)), ((gx0, y_top), (gx0, yc))]
        for p0, p1 in segs:
            dc.line([p0, p1], fill=col, width=sw)
            dh.line([p0, p1], fill=h_val, width=sw)


def _draw_jamtokku_rounded_pil(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    x0: float,
    x1: float,
    yc: float,
    cap_h: float,
    col: Tuple[int, int, int],
    h_val: int = 216,
) -> None:
    """Rounded palm-leaf Jamtokku looping abugida strokes for Dilihan bilingual registers (0% English)."""
    if cap_h < 5.0 or (x1 - x0) < 18.0:
        return
    sw = max(1, int(round(cap_h * 0.13)))
    step = cap_h * 0.88
    n_g = max(2, int((x1 - x0) / max(step, 4.0)))
    sx = 0.5 * (x0 + x1 - min(x1 - x0, n_g * step))
    r = 0.34 * cap_h
    for gi in range(n_g):
        cx = sx + (gi + 0.45) * step
        dc.arc([cx - r, yc - r, cx + r, yc + r], start=20, end=315, fill=col, width=sw)
        dh.arc([cx - r, yc - r, cx + r, yc + r], start=20, end=315, fill=h_val, width=sw)
        dc.arc([cx - 0.55 * r, yc - 0.9 * r, cx + 0.75 * r, yc + 0.2 * r], start=180, end=355, fill=col, width=sw)


def _band_izani_shield_blazon(
    bg_hex: str = "#e07a2a",
    trim_hex: str = "#dfb248",
    ornate: bool = False,
    seed: int = 11,
) -> Callable[[int, int], Dict[str, Any]]:
    """Imperial Orange `#e07a2a` shield blazon with gilt Sun-Orb, lightning wings, laurel & Izani strokes."""
    def _fn(sh: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh), _hex_u8(bg_hex))
        h_im = Image.new("L", (W, sh), 122)
        dc, dh = ImageDraw.Draw(col_im), ImageDraw.Draw(h_im)
        px = min(20, max(2, W // 18))
        py = min(14, max(2, sh // 8))
        gilt = _hex_u8(trim_hex)
        ivory = _hex_u8("#f2ece1")
        dark = _hex_u8("#5e2410")
        if W > 2 * px and sh > 2 * py:
            bw = max(2, min(sh, W) // 26)
            dc.rectangle([px, py, W - px, sh - py], outline=gilt, width=bw)
            dh.rectangle([px, py, W - px, sh - py], outline=235, width=bw)
            cx, cy = W * 0.5, sh * 0.5
            rad = min(W, sh) * (0.28 if ornate else 0.24)
            n_rays = 16 if ornate else 12
            for k in range(n_rays):
                a = k * TAU / n_rays
                rt = rad * (1.38 if k % 2 == 0 else 1.05)
                p0 = (cx + math.cos(a - 0.11) * rad * 0.42, cy + math.sin(a - 0.11) * rad * 0.42)
                p1 = (cx + math.cos(a) * rt, cy + math.sin(a) * rt)
                p2 = (cx + math.cos(a + 0.11) * rad * 0.42, cy + math.sin(a + 0.11) * rad * 0.42)
                dc.polygon([p0, p1, p2], fill=gilt if k % 2 == 0 else ivory)
                dh.polygon([p0, p1, p2], fill=228)
            dc.ellipse([cx - rad * 0.52, cy - rad * 0.52, cx + rad * 0.52, cy + rad * 0.52], fill=gilt, outline=dark, width=max(1, bw // 2))
            dh.ellipse([cx - rad * 0.52, cy - rad * 0.52, cx + rad * 0.52, cy + rad * 0.52], fill=240)
            _draw_izani_epigraphy_pil(dc, dh, W * 0.22, W * 0.78, sh * 0.84, max(6.0, sh * 0.085), gilt, 232, seed=seed)
        alb_srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_gilt = ((alb_srgb[..., 0] > 0.78) & (alb_srgb[..., 1] > 0.62) & (alb_srgb[..., 2] < 0.42)).astype(np.float32)
        return {
            "albedo_lin": np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2),
            "height": hgt,
            "ao": np.clip(0.84 + 0.16 * hgt, 0.55, 1.0),
            "roughness": np.clip(0.46 - 0.24 * is_gilt, 0.16, 0.86),
            "metallic": 0.88 * is_gilt,
            "normal_strength": 3.1,
        }
    return _fn


def _band_talia_sun_giant_niello(
    bg_hex: str = "#f4f1ea",
    niello_hex: str = "#1c2028",
    gilt_hex: str = "#d8a83e",
) -> Callable[[int, int], Dict[str, Any]]:
    """Talia white/niello field with dual Sun-Orb & Banded-Gas-Giant iconography + Izani epigraphy."""
    def _fn(sh: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh), _hex_u8(bg_hex))
        h_im = Image.new("L", (W, sh), 130)
        dc, dh = ImageDraw.Draw(col_im), ImageDraw.Draw(h_im)
        px = min(18, max(2, W // 18))
        py = min(12, max(2, sh // 8))
        niello = _hex_u8(niello_hex)
        gilt = _hex_u8(gilt_hex)
        orange = _hex_u8("#e07a2a")
        if W > 2 * px and sh > 2 * py:
            bw = max(2, min(sh, W) // 28)
            dc.rectangle([px, py, W - px, sh - py], outline=niello, width=bw)
            dh.rectangle([px, py, W - px, sh - py], outline=92, width=bw)
            # Upper emblem: radiant Imperial Sun-Orb; lower/twin emblem: Banded Gas Giant with ring arc
            cx = W * 0.5
            r_sun = min(W, sh) * 0.15
            sy = sh * 0.34
            for k in range(12):
                a = k * TAU / 12.0
                dc.line([(cx, sy), (cx + math.cos(a) * r_sun * 1.55, sy + math.sin(a) * r_sun * 1.55)], fill=gilt, width=max(1, bw // 2))
            dc.ellipse([cx - r_sun, sy - r_sun, cx + r_sun, sy + r_sun], fill=orange, outline=gilt, width=max(1, bw // 2))
            dh.ellipse([cx - r_sun, sy - r_sun, cx + r_sun, sy + r_sun], fill=226)
            gy = sh * 0.66
            rg = min(W, sh) * 0.16
            dc.ellipse([cx - rg, gy - rg, cx + rg, gy + rg], fill=niello, outline=gilt, width=max(1, bw // 2))
            for band_dy, bcol in ((-0.42 * rg, orange), (0.0, gilt), (0.42 * rg, _hex_u8("#c8c2b4"))):
                hw = math.sqrt(max(0.0, rg * rg - band_dy * band_dy)) * 0.90
                dc.line([(cx - hw, gy + band_dy), (cx + hw, gy + band_dy)], fill=bcol, width=max(2, int(rg * 0.18)))
            dc.ellipse([cx - rg * 1.65, gy - rg * 0.38, cx + rg * 1.65, gy + rg * 0.38], outline=gilt, width=max(1, bw // 2))
            dh.ellipse([cx - rg * 1.65, gy - rg * 0.38, cx + rg * 1.65, gy + rg * 0.38], outline=232, width=max(1, bw // 2))
        alb_srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        lum = alb_srgb.mean(axis=-1)
        is_metal = ((lum < 0.22) | ((alb_srgb[..., 0] > 0.72) & (alb_srgb[..., 2] < 0.38))).astype(np.float32)
        return {
            "albedo_lin": np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2),
            "height": hgt,
            "ao": np.clip(0.85 + 0.15 * hgt, 0.55, 1.0),
            "roughness": np.clip(0.42 - 0.22 * is_metal, 0.16, 0.85),
            "metallic": 0.86 * is_metal,
            "normal_strength": 2.9,
        }
    return _fn


def _band_dilihan_bilingual_plaque(bg_hex: str = "#2a2d32") -> Callable[[int, int], Dict[str, Any]]:
    """Slate/brick plaque with upper Izani straight-stroke & lower Jamtokku rounded strokes (0% English)."""
    def _fn(sh: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh), _hex_u8(bg_hex))
        h_im = Image.new("L", (W, sh), 124)
        dc, dh = ImageDraw.Draw(col_im), ImageDraw.Draw(h_im)
        px, py = min(16, max(2, W // 18)), min(10, max(2, sh // 8))
        orange = _hex_u8("#e07a2a")
        chalk = _hex_u8("#ece4d4")
        brass = _hex_u8("#cfa03e")
        if W > 2 * px and sh > 2 * py:
            dc.rectangle([px, py, W - px, sh - py], outline=brass, width=max(2, sh // 28))
            _draw_izani_epigraphy_pil(dc, dh, W * 0.14, W * 0.86, sh * 0.34, max(6.0, sh * 0.14), orange, 224, seed=3)
            _draw_jamtokku_rounded_pil(dc, dh, W * 0.16, W * 0.84, sh * 0.68, max(6.0, sh * 0.13), chalk, 214)
        alb_srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        return {
            "albedo_lin": np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2),
            "height": hgt,
            "ao": np.clip(0.84 + 0.16 * hgt, 0.55, 1.0),
            "roughness": np.full((sh, W), 0.54, dtype=np.float32),
            "metallic": np.zeros((sh, W), dtype=np.float32),
            "normal_strength": 2.8,
        }
    return _fn


# ===========================================================================================================
# 2. SCULPTED 3D BLADE, SHIELD & MULTI-STAGE EDIBLE GEOMETRY HELPERS
# ===========================================================================================================

def _add_fullered_blade(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    widths: Sequence[float],
    thicks: Sequence[float],
    edge_dir: Tuple[float, float, float] = (0.0, 0.0, 1.0),
    mat_blade: int = 0,
    mat_fuller: Optional[int] = None,
    double_edged: bool = True,
) -> None:
    pts = np.asarray(spine_pts, dtype=np.float64)
    ed = np.asarray(edge_dir, dtype=np.float64)
    ed /= max(float(np.linalg.norm(ed)), 1e-9)
    Rn, Cn = len(pts), 9
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    if double_edged:
        sec_e = [1.0, 0.48, 0.0, -0.48, -1.0, -0.48, 0.0, 0.48, 1.0]
        sec_s = [0.0, 0.55, 1.0, 0.55, 0.0, -0.55, -1.0, -0.55, 0.0]
    else:
        sec_e = [1.0, 0.52, 0.0, -0.45, -0.56, -0.45, 0.0, 0.52, 1.0]
        sec_s = [0.0, 0.42, 1.0, 0.88, 0.0, -0.88, -1.0, -0.42, 0.0]

    e_vecs, s_vecs = [], []
    for i in range(Rn):
        tang = (pts[1] - pts[0]) if i == 0 else ((pts[-1] - pts[-2]) if i == Rn - 1 else (pts[i + 1] - pts[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        e_vec = ed - tang * float(np.dot(ed, tang))
        e_vec /= max(float(np.linalg.norm(e_vec)), 1e-9)
        s_vec = np.cross(tang, e_vec)
        s_vec /= max(float(np.linalg.norm(s_vec)), 1e-9)
        e_vecs.append(e_vec)
        s_vecs.append(s_vec)
        w, th = float(widths[i]), 0.5 * float(thicks[i])
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            grid[i, j] = pts[i] + e_vec * (sec_e[j] * w) + s_vec * (sec_s[j] * th)
            uvs[i, j] = (j / 8.0, vc)
            uv2s[i, j] = (1.0 if j in (0, 8) else (-1.0 if j == 4 else 0.0), 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_blade, uv2s=uv2s)

    if mat_fuller is not None and Rn >= 4:
        sub_r = Rn - 2
        for sgn in (1.0, -1.0):
            fg = np.zeros((sub_r, 3, 3), dtype=np.float32)
            fuv = np.zeros((sub_r, 3, 2), dtype=np.float32)
            fuv2 = np.zeros((sub_r, 3, 2), dtype=np.float32)
            for k_i in range(sub_r):
                i = k_i + 1
                w, th = float(widths[i]), 0.5 * float(thicks[i])
                vc = k_i / float(max(sub_r - 1, 1))
                e_off = -0.10 * w if not double_edged else 0.0
                for cj, u_f in enumerate((-0.24, 0.0, 0.24)):
                    fg[k_i, cj] = pts[i] + e_vecs[i] * (e_off + u_f * w) + s_vecs[i] * (sgn * (th + 0.0006))
                    fuv[k_i, cj] = (0.25 * cj + 0.25, vc)
                    fuv2[k_i, cj] = (0.0, 2.0 * vc - 1.0)
            mesh._append_grid(fg, fuv, mat_fuller, flip=(sgn < 0), uv2s=fuv2)


def _apply_shield_left_hand_basis(mesh: gnat.NativePropMesh) -> None:
    """Canonical `LeftHand` shield basis: authored `(front=+Z, rear_handle=-Z, top=+Y, right=+X)`
    -> `front=-X` (outward), `handle=+X` (palm), `top=-Y` (thumb-side via `rot_x(180)`) + `4 deg` forearm cant."""
    R_y = np.array([[0.0, 0.0, -1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]], dtype=np.float32)
    R_x180 = np.array([[1.0, 0.0, 0.0], [0.0, -1.0, 0.0], [0.0, 0.0, -1.0]], dtype=np.float32)
    ca, sa = math.cos(math.radians(4.0)), math.sin(math.radians(4.0))
    R_cant = np.array([[ca, -sa, 0.0], [sa, ca, 0.0], [0.0, 0.0, 1.0]], dtype=np.float32)
    M = R_cant @ R_x180 @ R_y
    for idx in range(len(mesh.P)):
        mesh.P[idx] = (mesh.P[idx] @ M.T).astype(np.float32)
        mesh.N[idx] = (mesh.N[idx] @ M.T).astype(np.float32)


def _build_shield_mesh(
    shape: str,
    hw: float,
    hh: float,
    camber_z: float,
    mat_front: int = 0,
    mat_rim: int = 1,
    mat_back: int = 2,
    mat_strap: int = 3,
    boss_r: float = 0.085,
    spine_rib: bool = True,
) -> gnat.NativePropMesh:
    """Sculpted curved shield (`scutum`, `oval`, `round`, `hex`) w/ brass rim gutter, umbo boss & rear grip."""
    m = gnat.NativePropMesh()
    z_base = 0.032
    thick = 0.011
    if shape in ("round", "oval", "hex"):
        n_ang = 6 if shape == "hex" else 28
        n_rad = 8
        for is_back, dz, ms in ((False, 0.0, mat_front), (True, -thick, mat_back)):
            g = np.zeros((n_rad, n_ang + 1, 3), dtype=np.float32)
            uv = np.zeros((n_rad, n_ang + 1, 2), dtype=np.float32)
            uv2 = np.zeros((n_rad, n_ang + 1, 2), dtype=np.float32)
            for ir in range(n_rad):
                fr = ir / float(n_rad - 1)
                for ia in range(n_ang + 1):
                    ang = (ia % n_ang) * (TAU / n_ang) + (math.pi / 6.0 if shape == "hex" else 0.0)
                    xv = math.cos(ang) * hw * fr
                    yv = math.sin(ang) * hh * fr
                    zv = z_base + camber_z * (1.0 - fr * fr) + dz
                    g[ir, ia] = (xv, yv, zv)
                    u01 = 0.5 + 0.5 * (xv / max(hw, 1e-4))
                    v01 = 0.5 - 0.5 * (yv / max(hh, 1e-4))
                    uv[ir, ia] = (u01, v01)
                    uv2[ir, ia] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
            m._append_grid(g, uv, ms, flip=is_back, uv2s=uv2)
        rim_pts = []
        for ia in range(n_ang + 1):
            ang = (ia % n_ang) * (TAU / n_ang) + (math.pi / 6.0 if shape == "hex" else 0.0)
            rim_pts.append((math.cos(ang) * hw, math.sin(ang) * hh, z_base - 0.5 * thick))
        _add_swept_tube(m, rim_pts, [(0.011, 0.011)] * len(rim_pts), mat_slot=mat_rim, n_seg=10, cap_ends=False)
    else:
        # Semi-cylindrical curved rectangular/arched tower scutum
        nx, ny = 15, 19
        xs = np.linspace(-hw, hw, nx, dtype=np.float32)
        ys = np.linspace(-hh, hh, ny, dtype=np.float32)
        arch_top = 0.065 if shape == "tower" else 0.0

        def _z_at(u_n: float, v_n: float) -> float:
            return z_base + camber_z * (1.0 - u_n * u_n)

        for is_back, dz, ms in ((False, 0.0, mat_front), (True, -thick, mat_back)):
            g = np.zeros((ny, nx, 3), dtype=np.float32)
            uv = np.zeros((ny, nx, 2), dtype=np.float32)
            uv2 = np.zeros((ny, nx, 2), dtype=np.float32)
            for iy, yv in enumerate(ys):
                v_n = float(yv) / max(hh, 1e-4)
                for ix, xv in enumerate(xs):
                    u_n = float(xv) / max(hw, 1e-4)
                    ya = float(yv) + (arch_top * (1.0 - u_n * u_n) if v_n > 0 else 0.0)
                    g[iy, ix] = (float(xv), ya, _z_at(u_n, v_n) + dz)
                    u01 = 0.5 * (u_n + 1.0)
                    v01 = 1.0 - 0.5 * (v_n + 1.0)
                    uv[iy, ix] = (u01, v01)
                    uv2[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
            m._append_grid(g, uv, ms, flip=is_back, uv2s=uv2)
        # Top, bottom & left/right brass guttering rims
        for sgn_y in (-1.0, 1.0):
            edge_pts = []
            for ix, xv in enumerate(xs):
                u_n = float(xv) / max(hw, 1e-4)
                ya = sgn_y * hh + (arch_top * (1.0 - u_n * u_n) if sgn_y > 0 else 0.0)
                edge_pts.append((float(xv), ya, _z_at(u_n, sgn_y) - 0.5 * thick))
            _add_swept_tube(m, edge_pts, [(0.011, 0.011)] * len(edge_pts), mat_slot=mat_rim, n_seg=10)
        for sgn_x in (-1.0, 1.0):
            side_pts = [(sgn_x * hw, -hh, z_base - 0.5 * thick), (sgn_x * hw, hh, z_base - 0.5 * thick)]
            _add_swept_tube(m, side_pts, [(0.011, 0.011), (0.011, 0.011)], mat_slot=mat_rim, n_seg=10)

    # Domed metallic umbo boss + spindle rib on front (+Z)
    z_apex = z_base + camber_z
    _add_lathe_z(
        m,
        [(z_apex - 0.002, boss_r * 1.28), (z_apex + 0.008, boss_r * 1.05), (z_apex + 0.038, boss_r * 0.58), (z_apex + 0.052, 0.004)],
        n_seg=22,
        mat_slot=mat_rim,
    )
    if spine_rib:
        _add_swept_tube(
            m,
            [(0.0, -hh * 0.72, z_apex - 0.002), (0.0, 0.0, z_apex + 0.010), (0.0, hh * 0.72, z_apex - 0.002)],
            [(0.010, 0.010), (0.020, 0.016), (0.010, 0.010)],
            mat_slot=mat_rim,
            n_seg=10,
        )
    # Rear fist-handle & forearm enarme strap + internal bracing slats
    z_rear = z_base + camber_z - thick
    for by in (-hh * 0.45, hh * 0.45):
        m.add_box((0.0, by, z_rear - 0.005), (hw * 0.72, 0.018, 0.005), mat_slot=mat_back)
    _add_swept_tube(
        m,
        [(0.0, -0.082, z_rear), (0.0, -0.055, -0.006), (0.0, 0.055, -0.006), (0.0, 0.082, z_rear)],
        [(0.013, 0.013)] * 4,
        mat_slot=mat_strap,
        n_seg=12,
    )
    _add_swept_tube(
        m,
        [(-0.092, -0.155, z_rear * 0.7), (-0.052, -0.155, -0.004), (0.052, -0.155, -0.004), (0.092, -0.155, z_rear * 0.7)],
        [(0.006, 0.016)] * 4,
        mat_slot=mat_strap,
        n_seg=10,
    )
    _apply_shield_left_hand_basis(m)
    return m


def _build_gladius_or_sword(
    y_blade0: float,
    y_tip: float,
    half_w: float,
    waisted: bool = False,
    mat_blade: int = 0,
    mat_hilt: int = 1,
    mat_grip: int = 2,
    mat_fuller: int = 3,
) -> gnat.NativePropMesh:
    m = gnat.NativePropMesh()
    # Pommel, fluted grip around y=0, hemispherical/winged guard ending at y_blade0
    _add_lathe_y(
        m,
        [
            (-0.118, 0.004), (-0.105, 0.026), (-0.082, 0.025), (-0.070, 0.015),
            (y_blade0 - 0.022, 0.016), (y_blade0 - 0.012, 0.028),
        ],
        n_seg=20,
        mat_slot=mat_grip,
        scale_xz=(0.82, 1.05),
        flute_amp=0.06,
        flute_freq=8,
    )
    _add_lathe_y(m, [(-0.116, 0.006), (-0.096, 0.028), (-0.078, 0.018)], n_seg=20, mat_slot=mat_hilt, scale_xz=(0.86, 1.05))
    m.add_box((0.0, y_blade0 - 0.008, 0.0), (0.016, 0.012, half_w * 1.48), mat_slot=mat_hilt)
    L = y_tip - y_blade0
    w_mid = half_w * (0.84 if waisted else 0.96)
    w_swell = half_w * (1.06 if waisted else 0.92)
    spine = [
        (0.0, y_blade0, 0.0),
        (0.0, y_blade0 + 0.18 * L, 0.0),
        (0.0, y_blade0 + 0.48 * L, 0.0),
        (0.0, y_blade0 + 0.76 * L, 0.0),
        (0.0, y_blade0 + 0.92 * L, 0.0),
        (0.0, y_tip, 0.0),
    ]
    widths = [half_w, w_mid, w_mid, w_swell, half_w * 0.48, 0.002]
    thicks = [0.0075, 0.0068, 0.0062, 0.0056, 0.0042, 0.0014]
    _add_fullered_blade(m, spine, widths, thicks, mat_blade=mat_blade, mat_fuller=mat_fuller, double_edged=True)
    return m


def _build_hasta_or_pilum(
    y_butt: float,
    y_blade0: float,
    y_tip: float,
    is_pilum: bool = False,
    has_wings: bool = False,
    has_corvus_hook: bool = False,
    mat_head: int = 0,
    mat_bronze: int = 1,
    mat_shaft: int = 2,
    mat_wrap: int = 3,
) -> gnat.NativePropMesh:
    m = gnat.NativePropMesh()
    # Bronze sauroter butt-spike
    _add_lathe_y(m, [(y_butt, 0.003), (y_butt + 0.075, 0.017), (y_butt + 0.105, 0.016)], n_seg=16, mat_slot=mat_bronze)
    if is_pilum:
        y_collet = y_blade0 - 0.34
        _add_lathe_y(m, [(y_butt + 0.10, 0.015), (y_collet - 0.05, 0.016)], n_seg=16, mat_slot=mat_shaft)
        # Weighted pyramidal/spherical pilum collet block + soft-iron shank + pyramidal bodkin head
        m.add_box((0.0, y_collet, 0.0), (0.024, 0.048, 0.024), mat_slot=mat_bronze)
        _add_lathe_y(m, [(y_collet + 0.045, 0.0075), (y_blade0, 0.0055)], n_seg=12, mat_slot=mat_head)
        _add_fullered_blade(
            m,
            [(0.0, y_blade0, 0.0), (0.0, y_blade0 + 0.05, 0.0), (0.0, y_tip, 0.0)],
            [0.007, 0.018, 0.002],
            [0.007, 0.012, 0.002],
            mat_blade=mat_head,
            double_edged=True,
        )
    else:
        _add_lathe_y(m, [(y_butt + 0.10, 0.0155), (y_blade0 - 0.04, 0.0155), (y_blade0, 0.018)], n_seg=16, mat_slot=mat_shaft)
        _add_lathe_y(m, [(y_blade0 - 0.045, 0.019), (y_blade0 + 0.008, 0.016)], n_seg=16, mat_slot=mat_bronze)
        if has_wings:
            m.add_box((0.0, y_blade0 - 0.015, 0.0), (0.008, 0.010, 0.056), mat_slot=mat_bronze)
        if has_corvus_hook:
            # Boarding corvus carapace-breaker beak curving forward (+Z) below main pike spike
            beak_pts = [
                (0.0, y_blade0 + 0.04, 0.012),
                (0.0, y_blade0 + 0.10, 0.068),
                (0.0, y_blade0 + 0.07, 0.132),
                (0.0, y_blade0 + 0.02, 0.162),
            ]
            _add_swept_tube(m, beak_pts, [(0.010, 0.018), (0.009, 0.016), (0.006, 0.011), (0.002, 0.003)], mat_slot=mat_head, n_seg=10)
        L = y_tip - y_blade0
        _add_fullered_blade(
            m,
            [(0.0, y_blade0, 0.0), (0.0, y_blade0 + 0.22 * L, 0.0), (0.0, y_blade0 + 0.62 * L, 0.0), (0.0, y_tip, 0.0)],
            [0.016, 0.032, 0.022, 0.002],
            [0.012, 0.010, 0.007, 0.0018],
            mat_blade=mat_head,
            mat_fuller=mat_bronze,
            double_edged=True,
        )
    _add_helical_cord(
        m,
        lambda t: (math.cos(t * 26.0) * 0.0168, -0.08 + 0.18 * t, math.sin(t * 26.0) * 0.0168),
        32,
        0.0028,
        mat_slot=mat_wrap,
        n_seg=7,
    )
    return m


def _build_scabbard_mesh(
    length: float,
    half_w: float,
    mat_body: int = 0,
    mat_locket: int = 1,
    mat_ring: int = 2,
) -> gnat.NativePropMesh:
    """Left-hand (`kind: 'sheath'`) scabbard: mouth at `[0, 0.045, 0]`, chape down `-Y`."""
    m = gnat.NativePropMesh()
    y_top = 0.045
    y_bot = y_top - length
    pts = [
        (0.0, y_top, 0.0),
        (0.0, y_top - 0.35 * length, 0.003),
        (0.0, y_top - 0.78 * length, 0.008),
        (0.0, y_bot + 0.04, 0.014),
        (0.0, y_bot, 0.018),
    ]
    rads = [(0.011, half_w), (0.010, half_w * 0.94), (0.009, half_w * 0.82), (0.008, half_w * 0.48), (0.005, 0.008)]
    _add_swept_tube(m, pts, rads, mat_slot=mat_body, n_seg=14)
    # Mouth locket, mid suspension band w/ rings, and finial chape
    for yl, zw in ((y_top - 0.022, half_w * 1.08), (y_top - 0.18 * length, half_w * 1.04), (y_bot + 0.035, half_w * 0.62)):
        m.add_box((0.0, yl, 0.004), (0.013, 0.022, zw), mat_slot=mat_locket)
    for ry in (y_top - 0.022, y_top - 0.18 * length):
        _add_swept_tube(
            m,
            [(0.0, ry - 0.014, -half_w * 1.05), (0.0, ry, -half_w * 1.32), (0.0, ry + 0.014, -half_w * 1.05)],
            [(0.0035, 0.0035)] * 3,
            mat_slot=mat_ring,
            n_seg=8,
        )
    _add_lathe_y(m, [(y_bot - 0.022, 0.004), (y_bot - 0.008, 0.014), (y_bot + 0.006, 0.010)], n_seg=14, mat_slot=mat_locket, offset=(0.0, 0.0, 0.018))
    return m


# ===========================================================================================================
# 3. 1K PBR GLB EXPORTER (Supports Custom Band Painters + Multi-Node `Vessel`/`Bite_*`/`Sip_*`/`Slot_*`)
# ===========================================================================================================

def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_69_PROPS, f"Boundary violation — unexpected prop_id: {prop_id}"
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_PROPS_DIR / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.50, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        custom_fn = sm.get("custom_band_fn")
        if custom_fn is not None:
            res = custom_fn(sh, W)
            alb[y0:y1] = np.clip(res["albedo_lin"], 0.0, 1.0)
            ao_1k[y0:y1] = np.clip(res["ao"], 0.25, 1.0)
            rgh_1k[y0:y1] = np.clip(res["roughness"], 0.08, 0.96)
            met_1k[y0:y1] = np.clip(res["metallic"], 0.0, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 2.9)))
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)
            continue

        col_lin = _lin(sm["color"]) if isinstance(sm["color"], str) else np.asarray(sm["color"], dtype=np.float32)
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "salamander_scute"))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.8)))
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        lib_id = sm.get("library")
        if lib_id:
            lp = lib.lfs_load_library_pbr(str(lib_id), size=256)
            if lp is not None:
                if lp.get("normal_xyz") is not None:
                    lnrm = gnat._tile_sample_2d(lp["normal_xyz"], sh, W, 2.0, 2.0)
                    nrm_s = gnat._blend_rnm(nrm_s, lnrm, 0.58)
                if lp.get("roughness") is not None:
                    lrgh = gnat._tile_sample_2d(lp["roughness"], sh, W, 2.0, 2.0)
                    rgh_arr = np.clip(0.65 * rgh + 0.35 * lrgh, 0.08, 0.94)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=256)
            if pat is not None:
                rep_u = float(sm.get("pat_rep_u", 2.0))
                rep_v = float(sm.get("pat_rep_v", 1.5))
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, rep_u, rep_v)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, rep_u, rep_v)
                mix_a = float(sm.get("pat_mix", 0.62))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = _lin(sm["emissive"]) if isinstance(sm["emissive"], str) else np.asarray(sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.2))
            em_val = ec[None, None, :] * e_en * (0.78 + 0.22 * hgt_s[..., None])
            em_full[y0:y1] = em_val
            em_max = max(em_max, float(em_val.max()))

        alb[y0:y1] = np.clip(alb_s, 0.0, 1.0)
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    def _emit_mesh_obj(m_obj: gnat.NativePropMesh, m_name: str) -> Dict[str, Any]:
        P_all = np.concatenate(m_obj.P, axis=0).astype(np.float32)
        N_all = np.concatenate(m_obj.N, axis=0).astype(np.float32)
        UV_raw = np.concatenate(m_obj.UV, axis=0).astype(np.float32)
        UV2_all = np.concatenate(m_obj.UV2, axis=0).astype(np.float32)
        M_all = np.concatenate(m_obj.MAT_ID, axis=0)
        assert len(P_all) < 65535, f"{prop_id}:{m_name} exceeds u16 index limit ({len(P_all)})"
        T_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        UV_all = UV_raw.copy()
        for si in range(n_slots):
            mask = M_all == si
            v0 = (si * band_h + 2.0) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
            UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

        TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))
        return {
            "name": m_name,
            "primitives": [{
                "attributes": {
                    "POSITION": _put_arr(P_all, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(N_all, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(TAN_all, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(UV_all, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(UV2_all, 5126, "VEC2", 34962),
                },
                "indices": _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963),
                "material": 0,
            }],
        }

    gltf_meshes: List[Dict[str, Any]] = []
    root_children: List[int] = []
    if len(mesh.P) > 0:
        gltf_meshes.append(_emit_mesh_obj(mesh, prop_id))
        gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]
    else:
        gltf_nodes = [{"name": prop_id}]

    if stage_nodes is not None:
        for st_name, st_mesh, st_tr, st_ex in stage_nodes:
            m_i = len(gltf_meshes)
            gltf_meshes.append(_emit_mesh_obj(st_mesh, f"{st_name}_mesh"))
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            nd_obj: Dict[str, Any] = {"name": st_name, "mesh": m_i, "extras": dict(st_ex)}
            if any(abs(float(c)) > 1e-6 for c in st_tr):
                nd_obj["translation"] = [round(float(c), 4) for c in st_tr]
            gltf_nodes.append(nd_obj)

    if marker_nodes is not None:
        for mk_name, mk_tr, mk_ex in marker_nodes:
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            gltf_nodes.append({
                "name": mk_name,
                "translation": [round(float(c), 4) for c in mk_tr],
                "extras": dict(mk_ex),
            })

    if root_children:
        gltf_nodes[0]["children"] = root_children

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _put_img_bytes(raw: bytes, mime: str, tag: str) -> int:
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    alb_srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
    alb_buf = io.BytesIO()
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(alb_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "albedo")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(orm_buf, "JPEG", quality=95, subsampling=0, optimize=True)
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "normal")

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.92},
    }
    if em_full is not None and em_max > 1e-4:
        em_srgb = np.power(np.clip(em_full / em_max, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "JPEG", quality=95)
        tx_em = _put_img_bytes(em_buf.getvalue(), "image/jpeg", "emissive")
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts: List[bytes] = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        packed_parts.append(b"\0" * pad)
        off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed_parts.append(raw)
        off += len(raw)
    binb = b"".join(packed_parts) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "Krator Iziz & Vassals 1K Prop Compiler v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": gltf_nodes,
        "meshes": gltf_meshes,
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec = copy.deepcopy(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    del alb, ao_1k, rgh_1k, met_1k, nrm, em_full, orm_512
    gc.collect()
    return rec


# ===========================================================================================================
# 4. MATERIAL PALETTE SLOTS FOR IZIZ, PORTA MARR, PYLON, TALIA, DILIHAN, SHELL & EIDOLON
# ===========================================================================================================

MAT_STEEL_LEGION = {"color": "#9ca4ad", "metallic": 0.94, "roughness": 0.22, "library": "metal.steel.hammered", "relief": "watered_fluted"}
MAT_STEEL_DAMASCUS = {"color": "#7b848e", "metallic": 0.94, "roughness": 0.19, "pattern": "talia/damascene-niello", "pat_mix": 0.55, "relief": "watered_fluted"}
MAT_NIELLO_DARK = {"color": "#20242c", "metallic": 0.88, "roughness": 0.26, "pattern": "talia/damascene-niello", "pat_mix": 0.45, "relief": "watered_fluted"}
MAT_GILT_BRONZE = {"color": "#d6a43e", "metallic": 0.94, "roughness": 0.20, "library": "metal.brass.burnished", "relief": "watered_fluted"}
MAT_GOLD_ORNATE = {"color": "#ebbf4e", "metallic": 0.97, "roughness": 0.15, "library": "metal.gold", "relief": "watered_fluted"}
MAT_COPPER_BURNISHED = {"color": "#c86c3a", "metallic": 0.93, "roughness": 0.24, "library": "metal.copper.mantra", "relief": "watered_fluted"}
MAT_VERDIGRIS = {"color": "#4f8d7a", "metallic": 0.62, "roughness": 0.44, "library": "metal.bronze.verdigris", "relief": "salamander_scute"}
MAT_GUNMETAL_PYLON = {"color": "#454c54", "metallic": 0.88, "roughness": 0.34, "library": "metal.iron", "relief": "watered_fluted"}
MAT_LEAD_PEWTER = {"color": "#747b82", "metallic": 0.84, "roughness": 0.42, "library": "metal.lead.sheet", "relief": "salamander_scute"}
MAT_ASH_SHAFT = {"color": "#785536", "metallic": 0.00, "roughness": 0.56, "library": "wood.timber", "relief": "pleated_hakama"}
MAT_WALNUT_DARK = {"color": "#4e2e1b", "metallic": 0.00, "roughness": 0.46, "library": "wood.mahogany", "relief": "pleated_hakama"}
MAT_IVORY_CARVED = {"color": "#ebe3cf", "metallic": 0.00, "roughness": 0.30, "library": "bone.ivory", "relief": "pleated_hakama"}
MAT_IZIZ_ORANGE_LACQ = {"color": "#e07a2a", "metallic": 0.04, "roughness": 0.36, "pattern": "iziz/clavus-sun-orb", "pat_mix": 0.35, "relief": "pleated_hakama"}
MAT_LEATHER_OXBLOOD = {"color": "#6d251b", "metallic": 0.00, "roughness": 0.54, "library": "leather.cuir_bouilli", "relief": "salamander_scute"}
MAT_LEATHER_TAN = {"color": "#7f4f2b", "metallic": 0.00, "roughness": 0.56, "library": "leather.buckskin", "relief": "salamander_scute"}
MAT_MARR_AZULEJO = {"color": "#e9e5dc", "metallic": 0.02, "roughness": 0.22, "pattern": "marr/azulejo-maritime", "pat_mix": 0.78, "relief": "quilted_kazaghand"}
MAT_TERRACOTTA_ZEER = {"color": "#b85c3a", "metallic": 0.00, "roughness": 0.74, "library": "ceramic.terracotta", "relief": "salamander_scute"}
MAT_OXBLOOD_BRICK = {"color": "#7a2c22", "metallic": 0.00, "roughness": 0.68, "library": "brick.oxblood", "relief": "salamander_scute"}
MAT_HYPERBAMBOO = {"color": "#587e42", "metallic": 0.00, "roughness": 0.38, "library": "bark.bamboo.jade", "relief": "pleated_hakama"}
MAT_CRAB_CARAPACE = {"color": "#8c3b24", "metallic": 0.08, "roughness": 0.32, "library": "leather.chitin.carapace", "relief": "salamander_scute"}


# ===========================================================================================================
# 5. BUILD ALL 69 WAVE #3 PROPS & EDIBLES
# ===========================================================================================================

def build_all_69_props() -> List[Dict[str, Any]]:
    core_meta = _load_core_prop_meta()
    props: List[Dict[str, Any]] = []

    def _emit_core(
        pid: str,
        m: gnat.NativePropMesh,
        mats: Sequence[Dict[str, Any]],
        stages: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
        markers: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
        point: Optional[List[float]] = None,
    ) -> None:
        # point: this model's own rim or first bite, where it lies elsewhere than on the older model props.json describes
        meta = core_meta[pid] if point is None else {**core_meta[pid], "point": point}
        props.append(_export_prop_glb(pid, m, mats, meta, stage_nodes=stages, marker_nodes=markers))

    # -------------------- PART A.1: IZANI & LEGION (17) --------------------
    # 1. msh_izani_crab_boarding_corvus_pike (blade [0.79, 1.33])
    _emit_core(
        "msh_izani_crab_boarding_corvus_pike",
        _build_hasta_or_pilum(-0.62, 0.79, 1.33, has_wings=True, has_corvus_hook=True),
        [MAT_STEEL_LEGION, MAT_CRAB_CARAPACE, MAT_ASH_SHAFT, MAT_IZIZ_ORANGE_LACQ],
    )
    # 2. msh_izani_gladius (blade [0.059, 0.845])
    _emit_core(
        "msh_izani_gladius",
        _build_gladius_or_sword(0.059, 0.845, 0.032, waisted=True),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_IVORY_CARVED, MAT_IZIZ_ORANGE_LACQ],
    )
    # 3. msh_izani_hasta (blade [0.983, 1.267])
    _emit_core(
        "msh_izani_hasta",
        _build_hasta_or_pilum(-0.74, 0.983, 1.267),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_ASH_SHAFT, MAT_LEATHER_OXBLOOD],
    )
    # 4. msh_izani_pilum (blade [1.013, 1.267])
    _emit_core(
        "msh_izani_pilum",
        _build_hasta_or_pilum(-0.72, 1.013, 1.267, is_pilum=True),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_ASH_SHAFT, MAT_IZIZ_ORANGE_LACQ],
    )
    # 5. msh_izani_plumbata (blade [0.121, 0.319], length 0.55)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.23, 0.004), (-0.20, 0.011), (0.09, 0.011), (0.121, 0.022), (0.165, 0.020), (0.185, 0.007), (0.285, 0.006)], n_seg=16, mat_slot=2)
    _add_lathe_y(m, [(0.112, 0.012), (0.136, 0.023), (0.168, 0.021), (0.184, 0.009)], n_seg=18, mat_slot=1)
    _add_fullered_blade(m, [(0.0, 0.275, 0.0), (0.0, 0.292, 0.0), (0.0, 0.319, 0.0)], [0.006, 0.019, 0.002], [0.006, 0.008, 0.002], mat_blade=0)
    for fa in (0.0, 0.5 * math.pi):
        m.add_box((math.cos(fa) * 0.001, -0.175, math.sin(fa) * 0.001), (0.024 if fa == 0 else 0.002, 0.042, 0.002 if fa == 0 else 0.024), mat_slot=3)
    _emit_core("msh_izani_plumbata", m, [MAT_STEEL_LEGION, MAT_LEAD_PEWTER, MAT_ASH_SHAFT, MAT_IZIZ_ORANGE_LACQ])

    # 6. msh_izani_pugio (blade [0.05, 0.38])
    _emit_core(
        "msh_izani_pugio",
        _build_gladius_or_sword(0.050, 0.380, 0.028, waisted=True),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_IZIZ_ORANGE_LACQ, MAT_GILT_BRONZE],
    )
    # 7. msh_izani_legion_clipeus
    _emit_core(
        "msh_izani_legion_clipeus",
        _build_shield_mesh("round", 0.42, 0.42, 0.068, boss_r=0.082, spine_rib=False),
        [{"custom_band_fn": _band_izani_shield_blazon("#e07a2a", "#dfb248", seed=7)}, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 8. msh_izani_legion_gladius (blade [0.059, 0.80])
    _emit_core(
        "msh_izani_legion_gladius",
        _build_gladius_or_sword(0.059, 0.800, 0.030, waisted=False),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_STEEL_LEGION],
    )
    # 9. msh_izani_legion_hasta (blade [0.938, 1.267])
    _emit_core(
        "msh_izani_legion_hasta",
        _build_hasta_or_pilum(-0.74, 0.938, 1.267, has_wings=True),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_ASH_SHAFT, MAT_IZIZ_ORANGE_LACQ],
    )
    # 10. msh_izani_legion_hexagonal_shield
    _emit_core(
        "msh_izani_legion_hexagonal_shield",
        _build_shield_mesh("hex", 0.38, 0.54, 0.055, boss_r=0.078, spine_rib=True),
        [{"custom_band_fn": _band_izani_shield_blazon("#d96e22", "#e2b64c", seed=10)}, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 11. msh_izani_legion_manuballista (`grip: "trigger"` -> barrel/bolt track along +Z, buttstock -Z, top +Y!)
    m = gnat.NativePropMesh()
    # Stock & tiller matching `stock: [0,0.035,-0.11, 0,0.035,-0.33, ...]` and `support: [0,0.055,0.1 .. 0.28]`
    m.add_box((0.0, 0.048, 0.08), (0.022, 0.022, 0.36), mat_slot=2)  # Main walnut tiller (-0.28 .. +0.44)
    m.add_box((0.0, 0.022, -0.22), (0.024, 0.032, 0.12), mat_slot=2)  # Shoulder buttstock
    _add_swept_tube(m, [(0.0, -0.055, -0.015), (0.0, 0.015, 0.0), (0.0, 0.042, 0.010)], [(0.013, 0.018)] * 3, mat_slot=2, n_seg=10)
    # Trigger lever & top grooved bronze bolt-slider rail (+Y) + bolt
    _add_swept_tube(m, [(0.0, 0.018, 0.025), (0.0, -0.022, 0.035)], [(0.004, 0.005)] * 2, mat_slot=0, n_seg=8)
    m.add_box((0.0, 0.073, 0.14), (0.012, 0.006, 0.28), mat_slot=1)
    _add_lathe_z(m, [(0.06, 0.005), (0.44, 0.005), (0.50, 0.011), (0.56, 0.0015)], n_seg=10, mat_slot=0, offset=(0.0, 0.082, 0.0))
    # Front bronze kambestrion frame & twin vertical torsion canisters at z = +0.36, x = ±0.13
    m.add_box((0.0, 0.056, 0.36), (0.165, 0.042, 0.028), mat_slot=1)
    for sx in (-1.0, 1.0):
        _add_lathe_y(m, [(-0.015, 0.034), (0.125, 0.034)], n_seg=16, mat_slot=1, offset=(sx * 0.135, 0.0, 0.36))
        _add_lathe_y(m, [(-0.008, 0.026), (0.118, 0.026)], n_seg=14, mat_slot=3, offset=(sx * 0.135, 0.0, 0.36))
        # Steel prod arms sweeping outward & back + taut bowstring to slider nut at z = +0.06
        arm_tip = (sx * 0.31, 0.062, 0.24)
        _add_swept_tube(m, [(sx * 0.135, 0.062, 0.36), (sx * 0.24, 0.062, 0.32), arm_tip], [(0.012, 0.016), (0.010, 0.013), (0.006, 0.008)], mat_slot=0, n_seg=10)
        _add_swept_tube(m, [arm_tip, (0.0, 0.078, 0.06)], [(0.0032, 0.0032)] * 2, mat_slot=3, n_seg=7)
    _emit_core("msh_izani_legion_manuballista", m, [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_TAN])

    # 12. msh_izani_legion_oval_shield
    _emit_core(
        "msh_izani_legion_oval_shield",
        _build_shield_mesh("oval", 0.36, 0.56, 0.065, boss_r=0.080, spine_rib=True),
        [{"custom_band_fn": _band_izani_shield_blazon("#e07a2a", "#dfb248", seed=12)}, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 13. msh_izani_legion_parma
    _emit_core(
        "msh_izani_legion_parma",
        _build_shield_mesh("round", 0.31, 0.31, 0.052, boss_r=0.068, spine_rib=False),
        [{"custom_band_fn": _band_izani_shield_blazon("#c85a1c", "#e4b84e", seed=13)}, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 14. msh_izani_legion_pilum (blade [0.982, 1.268])
    _emit_core(
        "msh_izani_legion_pilum",
        _build_hasta_or_pilum(-0.74, 0.982, 1.268, is_pilum=True),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_ASH_SHAFT, MAT_LEATHER_OXBLOOD],
    )
    # 15. msh_izani_legion_plumbata (blade [0.121, 0.319])
    m_pl2 = copy.deepcopy(m)
    m_pl2 = gnat.NativePropMesh()
    _add_lathe_y(m_pl2, [(-0.23, 0.004), (-0.19, 0.011), (0.095, 0.011), (0.125, 0.024), (0.170, 0.022), (0.190, 0.007), (0.285, 0.006)], n_seg=16, mat_slot=2)
    _add_lathe_y(m_pl2, [(0.115, 0.013), (0.145, 0.025), (0.175, 0.022), (0.192, 0.008)], n_seg=18, mat_slot=1)
    _add_fullered_blade(m_pl2, [(0.0, 0.275, 0.0), (0.0, 0.294, 0.0), (0.0, 0.319, 0.0)], [0.006, 0.021, 0.002], [0.006, 0.008, 0.002], mat_blade=0)
    for fa in (0.0, 0.5 * math.pi):
        m_pl2.add_box((0.0, -0.175, 0.0), (0.025 if fa == 0 else 0.002, 0.044, 0.002 if fa == 0 else 0.025), mat_slot=3)
    _emit_core("msh_izani_legion_plumbata", m_pl2, [MAT_STEEL_LEGION, MAT_LEAD_PEWTER, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD])

    # 16. msh_izani_legion_pugio (blade [0.05, 0.395])
    _emit_core(
        "msh_izani_legion_pugio",
        _build_gladius_or_sword(0.050, 0.395, 0.029, waisted=True),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_NIELLO_DARK],
    )
    # 17. msh_izani_legion_scutum
    _emit_core(
        "msh_izani_legion_scutum",
        _build_shield_mesh("scutum", 0.37, 0.55, 0.115, boss_r=0.088, spine_rib=True),
        [{"custom_band_fn": _band_izani_shield_blazon("#e07a2a", "#e4b84e", seed=17)}, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )

    # -------------------- PART A.2: TALIA DAMASCENE-NIELLO (12) --------------------
    # 18. msh_iziz_talia_baton (blade [0.49, 0.625], support [0,-0.1,0,0,0.392,0])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.021), (-0.11, 0.015), (0.47, 0.016), (0.49, 0.024)], n_seg=18, mat_slot=2)
    _add_helical_cord(m, lambda t: (math.cos(t * 24.0) * 0.0165, -0.09 + 0.22 * t, math.sin(t * 24.0) * 0.0165), 30, 0.0026, mat_slot=3, n_seg=7)
    _add_lathe_y(m, [(0.488, 0.022), (0.555, 0.036), (0.615, 0.022), (0.628, 0.006)], n_seg=18, mat_slot=1)
    for fi in range(6):
        ang = fi * TAU / 6.0
        ca, sa = math.cos(ang), math.sin(ang)
        _add_swept_tube(
            m,
            [(ca * 0.022, 0.492, sa * 0.022), (ca * 0.052, 0.556, sa * 0.052), (ca * 0.020, 0.622, sa * 0.020)],
            [(0.004, 0.010), (0.0045, 0.018), (0.003, 0.008)],
            mat_slot=0,
            n_seg=8,
        )
    _emit_core("msh_iziz_talia_baton", m, [MAT_STEEL_DAMASCUS, MAT_GILT_BRONZE, MAT_NIELLO_DARK, MAT_IVORY_CARVED])

    # 19. msh_iziz_talia_buckler
    _emit_core(
        "msh_iziz_talia_buckler",
        _build_shield_mesh("round", 0.21, 0.21, 0.042, boss_r=0.062, spine_rib=False),
        [{"custom_band_fn": _band_talia_sun_giant_niello("#2a3038", "#e8e3d6", "#dfb248")}, MAT_GILT_BRONZE, MAT_NIELLO_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 20. msh_iziz_talia_clipeus
    _emit_core(
        "msh_iziz_talia_clipeus",
        _build_shield_mesh("round", 0.41, 0.41, 0.065, boss_r=0.082, spine_rib=False),
        [{"custom_band_fn": _band_talia_sun_giant_niello("#f4f1ea", "#1c2028", "#d8a83e")}, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 21. msh_iziz_talia_gladius (blade [0.05, 0.655])
    _emit_core(
        "msh_iziz_talia_gladius",
        _build_gladius_or_sword(0.050, 0.655, 0.030, waisted=True),
        [MAT_STEEL_DAMASCUS, MAT_GILT_BRONZE, MAT_IVORY_CARVED, MAT_NIELLO_DARK],
    )
    # 22. msh_iziz_talia_oval_shield
    _emit_core(
        "msh_iziz_talia_oval_shield",
        _build_shield_mesh("oval", 0.36, 0.56, 0.068, boss_r=0.080, spine_rib=True),
        [{"custom_band_fn": _band_talia_sun_giant_niello("#f4f1ea", "#1c2028", "#d8a83e")}, MAT_STEEL_DAMASCUS, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 23. msh_iziz_talia_pilum (blade [0.923, 1.268])
    _emit_core(
        "msh_iziz_talia_pilum",
        _build_hasta_or_pilum(-0.74, 0.923, 1.268, is_pilum=True),
        [MAT_STEEL_DAMASCUS, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_NIELLO_DARK],
    )
    # 24. msh_iziz_talia_pugio (blade [0.05, 0.345])
    _emit_core(
        "msh_iziz_talia_pugio",
        _build_gladius_or_sword(0.050, 0.345, 0.027, waisted=True),
        [MAT_STEEL_DAMASCUS, MAT_GILT_BRONZE, MAT_IVORY_CARVED, MAT_NIELLO_DARK],
    )
    # 25. msh_iziz_talia_pugio_scabbard
    _emit_core(
        "msh_iziz_talia_pugio_scabbard",
        _build_scabbard_mesh(0.32, 0.031),
        [MAT_NIELLO_DARK, MAT_GILT_BRONZE, MAT_STEEL_DAMASCUS],
    )
    # 26. msh_iziz_talia_scutum
    _emit_core(
        "msh_iziz_talia_scutum",
        _build_shield_mesh("scutum", 0.36, 0.54, 0.110, boss_r=0.086, spine_rib=True),
        [{"custom_band_fn": _band_talia_sun_giant_niello("#f4f1ea", "#1c2028", "#e07a2a")}, MAT_GILT_BRONZE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 27. msh_iziz_talia_spatha (blade [0.058, 0.825])
    _emit_core(
        "msh_iziz_talia_spatha",
        _build_gladius_or_sword(0.058, 0.825, 0.027, waisted=False),
        [MAT_STEEL_DAMASCUS, MAT_GILT_BRONZE, MAT_IVORY_CARVED, MAT_NIELLO_DARK],
    )
    # 28. msh_iziz_talia_spatha_scabbard
    _emit_core(
        "msh_iziz_talia_spatha_scabbard",
        _build_scabbard_mesh(0.78, 0.031),
        [MAT_LEATHER_OXBLOOD, MAT_GILT_BRONZE, MAT_STEEL_DAMASCUS],
    )
    # 29. msh_iziz_talia_tower_shield
    _emit_core(
        "msh_iziz_talia_tower_shield",
        _build_shield_mesh("tower", 0.38, 0.66, 0.115, boss_r=0.090, spine_rib=True),
        [{"custom_band_fn": _band_talia_sun_giant_niello("#f4f1ea", "#1e222a", "#d8a83e")}, MAT_STEEL_DAMASCUS, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )

    # -------------------- PART A.3: CENTURION, ORNATE & CHEVRON AUXILIARY (10) --------------------
    # 30. msh_centurion_shield
    _emit_core(
        "msh_centurion_shield",
        _build_shield_mesh("scutum", 0.38, 0.56, 0.118, boss_r=0.094, spine_rib=True),
        [{"custom_band_fn": _band_izani_shield_blazon("#e07a2a", "#ebbf4e", ornate=True, seed=30)}, MAT_GOLD_ORNATE, MAT_WALNUT_DARK, MAT_LEATHER_OXBLOOD],
    )
    # 31. msh_centurion_sword (blade [0.059, 0.83])
    _emit_core(
        "msh_centurion_sword",
        _build_gladius_or_sword(0.059, 0.830, 0.032, waisted=True),
        [MAT_STEEL_LEGION, MAT_GOLD_ORNATE, MAT_IVORY_CARVED, MAT_GOLD_ORNATE],
    )
    # 32. iziz_ornate_shield
    _emit_core(
        "iziz_ornate_shield",
        _build_shield_mesh("scutum", 0.39, 0.57, 0.120, boss_r=0.098, spine_rib=True),
        [{"custom_band_fn": _band_izani_shield_blazon("#c8581a", "#f2c858", ornate=True, seed=32)}, MAT_GOLD_ORNATE, MAT_WALNUT_DARK, MAT_IZIZ_ORANGE_LACQ],
    )
    # 33. iziz_ornate_sword (blade [0.057, 0.83])
    _emit_core(
        "iziz_ornate_sword",
        _build_gladius_or_sword(0.057, 0.830, 0.031, waisted=True),
        [MAT_STEEL_DAMASCUS, MAT_GOLD_ORNATE, MAT_IVORY_CARVED, MAT_GOLD_ORNATE],
    )
    # 34. msh_chevron_composite_bow (`string: [0,0.642,-0.128, 0,-0.642,-0.128]` -> ZERO static string vertices!)
    m = gnat.NativePropMesh()
    bow_pts = [
        (0.0, -0.642, -0.128),
        (0.0, -0.540, -0.055),
        (0.0, -0.380, 0.048),
        (0.0, -0.180, 0.036),
        (0.0, -0.075, 0.006),
        (0.0, 0.000, 0.000),
        (0.0, 0.075, 0.006),
        (0.0, 0.180, 0.036),
        (0.0, 0.380, 0.048),
        (0.0, 0.540, -0.055),
        (0.0, 0.642, -0.128),
    ]
    bow_r = [
        (0.007, 0.009), (0.009, 0.014), (0.011, 0.020), (0.012, 0.020),
        (0.014, 0.018), (0.015, 0.019), (0.014, 0.018),
        (0.012, 0.020), (0.011, 0.020), (0.009, 0.014), (0.007, 0.009),
    ]
    _add_swept_tube(m, bow_pts, bow_r, mat_slot=0, n_seg=14)
    _add_lathe_y(m, [(-0.075, 0.017), (0.075, 0.017)], n_seg=16, mat_slot=2, scale_xz=(0.86, 1.08))
    for sy in (-1.0, 1.0):
        _add_swept_tube(m, [(0.0, sy * 0.54, -0.055), (0.0, sy * 0.652, -0.132)], [(0.008, 0.012), (0.005, 0.008)], mat_slot=1, n_seg=10)
        m.add_box((0.0, sy * 0.12, 0.018), (0.014, 0.014, 0.020), mat_slot=3)
    _emit_core("msh_chevron_composite_bow", m, [MAT_WALNUT_DARK, MAT_IVORY_CARVED, MAT_LEATHER_OXBLOOD, MAT_GILT_BRONZE])

    # 35. msh_chevron_curved_saber (blade [0.057, 0.89] — inward-curving sabre -> convex cutting edge toward +Z!)
    m = gnat.NativePropMesh()
    _add_swept_tube(
        m,
        [(0.0, -0.115, -0.024), (0.0, -0.085, -0.008), (0.0, 0.0, 0.0), (0.0, 0.048, 0.0)],
        [(0.018, 0.022), (0.014, 0.018), (0.014, 0.018), (0.015, 0.020)],
        mat_slot=2,
        n_seg=16,
    )
    # Chevron-angled crossguard quillons
    _add_swept_tube(m, [(0.0, 0.036, -0.068), (0.0, 0.054, 0.0), (0.0, 0.036, 0.068)], [(0.007, 0.009), (0.012, 0.016), (0.007, 0.009)], mat_slot=1, n_seg=10)
    # Curved single-edged blade: convex belly forward (+Z), tip curving back (-Z)
    sab_spine = [
        (0.0, 0.057, 0.002),
        (0.0, 0.240, 0.016),
        (0.0, 0.460, 0.022),
        (0.0, 0.680, 0.004),
        (0.0, 0.820, -0.032),
        (0.0, 0.890, -0.064),
    ]
    _add_fullered_blade(
        m,
        sab_spine,
        [0.021, 0.022, 0.024, 0.025, 0.017, 0.002],
        [0.007, 0.0065, 0.006, 0.005, 0.0038, 0.0015],
        edge_dir=(0.0, 0.0, 1.0),
        mat_blade=0,
        mat_fuller=1,
        double_edged=False,
    )
    _emit_core("msh_chevron_curved_saber", m, [MAT_STEEL_DAMASCUS, MAT_GILT_BRONZE, MAT_LEATHER_TAN])

    # 36. msh_chevron_mace (blade [0.505, 0.61])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.13, 0.020), (-0.10, 0.015), (0.49, 0.016), (0.508, 0.024)], n_seg=18, mat_slot=2)
    _add_lathe_y(m, [(0.505, 0.022), (0.558, 0.034), (0.605, 0.020), (0.625, 0.005)], n_seg=16, mat_slot=1)
    for fi in range(6):
        ang = fi * TAU / 6.0
        ca, sa = math.cos(ang), math.sin(ang)
        _add_swept_tube(
            m,
            [(ca * 0.020, 0.508, sa * 0.020), (ca * 0.056, 0.558, sa * 0.056), (ca * 0.018, 0.610, sa * 0.018)],
            [(0.004, 0.009), (0.005, 0.020), (0.003, 0.008)],
            mat_slot=0,
            n_seg=8,
        )
    _emit_core("msh_chevron_mace", m, [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_ASH_SHAFT])

    # 37. msh_chevron_scabbard
    _emit_core(
        "msh_chevron_scabbard",
        _build_scabbard_mesh(0.76, 0.030),
        [MAT_LEATHER_TAN, MAT_GILT_BRONZE, MAT_STEEL_LEGION],
    )
    # 38. msh_chevron_spear (blade [0.881, 1.261])
    _emit_core(
        "msh_chevron_spear",
        _build_hasta_or_pilum(-0.70, 0.881, 1.261, has_wings=True),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_ASH_SHAFT, MAT_LEATHER_TAN],
    )
    # 39. msh_chevron_straight_sword (blade [0.058, 0.81])
    _emit_core(
        "msh_chevron_straight_sword",
        _build_gladius_or_sword(0.058, 0.810, 0.028, waisted=False),
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_LEATHER_TAN, MAT_GILT_BRONZE],
    )

    # -------------------- PART A.4: EXCLAVE, CUT, BOWL & MARITIME (9) --------------------
    # 40. dil_aidol_caliper_lockplate (`grip: "flat"`, `upright: [1,0,0]`, `Slot_Part_0`)
    m = gnat.NativePropMesh()
    # Banana-curved Aidol Republican steel lockplate + hammer cock + brass vernier slide caliper jaws
    m.add_box((0.006, 0.018, 0.012), (0.005, 0.024, 0.088), mat_slot=0)
    _add_swept_tube(m, [(0.012, 0.022, -0.020), (0.014, 0.068, -0.005), (0.014, 0.075, 0.022)], [(0.005, 0.008)] * 3, mat_slot=0, n_seg=8)
    m.add_box((0.013, 0.030, 0.028), (0.008, 0.012, 0.020), mat_slot=1)  # Brass flash-pan
    # Brass vernier caliper rule & jaws gripping the lockplate
    m.add_box((-0.006, -0.022, 0.0), (0.003, 0.009, 0.115), mat_slot=1)
    for jz in (-0.088, 0.088):
        m.add_box((-0.002, 0.008, jz), (0.004, 0.032, 0.008), mat_slot=1)
    _emit_core(
        "dil_aidol_caliper_lockplate",
        m,
        [MAT_STEEL_LEGION, MAT_GILT_BRONZE],
        markers=[("Slot_Part_0", (0.012, 0.020, 0.005), {"slot": "Slot_Part_0"})],
    )

    # 41. dil_zeer_porous_cooler_jar (`Sip_0..2`, `point: [0.076, 0.126, -0.023]`)
    v_zeer = gnat.NativePropMesh()
    zx = 0.046
    _add_lathe_y(
        v_zeer,
        [
            (-0.088, 0.005), (-0.084, 0.044), (-0.035, 0.068), (0.030, 0.066),
            (0.082, 0.038), (0.120, 0.042), (0.126, 0.038), (0.082, 0.033), (0.020, 0.050), (-0.045, 0.005),
        ],
        n_seg=26,
        mat_slot=0,
        offset=(zx, 0.0, 0.0),
    )
    # Wet evaporative linen belly wrap & braided cord
    _add_lathe_y(v_zeer, [(-0.042, 0.067), (0.042, 0.067)], n_seg=26, mat_slot=1, offset=(zx, 0.0, 0.0))
    _add_swept_tube(v_zeer, [(zx - 0.038, 0.095, 0.0), (zx - 0.064, 0.045, 0.0), (zx - 0.056, -0.025, 0.0)], [(0.008, 0.010)] * 3, mat_slot=0, n_seg=10)
    zeer_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_zeer, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.114, 0.035), ("Sip_1", 0.082, 0.032), ("Sip_2", 0.046, 0.042)]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=20, mat_slot=2)
        zeer_stages.append((snm, sm_w, (zx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    _emit_core(
        "dil_zeer_porous_cooler_jar",
        gnat.NativePropMesh(),
        [
            MAT_TERRACOTTA_ZEER,
            {"color": "#dcd4c0", "metallic": 0.00, "roughness": 0.68, "library": "cloth.linen.sea", "relief": "pleated_hakama"},
            {"color": "#5ca6bd", "metallic": 0.04, "roughness": 0.08, "relief": "watered_fluted"},
        ],
        stages=zeer_stages,
        markers=[("Sip_Pos", (0.076, 0.126, -0.023), {"socket": "Sip_Pos"})],
        point=[0.076, 0.126, -0.023],
    )

    # 42. cut_hyperbamboo_billhook (blade [0.20, 0.58] — forward-hooked inner concave edge toward +Z)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.16, 0.019), (-0.06, 0.017), (-0.055, 0.021), (-0.05, 0.017), (0.08, 0.017), (0.085, 0.021), (0.09, 0.017), (0.18, 0.018)], n_seg=18, mat_slot=2)
    _add_lathe_y(m, [(0.165, 0.022), (0.205, 0.021)], n_seg=18, mat_slot=1)
    bh_pts = [(0.0, 0.20, 0.002), (0.0, 0.34, 0.010), (0.0, 0.48, 0.024), (0.0, 0.555, 0.062), (0.0, 0.575, 0.105), (0.0, 0.535, 0.138)]
    bh_r = [(0.005, 0.024), (0.005, 0.036), (0.0045, 0.038), (0.004, 0.030), (0.0035, 0.018), (0.002, 0.004)]
    _add_swept_tube(m, bh_pts, bh_r, mat_slot=0, n_seg=12)
    _emit_core("cut_hyperbamboo_billhook", m, [MAT_STEEL_LEGION, MAT_GILT_BRONZE, MAT_HYPERBAMBOO])

    # 43. cut_measure_melon_half (`Bite_0..2`)
    v_mel = gnat.NativePropMesh()
    # Ribbed green-and-gold Cut measure-melon rind bowl + wax/brass calibration stamp
    _add_lathe_y(v_mel, [(-0.042, 0.004), (-0.038, 0.052), (-0.010, 0.082), (0.022, 0.088), (0.024, 0.076), (-0.012, 0.064), (-0.030, 0.004)], n_seg=22, mat_slot=0, offset=(0.032, 0.0, 0.0), flute_amp=0.05, flute_freq=10)
    v_mel.add_box((0.032, -0.004, 0.086), (0.018, 0.016, 0.005), mat_slot=2)
    mel_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_mel, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for bi_k, (bnm, bz) in enumerate([("Bite_0", 0.040), ("Bite_1", 0.002), ("Bite_2", -0.036)]):
        bm_f = gnat.NativePropMesh()
        bm_f.add_box((0.032, 0.022, bz), (0.052, 0.016, 0.017), mat_slot=1)
        mel_stages.append((bnm, bm_f, (0.0, 0.0, 0.0), {"stage": bi_k, "edible": "food"}))
    _emit_core(
        "cut_measure_melon_half",
        gnat.NativePropMesh(),
        [
            {"color": "#4f7a38", "metallic": 0.00, "roughness": 0.52, "library": "surface.melon.rind", "relief": "pleated_hakama"},
            {"color": "#ee7e38", "metallic": 0.00, "roughness": 0.28, "relief": "salamander_scute"},
            MAT_GILT_BRONZE,
        ],
        stages=mel_stages,
        markers=[("Bite_Pos", (0.032, 0.036, 0.044), {"socket": "Bite_Pos"})],
    )

    # 44. bowl_brinelamp_gourd (`Sip_0..2`, `point: [0.056, 0.096, -0.012]`)
    v_grd = gnat.NativePropMesh()
    gx = 0.040
    _add_lathe_y(
        v_grd,
        [
            (-0.082, 0.004), (-0.075, 0.046), (-0.032, 0.058), (0.006, 0.030),
            (0.045, 0.044), (0.082, 0.018), (0.096, 0.020), (0.096, 0.015), (0.045, 0.032), (-0.040, 0.004),
        ],
        n_seg=24,
        mat_slot=0,
        offset=(gx, 0.0, 0.0),
    )
    _add_lathe_y(v_grd, [(-0.002, 0.033), (0.012, 0.033)], n_seg=22, mat_slot=1, offset=(gx, 0.0, 0.0))
    grd_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_grd, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.090, 0.014), ("Sip_1", 0.062, 0.026), ("Sip_2", 0.036, 0.030)]):
        sm_g = gnat.NativePropMesh()
        _add_lathe_y(sm_g, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=16, mat_slot=2)
        grd_stages.append((snm, sm_g, (gx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    _emit_core(
        "bowl_brinelamp_gourd",
        gnat.NativePropMesh(),
        [
            {"color": "#b4884a", "metallic": 0.00, "roughness": 0.56, "library": "organic.gourd", "relief": "salamander_scute"},
            {"color": "#dedad0", "metallic": 0.00, "roughness": 0.78, "library": "rock.halite.cut", "relief": "salamander_scute"},
            {"color": "#649e48", "metallic": 0.02, "roughness": 0.12, "emissive": "#4a8c38", "emissive_energy": 0.45},
        ],
        stages=grd_stages,
        markers=[("Sip_Pos", (0.056, 0.096, -0.012), {"socket": "Sip_Pos"})],
        point=[0.056, 0.096, -0.012],
    )

    # 45. brass_astrolabe (`grip: "flat"`, `upright: [1,0,0]`)
    m = gnat.NativePropMesh()
    # Suspension ring at palm (0,0,0), trilobed throne, outer mater rim & pierced rete star-wheel + alidade
    _add_swept_tube(m, [(0.0, -0.020, -0.012), (0.0, 0.0, 0.014), (0.0, 0.020, -0.012), (0.0, -0.020, -0.012)], [(0.004, 0.004)] * 4, mat_slot=0, n_seg=10)
    m.add_box((0.0, 0.0, -0.028), (0.006, 0.026, 0.018), mat_slot=0)
    cz_a = -0.135
    _add_lathe_y(m, [(-0.006, 0.096), (0.006, 0.096)], n_seg=28, mat_slot=1, offset=(0.0, 0.0, cz_a))  # Tympan plate
    ring_pts = [(0.0, math.cos(k * TAU / 28.0) * 0.102, cz_a + math.sin(k * TAU / 28.0) * 0.102) for k in range(29)]
    _add_swept_tube(m, ring_pts, [(0.007, 0.009)] * len(ring_pts), mat_slot=0, n_seg=10)
    # Wait — orient disc in YZ plane (`upright: [1,0,0]` means +X is normal to disc!)
    m = gnat.NativePropMesh()
    _add_swept_tube(m, [(0.0, 0.018, -0.016), (0.0, 0.0, 0.012), (0.0, -0.018, -0.016), (0.0, 0.018, -0.016)], [(0.0045, 0.0045)] * 4, mat_slot=0, n_seg=10)
    m.add_box((0.0, 0.0, -0.030), (0.007, 0.028, 0.018), mat_slot=0)
    # Mater disc in YZ plane centered at (0, 0, -0.145)
    disc_ring = [(0.0, math.cos(k * TAU / 28.0) * 0.104, -0.145 + math.sin(k * TAU / 28.0) * 0.104) for k in range(29)]
    _add_swept_tube(m, disc_ring, [(0.008, 0.008)] * len(disc_ring), mat_slot=0, n_seg=10)
    m.add_box((0.0, 0.0, -0.145), (0.0035, 0.072, 0.072), mat_slot=1)
    ecl_ring = [(0.006, 0.022 + math.cos(k * TAU / 22.0) * 0.058, -0.135 + math.sin(k * TAU / 22.0) * 0.058) for k in range(23)]
    _add_swept_tube(m, ecl_ring, [(0.004, 0.004)] * len(ecl_ring), mat_slot=0, n_seg=8)
    m.add_box((0.009, 0.0, -0.145), (0.003, 0.112, 0.008), mat_slot=2)  # Alidade sighting rule
    _emit_core("brass_astrolabe", m, [MAT_GILT_BRONZE, MAT_COPPER_BURNISHED, MAT_STEEL_LEGION])

    # 46. brass_spyglass
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.12, 0.022), (-0.11, 0.024), (0.08, 0.025)], n_seg=22, mat_slot=1)  # Leather barrel
    _add_lathe_y(m, [(-0.135, 0.018), (-0.115, 0.025), (0.075, 0.026), (0.090, 0.023)], n_seg=22, mat_slot=0)
    _add_lathe_y(m, [(0.088, 0.021), (0.215, 0.022), (0.222, 0.025), (0.340, 0.028), (0.355, 0.031)], n_seg=22, mat_slot=0)
    _add_lathe_y(m, [(0.350, 0.002), (0.354, 0.026)], n_seg=20, mat_slot=2)  # Objective glass lens
    _emit_core(
        "brass_spyglass",
        m,
        [
            MAT_GILT_BRONZE,
            MAT_LEATHER_OXBLOOD,
            {"color": "#7cc6d6", "metallic": 0.10, "roughness": 0.08, "library": "glass.moonglass", "relief": "watered_fluted"},
        ],
    )

    # 47. pleasure_banquet_tray (`grip: "flat"`, `upright: [1,0,0]`, `carry: [-0.15,0.03,0.27]`, 3 slots)
    m = gnat.NativePropMesh()
    # In `upright: [1,0,0]` left-hand flat-palm tray frame, +X points upward!
    m.add_box((0.008, 0.0, 0.12), (0.007, 0.185, 0.245), mat_slot=0)  # Polished Nero-marble slab
    tray_rim = [
        (0.020, -0.185, -0.125), (0.020, 0.185, -0.125),
        (0.020, 0.185, 0.365), (0.020, -0.185, 0.365), (0.020, -0.185, -0.125),
    ]
    _add_swept_tube(m, tray_rim, [(0.008, 0.008)] * 5, mat_slot=1, n_seg=10)
    _emit_core(
        "pleasure_banquet_tray",
        m,
        [
            {"color": "#23262c", "metallic": 0.04, "roughness": 0.16, "library": "stone.marble.black", "relief": "watered_fluted"},
            MAT_GOLD_ORNATE,
        ],
        markers=[
            ("Slot_Cup_0", (0.016, -0.085, 0.045), {"slot": "Slot_Cup_0"}),
            ("Slot_Cup_1", (0.016, 0.085, 0.045), {"slot": "Slot_Cup_1"}),
            ("Slot_Food_0", (0.016, 0.000, 0.235), {"slot": "Slot_Food_0"}),
        ],
    )

    # 48. pleasure_sorbet_goblet (`Bite_0..2`, `point: [0.045, 0.089, 0.025]`)
    v_gob = gnat.NativePropMesh()
    gx_s = 0.036
    _add_lathe_y(
        v_gob,
        [
            (-0.072, 0.003), (-0.068, 0.036), (-0.058, 0.010), (0.018, 0.009),
            (0.032, 0.018), (0.068, 0.048), (0.076, 0.050), (0.076, 0.045), (0.036, 0.014), (0.028, 0.003),
        ],
        n_seg=24,
        mat_slot=0,
        offset=(gx_s, 0.0, 0.0),
        flute_amp=0.04,
        flute_freq=12,
    )
    gob_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_gob, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for bi_k, (bnm, bx_o, by_o, bz_o, ms_i) in enumerate([
        ("Bite_0", gx_s, 0.086, 0.014, 1),
        ("Bite_1", gx_s - 0.014, 0.078, -0.012, 2),
        ("Bite_2", gx_s + 0.014, 0.074, -0.010, 1),
    ]):
        bm_s = gnat.NativePropMesh()
        _add_lathe_y(bm_s, [(-0.016, 0.003), (-0.004, 0.024), (0.012, 0.020), (0.022, 0.004)], n_seg=16, mat_slot=ms_i)
        gob_stages.append((bnm, bm_s, (bx_o, by_o, bz_o), {"stage": bi_k, "edible": "food"}))
    _emit_core(
        "pleasure_sorbet_goblet",
        gnat.NativePropMesh(),
        [
            MAT_GOLD_ORNATE,
            {"color": "#f0a628", "metallic": 0.00, "roughness": 0.32, "relief": "salamander_scute"},
            {"color": "#b21d38", "metallic": 0.00, "roughness": 0.26, "relief": "salamander_scute"},
        ],
        stages=gob_stages,
        markers=[("Bite_Pos", (0.045, 0.089, 0.025), {"socket": "Bite_Pos"})],
        point=[0.045, 0.089, 0.025],
    )

    # -------------------- PART B: 21 NET-NEW PROPS & PROGRESSIVE EDIBLES --------------------
    # 49. izn_watch_charter_truncheon
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [(-0.13, 0.023), (-0.10, 0.016), (0.07, 0.017), (0.085, 0.024), (0.10, 0.020), (0.38, 0.025), (0.42, 0.018)],
        n_seg=20,
        mat_slot=0,
        flute_amp=0.05,
        flute_freq=8,
    )
    for yb in (-0.11, 0.085, 0.24, 0.39):
        _add_lathe_y(m, [(yb - 0.010, 0.026), (yb + 0.010, 0.026)], n_seg=20, mat_slot=1)
    # Crowned Imperial Sun-Orb finial at y = 0.45
    _add_lathe_y(m, [(0.42, 0.012), (0.455, 0.032), (0.490, 0.012), (0.505, 0.003)], n_seg=18, mat_slot=1)
    props.append(_export_prop_glb(
        "izn_watch_charter_truncheon",
        m,
        [MAT_WALNUT_DARK, MAT_GILT_BRONZE],
        {
            "label": "Iziz Urban Watch Brass-Banded Charter Truncheon",
            "hand": "R", "kind": "blunt", "grip": "fist",
            "people": "izani", "culture_label": "Izani (Iziz)", "subset": "Iziz Civic & Watch Gear",
        },
    ))

    # 50. izn_forgemaster_actuator_spanner
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.18, 0.022), (-0.15, 0.017), (0.28, 0.019), (0.32, 0.026)], n_seg=16, mat_slot=0)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.0185, -0.08 + 0.18 * t, math.sin(t * 22.0) * 0.0185), 28, 0.003, mat_slot=2, n_seg=7)
    # Heavy C-jaw mech-leg hydraulic spanner head at y = 0.32..0.48
    jaw_pts = [
        (0.0, 0.34, -0.052), (0.0, 0.42, -0.068), (0.0, 0.48, -0.038),
        (0.0, 0.32, 0.000),
    ]
    _add_swept_tube(m, jaw_pts[:3], [(0.012, 0.022), (0.012, 0.024), (0.009, 0.016)], mat_slot=0, n_seg=10)
    _add_swept_tube(m, [(0.0, 0.33, 0.028), (0.0, 0.43, 0.062), (0.0, 0.485, 0.032)], [(0.012, 0.022), (0.012, 0.024), (0.009, 0.016)], mat_slot=0, n_seg=10)
    m.add_box((0.0, 0.33, 0.0), (0.016, 0.032, 0.048), mat_slot=1)
    props.append(_export_prop_glb(
        "izn_forgemaster_actuator_spanner",
        m,
        [MAT_GUNMETAL_PYLON, MAT_COPPER_BURNISHED, MAT_IZIZ_ORANGE_LACQ],
        {
            "label": "Iziz Forgemaster Mech-Actuator Spanner & Torque Ratchet",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Izani (Iziz)", "subset": "Iziz Forgemaster & Mech Crew",
        },
    ))

    # 51. izn_sun_orb_libation_patera
    m = gnat.NativePropMesh()
    # Fluted bronze handle at palm (0,0,0) along -Z/+Z? Wait: `upright: [0,1,0]` means +Y is upright bowl normal, handle at (0,0,0) extending Bowl forward (+Z)!
    _add_swept_tube(m, [(0.0, 0.0, -0.075), (0.0, 0.0, 0.055)], [(0.014, 0.014), (0.016, 0.016)], mat_slot=0, n_seg=16, flute_amp=0.06, flute_freq=8)
    _add_lathe_z(m, [(-0.098, 0.004), (-0.086, 0.022), (-0.072, 0.015)], n_seg=16, mat_slot=1)  # Ram/Sun finial
    # Shallow chased gilt-bronze patera dish centered at (0, 0.008, 0.165) with central raised Sun-Orb umbo!
    _add_lathe_y(
        m,
        [
            (-0.014, 0.004), (-0.012, 0.092), (0.016, 0.112), (0.020, 0.106),
            (-0.004, 0.082), (-0.004, 0.036), (0.018, 0.028), (0.022, 0.004),
        ],
        n_seg=28,
        mat_slot=1,
        offset=(0.0, 0.0, 0.165),
        flute_amp=0.03,
        flute_freq=16,
    )
    props.append(_export_prop_glb(
        "izn_sun_orb_libation_patera",
        m,
        [MAT_GILT_BRONZE, MAT_GOLD_ORNATE],
        {
            "label": "Chased Gilt-Bronze Izani Sun-Orb Libation Patera",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "izani", "culture_label": "Izani (Iziz)", "subset": "Iziz Civic & Temple",
        },
    ))

    # 52. izn_sidkin_ivory_seal_scroll
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.15, 0.024), (0.15, 0.024)], n_seg=22, mat_slot=0)  # Rolled vellum cylinder
    for sy in (-1.0, 1.0):
        _add_lathe_y(m, [(sy * 0.15, 0.014), (sy * 0.175, 0.028), (sy * 0.198, 0.010)], n_seg=18, mat_slot=1)
    # Orange ribbon band & hanging Sun-Orb wax bulla seal on +Z
    _add_lathe_y(m, [(-0.014, 0.026), (0.014, 0.026)], n_seg=22, mat_slot=2)
    _add_swept_tube(m, [(0.0, 0.0, 0.025), (0.0, -0.045, 0.038), (0.0, -0.075, 0.040)], [(0.003, 0.008)] * 3, mat_slot=2, n_seg=8)
    _add_lathe_z(m, [(0.034, 0.003), (0.037, 0.024), (0.046, 0.024), (0.049, 0.003)], n_seg=18, mat_slot=2, offset=(0.0, -0.082, 0.0))
    props.append(_export_prop_glb(
        "izn_sidkin_ivory_seal_scroll",
        m,
        [
            {"color": "#e8dec4", "metallic": 0.00, "roughness": 0.62, "library": "paper.parchment", "relief": "pleated_hakama"},
            MAT_IVORY_CARVED,
            MAT_IZIZ_ORANGE_LACQ,
        ],
        {
            "label": "Ivory-Roller Imperial Rescript Scroll & Sun-Orb Wax Bulla",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Izani (Iziz)", "subset": "Iziz Chancery & Vassal Charters",
        },
    ))

    # 53. marr_greta_charta_divider_case
    m = gnat.NativePropMesh()
    # Tapered green shagreen-leather & brass-mounted Porta Marr navigator's instrument etui + protruding brass chart dividers
    _add_lathe_y(m, [(-0.12, 0.016), (-0.11, 0.022), (0.08, 0.028)], n_seg=16, mat_slot=0, scale_xz=(0.72, 1.08))
    _add_lathe_y(m, [(-0.125, 0.017), (-0.095, 0.023), (0.068, 0.029), (0.084, 0.029)], n_seg=16, mat_slot=1, scale_xz=(0.74, 1.10))
    # Brass navigational dividers protruding from open top (+0.08 .. +0.20)
    for sz in (-0.016, 0.016):
        _add_swept_tube(m, [(0.0, 0.075, sz), (0.0, 0.175, sz * 0.25)], [(0.0045, 0.006), (0.004, 0.005)], mat_slot=1, n_seg=8)
    _add_lathe_x_ring = [(0.0, 0.182 + math.sin(a) * 0.016, math.cos(a) * 0.016) for a in np.linspace(0, TAU, 15)]
    _add_swept_tube(m, _add_lathe_x_ring, [(0.0045, 0.0045)] * 15, mat_slot=1, n_seg=8)
    props.append(_export_prop_glb(
        "marr_greta_charta_divider_case",
        m,
        [
            {"color": "#265248", "metallic": 0.02, "roughness": 0.44, "library": "leather.shagreen.rayskin", "relief": "salamander_scute"},
            MAT_GILT_BRONZE,
        ],
        {
            "label": "Gilda de Navigadarz Shagreen & Brass Hydrographic Divider Case",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Porta Marr", "subset": "Porta Marr Maritime & Guild Gear",
        },
    ))

    # 54. marr_xedaz_smuggler_shutter_lantern (`upright: [0,1,0]`)
    m = gnat.NativePropMesh()
    # Rear D-handle at palm (0,0,0), cylindrical verdigris-copper dark-lantern body at z = +0.068, bullseye lens on +Z!
    _add_swept_tube(m, [(0.0, -0.048, 0.032), (0.0, -0.042, 0.0), (0.0, 0.042, 0.0), (0.0, 0.048, 0.032)], [(0.008, 0.010)] * 4, mat_slot=1, n_seg=10)
    lz = 0.078
    _add_lathe_y(
        m,
        [(-0.088, 0.004), (-0.085, 0.048), (0.062, 0.048), (0.085, 0.032), (0.105, 0.036), (0.122, 0.005)],
        n_seg=22,
        mat_slot=0,
        offset=(0.0, 0.0, lz),
    )
    # Rotating shutter hood bezel & glowing amber bullseye glass on +Z face
    _add_lathe_z(m, [(lz + 0.042, 0.036), (lz + 0.056, 0.034), (lz + 0.058, 0.026)], n_seg=20, mat_slot=1, offset=(0.0, -0.010, 0.0))
    _add_lathe_z(m, [(lz + 0.054, 0.025), (lz + 0.064, 0.016), (lz + 0.067, 0.003)], n_seg=18, mat_slot=2, offset=(0.0, -0.010, 0.0))
    props.append(_export_prop_glb(
        "marr_xedaz_smuggler_shutter_lantern",
        m,
        [
            MAT_VERDIGRIS,
            MAT_COPPER_BURNISHED,
            {"color": "#ffb648", "metallic": 0.05, "roughness": 0.10, "emissive": "#ff9224", "emissive_energy": 2.6},
        ],
        {
            "label": "De Xedaz Canal Smuggler's Verdigris-Copper Bullseye Shutter Lantern",
            "hand": "L", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "izani", "culture_label": "Porta Marr", "subset": "Porta Marr Maritime & Guild Gear",
        },
    ))

    # 55. marr_azulejo_chocolate_molinillo_pot (`upright: [0,1,0]`)
    m = gnat.NativePropMesh()
    # Turned wooden side handle at palm (0,0,0) projecting at right angle from azulejo-glazed chocolatera pot at z = +0.085
    _add_lathe_z(m, [(-0.055, 0.015), (0.042, 0.013), (0.055, 0.018)], n_seg=16, mat_slot=1)
    pz = 0.096
    _add_lathe_y(
        m,
        [(-0.085, 0.004), (-0.082, 0.052), (-0.020, 0.064), (0.052, 0.042), (0.086, 0.048), (0.088, 0.042), (0.040, 0.036)],
        n_seg=24,
        mat_slot=0,
        offset=(0.0, 0.0, pz),
    )
    _add_lathe_y(m, [(0.082, 0.050), (0.092, 0.048)], n_seg=24, mat_slot=2, offset=(0.0, 0.0, pz))
    # Turned wooden molinillo frothing whisk handle & notched rings protruding upward (+0.04..+0.21)
    _add_lathe_y(m, [(0.030, 0.008), (0.195, 0.009), (0.215, 0.015), (0.225, 0.005)], n_seg=14, mat_slot=1, offset=(0.0, 0.0, pz))
    props.append(_export_prop_glb(
        "marr_azulejo_chocolate_molinillo_pot",
        m,
        [MAT_MARR_AZULEJO, MAT_WALNUT_DARK, MAT_COPPER_BURNISHED],
        {
            "label": "Porta Marr Azulejo Cacao Chocolatera Pot & Turned Molinillo Whisk",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "izani", "culture_label": "Porta Marr", "subset": "Porta Marr Hospitality & Trade",
        },
    ))

    # 56. marr_garita_speaking_trumpet
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [
            (-0.14, 0.022), (-0.12, 0.016), (0.08, 0.020), (0.24, 0.038),
            (0.38, 0.076), (0.43, 0.106), (0.435, 0.100), (0.37, 0.070), (0.10, 0.016),
        ],
        n_seg=24,
        mat_slot=0,
    )
    for yb, rb in ((-0.125, 0.023), (0.08, 0.023), (0.43, 0.108)):
        _add_lathe_y(m, [(yb - 0.008, rb), (yb + 0.008, rb)], n_seg=24, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.020, -0.07 + 0.14 * t, math.sin(t * 20.0) * 0.020), 26, 0.0028, mat_slot=2, n_seg=7)
    props.append(_export_prop_glb(
        "marr_garita_speaking_trumpet",
        m,
        [MAT_COPPER_BURNISHED, MAT_GILT_BRONZE, MAT_IZIZ_ORANGE_LACQ],
        {
            "label": "Porta Marr Estuary Garita Copper & Brass Speaking Trumpet",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Porta Marr", "subset": "Porta Marr Maritime & Guild Gear",
        },
    ))

    # 57. pyl_monolith_arc_cutter_torch
    m = gnat.NativePropMesh()
    # Insulated ribbed orange/gunmetal grip around (0,0,0), copper coil barrel & angled plasma nozzle along +Y/+Z
    _add_lathe_y(m, [(-0.14, 0.020), (-0.11, 0.024), (0.09, 0.024), (0.12, 0.030)], n_seg=18, mat_slot=0, flute_amp=0.06, flute_freq=8)
    _add_lathe_y(m, [(0.12, 0.026), (0.25, 0.026)], n_seg=18, mat_slot=1, flute_amp=0.08, flute_freq=14)
    # Angled gunmetal shroud & glowing cyan-white Ancient capacitor plasma electrode tip
    _add_swept_tube(m, [(0.0, 0.25, 0.0), (0.0, 0.34, 0.036), (0.0, 0.39, 0.072)], [(0.022, 0.022), (0.018, 0.018), (0.014, 0.014)], mat_slot=2, n_seg=14)
    _add_swept_tube(m, [(0.0, 0.385, 0.068), (0.0, 0.425, 0.098)], [(0.009, 0.009), (0.003, 0.003)], mat_slot=3, n_seg=12)
    # Trailing armoured power conduit stub at -Y
    _add_swept_tube(m, [(0.0, -0.14, 0.0), (0.0, -0.21, -0.024)], [(0.011, 0.011)] * 2, mat_slot=2, n_seg=10)
    props.append(_export_prop_glb(
        "pyl_monolith_arc_cutter_torch",
        m,
        [
            MAT_IZIZ_ORANGE_LACQ,
            MAT_COPPER_BURNISHED,
            MAT_GUNMETAL_PYLON,
            {"color": "#7af0ff", "metallic": 0.10, "roughness": 0.08, "emissive": "#4ce4ff", "emissive_energy": 3.0},
        ],
        {
            "label": "Pylon Salvagers' Guild Capacitor-Fed Monolith Arc-Cutter Torch",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Pylon", "subset": "Pylon Monolith Salvage Gear",
        },
    ))

    # 58. pyl_salvage_tithe_lead_tally
    m = gnat.NativePropMesh()
    # Brass wire tally ring at palm (0,0,0) suspending stamped 10%-tithe lead ingots & orange salvage lot plaques
    ring_p = [(0.0, -0.028 + math.sin(a) * 0.042, math.cos(a) * 0.042) for a in np.linspace(0, TAU, 22)]
    _add_swept_tube(m, ring_p, [(0.005, 0.005)] * len(ring_p), mat_slot=1, n_seg=8)
    for ix_t, (ox, oz, ang_z, ms_t) in enumerate([(-0.014, -0.020, -0.15, 0), (0.0, 0.004, 0.0, 2), (0.015, 0.024, 0.16, 0)]):
        m.add_box((ox, -0.125 - 0.012 * ix_t, oz), (0.006, 0.062, 0.026), mat_slot=ms_t)
    props.append(_export_prop_glb(
        "pyl_salvage_tithe_lead_tally",
        m,
        [MAT_LEAD_PEWTER, MAT_GILT_BRONZE, MAT_IZIZ_ORANGE_LACQ],
        {
            "label": "Pylon Ten-Percent Imperial Salvage Tithe Lead Tally Ring",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Pylon", "subset": "Pylon Monolith Salvage Gear",
        },
    ))

    # 59. tal_university_armillary_quadrant (`grip: "flat"`, `upright: [1,0,0]`)
    m = gnat.NativePropMesh()
    # 90-deg graduated brass & niello-steel astronomical sighting quadrant in YZ plane (normal +X)
    m.add_box((0.0, 0.0, 0.0), (0.007, 0.024, 0.22), mat_slot=1)  # Horizontal sighting limb (-0.11..+0.11 Z)
    m.add_box((0.0, -0.105, -0.095), (0.007, 0.105, 0.018), mat_slot=1)  # Vertical limb
    arc_q = [(0.0, -math.sin(a) * 0.195, -0.095 + math.cos(a) * 0.195) for a in np.linspace(0.0, 0.5 * math.pi, 18)]
    _add_swept_tube(m, arc_q, [(0.006, 0.014)] * len(arc_q), mat_slot=0, n_seg=10)
    # Inner Sun-and-Giant ring brace & plumb-bob
    _add_swept_tube(m, [(0.0, -0.02, -0.085), (0.0, -0.135, 0.035)], [(0.005, 0.008)] * 2, mat_slot=0, n_seg=8)
    _add_lathe_y(m, [(-0.225, 0.002), (-0.205, 0.014), (-0.192, 0.004)], n_seg=14, mat_slot=0, offset=(0.010, 0.0, -0.075))
    props.append(_export_prop_glb(
        "tal_university_armillary_quadrant",
        m,
        [MAT_GILT_BRONZE, MAT_STEEL_DAMASCUS],
        {
            "label": "University of Talia Damascene-Niello & Brass Sighting Quadrant",
            "hand": "R", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "izani", "culture_label": "Talia", "subset": "Talia Observatory & Scholarship",
        },
    ))

    # 60. tal_niello_customs_steelyard (`upright: [0,1,0]`)
    m = gnat.NativePropMesh()
    # Suspension handle at palm (0,0,0) descending to niello-steel graduated balance beam (-Z..+Z) & brass poise weight
    _add_lathe_y(m, [(-0.065, 0.014), (0.045, 0.015), (0.060, 0.020)], n_seg=16, mat_slot=2)
    m.add_box((0.0, -0.072, 0.095), (0.007, 0.011, 0.245), mat_slot=0)  # Graduated steelyard beam (-0.15..+0.34 Z)
    # Sliding spherical gilt-bronze poise weight on long arm + cargo hook on short arm
    _add_lathe_y(m, [(-0.175, 0.004), (-0.155, 0.032), (-0.125, 0.032), (-0.105, 0.008), (-0.072, 0.010)], n_seg=18, mat_slot=1, offset=(0.0, 0.0, 0.22))
    _add_swept_tube(m, [(0.0, -0.075, -0.12), (0.0, -0.145, -0.12), (0.0, -0.175, -0.095), (0.0, -0.155, -0.075)], [(0.006, 0.006)] * 4, mat_slot=0, n_seg=10)
    props.append(_export_prop_glb(
        "tal_niello_customs_steelyard",
        m,
        [MAT_STEEL_DAMASCUS, MAT_GILT_BRONZE, MAT_WALNUT_DARK],
        {
            "label": "Talia East-Gate Damascene-Niello Customs Steelyard Balance",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "izani", "culture_label": "Talia", "subset": "Talia Caravan & Customs Trade",
        },
    ))

    # 61. dil_salpan_potash_assay_scoop
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.021), (-0.11, 0.016), (0.09, 0.017), (0.12, 0.023)], n_seg=18, mat_slot=1)
    # Deep non-sparking hammered copper half-cylindrical potash scoop (+0.12..+0.34 Y) heaped with white potash crystals
    _add_lathe_y(m, [(0.115, 0.020), (0.15, 0.044), (0.31, 0.042), (0.345, 0.014)], n_seg=20, mat_slot=0, scale_xz=(0.86, 1.0))
    m.add_box((0.0, 0.225, 0.018), (0.028, 0.075, 0.016), mat_slot=2)
    props.append(_export_prop_glb(
        "dil_salpan_potash_assay_scoop",
        m,
        [
            MAT_COPPER_BURNISHED,
            MAT_OXBLOOD_BRICK,
            {"color": "#eae6dc", "metallic": 0.00, "roughness": 0.72, "library": "rock.halite.cut", "relief": "salamander_scute"},
        ],
        {
            "label": "Dilihan Salpan Dellu Non-Sparking Copper Potash Assay Scoop",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Dilihan Province", "subset": "Dilihan Potash & Salpan Works",
        },
    ))

    # 62. shl_debt_peon_indenture_board (`grip: "flat"`, `upright: [1,0,0]`)
    m = gnat.NativePropMesh()
    # Held flat in left hand (`+X` face normal): sulfur-stained slate board w/ brass Ruling #78 clip & Izani numeral columns
    m.add_box((0.008, 0.0, 0.095), (0.008, 0.115, 0.155), mat_slot=0)
    m.add_box((0.018, 0.0, -0.042), (0.006, 0.068, 0.020), mat_slot=1)  # Brass clip header
    m.add_box((0.016, 0.0, 0.105), (0.003, 0.096, 0.122), mat_slot=2)  # Bilingual/Izani incised tally tablet face
    props.append(_export_prop_glb(
        "shl_debt_peon_indenture_board",
        m,
        [
            {"color": "#383a34", "metallic": 0.00, "roughness": 0.68, "library": "wall.slate.coursed", "relief": "salamander_scute"},
            MAT_GILT_BRONZE,
            {"custom_band_fn": _band_dilihan_bilingual_plaque("#2d302c")},
        ],
        {
            "label": "Shell Ruling #78 Sulfur-Slate Debt-Peonage Indenture Tally Board",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "izani", "culture_label": "Shell & Port Goto", "subset": "Shell Hydrothermal & Convoy Administration",
        },
    ))

    # 63. shl_landcrab_carapace_horn
    m = gnat.NativePropMesh()
    # Curved segmented vermilion-brown Land-Crab chela/carapace war-horn w/ bronze mouthpiece & bell ferrule
    horn_pts = []
    horn_r = []
    for k in range(18):
        u = k / 17.0
        ang = -0.25 * math.pi + u * 0.92 * math.pi
        hy = -0.12 + 0.44 * u
        hz = 0.06 * math.sin(u * math.pi) + 0.12 * (u ** 1.8)
        rr = 0.013 + 0.046 * (u ** 1.7)
        horn_pts.append((0.0, hy, hz))
        horn_r.append((rr * 0.88, rr))
    _add_swept_tube(m, horn_pts, horn_r, mat_slot=0, n_seg=16, flute_amp=0.07, flute_freq=6)
    _add_lathe_y(m, [(-0.14, 0.010), (-0.11, 0.017)], n_seg=16, mat_slot=1, offset=(0.0, 0.0, horn_pts[0][2]))
    bx, by, bz = horn_pts[-1]
    _add_swept_tube(m, [horn_pts[-2], (bx, by + 0.018, bz + 0.018)], [(0.056, 0.062), (0.064, 0.070)], mat_slot=1, n_seg=18)
    props.append(_export_prop_glb(
        "shl_landcrab_carapace_horn",
        m,
        [MAT_CRAB_CARAPACE, MAT_GILT_BRONZE],
        {
            "label": "13th Beast Rider Loyalist Bronze-Mounted Land-Crab Carapace Horn",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "izani", "culture_label": "Shell & 13th Beast Riders", "subset": "Shell & Loyalist Auxiliary Gear",
        },
    ))

    # 64. eid_sky_poppy_infirmary_ampoule (`upright: [0,1,0]`)
    m = gnat.NativePropMesh()
    # Brass protective rib-cage vial holder around leaded-moonglass ampoule glowing faint sky-poppy violet-azure
    _add_lathe_y(m, [(-0.085, 0.005), (-0.080, 0.026), (0.070, 0.026), (0.098, 0.012), (0.118, 0.015)], n_seg=20, mat_slot=1)
    _add_lathe_y(m, [(-0.088, 0.028), (-0.068, 0.028)], n_seg=20, mat_slot=0)
    _add_lathe_y(m, [(0.065, 0.028), (0.082, 0.022), (0.125, 0.016), (0.142, 0.005)], n_seg=20, mat_slot=0)
    for k in range(4):
        a = k * TAU / 4.0
        _add_swept_tube(m, [(math.cos(a) * 0.028, -0.070, math.sin(a) * 0.028), (math.cos(a) * 0.028, 0.068, math.sin(a) * 0.028)], [(0.0035, 0.0035)] * 2, mat_slot=0, n_seg=8)
    _add_lathe_y(m, [(-0.065, 0.021), (0.045, 0.021)], n_seg=18, mat_slot=2)
    props.append(_export_prop_glb(
        "eid_sky_poppy_infirmary_ampoule",
        m,
        [
            MAT_GILT_BRONZE,
            {"color": "#c6e4ee", "metallic": 0.06, "roughness": 0.08, "library": "glass.moonglass", "relief": "watered_fluted"},
            {"color": "#7c62d8", "metallic": 0.02, "roughness": 0.12, "emissive": "#6248c8", "emissive_energy": 1.2},
        ],
        {
            "label": "Eidolon Brass-Caged Moonglass Sky-Poppy Analgesic Ampoule",
            "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0],
            "people": "izani", "culture_label": "Eidolon & Iziz Marches", "subset": "Eidolon Apothecary & Infirmary",
        },
    ))

    # 65. Bite_IzizGarumOliveFocaccia (`Vessel` + `Bite_0..2`)
    v_foc = gnat.NativePropMesh()
    v_foc.add_box((0.0, -0.010, 0.0), (0.052, 0.005, 0.058), mat_slot=0)  # Folded orange-bordered linen wrap
    foc_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_foc, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.034), ("Bite_1", 0.002), ("Bite_2", -0.030)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.010, zc), (0.042, 0.013, 0.0145), mat_slot=1)
        for ox in (-0.018, 0.016):
            _add_lathe_y(bm, [(0.021, 0.006), (0.026, 0.005)], n_seg=10, mat_slot=2, offset=(ox, 0.0, zc))  # Embedded black olives
        foc_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_IzizGarumOliveFocaccia",
        gnat.NativePropMesh(),
        [
            {"color": "#e8dfd0", "metallic": 0.00, "roughness": 0.68, "pattern": "iziz/clavus-sun-orb", "pat_mix": 0.30, "relief": "pleated_hakama"},
            {"color": "#c98b3c", "metallic": 0.00, "roughness": 0.56, "relief": "salamander_scute"},
            {"color": "#262024", "metallic": 0.00, "roughness": 0.30, "relief": "salamander_scute"},
        ],
        {
            "label": "Garum-Glazed Rosemary & Black-Olive Izani Focaccia",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.036, 0.012, 0.040],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "izani", "culture_label": "Izani (Iziz)", "subset": "Iziz & Vassal Cuisine",
        },
        stage_nodes=foc_stages,
        marker_nodes=[("Bite_Pos", (0.036, 0.012, 0.040), {"socket": "Bite_Pos"})],
    ))

    # 66. Bite_MarrPlantainCrabEmpanada (`Vessel` + `Bite_0..2`)
    v_emp = gnat.NativePropMesh()
    v_emp.add_box((0.0, -0.010, 0.0), (0.050, 0.005, 0.056), mat_slot=0)  # Blue-and-white Marr cloth napkin
    emp_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_emp, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.034), ("Bite_1", 0.002), ("Bite_2", -0.030)]):
        bm = gnat.NativePropMesh()
        _add_swept_tube(
            bm,
            [(-0.038, 0.008, zc - 0.006), (0.0, 0.016, zc + 0.010), (0.038, 0.008, zc - 0.006)],
            [(0.008, 0.012), (0.014, 0.017), (0.008, 0.012)],
            mat_slot=1,
            n_seg=12,
            flute_amp=0.08,
            flute_freq=8,
        )
        emp_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_MarrPlantainCrabEmpanada",
        gnat.NativePropMesh(),
        [
            MAT_MARR_AZULEJO,
            {"color": "#d69436", "metallic": 0.00, "roughness": 0.48, "relief": "salamander_scute"},
        ],
        {
            "label": "Porta Marr Fried Plantain & Spiced Estuary-Crab Empanada",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.035, 0.014, 0.027],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "izani", "culture_label": "Porta Marr", "subset": "Iziz & Vassal Cuisine",
        },
        stage_nodes=emp_stages,
        marker_nodes=[("Bite_Pos", (0.035, 0.014, 0.027), {"socket": "Bite_Pos"})],
    ))

    # 67. Bite_TaliaHoneyPistachioBaklava (`Vessel` + `Bite_0..2`)
    v_bak = gnat.NativePropMesh()
    _add_lathe_y(v_bak, [(-0.014, 0.004), (-0.012, 0.056), (-0.003, 0.064), (-0.003, 0.058), (-0.009, 0.048)], n_seg=22, mat_slot=0)
    bak_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_bak, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.030), ("Bite_1", 0.000), ("Bite_2", -0.030)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.008, zc), (0.030, 0.013, 0.0125), mat_slot=1)
        bm.add_box((0.0, 0.022, zc), (0.016, 0.003, 0.008), mat_slot=2)  # Crushed green pistachio topping
        bak_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_TaliaHoneyPistachioBaklava",
        gnat.NativePropMesh(),
        [
            MAT_STEEL_DAMASCUS,
            {"color": "#d49234", "metallic": 0.02, "roughness": 0.30, "relief": "pleated_hakama"},
            {"color": "#6b9c3a", "metallic": 0.00, "roughness": 0.56, "relief": "salamander_scute"},
        ],
        {
            "label": "Talia Silver-Niello Saucer of Honey & Crushed-Pistachio Baklava",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.024, 0.010, 0.034],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "izani", "culture_label": "Talia", "subset": "Iziz & Vassal Cuisine",
        },
        stage_nodes=bak_stages,
        marker_nodes=[("Bite_Pos", (0.024, 0.010, 0.034), {"socket": "Bite_Pos"})],
    ))

    # 68. Sip_MarrSpicedCacaoRromCup (`Vessel` + `Sip_0..2`)
    v_cac = gnat.NativePropMesh()
    cx_m = 0.028
    _add_lathe_y(
        v_cac,
        [
            (-0.056, 0.004), (-0.052, 0.030), (-0.012, 0.044), (0.045, 0.046),
            (0.086, 0.044), (0.088, 0.039), (0.020, 0.038), (-0.042, 0.004),
        ],
        n_seg=24,
        mat_slot=0,
        offset=(cx_m, 0.0, 0.0),
    )
    _add_lathe_y(v_cac, [(0.080, 0.046), (0.088, 0.045)], n_seg=24, mat_slot=1, offset=(cx_m, 0.0, 0.0))
    _add_swept_tube(v_cac, [(cx_m, 0.068, -0.042), (cx_m, 0.055, -0.068), (cx_m, 0.005, -0.066), (cx_m, -0.020, -0.040)], [(0.006, 0.008)] * 4, mat_slot=1, n_seg=10)
    cac_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_cac, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.078, 0.038), ("Sip_1", 0.052, 0.037), ("Sip_2", 0.026, 0.036)]):
        sm_c = gnat.NativePropMesh()
        _add_lathe_y(sm_c, [(-0.002, 0.002), (0.0, sr_l), (0.003, 0.012)], n_seg=20, mat_slot=2)
        cac_stages.append((snm, sm_c, (cx_m, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_MarrSpicedCacaoRromCup",
        gnat.NativePropMesh(),
        [
            MAT_MARR_AZULEJO,
            MAT_COPPER_BURNISHED,
            {"color": "#4c2616", "metallic": 0.02, "roughness": 0.16, "relief": "salamander_scute"},
        ],
        {
            "label": "Porta Marr Azulejo Cup of Frothy Spiced Cacao & Dark Rrom",
            "hand": "R", "kind": "tool", "grip": "wide", "upright": [0, 1, 0],
            "point": [0.063, 0.088, -0.028],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "izani", "culture_label": "Porta Marr", "subset": "Iziz & Vassal Cuisine",
        },
        stage_nodes=cac_stages,
        marker_nodes=[("Sip_Pos", (0.063, 0.088, -0.028), {"socket": "Sip_Pos"})],
    ))

    # 69. Sip_DilihanCitronZeerCooler (`Vessel` + `Sip_0..2`)
    v_dil = gnat.NativePropMesh()
    cx_d = 0.028
    _add_lathe_y(
        v_dil,
        [
            (-0.064, 0.004), (-0.060, 0.032), (0.010, 0.038), (0.094, 0.042),
            (0.096, 0.037), (0.015, 0.033), (-0.052, 0.004),
        ],
        n_seg=24,
        mat_slot=0,
        offset=(cx_d, 0.0, 0.0),
        flute_amp=0.03,
        flute_freq=10,
    )
    _add_lathe_y(v_dil, [(0.088, 0.043), (0.096, 0.042)], n_seg=24, mat_slot=1, offset=(cx_d, 0.0, 0.0))
    dil_stages: List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]] = [
        ("Vessel", v_dil, (0.0, 0.0, 0.0), {"role": "vessel"}),
    ]
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.086, 0.036), ("Sip_1", 0.056, 0.034), ("Sip_2", 0.028, 0.032)]):
        sm_d = gnat.NativePropMesh()
        _add_lathe_y(sm_d, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=20, mat_slot=2)
        dil_stages.append((snm, sm_d, (cx_d, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_DilihanCitronZeerCooler",
        gnat.NativePropMesh(),
        [
            MAT_TERRACOTTA_ZEER,
            MAT_GILT_BRONZE,
            {"color": "#b4d97c", "metallic": 0.03, "roughness": 0.09, "relief": "watered_fluted"},
        ],
        {
            "label": "Dilihan Brass-Rimmed Evaporative Red-Clay Tumbler of Citron Zeer Water",
            "hand": "R", "kind": "tool", "grip": "wide", "upright": [0, 1, 0],
            "point": [0.061, 0.096, -0.026],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "izani", "culture_label": "Dilihan Province", "subset": "Iziz & Vassal Cuisine",
        },
        stage_nodes=dil_stages,
        marker_nodes=[("Sip_Pos", (0.061, 0.096, -0.026), {"socket": "Sip_Pos"})],
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building 69 Wave #3 (Empire of Iziz & Vassals) 1K PBR Props & Edibles ===")
    props = build_all_69_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_69_PROPS, f"Mismatch: {built_ids} != {EXPECTED_69_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx:2d}/69] {rec['id'] + '.glb':<44} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "iziz",
        "module": "iziz_vassals_props",
        "compile_seconds": round(elapsed, 2),
        "male_count": 0,
        "female_count": 0,
        "prop_count": len(props),
        "avg_garment_kb": 0.0,
        "total_glb_mb": round(total_bytes / (1024.0 * 1024.0), 2),
        "people": None,
        "male_items": [],
        "female_items": [],
        "props": props,
    }
    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps(manifest, indent=1) + "\n")
    print(f"[OK] Built 69/69 Wave #3 props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
