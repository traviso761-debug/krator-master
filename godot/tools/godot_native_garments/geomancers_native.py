#!/usr/bin/env python3
"""Godot-Native 1K PBR Geomancers Full Wardrobe, 8 Hand Props & 3 Named Heroes (`geomancers_native.py`).

Cluster 1D (Part 2) — Geomancers (`Locus`, `Shell`, `Compass Hills`):
  1. 8 Godot-Native 1K PBR Hand Props (`godot/data/characters/pieces/props/geo_*.glb`):
       - `geo_lodestone_luopan`        (`L`, `tool`, `grip: "flat"`, 0.26 m — 100% zero-iron nephrite & tin-bronze dip-compass)
       - `geo_starfish_pipe_wrench`    (`R`, `mace`, 0.74 m — heavy brass & Starfish tungsten-carbide rotary drill-pipe tongs)
       - `geo_drill_core_tube`         (`L`, `tool`, 0.48 m — slotted brass core-barrel showing oil-sand & halite core strata)
       - `geo_damped_safety_lamp`      (`L`, `tool`, `hang: [0,0,1]`, 0.30 m — double-gauze brass Davy 2.1 atm safety lantern)
       - `geo_compass_bronze_pick`     (`R`, `axe`, 0.68 m — 100% zero-iron tin-bronze & ironpistache magnet-delver pick-hammer)
       - `geo_compass_nephrite_buckler`(`L`, `shield`, `low_turn: 90`, 0.52 m — 100% zero-iron spinach-nephrite & tin-bronze buckler)
       - `geo_piezo_arc_lance`         (`R`, `spear`, 1.85 m — insulated ceramic-and-brass capacitor lance w/ piezo-quartz prongs)
       - `geo_naphtha_siphon_projector`(`R`, `rifle`, `grip: "trigger"`, +Z barrel, 0.96 m — copper-and-brass naphtha carbine)

  2. All 18 Legacy `geo_01_sultan_strider` .. `geo_25_sphere_atlas` Tiers Upgraded to Rich 1K PBR (`gmn_m_*` / `gmn_f_*`):
       - Oiled earth-brown canvas (`rough=0.78`), burnished brass flame-disc/astrolabe fittings (`metal=0.92, rough=0.26`),
         contour-carved basalt laminar plates, emissive piezo-quartz/opal inlays, and 27-letter Yuni Gate Capitals `GEOMECH.`.
       - Replaces all borrowed foreign props with authentic Geomancer props while preserving `iziz_chapter_geomancer` (`gmi_*`).

  3. 6 New Occupational & Doctrinal `geomancers` Tiers (`gmn_m_*` / `gmn_f_*`, 100% M/F Parity):
       - `geo_initiate_core_clerk`
       - `geo_locus_derrick_roughneck`
       - `geo_rare_earth_chemist`
       - `geo_abyss_lizard_outrider`
       - `geo_compass_bronze_delver` (STRICTLY 0.00 FERROUS IRON/STEEL!)
       - `geo_armored_battle_warden`

  4. 3 Named Geomancer Heroes & Recruitable PC (`ghr_m_*` / `ghr_f_*`, `share: 0.0` strictly last):
       - `hero_locus_arch_rector`    (Arch-Rector of the Starfish Dome, GH-01 Locus)
       - `hero_shell_northern_syndic`(Master of the Northern Seat, GH-10 Shell)
       - `pc_compass_lithomancer`    (Recruitable Zero-Iron Battle-Geomancer PC, STRICTLY 0.00 FERROUS IRON/STEEL!)

Writes isolated `godot/tools/godot_native_garments/out/z_geomancers_full_manifest.json`.
Zero files written or touched inside `core/charactermodels/`. Does NOT run `merge_native_overlay.py`.
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
from decimal import Decimal, ROUND_HALF_UP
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
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageFilter
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as gpaint  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame, chest_front  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band  # noqa: E402
from garments.types.limbs import limb_tube, trousers  # noqa: E402
from garments.types.footwear import boots, boot, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, head_rings, brim, crown_band, conical_hat, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette, tube, tassel  # noqa: E402

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# 1. GEOMANCER PALETTE, ON-DISK PATTERNS & 27-LETTER YUNI GATE CAPITALS (`GEOMECH.`)
# ===========================================================================================================

GEO_HEX: Dict[str, str] = {
    # Oiled Earth-Brown Canvas, Linen, Crude-Oil Duck & Surveyor Textiles
    "geo_earth_canvas":     "#5c432d",
    "geo_earth_deep":       "#3b2a1c",
    "geo_linen_brown":      "#75573c",
    "geo_crude_duck":       "#28221c",
    "geo_blowout_leather":  "#4a2d1b",
    "geo_sandstone":        "#baa07a",
    "geo_cream_linen":      "#e3dac6",
    "geo_tropical_linen":   "#d8ceb6",
    "geo_ochre_strata":     "#c27d29",
    "geo_terracotta":       "#9e462b",
    "geo_rust_clay":        "#873620",
    "geo_sage_survey":      "#5a6e52",
    "geo_moss_cloth":       "#3d4d36",
    "geo_indigo_survey":    "#1d2b46",
    "geo_indigo_deep":      "#121b2e",
    "geo_oil_silk_blk":     "#14161c",
    # Burnished Brass, Non-Ferrous Tin-Bronze, Copper & Starfish Tungsten-Carbide
    "geo_brass_flame":      "#d1a23d",
    "geo_brass_bright":     "#e6be5a",
    "geo_brass_aged":       "#9c752b",
    "geo_tin_bronze":       "#b87d42",
    "geo_bronze_dark":      "#784e26",
    "geo_copper_siphon":    "#ba5e38",
    "geo_starfish_carbide": "#4c545f",
    "geo_carbide_dark":     "#30363e",
    # Basalt, Spinach-Nephrite, Cork-Oak, Fluxgrass, Ironpistache, Rubber & Emissive Crystals
    "geo_basalt_dark":      "#25272c",
    "geo_basalt_slate":     "#383c45",
    "geo_spinach_nephrite": "#215936",
    "geo_jade_bright":      "#348f59",
    "geo_cork_oak":         "#8f6a44",
    "geo_fluxgrass":        "#6b7245",
    "geo_ironpistache":     "#4d2b20",
    "geo_abyss_rubber":     "#1d211f",
    "geo_rubber_olive":     "#2b332d",
    "geo_stoneware":        "#7e6c59",
    "geo_pith_tan":         "#ccb78c",
    "geo_lizard_scute":     "#475938",
    "geo_elytra_emerald":   "#19594b",
    "geo_lodestone_blk":    "#1c1d24",
    "geo_piezo_cyan":       "#38ecff",
    "geo_opal_glow":        "#b8f5ee",
    "geo_amber_flame":      "#ffa826",
    "geo_lead_glass":       "#7ab882",
}

GEO_PATTERNS: Dict[str, str] = {
    "geo_circuit":  "geomancers/circuit-strata-trim",
    "yuni_relief":  "yuni/relief",
    "yuni_bazin":   "yuni/eucalyptus-opal-bazin",
    "yuni_mosaic":  "yuni/trencadis-academic-mosaic",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# Crisp 5x7 Campus Stencil Bitmap Font for the 27-Letter Yuni Gate Capitals (`UNIV. · AGRIC. & MECH. -> GEOMECH.`)
# Includes genuine stencil-cut bridges on closed counters (`G`, `O`, `B`, `R`, `A`, `0`) — ZERO lowercase!
_GATE_CAPITAL_GLYPHS: Dict[str, Tuple[int, ...]] = {
    "G": (0b01110, 0b10001, 0b10000, 0b10011, 0b10001, 0b10001, 0b01110),
    "E": (0b11111, 0b10000, 0b10000, 0b11110, 0b10000, 0b10000, 0b11111),
    "O": (0b01010, 0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b01010),
    "M": (0b10001, 0b11011, 0b10101, 0b10101, 0b10001, 0b10001, 0b10001),
    "C": (0b01110, 0b10001, 0b10000, 0b10000, 0b10000, 0b10001, 0b01110),
    "H": (0b10001, 0b10001, 0b10001, 0b11011, 0b10001, 0b10001, 0b10001),
    "L": (0b10000, 0b10000, 0b10000, 0b10000, 0b10000, 0b10000, 0b11111),
    "U": (0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b01010),
    "S": (0b01110, 0b10001, 0b10000, 0b01110, 0b00001, 0b10001, 0b01110),
    "A": (0b00100, 0b01010, 0b10001, 0b10001, 0b11011, 0b10001, 0b10001),
    "R": (0b11010, 0b10001, 0b10001, 0b11010, 0b10100, 0b10010, 0b10001),
    "F": (0b11111, 0b10000, 0b10000, 0b11100, 0b10000, 0b10000, 0b10000),
    "I": (0b01110, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100, 0b01110),
    "N": (0b10001, 0b11001, 0b10101, 0b10011, 0b10001, 0b10001, 0b10001),
    "T": (0b11011, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100),
    "&": (0b01100, 0b10010, 0b01100, 0b01010, 0b10011, 0b10010, 0b01101),
    "0": (0b01010, 0b10001, 0b10011, 0b10101, 0b11001, 0b10001, 0b01010),
    "1": (0b00100, 0b01100, 0b00100, 0b00100, 0b00100, 0b00100, 0b01110),
    "-": (0b00000, 0b00000, 0b00000, 0b01110, 0b00000, 0b00000, 0b00000),
    ".": (0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b01100, 0b01100),
    " ": (0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b00000),
}


def gate_capitals_band_mask(u: np.ndarray, v: np.ndarray, text: str = "GEOMECH.", tiles_u: float = 3.0) -> np.ndarray:
    """Render crisp Yuni 27-letter Gate Capitals (`GEOMECH.`) across a normalized `(u, v)` band in `[0, 1]`."""
    msg = text.upper() + "  "
    n_ch = len(msg)
    total_cols = n_ch * 6
    uu = (((1.0 - u) * tiles_u) % 1.0) * total_cols
    char_idx = np.clip(np.floor(uu / 6.0).astype(np.int32), 0, n_ch - 1)
    col_in = np.floor(uu % 6.0).astype(np.int32)
    vv = (v - 0.14) / 0.72
    row_in = np.floor(vv * 7.0).astype(np.int32)
    valid = (vv >= 0.0) & (vv < 1.0) & (col_in < 5) & (row_in >= 0) & (row_in < 7)

    # Prebuild `(n_ch, 7, 5)` lookup array for vectorized sampling
    lut = np.zeros((n_ch, 7, 5), dtype=np.float32)
    for ci, ch in enumerate(msg):
        rows_b = _GATE_CAPITAL_GLYPHS.get(ch, _GATE_CAPITAL_GLYPHS[" "])
        for ri in range(7):
            bits = rows_b[ri]
            for xi in range(5):
                if (bits >> (4 - xi)) & 1:
                    lut[ci, ri, xi] = 1.0

    r_cl = np.clip(row_in, 0, 6)
    c_cl = np.clip(col_in, 0, 4)
    hit = lut[char_idx, r_cl, c_cl] * valid.astype(np.float32)
    return hit


def flame_astrolabe_medallion_mask(u: np.ndarray, v: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
    """Concentric Geomancer astrolabe / isogauss rings + central Starfish flame-disc emblem (`(ring_mask, core_mask)`)."""
    dx = (u - 0.5) * 2.0
    dy = (v - 0.5) * 2.0
    r = np.hypot(dx, dy)
    ang = np.arctan2(dy, dx)
    outer_ring = (r >= 0.76) & (r <= 0.90)
    mid_ring = (r >= 0.48) & (r <= 0.56)
    ticks = (r >= 0.62) & (r <= 0.76) & (np.abs(np.sin(ang * 12.0)) < 0.18)
    star_rays = (r >= 0.16) & (r <= 0.76) & (np.abs(np.sin(ang * 2.5 + 0.12 * np.sin(r * 6.0))) < 0.13)
    flame_core = r < 0.20
    return (outer_ring | mid_ring | ticks | star_rays).astype(np.float32), flame_core.astype(np.float32)


# ===========================================================================================================
# 2. BESPOKE 1K PBR MATERIAL GENERATORS & COMPILER HOOK (WITH ZERO-IRON AUDIT & LEAN <350 KB SLIMMING)
# ===========================================================================================================

def pbr_oiled_earth_canvas(
    base_hex: str = "#5c432d",
    trim_hex: str = "#d1a23d",
    stencil_text: str = "GEOMECH.",
    rough_base: float = 0.78,
    zero_iron: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """Oiled earth-brown canvas (`rough=0.78, metal=0.0`) with burnished brass/bronze `GEOMECH.` Gate Capital border."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        warp = np.sin(u * 150.0 * 2.0 * math.pi)
        weft = np.cos(v * 110.0 * 2.0 * math.pi)
        slub = 0.5 + 0.5 * np.sin((u * 17.0 + v * 9.0) * 2.0 * math.pi)
        oil_drift = 0.92 + 0.14 * np.cos((u * 3.0 - v * 2.2) * 2.0 * math.pi)
        weave_h = 0.46 + 0.12 * warp * weft + 0.10 * (slub - 0.5)

        # Bottom hem band (`v in 0.84..0.96`): 27-letter Yuni Gate Capitals `GEOMECH.` + brass piping!
        in_band = (v >= 0.83) & (v <= 0.965)
        piping = (np.abs(v - 0.83) < 0.010) | (np.abs(v - 0.965) < 0.010)
        v_sub = np.clip((v - 0.84) / 0.115, 0.0, 1.0)
        glyph = gate_capitals_band_mask(u, v_sub, text=stencil_text, tiles_u=3.0) * in_band.astype(np.float32)

        # Subtle topographic contour stitch lines in mid-body (`v in 0.22..0.78`)
        elev = np.sin(u * 4.0 * math.pi + 0.7 * np.sin(v * 3.0 * math.pi)) + 0.55 * np.cos(v * 5.0 * math.pi)
        contour = (np.abs(((elev * 2.5) % 1.0) - 0.5) < 0.045) & (v > 0.20) & (v < 0.78)

        c_base = lin_c(base_hex)
        c_dark = c_base * 0.68
        c_trim = lin_c(trim_hex)
        alb = c_base[None, None, :] * (oil_drift * (0.90 + 0.18 * weave_h))[..., None]
        alb = np.where(in_band[..., None], c_dark[None, None, :], alb)
        alb = np.where(contour[..., None], (0.55 * c_base + 0.45 * c_trim)[None, None, :], alb)
        is_metal_mark = (glyph > 0.5) | piping
        alb = np.where(is_metal_mark[..., None], c_trim[None, None, :], alb)

        rgh = np.clip(rough_base - 0.08 * (oil_drift - 0.92) + 0.05 * (0.5 - weave_h), 0.58, 0.88)
        rgh = np.where(is_metal_mark, 0.26, np.where(contour, 0.42, rgh)).astype(np.float32)
        met = np.where(is_metal_mark, 0.92, np.where(contour, 0.35, 0.0)).astype(np.float32)
        hgt = np.where(is_metal_mark, 0.84, np.where(contour, 0.64, weave_h)).astype(np.float32)
        ao = np.where(in_band & (~is_metal_mark), 0.80, 0.94 + 0.06 * weave_h).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


def pbr_contour_basalt_laminar(
    basalt_hex: str = "#26282e",
    metal_hex: str = "#d1a23d",
    inlay_hex: Optional[str] = "#38ecff",
    lames: int = 7,
) -> Callable[[int, int], Dict[str, Any]]:
    """Contour-carved dark basalt laminar plates (`metal=0.0, rough=0.54`) with burnished brass rims (`metal=0.92, rough=0.26`) & piezo inlay."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        lv = (v * float(lames)) % 1.0
        cu = (u * 12.0) % 1.0
        lame_edge = (lv < 0.11) | (lv > 0.90)
        rivet = np.hypot((cu - 0.5) / 0.13, (lv - 0.24) / 0.16) < 1.0
        elev = np.sin(u * 6.0 * math.pi + 0.8 * np.cos(v * 4.0 * math.pi)) + 0.5 * np.sin(v * 8.0 * math.pi)
        carve_groove = np.abs(((elev * 3.0) % 1.0) - 0.5) < 0.065
        inlay_line = (np.abs(v - 0.50) < 0.024) & (np.abs(((u * 8.0) % 1.0) - 0.5) < 0.34) if inlay_hex else np.zeros_like(lame_edge)

        c_bas = lin_c(basalt_hex)
        c_met = lin_c(metal_hex)
        grain = 0.92 + 0.12 * np.sin(u * 95.0) * np.cos(v * 85.0)
        alb = c_bas[None, None, :] * grain[..., None]
        alb = np.where(carve_groove[..., None], (c_bas * 0.62)[None, None, :], alb)
        alb = np.where((lame_edge | rivet)[..., None], c_met[None, None, :], alb)
        em_arr = None
        if inlay_hex:
            c_in = lin_c(inlay_hex)
            alb = np.where(inlay_line[..., None], c_in[None, None, :], alb)
            em_arr = np.where(inlay_line[..., None], (c_in * 2.2)[None, None, :], 0.0).astype(np.float32)

        rgh = np.where(lame_edge | rivet, 0.26, np.where(inlay_line, 0.16, np.where(carve_groove, 0.68, 0.54))).astype(np.float32)
        met = np.where(lame_edge | rivet, 0.92, 0.0).astype(np.float32)
        hgt = np.where(rivet, 0.92, np.where(lame_edge, 0.78, np.where(carve_groove, 0.20, 0.48 + 0.16 * lv))).astype(np.float32)
        ao = np.where(carve_groove, 0.66, np.where(lv < 0.06, 0.58, 0.94)).astype(np.float32)
        res: Dict[str, Any] = {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}
        if em_arr is not None:
            res["emissive_lin"] = em_arr
        return res
    return _fn


def pbr_spinach_nephrite_bronze(
    nephrite_hex: str = "#215936",
    bronze_hex: str = "#b87d42",
    lames: int = 6,
) -> Callable[[int, int], Dict[str, Any]]:
    """STRICT ZERO-IRON spinach-nephrite jade (`metal=0.0, rough=0.18`) & work-hardened tin-bronze (`metal=0.92, rough=0.28`) laminar PBR."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        lv = (v * float(lames)) % 1.0
        cu = (u * 10.0) % 1.0
        brz_frame = (lv < 0.14) | (cu < 0.09) | (cu > 0.91)
        rivet = np.hypot((cu - 0.5) / 0.13, (lv - 0.26) / 0.16) < 1.0
        vein = 0.5 + 0.5 * np.sin(u * 14.0 + 1.8 * np.sin(v * 9.0) + 0.9 * np.cos((u - v) * 19.0))

        c_jd_dark = lin_c(nephrite_hex)
        c_jd_lite = lin_c("#38965c")
        c_brz = lin_c(bronze_hex)
        jade_col = c_jd_dark[None, None, :] * (1.0 - 0.42 * vein[..., None]) + c_jd_lite[None, None, :] * (0.42 * vein[..., None])
        alb = np.where((brz_frame | rivet)[..., None], c_brz[None, None, :], jade_col)
        rgh = np.where(brz_frame | rivet, 0.28, 0.17 + 0.05 * (1.0 - vein)).astype(np.float32)
        met = np.where(brz_frame | rivet, 0.92, 0.0).astype(np.float32)
        hgt = np.where(rivet, 0.92, np.where(brz_frame, 0.74, 0.52 + 0.12 * vein)).astype(np.float32)
        ao = np.where(lv < 0.05, 0.60, 0.95).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}
    return _fn


def pbr_ironclad_beetle_elytra(bronze_hex: str = "#b87d42") -> Callable[[int, int], Dict[str, Any]]:
    """STRICT ZERO-IRON specular iridescent `ironcladbeetle` biological magnetite-elytra inlay pauldron (`metal=0.0, rough=0.14`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        ribs = 0.5 + 0.5 * np.cos(u * 22.0 * 2.0 * math.pi)
        pits = np.hypot(((u * 22.0) % 1.0 - 0.5), ((v * 18.0) % 1.0 - 0.5)) < 0.18
        rim = (v < 0.09) | (v > 0.91) | (u < 0.05) | (u > 0.95)
        irid = 0.5 + 0.5 * np.sin(u * 9.0 + v * 6.0 + 1.5 * ribs)

        c_em = lin_c("#125e4c")
        c_vi = lin_c("#3b235c")
        c_gd = lin_c("#3a6e32")
        c_brz = lin_c(bronze_hex)
        shell = c_em[None, None, :] * (1.0 - irid[..., None]) + c_vi[None, None, :] * (0.65 * irid[..., None]) + c_gd[None, None, :] * (0.35 * ribs[..., None])
        alb = np.where(rim[..., None], c_brz[None, None, :], shell)
        rgh = np.where(rim, 0.28, np.where(pits, 0.34, 0.14)).astype(np.float32)
        met = np.where(rim, 0.92, 0.0).astype(np.float32)  # 0.00 ferrous iron; biological chitin carapace + tin-bronze bezel!
        hgt = np.where(rim, 0.84, np.where(pits, 0.24, 0.54 + 0.24 * ribs)).astype(np.float32)
        ao = np.where(pits, 0.68, 0.96).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.5}
    return _fn


def pbr_brass_flame_astrolabe(brass_hex: str = "#d1a23d", bg_hex: str = "#784e26") -> Callable[[int, int], Dict[str, Any]]:
    """Burnished brass flame-disc / astrolabe fitting (`metal=0.92, rough=0.26`) with glowing piezo-opal center."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        rings, core_m = flame_astrolabe_medallion_mask(u, v)
        c_hi = lin_c(brass_hex)
        c_lo = lin_c(bg_hex)
        c_op = lin_c("#5cf2ff")
        alb = np.where(core_m[..., None] > 0.5, c_op[None, None, :], np.where(rings[..., None] > 0.5, c_hi[None, None, :], c_lo[None, None, :]))
        rgh = np.where(core_m > 0.5, 0.14, np.where(rings > 0.5, 0.24, 0.34)).astype(np.float32)
        met = np.where(core_m > 0.5, 0.0, 0.92).astype(np.float32)
        hgt = np.where(core_m > 0.5, 0.90, np.where(rings > 0.5, 0.78, 0.36)).astype(np.float32)
        em = np.where(core_m[..., None] > 0.5, (c_op * 2.0)[None, None, :], 0.0).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32), "emissive_lin": em}
    return _fn


