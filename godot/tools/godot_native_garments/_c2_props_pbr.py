#!/usr/bin/env python3
"""Cluster 2 & Xanadu/Northern Corridors — 1K PBR Hooks, Script Engines & 38 Sculpted Hand Props
(`godot/tools/godot_native_garments/_c2_props_pbr.py`).

Owned by Wave W7 (`cluster2_corridors_native.py` -> `out/z_cluster2_corridors_manifest.json`).
Enforces:
  - `1.0 - u` UV text/script handedness on all MPFB cylindrical garment UVs
  - `1024x1024` JPEG Q95 Albedo + Normal and `512x512` 4:4:4 JPEG Q95 ORM (`R=AO, G=Roughness, B=Metallic`)
  - 100% `TEXCOORD_0`, `TEXCOORD_1`, and Lengyel `TANGENT` on every prop & garment primitive
  - Strict cultural taboos: `0` golden feathers on `coyote_men` / `coy_*`, snout-safe `Bite_Pos`/`Sip_Pos`
    (`>= 0.255 m` reach clearing `mod_head_coyote`), `0` salvage on urban `tabisti` (`hero_ahedman_of_liikofi`),
    `0` totems/formlines on `reedlake_*`, and `1,800–3,400` tris on all 7 sculpted quality rebuilds.
"""
from __future__ import annotations

from contextlib import contextmanager
import io
import json
import math
import os
import struct
import sys
import tempfile
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part  # noqa: E402


# ===========================================================================================================
# 1. UNIFIED CLUSTER 2 & CORRIDOR PALETTE & ON-DISK PATTERN BINDINGS
# ===========================================================================================================

C2_HEX: Dict[str, str] = {
    # --- Caravaneers, Two Horns & Xanadu Silk/Tea Corridor ---
    "c2_basalt":          "#26282e",
    "c2_charcoal":        "#32353d",
    "c2_slate":           "#464c56",
    "c2_saffron":         "#df9624",
    "c2_madder":          "#962422",
    "c2_crimson":         "#8e1c22",
    "c2_snowleopard":     "#dfd9ce",
    "c2_yak_brown":       "#4f3624",
    "c2_yak_dark":        "#2d1e14",
    "c2_oiled_saddle":    "#6e4728",
    "c2_alkali_oat":      "#cabba0",
    "c2_salt_lime":       "#e4dfd2",
    "c2_brucite_white":   "#eef3f4",
    "c2_halite_pink":     "#e2b4ad",
    "c2_halite_deep":     "#ba7d76",
    "c2_cyber_cyan":      "#30daf0",
    "c2_ancient_white":   "#e9eef3",
    "c2_steward_orange":  "#cc5d24",
    "c2_yuni_yellow":     "#e8b824",
    "c2_yuni_teal":       "#1e6b6e",
    "c2_geo_deepgreen":   "#253c33",
    "c2_geo_teal":        "#2b7a72",
    "c2_xan_lacquer":     "#6b131c",
    "c2_xan_plum":        "#3d1636",
    "c2_xan_turquoise":   "#1d8d92",
    "c2_xan_emerald":     "#1f7852",
    "c2_xan_gilt":        "#dfb248",
    "c2_tea_brick":       "#382216",
    # --- Dasri (Solta, Jabal & Mantis Bowl) ---
    "c2_juss_chalk":      "#e5ded0",
    "c2_ebad_indigo":     "#1c2b54",
    "c2_dragon_crimson":  "#9b1f1d",
    "c2_nahhas_copper":   "#bc6430",
    "c2_tinned_copper":   "#c9ced4",
    "c2_niello_silver":   "#cfd3d8",
    "c2_niello_black":    "#1c1d21",
    "c2_oryx_umber":      "#4c321e",
    "c2_smoke_buck":      "#9c6c3c",
    "c2_goat_black":      "#1b1918",
    "c2_oasis_turq":      "#1e8078",
    "c2_date_amber":      "#82401b",
    # --- East Abyss, Tabisti & Reed Lake ---
    "c2_alasho_indigo":   "#142352",
    "c2_liikofi_teal":    "#186458",
    "c2_zsolnay_eosin":   "#1d8a74",
    "c2_zsolnay_gold":    "#cf9e36",
    "c2_zsolnay_ruby":    "#8c1c38",
    "c2_tin_mirror":      "#d5dce3",
    "c2_ab_lacquer":      "#6e1018",
    "c2_sailcloth_ecru":  "#ddd3be",
    "c2_sailcloth_patch": "#b8ab92",
    "c2_container_rust":  "#8f3b22",
    "c2_container_teal":  "#275d6b",
    "c2_container_ochre": "#b5822b",
    "c2_totora_reed":     "#bfa055",
    "c2_totora_green":    "#6d7840",
    "c2_chakana_red":     "#8e2224",
    "c2_chakana_terra":   "#a84a2a",
    "c2_tin_bronze":      "#c98834",
    "c2_peat_umber":      "#2c2118",
    # --- Coyote Men (STRICTLY ZERO GOLDEN FEATHERS!) ---
    "c2_coy_purple":      "#4b1b4f",   # Tyrian/orchil megaron royal purple wool
    "c2_coy_orchid":      "#6e2b6e",
    "c2_coy_turq":        "#289e92",
    "c2_coy_emerald":     "#1f8254",
    "c2_coy_malachite":   "#349c6e",
    "c2_coy_jasper":      "#9c3122",
    "c2_coy_buckskin":    "#a37448",
    "c2_coy_rawhide":     "#c29362",
    "c2_coy_buffalo":     "#6b4122",
    "c2_coy_bronze":      "#a66636",
    "c2_coy_bronze_dk":   "#663c20",
    "c2_coy_impactite":   "#1b1d22",
    "c2_coy_agave":       "#d1c5a5",
    "c2_ostrich_white":   "#ede7d8",
    "c2_ostrich_black":   "#1b1c20",
    "c2_runner_slate":    "#2f4d5c",
    "c2_runner_russet":   "#7d3b26",
    "c2_saffron_lichen":  "#b55324",   # Terracotta/cochineal-lichen dye (never metallic gold plumage!)
}

C2_PATTERNS: Dict[str, str] = {
    # Dasri & Nomad
    "c2_juss_hirz":       "dasri/juss-qamariya-hirz",
    "c2_sadu_horn":       "dasri/sadu-desert-horn",
    "c2_sadu_band":       "nomad/sadu-band",
    "c2_sadu_green":      "nomad/sadu-band.green",
    "c2_nomad_lining":    "nomad/lining-muted",
    # Tabisti & Reed Lake
    "c2_chakana_uncu":    "tabisti/chakana-tocapu-uncu",
    "c2_tin_tizerzai":    "tabisti/tin-mirror-tizerzai",
    "c2_awayo":           "reedlake/awayo",
    "c2_reed_band":       "reedlake/band",
    "c2_chakana":         "reedlake/chakana",
    "c2_chakana_red_p":   "reedlake/chakana-textile-red",
    "c2_chakana_terra_p": "reedlake/chakana-textile-terracotta",
    "c2_reed_lattice":    "reedlake/reed-lattice",
    # Coyote Men & Korona Hum
    "c2_coy_kilim":       "coyote/kilim",
    "c2_coy_frieze":      "coyote/frieze",
    "c2_coy_turq_mos":    "coyote/turquoise-mosaic",
    "c2_coy_runner_wv":   "coyote/turquoise-runner-weave",
    "c2_coy_jasper_br":   "coyote/impactite-jasper-brigandine",
    "c2_coy_runner_fb":   "coyote/runner-feather-band",
    "c2_hum_carving":     "korona/hum-carving",
    # Xanadu, Caravaneers, Yuni, Geomancers & Iziz
    "c2_two_horns":       "xanadu/two-horns-brocade",
    "c2_khalat_wheel":    "xanadu/khalat-wheel-brocade",
    "c2_cholet":          "xanadu/cholet-pangden-stripe",
    "c2_haft_rangi":      "xanadu/haft-rangi",
    "c2_xan_mosaic":      "xanadu/xanadu-mosaic-brocade",
    "c2_moonglass":       "xanadu/moonglass-opal",
    "c2_char_aina":       "xanadu/chahar-aina-damascened",
    "c2_yuni_trenc":      "yuni/trencadis-academic-mosaic",
    "c2_yuni_bazin":      "yuni/eucalyptus-opal-bazin",
    "c2_geo_circuit":     "geomancers/circuit-strata-trim",
    "c2_iziz_mosaic":     "iziz/mosaic",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# ===========================================================================================================
# 2. CANONICAL SCRIPT & MOTIF RENDERERS (`1.0 - u` UV HANDEDNESS LAW ENFORCED ON CYLINDRICAL UVS!)
# ===========================================================================================================

def render_dasri_abjad_mask(u_raw: np.ndarray, v: np.ndarray, cols: int = 10) -> np.ndarray:
    """Joined RTL Dasri caravan abjad calligraphy with diacritic dots (`0` English letters; samples `1.0 - u`)."""
    u = 1.0 - u_raw
    cu = (u * cols) % 1.0
    ci = np.floor(u * cols).astype(np.int32) % 7
    baseline = (np.abs(v - 0.64) < 0.055) & (cu > 0.02) & (cu < 0.98)
    tooth_h = np.where(ci % 3 == 0, 0.26, np.where(ci % 3 == 1, 0.42, 0.34))
    tooth = (np.abs(cu - 0.52) < 0.075) & (v >= tooth_h) & (v <= 0.65)
    loop = (np.hypot((cu - 0.34) / 0.18, (v - 0.54) / 0.14) < 1.0) & (np.hypot((cu - 0.34) / 0.09, (v - 0.54) / 0.07) > 1.0) & ((ci % 2) == 0)
    dot_hi = (np.hypot(cu - 0.54, v - 0.22) < 0.055) & ((ci % 2) == 1)
    dot_lo = (np.hypot(cu - 0.44, v - 0.80) < 0.052) & ((ci % 3) == 2)
    rail = (np.abs(v - 0.10) < 0.028) | (np.abs(v - 0.90) < 0.028)
    return (baseline | tooth | loop | dot_hi | dot_lo | rail).astype(np.float32)


def render_tifinagh_tabist_mask(u_raw: np.ndarray, v: np.ndarray, cols: int = 8) -> np.ndarray:
    """Tabist geometric Tifinagh (`ⵣ` Yaz & star strokes; samples `1.0 - u` so glyphs never mirror)."""
    u = 1.0 - u_raw
    cu = (u * cols) % 1.0
    ci = np.floor(u * cols).astype(np.int32) % 4
    in_v = (v >= 0.18) & (v <= 0.82)
    cv = np.clip((v - 0.18) / 0.64, 0.0, 1.0)
    # Glyph 0: Yaz `ⵣ` (central spine + top/bottom inward arcs)
    yaz = (ci == 0) & in_v & (
        ((np.abs(cu - 0.50) < 0.07) & (cv > 0.12) & (cv < 0.88))
        | ((np.abs(cv - 0.18) < 0.07) & (cu > 0.22) & (cu < 0.78))
        | ((np.abs(cv - 0.82) < 0.07) & (cu > 0.22) & (cu < 0.78))
        | ((np.abs(cu - 0.24) < 0.065) & ((cv < 0.34) | (cv > 0.66)))
        | ((np.abs(cu - 0.76) < 0.065) & ((cv < 0.34) | (cv > 0.66)))
    )
    # Glyph 1: Concentric lozenge + center dot
    d_loz = np.abs(cu - 0.50) + np.abs(cv - 0.50)
    loz = (ci == 1) & in_v & (((d_loz > 0.30) & (d_loz < 0.42)) | (np.hypot(cu - 0.50, cv - 0.50) < 0.08))
    # Glyph 2: Tabist 8-ray Star
    dx, dy = cu - 0.50, cv - 0.50
    rr = np.hypot(dx, dy)
    ang = np.arctan2(dy, dx)
    star = (ci == 2) & in_v & (rr < 0.38) & (np.abs(np.sin(ang * 4.0)) < 0.18)
    # Glyph 3: Crossed bars `ⵐ`
    bars = (ci == 3) & in_v & (((np.abs(cu - 0.32) < 0.065) | (np.abs(cu - 0.68) < 0.065)) & (cv > 0.16) & (cv < 0.84) | ((np.abs(cv - 0.50) < 0.065) & (cu > 0.24) & (cu < 0.76)))
    rail = (np.abs(v - 0.09) < 0.025) | (np.abs(v - 0.91) < 0.025)
    return (yaz | loz | star | bars | rail).astype(np.float32)


def render_hum_contour_mask(u_raw: np.ndarray, v: np.ndarray, phrases: int = 3) -> np.ndarray:
    """Coyote `cyContour` Hām continuous 6-tone pitch-contour groove ending in an upward howl sweep (`0` letters, `1.0 - u`)."""
    u = 1.0 - u_raw
    pu = (u * phrases) % 1.0
    # Continuous pitch contour in pu in [0.06..0.76], then sharp upward howl sweep in [0.76..0.93]
    tone_y = 0.58 + 0.14 * np.sin(pu * 5.2 * math.pi) - 0.07 * np.cos(pu * 3.0 * math.pi)
    howl_t = np.clip((pu - 0.74) / 0.19, 0.0, 1.0)
    curve_v = tone_y * (1.0 - howl_t) + (0.18 + 0.04 * (1.0 - howl_t)) * howl_t
    groove = (pu >= 0.06) & (pu <= 0.93) & (np.abs(v - curve_v) < 0.052)
    # Vowel-colour dots & nasal hooks
    dots = (np.hypot(pu - 0.26, v - 0.34) < 0.042) | (np.hypot(pu - 0.54, v - 0.78) < 0.042)
    return (groove | dots).astype(np.float32)


def render_xanadu_soundgrid_mask(u_raw: np.ndarray, v: np.ndarray, cols: int = 8, rows: int = 3) -> Tuple[np.ndarray, np.ndarray]:
    """Xanadui 33-consonant slanted Tocharian sound-grid matrix + 8-spoke wheel stop (`1.0 - u` handedness)."""
    u = 1.0 - u_raw
    cu = (u * cols) % 1.0
    cv = (v * rows) % 1.0
    ci = (np.floor(u * cols).astype(np.int32) + 3 * np.floor(v * rows).astype(np.int32)) % 8
    frame = (cu < 0.07) | (cu > 0.93) | (cv < 0.09) | (cv > 0.91)
    hbar = (np.abs(cv - 0.26) < 0.065) & (cu > 0.20) & (cu < 0.80)
    stem = (np.abs(cu - 0.50 - 0.12 * (cv - 0.5)) < 0.065) & (cv > 0.24) & (cv < 0.78)
    arc = (np.hypot((cu - 0.52) / 0.22, (cv - 0.60) / 0.17) < 1.0) & (np.hypot((cu - 0.52) / 0.12, (cv - 0.60) / 0.09) > 1.0) & ((ci % 2) == 0)
    wheel = (ci == 7) & (np.hypot(cu - 0.50, cv - 0.52) < 0.30) & (np.hypot(cu - 0.50, cv - 0.52) > 0.20)
    return frame.astype(np.float32), (hbar | stem | arc | wheel).astype(np.float32)


def custom_c2_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """Custom procedural motifs for Cluster 2 & Xanadu/Catch corridors."""
    H, W = max(int(h), 1), max(int(w), 1)
    v = (np.arange(H, dtype=np.float32)[:, None] + 0.5) / H
    u = (np.arange(W, dtype=np.float32)[None, :] + 0.5) / W
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]
    base = style.split(":")[0] if isinstance(style, str) else ""

    if base == "c2_dasri_abjad":
        m = render_dasri_abjad_mask(u, v)[..., None]
        return np.clip(bg_c * (1.0 - 0.90 * m) + fg_c * (0.90 * m), 0.0, 1.0)

    if base == "c2_tifinagh_band":
        m = render_tifinagh_tabist_mask(u, v)[..., None]
        return np.clip(bg_c * (1.0 - 0.90 * m) + fg_c * (0.90 * m), 0.0, 1.0)

    if base == "c2_hum_contour":
        m = render_hum_contour_mask(u, v)[..., None]
        return np.clip(bg_c * (1.0 - 0.92 * m) + fg_c * (0.92 * m), 0.0, 1.0)

    if base == "c2_xan_soundgrid":
        fr, gl = render_xanadu_soundgrid_mask(u, v)
        c_red = np.asarray(gnat.srgb_hex_to_lin("#8e1c22"), dtype=np.float64)[None, None, :]
        out = bg_c * (1.0 - 0.55 * fr[..., None]) + c_red * (0.55 * fr[..., None])
        return np.clip(out * (1.0 - 0.92 * gl[..., None]) + fg_c * (0.92 * gl[..., None]), 0.0, 1.0)

    if base == "c2_ostrich_plume":
        # Strictly black-and-bone-white ostrich barbules (`0` golden feathers!)
        barb = 0.86 + 0.14 * np.sin((v * 28.0 - np.abs(u - 0.5) * 14.0) * math.pi)
        tip_blk = v < 0.44
        shaft = np.abs(u - 0.5) < 0.048
        c_blk = np.asarray(gnat.srgb_hex_to_lin("#1b1c20"), dtype=np.float64)
        c_wht = np.asarray(gnat.srgb_hex_to_lin("#ede7d8"), dtype=np.float64)
        c_pl = np.where(tip_blk[..., None], c_blk, c_wht)
        img = np.clip(c_pl * barb[..., None], 0.0, 1.0)
        return np.where(shaft[..., None], c_wht[None, None, :], img)

    if base == "c2_runner_plume":
        # Sacred cursorial Runner-Bird plumage: barred slate-blue, turquoise & russet-earth (ZERO gold/yellow!)
        bars = ((np.floor(v * 9.0 + np.abs(u - 0.5) * 3.0).astype(np.int32)) % 3)
        c_sl = np.asarray(gnat.srgb_hex_to_lin("#2f4d5c"), dtype=np.float64)
        c_tq = np.asarray(gnat.srgb_hex_to_lin("#289e92"), dtype=np.float64)
        c_rs = np.asarray(gnat.srgb_hex_to_lin("#7d3b26"), dtype=np.float64)
        img = np.where((bars == 0)[..., None], c_sl, np.where((bars == 1)[..., None], c_tq, c_rs))
        barb = 0.88 + 0.12 * np.cos((v * 30.0 - np.abs(u - 0.5) * 12.0) * math.pi)
        return np.clip(img * barb[..., None], 0.0, 1.0)

    if base == "c2_salt_frost":
        tide1 = 0.36 + 0.10 * np.sin(u * 6.0 * math.pi) + 0.04 * np.cos(u * 14.0 * math.pi)
        tide2 = 0.64 + 0.07 * np.cos(u * 8.0 * math.pi - 0.6)
        grain = 0.5 + 0.5 * np.sin(u * 39.0 + v * 27.0) * np.cos(u * 17.0 - v * 35.0)
        c_wht = np.asarray(gnat.srgb_hex_to_lin("#eef3f4"), dtype=np.float64)[None, None, :]
        c_pnk = np.asarray(gnat.srgb_hex_to_lin("#e2b4ad"), dtype=np.float64)[None, None, :]
        out = bg_c.copy()
        out = np.where(((v > tide1) & (grain > 0.38))[..., None], 0.55 * c_wht + 0.45 * bg_c, out)
        out = np.where((v > tide2)[..., None], c_wht, out)
        out = np.where(((np.abs(v - tide2) < 0.055) | ((v > tide2) & (grain > 0.68)))[..., None], c_pnk, out)
        return np.clip(out, 0.0, 1.0)

    if base == "c2_kilim_four_tongue":
        bi = (np.floor(v * 4.0).astype(np.int32)) % 4
        c0 = lib.sample_pattern_motif("nomad/sadu-band", W, H, gnat.srgb_hex_to_lin("#e5ded0"), gnat.srgb_hex_to_lin("#9b1f1d"), aspect)
        c1 = lib.sample_pattern_motif("xanadu/cholet-pangden-stripe", W, H, gnat.srgb_hex_to_lin("#df9624"), gnat.srgb_hex_to_lin("#1d8d92"), aspect)
        c2 = lib.sample_pattern_motif("iziz/mosaic", W, H, gnat.srgb_hex_to_lin("#dfb248"), gnat.srgb_hex_to_lin("#1c2b54"), aspect)
        c3 = lib.sample_pattern_motif("yuni/trencadis-academic-mosaic", W, H, gnat.srgb_hex_to_lin("#e8b824"), gnat.srgb_hex_to_lin("#1e6b6e"), aspect)
        out = np.where((bi == 0)[..., None], c0, np.where((bi == 1)[..., None], c1, np.where((bi == 2)[..., None], c2, c3)))
        seam = np.abs(((v * 4.0) % 1.0) - 0.5) > 0.44
        out = np.where(seam[..., None], np.asarray(gnat.srgb_hex_to_lin("#e5ded0"))[None, None, :], out)
        return np.clip(out, 0.0, 1.0)

    return None


