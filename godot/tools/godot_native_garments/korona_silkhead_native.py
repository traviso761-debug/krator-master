#!/usr/bin/env python3
"""Wave W9B — Cluster 3 Korona (`KT7`) & Silkhead (`KH6`) 1K PBR Wardrobes, Sculpted `mod_head_beaked.glb`,
Skin Masks, 3 Named Heroes/PCs & 10 Hand Props Builder (`godot/tools/godot_native_garments/korona_silkhead_native.py`).

Strict Isolation & Architectural Guarantees:
  1. Writes ONLY:
       - `godot/tools/godot_native_garments/out/z_korona_silkhead_manifest.json`
       - `godot/data/characters/pieces/{mpfb_male,mpfb_female}/mod_head_beaked.{glb,gshapes.bin}`
       - `godot/data/characters/pieces/{mpfb_male,mpfb_female}/skin_kor_{toad_parotoid_mottle,hoar_cryo_veins}.{glb,gshapes.bin}`
       - `godot/data/characters/pieces/{mpfb_male,mpfb_female}/kor_*` & `sh_*` `.glb` + `.gshapes.bin`
       - `godot/data/characters/pieces/props/{kor_*,sh_*}.glb` (10 sculpted 1K PBR props)
  2. NEVER touches `core/charactermodels/`, `comments.json`, `merge_native_overlay.py`, `kit_godot_native.json`,
     `godot_native_peoples.json`, `godot_native_props.json`, `props.json`, `peoples.json`, `player_avatar.gd`,
     or `base_godot_native.gshapes.bin`.
  3. Cultural & Material Laws:
       - `korona_tribes` (`KT7`): STRICTLY `0.00` metallic (`0` iron, `0` copper/bronze, `0` letters; 6-tone *Hām*
         pitch-contour grooves w/ vowel dots & nasal hooks; obsidian-dome volcanic glass, carnivore pitcher chitin,
         `cointree` wood, wild-silk, `rainbowfan`, `stormpod`, `lacefan`, `orchil` lichen-fur, sedge & nacre).
       - Toad-Men (`toad_lake_villager`, `toad_silk_trail_guide`, `pc_korona_toad_pathfinder`):
         `mod_head_frog` + `mod_legs_frog` + `skin_kor_toad_parotoid_mottle`, snout/eye-turret clear `fits_beast=True`
         headgear, web-clear forearm wraps, digitigrade open kilts, ZERO closed boots over `mod_legs_frog`!
       - Beaked Whistlers (`beaked_tepui_whistler`): `mod_head_beaked` (`Head` upper maxilla + `face_jaw` lower
         mandible + `blink` lids + seamless neck collar), open-face `fits_beast=True` plume crown clearing beak!
       - `silkhead` (`KH6` Guild Entrepôt): `0.00` ferrous iron across `ham_tsek_magnet_panner` &
         `sh_lodestone_assay_compass` (cord-toggled oiled canvas, cork-oak, tin-bronze, green nephrite jade),
         multi-ply arrow-stopping spider-silk gambeson, golden-gossamer & orchil brocade.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import base64
from concurrent.futures import ProcessPoolExecutor, as_completed
from contextlib import contextmanager
import copy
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
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
CHAR_TOOLS = CORE_CHAR_DIR / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import amphibian as AM  # noqa: E402
import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
import heads as HD  # noqa: E402
import make_mpfb as mm  # noqa: E402
import mods  # noqa: E402
import reptile as RP  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as gpaint  # noqa: E402
from garments.core import (  # noqa: E402
    FastBVH,
    Part,
    J,
    L,
    R,
    FRONT,
    set_body,
    spine_at,
    first_hit,
    head_frame,
)
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc  # noqa: E402
from garments.types.limbs import limb_tube, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import (  # noqa: E402
    head_rings,
    crown_band,
    brim,
    conical_hat,
    hood,
    turban,
    horn,
)
from garments.types.accoutrements import blob, rosette  # noqa: E402


# ===========================================================================================================
# 1. PALETTE, REAL ON-DISK KORONA/SILKHEAD PATTERNS & 6-TONE HĀM ("THE HUM") CONTOUR GLYPH ENGINE
# ===========================================================================================================

KS_HEX: Dict[str, str] = {
    # Korona Tepui, Carnivore Hell-Trench, Hoar-Table (+3,825 m), Toad-Lake & Beaked Whistler Hues
    "kor_wildsilk_gold":   "#d8b258",
    "kor_wildsilk_ecru":   "#e3dac4",
    "kor_gossamer_mist":   "#d6e0dc",
    "kor_rfan_crimson":    "#c62b28",
    "kor_rfan_teal":       "#1f8f88",
    "kor_rfan_lime":       "#6f9e38",
    "kor_rfan_amber":      "#df9628",
    "kor_rfan_cobalt":     "#20467a",
    "kor_pitcher_green":   "#3b6b2c",
    "kor_pitcher_olive":   "#527d36",
    "kor_pitcher_blood":   "#78181e",
    "kor_numb_orange":     "#d95b26",
    "kor_numb_magenta":    "#b82862",
    "kor_lacefan_peach":   "#f29e58",
    "kor_lacefan_glow":    "#ffaa52",
    "kor_cointree_bark":   "#5d554c",
    "kor_cointree_heart":  "#473428",
    "kor_cointree_leaf":   "#9ab2bf",
    "kor_liana_cord":      "#6e5334",
    "kor_liana_dark":      "#3f2e1d",
    "kor_obsidian":        "#16191e",
    "kor_obsidian_sheen":  "#272d36",
    "kor_quartzite":       "#b8afa4",
    "kor_hum_bone":        "#ddd3bc",
    "kor_nacre_shell":     "#dce6e2",
    "kor_sedge_reed":      "#8a8455",
    "kor_sedge_deep":      "#4f5434",
    "kor_lotus_oiled":     "#2c5c42",
    "kor_orchil_purple":   "#68285c",
    "kor_orchil_deep":     "#3f163b",
    "kor_hoar_lichen":     "#c8ccd6",
    "kor_hoar_slate":      "#4b5568",
    "kor_peat_ember":      "#cf5822",
    "kor_plume_indigo":    "#1c3259",
    "kor_plume_emerald":   "#196e58",
    "kor_stormpod_husk":   "#5d8732",
    "kor_stormpod_roast":  "#b87830",
    # Silkhead (KH6) Guild Entrepôt, Spider-Arbor, Zero-Iron Hām-Tsek & Highway Warden Hues
    "sh_gossamer_gold":    "#dfb652",
    "sh_raw_silk":         "#dfd5be",
    "sh_spider_indigo":    "#1e2942",
    "sh_bours_orchil":     "#5c1d52",
    "sh_vermilion_lac":    "#a82422",
    "sh_ebon_lac":         "#1d1a1c",
    "sh_tin_bronze":       "#b38640",
    "sh_bronze_patina":    "#467d6c",
    "sh_nephrite_jade":    "#2b7d58",
    "sh_porcelain_white":  "#ebeef2",
    "sh_cork_oak":         "#a87c4c",
    "sh_oiled_canvas":     "#786648",
    "sh_wader_tar":        "#33383b",
    "sh_lodestone_dark":   "#282233",
    "sh_smudge_ember":     "#ff7424",
}

KS_PATTERNS: Dict[str, str] = {
    "kor_hum_carving":     "korona/hum-carving",
    "kor_hum_pitcher":     "korona/hum-contour-pitcher",
    "kor_reed_lattice":    "reedlake/reed-lattice",
    "kor_bone_inlay":      "beast-riders/bone-inlay",
    "kor_obsidian_scale":  "andaru/obsidian-tachylite-scale",
    "sh_compass_wave":     "marr/compass-wave-trim",
    "sh_guild_brocade":    "yonni/loni-amber-brocade",
    "sh_diamond_brocade":  "voth/blitrit-diamond-brocade",
    "sh_court_brocade":    "court/brocade",
}


def render_ham_six_tone_contour_mask(u: np.ndarray, v: np.ndarray, syllables: int = 6) -> np.ndarray:
    """Render canonical Korona *Hām* ("The Hum") 6-tone pitch-contour grooves (`LORE.md §6.18`, ZERO letters!):
      - Continuous horizontal mid-register reference groove at `v = 0.50`
      - Per-syllable tonal contour above (`high register`, tones 1..3: level, rising, falling) or below
        (`low register`, tones 4..6: level, rising, falling)
      - Vowel-colour dots above/below the contour, closing nasal `-m/-n` hook on syllable 2/5, and a
        vertical sentence-ending notch at the end of the phrase!
    """
    H_s, W_s = np.broadcast_shapes(u.shape, v.shape)
    guide = (np.abs(v - 0.50) < 0.022).astype(np.float32)
    border = ((np.abs(v - 0.10) < 0.020) | (np.abs(v - 0.90) < 0.020)).astype(np.float32)

    su = (u * syllables) % 1.0
    si = np.floor(u * syllables).astype(np.int32) % syllables
    in_syl = (su >= 0.12) & (su <= 0.84)
    t_x = np.clip((su - 0.12) / 0.72, 0.0, 1.0)

    # 6 canonical tones: 0=high-level, 1=high-rising, 2=high-falling, 3=low-level, 4=low-rising, 5=low-falling
    v_target = np.select(
        [si == 0, si == 1, si == 2, si == 3, si == 4],
        [
            np.full_like(t_x, 0.28),
            0.38 - 0.16 * t_x,
            0.22 + 0.17 * t_x,
            np.full_like(t_x, 0.72),
            0.80 - 0.16 * t_x,
        ],
        default=0.63 + 0.17 * t_x,
    )
    contour = in_syl & (np.abs(v - v_target) < 0.036)

    # Closing nasal hook (`-m` / `-n`) on syllables 1 and 4 at `su ~ 0.84`
    has_hook = (si == 1) | (si == 4)
    v_end = np.where(si == 1, 0.22, 0.64)
    hook = has_hook & (np.hypot((su - 0.84) / 0.07, (v - (v_end + 0.05)) / 0.06) < 1.0) & (
        np.hypot((su - 0.84) / 0.035, (v - (v_end + 0.05)) / 0.03) > 1.0
    )

    # Vowel-colour diacritic dots (`i/u/a/o`)
    dot_v = np.where(si < 3, 0.16, 0.84)
    dots = (np.hypot((su - 0.46) / 0.048, (v - dot_v) / 0.042) < 1.0) | (
        ((si % 2) == 0) & (np.hypot((su - 0.58) / 0.042, (v - dot_v) / 0.038) < 1.0)
    )

    # Phrase-final vertical notch on syllable `syllables - 1`
    notch = (si == (syllables - 1)) & (np.abs(su - 0.94) < 0.025) & (v > 0.34) & (v < 0.66)

    return np.clip(guide * 0.65 + border * 0.75 + (contour | hook | dots | notch).astype(np.float32), 0.0, 1.0)


def custom_ks_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """Custom procedural motifs for 6-tone Hām pitch-contours, rainbowfan pleats, pitcher peristomes & spider-gossamer."""
    H, W = max(int(h), 1), max(int(w), 1)
    v = (np.arange(H, dtype=np.float32)[:, None] + 0.5) / H
    u = (np.arange(W, dtype=np.float32)[None, :] + 0.5) / W
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]

    if style == "kor_ham_tones":
        m = render_ham_six_tone_contour_mask(u, v, syllables=6)[..., None]
        return np.clip(bg_c * (1.0 - 0.90 * m) + fg_c * (0.90 * m), 0.0, 1.0)

    if style == "kor_rainbowfan_pleats":
        # Multi-hue pleated rainbowfan apothecary rosette bands
        fan_u = ((u * 5.0) % 1.0) - 0.5
        fan_v = 1.0 - v
        r_f = np.hypot(fan_u * 1.25, fan_v * 0.95)
        ang_f = np.arctan2(fan_v, fan_u)
        pleat = 0.5 + 0.5 * np.cos(ang_f * 18.0)
        rosette_m = ((r_f > 0.14) & (r_f < 0.68)).astype(np.float64) * (0.35 + 0.65 * pleat)
        c_teal = np.asarray(gnat.srgb_hex_to_lin("#1f8f88"), dtype=np.float64)[None, None, :]
        c_gold = np.asarray(gnat.srgb_hex_to_lin("#df9628"), dtype=np.float64)[None, None, :]
        sec = ((np.floor(u * 5.0).astype(np.int32) % 3) == 1)[..., None]
        sec2 = ((np.floor(u * 5.0).astype(np.int32) % 3) == 2)[..., None]
        blade_col = np.where(sec, c_teal, np.where(sec2, c_gold, fg_c))
        return np.clip(bg_c * (1.0 - 0.85 * rosette_m[..., None]) + blade_col * (0.85 * rosette_m[..., None]), 0.0, 1.0)

    if style == "kor_pitcher_peristome":
        # Waxy ribbed carnivore pitcher peristome stripes & blood-crimson blotches
        rib = 0.5 + 0.5 * np.cos(2.0 * math.pi * u * 28.0)
        spot = (np.sin(2.0 * math.pi * (u * 7.0 + 0.3 * np.sin(2.0 * math.pi * v * 3.0))) * np.cos(2.0 * math.pi * v * 5.0)) > 0.38
        rim = v < 0.24
        m = np.where(rim, 0.35 + 0.65 * rib, spot.astype(np.float64) * 0.80)[..., None]
        return np.clip(bg_c * (1.0 - m) + fg_c * m, 0.0, 1.0)

    if style == "sh_gossamer_lattice":
        # Hexagonal Arachneapolita golden-gossamer & smudge-veil silk lattice
        d1 = np.abs(((u * 14.0 + v * 8.0) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * 14.0 - v * 8.0) % 1.0) - 0.5) * 2.0
        d3 = np.abs(((v * 16.0) % 1.0) - 0.5) * 2.0
        web = ((d1 < 0.14) | (d2 < 0.14) | (d3 < 0.10)).astype(np.float64)[..., None]
        return np.clip(bg_c * (1.0 - 0.82 * web) + fg_c * (0.82 * web), 0.0, 1.0)

    return None


@contextmanager
def korona_silkhead_pbr_hook():
    """Enforce strict cultural ORM physics on single-wall & multi-part garments:
      - `korona_tribes` (`KT7`): STRICTLY `0.00` metallic across 100% of texels (even golden wildsilk uses
        anisotropic dielectric sheen `aniso=0.62, metal=0.00`, while obsidian/pitcher-chitin/nacre use
        `clearcoat=(0.82, 0.09), rough=0.14..0.24, metal=0.00`!).
      - `silkhead` (`KH6`): Glossy vermilion/ebony lacquer (`rough=0.16, metal=0.00`), nephrite jade
        (`rough=0.20, metal=0.00`), non-ferrous cast tin-bronze (`metal=0.90, rough=0.28`), and lustrous
        spider-gossamer (`aniso=0.64`).
    """
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _wrapped(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        if culture.lower() == "korona_tribes":
            for pt in parts:
                cur_pbr = dict(getattr(pt, "pbr", None) or {})
                cur_pbr["metallic"] = 0.0
                cur_pbr["disable_auto_band_metal"] = True
                pt.pbr = cur_pbr
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        if culture.lower() == "korona_tribes":
            # Hard zero-metal law across every single ORM texel on KT7 tribal pieces!
            orm_rgb[:, :, 2] = 0.0
        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat.synthesize_godot_native_pbr_atlas = _wrapped
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 2. SCULPTED THERIAN MOD: `mod_head_beaked` (`mpfb_male` + `mpfb_female`)
# ===========================================================================================================

# Raptorial Korona Beaked Whistler loft profiles in `Head` bind frame (`x` left, `y` up, `z` forward; scaled by `k`):
#   - `BEAK_CRAN_UPPER`: broad feathered raptor cranium, brow ridges & cheek discs (`z = -0.105 .. +0.085`)
#   - `BEAK_MAXILLA`: projecting hooked raptorial upper beak with dorsal resonant whistling-ridge culmen (`z = +0.032 .. +0.212`, `Head`)
#   - `BEAK_MANDIBLE`: cleanly articulated lower whistling mandible & chin plumage (`z = -0.052 .. +0.184`, `face_jaw`)
BEAK_CRAN_UPPER = np.array([
    # z       half_w  top     bottom/mouth
    (-0.105,  0.038,  0.092,  0.015),
    (-0.084,  0.068,  0.128,  0.005),
    (-0.052,  0.084,  0.152, -0.004),
    (-0.015,  0.088,  0.160, -0.006),
    ( 0.022,  0.082,  0.152, -0.002),
    ( 0.052,  0.068,  0.132,  0.008),
    ( 0.076,  0.046,  0.105,  0.018),
    ( 0.094,  0.026,  0.082,  0.026),
], dtype=np.float64)

BEAK_MAXILLA = np.array([
    # z       half_w  top     mouth_line
    ( 0.028,  0.044,  0.096,  0.014),
    ( 0.062,  0.038,  0.094,  0.012),
    ( 0.098,  0.031,  0.091,  0.010),
    ( 0.134,  0.024,  0.085,  0.007),
    ( 0.166,  0.017,  0.074,  0.002),
    ( 0.190,  0.011,  0.054, -0.008),
    ( 0.206,  0.0055, 0.026, -0.024),
    ( 0.213,  0.0025, 0.002, -0.036),
], dtype=np.float64)

BEAK_MANDIBLE = np.array([
    # z       half_w  top     bottom
    (-0.056,  0.062,  0.008, -0.042),
    (-0.022,  0.068,  0.004, -0.048),
    ( 0.018,  0.054,  0.006, -0.042),
    ( 0.056,  0.035,  0.009, -0.028),
    ( 0.095,  0.026,  0.008, -0.020),
    ( 0.132,  0.019,  0.005, -0.015),
    ( 0.162,  0.012,  0.000, -0.014),
    ( 0.182,  0.005, -0.007, -0.016),
], dtype=np.float64)

BEAK_HINGE = (-0.038, 0.010)          # (z, y) jaw hinge in Head bind frame
BEAK_EYE = (0.036, 0.096, 0.0185)     # (z, y, eye_r) forward-and-lateral raptorial amber eye
BEAK_SIZE = 1.08
BEAK_TILE = 0.24


class BeakedWhistlerHead:
    """SDF & anatomical landmarks for `mod_head_beaked` in the `Head` bone's bind frame."""

    def __init__(self, k: float) -> None:
        s = k * BEAK_SIZE
        self.k = s
        ez, ey, er = BEAK_EYE
        self.eye_r = er * s
        self.eyes = []
        self.brows = []
        self.cheeks = []
        for sd in (-1.0, 1.0):
            e = np.array([sd * 0.052, ey, ez], dtype=np.float64) * s
            g = np.array([sd * 0.56, 0.06, 0.826], dtype=np.float64)
            g /= np.linalg.norm(g)
            axes = HD.frame(g, sd, 0.16)
            self.eyes.append({"c": e - g * 0.003 * s, "open": e + g * 0.002 * s, "axes": axes, "side": sd})
            # Supraorbital raptor brow ridge above each eye
            self.brows.append((
                np.array([sd * 0.032, 0.118, 0.066]) * s,
                np.array([sd * 0.074, 0.112, -0.005]) * s,
                0.012 * s,
                0.010 * s,
            ))
            # Swept auricular cheek-plumage tufts framing the jaw hinge
            self.cheeks.append((
                np.array([sd * 0.068, 0.056, 0.010]) * s,
                np.array([sd * 0.088, 0.036, -0.066]) * s,
                0.024 * s,
                0.014 * s,
            ))
        self.lids = (1.14, 0.78, 1.22)
        self.nape = (
            np.array([0.0, 0.092, -0.058]) * s,
            np.array([0.0, -0.048, -0.034]) * s,
            0.060 * s,
            0.054 * s,
        )
        # Dorsal keratinous resonant whistling-ridge chamber & paired acoustic nares slits along the upper culmen
        self.whistle_ridge_a = np.array([0.0, 0.104, 0.058]) * s
        self.whistle_ridge_b = np.array([0.0, 0.089, 0.148]) * s
        self.nares = [
            (np.array([sd * 0.0115, 0.094, 0.092]) * s, np.array([0.0032, 0.0030, 0.0145]) * s)
            for sd in (-1.0, 1.0)
        ]
        # Sub-mandibular throat sac / chin tuft on `face_jaw`
        self.throat = (
            np.array([0.0, -0.024, 0.008]) * s,
            np.array([0.0, -0.062, -0.028]) * s,
            0.046 * s,
            0.044 * s,
        )

    def upper_plumage(self, P_pts: np.ndarray) -> np.ndarray:
        s = self.k
        d = RP._loft(P_pts, BEAK_CRAN_UPPER, True, s, palate=0.006, rictus=-0.025, n_top=2.1)
        for a, b, ra, rb in self.brows:
            d = HD.smin(d, HD.round_cone(P_pts, a, b, ra, rb), 0.012 * s)
        for a, b, ra, rb in self.cheeks:
            d = HD.smin(d, HD.round_cone(P_pts, a, b, ra, rb), 0.016 * s)
        d = HD.smin(d, HD.round_cone(P_pts, *self.nape), 0.036 * s)
        for e in self.eyes:
            rim = HD.socket(P_pts, e["open"], e["axes"], np.array(self.lids) * self.eye_r * np.array([1.20, 1.35, 0.80]))
            d = HD.smin(d, rim, 0.006 * s)
            d = HD.smax(d, -HD.socket(P_pts, e["open"], e["axes"], np.array(self.lids) * self.eye_r), 0.003 * s)
        return np.maximum(d, -0.072 * s - P_pts[:, 1])

    def upper_beak(self, P_pts: np.ndarray) -> np.ndarray:
        s = self.k
        d = RP._loft(P_pts, BEAK_MAXILLA, True, s, palate=0.006, rictus=0.030, n_top=1.65)
        # Resonant dorsal whistling-ridge chamber along culmen
        d_ridge = HD.round_cone(P_pts, self.whistle_ridge_a, self.whistle_ridge_b, 0.0125 * s, 0.0075 * s)
        d = HD.smin(d, d_ridge, 0.008 * s)
        # Fluted acoustic resonance grooves flanking the culmen
        for sd in (-1.0, 1.0):
            ga = np.array([sd * 0.016, 0.088, 0.068]) * s
            gb = np.array([sd * 0.010, 0.074, 0.162]) * s
            d = HD.smax(d, -HD.round_cone(P_pts, ga, gb, 0.0038 * s, 0.0024 * s), 0.002 * s)
        for c_n, r_n in self.nares:
            d = HD.smax(d, -HD.ellipsoid(P_pts, c_n, r_n), 0.0015 * s)
        return d

    def lower_jaw_all(self, P_pts: np.ndarray) -> np.ndarray:
        s = self.k
        d = RP._loft(P_pts, BEAK_MANDIBLE, False, s)
        d = HD.smin(d, HD.round_cone(P_pts, *self.throat), 0.024 * s)
        return np.maximum(d, -0.078 * s - P_pts[:, 1])


