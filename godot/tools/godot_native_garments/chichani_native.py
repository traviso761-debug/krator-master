#!/usr/bin/env python3
"""Godot-Native Chichani (*Vothic Kingdom*) Arms-Matched Wardrobe Builder (`chichani_native.py`).

Preserves 100% of `chichani`'s existing 16 tiers from `godot/data/characters/peoples.json` and authors
6 bespoke, color-and-material-matched Godot-native v2 1K PBR + `UV2` beveled M+F martial tiers
(`16 -> 22` M+F tiers; `6 x 6 x 2 = 72` new garments, prefix `chn_{m,f}_*`) equipping all 11 previously
unequipped Chichani / Voth / Tzintzun cultural weapons & shields:

  1. `voth_jaguar_claw_cuauhocelotl` — `R: msh_voth_jaguar_claw_axe`, `L: msh_voth_jaguar_fang_shield`
  2. `voth_mothwing_aegis_guard`     — `R: tz_spear`, `L: msh_voth_mothwing_aegis`
  3. `voth_sunstep_tower_phalanx`    — `R: tz_sword`, `L: msh_voth_sunstep_tower_shield`
  4. `voth_porte_elegant_sipahi`     — `R: tz_scimitar`, `L: msh_voth_elegant_buckler`
  5. `voth_porte_rect_janissary`     — `R: tz_axe`, `L: msh_voth_elegant_rectangular_shield`
  6. `voth_porte_composite_archer`   — `L: msh_voth_elegant_composite_bow`

Writes isolated manifest `godot/tools/godot_native_garments/out/chichani_manifest.json` (`0` files touched
in `core/charactermodels/`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/chichani_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
from decimal import Decimal
import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import glbio  # noqa: E402
import compiler as _compiler  # noqa: E402
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape, pauldron  # noqa: E402
from garments.types.armor import hinged_tassets  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crest, horn  # noqa: E402
from garments.types.accoutrements import blob, tube as _acc_tube, rosette  # noqa: E402

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


def tube(name: str, path: Sequence[Any], r: Any, paint: Any, n: int = 8, rigid_joint: Optional[str] = None) -> Part:
    if isinstance(r, (list, tuple)):
        pts = np.asarray(path, dtype=np.float64)
        r0, r1 = float(r[0]), float(r[-1])
        d0 = pts[1] - pts[0]
        d0 /= max(float(np.linalg.norm(d0)), 1e-9)
        d1 = pts[-1] - pts[-2]
        d1 /= max(float(np.linalg.norm(d1)), 1e-9)
        body_part = horn(name, pts, r0, r1, paint, n=n, rows=max(5, len(pts) * 2), rigid_joint=rigid_joint)
        Q_body = body_part.P
        c_top = pts[0] - d0 * (r0 * 0.06)
        c_bot = pts[-1] + d1 * (r1 * 0.06)
        Q_cap = np.concatenate([
            [c_top + (Q_body[0] - pts[0]) * 0.02, c_top + (Q_body[0] - pts[0]) * 0.94],
            Q_body,
            [c_bot + (Q_body[-1] - pts[-1]) * 0.94, c_bot + (Q_body[-1] - pts[-1]) * 0.02],
        ], axis=0)
        return Part(name, Q_cap, True, ["body"] * len(Q_cap), paint, rigid_joint=rigid_joint)
    return _acc_tube(name, path, float(r), paint, n=n, rigid_joint=rigid_joint)


# ===========================================================================================================
# 1. CHICHANI / VOTHIC PALETTE & ON-DISK PATTERN BINDINGS (`core/materials/patterns/voth/*`)
# ===========================================================================================================
CHN_PALETTE_HEX = {
    "chn_imperial_purple": "#4d1968",   # Saturated Vothic Blïtrit imperial purple
    "chn_deep_plum":       "#38173d",   # Porte scabbard & composite-bow plum-lacquer
    "chn_lavender_silk":   "#78536e",   # Kemankeş lavender-plum shot silk
    "chn_ash_white":       "#eae3d7",   # Vothic ash-white diamond blazon & ichcahuipilli ecru
    "chn_ichca_ecru":      "#cfc2a8",   # Brine-hardened quilted cotton
    "chn_solar_gold":      "#edb948",   # Gleaming Tzintzun / Elegant solar gold (#efbe5f / #f3bb4c)
    "chn_ash_gold":        "#b58842",   # Burnished ash-gold & antique filigree (#b08850)
    "chn_sunstep_bronze":  "#8c692e",   # Sunstep tower-shield forged temple bronze (#a1772b / #605231)
    "chn_obsidian":        "#202125",   # Flaked volcanic obsidian (#222326)
    "chn_char_wood":       "#2b1b0c",   # Jaguar-axe charred zapote hardwood (#291804)
    "chn_jaguar_ochre":    "#c98b2e",   # Spotted tawny jaguar pelt gold (#d6922e / #b07c2c)
    "chn_jaguar_umber":    "#593916",   # Jaguar rosette & dark hide trim (#5e3604)
    "chn_moth_amber":      "#a67526",   # Iridescent mothwing carapace amber-gold (#af812c)
    "chn_moth_plum":       "#472526",   # Mothwing dark carapace margin (#452622)
    "chn_porphyry_red":    "#821922",   # Janissary & Temple porphyry-crimson (#77150e)
    "chn_jade_inlay":      "#256b4d",   # Carved greenstone / Ordinator emerald inlay
    "chn_tzin_velvet":     "#121216",   # Tzintzun jet-black cut-velvet sovereign cloak & cowl
    "chn_tzin_purple":     "#3d1459",   # Deep Blïtrit royal purple sunburst ground
    "chn_tzin_vermilion":  "#b82b1d",   # Fiery Chichani cochineal-vermilion sunburst ground
    "chn_tzin_crimson_dk": "#631214",   # Dark crimson-maroon kilim shadow
    "chn_tzin_saffron":    "#f2b938",   # Radiant Sun-Sovereign 24k solar gold
    "chn_tzin_emerald":    "#194d36",   # Shim temple emerald-jade sash weave
    # --- Tzintzun's Twin Nephews (Decadent Temple-Prince & Brutal Pit-Prince) ---
    "chn_dec_indigo":      "#1c2648",   # Decadent Prince deep Blïtrit-indigo silk drape
    "chn_dec_indigo_dk":   "#121830",   # Deep shadow indigo pleat trough
    "chn_dec_woad":        "#24305e",   # Cranial & cheekbone woad-Blïtrit stripe pigment
    "chn_dec_chalk":       "#e4e6ee",   # Crisp white cranial stripe border chalk
    "chn_dec_turq":        "#296b82",   # Polychrome Usekh collar turquoise-lapis inlay
    "chn_dec_ant_gold":    "#c99e48",   # Antique repoussé Vothic glyphic gold stole & belt
    "chn_dec_plum_rib":    "#481b5c",   # Twin Blïtrit-purple silk ribbon drops
    "chn_bru_obsidian":    "#131418",   # Brutal Prince matte-obsidian sleeveless war-vest & ragged skirt
    "chn_bru_char_bronze": "#4a4235",   # Darkened sacrificial gladiator lotus-belt bronze
    "chn_bru_coil_gold":   "#b59b5c",   # Stacked forearm coil-bracer & dermal stud antique gold
    "chn_bru_silver_tat":  "#ccc4ac",   # Metallic ash-silver & pale-gold facial/arm contour tattoo pigment
    "chn_bru_scale_gold":  "#cbb06a",   # Clavicle serpent/jaguar-scale metallic gold tattoo pigment
    "chn_bru_ash_linen":   "#787c85",   # Cross-wrapped sacrificial temple ash-linen stole
    "chn_bru_ash_dark":    "#3b3e46",   # Shin-wrap dark charcoal-ash cloth
    "chn_bru_cord_bone":   "#cbbba0",   # Hanging temple cords & bone choker beads
}

CHN_PATTERNS = {
    "chn_damask_purple":    "voth/damask-purple-gold",
    "chn_blitrit_brocade":  "voth/blitrit-diamond-brocade",
    "chn_filigree_purple":  "voth/filigree-purple",
    "chn_filigree_crimson": "voth/filigree-crimson",
    "chn_banner_solar":     "voth/banner-solar",
    "chn_banner_ordinator": "voth/banner-ordinator",
    "chn_banner_lavender":  "voth/banner-glyph-lavender",
    "chn_inlay_jade_gold":  "voth/inlay-jade-gold",
    "chn_inlay_ivory":      "voth/inlay",
    "chn_moth_chitin":      "voth/dunmer-chitin-bonemold",
    "chn_tapestry_tzin":    "voth/tapestry-tzintzun",
    "chn_emerald_frieze":   "voth/ordinator-emerald-frieze",
    "chn_kilim_star":       "voth/kilim-star",
    "chn_kilim_tri":        "voth/kilim-tri",
    "chn_relief_ancestors": "voth/relief-ancestors",
    "chn_tapestry_temple":  "voth/tapestry-temple",
}
_CHN_MOTIF_CACHE: Dict[str, np.ndarray] = {}
_CHN_CUSTOM_MOTIFS = {
    "chn_jaguar_rosette",
    "chn_tzin_sunburst_purple",
    "chn_tzin_sunburst_crimson",
    "chn_tzin_cloak_hem",
}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size > 2048:
        return rp
    return None


def verify_chichani_patterns() -> None:
    for k, rel in CHN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Voth pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _load_chn_src(pat_key: str) -> np.ndarray:
    if pat_key not in _CHN_MOTIF_CACHE:
        rel = CHN_PATTERNS[pat_key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _CHN_MOTIF_CACHE[pat_key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    return _CHN_MOTIF_CACHE[pat_key]


def _sample_chn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key == "chn_jaguar_rosette":
        # Procedural high-contrast Mesoamerican jaguar-pelt rosette motif over tawny ochre
        H, W = max(int(h), 1), max(int(w), 1)
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        nx = max(3.0, round(5.0 * max(aspect, 0.45)))
        ny = max(2.0, round(4.0 / max(aspect, 0.45)))
        row = np.floor(v * ny).astype(int)
        gu = ((u * nx + 0.5 * (row % 2)) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        th = np.arctan2(gv, gu)
        rr = np.hypot(gu * (1.0 + 0.14 * np.cos(3.0 * th)), gv * (1.0 - 0.10 * np.sin(2.0 * th)))
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        # Broken C-ring rosettes + inner warm spot + central dark fleck
        inner = rr < 0.54
        ring = (rr >= 0.44) & (rr <= 0.68) & (np.cos(th * 4.0 + row * 1.1) > -0.45)
        fleck = rr < 0.16
        img[inner] = 0.72 * np.asarray(bg) + 0.28 * np.asarray(fg)
        img[ring | fleck] = fg
        return np.clip(img, 0.0, 1.0)

    if key in ("chn_tzin_sunburst_purple", "chn_tzin_sunburst_crimson"):
        # High-contrast Chichani 16-ray solar medallion + stepped xicalcoliuhqui corner frets fused with library weave
        is_purp = key == "chn_tzin_sunburst_purple"
        base_pat = _load_chn_src("chn_banner_solar" if is_purp else "chn_kilim_star")
        H, W = max(int(h), 1), max(int(w), 1)
        sh, sw = base_pat.shape[:2]
        yy_i = ((np.linspace(0.0, 2.0, H, endpoint=False) % 1.0) * sh).astype(int) % sh
        xx_i = ((np.linspace(0.0, 2.0, W, endpoint=False) % 1.0) * sw).astype(int) % sw
        weave = base_pat[np.ix_(yy_i, xx_i)].astype(np.float64)

        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        # Place prominent solar sunburst medallions centered on the front & outer faces of sleeves/shalwar
        nx = 2.0 if aspect >= 1.15 else 1.0
        ny = 1.0 if aspect >= 0.75 else 2.0
        gu = ((u * nx + 0.5) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        rr = np.hypot(gu, gv)
        th = np.arctan2(gv, gu)

        c_gold = np.array([0.84, 0.49, 0.09], dtype=np.float64)
        c_dark = np.array([0.020, 0.015, 0.028], dtype=np.float64)
        if is_purp:
            c_bg = np.array([0.058, 0.008, 0.115], dtype=np.float64)
            c_mid = np.array([0.135, 0.022, 0.220], dtype=np.float64)
        else:
            c_bg = np.array([0.380, 0.022, 0.016], dtype=np.float64)
            c_mid = np.array([0.680, 0.085, 0.025], dtype=np.float64)

        img = 0.42 * weave + 0.58 * c_bg[None, None, :]
        # Stepped xicalcoliuhqui diamond corner frets outside the sunburst
        step_d = (np.floor(np.abs(gu) * 8.0) + np.floor(np.abs(gv) * 8.0))
        fret_band = ((step_d == 8.0) | (step_d == 10.0)) & (rr > 0.62)
        fret_fill = (step_d >= 9.0) & (rr > 0.66)
        img[fret_fill] = 0.55 * img[fret_fill] + 0.45 * c_mid
        img[fret_band] = c_gold
        # 16 sharp alternating major & minor triangular solar rays
        ang16 = ((th / (2.0 * math.pi)) * 16.0) % 1.0
        tri_w = 1.0 - 2.0 * np.abs(ang16 - 0.5)
        is_major = (np.floor((th / (2.0 * math.pi)) * 16.0).astype(int) % 2) == 0
        r_tip = np.where(is_major, 0.86, 0.68)
        t_ray = np.clip((rr - 0.24) / np.maximum(r_tip - 0.24, 0.05), 0.0, 1.0)
        in_ray = (rr >= 0.23) & (rr <= r_tip) & (tri_w >= t_ray * 0.88 + 0.08)
        ray_outline = (rr >= 0.23) & (rr <= r_tip + 0.025) & (np.abs(tri_w - (t_ray * 0.88 + 0.08)) < 0.09)
        img[ray_outline] = c_dark
        if is_purp:
            img[in_ray] = c_gold
        else:
            img[in_ray & is_major] = c_gold
            img[in_ray & (~is_major)] = c_mid * 1.15
        # Concentric solar disc ring + inner eclipsed crescent eye
        disc_ring = (rr >= 0.18) & (rr < 0.25)
        disc_core = rr < 0.18
        crescent = (np.hypot(gu - 0.045, gv) < 0.13) & disc_core
        img[disc_ring] = c_gold
        img[disc_core] = c_dark if is_purp else c_mid
        img[crescent] = c_mid if is_purp else c_gold
        return np.clip(img, 0.0, 1.0)

    if key == "chn_tzin_cloak_hem":
        # Jet-black cut-velvet hem with embossed golden 12-ray sunbursts, stepped diamonds & double fret rails
        H, W = max(int(h), 1), max(int(w), 1)
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        nx = max(4.0, round(6.0 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.52) * 2.2
        rr = np.hypot(gu, gv)
        th = np.arctan2(gv, gu)
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        rail = (v < 0.10) | ((v > 0.15) & (v < 0.21)) | (v > 0.88)
        ang12 = ((th / (2.0 * math.pi)) * 12.0) % 1.0
        tri_w = 1.0 - 2.0 * np.abs(ang12 - 0.5)
        t_r = np.clip((rr - 0.20) / 0.48, 0.0, 1.0)
        sun_m = ((rr >= 0.16) & (rr <= 0.24)) | ((rr >= 0.22) & (rr <= 0.68) & (tri_w >= t_r * 0.85 + 0.12))
        diam_u = ((u * nx + 0.5) % 1.0 - 0.5) * 2.0
        diam_d = np.abs(diam_u) * 1.4 + np.abs(gv)
        diam_m = (diam_d >= 0.28) & (diam_d <= 0.44)
        img[rail | sun_m | diam_m] = fg
        return np.clip(img, 0.0, 1.0)

    src = _load_chn_src(key)
    H, W = max(int(h), 1), max(int(w), 1)
    sh, sw = src.shape[:2]
    rx = max(1.0, round(max(aspect, 0.5) * 1.5))
    ry = max(1.0, round(1.5 / max(aspect, 0.5)))
    yy = ((np.linspace(0.0, ry, H, endpoint=False) % 1.0) * sh).astype(int) % sh
    xx = ((np.linspace(0.0, rx, W, endpoint=False) % 1.0) * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)


def _build_nephew_virtual_patterns() -> Dict[str, Dict[str, Any]]:
    """Build crisp `512x512` virtual PBR / RGBA cutout pattern sheets for Tzintzun's Decadent & Brutal Nephews:
      - `_chn/decadent_cranial_tattoo`: Twin vertical indigo-Blïtrit & chalk-edged cranial-to-cheekbone ritual stripes
      - `_chn/decadent_usekh_collar`: Polychrome jade, turquoise, porphyry-crimson & solar-gold inlaid Usekh collar
      - `_chn/decadent_gold_stole`: 3-column hammered antique-gold Vothic glyphic & ancestor-relief stole
      - `_chn/brutal_face_tattoo`: Metallic ash-silver/gold scalp arches, temple-cheek contours & 3 vertical chin bars
      - `_chn/brutal_chest_scales`: Clavicle-to-pectoral golden imbricated serpent/jaguar scale patches
      - `_chn/brutal_arm_spirals`: Swirling metallic ash-silver/gold bicep & forearm tattoo bands
      - `_chn/brutal_linen_bandage`: Crisscrossed sacrificial ash-linen temple bandages with fringed cutout hem
      - `_chn/brutal_tattered_obsidian`: Matte-obsidian battle skirt with jagged torn cutout shreds
    """
    S = 512
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    u = (xx + 0.5) / S
    v = (yy + 0.5) / S
    du = np.abs(u - 0.50)

    pat_jade = _compiler.load_pattern_pbr("voth/inlay-jade-gold", size=S)
    pat_rel = _compiler.load_pattern_pbr("voth/relief-ancestors", size=S)
    pat_lav = _compiler.load_pattern_pbr("voth/banner-glyph-lavender", size=S)
    pat_broc = _compiler.load_pattern_pbr("voth/blitrit-diamond-brocade", size=S)
    flat_nrm = np.dstack([np.zeros((S, S), np.float32), np.zeros((S, S), np.float32), np.ones((S, S), np.float32)])

    # 1) Decadent Nephew Cranial-to-Cheekbone Woad-Blïtrit & Chalk Stripes (`media_1796032968781_6c9d7a30.jpg`)
    # Row anchor schedule on `_head_tattoo_shell`: v=0.00 crown, v=0.32 brow, v=0.52 eyes, v=0.68 nose/zygoma, v=0.84 mouth, v=1.00 chin
    woad_c = np.asarray(srgb_hex_to_lin("#1f2c5c"), dtype=np.float32)
    chalk_c = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_dec_chalk"]), dtype=np.float32)
    # Continuous unified twin vertical stripes from crown (`v=0.01`) through brow (`v=0.35`), widening around outer eye socket
    # (`v=0.52`) and tapering cleanly onto hollow cheekbones (`v=0.79`)!
    t_fore = np.clip(v / 0.42, 0.0, 1.0)
    t_low = np.clip((v - 0.48) / 0.32, 0.0, 1.0)
    in_edge = np.where(v <= 0.44, 0.024 + 0.020 * t_fore, 0.088 + 0.048 * (t_low ** 1.3))
    out_edge = np.where(
        v <= 0.48,
        0.135 + 0.145 * (np.clip(v / 0.48, 0.0, 1.0) ** 1.25),
        0.280 - 0.125 * (t_low ** 1.15),
    )
    in_stripe = (v >= 0.015) & (v <= 0.80) & (du >= in_edge) & (du <= out_edge)
    # Crisp thin chalk-white inner & outer pin-stripes on skull & forehead (`v in 0.02..0.36`)
    chalk_in = (v >= 0.02) & (v <= 0.37) & (np.abs(du - (in_edge + 0.007)) <= 0.0065)
    chalk_out = (v >= 0.03) & (v <= 0.34) & (np.abs(du - (out_edge - 0.008)) <= 0.0060)
    # Eye-socket & nose/mouth strict clear zones (`alpha = 0`) so eyes, eyelids, nose & lips stay 100% bare skin!
    eye_rx, eye_ry = (du - 0.138) / 0.078, (v - 0.515) / 0.082
    eye_clear = (eye_rx * eye_rx + eye_ry * eye_ry) < 1.0
    nose_mouth_clear = ((v > 0.42) & (du < 0.084)) | (v > 0.81)
    a_dec = (in_stripe & (~eye_clear) & (~nose_mouth_clear)).astype(np.float32)
    chalk_m = ((chalk_in | chalk_out) & in_stripe & (~eye_clear)).astype(np.float32)
    alb_dec = woad_c[None, None, :] * (1.0 - chalk_m[..., None]) + chalk_c[None, None, :] * chalk_m[..., None]
    grain_d = 0.94 + 0.06 * np.sin(u * 110.0) * np.cos(v * 96.0)
    alb_dec = np.clip(alb_dec * grain_d[..., None], 0.0, 1.0).astype(np.float32)
    nrm_dec = _compiler._sobel_height_to_normal(a_dec * 0.22 + chalk_m * 0.12, 1.5).astype(np.float32)
    virt_dec_tat = {"albedo_lin": alb_dec, "normal_xyz": nrm_dec, "roughness": np.full((S, S), 0.76, np.float32), "alpha": a_dec}

    # 1B) Decadent Nephew Deep Blïtrit-Indigo Damask Silk (`_chn/decadent_indigo_silk` — true royal indigo `#1d2b58`!)
    ind_hi = np.asarray(srgb_hex_to_lin("#233468"), dtype=np.float32)
    ind_lo = np.asarray(srgb_hex_to_lin("#111936"), dtype=np.float32)
    pat_dam = _compiler.load_pattern_pbr("voth/damask-purple-gold", size=S)
    if pat_dam is not None:
        dam_lum = pat_dam["albedo_lin"].mean(axis=-1, keepdims=True)
        dam_t = np.clip((dam_lum - float(np.percentile(dam_lum, 15))) / max(float(np.percentile(dam_lum, 88) - np.percentile(dam_lum, 15)), 0.05), 0.0, 1.0)
        alb_ind = ind_lo[None, None, :] * (1.0 - 0.65 * dam_t) + ind_hi[None, None, :] * (0.65 * dam_t)
        nrm_ind = pat_dam["normal_xyz"].astype(np.float32)
        rgh_ind = np.clip(0.32 + 0.18 * (1.0 - dam_t[..., 0]), 0.24, 0.56).astype(np.float32)
    else:
        alb_ind = np.broadcast_to(ind_hi, (S, S, 3)).copy().astype(np.float32)
        nrm_ind = flat_nrm
        rgh_ind = np.full((S, S), 0.36, dtype=np.float32)
    virt_indigo = {"albedo_lin": alb_ind, "normal_xyz": nrm_ind, "roughness": rgh_ind, "alpha": None}

    # 2) Decadent Nephew Polychrome Cloisonné Solar Usekh Collar (`v=0` neck -> `v=1` outer chest)
    gold_l = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_tzin_saffron"]), dtype=np.float32)
    jade_l = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_jade_inlay"]), dtype=np.float32)
    turq_l = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_dec_turq"]), dtype=np.float32)
    crim_l = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_porphyry_red"]), dtype=np.float32)
    purp_l = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_imperial_purple"]), dtype=np.float32)
    ivor_l = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_ash_white"]), dtype=np.float32)
    alb_us = np.empty((S, S, 3), dtype=np.float32)
    alb_us[:] = gold_l
    h_us = np.full((S, S), 0.75, dtype=np.float32)
    rgh_us = np.full((S, S), 0.24, dtype=np.float32)
    cell_u = (u * 48.0) % 1.0
    cell_idx = np.floor(u * 48.0).astype(np.int32)
    septum = (cell_u < 0.13) | (cell_u > 0.87)
    # Tier 1 (`v in 0.10..0.36`): alternating jade-emerald, turquoise & crimson cloisonné bars
    t1 = (v >= 0.10) & (v <= 0.36) & (~septum)
    c_mod = cell_idx % 4
    alb_us[t1 & (c_mod == 0)] = jade_l
    alb_us[t1 & (c_mod == 1)] = turq_l
    alb_us[t1 & (c_mod == 2)] = crim_l
    alb_us[t1 & (c_mod == 3)] = ivor_l * 0.85
    # Tier 2 (`v in 0.43..0.68`): Blïtrit purple, solar gold & turquoise chevrons
    t2 = (v >= 0.43) & (v <= 0.68) & (~septum)
    c_mod2 = (cell_idx + 1) % 3
    alb_us[t2 & (c_mod2 == 0)] = purp_l
    alb_us[t2 & (c_mod2 == 1)] = turq_l
    alb_us[t2 & (c_mod2 == 2)] = jade_l
    # Tier 3 (`v in 0.74..0.93`): Sawtooth crimson & ivory solar ray triangles!
    tri_u = np.abs(((u * 32.0) % 1.0) - 0.5) * 2.0
    tv3 = (v - 0.74) / 0.19
    t3_in = (v >= 0.74) & (v <= 0.93)
    in_tri = t3_in & (tri_u < (1.0 - tv3 * 0.92))
    out_tri = t3_in & (~in_tri) & (tri_u > (1.0 - tv3 * 0.92 + 0.10))
    alb_us[in_tri] = crim_l
    alb_us[out_tri] = turq_l * 0.8 + ivor_l * 0.2
    inlay_m = t1 | t2 | in_tri | out_tri
    h_us[inlay_m] = 0.42
    rgh_us[inlay_m] = 0.22
    if pat_jade is not None:
        alb_us = np.clip(0.80 * alb_us + 0.20 * pat_jade["albedo_lin"], 0.0, 1.0)
        nrm_us = _compiler._blend_rnm(_compiler._sobel_height_to_normal(h_us, 3.2), pat_jade["normal_xyz"], 0.45).astype(np.float32)
    else:
        nrm_us = _compiler._sobel_height_to_normal(h_us, 3.2).astype(np.float32)
    virt_usekh = {"albedo_lin": alb_us, "normal_xyz": nrm_us, "roughness": rgh_us, "alpha": None}

    # 3) Decadent Nephew 3-Column Antique-Gold Vothic-Glyphic Central Stole (`media_1796032968781_6c9d7a30.jpg`)
    ant_g = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_dec_ant_gold"]), dtype=np.float32)
    brz_g = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_sunstep_bronze"]), dtype=np.float32)
    hi_g = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_solar_gold"]), dtype=np.float32)
    rails = (u < 0.07) | (u > 0.93) | (np.abs(u - 0.35) < 0.022) | (np.abs(u - 0.65) < 0.022) | (v < 0.025) | (v > 0.965)
    # Glyph registers inside each of the 3 vertical columns
    col_u = np.where(u < 0.35, (u - 0.07) / 0.26, np.where(u < 0.65, (u - 0.37) / 0.26, (u - 0.67) / 0.26))
    col_u = np.clip(col_u, 0.0, 1.0)
    reg_v = (v * 14.0) % 1.0
    reg_i = np.floor(v * 14.0).astype(np.int32)
    cu_g = (col_u - 0.5) * 2.0
    cv_g = (reg_v - 0.5) * 2.0
    # Alternating Vothic diamond-eye, solar bar, and stepped temple glyph silhouettes
    g_diam = (np.abs(cu_g) + np.abs(cv_g) < 0.78) & (np.abs(cu_g) + np.abs(cv_g) > 0.34)
    g_bars = (np.abs(cu_g) < 0.68) & ((np.abs(cv_g - 0.35) < 0.14) | (np.abs(cv_g + 0.35) < 0.14))
    g_eye = (np.hypot(cu_g, cv_g * 1.4) < 0.58) & (np.hypot(cu_g, cv_g * 1.4) > 0.22)
    glyph_m = np.where((reg_i % 3) == 0, g_diam, np.where((reg_i % 3) == 1, g_bars, g_eye)) & (~rails)
    horiz_div = (reg_v < 0.09) & (~rails)
    h_st = np.full((S, S), 0.32, dtype=np.float32)
    h_st[glyph_m | horiz_div] = 0.74
    h_st[rails] = 0.92
    alb_st = brz_g[None, None, :] * 0.72 + ant_g[None, None, :] * 0.28
    alb_st = np.where((glyph_m | horiz_div)[..., None], ant_g[None, None, :] * 1.06, alb_st)
    alb_st = np.where(rails[..., None], hi_g[None, None, :], alb_st)
    if pat_rel is not None and pat_lav is not None:
        rel_lum = pat_rel["albedo_lin"].mean(axis=-1, keepdims=True)
        lav_lum = pat_lav["albedo_lin"].mean(axis=-1, keepdims=True)
        mix_l = np.clip(0.75 + 0.35 * (0.6 * rel_lum + 0.4 * lav_lum), 0.62, 1.22)
        alb_st = np.clip(alb_st * mix_l, 0.0, 1.0).astype(np.float32)
        nrm_st = _compiler._blend_rnm(_compiler._sobel_height_to_normal(h_st, 3.6), pat_rel["normal_xyz"], 0.55).astype(np.float32)
    else:
        alb_st = np.clip(alb_st, 0.0, 1.0).astype(np.float32)
        nrm_st = _compiler._sobel_height_to_normal(h_st, 3.6).astype(np.float32)
    rgh_st = np.where(rails | glyph_m, 0.23, 0.36).astype(np.float32)
    virt_stole = {"albedo_lin": alb_st, "normal_xyz": nrm_st, "roughness": rgh_st, "alpha": None}

    # 4) Brutal Nephew Facial & Cranial Contour Tattoos (`media_1796032978962_40d37847.jpg`)
    sil_c = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_silver_tat"]), dtype=np.float32)
    scg_c = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_scale_gold"]), dtype=np.float32)
    # Scalp curved arches framing the 3 rows of 3D gold cranial studs (`v in 0.04..0.32`)
    sc_arch1 = (v >= 0.04) & (v <= 0.33) & (np.abs(du - (0.145 + 0.055 * np.sin(v * 9.5))) < 0.010)
    sc_arch2 = (v >= 0.06) & (v <= 0.31) & (np.abs(du - (0.225 + 0.045 * np.cos(v * 8.0))) < 0.009)
    # Twin parallel temple-to-cheekbone sweeping contour lines (`v in 0.34..0.78`)
    c_curve = 0.255 - 0.145 * np.sin(np.clip((v - 0.32) / 0.46, 0.0, 1.0) * math.pi * 0.85)
    chk_l1 = (v >= 0.34) & (v <= 0.78) & (np.abs(du - c_curve) < 0.0095)
    chk_l2 = (v >= 0.38) & (v <= 0.75) & (np.abs(du - (c_curve + 0.036)) < 0.0085)
    # Fine twin nasal-bridge contour lines (`v in 0.46..0.67`)
    nose_l = (v >= 0.46) & (v <= 0.67) & (np.abs(du - 0.042) < 0.0075)
    # Iconic 3 vertical silver-gold lower-lip & chin bars (`v in 0.83..0.98`)!
    chin_mid = (v >= 0.83) & (v <= 0.98) & (du < 0.011)
    chin_side = (v >= 0.84) & (v <= 0.97) & (np.abs(du - 0.048) < 0.0095)
    eye_clear_b = (((du - 0.138) / 0.082) ** 2 + ((v - 0.515) / 0.082) ** 2) < 1.0
    mouth_clear_b = (v >= 0.76) & (v < 0.83) & (du < 0.095)
    a_bru_face = ((sc_arch1 | sc_arch2 | chk_l1 | chk_l2 | nose_l | chin_mid | chin_side) & (~eye_clear_b) & (~mouth_clear_b)).astype(np.float32)
    alb_bf = (0.65 * sil_c + 0.35 * scg_c)[None, None, :] * np.ones((S, S, 1), dtype=np.float32)
    nrm_bf = _compiler._sobel_height_to_normal(a_bru_face * 0.35, 2.0).astype(np.float32)
    virt_bru_face = {"albedo_lin": alb_bf.astype(np.float32), "normal_xyz": nrm_bf, "roughness": np.full((S, S), 0.34, np.float32), "alpha": a_bru_face}

    # 5) Brutal Nephew Clavicle-to-Pectoral Golden Serpent/Jaguar Scale Patches (`_chn/brutal_chest_scales`)
    # Mapped across front chest patch (`u=0..1` right-to-left across chest, `v=0..1` neck-base to mid-pec)
    du_ch = np.abs(u - 0.50)
    # Two broad S-curving bands sweeping down from neck (`du ~ 0.14`) out over upper inner pectorals (`du ~ 0.24`)
    band_c = 0.135 + 0.105 * np.sin(v * math.pi * 0.82)
    band_hw = 0.068 * (1.0 - 0.25 * v)
    in_sband = (v >= 0.04) & (v <= 0.92) & (np.abs(du_ch - band_c) <= band_hw)
    border_sb = (v >= 0.04) & (v <= 0.93) & (np.abs(np.abs(du_ch - band_c) - (band_hw + 0.014)) <= 0.008)
    # Imbricated scale fish/serpent lattice inside `in_sband`
    sc_row = np.floor(v * 26.0)
    sc_u = ((u * 34.0 + 0.5 * (sc_row % 2.0)) % 1.0) - 0.5
    sc_v = ((v * 26.0) % 1.0) - 0.5
    sc_d = np.hypot(sc_u * 1.15, sc_v * 1.15)
    scale_arc = (sc_d > 0.30) & (sc_d < 0.52)
    scale_dot = sc_d < 0.18
    a_scales = (((in_sband & (scale_arc | scale_dot)) | border_sb)).astype(np.float32)
    alb_sc = (0.72 * scg_c + 0.28 * sil_c)[None, None, :] * np.ones((S, S, 1), dtype=np.float32)
    nrm_sc = _compiler._sobel_height_to_normal(a_scales * 0.40, 2.2).astype(np.float32)
    virt_scales = {"albedo_lin": alb_sc.astype(np.float32), "normal_xyz": nrm_sc, "roughness": np.full((S, S), 0.35, np.float32), "alpha": a_scales}

    # 6) Brutal Nephew Swirling Metallic Silver-Gold Arm-Band Tattoos (`_chn/brutal_arm_spirals`)
    swirl_phase = u * 2.0 + 0.42 * np.sin(v * math.pi * 2.5) + v * 3.2
    sw1 = np.abs(((swirl_phase * 2.0) % 1.0) - 0.5) < 0.14
    sw2 = np.abs(((swirl_phase * 2.0 + 0.32) % 1.0) - 0.5) < 0.08
    v_arm_fade = (v >= 0.06) & (v <= 0.94)
    a_arm = ((sw1 | sw2) & v_arm_fade).astype(np.float32)
    alb_arm = (0.68 * sil_c + 0.32 * scg_c)[None, None, :] * np.ones((S, S, 1), dtype=np.float32)
    nrm_arm = _compiler._sobel_height_to_normal(a_arm * 0.35, 2.0).astype(np.float32)
    virt_arm = {"albedo_lin": alb_arm.astype(np.float32), "normal_xyz": nrm_arm, "roughness": np.full((S, S), 0.36, np.float32), "alpha": a_arm}

    # 7) Brutal Nephew Cross-Wrapped Ash-Linen Temple Bandage Stole with Fringed Cutout Hem (`_chn/brutal_linen_bandage`)
    lin_hi = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_ash_linen"]), dtype=np.float32)
    lin_lo = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_ash_dark"]), dtype=np.float32)
    # Alternating left/right herring-crossed 5-cm diagonal bandage wraps (`media_1796032978962_40d37847.jpg`!)
    diag_L = ((v * 9.5 + (u - 0.5) * 1.45) % 1.0)
    diag_R = ((v * 9.5 - (u - 0.5) * 1.45) % 1.0)
    over_R = ((np.floor(v * 4.75).astype(np.int32) + (u > 0.5).astype(np.int32)) % 2) == 0
    wrap_ph = np.where(over_R, diag_R, diag_L)
    seam_dark = np.exp(-((np.minimum(wrap_ph, 1.0 - wrap_ph) / 0.075) ** 2))
    h_lin = np.clip(0.76 - 0.48 * seam_dark + 0.05 * np.sin(u * 160.0), 0.0, 1.0).astype(np.float32)
    alb_lin = lin_hi[None, None, :] * (1.0 - 0.52 * seam_dark[..., None]) + lin_lo[None, None, :] * (0.52 * seam_dark[..., None])
    # Jagged fringed bottom hem (`v > 0.89`)
    fringe_f = 0.89 + 0.095 * (0.5 + 0.5 * np.sin(u * 135.0 + 1.7 * np.cos(u * 43.0)))
    fringe_slit = (v > 0.88) & ((((u * 38.0) % 1.0) < 0.28) | (v > fringe_f))
    a_lin = (~fringe_slit).astype(np.float32)
    nrm_lin = _compiler._sobel_height_to_normal(h_lin, 3.4).astype(np.float32)
    virt_linen = {"albedo_lin": np.clip(alb_lin, 0.0, 1.0).astype(np.float32), "normal_xyz": nrm_lin, "roughness": np.full((S, S), 0.84, np.float32), "alpha": a_lin}

    # 8) Brutal Nephew Jagged Tattered Matte-Obsidian War-Skirt (`_chn/brutal_tattered_obsidian` — true jet-obsidian `#111216`!)
    obs_c = np.asarray(srgb_hex_to_lin("#111318"), dtype=np.float32)
    rib_w = 0.84 + 0.18 * np.sin(u * 92.0) + 0.10 * np.cos(u * 37.0)
    alb_ob = np.clip(obs_c[None, None, :] * rib_w[..., None], 0.0, 1.0).astype(np.float32)
    # Deep irregular battle-shredded vertical tears along lower 26% (`v > 0.74`)
    jag_h = (
        0.75
        + 0.12 * np.sin(u * 47.0 + 0.8)
        + 0.08 * np.cos(u * 113.0 - 0.4)
        + 0.05 * np.sin(u * 229.0)
    )
    shred_gap = (v > 0.78) & (((u * 29.0 + 0.15 * np.sin(v * 18.0)) % 1.0) < (0.34 * np.clip((v - 0.76) / 0.22, 0.0, 1.0)))
    a_obs = ((v <= jag_h) & (~shred_gap)).astype(np.float32)
    h_ob = np.clip(0.50 + 0.22 * np.sin(u * 64.0) * a_obs, 0.0, 1.0).astype(np.float32)
    nrm_ob = _compiler._blend_rnm(_compiler._sobel_height_to_normal(h_ob, 2.8), pat_broc["normal_xyz"] if pat_broc else flat_nrm, 0.35).astype(np.float32)
    virt_obs = {"albedo_lin": alb_ob, "normal_xyz": nrm_ob, "roughness": np.full((S, S), 0.80, np.float32), "alpha": a_obs}
    virt_obs_solid = {"albedo_lin": alb_ob, "normal_xyz": nrm_ob, "roughness": np.full((S, S), 0.78, np.float32), "alpha": None}

    return {
        "_chn/decadent_cranial_tattoo": virt_dec_tat,
        "_chn/decadent_indigo_silk":    virt_indigo,
        "_chn/decadent_usekh_collar":   virt_usekh,
        "_chn/decadent_gold_stole":     virt_stole,
        "_chn/brutal_face_tattoo":      virt_bru_face,
        "_chn/brutal_chest_scales":     virt_scales,
        "_chn/brutal_arm_spirals":      virt_arm,
        "_chn/brutal_linen_bandage":    virt_linen,
        "_chn/brutal_tattered_obsidian": virt_obs,
        "_chn/brutal_obsidian_solid":   virt_obs_solid,
    }


@contextmanager
def chichani_motif_scope():
    verify_chichani_patterns()
    register_palette(CHN_PALETTE_HEX)
    orig_motif = paint_mod.motif
    virt = _build_nephew_virtual_patterns()
    injected_keys: List[str] = []
    for vk, vdata in virt.items():
        for sz in (256, 512, 1024):
            ck = f"{vk}@{sz}"
            _compiler._PATTERN_PBR_CACHE[ck] = vdata
            injected_keys.append(ck)

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in CHN_PATTERNS or base in _CHN_CUSTOM_MOTIFS:
            return _sample_chn_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        for ck in injected_keys:
            _compiler._PATTERN_PBR_CACHE.pop(ck, None)


# ===========================================================================================================
# 2. LAYER-SAFE GEOMETRY & PBR TAGGING HELPERS (`garments-and-armor.md` §1-§3)
# ===========================================================================================================
def _flat(items: Sequence[Any]) -> List[Part]:
    out: List[Part] = []
    for it in items:
        if it is None:
            continue
        if isinstance(it, (list, tuple)):
            out.extend(_flat(it))
        else:
            out.append(it)
    return out


def _tag_pbr(parts_or_part: Any, **pbr_kwargs: Any) -> Any:
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def _dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    chunks = []
    for hp in _flat([host_parts]):
        if getattr(hp, "P", None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, "closed", False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            for uc in (0.25, 0.50, 0.75):
                chunks.append(((1.0 - uc) * Pw[:, :-1] + uc * Pw[:, 1:]).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    if not slv_parts or trunk_pt is None:
        return
    SHOULDER, TOP = core.SHOULDER, core.TOP
    x_sh_piv = abs(float(J("LeftArm")[0]))
    n_ang = 72
    ang_grid = np.linspace(0.0, 2.0 * math.pi, n_ang, endpoint=False)
    R_t = trunk_pt.P.shape[0]
    zs_t = np.array([float(trunk_pt.P[r, :, 2].mean()) for r in range(R_t)])
    order_z = np.argsort(zs_t)
    zs_s = zs_t[order_z]
    r_prof = np.zeros((R_t, n_ang), dtype=np.float64)
    xmax_s = np.zeros(R_t, dtype=np.float64)
    for idx_r, r in enumerate(order_z):
        c2 = spine_at(zs_s[idx_r])[:2]
        dx = trunk_pt.P[r, :, 0] - c2[0]
        dy = trunk_pt.P[r, :, 1] - c2[1]
        rr = np.hypot(dx, dy)
        aa = np.mod(np.arctan2(dx, dy), 2.0 * math.pi)
        ord_a = np.argsort(aa)
        aa_ext = np.concatenate([aa[ord_a] - 2.0 * math.pi, aa[ord_a], aa[ord_a] + 2.0 * math.pi])
        rr_ext = np.tile(rr[ord_a], 3)
        r_prof[idx_r] = np.interp(ang_grid, aa_ext, rr_ext)
        xmax_s[idx_r] = float(np.abs(trunk_pt.P[r, :, 0]).max())

    def _eval_r(pz: float, ang: float) -> float:
        z_cl = float(np.clip(pz, zs_s[0], zs_s[-1]))
        i_hi = int(np.searchsorted(zs_s, z_cl, side="right"))
        i_lo = max(0, min(len(zs_s) - 1, i_hi - 1))
        i_hi = max(0, min(len(zs_s) - 1, i_hi))
        tz = 0.0 if i_lo == i_hi else (z_cl - zs_s[i_lo]) / max(zs_s[i_hi] - zs_s[i_lo], 1e-9)
        a_f = (float(ang) % (2.0 * math.pi)) / (2.0 * math.pi) * n_ang
        j0 = int(math.floor(a_f)) % n_ang
        j1 = (j0 + 1) % n_ang
        ta = a_f - math.floor(a_f)
        r0 = (1.0 - ta) * r_prof[i_lo, j0] + ta * r_prof[i_lo, j1]
        r1 = (1.0 - ta) * r_prof[i_hi, j0] + ta * r_prof[i_hi, j1]
        return (1.0 - tz) * r0 + tz * r1

    for sp in slv_parts:
        if sp.P.shape[0] < 1:
            continue
        for c_i in range(sp.P.shape[1]):
            px, py, pz = float(sp.P[0, c_i, 0]), float(sp.P[0, c_i, 1]), float(sp.P[0, c_i, 2])
            ax = abs(px)
            if ax < x_sh_piv + 0.008 and pz >= SHOULDER - 0.045:
                c2 = spine_at(min(pz, TOP))[:2]
                dx, dy = px - c2[0], py - c2[1]
                r_cur = math.hypot(dx, dy)
                ang = math.atan2(dx, dy) % (2.0 * math.pi)
                r_lim = _eval_r(min(pz, float(zs_s[-1])), ang) - 0.0058
                if r_cur > r_lim > 0.04 and r_cur > 1e-6:
                    sp.P[0, c_i, 1] = c2[1] + dy * (r_lim / r_cur)
                if abs(dy) < 0.064:
                    valid_zm = zs_s[xmax_s >= ax - 0.005]
                    if len(valid_zm):
                        z_roof_m = float(valid_zm.max()) - 0.0048
                        if pz > z_roof_m:
                            sp.P[0, c_i, 2] = z_roof_m

    chunks_s = []
    for sp in slv_parts:
        if sp.P.shape[0] < 2:
            continue
        P_top = sp.P[:min(5, sp.P.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s.extend([P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)])
        for ur_s in (0.25, 0.50, 0.75):
            Pr_s = (1.0 - ur_s) * P_w[:-1] + ur_s * P_w[1:]
            chunks_s.append(Pr_s[:, :-1].reshape(-1, 3))
            chunks_s.append((0.5 * (Pr_s[:, :-1] + Pr_s[:, 1:])).reshape(-1, 3))
    if not chunks_s:
        return
    slv_root_pts = np.vstack(chunks_s)
    slv_med = slv_root_pts[(np.abs(slv_root_pts[:, 0]) <= 0.295) & (slv_root_pts[:, 2] >= SHOULDER - 0.095)]
    if len(slv_med):
        slv_tree = cKDTree(slv_med)
        for r_m_i in range(trunk_pt.P.shape[0]):
            for c_m_i in range(trunk_pt.P.shape[1]):
                mp_pt = trunk_pt.P[r_m_i, c_m_i]
                if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= SHOULDER - 0.090:
                    d_s, idx_s = slv_tree.query(mp_pt)
                    if float(d_s) < 0.042:
                        sp_v = slv_med[int(idx_s)]
                        c2 = spine_at(min(float(mp_pt[2]), TOP))[:2]
                        dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                        r_m_cur = math.hypot(dx_m, dy_m)
                        r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                        if r_m_cur < r_s_cur + 0.0130 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0130) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0090:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0090


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14, n: int = 28) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_gorget(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.092, v_point: float = 0.022, clearance: float = 0.0098) -> Part:
    """Idle-safe `role='band'` pectoral gorget/yoke clamped medial to `|LeftArm.x| - 0.006` and smoothly bridging bust valley."""
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.102), rows=9, n=52, scallop=0.0, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_s, endpoint=False)
    front_v = np.power(np.clip(-np.cos(angs), 0.0, 1.0), 2.8)
    for r_i in range(1, R_s):
        sh.P[r_i, :, 2] -= float(v_point) * ((r_i / float(R_s - 1)) ** 1.15) * front_v

    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                req_L = L_out
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    sh.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.018:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.022
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    sh.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    sh.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        sh.no_conform = True
    sh.role = "band"
    return sh


def _proud_pauldrons(gid: str, paint: Any, host_parts: Any, reach: float = 0.21, clearance: float = 0.0105) -> List[Part]:
    surf = _dense_surface_pts(host_parts)
    out = []
    for side in (L, R):
        pl = pauldron(f"{gid}_pld_{side[0]}", side, paint, reach=reach, ease=0.026, flare_end=1.04, span=1.50, rows=6, n=16)
        if surf is not None and len(surf) >= 16:
            tree = cKDTree(surf)
            R_p, C_p = pl.P.shape[:2]
            c_piv = J(side + "Arm").copy()
            for r_i in range(R_p):
                clr = float(clearance) + 0.0018 * math.sin(math.pi * r_i / max(R_p - 1, 1))
                for c_i in range(C_p):
                    p_cur = pl.P[r_i, c_i]
                    v_out = p_cur - c_piv
                    L_v = float(np.linalg.norm(v_out))
                    if L_v > 1e-6:
                        u_v = v_out / L_v
                        d_nn, i_nn = tree.query(p_cur, k=min(36, len(surf)))
                        nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                        if len(nb):
                            nb_v = nb - c_piv[None, :]
                            nb_L = np.linalg.norm(nb_v, axis=1)
                            ok = ((nb_v @ u_v) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                            if ok.any():
                                req_L = float((nb_v[ok] @ u_v).max()) + clr
                                if L_v < req_L:
                                    pl.P[r_i, c_i] = c_piv + u_v * req_L
        pl.no_conform = True
        pl.role = "pauldron"
        out.append(pl)
    return out


def _proud_baldric(name: str, paint: Any, host_parts: Any, width: float = 0.054, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.104
                if abs(px) > x_lim:
                    px = math.copysign(x_lim, px)
                    s.P[r_i, c_i, 0] = px
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
                v_out = s.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.42)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(sh_z := s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.025:
                    dx, dy = px2 - float(c2[0]), sh_z - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.020
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.role = "band"
    return s


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0094) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role="band")
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_b - 1, 1))
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.024
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            for c_i in range(C_b):
                dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
                dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    b_pt.role = "band"
    return b_pt


def _centerline_medallion(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0]) + float(x_off)
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.016) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.020) & (surf[:, 1] < -0.03)
        if not m.any():
            m = (np.abs(surf[:, 0] - tx) <= 0.028) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.028) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([float(x_off) * 1.8, -1.0, 0.0], dtype=np.float64)
    n_out /= np.linalg.norm(n_out)
    side_v = np.cross(np.array([0.0, 0.0, 1.0]), n_out)
    side_v /= np.linalg.norm(side_v)
    p_ctr = np.array([tx, y_front - 0.0040, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.010)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint, f0=f0, ease=ease))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00, ease=ease, flare=0.004, rows=9, n=28)
            c28.role = "cuff"
            c28.side = side[0]
            R_c = c28.P.shape[0]
            for r_i in range(R_c):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    c28.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                elif r_i == 0:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0078) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
            pts.append(c28)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)
    return pts


def _tucked_trousers(gid: str, paint: Any, ease: float = 0.013, ease_end: float = 0.0078, bag: float = 0.008) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _proud_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, ease_top: float = 0.0088, upturned_paint: Any = None) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0002)
    if upturned_paint is not None:
        for s_tag, s_full in (("L", "Left"), ("R", "Right")):
            foot_pt = next((p for p in bt if getattr(p, "name", "").endswith(f"_foot_{s_tag}")), None)
            if foot_pt is not None:
                v_ft = foot_pt.P.reshape(-1, 3)
                p_tip = v_ft[int(np.argmin(v_ft[:, 1]))].copy()
                curl_pts = [
                    np.array([p_tip[0], p_tip[1] + 0.018, 0.049]),
                    np.array([p_tip[0], p_tip[1] + 0.005, 0.056]),
                    np.array([p_tip[0], p_tip[1] + 0.003, 0.067]),
                    np.array([p_tip[0], p_tip[1] + 0.013, 0.072]),
                ]
                curl = tube(f"{gid}_toe_curl_{s_tag}", curl_pts, [0.010, 0.008, 0.006, 0.004], upturned_paint, n=8, rigid_joint=s_full + "ToeBase")
                curl.role = "cuff"
                curl.side = s_tag
                bt.append(curl)
    return bt


def _spherical_skull_bowl(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0180,
    crown_lift: float = 0.0185,
    bulge: float = 0.0,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed cranium bowl (`garments-and-armor.md` §3.2 — zero ogive spires)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0170)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0190)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]

    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = float(f_low) + (f_brow_use - float(f_low)) * (w ** 0.78)

    rim_pts = np.zeros((n, 3), dtype=np.float64)
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        he = first_hit(c_sph, d)
        r_eq[j] = (float(he) if (he is not None and 0.045 < he < 0.155) else 0.096) + ease_use
        f0 = float(f_rim[j])
        c_ray0 = a + (b - a) * max(f0, 0.18)
        h0 = first_hit(c_ray0, d)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.155) else (r_eq[j] - ease_use)) + ease_use
        rim_pts[j] = (a + (b - a) * f0) + d * r0

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    Q[0] = rim_pts
    for j, d in enumerate(ds):
        v0 = rim_pts[j] - c_sph
        z0_rel = float(np.dot(v0, up))
        r0_hor = float(np.dot(v0, d))
        phi0 = math.atan2(z0_rel, max(r0_hor, 1e-4))
        phi_top = 0.5 * math.pi - 0.035
        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.12) / 0.76))) ** 0.90) * math.cos(max(0.0, phi))
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use + lat_swell
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190)
                pt = c_sph + u_sph * (rs_base + clr_s) + d * lat_swell
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _extrude_nape_guard_from_bowl(name: str, bowl: Part, paint: Any, drop: float = 0.068, flare: float = 0.022, span_cols: int = 17) -> Part:
    """Extrude rear lobster-tail / pelt / silk neck guard directly from `bowl.P[0]` (`garments-and-armor.md` §3.2)."""
    n_tot = bowl.P.shape[1]
    half = span_cols // 2
    cols = [(k % n_tot) for k in range(-half, half + 1)]
    rim = bowl.P[0, cols].copy()
    a, b, up, bk, left = head_frame()
    R_g = 6
    Q = np.zeros((R_g, len(cols), 3), dtype=np.float64)
    for ri in range(R_g):
        u = ri / float(R_g - 1)
        for cj, p0 in enumerate(rim):
            v_lat = p0 - a
            v_hor = v_lat - up * float(np.dot(v_lat, up))
            v_hor /= max(float(np.linalg.norm(v_hor)), 1e-6)
            Q[ri, cj] = p0 - up * (drop * u) + v_hor * (flare * (u ** 1.2))
    return Part(name, Q, False, ["body"] * R_g, paint, rigid_joint="Head")


def _brow_band(name: str, paint: Any, f0: float = 0.65, f1: float = 0.81, ease: float = 0.0205, flare: float = 0.005, rows: int = 5, n: int = 40) -> Part:
    a, b, _, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    ff0 = max(float(f0), float(f_eyes) + 0.10, 0.64)
    ff1 = max(float(f1), ff0 + 0.11)
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    w_front = np.array([0.5 - 0.5 * math.cos(an) for an in angs], dtype=np.float64)
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u_top = 1.0 - i / float(max(rows - 1, 1))
        e_cur = ease + flare * u_top
        for j, d in enumerate(ds):
            wf = float(w_front[j])
            f_lo = 0.36 * (1.0 - wf) + ff0 * wf
            f_hi = 0.62 * (1.0 - wf) + ff1 * wf
            f_ij = f_lo + (f_hi - f_lo) * u_top
            c = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.30), 0.88)
            r_hit = first_hit(c_ray, d)
            r_b = float(r_hit) if (r_hit is not None and 0.045 < r_hit < 0.155) else 0.096
            Q[i, j] = c + d * (r_b + e_cur)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12 mm` inner, `+55 mm` outer) + flush `5x7` open lashing patch (`garments-and-armor.md` §2.3)."""
    zc = (core.CHEST - 0.012) if z_center is None else float(z_center)
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])

    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.055
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (
                (ts[:, 1] > 0.03)
                & (np.abs(ts[:, 0]) <= hw + 0.035)
                & (ts[:, 2] >= zc - hh - 0.045)
                & (ts[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.015)

    rows_p, n_half = 9, 8
    Q = np.zeros((rows_p, 2 * n_half, 3), dtype=np.float64)
    xs_f = np.linspace(-hw, hw, n_half)
    xs_b = xs_f[::-1]
    for r_i in range(rows_p):
        v = r_i / float(rows_p - 1)
        zz = (zc + hh) - 2.0 * hh * v
        taper = 0.90 + 0.10 * math.sin(math.pi * v)
        for j, x_raw in enumerate(xs_f):
            xx = x_raw * taper
            camber = -0.0020 * ((x_raw / max(hw, 1e-4)) ** 2)
            Q[r_i, j] = [xx, y_mount + camber, zz]
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            ro = np.array([xx, 0.36, zz], dtype=np.float64)
            hd = first_hit(ro, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
            y_skin = (0.36 - float(hd)) if hd is not None else (y_bare_p95 - 0.006)
            Q[r_i, n_half + j] = [xx, min(y_skin + 0.012, y_mount - 0.016), zz]

    pad = Part(f"{gid}_dorsal_pad", Q, True, ["body"] * rows_p, pad_paint, rigid_joint="Spine2", role="drape")
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.0022 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    lashmat = Part(f"{gid}_lashmat", Q_m, False, ["body"] * rows_m, pad_paint, rigid_joint="Spine2", role="drape")
    lashmat.no_conform = True

    return [pad, lashmat], np.array([0.0, y_mount, zc], dtype=np.float64)


def _dorsal_box(
    name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0030
) -> Tuple[Part, np.ndarray]:
    cy = float(p_mount[1]) + 0.5 * float(depth) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    n = 16
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_arr = np.array(ring, dtype=np.float64)
    rows = []
    for z_off, sc in (
        (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
        (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
    ):
        rows.append(c + np.array([0.0, 0.0, z_off]) + ring_arr * sc)
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _dorsal_cape(name: str, z_bot: float, paint: Any, host_torso_parts: Any) -> Part:
    """Pure cloth dorsal cape (`0` rigid sub-parts, `Gate 5B`/`5D` monotonic slope)."""
    is_long = float(z_bot) < core.CROTCH + 0.02
    zb = min(float(z_bot), core.CROTCH - 0.12) if is_long else float(z_bot)
    pt = cape(name, zb, paint, ease=0.024, flare=0.10 if is_long else 0.075, rows=24 if is_long else 18, n=36, stiff=0.88, back_push=0.0)
    coat_list = _flat([host_torso_parts])
    coat_part = coat_list[0] if coat_list else None
    coat_surf = _dense_surface_pts(coat_part)
    all_surf = _dense_surface_pts(coat_list)
    body_tree = cKDTree(core.CO)
    R_c, C_c = pt.P.shape[:2]
    zt = float(pt.P[0, :, 2].mean())
    z_arm = float(J("LeftArm")[2])

    for ri in range(min(4, R_c)):
        w_clasp = 1.0 - ri / 4.0
        x_cap = 0.090 * w_clasp + 0.146 * (1.0 - w_clasp)
        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            if abs(px) > x_cap:
                px = math.copysign(x_cap, px)
            if abs(px) >= 0.052:
                hd = first_hit(np.array([px, py, core.TOP + 0.12]), np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                if hd is not None:
                    z_trp = (core.TOP + 0.12 - float(hd)) + 0.018
                    pz = min(pz, w_clasp * z_trp + (1.0 - w_clasp) * pz)
            pt.P[ri, cj] = [px, py, pz]
            d_sk, idx_sk = body_tree.query(pt.P[ri, cj])
            target_max = 0.024 + 0.004 * ri
            if float(d_sk) > target_max:
                p_sk = core.CO[int(idx_sk)]
                v_sk = pt.P[ri, cj] - p_sk
                pt.P[ri, cj] = p_sk + v_sk * (target_max / max(float(d_sk), 1e-6))

    if not is_long:
        for ri in range(R_c):
            u_r = ri / float(max(R_c - 1, 1))
            x_lim_m = 0.092 + 0.064 * u_r
            pt.P[ri, :, 0] = np.clip(pt.P[ri, :, 0], -x_lim_m, x_lim_m)

    y_med_prev = None
    for ri in range(R_c):
        u = ri / float(R_c - 1)
        pz_row = float(pt.P[ri, :, 2].mean())
        u_crotch = min(1.0, max(0.0, (zt - pz_row) / max(0.10, zt - core.CROTCH)))
        if pz_row >= z_arm - 0.185:
            sweep_extra = 0.006 * u
            surf_use = all_surf if not is_long else coat_surf
            clr_min, clr_max = (0.008, 0.015) if ri <= 2 else (0.015, 0.022)
        else:
            u_low = min(1.0, max(0.0, (z_arm - 0.185 - pz_row) / max(0.12, (z_arm - 0.185) - core.CROTCH)))
            sweep_extra = 0.012 + (0.056 if is_long else 0.024) * (u_low ** 1.05)
            surf_use = all_surf
            clr_min, clr_max = 0.026 + 0.020 * u_low, 0.99

        z_m = (np.abs(surf_use[:, 2] - pz_row) <= 0.026) & (surf_use[:, 1] > 0.02) if (surf_use is not None and len(surf_use)) else None
        tv = surf_use[z_m] if (z_m is not None and z_m.any()) else None
        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            y_req = py + sweep_extra
            if tv is not None:
                nx_m = np.abs(tv[:, 0] - px) <= 0.030
                if nx_m.any():
                    y_coat = float(np.percentile(tv[nx_m, 1], 92))
                    y_req = min(max(y_req, y_coat + clr_min), y_coat + clr_max)
            if is_long and ri >= 6 and u_crotch >= 0.84:
                c_cr = spine_at(core.CROTCH + 0.02)
                hy_cr = first_hit(np.array([px * 0.55, float(c_cr[1]), core.CROTCH + 0.02]), BACK_DIR, maxd=0.26, bvh=core.BVH_T)
                y_glute = float(c_cr[1]) + (float(hy_cr) if hy_cr is not None else 0.112)
                w_cr = min(1.0, (u_crotch - 0.84) / 0.16)
                y_req = max(y_req, (1.0 - w_cr) * y_req + w_cr * (y_glute + 0.084))
            pt.P[ri, cj, 1] = y_req

        if ri == 0:
            for cj in range(C_c):
                d_sk0, idx_sk0 = body_tree.query(pt.P[0, cj])
                if float(d_sk0) > 0.028:
                    p_sk0 = core.CO[int(idx_sk0)]
                    v_sk0 = pt.P[0, cj] - p_sk0
                    pt.P[0, cj] = p_sk0 + v_sk0 * (0.028 / max(float(d_sk0), 1e-6))
        elif ri >= 2:
            row_cp = pt.P[ri].copy()
            pt.P[ri, 1:-1, 1] = 0.50 * row_cp[1:-1, 1] + 0.25 * (row_cp[:-2, 1] + row_cp[2:, 1])
            if tv is not None:
                for cj in range(C_c):
                    nx_c = np.abs(tv[:, 0] - float(pt.P[ri, cj, 0])) <= 0.028
                    if nx_c.any():
                        pt.P[ri, cj, 1] = max(float(pt.P[ri, cj, 1]), float(np.percentile(tv[nx_c, 1], 92)) + clr_min)

        y_med = float(np.median(pt.P[ri, C_c // 2 - 3:C_c // 2 + 4, 1]))
        if y_med_prev is not None and (is_long and ri >= 2 or pz_row < z_arm - 0.185):
            dz_row = max(0.01, float(pt.P[ri - 1, :, 2].mean() - pz_row))
            min_dy = (-0.11 if pz_row >= z_arm - 0.185 else 0.05) * dz_row
            max_dy = 0.38 * dz_row
            if y_med < y_med_prev + min_dy:
                pt.P[ri, :, 1] += (y_med_prev + min_dy) - y_med
                y_med = y_med_prev + min_dy
            elif y_med > y_med_prev + max_dy:
                pt.P[ri, :, 1] -= y_med - (y_med_prev + max_dy)
                y_med = y_med_prev + max_dy
        y_med_prev = y_med

    if is_long:
        z_spine_anchor = float(J("Spine")[2])
        r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_spine_anchor)))
        r_spine = min(max(r_spine, 4), R_c - 3)
        pt.cloth = {"start": r_spine, "stiff": 0.88, "layer": 2}
    else:
        pt.cloth = {"start": 5, "stiff": 0.88, "layer": 2}
    pt.role = "drape"
    pt.no_conform = True
    return pt


def _sanitize_chn_glb(glb_path: Path, slot: str) -> Tuple[float, float]:
    """Guarantee `0.0000` `Head` bone weight on all non-`head` slots and slim RGBA PNG cutout maps cleanly (`<= 490 KB`)."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]

    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    sk_nodes = j["skins"][0]["joints"]
    j_names = [j["nodes"][ni].get("name", "") for ni in sk_nodes]
    head_idx_set = {i for i, nm in enumerate(j_names) if nm == "Head" or nm.startswith("Head")}
    spine2_idx = j_names.index("Spine2") if "Spine2" in j_names else 0

    JJ = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.int32)
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32)
    WW = (WW_raw / 255.0) if (w_acc.get("normalized") and w_acc.get("componentType") == 5121 and float(WW_raw.max()) > 1.5) else WW_raw.copy()

    dirty = False
    if slot != "head" and head_idx_set:
        for vi in range(len(JJ)):
            if any(int(JJ[vi, s_k]) in head_idx_set and float(WW[vi, s_k]) > 0.0 for s_k in range(4)):
                dirty = True
                merged: Dict[int, float] = {}
                for s_k in range(4):
                    ji, wt = int(JJ[vi, s_k]), float(WW[vi, s_k])
                    if wt > 0.0:
                        dst_j = spine2_idx if ji in head_idx_set else ji
                        merged[dst_j] = merged.get(dst_j, 0.0) + wt
                if not merged:
                    merged[spine2_idx] = 1.0
                top4 = sorted(merged.items(), key=lambda kv: -kv[1])[:4]
                JJ[vi] = 0
                WW[vi] = 0.0
                tot = sum(v for _, v in top4)
                for s_k, (ji, wt) in enumerate(top4):
                    JJ[vi, s_k] = ji
                    WW[vi, s_k] = wt / max(tot, 1e-6)
        if dirty:
            j_acc = j["accessors"][at["JOINTS_0"]]
            j_dtype = np.uint16 if j_acc["componentType"] == 5123 else np.uint8
            bv_blobs[j_acc["bufferView"]] = np.ascontiguousarray(JJ.astype(j_dtype)).tobytes()
            W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
            diff_w = 255 - W_i.sum(axis=1)
            max_col = np.argmax(W_i, axis=1)
            W_i[np.arange(len(W_i)), max_col] = np.clip(W_i[np.arange(len(W_i)), max_col] + diff_w, 0, 255)
            w_acc["componentType"] = 5121
            w_acc["normalized"] = True
            j["bufferViews"][w_acc["bufferView"]].pop("byteStride", None)
            bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()

    max_head_w = 0.0
    if head_idx_set:
        for s_k in range(4):
            mask_h = np.isin(JJ[:, s_k], list(head_idx_set))
            if mask_h.any():
                max_head_w = max(max_head_w, float(WW[mask_h, s_k].max()))

    has_png_cutout = any(im_m.get("mimeType") == "image/png" for im_m in j.get("images", []))
    for im_meta in j.get("images", []):
        nm_im = str(im_meta.get("name", ""))
        if im_meta.get("mimeType") == "image/png":
            ibv = im_meta["bufferView"]
            raw_png = bv_blobs[ibv]
            if len(raw_png) > 135000:
                im_rgba = Image.open(io.BytesIO(raw_png)).convert("RGBA")
                target_sz = (512, 512)
                rgb_s = im_rgba.convert("RGB").resize(target_sz, Image.LANCZOS)
                alp_s = im_rgba.getchannel("A").resize(target_sz, Image.BILINEAR)
                alp_np = (np.asarray(alp_s, dtype=np.float32) >= 112.0).astype(np.uint8) * 255
                merged_rgba = Image.merge("RGBA", (*rgb_s.split(), Image.fromarray(alp_np, "L")))
                buf = io.BytesIO()
                merged_rgba.save(buf, "PNG", optimize=True)
                if len(buf.getvalue()) < len(raw_png):
                    bv_blobs[ibv] = buf.getvalue()
                    dirty = True
        elif has_png_cutout and im_meta.get("mimeType") == "image/jpeg" and nm_im.endswith("_normal"):
            ibv = im_meta["bufferView"]
            raw_jpg = bv_blobs[ibv]
            if len(raw_jpg) > 85000:
                im_n = Image.open(io.BytesIO(raw_jpg)).convert("RGB").resize((512, 512), Image.LANCZOS)
                buf_n = io.BytesIO()
                im_n.save(buf_n, "JPEG", quality=82, subsampling=2, optimize=True)
                if len(buf_n.getvalue()) < len(raw_jpg):
                    bv_blobs[ibv] = buf_n.getvalue()
                    dirty = True

    if dirty:
        buf_parts, off = [], 0
        for k_bv, v_bv in enumerate(j["bufferViews"]):
            data = bv_blobs[k_bv]
            pad = (-off) % 4
            buf_parts.append(b"\0" * pad)
            off += pad
            v_bv["byteOffset"] = off
            v_bv["byteLength"] = len(data)
            buf_parts.append(data)
            off += len(data)
        binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
        j["buffers"] = [{"byteLength": len(binb)}]
        js = json.dumps(j, separators=(",", ":")).encode()
        js += b" " * ((-len(js)) % 4)
        out_bytes = (
            struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
            + struct.pack("<II", len(js), 0x4E4F534A) + js
            + struct.pack("<II", len(binb), 0x004E4942) + binb
        )
        glb_path.write_bytes(out_bytes)
        return len(out_bytes) / 1024.0, max_head_w
    return glb_path.stat().st_size / 1024.0, max_head_w


def _head_tattoo_shell(
    name: str,
    paint: Any,
    virt_pat: str,
    offset_m: float = 0.0012,
    metallic: float = 0.0,
    roughness: float = 0.78,
) -> Part:
    """Build an outside-in raycast (`+1.2 mm` flush, oral-cavity safe) cranial-forehead-cheek-chin cutout tattoo shell
    whose row indices anchor exact facial landmarks (`v=0.00` crown, `v=0.32` brow, `v=0.52` eyes, `v=0.68` nose,
    `v=0.84` mouth, `v=1.00` chin; `u=0.0..1.0` Right-to-Left azimuth, `u=0.50` sagittal midline)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, _ = head_landmarks_exact()
    a = a.copy()
    b = b.copy()
    a[0] = 0.0
    b[0] = 0.0
    R_sh, C_sh = 26, 35
    azs = np.linspace(-0.54 * math.pi, 0.54 * math.pi, C_sh)  # -left = Right (-X), +left = Left (+X)

    # Piecewise landmark-anchored `f` schedule below row 8 (`v = 8/25 = 0.32`)
    fb = max(float(f_brow), float(f_eyes) + 0.11, 0.63)
    fe = float(f_eyes)
    fn = float(f_nose)
    fm = max(0.14, fn * 0.52)
    fc = 0.045
    c_cran = a + (b - a) * fb

    Q = np.zeros((R_sh, C_sh, 3), dtype=np.float64)
    for ri in range(R_sh):
        if ri <= 8:
            # Crown (`ri=0 -> phi=0.46*pi`) sweeping smoothly down to brow (`ri=8 -> phi=0.0`)
            phi = 0.46 * math.pi * (1.0 - ri / 8.0)
            for cj, az in enumerate(azs):
                d_hor = -bk * math.cos(az) + left * math.sin(az)
                d = d_hor * math.cos(phi) + up * math.sin(phi)
                d /= max(float(np.linalg.norm(d)), 1e-9)
                t_in = first_hit(c_cran + d * 0.25, -d, maxd=0.22)
                r_sk = (0.25 - float(t_in)) if (t_in is not None and 0.048 < (0.25 - float(t_in)) < 0.165) else 0.102
                Q[ri, cj] = c_cran + d * (r_sk + offset_m)
        else:
            if ri <= 13:
                f_cur = fb + (fe - fb) * ((ri - 8) / 5.0)
            elif ri <= 17:
                f_cur = fe + (fn - fe) * ((ri - 13) / 4.0)
            elif ri <= 21:
                f_cur = fn + (fm - fn) * ((ri - 17) / 4.0)
            else:
                f_cur = fm + (fc - fm) * ((ri - 21) / 4.0)
            c_ax = a + (b - a) * f_cur
            r_row = np.zeros(C_sh, dtype=np.float64)
            d_row = []
            for cj, az in enumerate(azs):
                # Narrow azimuth gently below jaw/chin so lower rows don't wrap into empty neck air
                az_eff = az * (1.0 - 0.36 * max(0.0, (ri - 17) / 8.0))
                d = -bk * math.cos(az_eff) + left * math.sin(az_eff)
                d /= max(float(np.linalg.norm(d)), 1e-9)
                d_row.append(d)
                t_in = first_hit(c_ax + d * 0.25, -d, maxd=0.22)
                r_cand = (0.25 - float(t_in)) if t_in is not None else -1.0
                r_row[cj] = r_cand if (0.045 < r_cand < 0.175) else 0.095
            # Lightly bridge concave socket/oral dips so the +1.2mm tattoo film glides smoothly across skin
            r_sm = r_row.copy()
            for cj in range(1, C_sh - 1):
                nb_avg = 0.5 * (r_row[cj - 1] + r_row[cj + 1])
                if r_row[cj] < nb_avg - 0.006:
                    r_sm[cj] = nb_avg - 0.003
            for cj in range(C_sh):
                Q[ri, cj] = c_ax + d_row[cj] * (r_sm[cj] + offset_m)

    pt = Part(name, Q, False, ["body"] * R_sh, paint, rigid_joint="Head", role="accessory")
    pt.no_conform = True
    pt.slit_ok = True
    _tag_pbr(
        pt,
        pattern=virt_pat,
        allow_cutout=True,
        alpha_cut=0.44,
        pat_albedo_mix=0.98,
        pat_normal_mix=0.45,
        pat_rep_u=1.0,
        pat_rep_v=1.0,
        roughness=roughness,
        metallic=metallic,
        disable_auto_band_metal=True,
    )
    return pt


def _skin_flush_patch_cyl(
    name: str,
    z_top: float,
    z_bot: float,
    ang0: float,
    ang1: float,
    rows: int,
    cols: int,
    paint: Any,
    virt_pat: str,
    offset_m: float = 0.0013,
    metallic: float = 0.55,
    roughness: float = 0.36,
) -> Part:
    """Build an ultra-flush (`+1.3 mm`) cutout tattoo patch conformed to `Human.body` chest/back skin (`z <= TOP - 0.014`)."""
    z_hi_s = min(max(z_top, z_bot), core.TOP - 0.014)
    z_lo_s = min(z_top, z_bot)
    v_m = (core.CO[:, 2] >= z_lo_s - 0.04) & (core.CO[:, 2] <= z_hi_s + 0.04) & (np.abs(core.CO[:, 0]) <= 0.28)
    pts_b = core.CO[v_m] if v_m.any() else core.CO
    tree = cKDTree(pts_b)
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    zs = np.linspace(z_hi_s, z_lo_s, rows)
    angs = np.linspace(ang0, ang1, cols)
    for r_i, pz in enumerate(zs):
        c_ax = spine_at(max(float(pz), core.CROTCH))
        for c_i, an in enumerate(angs):
            d_xy = np.array([math.sin(an), math.cos(an), 0.0], dtype=np.float64)
            ro = np.array([c_ax[0], c_ax[1], float(pz)], dtype=np.float64) + d_xy * 0.32
            hit = first_hit(ro, -d_xy, maxd=0.30, bvh=core.BVH_T)
            if hit is not None and 0.03 < float(hit) < 0.28:
                p_skin = ro - d_xy * float(hit)
            else:
                _, idx = tree.query(np.array([c_ax[0] + d_xy[0] * 0.13, c_ax[1] + d_xy[1] * 0.11, float(pz)]))
                p_skin = pts_b[int(idx)].copy()
            Q[r_i, c_i] = p_skin + d_xy * offset_m
            if Q[r_i, c_i, 2] > core.TOP - 0.014:
                Q[r_i, c_i, 2] = core.TOP - 0.014

    pt = Part(name, Q, False, ["body"] * rows, paint, role="accessory")
    pt.no_conform = True
    pt.slit_ok = True
    _tag_pbr(
        pt,
        pattern=virt_pat,
        allow_cutout=True,
        alpha_cut=0.44,
        pat_albedo_mix=0.98,
        pat_normal_mix=0.45,
        pat_rep_u=1.0,
        pat_rep_v=1.0,
        roughness=roughness,
        metallic=metallic,
        disable_auto_band_metal=True,
    )
    return pt


def _skin_flush_limb_band(
    name: str,
    p_start: np.ndarray,
    p_end: np.ndarray,
    ang0: float,
    ang1: float,
    rows: int,
    cols: int,
    paint: Any,
    virt_pat: str,
    side_char: str,
    offset_m: float = 0.0013,
    metallic: float = 0.55,
    roughness: float = 0.36,
) -> Part:
    """Build an ultra-flush (`+1.3 mm`) cutout tattoo sleeve-band around an upper arm or forearm (`core.BVH_A`)."""
    ax_v = p_end - p_start
    u_ax = ax_v / max(float(np.linalg.norm(ax_v)), 1e-6)
    ref = np.array([0.0, 1.0, 0.0]) if abs(float(u_ax[1])) < 0.85 else np.array([1.0, 0.0, 0.0])
    e1 = np.cross(u_ax, ref)
    e1 /= max(float(np.linalg.norm(e1)), 1e-6)
    e2 = np.cross(u_ax, e1)
    e2 /= max(float(np.linalg.norm(e2)), 1e-6)

    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    for r_i in range(rows):
        c_pt = p_start + ax_v * (r_i / float(max(rows - 1, 1)))
        for c_i in range(cols):
            an = ang0 + (ang1 - ang0) * (c_i / float(max(cols - 1, 1)))
            d_rad = e1 * math.cos(an) + e2 * math.sin(an)
            ro = c_pt + d_rad * 0.22
            hit = first_hit(ro, -d_rad, maxd=0.20, bvh=core.BVH_A)
            r_skin = (0.22 - float(hit)) if (hit is not None and 0.02 < float(hit) < 0.205) else 0.062
            p_pt = c_pt + d_rad * (r_skin + offset_m)
            if p_pt[2] > core.TOP - 0.015:
                p_pt[2] = core.TOP - 0.015
            Q[r_i, c_i] = p_pt

    pt = Part(name, Q, False, ["body"] * rows, paint, role="accessory", side=side_char)
    pt.is_arm = True
    pt.no_conform = True
    _tag_pbr(
        pt,
        pattern=virt_pat,
        allow_cutout=True,
        alpha_cut=0.44,
        pat_albedo_mix=0.98,
        pat_normal_mix=0.45,
        pat_rep_u=1.0,
        pat_rep_v=1.0,
        roughness=roughness,
        metallic=metallic,
        disable_auto_band_metal=True,
    )
    return pt


def _chn_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pnt = getattr(pt, "paint", None) or {}
        if pnt.get("bands") and "pbr_bands" not in pbr_d:
            _, len_m = pt.lengths()
            len_m = max(float(len_m), 1e-4)
            p_bands = []
            for b_tup in pnt.get("bands", []):
                if len(b_tup) >= 5 and isinstance(b_tup[0], str):
                    where_b, f0_b, f1_b, _, fg_c = b_tup[:5]
                    fg_arr = np.asarray(fg_c, dtype=np.float32)
                    if fg_arr[0] > 0.32 and fg_arr[1] > 0.18 and fg_arr[0] > fg_arr[2] * 1.6:
                        if where_b == "bottom":
                            z0_b, z1_b = max(0.0, len_m - float(f1_b)), max(0.0, len_m - float(f0_b))
                        else:
                            z0_b, z1_b = float(f0_b), float(f1_b)
                        if z1_b > z0_b:
                            p_bands.append((z0_b, z1_b, 0.92, 0.25))
            if p_bands:
                pbr_d["pbr_bands"] = p_bands
        pt.pbr = pbr_d
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="chichani",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
            if not ent["hide_parts"]:
                ent.pop("hide_parts", None)
    glb_p = GODOT_CHAR_DIR / ent["glb"]
    kb, max_hw = _sanitize_chn_glb(glb_p, slot)
    if slot != "head":
        assert max_hw == 0.0, f"[RIG FAIL] {gid} ({slot}) has non-zero Head weight {max_hw}!"
    assert kb <= 1250.0, f"[SIZE FAIL] {gid} is {kb:.1f} KB > 1250 KB budget!"
    return ent


# ===========================================================================================================
# 3. SIX CHICHANI ARMS-MATCHED MARTIAL TIERS (`chn_{m,f}_*`, `6 x 6 x 2 = 72` PIECES)
# ===========================================================================================================
def _tier_1_jaguar_cuauhocelotl(s: str) -> List[Dict[str, Any]]:
    """1. `voth_jaguar_claw_cuauhocelotl` — `R: msh_voth_jaguar_claw_axe`, `L: msh_voth_jaguar_fang_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_obs = P("chn_obsidian", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_solar_gold"),
    ], fabric="stone.obsidian.pancake_flaked")
    p_gold = P("chn_solar_gold", 0.02, [
        B("bottom", 0.0, 0.010, "solid", "chn_jade_inlay"),
    ], fabric="metal.gold")
    p_pelt = P("chn_jaguar_ochre", 0.07, [
        B("bottom", 0.0, 0.024, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.14)], fabric="fur.short")

    # HEAD: Forged obsidian & solar-gold open-face jaguar casque + spotted pelt nape curtain + ear bosses
    gid_h = f"chn_{s}_jaguar_fang_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_obs, f_brow=0.65, ease=0.0185), pattern="voth/inlay-jade-gold", pat_albedo_mix=0.35)
    rim = _brow_band(gid_h + "_diadem", p_gold, f0=0.65, f1=0.79, ease=0.022)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_pelt_nape", bowl, p_pelt, drop=0.072, flare=0.026)
    a, b, up, bk, left = head_frame()
    ears = []
    for sx, stag in ((-1.0, "R"), (1.0, "L")):
        c_ear = a + (b - a) * 0.88 + left * (sx * 0.074) - bk * 0.010
        er = rosette(f"{gid_h}_ear_{stag}", c_ear, left * sx + up * 0.55, -bk, 0.028, p_gold, n=12, thick=0.012, rigid_joint="Head")
        ears.append(er)
    comb = crest(gid_h + "_comb", 0.028, p_gold, host_part=bowl)
    items.append(_chn_compile(gid_h, "Cuauhocelotl Obsidian & Gold Jaguar-Fang Casque", "head", [bowl, rim, nape, ears, comb], covers_hair=True))

    # TORSO: Quilted ichcahuipilli & jaguar-pelt war-tunic + obsidian-gold solar gorget & pauldrons
    gid_t = f"chn_{s}_jaguar_cuauhocelotl_cuirass"
    trunk_p = P("chn_jaguar_ochre", 0.06, [
        B("bottom", 0.0, 0.048, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [
        PN(0.0, 0.28, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.15),
        PN(0.28, 0.72, "chn_inlay_jade_gold", "chn_solar_gold", "chn_obsidian", 0.16, down=0.56),
        PN(0.72, 1.0, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.15),
    ], fabric="cloth.quilted.diamond")
    trunk = _tag_pbr(
        torso_tube(gid_t + "_trunk", TOP - 0.004, WAIST - 0.058, 0.022, trunk_p, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/inlay-jade-gold", pat_albedo_mix=0.30,
    )
    slvs = _tapered_sleeves(gid_t, p_pelt)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.028)
    gorget = _proud_gorget(gid_t + "_gorget", 0.114, p_gold, [trunk], drop=0.092, v_point=0.024)
    plds = _proud_pauldrons(gid_t, p_obs, [trunk, gorget])
    belt_p = P("chn_imperial_purple", 0.05, [
        B("top", 0.0, 0.008, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.008, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.06)], fabric="cloth.brocade.damask")
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, belt_p, [trunk]), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.52)
    med = _centerline_medallion(gid_t + "_sun_disc", CHEST + 0.015, 0.034, p_gold, [trunk, gorget])
    items.append(_chn_compile(gid_t, "Cuauhocelotl Jaguar-Pelt & Obsidian-Gold War-Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, med]))

    # GLOVES: Articulated full gloves + gilded bronze & obsidian-splint claw vambraces
    gid_g = f"chn_{s}_jaguar_claw_vambraces"
    cuff_p = P("chn_sunstep_bronze", 0.03, [
        B("top", 0.0, 0.014, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_obsidian"),
    ], fabric="metal.bronze")
    hand_p = P("chn_char_wood", 0.05, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Cuauhocelotl Gilded Bronze & Obsidian Vambraces", "gloves", _sealed_gloves(gid_g, cuff_p, hand_p)))

    # LEGS: Blïtrit purple chalwar + jaguar-pelt & gilded-bronze hinged tassets
    gid_l = f"chn_{s}_jaguar_pelt_tassets"
    trw_p = P("chn_imperial_purple", 0.05, [
        B("bottom", 0.0, 0.042, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], fabric="cloth.quilted.diamond")
    trw = _tag_pbr(_tucked_trousers(gid_l, trw_p, bag=0.012), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.45)
    tas = hinged_tassets(gid_l, p_obs, trim_paint=p_gold, lames=3, ease=0.025)
    items.append(_chn_compile(gid_l, "Blïtrit Chalwar & Obsidian-Gold Jaguar Tassets", "legs", [trw, tas], legged=True))

    # FEET: Gilded-bronze & jaguar-hide war-boots
    gid_f = f"chn_{s}_jaguar_obsidian_greaves"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli")
    shaft_p = P("chn_jaguar_umber", 0.05, [B("top", 0.0, 0.024, "solid", "chn_solar_gold")], fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Cuauhocelotl Jaguar-Hide & Gold Greave-Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_pelt)))

    # BACK: Two-surface dorsal pad + gilded solar-jaguar back-standard & obsidian dart quiver
    gid_b = f"chn_{s}_jaguar_sun_banner_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_pelt, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_quiver_box", pm, -0.02, 0.0, 0.14, 0.21, 0.056, p_obs)
    sun_med = rosette(gid_b + "_sun_halo", pc + np.array([0.0, 0.032, 0.09]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.072, p_gold, n=18, thick=0.014, rigid_joint="Spine2")
    mast = tube(gid_b + "_mast", [pc + np.array([0.0, 0.018, -0.09]), pc + np.array([0.0, 0.026, 0.17])], [0.010, 0.008], p_gold, n=8, rigid_joint="Spine2")
    items.append(_chn_compile(gid_b, "Cuauhocelotl Gilded Solar-Jaguar Back-Standard", "back", _lock_dorsal([pad_pts, case_pt, sun_med, mast])))
    return items


def _tier_2_mothwing_aegis_guard(s: str) -> List[Dict[str, Any]]:
    """2. `voth_mothwing_aegis_guard` — `R: tz_spear`, `L: msh_voth_mothwing_aegis`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_chitin = P("chn_moth_amber", 0.04, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_moth_chitin", "chn_solar_gold", "chn_moth_plum", 0.14)], fabric="leather.chitin.carapace")
    p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.008, "solid", "chn_moth_plum")], fabric="metal.gold")
    p_damask = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.042, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [PN(0.0, 1.0, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.16)], fabric="cloth.brocade.damask")

    # HEAD: Iridescent mothwing carapace & gold royal casque + swept moth-antenna brow-plumes
    gid_h = f"chn_{s}_mothwing_crest_casque"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_chitin, f_brow=0.65, ease=0.0185), pattern="voth/dunmer-chitin-bonemold", pat_albedo_mix=0.45)
    rim = _brow_band(gid_h + "_brow", p_gold, f0=0.65, f1=0.78, ease=0.022)
    nape = _tag_pbr(_extrude_nape_guard_from_bowl(gid_h + "_silk_nape", bowl, p_damask, drop=0.070, flare=0.024), pattern="voth/damask-purple-gold", pat_albedo_mix=0.55)
    a, b, up, bk, left = head_frame()
    antennae = []
    for sx, stag in ((-1.0, "R"), (1.0, "L")):
        p0 = a + (b - a) * 0.76 - bk * 0.105 + left * (sx * 0.026)
        p1 = p0 + up * 0.055 + left * (sx * 0.042) + bk * 0.032
        p2 = p1 + up * 0.032 + left * (sx * 0.028) + bk * 0.045
        antennae.append(tube(f"{gid_h}_ant_{stag}", [p0, p1, p2], [0.009, 0.006, 0.003], p_gold, n=8, rigid_joint="Head"))
    items.append(_chn_compile(gid_h, "Tzintzun Mothwing-Carapace & Gold Royal Casque", "head", [bowl, rim, nape, antennae], covers_hair=True))

    # TORSO: Imperial purple-and-gold damask kaftan + iridescent mothwing carapace pectoral yoke & pauldrons
    gid_t = f"chn_{s}_mothwing_aegis_corselet"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_trunk", TOP - 0.004, WAIST - 0.058, 0.021, p_damask, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/damask-purple-gold", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_damask), pattern="voth/damask-purple-gold", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _tag_pbr(_proud_gorget(gid_t + "_carapace_yoke", 0.116, p_chitin, [trunk], drop=0.096, v_point=0.026), pattern="voth/dunmer-chitin-bonemold", pat_albedo_mix=0.45)
    plds = _tag_pbr(_proud_pauldrons(gid_t, p_chitin, [trunk, gorget]), pattern="voth/dunmer-chitin-bonemold", pat_albedo_mix=0.42)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.032, p_gold, [trunk])
    eye_med = _centerline_medallion(gid_t + "_ocellus", CHEST + 0.018, 0.032, p_gold, [trunk, gorget])
    items.append(_chn_compile(gid_t, "Mothwing Carapace & Imperial Damask Aegis Corselet", "torso", [trunk, slvs, col, gorget, plds, belt, eye_med]))

    # GLOVES: Iridescent mothwing carapace & gold-rimmed bracers
    gid_g = f"chn_{s}_mothwing_gilt_vambraces"
    hand_p = P("chn_moth_plum", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Iridescent Mothwing & Gold Royal Vambraces", "gloves", _sealed_gloves(gid_g, p_chitin, hand_p)))

    # LEGS: Imperial purple damask breeches + mothwing carapace hinged tassets
    gid_l = f"chn_{s}_mothwing_damask_breeches"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_damask, bag=0.014), pattern="voth/damask-purple-gold", pat_albedo_mix=0.55)
    tas = hinged_tassets(gid_l, p_chitin, trim_paint=p_gold, lames=3, ease=0.025)
    items.append(_chn_compile(gid_l, "Imperial Purple Damask Breeches & Mothwing Tassets", "legs", [trw, tas], legged=True))

    # FEET: Plum leather & gilded carapace greave-boots
    gid_f = f"chn_{s}_mothwing_gilt_boots"
    sole_p = P("chn_moth_plum", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Mothwing Carapace & Gold Royal Spear-Guard Boots", "feet", _proud_boots(gid_f, sole_p, p_chitin, cuff_paint=p_gold)))

    # BACK: Flowing imperial purple & gold-filigree mothwing dorsal mantle (pure cloth, Gate 5B/5D safe)
    gid_b = f"chn_{s}_mothwing_silken_mantle"
    cape_p = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.055, "chn_filigree_purple", "chn_solar_gold", "chn_moth_amber", 0.06),
    ], [PN(0.0, 1.0, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.22)], fabric="cloth.silk.shot")
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.08, cape_p, [trunk, gorget, belt]), pattern="voth/filigree-purple", pat_albedo_mix=0.55)
    items.append(_chn_compile(gid_b, "Iridescent Mothwing & Blïtrit-Gold Royal Mantle", "back", [cp]))
    return items