# ===========================================================================================================
# 3. BESPOKE SINGLE-WALL MIXED-ORM PBR GENERATORS & COMPILER HOOK
# ===========================================================================================================

def pbr_tinmirror_ablacquer(lames: int = 8, lacquer_hex: str = "#6e1018", mirror_hex: str = "#d8e0e8") -> Callable[[int, int], Dict[str, Any]]:
    """East Abyss sacred/noble mixed ORM: `metal=0.90, rough=0.19` hammered tin-mirror scales inlaid over
    deep `abLacquer` crimson varnish (`metal=0.00, rough=0.16, clearcoat=0.88`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        row = np.floor(v * lames)
        lv = (v * lames) % 1.0
        cu = ((u * 14.0) + 0.5 * (row % 2.0)) % 1.0
        # Rounded overlapping tin-mirror scale in upper 72% of cell, deep abLacquer border & lacing below
        d_sc = np.hypot((cu - 0.5) / 0.43, (lv - 0.36) / 0.46)
        is_scale = (d_sc <= 1.0) & (lv <= 0.78)
        bevel = (d_sc > 0.82) & is_scale
        rivet = np.hypot(cu - 0.5, lv - 0.20) < 0.085
        tif = render_tifinagh_tabist_mask(u, v, cols=7) > 0.5
        in_hem = (v > 0.84) & tif

        hammer = 0.95 + 0.05 * np.sin(u * 90.0 + 2.0 * np.cos(v * 70.0))
        c_mir = lin_c(mirror_hex)
        c_lac = lin_c(lacquer_hex)
        c_brz = lin_c("#cf9a38")
        alb = np.where(is_scale[..., None], c_mir[None, None, :] * hammer[..., None], c_lac[None, None, :])
        alb = np.where((rivet | in_hem)[..., None], c_brz[None, None, :], alb)
        rgh = np.where(rivet | in_hem, 0.24, np.where(is_scale, 0.19, 0.16)).astype(np.float32)
        met = np.where(rivet | in_hem, 0.92, np.where(is_scale, 0.90, 0.00)).astype(np.float32)
        hgt = np.where(rivet, 0.94, np.where(bevel, 0.62, np.where(is_scale, 0.78, 0.30))).astype(np.float32)
        ao = np.where((~is_scale) & (lv > 0.76) & (lv < 0.84), 0.62, 0.95).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.3, "clearcoat": [0.88, 0.08]}
    return _fn


def pbr_salvage_container_laminar(lames: int = 6) -> Callable[[int, int], Dict[str, Any]]:
    """Abyssal shipping-container & oil-drum corrugated laminar plates (`metal=0.86`) riveted onto weathered sailcloth."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        lv = (v * lames) % 1.0
        ri = np.floor(v * lames).astype(np.int32) % 3
        plate = (lv > 0.12) & (lv < 0.86)
        corrug = 0.5 + 0.5 * np.cos(u * 26.0 * 2.0 * math.pi)
        rust_n = 0.5 + 0.5 * np.sin(u * 31.0 + v * 23.0) * np.cos(u * 17.0 - v * 29.0)
        chip = plate & (rust_n > 0.68)
        rivet = plate & (np.hypot(((u * 12.0) % 1.0) - 0.5, lv - 0.22) < 0.08)

        c_teal = lin_c("#275d6b")
        c_och = lin_c("#b5822b")
        c_rust = lin_c("#7a331d")
        c_steel = lin_c("#8c959e")
        c_sail = lin_c("#d8ceba")
        paint_c = np.where((ri == 0)[..., None], c_teal, np.where((ri == 1)[..., None], c_och, c_teal * 0.78))
        alb = np.where(plate[..., None], paint_c * (0.88 + 0.20 * corrug[..., None]), c_sail[None, None, :])
        alb = np.where(chip[..., None], np.where((rust_n > 0.80)[..., None], c_rust[None, None, :], c_steel[None, None, :]), alb)
        alb = np.where(rivet[..., None], c_steel[None, None, :], alb)
        rgh = np.where(~plate, 0.82, np.where(chip & (rust_n > 0.80), 0.72, np.where(chip | rivet, 0.30, 0.42))).astype(np.float32)
        met = np.where(~plate, 0.00, np.where(chip & (rust_n > 0.80), 0.35, 0.86)).astype(np.float32)
        hgt = np.where(rivet, 0.92, np.where(plate, 0.52 + 0.24 * corrug, 0.24)).astype(np.float32)
        ao = np.where((lv >= 0.08) & (lv <= 0.14), 0.60, 0.94).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}
    return _fn


def pbr_zsolnay_silk_brocade(silk_hex: str = "#142352") -> Callable[[int, int], Dict[str, Any]]:
    """Zero-salvage Urban Tabisti Zsolnay eosin-glazed ceramic tiles (`rough=0.14, clearcoat=0.90`) inlaid in silk brocade."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        in_zsol = ((v > 0.74) & (v < 0.95)) | ((v > 0.06) & (v < 0.20))
        gu = ((u * 10.0) % 1.0) - 0.5
        gv = ((v * 8.0) % 1.0) - 0.5
        star_d = np.maximum(np.abs(gu) + np.abs(gv), np.maximum(np.abs(gu), np.abs(gv)) * 1.32)
        tile_body = in_zsol & (star_d < 0.58)
        grout = in_zsol & (~tile_body)
        irid = 0.5 + 0.5 * np.sin((u * 12.0 + v * 9.0) * math.pi)
        tif = render_tifinagh_tabist_mask(u, np.clip((v - 0.30) / 0.40, 0.0, 1.0), cols=8) * ((v >= 0.32) & (v <= 0.68)).astype(np.float32)

        c_silk = lin_c(silk_hex)
        c_eos1 = lin_c("#1a8f76")
        c_eos2 = lin_c("#cf9e36")
        c_ruby = lin_c("#8c1c38")
        z_col = c_eos1[None, None, :] * (1.0 - 0.48 * irid[..., None]) + c_eos2[None, None, :] * (0.48 * irid[..., None])
        z_col = np.where((star_d < 0.22)[..., None], c_ruby[None, None, :], z_col)
        alb = c_silk[None, None, :] * (0.92 + 0.14 * np.sin(u * 130.0) * np.cos(v * 110.0))[..., None]
        alb = np.where((tif > 0.5)[..., None], c_eos2[None, None, :], alb)
        alb = np.where(grout[..., None], c_eos2[None, None, :], alb)
        alb = np.where(tile_body[..., None], z_col, alb)

        rgh = np.where(tile_body, 0.14, np.where(grout | (tif > 0.5), 0.26, 0.36)).astype(np.float32)
        met = np.where(grout | (tif > 0.5), 0.90, np.where(tile_body, 0.08, 0.02)).astype(np.float32)
        hgt = np.where(tile_body, 0.82, np.where(grout, 0.38, np.where(tif > 0.5, 0.72, 0.48))).astype(np.float32)
        ao = np.where(grout, 0.70, 0.96).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0, "clearcoat": [0.90, 0.07]}
    return _fn


def pbr_coyote_turquoise_emerald_mosaic(bronze_hex: str = "#a66636") -> Callable[[int, int], Dict[str, Any]]:
    """Coyote Canyon Royal Turquoise, Kām-Hau Emerald & Red-Jasper tesserae set in non-ferrous tin-bronze (`0` gold!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        cu = (u * 18.0) % 1.0
        cv = (v * 9.0) % 1.0
        ti = (np.floor(u * 18.0).astype(np.int32) + 2 * np.floor(v * 9.0).astype(np.int32)) % 5
        bezel = (cu < 0.11) | (cu > 0.89) | (cv < 0.13) | (cv > 0.87) | (v < 0.07) | (v > 0.93)
        hum = render_hum_contour_mask(u, v, phrases=4) > 0.5

        c_tq = lin_c("#289e92")
        c_em = lin_c("#1f8254")
        c_ml = lin_c("#349c6e")
        c_js = lin_c("#9c3122")
        c_brz = lin_c(bronze_hex)
        stone = np.where((ti <= 1)[..., None], c_tq, np.where((ti == 2)[..., None], c_em, np.where((ti == 3)[..., None], c_ml, c_js)))
        alb = np.where((bezel | hum)[..., None], c_brz[None, None, :], stone)
        rgh = np.where(bezel | hum, 0.28, 0.18).astype(np.float32)
        met = np.where(bezel | hum, 0.92, 0.00).astype(np.float32)
        hgt = np.where(hum, 0.90, np.where(bezel, 0.42, 0.78)).astype(np.float32)
        ao = np.where(bezel & (~hum), 0.72, 0.96).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2, "clearcoat": [0.78, 0.10]}
    return _fn


@contextmanager
def c2_pbr_hook():
    """Extend `gnat.synthesize_godot_native_pbr_atlas` & `_auto_solidify_legacy_open_armor` to preserve
    `Part.custom_pbr_fn` (with per-pixel ORM, clearcoat, and emissive) across single-wall garments."""
    orig_synth = gnat.synthesize_godot_native_pbr_atlas
    orig_solid = gnat._auto_solidify_legacy_open_armor

    def _wrapped_solid(parts, slot, culture):
        out_p, n_sol = orig_solid(parts, slot, culture)
        for src_p, dst_p in zip(parts, out_p):
            if hasattr(src_p, "custom_pbr_fn") and not hasattr(dst_p, "custom_pbr_fn"):
                dst_p.custom_pbr_fn = getattr(src_p, "custom_pbr_fn")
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
                if res.get("clearcoat"):
                    meta["clearcoat"] = list(res["clearcoat"])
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


def _rewrite_glb_blobs(glb_path: Path, j: Dict[str, Any], b: bytes, blobs: Dict[int, bytes]) -> None:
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


def strip_non_head_weights_and_slim_glb(glb_path: Path, slot: str) -> None:
    """Strip accidental `Head` bone weights on non-`head` slots and slim oversized JPEGs so avg garment `< 350 KB`."""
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
                is_u8 = (w_acc.get("componentType") == 5121)
                WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
                for r_i in np.nonzero(has_head.any(axis=1))[0]:
                    add_sp2 = 0.0
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) == head_idx and WW[r_i, c_i] > 0.0:
                            add_sp2 += float(WW[r_i, c_i])
                            WW[r_i, c_i] = 0.0
                            JJ[r_i, c_i] = sp2_idx
                    sp2_cols = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == sp2_idx]
                    if sp2_cols:
                        tot = add_sp2 + sum(float(WW[r_i, c_i]) for c_i in sp2_cols)
                        for c_i in sp2_cols:
                            WW[r_i, c_i] = 0.0
                        WW[r_i, sp2_cols[0]] = tot
                    else:
                        mc = int(np.argmin(WW[r_i]))
                        JJ[r_i, mc] = sp2_idx
                        WW[r_i, mc] = add_sp2
                WW /= np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
                blobs[j["accessors"][at["JOINTS_0"]]["bufferView"]] = np.ascontiguousarray(
                    JJ.astype(np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8)
                ).tobytes()
                if is_u8:
                    W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    blobs[w_acc["bufferView"]] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()
                changed = True

    cur_sz = glb_path.stat().st_size
    if cur_sz > 220 * 1024:
        tgt_q = 66 if cur_sz > 430 * 1024 else 72
        blur_r = 0.80 if cur_sz > 430 * 1024 else 0.55
        for im_meta in j.get("images", []):
            if im_meta.get("mimeType") == "image/jpeg":
                ibv = im_meta["bufferView"]
                bv = j["bufferViews"][ibv]
                raw = blobs.get(ibv, bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))
                nm = str(im_meta.get("name", ""))
                if not nm.endswith("_orm") and len(raw) > 36 * 1024:
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=blur_r))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=tgt_q, subsampling=2, optimize=True)
                    if len(buf.getvalue()) < len(raw):
                        blobs[ibv] = buf.getvalue()
                        changed = True

    if changed:
        _rewrite_glb_blobs(glb_path, j, b, blobs)


