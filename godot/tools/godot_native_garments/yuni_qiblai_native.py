#!/usr/bin/env python3
"""Cluster 1D (Part 1) — Godot-Native 1K PBR Fits, 3 Named Heroes & 12 Hand Props for Yuni & Qiblai
(`godot/tools/godot_native_garments/yuni_qiblai_native.py`).

Compiles strictly through `godot/tools/godot_native_garments/compiler.py` (`1024x1024` JPEG Albedo/Normal +
`512x512` 4:4:4 ORM + `UV2` bevels + `kchar_push.gdshader`) and writes ONLY:
  - `godot/tools/godot_native_garments/out/z_yuni_qiblai_full_manifest.json`
  - Unique `.glb` + `.gshapes.bin` assets using prefixes `yqf_` / `qbf_` / `yhr_` in
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/` and 12 new props in `pieces/props/`
  - ZERO existing `.glb`s overwritten, ZERO `core/charactermodels/` files touched, and does NOT run
    `merge_native_overlay.py`!

Deliverables:
  1. 12 Godot-Native 1K PBR Hand Props (`8` Yuni + `4` Qiblai)
  2. Yuni 1K PBR Wardrobe Upgrades (`13` legacy tiers) + `5` New Yuni Tiers (`100%` M/F Parity via `tier_patches` onto `"yuni"`)
  3. `xanadu_expats` (`10` tiers as `"people"`) + `4` legacy `xanadu` slot patches + `4` New Qiblai Tiers (`tier_patches` onto `"xanadu"`)
  4. 3 Named Heroes / Recruitable PC (`hero_high_emmo_of_yuni`, `hero_arch_prismarch_of_qiblai`, `pc_yuni_white_blade_captain`)
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
from decimal import Decimal, ROUND_HALF_UP
import importlib
import io
import json
import math
import struct
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
CHAR_TOOLS = CORE_CHAR_DIR / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as gpaint  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame, chest_front  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc  # noqa: E402
from garments.types.limbs import limb_tube, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, head_rings, crown_band, brim, horn, turban, fan  # noqa: E402
from garments.types.accoutrements import blob, rosette, strap  # noqa: E402


# ===========================================================================================================
# 1. PALETTE, CULTURAL PATTERNS & CANONICAL GLYPH ENGINES (27-LETTER YUNI GATE CAPITALS & TOCHARIAN GRID)
# ===========================================================================================================

YQ_HEX: Dict[str, str] = {
    # Yuni Outback, Sahelian Bazin, Trencadis & White Ancient Vault-Alloy
    "yqf_oilskin_khaki":  "#8c7248",
    "yqf_oilskin_dark":   "#59452a",
    "yqf_butternut":      "#9e7b46",
    "yqf_akubra_felt":    "#6e583b",
    "yqf_cork_tan":       "#ba8f54",
    "yqf_sahel_indigo":   "#1d2e5c",
    "yqf_sahel_deep":     "#111b38",
    "yqf_sahel_ochre":    "#d4922a",
    "yqf_yuni_yellow":    "#eebc24",
    "yqf_eucalyptus":     "#4d634b",
    "yqf_redgum_wood":    "#6e3422",
    "yqf_sun_smock":      "#dfd4bc",
    "yqf_reed_straw":     "#cdb885",
    "yqf_vault_white":    "#edf1f5",
    "yqf_vault_silver":   "#cfd7e0",
    "yqf_stalker_cyan":   "#28d4eb",
    "yqf_vault_blue":     "#1e98eb",
    "yqf_trenc_cobalt":   "#1c549e",
    "yqf_trenc_emerald":  "#1b8568",
    "yqf_trenc_coral":    "#cf4a2e",
    "yqf_spinner_irid":   "#3ca49c",
    "yqf_turq_bracer":    "#1f8c8a",
    "yqf_copper_rivet":   "#b86432",
    "yqf_wax_apron":      "#664628",
    "yqf_sulfur_slate":   "#3a4046",
    "yqf_pie_crust":      "#d4923c",
    "yqf_pie_pea":        "#5c8238",
    "yqf_paper_bag":      "#d8ccb4",
    # Qiblai Prismarchy & Holy City of the Decree (8 Monastery Hues + Gilt + Rock Crystal)
    "qbf_gilt_gold":      "#dfb24c",
    "qbf_gilt_deep":      "#a67a26",
    "qbf_urushi_maroon":  "#6b141e",
    "qbf_monk_maroon":    "#781b26",
    "qbf_kora_wool":      "#ebe4d3",
    "qbf_zen_saffron":    "#e08e1e",
    "qbf_prism_crimson":  "#b01e28",
    "qbf_prism_saffron":  "#e68a1e",
    "qbf_prism_gold":     "#ebc038",
    "qbf_prism_green":    "#237d52",
    "qbf_prism_turq":     "#1b8c94",
    "qbf_prism_blue":     "#1d448f",
    "qbf_prism_violet":   "#59267a",
    "qbf_prism_white":    "#f2efe6",
    "qbf_silver_ampulla": "#d8dfe6",
    "qbf_mulberry_wood":  "#6b3c21",
    "qbf_crystal_ice":    "#e3f2f7",
    "qbf_beacon_char":    "#26282e",
    "qbf_lily_celadon":   "#7fa693",
    "qbf_vizier_plum":    "#3b1233",
}

YQ_PATTERNS: Dict[str, str] = {
    "yqf_opal_bazin":     "yuni/eucalyptus-opal-bazin",
    "yqf_paintcol":       "yuni/paintcol",
    "yqf_trencadis":      "yuni/trencadis-academic-mosaic",
    "yqf_relief":         "yuni/relief",
    "qbf_prism_wheel":    "xanadu/prismarchy-eight-spoke",
    "qbf_khalat_wheel":   "xanadu/khalat-wheel-brocade",
    "qbf_char_aina":      "xanadu/chahar-aina-damascened",
    "qbf_cholet":         "xanadu/cholet-pangden-stripe",
    "qbf_damsel_tap":     "xanadu/hanging-damsel-dulcimer",
    "qbf_sunny_dome":     "xanadu/hanging-pleasure-dome",
    "qbf_caves_ice":      "xanadu/hanging-caves-of-ice",
    "qbf_mosaic_broc":    "xanadu/xanadu-mosaic-brocade",
    "qbf_peacock":        "xanadu/peacock-band",
    "qbf_moonglass":      "xanadu/moonglass-opal",
}

# Canonical 5x7 bitmap glyphs for the 27-letter Yuni Gate Capitals (Roman Block Capitals + Sacred '&' #27,
# ZERO Historian `◉ ◌ △` marks and ZERO Eternian ideograms!)
_GATE_GLYPHS_5X7: Dict[str, Tuple[int, ...]] = {
    "U": (0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b01110),
    "N": (0b10001, 0b11001, 0b10101, 0b10011, 0b10001, 0b10001, 0b10001),
    "I": (0b11111, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100, 0b11111),
    "V": (0b10001, 0b10001, 0b10001, 0b10001, 0b01010, 0b01010, 0b00100),
    "A": (0b01110, 0b10001, 0b10001, 0b11111, 0b10001, 0b10001, 0b10001),
    "G": (0b01110, 0b10001, 0b10000, 0b10111, 0b10001, 0b10001, 0b01110),
    "R": (0b11110, 0b10001, 0b10001, 0b11110, 0b10100, 0b10010, 0b10001),
    "C": (0b01110, 0b10001, 0b10000, 0b10000, 0b10000, 0b10001, 0b01110),
    "M": (0b10001, 0b11011, 0b10101, 0b10101, 0b10001, 0b10001, 0b10001),
    "E": (0b11111, 0b10000, 0b10000, 0b11110, 0b10000, 0b10000, 0b11111),
    "H": (0b10001, 0b10001, 0b10001, 0b11111, 0b10001, 0b10001, 0b10001),
    "T": (0b11111, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100),
    "S": (0b01111, 0b10000, 0b10000, 0b01110, 0b00001, 0b00001, 0b11110),
    "L": (0b10000, 0b10000, 0b10000, 0b10000, 0b10000, 0b10000, 0b11111),
    "&": (0b01100, 0b10010, 0b10100, 0b01000, 0b10101, 0b10010, 0b01101),
    ".": (0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b01100, 0b01100),
    "0": (0b01110, 0b10011, 0b10101, 0b10101, 0b11001, 0b10001, 0b01110),
    "4": (0b00010, 0b00110, 0b01010, 0b10010, 0b11111, 0b00010, 0b00010),
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def render_yuni_gate_text_mask(u: np.ndarray, v: np.ndarray, text: str = "UNIV.&MECH.") -> np.ndarray:
    """Render crisp stencilled 27-letter Yuni Gate Capitals onto `(H, W)` UV coordinates."""
    chars = [ch for ch in text if ch in _GATE_GLYPHS_5X7 or ch == " "]
    nc = max(1, len(chars))
    mask = np.zeros(np.broadcast_shapes(u.shape, v.shape), dtype=np.float32)
    # Framed stencil band in v in [0.22..0.78]
    rail = ((np.abs(v - 0.14) < 0.032) | (np.abs(v - 0.86) < 0.032)).astype(np.float32)
    in_band = (v >= 0.22) & (v <= 0.78)
    gv = np.clip(((v - 0.22) / 0.56 * 7.0).astype(np.int32), 0, 6)
    cu_all = (u * nc) % 1.0
    ci_all = np.floor(u * nc).astype(np.int32) % nc
    gu = np.clip(((cu_all - 0.10) / 0.80 * 5.0).astype(np.int32), 0, 4)
    in_cell = in_band & (cu_all >= 0.10) & (cu_all <= 0.90)
    for idx_c, ch in enumerate(chars):
        if ch == " ":
            continue
        rows_bits = _GATE_GLYPHS_5X7[ch]
        c_here = in_cell & (ci_all == idx_c)
        if not np.any(c_here):
            continue
        for r_i, bmask in enumerate(rows_bits):
            for c_i in range(5):
                if (bmask >> (4 - c_i)) & 1:
                    mask = np.where(c_here & (gv == r_i) & (gu == c_i), 1.0, mask)
    # Stencil bridge slits so painted military stencils look genuinely cut from zinc plates!
    bridge = np.abs(v - 0.50) < 0.018
    return np.clip((mask * (~bridge).astype(np.float32)) + rail, 0.0, 1.0)


def render_tocharian_soundgrid_mask(u: np.ndarray, v: np.ndarray, cols: int = 8, rows: int = 4) -> Tuple[np.ndarray, np.ndarray]:
    """Render Qiblai Tocharian *Kubla Khan* sound-grid syllabic matrix cells & syllabic calligraphy strokes."""
    cu = (u * cols) % 1.0
    cv = (v * rows) % 1.0
    ci = (np.floor(u * cols).astype(np.int32) + 3 * np.floor(v * rows).astype(np.int32)) % 8
    grid_frame = (cu < 0.07) | (cu > 0.93) | (cv < 0.09) | (cv > 0.91)
    # Distinct Tocharian Brahmi-inspired syllabic strokes per cell index `ci` (no real-world religious symbols)
    head_bar = (np.abs(cv - 0.26) < 0.065) & (cu > 0.20) & (cu < 0.80)
    stem = (np.abs(cu - 0.50) < 0.065) & (cv > 0.24) & (cv < 0.78)
    diag = (np.abs((cu - 0.50) - (cv - 0.52) * np.where(ci % 2 == 0, 0.85, -0.85)) < 0.065) & (cv > 0.30) & (cv < 0.76) & (cu > 0.22) & (cu < 0.78)
    vowel_arc = (np.hypot((cu - 0.50) / 0.24, (cv - 0.62) / 0.18) < 1.0) & (np.hypot((cu - 0.50) / 0.14, (cv - 0.62) / 0.10) > 1.0) & ((ci % 3) != 0)
    dot = (np.hypot(cu - 0.68, cv - 0.38) < 0.065) & ((ci % 2) == 1)
    glyph = head_bar | stem | diag | vowel_arc | dot
    return grid_frame.astype(np.float32), glyph.astype(np.float32)


def custom_yq_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """Custom procedural motifs for Yuni Gate Capitals, hyperboloid lattices, Sahelian embroidery & Qiblai sound-grids."""
    H, W = max(int(h), 1), max(int(w), 1)
    v = (np.arange(H, dtype=np.float32)[:, None] + 0.5) / H
    u = (np.arange(W, dtype=np.float32)[None, :] + 0.5) / W
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]

    if style in ("yqf_gate_capitals", "yqf_agric_stencil", "yqf_ranger_stencil"):
        txt = "AGRIC.&MECH." if style == "yqf_agric_stencil" else ("RANGER&GATE" if style == "yqf_ranger_stencil" else "UNIV.&GATE04")
        m = render_yuni_gate_text_mask(1.0 - u, v, txt)[..., None]
        return np.clip(bg_c * (1.0 - 0.90 * m) + fg_c * (0.90 * m), 0.0, 1.0)

    if style == "yqf_hyperboloid_lattice":
        d1 = np.abs(((u * 8.0 + v * 3.0) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * 8.0 - v * 3.0) % 1.0) - 0.5) * 2.0
        strut = ((d1 < 0.15) | (d2 < 0.15) | (v < 0.09) | (v > 0.91)).astype(np.float64)[..., None]
        return np.clip(bg_c * (1.0 - 0.88 * strut) + fg_c * (0.88 * strut), 0.0, 1.0)

    if style == "yqf_sahel_embroidery":
        du = np.abs(((u * 6.0) % 1.0) - 0.5) * 2.0
        dv = np.abs(((v * 4.0) % 1.0) - 0.5) * 2.0
        knot = ((np.abs(du + dv - 0.72) < 0.14) | (np.abs(du - dv) < 0.11) & (du < 0.52)).astype(np.float64)[..., None]
        border = ((v < 0.10) | (v > 0.90)).astype(np.float64)[..., None]
        m = np.maximum(knot, border)
        return np.clip(bg_c * (1.0 - 0.86 * m) + fg_c * (0.86 * m), 0.0, 1.0)

    if style == "qbf_soundgrid":
        fr, gl = render_tocharian_soundgrid_mask(u, v, cols=8, rows=4)
        c_red = np.asarray(gnat.srgb_hex_to_lin("#9e1c24"), dtype=np.float64)[None, None, :]
        out = bg_c * (1.0 - 0.55 * fr[..., None]) + c_red * (0.55 * fr[..., None])
        return np.clip(out * (1.0 - 0.92 * gl[..., None]) + fg_c * (0.92 * gl[..., None]), 0.0, 1.0)

    if style == "qbf_eight_spokes":
        # Broken-Wheel 8-spoked Qiblai emblem tiled cleanly
        cu = ((u * 4.0) % 1.0) - 0.5
        cv = ((v * 2.0) % 1.0) - 0.5
        rr = np.hypot(cu, cv)
        ang = np.arctan2(cv, cu)
        # Deliberate Broken-Wheel gap in top-right 8th sector (`0.15 < ang < 0.60`)!
        rim_gap = (ang > 0.18) & (ang < 0.56)
        rim = (rr > 0.32) & (rr < 0.41) & (~rim_gap)
        hub = rr < 0.10
        spokes = (rr < 0.38) & (np.abs(np.sin(ang * 4.0)) < 0.14)
        m = (rim | hub | spokes).astype(np.float64)[..., None]
        return np.clip(bg_c * (1.0 - 0.90 * m) + fg_c * (0.90 * m), 0.0, 1.0)

    return None


# ===========================================================================================================
# 2. MIXED-ORM PBR HOOK, LEGACY PART UPGRADER & GLB ANTI-CLIPPING COMPILER
# ===========================================================================================================

@contextmanager
def yuni_qiblai_pbr_hook():
    """Extend `gnat.synthesize_godot_native_pbr_atlas` so single-wall garments support true per-pixel mixed ORM:
      - Weathered Outback oilskin (`rough=0.42`)
      - Boiled Akubra / slouch cork-hat felt (`rough=0.88`)
      - Glazed Gaudí *trencadís* ceramic mosaic inlays (`rough=0.16, metal=0.00`)
      - Salvaged white Ancient vault-alloy (`metal=0.88, rough=0.22`)
      - Maroon *urushi* lacquer (`rough=0.16, metal=0.00`) + gilt *Chahar-Aina* mirror plates (`metal=0.94, rough=0.22`)
      - Custom per-Part `custom_pbr_fn(sh_h, W)` callbacks for hero regalia!
    """
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _wrapped(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        nrm_xyz /= np.maximum(np.linalg.norm(nrm_xyz, axis=-1, keepdims=True), 1e-6)

        touched = False
        y0 = 0
        for k, (p, (_, len_m)) in enumerate(zip(parts, lens)):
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
            else:
                p_spec = getattr(p, "paint", None) or {}
                pbr_d = getattr(p, "pbr", None) or {}
                L_part = max(float(len_m), 1e-4)

                # Glazed *trencadís* mosaic bands & panels -> per-pixel `rough=0.16, metal=0.00` ceramic glaze!
                for b_tup in p_spec.get("bands", []):
                    if len(b_tup) >= 4 and isinstance(b_tup[3], str) and "trencadis" in b_tup[3]:
                        where_b, f0_b, f1_b = b_tup[0], float(b_tup[1]), float(b_tup[2])
                        if where_b == "bottom":
                            r0 = int(np.clip(round((1.0 - f1_b / L_part) * sh_h), 0, sh_h))
                            r1 = int(np.clip(round((1.0 - f0_b / L_part) * sh_h), 0, sh_h))
                        else:
                            r0 = int(np.clip(round((f0_b / L_part) * sh_h), 0, sh_h))
                            r1 = int(np.clip(round((f1_b / L_part) * sh_h), 0, sh_h))
                        if r1 > r0:
                            rgh_1k[y0 + r0:y0 + r1, :] = 0.16
                            met_1k[y0 + r0:y0 + r1, :] = 0.00
                            meta["clearcoat"] = [0.86, 0.08]
                            touched = True

                for pn_tup in p_spec.get("panels", []):
                    if len(pn_tup) >= 3 and isinstance(pn_tup[2], str) and "trencadis" in pn_tup[2]:
                        u0_p, u1_p = float(pn_tup[0]), float(pn_tup[1])
                        c0 = int(np.clip(round(u0_p * W), 0, W))
                        c1 = int(np.clip(round(u1_p * W), 0, W))
                        if c1 > c0:
                            rgh_1k[y0:y0 + sh_h, c0:c1] = 0.16
                            met_1k[y0:y0 + sh_h, c0:c1] = 0.00
                            meta["clearcoat"] = [0.86, 0.08]
                            touched = True

                # White Ancient vault-alloy plaques/panels -> `metal=0.88, rough=0.22`
                if pbr_d.get("vault_alloy", False):
                    met_1k[y0:y0 + sh_h, :] = 0.88
                    rgh_1k[y0:y0 + sh_h, :] = 0.22
                    touched = True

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

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat.synthesize_godot_native_pbr_atlas = _wrapped
    try:
        yield
    finally:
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


def strip_non_head_bone_weights_and_slim(glb_path: Path, slot: str) -> None:
    """Strip accidental `Head` bone weights on non-`head` slots and ensure lean `<350 KB` avg 1K JPEG encoding."""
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
                j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
                blobs[j_bv] = np.ascontiguousarray(
                    JJ.astype(np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8)
                ).tobytes()
                w_bv = w_acc["bufferView"]
                if is_u8:
                    W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()
                changed = True

    # Keep oversized torso/legs JPEGs lean (< 350 KB avg garment size) while preserving 1024x1024 Albedo/Normal + 512x512 4:4:4 ORM
    cur_sz = glb_path.stat().st_size
    if cur_sz > 215 * 1024:
        tgt_q = 64 if cur_sz > 440 * 1024 else 70
        blur_r = 0.85 if cur_sz > 440 * 1024 else 0.60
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


def upgrade_yuni_part_materials(pt: Part) -> None:
    """Purge cross-cultural stencils (`caution_legion_stencil`, `circuit_*`) on legacy Yuni parts and apply
    canonical Yuni per-pixel ORM (`rough=0.42` oilskin, `rough=0.88` Akubra felt, `rough=0.16` trencadis, `metal=0.88` white alloy)."""
    pnt = dict(getattr(pt, "paint", None) or {})
    pbr_d = dict(getattr(pt, "pbr", None) or {})
    fab = str(pnt.get("fabric") or "cloth.weave.twill").lower()

    def _clean_style(st: Any) -> Any:
        if isinstance(st, str) and st in ("caution_legion_stencil", "circuit_schematic", "circuit_strata"):
            return "yqf_gate_capitals"
        return st

    if pnt.get("bands"):
        new_bands = []
        for bd in pnt["bands"]:
            bd_l = list(bd)
            if len(bd_l) >= 4:
                bd_l[3] = _clean_style(bd_l[3])
            new_bands.append(tuple(bd_l))
        pnt["bands"] = new_bands

    if pnt.get("panels"):
        new_panels = []
        for pn in pnt["panels"]:
            pn_l = list(pn)
            if len(pn_l) >= 3:
                pn_l[2] = _clean_style(pn_l[2])
            new_panels.append(tuple(pn_l))
        pnt["panels"] = new_panels

    if "oiled" in fab or "oilskin" in fab:
        pbr_d.setdefault("roughness", 0.42)
    elif "felt" in fab:
        pbr_d.setdefault("roughness", 0.88)
        pbr_d["metallic"] = 0.0

    pt.paint = pnt
    pt.pbr = pbr_d


_PIECE_CACHE_DIR = Path(tempfile.gettempdir()) / "krator_yq_v2_cache_r1"


def compile_piece(
    culture: str,
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    allow_floating: bool = False,
) -> Dict[str, Any]:
    assert gid.startswith(("yqf_", "qbf_", "yhr_")), f"Garment GID '{gid}' must start with yqf_, qbf_, or yhr_!"
    body_id = str(core.BODY_ID)
    glb_expected = GODOT_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
    gsh_expected = glb_expected.with_suffix(".gshapes.bin")
    cache_f = _PIECE_CACHE_DIR / f"{body_id}_{gid}.json"
    if "--rebuild" not in sys.argv and cache_f.exists() and glb_expected.exists() and gsh_expected.exists():
        if glb_expected.stat().st_size > 4096 and gsh_expected.stat().st_size > 128:
            try:
                return json.loads(cache_f.read_text(encoding="utf-8"))
            except Exception:
                pass

    flat_pts = gnat._flatten_parts(parts)

    if culture == "yuni":
        for pt in flat_pts:
            upgrade_yuni_part_materials(pt)

    # Clamp medial collar/trunk vertices slightly below `core.TOP` on non-head/back slots so `Head` weights never leak
    if slot not in ("head", "back"):
        z_cap = float(core.TOP) - 0.009
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None and pt.P.ndim == 3:
                rj = getattr(pt, "rigid_joint", None)
                lim_x = 0.102 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.112
                med = np.abs(pt.P[..., 0]) <= lim_x
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])

    # Shrink inner wall of solidified flat armor plaques by 6% so outward normal voting never inverts
    for pt in flat_pts:
        if (
            getattr(pt, "P", None) is not None
            and pt.P.ndim == 3
            and bool(getattr(pt, "closed", False))
            and pt.P.shape[1] >= 8
            and pt.P.shape[1] % 2 == 0
            and getattr(pt, "_solidified_open_cols", None) is not None
        ):
            c_half = pt.P.shape[1] // 2
            ctr_p = pt.P[:, :c_half, :].mean(axis=(0, 1), keepdims=True)
            pt.P[:, c_half:, :] = ctr_p + 0.94 * (pt.P[:, c_half:, :] - ctr_p)

    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=culture,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
        allow_floating=allow_floating,
    )
    glb_p = GODOT_CHAR_DIR / ent["glb"]
    strip_non_head_bone_weights_and_slim(glb_p, slot)
    try:
        _PIECE_CACHE_DIR.mkdir(parents=True, exist_ok=True)
        tmp_cf = cache_f.with_suffix(".tmp")
        tmp_cf.write_text(json.dumps(ent), encoding="utf-8")
        tmp_cf.replace(cache_f)
    except Exception:
        pass
    return ent


# ===========================================================================================================
# 3. PROCEDURAL 3D PROP & GARMENT GEOMETRY HELPERS
# ===========================================================================================================

def add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 12,
    cap_ends: bool = True,
) -> None:
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    r_arr = np.asarray(radii, dtype=np.float64)
    if cap_ends:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = np.vstack([pts_c[0] - t0 * 0.002, pts_c, pts_c[-1] + t1 * 0.002])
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
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn) + b_vec * (math.sin(ang) * rb)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def ribbon_strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: Optional[str] = None,
    role: str = "band",
    thick: float = 0.0036,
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


def export_1k_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    bite_stages: Optional[Sequence[Tuple[str, gnat.NativePropMesh]]] = None,
) -> Dict[str, Any]:
    """Export a 1024x1024 JPEG Q95 Albedo/Normal + 512x512 4:4:4 ORM prop `.glb` with optional
    3-node Verlet `Tassel_0 -> Tassel_0_tip` OR progressive `Bite_0/Bite_1/Bite_2` child meshes."""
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
            relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else ""))
            hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.25, 0.35)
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

    gltf_meshes = [_emit_mesh_obj(mesh, prop_id)]
    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        gltf_nodes: List[Dict[str, Any]] = [
            {"name": prop_id, "mesh": 0, "children": [1]},
            {
                "name": "Tassel_0",
                "mesh": 1,
                "translation": [round(float(x), 4) for x in sock_xyz],
                "children": [2],
                "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)},
            },
            {"name": "Tassel_0_tip", "mesh": 2, "translation": [0.0, 0.0, round(float(l1_v), 4)]},
        ]
    elif bite_stages is not None:
        ch_ids = []
        gltf_nodes = [{"name": prop_id, "mesh": 0, "children": ch_ids}]
        for st_idx, (st_name, st_mesh) in enumerate(bite_stages):
            m_i = len(gltf_meshes)
            gltf_meshes.append(_emit_mesh_obj(st_mesh, f"{st_name}_mesh"))
            nd_i = len(gltf_nodes)
            ch_ids.append(nd_i)
            gltf_nodes.append({"name": st_name, "mesh": m_i, "extras": {"stage": st_idx, "edible": "food"}})
    else:
        gltf_nodes = [{"name": prop_id, "mesh": 0}]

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
        "asset": {"version": "2.0", "generator": "Krator Yuni-Qiblai 1K Prop Compiler v2"},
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
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


# ===========================================================================================================
# 4. TWELVE GODOT-NATIVE 1K PBR HAND PROPS (8 YUNI + 4 QIBLAI)
# ===========================================================================================================

def build_all_12_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # -------------------------------------------------------------------------------------------------------
    # YUNI 1: `yuni_emmo_hyperboloid_mace` (`hand: "R"`, `kind: "mace"`, `0.88 m`: y = -0.24 .. +0.64)
    # -------------------------------------------------------------------------------------------------------
    m1 = gnat.NativePropMesh()
    # White Ancient-metal shaft (`y = -0.24 .. +0.42`) + glazed trencadis grip & ferrule bands
    m1.add_lathe([(-0.24, 0.004), (-0.22, 0.020), (-0.19, 0.014), (0.18, 0.015), (0.42, 0.018), (0.45, 0.036)], n_seg=16, mat_slot=0)
    for y_a, y_b in ((-0.12, 0.12), (0.26, 0.36)):
        m1.add_lathe([(y_a, 0.0168), (0.5 * (y_a + y_b), 0.0175), (y_b, 0.0168)], n_seg=16, mat_slot=1)
    for y_r in (-0.13, 0.13, 0.25, 0.37, 0.44, 0.61):
        r_ring = 0.044 if y_r >= 0.44 else 0.0195
        m1.add_lathe([(y_r - 0.007, r_ring * 0.92), (y_r, r_ring), (y_r + 0.007, r_ring * 0.92)], n_seg=18, mat_slot=2)
    # Glowing blue Vault-glass core (`y = 0.46 .. 0.60`) + apex finial (`+0.64`)
    m1.add_lathe([(0.46, 0.016), (0.53, 0.026), (0.60, 0.016)], n_seg=14, mat_slot=3)
    m1.add_lathe([(0.61, 0.036), (0.628, 0.018), (0.64, 0.003)], n_seg=16, mat_slot=0)
    # Ruled-surface open cage hyperboloid crown: 8 pairs of opposing skewed white-alloy struts (`y = 0.44 .. 0.61`)
    for k_s in range(8):
        a0 = k_s * (2.0 * math.pi / 8.0)
        for twist in (1.18, -1.18):
            pts_h = []
            for st in np.linspace(0.0, 1.0, 6):
                ang = a0 + twist * (st - 0.5)
                rr = 0.042 * math.sqrt(0.52 + 1.92 * ((st - 0.5) ** 2))
                pts_h.append((math.cos(ang) * rr, 0.44 + 0.17 * st, math.sin(ang) * rr))
            add_swept_tube(m1, pts_h, [(0.0042, 0.0042)] * 6, mat_slot=0, n_seg=7)

    props.append(export_1k_prop_glb(
        "yuni_emmo_hyperboloid_mace",
        m1,
        [
            {"color": "#eef2f6", "metallic": 0.88, "roughness": 0.22},
            {"color": "#2664ad", "metallic": 0.00, "roughness": 0.16, "pattern": "yuni/trencadis-academic-mosaic", "pat_mix": 0.82},
            {"color": "#d9ab38", "metallic": 0.94, "roughness": 0.25},
            {"color": "#28b4f5", "metallic": 0.05, "roughness": 0.14, "emissive": "#1ea4f0", "emissive_energy": 1.8},
        ],
        {
            "label": "UNIV. High Emmo White-Alloy & Trencadis Hyperboloid Convocation Mace",
            "hand": "R",
            "kind": "mace",
            "grip": "fist",
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
            "blade": [0.42, 0.64],
            "support": [0.0, -0.12, 0.0, 0.0, 0.28, 0.0],
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # YUNI 2: `yuni_convocation_slide_rule_case` (`hand: "L"`, `kind: "tool"`, `0.38 m`: y = -0.17 .. +0.21)
    # -------------------------------------------------------------------------------------------------------
    m2 = gnat.NativePropMesh()
    # Turned eucalyptus grip (`y = -0.17 .. -0.08`) + brass Fuller helical slide-rule cylinder (`-0.08 .. +0.16`) + UNIV scroll cap (`+0.21`)
    m2.add_lathe([(-0.17, 0.005), (-0.155, 0.015), (-0.08, 0.015)], n_seg=14, mat_slot=0)
    m2.add_lathe([(-0.08, 0.026), (-0.07, 0.029), (0.14, 0.029), (0.15, 0.026)], n_seg=20, mat_slot=1)
    m2.add_lathe([(0.01, 0.0315), (0.06, 0.0315)], n_seg=20, mat_slot=2)
    m2.add_lathe([(0.15, 0.022), (0.20, 0.022), (0.21, 0.006)], n_seg=16, mat_slot=2)
    # Side leather scroll-tube strapped parallel on `+Z` (`z = +0.038`, `y = -0.13 .. +0.19`)
    add_swept_tube(m2, [(0.0, -0.13, 0.040), (0.0, 0.03, 0.040), (0.0, 0.19, 0.040)], [(0.018, 0.018)] * 3, mat_slot=3, n_seg=12)

    def _fuller_scale_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        helix = np.abs(((v * 9.0 + u * 1.0) % 1.0) - 0.5) < 0.09
        ticks = helix | ((np.abs(((u * 64.0) % 1.0) - 0.5) < 0.14) & (np.abs(((v * 9.0 + u) % 1.0) - 0.35) < 0.12))
        univ = render_yuni_gate_text_mask(u, v, "UNIV.&CALC.") > 0.5
        c_iv = lin_c("#ece4cf")
        c_ink = lin_c("#1c222b")
        c_br = lin_c("#cfa038")
        alb = np.where(univ[..., None], c_br[None, None, :], np.where(ticks[..., None], c_ink[None, None, :], c_iv[None, None, :]))
        return {
            "albedo_lin": alb,
            "roughness": np.where(univ, 0.26, 0.38).astype(np.float32),
            "metallic": np.where(univ, 0.90, 0.05).astype(np.float32),
            "height": np.where(ticks, 0.28, 0.56).astype(np.float32),
            "ao": np.full((sh, W), 0.94, np.float32),
        }

    props.append(export_1k_prop_glb(
        "yuni_convocation_slide_rule_case",
        m2,
        [
            {"color": "#5e2d1c", "metallic": 0.0, "roughness": 0.52},
            {"custom_band_fn": _fuller_scale_band},
            {"color": "#cf9e36", "metallic": 0.94, "roughness": 0.24},
            {"color": "#6b4829", "metallic": 0.0, "roughness": 0.46, "pattern": "yuni/relief", "pat_mix": 0.35},
        ],
        {
            "label": "UNIV. Brass Fuller Helical Slide-Rule & Convocation Scroll Case",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # YUNI 3: `yuni_lighthorse_bolt_carbine` (`hand: "R"`, `kind: "rifle"`, `grip: "trigger"`, `+Z`, `1.06 m`)
    # Total Z span: -0.34 (buttplate) .. +0.72 (muzzle) = 1.060 m!
    # -------------------------------------------------------------------------------------------------------
    m3 = gnat.NativePropMesh()
    # Butternut full-length ANZAC saddle stock & fore-end (`z = -0.335 .. +0.56`)
    stock_pts = [
        (0.0, -0.032, -0.335),
        (0.0, -0.022, -0.220),
        (0.0, -0.008, -0.095),
        (0.0, 0.012, 0.020),
        (0.0, 0.024, 0.260),
        (0.0, 0.026, 0.560),
    ]
    stock_rads = [(0.018, 0.052), (0.018, 0.044), (0.016, 0.026), (0.019, 0.028), (0.017, 0.024), (0.014, 0.018)]
    add_swept_tube(m3, stock_pts, stock_rads, mat_slot=0, n_seg=12)
    # Brass buttplate (`z = -0.34`), barrel bands (`z = +0.28, +0.55`), & trigger guard
    m3.add_box((0.0, -0.032, -0.338), (0.018, 0.052, 0.005), mat_slot=2, bevel=0.002)
    for zb in (0.28, 0.55):
        m3.add_box((0.0, 0.030, zb), (0.019, 0.026, 0.012), mat_slot=2, bevel=0.003)
    # Blued-steel receiver, box magazine, bolt handle (`+X`/`-X` right side is `-X`? On R hand +X is out of palm!), & barrel (`+0.72`)
    m3.add_box((0.0, 0.034, 0.035), (0.016, 0.018, 0.085), mat_slot=1, bevel=0.003)
    m3.add_box((0.0, -0.006, 0.065), (0.011, 0.026, 0.034), mat_slot=1, bevel=0.002)
    add_swept_tube(m3, [(0.0, 0.042, -0.02), (0.0, 0.042, 0.72)], [(0.011, 0.011), (0.0095, 0.0095)], mat_slot=1, n_seg=12)
    # Turned-down bolt handle + protective ears front sight
    add_swept_tube(m3, [(0.014, 0.038, 0.005), (0.036, 0.028, 0.005), (0.038, 0.016, 0.005)], [(0.005, 0.005), (0.005, 0.005), (0.009, 0.009)], mat_slot=1, n_seg=8)
    m3.add_box((0.0, 0.056, 0.695), (0.006, 0.012, 0.014), mat_slot=1, bevel=0.002)
    # Draped saddle-leather sling (`z = -0.26 .. +0.52`)
    sling_pts = [(0.0, -0.072, -0.26), (0.0, -0.088, -0.04), (0.0, -0.066, 0.24), (0.0, 0.004, 0.54)]
    add_swept_tube(m3, sling_pts, [(0.004, 0.012)] * 4, mat_slot=3, n_seg=8)

    props.append(export_1k_prop_glb(
        "yuni_lighthorse_bolt_carbine",
        m3,
        [
            {"color": "#8c582b", "metallic": 0.0, "roughness": 0.48},
            {"color": "#2b313a", "metallic": 0.91, "roughness": 0.30},
            {"color": "#c99b38", "metallic": 0.93, "roughness": 0.26},
            {"color": "#5c3b20", "metallic": 0.0, "roughness": 0.56},
        ],
        {
            "label": "Yuni Light-Horse Butternut Repeating Saddle Carbine",
            "hand": "R",
            "kind": "rifle",
            "grip": "trigger",
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
            "stock": [0.0, -0.015, -0.10, 0.0, -0.028, -0.33, 0.042, 0.018, 0.054],
            "support": [0.0, 0.032, 0.16, 0.0, 0.032, 0.42],
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # YUNI 4: `yuni_stalker_pneumatic_harpooner` (`hand: "R"`, `kind: "rifle"`, `grip: "trigger"`, `+Z`, `1.18 m`)
    # Total Z span: -0.34 (white-alloy buttstock) .. +0.84 (barbed Stalker harpoon tip) = 1.180 m!
    # Includes 3-node Verlet `Tassel_0 -> Tassel_0_tip` Stalker trophy tags!
    # -------------------------------------------------------------------------------------------------------
    m4 = gnat.NativePropMesh()
    # Salvaged white-enamel Ancient/Stalker alloy skeleton stock & shroud (`z = -0.34 .. +0.60`)
    add_swept_tube(
        m4,
        [(0.0, -0.030, -0.34), (0.0, -0.016, -0.16), (0.0, 0.008, -0.04), (0.0, 0.036, 0.12), (0.0, 0.038, 0.60)],
        [(0.016, 0.050), (0.015, 0.034), (0.018, 0.026), (0.024, 0.028), (0.021, 0.024)],
        mat_slot=0, n_seg=12,
    )
    # Underslung glowing cyan Stalker pneumatic pressure flask (`z = +0.10 .. +0.46`) + brass gauge
    add_swept_tube(m4, [(0.0, -0.012, 0.10), (0.0, -0.012, 0.46)], [(0.022, 0.022), (0.022, 0.022)], mat_slot=1, n_seg=14)
    for z_cap in (0.10, 0.46):
        m4.add_box((0.0, -0.012, z_cap), (0.024, 0.024, 0.014), mat_slot=2, bevel=0.003)
    # Barbed white-alloy Stalker harpoon shaft & twin barbs (`z = +0.58 .. +0.84`)
    add_swept_tube(m4, [(0.0, 0.040, 0.58), (0.0, 0.040, 0.80), (0.0, 0.040, 0.84)], [(0.008, 0.008), (0.007, 0.007), (0.0015, 0.0015)], mat_slot=0, n_seg=10)
    for sgn_b in (-1.0, 1.0):
        add_swept_tube(m4, [(0.0, 0.040, 0.81), (sgn_b * 0.026, 0.040, 0.73)], [(0.004, 0.006), (0.0015, 0.002)], mat_slot=0, n_seg=6)
    # Leather grip wrap (`z = -0.05 .. +0.03`)
    m4.add_box((0.0, -0.024, -0.015), (0.014, 0.036, 0.024), mat_slot=3, bevel=0.003)

    # 3-node Verlet `Tassel_0 -> Tassel_0_tip` Stalker carapace trophy tags under fore-end (`socket = (0.0, -0.034, 0.48)`)
    L1_st, L2_st = 0.085, 0.105
    m4_t1 = gnat.NativePropMesh()
    m4_t2 = gnat.NativePropMesh()
    add_swept_tube(m4_t1, [(0.0, 0.0, 0.0), (0.0, 0.0, L1_st)], [(0.004, 0.004), (0.005, 0.005)], mat_slot=2, n_seg=6)
    m4_t1.add_box((0.0, 0.0, L1_st * 0.62), (0.004, 0.016, 0.024), mat_slot=0, bevel=0.002)
    for dy_tag, sc_tag in ((-0.012, 0.92), (0.012, 1.00)):
        add_swept_tube(m4_t2, [(0.0, dy_tag * 0.4, 0.0), (0.0, dy_tag, L2_st * sc_tag)], [(0.003, 0.011), (0.002, 0.015)], mat_slot=0, n_seg=6)

    props.append(export_1k_prop_glb(
        "yuni_stalker_pneumatic_harpooner",
        m4,
        [
            {"color": "#edf1f5", "metallic": 0.88, "roughness": 0.22},
            {"color": "#28d4eb", "metallic": 0.06, "roughness": 0.15, "emissive": "#1ec8e6", "emissive_energy": 1.9},
            {"color": "#cc9c36", "metallic": 0.92, "roughness": 0.26},
            {"color": "#543a22", "metallic": 0.00, "roughness": 0.46},
        ],
        {
            "label": "Salvaged White-Alloy & Cyan-Flask Stalker Pneumatic Harpooner",
            "hand": "R",
            "kind": "rifle",
            "grip": "trigger",
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
            "stock": [0.0, -0.015, -0.10, 0.0, -0.025, -0.33, 0.044, 0.019, 0.056],
            "support": [0.0, 0.036, 0.18, 0.0, 0.036, 0.48],
        },
        tassel_spec=((0.0, -0.034, 0.48), L1_st, L2_st, m4_t1, m4_t2),
    ))

    # -------------------------------------------------------------------------------------------------------
    # YUNI 5: `yuni_butte_riot_buckler` (`hand: "L"`, `kind: "shield"`, `low_turn: 90`, `0.56 m`)
    # Outer face on `-X` (away from LeftForeArm!), top toward `-Y` (thumb-side on L!), rear handle at `x ~ -0.010`!
    # -------------------------------------------------------------------------------------------------------
    m5 = gnat.NativePropMesh()
    R_sh, C_sh = 7, 25
    pts_sf = np.zeros((R_sh, C_sh, 3), dtype=np.float32)
    pts_sb = np.zeros((R_sh, C_sh, 3), dtype=np.float32)
    uv_sb = np.zeros((R_sh, C_sh, 2), dtype=np.float32)
    for ir in range(R_sh):
        rf = max(0.02, ir / float(R_sh - 1))
        arch_x = -0.088 + 0.038 * (rf * rf)
        for jc in range(C_sh):
            ang = (jc % (C_sh - 1)) * (2.0 * math.pi / (C_sh - 1))
            # Rounded octagonal-oval gate buckler: 0.56 m tall (`y in -0.28..+0.28`), 0.44 m wide (`z in -0.22..+0.22`)
            py = math.cos(ang) * 0.280 * rf
            pz = math.sin(ang) * 0.220 * rf
            pts_sf[ir, jc] = (arch_x, py, pz)
            pts_sb[ir, jc] = (arch_x + 0.012, py, pz)
            # Map top (`py = -0.28`, thumb-side on L!) to `v = 0.0` so Gate Capitals read upright!
            uv_sb[ir, jc] = (0.5 + 0.46 * rf * math.sin(ang), 0.5 + 0.46 * rf * math.cos(ang))
    m5._append_grid(pts_sf, uv_sb, mat_slot=0, flip=True)
    m5._append_grid(pts_sb, uv_sb, mat_slot=1, flip=False)
    # Central white-alloy hyperboloid boss (`-X` peak) + rear grip handle clearing `LeftForeArm`
    m5.add_box((-0.094, 0.0, 0.0), (0.012, 0.056, 0.056), mat_slot=2, bevel=0.004)
    add_swept_tube(m5, [(-0.042, -0.075, 0.0), (-0.008, -0.048, 0.0), (-0.008, 0.048, 0.0), (-0.042, 0.075, 0.0)], [(0.011, 0.011)] * 4, mat_slot=3, n_seg=10)

    def _buckler_gate_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Yellow hyperboloid waist curve + 27-letter Yuni Gate Capital `GATE & WALL` stencil!
        dx = (u - 0.5) * 2.0
        dy = (v - 0.5) * 2.0
        hyp = np.abs(np.abs(dx) - (0.24 + 0.52 * (dy * dy))) < 0.075
        rim = np.hypot(dx, dy) > 0.82
        txt = render_yuni_gate_text_mask(np.clip((u - 0.16) / 0.68, 0.0, 1.0), np.clip((v - 0.36) / 0.28, 0.0, 1.0), "GATE&WALL") > 0.5
        in_txt_box = (u > 0.16) & (u < 0.84) & (v > 0.38) & (v < 0.62) & txt
        c_wht = lin_c("#edf1f5")
        c_yel = lin_c("#eebc24")
        c_slt = lin_c("#283038")
        alb = np.where(in_txt_box[..., None], c_slt[None, None, :], np.where((hyp | rim)[..., None], c_yel[None, None, :], c_wht[None, None, :]))
        return {
            "albedo_lin": alb,
            "roughness": np.where(hyp | rim | in_txt_box, 0.42, 0.22).astype(np.float32),
            "metallic": np.where(hyp | in_txt_box, 0.10, 0.88).astype(np.float32),
            "height": np.where(hyp | rim, 0.74, np.where(in_txt_box, 0.32, 0.52)).astype(np.float32),
            "ao": np.full((sh, W), 0.94, np.float32),
        }

    props.append(export_1k_prop_glb(
        "yuni_butte_riot_buckler",
        m5,
        [
            {"custom_band_fn": _buckler_gate_band},
            {"color": "#384048", "metallic": 0.72, "roughness": 0.38},
            {"color": "#eebc24", "metallic": 0.86, "roughness": 0.28},
            {"color": "#543820", "metallic": 0.00, "roughness": 0.52},
        ],
        {
            "label": "Yuni Outer-Wall White-Alloy & Hyperboloid Stencilled Gate Buckler",
            "hand": "L",
            "kind": "shield",
            "low_turn": 90,
            "grip": "fist",
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # YUNI 6: `yuni_stencil_brush` (`hand: "R"`, `kind: "tool"`, `0.24 m`: y = -0.09 .. +0.15)
    # -------------------------------------------------------------------------------------------------------
    m6 = gnat.NativePropMesh()
    m6.add_lathe([(-0.090, 0.005), (-0.080, 0.015), (-0.020, 0.013), (0.048, 0.018)], n_seg=14, mat_slot=0)
    m6.add_lathe([(0.048, 0.0195), (0.082, 0.0215)], n_seg=16, mat_slot=1)
    m6.add_lathe([(0.082, 0.0205), (0.122, 0.0235), (0.132, 0.0240)], n_seg=16, mat_slot=2)
    m6.add_lathe([(0.130, 0.0242), (0.146, 0.0225), (0.150, 0.008)], n_seg=16, mat_slot=3)

    props.append(export_1k_prop_glb(
        "yuni_stencil_brush",
        m6,
        [
            {"color": "#6e3422", "metallic": 0.0, "roughness": 0.48},
            {"color": "#cc9c36", "metallic": 0.92, "roughness": 0.26},
            {"color": "#cab998", "metallic": 0.0, "roughness": 0.84},
            {"color": "#e6a822", "metallic": 0.0, "roughness": 0.32},
        ],
        {
            "label": "Yuni Eucalyptus-Handle Hog-Bristle Ochre Stencil Dabber",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # YUNI 7: `yuni_meat_pie_floater` (`hand: "L"`, `kind: "tool"`, snout-safe edible, `0.16 m`)
    # Root = stamped butcher-paper tray (`z = -0.070 .. +0.090` = 0.160 m) + `Bite_0`, `Bite_1`, `Bite_2`!
    # -------------------------------------------------------------------------------------------------------
    m7_wrap = gnat.NativePropMesh()
    m7_wrap.add_box((0.026, 0.0, -0.005), (0.012, 0.068, 0.065), mat_slot=0, bevel=0.004)
    m7_b0 = gnat.NativePropMesh()  # Front bite (`z = +0.038 .. +0.090`, snout-safe forward projection!)
    m7_b0.add_box((0.036, 0.0, 0.064), (0.018, 0.056, 0.026), mat_slot=1, bevel=0.006)
    m7_b0.add_box((0.048, 0.0, 0.062), (0.008, 0.034, 0.018), mat_slot=2, bevel=0.004)
    m7_b1 = gnat.NativePropMesh()  # Mid floater crown (`z = -0.016 .. +0.040`, mushy-pea & gravy pool!)
    m7_b1.add_box((0.036, 0.0, 0.012), (0.019, 0.062, 0.028), mat_slot=1, bevel=0.006)
    m7_b1.add_box((0.050, 0.0, 0.012), (0.009, 0.040, 0.022), mat_slot=2, bevel=0.004)
    m7_b1.add_box((0.056, 0.0, 0.012), (0.005, 0.022, 0.014), mat_slot=3, bevel=0.003)
    m7_b2 = gnat.NativePropMesh()  # Rear crust heel (`z = -0.070 .. -0.014`)
    m7_b2.add_box((0.035, 0.0, -0.042), (0.018, 0.056, 0.028), mat_slot=1, bevel=0.006)

    props.append(export_1k_prop_glb(
        "yuni_meat_pie_floater",
        m7_wrap,
        [
            {"color": "#dfd3ba", "metallic": 0.0, "roughness": 0.76, "pattern": "yuni/relief", "pat_mix": 0.25},
            {"color": "#cf8c34", "metallic": 0.0, "roughness": 0.56},
            {"color": "#5d8536", "metallic": 0.0, "roughness": 0.42},
            {"color": "#5e2c18", "metallic": 0.0, "roughness": 0.24},
        ],
        {
            "label": "Yuni Outback Golden Hand-Pie & Pea-Gravy Floater in Stamped Paper",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "point": [0.038, 0.0, 0.086],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
        bite_stages=[("Bite_0", m7_b0), ("Bite_1", m7_b1), ("Bite_2", m7_b2)],
    ))

    # -------------------------------------------------------------------------------------------------------
    # YUNI 8: `yuni_surgeon_antivenom_kit` (`hand: "L"`, `kind: "tool"`, `0.28 m`: y = -0.14 .. +0.14)
    # -------------------------------------------------------------------------------------------------------
    m8 = gnat.NativePropMesh()
    # Stencilled tin & oiled-canvas medic roll (`y = -0.14 .. +0.14`, `z = -0.085 .. +0.085`)
    m8.add_box((0.018, 0.0, 0.0), (0.012, 0.140, 0.085), mat_slot=0, bevel=0.004)
    # Graduated glass-and-brass antivenom syringe (`y = -0.10 .. +0.09`, `z = -0.032`)
    add_swept_tube(m8, [(0.036, -0.08, -0.032), (0.036, 0.05, -0.032)], [(0.011, 0.011), (0.011, 0.011)], mat_slot=1, n_seg=10)
    add_swept_tube(m8, [(0.036, -0.11, -0.032), (0.036, -0.08, -0.032)], [(0.014, 0.014), (0.006, 0.006)], mat_slot=2, n_seg=8)
    add_swept_tube(m8, [(0.036, 0.05, -0.032), (0.036, 0.10, -0.032)], [(0.004, 0.004), (0.001, 0.001)], mat_slot=2, n_seg=6)
    # Stamped round `suture-gall` brass salve tin + serum ampoule (`z = +0.034`)
    m8.add_lathe([(0.028, 0.032), (0.044, 0.032)], n_seg=16, offset=(0.0, -0.055, 0.034), mat_slot=2)
    m8.add_box((0.036, 0.055, 0.034), (0.010, 0.042, 0.024), mat_slot=3, bevel=0.003)

    props.append(export_1k_prop_glb(
        "yuni_surgeon_antivenom_kit",
        m8,
        [
            {"color": "#e8e2d3", "metallic": 0.25, "roughness": 0.44, "pattern": "yuni/paintcol", "pat_mix": 0.35},
            {"color": "#48d6e0", "metallic": 0.05, "roughness": 0.14},
            {"color": "#cf9e36", "metallic": 0.92, "roughness": 0.26},
            {"color": "#c4412b", "metallic": 0.78, "roughness": 0.32},
        ],
        {
            "label": "Yuni Stencilled Tin Antivenom Syringe & Suture-Gall Medic Roll",
            "hand": "L",
            "kind": "tool",
            "grip": "flat",
            "upright": [1, 0, 0],
            "people": "yuni",
            "culture_label": "Yuni",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # QIBLAI 9: `qiblai_decree_prism_scepter` (`hand: "R"`, `kind: "mace"`, `1.12 m`: y = -0.34 .. +0.78)
    # 8-faceted rock-crystal & gilt 8-spoked Broken-Wheel Prismarch staff + 3-node Verlet silk tassel!
    # -------------------------------------------------------------------------------------------------------
    m9 = gnat.NativePropMesh()
    # Maroon-lacquered & gilt-banded staff (`y = -0.34 .. +0.52`)
    m9.add_lathe([(-0.34, 0.004), (-0.32, 0.019), (-0.29, 0.014), (0.48, 0.015), (0.53, 0.034)], n_seg=16, mat_slot=0)
    for yr in (-0.16, 0.14, 0.36, 0.51):
        m9.add_lathe([(yr - 0.010, 0.0175), (yr, 0.021), (yr + 0.010, 0.0175)], n_seg=16, mat_slot=1)
    # 8-faceted rock-crystal prism (`n_seg=8` exact octagon! `y = +0.55 .. +0.74`) + gilt finial (`+0.78`)
    m9.add_lathe([(0.55, 0.022), (0.645, 0.036), (0.74, 0.020)], n_seg=8, mat_slot=2)
    m9.add_lathe([(0.74, 0.022), (0.765, 0.012), (0.78, 0.003)], n_seg=12, mat_slot=1)
    # Gilt 8-spoked Broken-Wheel halo surrounding the rock-crystal prism (`r = 0.088`, broken 7/8 rim arc + 8 spokes!)
    wheel_c = np.array([0.0, 0.645, 0.0], dtype=np.float64)
    rim_pts = []
    for k_w in range(15):
        # Span 315 degrees (deliberate liturgical Broken-Wheel gap across the 8th arc!)
        ang = math.radians(22.5 + 315.0 * (k_w / 14.0))
        rim_pts.append((0.0, float(wheel_c[1]) + math.sin(ang) * 0.088, math.cos(ang) * 0.088))
    add_swept_tube(m9, rim_pts, [(0.0065, 0.0065)] * len(rim_pts), mat_slot=1, n_seg=8)
    for k_sp in range(8):
        ang_s = k_sp * (2.0 * math.pi / 8.0)
        r_end = 0.068 if k_sp == 0 else 0.086
        add_swept_tube(
            m9,
            [(0.0, float(wheel_c[1]) + math.sin(ang_s) * 0.028, math.cos(ang_s) * 0.028),
             (0.0, float(wheel_c[1]) + math.sin(ang_s) * r_end, math.cos(ang_s) * r_end)],
            [(0.0045, 0.0045), (0.0045, 0.0045)],
            mat_slot=1, n_seg=6,
        )

    L1_qb, L2_qb = 0.095, 0.125
    m9_t1, m9_t2 = gnat.NativePropMesh(), gnat.NativePropMesh()
    add_swept_tube(m9_t1, [(0.0, 0.0, 0.0), (0.0, 0.0, L1_qb)], [(0.005, 0.005), (0.008, 0.008)], mat_slot=1, n_seg=8)
    add_swept_tube(m9_t2, [(0.0, 0.0, 0.0), (0.0, 0.0, L2_qb)], [(0.009, 0.014), (0.004, 0.018)], mat_slot=3, n_seg=8)

    props.append(export_1k_prop_glb(
        "qiblai_decree_prism_scepter",
        m9,
        [
            {"color": "#6e151f", "metallic": 0.00, "roughness": 0.18},
            {"color": "#e3b546", "metallic": 0.96, "roughness": 0.21, "pattern": "xanadu/prismarchy-eight-spoke", "pat_mix": 0.30},
            {"color": "#e6f4fa", "metallic": 0.04, "roughness": 0.12, "emissive": "#8fd8f0", "emissive_energy": 0.85},
            {"color": "#1c8c94", "metallic": 0.08, "roughness": 0.34, "pattern": "xanadu/haft-rangi", "pat_mix": 0.70},
        ],
        {
            "label": "Qiblai Eight-Faceted Rock-Crystal & Broken-Wheel Prismarch Scepter",
            "hand": "R",
            "kind": "mace",
            "grip": "fist",
            "people": "xanadu",
            "culture_label": "Xanadu & Qiblai",
            "subset": "Yuni & Qiblai Cluster 1D Props",
            "blade": [0.54, 0.78],
            "support": [0.0, -0.14, 0.0, 0.0, 0.34, 0.0],
        },
        tassel_spec=((0.0, 0.525, -0.032), L1_qb, L2_qb, m9_t1, m9_t2),
    ))

    # -------------------------------------------------------------------------------------------------------
    # QIBLAI 10: `qiblai_honey_milk_ampulla` (`hand: "L"`, `kind: "tool"`, `0.22 m`: y = -0.07 .. +0.15)
    # -------------------------------------------------------------------------------------------------------
    m10 = gnat.NativePropMesh()
    m10.add_lathe(
        [(-0.070, 0.034), (-0.055, 0.022), (-0.015, 0.016), (0.035, 0.052), (0.085, 0.048), (0.118, 0.020), (0.142, 0.026), (0.150, 0.006)],
        n_seg=20, mat_slot=0,
    )
    m10.add_lathe([(0.052, 0.054), (0.068, 0.054)], n_seg=20, mat_slot=1)
    # Twin liturgical honey & milk swan-neck spouts (`±Z`) + turquoise cabochons (`±X`)
    for sgn_sp in (-1.0, 1.0):
        add_swept_tube(
            m10,
            [(0.0, 0.062, sgn_sp * 0.042), (0.0, 0.105, sgn_sp * 0.076), (0.0, 0.138, sgn_sp * 0.088)],
            [(0.010, 0.010), (0.007, 0.007), (0.005, 0.005)],
            mat_slot=1, n_seg=10,
        )
        m10.add_box((sgn_sp * 0.052, 0.060, 0.0), (0.006, 0.016, 0.016), mat_slot=2, bevel=0.003)

    props.append(export_1k_prop_glb(
        "qiblai_honey_milk_ampulla",
        m10,
        [
            {"color": "#d9e0e8", "metallic": 0.94, "roughness": 0.22},
            {"color": "#e0b246", "metallic": 0.95, "roughness": 0.24},
            {"color": "#1c969c", "metallic": 0.04, "roughness": 0.18},
        ],
        {
            "label": "Qiblai Twin-Spouted Silver & Turquoise Honey-Milk Liturgical Ampulla",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "xanadu",
            "culture_label": "Xanadu & Qiblai",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # QIBLAI 11: `qiblai_soundgrid_prayer_scroll` (`hand: "L"`, `kind: "tool"`, `grip: "flat"`, `0.34 m`)
    # Span: y = -0.17 .. +0.17 (0.340 m) with gilt-and-turquoise rollers & Tocharian sound-grid parchment!
    # -------------------------------------------------------------------------------------------------------
    m11 = gnat.NativePropMesh()
    # Maroon silk backing + illuminated Tocharian sound-grid parchment (`y = -0.145 .. +0.145`, `z = -0.095 .. +0.095`)
    m11.add_box((0.016, 0.0, 0.0), (0.004, 0.145, 0.098), mat_slot=0, bevel=0.002)
    m11.add_box((0.021, 0.0, 0.0), (0.0025, 0.132, 0.084), mat_slot=1, bevel=0.001)
    for z_rol in (-0.096, 0.096):
        add_swept_tube(m11, [(0.022, -0.170, z_rol), (0.022, 0.170, z_rol)], [(0.011, 0.011), (0.011, 0.011)], mat_slot=2, n_seg=12)
        for y_fin in (-0.165, 0.165):
            m11.add_box((0.022, y_fin, z_rol), (0.014, 0.008, 0.014), mat_slot=3, bevel=0.003)

    def _scroll_soundgrid_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        fr, gl = render_tocharian_soundgrid_mask(u, v, cols=8, rows=5)
        c_parch = lin_c("#f2ead5")
        c_gold = lin_c("#e3b23c")
        c_verm = lin_c("#a81e24")
        alb = np.where(gl[..., None] > 0.5, c_gold[None, None, :], np.where(fr[..., None] > 0.5, c_verm[None, None, :], c_parch[None, None, :]))
        return {
            "albedo_lin": alb,
            "roughness": np.where(gl > 0.5, 0.22, 0.68).astype(np.float32),
            "metallic": np.where(gl > 0.5, 0.92, 0.0).astype(np.float32),
            "height": np.where(gl > 0.5, 0.78, np.where(fr > 0.5, 0.60, 0.42)).astype(np.float32),
            "ao": np.full((sh, W), 0.95, np.float32),
        }

    props.append(export_1k_prop_glb(
        "qiblai_soundgrid_prayer_scroll",
        m11,
        [
            {"color": "#751824", "metallic": 0.06, "roughness": 0.38, "pattern": "xanadu/khalat-wheel-brocade", "pat_mix": 0.55},
            {"custom_band_fn": _scroll_soundgrid_band},
            {"color": "#dfb044", "metallic": 0.95, "roughness": 0.22},
            {"color": "#1c8f96", "metallic": 0.04, "roughness": 0.18},
        ],
        {
            "label": "Qiblai Gold-Illuminated Maroon-Silk Tocharian Sound-Grid Prayer Scroll",
            "hand": "L",
            "kind": "tool",
            "grip": "flat",
            "upright": [1, 0, 0],
            "people": "xanadu",
            "culture_label": "Xanadu & Qiblai",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # QIBLAI 12: `qiblai_damsel_hand_dulcimer` (`hand: "L"`, `kind: "tool"`, `0.46 m`: y = -0.23 .. +0.23)
    # Carved trapezoidal gilt-mulberry *dalsimar* psaltery with brass bridges & silver/gold wire courses!
    # -------------------------------------------------------------------------------------------------------
    m12 = gnat.NativePropMesh()
    # Trapezoidal soundbox (`z = -0.115` long bass rail `y = ±0.23`, `z = +0.115` treble rail `y = ±0.135`, total = 0.46 m!)
    P_top = np.zeros((2, 2, 3), dtype=np.float32)
    P_bot = np.zeros((2, 2, 3), dtype=np.float32)
    uv_q = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
    for iz, (zv, hw_y) in enumerate(((-0.115, 0.230), (0.115, 0.135))):
        P_top[iz, 0] = (0.044, -hw_y, zv)
        P_top[iz, 1] = (0.044, hw_y, zv)
        P_bot[iz, 0] = (0.012, -hw_y, zv)
        P_bot[iz, 1] = (0.012, hw_y, zv)
    m12._append_grid(P_top, uv_q, mat_slot=0, flip=True)
    m12._append_grid(P_bot, uv_q, mat_slot=1, flip=False)
    # Gilt-carved trapezoidal side rails
    rail_corners = [(0.028, -0.230, -0.115), (0.028, 0.230, -0.115), (0.028, 0.135, 0.115), (0.028, -0.135, 0.115), (0.028, -0.230, -0.115)]
    add_swept_tube(m12, rail_corners, [(0.017, 0.010)] * 5, mat_slot=2, n_seg=8, cap_ends=False)
    # 7 gleaming wire string courses + twin bridge rails across the soundboard (`x = 0.048`)
    for y_br in (-0.075, 0.075):
        add_swept_tube(m12, [(0.047, y_br, -0.092), (0.047, y_br * 0.65, 0.092)], [(0.004, 0.005), (0.004, 0.005)], mat_slot=2, n_seg=6)
    for ks in range(7):
        zf = -0.090 + 0.180 * (ks / 6.0)
        hw_s = 0.215 - 0.085 * ((ks / 6.0))
        add_swept_tube(m12, [(0.050, -hw_s, zf), (0.050, hw_s, zf)], [(0.0018, 0.0018), (0.0018, 0.0018)], mat_slot=3, n_seg=6)

    props.append(export_1k_prop_glb(
        "qiblai_damsel_hand_dulcimer",
        m12,
        [
            {"color": "#854c27", "metallic": 0.05, "roughness": 0.36, "pattern": "xanadu/prismarchy-eight-spoke", "pat_mix": 0.42},
            {"color": "#5e3318", "metallic": 0.00, "roughness": 0.48},
            {"color": "#dfb042", "metallic": 0.94, "roughness": 0.24},
            {"color": "#e6ecf2", "metallic": 0.96, "roughness": 0.18},
        ],
        {
            "label": "Qiblai Sunny-Dome Gilt-Mulberry Trapezoidal Damsel Hand-Dulcimer",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "upright": [1, 0, 0],
            "people": "xanadu",
            "culture_label": "Xanadu & Qiblai",
            "subset": "Yuni & Qiblai Cluster 1D Props",
        },
    ))

    return props


# ===========================================================================================================
# 5. LEGACY MODULE INTERCEPTOR (UPGRADES 13 YUNI TIERS -> `yqf_*` & 10 XANADU_EXPATS TIERS -> `qbf_xexp_*`)
# ===========================================================================================================

@contextmanager
def _intercept_legacy_to_prefixed_v2(
    prefix_fn: Callable[[str], str],
    captured_m: List[Dict[str, Any]],
    captured_f: List[Dict[str, Any]],
    gid_map: Dict[str, str],
):
    """Intercept `assemble_garment` across `garments.*` modules, remap GIDs to `yqf_*` / `qbf_*` so ZERO
    existing `.glb`s are touched, and compile through `compile_piece` (1K PBR + mixed ORM + Head-weight strip)."""
    orig_assemble = core.assemble_garment
    orig_sample_ctex = gpaint.sample_cultural_tex

    def _v2_sample_ctex(key: str, w: int, h: int, fg: Any, bg: Any, pal_blend: float = 0.28):
        return orig_sample_ctex(key, w, h, fg, bg, pal_blend=min(float(pal_blend), 0.28))

    def _intercepted(
        gid: str,
        label: str,
        slot: str,
        culture: str,
        parts: Any,
        covers_hair: bool = False,
        covers_face: bool = False,
        open_torso: bool = False,
        legged: bool = False,
        allow_floating: bool = False,
        **extra_kw: Any,
    ) -> Dict[str, Any]:
        new_gid = prefix_fn(gid)
        gid_map[gid] = new_gid
        ent = compile_piece(
            culture=culture,
            gid=new_gid,
            label=label,
            slot=slot,
            parts=parts,
            covers_hair=covers_hair,
            covers_face=covers_face,
            legged=legged,
            open_torso=open_torso,
            allow_floating=allow_floating,
        )
        if core.BODY_ID == "mpfb_male":
            captured_m.append(ent)
        else:
            captured_f.append(ent)
        return ent

    core.assemble_garment = _intercepted
    gpaint.sample_cultural_tex = _v2_sample_ctex
    patched_mods = []
    for mod_name, mod_obj in list(sys.modules.items()):
        if mod_obj is not None and mod_name.startswith("garments.") and hasattr(mod_obj, "assemble_garment"):
            if getattr(mod_obj, "assemble_garment") is orig_assemble:
                setattr(mod_obj, "assemble_garment", _intercepted)
                patched_mods.append(mod_obj)
    try:
        yield
    finally:
        core.assemble_garment = orig_assemble
        gpaint.sample_cultural_tex = orig_sample_ctex
        for mod_obj in patched_mods:
            setattr(mod_obj, "assemble_garment", orig_assemble)


def compile_upgraded_yuni_13_legacy_tiers(only_sex: Optional[str] = None) -> Tuple[List[Dict[str, Any]], List[Dict[str, Any]], Dict[str, str]]:
    """Re-compile all 13 legacy `yuni` tiers (`yuni.py` + `build_yuni_military.py`) to 1K PBR under `yqf_*`."""
    yuni_mod = importlib.import_module("garments.cultures.yuni")
    ymil_mod = importlib.import_module("garments.cultures.build_yuni_military")
    ymil_mod._install_yuni_military_motifs()

    cap_m: List[Dict[str, Any]] = []
    cap_f: List[Dict[str, Any]] = []
    gid_map: Dict[str, str] = {}

    def _yuni_pref(old_gid: str) -> str:
        if old_gid.startswith("yuni_"):
            return "yqf_" + old_gid[len("yuni_"):]
        return "yqf_" + old_gid

    sex_pairs = (("m", "mpfb_male"), ("f", "mpfb_female")) if only_sex is None else ((only_sex, "mpfb_male" if only_sex == "m" else "mpfb_female"),)
    with _intercept_legacy_to_prefixed_v2(_yuni_pref, cap_m, cap_f, gid_map):
        for sx, bid in sex_pairs:
            yuni_mod._build_yuni_peasant(sx, bid)
            yuni_mod._build_yuni_trade(sx, bid)
            yuni_mod._build_yuni_noble(sx, bid)
            yuni_mod._build_yuni_trooper(sx, bid)
            yuni_mod._build_yuni_geomancer(sx, bid)
            yuni_mod._build_yuni_sentinel(sx, bid)
            yuni_mod._build_yuni_breacher(sx, bid)
            ymil_mod._build_yuni_headgear(sx, bid)
            ymil_mod._build_yuni_torsos_and_backs(sx, bid)
            ymil_mod._build_yuni_shared_gear(sx, bid)
        set_body("mpfb_male")

    for it in cap_m + cap_f:
        it["made_by"] = "godot_native_v2"
        it["godot_native"] = True
    return cap_m, cap_f, gid_map


def compile_xanadu_expats_10_tiers(only_sex: Optional[str] = None) -> Tuple[List[Dict[str, Any]], List[Dict[str, Any]], Dict[str, Any]]:
    """Port `xanadu_expats` (`10` M+F tiers = `120` pieces) to 100% 1K PBR under `qbf_xexp_*`."""
    xexp_mod = importlib.import_module("garments.cultures.xanadu_expats")
    xexp_mod._install_caravaneer_motifs()
    cap_m: List[Dict[str, Any]] = []
    cap_f: List[Dict[str, Any]] = []
    gid_map: Dict[str, str] = {}

    def _xexp_pref(old_gid: str) -> str:
        return "qbf_" + old_gid

    builders = (
        xexp_mod._build_b1_xan_yuni_envoy,
        xexp_mod._build_b2_xan_geo_concession,
        xexp_mod._build_b3_xan_izani_banker,
        xexp_mod._build_b4_xan_hired_musketeer,
        xexp_mod._build_b5_xan_dalab_envoy,
        xexp_mod._build_b6_xan_glazier_steward,
        xexp_mod._build_b7_xan_glazier_cutter,
        xexp_mod._build_b8_xan_saffron_prismarch,
        xexp_mod._build_b9_xan_pearl_comprador,
        xexp_mod._build_b10_xan_citadel_envoy,
    )
    sex_pairs = (("m", "mpfb_male"), ("f", "mpfb_female")) if only_sex is None else ((only_sex, "mpfb_male" if only_sex == "m" else "mpfb_female"),)
    with _intercept_legacy_to_prefixed_v2(_xexp_pref, cap_m, cap_f, gid_map):
        for sx, bid in sex_pairs:
            for fn_b in builders:
                fn_b(sx, bid)
        set_body("mpfb_male")

    core_peoples = json.loads((CORE_CHAR_DIR / "data" / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    xe_entry = copy.deepcopy(next(p for p in core_peoples if p["id"] == "xanadu_expats"))
    for sex_k in ("male", "female"):
        for tid, outf in xe_entry["outfits"][sex_k].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                old_g = outf.get(sl)
                if old_g and old_g.startswith("xexp_"):
                    outf[sl] = "qbf_" + old_g
                elif old_g in gid_map:
                    outf[sl] = gid_map[old_g]
    xe_entry["godot_native"] = True
    return cap_m, cap_f, xe_entry


# ===========================================================================================================
# 6. FIVE NEW YUNI 1K PBR TIERS (`yqf_{m,f}_*`, 6 SLOTS EACH = 60 GARMENTS)
# ===========================================================================================================

def _akubra_slouch_hat(
    gid: str,
    crown_paint: Any,
    brim_paint: Any,
    band_paint: Any,
    slouch_left: bool = True,
    corks: bool = False,
    veil_paint: Any = None,
    badge_paint: Any = None,
) -> List[Part]:
    """Spherical-dome Outback Akubra / slouch hat (`f_brow=0.63`, `f_low=-0.09`, zero ogive spire!)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    fwd = -bk
    bowl = pf.forged_skull_bowl(f"{gid}_crown", crown_paint, f_brow=0.63, f_low=-0.09, high=1.12, ease=0.0185, medial_comb=0.0015)
    bowl.paint = crown_paint
    hband = crown_band(f"{gid}_puggaree", band_paint, 0.63, 0.75, ease=0.0225, flare=0.004, rows=4, n=42)
    br = brim(f"{gid}_brim", 0.64, 0.128, brim_paint, ease=0.019, rows=5, n=42, droop=0.014 if not slouch_left else 0.006)
    z_eye_safe = float((a + (b - a) * (float(f_eyes) + 0.055))[2])
    Qb = br.P.copy()
    angs_b = np.linspace(0.0, 2.0 * math.pi, Qb.shape[1], endpoint=False)
    for ri in range(1, Qb.shape[0]):
        s_b = ri / float(Qb.shape[0] - 1)
        for cj, an in enumerate(angs_b):
            if slouch_left and math.sin(an) > 0.18:
                lift = (math.sin(an) ** 1.5) * s_b
                Qb[ri, cj] = Qb[0, cj] + (Qb[ri, cj] - Qb[0, cj]) * (1.0 - 0.42 * lift) + up * (0.076 * lift)
            if math.cos(an) < -0.30 and Qb[ri, cj, 2] < z_eye_safe:
                Qb[ri, cj, 2] = z_eye_safe
    br.P = Qb
    parts: List[Part] = [bowl, hband, br]

    if corks:
        outer = Qb[-1]
        cork_p = P("yqf_cork_tan", 0.06, fabric="leather.buckskin")
        for kc in range(6):
            idx_c = int(((kc + 0.5) * len(outer)) / 6) % len(outer)
            p_top = outer[idx_c].copy()
            parts.append(lib.capped_tube(f"{gid}_cork_{kc}", [p_top, p_top - up * 0.042], 0.0045, 0.0075, cork_p, n=6, rigid_joint="Head"))

    if veil_paint is not None:
        # Rear/side fly-veil / neck-suncloth extruded cleanly from occipital rim of bowl
        bowl_bot = bowl.P[0]
        C_n = len(bowl_bot)
        angs_n = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
        d_bk = ((angs_n - 1.5 * math.pi + math.pi) % (2.0 * math.pi)) - math.pi
        cols_bk = np.nonzero(np.abs(d_bk) <= 0.40 * math.pi)[0]
        cols_bk = cols_bk[np.argsort(d_bk[cols_bk])]
        Q_vl = np.zeros((5, len(cols_bk), 3), dtype=np.float64)
        for ri, frac in enumerate(np.linspace(0.0, 1.0, 5)):
            for ji, ci in enumerate(cols_bk):
                p0 = bowl_bot[ci]
                Q_vl[ri, ji] = p0 - up * (0.068 * frac) + bk * (0.022 * frac)
        v_pt = Part(f"{gid}_sun_veil", Q_vl, False, ["body"] * 5, veil_paint, rigid_joint="Head")
        parts.append(v_pt)

    if badge_paint is not None:
        if slouch_left:
            li = int(round(0.25 * Qb.shape[1]))
            pb = Qb[-2, li].copy() + left * 0.005
            parts.append(rosette(f"{gid}_slouch_badge", pb, left, fwd, 0.022, badge_paint, n=12, thick=0.009, rigid_joint="Head"))
        else:
            pb = a + (b - a) * 0.70 + fwd * 0.116
            parts.append(rosette(f"{gid}_front_badge", pb, fwd, left, 0.022, badge_paint, n=12, thick=0.009, rigid_joint="Head"))

    return parts


