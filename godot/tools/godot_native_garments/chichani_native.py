#!/usr/bin/env python3
"""Godot-Native Chichani (*Kingdom of Voth*) Full 1K PBR v2 Wardrobe & Heroes Builder (`chichani_native.py`).

Compiles 100% of `chichani`'s 32 M+F / Sovereign / Hero / PC tiers (`32 x 6 x 2 = 384` bespoke 1K PBR + `UV2`
beveled pieces, prefix `chn_{m,f}_*`, zero legacy v1 piece IDs remaining!):
  - Equal Tri-Pillar Aesthetic (1/3 Mesoamerican + 1/3 Classical Ottoman + 1/3 Non-Chitin Morrowind Dunmer)
  - HARD ANTI-REDORAN RULE (0% Chitin): Smooth architectural calcined bone-paste & molded ash-resin plates
    (`roughness ~0.42`, `metallic 0.0`, `#d2bd96` / `#bfa67a`) with beveled `UV2` edges & incised Vothic frets
  - Gold Scarcity Law: 24k solar gold (`#edb948`) reserved strictly for `tzintzun_sovereign` + twin nephews,
    `voth_palace_pasha`, `sun_high_priest`, `temple_ordinator`, `hero_high_hierophant_of_shim`, and
    `hero_grand_ordinator_malakor`
  - Redrawn 33-letter Vothic & 28-letter Shumari calligraphic borders/seals (`godot/tools/_vothic_script_svg.py`)

Writes isolated manifest `godot/tools/godot_native_garments/out/chichani_manifest.json` + `chn_*` `.glb` / `.gshapes.bin`.
Zero files touched in `core/charactermodels/`.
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
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageOps
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import glbio  # noqa: E402
import compiler as _compiler  # noqa: E402
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from _vothic_script_svg import draw_shumari_line_pil, draw_vothic_line_pil  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape, pauldron  # noqa: E402
from garments.types.armor import hinged_tassets  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, skirt, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crest, horn, brim, conical_hat, tower_hat, turban, hood, fan  # noqa: E402
from garments.types.accoutrements import blob, tube as _acc_tube, rosette, button_row, tassel  # noqa: E402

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
# 1. CHICHANI PALETTE, ANTI-CHITIN & GOLD SCARCITY SUMPTUARY LAWS, AND VIRTUAL CALLIGRAPHIC PBR SHEETS
# ===========================================================================================================
GOLD_WHITELIST_TIERS = frozenset({
    "tzintzun_sovereign",
    "tzintzun_nephew_decadent",
    "tzintzun_nephew_brutal",
    "voth_palace_pasha",
    "sun_high_priest",
    "temple_ordinator",
    "hero_high_hierophant_of_shim",
    "hero_grand_ordinator_malakor",
})

FORBIDDEN_CHITIN_SUBSTRINGS = (
    "chitin",
    "carapace",
    "bonemold",
    "salamander_scute",
    "crab_",
)

FORBIDDEN_NONROYAL_GOLD_TOKENS = frozenset({
    "chn_solar_gold",
    "chn_tzin_saffron",
    "metal.gold",
})

CHN_PALETTE_HEX = {
    # Core Voth Sumptuary Dyes & Everyday Metals/Minerals
    "chn_imperial_purple": "#4d1968",   # Saturated Vothic Blïtrit blood-reed purple
    "chn_murex_purple":    "#61245b",   # Almua & Temora murex bay-purple (V1)
    "chn_deep_plum":       "#38173d",   # Soot-faded heartland plum & lacquer shadow
    "chn_lavender_silk":   "#78536e",   # Kemankeş lavender-plum shot silk
    "chn_ash_white":       "#eae3d7",   # Vothic ash-white diamond blazon & crisp Sunboll cotton
    "chn_ichca_ecru":      "#cfc2a8",   # Brine-hardened quilted Sunboll cotton ecru
    "chn_bonepaste_light": "#d2bd96",   # Architectural calcined bone-paste ivory-ochre (0% chitin!)
    "chn_bonepaste_warm":  "#bfa67a",   # Molded ash-resin & ochre bone-paste plate
    "chn_amber_resin":     "#b8843b",   # Mothwing amber-glazed molded ash-resin (0% chitin!)
    "chn_ebon_resin":      "#222127",   # Matte ebony caldera ash-resin
    "chn_ash_gold":        "#b58842",   # Burnished Vothic brass & antique filigree (non-gold everyday!)
    "chn_sunstep_bronze":  "#8c692e",   # Forged temple & martial tin-bronze
    "chn_silver_bronze":   "#a8a396",   # Almua arsenal silvered tin-bronze / paktong
    "chn_skarn_iron":      "#2e3138",   # Blackened mainland skarn-iron
    "chn_obsidian":        "#202125",   # Flaked volcanic obsidian & smoked lens
    "chn_char_wood":       "#2b1b0c",   # Charred zapote & cedar hardwood
    "chn_jaguar_ochre":    "#c98b2e",   # Spotted tawny jaguar pelt ochre
    "chn_jaguar_umber":    "#593916",   # Jaguar rosette & dark hide trim
    "chn_moth_plum":       "#472526",   # Mothwing dark plum-umber margin
    "chn_porphyry_red":    "#821922",   # Janissary & Temple porphyry-crimson
    "chn_jade_inlay":      "#256b4d",   # Carved greenstone / Ordinator emerald-verdigris
    "chn_quetzal_green":   "#1c7a58",   # Heartland quetzal & lake plume green
    "chn_reed_olive":      "#5e643e",   # Lake of Shim & Azoth marsh-reed olive
    "chn_totora_reed":     "#b8a16b",   # Plaited Shim chinampa lake-reed
    "chn_almua_indigo":    "#18294d",   # Sea-waxed Almua & bireme naval indigo
    "chn_clove_russet":    "#6e3020",   # Temora clove-bark & cacao russet
    "chn_spice_cinnamon":  "#b86b28",   # Temora warm cinnamon-mace brocade
    "chn_ash_ochre":       "#946c42",   # Zey'danin & silt-strider volcanic-ash ochre
    "chn_ash_wool":        "#6b6866",   # Weathered caldera ash-grey wool
    "chn_penitent_grey":   "#545250",   # Temple Canton ash-smeared Grey Penitent burlap
    "chn_shumari_lapis":   "#1f4278",   # Conquered Driyan/Shumari lapis-cobalt tiraz
    "chn_amber_lens":      "#c97a1e",   # Caldera scout amber volcanic slit-lens
    # Strictly Restricted 24k Royal / Hierophant / Ordinator Solar Gold (`GOLD_WHITELIST_TIERS` ONLY!)
    "chn_solar_gold":      "#edb948",   # Gleaming 24k solar gold bullion
    "chn_tzin_saffron":    "#f2b938",   # Radiant Sun-Sovereign 24k solar gold
    "chn_tzin_velvet":     "#121216",   # Tzintzun jet-black cut-velvet sovereign cloak & cowl
    "chn_tzin_purple":     "#3d1459",   # Deep Blïtrit royal purple sunburst ground
    "chn_tzin_vermilion":  "#b82b1d",   # Fiery Chichani cochineal-vermilion sunburst ground
    "chn_tzin_crimson_dk": "#631214",   # Dark crimson-maroon kilim shadow
    "chn_tzin_emerald":    "#194d36",   # Shim temple emerald-jade sash weave
    # Tzintzun's Twin Nephews (Decadent Temple-Prince & Brutal Pit-Prince)
    "chn_dec_indigo":      "#1c2648",
    "chn_dec_indigo_dk":   "#121830",
    "chn_dec_woad":        "#24305e",
    "chn_dec_chalk":       "#e4e6ee",
    "chn_dec_turq":        "#296b82",
    "chn_dec_ant_gold":    "#c99e48",
    "chn_dec_plum_rib":    "#481b5c",
    "chn_bru_obsidian":    "#131418",
    "chn_bru_char_bronze": "#4a4235",
    "chn_bru_coil_gold":   "#b59b5c",
    "chn_bru_silver_tat":  "#ccc4ac",
    "chn_bru_scale_gold":  "#cbb06a",
    "chn_bru_ash_linen":   "#787c85",
    "chn_bru_ash_dark":    "#3b3e46",
    "chn_bru_cord_bone":   "#cbbba0",
}

# ZERO chitin folders (`dunmer-chitin-bonemold` is banned!)
CHN_PATTERNS = {
    "chn_damask_purple":    "voth/damask-purple-gold",
    "chn_blitrit_brocade":  "voth/blitrit-diamond-brocade",
    "chn_filigree_purple":  "voth/filigree-purple",
    "chn_filigree_crimson": "voth/filigree-crimson",
    "chn_banner_solar":     "voth/banner-solar",
    "chn_banner_ordinator": "voth/banner-ordinator",
    "chn_banner_lavender":  "voth/banner-glyph-lavender",
    "chn_banner_blue":      "voth/banner-glyph-blue",
    "chn_banner_rust":      "voth/banner-glyph-rust",
    "chn_inlay_jade_gold":  "voth/inlay-jade-gold",
    "chn_inlay_ivory":      "voth/inlay",
    "chn_inlay_carved":     "voth/column-carved-inlaid",
    "chn_dres_reed":        "voth/dres-plantation-reed",
    "chn_tapestry_tzin":    "voth/tapestry-tzintzun",
    "chn_emerald_frieze":   "voth/ordinator-emerald-frieze",
    "chn_kilim_star":       "voth/kilim-star",
    "chn_kilim_tri":        "voth/kilim-tri",
    "chn_relief_ancestors": "voth/relief-ancestors",
    "chn_tapestry_temple":  "voth/tapestry-temple",
    "chn_shumari_tiraz":    "shumari/sumaru-kattu-tiraz",
    "chn_shumari_frieze":   "shumari/kattu-frieze",
}
_CHN_MOTIF_CACHE: Dict[str, np.ndarray] = {}
_CHN_CUSTOM_MOTIFS = {
    "chn_jaguar_rosette",
    "chn_tzin_sunburst_purple",
    "chn_tzin_sunburst_crimson",
    "chn_tzin_cloak_hem",
    "chn_ash_resin_frets",
    "chn_xicalcoliuhqui_step",
    "chn_kaunakes_tufts",
}

_CURRENT_TIER_ID: str = ""


@contextmanager
def tier_sumptuary_scope(tid: str):
    global _CURRENT_TIER_ID
    prev = _CURRENT_TIER_ID
    _CURRENT_TIER_ID = tid
    try:
        yield
    finally:
        _CURRENT_TIER_ID = prev


def _assert_sumptuary_and_anti_chitin(tid: str, gid: str, parts: Sequence[Any]) -> None:
    """Hard build-time guardrail enforcing 0% Chitin AND Mainland Gold Scarcity Law."""
    allow_gold = tid in GOLD_WHITELIST_TIERS

    def _scan(val: Any) -> None:
        if isinstance(val, str):
            low = val.lower()
            for bad_c in FORBIDDEN_CHITIN_SUBSTRINGS:
                if bad_c in low:
                    raise AssertionError(f"[ANTI-REDORAN CHITIN VIOLATION] {tid}.{gid} references '{val}'!")
            if not allow_gold:
                base_tok = val.split(":")[0].strip()
                if base_tok in FORBIDDEN_NONROYAL_GOLD_TOKENS:
                    raise AssertionError(f"[GOLD SCARCITY VIOLATION] Non-whitelisted tier {tid}.{gid} uses '{val}'!")
        elif isinstance(val, dict):
            for v in val.values():
                _scan(v)
        elif isinstance(val, (list, tuple)):
            for v in val:
                _scan(v)

    for pt in _flat(parts):
        _scan(getattr(pt, "paint", None))
        _scan(getattr(pt, "pbr", None))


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
            raise FileNotFoundError(f"Missing Voth/Shumari pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _load_chn_src(pat_key: str) -> np.ndarray:
    if pat_key not in _CHN_MOTIF_CACHE:
        rel = CHN_PATTERNS[pat_key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _CHN_MOTIF_CACHE[pat_key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    return _CHN_MOTIF_CACHE[pat_key]


def _sample_chn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    H, W = max(int(h), 1), max(int(w), 1)
    if key == "chn_jaguar_rosette":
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
        inner = rr < 0.54
        ring = (rr >= 0.44) & (rr <= 0.68) & (np.cos(th * 4.0 + row * 1.1) > -0.45)
        fleck = rr < 0.16
        img[inner] = 0.72 * np.asarray(bg) + 0.28 * np.asarray(fg)
        img[ring | fleck] = fg
        return np.clip(img, 0.0, 1.0)

    if key == "chn_ash_resin_frets":
        # Smooth architectural calcined bone-paste / molded ash-resin masonry courses with incised Vothic diamond frets (0% chitin!)
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        ny = max(3.0, round(4.5 / max(aspect, 0.45)))
        nx = max(2.0, round(3.5 * max(aspect, 0.45)))
        gv = (v * ny) % 1.0
        row = np.floor(v * ny).astype(int)
        gu = ((u * nx + 0.5 * (row % 2)) % 1.0 - 0.5) * 2.0
        joint = (gv < 0.07) | (gv > 0.93) | (np.abs(gu) > 0.91)
        inlay_frame = ((gv >= 0.14) & (gv < 0.20)) | ((gv > 0.80) & (gv <= 0.86)) | (
            (np.abs(gu) > 0.77) & (np.abs(gu) <= 0.84) & (gv >= 0.14) & (gv <= 0.86)
        )
        d_ctr = np.abs(gu) + np.abs((gv - 0.5) * 2.0)
        diam = (d_ctr > 0.24) & (d_ctr < 0.38)
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        img[(gv >= 0.07) & (gv < 0.13)] = np.clip(np.asarray(bg) * 1.10, 0.0, 1.0)
        img[joint] = np.asarray(bg) * 0.56
        img[inlay_frame | diam] = fg
        return np.clip(img, 0.0, 1.0)

    if key == "chn_xicalcoliuhqui_step":
        # Mesoamerican stepped xicalcoliuhqui spiral fret fused with Voth kilim weave
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        nx = max(2.0, round(4.2 * max(aspect, 0.45)))
        gu = (u * nx) % 1.0
        step_v = np.floor(gu * 6.0) / 6.0
        band_m = (np.abs(v - (0.18 + 0.64 * step_v)) < 0.13) | (
            (gu > 0.52) & (gu < 0.86) & (v > 0.24) & (v < 0.62) & ((np.abs(gu - 0.70) > 0.08) | (np.abs(v - 0.43) > 0.08))
        )
        selv = (v < 0.09) | (v > 0.91)
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        img[band_m | selv] = fg
        return np.clip(img, 0.0, 1.0)

    if key == "chn_kaunakes_tufts":
        # Conquered Shumari kaunakes tiered pleated wool-tuft hem (`driyan_*`)
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        nx = max(5.0, round(9.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v * ny) % 1.0
        tuft = (np.abs(gu) < (0.76 - 0.34 * gv)) & (gv > 0.12)
        ridge = np.abs(gu) < 0.10
        top_bar = gv <= 0.12
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = np.asarray(bg) * 0.72
        img[tuft] = bg
        img[tuft & ridge] = np.clip(np.asarray(bg) * 1.12, 0.0, 1.0)
        img[top_bar] = fg
        return np.clip(img, 0.0, 1.0)

    if key in ("chn_tzin_sunburst_purple", "chn_tzin_sunburst_crimson"):
        is_purp = key == "chn_tzin_sunburst_purple"
        base_pat = _load_chn_src("chn_banner_solar" if is_purp else "chn_kilim_star")
        sh, sw = base_pat.shape[:2]
        yy_i = ((np.linspace(0.0, 2.0, H, endpoint=False) % 1.0) * sh).astype(int) % sh
        xx_i = ((np.linspace(0.0, 2.0, W, endpoint=False) % 1.0) * sw).astype(int) % sw
        weave = base_pat[np.ix_(yy_i, xx_i)].astype(np.float64)
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        nx = 2.0 if aspect >= 1.15 else 1.0
        ny = 1.0 if aspect >= 0.75 else 2.0
        gu = ((u * nx + 0.5) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        rr = np.hypot(gu, gv)
        th = np.arctan2(gv, gu)
        c_gold = np.array([0.84, 0.49, 0.09], dtype=np.float64)
        c_dark = np.array([0.020, 0.015, 0.028], dtype=np.float64)
        c_bg = np.array([0.058, 0.008, 0.115] if is_purp else [0.380, 0.022, 0.016], dtype=np.float64)
        c_mid = np.array([0.135, 0.022, 0.220] if is_purp else [0.680, 0.085, 0.025], dtype=np.float64)
        img = 0.42 * weave + 0.58 * c_bg[None, None, :]
        step_d = np.floor(np.abs(gu) * 8.0) + np.floor(np.abs(gv) * 8.0)
        fret_band = ((step_d == 8.0) | (step_d == 10.0)) & (rr > 0.62)
        fret_fill = (step_d >= 9.0) & (rr > 0.66)
        img[fret_fill] = 0.55 * img[fret_fill] + 0.45 * c_mid
        img[fret_band] = c_gold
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
        disc_ring = (rr >= 0.18) & (rr < 0.25)
        disc_core = rr < 0.18
        crescent = (np.hypot(gu - 0.045, gv) < 0.13) & disc_core
        img[disc_ring] = c_gold
        img[disc_core] = c_dark if is_purp else c_mid
        img[crescent] = c_mid if is_purp else c_gold
        return np.clip(img, 0.0, 1.0)

    if key == "chn_tzin_cloak_hem":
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


def _hex_to_rgb8(hx: str) -> Tuple[int, int, int]:
    h = hx.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def _make_script_virtual_sheet(
    bg_hex: str,
    ink_hex: str,
    mark_hex: str,
    lines: Sequence[Tuple[str, str, Tuple[float, float, float, float]]],
    base_pat_rel: Optional[str] = None,
    base_mix: float = 0.28,
    rough_bg: float = 0.72,
    rough_ink: float = 0.34,
    mirror_u: bool = False,
) -> Dict[str, Any]:
    """Render redrawn-33 Vothic (`'v'`) and/or 28-letter Shumari (`'s'`) calligraphic bands onto a 512x512 PBR sheet.
    Sets `mirror_u=True` for clockwise closed tubes (`torso_tube`/`limb_tube`/`skirt`) so front/back text is NEVER mirrored!"""
    S = 512
    im = Image.new("RGB", (S, S), _hex_to_rgb8(bg_hex))
    hm = Image.new("L", (S, S), 118)
    draw = ImageDraw.Draw(im)
    h_draw = ImageDraw.Draw(hm)
    ink_rgb = _hex_to_rgb8(ink_hex)
    mrk_rgb = _hex_to_rgb8(mark_hex)

    # Decorative top/bottom rule borders around each script register
    for script_kind, txt, box in lines:
        x0, y0, x1, y1 = box
        draw.line([(x0, max(1, y0 - 4)), (x1, max(1, y0 - 4))], fill=mrk_rgb, width=3)
        draw.line([(x0, min(S - 2, y1 + 4)), (x1, min(S - 2, y1 + 4))], fill=mrk_rgb, width=3)
        h_draw.line([(x0, max(1, y0 - 4)), (x1, max(1, y0 - 4))], fill=208, width=3)
        h_draw.line([(x0, min(S - 2, y1 + 4)), (x1, min(S - 2, y1 + 4))], fill=208, width=3)
        if script_kind == "s":
            draw_shumari_line_pil(draw, h_draw, txt, box, blade_rgb=ink_rgb, thorn_rgb=mrk_rgb, h_val=232)
        else:
            draw_vothic_line_pil(draw, h_draw, txt, box, ink_rgb=ink_rgb, mark_rgb=mrk_rgb, h_val=236)

    if mirror_u:
        im = ImageOps.mirror(im)
        hm = ImageOps.mirror(hm)

    alb_srgb = np.asarray(im, dtype=np.float32) / 255.0
    alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)
    h_np = np.asarray(hm, dtype=np.float32) / 255.0
    ink_mask = (h_np > 0.60).astype(np.float32)

    if base_pat_rel is not None:
        bp = _compiler.load_pattern_pbr(base_pat_rel, size=S)
        if bp is not None:
            w_pat = base_mix * (1.0 - 0.85 * ink_mask)[..., None]
            alb_lin = np.clip((1.0 - w_pat) * alb_lin + w_pat * bp["albedo_lin"], 0.0, 1.0).astype(np.float32)
            nrm = _compiler._blend_rnm(_compiler._sobel_height_to_normal(h_np, 3.2), bp["normal_xyz"], 0.45).astype(np.float32)
        else:
            nrm = _compiler._sobel_height_to_normal(h_np, 3.2).astype(np.float32)
    else:
        nrm = _compiler._sobel_height_to_normal(h_np, 3.2).astype(np.float32)

    rgh = (rough_bg * (1.0 - ink_mask) + rough_ink * ink_mask).astype(np.float32)
    return {"albedo_lin": alb_lin, "normal_xyz": nrm, "roughness": rgh, "alpha": None}


def _build_chichani_virtual_patterns() -> Dict[str, Dict[str, Any]]:
    """Build virtual 512x512 PBR & RGBA cutout sheets:
      - Smooth calcined bone-paste & molded ash-resin architectural plate reliefs (0% chitin!)
      - Redrawn-33 Vothic & 28-letter Shumari calligraphic hem/seal/prayer/stole sheets (UV-unmirrored!)
      - Decadent & Brutal Nephew cranial/facial/chest/arm tattoos, cloisonné Usekh collar & tattered obsidian
    """
    S = 512
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    u = (xx + 0.5) / S
    v = (yy + 0.5) / S
    du = np.abs(u - 0.50)

    pat_jade = _compiler.load_pattern_pbr("voth/inlay-jade-gold", size=S)
    pat_inlay = _compiler.load_pattern_pbr("voth/inlay", size=S)
    pat_rel = _compiler.load_pattern_pbr("voth/relief-ancestors", size=S)
    pat_broc = _compiler.load_pattern_pbr("voth/blitrit-diamond-brocade", size=S)
    flat_nrm = np.dstack([np.zeros((S, S), np.float32), np.zeros((S, S), np.float32), np.ones((S, S), np.float32)])

    # A. Smooth Architectural Calcined Bone-Paste & Molded Ash-Resin Plate Sheet (`roughness=0.42`, `metallic=0.0`, 0% chitin!)
    bp_hi = np.asarray(srgb_hex_to_lin("#d2bd96"), dtype=np.float32)
    bp_lo = np.asarray(srgb_hex_to_lin("#9c845d"), dtype=np.float32)
    bp_inlay = np.asarray(srgb_hex_to_lin("#b58842"), dtype=np.float32)
    gv_bp = (v * 5.0) % 1.0
    row_bp = np.floor(v * 5.0).astype(np.int32)
    gu_bp = ((u * 4.0 + 0.5 * (row_bp % 2)) % 1.0 - 0.5) * 2.0
    bevel_seam = (gv_bp < 0.065) | (gv_bp > 0.935) | (np.abs(gu_bp) > 0.92)
    fret_groove = ((gv_bp >= 0.15) & (gv_bp <= 0.20)) | ((gv_bp >= 0.80) & (gv_bp <= 0.85)) | (
        (np.abs(gu_bp) >= 0.78) & (np.abs(gu_bp) <= 0.84) & (gv_bp >= 0.15) & (gv_bp <= 0.85)
    )
    diam_bp = np.abs(gu_bp) + np.abs((gv_bp - 0.5) * 2.0)
    diam_inc = (diam_bp >= 0.24) & (diam_bp <= 0.34)
    h_bp = np.full((S, S), 0.74, dtype=np.float32)
    h_bp[bevel_seam] = 0.22
    h_bp[fret_groove | diam_inc] = 0.48
    alb_bp = np.broadcast_to(bp_hi, (S, S, 3)).copy()
    alb_bp[bevel_seam] = bp_lo * 0.76
    alb_bp[fret_groove | diam_inc] = bp_inlay
    if pat_inlay is not None:
        in_l = pat_inlay["albedo_lin"].mean(axis=-1, keepdims=True)
        alb_bp = np.clip(alb_bp * (0.88 + 0.24 * in_l), 0.0, 1.0).astype(np.float32)
        nrm_bp = _compiler._blend_rnm(_compiler._sobel_height_to_normal(h_bp, 3.0), pat_inlay["normal_xyz"], 0.30).astype(np.float32)
    else:
        nrm_bp = _compiler._sobel_height_to_normal(h_bp, 3.0).astype(np.float32)
    rgh_bp = np.where(bevel_seam, 0.54, np.where(fret_groove | diam_inc, 0.34, 0.42)).astype(np.float32)
    virt_bonepaste = {"albedo_lin": alb_bp, "normal_xyz": nrm_bp, "roughness": rgh_bp, "alpha": None}

    # B. Vothic & Bilingual Shumari Calligraphic Virtual Sheets (`_vothic_script_svg.py`)
    virt_vothic_royal_tube = _make_script_virtual_sheet(
        bg_hex="#3d1459", ink_hex="#eae3d7", mark_hex="#edb948",
        lines=[
            ("v", "tzintzuntzan . tzun dhelv", (16, 48, 496, 136)),
            ("v", "voth . shim . tzintzun", (16, 368, 496, 468)),
        ],
        base_pat_rel="voth/damask-purple-gold", base_mix=0.32, rough_bg=0.40, rough_ink=0.25, mirror_u=True,
    )
    virt_vothic_citizen_tube = _make_script_virtual_sheet(
        bg_hex="#4d1968", ink_hex="#eae3d7", mark_hex="#b58842",
        lines=[
            ("v", "voth . shim . almua", (18, 376, 494, 470)),
        ],
        base_pat_rel="voth/blitrit-diamond-brocade", base_mix=0.38, rough_bg=0.72, rough_ink=0.38, mirror_u=True,
    )
    virt_vothic_dhelv_prayer = _make_script_virtual_sheet(
        bg_hex="#cfc2a8", ink_hex="#38173d", mark_hex="#821922",
        lines=[
            ("v", "dhelv tzun . shim", (16, 56, 496, 152)),
            ("v", "voth . dhelv . tzun", (16, 210, 496, 306)),
            ("v", "shim . blïtrit . dhelv", (16, 364, 496, 460)),
        ],
        base_pat_rel="voth/inlay", base_mix=0.20, rough_bg=0.80, rough_ink=0.58, mirror_u=True,
    )
    virt_ordinator_stole_open = _make_script_virtual_sheet(
        bg_hex="#194d36", ink_hex="#eae3d7", mark_hex="#edb948",
        lines=[
            ("v", "dhelv . tzun", (24, 48, 488, 150)),
            ("v", "voth . shim", (24, 206, 488, 308)),
            ("v", "malakor . tzun", (24, 364, 488, 466)),
        ],
        base_pat_rel="voth/ordinator-emerald-frieze", base_mix=0.34, rough_bg=0.42, rough_ink=0.24, mirror_u=False,
    )
    virt_driyan_bilingual_open = _make_script_virtual_sheet(
        bg_hex="#cfc2a8", ink_hex="#1f4278", mark_hex="#8c692e",
        lines=[
            ("v", "driyan . voth", (22, 46, 490, 148)),
            ("s", "doriyan . sumaru", (22, 204, 490, 304)),
            ("v", "shim . shumar", (22, 362, 490, 464)),
        ],
        base_pat_rel="shumari/sumaru-kattu-tiraz", base_mix=0.26, rough_bg=0.76, rough_ink=0.44, mirror_u=False,
    )
    virt_driyan_bilingual_tube = _make_script_virtual_sheet(
        bg_hex="#38173d", ink_hex="#eae3d7", mark_hex="#b58842",
        lines=[
            ("v", "driyan . voth . shim", (18, 290, 494, 376)),
            ("s", "doriyan . sumaru", (18, 396, 494, 478)),
        ],
        base_pat_rel="shumari/sumaru-kattu-tiraz", base_mix=0.32, rough_bg=0.74, rough_ink=0.42, mirror_u=True,
    )

    # C. Decadent & Brutal Nephew Sheets (with Decadent Gold Stole upgraded to authentic Redrawn-33 Vothic Script!)
    woad_c = np.asarray(srgb_hex_to_lin("#1f2c5c"), dtype=np.float32)
    chalk_c = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_dec_chalk"]), dtype=np.float32)
    t_fore = np.clip(v / 0.42, 0.0, 1.0)
    t_low = np.clip((v - 0.48) / 0.32, 0.0, 1.0)
    in_edge = np.where(v <= 0.44, 0.024 + 0.020 * t_fore, 0.088 + 0.048 * (t_low ** 1.3))
    out_edge = np.where(v <= 0.48, 0.135 + 0.145 * (np.clip(v / 0.48, 0.0, 1.0) ** 1.25), 0.280 - 0.125 * (t_low ** 1.15))
    in_stripe = (v >= 0.015) & (v <= 0.80) & (du >= in_edge) & (du <= out_edge)
    chalk_in = (v >= 0.02) & (v <= 0.37) & (np.abs(du - (in_edge + 0.007)) <= 0.0065)
    chalk_out = (v >= 0.03) & (v <= 0.34) & (np.abs(du - (out_edge - 0.008)) <= 0.0060)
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
    t1 = (v >= 0.10) & (v <= 0.36) & (~septum)
    c_mod = cell_idx % 4
    alb_us[t1 & (c_mod == 0)] = jade_l
    alb_us[t1 & (c_mod == 1)] = turq_l
    alb_us[t1 & (c_mod == 2)] = crim_l
    alb_us[t1 & (c_mod == 3)] = ivor_l * 0.85
    t2 = (v >= 0.43) & (v <= 0.68) & (~septum)
    c_mod2 = (cell_idx + 1) % 3
    alb_us[t2 & (c_mod2 == 0)] = purp_l
    alb_us[t2 & (c_mod2 == 1)] = turq_l
    alb_us[t2 & (c_mod2 == 2)] = jade_l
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

    # Decadent Nephew 3-Column Repoussé Gold Stole with Redrawn-33 Vothic Calligraphy (`draw_vothic_line_pil`)!
    im_st = Image.new("RGB", (S, S), _hex_to_rgb8("#8c692e"))
    hm_st = Image.new("L", (S, S), 96)
    dr_st = ImageDraw.Draw(im_st)
    hd_st = ImageDraw.Draw(hm_st)
    for x_rail in (18, 174, 338, 494):
        dr_st.line([(x_rail, 10), (x_rail, 502)], fill=_hex_to_rgb8("#edb948"), width=8)
        hd_st.line([(x_rail, 10), (x_rail, 502)], fill=238, width=8)
    stole_words = ("tzun", "voth", "shim", "dhelv", "tzun", "voth")
    for row_i, w_txt in enumerate(stole_words):
        y_top = 24 + row_i * 78
        for col_x0, col_x1 in ((28, 164), (184, 328), (348, 484)):
            draw_vothic_line_pil(
                dr_st, hd_st, w_txt, (col_x0, y_top, col_x1, y_top + 64),
                ink_rgb=_hex_to_rgb8("#c99e48"), mark_rgb=_hex_to_rgb8("#edb948"), h_val=224,
            )
    alb_st = np.power(np.asarray(im_st, dtype=np.float32) / 255.0, 2.2)
    h_st = np.asarray(hm_st, dtype=np.float32) / 255.0
    if pat_rel is not None:
        rel_lum = pat_rel["albedo_lin"].mean(axis=-1, keepdims=True)
        alb_st = np.clip(alb_st * (0.82 + 0.30 * rel_lum), 0.0, 1.0).astype(np.float32)
        nrm_st = _compiler._blend_rnm(_compiler._sobel_height_to_normal(h_st, 3.6), pat_rel["normal_xyz"], 0.45).astype(np.float32)
    else:
        nrm_st = _compiler._sobel_height_to_normal(h_st, 3.6).astype(np.float32)
    rgh_st = np.where(h_st > 0.65, 0.22, 0.35).astype(np.float32)
    virt_stole = {"albedo_lin": alb_st, "normal_xyz": nrm_st, "roughness": rgh_st, "alpha": None}

    # Brutal Nephew Tattoos & Tattered Obsidian
    sil_c = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_silver_tat"]), dtype=np.float32)
    scg_c = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_scale_gold"]), dtype=np.float32)
    sc_arch1 = (v >= 0.04) & (v <= 0.33) & (np.abs(du - (0.145 + 0.055 * np.sin(v * 9.5))) < 0.010)
    sc_arch2 = (v >= 0.06) & (v <= 0.31) & (np.abs(du - (0.225 + 0.045 * np.cos(v * 8.0))) < 0.009)
    c_curve = 0.255 - 0.145 * np.sin(np.clip((v - 0.32) / 0.46, 0.0, 1.0) * math.pi * 0.85)
    chk_l1 = (v >= 0.34) & (v <= 0.78) & (np.abs(du - c_curve) < 0.0095)
    chk_l2 = (v >= 0.38) & (v <= 0.75) & (np.abs(du - (c_curve + 0.036)) < 0.0085)
    nose_l = (v >= 0.46) & (v <= 0.67) & (np.abs(du - 0.042) < 0.0075)
    chin_mid = (v >= 0.83) & (v <= 0.98) & (du < 0.011)
    chin_side = (v >= 0.84) & (v <= 0.97) & (np.abs(du - 0.048) < 0.0095)
    eye_clear_b = (((du - 0.138) / 0.082) ** 2 + ((v - 0.515) / 0.082) ** 2) < 1.0
    mouth_clear_b = (v >= 0.76) & (v < 0.83) & (du < 0.095)
    a_bru_face = ((sc_arch1 | sc_arch2 | chk_l1 | chk_l2 | nose_l | chin_mid | chin_side) & (~eye_clear_b) & (~mouth_clear_b)).astype(np.float32)
    alb_bf = (0.65 * sil_c + 0.35 * scg_c)[None, None, :] * np.ones((S, S, 1), dtype=np.float32)
    nrm_bf = _compiler._sobel_height_to_normal(a_bru_face * 0.35, 2.0).astype(np.float32)
    virt_bru_face = {"albedo_lin": alb_bf.astype(np.float32), "normal_xyz": nrm_bf, "roughness": np.full((S, S), 0.34, np.float32), "alpha": a_bru_face}

    band_c = 0.135 + 0.105 * np.sin(v * math.pi * 0.82)
    band_hw = 0.068 * (1.0 - 0.25 * v)
    in_sband = (v >= 0.04) & (v <= 0.92) & (np.abs(du - band_c) <= band_hw)
    border_sb = (v >= 0.04) & (v <= 0.93) & (np.abs(np.abs(du - band_c) - (band_hw + 0.014)) <= 0.008)
    sc_row = np.floor(v * 26.0)
    sc_u = ((u * 34.0 + 0.5 * (sc_row % 2.0)) % 1.0) - 0.5
    sc_v = ((v * 26.0) % 1.0) - 0.5
    sc_d = np.hypot(sc_u * 1.15, sc_v * 1.15)
    a_scales = ((in_sband & ((sc_d > 0.30) & (sc_d < 0.52) | (sc_d < 0.18))) | border_sb).astype(np.float32)
    alb_sc = (0.72 * scg_c + 0.28 * sil_c)[None, None, :] * np.ones((S, S, 1), dtype=np.float32)
    nrm_sc = _compiler._sobel_height_to_normal(a_scales * 0.40, 2.2).astype(np.float32)
    virt_scales = {"albedo_lin": alb_sc.astype(np.float32), "normal_xyz": nrm_sc, "roughness": np.full((S, S), 0.35, np.float32), "alpha": a_scales}

    swirl_phase = u * 2.0 + 0.42 * np.sin(v * math.pi * 2.5) + v * 3.2
    sw1 = np.abs(((swirl_phase * 2.0) % 1.0) - 0.5) < 0.14
    sw2 = np.abs(((swirl_phase * 2.0 + 0.32) % 1.0) - 0.5) < 0.08
    a_arm = ((sw1 | sw2) & (v >= 0.06) & (v <= 0.94)).astype(np.float32)
    alb_arm = (0.68 * sil_c + 0.32 * scg_c)[None, None, :] * np.ones((S, S, 1), dtype=np.float32)
    nrm_arm = _compiler._sobel_height_to_normal(a_arm * 0.35, 2.0).astype(np.float32)
    virt_arm = {"albedo_lin": alb_arm.astype(np.float32), "normal_xyz": nrm_arm, "roughness": np.full((S, S), 0.36, np.float32), "alpha": a_arm}

    lin_hi = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_ash_linen"]), dtype=np.float32)
    lin_lo = np.asarray(srgb_hex_to_lin(CHN_PALETTE_HEX["chn_bru_ash_dark"]), dtype=np.float32)
    diag_L = (v * 9.5 + (u - 0.5) * 1.45) % 1.0
    diag_R = (v * 9.5 - (u - 0.5) * 1.45) % 1.0
    over_R = ((np.floor(v * 4.75).astype(np.int32) + (u > 0.5).astype(np.int32)) % 2) == 0
    wrap_ph = np.where(over_R, diag_R, diag_L)
    seam_dark = np.exp(-((np.minimum(wrap_ph, 1.0 - wrap_ph) / 0.075) ** 2))
    h_lin = np.clip(0.76 - 0.48 * seam_dark + 0.05 * np.sin(u * 160.0), 0.0, 1.0).astype(np.float32)
    alb_lin = lin_hi[None, None, :] * (1.0 - 0.52 * seam_dark[..., None]) + lin_lo[None, None, :] * (0.52 * seam_dark[..., None])
    fringe_f = 0.89 + 0.095 * (0.5 + 0.5 * np.sin(u * 135.0 + 1.7 * np.cos(u * 43.0)))
    fringe_slit = (v > 0.88) & ((((u * 38.0) % 1.0) < 0.28) | (v > fringe_f))
    a_lin = (~fringe_slit).astype(np.float32)
    nrm_lin = _compiler._sobel_height_to_normal(h_lin, 3.4).astype(np.float32)
    virt_linen = {"albedo_lin": np.clip(alb_lin, 0.0, 1.0).astype(np.float32), "normal_xyz": nrm_lin, "roughness": np.full((S, S), 0.84, np.float32), "alpha": a_lin}

    obs_c = np.asarray(srgb_hex_to_lin("#111318"), dtype=np.float32)
    rib_w = 0.84 + 0.18 * np.sin(u * 92.0) + 0.10 * np.cos(u * 37.0)
    alb_ob = np.clip(obs_c[None, None, :] * rib_w[..., None], 0.0, 1.0).astype(np.float32)
    jag_h = 0.75 + 0.12 * np.sin(u * 47.0 + 0.8) + 0.08 * np.cos(u * 113.0 - 0.4) + 0.05 * np.sin(u * 229.0)
    shred_gap = (v > 0.78) & (((u * 29.0 + 0.15 * np.sin(v * 18.0)) % 1.0) < (0.34 * np.clip((v - 0.76) / 0.22, 0.0, 1.0)))
    a_obs = ((v <= jag_h) & (~shred_gap)).astype(np.float32)
    h_ob = np.clip(0.50 + 0.22 * np.sin(u * 64.0) * a_obs, 0.0, 1.0).astype(np.float32)
    nrm_ob = _compiler._blend_rnm(_compiler._sobel_height_to_normal(h_ob, 2.8), pat_broc["normal_xyz"] if pat_broc else flat_nrm, 0.35).astype(np.float32)
    virt_obs = {"albedo_lin": alb_ob, "normal_xyz": nrm_ob, "roughness": np.full((S, S), 0.80, np.float32), "alpha": a_obs}
    virt_obs_solid = {"albedo_lin": alb_ob, "normal_xyz": nrm_ob, "roughness": np.full((S, S), 0.78, np.float32), "alpha": None}

    return {
        "_chn/calcined_bonepaste":      virt_bonepaste,
        "_chn/vothic_royal_hem_tube":   virt_vothic_royal_tube,
        "_chn/vothic_citizen_hem_tube": virt_vothic_citizen_tube,
        "_chn/vothic_dhelv_prayer":     virt_vothic_dhelv_prayer,
        "_chn/ordinator_stole_open":    virt_ordinator_stole_open,
        "_chn/driyan_bilingual_open":   virt_driyan_bilingual_open,
        "_chn/driyan_bilingual_tube":   virt_driyan_bilingual_tube,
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
    virt = _build_chichani_virtual_patterns()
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
# 2. LAYER-SAFE GEOMETRY, BONE-PASTE PLATES, OUTSIDE-IN MASKS & MITERED COLLARS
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


def _p_bonepaste(base: str = "chn_bonepaste_light", inlay: str = "chn_ash_gold") -> Dict[str, Any]:
    """Smooth architectural calcined bone-paste / molded ash-resin recipe (`roughness ~0.42`, `metallic 0.0`, 0% chitin!)."""
    return P(base, 0.035, [
        B("top", 0.0, 0.016, "solid", inlay),
        B("bottom", 0.0, 0.018, "solid", inlay),
    ], [PN(0.0, 1.0, "chn_ash_resin_frets", inlay, base, 0.16)], fabric="leather.cuir_bouilli")


def _tag_bonepaste(parts_or_part: Any, pat: str = "_chn/calcined_bonepaste", mix: float = 0.28) -> Any:
    return _tag_pbr(parts_or_part, pattern=pat, pat_albedo_mix=mix, pat_normal_mix=0.72, roughness=0.42, metallic=0.0)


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
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.76)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.068 and pz >= core.SHOULDER - 0.040:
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
            clr = float(clearance) + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                pz = float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                req_L = L_out
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.12]]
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
    sh.P[..., 2] = np.minimum(sh.P[..., 2], core.TOP - 0.010)
    sh.role = "band"
    return sh


def _mitered_indoril_collar(name: str, paint: Any, host_parts: Any, height_back: float = 0.042, clearance: float = 0.0115) -> Part:
    """High architectural Morrowind Dunmer (Indoril/Velothi/Hlaalu) mitered standing collar (`role='band'`, `0` Head weight!)."""
    R_mc, C_mc = 7, 36
    angs = np.linspace(-0.82 * math.pi, 0.82 * math.pi, C_mc)
    Q = np.zeros((R_mc, C_mc, 3), dtype=np.float64)
    z_base = core.SHOULDER - 0.012
    z_cap = core.TOP - 0.012
    surf = _dense_surface_pts(host_parts)
    x_lim = abs(float(J("LeftArm")[0])) - 0.010
    for ri in range(R_mc):
        u_up = 1.0 - ri / float(R_mc - 1)  # row 0 = high mitered rim, row R-1 = shoulder seat
        for cj, an in enumerate(angs):
            rear_w = max(0.0, math.cos(an * 0.62)) ** 0.85
            miter_cusp = 1.0 + 0.22 * math.cos(an * 3.0) * rear_w
            z_top_col = min(z_cap, z_base + height_back * miter_cusp)
            zq = z_base + (z_top_col - z_base) * u_up
            c2 = spine_at(min(zq, core.TOP - 0.015))[:2]
            d_xy = np.array([math.sin(an), math.cos(an)], dtype=np.float64)
            ro = np.array([c2[0] + d_xy[0] * 0.28, c2[1] + d_xy[1] * 0.28, zq])
            hd = first_hit(ro, np.array([-d_xy[0], -d_xy[1], 0.0]), maxd=0.26, bvh=core.BVH_T)
            r_req = ((0.28 - float(hd)) if (hd is not None and 0.035 < float(hd) < 0.24) else 0.085) + clearance + 0.020 * u_up
            if surf is not None and len(surf):
                zm = np.abs(surf[:, 2] - zq) <= 0.024
                if zm.any():
                    tv = surf[zm]
                    tv_d = tv[:, :2] - c2[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ d_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.34)
                    if sec.any():
                        r_req = max(r_req, float(tv_r[sec].max()) + clearance + 0.014 * u_up)
            px = float(np.clip(c2[0] + d_xy[0] * r_req, -x_lim, x_lim))
            py = float(c2[1] + d_xy[1] * r_req)
            Q[ri, cj] = [px, py, min(zq, z_cap)]
    pt = pf.solidify_plate_grid(name, Q, paint, thick=0.0042, rim_lip=0.0016, role="band", no_conform=True)
    pt._solidified_open_cols = C_mc
    return pt


def _solid_bonepaste_plastron(name: str, paint: Any, host_parts: Any, z_top: float, z_bot: float, clearance: float = 0.0105) -> Part:
    """Watertight 2-sided `solidify_plate_grid` architectural calcined bone-paste front/back cuirass shell (`0%` chitin, smooth female bust bridge!)."""
    R_p, C_p = 10, 28
    angs = np.linspace(0.56 * math.pi, 1.44 * math.pi, C_p)  # Front chest arc centered on pi (-Y)
    Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
    surf = _dense_surface_pts(host_parts)
    z_hi = min(max(z_top, z_bot), core.TOP - 0.018)
    z_lo = min(z_top, z_bot)
    x_lim = abs(float(J("LeftArm")[0])) - 0.012
    for ri in range(R_p):
        vr = ri / float(R_p - 1)
        zq = z_hi + (z_lo - z_hi) * vr
        c2 = spine_at(max(zq, core.WAIST - 0.05))[:2]
        r_row = np.zeros(C_p, dtype=np.float64)
        d_list = []
        for cj, an in enumerate(angs):
            d_xy = np.array([math.sin(an), math.cos(an)], dtype=np.float64)
            d_list.append(d_xy)
            r_req = 0.135
            if surf is not None and len(surf):
                zm = np.abs(surf[:, 2] - zq) <= 0.022
                if zm.any():
                    tv = surf[zm]
                    tv_d = tv[:, :2] - c2[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ d_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance
            keel = 0.006 * max(0.0, -math.cos(an)) ** 3.0 * math.sin(math.pi * vr)
            r_row[cj] = r_req + keel
        # Bridge sternum cleavage valley smoothly (garments-and-armor.md §3.1 — zero spandex boob-plate cave-in!)
        for _ in range(3):
            for cj in range(2, C_p - 2):
                chord = 0.5 * (r_row[cj - 2] + r_row[cj + 2])
                if r_row[cj] < chord:
                    r_row[cj] = chord
        for cj, d_xy in enumerate(d_list):
            px = float(np.clip(c2[0] + d_xy[0] * r_row[cj], -x_lim, x_lim))
            Q[ri, cj] = [px, float(c2[1] + d_xy[1] * r_row[cj]), zq]
    pt = pf.solidify_plate_grid(name, Q, paint, thick=0.0044, rim_lip=0.0018, role="band", no_conform=True)
    pt._solidified_open_cols = C_p
    return _tag_bonepaste(pt)


def _proud_pauldrons(gid: str, paint: Any, host_parts: Any, reach: float = 0.21, clearance: float = 0.0105, sides: Sequence[str] = (L, R)) -> List[Part]:
    surf = _dense_surface_pts(host_parts)
    out = []
    for side in sides:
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
        pl.P[..., 2] = np.minimum(pl.P[..., 2], core.TOP - 0.010)
        pl.no_conform = True
        pl.role = "pauldron"
        out.append(pl)
    return out


def _proud_baldric(name: str, paint: Any, host_parts: Any, width: float = 0.054, clearance: float = 0.0098, high_ang: float = math.pi * 0.45) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=high_ang, rows=7, n=64)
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
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.025:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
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
    s.P[..., 2] = np.minimum(s.P[..., 2], core.TOP - 0.010)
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


def _proud_pouch_belt(gid: str, belt_paint: Any, pouch_paint: Any, host_parts: Any, clearance: float = 0.0096) -> List[Part]:
    belt_pt = _proud_belt(f"{gid}_belt", core.WAIST - 0.040, core.WAIST + 0.032, belt_paint, host_parts, clearance=clearance)
    out = [belt_pt]
    b_flat = belt_pt.P.reshape(-1, 3)
    for k, d_xy in enumerate((np.array([-0.82, -0.57, 0.0]), np.array([0.82, -0.57, 0.0]))):
        d_u = d_xy / np.linalg.norm(d_xy)
        tgt = spine_at(core.WAIST - 0.004) + d_u * 0.19
        p_near = b_flat[int(np.argmin(np.linalg.norm(b_flat - tgt, axis=1)))].copy()
        pch = blob(f"{gid}_pouch_{k}", p_near + d_u * 0.011, (0.064, 0.030, 0.072), pouch_paint, n=10, rows=5, out=d_u, role="band")
        pch.no_conform = True
        out.append(pch)
    return out


def _open_front_stole(name: str, paint: Any, host_parts: Any, z_top: float, z_bot: float, hw_top: float = 0.056, hw_bot: float = 0.068, x_ctr: float = 0.0, clearance: float = 0.012) -> Part:
    """Open front calligraphic tabard/stole (`cj=0 -> -X`, `cj=C-1 -> +X` so `mirror_u=False` script reads un-mirrored!)."""
    R_st, C_st = 14, 9
    Q = np.zeros((R_st, C_st, 3), dtype=np.float64)
    surf = _dense_surface_pts(host_parts)
    for ri in range(R_st):
        vr = ri / float(R_st - 1)
        zq = z_top + (z_bot - z_top) * vr
        hw = hw_top + (hw_bot - hw_top) * vr
        for cj in range(C_st):
            uc = (cj / float(C_st - 1) - 0.5) * 2.0
            xq = x_ctr + uc * hw
            yf = -0.150 - 0.022 * vr
            if surf is not None and len(surf):
                ms = (np.abs(surf[:, 0] - xq) <= 0.028) & (np.abs(surf[:, 2] - zq) <= 0.030) & (surf[:, 1] < -0.02)
                if ms.any():
                    yf = min(yf, float(np.percentile(surf[ms, 1], 6)))
            Q[ri, cj] = [xq, yf - clearance + 0.003 * (uc * uc), zq]
    pt = Part(name, Q, False, ["body"] * R_st, paint, role="drape")
    pt.cloth = {"start": 2, "stiff": 0.84, "layer": 2}
    pt.no_conform = True
    return pt


def _centerline_medallion(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0, boss_paint: Any = None) -> List[Part]:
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
    p_ctr = np.array([tx, y_front - 0.0045, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.010)
    pt.role = "band"
    pt.no_conform = True
    out = [pt]
    if boss_paint is not None:
        bs = rosette(name + "_boss", p_ctr + n_out * 0.005, n_out, side_v, float(radius) * 0.48, boss_paint, n=12, thick=0.009)
        bs.role = "band"
        bs.no_conform = True
        out.append(bs)
    return out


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


def _robed_salvar_legs(gid: str, inner_paint: Any, skirt_paint: Any, z_bot: float, flare: float = 0.125) -> List[Part]:
    """Zero-clipping robed legs (`slot='legs'`): slim lower şalvar cuffs tucked inside proud cloth-sim outer robe/kaftan skirt (`WAIST+0.012..z_bot`)."""
    inner_raw = _tucked_trousers(gid + "_inner", inner_paint, ease=0.009, ease_end=0.0065, bag=0.003)
    # Omit the hidden pelvis seat (`inner_raw[0]`) and upper-thigh rows covered by the closed `sk` tube: otherwise the
    # thigh-skinned breeches poke out through the front of the hip-hung cloth skirt in idle and walk (`almua_port_factor`).
    inner: List[Part] = []
    for leg_pt in inner_raw[1:]:
        if getattr(leg_pt, "P", None) is not None and leg_pt.P.ndim == 3 and leg_pt.P.shape[0] >= 4:
            z_rows = leg_pt.P[:, :, 2].mean(axis=1)
            below = np.where(z_rows <= float(z_bot) + 0.060)[0]
            r0 = int(below[0]) if len(below) else (leg_pt.P.shape[0] - 3)
            r0 = min(max(0, r0), leg_pt.P.shape[0] - 3)
            leg_pt.P = leg_pt.P[r0:].copy()
            if isinstance(getattr(leg_pt, "groups", None), list) and len(leg_pt.groups) > r0:
                leg_pt.groups = leg_pt.groups[r0:]
            # Tuck the top hidden rim 6 mm inward toward the leg axis so it stays well inside the skirt hem
            c_top = leg_pt.P[0, :, :2].mean(axis=0)
            d_top = leg_pt.P[0, :, :2] - c_top[None, :]
            r_top = np.maximum(np.hypot(d_top[:, 0], d_top[:, 1]), 1e-6)
            leg_pt.P[0, :, :2] = c_top[None, :] + d_top * (np.maximum(r_top - 0.006, r_top * 0.75) / r_top)[:, None]
        inner.append(leg_pt)
    sk = torso_tube(gid + "_skirt", core.WAIST + 0.012, z_bot, 0.028, skirt_paint, ease_bottom=0.062, hang_from=core.WAIST, flare=flare, n=52, rows=20)
    R_sk, C_sk = sk.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_sk, endpoint=False)
    for ri in range(1, R_sk):
        vr = ri / float(R_sk - 1)
        c2 = spine_at(max(float(sk.P[ri, :, 2].mean()), core.CROTCH))[:2]
        dx = sk.P[ri, :, 0] - c2[0]
        dy = sk.P[ri, :, 1] - c2[1]
        dn = np.maximum(np.hypot(dx, dy), 1e-6)
        pleat = 0.0065 * np.cos(angs * 12.0) * min(1.0, vr / 0.25)
        sk.P[ri, :, 0] = c2[0] + dx * ((dn + pleat) / dn)
        sk.P[ri, :, 1] = c2[1] + dy * ((dn + pleat) / dn)
    sk.cloth = {"start": 3, "stiff": 0.84, "layer": 1}
    sk.no_conform = True
    return inner + [sk]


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


def _temple_platform_sandals(gid: str, sole_paint: Any, strap_paint: Any) -> List[Part]:
    """Bare-toe Vothic platform sandals (`role='band'` straps, `0` foot skin hidden, sole `y >= 0.0005 m`)."""
    pts: List[Part] = []
    for s_full, s_tag in (("Left", "L"), ("Right", "R")):
        sgn_s = 1.0 if s_tag == "L" else -1.0
        jf, jt, jl = J(f"{s_full}Foot"), J(f"{s_full}ToeBase"), J(f"{s_full}Leg")
        cx_f = float(jf[0])
        y_heel = float(jf[1]) + 0.048
        y_toe = float(jt[1]) - 0.068
        sole_p = tube(
            f"{gid}_platform_{s_tag}",
            [np.array([cx_f, y_heel, 0.011]), np.array([cx_f, 0.5 * (y_heel + y_toe), 0.011]), np.array([cx_f, y_toe, 0.011])],
            [0.038, 0.046, 0.036], sole_paint, n=12, rigid_joint=f"{s_full}Foot",
        )
        sole_p.P[..., 2] = np.clip(sole_p.P[..., 2], 0.0005, 0.021)
        sole_p.role = "band"
        sole_p.side = s_tag
        instep = tube(
            f"{gid}_strap_{s_tag}",
            [np.array([cx_f - sgn_s * 0.044, float(jt[1]) + 0.025, 0.018]), np.array([cx_f, float(jt[1]) + 0.035, 0.066]), np.array([cx_f + sgn_s * 0.044, float(jt[1]) + 0.025, 0.018])],
            [0.008, 0.010, 0.008], strap_paint, n=8, rigid_joint=f"{s_full}Foot",
        )
        instep.role = "band"
        instep.side = s_tag
        ank_pt = limb_tube(f"{gid}_shin_ank_{s_tag}", None, None, 0.008, strap_paint, n=20, rows=4, ease_end=0.008, path=[jl + (jf - jl) * 0.82, jl + (jf - jl) * 0.94], bvh=core.BVH, rmax=0.085, role="band", side=s_tag)
        pts.extend([sole_p, instep, ank_pt])
    return pts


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
    n_tot = bowl.P.shape[1]
    half = span_cols // 2
    cols = [(k % n_tot) for k in range(-half, half + 1)]
    rim = bowl.P[0, cols].copy()
    a, _, up, _, _ = head_frame()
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


def _outside_in_visage_mask(
    gid: str,
    face_paint: Any,
    inlay_paint: Any,
    eye_paint: Any,
    f_top: float = 0.69,
    f_bot: float = -0.03,
    third_eye_paint: Any = None,
    scarred: bool = False,
) -> List[Part]:
    """Outside-in raycast (`garments-and-armor.md` §3.3 — oral-cavity & male-nose safe!) solidified 3D war-mask."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, _ = head_landmarks_exact()
    a, b = a.copy(), b.copy()
    a[0] = b[0] = 0.0
    R_m, C_m = 15, 25
    azs = np.linspace(-0.46 * math.pi, 0.46 * math.pi, C_m)
    fs = np.linspace(max(float(f_top), float(f_brow) + 0.05), float(f_bot), R_m)
    Q = np.zeros((R_m, C_m, 3), dtype=np.float64)
    for ri, fc in enumerate(fs):
        vr = ri / float(R_m - 1)
        c_ax = a + (b - a) * fc
        r_row = np.zeros(C_m, dtype=np.float64)
        d_list = []
        az_scale = 1.0 - 0.30 * max(0.0, (vr - 0.62) / 0.38)
        for cj, az in enumerate(azs):
            az_e = az * az_scale
            d_r = -bk * math.cos(az_e) + left * math.sin(az_e)
            d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
            d_list.append(d_r)
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30)
            r_skin = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.100
            uc = (cj / float(C_m - 1) - 0.5) * 2.0
            keel = 0.012 * max(0.0, 1.0 - abs(uc) / 0.24) * math.sin(math.pi * min(1.0, vr * 1.15))
            brow_bar = 0.006 * math.exp(-(((vr - 0.24) / 0.10) ** 2)) * (1.0 - 0.2 * uc * uc)
            scar_dent = -0.0055 * math.exp(-(((uc - (0.35 - 0.90 * vr)) / 0.08) ** 2)) if (scarred and vr < 0.55) else 0.0
            r_row[cj] = r_skin + 0.0205 + keel + brow_bar + scar_dent
        for _ in range(2):
            for cj in range(1, C_m - 1):
                nb_m = 0.5 * (r_row[cj - 1] + r_row[cj + 1])
                if r_row[cj] < nb_m - 0.003:
                    r_row[cj] = nb_m - 0.0015
        for cj, d_r in enumerate(d_list):
            Q[ri, cj] = c_ax + d_r * r_row[cj]

    plate = pf.solidify_plate_grid(gid + "_faceplate", Q, face_paint, thick=0.0040, rim_lip=0.0016, rigid_joint="Head", no_conform=True)
    plate._solidified_open_cols = C_m
    parts: List[Part] = [plate]

    def _surf_pt(vf: float, uf: float, push: float = 0.0038) -> np.ndarray:
        ri = int(round(np.clip(vf, 0.0, 1.0) * (R_m - 1)))
        cj = int(round(np.clip(0.5 + 0.5 * uf, 0.0, 1.0) * (C_m - 1)))
        p0 = Q[ri, cj]
        d_o = p0 - np.array([a[0], a[1], p0[2]])
        d_o /= max(float(np.linalg.norm(d_o)), 1e-6)
        return p0 + d_o * push

    parts.append(tube(gid + "_brow", [_surf_pt(0.24, u_k, 0.0042) for u_k in np.linspace(-0.72, 0.72, 7)], 0.0052, inlay_paint, n=6, rigid_joint="Head"))
    parts.append(tube(gid + "_keel", [_surf_pt(v_k, 0.0, 0.0044) for v_k in np.linspace(0.20, 0.68, 5)], 0.0046, inlay_paint, n=6, rigid_joint="Head"))
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        parts.append(tube(f"{gid}_eye_{tag}", [_surf_pt(0.39 - 0.03 * u_k, sgn * u_k, 0.0040) for u_k in np.linspace(0.16, 0.56, 4)], 0.0048, eye_paint, n=6, rigid_joint="Head"))
    if third_eye_paint is not None:
        p_te = _surf_pt(0.13, 0.0, 0.0052)
        parts.append(rosette(gid + "_third_eye_bez", p_te, -bk, left, 0.017, inlay_paint, n=4, thick=0.007, rigid_joint="Head"))
        parts.append(rosette(gid + "_third_eye_gem", p_te - bk * 0.003, -bk, left, 0.010, third_eye_paint, n=4, thick=0.006, rigid_joint="Head"))
    if scarred:
        scar_pts = [_surf_pt(0.08 + 0.38 * t_s, -0.28 + 0.52 * t_s, 0.0048) for t_s in np.linspace(0.0, 1.0, 5)]
        parts.append(tube(gid + "_chisel_scar", scar_pts, 0.0038, P("chn_obsidian", 0.02, fabric="metal.iron"), n=6, rigid_joint="Head"))
    return parts