@contextmanager
def geo_pbr_hook():
    """Extend `gnat.synthesize_godot_native_pbr_atlas` & `_auto_solidify_legacy_open_armor` to support
    `Part.custom_pbr_fn` (including per-pixel `emissive_lin`) while preserving lean v2 <350 KB encoding."""
    orig_synth = gnat.synthesize_godot_native_pbr_atlas
    orig_solid = gnat._auto_solidify_legacy_open_armor

    def _wrapped_solid(parts, slot, culture):
        out_p, n_sol = orig_solid(parts, slot, culture)
        for src_p, dst_p in zip(parts, out_p):
            if hasattr(src_p, "custom_pbr_fn") and not hasattr(dst_p, "custom_pbr_fn"):
                dst_p.custom_pbr_fn = getattr(src_p, "custom_pbr_fn")
            if hasattr(src_p, "_zero_iron") and not hasattr(dst_p, "_zero_iron"):
                dst_p._zero_iron = getattr(src_p, "_zero_iron")
        return out_p, n_sol

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        nrm_xyz /= np.maximum(np.linalg.norm(nrm_xyz, axis=-1, keepdims=True), 1e-6)

        em_full = None
        if em_tex01 is not None and em_factor is not None:
            em_full = em_tex01.astype(np.float32) * float(max(em_factor))

        touched = False
        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[[int, int], Dict[str, Any]]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                alb[y0:y0 + sh_h] = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(res["roughness"].astype(np.float32), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * res["ao"].astype(np.float32), 0.25, 1.0)
                c_nrm = gnat._sobel_height_to_normal(res["height"].astype(np.float32), strength=float(res.get("normal_strength", 3.0)))
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.85)))
                if res.get("emissive_lin") is not None:
                    if em_full is None:
                        em_full = np.zeros((H, W, 3), dtype=np.float32)
                    em_full[y0:y0 + sh_h] = np.maximum(em_full[y0:y0 + sh_h], res["emissive_lin"].astype(np.float32))
            y0 = min(H - 1, y0 + sh_h)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = gnat._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi
            if em_full is not None and float(em_full.max()) > 1e-4:
                e_max = float(em_full.max())
                em_tex01 = np.clip(em_full / e_max, 0.0, 1.0)
                em_factor = (round(e_max, 4), round(e_max, 4), round(e_max, 4))

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat._auto_solidify_legacy_open_armor = _wrapped_solid
    gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
    try:
        yield
    finally:
        gnat._auto_solidify_legacy_open_armor = orig_solid
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