def _encode_jpeg_rgb(arr01: np.ndarray, quality: int = 92, subsampling: int = 1) -> Tuple[bytes, str]:
    bio = io.BytesIO()
    im = Image.fromarray(np.rint(np.clip(arr01, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB")
    im.save(bio, "JPEG", quality=quality, subsampling=subsampling, optimize=True)
    return bio.getvalue(), "image/jpeg"


def _synthesize_beaked_1k_textures() -> Dict[str, Dict[str, Tuple[bytes, str]]]:
    """Synthesize 1K (`1024x1024` Albedo/Normal JPEG Q95 + `512x512` 4:4:4 ORM) PBR texture sets for `mod_head_beaked`."""
    H = W = 1024
    v = (np.arange(H, dtype=np.float32)[:, None] + 0.5) / H
    u = (np.arange(W, dtype=np.float32)[None, :] + 0.5) / W
    TAU = 2.0 * math.pi

    # 1. Iridescent Korona Cloud-Forest Raptor Plumage (`Mod.head_beaked_plumage`)
    lib_plum = gnat.load_library_pbr("plumage.contour.corvid", size=512) or gnat.load_library_pbr("plumage.feathers.raptor", size=512)
    n_rows, n_cols = 14, 18
    rv = (v * n_rows) % 1.0
    row_i = np.floor(v * n_rows)
    cu = ((u * n_cols + 0.5 * (row_i % 2.0)) % 1.0) - 0.5
    vane_d = np.sqrt((cu * 1.45) ** 2 + ((rv - 0.32) * 1.08) ** 2)
    rachis = np.exp(-((cu / 0.055) ** 2)) * (vane_d < 0.48)
    barbs = 0.5 + 0.5 * np.cos(TAU * (cu * 18.0 - rv * 11.0 * np.sign(cu + 1e-5)))
    feather_h = np.clip(0.64 - 0.38 * vane_d + 0.22 * rachis + 0.12 * barbs * (vane_d < 0.46), 0.0, 1.0)
    feather_ao = np.clip(1.0 - 0.36 * np.clip((vane_d - 0.34) / 0.18, 0.0, 1.0), 0.48, 1.0)

    # Rich slate-indigo crown/cheek feathers shifting to emerald-teal barb iridescence & golden-ochre rachis shafts
    c_indigo = np.array([0.13, 0.20, 0.33], dtype=np.float32)
    c_emerald = np.array([0.10, 0.42, 0.36], dtype=np.float32)
    c_ochre = np.array([0.72, 0.54, 0.24], dtype=np.float32)
    irid = np.clip((1.0 - vane_d * 1.6) * (0.4 + 0.6 * barbs), 0.0, 1.0)
    alb_p = c_indigo[None, None, :] * (1.0 - 0.58 * irid[..., None]) + c_emerald[None, None, :] * (0.58 * irid[..., None])
    alb_p = alb_p * (1.0 - 0.42 * rachis[..., None]) + c_ochre[None, None, :] * (0.42 * rachis[..., None])
    alb_p *= (0.78 + 0.34 * feather_h[..., None])
    nrm_p = gnat._sobel_height_to_normal(feather_h, 3.4)
    if lib_plum is not None and lib_plum.get("normal_xyz") is not None:
        lnrm = gnat._tile_sample_2d(lib_plum["normal_xyz"], H, W, 3.0, 3.0)
        nrm_p = gnat._blend_rnm(nrm_p, lnrm, 0.55)
    rgh_p = np.clip(0.52 - 0.14 * irid + 0.10 * (vane_d > 0.38), 0.32, 0.72).astype(np.float32)
    orm_p_512 = np.dstack([
        feather_ao[::2, ::2],
        rgh_p[::2, ::2],
        np.full((512, 512), 0.04, dtype=np.float32),
    ])

    # 2. Keratinous Resonant Whistling-Ridge Hornbill/Raptor Beak (`Mod.head_beaked_beak`)
    # UV `v` runs 0 (cere/base) -> 1 (hooked obsidian tip); `u` wraps round beak with acoustic lamellae
    lamellae = 0.5 + 0.5 * np.cos(TAU * (v * 26.0 + 0.04 * np.sin(TAU * u * 5.0)))
    flute_u = 0.5 + 0.5 * np.cos(TAU * u * 12.0)
    beak_h = np.clip(0.50 + 0.24 * lamellae * (1.0 - 0.5 * v) + 0.16 * flute_u, 0.0, 1.0)
    c_cere = np.array([0.82, 0.58, 0.20], dtype=np.float32)
    c_horn = np.array([0.56, 0.44, 0.28], dtype=np.float32)
    c_tip = np.array([0.10, 0.11, 0.13], dtype=np.float32)
    w_cere = np.clip(1.0 - v / 0.22, 0.0, 1.0)
    w_tip = np.clip((v - 0.48) / 0.46, 0.0, 1.0) ** 1.15
    alb_b = c_horn[None, None, :] * (1.0 - w_tip[..., None]) + c_tip[None, None, :] * w_tip[..., None]
    alb_b = alb_b * (1.0 - w_cere[..., None]) + c_cere[None, None, :] * w_cere[..., None]
    # Subtle crimson resonant ridge streak along mid-culmen
    c_ridge = np.array([0.64, 0.16, 0.14], dtype=np.float32)
    ridge_m = np.exp(-(((u - 0.5) / 0.09) ** 2)) * (1.0 - w_tip) * (1.0 - 0.5 * w_cere)
    alb_b = alb_b * (1.0 - 0.55 * ridge_m[..., None]) + c_ridge[None, None, :] * (0.55 * ridge_m[..., None])
    alb_b *= (0.86 + 0.24 * beak_h[..., None])
    nrm_b = gnat._sobel_height_to_normal(beak_h, 2.8)
    lib_beak = gnat.load_library_pbr("skin.keratin.beak", size=512)
    if lib_beak is not None and lib_beak.get("normal_xyz") is not None:
        nrm_b = gnat._blend_rnm(nrm_b, gnat._tile_sample_2d(lib_beak["normal_xyz"], H, W, 2.0, 2.0), 0.50)
    rgh_b = np.clip(0.36 - 0.14 * w_tip + 0.12 * w_cere - 0.05 * lamellae, 0.18, 0.52).astype(np.float32)
    ao_b = np.clip(0.84 + 0.16 * lamellae, 0.72, 1.0).astype(np.float32)
    orm_b_512 = np.dstack([ao_b[::2, ::2], rgh_b[::2, ::2], np.zeros((512, 512), dtype=np.float32)])

    # 3. Dark Amber Raptorial Eye with Specular Corneal Glint (`Mod.head_beaked_eye`)
    th = (v ** 2) * math.pi
    ph = u * TAU
    cg = np.cos(th)
    rad = np.sin(th)
    pupil = 1.0 - np.clip((rad - 0.25) / 0.035, 0.0, 1.0)
    collarette = np.exp(-(((rad - 0.34) / 0.075) ** 2))
    fibers = 0.5 + 0.5 * np.cos(ph * 42.0 + 3.0 * np.sin(rad * 18.0))
    limbus = np.clip((rad - 0.58) / 0.10, 0.0, 1.0)
    c_gold_in = np.array([0.92, 0.62, 0.14], dtype=np.float32)
    c_amber_out = np.array([0.46, 0.22, 0.05], dtype=np.float32)
    c_sclera = np.array([0.07, 0.05, 0.04], dtype=np.float32)
    iris_t = np.clip((rad - 0.25) / 0.35, 0.0, 1.0) + np.zeros_like(u)
    alb_e = c_gold_in[None, None, :] * (1.0 - iris_t[..., None]) + c_amber_out[None, None, :] * iris_t[..., None]
    alb_e = alb_e * (0.82 + 0.26 * fibers[..., None] + 0.28 * collarette[..., None])
    alb_e = alb_e * (1.0 - limbus[..., None]) + c_sclera[None, None, :] * limbus[..., None]
    alb_e = alb_e * (1.0 - pupil[..., None]) + 0.012 * pupil[..., None]
    # Crisp specular corneal glint fleck & ultra-smooth wet corneal ORM (`rough=0.045`)
    glint = np.exp(-(((u - 0.32) / 0.032) ** 2 + ((rad - 0.30) / 0.036) ** 2))
    alb_e = np.clip(alb_e + 0.75 * glint[..., None], 0.0, 1.0)
    orm_e_512 = np.dstack([
        np.ones((512, 512), dtype=np.float32),
        np.full((512, 512), 0.045, dtype=np.float32),
        np.zeros((512, 512), dtype=np.float32),
    ])
    nrm_flat = np.dstack([np.full((H, W), 0.5, np.float32), np.full((H, W), 0.5, np.float32), np.ones((H, W), np.float32)])

    # 4. Avian Palate, Tongue & Rictus (`Mod.head_beaked_mouth`)
    palate_ridges = (0.5 + 0.5 * np.cos(TAU * (v * 16.0 + 0.15 * np.sin(TAU * u * 3.0)))).astype(np.float32)
    alb_m = np.array([0.44, 0.20, 0.24], dtype=np.float32)[None, None, :] * (0.82 + 0.26 * palate_ridges[..., None])
    nrm_m = gnat._sobel_height_to_normal(palate_ridges, 2.0)
    orm_m_512 = np.dstack([
        (0.75 + 0.25 * palate_ridges[::2, ::2]).astype(np.float32),
        np.full((512, 512), 0.32, dtype=np.float32),
        np.zeros((512, 512), dtype=np.float32),
    ])

    return {
        "plumage": {
            "image": _encode_jpeg_rgb(alb_p, 82),
            "mr": _encode_jpeg_rgb(orm_p_512, 84, subsampling=0),
            "normal": _encode_jpeg_rgb(np.clip(nrm_p * 0.5 + 0.5, 0.0, 1.0), 78),
        },
        "beak": {
            "image": _encode_jpeg_rgb(alb_b, 84),
            "mr": _encode_jpeg_rgb(orm_b_512, 84, subsampling=0),
            "normal": _encode_jpeg_rgb(np.clip(nrm_b * 0.5 + 0.5, 0.0, 1.0), 80),
        },
        "eye": {
            "image": _encode_jpeg_rgb(alb_e, 86),
            "mr": _encode_jpeg_rgb(orm_e_512, 84, subsampling=0),
            "normal": _encode_jpeg_rgb(nrm_flat, 75),
        },
        "mouth": {
            "image": _encode_jpeg_rgb(alb_m, 80),
            "mr": _encode_jpeg_rgb(orm_m_512, 82, subsampling=0),
            "normal": _encode_jpeg_rgb(np.clip(nrm_m * 0.5 + 0.5, 0.0, 1.0), 76),
        },
    }


def _joint_delta_fn_from_kit(kit: Dict[str, Any], skel: Dict[str, Any]):
    J_list = skel["joints"]
    T_cnt = len(kit["morph"]["targets"])
    D = np.zeros((T_cnt, len(J_list), 3), dtype=np.float64)
    for t_str, rows in kit["morph"]["morph_joints"].items():
        ti = int(t_str)
        if ti < T_cnt:
            for r in rows:
                if int(r[0]) < len(J_list):
                    D[ti, int(r[0])] = r[1:4]
    for i_f in kit["morph"]["follow"]:
        idx_f = int(i_f)
        if idx_f < len(J_list) and int(J_list[idx_f]["parent"]) >= 0:
            D[:, idx_f] = D[:, int(J_list[idx_f]["parent"])]
    by_name = {j["name"]: idx for idx, j in enumerate(J_list)}
    return (lambda nm: D[:, by_name[nm]]), D


def _finalize_mod_glb_with_tangents_and_orm(glb_path: Path) -> None:
    """Add Lengyel `TANGENT`s + `occlusionTexture`, quantize `WEIGHTS_0` (`u8`), and strip build-only `_VIDX`
    AFTER `.gshapes.bin` has been written (preserving 100% exact vertex counts & morph target indices!)."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    for mat in j.get("materials", []):
        mat["doubleSided"] = True
        mr_tex = mat.get("pbrMetallicRoughness", {}).get("metallicRoughnessTexture")
        if mr_tex is not None and "occlusionTexture" not in mat:
            mat["occlusionTexture"] = {"index": mr_tex["index"], "strength": 0.90}

    for mesh_obj in j.get("meshes", []):
        has_targets = any(bool(pr.get("targets")) for pr in mesh_obj.get("primitives", []))
        for pr in mesh_obj.get("primitives", []):
            at = pr["attributes"]
            at.pop("_VIDX", None)
            P_v = glbio.accessor(j, b, at["POSITION"]).astype(np.float32)
            N_v = glbio.accessor(j, b, at["NORMAL"]).astype(np.float32)
            UV_v = glbio.accessor(j, b, at["TEXCOORD_0"]).astype(np.float32)
            T_v = glbio.accessor(j, b, pr["indices"]).reshape(-1, 3).astype(np.int32)
            if not has_targets:
                tan_v = gnat.compute_lengyel_tangents(P_v, N_v, UV_v, T_v)
                tan_bv = len(j["bufferViews"])
                raw_tan = np.ascontiguousarray(tan_v).tobytes()
                j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw_tan), "target": 34962})
                bv_blobs[tan_bv] = raw_tan
                tan_acc = len(j["accessors"])
                j["accessors"].append({"bufferView": tan_bv, "componentType": 5126, "count": len(tan_v), "type": "VEC4"})
                at["TANGENT"] = tan_acc

            if "WEIGHTS_0" in at:
                w_acc = j["accessors"][at["WEIGHTS_0"]]
                if w_acc.get("componentType") == 5126 and w_acc.get("type") == "VEC4":
                    W_f = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32)
                    w_sum = np.maximum(W_f.sum(axis=1, keepdims=True), 1e-6)
                    W_i = np.clip(np.rint((W_f / w_sum) * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    w_acc["componentType"] = 5121
                    w_acc["normalized"] = True
                    w_bv = w_acc["bufferView"]
                    j["bufferViews"][w_bv].pop("byteStride", None)
                    bv_blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()

    # Garbage-collect unused `_VIDX` accessors & bufferViews cleanly
    used_accs: List[int] = []
    for m_obj in j.get("meshes", []):
        for p_obj in m_obj.get("primitives", []):
            for acc_i in p_obj.get("attributes", {}).values():
                if acc_i not in used_accs:
                    used_accs.append(acc_i)
            if "indices" in p_obj and p_obj["indices"] not in used_accs:
                used_accs.append(p_obj["indices"])
            for tgt in p_obj.get("targets", []):
                for acc_i in tgt.values():
                    if acc_i not in used_accs:
                        used_accs.append(acc_i)
    for sk_obj in j.get("skins", []):
        if "inverseBindMatrices" in sk_obj and sk_obj["inverseBindMatrices"] not in used_accs:
            used_accs.append(sk_obj["inverseBindMatrices"])

    used_accs.sort()
    acc_map = {old_i: new_i for new_i, old_i in enumerate(used_accs)}
    new_accs = [copy.deepcopy(j["accessors"][old_i]) for old_i in used_accs]
    for m_obj in j.get("meshes", []):
        for p_obj in m_obj.get("primitives", []):
            p_obj["attributes"] = {k: acc_map[v] for k, v in p_obj["attributes"].items()}
            if "indices" in p_obj:
                p_obj["indices"] = acc_map[p_obj["indices"]]
            for tgt in p_obj.get("targets", []):
                for tk in list(tgt.keys()):
                    tgt[tk] = acc_map[tgt[tk]]
    for sk_obj in j.get("skins", []):
        if "inverseBindMatrices" in sk_obj:
            sk_obj["inverseBindMatrices"] = acc_map[sk_obj["inverseBindMatrices"]]
    j["accessors"] = new_accs

    # Deduplicate identical image blobs across materials (e.g. shared plumage/detail textures) before GC!
    seen_img_bytes: Dict[bytes, int] = {}
    img_remap: Dict[int, int] = {}
    dedup_images: List[Dict[str, Any]] = []
    for old_im_i, im_obj in enumerate(j.get("images", [])):
        raw_im = bv_blobs[im_obj["bufferView"]]
        if raw_im in seen_img_bytes:
            img_remap[old_im_i] = seen_img_bytes[raw_im]
        else:
            new_im_i = len(dedup_images)
            seen_img_bytes[raw_im] = new_im_i
            img_remap[old_im_i] = new_im_i
            dedup_images.append(copy.deepcopy(im_obj))
    if dedup_images:
        j["images"] = dedup_images
        for tx_obj in j.get("textures", []):
            if "source" in tx_obj:
                tx_obj["source"] = img_remap[tx_obj["source"]]

    used_bvs: List[int] = []
    for a_obj in j["accessors"]:
        if "bufferView" in a_obj and a_obj["bufferView"] not in used_bvs:
            used_bvs.append(a_obj["bufferView"])
    for im_obj in j.get("images", []):
        if "bufferView" in im_obj and im_obj["bufferView"] not in used_bvs:
            used_bvs.append(im_obj["bufferView"])
    used_bvs.sort()
    bv_map = {old_b: new_b for new_b, old_b in enumerate(used_bvs)}

    new_bvs, buf_parts, off = [], [], 0
    for old_b in used_bvs:
        bv_c = copy.deepcopy(j["bufferViews"][old_b])
        data = bv_blobs[old_b]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        bv_c["byteOffset"] = off
        bv_c["byteLength"] = len(data)
        new_bvs.append(bv_c)
        buf_parts.append(data)
        off += len(data)
    for a_obj in j["accessors"]:
        if "bufferView" in a_obj:
            a_obj["bufferView"] = bv_map[a_obj["bufferView"]]
    for im_obj in j["images"]:
        if "bufferView" in im_obj:
            im_obj["bufferView"] = bv_map[im_obj["bufferView"]]
    j["bufferViews"] = new_bvs

    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


def build_mod_head_beaked_for_body(body_id: str, tex_pack: Dict[str, Dict[str, Tuple[bytes, str]]]) -> Dict[str, Any]:
    """Sculpt `godot/data/characters/pieces/{body_id}/mod_head_beaked.{glb,gshapes.bin}` and return its `kit` item dict."""
    base_glb = GODOT_CHAR_DIR / "pieces" / body_id / "base.glb"
    base_morph = CORE_CHAR_DIR / "pieces" / body_id / "base.morph.bin"
    kit_doc = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
    skel_doc = json.loads((GODOT_CHAR_DIR / body_id / "skeleton.json").read_text(encoding="utf-8"))

    body = mods.Body(str(base_glb))
    nh_rows, _ = mods.nonhuman_joints(body)
    body.add(nh_rows)

    k_sc = mods.head_scale(body)
    H_pos = body.P("Head")
    hj = body.jidx["Head"]
    jj = body.jidx["face_jaw"]
    bw = BeakedWhistlerHead(k_sc)
    s = bw.k
    rec = mods.Recipe()

    def _new_smooth():
        m = mods._Smooth(rec)
        m.C = []
        return m

    plum_m, beak_m, mouth_m, eye_m, lid_m = (_new_smooth() for _ in range(5))

    # 1. Upper feathered cranium, brow ridges & cheek tufts (`Head`)
    lo_c = np.array([-0.14, -0.09, -0.14]) * s
    hi_c = np.array([0.14, 0.20, 0.13]) * s
    Vc, Tc, Nc, _ = RP._mesh(bw.upper_plumage, lo_c, hi_c, 0.0056)
    Vc, Tc, Uc, Nc, src_c = HD.box_uv(Vc, Tc, Nc, np.arange(len(Vc)))
    inside_c = (Vc[:, 1] < 0.014 * s) & (Nc[:, 1] < -0.35) & (Vc[:, 2] > -0.015 * s)
    mats_c = np.where(inside_c[Tc].all(1), "mouth", "plum")
    RP.surface(
        {"plum": plum_m, "mouth": mouth_m},
        Vc + H_pos,
        Tc,
        Uc,
        np.ones((len(Vc), 3)),
        [(hj, 1.0)],
        mats_c,
        {"src": src_c, "vid": {}},
        tile=BEAK_TILE,
    )

    # Sculpted occipital & crown plumage crest blades (`Head`) sweeping back from mid-crown
    for ci, (z_cr, y_cr, h_cr, tilt_x) in enumerate([
        (0.015, 0.156, 0.052, 0.0),
        (-0.012, 0.158, 0.064, 0.0),
        (-0.042, 0.150, 0.072, 0.0),
        (-0.068, 0.132, 0.066, 0.0),
        (-0.025, 0.148, 0.054, -0.024),
        (-0.025, 0.148, 0.054, 0.024),
        (-0.055, 0.136, 0.058, -0.030),
        (-0.055, 0.136, 0.058, 0.030),
    ]):
        root_p = H_pos + np.array([tilt_x * s, y_cr * s, z_cr * s])
        up_dir = np.array([tilt_x * 2.2, 0.62, -0.78], dtype=np.float64)
        up_dir /= np.linalg.norm(up_dir)
        bk_dir = np.array([0.0, -0.68, -0.73], dtype=np.float64)
        bk_dir /= np.linalg.norm(bk_dir)
        RP.blade(
            plum_m,
            plum_m.C,
            root_p,
            up_dir,
            bk_dir,
            h_cr * s,
            0.018 * s,
            0.0038 * s,
            [(hj, 1.0)],
            RP.RIGID,
        )

    # 2. Upper hooked maxilla with resonant whistling-ridge culmen (`Head`)
    lo_b = np.array([-0.065, -0.055, 0.015]) * s
    hi_b = np.array([0.065, 0.125, 0.230]) * s
    Vb, Tb, Nb, _ = RP._mesh(bw.upper_beak, lo_b, hi_b, 0.0044)
    inside_b = (Vb[:, 1] < (RP._lerp(BEAK_MAXILLA, 3, Vb[:, 2] / s) + 0.002) * s) & (Nb[:, 1] < -0.32) & (Vb[:, 2] < 0.185 * s)
    # Parametric beak UVs: `v` from root (0) to hooked tip (1) so cere->horn->obsidian tip gradient aligns!
    u_beak = (np.arctan2(Vb[:, 0], Vb[:, 1] - 0.04 * s) / (2.0 * math.pi)) % 1.0
    v_beak = np.clip((Vb[:, 2] / s - 0.028) / (0.213 - 0.028), 0.0, 1.0)
    Ub = np.stack([u_beak, v_beak], axis=1)
    mats_b = np.where(inside_b[Tb].all(1), "mouth", "beak")
    RP.surface(
        {"beak": beak_m, "mouth": mouth_m},
        Vb + H_pos,
        Tb,
        Ub,
        np.ones((len(Vb), 3)),
        [(hj, 1.0)],
        mats_b,
        {"src": np.arange(len(Vb)), "vid": {}},
        tile=1.0,
    )

    # 3. Articulated lower whistling mandible & sub-mandibular throat plumage (`face_jaw`!)
    lo_j = np.array([-0.095, -0.090, -0.075]) * s
    hi_j = np.array([0.095, 0.032, 0.200]) * s
    Vj, Tj, Nj, _ = RP._mesh(bw.lower_jaw_all, lo_j, hi_j, 0.0046)
    is_keratin_j = Vj[:, 2] >= 0.034 * s
    inside_j = (Vj[:, 1] > (RP._lerp(BEAK_MANDIBLE, 2, Vj[:, 2] / s) - 0.002) * s) & (Nj[:, 1] > 0.35) & (Vj[:, 2] > 0.01 * s) & (Vj[:, 2] < 0.165 * s)
    uj_ang = (np.arctan2(Vj[:, 0], -(Vj[:, 1] + 0.01 * s)) / (2.0 * math.pi)) % 1.0
    vj_len = np.clip((Vj[:, 2] / s - 0.028) / (0.184 - 0.028), 0.05, 0.98)
    Uj = np.where(
        is_keratin_j[:, None],
        np.stack([uj_ang, vj_len], axis=1),
        np.stack([Vj[:, 0] / BEAK_TILE, Vj[:, 2] / BEAK_TILE], axis=1),
    )
    tri_ker = is_keratin_j[Tj].mean(axis=1) >= 0.5
    tri_in = inside_j[Tj].all(axis=1)
    mats_j = np.where(tri_in, "mouth", np.where(tri_ker, "beak", "plum"))
    RP.surface(
        {"beak": beak_m, "plum": plum_m, "mouth": mouth_m},
        Vj + H_pos,
        Tj,
        Uj,
        np.ones((len(Vj), 3)),
        [(jj, 1.0)],
        mats_j,
        {"src": np.arange(len(Vj)), "vid": {}},
        tile=1.0,
    )

    # Rictus commissure fold bridging `Head` and `face_jaw` + narrow avian whistling tongue on `face_jaw`
    for sx in (-1.0, 1.0):
        ric_rows = []
        for qi in range(5):
            ur = qi / 4.0
            jw_r = [(hj, 1.0 - ur), (jj, ur)]
            ring = []
            for ki, zr in enumerate(np.linspace(0.012, 0.058, 5)):
                wx = sx * (0.034 - 0.006 * (zr - 0.012) / 0.046) * s
                y_hi = 0.016 * s
                y_lo = 0.004 * s
                pr_pt = H_pos + np.array([wx, y_hi * (1.0 - ur) + y_lo * ur, zr * s])
                vi = mouth_m.v(pr_pt, (ki / 4.0, ur), jw_r, RP.RIGID)
                mouth_m.C.append(np.ones(3))
                ring.append(vi)
            ric_rows.append(ring)
        for r_i in range(4):
            for c_i in range(4):
                a0, a1, b1, b0 = ric_rows[r_i][c_i], ric_rows[r_i][c_i + 1], ric_rows[r_i + 1][c_i + 1], ric_rows[r_i + 1][c_i]
                mouth_m.T += [[a0, a1, b1], [a0, b1, b0], [a0, b1, a1], [a0, b0, b1]]

    # Narrow grooved avian whistling tongue on `face_jaw`
    t_rows = []
    for qi, zr in enumerate(np.linspace(0.018, 0.135, 7)):
        ut = qi / 6.0
        c_pt = H_pos + np.array([0.0, (0.008 - 0.006 * ut) * s, zr * s])
        rw = (0.011 * (1.0 - 0.72 * ut)) * s
        rh = (0.004 * (1.0 - 0.55 * ut)) * s
        ring, first_v = [], None
        for ri in range(9):
            th = 2.0 * math.pi * ri / 8.0
            pt_t = c_pt + np.array([rw * math.sin(th), rh * math.cos(th), 0.0])
            vi = mouth_m.v(pt_t, (ri / 8.0, ut), [(jj, 1.0)], RP.RIGID, vid=None if ri < 8 else mouth_m.VID[first_v])
            if ri == 0:
                first_v = vi
            mouth_m.C.append(np.ones(3))
            ring.append(vi)
        t_rows.append(ring)
    mouth_m.grid(t_rows)

    # 4. Seamless neck collar (`mods._head_collar`) blending `Neck`/`Spine2`/`Shoulder` -> `Head`
    collar_m, neck_axis, hide = mods._head_collar(body, rec, k_sc, BEAK_TILE)

    # 5. Dark amber eyeballs (`Head`) + animated `blink` eyelids (`Mesh 1`, `targetNames: ['blink']`)
    eV, _, eU, eT = AM.eyeball(bw.eyes, bw.eye_r, H_pos)
    for p_e, u_e in zip(eV, eU):
        eye_m.v(p_e, tuple(u_e), [(hj, 1.0)], RP.RIGID)
    eye_m.T = eT.tolist()

    lV, _, _, lT, ldV, ldN, lU = RP.lids(bw, color=(1.0, 1.0, 1.0), open_deg=42.0, shut_deg=-38.0, span=155.0)
    for p_l, u_l in zip(lV + H_pos, lU):
        lid_m.v(p_l, tuple(u_l / BEAK_TILE), [(hj, 1.0)], RP.RIGID)
    lid_m.T = lT.tolist()

    prims = []
    # Merge cranium plumage + seamless neck collar onto `Mod.head_beaked_plumage` (or keep distinct material names cleanly)
    p_plum = plum_m.prim({"name": "Mod.head_beaked_plumage"}, tex_pack["plumage"]["image"])
    p_plum.update({"mr": tex_pack["plumage"]["mr"], "normal": tex_pack["plumage"]["normal"]})
    prims.append(p_plum)

    p_col = collar_m.prim({"name": "Mod.head_beaked_neck"}, tex_pack["plumage"]["image"], outward=neck_axis)
    p_col.update({"mr": tex_pack["plumage"]["mr"], "normal": tex_pack["plumage"]["normal"]})
    prims.append(p_col)

    p_beak = beak_m.prim({"name": "Mod.head_beaked_beak"}, tex_pack["beak"]["image"])
    p_beak.update({"mr": tex_pack["beak"]["mr"], "normal": tex_pack["beak"]["normal"]})
    prims.append(p_beak)

    p_mouth = mouth_m.prim({"name": "Mod.head_beaked_mouth"}, tex_pack["mouth"]["image"])
    p_mouth.update({"mr": tex_pack["mouth"]["mr"], "normal": tex_pack["mouth"]["normal"]})
    prims.append(p_mouth)

    p_eye = eye_m.prim({"name": "Mod.head_beaked_eye"}, tex_pack["eye"]["image"])
    p_eye.update({"mr": tex_pack["eye"]["mr"], "normal": tex_pack["eye"]["normal"]})
    prims.append(p_eye)

    p_lid = lid_m.prim({"name": "Mod.head_beaked_lids"}, tex_pack["plumage"]["image"])
    p_lid.update({
        "mr": tex_pack["plumage"]["mr"],
        "normal": tex_pack["plumage"]["normal"],
        "mesh": 1,
        "targets": {"blink": (ldV, ldN)},
    })
    prims.append(p_lid)

    out_glb = GODOT_CHAR_DIR / "pieces" / body_id / "mod_head_beaked.glb"
    out_gsh = GODOT_CHAR_DIR / "pieces" / body_id / "mod_head_beaked.gshapes.bin"
    mods.write_piece(body, str(out_glb), "mod_head_beaked", prims)

    # Emit exact `GSH1` `.gshapes.bin` from `base.morph.bin` + `kit.json` `morph_joints` BEFORE stripping `_VIDX`!
    n_targets = len(kit_doc["morph"]["targets"])
    ents_base = mm.unpack_morphs(base_morph.read_bytes())
    d_base = mm.dense_morphs(next(e for e in ents_base if "Human.body" in e[0]), n_targets)
    d_joint, _ = _joint_delta_fn_from_kit(kit_doc, skel_doc)
    hips_y = max(float(body.P("Hips")[1]), 0.1)
    s_hips = d_joint("Hips")[:, 1] / hips_y
    D_mod = rec.deltas(d_base, d_joint, s_hips)
    gsh_bytes = mm.godot_shapes(str(out_glb), lambda _n: "mod_head_beaked", {"d_mod_head_beaked": D_mod})
    out_gsh.write_bytes(gsh_bytes)

    _finalize_mod_glb_with_tangents_and_orm(out_glb)

    n_bt = len(body.prims["Human.body"]["T"])
    a_bits = np.zeros((n_bt + 7) // 8 * 8, dtype=np.uint8)
    a_bits[hide] = 1
    hide_b64 = base64.b64encode(np.packbits(a_bits, bitorder="little").tobytes()).decode("ascii")
    hinge = [0.0, round(float(BEAK_HINGE[1] * s), 5), round(float(BEAK_HINGE[0] * s), 5)]

    return {
        "id": "mod_head_beaked",
        "name": "Korona Beaked Whistler Head",
        "slot": "mods",
        "role": "mod",
        "glb": f"pieces/{body_id}/mod_head_beaked.glb",
        "grants": {"head": "beaked"},
        "group": "head",
        "kind": "therian",
        "replaces_head": True,
        "hide": hide_b64,
        "hides": int(len(hide)),
        "hide_parts": list(mods.HEAD_PARTS),
        "jaw": {"pivot": hinge, "deg": 7.5, "period": 4.4, "hold": 0.38},
        "made_by": "godot_native_v2",
        "godot_native": True,
    }


# ===========================================================================================================
# 3. TWO KORONA `1024x1024` `skin_detail` MASKS (`skin_kor_toad_parotoid_mottle` & `skin_kor_hoar_cryo_veins`)
# ===========================================================================================================

def _bake_makehuman_uv_skin_mask_1k(body: mods.Body, mode: str, px: int = 1024) -> Tuple[bytes, str]:
    """Bake a seamless 3D-space -> MakeHuman `Human.body` UV `1024x1024` RGBA mask PNG (with 8-px island dilation):
      - `mode == 'toad'`: wet-sheen poison-dart & tepui-toad parotoid gland rosettes (`R` spots, `G` reticulated net,
        `B` parotoid marble blotches, `A` warm golden-ochre ventral belly/throat + parotoid gland-ring countershading).
      - `mode == 'hoar'`: `+3,825 m` Hoar-Table frost-adapted branching capillary cryo-veins (`G` vascular net,
        `R` fine frost speckles, `B` cryo mottling, `A` highland frost-flushed cheek/knuckle/collarbone bloom).
    """
    S = body.prims["Human.body"]
    P_v = S["POSITION"].astype(np.float64)
    U_v = S["TEXCOORD_0"].astype(np.float64)
    T_v = S["T"]
    fn = np.cross(P_v[T_v[:, 1]] - P_v[T_v[:, 0]], P_v[T_v[:, 2]] - P_v[T_v[:, 0]])
    Nv = np.zeros_like(P_v)
    for c_i in range(3):
        np.add.at(Nv, T_v[:, c_i], fn)
    Nv /= np.maximum(np.linalg.norm(Nv, axis=1, keepdims=True), 1e-12)

    if mode == "toad":
        alpha_v = AM.belly_share(body, P_v, Nv)
        # Boost parotoid shoulder/scapula gland ring highlights in `alpha_v`
        ny = body.P("Neck")[1]
        parotoid = (
            np.exp(-(((P_v[:, 1] - (ny - 0.05)) / 0.07) ** 2))
            * np.exp(-(((np.abs(P_v[:, 0]) - 0.085) / 0.055) ** 2))
            * np.clip(-Nv[:, 2] * 0.6 + 0.5, 0.0, 1.0)
        )
        alpha_v = np.clip(np.maximum(alpha_v, 0.55 * parotoid), 0.0, 1.0)
    else:
        # Hoar-Table frost flush on cheeks, nose bridge, ears, knuckles & upper sternum
        hd_y = body.P("Head")[1]
        face_flush = np.exp(-(((P_v[:, 1] - (hd_y + 0.045)) / 0.055) ** 2)) * np.clip(Nv[:, 2] * 0.7 + 0.35, 0.0, 1.0)
        hand_flush = np.clip((np.abs(P_v[:, 0]) - 0.48) / 0.22, 0.0, 1.0)
        alpha_v = np.clip(0.36 * face_flush + 0.28 * hand_flush, 0.0, 0.65)

    acc_pos = np.zeros((px, px, 3), dtype=np.float64)
    acc_a = np.zeros((px, px), dtype=np.float64)
    have = np.zeros((px, px), dtype=bool)
    UVp = U_v * px - 0.5

    for t in T_v:
        a, b, c = UVp[t]
        lo = np.clip(np.floor(np.minimum(np.minimum(a, b), c)).astype(np.int32), 0, px - 1)
        hi = np.clip(np.ceil(np.maximum(np.maximum(a, b), c)).astype(np.int32), 0, px - 1)
        if (hi < lo).any():
            continue
        X, Y = np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1))
        Q = np.stack([X.ravel(), Y.ravel()], axis=1).astype(np.float64)
        v0, v1, v2 = b - a, c - a, Q - a
        den = v0[0] * v1[1] - v1[0] * v0[1]
        if abs(den) < 1e-12:
            continue
        w1 = (v2[:, 0] * v1[1] - v1[0] * v2[:, 1]) / den
        w2 = (v0[0] * v2[:, 1] - v2[:, 0] * v0[1]) / den
        w0 = 1.0 - w1 - w2
        ins = (w0 >= -0.025) & (w1 >= -0.025) & (w2 >= -0.025)
        if not ins.any():
            continue
        W_b = np.stack([w0, w1, w2], axis=1)[ins]
        q = Q[ins].astype(np.int32)
        acc_pos[q[:, 1], q[:, 0]] = W_b @ P_v[t]
        acc_a[q[:, 1], q[:, 0]] = W_b @ alpha_v[t]
        have[q[:, 1], q[:, 0]] = True

    ii = np.nonzero(have)
    pts_3d = acc_pos[ii]
    F = np.zeros((px, px, 4), dtype=np.float32)

    if mode == "toad":
        # Poison-dart & parotoid toad fields (finer multi-scale Worley ocelli + parotoid marbling)
        f1_a, f2_a = AM.worley(pts_3d, 0.046, 17)
        f1_b, f2_b = AM.worley(pts_3d, 0.024, 29)
        fb = 0.50 * RP._noise(pts_3d, 0.062, 41) + 0.32 * RP._noise(pts_3d, 0.028, 43) + 0.18 * RP._noise(pts_3d, 0.012, 47)
        r_ch = np.clip((0.68 * f1_a + 0.32 * f1_b) / 0.90, 0.0, 1.0)
        g_ch = np.clip(((0.70 * (f2_a - f1_a) + 0.30 * (f2_b - f1_b))) / 0.62, 0.0, 1.0)
        b_ch = np.clip((fb - 0.5) * 2.55 + 0.5, 0.0, 1.0)
        F[ii[0], ii[1], 0] = r_ch
        F[ii[0], ii[1], 1] = g_ch
        F[ii[0], ii[1], 2] = b_ch
    else:
        # Hoar-Table cryo-veins: fine branching Worley ridge capillaries (`f2 - f1` near 0 triggers `kind='net'`!)
        f1_v, f2_v = AM.worley(pts_3d + 0.012 * (RP._noise(pts_3d, 0.035, 61)[:, None] - 0.5), 0.038, 71)
        f1_f, f2_f = AM.worley(pts_3d, 0.019, 73)
        vein_ridge = np.minimum((f2_v - f1_v) / 0.42, (f2_f - f1_f) / 0.28)
        # Modulate vein visibility so capillaries cluster naturally on cheeks, neck, forearms, hands & calves
        mottle = 0.55 * RP._noise(pts_3d, 0.08, 79) + 0.45 * RP._noise(pts_3d, 0.032, 83)
        g_vein = np.clip(vein_ridge + 0.22 * (1.0 - mottle), 0.0, 1.0)
        F[ii[0], ii[1], 0] = np.clip(f1_v / 0.92, 0.0, 1.0)
        F[ii[0], ii[1], 1] = g_vein
        F[ii[0], ii[1], 2] = np.clip((mottle - 0.5) * 2.2 + 0.5, 0.0, 1.0)

    F[ii[0], ii[1], 3] = np.clip(acc_a[ii], 0.0, 1.0)

    # Dilate 8 texels past UV island boundaries so mipmaps never bleed black seams
    for _ in range(8):
        grow = ~have
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            src_m = np.roll(np.roll(have, dy, 0), dx, 1) & grow
            F[src_m] = np.roll(np.roll(F, dy, 0), dx, 1)[src_m]
            have = have | src_m
            grow = ~have

    bio = io.BytesIO()
    im_rgba = Image.fromarray(np.rint(np.clip(F, 0.0, 1.0) * 255.0).astype(np.uint8), "RGBA")
    im_rgba = im_rgba.filter(ImageFilter.GaussianBlur(radius=1.35))
    q_arr = (np.rint(np.asarray(im_rgba, dtype=np.float32) / 8.0) * 8.0).clip(0.0, 255.0).astype(np.uint8)
    Image.fromarray(q_arr, "RGBA").save(bio, "PNG", optimize=True, compress_level=9)
    return bio.getvalue(), "image/png"


def _synthesize_skin_detail_tile_1k(mode: str) -> Tuple[Tuple[bytes, str], Tuple[bytes, str], Tuple[bytes, str]]:
    """Synthesize `1024x1024` tileable `(albedo_jpg, orm_512_jpg, normal_jpg)` for `skin_kor_*` detail carrier."""
    H = W = 1024
    v = (np.arange(H, dtype=np.float32)[:, None] + 0.5) / H
    u = (np.arange(W, dtype=np.float32)[None, :] + 0.5) / W
    TAU = 2.0 * math.pi

    if mode == "toad":
        lib_toad = gnat.load_library_pbr("skin.amphibian.warty_toad", size=512) or gnat.load_library_pbr("skin.smooth", size=512)
        # Raised parotoid glandules & moist amphibian skin pores (mean ~ 0.78 neutral grey so `c1/c2/c3` tint cleanly!)
        g1 = 0.5 + 0.5 * np.cos(TAU * u * 14.0 + 0.6 * np.sin(TAU * v * 9.0)) * np.cos(TAU * v * 14.0)
        g2 = 0.5 + 0.5 * np.sin(TAU * (u * 31.0 + v * 27.0)) * np.cos(TAU * (u * 23.0 - v * 29.0))
        wart_h = np.clip(0.45 + 0.36 * (g1 ** 1.8) + 0.19 * g2, 0.0, 1.0)
        lum = np.clip(0.74 + 0.22 * wart_h, 0.52, 0.98).astype(np.float32)
        alb = np.dstack([lum, lum * 1.02, lum * 0.97])
        nrm = gnat._sobel_height_to_normal(wart_h, 3.1)
        if lib_toad is not None and lib_toad.get("normal_xyz") is not None:
            nrm = gnat._blend_rnm(nrm, gnat._tile_sample_2d(lib_toad["normal_xyz"], H, W, 2.0, 2.0), 0.65)
        orm_512 = np.dstack([
            (0.76 + 0.24 * wart_h[::2, ::2]).astype(np.float32),
            np.full((512, 512), 0.28, dtype=np.float32),  # wet amphibian sheen!
            np.zeros((512, 512), dtype=np.float32),
        ])
    else:
        # Fine frost-adapted highland human skin micro-relief
        pore = 0.5 + 0.5 * np.sin(TAU * u * 36.0) * np.cos(TAU * v * 36.0)
        lum = np.clip(0.84 + 0.08 * pore, 0.76, 0.94).astype(np.float32)
        alb = np.dstack([lum * 0.98, lum * 0.99, lum * 1.02])
        nrm = gnat._sobel_height_to_normal(pore, 1.4)
        orm_512 = np.dstack([
            np.ones((512, 512), dtype=np.float32),
            np.full((512, 512), 0.58, dtype=np.float32),
            np.zeros((512, 512), dtype=np.float32),
        ])

    return (
        _encode_jpeg_rgb(alb, 80),
        _encode_jpeg_rgb(orm_512, 82, subsampling=0),
        _encode_jpeg_rgb(np.clip(nrm * 0.5 + 0.5, 0.0, 1.0), 76),
    )


def build_korona_skin_masks_for_body(
    body_id: str,
    detail_tiles: Dict[str, Tuple[Tuple[bytes, str], Tuple[bytes, str], Tuple[bytes, str]]],
) -> List[Dict[str, Any]]:
    """Build `skin_kor_toad_parotoid_mottle` and `skin_kor_hoar_cryo_veins` (`1024x1024` `skin_detail` mods) for `body_id`."""
    base_glb = GODOT_CHAR_DIR / "pieces" / body_id / "base.glb"
    base_morph = CORE_CHAR_DIR / "pieces" / body_id / "base.morph.bin"
    kit_doc = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
    skel_doc = json.loads((GODOT_CHAR_DIR / body_id / "skeleton.json").read_text(encoding="utf-8"))

    body = mods.Body(str(base_glb))
    H_pos = body.P("Head")
    hj = body.jidx["Head"]

    n_targets = len(kit_doc["morph"]["targets"])
    ents_base = mm.unpack_morphs(base_morph.read_bytes())
    d_base = mm.dense_morphs(next(e for e in ents_base if "Human.body" in e[0]), n_targets)
    d_joint, _ = _joint_delta_fn_from_kit(kit_doc, skel_doc)
    s_hips = d_joint("Hips")[:, 1] / max(float(body.P("Hips")[1]), 0.1)

    configs = [
        (
            "skin_kor_toad_parotoid_mottle",
            "Korona Tepui-Toad Wet Parotoid & Poison-Dart Mottling",
            "toad",
            "Skin.kor_toad_detail",
            "Skin.kor_toad_mask",
            mods.skin_repeat(body, AM.TILE),
            {
                "skin2": "#121410",
                "skin3": "#d8c890",
                "kind": "marble",
                "amount": 0.48,
                "eye_color": "#d6a22a",
                "palette": {
                    "skin": ["#2e4a1c", "#3e5a22", "#4a6a2e", "#5f8a36", "#7a9a3a", "#9a7448"],
                    "skin2": ["#121410", "#1e2a12", "#2e4a1c", "#3a2a1c", "#5a2618"],
                    "skin3": ["#c8b88a", "#d8c890", "#e2dab0", "#b8c890"],
                },
            },
        ),
        (
            "skin_kor_hoar_cryo_veins",
            "Hoar-Table (+3,825 m) Frost-Adapted Pale-Slate & Lichen-Violet Cryo-Veins",
            "hoar",
            "Skin.kor_hoar_detail",
            "Skin.kor_hoar_mask",
            0.0,  # `repeat == 0.0` preserves 100% of MakeHuman `base.glb` facial/hand texture under `mask_tex`!
            {
                "skin2": "#584275",
                "skin3": "#b6bfd1",
                "kind": "net",
                "amount": 0.46,
                "palette": {
                    "skin": ["#cad1de", "#bcc5d6", "#aeb8cb", "#d6dce6"],
                    "skin2": ["#4c3868", "#584275", "#654e84", "#403059"],
                    "skin3": ["#a4afc4", "#b6bfd1", "#c2b8d4"],
                },
            },
        ),
    ]

    out_items: List[Dict[str, Any]] = []
    for skin_id, label, mode, det_mat_nm, mask_mat_nm, rep_val, pat_dict in configs:
        rec = mods.Recipe()
        det_m = mods._Smooth(rec)
        msk_m = mods._Smooth(rec)
        # Zero-area carrier triangles at `Head` (`UV2` included so `is_outfit_glb` stays false in `kchar_figure.gd`)
        for uv_pt in ((0.0, 0.0), (1.0, 0.0), (0.0, 1.0)):
            det_m.v(H_pos, uv_pt, [(hj, 1.0)], RP.RIGID)
            msk_m.v(H_pos, uv_pt, [(hj, 1.0)], RP.RIGID)
        det_m.T = [[0, 1, 2]]
        msk_m.T = [[0, 1, 2]]

        alb_jpg, orm_jpg, nrm_jpg = detail_tiles[mode]
        mask_png = _bake_makehuman_uv_skin_mask_1k(body, mode, px=1024)

        p_det = det_m.prim({"name": det_mat_nm}, alb_jpg)
        p_det.update({"mr": orm_jpg, "normal": nrm_jpg, "UV2": np.zeros((3, 2), dtype=np.float32)})

        p_msk = msk_m.prim({"name": mask_mat_nm}, mask_png)
        p_msk.update({"mr": orm_jpg, "normal": nrm_jpg, "UV2": np.zeros((3, 2), dtype=np.float32)})

        out_glb = GODOT_CHAR_DIR / "pieces" / body_id / f"{skin_id}.glb"
        out_gsh = GODOT_CHAR_DIR / "pieces" / body_id / f"{skin_id}.gshapes.bin"
        mods.write_piece(body, str(out_glb), skin_id, [p_det, p_msk])

        D_sk = rec.deltas(d_base, d_joint, s_hips)
        out_gsh.write_bytes(mm.godot_shapes(str(out_glb), lambda _n, _sid=skin_id: _sid, {"d_" + skin_id: D_sk}))
        _finalize_mod_glb_with_tangents_and_orm(out_glb)

        out_items.append({
            "id": skin_id,
            "name": label,
            "slot": "mods",
            "role": "mod",
            "glb": f"pieces/{body_id}/{skin_id}.glb",
            "group": "skin_detail",
            "kind": "genetic",
            "skin_detail": {"material": det_mat_nm, "repeat": rep_val, "mask": mask_mat_nm},
            "pattern": pat_dict,
            "made_by": "godot_native_v2",
            "godot_native": True,
        })

    return out_items


# ===========================================================================================================
# 4. TEN SCULPTED 1K PBR HAND PROPS, WEAPONS & SNOUT-SAFE EDIBLE (`godot/data/characters/pieces/props/*.glb`)
# ===========================================================================================================

def _prop_swept_tube(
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


def export_1k_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    bite_stages: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Optional[Tuple[float, float, float]]]]] = None,
    extra_empty_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
    forbid_metal: bool = False,
) -> Dict[str, Any]:
    """Export a 1024x1024 JPEG Q95 Albedo/Normal + 512x512 4:4:4 ORM prop `.glb` with optional
    3-node Verlet `Tassel_0 -> Tassel_0_tip`, progressive `Bite_0..2` child meshes, and `Bite_Pos` marker."""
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
        col_lin = np.asarray(gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"], dtype=np.float32)
        met = 0.0 if forbid_metal else float(sm.get("metallic", 0.0))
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
                mix_a = float(sm.get("pat_mix", 0.58))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
        if sm.get("ham_contour", False):
            v_b = (np.arange(sh, dtype=np.float32)[:, None] + 0.5) / sh
            u_b = (np.arange(W, dtype=np.float32)[None, :] + 0.5) / W
            hm = render_ham_six_tone_contour_mask(u_b, v_b, syllables=6)
            ink = np.asarray(gnat.srgb_hex_to_lin(sm.get("ham_color", "#1d1815")), dtype=np.float32)[None, None, :]
            alb_s = alb_s * (1.0 - 0.78 * hm[..., None]) + ink * (0.78 * hm[..., None])
            nrm_s = gnat._blend_rnm(nrm_s, gnat._sobel_height_to_normal(1.0 - hm, 2.6), 0.70)
            ao_s = np.clip(ao_s * (1.0 - 0.22 * hm), 0.35, 1.0)

        alb[y0:y1] = alb_s
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.4))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    if forbid_metal:
        met_512[:] = 0.0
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
    ch_ids: List[int] = []
    gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]

    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        ch_ids.append(1)
        gltf_nodes.append({
            "name": "Tassel_0",
            "mesh": 1,
            "translation": [round(float(x), 4) for x in sock_xyz],
            "children": [2],
            "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)},
        })
        gltf_nodes.append({
            "name": "Tassel_0_tip",
            "mesh": 2,
            "translation": [0.0, 0.0, round(float(l1_v), 4)],
        })

    if bite_stages is not None:
        for st_idx, (st_name, st_mesh, st_tr) in enumerate(bite_stages):
            m_i = len(gltf_meshes)
            gltf_meshes.append(_emit_mesh_obj(st_mesh, f"{st_name}_mesh"))
            nd_i = len(gltf_nodes)
            ch_ids.append(nd_i)
            nd_obj: Dict[str, Any] = {"name": st_name, "mesh": m_i, "extras": {"stage": st_idx, "edible": "food"}}
            if st_tr is not None:
                nd_obj["translation"] = [round(float(x), 4) for x in st_tr]
            gltf_nodes.append(nd_obj)

    if extra_empty_nodes is not None:
        for nd_nm, nd_tr, nd_ex in extra_empty_nodes:
            nd_i = len(gltf_nodes)
            ch_ids.append(nd_i)
            gltf_nodes.append({
                "name": nd_nm,
                "translation": [round(float(x), 4) for x in nd_tr],
                "extras": dict(nd_ex),
            })

    if ch_ids:
        gltf_nodes[0]["children"] = ch_ids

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
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(alb_buf, "JPEG", quality=93, subsampling=1, optimize=True)
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "alb")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(orm_buf, "JPEG", quality=93, subsampling=0, optimize=True)
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(nrm_buf, "JPEG", quality=92, subsampling=1, optimize=True)
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "nrm")

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 0.0 if forbid_metal else 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.90},
    }
    if em_full is not None and em_max > 1e-4:
        em_srgb = np.power(np.clip(em_full / em_max, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "JPEG", quality=93)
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
        "asset": {"version": "2.0", "generator": "Krator Korona-Silkhead 1K Prop Compiler v2"},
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


def build_all_10_props() -> List[Dict[str, Any]]:
    """Build all 10 Korona (`kor_*`, `0.00` metal) & Silkhead (`sh_*`, `0.00` iron) 1K PBR props."""
    props: List[Dict[str, Any]] = []

    # 1. `kor_obsidian_macuahuitl_club` (`R`, `mace`, `0.00` metal + 3-node Verlet wildsilk lanyard!)
    m1 = gnat.NativePropMesh()
    m1.add_lathe(
        [(-0.14, 0.022), (-0.11, 0.015), (0.09, 0.016), (0.14, 0.024)],
        n_seg=14,
        mat_slot=0,
    )
    # Flattened carved `cointree` paddle body (`y = 0.14 .. 0.75 m`)
    m1.add_lathe(
        [(0.13, 0.014, 0.028), (0.24, 0.015, 0.045), (0.58, 0.015, 0.052), (0.73, 0.012, 0.040), (0.78, 0.005, 0.018)],
        n_seg=16,
        mat_slot=1,
    )
    # Wild-silk binding collars
    for yb in (-0.08, 0.08, 0.16, 0.71):
        m1.add_lathe([(yb - 0.014, 0.019, 0.032 if yb > 0.1 else 0.019), (yb + 0.014, 0.019, 0.032 if yb > 0.1 else 0.019)], n_seg=14, mat_slot=2)
    # 2 x 6 razor-flaked volcanic obsidian-dome prismatic blades along `+Z` and `-Z` edges!
    for sgn_z in (1.0, -1.0):
        for bi in range(6):
            y0_b = 0.20 + bi * 0.084
            m1.add_blade(
                [
                    (y0_b, sgn_z * 0.052, 0.036, 0.0055),
                    (y0_b + 0.036, sgn_z * 0.062, 0.044, 0.0042),
                    (y0_b + 0.072, sgn_z * 0.052, 0.036, 0.0055),
                ],
                mat_slot=3,
            )
    mt1_a, mt1_b = gnat.NativePropMesh(), gnat.NativePropMesh()
    _prop_swept_tube(mt1_a, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.11)], [(0.006, 0.006), (0.005, 0.005)], mat_slot=2, n_seg=8)
    _prop_swept_tube(mt1_b, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.14)], [(0.008, 0.008), (0.014, 0.004)], mat_slot=2, n_seg=8)
    props.append(export_1k_prop_glb(
        "kor_obsidian_macuahuitl_club",
        m1,
        [
            {"color": "#473428", "roughness": 0.68},
            {"color": "#5d4433", "roughness": 0.62, "pattern": "korona/hum-carving", "pat_mix": 0.48, "ham_contour": True},
            {"color": "#d8b258", "roughness": 0.36},
            {"color": "#14181f", "roughness": 0.13},  # glossy volcanic obsidian-dome glass (`0.00` metal!)
        ],
        {
            "label": "Korona Cointree & Obsidian-Dome Prismatic Macuahuitl War-Club",
            "hand": "R",
            "kind": "mace",
            "grip": "fist",
            "blade": [0.18, 0.78],
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        tassel_spec=((0.0, -0.14, 0.0), 0.11, 0.14, mt1_a, mt1_b),
        forbid_metal=True,
    ))

    # 2. `kor_numbthorn_blowpipe` (`R`, `spear`, `wide`, `1.38 m`, `0.00` metal)
    m2 = gnat.NativePropMesh()
    m2.add_lathe(
        [
            (-0.22, 0.022),  # carved bone mouthpiece flare
            (-0.18, 0.015),
            (0.00, 0.016),
            (0.55, 0.014),
            (1.12, 0.012),
            (1.16, 0.015),   # muzzle sighting ring
        ],
        n_seg=14,
        mat_slot=0,
    )
    # Spiral liana & wildsilk reinforcement bindings + bone mouthpiece
    m2.add_lathe([(-0.225, 0.023), (-0.175, 0.017)], n_seg=14, mat_slot=3)
    for yb in (-0.06, 0.10, 0.28, 0.48, 0.72, 0.96, 1.13):
        m2.add_lathe([(yb - 0.016, 0.0175), (yb + 0.016, 0.0175)], n_seg=12, mat_slot=1)
    # Lashed `numbthorn` orange/magenta venom gourd reservoir & 3 spare feathered darts along side
    m2.add_lathe(
        [(0.14, 0.004), (0.16, 0.024), (0.20, 0.028), (0.23, 0.012), (0.25, 0.016), (0.27, 0.006)],
        n_seg=12,
        offset=(0.0, 0.0, 0.032),
        mat_slot=2,
    )
    for di, ang_d in enumerate((-0.45, 0.0, 0.45)):
        ox = math.sin(ang_d) * 0.020
        oz = -0.022 * math.cos(ang_d)
        m2.add_lathe([(0.32, 0.007), (0.36, 0.0025), (0.54, 0.002), (0.58, 0.0005)], n_seg=8, offset=(ox, 0.0, oz), mat_slot=3)
    props.append(export_1k_prop_glb(
        "kor_numbthorn_blowpipe",
        m2,
        [
            {"color": "#5e4635", "roughness": 0.56, "pattern": "korona/hum-contour-pitcher", "pat_mix": 0.40},
            {"color": "#d8b258", "roughness": 0.38},
            {"color": "#d95b26", "roughness": 0.28},
            {"color": "#ddd3bc", "roughness": 0.42},
        ],
        {
            "label": "Korona Lacefan-Stem & Numbthorn-Venom Gourd Tepui Blowpipe",
            "hand": "R",
            "kind": "spear",
            "grip": "wide",
            "support": [0.0, 0.22, 0.0, 0.0, 0.42, 0.0],
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=True,
    ))

    # 3. `kor_pitcher_chitin_shield` (`L`, `shield`, `low_turn: 90`, `0.00` metal, front `+X`, top `-Y` thumb-side!)
    m3 = gnat.NativePropMesh()
    m3.add_shield_dish(radius_y=0.34, radius_z=0.25, dome_x=0.062, thick=0.012, n_rings=8, n_seg=28, center=(0.048, 0.0, 0.0), mat_front=0, mat_rim=1)
    # Ribbed crimson carnivore-pitcher peristome rim + central volcanic obsidian boss on `+X` front
    for k_r in range(20):
        ang = 2.0 * math.pi * k_r / 20.0
        py = math.cos(ang) * 0.325
        pz = math.sin(ang) * 0.238
        m3.add_box((0.052, py, pz), (0.011, 0.016, 0.014), mat_slot=1, bevel=0.003)
    m3.add_lathe([(0.0, 0.072), (0.026, 0.048), (0.042, 0.008)], n_seg=16, offset=(0.098, 0.0, 0.0), mat_slot=2)
    # Note: revolve around Y needs `+X` boss -> build dome boss via box/shield rings on `+X`
    m3 = gnat.NativePropMesh()
    m3.add_shield_dish(radius_y=0.34, radius_z=0.25, dome_x=0.064, thick=0.012, n_rings=8, n_seg=28, center=(0.048, 0.0, 0.0), mat_front=0, mat_rim=1)
    m3.add_shield_dish(radius_y=0.095, radius_z=0.075, dome_x=0.032, thick=0.008, n_rings=5, n_seg=18, center=(0.112, 0.0, 0.0), mat_front=2, mat_rim=2)
    for k_r in range(20):
        ang = 2.0 * math.pi * k_r / 20.0
        m3.add_box((0.050, math.cos(ang) * 0.33, math.sin(ang) * 0.242), (0.012, 0.016, 0.014), mat_slot=1, bevel=0.003)
    # Rear `cointree` & wildsilk grip bar at `[0, 0, 0]` & forearm enarme strap on `-X` side of dish (`x = 0.0 .. 0.042`)
    _prop_swept_tube(m3, [(0.038, -0.085, 0.0), (0.002, -0.055, 0.0), (0.002, 0.055, 0.0), (0.038, 0.085, 0.0)], [(0.012, 0.012)] * 4, mat_slot=3, n_seg=10)
    _prop_swept_tube(m3, [(0.040, 0.14, -0.055), (0.008, 0.14, 0.0), (0.040, 0.14, 0.055)], [(0.010, 0.014)] * 3, mat_slot=3, n_seg=10)
    props.append(export_1k_prop_glb(
        "kor_pitcher_chitin_shield",
        m3,
        [
            {"color": "#3d6e2e", "roughness": 0.22, "pattern": "korona/hum-contour-pitcher", "pat_mix": 0.55},
            {"color": "#7d1920", "roughness": 0.20, "relief": "salamander_scute"},
            {"color": "#151920", "roughness": 0.14},
            {"color": "#d8b258", "roughness": 0.42},
        ],
        {
            "label": "Hell-Trench Waxed Man-Eater Pitcher Chitin & Obsidian Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
            "grip": "fist",
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=True,
    ))

    # 4. `kor_toad_barbed_guide_gaff` (`R`, `spear`, `1.72 m`, `0.00` metal)
    m4 = gnat.NativePropMesh()
    m4.add_lathe(
        [(-0.42, 0.008), (-0.38, 0.016), (0.0, 0.017), (0.85, 0.016), (0.94, 0.023), (1.02, 0.014)],
        n_seg=14,
        mat_slot=0,
    )
    # Carved bone spear-point + recurved barbed gaff hook curving toward `+Z` + glowing `lacefan` bog-probe orb!
    m4.add_blade([(1.00, 0.0, 0.032, 0.008), (1.16, 0.004, 0.026, 0.006), (1.30, 0.0, 0.004, 0.002)], mat_slot=1)
    _prop_swept_tube(
        m4,
        [(0.98, 0.98, 0.0) if False else (0.0, 0.98, 0.012), (0.0, 1.07, 0.068), (0.0, 1.02, 0.112), (0.0, 0.93, 0.092)],
        [(0.011, 0.011), (0.009, 0.009), (0.007, 0.007), (0.002, 0.002)],
        mat_slot=2,
        n_seg=10,
    )
    m4.add_lathe([(0.88, 0.006), (0.91, 0.028), (0.94, 0.028), (0.97, 0.006)], n_seg=14, mat_slot=3)
    props.append(export_1k_prop_glb(
        "kor_toad_barbed_guide_gaff",
        m4,
        [
            {"color": "#55442f", "roughness": 0.60, "pattern": "reedlake/reed-lattice", "pat_mix": 0.35},
            {"color": "#ddd3bc", "roughness": 0.38},
            {"color": "#171b22", "roughness": 0.16},
            {"color": "#ffa854", "roughness": 0.18, "emissive": "#ff9838", "emissive_energy": 2.4},
        ],
        {
            "label": "Toad-Guide Barbed Obsidian Bog-Probe & Silk-Span Gaff",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "blade": [0.88, 1.30],
            "support": [0.0, -0.26, 0.0, 0.0, 0.34, 0.0],
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes (Toad-Men)",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=True,
    ))

    # 5. `kor_hum_six_tone_flute` (`R`, `tool`, `wide`, `upright: [0,1,0]`, `0.00` metal)
    m5 = gnat.NativePropMesh()
    # Twin-bore resonant carved bone & reed 6-tone Hām whistle-flute
    for ox in (-0.012, 0.012):
        m5.add_lathe(
            [(-0.16, 0.013), (-0.14, 0.011), (0.36, 0.0115), (0.40, 0.015), (0.42, 0.009)],
            n_seg=12,
            offset=(ox, 0.0, 0.0),
            mat_slot=0,
        )
    # 6 tone-register finger rings + wildsilk bindings + crimson rainbowfan plume finial
    for k_t in range(6):
        yh = -0.06 + k_t * 0.062
        m5.add_box((0.0, yh, 0.012), (0.025, 0.006, 0.006), mat_slot=1, bevel=0.002)
    m5.add_lathe([(-0.23, 0.003), (-0.19, 0.022), (-0.16, 0.014)], n_seg=12, mat_slot=2)
    props.append(export_1k_prop_glb(
        "kor_hum_six_tone_flute",
        m5,
        [
            {"color": "#e0d6be", "roughness": 0.36, "pattern": "korona/hum-carving", "pat_mix": 0.45, "ham_contour": True},
            {"color": "#181b20", "roughness": 0.22},
            {"color": "#c62b28", "roughness": 0.54},
        ],
        {
            "label": "Carved Bone & Reed Twin-Chamber 6-Tone Hām Chasm Flute",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=True,
    ))

    # 6. `kor_carnivore_milking_tongs` (`R`, `tool`, `fist`, `0.80 m`, `0.00` metal)
    m6 = gnat.NativePropMesh()
    for sgn_z in (-1.0, 1.0):
        _prop_swept_tube(
            m6,
            [
                (0.0, -0.12, sgn_z * 0.022),
                (0.0, 0.04, sgn_z * 0.014),
                (0.0, 0.20, 0.0),
                (0.0, 0.46, -sgn_z * 0.036),
                (0.0, 0.64, -sgn_z * 0.042),
                (0.0, 0.68, -sgn_z * 0.012),
            ],
            [(0.009, 0.011), (0.010, 0.012), (0.012, 0.013), (0.009, 0.012), (0.008, 0.014), (0.005, 0.008)],
            mat_slot=0 if sgn_z < 0 else 1,
            n_seg=10,
        )
    # Bone pivot pin + lashed `numbthorn` milking gourd under pivot
    m6.add_box((0.0, 0.20, 0.0), (0.020, 0.018, 0.018), mat_slot=2, bevel=0.004)
    m6.add_lathe([(0.10, 0.005), (0.12, 0.024), (0.16, 0.026), (0.185, 0.010)], n_seg=12, offset=(0.026, 0.0, 0.0), mat_slot=3)
    props.append(export_1k_prop_glb(
        "kor_carnivore_milking_tongs",
        m6,
        [
            {"color": "#4f3a29", "roughness": 0.58},
            {"color": "#3d6b2e", "roughness": 0.24, "relief": "salamander_scute"},
            {"color": "#ddd3bc", "roughness": 0.40},
            {"color": "#d95b26", "roughness": 0.30},
        ],
        {
            "label": "Korona Chitin-Jawed Numbthorn & Pitcher Venom-Milking Tongs",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "blade": [0.22, 0.68],
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=True,
    ))

    # 7. `kor_lacefan_glow_globe` (`L`, `tool`, `hang: [0, 0, 1]`, emissive bioluminescent globe, `0.00` metal!)
    m7 = gnat.NativePropMesh()
    # Bail loop at `[0, 0, 0]` hanging down `+Z` (`0.0 .. 0.27 m`)
    _prop_swept_tube(m7, [(0.0, -0.025, 0.0), (0.0, 0.0, 0.055)], [(0.006, 0.006), (0.006, 0.006)], mat_slot=0, n_seg=8)
    _prop_swept_tube(m7, [(0.0, 0.025, 0.0), (0.0, 0.0, 0.055)], [(0.006, 0.006), (0.006, 0.006)], mat_slot=0, n_seg=8)
    # Top & bottom liana/bone caps along `+Z`
    m7.add_box((0.0, 0.0, 0.065), (0.048, 0.048, 0.012), mat_slot=0, bevel=0.004)
    m7.add_box((0.0, 0.0, 0.255), (0.042, 0.042, 0.012), mat_slot=0, bevel=0.004)
    # Glowing bioluminescent `lacefan` fungus core sphere (`z = 0.08 .. 0.24 m`)
    _prop_swept_tube(
        m7,
        [(0.0, 0.0, 0.082), (0.0, 0.0, 0.125), (0.0, 0.0, 0.160), (0.0, 0.0, 0.195), (0.0, 0.0, 0.238)],
        [(0.022, 0.022), (0.058, 0.058), (0.068, 0.068), (0.058, 0.058), (0.020, 0.020)],
        mat_slot=2,
        n_seg=18,
    )
    # 6 arched woven liana-and-wildsilk meridian ribs around the glowing globe
    for ri in range(6):
        ang = 2.0 * math.pi * ri / 6.0
        ca, sa = math.cos(ang), math.sin(ang)
        _prop_swept_tube(
            m7,
            [
                (ca * 0.038, sa * 0.038, 0.068),
                (ca * 0.078, sa * 0.078, 0.125),
                (ca * 0.084, sa * 0.084, 0.160),
                (ca * 0.076, sa * 0.076, 0.198),
                (ca * 0.034, sa * 0.034, 0.252),
            ],
            [(0.0055, 0.0055)] * 5,
            mat_slot=1,
            n_seg=8,
        )
    props.append(export_1k_prop_glb(
        "kor_lacefan_glow_globe",
        m7,
        [
            {"color": "#553e2b", "roughness": 0.62},
            {"color": "#d8b258", "roughness": 0.38},
            {"color": "#ffb266", "roughness": 0.16, "emissive": "#ff9c42", "emissive_energy": 3.4},
        ],
        {
            "label": "Korona Woven Liana & Bioluminescent Lacefan Glow-Globe",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "hang": [0.0, 0.0, 1.0],
            "hang_clear": [0.084, 0.060, 0.275],
            "lit": True,
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=True,
    ))

    # 8. `kor_roasted_stormpod_cone` (`L`, snout-safe `EAT` w/ `Bite_Pos` `[0.038, 0.259, 0.015]` & `Bite_0..2`, `0.00` metal!)
    m8_base = gnat.NativePropMesh()
    # Long spiral-wrapped `stormpod` & `rainbowfan` leaf husk cone (`y = -0.06 .. +0.20 m` so top seeds sit `+0.27 m` clear of hand!)
    m8_base.add_lathe(
        [(-0.065, 0.008), (-0.02, 0.018), (0.06, 0.028), (0.14, 0.040), (0.205, 0.050), (0.212, 0.046)],
        n_seg=16,
        mat_slot=0,
    )
    m8_base.add_lathe([(0.02, 0.025), (0.045, 0.028)], n_seg=14, mat_slot=1)

    bite_meshes: List[Tuple[str, gnat.NativePropMesh, Optional[Tuple[float, float, float]]]] = []
    # `Bite_0` (top crown `y = 0.23..0.285`, eaten first!), `Bite_1` (`y = 0.18..0.235`), `Bite_2` (`y = 0.13..0.185`)
    for b_idx, (y_lo_b, y_hi_b, r_b) in enumerate([(0.232, 0.286, 0.038), (0.182, 0.236, 0.042), (0.132, 0.186, 0.036)]):
        mb = gnat.NativePropMesh()
        mb.add_lathe(
            [(y_lo_b, r_b * 0.72), (0.5 * (y_lo_b + y_hi_b), r_b), (y_hi_b, r_b * 0.32)],
            n_seg=14,
            offset=(0.0, 0.0, 0.015),
            mat_slot=2,
        )
        for si_seed in range(4):
            ang_s = 2.0 * math.pi * si_seed / 4.0 + b_idx * 0.6
            mb.add_box(
                (math.cos(ang_s) * r_b * 0.55, 0.5 * (y_lo_b + y_hi_b) + 0.01, 0.015 + math.sin(ang_s) * r_b * 0.55),
                (0.012, 0.015, 0.012),
                mat_slot=3,
                bevel=0.004,
            )
        bite_meshes.append((f"Bite_{b_idx}", mb, None))

    props.append(export_1k_prop_glb(
        "kor_roasted_stormpod_cone",
        m8_base,
        [
            {"color": "#4f7a2d", "roughness": 0.58},
            {"color": "#c62b28", "roughness": 0.50},
            {"color": "#b87830", "roughness": 0.44},
            {"color": "#e3c278", "roughness": 0.38},
        ],
        {
            "label": "Snout-Safe Rainbowfan-Wrapped Cone of Roasted Stormpod Seeds",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.038, 0.259, 0.015],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "korona_tribes",
            "culture_label": "Korona Tepui Tribes",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        bite_stages=bite_meshes,
        extra_empty_nodes=[("Bite_Pos", (0.038, 0.259, 0.015), {"snout_safe": True, "clears": ["mod_head_frog", "mod_head_beaked"]})],
        forbid_metal=True,
    ))

    # 9. `sh_silk_guild_smudge_pot` (`L`, `tool`, `hang: [0, 0, 1]`, cast tin-bronze & soapstone smoker, `0.00` iron!)
    m9 = gnat.NativePropMesh()
    for ci_ch in range(3):
        ang = 2.0 * math.pi * ci_ch / 3.0
        _prop_swept_tube(
            m9,
            [(0.0, 0.0, 0.0), (math.cos(ang) * 0.052, math.sin(ang) * 0.052, 0.135)],
            [(0.0045, 0.0045), (0.0045, 0.0045)],
            mat_slot=0,
            n_seg=8,
        )
    # Cast tin-bronze smudge pot body & pierced chimney dome along `+Z` (`z = 0.11 .. 0.29 m`)
    _prop_swept_tube(
        m9,
        [(0.0, 0.0, 0.105), (0.0, 0.0, 0.135), (0.0, 0.0, 0.190), (0.0, 0.0, 0.245), (0.0, 0.0, 0.285)],
        [(0.028, 0.028), (0.068, 0.068), (0.076, 0.076), (0.058, 0.058), (0.024, 0.024)],
        mat_slot=0,
        n_seg=18,
    )
    # Carved soapstone heat-band + glowing smudge-herb ember vents!
    _prop_swept_tube(m9, [(0.0, 0.0, 0.165), (0.0, 0.0, 0.215)], [(0.078, 0.078), (0.074, 0.074)], mat_slot=1, n_seg=18, cap_ends=False)
    for vi in range(6):
        ang = 2.0 * math.pi * vi / 6.0
        m9.add_box((math.cos(ang) * 0.064, math.sin(ang) * 0.064, 0.145), (0.012, 0.012, 0.010), mat_slot=2, bevel=0.003)
    props.append(export_1k_prop_glb(
        "sh_silk_guild_smudge_pot",
        m9,
        [
            {"color": "#b38640", "metallic": 0.90, "roughness": 0.30},  # non-ferrous tin-bronze
            {"color": "#6c736b", "metallic": 0.00, "roughness": 0.65, "pattern": "korona/hum-carving", "pat_mix": 0.42},
            {"color": "#ff8533", "metallic": 0.00, "roughness": 0.18, "emissive": "#ff6a1a", "emissive_energy": 2.8},
        ],
        {
            "label": "Silkhead Guild Cast Tin-Bronze & Soapstone Spider-Calming Smudge Pot",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "hang": [0.0, 0.0, 1.0],
            "hang_clear": [0.082, 0.060, 0.290],
            "lit": True,
            "people": "silkhead",
            "culture_label": "Silkhead Guild Entrepôt",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=False,
    ))

    # 10. `sh_lodestone_assay_compass` (`L`, `tool`, `flat`, `upright: [1, 0, 0]` — STRICTLY `0.00` FERROUS IRON!)
    m10 = gnat.NativePropMesh()
    # Octagonal carved green nephrite-jade luopan/assay base (`x = +0.012 .. +0.040 m` out of open flat palm!)
    _prop_swept_tube(
        m10,
        [(0.010, 0.0, 0.0), (0.036, 0.0, 0.0)],
        [(0.088, 0.088), (0.092, 0.092)],
        mat_slot=0,
        n_seg=8,
    )
    # Non-ferrous cast tin-bronze 2-axis gimbal ring + white porcelain bowl
    _prop_swept_tube(m10, [(0.034, 0.0, 0.0), (0.048, 0.0, 0.0)], [(0.064, 0.064), (0.066, 0.066)], mat_slot=1, n_seg=20)
    _prop_swept_tube(m10, [(0.026, 0.0, 0.0), (0.044, 0.0, 0.0)], [(0.054, 0.054), (0.054, 0.054)], mat_slot=2, n_seg=18)
    # Natural dark lodestone (magnetite stone, `0.00` refined iron!) spoon/pointer balanced on porcelain pivot
    m10.add_box((0.050, 0.0, 0.0), (0.006, 0.048, 0.011), mat_slot=3, bevel=0.003)
    m10.add_box((0.052, 0.038, 0.0), (0.007, 0.012, 0.016), mat_slot=3, bevel=0.003)
    props.append(export_1k_prop_glb(
        "sh_lodestone_assay_compass",
        m10,
        [
            {"color": "#2b7d58", "metallic": 0.00, "roughness": 0.22, "pattern": "marr/compass-wave-trim", "pat_mix": 0.35, "ham_contour": True},
            {"color": "#b58942", "metallic": 0.90, "roughness": 0.26},  # non-ferrous tin-bronze gimbal (`0.00` iron!)
            {"color": "#eef1f5", "metallic": 0.00, "roughness": 0.16},  # glazed porcelain dial
            {"color": "#262030", "metallic": 0.00, "roughness": 0.34},  # raw natural lodestone crystal
        ],
        {
            "label": "Hām-Tsek Zero-Iron Nephrite, Porcelain & Tin-Bronze Lodestone Assay Compass",
            "hand": "L",
            "kind": "tool",
            "grip": "flat",
            "upright": [1, 0, 0],
            "people": "silkhead",
            "culture_label": "Silkhead Guild Entrepôt",
            "subset": "Korona & Silkhead Cluster 3C Props",
        },
        forbid_metal=False,
    ))

    return props


# ===========================================================================================================
# 5. SHARED LAYER-AUDIT, THERIAN (`mod_head_frog` / `mod_head_beaked`), DIGITIGRADE & NON-FERROUS HELPERS
# ===========================================================================================================

_BEAST_HEAD_BVH_CACHE: Dict[Tuple[str, str], FastBVH] = {}


def _flat_parts(items: Sequence[Any]) -> List[Part]:
    out: List[Part] = []
    for it in items:
        if it is None:
            continue
        if isinstance(it, (list, tuple)):
            out.extend(_flat_parts(it))
        else:
            out.append(it)
    return out


def _get_beast_head_bvh(body_id: str, mod_id: str) -> FastBVH:
    """Build a `FastBVH` for `mod_head_frog.glb` (filtering `|x| < 0.25` to exclude hand webs!) or `mod_head_beaked.glb`."""
    key = (body_id, mod_id)
    if key in _BEAST_HEAD_BVH_CACHE:
        return _BEAST_HEAD_BVH_CACHE[key]
    glb_p = GODOT_CHAR_DIR / "pieces" / body_id / f"{mod_id}.glb"
    j, buf = glbio.read_glb(glb_p.read_bytes())
    pts, tris = [], []
    voff = 0
    for m_obj in j["meshes"]:
        for pr in m_obj["primitives"]:
            if "POSITION" not in pr["attributes"] or "indices" not in pr:
                continue
            mat_nm = j["materials"][pr["material"]].get("name", "") if "material" in pr else ""
            if any(skip in mat_nm.lower() for skip in ("web", "pad", "mask", "mouth", "eye")):
                continue
            P_bl = arms2.from_gl(glbio.accessor(j, buf, pr["attributes"]["POSITION"]).astype(np.float64))
            T_arr = glbio.accessor(j, buf, pr["indices"]).reshape(-1, 3)
            tri_ctr = (P_bl[T_arr[:, 0]] + P_bl[T_arr[:, 1]] + P_bl[T_arr[:, 2]]) / 3.0
            keep = np.abs(tri_ctr[:, 0]) < 0.24
            if keep.any():
                pts.append(P_bl)
                tris.append(T_arr[keep] + voff)
                voff += len(P_bl)
    bvh = FastBVH(np.vstack(pts), np.vstack(tris))
    _BEAST_HEAD_BVH_CACHE[key] = bvh
    return bvh


def _beast_cranial_crown(
    name: str,
    paint: Dict[str, Any],
    mod_id: str,
    f_bot: float = 0.66,
    f_top: float = 0.88,
    ease: float = 0.018,
    flare: float = 0.022,
    rows: int = 7,
    n: int = 40,
    open_front_arc: bool = False,
) -> Part:
    """Sculpted crown/fillet/lotus-brim seated cleanly outside BOTH `base.glb` AND `mod_head_frog` / `mod_head_beaked`."""
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_span = float(np.linalg.norm(b - a))
    beast_bvh = _get_beast_head_bvh(core.BODY_ID, mod_id)

    if open_front_arc:
        # Open-front occipital/temple diadem (`-135° .. +135°` around `+bk` nape) so anterior beak/crest stays 100% clear!
        angs = np.linspace(-0.76 * math.pi, 0.76 * math.pi, n)
        is_closed = False
    else:
        angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
        is_closed = True

    Q = np.zeros((rows, len(angs), 3), dtype=np.float64)
    for ri in range(rows):
        v_r = ri / float(max(rows - 1, 1))
        f_h = f_top - (f_top - f_bot) * v_r
        # Raise anterior rim slightly over frog eye-turrets / raptor brow (`cos(an) < 0` is forward `-bk`)
        for ci, an in enumerate(angs):
            d_dir = bk * math.cos(an) + left * math.sin(an)
            d_dir /= max(float(np.linalg.norm(d_dir)), 1e-9)
            front_lift = 0.10 * max(0.0, -math.cos(an)) if mod_id == "mod_head_frog" else 0.05 * max(0.0, -math.cos(an))
            c_ax = a_mid + up * ((f_h + front_lift) * h_span)
            # Outside-in raycast against BOTH human head (`BVH_T`) and beast head (`beast_bvh`)!
            r_req = 0.095
            for bvh_cand in (core.BVH_T, beast_bvh):
                t_in = first_hit(c_ax + d_dir * 0.32, -d_dir, maxd=0.30, bvh=bvh_cand)
                if t_in is not None:
                    r_hit = 0.32 - float(t_in)
                    if 0.030 < r_hit < 0.240:
                        r_req = max(r_req, r_hit)
            r_out = r_req + float(ease) + float(flare) * (1.0 - v_r)
            Q[ri, ci] = c_ax + d_dir * r_out

    if not is_closed:
        pt = pf.solidify_plate_grid(name, Q, paint, thick=0.0040, rim_lip=0.0016, rigid_joint="Head", no_conform=True)
        pt.paint = dict(paint)
        return pt
    pt = Part(name, Q, True, ["head"] * rows, paint, rigid_joint="Head")
    pt.no_conform = True
    return pt


def _outside_in_veil_visor(
    name: str,
    paint: Dict[str, Any],
    f_top: float = 0.62,
    f_bot: float = -0.06,
    clearance: float = 0.022,
    rows: int = 12,
    cols: int = 24,
) -> Part:
    """Outside-in facial raycast smudge-smoke veil (`garments-and-armor.md §3.3`, avoids oral-cavity trap, clears nose `+22 mm`)."""
    a, b, up, bk, left = head_frame()
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_span = float(np.linalg.norm(b - a))
    angs = np.linspace(0.56 * math.pi, 1.44 * math.pi, cols)  # centered on `-bk` (forward = `pi`)
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    for ri in range(rows):
        v_r = ri / float(max(rows - 1, 1))
        f_h = f_top - (f_top - f_bot) * v_r
        c_ax = a_mid + up * (f_h * h_span)
        drape_flare = 0.016 * (v_r ** 1.4)
        for ci, an in enumerate(angs):
            d_r = bk * math.cos(an) + left * math.sin(an)
            d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.28, bvh=core.BVH_T)
            r_skin = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.195) else 0.108
            Q[ri, ci] = c_ax + d_r * (r_skin + float(clearance) + drape_flare)
    pt = pf.solidify_plate_grid(name, Q, paint, thick=0.0032, rim_lip=0.0012, rigid_joint="Head", no_conform=True)
    pt.paint = dict(paint)
    return pt


def _frog_web_clear_bracers(gid: str, paint_main: Dict[str, Any], paint_trim: Dict[str, Any]) -> List[Part]:
    """Forearm-only bracers (`0.18..0.80` elbow-to-wrist) leaving `mod_head_frog` webbed fingers 100% clear!"""
    out: List[Part] = []
    for s_side in (L, R):
        e_j, h_j = J(s_side + "ForeArm"), J(s_side + "Hand")
        p0 = e_j + (h_j - e_j) * 0.18
        p1 = e_j + (h_j - e_j) * 0.80
        br = limb_tube(
            f"{gid}_bracer_{s_side[0]}",
            None,
            None,
            0.013,
            paint_main,
            n=20,
            rows=7,
            ease_end=0.011,
            path=[p0, p1],
            bvh=core.BVH_A,
            rmax=0.095,
            role="sleeve",
            side=s_side[0],
        )
        cuff = limb_tube(
            f"{gid}_cuff_{s_side[0]}",
            None,
            None,
            0.016,
            paint_trim,
            n=20,
            rows=3,
            ease_end=0.015,
            path=[e_j + (h_j - e_j) * 0.70, e_j + (h_j - e_j) * 0.81],
            bvh=core.BVH_A,
            rmax=0.098,
            role="sleeve",
            side=s_side[0],
        )
        out.extend([br, cuff])
    return out


def _frog_digitigrade_kilt(
    gid: str,
    paint_kilt: Dict[str, Any],
    paint_trim: Dict[str, Any],
    z_bot: Optional[float] = None,
    n_straps: int = 10,
) -> List[Part]:
    """Digitigrade-safe (`legged=False, fits_beast=True, digitigrade=True`) waist-to-mid-thigh split kilt clearing `mod_legs_frog`."""
    zb = float(z_bot) if z_bot is not None else (core.KNEE + 0.08)
    wb = lib.proud_waist_belt(f"{gid}_waist", core.WAIST - 0.032, core.WAIST + 0.022, paint_trim, None)
    sk = pf.forged_pteruges_skirt(
        f"{gid}_kilt",
        paint_kilt,
        paint_trim,
        metal_trim_paint=paint_trim,
        z_bot=zb,
        n_straps=n_straps,
        with_tassets=False,
    )
    for pt in sk:
        pt.paint = dict(paint_kilt)
    return [wb] + list(sk)


def _frog_open_shin_anklets(gid: str, paint_band: Dict[str, Any]) -> List[Part]:
    """High-shin open wraps (`0.22..0.46` knee-to-ankle, `z ~ 0.31..0.41 m` strictly above `hock_y=0.272 m`) — ZERO closed boots!"""
    out: List[Part] = []
    for s_side in (L, R):
        k_j, a_j = J(s_side + "Leg"), J(s_side + "Foot")
        p0 = k_j + (a_j - k_j) * 0.24
        p1 = k_j + (a_j - k_j) * 0.48
        ank = limb_tube(
            f"{gid}_anklet_{s_side[0]}",
            None,
            None,
            0.014,
            paint_band,
            n=20,
            rows=5,
            ease_end=0.013,
            path=[p0, p1],
            bvh=core.BVH_T,
            rmax=0.105,
            side=s_side[0],
        )
        out.append(ank)
    return out


def _ribbon_strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: Optional[str] = None,
    role: str = "band",
    thick: float = 0.0038,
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


def _compile_piece(
    culture: str,
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    fits_beast: bool = False,
    digitigrade: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat_parts(parts)

    # Enforce strict cultural material laws across all sub-parts (including `plate_forge` defaults!)
    for pt in flat_pts:
        pnt = getattr(pt, "paint", None)
        if isinstance(pnt, dict):
            fab = str(pnt.get("fabric") or "").lower()
            if culture == "korona_tribes":
                if any(tok in fab for tok in ("steel", "iron", "metal.", "bronze", "brass", "lorica", "squamata", "mail")):
                    pnt = dict(pnt)
                    pnt["fabric"] = "leather.chitin.carapace"
                    pt.paint = pnt
                cur_pbr = dict(getattr(pt, "pbr", None) or {})
                cur_pbr["metallic"] = 0.0
                cur_pbr["disable_auto_band_metal"] = True
                pt.pbr = cur_pbr
            elif culture == "silkhead":
                if any(tok in fab for tok in ("steel", "iron", "lorica", "mail")):
                    pnt = dict(pnt)
                    pnt["fabric"] = "armor.lamellar.bronze"
                    pt.paint = pnt

        # Prevent `Idle` medial clavicle-dive on `slot == 'torso'`
        if slot == "torso" and getattr(pt, "P", None) is not None and pt.P.ndim == 3:
            if str(getattr(pt, "role", "")) != "collar":
                med = np.abs(pt.P[..., 0]) <= 0.112
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > core.TOP - 0.008), core.TOP - 0.008, pt.P[..., 2])

        # Prevent inside-out normal voting on solidified open plaques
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
        allow_floating=bool(fits_beast and slot == "head"),
    )
    gp_out = GODOT_CHAR_DIR / ent["glb"]
    gnat.compact_and_slim_v2_glb(gp_out, recompress_bloated_jpegs=True, slot=slot)
    # Further slim >60KB 1K JPEGs on multi-panel torso/legs/back garments (+ lock KT7 `metallicFactor=0.0`) so avg stays ~275 KB!
    j_g, buf_g = glbio.read_glb(gp_out.read_bytes())
    bv_map_g = [bytes(buf_g[bv.get("byteOffset", 0): bv.get("byteOffset", 0) + bv["byteLength"]]) for bv in j_g["bufferViews"]]
    changed_g = False
    if culture == "korona_tribes":
        for m_def in j_g.get("materials", []):
            if "pbrMetallicRoughness" in m_def:
                m_def["pbrMetallicRoughness"]["metallicFactor"] = 0.0
                changed_g = True
    for im_g in j_g.get("images", []):
        if im_g.get("mimeType") == "image/jpeg":
            ibv = im_g["bufferView"]
            raw_j = bv_map_g[ibv]
            nm_j = str(im_g.get("name", ""))
            if nm_j.endswith("_normal") and len(raw_j) > 26000:
                im_pil = Image.open(io.BytesIO(raw_j)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.68))
                b_out = io.BytesIO()
                im_pil.save(b_out, "JPEG", quality=66, subsampling=2, optimize=True)
                if len(b_out.getvalue()) < len(raw_j):
                    bv_map_g[ibv] = b_out.getvalue()
                    changed_g = True
            elif nm_j.endswith("_albedo") and len(raw_j) > 36000:
                im_pil = Image.open(io.BytesIO(raw_j)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.58))
                b_out = io.BytesIO()
                im_pil.save(b_out, "JPEG", quality=70, subsampling=2, optimize=True)
                if len(b_out.getvalue()) < len(raw_j):
                    bv_map_g[ibv] = b_out.getvalue()
                    changed_g = True
    if changed_g:
        off_g = 0
        parts_g: List[bytes] = []
        for idx_bv, data_bv in enumerate(bv_map_g):
            pad_g = (-off_g) % 4
            parts_g.append(b"\0" * pad_g)
            off_g += pad_g
            j_g["bufferViews"][idx_bv]["byteOffset"] = off_g
            j_g["bufferViews"][idx_bv]["byteLength"] = len(data_bv)
            parts_g.append(data_bv)
            off_g += len(data_bv)
        bin_g = b"".join(parts_g) + b"\0" * ((-off_g) % 4)
        j_g["buffers"] = [{"byteLength": len(bin_g)}]
        js_b = json.dumps(j_g, separators=(",", ":")).encode()
        js_b += b" " * ((-len(js_b)) % 4)
        gp_out.write_bytes(
            struct.pack("<III", 0x46546C67, 2, 28 + len(js_b) + len(bin_g))
            + struct.pack("<II", len(js_b), 0x4E4F534A) + js_b
            + struct.pack("<II", len(bin_g), 0x004E4942) + bin_g
        )
    if fits_beast:
        ent["fits_beast"] = True
    if digitigrade:
        ent["digitigrade"] = True
    return ent


# ===========================================================================================================
# 6. `korona_tribes` (`KT7` — 8 CROWD TIERS + 2 RECRUITABLE PCs, STRICTLY `0.00` METAL & `0` LETTERS)
# ===========================================================================================================

def build_korona_crowd_part_a(s: str) -> List[Dict[str, Any]]:
    """Build `korona_tribes` tiers 1..5 (`tepui_reagent_gatherer`, `hell_trench_trapper`, `silk_span_rigger`,
    `hoar_table_winter_clan`, `toad_lake_villager`) for sex `s` (`'m'` or `'f'`)."""
    cid = "korona_tribes"
    items: List[Dict[str, Any]] = []

    p_wsilk = P(
        "kor_wildsilk_gold", 0.06,
        bands=[B("bottom", 0.0, 0.22, "kor_ham_tones", "kor_liana_dark", "kor_wildsilk_gold", 0.28)],
        fabric="cloth.silk.spider",
    )
    p_ecru = P("kor_wildsilk_ecru", 0.06, fabric="cloth.silk.slub")
    p_rfan = P(
        "kor_rfan_crimson", 0.06,
        bands=[B("bottom", 0.0, 0.30, "kor_rainbowfan_pleats", "kor_rfan_amber", "kor_rfan_crimson", 0.45)],
        panels=[PN(0.08, 0.92, "kor_hum_carving", "kor_wildsilk_gold", "kor_rfan_crimson", 0.24)],
        fabric="cloth.silk.spider",
    )
    p_teal = P("kor_rfan_teal", 0.06, fabric="cloth.oiled")
    p_liana = P("kor_liana_cord", 0.08, fabric="straw.plaited")
    p_bark = P("kor_cointree_heart", 0.07, fabric="cloth.bark.tapa")
    p_gourd = P("kor_numb_orange", 0.04, fabric="leather.cuir_bouilli")
    p_chitin_g = P(
        "kor_pitcher_green", 0.04,
        bands=[B("bottom", 0.0, 0.26, "kor_pitcher_peristome", "kor_pitcher_blood", "kor_pitcher_green", 0.55)],
        panels=[PN(0.06, 0.94, "kor_hum_pitcher", "kor_pitcher_blood", "kor_pitcher_green", 0.32)],
        fabric="leather.chitin.carapace",
    )
    p_chitin_r = P("kor_pitcher_blood", 0.03, fabric="leather.chitin.carapace")
    p_obs = P("kor_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")
    p_bone = P(
        "kor_hum_bone", 0.04,
        bands=[B("bottom", 0.0, 0.25, "kor_ham_tones", "kor_liana_dark", "kor_hum_bone", 0.32)],
        fabric="armor.osteoderm.scute",
    )
    p_orchil = P(
        "kor_orchil_purple", 0.07,
        bands=[B("bottom", 0.0, 0.24, "kor_ham_tones", "kor_wildsilk_ecru", "kor_orchil_purple", 0.28)],
        fabric="cloth.wool.hoar_orchil",
    )
    p_quilt = P("kor_hoar_slate", 0.06, fabric="cloth.quilted.diamond")
    p_lichen_fur = P("kor_hoar_lichen", 0.11, fabric="fur.wolf")
    p_sedge = P(
        "kor_sedge_reed", 0.08,
        bands=[B("bottom", 0.0, 0.26, "kor_reed_lattice", "kor_sedge_deep", "kor_sedge_reed", 0.36)],
        fabric="straw.reed.plaited",
    )
    p_nacre = P("kor_nacre_shell", 0.03, fabric="shell.nacre")

    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    # --- TIER 1: `tepui_reagent_gatherer` ---
    h1 = [
        conical_hat(f"kor_{s}_gath_cone", p_sedge, f_base=0.62, f_top=1.10, r_base=0.175, r_top=0.012, rows=9, n=36),
        rosette(f"kor_{s}_gath_rfan_pin", a_mid + up * (0.72 * h_sp) + fwd * 0.125 + left * 0.035, fwd, left, 0.024, p_rfan, n=9, thick=0.008, rigid_joint="Head"),
    ]
    items.append(_compile_piece(cid, f"kor_{s}_gatherer_sunhat", "Woven Tepui Mist-Hat & Rainbowfan Rosette", "head", h1, covers_hair=True))

    t1 = torso_tube(f"kor_{s}_gath_tunic", core.TOP - 0.012, core.WAIST - 0.056, ease=0.020, paint=p_wsilk, n=48, rows=18)
    slv1 = lib.tapered_sleeves(f"kor_{s}_gath_slv", p_ecru, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(t1, slv1)
    cape1 = lib.proud_collar_shawl(f"kor_{s}_gath_rfan_cape", 0.122, p_rfan, [t1], drop=0.098, clearance=0.011)
    sash1 = lib.proud_sash_baldric(f"kor_{s}_gath_bandolier", p_liana, [t1], width=0.062)
    belt1 = lib.proud_waist_belt(f"kor_{s}_gath_belt", core.WAIST - 0.026, core.WAIST + 0.034, p_liana, [t1, sash1])
    fy1 = float(belt1.P[:, :, 1].min())
    gourds1: List[Part] = []
    for k_g, gx in enumerate((-0.095, 0.0, 0.095)):
        gd = blob(f"kor_{s}_gath_gourd_{k_g}", np.array([gx, fy1 - 0.012, core.WAIST + 0.015 - 0.020 * k_g]), (0.024, 0.022, 0.036), p_gourd, n=10, rows=5, role="band")
        gd.no_conform = True
        gourds1.append(gd)
    torso1 = _compile_piece(cid, f"kor_{s}_gatherer_tunic", "Wildsilk Tunic, Rainbowfan Rain-Capelet & Numbthorn Gourd Bandolier", "torso", [t1] + slv1 + [cape1, sash1, belt1] + gourds1)
    items.append(torso1)
    items.append(_compile_piece(cid, f"kor_{s}_gatherer_wraps", "Sap-Waxed Liana & Wildsilk Climbing Wraps", "gloves", full_gloves(f"kor_{s}_gatherer_wraps", p_liana, p_wsilk, finger_paint=p_bark, f0=0.40)))
    tr1, bt1 = lib.tucked_trousers_and_boots(f"kor_{s}_gatherer_breeches", f"kor_{s}_gatherer_sandals", p_teal, p_bark, p_liana, paint_cuff=p_wsilk, bag=0.020, boot_top=0.34)
    items.append(_compile_piece(cid, f"kor_{s}_gatherer_breeches", "Tepui-Moss Wildsilk Climbing Breeches", "legs", tr1, legged=True))
    items.append(_compile_piece(cid, f"kor_{s}_gatherer_sandals", "Quartzite-Grip Braided Liana Cliff Buskins", "feet", bt1))
    items.append(_compile_piece(cid, f"kor_{s}_gatherer_basket", "Dorsal Woven Liana Reagent-Drying Pannier", "back", lib.build_quiver_or_case_back(f"kor_{s}_gatherer_basket", torso1, p_liana, p_sedge, p_rfan, fletch_paint=p_wsilk, n_projectiles=3)))

    # --- TIER 2: `hell_trench_trapper` ---
    bowl2 = pf.forged_skull_bowl(f"kor_{s}_trap_casque", p_chitin_g, f_brow=0.63, f_low=-0.08, ease=0.018, medial_comb=0.006)
    bowl2.paint = dict(p_chitin_g)
    keel2_p0, _ = lib.anchor_on_part(bowl2, a_mid + up * 0.28, sink=0.003)
    keel2 = lib.capped_tube(f"kor_{s}_trap_obs_keel", [keel2_p0 - bk * 0.05, keel2_p0 + up * 0.045 + bk * 0.04], 0.014, 0.004, p_obs, n=8, rigid_joint="Head")
    items.append(_compile_piece(cid, f"kor_{s}_trapper_casque", "Waxed Man-Eater Pitcher Chitin & Obsidian Casque", "head", [bowl2, keel2], covers_hair=True))

    cui2, fn_cui2 = pf.forged_cuirass(f"kor_{s}_trap_cui", p_chitin_g, trim_paint=p_chitin_r, style="muscle", ease=0.024)
    slv2 = lib.tapered_sleeves(f"kor_{s}_trap_slv", p_bark, end="wrist", ease=0.016, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(cui2, slv2)
    pld2 = pf.forged_pauldrons(f"kor_{s}_trap_pld", p_chitin_r, trim_paint=p_chitin_g, lames=3, haute_piece=False, ease=0.026)
    belt2 = lib.proud_waist_belt(f"kor_{s}_trap_belt", core.WAIST - 0.028, core.WAIST + 0.036, p_liana, [cui2])
    torso2 = _compile_piece(cid, f"kor_{s}_trapper_cuirass", "Sculpted Carnivorous-Pitcher Chitin Cuirass & Peristome Pauldrons", "torso", [cui2] + slv2 + fn_cui2(cui2) + pld2 + [belt2])
    items.append(torso2)
    items.append(_compile_piece(cid, f"kor_{s}_trapper_vambraces", "Acid-Waxed Pitcher-Chitin Vambraces", "gloves", pf.forged_plate_gauntlets(f"kor_{s}_trapper_vambraces", p_chitin_g, p_chitin_r, finger_paint=p_bark, couter=True, f0=0.38)))
    tr2, bt2 = lib.tucked_trousers_and_boots(f"kor_{s}_trapper_leggings", f"kor_{s}_trapper_greaves", p_bark, p_chitin_g, p_chitin_r, paint_cuff=p_liana, bag=0.016, boot_top=0.40)
    tas2 = pf.forged_pteruges_skirt(f"kor_{s}_trap_tassets", p_chitin_g, p_chitin_r, metal_trim_paint=p_bone, z_bot=core.KNEE + 0.05, n_straps=10, with_tassets=True, tasset_paint=p_chitin_g)
    items.append(_compile_piece(cid, f"kor_{s}_trapper_leggings", "Acid-Waxed Hide Leggings & Pitcher-Chitin Tassets", "legs", tr2 + tas2, legged=True))
    items.append(_compile_piece(cid, f"kor_{s}_trapper_greaves", "Bog-Sealed Chitin Shin-Greaves & Rawhide Boots", "feet", bt2))
    items.append(_compile_piece(cid, f"kor_{s}_trapper_trophy", "Dorsal Coiled Tendril & Obsidian-Dart Quiver", "back", lib.build_quiver_or_case_back(f"kor_{s}_trapper_trophy", torso2, p_bark, p_chitin_g, p_chitin_r, fletch_paint=p_obs, n_projectiles=3)))

    # --- TIER 3: `silk_span_rigger` ---
    h3 = [
        head_rings(f"kor_{s}_rig_band", 0.58, 0.78, 0.022, p_wsilk, n=36, rows=5),
        rosette(f"kor_{s}_rig_bone_toggle", a_mid + up * (0.68 * h_sp) + fwd * 0.120, fwd, left, 0.018, p_bone, n=8, thick=0.009, rigid_joint="Head"),
    ]
    items.append(_compile_piece(cid, f"kor_{s}_rigger_headband", "Golden-Cable Rigger Brow-Wrap & Bone Line-Toggle", "head", h3, covers_hair=False))

    t3 = torso_tube(f"kor_{s}_rig_jerkin", core.TOP - 0.012, core.WAIST - 0.055, ease=0.020, paint=p_ecru, n=48, rows=18)
    slv3 = lib.tapered_sleeves(f"kor_{s}_rig_slv", p_wsilk, end="wrist", ease=0.015, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(t3, slv3)
    sash3_a = lib.proud_sash_baldric(f"kor_{s}_rig_cable_a", p_wsilk, [t3], width=0.066, high=math.pi * 0.44)
    sash3_b = lib.proud_sash_baldric(f"kor_{s}_rig_cable_b", p_liana, [t3, sash3_a], width=0.056, high=-math.pi * 0.44)
    belt3 = lib.proud_waist_belt(f"kor_{s}_rig_belay_belt", core.WAIST - 0.028, core.WAIST + 0.036, p_wsilk, [t3, sash3_a, sash3_b])
    fy3 = float(belt3.P[:, :, 1].min())
    hooks3: List[Part] = []
    for k_h, hx in enumerate((-0.085, 0.0, 0.085)):
        hk = lib.capped_tube(
            f"kor_{s}_belay_hook_{k_h}",
            [np.array([hx, fy3 - 0.008, core.WAIST + 0.018]), np.array([hx, fy3 - 0.026, core.WAIST - 0.025]), np.array([hx, fy3 - 0.006, core.WAIST - 0.048])],
            0.010, 0.006, p_bone, n=8,
        )
        hk.role = "band"
        hk.no_conform = True
        hooks3.append(hk)
    torso3 = _compile_piece(cid, f"kor_{s}_rigger_harness", "Golden-Cable Suspension Harness & Bone-Hooked Belay Belt", "torso", [t3] + slv3 + [sash3_a, sash3_b, belt3] + hooks3)
    items.append(torso3)
    items.append(_compile_piece(cid, f"kor_{s}_rigger_grips", "Cointree-Resin Grip Wildsilk Cable Gauntlets", "gloves", full_gloves(f"kor_{s}_rigger_grips", p_bark, p_wsilk, finger_paint=p_liana, f0=0.38)))
    tr3, bt3 = lib.tucked_trousers_and_boots(f"kor_{s}_rigger_trousers", f"kor_{s}_rigger_boots", p_wsilk, p_liana, p_bark, paint_cuff=p_ecru, bag=0.024, boot_top=0.35)
    items.append(_compile_piece(cid, f"kor_{s}_rigger_trousers", "Double-Knee Golden-Cable Suspension Trousers", "legs", tr3, legged=True))
    items.append(_compile_piece(cid, f"kor_{s}_rigger_boots", "Braided Liana & Wildsilk Catenary-Rope Moccasins", "feet", bt3))
    pad3, oc3 = lib.dorsal_pack_pad(f"kor_{s}_rigger_coil", torso3, p_liana)
    coil3 = rosette(f"kor_{s}_hawser_coil", oc3 + np.array([0.0, 0.018, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.115, p_wsilk, n=18, thick=0.036, rigid_joint="Spine2")
    coil3.no_conform = True
    items.append(_compile_piece(cid, f"kor_{s}_rigger_coil", "Dorsal Coiled Golden-Cable Hawser & Bone Pulley", "back", [pad3, coil3]))

    # --- TIER 4: `hoar_table_winter_clan` (`+3,825 m`, `skin_kor_hoar_cryo_veins`) ---
    p_lichen_fur_tag = dict(p_lichen_fur)
    h4 = [
        hood(f"kor_{s}_hoar_hood_main", p_orchil, ease=0.034, ease_low=0.048, open_front=0.92, low=-0.30, rows=13, n=36, peak=0.03, high=1.04),
        head_rings(f"kor_{s}_hoar_fur_trim", 0.56, 0.76, 0.028, p_lichen_fur_tag, n=36, rows=4),
    ]
    h4[1].pbr = {"fur": "plush"}
    items.append(_compile_piece(cid, f"kor_{s}_hoar_hood", "Open-Face Orchil Lichen-Fur & Quilted Wildsilk Hoar-Table Hood", "head", h4, covers_hair=True, covers_face=False))

    t4 = torso_tube(f"kor_{s}_hoar_parka_body", core.TOP - 0.010, core.WAIST - 0.058, ease=0.025, paint=p_quilt, n=48, rows=20)
    slv4 = lib.tapered_sleeves(f"kor_{s}_hoar_slv", p_orchil, end="wrist", ease=0.019, ease_end=0.0080)
    lib.pre_expand_trunk_for_sleeves(t4, slv4)
    col4 = lib.proud_collar_shawl(f"kor_{s}_hoar_fur_collar", 0.124, p_lichen_fur_tag, [t4], drop=0.096, clearance=0.012)
    col4.pbr = {"fur": "plush"}
    belt4 = lib.proud_waist_belt(f"kor_{s}_hoar_belt", core.WAIST - 0.028, core.WAIST + 0.038, p_orchil, [t4])
    fy4 = float(belt4.P[:, :, 1].min())
    peat_pouch = blob(f"kor_{s}_peat_warmer", np.array([0.065, fy4 - 0.014, core.WAIST - 0.022]), (0.040, 0.028, 0.046), P("kor_peat_ember", 0.04, fabric="stone.obsidian.pancake_flaked"), n=12, rows=6, role="band")
    peat_pouch.no_conform = True
    peat_pouch.pbr = {"emissive": "#cf5822", "emissive_energy": 1.4}
    torso4 = _compile_piece(cid, f"kor_{s}_hoar_parka", "Quilted Wildsilk-Down, Orchil Lichen-Fur Parka & Peat-Warmed Pouch", "torso", [t4] + slv4 + [col4, belt4, peat_pouch])
    items.append(torso4)
    items.append(_compile_piece(cid, f"kor_{s}_hoar_mitts", "Orchil-Fur Cuffed Quilted Wildsilk Frost-Wraps", "gloves", full_gloves(f"kor_{s}_hoar_mitts", p_lichen_fur_tag, p_quilt, finger_paint=p_orchil, f0=0.38)))
    tr4, bt4 = lib.tucked_trousers_and_boots(f"kor_{s}_hoar_leggings", f"kor_{s}_hoar_mukluks", p_quilt, p_bark, p_lichen_fur_tag, paint_cuff=p_orchil, bag=0.028, boot_top=0.42)
    items.append(_compile_piece(cid, f"kor_{s}_hoar_leggings", "Hoar-Table Quilted Wildsilk-Down Winter Trousers", "legs", tr4, legged=True))
    items.append(_compile_piece(cid, f"kor_{s}_hoar_mukluks", "Lichen-Fur & Corded Cointree-Bark Snow Mukluks", "feet", bt4))
    items.append(_compile_piece(cid, f"kor_{s}_hoar_pack", "Dorsal Turf-Peat Fuel & Butterwort Salve Pack", "back", lib.build_quiver_or_case_back(f"kor_{s}_hoar_pack", torso4, p_quilt, p_orchil, p_lichen_fur_tag, fletch_paint=None, n_projectiles=0)))

    # --- TIER 5: `toad_lake_villager` (`mod_head_frog` + `mod_legs_frog` + `skin_kor_toad_parotoid_mottle`, ZERO closed boots!) ---
    h5 = [_beast_cranial_crown(f"kor_{s}_toad_sedge_crown", p_sedge, "mod_head_frog", f_bot=0.68, f_top=0.86, ease=0.018, flare=0.028)]
    items.append(_compile_piece(cid, f"kor_{s}_toad_sedge_crown", "Snout-Clear Woven Lake-Sedge & Nacre Fillet", "head", h5, covers_hair=True, covers_face=False, fits_beast=True))

    t5 = torso_tube(f"kor_{s}_toad_tunic", core.TOP - 0.022, core.WAIST - 0.052, ease=0.020, paint=p_sedge, n=46, rows=16)
    belt5 = lib.proud_waist_belt(f"kor_{s}_toad_shell_belt", core.WAIST - 0.026, core.WAIST + 0.032, p_liana, [t5])
    fy5 = float(belt5.P[:, :, 1].min())
    shells5: List[Part] = []
    for k_sh, sx_off in enumerate((-0.075, 0.0, 0.075)):
        sh_d = rosette(f"kor_{s}_shell_disc_{k_sh}", np.array([sx_off, fy5 - 0.008, core.WAIST + 0.004]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_nacre, n=10, thick=0.008)
        sh_d.role = "band"
        sh_d.no_conform = True
        shells5.append(sh_d)
    torso5 = _compile_piece(cid, f"kor_{s}_toad_sedge_tunic", "Woven Lake-Sedge Tunic & Freshwater-Shell Nacre Belt", "torso", [t5, belt5] + shells5, open_torso=True)
    items.append(torso5)
    items.append(_compile_piece(cid, f"kor_{s}_toad_wrist_bands", "Web-Clear Plaited Reed & Shell Forearm Bands", "gloves", _frog_web_clear_bracers(f"kor_{s}_toad_wrist_bands", p_sedge, p_nacre)))
    items.append(_compile_piece(cid, f"kor_{s}_toad_sedge_kilt", "Digitigrade-Safe Woven Lake-Sedge & Shell-Bead Wrap-Kilt", "legs", _frog_digitigrade_kilt(f"kor_{s}_toad_sedge_kilt", p_sedge, p_nacre), legged=False, fits_beast=True, digitigrade=True))
    items.append(_compile_piece(cid, f"kor_{s}_toad_creel", "Dorsal Woven Reed Fish & Lotus-Root Creel", "back", lib.build_quiver_or_case_back(f"kor_{s}_toad_creel", torso5, p_sedge, p_liana, p_nacre, fletch_paint=None, n_projectiles=0)))

    return items


def build_korona_crowd_part_b_and_pcs(s: str) -> List[Dict[str, Any]]:
    """Build `korona_tribes` tiers 6..8 (`toad_silk_trail_guide`, `beaked_tepui_whistler`, `tepui_hum_elder`)
    PLUS the 2 Recruitable Korona PCs (`pc_korona_toad_pathfinder`, `pc_hoar_table_reagent_hunter`) for sex `s`."""
    cid = "korona_tribes"
    items: List[Dict[str, Any]] = []

    p_lotus = P("kor_lotus_oiled", 0.05, fabric="cloth.kelp.oilskin")
    p_goss = P("kor_gossamer_mist", 0.05, fabric="cloth.silk.spider")
    p_wsilk = P(
        "kor_wildsilk_gold", 0.05,
        bands=[B("bottom", 0.0, 0.24, "kor_ham_tones", "kor_liana_dark", "kor_wildsilk_gold", 0.30)],
        panels=[PN(0.06, 0.94, "kor_hum_carving", "kor_liana_dark", "kor_wildsilk_gold", 0.26)],
        fabric="cloth.silk.spider",
    )
    p_sedge = P("kor_sedge_reed", 0.08, fabric="straw.reed.plaited")
    p_liana = P("kor_liana_cord", 0.08, fabric="straw.plaited")
    p_bark = P("kor_cointree_heart", 0.07, fabric="cloth.bark.tapa")
    p_plume_i = P(
        "kor_plume_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.26, "kor_ham_tones", "kor_wildsilk_gold", "kor_plume_indigo", 0.34)],
        fabric="plumage.contour.corvid",
    )
    p_plume_e = P("kor_plume_emerald", 0.05, fabric="plumage.feathers.raptor")
    p_bone = P(
        "kor_hum_bone", 0.04,
        bands=[B("bottom", 0.0, 0.28, "kor_ham_tones", "kor_liana_dark", "kor_hum_bone", 0.36)],
        fabric="armor.osteoderm.scute",
    )
    p_rfan = P(
        "kor_rfan_crimson", 0.05,
        bands=[B("bottom", 0.0, 0.34, "kor_rainbowfan_pleats", "kor_rfan_amber", "kor_rfan_crimson", 0.48)],
        panels=[PN(0.06, 0.94, "kor_hum_pitcher", "kor_wildsilk_gold", "kor_rfan_crimson", 0.28)],
        fabric="cloth.silk.spider",
    )
    p_orchil = P("kor_orchil_purple", 0.06, fabric="cloth.wool.hoar_orchil")
    p_obs = P("kor_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")
    p_chitin_g = P(
        "kor_pitcher_green", 0.04,
        bands=[B("bottom", 0.0, 0.26, "kor_pitcher_peristome", "kor_pitcher_blood", "kor_pitcher_green", 0.52)],
        fabric="leather.chitin.carapace",
    )
    p_chitin_r = P("kor_pitcher_blood", 0.03, fabric="leather.chitin.carapace")
    p_glow = P("kor_lacefan_glow", 0.02, fabric="glass.moonglass.leaded")
    p_quilt = P("kor_hoar_slate", 0.06, fabric="cloth.quilted.diamond")
    p_lichen_fur = P("kor_hoar_lichen", 0.11, fabric="fur.wolf")

    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    # --- TIER 6: `toad_silk_trail_guide` (`mod_head_frog` + `mod_legs_frog` + `skin_kor_toad_parotoid_mottle`) ---
    h6 = [_beast_cranial_crown(f"kor_{s}_guide_lotus_hat", p_lotus, "mod_head_frog", f_bot=0.69, f_top=0.94, ease=0.020, flare=0.062, rows=8)]
    items.append(_compile_piece(cid, f"kor_{s}_guide_lotus_hat", "Oiled Lotus-Leaf Toad Trail-Guide Rain-Crown", "head", h6, covers_hair=True, covers_face=False, fits_beast=True))

    t6 = torso_tube(f"kor_{s}_guide_tunic", core.TOP - 0.020, core.WAIST - 0.052, ease=0.021, paint=p_goss, n=46, rows=16)
    mantle6 = lib.proud_collar_shawl(f"kor_{s}_guide_lotus_mantle_shawl", 0.125, p_lotus, [t6], drop=0.100, clearance=0.012)
    sash6 = lib.proud_sash_baldric(f"kor_{s}_guide_reed_harness", p_sedge, [t6], width=0.060)
    belt6 = lib.proud_waist_belt(f"kor_{s}_guide_belt", core.WAIST - 0.026, core.WAIST + 0.034, p_liana, [t6, sash6])
    torso6 = _compile_piece(cid, f"kor_{s}_guide_lotus_mantle", "Oiled Lotus-Leaf & Gossamer Rain-Mantle w/ Reed Lantern Harness", "torso", [t6, mantle6, sash6, belt6], open_torso=True)
    items.append(torso6)
    items.append(_compile_piece(cid, f"kor_{s}_guide_reed_bracers", "Web-Clear Oiled Lotus-Fiber Forearm Bracers", "gloves", _frog_web_clear_bracers(f"kor_{s}_guide_reed_bracers", p_lotus, p_sedge)))
    items.append(_compile_piece(cid, f"kor_{s}_guide_gossamer_kilt", "Split Oiled-Lotus & Gossamer Digitigrade Trail-Kilt", "legs", _frog_digitigrade_kilt(f"kor_{s}_guide_gossamer_kilt", p_lotus, p_goss), legged=False, fits_beast=True, digitigrade=True))
    items.append(_compile_piece(cid, f"kor_{s}_guide_hock_wraps", "Webbed-Foot-Clear High-Shin Liana & Reed Anklets", "feet", _frog_open_shin_anklets(f"kor_{s}_guide_hock_wraps", p_sedge), fits_beast=True, digitigrade=True))
    items.append(_compile_piece(cid, f"kor_{s}_guide_lantern_frame", "Dorsal Arched Reed Lantern-Pole & Rescue-Silk Pack", "back", lib.build_quiver_or_case_back(f"kor_{s}_guide_lantern_frame", torso6, p_sedge, p_lotus, p_goss, fletch_paint=p_glow, n_projectiles=2)))

    # --- TIER 7: `beaked_tepui_whistler` (`mod_head_beaked`, open-face headgear clearing beak!) ---
    diadem7 = _beast_cranial_crown(f"kor_{s}_whist_diadem", p_bone, "mod_head_beaked", f_bot=0.66, f_top=0.84, ease=0.018, flare=0.016, open_front_arc=True)
    plumes7: List[Part] = [diadem7]
    for k_pl, ang_pl in enumerate((-0.55, -0.28, 0.0, 0.28, 0.55)):
        d_pl = bk * math.cos(ang_pl) + left * math.sin(ang_pl)
        p0_pl = a_mid + up * (0.82 * h_sp) + d_pl * 0.118
        p1_pl = p0_pl + up * (0.095 + 0.025 * (1.0 - abs(ang_pl))) + d_pl * 0.042
        plumes7.append(_ribbon_strip(f"kor_{s}_whist_plume_{k_pl}", [p0_pl, p1_pl], [0.024, 0.010], d_pl, p_plume_e if k_pl % 2 == 0 else p_rfan, rigid_joint="Head"))
    items.append(_compile_piece(cid, f"kor_{s}_whistler_plume_crown", "Beak-Clear Iridescent Cloud-Forest Plume & Bone Diadem", "head", plumes7, covers_hair=True, covers_face=False, fits_beast=True))

    t7 = torso_tube(f"kor_{s}_whist_tunic", core.TOP - 0.012, core.WAIST - 0.055, ease=0.020, paint=p_plume_i, n=48, rows=18)
    slv7 = lib.tapered_sleeves(f"kor_{s}_whist_slv", p_wsilk, end="elbow", ease=0.016, ease_end=0.010)
    lib.pre_expand_trunk_for_sleeves(t7, slv7)
    col7 = lib.proud_collar_shawl(f"kor_{s}_whist_plume_collar", 0.125, p_plume_e, [t7], drop=0.100, clearance=0.011)
    belt7 = lib.proud_waist_belt(f"kor_{s}_whist_girdle", core.WAIST - 0.026, core.WAIST + 0.034, p_wsilk, [t7])
    # Carved 6-tone Hām bone pectoral (`6` graduated resonant bone bars across upper chest!)
    fy7 = float(t7.P[:, :, 1].min())
    pec7: List[Part] = []
    for k_b in range(6):
        zp = core.CHEST + 0.068 - 0.018 * k_b
        hw_b = 0.056 - 0.004 * k_b
        pec7.append(_ribbon_strip(
            f"kor_{s}_ham_pectoral_{k_b}",
            [np.array([-hw_b, fy7 - 0.012, zp]), np.array([0.0, fy7 - 0.016, zp - 0.004]), np.array([hw_b, fy7 - 0.012, zp])],
            [0.012, 0.014, 0.012],
            [0.0, -1.0, 0.0],
            p_bone,
            role="band",
        ))
    torso7 = _compile_piece(cid, f"kor_{s}_whistler_vestment", "Iridescent Cloud-Forest Plume Collar & Carved 6-Tone Hām Bone Pectoral", "torso", [t7] + slv7 + [col7, belt7] + pec7)
    items.append(torso7)
    items.append(_compile_piece(cid, f"kor_{s}_whistler_cuffs", "Carved Hām-Grooved Bone & Plume Wrist-Bracers", "gloves", _frog_web_clear_bracers(f"kor_{s}_whistler_cuffs", p_bone, p_plume_e)))
    tr7, bt7 = lib.tucked_trousers_and_boots(f"kor_{s}_whistler_kilt", f"kor_{s}_whistler_buskins", p_plume_i, p_bark, p_liana, paint_cuff=p_wsilk, bag=0.026, boot_top=0.36)
    items.append(_compile_piece(cid, f"kor_{s}_whistler_kilt", "Pleated Wildsilk & Plume-Fringed Chasm-Runner Breeches", "legs", tr7, legged=True))
    items.append(_compile_piece(cid, f"kor_{s}_whistler_buskins", "Liana-Corded Cliff-Perch Whistler Buskins", "feet", bt7))
    items.append(_compile_piece(cid, f"kor_{s}_whistler_cape", "Iridescent Cloud-Forest Plume & Wildsilk Wind-Cape", "back", lib.dorsal_cloth_cape(f"kor_{s}_whistler_cape", torso7, p_plume_e, z_hem=core.KNEE + 0.06)))

    # --- TIER 8: `tepui_hum_elder` ---
    h8 = list(turban(f"kor_{s}_elder_mitre_wrap", p_rfan, wrap_paint=p_wsilk, jewel_paint=p_obs, size=1.06, ribbons=4, f0=0.54, f1=1.12, bulge=0.042))
    h8.append(rosette(f"kor_{s}_elder_obs_mirror_brow", a_mid + up * (0.78 * h_sp) + fwd * 0.128, fwd, left, 0.026, p_obs, n=14, thick=0.009, rigid_joint="Head"))
    items.append(_compile_piece(cid, f"kor_{s}_elder_mitre", "Ceremonial Rainbowfan-and-Wildsilk Mitre w/ Obsidian Mirror", "head", h8, covers_hair=True))

    t8 = torso_tube(f"kor_{s}_elder_robe_body", core.TOP - 0.010, core.WAIST - 0.058, ease=0.023, paint=p_wsilk, n=50, rows=20)
    slv8 = lib.tapered_sleeves(f"kor_{s}_elder_slv", p_rfan, end="wrist", ease=0.020, ease_end=0.0080)
    lib.pre_expand_trunk_for_sleeves(t8, slv8)
    stole8_col = lib.proud_collar_shawl(f"kor_{s}_elder_tiered_stole", 0.125, p_rfan, [t8], drop=0.102, clearance=0.012)
    stole8_sash = lib.proud_sash_baldric(f"kor_{s}_elder_sash", p_orchil, [t8], width=0.074)
    belt8 = lib.proud_waist_belt(f"kor_{s}_elder_girdle", core.WAIST - 0.028, core.WAIST + 0.038, p_rfan, [t8, stole8_sash])
    fy8 = float(stole8_col.P[:, :, 1].min())
    gorget8 = rosette(f"kor_{s}_obs_mirror_gorget", np.array([0.0, fy8 - 0.010, core.CHEST + 0.052]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.042, p_obs, n=16, thick=0.010)
    gorget8.role = "band"
    gorget8.no_conform = True
    torso8 = _compile_piece(cid, f"kor_{s}_elder_robe", "Ceremonial Rainbowfan-and-Wildsilk Tiered Stole & Obsidian Mirror Gorget", "torso", [t8] + slv8 + [stole8_col, stole8_sash, belt8, gorget8])
    items.append(torso8)
    items.append(_compile_piece(cid, f"kor_{s}_elder_cuffs", "Embroidered 6-Tone Hām Golden-Wildsilk Cuffs", "gloves", full_gloves(f"kor_{s}_elder_cuffs", p_rfan, p_wsilk, finger_paint=p_orchil, f0=0.40)))
    tr8, bt8 = lib.tucked_trousers_and_boots(f"kor_{s}_elder_skirt", f"kor_{s}_elder_slippers", p_orchil, p_wsilk, p_rfan, paint_cuff=p_wsilk, bag=0.036, boot_top=0.34)
    ap8 = pf.forged_pteruges_skirt(f"kor_{s}_elder_stole_panels", p_rfan, p_wsilk, metal_trim_paint=p_bone, z_bot=core.ANKLE + 0.08, n_straps=12, with_tassets=False)
    items.append(_compile_piece(cid, f"kor_{s}_elder_skirt", "Pleated Orchil & Rainbowfan Ceremonial Elder Robe-Skirt", "legs", tr8 + ap8, legged=True))
    items.append(_compile_piece(cid, f"kor_{s}_elder_slippers", "Golden-Wildsilk & Cointree Ceremonial Slippers", "feet", bt8))
    items.append(_compile_piece(cid, f"kor_{s}_elder_mantle", "Ceremonial Tiered Rainbowfan-and-Wildsilk Hām Elder Mantle", "back", lib.dorsal_cloth_cape(f"kor_{s}_elder_mantle", torso8, p_rfan, z_hem=core.ANKLE + 0.08)))

    # --- HERO PC 1: `pc_korona_toad_pathfinder` (`mod_head_frog` + `mod_legs_frog` + `skin_kor_toad_parotoid_mottle`) ---
    hpc1_crown = _beast_cranial_crown(f"kor_{s}_pc_toad_crown", p_chitin_r, "mod_head_frog", f_bot=0.68, f_top=0.90, ease=0.017, flare=0.026)
    gem1_p, gem1_n = lib.anchor_on_part(hpc1_crown, a_mid + up * (0.86 * h_sp) + fwd * 0.14, sink=0.003)
    hpc1_gem = rosette(f"kor_{s}_pc_toad_glow_gem", gem1_p, gem1_n, left, 0.020, p_glow, n=12, thick=0.010, rigid_joint="Head")
    hpc1_gem.pbr = {"emissive": "#ffaa52", "emissive_energy": 2.4}
    hpc1 = [hpc1_crown, hpc1_gem]
    items.append(_compile_piece(cid, f"kor_{s}_pc_toad_crest", "Pathfinder Pitcher-Chitin & Lacefan-Beacon Brow-Crest", "head", hpc1, covers_hair=True, covers_face=False, fits_beast=True))

    tpc1 = torso_tube(f"kor_{s}_pc_toad_vest", core.TOP - 0.020, core.WAIST - 0.054, ease=0.022, paint=p_chitin_g, n=48, rows=17)
    pld_pc1 = pf.forged_pauldrons(f"kor_{s}_pc_toad_pld", p_chitin_r, trim_paint=p_wsilk, lames=3, haute_piece=False, ease=0.026)
    sash_pc1 = lib.proud_sash_baldric(f"kor_{s}_pc_toad_sash", p_wsilk, [tpc1], width=0.066)
    belt_pc1 = lib.proud_waist_belt(f"kor_{s}_pc_toad_belt", core.WAIST - 0.028, core.WAIST + 0.036, p_chitin_r, [tpc1, sash_pc1])
    torso_pc1 = _compile_piece(cid, f"kor_{s}_pc_toad_harness", "Toad Pathfinder Chitin-Guard & Golden-Cable Scout Harness", "torso", [tpc1] + pld_pc1 + [sash_pc1, belt_pc1], open_torso=True)
    items.append(torso_pc1)
    items.append(_compile_piece(cid, f"kor_{s}_pc_toad_bracers", "Web-Clear Pitcher-Chitin & Obsidian Scout Bracers", "gloves", _frog_web_clear_bracers(f"kor_{s}_pc_toad_bracers", p_chitin_g, p_chitin_r)))
    items.append(_compile_piece(cid, f"kor_{s}_pc_toad_kilt", "Pathfinder Chitin-Scale & Oiled-Lotus Digitigrade Kilt", "legs", _frog_digitigrade_kilt(f"kor_{s}_pc_toad_kilt", p_chitin_g, p_wsilk, n_straps=12), legged=False, fits_beast=True, digitigrade=True))
    items.append(_compile_piece(cid, f"kor_{s}_pc_toad_anklets", "Webbed-Foot-Clear Chitin & Golden-Silk Shin Guards", "feet", _frog_open_shin_anklets(f"kor_{s}_pc_toad_anklets", p_chitin_r), fits_beast=True, digitigrade=True))
    items.append(_compile_piece(cid, f"kor_{s}_pc_toad_pack", "Dorsal Silk-Span Grapple & Lacefan Spore-Beacon Pack", "back", lib.build_quiver_or_case_back(f"kor_{s}_pc_toad_pack", torso_pc1, p_chitin_g, p_wsilk, p_chitin_r, fletch_paint=p_glow, n_projectiles=3)))

    # --- HERO PC 2: `pc_hoar_table_reagent_hunter` (`+3,825 m`, `skin_kor_hoar_cryo_veins`) ---
    p_fur_pc2 = dict(p_lichen_fur)
    hpc2_hood = hood(f"kor_{s}_pc_hoar_hood", p_rfan, ease=0.034, ease_low=0.048, open_front=0.94, low=-0.28, rows=13, n=36, peak=0.04, high=1.05)
    hpc2_fur = head_rings(f"kor_{s}_pc_hoar_fur", 0.58, 0.78, 0.030, p_fur_pc2, n=36, rows=4)
    hpc2_fur.pbr = {"fur": "plush"}
    cl_p, cl_n = lib.anchor_on_part(hpc2_fur, a_mid + up * (0.70 * h_sp) + fwd * 0.14, sink=0.003)
    hpc2_clasp = rosette(f"kor_{s}_pc_hoar_obs_clasp", cl_p, cl_n, left, 0.020, p_obs, n=10, thick=0.008, rigid_joint="Head")
    hpc2 = [hpc2_hood, hpc2_fur, hpc2_clasp]
    items.append(_compile_piece(cid, f"kor_{s}_pc_hoar_crown", "Hoar-Table Lichen-Fur & Crimson Rainbowfan Cliff-Runner Cowl", "head", hpc2, covers_hair=True, covers_face=False))

    tpc2 = torso_tube(f"kor_{s}_pc_hoar_coat_body", core.TOP - 0.010, core.WAIST - 0.058, ease=0.024, paint=p_quilt, n=48, rows=20)
    slv_pc2 = lib.tapered_sleeves(f"kor_{s}_pc_hoar_slv", p_rfan, end="wrist", ease=0.018, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(tpc2, slv_pc2)
    col_pc2 = lib.proud_collar_shawl(f"kor_{s}_pc_hoar_shawl", 0.124, p_fur_pc2, [tpc2], drop=0.098, clearance=0.012)
    col_pc2.pbr = {"fur": "plush"}
    sash_pc2 = lib.proud_sash_baldric(f"kor_{s}_pc_hoar_bandolier", p_wsilk, [tpc2], width=0.068)
    belt_pc2 = lib.proud_waist_belt(f"kor_{s}_pc_hoar_belt", core.WAIST - 0.028, core.WAIST + 0.038, p_rfan, [tpc2, sash_pc2])
    fy_pc2 = float(belt_pc2.P[:, :, 1].min())
    vials_pc2: List[Part] = []
    for kv, vx in enumerate((-0.09, 0.0, 0.09)):
        vl = blob(f"kor_{s}_pc_reagent_vial_{kv}", np.array([vx, fy_pc2 - 0.012, core.WAIST + 0.010]), (0.022, 0.020, 0.038), p_glow, n=10, rows=5, role="band")
        vl.no_conform = True
        vl.pbr = {"emissive": "#ffaa52", "emissive_energy": 2.0}
        vials_pc2.append(vl)
    torso_pc2 = _compile_piece(cid, f"kor_{s}_pc_hoar_coat", "Crimson Rainbowfan, Lichen-Fur & Reagent-Vial Cliff-Runner Coat", "torso", [tpc2] + slv_pc2 + [col_pc2, sash_pc2, belt_pc2] + vials_pc2)
    items.append(torso_pc2)
    items.append(_compile_piece(cid, f"kor_{s}_pc_hoar_gauntlets", "Resin-Corded Obsidian-Knuckle Cliff-Runner Gauntlets", "gloves", full_gloves(f"kor_{s}_pc_hoar_gauntlets", p_fur_pc2, p_rfan, finger_paint=p_quilt, f0=0.38, knuckle_paint=p_obs)))
    tr_pc2, bt_pc2 = lib.tucked_trousers_and_boots(f"kor_{s}_pc_hoar_breeches", f"kor_{s}_pc_hoar_boots", p_orchil, p_obs, p_quilt, paint_cuff=p_fur_pc2, bag=0.026, boot_top=0.42)
    tas_pc2 = pf.forged_pteruges_skirt(f"kor_{s}_pc_hoar_skirts", p_rfan, p_orchil, metal_trim_paint=p_bone, z_bot=core.KNEE + 0.04, n_straps=10, with_tassets=False)
    items.append(_compile_piece(cid, f"kor_{s}_pc_hoar_breeches", "Orchil & Rainbowfan Cliff-Runner Breeches", "legs", tr_pc2 + tas_pc2, legged=True))
    items.append(_compile_piece(cid, f"kor_{s}_pc_hoar_boots", "Bone-Crampon Ice-Table Climbing Boots", "feet", bt_pc2))
    items.append(_compile_piece(cid, f"kor_{s}_pc_hoar_pack", "Dorsal Rainbowfan Specimen Press & Golden-Cable Rope Pack", "back", lib.build_quiver_or_case_back(f"kor_{s}_pc_hoar_pack", torso_pc2, p_quilt, p_rfan, p_wsilk, fletch_paint=p_bone, n_projectiles=3)))

    return items


# ===========================================================================================================
# 7. `silkhead` (`KH6` GUILD ENTREPÔT — 4 CROWD TIERS + 1 GRAND FACTOR HERO NPC, `0.00` IRON PANNERS!)
# ===========================================================================================================

def build_silkhead_all_for_sex(s: str) -> List[Dict[str, Any]]:
    """Build all 5 `silkhead` (`KH6`) M/F tiers (`spider_arbor_tender`, `ham_tsek_magnet_panner`,
    `silkhead_highway_warden`, `silkhead_guild_factor`, `npc_silkhead_high_syndic`) for sex `s` (`'m'` or `'f'`)."""
    cid = "silkhead"
    items: List[Dict[str, Any]] = []

    p_raw_silk = P(
        "sh_raw_silk", 0.06,
        bands=[B("bottom", 0.0, 0.22, "sh_gossamer_lattice", "sh_gossamer_gold", "sh_raw_silk", 0.30)],
        fabric="cloth.silk.slub",
    )
    p_goss_veil = P(
        "sh_gossamer_gold", 0.04,
        panels=[PN(0.0, 1.0, "sh_gossamer_lattice", "sh_raw_silk", "sh_gossamer_gold", 0.48)],
        fabric="cloth.silk.spider",
    )
    p_canvas = P(
        "sh_oiled_canvas", 0.07,
        bands=[B("bottom", 0.0, 0.24, "sh_compass_wave", "sh_nephrite_jade", "sh_oiled_canvas", 0.34)],
        fabric="cloth.oiled",
    )
    p_cork = P("sh_cork_oak", 0.07, fabric="cloth.bark.tapa")
    p_wader_tar = P("sh_wader_tar", 0.05, fabric="cloth.kelp.oilskin")
    p_jade = P("sh_nephrite_jade", 0.03, fabric="glass.moonglass.leaded")
    p_jade_pbr = {"metallic": 0.0, "roughness": 0.20, "disable_auto_band_metal": True}
    p_bronze = P(
        "sh_tin_bronze", 0.03,
        bands=[B("bottom", 0.0, 0.22, "sh_compass_wave", "sh_bronze_patina", "sh_tin_bronze", 0.26)],
        fabric="armor.lamellar.bronze",
    )
    p_silk_gambeson = P(
        "sh_raw_silk", 0.05,
        bands=[B("bottom", 0.0, 0.24, "sh_diamond_brocade", "sh_vermilion_lac", "sh_raw_silk", 0.36)],
        fabric="cloth.quilted.diamond",
    )
    p_indigo_silk = P(
        "sh_spider_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.24, "sh_gossamer_lattice", "sh_gossamer_gold", "sh_spider_indigo", 0.38)],
        fabric="cloth.silk.spider",
    )
    p_verm_lac = P("sh_vermilion_lac", 0.03, fabric="leather.cuir_bouilli")
    p_ebon_lac = P("sh_ebon_lac", 0.03, fabric="leather.cuir_bouilli")
    p_factor_gold = P(
        "sh_gossamer_gold", 0.04,
        bands=[B("bottom", 0.0, 0.28, "sh_guild_brocade", "sh_bours_orchil", "sh_gossamer_gold", 0.44)],
        panels=[PN(0.06, 0.94, "sh_court_brocade", "sh_bours_orchil", "sh_gossamer_gold", 0.28)],
        fabric="cloth.silk.spider",
    )
    p_factor_orchil = P(
        "sh_bours_orchil", 0.05,
        bands=[B("bottom", 0.0, 0.28, "sh_guild_brocade", "sh_gossamer_gold", "sh_bours_orchil", 0.46)],
        panels=[PN(0.06, 0.94, "sh_diamond_brocade", "sh_gossamer_gold", "sh_bours_orchil", 0.30)],
        fabric="cloth.brocade.gold",
    )

    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    # --- TIER 1: `spider_arbor_tender` (gossamer-mesh smudge-smoke veil, raw-silk gauntlets & apron, `sh_silk_guild_smudge_pot`) ---
    sh_h1_band = head_rings(f"sh_{s}_tend_band", 0.56, 0.76, 0.014, p_raw_silk, n=36, rows=5)
    sh_h1_cone = conical_hat(f"sh_{s}_tend_hat", p_cork, f_base=0.64, f_top=1.00, r_base=0.172, r_top=0.012, rows=9, n=36)
    sh_h1_veil = _outside_in_veil_visor(f"sh_{s}_tend_mesh_veil", p_goss_veil, f_top=0.64, f_bot=-0.06, clearance=0.015, rows=12, cols=24)
    sh_h1 = [sh_h1_band, sh_h1_cone, sh_h1_veil]
    items.append(_compile_piece(cid, f"sh_{s}_tender_veil", "Spider-Arbor Gossamer-Mesh Smudge-Smoke Veil & Brim-Hat", "head", sh_h1, covers_hair=True, covers_face=True))

    t_sh1 = torso_tube(f"sh_{s}_tend_smock", core.TOP - 0.012, core.WAIST - 0.056, ease=0.021, paint=p_indigo_silk, n=48, rows=18)
    slv_sh1 = lib.tapered_sleeves(f"sh_{s}_tend_slv", p_raw_silk, end="wrist", ease=0.017, ease_end=0.0080)
    lib.pre_expand_trunk_for_sleeves(t_sh1, slv_sh1)
    bib_sh1 = lib.proud_collar_shawl(f"sh_{s}_tend_bib", 0.120, p_raw_silk, [t_sh1], drop=0.095, clearance=0.011)
    sash_sh1 = lib.proud_sash_baldric(f"sh_{s}_tend_strap", p_cork, [t_sh1], width=0.060)
    belt_sh1 = lib.proud_waist_belt(f"sh_{s}_tend_belt", core.WAIST - 0.028, core.WAIST + 0.036, p_cork, [t_sh1, sash_sh1])
    torso_sh1 = _compile_piece(cid, f"sh_{s}_tender_apron", "Heavy Multi-Ply Raw-Silk Spider-Handler Smock & Bib-Apron", "torso", [t_sh1] + slv_sh1 + [bib_sh1, sash_sh1, belt_sh1])
    items.append(torso_sh1)
    items.append(_compile_piece(cid, f"sh_{s}_tender_gauntlets", "Fang-Proof Heavy Raw-Silk & Oiled-Hide Handler Gauntlets", "gloves", full_gloves(f"sh_{s}_tender_gauntlets", p_raw_silk, p_cork, finger_paint=p_raw_silk, f0=0.34, knuckle_paint=p_bronze)))
    tr_sh1, bt_sh1 = lib.tucked_trousers_and_boots(f"sh_{s}_tender_trousers", f"sh_{s}_tender_boots", p_indigo_silk, p_cork, p_wader_tar, paint_cuff=p_raw_silk, bag=0.024, boot_top=0.38)
    ap_sh1 = pf.forged_pteruges_skirt(f"sh_{s}_tend_apron_skirt", p_raw_silk, p_cork, metal_trim_paint=p_bronze, z_bot=core.KNEE + 0.02, n_straps=8, with_tassets=False)
    items.append(_compile_piece(cid, f"sh_{s}_tender_trousers", "Heavy Raw-Silk Handler Apron-Skirt & Arbor Trousers", "legs", tr_sh1 + ap_sh1, legged=True))
    items.append(_compile_piece(cid, f"sh_{s}_tender_boots", "Resin-Sealed Cork-Oak & Raw-Silk Arbor Boots", "feet", bt_sh1))
    pad_sh1, oc_sh1 = lib.dorsal_pack_pad(f"sh_{s}_tender_reel", torso_sh1, p_cork)
    reel_sh1 = rosette(f"sh_{s}_silk_reel_spool", oc_sh1 + np.array([0.0, 0.020, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.112, p_factor_gold, n=18, thick=0.038, rigid_joint="Spine2")
    reel_sh1.no_conform = True
    items.append(_compile_piece(cid, f"sh_{s}_tender_reel", "Dorsal Golden-Gossamer Reeling Spool & Smudge-Herb Frame", "back", [pad_sh1, reel_sh1]))

    # --- TIER 2: `ham_tsek_magnet_panner` (`0.00` IRON BUCKLES! Cord-toggled oiled canvas & cork-oak waders, tin-bronze/nephrite fittings!) ---
    sh_h2_band = head_rings(f"sh_{s}_pan_band", 0.56, 0.76, 0.014, p_canvas, n=36, rows=5)
    sh_h2_cone = conical_hat(f"sh_{s}_pan_hat", p_cork, f_base=0.64, f_top=1.00, r_base=0.176, r_top=0.014, rows=9, n=36)
    jb_pos, jb_nrm = lib.anchor_on_part(sh_h2_cone, a_mid + up * (0.74 * h_sp) + fwd * 0.14, sink=0.003)
    sh_h2_jade = rosette(f"sh_{s}_pan_jade_badge", jb_pos, jb_nrm, left, 0.020, p_jade, n=8, thick=0.008, rigid_joint="Head")
    sh_h2_jade.pbr = dict(p_jade_pbr)
    sh_h2 = [sh_h2_band, sh_h2_cone, sh_h2_jade]
    items.append(_compile_piece(cid, f"sh_{s}_panner_hat", "Zero-Iron Cork-Oak & Nephrite-Pinned Hām-Tsek River Hat", "head", sh_h2, covers_hair=True))

    t_sh2 = torso_tube(f"sh_{s}_pan_coat", core.TOP - 0.012, core.WAIST - 0.056, ease=0.022, paint=p_canvas, n=48, rows=18)
    slv_sh2 = lib.tapered_sleeves(f"sh_{s}_pan_slv", p_cork, end="wrist", ease=0.017, ease_end=0.0080)
    lib.pre_expand_trunk_for_sleeves(t_sh2, slv_sh2)
    col_sh2 = lib.proud_collar_shawl(f"sh_{s}_pan_cork_yoke", 0.122, p_cork, [t_sh2], drop=0.092, clearance=0.011)
    sash_sh2 = lib.proud_sash_baldric(f"sh_{s}_pan_cord_sash", p_raw_silk, [t_sh2], width=0.058)
    belt_sh2 = lib.proud_waist_belt(f"sh_{s}_pan_belt", core.WAIST - 0.028, core.WAIST + 0.036, p_bronze, [t_sh2, sash_sh2])
    fy_sh2 = float(belt_sh2.P[:, :, 1].min())
    toggles_sh2: List[Part] = []
    for kt, tx_off in enumerate((-0.075, 0.0, 0.075)):
        jg = rosette(f"sh_{s}_jade_toggle_{kt}", np.array([tx_off, fy_sh2 - 0.009, core.WAIST + 0.006]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_jade, n=8, thick=0.009)
        jg.role = "band"
        jg.no_conform = True
        jg.pbr = dict(p_jade_pbr)
        toggles_sh2.append(jg)
    torso_sh2 = _compile_piece(cid, f"sh_{s}_panner_coat", "Cord-Toggled Oiled Canvas Coat w/ Tin-Bronze & Nephrite Fittings (0.00 Iron)", "torso", [t_sh2] + slv_sh2 + [col_sh2, sash_sh2, belt_sh2] + toggles_sh2)
    items.append(torso_sh2)
    items.append(_compile_piece(cid, f"sh_{s}_panner_gloves", "Cord-Bound Oiled Canvas & Cork-Grip Assaying Mitts", "gloves", full_gloves(f"sh_{s}_panner_gloves", p_canvas, p_cork, finger_paint=p_wader_tar, f0=0.38)))
    tr_sh2, bt_sh2 = lib.tucked_trousers_and_boots(f"sh_{s}_panner_waders", f"sh_{s}_panner_boots", p_wader_tar, p_cork, p_canvas, paint_cuff=p_bronze, bag=0.026, boot_top=0.46)
    items.append(_compile_piece(cid, f"sh_{s}_panner_waders", "Zero-Iron Tarred Canvas & Cork-Oak Hām-Tsek Lodestone Waders", "legs", tr_sh2, legged=True))
    items.append(_compile_piece(cid, f"sh_{s}_panner_boots", "Buoyant Cork-Oak & Pitch-Canvas Non-Magnetic Wading Boots", "feet", bt_sh2))
    items.append(_compile_piece(cid, f"sh_{s}_panner_pannier", "Dorsal Cork-Oak & Woven-Silk Magnet-Sand Sluice Pannier", "back", lib.build_quiver_or_case_back(f"sh_{s}_panner_pannier", torso_sh2, p_cork, p_canvas, p_jade, fletch_paint=p_bronze, n_projectiles=2)))

    # --- TIER 3: `silkhead_highway_warden` (quilted multi-ply spider-silk gambeson + cast tin-bronze scale shoulder-guards!) ---
    bowl_sh3 = pf.forged_skull_bowl(f"sh_{s}_ward_bowl", p_bronze, f_brow=0.63, f_low=-0.08, ease=0.018, medial_comb=0.007)
    bowl_sh3.paint = dict(p_bronze)
    plm_p0, _ = lib.anchor_on_part(bowl_sh3, a_mid + up * 0.28, sink=0.003)
    plm_sh3 = lib.capped_tube(f"sh_{s}_ward_plume", [plm_p0, plm_p0 + up * 0.075 + bk * 0.04, plm_p0 + up * 0.045 + bk * 0.12], 0.015, 0.005, p_verm_lac, n=8, rigid_joint="Head")
    items.append(_compile_piece(cid, f"sh_{s}_warden_helm", "Cast Tin-Bronze Scale-Brimmed Highway Warden Casque", "head", [bowl_sh3, plm_sh3], covers_hair=True))

    t_sh3 = torso_tube(f"sh_{s}_ward_gamb", core.TOP - 0.010, core.WAIST - 0.058, ease=0.024, paint=p_silk_gambeson, n=48, rows=20)
    slv_sh3 = lib.tapered_sleeves(f"sh_{s}_ward_slv", p_indigo_silk, end="wrist", ease=0.018, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(t_sh3, slv_sh3)
    pld_sh3 = pf.forged_pauldrons(f"sh_{s}_ward_pld", p_bronze, trim_paint=p_verm_lac, lames=4, haute_piece=True, ease=0.026)
    col_sh3 = lib.proud_collar_shawl(f"sh_{s}_ward_gorget", 0.122, p_bronze, [t_sh3], drop=0.088, clearance=0.011)
    belt_sh3 = lib.proud_waist_belt(f"sh_{s}_ward_belt", core.WAIST - 0.028, core.WAIST + 0.038, p_verm_lac, [t_sh3])
    torso_sh3 = _compile_piece(cid, f"sh_{s}_warden_gambeson", "Multi-Ply Arrow-Stopping Spider-Silk Gambeson & Bronze Scale Pauldrons", "torso", [t_sh3] + slv_sh3 + pld_sh3 + [col_sh3, belt_sh3])
    items.append(torso_sh3)
    items.append(_compile_piece(cid, f"sh_{s}_warden_vambraces", "Cast Tin-Bronze & Quilted Spider-Silk Vambrace Gauntlets", "gloves", pf.forged_plate_gauntlets(f"sh_{s}_warden_vambraces", p_bronze, p_verm_lac, finger_paint=p_silk_gambeson, couter=True, f0=0.38)))
    tr_sh3, bt_sh3 = lib.tucked_trousers_and_boots(f"sh_{s}_warden_tassets", f"sh_{s}_warden_greaves", p_indigo_silk, p_bronze, p_ebon_lac, paint_cuff=p_verm_lac, bag=0.022, boot_top=0.42)
    tas_sh3 = pf.forged_pteruges_skirt(f"sh_{s}_ward_bronze_tassets", p_bronze, p_verm_lac, metal_trim_paint=p_bronze, z_bot=core.KNEE + 0.04, n_straps=10, with_tassets=True, tasset_paint=p_bronze)
    items.append(_compile_piece(cid, f"sh_{s}_warden_tassets", "Spider-Silk Breeches & Tin-Bronze Scale Highway Tassets", "legs", tr_sh3 + tas_sh3, legged=True))
    items.append(_compile_piece(cid, f"sh_{s}_warden_greaves", "Cast Tin-Bronze Shin-Greaves & Lacquered Patrol Boots", "feet", bt_sh3))
    items.append(_compile_piece(cid, f"sh_{s}_warden_cloak", "Oiled Spider-Silk & Vermilion-Trimmed Highway Patrol Cloak", "back", lib.dorsal_cloth_cape(f"sh_{s}_warden_cloak", torso_sh3, p_indigo_silk, z_hem=core.KNEE + 0.04)))

    # --- TIER 4: `silkhead_guild_factor` (golden-gossamer & orchil-purple brocade factor robe, jade/bronze tally girdle) ---
    sh_h4 = list(turban(f"sh_{s}_fac_toque", p_factor_orchil, wrap_paint=p_factor_gold, jewel_paint=p_jade, size=1.02, ribbons=2, f0=0.56, f1=1.04, bulge=0.036))
    items.append(_compile_piece(cid, f"sh_{s}_factor_toque", "Orchil-Purple & Golden-Gossamer Silk Factor Toque w/ Nephrite Pin", "head", sh_h4, covers_hair=True))

    t_sh4 = torso_tube(f"sh_{s}_fac_robe", core.TOP - 0.010, core.WAIST - 0.058, ease=0.023, paint=p_factor_gold, n=50, rows=20)
    slv_sh4 = lib.tapered_sleeves(f"sh_{s}_fac_slv", p_factor_orchil, end="wrist", ease=0.020, ease_end=0.0082)
    lib.pre_expand_trunk_for_sleeves(t_sh4, slv_sh4)
    col_sh4 = lib.proud_collar_shawl(f"sh_{s}_fac_lapel", 0.124, p_factor_orchil, [t_sh4], drop=0.098, clearance=0.011)
    sash_sh4 = lib.proud_sash_baldric(f"sh_{s}_fac_sash", p_factor_orchil, [t_sh4], width=0.068)
    belt_sh4 = lib.proud_waist_belt(f"sh_{s}_fac_girdle", core.WAIST - 0.028, core.WAIST + 0.038, p_bronze, [t_sh4, sash_sh4])
    fy_sh4 = float(belt_sh4.P[:, :, 1].min())
    tallies_sh4: List[Part] = []
    for kj, jx in enumerate((-0.082, 0.0, 0.082)):
        tl = rosette(f"sh_{s}_tally_jade_{kj}", np.array([jx, fy_sh4 - 0.010, core.WAIST + 0.004]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.022, p_jade if kj != 1 else p_bronze, n=12, thick=0.009)
        tl.role = "band"
        tl.no_conform = True
        if kj != 1:
            tl.pbr = dict(p_jade_pbr)
        tallies_sh4.append(tl)
    torso_sh4 = _compile_piece(cid, f"sh_{s}_factor_robe", "Golden-Gossamer & Orchil Brocade Factor Robe w/ Jade-Bronze Tally Girdle", "torso", [t_sh4] + slv_sh4 + [col_sh4, sash_sh4, belt_sh4] + tallies_sh4)
    items.append(torso_sh4)
    items.append(_compile_piece(cid, f"sh_{s}_factor_cuffs", "Orchil Brocade & Golden-Gossamer Factor Ledger Cuffs", "gloves", full_gloves(f"sh_{s}_factor_cuffs", p_factor_gold, p_factor_orchil, finger_paint=p_raw_silk, f0=0.40)))
    tr_sh4, bt_sh4 = lib.tucked_trousers_and_boots(f"sh_{s}_factor_skirt", f"sh_{s}_factor_boots", p_factor_orchil, p_ebon_lac, p_bronze, paint_cuff=p_factor_gold, bag=0.034, boot_top=0.36)
    sk_sh4 = pf.forged_pteruges_skirt(f"sh_{s}_fac_panels", p_factor_gold, p_factor_orchil, metal_trim_paint=p_bronze, z_bot=core.ANKLE + 0.09, n_straps=12, with_tassets=False)
    items.append(_compile_piece(cid, f"sh_{s}_factor_skirt", "Pleated Orchil-Purple & Golden-Gossamer Factor Over-Skirt", "legs", tr_sh4 + sk_sh4, legged=True))
    items.append(_compile_piece(cid, f"sh_{s}_factor_boots", "Ebony-Lacquered & Tin-Bronze Clasped Entrepôt Boots", "feet", bt_sh4))
    items.append(_compile_piece(cid, f"sh_{s}_factor_drape", "Lustrous Golden-Gossamer Guild Factor Shoulder-Mantle", "back", lib.dorsal_cloth_cape(f"sh_{s}_factor_drape", torso_sh4, p_factor_gold, z_hem=core.KNEE + 0.02)))

    # --- HERO NPC: `npc_silkhead_high_syndic` (*Silkhead* Grand Factor, `share = 0.0`) ---
    sh_h5 = list(turban(f"sh_{s}_syn_mitre", p_factor_gold, wrap_paint=p_factor_orchil, jewel_paint=p_jade, size=1.08, ribbons=4, f0=0.54, f1=1.14, bulge=0.044))
    sh_h5.append(rosette(f"sh_{s}_syn_jade_seal", a_mid + up * (0.80 * h_sp) + fwd * 0.130, fwd, left, 0.028, p_jade, n=14, thick=0.010, rigid_joint="Head"))
    sh_h5[-1].pbr = dict(p_jade_pbr)
    items.append(_compile_piece(cid, f"sh_{s}_syndic_crown", "Grand Factor's Golden-Gossamer, Orchil & Nephrite Spider-Seal Mitre", "head", sh_h5, covers_hair=True))

    t_sh5 = torso_tube(f"sh_{s}_syn_vest", core.TOP - 0.010, core.WAIST - 0.058, ease=0.024, paint=p_factor_orchil, n=50, rows=20)
    slv_sh5 = lib.tapered_sleeves(f"sh_{s}_syn_slv", p_factor_gold, end="wrist", ease=0.021, ease_end=0.0082)
    lib.pre_expand_trunk_for_sleeves(t_sh5, slv_sh5)
    pld_sh5 = pf.forged_pauldrons(f"sh_{s}_syn_epaulets", p_bronze, trim_paint=p_factor_gold, lames=3, haute_piece=False, ease=0.026)
    col_sh5 = lib.proud_collar_shawl(f"sh_{s}_syn_collar", 0.126, p_factor_gold, [t_sh5], drop=0.104, clearance=0.012)
    sash_sh5 = lib.proud_sash_baldric(f"sh_{s}_syn_sash", p_verm_lac, [t_sh5], width=0.072)
    belt_sh5 = lib.proud_waist_belt(f"sh_{s}_syn_girdle", core.WAIST - 0.030, core.WAIST + 0.040, p_bronze, [t_sh5, sash_sh5])
    fy_sh5 = float(col_sh5.P[:, :, 1].min())
    seal_sh5 = rosette(f"sh_{s}_syn_pectoral_jade", np.array([0.0, fy_sh5 - 0.010, core.CHEST + 0.052]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.040, p_jade, n=16, thick=0.011)
    seal_sh5.role = "band"
    seal_sh5.no_conform = True
    seal_sh5.pbr = dict(p_jade_pbr)
    torso_sh5 = _compile_piece(cid, f"sh_{s}_syndic_vestment", "High Syndic's Orchil-and-Gossamer Grand Brocade Vestment & Jade Bourse Seal", "torso", [t_sh5] + slv_sh5 + pld_sh5 + [col_sh5, sash_sh5, belt_sh5, seal_sh5])
    items.append(torso_sh5)
    items.append(_compile_piece(cid, f"sh_{s}_syndic_gloves", "Grand Factor's Golden-Gossamer & Tin-Bronze Signet Gloves", "gloves", full_gloves(f"sh_{s}_syndic_gloves", p_factor_orchil, p_factor_gold, finger_paint=p_factor_gold, f0=0.38, knuckle_paint=p_bronze)))
    tr_sh5, bt_sh5 = lib.tucked_trousers_and_boots(f"sh_{s}_syndic_robe_skirt", f"sh_{s}_syndic_slippers", p_factor_gold, p_verm_lac, p_bronze, paint_cuff=p_factor_orchil, bag=0.038, boot_top=0.36)
    sk_sh5 = pf.forged_pteruges_skirt(f"sh_{s}_syn_court_skirt", p_factor_orchil, p_factor_gold, metal_trim_paint=p_bronze, z_bot=core.ANKLE + 0.08, n_straps=12, with_tassets=False)
    items.append(_compile_piece(cid, f"sh_{s}_syndic_robe_skirt", "Grand Factor's Tiered Orchil & Golden-Gossamer State Skirt", "legs", tr_sh5 + sk_sh5, legged=True))
    items.append(_compile_piece(cid, f"sh_{s}_syndic_slippers", "Vermilion-Lacquered & Cast Tin-Bronze Grand Syndic Boots", "feet", bt_sh5))
    items.append(_compile_piece(cid, f"sh_{s}_syndic_cape", "High Syndic's Full-Length Golden-Gossamer & Orchil State Mantle", "back", lib.dorsal_cloth_cape(f"sh_{s}_syndic_cape", torso_sh5, p_factor_orchil, z_hem=core.ANKLE + 0.08)))

    return items


# ===========================================================================================================
# 8. NET-NEW PEOPLES DICTIONARIES (`korona_tribes` `KT7` & `silkhead` `KH6`)
# ===========================================================================================================

def build_korona_people_entry() -> Dict[str, Any]:
    """Construct canonical `korona_tribes` (`KT7`) net-new people entry (8 positive crowd tiers summing to
    exact `1.000000` + 2 `0.0`-share Recruitable PCs strictly LAST)."""

    def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
        return {
            "tepui_reagent_gatherer": {
                "head": f"kor_{s}_gatherer_sunhat",
                "torso": f"kor_{s}_gatherer_tunic",
                "gloves": f"kor_{s}_gatherer_wraps",
                "legs": f"kor_{s}_gatherer_breeches",
                "feet": f"kor_{s}_gatherer_sandals",
                "back": f"kor_{s}_gatherer_basket",
                "hold": {"R": "kor_carnivore_milking_tongs", "L": "kor_lacefan_glow_globe"},
            },
            "hell_trench_trapper": {
                "head": f"kor_{s}_trapper_casque",
                "torso": f"kor_{s}_trapper_cuirass",
                "gloves": f"kor_{s}_trapper_vambraces",
                "legs": f"kor_{s}_trapper_leggings",
                "feet": f"kor_{s}_trapper_greaves",
                "back": f"kor_{s}_trapper_trophy",
                "hold": {"R": "kor_obsidian_macuahuitl_club", "L": "kor_pitcher_chitin_shield"},
            },
            "silk_span_rigger": {
                "head": f"kor_{s}_rigger_headband",
                "torso": f"kor_{s}_rigger_harness",
                "gloves": f"kor_{s}_rigger_grips",
                "legs": f"kor_{s}_rigger_trousers",
                "feet": f"kor_{s}_rigger_boots",
                "back": f"kor_{s}_rigger_coil",
                "hold": {"L": "kor_lacefan_glow_globe"},
            },
            "hoar_table_winter_clan": {
                "head": f"kor_{s}_hoar_hood",
                "torso": f"kor_{s}_hoar_parka",
                "gloves": f"kor_{s}_hoar_mitts",
                "legs": f"kor_{s}_hoar_leggings",
                "feet": f"kor_{s}_hoar_mukluks",
                "back": f"kor_{s}_hoar_pack",
                "mods": ["skin_kor_hoar_cryo_veins"],
                "skin": ["#cad1de", "#bcc5d6", "#d6dce6"],
                "hold": {"R": "kor_numbthorn_blowpipe"},
            },
            "toad_lake_villager": {
                "head": f"kor_{s}_toad_sedge_crown",
                "torso": f"kor_{s}_toad_sedge_tunic",
                "gloves": f"kor_{s}_toad_wrist_bands",
                "legs": f"kor_{s}_toad_sedge_kilt",
                "back": f"kor_{s}_toad_creel",
                "mods": ["mod_head_frog", "mod_legs_frog", "skin_kor_toad_parotoid_mottle"],
                "hold": {"L": "kor_roasted_stormpod_cone"},
            },
            "toad_silk_trail_guide": {
                "head": f"kor_{s}_guide_lotus_hat",
                "torso": f"kor_{s}_guide_lotus_mantle",
                "gloves": f"kor_{s}_guide_reed_bracers",
                "legs": f"kor_{s}_guide_gossamer_kilt",
                "feet": f"kor_{s}_guide_hock_wraps",
                "back": f"kor_{s}_guide_lantern_frame",
                "mods": ["mod_head_frog", "mod_legs_frog", "skin_kor_toad_parotoid_mottle"],
                "hold": {"R": "kor_toad_barbed_guide_gaff"},
            },
            "beaked_tepui_whistler": {
                "head": f"kor_{s}_whistler_plume_crown",
                "torso": f"kor_{s}_whistler_vestment",
                "gloves": f"kor_{s}_whistler_cuffs",
                "legs": f"kor_{s}_whistler_kilt",
                "feet": f"kor_{s}_whistler_buskins",
                "back": f"kor_{s}_whistler_cape",
                "mods": ["mod_head_beaked"],
                "skin": ["#5d554c", "#4b5568", "#6e5334"],
                "hold": {"R": "kor_hum_six_tone_flute", "L": "kor_roasted_stormpod_cone"},
            },
            "tepui_hum_elder": {
                "head": f"kor_{s}_elder_mitre",
                "torso": f"kor_{s}_elder_robe",
                "gloves": f"kor_{s}_elder_cuffs",
                "legs": f"kor_{s}_elder_skirt",
                "feet": f"kor_{s}_elder_slippers",
                "back": f"kor_{s}_elder_mantle",
                "morph": {"age": 0.68, "weight": -0.05},
                "hold": {"R": "kor_hum_six_tone_flute", "L": "kor_lacefan_glow_globe"},
            },
            "pc_korona_toad_pathfinder": {
                "head": f"kor_{s}_pc_toad_crest",
                "torso": f"kor_{s}_pc_toad_harness",
                "gloves": f"kor_{s}_pc_toad_bracers",
                "legs": f"kor_{s}_pc_toad_kilt",
                "feet": f"kor_{s}_pc_toad_anklets",
                "back": f"kor_{s}_pc_toad_pack",
                "mods": ["mod_head_frog", "mod_legs_frog", "skin_kor_toad_parotoid_mottle"],
                "hold": {"R": "kor_toad_barbed_guide_gaff"},
                "char_type": "pc",
                "type": "pc",
                "role": "pc",
                "morph": {"muscle": 0.64, "weight": 0.28, "proportion": 0.54, "age": 0.28},
            },
            "pc_hoar_table_reagent_hunter": {
                "head": f"kor_{s}_pc_hoar_crown",
                "torso": f"kor_{s}_pc_hoar_coat",
                "gloves": f"kor_{s}_pc_hoar_gauntlets",
                "legs": f"kor_{s}_pc_hoar_breeches",
                "feet": f"kor_{s}_pc_hoar_boots",
                "back": f"kor_{s}_pc_hoar_pack",
                "mods": ["skin_kor_hoar_cryo_veins"],
                "skin": ["#cad1de"],
                "hair_colors": ["#1a1418"],
                "eye_colors": ["#5a4678"],
                "hold": {"R": "kor_obsidian_macuahuitl_club", "L": "kor_lacefan_glow_globe"},
                "char_type": "pc",
                "type": "pc",
                "role": "pc",
                "morph": {"muscle": 0.68, "weight": 0.22, "proportion": 0.56, "age": 0.26},
            },
        }

    tiers = [
        ["tepui_reagent_gatherer", 0.22],
        ["hell_trench_trapper", 0.14],
        ["silk_span_rigger", 0.14],
        ["hoar_table_winter_clan", 0.12],
        ["toad_lake_villager", 0.12],
        ["toad_silk_trail_guide", 0.10],
        ["beaked_tepui_whistler", 0.09],
        ["tepui_hum_elder", 0.07],
        ["pc_korona_toad_pathfinder", 0.0],
        ["pc_hoar_table_reagent_hunter", 0.0],
    ]
    assert abs(sum(w for _, w in tiers if w > 0.0) - 1.0) < 1e-9

    return {
        "id": "korona_tribes",
        "name": "Korona Tepui Tribes, Toad-Men & Beaked Whistlers",
        "note": "Quartzite tepui clans, Hoar-Table (+3,825 m) cryo-adapted highlanders, Spider-Lake Toad-Men, and chasm-whistling Beaked Whistlers of the Korona continent (KT7 — strictly zero local iron/copper, 6-tone Hām contour script).",
        "ancestry": {
            "african": [0.15, 0.45],
            "asian": [0.35, 0.75],
            "caucasian": [0.05, 0.30],
        },
        "skin": ["#c99a72", "#b37e56", "#966442", "#7d4f33", "#cad1de"],
        "hair": ["#120f10", "#1f1816", "#33241c", "#4f3828"],
        "eyes": ["#2c1c12", "#452c1a", "#6e4c26", "#584275"],
        "grey": 0.36,
        "beard": 0.18,
        "styles": {
            "male": ["ponytail01", "long01", "braid01", "short02", "Short_Hair_B"],
            "female": ["braid01", "elvs_braid_bun", "long01", "ponytail01", "bob02"],
        },
        "tiers": tiers,
        "tier_labels": {
            "tepui_reagent_gatherer": "Tepui Wildsilk & Numbthorn Reagent Gatherer",
            "hell_trench_trapper": "Carnivore Hell-Trench Chitin & Obsidian Trapper",
            "silk_span_rigger": "Golden-Cable Suspension Span Rigger",
            "hoar_table_winter_clan": "Hoar-Table (+3,825 m) Lichen-Fur & Cryo-Vein Highlander",
            "toad_lake_villager": "Spider-Lake Toad-Man Sedge & Shell Villager",
            "toad_silk_trail_guide": "Toad-Man Oiled-Lotus & Glow-Gaff Trail Guide",
            "beaked_tepui_whistler": "Beaked Tepui Chasm-Whistler & 6-Tone Hām Herald",
            "tepui_hum_elder": "Ceremonial Rainbowfan & Obsidian-Mirror Hām Elder",
            "pc_korona_toad_pathfinder": "Korona Toad-Man Silk-Span Pathfinder (PC)",
            "pc_hoar_table_reagent_hunter": "Hoar-Table Cliff-Runner & Reagent Hunter (PC)",
        },
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
        "godot_native": True,
    }


def build_silkhead_people_entry() -> Dict[str, Any]:
    """Construct canonical `silkhead` (`KH6` Guild Entrepôt) net-new people entry (4 positive crowd tiers
    summing to exact `1.000000` + `npc_silkhead_high_syndic` strictly LAST at `0.0`)."""

    def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
        return {
            "spider_arbor_tender": {
                "head": f"sh_{s}_tender_veil",
                "torso": f"sh_{s}_tender_apron",
                "gloves": f"sh_{s}_tender_gauntlets",
                "legs": f"sh_{s}_tender_trousers",
                "feet": f"sh_{s}_tender_boots",
                "back": f"sh_{s}_tender_reel",
                "hold": {"R": "kor_carnivore_milking_tongs", "L": "sh_silk_guild_smudge_pot"},
            },
            "ham_tsek_magnet_panner": {
                "head": f"sh_{s}_panner_hat",
                "torso": f"sh_{s}_panner_coat",
                "gloves": f"sh_{s}_panner_gloves",
                "legs": f"sh_{s}_panner_waders",
                "feet": f"sh_{s}_panner_boots",
                "back": f"sh_{s}_panner_pannier",
                "hold": {"L": "sh_lodestone_assay_compass"},
            },
            "silkhead_highway_warden": {
                "head": f"sh_{s}_warden_helm",
                "torso": f"sh_{s}_warden_gambeson",
                "gloves": f"sh_{s}_warden_vambraces",
                "legs": f"sh_{s}_warden_tassets",
                "feet": f"sh_{s}_warden_greaves",
                "back": f"sh_{s}_warden_cloak",
                "hold": {"R": "msh_caravan_packhook_partisane"},
            },
            "silkhead_guild_factor": {
                "head": f"sh_{s}_factor_toque",
                "torso": f"sh_{s}_factor_robe",
                "gloves": f"sh_{s}_factor_cuffs",
                "legs": f"sh_{s}_factor_skirt",
                "feet": f"sh_{s}_factor_boots",
                "back": f"sh_{s}_factor_drape",
                "hold": {"L": "sh_lodestone_assay_compass"},
            },
            "npc_silkhead_high_syndic": {
                "head": f"sh_{s}_syndic_crown",
                "torso": f"sh_{s}_syndic_vestment",
                "gloves": f"sh_{s}_syndic_gloves",
                "legs": f"sh_{s}_syndic_robe_skirt",
                "feet": f"sh_{s}_syndic_slippers",
                "back": f"sh_{s}_syndic_cape",
                "hold": {"R": "kor_hum_six_tone_flute", "L": "sh_lodestone_assay_compass"},
                "char_type": "important_npc",
                "type": "important_npc",
                "role": "important_npc",
                "ancestry": {"asian": 0.65, "caucasian": 0.25, "african": 0.10},
                "skin": ["#d4aa82"],
                "hair_colors": ["#1e1714"],
                "eye_colors": ["#3c2818"],
                "morph": {"age": 0.54, "weight": 0.16, "muscle": 0.30, "proportion": 0.52},
            },
        }

    tiers = [
        ["spider_arbor_tender", 0.30],
        ["ham_tsek_magnet_panner", 0.26],
        ["silkhead_highway_warden", 0.26],
        ["silkhead_guild_factor", 0.18],
        ["npc_silkhead_high_syndic", 0.0],
    ]
    assert abs(sum(w for _, w in tiers if w > 0.0) - 1.0) < 1.0e-9

    return {
        "id": "silkhead",
        "name": "Silkhead Guild Entrepôt, Spider-Arbor Tenders & Hām-Tsek Panners",
        "note": "Spider-Lake silk-reeling guild factors, gossamer-veiled Arachneapolita arbor tenders, zero-iron Hām-Tsek lodestone panners, and arrow-proof spider-silk highway wardens of Silkhead (KH6).",
        "ancestry": {
            "african": [0.10, 0.35],
            "asian": [0.40, 0.80],
            "caucasian": [0.15, 0.50],
        },
        "skin": ["#e3c2a3", "#cfa078", "#b38058", "#8f613f"],
        "hair": ["#120e0d", "#211915", "#38281e", "#573c28"],
        "eyes": ["#281910", "#3d2616", "#583c22", "#3e5c52"],
        "grey": 0.42,
        "beard": 0.28,
        "styles": {
            "male": ["short02", "ponytail01", "long01", "Low_Fade", "Short_Hair_B"],
            "female": ["o4saken_chinesebob01", "elvs_braid_bun", "braid01", "bob02", "long01"],
        },
        "tiers": tiers,
        "tier_labels": {
            "spider_arbor_tender": "Gossamer-Veiled Spider-Arbor Silk Tender",
            "ham_tsek_magnet_panner": "Hām-Tsek Zero-Iron Lodestone & Nephrite Panner",
            "silkhead_highway_warden": "Spider-Silk Gambeson & Bronze-Scale Highway Warden",
            "silkhead_guild_factor": "Golden-Gossamer & Orchil Bourse Guild Factor",
            "npc_silkhead_high_syndic": "The High Syndic of Silkhead · Grand Factor of the Bourse",
        },
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
        "godot_native": True,
    }


# ===========================================================================================================
# 9. `ProcessPoolExecutor(max_workers=6)` COMPILER & STRICT MANIFEST / PBR / ZERO-METAL VERIFICATION
# ===========================================================================================================

def _compile_garment_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]]]:
    """Top-level worker function executed via `ProcessPoolExecutor(max_workers=6)`."""
    with lib.cultural_motif_scope(KS_HEX, KS_PATTERNS, custom_fn=custom_ks_motif), korona_silkhead_pbr_hook():
        if shard_id == "kor_a_m":
            set_body("mpfb_male")
            return shard_id, build_korona_crowd_part_a("m")
        if shard_id == "kor_a_f":
            set_body("mpfb_female")
            return shard_id, build_korona_crowd_part_a("f")
        if shard_id == "kor_b_m":
            set_body("mpfb_male")
            return shard_id, build_korona_crowd_part_b_and_pcs("m")
        if shard_id == "kor_b_f":
            set_body("mpfb_female")
            return shard_id, build_korona_crowd_part_b_and_pcs("f")
        if shard_id == "sh_m":
            set_body("mpfb_male")
            return shard_id, build_silkhead_all_for_sex("m")
        if shard_id == "sh_f":
            set_body("mpfb_female")
            return shard_id, build_silkhead_all_for_sex("f")
        raise ValueError(f"Unknown shard_id: {shard_id}")


def _verify_orm_zero_metal(glb_path: Path) -> float:
    """Decode every `metallicRoughnessTexture` in `glb_path` and return max blue-channel (`metallic`) value `[0..1]`."""
    j, buf = glbio.read_glb(glb_path.read_bytes())
    max_b = 0.0
    for mat in j.get("materials", []):
        mr_info = mat.get("pbrMetallicRoughness", {}).get("metallicRoughnessTexture")
        if not mr_info:
            continue
        tex = j["textures"][mr_info["index"]]
        img_def = j["images"][tex["source"]]
        bv = j["bufferViews"][img_def["bufferView"]]
        raw = bytes(buf[bv["byteOffset"]: bv["byteOffset"] + bv["byteLength"]])
        arr = np.asarray(Image.open(io.BytesIO(raw)).convert("RGB"), dtype=np.float32) / 255.0
        mf = float(mat.get("pbrMetallicRoughness", {}).get("metallicFactor", 1.0))
        max_b = max(max_b, float(arr[:, :, 2].max()) * mf)
    return max_b


def verify_all_w9b_outputs(
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    props_list: Sequence[Dict[str, Any]],
    korona_people: Dict[str, Any],
    silkhead_people: Dict[str, Any],
) -> Dict[str, float]:
    """Verify M/F parity, `.glb` + `.gshapes.bin` integrity, `< 350 KB` avg garment size, 100% PBR textures,
    `0.00` metal on `korona_tribes`, and valid outfit/prop/mod references."""
    assert len(props_list) == 10, f"Expected 10 props, got {len(props_list)}"
    expected_props = {
        "kor_obsidian_macuahuitl_club",
        "kor_numbthorn_blowpipe",
        "kor_pitcher_chitin_shield",
        "kor_toad_barbed_guide_gaff",
        "kor_hum_six_tone_flute",
        "kor_carnivore_milking_tongs",
        "kor_lacefan_glow_globe",
        "kor_roasted_stormpod_cone",
        "sh_silk_guild_smudge_pot",
        "sh_lodestone_assay_compass",
    }
    got_props = {p["id"] for p in props_list}
    assert got_props == expected_props, f"Prop ID mismatch: {got_props ^ expected_props}"

    for p_rec in props_list:
        pid = p_rec["id"]
        gp = GODOT_CHAR_DIR / p_rec["glb"]
        assert gp.exists() and gp.stat().st_size > 4096, f"Missing/empty prop GLB: {gp}"
        j, _ = glbio.read_glb(gp.read_bytes())
        assert len(j.get("materials", [])) >= 1 and len(j.get("textures", [])) >= 3, f"Prop {pid} missing PBR maps!"
        if pid.startswith("kor_"):
            mb = _verify_orm_zero_metal(gp)
            assert mb <= 0.02, f"KT7 zero-metal violation on prop {pid}: max metallic={mb:.3f}"
        if pid == "kor_roasted_stormpod_cone":
            node_names = {nd.get("name") for nd in j.get("nodes", [])}
            assert {"Bite_Pos", "Bite_0", "Bite_1", "Bite_2"}.issubset(node_names), (
                f"kor_roasted_stormpod_cone missing snout-safe Bite_Pos / Bite_0..2: {node_names}"
            )

    assert len(male_items) == len(female_items), f"M/F parity mismatch: {len(male_items)} vs {len(female_items)}"
    m_map = {it["id"]: it for it in male_items}
    f_map = {it["id"]: it for it in female_items}

    # Include core mods (`mod_head_frog`, `mod_legs_frog`) and existing `props.json` for outfit verification
    core_m_mods = {
        it["id"]
        for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]
        if it.get("slot") == "mods"
    }
    core_f_mods = {
        it["id"]
        for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]
        if it.get("slot") == "mods"
    }
    known_props = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    for p_rec in props_list:
        known_props[p_rec["id"]] = p_rec

    garment_kb_list: List[float] = []
    all_item_kb_list: List[float] = []
    for it in list(male_items) + list(female_items):
        iid = it["id"]
        assert iid.startswith(("kor_", "sh_", "mod_head_beaked", "skin_kor_")), f"Unexpected item ID: {iid}"
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.exists() and gp.stat().st_size > 1024, f"Missing GLB for {iid}: {gp}"
        assert gsh.exists() and gsh.stat().st_size >= 16, f"Missing/corrupt .gshapes.bin for {iid}: {gsh}"
        assert gsh.read_bytes()[:4] == b"GSH1", f"Invalid GSH1 magic in {gsh}"
        kb = gp.stat().st_size / 1024.0
        all_item_kb_list.append(kb)
        if it["slot"] != "mods":
            garment_kb_list.append(kb)
        j, _ = glbio.read_glb(gp.read_bytes())
        assert len(j.get("textures", [])) >= 3, f"Item {iid} missing 1K PBR textures!"
        if iid.startswith("kor_"):
            mb = _verify_orm_zero_metal(gp)
            assert mb <= 0.02, f"KT7 zero-metal violation on garment {iid}: max metallic={mb:.3f}"

    avg_garment_only_kb = sum(garment_kb_list) / max(1, len(garment_kb_list))
    avg_all_items_kb = sum(all_item_kb_list) / max(1, len(all_item_kb_list))
    assert avg_garment_only_kb < 350.0, f"Garment-only avg {avg_garment_only_kb:.1f} KB >= 350 KB!"
    assert avg_all_items_kb < 350.0, f"All-items avg {avg_all_items_kb:.1f} KB >= 350 KB!"

    for ppl in (korona_people, silkhead_people):
        pid = ppl["id"]
        seen_zero = False
        pos_sum = 0.0
        for tid, w in ppl["tiers"]:
            wf = float(w)
            if wf == 0.0:
                seen_zero = True
            else:
                assert not seen_zero, f"{pid}: positive tier '{tid}' appears after 0.0-share tier!"
                pos_sum += wf
            assert tid in ppl["tier_labels"], f"{pid}: missing tier_label for '{tid}'"
            for sk, smap, cmods in (("male", m_map, core_m_mods), ("female", f_map, core_f_mods)):
                outf = ppl["outfits"][sk][tid]
                mods_u = set(outf.get("mods") or [])
                if "mod_legs_frog" in mods_u:
                    # Enforce digitigrade frog-leg safety: ZERO closed `legged=True` pants or closed boots!
                    if "legs" in outf:
                        leg_it = smap[outf["legs"]]
                        assert not leg_it.get("legged", False), f"{pid}.{tid}.{sk}: closed legged=True pants over mod_legs_frog!"
                        assert leg_it.get("digitigrade", False), f"{pid}.{tid}.{sk}: legs piece missing digitigrade=True!"
                    if "feet" in outf:
                        ft_it = smap[outf["feet"]]
                        assert ft_it.get("digitigrade", False), f"{pid}.{tid}.{sk}: closed boot over mod_legs_frog!"
                if ("mod_head_frog" in mods_u or "mod_head_beaked" in mods_u) and "head" in outf:
                    hd_it = smap[outf["head"]]
                    assert hd_it.get("fits_beast", False), f"{pid}.{tid}.{sk}: headgear '{outf['head']}' missing fits_beast=True!"
                    assert not hd_it.get("covers_face", False), f"{pid}.{tid}.{sk}: headgear covers_face=True over beast snout/beak!"
                for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                    gid = outf.get(sl)
                    if gid:
                        assert gid in smap and smap[gid]["slot"] == sl, f"{pid}.{tid}.{sk}.{sl} invalid GID '{gid}'"
                for mid in mods_u:
                    assert (mid in smap and smap[mid]["slot"] == "mods") or (mid in cmods), (
                        f"{pid}.{tid}.{sk} unknown mod '{mid}'"
                    )
                for hk, prid in (outf.get("hold") or {}).items():
                    assert prid in known_props, f"{pid}.{tid}.{sk}.hold.{hk} unknown prop '{prid}'"
                    assert known_props[prid]["hand"] == hk, (
                        f"{pid}.{tid}.{sk}.hold.{hk} hand mismatch for '{prid}' (expected {known_props[prid]['hand']})"
                    )
        assert abs(pos_sum - 1.0) < 1e-9, f"{pid}: positive shares sum to {pos_sum} != 1.0"

    return {
        "avg_garment_only_kb": round(avg_garment_only_kb, 1),
        "avg_all_items_kb": round(avg_all_items_kb, 1),
    }


def main() -> None:
    t0 = time.perf_counter()

    print(">>> [1/4] Synthesizing 1K PBR textures & sculpting `mod_head_beaked` + 2 `skin_kor_*` 1K masks (M & F)...")
    beak_tex_pack = _synthesize_beaked_1k_textures()
    skin_detail_tiles = {
        "toad": _synthesize_skin_detail_tile_1k("toad"),
        "hoar": _synthesize_skin_detail_tile_1k("hoar"),
    }
    beak_m = build_mod_head_beaked_for_body("mpfb_male", beak_tex_pack)
    beak_f = build_mod_head_beaked_for_body("mpfb_female", beak_tex_pack)
    skins_m = build_korona_skin_masks_for_body("mpfb_male", skin_detail_tiles)
    skins_f = build_korona_skin_masks_for_body("mpfb_female", skin_detail_tiles)
    print("  [MODS OK] mod_head_beaked (M+F) + skin_kor_toad_parotoid_mottle (M+F) + skin_kor_hoar_cryo_veins (M+F) built.")

    print(">>> [2/4] Sculpting & baking all 10 Korona & Silkhead 1K PBR Hand Props...")
    with lib.cultural_motif_scope(KS_HEX, KS_PATTERNS, custom_fn=custom_ks_motif):
        props_list = build_all_10_props()
    print(f"  [PROPS OK] {len(props_list)} props written to godot/data/characters/pieces/props/.")

    shard_order = ("kor_a_m", "kor_a_f", "kor_b_m", "kor_b_f", "sh_m", "sh_f")
    print(f">>> [3/4] Compiling 178 M+F 1K PBR Garments across ProcessPoolExecutor(max_workers=6)...")
    shard_results: Dict[str, List[Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=6) as pool:
        futs = {pool.submit(_compile_garment_shard, sid): sid for sid in shard_order}
        for fut in as_completed(futs):
            sid, sitems = fut.result()
            shard_results[sid] = sitems
            print(f"  [SHARD DONE] {sid}: {len(sitems)} pieces compiled.")

    male_items = [beak_m] + skins_m + shard_results["kor_a_m"] + shard_results["kor_b_m"] + shard_results["sh_m"]
    female_items = [beak_f] + skins_f + shard_results["kor_a_f"] + shard_results["kor_b_f"] + shard_results["sh_f"]

    korona_people = build_korona_people_entry()
    silkhead_people = build_silkhead_people_entry()

    print(">>> [4/4] Running strict PBR, <350 KB, zero-metal, snout/digitigrade & manifest schema verification...")
    kb_stats = verify_all_w9b_outputs(male_items, female_items, props_list, korona_people, silkhead_people)
    elapsed = time.perf_counter() - t0

    out_manifest = gnat.write_culture_manifest(
        culture_id="korona_tribes",
        people_entry=korona_people,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="z_korona_silkhead",
    )
    # Enrich `z_korona_silkhead_manifest.json` with `"peoples": [korona_people, silkhead_people]` so BOTH net-new
    # peoples live cleanly in our single isolated manifest while remaining 100% compatible with `merge_native_overlay.py`!
    manifest_doc = json.loads(out_manifest.read_text(encoding="utf-8"))
    manifest_doc["peoples"] = [korona_people, silkhead_people]
    manifest_doc["avg_garment_only_kb"] = kb_stats["avg_garment_only_kb"]
    out_manifest.write_text(json.dumps(manifest_doc, indent=1), encoding="utf-8", newline="\n")

    print(
        f"[WAVE W9B COMPLETE] {len(male_items)}M + {len(female_items)}F items "
        f"(garment avg={kb_stats['avg_garment_only_kb']} KB, overall avg={kb_stats['avg_all_items_kb']} KB < 350 KB), "
        f"{len(props_list)} props, 2 peoples ('korona_tribes', 'silkhead') -> {out_manifest}"
    )


if __name__ == "__main__":
    main()