def _tier_3_sunstep_tower_phalanx(s: str) -> List[Dict[str, Any]]:
    """3. `voth_sunstep_tower_phalanx` — `R: tz_sword`, `L: msh_voth_sunstep_tower_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_brz = P("chn_sunstep_bronze", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_banner_solar", "chn_solar_gold", "chn_sunstep_bronze", 0.14)], fabric="armor.lamellar.bronze")
    p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.008, "solid", "chn_obsidian")], fabric="metal.gold")
    p_crimson = P("chn_porphyry_red", 0.05, [
        B("bottom", 0.0, 0.040, "chn_banner_solar", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], fabric="cloth.quilted.diamond")

    # HEAD: Forged bronze-and-gold stepped-pyramid temple phalanx helm
    gid_h = f"chn_{s}_sunstep_phalanx_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_brz, f_brow=0.645, ease=0.0185), pattern="voth/banner-solar", pat_albedo_mix=0.38)
    step_rim = _brow_band(gid_h + "_step_brow", p_gold, f0=0.645, f1=0.80, ease=0.0225)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_lamellar_nape", bowl, p_brz, drop=0.070, flare=0.024)
    comb = crest(gid_h + "_step_comb", 0.030, p_gold, host_part=bowl)
    items.append(_chn_compile(gid_h, "Sunstep Stepped-Bronze & Gold Phalanx Helm", "head", [bowl, step_rim, nape, comb], covers_hair=True))

    # TORSO: Single-wall forged bronze lamellar cuirass + solar gold gorget & pauldrons
    gid_t = f"chn_{s}_sunstep_lamellar_cuirass"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_cuirass", TOP - 0.004, WAIST - 0.058, 0.023, p_brz, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/banner-solar", pat_albedo_mix=0.42,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson), pattern="voth/filigree-crimson", pat_albedo_mix=0.40)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _proud_gorget(gid_t + "_gorget", 0.116, p_gold, [trunk], drop=0.094, v_point=0.024)
    plds = _proud_pauldrons(gid_t, p_brz, [trunk, gorget])
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.034, p_gold, [trunk])
    med = _centerline_medallion(gid_t + "_sunstep_boss", CHEST + 0.016, 0.035, p_gold, [trunk, gorget])
    items.append(_chn_compile(gid_t, "Sunstep Forged Bronze Lamellar Phalanx Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, med]))

    # GLOVES: Forged bronze phalanx gauntlets
    gid_g = f"chn_{s}_sunstep_bronze_gauntlets"
    hand_p = P("chn_obsidian", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Sunstep Forged Bronze Phalanx Gauntlets", "gloves", _sealed_gloves(gid_g, p_brz, hand_p, finger_paint=p_gold)))

    # LEGS: Porphyry-crimson & ash-white trews + forged bronze hinged tassets
    gid_l = f"chn_{s}_sunstep_stepped_greaves_trews"
    trw_p = P("chn_ichca_ecru", 0.05, [
        B("bottom", 0.0, 0.045, "chn_banner_solar", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], fabric="cloth.quilted")
    trw = _tucked_trousers(gid_l, trw_p, bag=0.008)
    tas = hinged_tassets(gid_l, p_brz, trim_paint=p_gold, lames=4, ease=0.025)
    items.append(_chn_compile(gid_l, "Sunstep Quilted Trews & Forged Bronze Tassets", "legs", [trw, tas], legged=True))

    # FEET: Forged bronze & dark basalt-leather phalanx sabatons
    gid_f = f"chn_{s}_sunstep_phalanx_sabatons"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Sunstep Bronze-Shod Temple Phalanx Sabatons", "feet", _proud_boots(gid_f, sole_p, p_brz, cuff_paint=p_gold)))

    # BACK: Stepped-sun shrine reliquary & spare javelin case on two-surface dorsal pad
    gid_b = f"chn_{s}_sunstep_solar_pylon_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_crimson, host_torso=[trunk])
    pylon_lo, pc = _dorsal_box(gid_b + "_pylon_lo", pm, -0.03, 0.0, 0.16, 0.14, 0.054, p_brz)
    pylon_hi, _ = _dorsal_box(gid_b + "_pylon_hi", pm, 0.07, 0.0, 0.11, 0.09, 0.048, p_gold)
    disc = rosette(gid_b + "_apex_sun", pc + np.array([0.0, 0.028, 0.16]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.055, p_gold, n=16, thick=0.012, rigid_joint="Spine2")
    items.append(_chn_compile(gid_b, "Sunstep Gilded Pyramid Reliquary Pack", "back", _lock_dorsal([pad_pts, pylon_lo, pylon_hi, disc])))
    return items


def _tier_4_porte_elegant_sipahi(s: str) -> List[Dict[str, Any]]:
    """4. `voth_porte_elegant_sipahi` — `R: tz_scimitar`, `L: msh_voth_elegant_buckler`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_velvet = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.045, "chn_filigree_purple", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [PN(0.0, 1.0, "chn_filigree_purple", "chn_solar_gold", "chn_imperial_purple", 0.18)], fabric="cloth.velvet.cut")
    p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.008, "solid", "chn_deep_plum")], fabric="metal.gold")
    p_ashgold = P("chn_ash_gold", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_solar_gold"),
    ], fabric="metal.brass")

    # HEAD: Fluted gilded-steel & Blïtrit-velvet Ottoman chichak cavalry lobster-tail helmet
    gid_h = f"chn_{s}_porte_sipahi_chichak"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_gold, f_brow=0.65, ease=0.0180), relief="watered_fluted")
    turban_coil = _tag_pbr(_brow_band(gid_h + "_velvet_coil", p_velvet, f0=0.65, f1=0.82, ease=0.024, flare=0.006), pattern="voth/filigree-purple", pat_albedo_mix=0.55)
    lobster = _extrude_nape_guard_from_bowl(gid_h + "_lobster_tail", bowl, p_ashgold, drop=0.074, flare=0.025)
    finial = crest(gid_h + "_finial", 0.024, p_gold, a0=-0.6, a1=0.8, host_part=bowl)
    items.append(_chn_compile(gid_h, "Sublime Porte Gilded Chichak & Blïtrit Velvet Coil", "head", [bowl, turban_coil, lobster, finial], covers_hair=True))

    # TORSO: Imperial purple cut-velvet & gold-filigree entari kaftan + krug mirror-gorget & scimitar baldric
    gid_t = f"chn_{s}_porte_sipahi_kaftan_mail"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_kaftan", TOP - 0.004, WAIST - 0.058, 0.021, p_velvet, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/filigree-purple", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_velvet), pattern="voth/filigree-purple", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _proud_gorget(gid_t + "_gorget", 0.110, p_ashgold, [trunk], drop=0.088, v_point=0.022)
    baldric = _proud_baldric(gid_t + "_baldric", p_gold, [trunk, gorget], width=0.050, clearance=0.0108)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.032, p_gold, [trunk, baldric], clearance=0.0106)
    krug = _centerline_medallion(gid_t + "_krug_mirror", CHEST + 0.014, 0.036, p_gold, [trunk, gorget, baldric])
    items.append(_chn_compile(gid_t, "Sublime Porte Blïtrit Velvet Kaftan & Krug Mirror-Gorget", "torso", [trunk, slvs, col, gorget, baldric, belt, krug]))

    # GLOVES: Gold-damascened bazuband duelist arm-guards
    gid_g = f"chn_{s}_porte_sipahi_bazuband"
    hand_p = P("chn_deep_plum", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Sublime Porte Gold-Damascened Bazuband Gauntlets", "gloves", _sealed_gloves(gid_g, p_gold, hand_p)))

    # LEGS: Full-cut Blïtrit brocade cavalry shalwar
    gid_l = f"chn_{s}_porte_sipahi_shalwar"
    shw_p = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.046, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.14)], fabric="cloth.brocade.damask")
    trw = _tag_pbr(_tucked_trousers(gid_l, shw_p, ease=0.016, bag=0.018), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.52)
    items.append(_chn_compile(gid_l, "Sublime Porte Blïtrit-and-Gold Cavalry Shalwar", "legs", trw, legged=True))

    # FEET: Saffron-gilt & plum morocco-leather Ottoman riding boots with upturned toe-scrolls
    gid_f = f"chn_{s}_porte_sipahi_riding_boots"
    sole_p = P("chn_deep_plum", 0.04, fabric="leather.polished")
    shaft_p = P("chn_deep_plum", 0.04, [B("top", 0.0, 0.026, "solid", "chn_solar_gold")], fabric="leather.polished")
    items.append(_chn_compile(gid_f, "Sublime Porte Gilt-Scroll Morocco Riding Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_gold, upturned_paint=p_gold)))

    # BACK: Imperial purple velvet & gold-filigree Sipahi shoulder-cape
    gid_b = f"chn_{s}_porte_sipahi_velvet_cape"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.WAIST - 0.12, p_velvet, [trunk, gorget, baldric, belt]), pattern="voth/filigree-purple", pat_albedo_mix=0.58)
    items.append(_chn_compile(gid_b, "Sublime Porte Blïtrit Velvet & Gold-Filigree Cape", "back", [cp]))
    return items