def strip_non_head_bone_weights(glb_path: Path, slot: str) -> None:
    """Guarantee non-head slots never carry accidental `Head` bone weights, and slim 1K JPEGs cleanly for <350 KB avg."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False

    if slot != "head" and j.get("skins"):
        skin = j["skins"][0]
        jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
        if "Head" in jnames and "Spine2" in jnames:
            head_idx = jnames.index("Head")
            sp2_idx = jnames.index("Spine2")
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
            has_head = (JJ == head_idx) & (WW_raw > 0)
            if has_head.any():
                changed = True
                is_u8 = (w_acc.get("componentType") == 5121)
                WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
                for r_i in np.nonzero(has_head.any(axis=1))[0]:
                    add_sp2 = 0.0
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) == head_idx and WW[r_i, c_i] > 0.0:
                            add_sp2 += float(WW[r_i, c_i])
                            WW[r_i, c_i] = 0.0
                            JJ[r_i, c_i] = sp2_idx
                    placed = False
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) == sp2_idx:
                            WW[r_i, c_i] += add_sp2
                            placed = True
                            break
                    if not placed:
                        c_min = int(np.argmin(WW[r_i]))
                        JJ[r_i, c_min] = sp2_idx
                        WW[r_i, c_min] += add_sp2
                    s_w = float(WW[r_i].sum())
                    if s_w > 1e-6:
                        WW[r_i] /= s_w
                j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
                w_bv = w_acc["bufferView"]
                blobs[j_bv] = np.ascontiguousarray(JJ).tobytes()
                if is_u8:
                    W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

    # Keep 1024x1024 Albedo/Normal + 512x512 ORM crisp while trimming noisy DCT tail bytes for <350 KB avg
    if len(b) > 210000:
        for im_meta in j.get("images", []):
            if im_meta.get("mimeType") == "image/jpeg":
                ibv = im_meta["bufferView"]
                bv_m = j["bufferViews"][ibv]
                raw = blobs.get(ibv, bytes(b[bv_m.get("byteOffset", 0):bv_m.get("byteOffset", 0) + bv_m["byteLength"]]))
                nm = str(im_meta.get("name", ""))
                if nm.endswith("_orm") and len(raw) > 26000:
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.55))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=76, subsampling=0, optimize=True)
                    if len(buf.getvalue()) < len(raw):
                        blobs[ibv] = buf.getvalue()
                        changed = True
                elif len(raw) > 34000 and not nm.endswith("_orm"):
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.68))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=74 if nm.endswith("_normal") else 76, subsampling=2, optimize=True)
                    if len(buf.getvalue()) < len(raw):
                        blobs[ibv] = buf.getvalue()
                        changed = True

    if changed:
        buf_parts, off = [], 0
        for k_bv, v_bv in enumerate(j["bufferViews"]):
            o = v_bv.get("byteOffset", 0)
            data = blobs.get(k_bv, bytes(b[o:o + v_bv["byteLength"]]))
            pad = (-off) % 4
            buf_parts.append(b"\0" * pad)
            off += pad
            v_bv["byteOffset"], v_bv["byteLength"] = off, len(data)
            buf_parts.append(data)
            off += len(data)
        binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
        j["buffers"] = [{"byteLength": len(binb)}]
        js = json.dumps(j, separators=(",", ":")).encode()
        js += b" " * ((-len(js)) % 4)
        glb_path.write_bytes(
            struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
            + struct.pack("<II", len(js), 0x4E4F534A) + js
            + struct.pack("<II", len(binb), 0x004E4942) + binb
        )


def assert_zero_ferrous_iron(gid: str, parts: Sequence[Any]) -> None:
    """Enforce STRICT 0.00 ferrous iron/steel law across Compass Hills zero-iron outfits & props."""
    forbidden = ("iron", "steel", "hamata", "cuirass_steel", "slab_iron")
    for p in gnat._flatten_parts(parts):
        pnt = getattr(p, "paint", None) or {}
        fab = str(pnt.get("fabric") or "").lower()
        for bad in forbidden:
            if bad in fab:
                raise AssertionError(f"[ZERO-IRON VIOLATION] {gid} part '{getattr(p, 'name', '')}' uses forbidden ferrous fabric '{fab}'!")


def compile_geo_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    zero_iron: bool = False,
    role: str = "geomancer",
) -> Dict[str, Any]:
    if zero_iron:
        assert_zero_ferrous_iron(gid, parts)
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture="geomancers",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    ent["role"] = role
    if zero_iron:
        ent["zero_iron"] = True
    strip_non_head_bone_weights(GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


# ===========================================================================================================
# 3. 1K PBR HAND PROP MESH HELPERS & ALL 8 GEOMANCER / COMPASS HILLS HAND PROPS
# ===========================================================================================================

def add_swept_tube(
    mesh: gnat.NativePropMesh,
    centers: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 12,
    cap_ends: bool = True,
) -> None:
    pts_c = [np.asarray(c, dtype=np.float64) for c in centers]
    r_arr = list(radii)
    if cap_ends and len(pts_c) >= 2:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = [pts_c[0] - t0 * 0.002] + pts_c + [pts_c[-1] + t1 * 0.002]
        r_arr = [(0.0008, 0.0008)] + r_arr + [(0.0008, 0.0008)]

    R_n = len(pts_c)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    for i in range(R_n):
        if i == 0:
            tang = pts_c[1] - pts_c[0]
        elif i == R_n - 1:
            tang = pts_c[-1] - pts_c[-2]
        else:
            tang = pts_c[i + 1] - pts_c[i - 1]
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        n_vec = prev_n - tang * float(np.dot(prev_n, tang))
        if float(np.linalg.norm(n_vec)) < 1e-5:
            alt = np.array([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.85 else np.array([0.0, 1.0, 0.0])
            n_vec = np.cross(tang, alt)
        n_vec /= max(float(np.linalg.norm(n_vec)), 1e-9)
        b_vec = np.cross(tang, n_vec)
        b_vec /= max(float(np.linalg.norm(b_vec)), 1e-9)
        prev_n = n_vec

        rn, rb = float(r_arr[i][0]), float(r_arr[i][1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn) + b_vec * (math.sin(ang) * rb)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def export_1k_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
) -> Dict[str, Any]:
    """Export a genuine 1024x1024 Albedo/Normal JPEG Q95 + 512x512 ORM JPEG 4:4:4 Godot-Native PBR prop `.glb`."""
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.5, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        custom_fn = sm.get("custom_fn")
        if custom_fn is not None:
            res = custom_fn(sh, W)
            alb_s = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
            rgh_arr = np.clip(res["roughness"].astype(np.float32), 0.08, 0.95)
            met_arr = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
            ao_s = np.clip(res["ao"].astype(np.float32), 0.35, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 3.2)))
            if res.get("emissive_lin") is not None:
                if em_full is None:
                    em_full = np.zeros((H, W, 3), dtype=np.float32)
                em_full[y0:y1] = res["emissive_lin"].astype(np.float32)
                em_max = max(em_max, float(em_full[y0:y1].max()))
        else:
            col_lin = np.asarray(gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"], dtype=np.float32)
            met = float(sm.get("metallic", 0.0))
            rgh = float(sm.get("roughness", 0.55))
            relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "quilted_kazaghand"))
            hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.30, 0.35)
            nrm_s = gnat._sobel_height_to_normal(hgt_s, 2.8)
            alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
            pat_rel = sm.get("pattern")
            if pat_rel:
                pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=512)
                if pat is not None:
                    palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.5, 1.5)
                    pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.5, 1.5)
                    prgh = gnat._tile_sample_2d(pat["roughness"], sh, W, 2.5, 1.5)
                    mix_a = float(sm.get("pat_mix", 0.50))
                    alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                    nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
                    rgh_arr = np.clip(0.55 * rgh + 0.45 * prgh, 0.12, 0.92)
                else:
                    rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
            met_arr = np.full((sh, W), met, dtype=np.float32)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.4))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

        alb[y0:y1] = alb_s
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met_arr
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    # Downsample ORM to 512x512 per Godot-Native 1K PBR memory contract
    orm_512 = np.dstack([
        0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2]),
        0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2]),
        0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2]),
    ])

    P_all = np.concatenate(mesh.P, axis=0).astype(np.float32)
    N_all = np.concatenate(mesh.N, axis=0).astype(np.float32)
    UV_raw = np.concatenate(mesh.UV, axis=0).astype(np.float32)
    UV2_all = np.concatenate(mesh.UV2, axis=0).astype(np.float32)
    M_all = np.concatenate(mesh.MAT_ID, axis=0)
    T_all = np.concatenate(mesh.T, axis=0).astype(np.uint16)

    UV_all = UV_raw.copy()
    for si in range(n_slots):
        mask = M_all == si
        v0 = (si * band_h + 3.0) / H
        v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 3.0) / H
        UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

    TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))

    bvs, accs, blobs = [], [], []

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

    ai_pos = _put_arr(P_all, 5126, "VEC3", 34962, minmax=True)
    ai_nrm = _put_arr(N_all, 5126, "VEC3", 34962)
    ai_tan = _put_arr(TAN_all, 5126, "VEC4", 34962)
    ai_uv = _put_arr(UV_all, 5126, "VEC2", 34962)
    ai_uv2 = _put_arr(UV2_all, 5126, "VEC2", 34962)
    ai_idx = _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963)

    images, textures = [], []

    def _put_img(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int = 2, quality: int = 92) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        im = Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB")
        im.save(buf, "JPEG", quality=quality, subsampling=subsampling, optimize=True)
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img(alb, True, "alb", subsampling=2, quality=95)
    tx_orm = _put_img(orm_512, False, "orm", subsampling=0, quality=95)
    tx_nrm = _put_img(nrm, False, "nrm", subsampling=2, quality=93)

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
        "normalTexture": {"index": tx_nrm, "scale": 0.90},
    }
    if em_full is not None and em_max > 1e-4:
        tx_em = _put_img(em_full / em_max, True, "em", subsampling=2, quality=92)
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts = []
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
        "asset": {"version": "2.0", "generator": "Krator Godot-Native 1K Prop Compiler v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": prop_id, "mesh": 0}],
        "meshes": [{
            "name": prop_id,
            "primitives": [{
                "attributes": {
                    "POSITION": ai_pos,
                    "NORMAL": ai_nrm,
                    "TANGENT": ai_tan,
                    "TEXCOORD_0": ai_uv,
                    "TEXCOORD_1": ai_uv2,
                },
                "indices": ai_idx,
                "material": 0,
            }],
        }],
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


def _core_sample_strata_pbr(sh_h: int, W: int) -> Dict[str, Any]:
    """Banded dark bitumen oil-sand, ochre sandstone, and crystalline white-rose halite evaporite core sample!"""
    v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    dip = 0.045 * np.sin(u * 2.0 * math.pi) + 0.015 * np.cos(u * 6.0 * math.pi)
    sv = (v * 4.5 + dip) % 1.0
    is_oilsand = sv < 0.34
    is_halite = (sv >= 0.34) & (sv < 0.66)
    grain = 0.90 + 0.16 * np.sin(u * 85.0 + v * 60.0) * np.cos(u * 55.0 - v * 90.0)

    c_oil = lin_c("#1e1a16")
    c_hal = lin_c("#ede3dc")
    c_snd = lin_c("#bf8a49")
    alb = np.where(is_oilsand[..., None], c_oil[None, None, :], np.where(is_halite[..., None], c_hal[None, None, :], c_snd[None, None, :])) * grain[..., None]
    rgh = np.where(is_oilsand, 0.38, np.where(is_halite, 0.20, 0.78)).astype(np.float32)
    hgt = np.where(is_halite, 0.72, np.where(is_oilsand, 0.36, 0.54 * grain)).astype(np.float32)
    return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": np.full((sh_h, W), 0.92, np.float32)}


def _luopan_isogauss_dial_pbr(sh_h: int, W: int) -> Dict[str, Any]:
    """Concentric zero-iron tin-bronze geomantic isogauss dial rings & degree ticks (`metal=0.92, rough=0.25`)."""
    v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    ring_band = (np.abs(((v * 6.0) % 1.0) - 0.5) < 0.32)
    deg_tick = np.abs(np.sin(u * 36.0 * math.pi)) < 0.16
    c_brz = lin_c("#c78e4e")
    c_jade = lin_c("#1c4d2e")
    is_brz = ring_band | deg_tick
    alb = np.where(is_brz[..., None], c_brz[None, None, :], c_jade[None, None, :])
    rgh = np.where(is_brz, 0.25, 0.18).astype(np.float32)
    met = np.where(is_brz, 0.92, 0.0).astype(np.float32)
    hgt = np.where(deg_tick, 0.86, np.where(ring_band, 0.68, 0.32)).astype(np.float32)
    return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}


def _davy_double_gauze_pbr(sh_h: int, W: int) -> Dict[str, Any]:
    """Fine double-gauze woven brass flame-arrestor wire mesh for `geo_damped_safety_lamp` (`2.1 atm`)."""
    v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    gx = np.abs(np.sin(u * 48.0 * math.pi))
    gy = np.abs(np.sin(v * 36.0 * math.pi))
    wire = (gx > 0.55) | (gy > 0.55)
    c_br = lin_c("#cfa03c")
    c_dk = lin_c("#261c12")
    alb = np.where(wire[..., None], c_br[None, None, :], c_dk[None, None, :])
    rgh = np.where(wire, 0.28, 0.65).astype(np.float32)
    met = np.where(wire, 0.92, 0.15).astype(np.float32)
    hgt = np.where(wire, 0.78, 0.18).astype(np.float32)
    ao = np.where(wire, 0.95, 0.52).astype(np.float32)
    return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.8}


def build_all_geomancer_props() -> List[Dict[str, Any]]:
    """Build all 8 Godot-Native 1K PBR Geomancer & Compass Hills hand props."""
    props: List[Dict[str, Any]] = []

    # 1. `geo_lodestone_luopan` (`hand: "L"`, `kind: "tool"`, `grip: "flat"`, 0.26 m dia — 100% ZERO-IRON!)
    # Rests flat on open left palm (`x = +0.012 .. +0.048`, `y,z in [-0.130, +0.130]`, `upright: [1, 0, 0]`).
    m_luo = gnat.NativePropMesh()
    # Octagonal spinach-nephrite jade tablet body (`n_seg=8`; `r / cos(pi/8)` gives exact `0.260 m` across flats!)
    c8_inv = 1.0 / math.cos(math.pi / 8.0)
    oct_r = [0.004, 0.088 * c8_inv, 0.128 * c8_inv, 0.130 * c8_inv, 0.130 * c8_inv, 0.095 * c8_inv]
    oct_x = [0.012, 0.012, 0.015, 0.028, 0.036, 0.034]
    pts_oct = np.zeros((len(oct_r), 9, 3), dtype=np.float32)
    uvs_oct = np.zeros((len(oct_r), 9, 2), dtype=np.float32)
    uv2_oct = np.zeros((len(oct_r), 9, 2), dtype=np.float32)
    for ri, (rv, xv) in enumerate(zip(oct_r, oct_x)):
        vf = ri / float(len(oct_r) - 1)
        for cj in range(9):
            ang = (cj % 8) * (math.pi / 4.0) + (math.pi / 8.0)
            pts_oct[ri, cj] = (xv, math.cos(ang) * rv, math.sin(ang) * rv)
            uvs_oct[ri, cj] = (cj / 8.0, vf)
            uv2_oct[ri, cj] = (0.0, 2.0 * vf - 1.0)
    m_luo._append_grid(pts_oct, uvs_oct, mat_slot=0, uv2s=uv2_oct)

    # 3 Concentric gimballed tin-bronze isogauss rings + pivot trunnions inside the recessed bowl (`x = +0.035 .. +0.044`)
    for rad_g, x_g in ((0.096, 0.037), (0.068, 0.039), (0.042, 0.041)):
        ring_c = [(x_g, rad_g * math.cos(a), rad_g * math.sin(a)) for a in np.linspace(0.0, 2.0 * math.pi, 21)]
        add_swept_tube(m_luo, ring_c, [(0.0045, 0.0055)] * 21, mat_slot=1, n_seg=8, cap_ends=False)
    for ang_tr in (0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi):
        m_luo.add_box((0.038, 0.082 * math.cos(ang_tr), 0.082 * math.sin(ang_tr)), (0.005, 0.016, 0.006), mat_slot=1, bevel=0.002)
    # Central naturally-magnetized black-lodestone / non-ferrous bronze dip-needle & emerald nephrite pivot jewel
    add_swept_tube(
        m_luo,
        [(0.044, -0.056, -0.012), (0.046, 0.0, 0.0), (0.044, 0.056, 0.012)],
        [(0.0020, 0.0030), (0.0045, 0.0085), (0.0020, 0.0030)],
        mat_slot=2, n_seg=8,
    )
    m_luo.add_box((0.048, 0.0, 0.0), (0.005, 0.010, 0.010), mat_slot=3, bevel=0.002)
    props.append(export_1k_prop_glb(
        "geo_lodestone_luopan", m_luo,
        [
            {"custom_fn": pbr_spinach_nephrite_bronze("#1f5734", "#b87d42", lames=4)},
            {"custom_fn": _luopan_isogauss_dial_pbr},
            {"color": "#b87d42", "roughness": 0.26, "metallic": 0.92},
            {"color": "#38f0b8", "roughness": 0.14, "metallic": 0.0, "emissive": "#2de6a8", "emissive_energy": 1.8},
        ],
        {
            "label": "Compass Hills Zero-Iron Nephrite & Tin-Bronze Gimballed Luopan",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
            "zero_iron": True,
        },
    ))

    # 2. `geo_starfish_pipe_wrench` (`hand: "R"`, `kind: "mace"`, `0.74 m` — `y = -0.175 .. +0.565 m`)
    m_wrn = gnat.NativePropMesh()
    # Ribbed heavy burnished-brass rotary pipe handle (`y = -0.173 .. +0.38`) + pommel lanyard lug
    m_wrn.add_lathe([(-0.173, 0.024), (-0.145, 0.018), (0.0, 0.019), (0.18, 0.021), (0.36, 0.025), (0.40, 0.028)], n_seg=12, scale_xz=(0.78, 1.18), mat_slot=0)
    # Knurled brass adjusting collar nut (`y = +0.32 .. +0.39, z = +0.028`)
    m_wrn.add_lathe([(0.32, 0.022), (0.355, 0.026), (0.39, 0.022)], n_seg=14, offset=(0.0, 0.0, 0.026), mat_slot=2)
    # Massive Starfish tungsten-carbide fixed lower jaw & hooked upper pipe-tongs jaw (`y = +0.39 .. +0.56`, opening +Z!)
    m_wrn.add_box((0.0, 0.425, 0.018), (0.021, 0.045, 0.052), mat_slot=1, bevel=0.004)
    add_swept_tube(
        m_wrn,
        [(0.0, 0.39, -0.022), (0.0, 0.48, -0.026), (0.0, 0.545, 0.018), (0.0, 0.535, 0.088), (0.0, 0.495, 0.105)],
        [(0.020, 0.028), (0.021, 0.032), (0.020, 0.030), (0.019, 0.026), (0.018, 0.018)],
        mat_slot=1, n_seg=10,
    )
    # Serrated tungsten-carbide jaw teeth blocks facing each other across the +Z pipe throat
    for zt in (0.032, 0.056, 0.078):
        m_wrn.add_box((0.0, 0.455, zt), (0.018, 0.010, 0.009), mat_slot=1, bevel=0.002)
        m_wrn.add_box((0.0, 0.508, zt + 0.008), (0.018, 0.010, 0.009), mat_slot=1, bevel=0.002)
    props.append(export_1k_prop_glb(
        "geo_starfish_pipe_wrench", m_wrn,
        [
            {"color": "#cfa03c", "roughness": 0.27, "metallic": 0.93, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.25},
            {"color": "#4c545f", "roughness": 0.25, "metallic": 0.95},
            {"color": "#5c432d", "roughness": 0.68, "metallic": 0.15},
        ],
        {
            "label": "Locus Heavy Brass & Starfish-Carbide Rotary Drill-Pipe Wrench",
            "hand": "R", "kind": "mace", "grip": "fist",
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
            "blade": [0.40, 0.56], "support": [0.0, -0.12, 0.0, 0.0, 0.26, 0.0],
        },
    ))

    # 3. `geo_drill_core_tube` (`hand: "L"`, `kind: "tool"`, `0.48 m` — `y = -0.24 .. +0.24 m`)
    m_cor = gnat.NativePropMesh()
    # Continuous inner geological oil-sand & halite core sample (`y = -0.21 .. +0.21, r = 0.025 m`)
    m_cor.add_lathe([(-0.21, 0.025), (-0.07, 0.025), (0.07, 0.025), (0.21, 0.025)], n_seg=18, mat_slot=1)
    # Threaded heavy brass end-caps, central grip collar & 3 longitudinal slotted inspection ribs (`r = 0.033 m`)
    m_cor.add_lathe([(-0.24, 0.022), (-0.23, 0.035), (-0.17, 0.034), (-0.16, 0.026)], n_seg=18, mat_slot=0)
    m_cor.add_lathe([(-0.045, 0.026), (-0.04, 0.034), (0.04, 0.034), (0.045, 0.026)], n_seg=18, mat_slot=2)
    m_cor.add_lathe([(0.16, 0.026), (0.17, 0.034), (0.23, 0.035), (0.24, 0.020)], n_seg=18, mat_slot=0)
    for ang_st in (0.0, 2.0 * math.pi / 3.0, 4.0 * math.pi / 3.0):
        sx_c, sz_c = 0.031 * math.cos(ang_st), 0.031 * math.sin(ang_st)
        add_swept_tube(m_cor, [(sx_c, -0.175, sz_c), (sx_c, 0.175, sz_c)], [(0.0055, 0.0085)] * 2, mat_slot=0, n_seg=8)
    props.append(export_1k_prop_glb(
        "geo_drill_core_tube", m_cor,
        [
            {"color": "#d1a23d", "roughness": 0.26, "metallic": 0.92, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.25},
            {"custom_fn": _core_sample_strata_pbr},
            {"custom_fn": pbr_oiled_earth_canvas("#5c432d", "#d1a23d", stencil_text="GEOMECH.", rough_base=0.74)},
        ],
        {
            "label": "Slotted Brass Core-Barrel w/ Oil-Sand & Halite Sample",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
        },
    ))

    # 4. `geo_damped_safety_lamp` (`hand: "L"`, `kind: "tool"`, `hang: [0,0,1]`, `0.30 m` — `z = 0.0 .. +0.30 m`)
    m_lmp = gnat.NativePropMesh()
    # Brass suspension bail at `[0, 0, 0] .. z = +0.058`
    bail_pts = [(0.0, 0.034 * math.sin(a), 0.030 - 0.030 * math.cos(a)) for a in np.linspace(-0.88 * math.pi, 0.88 * math.pi, 13)]
    add_swept_tube(m_lmp, bail_pts, [(0.0042, 0.0042)] * 13, mat_slot=0, n_seg=8)
    # 2.1 atm hyperbaric flanged brass bonnet (`z = 0.056 .. 0.102`)
    add_swept_tube(m_lmp, [(0.0, 0.0, 0.055), (0.0, 0.0, 0.076), (0.0, 0.0, 0.098), (0.0, 0.0, 0.105)],
                   [(0.016, 0.016), (0.052, 0.052), (0.062, 0.062), (0.044, 0.044)], mat_slot=0, n_seg=16)
    # Double-gauze brass flame-arrestor chimney (`z = 0.104 .. 0.178`)
    add_swept_tube(m_lmp, [(0.0, 0.0, 0.104), (0.0, 0.0, 0.142), (0.0, 0.0, 0.178)],
                   [(0.038, 0.038), (0.036, 0.036), (0.040, 0.040)], mat_slot=1, n_seg=16, cap_ends=False)
    # Thick hyperbaric sight-glass & glowing gas-detector flame (`z = 0.178 .. 0.242`) + 4 brass guard struts
    add_swept_tube(m_lmp, [(0.0, 0.0, 0.176), (0.0, 0.0, 0.210), (0.0, 0.0, 0.244)],
                   [(0.041, 0.041), (0.043, 0.043), (0.041, 0.041)], mat_slot=2, n_seg=16, cap_ends=False)
    for ang_g in (0.25 * math.pi, 0.75 * math.pi, 1.25 * math.pi, 1.75 * math.pi):
        gx, gy = 0.052 * math.cos(ang_g), 0.052 * math.sin(ang_g)
        add_swept_tube(m_lmp, [(gx, gy, 0.096), (gx, gy, 0.252)], [(0.0038, 0.0038)] * 2, mat_slot=0, n_seg=6)
    # Heavy brass oil-reservoir font base (`z = 0.242 .. 0.298`)
    add_swept_tube(m_lmp, [(0.0, 0.0, 0.242), (0.0, 0.0, 0.268), (0.0, 0.0, 0.292), (0.0, 0.0, 0.298)],
                   [(0.056, 0.056), (0.060, 0.060), (0.054, 0.054), (0.006, 0.006)], mat_slot=0, n_seg=16)
    props.append(export_1k_prop_glb(
        "geo_damped_safety_lamp", m_lmp,
        [
            {"color": "#d1a23d", "roughness": 0.25, "metallic": 0.94},
            {"custom_fn": _davy_double_gauze_pbr},
            {"color": "#ffc15e", "roughness": 0.14, "metallic": 0.0, "emissive": "#ff9e24", "emissive_energy": 2.8},
        ],
        {
            "label": "Double-Gauze Brass Davy 2.1-Atm Hyperbaric Safety Lamp",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.068, 0.068, 0.30], "lit": True,
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
        },
    ))

    # 5. `geo_compass_bronze_pick` (`hand: "R"`, `kind: "axe"`, `0.68 m` — `y = -0.15 .. +0.53 m`, 100% ZERO-IRON!)
    m_pck = gnat.NativePropMesh()
    # Dense `ironpistache` hardwood haft (`y = -0.15 .. +0.51`) + spinach-nephrite pommel ring
    m_pck.add_lathe([(-0.15, 0.021), (-0.12, 0.015), (0.0, 0.016), (0.28, 0.017), (0.48, 0.020), (0.53, 0.014)], n_seg=12, scale_xz=(0.82, 1.15), mat_slot=0)
    m_pck.add_lathe([(-0.145, 0.023), (-0.115, 0.018)], n_seg=12, mat_slot=2)
    # Cast work-hardened tin-bronze socket (`y = +0.41 .. +0.50`) + langets + curved +Z pick spike & -Z octagonal hammer poll
    m_pck.add_box((0.0, 0.455, 0.0), (0.024, 0.044, 0.032), mat_slot=1, bevel=0.004)
    m_pck.add_box((0.0, 0.365, 0.0), (0.021, 0.055, 0.008), mat_slot=1, bevel=0.002)
    add_swept_tube(
        m_pck,
        [(0.0, 0.465, 0.022), (0.0, 0.468, 0.088), (0.0, 0.452, 0.148), (0.0, 0.428, 0.192)],
        [(0.018, 0.024), (0.014, 0.019), (0.009, 0.012), (0.002, 0.003)],
        mat_slot=1, n_seg=8,
    )
    add_swept_tube(
        m_pck,
        [(0.0, 0.460, -0.022), (0.0, 0.460, -0.068), (0.0, 0.460, -0.098)],
        [(0.018, 0.022), (0.017, 0.020), (0.022, 0.024)],
        mat_slot=1, n_seg=8,
    )
    props.append(export_1k_prop_glb(
        "geo_compass_bronze_pick", m_pck,
        [
            {"color": "#4d2b20", "roughness": 0.52, "metallic": 0.0},
            {"color": "#b87d42", "roughness": 0.27, "metallic": 0.92, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.22},
            {"custom_fn": pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=3)},
        ],
        {
            "label": "Compass Hills Zero-Iron Tin-Bronze & Ironpistache Delver Pick",
            "hand": "R", "kind": "axe", "grip": "fist",
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
            "blade": [0.41, 0.53], "support": [0.0, -0.10, 0.0, 0.0, 0.30, 0.0], "zero_iron": True,
        },
    ))

    # 6. `geo_compass_nephrite_buckler` (`hand: "L"`, `kind: "shield"`, `low_turn: 90`, `0.52 m` dia — 100% ZERO-IRON!)
    # Outer face points `-X` (`x = -0.108 .. -0.044`), radius `0.260 m` (`0.52 m` dia), bronze/cork handle at `x = -0.006`.
    m_bkl = gnat.NativePropMesh()
    n_seg_b = 32
    b_rings = [
        (0.002, -0.108, 1),  # Octagonal tin-bronze compass boss (`r <= 0.088`)
        (0.086, -0.092, 1),
        (0.090, -0.090, 0),  # Translucent spinach-nephrite field (`0.090 .. 0.215`)
        (0.165, -0.072, 0),
        (0.214, -0.056, 0),
        (0.218, -0.055, 1),  # Riveted tin-bronze outer rim (`0.218 .. 0.260`)
        (0.260, -0.045, 1),
    ]
    for si_b in range(len(b_rings) - 1):
        r0_b, x0_b, m_id = b_rings[si_b]
        r1_b, x1_b, _ = b_rings[si_b + 1]
        for f_flip, dx_w, m_use in ((False, 0.0, m_id), (True, 0.012, 2)):
            g_s = np.zeros((2, n_seg_b + 1, 3), dtype=np.float32)
            uv_s = np.zeros((2, n_seg_b + 1, 2), dtype=np.float32)
            uv2_s = np.zeros((2, n_seg_b + 1, 2), dtype=np.float32)
            for ri_s, (rv, xv) in enumerate(((r0_b, x0_b), (r1_b, x1_b))):
                for cj_s in range(n_seg_b + 1):
                    ang = (cj_s % n_seg_b) * (2.0 * math.pi / n_seg_b)
                    g_s[ri_s, cj_s] = (xv + dx_w, math.cos(ang) * rv, math.sin(ang) * rv)
                    uv_s[ri_s, cj_s] = (cj_s / float(n_seg_b), rv / 0.260)
                    uv2_s[ri_s, cj_s] = (0.0, 2.0 * (rv / 0.260) - 1.0)
            m_bkl._append_grid(g_s, uv_s, m_use, flip=(not f_flip), uv2s=uv2_s)
    # 12 Tin-bronze rim rivets + 4 radial bronze straps + rear cork-wrapped bronze grip bar
    for k_rv in range(12):
        ang_rv = 2.0 * math.pi * k_rv / 12.0
        m_bkl.add_box((-0.052, 0.238 * math.cos(ang_rv), 0.238 * math.sin(ang_rv)), (0.006, 0.009, 0.009), mat_slot=1, bevel=0.002)
    for k_st in range(4):
        ang_st = 0.5 * math.pi * k_st + 0.25 * math.pi
        cy_s, cz_s = math.cos(ang_st), math.sin(ang_st)
        add_swept_tube(m_bkl, [(-0.088, cy_s * 0.085, cz_s * 0.085), (-0.054, cy_s * 0.222, cz_s * 0.222)],
                       [(0.004, 0.011), (0.004, 0.011)], mat_slot=1, n_seg=6)
    add_swept_tube(m_bkl, [(-0.036, -0.075, 0.0), (-0.006, -0.052, 0.0), (-0.006, 0.052, 0.0), (-0.036, 0.075, 0.0)],
                   [(0.011, 0.013)] * 4, mat_slot=2, n_seg=8)
    props.append(export_1k_prop_glb(
        "geo_compass_nephrite_buckler", m_bkl,
        [
            {"custom_fn": pbr_spinach_nephrite_bronze("#1f5935", "#b87d42", lames=5)},
            {"color": "#b87d42", "roughness": 0.26, "metallic": 0.92, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.25},
            {"color": "#8f6a44", "roughness": 0.76, "metallic": 0.0},
        ],
        {
            "label": "Compass Hills Zero-Iron Spinach-Nephrite & Tin-Bronze Buckler",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
            "zero_iron": True,
        },
    ))

    # 7. `geo_piezo_arc_lance` (`hand: "R"`, `kind: "spear"`, `1.85 m` — `y = -0.62 .. +1.23 m`)
    m_lnc = gnat.NativePropMesh()
    # Brass grounding butt-spike (`-0.62 .. -0.48`) + insulated oiled-canvas haft (`-0.48 .. +0.36`)
    m_lnc.add_lathe([(-0.62, 0.003), (-0.54, 0.022), (-0.48, 0.016)], n_seg=12, mat_slot=0)
    m_lnc.add_lathe([(-0.48, 0.016), (0.0, 0.017), (0.35, 0.019)], n_seg=12, mat_slot=1)
    # Flared brass vamplate hand-guard (`y = +0.35 .. +0.40, r = 0.082`)
    m_lnc.add_lathe([(0.34, 0.022), (0.365, 0.082), (0.385, 0.076), (0.41, 0.032)], n_seg=16, mat_slot=0)
    # High-voltage ribbed glazed porcelain shed-insulator & brass capacitor stack (`y = +0.41 .. +0.89`)
    ins_prof = []
    for k_sh in range(6):
        yb = 0.42 + k_sh * 0.076
        ins_prof.extend([(yb, 0.024), (yb + 0.024, 0.044), (yb + 0.048, 0.042), (yb + 0.068, 0.024)])
    m_lnc.add_lathe(ins_prof, n_seg=16, mat_slot=2)
    m_lnc.add_lathe([(0.88, 0.028), (0.93, 0.046), (0.96, 0.034)], n_seg=14, mat_slot=0)
    # Twin faceted emissive cyan piezo-quartz discharge prongs (`y = +0.94 .. +1.23, z = ±0.048`) + central spark-gap node
    for sgn_z in (-1.0, 1.0):
        add_swept_tube(
            m_lnc,
            [(0.0, 0.94, sgn_z * 0.024), (0.0, 1.04, sgn_z * 0.052), (0.0, 1.16, sgn_z * 0.044), (0.0, 1.23, sgn_z * 0.018)],
            [(0.014, 0.016), (0.015, 0.018), (0.010, 0.013), (0.002, 0.003)],
            mat_slot=3, n_seg=6,
        )
    add_swept_tube(m_lnc, [(0.0, 1.16, -0.038), (0.008, 1.18, 0.0), (0.0, 1.16, 0.038)], [(0.005, 0.005)] * 3, mat_slot=3, n_seg=6)
    props.append(export_1k_prop_glb(
        "geo_piezo_arc_lance", m_lnc,
        [
            {"color": "#d1a23d", "roughness": 0.25, "metallic": 0.94, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.28},
            {"custom_fn": pbr_oiled_earth_canvas("#5c432d", "#d1a23d", stencil_text="GEOMECH.", rough_base=0.76)},
            {"color": "#eae4d7", "roughness": 0.16, "metallic": 0.0},
            {"color": "#5ef2ff", "roughness": 0.12, "metallic": 0.0, "emissive": "#2ce6ff", "emissive_energy": 2.9},
        ],
        {
            "label": "Battle-Geomancer Insulated Ceramic & Piezo-Quartz Arc Lance",
            "hand": "R", "kind": "spear", "grip": "fist",
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
            "support": [0.0, 0.24, 0.0, 0.0, 0.65, 0.0], "blade": [0.90, 1.23],
        },
    ))

    # 8. `geo_naphtha_siphon_projector` (`hand: "R"`, `kind: "rifle"`, `grip: "trigger"`, +Z barrel, `0.96 m` — `z = -0.36 .. +0.60 m`)
    m_nph = gnat.NativePropMesh()
    # Heavy oiled-walnut shoulder stock (`z = -0.36 .. -0.03, y = -0.056 .. +0.006`)
    add_swept_tube(
        m_nph,
        [(0.0, -0.054, -0.36), (0.0, -0.038, -0.23), (0.0, -0.018, -0.10), (0.0, 0.004, -0.02)],
        [(0.017, 0.052), (0.017, 0.044), (0.016, 0.030), (0.017, 0.025)],
        mat_slot=0, n_seg=12,
    )
    # Burnished brass valve receiver, trigger guard & side bourdon pressure gauge (`z = -0.03 .. +0.16`)
    m_nph.add_box((0.0, 0.018, 0.07), (0.020, 0.030, 0.10), mat_slot=1, bevel=0.004)
    m_nph.add_box((0.0, -0.026, 0.03), (0.012, 0.022, 0.045), mat_slot=1, bevel=0.003)
    m_nph.add_box((0.028, 0.028, 0.08), (0.008, 0.022, 0.022), mat_slot=1, bevel=0.003)
    # Underslung riveted copper pressurized naphtha siphon tank (`z = +0.10 .. +0.38, y = -0.052`)
    add_swept_tube(
        m_nph,
        [(0.0, -0.052, 0.10), (0.0, -0.052, 0.14), (0.0, -0.052, 0.34), (0.0, -0.052, 0.38)],
        [(0.012, 0.012), (0.036, 0.036), (0.036, 0.036), (0.012, 0.012)],
        mat_slot=2, n_seg=16,
    )
    # Ribbed brass heat-shroud barrel (`z = +0.16 .. +0.53`) + flared igniter cone & glowing pilot nozzle (`z = +0.53 .. +0.60`)
    add_swept_tube(
        m_nph,
        [(0.0, 0.024, 0.16), (0.0, 0.024, 0.35), (0.0, 0.024, 0.53), (0.0, 0.024, 0.585), (0.0, 0.024, 0.60)],
        [(0.022, 0.022), (0.021, 0.021), (0.020, 0.020), (0.032, 0.032), (0.026, 0.026)],
        mat_slot=1, n_seg=14,
    )
    add_swept_tube(m_nph, [(0.0, -0.014, 0.36), (0.0, -0.004, 0.52), (0.0, 0.010, 0.595)], [(0.007, 0.007)] * 3, mat_slot=3, n_seg=8)
    props.append(export_1k_prop_glb(
        "geo_naphtha_siphon_projector", m_nph,
        [
            {"color": "#4f3320", "roughness": 0.56, "metallic": 0.0},
            {"color": "#d1a23d", "roughness": 0.26, "metallic": 0.93, "pattern": "geomancers/circuit-strata-trim", "pat_mix": 0.25},
            {"color": "#bf5e36", "roughness": 0.25, "metallic": 0.93},
            {"color": "#ffb642", "roughness": 0.16, "metallic": 0.0, "emissive": "#ff921a", "emissive_energy": 2.6},
        ],
        {
            "label": "Pressurized Copper & Brass Naphtha Siphon Flare-Projector",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "people": "geomancers", "culture_label": "Geomancers", "subset": "Geomancer & Compass Hills Props",
            "support": [0.0, 0.04, 0.16, 0.0, 0.04, 0.40],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.36, 0.045, 0.02, 0.06],
        },
    ))

    return props


# ===========================================================================================================
# 4. UPGRADING ALL 18 LEGACY `geo_01..25` TIERS TO GODOT-NATIVE 1K PBR (`gmn_m_*` / `gmn_f_*`)
# ===========================================================================================================

# Replace ALL borrowed foreign props (Bowl, Cut, Jimjam, Caravaneer, Bandit, Siphon, Historian, Coyote)
# with authentic Geomancer & Compass Hills props!
LEGACY_GEO_HOLD_UPGRADES: Dict[str, Dict[str, str]] = {
    "geo_01_sultan_strider":      {"R": "msh_geo_tectonic_plumb_flail", "L": "geo_damped_safety_lamp"},
    "geo_02_obelisk_acolyte":     {"L": "geo_lodestone_luopan"},
    "geo_03_ochre_lithomancer":   {"R": "geo_amethyst_geode_hammer", "L": "geo_drill_core_tube"},
    "geo_04_crystal_warden":      {"R": "msh_geo_tuning_fork_staff", "L": "msh_geo_astrolabe_shield"},
    "geo_05_dune_chevalier":      {"R": "msh_geo_tectonic_plumb_flail", "L": "msh_geo_astrolabe_shield"},
    "geo_06_chime_oracle":        {"R": "msh_geo_tuning_fork_staff", "L": "geo_lodestone_luopan"},
    "geo_07_exo_rig_engineer":    {"R": "geo_seismic_blasting_charge"},
    "geo_08_calcified_nomad":     {"R": "msh_geo_strata_pick_hammer", "L": "geo_damped_safety_lamp"},
    "geo_09_amber_alchemist":     {"R": "geo_naphtha_siphon_projector"},
    "geo_10_basalt_veteran":      {"R": "msh_geo_strata_pick_hammer", "L": "msh_geo_astrolabe_shield"},
    "geo_13_bamboo_surveyor":     {"R": "geo_amethyst_geode_hammer", "L": "geo_drill_core_tube"},
    "geo_14_lantern_mason":       {"R": "msh_geo_strata_pick_hammer", "L": "geo_damped_safety_lamp"},
    "geo_15_crescent_sage":       {"R": "geo_piezo_arc_lance"},
    "geo_19_field_cartographer":  {"L": "geo_lodestone_luopan"},
    "geo_20_geode_delver":        {"R": "geo_amethyst_geode_hammer", "L": "geo_damped_safety_lamp"},
    "geo_23_aether_scout":        {"R": "msh_geo_quartz_sling_staff"},
    "geo_24_jade_resonance_sage": {"R": "msh_geo_tuning_fork_staff"},
    "geo_25_sphere_atlas":        {"R": "msh_geo_tectonic_plumb_flail", "L": "geo_lodestone_luopan"},
}

# Rich 1K oiled-canvas / strata base hex per legacy tier so each keeps its distinct silhouette hue
# while gaining true 1K oiled-canvas (`rough=0.78`), brass flame-disc (`metal=0.92, rough=0.26`),
# contour-basalt laminar plates, emissive piezo-quartz/opal inlays & `GEOMECH.` Gate Capitals!
_LEGACY_COAT_CANVAS_HEX: Dict[str, Tuple[str, str]] = {
    "01": ("#5c432d", "#d1a23d"),  # Sultan Strider: oiled earth-brown canvas & brass flame-trim
    "02": ("#4a2838", "#d1a23d"),  # Obelisk Acolyte: deep plum-earth quilted canvas & brass
    "03": ("#59422c", "#d99b38"),  # Ochre Lithomancer: earth-brown & ochre strata gambeson
    "04": ("#38291e", "#d1a23d"),  # Crystal Warden: dark oiled earth-leather & brass
    "05": ("#6e543a", "#d1a23d"),  # Dune Chevalier: sandstone-earth surcoat & brass
    "06": ("#4a543c", "#d1a23d"),  # Chime Oracle: moss-earth poncho robe & brass
    "07": ("#7d5b28", "#d1a23d"),  # Exo-Rig Engineer: oiled ochre-earth canvas jacket & brass
    "08": ("#733924", "#d1a23d"),  # Calcified Nomad: rust-earth surveyor coat & brass
    "09": ("#4d4f33", "#d1a23d"),  # Amber Alchemist: olive-earth lab coat & brass
    "10": ("#2e2d30", "#d1a23d"),  # Basalt Veteran: basalt-charcoal greatcoat & ochre-brass
    "13": ("#6b3c26", "#d1a23d"),  # Bamboo Surveyor: terracotta-earth surveyor coat & brass
    "14": ("#543a26", "#d1a23d"),  # Lantern Mason: oiled earth-leather mason jerkin & brass
    "15": ("#3a424d", "#d1a23d"),  # Crescent Sage: slate-earth sage coat & brass
    "19": ("#47382b", "#d1a23d"),  # Field Cartographer: earth-charcoal cartographer vest & brass
    "20": ("#6e3b26", "#d1a23d"),  # Geode Delver: rust-sandstone delver coat & brass
    "23": ("#783f2b", "#d1a23d"),  # Aether Scout: terracotta-earth scout coat & brass
    "24": ("#4d5e48", "#d1a23d"),  # Jade Resonance Sage: sage-silk & brass brocade
    "25": ("#3d342c", "#d1a23d"),  # Sphere Atlas: dark earth-basalt atlas robe & ochre-brass
}


def _upgrade_legacy_part_pbr(new_gid: str, tier_num: str, slot: str, pt: Part) -> None:
    """Upgrade a single legacy `build_geomancers.py` Part in-place to rich Godot-Native 1K PBR."""
    nm = str(getattr(pt, "name", "") or "").lower()
    pnt = dict(getattr(pt, "paint", None) or {})
    pbr_d = dict(getattr(pt, "pbr", None) or {})

    # 1. Emissive piezo-quartz, opal, resonance-jade & hyperbaric amber crystals/vials/lenses!
    if any(k in nm for k in ("vial", "flask", "tank", "lantern", "lamp", "chime", "piston")):
        if "amber" in nm or "lantern" in nm or "tank" in nm or "chime" in nm or "piston" in nm:
            pbr_d["emissive"] = "#ffa629"
            pbr_d["emissive_energy"] = 2.4
        else:
            pbr_d["emissive"] = "#42edff"
            pbr_d["emissive_energy"] = 2.3
        pnt["fabric"] = "glass.moonglass.leaded"
    elif any(k in nm for k in ("horn", "crys", "quartz", "jade_pin", "jade_drop", "gem", "stud", "geode_core", "drop_", "blade_")):
        if "jade" in nm:
            pbr_d["emissive"] = "#38e88c"
            pbr_d["emissive_energy"] = 2.0
        elif "stone_gem" in nm:
            pbr_d["emissive"] = "#ffaa2b"
            pbr_d["emissive_energy"] = 2.2
        else:
            pbr_d["emissive"] = "#45eeff"
            pbr_d["emissive_energy"] = 2.4
        pnt["fabric"] = "stone.ammolite.opalshell"
    elif "lens" in nm or "visor" in nm:
        pbr_d["emissive"] = "#66e8ff" if "opal" in str(pnt) else "#ffb340"
        pbr_d["emissive_energy"] = 1.4
        pnt["fabric"] = "glass.moonglass.leaded"

    # 2. Burnished brass flame-disc / astrolabe / compass fittings (`metal=0.92, rough=0.26`)
    elif any(k in nm for k in ("compass", "astrolabe", "survey_ring", "geode_drum", "jewel", "hinge", "buckle")):
        pt.custom_pbr_fn = pbr_brass_flame_astrolabe("#d1a23d", "#784e26")
        pnt["fabric"] = "metal.brass"
    elif any(k in nm for k in ("chassis", "rack_bar", "pack_frame", "strut", "curl_r", "hook_l", "exo")):
        pnt["fabric"] = "metal.brass"
        pbr_d["pattern"] = "geomancers/circuit-strata-trim"
        pbr_d["pat_albedo_mix"] = 0.25

    # 3. Contour-carved basalt & stone laminar plates (`pauldron`, `greave`, `helm`, `stone_`, `atlas_sphere`, `pectoral`, `vambrace`)
    elif any(k in nm for k in ("pauldron", "stone_", "sh_sphere", "atlas_sphere", "pectoral", "helm", "cuff_l", "cuff_r")):
        if "fur" in nm:
            pnt["fabric"] = "fur.wolf"
        else:
            inlay = "#38ecff" if tier_num in ("04", "10", "15", "20", "25") else None
            pt.custom_pbr_fn = pbr_contour_basalt_laminar("#27292f", "#d1a23d", inlay_hex=inlay, lames=6)
            pnt["fabric"] = "armor.lorica.lames"

    # 4. Main coats, tunics, vests, jackets & gambesons: 1K oiled earth-brown/strata canvas (`rough=0.78`) + `GEOMECH.` Gate Capitals!
    elif slot == "torso" and any(k in nm for k in ("coat", "tunic", "gambeson", "surcoat", "robe", "jacket", "greatcoat", "vest", "kimono")):
        base_hx, trim_hx = _LEGACY_COAT_CANVAS_HEX.get(tier_num, ("#5c432d", "#d1a23d"))
        rgh_b = 0.42 if tier_num == "24" else 0.78
        pt.custom_pbr_fn = pbr_oiled_earth_canvas(base_hx, trim_hx, stencil_text="GEOMECH.", rough_base=rgh_b)
        pnt["fabric"] = "cloth.silk" if tier_num == "24" else "cloth.canvas.oiled"

    # 5. Collars, mantles, belts, sashes & hoods: bind real on-disk `geomancers/circuit-strata-trim` PBR normal & roughness!
    elif any(k in nm for k in ("mantle", "capelet", "poncho", "shawl", "drape", "obi", "belt", "bandolier", "strap", "harness", "hood", "cap", "miter", "disc_hat", "parasol")):
        pbr_d.setdefault("pattern", "geomancers/circuit-strata-trim")
        pbr_d.setdefault("pat_albedo_mix", 0.28)
        pbr_d.setdefault("pat_normal_mix", 0.72)
        if not pnt.get("fabric"):
            pnt["fabric"] = "cloth.canvas.duck.army"

    # 6. Trousers & boots: ensure rich library fabric normal/roughness
    elif slot == "legs":
        if not pnt.get("fabric"):
            pnt["fabric"] = "cloth.weave.twill"
    elif slot == "feet":
        if not pnt.get("fabric"):
            pnt["fabric"] = "leather.cuir_bouilli"

    pt.paint = pnt
    if pbr_d:
        pt.pbr = pbr_d


def build_upgraded_legacy_18_for_sex(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, str]]]:
    """Compile all 18 legacy `geo_01..25` outfits for sex `s` ('m' or 'f') to `gmn_{s}_*` 1K PBR pieces."""
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")

    items: List[Dict[str, Any]] = []
    outfits_slots: Dict[str, Dict[str, str]] = {}
    orig_make = legacy_geo.make_geo_garment

    def _upgraded_make(gid: str, label: str, slot: str, parts: Any, role: str = "scholar", **kw: Any) -> Dict[str, Any]:
        # Map `geo_01_sultan_strider_torso` -> `gmn_m_01_sultan_strider_torso` (never overwrites `geo_*` or `gmi_*`!)
        stem = gid[4:] if gid.startswith("geo_") else gid
        new_gid = f"gmn_{s}_{stem}"
        tier_num = stem[:2] if len(stem) >= 2 and stem[:2].isdigit() else "01"

        flat_pts = gnat._flatten_parts(parts)
        # Upgrade `geo_04_crystal_warden_head` skullcap to spherical `pf.forged_skull_bowl`!
        if gid == "geo_04_crystal_warden_head" and flat_pts:
            bowl_p = P("geo_basalt_dark", 0.04, [B("bottom", 0.0, 0.12, "solid", "geo_brass_flame")], fabric="armor.lorica.lames")
            sph_bowl = pf.forged_skull_bowl(f"{new_gid}_bowl", bowl_p, f_brow=0.63, f_low=-0.09, ease=0.018, rows=16, n=40)
            flat_pts[0] = sph_bowl

        for pt in flat_pts:
            _upgrade_legacy_part_pbr(new_gid, tier_num, slot, pt)

        # Add a 3D burnished-brass flame-disc / astrolabe clasp on legacy coats that lack a chest ornament
        if slot == "torso" and not any(t in stem for t in ("01_", "05_", "06_", "24_")):
            host_tr = [p for p in flat_pts if getattr(p, "closed", False) and p.P.shape[1] >= 36]
            if host_tr:
                fc_pt = chest_front(core.CHEST + 0.035, 0.024)
                f_med = rosette(f"{new_gid}_flamedisc", fc_pt, FRONT, np.array([1.0, 0.0, 0.0]), 0.026,
                                P("geo_brass_flame", 0.02, fabric="metal.brass"), n=12, thick=0.008, rigid_joint="Spine2")
                f_med.custom_pbr_fn = pbr_brass_flame_astrolabe("#d1a23d", "#784e26")
                legacy_geo._conform_front_ornament(f_med, host_tr[:2], clearance=0.0045)
                flat_pts.append(f_med)

        ent = compile_geo_piece(
            gid=new_gid,
            label=f"{label} (1K PBR)",
            slot=slot,
            parts=flat_pts,
            covers_hair=bool(kw.get("covers_hair", False)),
            covers_face=bool(kw.get("covers_face", False)),
            legged=bool(kw.get("legged", False)),
            open_torso=bool(kw.get("open_torso", False)),
            zero_iron=False,
            role=role,
        )
        items.append(ent)
        return ent

    with legacy_geo.geomancers_motif_scope():
        legacy_geo.make_geo_garment = _upgraded_make
        try:
            for builder_fn in legacy_geo.OUTFIT_BUILDERS:
                res = builder_fn()
                for tier_id, ents in res.items():
                    outfits_slots[tier_id] = {e["slot"]: e["id"] for e in ents}
        finally:
            legacy_geo.make_geo_garment = orig_make

    return items, outfits_slots


# ===========================================================================================================
# 5. SHARED LAYER-AUDIT GEOMETRY PRIMITIVES FOR NEW GEOMANCER TIERS & NAMED HEROES
# ===========================================================================================================

def geo_sleeves(gid: str, end: str, paint: Any, ease: float = 0.0165, ease_end: Optional[float] = None, rows: int = 12, n: int = 28) -> List[Part]:
    """28-col tapered sleeves (`ease_end=0.0078` at wrist for Gate 7 wrist-in-glove tuck)."""
    if ease_end is None:
        ease_end = 0.0078 if end == "wrist" else 0.0120
    out: List[Part] = []
    for s_side in (L, R):
        a_j, e_j, h_j = J(s_side + "Arm"), J(s_side + "ForeArm"), J(s_side + "Hand")
        path = [a_j, a_j + (e_j - a_j) * 0.92] if end == "elbow" else [a_j, e_j, h_j - (h_j - e_j) * 0.09]
        out.append(limb_tube(
            f"{gid}_slv_{s_side[0]}", None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.052, path=path, bvh=core.BVH_A,
            rmax=0.132, role="sleeve", side=s_side[0],
        ))
    return out


def geo_trousers(gid: str, paint: Any, cuff: float = 0.78, ease: float = 0.015, ease_end: float = 0.0078, bag: float = 0.010) -> List[Part]:
    """Tailored `legged=True` breeches reaching `WAIST + 0.022` and tapering to `0.0078` inside boots."""
    pts = list(trousers(gid, paint, ankle_f=cuff, ease=ease, ease_end=ease_end, bag=min(float(bag), 0.014)))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
        pts[0].P[1, :, 2] = np.maximum(pts[0].P[1, :, 2], core.WAIST + 0.004)
    return pts


def geo_boots(gid: str, sole_p: Any, shaft_p: Any, top: float = 0.46, ease_top: float = 0.0195, wraps: int = 0, wrap_paint: Any = None) -> List[Part]:
    return list(boots(gid, sole_p, shaft_p, top=min(float(top), 0.54), wraps=wraps, wrap_paint=wrap_paint, ease_top=min(float(ease_top), 0.021)))


def geo_glove_pair(gid: str, hand_p: Any, cuff_p: Any = None, f0: float = 0.42, ease_prox: float = 0.020, ease_dist: float = 0.015) -> List[Part]:
    """Articulated 5-finger work/armor gauntlets (`+7.2 mm` proud over 28-col tapered wrist sleeves, `< 17.5 mm` off wrist)."""
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")
    pts: List[Part] = []
    for s_side in (L, R):
        pts.extend(legacy_geo.build_glove_side(
            gid, s_side, hand_p, cuff_paint=cuff_p or hand_p, finger_paint=hand_p,
            f0=f0, ease_prox=ease_prox, ease_dist=ease_dist,
        ))
    return pts


def proud_belt_and_pouches(gid: str, z_bot: float, z_top: float, belt_p: Any, host_parts: Sequence[Any], pouch_p: Any = None) -> List[Part]:
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")
    return list(legacy_geo._proud_belt(gid, z_bot, z_top, belt_p, host_parts, pouch_paint=pouch_p))


def proud_sash(gid: str, sash_p: Any, host_parts: Sequence[Any], width: float = 0.054, high_sign: float = 1.0) -> Part:
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")
    return legacy_geo._proud_crossed_sash(gid, sash_p, host_parts, width=width, high_sign=high_sign)


def proud_collar_mantle(gid: str, width: float, shawl_p: Any, host_parts: Sequence[Any], drop: float = 0.086) -> Part:
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")
    return legacy_geo._proud_shawl(gid, width, shawl_p, host_parts, drop=drop)


def geo_dorsal_pad(gid: str, pad_p: Any, z_center: Optional[float] = None, size: Tuple[float, float] = (0.19, 0.22), host_torso: Any = None) -> Tuple[List[Part], np.ndarray]:
    """Rule D_back compliant two-surface `_dorsal_pad` (`+11.5 mm` inner face, `+54 mm` outer face) + `5x7` `closed=False` lashing patch."""
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")
    return legacy_geo._dorsal_pad(gid, z_center=z_center, size=size, paint=pad_p, host_torso=host_torso)


def mark_dorsal(parts: Sequence[Part]) -> List[Part]:
    out = []
    for pt in gnat._flatten_parts(parts):
        pt.no_conform = True
        pt.role = "drape"
        if not getattr(pt, "rigid_joint", None):
            pt.rigid_joint = "Spine2"
        out.append(pt)
    return out


def outside_in_visor_shield(
    name: str,
    paint: Any,
    f_top: float = 0.63,
    f_bot: float = -0.05,
    az_max: float = 0.44 * math.pi,
    offset_m: float = 0.020,
    solid_thick: float = 0.0040,
) -> Tuple[Part, np.ndarray]:
    """Outside-in raycast visor/fume-hood shield (`0.035 < r_skin < 0.195`, `>= +19 mm` nose clearance, oral-cavity trap immune!)."""
    hc, fwd, rgt, up, z_bot, z_top, a, _b = pf._skull_basis()
    h_span = max(0.16, z_top - z_bot)
    R_v, C_v = 12, 23
    Q_vis = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-az_max, az_max, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            r_skin = (0.30 - float(t_in)) if t_in is not None else 0.116
            if not (0.035 < r_skin < 0.195):
                r_skin = 0.116
            nose_arch = 0.006 * math.sin(vf * math.pi) * (math.cos(az) ** 2.4)
            Q_vis[ri, cj] = c_ax + d_r * (r_skin + offset_m + nose_arch)
    sol = pf.solidify_plate_grid(name, Q_vis, paint, ref_origin=hc, thick=solid_thick, rim_lip=0.0016, rigid_joint="Head")
    return sol, Q_vis


def thigh_laminar_tassets(gid: str, host_legs: Sequence[Part], paint: Any, custom_fn: Any = None) -> List[Part]:
    """UpLeg-weighted sculpted double-sided laminar thigh tassets seated `+11 mm` outside breeches."""
    tas_out: List[Part] = []
    for side_nm, sgn_x, leg_idx in ((L, 1.0, 1), (R, -1.0, 2)):
        hip_j, knee_j = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        leg_v = host_legs[min(leg_idx, len(host_legs) - 1)].P.reshape(-1, 3)
        R_t, C_t = 7, 10
        Q_t = np.zeros((R_t, C_t, 3), dtype=np.float64)
        z_hi = core.WAIST - 0.035
        z_lo = core.CROTCH - 0.105
        for ri in range(R_t):
            vr = ri / float(R_t - 1)
            pz = z_hi * (1.0 - vr) + z_lo * vr
            c_th = hip_j + (knee_j - hip_j) * (0.28 * vr)
            zm = np.abs(leg_v[:, 2] - pz) <= 0.028
            sl = leg_v[zm] if zm.any() else leg_v
            for cj, ang_deg in enumerate(np.linspace(16.0, 108.0, C_t)):
                ar = math.radians(ang_deg)
                u_xy = np.array([sgn_x * math.sin(ar), -math.cos(ar)])
                dv = sl[:, :2] - c_th[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv @ u_xy) / np.maximum(dr, 1e-6) >= math.cos(0.34)
                r_hit = float(dr[sec].max()) if sec.any() else 0.105
                Q_t[ri, cj] = [c_th[0] + u_xy[0] * (r_hit + 0.011), c_th[1] + u_xy[1] * (r_hit + 0.011), pz]
        t_sol = pf.solidify_plate_grid(
            f"{gid}_tasset_{side_nm[0]}", Q_t, paint, ref_origin=hip_j,
            thick=0.0042, rim_lip=0.0016, rigid_joint=side_nm + "UpLeg", role="band", side=side_nm[0], no_conform=True,
        )
        if custom_fn is not None:
            t_sol.custom_pbr_fn = custom_fn
        tas_out.append(t_sol)
    return tas_out


# ===========================================================================================================
# 6. THE 6 NEW OCCUPATIONAL & DOCTRINAL `geomancers` TIERS (`gmn_m_*` / `gmn_f_*`, 100% M/F PARITY)
# ===========================================================================================================

def build_6_new_geomancer_tiers_for_sex(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """Build all 6 new occupational & doctrinal Geomancer tiers for sex `s` ('m' or 'f')."""
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")

    items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Any]] = {}
    px = f"gmn_{s}"
    a_h, b_h, up_h, bk_h, left_h, _fn, f_eyes_ex, _fb, _fc, _xe = head_landmarks_exact()

    p_brass = P("geo_brass_flame", 0.02, fabric="metal.brass")
    p_earth_leather = P("geo_blowout_leather", 0.05, [B("top", 0.0, 0.02, "solid", "geo_brass_flame")], fabric="leather.cuir_bouilli")
    p_soot_sole = P("geo_basalt_dark", 0.06, fabric="leather.foundry.pigskin")

    # -------------------------------------------------------------------------------------------------------
    # TIER N1: `geo_initiate_core_clerk`
    # Earth-brown linen robe, canvas core-sample bandolier, brass caliper chatelaine, stitched pillbox cap;
    # Hold -> `L: geo_drill_core_tube`
    # -------------------------------------------------------------------------------------------------------
    p_clerk_linen = P("geo_linen_brown", 0.05, [B("bottom", 0.0, 0.06, "solid", "geo_brass_flame")], fabric="cloth.weave.twill")
    p_clerk_canvas = P("geo_earth_canvas", 0.05, [B("top", 0.0, 0.02, "solid", "geo_brass_flame")], fabric="cloth.canvas.duck.army")

    # Head: Stitched earth-brown octagonal/pillbox scholar cap (`f_brow=0.64, f_nape=-0.09`, `covers_hair=True`)
    cap_c1 = pf.forged_skull_bowl(f"{px}_core_clerk_cap_base", P("geo_earth_canvas", 0.05, fabric="cloth.canvas.duck.army"),
                                  f_brow=0.64, f_low=-0.09, ease=0.018, rows=14, n=38)
    cap_c1.paint = p_clerk_canvas
    cap_c1.custom_pbr_fn = pbr_oiled_earth_canvas("#5c432d", "#d1a23d", stencil_text="GEOMECH.", rough_base=0.78)
    pill_band = crown_band(f"{px}_core_clerk_pillrim", p_clerk_linen, f0=0.63, f1=0.84, ease=0.024, flare=0.004, rows=5, n=38)
    pill_band.rigid_joint = "Head"
    pill_band.pbr = {"pattern": "geomancers/circuit-strata-trim", "pat_albedo_mix": 0.30}
    p_bdg1, n_bdg1 = lib.anchor_on_part([pill_band], a_h + (b_h - a_h) * 0.72 - bk_h * 0.13, sink=-0.003)
    bdg1 = rosette(f"{px}_core_clerk_badge", p_bdg1, n_bdg1, left_h, 0.020, p_brass, n=12, thick=0.008, rigid_joint="Head")
    bdg1.custom_pbr_fn = pbr_brass_flame_astrolabe()
    items.append(compile_geo_piece(f"{px}_core_clerk_cap", "Initiate Core-Clerk Stitched Pillbox Cap", "head",
                                   [cap_c1, pill_band, bdg1], covers_hair=True, role="scholar"))

    # Torso: Earth-brown linen robe + canvas core-sample bandolier (w/ 3 mini core tubes) + brass caliper chatelaine
    tr_c1 = torso_tube(f"{px}_clerk_robe", core.TOP - 0.004, core.KNEE - 0.060, 0.024, p_clerk_linen,
                       n=44, rows=22, hang_from=core.WAIST - 0.02, flare=0.12)
    tr_c1.custom_pbr_fn = pbr_oiled_earth_canvas("#6b4e35", "#d1a23d", stencil_text="GEOMECH.", rough_base=0.78)
    col_c1 = stand_collar(f"{px}_clerk_col", P("geo_cream_linen", 0.04, [B("top", 0.0, 0.02, "solid", "geo_brass_flame")], fabric="cloth.linen.sea"), high=0.040)
    slv_c1 = geo_sleeves(f"{px}_clerk", "wrist", p_clerk_linen)
    lib.pre_expand_trunk_for_sleeves(tr_c1, slv_c1)

    bando_c1 = proud_sash(f"{px}_clerk_bandolier", p_clerk_canvas, [tr_c1], width=0.058)
    bando_c1.pbr = {"pattern": "geomancers/circuit-strata-trim", "pat_albedo_mix": 0.25}
    belt_c1 = proud_belt_and_pouches(f"{px}_clerk_belt", core.WAIST - 0.036, core.WAIST + 0.034, p_earth_leather, [tr_c1, bando_c1], pouch_p=p_clerk_canvas)

    # 3 Mini brass core-sample cylinders along chest bandolier + right-hip brass vernier caliper chatelaine!
    clerk_extras: List[Part] = []
    for k_t, (dx_t, dz_t) in enumerate(((-0.048, 0.045), (0.0, 0.005), (0.048, -0.035))):
        vc_t = chest_front(core.CHEST + dz_t, 0.024, x=dx_t)
        tb_m = legacy_geo.crystal_vial(f"{px}_clerk_sample_{k_t}", vc_t, 0.014, 0.060, "geo_sandstone", "geo_brass_flame", axis=(0.35, 0.0, 1.0), joint="Spine2")
        tb_m.paint = p_brass
        legacy_geo._conform_front_ornament(tb_m, [tr_c1], clearance=0.0045)
        clerk_extras.append(tb_m)

    hip_r = spine_at(core.WAIST - 0.015) + np.array([-0.15, -0.06, 0.0])
    p_chat, n_chat = lib.anchor_on_part([tr_c1], hip_r, sink=-0.008)
    chat_ring = rosette(f"{px}_caliper_ring", p_chat, n_chat, np.array([0.0, 0.0, 1.0]), 0.026, p_brass, n=12, thick=0.008, rigid_joint="Hips")
    chat_ring.no_conform = True
    cal_leg1 = lib.capped_tube(f"{px}_caliper_a", [p_chat, p_chat + np.array([-0.010, -0.012, -0.085])], 0.006, 0.003, p_brass, n=8, rigid_joint="Hips")
    cal_leg2 = lib.capped_tube(f"{px}_caliper_b", [p_chat, p_chat + np.array([0.010, 0.012, -0.085])], 0.006, 0.003, p_brass, n=8, rigid_joint="Hips")
    cal_leg1.no_conform = cal_leg2.no_conform = True
    clerk_extras.extend([chat_ring, cal_leg1, cal_leg2])

    items.append(compile_geo_piece(f"{px}_core_clerk_robe", "Initiate Core-Clerk Robe, Sample Bandolier & Caliper Chatelaine", "torso",
                                   [tr_c1, col_c1, slv_c1, bando_c1, belt_c1, clerk_extras], role="scholar"))
    items.append(compile_geo_piece(f"{px}_core_clerk_cuffs", "Initiate Core-Clerk Leather Cuffs & Gloves", "gloves",
                                   geo_glove_pair(f"{px}_clerk_glv", p_earth_leather, cuff_p=p_clerk_canvas, f0=0.52), role="scholar"))
    items.append(compile_geo_piece(f"{px}_core_clerk_trousers", "Initiate Core-Clerk Sandstone Linen Breeches", "legs",
                                   geo_trousers(f"{px}_clerk_legs", P("geo_sandstone", 0.05, fabric="cloth.weave.twill")), legged=True, role="scholar"))
    items.append(compile_geo_piece(f"{px}_core_clerk_boots", "Initiate Core-Clerk Earth-Leather Field Shoes", "feet",
                                   geo_boots(f"{px}_clerk_boots", p_soot_sole, p_earth_leather, top=0.38), role="scholar"))

    outfits["geo_initiate_core_clerk"] = {
        "type": "geomancer",
        "label": "Geomancer Initiate Core-Clerk",
        "head": f"{px}_core_clerk_cap",
        "torso": f"{px}_core_clerk_robe",
        "gloves": f"{px}_core_clerk_cuffs",
        "legs": f"{px}_core_clerk_trousers",
        "feet": f"{px}_core_clerk_boots",
        "hold": {"L": "geo_drill_core_tube"},
    }

    # -------------------------------------------------------------------------------------------------------
    # TIER N2: `geo_locus_derrick_roughneck`
    # Crude-oil-sheened heavy duck coveralls, riveted leather blowout apron, ribbed brass hard-hat w/ flame-disc badge;
    # Hold -> `R: geo_starfish_pipe_wrench`, `L: geo_damped_safety_lamp`
    # -------------------------------------------------------------------------------------------------------
    p_crude_duck = P("geo_crude_duck", 0.06, [B("bottom", 0.0, 0.05, "solid", "geo_brass_aged")], fabric="cloth.oilskin.tarred_seams")

    # Head: Spherical `forged_skull_bowl` ribbed brass hard-hat w/ gutter brim & Starfish flame-disc badge (`covers_hair=True`)
    hh_bowl = pf.forged_skull_bowl(f"{px}_roughneck_bowl", p_brass, f_brow=0.63, f_low=-0.09, ease=0.0185, rows=16, n=40, medial_comb=0.0038)
    hh_brim = legacy_geo._sunk_brim(f"{px}_roughneck_brim", hh_bowl, 0.64, 0.052, p_brass, lift=0.004, droop=0.006, scallop=0.0, n=40)
    p_fdisc, n_fdisc = lib.anchor_on_part([hh_bowl], a_h + (b_h - a_h) * 0.74 - bk_h * 0.13, sink=-0.003)
    hh_badge = rosette(f"{px}_roughneck_flamedisc", p_fdisc, n_fdisc, left_h, 0.028, p_brass, n=14, thick=0.009, rigid_joint="Head")
    hh_badge.custom_pbr_fn = pbr_brass_flame_astrolabe()
    items.append(compile_geo_piece(f"{px}_roughneck_hardhat", "Locus Ribbed Brass Derrick Hard-Hat & Flame-Disc Badge", "head",
                                   [hh_bowl, hh_brim, hh_badge], covers_hair=True, role="worker"))

    # Torso: Crude-oil-sheened heavy duck coveralls (`WAIST - 0.055`) + sculpted 3D riveted leather blowout chest/belly apron!
    tr_r2 = torso_tube(f"{px}_roughneck_top", core.TOP - 0.004, core.WAIST - 0.055, 0.024, p_crude_duck, n=44, rows=16)
    tr_r2.custom_pbr_fn = pbr_oiled_earth_canvas("#28211b", "#cfa03c", stencil_text="GEOMECH.", rough_base=0.44)
    col_r2 = stand_collar(f"{px}_roughneck_col", p_earth_leather, high=0.038)
    slv_r2 = geo_sleeves(f"{px}_roughneck", "wrist", p_crude_duck)
    lib.pre_expand_trunk_for_sleeves(tr_r2, slv_r2)

    # Sculpted 3D riveted heavy leather blowout bib-apron (`+10.5 mm` proud over front of coveralls)
    surf_r2 = lib.dense_surface_pts([tr_r2])
    R_ap, C_ap = 9, 17
    Q_ap = np.zeros((R_ap, C_ap, 3), dtype=np.float64)
    z_ap_hi, z_ap_lo = core.CHEST + 0.055, core.WAIST - 0.048
    for ri in range(R_ap):
        vr = ri / float(R_ap - 1)
        pz = z_ap_hi * (1.0 - vr) + z_ap_lo * vr
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = np.abs(surf_r2[:, 2] - pz) <= 0.024
        tv = surf_r2[zm] if zm.any() else surf_r2
        tv_d = tv[:, :2] - c2[None, :]
        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
        span_a = 0.28 * math.pi + 0.14 * math.pi * vr
        for cj, aj in enumerate(np.linspace(math.pi - span_a, math.pi + span_a, C_ap)):
            u_xy = np.array([math.sin(aj), math.cos(aj)])
            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
            r_h = float(tv_r[sec].max()) if sec.any() else 0.145
            Q_ap[ri, cj] = [c2[0] + u_xy[0] * (r_h + 0.0105), c2[1] + u_xy[1] * (r_h + 0.0105), pz]
    apron_r2 = pf.solidify_plate_grid(f"{px}_blowout_apron", Q_ap, P("geo_blowout_leather", 0.05, fabric="armor.lorica.lames"),
                                      ref_origin=spine_at(core.CHEST), thick=0.0040, rim_lip=0.0016, role="band", no_conform=True)
    apron_r2.paint = p_earth_leather
    apron_sash = proud_sash(f"{px}_roughneck_strap", p_earth_leather, [tr_r2, apron_r2], width=0.048)
    belt_r2 = proud_belt_and_pouches(f"{px}_roughneck_belt", core.WAIST - 0.040, core.WAIST + 0.034, p_earth_leather, [tr_r2, apron_r2], pouch_p=p_earth_leather)

    items.append(compile_geo_piece(f"{px}_roughneck_coveralls", "Crude-Oil Duck Coveralls & Riveted Leather Blowout Apron", "torso",
                                   [tr_r2, col_r2, slv_r2, apron_r2, apron_sash, belt_r2], role="worker"))
    items.append(compile_geo_piece(f"{px}_roughneck_gauntlets", "Oil-Slicked Heavy Leather Pipe-Tongs Gauntlets", "gloves",
                                   geo_glove_pair(f"{px}_rn_glv", p_earth_leather, cuff_p=p_earth_leather, f0=0.38), role="worker"))

    legs_r2 = geo_trousers(f"{px}_rn_legs", p_crude_duck, bag=0.013)
    for leg_pt in legs_r2:
        leg_pt.custom_pbr_fn = pbr_oiled_earth_canvas("#26201a", "#9c752b", stencil_text="LOCUS", rough_base=0.45)
    items.append(compile_geo_piece(f"{px}_roughneck_pants", "Crude-Oil-Sheened Heavy Duck Coverall Trousers", "legs", legs_r2, legged=True, role="worker"))
    items.append(compile_geo_piece(f"{px}_roughneck_boots", "Brass-Toe Oil-Resistant Derrick Rig Boots", "feet",
                                   geo_boots(f"{px}_rn_boots", p_soot_sole, P("geo_blowout_leather", 0.05, [B("bottom", 0.0, 0.08, "solid", "geo_brass_flame")], fabric="leather.cuir_bouilli"), top=0.46), role="worker"))

    outfits["geo_locus_derrick_roughneck"] = {
        "type": "geomancer",
        "label": "Locus Oil-Derrick Roughneck",
        "head": f"{px}_roughneck_hardhat",
        "torso": f"{px}_roughneck_coveralls",
        "gloves": f"{px}_roughneck_gauntlets",
        "legs": f"{px}_roughneck_pants",
        "feet": f"{px}_roughneck_boots",
        "hold": {"R": "geo_starfish_pipe_wrench", "L": "geo_damped_safety_lamp"},
    }

    # -------------------------------------------------------------------------------------------------------
    # TIER N3: `geo_rare_earth_chemist`
    # Vulcanized East-Abyss rubberized acid-apron & elbow gauntlets, lead-glass fume visor hood, stoneware vial belt;
    # Hold -> `R: geo_naphtha_siphon_projector`
    # -------------------------------------------------------------------------------------------------------
    p_rubber = P("geo_abyss_rubber", 0.03, [B("bottom", 0.0, 0.04, "solid", "geo_brass_flame")], fabric="cloth.oilskin.tarred_seams")
    p_rubber_ol = P("geo_rubber_olive", 0.04, [B("top", 0.0, 0.03, "solid", "geo_brass_flame")], fabric="cloth.kelp.oilskin")
    p_lead_vis = P("geo_lead_glass", 0.02, [B("top", 0.0, 0.04, "solid", "geo_brass_flame"), B("bottom", 0.0, 0.04, "solid", "geo_brass_flame")], fabric="glass.moonglass.leaded")
    p_lead_vis_part_pbr = {"emissive": "#6be088", "emissive_energy": 1.1}

    # Head: Vulcanized fume hood + outside-in raycast curved lead-glass fume visor (`>= +20 mm` clear of nose & eyes!) + stoneware scrubbers
    hood_c3 = legacy_geo._open_brow_cap(f"{px}_chemist_hood", p_rubber_ol, f_brow=0.63, f_nape=-0.11, f_top=1.16, ease=0.0195)
    vis_c3, Q_vis3 = outside_in_visor_shield(f"{px}_chemist_leadvisor", p_lead_vis, f_top=0.62, f_bot=-0.04, az_max=0.40 * math.pi, offset_m=0.021)
    vis_c3.pbr = p_lead_vis_part_pbr
    scrubs_c3: List[Part] = []
    for sd_c, tag_c in ((-1.0, "R"), (1.0, "L")):
        p_jaw_c = Q_vis3[-2, 3 if sd_c < 0 else -4]
        sc_pt = rosette(f"{px}_scrubber_{tag_c}", p_jaw_c, -bk_h + left_h * (sd_c * 0.45), up_h, 0.024,
                        P("geo_stoneware", 0.03, [B("top", 0.0, 0.03, "solid", "geo_brass_flame")], fabric="ceramic.mask.porcelain"),
                        n=12, thick=0.018, rigid_joint="Head")
        sc_pt.no_conform = True
        scrubs_c3.append(sc_pt)
    items.append(compile_geo_piece(f"{px}_chemist_visor_hood", "East-Abyss Vulcanized Fume Hood & Lead-Glass Visor", "head",
                                   [hood_c3, vis_c3] + scrubs_c3, covers_hair=True, covers_face=True, role="scholar"))

    # Torso: Vulcanized East-Abyss rubberized acid-apron coat + stoneware vial belt (4 salt-glazed stoneware vials!)
    tr_c3 = torso_tube(f"{px}_chemist_coat", core.TOP - 0.004, core.KNEE - 0.055, 0.025, p_rubber,
                       n=44, rows=22, hang_from=core.WAIST - 0.02, flare=0.13)
    tr_c3.custom_pbr_fn = pbr_oiled_earth_canvas("#1e2421", "#d1a23d", stencil_text="GEOMECH.", rough_base=0.38)
    col_c3 = stand_collar(f"{px}_chemist_col", p_rubber_ol, high=0.044)
    slv_c3 = geo_sleeves(f"{px}_chemist", "wrist", P("geo_earth_canvas", 0.05, fabric="cloth.canvas.oiled"))
    lib.pre_expand_trunk_for_sleeves(tr_c3, slv_c3)

    shawl_c3 = proud_collar_mantle(f"{px}_chemist_mantle", 0.115, p_rubber_ol, [tr_c3], drop=0.084)
    belt_c3 = proud_belt_and_pouches(f"{px}_chemist_belt", core.WAIST - 0.038, core.WAIST + 0.036, p_earth_leather, [tr_c3])
    vials_c3: List[Part] = []
    hip_c3 = spine_at(core.WAIST - 0.022)
    for idx_v3, ang_v3 in enumerate((-2.35, -1.85, 1.85, 2.35)):
        dv3 = np.array([math.sin(ang_v3), math.cos(ang_v3), 0.0])
        p_anc3, _ = lib.anchor_on_part([tr_c3], hip_c3 + dv3 * 0.16, sink=-0.010)
        sv_pt = legacy_geo.crystal_vial(f"{px}_stoneware_vial_{idx_v3}", p_anc3 + np.array([0.0, 0.0, -0.020]),
                                        0.017, 0.068, "geo_stoneware", "geo_brass_flame", joint="Hips")
        sv_pt.paint = P("geo_stoneware", 0.03, [B("top", 0.0, 0.20, "solid", "geo_brass_flame")], fabric="ceramic.mask.porcelain")
        if idx_v3 in (1, 2):
            sv_pt.pbr = {"emissive": "#58f2b8", "emissive_energy": 1.8}
        vials_c3.append(sv_pt)
    items.append(compile_geo_piece(f"{px}_chemist_acid_apron", "Vulcanized East-Abyss Acid-Apron & Stoneware Vial Belt", "torso",
                                   [tr_c3, col_c3, slv_c3, shawl_c3, belt_c3, vials_c3], role="scholar"))

    # Elbow-length vulcanized rubber acid gauntlets (`f0=0.16` reaching almost to elbow!)
    items.append(compile_geo_piece(f"{px}_chemist_elbow_gloves", "Vulcanized Rubber Elbow-Length Acid Gauntlets", "gloves",
                                   geo_glove_pair(f"{px}_chem_glv", p_rubber, cuff_p=p_rubber_ol, f0=0.16, ease_prox=0.0215), role="scholar"))
    items.append(compile_geo_piece(f"{px}_chemist_trousers", "East-Abyss Oiled Canvas Lab Trousers", "legs",
                                   geo_trousers(f"{px}_chem_legs", P("geo_earth_deep", 0.05, fabric="cloth.canvas.oiled")), legged=True, role="scholar"))
    items.append(compile_geo_piece(f"{px}_chemist_boots", "Vulcanized Rubber Chemical Wading Boots", "feet",
                                   geo_boots(f"{px}_chem_boots", p_soot_sole, p_rubber, top=0.50), role="scholar"))

    pad_c3, ps_c3 = geo_dorsal_pad(f"{px}_chem_pack", p_rubber_ol, z_center=core.CHEST - 0.01, size=(0.19, 0.21), host_torso=[tr_c3, shawl_c3])
    carboy = blob(f"{px}_chem_carboy", ps_c3 + np.array([0.0, 0.010, 0.0]), (0.15, 0.11, 0.19),
                  P("geo_stoneware", 0.03, [B("top", 0.0, 0.08, "solid", "geo_brass_flame"), B("bottom", 0.0, 0.08, "solid", "geo_brass_flame")], fabric="ceramic.mask.porcelain"),
                  n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
    items.append(compile_geo_piece(f"{px}_chemist_carboy_pack", "Stoneware Acid-Reagent Carboy Dorsal Pack", "back",
                                   mark_dorsal(list(pad_c3) + [carboy]), role="scholar"))

    chem_out: Dict[str, Any] = {
        "type": "geomancer",
        "label": "East-Abyss Rare-Earth Chemist",
        "head": f"{px}_chemist_visor_hood",
        "torso": f"{px}_chemist_acid_apron",
        "gloves": f"{px}_chemist_elbow_gloves",
        "legs": f"{px}_chemist_trousers",
        "feet": f"{px}_chemist_boots",
        "back": f"{px}_chemist_carboy_pack",
        "hold": {"R": "geo_naphtha_siphon_projector"},
    }
    if s == "m":
        chem_out["beard"] = None
    outfits["geo_rare_earth_chemist"] = chem_out

    # -------------------------------------------------------------------------------------------------------
    # TIER N4: `geo_abyss_lizard_outrider`
    # Locus 6-rider patrol split-skirted dense-air riding duster, frilled-lizard scale shin guards, pith-and-brass sun helmet;
    # Hold -> `R: msh_geo_quartz_sling_staff`, `L: msh_geo_astrolabe_shield`
    # -------------------------------------------------------------------------------------------------------
    p_pith = P("geo_pith_tan", 0.05, [B("bottom", 0.0, 0.08, "solid", "geo_earth_canvas"), B("top", 0.0, 0.05, "solid", "geo_brass_flame")], fabric="straw.plaited")
    p_scute = P("geo_lizard_scute", 0.05, [B("top", 0.0, 0.06, "solid", "geo_brass_flame"), B("bottom", 0.0, 0.06, "solid", "geo_brass_flame")], fabric="leather.reptile.scute")

    # Head: Pith-and-brass sun helmet (`forged_skull_bowl` dome + sloped sun brim + brass finial spike + brow dust-goggles)
    pith_bowl = pf.forged_skull_bowl(f"{px}_outrider_pith_dome", p_pith, f_brow=0.63, f_low=-0.09, ease=0.019, rows=15, n=40, medial_comb=0.0030)
    pith_bowl.paint = p_pith
    pith_brim = legacy_geo._sunk_brim(f"{px}_outrider_pith_brim", pith_bowl, 0.64, 0.088, p_pith, lift=0.002, droop=0.022, scallop=0.0, n=40)
    p_fin = pith_bowl.P[-1].mean(axis=0)
    finial = horn(f"{px}_pith_finial", [p_fin - up_h * 0.004, p_fin + up_h * 0.038], 0.018, 0.004, p_brass, n=10, rows=4, rigid_joint="Head")
    finial.no_conform = True
    gog_pts4: List[Part] = []
    for sd_o, tg_o in ((-1.0, "R"), (1.0, "L")):
        gog_pts4.extend(legacy_geo.goggle_eye_cup(f"{px}_pith_gog_{tg_o}", sd_o * 0.036, f_eye=0.69, r_cup=0.023, depth=0.016,
                                                  bezel_paint=p_brass, lens_paint=P("geo_amber_flame", 0.02, fabric="glass.moonglass.leaded"), host_part=pith_bowl))
    items.append(compile_geo_piece(f"{px}_outrider_pith_helm", "Abyss Outrider Pith-and-Brass Sun Helmet", "head",
                                   [pith_bowl, pith_brim, finial] + gog_pts4, covers_hair=True, role="military"))

    # Torso: Split-skirted dense-air oiled earth-brown riding duster + storm capelet + sling-stone bandolier
    tr_o4 = torso_tube(f"{px}_outrider_duster_body", core.TOP - 0.004, core.KNEE - 0.055, 0.025,
                       P("geo_earth_canvas", 0.05, fabric="cloth.canvas.oiled"), n=44, rows=22, hang_from=core.WAIST - 0.02, flare=0.14)
    tr_o4.custom_pbr_fn = pbr_oiled_earth_canvas("#5e442c", "#d1a23d", stencil_text="GEOMECH.", rough_base=0.74)
    col_o4 = stand_collar(f"{px}_outrider_col", p_scute, high=0.042)
    slv_o4 = geo_sleeves(f"{px}_outrider", "wrist", P("geo_earth_canvas", 0.05, [B("bottom", 0.0, 0.24, "solid", "geo_lizard_scute")], fabric="cloth.canvas.oiled"))
    lib.pre_expand_trunk_for_sleeves(tr_o4, slv_o4)
    cape_o4 = proud_collar_mantle(f"{px}_outrider_capelet", 0.122, P("geo_sandstone", 0.05, [B("bottom", 0.0, 0.05, "solid", "geo_brass_flame")], fabric="cloth.canvas.oiled"), [tr_o4], drop=0.092)
    cape_o4.pbr = {"pattern": "geomancers/circuit-strata-trim", "pat_albedo_mix": 0.26}
    sash_o4 = proud_sash(f"{px}_outrider_bando", p_earth_leather, [tr_o4, cape_o4], width=0.052)
    belt_o4 = proud_belt_and_pouches(f"{px}_outrider_belt", core.WAIST - 0.038, core.WAIST + 0.034, p_earth_leather, [tr_o4, sash_o4], pouch_p=p_scute)
    items.append(compile_geo_piece(f"{px}_outrider_duster", "Locus 6-Rider Split-Skirted Dense-Air Riding Duster", "torso",
                                   [tr_o4, col_o4, slv_o4, cape_o4, sash_o4, belt_o4], role="military"))

    items.append(compile_geo_piece(f"{px}_outrider_reingloves", "Frilled-Lizard Scute & Buckskin Riding Gauntlets", "gloves",
                                   geo_glove_pair(f"{px}_out_glv", p_earth_leather, cuff_p=p_scute, f0=0.40), role="military"))
    items.append(compile_geo_piece(f"{px}_outrider_breeches", "Abyss Outrider Cavalry Riding Breeches", "legs",
                                   geo_trousers(f"{px}_out_legs", P("geo_sandstone", 0.05, fabric="cloth.weave.twill"), cuff=0.76), legged=True, role="military"))

    # Feet: Cavalry boots with sculpted 3D imbricated frilled-lizard osteoderm scale shin guards!
    bt_o4 = geo_boots(f"{px}_out_boots", p_soot_sole, p_earth_leather, top=0.46)
    for s_side in (L, R):
        kn_j, ft_j = J(s_side + "Leg"), J(s_side + "Foot")
        sc_raw = limb_tube(f"{px}_scuteraw_{s_side[0]}", None, None, 0.022, p_scute, n=14, rows=7, ease_end=0.020,
                           start_back=0.0, path=[kn_j + (ft_j - kn_j) * 0.14, ft_j + np.array([0.0, 0.0, 0.065])],
                           arc=(-2.35, -0.78), bvh=core.BVH, rmax=0.14, role="shaft", side=s_side[0])
        sc_sol = pf.solidify_plate_grid(f"{px}_lizard_shin_{s_side[0]}", sc_raw.P, P("geo_lizard_scute", 0.04, fabric="shell.nacre"),
                                        ref_origin=kn_j, thick=0.0042, rim_lip=0.0018, rigid_joint=s_side + "Leg", role="shaft", side=s_side[0])
        sc_sol.paint = p_scute
        bt_o4.append(sc_sol)
    items.append(compile_geo_piece(f"{px}_outrider_scute_greaves", "Frilled-Lizard Scale Shin-Guarded Riding Boots", "feet", bt_o4, role="military"))

    pad_o4, ps_o4 = geo_dorsal_pad(f"{px}_out_pack", p_earth_leather, z_center=core.CHEST - 0.01, size=(0.18, 0.20), host_torso=[tr_o4, cape_o4])
    bedroll = lib.capped_tube(f"{px}_out_bedroll", [ps_o4 + np.array([-0.10, 0.024, 0.07]), ps_o4 + np.array([0.10, 0.024, 0.07])], 0.034, 0.034, p_scute, n=12, rigid_joint="Spine2")
    barom = legacy_geo.crystal_vial(f"{px}_out_barom", ps_o4 + np.array([0.0, 0.018, -0.02]), 0.022, 0.16, "geo_opal_glow", "geo_brass_flame", joint="Spine2")
    barom.pbr = {"emissive": "#6ef2ff", "emissive_energy": 1.9}
    items.append(compile_geo_piece(f"{px}_outrider_canteen_pack", "Outrider Dense-Air Barometer & Saddler Pack", "back",
                                   mark_dorsal(list(pad_o4) + [bedroll, barom]), role="military"))

    outfits["geo_abyss_lizard_outrider"] = {
        "type": "geomancer",
        "label": "Locus Abyss-Lizard Outrider",
        "head": f"{px}_outrider_pith_helm",
        "torso": f"{px}_outrider_duster",
        "gloves": f"{px}_outrider_reingloves",
        "legs": f"{px}_outrider_breeches",
        "feet": f"{px}_outrider_scute_greaves",
        "back": f"{px}_outrider_canteen_pack",
        "hold": {"R": "msh_geo_quartz_sling_staff", "L": "msh_geo_astrolabe_shield"},
    }

    # -------------------------------------------------------------------------------------------------------
    # TIER N5: `geo_compass_bronze_delver` (STRICTLY `0.00` FERROUS IRON/STEEL!)
    # Cork-oak & quilted `fluxgrass` gambeson, riveted tin-bronze shoulder scales, carved nephrite-jade buckles,
    # non-sparking bronze climber's helm; Hold -> `R: geo_compass_bronze_pick`, `L: geo_compass_nephrite_buckler`
    # -------------------------------------------------------------------------------------------------------
    p_tin_bronze = P("geo_tin_bronze", 0.03, [B("bottom", 0.0, 0.06, "solid", "geo_bronze_dark")], fabric="metal.bronze")
    p_bronze_scale = P("geo_tin_bronze", 0.03, [B("bottom", 0.0, 0.08, "solid", "geo_spinach_nephrite")], fabric="armor.lamellar.bronze")
    p_cork = P("geo_cork_oak", 0.06, [B("bottom", 0.0, 0.06, "solid", "geo_tin_bronze")], fabric="cloth.bark.cedar")
    p_flux = P("geo_fluxgrass", 0.06, [B("bottom", 0.0, 0.05, "solid", "geo_cork_oak")], fabric="cloth.quilted.diamond")
    p_nephrite = P("geo_spinach_nephrite", 0.02, [B("top", 0.0, 0.04, "solid", "geo_tin_bronze")], fabric="shell.nacre")
    p_cork_sole = P("geo_cork_oak", 0.06, fabric="leather.buckskin")

    # Head: Non-sparking hammered tin-bronze climber's helm (`forged_skull_bowl`) + spinach-nephrite brow-stone (`0` iron!)
    delv_helm = pf.forged_galea(
        f"{px}_compass_helm", bowl_paint=p_tin_bronze, trim_paint=p_bronze_scale,
        cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63, f_low=-0.09,
    )
    p_nb, n_nb = lib.anchor_on_part([delv_helm[0]], a_h + (b_h - a_h) * 0.72 - bk_h * 0.13, sink=-0.003)
    neph_boss = rosette(f"{px}_compass_nephrite_brow", p_nb, n_nb, left_h, 0.024, p_nephrite, n=8, thick=0.010, rigid_joint="Head")
    neph_boss.custom_pbr_fn = pbr_spinach_nephrite_bronze("#1f5935", "#b87d42", lames=3)
    items.append(compile_geo_piece(f"{px}_compass_bronze_helm", "Compass Hills Non-Sparking Tin-Bronze Climber's Helm", "head",
                                   delv_helm + [neph_boss], covers_hair=True, zero_iron=True, role="military"))

    # Torso: Cork-oak & quilted `fluxgrass` gambeson + riveted tin-bronze shoulder scales + carved nephrite-jade buckles (`0` iron!)
    tr_d5 = torso_tube(f"{px}_compass_gambeson", core.TOP - 0.004, core.WAIST - 0.054, 0.025, p_flux, n=44, rows=16)
    tr_d5.custom_pbr_fn = pbr_oiled_earth_canvas("#6b7245", "#b87d42", stencil_text="GEOMECH.", rough_base=0.78, zero_iron=True)
    col_d5 = stand_collar(f"{px}_compass_col", p_cork, high=0.042)
    slv_d5 = geo_sleeves(f"{px}_compass", "wrist", p_cork)
    lib.pre_expand_trunk_for_sleeves(tr_d5, slv_d5)

    gor_d5 = pf.forged_gorget(f"{px}_compass_gorget", p_bronze_scale, p_tin_bronze, [tr_d5], width=0.114, drop=0.082)
    pld_d5 = pf.forged_pauldrons(f"{px}_compass_pld", p_bronze_scale, p_tin_bronze, lames=3, haute_piece=False)
    for pp_d in pld_d5:
        pp_d.custom_pbr_fn = pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=5)
    belt_d5 = proud_belt_and_pouches(f"{px}_compass_belt", core.WAIST - 0.040, core.WAIST + 0.036, p_cork, [tr_d5], pouch_p=p_cork)

    # Centerline + twin flank 3D carved octagonal spinach-nephrite jade buckles (`0` iron!)
    neph_buckles: List[Part] = []
    for dx_bk, tag_bk in ((0.0, "mid"), (-0.075, "R"), (0.075, "L")):
        p_jb, n_jb = lib.anchor_on_part([tr_d5], spine_at(core.WAIST) + np.array([dx_bk, -0.15, 0.0]), sink=-0.008)
        jb = rosette(f"{px}_nephrite_buckle_{tag_bk}", p_jb, n_jb, np.array([1.0, 0.0, 0.0]), 0.024 if tag_bk == "mid" else 0.018,
                     p_nephrite, n=8, thick=0.010, rigid_joint="Hips")
        jb.custom_pbr_fn = pbr_spinach_nephrite_bronze("#1d5733", "#b87d42", lames=2)
        jb.no_conform = True
        neph_buckles.append(jb)

    items.append(compile_geo_piece(f"{px}_compass_cork_gambeson", "Compass Hills Cork-Oak & Fluxgrass Gambeson w/ Tin-Bronze Scales", "torso",
                                   [tr_d5, col_d5, slv_d5, gor_d5, pld_d5, belt_d5, neph_buckles], zero_iron=True, role="military"))
    items.append(compile_geo_piece(f"{px}_compass_bronze_gloves", "Non-Ferrous Tin-Bronze Splint & Cork Climbing Gloves", "gloves",
                                   geo_glove_pair(f"{px}_cmp_glv", p_cork, cuff_p=p_tin_bronze, f0=0.40), zero_iron=True, role="military"))

    legs_d5 = geo_trousers(f"{px}_cmp_legs", p_flux, cuff=0.76)
    tas_d5 = thigh_laminar_tassets(f"{px}_cmp", legs_d5, p_bronze_scale, custom_fn=pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=4))
    items.append(compile_geo_piece(f"{px}_compass_flux_trousers", "Fluxgrass Breeches & Tin-Bronze Nephrite Tassets", "legs",
                                   legs_d5 + tas_d5, legged=True, zero_iron=True, role="military"))
    items.append(compile_geo_piece(f"{px}_compass_hobnail_boots", "Non-Sparking Tin-Bronze-Cleated Delver Boots", "feet",
                                   geo_boots(f"{px}_cmp_boots", p_cork_sole, P("geo_cork_oak", 0.05, [B("top", 0.0, 0.06, "solid", "geo_tin_bronze"), B("bottom", 0.0, 0.06, "solid", "geo_tin_bronze")], fabric="leather.buckskin"), top=0.48),
                                   zero_iron=True, role="military"))

    pad_d5, ps_d5 = geo_dorsal_pad(f"{px}_cmp_pack", p_cork, z_center=core.CHEST - 0.01, size=(0.19, 0.20), host_torso=[tr_d5, gor_d5])
    rope_ring = rosette(f"{px}_cmp_ropecoil", ps_d5 + np.array([0.0, 0.022, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.115,
                        P("geo_sandstone", 0.06, [B("top", 0.0, 0.10, "solid", "geo_tin_bronze")], fabric="straw.plaited"), n=18, thick=0.052, rigid_joint="Spine2")
    clinom = rosette(f"{px}_cmp_clinometer", ps_d5 + np.array([0.0, 0.044, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052,
                     p_nephrite, n=8, thick=0.018, rigid_joint="Spine2")
    clinom.custom_pbr_fn = pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=3)
    items.append(compile_geo_piece(f"{px}_compass_coil_pack", "Compass Hills Hemp Climbing-Coil & Bronze Clinometer Pack", "back",
                                   mark_dorsal(list(pad_d5) + [rope_ring, clinom]), zero_iron=True, role="military"))

    outfits["geo_compass_bronze_delver"] = {
        "type": "geomancer",
        "label": "Compass Hills Zero-Iron Bronze Delver",
        "head": f"{px}_compass_bronze_helm",
        "torso": f"{px}_compass_cork_gambeson",
        "gloves": f"{px}_compass_bronze_gloves",
        "legs": f"{px}_compass_flux_trousers",
        "feet": f"{px}_compass_hobnail_boots",
        "back": f"{px}_compass_coil_pack",
        "hold": {"R": "geo_compass_bronze_pick", "L": "geo_compass_nephrite_buckler"},
    }

    # -------------------------------------------------------------------------------------------------------
    # TIER N6: `geo_armored_battle_warden`
    # Sculpted `plate_forge` contour-basalt & brushed `Starfish` carbide laminar cuirass,
    # spherical `forged_skull_bowl` brass-and-quartz visor helm, dorsal capacitor coil pack;
    # Hold -> `R: geo_piezo_arc_lance`, `L: msh_geo_astrolabe_shield`
    # -------------------------------------------------------------------------------------------------------
    p_carbide = P("geo_starfish_carbide", 0.03, [B("bottom", 0.0, 0.06, "solid", "geo_brass_flame")], fabric="metal.steel.brushed")
    p_basalt_lam = P("geo_basalt_dark", 0.04, [B("bottom", 0.0, 0.06, "solid", "geo_brass_flame")], fabric="armor.lorica.lames")

    # Head: Spherical `forged_skull_bowl` brass-and-quartz visor helm (`covers_hair=True, covers_face=True`, clear piezo eye-line!)
    w_helm = pf.forged_galea(
        f"{px}_warden_helm", bowl_paint=p_basalt_lam, trim_paint=p_brass,
        visor_style="siege_slit", visor_paint=p_carbide, neck_guard=True, brow_f=0.62, f_low=-0.09,
    )
    w_helm[0].custom_pbr_fn = pbr_contour_basalt_laminar("#25272c", "#d1a23d", inlay_hex="#38ecff", lames=5)
    # Upgrade the ocular sight-slits (`_eyeslit_`) to glowing cyan piezo-quartz visor lenses on exact eye-line!
    for wh_p in w_helm:
        if "eyeslit" in str(getattr(wh_p, "name", "")):
            wh_p.paint = P("geo_piezo_cyan", 0.02, fabric="glass.moonglass.leaded")
            wh_p.pbr = {"emissive": "#38ecff", "emissive_energy": 2.6}
    items.append(compile_geo_piece(f"{px}_warden_visor_helm", "Battle-Warden Spherical Brass & Piezo-Quartz Visor Helm", "head",
                                   w_helm, covers_hair=True, covers_face=True, role="military"))

    # Torso: Sculpted `plate_forge.forged_cuirass` contour-basalt & brushed Starfish carbide laminar cuirass!
    cuir_w6, ov_fn_w6 = pf.forged_cuirass(f"{px}_warden", p_basalt_lam, trim_paint=p_brass, style="segmentata", plackart=True)
    cuir_w6.custom_pbr_fn = pbr_contour_basalt_laminar("#25272c", "#d1a23d", inlay_hex="#38ecff", lames=7)
    slv_w6 = geo_sleeves(f"{px}_warden", "wrist", P("geo_earth_canvas", 0.05, fabric="cloth.canvas.oiled"))
    lib.pre_expand_trunk_for_sleeves(cuir_w6, slv_w6)
    ov_w6 = ov_fn_w6(cuir_w6)
    gor_w6 = pf.forged_gorget(f"{px}_warden_gor", p_carbide, p_brass, [cuir_w6])
    pld_w6 = pf.forged_pauldrons(f"{px}_warden_pld", p_carbide, p_brass, lames=4, haute_piece=True, besagew=True)
    belt_w6 = proud_belt_and_pouches(f"{px}_warden_belt", core.WAIST - 0.042, core.WAIST + 0.032, p_earth_leather, [cuir_w6] + ov_w6)
    items.append(compile_geo_piece(f"{px}_warden_basalt_cuirass", "Contour-Basalt & Brushed Starfish-Carbide Laminar Cuirass", "torso",
                                   [cuir_w6, slv_w6, ov_w6, gor_w6, pld_w6, belt_w6], role="military"))

    items.append(compile_geo_piece(f"{px}_warden_gauntlets", "Battle-Warden Starfish-Carbide & Brass Gauntlets", "gloves",
                                   geo_glove_pair(f"{px}_wrd_glv", p_carbide, cuff_p=p_brass, f0=0.35), role="military"))

    legs_w6 = geo_trousers(f"{px}_wrd_legs", P("geo_earth_canvas", 0.05, fabric="cloth.canvas.oiled"), cuff=0.78)
    tas_w6 = thigh_laminar_tassets(f"{px}_wrd", legs_w6, p_basalt_lam, custom_fn=pbr_contour_basalt_laminar("#25272c", "#d1a23d", inlay_hex="#38ecff", lames=4))
    items.append(compile_geo_piece(f"{px}_warden_tasset_legs", "Oiled Canvas Breeches & Contour-Basalt Laminar Tassets", "legs",
                                   legs_w6 + tas_w6, legged=True, role="military"))

    bt_w6 = pf.forged_greaves_and_sabatons(f"{px}_wrd_feet", p_carbide, p_brass, P("geo_blowout_leather", 0.05, fabric="leather.cuir_bouilli"), poleyn=True)
    items.append(compile_geo_piece(f"{px}_warden_greave_boots", "Starfish-Carbide & Brass Greave-Sabatons", "feet", bt_w6, role="military"))

    pad_w6, ps_w6 = geo_dorsal_pad(f"{px}_wrd_pack", p_earth_leather, z_center=core.CHEST - 0.01, size=(0.20, 0.23), host_torso=[cuir_w6, gor_w6])
    cap_chassis = blob(f"{px}_wrd_cap_box", ps_w6 + np.array([0.0, 0.008, 0.0]), (0.19, 0.072, 0.21), p_brass, n=14, rows=6, out=BACK_DIR, rigid_joint="Spine2")
    coil_tubes: List[Part] = []
    for sd_w, tg_w in ((-1.0, "R"), (1.0, "L")):
        ct_p = legacy_geo.crystal_vial(f"{px}_wrd_coil_{tg_w}", ps_w6 + np.array([sd_w * 0.062, 0.026, 0.01]), 0.032, 0.20, "geo_piezo_cyan", "geo_brass_flame", joint="Spine2")
        ct_p.pbr = {"emissive": "#38ecff", "emissive_energy": 2.6}
        coil_tubes.append(ct_p)
    items.append(compile_geo_piece(f"{px}_warden_capacitor_pack", "Battle-Warden Dorsal Piezo-Capacitor Coil Pack", "back",
                                   mark_dorsal(list(pad_w6) + [cap_chassis] + coil_tubes), role="military"))

    wrd_out: Dict[str, Any] = {
        "type": "geomancer",
        "label": "Geomancer Armored Battle-Warden",
        "head": f"{px}_warden_visor_helm",
        "torso": f"{px}_warden_basalt_cuirass",
        "gloves": f"{px}_warden_gauntlets",
        "legs": f"{px}_warden_tasset_legs",
        "feet": f"{px}_warden_greave_boots",
        "back": f"{px}_warden_capacitor_pack",
        "hold": {"R": "geo_piezo_arc_lance", "L": "msh_geo_astrolabe_shield"},
    }
    if s == "m":
        wrd_out["beard"] = None
    outfits["geo_armored_battle_warden"] = wrd_out

    return items, outfits


# ===========================================================================================================
# 7. THE 3 NAMED GEOMANCER HEROES & RECRUITABLE ZERO-IRON PC (`ghr_m_*` / `ghr_f_*`, `share: 0.0`)
# ===========================================================================================================

def build_3_named_heroes_for_sex(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """Build all 3 Named Geomancer Heroes / Recruitable PC for sex `s` ('m' or 'f') with `ghr_{s}_*` prefix."""
    import importlib
    legacy_geo = importlib.import_module("garments.cultures.build_geomancers")

    items: List[Dict[str, Any]] = []
    hero_outfits: Dict[str, Dict[str, Any]] = {}
    px = f"ghr_{s}"
    a_h, b_h, up_h, bk_h, left_h, _fn, f_eyes_ex, _fb, _fc, _xe = head_landmarks_exact()

    p_brass_hi = P("geo_brass_bright", 0.02, [B("bottom", 0.0, 0.05, "solid", "geo_brass_flame")], fabric="metal.brass")
    p_brass = P("geo_brass_flame", 0.02, fabric="metal.brass")
    p_carbide = P("geo_starfish_carbide", 0.03, [B("bottom", 0.0, 0.06, "solid", "geo_brass_bright")], fabric="metal.steel.brushed")
    p_oil_silk = P("geo_oil_silk_blk", 0.03, [B("bottom", 0.0, 0.06, "solid", "geo_brass_bright")], fabric="cloth.silk.shot")
    p_earth_leather = P("geo_blowout_leather", 0.05, [B("top", 0.0, 0.03, "solid", "geo_brass_flame")], fabric="leather.cuir_bouilli")
    p_soot_sole = P("geo_basalt_dark", 0.05, fabric="leather.foundry.pigskin")

    # -------------------------------------------------------------------------------------------------------
    # HERO 1: `hero_locus_arch_rector`
    # Arch-Rector of the Starfish Dome · Technate Supreme Master at `GH-01 Locus`
    # Black-and-brass oil-silk magisterial longcoat w/ articulated `Starfish` tungsten-carbide gorget & pauldrons,
    # dorsal brass gnomon-and-seismograph pack; `R: msh_geo_tuning_fork_staff`, `L: geo_lodestone_luopan`
    # -------------------------------------------------------------------------------------------------------
    # Head: Black oil-silk velvet miter-skullcap + Starfish Dome 5-ray brass-and-carbide halo circlet (`covers_hair=True`)
    rec_bowl = pf.forged_skull_bowl(f"{px}_rector_velvet_bowl", p_oil_silk, f_brow=0.64, f_low=-0.09, ease=0.0185, rows=15, n=40)
    rec_bowl.paint = p_oil_silk
    rec_circ = crown_band(f"{px}_rector_circlet", p_brass_hi, f0=0.63, f1=0.78, ease=0.023, flare=0.008, rows=5, n=40)
    rec_circ.rigid_joint = "Head"
    rec_circ.pbr = {"pattern": "geomancers/circuit-strata-trim", "pat_albedo_mix": 0.35}
    star_rays_h: List[Part] = []
    c_halo, n_halo = lib.anchor_on_part([rec_circ], a_h + (b_h - a_h) * 0.72 - bk_h * 0.13, sink=0.002)
    for idx_ry, ang_ry in enumerate((-0.68, -0.34, 0.0, 0.34, 0.68)):
        p_root_r, _ = lib.anchor_on_part([rec_circ], c_halo + left_h * (0.042 * math.sin(ang_ry)), sink=0.002)
        d_ray = up_h * math.cos(ang_ry) + left_h * math.sin(ang_ry) - bk_h * 0.10
        d_ray /= max(float(np.linalg.norm(d_ray)), 1e-6)
        r_len = 0.082 if idx_ry == 2 else (0.068 if idx_ry in (1, 3) else 0.054)
        sp_r = horn(f"{px}_rector_starray_{idx_ry}", [p_root_r, p_root_r + d_ray * r_len],
                    0.012, 0.003, p_brass_hi if idx_ry % 2 == 0 else p_carbide, n=8, rows=4, rigid_joint="Head")
        sp_r.no_conform = True
        star_rays_h.append(sp_r)
    opal_brow = rosette(f"{px}_rector_opal_eye", c_halo + n_halo * 0.005, n_halo, left_h, 0.022,
                        P("geo_opal_glow", 0.02, fabric="stone.ammolite.opalshell"), n=12, thick=0.009, rigid_joint="Head")
    opal_brow.pbr = {"emissive": "#7ef5ff", "emissive_energy": 2.4}
    opal_brow.no_conform = True
    items.append(compile_geo_piece(f"{px}_rector_gnomon_crown", "Arch-Rector Starfish Dome Halo-Circlet & Oil-Silk Cap", "head",
                                   [rec_bowl, rec_circ, opal_brow] + star_rays_h, covers_hair=True, role="important_npc"))

    # Torso: Black-and-brass oil-silk magisterial longcoat + articulated Starfish tungsten-carbide gorget & pauldrons!
    tr_h1 = torso_tube(f"{px}_rector_coat", core.TOP - 0.004, core.KNEE - 0.065, 0.025, p_oil_silk,
                       n=46, rows=24, hang_from=core.WAIST - 0.02, flare=0.14)
    tr_h1.custom_pbr_fn = pbr_oiled_earth_canvas("#15171e", "#e6be5a", stencil_text="GEOMECH.", rough_base=0.34)
    slv_h1 = geo_sleeves(f"{px}_rector", "wrist", p_oil_silk)
    lib.pre_expand_trunk_for_sleeves(tr_h1, slv_h1)

    gor_h1 = pf.forged_gorget(f"{px}_rector_gorget", p_carbide, p_brass_hi, [tr_h1], width=0.120, drop=0.092, v_point=True)
    pld_h1 = pf.forged_pauldrons(f"{px}_rector_pld", p_carbide, p_brass_hi, lames=4, haute_piece=True, besagew=True)
    sash_h1 = proud_sash(f"{px}_rector_stole", p_brass_hi, [tr_h1], width=0.052)
    sash_h1.pbr = {"pattern": "geomancers/circuit-strata-trim", "pat_albedo_mix": 0.42}
    belt_h1 = proud_belt_and_pouches(f"{px}_rector_belt", core.WAIST - 0.038, core.WAIST + 0.038, p_brass_hi, [tr_h1, sash_h1])
    star_med = rosette(f"{px}_rector_star_med", chest_front(core.CHEST + 0.015, 0.024), FRONT, np.array([1.0, 0.0, 0.0]),
                       0.038, p_brass_hi, n=16, thick=0.011, rigid_joint="Spine2")
    star_med.custom_pbr_fn = pbr_brass_flame_astrolabe("#e6be5a", "#4c545f")
    legacy_geo._conform_front_ornament(star_med, [tr_h1], clearance=0.0055)

    items.append(compile_geo_piece(f"{px}_rector_starfish_longcoat", "Arch-Rector Black Oil-Silk Longcoat & Starfish Carbide Gorget", "torso",
                                   [tr_h1, slv_h1, gor_h1, pld_h1, sash_h1, belt_h1, star_med], role="important_npc"))
    items.append(compile_geo_piece(f"{px}_rector_carbide_cuffs", "Arch-Rector Starfish-Carbide & Gilt-Brass Gauntlets", "gloves",
                                   geo_glove_pair(f"{px}_rec_glv", p_oil_silk, cuff_p=p_carbide, f0=0.38), role="important_npc"))
    items.append(compile_geo_piece(f"{px}_rector_trousers", "Arch-Rector Black Oil-Silk Magisterial Breeches", "legs",
                                   geo_trousers(f"{px}_rec_legs", p_oil_silk, cuff=0.78), legged=True, role="important_npc"))
    items.append(compile_geo_piece(f"{px}_rector_boots", "Arch-Rector Brass-Greaved Magisterial Boots", "feet",
                                   geo_boots(f"{px}_rec_boots", p_soot_sole, P("geo_oil_silk_blk", 0.03, [B("top", 0.0, 0.08, "solid", "geo_brass_bright")], fabric="leather.polished"), top=0.50), role="important_npc"))

    # Dorsal Brass Gnomon-and-Seismograph Pack
    pad_h1, ps_h1 = geo_dorsal_pad(f"{px}_rec_pack", p_earth_leather, z_center=core.CHEST, size=(0.20, 0.22), host_torso=[tr_h1, gor_h1])
    seis_drum = rosette(f"{px}_seismo_drum", ps_h1 + np.array([0.0, 0.028, -0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                        0.118, p_brass_hi, n=20, thick=0.068, rigid_joint="Spine2")
    seis_drum.custom_pbr_fn = pbr_brass_flame_astrolabe("#e6be5a", "#784e26")
    gnomon_spire = horn(f"{px}_gnomon_spire", [ps_h1 + np.array([0.0, 0.020, 0.05]), ps_h1 + np.array([0.0, 0.042, 0.22])],
                        0.022, 0.004, p_brass_hi, n=10, rows=5, rigid_joint="Spine2")
    gnomon_ring = rosette(f"{px}_gnomon_halo", ps_h1 + np.array([0.0, 0.034, 0.14]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                          0.065, p_carbide, n=16, thick=0.012, rigid_joint="Spine2")
    items.append(compile_geo_piece(f"{px}_rector_seismograph_pack", "Arch-Rector Dorsal Brass Gnomon & Seismograph Pack", "back",
                                   mark_dorsal(list(pad_h1) + [seis_drum, gnomon_spire, gnomon_ring]), role="important_npc"))

    rec_out: Dict[str, Any] = {
        "type": "important_npc",
        "char_type": "important_npc",
        "role": "important_npc",
        "primary_sex": "male",
        "label": "Arch-Rector of the Starfish Dome (GH-01 Locus)",
        "head": f"{px}_rector_gnomon_crown",
        "torso": f"{px}_rector_starfish_longcoat",
        "gloves": f"{px}_rector_carbide_cuffs",
        "legs": f"{px}_rector_trousers",
        "feet": f"{px}_rector_boots",
        "back": f"{px}_rector_seismograph_pack",
        "hold": {"R": "msh_geo_tuning_fork_staff", "L": "geo_lodestone_luopan"},
        "ancestry": {"asian": 0.45, "caucasian": 0.35, "african": 0.20},
        "skin": ["#b58b6c"],
        "hair_colors": ["#2e2824"],
        "eye_colors": ["#3c6e8c"],
        "morph": {"age": 0.62, "muscle": 0.52, "weight": 0.38, "proportion": 0.54},
    }
    if s == "m":
        rec_out["beard"] = "beard_s4_05_wavy_wedge"
    hero_outfits["hero_locus_arch_rector"] = rec_out

    # -------------------------------------------------------------------------------------------------------
    # HERO 2: `hero_shell_northern_syndic`
    # Master of the Northern Seat · Secondary HQ Ruler at `GH-10 Shell`
    # Tropical `1.87 atm` oiled-linen & brass-scale half-cuirass, sulfur-filter gorget;
    # Hold -> `R: geo_starfish_pipe_wrench`, `L: geo_damped_safety_lamp`
    # -------------------------------------------------------------------------------------------------------
    p_trop_linen = P("geo_tropical_linen", 0.05, [B("bottom", 0.0, 0.06, "solid", "geo_ochre_strata")], fabric="cloth.linen.sea")
    p_brass_scale = P("geo_brass_flame", 0.03, [B("bottom", 0.0, 0.08, "solid", "geo_terracotta")], fabric="armor.scale.squamata")

    # Head: Ventilated tropical 1.87-atm brass & oiled-linen helmet w/ flip-up jade barometric goggles (`covers_hair=True`)
    syn_helm = pf.forged_galea(
        f"{px}_syndic_helm", bowl_paint=p_trop_linen, trim_paint=p_brass,
        cheek_guards=False, neck_guard=True, brow_peak=True, brim_w=0.055, brow_f=0.63, f_low=-0.09,
        goggles_lens_paint=P("geo_jade_bright", 0.02, fabric="glass.moonglass.leaded"),
    )
    syn_helm[0].paint = p_trop_linen
    items.append(compile_geo_piece(f"{px}_syndic_tropical_helm", "Shell Northern Syndic 1.87-Atm Ventilated Brass-Linen Helm", "head",
                                   syn_helm, covers_hair=True, role="important_npc"))

    # Torso: Tropical `1.87 atm` oiled-linen & burnished brass-scale half-cuirass + sulfur-filter gorget!
    cuir_h2, ov_fn_h2 = pf.forged_cuirass(f"{px}_syndic", p_brass_scale, trim_paint=p_brass_hi, style="lamellar", plackart=False)
    slv_h2 = geo_sleeves(f"{px}_syndic", "elbow", p_trop_linen, rows=9)
    lib.pre_expand_trunk_for_sleeves(cuir_h2, slv_h2)
    ov_h2 = ov_fn_h2(cuir_h2)

    # Sulfur-filter gorget (`role='band'`) with twin perforated brass & charcoal sulfur-filter canisters at clavicles!
    gor_h2 = pf.forged_gorget(f"{px}_syndic_sulfur_gor", p_brass, p_brass_hi, [cuir_h2], width=0.118, drop=0.088)
    sulfur_cans: List[Part] = []
    for sd_s, tg_s in ((-1.0, "R"), (1.0, "L")):
        c_clv = chest_front(core.TOP - 0.036, 0.024, x=sd_s * 0.056)
        can_p = rosette(f"{px}_sulfur_filter_{tg_s}", c_clv, FRONT + np.array([sd_s * 0.25, 0.0, 0.20]), np.array([1.0, 0.0, 0.0]),
                        0.025, p_brass_hi, n=12, thick=0.018, rigid_joint="Spine2")
        can_p.custom_pbr_fn = pbr_brass_flame_astrolabe("#d1a23d", "#3b2a1c")
        legacy_geo._conform_front_ornament(can_p, [cuir_h2], clearance=0.005)
        sulfur_cans.append(can_p)

    pld_h2 = pf.forged_pauldrons(f"{px}_syndic_pld", p_brass_scale, p_brass_hi, lames=2, haute_piece=False)
    belt_h2 = proud_belt_and_pouches(f"{px}_syndic_belt", core.WAIST - 0.042, core.WAIST + 0.034, p_earth_leather, [cuir_h2] + ov_h2, pouch_p=p_trop_linen)
    items.append(compile_geo_piece(f"{px}_syndic_scale_cuirass", "Shell Syndic 1.87-Atm Oiled-Linen & Brass-Scale Half-Cuirass", "torso",
                                   [cuir_h2, slv_h2, ov_h2, gor_h2, sulfur_cans, pld_h2, belt_h2], role="important_npc"))

    items.append(compile_geo_piece(f"{px}_syndic_bracers", "Shell Syndic Brass-Scale & Oiled-Leather Bracer Gloves", "gloves",
                                   geo_glove_pair(f"{px}_syn_glv", p_earth_leather, cuff_p=p_brass_scale, f0=0.38), role="important_npc"))

    legs_h2 = geo_trousers(f"{px}_syn_legs", p_trop_linen, cuff=0.76, bag=0.012)
    for lp2 in legs_h2:
        lp2.custom_pbr_fn = pbr_oiled_earth_canvas("#cfc3a8", "#d1a23d", stencil_text="GEOMECH.", rough_base=0.72)
    tas_h2 = thigh_laminar_tassets(f"{px}_syn", legs_h2, p_brass_scale)
    items.append(compile_geo_piece(f"{px}_syndic_kilt_breeches", "Tropical Oiled-Linen Breeches & Brass-Scale Tassets", "legs",
                                   legs_h2 + tas_h2, legged=True, role="important_npc"))
    items.append(compile_geo_piece(f"{px}_syndic_boots", "Shell Syndic Brass-Buckled Tropical Derrick Boots", "feet",
                                   geo_boots(f"{px}_syn_boots", p_soot_sole, p_earth_leather, top=0.46), role="important_npc"))

    pad_h2, ps_h2 = geo_dorsal_pad(f"{px}_syn_pack", p_earth_leather, z_center=core.CHEST - 0.01, size=(0.19, 0.21), host_torso=[cuir_h2, gor_h2])
    cond_l = legacy_geo.crystal_vial(f"{px}_syn_cond_L", ps_h2 + np.array([0.054, 0.024, 0.0]), 0.028, 0.19, "geo_copper_siphon", "geo_brass_flame", joint="Spine2")
    cond_l.paint = P("geo_copper_siphon", 0.03, [B("top", 0.0, 0.15, "solid", "geo_brass_flame")], fabric="metal.bronze")
    cond_r = legacy_geo.crystal_vial(f"{px}_syn_cond_R", ps_h2 + np.array([-0.054, 0.024, 0.0]), 0.028, 0.19, "geo_amber_flame", "geo_brass_flame", joint="Spine2")
    cond_r.pbr = {"emissive": "#ffaa2b", "emissive_energy": 2.2}
    items.append(compile_geo_piece(f"{px}_syndic_barometer_pack", "Shell Syndic 1.87-Atm Copper Sulfur-Condenser Pack", "back",
                                   mark_dorsal(list(pad_h2) + [cond_l, cond_r]), role="important_npc"))

    hero_outfits["hero_shell_northern_syndic"] = {
        "type": "important_npc",
        "char_type": "important_npc",
        "role": "important_npc",
        "primary_sex": "female",
        "label": "Master of the Northern Seat · Shell Syndic (GH-10 Shell)",
        "head": f"{px}_syndic_tropical_helm",
        "torso": f"{px}_syndic_scale_cuirass",
        "gloves": f"{px}_syndic_bracers",
        "legs": f"{px}_syndic_kilt_breeches",
        "feet": f"{px}_syndic_boots",
        "back": f"{px}_syndic_barometer_pack",
        "hold": {"R": "geo_starfish_pipe_wrench", "L": "geo_damped_safety_lamp"},
        "ancestry": {"african": 0.42, "asian": 0.34, "caucasian": 0.24},
        "skin": ["#8d6548"],
        "hair_colors": ["#1c1613"],
        "eye_colors": ["#4a7c59"],
        "morph": {"age": 0.44, "muscle": 0.68, "weight": 0.46, "proportion": 0.55},
    }

    # -------------------------------------------------------------------------------------------------------
    # HERO 3 (PC): `pc_compass_lithomancer` (STRICTLY `0.00` FERROUS IRON/STEEL!)
    # Recruitable Zero-Iron Battle-Geomancer PC:
    # 100% non-ferrous burnished tin-bronze & spinach-nephrite laminar harness over indigo-and-earth surveyor coat,
    # specular iridescent `ironcladbeetle` magnetite-elytra inlay pauldron, dorsal lodestone-toroid resonance ring;
    # Hold -> `R: geo_compass_bronze_pick`, `L: geo_lodestone_luopan`
    # -------------------------------------------------------------------------------------------------------
    p_tin_bronze = P("geo_tin_bronze", 0.03, [B("bottom", 0.0, 0.06, "solid", "geo_bronze_dark")], fabric="metal.bronze")
    p_neph_lam = P("geo_spinach_nephrite", 0.03, [B("bottom", 0.0, 0.08, "solid", "geo_tin_bronze")], fabric="armor.lamellar.bronze")
    p_elytra = P("geo_elytra_emerald", 0.02, [B("bottom", 0.0, 0.08, "solid", "geo_tin_bronze")], fabric="shell.nacre")
    p_indigo_coat = P("geo_indigo_survey", 0.05, [B("bottom", 0.0, 0.08, "solid", "geo_earth_canvas")], fabric="cloth.canvas.oiled")
    p_cork_leather = P("geo_cork_oak", 0.05, [B("top", 0.0, 0.04, "solid", "geo_tin_bronze")], fabric="leather.buckskin")

    # Head: Open-hair (`covers_hair=False, covers_face=False`) non-ferrous tin-bronze & spinach-nephrite circlet + flip-up nephrite goggles!
    pc_circ = crown_band(f"{px}_litho_circlet", p_tin_bronze, f0=0.52, f1=0.68, ease=0.0075, flare=0.002, rows=5, n=38)
    pc_circ.rigid_joint = "Head"
    pc_circ.custom_pbr_fn = pbr_spinach_nephrite_bronze("#1f5935", "#b87d42", lames=2)
    pc_gogs: List[Part] = []
    for sd_p, tg_p in ((-1.0, "R"), (1.0, "L")):
        g_cups = legacy_geo.goggle_eye_cup(
            f"{px}_litho_gog_{tg_p}", sd_p * 0.036, f_eye=0.64, r_cup=0.024, depth=0.017,
            bezel_paint=p_tin_bronze, lens_paint=P("geo_jade_bright", 0.02, fabric="glass.moonglass.leaded"), host_part=pc_circ,
        )
        g_cups[1].pbr = {"emissive": "#38f09e", "emissive_energy": 1.6}
        pc_gogs.extend(g_cups)
    items.append(compile_geo_piece(f"{px}_litho_circlet_goggles", "Compass Lithomancer Zero-Iron Nephrite Circlet & Goggles", "head",
                                   [pc_circ] + pc_gogs, covers_hair=False, covers_face=False, zero_iron=True, role="pc"))

    # Torso: Indigo-and-earth surveyor coat + burnished tin-bronze & spinach-nephrite laminar harness +
    # asymmetric Left (`+X`) specular iridescent `ironcladbeetle` magnetite-elytra inlay pauldron (`0` iron!)
    tr_h3 = torso_tube(f"{px}_litho_coat", core.TOP - 0.004, core.KNEE - 0.062, 0.025, p_indigo_coat,
                       n=46, rows=24, hang_from=core.WAIST - 0.02, flare=0.13)
    tr_h3.custom_pbr_fn = pbr_oiled_earth_canvas("#1d2b46", "#b87d42", stencil_text="GEOMECH.", rough_base=0.72, zero_iron=True)
    slv_h3 = geo_sleeves(f"{px}_litho", "wrist", P("geo_earth_canvas", 0.05, [B("bottom", 0.0, 0.22, "solid", "geo_indigo_survey")], fabric="cloth.canvas.oiled"))
    lib.pre_expand_trunk_for_sleeves(tr_h3, slv_h3)

    # Sculpted 3D non-ferrous tin-bronze & spinach-nephrite laminar chest harness (`solidify_plate_grid` over upper trunk!)
    surf_h3 = lib.dense_surface_pts([tr_h3])
    R_hr, C_hr = 8, 24
    Q_hr = np.zeros((R_hr, C_hr, 3), dtype=np.float64)
    z_hr_hi, z_hr_lo = core.TOP - 0.028, core.WAIST + 0.020
    for ri in range(R_hr):
        vr = ri / float(R_hr - 1)
        pz = z_hr_hi * (1.0 - vr) + z_hr_lo * vr
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = np.abs(surf_h3[:, 2] - pz) <= 0.024
        tv = surf_h3[zm] if zm.any() else surf_h3
        tv_d = tv[:, :2] - c2[None, :]
        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
        for cj, aj in enumerate(np.linspace(0.58 * math.pi, 1.42 * math.pi, C_hr)):
            u_xy = np.array([math.sin(aj), math.cos(aj)])
            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
            r_h = float(tv_r[sec].max()) if sec.any() else 0.145
            Q_hr[ri, cj] = [c2[0] + u_xy[0] * (r_h + 0.0102), c2[1] + u_xy[1] * (r_h + 0.0102), pz]
    harness_h3 = pf.solidify_plate_grid(f"{px}_litho_nephrite_harness", Q_hr, p_neph_lam,
                                        ref_origin=spine_at(core.CHEST), thick=0.0042, rim_lip=0.0018, role="band", no_conform=True)
    harness_h3.custom_pbr_fn = pbr_spinach_nephrite_bronze("#1e5935", "#b87d42", lames=6)

    gor_h3 = pf.forged_gorget(f"{px}_litho_gorget", p_neph_lam, p_tin_bronze, [tr_h3, harness_h3], width=0.116, drop=0.085)
    gor_h3[1].custom_pbr_fn = pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=3)

    # Asymmetric Left (`+X`) Specular Iridescent `ironcladbeetle` Magnetite-Elytra Inlay Pauldron + Right Tin-Bronze Pauldron!
    pld_elytra_L = pf.forged_pauldrons(f"{px}_litho_elytra_L", p_elytra, p_tin_bronze, sides=(L,), lames=4, haute_piece=True)
    for ep in pld_elytra_L:
        ep.custom_pbr_fn = pbr_ironclad_beetle_elytra("#b87d42")
    pld_bronze_R = pf.forged_pauldrons(f"{px}_litho_bronze_R", p_neph_lam, p_tin_bronze, sides=(R,), lames=3, haute_piece=False)
    for bp_r in pld_bronze_R:
        bp_r.custom_pbr_fn = pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=4)

    belt_h3 = proud_belt_and_pouches(f"{px}_litho_belt", core.WAIST - 0.038, core.WAIST + 0.036, p_cork_leather, [tr_h3, harness_h3], pouch_p=p_cork_leather)
    items.append(compile_geo_piece(
        f"{px}_litho_elytra_coat",
        "Zero-Iron Tin-Bronze & Nephrite Harness Coat w/ Iridescent Ironclad-Beetle Elytra Pauldron",
        "torso", [tr_h3, slv_h3, harness_h3, gor_h3, pld_elytra_L, pld_bronze_R, belt_h3],
        zero_iron=True, role="pc",
    ))

    glv_h3 = geo_glove_pair(f"{px}_litho_glv", p_cork_leather, cuff_p=p_neph_lam, f0=0.38)
    for gp3 in glv_h3:
        if "cuff" in str(getattr(gp3, "name", "")):
            gp3.custom_pbr_fn = pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=3)
    items.append(compile_geo_piece(f"{px}_litho_nephrite_vambraces", "Zero-Iron Tin-Bronze & Spinach-Nephrite Vambrace Gloves", "gloves",
                                   glv_h3, zero_iron=True, role="pc"))

    legs_h3 = geo_trousers(f"{px}_litho_legs", P("geo_earth_canvas", 0.05, fabric="cloth.canvas.oiled"), cuff=0.76)
    tas_h3 = thigh_laminar_tassets(f"{px}_litho", legs_h3, p_neph_lam, custom_fn=pbr_spinach_nephrite_bronze("#215936", "#b87d42", lames=4))
    items.append(compile_geo_piece(f"{px}_litho_trousers", "Surveyor Earth Breeches & Nephrite-Bronze Tassets", "legs",
                                   legs_h3 + tas_h3, legged=True, zero_iron=True, role="pc"))
    items.append(compile_geo_piece(f"{px}_litho_boots", "Zero-Iron Tin-Bronze & Nephrite Trail Boots", "feet",
                                   geo_boots(f"{px}_litho_boots_g", P("geo_cork_oak", 0.06, fabric="leather.buckskin"),
                                             P("geo_cork_oak", 0.05, [B("top", 0.0, 0.08, "solid", "geo_spinach_nephrite"), B("bottom", 0.0, 0.06, "solid", "geo_tin_bronze")], fabric="leather.cuir_bouilli"), top=0.48),
                                   zero_iron=True, role="pc"))

    # Dorsal Lodestone-Toroid Resonance Ring (`r = 0.175 m` octagonal natural lodestone + copper/tin-bronze coils + 4 nephrite glow nodes!)
    pad_h3, ps_h3 = geo_dorsal_pad(f"{px}_litho_pack", p_cork_leather, z_center=core.CHEST + 0.01, size=(0.19, 0.21), host_torso=[tr_h3, gor_h3])
    toroid_pts = [
        ps_h3 + np.array([0.172 * math.cos(ang_t), 0.022, 0.01 + 0.172 * math.sin(ang_t)])
        for ang_t in np.linspace(0.0, 2.0 * math.pi, 17)
    ]
    toroid_ring = horn(f"{px}_lodestone_toroid", toroid_pts, 0.026, 0.026,
                       P("geo_lodestone_blk", 0.03, [B("top", 0.0, 0.80, "stripes", "geo_tin_bronze", "geo_lodestone_blk", 0.04)], fabric="metal.bronze"),
                       n=10, rows=17, rigid_joint="Spine2")
    toroid_hub = rosette(f"{px}_toroid_hub", ps_h3 + np.array([0.0, 0.012, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         0.056, p_tin_bronze, n=8, thick=0.032, rigid_joint="Spine2")
    toroid_spokes: List[Part] = []
    for k_sp, ang_sp in enumerate((0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi)):
        p_out_t = ps_h3 + np.array([0.172 * math.cos(ang_sp), 0.022, 0.01 + 0.172 * math.sin(ang_sp)])
        sp_bar = lib.capped_tube(f"{px}_toroid_spoke_{k_sp}", [ps_h3 + np.array([0.0, 0.016, 0.01]), p_out_t], 0.011, 0.011, p_tin_bronze, n=8, rigid_joint="Spine2")
        nd_gem = rosette(f"{px}_toroid_node_{k_sp}", p_out_t + np.array([0.0, 0.016, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         0.024, P("geo_jade_bright", 0.02, fabric="glass.moonglass.leaded"), n=8, thick=0.014, rigid_joint="Spine2")
        nd_gem.pbr = {"emissive": "#38f5a8", "emissive_energy": 2.4}
        toroid_spokes.extend([sp_bar, nd_gem])
    items.append(compile_geo_piece(f"{px}_litho_toroid_ring", "Dorsal Non-Ferrous Lodestone-Toroid Resonance Ring", "back",
                                   mark_dorsal(list(pad_h3) + [toroid_hub, toroid_ring] + toroid_spokes), zero_iron=True, role="pc"))

    hero_outfits["pc_compass_lithomancer"] = {
        "type": "pc",
        "char_type": "pc",
        "role": "pc",
        "primary_sex": "female",
        "label": "Compass Hills Zero-Iron Battle-Geomancer (PC)",
        "head": f"{px}_litho_circlet_goggles",
        "torso": f"{px}_litho_elytra_coat",
        "gloves": f"{px}_litho_nephrite_vambraces",
        "legs": f"{px}_litho_trousers",
        "feet": f"{px}_litho_boots",
        "back": f"{px}_litho_toroid_ring",
        "hold": {"R": "geo_compass_bronze_pick", "L": "geo_lodestone_luopan"},
        "ancestry": {"asian": 0.52, "caucasian": 0.28, "african": 0.20},
        "skin": ["#c29a7c"],
        "hair": "braid01",
        "hair_colors": ["#1e1714"],
        "eye_colors": ["#347a56"],
        "morph": {"muscle": 0.64, "weight": 0.44, "proportion": 0.56, "age": 0.26},
    }

    return items, hero_outfits


# ===========================================================================================================
# 8. ASSEMBLE COMPLETE `geomancers` PEOPLE RECORD, SELF-VERIFICATION & ISOLATED MANIFEST WRITER
# ===========================================================================================================

NEW_OCCUPATIONAL_WEIGHTS: List[Tuple[str, float]] = [
    ("geo_initiate_core_clerk",     1.0),
    ("geo_locus_derrick_roughneck", 1.0),
    ("geo_rare_earth_chemist",      1.0),
    ("geo_abyss_lizard_outrider",   1.0),
    ("geo_compass_bronze_delver",   1.0),
    ("geo_armored_battle_warden",   1.0),
]

HERO_ZERO_TIERS: List[Tuple[str, str]] = [
    ("hero_locus_arch_rector",     "Arch-Rector of the Starfish Dome · Locus Supreme Master (GH-01)"),
    ("hero_shell_northern_syndic", "Master of the Northern Seat · Shell Syndic (GH-10)"),
    ("pc_compass_lithomancer",     "Compass Hills Zero-Iron Battle-Geomancer (Recruitable PC)"),
]


def build_complete_geomancers_people(
    legacy_m_slots: Dict[str, Dict[str, str]],
    legacy_f_slots: Dict[str, Dict[str, str]],
    new6_m_outfits: Dict[str, Dict[str, Any]],
    new6_f_outfits: Dict[str, Dict[str, Any]],
    hero_m_outfits: Dict[str, Dict[str, Any]],
    hero_f_outfits: Dict[str, Dict[str, Any]],
) -> Dict[str, Any]:
    """Build complete `geomancers` entry preserving `iziz_chapter_geomancer` (`gmi_*`), upgrading all 18 legacy tiers,
    adding 6 occupational tiers (`sum == 1.000000`), and placing all `0.0` heroes/PC strictly LAST!"""
    nat_peoples_path = GODOT_CHAR_DIR / "godot_native_peoples.json"
    base_peoples_path = GODOT_CHAR_DIR / "peoples.json"
    src_entry = None
    if nat_peoples_path.exists():
        nat_doc = json.loads(nat_peoples_path.read_text(encoding="utf-8"))
        src_entry = next((copy.deepcopy(p) for p in nat_doc.get("peoples", []) if p.get("id") == "geomancers"), None)
    if src_entry is None:
        base_doc = json.loads(base_peoples_path.read_text(encoding="utf-8"))
        src_entry = next(copy.deepcopy(p) for p in base_doc["peoples"] if p.get("id") == "geomancers")

    # 1. Upgrade all 18 legacy `geo_01..25` outfits to `gmn_m_*` / `gmn_f_*` + pure Geomancer hold props
    face_covered_legacy = {
        "geo_05_dune_chevalier",
        "geo_06_chime_oracle",
        "geo_08_calcified_nomad",
        "geo_09_amber_alchemist",
        "geo_14_lantern_mason",
    }
    for sex_key, slot_map in (("male", legacy_m_slots), ("female", legacy_f_slots)):
        sex_out = src_entry["outfits"][sex_key]
        for tid, s_dict in slot_map.items():
            cur = dict(sex_out.get(tid) or {})
            cur["type"] = "geomancer"
            cur["label"] = src_entry["tier_labels"].get(tid, tid)
            for sl in ("head", "torso", "back", "gloves", "legs", "feet"):
                cur.pop(sl, None)
            for sl, gid_val in s_dict.items():
                cur[sl] = gid_val
            cur["hold"] = copy.deepcopy(LEGACY_GEO_HOLD_UPGRADES[tid])
            if sex_key == "male" and tid in face_covered_legacy:
                cur["beard"] = None
            sex_out[tid] = cur

    # 2. Verify `iziz_chapter_geomancer` is preserved intact with exact `gmi_m_*` / `gmi_f_*` IDs!
    assert "iziz_chapter_geomancer" in src_entry["outfits"]["male"], "Missing iziz_chapter_geomancer in male outfits!"
    assert "iziz_chapter_geomancer" in src_entry["outfits"]["female"], "Missing iziz_chapter_geomancer in female outfits!"
    assert src_entry["outfits"]["male"]["iziz_chapter_geomancer"]["torso"] == "gmi_m_geomancer_cuirass"
    assert src_entry["outfits"]["female"]["iziz_chapter_geomancer"]["torso"] == "gmi_f_geomancer_cuirass"

    # 3. Normalize 18 legacy + 6 new = 24 positive-share tiers to exact `1.000000` (`Decimal` 6-place closure)
    pos_legacy = [[str(t), float(w)] for t, w in src_entry["tiers"] if float(w) > 0.0]
    zero_existing = [[str(t), 0.0] for t, w in src_entry["tiers"] if float(w) <= 0.0 and str(t) not in hero_m_outfits]

    new_share_total = 0.24
    old_sum = sum(w for _, w in pos_legacy)
    new_sum = sum(w for _, w in NEW_OCCUPATIONAL_WEIGHTS)
    raw_pos: List[Tuple[str, float]] = []
    for tid, w in pos_legacy:
        raw_pos.append((tid, (w / old_sum) * (1.0 - new_share_total)))
    for tid, w in NEW_OCCUPATIONAL_WEIGHTS:
        raw_pos.append((tid, (w / new_sum) * new_share_total))

    q6 = Decimal("0.000001")
    dec_shares = [Decimal(str(w)).quantize(q6, rounding=ROUND_HALF_UP) for _, w in raw_pos]
    diff = Decimal("1.000000") - sum(dec_shares)
    max_i = max(range(len(dec_shares)), key=lambda i: dec_shares[i])
    dec_shares[max_i] += diff
    assert sum(dec_shares) == Decimal("1.000000"), f"Positive shares != 1.000000 ({sum(dec_shares)})"

    final_pos = [[raw_pos[i][0], float(dec_shares[i])] for i in range(len(raw_pos))]
    final_zero = zero_existing + [[tid, 0.0] for tid, _ in HERO_ZERO_TIERS]
    src_entry["tiers"] = final_pos + final_zero

    # Update labels & outfits for the 6 new occupational tiers + 3 named heroes/PC
    t_labels = src_entry.setdefault("tier_labels", {})
    for tid, _ in NEW_OCCUPATIONAL_WEIGHTS:
        t_labels[tid] = new6_m_outfits[tid]["label"]
        src_entry["outfits"]["male"][tid] = new6_m_outfits[tid]
        src_entry["outfits"]["female"][tid] = new6_f_outfits[tid]
    for tid, lbl in HERO_ZERO_TIERS:
        t_labels[tid] = lbl
        src_entry["outfits"]["male"][tid] = hero_m_outfits[tid]
        src_entry["outfits"]["female"][tid] = hero_f_outfits[tid]

    assert len(src_entry.get("hair", [])) > 0, "hair hex array must never be empty!"
    src_entry["godot_native"] = True
    return src_entry


def run_strict_geomancers_audit(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    props_list: Sequence[Dict[str, Any]],
) -> None:
    """Comprehensive verification of prop dimensions, zero-iron laws, outfit integrity, bounds, and <350 KB avg size."""
    required_8_props = {
        "geo_lodestone_luopan":         ("L", "tool", "flat", 0.26),
        "geo_starfish_pipe_wrench":     ("R", "mace", "fist", 0.74),
        "geo_drill_core_tube":          ("L", "tool", "fist", 0.48),
        "geo_damped_safety_lamp":       ("L", "tool", "fist", 0.30),
        "geo_compass_bronze_pick":      ("R", "axe", "fist", 0.68),
        "geo_compass_nephrite_buckler": ("L", "shield", "fist", 0.52),
        "geo_piezo_arc_lance":          ("R", "spear", "fist", 1.85),
        "geo_naphtha_siphon_projector": ("R", "rifle", "trigger", 0.96),
    }
    by_pid = {p["id"]: p for p in props_list}
    assert set(by_pid.keys()) == set(required_8_props.keys()), f"Prop ID mismatch: {set(by_pid.keys())}"

    for pid, (exp_hand, exp_kind, exp_grip, exp_span) in required_8_props.items():
        pr = by_pid[pid]
        assert pr["hand"] == exp_hand and pr["kind"] == exp_kind and pr["grip"] == exp_grip, f"Bad metadata on {pid}: {pr}"
        p_glb = GODOT_CHAR_DIR / pr["glb"]
        assert p_glb.exists() and p_glb.stat().st_size > 4096, f"Missing/tiny prop GLB: {p_glb}"
        j, b = glbio.read_glb(p_glb.read_bytes())
        P_v = glbio.accessor(j, b, j["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
        assert np.isfinite(P_v).all(), f"NaN/Inf in prop {pid}!"
        ext = P_v.max(axis=0) - P_v.min(axis=0)
        max_ext = float(ext.max())
        assert abs(max_ext - exp_span) <= 0.045, f"Prop {pid} span={max_ext:.3f}m != expected {exp_span:.3f}m (ext={ext.round(3)})"
        if exp_grip == "trigger":
            # Rifle barrel MUST run along +Z, buttstock -Z!
            assert float(P_v[:, 2].max()) > 0.50 and float(P_v[:, 2].min()) < -0.30, f"Trigger rifle {pid} not +Z/-Z oriented!"
        if pid == "geo_damped_safety_lamp":
            assert pr.get("hang") == [0, 0, 1] and float(P_v[:, 2].max()) > 0.26, "Safety lamp must hang along +Z!"
        if pid == "geo_compass_nephrite_buckler":
            assert pr.get("low_turn") == 90 and float(P_v[:, 0].min()) < -0.09, "Buckler must face -X outward on LeftHand!"

    # Verify all props & outfits across all 28 tiers (including all 8 new props equipped on M & F!)
    props_all = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    nat_p_file = GODOT_CHAR_DIR / "godot_native_props.json"
    if nat_p_file.exists():
        for p in json.loads(nat_p_file.read_text(encoding="utf-8")).get("props", []):
            props_all[p["id"]] = p
    for p in props_list:
        props_all[p["id"]] = p

    nat_m_file = GODOT_CHAR_DIR / "mpfb_male" / "kit_godot_native.json"
    nat_f_file = GODOT_CHAR_DIR / "mpfb_female" / "kit_godot_native.json"
    slot_m = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    slot_f = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    if nat_m_file.exists():
        for it in json.loads(nat_m_file.read_text(encoding="utf-8")).get("items", []):
            slot_m[it["id"]] = it["slot"]
    if nat_f_file.exists():
        for it in json.loads(nat_f_file.read_text(encoding="utf-8")).get("items", []):
            slot_f[it["id"]] = it["slot"]
    for it in male_items:
        slot_m[it["id"]] = it["slot"]
    for it in female_items:
        slot_f[it["id"]] = it["slot"]

    forbidden_borrowed_prefixes = ("bdt_", "jj_", "hist_", "coy_", "bowl_", "cut_", "car_", "siphon_")
    eq_m, eq_f = set(), set()
    for sex_k, smap, eq_s in (("male", slot_m, eq_m), ("female", slot_f, eq_f)):
        for tid, _w in people_entry["tiers"]:
            o = people_entry["outfits"][sex_k][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                if gid is not None:
                    assert gid in smap and smap[gid] == sl, f"Invalid {sex_k}.{tid}.{sl} = {gid}"
                    if tid != "iziz_chapter_geomancer":
                        assert gid.startswith(("gmn_", "ghr_")), f"Non-isolated prefix on {sex_k}.{tid}.{sl}: {gid}"
            hold = o.get("hold") or {}
            for hk in ("R", "L"):
                pid = hold.get(hk)
                if pid is not None:
                    assert pid in props_all, f"Unknown prop {pid} on {sex_k}.{tid}.{hk}"
                    assert props_all[pid].get("hand") == hk, f"Hand mismatch on {sex_k}.{tid}.{hk}: {pid}"
                    assert not pid.startswith(forbidden_borrowed_prefixes) and pid != "brass_astrolabe", (
                        f"Borrowed foreign prop '{pid}' still on {sex_k}.{tid}!"
                    )
                    eq_s.add(pid)

    for req_pid in required_8_props:
        assert req_pid in eq_m and req_pid in eq_f, f"Required prop '{req_pid}' not equipped on both M & F!"

    # Verify every generated garment `.glb` has valid finite bounds and avg size < 350 KB
    tot_bytes = 0
    for it in list(male_items) + list(female_items):
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.exists() and gsh.exists(), f"Missing garment GLB or gshapes: {gp}"
        sz = gp.stat().st_size
        tot_bytes += sz
        j, b = glbio.read_glb(gp.read_bytes())
        P_g = glbio.accessor(j, b, j["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
        assert len(P_g) >= 24 and np.isfinite(P_g).all(), f"Invalid garment vertices in {it['id']}"

    avg_kb = tot_bytes / 1024.0 / max(1, len(male_items) + len(female_items))
    assert avg_kb < 350.0, f"Average garment size {avg_kb:.1f} KB exceeds 350 KB limit!"
    print(f"[AUDIT PASS] 28 M/F tiers verified, 8 1K props verified, zero-iron verified, avg_garment_kb = {avg_kb:.1f} KB (< 350 KB)!")


def _worker_run_geo_batch(job_kind: str, sex: str) -> Tuple[Any, Any]:
    with lib.cultural_motif_scope(GEO_HEX, GEO_PATTERNS), geo_pbr_hook():
        set_body("mpfb_male" if sex == "m" else "mpfb_female")
        if job_kind == "legacy":
            return build_upgraded_legacy_18_for_sex(sex)
        if job_kind == "new":
            return build_6_new_geomancer_tiers_for_sex(sex)
        if job_kind == "heroes":
            return build_3_named_heroes_for_sex(sex)
        raise ValueError(job_kind)


def main() -> None:
    from concurrent.futures import ProcessPoolExecutor
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(GEO_HEX, GEO_PATTERNS), geo_pbr_hook():
        print(">>> [1/4] Building 8 Godot-Native 1K PBR Geomancer & Compass Hills Hand Props...")
        props_list = build_all_geomancer_props()

    print(">>> [2/4] Building 262 M+F Geomancer Garments across 6 parallel worker processes...")
    jobs = [
        ("legacy", "m"), ("new", "m"), ("heroes", "m"),
        ("legacy", "f"), ("new", "f"), ("heroes", "f"),
    ]
    with ProcessPoolExecutor(max_workers=6) as ex:
        futs = [ex.submit(_worker_run_geo_batch, jk, sx) for jk, sx in jobs]
        (leg_m_items, leg_m_slots) = futs[0].result()
        (new_m_items, new_m_outfits) = futs[1].result()
        (hero_m_items, hero_m_outfits) = futs[2].result()
        (leg_f_items, leg_f_slots) = futs[3].result()
        (new_f_items, new_f_outfits) = futs[4].result()
        (hero_f_items, hero_f_outfits) = futs[5].result()

    male_items = leg_m_items + new_m_items + hero_m_items
    female_items = leg_f_items + new_f_items + hero_f_items

    print(">>> [4/4] Assembling `geomancers` people record, running strict audit & writing isolated manifest...")
    people_entry = build_complete_geomancers_people(
        leg_m_slots, leg_f_slots, new_m_outfits, new_f_outfits, hero_m_outfits, hero_f_outfits,
    )
    run_strict_geomancers_audit(people_entry, male_items, female_items, props_list)

    gnat.write_culture_manifest(
        culture_id="geomancers",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_geomancers_full",
    )


if __name__ == "__main__":
    main()