def _outside_in_ash_goggles(gid: str, rim_paint: Any, lens_paint: Any) -> List[Part]:
    """Dunmer smoked-obsidian or amber caldera dust-goggles anchored via outside-in eye-level raycasts."""
    a, b, _, bk, left, _, f_eyes, _, _, x_eye = head_landmarks_exact()
    a, b = a.copy(), b.copy()
    a[0] = b[0] = 0.0
    c_eye = a + (b - a) * float(f_eyes)
    strap_b = _brow_band(gid + "_gstrap", rim_paint, f0=max(0.48, float(f_eyes) - 0.02), f1=float(f_eyes) + 0.08, ease=0.021, flare=0.002, rows=4, n=36)
    parts: List[Part] = [strap_b]
    ctrs = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        d_g = -bk * 0.92 + left * (sgn * 0.38)
        d_g /= np.linalg.norm(d_g)
        t_in = first_hit(c_eye + d_g * 0.28, -d_g, maxd=0.26)
        r_sk = (0.28 - float(t_in)) if (t_in is not None and 0.04 < (0.28 - float(t_in)) < 0.18) else 0.102
        p_g = c_eye + left * (sgn * max(float(x_eye), 0.032) * 0.35) + d_g * (r_sk + 0.022)
        ctrs.append(p_g)
        parts.append(rosette(f"{gid}_grim_{tag}", p_g, d_g, left, 0.023, rim_paint, n=12, thick=0.012, rigid_joint="Head"))
        parts.append(rosette(f"{gid}_glens_{tag}", p_g + d_g * 0.005, d_g, left, 0.0155, lens_paint, n=12, thick=0.010, rigid_joint="Head"))
    parts.append(tube(gid + "_gbridge", [ctrs[0], 0.5 * (ctrs[0] + ctrs[1]) - bk * 0.006, ctrs[1]], 0.0046, rim_paint, n=6, rigid_joint="Head"))
    return parts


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
    """Guarantee `0.0000` `Head` bone weight on all non-`head` slots and slim RGBA PNG cutout maps cleanly."""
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
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, _ = head_landmarks_exact()
    a, b = a.copy(), b.copy()
    a[0] = b[0] = 0.0
    R_sh, C_sh = 26, 35
    azs = np.linspace(-0.54 * math.pi, 0.54 * math.pi, C_sh)
    fb = max(float(f_brow), float(f_eyes) + 0.11, 0.63)
    fe, fn = float(f_eyes), float(f_nose)
    fm = max(0.14, fn * 0.52)
    fc = 0.045
    c_cran = a + (b - a) * fb

    Q = np.zeros((R_sh, C_sh, 3), dtype=np.float64)
    for ri in range(R_sh):
        if ri <= 8:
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
                az_eff = az * (1.0 - 0.36 * max(0.0, (ri - 17) / 8.0))
                d = -bk * math.cos(az_eff) + left * math.sin(az_eff)
                d /= max(float(np.linalg.norm(d)), 1e-9)
                d_row.append(d)
                t_in = first_hit(c_ax + d * 0.25, -d, maxd=0.22)
                r_cand = (0.25 - float(t_in)) if t_in is not None else -1.0
                r_row[cj] = r_cand if (0.045 < r_cand < 0.175) else 0.095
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
        pt, pattern=virt_pat, allow_cutout=True, alpha_cut=0.44,
        pat_albedo_mix=0.98, pat_normal_mix=0.45, pat_rep_u=1.0, pat_rep_v=1.0,
        roughness=roughness, metallic=metallic, disable_auto_band_metal=True,
    )
    return pt


def _skin_flush_patch_cyl(
    name: str, z_top: float, z_bot: float, ang0: float, ang1: float, rows: int, cols: int,
    paint: Any, virt_pat: str, offset_m: float = 0.0013, metallic: float = 0.55, roughness: float = 0.36,
) -> Part:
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
        pt, pattern=virt_pat, allow_cutout=True, alpha_cut=0.44,
        pat_albedo_mix=0.98, pat_normal_mix=0.45, pat_rep_u=1.0, pat_rep_v=1.0,
        roughness=roughness, metallic=metallic, disable_auto_band_metal=True,
    )
    return pt


def _skin_flush_limb_band(
    name: str, p_start: np.ndarray, p_end: np.ndarray, ang0: float, ang1: float, rows: int, cols: int,
    paint: Any, virt_pat: str, side_char: str, offset_m: float = 0.0013, metallic: float = 0.55, roughness: float = 0.36,
) -> Part:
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
        pt, pattern=virt_pat, allow_cutout=True, alpha_cut=0.44,
        pat_albedo_mix=0.98, pat_normal_mix=0.45, pat_rep_u=1.0, pat_rep_v=1.0,
        roughness=roughness, metallic=metallic, disable_auto_band_metal=True,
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
    bare_skin_keep: bool = False,
) -> Dict[str, Any]:
    assert _CURRENT_TIER_ID, f"_chn_compile({gid}) called outside tier_sumptuary_scope!"
    _assert_sumptuary_and_anti_chitin(_CURRENT_TIER_ID, gid, parts)
    flat_pts = _flat(parts)
    band_metal = 0.94 if (_CURRENT_TIER_ID in GOLD_WHITELIST_TIERS) else 0.88
    band_rough = 0.24 if (_CURRENT_TIER_ID in GOLD_WHITELIST_TIERS) else 0.30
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
                    if fg_arr[0] > 0.26 and fg_arr[1] > 0.14 and fg_arr[0] > fg_arr[2] * 1.55:
                        if where_b == "bottom":
                            z0_b, z1_b = max(0.0, len_m - float(f1_b)), max(0.0, len_m - float(f0_b))
                        else:
                            z0_b, z1_b = float(f0_b), float(f1_b)
                        if z1_b > z0_b:
                            p_bands.append((z0_b, z1_b, band_metal, band_rough))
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
    if bare_skin_keep:
        ent.pop("hide", None)
        ent.pop("hide_by", None)
        ent["hides"] = 0
        ent.pop("hide_parts", None)
    glb_p = GODOT_CHAR_DIR / ent["glb"]
    kb, max_hw = _sanitize_chn_glb(glb_p, slot)
    if slot != "head":
        assert max_hw == 0.0, f"[RIG FAIL] {gid} ({slot}) has non-zero Head weight {max_hw}!"
    assert kb <= 1250.0, f"[SIZE FAIL] {gid} is {kb:.1f} KB > 1250 KB budget!"
    return ent