def _tier_5_porte_rect_janissary(s: str) -> List[Dict[str, Any]]:
    """5. `voth_porte_rect_janissary` — `R: tz_axe`, `L: msh_voth_elegant_rectangular_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_crimson_broc = P("chn_porphyry_red", 0.04, [
        B("bottom", 0.0, 0.046, "chn_filigree_crimson", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], [PN(0.0, 1.0, "chn_filigree_crimson", "chn_solar_gold", "chn_porphyry_red", 0.18)], fabric="cloth.brocade.damask")
    p_brass = P("chn_ash_gold", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_solar_gold"),
    ], fabric="metal.brass")
    p_gold = P("chn_solar_gold", 0.02, fabric="metal.gold")
    p_felt = P("chn_ash_white", 0.05, [
        B("bottom", 0.0, 0.024, "solid", "chn_porphyry_red"),
    ], fabric="cloth.felt.boiled")

    # HEAD: Janissary keçe börk felt crown with gilded kaşıklık spoon-socket brow-band & rear yatirtma flap
    gid_h = f"chn_{s}_rect_janissary_bork"
    bowl = _spherical_skull_bowl(gid_h + "_bork_cap", p_felt, f_brow=0.65, ease=0.0190, crown_lift=0.020)
    brow = _brow_band(gid_h + "_kasiklik_band", p_gold, f0=0.65, f1=0.80, ease=0.023)
    yatirtma = _extrude_nape_guard_from_bowl(gid_h + "_yatirtma_flap", bowl, p_felt, drop=0.082, flare=0.020, span_cols=13)
    a, b, up, bk, _ = head_frame()
    spoon = rosette(gid_h + "_kasiklik", a + (b - a) * 0.78 - bk * 0.118, -bk, np.array([1.0, 0.0, 0.0]), 0.022, p_gold, n=12, thick=0.010, rigid_joint="Head")
    items.append(_chn_compile(gid_h, "Palace Janissary Keçe Börk & Gilded Kaşıklık", "head", [bowl, brow, yatirtma, spoon], covers_hair=True))

    # TORSO: Porphyry-crimson & gold-filigree dolama war-coat + brass pectoral gorget & pauldrons + wide kuşak
    gid_t = f"chn_{s}_rect_janissary_dolama"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_dolama", TOP - 0.004, WAIST - 0.058, 0.022, p_crimson_broc, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/filigree-crimson", pat_albedo_mix=0.56,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson_broc), pattern="voth/filigree-crimson", pat_albedo_mix=0.50)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _proud_gorget(gid_t + "_gorget", 0.115, p_brass, [trunk], drop=0.092, v_point=0.024)
    plds = _proud_pauldrons(gid_t, p_brass, [trunk, gorget])
    kusak_p = P("chn_imperial_purple", 0.05, [
        B("top", 0.0, 0.010, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.010, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_emerald_frieze", "chn_solar_gold", "chn_imperial_purple", 0.08)], fabric="cloth.brocade.damask")
    belt = _tag_pbr(_proud_belt(gid_t + "_kusak", WAIST - 0.042, WAIST + 0.034, kusak_p, [trunk]), pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.45)
    buckle = _centerline_medallion(gid_t + "_buckle", WAIST - 0.004, 0.030, p_gold, [trunk, belt])
    items.append(_chn_compile(gid_t, "Palace Janissary Crimson-Filigree Dolama & Brass Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, buckle]))

    # GLOVES: Gilded-brass & crimson-leather heavy axe bracers
    gid_g = f"chn_{s}_rect_janissary_bracers"
    hand_p = P("chn_porphyry_red", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_g, "Palace Janissary Gilded-Brass Axe Bracers", "gloves", _sealed_gloves(gid_g, p_brass, hand_p)))

    # LEGS: Deep plum wool potur breeches + brass thigh tassets
    gid_l = f"chn_{s}_rect_janissary_potur"
    pot_p = P("chn_deep_plum", 0.05, [
        B("bottom", 0.0, 0.042, "chn_filigree_crimson", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], fabric="cloth.wool.fulled")
    trw = _tucked_trousers(gid_l, pot_p, ease=0.015, bag=0.016)
    tas = hinged_tassets(gid_l, p_brass, trim_paint=p_gold, lames=3, ease=0.025)
    items.append(_chn_compile(gid_l, "Palace Janissary Plum Potur & Gilded-Brass Tassets", "legs", [trw, tas], legged=True))

    # FEET: Crimson-and-gold armored Janissary march boots
    gid_f = f"chn_{s}_rect_janissary_yemeni_boots"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Palace Janissary Crimson & Brass March Boots", "feet", _proud_boots(gid_f, sole_p, p_crimson_broc, cuff_paint=p_brass)))

    # BACK: Brass-bound palace engineering & axe-hone campaign pack
    gid_b = f"chn_{s}_rect_janissary_kit_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_crimson_broc, host_torso=[trunk])
    chest_box, pc = _dorsal_box(gid_b + "_chest", pm, -0.02, 0.0, 0.17, 0.18, 0.060, p_brass)
    bedroll = tube(gid_b + "_roll", [pc + np.array([-0.085, 0.010, 0.115]), pc + np.array([0.085, 0.010, 0.115])], 0.028, p_felt, n=12, rigid_joint="Spine2")
    seal = rosette(gid_b + "_seal", pc + np.array([0.0, 0.032, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.046, p_gold, n=14, thick=0.010, rigid_joint="Spine2")
    items.append(_chn_compile(gid_b, "Palace Janissary Brass-Bound Campaign Pack", "back", _lock_dorsal([pad_pts, chest_box, bedroll, seal])))
    return items


def _tier_6_porte_composite_archer(s: str) -> List[Dict[str, Any]]:
    """6. `voth_porte_composite_archer` — `L: msh_voth_elegant_composite_bow`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_silk = P("chn_lavender_silk", 0.04, [
        B("bottom", 0.0, 0.044, "chn_banner_lavender", "chn_solar_gold", "chn_deep_plum", 0.05),
    ], [PN(0.0, 1.0, "chn_damask_purple", "chn_ash_gold", "chn_lavender_silk", 0.16)], fabric="cloth.silk.shot")
    p_plum_lth = P("chn_deep_plum", 0.04, [
        B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_ash_gold"),
    ], fabric="leather.cuir_bouilli")
    p_gold = P("chn_ash_gold", 0.02, [B("top", 0.0, 0.008, "solid", "chn_solar_gold")], fabric="metal.gold")

    # HEAD: Brimmedless Solak archer velvet-and-gold cap (cleanly open-brow for bow sightlines)
    gid_h = f"chn_{s}_kemankes_solak_cap"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_cap", p_silk, f_brow=0.66, ease=0.0180, crown_lift=0.0175), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.52)
    diadem = _brow_band(gid_h + "_filigree_band", p_gold, f0=0.66, f1=0.79, ease=0.0215)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_neck_silk", bowl, p_plum_lth, drop=0.058, flare=0.018, span_cols=15)
    items.append(_chn_compile(gid_h, "Imperial Kemankeş Solak Velvet-and-Gold Archer Cap", "head", [bowl, diadem, nape], covers_hair=True))

    # TORSO: Lavender-plum & ash-gold shot-silk archer tunic + smooth cuir-bouilli bowstring guard yoke & baldric
    gid_t = f"chn_{s}_kemankes_archer_kaftan"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tunic", TOP - 0.004, WAIST - 0.058, 0.020, p_silk, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/damask-purple-gold", pat_albedo_mix=0.50,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_silk), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.028)
    gorget = _proud_gorget(gid_t + "_string_guard", 0.110, p_plum_lth, [trunk], drop=0.090, v_point=0.020)
    baldric = _proud_baldric(gid_t + "_quiver_strap", p_gold, [trunk, gorget], width=0.048, clearance=0.0106)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.036, WAIST + 0.030, p_plum_lth, [trunk, baldric], clearance=0.0104)
    clasp = _centerline_medallion(gid_t + "_clasp", CHEST + 0.020, 0.028, p_gold, [trunk, gorget, baldric])
    items.append(_chn_compile(gid_t, "Imperial Kemankeş Shot-Silk Kaftan & Bowstring Guard", "torso", [trunk, slvs, col, gorget, baldric, belt, clasp]))

    # GLOVES: Zihgir gilded thumb-ring & polished plum-leather siper wrist-guards
    gid_g = f"chn_{s}_kemankes_zihgir_guards"
    items.append(_chn_compile(gid_g, "Imperial Kemankeş Zihgir & Plum-Leather Siper Bracers", "gloves", _sealed_gloves(gid_g, p_plum_lth, p_plum_lth, finger_paint=p_gold)))

    # LEGS: Lavender-plum & gold-trimmed archer chalwar
    gid_l = f"chn_{s}_kemankes_silk_chalwar"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_silk, ease=0.014, bag=0.014), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.48)
    items.append(_chn_compile(gid_l, "Imperial Kemankeş Shot-Silk Archer Chalwar", "legs", trw, legged=True))

    # FEET: Supple gilded-trim plum leather archer boots
    gid_f = f"chn_{s}_kemankes_soft_boots"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_f, "Imperial Kemankeş Supple Plum-Leather Archer Boots", "feet", _proud_boots(gid_f, sole_p, p_plum_lth, cuff_paint=p_gold)))

    # BACK: Gilded plum-leather Ottoman tirkeş arrow-quiver + 4 feathered arrows & sadak bow-holster
    gid_b = f"chn_{s}_kemankes_tirkes_quiver"
    pad_pts, pm = _dorsal_pad(gid_b, p_plum_lth, host_torso=[trunk])
    sadak, pc = _dorsal_box(gid_b + "_sadak", pm, -0.03, -0.02, 0.13, 0.21, 0.048, p_plum_lth)
    q_bot = pm + np.array([-0.045, 0.028, -0.11])
    q_top = pm + np.array([0.065, 0.032, 0.12])
    quiver = tube(gid_b + "_tirkes", [q_bot, q_top], [0.030, 0.034], p_gold, n=12, rigid_joint="Spine2")
    arrows = [
        tube(
            f"{gid_b}_arrow_{ai}",
            [q_top + np.array([dx_a, 0.0, -0.02]), q_top + np.array([dx_a + 0.038, 0.005, 0.095])],
            [0.0045, 0.0055],
            P("chn_ash_white", 0.03, [B("top", 0.0, 0.024, "solid", "chn_porphyry_red")], fabric="plumage.feathers.raptor"),
            n=6,
            rigid_joint="Spine2",
        )
        for ai, dx_a in enumerate((-0.015, -0.005, 0.005, 0.015))
    ]
    items.append(_chn_compile(gid_b, "Imperial Kemankeş Gilded Tirkeş Quiver & Sadak", "back", _lock_dorsal([pad_pts, sadak, quiver, arrows])))
    return items