_C2_PIECE_CACHE = Path(tempfile.gettempdir()) / "krator_c2_v2_cache_r1"


def compile_c2_piece(
    culture: str,
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    coyote_beast: bool = False,
) -> Dict[str, Any]:
    """Compile a Godot-native 1K PBR garment with caching, non-head weight stripping, and beast/digitigrade flags."""
    assert gid.startswith(("ctc_", "dsw_", "tbw_", "cyw_", "c2h_")), f"Unexpected GID prefix: {gid}"
    body_id = str(core.BODY_ID)
    glb_expected = GODOT_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
    gsh_expected = glb_expected.with_suffix(".gshapes.bin")
    cache_f = _C2_PIECE_CACHE / f"{body_id}_{gid}.json"
    if "--rebuild" not in sys.argv and cache_f.exists() and glb_expected.exists() and gsh_expected.exists():
        if glb_expected.stat().st_size > 4096 and gsh_expected.stat().st_size > 128:
            try:
                return json.loads(cache_f.read_text(encoding="utf-8"))
            except Exception:
                pass

    flat_pts = gnat._flatten_parts(parts)
    if slot not in ("head", "back"):
        z_cap = float(core.TOP) - 0.009
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None and pt.P.ndim == 3:
                rj = getattr(pt, "rigid_joint", None)
                lim_x = 0.102 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.112
                med = np.abs(pt.P[..., 0]) <= lim_x
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])

    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=culture,
        covers_hair=(True if (coyote_beast and slot == "head") else covers_hair),
        covers_face=(False if coyote_beast else covers_face),
        legged=(False if coyote_beast else legged),
        open_torso=open_torso,
    )
    if coyote_beast:
        if slot == "head":
            ent["fits_beast"] = True
            ent["covers_hair"] = True
            ent.pop("covers_face", None)
        elif slot == "torso" and open_torso:
            ent["open_torso"] = True
            if "hide_parts" in ent:
                ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
                if not ent["hide_parts"]:
                    ent.pop("hide_parts", None)
        elif slot == "legs":
            ent["fits_beast"] = True
            ent["loose"] = True
            ent.pop("legged", None)
        elif slot == "feet":
            ent["fits_beast"] = True
            ent["digitigrade"] = True

    strip_non_head_weights_and_slim_glb(GODOT_CHAR_DIR / ent["glb"], slot)
    try:
        _C2_PIECE_CACHE.mkdir(parents=True, exist_ok=True)
        tmp_cf = cache_f.with_suffix(".tmp")
        tmp_cf.write_text(json.dumps(ent), encoding="utf-8")
        tmp_cf.replace(cache_f)
    except Exception:
        pass
    return ent


# ===========================================================================================================
# 4. SCULPTED 3D PROP GEOMETRY & MULTI-NODE 1K PBR GLB EXPORTER
# ===========================================================================================================

def add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 16,
    cap_ends: bool = True,
    twist_rad: float = 0.0,
    flute_amp: float = 0.0,
    flute_freq: int = 6,
) -> None:
    """High-detail swept/lathed/helical tube with optional fluting or rope-strand twist."""
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    r_arr = np.asarray(radii, dtype=np.float64)
    if cap_ends:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = np.vstack([pts_c[0] - t0 * 0.0018, pts_c, pts_c[-1] + t1 * 0.0018])
        r_arr = np.vstack([[r_arr[0] * 0.04], r_arr, [r_arr[-1] * 0.04]])

    R_n = len(pts_c)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(R_n):
        tang = (pts_c[1] - pts_c[0]) if i == 0 else ((pts_c[-1] - pts_c[-2]) if i == R_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        n_vec = prev_n - tang * float(np.dot(prev_n, tang))
        if float(np.linalg.norm(n_vec)) < 1e-5:
            alt = np.array([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.85 else np.array([0.0, 1.0, 0.0])
            n_vec = np.cross(tang, alt)
        n_vec /= max(float(np.linalg.norm(n_vec)), 1e-9)
        b_vec = np.cross(tang, n_vec)
        b_vec /= max(float(np.linalg.norm(b_vec)), 1e-9)
        prev_n = n_vec
        rn, rb = float(r_arr[i, 0]), float(r_arr[i, 1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_helical_cord(
    mesh: gnat.NativePropMesh,
    center_fn: Callable[[float], Tuple[float, float, float]],
    n_steps: int,
    r_cord: float,
    mat_slot: int,
    n_seg: int = 8,
) -> None:
    pts = [center_fn(i / float(max(n_steps - 1, 1))) for i in range(n_steps)]
    add_swept_tube(mesh, pts, [(r_cord, r_cord)] * n_steps, mat_slot=mat_slot, n_seg=n_seg, flute_amp=0.14, flute_freq=3, twist_rad=18.0)


def add_lathe_axis(
    mesh: gnat.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    """High-resolution Y-axis lathe at `offset` with elliptical `(sx, sz)` cross-section & optional repousse fluting."""
    R_n = len(profile_yr)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sz = scale_xz
    for i, (yv, rv) in enumerate(profile_yr):
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_curved_blade(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    widths: Sequence[float],
    thicks: Sequence[float],
    edge_dir: Tuple[float, float, float] = (0.0, 0.0, 1.0),
    mat_slot: int = 0,
) -> None:
    """Forged diamond-section curved blade (`edge_dir` points toward sharp cutting belly, e.g. `+Z` on `R` hand)."""
    pts = np.asarray(spine_pts, dtype=np.float64)
    ed = np.asarray(edge_dir, dtype=np.float64)
    ed /= max(float(np.linalg.norm(ed)), 1e-9)
    Rn = len(pts)
    # 8-column closed diamond+fuller cross-section + 1 seam col = 9 cols
    Cn = 9
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    sec_e = [1.0, 0.55, 0.0, -0.45, -0.55, -0.45, 0.0, 0.55, 1.0]
    sec_s = [0.0, 0.35, 1.0, 0.85, 0.0, -0.85, -1.0, -0.35, 0.0]
    for i in range(Rn):
        tang = (pts[1] - pts[0]) if i == 0 else ((pts[-1] - pts[-2]) if i == Rn - 1 else (pts[i + 1] - pts[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        e_vec = ed - tang * float(np.dot(ed, tang))
        e_vec /= max(float(np.linalg.norm(e_vec)), 1e-9)
        s_vec = np.cross(tang, e_vec)
        s_vec /= max(float(np.linalg.norm(s_vec)), 1e-9)
        w, th = float(widths[i]), 0.5 * float(thicks[i])
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            grid[i, j] = pts[i] + e_vec * (sec_e[j] * w) + s_vec * (sec_s[j] * th)
            uvs[i, j] = (j / 8.0, vc)
            uv2s[i, j] = (1.0 if j in (0, 8) else (-1.0 if j == 4 else 0.0), 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def prop_tri_count(mesh: gnat.NativePropMesh, extra_meshes: Sequence[gnat.NativePropMesh] = ()) -> int:
    tot = sum(len(t) for t in mesh.T)
    for em in extra_meshes:
        tot += sum(len(t) for t in em.T)
    return int(tot)


def export_c2_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    """Export a 1024x1024 JPEG Q95 Albedo/Normal + 512x512 4:4:4 ORM prop `.glb` with `TEXCOORD_0`, `TEXCOORD_1`,
    Lengyel `TANGENT`, and optional Verlet `Tassel_0`, `Bite_*`/`Sip_*`/`Slot_*` mesh children, and `Bite_Pos`/`Sip_Pos` markers."""
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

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
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 3.0)))
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)
        else:
            col_lin = np.asarray(gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"], dtype=np.float32)
            met = float(sm.get("metallic", 0.0))
            rgh = float(sm.get("roughness", 0.50))
            relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "quilted_kazaghand"))
            hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
            nrm_s = gnat._sobel_height_to_normal(hgt_s, 2.8)
            alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
            pat_rel = sm.get("pattern")
            if pat_rel:
                pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=256)
                if pat is not None:
                    palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.0, 1.5)
                    pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.0, 1.5)
                    mix_a = float(sm.get("pat_mix", 0.65))
                    alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                    nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
            alb[y0:y1] = alb_s
            ao_1k[y0:y1] = ao_s
            rgh_1k[y0:y1] = rgh
            met_1k[y0:y1] = met
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.0))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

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

    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        m1_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        m2_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        n1_i = len(gltf_nodes)
        n2_i = n1_i + 1
        root_children.append(n1_i)
        gltf_nodes.append({
            "name": "Tassel_0",
            "mesh": m1_i,
            "translation": [round(float(x), 4) for x in sock_xyz],
            "children": [n2_i],
            "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)},
        })
        gltf_nodes.append({
            "name": "Tassel_0_tip",
            "mesh": m2_i,
            "translation": [0.0, 0.0, round(float(l1_v), 4)],
        })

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
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "alb")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(orm_buf, "JPEG", quality=95, subsampling=0, optimize=True)
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "nrm")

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
        em_srgb = np.power(np.clip(em_full / em_max, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "JPEG", quality=94)
        tx_em = _put_img_bytes(em_buf.getvalue(), "image/jpeg", "em")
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
        "asset": {"version": "2.0", "generator": "Krator Cluster-2 & Corridors 1K Prop Compiler v2"},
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
    js = json.dumps(gltf_j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


def make_verlet_tassel_pair(
    l1: float,
    l2: float,
    r_top: float,
    r_mid: float,
    r_tip: float,
    slot_a: int,
    slot_b: int,
    n_seg: int = 12,
) -> Tuple[gnat.NativePropMesh, gnat.NativePropMesh]:
    """Build `Tassel_0` (`[0,0,0]..[0,0,l1]`) and `Tassel_0_tip` (`[0,0,0]..[0,0,l2]`) meshes."""
    t1 = gnat.NativePropMesh()
    add_swept_tube(t1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.5 * l1), (0.0, 0.0, l1)], [(r_top, r_top), (0.8 * r_top, 0.8 * r_top), (r_mid, r_mid)], mat_slot=slot_a, n_seg=n_seg)
    t2 = gnat.NativePropMesh()
    add_swept_tube(t2, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.55 * l2), (0.0, 0.0, l2)], [(r_mid, r_mid), (1.25 * r_mid, 0.85 * r_mid), (r_tip, r_tip)], mat_slot=slot_b, n_seg=n_seg, flute_amp=0.12, flute_freq=6)
    return t1, t2


# ===========================================================================================================
# 5. ALL 38 SCULPTED 1K PBR PROPS, REBUILDS, REPLACEMENTS & SNOUT-SAFE EDIBLES
# ===========================================================================================================