# ===========================================================================================================
# 3. NINE UPGRADED NATIVE MARTIAL & SOVEREIGN TIERS (GOLD SCARCITY + 0% CHITIN + VOTHIC SCRIPT PASS)
# ===========================================================================================================
def _tier_1_jaguar_cuauhocelotl(s: str) -> List[Dict[str, Any]]:
    """1. `voth_jaguar_claw_cuauhocelotl` — Tin-bronze, brass, flaked obsidian, jaguar pelt & jadeite (0% 24k gold!)."""
    with tier_sumptuary_scope("voth_jaguar_claw_cuauhocelotl"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_obs = P("chn_obsidian", 0.03, [
            B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.014, "solid", "chn_sunstep_bronze"),
        ], fabric="stone.obsidian.pancake_flaked")
        p_brz = P("chn_sunstep_bronze", 0.025, [
            B("top", 0.0, 0.010, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.010, "solid", "chn_jade_inlay"),
        ], fabric="metal.bronze")
        p_brass = P("chn_ash_gold", 0.025, [B("bottom", 0.0, 0.010, "solid", "chn_jade_inlay")], fabric="metal.brass")
        p_pelt = P("chn_jaguar_ochre", 0.07, [
            B("bottom", 0.0, 0.024, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.14)], fabric="fur.short")

        gid_h = f"chn_{s}_jaguar_fang_helm"
        bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_obs, f_brow=0.65, ease=0.0185), pattern="voth/inlay-jade-gold", pat_albedo_mix=0.28)
        rim = _brow_band(gid_h + "_diadem", p_brz, f0=0.65, f1=0.79, ease=0.022)
        nape = _extrude_nape_guard_from_bowl(gid_h + "_pelt_nape", bowl, p_pelt, drop=0.072, flare=0.026)
        a, b, up, bk, left = head_frame()
        ears = [
            rosette(f"{gid_h}_ear_{stag}", a + (b - a) * 0.88 + left * (sx * 0.074) - bk * 0.010, left * sx + up * 0.55, -bk, 0.028, p_brass, n=12, thick=0.012, rigid_joint="Head")
            for sx, stag in ((-1.0, "R"), (1.0, "L"))
        ]
        comb = crest(gid_h + "_comb", 0.028, p_brz, host_part=bowl)
        items.append(_chn_compile(gid_h, "Cuauhocelotl Obsidian & Tin-Bronze Jaguar Casque", "head", [bowl, rim, nape, ears, comb], covers_hair=True))

        gid_t = f"chn_{s}_jaguar_cuauhocelotl_cuirass"
        trunk_p = P("chn_jaguar_ochre", 0.06, [
            B("bottom", 0.0, 0.048, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.05),
        ], [
            PN(0.0, 0.28, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.15),
            PN(0.28, 0.72, "chn_inlay_jade_gold", "chn_ash_gold", "chn_obsidian", 0.16, down=0.56),
            PN(0.72, 1.0, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.15),
        ], fabric="cloth.quilted.diamond")
        trunk = _tag_pbr(
            torso_tube(gid_t + "_trunk", TOP - 0.006, WAIST - 0.058, 0.022, trunk_p, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
            pattern="voth/inlay-jade-gold", pat_albedo_mix=0.24,
        )
        slvs = _tapered_sleeves(gid_t, p_pelt)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        col = stand_collar(gid_t + "_col", p_brz, high=0.028)
        gorget = _proud_gorget(gid_t + "_gorget", 0.114, p_brz, [trunk], drop=0.092, v_point=0.024)
        plds = _proud_pauldrons(gid_t, p_obs, [trunk, gorget])
        belt_p = P("chn_imperial_purple", 0.05, [
            B("top", 0.0, 0.008, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.008, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.06)], fabric="cloth.brocade.damask")
        belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, belt_p, [trunk]), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.52)
        med = _centerline_medallion(gid_t + "_sun_disc", CHEST + 0.015, 0.036, p_brass, [trunk, gorget], boss_paint=P("chn_jade_inlay", 0.02, fabric="stone.ammolite.opalshell"))
        items.append(_chn_compile(gid_t, "Cuauhocelotl Jaguar-Pelt, Obsidian & Tin-Bronze Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, med]))

        gid_g = f"chn_{s}_jaguar_claw_vambraces"
        cuff_p = P("chn_sunstep_bronze", 0.03, [
            B("top", 0.0, 0.014, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.014, "solid", "chn_obsidian"),
        ], fabric="metal.bronze")
        items.append(_chn_compile(gid_g, "Cuauhocelotl Tin-Bronze & Obsidian Vambraces", "gloves", _sealed_gloves(gid_g, cuff_p, P("chn_char_wood", 0.05, fabric="leather.polished"))))

        gid_l = f"chn_{s}_jaguar_pelt_tassets"
        trw_p = P("chn_imperial_purple", 0.05, [
            B("bottom", 0.0, 0.042, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.05),
        ], fabric="cloth.quilted.diamond")
        trw = _tag_pbr(_tucked_trousers(gid_l, trw_p, bag=0.012), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.42)
        tas = hinged_tassets(gid_l, p_obs, trim_paint=p_brz, lames=3, ease=0.025)
        items.append(_chn_compile(gid_l, "Blïtrit Chalwar & Obsidian-Bronze Jaguar Tassets", "legs", [trw, tas], legged=True))

        gid_f = f"chn_{s}_jaguar_obsidian_greaves"
        sole_p = P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli")
        shaft_p = P("chn_jaguar_umber", 0.05, [B("top", 0.0, 0.024, "solid", "chn_sunstep_bronze")], fabric="leather.cuir_bouilli")
        items.append(_chn_compile(gid_f, "Cuauhocelotl Jaguar-Hide & Bronze Greave-Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_pelt)))

        gid_b = f"chn_{s}_jaguar_sun_banner_pack"
        pad_pts, pm = _dorsal_pad(gid_b, p_pelt, host_torso=[trunk])
        case_pt, pc = _dorsal_box(gid_b + "_quiver_box", pm, -0.02, 0.0, 0.14, 0.21, 0.056, p_obs)
        sun_med = rosette(gid_b + "_sun_halo", pc + np.array([0.0, 0.032, 0.09]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.072, p_brass, n=18, thick=0.014, rigid_joint="Spine2")
        mast = tube(gid_b + "_mast", [pc + np.array([0.0, 0.018, -0.09]), pc + np.array([0.0, 0.026, 0.17])], [0.010, 0.008], p_brz, n=8, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Cuauhocelotl Tin-Bronze Solar-Jaguar Back-Standard", "back", _lock_dorsal([pad_pts, case_pt, sun_med, mast])))
        return items


def _tier_2_mothwing_aegis_guard(s: str) -> List[Dict[str, Any]]:
    """2. `voth_mothwing_aegis_guard` — 0% CHITIN! Smooth amber-glazed calcined bone-paste & ash-resin + brass & Blïtrit damask."""
    with tier_sumptuary_scope("voth_mothwing_aegis_guard"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_resin = _p_bonepaste("chn_amber_resin", "chn_ash_gold")
        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_sunstep_bronze")
        p_brass = P("chn_ash_gold", 0.025, [B("bottom", 0.0, 0.008, "solid", "chn_moth_plum")], fabric="metal.brass")
        p_damask = P("chn_imperial_purple", 0.04, [
            B("bottom", 0.0, 0.042, "chn_damask_purple", "chn_ash_gold", "chn_imperial_purple", 0.05),
        ], [PN(0.0, 1.0, "chn_damask_purple", "chn_ash_gold", "chn_imperial_purple", 0.16)], fabric="cloth.brocade.damask")

        gid_h = f"chn_{s}_mothwing_crest_casque"
        bowl = _tag_bonepaste(_spherical_skull_bowl(gid_h + "_bowl", p_resin, f_brow=0.65, ease=0.0185))
        rim = _brow_band(gid_h + "_brow", p_brass, f0=0.65, f1=0.78, ease=0.022)
        nape = _tag_pbr(_extrude_nape_guard_from_bowl(gid_h + "_silk_nape", bowl, p_damask, drop=0.070, flare=0.024), pattern="voth/damask-purple-gold", pat_albedo_mix=0.45)
        a, b, up, bk, left = head_frame()
        antennae = []
        for sx, stag in ((-1.0, "R"), (1.0, "L")):
            p0 = a + (b - a) * 0.76 - bk * 0.105 + left * (sx * 0.026)
            p1 = p0 + up * 0.055 + left * (sx * 0.042) + bk * 0.032
            p2 = p1 + up * 0.032 + left * (sx * 0.028) + bk * 0.045
            antennae.append(tube(f"{gid_h}_ant_{stag}", [p0, p1, p2], [0.009, 0.006, 0.003], p_brass, n=8, rigid_joint="Head"))
        items.append(_chn_compile(gid_h, "Mothwing Amber Ash-Resin & Brass Spear-Guard Casque", "head", [bowl, rim, nape, antennae], covers_hair=True))

        gid_t = f"chn_{s}_mothwing_aegis_corselet"
        trunk = _tag_pbr(
            torso_tube(gid_t + "_trunk", TOP - 0.006, WAIST - 0.058, 0.021, p_damask, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
            pattern="voth/damask-purple-gold", pat_albedo_mix=0.46,
        )
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_damask), pattern="voth/damask-purple-gold", pat_albedo_mix=0.42)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        plastron = _solid_bonepaste_plastron(gid_t + "_bone_plastron", p_bone, [trunk], core.SHOULDER - 0.022, WAIST + 0.018)
        miter = _tag_bonepaste(_mitered_indoril_collar(gid_t + "_miter_col", p_resin, [trunk, plastron]))
        gorget = _tag_bonepaste(_proud_gorget(gid_t + "_resin_yoke", 0.116, p_resin, [trunk, plastron], drop=0.094, v_point=0.026))
        plds = _tag_bonepaste(_proud_pauldrons(gid_t, p_resin, [trunk, gorget]))
        belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.032, p_brass, [trunk, plastron])
        eye_med = _centerline_medallion(gid_t + "_ocellus", CHEST + 0.018, 0.034, p_brass, [trunk, plastron, gorget], boss_paint=p_bone)
        items.append(_chn_compile(gid_t, "Mothwing Calcined Bone-Paste & Blïtrit Damask Corselet", "torso", [trunk, slvs, plastron, miter, gorget, plds, belt, eye_med]))

        gid_g = f"chn_{s}_mothwing_gilt_vambraces"
        items.append(_chn_compile(gid_g, "Mothwing Molded Ash-Resin & Brass Vambraces", "gloves", _tag_bonepaste(_sealed_gloves(gid_g, p_resin, P("chn_moth_plum", 0.04, fabric="leather.polished")))))

        gid_l = f"chn_{s}_mothwing_damask_breeches"
        trw = _tag_pbr(_tucked_trousers(gid_l, p_damask, bag=0.014), pattern="voth/damask-purple-gold", pat_albedo_mix=0.45)
        tas = _tag_bonepaste(hinged_tassets(gid_l, p_resin, trim_paint=p_brass, lames=3, ease=0.025))
        items.append(_chn_compile(gid_l, "Blïtrit Damask Breeches & Bone-Paste Mothwing Tassets", "legs", [trw, tas], legged=True))

        gid_f = f"chn_{s}_mothwing_gilt_boots"
        sole_p = P("chn_moth_plum", 0.04, fabric="leather.cuir_bouilli")
        items.append(_chn_compile(gid_f, "Mothwing Ash-Resin & Brass Spear-Guard Boots", "feet", _tag_bonepaste(_proud_boots(gid_f, sole_p, p_resin, cuff_paint=p_brass))))

        gid_b = f"chn_{s}_mothwing_silken_mantle"
        cape_p = P("chn_imperial_purple", 0.04, [
            B("bottom", 0.0, 0.055, "chn_filigree_purple", "chn_ash_gold", "chn_amber_resin", 0.06),
        ], [PN(0.0, 1.0, "chn_damask_purple", "chn_ash_gold", "chn_imperial_purple", 0.22)], fabric="cloth.silk.shot")
        cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.08, cape_p, [trunk, plastron, gorget, belt]), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.48)
        items.append(_chn_compile(gid_b, "Mothwing Blïtrit & Brass-Filigree Silken Mantle", "back", [cp]))
        return items


def _tier_3_sunstep_tower_phalanx(s: str) -> List[Dict[str, Any]]:
    """3. `voth_sunstep_tower_phalanx` — Forged tin-bronze, brass, porphyry ichcahuipilli & Sunboll ecru."""
    with tier_sumptuary_scope("voth_sunstep_tower_phalanx"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_brz = P("chn_sunstep_bronze", 0.03, [
            B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.014, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_banner_solar", "chn_ash_gold", "chn_sunstep_bronze", 0.14)], fabric="armor.lamellar.bronze")
        p_brass = P("chn_ash_gold", 0.025, [B("bottom", 0.0, 0.008, "solid", "chn_obsidian")], fabric="metal.brass")
        p_crimson = P("chn_porphyry_red", 0.05, [
            B("bottom", 0.0, 0.040, "chn_banner_solar", "chn_ash_gold", "chn_porphyry_red", 0.05),
        ], fabric="cloth.quilted.diamond")

        gid_h = f"chn_{s}_sunstep_phalanx_helm"
        bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_brz, f_brow=0.645, ease=0.0185), pattern="voth/banner-solar", pat_albedo_mix=0.32)
        step_rim = _brow_band(gid_h + "_step_brow", p_brass, f0=0.645, f1=0.80, ease=0.0225)
        nape = _extrude_nape_guard_from_bowl(gid_h + "_lamellar_nape", bowl, p_brz, drop=0.070, flare=0.024)
        comb = crest(gid_h + "_step_comb", 0.030, p_brass, host_part=bowl)
        items.append(_chn_compile(gid_h, "Sunstep Stepped Tin-Bronze & Brass Phalanx Helm", "head", [bowl, step_rim, nape, comb], covers_hair=True))

        gid_t = f"chn_{s}_sunstep_lamellar_cuirass"
        trunk = _tag_pbr(
            torso_tube(gid_t + "_cuirass", TOP - 0.006, WAIST - 0.058, 0.023, p_brz, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
            pattern="voth/banner-solar", pat_albedo_mix=0.34,
        )
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson), pattern="voth/filigree-crimson", pat_albedo_mix=0.36)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        col = stand_collar(gid_t + "_col", p_brass, high=0.030)
        gorget = _proud_gorget(gid_t + "_gorget", 0.116, p_brass, [trunk], drop=0.094, v_point=0.024)
        plds = _proud_pauldrons(gid_t, p_brz, [trunk, gorget])
        belt = _proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.034, p_brass, [trunk])
        med = _centerline_medallion(gid_t + "_sunstep_boss", CHEST + 0.016, 0.035, p_brass, [trunk, gorget])
        items.append(_chn_compile(gid_t, "Sunstep Forged Tin-Bronze Lamellar Phalanx Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, med]))

        gid_g = f"chn_{s}_sunstep_bronze_gauntlets"
        items.append(_chn_compile(gid_g, "Sunstep Forged Tin-Bronze Phalanx Gauntlets", "gloves", _sealed_gloves(gid_g, p_brz, P("chn_obsidian", 0.04, fabric="leather.polished"), finger_paint=p_brass)))

        gid_l = f"chn_{s}_sunstep_stepped_greaves_trews"
        trw_p = P("chn_ichca_ecru", 0.05, [
            B("bottom", 0.0, 0.045, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_porphyry_red", 0.05),
        ], fabric="cloth.quilted")
        trw = _tucked_trousers(gid_l, trw_p, bag=0.008)
        tas = hinged_tassets(gid_l, p_brz, trim_paint=p_brass, lames=4, ease=0.025)
        items.append(_chn_compile(gid_l, "Sunstep Sunboll Quilted Trews & Bronze Tassets", "legs", [trw, tas], legged=True))

        gid_f = f"chn_{s}_sunstep_phalanx_sabatons"
        items.append(_chn_compile(gid_f, "Sunstep Bronze-Shod Temple Phalanx Sabatons", "feet", _proud_boots(gid_f, P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli"), p_brz, cuff_paint=p_brass)))

        gid_b = f"chn_{s}_sunstep_solar_pylon_pack"
        pad_pts, pm = _dorsal_pad(gid_b, p_crimson, host_torso=[trunk])
        pylon_lo, pc = _dorsal_box(gid_b + "_pylon_lo", pm, -0.03, 0.0, 0.16, 0.14, 0.054, p_brz)
        pylon_hi, _ = _dorsal_box(gid_b + "_pylon_hi", pm, 0.07, 0.0, 0.11, 0.09, 0.048, p_brass)
        disc = rosette(gid_b + "_apex_sun", pc + np.array([0.0, 0.028, 0.16]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.055, p_brass, n=16, thick=0.012, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Sunstep Tin-Bronze Pyramid Reliquary Pack", "back", _lock_dorsal([pad_pts, pylon_lo, pylon_hi, disc])))
        return items


def _tier_4_porte_elegant_sipahi(s: str) -> List[Dict[str, Any]]:
    """4. `voth_porte_elegant_sipahi` — Blïtrit cut-velvet, damascened brass & watered steel (0% 24k gold!)."""
    with tier_sumptuary_scope("voth_porte_elegant_sipahi"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_velvet = P("chn_imperial_purple", 0.04, [
            B("bottom", 0.0, 0.045, "chn_filigree_purple", "chn_ash_gold", "chn_imperial_purple", 0.05),
        ], [PN(0.0, 1.0, "chn_filigree_purple", "chn_ash_gold", "chn_imperial_purple", 0.18)], fabric="cloth.velvet.cut")
        p_brass = P("chn_ash_gold", 0.025, [B("bottom", 0.0, 0.008, "solid", "chn_deep_plum")], fabric="metal.brass")
        p_steel = P("chn_silver_bronze", 0.025, [
            B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.012, "solid", "chn_ash_gold"),
        ], fabric="metal.steel.brushed")

        gid_h = f"chn_{s}_porte_sipahi_chichak"
        bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_steel, f_brow=0.65, ease=0.0180), relief="watered_fluted")
        turban_coil = _tag_pbr(_brow_band(gid_h + "_velvet_coil", p_velvet, f0=0.65, f1=0.82, ease=0.024, flare=0.006), pattern="voth/filigree-purple", pat_albedo_mix=0.50)
        lobster = _extrude_nape_guard_from_bowl(gid_h + "_lobster_tail", bowl, p_brass, drop=0.074, flare=0.025)
        finial = crest(gid_h + "_finial", 0.024, p_brass, a0=-0.6, a1=0.8, host_part=bowl)
        items.append(_chn_compile(gid_h, "Sublime Porte Fluted Chichak & Blïtrit Velvet Coil", "head", [bowl, turban_coil, lobster, finial], covers_hair=True))

        gid_t = f"chn_{s}_porte_sipahi_kaftan_mail"
        trunk = _tag_pbr(
            torso_tube(gid_t + "_kaftan", TOP - 0.006, WAIST - 0.058, 0.021, p_velvet, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
            pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.52,
        )
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_velvet), pattern="voth/filigree-purple", pat_albedo_mix=0.46)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        col = stand_collar(gid_t + "_col", p_brass, high=0.030)
        gorget = _proud_gorget(gid_t + "_gorget", 0.110, p_steel, [trunk], drop=0.088, v_point=0.022)
        baldric = _proud_baldric(gid_t + "_baldric", p_brass, [trunk, gorget], width=0.050, clearance=0.0108)
        belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.032, p_brass, [trunk, baldric], clearance=0.0106)
        krug = _centerline_medallion(gid_t + "_krug_mirror", CHEST + 0.014, 0.038, p_steel, [trunk, gorget, baldric], boss_paint=p_brass)
        items.append(_chn_compile(gid_t, "Sublime Porte Blïtrit Velvet Kaftan & Krug Mirror-Gorget", "torso", [trunk, slvs, col, gorget, baldric, belt, krug]))

        gid_g = f"chn_{s}_porte_sipahi_bazuband"
        items.append(_chn_compile(gid_g, "Sublime Porte Brass-Damascened Bazuband Gauntlets", "gloves", _sealed_gloves(gid_g, p_brass, P("chn_deep_plum", 0.04, fabric="leather.polished"))))

        gid_l = f"chn_{s}_porte_sipahi_shalwar"
        shw_p = P("chn_imperial_purple", 0.04, [
            B("bottom", 0.0, 0.046, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.05),
        ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_ash_gold", "chn_imperial_purple", 0.14)], fabric="cloth.brocade.damask")
        trw = _tag_pbr(_tucked_trousers(gid_l, shw_p, ease=0.016, bag=0.018), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.48)
        items.append(_chn_compile(gid_l, "Sublime Porte Blïtrit-and-Brass Cavalry Shalwar", "legs", trw, legged=True))

        gid_f = f"chn_{s}_porte_sipahi_riding_boots"
        sole_p = P("chn_deep_plum", 0.04, fabric="leather.polished")
        shaft_p = P("chn_deep_plum", 0.04, [B("top", 0.0, 0.026, "solid", "chn_ash_gold")], fabric="leather.polished")
        items.append(_chn_compile(gid_f, "Sublime Porte Brass-Scroll Morocco Riding Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_brass, upturned_paint=p_brass)))

        gid_b = f"chn_{s}_porte_sipahi_velvet_cape"
        cp = _tag_pbr(_dorsal_cape(gid_b, core.WAIST - 0.12, p_velvet, [trunk, gorget, baldric, belt]), pattern="voth/filigree-purple", pat_albedo_mix=0.52)
        items.append(_chn_compile(gid_b, "Sublime Porte Blïtrit Velvet & Brass-Filigree Cape", "back", [cp]))
        return items


def _tier_5_porte_rect_janissary(s: str) -> List[Dict[str, Any]]:
    """5. `voth_porte_rect_janissary` — Keçe börk w/ brass kaşıklık, porphyry dolama & brass armor."""
    with tier_sumptuary_scope("voth_porte_rect_janissary"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_crimson_broc = P("chn_porphyry_red", 0.04, [
            B("bottom", 0.0, 0.046, "chn_filigree_crimson", "chn_ash_gold", "chn_porphyry_red", 0.05),
        ], [PN(0.0, 1.0, "chn_filigree_crimson", "chn_ash_gold", "chn_porphyry_red", 0.18)], fabric="cloth.brocade.damask")
        p_brass = P("chn_ash_gold", 0.03, [
            B("top", 0.0, 0.012, "solid", "chn_sunstep_bronze"),
            B("bottom", 0.0, 0.012, "solid", "chn_sunstep_bronze"),
        ], fabric="metal.brass")
        p_felt = P("chn_ash_white", 0.05, [B("bottom", 0.0, 0.024, "solid", "chn_porphyry_red")], fabric="cloth.felt.boiled")

        gid_h = f"chn_{s}_rect_janissary_bork"
        bowl = _spherical_skull_bowl(gid_h + "_bork_cap", p_felt, f_brow=0.65, ease=0.0190, crown_lift=0.020)
        brow = _brow_band(gid_h + "_kasiklik_band", p_brass, f0=0.65, f1=0.80, ease=0.023)
        yatirtma = _extrude_nape_guard_from_bowl(gid_h + "_yatirtma_flap", bowl, p_felt, drop=0.082, flare=0.020, span_cols=13)
        a, b, _, bk, _ = head_frame()
        spoon = rosette(gid_h + "_kasiklik", a + (b - a) * 0.78 - bk * 0.118, -bk, np.array([1.0, 0.0, 0.0]), 0.022, p_brass, n=12, thick=0.010, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "Palace Janissary Keche Börk & Brass Kashıklık", "head", [bowl, brow, yatirtma, spoon], covers_hair=True))

        gid_t = f"chn_{s}_rect_janissary_dolama"
        trunk = _tag_pbr(
            torso_tube(gid_t + "_dolama", TOP - 0.006, WAIST - 0.058, 0.022, p_crimson_broc, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
            pattern="voth/filigree-crimson", pat_albedo_mix=0.50,
        )
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson_broc), pattern="voth/filigree-crimson", pat_albedo_mix=0.45)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        col = stand_collar(gid_t + "_col", p_brass, high=0.030)
        gorget = _proud_gorget(gid_t + "_gorget", 0.115, p_brass, [trunk], drop=0.092, v_point=0.024)
        plds = _proud_pauldrons(gid_t, p_brass, [trunk, gorget])
        kusak_p = P("chn_imperial_purple", 0.05, [
            B("top", 0.0, 0.010, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.010, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.08)], fabric="cloth.brocade.damask")
        belt = _tag_pbr(_proud_belt(gid_t + "_kusak", WAIST - 0.042, WAIST + 0.034, kusak_p, [trunk]), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.45)
        buckle = _centerline_medallion(gid_t + "_buckle", WAIST - 0.004, 0.030, p_brass, [trunk, belt])
        items.append(_chn_compile(gid_t, "Palace Janissary Crimson-Filigree Dolama & Brass Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, buckle]))

        gid_g = f"chn_{s}_rect_janissary_bracers"
        items.append(_chn_compile(gid_g, "Palace Janissary Burnished-Brass Axe Bracers", "gloves", _sealed_gloves(gid_g, p_brass, P("chn_porphyry_red", 0.04, fabric="leather.cuir_bouilli"))))

        gid_l = f"chn_{s}_rect_janissary_potur"
        pot_p = P("chn_deep_plum", 0.05, [
            B("bottom", 0.0, 0.042, "chn_filigree_crimson", "chn_ash_gold", "chn_porphyry_red", 0.05),
        ], fabric="cloth.wool.fulled")
        trw = _tucked_trousers(gid_l, pot_p, ease=0.015, bag=0.016)
        tas = hinged_tassets(gid_l, p_brass, trim_paint=p_brass, lames=3, ease=0.025)
        items.append(_chn_compile(gid_l, "Palace Janissary Plum Potur & Brass Tassets", "legs", [trw, tas], legged=True))

        gid_f = f"chn_{s}_rect_janissary_yemeni_boots"
        items.append(_chn_compile(gid_f, "Palace Janissary Crimson & Brass March Boots", "feet", _proud_boots(gid_f, P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli"), p_crimson_broc, cuff_paint=p_brass)))

        gid_b = f"chn_{s}_rect_janissary_kit_pack"
        pad_pts, pm = _dorsal_pad(gid_b, p_crimson_broc, host_torso=[trunk])
        chest_box, pc = _dorsal_box(gid_b + "_chest", pm, -0.02, 0.0, 0.17, 0.18, 0.060, p_brass)
        bedroll = tube(gid_b + "_roll", [pc + np.array([-0.085, 0.010, 0.115]), pc + np.array([0.085, 0.010, 0.115])], 0.028, p_felt, n=12, rigid_joint="Spine2")
        seal = rosette(gid_b + "_seal", pc + np.array([0.0, 0.032, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.046, p_brass, n=14, thick=0.010, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Palace Janissary Brass-Bound Campaign Pack", "back", _lock_dorsal([pad_pts, chest_box, bedroll, seal])))
        return items


def _tier_6_porte_composite_archer(s: str) -> List[Dict[str, Any]]:
    """6. `voth_porte_composite_archer` — Shot-silk kemankeş tunic, cuir-bouilli siper & brass zihgir."""
    with tier_sumptuary_scope("voth_porte_composite_archer"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_silk = P("chn_lavender_silk", 0.04, [
            B("bottom", 0.0, 0.044, "chn_banner_lavender", "chn_ash_gold", "chn_deep_plum", 0.05),
        ], [PN(0.0, 1.0, "chn_damask_purple", "chn_ash_gold", "chn_lavender_silk", 0.16)], fabric="cloth.silk.shot")
        p_plum_lth = P("chn_deep_plum", 0.04, [
            B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.012, "solid", "chn_ash_gold"),
        ], fabric="leather.cuir_bouilli")
        p_brass = P("chn_ash_gold", 0.025, [B("top", 0.0, 0.008, "solid", "chn_sunstep_bronze")], fabric="metal.brass")

        gid_h = f"chn_{s}_kemankes_solak_cap"
        bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_cap", p_silk, f_brow=0.66, ease=0.0180, crown_lift=0.0175), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.48)
        diadem = _brow_band(gid_h + "_filigree_band", p_brass, f0=0.66, f1=0.79, ease=0.0215)
        nape = _extrude_nape_guard_from_bowl(gid_h + "_neck_silk", bowl, p_plum_lth, drop=0.058, flare=0.018, span_cols=15)
        items.append(_chn_compile(gid_h, "Imperial Kemankesh Solak Velvet-and-Brass Archer Cap", "head", [bowl, diadem, nape], covers_hair=True))

        gid_t = f"chn_{s}_kemankes_archer_kaftan"
        trunk = _tag_pbr(
            torso_tube(gid_t + "_tunic", TOP - 0.006, WAIST - 0.058, 0.020, p_silk, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
            pattern="voth/damask-purple-gold", pat_albedo_mix=0.42,
        )
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_silk), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.44)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        col = stand_collar(gid_t + "_col", p_brass, high=0.028)
        gorget = _proud_gorget(gid_t + "_string_guard", 0.110, p_plum_lth, [trunk], drop=0.090, v_point=0.020)
        baldric = _proud_baldric(gid_t + "_quiver_strap", p_brass, [trunk, gorget], width=0.048, clearance=0.0106)
        belt = _proud_belt(gid_t + "_belt", WAIST - 0.036, WAIST + 0.030, p_plum_lth, [trunk, baldric], clearance=0.0104)
        clasp = _centerline_medallion(gid_t + "_clasp", CHEST + 0.020, 0.028, p_brass, [trunk, gorget, baldric])
        items.append(_chn_compile(gid_t, "Imperial Kemankesh Shot-Silk Kaftan & Bowstring Guard", "torso", [trunk, slvs, col, gorget, baldric, belt, clasp]))

        gid_g = f"chn_{s}_kemankes_zihgir_guards"
        items.append(_chn_compile(gid_g, "Imperial Kemankesh Brass Zihgir & Plum-Leather Siper Bracers", "gloves", _sealed_gloves(gid_g, p_plum_lth, p_plum_lth, finger_paint=p_brass)))

        gid_l = f"chn_{s}_kemankes_silk_chalwar"
        trw = _tag_pbr(_tucked_trousers(gid_l, p_silk, ease=0.014, bag=0.014), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.44)
        items.append(_chn_compile(gid_l, "Imperial Kemankesh Shot-Silk Archer Chalwar", "legs", trw, legged=True))

        gid_f = f"chn_{s}_kemankes_soft_boots"
        items.append(_chn_compile(gid_f, "Imperial Kemankesh Supple Plum-Leather Archer Boots", "feet", _proud_boots(gid_f, P("chn_obsidian", 0.04, fabric="leather.polished"), p_plum_lth, cuff_paint=p_brass)))

        gid_b = f"chn_{s}_kemankes_tirkes_quiver"
        pad_pts, pm = _dorsal_pad(gid_b, p_plum_lth, host_torso=[trunk])
        sadak, _ = _dorsal_box(gid_b + "_sadak", pm, -0.03, -0.02, 0.13, 0.21, 0.048, p_plum_lth)
        q_bot = pm + np.array([-0.045, 0.028, -0.11])
        q_top = pm + np.array([0.065, 0.032, 0.12])
        quiver = tube(gid_b + "_tirkes", [q_bot, q_top], [0.030, 0.034], p_brass, n=12, rigid_joint="Spine2")
        arrows = [
            tube(
                f"{gid_b}_arrow_{ai}",
                [q_top + np.array([dx_a, 0.0, -0.02]), q_top + np.array([dx_a + 0.038, 0.005, 0.095])],
                [0.0045, 0.0055],
                P("chn_ash_white", 0.03, [B("top", 0.0, 0.024, "solid", "chn_porphyry_red")], fabric="plumage.feathers.raptor"),
                n=6, rigid_joint="Spine2",
            )
            for ai, dx_a in enumerate((-0.015, -0.005, 0.005, 0.015))
        ]
        items.append(_chn_compile(gid_b, "Imperial Kemankesh Brass-Bound Tirkesh Quiver & Sadak", "back", _lock_dorsal([pad_pts, sadak, quiver, arrows])))
        return items


def _tzintzun_sun_mask_and_plume(s: str) -> Dict[str, Any]:
    """Hero Head (`chn_{s}_tzintzun_sovereign_mask`): 24k Gold Face-Only Sun-Sovereign Mask & 17 Diamond-Blade Rays."""
    gid_h = f"chn_{s}_tzintzun_sovereign_mask"
    a, b, up, bk, left = head_frame()
    sc = float(np.linalg.norm(b - a)) / 0.232
    p_gold = P("chn_tzin_saffron", 0.014, [B("bottom", 0.0, 0.010, "solid", "chn_ash_gold")], fabric="metal.gold")
    p_void = P("chn_tzin_velvet", 0.010, fabric="stone.obsidian.pancake_flaked")
    parts_h: List[Any] = []

    c_nose_probe = a + (b - a) * 0.40
    h_nose = first_hit(c_nose_probe, -bk)
    d_nose = float(h_nose) if (h_nose is not None and 0.07 < h_nose < 0.16) else (0.112 * sc)
    face_ctr = a + (b - a) * 0.40 - bk * (d_nose + 0.010 * sc)

    def _mask_surface_pt(ang: float, r_sc: float) -> np.ndarray:
        sx, cz = math.sin(ang), math.cos(ang)
        t_chin = max(0.0, min(1.0, (-0.08 - cz) / 0.92))
        chin_narrow = 1.0 - 0.72 * (t_chin ** 1.32)
        t_crown = max(0.0, min(1.0, (cz - 0.35) / 0.65))
        crown_narrow = 1.0 - 0.16 * (t_crown ** 1.4)
        rx = 0.095 * sc * chin_narrow * crown_narrow * r_sc
        rz = 0.132 * sc * r_sc
        z_point = -0.018 * sc * (max(0.0, -cz) ** 2.6) * r_sc
        x_rel = (sx * rx) / max(0.095 * sc, 1e-6)
        z_rel = (cz * rz + z_point) / max(0.132 * sc, 1e-6)
        keel = 0.015 * sc * max(0.0, 1.0 - abs(x_rel) / 0.24) * (1.0 - 0.25 * (z_rel ** 2))
        brow_arch = 0.0045 * sc * math.exp(-(((z_rel - 0.24) / 0.14) ** 2)) * min(1.0, abs(x_rel) / 0.22)
        wrap_bk = (0.044 * (x_rel ** 2) + 0.014 * (z_rel ** 2)) * sc - keel - brow_arch - 0.008 * sc * (1.0 - r_sc ** 1.4)
        return face_ctr + left * (sx * rx) + up * (cz * rz + z_point) + bk * wrap_bk

    m_angs = np.linspace(-math.pi, math.pi, 48, endpoint=False)
    r_ring_scales = [0.02, 0.16, 0.32, 0.48, 0.64, 0.80, 0.93, 1.00, 1.03]
    Q_mask = np.array([[_mask_surface_pt(an, rs) for an in m_angs] for rs in r_ring_scales], dtype=np.float64)
    Q_mask[-1] += bk * (0.0075 * sc)
    mask_pt = Part(gid_h + "_visage_plate", Q_mask, True, ["body"] * len(r_ring_scales), p_gold, rigid_joint="Head")
    mask_pt.no_conform = True
    parts_h.append(mask_pt)

    gem_c = _mask_surface_pt(0.0, 0.50) - bk * (0.0025 * sc)
    dh, dw = 0.031 * sc, 0.0165 * sc
    d_bez = [[
        gem_c + up * (dh * r_s) - bk * (fwd * sc),
        gem_c + left * (dw * r_s) - bk * ((fwd - 0.001) * sc),
        gem_c - up * (dh * r_s) - bk * (fwd * sc),
        gem_c - left * (dw * r_s) - bk * ((fwd - 0.001) * sc),
    ] for r_s, fwd in ((0.68, 0.0015), (0.86, 0.0055), (1.04, 0.0045), (1.16, -0.0020))]
    bez_pt = Part(gid_h + "_third_eye_bezel", np.array(d_bez, dtype=np.float64), True, ["body"] * len(d_bez), p_gold, rigid_joint="Head")
    bez_pt.no_conform = True
    parts_h.append(bez_pt)

    d_core = [[
        gem_c + up * (dh * r_s) - bk * (fwd * sc),
        gem_c + left * (dw * r_s) - bk * (fwd * sc),
        gem_c - up * (dh * r_s) - bk * (fwd * sc),
        gem_c - left * (dw * r_s) - bk * (fwd * sc),
    ] for r_s, fwd in ((0.03, 0.0022), (0.50, 0.0024), (0.76, 0.0018))]
    core_pt = Part(gid_h + "_third_eye_void", np.array(d_core, dtype=np.float64), True, ["body"] * len(d_core), p_void, rigid_joint="Head")
    core_pt.no_conform = True
    parts_h.append(core_pt)

    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        eye_c = face_ctr + left * (sgn * 0.037 * sc) + up * (0.012 * sc) - bk * (0.0035 * sc)
        u_lat = left * sgn * math.cos(0.28) + up * math.sin(0.28)
        u_lat_n = u_lat / np.linalg.norm(u_lat)
        u_vrt = (-left * sgn * math.sin(0.28) + up * math.cos(0.28))
        u_vrt /= np.linalg.norm(u_vrt)
        ew, eh = 0.023 * sc, 0.0095 * sc
        e_angs = np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)

        def _eye_ring(r_s: float, fwd_m: float) -> List[np.ndarray]:
            pts_e = []
            for ea in e_angs:
                ca, sa = math.cos(ea), math.sin(ea)
                pinch = 1.0 - 0.32 * (ca ** 4)
                pts_e.append(eye_c + u_lat_n * (ca * ew * r_s) + u_vrt * (sa * eh * pinch * r_s) + bk * (0.006 * sc * ((ca * r_s) ** 2) - fwd_m * sc))
            return pts_e

        eb_pt = Part(f"{gid_h}_eye_bezel_{tag}", np.array([_eye_ring(rs, fw) for rs, fw in ((0.78, 0.0020), (0.96, 0.0052), (1.14, 0.0040), (1.24, -0.0025))], dtype=np.float64), True, ["body"] * 4, p_gold, rigid_joint="Head")
        eb_pt.no_conform = True
        ev_pt = Part(f"{gid_h}_eye_void_{tag}", np.array([_eye_ring(rs, fw) for rs, fw in ((0.04, 0.0024), (0.48, 0.0026), (0.84, 0.0022))], dtype=np.float64), True, ["body"] * 3, p_void, rigid_joint="Head")
        ev_pt.no_conform = True
        parts_h.extend([eb_pt, ev_pt])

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
            ray_len = (0.088 - 0.0032 * dk + (0.007 if (dk % 2 == 0) else 0.0)) * sc
            w0, d0 = (0.0155 - 0.0004 * dk) * sc, 0.0068 * sc
        R_ray = 6
        Q_ray = np.zeros((R_ray, 4, 3), dtype=np.float64)
        for ri in range(R_ray):
            u_r = ri / float(R_ray - 1)
            taper = max(0.04, (1.0 - u_r) ** 0.92)
            c_r = root_pt + r_dir * (ray_len * u_r)
            Q_ray[ri] = [c_r - n_perp * (d0 * taper), c_r + t_perp * (w0 * taper), c_r + n_perp * (d0 * taper), c_r - t_perp * (w0 * taper)]
        ray_pt = Part(f"{gid_h}_solar_ray_{k:02d}", Q_ray, True, ["body"] * R_ray, p_gold, rigid_joint="Head")
        ray_pt.no_conform = True
        parts_h.append(ray_pt)

    ent_h = _chn_compile(gid_h, "Tzintzun's Radiant 24k Sun-Sovereign Mask", "head", parts_h, covers_hair=False, covers_face=False)
    ent_h.pop("hide", None)
    ent_h.pop("hide_by", None)
    ent_h["hide_parts"] = ["Human.eyelashes01", "Human.eyelashes02"]
    ent_h["hides"] = ["Human.eyelashes01", "Human.eyelashes02"]
    return ent_h


def _tier_7_tzintzun_sun_sovereign(s: str) -> List[Dict[str, Any]]:
    """7. `tzintzun_sovereign` — 24k Gold Whitelisted Undying Sun Sovereign of Voth."""
    with tier_sumptuary_scope("tzintzun_sovereign"):
        TOP, CHEST, WAIST, CROTCH, KNEE, ANKLE = core.TOP, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_gold = P("chn_tzin_saffron", 0.016, [B("bottom", 0.0, 0.010, "solid", "chn_ash_gold")], fabric="metal.gold")
        p_gold_trim = P("chn_tzin_saffron", 0.018, [
            B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
            B("bottom", 0.0, 0.012, "solid", "chn_ash_gold"),
        ], fabric="metal.gold")
        p_velvet_blk = P("chn_tzin_velvet", 0.024, [B("bottom", 0.0, 0.016, "solid", "chn_tzin_saffron")], fabric="cloth.velvet.cut")
        p_sun_purple = P("chn_tzin_purple", 0.024, [
            B("bottom", 0.0, 0.036, "chn_banner_solar", "chn_tzin_saffron", "chn_tzin_purple", 0.04),
        ], [PN(0.0, 1.0, "chn_tzin_sunburst_purple", "chn_tzin_saffron", "chn_tzin_purple", 0.22)], fabric="cloth.brocade.damask")
        p_sun_crimson = P("chn_tzin_vermilion", 0.024, [
            B("bottom", 0.0, 0.036, "chn_kilim_star", "chn_tzin_saffron", "chn_tzin_crimson_dk", 0.04),
        ], [PN(0.0, 1.0, "chn_tzin_sunburst_crimson", "chn_tzin_saffron", "chn_tzin_vermilion", 0.22)], fabric="cloth.brocade.damask")
        p_chest_quarter = P("chn_tzin_purple", 0.024, [B("top", 0.0, 0.024, "solid", "chn_tzin_saffron")], [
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

        items.append(_tzintzun_sun_mask_and_plume(s))

        gid_t = f"chn_{s}_tzintzun_sovereign_regalia"
        z_top_safe = TOP - 0.012
        trunk = _tag_pbr(
            torso_tube(gid_t + "_tunic", z_top_safe, WAIST - 0.036, 0.021, p_chest_quarter, ease_bottom=0.019, n=52, rows=16, hull_from=CHEST + 0.02),
            pattern="_chn/vothic_royal_hem_tube", pat_albedo_mix=0.28,
        )
        slvs: List[Part] = []
        for side_s, slv_p, pat_rel in ((R, p_sun_crimson, "voth/kilim-star"), (L, p_sun_purple, "voth/banner-solar")):
            a_j, e_j, h_j = J(side_s + "Arm"), J(side_s + "ForeArm"), J(side_s + "Hand")
            sp = limb_tube(
                f"{gid_t}_slv_{side_s[0]}", None, None, 0.018, slv_p, n=28, rows=14,
                ease_end=0.0085, start_back=0.052, path=[a_j, e_j, e_j + (h_j - e_j) * 0.56],
                bvh=core.BVH_A, rmax=0.145, role="sleeve", side=side_s[0],
            )
            R_sl, C_sl = sp.P.shape[:2]
            p_angs = np.linspace(0.0, 2.0 * math.pi, C_sl, endpoint=False)
            for ri in range(1, R_sl - 1):
                u_s = ri / float(R_sl - 1)
                puff = 0.024 * (math.sin(math.pi * (u_s ** 0.82)) ** 1.15)
                ctr_s = sp.P[ri].mean(axis=0)
                dv = sp.P[ri] - ctr_s
                dn = np.maximum(np.linalg.norm(dv, axis=1, keepdims=True), 1e-6)
                sp.P[ri] = ctr_s + dv * ((dn + puff) / dn) * (1.0 + 0.045 * np.cos(p_angs * 8.0))[:, None]
            _tag_pbr(sp, pattern=pat_rel, pat_albedo_mix=0.24)
            slvs.append(sp)

        _pre_expand_trunk_for_sleeves(trunk, slvs)
        cowl = _proud_gorget(gid_t + "_black_cowl", 0.118, p_velvet_blk, [trunk], drop=0.100, v_point=0.036, clearance=0.0115)
        cowl.P[..., 2] = np.minimum(cowl.P[..., 2], TOP - 0.010)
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
            for dp in (
                rosette(f"{gid_t}_fibula_disc_{tag}", f_ctr, f_nrm, f_side, 0.044, p_gold_trim, n=16, thick=0.012),
                rosette(f"{gid_t}_fibula_boss_{tag}", f_ctr + f_nrm * 0.006, f_nrm, f_side, 0.025, p_gold, n=16, thick=0.010),
            ):
                dp.role = "band"
                dp.no_conform = True
                fibulae.append(dp)
            for ti, dx_t in enumerate((-0.010, 0.010)):
                t_top = f_ctr + np.array([dx_t, -0.004, -0.034])
                ts_pt = tube(f"{gid_t}_fib_tassel_{tag}_{ti}", [t_top, t_top + np.array([0.0, -0.001, -0.020]), t_top + np.array([0.0, -0.003, -0.068])], [0.0045, 0.0085, 0.0115], p_gold, n=8)
                ts_pt.role = "band"
                ts_pt.no_conform = True
                fibulae.append(ts_pt)

        z_skirt_top = WAIST - 0.018
        z_split_front = CROTCH - 0.035
        z_outer_hem = KNEE + 0.165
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
            u_a = ((ang_q % (2.0 * math.pi)) / (2.0 * math.pi)) * 64.0
            c0 = int(math.floor(u_a)) % 64
            c1 = (c0 + 1) % 64
            wa = u_a - math.floor(u_a)
            return (1.0 - wz) * ((1.0 - wa) * ref_P[r0, c0] + wa * ref_P[r0, c1]) + wz * ((1.0 - wa) * ref_P[r1, c0] + wa * ref_P[r1, c1])

        for tag_h, a_start, a_end, sk_paint, pat_rel in (
            ("L", 0.36 * math.pi, 0.90 * math.pi, p_sun_crimson, "voth/kilim-star"),
            ("R", 1.10 * math.pi, 1.64 * math.pi, p_sun_purple, "voth/banner-solar"),
        ):
            angs_h = np.linspace(a_start, a_end, C_sk)
            Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
            for cj, an in enumerate(angs_h):
                front_w = max(0.0, -math.cos(an)) ** 1.35
                z_bot_col = z_outer_hem + (z_split_front - z_outer_hem) * front_w
                for ri in range(R_sk):
                    v_r = ri / float(R_sk - 1)
                    zq = z_skirt_top + (z_bot_col - z_skirt_top) * v_r
                    pt_q = _interp_skirt_ring(zq, an)
                    c2_q = spine_at(min(zq, TOP))[:2]
                    dv2 = pt_q[:2] - c2_q
                    dn2 = max(float(np.hypot(dv2[0], dv2[1])), 1e-6)
                    flare_extra = (0.005 + 0.011 * (v_r ** 1.15)) * (0.25 if pt_q[1] > 0.02 else 1.0)
                    Q_sk[ri, cj, :2] = c2_q + dv2 * ((dn2 + flare_extra) / dn2)
                    Q_sk[ri, cj, 2] = zq
            sk_pt = _tag_pbr(Part(f"{gid_t}_surcoat_{tag_h}", Q_sk, False, ["body"] * R_sk, sk_paint, role="drape"), pattern=pat_rel, pat_albedo_mix=0.24)
            sk_pt.cloth = {"start": 2, "stiff": 0.85, "layer": 1}
            sk_pt.no_conform = True
            surcoat_halves.append(sk_pt)

        belt = _tag_pbr(_proud_belt(gid_t + "_royal_belt", WAIST - 0.050, WAIST + 0.052, p_belt_emerald, [trunk] + surcoat_halves, clearance=0.0115), pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.38)
        buckle = _centerline_medallion(gid_t + "_sun_buckle", WAIST + 0.002, 0.058, p_gold_trim, [trunk, belt], boss_paint=p_gold)
        stoles = [
            _tag_pbr(_open_front_stole(f"{gid_t}_front_stole_{tag}", p_stole_lappet, [trunk, belt] + surcoat_halves, WAIST - 0.038, KNEE + 0.145, hw_top=0.025, hw_bot=0.028, x_ctr=sgn * 0.038), pattern="_chn/ordinator_stole_open", pat_albedo_mix=0.48)
            for sgn, tag in ((-1.0, "R"), (1.0, "L"))
        ]
        items.append(_chn_compile(gid_t, "Tzintzun's Quartered Sun-Brocade Regalia, Cowl & Emerald Sash", "torso", [trunk, slvs, cowl, fibulae, surcoat_halves, belt, buckle, stoles]))

        gid_g = f"chn_{s}_tzintzun_sovereign_gauntlets"
        cuff_vam_p = P("chn_tzin_velvet", 0.022, [
            B("top", 0.0, 0.028, "solid", "chn_tzin_saffron"),
            B("bottom", 0.0, 0.022, "solid", "chn_tzin_saffron"),
        ], [PN(0.18, 0.82, "chn_inlay_jade_gold", "chn_tzin_saffron", "chn_tzin_velvet", 0.18)], fabric="leather.cuir_bouilli")
        hand_blk_p = P("chn_tzin_velvet", 0.022, [B("top", 0.0, 0.014, "solid", "chn_tzin_saffron")], fabric="leather.polished")
        items.append(_chn_compile(gid_g, "Tzintzun's Ceremonial Black & 24k Gold Vambrace Gauntlets", "gloves", _sealed_gloves(gid_g, cuff_vam_p, hand_blk_p, finger_paint=hand_blk_p, f0=0.42, ease=0.0165)))

        gid_l = f"chn_{s}_tzintzun_sovereign_shalwar"
        p_pelvis_q = P("chn_tzin_purple", 0.024, [], [
            PN(0.00, 0.50, "chn_tzin_sunburst_crimson", "chn_tzin_saffron", "chn_tzin_vermilion", 0.20),
            PN(0.50, 1.00, "chn_tzin_sunburst_purple", "chn_tzin_saffron", "chn_tzin_purple", 0.20),
        ], fabric="cloth.brocade.damask")
        z_boot_top = ANKLE + (KNEE - ANKLE) * 0.56
        shalwar_pts = list(trousers(gid_l, p_sun_purple, ease=0.018, ease_end=0.009, cuff=z_boot_top - 0.018, bag=0.046, rows=20, n=32))
        if shalwar_pts and shalwar_pts[0].P.ndim == 3 and shalwar_pts[0].P.shape[0] >= 2:
            shalwar_pts[0].P[0, :, 2] = np.maximum(shalwar_pts[0].P[0, :, 2], WAIST + 0.015)
        for pt in shalwar_pts:
            nm = getattr(pt, "name", "")
            if nm.endswith("_pelvis"):
                pt.paint = p_pelvis_q
                _tag_pbr(pt, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.20)
            elif nm.endswith("_L") or nm.endswith("_Left") or getattr(pt, "side", "") == "L":
                pt.paint = p_sun_crimson
                _tag_pbr(pt, pattern="voth/kilim-star", pat_albedo_mix=0.18)
            elif nm.endswith("_R") or nm.endswith("_Right") or getattr(pt, "side", "") == "R":
                pt.paint = p_sun_purple
                _tag_pbr(pt, pattern="voth/banner-solar", pat_albedo_mix=0.18)
            if not nm.endswith("_pelvis") and pt.P.ndim == 3:
                R_lg, C_lg = pt.P.shape[:2]
                l_angs = np.linspace(0.0, 2.0 * math.pi, C_lg, endpoint=False)
                for ri in range(1, R_lg - 1):
                    u_l = ri / float(R_lg - 1)
                    balloon = 0.036 * (math.sin(math.pi * (u_l ** 0.72)) ** 0.95)
                    blouse_drop = -0.018 * math.exp(-(((u_l - 0.88) / 0.09) ** 2))
                    ctr_l = pt.P[ri].mean(axis=0)
                    dv_l = pt.P[ri, :, :2] - ctr_l[:2]
                    dn_l = np.maximum(np.hypot(dv_l[:, 0], dv_l[:, 1]), 1e-6)
                    medial_damp = np.where(pt.P[ri, :, 0] * ctr_l[0] < (abs(ctr_l[0]) * 0.45), 0.42, 1.0)
                    scale_l = ((dn_l + balloon * medial_damp) / dn_l) * (1.0 + 0.042 * np.cos(l_angs * 10.0) * math.sin(math.pi * u_l))
                    pt.P[ri, :, 0] = ctr_l[0] + dv_l[:, 0] * scale_l
                    pt.P[ri, :, 1] = ctr_l[1] + dv_l[:, 1] * scale_l
                    pt.P[ri, :, 2] += blouse_drop
        items.append(_chn_compile(gid_l, "Tzintzun's Counterchanged Sunburst Harem Shalwar", "legs", shalwar_pts, legged=True))

        gid_f = f"chn_{s}_tzintzun_sovereign_boots"
        sole_blk = P("chn_tzin_velvet", 0.025, [B("top", 0.0, 0.010, "solid", "chn_tzin_saffron")], fabric="leather.cuir_bouilli")
        shaft_blk = P("chn_tzin_velvet", 0.022, [
            B("top", 0.0, 0.030, "solid", "chn_tzin_saffron"),
            B("bottom", 0.0, 0.016, "solid", "chn_tzin_saffron"),
        ], [PN(0.46, 0.54, "solid", "chn_tzin_saffron", "chn_tzin_velvet", 0.02)], fabric="leather.polished")
        boot_pts = _proud_boots(gid_f, sole_blk, shaft_blk, cuff_paint=p_gold_trim, top=0.58, ease_top=0.0145)
        for s_tag, s_full in (("L", "Left"), ("R", "Right")):
            sh_pt = next((bp for bp in boot_pts if getattr(bp, "name", "").endswith(f"_shaft_{s_tag}")), None)
            if sh_pt is not None and sh_pt.P.ndim == 3:
                ring_b = sh_pt.P[max(1, int(sh_pt.P.shape[0] * 0.18))]
                p_med = ring_b[int(np.argmin(ring_b[:, 1]))].copy()
                p_med[1] -= 0.005
                med_b = rosette(f"{gid_f}_shin_sun_{s_tag}", p_med, np.array([0.0, -1.0, 0.08]), np.array([1.0, 0.0, 0.0]), 0.024, p_gold, n=12, thick=0.008, rigid_joint=s_full + "Leg")
                med_b.role = "cuff"
                med_b.side = s_tag
                med_b.no_conform = True
                boot_pts.append(med_b)
        items.append(_chn_compile(gid_f, "Tzintzun's Star-Medallion Black & 24k Gold Greave-Boots", "feet", boot_pts))

        gid_b = f"chn_{s}_tzintzun_sovereign_cloak"
        cloak_p = P("chn_tzin_velvet", 0.024, [
            B("bottom", 0.0, 0.074, "chn_tzin_cloak_hem", "chn_tzin_saffron", "chn_tzin_velvet", 0.04),
            B("top", 0.0, 0.024, "solid", "chn_tzin_saffron"),
        ], [
            PN(0.00, 0.065, "chn_banner_solar", "chn_tzin_saffron", "chn_tzin_velvet", 0.08),
            PN(0.935, 1.00, "chn_banner_solar", "chn_tzin_saffron", "chn_tzin_velvet", 0.08),
        ], fabric="cloth.velvet.cut")
        cp = _dorsal_cape(gid_b, ANKLE + (KNEE - ANKLE) * 0.62, cloak_p, [trunk, cowl, belt] + surcoat_halves + shalwar_pts)
        _tag_pbr(cp, relief="pleated_hakama")
        items.append(_chn_compile(gid_b, "Tzintzun's Calf-Sweeping Black Velvet & Solar-Gold Cloak", "back", [cp]))
        return items


def _tier_8_tzintzun_nephew_decadent(s: str) -> List[Dict[str, Any]]:
    """8. `tzintzun_nephew_decadent` — Tlacaelel, Tzintzun's Decadent Temple-Prince Nephew."""
    with tier_sumptuary_scope("tzintzun_nephew_decadent"):
        TOP, SHOULDER, WAIST, CROTCH, KNEE, ANKLE = core.TOP, core.SHOULDER, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_tat = P("chn_dec_woad", 0.02, [], [PN(0.0, 1.0, "solid", "chn_dec_woad", "chn_dec_woad", 0.02)], fabric="cloth.cotton.coarse")
        p_indigo = P("chn_dec_indigo", 0.020, [B("bottom", 0.0, 0.014, "solid", "chn_dec_ant_gold")], fabric="cloth.silk")
        p_indigo_plain = P("chn_dec_indigo", 0.018, fabric="cloth.silk")
        p_usekh = P("chn_tzin_saffron", 0.018, [
            B("top", 0.0, 0.010, "solid", "chn_tzin_saffron"),
            B("bottom", 0.0, 0.010, "solid", "chn_tzin_saffron"),
        ], [PN(0.0, 1.0, "chn_inlay_jade_gold", "chn_tzin_saffron", "chn_jade_inlay", 0.25)], fabric="metal.gold")
        p_ant_gold = P("chn_dec_ant_gold", 0.018, [
            B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
            B("bottom", 0.0, 0.012, "solid", "chn_sunstep_bronze"),
        ], [PN(0.0, 1.0, "chn_relief_ancestors", "chn_solar_gold", "chn_sunstep_bronze", 0.24)], fabric="metal.gold")
        p_gold_bright = P("chn_tzin_saffron", 0.014, fabric="metal.gold")
        p_crimson_gem = P("chn_porphyry_red", 0.014, fabric="beads.glass")
        p_plum_rib = P("chn_dec_plum_rib", 0.020, [B("bottom", 0.0, 0.014, "solid", "chn_dec_ant_gold")], fabric="cloth.silk")

        gid_h = f"chn_{s}_decadent_stripes_tattoo"
        tat_shell = _head_tattoo_shell(gid_h + "_stripes", p_tat, "_chn/decadent_cranial_tattoo", offset_m=0.0022, metallic=0.0, roughness=0.76)
        items.append(_chn_compile(gid_h, "Decadent Prince's Woad-and-Blïtrit Cranial & Cheek Stripes", "head", [tat_shell], covers_hair=True, covers_face=False, bare_skin_keep=True))

        gid_t = f"chn_{s}_decadent_asymmetric_stole"
        z_top_safe = TOP - 0.013
        usekh = _proud_gorget(gid_t + "_usekh", 0.118, p_usekh, [], drop=0.098, v_point=0.026, clearance=0.0065)
        usekh.P[..., 2] = np.minimum(usekh.P[..., 2], z_top_safe - 0.004)
        _tag_pbr(usekh, pattern="_chn/decadent_usekh_collar", pat_albedo_mix=0.94, pat_normal_mix=0.85, pat_rep_u=1.0, pat_rep_v=1.0, metallic=0.52, roughness=0.24)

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
                z_q = min(z_top_safe, z_r - 0.018 * (max(0.0, -math.cos(an)) ** 1.6) * ur)
                ro = np.array([c2_cw[0], c2_cw[1], z_q], dtype=np.float64) + d_xy * 0.28
                hit = first_hit(ro, -d_xy, maxd=0.26, bvh=core.BVH_T)
                r_sk = (0.28 - float(hit)) if (hit is not None and 0.035 < float(hit) < 0.25) else 0.078
                pt_cw = np.array([c2_cw[0], c2_cw[1], z_q]) + d_xy * (r_sk + pleat_sw)
                x_lim_cw = abs(float(J("LeftArm")[0])) - 0.008
                if abs(pt_cw[0]) > x_lim_cw:
                    pt_cw[0] = math.copysign(x_lim_cw, pt_cw[0])
                Q_cowl[ri, cj] = pt_cw
        cowl_pt = _tag_pbr(Part(gid_t + "_neck_cowl", Q_cowl, True, ["body"] * R_cw, p_indigo, role="band"), pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.0, pat_rep_v=1.0)
        cowl_pt.no_conform = True

        cowl_surf = _dense_surface_pts([usekh, cowl_pt])
        z_idol = z_top_safe - 0.048
        y_idol = -0.118
        if cowl_surf is not None:
            m_id = (np.abs(cowl_surf[:, 0]) <= 0.022) & (np.abs(cowl_surf[:, 2] - z_idol) <= 0.025) & (cowl_surf[:, 1] < -0.02)
            if m_id.any():
                y_idol = float(np.percentile(cowl_surf[m_id, 1], 6))
        p_idol = np.array([0.0, y_idol - 0.008, z_idol], dtype=np.float64)
        idol_parts: List[Part] = [
            rosette(gid_t + "_idol_head", p_idol + np.array([0.0, -0.002, 0.015]), np.array([0.0, -1.0, 0.12]), np.array([1.0, 0.0, 0.0]), 0.013, p_gold_bright, n=12, thick=0.009),
            tube(gid_t + "_idol_wings", [p_idol + np.array([-0.022, 0.001, 0.004]), p_idol + np.array([0.0, -0.003, 0.006]), p_idol + np.array([0.022, 0.001, 0.004])], [0.0068, 0.0090, 0.0068], p_gold_bright, n=8),
        ]
        for sgn_i, tg_i in ((-1.0, "R"), (1.0, "L")):
            idol_parts.append(tube(f"{gid_t}_idol_leg_{tg_i}", [p_idol + np.array([sgn_i * 0.004, -0.002, 0.002]), p_idol + np.array([sgn_i * 0.012, -0.004, -0.026])], [0.0072, 0.0055], p_gold_bright, n=8))
        for ip in idol_parts:
            ip.role = "band"
            ip.no_conform = True

        r_wing = pauldron(gid_t + "_r_wing_cap", R, p_indigo, reach=0.25, ease=0.032, flare_end=1.42, span=1.88, rows=9, n=22)
        for ri in range(r_wing.P.shape[0]):
            u_rw = ri / float(r_wing.P.shape[0] - 1)
            r_wing.P[ri, :, 0] -= 0.020 * math.sin(math.pi * u_rw) + 0.028 * u_rw
            r_wing.P[ri, :, 2] += 0.020 * math.sin(math.pi * (1.0 - 0.65 * u_rw))
        r_wing.P[..., 2] = np.minimum(r_wing.P[..., 2], z_top_safe)
        r_wing.role = "pauldron"
        r_wing.no_conform = True
        _tag_pbr(r_wing, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=1.5, pat_rep_v=1.0, relief="pleated_hakama")

        diag_sash = _proud_baldric(gid_t + "_diag_toga", p_indigo, [usekh], width=0.205, clearance=0.015, high_ang=1.52 * math.pi)
        _tag_pbr(diag_sash, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.0, pat_rep_v=1.0, relief="pleated_hakama")

        belt = _tag_pbr(_proud_belt(gid_t + "_corset_belt", WAIST - 0.044, WAIST + 0.046, p_ant_gold, [diag_sash], clearance=0.011), pattern="voth/inlay-jade-gold", pat_albedo_mix=0.22, metallic=0.92, roughness=0.28)
        med = _centerline_medallion(gid_t + "_belt_bezel", WAIST + 0.001, 0.044, p_gold_bright, [diag_sash, belt], boss_paint=p_crimson_gem)
        items.append(_chn_compile(gid_t, "Decadent Prince's One-Shoulder Blïtrit Silk Drape & Inlaid Solar Collar", "torso", [usekh, cowl_pt, idol_parts, r_wing, diag_sash, belt, med], open_torso=True))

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
        rw_cuff = sleeve(f"{gid_g}_wrist_gold_R", R, p_gold_bright, f0=0.91, f1=0.96, ease=0.0045, flare=0.0, rows=4, n=20)
        rw_cuff.role = "cuff"
        rw_cuff.side = "R"
        ring_parts.append(rw_cuff)
        items.append(_chn_compile(gid_g, "Decadent Prince's Gold-Ringed Bare Hands", "gloves", ring_parts, bare_skin_keep=True))

        gid_l = f"chn_{s}_decadent_hieroglyph_skirt"
        robed = _robed_salvar_legs(gid_l, p_indigo_plain, p_indigo, 0.056, flare=0.140)
        _tag_pbr(robed, pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.0, pat_rep_v=2.0, relief="pleated_hakama")
        gold_stole = _tag_pbr(
            _open_front_stole(gid_l + "_glyph_stole", p_ant_gold, robed, WAIST - 0.036, 0.062, hw_top=0.072, hw_bot=0.088),
            pattern="_chn/decadent_gold_stole", pat_albedo_mix=0.92, pat_normal_mix=0.88, pat_rep_u=1.0, pat_rep_v=1.0, metallic=0.92, roughness=0.26,
        )
        ribbons = [
            _open_front_stole(f"{gid_l}_plum_ribbon_{tg_r}", p_plum_rib, robed, WAIST - 0.034, KNEE + 0.16, hw_top=0.013, hw_bot=0.015, x_ctr=sgn_r * 0.082, clearance=0.016)
            for sgn_r, tg_r in ((-1.0, "R"), (1.0, "L"))
        ]
        items.append(_chn_compile(gid_l, "Decadent Prince's Pleated Blïtrit Skirt & Vothic-Script Gold Stole", "legs", [robed, gold_stole, ribbons], legged=True))

        gid_f = f"chn_{s}_decadent_temple_sandals"
        items.append(_chn_compile(gid_f, "Decadent Prince's Gilded Vothic Platform Temple Sandals", "feet", _temple_platform_sandals(gid_f, p_ant_gold, p_gold_bright), bare_skin_keep=True))

        gid_b = f"chn_{s}_decadent_silk_train"
        train = _tag_pbr(_dorsal_cape(gid_b, ANKLE + 0.08, p_indigo, [cowl_pt, diag_sash, belt] + robed), pattern="_chn/decadent_indigo_silk", pat_albedo_mix=0.92, pat_rep_u=2.0, pat_rep_v=2.0, relief="pleated_hakama")
        items.append(_chn_compile(gid_b, "Decadent Prince's Asymmetric Blïtrit Silk Toga Train", "back", [train]))
        return items


def _tier_9_tzintzun_nephew_brutal(s: str) -> List[Dict[str, Any]]:
    """9. `tzintzun_nephew_brutal` — Xolotl, Tzintzun's Brutal Pit-Prince Nephew."""
    with tier_sumptuary_scope("tzintzun_nephew_brutal"):
        TOP, SHOULDER, CHEST, WAIST, CROTCH, KNEE, ANKLE = core.TOP, core.SHOULDER, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_bru_tat = P("chn_bru_silver_tat", 0.02, [], [PN(0.0, 1.0, "solid", "chn_bru_silver_tat", "chn_bru_scale_gold", 0.02)], fabric="cloth.cotton.coarse")
        p_scale_tat = P("chn_bru_scale_gold", 0.02, [], [PN(0.0, 1.0, "solid", "chn_bru_scale_gold", "chn_bru_silver_tat", 0.02)], fabric="cloth.cotton.coarse")
        p_coil_gold = P("chn_bru_coil_gold", 0.016, fabric="metal.gold")
        p_bone = P("chn_bru_cord_bone", 0.022, fabric="shell.nacre")
        p_obs_vest = P("chn_bru_obsidian", 0.016, [B("bottom", 0.0, 0.008, "solid", "chn_bru_coil_gold")], fabric="cloth.wool.fulled")
        p_char_bronze = P("chn_bru_char_bronze", 0.020, [
            B("top", 0.0, 0.010, "solid", "chn_bru_coil_gold"),
            B("bottom", 0.0, 0.010, "solid", "chn_bru_coil_gold"),
        ], fabric="metal.bronze")
        p_lame_obs = P("chn_bru_obsidian", 0.016, fabric="armor.lamellar.urushi")
        p_linen = P("chn_bru_ash_linen", 0.025, [], [PN(0.0, 1.0, "solid", "chn_bru_ash_linen", "chn_bru_ash_dark", 0.02)], fabric="cloth.linen.sea")
        p_shin = P("chn_bru_ash_dark", 0.028, [B("top", 0.0, 0.012, "solid", "chn_bru_ash_linen")], fabric="cloth.cotton.coarse")

        gid_h = f"chn_{s}_brutal_scar_tattoos"
        face_shell = _head_tattoo_shell(gid_h + "_contours", p_bru_tat, "_chn/brutal_face_tattoo", offset_m=0.0022, metallic=0.72, roughness=0.30)
        head_parts: List[Part] = [face_shell]
        a_h, b_h, up_h, bk_h, left_h, _, f_eyes_h, f_brow_h, _, _ = head_landmarks_exact()
        a_h, b_h = a_h.copy(), b_h.copy()
        a_h[0] = b_h[0] = 0.0
        fb_h = max(float(f_brow_h), float(f_eyes_h) + 0.11, 0.63)
        c_cran_h = a_h + (b_h - a_h) * fb_h
        for r_tag, az_s, phi_fracs in (
            ("C", 0.0, (0.06, 0.16, 0.27, 0.38, 0.49)),
            ("L", 0.155 * math.pi, (0.09, 0.20, 0.31, 0.42)),
            ("R", -0.155 * math.pi, (0.09, 0.20, 0.31, 0.42)),
        ):
            for si, pf_k in enumerate(phi_fracs):
                phi_s = pf_k * math.pi
                d_hor = -bk_h * math.cos(az_s) + left_h * math.sin(az_s)
                d_s = d_hor * math.cos(phi_s) + up_h * math.sin(phi_s)
                d_s /= max(float(np.linalg.norm(d_s)), 1e-9)
                t_in = first_hit(c_cran_h + d_s * 0.25, -d_s, maxd=0.22)
                r_sk = (0.25 - float(t_in)) if (t_in is not None and 0.048 < (0.25 - float(t_in)) < 0.165) else 0.102
                st_pt = blob(f"{gid_h}_stud_{r_tag}_{si}", c_cran_h + d_s * (r_sk + 0.0038), (0.0095, 0.0065, 0.0095), p_coil_gold, n=10, rows=5, out=d_s, rigid_joint="Head")
                st_pt.no_conform = True
                head_parts.append(st_pt)
        items.append(_chn_compile(gid_h, "Brutal Prince's Gold-Studded Cranium & Facial Contour Tattoos", "head", head_parts, covers_hair=True, covers_face=False, bare_skin_keep=True))

        gid_t = f"chn_{s}_brutal_obsidian_vest"
        z_top_safe = TOP - 0.013
        pec_scales = _skin_flush_patch_cyl(gid_t + "_pec_scales", z_top_safe - 0.002, CHEST - 0.018, 0.64 * math.pi, 1.36 * math.pi, 14, 26, p_scale_tat, "_chn/brutal_chest_scales", offset_m=0.0022, metallic=0.68, roughness=0.32)
        back_scales = _skin_flush_patch_cyl(gid_t + "_spine_scales", z_top_safe - 0.010, CHEST - 0.030, -0.28 * math.pi, 0.28 * math.pi, 12, 18, p_scale_tat, "_chn/brutal_chest_scales", offset_m=0.0022, metallic=0.68, roughness=0.32)
        arm_tats: List[Part] = []
        for side_full, s_tag in (("Left", "L"), ("Right", "R")):
            ja, je, jh = J(f"{side_full}Arm"), J(f"{side_full}ForeArm"), J(f"{side_full}Hand")
            arm_tats.append(_skin_flush_limb_band(f"{gid_t}_upper_tat_{s_tag}", ja + (je - ja) * 0.14, ja + (je - ja) * 0.90, 0.0, 1.94 * math.pi, 12, 22, p_bru_tat, "_chn/brutal_arm_spirals", side_char=s_tag, offset_m=0.0022, metallic=0.66, roughness=0.33))
            f_end_fa = 0.50 if s_tag == "L" else 0.80
            arm_tats.append(_skin_flush_limb_band(f"{gid_t}_fore_tat_{s_tag}", je + (jh - je) * 0.06, je + (jh - je) * f_end_fa, 0.0, 1.94 * math.pi, 10, 20, p_bru_tat, "_chn/brutal_arm_spirals", side_char=s_tag, offset_m=0.0022, metallic=0.66, roughness=0.33))

        ab_wrap = _tag_pbr(torso_tube(gid_t + "_ab_wrap", CHEST - 0.088, WAIST + 0.008, 0.013, p_linen, ease_bottom=0.012, n=44, rows=8), pattern="_chn/vothic_dhelv_prayer", pat_albedo_mix=0.72)

        R_vs, C_vs = 12, 28
        Q_vest = np.zeros((R_vs, C_vs, 3), dtype=np.float64)
        x_acrom_b = abs(float(J("LeftArm")[0]))
        for ri in range(R_vs):
            ur = ri / float(R_vs - 1)
            zq = z_top_safe + ((WAIST - 0.008) - z_top_safe) * ur
            c2_v = spine_at(max(zq, WAIST - 0.05))[:2]
            gap_half = (0.35 * (1.0 - ur ** 1.25) + 0.05) * math.pi
            angs_v = np.linspace(-math.pi + gap_half, math.pi - gap_half, C_vs)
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

        belt_b = _proud_belt(gid_t + "_gladiator_belt", WAIST - 0.052, WAIST + 0.054, p_char_bronze, [ab_wrap], clearance=0.018)
        lotus_med = _centerline_medallion(gid_t + "_lotus_boss", WAIST + 0.002, 0.054, p_char_bronze, [ab_wrap, belt_b], boss_paint=p_coil_gold)
        items.append(_chn_compile(gid_t, "Brutal Prince's Sharp-Shouldered Obsidian Vest, Scale Tattoos & Sacrificial Belt", "torso", [pec_scales, back_scales, arm_tats, ab_wrap, vest_pt, belt_b, lotus_med], open_torso=True))

        gid_g = f"chn_{s}_brutal_coil_gauntlets"
        gaunt_parts: List[Part] = []
        for ci_r, f_mid in enumerate((0.55, 0.625, 0.70, 0.775, 0.85, 0.925)):
            coil = sleeve(f"{gid_g}_coil_L_{ci_r}", L, p_coil_gold, f0=f_mid - 0.032, f1=f_mid + 0.032, ease=0.011, flare=0.0, rows=5, n=24)
            for ri_c in (1, 2, 3):
                ctr_c = coil.P[ri_c].mean(axis=0)
                dv_c = coil.P[ri_c] - ctr_c
                dn_c = np.maximum(np.linalg.norm(dv_c, axis=1, keepdims=True), 1e-6)
                coil.P[ri_c] = ctr_c + dv_c * ((dn_c + (0.0075 if ri_c == 2 else 0.0045)) / dn_c)
            coil.role = "cuff"
            coil.side = "L"
            coil.no_conform = True
            gaunt_parts.append(coil)
        rcoil = sleeve(f"{gid_g}_cuff_R", R, p_coil_gold, f0=0.88, f1=0.955, ease=0.010, flare=0.0, rows=5, n=24)
        rcoil.role = "cuff"
        rcoil.side = "R"
        rcoil.no_conform = True
        gaunt_parts.append(rcoil)
        for s_full, s_tag in (("Left", "L"), ("Right", "R")):
            jh, jm1, ji1, jp1 = J(f"{s_full}Hand"), J(f"{s_full}HandMiddle1"), J(f"{s_full}HandIndex1"), J(f"{s_full}HandPinky1")
            u_fng = (jm1 - jh) / max(float(np.linalg.norm(jm1 - jh)), 1e-6)
            u_acr = (ji1 - jp1) / max(float(np.linalg.norm(ji1 - jp1)), 1e-6)
            n_dors = np.cross(u_fng, u_acr) * (1.0 if s_tag == "L" else -1.0)
            n_dors /= max(float(np.linalg.norm(n_dors)), 1e-6)
            if (s_tag == "L" and n_dors[0] < 0.0) or (s_tag == "R" and n_dors[0] > 0.0):
                n_dors = -n_dors
            p_dors = jh + (jm1 - jh) * 0.52 + n_dors * 0.019
            dp = rosette(f"{gid_g}_dorsal_plate_{s_tag}", p_dors, n_dors, u_fng, 0.028, p_char_bronze, n=14, thick=0.006, rigid_joint=f"{s_full}Hand")
            dp.no_conform = True
            gaunt_parts.append(dp)
        items.append(_chn_compile(gid_g, "Brutal Prince's Stacked Gold-Bronze Coil-Bracer & Gauntlets", "gloves", gaunt_parts, bare_skin_keep=True))

        gid_l = f"chn_{s}_brutal_lame_tattered_kilt"
        pelvis_brief = torso_tube(gid_l + "_pelvis_brief", WAIST + 0.010, CROTCH + 0.014, 0.013, p_obs_vest, n=40, rows=6)
        R_sk, C_sk = 20, 44
        Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
        sk_angs = np.linspace(-0.78 * math.pi, 0.78 * math.pi, C_sk)
        ref_sk = torso_tube(gid_l + "_ref", WAIST - 0.012, 0.088, 0.020, p_obs_vest, ease_bottom=0.048, hang_from=WAIST, flare=0.115, n=64, rows=R_sk)
        for ri in range(R_sk):
            vr = ri / float(R_sk - 1)
            for cj, an in enumerate(sk_angs):
                u_a = ((an % (2.0 * math.pi)) / (2.0 * math.pi)) * 64.0
                c0, c1 = int(math.floor(u_a)) % 64, (int(math.floor(u_a)) + 1) % 64
                wa = u_a - math.floor(u_a)
                pt_r = (1.0 - wa) * ref_sk.P[ri, c0] + wa * ref_sk.P[ri, c1]
                c2_r = spine_at(max(float(pt_r[2]), CROTCH))[:2]
                dv2 = pt_r[:2] - c2_r
                dn2 = max(float(np.hypot(dv2[0], dv2[1])), 1e-6)
                Q_sk[ri, cj, :2] = c2_r + dv2 * ((dn2 + 0.008 + 0.010 * math.cos(cj * 1.35) * min(1.0, vr / 0.25)) / dn2)
                Q_sk[ri, cj, 2] = pt_r[2]
        obs_skirt = _tag_pbr(Part(gid_l + "_tattered_skirt", Q_sk, False, ["body"] * R_sk, p_obs_vest, role="drape"), pattern="_chn/brutal_tattered_obsidian", allow_cutout=True, alpha_cut=0.45, pat_albedo_mix=0.95, pat_normal_mix=0.80, pat_rep_u=2.0, pat_rep_v=1.0)
        obs_skirt.cloth = {"start": 2, "stiff": 0.84, "layer": 1}
        obs_skirt.no_conform = True

        linen_hang = _tag_pbr(_open_front_stole(gid_l + "_bandage_hang", p_linen, [pelvis_brief], WAIST - 0.030, 0.165, hw_top=0.094, hw_bot=0.110, clearance=0.018), pattern="_chn/brutal_linen_bandage", allow_cutout=True, alpha_cut=0.45, pat_albedo_mix=0.96, pat_normal_mix=0.88, roughness=0.84, metallic=0.0)
        ln_surf = _dense_surface_pts([linen_hang])
        lame_parts: List[Part] = []
        n_lames = 9
        z_lm_top, z_lm_bot = WAIST - 0.052, KNEE + 0.065
        lame_step = (z_lm_top - z_lm_bot) / float(n_lames)
        for li in range(n_lames):
            z_hi_l = z_lm_top - li * lame_step
            z_lo_l = z_hi_l - lame_step * 1.10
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
                    Q_lm[ri_l, cj_l] = [xl_q, yl_f - 0.024 - 0.003 * (ri_l / 2.0) + 0.009 * (uc_l * uc_l), zl_q]
            lm_sol = pf.solidify_plate_grid(f"{gid_l}_lame_{li:02d}", Q_lm, p_lame_obs, thick=0.0045, rim_lip=0.0018, role="drape", no_conform=True)
            lm_sol._solidified_open_cols = 9
            _tag_pbr(lm_sol, roughness=0.24, metallic=0.12)
            lame_parts.append(lm_sol)
        items.append(_chn_compile(gid_l, "Brutal Prince's Obsidian-Lame Apron, Bandage Stole & Ragged War-Skirt", "legs", [pelvis_brief, obs_skirt, linen_hang, lame_parts], legged=False))

        gid_f = f"chn_{s}_brutal_shin_wraps"
        shin_pts: List[Part] = []
        for s_full, s_tag in (("Left", "L"), ("Right", "R")):
            jl, jf = J(f"{s_full}Leg"), J(f"{s_full}Foot")
            sw = limb_tube(f"{gid_f}_wrap_{s_tag}", None, None, 0.0085, p_shin, n=24, rows=10, ease_end=0.0075, path=[jl + (jf - jl) * 0.56, jl + (jf - jl) * 0.95], bvh=core.BVH, rmax=0.095, role="cuff", side=s_tag)
            _tag_pbr(sw, relief="pleated_hakama", roughness=0.86, metallic=0.0)
            shin_pts.append(sw)
        items.append(_chn_compile(gid_f, "Brutal Prince's Ash-Cloth Shin Bindings & Bare Feet", "feet", shin_pts, bare_skin_keep=True))

        gid_b = f"chn_{s}_brutal_back_vest_tattoos"
        back_stole = _tag_pbr(_dorsal_cape(gid_b, WAIST - 0.08, p_obs_vest, [vest_pt, belt_b]), pattern="_chn/brutal_tattered_obsidian", allow_cutout=True, alpha_cut=0.45, pat_albedo_mix=0.94, pat_normal_mix=0.80)
        items.append(_chn_compile(gid_b, "Brutal Prince's Dorsal Tattered Obsidian War-Mantle", "back", [back_stole]))
        return items


# ===========================================================================================================
# 4. FIFTEEN PORTED LEGACY CHICHANI TIERS (`chn_{m,f}_*`, 100% 1K PBR v2 + UV2 BEVELS)
# ===========================================================================================================
def _tier_10_shim_reedcutter(s: str) -> List[Dict[str, Any]]:
    """10. `shim_reedcutter` — Shim Blïtrit Dye-Vat & Chinampa Peasant (`heartland`)."""
    with tier_sumptuary_scope("shim_reedcutter"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_reed = P("chn_totora_reed", 0.06, [B("bottom", 0.0, 0.020, "solid", "chn_deep_plum")], fabric="straw.reed.plaited")
        p_raw = P("chn_ichca_ecru", 0.05, [
            B("bottom", 0.0, 0.065, "chn_xicalcoliuhqui_step", "chn_ash_white", "chn_deep_plum", 0.05),
            B("top", 0.0, 0.020, "solid", "chn_reed_olive"),
        ], fabric=COTTON)
        p_vat = P("chn_imperial_purple", 0.06, [
            B("bottom", 0.0, 0.055, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.05),
        ], fabric="cloth.weave.burlap")

        gid_h = f"chn_{s}_shim_sunring"
        dome_h = _tag_pbr(_spherical_skull_bowl(gid_h + "_dome", p_reed, f_brow=0.64, ease=0.0185), pattern="voth/dres-plantation-reed", pat_albedo_mix=0.45)
        brim_h = _tag_pbr(brim(gid_h + "_brim", 0.64, 0.082, p_reed, ease=0.020, droop=0.016), pattern="voth/dres-plantation-reed", pat_albedo_mix=0.45)
        band_h = _brow_band(gid_h + "_band", p_vat, f0=0.64, f1=0.75, ease=0.022)
        a, b, _, bk, left = head_frame()
        tally = rosette(gid_h + "_tally", a + (b - a) * 0.70 - bk * 0.118, -bk, left, 0.016, P("chn_ash_white", 0.03, fabric="leather.cuir_bouilli"), n=4, thick=0.008, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "Shim Woven Lake-Reed Sun-Ring Hat", "head", [dome_h, brim_h, band_h, tally], covers_hair=True))

        gid_t = f"chn_{s}_shim_tilmatli"
        vest = torso_tube(gid_t + "_xicolli", TOP - 0.006, WAIST - 0.058, 0.022, p_raw, ease_bottom=0.019, n=46, rows=15, hull_from=CHEST + 0.02)
        slvs = _tapered_sleeves(gid_t, p_raw, f_end=0.38, ease_end=0.013, rows=8)
        _pre_expand_trunk_for_sleeves(vest, slvs)
        col = stand_collar(gid_t + "_col", p_vat, high=0.030)
        mantle = _tag_pbr(_proud_gorget(gid_t + "_mantle", 0.106, p_vat, [vest], drop=0.088, v_point=0.020), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.42)
        belt = _tag_pbr(_proud_belt(gid_t + "_reed_belt", WAIST - 0.042, WAIST + 0.030, p_reed, [vest]), pattern="voth/dres-plantation-reed", pat_albedo_mix=0.45)
        items.append(_chn_compile(gid_t, "Shim Sunboll Cotton Tilmatli & Blïtrit Dye-Vat Mantle", "torso", [vest, slvs, col, mantle, belt]))

        gid_g = f"chn_{s}_shim_reed_wraps"
        items.append(_chn_compile(gid_g, "Blïtrit-Stained Reed & Cotton Forearm Wraps", "gloves", _sealed_gloves(gid_g, p_vat, P("chn_ichca_ecru", 0.06, fabric="cloth.cotton.coarse"))))

        gid_l = f"chn_{s}_shim_cueitl"
        cueitl = _robed_salvar_legs(gid_l, P("chn_reed_olive", 0.06, fabric=COTTON), p_raw, KNEE - 0.02, flare=0.090)
        items.append(_chn_compile(gid_l, "Shim Chinampa Sunboll Cueitl & Marsh Breeches", "legs", cueitl, legged=True))

        gid_f = f"chn_{s}_shim_sandals"
        items.append(_chn_compile(gid_f, "Woven Lake-Reed Chinampa Sandals", "feet", _temple_platform_sandals(gid_f, p_reed, p_vat), bare_skin_keep=True))

        gid_b = f"chn_{s}_shim_reed_basket"
        pad_pts, pm = _dorsal_pad(gid_b, p_reed, host_torso=[vest])
        bsk, pc = _dorsal_box(gid_b + "_basket", pm, 0.0, 0.0, 0.17, 0.22, 0.078, p_reed)
        _tag_pbr(bsk, pattern="voth/dres-plantation-reed", pat_albedo_mix=0.50)
        stalks = [
            tube(f"{gid_b}_stalk_{k}", [pc + np.array([xo, 0.0, 0.05]), pc + np.array([xo * 1.08, 0.010, 0.19 + 0.014 * (k % 2)])], [0.016, 0.013], P("chn_imperial_purple", 0.05, [B("top", 0.0, 0.03, "solid", "chn_porphyry_red")], fabric="straw.reed.plaited"), n=8, rigid_joint="Spine2")
            for k, xo in enumerate((-0.042, -0.014, 0.014, 0.042))
        ]
        items.append(_chn_compile(gid_b, "Bundled Blïtrit Blood-Reed Harvest Basket", "back", _lock_dorsal([pad_pts, bsk, stalks])))
        return items


def _tier_11_driyan_clan_elder(s: str) -> List[Dict[str, Any]]:
    """11. `driyan_clan_elder` — Conquered Shumari Kingsmoot Patrician w/ Kaunakes & Bilingual Script (`heartland`)."""
    with tier_sumptuary_scope("driyan_clan_elder"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_entari = P("chn_deep_plum", 0.04, [
            B("bottom", 0.0, 0.075, "chn_kaunakes_tufts", "chn_ash_gold", "chn_ichca_ecru", 0.05),
            B("top", 0.0, 0.024, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_shumari_tiraz", "chn_ash_gold", "chn_deep_plum", 0.22)], fabric="cloth.bazin.damask")
        p_quech = P("chn_reed_olive", 0.05, [
            B("bottom", 0.0, 0.040, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_shumari_lapis", 0.04),
        ], fabric=WOOL)
        p_brz = P("chn_sunstep_bronze", 0.03, [B("bottom", 0.0, 0.010, "solid", "chn_ash_gold")], fabric="metal.bronze")
        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_sunstep_bronze")

        gid_h = f"chn_{s}_driyan_kafesi"
        liner = _spherical_skull_bowl(gid_h + "_cap", p_entari, f_brow=0.64, ease=0.0175)
        kaf = _tag_pbr(tower_hat(gid_h + "_kafesi", 0.18, lambda u: 1.0 + 0.15 * math.sin(u * math.pi * 0.85), p_entari, f=0.64, ease=0.020, rows=12, n=36), pattern="_chn/driyan_bilingual_tube", pat_albedo_mix=0.45, relief="pleated_hakama")
        a, b, _, bk, left = head_frame()
        pin = rosette(gid_h + "_sunpin", a + (b - a) * 0.78 - bk * 0.122, -bk, left, 0.024, p_brz, n=12, thick=0.010, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "Driyan Archaic Pleated Kafesi Turban & Bronze Seal", "head", [liner, kaf, pin], covers_hair=True))

        gid_t = f"chn_{s}_driyan_entari"
        coat = _tag_pbr(torso_tube(gid_t + "_trunk", TOP - 0.006, WAIST - 0.056, 0.022, p_entari, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="_chn/driyan_bilingual_tube", pat_albedo_mix=0.44)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_entari), pattern="shumari/sumaru-kattu-tiraz", pat_albedo_mix=0.38)
        _pre_expand_trunk_for_sleeves(coat, slvs)
        col = stand_collar(gid_t + "_col", p_quech, high=0.032)
        quech = _proud_gorget(gid_t + "_quech", 0.114, p_quech, [coat], drop=0.094, v_point=0.022)
        belt = _proud_belt(gid_t + "_belt", WAIST - 0.042, WAIST + 0.034, p_quech, [coat])
        pect = _centerline_medallion(gid_t + "_pectoral", CHEST + 0.014, 0.040, p_bone, [coat, quech], boss_paint=p_brz)
        items.append(_chn_compile(gid_t, "Driyan Bilingual Tiraz Entari & Quechquemitl Mantle", "torso", [coat, slvs, col, quech, belt, pect]))

        gid_g = f"chn_{s}_driyan_bracers"
        items.append(_chn_compile(gid_g, "Tarnished Tin-Bronze Filigree Archivist Bracers", "gloves", _sealed_gloves(gid_g, p_brz, P("chn_jaguar_umber", 0.05, fabric="leather.polished"))))

        gid_l = f"chn_{s}_driyan_salvar"
        robed = _robed_salvar_legs(gid_l, P("chn_jaguar_umber", 0.05, fabric=WOOL), p_entari, KNEE - 0.04, flare=0.115)
        stole = _tag_pbr(_open_front_stole(gid_l + "_bilingual_stole", P("chn_ichca_ecru", 0.04, fabric="cloth.linen.sea"), robed, WAIST - 0.036, KNEE + 0.04, hw_top=0.052, hw_bot=0.064), pattern="_chn/driyan_bilingual_open", pat_albedo_mix=0.90, pat_normal_mix=0.80)
        items.append(_chn_compile(gid_l, "Driyan Kaunakes-Hemmed Entari Skirt & Bilingual Stole", "legs", [robed, stole], legged=True))

        gid_f = f"chn_{s}_driyan_yemeni"
        items.append(_chn_compile(gid_f, "Archaic Leather & Tin-Bronze Yemeni Shoes", "feet", _proud_boots(gid_f, P("chn_obsidian", 0.05, fabric="leather.cuir_bouilli"), P("chn_jaguar_umber", 0.05, [B("top", 0.0, 0.022, "solid", "chn_sunstep_bronze")], fabric="leather.polished"), upturned_paint=p_brz)))

        gid_b = f"chn_{s}_driyan_scroll_case"
        pad_pts, pm = _dorsal_pad(gid_b, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), host_torso=[coat])
        cases = []
        for k, xo in enumerate((-0.048, 0.048)):
            p0 = pm + np.array([xo, 0.030, -0.12])
            p1 = pm + np.array([xo, 0.032, 0.14])
            cases.append(_tag_bonepaste(tube(f"{gid_b}_case_{k}", [p0, p1], 0.030, p_bone, n=10, rigid_joint="Spine2")))
            cases.append(rosette(f"{gid_b}_cap_{k}", p1 + np.array([0.0, 0.0, 0.008]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.032, p_brz, n=10, thick=0.012, rigid_joint="Spine2"))
        items.append(_chn_compile(gid_b, "Shumari-Vothic Treaty Bone-Scroll Twin Case", "back", _lock_dorsal([pad_pts, cases])))
        return items


def _tier_12_azoth_dres_overseer(s: str) -> List[Dict[str, Any]]:
    """12. `azoth_dres_overseer` — Azoth Marsh-Reed Cowl, Calcined Bone-Splint Corselet & Kaunakes Sash (`heartland`)."""
    with tier_sumptuary_scope("azoth_dres_overseer"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_dark_lth = P("chn_obsidian", 0.05, [B("bottom", 0.0, 0.020, "solid", "chn_ash_gold")], fabric="leather.cuir_bouilli")
        p_splint = _p_bonepaste("chn_bonepaste_warm", "chn_ash_gold")
        p_reed = P("chn_totora_reed", 0.06, [B("bottom", 0.0, 0.030, "solid", "chn_deep_plum")], fabric="straw.reed.plaited")
        p_kaun = P("chn_deep_plum", 0.05, [B("bottom", 0.0, 0.055, "chn_kaunakes_tufts", "chn_ash_gold", "chn_ichca_ecru", 0.05)], fabric=WOOL)
        p_iron = P("chn_skarn_iron", 0.03, [B("bottom", 0.0, 0.012, "solid", "chn_ash_gold")], fabric="metal.iron")
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")

        gid_h = f"chn_{s}_azoth_dres_cowl"
        cowl_sh = _spherical_skull_bowl(gid_h + "_liner", p_dark_lth, f_brow=0.64, ease=0.0185)
        sun_cone = _tag_pbr(conical_hat(gid_h + "_sunhat", p_reed, f_base=0.64, f_top=1.16, r_base=0.29, r_top=0.02, rows=10, n=36), pattern="voth/dres-plantation-reed", pat_albedo_mix=0.48)
        mask_pts = _outside_in_visage_mask(gid_h + "_mask", p_dark_lth, p_brass, P("chn_porphyry_red", 0.02, fabric="beads.glass"))
        items.append(_chn_compile(gid_h, "Azoth Marsh-Reed Sun-Cowl & Slave-Taker Visage Mask", "head", [cowl_sh, sun_cone, mask_pts], covers_hair=True, covers_face=True))

        gid_t = f"chn_{s}_azoth_overseer_corselet"
        trunk = _tag_bonepaste(torso_tube(gid_t + "_trunk", TOP - 0.006, WAIST - 0.056, 0.022, p_splint, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02))
        slvs = _tapered_sleeves(gid_t, P("chn_deep_plum", 0.05, fabric=COTTON), f_end=0.52, ease_end=0.012, rows=9)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        miter = _mitered_indoril_collar(gid_t + "_col", p_dark_lth, [trunk])
        plds = _proud_pauldrons(gid_t, p_iron, [trunk])
        baldric = _proud_baldric(gid_t + "_baldric", p_dark_lth, [trunk], width=0.052)
        belt = _tag_pbr(_proud_belt(gid_t + "_kaun_sash", WAIST - 0.044, WAIST + 0.034, p_kaun, [trunk, baldric], clearance=0.0104), pattern="shumari/sumaru-kattu-tiraz", pat_albedo_mix=0.38)
        items.append(_chn_compile(gid_t, "Azoth Bone-Paste Splint Corselet & Kaunakes Sash", "torso", [trunk, slvs, miter, plds, baldric, belt]))

        gid_g = f"chn_{s}_azoth_whip_gauntlets"
        items.append(_chn_compile(gid_g, "Azoth Oiled Rawhide & Skarn-Iron Whip Gauntlets", "gloves", _sealed_gloves(gid_g, p_dark_lth, p_dark_lth, finger_paint=p_iron)))

        gid_l = f"chn_{s}_azoth_estate_salvar"
        robed = _robed_salvar_legs(gid_l, P("chn_reed_olive", 0.05, fabric=COTTON), p_splint, KNEE + 0.04, flare=0.105)
        _tag_bonepaste(robed[-1])
        items.append(_chn_compile(gid_l, "Azoth Bone-Splint Coat-Skirt & Marsh-Estate Shalvar", "legs", robed, legged=True))

        gid_f = f"chn_{s}_azoth_stalker_boots"
        items.append(_chn_compile(gid_f, "Oiled Leather & Skarn-Iron Plantation Stalker Boots", "feet", _proud_boots(gid_f, p_dark_lth, p_dark_lth, cuff_paint=p_iron, top=0.46)))

        gid_b = f"chn_{s}_azoth_manacle_rack"
        pad_pts, pm = _dorsal_pad(gid_b, p_dark_lth, host_torso=[trunk])
        yoke_bar = tube(gid_b + "_yoke", [pm + np.array([-0.095, 0.026, 0.07]), pm + np.array([0.095, 0.026, 0.07])], 0.012, p_iron, n=8, rigid_joint="Spine2")
        racks = []
        for k, xo in enumerate((-0.062, 0.0, 0.062)):
            racks.append(rosette(f"{gid_b}_manacle_{k}", pm + np.array([xo, 0.032, 0.015]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_iron, n=12, thick=0.008, rigid_joint="Spine2"))
            racks.append(_tag_bonepaste(tube(f"{gid_b}_tally_{k}", [pm + np.array([xo * 0.85, 0.022, -0.095]), pm + np.array([xo * 0.85, 0.022, 0.065])], 0.008, p_splint, n=6, rigid_joint="Spine2")))
        items.append(_chn_compile(gid_b, "Skarn-Iron Slave-Collar Manacles & Tally Rack", "back", _lock_dorsal([pad_pts, yoke_bar, racks])))
        return items


def _tier_13_azoth_march_warden(s: str) -> List[Dict[str, Any]]:
    """13. `azoth_march_warden` — Bone-Paste & Skarn-Iron Nasal Casque, Tin-Bronze Lamellar & Jade Trophies (`heartland`)."""
    with tier_sumptuary_scope("azoth_march_warden"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_skarn_iron")
        p_brz = P("chn_sunstep_bronze", 0.03, [
            B("top", 0.0, 0.014, "solid", "chn_skarn_iron"),
            B("bottom", 0.0, 0.014, "solid", "chn_skarn_iron"),
        ], [PN(0.0, 1.0, "chn_ash_resin_frets", "chn_skarn_iron", "chn_sunstep_bronze", 0.15)], fabric="armor.lamellar.bronze")
        p_iron = P("chn_skarn_iron", 0.03, fabric="metal.iron")
        p_jade = P("chn_jade_inlay", 0.03, [B("top", 0.0, 0.015, "solid", "chn_sunstep_bronze")], fabric="stone.ammolite.opalshell")

        gid_h = f"chn_{s}_azoth_warden_casque"
        bowl = _tag_bonepaste(_spherical_skull_bowl(gid_h + "_bowl", p_bone, f_brow=0.64, ease=0.0185))
        brow_b = _brow_band(gid_h + "_brow", p_iron, f0=0.64, f1=0.75, ease=0.022)
        nape = _tag_bonepaste(_extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_bone, drop=0.068, flare=0.022))
        a, b, _, bk, _, f_nose, *_ = head_landmarks_exact()
        nasal = tube(gid_h + "_nasal", [a + (b - a) * 0.66 - bk * 0.120, a + (b - a) * max(float(f_nose), 0.30) - bk * 0.124], 0.006, p_iron, n=6, rigid_joint="Head")
        comb = crest(gid_h + "_comb", 0.034, p_brz, host_part=bowl)
        items.append(_chn_compile(gid_h, "Azoth Calcined Bone-Paste & Skarn-Iron Nasal Casque", "head", [bowl, brow_b, nape, nasal, comb], covers_hair=True))

        gid_t = f"chn_{s}_azoth_warden_ichca"
        trunk = torso_tube(gid_t + "_cuirass", TOP - 0.006, WAIST - 0.058, 0.022, p_brz, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02)
        slvs = _tapered_sleeves(gid_t, P("chn_deep_plum", 0.05, fabric=WOOL))
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        col = stand_collar(gid_t + "_col", p_iron, high=0.030)
        gorg = _proud_gorget(gid_t + "_gorg", 0.112, p_iron, [trunk], drop=0.088, v_point=0.024)
        plds = _proud_pauldrons(gid_t, p_brz, [trunk, gorg])
        belt = _proud_pouch_belt(gid_t + "_pb", p_iron, p_jade, [trunk])
        krug = _centerline_medallion(gid_t + "_krug", CHEST + 0.014, 0.038, p_brz, [trunk, gorg], boss_paint=p_jade)
        items.append(_chn_compile(gid_t, "Azoth Tin-Bronze Lamellar Cuirass & Frontier Jade Trophies", "torso", [trunk, slvs, col, gorg, plds, belt, krug]))

        gid_g = f"chn_{s}_azoth_warden_vambraces"
        items.append(_chn_compile(gid_g, "Tin-Bronze & Skarn-Iron Marcher Vambrace Gauntlets", "gloves", _sealed_gloves(gid_g, p_brz, p_iron, finger_paint=p_brz)))

        gid_l = f"chn_{s}_azoth_warden_breeches"
        trw = _tucked_trousers(gid_l, P("chn_reed_olive", 0.05, fabric="leather.buckskin"), bag=0.008)
        tas = hinged_tassets(gid_l, p_brz, trim_paint=p_iron, lames=3, ease=0.025)
        items.append(_chn_compile(gid_l, "Azoth Buckskin Lancer Breeches & Tin-Bronze Tassets", "legs", [trw, tas], legged=True))

        gid_f = f"chn_{s}_azoth_warden_boots"
        items.append(_chn_compile(gid_f, "Tin-Bronze & Skarn-Iron Border March Boots", "feet", _proud_boots(gid_f, p_iron, p_brz, cuff_paint=p_iron)))

        gid_b = f"chn_{s}_azoth_javelin_chimalli"
        pad_pts, pm = _dorsal_pad(gid_b, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), host_torso=[trunk])
        sh_c = pm + np.array([0.0, 0.026, 0.02])
        chim = rosette(gid_b + "_chimalli", sh_c, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.175, P("chn_deep_plum", 0.04, [B("bottom", 0.0, 0.04, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_porphyry_red")], fabric="plumage.feathers.raptor"), n=16, thick=0.015, rigid_joint="Spine2")
        boss = rosette(gid_b + "_boss", sh_c + np.array([0.0, 0.012, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.055, p_brz, n=12, thick=0.012, rigid_joint="Spine2")
        javs = [
            tube(f"{gid_b}_jav_{k}", [sh_c + np.array([-0.10 * sgn, -0.008, -0.19]), sh_c + np.array([0.12 * sgn, -0.008, 0.25])], 0.008, P("chn_char_wood", 0.05, fabric="leather.cuir_bouilli"), n=6, rigid_joint="Spine2")
            for k, sgn in enumerate((-1.0, 1.0))
        ]
        items.append(_chn_compile(gid_b, "Border-Javelin Quiver & Feathered Chimalli Target", "back", _lock_dorsal([pad_pts, chim, boss, javs])))
        return items


def _tier_14_heartland_fire_cantor(s: str) -> List[Dict[str, Any]]:
    """14. `heartland_fire_cantor` — Solstice Cantor w/ Bone-Paste Skull Mask & Vothic Dhelv Scripture Wraps (`heartland`)."""
    with tier_sumptuary_scope("heartland_fire_cantor"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_crim = P("chn_porphyry_red", 0.05, [
            B("bottom", 0.0, 0.065, "chn_xicalcoliuhqui_step", "chn_ash_white", "chn_obsidian", 0.05),
            B("top", 0.0, 0.022, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_ash_gold", "chn_porphyry_red", 0.20)], fabric=WOOL)
        p_bone = _p_bonepaste("chn_ash_white", "chn_obsidian")
        p_obs = P("chn_obsidian", 0.02, [B("top", 0.0, 0.018, "solid", "chn_porphyry_red")], fabric="stone.obsidian.pancake_flaked")
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")

        gid_h = f"chn_{s}_cantor_skull_mitre"
        liner = _spherical_skull_bowl(gid_h + "_cap", p_crim, f_brow=0.64, ease=0.0180)
        mitre = _tag_pbr(tower_hat(gid_h + "_mitre", 0.21, lambda u: 1.0 - 0.34 * (u ** 1.35), p_crim, f=0.64, ease=0.020, rows=12, n=36), pattern="voth/tapestry-temple", pat_albedo_mix=0.38)
        skull_m = _tag_bonepaste(_outside_in_visage_mask(gid_h + "_skull", p_bone, p_obs, P("chn_amber_lens", 0.02, fabric="beads.glass")))
        items.append(_chn_compile(gid_h, "Inscribed Bone-Paste Ancestor Visage & Velothi Mitre", "head", [liner, mitre, skull_m], covers_hair=True, covers_face=True))

        gid_t = f"chn_{s}_cantor_dalmatic"
        dalm = _tag_pbr(torso_tube(gid_t + "_body", TOP - 0.006, WAIST - 0.058, 0.022, p_crim, ease_bottom=0.019, n=46, rows=15, hull_from=CHEST + 0.02), pattern="voth/filigree-crimson", pat_albedo_mix=0.36)
        slvs = _tapered_sleeves(gid_t, p_crim, f_end=0.40, ease_end=0.013, rows=8)
        _pre_expand_trunk_for_sleeves(dalm, slvs)
        col = stand_collar(gid_t + "_col", p_crim, high=0.032)
        yoke = _tag_bonepaste(_proud_gorget(gid_t + "_yoke", 0.108, p_bone, [dalm], drop=0.090, v_point=0.022))
        belt = _proud_belt(gid_t + "_sash", WAIST - 0.042, WAIST + 0.030, p_obs, [dalm])
        med = _centerline_medallion(gid_t + "_sun_seal", CHEST + 0.014, 0.034, p_obs, [dalm, yoke], boss_paint=p_brass)
        items.append(_chn_compile(gid_t, "Sacrificial Porphyry Xicolli-Dalmatic & Obsidian Girdle", "torso", [dalm, slvs, col, yoke, belt, med]))

        gid_g = f"chn_{s}_cantor_scripture_wraps"
        scr_p = P("chn_ichca_ecru", 0.04, [B("top", 0.0, 0.012, "solid", "chn_porphyry_red")], fabric="cloth.linen.sea")
        glv = _sealed_gloves(gid_g, scr_p, P("chn_obsidian", 0.04, fabric="leather.polished"))
        _tag_pbr(glv[0], pattern="_chn/vothic_dhelv_prayer", pat_albedo_mix=0.88)
        items.append(_chn_compile(gid_g, "Vothic Dhelv Prayer-Inscribed Forearm Wraps", "gloves", glv))

        gid_l = f"chn_{s}_cantor_skirt"
        robed = _robed_salvar_legs(gid_l, P("chn_obsidian", 0.05, fabric=COTTON), p_crim, KNEE - 0.03, flare=0.100)
        stole = _tag_pbr(_open_front_stole(gid_l + "_prayer_stole", scr_p, robed, WAIST - 0.036, KNEE + 0.06, hw_top=0.048, hw_bot=0.058), pattern="_chn/vothic_dhelv_prayer", pat_albedo_mix=0.90)
        items.append(_chn_compile(gid_l, "Solstice Cantor Porphyry Cueitl & Dhelv Prayer Stole", "legs", [robed, stole], legged=True))

        gid_f = f"chn_{s}_cantor_sandals"
        items.append(_chn_compile(gid_f, "Obsidian-Studded Solstice Temple Sandals", "feet", _temple_platform_sandals(gid_f, p_obs, p_crim), bare_skin_keep=True))

        gid_b = f"chn_{s}_cantor_brazier_rack"
        pad_pts, pm = _dorsal_pad(gid_b, p_obs, host_torso=[dalm])
        cage, pc = _dorsal_box(gid_b + "_brazier", pm, 0.02, 0.0, 0.15, 0.19, 0.062, P("chn_skarn_iron", 0.03, fabric="metal.iron"))
        ember = _tag_pbr(rosette(gid_b + "_ember", pc + np.array([0.0, 0.034, 0.03]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, P("chn_amber_lens", 0.02, fabric="beads.glass"), n=12, thick=0.014, rigid_joint="Spine2"), emissive_rgb=(0.85, 0.28, 0.04))
        items.append(_chn_compile(gid_b, "Skarn-Iron Solstice Fire-Brazier Dorsal Cage", "back", _lock_dorsal([pad_pts, cage, ember])))
        return items


def _tier_15_heartland_sipahi(s: str) -> List[Dict[str, Any]]:
    """15. `heartland_sipahi` — Ochre Bone-Paste Kettle-Helm, Sunboll Ichcahuipilli & Bronze Krug (`heartland`)."""
    with tier_sumptuary_scope("heartland_sipahi"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_ash_gold")
        p_ichca = P("chn_ichca_ecru", 0.05, [
            B("bottom", 0.0, 0.050, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_deep_plum", 0.05),
        ], fabric="cloth.quilted.diamond")
        p_brz = P("chn_sunstep_bronze", 0.03, [
            B("top", 0.0, 0.014, "solid", "chn_deep_plum"),
            B("bottom", 0.0, 0.014, "solid", "chn_deep_plum"),
        ], fabric="armor.lamellar.bronze")
        p_quetz = P("chn_quetzal_green", 0.04, [B("top", 0.0, 0.020, "solid", "chn_ash_gold")], fabric="plumage.feathers.raptor")

        gid_h = f"chn_{s}_sipahi_kettle_helm"
        bowl = _tag_bonepaste(_spherical_skull_bowl(gid_h + "_bowl", p_bone, f_brow=0.64, ease=0.0185))
        kettle_brim = _tag_bonepaste(brim(gid_h + "_brim", 0.64, 0.052, p_bone, ease=0.0195, droop=0.016))
        plume = crest(gid_h + "_plume", 0.058, p_quetz, rows=6, cols=15, sweep=0.05, base_ease=0.0185, thick=0.012, host_part=bowl)
        items.append(_chn_compile(gid_h, "Ochre Calcined Bone-Paste Kettle-Casque & Quetzal Plume", "head", [bowl, kettle_brim, plume], covers_hair=True))

        gid_t = f"chn_{s}_sipahi_ichcahuipilli"
        trunk = torso_tube(gid_t + "_cuirass", TOP - 0.006, WAIST - 0.058, 0.022, p_ichca, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02)
        slvs = _tapered_sleeves(gid_t, p_ichca, f_end=0.52, ease_end=0.012, rows=9)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        plastron = _solid_bonepaste_plastron(gid_t + "_laminar", p_bone, [trunk], core.SHOULDER - 0.022, WAIST + 0.016)
        col = stand_collar(gid_t + "_col", p_brz, high=0.030)
        gorg = _proud_gorget(gid_t + "_gorg", 0.110, p_brz, [trunk, plastron], drop=0.086, v_point=0.022)
        plds = _proud_pauldrons(gid_t, p_brz, [trunk, gorg])
        belt = _proud_pouch_belt(gid_t + "_pb", P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), p_brz, [trunk, plastron])
        krug = _centerline_medallion(gid_t + "_krug", CHEST + 0.014, 0.040, p_brz, [trunk, plastron, gorg], boss_paint=P("chn_imperial_purple", 0.03, fabric="metal.bronze"))
        items.append(_chn_compile(gid_t, "Heartland Sunboll Ichcahuipilli, Bone-Paste & Bronze Krug", "torso", [trunk, slvs, plastron, col, gorg, plds, belt, krug]))

        gid_g = f"chn_{s}_sipahi_vambraces"
        items.append(_chn_compile(gid_g, "Fluted Tin-Bronze & Leather Sipahi Vambraces", "gloves", _sealed_gloves(gid_g, p_brz, P("chn_jaguar_umber", 0.05, fabric="leather.polished"))))

        gid_l = f"chn_{s}_sipahi_breeches"
        trw = _tucked_trousers(gid_l, P("chn_deep_plum", 0.05, [B("bottom", 0.0, 0.045, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_ichca_ecru")], fabric=COTTON), bag=0.010)
        tas = hinged_tassets(gid_l, p_brz, trim_paint=p_bone, lames=3, ease=0.025)
        items.append(_chn_compile(gid_l, "Heartland Maxtlatl-Breeches & Hinged Bronze Tassets", "legs", [trw, tas], legged=True))

        gid_f = f"chn_{s}_sipahi_greave_sandals"
        items.append(_chn_compile(gid_f, "Tin-Bronze Shin-Greave & Leather Retainer Boots", "feet", _proud_boots(gid_f, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), p_brz, cuff_paint=p_bone)))

        gid_b = f"chn_{s}_sipahi_chimalli"
        pad_pts, pm = _dorsal_pad(gid_b, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), host_torso=[trunk])
        sh_c = pm + np.array([0.0, 0.026, 0.02])
        chim = rosette(gid_b + "_chim", sh_c, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.185, p_quetz, n=16, thick=0.015, rigid_joint="Spine2")
        boss = rosette(gid_b + "_cboss", sh_c + np.array([0.0, 0.012, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.058, p_brz, n=12, thick=0.012, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Quetzal-Feathered Heartland Chimalli Target-Shield", "back", _lock_dorsal([pad_pts, chim, boss])))
        return items


def _tier_16_voth_canton_citizen(s: str) -> List[Dict[str, Any]]:
    """16. `voth_canton_citizen` — Voth Causeway Artisan & Canal Guildsman (`inner_crater`, 0% 24k gold!)."""
    with tier_sumptuary_scope("voth_canton_citizen"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_purp = P("chn_imperial_purple", 0.04, [
            B("bottom", 0.0, 0.055, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.05),
            B("top", 0.0, 0.020, "solid", "chn_ash_white"),
        ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.18)], fabric="cloth.wool.fulled")
        p_wrap = P("chn_ash_white", 0.04, [B("bottom", 0.0, 0.028, "chn_blitrit_brocade", "chn_imperial_purple", "chn_ash_white")], fabric=COTTON)
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")

        gid_h = f"chn_{s}_citizen_fez_kavuk"
        fez_cap = _spherical_skull_bowl(gid_h + "_cap", p_purp, f_brow=0.65, ease=0.0165)
        trb = turban(gid_h + "_kvk", p_purp, wrap_paint=p_wrap, size=0.52, ribbons=3)
        items.append(_chn_compile(gid_h, "Crisp Blïtrit-and-White Diamond Fez-Kavuk", "head", [fez_cap, trb], covers_hair=True))

        gid_t = f"chn_{s}_citizen_dolama"
        coat = _tag_pbr(torso_tube(gid_t + "_coat", TOP - 0.006, WAIST - 0.056, 0.022, p_purp, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.48)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_purp), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.40)
        _pre_expand_trunk_for_sleeves(coat, slvs)
        col = stand_collar(gid_t + "_col", p_wrap, high=0.032)
        btns = button_row(gid_t + "_btns", CHEST + 0.06, WAIST + 0.045, n_buttons=5, paint=p_brass, ease=0.025)
        sash = _proud_belt(gid_t + "_sash", WAIST - 0.042, WAIST + 0.030, P("chn_porphyry_red", 0.04, [B("bottom", 0.0, 0.028, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_imperial_purple")], fabric="cloth.brocade.damask"), [coat])
        items.append(_chn_compile(gid_t, "Tailored Voth Canton Dolama Coat & Sash", "torso", [coat, slvs, col, btns, sash]))

        gid_g = f"chn_{s}_citizen_cuffs"
        items.append(_chn_compile(gid_g, "Tooled Leather & Brass Guild Wrist Cuffs", "gloves", _sealed_gloves(gid_g, P("chn_jaguar_umber", 0.05, [B("top", 0.0, 0.016, "solid", "chn_ash_gold")], fabric="leather.cuir_bouilli"), P("chn_ichca_ecru", 0.05, fabric="leather.buckskin"))))

        gid_l = f"chn_{s}_citizen_salvar"
        trw = _tag_pbr(_tucked_trousers(gid_l, P("chn_ash_wool", 0.05, [B("bottom", 0.0, 0.042, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple")], fabric=COTTON), ease=0.016, bag=0.018), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.32)
        items.append(_chn_compile(gid_l, "Gathered Voth Causeway Shalvar Trousers", "legs", trw, legged=True))

        gid_f = f"chn_{s}_citizen_yemeni"
        items.append(_chn_compile(gid_f, "Upturned Blïtrit-and-Tan Yemeni Shoes", "feet", _proud_boots(gid_f, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), P("chn_imperial_purple", 0.04, [B("top", 0.0, 0.020, "solid", "chn_ash_gold")], fabric="leather.polished"), upturned_paint=p_brass, top=0.30)))

        gid_b = f"chn_{s}_citizen_satchel"
        pad_pts, pm = _dorsal_pad(gid_b, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), host_torso=[coat])
        bag, pc = _dorsal_box(gid_b + "_bag", pm, -0.02, 0.0, 0.16, 0.17, 0.058, P("chn_jaguar_umber", 0.05, [B("bottom", 0.0, 0.025, "solid", "chn_ash_gold")], fabric="leather.polished"))
        rule = tube(gid_b + "_rule", [pc + np.array([-0.08, 0.012, 0.105]), pc + np.array([0.08, 0.012, 0.105])], 0.018, p_brass, n=8, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Tooled Leather Canton-Guild Ledger Satchel", "back", _lock_dorsal([pad_pts, bag, rule])))
        return items


def _tier_17_almua_port_factor(s: str) -> List[Dict[str, Any]]:
    """17. `almua_port_factor` — Almua Arsenal & Spice-Port Purser (`inner_crater`, 0% 24k gold!)."""
    with tier_sumptuary_scope("almua_port_factor"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_ind = P("chn_almua_indigo", 0.04, [
            B("bottom", 0.0, 0.065, "chn_blitrit_brocade", "chn_ash_gold", "chn_murex_purple", 0.05),
            B("top", 0.0, 0.022, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_banner_blue", "chn_ash_gold", "chn_almua_indigo", 0.22)], fabric="cloth.canvas.oiled")
        p_murex = P("chn_murex_purple", 0.04, [B("bottom", 0.0, 0.030, "solid", "chn_ash_gold")], fabric="cloth.silk")
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")
        p_tar = P("chn_obsidian", 0.05, [B("top", 0.0, 0.018, "solid", "chn_ash_gold")], fabric="cloth.oilskin.tarred_seams")

        gid_h = f"chn_{s}_almua_mariner_bork"
        liner = _spherical_skull_bowl(gid_h + "_cap", p_ind, f_brow=0.64, ease=0.0175)
        bork = _tag_pbr(tower_hat(gid_h + "_bork", 0.17, lambda u: 1.0 - 0.12 * u, p_ind, f=0.64, ease=0.020, rows=10, n=36), pattern="voth/banner-glyph-blue", pat_albedo_mix=0.45)
        a, b, _, bk, left = head_frame()
        pin = rosette(gid_h + "_compass_pin", a + (b - a) * 0.75 - bk * 0.120, -bk, left, 0.022, p_brass, n=10, thick=0.010, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "Sea-Waxed Almua Indigo Mariner Börk & Compass-Pin", "head", [liner, bork, pin], covers_hair=True))

        gid_t = f"chn_{s}_almua_kaftan"
        kaftan = _tag_pbr(torso_tube(gid_t + "_trunk", TOP - 0.006, WAIST - 0.056, 0.022, p_ind, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="voth/banner-glyph-blue", pat_albedo_mix=0.42)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_ind), pattern="voth/banner-glyph-blue", pat_albedo_mix=0.38)
        _pre_expand_trunk_for_sleeves(kaftan, slvs)
        col = stand_collar(gid_t + "_col", p_murex, high=0.034)
        frogs = button_row(gid_t + "_frogs", CHEST + 0.06, WAIST + 0.045, n_buttons=5, paint=p_brass, ease=0.026, double=True)
        sash = _tag_pbr(_proud_belt(gid_t + "_sash", WAIST - 0.042, WAIST + 0.032, p_murex, [kaftan]), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.48)
        items.append(_chn_compile(gid_t, "Salt-Proofed Almua Indigo & Murex Mariner Kaftan", "torso", [kaftan, slvs, col, frogs, sash]))

        gid_g = f"chn_{s}_almua_rigger_cuffs"
        items.append(_chn_compile(gid_g, "Tarred Sea-Leather & Brass Rigger Cuffs", "gloves", _sealed_gloves(gid_g, p_tar, p_tar, finger_paint=p_brass)))

        gid_l = f"chn_{s}_almua_salvar"
        robed = _robed_salvar_legs(gid_l, P("chn_ichca_ecru", 0.05, [B("bottom", 0.0, 0.045, "solid", "chn_almua_indigo")], fabric="cloth.slops.abaca_stripe"), p_ind, KNEE + 0.02, flare=0.105)
        items.append(_chn_compile(gid_l, "Striped Almua Maritime Shalvar & Kaftan Skirt", "legs", robed, legged=True))

        gid_f = f"chn_{s}_almua_harbour_boots"
        items.append(_chn_compile(gid_f, "Calf-High Oiled Harbour Boots", "feet", _proud_boots(gid_f, p_tar, p_tar, cuff_paint=p_brass, top=0.48)))

        gid_b = f"chn_{s}_almua_chart_case"
        pad_pts, pm = _dorsal_pad(gid_b, p_tar, host_torso=[kaftan])
        chart = tube(gid_b + "_chart", [pm + np.array([-0.085, 0.022, -0.09]), pm + np.array([0.085, 0.024, 0.12])], 0.028, p_brass, n=10, rigid_joint="Spine2")
        jars = [
            blob(f"{gid_b}_jar_{k}", pm + np.array([xo, 0.004, -0.04]), (0.054, 0.044, 0.078), P("chn_porphyry_red", 0.04, [B("top", 0.0, 0.02, "solid", "chn_ash_gold")], fabric="ceramic.mask.porcelain"), n=10, rows=5, out=BACK_DIR, rigid_joint="Spine2")
            for k, xo in enumerate((-0.048, 0.048))
        ]
        items.append(_chn_compile(gid_b, "Waterproofed Brass Chart Cylinder & Spice Jars", "back", _lock_dorsal([pad_pts, chart, jars])))
        return items


def _tier_18_zeydanin_colonist(s: str) -> List[Dict[str, Any]]:
    """18. `zeydanin_colonist` — Smoked-Obsidian Ash-Goggles, High Ash-Mantle & Ranj Planter Pack (`inner_crater`)."""
    with tier_sumptuary_scope("zeydanin_colonist"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_ochre = P("chn_ash_ochre", 0.05, [
            B("bottom", 0.0, 0.050, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.05),
            B("top", 0.0, 0.020, "solid", "chn_imperial_purple"),
        ], fabric=WOOL)
        p_linen = P("chn_ichca_ecru", 0.05, [B("bottom", 0.0, 0.042, "chn_xicalcoliuhqui_step", "chn_imperial_purple", "chn_ash_ochre")], fabric="cloth.cotton.muslin")
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")
        p_obs = P("chn_obsidian", 0.015, fabric="stone.obsidian.pancake_flaked")

        gid_h = f"chn_{s}_zeydanin_goggle_kavuk"
        cowl = hood(gid_h + "_hood", p_ochre, ease=0.022, ease_low=0.032, open_front=0.88, low=-0.16, high=1.08)
        veil = _outside_in_visage_mask(gid_h + "_veil", P("chn_imperial_purple", 0.05, fabric=COTTON), p_brass, p_obs, f_top=0.44, f_bot=-0.03)
        gogs = _outside_in_ash_goggles(gid_h + "_gog", p_brass, p_obs)
        items.append(_chn_compile(gid_h, "Zey'danin Smoked-Obsidian Ash-Goggles & Litham-Kavuk", "head", [cowl, veil, gogs], covers_hair=True, covers_face=True))

        gid_t = f"chn_{s}_zeydanin_mantle_entari"
        tunic = torso_tube(gid_t + "_entari", TOP - 0.006, WAIST - 0.056, 0.022, p_linen, ease_bottom=0.019, n=46, rows=15, hull_from=CHEST + 0.02)
        slvs = _tapered_sleeves(gid_t, p_linen)
        _pre_expand_trunk_for_sleeves(tunic, slvs)
        miter = _mitered_indoril_collar(gid_t + "_high_col", p_ochre, [tunic])
        mantle = _proud_gorget(gid_t + "_mantle", 0.118, p_ochre, [tunic], drop=0.096, v_point=0.022)
        belt = _proud_pouch_belt(gid_t + "_pb", P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), P("chn_imperial_purple", 0.05, fabric=COTTON), [tunic])
        items.append(_chn_compile(gid_t, "Zey'danin High-Collared Volcanic-Ash Mantle & Entari", "torso", [tunic, slvs, miter, mantle, belt]))

        gid_g = f"chn_{s}_zeydanin_gauntlets"
        items.append(_chn_compile(gid_g, "Dust-Sealed Colonial Leather Gauntlets", "gloves", _sealed_gloves(gid_g, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), P("chn_ash_ochre", 0.05, fabric="leather.buckskin"))))

        gid_l = f"chn_{s}_zeydanin_salvar"
        items.append(_chn_compile(gid_l, "Frontier Volcanic-Ash Riding Shalvar", "legs", _tucked_trousers(gid_l, p_ochre, ease=0.015, bag=0.014), legged=True))

        gid_f = f"chn_{s}_zeydanin_boots"
        items.append(_chn_compile(gid_f, "Ash-Sealed Brass-Buckled Colonial Boots", "feet", _proud_boots(gid_f, p_obs, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), cuff_paint=p_brass, top=0.46)))

        gid_b = f"chn_{s}_zeydanin_ranj_pack"
        pad_pts, pm = _dorsal_pad(gid_b, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), host_torso=[tunic])
        pot = blob(gid_b + "_pot", pm + np.array([-0.042, 0.036, -0.01]), (0.090, 0.074, 0.130), P("chn_clove_russet", 0.05, [B("top", 0.0, 0.022, "solid", "chn_imperial_purple")], fabric="ceramic.mask.porcelain"), n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2")
        sprout = blob(gid_b + "_leaf", pm + np.array([-0.042, 0.038, 0.085]), (0.062, 0.052, 0.062), P("chn_quetzal_green", 0.05, fabric="cloth.cotton.coarse"), n=8, rows=4, out=BACK_DIR, rigid_joint="Spine2")
        flask = tube(gid_b + "_flask", [pm + np.array([0.052, 0.032, -0.09]), pm + np.array([0.052, 0.032, 0.09])], 0.030, p_brass, n=10, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Terracotta Ranj-Seedling & Sealed Caldera Water Pack", "back", _lock_dorsal([pad_pts, pot, sprout, flask])))
        return items


def _tier_19_voth_palace_pasha(s: str) -> List[Dict[str, Any]]:
    """19. `voth_palace_pasha` — 24k GOLD WHITELISTED Palace-Canton Patrician / Pasha (`inner_crater`)."""
    with tier_sumptuary_scope("voth_palace_pasha"):
        TOP, CHEST, WAIST, ANKLE = core.TOP, core.CHEST, core.WAIST, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_kemha = P("chn_imperial_purple", 0.03, [
            B("bottom", 0.0, 0.080, "chn_damask_purple", "chn_solar_gold", "chn_porphyry_red", 0.05),
            B("top", 0.0, 0.026, "solid", "chn_solar_gold"),
        ], [PN(0.0, 1.0, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.22)], fabric="cloth.brocade.damask")
        p_crim_gold = P("chn_porphyry_red", 0.03, [
            B("bottom", 0.0, 0.065, "chn_tapestry_tzin", "chn_solar_gold", "chn_imperial_purple", 0.05),
        ], [PN(0.0, 1.0, "chn_tapestry_tzin", "chn_solar_gold", "chn_porphyry_red", 0.22)], fabric="cloth.velvet.cut")
        p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.010, "solid", "chn_jade_inlay")], fabric="metal.gold")
        p_jade = P("chn_jade_inlay", 0.02, fabric="stone.ammolite.opalshell")

        gid_h = f"chn_{s}_pasha_kavuk"
        kav_cap = _spherical_skull_bowl(gid_h + "_cap", p_kemha, f_brow=0.65, ease=0.0165)
        trb = turban(gid_h + "_kvk", p_gold, wrap_paint=p_kemha, jewel_paint=p_jade, size=0.92, ribbons=5)
        items.append(_chn_compile(gid_h, "Towering 24k Gold-Brocaded Kavuk & Solar Aigrette", "head", [kav_cap, trb], covers_hair=True))

        gid_t = f"chn_{s}_pasha_kemha_kaftan"
        kaftan = _tag_pbr(torso_tube(gid_t + "_kaftan", TOP - 0.006, WAIST - 0.056, 0.022, p_kemha, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="_chn/vothic_royal_hem_tube", pat_albedo_mix=0.45)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crim_gold), pattern="voth/tapestry-tzintzun", pat_albedo_mix=0.42)
        _pre_expand_trunk_for_sleeves(kaftan, slvs)
        col = stand_collar(gid_t + "_col", p_gold, high=0.032)
        yoke = _proud_gorget(gid_t + "_yoke", 0.114, p_gold, [kaftan], drop=0.088, v_point=0.024)
        belt = _proud_belt(gid_t + "_sash", WAIST - 0.044, WAIST + 0.036, p_gold, [kaftan])
        med = _centerline_medallion(gid_t + "_sun_brooch", CHEST + 0.016, 0.038, p_gold, [kaftan, yoke], boss_paint=p_jade)
        items.append(_chn_compile(gid_t, "Palace Pasha Kemha Ceremonial Kaftan & 24k Gold Yoke", "torso", [kaftan, slvs, col, yoke, belt, med]))

        gid_g = f"chn_{s}_pasha_ring_cuffs"
        items.append(_chn_compile(gid_g, "24k Gold-Filigree & Jade Signet Court Gauntlets", "gloves", _sealed_gloves(gid_g, p_gold, P("chn_imperial_purple", 0.03, fabric="cloth.silk"), finger_paint=p_gold)))

        gid_l = f"chn_{s}_pasha_salvar"
        robed = _robed_salvar_legs(gid_l, p_crim_gold, p_kemha, ANKLE + 0.08, flare=0.125)
        _tag_pbr(robed[-1], pattern="_chn/vothic_royal_hem_tube", pat_albedo_mix=0.48)
        items.append(_chn_compile(gid_l, "Floor-Length Kemha Kaftan Skirt & Silk Court Shalvar", "legs", robed, legged=True))

        gid_f = f"chn_{s}_pasha_court_boots"
        items.append(_chn_compile(gid_f, "Gilt-Embroidered Porphyry Court Boots", "feet", _proud_boots(gid_f, p_gold, p_crim_gold, cuff_paint=p_gold, upturned_paint=p_gold, top=0.42)))

        gid_b = f"chn_{s}_pasha_silk_mantle"
        cp = _tag_pbr(_dorsal_cape(gid_b, core.KNEE + 0.04, p_crim_gold, [kaftan, yoke, belt] + robed), pattern="voth/filigree-crimson", pat_albedo_mix=0.48)
        items.append(_chn_compile(gid_b, "Draped 24k Gold-Filigree & Kemha Silk Mantle", "back", [cp]))
        return items


def _tier_20_caldera_scout(s: str) -> List[Dict[str, Any]]:
    """20. `caldera_scout` — Ebony Molded Ash-Resin Brigandine & Amber Slit-Goggles (`inner_crater`, 0% chitin!)."""
    with tier_sumptuary_scope("caldera_scout"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_ebon = _p_bonepaste("chn_ebon_resin", "chn_ash_gold")
        p_purp = P("chn_imperial_purple", 0.04, [B("bottom", 0.0, 0.040, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple")], fabric="cloth.wool.fulled")
        p_ash = P("chn_ash_wool", 0.05, [B("bottom", 0.0, 0.035, "solid", "chn_imperial_purple")], fabric=WOOL)
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")
        p_iron = P("chn_skarn_iron", 0.03, fabric="metal.iron")

        gid_h = f"chn_{s}_scout_ash_cowl"
        cowl = hood(gid_h + "_hood", p_ash, ease=0.022, ease_low=0.032, open_front=0.86, low=-0.16, high=1.08)
        mask = _tag_bonepaste(_outside_in_visage_mask(gid_h + "_mask", p_ebon, p_brass, P("chn_amber_lens", 0.02, fabric="beads.glass"), f_top=0.44, f_bot=-0.03))
        gogs = _outside_in_ash_goggles(gid_h + "_gog", p_brass, P("chn_amber_lens", 0.015, fabric="beads.glass"))
        items.append(_chn_compile(gid_h, "Wrapped Caldera Ash-Cowl & Amber Slit-Goggles", "head", [cowl, mask, gogs], covers_hair=True, covers_face=True))

        gid_t = f"chn_{s}_scout_brigandine"
        trunk = _tag_bonepaste(torso_tube(gid_t + "_brig", TOP - 0.006, WAIST - 0.058, 0.022, p_ebon, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02))
        slvs = _tapered_sleeves(gid_t, p_purp)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        miter = _mitered_indoril_collar(gid_t + "_col", p_ebon, [trunk])
        gorg = _tag_bonepaste(_proud_gorget(gid_t + "_gorg", 0.112, p_ebon, [trunk], drop=0.094, v_point=0.024))
        plds = _tag_bonepaste(_proud_pauldrons(gid_t, p_ebon, [trunk, gorg], sides=(L,)))
        sash = _tag_pbr(_proud_baldric(gid_t + "_sash", p_purp, [trunk, gorg], width=0.056), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.45)
        belt = _proud_pouch_belt(gid_t + "_pb", p_iron, p_brass, [trunk, sash], clearance=0.0108)
        items.append(_chn_compile(gid_t, "Molded Ebony Ash-Resin Corselet & Secret-Police Sash", "torso", [trunk, slvs, miter, gorg, plds, sash, belt]))

        gid_g = f"chn_{s}_scout_gloves"
        items.append(_chn_compile(gid_g, "Ebony Ash-Resin & Skarn-Iron Scout Gloves", "gloves", _tag_bonepaste(_sealed_gloves(gid_g, p_ebon, p_iron, finger_paint=p_brass))))

        gid_l = f"chn_{s}_scout_salvar"
        items.append(_chn_compile(gid_l, "Tapered Caldera Ash-Cloth Shalvar", "legs", _tucked_trousers(gid_l, p_ash, ease=0.014, bag=0.012), legged=True))

        gid_f = f"chn_{s}_scout_boots"
        items.append(_chn_compile(gid_f, "Wrapped Caldera-Ash Stalker Boots", "feet", _tag_bonepaste(_proud_boots(gid_f, p_iron, p_ebon, cuff_paint=p_ash, top=0.48))))

        gid_b = f"chn_{s}_scout_quiver_pack"
        pad_pts, pm = _dorsal_pad(gid_b, p_ebon, host_torso=[trunk])
        quiv = _tag_bonepaste(tube(gid_b + "_quiv", [pm + np.array([-0.04, 0.030, -0.12]), pm + np.array([0.05, 0.032, 0.16])], 0.032, p_ebon, n=10, rigid_joint="Spine2"))
        darts = [
            tube(f"{gid_b}_dart_{k}", [pm + np.array([0.04 + 0.014 * (k - 1), 0.034, 0.13]), pm + np.array([0.05 + 0.016 * (k - 1), 0.038, 0.24])], 0.0055, p_brass, n=6, rigid_joint="Spine2")
            for k in range(3)
        ]
        cant = blob(gid_b + "_cant", pm + np.array([-0.055, 0.034, -0.04]), (0.064, 0.044, 0.088), p_brass, n=10, rows=5, out=BACK_DIR, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Repeating Dart-Quiver & Ash-Filter Canteen", "back", _lock_dorsal([pad_pts, quiv, darts, cant])))
        return items


def _tier_21_chosen_janissary(s: str) -> List[Dict[str, Any]]:
    """21. `chosen_janissary` — Solar Tüfek Musketeer w/ Folded Börk, Burnished Brass Armor & Tuğ Pennon (`temple_core`)."""
    with tier_sumptuary_scope("chosen_janissary"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_crim = P("chn_porphyry_red", 0.035, [
            B("bottom", 0.0, 0.065, "chn_filigree_crimson", "chn_ash_gold", "chn_imperial_purple", 0.05),
            B("top", 0.0, 0.022, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_filigree_crimson", "chn_ash_gold", "chn_porphyry_red", 0.20)], fabric="cloth.wool.fulled")
        p_brass = P("chn_ash_gold", 0.025, [
            B("top", 0.0, 0.014, "solid", "chn_porphyry_red"),
            B("bottom", 0.0, 0.014, "solid", "chn_porphyry_red"),
        ], fabric="metal.brass")
        p_purp = P("chn_imperial_purple", 0.04, [B("bottom", 0.0, 0.045, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple")], fabric="cloth.silk")

        gid_h = f"chn_{s}_janissary_bork"
        liner = _spherical_skull_bowl(gid_h + "_cap", p_crim, f_brow=0.64, ease=0.0175)
        bork = tower_hat(gid_h + "_bork", 0.20, lambda u: 1.0 + 0.06 * math.sin(u * math.pi), p_crim, f=0.64, ease=0.020, rows=12, n=36)
        brow_g = _brow_band(gid_h + "_brow", p_brass, f0=0.64, f1=0.75, ease=0.0225)
        yatirma = _extrude_nape_guard_from_bowl(gid_h + "_yatirma", liner, p_crim, drop=0.085, flare=0.022, span_cols=13)
        a, b, up, bk, left = head_frame()
        p_fr = a + (b - a) * 0.72 - bk * 0.122
        kasik = rosette(gid_h + "_kasik", p_fr, -bk, left, 0.025, p_brass, n=12, thick=0.011, rigid_joint="Head")
        plume = horn(gid_h + "_plume", [p_fr + up * 0.01, p_fr + up * 0.14 - bk * 0.01, p_fr + up * 0.22 + bk * 0.03], 0.014, 0.004, P("chn_quetzal_green", 0.03, fabric="plumage.feathers.raptor"), n=8, rows=8, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "Tall Folded Janissary Börk & Brass Kashıklık Plume", "head", [liner, bork, brow_g, yatirma, kasik, plume], covers_hair=True))

        gid_t = f"chn_{s}_janissary_dolama"
        cuir = torso_tube(gid_t + "_cuir", TOP - 0.006, WAIST - 0.058, 0.022, p_brass, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_purp), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.42)
        _pre_expand_trunk_for_sleeves(cuir, slvs)
        col = stand_collar(gid_t + "_col", p_brass, high=0.032)
        gorg = _proud_gorget(gid_t + "_gorg", 0.112, p_brass, [cuir], drop=0.088, v_point=0.024)
        plds = _proud_pauldrons(gid_t, p_brass, [cuir, gorg])
        sash = _tag_pbr(_proud_belt(gid_t + "_sash", WAIST - 0.044, WAIST + 0.034, p_purp, [cuir]), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.48)
        krug = _centerline_medallion(gid_t + "_krug", CHEST + 0.014, 0.038, p_brass, [cuir, gorg], boss_paint=P("chn_jade_inlay", 0.02, fabric="metal.brass"))
        items.append(_chn_compile(gid_t, "Chosen Janissary Brass Cuirass, Krug & Kushak", "torso", [cuir, slvs, col, gorg, plds, sash, krug]))

        gid_g = f"chn_{s}_janissary_vambraces"
        items.append(_chn_compile(gid_g, "Burnished-Brass Tüfek Musketeer Vambraces", "gloves", _sealed_gloves(gid_g, p_brass, p_crim, finger_paint=p_brass)))

        gid_l = f"chn_{s}_janissary_salvar"
        robed = _robed_salvar_legs(gid_l, p_purp, p_crim, KNEE + 0.04, flare=0.105)
        items.append(_chn_compile(gid_l, "Chosen Janissary Dolama Skirt & Blïtrit Shalvar", "legs", robed, legged=True))

        gid_f = f"chn_{s}_janissary_boots"
        items.append(_chn_compile(gid_f, "Brass-Greaved Porphyry Janissary Boots", "feet", _proud_boots(gid_f, p_brass, p_crim, cuff_paint=p_brass, top=0.44)))

        gid_b = f"chn_{s}_janissary_tug_pennon"
        pad_pts, pm = _dorsal_pad(gid_b, p_brass, host_torso=[cuir])
        pbox, pc = _dorsal_box(gid_b + "_powder_box", pm, -0.03, 0.0, 0.15, 0.15, 0.052, p_crim)
        mast_t = pm + np.array([0.0, 0.034, 0.28])
        mast = tube(gid_b + "_mast", [pc + np.array([0.0, 0.010, -0.06]), mast_t], 0.010, p_brass, n=8, rigid_joint="Spine2")
        finial = rosette(gid_b + "_finial", mast_t, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, p_brass, n=12, thick=0.012, rigid_joint="Spine2")
        tugs = [
            tassel(f"{gid_b}_tug_{tg}", mast_t + np.array([sgn * 0.036, 0.0, -0.02]), 0.13, 0.016, p_crim, rigid_joint="Spine2")
            for sgn, tg in ((-1.0, "R"), (1.0, "L"))
        ]
        items.append(_chn_compile(gid_b, "Janissary Brass Tugh Horsetail Back-Standard", "back", _lock_dorsal([pad_pts, pbox, mast, finial, tugs])))
        return items


def _tier_22_temple_ordinator(s: str) -> List[Dict[str, Any]]:
    """22. `temple_ordinator` — FLAGSHIP 24k Gold Indoril-Aztec Ancestor War-Mask + Mitered High Collar + Smooth Calcined Ash-Resin Cuirass!"""
    with tier_sumptuary_scope("temple_ordinator"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_gold = P("chn_solar_gold", 0.02, [
            B("top", 0.0, 0.014, "solid", "chn_jade_inlay"),
            B("bottom", 0.0, 0.014, "solid", "chn_jade_inlay"),
        ], fabric="metal.gold")
        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_solar_gold")
        p_emerald = P("chn_jade_inlay", 0.03, [
            B("bottom", 0.0, 0.045, "chn_emerald_frieze", "chn_solar_gold", "chn_jade_inlay", 0.05),
        ], [PN(0.0, 1.0, "chn_emerald_frieze", "chn_solar_gold", "chn_jade_inlay", 0.18)], fabric="cloth.silk")
        p_purp = P("chn_imperial_purple", 0.035, [B("bottom", 0.0, 0.045, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple")], fabric="cloth.silk")

        # HEAD: Flagship Outside-In 24k Golden Ancestor War-Mask + Third Eye + Towering Indoril Solar Fan-Crest + Bone-Paste Bowl
        gid_h = f"chn_{s}_ordinator_war_mask"
        bowl = _tag_bonepaste(_spherical_skull_bowl(gid_h + "_bowl", p_bone, f_brow=0.64, ease=0.0185))
        nape = _tag_bonepaste(_extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_bone, drop=0.072, flare=0.024))
        mask_pts = _outside_in_visage_mask(
            gid_h + "_mask", p_gold,
            P("chn_jade_inlay", 0.02, fabric="metal.gold"),
            P("chn_obsidian", 0.01, fabric="stone.obsidian.pancake_flaked"),
            third_eye_paint=P("chn_jade_inlay", 0.015, fabric="beads.glass"),
        )
        comb = crest(gid_h + "_crest", 0.088, p_gold, rows=7, cols=17, sweep=0.045, a0=-0.90, a1=1.40, base_ease=0.0185, thick=0.012, host_part=bowl)
        items.append(_chn_compile(gid_h, "Ordinator 24k Golden Ancestor War-Mask & Solar Crest", "head", [bowl, nape, mask_pts, comb], covers_hair=True, covers_face=True))

        # TORSO: Mitered High Indoril Collar + Smooth Solidified Calcined Ash-Resin Cuirass (0% chitin!) + Emerald-Gold Frieze
        gid_t = f"chn_{s}_ordinator_cuirass"
        trunk = _tag_pbr(torso_tube(gid_t + "_under", TOP - 0.006, WAIST - 0.058, 0.021, p_emerald, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.45)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_purp), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.42)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        cuir_plate = _solid_bonepaste_plastron(gid_t + "_ash_resin_cuirass", p_bone, [trunk], core.SHOULDER - 0.018, WAIST + 0.014, clearance=0.0110)
        miter = _tag_bonepaste(_mitered_indoril_collar(gid_t + "_miter_collar", p_bone, [trunk, cuir_plate], height_back=0.046))
        gorg = _proud_gorget(gid_t + "_gold_gorget", 0.116, p_gold, [trunk, cuir_plate], drop=0.088, v_point=0.026, clearance=0.0105)
        plds = _tag_bonepaste(_proud_pauldrons(gid_t, p_bone, [trunk, gorg], reach=0.23))
        belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.042, WAIST + 0.034, p_gold, [trunk, cuir_plate]), pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.32)
        krug = _centerline_medallion(gid_t + "_third_eye_seal", CHEST + 0.015, 0.038, p_gold, [trunk, cuir_plate, gorg], boss_paint=P("chn_jade_inlay", 0.02, fabric="beads.glass"))
        items.append(_chn_compile(gid_t, "Ordinator Mitered Collar & Calcined Ash-Resin Cuirass", "torso", [trunk, slvs, cuir_plate, miter, gorg, plds, belt, krug]))

        gid_g = f"chn_{s}_ordinator_gauntlets"
        items.append(_chn_compile(gid_g, "Ordinator Calcined Ash-Resin & 24k Gold Gauntlets", "gloves", _tag_bonepaste(_sealed_gloves(gid_g, p_bone, p_emerald, finger_paint=p_gold))))

        gid_l = f"chn_{s}_ordinator_tassets"
        trw = _tag_pbr(_tucked_trousers(gid_l, p_purp, bag=0.010), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.40)
        tas = _tag_bonepaste(hinged_tassets(gid_l, p_bone, trim_paint=p_gold, lames=4, ease=0.026))
        stole = _tag_pbr(_open_front_stole(gid_l + "_dhelv_stole", p_emerald, trw, WAIST - 0.038, KNEE + 0.08, hw_top=0.046, hw_bot=0.056), pattern="_chn/ordinator_stole_open", pat_albedo_mix=0.88)
        items.append(_chn_compile(gid_l, "Ordinator Blïtrit Shalvar, Ash-Resin Tassets & Dhelv Stole", "legs", [trw, tas, stole], legged=True))

        gid_f = f"chn_{s}_ordinator_greaves"
        items.append(_chn_compile(gid_f, "Ordinator Ash-Resin & 24k Gold Greave-Boots", "feet", _tag_bonepaste(_proud_boots(gid_f, p_gold, p_bone, cuff_paint=p_gold, top=0.44))))

        gid_b = f"chn_{s}_ordinator_halo_seal"
        pad_pts, pm = _dorsal_pad(gid_b, p_bone, host_torso=[trunk, cuir_plate])
        c_halo = pm + np.array([0.0, 0.042, 0.16])
        r_h = 0.175
        pylons = [
            tube(f"{gid_b}_pyl_{tg}", [pm + np.array([sgn * 0.046, 0.018, -0.02]), c_halo + np.array([sgn * r_h * 0.48, 0.0, -r_h * 0.84])], 0.0095, p_gold, n=6, rigid_joint="Spine2")
            for sgn, tg in ((-1.0, "R"), (1.0, "L"))
        ]
        ring_pts = [c_halo + np.array([r_h * math.sin(th), 0.0, r_h * math.cos(th)]) for th in np.linspace(0.0, 2.0 * math.pi, 9)]
        hring = tube(gid_b + "_hring", ring_pts, 0.011, p_gold, n=8, rigid_joint="Spine2")
        seals = [
            _tag_pbr(tassel(f"{gid_b}_seal_{tg}", c_halo + np.array([sgn * 0.105, 0.0, -0.095]), 0.14, 0.016, P("chn_ichca_ecru", 0.04, [B("bottom", 0.0, 0.025, "solid", "chn_porphyry_red")], fabric="cloth.linen.sea"), rigid_joint="Spine2"), pattern="_chn/vothic_dhelv_prayer", pat_albedo_mix=0.80)
            for sgn, tg in ((-1.0, "R"), (1.0, "L"))
        ]
        items.append(_chn_compile(gid_b, "Ordinator 24k Solar Halo-Standard & Dhelv Scripture Seals", "back", _lock_dorsal([pad_pts, pylons, hring, seals])))
        return items


def _tier_23_sun_high_priest(s: str) -> List[Dict[str, Any]]:
    """23. `sun_high_priest` — 24k GOLD WHITELISTED Temple Canton Crimson-and-Gold High Hierophant (`temple_core`)."""
    with tier_sumptuary_scope("sun_high_priest"):
        TOP, CHEST, WAIST, ANKLE = core.TOP, core.CHEST, core.WAIST, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_vest = P("chn_porphyry_red", 0.03, [
            B("bottom", 0.0, 0.085, "chn_tapestry_temple", "chn_solar_gold", "chn_imperial_purple", 0.05),
            B("top", 0.0, 0.028, "solid", "chn_solar_gold"),
        ], [PN(0.0, 1.0, "chn_tapestry_tzin", "chn_solar_gold", "chn_porphyry_red", 0.22)], fabric="cloth.silk")
        p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.012, "solid", "chn_porphyry_red")], fabric="metal.gold")
        p_jade = P("chn_jade_inlay", 0.03, [B("bottom", 0.0, 0.032, "chn_xicalcoliuhqui_step", "chn_solar_gold", "chn_porphyry_red")], fabric="cloth.silk")
        p_obs = P("chn_obsidian", 0.015, fabric="stone.obsidian.pancake_flaked")

        gid_h = f"chn_{s}_priest_solar_mitre"
        liner = _spherical_skull_bowl(gid_h + "_cap", p_vest, f_brow=0.64, ease=0.0175)
        mitre = _tag_pbr(tower_hat(gid_h + "_mitre", 0.23, lambda u: 1.0 - 0.18 * u + 0.05 * math.cos(u * 4.0 * math.pi), p_vest, f=0.64, ease=0.020, rows=14, n=36), pattern="voth/tapestry-temple", pat_albedo_mix=0.45)
        rays = fan(gid_h + "_rays", 0.088, 0.205, 1.15, p_gold, rows=7, cols=15, tilt=0.12, back=0.015, curl=0.02, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "Tiered Aztec-Velothi Crimson-and-Gold Solar Mitre", "head", [liner, mitre, rays], covers_hair=True))

        gid_t = f"chn_{s}_priest_vestment"
        robe = _tag_pbr(torso_tube(gid_t + "_trunk", TOP - 0.006, WAIST - 0.056, 0.022, p_vest, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="voth/tapestry-temple", pat_albedo_mix=0.44)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_vest), pattern="voth/tapestry-tzintzun", pat_albedo_mix=0.40)
        _pre_expand_trunk_for_sleeves(robe, slvs)
        col = stand_collar(gid_t + "_col", p_gold, high=0.034)
        quech = _proud_gorget(gid_t + "_quech", 0.118, p_jade, [robe], drop=0.096, v_point=0.026)
        belt = _proud_belt(gid_t + "_sash", WAIST - 0.044, WAIST + 0.036, p_gold, [robe])
        pect = _centerline_medallion(gid_t + "_sun_mirror", CHEST + 0.014, 0.042, p_gold, [robe, quech], boss_paint=p_obs)
        items.append(_chn_compile(gid_t, "Crimson-and-Gold High Hierophant Vestment & Quechquemitl", "torso", [robe, slvs, col, quech, belt, pect]))

        gid_g = f"chn_{s}_priest_cuffs"
        items.append(_chn_compile(gid_g, "Ritual 24k Gold-Filigree & Jadeite Hierophant Cuffs", "gloves", _sealed_gloves(gid_g, p_gold, p_vest, finger_paint=p_gold)))

        gid_l = f"chn_{s}_priest_underrobe"
        robed = _robed_salvar_legs(gid_l, p_vest, p_vest, ANKLE + 0.08, flare=0.130)
        _tag_pbr(robed[-1], pattern="_chn/vothic_royal_hem_tube", pat_albedo_mix=0.46)
        items.append(_chn_compile(gid_l, "Liturgical Crimson-and-Gold Vestment Skirt & Under-Shalvar", "legs", robed, legged=True))

        gid_f = f"chn_{s}_priest_calcei"
        items.append(_chn_compile(gid_f, "Gilded Temple Platform Calcei", "feet", _proud_boots(gid_f, p_gold, p_vest, cuff_paint=p_gold, top=0.38)))

        gid_b = f"chn_{s}_priest_sun_arch"
        pad_pts, pm = _dorsal_pad(gid_b, p_gold, host_torso=[robe])
        m_ctr = pm + np.array([0.0, 0.036, 0.11])
        mrim = rosette(gid_b + "_mrim", m_ctr, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.110, p_gold, n=16, thick=0.015, rigid_joint="Spine2")
        mobs = rosette(gid_b + "_mobs", m_ctr + np.array([0.0, 0.008, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.076, p_obs, n=14, thick=0.011, rigid_joint="Spine2")
        arms = []
        for sgn, tg in ((-1.0, "R"), (1.0, "L")):
            p1 = m_ctr + np.array([sgn * 0.110, 0.0, 0.0])
            arms.append(tube(f"{gid_b}_arm_{tg}", [pm + np.array([sgn * 0.048, 0.018, 0.0]), p1], 0.010, p_gold, n=8, rigid_joint="Spine2"))
            arms.append(tassel(f"{gid_b}_censer_{tg}", p1, 0.11, 0.018, p_gold, rigid_joint="Spine2"))
        items.append(_chn_compile(gid_b, "Obsidian Sun-Mirror & Twin 24k Gold Incense-Burner Arch", "back", _lock_dorsal([pad_pts, mrim, mobs, arms])))
        return items


def _tier_24_grey_penitent(s: str) -> List[Dict[str, Any]]:
    """24. `grey_penitent` — Temple Canton Ash-Smeared Grey Penitent Flagellant (`temple_core`, 0% gold!)."""
    with tier_sumptuary_scope("grey_penitent"):
        TOP, CHEST, WAIST, ANKLE = core.TOP, core.CHEST, core.WAIST, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_grey = P("chn_penitent_grey", 0.07, [
            B("bottom", 0.0, 0.065, "chn_blitrit_brocade", "chn_ash_white", "chn_obsidian", 0.05),
            B("top", 0.0, 0.020, "solid", "chn_ash_white"),
        ], fabric="cloth.weave.burlap")
        p_iron = P("chn_skarn_iron", 0.04, fabric="metal.iron")

        gid_h = f"chn_{s}_penitent_hood"
        cowl = hood(gid_h + "_cowl", p_grey, ease=0.024, ease_low=0.036, open_front=0.80, low=-0.18, peak=0.06, high=1.08)
        veil = _outside_in_visage_mask(gid_h + "_veil", P("chn_ash_white", 0.06, fabric="cloth.weave.burlap"), p_iron, P("chn_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked"))
        items.append(_chn_compile(gid_h, "Ash-Smeared Grey Penitent Hood & Branded Veil", "head", [cowl, veil], covers_hair=True, covers_face=True))

        gid_t = f"chn_{s}_penitent_sackcloth"
        robe = _tag_pbr(torso_tube(gid_t + "_trunk", TOP - 0.006, WAIST - 0.056, 0.022, p_grey, ease_bottom=0.019, n=46, rows=15, hull_from=CHEST + 0.02), pattern="_chn/vothic_dhelv_prayer", pat_albedo_mix=0.28)
        slvs = _tapered_sleeves(gid_t, p_grey)
        _pre_expand_trunk_for_sleeves(robe, slvs)
        col = stand_collar(gid_t + "_col", p_grey, high=0.032)
        chain_x = _proud_baldric(gid_t + "_chain", p_iron, [robe], width=0.046)
        girdle = _proud_belt(gid_t + "_girdle", WAIST - 0.038, WAIST + 0.028, p_iron, [robe, chain_x], clearance=0.0104)
        items.append(_chn_compile(gid_t, "Ash-Smeared Grey Penitent Sackcloth & Skarn-Iron Chains", "torso", [robe, slvs, col, chain_x, girdle]))

        gid_g = f"chn_{s}_penitent_shackles"
        items.append(_chn_compile(gid_g, "Ash-Wrapped Forearms & Skarn-Iron Penance Shackles", "gloves", _sealed_gloves(gid_g, p_iron, p_grey, finger_paint=p_grey)))

        gid_l = f"chn_{s}_penitent_breeches"
        robed = _robed_salvar_legs(gid_l, p_grey, p_grey, ANKLE + 0.09, flare=0.115)
        items.append(_chn_compile(gid_l, "Ash-Grey Penitent Sackcloth Robe Skirt & Breeches", "legs", robed, legged=True))

        gid_f = f"chn_{s}_penitent_sandals"
        items.append(_chn_compile(gid_f, "Rough Hemp-and-Ash Penance Sandals", "feet", _temple_platform_sandals(gid_f, P("chn_char_wood", 0.06, fabric="straw.plaited"), p_grey), bare_skin_keep=True))

        gid_b = f"chn_{s}_penitent_chain_wheel"
        pad_pts, pm = _dorsal_pad(gid_b, P("chn_char_wood", 0.06, fabric="leather.cuir_bouilli"), host_torso=[robe])
        w_ctr = pm + np.array([0.0, 0.034, 0.04])
        wheel_pts = [w_ctr + np.array([0.102 * math.cos(th), 0.0, 0.102 * math.sin(th)]) for th in np.linspace(0.0, 2.0 * math.pi, 13)]
        wheel = tube(gid_b + "_wheel", wheel_pts, 0.012, p_iron, n=8, rigid_joint="Spine2")
        scourge = [
            tassel(f"{gid_b}_scourge_{k}", w_ctr + np.array([xo, 0.0, -0.05]), 0.10, 0.013, p_iron, rigid_joint="Spine2")
            for k, xo in enumerate((-0.024, 0.0, 0.024))
        ]
        items.append(_chn_compile(gid_b, "Forged Skarn-Iron Penance Wheel & Three-Chain Scourge", "back", _lock_dorsal([pad_pts, wheel, scourge])))
        return items


# ===========================================================================================================
# 5. FOUR NET-NEW LORE-GAP TIERS & FOUR NAMED HEROES / RECRUITABLE PC (`chn_{m,f}_*`)
# ===========================================================================================================
def _tier_25_temora_clove_factor(s: str) -> List[Dict[str, Any]]:
    """25. `temora_clove_factor` (`region: 'spice_captaincy'`, `L: vth_spiced_xocolatl_gourd`, 0% 24k gold!)."""
    with tier_sumptuary_scope("temora_clove_factor"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_clove = P("chn_clove_russet", 0.04, [
            B("bottom", 0.0, 0.065, "chn_banner_rust", "chn_ash_gold", "chn_murex_purple", 0.05),
            B("top", 0.0, 0.022, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_banner_rust", "chn_spice_cinnamon", "chn_clove_russet", 0.22)], fabric="cloth.bazin.damask")
        p_murex = P("chn_murex_purple", 0.04, [
            B("bottom", 0.0, 0.045, "chn_blitrit_brocade", "chn_ash_white", "chn_murex_purple", 0.05),
        ], fabric="cloth.silk")
        p_cinn = P("chn_spice_cinnamon", 0.04, [B("bottom", 0.0, 0.030, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_clove_russet")], fabric="cloth.silk.shot")
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")
        p_reed = P("chn_totora_reed", 0.05, [B("bottom", 0.0, 0.020, "solid", "chn_clove_russet")], fabric="straw.reed.plaited")

        gid_h = f"chn_{s}_temora_spice_kavuk"
        cap = _spherical_skull_bowl(gid_h + "_cap", p_clove, f_brow=0.65, ease=0.0165)
        trb = turban(gid_h + "_kavuk", p_murex, wrap_paint=p_cinn, jewel_paint=p_brass, size=0.68, ribbons=4)
        items.append(_chn_compile(gid_h, "Temora Murex-and-Cinnamon Spice-Factor Kavuk", "head", [cap, trb], covers_hair=True))

        gid_t = f"chn_{s}_temora_clove_kaftan"
        kaftan = _tag_pbr(torso_tube(gid_t + "_kaftan", TOP - 0.006, WAIST - 0.056, 0.022, p_clove, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="voth/banner-glyph-rust", pat_albedo_mix=0.45)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_cinn), pattern="voth/banner-glyph-rust", pat_albedo_mix=0.38)
        _pre_expand_trunk_for_sleeves(kaftan, slvs)
        miter = _mitered_indoril_collar(gid_t + "_hlaalu_col", P("chn_ichca_ecru", 0.04, fabric="cloth.silk"), [kaftan])
        quech = _proud_gorget(gid_t + "_quech", 0.112, p_murex, [kaftan], drop=0.090, v_point=0.024)
        belt = _proud_pouch_belt(gid_t + "_pb", p_brass, p_clove, [kaftan])
        tally = _centerline_medallion(gid_t + "_scale_med", CHEST + 0.014, 0.034, p_brass, [kaftan, quech], boss_paint=p_murex)
        items.append(_chn_compile(gid_t, "Temora Clove-Brocade Kaftan & Murex Quechquemitl", "torso", [kaftan, slvs, miter, quech, belt, tally]))

        gid_g = f"chn_{s}_temora_factor_cuffs"
        items.append(_chn_compile(gid_g, "Tooled Clove-Leather & Brass Spice-Purser Cuffs", "gloves", _sealed_gloves(gid_g, p_clove, P("chn_ichca_ecru", 0.04, fabric="cloth.silk"), finger_paint=p_brass)))

        gid_l = f"chn_{s}_temora_murex_salvar"
        robed = _robed_salvar_legs(gid_l, p_murex, p_clove, KNEE + 0.04, flare=0.110)
        _tag_pbr(robed[-1], pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.42)
        items.append(_chn_compile(gid_l, "Temora Murex Bay-Purple Shalvar & Clove Kaftan Skirt", "legs", robed, legged=True))

        gid_f = f"chn_{s}_temora_upturned_yemeni"
        items.append(_chn_compile(gid_f, "Cinnamon-Morocco & Brass Upturned Yemeni Boots", "feet", _proud_boots(gid_f, P("chn_char_wood", 0.04, fabric="leather.cuir_bouilli"), p_clove, cuff_paint=p_brass, upturned_paint=p_brass, top=0.36)))

        gid_b = f"chn_{s}_temora_clove_bale_pack"
        pad_pts, pm = _dorsal_pad(gid_b, p_clove, host_torso=[kaftan])
        bale, pc = _dorsal_box(gid_b + "_bale", pm, -0.02, 0.0, 0.17, 0.20, 0.068, p_reed)
        beam = tube(gid_b + "_scale_beam", [pc + np.array([-0.095, 0.022, 0.115]), pc + np.array([0.095, 0.022, 0.115])], 0.010, p_brass, n=8, rigid_joint="Spine2")
        seal = rosette(gid_b + "_wax_seal", pc + np.array([0.0, 0.036, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.042, p_brass, n=12, thick=0.010, rigid_joint="Spine2")
        items.append(_chn_compile(gid_b, "Brass-Bound Temora Clove-Bale Chest & Merchant Scale", "back", _lock_dorsal([pad_pts, bale, beam, seal])))
        return items


def _tier_26_voth_bireme_trierarch(s: str) -> List[Dict[str, Any]]:
    """26. `voth_bireme_trierarch` (`region: 'inner_crater'`, `R: msh_voth_elegant_kilij`, `L: vth_bireme_boarding_grapnel`)."""
    with tier_sumptuary_scope("voth_bireme_trierarch"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_ind = P("chn_almua_indigo", 0.04, [
            B("bottom", 0.0, 0.050, "chn_filigree_purple", "chn_ash_gold", "chn_murex_purple", 0.05),
        ], [PN(0.0, 1.0, "chn_banner_blue", "chn_ash_gold", "chn_almua_indigo", 0.20)], fabric="cloth.canvas.oiled")
        p_ichca = P("chn_ichca_ecru", 0.05, [
            B("bottom", 0.0, 0.045, "chn_xicalcoliuhqui_step", "chn_ash_gold", "chn_almua_indigo", 0.05),
        ], fabric="cloth.quilted.diamond")
        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_sunstep_bronze")
        p_brz = P("chn_sunstep_bronze", 0.03, [B("bottom", 0.0, 0.012, "solid", "chn_ash_gold")], fabric="metal.bronze")
        p_brass = P("chn_ash_gold", 0.025, fabric="metal.brass")

        gid_h = f"chn_{s}_trierarch_naval_chichak"
        bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_brz, f_brow=0.65, ease=0.0185), relief="watered_fluted")
        brow = _tag_bonepaste(_brow_band(gid_h + "_bone_brow", p_bone, f0=0.65, f1=0.78, ease=0.0225))
        nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_ind, drop=0.072, flare=0.024)
        plume = crest(gid_h + "_plume", 0.048, P("chn_porphyry_red", 0.04, fabric="plumage.feathers.raptor"), rows=6, cols=15, sweep=0.04, host_part=bowl)
        items.append(_chn_compile(gid_h, "Bireme Trierarch Tin-Bronze & Bone-Paste Naval Chichak", "head", [bowl, brow, nape, plume], covers_hair=True))

        gid_t = f"chn_{s}_trierarch_marine_cuirass"
        trunk = torso_tube(gid_t + "_ichca", TOP - 0.006, WAIST - 0.058, 0.022, p_ichca, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_ind), pattern="voth/banner-glyph-blue", pat_albedo_mix=0.44)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        plastron = _solid_bonepaste_plastron(gid_t + "_plastron", p_bone, [trunk], core.SHOULDER - 0.020, WAIST + 0.016)
        col = stand_collar(gid_t + "_col", p_brz, high=0.032)
        gorg = _proud_gorget(gid_t + "_gorg", 0.114, p_brz, [trunk, plastron], drop=0.090, v_point=0.024)
        plds = _tag_bonepaste(_proud_pauldrons(gid_t, p_bone, [trunk, gorg]))
        baldric = _proud_baldric(gid_t + "_baldric", p_brass, [trunk, plastron, gorg], width=0.050, clearance=0.0108)
        belt = _tag_pbr(_proud_belt(gid_t + "_sash", WAIST - 0.040, WAIST + 0.032, P("chn_imperial_purple", 0.04, fabric="cloth.brocade.damask"), [trunk, plastron, baldric], clearance=0.0108), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.48)
        compass = _centerline_medallion(gid_t + "_compass_krug", CHEST + 0.015, 0.038, p_brass, [trunk, plastron, gorg, baldric], boss_paint=p_brz)
        items.append(_chn_compile(gid_t, "Bireme Trierarch Brine-Ichcahuipilli & Bone-Paste Cuirass", "torso", [trunk, slvs, plastron, col, gorg, plds, baldric, belt, compass]))

        gid_g = f"chn_{s}_trierarch_boarding_vambraces"
        items.append(_chn_compile(gid_g, "Tin-Bronze & Tarred Leather Boarding Vambraces", "gloves", _sealed_gloves(gid_g, p_brz, P("chn_obsidian", 0.05, fabric="cloth.oilskin.tarred_seams"), finger_paint=p_brass)))

        gid_l = f"chn_{s}_trierarch_deck_salvar"
        trw = _tag_pbr(_tucked_trousers(gid_l, p_ind, ease=0.015, bag=0.015), pattern="voth/banner-glyph-blue", pat_albedo_mix=0.42)
        tas = _tag_bonepaste(hinged_tassets(gid_l, p_bone, trim_paint=p_brz, lames=3, ease=0.025))
        items.append(_chn_compile(gid_l, "Sea-Indigo Marine Shalvar & Bone-Paste Tassets", "legs", [trw, tas], legged=True))

        gid_f = f"chn_{s}_trierarch_deck_boots"
        items.append(_chn_compile(gid_f, "Tarred-Sole Sea-Indigo & Bronze Deck Greave-Boots", "feet", _proud_boots(gid_f, P("chn_obsidian", 0.05, fabric="leather.cuir_bouilli"), p_ind, cuff_paint=p_brz, top=0.44)))

        gid_b = f"chn_{s}_trierarch_pennon_cape"
        cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.06, p_ind, [trunk, plastron, gorg, baldric, belt]), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.46)
        items.append(_chn_compile(gid_b, "Salt-Proofed Bireme Trierarch Naval Shoulder-Cape", "back", [cp]))
        return items


def _tier_27_silt_strider_caravan_driver(s: str) -> List[Dict[str, Any]]:
    """27. `silt_strider_caravan_driver` (`region: 'heartland'`, smoked-obsidian ash-goggles, high dust-mantle, 0% chitin!)."""
    with tier_sumptuary_scope("silt_strider_caravan_driver"):
        TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
        items: List[Dict[str, Any]] = []

        p_canvas = P("chn_ash_ochre", 0.05, [
            B("bottom", 0.0, 0.050, "chn_xicalcoliuhqui_step", "chn_ash_white", "chn_deep_plum", 0.05),
        ], fabric="cloth.canvas.oiled")
        p_scarf = P("chn_imperial_purple", 0.04, [
            B("bottom", 0.0, 0.035, "chn_blitrit_brocade", "chn_ash_white", "chn_imperial_purple", 0.05),
        ], fabric="cloth.silk.slub")
        p_resin = _p_bonepaste("chn_bonepaste_warm", "chn_skarn_iron")
        p_brass = P("chn_ash_gold", 0.03, fabric="metal.brass")
        p_iron = P("chn_skarn_iron", 0.03, fabric="metal.iron")
        p_obs = P("chn_obsidian", 0.015, fabric="stone.obsidian.pancake_flaked")

        # HEAD: Layered ash-silk turban-cowl + smoked-obsidian caldera ash-goggles
        gid_h = f"chn_{s}_strider_goggle_turban"
        cowl = hood(gid_h + "_cowl", p_canvas, ease=0.023, ease_low=0.033, open_front=0.86, low=-0.16, high=1.08)
        veil = _outside_in_visage_mask(gid_h + "_scarf_veil", p_scarf, p_brass, p_obs, f_top=0.44, f_bot=-0.03)
        gogs = _outside_in_ash_goggles(gid_h + "_obs_goggles", p_brass, p_obs)
        items.append(_chn_compile(gid_h, "Caravaner Litham-Turban & Smoked-Obsidian Ash-Goggles", "head", [cowl, veil, gogs], covers_hair=True, covers_face=True))

        # TORSO: High mitered Dunmer dust-mantle + layered ash-silk scarf + molded ash-resin shoulder pads (0% chitin!)
        gid_t = f"chn_{s}_strider_dust_mantle"
        coat = torso_tube(gid_t + "_coat", TOP - 0.006, WAIST - 0.058, 0.022, p_canvas, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02)
        slvs = _tapered_sleeves(gid_t, p_canvas)
        _pre_expand_trunk_for_sleeves(coat, slvs)
        miter = _mitered_indoril_collar(gid_t + "_high_dust_col", p_scarf, [coat], height_back=0.046)
        mantle = _tag_pbr(_proud_gorget(gid_t + "_dust_mantle", 0.118, p_scarf, [coat], drop=0.098, v_point=0.026), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.42)
        plds = _tag_bonepaste(_proud_pauldrons(gid_t, p_resin, [coat, mantle]))
        baldric = _proud_baldric(gid_t + "_goad_strap", P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), [coat, mantle], width=0.052)
        belt = _proud_pouch_belt(gid_t + "_pb", p_iron, p_canvas, [coat, baldric], clearance=0.0106)
        items.append(_chn_compile(gid_t, "High-Collared Dunmer Dust-Mantle & Ash-Resin Caravan Coat", "torso", [coat, slvs, miter, mantle, plds, baldric, belt]))

        gid_g = f"chn_{s}_strider_rein_gauntlets"
        items.append(_chn_compile(gid_g, "Buckskin & Molded Ash-Resin Rein-Handling Gauntlets", "gloves", _tag_bonepaste(_sealed_gloves(gid_g, p_resin, P("chn_jaguar_umber", 0.05, fabric="leather.buckskin")))))

        gid_l = f"chn_{s}_strider_caravan_salvar"
        trw = _tucked_trousers(gid_l, P("chn_reed_olive", 0.05, [B("bottom", 0.0, 0.045, "solid", "chn_deep_plum")], fabric="cloth.quilted"), ease=0.015, bag=0.015)
        items.append(_chn_compile(gid_l, "Quilted Heartland Caravan Riding Shalvar", "legs", trw, legged=True))

        gid_f = f"chn_{s}_strider_stirrup_boots"
        items.append(_chn_compile(gid_f, "Wrapped Volcanic-Ash & Skarn-Iron Stirrup Boots", "feet", _proud_boots(gid_f, p_iron, P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), cuff_paint=p_canvas, top=0.48)))

        gid_b = f"chn_{s}_strider_lantern_pack"
        pad_pts, pm = _dorsal_pad(gid_b, p_canvas, host_torso=[coat])
        pack_b, pc = _dorsal_box(gid_b + "_pack", pm, -0.02, 0.0, 0.17, 0.21, 0.066, P("chn_totora_reed", 0.05, fabric="straw.reed.plaited"))
        coil = rosette(gid_b + "_rope_coil", pc + np.array([-0.045, 0.036, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052, P("chn_ichca_ecru", 0.06, fabric="straw.plaited"), n=14, thick=0.014, rigid_joint="Spine2")
        lantern = _tag_pbr(blob(gid_b + "_lantern", pc + np.array([0.055, 0.038, 0.04]), (0.048, 0.048, 0.072), P("chn_amber_lens", 0.02, [B("top", 0.0, 0.02, "solid", "chn_ash_gold")], fabric="beads.glass"), n=10, rows=5, out=BACK_DIR, rigid_joint="Spine2"), emissive_rgb=(0.75, 0.34, 0.06))
        items.append(_chn_compile(gid_b, "Caravan Tether-Rope Pack & Amber Storm-Lantern", "back", _lock_dorsal([pad_pts, pack_b, coil, lantern])))
        return items


def _tier_28_driyan_shumari_scribe(s: str) -> List[Dict[str, Any]]:
    """28. `driyan_shumari_scribe` (`region: 'heartland'`, kaunakes-trimmed wool robe + bilingual Vothic/Shumari script!)."""
    with tier_sumptuary_scope("driyan_shumari_scribe"):
        TOP, CHEST, WAIST, ANKLE = core.TOP, core.CHEST, core.WAIST, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_wool = P("chn_ichca_ecru", 0.04, [
            B("bottom", 0.0, 0.080, "chn_kaunakes_tufts", "chn_shumari_lapis", "chn_ichca_ecru", 0.05),
            B("top", 0.0, 0.022, "solid", "chn_shumari_lapis"),
        ], [PN(0.0, 1.0, "chn_shumari_tiraz", "chn_sunstep_bronze", "chn_ichca_ecru", 0.16)], fabric=WOOL)
        p_lapis = P("chn_shumari_lapis", 0.04, [
            B("bottom", 0.0, 0.040, "chn_shumari_frieze", "chn_ash_gold", "chn_shumari_lapis", 0.04),
        ], fabric="cloth.bazin.damask")
        p_plum = P("chn_murex_purple", 0.04, [B("bottom", 0.0, 0.035, "chn_kaunakes_tufts", "chn_ash_gold", "chn_murex_purple")], fabric=WOOL)
        p_brz = P("chn_sunstep_bronze", 0.03, fabric="metal.bronze")

        gid_h = f"chn_{s}_scribe_bilingual_kafesi"
        cap = _spherical_skull_bowl(gid_h + "_cap", p_lapis, f_brow=0.64, ease=0.0175)
        kaf = _tag_pbr(tower_hat(gid_h + "_kafesi", 0.15, lambda u: 1.0 + 0.10 * math.sin(u * math.pi), p_wool, f=0.64, ease=0.020, rows=10, n=36), pattern="_chn/driyan_bilingual_tube", pat_albedo_mix=0.52)
        band_b = _brow_band(gid_h + "_tiraz_band", p_lapis, f0=0.64, f1=0.74, ease=0.022)
        items.append(_chn_compile(gid_h, "Driyan Bilingual Tiraz Scribe Kafesi Cap", "head", [cap, kaf, band_b], covers_hair=True))

        gid_t = f"chn_{s}_scribe_kaunakes_robe"
        robe = _tag_pbr(torso_tube(gid_t + "_robe", TOP - 0.006, WAIST - 0.056, 0.022, p_wool, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="shumari/sumaru-kattu-tiraz", pat_albedo_mix=0.35)
        slvs = _tapered_sleeves(gid_t, p_wool)
        _pre_expand_trunk_for_sleeves(robe, slvs)
        col = stand_collar(gid_t + "_col", p_lapis, high=0.032)
        shawl = _proud_gorget(gid_t + "_kaunakes_capelet", 0.112, p_plum, [robe], drop=0.092, v_point=0.022)
        baldric = _proud_baldric(gid_t + "_stylus_strap", P("chn_char_wood", 0.05, fabric="leather.polished"), [robe, shawl], width=0.048, clearance=0.0106)
        belt = _tag_pbr(_proud_belt(gid_t + "_sash", WAIST - 0.042, WAIST + 0.034, p_lapis, [robe, baldric], clearance=0.0106), pattern="shumari/kattu-frieze", pat_albedo_mix=0.45)
        seal = _centerline_medallion(gid_t + "_cylinder_seal", WAIST - 0.002, 0.030, p_brz, [robe, belt], boss_paint=p_lapis)
        items.append(_chn_compile(gid_t, "Driyan Kaunakes-Trimmed Scribe Robe & Cylinder-Seal Sash", "torso", [robe, slvs, col, shawl, baldric, belt, seal]))

        gid_g = f"chn_{s}_scribe_ink_cuffs"
        items.append(_chn_compile(gid_g, "Lapis Tiraz Linen Scribe Cuffs & Ink-Wraps", "gloves", _sealed_gloves(gid_g, p_lapis, P("chn_char_wood", 0.05, fabric="leather.polished"), finger_paint=p_brz)))

        gid_l = f"chn_{s}_scribe_pleated_salvar"
        robed = _robed_salvar_legs(gid_l, p_lapis, p_wool, ANKLE + 0.08, flare=0.120)
        _tag_pbr(robed[-1], relief="pleated_hakama")
        stole = _tag_pbr(_open_front_stole(gid_l + "_bilingual_stole", p_wool, robed, WAIST - 0.036, core.KNEE + 0.02, hw_top=0.054, hw_bot=0.066), pattern="_chn/driyan_bilingual_open", pat_albedo_mix=0.92, pat_normal_mix=0.82)
        items.append(_chn_compile(gid_l, "Kaunakes-Trimmed Wool Robe Skirt & Bilingual Truce Stole", "legs", [robed, stole], legged=True))

        gid_f = f"chn_{s}_scribe_archivist_yemeni"
        items.append(_chn_compile(gid_f, "Upturned Murex-and-Tan Archivist Yemeni Shoes", "feet", _proud_boots(gid_f, P("chn_char_wood", 0.05, fabric="leather.cuir_bouilli"), p_plum, upturned_paint=p_brz, top=0.30)))

        gid_b = f"chn_{s}_scribe_tablet_satchel"
        pad_pts, pm = _dorsal_pad(gid_b, P("chn_char_wood", 0.05, fabric="leather.cuir_bouilli"), host_torso=[robe])
        chest_b, pc = _dorsal_box(gid_b + "_tablet_chest", pm, -0.02, 0.0, 0.17, 0.19, 0.060, P("chn_char_wood", 0.04, [B("top", 0.0, 0.02, "solid", "chn_sunstep_bronze")], fabric="leather.polished"))
        scrolls = [
            tube(f"{gid_b}_scroll_{k}", [pc + np.array([-0.085, 0.012, zo]), pc + np.array([0.085, 0.012, zo])], 0.020, _p_bonepaste("chn_bonepaste_light", "chn_sunstep_bronze"), n=10, rigid_joint="Spine2")
            for k, zo in enumerate((0.11, -0.11))
        ]
        items.append(_chn_compile(gid_b, "Partitioned Clay-Tablet Ledger Chest & Scroll Tubes", "back", _lock_dorsal([pad_pts, chest_b, scrolls])))
        return items


def _tier_29_hero_high_hierophant_of_shim(s: str) -> List[Dict[str, Any]]:
    """29. `hero_high_hierophant_of_shim` — 24k GOLD WHITELISTED Supreme Pontiff of Shim (`temple_core`, `share=0.0`)."""
    with tier_sumptuary_scope("hero_high_hierophant_of_shim"):
        TOP, CHEST, WAIST, ANKLE = core.TOP, core.CHEST, core.WAIST, core.ANKLE
        items: List[Dict[str, Any]] = []

        p_purp_gold = P("chn_imperial_purple", 0.03, [
            B("bottom", 0.0, 0.085, "chn_tapestry_tzin", "chn_solar_gold", "chn_porphyry_red", 0.05),
            B("top", 0.0, 0.028, "solid", "chn_solar_gold"),
        ], [PN(0.0, 1.0, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.24)], fabric="cloth.brocade.damask")
        p_crim_velv = P("chn_porphyry_red", 0.03, [
            B("bottom", 0.0, 0.065, "chn_tapestry_temple", "chn_solar_gold", "chn_imperial_purple", 0.05),
        ], fabric="cloth.velvet.cut")
        p_gold = P("chn_solar_gold", 0.018, [B("bottom", 0.0, 0.012, "solid", "chn_jade_inlay")], fabric="metal.gold")
        p_jade = P("chn_jade_inlay", 0.025, [B("bottom", 0.0, 0.028, "solid", "chn_solar_gold")], fabric="stone.ammolite.opalshell")
        p_obs = P("chn_obsidian", 0.015, fabric="stone.obsidian.pancake_flaked")

        gid_h = f"chn_{s}_hero_shim_pontiff_mitre"
        liner = _spherical_skull_bowl(gid_h + "_cap", p_purp_gold, f_brow=0.64, ease=0.0175)
        mitre = _tag_pbr(tower_hat(gid_h + "_mitre", 0.26, lambda u: 1.04 - 0.20 * u + 0.07 * math.cos(u * 6.0 * math.pi), p_purp_gold, f=0.64, ease=0.020, rows=16, n=40), pattern="voth/tapestry-tzintzun", pat_albedo_mix=0.48)
        diadem = _brow_band(gid_h + "_crown", p_gold, f0=0.64, f1=0.77, ease=0.023)
        lappets = _extrude_nape_guard_from_bowl(gid_h + "_lappets", liner, p_crim_velv, drop=0.088, flare=0.026, span_cols=19)
        rays = fan(gid_h + "_halo_rays", 0.095, 0.225, 1.20, p_gold, rows=8, cols=17, tilt=0.10, back=0.016, curl=0.02, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "High Hierophant of Shim Three-Tier 24k Solar Mitre", "head", [liner, mitre, diadem, lappets, rays], covers_hair=True))

        gid_t = f"chn_{s}_hero_shim_hierophant_vestment"
        vest = _tag_pbr(torso_tube(gid_t + "_vestment", TOP - 0.006, WAIST - 0.056, 0.022, p_purp_gold, ease_bottom=0.019, n=50, rows=16, hull_from=CHEST + 0.02), pattern="_chn/vothic_royal_hem_tube", pat_albedo_mix=0.48)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crim_velv), pattern="voth/tapestry-temple", pat_albedo_mix=0.44)
        _pre_expand_trunk_for_sleeves(vest, slvs)
        miter_c = _mitered_indoril_collar(gid_t + "_pontiff_col", p_gold, [vest], height_back=0.044)
        quech = _tag_pbr(_proud_gorget(gid_t + "_jade_quech", 0.120, p_gold, [vest], drop=0.098, v_point=0.028), pattern="_chn/decadent_usekh_collar", pat_albedo_mix=0.85, metallic=0.65, roughness=0.25)
        belt = _proud_belt(gid_t + "_girdle", WAIST - 0.046, WAIST + 0.038, p_gold, [vest])
        pect = _centerline_medallion(gid_t + "_eclipse_mirror", CHEST + 0.015, 0.046, p_gold, [vest, quech], boss_paint=p_obs)
        items.append(_chn_compile(gid_t, "High Hierophant Blïtrit-Gold Vestment & Eclipse Mirror", "torso", [vest, slvs, miter_c, quech, belt, pect]))

        gid_g = f"chn_{s}_hero_shim_sacrificial_gauntlets"
        items.append(_chn_compile(gid_g, "24k Solar-Gold & Obsidian Sacrificial Gauntlets", "gloves", _sealed_gloves(gid_g, p_gold, p_crim_velv, finger_paint=p_obs)))

        gid_l = f"chn_{s}_hero_shim_liturgical_skirt"
        robed = _robed_salvar_legs(gid_l, p_crim_velv, p_purp_gold, ANKLE + 0.07, flare=0.135)
        _tag_pbr(robed[-1], pattern="_chn/vothic_royal_hem_tube", pat_albedo_mix=0.52)
        stole = _tag_pbr(_open_front_stole(gid_l + "_pontiff_stole", p_gold, robed, WAIST - 0.038, 0.085, hw_top=0.062, hw_bot=0.078), pattern="_chn/decadent_gold_stole", pat_albedo_mix=0.90, metallic=0.92, roughness=0.25)
        items.append(_chn_compile(gid_l, "High Hierophant Blïtrit Brocade Skirt & 24k Vothic Stole", "legs", [robed, stole], legged=True))

        gid_f = f"chn_{s}_hero_shim_gilt_calcei"
        items.append(_chn_compile(gid_f, "High Hierophant 24k Gold & Porphyry Platform Calcei", "feet", _proud_boots(gid_f, p_gold, p_crim_velv, cuff_paint=p_gold, upturned_paint=p_gold, top=0.42)))

        gid_b = f"chn_{s}_hero_shim_eclipse_mantle"
        cp = _tag_pbr(_dorsal_cape(gid_b, ANKLE + 0.10, p_crim_velv, [vest, quech, belt] + robed), pattern="voth/tapestry-tzintzun", pat_albedo_mix=0.52, relief="pleated_hakama")
        items.append(_chn_compile(gid_b, "High Hierophant Calf-Sweeping Pontifical Mantle", "back", [cp]))
        return items


def _tier_30_hero_grand_ordinator_malakor(s: str) -> List[Dict[str, Any]]:
    """30. `hero_grand_ordinator_malakor` — 24k GOLD WHITELISTED Supreme Inquisitor Malakor (`temple_core`, `share=0.0`)."""
    with tier_sumptuary_scope("hero_grand_ordinator_malakor"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_gold = P("chn_solar_gold", 0.018, [
            B("top", 0.0, 0.014, "solid", "chn_jade_inlay"),
            B("bottom", 0.0, 0.014, "solid", "chn_jade_inlay"),
        ], fabric="metal.gold")
        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_solar_gold")
        p_emerald = P("chn_tzin_emerald", 0.03, [
            B("bottom", 0.0, 0.055, "chn_emerald_frieze", "chn_solar_gold", "chn_tzin_emerald", 0.05),
        ], [PN(0.0, 1.0, "chn_emerald_frieze", "chn_solar_gold", "chn_tzin_emerald", 0.22)], fabric="cloth.silk.golden_cable")
        p_purp = P("chn_imperial_purple", 0.03, [B("bottom", 0.0, 0.045, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple")], fabric="cloth.velvet.cut")

        gid_h = f"chn_{s}_hero_malakor_grand_mask"
        bowl = _tag_bonepaste(_spherical_skull_bowl(gid_h + "_bowl", p_bone, f_brow=0.64, ease=0.0190))
        nape = _extrude_nape_guard_from_bowl(gid_h + "_nape", bowl, p_gold, drop=0.078, flare=0.026)
        mask_pts = _outside_in_visage_mask(
            gid_h + "_grand_mask", p_gold,
            P("chn_tzin_emerald", 0.02, fabric="metal.gold"),
            P("chn_obsidian", 0.01, fabric="stone.obsidian.pancake_flaked"),
            third_eye_paint=P("chn_jade_inlay", 0.015, fabric="beads.glass"),
        )
        fan_crest = crest(gid_h + "_grand_crest", 0.105, p_gold, rows=8, cols=19, sweep=0.05, a0=-0.95, a1=1.45, base_ease=0.0190, thick=0.014, host_part=bowl)
        items.append(_chn_compile(gid_h, "Grand Ordinator Malakor's 24k Third-Eye War-Mask", "head", [bowl, nape, mask_pts, fan_crest], covers_hair=True, covers_face=True))

        gid_t = f"chn_{s}_hero_malakor_inquisitor_panoply"
        trunk = _tag_pbr(torso_tube(gid_t + "_under", TOP - 0.006, WAIST - 0.058, 0.021, p_emerald, ease_bottom=0.019, n=50, rows=16, hull_from=CHEST + 0.02), pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.50)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_purp), pattern="voth/damask-purple-gold", pat_albedo_mix=0.45)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        cuir = _solid_bonepaste_plastron(gid_t + "_bone_cuirass", p_bone, [trunk], core.SHOULDER - 0.016, WAIST + 0.014, clearance=0.0115)
        miter = _mitered_indoril_collar(gid_t + "_grand_miter", p_gold, [trunk, cuir], height_back=0.048)
        gorg = _proud_gorget(gid_t + "_gorget", 0.118, p_gold, [trunk, cuir], drop=0.094, v_point=0.028, clearance=0.0110)
        plds = _proud_pauldrons(gid_t, p_gold, [trunk, gorg], reach=0.24)
        belt = _proud_belt(gid_t + "_belt", WAIST - 0.044, WAIST + 0.036, p_gold, [trunk, cuir])
        seal = _centerline_medallion(gid_t + "_inquisitor_seal", CHEST + 0.015, 0.044, p_gold, [trunk, cuir, gorg], boss_paint=P("chn_jade_inlay", 0.02, fabric="beads.glass"))
        items.append(_chn_compile(gid_t, "Malakor's Mitered 24k Gold & Ash-Resin Inquisitor Panoply", "torso", [trunk, slvs, cuir, miter, gorg, plds, belt, seal]))

        gid_g = f"chn_{s}_hero_malakor_gilt_gauntlets"
        items.append(_chn_compile(gid_g, "Malakor's Fluted 24k Gold & Ash-Resin Gauntlets", "gloves", _sealed_gloves(gid_g, p_gold, p_emerald, finger_paint=p_gold)))

        gid_l = f"chn_{s}_hero_malakor_plated_tassets"
        trw = _tag_pbr(_tucked_trousers(gid_l, p_purp, bag=0.012), pattern="voth/damask-purple-gold", pat_albedo_mix=0.44)
        tas = _tag_bonepaste(hinged_tassets(gid_l, p_bone, trim_paint=p_gold, lames=4, ease=0.026))
        stoles = [
            _tag_pbr(_open_front_stole(f"{gid_l}_stole_{tg}", p_emerald, trw, WAIST - 0.038, KNEE + 0.04, hw_top=0.028, hw_bot=0.034, x_ctr=sgn * 0.040), pattern="_chn/ordinator_stole_open", pat_albedo_mix=0.90)
            for sgn, tg in ((-1.0, "R"), (1.0, "L"))
        ]
        items.append(_chn_compile(gid_l, "Malakor's Plated Ash-Resin Tassets & Vothic Inquisitor Stoles", "legs", [trw, tas, stoles], legged=True))

        gid_f = f"chn_{s}_hero_malakor_winged_sabatons"
        items.append(_chn_compile(gid_f, "Malakor's 24k Solar-Gold & Ash-Resin Winged Sabatons", "feet", _proud_boots(gid_f, p_gold, p_gold, cuff_paint=p_bone, top=0.48)))

        gid_b = f"chn_{s}_hero_malakor_solar_mantle"
        cp = _tag_pbr(_dorsal_cape(gid_b, core.ANKLE + 0.12, p_emerald, [trunk, cuir, gorg, belt]), pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.52, relief="pleated_hakama")
        items.append(_chn_compile(gid_b, "Malakor's Emerald-and-Gold Temple Inquisitor Cloak", "back", [cp]))
        return items


def _tier_31_hero_admiral_of_almua(s: str) -> List[Dict[str, Any]]:
    """31. `hero_admiral_of_almua` — Kapudan-Admiral of the Almua Arsenal (`inner_crater`, silvered bronze, brass & murex!)."""
    with tier_sumptuary_scope("hero_admiral_of_almua"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_ind_velv = P("chn_almua_indigo", 0.035, [
            B("bottom", 0.0, 0.065, "chn_filigree_purple", "chn_ash_gold", "chn_murex_purple", 0.05),
            B("top", 0.0, 0.024, "solid", "chn_ash_gold"),
        ], [PN(0.0, 1.0, "chn_damask_purple", "chn_ash_gold", "chn_almua_indigo", 0.22)], fabric="cloth.velvet.cut")
        p_murex = P("chn_murex_purple", 0.035, [
            B("bottom", 0.0, 0.055, "chn_blitrit_brocade", "chn_ash_white", "chn_murex_purple", 0.05),
        ], fabric="cloth.brocade.damask")
        p_silver_brz = P("chn_silver_bronze", 0.02, [B("bottom", 0.0, 0.012, "solid", "chn_ash_gold")], fabric="metal.paktong.brushed")
        p_brass = P("chn_ash_gold", 0.025, fabric="metal.brass")
        p_bone = _p_bonepaste("chn_bonepaste_light", "chn_ash_gold")

        gid_h = f"chn_{s}_hero_admiral_kapudan_kavuk"
        cap = _spherical_skull_bowl(gid_h + "_cap", p_ind_velv, f_brow=0.65, ease=0.0165)
        trb = turban(gid_h + "_kavuk", p_murex, wrap_paint=p_ind_velv, jewel_paint=p_brass, size=0.88, ribbons=5)
        a, b, up, bk, _ = head_frame()
        p_ag = a + (b - a) * 0.80 - bk * 0.125
        aigrette = horn(gid_h + "_heron_plume", [p_ag, p_ag + up * 0.13 - bk * 0.01, p_ag + up * 0.21 + bk * 0.03], 0.013, 0.003, P("chn_ash_white", 0.03, fabric="plumage.feathers.raptor"), n=8, rows=8, rigid_joint="Head")
        items.append(_chn_compile(gid_h, "Admiral of Almua Murex-Indigo Kapudan Kavuk & Plume", "head", [cap, trb, aigrette], covers_hair=True))

        gid_t = f"chn_{s}_hero_admiral_arsenal_kaftan"
        kaftan = _tag_pbr(torso_tube(gid_t + "_kaftan", TOP - 0.006, WAIST - 0.056, 0.022, p_ind_velv, ease_bottom=0.019, n=50, rows=16, hull_from=CHEST + 0.02), pattern="_chn/vothic_citizen_hem_tube", pat_albedo_mix=0.46)
        slvs = _tag_pbr(_tapered_sleeves(gid_t, p_murex), pattern="voth/filigree-purple", pat_albedo_mix=0.45)
        _pre_expand_trunk_for_sleeves(kaftan, slvs)
        plastron = _solid_bonepaste_plastron(gid_t + "_corselet", p_bone, [kaftan], core.SHOULDER - 0.020, WAIST + 0.016)
        miter = _mitered_indoril_collar(gid_t + "_admiral_col", p_silver_brz, [kaftan, plastron])
        gorg = _proud_gorget(gid_t + "_gorg", 0.116, p_brass, [kaftan, plastron], drop=0.092, v_point=0.024)
        plds = _proud_pauldrons(gid_t, p_silver_brz, [kaftan, gorg], reach=0.23)
        baldric = _proud_baldric(gid_t + "_baldric", p_brass, [kaftan, plastron, gorg], width=0.052, clearance=0.0110)
        belt = _proud_belt(gid_t + "_belt", WAIST - 0.042, WAIST + 0.034, p_brass, [kaftan, plastron, baldric], clearance=0.0108)
        astrolabe_med = _centerline_medallion(gid_t + "_astrolabe_krug", CHEST + 0.015, 0.042, p_brass, [kaftan, plastron, gorg, baldric], boss_paint=p_silver_brz)
        items.append(_chn_compile(gid_t, "Admiral of Almua Sea-Indigo Velvet Kaftan & Brass Krug", "torso", [kaftan, slvs, plastron, miter, gorg, plds, baldric, belt, astrolabe_med]))

        gid_g = f"chn_{s}_hero_admiral_bazuband"
        items.append(_chn_compile(gid_g, "Damascened Nautical-Brass & Silvered Bazuband Gauntlets", "gloves", _sealed_gloves(gid_g, p_silver_brz, p_murex, finger_paint=p_brass)))

        gid_l = f"chn_{s}_hero_admiral_murex_salvar"
        robed = _robed_salvar_legs(gid_l, p_murex, p_ind_velv, KNEE + 0.02, flare=0.115)
        tas = _tag_bonepaste(hinged_tassets(gid_l, p_bone, trim_paint=p_brass, lames=3, ease=0.026))
        items.append(_chn_compile(gid_l, "Admiral Murex Bay-Purple Shalvar & Bone-Paste Tassets", "legs", [robed, tas], legged=True))

        gid_f = f"chn_{s}_hero_admiral_quarterdeck_boots"
        items.append(_chn_compile(gid_f, "Polished Murex-Morocco & Brass Quarterdeck Boots", "feet", _proud_boots(gid_f, P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli"), p_murex, cuff_paint=p_brass, upturned_paint=p_brass, top=0.44)))

        gid_b = f"chn_{s}_hero_admiral_kapudan_cloak"
        cp = _tag_pbr(_dorsal_cape(gid_b, core.ANKLE + 0.12, p_ind_velv, [kaftan, plastron, gorg, baldric, belt] + robed), pattern="voth/filigree-purple", pat_albedo_mix=0.50, relief="pleated_hakama")
        items.append(_chn_compile(gid_b, "Admiral of Almua Sea-Indigo & Brass-Filigree Cloak", "back", [cp]))
        return items


def _tier_32_pc_disgraced_ordinator_exile(s: str) -> List[Dict[str, Any]]:
    """32. `pc_disgraced_ordinator_exile` — Chiselled/Scarred Tarnished Ordinator Mask & Weathered Ash-Mantle (`heartland`, 0% 24k gold!)."""
    with tier_sumptuary_scope("pc_disgraced_ordinator_exile"):
        TOP, CHEST, WAIST, KNEE = core.TOP, core.CHEST, core.WAIST, core.KNEE
        items: List[Dict[str, Any]] = []

        p_tarnished = P("chn_sunstep_bronze", 0.04, [
            B("top", 0.0, 0.014, "solid", "chn_skarn_iron"),
            B("bottom", 0.0, 0.014, "solid", "chn_skarn_iron"),
        ], fabric="metal.bronze")
        p_bone_worn = _p_bonepaste("chn_bonepaste_warm", "chn_skarn_iron")
        p_ash_cloak = P("chn_ash_wool", 0.06, [
            B("bottom", 0.0, 0.055, "chn_xicalcoliuhqui_step", "chn_ichca_ecru", "chn_deep_plum", 0.05),
        ], fabric=WOOL)
        p_faded_plum = P("chn_deep_plum", 0.05, [B("bottom", 0.0, 0.040, "solid", "chn_ash_wool")], fabric="cloth.cotton.coarse")
        p_linen_wrap = P("chn_bru_ash_linen", 0.05, fabric="cloth.linen.sea")
        p_iron = P("chn_skarn_iron", 0.04, fabric="metal.iron")

        # HEAD: Weathered ash-hood + chiselled/scarred tarnished-bronze Ordinator mask (defaced Third Eye & cropped crest!)
        gid_h = f"chn_{s}_pc_exile_scarred_mask"
        cowl = hood(gid_h + "_ash_hood", p_ash_cloak, ease=0.023, ease_low=0.033, open_front=0.84, low=-0.16, high=1.08)
        mask_pts = _outside_in_visage_mask(
            gid_h + "_scarred_mask", p_tarnished, p_iron,
            P("chn_obsidian", 0.015, fabric="stone.obsidian.pancake_flaked"),
            third_eye_paint=p_iron, scarred=True,
        )
        broken_crest = crest(gid_h + "_cropped_crest", 0.032, p_tarnished, rows=5, cols=13, a0=-0.55, a1=0.75, base_ease=0.022, thick=0.011, host_part=cowl)
        items.append(_chn_compile(gid_h, "Chiselled Tarnished-Bronze Exile War-Mask & Ash-Hood", "head", [cowl, mask_pts, broken_crest], covers_hair=True, covers_face=True))

        # TORSO: Weathered high dust-mantle + battle-scarred calcined bone-paste cuirass + ash-linen repair wraps
        gid_t = f"chn_{s}_pc_exile_ash_cuirass"
        trunk = _tag_pbr(torso_tube(gid_t + "_under", TOP - 0.006, WAIST - 0.058, 0.022, p_faded_plum, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02), pattern="_chn/brutal_linen_bandage", allow_cutout=False, pat_albedo_mix=0.35)
        slvs = _tapered_sleeves(gid_t, p_faded_plum)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        cuir = _solid_bonepaste_plastron(gid_t + "_worn_cuirass", p_bone_worn, [trunk], core.SHOULDER - 0.020, WAIST + 0.016)
        miter = _mitered_indoril_collar(gid_t + "_exile_col", p_ash_cloak, [trunk, cuir], height_back=0.045)
        mantle = _proud_gorget(gid_t + "_ash_mantle", 0.118, p_ash_cloak, [trunk, cuir], drop=0.096, v_point=0.026, clearance=0.0108)
        plds = _proud_pauldrons(gid_t, p_iron, [trunk, mantle], sides=(L,))
        baldric = _proud_baldric(gid_t + "_glaive_baldric", P("chn_jaguar_umber", 0.05, fabric="leather.cuir_bouilli"), [trunk, cuir, mantle], width=0.054, clearance=0.0110)
        belt = _proud_pouch_belt(gid_t + "_pb", p_iron, p_linen_wrap, [trunk, cuir, baldric], clearance=0.0108)
        items.append(_chn_compile(gid_t, "Exile's Weathered Ash-Mantle & Bound Bone-Paste Cuirass", "torso", [trunk, slvs, cuir, miter, mantle, plds, baldric, belt]))

        gid_g = f"chn_{s}_pc_exile_bound_vambraces"
        items.append(_chn_compile(gid_g, "Ash-Linen Bound & Scuffed Bone-Paste Vambraces", "gloves", _tag_bonepaste(_sealed_gloves(gid_g, p_bone_worn, p_linen_wrap, finger_paint=p_iron))))

        gid_l = f"chn_{s}_pc_exile_road_salvar"
        trw = _tucked_trousers(gid_l, p_faded_plum, ease=0.015, bag=0.014)
        tas = _tag_bonepaste(hinged_tassets(gid_l, p_bone_worn, trim_paint=p_iron, lames=3, ease=0.025))
        torn_stole = _tag_pbr(_open_front_stole(gid_l + "_torn_seal", p_linen_wrap, trw, WAIST - 0.036, KNEE + 0.08, hw_top=0.044, hw_bot=0.052), pattern="_chn/vothic_dhelv_prayer", pat_albedo_mix=0.80)
        items.append(_chn_compile(gid_l, "Road-Faded Shalvar, Worn Bone-Paste Tassets & Defaced Seal", "legs", [trw, tas, torn_stole], legged=True))

        gid_f = f"chn_{s}_pc_exile_ash_greaves"
        items.append(_chn_compile(gid_f, "Ash-Bound Tarnished-Bronze Exile Stalker Greaves", "feet", _proud_boots(gid_f, p_iron, p_tarnished, cuff_paint=p_linen_wrap, top=0.46)))

        gid_b = f"chn_{s}_pc_exile_weathered_mantle"
        cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.10, p_ash_cloak, [trunk, cuir, mantle, baldric, belt]), pattern="_chn/brutal_tattered_obsidian", allow_cutout=True, alpha_cut=0.45, pat_albedo_mix=0.22)
        items.append(_chn_compile(gid_b, "Disgraced Ordinator's Road-Stained Ash Travel Cloak", "back", [cp]))
        return items


# ===========================================================================================================
# 6. FULL 32-TIER ROSTER TABLE, PARALLEL SHARD COMPILER & STRICT HYGIENE GATES
# ===========================================================================================================
SHARD_BUILDERS: Dict[str, Sequence[Callable[[str], List[Dict[str, Any]]]]] = {
    "s1": (
        _tier_10_shim_reedcutter,
        _tier_11_driyan_clan_elder,
        _tier_12_azoth_dres_overseer,
        _tier_13_azoth_march_warden,
        _tier_14_heartland_fire_cantor,
        _tier_15_heartland_sipahi,
        _tier_16_voth_canton_citizen,
        _tier_17_almua_port_factor,
    ),
    "s2": (
        _tier_18_zeydanin_colonist,
        _tier_19_voth_palace_pasha,
        _tier_20_caldera_scout,
        _tier_21_chosen_janissary,
        _tier_22_temple_ordinator,
        _tier_23_sun_high_priest,
        _tier_24_grey_penitent,
        _tier_1_jaguar_cuauhocelotl,
    ),
    "s3": (
        _tier_2_mothwing_aegis_guard,
        _tier_3_sunstep_tower_phalanx,
        _tier_4_porte_elegant_sipahi,
        _tier_5_porte_rect_janissary,
        _tier_6_porte_composite_archer,
        _tier_25_temora_clove_factor,
        _tier_26_voth_bireme_trierarch,
        _tier_27_silt_strider_caravan_driver,
    ),
    "s4": (
        _tier_28_driyan_shumari_scribe,
        _tier_7_tzintzun_sun_sovereign,
        _tier_8_tzintzun_nephew_decadent,
        _tier_9_tzintzun_nephew_brutal,
        _tier_29_hero_high_hierophant_of_shim,
        _tier_30_hero_grand_ordinator_malakor,
        _tier_31_hero_admiral_of_almua,
        _tier_32_pc_disgraced_ordinator_exile,
    ),
}

# Exact 32 tiers: 25 positive crowd tiers summing to 1.000000 + 7 zero-share Sovereigns/Heroes/PC strictly LAST!
CHICHANI_32_TIERS: List[Tuple[str, str, str, Dict[str, str], Dict[str, str], Optional[Dict[str, Any]]]] = [
    # --- 15 Ported Legacy Tiers (0.750000) ---
    ("shim_reedcutter", "0.105000", "Shim Blïtrit Dye-Vat & Chinampa Peasant",
     {"head": "shim_sunring", "torso": "shim_tilmatli", "gloves": "shim_reed_wraps", "legs": "shim_cueitl", "feet": "shim_sandals", "back": "shim_reed_basket"},
     {"R": "vth_blitrit_harvest_sickle"}, {"region": "heartland"}),
    ("driyan_clan_elder", "0.045000", "Driyan Kingsmoot Patrician & Shumari-Script Archivist",
     {"head": "driyan_kafesi", "torso": "driyan_entari", "gloves": "driyan_bracers", "legs": "driyan_salvar", "feet": "driyan_yemeni", "back": "driyan_scroll_case"},
     {"R": "msh_voth_elegant_sword", "L": "msh_voth_elegant_oval_shield"}, {"region": "heartland"}),
    ("azoth_dres_overseer", "0.045000", "Azoth Blïtrit Estate Master & Slave-Taker",
     {"head": "azoth_dres_cowl", "torso": "azoth_overseer_corselet", "gloves": "azoth_whip_gauntlets", "legs": "azoth_estate_salvar", "feet": "azoth_stalker_boots", "back": "azoth_manacle_rack"},
     {"R": "vth_azoth_braided_slave_whip", "L": "msh_voth_elegant_tower_shield"}, {"region": "heartland"}),
    ("azoth_march_warden", "0.052000", "Azoth Shumar/Dalab Borderland Marcher-Warrior",
     {"head": "azoth_warden_casque", "torso": "azoth_warden_ichca", "gloves": "azoth_warden_vambraces", "legs": "azoth_warden_breeches", "feet": "azoth_warden_boots", "back": "azoth_javelin_chimalli"},
     {"R": "msh_voth_azoth_macahuitl_greatsword"}, {"region": "heartland"}),
    ("heartland_fire_cantor", "0.038000", "Old Heartland Archaic Solstice Cantor & Sacrificer",
     {"head": "cantor_skull_mitre", "torso": "cantor_dalmatic", "gloves": "cantor_scripture_wraps", "legs": "cantor_skirt", "feet": "cantor_sandals", "back": "cantor_brazier_rack"},
     {"R": "vth_dhelv_ancestor_censer"}, {"region": "heartland"}),
    ("heartland_sipahi", "0.052000", "Shim / Driyan Old-Style Ichcahuipilli Retainer",
     {"head": "sipahi_kettle_helm", "torso": "sipahi_ichcahuipilli", "gloves": "sipahi_vambraces", "legs": "sipahi_breeches", "feet": "sipahi_greave_sandals", "back": "sipahi_chimalli"},
     {"R": "msh_voth_obsidian_moonblade", "L": "msh_voth_eclipse_carapace_shield"}, {"region": "heartland"}),
    ("voth_canton_citizen", "0.105000", "Voth Causeway Artisan & Canal Guildsman",
     {"head": "citizen_fez_kavuk", "torso": "citizen_dolama", "gloves": "citizen_cuffs", "legs": "citizen_salvar", "feet": "citizen_yemeni", "back": "citizen_satchel"},
     {"L": "vth_tamale_maize_wrap"}, {"region": "inner_crater"}),
    ("almua_port_factor", "0.052000", "Almua & Temora Arsenal & Spice-Port Purser",
     {"head": "almua_mariner_bork", "torso": "almua_kaftan", "gloves": "almua_rigger_cuffs", "legs": "almua_salvar", "feet": "almua_harbour_boots", "back": "almua_chart_case"},
     {"R": "vth_almua_astrolabe_leadline"}, {"region": "inner_crater"}),
    ("zeydanin_colonist", "0.045000", "Zey'danin Throne-Gate Settler & Ranj Planter",
     {"head": "zeydanin_goggle_kavuk", "torso": "zeydanin_mantle_entari", "gloves": "zeydanin_gauntlets", "legs": "zeydanin_salvar", "feet": "zeydanin_boots", "back": "zeydanin_ranj_pack"},
     {}, {"region": "inner_crater"}),
    ("voth_palace_pasha", "0.038000", "Voth Palace-Canton Patrician / Pasha",
     {"head": "pasha_kavuk", "torso": "pasha_kemha_kaftan", "gloves": "pasha_ring_cuffs", "legs": "pasha_salvar", "feet": "pasha_court_boots", "back": "pasha_silk_mantle"},
     {"R": "msh_voth_elegant_kilij", "L": "msh_voth_elegant_kalkan"}, {"region": "inner_crater"}),
    ("caldera_scout", "0.052000", "Inner Crater Ash-Waste Outrider & Secret-Police Hound",
     {"head": "scout_ash_cowl", "torso": "scout_brigandine", "gloves": "scout_gloves", "legs": "scout_salvar", "feet": "scout_boots", "back": "scout_quiver_pack"},
     {"L": "msh_voth_mothwing_bow_arrows"}, {"region": "inner_crater"}),
    ("chosen_janissary", "0.045000", "Chosen of Tzintzun Solar Janissary Guard",
     {"head": "janissary_bork", "torso": "janissary_dolama", "gloves": "janissary_vambraces", "legs": "janissary_salvar", "feet": "janissary_boots", "back": "janissary_tug_pennon"},
     {"R": "msh_voth_janissary_solar_tufek"}, {"region": "temple_core"}),
    ("temple_ordinator", "0.038000", "Temple Ordinator & Secret Police (Golden Ancestor War-Mask)",
     {"head": "ordinator_war_mask", "torso": "ordinator_cuirass", "gloves": "ordinator_gauntlets", "legs": "ordinator_tassets", "feet": "ordinator_greaves", "back": "ordinator_halo_seal"},
     {"R": "msh_voth_solar_mace", "L": "msh_voth_golden_third_eye_mask_shield"}, {"region": "temple_core"}),
    ("sun_high_priest", "0.023000", "Temple Canton Crimson-and-Gold High Hierophant",
     {"head": "priest_solar_mitre", "torso": "priest_vestment", "gloves": "priest_cuffs", "legs": "priest_underrobe", "feet": "priest_calcei", "back": "priest_sun_arch"},
     {"R": "vth_sacrificial_obsidian_tecpatl"}, {"region": "temple_core"}),
    ("grey_penitent", "0.015000", "Temple Canton Ash-Smeared Grey Penitent Flagellant",
     {"head": "penitent_hood", "torso": "penitent_sackcloth", "gloves": "penitent_shackles", "legs": "penitent_breeches", "feet": "penitent_sandals", "back": "penitent_chain_wheel"},
     {}, {"region": "temple_core"}),

    # --- 6 Upgraded Martial Tiers (0.132000) ---
    ("voth_jaguar_claw_cuauhocelotl", "0.022000", "Vothic Cuauhocelotl Jaguar-Claw Shock Knight",
     {"head": "jaguar_fang_helm", "torso": "jaguar_cuauhocelotl_cuirass", "gloves": "jaguar_claw_vambraces", "legs": "jaguar_pelt_tassets", "feet": "jaguar_obsidian_greaves", "back": "jaguar_sun_banner_pack"},
     {"R": "msh_voth_jaguar_claw_axe", "L": "msh_voth_jaguar_fang_shield"}, {"region": "heartland"}),
    ("voth_mothwing_aegis_guard", "0.022000", "Tzintzun Mothwing Ash-Resin & Bone-Paste Spear-Guard",
     {"head": "mothwing_crest_casque", "torso": "mothwing_aegis_corselet", "gloves": "mothwing_gilt_vambraces", "legs": "mothwing_damask_breeches", "feet": "mothwing_gilt_boots", "back": "mothwing_silken_mantle"},
     {"R": "tz_spear", "L": "msh_voth_mothwing_aegis"}, {"region": "temple_core"}),
    ("voth_sunstep_tower_phalanx", "0.022000", "Sunstep Temple Bronze Lamellar Tower-Phalanx",
     {"head": "sunstep_phalanx_helm", "torso": "sunstep_lamellar_cuirass", "gloves": "sunstep_bronze_gauntlets", "legs": "sunstep_stepped_greaves_trews", "feet": "sunstep_phalanx_sabatons", "back": "sunstep_solar_pylon_pack"},
     {"R": "tz_sword", "L": "msh_voth_sunstep_tower_shield"}, {"region": "temple_core"}),
    ("voth_porte_elegant_sipahi", "0.022000", "Sublime Porte Blïtrit-and-Brass Sipahi Duelist",
     {"head": "porte_sipahi_chichak", "torso": "porte_sipahi_kaftan_mail", "gloves": "porte_sipahi_bazuband", "legs": "porte_sipahi_shalwar", "feet": "porte_sipahi_riding_boots", "back": "porte_sipahi_velvet_cape"},
     {"R": "tz_scimitar", "L": "msh_voth_elegant_buckler"}, {"region": "inner_crater"}),
    ("voth_porte_rect_janissary", "0.022000", "Palace-Canton Heavy Axe & Rectangular-Pavise Janissary",
     {"head": "rect_janissary_bork", "torso": "rect_janissary_dolama", "gloves": "rect_janissary_bracers", "legs": "rect_janissary_potur", "feet": "rect_janissary_yemeni_boots", "back": "rect_janissary_kit_pack"},
     {"R": "tz_axe", "L": "msh_voth_elegant_rectangular_shield"}, {"region": "inner_crater"}),
    ("voth_porte_composite_archer", "0.022000", "Imperial Kemankesh Solak Composite-Bow Guard",
     {"head": "kemankes_solak_cap", "torso": "kemankes_archer_kaftan", "gloves": "kemankes_zihgir_guards", "legs": "kemankes_silk_chalwar", "feet": "kemankes_soft_boots", "back": "kemankes_tirkes_quiver"},
     {"L": "msh_voth_elegant_composite_bow"}, {"region": "inner_crater"}),

    # --- 4 Net-New Lore-Gap M+F Tiers (0.118000 -> total positive = 1.000000!) ---
    ("temora_clove_factor", "0.030000", "Temora Spice-Captaincy Clove & Xocolatl Factor",
     {"head": "temora_spice_kavuk", "torso": "temora_clove_kaftan", "gloves": "temora_factor_cuffs", "legs": "temora_murex_salvar", "feet": "temora_upturned_yemeni", "back": "temora_clove_bale_pack"},
     {"L": "vth_spiced_xocolatl_gourd"}, {"region": "spice_captaincy"}),
    ("voth_bireme_trierarch", "0.026000", "Vothic Lake-and-Bay Bireme Naval Trierarch",
     {"head": "trierarch_naval_chichak", "torso": "trierarch_marine_cuirass", "gloves": "trierarch_boarding_vambraces", "legs": "trierarch_deck_salvar", "feet": "trierarch_deck_boots", "back": "trierarch_pennon_cape"},
     {"R": "msh_voth_elegant_kilij", "L": "vth_bireme_boarding_grapnel"}, {"region": "inner_crater"}),
    ("silt_strider_caravan_driver", "0.034000", "Heartland Silt-Strider Caravan Driver & Ash-Guide",
     {"head": "strider_goggle_turban", "torso": "strider_dust_mantle", "gloves": "strider_rein_gauntlets", "legs": "strider_caravan_salvar", "feet": "strider_stirrup_boots", "back": "strider_lantern_pack"},
     {"R": "vth_strider_goad_hook"}, {"region": "heartland"}),
    ("driyan_shumari_scribe", "0.028000", "Driyan Kaunakes-Robed Bilingual Shumari Scribe",
     {"head": "scribe_bilingual_kafesi", "torso": "scribe_kaunakes_robe", "gloves": "scribe_ink_cuffs", "legs": "scribe_pleated_salvar", "feet": "scribe_archivist_yemeni", "back": "scribe_tablet_satchel"},
     {"R": "vth_shumari_clay_ledger_stylus"}, {"region": "heartland"}),

    # --- 7 Zero-Share Sovereigns, Twin Nephews, Heroes & Recruitable PC (strictly LAST!) ---
    ("tzintzun_sovereign", "0.0", "Tzintzun · Undying Sun Sovereign of Voth",
     {"head": "tzintzun_sovereign_mask", "torso": "tzintzun_sovereign_regalia", "gloves": "tzintzun_sovereign_gauntlets", "legs": "tzintzun_sovereign_shalwar", "feet": "tzintzun_sovereign_boots", "back": "tzintzun_sovereign_cloak"},
     {"R": "tz_scepter", "L": "tz_shield"},
     {"region": "temple_core", "type": "important_npc", "hair": "hair_meso_11_tzintzun_ringed_ponytail", "hair_colors": ["#141218"], "beard": None}),
    ("tzintzun_nephew_decadent", "0.0", "Tlacaelel · Tzintzun's Decadent Temple-Prince Nephew",
     {"head": "decadent_stripes_tattoo", "torso": "decadent_asymmetric_stole", "gloves": "decadent_bare_rings", "legs": "decadent_hieroglyph_skirt", "feet": "decadent_temple_sandals", "back": "decadent_silk_train"},
     {"R": "msh_voth_elegant_kilij", "L": "vth_spiced_xocolatl_gourd"},
     {"region": "temple_core", "type": "important_npc", "skin": ["#7c838f"], "eye_colors": ["#e6dec8"], "hair": None, "beard": None,
      "morph": {"muscle": 0.68, "weight": -0.14, "cheek-bones-decr-incr": 0.72, "cheek-volume-decr-incr": -0.58, "chin-width-decr-incr": 0.48, "chin-prominent-decr-incr": 0.40}}),
    ("tzintzun_nephew_brutal", "0.0", "Xolotl · Tzintzun's Brutal Pit-Prince Nephew",
     {"head": "brutal_scar_tattoos", "torso": "brutal_obsidian_vest", "gloves": "brutal_coil_gauntlets", "legs": "brutal_lame_tattered_kilt", "feet": "brutal_shin_wraps", "back": "brutal_back_vest_tattoos"},
     {"R": "msh_voth_jaguar_claw_axe"},
     {"region": "temple_core", "type": "important_npc", "skin": ["#353847"], "eye_colors": ["#d9a648"], "hair": None, "beard": None,
      "morph": {"muscle": 0.92, "weight": 0.35, "chin-width-decr-incr": 0.62, "eyebrows-angle-down-up": -0.55, "measure-neck-circ-decr-incr": 0.50}}),
    ("hero_high_hierophant_of_shim", "0.0", "High Hierophant of Shim · Supreme Keeper of the Blood-Reed",
     {"head": "hero_shim_pontiff_mitre", "torso": "hero_shim_hierophant_vestment", "gloves": "hero_shim_sacrificial_gauntlets", "legs": "hero_shim_liturgical_skirt", "feet": "hero_shim_gilt_calcei", "back": "hero_shim_eclipse_mantle"},
     {"R": "vth_sacrificial_obsidian_tecpatl", "L": "vth_dhelv_ancestor_censer"},
     {"region": "temple_core", "type": "hero"}),
    ("hero_grand_ordinator_malakor", "0.0", "Grand Ordinator Malakor · Supreme Inquisitor of the Temple Canton",
     {"head": "hero_malakor_grand_mask", "torso": "hero_malakor_inquisitor_panoply", "gloves": "hero_malakor_gilt_gauntlets", "legs": "hero_malakor_plated_tassets", "feet": "hero_malakor_winged_sabatons", "back": "hero_malakor_solar_mantle"},
     {"R": "msh_voth_solar_mace", "L": "msh_voth_golden_third_eye_mask_shield"},
     {"region": "temple_core", "type": "hero"}),
    ("hero_admiral_of_almua", "0.0", "Kapudan-Admiral of Almua · Master of the Arsenal Fleet",
     {"head": "hero_admiral_kapudan_kavuk", "torso": "hero_admiral_arsenal_kaftan", "gloves": "hero_admiral_bazuband", "legs": "hero_admiral_murex_salvar", "feet": "hero_admiral_quarterdeck_boots", "back": "hero_admiral_kapudan_cloak"},
     {"R": "msh_voth_elegant_kilij", "L": "vth_almua_astrolabe_leadline"},
     {"region": "inner_crater", "type": "hero"}),
    ("pc_disgraced_ordinator_exile", "0.0", "Disgraced Ordinator Exile · Scarred Sun-Eater Glaiveman (PC)",
     {"head": "pc_exile_scarred_mask", "torso": "pc_exile_ash_cuirass", "gloves": "pc_exile_bound_vambraces", "legs": "pc_exile_road_salvar", "feet": "pc_exile_ash_greaves", "back": "pc_exile_weathered_mantle"},
     {"R": "msh_voth_sun_eater_glaive"},
     {"region": "heartland", "type": "pc"}),
]

# Known Subagent V1 cultural props (merged at overlay time via `merge_native_overlay.py`)
SUBAGENT_V1_VOTH_PROPS_HANDS: Dict[str, Tuple[str, ...]] = {
    "vth_spiced_xocolatl_gourd":        ("L",),
    "vth_blitrit_harvest_sickle":       ("R",),
    "vth_azoth_braided_slave_whip":     ("R",),
    "vth_dhelv_ancestor_censer":        ("R", "L"),
    "vth_tamale_maize_wrap":            ("L",),
    "vth_almua_astrolabe_leadline":     ("R", "L"),
    "vth_sacrificial_obsidian_tecpatl": ("R",),
    "vth_bireme_boarding_grapnel":      ("L",),
    "vth_strider_goad_hook":            ("R",),
    "vth_shumari_clay_ledger_stylus":   ("R",),
}


def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_data if p["id"] == "chichani"))
    base_entry["tiers"] = []
    base_entry["tier_labels"] = {}
    base_entry["outfits"] = {"male": {}, "female": {}}

    for tid, share_s, lbl, slots_stem, hold_dict, extra_meta in CHICHANI_32_TIERS:
        sh_f = 0.0 if Decimal(share_s) == Decimal("0.0") else float(Decimal(share_s))
        base_entry["tiers"].append([tid, sh_f])
        base_entry["tier_labels"][tid] = lbl
        for sex_key, s_ch in (("male", "m"), ("female", "f")):
            outf: Dict[str, Any] = {sl: f"chn_{s_ch}_{stem}" for sl, stem in slots_stem.items()}
            if extra_meta:
                outf.update(copy.deepcopy(extra_meta))
            if hold_dict:
                outf["hold"] = dict(hold_dict)
            outf["godot_native"] = True
            base_entry["outfits"][sex_key][tid] = outf

    base_entry["godot_native"] = True
    return base_entry


def _run_worker(worker_arg: str, out_json: Path) -> None:
    sex_ch, shard_key = worker_arg.split(":", 1)
    body_id = "mpfb_male" if sex_ch == "m" else "mpfb_female"
    with chichani_motif_scope():
        set_body(body_id)
        items: List[Dict[str, Any]] = []
        for fn in SHARD_BUILDERS[shard_key]:
            items.extend(fn(sex_ch))
    out_json.write_text(json.dumps({"items": items}), encoding="utf-8")


def main() -> None:
    if "--worker" in sys.argv:
        wi = sys.argv.index("--worker")
        _run_worker(sys.argv[wi + 1], Path(sys.argv[wi + 2]))
        return

    t0 = time.perf_counter()
    verify_chichani_patterns()

    worker_specs = [f"{sx}:{sk}" for sx in ("m", "f") for sk in ("s1", "s2", "s3", "s4")]
    print(f"[chichani_native] Compiling 384 (192M + 192F) 1K PBR v2 Chichani garments across {len(worker_specs)} parallel workers...")

    with tempfile.TemporaryDirectory(prefix="krator_chichani_shards_") as tmp_d:
        tmp_dir = Path(tmp_d)
        procs: Dict[str, Tuple[subprocess.Popen, Path, Path]] = {}
        for ws in worker_specs:
            safe_nm = ws.replace(":", "_")
            out_j = tmp_dir / f"{safe_nm}.json"
            log_f = tmp_dir / f"{safe_nm}.log"
            with open(log_f, "w", encoding="utf-8") as fh:
                p = subprocess.Popen(
                    [sys.executable, "-u", str(Path(__file__).resolve()), "--worker", ws, str(out_j)],
                    cwd=str(REPO_ROOT),
                    stdout=fh,
                    stderr=subprocess.STDOUT,
                )
            procs[ws] = (p, out_j, log_f)

        results: Dict[str, List[Dict[str, Any]]] = {}
        failures: List[str] = []
        for ws, (p, out_j, log_f) in procs.items():
            rc = p.wait()
            log_txt = log_f.read_text(encoding="utf-8", errors="replace")
            if rc != 0 or not out_j.exists():
                failures.append(f"=== WORKER {ws} FAILED (rc={rc}) ===\n{log_txt[-4000:]}")
            else:
                items_w = json.loads(out_j.read_text(encoding="utf-8"))["items"]
                results[ws] = items_w
                print(f"  [WORKER OK] {ws}: {len(items_w)} garments compiled.")

        if failures:
            raise RuntimeError("\n".join(failures))

    male_items = results["m:s1"] + results["m:s2"] + results["m:s3"] + results["m:s4"]
    female_items = results["f:s1"] + results["f:s2"] + results["f:s3"] + results["f:s4"]
    people_entry = _build_people_entry()

    # Load all known props (`props.json` + `godot_native_props.json` + `out/*_manifest.json` + Subagent V1 prop table)
    props_allowed_hands: Dict[str, Tuple[str, ...]] = dict(SUBAGENT_V1_VOTH_PROPS_HANDS)
    for pf_path in (GODOT_CHAR_DIR / "props.json", GODOT_CHAR_DIR / "godot_native_props.json"):
        if pf_path.exists():
            for pr in json.loads(pf_path.read_text(encoding="utf-8")).get("props", []):
                pid = pr["id"]
                h = pr.get("hand")
                if h:
                    cur = set(props_allowed_hands.get(pid, ()))
                    cur.add(h)
                    props_allowed_hands[pid] = tuple(sorted(cur))
    out_dir = HERE / "out"
    if out_dir.exists():
        for mp in sorted(out_dir.glob("*_manifest.json")):
            try:
                md = json.loads(mp.read_text(encoding="utf-8"))
                for pr in md.get("props", []):
                    pid = pr["id"]
                    h = pr.get("hand")
                    if h:
                        cur = set(props_allowed_hands.get(pid, ()))
                        cur.add(h)
                        props_allowed_hands[pid] = tuple(sorted(cur))
            except Exception:
                pass

    # Strict Hygiene & Sumptuary Verification Gates
    assert len(male_items) == 192 and len(female_items) == 192, (
        f"Expected 192M + 192F = 384 garments, got {len(male_items)}M + {len(female_items)}F!"
    )
    tiers = people_entry["tiers"]
    assert len(tiers) == 32, f"Expected 32 total Chichani tiers, got {len(tiers)}!"
    assert len(people_entry.get("hair", [])) > 0, "hair hex array must never be empty!"

    seen_zero = False
    for tid, s in tiers:
        if float(s) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive-share tier '{tid}' placed AFTER a 0.0-share tier!"

    total_share_dec = sum(Decimal(str(s)) for _, s in tiers)
    assert total_share_dec == Decimal("1.000000"), f"Tier share sum {total_share_dec} != 1.000000!"

    expected_zero_tail = [
        "tzintzun_sovereign",
        "tzintzun_nephew_decadent",
        "tzintzun_nephew_brutal",
        "hero_high_hierophant_of_shim",
        "hero_grand_ordinator_malakor",
        "hero_admiral_of_almua",
        "pc_disgraced_ordinator_exile",
    ]
    assert [t[0] for t in tiers[-7:]] == expected_zero_tail and all(t[1] == 0.0 for t in tiers[-7:]), (
        f"7 zero-share Sovereigns/Heroes/PC must sit strictly LAST, got {tiers[-7:]}!"
    )

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    assert len(m_ids) == 192 and len(f_ids) == 192, "Duplicate GID detected in male_items or female_items!"

    for sex_key, s_ch, id_map in (("male", "m", m_ids), ("female", "f", f_ids)):
        for tid, _ in tiers:
            outf = people_entry["outfits"][sex_key][tid]
            assert outf.get("godot_native") is True, f"Missing godot_native=True on {sex_key}.{tid}"
            assert outf.get("region"), f"Missing region tag on {sex_key}.{tid}"
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid and gid.startswith(f"chn_{s_ch}_"), (
                    f"Legacy or invalid GID {gid!r} in {sex_key}.{tid}.{sl} — must be native chn_{s_ch}_*!"
                )
                assert gid in id_map and id_map[gid] == sl, f"Slot mismatch {sex_key}.{tid}.{sl}: {gid}"
                glb_file = GODOT_CHAR_DIR / "pieces" / f"mpfb_{sex_key}" / f"{gid}.glb"
                gsh_file = GODOT_CHAR_DIR / "pieces" / f"mpfb_{sex_key}" / f"{gid}.gshapes.bin"
                assert glb_file.is_file() and glb_file.stat().st_size > 2048, f"Missing/empty GLB {glb_file}"
                assert gsh_file.is_file() and gsh_file.stat().st_size > 64, f"Missing/empty gshapes {gsh_file}"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in props_allowed_hands, f"Unknown prop {pid!r} in {sex_key}.{tid}.hold.{hk}"
                assert hk in props_allowed_hands[pid], (
                    f"Hand mismatch for {pid!r} in {sex_key}.{tid}: got {hk!r}, allowed {props_allowed_hands[pid]}"
                )

    elapsed = time.perf_counter() - t0
    out_p = write_culture_manifest(
        culture_id="chichani",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )
    print(f"[chichani_native] SUCCESS: 32 tiers (384 1K PBR v2 pieces) written to {out_p} in {elapsed:.2f}s!")


if __name__ == "__main__":
    main()