def _tzintzun_sun_mask_and_plume(s: str) -> Dict[str, Any]:
    """Hero Head (`chn_{s}_tzintzun_sovereign_mask`): Face-only golden Sun-Sovereign mask & 17 diamond-blade rays (exposing hair & neck!)."""
    gid_h = f"chn_{s}_tzintzun_sovereign_mask"
    a, b, up, bk, left = head_frame()
    h_span = float(np.linalg.norm(b - a))
    sc = h_span / 0.232  # Proportional M/F head scale (~1.00 on male, ~0.93 on female)

    p_gold = P("chn_tzin_saffron", 0.014, [
        B("bottom", 0.0, 0.010, "solid", "chn_ash_gold"),
    ], fabric="metal.gold")
    p_void = P("chn_tzin_velvet", 0.010, fabric="stone.obsidian.pancake_flaked")
    parts_h: List[Any] = []

    # 1. Sculpted sharp-keeled oblong golden Sun-Visage faceplate (ONLY covers front face; hair, ears & neck stay 100% exposed!)
    c_nose_probe = a + (b - a) * 0.40
    h_nose = first_hit(c_nose_probe, -bk)
    d_nose = float(h_nose) if (h_nose is not None and 0.07 < h_nose < 0.16) else (0.112 * sc)
    face_ctr = a + (b - a) * 0.40 - bk * (d_nose + 0.010 * sc)

    def _mask_surface_pt(ang: float, r_sc: float) -> np.ndarray:
        sx = math.sin(ang)
        cz = math.cos(ang)
        # Pointed V-chin below cz < -0.08, sleek oval crown above
        t_chin = max(0.0, min(1.0, (-0.08 - cz) / 0.92))
        chin_narrow = 1.0 - 0.72 * (t_chin ** 1.32)
        t_crown = max(0.0, min(1.0, (cz - 0.35) / 0.65))
        crown_narrow = 1.0 - 0.16 * (t_crown ** 1.4)
        rx = 0.095 * sc * chin_narrow * crown_narrow * r_sc
        rz = 0.132 * sc * r_sc
        z_point = -0.018 * sc * (max(0.0, -cz) ** 2.6) * r_sc
        # Wrap backward toward temples while raising a crisp vertical central keel ridge along sx ~ 0
        x_rel = (sx * rx) / max(0.095 * sc, 1e-6)
        z_rel = (cz * rz + z_point) / max(0.132 * sc, 1e-6)
        keel = 0.015 * sc * max(0.0, 1.0 - abs(x_rel) / 0.24) * (1.0 - 0.25 * (z_rel ** 2))
        brow_arch = 0.0045 * sc * math.exp(-(((z_rel - 0.24) / 0.14) ** 2)) * min(1.0, abs(x_rel) / 0.22)
        wrap_bk = (0.044 * (x_rel ** 2) + 0.014 * (z_rel ** 2)) * sc - keel - brow_arch - 0.008 * sc * (1.0 - r_sc ** 1.4)
        return face_ctr + left * (sx * rx) + up * (cz * rz + z_point) + bk * wrap_bk

    m_angs = np.linspace(-math.pi, math.pi, 48, endpoint=False)
    r_ring_scales = [0.02, 0.16, 0.32, 0.48, 0.64, 0.80, 0.93, 1.00, 1.03]
    Q_mask = np.array([[_mask_surface_pt(an, rs) for an in m_angs] for rs in r_ring_scales], dtype=np.float64)
    # Fold the outermost row slightly backward (+bk * 7mm) for a thick forged 3D golden mask rim
    Q_mask[-1] += bk * (0.0075 * sc)
    mask_pt = Part(gid_h + "_visage_plate", Q_mask, True, ["body"] * len(r_ring_scales), p_gold, rigid_joint="Head")
    mask_pt.no_conform = True
    parts_h.append(mask_pt)

    # 3. Recessed obsidian forehead vertical diamond 'Third Eye' + raised 3D gold diamond bezel
    gem_c = _mask_surface_pt(0.0, 0.50) - bk * (0.0025 * sc)
    dh, dw = 0.031 * sc, 0.0165 * sc
    d_bez = []
    for r_s, fwd in ((0.68, 0.0015), (0.86, 0.0055), (1.04, 0.0045), (1.16, -0.0020)):
        d_bez.append([
            gem_c + up * (dh * r_s) - bk * (fwd * sc),
            gem_c + left * (dw * r_s) - bk * ((fwd - 0.001) * sc),
            gem_c - up * (dh * r_s) - bk * (fwd * sc),
            gem_c - left * (dw * r_s) - bk * ((fwd - 0.001) * sc),
        ])
    bez_pt = Part(gid_h + "_third_eye_bezel", np.array(d_bez, dtype=np.float64), True, ["body"] * len(d_bez), p_gold, rigid_joint="Head")
    bez_pt.no_conform = True
    parts_h.append(bez_pt)
    d_core = []
    for r_s, fwd in ((0.03, 0.0022), (0.50, 0.0024), (0.76, 0.0018)):
        d_core.append([
            gem_c + up * (dh * r_s) - bk * (fwd * sc),
            gem_c + left * (dw * r_s) - bk * (fwd * sc),
            gem_c - up * (dh * r_s) - bk * (fwd * sc),
            gem_c - left * (dw * r_s) - bk * (fwd * sc),
        ])
    core_pt = Part(gid_h + "_third_eye_void", np.array(d_core, dtype=np.float64), True, ["body"] * len(d_core), p_void, rigid_joint="Head")
    core_pt.no_conform = True
    parts_h.append(core_pt)

    # 4. Upturned almond raptor eye-sockets (matte-obsidian interior + raised 3D gold eyelid rims)
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        eye_c = face_ctr + left * (sgn * 0.037 * sc) + up * (0.012 * sc) - bk * (0.0035 * sc)
        u_lat = left * sgn * math.cos(0.28) + up * math.sin(0.28)
        u_lat_n = u_lat / np.linalg.norm(u_lat)
        u_vrt = -left * sgn * math.sin(0.28) + up * math.cos(0.28)
        u_vrt /= np.linalg.norm(u_vrt)
        ew, eh = 0.023 * sc, 0.0095 * sc
        e_angs = np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)

        def _eye_ring(r_s: float, fwd_m: float) -> List[np.ndarray]:
            pts_e = []
            for ea in e_angs:
                ca, sa = math.cos(ea), math.sin(ea)
                # Pointed inner & outer canthus corners
                pinch = 1.0 - 0.32 * (ca ** 4)
                px_e = ca * ew * r_s
                py_e = sa * eh * pinch * r_s
                wrap_e = 0.006 * sc * ((ca * r_s) ** 2)
                pts_e.append(eye_c + u_lat_n * px_e + u_vrt * py_e + bk * (wrap_e - fwd_m * sc))
            return pts_e

        Q_ebez = np.array([_eye_ring(rs, fw) for rs, fw in ((0.78, 0.0020), (0.96, 0.0052), (1.14, 0.0040), (1.24, -0.0025))], dtype=np.float64)
        eb_pt = Part(f"{gid_h}_eye_bezel_{tag}", Q_ebez, True, ["body"] * 4, p_gold, rigid_joint="Head")
        eb_pt.no_conform = True
        parts_h.append(eb_pt)

        Q_evoid = np.array([_eye_ring(rs, fw) for rs, fw in ((0.04, 0.0024), (0.48, 0.0026), (0.84, 0.0022))], dtype=np.float64)
        ev_pt = Part(f"{gid_h}_eye_void_{tag}", Q_evoid, True, ["body"] * 3, p_void, rigid_joint="Head")
        ev_pt.no_conform = True
        parts_h.append(ev_pt)

    # 5. Radiant halo of 17 faceted 4-ridge diamond-blade golden solar rays (half-width = 0.180 m, apex = 1.88 m)
    n_rays = 17
    mid_k = n_rays // 2
    for k in range(n_rays):
        ang_r = -0.78 * math.pi + 1.56 * math.pi * (k / float(n_rays - 1))
        dk = abs(k - mid_k)
        root_pt = _mask_surface_pt(ang_r, 0.88) + bk * (0.002 * sc)
        sx, cz = math.sin(ang_r), math.cos(ang_r)
        r_dir = left * sx + up * cz + bk * 0.07
        r_dir /= np.linalg.norm(r_dir)
        t_perp = np.cross(r_dir, bk)
        if np.linalg.norm(t_perp) < 1e-6:
            t_perp = left
        t_perp /= np.linalg.norm(t_perp)
        n_perp = np.cross(t_perp, r_dir)
        n_perp /= np.linalg.norm(n_perp)

        if dk == 0:
            ray_len, w0, d0 = 0.138 * sc, 0.022 * sc, 0.0095 * sc
        elif dk == 1:
            ray_len, w0, d0 = 0.098 * sc, 0.014 * sc, 0.0070 * sc
        else:
            # Smooth solar fan matching GLB cheek/temple spikes (reaching x = ±0.180 m)
            ray_len = (0.088 - 0.0032 * dk + (0.007 if (dk % 2 == 0) else 0.0)) * sc
            w0 = (0.0155 - 0.0004 * dk) * sc
            d0 = 0.0068 * sc

        R_ray = 6
        Q_ray = np.zeros((R_ray, 4, 3), dtype=np.float64)
        for ri in range(R_ray):
            u_r = ri / float(R_ray - 1)
            taper = max(0.04, (1.0 - u_r) ** 0.92)
            c_r = root_pt + r_dir * (ray_len * u_r)
            Q_ray[ri, 0] = c_r - n_perp * (d0 * taper)
            Q_ray[ri, 1] = c_r + t_perp * (w0 * taper)
            Q_ray[ri, 2] = c_r + n_perp * (d0 * taper)
            Q_ray[ri, 3] = c_r - t_perp * (w0 * taper)
        ray_pt = Part(f"{gid_h}_solar_ray_{k:02d}", Q_ray, True, ["body"] * R_ray, p_gold, rigid_joint="Head")
        ray_pt.no_conform = True
        parts_h.append(ray_pt)

    ent_h = _chn_compile(gid_h, "Tzintzun's Radiant Face-Only Sun-Sovereign Mask", "head", parts_h, covers_hair=False, covers_face=False)
    # Keep Tzintzun's hair, neck, ears & skull 100% exposed behind the face-only golden mask!
    ent_h.pop("hide", None)
    ent_h.pop("hide_by", None)
    ent_h["hide_parts"] = ["Human.eyelashes01", "Human.eyelashes02"]
    ent_h["hides"] = ["Human.eyelashes01", "Human.eyelashes02"]
    return ent_h