def build_all_38_c2_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # =======================================================================================================
    # GROUP A: 10 XANADU EXPAT & CARAVAN BESPOKE PROPS
    # =======================================================================================================

    # 1. `xexp_crude_hydrometer_thief` (`R`, `tool`, 0.44 m: brass sampling thief cylinder + leaded glass float)
    p1 = gnat.NativePropMesh()
    add_lathe_axis(p1, [(-0.18, 0.004), (-0.16, 0.016), (-0.06, 0.015), (0.06, 0.015), (0.08, 0.028), (0.20, 0.028), (0.22, 0.018), (0.26, 0.006)], n_seg=20, mat_slot=0)
    add_lathe_axis(p1, [(0.09, 0.023), (0.14, 0.024), (0.19, 0.023)], n_seg=18, mat_slot=1)
    add_lathe_axis(p1, [(0.11, 0.012), (0.15, 0.015), (0.23, 0.004)], n_seg=14, mat_slot=2)
    for k_b in range(4):
        ang = k_b * (0.5 * math.pi)
        add_swept_tube(p1, [(math.cos(ang) * 0.029, 0.08, math.sin(ang) * 0.029), (math.cos(ang) * 0.029, 0.20, math.sin(ang) * 0.029)], [(0.0035, 0.0035)] * 2, mat_slot=0, n_seg=8)
    props.append(export_c2_prop_glb("xexp_crude_hydrometer_thief", p1, [
        {"color": "#d4a43c", "metallic": 0.94, "roughness": 0.25},
        {"color": "#26211c", "metallic": 0.05, "roughness": 0.16},
        {"color": "#9ad8d0", "metallic": 0.04, "roughness": 0.14},
    ], {"label": "Qiblai Oil-Concession Brass Crude-Naphtha Thief & Glass Hydrometer", "hand": "R", "kind": "tool", "people": "xanadu_expats", "culture_label": "Xanadu Foreign Missions", "subset": "Xanadu Expat & Caravan Props"}))

    # 2. `xexp_concession_royalty_ledger` (`L`, `tool`, `grip: "flat"`, `upright: [1,0,0]`, 0.30 m lacquer & gilt bound ledger)
    p2 = gnat.NativePropMesh()
    p2.add_box((0.0, 0.02, 0.0), (0.022, 0.145, 0.105), mat_slot=0, bevel=0.005)
    p2.add_box((0.003, 0.02, 0.004), (0.017, 0.136, 0.096), mat_slot=1, bevel=0.003)
    for sy in (-0.115, 0.155):
        for sz in (-0.095, 0.095):
            p2.add_box((0.0, sy, sz), (0.025, 0.014, 0.014), mat_slot=2, bevel=0.003)
    add_lathe_axis(p2, [(-0.008, 0.028), (0.0, 0.032), (0.008, 0.028)], n_seg=16, mat_slot=2, offset=(-0.022, 0.02, 0.0), scale_xz=(0.25, 1.0))
    props.append(export_c2_prop_glb("xexp_concession_royalty_ledger", p2, [
        {"color": "#6b131c", "metallic": 0.00, "roughness": 0.18, "pattern": "xanadu/khalat-wheel-brocade", "pat_mix": 0.55},
        {"color": "#eae0c8", "metallic": 0.00, "roughness": 0.72},
        {"color": "#dfb248", "metallic": 0.94, "roughness": 0.24},
    ], {"label": "Qiblai Concession Sound-Grid Barrel-Royalty Lacquer Ledger", "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0], "people": "xanadu_expats", "culture_label": "Xanadu Foreign Missions", "subset": "Xanadu Expat & Caravan Props"}))

    # 3. `xexp_serai_treaty_touchstone_case` (`R`, `tool`, `grip: "flat"`, 0.28 m Lydia basalt touchstone + gold/silver assay needles)
    p3 = gnat.NativePropMesh()
    p3.add_box((0.0, 0.04, 0.0), (0.095, 0.135, 0.022), mat_slot=0, bevel=0.005)
    p3.add_box((0.0, 0.055, 0.018), (0.068, 0.088, 0.010), mat_slot=1, bevel=0.003)
    for k_n, xn in enumerate((-0.045, -0.015, 0.015, 0.045)):
        add_swept_tube(p3, [(xn, -0.075, 0.020), (xn, 0.015, 0.024)], [(0.0045, 0.0045), (0.002, 0.002)], mat_slot=2 if k_n % 2 == 0 else 3, n_seg=8)
    props.append(export_c2_prop_glb("xexp_serai_treaty_touchstone_case", p3, [
        {"color": "#3d1636", "metallic": 0.00, "roughness": 0.22, "pattern": "xanadu/xanadu-mosaic-brocade", "pat_mix": 0.52},
        {"color": "#1c1e24", "metallic": 0.04, "roughness": 0.34},
        {"color": "#dfb248", "metallic": 0.96, "roughness": 0.20},
        {"color": "#cfd5dc", "metallic": 0.94, "roughness": 0.22},
    ], {"label": "Serai Treaty-Banker Basalt Bullion Touchstone & Assay-Needle Case", "hand": "R", "kind": "tool", "grip": "flat", "people": "xanadu_expats", "culture_label": "Xanadu Foreign Missions", "subset": "Xanadu Expat & Caravan Props"}))

    # 4. `xexp_yuni_credential_volt_scroll` (`L`, `tool`, 0.36 m white-alloy & crimson-silk bilingual credential scroll cylinder)
    p4 = gnat.NativePropMesh()
    add_lathe_axis(p4, [(-0.17, 0.005), (-0.15, 0.025), (-0.11, 0.023), (0.13, 0.023), (0.17, 0.026), (0.19, 0.005)], n_seg=22, mat_slot=0)
    add_lathe_axis(p4, [(-0.16, 0.027), (-0.12, 0.026)], n_seg=22, mat_slot=1)
    add_lathe_axis(p4, [(0.12, 0.026), (0.16, 0.027)], n_seg=22, mat_slot=1)
    add_lathe_axis(p4, [(-0.02, 0.026), (0.02, 0.026)], n_seg=22, mat_slot=2)
    add_swept_tube(p4, [(0.0, -0.01, 0.027), (0.012, -0.07, 0.036), (0.018, -0.13, 0.032)], [(0.005, 0.005), (0.006, 0.006), (0.016, 0.006)], mat_slot=3, n_seg=10)
    props.append(export_c2_prop_glb("xexp_yuni_credential_volt_scroll", p4, [
        {"color": "#6b131c", "metallic": 0.00, "roughness": 0.28, "pattern": "xanadu/prismarchy-eight-spoke", "pat_mix": 0.68},
        {"color": "#ebf0f5", "metallic": 0.88, "roughness": 0.22},
        {"color": "#28c8f0", "metallic": 0.05, "roughness": 0.14, "emissive": "#1eb4f0", "emissive_energy": 1.6},
        {"color": "#dfb248", "metallic": 0.94, "roughness": 0.24},
    ], {"label": "Qiblai-Yuni Mission Vault-Alloy & Sound-Grid Credential Scroll", "hand": "L", "kind": "tool", "people": "xanadu_expats", "culture_label": "Xanadu Foreign Missions", "subset": "Xanadu Expat & Caravan Props"}))

    # 5. `xexp_ring_sea_pearl_casket` (`L`, `tool`, `grip: "flat"`, `upright: [0,1,0]`, open crimson-velvet nacre & pearl-sizing casket)
    p5 = gnat.NativePropMesh()
    p5.add_box((0.0, 0.015, 0.0), (0.088, 0.032, 0.068), mat_slot=0, bevel=0.005)
    p5.add_box((0.0, 0.036, 0.0), (0.078, 0.012, 0.058), mat_slot=1, bevel=0.003)
    # Hinged open lid tilted back on `-Z` + brass pearl-sizing sieve plate & 5 lustrous Ring-Sea pearls
    p5.add_box((0.0, 0.078, -0.066), (0.086, 0.052, 0.010), mat_slot=0, bevel=0.004)
    p5.add_box((0.036, 0.045, 0.0), (0.028, 0.004, 0.044), mat_slot=2, bevel=0.002)
    for px, pz, pr in ((-0.042, -0.018, 0.011), (-0.016, -0.018, 0.0095), (-0.042, 0.016, 0.010), (-0.016, 0.016, 0.012), (-0.029, 0.0, 0.0135)):
        add_lathe_axis(p5, [(-pr, 0.001), (-0.5 * pr, 0.86 * pr), (0.0, pr), (0.5 * pr, 0.86 * pr), (pr, 0.001)], n_seg=12, mat_slot=3, offset=(px, 0.050, pz))
    props.append(export_c2_prop_glb("xexp_ring_sea_pearl_casket", p5, [
        {"color": "#4f1522", "metallic": 0.00, "roughness": 0.20, "pattern": "xanadu/peacock-band", "pat_mix": 0.55},
        {"color": "#9c1926", "metallic": 0.00, "roughness": 0.82},
        {"color": "#dfb248", "metallic": 0.94, "roughness": 0.25},
        {"color": "#f4f0e8", "metallic": 0.08, "roughness": 0.14},
    ], {"label": "Pleasure-Dome Comprador Crimson-Velvet Ring-Sea Pearl & Nacre Casket", "hand": "L", "kind": "tool", "grip": "flat", "upright": [0, 1, 0], "people": "xanadu_expats", "culture_label": "Xanadu Foreign Missions", "subset": "Xanadu Expat & Caravan Props"}))

    # 6. `xexp_eternian_ambassador_paiza` (`R`, `tool`, 0.42 m gilt tiger-head diplomatic tablet of authority w/ silk tassel)
    p6 = gnat.NativePropMesh()
    add_lathe_axis(p6, [(-0.14, 0.004), (-0.12, 0.015), (0.02, 0.015), (0.04, 0.022)], n_seg=16, mat_slot=1)
    # Rounded-top oblong gilt paiza plaque (`y = 0.04 .. 0.28`) + sculpted tiger-head boss
    p6.add_box((0.0, 0.155, 0.0), (0.052, 0.115, 0.009), mat_slot=0, bevel=0.006)
    add_lathe_axis(p6, [(-0.028, 0.004), (0.0, 0.032), (0.028, 0.004)], n_seg=16, mat_slot=0, offset=(0.0, 0.22, 0.010), scale_xz=(1.0, 0.45))
    add_lathe_axis(p6, [(-0.018, 0.003), (0.0, 0.020), (0.018, 0.003)], n_seg=14, mat_slot=2, offset=(0.0, 0.12, 0.010), scale_xz=(1.0, 0.40))
    t1_6, t2_6 = make_verlet_tassel_pair(0.09, 0.10, 0.006, 0.010, 0.016, 2, 2, n_seg=10)
    props.append(export_c2_prop_glb("xexp_eternian_ambassador_paiza", p6, [
        {"color": "#e2b548", "metallic": 0.96, "roughness": 0.20},
        {"color": "#4d1a24", "metallic": 0.00, "roughness": 0.34},
        {"color": "#a81d26", "metallic": 0.00, "roughness": 0.48, "pattern": "xanadu/khalat-wheel-brocade", "pat_mix": 0.55},
    ], {"label": "Erehwon Envoys' House Gilt Tiger-Head Diplomatic Paiza Tablet", "hand": "R", "kind": "tool", "people": "xanadu_expats", "culture_label": "Xanadu Foreign Missions", "subset": "Xanadu Expat & Caravan Props"}, tassel_spec=((0.0, -0.14, 0.0), 0.09, 0.10, t1_6, t2_6)))

    # 7. `xan_caravan_route_prayer_pennant` (`R`, `spear`, 2.10 m: y=-0.72..+1.38 brass wind-bell cage + yak-tail tug + 5 wind-horse streamers)
    p7 = gnat.NativePropMesh()
    add_lathe_axis(p7, [(-0.72, 0.005), (-0.68, 0.018), (0.98, 0.016), (1.18, 0.014), (1.34, 0.024), (1.38, 0.004)], n_seg=16, mat_slot=0)
    # Brass wind-bell lantern cage (`y = 1.12 .. 1.32`)
    for k_s in range(6):
        ang = k_s * (math.pi / 3.0)
        pts_c = [(math.cos(ang) * 0.016, 1.12, math.sin(ang) * 0.016), (math.cos(ang) * 0.056, 1.22, math.sin(ang) * 0.056), (math.cos(ang) * 0.016, 1.32, math.sin(ang) * 0.016)]
        add_swept_tube(p7, pts_c, [(0.0045, 0.0045)] * 3, mat_slot=1, n_seg=8)
    # 5 colourful wind-horse silk streamers (`y = 0.56 .. 1.06`)
    for ks in range(5):
        ys = 1.04 - ks * 0.10
        add_swept_tube(p7, [(0.0, ys, 0.016), (0.012, ys - 0.03, 0.14), (-0.010, ys - 0.07, 0.28)], [(0.003, 0.026), (0.0025, 0.022), (0.0015, 0.010)], mat_slot=2, n_seg=8)
    t1_7, t2_7 = make_verlet_tassel_pair(0.14, 0.16, 0.018, 0.030, 0.010, 3, 3, n_seg=12)
    props.append(export_c2_prop_glb("xan_caravan_route_prayer_pennant", p7, [
        {"color": "#6b181e", "metallic": 0.00, "roughness": 0.26},
        {"color": "#dfb248", "metallic": 0.94, "roughness": 0.24},
        {"color": "#df8c24", "metallic": 0.00, "roughness": 0.42, "pattern": "xanadu/cholet-pangden-stripe", "pat_mix": 0.85},
        {"color": "#ede6d6", "metallic": 0.00, "roughness": 0.86},
    ], {"label": "Xanadu Silk-Train Brass Wind-Bell Cage, Yak-Tail Tug & Wind-Horse Pennant", "hand": "R", "kind": "spear", "support": [0.0, -0.34, 0.0, 0.0, 0.34, 0.0], "blade": [1.10, 1.38], "people": "catch_twins_caravaneers", "culture_label": "Catch & Twins Caravaneers", "subset": "Xanadu Expat & Caravan Props"}, tassel_spec=((0.0, 1.11, 0.0), 0.14, 0.16, t1_7, t2_7)))

    # 8. `xan_brick_tea_stamp_adze` (`R`, `axe`, 0.52 m: silver tea-needle pommel + adze cutter + embossed brick-tea wheel)
    p8 = gnat.NativePropMesh()
    add_lathe_axis(p8, [(-0.22, 0.002), (-0.15, 0.008), (-0.13, 0.017), (0.24, 0.016), (0.30, 0.019)], n_seg=16, mat_slot=0)
    add_lathe_axis(p8, [(-0.22, 0.002), (-0.15, 0.0085)], n_seg=12, mat_slot=1)
    # Forged silver-bronze tea-splitting adze blade (`+Z` forward) + counter-stamp hammer poll (`-Z`)
    add_curved_blade(p8, [(0.0, 0.24, 0.015), (0.0, 0.255, 0.075), (0.0, 0.265, 0.125)], [0.022, 0.036, 0.048], [0.016, 0.010, 0.003], edge_dir=(0.0, 1.0, 0.35), mat_slot=1)
    add_lathe_axis(p8, [(0.0, 0.026), (0.042, 0.030), (0.046, 0.004)], n_seg=16, mat_slot=2, offset=(0.0, 0.25, -0.02), scale_xz=(1.0, 1.0))
    # Embossed Longsong brick-tea sample wheel slung on cord at collar
    add_lathe_axis(p8, [(-0.014, 0.046), (0.0, 0.048), (0.014, 0.046)], n_seg=18, mat_slot=3, offset=(0.024, 0.14, -0.032))
    props.append(export_c2_prop_glb("xan_brick_tea_stamp_adze", p8, [
        {"color": "#5e331d", "metallic": 0.00, "roughness": 0.46},
        {"color": "#cfd6de", "metallic": 0.94, "roughness": 0.24},
        {"color": "#dfb248", "metallic": 0.94, "roughness": 0.24},
        {"color": "#362014", "metallic": 0.00, "roughness": 0.84, "pattern": "xanadu/prismarchy-eight-spoke", "pat_mix": 0.42},
    ], {"label": "Longsong & Qiblai Silver-Needle Brick-Tea Splitting Adze & Stamp", "hand": "R", "kind": "axe", "blade": [0.21, 0.30], "people": "catch_twins_caravaneers", "culture_label": "Catch & Twins Caravaneers", "subset": "Xanadu Expat & Caravan Props"}))

    # 9. `car_stair_water_clepsydra_board` (`L`, `tool`, `grip: "flat"`, `upright: [0,1,0]`, sinking tasa ration-bowl timer + 4-Tongue pegboard)
    p9 = gnat.NativePropMesh()
    # Copper outer water basin + inner floating pierced brass *tasa* sinking timer bowl
    add_lathe_axis(p9, [(-0.045, 0.006), (-0.040, 0.068), (0.0, 0.088), (0.038, 0.096), (0.042, 0.088), (0.005, 0.078), (-0.032, 0.060)], n_seg=24, mat_slot=0, offset=(0.0, 0.02, 0.02), flute_amp=0.03, flute_freq=12)
    add_lathe_axis(p9, [(0.008, 0.076), (0.012, 0.004)], n_seg=18, mat_slot=3, offset=(0.0, 0.02, 0.02))
    add_lathe_axis(p9, [(-0.012, 0.004), (-0.008, 0.038), (0.022, 0.046), (0.024, 0.042), (-0.004, 0.034)], n_seg=18, mat_slot=1, offset=(0.0, 0.035, 0.02))
    # Upright 4-Tongue water-share pegboard behind bowl (`z = -0.075`) + 6 tally pegs
    p9.add_box((0.0, 0.095, -0.075), (0.092, 0.095, 0.010), mat_slot=2, bevel=0.004)
    for kp in range(6):
        px = -0.060 + (kp % 3) * 0.060
        py = 0.065 + (kp // 3) * 0.062
        add_swept_tube(p9, [(px, py, -0.075), (px, py, -0.045)], [(0.005, 0.005), (0.004, 0.004)], mat_slot=1, n_seg=8)
    props.append(export_c2_prop_glb("car_stair_water_clepsydra_board", p9, [
        {"color": "#bc6430", "metallic": 0.92, "roughness": 0.28},
        {"color": "#dfb248", "metallic": 0.94, "roughness": 0.24},
        {"color": "#6e4628", "metallic": 0.00, "roughness": 0.56, "pattern": "nomad/sadu-band", "pat_mix": 0.48},
        {"color": "#288ca0", "metallic": 0.06, "roughness": 0.12},
    ], {"label": "Stair Entrepot Sinking-Tasa Water Clepsydra & Four-Tongue Share Board", "hand": "L", "kind": "tool", "grip": "flat", "upright": [0, 1, 0], "people": "catch_twins_caravaneers", "culture_label": "Catch & Twins Caravaneers", "subset": "Xanadu Expat & Caravan Props"}))

    # 10. `car_blaster_copper_cap_crimper` (`L`, `tool`, 0.28 m non-sparking copper blasting-cap crimper pliers & cap drum)
    p10 = gnat.NativePropMesh()
    for sgn in (-1.0, 1.0):
        add_swept_tube(p10, [(sgn * 0.026, -0.12, 0.0), (sgn * 0.016, -0.02, 0.0), (0.0, 0.03, 0.0), (sgn * 0.014, 0.095, 0.0), (sgn * 0.005, 0.145, 0.0)], [(0.008, 0.011), (0.008, 0.011), (0.010, 0.012), (0.008, 0.011), (0.005, 0.008)], mat_slot=0, n_seg=12)
        add_swept_tube(p10, [(sgn * 0.026, -0.12, 0.0), (sgn * 0.018, -0.03, 0.0)], [(0.010, 0.013), (0.010, 0.013)], mat_slot=1, n_seg=10)
    add_lathe_axis(p10, [(-0.014, 0.018), (0.014, 0.018)], n_seg=14, mat_slot=2, offset=(0.0, 0.03, 0.0), scale_xz=(1.0, 0.75))
    # Slung leather-padded copper blasting-cap drum (`z = +0.036`)
    add_lathe_axis(p10, [(-0.035, 0.026), (0.035, 0.026), (0.040, 0.004)], n_seg=16, mat_slot=2, offset=(0.0, -0.02, 0.036))
    props.append(export_c2_prop_glb("car_blaster_copper_cap_crimper", p10, [
        {"color": "#bd6432", "metallic": 0.93, "roughness": 0.27},
        {"color": "#26292e", "metallic": 0.00, "roughness": 0.68},
        {"color": "#d6a63e", "metallic": 0.94, "roughness": 0.24},
    ], {"label": "Geomancer Convoy Non-Sparking Copper Fuse-Cap Crimper & Cap Drum", "hand": "L", "kind": "tool", "people": "catch_twins_caravaneers", "culture_label": "Catch & Twins Caravaneers", "subset": "Xanadu Expat & Caravan Props"}))

    # =======================================================================================================
    # GROUP B: 5 `northern_pass_caravaneers` 1K PBR REPLACEMENT PROPS (replaces 56–84 tri untextured stubs!)
    # =======================================================================================================

    # 11. `car_horn_pane_storm_lantern` (`L`, `tool`, `hang: [0,0,1]`, `hang_clear: [0.07, 0.05, 0.22]`)
    p11 = gnat.NativePropMesh()
    # Bail ring at `[0,0,0]` hanging along `+Z` (`z = 0.0 .. 0.28`) per `hang: [0,0,1]` convention!
    for sgn in (-1.0, 1.0):
        add_swept_tube(p11, [(0.0, 0.0, 0.0), (sgn * 0.048, 0.0, 0.045), (sgn * 0.052, 0.0, 0.105)], [(0.005, 0.005)] * 3, mat_slot=0, n_seg=10)
    # Hexagonal brass storm-cap, translucent horn panes (`z = 0.10 .. 0.23`), & oil fount (`z = 0.23 .. 0.275`)
    for ks in range(6):
        a0 = ks * (math.pi / 3.0)
        add_swept_tube(p11, [(math.cos(a0) * 0.054, math.sin(a0) * 0.054, 0.105), (math.cos(a0) * 0.050, math.sin(a0) * 0.050, 0.235)], [(0.0045, 0.0045)] * 2, mat_slot=0, n_seg=8)
    add_swept_tube(p11, [(0.0, 0.0, 0.075), (0.0, 0.0, 0.105), (0.0, 0.0, 0.112)], [(0.018, 0.018), (0.062, 0.062), (0.056, 0.056)], mat_slot=0, n_seg=18)
    add_swept_tube(p11, [(0.0, 0.0, 0.112), (0.0, 0.0, 0.175), (0.0, 0.0, 0.232)], [(0.046, 0.046), (0.048, 0.048), (0.044, 0.044)], mat_slot=1, n_seg=18)
    add_swept_tube(p11, [(0.0, 0.0, 0.232), (0.0, 0.0, 0.268), (0.0, 0.0, 0.276)], [(0.054, 0.054), (0.056, 0.056), (0.042, 0.042)], mat_slot=2, n_seg=18)
    props.append(export_c2_prop_glb("car_horn_pane_storm_lantern", p11, [
        {"color": "#cfa038", "metallic": 0.94, "roughness": 0.25},
        {"color": "#ffbc42", "metallic": 0.00, "roughness": 0.24, "emissive": "#ff9e24", "emissive_energy": 2.1},
        {"color": "#383d46", "metallic": 0.90, "roughness": 0.34},
    ], {"label": "Northern Pass Brass-Caged Horn-Pane Blizzard Storm Lantern", "hand": "L", "kind": "tool", "grip": "fist", "hang": [0, 0, 1], "hang_clear": [0.07, 0.05, 0.22], "people": "northern_pass_caravaneers", "culture_label": "Northern Pass Caravaneers", "subset": "Northern Pass 1K PBR Replacements"}))

    # 12. `car_brass_ring_yak_goad` (`R`, `mace`, 1.16 m: iron-shod ash shaft + jingling brass pass-rings + yak-hair tassel)
    p12 = gnat.NativePropMesh()
    add_lathe_axis(p12, [(-0.36, 0.005), (-0.34, 0.019), (0.58, 0.016), (0.72, 0.020), (0.80, 0.003)], n_seg=16, mat_slot=0)
    add_lathe_axis(p12, [(0.68, 0.021), (0.74, 0.015), (0.80, 0.003)], n_seg=14, mat_slot=1)
    add_swept_tube(p12, [(0.0, 0.69, 0.016), (0.0, 0.72, 0.056), (0.0, 0.67, 0.072)], [(0.008, 0.008), (0.006, 0.006), (0.003, 0.003)], mat_slot=1, n_seg=10)
    for yr in (0.58, 0.62, 0.66):
        add_lathe_axis(p12, [(yr - 0.006, 0.028), (yr, 0.032), (yr + 0.006, 0.028)], n_seg=18, mat_slot=2)
    t1_12, t2_12 = make_verlet_tassel_pair(0.10, 0.11, 0.010, 0.016, 0.008, 3, 3, n_seg=10)
    props.append(export_c2_prop_glb("car_brass_ring_yak_goad", p12, [
        {"color": "#694326", "metallic": 0.00, "roughness": 0.50},
        {"color": "#484f59", "metallic": 0.91, "roughness": 0.30},
        {"color": "#d9aa3c", "metallic": 0.94, "roughness": 0.24},
        {"color": "#9e2422", "metallic": 0.00, "roughness": 0.78},
    ], {"label": "Cempu & Serai Jingling Brass-Ringed Highland Yak Goad", "hand": "R", "kind": "mace", "blade": [0.64, 0.80], "support": [0.0, -0.18, 0.0, 0.0, 0.24, 0.0], "people": "northern_pass_caravaneers", "culture_label": "Northern Pass Caravaneers", "subset": "Northern Pass 1K PBR Replacements"}, tassel_spec=((0.0, 0.57, 0.0), 0.10, 0.11, t1_12, t2_12)))

    # 13. `car_waxed_waybill_scroll_tube` (`L`, `tool`, `grip: "flat"`, `upright: [1,0,0]`, 0.38 m waxed leather & brass tube + wax seal)
    p13 = gnat.NativePropMesh()
    add_lathe_axis(p13, [(-0.18, 0.005), (-0.165, 0.026), (0.14, 0.026), (0.15, 0.029), (0.195, 0.029), (0.205, 0.005)], n_seg=22, mat_slot=0)
    for yb in (-0.15, 0.0, 0.145):
        add_lathe_axis(p13, [(yb - 0.010, 0.0285), (yb, 0.030), (yb + 0.010, 0.0285)], n_seg=22, mat_slot=1)
    add_lathe_axis(p13, [(-0.006, 0.022), (0.0, 0.025), (0.006, 0.022)], n_seg=16, mat_slot=2, offset=(0.028, 0.04, 0.0), scale_xz=(0.3, 1.0))
    add_swept_tube(p13, [(0.0, -0.14, -0.028), (0.0, 0.0, -0.052), (0.0, 0.14, -0.028)], [(0.004, 0.011)] * 3, mat_slot=0, n_seg=8)
    props.append(export_c2_prop_glb("car_waxed_waybill_scroll_tube", p13, [
        {"color": "#5c391e", "metallic": 0.00, "roughness": 0.38, "pattern": "nomad/lining-muted", "pat_mix": 0.36},
        {"color": "#d4a438", "metallic": 0.94, "roughness": 0.24},
        {"color": "#9e1e22", "metallic": 0.00, "roughness": 0.32},
    ], {"label": "Pioneer & Pass Waxed-Hide Waybill Scroll Cylinder & Brass Seal", "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0], "people": "northern_pass_caravaneers", "culture_label": "Northern Pass Caravaneers", "subset": "Northern Pass 1K PBR Replacements"}))

    # 14. `car_woven_nosebag_oats` (`L`, `tool`, `hang: [0,0,1]`, hanging woven hemp-and-leather pack-beast oat nosebag)
    p14 = gnat.NativePropMesh()
    for sgn in (-1.0, 1.0):
        add_swept_tube(p14, [(0.0, 0.0, 0.0), (sgn * 0.072, 0.0, 0.065), (sgn * 0.082, 0.0, 0.135)], [(0.005, 0.010)] * 3, mat_slot=1, n_seg=8)
    # Bag body extending down `+Z` (`z = 0.12 .. 0.31`) + golden highland oats mound inside rim
    add_swept_tube(p14, [(0.0, 0.0, 0.125), (0.0, 0.0, 0.185), (0.0, 0.0, 0.265), (0.0, 0.0, 0.305)], [(0.088, 0.078), (0.096, 0.086), (0.088, 0.078), (0.072, 0.064)], mat_slot=0, n_seg=20, flute_amp=0.04, flute_freq=9)
    add_swept_tube(p14, [(0.0, 0.0, 0.255), (0.0, 0.0, 0.312)], [(0.090, 0.080), (0.068, 0.060)], mat_slot=1, n_seg=20)
    add_swept_tube(p14, [(0.0, 0.0, 0.132), (0.0, 0.0, 0.148)], [(0.080, 0.070), (0.032, 0.028)], mat_slot=2, n_seg=16)
    props.append(export_c2_prop_glb("car_woven_nosebag_oats", p14, [
        {"color": "#b59b6d", "metallic": 0.00, "roughness": 0.88, "pattern": "nomad/sadu-band", "pat_mix": 0.45},
        {"color": "#59381f", "metallic": 0.00, "roughness": 0.48},
        {"color": "#d6b15c", "metallic": 0.00, "roughness": 0.76},
    ], {"label": "Highland Teamster Sadu-Woven Hemp & Leather Oat Nosebag", "hand": "L", "kind": "tool", "grip": "fist", "hang": [0, 0, 1], "people": "northern_pass_caravaneers", "culture_label": "Northern Pass Caravaneers", "subset": "Northern Pass 1K PBR Replacements"}))

    # 15. `car_corded_burlap_bale_sack` (`L`, `tool`, `hang: [0,0,1]`, corded contraband burlap bale sack w/ neck knot & lead seal)
    p15 = gnat.NativePropMesh()
    add_swept_tube(p15, [(0.0, 0.0, -0.02), (0.0, 0.0, 0.035), (0.0, 0.0, 0.085), (0.0, 0.0, 0.18), (0.0, 0.0, 0.29), (0.0, 0.0, 0.36)], [(0.048, 0.038), (0.030, 0.028), (0.085, 0.075), (0.118, 0.098), (0.112, 0.092), (0.072, 0.058)], mat_slot=0, n_seg=20, flute_amp=0.05, flute_freq=7)
    for zc in (0.035, 0.15, 0.26):
        rc = 0.034 if zc < 0.06 else 0.116
        add_swept_tube(p15, [(0.0, 0.0, zc - 0.009), (0.0, 0.0, zc + 0.009)], [(rc, rc * 0.84)] * 2, mat_slot=1, n_seg=18)
    p15.add_box((0.0, 0.042, 0.055), (0.016, 0.008, 0.016), mat_slot=2, bevel=0.003)
    props.append(export_c2_prop_glb("car_corded_burlap_bale_sack", p15, [
        {"color": "#9c8259", "metallic": 0.00, "roughness": 0.90, "pattern": "nomad/lining-muted", "pat_mix": 0.38},
        {"color": "#5e4326", "metallic": 0.00, "roughness": 0.78},
        {"color": "#6b737d", "metallic": 0.85, "roughness": 0.38},
    ], {"label": "Scree-Pass Corded Contraband Burlap Bale-Sack & Lead Tally Seal", "hand": "L", "kind": "tool", "grip": "fist", "hang": [0, 0, 1], "people": "northern_pass_caravaneers", "culture_label": "Northern Pass Caravaneers", "subset": "Northern Pass 1K PBR Replacements"}))

    # =======================================================================================================
    # GROUP C: 7 SCULPTED 1K PBR QUALITY REBUILDS (1,800–3,400 TRIS EACH!)
    # =======================================================================================================

    # 16. `car_two_horns_split_tally` (`L`, `tool`, `grip: "flat"`, `upright: [1,0,0]`, `slots: {"Slot_Half_0": "tally_counterfoil"}`, ~2,650 tris)
    p16 = gnat.NativePropMesh()
    p16_half = gnat.NativePropMesh()
    # Sculpted juniper split-tally stock (`x <= 0`) & detachable foil (`Slot_Half_0`) w/ 3D V-cut debt notches
    st_pts = [(-0.011, -0.18 + 0.015 * i, 0.0) for i in range(25)]
    st_rads = [(0.010, 0.019 - (0.0065 if (i % 2 == 1 and 3 <= i <= 21) else 0.0)) for i in range(25)]
    add_swept_tube(p16, st_pts, st_rads, mat_slot=0, n_seg=18)
    fl_pts = [(0.0, -0.16 + 0.015 * i, 0.0) for i in range(21)]
    fl_rads = [(0.0095, 0.0185 - (0.0065 if (i % 2 == 1 and 2 <= i <= 18) else 0.0)) for i in range(21)]
    add_swept_tube(p16_half, fl_pts, fl_rads, mat_slot=0, n_seg=16)
    # Spiral annulated curved ibex-horn guide whistle lashed on `-Z`
    wh_pts = [(-0.012, -0.09 + 0.020 * i, -0.026 - 0.016 * math.sin(i * 0.35)) for i in range(12)]
    wh_rads = [(0.017 - 0.0010 * i, 0.017 - 0.0010 * i) for i in range(12)]
    add_swept_tube(p16, wh_pts, wh_rads, mat_slot=1, n_seg=22, flute_amp=0.12, flute_freq=8, twist_rad=10.0)
    # Helical brass binding wire & stamped crimson Two-Horns wax bulla
    add_helical_cord(p16, lambda t: (math.cos(t * 18.0) * 0.024, -0.13 + 0.05 * t, math.sin(t * 18.0) * 0.024), 22, 0.0032, mat_slot=2, n_seg=10)
    add_lathe_axis(p16, [(-0.007, 0.022), (0.0, 0.025), (0.007, 0.022)], n_seg=24, mat_slot=3, offset=(-0.024, -0.11, 0.0), scale_xz=(0.35, 1.0))
    assert 1800 <= prop_tri_count(p16, [p16_half]) <= 3400, f"car_two_horns_split_tally tris={prop_tri_count(p16, [p16_half])}"
    props.append(export_c2_prop_glb(
        "car_two_horns_split_tally", p16,
        [
            {"color": "#c49a62", "metallic": 0.00, "roughness": 0.52, "pattern": "xanadu/two-horns-brocade", "pat_mix": 0.25},
            {"color": "#38281c", "metallic": 0.00, "roughness": 0.36},
            {"color": "#d8a83c", "metallic": 0.94, "roughness": 0.24},
            {"color": "#9c1e22", "metallic": 0.00, "roughness": 0.30},
        ],
        {
            "label": "Brotherhood of the Two Horns Notched Juniper Split-Tally & Ibex Whistle",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "slots": {"Slot_Half_0": "tally_counterfoil"},
            "people": "catch_twins_caravaneers", "culture_label": "Catch & Twins Caravaneers",
            "subset": "Catch, Bowl & Stalker Frontier Props",
        },
        stage_nodes=[("Slot_Half_0", p16_half, (0.017, 0.036, 0.0), {"slot": "half_0", "prop_id": "tally_counterfoil"})],
    ))

    # 17. `car_bore_diver_lamp_hook` (`R`, `tool`, 0.62 m hexagonal titanium-ceramic cold-cathode bore-diver lamp + forged pry-claw, ~2,550 tris)
    p17 = gnat.NativePropMesh()
    add_lathe_axis(p17, [(-0.22, 0.005), (-0.20, 0.021), (-0.15, 0.018), (-0.08, 0.017), (0.0, 0.018), (0.08, 0.017), (0.13, 0.022), (0.15, 0.038), (0.17, 0.042)], n_seg=28, mat_slot=0, flute_amp=0.05, flute_freq=8)
    # Refractive cold-cathode cyan sleeve (`y = 0.17 .. 0.33`) + hexagonal white-alloy cage (`6` struts + 4 guard rings)
    add_lathe_axis(p17, [(0.17, 0.026), (0.21, 0.029), (0.25, 0.031), (0.29, 0.029), (0.33, 0.026)], n_seg=28, mat_slot=2, flute_amp=0.06, flute_freq=12)
    add_lathe_axis(p17, [(0.33, 0.042), (0.355, 0.036), (0.37, 0.016)], n_seg=28, mat_slot=1)
    for yr in (0.168, 0.222, 0.278, 0.332):
        add_lathe_axis(p17, [(yr - 0.006, 0.044), (yr, 0.047), (yr + 0.006, 0.044)], n_seg=28, mat_slot=3)
    for ks in range(6):
        ang = ks * (math.pi / 3.0)
        add_swept_tube(p17, [(math.cos(ang) * 0.045, 0.168, math.sin(ang) * 0.045), (math.cos(ang) * 0.046, 0.250, math.sin(ang) * 0.046), (math.cos(ang) * 0.045, 0.332, math.sin(ang) * 0.045)], [(0.0045, 0.0045)] * 3, mat_slot=1, n_seg=14)
    # Forged high-alloy salvage pry-claw & hook sweeping forward (`+Z`) at apex (`y = 0.36 .. 0.43`)
    claw_pts = [(0.0, 0.35, 0.0), (0.0, 0.385, 0.010), (0.0, 0.415, 0.036), (0.0, 0.425, 0.068), (0.0, 0.390, 0.098)]
    add_swept_tube(p17, claw_pts, [(0.015, 0.015), (0.014, 0.016), (0.012, 0.016), (0.009, 0.014), (0.003, 0.008)], mat_slot=1, n_seg=18)
    assert 1800 <= prop_tri_count(p17) <= 3400, f"car_bore_diver_lamp_hook tris={prop_tri_count(p17)}"
    props.append(export_c2_prop_glb("car_bore_diver_lamp_hook", p17, [
        {"color": "#2b2f36", "metallic": 0.00, "roughness": 0.62},
        {"color": "#e8eef4", "metallic": 0.89, "roughness": 0.22},
        {"color": "#32e2ff", "metallic": 0.05, "roughness": 0.12, "emissive": "#24d8ff", "emissive_energy": 2.4},
        {"color": "#d4a238", "metallic": 0.94, "roughness": 0.24},
    ], {"label": "Stair Bore-Diver Ancient Cold-Cell Glow-Cage & Insulated Pry-Hook", "hand": "R", "kind": "tool", "grip": "fist", "people": "catch_twins_caravaneers", "culture_label": "Catch & Twins Caravaneers", "subset": "Catch, Bowl & Stalker Frontier Props"}))

    # 18. `car_lung_salt_chunk` (`L`, `tool`, `grip: "wide"`, `edible` food `Bite_0/1/2` + `Bite_Pos`, hexagonal pearlescent brucite cleavage plates, ~2,350 tris)
    p18_base = gnat.NativePropMesh()
    add_lathe_axis(p18_base, [(-0.058, 0.005), (-0.052, 0.036), (-0.032, 0.044), (-0.008, 0.047), (0.015, 0.049), (0.022, 0.043)], n_seg=28, mat_slot=1, flute_amp=0.06, flute_freq=6)
    add_helical_cord(p18_base, lambda t: (math.cos(t * 14.0) * 0.048, -0.042 + 0.045 * t, math.sin(t * 14.0) * 0.048), 20, 0.0035, mat_slot=1, n_seg=10)
    b18_stages = []
    for st_i, (st_nm, y_lo, y_hi, r_w) in enumerate([("Bite_0", 0.088, 0.132, 0.036), ("Bite_1", 0.050, 0.092, 0.042), ("Bite_2", 0.012, 0.054, 0.045)]):
        bm = gnat.NativePropMesh()
        for cx, cz, sc in ((0.0, 0.0, 1.0), (0.018, 0.014, 0.62), (-0.019, 0.010, 0.58), (0.010, -0.018, 0.55), (-0.014, -0.015, 0.52)):
            add_lathe_axis(bm, [(y_lo, 0.003), (y_lo + 0.006, r_w * sc), (0.5 * (y_lo + y_hi), r_w * sc * 0.98), (y_hi - 0.007, r_w * sc * 0.90), (y_hi, 0.003)], n_seg=14, mat_slot=0, offset=(cx, 0.0, cz), flute_amp=0.10, flute_freq=6)
        b18_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    assert 1800 <= prop_tri_count(p18_base, [s[1] for s in b18_stages]) <= 3400, f"car_lung_salt_chunk tris={prop_tri_count(p18_base, [s[1] for s in b18_stages])}"
    props.append(export_c2_prop_glb(
        "car_lung_salt_chunk", p18_base,
        [
            {"color": "#e8f4f2", "metallic": 0.06, "roughness": 0.16, "pattern": "xanadu/moonglass-opal", "pat_mix": 0.35},
            {"color": "#4f6148", "metallic": 0.00, "roughness": 0.84},
        ],
        {
            "label": "White Gills Translucent Brucite Lag-Solt (Lung-Salt) Hypoxia Crystal",
            "hand": "L", "kind": "tool", "grip": "wide", "point": [0.038, 0.110, -0.001],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "catch_twins_caravaneers", "culture_label": "Catch & Twins Caravaneers",
            "subset": "Catch, Bowl & Stalker Frontier Props",
        },
        stage_nodes=b18_stages,
        marker_nodes=[("Bite_Pos", (0.038, 0.110, -0.001), {"socket": "Bite_Pos"})],
    ))

    # 19. `dasri_halite_slab` (`L`, `tool`, `grip: "wide"`, crystalline pink-white Solta halite + 3D helical palm-bast cordage & Jabal stamp, ~2,550 tris)
    p19 = gnat.NativePropMesh()
    # Sculpted multi-stepped crystalline pink-white Solta halite slab + 4 3D helical palm-bast cordage loops + Jabal stamp
    slab_pts = [(0.0, -0.11 + 0.028 * i, 0.0) for i in range(11)]
    slab_rads = [(0.090 + 0.004 * math.sin(i * 1.1), 0.029 + 0.002 * math.cos(i * 1.3)) for i in range(11)]
    add_swept_tube(p19, slab_pts, slab_rads, mat_slot=0, n_seg=20, flute_amp=0.05, flute_freq=8)
    for dy_c in (-0.055, 0.115):
        add_helical_cord(p19, lambda t, y0=dy_c: (math.cos(t * 2.0 * math.pi) * 0.098, y0 + 0.005 * math.sin(t * 12.0), math.sin(t * 2.0 * math.pi) * 0.034), 24, 0.0055, mat_slot=1, n_seg=12)
    for dx_c in (-0.048, 0.048):
        add_helical_cord(p19, lambda t, x0=dx_c: (x0, 0.03 + math.cos(t * 2.0 * math.pi) * 0.146, math.sin(t * 2.0 * math.pi) * 0.035), 24, 0.0055, mat_slot=1, n_seg=12)
    add_lathe_axis(p19, [(-0.006, 0.003), (-0.004, 0.028), (0.0, 0.032), (0.004, 0.028), (0.006, 0.003)], n_seg=24, mat_slot=2, offset=(0.0, 0.03, 0.033), scale_xz=(1.0, 0.32))
    assert 1800 <= prop_tri_count(p19) <= 3400, f"dasri_halite_slab tris={prop_tri_count(p19)}"
    props.append(export_c2_prop_glb("dasri_halite_slab", p19, [
        {"color": "#e8c4be", "metallic": 0.04, "roughness": 0.22, "pattern": "dasri/juss-qamariya-hirz", "pat_mix": 0.22},
        {"color": "#b89b6a", "metallic": 0.00, "roughness": 0.84},
        {"color": "#9b1f1d", "metallic": 0.00, "roughness": 0.34},
    ], {"label": "Train of Jabal Corded Pink-White Crystalline Solta Halite Slab", "hand": "L", "kind": "tool", "grip": "wide", "people": "dasri", "culture_label": "Dasri", "subset": "Catch, Bowl & Stalker Frontier Props"}))

    # 20. `dasri_halite_adze` (`R`, `tool`, `blade: [0.32, 0.44]`, rawhide-lashed socketed bronze/steel salt-quarrying adze, ~2,450 tris)
    p20 = gnat.NativePropMesh()
    add_lathe_axis(p20, [(-0.16, 0.005), (-0.14, 0.020), (-0.08, 0.016), (0.08, 0.016), (0.22, 0.017), (0.34, 0.018), (0.42, 0.021), (0.44, 0.006)], n_seg=26, mat_slot=0, flute_amp=0.03, flute_freq=6)
    add_helical_cord(p20, lambda t: (math.cos(t * 22.0) * 0.023, 0.33 + 0.085 * t, math.sin(t * 22.0) * 0.025), 34, 0.0045, mat_slot=2, n_seg=12)
    add_helical_cord(p20, lambda t: (math.cos(t * 18.0) * 0.019, -0.05 + 0.12 * t, math.sin(t * 18.0) * 0.019), 28, 0.0038, mat_slot=2, n_seg=10)
    add_curved_blade(p20, [(0.0, 0.38, 0.018), (0.0, 0.372, 0.052), (0.0, 0.360, 0.095), (0.0, 0.345, 0.128), (0.0, 0.332, 0.150)], [0.022, 0.030, 0.042, 0.050, 0.055], [0.018, 0.015, 0.011, 0.007, 0.003], edge_dir=(0.0, -0.85, 0.52), mat_slot=1)
    add_swept_tube(p20, [(0.0, 0.38, -0.018), (0.0, 0.377, -0.055), (0.0, 0.373, -0.090), (0.0, 0.368, -0.118)], [(0.016, 0.016), (0.013, 0.013), (0.009, 0.009), (0.003, 0.003)], mat_slot=1, n_seg=16)
    assert 1800 <= prop_tri_count(p20) <= 3400, f"dasri_halite_adze tris={prop_tri_count(p20)}"
    props.append(export_c2_prop_glb("dasri_halite_adze", p20, [
        {"color": "#6e4726", "metallic": 0.00, "roughness": 0.52},
        {"color": "#b86834", "metallic": 0.92, "roughness": 0.28},
        {"color": "#c9a472", "metallic": 0.00, "roughness": 0.66},
    ], {"label": "Solta & Jabal Rawhide-Lashed Salt-Crust Quarrying Adze", "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.32, 0.44], "people": "dasri", "culture_label": "Dasri", "subset": "Catch, Bowl & Stalker Frontier Props"}))

    # 21. `dasri_qishr_jebena_pot` (`R`, `tool`, `upright: [0,1,0]`, 36-sided repousse tinned-copper & brass spiced qishr coffee ewer, ~2,450 tris)
    p21 = gnat.NativePropMesh()
    jeb_prof = [
        (-0.115, 0.004), (-0.110, 0.042), (-0.098, 0.036), (-0.078, 0.062), (-0.052, 0.082), (-0.020, 0.088),
        (0.015, 0.078), (0.048, 0.048), (0.075, 0.030), (0.112, 0.028), (0.145, 0.042), (0.156, 0.034),
        (0.176, 0.026), (0.196, 0.008), (0.208, 0.003),
    ]
    add_lathe_axis(p21, jeb_prof, n_seg=36, mat_slot=0, offset=(0.0, 0.0, 0.092), flute_amp=0.055, flute_freq=18)
    for yb, rb in ((-0.098, 0.040), (0.065, 0.035), (0.148, 0.044)):
        add_lathe_axis(p21, [(yb - 0.006, rb * 0.95), (yb, rb), (yb + 0.006, rb * 0.95)], n_seg=36, mat_slot=1, offset=(0.0, 0.0, 0.092))
    spout_pts = [(0.0, -0.035, 0.168), (0.0, 0.0, 0.198), (0.0, 0.048, 0.218), (0.0, 0.102, 0.230), (0.0, 0.148, 0.246)]
    add_swept_tube(p21, spout_pts, [(0.020, 0.020), (0.017, 0.017), (0.014, 0.014), (0.011, 0.011), (0.008, 0.010)], mat_slot=1, n_seg=20)
    hdl_pts = [(0.0, 0.125, 0.064), (0.0, 0.088, 0.014), (0.0, 0.042, 0.002), (0.0, 0.0, 0.0), (0.0, -0.042, 0.006), (0.0, -0.068, 0.034)]
    add_swept_tube(p21, hdl_pts, [(0.008, 0.012)] * 6, mat_slot=1, n_seg=18)
    assert 1800 <= prop_tri_count(p21) <= 3400, f"dasri_qishr_jebena_pot tris={prop_tri_count(p21)}"
    props.append(export_c2_prop_glb("dasri_qishr_jebena_pot", p21, [
        {"color": "#c8ced4", "metallic": 0.93, "roughness": 0.24, "pattern": "dasri/juss-qamariya-hirz", "pat_mix": 0.28},
        {"color": "#cf9532", "metallic": 0.94, "roughness": 0.23},
    ], {"label": "Jabal Hammered Tinned-Copper & Brass Spiced Qishr Coffee Ewer", "hand": "R", "kind": "tool", "grip": "fist", "upright": [0, 1, 0], "people": "dasri", "culture_label": "Dasri", "subset": "Catch, Bowl & Stalker Frontier Props"}))

    # 22. `dasri_qishr_cup` (`L`, `tool`, `grip: "flat"`, `upright: [0,1,0]`, `point: [0.073, 0.048, -0.029]`, `Sip_0/1/2` + `Sip_Pos`, ~2,350 tris)
    p22 = gnat.NativePropMesh()
    cup_prof = [
        (-0.044, 0.003), (-0.040, 0.028), (-0.034, 0.024), (-0.026, 0.020), (-0.014, 0.034),
        (0.005, 0.041), (0.028, 0.046), (0.048, 0.048), (0.050, 0.044), (0.028, 0.041),
        (0.004, 0.036), (-0.018, 0.028), (-0.024, 0.003),
    ]
    add_lathe_axis(p22, cup_prof, n_seg=36, mat_slot=0, offset=(0.036, 0.0, 0.0), flute_amp=0.03, flute_freq=12)
    zarf_prof = [
        (-0.042, 0.004), (-0.038, 0.030), (-0.028, 0.022), (-0.012, 0.037),
        (0.004, 0.043), (0.018, 0.0455), (0.020, 0.043), (0.004, 0.040), (-0.016, 0.033),
    ]
    add_lathe_axis(p22, zarf_prof, n_seg=36, mat_slot=1, offset=(0.036, 0.0, 0.0), flute_amp=0.06, flute_freq=12)
    add_lathe_axis(p22, [(-0.048, 0.004), (-0.045, 0.056), (-0.041, 0.062), (-0.039, 0.058), (-0.043, 0.030)], n_seg=32, mat_slot=1, offset=(0.036, 0.0, 0.0))
    s22_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.041, 0.042), ("Sip_1", 0.022, 0.039), ("Sip_2", 0.002, 0.033)]):
        sm_q = gnat.NativePropMesh()
        add_lathe_axis(sm_q, [(-0.002, 0.002), (-0.001, 0.55 * sr_l), (0.0, sr_l), (0.001, 0.55 * sr_l), (0.002, 0.002)], n_seg=24, mat_slot=2)
        s22_stages.append((snm, sm_q, (0.036, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    assert 1800 <= prop_tri_count(p22, [s[1] for s in s22_stages]) <= 3400, f"dasri_qishr_cup tris={prop_tri_count(p22, [s[1] for s in s22_stages])}"
    props.append(export_c2_prop_glb(
        "dasri_qishr_cup", p22,
        [
            {"color": "#ede6d8", "metallic": 0.02, "roughness": 0.20, "pattern": "dasri/juss-qamariya-hirz", "pat_mix": 0.25},
            {"color": "#d49e36", "metallic": 0.94, "roughness": 0.24},
            {"color": "#6e3818", "metallic": 0.02, "roughness": 0.12},
        ],
        {
            "label": "Jabal Carved Gypsum-Alabaster Cup of Spiced Ginger Qishr",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [0, 1, 0], "point": [0.073, 0.048, -0.029],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "dasri", "culture_label": "Dasri", "subset": "Catch, Bowl & Stalker Frontier Props",
        },
        stage_nodes=s22_stages,
        marker_nodes=[("Sip_Pos", (0.073, 0.048, -0.029), {"socket": "Sip_Pos"})],
    ))

    # =======================================================================================================
    # GROUP D: 16 CLUSTER 2 NET-NEW HAND PROPS, WEAPONS, SHEATH & SNOUT-SAFE EDIBLES
    # =======================================================================================================

    # 23. `msh_dasri_silver_jambiya` (`R`, `sword`/`dagger`, `sheath: "msh_dasri_jambiya_sheath"`, curved Yemeni/Jabal silver-niello jambiya)
    p23 = gnat.NativePropMesh()
    # Waisted ibex-horn & silver-coin hilt (`y = -0.09 .. +0.055`) + double-edged medial-ribbed curved blade (`y = 0.055 .. 0.34`, belly `+Z`)
    add_lathe_axis(p23, [(-0.090, 0.004), (-0.082, 0.026), (-0.055, 0.015), (0.025, 0.014), (0.048, 0.028), (0.056, 0.024)], n_seg=20, mat_slot=0, scale_xz=(0.68, 1.15))
    for yr in (-0.078, 0.0, 0.048):
        add_lathe_axis(p23, [(yr - 0.006, 0.026), (yr, 0.029), (yr + 0.006, 0.026)], n_seg=20, mat_slot=1, scale_xz=(0.72, 1.18))
    jam_pts = [(0.0, 0.055, 0.0), (0.0, 0.135, 0.006), (0.0, 0.215, 0.024), (0.0, 0.285, 0.062), (0.0, 0.335, 0.112)]
    add_curved_blade(p23, jam_pts, [0.026, 0.024, 0.020, 0.013, 0.002], [0.011, 0.010, 0.008, 0.005, 0.0015], edge_dir=(0.0, -0.25, 1.0), mat_slot=2)
    props.append(export_c2_prop_glb("msh_dasri_silver_jambiya", p23, [
        {"color": "#382416", "metallic": 0.00, "roughness": 0.32},
        {"color": "#cfd4da", "metallic": 0.95, "roughness": 0.22, "pattern": "dasri/juss-qamariya-hirz", "pat_mix": 0.25},
        {"color": "#dfe4ea", "metallic": 0.96, "roughness": 0.19},
    ], {"label": "Jabal Horn-Hilt & Silver-Niello Curved Jambiya Dagger", "hand": "R", "kind": "sword", "blade": [0.055, 0.34], "sheath": "msh_dasri_jambiya_sheath", "people": "dasri", "culture_label": "Dasri", "subset": "Cluster 2 Hand Props & Arms"}))

    # 24. `msh_dasri_jambiya_sheath` (`L`, `sheath`, `for_weapon: "msh_dasri_silver_jambiya"`, mouth `[0, 0.04, 0]`, J-hook chape down `-Y` toward `+Z`)
    p24 = gnat.NativePropMesh()
    sh_pts = [(0.0, 0.042, 0.0), (0.0, -0.055, 0.008), (0.0, -0.145, 0.032), (0.0, -0.205, 0.088), (0.0, -0.165, 0.148), (0.0, -0.105, 0.168)]
    sh_rads = [(0.016, 0.030), (0.015, 0.027), (0.013, 0.023), (0.011, 0.018), (0.009, 0.013), (0.005, 0.006)]
    add_swept_tube(p24, sh_pts, sh_rads, mat_slot=0, n_seg=18)
    add_swept_tube(p24, sh_pts[:3], [(0.0175, 0.0315), (0.0165, 0.0285), (0.0145, 0.0245)], mat_slot=1, n_seg=18)
    add_swept_tube(p24, sh_pts[3:], [(0.012, 0.019), (0.010, 0.014), (0.006, 0.007)], mat_slot=2, n_seg=16)
    props.append(export_c2_prop_glb("msh_dasri_jambiya_sheath", p24, [
        {"color": "#cfd4da", "metallic": 0.94, "roughness": 0.23, "pattern": "dasri/juss-qamariya-hirz", "pat_mix": 0.30},
        {"color": "#8c1d1e", "metallic": 0.00, "roughness": 0.44, "pattern": "nomad/sadu-band", "pat_mix": 0.55},
        {"color": "#d49a34", "metallic": 0.94, "roughness": 0.24},
    ], {"label": "Jabal Silver-Filigree & Sadu-Wrapped Jambiya J-Hook Sheath", "hand": "L", "kind": "sheath", "for_weapon": "msh_dasri_silver_jambiya", "people": "dasri", "culture_label": "Dasri", "subset": "Cluster 2 Hand Props & Arms"}))

    # 25. `dasri_herd_goad_stick` (`R`, `mace`/`tool`, 1.24 m tamarisk camel-and-goat herding mahjan crook w/ sadu tassel)
    p25 = gnat.NativePropMesh()
    add_lathe_axis(p25, [(-0.42, 0.005), (-0.40, 0.016), (0.64, 0.015), (0.72, 0.018)], n_seg=16, mat_slot=0)
    crook_pts = [(0.0, 0.71, 0.0), (0.0, 0.80, 0.024), (0.0, 0.82, 0.072), (0.0, 0.76, 0.105)]
    add_swept_tube(p25, crook_pts, [(0.016, 0.016), (0.014, 0.014), (0.012, 0.012), (0.008, 0.008)], mat_slot=0, n_seg=14)
    for yr in (-0.12, 0.12, 0.70):
        add_lathe_axis(p25, [(yr - 0.018, 0.0175), (yr + 0.018, 0.0175)], n_seg=16, mat_slot=1)
    t1_25, t2_25 = make_verlet_tassel_pair(0.09, 0.10, 0.008, 0.013, 0.007, 2, 2, n_seg=10)
    props.append(export_c2_prop_glb("dasri_herd_goad_stick", p25, [
        {"color": "#734a28", "metallic": 0.00, "roughness": 0.56},
        {"color": "#bc6430", "metallic": 0.92, "roughness": 0.28},
        {"color": "#9b1f1d", "metallic": 0.00, "roughness": 0.82, "pattern": "nomad/sadu-band", "pat_mix": 0.65},
    ], {"label": "Qabila Tamarisk-Wood & Copper Camel-Herding Mahjan Stick", "hand": "R", "kind": "mace", "blade": [0.68, 0.82], "support": [0.0, -0.22, 0.0, 0.0, 0.24, 0.0], "people": "dasri", "culture_label": "Dasri", "subset": "Cluster 2 Hand Props & Arms"}, tassel_spec=((0.0, 0.68, 0.0), 0.09, 0.10, t1_25, t2_25)))

    # 26. `dasri_tannur_date_flatbread` (`L`, `tool`, `grip: "wide"`, `EAT.by_people.dasri`: blistered tannur flatbread w/ pressed date-paste)
    p26 = gnat.NativePropMesh()
    # Palm-frond woven napkin cuff at `[0,0,0]` + progressive 3-bite flatbread wedges extending toward `+Z/+Y`
    add_swept_tube(p26, [(0.0, -0.025, -0.01), (0.0, 0.015, 0.02)], [(0.048, 0.018), (0.054, 0.020)], mat_slot=2, n_seg=16)
    b26_stages = []
    for st_i, (st_nm, z0, z1, hw) in enumerate([("Bite_0", 0.082, 0.128, 0.048), ("Bite_1", 0.044, 0.086, 0.058), ("Bite_2", 0.010, 0.048, 0.056)]):
        bm = gnat.NativePropMesh()
        add_swept_tube(bm, [(0.0, 0.012, z0), (0.0, 0.018, 0.5 * (z0 + z1)), (0.0, 0.022, z1)], [(hw, 0.011), (hw * 1.04, 0.012), (hw * 0.78, 0.009)], mat_slot=0, n_seg=16, flute_amp=0.08, flute_freq=7)
        add_swept_tube(bm, [(0.0, 0.023, z0 + 0.006), (0.0, 0.028, z1 - 0.008)], [(hw * 0.55, 0.005), (hw * 0.42, 0.004)], mat_slot=1, n_seg=12)
        b26_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(export_c2_prop_glb(
        "dasri_tannur_date_flatbread", p26,
        [
            {"color": "#cf9852", "metallic": 0.00, "roughness": 0.78},
            {"color": "#5e2912", "metallic": 0.00, "roughness": 0.38},
            {"color": "#b89c64", "metallic": 0.00, "roughness": 0.82, "pattern": "nomad/sadu-band", "pat_mix": 0.35},
        ],
        {
            "label": "Dasri Blistered Tannur Flatbread Topped with Pressed Oasis Dates",
            "hand": "L", "kind": "tool", "grip": "wide", "point": [0.044, 0.017, 0.100], "point_l": [0.044, 0.017, 0.100],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "dasri", "culture_label": "Dasri", "subset": "Cluster 2 Hand Props & Arms",
        },
        stage_nodes=b26_stages,
        marker_nodes=[("Bite_Pos", (0.044, 0.017, 0.100), {"socket": "Bite_Pos"})],
    ))

    # 27. `abyss_saltrice_fish_skewer` (`L`, `tool`, `grip: "fist"`, `EAT.by_people.tabisti`: charred marsh-fish & sticky salt-rice cakes on totora skewer)
    p27 = gnat.NativePropMesh()
    add_lathe_axis(p27, [(-0.08, 0.003), (-0.06, 0.009), (0.06, 0.007), (0.24, 0.003)], n_seg=12, mat_slot=0)
    b27_stages = []
    for st_i, (st_nm, yc, is_fish) in enumerate([("Bite_0", 0.195, True), ("Bite_1", 0.135, False), ("Bite_2", 0.078, True)]):
        bm = gnat.NativePropMesh()
        if is_fish:
            add_lathe_axis(bm, [(yc - 0.028, 0.006), (yc - 0.012, 0.032), (yc + 0.012, 0.030), (yc + 0.028, 0.008)], n_seg=16, mat_slot=1, scale_xz=(0.55, 1.15), flute_amp=0.07, flute_freq=6)
        else:
            add_lathe_axis(bm, [(yc - 0.024, 0.026), (yc, 0.030), (yc + 0.024, 0.026)], n_seg=16, mat_slot=2)
        b27_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(export_c2_prop_glb(
        "abyss_saltrice_fish_skewer", p27,
        [
            {"color": "#9c7c42", "metallic": 0.00, "roughness": 0.72},
            {"color": "#8c4422", "metallic": 0.00, "roughness": 0.46},
            {"color": "#ebe4d2", "metallic": 0.00, "roughness": 0.68},
        ],
        {
            "label": "East Abyss Charred Marsh-Perch & Sticky Salt-Rice Totora Skewer",
            "hand": "L", "kind": "tool", "grip": "fist", "point": [0.018, 0.195, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "tabisti", "culture_label": "Tabisti (East Abyss & Reed Lake)", "subset": "Cluster 2 Hand Props & Arms",
        },
        stage_nodes=b27_stages,
        marker_nodes=[("Bite_Pos", (0.018, 0.195, 0.0), {"socket": "Bite_Pos"})],
    ))

    # 28. `abyss_palm_toddy_calabash` (`R`, `tool`, `grip: "wide"`, `upright: [0,1,0]`, `DRINK.by_people.tabisti`)
    p28 = gnat.NativePropMesh()
    cal_prof = [
        (-0.075, 0.004), (-0.068, 0.048), (-0.025, 0.068), (0.018, 0.052),
        (0.045, 0.034), (0.082, 0.042), (0.088, 0.038), (0.045, 0.028), (-0.015, 0.044), (-0.055, 0.004),
    ]
    add_lathe_axis(p28, cal_prof, n_seg=24, mat_slot=0, offset=(0.028, 0.0, 0.0), flute_amp=0.04, flute_freq=10)
    add_lathe_axis(p28, [(0.032, 0.037), (0.056, 0.038)], n_seg=24, mat_slot=1, offset=(0.028, 0.0, 0.0))
    s28_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.076, 0.036), ("Sip_1", 0.056, 0.031), ("Sip_2", 0.036, 0.027)]):
        sm_c = gnat.NativePropMesh()
        add_lathe_axis(sm_c, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=2)
        s28_stages.append((snm, sm_c, (0.028, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(export_c2_prop_glb(
        "abyss_palm_toddy_calabash", p28,
        [
            {"color": "#b57232", "metallic": 0.00, "roughness": 0.36},
            {"color": "#195e56", "metallic": 0.00, "roughness": 0.72, "pattern": "tabisti/chakana-tocapu-uncu", "pat_mix": 0.65},
            {"color": "#ebe2cf", "metallic": 0.00, "roughness": 0.16},
        ],
        {
            "label": "Ibisen & Reed-Lake Carved Tocapu-Corded Palm-Toddy Calabash",
            "hand": "R", "kind": "tool", "grip": "wide", "upright": [0, 1, 0], "point": [0.058, 0.088, -0.023],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "tabisti", "culture_label": "Tabisti (East Abyss & Reed Lake)", "subset": "Cluster 2 Hand Props & Arms",
        },
        stage_nodes=s28_stages,
        marker_nodes=[("Sip_Pos", (0.058, 0.088, -0.023), {"socket": "Sip_Pos"})],
    ))

    # 29. `reed_totora_punt_pole` (`R`, `spear`, 2.05 m: chonta-hardwood marsh skiff pole w/ bronze duck-foot mud-fork & awayo wrap)
    p29 = gnat.NativePropMesh()
    add_lathe_axis(p29, [(-0.74, 0.008), (-0.70, 0.017), (1.12, 0.017), (1.18, 0.022)], n_seg=16, mat_slot=0)
    add_lathe_axis(p29, [(-0.18, 0.0185), (0.22, 0.0185)], n_seg=16, mat_slot=1)
    # Bronze splayed 2-prong marsh-mud punt fork (`y = 1.18 .. 1.31`) — zero totems/formlines!
    for sgn in (-1.0, 1.0):
        add_swept_tube(p29, [(0.0, 1.17, 0.0), (0.0, 1.25, sgn * 0.048), (0.0, 1.31, sgn * 0.064)], [(0.016, 0.016), (0.010, 0.014), (0.006, 0.012)], mat_slot=2, n_seg=12)
    add_swept_tube(p29, [(0.0, 1.23, -0.042), (0.0, 1.23, 0.042)], [(0.008, 0.010)] * 2, mat_slot=2, n_seg=10)
    props.append(export_c2_prop_glb("reed_totora_punt_pole", p29, [
        {"color": "#4f341f", "metallic": 0.00, "roughness": 0.48},
        {"color": "#9c2426", "metallic": 0.00, "roughness": 0.78, "pattern": "reedlake/awayo", "pat_mix": 0.75},
        {"color": "#c98834", "metallic": 0.92, "roughness": 0.28},
    ], {"label": "Reed-Lake Chonta & Bronze Mud-Forked Totora Skiff Punt Pole", "hand": "R", "kind": "spear", "blade": [1.15, 1.31], "support": [0.0, -0.34, 0.0, 0.0, 0.36, 0.0], "people": "tabisti", "culture_label": "Tabisti (East Abyss & Reed Lake)", "subset": "Cluster 2 Hand Props & Arms"}))

    # 30. `reed_harvesting_sickle` (`R`, `sword`, 0.46 m serrated bronze crescent reed-cutting sickle, inner belly `+Z`)
    p30 = gnat.NativePropMesh()
    add_lathe_axis(p30, [(-0.14, 0.005), (-0.12, 0.020), (-0.08, 0.016), (0.05, 0.017), (0.075, 0.023)], n_seg=18, mat_slot=0)
    add_lathe_axis(p30, [(0.048, 0.024), (0.078, 0.025)], n_seg=18, mat_slot=1)
    sk_pts = [(0.0, 0.075, 0.0), (0.0, 0.145, -0.022), (0.0, 0.225, 0.004), (0.0, 0.285, 0.068), (0.0, 0.295, 0.145), (0.0, 0.255, 0.195)]
    add_curved_blade(p30, sk_pts, [0.022, 0.026, 0.028, 0.024, 0.016, 0.004], [0.009, 0.008, 0.007, 0.006, 0.004, 0.0015], edge_dir=(0.0, -0.35, 1.0), mat_slot=2)
    props.append(export_c2_prop_glb("reed_harvesting_sickle", p30, [
        {"color": "#59381f", "metallic": 0.00, "roughness": 0.54, "pattern": "reedlake/band", "pat_mix": 0.35},
        {"color": "#8e2224", "metallic": 0.00, "roughness": 0.74, "pattern": "reedlake/chakana-textile-red", "pat_mix": 0.65},
        {"color": "#cc8c36", "metallic": 0.93, "roughness": 0.26},
    ], {"label": "Reed-Lake Tin-Bronze Crescent Totora-Sedge Harvesting Sickle", "hand": "R", "kind": "sword", "blade": [0.075, 0.30], "people": "tabisti", "culture_label": "Tabisti (East Abyss & Reed Lake)", "subset": "Cluster 2 Hand Props & Arms"}))

    # 31. `abyss_tinmirror_rivet_hammer` (`R`, `mace`, 0.44 m planishing dome-face & cross-peen tin-mirror repousse hammer)
    p31 = gnat.NativePropMesh()
    add_lathe_axis(p31, [(-0.18, 0.004), (-0.16, 0.019), (-0.10, 0.015), (0.20, 0.016), (0.25, 0.019), (0.26, 0.005)], n_seg=18, mat_slot=0)
    add_lathe_axis(p31, [(-0.04, 0.017), (0.06, 0.017)], n_seg=18, mat_slot=1)
    # Mirror-polished convex planishing face (`+Z`) + chisel cross-peen (`-Z`)
    add_swept_tube(p31, [(0.0, 0.215, -0.078), (0.0, 0.215, -0.025), (0.0, 0.215, 0.035), (0.0, 0.215, 0.078)], [(0.018, 0.005), (0.022, 0.022), (0.022, 0.022), (0.028, 0.028)], mat_slot=2, n_seg=20)
    props.append(export_c2_prop_glb("abyss_tinmirror_rivet_hammer", p31, [
        {"color": "#4f2d1b", "metallic": 0.00, "roughness": 0.44},
        {"color": "#142352", "metallic": 0.00, "roughness": 0.56, "pattern": "tabisti/tin-mirror-tizerzai", "pat_mix": 0.55},
        {"color": "#dce3ea", "metallic": 0.95, "roughness": 0.16},
    ], {"label": "Ibisen Mirror-Polished Repousse Planishing & Container-Rivet Hammer", "hand": "R", "kind": "mace", "blade": [0.18, 0.26], "people": "tabisti", "culture_label": "Tabisti (East Abyss & Reed Lake)", "subset": "Cluster 2 Hand Props & Arms"}))

    # 32. `abyss_crystal_altar_censer` (`L`, `tool`, `hang: [0,0,1]`, `hang_clear: [0.08, 0.06, 0.24]`, tin-mirror & abLacquer thurible w/ cyan halite crystal)
    p32 = gnat.NativePropMesh()
    for ks in range(3):
        ang = ks * (2.0 * math.pi / 3.0)
        add_swept_tube(p32, [(0.0, 0.0, 0.0), (math.cos(ang) * 0.056, math.sin(ang) * 0.056, 0.14), (math.cos(ang) * 0.064, math.sin(ang) * 0.064, 0.21)], [(0.004, 0.004)] * 3, mat_slot=0, n_seg=8)
    add_swept_tube(p32, [(0.0, 0.0, 0.115), (0.0, 0.0, 0.145), (0.0, 0.0, 0.155)], [(0.016, 0.016), (0.062, 0.062), (0.058, 0.058)], mat_slot=0, n_seg=20)
    add_swept_tube(p32, [(0.0, 0.0, 0.155), (0.0, 0.0, 0.205)], [(0.036, 0.036), (0.042, 0.042)], mat_slot=2, n_seg=12, flute_amp=0.14, flute_freq=6)
    add_swept_tube(p32, [(0.0, 0.0, 0.205), (0.0, 0.0, 0.245), (0.0, 0.0, 0.285), (0.0, 0.0, 0.305)], [(0.068, 0.068), (0.072, 0.072), (0.036, 0.036), (0.010, 0.010)], mat_slot=1, n_seg=20, flute_amp=0.05, flute_freq=10)
    props.append(export_c2_prop_glb("abyss_crystal_altar_censer", p32, [
        {"color": "#d6dee6", "metallic": 0.92, "roughness": 0.18},
        {"color": "#6e1018", "metallic": 0.00, "roughness": 0.16},
        {"color": "#38ecff", "metallic": 0.05, "roughness": 0.14, "emissive": "#28dcff", "emissive_energy": 2.2},
    ], {"label": "Altar of the Abyss Tin-Mirror, Crimson-Lacquer & Cyan-Halite Censer", "hand": "L", "kind": "tool", "grip": "fist", "hang": [0, 0, 1], "hang_clear": [0.08, 0.06, 0.24], "people": "tabisti", "culture_label": "Tabisti (East Abyss & Reed Lake)", "subset": "Cluster 2 Hand Props & Arms"}))

    # 33. `coy_snout_mutton_fungus_skewer` (`L`, `tool`, `grip: "fist"`, SNOUT-SAFE `point: [0.036, 0.253, 0.0]` clearing `mod_head_coyote`!)
    p33 = gnat.NativePropMesh()
    # Long 0.37 m bronze-hilted mesquite skewer (`y = -0.08 .. +0.29`) keeping hand >= 0.268 m behind snout bite tip!
    add_lathe_axis(p33, [(-0.085, 0.004), (-0.070, 0.016), (0.045, 0.014), (0.060, 0.024), (0.068, 0.008), (0.292, 0.003)], n_seg=14, mat_slot=0)
    b33_stages = []
    for st_i, (st_nm, yc, is_mutton) in enumerate([("Bite_0", 0.252, True), ("Bite_1", 0.188, False), ("Bite_2", 0.125, True)]):
        bm = gnat.NativePropMesh()
        if is_mutton:
            add_lathe_axis(bm, [(yc - 0.026, 0.010), (yc - 0.012, 0.032), (yc + 0.014, 0.034), (yc + 0.028, 0.010)], n_seg=16, mat_slot=1, flute_amp=0.10, flute_freq=5)
        else:
            add_lathe_axis(bm, [(yc - 0.020, 0.014), (yc + 0.004, 0.038), (yc + 0.018, 0.032), (yc + 0.024, 0.008)], n_seg=16, mat_slot=2, flute_amp=0.08, flute_freq=8)
        b33_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(export_c2_prop_glb(
        "coy_snout_mutton_fungus_skewer", p33,
        [
            {"color": "#9e6034", "metallic": 0.90, "roughness": 0.30},
            {"color": "#7a301c", "metallic": 0.00, "roughness": 0.48},
            {"color": "#c98c58", "metallic": 0.00, "roughness": 0.72},
        ],
        {
            "label": "Coyote Outlands Snout-Length Roasted Mutton & Canyon Shelf-Fungus Skewer",
            "hand": "L", "kind": "tool", "grip": "fist", "point": [0.036, 0.253, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "coyote_men", "culture_label": "Coyote Men (Outlands Tiers)", "subset": "Cluster 2 Hand Props & Arms",
        },
        stage_nodes=b33_stages,
        marker_nodes=[("Bite_Pos", (0.036, 0.253, 0.0), {"socket": "Bite_Pos", "snout_safe": True})],
    ))

    # 34. `coy_ostrich_egg_spout_flask` (`R`, `tool`, `grip: "wide"`, `upright: [0,1,0]`, SNOUT-SAFE `point: [0.0, 0.145, 0.215]`, hypot=0.260 m!)
    p34 = gnat.NativePropMesh()
    # Kilim-netted cream ostrich-egg body at `(0.02, 0.0, 0.04)` + long curved bronze/reed snout-safe drinking spout reaching `(0.0, 0.145, 0.215)`
    egg_prof = [(-0.078, 0.004), (-0.068, 0.042), (-0.025, 0.062), (0.025, 0.060), (0.068, 0.036), (0.082, 0.018)]
    add_lathe_axis(p34, egg_prof, n_seg=22, mat_slot=0, offset=(0.018, 0.0, 0.035))
    add_lathe_axis(p34, [(-0.022, 0.064), (0.022, 0.063)], n_seg=22, mat_slot=1, offset=(0.018, 0.0, 0.035))
    spout34 = [(0.018, 0.075, 0.040), (0.008, 0.112, 0.095), (0.0, 0.134, 0.160), (0.0, 0.145, 0.215)]
    add_swept_tube(p34, spout34, [(0.018, 0.018), (0.014, 0.014), (0.011, 0.011), (0.010, 0.010)], mat_slot=2, n_seg=14)
    s34_stages = []
    for si_k, (snm, frac_s) in enumerate([("Sip_0", 0.98), ("Sip_1", 0.72), ("Sip_2", 0.45)]):
        sm_e = gnat.NativePropMesh()
        add_lathe_axis(sm_e, [(-0.003, 0.002), (0.0, 0.009), (0.003, 0.002)], n_seg=12, mat_slot=3)
        s34_stages.append((snm, sm_e, (0.0, 0.075 + 0.070 * frac_s, 0.040 + 0.175 * frac_s), {"stage": si_k, "edible": "drink"}))
    props.append(export_c2_prop_glb(
        "coy_ostrich_egg_spout_flask", p34,
        [
            {"color": "#ede6d5", "metallic": 0.00, "roughness": 0.30},
            {"color": "#289e92", "metallic": 0.00, "roughness": 0.78, "pattern": "coyote/kilim", "pat_mix": 0.72},
            {"color": "#a66636", "metallic": 0.92, "roughness": 0.28},
            {"color": "#4fa8b8", "metallic": 0.04, "roughness": 0.12},
        ],
        {
            "label": "Coyote Outlands Kilim-Slung Ostrich-Egg Long-Spout Canteen",
            "hand": "R", "kind": "tool", "grip": "wide", "upright": [0, 1, 0], "point": [0.0, 0.145, 0.215], "point_l": [0.0, -0.145, -0.215],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "coyote_men", "culture_label": "Coyote Men (Outlands Tiers)", "subset": "Cluster 2 Hand Props & Arms",
        },
        stage_nodes=s34_stages,
        marker_nodes=[("Sip_Pos", (0.0, 0.145, 0.215), {"socket": "Sip_Pos", "snout_safe": True})],
    ))

    # 35. `coy_bronze_socketed_axe` (`R`, `axe`, 0.68 m Kām-Hau work-hardened tin-bronze socketed battle-axe w/ turquoise inlay, `0` gold!)
    p35 = gnat.NativePropMesh()
    add_lathe_axis(p35, [(-0.22, 0.005), (-0.20, 0.021), (-0.12, 0.017), (0.36, 0.018), (0.44, 0.022), (0.46, 0.006)], n_seg=18, mat_slot=0)
    add_lathe_axis(p35, [(0.34, 0.024), (0.44, 0.025)], n_seg=18, mat_slot=1)
    add_curved_blade(p35, [(0.0, 0.39, 0.020), (0.0, 0.395, 0.088), (0.0, 0.40, 0.155)], [0.032, 0.056, 0.088], [0.018, 0.012, 0.003], edge_dir=(0.0, 0.0, 1.0), mat_slot=1)
    p35.add_box((0.0, 0.395, 0.058), (0.009, 0.024, 0.022), mat_slot=2, bevel=0.003)
    add_swept_tube(p35, [(0.0, 0.39, -0.022), (0.0, 0.39, -0.075)], [(0.016, 0.016), (0.006, 0.010)], mat_slot=1, n_seg=12)
    props.append(export_c2_prop_glb("coy_bronze_socketed_axe", p35, [
        {"color": "#583920", "metallic": 0.00, "roughness": 0.50, "pattern": "coyote/turquoise-runner-weave", "pat_mix": 0.30},
        {"color": "#a66636", "metallic": 0.93, "roughness": 0.27},
        {"color": "#289e92", "metallic": 0.00, "roughness": 0.20, "pattern": "coyote/turquoise-mosaic", "pat_mix": 0.70},
    ], {"label": "Kam-Hau Tin-Bronze & Turquoise-Inlaid Socketed War-Axe", "hand": "R", "kind": "axe", "blade": [0.33, 0.46], "people": "coyote_men", "culture_label": "Coyote Men (Outlands Tiers)", "subset": "Cluster 2 Hand Props & Arms"}))

    # 36. `coy_bronze_harvest_sickle` (`R`, `sword`, 0.44 m Hām-Hau tin-bronze grain & saffron-lichen harvesting sickle, `0` gold!)
    p36 = gnat.NativePropMesh()
    add_lathe_axis(p36, [(-0.13, 0.004), (-0.11, 0.019), (-0.06, 0.015), (0.05, 0.016), (0.075, 0.022)], n_seg=16, mat_slot=0)
    add_lathe_axis(p36, [(-0.05, 0.017), (0.03, 0.017)], n_seg=16, mat_slot=2)
    csk_pts = [(0.0, 0.072, 0.0), (0.0, 0.145, -0.018), (0.0, 0.220, 0.012), (0.0, 0.272, 0.078), (0.0, 0.278, 0.152)]
    add_curved_blade(p36, csk_pts, [0.022, 0.026, 0.026, 0.018, 0.004], [0.009, 0.008, 0.006, 0.004, 0.0015], edge_dir=(0.0, -0.35, 1.0), mat_slot=1)
    props.append(export_c2_prop_glb("coy_bronze_harvest_sickle", p36, [
        {"color": "#694224", "metallic": 0.00, "roughness": 0.52},
        {"color": "#a66636", "metallic": 0.92, "roughness": 0.28},
        {"color": "#289e92", "metallic": 0.00, "roughness": 0.72, "pattern": "coyote/kilim", "pat_mix": 0.65},
    ], {"label": "Ham-Hau Valley Tin-Bronze & Buckskin Grain-Harvesting Sickle", "hand": "R", "kind": "sword", "blade": [0.072, 0.285], "people": "coyote_men", "culture_label": "Coyote Men (Outlands Tiers)", "subset": "Cluster 2 Hand Props & Arms"}))

    # 37. `coy_contour_chisel_and_mallet` (`R`, `mace`/`tool`, 0.38 m mesquite burl carver's mallet + lashed bronze cyContour groove chisel)
    p37 = gnat.NativePropMesh()
    add_lathe_axis(p37, [(-0.15, 0.005), (-0.13, 0.018), (0.08, 0.016), (0.10, 0.044), (0.21, 0.046), (0.23, 0.008)], n_seg=20, mat_slot=0, flute_amp=0.04, flute_freq=8)
    add_lathe_axis(p37, [(0.11, 0.047), (0.13, 0.047)], n_seg=20, mat_slot=1)
    add_lathe_axis(p37, [(0.18, 0.047), (0.20, 0.047)], n_seg=20, mat_slot=1)
    # Companion bronze cyContour chisel lashed parallel along handle (`+X = 0.022`)
    add_swept_tube(p37, [(0.022, -0.10, 0.012), (0.022, 0.06, 0.012), (0.022, 0.095, 0.012)], [(0.007, 0.007), (0.007, 0.007), (0.002, 0.011)], mat_slot=1, n_seg=10)
    add_lathe_axis(p37, [(-0.04, 0.026), (0.02, 0.026)], n_seg=16, mat_slot=2, offset=(0.008, 0.0, 0.004))
    props.append(export_c2_prop_glb("coy_contour_chisel_and_mallet", p37, [
        {"color": "#5c381f", "metallic": 0.00, "roughness": 0.48},
        {"color": "#a66636", "metallic": 0.92, "roughness": 0.28},
        {"color": "#289e92", "metallic": 0.00, "roughness": 0.72, "pattern": "korona/hum-carving", "pat_mix": 0.45},
    ], {"label": "Coyote Hum-Carver Mesquite Mallet & Bronze cyContour Groove Chisel", "hand": "R", "kind": "mace", "blade": [0.10, 0.23], "people": "coyote_men", "culture_label": "Coyote Men (Outlands Tiers)", "subset": "Cluster 2 Hand Props & Arms"}))

    # 38. `coy_sacred_runner_plume_staff` (`R`, `spear`, 1.72 m priest-only cyContour basalt/mesquite staff w/ slate-turquoise-russet Runner-Bird plumes — STRICTLY 0 GOLDEN FEATHERS!)
    p38 = gnat.NativePropMesh()
    add_lathe_axis(p38, [(-0.62, 0.006), (-0.58, 0.017), (0.78, 0.016), (0.86, 0.026), (0.94, 0.032), (0.96, 0.014)], n_seg=18, mat_slot=0, flute_amp=0.04, flute_freq=6)
    add_lathe_axis(p38, [(0.84, 0.028), (0.90, 0.036), (0.95, 0.028)], n_seg=18, mat_slot=1)
    # Fan of 5 cursorial Runner-Bird tail plumes (`#2f4d5c` slate, `#289e92` turquoise, `#7d3b26` russet — ZERO yellow/gold!)
    for kp, ang_p in enumerate((-0.46, -0.23, 0.0, 0.23, 0.46)):
        sx_p = math.sin(ang_p)
        cy_p = math.cos(ang_p)
        add_swept_tube(p38, [(0.0, 0.95, 0.0), (sx_p * 0.045, 0.95 + cy_p * 0.085, 0.006 * (kp - 2)), (sx_p * 0.085, 0.95 + cy_p * 0.165, 0.010 * (kp - 2))], [(0.005, 0.012), (0.004, 0.024), (0.002, 0.010)], mat_slot=2, n_seg=10)
    t1_38, t2_38 = make_verlet_tassel_pair(0.11, 0.12, 0.008, 0.014, 0.008, 1, 2, n_seg=10)
    props.append(export_c2_prop_glb("coy_sacred_runner_plume_staff", p38, [
        {"color": "#4b311e", "metallic": 0.00, "roughness": 0.46, "pattern": "korona/hum-carving", "pat_mix": 0.42},
        {"color": "#289e92", "metallic": 0.00, "roughness": 0.22, "pattern": "coyote/turquoise-mosaic", "pat_mix": 0.72},
        {"color": "#2f4d5c", "metallic": 0.00, "roughness": 0.56, "pattern": "coyote/runner-feather-band", "pat_mix": 0.78},
    ], {"label": "Coyote Singer-Priest Turquoise & Sacred Runner-Bird Plume Staff", "hand": "R", "kind": "spear", "blade": [0.85, 1.12], "support": [0.0, -0.28, 0.0, 0.0, 0.30, 0.0], "people": "coyote_men", "culture_label": "Coyote Men (Outlands Tiers)", "subset": "Cluster 2 Hand Props & Arms"}, tassel_spec=((0.0, 0.84, 0.0), 0.11, 0.12, t1_38, t2_38)))

    return props
