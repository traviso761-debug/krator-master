#!/usr/bin/env python3
"""Longsong Monastery Batch 3 (§3 & §2 Ritual Props) — Godot-Native 1K PBR Builder
(`godot/tools/godot_native_garments/longsong_monastery_native.py`).

Strictly isolated compilation (`lsg_*` prefix ONLY; does NOT run `merge_native_overlay.py`, does NOT touch
`gmn_*`/`ghr_*` or `core/charactermodels/`):
  1. `godot/data/oidong/tex/cham_mask_atlas_{albedo,orm,normal}.png` (`2048x2048` carved-wood & gilt-lacquer
     crackle-varnish Cham Mask Paint Atlas: roughness `0.24–0.58`, `0.92` gold leaf in ORM.b)
  2. 8 Masked Cataclysm Cham Dancer Sets (`cham_01_sky_watcher` .. `cham_08_chronicler_of_vows`) + upgraded
     default `"cham"` tier (full 6-slot 1K PBR, `100%` M/F parity via `tier_patches` onto `"historians"`)
  3. 6 Ritual Cham & Chrono Hand Props (`lsg_cham_dorje_vajra`, `lsg_cham_damaru_drum`, `lsg_cham_phurba_dagger`,
     `lsg_cham_dungchen_horn`, `lsg_cham_rolmo_cymbals`, `lsg_mini_procrastinator_pack`)
  4. Monastery Specialist, Baseline Crowd, Xanadu & Shingkha Geomancer Fits (`100%` M/F parity, `< 350 KB` avg):
       - `historians`: `order_clockwork_watchmaker`, `ops_radio_archivist`, upgraded `keeper`, `warden`,
         `monk`, `novice`, `elder`, `printer_artisan`, `abbot_chronicler`
       - `xanadu`: `rare_deviser_theodiga`, `pilgrim_festival_longsong`, `qiblai_prismatic_delegate`
       - `geomancers`: `shingkha_lodge_geomancer` (`100%` zero ferrous iron)
  5. 7 Extraplanar Sealed Entity Presets (`ls_001_chronophage` .. `ls_007_rift_hound`, `share: 0.0` onto `"extraplanar"`)
  6. Isolated manifest `godot/tools/godot_native_garments/out/z_longsong_monastery_manifest.json`
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
import copy
from decimal import Decimal, ROUND_HALF_UP
import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OIDONG_TEX_DIR = GODOT_DIR / "data" / "oidong" / "tex"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import limb_tube, full_gloves  # noqa: E402
from garments.types.headgear import (  # noqa: E402
    head_landmarks_exact,
    hood,
    hood_throat,
    crown_band,
    brim,
    tower_hat,
    conical_hat,
    horn,
)
from garments.types.accoutrements import blob, rosette  # noqa: E402


# ===========================================================================================================
# 1. PALETTE & REAL ON-DISK CULTURAL PATTERN BINDINGS (PURE XANADUI / LONGSONG 8-SPOKE ICONOGRAPHY)
# ===========================================================================================================

LSG_HEX: Dict[str, str] = {
    # Monastic Saffron, Maroon, Vermilion, Lapis & Gilt
    "lsg_saffron":        "#de8418",
    "lsg_saffron_hi":     "#f2a92c",
    "lsg_saffron_char":   "#7d4114",
    "lsg_ochre_warm":     "#c9882b",
    "lsg_maroon":         "#6e1720",
    "lsg_maroon_deep":    "#420c13",
    "lsg_crimson":        "#9c1924",
    "lsg_vermilion":      "#cf291d",
    "lsg_burgundy":       "#4f1424",
    "lsg_charcoal":       "#232429",
    "lsg_obsidian":       "#121318",
    "lsg_void_indigo":    "#14162e",
    "lsg_lapis":          "#1a3c8a",
    "lsg_azure":          "#1e64ab",
    "lsg_cobalt":         "#1b4e9c",
    "lsg_turquoise":      "#1f8f8d",
    "lsg_viridian":       "#1f7850",
    "lsg_violet_storm":   "#59267d",
    "lsg_ivory":          "#ebe4d4",
    "lsg_bone_white":     "#dfd7c5",
    "lsg_volcanic_ash":   "#565350",
    "lsg_ember_glow":     "#eb5a1c",
    # Metals, Woods, Leathers, Rattan & Optics
    "lsg_gold_leaf":      "#dfb448",
    "lsg_gold_pale":      "#f0cf78",
    "lsg_brass":          "#c99a3a",
    "lsg_bronze":         "#9e6c34",
    "lsg_copper":         "#b85d35",
    "lsg_silver_paktong": "#cfd6de",
    "lsg_blued_iron":     "#283242",
    "lsg_oiled_leather":  "#4a2f1d",
    "lsg_dark_leather":   "#2b1b12",
    "lsg_yak_wool":       "#574636",
    "lsg_rattan_reed":    "#bfa673",
    "lsg_sandalwood":     "#8c5c38",
    "lsg_bakelite":       "#1c1716",
    "lsg_ink_stain":      "#171924",
    "lsg_cyan_phial":     "#2be4f0",
    "lsg_amber_phial":    "#f5a623",
    "lsg_smoked_lens":    "#242b33",
    "lsg_nephrite":       "#215c39",
}

LSG_PATTERNS: Dict[str, str] = {
    "lsg_bone_cham":     "historians/bone-apron-cham",
    "lsg_labyrinth":     "historians/labyrinth-panel",
    "lsg_mandala":       "historians/longsong-mandala-brocade",
    "lsg_procrast":      "historians/procrastinator-bronze-etched",
    "lsg_kesa":          "historians/saffron-kesa-patchwork",
    "lsg_glyph_band":    "order/glyph-band",
    "lsg_mural_cat":     "order/mural-cataclysm",
    "lsg_prayer_wheel":  "order/prayer-wheel",
    "lsg_thangka":       "order/thangka-register",
    "lsg_order_mosaic":  "order/mosaic-band",
    "lsg_eight_spoke":   "xanadu/prismarchy-eight-spoke",
    "lsg_wheel_broc":    "xanadu/khalat-wheel-brocade",
    "lsg_pangden":       "xanadu/cholet-pangden-stripe",
    "lsg_xan_mosaic":    "xanadu/xanadu-mosaic-brocade",
    "lsg_sun_emblem":    "xanadu/sun-emblem",
    "lsg_gilt_ceil":     "xanadu/mughal-gilt-ceiling",
    "lsg_op_arcs":       "xanadu/op-art-arcs",
    "lsg_zellige":       "xanadu/zellige-star",
    "lsg_geo_strata":    "geomancers/circuit-strata-trim",
    "lsg_trencadis":     "yuni/trencadis-academic-mosaic",
}


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# ===========================================================================================================
# 2. 2048x2048 CHAM MASK PAINT ATLAS (`godot/data/oidong/tex/cham_mask_atlas_{albedo,orm,normal}.png`)
# ===========================================================================================================

CHAM_ATLAS_ROLES: List[Tuple[str, Dict[str, Any]]] = [
    ("cham_01_sky_watcher", {
        "bg_l": "#1a3c8a", "bg_r": "#1a3c8a", "cheek": "#234fa8", "gold": "#e6bc50",
        "accent": "#f5c842", "eyes": 2, "wrath": 0.25, "wheel_brow": True, "sun_rays": True,
    }),
    ("cham_02_shatterer", {
        "bg_l": "#14131a", "bg_r": "#c92418", "cheek": "#8f1612", "gold": "#dfb448",
        "accent": "#ebe4d4", "eyes": 3, "wrath": 1.00, "split_face": True, "fangs": True,
    }),
    ("cham_03_lesser_throne_herald", {
        "bg_l": "#dfd7c5", "bg_r": "#dfd7c5", "cheek": "#59544f", "gold": "#d99b38",
        "accent": "#eb5a1c", "eyes": 3, "wrath": 0.72, "ash_crown": True,
    }),
    ("cham_04_rift_beast_horn", {
        "bg_l": "#7a111d", "bg_r": "#18142b", "cheek": "#a61c28", "gold": "#b57c38",
        "accent": "#cf291d", "eyes": 2, "wrath": 0.95, "fangs": True, "beast_scales": True,
    }),
    ("cham_05_rift_beast_fang", {
        "bg_l": "#174b87", "bg_r": "#121526", "cheek": "#1f75a8", "gold": "#c9a648",
        "accent": "#2be4f0", "eyes": 5, "wrath": 0.92, "fangs": True, "vortex": True,
    }),
    ("cham_06_chrono_binder_east", {
        "bg_l": "#de8418", "bg_r": "#de8418", "cheek": "#b85c14", "gold": "#e8c054",
        "accent": "#6e1720", "eyes": 2, "wrath": 0.45, "wheel_brow": True,
    }),
    ("cham_07_chrono_binder_west", {
        "bg_l": "#5e121c", "bg_r": "#5e121c", "cheek": "#871c28", "gold": "#cfd6de",
        "accent": "#c99a3a", "eyes": 2, "wrath": 0.48, "wheel_brow": True,
    }),
    ("cham_08_chronicler_of_vows", {
        "bg_l": "#ebe4d4", "bg_r": "#ebe4d4", "cheek": "#e69c3a", "gold": "#e8c258",
        "accent": "#de8418", "eyes": 2, "wrath": 0.0, "serene": True, "wheel_brow": True,
    }),
    ("cham_00_courtyard", {
        "bg_l": "#9c1924", "bg_r": "#9c1924", "cheek": "#cf291d", "gold": "#dfb448",
        "accent": "#1a3c8a", "eyes": 3, "wrath": 0.80, "fangs": True, "wheel_brow": True,
    }),
]

_CHAM_CELL_CACHE: Dict[str, Dict[str, np.ndarray]] = {}


def _synthesize_cham_cell(spec: Dict[str, Any], sz: int, pat_thangka: Optional[Dict[str, np.ndarray]]) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Synthesize a single `sz x sz` carved-wood, crackle-varnish (`rough 0.24-0.58`) & `0.92` gold-leaf Cham mask cell.
    Returns `(alb_lin, ao, rgh, met, hgt)`.
    """
    v = np.linspace(0.0, 1.0, sz, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, sz, dtype=np.float32)[None, :]
    # Wrap-safe symmetric face coordinates (`1.0 - u` = `u` for symmetric Xanadui/8-spoke iconography; split_face honors L/R)
    u_flip = 1.0 - u
    dx = (u_flip - 0.5) * 2.0
    ax = np.abs(dx)

    c_l = _lin(spec["bg_l"])
    c_r = _lin(spec["bg_r"])
    c_chk = _lin(spec["cheek"])
    c_gld = _lin(spec["gold"])
    c_acc = _lin(spec["accent"])
    c_blk = _lin("#0d0b0e")
    c_wht = _lin("#f2ece0")

    # 1. Carved Himalayan wood-chisel grain + aged lacquer craquelure network (`rough 0.24-0.58`)
    grain = 0.5 + 0.5 * np.sin(v * 92.0 + 3.2 * np.sin(u * 19.0) + 1.4 * np.cos(v * 27.0))
    c1 = np.abs(np.sin(u * 37.0 + 2.4 * np.cos(v * 31.0) + 1.1 * np.sin((u + v) * 53.0)))
    c2 = np.abs(np.cos(v * 41.0 - 2.1 * np.sin(u * 29.0) + 1.3 * np.cos((u - v) * 47.0)))
    crack_line = np.maximum(np.exp(-((c1 / 0.055) ** 2.0)), np.exp(-((c2 / 0.052) ** 2.0)))

    # Base lacquer pigment (split obsidian/vermilion on Shatterer, smooth blend otherwise)
    if spec.get("split_face"):
        side_t = np.clip((dx + 0.03 * np.sin(v * 18.0)) * 18.0 + 0.5, 0.0, 1.0)[..., None]
        alb = c_l[None, None, :] * (1.0 - side_t) + c_r[None, None, :] * side_t
    else:
        alb = c_l[None, None, :] * np.ones((sz, sz, 1), dtype=np.float32)

    # Subtle thangka brushwork undertone
    if pat_thangka is not None:
        pt_alb = gnat._tile_sample_2d(pat_thangka["albedo_lin"], sz, sz, 1.0, 1.0)
        alb = np.clip(alb * 0.84 + pt_alb * 0.16, 0.0, 1.0)

    # Cheekbone & nose-bridge polychrome contour shading
    cheek_m = np.exp(-(((ax - 0.42) / 0.18) ** 2 + ((v - 0.56) / 0.14) ** 2))
    alb = alb * (1.0 - 0.48 * cheek_m[..., None]) + c_chk[None, None, :] * (0.48 * cheek_m[..., None])

    if spec.get("beast_scales"):
        sc = 0.5 + 0.5 * np.cos(ax * 36.0) * np.cos(v * 38.0)
        alb = alb * (0.78 + 0.34 * sc[..., None])
    if spec.get("vortex"):
        rr_v = np.hypot(dx, (v - 0.52) * 2.0)
        ang_v = np.arctan2((v - 0.52) * 2.0, dx)
        swirl = 0.5 + 0.5 * np.sin(6.0 * ang_v + 16.0 * rr_v)
        alb = alb * (0.76 + 0.36 * swirl[..., None])

    # Darkened wood primer peeking inside fine craquelure fissures
    alb = alb * (1.0 - 0.42 * crack_line[..., None]) + c_blk[None, None, :] * (0.42 * crack_line[..., None])

    # Lacquer roughness: glossy `0.25-0.34` intact varnish islands -> `0.50-0.58` inside aged crackle network & carved grooves!
    rgh = (0.26 + 0.08 * grain + 0.28 * crack_line).astype(np.float32)
    if spec.get("ash_crown"):
        ash_zone = np.clip((0.30 - v) / 0.14, 0.0, 1.0)
        alb = alb * (1.0 - 0.65 * ash_zone[..., None]) + _lin("#4a4643")[None, None, :] * (0.65 * ash_zone[..., None])
        rgh = np.clip(rgh + 0.20 * ash_zone, 0.24, 0.58)
    rgh = np.clip(rgh, 0.24, 0.58)
    met = np.zeros((sz, sz), dtype=np.float32)
    hgt = (0.42 + 0.10 * grain - 0.24 * crack_line + 0.16 * cheek_m).astype(np.float32)
    ao = (0.96 - 0.30 * crack_line).astype(np.float32)

    # 2. Eyes (2, 3, or 5 multi-eyed effigy) + Gilt Eye-Rims & Flame Eyebrows
    eye_centers: List[Tuple[float, float, float]] = [(-0.34, 0.41, 0.125), (0.34, 0.41, 0.125)]
    if int(spec.get("eyes", 2)) >= 3:
        eye_centers.append((0.0, 0.25, 0.098))
    if int(spec.get("eyes", 2)) >= 5:
        eye_centers.extend([(-0.56, 0.31, 0.082), (0.56, 0.31, 0.082)])

    gold_mask = np.zeros((sz, sz), dtype=np.float32)
    for ex, ey, er in eye_centers:
        de = np.hypot((dx - ex) * (0.85 if er > 0.10 else 1.15), (v - ey) * 2.1)
        sclera = np.clip((er - de) / 0.018, 0.0, 1.0)
        iris = np.clip((er * 0.56 - de) / 0.015, 0.0, 1.0)
        pupil = np.clip((er * 0.28 - de) / 0.012, 0.0, 1.0)
        rim_g = np.exp(-(((de - er * 1.08) / 0.022) ** 2.0))
        alb = alb * (1.0 - sclera[..., None]) + c_wht[None, None, :] * sclera[..., None]
        alb = alb * (1.0 - iris[..., None]) + c_acc[None, None, :] * iris[..., None]
        alb = alb * (1.0 - pupil[..., None]) + c_blk[None, None, :] * pupil[..., None]
        rgh = np.where(sclera > 0.3, 0.24, rgh)
        ao = np.minimum(ao, 1.0 - 0.35 * np.exp(-(((de - er * 0.92) / 0.025) ** 2.0)))
        hgt = hgt - 0.18 * sclera + 0.14 * iris
        gold_mask = np.maximum(gold_mask, rim_g)

    # Sweeping flame eyebrows & nose-bridge scroll volutes
    wrath = float(spec.get("wrath", 0.6))
    brow_y = 0.33 - 0.05 * wrath * np.cos(ax * 3.8) + 0.025 * np.sin(ax * 16.0)
    brow_m = np.exp(-(((v - brow_y) / (0.026 + 0.012 * wrath)) ** 2.0)) * np.clip((0.78 - ax) / 0.12, 0.0, 1.0)
    gold_mask = np.maximum(gold_mask, brow_m)

    # 3. Pure Xanadui 8-Spoke Dharma/Procrastinator Wheel or Sun Emblem on Forehead/Diadem
    if spec.get("wheel_brow") or spec.get("sun_rays"):
        rx_w, ry_w = dx, (v - 0.15) * 2.0
        rw = np.hypot(rx_w, ry_w)
        ang_w = np.arctan2(ry_w, rx_w)
        n_sp = 12.0 if spec.get("sun_rays") else 8.0
        ring_w = np.exp(-(((rw - 0.16) / 0.020) ** 2.0)) + np.exp(-(((rw - 0.05) / 0.018) ** 2.0))
        spokes_w = np.exp(-((np.abs(np.sin(n_sp * 0.5 * ang_w)) * rw / 0.016) ** 2.0)) * ((rw >= 0.04) & (rw <= 0.22)).astype(np.float32)
        gold_mask = np.maximum(gold_mask, np.clip(ring_w + spokes_w, 0.0, 1.0))

    # Diadem top border & cheek *makara* filigree curls
    diadem = np.exp(-(((v - 0.06) / 0.024) ** 2.0)) + 0.85 * np.exp(-(((v - 0.94) / 0.022) ** 2.0))
    cheek_scroll = np.exp(-((np.abs(np.hypot(ax - 0.44, (v - 0.58) * 1.6) - 0.11) / 0.018) ** 2.0))
    nose_ridge = np.exp(-((ax / 0.045) ** 2.0)) * np.exp(-(((v - 0.52) / 0.12) ** 2.0)) * 0.65
    gold_mask = np.clip(np.maximum(gold_mask, np.maximum(diadem, np.maximum(cheek_scroll, nose_ridge))), 0.0, 1.0)

    # 4. Carved Mouth: Wrathful Fang Snarl vs Serene Bodhisattva Smile
    if spec.get("serene"):
        m_y = 0.75 - 0.032 * (dx ** 2)
        lips = np.exp(-(((v - m_y) / 0.022) ** 2.0)) * np.clip((0.28 - ax) / 0.08, 0.0, 1.0)
        alb = alb * (1.0 - 0.75 * lips[..., None]) + _lin("#b8332a")[None, None, :] * (0.75 * lips[..., None])
        hgt += 0.16 * lips
    else:
        m_open = (np.abs(v - (0.76 + 0.03 * np.cos(dx * 4.0))) < (0.065 * np.clip(1.0 - (ax / 0.48) ** 2, 0.0, 1.0))).astype(np.float32)
        lip_rim = np.exp(-(((np.abs(v - (0.76 + 0.03 * np.cos(dx * 4.0))) - 0.066 * np.clip(1.0 - (ax / 0.48) ** 2, 0.0, 1.0)) / 0.018) ** 2.0)) * (ax < 0.52)
        alb = alb * (1.0 - m_open[..., None]) + c_blk[None, None, :] * m_open[..., None]
        ao = np.minimum(ao, 1.0 - 0.55 * m_open)
        hgt -= 0.28 * m_open
        gold_mask = np.maximum(gold_mask, lip_rim.astype(np.float32) * 0.85)
        if spec.get("fangs"):
            fang_tooth = (m_open > 0.5) & ((np.cos(dx * 28.0) > 0.35) | ((np.abs(ax - 0.30) < 0.048) & (v < 0.80)))
            f_m = fang_tooth.astype(np.float32)
            alb = alb * (1.0 - f_m[..., None]) + c_wht[None, None, :] * f_m[..., None]
            rgh = np.where(fang_tooth, 0.28, rgh)
            hgt += 0.26 * f_m

    # 5. Apply `0.92` Gold-Leaf / Silver-Brass Metallic Inlay in ORM (`B = 0.92`, `G = 0.24`)
    g_m = np.clip((gold_mask - 0.28) / 0.32, 0.0, 1.0)
    alb = alb * (1.0 - g_m[..., None]) + c_gld[None, None, :] * (0.90 + 0.18 * grain[..., None]) * g_m[..., None]
    met = np.clip(g_m * 0.92, 0.0, 0.92).astype(np.float32)
    rgh = np.clip(rgh * (1.0 - g_m) + (0.24 + 0.05 * crack_line) * g_m, 0.24, 0.58).astype(np.float32)
    hgt = np.clip(hgt + 0.24 * g_m, 0.0, 1.0).astype(np.float32)
    ao = np.clip(ao, 0.32, 1.0).astype(np.float32)

    return np.clip(alb, 0.0, 1.0).astype(np.float32), ao, rgh, met, hgt