def _tier_7_tzintzun_sun_sovereign(s: str) -> List[Dict[str, Any]]:
    """7. `tzintzun_sovereign` — Hero panoply measured from `Meshy_AI_Sun_Sovereign_20261010_texture_remesh_tri.glb`."""
    TOP, SHOULDER, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.SHOULDER, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE,
    )
    items: List[Dict[str, Any]] = []

    # --- Palette & Fabric Definitions ---
    p_gold = P("chn_tzin_saffron", 0.016, [
        B("bottom", 0.0, 0.010, "solid", "chn_ash_gold"),
    ], fabric="metal.gold")
    p_gold_trim = P("chn_tzin_saffron", 0.018, [
        B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_ash_gold"),
    ], fabric="metal.gold")
    p_velvet_blk = P("chn_tzin_velvet", 0.024, [
        B("bottom", 0.0, 0.016, "solid", "chn_tzin_saffron"),
    ], fabric="cloth.velvet.cut")

    p_sun_purple = P("chn_tzin_purple", 0.024, [
        B("bottom", 0.0, 0.036, "chn_banner_solar", "chn_tzin_saffron", "chn_tzin_purple", 0.04),
    ], [PN(0.0, 1.0, "chn_tzin_sunburst_purple", "chn_tzin_saffron", "chn_tzin_purple", 0.22)], fabric="cloth.brocade.damask")

    p_sun_crimson = P("chn_tzin_vermilion", 0.024, [
        B("bottom", 0.0, 0.036, "chn_kilim_star", "chn_tzin_saffron", "chn_tzin_crimson_dk", 0.04),
    ], [PN(0.0, 1.0, "chn_tzin_sunburst_crimson", "chn_tzin_saffron", "chn_tzin_vermilion", 0.22)], fabric="cloth.brocade.damask")

    p_chest_quarter = P("chn_tzin_purple", 0.024, [
        B("top", 0.0, 0.024, "solid", "chn_tzin_saffron"),
    ], [
        # torso_tube: u in [0.0..0.50] = X > 0 (Left / viewer's RIGHT = Crimson-Gold); u in [0.50..1.0] = X < 0 (Right / viewer's LEFT = Purple-Gold)!
        PN(0.00, 0.495, "chn_kilim_star", "chn_tzin_saffron", "chn_tzin_vermilion", 0.12),
        PN(0.505, 1.00, "chn_banner_solar", "chn_tzin_saffron", "chn_tzin_purple", 0.12),
        PN(0.475, 0.525, "solid", "chn_tzin_saffron", "chn_tzin_velvet", 0.04),
    ], fabric="cloth.brocade.damask")

    p_belt_emerald = P("chn_tzin_emerald", 0.022, [
        B("top", 0.0, 0.018, "solid", "chn_tzin_saffron"),
        B("bottom", 0.0, 0.018, "solid", "chn_tzin_saffron"),
    ], [PN(0.0, 1.0, "chn_emerald_frieze", "chn_tzin_saffron", "chn_tzin_emerald", 0.10)], fabric="cloth.silk.golden_cable")

    p_stole_lappet = P("chn_tzin_velvet", 0.022, [
        B("bottom", 0.0, 0.032, "dentils", "chn_tzin_saffron", "chn_tzin_velvet", 0.03),
        B("top", 0.0, 0.012, "solid", "chn_tzin_saffron"),
    ], [
        PN(0.00, 0.08, "solid", "chn_tzin_saffron", "chn_tzin_saffron", 0.02),
        PN(0.08, 0.92, "chn_emerald_frieze", "chn_tzin_saffron", "chn_tzin_velvet", 0.22),
        PN(0.92, 1.00, "solid", "chn_tzin_saffron", "chn_tzin_saffron", 0.02),
    ], fabric="cloth.silk.golden_cable")

    # 1. HEAD: Sun Sovereign Mask, 17 Rays & Arched Black Horsehair Plume
    items.append(_tzintzun_sun_mask_and_plume(s))

    # 2. TORSO: Quartered Tunic + Counterchanged Puffed Sleeves + Black Cowl & Sun Fibulae + Emerald Belt & Buckle + Diagonal Surcoat + Twin Stoles
    gid_t = f"chn_{s}_tzintzun_sovereign_regalia"
    z_top_safe = TOP - 0.012  # Strictly below neck/jaw so 0 Head weight!
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tunic", z_top_safe, WAIST - 0.036, 0.021, p_chest_quarter, ease_bottom=0.019, n=52, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.22,
    )

    # Counterchanged voluminous puffed bishop sleeves (Right X<0 = Crimson Sunburst; Left X>0 = Purple Sunburst; ending at f=0.56 mid-forearm)
    slvs: List[Part] = []
    for side_s, slv_p, pat_rel in (
        (R, p_sun_crimson, "voth/kilim-star"),
        (L, p_sun_purple, "voth/banner-solar"),
    ):
        a_j, e_j, h_j = J(side_s + "Arm"), J(side_s + "ForeArm"), J(side_s + "Hand")
        slv_path = [a_j, e_j, e_j + (h_j - e_j) * 0.56]
        sp = limb_tube(
            f"{gid_t}_slv_{side_s[0]}", None, None, 0.018, slv_p, n=28, rows=14,
            ease_end=0.0085, start_back=0.052, path=slv_path, bvh=core.BVH_A,
            rmax=0.145, role="sleeve", side=side_s[0],
        )
        # Sculpt genuine bishop-sleeve puff through bicep/elbow (rows 2..11), gathering cleanly into gauntlet cuff at row 13
        R_sl, C_sl = sp.P.shape[:2]
        p_angs = np.linspace(0.0, 2.0 * math.pi, C_sl, endpoint=False)
        for ri in range(1, R_sl - 1):
            u_s = ri / float(R_sl - 1)
            puff = 0.024 * (math.sin(math.pi * (u_s ** 0.82)) ** 1.15)
            ctr_s = sp.P[ri].mean(axis=0)
            dv = sp.P[ri] - ctr_s
            dn = np.maximum(np.linalg.norm(dv, axis=1, keepdims=True), 1e-6)
            pleat = (1.0 + 0.045 * np.cos(p_angs * 8.0))[:, None]
            sp.P[ri] = ctr_s + dv * ((dn + puff) / dn) * pleat
        _tag_pbr(sp, pattern=pat_rel, pat_albedo_mix=0.24)
        slvs.append(sp)

    _pre_expand_trunk_for_sleeves(trunk, slvs)

    # Twin vertical gold plastron trim bands flanking center-front chest
    plastron_ribs: List[Part] = []
    t_surf = _dense_surface_pts([trunk])
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        x_rib = sgn * 0.032
        zs_rib = np.linspace(z_top_safe - 0.075, WAIST + 0.045, 8)
        Q_rib = np.zeros((len(zs_rib), 4, 3), dtype=np.float64)
        hw_rib = 0.0095
        for ri, zr in enumerate(zs_rib):
            yf = -0.135
            if t_surf is not None:
                m_r = (np.abs(t_surf[:, 0] - x_rib) <= 0.022) & (np.abs(t_surf[:, 2] - zr) <= 0.024) & (t_surf[:, 1] < -0.02)
                if m_r.any():
                    yf = float(np.percentile(t_surf[m_r, 1], 6))
            for cj, xo in enumerate((-hw_rib, -hw_rib * 0.35, hw_rib * 0.35, hw_rib)):
                arch = 0.0035 if cj in (1, 2) else 0.0012
                Q_rib[ri, cj] = [x_rib + xo, yf - arch, zr]
        rib_pt = Part(f"{gid_t}_plastron_rib_{tag}", Q_rib, False, ["body"] * len(zs_rib), p_gold_trim, role="band")
        rib_pt.no_conform = True
        plastron_ribs.append(rib_pt)

    # Draped pleated jet-black sovereign cowl across upper chest & shoulders (strictly z <= TOP - 0.010!)
    cowl = _proud_gorget(gid_t + "_black_cowl", 0.118, p_velvet_blk, [trunk] + slvs + plastron_ribs, drop=0.100, v_point=0.036, clearance=0.0115)
    cowl.P[..., 2] = np.minimum(cowl.P[..., 2], TOP - 0.010)
    # Add soft draped cloth folds across front of the black cowl
    R_cw, C_cw = cowl.P.shape[:2]
    for ri in range(1, R_cw - 1):
        fold = -0.0035 * math.sin(ri * 2.2)
        cowl.P[ri, :, 1] += np.where(cowl.P[ri, :, 1] < 0.0, fold, -fold * 0.5)

    # Twin embossed 3D Gold Sun-Disc Shoulder Fibulae (brooches) + twin hanging gold tassels proud on L & R clavicles
    fibulae: List[Part] = []
    cowl_surf = _dense_surface_pts([trunk, cowl])
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        fx = sgn * (abs(float(J("LeftArm")[0])) * 0.74)
        fz = TOP - 0.086
        fy = -0.132
        if cowl_surf is not None:
            mf = (np.abs(cowl_surf[:, 0] - fx) <= 0.032) & (np.abs(cowl_surf[:, 2] - fz) <= 0.032) & (cowl_surf[:, 1] < 0.0)
            if mf.any():
                fy = float(cowl_surf[mf, 1].min())
        f_nrm = np.array([sgn * 0.24, -0.95, 0.18], dtype=np.float64)
        f_nrm /= np.linalg.norm(f_nrm)
        f_ctr = np.array([fx, fy, fz], dtype=np.float64) + f_nrm * 0.014
        f_side = np.cross(np.array([0.0, 0.0, 1.0]), f_nrm)
        f_side /= np.linalg.norm(f_side)
        outer_d = rosette(f"{gid_t}_fibula_disc_{tag}", f_ctr, f_nrm, f_side, 0.044, p_gold_trim, n=16, thick=0.012)
        inner_d = rosette(f"{gid_t}_fibula_boss_{tag}", f_ctr + f_nrm * 0.006, f_nrm, f_side, 0.025, p_gold, n=16, thick=0.010)
        for dp in (outer_d, inner_d):
            dp.role = "band"
            dp.no_conform = True
            fibulae.append(dp)
        # Twin golden tassel drops below each sun brooch (matching turnaround closeup!)
        for ti, dx_t in enumerate((-0.010, 0.010)):
            t_top = f_ctr + np.array([dx_t, -0.004, -0.034])
            t_bot = t_top + np.array([0.0, -0.003, -0.068])
            ts_pt = tube(f"{gid_t}_fib_tassel_{tag}_{ti}", [t_top, t_top + np.array([0.0, -0.001, -0.020]), t_bot], [0.0045, 0.0085, 0.0115], p_gold, n=8)
            ts_pt.role = "band"
            ts_pt.no_conform = True
            fibulae.append(ts_pt)

    # Diagonal Gold-Bordered Counterchanged Split Surcoat Skirt (sloping from z_split at center-front to z_outer at outer thighs/hips!)
    z_skirt_top = WAIST - 0.018
    z_split_front = CROTCH - 0.035          # ~0.844 m on male (high V-split showing harem trousers!)
    z_outer_hem = KNEE + 0.165              # ~0.682 m on male (exact 0.68 m outer-thigh sweep!)
    surcoat_halves: List[Part] = []
    R_sk, C_sk = 12, 22
    base_skirt_ref = torso_tube(gid_t + "_sk_ref", z_skirt_top, z_outer_hem, 0.022, p_sun_purple, ease_bottom=0.028, hang_from=WAIST, flare=0.038, n=64, rows=R_sk)
    ref_P = base_skirt_ref.P
    z_ref_rows = ref_P[:, :, 2].mean(axis=1)

    def _interp_skirt_ring(z_q: float, ang_q: float) -> np.ndarray:
        t_z = float(np.clip((z_ref_rows[0] - z_q) / max(z_ref_rows[0] - z_ref_rows[-1], 1e-6), 0.0, 1.0)) * (R_sk - 1)
        r0 = min(int(math.floor(t_z)), R_sk - 1)
        r1 = min(r0 + 1, R_sk - 1)
        wz = t_z - r0
        # torso_tube angle: col 0 = +Y back (ang=0), col 16 = +X left (pi/2), col 32 = -Y front (pi), col 48 = -X right (3pi/2)
        u_a = ((ang_q % (2.0 * math.pi)) / (2.0 * math.pi)) * 64.0
        c0 = int(math.floor(u_a)) % 64
        c1 = (c0 + 1) % 64
        wa = u_a - math.floor(u_a)
        p0 = (1.0 - wa) * ref_P[r0, c0] + wa * ref_P[r0, c1]
        p1 = (1.0 - wa) * ref_P[r1, c0] + wa * ref_P[r1, c1]
        return (1.0 - wz) * p0 + wz * p1

    # Left half (X > 0, viewer's RIGHT = Crimson-Gold): angles from 0.06*pi (back) to 0.91*pi (near center-front)
    # Right half (X < 0, viewer's LEFT = Purple-Gold): angles from 1.09*pi (near center-front) to 1.94*pi (back)
    for tag_h, a_start, a_end, sk_paint, pat_rel in (
        ("L", 0.36 * math.pi, 0.90 * math.pi, p_sun_crimson, "voth/kilim-star"),
        ("R", 1.10 * math.pi, 1.64 * math.pi, p_sun_purple, "voth/banner-solar"),
    ):
        angs_h = np.linspace(a_start, a_end, C_sk)
        Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
        for cj, an in enumerate(angs_h):
            # Frontness = 1 at center-front (an == pi), 0 at outer side/back -> diagonal cutaway!
            front_w = max(0.0, -math.cos(an)) ** 1.35
            z_bot_col = z_outer_hem + (z_split_front - z_outer_hem) * front_w
            for ri in range(R_sk):
                v_r = ri / float(R_sk - 1)
                zq = z_skirt_top + (z_bot_col - z_skirt_top) * v_r
                pt_q = _interp_skirt_ring(zq, an)
                # Slight ceremonial flare proud of billowing harem trousers
                c2_q = spine_at(min(zq, TOP))[:2]
                dv2 = pt_q[:2] - c2_q
                dn2 = max(float(np.hypot(dv2[0], dv2[1])), 1e-6)
                rear_damp = 0.25 if pt_q[1] > 0.02 else 1.0
                flare_extra = (0.005 + 0.011 * (v_r ** 1.15)) * rear_damp
                Q_sk[ri, cj, 0] = c2_q[0] + dv2[0] * ((dn2 + flare_extra) / dn2)
                Q_sk[ri, cj, 1] = c2_q[1] + dv2[1] * ((dn2 + flare_extra) / dn2)
                Q_sk[ri, cj, 2] = zq
        sk_pt = _tag_pbr(
            Part(f"{gid_t}_surcoat_{tag_h}", Q_sk, False, ["body"] * R_sk, sk_paint, role="drape"),
            pattern=pat_rel, pat_albedo_mix=0.24,
        )
        sk_pt.cloth = {"start": 2, "stiff": 0.85, "layer": 1}
        sk_pt.no_conform = True
        surcoat_halves.append(sk_pt)

    # Wide 10.4 cm Emerald-Fret & Gold Royal Sash Belt + Central Two-Tier Gold Sunburst Medallion Buckle
    belt = _tag_pbr(
        _proud_belt(gid_t + "_royal_belt", WAIST - 0.050, WAIST + 0.052, p_belt_emerald, [trunk] + surcoat_halves, clearance=0.0115),
        pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.38,
    )
    buckle_outer = _centerline_medallion(gid_t + "_sun_buckle_outer", WAIST + 0.002, 0.060, p_gold_trim, [trunk, belt])
    buckle_inner = _centerline_medallion(gid_t + "_sun_buckle_boss", WAIST + 0.002, 0.036, p_gold, [trunk, belt, buckle_outer])

    # Twin Center-Front Vertical Hanging Sash Stoles / Lappets (hanging from beneath the solar buckle to mid-thigh z ~ 0.66 m!)
    stoles: List[Part] = []
    belt_surf = _dense_surface_pts([trunk, belt] + surcoat_halves)
    z_stole_top = WAIST - 0.038
    z_stole_bot = KNEE + 0.145  # ~0.662 m on male (exact GLB stole bottom 0.66 m!)
    R_st, C_st = 12, 7
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        x_ctr_st = sgn * 0.038
        hw_st = 0.025
        Q_st = np.zeros((R_st, C_st, 3), dtype=np.float64)
        for ri in range(R_st):
            v_st = ri / float(R_st - 1)
            z_s = z_stole_top + (z_stole_bot - z_stole_top) * v_st
            yf_s = -0.152
            if belt_surf is not None:
                ms = (np.abs(belt_surf[:, 0] - x_ctr_st) <= 0.032) & (np.abs(belt_surf[:, 2] - max(z_s, z_split_front)) <= 0.030) & (belt_surf[:, 1] < -0.03)
                if ms.any():
                    yf_s = float(np.percentile(belt_surf[ms, 1], 5))
            # Hang cleanly vertically below waist with subtle outward drape clearing thighs
            y_hang = min(yf_s - 0.012, -0.158 - 0.014 * v_st)
            for cj in range(C_st):
                u_c = (cj / float(C_st - 1) - 0.5) * 2.0
                Q_st[ri, cj] = [x_ctr_st + u_c * hw_st * (1.0 + 0.10 * v_st), y_hang + 0.003 * (u_c ** 2), z_s]
        st_pt = _tag_pbr(
            Part(f"{gid_t}_front_stole_{tag}", Q_st, False, ["body"] * R_st, p_stole_lappet, role="drape"),
            pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.26,
        )
        st_pt.cloth = {"start": 2, "stiff": 0.82, "layer": 2}
        st_pt.no_conform = True
        stoles.append(st_pt)

    items.append(_chn_compile(
        gid_t,
        "Tzintzun's Quartered Sun-Brocade Regalia, Cowl & Emerald Sash",
        "torso",
        [trunk, slvs, plastron_ribs, cowl, fibulae, surcoat_halves, belt, buckle_outer, buckle_inner, stoles],
    ))

    # 3. GLOVES: Ceremonial Obsidian-Black & Gold Vambrace Gauntlets
    gid_g = f"chn_{s}_tzintzun_sovereign_gauntlets"
    cuff_vam_p = P("chn_tzin_velvet", 0.022, [
        B("top", 0.0, 0.028, "solid", "chn_tzin_saffron"),
        B("bottom", 0.0, 0.022, "solid", "chn_tzin_saffron"),
    ], [PN(0.18, 0.82, "chn_inlay_jade_gold", "chn_tzin_saffron", "chn_tzin_velvet", 0.18)], fabric="leather.cuir_bouilli")
    hand_blk_p = P("chn_tzin_velvet", 0.022, [
        B("top", 0.0, 0.014, "solid", "chn_tzin_saffron"),
    ], fabric="leather.polished")
    g_pts = _sealed_gloves(gid_g, cuff_vam_p, hand_blk_p, finger_paint=hand_blk_p, f0=0.42, ease=0.0165)
    items.append(_chn_compile(gid_g, "Tzintzun's Ceremonial Black & Gold Vambrace Gauntlets", "gloves", g_pts))

    # 4. LEGS: Counterchanged Giant-Sunburst Voluminous Harem Shalwar (Right X<0 = Purple Sunburst; Left X>0 = Crimson Sunburst)
    gid_l = f"chn_{s}_tzintzun_sovereign_shalwar"
    p_pelvis_q = P("chn_tzin_purple", 0.024, [], [
        PN(0.00, 0.50, "chn_tzin_sunburst_crimson", "chn_tzin_saffron", "chn_tzin_vermilion", 0.20),
        PN(0.50, 1.00, "chn_tzin_sunburst_purple", "chn_tzin_saffron", "chn_tzin_purple", 0.20),
    ], fabric="cloth.brocade.damask")
    z_boot_top = ANKLE + (KNEE - ANKLE) * 0.56  # ~0.322 m on male (exact GLB boot-cuff gather height!)
    shalwar_pts = list(trousers(gid_l, p_sun_purple, ease=0.018, ease_end=0.009, cuff=z_boot_top - 0.018, bag=0.046, rows=20, n=32))
    if shalwar_pts and shalwar_pts[0].P.ndim == 3 and shalwar_pts[0].P.shape[0] >= 2:
        shalwar_pts[0].P[0, :, 2] = np.maximum(shalwar_pts[0].P[0, :, 2], WAIST + 0.015)

    for pt in shalwar_pts:
        nm = getattr(pt, "name", "")
        if nm.endswith("_pelvis"):
            pt.paint = p_pelvis_q
            _tag_pbr(pt, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.20)
        elif nm.endswith("_L") or nm.endswith("_Left") or getattr(pt, "side", "") == "L":
            # Left leg (X > 0, viewer's RIGHT) = Fiery Crimson-Gold Sunburst!
            pt.paint = p_sun_crimson
            _tag_pbr(pt, pattern="voth/kilim-star", pat_albedo_mix=0.18)
        elif nm.endswith("_R") or nm.endswith("_Right") or getattr(pt, "side", "") == "R":
            # Right leg (X < 0, viewer's LEFT) = Deep Blïtrit Purple-Gold Sunburst!
            pt.paint = p_sun_purple
            _tag_pbr(pt, pattern="voth/banner-solar", pat_albedo_mix=0.18)

        # Sculpt authentic harem-shalwar ballooning silhouette + 12 vertical pleats & bloused overhang above the boot cuff!
        if not nm.endswith("_pelvis") and pt.P.ndim == 3:
            R_lg, C_lg = pt.P.shape[:2]
            l_angs = np.linspace(0.0, 2.0 * math.pi, C_lg, endpoint=False)
            for ri in range(1, R_lg - 1):
                u_l = ri / float(R_lg - 1)
                # Swells wide through lower thigh, knee & calf (u = 0.35..0.88), then gathers sharply at u = 1.0!
                balloon = 0.036 * (math.sin(math.pi * (u_l ** 0.72)) ** 0.95)
                blouse_drop = -0.018 * math.exp(-(((u_l - 0.88) / 0.09) ** 2))
                ctr_l = pt.P[ri].mean(axis=0)
                dv_l = pt.P[ri, :, :2] - ctr_l[:2]
                # Keep medial inner-thigh clearance clean near x=0 so legs never self-intersect
                dn_l = np.maximum(np.hypot(dv_l[:, 0], dv_l[:, 1]), 1e-6)
                medial_damp = np.where(pt.P[ri, :, 0] * ctr_l[0] < (abs(ctr_l[0]) * 0.45), 0.42, 1.0)
                pleat_l = 1.0 + 0.042 * np.cos(l_angs * 10.0) * math.sin(math.pi * u_l)
                scale_l = ((dn_l + balloon * medial_damp) / dn_l) * pleat_l
                pt.P[ri, :, 0] = ctr_l[0] + dv_l[:, 0] * scale_l
                pt.P[ri, :, 1] = ctr_l[1] + dv_l[:, 1] * scale_l
                pt.P[ri, :, 2] += blouse_drop

    items.append(_chn_compile(gid_l, "Tzintzun's Counterchanged Sunburst Harem Shalwar", "legs", shalwar_pts, legged=True))

    # 5. FEET: Star-Medallion Black & Gold Knee-High Sovereign Greave-Boots (reaching z ~ 0.325 m)
    gid_f = f"chn_{s}_tzintzun_sovereign_boots"
    sole_blk = P("chn_tzin_velvet", 0.025, [B("top", 0.0, 0.010, "solid", "chn_tzin_saffron")], fabric="leather.cuir_bouilli")
    shaft_blk = P("chn_tzin_velvet", 0.022, [
        B("top", 0.0, 0.030, "solid", "chn_tzin_saffron"),
        B("bottom", 0.0, 0.016, "solid", "chn_tzin_saffron"),
    ], [
        PN(0.46, 0.54, "solid", "chn_tzin_saffron", "chn_tzin_velvet", 0.02),
    ], fabric="leather.polished")
    boot_pts = _proud_boots(gid_f, sole_blk, shaft_blk, cuff_paint=p_gold_trim, top=0.58, ease_top=0.0145)
    # Add front 3D embossed Gold Solar Knee-Medallions on Left & Right shin shafts
    for s_tag, s_full in (("L", "Left"), ("R", "Right")):
        sh_pt = next((bp for bp in boot_pts if getattr(bp, "name", "").endswith(f"_shaft_{s_tag}")), None)
        if sh_pt is not None and sh_pt.P.ndim == 3:
            r_top_b = max(1, int(sh_pt.P.shape[0] * 0.18))
            ring_b = sh_pt.P[r_top_b]
            idx_front = int(np.argmin(ring_b[:, 1]))
            p_med = ring_b[idx_front].copy()
            p_med[1] -= 0.005
            med_b = rosette(f"{gid_f}_shin_sun_{s_tag}", p_med, np.array([0.0, -1.0, 0.08]), np.array([1.0, 0.0, 0.0]), 0.024, p_gold, n=12, thick=0.008, rigid_joint=s_full + "Leg")
            med_b.role = "cuff"
            med_b.side = s_tag
            med_b.no_conform = True
            boot_pts.append(med_b)
    items.append(_chn_compile(gid_f, "Tzintzun's Star-Medallion Black & Gold Greave-Boots", "feet", boot_pts))

    # 6. BACK: Calf-Sweeping Box-Pleated Jet-Black Velvet & Solar-Gold Sovereign Cloak (z = 1.48 m down to z = 0.35 m)
    gid_b = f"chn_{s}_tzintzun_sovereign_cloak"
    cloak_p = P("chn_tzin_velvet", 0.024, [
        B("bottom", 0.0, 0.074, "chn_tzin_cloak_hem", "chn_tzin_saffron", "chn_tzin_velvet", 0.04),
        B("top", 0.0, 0.024, "solid", "chn_tzin_saffron"),
    ], [
        # Bold woven gold stepped-fret borders along both Left & Right front leading edges of the cloak!
        PN(0.00, 0.065, "chn_banner_solar", "chn_tzin_saffron", "chn_tzin_velvet", 0.08),
        PN(0.935, 1.00, "chn_banner_solar", "chn_tzin_saffron", "chn_tzin_velvet", 0.08),
    ], fabric="cloth.velvet.cut")

    z_cloak_hem = ANKLE + (KNEE - ANKLE) * 0.62  # ~0.349 m on male (exact GLB 0.35 m mid-calf cloak hem!)
    # Full shoulder-to-shoulder A-line royal cloak (±0.21m at shoulders -> ±0.42m at mid-calf) with <28mm shoulder anchor!
    cp = cape(gid_b, z_cloak_hem, cloak_p, ease=0.024, flare=0.22, rows=26, n=42, stiff=0.88, back_push=0.0)
    host_all = _dense_surface_pts([trunk, cowl, belt] + surcoat_halves + shalwar_pts)
    body_tree = cKDTree(core.CO)
    R_cp, C_cp = cp.P.shape[:2]
    x_acrom = abs(float(J("LeftArm")[0])) + 0.022
    for ri in range(R_cp):
        pz_row = float(cp.P[ri, :, 2].mean())
        if ri < 3:
            # Seat top 3 rows cleanly on outer clavicles/shoulders (<26mm from skin so Gate 5 passes!)
            cp.P[ri, :, 0] = np.clip(cp.P[ri, :, 0] * 1.18, -x_acrom, x_acrom)
            for cj in range(C_cp):
                d_sk, idx_sk = body_tree.query(cp.P[ri, cj])
                lim_d = 0.024 + 0.004 * ri
                if float(d_sk) > lim_d:
                    p_sk = core.CO[int(idx_sk)]
                    v_sk = cp.P[ri, cj] - p_sk
                    cp.P[ri, cj] = p_sk + v_sk * (lim_d / max(float(d_sk), 1e-6))
        else:
            u_low = (ri - 2) / float(max(R_cp - 3, 1))
            # Broad royal A-line flare out to ±0.42m framing the entire silhouette from front & back!
            target_hw = x_acrom + 0.205 * (u_low ** 0.92)
            cur_hw = max(float(np.abs(cp.P[ri, :, 0]).max()), 1e-4)
            cp.P[ri, :, 0] *= (target_hw / cur_hw)
            cp.P[ri, :, 1] += 0.032 + 0.125 * (u_low ** 1.05)
            if host_all is not None and len(host_all):
                zm = (np.abs(host_all[:, 2] - pz_row) <= 0.042) & (host_all[:, 1] > 0.01)
                if zm.any():
                    tv = host_all[zm]
                    clr_cp = 0.052 + 0.052 * u_low
                    for cj in range(C_cp):
                        nx_m = np.abs(tv[:, 0] - float(cp.P[ri, cj, 0])) <= 0.055
                        if nx_m.any():
                            y_host = float(np.percentile(tv[nx_m, 1], 99))
                            if cp.P[ri, cj, 1] < y_host + clr_cp:
                                cp.P[ri, cj, 1] = y_host + clr_cp
            pleat_amp = 0.010 * min(1.0, u_low / 0.30)
            for cj in range(2, C_cp - 2):
                u_col = cj / float(C_cp - 1)
                edge_fade = math.sin(math.pi * u_col) ** 0.75
                cp.P[ri, cj, 1] += pleat_amp * edge_fade * math.cos(u_col * 9.0 * 2.0 * math.pi)
    z_sp_anc = float(J("Spine")[2])
    r_sp = min(max(int(np.argmin(np.abs(cp.P[:, :, 2].mean(axis=1) - z_sp_anc))), 4), R_cp - 3)
    cp.cloth = {"start": r_sp, "stiff": 0.88, "layer": 2}
    cp.role = "drape"
    cp.no_conform = True
    _tag_pbr(cp, relief="pleated_hakama")
    items.append(_chn_compile(gid_b, "Tzintzun's Calf-Sweeping Black Velvet & Solar-Gold Cloak", "back", [cp]))

    return items