def build_new_yuni_5_tiers_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "yuni"
    items: List[Dict[str, Any]] = []

    p_oilskin = P("yqf_oilskin_khaki", 0.06, bands=[B("bottom", 0.0, 0.06, "yqf_ranger_stencil", "yqf_yuni_yellow", "yqf_oilskin_dark", 0.06)], panels=[PN(0.08, 0.92, "yqf_opal_bazin", "yqf_cork_tan", "yqf_oilskin_khaki", 0.18)], fabric="cloth.canvas.oiled")
    p_oil_dk = P("yqf_oilskin_dark", 0.05, bands=[B("bottom", 0.0, 0.03, "solid", "yqf_yuni_yellow")], fabric="cloth.canvas.oiled")
    p_akubra = P("yqf_akubra_felt", 0.05, bands=[B("bottom", 0.0, 0.03, "solid", "yqf_oilskin_dark")], fabric="cloth.felt.boiled")
    p_stalker_w = P("yqf_vault_white", 0.03, bands=[B("bottom", 0.0, 0.03, "yqf_hyperboloid_lattice", "yqf_stalker_cyan", "yqf_vault_white", 0.05)], fabric="metal.steel.brushed")
    p_cyan_flask = P("yqf_stalker_cyan", 0.02, fabric="glass.moonglass.leaded")
    p_brass = P("qbf_gilt_gold", 0.03, fabric="metal.brass")

    # --- 1. `yun_white_blade_ranger` (Ranger HQ Stalker-hunter) ---
    h1_pts = _akubra_slouch_hat(f"yqf_{s}_wbr_hat", p_akubra, p_akubra, p_oil_dk, slouch_left=True, corks=True, veil_paint=p_oilskin, badge_paint=p_stalker_w)
    items.append(compile_piece(cid, f"yqf_{s}_wbr_hat", "White-Blade Ranger Cork & Sun-Veil Slouch Hat", "head", h1_pts, covers_hair=True))

    tr1 = torso_tube(f"yqf_{s}_wbr_coat_trunk", core.TOP - 0.008, core.KNEE - 0.06, 0.023, p_oilskin, n=46, rows=20, hang_from=core.WAIST - 0.02, flare=0.082, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slv1 = lib.tapered_sleeves(f"yqf_{s}_wbr_coat", p_oilskin, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr1, slv1)
    col1 = stand_collar(f"yqf_{s}_wbr_col", p_oil_dk, high=0.024)
    pau1 = pf.forged_pauldrons(f"yqf_{s}_wbr_pauldron", p_stalker_w, trim_paint=p_brass, sides=(L, R), lames=3)
    for pp in pau1:
        pp.pbr = {"vault_alloy": True}
    sash1 = lib.proud_sash_baldric(f"yqf_{s}_wbr_bandolier", p_oil_dk, [tr1], width=0.056)
    blt1 = lib.proud_waist_belt(f"yqf_{s}_wbr_belt", core.WAIST - 0.024, core.WAIST + 0.026, p_oil_dk, [tr1, sash1])
    flasks1 = []
    for kf, zf in enumerate(np.linspace(core.WAIST + 0.05, core.CHEST + 0.03, 3)):
        pf_pt, _ = lib.anchor_on_part(sash1, chest_front(float(zf), 0.040, x=-0.06 + 0.05 * kf), sink=-0.008)
        fl = lib.capped_tube(f"yqf_{s}_wbr_flask_{kf}", [pf_pt - np.array([0, 0, 0.024]), pf_pt + np.array([0, 0, 0.024])], 0.012, 0.012, p_cyan_flask, n=8)
        fl.pbr = {"emissive": "#24d0eb", "emissive_energy": 1.6}
        fl.role = "band"
        fl.no_conform = True
        flasks1.append(fl)
    t1 = compile_piece(cid, f"yqf_{s}_wbr_coat", "White-Blade Oiled-Khaki Coat, Stalker Laminar Pauldrons & Cyan Bandolier", "torso", [tr1, col1] + slv1 + pau1 + [sash1, blt1] + flasks1)
    items.append(t1)

    glv1 = pf.forged_plate_gauntlets(f"yqf_{s}_wbr_vambraces", p_stalker_w, p_oil_dk)
    for gp in glv1:
        gp.pbr = {"vault_alloy": True}
    items.append(compile_piece(cid, f"yqf_{s}_wbr_vambraces", "Salvaged Stalker-Carapace & Oilskin Ranger Gauntlets", "gloves", glv1))

    tr_l1, _ = lib.tucked_trousers_and_boots(f"yqf_{s}_wbr_breeches", f"yqf_{s}_wbr_greaves", p_oil_dk, p_stalker_w, p_oil_dk, bag=0.014)
    items.append(compile_piece(cid, f"yqf_{s}_wbr_breeches", "Outback Reinforced Stalker-Hunter Breeches", "legs", tr_l1, legged=True))
    grv1 = pf.forged_greaves_and_sabatons(f"yqf_{s}_wbr_greaves", p_stalker_w, trim_paint=p_brass, boot_leather_paint=p_oil_dk)
    for gr_p in grv1:
        if "greave" in getattr(gr_p, "name", "") or "poleyn" in getattr(gr_p, "name", ""):
            gr_p.pbr = {"vault_alloy": True}
    items.append(compile_piece(cid, f"yqf_{s}_wbr_greaves", "White Stalker-Carapace Laminar Greaves & Drover Boots", "feet", grv1))
    items.append(compile_piece(cid, f"yqf_{s}_wbr_pack", "Ranger HQ Pneumatic Harpoon-Quiver & Stalker Scute Pack", "back",
                               lib.build_quiver_or_case_back(f"yqf_{s}_wbr_pack", t1, p_oil_dk, p_stalker_w, p_brass, fletch_paint=p_cyan_flask, n_projectiles=3)))

    # --- 2. `yun_ayan_guild_syndic` (Sahelian indigo/ochre grand boubou + trencadis pelisse, turbaned Akubra) ---
    p_bazin = P("yqf_sahel_indigo", 0.04, bands=[B("bottom", 0.0, 0.10, "yqf_sahel_embroidery", "yqf_sahel_ochre", "yqf_sahel_indigo", 0.08), B("top", 0.0, 0.03, "solid", "yqf_sahel_ochre")], panels=[PN(0.32, 0.68, "yqf_sahel_embroidery", "yqf_sahel_ochre", "yqf_sahel_indigo", 0.16), PN(0.05, 0.30, "yqf_opal_bazin", "yqf_sahel_ochre", "yqf_sahel_indigo", 0.22), PN(0.70, 0.95, "yqf_opal_bazin", "yqf_sahel_ochre", "yqf_sahel_indigo", 0.22)], fabric="cloth.bazin.damask")
    p_trenc_pelisse = P("yqf_sahel_ochre", 0.04, bands=[B("bottom", 0.0, 0.07, "yqf_trencadis", "yqf_yuni_yellow", "yqf_trenc_cobalt", 0.06)], panels=[PN(0.15, 0.85, "yqf_trencadis", "yqf_yuni_yellow", "yqf_trenc_cobalt", 0.14)], fabric="cloth.silk")
    tb_ak = _akubra_slouch_hat(f"yqf_{s}_syndic_hat", p_akubra, p_akubra, p_trenc_pelisse, slouch_left=False, badge_paint=p_brass)
    tb_wrap = head_rings(f"yqf_{s}_syndic_turban", 0.64, 0.86, 0.030, p_bazin, n=38, rows=5)
    items.append(compile_piece(cid, f"yqf_{s}_syndic_hat", "Turbaned Akubra Crown & Trencadis Guild Brooch", "head", tb_ak + [tb_wrap], covers_hair=True))

    tr2 = torso_tube(f"yqf_{s}_syndic_boubou_trunk", core.TOP - 0.008, core.ANKLE + 0.06, 0.024, p_bazin, n=48, rows=24, hang_from=core.WAIST - 0.01, flare=0.13, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slv2 = lib.tapered_sleeves(f"yqf_{s}_syndic_boubou", p_bazin, end="wrist", ease=0.024, ease_end=0.0085)
    lib.pre_expand_trunk_for_sleeves(tr2, slv2)
    pel2 = lib.proud_collar_shawl(f"yqf_{s}_syndic_pelisse", 0.122, p_trenc_pelisse, [tr2], drop=0.100)
    blt2 = lib.proud_waist_belt(f"yqf_{s}_syndic_sash", core.WAIST - 0.026, core.WAIST + 0.028, p_trenc_pelisse, [tr2])
    clasp_p, clasp_n = lib.anchor_on_part([tr2, pel2], chest_front(core.CHEST + 0.01, 0.034), sink=-0.006)
    clasp2 = rosette(f"yqf_{s}_syndic_clasp", clasp_p, clasp_n, np.array([1.0, 0.0, 0.0]), 0.030, p_trenc_pelisse, n=12, thick=0.010)
    clasp2.role = "band"
    clasp2.no_conform = True
    t2 = compile_piece(cid, f"yqf_{s}_syndic_boubou", "Sahelian Indigo-Ochre Grand Boubou & Trencadis-Clasped Pelisse", "torso", [tr2] + slv2 + [pel2, blt2, clasp2])
    items.append(t2)

    items.append(compile_piece(cid, f"yqf_{s}_syndic_cuffs", "Indigo Bazin & Brass-Signet Syndic Cuffs", "gloves",
                               list(full_gloves(f"yqf_{s}_syndic_cuffs", p_trenc_pelisse, p_bazin, f0=0.60, ease=0.015))))
    tr_l2, bt_f2 = lib.tucked_trousers_and_boots(f"yqf_{s}_syndic_trousers", f"yqf_{s}_syndic_boots", p_bazin, p_oil_dk, p_sahel := P("yqf_sahel_ochre", 0.05, fabric="leather.polished"), paint_cuff=p_trenc_pelisse)
    items.append(compile_piece(cid, f"yqf_{s}_syndic_trousers", "Embroidered Sahelian Indigo-Damask Guild Trousers", "legs", tr_l2, legged=True))
    items.append(compile_piece(cid, f"yqf_{s}_syndic_boots", "Ochre Morocco-Leather & Trencadis Guild Boots", "feet", bt_f2))
    items.append(compile_piece(cid, f"yqf_{s}_syndic_case", "Ayan Guild Charter & Trencadis Ledger Scroll-Pack", "back",
                               lib.build_quiver_or_case_back(f"yqf_{s}_syndic_case", t2, p_bazin, p_sahel, p_brass, fletch_paint=None, n_projectiles=0)))

    # --- 3. `yun_siphon_roper` (Pit-Head 04 sulfur-fume respirator hood & brass goggles, wax apron, winch harness) ---
    p_wax_leather = P("yqf_wax_apron", 0.05, bands=[B("bottom", 0.0, 0.05, "yqf_gate_capitals", "yqf_yuni_yellow", "yqf_wax_apron", 0.05)], fabric="leather.cuir_bouilli")
    p_sulf_cloth = P("yqf_sulfur_slate", 0.06, bands=[B("bottom", 0.0, 0.04, "solid", "yqf_yuni_yellow")], fabric="cloth.canvas.oiled")
    # Outside-in Pit-Head 04 respirator hood + brass goggles (`covers_hair=True, covers_face=True`)
    h3_pts = pf.forged_galea(f"yqf_{s}_roper_hood", p_sulf_cloth, p_brass, visor_style="knight_bellows", visor_paint=p_wax_leather, cheek_guards=False, neck_guard=True, goggles_lens_paint=p_cyan_flask)
    items.append(compile_piece(cid, f"yqf_{s}_roper_hood", "Pit-Head 04 Sulfur-Fume Respirator Hood & Brass Goggles", "head", h3_pts, covers_hair=True, covers_face=True))

    tr3 = torso_tube(f"yqf_{s}_roper_apron_trunk", core.TOP - 0.008, core.WAIST - 0.054, 0.023, p_sulf_cloth, n=46, rows=16)
    slv3 = lib.tapered_sleeves(f"yqf_{s}_roper_apron", p_sulf_cloth, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr3, slv3)
    yoke3 = lib.proud_collar_shawl(f"yqf_{s}_roper_yoke", 0.114, p_wax_leather, [tr3], drop=0.092)
    harn3 = lib.proud_sash_baldric(f"yqf_{s}_roper_winch_strap", p_brass, [tr3, yoke3], width=0.052)
    blt3 = lib.proud_waist_belt(f"yqf_{s}_roper_belt", core.WAIST - 0.030, core.WAIST + 0.028, p_wax_leather, [tr3, harn3])
    t3 = compile_piece(cid, f"yqf_{s}_roper_apron", "Pit-Head 04 Wax-Proofed Apron & Cliff-Winch Harness", "torso", [tr3] + slv3 + [yoke3, harn3, blt3])
    items.append(t3)

    items.append(compile_piece(cid, f"yqf_{s}_roper_gloves", "Wax-Dipped Siphon Roper Winch Gauntlets", "gloves",
                               pf.forged_vambraces(f"yqf_{s}_roper_gloves", p_wax_leather, trim_paint=p_brass)))
    legs3 = pf.forged_pteruges_skirt(f"yqf_{s}_roper_leggings", p_wax_leather, p_sulf_cloth, metal_trim_paint=p_brass, with_tassets=False)
    tr_l3, bt_f3 = lib.tucked_trousers_and_boots(f"yqf_{s}_roper_pants", f"yqf_{s}_roper_boots", p_sulf_cloth, p_wax_leather, p_sulf_cloth, paint_cuff=p_brass)
    items.append(compile_piece(cid, f"yqf_{s}_roper_pants", "Wax-Aproned Siphon Pit Canvas Trousers", "legs", tr_l3 + legs3, legged=True))
    items.append(compile_piece(cid, f"yqf_{s}_roper_boots", "Sulfur-Proofed Brass-Cleated Cliff Winch Boots", "feet", bt_f3))
    items.append(compile_piece(cid, f"yqf_{s}_roper_winchpack", "Pit-Head 04 Winch-Spool & Scrubber Canister Pack", "back",
                               lib.build_quiver_or_case_back(f"yqf_{s}_roper_winchpack", t3, p_wax_leather, p_brass, p_sulf_cloth, fletch_paint=None, n_projectiles=0)))

    # --- 4. `yun_chasm_spinner_rigger` (Spindle Fan copper-riveted climbing jerkin, iridescent spinner-cord, turquoise bracers) ---
    p_copper = P("yqf_copper_rivet", 0.04, fabric="metal.bronze")
    p_jerkin = P("yqf_eucalyptus", 0.06, bands=[B("bottom", 0.0, 0.05, "solid", "yqf_copper_rivet")], panels=[PN(0.10, 0.90, "yqf_paintcol", "yqf_cork_tan", "yqf_eucalyptus", 0.20)], fabric="leather.cuir_bouilli")
    p_spinner = P("yqf_spinner_irid", 0.03, bands=[B("bottom", 0.0, 0.02, "solid", "yqf_yuni_yellow")], fabric="cloth.silk.shot")
    p_turq_br = P("yqf_turq_bracer", 0.03, bands=[B("top", 0.0, 0.02, "solid", "yqf_copper_rivet"), B("bottom", 0.0, 0.02, "solid", "yqf_copper_rivet")], fabric="leather.polished")

    h4_pts = pf.forged_galea(f"yqf_{s}_spinner_helm", p_copper, p_turq_br, brim_w=0.038, cheek_guards=True, neck_guard=True)
    items.append(compile_piece(cid, f"yqf_{s}_spinner_helm", "Spindle-Fan Copper-Riveted Chasm Rigger Casque", "head", h4_pts, covers_hair=True))

    tr4 = torso_tube(f"yqf_{s}_spinner_jerkin_trunk", core.TOP - 0.008, core.WAIST - 0.056, 0.022, p_jerkin, n=46, rows=16)
    slv4 = lib.tapered_sleeves(f"yqf_{s}_spinner_jerkin", p_jerkin, end="wrist", ease=0.014, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tr4, slv4)
    gor4 = lib.proud_collar_shawl(f"yqf_{s}_spinner_collar", 0.110, p_copper, [tr4], drop=0.084)
    cord4 = lib.proud_sash_baldric(f"yqf_{s}_spinner_bandolier", p_spinner, [tr4, gor4], width=0.060)
    blt4 = lib.proud_waist_belt(f"yqf_{s}_spinner_belt", core.WAIST - 0.024, core.WAIST + 0.026, p_copper, [tr4, cord4])
    t4 = compile_piece(cid, f"yqf_{s}_spinner_jerkin", "Spindle-Fan Copper-Riveted Climbing Jerkin & Iridescent Spinner-Cord", "torso", [tr4] + slv4 + [gor4, cord4, blt4])
    items.append(t4)

    items.append(compile_piece(cid, f"yqf_{s}_spinner_bracers", "Turquoise-Inlaid & Copper-Riveted Spinner Wrist Bracers", "gloves",
                               pf.forged_vambraces(f"yqf_{s}_spinner_bracers", p_turq_br, trim_paint=p_copper)))
    tr_l4, bt_f4 = lib.tucked_trousers_and_boots(f"yqf_{s}_spinner_breeches", f"yqf_{s}_spinner_boots", p_jerkin, p_copper, p_oil_dk, paint_cuff=p_turq_br)
    items.append(compile_piece(cid, f"yqf_{s}_spinner_breeches", "Chasm-Harness Copper-Studded Climbing Breeches", "legs", tr_l4, legged=True))
    items.append(compile_piece(cid, f"yqf_{s}_spinner_boots", "Spindle-Fan Crag-Hook Climbing Boots", "feet", bt_f4))
    items.append(compile_piece(cid, f"yqf_{s}_spinner_cordpack", "Coiled Iridescent Spinner-Cord & Grapnel Pack", "back",
                               lib.build_quiver_or_case_back(f"yqf_{s}_spinner_cordpack", t4, p_jerkin, p_spinner, p_copper, fletch_paint=p_turq_br, n_projectiles=2)))

    # --- 5. `yun_qanat_aggi_irrigant` (sun-bleached work-smock, rolled wading trousers, reed sun-brim hat w/ AGRIC. & MECH. badge) ---
    p_smock = P("yqf_sun_smock", 0.06, bands=[B("bottom", 0.0, 0.065, "yqf_agric_stencil", "yqf_sahel_indigo", "yqf_sun_smock", 0.06)], panels=[PN(0.34, 0.66, "yqf_agric_stencil", "yqf_sahel_indigo", "yqf_sun_smock", 0.12)], fabric="cloth.cotton.coarse")
    p_reed = P("yqf_reed_straw", 0.07, bands=[B("bottom", 0.0, 0.03, "solid", "yqf_eucalyptus")], fabric="straw.reed.plaited")
    p_wade = P("yqf_eucalyptus", 0.06, bands=[B("bottom", 0.0, 0.06, "solid", "yqf_sun_smock")], fabric="cloth.weave.twill")

    h5_pts = _akubra_slouch_hat(f"yqf_{s}_aggi_reed_hat", p_reed, p_reed, p_wade, slouch_left=False, badge_paint=p_brass)
    items.append(compile_piece(cid, f"yqf_{s}_aggi_reed_hat", "Reed Sun-Brim Irrigant Hat & AGRIC. & MECH. Brass Badge", "head", h5_pts, covers_hair=True))

    tr5 = torso_tube(f"yqf_{s}_aggi_smock_trunk", core.TOP - 0.008, core.WAIST - 0.056, 0.023, p_smock, n=44, rows=16)
    slv5 = lib.tapered_sleeves(f"yqf_{s}_aggi_smock", p_smock, end="elbow", ease=0.018, ease_end=0.015)
    lib.pre_expand_trunk_for_sleeves(tr5, slv5)
    col5 = stand_collar(f"yqf_{s}_aggi_col", p_wade, high=0.022)
    ker5 = lib.proud_collar_shawl(f"yqf_{s}_aggi_kerchief", 0.104, p_wade, [tr5], drop=0.078)
    blt5 = lib.proud_waist_belt(f"yqf_{s}_aggi_belt", core.WAIST - 0.024, core.WAIST + 0.024, p_oil_dk, [tr5])
    t5 = compile_piece(cid, f"yqf_{s}_aggi_smock", "Sun-Bleached AGRIC. & MECH. Qanat Irrigant Work-Smock", "torso", [tr5, col5] + slv5 + [ker5, blt5])
    items.append(t5)

    items.append(compile_piece(cid, f"yqf_{s}_aggi_wraps", "Canvas Qanat Sluice-Gate Hand Wraps", "gloves",
                               list(full_gloves(f"yqf_{s}_aggi_wraps", p_smock, p_oil_dk, f0=0.68, ease=0.014))))
    tr_l5, bt_f5 = lib.tucked_trousers_and_boots(f"yqf_{s}_aggi_trousers", f"yqf_{s}_aggi_boots", p_wade, p_oil_dk, p_smock, paint_cuff=p_wade, boot_top=0.36)
    items.append(compile_piece(cid, f"yqf_{s}_aggi_trousers", "Rolled-Cuff Qanat Channel Wading Trousers", "legs", tr_l5, legged=True))
    items.append(compile_piece(cid, f"yqf_{s}_aggi_boots", "Mud-Proofed Qanat Sluice Wading Boots", "feet", bt_f5))
    items.append(compile_piece(cid, f"yqf_{s}_aggi_pack", "Qanat Sluice-Wrench & Reed Water-Gourd Pack", "back",
                               lib.build_quiver_or_case_back(f"yqf_{s}_aggi_pack", t5, p_reed, p_wade, p_brass, fletch_paint=None, n_projectiles=0)))

    return items


# ===========================================================================================================
# 7. FOUR XANADU LEGACY SLOT PATCHES + FOUR NEW QIBLAI TIERS (`qbf_{m,f}_*`, 56 GARMENTS)
# ===========================================================================================================

def build_qiblai_and_xanadu_patches_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "xanadu"
    items: List[Dict[str, Any]] = []

    p_gilt = P("qbf_gilt_gold", 0.04, bands=[B("bottom", 0.0, 0.22, "qbf_peacock", "qbf_prism_turq", "qbf_gilt_gold", 0.14)], fabric="metal.gold")
    p_maroon = P("qbf_monk_maroon", 0.06, bands=[B("bottom", 0.0, 0.08, "qbf_prism_wheel", "qbf_gilt_gold", "qbf_monk_maroon", 0.12)], panels=[PN(0.08, 0.92, "qbf_khalat_wheel", "qbf_gilt_gold", "qbf_monk_maroon", 0.20)], fabric="cloth.brocade.damask")
    p_saffron = P("qbf_zen_saffron", 0.06, bands=[B("bottom", 0.0, 0.06, "qbf_soundgrid", "qbf_gilt_gold", "qbf_monk_maroon", 0.08)], fabric="cloth.silk.golden_cable")
    p_kora_wool = P("qbf_kora_wool", 0.08, bands=[B("bottom", 0.0, 0.07, "qbf_cholet", "qbf_zen_saffron", "qbf_monk_maroon", 0.08)], fabric="cloth.wool.fulled")
    p_urushi = P("qbf_urushi_maroon", 0.04, bands=[B("bottom", 0.0, 0.05, "solid", "qbf_gilt_gold")], panels=[PN(0.08, 0.92, "qbf_char_aina", "qbf_gilt_gold", "qbf_urushi_maroon", 0.18)], fabric="armor.lamellar.urushi")
    p_turq_silk = P("qbf_prism_turq", 0.05, bands=[B("bottom", 0.0, 0.08, "qbf_peacock", "qbf_gilt_gold", "qbf_prism_turq", 0.12)], panels=[PN(0.08, 0.92, "qbf_damsel_tap", "qbf_gilt_gold", "qbf_prism_turq", 0.22)], fabric="cloth.silk.shot")

    # --- A. 4 Bespoke 1K PBR Trousers patching the 4 remaining legacy slots on `xanadu` ---
    p_bcn_tr = P("qbf_beacon_char", 0.05, bands=[B("bottom", 0.0, 0.04, "solid", "qbf_gilt_gold")], fabric="cloth.canvas.oiled")
    items.append(compile_piece(cid, f"qbf_{s}_beacon_trousers", "Chiraghan Oil-Proof Charcoal & Gilt Beacon Engineer Trousers", "legs",
                               list(trousers(f"qbf_{s}_beacon_trousers", p_bcn_tr, ease=0.013, ease_end=0.0085, cuff=core.ANKLE + 0.03)), legged=True))

    p_irid_tr = P("qbf_prism_turq", 0.04, bands=[B("bottom", 0.0, 0.05, "qbf_moonglass", "qbf_gilt_gold", "qbf_prism_violet", 0.08)], fabric="cloth.silk.shot")
    items.append(compile_piece(cid, f"qbf_{s}_iridescent_trousers", "Renbo-Phal Peacock & Opal Shot-Silk Prism Trousers", "legs",
                               list(trousers(f"qbf_{s}_iridescent_trousers", p_irid_tr, ease=0.013, ease_end=0.0085, cuff=core.ANKLE + 0.03)), legged=True))

    p_lily_tr = P("qbf_prism_white", 0.05, bands=[B("bottom", 0.0, 0.04, "solid", "qbf_lily_celadon")], fabric="cloth.cotton.muslin")
    items.append(compile_piece(cid, f"qbf_{s}_lily_trousers", "Order of the White Lily Bleached & Celadon Hospitaler Trousers", "legs",
                               list(trousers(f"qbf_{s}_lily_trousers", p_lily_tr, ease=0.013, ease_end=0.0085, cuff=core.ANKLE + 0.03)), legged=True))

    p_viz_tr = P("qbf_vizier_plum", 0.04, bands=[B("bottom", 0.0, 0.05, "qbf_mosaic_broc", "qbf_gilt_gold", "qbf_vizier_plum", 0.10)], fabric="cloth.silk.golden_cable")
    items.append(compile_piece(cid, f"qbf_{s}_vizier_trousers", "Divan of Xanadu Mulberry-Plum & Gold-Cable Court Shalwar", "legs",
                               list(trousers(f"qbf_{s}_vizier_trousers", p_viz_tr, ease=0.014, ease_end=0.0085, bag=0.016, cuff=core.ANKLE + 0.03)), legged=True))

    # --- B1. `qib_prismarch_councillor` (tiered gilt-and-brocade mitred crown + 8-spoke wheel pectoral over Tibetan mantle) ---
    a, b, up, bk, left = head_frame()
    fwd = -bk
    h_sp = float(np.linalg.norm(b - a))
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    m_bowl = pf.forged_skull_bowl(f"qbf_{s}_councillor_mitre_base", p_maroon, f_brow=0.63, f_low=-0.09, high=1.14, ease=0.018)
    m_bowl.paint = p_maroon
    tier1 = crown_band(f"qbf_{s}_mitre_t1", p_gilt, 0.63, 0.78, ease=0.023, flare=0.010, rows=5, n=40)
    tier2 = crown_band(f"qbf_{s}_mitre_t2", p_saffron, 0.78, 0.96, ease=0.018, flare=-0.004, rows=5, n=36)
    mitre_crest = fan(f"qbf_{s}_mitre_rigs_lnga", 0.03, 0.11, 1.35, p_gilt, rows=6, cols=13, tilt=0.12, center=a_mid + up * (0.76 * h_sp) + fwd * 0.105, up_vec=up, side_vec=left, rigid_joint="Head")
    items.append(compile_piece(cid, f"qbf_{s}_councillor_mitre", "Qiblai Tiered Gilt & Brocade Mitred Prismarch Crown", "head", [m_bowl, tier1, tier2, mitre_crest], covers_hair=True))

    tr_q1 = torso_tube(f"qbf_{s}_councillor_chuba_trunk", core.TOP - 0.008, core.ANKLE + 0.06, 0.023, p_maroon, n=48, rows=24, hang_from=core.WAIST - 0.01, flare=0.12, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slv_q1 = lib.tapered_sleeves(f"qbf_{s}_councillor_chuba", p_saffron, end="wrist", ease=0.018, ease_end=0.0082)
    lib.pre_expand_trunk_for_sleeves(tr_q1, slv_q1)
    mnt_q1 = lib.proud_collar_shawl(f"qbf_{s}_councillor_mantle", 0.122, p_saffron, [tr_q1], drop=0.102)
    zen_q1 = lib.proud_sash_baldric(f"qbf_{s}_councillor_zen", p_gilt, [tr_q1, mnt_q1], width=0.058)
    blt_q1 = lib.proud_waist_belt(f"qbf_{s}_councillor_belt", core.WAIST - 0.026, core.WAIST + 0.028, p_gilt, [tr_q1, zen_q1])
    w_pt, w_n = lib.anchor_on_part([tr_q1, mnt_q1, zen_q1], chest_front(core.CHEST + 0.01, 0.038), sink=-0.007)
    wheel_pec = rosette(f"qbf_{s}_councillor_wheel", w_pt, w_n, np.array([1.0, 0.0, 0.0]), 0.038, p_gilt, n=8, thick=0.011)
    wheel_pec.role = "band"
    wheel_pec.no_conform = True
    tq1 = compile_piece(cid, f"qbf_{s}_councillor_chuba", "Tibetan Liturgical Mantle & Eight-Spoke Broken-Wheel Pectoral", "torso", [tr_q1] + slv_q1 + [mnt_q1, zen_q1, blt_q1, wheel_pec])
    items.append(tq1)

    items.append(compile_piece(cid, f"qbf_{s}_councillor_cuffs", "Gilt Sound-Grid Liturgical Prayer Cuffs", "gloves",
                               list(full_gloves(f"qbf_{s}_councillor_cuffs", p_gilt, p_maroon, f0=0.60, ease=0.015))))
    tr_lq1, bt_fq1 = lib.tucked_trousers_and_boots(f"qbf_{s}_councillor_trousers", f"qbf_{s}_councillor_lham", p_maroon, p_gilt, p_maroon, paint_cuff=p_saffron)
    items.append(compile_piece(cid, f"qbf_{s}_councillor_trousers", "Maroon & Saffron Silk-Brocade Monastic Under-Trousers", "legs", tr_lq1, legged=True))
    items.append(compile_piece(cid, f"qbf_{s}_councillor_lham", "Upturned Gilt-Piped Tibetan Liturgical Lham Boots", "feet", bt_fq1))
    items.append(compile_piece(cid, f"qbf_{s}_councillor_cape", "Eight-Spoke Brocade Decree Councillor Mantle", "back",
                               lib.dorsal_cloth_cape(f"qbf_{s}_councillor_cape", tq1, p_maroon)))

    # --- B2. `qib_kora_pilgrim` (unbleached white wool chuba, saffron/maroon zen, 3-circuit tally cord) ---
    h_q2 = _akubra_slouch_hat(f"qbf_{s}_pilgrim_hat", p_kora_wool, p_kora_wool, p_maroon, slouch_left=False, badge_paint=p_turq_silk)
    items.append(compile_piece(cid, f"qbf_{s}_pilgrim_hat", "Sacred-Alph Felt & Cholet-Banded Kora Pilgrim Hat", "head", h_q2, covers_hair=True))

    tr_q2 = torso_tube(f"qbf_{s}_pilgrim_chuba_trunk", core.TOP - 0.008, core.KNEE - 0.06, 0.023, p_kora_wool, n=46, rows=20, hang_from=core.WAIST - 0.01, flare=0.088, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slv_q2 = lib.tapered_sleeves(f"qbf_{s}_pilgrim_chuba", p_kora_wool, end="wrist", ease=0.016, ease_end=0.0080)
    lib.pre_expand_trunk_for_sleeves(tr_q2, slv_q2)
    zen_shw = lib.proud_collar_shawl(f"qbf_{s}_pilgrim_shawl", 0.116, p_maroon, [tr_q2], drop=0.092)
    zen_diag = lib.proud_sash_baldric(f"qbf_{s}_pilgrim_zen", p_saffron, [tr_q2, zen_shw], width=0.064)
    blt_q2 = lib.proud_waist_belt(f"qbf_{s}_pilgrim_cord_belt", core.WAIST - 0.024, core.WAIST + 0.026, p_maroon, [tr_q2, zen_diag])
    # 3-circuit knotted tally cord & turquoise *gau* reliquary box at chest
    gau_p, gau_n = lib.anchor_on_part([tr_q2, zen_shw, zen_diag], chest_front(core.CHEST - 0.005, 0.040), sink=-0.007)
    gau_box = rosette(f"qbf_{s}_pilgrim_gau", gau_p, gau_n, np.array([1.0, 0.0, 0.0]), 0.028, p_turq_silk, n=8, thick=0.012)
    gau_box.role = "band"
    gau_box.no_conform = True
    tq2 = compile_piece(cid, f"qbf_{s}_pilgrim_chuba", "Unbleached White-Wool Chuba, Saffron-Maroon Zen & Three-Circuit Tally Cord", "torso", [tr_q2] + slv_q2 + [zen_shw, zen_diag, blt_q2, gau_box])
    items.append(tq2)

    items.append(compile_piece(cid, f"qbf_{s}_pilgrim_wraps", "Fulled-Wool Prostration Pilgrim Hand-Wraps", "gloves",
                               list(full_gloves(f"qbf_{s}_pilgrim_wraps", p_maroon, p_kora_wool, f0=0.64, ease=0.014))))
    tr_lq2, bt_fq2 = lib.tucked_trousers_and_boots(f"qbf_{s}_pilgrim_trousers", f"qbf_{s}_pilgrim_boots", p_kora_wool, p_maroon, p_kora_wool, paint_cuff=p_saffron)
    items.append(compile_piece(cid, f"qbf_{s}_pilgrim_trousers", "Highland Unbleached Wool Kora Walking Trousers", "legs", tr_lq2, legged=True))
    items.append(compile_piece(cid, f"qbf_{s}_pilgrim_boots", "Cholet-Striped Yak-Felt Kora Pilgrim Lham Boots", "feet", bt_fq2))
    items.append(compile_piece(cid, f"qbf_{s}_pilgrim_pack", "Woven Pilgrim Prayer-Mat & Incense-Tube Pack", "back",
                               lib.build_quiver_or_case_back(f"qbf_{s}_pilgrim_pack", tq2, p_kora_wool, p_saffron, p_maroon, fletch_paint=None, n_projectiles=0)))

    # --- B3. `qib_temple_mountain_warden` (maroon lacquer & gilt-brass Chahar-Aina mirror-plate lamellar, gilt wheel-crest helm) ---
    h_q3 = pf.forged_galea(f"qbf_{s}_warden_helm", p_urushi, p_gilt, crest_paint=p_gilt, cheek_guards=True, neck_guard=True, brow_peak=True)
    items.append(compile_piece(cid, f"qbf_{s}_warden_helm", "Temple-Mountain Gilt Wheel-Crest & Maroon Lacquer Kulah", "head", h_q3, covers_hair=True))

    cui_q3, fn_q3 = pf.forged_cuirass(f"qbf_{s}_warden_cuirass", p_urushi, trim_paint=p_gilt, style="lamellar", plackart=True)
    slv_q3 = lib.tapered_sleeves(f"qbf_{s}_warden_cuirass", p_maroon, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui_q3, slv_q3)
    pau_q3 = pf.forged_pauldrons(f"qbf_{s}_warden_pauldrons", p_urushi, trim_paint=p_gilt, lames=3)
    gor_q3 = pf.forged_gorget(f"qbf_{s}_warden_gorget", p_gilt, p_urushi, [cui_q3])
    blt_q3 = lib.proud_waist_belt(f"qbf_{s}_warden_belt", core.WAIST - 0.022, core.WAIST + 0.026, p_gilt, [cui_q3])
    mirror_p, mirror_n = lib.anchor_on_part([cui_q3], chest_front(core.CHEST + 0.015, 0.038), sink=-0.007)
    char_aina = rosette(f"qbf_{s}_warden_char_aina", mirror_p, mirror_n, np.array([1.0, 0.0, 0.0]), 0.044, p_gilt, n=8, thick=0.010)
    char_aina.role = "band"
    char_aina.no_conform = True
    tq3 = compile_piece(cid, f"qbf_{s}_warden_cuirass", "Maroon-Lacquer Lamellar & Gilt-Brass Chahar-Aina Mirror Cuirass", "torso", [cui_q3] + slv_q3 + fn_q3(cui_q3) + pau_q3 + gor_q3 + [blt_q3, char_aina])
    items.append(tq3)

    items.append(compile_piece(cid, f"qbf_{s}_warden_gauntlets", "Gilt-Damascened Chahar-Aina Bazuband Gauntlets", "gloves",
                               pf.forged_plate_gauntlets(f"qbf_{s}_warden_gauntlets", p_urushi, p_gilt)))
    tr_lq3, _ = lib.tucked_trousers_and_boots(f"qbf_{s}_warden_tassets", f"qbf_{s}_warden_greaves", p_maroon, p_gilt, p_urushi)
    tas_q3 = pf.forged_pteruges_skirt(f"qbf_{s}_warden_kilt", p_urushi, p_maroon, metal_trim_paint=p_gilt, with_tassets=True, tasset_paint=p_gilt)
    items.append(compile_piece(cid, f"qbf_{s}_warden_tassets", "Maroon-Lacquer & Gilt-Brass Lamellar Temple Tassets", "legs", tr_lq3 + tas_q3, legged=True))
    items.append(compile_piece(cid, f"qbf_{s}_warden_greaves", "Gilded Shin-Greave & Maroon-Leather Temple Sabatons", "feet",
                               pf.forged_greaves_and_sabatons(f"qbf_{s}_warden_greaves", p_gilt, trim_paint=p_urushi, boot_leather_paint=p_maroon)))
    items.append(compile_piece(cid, f"qbf_{s}_warden_cape", "Temple-Mountain Maroon & Gold Eight-Spoke Warden Cloak", "back",
                               lib.dorsal_cloth_cape(f"qbf_{s}_warden_cape", tq3, p_maroon)))

    # --- B4. `qib_damsel_cantor` (turquoise-and-gold silk chuba, 8-ribboned wheel headdress) ---
    c_cap = pf.forged_skull_bowl(f"qbf_{s}_cantor_cap", p_turq_silk, f_brow=0.64, f_low=-0.08, high=1.08, ease=0.0175)
    c_cap.paint = p_turq_silk
    diad_band = crown_band(f"qbf_{s}_cantor_diadem", p_gilt, 0.63, 0.76, ease=0.020, flare=0.006, rows=4, n=40)
    p_wh, _ = lib.anchor_on_part([c_cap, diad_band], a_mid + up * (0.76 * h_sp) + fwd * 0.12, sink=-0.004)
    wheel_halo = rosette(f"qbf_{s}_cantor_wheel", p_wh, fwd, left, 0.036, p_gilt, n=8, thick=0.010, rigid_joint="Head")
    ribbons_8: List[Part] = []
    monastery_cols = ("qbf_prism_crimson", "qbf_prism_saffron", "qbf_prism_gold", "qbf_prism_green", "qbf_prism_turq", "qbf_prism_blue", "qbf_prism_violet", "qbf_prism_white")
    for kr, col_k in enumerate(monastery_cols):
        az = math.radians(-125.0 + 250.0 * (kr / 7.0))  # fan around sides & back so face is 100% clear!
        d_az = bk * math.cos(az * 0.55) + left * math.sin(az)
        d_az /= max(float(np.linalg.norm(d_az)), 1e-6)
        r_top, _ = lib.anchor_on_part(diad_band, a_mid + up * (0.65 * h_sp) + d_az * 0.12, sink=0.002)
        r_mid = r_top - up * 0.085 + d_az * 0.018 + bk * 0.015
        r_bot = r_top - up * 0.170 + d_az * 0.032 + bk * 0.030
        ribbons_8.append(ribbon_strip(f"qbf_{s}_cantor_rib_{kr}", [r_top, r_mid, r_bot], [0.016, 0.020, 0.012], d_az, P(col_k, 0.03, fabric="cloth.silk.shot"), rigid_joint="Head"))
    items.append(compile_piece(cid, f"qbf_{s}_cantor_headdress", "Sunny-Dome Eight-Ribboned Wheel Cantor Headdress", "head", [c_cap, diad_band, wheel_halo] + ribbons_8, covers_hair=True))

    tr_q4 = torso_tube(f"qbf_{s}_cantor_chuba_trunk", core.TOP - 0.008, core.ANKLE + 0.06, 0.022, p_turq_silk, n=48, rows=24, hang_from=core.WAIST - 0.01, flare=0.13, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    slv_q4 = lib.tapered_sleeves(f"qbf_{s}_cantor_chuba", p_turq_silk, end="wrist", ease=0.020, ease_end=0.0082)
    lib.pre_expand_trunk_for_sleeves(tr_q4, slv_q4)
    col_q4 = lib.proud_collar_shawl(f"qbf_{s}_cantor_collar", 0.116, p_gilt, [tr_q4], drop=0.088)
    blt_q4 = lib.proud_waist_belt(f"qbf_{s}_cantor_sash", core.WAIST - 0.026, core.WAIST + 0.028, p_gilt, [tr_q4])
    tq4 = compile_piece(cid, f"qbf_{s}_cantor_chuba", "Turquoise-and-Gold Shot-Silk Damsel Cantor Chuba", "torso", [tr_q4] + slv_q4 + [col_q4, blt_q4])
    items.append(tq4)

    items.append(compile_piece(cid, f"qbf_{s}_cantor_wristlets", "Turquoise & Gilt-Filigree Mezrab Psaltery Wristlets", "gloves",
                               list(full_gloves(f"qbf_{s}_cantor_wristlets", p_gilt, p_turq_silk, f0=0.66, ease=0.014))))
    tr_lq4, bt_fq4 = lib.tucked_trousers_and_boots(f"qbf_{s}_cantor_shalwar", f"qbf_{s}_cantor_slippers", p_turq_silk, p_gilt, p_turq_silk, paint_cuff=p_gilt, boot_top=0.30)
    items.append(compile_piece(cid, f"qbf_{s}_cantor_shalwar", "Caves-of-Ice Turquoise Shot-Silk Cantor Shalwar", "legs", tr_lq4, legged=True))
    items.append(compile_piece(cid, f"qbf_{s}_cantor_slippers", "Embroidered Gilt-Mulberry & Turquoise Cantor Slippers", "feet", bt_fq4))
    items.append(compile_piece(cid, f"qbf_{s}_cantor_veilcape", "Gossamer Turquoise & Gold Sunny-Dome Cantor Shawl", "back",
                               lib.dorsal_cloth_cape(f"qbf_{s}_cantor_veilcape", tq4, p_turq_silk)))

    return items


# ===========================================================================================================
# 8. THREE NAMED HEROES & RECRUITABLE PC (`yhr_{m,f}_*`, `share: 0.0` `tier_patches` = 36 GARMENTS)
# ===========================================================================================================

def build_3_heroes_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    fwd = -bk
    h_sp = float(np.linalg.norm(b - a))
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)

    # =======================================================================================================
    # HERO 1: `hero_high_emmo_of_yuni` (The High Emmo of Yuni · Chancellor of the Grand Vault)
    # =======================================================================================================
    p_emmo_silk = P("yqf_sahel_indigo", 0.04, bands=[B("bottom", 0.0, 0.11, "yqf_trencadis", "yqf_yuni_yellow", "yqf_trenc_cobalt", 0.06)], panels=[PN(0.32, 0.68, "yqf_trencadis", "yqf_yuni_yellow", "yqf_trenc_emerald", 0.12), PN(0.04, 0.30, "yqf_opal_bazin", "yqf_yuni_yellow", "yqf_sahel_indigo", 0.22), PN(0.70, 0.96, "yqf_opal_bazin", "yqf_yuni_yellow", "yqf_sahel_indigo", 0.22)], fabric="cloth.silk.shot")
    p_emmo_trenc = P("yqf_trenc_cobalt", 0.03, bands=[B("bottom", 0.0, 0.05, "yqf_trencadis", "yqf_yuni_yellow", "yqf_trenc_coral", 0.05)], panels=[PN(0.0, 1.0, "yqf_trencadis", "yqf_yuni_yellow", "yqf_trenc_cobalt", 0.10)], fabric="ceramic.mask.porcelain")
    p_vault_metal = P("yqf_vault_white", 0.03, fabric="metal.steel.brushed")
    p_vault_glow = P("yqf_vault_blue", 0.02, fabric="glass.moonglass.leaded")
    p_gold_24k = P("qbf_gilt_gold", 0.03, fabric="metal.gold")

    # 1A. Head: White Ancient-metal hyperboloid diadem w/ glowing blue Vault-glass inlays over velvet occipital cap
    em_cap = pf.forged_skull_bowl(f"yhr_{s}_emmo_cap", p_emmo_silk, f_brow=0.63, f_low=-0.09, high=1.06, ease=0.018)
    em_cap.paint = p_emmo_silk
    diad_lo = crown_band(f"yhr_{s}_emmo_diad_lo", p_vault_metal, 0.64, 0.74, ease=0.023, flare=0.004, rows=4, n=40)
    diad_lo.pbr = {"vault_alloy": True}
    diad_hi_c = a_mid + up * (1.14 * h_sp)
    diad_struts: List[Part] = [em_cap, diad_lo]
    top_pts_ring = []
    for ks in range(10):
        ang0 = ks * (2.0 * math.pi / 10.0)
        for tw in (0.95, -0.95):
            an0 = ang0 + tw * (-0.5)
            d0_s = bk * math.cos(an0) + left * math.sin(an0)
            p0_s, _ = lib.anchor_on_part(diad_lo, a_mid + up * (0.69 * h_sp) + d0_s * 0.12, sink=0.002)
            st_pts = [p0_s]
            for uf in (0.25, 0.50, 0.75, 1.0):
                an_s = ang0 + tw * (uf - 0.5)
                d_s = bk * math.cos(an_s) + left * math.sin(an_s)
                r_s = (0.104 - 0.018 * math.sin(math.pi * uf)) + 0.012 * (uf ** 2)
                st_pts.append((a_mid + up * ((0.69 + 0.45 * uf) * h_sp)) + d_s * r_s)
            if tw > 0:
                top_pts_ring.append(st_pts[-1])
            sp_pt = lib.capped_tube(f"yhr_{s}_emmo_strut_{ks}_{1 if tw > 0 else 0}", st_pts, 0.0045, 0.0042, p_vault_metal, n=7, rigid_joint="Head")
            sp_pt.pbr = {"vault_alloy": True}
            diad_struts.append(sp_pt)
        if ks % 2 == 0:
            d_gm_r = bk * math.cos(ang0) + left * math.sin(ang0)
            p_gm, d_gm = lib.anchor_on_part(diad_lo, a_mid + up * (0.70 * h_sp) + d_gm_r * 0.12, sink=-0.004)
            gm = rosette(f"yhr_{s}_emmo_vglass_{ks}", p_gm, d_gm, up, 0.016, p_vault_glow, n=10, thick=0.009, rigid_joint="Head")
            gm.pbr = {"emissive": "#24b6ff", "emissive_energy": 2.0}
            diad_struts.append(gm)
    top_ring_pts = top_pts_ring + [top_pts_ring[0]]
    tr_ring = lib.capped_tube(f"yhr_{s}_emmo_diad_top", top_ring_pts, 0.006, 0.006, p_vault_metal, n=8, rigid_joint="Head")
    tr_ring.pbr = {"vault_alloy": True}
    diad_struts.append(tr_ring)
    items.append(compile_piece("yuni", f"yhr_{s}_emmo_hyperboloid_diadem", "High Emmo White Ancient-Alloy & Vault-Glass Hyperboloid Diadem", "head", diad_struts, covers_hair=True))

    # 1B. Torso: Gaudi trencadis polychrome silk-and-ceramic academic cope + 3D gold `&` collar chain!
    em_cope = torso_tube(f"yhr_{s}_emmo_cope_trunk", core.TOP - 0.008, core.ANKLE + 0.06, 0.023, p_emmo_silk, n=48, rows=24, hang_from=core.WAIST - 0.01, flare=0.13, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    em_slvs = lib.tapered_sleeves(f"yhr_{s}_emmo_cope", p_emmo_silk, end="wrist", ease=0.020, ease_end=0.0085)
    lib.pre_expand_trunk_for_sleeves(em_cope, em_slvs)
    em_hood = lib.proud_collar_shawl(f"yhr_{s}_emmo_trencadis_hood", 0.124, p_emmo_trenc, [em_cope], drop=0.102)
    em_sash = lib.proud_waist_belt(f"yhr_{s}_emmo_sash", core.WAIST - 0.028, core.WAIST + 0.028, p_emmo_trenc, [em_cope])
    # Sculpted 3D 24k Gold Collar Chain + Centered 27th-Letter `&` Ampersand Pectoral!
    ch_curve = [
        lib.anchor_on_part(
            [em_cope, em_hood],
            chest_front(core.TOP - 0.028 - 0.055 * math.cos((uf - 0.5) * 0.90 * math.pi), 0.036, x=math.sin((uf - 0.5) * 0.90 * math.pi) * 0.102),
            sink=-0.004,
        )[0]
        for uf in np.linspace(0.0, 1.0, 13)
    ]
    gold_collar_ch = lib.capped_tube(f"yhr_{s}_emmo_gold_chain", ch_curve, 0.0075, 0.0075, p_gold_24k, n=8)
    gold_collar_ch.role = "band"
    gold_collar_ch.no_conform = True
    amp_c, amp_n = lib.anchor_on_part([em_cope, em_hood], chest_front(core.CHEST + 0.008, 0.038), sink=-0.006)
    amp_pts = [
        amp_c + np.array([0.018, -0.004, -0.024]),
        amp_c + np.array([-0.016, -0.005, 0.004]),
        amp_c + np.array([0.000, -0.006, 0.026]),
        amp_c + np.array([0.016, -0.005, 0.012]),
        amp_c + np.array([-0.018, -0.005, -0.016]),
        amp_c + np.array([0.002, -0.006, -0.026]),
        amp_c + np.array([0.022, -0.004, -0.004]),
    ]
    amp_glyph = lib.capped_tube(f"yhr_{s}_emmo_ampersand", amp_pts, 0.0058, 0.0058, p_gold_24k, n=8)
    amp_glyph.role = "band"
    amp_glyph.no_conform = True
    t_emmo = compile_piece("yuni", f"yhr_{s}_emmo_trencadis_cope", "Chancellor's Gaudi Trencadis Academic Cope & Gold Ampersand Chain", "torso", [em_cope] + em_slvs + [em_hood, em_sash, gold_collar_ch, amp_glyph])
    items.append(t_emmo)

    em_glv = pf.forged_vambraces(f"yhr_{s}_emmo_vault_cuffs", p_vault_metal, trim_paint=p_gold_24k)
    for gp in em_glv:
        gp.pbr = {"vault_alloy": True}
    items.append(compile_piece("yuni", f"yhr_{s}_emmo_vault_cuffs", "White Vault-Alloy & Gold Chancellor Convocation Cuffs", "gloves", em_glv))
    em_tr, em_bt = lib.tucked_trousers_and_boots(f"yhr_{s}_emmo_convocation_trousers", f"yhr_{s}_emmo_mosaic_shoes", p_emmo_silk, p_gold_24k, p_emmo_trenc, paint_cuff=p_gold_24k, boot_top=0.32)
    items.append(compile_piece("yuni", f"yhr_{s}_emmo_convocation_trousers", "Indigo Opal-Bazin Convocation Under-Trousers", "legs", em_tr, legged=True))
    items.append(compile_piece("yuni", f"yhr_{s}_emmo_mosaic_shoes", "Glazed Trencadis & Gold-Buckled Chancellor Court Shoes", "feet", em_bt))
    items.append(compile_piece("yuni", f"yhr_{s}_emmo_chancellor_cape", "Grand Vault Polychrome Trencadis & Silk Academic Train", "back",
                               lib.dorsal_cloth_cape(f"yhr_{s}_emmo_chancellor_cape", t_emmo, p_emmo_silk, z_hem=core.ANKLE + 0.06)))

    # =======================================================================================================
    # HERO 2: `hero_arch_prismarch_of_qiblai` (Speaker of the Eight Spokes · Sunny-Dome Crown & 8-Hued Khalat)
    # =======================================================================================================
    p_sunny_gold = P("qbf_gilt_gold", 0.03, bands=[B("bottom", 0.0, 0.05, "qbf_eight_spokes", "qbf_prism_turq", "qbf_gilt_gold", 0.06)], fabric="metal.gold")
    p_crystal = P("qbf_crystal_ice", 0.02, fabric="glass.moonglass.leaded")

    # 2A. Head: Sunny-Dome golden crown + Caves-of-Ice crystal spires + 8-spoked Broken-Wheel halo
    pr_dome = pf.forged_skull_bowl(f"yhr_{s}_prism_sunny_dome", p_sunny_gold, f_brow=0.63, f_low=-0.09, high=1.22, ease=0.0185, medial_comb=0.0025)
    pr_brow = crown_band(f"yhr_{s}_prism_brow", p_sunny_gold, 0.62, 0.76, ease=0.0235, flare=0.011, rows=5, n=42)
    apex_pr = pr_dome.P[-1].mean(axis=0) - up * 0.004
    pr_cupola = lib.capped_tube(f"yhr_{s}_prism_finial", [apex_pr, apex_pr + up * 0.088], 0.028, 0.005, p_sunny_gold, n=12, rigid_joint="Head")
    p_pr_halo, _ = lib.anchor_on_part([pr_dome, pr_brow], a_mid + up * (0.80 * h_sp) + fwd * 0.12, sink=-0.004)
    pr_halo = rosette(f"yhr_{s}_prism_wheel_halo", p_pr_halo, fwd, left, 0.042, p_sunny_gold, n=8, thick=0.011, rigid_joint="Head")
    ice_spires: List[Part] = [pr_dome, pr_brow, pr_cupola, pr_halo]
    eight_hex = ("#b01e28", "#e68a1e", "#ebc038", "#237d52", "#1b8c94", "#1d448f", "#59267a", "#f2efe6")
    for ki in range(8):
        ang_i = math.radians(-110.0 + 220.0 * (ki / 7.0))
        d_i = fwd * math.cos(ang_i) + left * math.sin(ang_i)
        p_base_i, _ = lib.anchor_on_part(pr_brow, a_mid + up * (0.72 * h_sp) + d_i * 0.12, sink=0.002)
        ice_sp = lib.capped_tube(f"yhr_{s}_prism_ice_{ki}", [p_base_i, p_base_i + up * 0.064 + d_i * 0.008], 0.0085, 0.0025, p_crystal, n=6, rigid_joint="Head")
        ice_spires.append(ice_sp)
    items.append(compile_piece("xanadu", f"yhr_{s}_prismarch_sunny_crown", "Sunny-Dome Golden Mandala & Caves-of-Ice Arch-Prismarch Crown", "head", ice_spires, covers_hair=True))

    # 2B. Torso: 8-hued prismatic brocade *khalat* w/ raised 24k gold Tocharian *Kubla Khan* sound-grid calligraphy!
    khalat = torso_tube(f"yhr_{s}_prism_khalat_trunk", core.TOP - 0.008, core.ANKLE + 0.06, 0.024, p_sunny_gold, n=52, rows=24, hang_from=core.WAIST - 0.01, flare=0.135, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)

    def _eight_hue_soundgrid_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # 8 vertical woven silk brocade panels in the 8 canonical Qiblai monastery colours!
        sec_idx = np.floor((u * 8.0) % 8.0).astype(np.int32)
        pal_lin = np.stack([lin_c(hx) for hx in eight_hex], axis=0)
        base_silk = pal_lin[sec_idx]
        damask = 0.88 + 0.20 * (0.5 + 0.5 * np.sin(u * 96.0 * math.pi) * np.cos(v * 64.0 * math.pi))[..., None]
        alb = base_silk * damask
        # Raised 24k gold Tocharian *Kubla Khan* sound-grid calligraphy registers on chest, cuffs & hem!
        fr, gl = render_tocharian_soundgrid_mask(u, v, cols=16, rows=8)
        in_reg = (v < 0.22) | (v > 0.78) | (np.abs(u - 0.50) < 0.14)
        seam_gold = np.abs(((u * 8.0) % 1.0) - 0.5) > 0.46
        gold_mask = (in_reg & ((gl > 0.5) | (fr > 0.5))) | seam_gold
        c_gld = lin_c("#f0c248")
        alb = np.where(gold_mask[..., None], c_gld[None, None, :], alb)
        return {
            "albedo_lin": alb.astype(np.float32),
            "roughness": np.where(gold_mask, 0.21, 0.36).astype(np.float32),
            "metallic": np.where(gold_mask, 0.95, 0.04).astype(np.float32),
            "height": np.where(gold_mask, 0.80, 0.44 * damask[..., 0]).astype(np.float32),
            "ao": np.full((sh_h, W), 0.94, np.float32),
        }

    khalat.custom_pbr_fn = _eight_hue_soundgrid_pbr
    pr_slvs = lib.tapered_sleeves(f"yhr_{s}_prism_khalat", p_sunny_gold, end="wrist", ease=0.020, ease_end=0.0082)
    for sp in pr_slvs:
        sp.custom_pbr_fn = _eight_hue_soundgrid_pbr
    lib.pre_expand_trunk_for_sleeves(khalat, pr_slvs)
    pr_shawl = lib.proud_collar_shawl(f"yhr_{s}_prism_collar", 0.124, p_sunny_gold, [khalat], drop=0.100)
    pr_sash = lib.proud_waist_belt(f"yhr_{s}_prism_belt", core.WAIST - 0.028, core.WAIST + 0.030, p_sunny_gold, [khalat])
    sp_p, sp_n = lib.anchor_on_part([khalat, pr_shawl], chest_front(core.CHEST + 0.012, 0.038), sink=-0.007)
    sp_wheel = rosette(f"yhr_{s}_prism_pectoral", sp_p, sp_n, np.array([1.0, 0.0, 0.0]), 0.042, p_sunny_gold, n=8, thick=0.012)
    sp_wheel.role = "band"
    sp_wheel.no_conform = True
    t_prism = compile_piece("xanadu", f"yhr_{s}_prismarch_eight_hue_khalat", "Eight-Hued Prismatic Brocade & Gold Tocharian Sound-Grid Khalat", "torso", [khalat] + pr_slvs + [pr_shawl, pr_sash, sp_wheel])
    items.append(t_prism)

    items.append(compile_piece("xanadu", f"yhr_{s}_prismarch_decree_cuffs", "Twenty-Four-Karat Sound-Grid Blessing Cuffs", "gloves",
                               pf.forged_vambraces(f"yhr_{s}_prismarch_decree_cuffs", p_sunny_gold, trim_paint=p_crystal)))
    p_pr_silk = P("qbf_zen_saffron", 0.04, bands=[B("bottom", 0.0, 0.06, "qbf_soundgrid", "qbf_gilt_gold", "qbf_monk_maroon", 0.08)], fabric="cloth.silk.golden_cable")
    pr_tr, pr_bt = lib.tucked_trousers_and_boots(f"yhr_{s}_prismarch_silk_trousers", f"yhr_{s}_prismarch_gilt_lham", p_pr_silk, p_sunny_gold, P("qbf_prism_white", 0.04, fabric="cloth.silk"), paint_cuff=p_sunny_gold)
    items.append(compile_piece("xanadu", f"yhr_{s}_prismarch_silk_trousers", "Saffron & Gold Sound-Grid Silk Monastic Under-Robes", "legs", pr_tr, legged=True))
    items.append(compile_piece("xanadu", f"yhr_{s}_prismarch_gilt_lham", "Gilt-Embroidered White Silk Sovereign Lham Boots", "feet", pr_bt))
    pr_cape = lib.dorsal_cloth_cape(f"yhr_{s}_prismarch_prismatic_mantle", t_prism, p_sunny_gold, z_hem=core.ANKLE + 0.05)
    pr_cape[0].custom_pbr_fn = _eight_hue_soundgrid_pbr
    items.append(compile_piece("xanadu", f"yhr_{s}_prismarch_prismatic_mantle", "Speaker of the Eight Spokes Prismatic Brocade Mantle", "back", pr_cape))

    # =======================================================================================================
    # HERO 3: `pc_yuni_white_blade_captain` (Recruitable White-Blade Ranger Captain PC)
    # Asymmetrical salvaged Stalker white-alloy shoulder/forearm plate over weathered oilskin duster, cork slouch hat!
    # =======================================================================================================
    p_cap_oil = P("yqf_oilskin_khaki", 0.06, bands=[B("bottom", 0.0, 0.07, "yqf_ranger_stencil", "yqf_yuni_yellow", "yqf_oilskin_dark", 0.06)], panels=[PN(0.08, 0.92, "yqf_opal_bazin", "yqf_cork_tan", "yqf_oilskin_khaki", 0.20)], fabric="cloth.canvas.oiled")
    p_cap_dk = P("yqf_oilskin_dark", 0.05, bands=[B("bottom", 0.0, 0.03, "solid", "yqf_yuni_yellow")], fabric="cloth.canvas.oiled")
    p_cap_felt = P("yqf_akubra_felt", 0.05, fabric="cloth.felt.boiled")

    # 3A. Head: Weathered cork slouch hat + salvaged Stalker white-alloy mandibulate brow crest & cyan optic monocle
    cap_hat = _akubra_slouch_hat(f"yhr_{s}_wbcap_slouch_hat", p_cap_felt, p_cap_felt, p_cap_dk, slouch_left=True, corks=True, badge_paint=p_vault_metal)
    _, _, _, _, _, _, f_eyes_c, _, _, x_eye_c = head_landmarks_exact()
    p_mon = a + (b - a) * f_eyes_c + fwd * 0.104 - left * x_eye_c
    p_mon_anc, _ = lib.anchor_on_part(cap_hat[0], a + (b - a) * 0.65 + fwd * 0.095 - left * (x_eye_c + 0.030), sink=0.002)
    mon_arm = strap(f"yhr_{s}_wbcap_mon_arm", [p_mon_anc, p_mon + left * 0.004], 0.007, p_gold_24k, rigid_joint="Head")
    mon_rim = rosette(f"yhr_{s}_wbcap_monocle", p_mon, fwd, left, 0.019, p_gold_24k, n=12, thick=0.009, rigid_joint="Head")
    mon_lns = rosette(f"yhr_{s}_wbcap_mon_lens", p_mon + fwd * 0.004, fwd, left, 0.013, p_vault_glow, n=10, thick=0.006, rigid_joint="Head")
    mon_lns.pbr = {"emissive": "#28d4eb", "emissive_energy": 1.7}
    items.append(compile_piece("yuni", f"yhr_{s}_wbcap_slouch_hat", "White-Blade Captain Cork Slouch Hat & Stalker Optic Loupe", "head", cap_hat + [mon_arm, mon_rim, mon_lns], covers_hair=True))

    # 3B. Torso: Weathered oilskin duster + ASYMMETRICAL Left (`L`, `+X`) salvaged Stalker white-alloy shoulder plate + trophy tags!
    cap_duster = torso_tube(f"yhr_{s}_wbcap_duster_trunk", core.TOP - 0.008, core.KNEE - 0.08, 0.023, p_cap_oil, n=48, rows=22, hang_from=core.WAIST - 0.02, flare=0.095, group_below=core.CROTCH + 0.02, hull_from=core.WAIST)
    cap_slvs = lib.tapered_sleeves(f"yhr_{s}_wbcap_duster", p_cap_oil, end="wrist", ease=0.016, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cap_duster, cap_slvs)
    cap_capelet = lib.proud_collar_shawl(f"yhr_{s}_wbcap_capelet", 0.118, p_cap_dk, [cap_duster], drop=0.094)
    # ASYMMETRICAL Left-only (`sides=(L,)`) 4-lame salvaged Stalker white-alloy shoulder pauldron!
    asym_pau = pf.forged_pauldrons(f"yhr_{s}_wbcap_stalker_pauldron", p_vault_metal, trim_paint=p_gold_24k, sides=(L,), lames=4, haute_piece=True)
    for ap in asym_pau:
        ap.pbr = {"vault_alloy": True}
    cap_baldric = lib.proud_sash_baldric(f"yhr_{s}_wbcap_bandolier", p_cap_dk, [cap_duster, cap_capelet], width=0.056)
    cap_belt = lib.proud_waist_belt(f"yhr_{s}_wbcap_belt", core.WAIST - 0.026, core.WAIST + 0.028, p_cap_dk, [cap_duster, cap_baldric])
    # Sculpted 3D Stalker white-alloy trophy tags hanging at hip belt (paired w/ 3-node Verlet `Tassel_0` on harpooner!)
    trophy_tags: List[Part] = []
    for kt, dx_t in enumerate((-0.075, -0.048, -0.022)):
        pt_t, _ = lib.anchor_on_part(cap_belt, [dx_t, -0.17, core.WAIST - 0.010], sink=-0.006)
        tg = ribbon_strip(f"yhr_{s}_wbcap_tag_{kt}", [pt_t, pt_t + np.array([0.0, -0.005, -0.068 - 0.012 * kt])], [0.016, 0.022], [0.0, -1.0, 0.0], p_vault_metal, rigid_joint="Hips")
        tg.pbr = {"vault_alloy": True}
        trophy_tags.append(tg)
    t_wbcap = compile_piece("yuni", f"yhr_{s}_wbcap_stalker_duster", "Captain's Weathered Oilskin Duster & Asymmetric Stalker White-Alloy Pauldron", "torso", [cap_duster] + cap_slvs + [cap_capelet] + asym_pau + [cap_baldric, cap_belt] + trophy_tags)
    items.append(t_wbcap)

    # 3C. Gloves: ASYMMETRICAL Left salvaged Stalker white-alloy forearm cannon & gauntlet + Right weathered buckskin bracer!
    glv_cap: List[Part] = []
    # Left arm (`L`): heavy Stalker white-alloy flanged forearm plate + articulated hand
    ej_l, hj_l = J("LeftForeArm"), J("LeftHand")
    l_cannon = limb_tube(f"yhr_{s}_wbcap_stalker_vam_L", None, None, 0.0165, p_vault_metal, n=22, rows=9, ease_end=0.0135, path=[ej_l + (hj_l - ej_l) * 0.14, hj_l], bvh=core.BVH_A, role="cuff", side="L")
    l_cannon.pbr = {"vault_alloy": True}
    glv_cap.append(l_cannon)
    # Sculpted white-alloy dorsal Stalker fin-flange on LeftForeArm
    p_fin0, _ = lib.anchor_on_part(l_cannon, ej_l + (hj_l - ej_l) * 0.22 + np.array([0.04, 0.02, 0.02]), sink=0.002)
    p_fin1, _ = lib.anchor_on_part(l_cannon, hj_l - (hj_l - ej_l) * 0.14 + np.array([0.04, 0.02, 0.02]), sink=0.002)
    fin_l = ribbon_strip(f"yhr_{s}_wbcap_fin_L", [p_fin0, p_fin1], [0.026, 0.016], [1.0, 0.3, 0.4], p_vault_metal, rigid_joint="LeftForeArm")
    fin_l.is_arm = True
    fin_l.pbr = {"vault_alloy": True}
    glv_cap.append(fin_l)
    # Full articulated finger gloves underneath (Left white-alloy, Right oilskin leather)
    base_fg = list(full_gloves(f"yhr_{s}_wbcap_hands", p_cap_dk, p_cap_dk, f0=0.58, ease=0.015))
    for fg_p in base_fg:
        if getattr(fg_p, "side", "") == "L":
            fg_p.paint = p_vault_metal
            fg_p.pbr = {"vault_alloy": True}
        glv_cap.append(fg_p)
    items.append(compile_piece("yuni", f"yhr_{s}_wbcap_asym_forearm", "Asymmetric Salvaged Stalker White-Alloy Forearm Plate & Hook-Blade Glove", "gloves", glv_cap))

    cap_tr, cap_bt = lib.tucked_trousers_and_boots(f"yhr_{s}_wbcap_ranger_breeches", f"yhr_{s}_wbcap_stalker_greaves", p_cap_dk, p_vault_metal, p_cap_oil, paint_cuff=p_vault_metal)
    items.append(compile_piece("yuni", f"yhr_{s}_wbcap_ranger_breeches", "Weathered Oilskin & Stalker-Knee Ranger Captain Breeches", "legs", cap_tr, legged=True))
    for btp in cap_bt:
        if "_L" in getattr(btp, "name", ""):
            btp.pbr = {"vault_alloy": True}
    items.append(compile_piece("yuni", f"yhr_{s}_wbcap_stalker_greaves", "Asymmetric Stalker-Carapace & Cleated Outback Captain Boots", "feet", cap_bt))
    items.append(compile_piece("yuni", f"yhr_{s}_wbcap_trophy_pack", "White-Blade Captain Stalker Condenser & Trophy-Scute Pack", "back",
                               lib.build_quiver_or_case_back(f"yhr_{s}_wbcap_trophy_pack", t_wbcap, p_cap_dk, p_vault_metal, p_gold_24k, fletch_paint=p_vault_glow, n_projectiles=3)))

    return items


# ===========================================================================================================
# 9. TIER PATCHES, HERO RECORDS & SELF-VERIFICATION SUITE
# ===========================================================================================================

YUNI_LEGACY_13_HOLDS: Dict[str, Dict[str, str]] = {
    # Zero borrowed Jimjam, Dilihan, Coyoteman, Caravaneer, or Geomancer props remain!
    "peasant":            {"R": "yuni_billy_tea_tin", "L": "yuni_meat_pie_floater"},
    "trade":              {"R": "yuni_stencil_brush", "L": "yuni_ranger_stencil_tally"},
    "trooper":            {"R": "yuni_lighthorse_bolt_carbine"},
    "geomancer":          {"R": "yuni_stencil_brush", "L": "yuni_convocation_slide_rule_case"},
    "noble":              {"L": "yuni_convocation_slide_rule_case"},
    "emmo":               {"R": "yuni_emmo_hyperboloid_mace"},
    "sentinel":           {"R": "msh_yuni_thermal_breach_lance", "L": "yuni_butte_riot_buckler"},
    "breacher":           {"R": "relic_ornate_assault_rifle"},
    "yuni_outback_scout": {"R": "msh_yuni_butte_compound_arbalest"},
    "yuni_tassel_heavy":  {"R": "relic_futuristic_cannon"},
    "yuni_field_medic":   {"R": "msh_stalker_salvaged_hook_blade", "L": "yuni_surgeon_antivenom_kit"},
    "yuni_comms_ranger":  {"R": "relic_futuristic_carbine"},
    "yuni_desert_elder":  {"R": "msh_stalker_salvaged_hook_blade", "L": "yuni_ranger_stencil_tally"},
}

NEW_YUNI_5_META: List[Tuple[str, float, str, Callable[[str], Dict[str, Any]]]] = [
    (
        "yun_white_blade_ranger",
        0.022000,
        "Ranger HQ White-Blade Stalker-Hunter",
        lambda s: {
            "head": f"yqf_{s}_wbr_hat", "torso": f"yqf_{s}_wbr_coat", "gloves": f"yqf_{s}_wbr_vambraces",
            "legs": f"yqf_{s}_wbr_breeches", "feet": f"yqf_{s}_wbr_greaves", "back": f"yqf_{s}_wbr_pack",
            "hold": {"R": "msh_stalker_salvaged_hook_blade", "L": "yuni_stalker_pneumatic_harpooner"},
        },
    ),
    (
        "yun_ayan_guild_syndic",
        0.022000,
        "Ayan Merchant-Guild Sahelian Boubou & Trencadis Syndic",
        lambda s: {
            "head": f"yqf_{s}_syndic_hat", "torso": f"yqf_{s}_syndic_boubou", "gloves": f"yqf_{s}_syndic_cuffs",
            "legs": f"yqf_{s}_syndic_trousers", "feet": f"yqf_{s}_syndic_boots", "back": f"yqf_{s}_syndic_case",
            "hold": {"L": "yuni_convocation_slide_rule_case"},
        },
    ),
    (
        "yun_siphon_roper",
        0.022000,
        "Pit-Head 04 Sulfur-Respirator Siphon Roper",
        lambda s: {
            "head": f"yqf_{s}_roper_hood", "torso": f"yqf_{s}_roper_apron", "gloves": f"yqf_{s}_roper_gloves",
            "legs": f"yqf_{s}_roper_pants", "feet": f"yqf_{s}_roper_boots", "back": f"yqf_{s}_roper_winchpack",
            "hold": {"L": "siphon_machine_wax_ingot"},
        },
    ),
    (
        "yun_chasm_spinner_rigger",
        0.022000,
        "Spindle-Fan Copper-Riveted Chasm Spinner-Rigger",
        lambda s: {
            "head": f"yqf_{s}_spinner_helm", "torso": f"yqf_{s}_spinner_jerkin", "gloves": f"yqf_{s}_spinner_bracers",
            "legs": f"yqf_{s}_spinner_breeches", "feet": f"yqf_{s}_spinner_boots", "back": f"yqf_{s}_spinner_cordpack",
            "hold": {"R": "msh_stalker_salvaged_hook_blade", "L": "yuni_butte_riot_buckler"},
        },
    ),
    (
        "yun_qanat_aggi_irrigant",
        0.022000,
        "AGRIC. & MECH. Reed-Brim Qanat Channel Irrigant",
        lambda s: {
            "head": f"yqf_{s}_aggi_reed_hat", "torso": f"yqf_{s}_aggi_smock", "gloves": f"yqf_{s}_aggi_wraps",
            "legs": f"yqf_{s}_aggi_trousers", "feet": f"yqf_{s}_aggi_boots", "back": f"yqf_{s}_aggi_pack",
            "hold": {"R": "yuni_billy_tea_tin", "L": "yuni_meat_pie_floater"},
        },
    ),
]

NEW_QIBLAI_4_META: List[Tuple[str, float, str, Callable[[str], Dict[str, Any]]]] = [
    (
        "qib_prismarch_councillor",
        0.020000,
        "Qiblai Mitred Eight-Spoke Prismarch Councillor",
        lambda s: {
            "head": f"qbf_{s}_councillor_mitre", "torso": f"qbf_{s}_councillor_chuba", "gloves": f"qbf_{s}_councillor_cuffs",
            "legs": f"qbf_{s}_councillor_trousers", "feet": f"qbf_{s}_councillor_lham", "back": f"qbf_{s}_councillor_cape",
            "hold": {"R": "qiblai_decree_prism_scepter", "L": "qiblai_soundgrid_prayer_scroll"},
        },
    ),
    (
        "qib_kora_pilgrim",
        0.020000,
        "Sacred-Alph Three-Circuit Wool Chuba Kora Pilgrim",
        lambda s: {
            "head": f"qbf_{s}_pilgrim_hat", "torso": f"qbf_{s}_pilgrim_chuba", "gloves": f"qbf_{s}_pilgrim_wraps",
            "legs": f"qbf_{s}_pilgrim_trousers", "feet": f"qbf_{s}_pilgrim_boots", "back": f"qbf_{s}_pilgrim_pack",
            "hold": {"R": "xan_hand_mani_wheel", "L": "qiblai_honey_milk_ampulla"},
        },
    ),
    (
        "qib_temple_mountain_warden",
        0.020000,
        "Qiblai Temple-Mountain Chahar-Aina Lay Warden",
        lambda s: {
            "head": f"qbf_{s}_warden_helm", "torso": f"qbf_{s}_warden_cuirass", "gloves": f"qbf_{s}_warden_gauntlets",
            "legs": f"qbf_{s}_warden_tassets", "feet": f"qbf_{s}_warden_greaves", "back": f"qbf_{s}_warden_cape",
            "hold": {"R": "msh_xanadu_prism_zulfiqar_glaive"},
        },
    ),
    (
        "qib_damsel_cantor",
        0.020000,
        "Sunny-Dome Turquoise-Silk & Dulcimer Damsel Cantor",
        lambda s: {
            "head": f"qbf_{s}_cantor_headdress", "torso": f"qbf_{s}_cantor_chuba", "gloves": f"qbf_{s}_cantor_wristlets",
            "legs": f"qbf_{s}_cantor_shalwar", "feet": f"qbf_{s}_cantor_slippers", "back": f"qbf_{s}_cantor_veilcape",
            "hold": {"R": "xan_santur_mallets", "L": "qiblai_damsel_hand_dulcimer"},
        },
    ),
]


def build_all_tier_patches(yuni_gid_map: Dict[str, str]) -> List[Dict[str, Any]]:
    """Construct non-destructive `tier_patches` onto `'yuni'` and `'xanadu'` respecting `merge_native_overlay.py` (`0 < sum < 0.95`)."""
    patches: List[Dict[str, Any]] = []

    # 1. Read canonical `yuni` from `godot/data/characters/peoples.json` (preserving 4 `yun_relic_*` & `yuni_hero_qiblai_legate`)
    peoples_doc = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    yuni_base = next(p for p in peoples_doc if p["id"] == "yuni")
    yuni_manifest_p = json.loads((HERE / "out" / "yuni_manifest.json").read_text(encoding="utf-8"))["people"]

    legacy_13_ids = list(YUNI_LEGACY_13_HOLDS.keys())
    raw_13_w = {tid: float(w) for tid, w in yuni_base["tiers"] if tid in YUNI_LEGACY_13_HOLDS}
    sum_13_raw = sum(raw_13_w.values())
    # Target 0.771306 for 13 upgraded tiers + 0.110000 for 5 new tiers = 0.881306;
    # plus `yuni_hero_qiblai_legate` (0.014694) = 0.896000 (< 0.95!), leaving exact 0.104000 for the 4 `yun_relic_*` tiers!
    q6 = Decimal("0.000001")
    target_13_sum = Decimal("0.771306")
    scaled_13 = [Decimal(str(raw_13_w[tid] / sum_13_raw * float(target_13_sum))).quantize(q6, rounding=ROUND_HALF_UP) for tid in legacy_13_ids]
    scaled_13[0] += (target_13_sum - sum(scaled_13))

    for idx_t, tid in enumerate(legacy_13_ids):
        m_src = copy.deepcopy(yuni_manifest_p["outfits"]["male"][tid])
        f_src = copy.deepcopy(yuni_manifest_p["outfits"]["female"][tid])
        for outf in (m_src, f_src):
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                if outf.get(sl) in yuni_gid_map:
                    outf[sl] = yuni_gid_map[outf[sl]]
            outf["hold"] = copy.deepcopy(YUNI_LEGACY_13_HOLDS[tid])
        patches.append({
            "people_id": "yuni",
            "tier_id": tid,
            "share": float(scaled_13[idx_t]),
            "label": str(yuni_base["tier_labels"][tid]),
            "male": m_src,
            "female": f_src,
        })

    for tid, sh, lbl, fn_o in NEW_YUNI_5_META:
        patches.append({
            "people_id": "yuni",
            "tier_id": tid,
            "share": sh,
            "label": lbl,
            "male": fn_o("m"),
            "female": fn_o("f"),
        })

    # 2. Patch the 4 remaining legacy slots on `xanadu` (`monk_beacon`, `monk_iridescent`, `monk_white_lily`, `vizier`)
    xan_src = json.loads((HERE / "out" / "xanadu_arms_fits_manifest.json").read_text(encoding="utf-8"))["people"]
    xan_weights = {tid: float(w) for tid, w in xan_src["tiers"]}
    xan_legs_map = {
        "monk_beacon":     "beacon_trousers",
        "monk_iridescent": "iridescent_trousers",
        "monk_white_lily": "lily_trousers",
        "vizier":          "vizier_trousers",
    }
    for tid, leg_suf in xan_legs_map.items():
        m_x = copy.deepcopy(xan_src["outfits"]["male"][tid])
        f_x = copy.deepcopy(xan_src["outfits"]["female"][tid])
        m_x["legs"] = f"qbf_m_{leg_suf}"
        f_x["legs"] = f"qbf_f_{leg_suf}"
        patches.append({
            "people_id": "xanadu",
            "tier_id": tid,
            "share": xan_weights[tid],
            "label": str(xan_src["tier_labels"][tid]),
            "male": m_x,
            "female": f_x,
        })

    # 3. Add 4 new Qiblai Holy City tiers onto `xanadu`
    for tid, sh, lbl, fn_q in NEW_QIBLAI_4_META:
        patches.append({
            "people_id": "xanadu",
            "tier_id": tid,
            "share": sh,
            "label": lbl,
            "male": fn_q("m"),
            "female": fn_q("f"),
        })

    # 4. Add 3 Named Heroes / Recruitable PC (`share: 0.0` strictly LAST!)
    def _emmo_hero(s: str) -> Dict[str, Any]:
        return {
            "head": f"yhr_{s}_emmo_hyperboloid_diadem",
            "torso": f"yhr_{s}_emmo_trencadis_cope",
            "gloves": f"yhr_{s}_emmo_vault_cuffs",
            "legs": f"yhr_{s}_emmo_convocation_trousers",
            "feet": f"yhr_{s}_emmo_mosaic_shoes",
            "back": f"yhr_{s}_emmo_chancellor_cape",
            "hold": {"R": "yuni_emmo_hyperboloid_mace"},
            "char_type": "important_npc",
            "type": "important_npc",
            "role": "important_npc",
            "ancestry": {"african": 0.45, "caucasian": 0.45, "asian": 0.10},
            "skin": ["#9e6a46"],
            "hair_colors": ["#d8d4cc"],
            "eye_colors": ["#4c6882"],
            "morph": {"age": 0.64, "weight": 0.14, "muscle": 0.25, "proportion": 0.54},
        }

    def _prismarch_hero(s: str) -> Dict[str, Any]:
        return {
            "head": f"yhr_{s}_prismarch_sunny_crown",
            "torso": f"yhr_{s}_prismarch_eight_hue_khalat",
            "gloves": f"yhr_{s}_prismarch_decree_cuffs",
            "legs": f"yhr_{s}_prismarch_silk_trousers",
            "feet": f"yhr_{s}_prismarch_gilt_lham",
            "back": f"yhr_{s}_prismarch_prismatic_mantle",
            "hold": {"R": "qiblai_decree_prism_scepter"},
            "char_type": "important_npc",
            "type": "important_npc",
            "role": "important_npc",
            "ancestry": {"asian": 0.72, "caucasian": 0.22, "african": 0.06},
            "skin": ["#d2a682"],
            "hair_colors": ["#241d18"],
            "eye_colors": ["#3c2a1e"],
            "morph": {"age": 0.56, "weight": 0.05, "muscle": 0.28, "proportion": 0.52},
        }

    def _wbcap_pc(s: str) -> Dict[str, Any]:
        return {
            "head": f"yhr_{s}_wbcap_slouch_hat",
            "torso": f"yhr_{s}_wbcap_stalker_duster",
            "gloves": f"yhr_{s}_wbcap_asym_forearm",
            "legs": f"yhr_{s}_wbcap_ranger_breeches",
            "feet": f"yhr_{s}_wbcap_stalker_greaves",
            "back": f"yhr_{s}_wbcap_trophy_pack",
            "hold": {"R": "msh_stalker_salvaged_hook_blade", "L": "yuni_stalker_pneumatic_harpooner"},
            "char_type": "pc",
            "type": "pc",
            "role": "pc",
            "ancestry": {"african": 0.38, "caucasian": 0.52, "asian": 0.10},
            "skin": ["#b58058"],
            "hair_colors": ["#3a281a"],
            "eye_colors": ["#5a7a6a"],
            "morph": {"muscle": 0.72, "weight": 0.44, "proportion": 0.56, "age": 0.34},
        }

    patches.extend([
        {
            "people_id": "yuni",
            "tier_id": "hero_high_emmo_of_yuni",
            "share": 0.0,
            "label": "The High Emmo of Yuni · Chancellor of the Grand Vault",
            "male": _emmo_hero("m"),
            "female": _emmo_hero("f"),
        },
        {
            "people_id": "xanadu",
            "tier_id": "hero_arch_prismarch_of_qiblai",
            "share": 0.0,
            "label": "The Arch-Prismarch of Qiblai · Speaker of the Eight Spokes",
            "male": _prismarch_hero("m"),
            "female": _prismarch_hero("f"),
        },
        {
            "people_id": "yuni",
            "tier_id": "pc_yuni_white_blade_captain",
            "share": 0.0,
            "label": "White-Blade Ranger Captain · Stalker-Hunter (PC)",
            "male": _wbcap_pc("m"),
            "female": _wbcap_pc("f"),
        },
    ])
    return patches


def verify_all_outputs(
    props_list: Sequence[Dict[str, Any]],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    xe_people: Dict[str, Any],
    tier_patches: Sequence[Dict[str, Any]],
) -> None:
    """Comprehensive verification of bounds, sizes, M/F parity, prop references, and `merge_native_overlay.py` math."""
    expected_prop_spans = {
        "yuni_emmo_hyperboloid_mace": (1, 0.88),
        "yuni_convocation_slide_rule_case": (1, 0.38),
        "yuni_lighthorse_bolt_carbine": (2, 1.06),
        "yuni_stalker_pneumatic_harpooner": (2, 1.18),
        "yuni_butte_riot_buckler": (1, 0.56),
        "yuni_stencil_brush": (1, 0.24),
        "yuni_meat_pie_floater": (2, 0.16),
        "yuni_surgeon_antivenom_kit": (1, 0.28),
        "qiblai_decree_prism_scepter": (1, 1.12),
        "qiblai_honey_milk_ampulla": (1, 0.22),
        "qiblai_soundgrid_prayer_scroll": (1, 0.34),
        "qiblai_damsel_hand_dulcimer": (1, 0.46),
    }
    assert len(props_list) == 12, f"Expected 12 props, got {len(props_list)}"
    for p_rec in props_list:
        pid = p_rec["id"]
        gp = GODOT_CHAR_DIR / p_rec["glb"]
        assert gp.exists() and gp.stat().st_size > 4096, f"Missing/empty prop GLB: {gp}"
        j, _ = glbio.read_glb(gp.read_bytes())
        mins, maxs = [], []
        for m_obj in j["meshes"]:
            if m_obj.get("name") in ("Tassel_0", "Tassel_0_tip"):
                continue
            acc = j["accessors"][m_obj["primitives"][0]["attributes"]["POSITION"]]
            mins.append(acc["min"])
            maxs.append(acc["max"])
        b_min = np.min(np.array(mins), axis=0)
        b_max = np.max(np.array(maxs), axis=0)
        ax_i, tgt_m = expected_prop_spans[pid]
        span = float(b_max[ax_i] - b_min[ax_i])
        assert abs(span - tgt_m) <= 0.035, f"Prop {pid} axis-{ax_i} span={span:.3f}m != target {tgt_m:.3f}m"

    assert len(male_items) == len(female_items), f"M/F item count mismatch: {len(male_items)} vs {len(female_items)}"
    m_map = {it["id"]: it["slot"] for it in male_items}
    f_map = {it["id"]: it["slot"] for it in female_items}
    for it in list(male_items) + list(female_items):
        assert it["id"].startswith(("yqf_", "qbf_", "yhr_")), f"Forbidden GID prefix: {it['id']}"
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.exists() and gsh.exists(), f"Missing GLB or gshapes for {it['id']}"

    # Include existing native items & props for reference checks
    for mp in (HERE / "out").glob("*_manifest.json"):
        if mp.name == "z_yuni_qiblai_full_manifest.json":
            continue
        d = json.loads(mp.read_text(encoding="utf-8"))
        for it in d.get("male_items", []):
            m_map.setdefault(it["id"], it["slot"])
        for it in d.get("female_items", []):
            f_map.setdefault(it["id"], it["slot"])

    props_all = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    for p in props_list:
        props_all[p["id"]] = p

    forbidden_yuni_prefixes = ("jj_", "dil_", "msh_coyoteman_", "car_", "geo_")
    yuni_pos_sum = sum(float(tp["share"]) for tp in tier_patches if tp["people_id"] == "yuni" and float(tp["share"]) > 0)
    xan_pos_sum = sum(float(tp["share"]) for tp in tier_patches if tp["people_id"] == "xanadu" and float(tp["share"]) > 0)
    assert 0.0 < yuni_pos_sum + 0.014694 < 0.95, f"Yuni positive tier_patches sum {yuni_pos_sum + 0.014694} violates < 0.95!"
    assert 0.0 < xan_pos_sum < 0.95, f"Xanadu positive tier_patches sum {xan_pos_sum} violates < 0.95!"

    for tp in tier_patches:
        for sk, smap in (("male", m_map), ("female", f_map)):
            outf = tp[sk]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                if gid:
                    assert gid in smap and smap[gid] == sl, f"Patch {tp['tier_id']}.{sk}.{sl} missing native GID '{gid}'"
            for hk, pid in (outf.get("hold") or {}).items():
                assert pid in props_all, f"Patch {tp['tier_id']}.{sk}.hold.{hk} missing prop '{pid}'"
                if tp["people_id"] == "yuni":
                    assert not pid.startswith(forbidden_yuni_prefixes), f"Borrowed prop '{pid}' found on Yuni tier '{tp['tier_id']}'!"

    for sk, smap in (("male", m_map), ("female", f_map)):
        for tid, outf in xe_people["outfits"][sk].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                if gid:
                    assert gid in smap and smap[gid] == sl, f"xanadu_expats.{sk}.{tid}.{sl} missing native GID '{gid}'"


# ===========================================================================================================
# 10. MAIN COMPILER ENTRYPOINT
# ===========================================================================================================

def _run_worker_shard(worker_id: str, out_json: Path) -> None:
    """Execute one disjoint compilation shard across 8 balanced parallel workers."""
    with lib.cultural_motif_scope(YQ_HEX, YQ_PATTERNS, custom_fn=custom_yq_motif), yuni_qiblai_pbr_hook():
        if worker_id == "new_yuni_m":
            set_body("mpfb_male")
            payload: Dict[str, Any] = {"items": build_new_yuni_5_tiers_for_sex("m")}
        elif worker_id == "new_yuni_f":
            set_body("mpfb_female")
            payload = {"items": build_new_yuni_5_tiers_for_sex("f")}
        elif worker_id == "new_qib_m":
            set_body("mpfb_male")
            payload = {"items": build_qiblai_and_xanadu_patches_for_sex("m") + build_3_heroes_for_sex("m")}
        elif worker_id == "new_qib_f":
            set_body("mpfb_female")
            payload = {"items": build_qiblai_and_xanadu_patches_for_sex("f") + build_3_heroes_for_sex("f")}
        elif worker_id == "yuni_leg_m":
            ym, _, gmap = compile_upgraded_yuni_13_legacy_tiers(only_sex="m")
            payload = {"items": ym, "gid_map": gmap}
        elif worker_id == "yuni_leg_f":
            _, yf, gmap = compile_upgraded_yuni_13_legacy_tiers(only_sex="f")
            payload = {"items": yf, "gid_map": gmap}
        elif worker_id == "xexp_m":
            xm, _, xe_p = compile_xanadu_expats_10_tiers(only_sex="m")
            payload = {"items": xm, "xe_people": xe_p}
        elif worker_id == "xexp_f":
            _, xf, xe_p = compile_xanadu_expats_10_tiers(only_sex="f")
            payload = {"items": xf, "xe_people": xe_p}
        else:
            raise ValueError(f"Unknown worker shard: {worker_id}")
    out_json.write_text(json.dumps(payload), encoding="utf-8")


def main() -> None:
    if "--worker" in sys.argv:
        wi = sys.argv.index("--worker")
        _run_worker_shard(sys.argv[wi + 1], Path(sys.argv[wi + 2]))
        return

    t0 = time.perf_counter()
    smoke_only = "--smoke-props" in sys.argv
    smoke_heroes = "--smoke-heroes" in sys.argv

    with lib.cultural_motif_scope(YQ_HEX, YQ_PATTERNS, custom_fn=custom_yq_motif), yuni_qiblai_pbr_hook():
        if smoke_heroes:
            print(">>> [SMOKE-HEROES] Testing Qiblai + 3 Heroes (M & F)...")
            set_body("mpfb_male")
            hm = build_qiblai_and_xanadu_patches_for_sex("m") + build_3_heroes_for_sex("m")
            set_body("mpfb_female")
            hf = build_qiblai_and_xanadu_patches_for_sex("f") + build_3_heroes_for_sex("f")
            szs = [(GODOT_CHAR_DIR / it["glb"]).stat().st_size / 1024.0 for it in (hm + hf)]
            print(f"[SMOKE-HEROES OK] Built {len(hm)}M + {len(hf)}F pieces, avg={sum(szs)/len(szs):.1f} KB in {time.perf_counter() - t0:.2f}s")
            return

        print(">>> [1/3] Building 12 Godot-Native 1K PBR Hand Props (8 Yuni + 4 Qiblai)...")
        props_list = build_all_12_props()
        if smoke_only:
            print(f"[SMOKE OK] Built {len(props_list)} props in {time.perf_counter() - t0:.2f}s")
            return

    worker_names = ("new_yuni_m", "new_yuni_f", "new_qib_m", "new_qib_f", "yuni_leg_m", "yuni_leg_f", "xexp_m", "xexp_f")
    print(f">>> [2/3] Compiling 374 M+F 1K PBR Garments across {len(worker_names)} parallel worker processes...")
    extra_flags = ["--rebuild"] if "--rebuild" in sys.argv else []
    with tempfile.TemporaryDirectory(prefix="krator_yq_shards_") as tmp_d:
        tmp_dir = Path(tmp_d)
        procs: Dict[str, Tuple[subprocess.Popen, Path, Path]] = {}
        for wn in worker_names:
            out_j = tmp_dir / f"{wn}.json"
            log_f = tmp_dir / f"{wn}.log"
            fh = open(log_f, "w", encoding="utf-8")
            p = subprocess.Popen(
                [sys.executable, "-u", str(Path(__file__).resolve()), "--worker", wn, str(out_j)] + extra_flags,
                cwd=str(REPO_ROOT),
                stdout=fh,
                stderr=subprocess.STDOUT,
            )
            procs[wn] = (p, out_j, log_f)
            fh.close()

        results: Dict[str, Dict[str, Any]] = {}
        failed_msgs: List[str] = []
        for wn, (p, out_j, log_f) in procs.items():
            rc = p.wait()
            log_txt = log_f.read_text(encoding="utf-8", errors="replace")
            if rc != 0 or not out_j.exists():
                failed_msgs.append(f"=== WORKER {wn} FAILED (rc={rc}) ===\n{log_txt[-4000:]}")
            else:
                res_d = json.loads(out_j.read_text(encoding="utf-8"))
                results[wn] = res_d
                print(f"  [WORKER DONE] {wn}: {len(res_d['items'])} garments compiled cleanly.")

        if failed_msgs:
            raise RuntimeError("\n".join(failed_msgs))

    print(">>> [3/3] Verifying bounds, M/F parity, prop bindings, and writing z_yuni_qiblai_full_manifest.json...")
    yuni_leg_m = results["yuni_leg_m"]["items"]
    yuni_leg_f = results["yuni_leg_f"]["items"]
    yuni_gid_map = dict(results["yuni_leg_m"]["gid_map"])
    yuni_gid_map.update(results["yuni_leg_f"]["gid_map"])
    xexp_m = results["xexp_m"]["items"]
    xexp_f = results["xexp_f"]["items"]
    xe_people = results["xexp_m"]["xe_people"]
    new_m = results["new_yuni_m"]["items"] + results["new_qib_m"]["items"]
    new_f = results["new_yuni_f"]["items"] + results["new_qib_f"]["items"]

    male_items = yuni_leg_m + xexp_m + new_m
    female_items = yuni_leg_f + xexp_f + new_f
    tier_patches = build_all_tier_patches(yuni_gid_map)

    verify_all_outputs(props_list, male_items, female_items, xe_people, tier_patches)

    out_manifest = gnat.write_culture_manifest(
        culture_id="xanadu_expats",
        people_entry=xe_people,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_yuni_qiblai_full",
        tier_patches=tier_patches,
    )
    manifest_doc = json.loads(out_manifest.read_text(encoding="utf-8"))
    assert float(manifest_doc["avg_garment_kb"]) < 350.0, (
        f"Average garment size {manifest_doc['avg_garment_kb']} KB >= 350 KB!"
    )
    print(
        f"[ALL CHECKS PASSED] avg_garment_kb={manifest_doc['avg_garment_kb']} KB (< 350 KB), "
        f"tier_patches={len(tier_patches)}, props={len(props_list)}, people='xanadu_expats'"
    )


if __name__ == "__main__":
    main()