def ensure_cham_mask_atlas_2k() -> Dict[str, Dict[str, np.ndarray]]:
    """Build & save `godot/data/oidong/tex/cham_mask_atlas_{albedo,orm,normal}.png` (`2048x2048`) and cache cells."""
    if _CHAM_CELL_CACHE:
        return _CHAM_CELL_CACHE

    OIDONG_TEX_DIR.mkdir(parents=True, exist_ok=True)
    alb_path = OIDONG_TEX_DIR / "cham_mask_atlas_albedo.png"
    orm_path = OIDONG_TEX_DIR / "cham_mask_atlas_orm.png"
    nrm_path = OIDONG_TEX_DIR / "cham_mask_atlas_normal.png"

    S_TOT = 2048
    CELL = 682  # 3 x 682 = 2046 (+2px border padded cleanly to 2048)

    if alb_path.exists() and orm_path.exists() and nrm_path.exists() and "--rebuild-atlas" not in sys.argv:
        alb_full_srgb = np.asarray(Image.open(alb_path).convert("RGB"), dtype=np.float32) / 255.0
        orm_full = np.asarray(Image.open(orm_path).convert("RGB"), dtype=np.float32) / 255.0
        nrm_full = np.asarray(Image.open(nrm_path).convert("RGB"), dtype=np.float32) / 255.0
        if alb_full_srgb.shape[:2] == (S_TOT, S_TOT):
            alb_full_lin = np.power(np.clip(alb_full_srgb, 0.0, 1.0), 2.2)
            for idx, (r_key, _) in enumerate(CHAM_ATLAS_ROLES):
                rr, cc = divmod(idx, 3)
                y0, x0 = rr * CELL, cc * CELL
                n_sub = nrm_full[y0:y0 + CELL, x0:x0 + CELL] * 2.0 - 1.0
                _CHAM_CELL_CACHE[r_key] = {
                    "albedo_lin": alb_full_lin[y0:y0 + CELL, x0:x0 + CELL],
                    "ao": orm_full[y0:y0 + CELL, x0:x0 + CELL, 0],
                    "roughness": orm_full[y0:y0 + CELL, x0:x0 + CELL, 1],
                    "metallic": orm_full[y0:y0 + CELL, x0:x0 + CELL, 2],
                    "normal_xyz": n_sub,
                }
            return _CHAM_CELL_CACHE

    pat_thangka = lib.lfs_load_pattern_pbr("order/thangka-register", size=512)
    alb_2k = np.full((S_TOT, S_TOT, 3), _lin("#240b10"), dtype=np.float32)
    orm_2k = np.dstack([
        np.full((S_TOT, S_TOT), 0.85, dtype=np.float32),
        np.full((S_TOT, S_TOT), 0.38, dtype=np.float32),
        np.zeros((S_TOT, S_TOT), dtype=np.float32),
    ])
    nrm_2k = np.dstack([
        np.full((S_TOT, S_TOT), 0.5, dtype=np.float32),
        np.full((S_TOT, S_TOT), 0.5, dtype=np.float32),
        np.ones((S_TOT, S_TOT), dtype=np.float32),
    ])

    for idx, (r_key, spec) in enumerate(CHAM_ATLAS_ROLES):
        rr, cc = divmod(idx, 3)
        y0, x0 = rr * CELL, cc * CELL
        c_alb, c_ao, c_rgh, c_met, c_hgt = _synthesize_cham_cell(spec, CELL, pat_thangka)
        c_nrm = gnat._sobel_height_to_normal(c_hgt, strength=3.4)
        alb_2k[y0:y0 + CELL, x0:x0 + CELL] = c_alb
        orm_2k[y0:y0 + CELL, x0:x0 + CELL, 0] = c_ao
        orm_2k[y0:y0 + CELL, x0:x0 + CELL, 1] = c_rgh
        orm_2k[y0:y0 + CELL, x0:x0 + CELL, 2] = c_met
        nrm_2k[y0:y0 + CELL, x0:x0 + CELL] = np.clip(c_nrm * 0.5 + 0.5, 0.0, 1.0)
        _CHAM_CELL_CACHE[r_key] = {
            "albedo_lin": c_alb,
            "ao": c_ao,
            "roughness": c_rgh,
            "metallic": c_met,
            "normal_xyz": c_nrm,
        }

    alb_srgb_u8 = np.rint(np.power(np.clip(alb_2k, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8)
    orm_u8 = np.rint(np.clip(orm_2k, 0.0, 1.0) * 255.0).astype(np.uint8)
    nrm_u8 = np.rint(np.clip(nrm_2k, 0.0, 1.0) * 255.0).astype(np.uint8)
    Image.fromarray(alb_srgb_u8, "RGB").save(alb_path, "PNG", optimize=False)
    Image.fromarray(orm_u8, "RGB").save(orm_path, "PNG", optimize=False)
    Image.fromarray(nrm_u8, "RGB").save(nrm_path, "PNG", optimize=False)
    return _CHAM_CELL_CACHE


def make_cham_faceplate_pbr_fn(role_key: str) -> Callable[[int, int], Dict[str, Any]]:
    """Map `cham_mask_atlas` cell onto outer sculpted face (`u in [0..0.5]`) and crimson urushi wood onto inner face (`u in [0.5..1.0]`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        cells = ensure_cham_mask_atlas_2k()
        cell = cells[role_key]
        mid_w = max(2, W // 2)
        rem_w = max(1, W - mid_w)

        def _rsz(arr: np.ndarray, tw: int, mode: str) -> np.ndarray:
            if arr.ndim == 3:
                im = Image.fromarray(np.rint(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB")
                return np.asarray(im.resize((tw, sh_h), Image.BILINEAR), dtype=np.float32) / 255.0
            im = Image.fromarray(np.rint(np.clip(arr, 0.0, 1.0) * 255.0).astype(np.uint8), mode)
            return np.asarray(im.resize((tw, sh_h), Image.BILINEAR), dtype=np.float32) / 255.0

        alb_f = _rsz(cell["albedo_lin"], mid_w, "RGB")
        ao_f = _rsz(cell["ao"], mid_w, "L")
        rgh_f = _rsz(cell["roughness"], mid_w, "L")
        met_f = _rsz(cell["metallic"], mid_w, "L")
        nrm_f = _rsz(cell["normal_xyz"] * 0.5 + 0.5, mid_w, "RGB") * 2.0 - 1.0

        alb_out = np.zeros((sh_h, W, 3), dtype=np.float32)
        ao_out = np.full((sh_h, W), 0.72, dtype=np.float32)
        rgh_out = np.full((sh_h, W), 0.38, dtype=np.float32)
        met_out = np.zeros((sh_h, W), dtype=np.float32)
        nrm_out = np.dstack([np.zeros((sh_h, W), np.float32), np.zeros((sh_h, W), np.float32), np.ones((sh_h, W), np.float32)])

        alb_out[:, :mid_w] = alb_f
        alb_out[:, mid_w:mid_w + rem_w] = _lin("#361015")[None, None, :]
        ao_out[:, :mid_w] = ao_f
        rgh_out[:, :mid_w] = np.clip(rgh_f, 0.24, 0.58)
        met_out[:, :mid_w] = met_f
        nrm_out[:, :mid_w] = nrm_f
        return {
            "albedo_lin": alb_out,
            "ao": ao_out,
            "roughness": rgh_out,
            "metallic": met_out,
            "normal_xyz": nrm_out,
            "normal_blend": 0.90,
        }
    return _fn


def make_prismatic_8_stole_pbr_fn() -> Callable[[int, int], Dict[str, Any]]:
    """8-Color Qiblai Prismatic Diplomatic Stole with gold bullion 8-spoke dividers (`1.0 - u` wrap-safe)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        u = 1.0 - np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        prism_hex = [
            "#b01e28", "#e68a1e", "#ebc038", "#1f7850",
            "#1f8f8d", "#1a3c8a", "#59267d", "#f0ebe1",
        ]
        cols = np.stack([_lin(h) for h in prism_hex], axis=0)
        idx = np.clip((v * 8.0).astype(np.int32), 0, 7)[:, 0]
        alb = np.repeat(cols[idx][:, None, :], W, axis=1)
        twill = 0.5 + 0.5 * np.sin(u * 140.0 + v * 120.0)
        alb = alb * (0.88 + 0.22 * twill[..., None])
        seam = (np.abs(((v * 8.0) % 1.0) - 0.5) > 0.43) | (np.abs(u - 0.08) < 0.025) | (np.abs(u - 0.92) < 0.025)
        g_m = seam.astype(np.float32) * np.ones((sh_h, W), dtype=np.float32)
        c_gld = _lin("#dfb448")
        alb = alb * (1.0 - g_m[..., None]) + c_gld[None, None, :] * g_m[..., None]
        rgh = np.where(g_m > 0.5, 0.24, 0.34 + 0.06 * twill).astype(np.float32)
        met = (g_m * 0.92).astype(np.float32)
        hgt = (0.35 + 0.15 * twill + 0.35 * g_m).astype(np.float32)
        return {
            "albedo_lin": alb,
            "ao": np.full((sh_h, W), 0.94, dtype=np.float32),
            "roughness": rgh,
            "metallic": met,
            "height": hgt,
            "normal_strength": 2.6,
            "normal_blend": 0.80,
        }
    return _fn


def make_reagent_bandolier_pbr_fn() -> Callable[[int, int], Dict[str, Any]]:
    """Brass-buckled oiled leather bandolier inlaid with glowing cyan & amber alchemical phials (`rare_deviser_theodiga`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        alb = np.broadcast_to(_lin("#422818")[None, None, :], (sh_h, W, 3)).copy()
        rgh = np.full((sh_h, W), 0.46, dtype=np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.full((sh_h, W), 0.40, dtype=np.float32)
        em = np.zeros((sh_h, W, 3), dtype=np.float32)

        # Brass border rivets & 6 reagent phial pockets across front chest arc
        edge_b = np.broadcast_to((v < 0.14) | (v > 0.86), (sh_h, W))
        alb = np.where(edge_b[..., None], _lin("#c99a3a")[None, None, :], alb)
        rgh = np.where(edge_b, 0.26, rgh)
        met = np.where(edge_b, 0.92, met)
        hgt = np.where(edge_b, 0.72, hgt)

        for k_p, u_c in enumerate((0.36, 0.41, 0.46, 0.54, 0.59, 0.64)):
            in_vial = (np.abs(u - u_c) < 0.014) & (v >= 0.22) & (v <= 0.78)
            in_cap = (np.abs(u - u_c) < 0.016) & (((v >= 0.16) & (v < 0.22)) | ((v > 0.78) & (v <= 0.84)))
            col_v = _lin("#2be4f0") if (k_p % 2 == 0) else _lin("#f5a623")
            alb = np.where(in_vial[..., None], col_v[None, None, :], alb)
            em = np.where(in_vial[..., None], col_v[None, None, :] * 1.85, em)
            rgh = np.where(in_vial, 0.14, rgh)
            met = np.where(in_vial, 0.05, met)
            hgt = np.where(in_vial, 0.85, hgt)
            alb = np.where(in_cap[..., None], _lin("#c99a3a")[None, None, :], alb)
            rgh = np.where(in_cap, 0.25, rgh)
            met = np.where(in_cap, 0.92, met)
            hgt = np.where(in_cap, 0.78, hgt)

        return {
            "albedo_lin": alb,
            "ao": np.full((sh_h, W), 0.92, dtype=np.float32),
            "roughness": rgh,
            "metallic": met,
            "height": hgt,
            "emissive_lin": em,
            "normal_strength": 3.0,
            "normal_blend": 0.85,
        }
    return _fn


@contextmanager
def longsong_pbr_hook():
    """Hook `compiler.synthesize_godot_native_pbr_atlas` to honor `Part.custom_pbr_fn` & mixed-material inlays."""
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        em_full: Optional[np.ndarray] = None
        if em_tex01 is not None and em_factor is not None:
            em_full = em_tex01 * float(em_factor[0])

        touched = False
        y0 = 0
        for k, (p, (_circ_m, _len_m)) in enumerate(zip(parts, lens)):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                alb[y0:y0 + sh_h] = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(res["roughness"].astype(np.float32), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * res["ao"].astype(np.float32), 0.25, 1.0)
                if "normal_xyz" in res:
                    c_nrm = res["normal_xyz"].astype(np.float32)
                else:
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

        # Enforce C5 Opaque Depth-Prepass Separation on all solid Longsong robes, masks & armor
        alpha_full = None
        meta.pop("alpha_cut", None)
        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


def strip_non_head_bone_weights_and_slim(glb_path: Path, slot: str) -> None:
    """Strip accidental `Head` bone weights on non-`head` slots, convert accidental PNG albedos to C5 opaque JPEG, and slim `< 350 KB` avg."""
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

    cur_sz = glb_path.stat().st_size
    has_png = any(im.get("mimeType") == "image/png" for im in j.get("images", []))
    if cur_sz > 215 * 1024 or has_png:
        tgt_q = 65 if cur_sz > 420 * 1024 else 72
        blur_r = 0.82 if cur_sz > 420 * 1024 else 0.58
        for mat_o in j.get("materials", []):
            if mat_o.pop("alphaMode", None) is not None:
                changed = True
            mat_o.pop("alphaCutoff", None)
        for im_meta in j.get("images", []):
            mime = im_meta.get("mimeType")
            if mime in ("image/jpeg", "image/png"):
                ibv = im_meta["bufferView"]
                bv_m = j["bufferViews"][ibv]
                raw = blobs.get(ibv, bytes(b[bv_m.get("byteOffset", 0):bv_m.get("byteOffset", 0) + bv_m["byteLength"]]))
                nm = str(im_meta.get("name", ""))
                if nm.endswith("_orm") and len(raw) > 22 * 1024:
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.45))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=76, subsampling=0, optimize=True)
                    if len(buf.getvalue()) < len(raw):
                        blobs[ibv] = buf.getvalue()
                        im_meta["mimeType"] = "image/jpeg"
                        changed = True
                elif not nm.endswith("_orm") and (mime == "image/png" or len(raw) > 34 * 1024):
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=blur_r))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=tgt_q, subsampling=2, optimize=True)
                    if mime == "image/png" or len(buf.getvalue()) < len(raw):
                        blobs[ibv] = buf.getvalue()
                        im_meta["mimeType"] = "image/jpeg"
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


def _c(
    cid: str,
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    zero_iron: bool = False,
) -> Dict[str, Any]:
    import tempfile as _tf
    assert gid.startswith("lsg_"), f"Isolation violation: GID '{gid}' must start with 'lsg_'!"
    if zero_iron:
        for p in gnat._flatten_parts(parts):
            fab = str(((getattr(p, "paint", None) or {}).get("fabric") or "")).lower()
            for bad in ("iron", "steel", "hamata", "cuirass_steel", "slab_iron"):
                assert bad not in fab, f"Zero-iron violation in {gid}: {fab}"
    cache_dir = Path(_tf.gettempdir()) / "krator_lsg_entry_cache_v1"
    cache_dir.mkdir(parents=True, exist_ok=True)
    cache_f = cache_dir / f"{gid}.json"
    body_id = core.BODY_ID
    expected_glb = GODOT_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
    if "--rebuild" not in sys.argv and cache_f.exists() and expected_glb.exists() and expected_glb.with_suffix(".gshapes.bin").exists():
        cached_ent = json.loads(cache_f.read_text(encoding="utf-8"))
        if expected_glb.stat().st_size > 290 * 1024 or "alpha_cut" in cached_ent:
            strip_non_head_bone_weights_and_slim(expected_glb, slot)
            cached_ent.pop("alpha_cut", None)
            cache_f.write_text(json.dumps(cached_ent), encoding="utf-8")
        return cached_ent
    ent = gnat.compile_godot_garment(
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
    ent.pop("alpha_cut", None)
    if zero_iron:
        ent["zero_iron"] = True
    strip_non_head_bone_weights_and_slim(GODOT_CHAR_DIR / ent["glb"], slot)
    cache_f.write_text(json.dumps(ent), encoding="utf-8")
    return ent


# ===========================================================================================================
# 3. SIX RITUAL CHAM & CHRONO HAND PROPS (`godot/data/characters/pieces/props/lsg_*.glb`)
# ===========================================================================================================

def _prop_swept_tube(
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
        pts_c = [pts_c[0] - t0 * 0.0015] + pts_c + [pts_c[-1] + t1 * 0.0015]
        r_arr = [(0.0007, 0.0007)] + r_arr + [(0.0007, 0.0007)]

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
        rn, rb = float(r_arr[i][0]), float(r_arr[i][1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn) + b_vec * (math.sin(ang) * rb)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _export_lsg_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
) -> Dict[str, Any]:
    """Export 1K Albedo/Normal JPEG Q95 + 512 ORM 4:4:4 prop `.glb` (with optional 3-node Verlet `Tassel_0`)."""
    assert prop_id.startswith("lsg_"), f"Prop ID '{prop_id}' must start with 'lsg_'!"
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
        col_lin = np.asarray(gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"], dtype=np.float32)
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.52))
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

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(gnat.srgb_hex_to_lin(sm["emissive"]), dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.4))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

        alb[y0:y1] = alb_s
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    orm_512 = np.dstack([
        0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2]),
        0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2]),
        0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2]),
    ])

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
            v0 = (si * band_h + 3.0) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 3.0) / H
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
    else:
        gltf_nodes = [{"name": prop_id, "mesh": 0}]

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _put_img(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int = 2, quality: int = 93) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB").save(buf, "JPEG", quality=quality, subsampling=subsampling, optimize=True)
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img(alb, True, "alb", subsampling=2, quality=94)
    tx_orm = _put_img(orm_512, False, "orm", subsampling=0, quality=94)
    tx_nrm = _put_img(nrm, False, "nrm", subsampling=2, quality=92)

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
        "asset": {"version": "2.0", "generator": "Krator Longsong Monastery 1K Prop Compiler v2"},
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


def build_all_6_longsong_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 1. `lsg_cham_dorje_vajra` (`hand: "R"`, `kind: "mace"`, `0.28 m` — `y = -0.140 .. +0.140 m`)
    m_vj = gnat.NativePropMesh()
    # Central spherical hub (`r=0.024`) + twin 8-petal lotus collars + axial center spikes (`-0.140 .. +0.140`)
    m_vj.add_lathe([
        (-0.140, 0.002), (-0.115, 0.011), (-0.062, 0.009), (-0.052, 0.025),
        (-0.032, 0.017), (0.0, 0.025), (0.032, 0.017),
        (0.052, 0.025), (0.062, 0.009), (0.115, 0.011), (0.140, 0.002),
    ], n_seg=16, mat_slot=0)
    m_vj.add_lathe([(-0.018, 0.0265), (0.0, 0.0275), (0.018, 0.0265)], n_seg=16, mat_slot=1)
    # 8 outer curved *makara* prongs on BOTH ends (+1 axial = 9-pronged gilt-bronze dorje!)
    for sgn in (1.0, -1.0):
        for kp in range(8):
            ang = kp * (2.0 * math.pi / 8.0)
            ca, sa = math.cos(ang), math.sin(ang)
            arc_pts = [
                (ca * 0.018, sgn * 0.050, sa * 0.018),
                (ca * 0.044, sgn * 0.074, sa * 0.044),
                (ca * 0.047, sgn * 0.102, sa * 0.047),
                (ca * 0.026, sgn * 0.126, sa * 0.026),
                (ca * 0.004, sgn * 0.138, sa * 0.004),
            ]
            _prop_swept_tube(m_vj, arc_pts, [(0.0042, 0.0052), (0.0050, 0.0062), (0.0048, 0.0058), (0.0038, 0.0045), (0.0020, 0.0020)], mat_slot=0, n_seg=7)
    props.append(_export_lsg_prop_glb(
        "lsg_cham_dorje_vajra", m_vj,
        [
            {"color": "#dfb448", "roughness": 0.24, "metallic": 0.94, "pattern": "historians/procrastinator-bronze-etched", "pat_mix": 0.22},
            {"color": "#1f8f8d", "roughness": 0.22, "metallic": 0.08},
        ],
        {
            "label": "Longsong Nine-Pronged Cast Gilt-Bronze Dorje Vajra",
            "hand": "R", "kind": "mace", "grip": "fist",
            "people": "historians", "culture_label": "Order of Historians", "subset": "Longsong Cham Ritual Props",
            "blade": [0.05, 0.14],
        },
    ))

    # 2. `lsg_cham_damaru_drum` (`hand: "L"`, `kind: "tool"`, `0.24 m` — hourglass drum + 3-node Verlet 5-color brocade tail)
    m_dm = gnat.NativePropMesh()
    # Hourglass sandalwood/ivory twin-cup resonator (`y = -0.082 .. +0.082`, drumhead diameter `0.238 m` -> `0.24 m` span along Z/X or Y!)
    # Make main grip stem + hourglass axis span `y = -0.120 .. +0.120` (`0.240 m` exact!) with wide twin drumheads (`r = 0.086 m`)
    m_dm.add_lathe([
        (-0.120, 0.003), (-0.118, 0.084), (-0.104, 0.086), (-0.068, 0.068),
        (-0.022, 0.026), (0.0, 0.023), (0.022, 0.026),
        (0.068, 0.068), (0.104, 0.086), (0.118, 0.084), (0.120, 0.003),
    ], n_seg=22, mat_slot=0)
    # Stretched parchment drumhead caps & central gilt-brocade waist band
    for sgn_d in (-1.0, 1.0):
        m_dm.add_lathe([(sgn_d * 0.115, 0.085), (sgn_d * 0.119, 0.082), (sgn_d * 0.120, 0.002)], n_seg=22, mat_slot=1)
    m_dm.add_lathe([(-0.024, 0.028), (0.0, 0.031), (0.024, 0.028)], n_seg=20, mat_slot=2)
    # Braided zig-zag tension lacing + twin knotted crimson striker cords & ivory pellet beads
    for kl in range(10):
        a0 = kl * (2.0 * math.pi / 10.0)
        a1 = (kl + 0.5) * (2.0 * math.pi / 10.0)
        _prop_swept_tube(m_dm, [(0.084 * math.cos(a0), -0.108, 0.084 * math.sin(a0)), (0.028 * math.cos(a1), 0.0, 0.028 * math.sin(a1)), (0.084 * math.cos(a0), 0.108, 0.084 * math.sin(a0))], [(0.0022, 0.0022)] * 3, mat_slot=3, n_seg=5)
    for sgn_s in (-1.0, 1.0):
        _prop_swept_tube(m_dm, [(0.0, 0.0, sgn_s * 0.030), (0.042, sgn_s * 0.028, sgn_s * 0.072), (0.068, sgn_s * 0.052, sgn_s * 0.088)], [(0.0028, 0.0028), (0.0028, 0.0028), (0.011, 0.011)], mat_slot=2, n_seg=8)
    # 3-Node Verlet 5-color brocade banner tail (`Tassel_0 -> Tassel_0_tip`, `0..+0.14` each along `+Z`)
    t1_dm, t2_dm = gnat.NativePropMesh(), gnat.NativePropMesh()
    _prop_swept_tube(t1_dm, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.07), (0.0, 0.0, 0.14)], [(0.006, 0.024), (0.005, 0.028), (0.005, 0.026)], mat_slot=2, n_seg=8)
    _prop_swept_tube(t2_dm, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.08), (0.0, 0.0, 0.14)], [(0.005, 0.026), (0.004, 0.030), (0.003, 0.018)], mat_slot=2, n_seg=8)
    props.append(_export_lsg_prop_glb(
        "lsg_cham_damaru_drum", m_dm,
        [
            {"color": "#8c5c38", "roughness": 0.44, "metallic": 0.0},
            {"color": "#dfd7c5", "roughness": 0.62, "metallic": 0.0},
            {"color": "#cf291d", "roughness": 0.38, "metallic": 0.18, "pattern": "xanadu/cholet-pangden-stripe", "pat_mix": 0.72},
            {"color": "#dfb448", "roughness": 0.26, "metallic": 0.92},
        ],
        {
            "label": "Hourglass Sandalwood & Ivory Damaru Pellet Drum w/ Five-Color Tail",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "historians", "culture_label": "Order of Historians", "subset": "Longsong Cham Ritual Props",
        },
        tassel_spec=((0.0, 0.0, 0.030), 0.14, 0.14, t1_dm, t2_dm),
    ))

    # 3. `lsg_cham_phurba_dagger` (`hand: "R"`, `kind: "dagger"`, `0.36 m` — `y = -0.100 .. +0.260 m`)
    m_ph = gnat.NativePropMesh()
    # Three-faced wrathful gilt pommel (`-0.100 .. -0.052`), endless-knot grip (`-0.052 .. +0.044`), makara jaws (`+0.044 .. +0.078`)
    m_ph.add_lathe([
        (-0.100, 0.003), (-0.092, 0.018), (-0.072, 0.024), (-0.054, 0.019),
        (-0.042, 0.014), (0.0, 0.017), (0.042, 0.014),
        (0.054, 0.026), (0.070, 0.029), (0.080, 0.018),
    ], n_seg=15, mat_slot=0)
    # 3-edged triangular blued-iron peg blade (`n_seg=3`, `y = +0.074 .. +0.260 m` -> exact `0.360 m` total span!)
    m_ph.add_lathe([
        (0.074, 0.022), (0.115, 0.019), (0.165, 0.014), (0.215, 0.008), (0.260, 0.0012),
    ], n_seg=3, mat_slot=1)
    # Coiled gilt naga-serpent inlays descending the 3 blade faces
    for kf in range(3):
        af = kf * (2.0 * math.pi / 3.0) + math.pi / 3.0
        naga_pts = [
            ((0.013 - 0.006 * t) * math.cos(af + 0.22 * math.sin(t * 9.0)), 0.082 + 0.135 * t, (0.013 - 0.006 * t) * math.sin(af + 0.22 * math.sin(t * 9.0)))
            for t in np.linspace(0.0, 1.0, 7)
        ]
        _prop_swept_tube(m_ph, naga_pts, [(0.0024, 0.0024)] * 7, mat_slot=0, n_seg=6)
    props.append(_export_lsg_prop_glb(
        "lsg_cham_phurba_dagger", m_ph,
        [
            {"color": "#dfb448", "roughness": 0.25, "metallic": 0.94, "pattern": "historians/procrastinator-bronze-etched", "pat_mix": 0.24},
            {"color": "#283242", "roughness": 0.26, "metallic": 0.93},
        ],
        {
            "label": "Three-Edged Blued-Iron & Gilt Makara-Hilt Ritual Phurba Dagger",
            "hand": "R", "kind": "dagger", "grip": "fist",
            "people": "historians", "culture_label": "Order of Historians", "subset": "Longsong Cham Ritual Props",
            "blade": [0.075, 0.260],
        },
    ))

    # 4. `lsg_cham_dungchen_horn` (`hand: "R"`, `kind: "spear"`, `1.85 m` — `y = -0.350 .. +1.500 m`)
    m_dg = gnat.NativePropMesh()
    # Hammered red-copper 3-stage telescoping courtyard horn (`-0.350 .. +1.500` = `1.850 m` exact!)
    m_dg.add_lathe([
        (-0.350, 0.022), (-0.338, 0.012), (-0.20, 0.014), (0.22, 0.019),
        (0.24, 0.023), (0.86, 0.033), (0.89, 0.039), (1.30, 0.056),
        (1.40, 0.088), (1.47, 0.128), (1.500, 0.146), (1.494, 0.138), (1.42, 0.082),
    ], n_seg=22, mat_slot=0)
    # Chased repoussé silver & gilt-brass telescoping joint bands + scalloped bell rim
    for yb, rb in ((-0.326, 0.023), (-0.02, 0.021), (0.235, 0.029), (0.56, 0.034), (0.885, 0.046), (1.26, 0.060), (1.476, 0.149)):
        m_dg.add_lathe([(yb - 0.024, rb * 0.94), (yb, rb), (yb + 0.024, rb * 0.95)], n_seg=22, mat_slot=1)
    # Ornate dorsal gilt *makara*-flame crest near the flared bell (`y = 1.24 .. 1.46, +Z`)
    _prop_swept_tube(
        m_dg,
        [(0.0, 1.22, 0.056), (0.0, 1.32, 0.092), (0.0, 1.42, 0.136), (0.0, 1.47, 0.156)],
        [(0.006, 0.018), (0.007, 0.026), (0.006, 0.024), (0.004, 0.010)],
        mat_slot=2, n_seg=8,
    )
    props.append(_export_lsg_prop_glb(
        "lsg_cham_dungchen_horn", m_dg,
        [
            {"color": "#b85d35", "roughness": 0.28, "metallic": 0.92},
            {"color": "#cfd6de", "roughness": 0.23, "metallic": 0.95, "pattern": "order/prayer-wheel", "pat_mix": 0.28},
            {"color": "#dfb448", "roughness": 0.24, "metallic": 0.94},
        ],
        {
            "label": "Telescoping Hammered Copper & Repoussé Silver-Band Dungchen Horn",
            "hand": "R", "kind": "spear", "grip": "fist",
            "people": "historians", "culture_label": "Order of Historians", "subset": "Longsong Cham Ritual Props",
            "support": [0.0, 0.22, 0.0, 0.0, 0.62, 0.0],
        },
    ))

    # 5. `lsg_cham_rolmo_cymbals` (`hand: "L"`, `kind: "shield"`, `low_turn: 90`, `0.32 m` dia — `r = 0.160 m`)
    m_rl = gnat.NativePropMesh()
    n_seg_r = 28
    # Primary outer *rolmo* domed bell-bronze cymbal (`x = -0.106 .. -0.048`, `r = 0.160 m` -> `0.320 m` exact diameter!)
    rolmo_prof = [
        (0.002, -0.106, 0),
        (0.058, -0.096, 0),
        (0.076, -0.064, 0),
        (0.125, -0.054, 1),
        (0.160, -0.048, 1),
    ]
    for sr in range(len(rolmo_prof) - 1):
        r0_c, x0_c, mid_c = rolmo_prof[sr]
        r1_c, x1_c, _ = rolmo_prof[sr + 1]
        # Outer dish + inner companion twin *rolmo* cymbal offset at `dx = +0.022 m`!
        for dx_c, flip_c, m_c in ((0.0, True, mid_c), (0.006, False, 1), (0.022, True, 0)):
            g_c = np.zeros((2, n_seg_r + 1, 3), dtype=np.float32)
            uv_c = np.zeros((2, n_seg_r + 1, 2), dtype=np.float32)
            uv2_c = np.zeros((2, n_seg_r + 1, 2), dtype=np.float32)
            for ri_c, (rv, xv) in enumerate(((r0_c, x0_c), (r1_c, x1_c))):
                for cj_c in range(n_seg_r + 1):
                    ang = (cj_c % n_seg_r) * (2.0 * math.pi / n_seg_r)
                    g_c[ri_c, cj_c] = (xv + dx_c, math.cos(ang) * rv, math.sin(ang) * rv)
                    uv_c[ri_c, cj_c] = (cj_c / float(n_seg_r), rv / 0.160)
                    uv2_c[ri_c, cj_c] = (0.0, 2.0 * (rv / 0.160) - 1.0)
            m_rl._append_grid(g_c, uv_c, m_c, flip=flip_c, uv2s=uv2_c)
    # Braided crimson-and-gold silk grip strap passing from boss center to `[0, 0, 0]` palm!
    _prop_swept_tube(
        m_rl,
        [(-0.106, -0.012, 0.0), (-0.040, -0.048, 0.0), (-0.005, -0.042, 0.0), (-0.005, 0.042, 0.0), (-0.040, 0.048, 0.0), (-0.106, 0.012, 0.0)],
        [(0.009, 0.012)] * 6, mat_slot=2, n_seg=8,
    )
    props.append(_export_lsg_prop_glb(
        "lsg_cham_rolmo_cymbals", m_rl,
        [
            {"color": "#c99a3a", "roughness": 0.23, "metallic": 0.94, "pattern": "order/mandala-floor", "pat_mix": 0.20},
            {"color": "#9e6c34", "roughness": 0.28, "metallic": 0.91},
            {"color": "#9c1924", "roughness": 0.48, "metallic": 0.12, "pattern": "xanadu/cholet-pangden-stripe", "pat_mix": 0.45},
        ],
        {
            "label": "Domed High-Tin Bell-Bronze Rolmo Ritual Clash Cymbals",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "historians", "culture_label": "Order of Historians", "subset": "Longsong Cham Ritual Props",
        },
    ))

    # 6. `lsg_mini_procrastinator_pack` (`hand: "L"`, `kind: "tool"`, `hang: [0,0,1]`, `0.34 m` — `z = 0.000 .. +0.340 m`)
    m_mp = gnat.NativePropMesh()
    # Chased brass suspension bail (`z = 0.000 .. 0.066`)
    bail_p = [(0.0, 0.042 * math.sin(a), 0.034 - 0.034 * math.cos(a)) for a in np.linspace(-0.88 * math.pi, 0.88 * math.pi, 13)]
    _prop_swept_tube(m_mp, bail_p, [(0.0046, 0.0046)] * 13, mat_slot=0, n_seg=8)
    # Octagonal stepped brass Procrastinator cap (`z = 0.062 .. 0.112`) & base (`z = 0.282 .. 0.340`) -> exact `0.340 m`!
    _prop_swept_tube(
        m_mp,
        [(0.0, 0.0, 0.062), (0.0, 0.0, 0.084), (0.0, 0.0, 0.108), (0.0, 0.0, 0.116)],
        [(0.022, 0.022), (0.064, 0.064), (0.072, 0.072), (0.056, 0.056)],
        mat_slot=0, n_seg=8,
    )
    _prop_swept_tube(
        m_mp,
        [(0.0, 0.0, 0.278), (0.0, 0.0, 0.292), (0.0, 0.0, 0.324), (0.0, 0.0, 0.339)],
        [(0.056, 0.056), (0.074, 0.074), (0.066, 0.066), (0.012, 0.012)],
        mat_slot=0, n_seg=8,
    )
    # Glowing quartz chrono-escapement cylinder (`z = 0.114 .. 0.280`) + nested 8-spoke brass escapement rings + 4 guard pillars
    _prop_swept_tube(
        m_mp,
        [(0.0, 0.0, 0.114), (0.0, 0.0, 0.197), (0.0, 0.0, 0.280)],
        [(0.044, 0.044), (0.048, 0.048), (0.044, 0.044)],
        mat_slot=2, n_seg=16, cap_ends=False,
    )
    for zg in (0.155, 0.197, 0.239):
        _prop_swept_tube(m_mp, [(0.0, 0.0, zg - 0.008), (0.0, 0.0, zg + 0.008)], [(0.053, 0.053), (0.053, 0.053)], mat_slot=1, n_seg=16, cap_ends=False)
    for kp in range(4):
        ag = (0.25 + 0.5 * kp) * math.pi
        _prop_swept_tube(m_mp, [(0.064 * math.cos(ag), 0.064 * math.sin(ag), 0.104), (0.064 * math.cos(ag), 0.064 * math.sin(ag), 0.292)], [(0.0052, 0.0052)] * 2, mat_slot=0, n_seg=6)
    props.append(_export_lsg_prop_glb(
        "lsg_mini_procrastinator_pack", m_mp,
        [
            {"color": "#c99a3a", "roughness": 0.25, "metallic": 0.94, "pattern": "historians/procrastinator-bronze-etched", "pat_mix": 0.30},
            {"color": "#cfd6de", "roughness": 0.22, "metallic": 0.95},
            {"color": "#ffd27d", "roughness": 0.14, "metallic": 0.05, "emissive": "#f5a623", "emissive_energy": 2.4},
        ],
        {
            "label": "Portable Brass-and-Quartz Mini-Procrastinator Escapement Case",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.080, 0.080, 0.34], "lit": True,
            "people": "historians", "culture_label": "Order of Historians", "subset": "Longsong Monastic Instruments",
        },
    ))

    return props


# ===========================================================================================================
# 4. SCULPTED 3D CHAM MASK & MONASTIC GARMENT GEOMETRY PRIMITIVES (ZERO SKIN BLEED)
# ===========================================================================================================

def build_sculpted_cham_mask_head(
    px: str,
    role_key: str,
    p_skull: Any,
    p_gold: Any,
    p_accent: Any,
    crown_mode: str,
) -> List[Part]:
    """Build full-occiput skull-bowl + outside-in raycast (`+21.5 mm`) carved-wood faceplate + bespoke 3D Cham crown."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(np.linalg.norm(b - a)))
    hc = a + up * (0.52 * h_span)

    bowl = pf.forged_skull_bowl(f"{px}_skull", p_skull, f_brow=0.62, f_low=-0.09, high=1.15, ease=0.0185, rows=16, n=38)
    diadem = crown_band(f"{px}_diadem", p_gold, f0=0.60, f1=0.72, ease=0.022, flare=0.010, rows=4, n=38)

    # Sculpted 3D carved-wood & gilt-lacquer faceplate (`outside-in` raycast -> zero nose/mouth/brow bleed!)
    R_v, C_v = 16, 27
    Q_vis = np.zeros((R_v, C_v, 3), dtype=np.float64)
    f_top, f_bot = 0.74, -0.07
    az_vals = np.linspace(-0.48 * math.pi, 0.48 * math.pi, C_v)
    is_serene = (crown_mode == "vow_bodhisattva")
    for ri in range(R_v):
        v_f = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - v_f) + f_bot * v_f
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.118
            u_rel = az / (0.48 * math.pi)
            abs_u = abs(u_rel)
            brow_r = (0.005 if is_serene else 0.011) * math.exp(-(((v_f - 0.24) / 0.08) ** 2)) * math.exp(-(((abs_u - 0.28) / 0.34) ** 2))
            nose_r = (0.009 if is_serene else 0.014) * math.exp(-(((v_f - 0.48) / 0.16) ** 2)) * math.exp(-((u_rel / 0.18) ** 2))
            cheek_r = (0.005 if is_serene else 0.009) * math.exp(-(((v_f - 0.56) / 0.12) ** 2)) * math.exp(-(((abs_u - 0.48) / 0.22) ** 2))
            jaw_r = (0.004 if is_serene else 0.008) * math.exp(-(((v_f - 0.78) / 0.10) ** 2)) * math.exp(-((u_rel / 0.36) ** 2))
            urna_r = 0.006 * math.exp(-(((v_f - 0.16) / 0.05) ** 2 + (u_rel / 0.10) ** 2))
            Q_vis[ri, cj] = c_ax + d_r * (r_skin + 0.0215 + brow_r + nose_r + cheek_r + jaw_r + urna_r)

    p_face_base = P("lsg_crimson", 0.04, panels=[PN(0.0, 1.0, "lsg_thangka", "lsg_gold_leaf", "lsg_crimson", 0.35)], fabric="armor.lamellar.urushi")
    faceplate = pf.solidify_plate_grid(f"{px}_mask", Q_vis, p_face_base, ref_origin=hc, thick=0.0044, rim_lip=0.0018, rigid_joint="Head")
    faceplate.custom_pbr_fn = make_cham_faceplate_pbr_fn(role_key)

    parts: List[Part] = [bowl, diadem, faceplate]
    c_crown = a + up * (0.98 * h_span)

    if crown_mode == "sun_12_ray":
        # Radiant gilded 12-ray sun halo fanning around crown!
        halo_c = a + up * (0.86 * h_span) - fwd * 0.028
        parts.append(rosette(f"{px}_sun_hub", halo_c + up * 0.11, fwd, rgt, 0.046, p_gold, n=16, thick=0.012, rigid_joint="Head"))
        for kr in range(12):
            th = -0.46 * math.pi + kr * (0.92 * math.pi / 11.0)
            d_ray = up * math.cos(th) + rgt * math.sin(th)
            p0 = halo_c + d_ray * 0.095
            p1 = halo_c + d_ray * (0.205 if kr % 2 == 0 else 0.172)
            parts.append(lib.capped_tube(f"{px}_ray_{kr}", [p0, 0.5 * (p0 + p1), p1], 0.010, 0.0025, p_gold if kr % 2 == 0 else p_accent, n=6, rigid_joint="Head"))

    elif crown_mode == "shatter_5_skull":
        # Wrathful 5-skull ivory diadem + upcurved lower demon tusks seated directly onto faceplate/diadem!
        for ks, ang_s in enumerate(np.linspace(-0.36 * math.pi, 0.36 * math.pi, 5)):
            d_s = math.cos(ang_s) * fwd + math.sin(ang_s) * rgt
            tgt_sk = a + up * ((0.72 + 0.03 * math.cos(ang_s * 1.5)) * h_span) + d_s * 0.13
            p_sk, _ = lib.anchor_on_part([diadem, faceplate], tgt_sk, sink=-0.004)
            parts.append(rosette(f"{px}_skull_{ks}", p_sk, d_s, up, 0.022, p_accent, n=10, thick=0.018, rigid_joint="Head"))
        for sgn_t, tg in ((-1.0, "L"), (1.0, "R")):
            tgt_t = a + up * (0.14 * h_span) + fwd * 0.13 + rgt * (sgn_t * 0.044)
            t0, _ = lib.anchor_on_part(faceplate, tgt_t, sink=0.003)
            t1 = t0 + fwd * 0.038 + up * 0.038 + rgt * (sgn_t * 0.014)
            parts.append(horn(f"{px}_tusk_{tg}", [t0, 0.5 * (t0 + t1) + fwd * 0.008, t1], 0.009, 0.0018, p_accent, n=8, rows=6, rigid_joint="Head"))

    elif crown_mode == "ash_3_eye":
        # Jagged volcanic ash spire-crown + glowing ember forehead third-eye boss seated onto diadem/bowl
        p_eye3 = Q_vis[2, C_v // 2] + fwd * 0.004
        parts.append(rosette(f"{px}_eye3", p_eye3, fwd, rgt, 0.018, p_accent, n=12, thick=0.010, rigid_joint="Head"))
        for ks, ang_s in enumerate(np.linspace(-0.38 * math.pi, 0.38 * math.pi, 7)):
            d_s = math.cos(ang_s) * fwd + math.sin(ang_s) * rgt
            h_sp = 0.095 - 0.035 * abs(ang_s)
            p0, _ = lib.anchor_on_part([diadem, bowl], a + up * (0.72 * h_span) + d_s * 0.12, sink=0.003)
            p1 = p0 + up * h_sp + d_s * 0.018
            parts.append(lib.capped_tube(f"{px}_ash_spire_{ks}", [p0, 0.5 * (p0 + p1), p1], 0.013, 0.0025, p_gold if ks == 3 else p_skull, n=6, rigid_joint="Head"))

    elif crown_mode == "rift_horns":
        # Sweeping twisted cast-bronze extraplanar horns seated into skull bowl!
        for sgn_h, tg in ((-1.0, "L"), (1.0, "R")):
            h0, _ = lib.anchor_on_part([diadem, bowl], a + up * (0.72 * h_span) + rgt * (sgn_h * 0.092) + fwd * 0.035, sink=0.004)
            h_pts = [
                h0,
                h0 + up * (0.22 * h_span) + rgt * (sgn_h * 0.062) - fwd * 0.042,
                h0 + up * (0.46 * h_span) + rgt * (sgn_h * 0.042) + fwd * 0.012,
                h0 + up * (0.62 * h_span) - rgt * (sgn_h * 0.012) + fwd * 0.052,
            ]
            parts.append(horn(f"{px}_horn_{tg}", h_pts, 0.026, 0.0035, p_gold, n=12, rows=10, rigid_joint="Head"))

    elif crown_mode == "rift_fangs":
        # 5 raised ocular bosses + massive curved obsidian-ivory jaw tusks + dorsal fin crest
        for sgn_t, tg in ((-1.0, "L"), (1.0, "R")):
            t0 = a + up * (0.10 * h_span) + fwd * 0.128 + rgt * (sgn_t * 0.052)
            t1 = t0 + fwd * 0.052 + up * 0.068 + rgt * (sgn_t * 0.024)
            parts.append(horn(f"{px}_fang_{tg}", [t0, 0.5 * (t0 + t1) + fwd * 0.014, t1], 0.014, 0.0022, p_accent, n=10, rows=7, rigid_joint="Head"))
        for kf, yf in enumerate((0.82, 0.96, 1.04)):
            p_oc = a + up * (yf * h_span) + fwd * (0.095 - 0.025 * kf)
            parts.append(rosette(f"{px}_oculus_{kf}", p_oc, fwd, rgt, 0.018, p_gold, n=10, thick=0.010, rigid_joint="Head"))

    elif crown_mode in ("wheel_east", "gear_west"):
        # Sculpted 3D 8-spoked Procrastinator wheel-halo (`east`) or nested silver-brass gear-halo (`west`)
        halo_c = a + up * (0.92 * h_span) - fwd * 0.020
        r_outer = 0.165
        ring_pts = [halo_c + (up * math.cos(th) + rgt * math.sin(th)) * r_outer for th in np.linspace(-0.72 * math.pi, 0.72 * math.pi, 19)]
        parts.append(lib.capped_tube(f"{px}_halo_outer", ring_pts, 0.011, 0.011, p_gold, n=8, rigid_joint="Head"))
        if crown_mode == "gear_west":
            in_pts = [halo_c + (up * math.cos(th) + rgt * math.sin(th)) * 0.112 + fwd * 0.008 for th in np.linspace(-0.68 * math.pi, 0.68 * math.pi, 15)]
            parts.append(lib.capped_tube(f"{px}_halo_inner", in_pts, 0.009, 0.009, p_accent, n=8, rigid_joint="Head"))
        for ks in range(8):
            th = -0.64 * math.pi + ks * (1.28 * math.pi / 7.0)
            d_sp = up * math.cos(th) + rgt * math.sin(th)
            parts.append(lib.capped_tube(f"{px}_spoke_{ks}", [halo_c + d_sp * 0.045, halo_c + d_sp * (r_outer + 0.018)], 0.0065, 0.0050, p_gold if ks % 2 == 0 else p_accent, n=6, rigid_joint="Head"))

    elif crown_mode == "vow_bodhisattva":
        # Serene tiered lotus *ushnisha* chignon + 8 lotus-ray struts + gilt flame nimbus (seated cleanly into skull bowl)
        parts.append(tower_hat(f"{px}_ushnisha", 0.105, lambda t: 0.56 * (1.0 - 0.55 * t), p_gold, f=0.80, ease=0.012, rows=8, n=28))
        nim_c = a + up * (0.88 * h_span) - fwd * 0.020
        r_nim = 0.155
        nim_pts = [nim_c + (up * math.cos(th) + rgt * math.sin(th)) * r_nim for th in np.linspace(-0.68 * math.pi, 0.68 * math.pi, 17)]
        parts.append(lib.capped_tube(f"{px}_nimbus", nim_pts, 0.009, 0.009, p_gold, n=8, rigid_joint="Head"))
        for ks in range(8):
            th = -0.62 * math.pi + ks * (1.24 * math.pi / 7.0)
            d_sp = up * math.cos(th) + rgt * math.sin(th)
            parts.append(lib.capped_tube(f"{px}_vow_ray_{ks}", [nim_c + d_sp * 0.042, nim_c + d_sp * (r_nim + 0.010)], 0.0055, 0.0045, p_gold, n=6, rigid_joint="Head"))

    else:
        # `courtyard_zhwanag`: Traditional wide black-brimmed Cham *zhwa-nag* crown hat + gilt dorje finial!
        parts.append(brim(f"{px}_zhwanag_brim", 0.72, 0.105, p_skull, ease=0.020, rows=5, n=38, lift=0.012))
        parts.append(lib.capped_tube(f"{px}_finial", [c_crown, c_crown + up * 0.065, c_crown + up * 0.125], 0.024, 0.005, p_gold, n=10, rigid_joint="Head"))

    return parts


def _build_monastic_robe_torso(
    px: str,
    p_robe: Any,
    p_shawl: Any,
    p_sash: Any,
    p_belt: Any,
    p_metal: Any,
    with_pauldrons: Optional[Tuple[Any, Any]] = None,
    stole_fn: Optional[Callable[[int, int], Dict[str, Any]]] = None,
    extra_fn: Optional[Callable[[Part, Part], List[Part]]] = None,
) -> List[Part]:
    """Single-wall monastic/ceremonial robe (`Rule A` clean) + tapered sleeves + proud collar/baldric/belt."""
    trunk = torso_tube(f"{px}_trunk", core.TOP - 0.010, core.WAIST - 0.054, ease=0.021, paint=p_robe, n=48, rows=20)
    slvs = lib.tapered_sleeves(f"{px}_slv", p_robe, end="wrist", ease=0.020, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(trunk, slvs)

    # (over the sleeves' tops as well as the trunk: fitted to the trunk alone, the sleeves' deltoids stood through the
    # shawl and the baldric at the shoulder, the owner's review of 2026-12-14 "shoulder layer clipping")
    collar = lib.proud_collar_shawl(f"{px}_khenja", 0.114, p_shawl, [trunk] + slvs, drop=0.092, clearance=0.0105)
    sash = lib.proud_sash_baldric(f"{px}_baldric", p_sash, [trunk, collar] + slvs, width=0.066)
    if stole_fn is not None:
        sash.custom_pbr_fn = stole_fn
    belt = lib.proud_waist_belt(f"{px}_belt", core.WAIST - 0.028, core.WAIST + 0.034, p_belt, [trunk, sash])

    fy_b = float(belt.P[:, :, 1].min())
    clasp = rosette(f"{px}_wheel_clasp", np.array([0.0, fy_b - 0.006, core.WAIST + 0.004]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.026, p_metal, n=8, thick=0.012)
    clasp.role = "band"
    clasp.no_conform = True

    t_parts: List[Part] = [trunk] + slvs + [collar, sash, belt, clasp]
    if with_pauldrons is not None:
        t_parts.extend(pf.forged_pauldrons(f"{px}_pauldrons", with_pauldrons[0], trim_paint=with_pauldrons[1], lames=4, haute_piece=False, ease=0.026))
    if extra_fn is not None:
        t_parts.extend(extra_fn(trunk, belt))

    for tp in t_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.008)
    return t_parts


# ===========================================================================================================
# 5. BUILDERS FOR ALL 22 COMPLETE M+F 6-SLOT WARDROBES (`lsg_{m,f}_*`)
# ===========================================================================================================

CHAM_ROLE_CONFIGS: List[Tuple[str, str, str, str, str, str, str, str]] = [
    # (tier_suf, role_key, crown_mode, robe_col, cape_col, trim_col, pat_key, label_short)
    ("cham_00", "cham_00_courtyard",            "courtyard_zhwanag", "lsg_crimson",      "lsg_obsidian",     "lsg_gold_leaf",      "lsg_mandala",     "Courtyard Dharmapala Cham"),
    ("cham_01", "cham_01_sky_watcher",          "sun_12_ray",        "lsg_lapis",        "lsg_gold_leaf",    "lsg_saffron_hi",     "lsg_sun_emblem",  "Act I Sky-Watcher"),
    ("cham_02", "cham_02_shatterer",            "shatter_5_skull",   "lsg_obsidian",     "lsg_vermilion",    "lsg_bone_white",     "lsg_bone_cham",   "Act II The Shatterer"),
    ("cham_03", "cham_03_lesser_throne_herald", "ash_3_eye",         "lsg_saffron_char", "lsg_volcanic_ash", "lsg_ember_glow",     "lsg_mural_cat",   "Act II Lesser Throne Herald"),
    ("cham_04", "cham_04_rift_beast_horn",      "rift_horns",        "lsg_maroon_deep",  "lsg_void_indigo",  "lsg_bronze",         "lsg_bone_cham",   "Act III Horned Rift-Beast"),
    ("cham_05", "cham_05_rift_beast_fang",      "rift_fangs",        "lsg_azure",        "lsg_obsidian",     "lsg_cyan_phial",     "lsg_op_arcs",     "Act III Fanged Rift-Beast"),
    ("cham_06", "cham_06_chrono_binder_east",   "wheel_east",        "lsg_saffron",      "lsg_crimson",      "lsg_gold_leaf",      "lsg_eight_spoke", "Act IV East Chrono-Binder"),
    ("cham_07", "cham_07_chrono_binder_west",   "gear_west",         "lsg_maroon",       "lsg_charcoal",     "lsg_silver_paktong", "lsg_procrast",    "Act IV West Chrono-Binder"),
    ("cham_08", "cham_08_chronicler_of_vows",   "vow_bodhisattva",   "lsg_ivory",        "lsg_saffron",      "lsg_gold_leaf",      "lsg_thangka",     "Act V Chronicler of Vows"),
]


def build_cham_sets_for_sex(s: str, subset_indices: Sequence[int], include_shared_limbs: bool) -> List[Dict[str, Any]]:
    """Build a subset of the 9 Masked Cham Dancer wardrobes (plus shared Cham cuffs & ritual lham boots)."""
    cid = "historians"
    items: List[Dict[str, Any]] = []
    p_gold = P("lsg_gold_leaf", 0.04, fabric="metal.gold")
    p_silver = P("lsg_silver_paktong", 0.04, fabric="metal.paktong.brushed")
    p_obsidian = P("lsg_obsidian", 0.05, fabric="leather.polished")
    p_crimson = P("lsg_crimson", 0.05, fabric="cloth.brocade.damask")
    p_saffron = P("lsg_saffron", 0.05, fabric="cloth.silk")

    if include_shared_limbs:
        # 3 themed Cham bracer/cuff sets + 3 themed Cham ritual *lham* boot sets (`100%` 1K PBR)
        items.append(_c(cid, f"lsg_{s}_cham_gilt_cuffs", "Gilt-Brocade Cham Ritual Mudra Cuffs", "gloves",
                        pf.forged_plate_gauntlets(f"lsg_{s}_cham_gilt_cuffs", p_crimson, p_gold, finger_paint=p_saffron, couter=False, f0=0.44)))
        items.append(_c(cid, f"lsg_{s}_cham_wrath_bracers", "Obsidian-Lacquer & Bone Wrathful Cham Bracers", "gloves",
                        pf.forged_plate_gauntlets(f"lsg_{s}_cham_wrath_bracers", p_obsidian, p_gold, finger_paint=p_obsidian, couter=True, f0=0.40)))
        items.append(_c(cid, f"lsg_{s}_cham_chrono_bracers", "Silver-and-Brass Escapement Cham Bracers", "gloves",
                        pf.forged_plate_gauntlets(f"lsg_{s}_cham_chrono_bracers", p_silver, p_gold, finger_paint=p_crimson, couter=False, f0=0.42)))

        _, bt_gilt = lib.tucked_trousers_and_boots(f"lsg_{s}_tmp1", f"lsg_{s}_cham_gilt_lham", p_crimson, p_crimson, p_gold, paint_cuff=p_gold, boot_top=0.42)
        _, bt_wrath = lib.tucked_trousers_and_boots(f"lsg_{s}_tmp2", f"lsg_{s}_cham_wrath_lham", p_obsidian, p_obsidian, p_crimson, paint_cuff=p_gold, boot_top=0.44)
        _, bt_ivory = lib.tucked_trousers_and_boots(f"lsg_{s}_tmp3", f"lsg_{s}_cham_vow_lham", p_saffron, p_saffron, p_gold, paint_cuff=p_gold, boot_top=0.40)
        items.append(_c(cid, f"lsg_{s}_cham_gilt_lham", "Upturned Crimson & Gilt-Cloud Cham Dance Lham Boots", "feet", bt_gilt))
        items.append(_c(cid, f"lsg_{s}_cham_wrath_lham", "Obsidian & Vermilion Lacquered Cham Ritual Boots", "feet", bt_wrath))
        items.append(_c(cid, f"lsg_{s}_cham_vow_lham", "Saffron Silk & Gold-Bordered Bodhisattva Lham Boots", "feet", bt_ivory))

    for idx in subset_indices:
        tsuf, role_key, crown_mode, c_robe, c_cape, c_trim, pat_k, lbl = CHAM_ROLE_CONFIGS[idx]
        px = f"lsg_{s}_{tsuf}"
        p_robe = P(
            c_robe, 0.05,
            bands=[
                B("bottom", 0.0, 0.24, pat_k, c_trim, c_robe, 0.42),
                B("top", 0.0, 0.14, "lsg_eight_spoke", c_trim, c_robe, 0.32),
            ],
            panels=[PN(0.10, 0.90, pat_k, c_trim, c_robe, 0.26)],
            fabric="cloth.brocade.damask",
        )
        p_cape = P(
            c_cape, 0.05,
            bands=[B("bottom", 0.0, 0.28, pat_k, c_trim, c_cape, 0.46)],
            panels=[PN(0.12, 0.88, "lsg_mandala", c_trim, c_cape, 0.24)],
            fabric="cloth.silk.golden_cable" if c_cape == "lsg_gold_leaf" else "cloth.brocade.damask",
        )
        p_trim_m = P(c_trim, 0.04, fabric="metal.paktong.brushed" if c_trim == "lsg_silver_paktong" else ("metal.bronze" if c_trim == "lsg_bronze" else "metal.gold"))
        p_skull = P("lsg_obsidian" if idx in (0, 2, 4, 5) else c_cape, 0.04, fabric="armor.lamellar.urushi")

        # 1. HEAD: Sculpted 3D Carved-Wood & Gilt-Lacquer Mask (`covers_hair=True, covers_face=True`)
        h_parts = build_sculpted_cham_mask_head(px, role_key, p_skull, p_trim_m, P(c_trim, 0.04, fabric="ceramic.mask.porcelain"), crown_mode)
        items.append(_c(cid, f"{px}_mask", f"Sculpted Gilt-Lacquer Cham Mask ({lbl})", "head", h_parts, covers_hair=True, covers_face=True))

        # 2. TORSO: Brocade Robe + Khenja Shoulder-Collar + Ritual Mirror *Melong* Pectoral Disc
        def _melong_extra(trunk_pt: Part, _belt_pt: Part) -> List[Part]:
            p_m, _ = lib.anchor_on_part(trunk_pt, [0.0, -0.22, core.CHEST + 0.012], sink=0.0)
            mel = rosette(f"{px}_melong", np.array([0.0, float(p_m[1]) - 0.004, core.CHEST + 0.012]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.042, p_trim_m, n=16, thick=0.012)
            mel.role = "band"
            mel.no_conform = True
            return [mel]

        t_parts = _build_monastic_robe_torso(px, p_robe, p_cape, p_cape, p_trim_m, p_trim_m, extra_fn=_melong_extra)
        torso_ent = _c(cid, f"{px}_robe", f"Ceremonial Brocade Cham Robe & Melong Mirror ({lbl})", "torso", t_parts)
        items.append(torso_ent)

        # 3. LEGS: Sculpted Brocade / Bone-Apron / Jagged-Lightning / Ragged-Scale Cham Skirt over Silk Trousers
        tr_l, _ = lib.tucked_trousers_and_boots(f"{px}_hose", f"{px}_unused", p_robe, p_obsidian, p_obsidian, bag=0.024)
        n_str = 10 if idx in (2, 4) else 8
        apron_skirts = pf.forged_pteruges_skirt(
            f"{px}_apron",
            p_cape if idx in (2, 4, 8) else p_robe,
            p_trim_m,
            metal_trim_paint=p_trim_m,
            z_bot=core.KNEE - 0.05,
            n_straps=n_str,
            with_tassets=(idx in (2, 6, 7)),
        )
        items.append(_c(cid, f"{px}_skirt", f"Carved Bone & Brocade Cham Dance Apron-Skirts ({lbl})", "legs", tr_l + apron_skirts, legged=True))

        # 4. BACK: Flowing Brocade *Khenja* Dance Cape
        items.append(_c(cid, f"{px}_cape", f"Ceremonial Brocade Khenja Dance Cape ({lbl})", "back",
                        lib.dorsal_cloth_cape(f"{px}_cape", torso_ent, p_cape, z_hem=core.KNEE + 0.02)))

    return items


def build_monastery_specialists_for_sex(s: str) -> List[Dict[str, Any]]:
    """Build `order_clockwork_watchmaker`, `ops_radio_archivist`, upgraded `keeper`, and upgraded `warden` (`24` pieces)."""
    cid = "historians"
    items: List[Dict[str, Any]] = []

    p_saffron = P("lsg_saffron", 0.06, bands=[B("bottom", 0.0, 0.18, "lsg_kesa", "lsg_maroon", "lsg_saffron", 0.32)], fabric="cloth.wool.fulled")
    p_crimson = P("lsg_crimson", 0.05, bands=[B("bottom", 0.0, 0.22, "lsg_procrast", "lsg_brass", "lsg_crimson", 0.36)], fabric="cloth.wool.fulled")
    p_burgundy = P("lsg_burgundy", 0.06, bands=[B("bottom", 0.0, 0.20, "lsg_glyph_band", "lsg_ivory", "lsg_burgundy", 0.30)], panels=[PN(0.12, 0.88, "lsg_labyrinth", "lsg_charcoal", "lsg_burgundy", 0.18)], fabric="cloth.wool")
    p_charcoal = P("lsg_charcoal", 0.06, fabric="cloth.weave.twill")
    p_apron = P("lsg_oiled_leather", 0.05, bands=[B("bottom", 0.0, 0.16, "lsg_procrast", "lsg_brass", "lsg_oiled_leather", 0.24)], fabric="leather.cuir_bouilli")
    p_dark_lthr = P("lsg_dark_leather", 0.05, fabric="leather.polished")
    p_brass = P("lsg_brass", 0.04, fabric="metal.brass")
    p_lamellar = P("lsg_crimson", 0.04, bands=[B("bottom", 0.0, 0.24, "lsg_procrast", "lsg_brass", "lsg_crimson", 0.35)], fabric="armor.lamellar.bronze")
    p_bakelite = P("lsg_bakelite", 0.03, fabric="ceramic.mask.porcelain")
    p_copper = P("lsg_copper", 0.04, fabric="metal.bronze")
    p_lens = P("lsg_cyan_phial", 0.02, fabric="glass.moonglass.leaded")
    p_veil = P("lsg_ivory", 0.05, fabric="cloth.quilted.channel")

    a, b, up, bk, left = head_landmarks_exact()[:5]
    _, _, _, _, _, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    fwd, rgt = -bk, -left
    h_ab = float(np.linalg.norm(b - a))

    # --- A. `order_clockwork_watchmaker` ---
    px = f"lsg_{s}_watchmaker"
    strap_h = crown_band(f"{px}_band", p_dark_lthr, f0=max(f_brow, 0.60), f1=max(f_brow, 0.60) + 0.08, ease=0.017, flare=0.004, rows=4, n=36)
    c_brow = a + up * ((max(f_brow, 0.60) + 0.03) * h_ab)
    t_b = first_hit(c_brow + fwd * 0.26, -fwd, maxd=0.26, bvh=core.BVH)
    r_bf = (0.26 - float(t_b)) if (t_b is not None and 0.04 < (0.26 - t_b) < 0.18) else 0.105
    p_hinge = c_brow + fwd * (r_bf + 0.020) + rgt * 0.034
    loupe_parts: List[Part] = [
        strap_h,
        rosette(f"{px}_loupe_1", p_hinge, fwd, rgt, 0.018, p_brass, n=12, thick=0.014, rigid_joint="Head"),
        rosette(f"{px}_lens_1", p_hinge + fwd * 0.008, fwd, rgt, 0.013, p_lens, n=12, thick=0.006, rigid_joint="Head"),
        rosette(f"{px}_loupe_2", p_hinge + rgt * 0.024 + up * 0.016, fwd * 0.7 + rgt * 0.7, up, 0.015, p_brass, n=12, thick=0.011, rigid_joint="Head"),
        rosette(f"{px}_loupe_3", p_hinge - rgt * 0.068, fwd, rgt, 0.016, p_brass, n=12, thick=0.010, rigid_joint="Head"),
    ]
    items.append(_c(cid, f"{px}_loupe", "Brass Multi-Lens Watchmaker Flip-Loupe Headgear", "head", loupe_parts, covers_hair=False, covers_face=False))

    # Watchmaker Torso: Saffron robe + oiled-leather bib apron overlay + gear/caliper tool-belt pouches
    w_trunk = torso_tube(f"{px}_robe", core.TOP - 0.010, core.WAIST - 0.054, ease=0.020, paint=p_saffron, n=48, rows=20)
    w_slvs = lib.tapered_sleeves(f"{px}_slv", p_saffron, end="wrist", ease=0.017, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(w_trunk, w_slvs)
    w_collar = lib.proud_collar_shawl(f"{px}_neck_strap", 0.098, p_apron, [w_trunk], drop=0.088, clearance=0.010)
    w_baldric = lib.proud_sash_baldric(f"{px}_apron_strap", p_apron, [w_trunk], width=0.064)
    w_belt = lib.proud_waist_belt(f"{px}_tool_belt", core.WAIST - 0.030, core.WAIST + 0.038, p_dark_lthr, [w_trunk, w_baldric])
    fy_w = float(w_belt.P[:, :, 1].min())
    lx_w, rx_w = float(w_belt.P[:, :, 0].max()), float(w_belt.P[:, :, 0].min())
    w_acc: List[Part] = [
        rosette(f"{px}_chrono_dial", np.array([0.0, fy_w - 0.007, core.WAIST + 0.005]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.024, p_brass, n=12, thick=0.012),
        blob(f"{px}_pouch_L", np.array([lx_w + 0.009, -0.022, core.WAIST - 0.032]), (0.030, 0.042, 0.052), p_apron, n=12, rows=6, role="band"),
        blob(f"{px}_pouch_R", np.array([rx_w - 0.009, -0.022, core.WAIST - 0.032]), (0.030, 0.042, 0.052), p_apron, n=12, rows=6, role="band"),
    ]
    for ap in w_acc:
        ap.role = "band"
        ap.no_conform = True
    wt_parts = [w_trunk] + w_slvs + [w_collar, w_baldric, w_belt] + w_acc
    for tp in wt_parts:
        tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.008)
    w_torso = _c(cid, f"{px}_apron", "Saffron Monastic Robe Under Heavy Oiled-Leather Watchmaker Apron", "torso", wt_parts)
    items.append(w_torso)
    items.append(_c(cid, f"{px}_cuffs", "Oiled-Leather & Brass Caliper Watchmaker Wrist-Guards", "gloves",
                    pf.forged_plate_gauntlets(f"{px}_cuffs", p_apron, p_brass, finger_paint=p_dark_lthr, couter=False, f0=0.44)))
    w_tr, w_bt = lib.tucked_trousers_and_boots(f"{px}_trousers", f"{px}_boots", p_charcoal, p_dark_lthr, p_apron, paint_cuff=p_brass, bag=0.018, boot_top=0.38)
    w_bib_skirt = pf.forged_pteruges_skirt(f"{px}_leather_apron", p_apron, p_dark_lthr, metal_trim_paint=p_brass, z_bot=core.KNEE - 0.04, n_straps=6, with_tassets=False)
    items.append(_c(cid, f"{px}_trousers", "Split Oiled-Leather Workshop Apron & Charcoal Trousers", "legs", w_tr + w_bib_skirt, legged=True))
    items.append(_c(cid, f"{px}_boots", "Brass-Buckled Oiled-Leather Watchmaker Boots", "feet", w_bt))
    items.append(_c(cid, f"{px}_case", "Dorsal Brass Pendulum & Mainspring Calibration Case", "back",
                    lib.build_quiver_or_case_back(f"{px}_case", w_torso, p_dark_lthr, p_apron, p_brass, fletch_paint=p_brass, n_projectiles=3, tilt_x=0.08)))

    # --- B. `ops_radio_archivist` ---
    px = f"lsg_{s}_radio"
    c_eye = a + up * (f_eyes * h_ab)
    t_ey = first_hit(c_eye + fwd * 0.26, -fwd, maxd=0.26, bvh=core.BVH)
    r_ef = (0.26 - float(t_ey)) if (t_ey is not None and 0.04 < (0.26 - t_ey) < 0.18) else 0.102
    # Single-ear Bakelite headset arch over crown + left ear receiver cup + brass-rimmed round spectacles!
    arch_pts = [
        a + up * (0.48 * h_ab) - rgt * 0.094,
        a + up * ((f_crown + 0.022) * h_ab) - rgt * 0.055,
        a + up * ((f_crown + 0.030) * h_ab),
        a + up * ((f_crown + 0.022) * h_ab) + rgt * 0.055,
        a + up * (0.56 * h_ab) + rgt * 0.092,
    ]
    p_ear_L = a + up * (0.46 * h_ab) - rgt * 0.096
    rad_h: List[Part] = [
        lib.capped_tube(f"{px}_headband", arch_pts, 0.0065, 0.0065, p_bakelite, n=8, rigid_joint="Head"),
        rosette(f"{px}_bakelite_cup", p_ear_L, -rgt, up, 0.032, p_bakelite, n=14, thick=0.020, rigid_joint="Head"),
        rosette(f"{px}_copper_cap", p_ear_L - rgt * 0.011, -rgt, up, 0.016, p_copper, n=12, thick=0.008, rigid_joint="Head"),
        lib.capped_tube(f"{px}_coil_wire", [p_ear_L - up * 0.024, p_ear_L - up * 0.065 - fwd * 0.015, p_ear_L - up * 0.105 + rgt * 0.018], 0.0045, 0.0040, p_copper, n=6, rigid_joint="Head"),
        rosette(f"{px}_spec_L", c_eye + fwd * (r_ef + 0.018) - rgt * x_eye, fwd, rgt, 0.017, p_brass, n=14, thick=0.004, rigid_joint="Head"),
        rosette(f"{px}_spec_R", c_eye + fwd * (r_ef + 0.018) + rgt * x_eye, fwd, rgt, 0.017, p_brass, n=14, thick=0.004, rigid_joint="Head"),
        lib.capped_tube(f"{px}_spec_bridge", [c_eye + fwd * (r_ef + 0.019) - rgt * 0.014, c_eye + fwd * (r_ef + 0.021) + rgt * 0.014], 0.0025, 0.0025, p_brass, n=6, rigid_joint="Head"),
    ]
    items.append(_c(cid, f"{px}_headset", "Brass-Rimmed Scholar Spectacles & Single-Ear Bakelite Radio Headset", "head", rad_h, covers_hair=False, covers_face=False))

    r_torso = _c(cid, f"{px}_robe", "Deep-Burgundy & Charcoal Radio-Room Operations Scholar Robe", "torso",
                 _build_monastic_robe_torso(px, p_burgundy, p_charcoal, p_dark_lthr, p_dark_lthr, p_copper))
    items.append(r_torso)
    p_ink = P("lsg_ink_stain", 0.06, bands=[B("top", 0.0, 0.25, "lsg_glyph_band", "lsg_burgundy", "lsg_ink_stain", 0.28)], fabric="cloth.cotton.coarse")
    items.append(_c(cid, f"{px}_cuffs", "Ink-Stained Charcoal Archivist Cuffs & Telegrapher Gloves", "gloves",
                    list(full_gloves(f"{px}_cuffs", p_ink, p_charcoal, f0=0.52, ease=0.013))))
    r_tr, r_bt = lib.tucked_trousers_and_boots(f"{px}_trousers", f"{px}_shoes", p_charcoal, p_bakelite, p_dark_lthr, paint_cuff=p_copper, bag=0.016, boot_top=0.32)
    items.append(_c(cid, f"{px}_trousers", "Tailored Charcoal Wool Operations Archivist Trousers", "legs", r_tr, legged=True))
    items.append(_c(cid, f"{px}_shoes", "Insulated Rubber-Soled Operations Archivist Shoes", "feet", r_bt))
    items.append(_c(cid, f"{px}_pack", "Copper-Coil & Cipher-Ledger Radio Dispatch Pack", "back",
                    lib.build_quiver_or_case_back(f"{px}_pack", r_torso, p_dark_lthr, p_bakelite, p_copper, fletch_paint=p_copper, n_projectiles=2, tilt_x=-0.06)))

    # --- C. Upgraded `keeper` (Procrastinator Vault Keepers w/ Pleated Silence-Veil Mouth Cowl!) ---
    px = f"lsg_{s}_keeper"
    k_hood = hood(f"{px}_hood", p_crimson, ease=0.034, ease_low=0.052, open_front=0.90, low=-0.32, rows=14, n=36, peak=0.03, high=1.02)
    k_band = crown_band(f"{px}_seal_band", p_brass, f0=0.62, f1=0.70, ease=0.022, flare=0.006, rows=4, n=36)
    # Outside-in raycast pleated silence-veil covering nose & mouth cleanly (`+20 mm`)!
    R_sv, C_sv = 10, 23
    Q_sv = np.zeros((R_sv, C_sv, 3), dtype=np.float64)
    az_sv = np.linspace(-0.46 * math.pi, 0.46 * math.pi, C_sv)
    for ri in range(R_sv):
        vf = ri / float(R_sv - 1)
        f_c = (f_nose + 0.04) * (1.0 - vf) + (-0.10) * vf
        c_ax = a + up * (f_c * h_ab)
        pleat = 0.0030 * math.cos(vf * 24.0)
        for cj, az in enumerate(az_sv):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_sk = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.112
            Q_sv[ri, cj] = c_ax + d_r * (r_sk + 0.0205 + pleat)
    k_veil = pf.solidify_plate_grid(f"{px}_silence_veil", Q_sv, p_veil, ref_origin=a + up * (0.35 * h_ab), thick=0.0032, rim_lip=0.0012, rigid_joint="Head")
    items.append(_c(cid, f"{px}_cowl", "Crimson Vault Cowl & Pleated Silence-Veil Mouth Shroud", "head", [k_hood, k_band, k_veil], covers_hair=True, covers_face=True))

    k_torso = _c(cid, f"{px}_tunic", "Crimson Monastic Tunic & Heavy Brass Lamellar Vault Pauldrons", "torso",
                 _build_monastic_robe_torso(px, p_crimson, p_lamellar, p_dark_lthr, p_brass, p_brass, with_pauldrons=(p_lamellar, p_brass)))
    items.append(k_torso)
    items.append(_c(cid, f"{px}_bracers", "Reinforced Chased-Brass Vault Keeper Bracers", "gloves",
                    pf.forged_plate_gauntlets(f"{px}_bracers", p_brass, p_crimson, finger_paint=p_dark_lthr, couter=True, f0=0.38)))
    k_tr, k_bt = lib.tucked_trousers_and_boots(f"{px}_tassets", f"{px}_boots", p_crimson, p_dark_lthr, p_crimson, paint_cuff=p_brass, bag=0.018, boot_top=0.42)
    k_skirt = pf.forged_pteruges_skirt(f"{px}_lamellar_skirt", p_lamellar, p_crimson, metal_trim_paint=p_brass, z_bot=core.KNEE - 0.06, n_straps=8, with_tassets=True)
    items.append(_c(cid, f"{px}_tassets", "Crimson-and-Brass Lamellar Vault Skirt & Trousers", "legs", k_tr + k_skirt, legged=True))
    items.append(_c(cid, f"{px}_boots", "Brass-Shod Crimson Vault Keeper Boots", "feet", k_bt))
    items.append(_c(cid, f"{px}_pack", "Lead-Lined Brass Procrastinator Vault Containment Cylinder", "back",
                    lib.build_quiver_or_case_back(f"{px}_pack", k_torso, p_dark_lthr, p_brass, p_crimson, fletch_paint=None, n_projectiles=0, tilt_x=0.0)))

    # --- D. Upgraded `warden` (Drill Ground Wardens w/ Brigandine Pauldrons, Tassets & Forehead Wheel-Band) ---
    px = f"lsg_{s}_warden"
    wd_band = crown_band(f"{px}_wheel_band", p_crimson, f0=max(f_brow, 0.60), f1=max(f_brow, 0.60) + 0.09, ease=0.017, flare=0.006, rows=4, n=38)
    wd_wheel = rosette(f"{px}_brow_wheel", c_brow + fwd * (r_bf + 0.022), fwd, rgt, 0.024, p_brass, n=8, thick=0.010, rigid_joint="Head")
    items.append(_c(cid, f"{px}_band", "Martial Crimson Forehead Band w/ Eight-Spoke Brass Wheel", "head", [wd_band, wd_wheel], covers_hair=False, covers_face=False))

    wd_cuir, wd_ov_fn = pf.forged_cuirass(f"{px}_brig", p_lamellar, trim_paint=p_brass, style="lamellar", ease=0.022)
    wd_slvs = lib.tapered_sleeves(f"{px}_slv", p_crimson, end="wrist", ease=0.017, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(wd_cuir, wd_slvs)
    wd_gorget = pf.forged_gorget(f"{px}_gorget", p_brass, p_lamellar, [wd_cuir])
    wd_pauldrons = pf.forged_pauldrons(f"{px}_pauldrons", p_lamellar, trim_paint=p_brass, lames=5, haute_piece=True, ease=0.028)
    wd_belt = lib.proud_waist_belt(f"{px}_girdle", core.WAIST - 0.028, core.WAIST + 0.036, p_brass, [wd_cuir])
    wdt_parts = gnat._flatten_parts([wd_cuir, wd_slvs, wd_ov_fn(wd_cuir), wd_gorget, wd_pauldrons, wd_belt])
    for tp in wdt_parts:
        if getattr(tp, "P", None) is not None:
            tp.P[..., 2] = np.minimum(tp.P[..., 2], core.TOP - 0.008)
    wd_torso = _c(cid, f"{px}_brigandine", "Sculpted Crimson-and-Brass Brigandine & Lamellar Pauldrons", "torso", wdt_parts)
    items.append(wd_torso)
    items.append(_c(cid, f"{px}_bracers", "Reinforced Fluted Brass Drill-Warden Bracers", "gloves",
                    pf.forged_plate_gauntlets(f"{px}_bracers", p_brass, p_lamellar, finger_paint=p_dark_lthr, couter=True, f0=0.36)))
    wd_tr, wd_bt = lib.tucked_trousers_and_boots(f"{px}_tassets", f"{px}_boots", p_crimson, p_dark_lthr, p_lamellar, paint_cuff=p_brass, bag=0.020, boot_top=0.44)
    wd_tas = pf.forged_pteruges_skirt(f"{px}_waist_tassets", p_lamellar, p_crimson, metal_trim_paint=p_brass, z_bot=core.KNEE - 0.05, n_straps=8, with_tassets=True)
    items.append(_c(cid, f"{px}_tassets", "Sculpted Brigandine Waist Tassets & Tucked Martial Crimson Robes", "legs", wd_tr + wd_tas, legged=True))
    items.append(_c(cid, f"{px}_boots", "Brass-Reinforced Martial Drill-Warden Boots", "feet", wd_bt))
    items.append(_c(cid, f"{px}_cape", "Martial Crimson Mandala-Bordered Warden Mantle", "back",
                    lib.dorsal_cloth_cape(f"{px}_cape", wd_torso, p_crimson, z_hem=core.CROTCH + 0.02)))

    return items


def build_monastery_baseline_5_for_sex(s: str) -> List[Dict[str, Any]]:
    """Upgrade `monk`, `novice`, `elder`, `printer_artisan`, and `abbot_chronicler` to full 6-slot 1K PBR (`30` pieces)."""
    cid = "historians"
    items: List[Dict[str, Any]] = []

    p_saffron = P("lsg_saffron", 0.06, bands=[B("bottom", 0.0, 0.22, "lsg_kesa", "lsg_maroon", "lsg_saffron", 0.36)], panels=[PN(0.10, 0.90, "lsg_kesa", "lsg_ochre_warm", "lsg_saffron", 0.22)], fabric="cloth.wool")
    p_ochre = P("lsg_ochre_warm", 0.07, bands=[B("bottom", 0.0, 0.18, "lsg_glyph_band", "lsg_maroon", "lsg_ochre_warm", 0.28)], fabric="cloth.cotton.coarse")
    p_maroon = P("lsg_maroon", 0.06, bands=[B("bottom", 0.0, 0.22, "lsg_mandala", "lsg_gold_leaf", "lsg_maroon", 0.30)], fabric="cloth.wool.fulled")
    p_elder = P("lsg_maroon_deep", 0.05, bands=[B("bottom", 0.0, 0.26, "lsg_mandala", "lsg_gold_leaf", "lsg_maroon_deep", 0.42)], panels=[PN(0.10, 0.90, "lsg_prayer_wheel", "lsg_gold_leaf", "lsg_maroon_deep", 0.26)], fabric="cloth.brocade.damask")
    p_abbot = P("lsg_saffron_hi", 0.04, bands=[B("bottom", 0.0, 0.28, "lsg_thangka", "lsg_crimson", "lsg_saffron_hi", 0.46)], panels=[PN(0.08, 0.92, "lsg_eight_spoke", "lsg_gold_leaf", "lsg_saffron_hi", 0.34)], fabric="cloth.silk.golden_cable")
    p_printer = P("lsg_ink_stain", 0.06, bands=[B("bottom", 0.0, 0.20, "lsg_glyph_band", "lsg_ivory", "lsg_ink_stain", 0.30)], fabric="cloth.canvas.oiled")
    p_gold = P("lsg_gold_leaf", 0.04, fabric="metal.gold")
    p_brass = P("lsg_brass", 0.04, fabric="metal.brass")
    p_lthr = P("lsg_oiled_leather", 0.05, fabric="leather.cuir_bouilli")
    p_wood = P("lsg_sandalwood", 0.06, fabric="straw.reed.plaited")

    configs = [
        ("monk",    "Longsong Saffron Patchwork Kesa Monk",      p_saffron, p_maroon,  p_maroon,  p_brass, "cord"),
        ("novice",  "Longsong Highland Ochre Novice",            p_ochre,   p_maroon,  p_ochre,   p_lthr,  "cord"),
        ("elder",   "Longsong Mandala-Brocade Senior Elder",     p_elder,   p_saffron, p_gold,    p_gold,  "pandita"),
        ("printer", "Parkhang Woodblock Printer-Artisan",        p_printer, p_maroon,  p_lthr,    p_brass, "cap"),
        ("abbot",   "Longsong High Abbot-Chronicler",            p_abbot,   p_elder,   p_gold,    p_gold,  "mitre"),
    ]
    for tag, lbl, pr_main, pr_sec, pr_belt, pr_met, h_style in configs:
        px = f"lsg_{s}_{tag}"
        if h_style == "cord":
            hp = [crown_band(f"{px}_cord", pr_sec, f0=0.62, f1=0.68, ease=0.015, flare=0.003, rows=3, n=34)]
            ch = False
        elif h_style == "pandita":
            hp = [
                # (down onto the shoulders, and the throat under the face cut closed: the owner's review of 2026-12-14, "hood
                # does not quite connect"; at low -0.34 it ended on the neck above the robe's collar)
                hood(f"{px}_pandita_lappets", p_saffron, ease=0.032, ease_low=0.050, open_front=0.96, low=-0.48, rows=12, n=36, peak=0.08, high=1.08),
                hood_throat(f"{px}_pandita_throat", p_saffron, ease_low=0.050, open_front=0.96, low=-0.48),
                crown_band(f"{px}_pandita_rim", p_gold, f0=0.62, f1=0.70, ease=0.020, flare=0.006, rows=4, n=36),
            ]
            ch = True
        elif h_style == "cap":
            hp = [tower_hat(f"{px}_cap", 0.095, lambda t: 1.0 - 0.14 * t, p_printer, f=0.64, ease=0.016, rows=8, n=34)]
            ch = True
        else:
            hp = [
                tower_hat(f"{px}_mitre", 0.175, lambda t: 1.0 + 0.14 * math.sin(t * math.pi) - 0.25 * (t ** 1.6), p_abbot, f=0.62, ease=0.017, rows=11, n=36),
                crown_band(f"{px}_mitre_diadem", p_gold, f0=0.60, f1=0.70, ease=0.021, flare=0.010, rows=4, n=36),
            ]
            ch = True
        items.append(_c(cid, f"{px}_head", f"{lbl} Headgear", "head", hp, covers_hair=ch, covers_face=False))

        t_ent = _c(cid, f"{px}_robe", f"{lbl} Robe", "torso", _build_monastic_robe_torso(px, pr_main, pr_sec, pr_sec, pr_belt, pr_met))
        items.append(t_ent)

        glv_cuff = pr_main if tag == "printer" else pr_sec
        glv_p = list(full_gloves(f"{px}_wraps", glv_cuff, pr_sec, f0=0.56, ease=0.013))
        items.append(_c(cid, f"{px}_gloves", f"{lbl} Cuffs & Wrist-Wraps", "gloves", glv_p))

        tr_p, bt_p = lib.tucked_trousers_and_boots(f"{px}_legs", f"{px}_feet", pr_sec, p_lthr, pr_main if tag == "abbot" else p_lthr, paint_cuff=pr_met, bag=0.022, boot_top=0.38)
        sk_p = pf.forged_pteruges_skirt(f"{px}_skirt", pr_main if tag != "novice" else pr_sec, pr_sec, metal_trim_paint=pr_met, z_bot=core.KNEE - 0.06, n_straps=8, with_tassets=False)
        items.append(_c(cid, f"{px}_legs", f"{lbl} Monastic Lower Robe & Leggings", "legs", tr_p + sk_p, legged=True))
        items.append(_c(cid, f"{px}_feet", f"{lbl} Highland Monastic Footwear", "feet", bt_p))

        if tag in ("printer", "novice"):
            bk_p = lib.build_quiver_or_case_back(f"{px}_back", t_ent, p_lthr, p_wood, pr_met, fletch_paint=p_wood if tag == "printer" else None, n_projectiles=3 if tag == "printer" else 0, tilt_x=0.06)
        else:
            bk_p = lib.dorsal_cloth_cape(f"{px}_back", t_ent, pr_sec if tag != "abbot" else p_abbot, z_hem=core.KNEE + 0.04)
        items.append(_c(cid, f"{px}_back", f"{lbl} Mantle / Frame", "back", bk_p))

    return items


def build_xanadu_and_geomancer_4_for_sex(s: str) -> List[Dict[str, Any]]:
    """Build `rare_deviser_theodiga`, `pilgrim_festival_longsong`, `qiblai_prismatic_delegate`, and zero-iron `shingkha_lodge_geomancer` (`24` pieces)."""
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_landmarks_exact()[:5]
    _, _, _, _, _, _f_nose, _f_eyes, f_brow, _f_crown, x_eye = head_landmarks_exact()
    fwd, rgt = -bk, -left
    h_ab = float(np.linalg.norm(b - a))
    c_brow = a + up * ((max(f_brow, 0.60) + 0.04) * h_ab)
    t_b = first_hit(c_brow + fwd * 0.26, -fwd, maxd=0.26, bvh=core.BVH)
    r_bf = (0.26 - float(t_b)) if (t_b is not None and 0.04 < (0.26 - t_b) < 0.18) else 0.105

    p_brass = P("lsg_brass", 0.04, fabric="metal.brass")
    p_gold = P("lsg_gold_leaf", 0.04, fabric="metal.gold")
    p_bronze = P("lsg_bronze", 0.04, fabric="metal.bronze")
    p_lthr = P("lsg_oiled_leather", 0.05, fabric="leather.cuir_bouilli")
    p_dark_lthr = P("lsg_dark_leather", 0.05, fabric="leather.polished")

    # --- 1. `rare_deviser_theodiga` (`xanadu`) ---
    px = f"lsg_{s}_deviser"
    p_dev_coat = P("lsg_void_indigo", 0.05, bands=[B("bottom", 0.0, 0.24, "lsg_zellige", "lsg_brass", "lsg_void_indigo", 0.38)], panels=[PN(0.10, 0.90, "lsg_op_arcs", "lsg_cyan_phial", "lsg_void_indigo", 0.24)], fabric="cloth.velvet.cut")
    p_smoked = P("lsg_smoked_lens", 0.02, fabric="glass.moonglass.leaded")
    # Eccentric 3-tier stepped geometric Theodiga cap + smoked-glass brass goggles!
    stepped_cap = tower_hat(f"{px}_step_cap", 0.165, lambda t: (1.04 if t < 0.34 else (0.84 if t < 0.68 else 0.62)), p_dev_coat, f=0.62, ease=0.017, rows=12, n=8)
    gog_band = crown_band(f"{px}_gog_strap", p_dark_lthr, f0=0.62, f1=0.69, ease=0.021, flare=0.004, rows=4, n=36)
    dev_h: List[Part] = [stepped_cap, gog_band]
    for sgn_g, tg in ((-1.0, "L"), (1.0, "R")):
        pg = c_brow + fwd * (r_bf + 0.022) + rgt * (sgn_g * x_eye * 1.05)
        dev_h.append(rosette(f"{px}_grim_{tg}", pg, fwd, rgt, 0.019, p_brass, n=12, thick=0.010, rigid_joint="Head"))
        dev_h.append(rosette(f"{px}_glens_{tg}", pg + fwd * 0.006, fwd, rgt, 0.014, p_smoked, n=12, thick=0.006, rigid_joint="Head"))
    items.append(_c("xanadu", f"{px}_cap", "Eccentric Stepped Geometric Theodiga Cap & Smoked-Glass Goggles", "head", dev_h, covers_hair=True, covers_face=False))

    dev_torso = _c(
        "xanadu", f"{px}_coat", "Asymmetric Theodiga Artificer Coat & Glowing Phial Bandolier", "torso",
        _build_monastic_robe_torso(px, p_dev_coat, p_lthr, p_lthr, p_brass, p_brass, stole_fn=make_reagent_bandolier_pbr_fn()),
    )
    items.append(dev_torso)
    items.append(_c("xanadu", f"{px}_gloves", "Singed-Leather & Brass-Ringed Theodiga Deviser Gauntlets", "gloves",
                    pf.forged_plate_gauntlets(f"{px}_gloves", p_lthr, p_brass, finger_paint=p_dark_lthr, couter=False, f0=0.40)))
    dv_tr, dv_bt = lib.tucked_trousers_and_boots(f"{px}_breeches", f"{px}_boots", p_dev_coat, p_dark_lthr, p_lthr, paint_cuff=p_brass, bag=0.020, boot_top=0.42)
    dv_sk = pf.forged_pteruges_skirt(f"{px}_coat_skirts", p_dev_coat, p_lthr, metal_trim_paint=p_brass, z_bot=core.KNEE - 0.06, n_straps=7, with_tassets=False)
    items.append(_c("xanadu", f"{px}_breeches", "Asymmetric Geometric-Trimmed Artificer Coat-Skirts & Breeches", "legs", dv_tr + dv_sk, legged=True))
    items.append(_c("xanadu", f"{px}_boots", "Brass-Buckled Acid-Proof Theodiga Artificer Boots", "feet", dv_bt))
    items.append(_c("xanadu", f"{px}_apparatus", "Brass & Moonglass Alchemical Condenser Rack", "back",
                    lib.build_quiver_or_case_back(f"{px}_apparatus", dev_torso, p_dark_lthr, p_brass, p_smoked, fletch_paint=p_smoked, n_projectiles=3, tilt_x=-0.08)))

    # --- 2. `pilgrim_festival_longsong` (`xanadu`) ---
    px = f"lsg_{s}_pilgrim"
    p_yak = P("lsg_yak_wool", 0.08, bands=[B("bottom", 0.0, 0.22, "lsg_pangden", "lsg_saffron", "lsg_yak_wool", 0.42)], fabric="fur.yak")
    p_chuba = P("lsg_maroon", 0.07, bands=[B("bottom", 0.0, 0.26, "lsg_pangden", "lsg_turquoise", "lsg_maroon", 0.46)], panels=[PN(0.15, 0.85, "lsg_pangden", "lsg_saffron", "lsg_maroon", 0.30)], fabric="cloth.wool.fulled")
    p_rattan = P("lsg_rattan_reed", 0.07, fabric="straw.reed.plaited")
    p_turq = P("lsg_turquoise", 0.04, fabric="beads.glass")

    pil_h = [
        tower_hat(f"{px}_felt_crown", 0.11, lambda t: 1.0 - 0.22 * t, p_chuba, f=0.63, ease=0.017, rows=8, n=36),
        crown_band(f"{px}_yak_brim", p_yak, f0=0.60, f1=0.71, ease=0.024, flare=0.010, rows=4, n=36),
    ]
    items.append(_c("xanadu", f"{px}_hat", "Yak-Fur Trimmed Highland Festival Pilgrim Hat", "head", pil_h, covers_hair=True, covers_face=False))
    pil_torso = _c("xanadu", f"{px}_chuba", "Weathered Yak-Wool Travel Cloak Over Striped Highland Chuba", "torso",
                   _build_monastic_robe_torso(px, p_chuba, p_yak, p_yak, p_lthr, p_turq))
    items.append(pil_torso)
    # Mala prayer-bead wrist wrap over woollen pilgrim wraps!
    pil_glv = list(full_gloves(f"{px}_wraps", p_yak, p_yak, f0=0.58, ease=0.013))
    for side_nm in (L, R):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        pil_glv.append(limb_tube(f"{px}_mala_{side_nm[0]}", None, None, 0.019, p_turq, n=18, rows=4, path=[ej + (hj - ej) * 0.72, ej + (hj - ej) * 0.88], bvh=core.BVH_A, role="sleeve", side=side_nm[0]))
    items.append(_c("xanadu", f"{px}_mala", "Coiled 108-Bead Sandalwood & Turquoise Mala Wrist-Wraps", "gloves", pil_glv))
    pl_tr, pl_bt = lib.tucked_trousers_and_boots(f"{px}_trousers", f"{px}_lham", p_yak, p_lthr, p_chuba, paint_cuff=p_turq, bag=0.024, boot_top=0.42)
    pl_sk = pf.forged_pteruges_skirt(f"{px}_pangden_apron", p_chuba, p_yak, metal_trim_paint=p_brass, z_bot=core.KNEE - 0.06, n_straps=6, with_tassets=False)
    items.append(_c("xanadu", f"{px}_trousers", "Striped Pangden Apron & Warm Highland Pilgrim Trousers", "legs", pl_tr + pl_sk, legged=True))
    items.append(_c("xanadu", f"{px}_lham", "Embroidered Yak-Hide & Woven Wool Highland Lham Boots", "feet", pl_bt))
    # Woven rattan back-basket w/ rolled yak-wool bedroll on top!
    pad_b, oc_b = lib.dorsal_pack_pad(f"{px}_basket", pil_torso, p_yak, w_pad=0.17, h_pad=0.20, z_center=core.CHEST + 0.010)
    basket_body = lib.capped_tube(f"{px}_rattan_basket", [oc_b + np.array([0.0, 0.032, -0.14]), oc_b + np.array([0.0, 0.036, 0.0]), oc_b + np.array([0.0, 0.042, 0.14])], 0.072, 0.088, p_rattan, n=16, rigid_joint="Spine2")
    basket_body.no_conform = True
    bedroll = lib.capped_tube(f"{px}_bedroll", [oc_b + np.array([-0.11, 0.042, 0.165]), oc_b + np.array([0.0, 0.046, 0.168]), oc_b + np.array([0.11, 0.042, 0.165])], 0.042, 0.042, p_yak, n=12, rigid_joint="Spine2")
    bedroll.no_conform = True
    items.append(_c("xanadu", f"{px}_basket", "Woven Rattan Pilgrim Back-Basket w/ Rolled Yak-Wool Bedroll", "back", [pad_b, basket_body, bedroll]))

    # --- 3. `qiblai_prismatic_delegate` (`xanadu`) ---
    px = f"lsg_{s}_delegate"
    p_ivory_k = P("lsg_ivory", 0.04, bands=[B("bottom", 0.0, 0.26, "lsg_eight_spoke", "lsg_gold_leaf", "lsg_ivory", 0.40)], panels=[PN(0.08, 0.92, "lsg_wheel_broc", "lsg_gold_leaf", "lsg_ivory", 0.26)], fabric="cloth.silk.golden_cable")
    del_h = [
        tower_hat(f"{px}_mitre", 0.165, lambda t: 0.98 + 0.10 * math.sin(t * math.pi) - 0.22 * t, p_ivory_k, f=0.62, ease=0.017, rows=10, n=36),
        crown_band(f"{px}_crown", p_gold, f0=0.60, f1=0.70, ease=0.022, flare=0.011, rows=4, n=36),
    ]
    items.append(_c("xanadu", f"{px}_crown", "Gilded Eight-Spoke Qiblai Prismatic Envoy Mitre-Crown", "head", del_h, covers_hair=True, covers_face=False))
    del_torso = _c(
        "xanadu", f"{px}_khalat", "Ivory-Gold Khalat w/ Eight-Color Prismatic Diplomatic Stole", "torso",
        _build_monastic_robe_torso(px, p_ivory_k, p_gold, p_ivory_k, p_gold, p_gold, stole_fn=make_prismatic_8_stole_pbr_fn()),
    )
    items.append(del_torso)
    items.append(_c("xanadu", f"{px}_cuffs", "Gold-Bullion & Prismatic Silk Envoy Cuffs", "gloves",
                    pf.forged_plate_gauntlets(f"{px}_cuffs", p_ivory_k, p_gold, finger_paint=p_ivory_k, couter=False, f0=0.44)))
    dl_tr, dl_bt = lib.tucked_trousers_and_boots(f"{px}_robes", f"{px}_lham", p_ivory_k, p_gold, p_ivory_k, paint_cuff=p_gold, bag=0.022, boot_top=0.40)
    items.append(_c("xanadu", f"{px}_robes", "Ivory Shot-Silk Prismatic Envoy Court Under-Robes", "legs", dl_tr, legged=True))
    items.append(_c("xanadu", f"{px}_lham", "Gilded White-Kidskin & Brocade Envoy Lham Boots", "feet", dl_bt))
    items.append(_c("xanadu", f"{px}_mantle", "Eight-Spoke Gold & Ivory Diplomatic Envoy Mantle", "back",
                    lib.dorsal_cloth_cape(f"{px}_mantle", del_torso, p_ivory_k, z_hem=core.KNEE + 0.03)))

    # --- 4. `shingkha_lodge_geomancer` (`geomancers`, STRICT 100% ZERO FERROUS IRON!) ---
    px = f"lsg_{s}_shingkha"
    p_geo_ochre = P("lsg_ochre_warm", 0.06, bands=[B("bottom", 0.0, 0.24, "lsg_trencadis", "lsg_cobalt", "lsg_ochre_warm", 0.44), B("top", 0.0, 0.14, "lsg_geo_strata", "lsg_brass", "lsg_ochre_warm", 0.34)], panels=[PN(0.12, 0.88, "lsg_geo_strata", "lsg_cobalt", "lsg_ochre_warm", 0.22)], fabric="cloth.wool.fulled")
    p_geo_cobalt = P("lsg_cobalt", 0.05, bands=[B("bottom", 0.0, 0.22, "lsg_trencadis", "lsg_ochre_warm", "lsg_cobalt", 0.42)], fabric="cloth.bazin.damask")
    p_neph = P("lsg_nephrite", 0.04, fabric="shell.nacre")

    # Wide woven bamboo/reed conical highland sun-hat + cobalt mosaic crown-band
    sh_h = [
        conical_hat(f"{px}_bamboo_hat", p_rattan, f_base=0.68, f_top=1.28, r_base=0.29, r_top=0.014, rows=10, n=38),
        crown_band(f"{px}_mosaic_band", p_geo_cobalt, f0=0.62, f1=0.71, ease=0.018, flare=0.006, rows=4, n=38),
    ]
    items.append(_c("geomancers", f"{px}_hat", "Wide Woven Bamboo Highland Sun-Hat w/ Cobalt Mosaic Band", "head", sh_h, covers_hair=True, covers_face=False, zero_iron=True))

    # Hanging brass sighting-bob plumb-weights anchored directly onto belt (`0.0` iron, `0.0 mm` float!)
    def _plumb_bobs_extra(_tr_pt: Part, belt_pt: Part) -> List[Part]:
        fy_g = float(belt_pt.P[:, :, 1].min())
        bobs: List[Part] = []
        for kb, xb in enumerate((-0.055, 0.055)):
            p_anch, n_anch = lib.anchor_on_part(belt_pt, [xb, fy_g, core.WAIST + 0.008], sink=0.003)
            p_top_b = p_anch + n_anch * 0.002
            p_bot_b = p_top_b + n_anch * 0.008 + np.array([0.0, 0.0, -0.078])
            ch_b = lib.capped_tube(f"{px}_plumb_chain_{kb}", [p_top_b, 0.5 * (p_top_b + p_bot_b), p_bot_b], 0.0050, 0.011, p_brass, n=8)
            ch_b.role = "band"
            ch_b.no_conform = True
            bobs.append(ch_b)
        return bobs

    sh_torso = _c(
        "geomancers", f"{px}_tunic", "Ochre & Cobalt-Mosaic Highland Tunic w/ Brass Sighting-Bob Chains", "torso",
        _build_monastic_robe_torso(px, p_geo_ochre, p_geo_cobalt, p_geo_cobalt, p_bronze, p_neph, extra_fn=_plumb_bobs_extra),
        zero_iron=True,
    )
    items.append(sh_torso)
    items.append(_c("geomancers", f"{px}_bracers", "Zero-Iron Tin-Bronze & Tooled Leather Surveyor Bracers", "gloves",
                    pf.forged_plate_gauntlets(f"{px}_bracers", p_bronze, p_geo_cobalt, finger_paint=p_lthr, couter=False, f0=0.42), zero_iron=True))
    sh_tr, sh_bt = lib.tucked_trousers_and_boots(f"{px}_trousers", f"{px}_boots", p_geo_cobalt, p_lthr, p_geo_ochre, paint_cuff=p_bronze, bag=0.020, boot_top=0.40)
    sh_sk = pf.forged_pteruges_skirt(f"{px}_layered_hem", p_geo_ochre, p_geo_cobalt, metal_trim_paint=p_bronze, z_bot=core.KNEE - 0.06, n_straps=8, with_tassets=False)
    items.append(_c("geomancers", f"{px}_trousers", "Cobalt-Mosaic & Ochre Highland Geomancer Trousers", "legs", sh_tr + sh_sk, legged=True, zero_iron=True))
    items.append(_c("geomancers", f"{px}_boots", "Brass-Cleated Highland Yak-Leather Geomancer Boots", "feet", sh_bt, zero_iron=True))
    items.append(_c("geomancers", f"{px}_pack", "Bamboo Sighting-Rod & Tin-Bronze Alidade Survey Case", "back",
                    lib.build_quiver_or_case_back(f"{px}_pack", sh_torso, p_lthr, p_rattan, p_bronze, fletch_paint=p_rattan, n_projectiles=3, tilt_x=0.10), zero_iron=True))

    return items


# ===========================================================================================================
# 6. `tier_patches` ASSEMBLY (HISTORIANS + XANADU + GEOMANCERS + 7 EXTRAPLANAR VAULT ENTITIES)
# ===========================================================================================================

def build_all_longsong_tier_patches() -> List[Dict[str, Any]]:
    """Build all `29` non-destructive `tier_patches` (`18` historians, `3` xanadu, `1` geomancers, `7` extraplanar)."""
    hist_src = json.loads((HERE / "out" / "historians_arms_fits_manifest.json").read_text(encoding="utf-8"))["people"]
    hist_w = {str(tid): float(w) for tid, w in hist_src["tiers"]}
    hist_lbl = hist_src.get("tier_labels", {})

    def _cham_outf(s: str, tsuf: str, glv_tag: str, ft_tag: str, hold: Dict[str, str]) -> Dict[str, Any]:
        return {
            "head": f"lsg_{s}_{tsuf}_mask",
            "torso": f"lsg_{s}_{tsuf}_robe",
            "gloves": f"lsg_{s}_{glv_tag}",
            "legs": f"lsg_{s}_{tsuf}_skirt",
            "feet": f"lsg_{s}_{ft_tag}",
            "back": f"lsg_{s}_{tsuf}_cape",
            "hold": hold,
        }

    patches: List[Dict[str, Any]] = [
        # --- Upgraded Default `"cham"` + 8 Masked Cataclysm Cham Dancer Sets (`historians`) ---
        {
            "people_id": "historians", "tier_id": "cham", "share": hist_w["cham"],
            "label": str(hist_lbl.get("cham", "Courtyard Dharmapala Masked Cham Dancer")),
            "male": _cham_outf("m", "cham_00", "cham_gilt_cuffs", "cham_gilt_lham", {"R": "lsg_cham_phurba_dagger", "L": "lsg_cham_damaru_drum"}),
            "female": _cham_outf("f", "cham_00", "cham_gilt_cuffs", "cham_gilt_lham", {"R": "lsg_cham_phurba_dagger", "L": "lsg_cham_damaru_drum"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_01_sky_watcher", "share": 0.008000,
            "label": "Cataclysm Cham Act I · Sky-Watcher (12-Ray Gilt Sun Mask)",
            "male": _cham_outf("m", "cham_01", "cham_gilt_cuffs", "cham_gilt_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_cham_rolmo_cymbals"}),
            "female": _cham_outf("f", "cham_01", "cham_gilt_cuffs", "cham_gilt_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_cham_rolmo_cymbals"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_02_shatterer", "share": 0.008000,
            "label": "Cataclysm Cham Act II · The Shatterer (Split Obsidian-Vermilion 5-Skull Mask)",
            "male": _cham_outf("m", "cham_02", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_phurba_dagger", "L": "lsg_cham_damaru_drum"}),
            "female": _cham_outf("f", "cham_02", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_phurba_dagger", "L": "lsg_cham_damaru_drum"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_03_lesser_throne_herald", "share": 0.008000,
            "label": "Cataclysm Cham Act II · Lesser Throne Herald (Ash-Crowned Three-Eyed Mask)",
            "male": _cham_outf("m", "cham_03", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_dungchen_horn"}),
            "female": _cham_outf("f", "cham_03", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_dungchen_horn"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_04_rift_beast_horn", "share": 0.008000,
            "label": "Cataclysm Cham Act III · Horned Rift-Beast (Bronze-Horned Void Effigy)",
            "male": _cham_outf("m", "cham_04", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_phurba_dagger", "L": "lsg_cham_rolmo_cymbals"}),
            "female": _cham_outf("f", "cham_04", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_phurba_dagger", "L": "lsg_cham_rolmo_cymbals"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_05_rift_beast_fang", "share": 0.008000,
            "label": "Cataclysm Cham Act III · Fanged Rift-Beast (Five-Eyed Tusked Effigy)",
            "male": _cham_outf("m", "cham_05", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_cham_damaru_drum"}),
            "female": _cham_outf("f", "cham_05", "cham_wrath_bracers", "cham_wrath_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_cham_damaru_drum"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_06_chrono_binder_east", "share": 0.008000,
            "label": "Cataclysm Cham Act IV · East Chrono-Binder (Gilt Eight-Spoke Wheel-Halo)",
            "male": _cham_outf("m", "cham_06", "cham_chrono_bracers", "cham_gilt_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_mini_procrastinator_pack"}),
            "female": _cham_outf("f", "cham_06", "cham_chrono_bracers", "cham_gilt_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_mini_procrastinator_pack"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_07_chrono_binder_west", "share": 0.008000,
            "label": "Cataclysm Cham Act IV · West Chrono-Binder (Silver-Brass Nested Gear-Halo)",
            "male": _cham_outf("m", "cham_07", "cham_chrono_bracers", "cham_gilt_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_cham_rolmo_cymbals"}),
            "female": _cham_outf("f", "cham_07", "cham_chrono_bracers", "cham_gilt_lham", {"R": "lsg_cham_dorje_vajra", "L": "lsg_cham_rolmo_cymbals"}),
        },
        {
            "people_id": "historians", "tier_id": "cham_08_chronicler_of_vows", "share": 0.008000,
            "label": "Cataclysm Cham Act V · Chronicler of Vows (Serene Ivory Bodhisattva Mask)",
            "male": _cham_outf("m", "cham_08", "cham_gilt_cuffs", "cham_vow_lham", {"R": "xan_hand_mani_wheel", "L": "hist_pecha_sutra_bundle"}),
            "female": _cham_outf("f", "cham_08", "cham_gilt_cuffs", "cham_vow_lham", {"R": "xan_hand_mani_wheel", "L": "hist_pecha_sutra_bundle"}),
        },

        # --- Monastery Specialists & Upgraded Keepers/Wardens (`historians`) ---
        {
            "people_id": "historians", "tier_id": "order_clockwork_watchmaker", "share": 0.025000,
            "label": "Longsong Order Artisan & Procrastinator Clockwork Watchmaker",
            "male": {
                "head": "lsg_m_watchmaker_loupe", "torso": "lsg_m_watchmaker_apron", "gloves": "lsg_m_watchmaker_cuffs",
                "legs": "lsg_m_watchmaker_trousers", "feet": "lsg_m_watchmaker_boots", "back": "lsg_m_watchmaker_case",
                "hold": {"R": "hist_gimbal_hourglass", "L": "lsg_mini_procrastinator_pack"},
            },
            "female": {
                "head": "lsg_f_watchmaker_loupe", "torso": "lsg_f_watchmaker_apron", "gloves": "lsg_f_watchmaker_cuffs",
                "legs": "lsg_f_watchmaker_trousers", "feet": "lsg_f_watchmaker_boots", "back": "lsg_f_watchmaker_case",
                "hold": {"R": "hist_gimbal_hourglass", "L": "lsg_mini_procrastinator_pack"},
            },
        },
        {
            "people_id": "historians", "tier_id": "ops_radio_archivist", "share": 0.025000,
            "label": "Longsong Radio Room & Operations Cipher-Archivist",
            "male": {
                "head": "lsg_m_radio_headset", "torso": "lsg_m_radio_robe", "gloves": "lsg_m_radio_cuffs",
                "legs": "lsg_m_radio_trousers", "feet": "lsg_m_radio_shoes", "back": "lsg_m_radio_pack",
                "hold": {"R": "soundgrid_stylus", "L": "azure_wax_tablet_diptych"},
            },
            "female": {
                "head": "lsg_f_radio_headset", "torso": "lsg_f_radio_robe", "gloves": "lsg_f_radio_cuffs",
                "legs": "lsg_f_radio_trousers", "feet": "lsg_f_radio_shoes", "back": "lsg_f_radio_pack",
                "hold": {"R": "soundgrid_stylus", "L": "azure_wax_tablet_diptych"},
            },
        },
        {
            "people_id": "historians", "tier_id": "keeper", "share": hist_w["keeper"],
            "label": str(hist_lbl.get("keeper", "Procrastinator Vault Silence-Veil Keeper")),
            "male": {
                "head": "lsg_m_keeper_cowl", "torso": "lsg_m_keeper_tunic", "gloves": "lsg_m_keeper_bracers",
                "legs": "lsg_m_keeper_tassets", "feet": "lsg_m_keeper_boots", "back": "lsg_m_keeper_pack",
                "hold": {"R": "msh_hist_procrastinator_staff"},
            },
            "female": {
                "head": "lsg_f_keeper_cowl", "torso": "lsg_f_keeper_tunic", "gloves": "lsg_f_keeper_bracers",
                "legs": "lsg_f_keeper_tassets", "feet": "lsg_f_keeper_boots", "back": "lsg_f_keeper_pack",
                "hold": {"R": "msh_hist_procrastinator_staff"},
            },
        },
        {
            "people_id": "historians", "tier_id": "warden", "share": hist_w["warden"],
            "label": str(hist_lbl.get("warden", "Longsong Drill Ground Brigandine Warden")),
            "male": {
                "head": "lsg_m_warden_band", "torso": "lsg_m_warden_brigandine", "gloves": "lsg_m_warden_bracers",
                "legs": "lsg_m_warden_tassets", "feet": "lsg_m_warden_boots", "back": "lsg_m_warden_cape",
                "hold": {"R": "msh_hist_scripture_iron_scroll_mace", "L": "msh_hist_mandala_buckler"},
            },
            "female": {
                "head": "lsg_f_warden_band", "torso": "lsg_f_warden_brigandine", "gloves": "lsg_f_warden_bracers",
                "legs": "lsg_f_warden_tassets", "feet": "lsg_f_warden_boots", "back": "lsg_f_warden_cape",
                "hold": {"R": "msh_hist_scripture_iron_scroll_mace", "L": "msh_hist_mandala_buckler"},
            },
        },
    ]

    # --- Upgraded 5 Baseline Longsong Crowd Tiers (`monk`, `novice`, `elder`, `printer_artisan`, `abbot_chronicler`) ---
    baseline_5 = [
        ("monk",             "monk",    {"R": "xan_hand_mani_wheel", "L": "hist_pecha_sutra_bundle"}, {}),
        ("novice",           "novice",  {"R": "oidong_butter_tea_bowl", "L": "hist_pecha_sutra_bundle"}, {}),
        ("elder",            "elder",   {"R": "oidong_butter_tea_bowl", "L": "hist_pecha_sutra_bundle"}, {}),
        ("printer_artisan",  "printer", {"R": "hist_ink_brayer", "L": "hist_woodblock_matrix"}, {}),
        ("abbot_chronicler", "abbot",   {"R": "soundgrid_stylus", "L": "hist_pecha_sutra_bundle"}, {"type": "important_npc"}),
    ]
    for tid, tag, hld, ex_meta in baseline_5:
        patches.append({
            "people_id": "historians", "tier_id": tid, "share": hist_w[tid],
            "label": str(hist_lbl.get(tid, tid)),
            "male": {
                "head": f"lsg_m_{tag}_head", "torso": f"lsg_m_{tag}_robe", "gloves": f"lsg_m_{tag}_gloves",
                "legs": f"lsg_m_{tag}_legs", "feet": f"lsg_m_{tag}_feet", "back": f"lsg_m_{tag}_back",
                "hold": copy.deepcopy(hld), **ex_meta,
            },
            "female": {
                "head": f"lsg_f_{tag}_head", "torso": f"lsg_f_{tag}_robe", "gloves": f"lsg_f_{tag}_gloves",
                "legs": f"lsg_f_{tag}_legs", "feet": f"lsg_f_{tag}_feet", "back": f"lsg_f_{tag}_back",
                "hold": copy.deepcopy(hld), **ex_meta,
            },
        })

    # --- Xanadu Specialist, Pilgrim & Qiblai Prismatic Delegate (`xanadu`) + Shingkha Geomancer (`geomancers`) ---
    patches.extend([
        {
            "people_id": "xanadu", "tier_id": "rare_deviser_theodiga", "share": 0.018000,
            "label": "Rare Deviser of Theodiga · Alchemical Artificer",
            "male": {
                "head": "lsg_m_deviser_cap", "torso": "lsg_m_deviser_coat", "gloves": "lsg_m_deviser_gloves",
                "legs": "lsg_m_deviser_breeches", "feet": "lsg_m_deviser_boots", "back": "lsg_m_deviser_apparatus",
                "hold": {"R": "crimson_speculum_spyglass", "L": "xan_mint_assay_balance"},
            },
            "female": {
                "head": "lsg_f_deviser_cap", "torso": "lsg_f_deviser_coat", "gloves": "lsg_f_deviser_gloves",
                "legs": "lsg_f_deviser_breeches", "feet": "lsg_f_deviser_boots", "back": "lsg_f_deviser_apparatus",
                "hold": {"R": "crimson_speculum_spyglass", "L": "xan_mint_assay_balance"},
            },
        },
        {
            "people_id": "xanadu", "tier_id": "pilgrim_festival_longsong", "share": 0.022000,
            "label": "Longsong Highland Yak-Wool & Rattan-Basket Festival Pilgrim",
            "male": {
                "head": "lsg_m_pilgrim_hat", "torso": "lsg_m_pilgrim_chuba", "gloves": "lsg_m_pilgrim_mala",
                "legs": "lsg_m_pilgrim_trousers", "feet": "lsg_m_pilgrim_lham", "back": "lsg_m_pilgrim_basket",
                "hold": {"R": "xan_hand_mani_wheel"},
            },
            "female": {
                "head": "lsg_f_pilgrim_hat", "torso": "lsg_f_pilgrim_chuba", "gloves": "lsg_f_pilgrim_mala",
                "legs": "lsg_f_pilgrim_trousers", "feet": "lsg_f_pilgrim_lham", "back": "lsg_f_pilgrim_basket",
                "hold": {"R": "xan_hand_mani_wheel"},
            },
        },
        {
            "people_id": "xanadu", "tier_id": "qiblai_prismatic_delegate", "share": 0.015000,
            "label": "Qiblai Seven-Sister Eight-Color Prismatic Diplomatic Envoy",
            "male": {
                "head": "lsg_m_delegate_crown", "torso": "lsg_m_delegate_khalat", "gloves": "lsg_m_delegate_cuffs",
                "legs": "lsg_m_delegate_robes", "feet": "lsg_m_delegate_lham", "back": "lsg_m_delegate_mantle",
                "hold": {"R": "qiblai_decree_prism_scepter", "L": "qiblai_soundgrid_prayer_scroll"},
            },
            "female": {
                "head": "lsg_f_delegate_crown", "torso": "lsg_f_delegate_khalat", "gloves": "lsg_f_delegate_cuffs",
                "legs": "lsg_f_delegate_robes", "feet": "lsg_f_delegate_lham", "back": "lsg_f_delegate_mantle",
                "hold": {"R": "qiblai_decree_prism_scepter", "L": "qiblai_soundgrid_prayer_scroll"},
            },
        },
        {
            "people_id": "geomancers", "tier_id": "shingkha_lodge_geomancer", "share": 0.030000,
            "label": "Shingkha Lodge Yuni Highland Geomancer (Zero-Iron)",
            "male": {
                "head": "lsg_m_shingkha_hat", "torso": "lsg_m_shingkha_tunic", "gloves": "lsg_m_shingkha_bracers",
                "legs": "lsg_m_shingkha_trousers", "feet": "lsg_m_shingkha_boots", "back": "lsg_m_shingkha_pack",
                "hold": {"L": "geo_lodestone_luopan"},
            },
            "female": {
                "head": "lsg_f_shingkha_hat", "torso": "lsg_f_shingkha_tunic", "gloves": "lsg_f_shingkha_bracers",
                "legs": "lsg_f_shingkha_trousers", "feet": "lsg_f_shingkha_boots", "back": "lsg_f_shingkha_pack",
                "hold": {"L": "geo_lodestone_luopan"},
            },
        },
    ])

    # --- 7 Distinct Extraplanar Sealed Entity Presets (`share: 0.0` onto `"extraplanar"`) ---
    ext_vault_7 = [
        (
            "ls_001_chronophage",
            "LS-001 · The Chronophage (Sealed Orrery-Wormhole Devourer)",
            lambda s: {
                "head": f"ext2_{s}_aeon_astrolabe", "torso": f"ext6_{s}_wormhole_chains", "gloves": f"ext2_{s}_aeon_calipers",
                "legs": f"ext5_{s}_hiero_greaves", "feet": f"ext2_{s}_aeon_boots", "back": f"ext2_{s}_aeon_orrery",
                "hair": None, "beard": None,
            },
        ),
        (
            "ls_002_hollow_bell",
            "LS-002 · The Hollow Bell (Sealed Carillon-Revenant Resonance)",
            lambda s: {
                "head": f"ext6_{s}_carillon_bell", "torso": f"ext_{s}_revenant_plate", "gloves": f"ext6_{s}_carillon_bangles",
                "legs": f"ext_{s}_revenant_chains", "feet": f"ext_{s}_vox_feet", "back": f"ext6_{s}_carillon_ribbons",
                "hair": None, "beard": None,
            },
        ),
        (
            "ls_003_ashen_weaver",
            "LS-003 · The Ashen Weaver (Sealed Cinder-Spindle Oculus)",
            lambda s: {
                "head": f"ext5_{s}_oracle_oculus", "torso": f"ext2_{s}_calamity_carapace", "gloves": f"ext6_{s}_tesseract_gauntlets",
                "legs": f"ext5_{s}_oracle_shroud", "feet": f"ext2_{s}_calamity_hooves", "back": f"ext2_{s}_calamity_braziers",
                "hair": None, "beard": None,
            },
        ),
        (
            "ls_004_glass_seraph",
            "LS-004 · The Glass Seraph (Sealed Prismatic Six-Winged Choir)",
            lambda s: {
                "head": f"ext2_{s}_prism_crown", "torso": f"ext2_{s}_seraph_vestment", "gloves": f"ext2_{s}_prism_gauntlets",
                "legs": f"ext2_{s}_seraph_trail", "feet": None, "back": f"ext2_{s}_seraph_wings",
                "hair": None, "beard": None,
            },
        ),
        (
            "ls_005_folded_witness",
            "LS-005 · The Folded Witness (Sealed Hypercube Compound-Eye Observer)",
            lambda s: {
                "head": f"ext6_{s}_tesseract_frame", "torso": f"ext5_{s}_lotus_vestment", "gloves": f"ext5_{s}_lotus_mudra",
                "legs": f"ext6_{s}_tesseract_spires", "feet": None, "back": f"ext6_{s}_oculist_discs",
                "hair": None, "beard": None,
            },
        ),
        (
            "ls_006_salt_sovereign",
            "LS-006 · The Salt Sovereign (Sealed Calcified Alabaster Pillar)",
            lambda s: {
                "head": f"ext5_{s}_chrys_polyhead", "torso": f"ext6_{s}_eidolon_rift", "gloves": f"ext6_{s}_eidolon_hands",
                "legs": f"ext6_{s}_eidolon_taper", "feet": None, "back": f"ext_{s}_chorus_monoliths",
                "hair": None, "beard": None, "hold": {"R": "msh_extraplanar_eclipse_corona_glaive"},
            },
        ),
        (
            "ls_007_rift_hound",
            "LS-007 · The Rift-Hound (Sealed Cherenkov Stalker-Predator)",
            lambda s: {
                "head": f"ext4_{s}_urchin_head", "torso": f"ext3_{s}_neutrino_shroud", "gloves": f"ext4_{s}_urchin_claws",
                "legs": f"ext4_{s}_pyre_legs", "feet": f"ext4_{s}_pyre_steps", "back": f"ext4_{s}_urchin_stalkers",
                "hair": None, "beard": None,
            },
        ),
    ]
    for tid, lbl, fn_ext in ext_vault_7:
        patches.append({
            "people_id": "extraplanar",
            "tier_id": tid,
            "share": 0.0,
            "label": lbl,
            "male": fn_ext("m"),
            "female": fn_ext("f"),
        })

    return patches


# ===========================================================================================================
# 7. STRICT AUDIT & IN-MEMORY `merge_native_overlay.py` DRY-RUN VERIFICATION
# ===========================================================================================================

def verify_longsong_batch(
    props_list: Sequence[Dict[str, Any]],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    tier_patches: Sequence[Dict[str, Any]],
) -> None:
    # 1. Verify 2048x2048 Cham Mask Paint Atlas PNGs (`albedo`, `orm`, `normal`)
    for tag in ("albedo", "orm", "normal"):
        ap = OIDONG_TEX_DIR / f"cham_mask_atlas_{tag}.png"
        assert ap.exists() and ap.stat().st_size > 32768, f"Missing/tiny Cham Mask Atlas: {ap}"
        im = Image.open(ap)
        assert im.size == (2048, 2048), f"Cham Mask Atlas {tag} size {im.size} != (2048, 2048)"
        if tag == "orm":
            arr = np.asarray(im, dtype=np.float32) / 255.0
            rgh_g = arr[:, :, 1]
            met_b = arr[:, :, 2]
            assert 0.22 <= float(rgh_g.min()) <= 0.28 and 0.54 <= float(rgh_g.max()) <= 0.60, (
                f"ORM crackle roughness range [{rgh_g.min():.3f}, {rgh_g.max():.3f}] outside expected 0.24-0.58!"
            )
            assert abs(float(met_b.max()) - 0.92) <= 0.02, f"ORM gold-leaf max metallic {met_b.max():.3f} != ~0.92!"

    # 2. Verify all 6 Ritual & Chrono Hand Props (`lsg_*`)
    expected_props = {
        "lsg_cham_dorje_vajra": (1, 0.28),
        "lsg_cham_damaru_drum": (1, 0.24),
        "lsg_cham_phurba_dagger": (1, 0.36),
        "lsg_cham_dungchen_horn": (1, 1.85),
        "lsg_cham_rolmo_cymbals": (1, 0.32),
        "lsg_mini_procrastinator_pack": (2, 0.34),
    }
    assert len(props_list) == 6, f"Expected 6 props, got {len(props_list)}"
    for pr in props_list:
        pid = pr["id"]
        assert pid in expected_props and pid.startswith("lsg_"), f"Unexpected prop ID: {pid}"
        gp = GODOT_CHAR_DIR / pr["glb"]
        assert gp.exists() and gp.stat().st_size > 4096, f"Missing prop GLB: {gp}"
        j, b = glbio.read_glb(gp.read_bytes())
        P0 = glbio.accessor(j, b, j["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
        assert np.isfinite(P0).all(), f"Non-finite vertices in {pid}"
        ax_i, tgt_span = expected_props[pid]
        span = float(P0[:, ax_i].max() - P0[:, ax_i].min())
        assert abs(span - tgt_span) <= 0.025, f"Prop {pid} axis-{ax_i} span={span:.3f}m != target {tgt_span:.3f}m"
        if pid == "lsg_cham_damaru_drum":
            node_names = [nd.get("name") for nd in j.get("nodes", [])]
            assert "Tassel_0" in node_names and "Tassel_0_tip" in node_names, "Missing Verlet Tassel_0 chain on damaru!"
        if pid == "lsg_cham_rolmo_cymbals":
            assert pr.get("low_turn") == 90 and float(P0[:, 0].min()) < -0.09, "Rolmo cymbals must face -X with low_turn=90!"
        if pid == "lsg_mini_procrastinator_pack":
            assert pr.get("hang") == [0, 0, 1] and float(P0[:, 2].max()) > 0.31, "Mini-Procrastinator pack must hang along +Z!"

    # 3. Verify 100% M/F Parity, `lsg_*` isolation, finite bounds & `< 350 KB` avg garment size
    assert len(male_items) == len(female_items), f"M/F parity mismatch: {len(male_items)} vs {len(female_items)}"
    m_slots = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    f_slots = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    tot_bytes = 0
    for it in list(male_items) + list(female_items):
        gid = it["id"]
        assert gid.startswith("lsg_"), f"Forbidden non-lsg GID: {gid}"
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.exists() and gsh.exists(), f"Missing GLB or gshapes: {gp}"
        tot_bytes += gp.stat().st_size
        j, b = glbio.read_glb(gp.read_bytes())
        P_g = glbio.accessor(j, b, j["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
        assert len(P_g) >= 24 and np.isfinite(P_g).all(), f"Invalid garment vertices in {gid}"
        if "_m_" in gid:
            m_slots[gid] = it["slot"]
        else:
            f_slots[gid] = it["slot"]

    avg_kb = tot_bytes / 1024.0 / max(1, len(male_items) + len(female_items))
    assert avg_kb < 350.0, f"Average garment size {avg_kb:.1f} KB >= 350 KB limit!"

    # 4. Verify every `tier_patches` slot & prop hand, plus in-memory `merge_native_overlay.py` share math!
    props_all = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    for mp in (HERE / "out").glob("*_manifest.json"):
        if mp.name == "z_longsong_monastery_manifest.json":
            continue
        d = json.loads(mp.read_text(encoding="utf-8"))
        for p in d.get("props", []):
            props_all[p["id"]] = p
        for it in d.get("male_items", []):
            m_slots.setdefault(it["id"], it["slot"])
        for it in d.get("female_items", []):
            f_slots.setdefault(it["id"], it["slot"])
    for p in props_list:
        props_all[p["id"]] = p

    assert len(tier_patches) == 29, f"Expected 29 tier_patches, got {len(tier_patches)}"
    ext_silhouettes = set()
    for tp in tier_patches:
        pid, tid = tp["people_id"], tp["tier_id"]
        for sk, smap in (("male", m_slots), ("female", f_slots)):
            outf = tp[sk]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                if gid is not None:
                    assert gid in smap and smap[gid] == sl, f"Invalid {pid}.{tid}.{sk}.{sl} = {gid}"
                    if pid != "extraplanar":
                        assert gid.startswith("lsg_"), f"Non-lsg garment on {pid}.{tid}.{sk}.{sl}: {gid}"
            for hk, p_id in (outf.get("hold") or {}).items():
                assert p_id in props_all, f"Missing prop '{p_id}' on {pid}.{tid}.{sk}.hold.{hk}"
                assert props_all[p_id].get("hand") == hk, f"Hand mismatch on {pid}.{tid}.{sk}.hold.{hk}: {p_id}"
        if pid == "extraplanar":
            assert float(tp["share"]) == 0.0, f"Extraplanar vault entity {tid} must have share=0.0!"
            sig = tuple(tp["male"].get(sl) for sl in ("head", "torso", "gloves", "legs", "feet", "back"))
            assert sig not in ext_silhouettes, f"Duplicate extraplanar silhouette on {tid}!"
            ext_silhouettes.add(sig)

    # Dry-run `merge_native_overlay.py` share closure across all existing manifests + ours (read-only!)
    q6 = Decimal("0.000001")
    base_peoples = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]}
    by_pid: Dict[str, List[Dict[str, Any]]] = {}
    people_docs: Dict[str, Dict[str, Any]] = {}
    for mp in sorted((HERE / "out").glob("*_manifest.json")):
        if mp.name == "z_longsong_monastery_manifest.json":
            continue
        d = json.loads(mp.read_text(encoding="utf-8"))
        if isinstance(d.get("people"), dict) and d["people"].get("id"):
            people_docs[str(d["people"]["id"])] = copy.deepcopy(d["people"])
        for tp in d.get("tier_patches", []):
            by_pid.setdefault(str(tp["people_id"]), []).append(tp)
    for tp in tier_patches:
        by_pid.setdefault(str(tp["people_id"]), []).append(tp)

    for pid in ("historians", "xanadu", "geomancers", "extraplanar"):
        ppl = copy.deepcopy(people_docs.get(pid) or base_peoples[pid])
        dedup = {str(pt["tier_id"]): pt for pt in by_pid.get(pid, [])}
        pos_p = [pt for pt in dedup.values() if float(pt.get("share", 0.0)) > 0.0]
        kept = [tw for tw in ppl["tiers"] if str(tw[0]) not in dedup]
        pos_old = [tw for tw in kept if float(tw[1]) > 0.0]
        if pos_p:
            ns = sum(float(pt["share"]) for pt in pos_p)
            assert 0.0 < ns < 0.95 and len(pos_old) > 0, f"Merge share violation on {pid}: new_sum={ns}, kept_pos={len(pos_old)}"
            old_s = sum(float(tw[1]) for tw in pos_old)
            sc = (1.0 - ns) / old_s
            comb = [tw[1] * sc for tw in pos_old] + [float(pt["share"]) for pt in pos_p]
            decs = [Decimal(str(x)).quantize(q6, rounding=ROUND_HALF_UP) for x in comb]
            decs[0] += (Decimal("1.000000") - sum(decs))
            assert sum(decs) == Decimal("1.000000")

    print(
        f"[LONGSONG AUDIT PASS] 2K Cham Atlas OK | 6 Ritual Props OK | {len(male_items)}M + {len(female_items)}F garments "
        f"(avg {avg_kb:.1f} KB < 350 KB) | 29 tier_patches (8+1 Cham + 9 Monastery + 3 Xanadu + 1 Geomancer + 7 Extraplanar) OK!"
    )


# ===========================================================================================================
# 8. PARALLEL `ProcessPoolExecutor` WORKER DISPATCH (`8` BALANCED SHARDS)
# ===========================================================================================================

def _run_longsong_shard(shard_kind: str, sex: str) -> List[Dict[str, Any]]:
    ensure_cham_mask_atlas_2k()
    with lib.cultural_motif_scope(LSG_HEX, LSG_PATTERNS), longsong_pbr_hook():
        set_body("mpfb_male" if sex == "m" else "mpfb_female")
        if shard_kind == "cham_a":
            return build_cham_sets_for_sex(sex, subset_indices=(0, 1, 2, 3, 4), include_shared_limbs=True)
        if shard_kind == "cham_b":
            return build_cham_sets_for_sex(sex, subset_indices=(5, 6, 7, 8), include_shared_limbs=False)
        if shard_kind == "specialists":
            return build_monastery_specialists_for_sex(sex)
        if shard_kind == "baseline":
            return build_monastery_baseline_5_for_sex(sex)
        if shard_kind == "xanadu_and_geo":
            return build_xanadu_and_geomancer_4_for_sex(sex)
        raise ValueError(f"Unknown shard: {shard_kind}")


def main() -> None:
    t0 = time.perf_counter()
    print(">>> [1/4] Generating 2048x2048 Cham Mask Paint Atlas (`godot/data/oidong/tex/cham_mask_atlas_{albedo,orm,normal}.png`)...")
    ensure_cham_mask_atlas_2k()

    print(">>> [2/4] Building 6 Ritual Cham & Chrono 1K PBR Hand Props (`lsg_*`)...")
    with lib.cultural_motif_scope(LSG_HEX, LSG_PATTERNS):
        props_list = build_all_6_longsong_props()

    shards = [
        ("cham_a", "m"), ("cham_b", "m"), ("specialists", "m"), ("baseline", "m"), ("xanadu_and_geo", "m"),
        ("cham_a", "f"), ("cham_b", "f"), ("specialists", "f"), ("baseline", "f"), ("xanadu_and_geo", "f"),
    ]
    print(f">>> [3/4] Compiling 240 M+F Longsong 1K PBR Garments across {len(shards)} ProcessPoolExecutor workers...")
    with ProcessPoolExecutor(max_workers=int(os.environ.get("KRATOR_GARMENT_WORKERS", "10"))) as ex:
        futs = [ex.submit(_run_longsong_shard, sk, sx) for sk, sx in shards]
        res = [f.result() for f in futs]

    male_items = res[0] + res[1] + res[2] + res[3] + res[4]
    female_items = res[5] + res[6] + res[7] + res[8] + res[9]
    tier_patches = build_all_longsong_tier_patches()

    print(">>> [4/4] Running strict Longsong Batch 3 verification & writing `out/z_longsong_monastery_manifest.json`...")
    verify_longsong_batch(props_list, male_items, female_items, tier_patches)

    gnat.write_culture_manifest(
        culture_id="historians",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_longsong_monastery",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