def _tier_8_tzintzun_nephew_decadent(s: str) -> List[Dict[str, Any]]:
    """8. `tzintzun_nephew_decadent` — Tlacaelel, Tzintzun's Decadent Temple-Prince Nephew (`media_1796032968781_6c9d7a30.jpg`)."""
    TOP, SHOULDER, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.SHOULDER, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE,
    )
    items: List[Dict[str, Any]] = []

    p_tat = P("chn_dec_woad", 0.02, [], [PN(0.0, 1.0, "solid", "chn_dec_woad", "chn_dec_woad", 0.02)], fabric="cloth.cotton.coarse")
    p_indigo = P("chn_dec_indigo", 0.020, [
        B("bottom", 0.0, 0.014, "solid", "chn_dec_ant_gold"),
    ], fabric="cloth.silk")
    p_indigo_plain = P("chn_dec_indigo", 0.018, fabric="cloth.silk")
    p_usekh = P("chn_tzin_saffron", 0.018, [
        B("top", 0.0, 0.010, "solid", "chn_tzin_saffron"),
        B("bottom", 0.0, 0.010, "solid", "chn_tzin_saffron"),
    ], [PN(0.0, 1.0, "chn_inlay_jade_gold", "chn_tzin_saffron", "chn_jade_inlay", 0.25)], fabric="metal.gold")
    p_ant_gold = P("chn_dec_ant_gold", 0.018, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_sunstep_bronze"),
    ], [PN(0.0, 1.0, "chn_relief_ancestors", "chn_solar_gold", "chn_sunstep_bronze", 0.24)], fabric="metal.brass")
    p_gold_bright = P("chn_tzin_saffron", 0.014, fabric="metal.gold")
    p_crimson_gem = P("chn_porphyry_red", 0.014, fabric="beads.glass")
    p_plum_rib = P("chn_dec_plum_rib", 0.020, [
        B("bottom", 0.0, 0.014, "solid", "chn_dec_ant_gold"),
    ], fabric="cloth.silk")

    # 1. HEAD: Cranial-to-Cheekbone Woad-Blïtrit & Chalk Stripes (`+2.2 mm` flush cutout, 100% bare ash-grey head!)
    gid_h = f"chn_{s}_decadent_stripes_tattoo"
    tat_shell = _head_tattoo_shell(gid_h + "_stripes", p_tat, "_chn/decadent_cranial_tattoo", offset_m=0.0022, metallic=0.0, roughness=0.76)
    ent_h = _chn_compile(
        gid_h,
        "Decadent Prince's Woad-and-Blïtrit Cranial & Cheek Stripes",
        "head",
        [tat_shell],
        covers_hair=True,
        covers_face=False,
    )
    ent_h.pop("hide", None)
    ent_h.pop("hide_by", None)
    ent_h["hides"] = 0
    ent_h["hide_parts"] = []
    items.append(ent_h)

    # 2. TORSO: Bare Left Chest (`open_torso=True`) + Polychrome Usekh Collar + Indigo Silk Cowl + Gold Idol Clasp + Right-Shoulder Wing-Toga + Solar-Cross Belt
    gid_t = f"chn_{s}_decadent_asymmetric_stole"
    z_top_safe = TOP - 0.013

    # A. Polychrome Jade, Turquoise, Crimson & Gold Chichani Usekh Collar resting on upper chest
    usekh = _proud_gorget(gid_t + "_usekh", 0.118, p_usekh, [], drop=0.098, v_point=0.026, clearance=0.0065)
    usekh.P[..., 2] = np.minimum(usekh.P[..., 2], z_top_safe - 0.004)
    _tag_pbr(
        usekh,
        pattern="_chn/decadent_usekh_collar",
        pat_albedo_mix=0.94,
        pat_normal_mix=0.85,
        pat_rep_u=1.0,
        pat_rep_v=1.0,
        metallic=0.52,
        roughness=0.24,
    )

    # B. Voluminous Multi-Fold Deep Indigo-Blïtrit Silk Neck Cowl (`z <= TOP - 0.012`, `role='band'`)
    R_cw, C_cw = 9, 52
    cowl_angs = np.linspace(0.0, 2.0 * math.pi, C_cw, endpoint=False)
    Q_cowl = np.zeros((R_cw, C_cw, 3), dtype=np.float64)
    for ri in range(R_cw):
        ur = ri / float(R_cw - 1)
        z_r = z_top_safe - 0.068 * ur
        c2_cw = spine_at(z_r)[:2]
        pleat_sw = 0.014 + 0.024 * math.sin(math.pi * ur) + 0.005 * math.sin(ur * math.pi * 3.0)
        for cj, an in enumerate(cowl_angs):
            d_xy = np.array([math.sin(an), math.cos(an), 0.0], dtype=np.float64)
            front_dip = -0.018 * (max(0.0, -math.cos(an)) ** 1.6) * ur
            z_q = min(z_top_safe, z_r + front_dip)
            ro = np.array([c2_cw[0], c2_cw[1], z_q], dtype=np.float64) + d_xy * 0.28
            hit = first_hit(ro, -d_xy, maxd=0.26, bvh=core.BVH_T)
            r_sk = (0.28 - float(hit)) if (hit is not None and 0.035 < float(hit) < 0.25) else 0.078
            pt_cw = np.array([c2_cw[0], c2_cw[1], z_q]) + d_xy * (r_sk + pleat_sw)
            x_lim_cw = abs(float(J("LeftArm")[0])) - 0.008
            if abs(pt_cw[0]) > x_lim_cw:
                pt_cw[0] = math.copysign(x_lim_cw, pt_cw[0])
            Q_cowl[ri, cj] = pt_cw
    cowl_pt = _tag_pbr(
        Part(gid_t + "_neck_cowl", Q_cowl, True, ["body"] * R_cw, p_indigo, role="band"),
        pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.0, pat_rep_v=1.0,
    )
    cowl_pt.no_conform = True

    # C. Sculpted 3D Golden Sun-Idol / Ancestor Figurine Clasp at Throat (`x=0`, exact `media_1796032968781_6c9d7a30.jpg` match!)
    cowl_surf = _dense_surface_pts([usekh, cowl_pt])
    z_idol = z_top_safe - 0.048
    y_idol = -0.118
    if cowl_surf is not None:
        m_id = (np.abs(cowl_surf[:, 0]) <= 0.022) & (np.abs(cowl_surf[:, 2] - z_idol) <= 0.025) & (cowl_surf[:, 1] < -0.02)
        if m_id.any():
            y_idol = float(np.percentile(cowl_surf[m_id, 1], 6))
    p_idol = np.array([0.0, y_idol - 0.008, z_idol], dtype=np.float64)
    idol_parts: List[Part] = []
    id_head = rosette(gid_t + "_idol_head", p_idol + np.array([0.0, -0.002, 0.015]), np.array([0.0, -1.0, 0.12]), np.array([1.0, 0.0, 0.0]), 0.013, p_gold_bright, n=12, thick=0.009)
    id_wings = tube(gid_t + "_idol_wings", [p_idol + np.array([-0.022, 0.001, 0.004]), p_idol + np.array([0.0, -0.003, 0.006]), p_idol + np.array([0.022, 0.001, 0.004])], [0.0068, 0.0090, 0.0068], p_gold_bright, n=8)
    idol_parts.extend([id_head, id_wings])
    for sgn_i, tg_i in ((-1.0, "R"), (1.0, "L")):
        id_leg = tube(
            f"{gid_t}_idol_leg_{tg_i}",
            [p_idol + np.array([sgn_i * 0.004, -0.002, 0.002]), p_idol + np.array([sgn_i * 0.012, -0.004, -0.026])],
            [0.0072, 0.0055],
            p_gold_bright,
            n=8,
        )
        idol_parts.append(id_leg)
    for ip in idol_parts:
        ip.role = "band"
        ip.no_conform = True

    # D. Structured Right-Shoulder Silk Wing-Cap (`side=R`, `X < 0`, viewer's LEFT) + Lush Wide Diagonal Pleated Silk Toga-Sash -> Left Hip (`X > 0`)
    r_wing = pauldron(gid_t + "_r_wing_cap", R, p_indigo, reach=0.25, ease=0.032, flare_end=1.42, span=1.88, rows=9, n=22)
    R_rw, C_rw = r_wing.P.shape[:2]
    for ri in range(R_rw):
        u_rw = ri / float(R_rw - 1)
        r_wing.P[ri, :, 0] -= 0.020 * math.sin(math.pi * u_rw) + 0.028 * u_rw
        r_wing.P[ri, :, 2] += 0.020 * math.sin(math.pi * (1.0 - 0.65 * u_rw))
        for cj in range(C_rw):
            r_wing.P[ri, cj, 1] += -0.005 * math.cos(cj * 1.4)
    r_wing.P[..., 2] = np.minimum(r_wing.P[..., 2], z_top_safe)
    r_wing.role = "pauldron"
    r_wing.no_conform = True
    _tag_pbr(r_wing, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=1.5, pat_rep_v=1.0, relief="pleated_hakama")

    # Broad Diagonal Pleated Silk Toga-Sash (`width = 0.215 m`) sweeping from Right shoulder (`high=1.52*pi`) to Left waist (`X > 0`)!
    diag_sash = band(gid_t + "_diag_toga", WAIST - 0.026, SHOULDER + 0.010, 0.215, 0.030, p_indigo, high=1.52 * math.pi, rows=13, n=64)
    host_sash = _dense_surface_pts([usekh])
    body_tr = cKDTree(core.CO)
    R_ds, C_ds = diag_sash.P.shape[:2]
    x_ac_lim = abs(float(J("LeftArm")[0])) - 0.006
    for ri in range(R_ds):
        u_dr = ri / float(R_ds - 1)
        pleat_r = 0.0055 * math.sin(u_dr * math.pi * 6.0)
        for cj in range(C_ds):
            px, py, pz = float(diag_sash.P[ri, cj, 0]), float(diag_sash.P[ri, cj, 1]), float(diag_sash.P[ri, cj, 2])
            pz = min(pz, z_top_safe - 0.006)
            if abs(px) > x_ac_lim:
                px = math.copysign(x_ac_lim, px)
            c2_d = spine_at(max(pz, WAIST - 0.06))[:2]
            dx, dy = px - float(c2_d[0]), py - float(c2_d[1])
            dn = max(math.hypot(dx, dy), 1e-6)
            u_xy = np.array([dx / dn, dy / dn], dtype=np.float64)
            ro = np.array([c2_d[0], c2_d[1], pz], dtype=np.float64) + np.array([u_xy[0] * 0.32, u_xy[1] * 0.32, 0.0])
            hit = first_hit(ro, np.array([-u_xy[0], -u_xy[1], 0.0]), maxd=0.30, bvh=core.BVH_T)
            r_req = ((0.32 - float(hit)) if (hit is not None and 0.03 < float(hit) < 0.29) else dn) + 0.017 + pleat_r
            if host_sash is not None and len(host_sash):
                zm_h = np.abs(host_sash[:, 2] - pz) <= 0.022
                if zm_h.any():
                    tv = host_sash[zm_h]
                    tv_d = tv[:, :2] - c2_d[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                    if sec.any():
                        r_req = max(r_req, float(tv_r[sec].max()) + 0.010 + pleat_r)
            diag_sash.P[ri, cj] = [c2_d[0] + u_xy[0] * r_req, c2_d[1] + u_xy[1] * r_req, pz]
            d_b, _ = body_tr.query(diag_sash.P[ri, cj])
            if float(d_b) < 0.008:
                diag_sash.P[ri, cj, :2] += u_xy * (0.009 - float(d_b))
    diag_sash.role = "band"
    diag_sash.no_conform = True
    _tag_pbr(diag_sash, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.0, pat_rep_v=1.0, relief="pleated_hakama")

    # E. Wide Antique-Gold Corset-Belt with Shaped Central Medallion & Crimson-Gold Vothic Solar Saltire Cross!
    belt = _proud_belt(gid_t + "_corset_belt", WAIST - 0.044, WAIST + 0.046, p_ant_gold, [diag_sash], clearance=0.011)
    R_bt, C_bt = belt.P.shape[:2]
    for ri in range(R_bt):
        v_b = (ri / float(R_bt - 1) - 0.5) * 2.0
        z_med = float(np.median(belt.P[ri, :, 2]))
        z_ctr_b = WAIST + 0.001
        dz_b = z_med - z_ctr_b
        for cj in range(C_bt):
            if belt.P[ri, cj, 1] < -0.04 and abs(belt.P[ri, cj, 0]) < 0.088:
                cusp = math.cos((belt.P[ri, cj, 0] / 0.088) * 0.5 * math.pi) ** 1.4
                belt.P[ri, cj, 2] = z_ctr_b + dz_b * (1.0 + 0.58 * cusp)
                belt.P[ri, cj, 1] -= 0.005 * cusp * (1.0 - 0.4 * v_b * v_b)
    _tag_pbr(belt, pattern="voth/inlay-jade-gold", pat_albedo_mix=0.22, metallic=0.92, roughness=0.28)

    med_bezel = _centerline_medallion(gid_t + "_belt_bezel", WAIST + 0.001, 0.045, p_gold_bright, [diag_sash, belt])
    med_crim = _centerline_medallion(gid_t + "_belt_crimson", WAIST + 0.001, 0.033, p_crimson_gem, [diag_sash, belt, med_bezel])
    # Sculpted 3D Golden Saltire X-Cross sitting proudly in front of the crimson disc!
    p_x_ctr = med_crim.P.reshape(-1, 3).mean(axis=0) + np.array([0.0, -0.0095, 0.0])
    x_bars: List[Part] = []
    for sgn_x, tg_x in ((-1.0, "A"), (1.0, "B")):
        xb = tube(
            f"{gid_t}_solar_x_{tg_x}",
            [p_x_ctr + np.array([-0.022, 0.002, -sgn_x * 0.022]), p_x_ctr + np.array([0.0, -0.002, 0.0]), p_x_ctr + np.array([0.022, 0.002, sgn_x * 0.022])],
            [0.0052, 0.0062, 0.0052],
            p_gold_bright,
            n=8,
        )
        xb.role = "band"
        xb.no_conform = True
        x_bars.append(xb)

    items.append(_chn_compile(
        gid_t,
        "Decadent Prince's One-Shoulder Blïtrit Silk Drape & Inlaid Solar Collar",
        "torso",
        [usekh, cowl_pt, idol_parts, r_wing, diag_sash, belt, med_bezel, med_crim, x_bars],
        open_torso=True,
    ))

    # 3. GLOVES: 100% Bare Forearms & Hands with 3D Royal Gold Knuckle/Signet Rings
    gid_g = f"chn_{s}_decadent_bare_rings"
    ring_parts: List[Part] = []
    for side_full, s_tag, f_specs in (
        ("Left", "L", (("Index1", "Index2", 0.45), ("Ring1", "Ring2", 0.48))),
        ("Right", "R", (("Index1", "Index2", 0.45), ("Middle1", "Middle2", 0.50), ("Ring1", "Ring2", 0.45))),
    ):
        for j_a, j_b, frac in f_specs:
            pa, pb = J(f"{side_full}Hand{j_a}"), J(f"{side_full}Hand{j_b}")
            pc = pa + (pb - pa) * frac
            u_f = (pb - pa) / max(float(np.linalg.norm(pb - pa)), 1e-6)
            sd_f = np.cross(u_f, np.array([0.0, 0.0, 1.0]))
            sd_f /= max(float(np.linalg.norm(sd_f)), 1e-6)
            rg = rosette(f"{gid_g}_ring_{s_tag}_{j_a}", pc, u_f, sd_f, 0.0115, p_gold_bright, n=12, thick=0.0055, rigid_joint=f"{side_full}Hand{j_a}")
            rg.no_conform = True
            ring_parts.append(rg)
    # Ultra-slim royal gold wrist-bangle on Right wrist
    rw_cuff = sleeve(f"{gid_g}_wrist_gold_R", R, p_gold_bright, f0=0.91, f1=0.96, ease=0.0045, flare=0.0, rows=4, n=20)
    rw_cuff.role = "cuff"
    rw_cuff.side = "R"
    ring_parts.append(rw_cuff)
    ent_g = _chn_compile(gid_g, "Decadent Prince's Gold-Ringed Bare Hands", "gloves", ring_parts)
    ent_g.pop("hide", None)
    ent_g.pop("hide_by", None)
    ent_g["hides"] = 0
    items.append(ent_g)

    # 4. LEGS: Floor-Sweeping Pleated Blïtrit-Indigo Silk Skirt + Right-Hip Swag + 3-Column Gilded Vothic-Script Stole + Twin Plum Ribbons
    gid_l = f"chn_{s}_decadent_hieroglyph_skirt"
    inner_trews = list(trousers(gid_l + "_inner", p_indigo_plain, ease=0.008, ease_end=0.005, cuff=ANKLE + 0.045, bag=0.003, rows=12, n=24))
    if inner_trews and inner_trews[0].P.ndim == 3:
        inner_trews[0].P[0, :, 2] = np.maximum(inner_trews[0].P[0, :, 2], WAIST + 0.010)
    _tag_pbr(inner_trews, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=1.5, pat_rep_v=1.5)

    z_sk_top = WAIST + 0.010
    z_sk_bot = 0.052
    skirt = torso_tube(gid_l + "_skirt", z_sk_top, z_sk_bot, 0.032, p_indigo, ease_bottom=0.078, hang_from=WAIST, flare=0.145, n=56, rows=22)
    R_sk, C_sk = skirt.P.shape[:2]
    sk_angs = np.linspace(0.0, 2.0 * math.pi, C_sk, endpoint=False)
    for ri in range(1, R_sk):
        v_r = ri / float(R_sk - 1)
        c2_sk = spine_at(max(float(skirt.P[ri, :, 2].mean()), CROTCH))[:2]
        dx = skirt.P[ri, :, 0] - c2_sk[0]
        dy = skirt.P[ri, :, 1] - c2_sk[1]
        dn = np.maximum(np.hypot(dx, dy), 1e-6)
        pleat = 0.0095 * np.cos(sk_angs * 14.0) * min(1.0, v_r / 0.22)
        r_hip_w = np.exp(-(((sk_angs - 1.42 * math.pi) / 0.34) ** 2)) * math.exp(-(((v_r - 0.24) / 0.16) ** 2))
        swag_out = 0.052 * r_hip_w
        new_r = dn + pleat + swag_out
        skirt.P[ri, :, 0] = c2_sk[0] + dx * (new_r / dn)
        skirt.P[ri, :, 1] = c2_sk[1] + dy * (new_r / dn)
        skirt.P[ri, :, 2] -= 0.016 * r_hip_w
    skirt.cloth = {"start": 3, "stiff": 0.84, "layer": 1}
    skirt.no_conform = True
    _tag_pbr(skirt, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.5, pat_rep_v=2.0, relief="pleated_hakama")

    # Wide Floor-Length 3-Column Antique-Gold Vothic-Glyphic Central Tabard-Stole (`x in [-0.086..+0.086]`)
    sk_surf = _dense_surface_pts([skirt])
    R_gs, C_gs = 20, 13
    Q_gs = np.zeros((R_gs, C_gs, 3), dtype=np.float64)
    z_gs_top = WAIST - 0.036
    z_gs_bot = 0.058
    for ri in range(R_gs):
        vr = ri / float(R_gs - 1)
        zq = z_gs_top + (z_gs_bot - z_gs_top) * vr
        hw_gs = 0.074 + 0.016 * vr
        for cj in range(C_gs):
            uc = (cj / float(C_gs - 1) - 0.5) * 2.0
            xq = uc * hw_gs
            yf = -0.155 - 0.032 * vr
            if sk_surf is not None:
                mg = (np.abs(sk_surf[:, 0] - xq) <= 0.026) & (np.abs(sk_surf[:, 2] - zq) <= 0.032) & (sk_surf[:, 1] < -0.02)
                if mg.any():
                    yf = min(yf, float(np.percentile(sk_surf[mg, 1], 6)))
            Q_gs[ri, cj] = [xq, yf - 0.011 + 0.004 * (uc * uc), zq]
    gold_stole = _tag_pbr(
        Part(gid_l + "_glyph_stole", Q_gs, False, ["body"] * R_gs, p_ant_gold, role="drape"),
        pattern="_chn/decadent_gold_stole",
        pat_albedo_mix=0.92,
        pat_normal_mix=0.88,
        pat_rep_u=1.0,
        pat_rep_v=1.0,
        metallic=0.92,
        roughness=0.27,
    )
    gold_stole.cloth = {"start": 3, "stiff": 0.86, "layer": 2}
    gold_stole.no_conform = True

    # Twin Blïtrit-Purple Silk Ribbon Drops flanking the top of the golden stole
    ribbons: List[Part] = []
    for sgn_r, tg_r in ((-1.0, "R"), (1.0, "L")):
        R_rb, C_rb = 10, 5
        Q_rb = np.zeros((R_rb, C_rb, 3), dtype=np.float64)
        for ri in range(R_rb):
            vr = ri / float(R_rb - 1)
            zq = (WAIST - 0.034) + ((KNEE + 0.16) - (WAIST - 0.034)) * vr
            xc_r = sgn_r * (0.078 + 0.010 * vr)
            yf_r = -0.166 - 0.018 * vr
            if sk_surf is not None:
                mr = (np.abs(sk_surf[:, 0] - xc_r) <= 0.024) & (np.abs(sk_surf[:, 2] - zq) <= 0.030) & (sk_surf[:, 1] < -0.02)
                if mr.any():
                    yf_r = min(yf_r, float(np.percentile(sk_surf[mr, 1], 6)) - 0.014)
            for cj in range(C_rb):
                uc = (cj / float(C_rb - 1) - 0.5) * 2.0
                Q_rb[ri, cj] = [xc_r + uc * 0.013, yf_r, zq]
        rb_pt = Part(f"{gid_l}_plum_ribbon_{tg_r}", Q_rb, False, ["body"] * R_rb, p_plum_rib, role="drape")
        rb_pt.cloth = {"start": 2, "stiff": 0.82, "layer": 2}
        rb_pt.no_conform = True
        ribbons.append(rb_pt)

    items.append(_chn_compile(
        gid_l,
        "Decadent Prince's Pleated Blïtrit-Indigo Skirt & Gilded Vothic-Script Stole",
        "legs",
        [inner_trews, skirt, gold_stole, ribbons],
        legged=True,
    ))

    # 5. FEET: Gilded Vothic Platform Temple Sandals (bare ash-slate toes exposed!)
    gid_f = f"chn_{s}_decadent_temple_sandals"
    sandal_pts: List[Part] = []
    for s_full, s_tag in (("Left", "L"), ("Right", "R")):
        sgn_s = 1.0 if s_tag == "L" else -1.0
        jf, jt = J(f"{s_full}Foot"), J(f"{s_full}ToeBase")
        cx_f = float(jf[0])
        # Gilded platform sole slab under foot
        y_heel = float(jf[1]) + 0.048
        y_toe = float(jt[1]) - 0.068
        sole_p = tube(
            f"{gid_f}_platform_{s_tag}",
            [np.array([cx_f, y_heel, 0.011]), np.array([cx_f, 0.5 * (y_heel + y_toe), 0.011]), np.array([cx_f, y_toe, 0.011])],
            [0.038, 0.046, 0.036],
            p_ant_gold,
            n=12,
            rigid_joint=f"{s_full}Foot",
        )
        sole_p.P[..., 2] = np.clip(sole_p.P[..., 2], 0.0005, 0.021)
        sole_p.role = "band"
        sole_p.side = s_tag
        # Crossed golden instep straps
        instep = tube(
            f"{gid_f}_strap_{s_tag}",
            [np.array([cx_f - sgn_s * 0.044, float(jt[1]) + 0.025, 0.018]), np.array([cx_f, float(jt[1]) + 0.035, 0.066]), np.array([cx_f + sgn_s * 0.044, float(jt[1]) + 0.025, 0.018])],
            [0.008, 0.010, 0.008],
            p_gold_bright,
            n=8,
            rigid_joint=f"{s_full}Foot",
        )
        instep.role = "band"
        instep.side = s_tag
        jl, jft = J(f"{s_full}Leg"), J(f"{s_full}Foot")
        ank_pt = limb_tube(f"{gid_f}_shin_ank_{s_tag}", None, None, 0.008, p_gold_bright, n=20, rows=4, ease_end=0.008, path=[jl + (jft - jl) * 0.84, jl + (jft - jl) * 0.94], bvh=core.BVH, rmax=0.085, role="band", side=s_tag)
        sandal_pts.extend([sole_p, instep, ank_pt])
    ent_f = _chn_compile(gid_f, "Decadent Prince's Gilded Vothic Platform Temple Sandals", "feet", sandal_pts)
    ent_f.pop("hide", None)
    ent_f.pop("hide_by", None)
    ent_f["hides"] = 0
    items.append(ent_f)

    # 6. BACK: Asymmetric Pleated Blïtrit-Indigo Silk Toga Train (`< 26 mm` shoulder clearance, pure cloth!)
    gid_b = f"chn_{s}_decadent_silk_train"
    train = _dorsal_cape(gid_b, ANKLE + 0.08, p_indigo, [cowl_pt, diag_sash, belt, skirt])
    # Give subtle asymmetric diagonal sweep toward Right shoulder (`X < 0`) -> full wide bottom hem
    R_tr, C_tr = train.P.shape[:2]
    for ri in range(3, R_tr):
        u_tr = (ri - 2) / float(max(R_tr - 3, 1))
        for cj in range(2, C_tr - 2):
            u_col = cj / float(C_tr - 1)
            train.P[ri, cj, 1] += 0.008 * min(1.0, u_tr / 0.3) * math.sin(math.pi * u_col) * math.cos(u_col * 8.0 * 2.0 * math.pi)
    _tag_pbr(train, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.0, pat_rep_v=2.0, relief="pleated_hakama")
    items.append(_chn_compile(gid_b, "Decadent Prince's Asymmetric Blïtrit Silk Toga Train", "back", [train]))

    return items


def _tier_9_tzintzun_nephew_brutal(s: str) -> List[Dict[str, Any]]:
    """9. `tzintzun_nephew_brutal` — Xolotl, Tzintzun's Brutal Pit-Prince Nephew (`media_1796032978962_40d37847.jpg`)."""
    TOP, SHOULDER, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.SHOULDER, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE,
    )
    items: List[Dict[str, Any]] = []

    # CRITICAL: Use `cloth.cotton.coarse` (NOT `metal.*`) on cutout tattoo `Part`s so `_auto_solidify_legacy_open_armor`
    # NEVER turns open cutout patches into closed armor plates! Metallic PBR sheen comes from `_tag_pbr(..., metallic=0.72)`!
    p_bru_tat = P("chn_bru_silver_tat", 0.02, [], [PN(0.0, 1.0, "solid", "chn_bru_silver_tat", "chn_bru_scale_gold", 0.02)], fabric="cloth.cotton.coarse")
    p_scale_tat = P("chn_bru_scale_gold", 0.02, [], [PN(0.0, 1.0, "solid", "chn_bru_scale_gold", "chn_bru_silver_tat", 0.02)], fabric="cloth.cotton.coarse")
    p_coil_gold = P("chn_bru_coil_gold", 0.016, fabric="metal.brass")
    p_bone = P("chn_bru_cord_bone", 0.022, fabric="shell.nacre")
    p_obs_vest = P("chn_bru_obsidian", 0.016, [
        B("bottom", 0.0, 0.008, "solid", "chn_bru_coil_gold"),
    ], fabric="cloth.wool.fulled")
    p_char_bronze = P("chn_bru_char_bronze", 0.020, [
        B("top", 0.0, 0.010, "solid", "chn_bru_coil_gold"),
        B("bottom", 0.0, 0.010, "solid", "chn_bru_coil_gold"),
    ], fabric="metal.bronze")
    p_lame_obs = P("chn_bru_obsidian", 0.016, fabric="armor.lamellar.urushi")
    p_linen = P("chn_bru_ash_linen", 0.025, [], [PN(0.0, 1.0, "solid", "chn_bru_ash_linen", "chn_bru_ash_dark", 0.02)], fabric="cloth.linen.sea")
    p_shin = P("chn_bru_ash_dark", 0.028, [
        B("top", 0.0, 0.012, "solid", "chn_bru_ash_linen"),
    ], fabric="cloth.cotton.coarse")

    # 1. HEAD: Facial Contour Tattoos + 3 Rows of Raised 3D Golden Cranial Dermal Studs (`media_1796032978962_40d37847.jpg`)
    gid_h = f"chn_{s}_brutal_scar_tattoos"
    face_shell = _head_tattoo_shell(gid_h + "_contours", p_bru_tat, "_chn/brutal_face_tattoo", offset_m=0.0022, metallic=0.72, roughness=0.30)
    head_parts: List[Part] = [face_shell]

    a_h, b_h, up_h, bk_h, left_h, _, f_eyes_h, f_brow_h, _, _ = head_landmarks_exact()
    a_h, b_h = a_h.copy(), b_h.copy()
    a_h[0] = b_h[0] = 0.0
    fb_h = max(float(f_brow_h), float(f_eyes_h) + 0.11, 0.63)
    c_cran_h = a_h + (b_h - a_h) * fb_h
    # 3 longitudinal rows of 3D golden cranial pearl-studs across upper forehead & shaved crown!
    stud_rows = (
        ("C", 0.0, (0.06, 0.16, 0.27, 0.38, 0.49)),
        ("L", 0.155 * math.pi, (0.09, 0.20, 0.31, 0.42)),
        ("R", -0.155 * math.pi, (0.09, 0.20, 0.31, 0.42)),
    )
    for r_tag, az_s, phi_fracs in stud_rows:
        for si, pf_k in enumerate(phi_fracs):
            phi_s = pf_k * math.pi
            d_hor = -bk_h * math.cos(az_s) + left_h * math.sin(az_s)
            d_s = d_hor * math.cos(phi_s) + up_h * math.sin(phi_s)
            d_s /= max(float(np.linalg.norm(d_s)), 1e-9)
            t_in = first_hit(c_cran_h + d_s * 0.25, -d_s, maxd=0.22)
            r_sk = (0.25 - float(t_in)) if (t_in is not None and 0.048 < (0.25 - float(t_in)) < 0.165) else 0.102
            p_stud = c_cran_h + d_s * (r_sk + 0.0038)
            st_pt = blob(f"{gid_h}_stud_{r_tag}_{si}", p_stud, (0.0095, 0.0065, 0.0095), p_coil_gold, n=10, rows=5, out=d_s, rigid_joint="Head")
            st_pt.no_conform = True
            head_parts.append(st_pt)
    # Small forged bronze helix ear-studs (outside-in raycast onto ear/temple so M & F both weld <4mm!)
    for sd_e, tg_e in ((-1.0, "R"), (1.0, "L")):
        c_eh = a_h + (b_h - a_h) * 0.42 + bk_h * 0.010
        d_eh = left_h * sd_e
        t_eh = first_hit(c_eh + d_eh * 0.16, -d_eh, maxd=0.14)
        r_eh = (0.16 - float(t_eh)) if (t_eh is not None and 0.045 < (0.16 - float(t_eh)) < 0.115) else 0.078
        p_eh = c_eh + d_eh * (r_eh + 0.0025)
        er = rosette(f"{gid_h}_ear_stud_{tg_e}", p_eh, d_eh, up_h, 0.0085, p_coil_gold, n=10, thick=0.004, rigid_joint="Head")
        er.no_conform = True
        head_parts.append(er)

    ent_h = _chn_compile(
        gid_h,
        "Brutal Prince's Gold-Studded Cranium & Facial Contour Tattoos",
        "head",
        head_parts,
        covers_hair=True,
        covers_face=False,
    )
    ent_h.pop("hide", None)
    ent_h.pop("hide_by", None)
    ent_h["hides"] = 0
    ent_h["hide_parts"] = []
    items.append(ent_h)

    # 2. TORSO: Bare Muscular Chest (`open_torso=True`) + Scale & Spiral Arm Tattoos + Bead Choker + Sharp-Shouldered Obsidian V-Vest + Solar-Lotus Gladiator Belt
    gid_t = f"chn_{s}_brutal_obsidian_vest"
    z_top_safe = TOP - 0.013

    # A. Flush Golden Clavicle-to-Pectoral Scale Patch + Dorsal Spine Scale Patch + Swirling Arm-Band Tattoos
    pec_scales = _skin_flush_patch_cyl(
        gid_t + "_pec_scales", z_top_safe - 0.002, CHEST - 0.018,
        0.64 * math.pi, 1.36 * math.pi, 14, 26, p_scale_tat, "_chn/brutal_chest_scales",
        offset_m=0.0022, metallic=0.68, roughness=0.32,
    )
    back_scales = _skin_flush_patch_cyl(
        gid_t + "_spine_scales", z_top_safe - 0.010, CHEST - 0.030,
        -0.28 * math.pi, 0.28 * math.pi, 12, 18, p_scale_tat, "_chn/brutal_chest_scales",
        offset_m=0.0022, metallic=0.68, roughness=0.32,
    )
    arm_tats: List[Part] = []
    for side_full, s_tag in (("Left", "L"), ("Right", "R")):
        ja, je, jh = J(f"{side_full}Arm"), J(f"{side_full}ForeArm"), J(f"{side_full}Hand")
        arm_tats.append(_skin_flush_limb_band(
            f"{gid_t}_upper_tat_{s_tag}",
            ja + (je - ja) * 0.14, ja + (je - ja) * 0.90,
            0.0, 1.94 * math.pi, 12, 22, p_bru_tat, "_chn/brutal_arm_spirals",
            side_char=s_tag, offset_m=0.0022, metallic=0.66, roughness=0.33,
        ))
        f_end_fa = 0.50 if s_tag == "L" else 0.80  # Stops cleanly above Left 6-coil bracer & Right wrist cuff!
        arm_tats.append(_skin_flush_limb_band(
            f"{gid_t}_fore_tat_{s_tag}",
            je + (jh - je) * 0.06, je + (jh - je) * f_end_fa,
            0.0, 1.94 * math.pi, 10, 20, p_bru_tat, "_chn/brutal_arm_spirals",
            side_char=s_tag, offset_m=0.0022, metallic=0.66, roughness=0.33,
        ))

    # B. Beaded Antique-Gold & Bone Throat Necklace/Choker (`z <= TOP - 0.014` so 0 Head weight!)
    choker_beads: List[Part] = []
    n_beads = 22
    for bi in range(n_beads):
        an_b = 2.0 * math.pi * (bi / float(n_beads))
        d_b = np.array([math.sin(an_b), math.cos(an_b), 0.0], dtype=np.float64)
        front_dip_b = -0.026 * (max(0.0, -math.cos(an_b)) ** 1.5)
        z_b = min(z_top_safe - 0.002, (TOP - 0.015) + front_dip_b)
        c2_b = spine_at(z_b)[:2]
        ro_b = np.array([c2_b[0], c2_b[1], z_b]) + d_b * 0.24
        hit_b = first_hit(ro_b, -d_b, maxd=0.22, bvh=core.BVH_T)
        r_b = ((0.24 - float(hit_b)) if (hit_b is not None and 0.03 < float(hit_b) < 0.21) else 0.072) + 0.0075
        p_bd = np.array([c2_b[0] + d_b[0] * r_b, c2_b[1] + d_b[1] * r_b, z_b])
        bd_p = p_bone if (bi % 3 == 1) else p_coil_gold
        bd = blob(f"{gid_t}_choker_bd_{bi:02d}", p_bd, (0.013, 0.012, 0.013), bd_p, n=8, rows=5, out=d_b)
        bd.role = "band"
        bd.no_conform = True
        choker_beads.append(bd)

    # C. Crisscrossed Ash-Linen Abdominal Wrap (`WAIST + 0.012 .. CHEST - 0.088`) visible inside lower V-plunge!
    ab_wrap = torso_tube(gid_t + "_ab_wrap", CHEST - 0.088, WAIST + 0.008, 0.013, p_linen, ease_bottom=0.012, n=44, rows=8)
    _tag_pbr(ab_wrap, pattern="_chn/brutal_linen_bandage", allow_cutout=False, pat_albedo_mix=0.92, pat_normal_mix=0.85, pat_rep_u=2.0, pat_rep_v=0.6)

    # D. Sharp-Shouldered Sleeveless Matte-Obsidian V-Lapel War-Vest (`5mm` solidified true jet-obsidian `#111318` lapels & pit-lord wings!)
    R_vs, C_vs = 12, 28
    Q_vest = np.zeros((R_vs, C_vs, 3), dtype=np.float64)
    z_vs_top = z_top_safe
    z_vs_bot = WAIST - 0.008
    x_acrom_b = abs(float(J("LeftArm")[0]))
    for ri in range(R_vs):
        ur = ri / float(R_vs - 1)
        zq = z_vs_top + (z_vs_bot - z_vs_top) * ur
        c2_v = spine_at(max(zq, WAIST - 0.05))[:2]
        gap_half = (0.35 * (1.0 - ur ** 1.25) + 0.05) * math.pi
        a_lo = -math.pi + gap_half
        a_hi = math.pi - gap_half
        angs_v = np.linspace(a_lo, a_hi, C_vs)
        for cj, an in enumerate(angs_v):
            d_xy = np.array([math.sin(an), math.cos(an), 0.0], dtype=np.float64)
            ro = np.array([c2_v[0], c2_v[1], zq], dtype=np.float64) + d_xy * 0.34
            hit = first_hit(ro, -d_xy, maxd=0.32, bvh=core.BVH_T)
            r_sk = (0.34 - float(hit)) if (hit is not None and 0.035 < float(hit) < 0.31) else 0.145
            lat_w = max(0.0, (abs(math.sin(an)) - 0.50) / 0.50)
            sh_wing = 0.062 * (lat_w ** 1.15) * math.exp(-(((ur - 0.12) / 0.18) ** 2))
            lapel_lift = 0.006 * (1.0 if (cj <= 2 or cj >= C_vs - 3) else 0.0)
            pt_v = np.array([c2_v[0], c2_v[1], zq]) + d_xy * (r_sk + 0.020 + sh_wing + lapel_lift)
            if sh_wing > 0.010:
                pt_v[2] = min(z_top_safe, pt_v[2] + 0.30 * sh_wing)
            if abs(pt_v[0]) > x_acrom_b + 0.052:
                pt_v[0] = math.copysign(x_acrom_b + 0.052, pt_v[0])
            Q_vest[ri, cj] = pt_v
    vest_pt = pf.solidify_plate_grid(gid_t + "_obsidian_vest", Q_vest, p_obs_vest, thick=0.0052, rim_lip=0.0020, role="band", no_conform=True)
    vest_pt._solidified_open_cols = C_vs
    _tag_pbr(vest_pt, pattern="_chn/brutal_obsidian_solid", pat_albedo_mix=0.98, pat_rep_u=2.0, pat_rep_v=1.5, roughness=0.78, metallic=0.0)

    # Sculpted 3D Golden 3-Blade Vothic Solar-Triskele Crests on Left & Right Upper Lapels (`media_1796032978962_40d37847.jpg`!)
    lapel_crests: List[Part] = []
    vest_surf = Q_vest.reshape(-1, 3)
    for sgn_c, tg_c in ((-1.0, "R"), (1.0, "L")):
        cx_l = sgn_c * (x_acrom_b * 0.78)
        cz_l = SHOULDER - 0.032
        cy_l = -0.132
        mc = (np.abs(vest_surf[:, 0] - cx_l) <= 0.028) & (np.abs(vest_surf[:, 2] - cz_l) <= 0.028) & (vest_surf[:, 1] < -0.02)
        if mc.any():
            cy_l = float(np.percentile(vest_surf[mc, 1], 6))
        n_cr = np.array([sgn_c * 0.26, -0.95, 0.14], dtype=np.float64)
        n_cr /= np.linalg.norm(n_cr)
        sd_cr = np.cross(np.array([0.0, 0.0, 1.0]), n_cr)
        sd_cr /= np.linalg.norm(sd_cr)
        up_cr = np.cross(n_cr, sd_cr)
        p_cr = np.array([cx_l, cy_l, cz_l]) + n_cr * 0.008
        cr_ring = rosette(f"{gid_t}_triskele_ring_{tg_c}", p_cr, n_cr, sd_cr, 0.020, p_coil_gold, n=14, thick=0.0045)
        cr_ring.role = "band"
        cr_ring.no_conform = True
        lapel_crests.append(cr_ring)
        for bi_t in range(3):
            ang_t = bi_t * (2.0 * math.pi / 3.0) + 0.5 * math.pi
            dir_t = sd_cr * math.cos(ang_t) + up_cr * math.sin(ang_t)
            bl_t = tube(
                f"{gid_t}_triskele_{tg_c}_{bi_t}",
                [p_cr + n_cr * 0.002 + dir_t * 0.003, p_cr + n_cr * 0.003 + dir_t * 0.018],
                [0.0055, 0.0022],
                p_coil_gold,
                n=6,
            )
            bl_t.role = "band"
            bl_t.no_conform = True
            lapel_crests.append(bl_t)

    # E. Massive Sculpted Darkened-Bronze Solar-Lotus Gladiator Belt (conformed ONLY against `[ab_wrap]` so zero shoulder-wing flare!)
    belt_b = _proud_belt(gid_t + "_gladiator_belt", WAIST - 0.052, WAIST + 0.054, p_char_bronze, [ab_wrap], clearance=0.018)
    R_pl, C_pl = 9, 13
    Q_pl = np.zeros((R_pl, C_pl, 3), dtype=np.float64)
    belt_b_surf = _dense_surface_pts([belt_b])
    for ri in range(R_pl):
        vr = (ri / float(R_pl - 1) - 0.5) * 2.0
        for cj in range(C_pl):
            uc = (cj / float(C_pl - 1) - 0.5) * 2.0
            dome_w = math.cos(uc * 0.48 * math.pi) ** 0.85
            hh_pl = 0.082 * dome_w + 0.022 * (1.0 - dome_w)
            zq = (WAIST + 0.004) - vr * hh_pl
            xq = uc * 0.098 * (1.0 - 0.12 * vr * vr)
            yf = -0.155
            if belt_b_surf is not None:
                mp = (np.abs(belt_b_surf[:, 0] - xq) <= 0.025) & (np.abs(belt_b_surf[:, 2] - np.clip(zq, WAIST - 0.05, WAIST + 0.05)) <= 0.028) & (belt_b_surf[:, 1] < -0.02)
                if mp.any():
                    yf = float(np.percentile(belt_b_surf[mp, 1], 6))
            Q_pl[ri, cj] = [xq, yf - 0.010 - 0.009 * dome_w * (1.0 - 0.5 * vr * vr), zq]
    plaque = pf.solidify_plate_grid(gid_t + "_lotus_plaque", Q_pl, p_char_bronze, thick=0.0055, rim_lip=0.0022, role="band", no_conform=True)
    plaque._solidified_open_cols = C_pl
    _tag_pbr(plaque, pattern="voth/relief-ancestors", pat_albedo_mix=0.18, metallic=0.88, roughness=0.32)

    # 3D Sculpted 7-Petal Solar-Lotus Relief blooming across the center of the gladiator plaque!
    p_lotus_base = Q_pl[R_pl // 2 + 1, C_pl // 2].copy() + np.array([0.0, -0.006, -0.012])
    lotus_pts: List[Part] = []
    for pi_l in range(7):
        k_off = (pi_l - 3) / 3.0
        ang_l = k_off * 0.36 * math.pi
        len_l = (0.052 - 0.014 * abs(k_off))
        dir_l = np.array([math.sin(ang_l), -0.08, math.cos(ang_l)], dtype=np.float64)
        dir_l /= np.linalg.norm(dir_l)
        pet = tube(
            f"{gid_t}_lotus_petal_{pi_l}",
            [p_lotus_base, p_lotus_base + dir_l * (len_l * 0.55) + np.array([0.0, -0.004, 0.0]), p_lotus_base + dir_l * len_l],
            [0.0055, 0.0095, 0.0022],
            p_coil_gold,
            n=6,
        )
        pet.role = "band"
        pet.no_conform = True
        lotus_pts.append(pet)

    # Vertical/Angled Sacrificial Scroll/Reliquary Cylinder slung snugly on Right Hip (`min X`) of `belt_b`!
    b_pts_flat = belt_b.P.reshape(-1, 3)
    p_belt_r = b_pts_flat[int(np.argmin(b_pts_flat[:, 0]))].copy()
    p_scroll = p_belt_r + np.array([-0.010, -0.008, -0.028], dtype=np.float64)
    scroll_cyl = tube(
        gid_t + "_hip_scroll_R",
        [p_scroll + np.array([0.006, -0.010, 0.044]), p_scroll, p_scroll + np.array([-0.008, 0.010, -0.046])],
        [0.020, 0.021, 0.020],
        p_char_bronze,
        n=12,
    )
    scroll_cyl.role = "band"
    scroll_cyl.no_conform = True

    items.append(_chn_compile(
        gid_t,
        "Brutal Prince's Sharp-Shouldered Obsidian Vest, Scale Tattoos & Sacrificial Belt",
        "torso",
        [pec_scales, back_scales, arm_tats, choker_beads, ab_wrap, vest_pt, lapel_crests, belt_b, plaque, lotus_pts, scroll_cyl],
        open_torso=True,
    ))

    # 3. GLOVES: Asymmetric Left 6-Ring Stacked Bronze Coil-Bracer + Clawed Fingers & Right Cuff + Solar Knuckle Plate
    gid_g = f"chn_{s}_brutal_coil_gauntlets"
    gaunt_parts: List[Part] = []

    # Left Forearm (`X > 0`, viewer's RIGHT): 6 heavy stacked forged antique-gold/bronze coil torus rings!
    for ci_r, f_mid in enumerate((0.55, 0.625, 0.70, 0.775, 0.85, 0.925)):
        coil = sleeve(f"{gid_g}_coil_L_{ci_r}", L, p_coil_gold, f0=f_mid - 0.032, f1=f_mid + 0.032, ease=0.011, flare=0.0, rows=5, n=24)
        # Round each coil cross-section into a plump 3D forged metal torus ring!
        for ri_c in (1, 2, 3):
            ctr_c = coil.P[ri_c].mean(axis=0)
            dv_c = coil.P[ri_c] - ctr_c
            dn_c = np.maximum(np.linalg.norm(dv_c, axis=1, keepdims=True), 1e-6)
            swell = 0.0075 if ri_c == 2 else 0.0045
            coil.P[ri_c] = ctr_c + dv_c * ((dn_c + swell) / dn_c)
        coil.role = "cuff"
        coil.side = "L"
        coil.no_conform = True
        gaunt_parts.append(coil)

    # Right Wrist (`X < 0`, viewer's LEFT): Single heavy forged bronze wrist-cuff ring!
    rcoil = sleeve(f"{gid_g}_cuff_R", R, p_coil_gold, f0=0.88, f1=0.955, ease=0.010, flare=0.0, rows=5, n=24)
    for ri_c in (1, 2, 3):
        ctr_c = rcoil.P[ri_c].mean(axis=0)
        dv_c = rcoil.P[ri_c] - ctr_c
        dn_c = np.maximum(np.linalg.norm(dv_c, axis=1, keepdims=True), 1e-6)
        rcoil.P[ri_c] = ctr_c + dv_c * ((dn_c + (0.0072 if ri_c == 2 else 0.0042)) / dn_c)
    rcoil.role = "cuff"
    rcoil.side = "R"
    rcoil.no_conform = True
    gaunt_parts.append(rcoil)

    # Back-of-Hand Solar-Star Plates on Both Hands + Articulated Claws on Left Hand & Knuckle Spikes on Right Hand!
    for s_full, s_tag in (("Left", "L"), ("Right", "R")):
        jh = J(f"{s_full}Hand")
        jm1 = J(f"{s_full}HandMiddle1")
        ji1 = J(f"{s_full}HandIndex1")
        jp1 = J(f"{s_full}HandPinky1")
        u_fng = (jm1 - jh) / max(float(np.linalg.norm(jm1 - jh)), 1e-6)
        u_acr = (ji1 - jp1) / max(float(np.linalg.norm(ji1 - jp1)), 1e-6)
        n_dors = np.cross(u_fng, u_acr) * (1.0 if s_tag == "L" else -1.0)
        n_dors /= max(float(np.linalg.norm(n_dors)), 1e-6)
        # Ensure dorsal normal points outward away from body (+X on Left, -X on Right in A-pose)
        if (s_tag == "L" and n_dors[0] < 0.0) or (s_tag == "R" and n_dors[0] > 0.0):
            n_dors = -n_dors
        p_dors = jh + (jm1 - jh) * 0.52 + n_dors * 0.019
        d_plate = rosette(f"{gid_g}_dorsal_plate_{s_tag}", p_dors, n_dors, u_fng, 0.028, p_char_bronze, n=14, thick=0.006, rigid_joint=f"{s_full}Hand")
        d_star = rosette(f"{gid_g}_dorsal_star_{s_tag}", p_dors + n_dors * 0.0035, n_dors, u_fng, 0.015, p_coil_gold, n=4, thick=0.005, rigid_joint=f"{s_full}Hand")
        d_plate.no_conform = True
        d_star.no_conform = True
        gaunt_parts.extend([d_plate, d_star])

        if s_tag == "L":
            # Left hand: articulated bronze finger-rings + curved talons on all 5 fingers!
            for fn_nm in ("Thumb", "Index", "Middle", "Ring", "Pinky"):
                j1 = J(f"LeftHand{fn_nm}1")
                j2 = J(f"LeftHand{fn_nm}2")
                j3 = J(f"LeftHand{fn_nm}3")
                uf1 = (j2 - j1) / max(float(np.linalg.norm(j2 - j1)), 1e-6)
                sdf1 = np.cross(uf1, n_dors)
                sdf1 /= max(float(np.linalg.norm(sdf1)), 1e-6)
                fr1 = rosette(f"{gid_g}_fring_L_{fn_nm}", j1 + (j2 - j1) * 0.50, uf1, sdf1, 0.0105, p_coil_gold, n=10, thick=0.005, rigid_joint=f"LeftHand{fn_nm}1")
                fr1.no_conform = True
                uf3 = (j3 - j2) / max(float(np.linalg.norm(j3 - j2)), 1e-6)
                p_tip_base = j3 + uf3 * 0.008
                p_tip_end = j3 + uf3 * 0.032 - n_dors * 0.006
                claw = horn(f"{gid_g}_claw_L_{fn_nm}", [p_tip_base, 0.5 * (p_tip_base + p_tip_end) + n_dors * 0.002, p_tip_end], 0.0075, 0.0014, p_coil_gold, n=8, rows=5, rigid_joint=f"LeftHand{fn_nm}3")
                claw.no_conform = True
                gaunt_parts.extend([fr1, claw])
        else:
            # Right hand: 4 heavy forged bronze knuckle-duster studs across knuckles!
            for fn_nm in ("Index", "Middle", "Ring", "Pinky"):
                jk = J(f"RightHand{fn_nm}1") + n_dors * 0.014
                ks = rosette(f"{gid_g}_knuckle_R_{fn_nm}", jk, n_dors, u_fng, 0.0095, p_coil_gold, n=8, thick=0.006, rigid_joint="RightHand")
                ks.no_conform = True
                gaunt_parts.append(ks)

    ent_g = _chn_compile(gid_g, "Brutal Prince's Stacked Bronze Coil-Bracer & Clawed Knuckle-Gauntlets", "gloves", gaunt_parts)
    ent_g.pop("hide", None)
    ent_g.pop("hide_by", None)
    ent_g["hides"] = 0
    items.append(ent_g)

    # 4. LEGS (`legged=False`): Pelvis Brief + Split Ragged Obsidian Battle-Skirt + Cross-Wrapped Ash-Linen Stole + 9-Lame Armored Tasset-Apron
    gid_l = f"chn_{s}_brutal_lame_tattered_kilt"
    pelvis_brief = torso_tube(gid_l + "_pelvis_brief", WAIST + 0.010, CROTCH + 0.014, 0.013, p_obs_vest, n=40, rows=6)

    # A. Split Jagged Tattered Matte-Obsidian War-Skirt (`closed=False`, cutout jagged hem at `z ~ 0.10 m`)
    R_sk, C_sk = 20, 44
    Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
    z_sk_top = WAIST - 0.012
    z_sk_bot = 0.088
    # Sweep from Right front edge (`-0.78*pi`) around `+Y` back (`0`) to Left front edge (`+0.78*pi`), leaving front open for bandage stole!
    sk_angs = np.linspace(-0.78 * math.pi, 0.78 * math.pi, C_sk)
    ref_sk = torso_tube(gid_l + "_ref", z_sk_top, z_sk_bot, 0.020, p_obs_vest, ease_bottom=0.048, hang_from=WAIST, flare=0.115, n=64, rows=R_sk)
    for ri in range(R_sk):
        vr = ri / float(R_sk - 1)
        for cj, an in enumerate(sk_angs):
            u_a = ((an % (2.0 * math.pi)) / (2.0 * math.pi)) * 64.0
            c0 = int(math.floor(u_a)) % 64
            c1 = (c0 + 1) % 64
            wa = u_a - math.floor(u_a)
            pt_r = (1.0 - wa) * ref_sk.P[ri, c0] + wa * ref_sk.P[ri, c1]
            c2_r = spine_at(max(float(pt_r[2]), CROTCH))[:2]
            dv2 = pt_r[:2] - c2_r
            dn2 = max(float(np.hypot(dv2[0], dv2[1])), 1e-6)
            pleat_b = 0.010 * math.cos(cj * 1.35) * min(1.0, vr / 0.25)
            Q_sk[ri, cj, :2] = c2_r + dv2 * ((dn2 + 0.008 + pleat_b) / dn2)
            Q_sk[ri, cj, 2] = pt_r[2]
    obs_skirt = _tag_pbr(
        Part(gid_l + "_tattered_skirt", Q_sk, False, ["body"] * R_sk, p_obs_vest, role="drape"),
        pattern="_chn/brutal_tattered_obsidian",
        allow_cutout=True,
        alpha_cut=0.45,
        pat_albedo_mix=0.95,
        pat_normal_mix=0.80,
        pat_rep_u=2.0,
        pat_rep_v=1.0,
    )
    obs_skirt.cloth = {"start": 2, "stiff": 0.84, "layer": 1}
    obs_skirt.no_conform = True

    # B. Wide Central Cross-Wrapped Ash-Linen Temple-Bandage Hang (`z = WAIST - 0.032` down to `z = 0.165 m` mid-shin, fringed cutout!)
    R_ln, C_ln = 18, 13
    Q_ln = np.zeros((R_ln, C_ln, 3), dtype=np.float64)
    z_ln_top = WAIST - 0.030
    z_ln_bot = 0.165
    for ri in range(R_ln):
        vr = ri / float(R_ln - 1)
        zq = z_ln_top + (z_ln_bot - z_ln_top) * vr
        hw_ln = 0.096 + 0.016 * vr
        c2_l = spine_at(max(zq, CROTCH))[:2]
        for cj in range(C_ln):
            uc = (cj / float(C_ln - 1) - 0.5) * 2.0
            xq = uc * hw_ln
            ro_l = np.array([xq, -0.32, max(zq, ANKLE + 0.05)], dtype=np.float64)
            hit_l = first_hit(ro_l, np.array([0.0, 1.0, 0.0]), maxd=0.28, bvh=core.BVH_T if zq >= CROTCH else core.BVH)
            y_sk_l = (-0.32 + float(hit_l)) if (hit_l is not None and 0.04 < float(hit_l) < 0.27) else -0.145
            y_hang_l = min(y_sk_l - 0.018, (c2_l[1] - 0.156) - 0.018 * vr)
            Q_ln[ri, cj] = [xq, y_hang_l + 0.008 * (uc * uc), zq]
    linen_hang = _tag_pbr(
        Part(gid_l + "_bandage_hang", Q_ln, False, ["body"] * R_ln, p_linen, role="drape"),
        pattern="_chn/brutal_linen_bandage",
        allow_cutout=True,
        alpha_cut=0.45,
        pat_albedo_mix=0.96,
        pat_normal_mix=0.88,
        pat_rep_u=1.0,
        pat_rep_v=1.0,
        roughness=0.84,
        metallic=0.0,
    )
    linen_hang.cloth = {"start": 2, "stiff": 0.83, "layer": 1}
    linen_hang.no_conform = True

    # C. 9-Lame Articulated Black-Obsidian & Bronze-Tipped Armored Tasset-Apron + Lotus V-Chape + Twin Bone Cords!
    ln_surf = _dense_surface_pts([linen_hang])
    lame_parts: List[Part] = []
    n_lames = 9
    z_lm_top = WAIST - 0.052
    z_lm_bot = KNEE + 0.065
    lame_step = (z_lm_top - z_lm_bot) / float(n_lames)
    for li in range(n_lames):
        z_hi_l = z_lm_top - li * lame_step
        z_lo_l = z_hi_l - lame_step * 1.10  # Slight imbricated overlap!
        hw_lm = 0.064 - 0.0012 * li
        Q_lm = np.zeros((3, 9, 3), dtype=np.float64)
        for ri_l, zl_q in enumerate((z_hi_l, 0.5 * (z_hi_l + z_lo_l), z_lo_l)):
            for cj_l in range(9):
                uc_l = (cj_l / 8.0 - 0.5) * 2.0
                xl_q = uc_l * hw_lm
                yl_f = -0.172
                if ln_surf is not None:
                    ml = (np.abs(ln_surf[:, 0] - xl_q) <= 0.025) & (np.abs(ln_surf[:, 2] - zl_q) <= 0.025)
                    if ml.any():
                        yl_f = float(np.percentile(ln_surf[ml, 1], 6))
                # Step out +24mm proud of `linen_hang` so all 9 black lames stay 100% clear of the bandage wrap!
                Q_lm[ri_l, cj_l] = [xl_q, yl_f - 0.024 - 0.003 * (ri_l / 2.0) + 0.009 * (uc_l * uc_l), zl_q]
        lm_sol = pf.solidify_plate_grid(f"{gid_l}_lame_{li:02d}", Q_lm, p_lame_obs, thick=0.0045, rim_lip=0.0018, role="drape", no_conform=True)
        lm_sol._solidified_open_cols = 9
        _tag_pbr(lm_sol, roughness=0.24, metallic=0.12)
        lame_parts.append(lm_sol)

    # Side bronze rails + terminal V-chape with 3-petal lotus finial welded directly to `Q_lm` / `linen_hang`!
    def _ln_y(xq_s: float, zq_s: float) -> float:
        if ln_surf is not None:
            ms = (np.abs(ln_surf[:, 0] - xq_s) <= 0.028) & (np.abs(ln_surf[:, 2] - zq_s) <= 0.028)
            if ms.any():
                return float(np.percentile(ln_surf[ms, 1], 6))
        return -0.165

    p_vtip = np.array([0.0, _ln_y(0.0, z_lm_bot - 0.032) - 0.022, z_lm_bot - 0.032], dtype=np.float64)
    for sgn_rl, tg_rl in ((-1.0, "R"), (1.0, "L")):
        p_rt = np.array([sgn_rl * 0.065, _ln_y(sgn_rl * 0.065, z_lm_top) - 0.022, z_lm_top], dtype=np.float64)
        p_rb = np.array([sgn_rl * 0.054, _ln_y(sgn_rl * 0.054, z_lm_bot) - 0.022, z_lm_bot], dtype=np.float64)
        rail_pt = tube(f"{gid_l}_apron_rail_{tg_rl}", [p_rt, 0.5 * (p_rt + p_rb), p_rb, p_vtip], [0.0065, 0.0065, 0.0070, 0.0065], p_char_bronze, n=8)
        rail_pt.role = "drape"
        rail_pt.no_conform = True
        lame_parts.append(rail_pt)
        # Pale hanging temple cord outside each rail (`media_1796032978962_40d37847.jpg`!)
        c_top_p = np.array([sgn_rl * 0.076, _ln_y(sgn_rl * 0.076, WAIST - 0.042) - 0.008, WAIST - 0.042], dtype=np.float64)
        c_bot_p = np.array([sgn_rl * 0.080, _ln_y(sgn_rl * 0.080, CROTCH - 0.085) - 0.009, CROTCH - 0.085], dtype=np.float64)
        cord_pt = tube(f"{gid_l}_cord_{tg_rl}", [c_top_p, 0.5 * (c_top_p + c_bot_p) + np.array([0.0, -0.003, 0.0]), c_bot_p], [0.0045, 0.0042, 0.0038], p_bone, n=6)
        cord_pt.role = "drape"
        cord_pt.no_conform = True
        lame_parts.append(cord_pt)

    # Bottom 3-petal lotus finial at tip of the 9-lame apron
    p_fin = p_vtip + np.array([0.0, -0.002, 0.004], dtype=np.float64)
    for fi_l, dx_f in enumerate((-0.016, 0.0, 0.016)):
        fin_p = tube(
            f"{gid_l}_chape_lotus_{fi_l}",
            [p_fin, p_fin + np.array([dx_f, -0.002, 0.026 if fi_l == 1 else 0.020])],
            [0.0045, 0.0020],
            p_coil_gold,
            n=6,
        )
        fin_p.role = "drape"
        fin_p.no_conform = True
        lame_parts.append(fin_p)

    ent_l = _chn_compile(
        gid_l,
        "Brutal Prince's Obsidian-Lame Apron, Cross-Bandage Stole & Ragged War-Skirt",
        "legs",
        [pelvis_brief, obs_skirt, linen_hang, lame_parts],
        legged=False,
    )
    items.append(ent_l)

    # 5. FEET: Dark Ash-Cloth Lower-Shin Bindings (`0` foot skin hidden — bare muscular dark feet & toes!)
    gid_f = f"chn_{s}_brutal_shin_wraps"
    shin_pts: List[Part] = []
    for s_full, s_tag in (("Left", "L"), ("Right", "R")):
        jl, jf = J(f"{s_full}Leg"), J(f"{s_full}Foot")
        sw = limb_tube(
            f"{gid_f}_wrap_{s_tag}", None, None, 0.0085, p_shin, n=24, rows=10,
            ease_end=0.0075, path=[jl + (jf - jl) * 0.56, jl + (jf - jl) * 0.95],
            bvh=core.BVH, rmax=0.095, role="cuff", side=s_tag,
        )
        # Sculpt overlapping bandage ridges along shin wrap
        for ri_w in range(1, sw.P.shape[0] - 1):
            if ri_w % 2 == 1:
                ctr_w = sw.P[ri_w].mean(axis=0)
                dv_w = sw.P[ri_w] - ctr_w
                dn_w = np.maximum(np.linalg.norm(dv_w, axis=1, keepdims=True), 1e-6)
                sw.P[ri_w] = ctr_w + dv_w * ((dn_w + 0.0026) / dn_w)
        _tag_pbr(sw, relief="pleated_hakama", roughness=0.86, metallic=0.0)
        shin_pts.append(sw)
    ent_f = _chn_compile(gid_f, "Brutal Prince's Ash-Cloth Shin Bindings & Bare Feet", "feet", shin_pts)
    ent_f.pop("hide", None)
    ent_f.pop("hide_by", None)
    ent_f["hides"] = 0
    items.append(ent_f)

    # 6. BACK: Dorsal Tattered Matte-Obsidian War-Stole (`< 24 mm` shoulder clearance, cutout jagged edge!)
    gid_b = f"chn_{s}_brutal_back_vest_tattoos"
    back_stole = _dorsal_cape(gid_b, WAIST - 0.08, p_obs_vest, [vest_pt, belt_b])
    _tag_pbr(
        back_stole,
        pattern="_chn/brutal_tattered_obsidian",
        allow_cutout=True,
        alpha_cut=0.45,
        pat_albedo_mix=0.94,
        pat_normal_mix=0.80,
        pat_rep_u=1.0,
        pat_rep_v=1.0,
    )
    items.append(_chn_compile(gid_b, "Brutal Prince's Dorsal Tattered Obsidian War-Mantle", "back", [back_stole]))

    return items


def build_chichani_for_sex(sex: str) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    out.extend(_tier_1_jaguar_cuauhocelotl(sex))
    out.extend(_tier_2_mothwing_aegis_guard(sex))
    out.extend(_tier_3_sunstep_tower_phalanx(sex))
    out.extend(_tier_4_porte_elegant_sipahi(sex))
    out.extend(_tier_5_porte_rect_janissary(sex))
    out.extend(_tier_6_porte_composite_archer(sex))
    out.extend(_tier_7_tzintzun_sun_sovereign(sex))
    out.extend(_tier_8_tzintzun_nephew_decadent(sex))
    out.extend(_tier_9_tzintzun_nephew_brutal(sex))
    return out


# ===========================================================================================================
# 4. PRESERVE 100% OF EXISTING `peoples.json` TIERS + APPEND 6 NEW MARTIAL TIERS BEFORE `tzintzun_sovereign`
# ===========================================================================================================
NEW_CHICHANI_TIERS: List[Tuple[str, float, str, Dict[str, str], Dict[str, str]]] = [
    (
        "voth_jaguar_claw_cuauhocelotl",
        0.025000,
        "Vothic Cuauhocelotl Jaguar-Claw Shock Knight",
        {
            "head": "jaguar_fang_helm",
            "torso": "jaguar_cuauhocelotl_cuirass",
            "gloves": "jaguar_claw_vambraces",
            "legs": "jaguar_pelt_tassets",
            "feet": "jaguar_obsidian_greaves",
            "back": "jaguar_sun_banner_pack",
        },
        {"R": "msh_voth_jaguar_claw_axe", "L": "msh_voth_jaguar_fang_shield"},
    ),
    (
        "voth_mothwing_aegis_guard",
        0.025000,
        "Tzintzun Mothwing-Carapace Royal Spear-Guard",
        {
            "head": "mothwing_crest_casque",
            "torso": "mothwing_aegis_corselet",
            "gloves": "mothwing_gilt_vambraces",
            "legs": "mothwing_damask_breeches",
            "feet": "mothwing_gilt_boots",
            "back": "mothwing_silken_mantle",
        },
        {"R": "tz_spear", "L": "msh_voth_mothwing_aegis"},
    ),
    (
        "voth_sunstep_tower_phalanx",
        0.025000,
        "Sunstep Temple Bronze Lamellar Tower-Phalanx",
        {
            "head": "sunstep_phalanx_helm",
            "torso": "sunstep_lamellar_cuirass",
            "gloves": "sunstep_bronze_gauntlets",
            "legs": "sunstep_stepped_greaves_trews",
            "feet": "sunstep_phalanx_sabatons",
            "back": "sunstep_solar_pylon_pack",
        },
        {"R": "tz_sword", "L": "msh_voth_sunstep_tower_shield"},
    ),
    (
        "voth_porte_elegant_sipahi",
        0.025000,
        "Sublime Porte Blïtrit-and-Gold Sipahi Duelist",
        {
            "head": "porte_sipahi_chichak",
            "torso": "porte_sipahi_kaftan_mail",
            "gloves": "porte_sipahi_bazuband",
            "legs": "porte_sipahi_shalwar",
            "feet": "porte_sipahi_riding_boots",
            "back": "porte_sipahi_velvet_cape",
        },
        {"R": "tz_scimitar", "L": "msh_voth_elegant_buckler"},
    ),
    (
        "voth_porte_rect_janissary",
        0.025000,
        "Palace-Canton Heavy Axe & Rectangular-Pavise Janissary",
        {
            "head": "rect_janissary_bork",
            "torso": "rect_janissary_dolama",
            "gloves": "rect_janissary_bracers",
            "legs": "rect_janissary_potur",
            "feet": "rect_janissary_yemeni_boots",
            "back": "rect_janissary_kit_pack",
        },
        {"R": "tz_axe", "L": "msh_voth_elegant_rectangular_shield"},
    ),
    (
        "voth_porte_composite_archer",
        0.025000,
        "Imperial Kemankeş Solak Composite-Bow Guard",
        {
            "head": "kemankes_solak_cap",
            "torso": "kemankes_archer_kaftan",
            "gloves": "kemankes_zihgir_guards",
            "legs": "kemankes_silk_chalwar",
            "feet": "kemankes_soft_boots",
            "back": "kemankes_tirkes_quiver",
        },
        {"L": "msh_voth_elegant_composite_bow"},
    ),
]


def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_data if p["id"] == "chichani"))

    new_share_total = sum(Decimal(f"{w:.6f}") for _, w, _, _, _ in NEW_CHICHANI_TIERS)  # 0.150000
    remain_scale = Decimal("1.000000") - new_share_total                                  # 0.850000

    pos_tiers: List[List[Any]] = []
    zero_tiers: List[List[Any]] = []
    for tid, w in base_entry["tiers"]:
        if float(w) > 0.0:
            scaled = (Decimal(str(w)) * remain_scale).quantize(Decimal("0.000001"))
            pos_tiers.append([tid, float(scaled)])
        else:
            zero_tiers.append([tid, 0.0])

    for tid, w, lbl, slots_stem, hold_dict in NEW_CHICHANI_TIERS:
        pos_tiers.append([tid, round(float(w), 6)])
        base_entry.setdefault("tier_labels", {})[tid] = lbl
        for sex_key, s_ch in (("male", "m"), ("female", "f")):
            outf: Dict[str, Any] = {sl: f"chn_{s_ch}_{stem}" for sl, stem in slots_stem.items()}
            outf["hold"] = dict(hold_dict)
            outf["godot_native"] = True
            base_entry["outfits"][sex_key][tid] = outf

    # Upgrade hero tier `tzintzun_sovereign` (`0.0` crowd share) to the measured Godot-native v2 Sun Sovereign panoply!
    base_entry.setdefault("tier_labels", {})["tzintzun_sovereign"] = "Tzintzun · Undying Sun Sovereign of Voth"
    base_entry["tier_labels"]["tzintzun_nephew_decadent"] = "Tlacaelel · Tzintzun's Decadent Temple-Prince Nephew"
    base_entry["tier_labels"]["tzintzun_nephew_brutal"] = "Xolotl · Tzintzun's Brutal Pit-Prince Nephew"

    existing_zero_ids = {t[0] for t in zero_tiers}
    for hero_tid in ("tzintzun_nephew_decadent", "tzintzun_nephew_brutal"):
        if hero_tid not in existing_zero_ids:
            zero_tiers.append([hero_tid, 0.0])

    for sex_key, s_ch in (("male", "m"), ("female", "f")):
        base_entry["outfits"][sex_key]["tzintzun_sovereign"] = {
            "head": f"chn_{s_ch}_tzintzun_sovereign_mask",
            "torso": f"chn_{s_ch}_tzintzun_sovereign_regalia",
            "gloves": f"chn_{s_ch}_tzintzun_sovereign_gauntlets",
            "legs": f"chn_{s_ch}_tzintzun_sovereign_shalwar",
            "feet": f"chn_{s_ch}_tzintzun_sovereign_boots",
            "back": f"chn_{s_ch}_tzintzun_sovereign_cloak",
            "hair": "hair_meso_11_tzintzun_ringed_ponytail",
            "hair_colors": ["#141218"],
            "beard": None,
            "type": "important_npc",
            "region": "temple_core",
            "godot_native": True,
            "hold": {"R": "tz_scepter", "L": "tz_shield"},
        }
        base_entry["outfits"][sex_key]["tzintzun_nephew_decadent"] = {
            "head": f"chn_{s_ch}_decadent_stripes_tattoo",
            "torso": f"chn_{s_ch}_decadent_asymmetric_stole",
            "gloves": f"chn_{s_ch}_decadent_bare_rings",
            "legs": f"chn_{s_ch}_decadent_hieroglyph_skirt",
            "feet": f"chn_{s_ch}_decadent_temple_sandals",
            "back": f"chn_{s_ch}_decadent_silk_train",
            "skin": ["#7c838f"],
            "eye_colors": ["#e6dec8"],
            "hair": None,
            "beard": None,
            "morph": {
                "muscle": 0.68,
                "weight": -0.14,
                "cheek-bones-decr-incr": 0.72,
                "cheek-volume-decr-incr": -0.58,
                "chin-width-decr-incr": 0.48,
                "chin-prominent-decr-incr": 0.40,
            },
            "type": "important_npc",
            "region": "temple_core",
            "godot_native": True,
            "hold": {"R": "msh_voth_elegant_kilij"},
        }
        base_entry["outfits"][sex_key]["tzintzun_nephew_brutal"] = {
            "head": f"chn_{s_ch}_brutal_scar_tattoos",
            "torso": f"chn_{s_ch}_brutal_obsidian_vest",
            "gloves": f"chn_{s_ch}_brutal_coil_gauntlets",
            "legs": f"chn_{s_ch}_brutal_lame_tattered_kilt",
            "feet": f"chn_{s_ch}_brutal_shin_wraps",
            "back": f"chn_{s_ch}_brutal_back_vest_tattoos",
            "skin": ["#353847"],
            "eye_colors": ["#d9a648"],
            "hair": None,
            "beard": None,
            "morph": {
                "muscle": 0.92,
                "weight": 0.35,
                "chin-width-decr-incr": 0.62,
                "eyebrows-angle-down-up": -0.55,
                "measure-neck-circ-decr-incr": 0.50,
            },
            "type": "important_npc",
            "region": "temple_core",
            "godot_native": True,
            "hold": {"R": "msh_voth_jaguar_claw_axe"},
        }

    # Enforce exact 1.000000 positive crowd share sum & 0.0-share heroes strictly LAST
    dec_sum = sum(Decimal(f"{w:.6f}") for _, w in pos_tiers)
    if dec_sum != Decimal("1.000000"):
        diff = Decimal("1.000000") - dec_sum
        pos_tiers[0][1] = float(Decimal(f"{pos_tiers[0][1]:.6f}") + diff)

    base_entry["tiers"] = pos_tiers + zero_tiers
    base_entry["godot_native"] = True
    return base_entry


def main() -> None:
    t0 = time.perf_counter()
    with chichani_motif_scope():
        print("[chichani_native] Compiling 54 mpfb_male Chichani garments (6 martial tiers + Tzintzun + Decadent & Brutal Nephews)...")
        set_body("mpfb_male")
        male_items = build_chichani_for_sex("m")

        print("[chichani_native] Compiling 54 mpfb_female Chichani garments (6 martial tiers + Tzintzun + Decadent & Brutal Nephews)...")
        set_body("mpfb_female")
        female_items = build_chichani_for_sex("f")

    people_entry = _build_people_entry()
    props_map = {
        p["id"]: p
        for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    }

    # Strict invariants verification
    assert len(male_items) == 54 and len(female_items) == 54, f"Expected 54M+54F, got {len(male_items)}M+{len(female_items)}F!"
    tiers = people_entry["tiers"]
    assert len(tiers) == 24, f"Expected 24 tiers (16 base + 6 martial + 2 nephews), got {len(tiers)}!"
    seen_zero = False
    pos_dec_sum = Decimal("0.000000")
    for tid, w in tiers:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive-share tier {tid} placed AFTER a 0.0-share tier!"
            pos_dec_sum += Decimal(f"{w:.6f}")
    assert pos_dec_sum == Decimal("1.000000"), f"Positive shares sum to {pos_dec_sum} != 1.000000!"
    hero_tids = ["tzintzun_sovereign", "tzintzun_nephew_decadent", "tzintzun_nephew_brutal"]
    assert [t[0] for t in tiers[-3:]] == hero_tids and all(t[1] == 0.0 for t in tiers[-3:]), (
        f"3 0.0-share heroes must sit strictly LAST, got {tiers[-3:]}!"
    )

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    check_tids = [tid for tid, _, _, _, _ in NEW_CHICHANI_TIERS] + hero_tids
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid in check_tids:
            outf = people_entry["outfits"][sex_key][tid]
            assert outf.get("godot_native") is True
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf[sl]
                assert gid in id_map and id_map[gid] == sl, f"Slot mismatch {sex_key}.{tid}.{sl}: {gid}"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in props_map, f"Unknown prop {pid} in {sex_key}.{tid}"
                assert props_map[pid]["hand"] == hk, f"Hand mismatch on {pid}: expected {props_map[pid]['hand']}, got {hk}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="chichani",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
