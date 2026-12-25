#!/usr/bin/env python3
"""Godot-Native Eternal State (`eternian`), Farport Overseas Visitors & Battered Isle Exiles (`battered_isle`)
Complete 1K PBR + `UV2` Beveled Wardrobe Suite (`godot/tools/godot_native_garments/eternian_native.py`).

Implements:
  1. `"eternian"` ("The Eternal State" — 41 M+F Tiers: 34 positive-share crowd tiers summing to exact
     `Decimal("1.000000")` + 7 `0.0`-share Sovereigns/Heroes/PC strictly LAST; ZERO legacy v1 items left):
       - STRICT `0%` RED BAN on all garments & armor (`#9e2424` purged across all patterns & 1K atlases).
       - STRICT `0%` SUN-RAYS (ancestor-disc halos `3-12` octagonal discs, Deco organ-piers & oculus rings only).
       - `100%` CLOSED HORIZONTAL EYES on all ancestor masks, pauldrons, medallions & Withdrawn proxy porcelain
         masks (`_eternian_script_svg.py:draw_closed_eye_medallion_pil`).
       - `0%` SENGOKU / NINJA PLACEHOLDERS (`msh_eternian_katana`, `msh_ninja_katana`, `msh_eternian_yumi`,
         `msh_eternian_*_tate` retired from `hold`; equipped with Subagent E1 Deco-Gothic / Qing-Song arms +
         preserved `etno_*` 13 props).
       - Expanded 72-sign Eternian + `sã-ma` calligraphy (`draw_eternian_board_pil`, `scheme="garment_gold"` or
         `"garment_white"`, sampled un-mirrored at `1.0 - u`).
       - Complete Caste & Regional Visual Hierarchy: True Heirs (`sanctum`), Withdrawn Porcelain Proxies,
         Six Ministries & Censorate (`ministries`), Porcelain/Alabaster/Hayrant/Farport Armies, Canal/Kiln/Tone/
         Glazier/Matok Guilds, Farside Kelpers & Goat-Wrack Herders, and Farport `Ma-gè` Overseas Visitors!
  2. `"battered_isle"` ("Battered Isle Exiles (Bè-tõ-pò)" — 8 M+F Tiers: 6 Regular summing to exact
     `Decimal("1.000000")` + 2 `0.0`-share Heroes/PC strictly LAST, prefix `bti_{m,f}_*`):
       - Explicit Anti-Sanctum Inversion (*"No Mask Above the Door, No Chalk Upon the Cheek"*):
         `100%` bare unpainted faces (`covers_face=False` on all 8 tiers!), open-eyed carved driftwood ship-
         figurehead badges & gorgets, washed sea-indigo/storm-slate stripped Eternian coats with visible ripped-off
         *bufu* ghost-stitch squares, oiled `soundseal` storm-skins, and rustproof cupronickel (`Paktong` / `Cu-Ni`)
         brigandines, scale aprons & `90s` cliff-hoist chain harnesses (`0` closed-eye masks, `0` cheek-chalk,
         `0` Heirs' gold, `0` cyan Calling strips!).

STRICT ISOLATION:
  - Emits ONLY `godot/tools/godot_native_garments/out/eternian_manifest.json` (`"people": people_eternian`,
    `"peoples": [people_eternian, people_battered_isle]`, preserving existing 13 `etno_*` props) and
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/{etn_*,bti_*}` `.glb` + `.gshapes.bin`.
  - Does NOT touch `core/charactermodels/*`, `comments.json`, `z_heroes_ogadei_jona_dawron_stefania_manifest.json`,
    or run `merge_native_overlay.py`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
import copy
from decimal import Decimal
import io
import json
import math
import struct
import sys
import time
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_TOOLS_DIR = HERE.parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

for _p in (str(HERE), str(GODOT_TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _eternian_script_svg import draw_closed_eye_medallion_pil, draw_eternian_board_pil  # noqa: E402
import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import limb_tube, full_gloves, trousers  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crown_band, brim, conical_hat, tower_hat, crest, fan  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# Forbidden Sengoku / Ninja legacy prop placeholders (100% retired from all `hold` dicts!)
FORBIDDEN_LEGACY_PROPS = {
    "msh_eternian_katana",
    "msh_ninja_katana",
    "msh_eternian_yumi",
    "msh_eternian_hand_shield_tate",
    "msh_eternian_rectangular_tate",
    "msh_eternian_rounded_top_tate",
    "msh_eternian_kanabo",
    "msh_eternian_broad_standing_tate",
    "msh_eternian_crest_tate",
}

# Parallel Subagent E1 canonical Eternian, Farport, Farside & Battered Isle prop hands
PARALLEL_E1_PROP_HANDS: Dict[str, Tuple[str, ...]] = {
    "etn_sanctum_jian":                     ("R",),
    "etn_sanctum_jian_sheath":              ("L",),
    "etn_canal_peidao":                     ("R",),
    "etn_canal_peidao_sheath":              ("L",),
    "etn_stepped_pier_halberd":             ("R",),
    "etn_alabaster_tracery_pavise":         ("L",),
    "etn_censor_iron_mace":                 ("R",),
    "etn_clock_escapement_rod":             ("R",),
    "etn_closed_eye_hex_shield":            ("L",),
    "etn_porcelain_oculus_buckler":         ("L",),
    "etn_valley_null_lance":                ("R",),
    "etn_quarantine_lead_mantlet":          ("L",),
    "etn_song_repeating_crossbow":          ("R",),
    "etn_farside_octopus_gaff":             ("R",),
    "etn_farport_seal_pike":                ("R",),
    "etn_calling_tuning_stave":             ("R",),
    "etn_withdrawn_screen_stave":           ("R",),
    "etn_pneumatic_brass_capsule":          ("R", "L"),
    "etn_mulberry_register_and_brush":      ("R", "L"),
    "lux_pyrometric_glaze_tongs":           ("R",),
    "etn_celadon_tea_cup":                  ("R", "L"),
    "etn_tone_champagne_flute":             ("R", "L"),
    "farport_visitor_nacre_click_cylinder": ("R", "L"),
    "farside_dried_wineweed_kelp_roll":     ("R", "L"),
    "battered_uncensored_broadsheet":       ("R", "L"),
    "battered_dike_grapple_hook":           ("R", "L"),
    "battered_cupronickel_cutlass":         ("R",),
    "stf_stefania_true_heir_nodachi":       ("R",),
}


# ===========================================================================================================
# 1. PALETTES, ZERO-RED SANITIZER & ON-DISK CULTURAL PATTERN BINDINGS
# ===========================================================================================================
PALETTE_HEX: Dict[str, str] = {
    # --- ETERNAL STATE (`eternian` — STRICT 0% RED!) ---
    "etn_state_black":    "#141416",  # Matte State Black ministry & censorate silk/wool
    "etn_obsidian":       "#0d0f14",  # Mirror-gloss black urushi lacquer
    "etn_charcoal":       "#232730",  # Garrison & courier charcoal-slate twill
    "etn_gunmetal":       "#3c4350",  # Sanctum Veil-Stalker & Withdrawn gunmetal alloy
    "etn_ash_slate":      "#5a626e",  # Oiled lead-canvas & auxiliary kozane grey
    "etn_silver":         "#ccd2dc",  # Brushed Sanctum silver & Hayrant crampon steel
    "etn_porcelain":      "#f0ede4",  # Lux kaolin white porcelain & Withdrawn proxy mask
    "etn_alabaster":      "#eae1cd",  # Veined Corpus alabaster & mulberry census paper
    "etn_buffbrick":      "#d4c5a8",  # Canal-core pale buff brick & sunboll cotton
    "etn_silt_tan":       "#9b8a6c",  # Matok dam-basin semiarid silt duster
    "etn_bark_oat":       "#c8b896",  # Hayrant *attus* elm-bark cloth
    "etn_celadon":        "#7da88b",  # Canonical Lux celadon glaze & Sanctum silk (#7da88b)
    "etn_celadon_hi":     "#a4ccb0",  # Luminous celadon-jade highlight
    "etn_sanctum_teal":   "#1a4d54",  # Canonical True Heir deep Sanctum teal silk (#1a4d54)
    "etn_pine_urushi":    "#1c352d",  # Tone cured black-green pine urushi lacquer
    "etn_state_green":    "#3b8256",  # Eternal State seal & ancestor-rim green
    "etn_shutter_blue":   "#5d7888",  # Canal-town slate-blue barge cloth
    "etn_hayrant_indigo": "#2b3d59",  # Hayrant *Utari* slate-indigo fretwork
    "etn_lapis":          "#1f5898",  # Sarcophagus War-Archon lapis enamel
    "etn_bronze_orange":  "#d87a38",  # Canonical True Heir geometric embroidery (#d87a38, orange-bronze, 0% red!)
    "etn_bronze":         "#8c6a38",  # Cast Deco-Gothic tracery & mullion bronze
    "etn_dark_bronze":    "#5e4726",  # Patinated censer & auxiliary stud bronze
    "etn_verdigris":      "#4c8472",  # Anker-Clock & Farport weathered verdigris copper
    "etn_brass":          "#bfa84a",  # Pneumatic-capsule & toll-broker brass
    "etn_ochre":          "#cf9c30",  # Mid-rank examined magistrate & proxy ochre-gold
    "etn_saffron":        "#dfa82c",  # Grand Scroll-Inquisitor saffron-gold damask
    "etn_imp_yellow":     "#e8b828",  # Imperial sumptuary yellow
    "etn_gold":           "#dfb038",  # 24k True Heir & Goff-scale Sanctum gold
    "etn_gold_hi":        "#f5d978",  # Specular 24k gold highlight
    "etn_calling_cyan":   "#6ff2ff",  # Canonical #6ff2ff True Heir Calling visor & relay core
    "etn_kelp_oil":       "#1e1c12",  # Farside salt-crusted oiled landkelp leather
    "etn_corallime":      "#e8e1d2",  # Farside calcined spray-corallime
    "etn_kelpgoat":       "#cbc5b6",  # Shaggy salt-bleached kelpgoat wool fleece
    "etn_wrack_olive":    "#3b3a22",  # Dried Farside wineweed-kelp & wrack cordage (0% red!)
    # Farport Overseas Visitors (`ma-gè` quarter — pelagic oil-silk, nacre-shell, sea-ivory, kelp-lacquer)
    "etn_pelagic_teal":   "#163d4a",  # Deep abyssal pelagic oil-silk
    "etn_pelagic_cyan":   "#2e7b88",  # Bioluminescent outer-ocean current silk
    "etn_nacre_pearl":    "#e6ece8",  # Iridescent mother-of-pearl nacre lamellar scale
    "etn_nacre_rosefree": "#b8dcd4",  # Sea-foam green-aqua nacre iridescence (0% red!)
    "etn_sea_ivory":      "#dfd8c4",  # Carved pelagic cetacean/sea-ivory click-cylinder & crown
    "etn_kelp_lacquer":   "#18261e",  # Mirror-gloss outer-sea kelp-lacquer

    # --- BATTERED ISLE EXILES (`battered_isle` — 0% Heirs' Gold, 0% Cyan, 0% Masks/Chalk!) ---
    "bti_sea_indigo":     "#263b58",  # Washed & overdyed sea-indigo stripped Eternian coat
    "bti_indigo_faded":   "#445a78",  # Sun- & salt-faded rim-terrace indigo cotton
    "bti_ghost_patch":    "#1b2a40",  # Darker unbleached ghost-square where *bufu* badge was ripped off
    "bti_storm_slate":    "#434d59",  # Nine-Hull Syndicate storm-slate fulled sea-wool
    "bti_sail_black":     "#1d2126",  # Tan-bark & tarred blockade-lugger black sailcloth
    "bti_soundseal":      "#2c2822",  # Waterproof oiled *soundseal* storm-skin
    "bti_scorched_hide":  "#3b2b22",  # Crucible-Terrace scorched foundry seal-hide
    "bti_scoria_dark":    "#342422",  # Oxidized dark scoria & coal-coke soot
    "bti_cupronickel":    "#bcc6cc",  # Gleaming rustproof `nickel=180` cupronickel / Paktong plate
    "bti_nickel_steel":   "#8c97a0",  # Hammered marine nickel-steel hoist-chain & brigandine
    "bti_verdigris_ni":   "#4a7a6e",  # Salt-patinated copper-nickel syndicate trim
    "bti_driftwood":      "#8c7a64",  # Salt-silvered *ironkneepodocarp* & tsunami-driftwood figurehead
    "bti_hemp_rope":      "#b8a684",  # Unbleached hemp hawser, frayed stitch & rag chart-paper
    "bti_spider_cream":   "#e6dfd0",  # Smuggled untaxed Spider-Lake gossamer-silk lining
    "bti_ink_gall":       "#181c26",  # Free Block-Press walnut-soot printing ink
}

PATTERN_MAP: Dict[str, str] = {
    "etn_p_maze_rank":   "eternian/circuit-maze-rank",
    "etn_p_maze":        "eternian/circuit-maze",
    "etn_p_maze_b":      "eternian/circuit-maze.b",
    "etn_p_maze_c":      "eternian/circuit-maze.c",
    "etn_p_ancestors":   "eternian/closed-eye-ancestor-damask",
    "etn_p_frieze":      "eternian/face-frieze",
    "etn_p_fish_scale":  "eternian/fish-scale-court",
    "etn_p_screen":      "eternian/screen-pierced",
    "etn_p_screen_col":  "eternian/screen-pierced-collar",
    "etn_p_sign":        "eternian/sign",
    "etn_p_nacre":       "nacre/abalone-iridescent",
    "bti_p_basket":      "common/basket-coil",
    "bti_p_reed":        "reedlake/reed-lattice",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def sanitize_zero_red_srgb01(rgb01: np.ndarray) -> np.ndarray:
    """Purge ALL red/crimson/maroon/terracotta texels (`#9e2424` etc.) from `eternian` sRGB [0..1] arrays,
    remapping warm-red pixels cleanly into canonical bronze-orange / burnished gold (`G >= 0.68 * R`) with
    extra safety margin so even JPEG Q95 4:2:0 chroma subsampling produces 0 red pixels!
    """
    out = rgb01.copy()
    r = out[..., 0]
    g = out[..., 1]
    b = out[..., 2]
    warm_red = (r > 0.16) & (r > 1.62 * np.maximum(g, 0.012)) & (r > 1.38 * np.maximum(b, 0.012))
    if warm_red.any():
        out[..., 1] = np.where(warm_red, np.maximum(g, r * 0.72), g)
        out[..., 2] = np.where(warm_red, np.minimum(b, r * 0.30), b)
    return out


def count_red_pixels_srgb01(rgb01: np.ndarray) -> int:
    r = rgb01[..., 0]
    g = rgb01[..., 1]
    b = rgb01[..., 2]
    return int(((r > 0.22) & (r > 1.85 * np.maximum(g, 0.015)) & (r > 1.60 * np.maximum(b, 0.015))).sum())


# Verify & fallback-resolve pattern map keys safely
def _init_verified_pattern_map() -> Dict[str, str]:
    out: Dict[str, str] = {}
    for k, rel in PATTERN_MAP.items():
        ap = lib.lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if ap is not None:
            out[k] = rel
        elif k == "etn_p_nacre":
            # Fallback to fish-scale-court if nacre directory uses different stem
            out[k] = "eternian/fish-scale-court"
    return out


VERIFIED_PATTERNS: Dict[str, str] = _init_verified_pattern_map()
gnat.register_palette(PALETTE_HEX)


@contextmanager
def eternian_bti_pbr_scope():
    """Register palettes, sanitize all Eternian pattern sheets against `#9e2424` on load, and enable
    per-Part `custom_pbr_fn(sh_h, W)` 1K PBR synthesis with strict 0%-Red enforcement on `eternian`!
    """
    orig_synth = gnat.synthesize_godot_native_pbr_atlas
    orig_pat_loader = gnat.load_pattern_pbr

    def _zero_red_pat_loader(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
        res = lib.lfs_load_pattern_pbr(rel_path, size=size)
        if res is not None and rel_path.startswith("eternian/"):
            srgb = np.power(np.clip(res["albedo_lin"], 0.0, 1.0), 1.0 / 2.2)
            srgb_clean = sanitize_zero_red_srgb01(srgb)
            res = dict(res)
            res["albedo_lin"] = np.power(np.clip(srgb_clean, 0.0, 1.0), 2.2).astype(np.float32)
        return res

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        if culture == "eternian":
            s_in = np.power(np.clip(base_albedo_lin, 0.0, 1.0), 1.0 / 2.2)
            base_albedo_lin = np.power(np.clip(sanitize_zero_red_srgb01(s_in), 0.0, 1.0), 2.2).astype(np.float32)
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
        em_accum: Optional[np.ndarray] = None
        em_peak = float(em_factor[0]) if (em_tex01 is not None and em_factor) else 0.0
        if em_tex01 is not None and em_peak > 0.0:
            em_accum = em_tex01.astype(np.float32) * em_peak

        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[..., Any]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                def _fit_h(arr: np.ndarray) -> np.ndarray:
                    a = arr.astype(np.float32)
                    if a.shape[0] == sh_h:
                        return a
                    idx_y = np.linspace(0, a.shape[0] - 1, sh_h, dtype=int)
                    return a[idx_y]
                alb[y0:y0 + sh_h] = np.clip(_fit_h(res["albedo_lin"]), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(_fit_h(res["roughness"]), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(_fit_h(res["metallic"]), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * _fit_h(res["ao"]), 0.24, 1.0)
                c_nrm = gnat._sobel_height_to_normal(
                    _fit_h(res["height"]), strength=float(res.get("normal_strength", 3.4))
                )
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(
                    nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.86))
                )
                if res.get("emissive_lin") is not None:
                    if em_accum is None:
                        em_accum = np.zeros((H, W, 3), dtype=np.float32)
                    em_part = _fit_h(res["emissive_lin"])
                    em_accum[y0:y0 + sh_h] = em_part
                    em_peak = max(em_peak, float(em_part.max()))
            y0 = min(H - 1, y0 + sh_h)

        if culture == "eternian":
            srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
            alb = np.power(np.clip(sanitize_zero_red_srgb01(srgb), 0.0, 1.0), 2.2).astype(np.float32)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = gnat._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi
            if em_accum is not None and em_peak > 1e-4:
                em_tex01 = np.clip(em_accum / em_peak, 0.0, 1.0)
                em_factor = [round(em_peak, 4)] * 3
                meta["has_emissive"] = True

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    def _custom_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        H_m, W_m = max(int(h), 1), max(int(w), 1)
        yy, xx = np.mgrid[0:H_m, 0:W_m]
        u = (xx + 0.5) / W_m
        v = (yy + 0.5) / H_m
        if base == "etn_ainu_fret":
            img = np.broadcast_to(np.asarray(bg, dtype=np.float64), (H_m, W_m, 3)).copy()
            nx = max(2.0, round(3.4 * max(aspect, 0.5)))
            gu = ((u * nx) % 1.0 - 0.5) * 2.0
            gv = (v - 0.5) * 2.0
            rail = (np.abs(gv) > 0.76) & (np.abs(gv) < 0.90)
            r1 = np.hypot(gu - 0.40, gv)
            r2 = np.hypot(gu + 0.40, gv)
            th1 = np.arctan2(gv, gu - 0.40)
            th2 = np.arctan2(gv, gu + 0.40)
            sp1 = (r1 < 0.52) & (np.abs((r1 * 4.5 + th1 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.16)
            sp2 = (r2 < 0.52) & (np.abs((r2 * 4.5 - th2 / (2.0 * math.pi)) % 1.0 - 0.5) < 0.16)
            ayus = (np.abs(np.abs(gu) + np.abs(gv) * 0.85 - 0.55) < 0.10)
            img[rail | sp1 | sp2 | ayus] = fg
            return np.clip(img, 0.0, 1.0)
        if base == "etn_wright_block":
            img = np.broadcast_to(np.asarray(bg, dtype=np.float64), (H_m, W_m, 3)).copy()
            nx = max(3.0, round(4.5 * max(aspect, 0.5)))
            ny = max(2.0, round(2.5 / max(aspect, 0.5)))
            gu = ((u * nx) % 1.0 - 0.5) * 2.0
            gv = ((v * ny) % 1.0 - 0.5) * 2.0
            sq1 = (np.maximum(np.abs(gu), np.abs(gv)) > 0.70) & (np.maximum(np.abs(gu), np.abs(gv)) < 0.88)
            sq2 = (np.maximum(np.abs(gu), np.abs(gv)) > 0.22) & (np.maximum(np.abs(gu), np.abs(gv)) < 0.40)
            cr = (np.abs(gu) < 0.10) | (np.abs(gv) < 0.10)
            img[sq1 | sq2 | cr] = fg
            return np.clip(img, 0.0, 1.0)
        return None

    with lib.cultural_motif_scope(PALETTE_HEX, VERIFIED_PATTERNS, custom_fn=_custom_motif):
        gnat.load_pattern_pbr = _zero_red_pat_loader
        gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
        try:
            yield
        finally:
            gnat.synthesize_godot_native_pbr_atlas = orig_synth
            gnat.load_pattern_pbr = orig_pat_loader


# ===========================================================================================================
# 2. 1K PIL CALLIGRAPHY, CLOSED-EYE MEDALLIONS, BUFU SQUARES & BÈ-TÕ-PÒ INVERSION ARTWORK
# ===========================================================================================================
def make_bufu_robe_pbr_fn(
    bg_hex: str,
    trim_hex: str,
    rank_turns: int,
    signs: Sequence[str],
    scheme: str = "garment_gold",
    with_closed_eye_medallion: bool = False,
    goff_scales: bool = False,
    brocade_metal: float = 0.22,
    base_rough: float = 0.42,
) -> Callable[[int, int], Dict[str, Any]]:
    """Build 1K PBR atlas callback for Qing-Deco *bufu* robes & Sanctum vestments:
      - Renders un-mirrored (`1.0 - u`) 72-sign Eternian stoles & `rank_turns` (1..9) circuit-maze *bufu* chest/back squares
      - Optional closed-eye octagonal ancestor medallion (`draw_closed_eye_medallion_pil`, 100% closed slits, 0% sun-rays!)
      - Optional Bruce Goff stamped fish-scale shingle relief!
    """
    bg_srgb = tuple(int(bg_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    tr_srgb = tuple(int(trim_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 16)
        im = Image.new("RGB", (W, H_c), bg_srgb)
        hm = Image.new("L", (W, H_c), 108)
        dr = ImageDraw.Draw(im)
        hd = ImageDraw.Draw(hm)

        # Hem & collar geometric borders
        hem_y = int(H_c * 0.88)
        col_y = int(H_c * 0.08)
        dr.rectangle([0, hem_y, W, H_c], fill=tr_srgb)
        hd.rectangle([0, hem_y, W, H_c], fill=185)
        dr.rectangle([0, 0, W, col_y], fill=tr_srgb)
        hd.rectangle([0, 0, W, col_y], fill=185)

        # Front (`cx = 0.50*W` on `torso_tube`? Wait: on `torso_tube`, `an=0` is back `+Y` and `an=pi` (`u=0.50`) is front `-Y`!)
        # Let's place *bufu* squares on BOTH front (`u = 0.50`) and back (`u = 0.0 / 1.0` -> `u = 0.50` front + `u = 0.0` wrapped,
        # plus vertical 72-sign stoles flanking front midline `u = 0.41` and `u = 0.59`)!
        sq_w = max(24, int(W * 0.13))
        sq_h = max(20, int(H_c * 0.26))
        cy_sq = int(H_c * 0.34)
        for cx_sq in (int(W * 0.50),):
            x0, y0, x1, y1 = cx_sq - sq_w // 2, cy_sq - sq_h // 2, cx_sq + sq_w // 2, cy_sq + sq_h // 2
            dr.rectangle([x0, y0, x1, y1], fill=(18, 20, 24), outline=tr_srgb, width=max(2, sq_w // 18))
            hd.rectangle([x0, y0, x1, y1], fill=150, outline=215, width=max(2, sq_w // 18))
            n_r = max(1, min(9, int(rank_turns)))
            for rk in range(1, n_r + 1):
                ins_x = int((sq_w * 0.44) * (rk / float(n_r + 1)))
                ins_y = int((sq_h * 0.44) * (rk / float(n_r + 1)))
                if x1 - ins_x > x0 + ins_x + 2 and y1 - ins_y > y0 + ins_y + 2:
                    dr.rectangle([x0 + ins_x, y0 + ins_y, x1 - ins_x, y1 - ins_y], outline=tr_srgb, width=1)
                    hd.rectangle([x0 + ins_x, y0 + ins_y, x1 - ins_x, y1 - ins_y], outline=205, width=1)
            if with_closed_eye_medallion:
                rad_m = min(sq_w, sq_h) * 0.30
                draw_closed_eye_medallion_pil(
                    dr, hd, float(cx_sq), float(cy_sq), rad_m,
                    rim_rgb=tr_srgb, face_rgb=(236, 234, 226), slit_rgb=(20, 20, 22), h_val=232,
                )

        if signs:
            st_w = max(18, int(W * 0.055))
            st_y0, st_y1 = int(H_c * 0.18), int(H_c * 0.80)
            for sx_c in (int(W * 0.38), int(W * 0.62)):
                draw_eternian_board_pil(
                    dr, hd, signs,
                    (sx_c - st_w // 2, st_y0, sx_c + st_w // 2, st_y1),
                    direction="v", scheme=scheme, h_val=220, fill_bg=False,
                )

        # Flip horizontally (`[:, ::-1]`) so clockwise `torso_tube` UVs render 100% UN-MIRRORED from the front!
        srgb_arr = (np.asarray(im, dtype=np.float32)[:, ::-1, :] / 255.0)
        srgb_arr = sanitize_zero_red_srgb01(srgb_arr)
        hgt = (np.asarray(hm, dtype=np.float32)[:, ::-1] / 255.0)

        v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        if goff_scales:
            cu = (u * 28.0 + 0.5 * (np.floor(v * 14.0) % 2.0)) % 1.0
            rv = (v * 14.0) % 1.0
            sc_d = np.hypot((cu - 0.5) * 1.9, rv)
            rim_s = np.abs(sc_d - 0.85) < 0.09
            hgt = np.clip(hgt * 0.65 + np.where(rim_s, 0.16, 0.34 * (1.0 - 0.4 * sc_d)), 0.0, 1.0)
        else:
            weave = 0.5 + 0.5 * np.sin(u * 140.0) * np.cos(v * 140.0)
            hgt = np.clip(hgt + 0.06 * (weave - 0.5), 0.0, 1.0)

        is_emboss = hgt > 0.62
        alb_lin = np.power(np.clip(srgb_arr, 0.0, 1.0), 2.2).astype(np.float32)
        rgh = np.where(is_emboss, max(0.20, base_rough - 0.16), base_rough).astype(np.float32)
        met = np.where(is_emboss, brocade_metal, 0.06 if goff_scales else 0.0).astype(np.float32)
        ao = np.clip(0.84 + 0.16 * hgt, 0.65, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao}

    return _fn


def make_closed_eye_mask_pbr_fn(
    face_hex: str = "#f0ede4",
    rim_hex: str = "#dfb038",
    is_metal: bool = False,
    calling_cyan_slit: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """1K PBR callback for `solidify_plate_grid` facial masks (`u in [0.0..0.50]` is outer face, `u = 0.25` midline):
    Enforces 100% CLOSED HORIZONTAL EYELID SLITS (`0` open eye holes!) or `#6ff2ff` horizontal Calling visor seam!
    """
    f_rgb = tuple(int(face_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    r_rgb = tuple(int(rim_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 16)
        im = Image.new("RGB", (W, H_c), f_rgb)
        hm = Image.new("L", (W, H_c), 145)
        dr = ImageDraw.Draw(im)
        hd = ImageDraw.Draw(hm)

        # Outer face center sits at `cx = 0.25 * W`
        cx = 0.25 * W
        # Forehead closed-eye Sanctum seal medallion
        draw_closed_eye_medallion_pil(
            dr, hd, cx, H_c * 0.19, min(W * 0.045, H_c * 0.11),
            rim_rgb=r_rgb, face_rgb=f_rgb, slit_rgb=(20, 20, 22), h_val=225,
        )
        lw_slit = max(3, int(round(H_c * 0.028)))
        ey = int(H_c * 0.40)
        if calling_cyan_slit:
            # Continuous horizontal `#6ff2ff` True Heir Calling visor seam!
            x0_s, x1_s = int(W * 0.12), int(W * 0.38)
            dr.rectangle([x0_s, ey - lw_slit, x1_s, ey + lw_slit], fill=(111, 242, 255))
            hd.rectangle([x0_s, ey - lw_slit, x1_s, ey + lw_slit], fill=85)
        else:
            # Two serene CLOSED horizontal eyelid slits + gentle upper-lid arch (`0` open pupils!)
            for sgn in (-1.0, 1.0):
                ex = cx + sgn * (W * 0.068)
                ew = W * 0.040
                dr.line([(ex - ew, ey), (ex + ew, ey)], fill=(20, 20, 22), width=lw_slit)
                hd.line([(ex - ew, ey), (ex + ew, ey)], fill=65, width=lw_slit)
                dr.line([(ex - ew, ey - lw_slit), (ex + ew, ey - lw_slit)], fill=r_rgb, width=max(1, lw_slit // 2))
        # Calm nose bridge & sealed horizontal mouth slit
        dr.line([(cx, int(H_c * 0.28)), (cx, int(H_c * 0.58))], fill=r_rgb, width=max(2, lw_slit // 2))
        hd.line([(cx, int(H_c * 0.28)), (cx, int(H_c * 0.58))], fill=200, width=max(2, lw_slit // 2))
        my = int(H_c * 0.73)
        mw = W * 0.036
        dr.line([(cx - mw, my), (cx + mw, my)], fill=(20, 20, 22), width=max(2, lw_slit - 1))
        hd.line([(cx - mw, my), (cx + mw, my)], fill=75, width=max(2, lw_slit - 1))

        srgb_arr = sanitize_zero_red_srgb01(np.asarray(im, dtype=np.float32) / 255.0)
        hgt = np.asarray(hm, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb_arr, 0.0, 1.0), 2.2).astype(np.float32)

        is_cyan = (srgb_arr[..., 1] > 0.85) & (srgb_arr[..., 2] > 0.90) & calling_cyan_slit
        rgh = np.full((H_c, W), 0.21 if is_metal else 0.14, dtype=np.float32)
        met = np.full((H_c, W), 0.94 if is_metal else 0.02, dtype=np.float32)
        out: Dict[str, Any] = {
            "albedo_lin": alb_lin,
            "roughness": rgh,
            "metallic": np.where(is_cyan, 0.0, met).astype(np.float32),
            "height": hgt,
            "ao": np.clip(0.75 + 0.25 * hgt, 0.55, 1.0).astype(np.float32),
            "normal_strength": 3.5,
        }
        if calling_cyan_slit:
            c_cyn = lin_c("#6ff2ff")
            out["emissive_lin"] = np.where(is_cyan[..., None], c_cyn[None, None, :] * 2.6, 0.0).astype(np.float32)
        return out

    return _fn


def make_bti_ripped_bufu_coat_pbr_fn(
    coat_hex: str = "#263b58",
    ghost_hex: str = "#1b2a40",
    stitch_hex: str = "#b8a684",
    trim_hex: str = "#434d59",
    with_cupronickel_plates: bool = False,
    with_latin_sama_print: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """1K PBR callback for Battered Isle (`Bè-tõ-pò`) stripped Eternian coats:
      - Prominent darker unbleached Ghost Square on chest (`u = 0.50` after un-mirroring) with frayed hemp
        perimeter stitches & diagonal knife-slash scar where the State *bufu* rank badge was ripped off!
      - Optional riveted rustproof cupronickel (`Cu-Ni`) brigandine plates OR Free-Press `sã-ma` + Latin type!
    """
    c_rgb = tuple(int(coat_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    g_rgb = tuple(int(ghost_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    s_rgb = tuple(int(stitch_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    t_rgb = tuple(int(trim_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 16)
        im = Image.new("RGB", (W, H_c), c_rgb)
        hm = Image.new("L", (W, H_c), 115)
        dr = ImageDraw.Draw(im)
        hd = ImageDraw.Draw(hm)

        # Salt-bleached hem & collar trim
        dr.rectangle([0, int(H_c * 0.89), W, H_c], fill=t_rgb)
        hd.rectangle([0, int(H_c * 0.89), W, H_c], fill=165)

        # Ripped-off *bufu* Ghost Square on chest (`cx = 0.50 * W`)
        sq_w, sq_h = max(26, int(W * 0.13)), max(22, int(H_c * 0.25))
        cx, cy = int(W * 0.50), int(H_c * 0.34)
        x0, y0, x1, y1 = cx - sq_w // 2, cy - sq_h // 2, cx + sq_w // 2, cy + sq_h // 2
        dr.rectangle([x0, y0, x1, y1], fill=g_rgb)
        hd.rectangle([x0, y0, x1, y1], fill=82)
        # Frayed dashed stitch holes around ghost square + diagonal rip-slash!
        for k_s in range(0, sq_w, max(5, sq_w // 9)):
            dr.line([(x0 + k_s, y0), (x0 + k_s + 3, y0 + 2)], fill=s_rgb, width=2)
            dr.line([(x0 + k_s, y1), (x0 + k_s + 3, y1 - 2)], fill=s_rgb, width=2)
            hd.line([(x0 + k_s, y0), (x0 + k_s + 3, y0 + 2)], fill=195, width=2)
        for k_s in range(0, sq_h, max(5, sq_h // 8)):
            dr.line([(x0, y0 + k_s), (x0 + 2, y0 + k_s + 3)], fill=s_rgb, width=2)
            dr.line([(x1, y0 + k_s), (x1 - 2, y0 + k_s + 3)], fill=s_rgb, width=2)
        dr.line([(x0 + 5, y1 - 5), (x1 - 5, y0 + 5)], fill=s_rgb, width=2)
        hd.line([(x0 + 5, y1 - 5), (x1 - 5, y0 + 5)], fill=64, width=3)

        if with_latin_sama_print:
            # Open `sã-ma` ("~bèdò", "~fipò") + forbidden Latin block-letters ("BE-TO-PO") side by side!
            draw_eternian_board_pil(
                dr, hd, ["open", "~bèdò"],
                (int(W * 0.35), int(H_c * 0.56), int(W * 0.46), int(H_c * 0.78)),
                direction="v", scheme="garment_white", h_val=190, fill_bg=False,
            )
            # Bold carved block-bars evoking Free-Press Roman/Latin capitals on right lapel (`0.54..0.63`)
            lx0, ly0 = int(W * 0.55), int(H_c * 0.58)
            for bi_l in range(3):
                by = ly0 + bi_l * max(8, int(H_c * 0.06))
                dr.rectangle([lx0, by, lx0 + 14, by + 3], fill=s_rgb)
                dr.rectangle([lx0, by, lx0 + 3, by + 12], fill=s_rgb)
                dr.rectangle([lx0, by + 10, lx0 + 14, by + 13], fill=s_rgb)

        srgb_arr = np.asarray(im, dtype=np.float32)[:, ::-1, :] / 255.0
        hgt = np.asarray(hm, dtype=np.float32)[:, ::-1] / 255.0
        v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]

        met = np.zeros((H_c, W), dtype=np.float32)
        rgh = np.full((H_c, W), 0.76, dtype=np.float32)
        if with_cupronickel_plates:
            # Riveted rustproof cupronickel (`Cu-Ni`) brigandine flank/rib lames flanking the ripped ghost square!
            in_flank = ((np.abs(u - 0.34) < 0.075) | (np.abs(u - 0.66) < 0.075)) & (v > 0.20) & (v < 0.76)
            lame_seam = ((v * 9.0) % 1.0) < 0.12
            plate_m = in_flank & (~lame_seam)
            ni_srgb = np.array([0.74, 0.78, 0.80], dtype=np.float32)
            srgb_arr = np.where(plate_m[..., None], ni_srgb[None, None, :], srgb_arr)
            hgt = np.where(plate_m, 0.82, hgt).astype(np.float32)
            met = np.where(plate_m, 0.94, 0.0).astype(np.float32)
            rgh = np.where(plate_m, 0.25, rgh).astype(np.float32)

        alb_lin = np.power(np.clip(srgb_arr, 0.0, 1.0), 2.2).astype(np.float32)
        ao = np.clip(0.80 + 0.20 * hgt, 0.60, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao}

    return _fn


def make_open_eyed_figurehead_pbr_fn(
    wood_hex: str = "#8c7a64",
    rim_hex: str = "#bcc6cc",
    is_metal_rim: bool = True,
) -> Callable[[int, int], Dict[str, Any]]:
    """1K PBR callback for Battered Isle OPEN-EYED driftwood & cupronickel ship-figurehead badges/gorgets:
    Wide-open pupilled mariner eyes staring out to sea (inverting Sanctum's closed-eye orthodoxy!).
    """
    w_rgb = tuple(int(wood_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    r_rgb = tuple(int(rim_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 16)
        im = Image.new("RGB", (W, H_c), w_rgb)
        hm = Image.new("L", (W, H_c), 128)
        dr = ImageDraw.Draw(im)
        hd = ImageDraw.Draw(hm)

        cx, cy = W * 0.25, H_c * 0.48
        rad = min(W * 0.14, H_c * 0.36)
        dr.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], fill=r_rgb)
        dr.ellipse([cx - rad * 0.82, cy - rad * 0.82, cx + rad * 0.82, cy + rad * 0.82], fill=w_rgb)
        hd.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], fill=215)
        hd.ellipse([cx - rad * 0.82, cy - rad * 0.82, cx + rad * 0.82, cy + rad * 0.82], fill=165)

        # TWO WIDE-OPEN MARINER EYES WITH CRISP WHITE SCLERA & DARK PUPILS!
        for sgn in (-1.0, 1.0):
            ex, ey = cx + sgn * rad * 0.34, cy - rad * 0.10
            ew, eh = max(4.0, rad * 0.24), max(3.0, rad * 0.16)
            dr.ellipse([ex - ew, ey - eh, ex + ew, ey + eh], fill=(238, 236, 228), outline=(24, 28, 34), width=2)
            pr = max(2.0, eh * 0.62)
            dr.ellipse([ex - pr, ey - pr, ex + pr, ey + pr], fill=(18, 24, 32))
            hd.ellipse([ex - ew, ey - eh, ex + ew, ey + eh], fill=205)
        dr.line([(cx, cy - rad * 0.25), (cx, cy + rad * 0.22)], fill=r_rgb, width=2)
        dr.arc([cx - rad * 0.28, cy + rad * 0.18, cx + rad * 0.28, cy + rad * 0.46], start=10, end=170, fill=(28, 30, 34), width=2)

        srgb_arr = np.asarray(im, dtype=np.float32) / 255.0
        hgt = np.asarray(hm, dtype=np.float32) / 255.0
        is_rim = hgt > 0.80
        alb_lin = np.power(np.clip(srgb_arr, 0.0, 1.0), 2.2).astype(np.float32)
        rgh = np.where(is_rim & is_metal_rim, 0.26, 0.68).astype(np.float32)
        met = np.where(is_rim & is_metal_rim, 0.92, 0.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((H_c, W), 0.92, np.float32)}

    return _fn


# ===========================================================================================================
# 3. LAYER-AUDIT GEOMETRY PRIMITIVES, BONE-WEIGHT STRIPPER & POST-JPEG ZERO-RED GUARANTEE
# ===========================================================================================================
def _sym_head_basis():
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = max(float(np.linalg.norm(b_s - a_s)), 0.16)
    fwd = -bk / max(float(np.linalg.norm(bk)), 1e-9)
    rgt = -left / max(float(np.linalg.norm(left)), 1e-9)
    up_u = up / max(float(np.linalg.norm(up)), 1e-9)
    return a_s, b_s, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, f_crown, x_eye


def build_outside_in_mask_grid(
    f_top: float,
    f_bot: float,
    az_max: float = 0.45 * math.pi,
    rows: int = 16,
    cols: int = 27,
    clearance: float = 0.0190,
    nose_ridge: float = 0.010,
    brow_ridge: float = 0.005,
) -> Tuple[np.ndarray, np.ndarray]:
    """Outside-in raycast facial mask/visor grid immune to MakeHuman oral-cavity bag (`0.038 < r_hit < 0.195`)."""
    a_s, _, up_u, fwd, rgt, h_ab, _, _, _, _, _ = _sym_head_basis()
    hc = a_s + up_u * (0.50 * h_ab)
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    az_vals = np.linspace(-az_max, az_max, cols)
    for ri in range(rows):
        vf = ri / float(max(rows - 1, 1))
        fc = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a_s + up_u * (fc * h_ab)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            r_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_sk = float(r_hit) if (r_hit is not None and 0.038 < r_hit < 0.195) else 0.112
            u_mid = max(0.0, math.cos(az))
            b_rel = brow_ridge * math.exp(-(((vf - 0.18) / 0.10) ** 2)) * (u_mid ** 2.0)
            n_rel = nose_ridge * math.exp(-(((vf - 0.48) / 0.18) ** 2)) * (u_mid ** 5.5)
            chin_taper = -0.004 * max(0.0, (vf - 0.72) / 0.28) * (1.0 - u_mid)
            Q[ri, cj] = c_ax + d_r * (r_sk + clearance + b_rel + n_rel + chin_taper)
    return Q, hc


def build_flush_circlet_band(
    gid: str,
    band_paint: Any,
    n_piers: int = 0,
    pier_paint: Any = None,
    pier_h: float = 0.048,
    front_badge_paint: Any = None,
    badge_pbr_fn: Any = None,
    spectacles_paint: Any = None,
    temple_loupe_paint: Any = None,
) -> List[Part]:
    """Bare-head circlet/headband/diadem (`covers_hair=False`, median skull gap `<= 7.5 mm <= 12.0 mm` Gate 2D!)."""
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, _, x_eye = _sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.09, 0.63)
    R_b, C_b = 5, 40
    angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    Q = np.zeros((R_b, C_b, 3), dtype=np.float64)
    for ri in range(R_b):
        fc = (bf - 0.015) + 0.085 * (ri / float(R_b - 1))
        c_ax = a_s + up_u * (fc * h_ab)
        for cj, an in enumerate(angs):
            d_r = math.cos(an) * (-fwd) + math.sin(an) * (-rgt)
            d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
            t_in = first_hit(c_ax + d_r * 0.28, -d_r, maxd=0.28, bvh=core.BVH)
            r_hit = (0.28 - float(t_in)) if t_in is not None else None
            r_sk = float(r_hit) if (r_hit is not None and 0.040 < r_hit < 0.165) else 0.098
            Q[ri, cj] = c_ax + d_r * (r_sk + 0.0045)
    band_pt = Part(f"{gid}_band", Q, True, ["body"] * R_b, band_paint, rigid_joint="Head")
    band_pt.no_conform = True
    parts: List[Part] = [band_pt]

    # Front center on `band_pt` sits near `an = pi` (`cj = C_b // 2`)
    p_front = Q[R_b // 2, C_b // 2].copy()
    if front_badge_paint is not None:
        bdg = rosette(f"{gid}_badge", p_front + fwd * 0.003, fwd, rgt, radius=0.016, paint=front_badge_paint, n=12, thick=0.006, rigid_joint="Head")
        bdg.no_conform = True
        if badge_pbr_fn is not None:
            bdg.custom_pbr_fn = badge_pbr_fn
        parts.append(bdg)

    if n_piers > 0 and pier_paint is not None:
        mid_i = (n_piers - 1) * 0.5
        for i in range(n_piers):
            ang = (i - mid_i) * 0.14
            d_p = fwd * math.cos(ang) + rgt * math.sin(ang)
            c_top = a_s + up_u * ((bf + 0.065) * h_ab)
            t_p = first_hit(c_top + d_p * 0.28, -d_p, maxd=0.28, bvh=core.BVH)
            r_p = (0.28 - float(t_p)) if (t_p is not None and 0.04 < (0.28 - float(t_p)) < 0.16) else 0.098
            p0 = c_top + d_p * (r_p + 0.003) - up_u * 0.006
            sc = 1.0 - 0.13 * abs(i - mid_i)
            p1 = p0 + up_u * (min(pier_h, 0.036) * sc) + d_p * 0.002
            pr = lib.capped_tube(f"{gid}_pier_{i}", [p0, 0.5 * (p0 + p1), p1], 0.0075, 0.0055, pier_paint, n=6, rigid_joint="Head")
            pr.no_conform = True
            parts.append(pr)

    if spectacles_paint is not None:
        c_eye = a_s + up_u * (float(f_eyes) * h_ab)
        t_ns = first_hit(c_eye + fwd * 0.28, -fwd, maxd=0.28, bvh=core.BVH)
        r_ns = (0.28 - float(t_ns)) if t_ns is not None else 0.098
        p_br = c_eye + fwd * (r_ns + 0.008)
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            pl = p_br + rgt * (sgn * float(x_eye) * 0.94) - fwd * 0.002
            lns = rosette(f"{gid}_lens_{tg}", pl, fwd, rgt, radius=0.014, paint=P("etn_state_black", 0.02, fabric="glass.moonglass.leaded"), n=12, thick=0.004, rigid_joint="Head")
            lns.no_conform = True
            parts.append(lns)
            p_ear = Q[1, int((0.5 - sgn * 0.18) * C_b) % C_b]
            arm_t = lib.capped_tube(f"{gid}_specarm_{tg}", [pl + rgt * (sgn * 0.012), 0.5 * (pl + p_ear) + rgt * (sgn * 0.004), p_ear], 0.0024, 0.0022, spectacles_paint, n=6, rigid_joint="Head")
            arm_t.no_conform = True
            parts.append(arm_t)
        br_t = lib.capped_tube(f"{gid}_specbr", [p_br - rgt * 0.016, p_br + rgt * 0.016], 0.0025, 0.0025, spectacles_paint, n=6, rigid_joint="Head")
        br_t.no_conform = True
        parts.append(br_t)

    if temple_loupe_paint is not None:
        p_tmp = Q[R_b // 2, int(0.38 * C_b)].copy()
        lp = rosette(f"{gid}_loupe", p_tmp + (fwd * 0.65 + rgt * 0.75) * 0.005, fwd * 0.65 + rgt * 0.75, up_u, radius=0.014, paint=temple_loupe_paint, n=12, thick=0.008, rigid_joint="Head")
        lp.no_conform = True
        parts.append(lp)

    return parts


def build_front_sternum_plaque(
    name: str,
    expanded_trunk: Part,
    z_center: float,
    half_w: float,
    half_h: float,
    thick: float,
    paint: Any,
    clearance: float = 0.007,
    pbr_fn: Any = None,
) -> Part:
    """Watertight 2-sided `solidify_plate_grid` chest plaque/apron-bib/*bufu* square conformed proudly to `expanded_trunk`."""
    surf = lib.dense_surface_pts([expanded_trunk])
    R_p, C_p = 9, 13
    xs = np.linspace(-half_w, half_w, C_p)
    zs = np.linspace(z_center + half_h, z_center - half_h, R_p)
    Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
    for ri, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = (np.abs(surf[:, 2] - pz) <= 0.022) & (surf[:, 1] < c2[1])
        sub = surf[zm] if zm.any() else surf
        near_x = sub[np.abs(sub[:, 0]) <= max(half_w + 0.02, 0.08)]
        y_pec = float(np.percentile(near_x[:, 1], 8)) if len(near_x) else -0.14
        for cj, px in enumerate(xs):
            arch_y = 0.008 * ((px / max(half_w, 1e-4)) ** 2)
            Q[ri, cj] = [px, y_pec - clearance + arch_y, pz]
    pt = pf.solidify_plate_grid(
        name, Q, paint, ref_origin=spine_at(z_center), thick=thick, rim_lip=0.0014,
        rigid_joint="Spine2", role="band", no_conform=True,
    )
    pt.paint = paint
    if pbr_fn is not None:
        pt.custom_pbr_fn = pbr_fn
    return pt


def build_lineage_disc_halo_back(
    gid: str,
    torso_ent: Dict[str, Any],
    n_discs: int,
    ring_paint: Any,
    disc_paint: Any,
    pad_paint: Any,
    double_ring: bool = False,
    rim_hex: str = "#dfb038",
    face_hex: str = "#f0ede4",
) -> List[Part]:
    """Strictly dorsal `Spine2` Ancestor-Disc Halo (`3-12` octagonal closed-eye discs, 0% sun-rays, 0 floating islands!)."""
    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.17, h_pad=0.19, z_center=core.CHEST + 0.020)
    hub_p0 = oc + np.array([0.0, -0.004, 0.06], dtype=np.float64)
    hub_p1 = oc + np.array([0.0, -0.004, -0.06], dtype=np.float64)
    hub = lib.capped_tube(f"{gid}_hub", [hub_p0, hub_p1], 0.048, 0.044, ring_paint, n=12, rigid_joint="Spine2")
    hub.no_conform = True

    r_halo = 0.220 if n_discs >= 10 else (0.195 if n_discs >= 6 else 0.170)
    z_halo = float(J("Neck")[2]) + 0.088
    y_halo = float(oc[1]) + 0.036
    c_halo = np.array([0.0, y_halo, z_halo], dtype=np.float64)

    parts: List[Part] = [pad, hub]
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        p0 = oc + np.array([sgn * 0.038, 0.010, 0.035], dtype=np.float64)
        p1 = c_halo + np.array([sgn * r_halo * 0.42, 0.0, -r_halo * 0.88], dtype=np.float64)
        pyl = lib.capped_tube(f"{gid}_pylon_{tg}", [p0, 0.5 * (p0 + p1), p1], 0.012, 0.010, ring_paint, n=8, rigid_joint="Spine2")
        pyl.no_conform = True
        parts.append(pyl)

    n_seg = 24
    ring_pts = [
        c_halo + np.array([r_halo * math.sin(th), 0.0, r_halo * math.cos(th)], dtype=np.float64)
        for th in np.linspace(0.0, 2.0 * math.pi, n_seg + 1)
    ]
    ring_t = lib.capped_tube(f"{gid}_ring", ring_pts, 0.011, 0.011, ring_paint, n=8, rigid_joint="Spine2")
    ring_t.no_conform = True
    parts.append(ring_t)

    if double_ring:
        r_in = r_halo * 0.66
        in_pts = [
            c_halo + np.array([r_in * math.sin(th), -0.002, r_in * math.cos(th)], dtype=np.float64)
            for th in np.linspace(0.0, 2.0 * math.pi, n_seg + 1)
        ]
        in_t = lib.capped_tube(f"{gid}_inring", in_pts, 0.0085, 0.0085, disc_paint, n=8, rigid_joint="Spine2")
        in_t.no_conform = True
        parts.append(in_t)
        for k in range(4):
            th = k * 0.5 * math.pi + 0.25 * math.pi
            s0 = c_halo + np.array([r_in * math.sin(th), -0.001, r_in * math.cos(th)], dtype=np.float64)
            s1 = c_halo + np.array([r_halo * math.sin(th), 0.0, r_halo * math.cos(th)], dtype=np.float64)
            sp = lib.capped_tube(f"{gid}_spoke_{k}", [s0, s1], 0.0065, 0.0065, ring_paint, n=6, rigid_joint="Spine2")
            sp.no_conform = True
            parts.append(sp)

    r_rgb = tuple(int(rim_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))
    f_rgb = tuple(int(face_hex.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4))

    def _disc_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 16)
        im = Image.new("RGB", (W, H_c), r_rgb)
        hm = Image.new("L", (W, H_c), 160)
        dr = ImageDraw.Draw(im)
        hd = ImageDraw.Draw(hm)
        for ux in (0.25, 0.75):
            draw_closed_eye_medallion_pil(
                dr, hd, W * ux, H_c * 0.50, min(W * 0.18, H_c * 0.40),
                rim_rgb=r_rgb, face_rgb=f_rgb, slit_rgb=(20, 20, 22), h_val=230,
            )
        srgb_a = sanitize_zero_red_srgb01(np.asarray(im, dtype=np.float32) / 255.0)
        hgt = np.asarray(hm, dtype=np.float32) / 255.0
        return {
            "albedo_lin": np.power(np.clip(srgb_a, 0.0, 1.0), 2.2).astype(np.float32),
            "roughness": np.full((H_c, W), 0.24, dtype=np.float32),
            "metallic": np.full((H_c, W), 0.88, dtype=np.float32),
            "height": hgt,
            "ao": np.full((H_c, W), 0.94, dtype=np.float32),
        }

    for k in range(n_discs):
        th = (k / float(n_discs)) * 2.0 * math.pi
        dp = c_halo + np.array([r_halo * math.sin(th), 0.002, r_halo * math.cos(th)], dtype=np.float64)
        dsc = rosette(f"{gid}_disc_{k}", dp, BACK_DIR, np.array([1.0, 0.0, 0.0]), radius=0.024, paint=disc_paint, n=8, thick=0.012, rigid_joint="Spine2")
        dsc.no_conform = True
        dsc.custom_pbr_fn = _disc_pbr
        parts.append(dsc)

    return parts


def build_dorsal_pack_rig(
    gid: str,
    torso_ent: Dict[str, Any],
    pad_paint: Any,
    body_paint: Any,
    accent_paint: Any,
    style: str = "docket",
) -> List[Part]:
    """Unified watertight dorsal equipment rigs welded `-4 mm` into `dorsal_pack_pad` (`max_island_mm <= 8 mm`)."""
    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.18, h_pad=0.21, z_center=core.CHEST + 0.015)
    parts: List[Part] = [pad]

    def _box_part(nm: str, cx: float, dy: float, dz: float, hw: float, hd_y: float, hh: float, pnt: Any) -> Part:
        R_b, C_b = 8, 20
        angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
        Q = np.zeros((R_b, C_b, 3), dtype=np.float64)
        for ri in range(R_b):
            vf = ri / float(R_b - 1)
            pz = float(oc[2]) + dz + hh - 2.0 * hh * vf
            cap_s = 0.05 if ri in (0, R_b - 1) else (0.94 if ri in (1, R_b - 2) else 1.0)
            for cj, an in enumerate(angs):
                ca, sa = math.cos(an), math.sin(an)
                rx = math.copysign(abs(ca) ** 0.50, ca) * hw * cap_s
                ry = (0.5 + 0.5 * math.copysign(abs(sa) ** 0.50, sa)) * hd_y * cap_s
                Q[ri, cj] = [float(oc[0]) + cx + rx, float(oc[1]) - 0.004 + dy + ry, pz]
        pt = Part(nm, Q, True, ["body"] * R_b, pnt, rigid_joint="Spine2", role="drape")
        pt.no_conform = True
        return pt

    if style == "tubes":
        parts.append(_box_part(f"{gid}_manifold_pl", 0.0, 0.0, 0.0, 0.095, 0.028, 0.11, pad_paint))
        for k, xo in enumerate((-0.056, 0.0, 0.056)):
            p0 = oc + np.array([xo, 0.020, -0.11], dtype=np.float64)
            p1 = oc + np.array([xo, 0.020, 0.13], dtype=np.float64)
            cyl = lib.capped_tube(f"{gid}_tube_{k}", [p0, 0.5 * (p0 + p1), p1], 0.024, 0.024, body_paint, n=12, rigid_joint="Spine2")
            cap = lib.capped_tube(f"{gid}_cap_{k}", [p1 - np.array([0, 0, 0.015]), p1 + np.array([0, 0, 0.022])], 0.027, 0.025, accent_paint, n=12, rigid_joint="Spine2")
            cyl.no_conform = True
            cap.no_conform = True
            parts.extend([cyl, cap])
    elif style == "scroll_rack":
        parts.append(_box_part(f"{gid}_rack_frame", 0.0, 0.0, 0.01, 0.088, 0.032, 0.095, pad_paint))
        for k, (dz_s, r_s, hw_s) in enumerate(((0.055, 0.042, 0.245), (-0.035, 0.038, 0.220))):
            pl = oc + np.array([-hw_s, 0.024, dz_s - 0.01], dtype=np.float64)
            pm = oc + np.array([0.0, 0.028, dz_s], dtype=np.float64)
            pr = oc + np.array([hw_s, 0.024, dz_s + 0.01], dtype=np.float64)
            sc = lib.capped_tube(f"{gid}_scroll_{k}", [pl, pm, pr], r_s, r_s, body_paint, n=14, rigid_joint="Spine2")
            rl_l = lib.capped_tube(f"{gid}_rlL_{k}", [pl + np.array([0.01, 0, 0]), pl - np.array([0.035, 0, 0])], r_s * 0.52, r_s * 0.42, accent_paint, n=10, rigid_joint="Spine2")
            rl_r = lib.capped_tube(f"{gid}_rlR_{k}", [pr - np.array([0.01, 0, 0]), pr + np.array([0.035, 0, 0])], r_s * 0.52, r_s * 0.42, accent_paint, n=10, rigid_joint="Spine2")
            sc.no_conform = rl_l.no_conform = rl_r.no_conform = True
            parts.extend([sc, rl_l, rl_r])
    elif style == "censer_chime":
        parts.append(_box_part(f"{gid}_censer_bx", 0.0, 0.0, -0.01, 0.102, 0.095, 0.125, body_paint))
        dial = rosette(f"{gid}_dial", oc + np.array([0.0, 0.090, -0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), radius=0.062, paint=accent_paint, n=12, thick=0.014, rigid_joint="Spine2")
        dial.no_conform = True
        parts.append(dial)
        for k, xo in enumerate((-0.052, 0.0, 0.052)):
            p0 = oc + np.array([xo, 0.042, 0.09], dtype=np.float64)
            p1 = p0 + np.array([xo * 0.25, 0.035, 0.18], dtype=np.float64)
            st = lib.capped_tube(f"{gid}_chime_{k}", [p0, 0.5 * (p0 + p1), p1], 0.013, 0.011, accent_paint, n=10, rigid_joint="Spine2")
            st.no_conform = True
            parts.append(st)
    elif style == "jars":
        parts.append(_box_part(f"{gid}_frame", 0.0, 0.0, 0.0, 0.105, 0.034, 0.115, pad_paint))
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0 = oc + np.array([sgn * 0.052, 0.036, -0.085], dtype=np.float64)
            p1 = oc + np.array([sgn * 0.052, 0.038, 0.095], dtype=np.float64)
            jr = lib.capped_tube(f"{gid}_jar_{tg}", [p0, 0.5 * (p0 + p1) + np.array([0, 0.012, 0]), p1], 0.038, 0.028, body_paint, n=14, rigid_joint="Spine2")
            lip = lib.capped_tube(f"{gid}_lip_{tg}", [p1 - np.array([0, 0, 0.012]), p1 + np.array([0, 0, 0.018])], 0.032, 0.034, accent_paint, n=14, rigid_joint="Spine2")
            jr.no_conform = lip.no_conform = True
            parts.extend([jr, lip])
    elif style == "pane":
        parts.append(_box_part(f"{gid}_rack", 0.0, 0.0, 0.0, 0.110, 0.036, 0.130, accent_paint))
        parts.append(_box_part(f"{gid}_pane", 0.0, 0.030, 0.005, 0.094, 0.028, 0.115, body_paint))
    elif style == "lantern":
        parts.append(_box_part(f"{gid}_docket", -0.026, 0.0, -0.005, 0.072, 0.068, 0.110, body_paint))
        p0 = oc + np.array([0.056, 0.024, -0.055], dtype=np.float64)
        p1 = oc + np.array([0.056, 0.028, 0.095], dtype=np.float64)
        lmp = lib.capped_tube(f"{gid}_lantern", [p0, 0.5 * (p0 + p1), p1], 0.036, 0.040, accent_paint, n=8, rigid_joint="Spine2")
        lmp.no_conform = True
        parts.append(lmp)
    elif style == "creel":
        p0 = oc + np.array([0.0, 0.032, -0.115], dtype=np.float64)
        p1 = oc + np.array([0.0, 0.042, 0.110], dtype=np.float64)
        cr = lib.capped_tube(f"{gid}_creel", [p0, 0.5 * (p0 + p1), p1], 0.068, 0.084, body_paint, n=14, rigid_joint="Spine2")
        rim = lib.capped_tube(f"{gid}_rim", [p1 - np.array([0, 0, 0.022]), p1 + np.array([0, 0, 0.015])], 0.088, 0.088, accent_paint, n=14, rigid_joint="Spine2")
        cr.no_conform = rim.no_conform = True
        parts.extend([cr, rim])
    elif style == "relik":
        parts.append(_box_part(f"{gid}_chassis", 0.0, 0.0, 0.005, 0.100, 0.078, 0.125, body_paint))
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0 = oc + np.array([sgn * 0.076, 0.028, -0.095], dtype=np.float64)
            p1 = oc + np.array([sgn * 0.076, 0.028, 0.115], dtype=np.float64)
            rl = lib.capped_tube(f"{gid}_rail_{tg}", [p0, p1], 0.016, 0.016, accent_paint, n=10, rigid_joint="Spine2")
            rl.no_conform = True
            parts.append(rl)
        core_bar = _box_part(f"{gid}_cyancore", 0.0, 0.072, 0.005, 0.026, 0.018, 0.085, P("etn_calling_cyan", 0.01, fabric="glass.moonglass.leaded"))
        parts.append(core_bar)
    elif style == "hoist_chains":
        parts.append(_box_part(f"{gid}_winch_plate", 0.0, 0.0, 0.0, 0.095, 0.036, 0.105, pad_paint))
        # Coiled hawser ring + twin nickel-steel shackle bars
        n_s = 18
        coil_pts = [
            oc + np.array([0.085 * math.sin(th), 0.036, 0.085 * math.cos(th)], dtype=np.float64)
            for th in np.linspace(0.0, 2.0 * math.pi, n_s + 1)
        ]
        coil = lib.capped_tube(f"{gid}_hawser_coil", coil_pts, 0.022, 0.022, body_paint, n=10, rigid_joint="Spine2")
        shk = lib.capped_tube(f"{gid}_shackle", [oc + np.array([-0.06, 0.048, 0.09]), oc + np.array([0.0, 0.056, 0.14]), oc + np.array([0.06, 0.048, 0.09])], 0.014, 0.014, accent_paint, n=8, rigid_joint="Spine2")
        coil.no_conform = shk.no_conform = True
        parts.extend([coil, shk])
    elif style == "quiver":
        return lib.build_quiver_or_case_back(gid, torso_ent, pad_paint, body_paint, accent_paint, fletch_paint=accent_paint, n_projectiles=4)
    else:  # "docket" / "bellows" / "press_blocks"
        parts.append(_box_part(f"{gid}_case", 0.0, 0.0, 0.0, 0.102, 0.076, 0.120, body_paint))
        parts.append(_box_part(f"{gid}_clasp", 0.0, 0.070, 0.018, 0.068, 0.020, 0.030, accent_paint))

    return parts


def clamp_non_head_parts_z(parts: Sequence[Any], slot: str) -> None:
    if slot in ("head", "back"):
        return
    z_cap = float(core.TOP) - 0.012
    for pt in parts:
        if pt is None or getattr(pt, "P", None) is None:
            continue
        if getattr(pt, "role", None) == "collar":
            pt.role = "band"
            pt.no_conform = True
        rj = getattr(pt, "rigid_joint", None)
        lim_x = 0.105 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.125
        med = np.abs(pt.P[..., 0]) <= lim_x
        pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])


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


def sanitize_glb_weights_and_red(glb_path: Path, slot: str, culture: str) -> None:
    """1. Strip ANY `Head*`, `face_*`, `Jaw*`, `Eye*` weights on non-`head` slots onto `Spine2` (`0` bad vertices!).
       2. If `culture == 'eternian'`, verify decoded Albedo JPEG/PNG has `0` red pixels; if JPEG 4:2:0 ringing created
          even 1 pixel, re-encode Image 0 at `subsampling=0` (`4:4:4`) after `sanitize_zero_red_srgb01`!
    """
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}

    if slot != "head" and j.get("skins"):
        skin = j["skins"][0]
        jnames = [str(j["nodes"][k].get("name", "")).split(":")[-1] for k in skin["joints"]]
        bad_set = {
            idx for idx, nm in enumerate(jnames)
            if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
        }
        if bad_set and "Spine2" in jnames:
            sp2_idx = jnames.index("Spine2")
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
            has_bad = np.isin(JJ, list(bad_set)) & (WW_raw > 0)
            if has_bad.any():
                is_u8 = w_acc.get("componentType") == 5121
                WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
                for r_i in np.nonzero(has_bad.any(axis=1))[0]:
                    add_sp2 = 0.0
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) in bad_set and WW[r_i, c_i] > 0.0:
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

    if culture == "eternian" and j.get("images"):
        im0 = j["images"][0]
        bv_idx = im0["bufferView"]
        bv = j["bufferViews"][bv_idx]
        raw_im = b[bv.get("byteOffset", 0): bv.get("byteOffset", 0) + bv["byteLength"]]
        pil_im = Image.open(io.BytesIO(raw_im))
        rgb01 = np.asarray(pil_im.convert("RGB"), dtype=np.float32) / 255.0
        if count_red_pixels_srgb01(rgb01) > 0:
            from scipy.ndimage import maximum_filter
            clean01 = sanitize_zero_red_srgb01(rgb01)
            for att in range(4):
                buf = io.BytesIO()
                if im0.get("mimeType") == "image/png" or att == 3:
                    im0["mimeType"] = "image/png"
                    if pil_im.mode == "RGBA":
                        rgba = np.dstack([np.rint(clean01 * 255.0).astype(np.uint8), np.asarray(pil_im)[..., 3]])
                        Image.fromarray(rgba, "RGBA").save(buf, "PNG", optimize=True)
                    else:
                        Image.fromarray(np.rint(clean01 * 255.0).astype(np.uint8), "RGB").save(buf, "PNG", optimize=True)
                else:
                    Image.fromarray(np.rint(clean01 * 255.0).astype(np.uint8), "RGB").save(buf, "JPEG", quality=96, subsampling=0)
                chk01 = np.asarray(Image.open(io.BytesIO(buf.getvalue())).convert("RGB"), dtype=np.float32) / 255.0
                if count_red_pixels_srgb01(chk01) == 0:
                    break
                r_c, g_c, b_c = chk01[..., 0], chk01[..., 1], chk01[..., 2]
                bad_m = maximum_filter((r_c > 0.20) & (r_c > 1.70 * np.maximum(g_c, 0.015)) & (r_c > 1.45 * np.maximum(b_c, 0.015)), size=9)
                clean01[..., 1] = np.where(bad_m, np.maximum(clean01[..., 1], clean01[..., 0] * 0.86), clean01[..., 1])
            blobs[bv_idx] = buf.getvalue()

    if blobs:
        _rewrite_glb_blobs(glb_path, j, b, blobs)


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
) -> Dict[str, Any]:
    clamp_non_head_parts_z(parts, slot)
    orig_gsh = gnat._write_direct_gshapes

    def _pre_sanitized_gsh(glb_path: Path, gsh_out: Path, g_id: str, **kw: Any) -> int:
        sanitize_glb_weights_and_red(glb_path, slot, culture)
        return orig_gsh(glb_path, gsh_out, g_id, **kw)

    gnat._write_direct_gshapes = _pre_sanitized_gsh
    try:
        ent = gnat.compile_godot_garment(
            gid=gid,
            label=label,
            slot=slot,
            culture=culture,
            parts=list(parts),
            covers_hair=covers_hair,
            covers_face=covers_face,
            legged=legged,
            open_torso=open_torso,
        )
    finally:
        gnat._write_direct_gshapes = orig_gsh
    if covers_hair:
        ent["covers_hair"] = True
    if covers_face:
        ent["covers_face"] = True
    sanitize_glb_weights_and_red(GODOT_CHAR_DIR / ent["glb"], slot, culture)
    return ent


# ===========================================================================================================
# 4. PARAMETRIC 6-SLOT TIER COMPOSER (HEAD, TORSO, GLOVES, LEGS, FEET, BACK)
# ===========================================================================================================
def build_head_slot(culture: str, gid: str, label: str, spec: Dict[str, Any]) -> Dict[str, Any]:
    style = spec["head_style"]
    p_main = spec["p_head_main"]
    p_trim = spec["p_head_trim"]
    a_s, _, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, f_crown, _ = _sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.09, 0.62)

    if style == "bare_diadem":
        pts = build_flush_circlet_band(
            gid, p_main,
            n_piers=int(spec.get("n_piers", 5)),
            pier_paint=p_trim,
            pier_h=float(spec.get("pier_h", 0.034)),
            front_badge_paint=spec.get("p_badge", p_trim),
            badge_pbr_fn=spec.get("head_pbr_fn"),
            spectacles_paint=spec.get("p_spectacles"),
            temple_loupe_paint=spec.get("p_loupe"),
        )
        return compile_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=False)

    if style == "bare_veil_crown":
        pts = build_flush_circlet_band(
            gid, p_main, n_piers=int(spec.get("n_piers", 5)), pier_paint=p_trim, pier_h=0.034,
        )
        Q_m, hc = build_outside_in_mask_grid(bf + 0.01, -0.07, rows=15, cols=25, clearance=0.0185)
        veil = pf.solidify_plate_grid(f"{gid}_veil", Q_m, spec.get("p_mask", p_trim), ref_origin=hc, thick=0.0038, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
        veil.paint = spec.get("p_mask", p_trim)
        veil.custom_pbr_fn = make_closed_eye_mask_pbr_fn(
            spec.get("mask_face_hex", "#3c4350"), spec.get("mask_rim_hex", "#ccd2dc"), is_metal=True,
        )
        pts.append(veil)
        return compile_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=True)

    if style == "porcelain_proxy_mask":
        cowl = pf.forged_skull_bowl(f"{gid}_cowl", p_main, f_brow=bf + 0.02, f_low=-0.10, ease=0.022, rows=15, n=40, medial_comb=0.001)
        cowl.paint = p_main
        Q_m, hc = build_outside_in_mask_grid(bf + 0.02, -0.07, rows=17, cols=27, clearance=0.0190, nose_ridge=0.012, brow_ridge=0.006)
        mask = pf.solidify_plate_grid(f"{gid}_porcmask", Q_m, P("etn_porcelain", 0.02, fabric="ceramic.mask.porcelain"), ref_origin=hc, thick=0.0040, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
        mask.paint = P("etn_porcelain", 0.02, fabric="ceramic.mask.porcelain")
        mask.custom_pbr_fn = make_closed_eye_mask_pbr_fn(
            spec.get("mask_face_hex", "#f0ede4"), spec.get("mask_rim_hex", "#dfb038"), is_metal=False,
        )
        return compile_piece(culture, gid, label, "head", [cowl, mask], covers_hair=True, covers_face=True)

    if style == "calling_visor_casque":
        bowl = pf.forged_skull_bowl(f"{gid}_bowl", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_band", p_trim, bf - 0.01, bf + 0.08, ease=0.021, flare=0.004, rows=4, n=40)
        pts = [bowl, cb]
        n_p = int(spec.get("n_piers", 3))
        for i in range(n_p):
            ang = (i - (n_p - 1) * 0.5) * 0.16
            d_p = fwd * math.cos(ang) + rgt * math.sin(ang)
            p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.05) * h_ab) + d_p * 0.13, sink=0.003)
            p1 = p0 + up_u * (0.068 * (1.0 - 0.12 * abs(i - (n_p - 1) * 0.5)))
            pr = lib.capped_tube(f"{gid}_pier_{i}", [p0, p1], 0.0085, 0.0065, p_trim, n=6, rigid_joint="Head")
            pr.no_conform = True
            pts.append(pr)
        Q_v, hc = build_outside_in_mask_grid(bf + 0.01, max(float(f_nose) - 0.02, -0.05), rows=13, cols=25, clearance=0.0195, nose_ridge=0.008)
        vis = pf.solidify_plate_grid(f"{gid}_visor", Q_v, p_main, ref_origin=hc, thick=0.0040, rim_lip=0.0015, rigid_joint="Head", no_conform=True)
        vis.paint = p_main
        vis.custom_pbr_fn = make_closed_eye_mask_pbr_fn(
            spec.get("mask_face_hex", "#3c4350"), spec.get("mask_rim_hex", "#dfb038"),
            is_metal=True, calling_cyan_slit=True,
        )
        pts.append(vis)
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=True)

    if style == "guan_cap":
        bowl = pf.forged_skull_bowl(f"{gid}_skull", p_main, f_brow=bf, f_low=-0.10, ease=0.0175, rows=14, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_brow", p_trim, bf - 0.01, bf + 0.07, ease=0.020, flare=0.004, rows=4, n=40)
        tw = tower_hat(f"{gid}_guan", float(spec.get("guan_h", 0.125)), lambda s: 1.0 - 0.10 * s, p_trim, f=0.72, ease=0.016, rows=8, n=12)
        pin_c = np.array([0.0, float(bowl.P[-1, :, 1].mean()), float(bowl.P[:, :, 2].max()) + 0.008], dtype=np.float64)
        pin = lib.capped_tube(f"{gid}_pin", [pin_c - rgt * 0.095, pin_c + rgt * 0.095], 0.005, 0.005, spec.get("p_pin", p_trim), n=8, rigid_joint="Head")
        pin.no_conform = True
        pts = [bowl, cb, tw, pin]
        has_mask = bool(spec.get("with_closed_mask", False))
        if has_mask:
            Q_m, hc = build_outside_in_mask_grid(bf + 0.01, -0.06, rows=14, cols=25, clearance=0.0190)
            mk = pf.solidify_plate_grid(f"{gid}_mask", Q_m, spec.get("p_mask", p_trim), ref_origin=hc, thick=0.0038, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
            mk.custom_pbr_fn = make_closed_eye_mask_pbr_fn(spec.get("mask_face_hex", "#5a626e"), spec.get("mask_rim_hex", "#e8b828"), is_metal=True)
            pts.append(mk)
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=has_mask)

    if style == "kasa_hat":
        bowl = pf.forged_skull_bowl(f"{gid}_cowl", p_main, f_brow=bf, f_low=-0.10, ease=0.0175, rows=14, n=38, medial_comb=0.001)
        bowl.paint = p_main
        # Seat geometric kasa cone directly onto `bowl` zenith (`-2 mm` sink) so 0 mm float on both male & female!
        z_zen = float(bowl.P[:, :, 2].max())
        y_zen = float(bowl.P[-1, :, 1].mean())
        z_rim = float(a_s[2]) + (bf + 0.035) * h_ab
        r_kasa = float(spec.get("r_kasa", 0.235))
        R_k, C_k = 7, 36
        angs_k = np.linspace(0.0, 2.0 * math.pi, C_k, endpoint=False)
        Q_k = np.zeros((R_k, C_k, 3), dtype=np.float64)
        for ri in range(R_k):
            vf = ri / float(R_k - 1)
            rad_k = 0.006 + r_kasa * (vf ** 0.92)
            pz_k = (z_zen + 0.004) * (1.0 - vf) + z_rim * vf
            for cj, an in enumerate(angs_k):
                Q_k[ri, cj] = [math.cos(an) * rad_k, y_zen + math.sin(an) * rad_k * 1.03, pz_k]
        cone = pf.solidify_plate_grid(f"{gid}_kasa", Q_k, p_trim, ref_origin=a_s, thick=0.0042, rim_lip=0.0018, rigid_joint="Head", no_conform=True)
        cone.paint = p_trim
        pts = [bowl, cone]
        has_mask = bool(spec.get("with_closed_mask", False))
        if has_mask:
            Q_m, hc = build_outside_in_mask_grid(bf + 0.01, -0.06, rows=14, cols=25, clearance=0.0190)
            mk = pf.solidify_plate_grid(f"{gid}_mask", Q_m, P("etn_porcelain", 0.02, fabric="ceramic.mask.porcelain"), ref_origin=hc, thick=0.0038, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
            mk.custom_pbr_fn = make_closed_eye_mask_pbr_fn("#f0ede4", "#dfb038", is_metal=False)
            pts.append(mk)
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=has_mask)

    if style == "fan_helm":
        bowl = pf.forged_skull_bowl(f"{gid}_bowl", p_main, f_brow=bf, f_low=-0.11, ease=0.019, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        top_c = np.array([0.0, float(bowl.P[-1, :, 1].mean()), float(bowl.P[:, :, 2].max()) - 0.003], dtype=np.float64)
        fn_pt = fan(f"{gid}_fan", r0=0.010, r1=0.102, spread=2.2, paint=p_trim, rows=7, cols=15, tilt=0.05, back=0.0, curl=0.02, stiff=0.85, center=top_c, up_vec=up_u, side_vec=rgt, rigid_joint="Head")
        Q_m, hc = build_outside_in_mask_grid(bf + 0.01, -0.07, rows=15, cols=25, clearance=0.0190)
        mk = pf.solidify_plate_grid(f"{gid}_mask", Q_m, P("etn_porcelain", 0.02, fabric="ceramic.mask.porcelain"), ref_origin=hc, thick=0.0040, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
        mk.custom_pbr_fn = make_closed_eye_mask_pbr_fn("#f0ede4", "#8c6a38", is_metal=False)
        return compile_piece(culture, gid, label, "head", [bowl, fn_pt, mk], covers_hair=True, covers_face=True)

    if style == "oculus_kettle_helm":
        pts = pf.forged_galea(
            f"{gid}_helm", p_main, p_trim, visor_style=None,
            brim_w=float(spec.get("brim_w", 0.038)), cheek_guards=True, squared_cheeks=True,
            neck_guard=True, brow_peak=True, brow_f=bf,
        )
        has_mask = bool(spec.get("with_closed_mask", True))
        if has_mask:
            Q_m, hc = build_outside_in_mask_grid(bf + 0.01, -0.06, rows=15, cols=25, clearance=0.0195)
            mk = pf.solidify_plate_grid(f"{gid}_face", Q_m, spec.get("p_mask", p_trim), ref_origin=hc, thick=0.0040, rim_lip=0.0015, rigid_joint="Head", no_conform=True)
            mk.custom_pbr_fn = make_closed_eye_mask_pbr_fn(
                spec.get("mask_face_hex", "#dfb038"), spec.get("mask_rim_hex", "#7da88b"),
                is_metal=bool(spec.get("mask_metal", True)),
            )
            pts.append(mk)
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=has_mask)

    if style == "morion_or_sallet":
        bowl = pf.forged_skull_bowl(f"{gid}_bowl", p_main, f_brow=bf, f_low=-0.10, ease=0.019, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        brm = brim(f"{gid}_brim", bf + 0.01, float(spec.get("brim_w", 0.052)), p_trim, ease=0.019, lift=float(spec.get("brim_lift", 0.012)), droop=float(spec.get("brim_droop", 0.006)))
        pts = [bowl, brm]
        if spec.get("with_crest", True):
            pts.append(crest(f"{gid}_crest", 0.058, p_trim, a0=-0.45, a1=0.75, base_ease=0.019, host_part=bowl))
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "overseas_nacre_crown":
        bowl = pf.forged_skull_bowl(f"{gid}_kelpcap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_nacreband", p_trim, bf - 0.01, bf + 0.08, ease=0.021, flare=0.006, rows=5, n=40)
        pts = [bowl, cb]
        n_sp = int(spec.get("n_spires", 5))
        for i in range(n_sp):
            ang = (i - (n_sp - 1) * 0.5) * 0.18
            d_p = fwd * math.cos(ang) + rgt * math.sin(ang)
            p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.05) * h_ab) + d_p * 0.13, sink=0.003)
            p1 = p0 + up_u * (0.075 * (1.0 - 0.12 * abs(i - (n_sp - 1) * 0.5))) + d_p * 0.010
            sp = lib.capped_tube(f"{gid}_ivory_spire_{i}", [p0, 0.5 * (p0 + p1), p1], 0.009, 0.004, spec.get("p_spire", p_trim), n=8, rigid_joint="Head")
            sp.no_conform = True
            pts.append(sp)
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "primarch_makeup":
        bowl = pf.forged_skull_bowl(f"{gid}_merit_crown", p_main, f_brow=bf + 0.01, f_low=-0.10, ease=0.016, rows=15, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_gold_diadem", p_trim, bf - 0.01, bf + 0.08, ease=0.019, flare=0.005, rows=5, n=40)
        p_seal, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.02) * h_ab) + fwd * 0.13, sink=0.001)
        seal = rosette(f"{gid}_merit_seal", p_seal + fwd * 0.003, fwd, rgt, radius=0.018, paint=P("etn_celadon", 0.02, fabric="ceramic.mask.porcelain"), n=12, thick=0.007, rigid_joint="Head")
        seal.no_conform = True
        return compile_piece(culture, gid, label, "head", [bowl, cb, seal], covers_hair=True, covers_face=False)

    # Default covered soft cap / souwester / turban-cap / smith goggles (`covers_face=False` ALWAYS on `bti_*`!)
    bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=14, n=40, medial_comb=0.001)
    bowl.paint = p_main
    pts = [bowl]
    if spec.get("with_brim", True):
        pts.append(brim(f"{gid}_brim", bf + 0.01, float(spec.get("brim_w", 0.046)), p_trim, ease=0.019, droop=float(spec.get("brim_droop", 0.010))))
    else:
        cb = crown_band(f"{gid}_wrap", p_trim, bf - 0.01, bf + 0.08, ease=0.022, flare=0.006, rows=5, n=40)
        pts.append(cb)
    if spec.get("forehead_goggles", False):
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.92 + rgt * (sgn * 0.32)
            d_g /= np.linalg.norm(d_g)
            pg, _ = lib.anchor_on_part(pts, a_s + up_u * ((bf + 0.03) * h_ab) + d_g * 0.14, sink=0.001)
            sg = np.cross(up_u, d_g)
            sg /= np.linalg.norm(sg)
            gg = rosette(f"{gid}_gog_{tg}", pg + d_g * 0.003, d_g, sg, radius=0.016, paint=p_trim, n=12, thick=0.008, rigid_joint="Head")
            gg.no_conform = True
            pts.append(gg)
    if spec.get("front_figurehead_badge", False):
        p_fb, _ = lib.anchor_on_part(pts, a_s + up_u * ((bf + 0.03) * h_ab) + fwd * 0.14, sink=0.001)
        bd = rosette(f"{gid}_figbadge", p_fb + fwd * 0.003, fwd, rgt, radius=0.018, paint=P("bti_driftwood", 0.05, fabric="cloth.bark.cedar"), n=12, thick=0.007, rigid_joint="Head")
        bd.no_conform = True
        bd.custom_pbr_fn = make_open_eyed_figurehead_pbr_fn()
        pts.append(bd)
    return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)


def build_6slot_tier(
    culture: str,
    prefix: str,
    sex: str,
    tier_id: str,
    spec: Dict[str, Any],
) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    """Compile all 6 bespoke 1K PBR + `UV2` beveled pieces (`head`, `torso`, `gloves`, `legs`, `feet`, `back`) for one tier."""
    slug = spec["slug"]
    base_gid = f"{prefix}_{sex}_{slug}"

    # 1. HEAD
    head_ent = build_head_slot(culture, f"{base_gid}_head", spec["head_label"], spec)

    # 2. TORSO
    t_style = spec["torso_style"]
    p_torso = spec["p_torso"]
    p_slv = spec["p_sleeve"]
    p_trim = spec["p_trim"]
    p_belt = spec["p_belt"]

    if t_style == "cuirass":
        cuir, ov_fn = pf.forged_cuirass(
            f"{base_gid}_cuir", p_torso, trim_paint=p_trim,
            style=spec.get("cuirass_style", "talia_plate"),
            z_top=core.TOP - 0.013, z_bot=core.WAIST - 0.048, ease=0.022,
            plackart=bool(spec.get("plackart", True)),
        )
        if spec.get("torso_pbr_fn") is not None:
            cuir.custom_pbr_fn = spec["torso_pbr_fn"]
        slvs = lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end="wrist", ease=0.014, ease_end=0.0076)
        lib.pre_expand_trunk_for_sleeves(cuir, slvs)
        gorg_pts = pf.forged_gorget(f"{base_gid}_gorget", p_trim, p_belt, [cuir], width=0.112, drop=0.082, v_point=True)
        for gp_i in gorg_pts:
            gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.012)
            gp_i.role = "band"
            gp_i.no_conform = True
        pauld = pf.forged_pauldrons(f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt, lames=int(spec.get("pauldron_lames", 3)), haute_piece=bool(spec.get("haute_piece", False)))
        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=[cuir])
        t_parts = [cuir] + slvs + ov_fn(cuir) + gorg_pts + pauld + [belt]
        if spec.get("plaque_pbr_fn") is not None:
            plq = build_front_sternum_plaque(
                f"{base_gid}_plaque", cuir, core.CHEST - 0.018, 0.068, 0.072, 0.006,
                spec.get("p_plaque", p_trim), clearance=0.010, pbr_fn=spec["plaque_pbr_fn"],
            )
            t_parts.append(plq)
    else:
        # Single-wall robe / coat / tunic (`Rule A` clean!)
        z_bot = core.WAIST - 0.052 if t_style == "short_tunic" else (core.WAIST - 0.056)
        trunk = torso_tube(f"{base_gid}_trunk", core.TOP - 0.013, z_bot, 0.020, p_torso, n=52, rows=22)
        if spec.get("torso_pbr_fn") is not None:
            trunk.custom_pbr_fn = spec["torso_pbr_fn"]
        slvs = lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end="wrist", ease=float(spec.get("slv_ease", 0.018)), ease_end=0.0078)
        lib.pre_expand_trunk_for_sleeves(trunk, slvs)
        shawl = lib.proud_collar_shawl(f"{base_gid}_shawl", float(spec.get("shawl_w", 0.110)), spec.get("p_shawl", p_trim), [trunk], drop=float(spec.get("shawl_drop", 0.086)))
        shawl.P[..., 2] = np.minimum(shawl.P[..., 2], float(core.TOP) - 0.012)
        host_ov = [trunk, shawl]
        t_parts = [trunk] + slvs + [shawl]
        if spec.get("p_baldric") is not None:
            bald = lib.proud_sash_baldric(f"{base_gid}_baldric", spec["p_baldric"], host_parts=host_ov, width=0.056)
            t_parts.append(bald)
            host_ov.append(bald)
        if spec.get("with_plaque", False):
            plq = build_front_sternum_plaque(
                f"{base_gid}_bib", trunk, core.CHEST - 0.022,
                float(spec.get("plaque_hw", 0.078)), float(spec.get("plaque_hh", 0.082)), 0.0055,
                spec.get("p_plaque", p_trim), clearance=0.011, pbr_fn=spec.get("plaque_pbr_fn"),
            )
            t_parts.append(plq)
        if spec.get("with_pauldrons", False):
            t_parts.extend(pf.forged_pauldrons(f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt, lames=3))
        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=host_ov)
        t_parts.append(belt)

    torso_ent = compile_piece(culture, f"{base_gid}_torso", spec["torso_label"], "torso", t_parts)

    # 3. GLOVES
    if spec.get("plate_gauntlets", False):
        g_parts = pf.forged_plate_gauntlets(
            f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_belt),
            couter=bool(spec.get("couter", True)), f0=0.34,
        )
    else:
        g_parts = list(full_gloves(
            f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_slv),
            f0=0.36, ease=0.013,
        ))
    gloves_ent = compile_piece(culture, f"{base_gid}_gloves", spec["gloves_label"], "gloves", g_parts)

    # 4. LEGS & 5. FEET
    l_style = spec.get("legs_style", "trousers")
    p_legs = spec["p_legs"]
    p_boot = spec["p_feet"]
    if l_style == "robeskirt":
        l_parts = pf.forged_pteruges_skirt(
            f"{base_gid}_skirt", p_legs, spec.get("p_underlegs", p_slv),
            metal_trim_paint=p_belt if spec.get("with_tassets", False) else None,
            z_bot=float(spec.get("skirt_z_bot", core.ANKLE + 0.08)),
            n_straps=12, with_tassets=bool(spec.get("with_tassets", False)),
            tasset_paint=spec.get("p_tasset", p_trim),
        )
        if spec.get("legs_pbr_fn") is not None:
            l_parts[-1].custom_pbr_fn = spec["legs_pbr_fn"]
        f_parts = (
            pf.forged_greaves_and_sabatons(f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim, poleyn=True, sabatons=True)
            if spec.get("plate_greaves", False)
            else list(boots(f"{base_gid}_bt", p_boot, spec.get("p_boot_shaft", p_boot), top=0.40, cuff_paint=p_trim, ease_top=0.0094))
        )
    else:
        tr_pts, bt_pts = lib.tucked_trousers_and_boots(
            f"{base_gid}_tr", f"{base_gid}_bt", p_legs, p_boot,
            spec.get("p_boot_shaft", p_boot), paint_cuff=p_trim, bag=float(spec.get("bag", 0.012)),
        )
        l_parts = list(tr_pts)
        if spec.get("with_tassets", False):
            l_parts.extend(pf.forged_tassets(f"{base_gid}_tas", spec.get("p_tasset", p_trim), trim_paint=p_belt, lames=int(spec.get("tasset_lames", 4)), ease=0.028))
        if spec.get("sandals", False):
            # Safe sandal naming: never include `'_foot_'` without `role='band'`!
            f_parts = list(sandal(f"{base_gid}_snd", p_boot, p_trim, laces=2))
            for fp_i in f_parts:
                fp_i.role = "band"
        elif spec.get("plate_greaves", False):
            f_parts = pf.forged_greaves_and_sabatons(
                f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim,
                poleyn=bool(spec.get("poleyn", True)), sabatons=bool(spec.get("sabatons", True)),
            )
        else:
            f_parts = bt_pts

    legs_ent = compile_piece(culture, f"{base_gid}_legs", spec["legs_label"], "legs", l_parts, legged=True)
    feet_ent = compile_piece(culture, f"{base_gid}_feet", spec["feet_label"], "feet", f_parts)

    # 6. BACK
    b_style = spec["back_style"]
    p_back = spec["p_back"]
    p_b_acc = spec.get("p_back_accent", p_trim)
    if b_style.startswith("halo_"):
        n_d = int(b_style.split("_")[1])
        dbl = "double" in b_style
        b_parts = build_lineage_disc_halo_back(
            f"{base_gid}_halo", torso_ent, n_d, p_b_acc, p_back, p_belt,
            double_ring=dbl, rim_hex=spec.get("halo_rim_hex", "#dfb038"), face_hex=spec.get("halo_face_hex", "#f0ede4"),
        )
    elif b_style == "cape":
        b_parts = lib.dorsal_cloth_cape(f"{base_gid}_cape", torso_ent, p_back, z_hem=float(spec.get("cape_hem", core.ANKLE + 0.12)))
        for _ri in range(b_parts[0].P.shape[0]):
            b_parts[0].P[_ri, :, 1] += 0.008 + 0.022 * (_ri / float(max(b_parts[0].P.shape[0] - 1, 1)))
        if spec.get("back_pbr_fn") is not None:
            b_parts[0].custom_pbr_fn = spec["back_pbr_fn"]
    else:
        b_parts = build_dorsal_pack_rig(f"{base_gid}_pack", torso_ent, p_belt, p_back, p_b_acc, style=b_style)

    back_ent = compile_piece(culture, f"{base_gid}_back", spec["back_label"], "back", b_parts)

    outfit: Dict[str, Any] = {
        "head": head_ent["id"],
        "torso": torso_ent["id"],
        "gloves": gloves_ent["id"],
        "legs": legs_ent["id"],
        "feet": feet_ent["id"],
        "back": back_ent["id"],
        "region": spec["region"],
        "godot_native": True,
        "hold": copy.deepcopy(spec.get("hold", {})),
    }
    for opt_k in ("caste", "type", "char_type", "role"):
        if opt_k in spec:
            outfit[opt_k] = spec[opt_k]

    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# 5. COMPLETE TIER SPECIFICATIONS (`eternian` 40 COMPILED + `pc_heir_stefania` = 41; `battered_isle` = 8)
# ===========================================================================================================
def get_eternian_tier_specs() -> List[Tuple[str, str, str, Dict[str, Any]]]:
    """Return ordered `(tier_id, share_str, tier_label, spec_dict)` for all 40 compiled `etn_*` tiers."""
    p_gold = P("etn_gold", 0.02, fabric="metal.gold")
    p_silver = P("etn_silver", 0.03, fabric="metal.steel.brushed")
    p_bronze = P("etn_bronze", 0.03, fabric="metal.bronze")
    p_verdigris = P("etn_verdigris", 0.04, fabric="metal.bronze.verdigris")
    p_brass = P("etn_brass", 0.03, fabric="metal.brass")
    p_gun = P("etn_gunmetal", 0.03, fabric="metal.steel.hammered")
    p_black_silk = P("etn_state_black", 0.04, bands=[B("bottom", 0.0, 0.14, "etn_p_maze", "etn_porcelain", "etn_state_black", 0.22)], fabric="cloth.silk")
    p_black_gold = P("etn_state_black", 0.04, bands=[B("bottom", 0.0, 0.16, "etn_p_maze_rank", "etn_gold", "etn_state_black", 0.28)], fabric="cloth.brocade.damask")
    p_celadon_silk = P("etn_celadon", 0.04, panels=[PN(0.05, 0.95, "etn_p_ancestors", "etn_bronze_orange", "etn_celadon", 0.22)], fabric="cloth.silk")
    p_teal_silk = P("etn_sanctum_teal", 0.04, panels=[PN(0.05, 0.95, "etn_p_maze_rank", "etn_bronze_orange", "etn_sanctum_teal", 0.24)], fabric="cloth.brocade.damask")
    p_goff_gold = P("etn_gold", 0.02, panels=[PN(0.05, 0.95, "etn_p_fish_scale", "etn_gold_hi", "etn_sanctum_teal", 0.25)], fabric="armor.scale.squamata")
    p_porcelain = P("etn_porcelain", 0.02, panels=[PN(0.05, 0.95, "etn_p_screen", "etn_celadon", "etn_porcelain", 0.18)], fabric="ceramic.mask.porcelain")
    p_cel_porc = P("etn_celadon", 0.02, panels=[PN(0.05, 0.95, "etn_p_screen", "etn_bronze", "etn_celadon", 0.20)], fabric="ceramic.mask.porcelain")
    p_alab_trace = P("etn_alabaster", 0.03, panels=[PN(0.05, 0.95, "etn_p_screen_col", "etn_bronze", "etn_alabaster", 0.24)], fabric="ceramic.mask.porcelain")
    p_charcoal_wool = P("etn_charcoal", 0.05, fabric="cloth.wool.fulled")
    p_buff_cotton = P("etn_buffbrick", 0.06, bands=[B("bottom", 0.0, 0.16, "etn_wright_block", "etn_celadon", "etn_buffbrick", 0.28)], fabric="cloth.cotton.coarse")
    p_reed = P("etn_buffbrick", 0.06, fabric="straw.reed.plaited")
    p_kelp = P("etn_kelp_oil", 0.05, bands=[B("bottom", 0.0, 0.12, "etn_wright_block", "etn_corallime", "etn_kelp_oil", 0.22)], fabric="cloth.kelp.oilskin")
    p_fleece = P("etn_kelpgoat", 0.07, fabric="fur.wolf")
    p_corallime = P("etn_corallime", 0.05, fabric="cloth.linen.sea")
    p_urushi = P("etn_pine_urushi", 0.03, panels=[PN(0.05, 0.95, "etn_p_maze", "etn_celadon", "etn_pine_urushi", 0.20)], fabric="armor.lamellar.urushi")
    p_pelagic_silk = P("etn_pelagic_teal", 0.03, bands=[B("bottom", 0.0, 0.18, "etn_p_fish_scale", "etn_pelagic_cyan", "etn_pelagic_teal", 0.28)], fabric="cloth.oiled")
    p_nacre_scale = P("etn_nacre_pearl", 0.02, panels=[PN(0.05, 0.95, "etn_p_nacre", "etn_nacre_rosefree", "etn_nacre_pearl", 0.30)], fabric="shell.nacre")
    p_sea_ivory = P("etn_sea_ivory", 0.03, fabric="ceramic.mask.porcelain")
    p_kelp_lac = P("etn_kelp_lacquer", 0.02, fabric="armor.lamellar.urushi")

    return [
        # --- PILLAR IV: COMMONS, GUILDS, FARSIDE & FARPORT OVERSEAS VISITORS (11 POSITIVE TIERS) ---
        ("canal_citizen", "0.220000", "Canal-Town Bargeman & Lowland Citizen", {
            "slug": "canal_citizen", "region": "canal_core", "hold": {"R": "etn_celadon_tea_cup"},
            "head_style": "kasa_hat", "r_kasa": 0.230, "p_head_main": p_buff_cotton, "p_head_trim": p_reed,
            "head_label": "Canal-Town Hexagonal Woven-Reed Hat",
            "torso_style": "short_tunic", "p_torso": p_buff_cotton, "p_sleeve": p_buff_cotton, "p_trim": p_celadon_silk, "p_belt": p_celadon_silk,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#d4c5a8", "#7da88b", 1, ["house:boat", "water"], scheme="garment_gold", brocade_metal=0.0, base_rough=0.78),
            "torso_label": "Canal-Town Sunboll-Cotton & Wright-Block Tunic",
            "p_glove_cuff": p_reed, "p_glove_hand": p_buff_cotton, "gloves_label": "Canal-Town Plaited Towpath Palm-Wraps",
            "p_legs": P("etn_shutter_blue", 0.06, fabric="cloth.cotton.coarse"), "legs_label": "Canal-Town Slate-Blue Barge Trousers",
            "p_feet": p_reed, "sandals": True, "feet_label": "Canal-Town Plaited-Reed Quay Sandals",
            "back_style": "creel", "p_back": p_reed, "p_back_accent": p_celadon_silk, "back_label": "Canal-Town Woven Reed Towpath Creel",
        }),
        ("kiln_master", "0.064000", "Lux Celadon & Porcelain Kiln-Master", {
            "slug": "kiln_master", "region": "lux_kilns", "hold": {"R": "lux_pyrometric_glaze_tongs"},
            "head_style": "soft_cap", "with_brim": True, "p_head_main": p_porcelain, "p_head_trim": p_celadon_silk,
            "head_label": "Lux Kaolin-Linen Kiln Cap & Heat Visor",
            "torso_style": "robe", "p_torso": P("etn_porcelain", 0.05, fabric="cloth.cotton.coarse"), "p_sleeve": P("etn_porcelain", 0.05, fabric="cloth.cotton.coarse"),
            "p_trim": p_cel_porc, "p_belt": P("etn_dark_bronze", 0.05, fabric="leather.cuir_bouilli"), "with_plaque": True, "p_plaque": p_cel_porc,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#f0ede4", "#7da88b", 2, ["house:bowl", "fire"], scheme="garment_gold", brocade_metal=0.06, base_rough=0.68),
            "torso_label": "Lux Kiln-Master Kaolin Shan & Celadon Muffle Apron",
            "p_glove_cuff": p_buff_cotton, "p_glove_hand": P("etn_ash_slate", 0.05, fabric="cloth.quilted.diamond"), "gloves_label": "Kiln-Master Quilted Sagger-Clay Mitts",
            "p_legs": p_charcoal_wool, "legs_label": "Kiln-Quarter Ash-Twill Trousers",
            "p_feet": P("etn_dark_bronze", 0.06, fabric="leather.cuir_bouilli"), "feet_label": "Kiln-Master Wooden-Soled Ash Clogs",
            "back_style": "jars", "p_back": p_cel_porc, "p_back_accent": p_reed, "back_label": "Kiln-Master Twin Celadon Vase Carrying Frame",
        }),
        ("wine_lacquer_factor", "0.054000", "Tone Champagne Cellarman & Urushi Lacquer-Master", {
            "slug": "wine_factor", "region": "canal_core", "hold": {"R": "etn_tone_champagne_flute"},
            "head_style": "soft_cap", "with_brim": False, "p_head_main": p_charcoal_wool, "p_head_trim": p_celadon_silk,
            "head_label": "Tone Six-Sided Charcoal & Celadon Merchant Cap",
            "torso_style": "robe", "p_torso": p_urushi, "p_sleeve": p_celadon_silk, "p_trim": p_celadon_silk, "p_belt": p_urushi,
            "with_plaque": True, "p_plaque": p_urushi,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#1c352d", "#7da88b", 2, ["house:wine", "cup"], scheme="garment_gold", brocade_metal=0.14, base_rough=0.22),
            "torso_label": "Tone Pine-Green Silk & Mirror-Urushi Factor Surcoat",
            "p_glove_cuff": p_urushi, "p_glove_hand": p_black_silk, "gloves_label": "Tone Oiled-Silk Urushi Lacquerer Gloves",
            "p_legs": p_black_silk, "legs_label": "Tone Cellarman Charcoal Silk Trousers",
            "p_feet": P("etn_buffbrick", 0.05, fabric="leather.cuir_bouilli"), "feet_label": "Square-Toed Buff-Leather Guild Boots",
            "back_style": "docket", "p_back": p_urushi, "p_back_accent": p_brass, "back_label": "Tone Glossy Urushi Sample & Vintage Chest",
        }),
        ("glazier_mason", "0.042000", "Corpus Alabaster & Bronze-Tracery Master Glazier", {
            "slug": "glazier_mason", "region": "corpus_matok", "hold": {"R": "lux_pyrometric_glaze_tongs"},
            "head_style": "soft_cap", "with_brim": True, "forehead_goggles": True, "p_head_main": p_charcoal_wool, "p_head_trim": p_bronze,
            "head_label": "Corpus Hexagonal Glazier Cap & Amber Loupes",
            "torso_style": "short_tunic", "p_torso": p_buff_cotton, "p_sleeve": p_charcoal_wool, "p_trim": p_bronze, "p_belt": p_bronze,
            "with_plaque": True, "p_plaque": p_alab_trace,
            "torso_label": "Corpus Buffbrick & Veined-Alabaster Tracery Glazier Coat",
            "p_glove_cuff": P("etn_buffbrick", 0.05, fabric="leather.buckskin"), "p_glove_hand": p_charcoal_wool, "gloves_label": "Glazier Cut-Resistant Suede Wrist-Cuffs",
            "p_legs": p_charcoal_wool, "legs_label": "Corpus Stone-Dust Guild Trousers",
            "p_feet": P("etn_buffbrick", 0.05, fabric="leather.cuir_bouilli"), "feet_label": "Corpus Bronze-Buckled Mason Boots",
            "back_style": "pane", "p_back": p_alab_trace, "p_back_accent": p_bronze, "back_label": "Glazier Veined Alabaster & Bronze Lancet Pane Rack",
        }),
        ("farside_kelper", "0.040000", "Farside Kelp-Forester & Lung-Octopus Fisher", {
            "slug": "farside_kelper", "region": "farside", "hold": {"R": "etn_farside_octopus_gaff"},
            "head_style": "soft_cap", "with_brim": True, "brim_w": 0.060, "brim_droop": 0.018, "p_head_main": p_kelp, "p_head_trim": p_corallime,
            "head_label": "Farside Oiled Land-Kelp Sou'wester Hood",
            "torso_style": "short_tunic", "p_torso": p_fleece, "p_sleeve": p_kelp, "p_trim": p_kelp, "p_shawl": p_kelp,
            "p_belt": P("etn_wrack_olive", 0.06, fabric="cloth.seaweed"),
            "torso_label": "Farside Kelp-Goat Fleece & Oiled Landkelp Rain-Cape",
            "p_glove_cuff": p_kelp, "p_glove_hand": p_fleece, "gloves_label": "Farside Tarred Eelgrass & Goat-Hide Wraps",
            "p_legs": p_kelp, "legs_label": "Farside Salt-Crusted Oiled Kelp Surf Waders",
            "p_feet": p_corallime, "p_boot_shaft": p_kelp, "feet_label": "Farside Calcined Coral-Lime Strand Boots",
            "back_style": "creel", "p_back": P("etn_corallime", 0.05, fabric="straw.reed.plaited"), "p_back_accent": p_kelp, "back_label": "Farside Coral-Lime Kelp-Stipe Creel",
        }),
        ("farside_goat_wrack_herder", "0.032000", "Farside Kelp-Goat & Calcined Coral-Lime Wrack Herder", {
            "slug": "farside_herder", "region": "farside", "hold": {"R": "etn_farside_octopus_gaff", "L": "farside_dried_wineweed_kelp_roll"},
            "head_style": "kasa_hat", "r_kasa": 0.215, "p_head_main": p_fleece, "p_head_trim": p_kelp,
            "head_label": "Farside Plaited Wrack-Stipe & Kelp-Goat Storm Hat",
            "torso_style": "robe", "p_torso": p_fleece, "p_sleeve": p_corallime, "p_trim": p_kelp, "p_shawl": p_fleece,
            "p_baldric": p_kelp, "p_belt": P("etn_wrack_olive", 0.05, fabric="cloth.seaweed"),
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#cbc5b6", "#1e1c12", 1, ["~fapò", "fish"], scheme="garment_white", brocade_metal=0.0, base_rough=0.84),
            "torso_label": "Farside Shaggy Kelp-Goat Wool & Coral-Lime Herder Coat",
            "p_glove_cuff": p_corallime, "p_glove_hand": p_kelp, "gloves_label": "Farside Salt-Cured Goat-Hide Herding Mitts",
            "p_legs": p_corallime, "legs_label": "Farside Calcined Coral-Lime & Wrack Leggings",
            "p_feet": p_kelp, "feet_label": "Farside Hobnailed Basalt-Bench Strand Boots",
            "back_style": "jars", "p_back": p_corallime, "p_back_accent": p_kelp, "back_label": "Farside Coral-Lime Potash & Dried Kelp-Roll Frame",
        }),
        ("hayrant_highlander", "0.040000", "Hayrant Outer-Wall Alpine Highlander", {
            "slug": "hayrant_highlander", "region": "hayrant", "hold": {"R": "etn_celadon_tea_cup"},
            "head_style": "soft_cap", "with_brim": False,
            "p_head_main": P("etn_hayrant_indigo", 0.05, fabric="cloth.wool.fulled"),
            "p_head_trim": P("etn_state_black", 0.04, bands=[B("top", 0.1, 0.9, "etn_ainu_fret", "etn_silver", "etn_state_black", 0.35)], fabric="cloth.wool.fulled"),
            "head_label": "Hayrant Woven Utari Matampus Brow-Band",
            "torso_style": "robe",
            "p_torso": P("etn_bark_oat", 0.05, bands=[B("bottom", 0.0, 0.18, "etn_ainu_fret", "etn_porcelain", "etn_hayrant_indigo", 0.35)], fabric="cloth.bark.tapa"),
            "p_sleeve": P("etn_bark_oat", 0.05, fabric="cloth.bark.tapa"),
            "p_trim": P("etn_porcelain", 0.06, fabric="fur.wolf"),
            "p_belt": P("etn_hayrant_indigo", 0.05, fabric="cloth.wool.fulled"),
            "torso_label": "Hayrant Elm-Bark Attus & Utari-Fret Mountain Coat",
            "p_glove_cuff": P("etn_hayrant_indigo", 0.05, bands=[B("top", 0.1, 0.9, "etn_ainu_fret", "etn_porcelain", "etn_hayrant_indigo", 0.3)], fabric="cloth.bark.tapa"),
            "p_glove_hand": P("etn_bark_oat", 0.05, fabric="cloth.bark.tapa"),
            "gloves_label": "Hayrant Embroidered Bark-Cloth Bracers",
            "p_legs": P("etn_hayrant_indigo", 0.05, bands=[B("bottom", 0.0, 0.18, "etn_ainu_fret", "etn_porcelain", "etn_state_black", 0.3)], fabric="cloth.wool.fulled"),
            "legs_label": "Hayrant Indigo & White Utari Mountain Leggings",
            "p_feet": p_silver, "p_boot_shaft": P("etn_dark_bronze", 0.06, fabric="leather.cuir_bouilli"),
            "feet_label": "Hayrant Birch-Tarred Rawhide & Crampon Boots",
            "back_style": "creel", "p_back": P("etn_bark_oat", 0.05, fabric="cloth.bark.tapa"), "p_back_accent": P("etn_hayrant_indigo", 0.05, fabric="cloth.wool.fulled"),
            "back_label": "Hayrant Larch-Frame Saltpeter Pannier",
        }),
        ("matok_broker", "0.034000", "Matok Dam-Basin & Portage Toll-Broker", {
            "slug": "matok_broker", "region": "corpus_matok", "hold": {"L": "etn_mulberry_register_and_brush"},
            "head_style": "soft_cap", "with_brim": False, "p_head_main": p_charcoal_wool,
            "p_head_trim": P("etn_silt_tan", 0.05, bands=[B("bottom", 0.0, 0.25, "etn_p_maze", "etn_celadon", "etn_silt_tan", 0.25)], fabric="cloth.cotton.coarse"),
            "head_label": "Matok Dust-Wrapped Silt-Linen Toll-Cap",
            "torso_style": "robe",
            "p_torso": P("etn_silt_tan", 0.05, fabric="cloth.quilted.diamond"),
            "p_sleeve": P("etn_silt_tan", 0.05, fabric="cloth.cotton.coarse"),
            "p_trim": p_celadon_silk, "p_baldric": p_brass, "p_belt": p_charcoal_wool,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#9b8a6c", "#bfa84a", 2, ["office:coin", "key"], scheme="garment_gold", brocade_metal=0.18, base_rough=0.72),
            "torso_label": "Matok Silt-Buff Quilted Portage Duster & Brass Abacus Sash",
            "p_glove_cuff": P("etn_silt_tan", 0.06, fabric="leather.cuir_bouilli"), "p_glove_hand": p_charcoal_wool,
            "gloves_label": "Matok Dust-Tan Teamster Gauntlets",
            "p_legs": P("etn_silt_tan", 0.05, fabric="cloth.wool.fulled"), "legs_label": "Matok Reinforced Silt Riding Breeches",
            "p_feet": P("etn_dark_bronze", 0.05, fabric="leather.cuir_bouilli"), "feet_label": "Matok High Salt-Flat Caravan Boots",
            "back_style": "docket", "p_back": p_brass, "p_back_accent": p_alab_trace, "back_label": "Matok Riveted Strongbox & Water-Gourd Pack",
        }),
        ("farport_ma_ge_comprador", "0.024000", "Farport Ma-gè Quarter Bilingual Comprador-Broker", {
            "slug": "farport_comprador", "region": "farport_ma_ge",
            "hold": {"R": "etn_celadon_tea_cup", "L": "farport_visitor_nacre_click_cylinder"},
            "head_style": "overseas_nacre_crown", "n_spires": 3, "p_head_main": p_kelp_lac, "p_head_trim": p_nacre_scale, "p_spire": p_sea_ivory,
            "head_label": "Ma-gè Comprador Kelp-Lacquer & Nacre Factor Cap",
            "torso_style": "robe", "p_torso": p_pelagic_silk, "p_sleeve": p_celadon_silk, "p_trim": p_nacre_scale,
            "p_baldric": p_sea_ivory, "p_belt": p_kelp_lac, "with_plaque": True, "p_plaque": p_nacre_scale,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#163d4a", "#e6ece8", 3, ["market", "gate", "~qopò"], scheme="garment_white", brocade_metal=0.10, base_rough=0.34),
            "torso_label": "Farport Ma-gè Pelagic Oil-Silk & Nacre-Trimmed Comprador Coat",
            "p_glove_cuff": p_kelp_lac, "p_glove_hand": p_pelagic_silk, "gloves_label": "Comprador Kelp-Lacquer & Sea-Silk Tally Cuffs",
            "legs_style": "robeskirt", "p_legs": p_pelagic_silk, "p_underlegs": p_charcoal_wool, "legs_label": "Ma-gè Quarter Pelagic Oil-Silk Factor Skirt",
            "p_feet": p_kelp_lac, "feet_label": "Farport Dejima-Quay Lacquered Factor Boots",
            "back_style": "docket", "p_back": p_sea_ivory, "p_back_accent": p_nacre_scale, "back_label": "Ma-gè Quarter Sea-Ivory Click-Cylinder & Charter Case",
        }),
        ("farport_overseas_mariner", "0.020000", "Farport Ma-gè Overseas Pelagic Navigator-Mariner", {
            "slug": "overseas_mariner", "region": "farport_ma_ge", "caste": "overseas_voyager",
            "hold": {"R": "farport_visitor_nacre_click_cylinder"},
            "head_style": "overseas_nacre_crown", "n_spires": 4, "p_head_main": p_pelagic_silk, "p_head_trim": p_kelp_lac, "p_spire": p_sea_ivory,
            "head_label": "Outer-Ocean Pelagic Kelp-Lacquer & Sea-Ivory Navigator Casque",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "p_torso": p_nacre_scale, "p_sleeve": p_pelagic_silk,
            "p_trim": p_kelp_lac, "p_pauldron": p_nacre_scale, "p_belt": p_sea_ivory,
            "torso_label": "Overseas Voyager Iridescent Nacre-Shell Lamellar & Oil-Silk Tunic",
            "plate_gauntlets": True, "p_glove_cuff": p_nacre_scale, "p_glove_hand": p_kelp_lac, "couter": False,
            "gloves_label": "Pelagic Mariner Nacre-Splinted Reef Bracers",
            "p_legs": p_pelagic_silk, "with_tassets": True, "p_tasset": p_nacre_scale, "legs_label": "Outer-Ocean Oil-Silk Deck Breeches & Nacre Tassets",
            "p_feet": p_kelp_lac, "p_boot_shaft": p_pelagic_silk, "feet_label": "Pelagic Kelp-Lacquer Outrigger Deck Boots",
            "back_style": "tubes", "p_back": p_sea_ivory, "p_back_accent": p_kelp_lac, "back_label": "Overseas Navigator Sea-Ivory Click-Chart Cylinder Rack",
        }),
        ("farport_overseas_envoy", "0.012000", "Farport Ma-gè Outer-Ocean Nacre Envoy", {
            "slug": "overseas_envoy", "region": "farport_ma_ge", "caste": "overseas_voyager",
            "hold": {"L": "farport_visitor_nacre_click_cylinder"},
            "head_style": "overseas_nacre_crown", "n_spires": 7, "p_head_main": p_kelp_lac, "p_head_trim": p_nacre_scale, "p_spire": p_sea_ivory,
            "head_label": "Outer-Ocean Seven-Spire Sea-Ivory & Kelp-Lacquer Envoy Crown",
            "torso_style": "robe", "p_torso": p_pelagic_silk, "p_sleeve": P("etn_pelagic_cyan", 0.03, fabric="cloth.oiled"),
            "p_trim": p_nacre_scale, "p_shawl": p_nacre_scale, "p_belt": p_sea_ivory, "with_pauldrons": True, "p_pauldron": p_nacre_scale,
            "torso_label": "Outer-Ocean Envoy Iridescent Nacre-Mantled Pelagic Oil-Silk Robe",
            "p_glove_cuff": p_sea_ivory, "p_glove_hand": p_pelagic_silk, "gloves_label": "Envoy Carved Sea-Ivory & Oil-Silk Court Cuffs",
            "legs_style": "robeskirt", "p_legs": p_pelagic_silk, "p_underlegs": p_nacre_scale, "with_tassets": True, "p_tasset": p_nacre_scale,
            "legs_label": "Outer-Ocean Nacre-Scaled Ceremonial Pelagic Skirt",
            "p_feet": p_kelp_lac, "feet_label": "Envoy Nacre-Inlaid Kelp-Lacquer Court Boots",
            "back_style": "cape", "p_back": P("etn_pelagic_cyan", 0.03, bands=[B("bottom", 0.0, 0.16, "etn_p_nacre", "etn_nacre_pearl", "etn_pelagic_teal", 0.30)], fabric="cloth.oiled"),
            "back_label": "Outer-Ocean Envoy Iridescent Pelagic Oil-Silk Mantle",
        }),

        # --- PILLAR III: ARMIES, GARRISONS & VALLEY QUARANTINE (7 POSITIVE TIERS) ---
        ("canal_gendarme", "0.062000", "Canal-Town Lock & Highway Gendarme · Levy (0% Gold)", {
            "slug": "canal_gendarme", "region": "canal_core", "hold": {"R": "etn_canal_peidao", "L": "etn_canal_peidao_sheath"},
            "head_style": "morion_or_sallet", "with_crest": False, "brim_w": 0.046, "p_head_main": p_bronze, "p_head_trim": p_charcoal_wool,
            "head_label": "Canal Gendarme Fluted Bronze Cabasset",
            "torso_style": "robe", "p_torso": P("etn_charcoal", 0.05, fabric="cloth.quilted.diamond"), "p_sleeve": p_buff_cotton,
            "p_trim": p_bronze, "p_belt": p_bronze, "with_plaque": True, "p_plaque": P("etn_state_green", 0.04, fabric="cloth.wool.fulled"),
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#232730", "#8c6a38", 1, ["office:shield", "bridge"], scheme="garment_white", brocade_metal=0.12, base_rough=0.72),
            "torso_label": "Canal Gendarme Buffbrick & Charcoal Quilted Brigandine Coat",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_bronze, "p_glove_hand": p_buff_cotton,
            "gloves_label": "Canal Gendarme Buff-Leather & Bronze Vambraces",
            "p_legs": p_charcoal_wool, "legs_label": "Eternal State Garrison Charcoal Breeches",
            "p_feet": p_charcoal_wool, "feet_label": "Canal Gendarme Hobnailed Towpath Boots",
            "back_style": "lantern", "p_back": p_charcoal_wool, "p_back_accent": p_bronze, "back_label": "Canal Gendarme Watch-Lantern & Docket Rig",
        }),
        ("aux_arquebus_lancer", "0.032000", "Contract Brigandine Arquebusier-Lancer · Rank I (~10% Brass)", {
            "slug": "aux_arquebus", "region": "canal_core", "hold": {"R": "etno_auxiliary_bayonet_rifle"},
            "head_style": "soft_cap", "with_brim": True, "forehead_goggles": True,
            "p_head_main": P("etn_ash_slate", 0.05, fabric="armor.lamellar.iron"), "p_head_trim": p_brass,
            "head_label": "Contract Arquebusier Fur-Lined Goggle Casque",
            "torso_style": "cuirass", "cuirass_style": "lamellar",
            "p_torso": P("etn_ash_slate", 0.05, fabric="armor.lamellar.iron"),
            "p_sleeve": P("etn_silt_tan", 0.06, fabric="cloth.canvas.duck.army"),
            "p_trim": p_brass, "p_belt": p_brass,
            "torso_label": "Contract Arquebusier Studded Lamellar Brigandine & Bandolier",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_brass, "p_glove_hand": p_charcoal_wool,
            "gloves_label": "Contract Arquebusier Splinted Forearm Bracers",
            "p_legs": P("etn_silt_tan", 0.06, fabric="cloth.wool.fulled"), "with_tassets": True, "p_tasset": P("etn_ash_slate", 0.05, fabric="armor.lamellar.iron"),
            "legs_label": "Contract Arquebusier Lamellar Tassets & Field Trousers",
            "plate_greaves": True, "poleyn": False, "sabatons": False, "p_feet": P("etn_ash_slate", 0.05, fabric="armor.lamellar.iron"),
            "feet_label": "Contract Arquebusier Splinted March Greaves",
            "back_style": "docket", "p_back": p_charcoal_wool, "p_back_accent": p_brass, "back_label": "Contract Arquebusier Powder & Cartridge Case",
        }),
        ("hayrant_soldier", "0.034000", "Outer-Wall Hayrant Repeating-Crossbowman · Auxiliary (0% Gold)", {
            "slug": "hayrant_soldier", "region": "hayrant", "hold": {"R": "etn_song_repeating_crossbow"},
            "head_style": "kasa_hat", "r_kasa": 0.165, "p_head_main": p_silver, "p_head_trim": P("etn_hayrant_indigo", 0.04, fabric="metal.steel"),
            "head_label": "Hayrant Hexagonal-Cone Silver Mountain Sallet",
            "torso_style": "robe",
            "p_torso": P("etn_porcelain", 0.04, bands=[B("bottom", 0.0, 0.18, "etn_ainu_fret", "etn_silver", "etn_state_black", 0.35)], fabric="cloth.quilted.diamond"),
            "p_sleeve": P("etn_porcelain", 0.04, fabric="cloth.quilted.diamond"),
            "p_trim": p_silver, "p_belt": P("etn_hayrant_indigo", 0.05, fabric="cloth.wool.fulled"), "with_pauldrons": True, "p_pauldron": p_silver,
            "torso_label": "Hayrant Quilted White & Silver Yeti-Watch Brigandine",
            "p_glove_cuff": p_silver, "p_glove_hand": P("etn_porcelain", 0.06, fabric="fur.wolf"),
            "gloves_label": "Hayrant Silver-Splinted Fleece Trigger-Mitts",
            "p_legs": P("etn_porcelain", 0.04, bands=[B("bottom", 0.0, 0.18, "etn_ainu_fret", "etn_porcelain", "etn_hayrant_indigo", 0.3)], fabric="cloth.quilted.diamond"),
            "legs_label": "Hayrant Quilted White & Slate-Indigo Snow Trousers",
            "p_feet": p_silver, "p_boot_shaft": P("etn_porcelain", 0.06, fabric="cloth.felt.boiled"),
            "feet_label": "Hayrant Silver-Cramponed Boiled-Felt Alpine Boots",
            "back_style": "quiver", "p_back": P("etn_state_black", 0.04, fabric="leather.cuir_bouilli"), "p_back_accent": p_silver,
            "back_label": "Hayrant Song Repeating-Crossbow Bolt Magazine & Snowshoe Pack",
        }),
        ("farport_guard", "0.028000", "Farport Factory-Quarter Seal-Pikeman · Auxiliary (~2% Brass)", {
            "slug": "farport_guard", "region": "farside", "hold": {"R": "etn_farport_seal_pike", "L": "etn_closed_eye_hex_shield"},
            "head_style": "morion_or_sallet", "with_crest": True, "brim_w": 0.062, "brim_lift": 0.018, "p_head_main": p_verdigris, "p_head_trim": p_brass,
            "head_label": "Farport Wide-Guttered Verdigris Customs Morion",
            "torso_style": "robe", "p_torso": p_kelp, "p_sleeve": p_kelp, "p_trim": p_verdigris, "p_belt": p_celadon_silk,
            "with_plaque": True, "p_plaque": p_bronze,
            "plaque_pbr_fn": make_closed_eye_mask_pbr_fn("#8c6a38", "#7da88b", is_metal=True),
            "torso_label": "Farport Oiled Kelp-Leather & Closed-Eye Seal Customs Brigandine",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_verdigris, "p_glove_hand": p_kelp,
            "gloves_label": "Farport Verdigris-Bronze & Kelp Vambraces",
            "p_legs": P("etn_charcoal", 0.05, fabric="cloth.oilskin.tarred_seams"), "legs_label": "Farport Waxed Charcoal Rain-Breeches",
            "p_feet": p_kelp, "feet_label": "Farport Oiled Kelp-Leather Cliff-Quay Boots",
            "back_style": "lantern", "p_back": p_kelp, "p_back_accent": p_verdigris, "back_label": "Farport Shuttered Harbour Storm-Lantern Pack",
        }),
        ("valley_warden", "0.026000", "Valley-Cordon Null-Lance Quarantine Warden · Levy (~4% Bronze)", {
            "slug": "valley_warden", "region": "valley_cordon", "hold": {"R": "etn_valley_null_lance", "L": "etn_quarantine_lead_mantlet"},
            "head_style": "oculus_kettle_helm", "with_closed_mask": True, "p_head_main": p_bronze, "p_head_trim": P("etn_ash_slate", 0.04, fabric="cloth.lead.oiled"),
            "p_mask": p_alab_trace, "mask_face_hex": "#eae1cd", "mask_rim_hex": "#8c6a38", "mask_metal": False,
            "head_label": "Valley-Cordon Alabaster-Lancet Closed-Eye Hazard Helm",
            "torso_style": "cuirass", "cuirass_style": "segmentata", "p_torso": p_alab_trace,
            "p_sleeve": P("etn_ash_slate", 0.05, fabric="cloth.lead.oiled"), "p_trim": p_bronze, "p_belt": p_gun,
            "torso_label": "Valley-Cordon Lead-Canvas & Alabaster Containment Cuirass",
            "plate_gauntlets": True, "p_glove_cuff": p_bronze, "p_glove_hand": P("etn_ash_slate", 0.05, fabric="cloth.lead.oiled"),
            "gloves_label": "Valley-Cordon Lead-Lined Bronze Gauntlets",
            "p_legs": P("etn_ash_slate", 0.05, fabric="cloth.lead.oiled"), "with_tassets": True, "p_tasset": p_bronze,
            "legs_label": "Valley-Cordon Oiled Lead-Canvas Quarantine Trousers",
            "plate_greaves": True, "p_feet": p_bronze, "feet_label": "Valley-Cordon Bronze-Shod Anti-Taint Boots",
            "back_style": "docket", "p_back": P("etn_ash_slate", 0.05, fabric="cloth.lead.oiled"), "p_back_accent": p_verdigris,
            "back_label": "Valley-Cordon Taint Assay & Lead Strongbox",
        }),
        ("etn_rounded_tate_citadel_guard", "0.022000", "Citadel Oculus Guard · Auxiliary (~5% Bronze)", {
            "slug": "citadel_oculus", "region": "canal_core", "hold": {"R": "etn_sanctum_jian", "L": "etn_alabaster_tracery_pavise"},
            "head_style": "oculus_kettle_helm", "with_closed_mask": True, "p_head_main": p_urushi, "p_head_trim": p_bronze,
            "p_mask": p_cel_porc, "mask_face_hex": "#7da88b", "mask_rim_hex": "#8c6a38", "mask_metal": False,
            "head_label": "Citadel Oculus Tone-Urushi & Closed-Eye Celadon Casque",
            "torso_style": "cuirass", "cuirass_style": "talia_plate", "p_torso": p_urushi,
            "p_sleeve": P("etn_shutter_blue", 0.06, fabric="cloth.wool.fulled"), "p_trim": p_bronze, "p_belt": p_bronze,
            "torso_label": "Citadel Oculus Tone-Urushi & Bronze-Tracery Cuirass",
            "plate_gauntlets": True, "p_glove_cuff": p_urushi, "p_glove_hand": p_bronze,
            "gloves_label": "Citadel Oculus Urushi & Bronze Plate Vambraces",
            "p_legs": p_charcoal_wool, "with_tassets": True, "p_tasset": p_urushi,
            "legs_label": "Citadel Oculus Breeches & Urushi Tassets",
            "plate_greaves": True, "p_feet": p_urushi, "feet_label": "Citadel Oculus Bronze-Trimmed Greaves",
            "back_style": "lantern", "p_back": p_urushi, "p_back_accent": p_cel_porc, "back_label": "Citadel Oculus Watch-Seal & Pavilion Pack",
        }),
        ("warden", "0.020000", "Sanctum Porcelain-and-Bronze Cuirassier · Auxiliary (~5% Bronze)", {
            "slug": "warden_cuirassier", "region": "lux_kilns", "hold": {"R": "etn_sanctum_jian", "L": "etn_porcelain_oculus_buckler"},
            "head_style": "fan_helm", "p_head_main": p_cel_porc, "p_head_trim": p_bronze,
            "head_label": "Sanctum 9-Fin Celadon Porcelain & Closed-Eye Fan-Helm",
            "torso_style": "cuirass", "cuirass_style": "talia_plate", "p_torso": p_cel_porc, "p_sleeve": p_charcoal_wool,
            "p_trim": p_bronze, "p_pauldron": p_porcelain, "p_belt": p_bronze,
            "torso_label": "Sanctum Celadon-Crackle Porcelain & Bronze Cuirass",
            "plate_gauntlets": True, "p_glove_cuff": p_cel_porc, "p_glove_hand": p_bronze,
            "gloves_label": "Sanctum Bronze & Porcelain Plate Gauntlets",
            "p_legs": p_charcoal_wool, "with_tassets": True, "p_tasset": p_cel_porc,
            "legs_label": "Sanctum Porcelain Tassets & Garrison Breeches",
            "plate_greaves": True, "p_feet": p_cel_porc, "feet_label": "Sanctum Celadon-Crackle Porcelain Greaves",
            "back_style": "halo_3", "p_back": p_cel_porc, "p_back_accent": p_bronze, "halo_rim_hex": "#8c6a38", "halo_face_hex": "#7da88b",
            "back_label": "Sanctum Three-Disc Porcelain Oculus Standard",
        }),

        # --- PILLAR II: SIX MINISTRIES, CENSORATE & EXAMINED MANDARINATE (8 POSITIVE TIERS) ---
        ("tube_runner", "0.034000", "Pneumatic-Tube Dispatch Runner", {
            "slug": "tube_runner", "region": "ministries", "hold": {"R": "etn_pneumatic_brass_capsule"},
            "head_style": "soft_cap", "with_brim": True, "p_head_main": p_charcoal_wool, "p_head_trim": p_brass,
            "head_label": "Pneumatic-Tube Deco Brass Visor-Cap",
            "torso_style": "robe", "p_torso": p_charcoal_wool, "p_sleeve": p_charcoal_wool,
            "p_trim": p_celadon_silk, "p_baldric": p_brass, "p_belt": p_bronze,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#232730", "#7da88b", 2, ["office:letter", "go"], scheme="garment_white", brocade_metal=0.10, base_rough=0.68),
            "torso_label": "Pneumatic-Tube Courier Tunic & Brass Capsule Bandolier",
            "p_glove_cuff": p_buff_cotton, "p_glove_hand": p_charcoal_wool, "gloves_label": "Courier Padded Pipe-Valve Gloves",
            "p_legs": p_charcoal_wool, "legs_label": "Courier Celadon-Puttee Dispatch Breeches",
            "p_feet": p_charcoal_wool, "feet_label": "Courier Canal-Stair Leather Boots",
            "back_style": "tubes", "p_back": p_brass, "p_back_accent": p_cel_porc, "back_label": "Triple Brass Pneumatic Dispatch Manifold",
        }),
        ("clock_auditor", "0.018000", "Anker-Clock Time-Auditor & Escapement Warden · Rank II (~20% Yellow)", {
            "slug": "clock_auditor", "region": "ministries", "hold": {"R": "etn_clock_escapement_rod"},
            "head_style": "guan_cap", "guan_h": 0.125, "p_head_main": p_black_silk, "p_head_trim": p_verdigris,
            "head_label": "Anker-Clock Verdigris & Yellow-Striped Guan Biretta",
            "torso_style": "robe", "p_torso": p_black_silk, "p_sleeve": p_black_silk, "p_trim": p_verdigris, "p_belt": p_bronze,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#e8b828", 3, ["office:clock", "bell", "#6"], scheme="garment_white", brocade_metal=0.18, base_rough=0.52),
            "torso_label": "Anker-Clock State-Black & Escapement Circuit Cassock",
            "p_glove_cuff": p_verdigris, "p_glove_hand": p_black_silk, "gloves_label": "Anker-Clock Calibrated Vernier Bronze Cuffs",
            "legs_style": "robeskirt", "p_legs": p_black_silk, "p_underlegs": p_charcoal_wool, "legs_label": "Time-Auditor Circuit-Trimmed Court Overskirt",
            "p_feet": p_bronze, "p_boot_shaft": p_black_silk, "feet_label": "Six-Ministries Bronze-Soled Official Boots",
            "back_style": "censer_chime", "p_back": p_verdigris, "p_back_accent": p_brass, "back_label": "Anker-Clock 3-Pillar Incense & Escapement Chime Rig",
        }),
        ("cordon_trigram_enforcer", "0.020000", "Relic-Cordon Trigram Enforcer & Examiner · Rank III (~35% Yellow)", {
            "slug": "cordon_enforcer", "region": "valley_cordon", "hold": {"R": "etn_canal_peidao", "L": "etno_enforcer_twin_scabbard"},
            "head_style": "guan_cap", "guan_h": 0.135, "with_closed_mask": True,
            "p_head_main": p_black_silk, "p_head_trim": P("etn_imp_yellow", 0.03, fabric="cloth.brocade.damask"),
            "p_mask": p_gun, "mask_face_hex": "#3c4350", "mask_rim_hex": "#e8b828",
            "head_label": "Relic-Cordon Guan Cap & Closed-Eye Slate Ordinance Mask",
            "torso_style": "robe", "p_torso": p_black_silk, "p_sleeve": p_charcoal_wool,
            "p_trim": P("etn_imp_yellow", 0.03, fabric="cloth.brocade.damask"), "p_baldric": P("etn_imp_yellow", 0.03, fabric="cloth.brocade.damask"), "p_belt": p_bronze,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#e8b828", 4, ["beware:danger", "seal", "stop"], scheme="garment_gold", brocade_metal=0.22, base_rough=0.46),
            "torso_label": "Relic-Cordon State-Black & Yellow Circuit Ordinance Coat",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_gun, "p_glove_hand": p_brass,
            "gloves_label": "Relic-Cordon Inscribed Brass & Gunmetal Forearm Bracers",
            "legs_style": "robeskirt", "p_legs": p_black_silk, "p_underlegs": p_charcoal_wool, "with_tassets": True, "p_tasset": p_gun,
            "legs_label": "Relic-Cordon Martial Circuit Skirt & Gunmetal Tassets",
            "p_feet": p_gun, "p_boot_shaft": p_black_silk, "feet_label": "Relic-Cordon Bound Garrison Boots",
            "back_style": "tubes", "p_back": P("etn_imp_yellow", 0.03, fabric="cloth.brocade.damask"), "p_back_accent": p_gun,
            "back_label": "Relic-Cordon Four-Warrant Pennant & Seal Cylinders",
        }),
        ("wandering_censor_blade", "0.018000", "Wandering Censorate Sword-Inspector · Rank IV (~45% Ochre)", {
            "slug": "censor_blade", "region": "ministries", "hold": {"R": "etn_canal_peidao", "L": "etno_censor_wakizashi_scabbard"},
            "head_style": "guan_cap", "guan_h": 0.110, "p_head_main": p_black_silk, "p_head_trim": P("etn_ochre", 0.03, fabric="cloth.brocade.damask"),
            "p_pin": p_cel_porc, "head_label": "Wandering Censor-Blade Jade-Pinned Guan Crown",
            "torso_style": "robe", "p_torso": P("etn_ochre", 0.04, fabric="cloth.brocade.damask"), "p_sleeve": p_black_silk,
            "p_trim": p_black_gold, "p_baldric": p_black_gold, "p_belt": p_bronze,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#cf9c30", 5, ["office:sword", "scale", "eye"], scheme="garment_gold", brocade_metal=0.26, base_rough=0.40),
            "torso_label": "Wandering Censor-Blade State-Black & Ochre Damask Surcoat",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_black_gold, "p_glove_hand": p_bronze,
            "gloves_label": "Censor-Blade Bronze-Splinted Sword-Inspector Vambraces",
            "legs_style": "robeskirt", "p_legs": P("etn_ochre", 0.04, fabric="cloth.brocade.damask"), "p_underlegs": p_black_silk,
            "legs_label": "Censor-Blade Split Ochre & State-Black Riding Skirt",
            "p_feet": p_black_silk, "feet_label": "Censor-Blade Road-Polished Highway Boots",
            "back_style": "cape", "p_back": P("etn_state_black", 0.04, bands=[B("bottom", 0.0, 0.16, "etn_p_maze_rank", "etn_ochre", "etn_state_black", 0.28)], fabric="cloth.silk"),
            "back_label": "Censor-Blade Traveling Warrant Half-Cloak",
        }),
        ("prefect", "0.024000", "Examined Circuit Magistrate & Diviner-Prefect · Rank V (~55% Ochre)", {
            "slug": "prefect", "region": "ministries", "hold": {"R": "etno_prefect_ritual_bell", "L": "etn_mulberry_register_and_brush"},
            "head_style": "guan_cap", "guan_h": 0.130, "p_head_main": p_black_silk, "p_head_trim": p_gold, "p_pin": p_cel_porc,
            "head_label": "Examined Circuit Prefect Gold-Trimmed Guan & Celadon Pin",
            "torso_style": "robe", "slv_ease": 0.024, "p_torso": p_black_gold, "p_sleeve": p_teal_silk,
            "p_trim": p_gold, "p_shawl": p_teal_silk, "p_belt": p_gold, "with_plaque": True, "p_plaque": p_cel_porc,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#cf9c30", 5, ["office:scale", "paper", "#5"], scheme="garment_gold", with_closed_eye_medallion=True, brocade_metal=0.30, base_rough=0.38),
            "torso_label": "Circuit Prefect Rank-5 Bufu Robe & Celadon Bi-Disc",
            "p_glove_cuff": p_teal_silk, "p_glove_hand": p_black_silk, "gloves_label": "Circuit Prefect Deep-Teal & Gold Silk Cuffs",
            "legs_style": "robeskirt", "p_legs": p_teal_silk, "p_underlegs": p_black_silk, "legs_label": "Circuit Prefect Diviner Apron & Silk Trousers",
            "p_feet": p_bronze, "p_boot_shaft": p_black_silk, "feet_label": "Six-Ministries Upturned Bronze-Sole Court Boots",
            "back_style": "cape", "p_back": p_black_gold, "back_label": "Circuit Prefect Stiffened Maze-Rank Mantle",
        }),
        ("archivist", "0.020000", "Censorate Grand Scroll-Inquisitor & Archivist · Rank VI (~65% Saffron-Gold)", {
            "slug": "archivist", "region": "ministries", "hold": {"R": "etno_khakkhara_ring_staff", "L": "etno_celadon_censor_lantern"},
            "head_style": "kasa_hat", "r_kasa": 0.245, "with_closed_mask": True,
            "p_head_main": p_black_silk, "p_head_trim": P("etn_saffron", 0.03, fabric="cloth.brocade.damask"),
            "head_label": "Grand Archivist Gold-Inlaid Kasa & Closed-Eye Porcelain Mask",
            "torso_style": "robe", "p_torso": P("etn_saffron", 0.04, fabric="cloth.brocade.damask"),
            "p_sleeve": P("etn_alabaster", 0.04, fabric="cloth.silk.slub"),
            "p_trim": p_black_gold, "p_belt": p_gold, "with_pauldrons": True, "p_pauldron": p_gold,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#dfa82c", "#141416", 6, ["office:book", "brush", "paper"], scheme="garment_white", with_closed_eye_medallion=True, brocade_metal=0.34, base_rough=0.36),
            "torso_label": "Grand Archivist Saffron-Gold Damask & Mulberry-Paper Robe",
            "p_glove_cuff": p_black_gold, "p_glove_hand": P("etn_alabaster", 0.04, fabric="cloth.silk.slub"),
            "gloves_label": "Grand Archivist Gold-Laced Census Cuffs",
            "legs_style": "robeskirt", "p_legs": P("etn_saffron", 0.04, fabric="cloth.brocade.damask"), "p_underlegs": p_black_silk,
            "legs_label": "Grand Archivist Saffron Wave-Brocade Split Robeskirt",
            "p_feet": p_black_silk, "feet_label": "Grand Archivist Gold-Piped Registry Boots",
            "back_style": "scroll_rack", "p_back": P("etn_alabaster", 0.04, fabric="cloth.silk.slub"), "p_back_accent": p_gold,
            "back_label": "Grand Archivist Twin Imperial Census Scroll-Rack",
        }),
        ("censor", "0.016000", "Censorate Inspector-General", {
            "slug": "censor", "region": "ministries", "hold": {"R": "etn_censor_iron_mace", "L": "etn_mulberry_register_and_brush"},
            "head_style": "bare_diadem", "n_piers": 3, "p_head_main": p_black_gold, "p_head_trim": p_gold, "p_spectacles": p_gold,
            "head_label": "Censorate Stepped Diadem & Smoked-Glass Examiner Spectacles",
            "torso_style": "robe", "p_torso": p_black_silk, "p_sleeve": p_black_silk, "p_trim": p_porcelain, "p_belt": p_gun,
            "with_plaque": True, "p_plaque": p_black_gold,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#f0ede4", 7, ["office:scale", "eye", "seal", "#7"], scheme="garment_white", with_closed_eye_medallion=True, brocade_metal=0.25, base_rough=0.40),
            "torso_label": "Censorate State-Black & White/Gold Circuit-Maze:7 Robe",
            "p_glove_cuff": p_black_silk, "p_glove_hand": P("etn_state_black", 0.04, fabric="leather.polished"),
            "gloves_label": "Censorate Ink-Black Seal Inspection Gloves",
            "p_legs": p_black_silk, "legs_label": "Censorate Charcoal-Black Silk Trousers",
            "p_feet": p_bronze, "p_boot_shaft": p_black_silk, "feet_label": "Censorate Bronze-Soled Inspector Boots",
            "back_style": "docket", "p_back": p_black_gold, "p_back_accent": p_bronze, "back_label": "Censorate Bronze-Bound Black-Ledger Dossier Case",
        }),
        ("minister", "0.012000", "Grand Chancellor / Six-Ministries Arch-Minister", {
            "slug": "minister", "region": "ministries", "hold": {"L": "etn_mulberry_register_and_brush"},
            "head_style": "guan_cap", "guan_h": 0.140, "p_head_main": p_black_gold, "p_head_trim": p_gold, "p_pin": p_gold,
            "head_label": "Grand Chancellor Five-Pier Gold Guan & Oculus Crown",
            "torso_style": "robe", "slv_ease": 0.024, "p_torso": p_black_gold, "p_sleeve": p_black_gold,
            "p_trim": p_gold, "p_shawl": p_gold, "p_belt": p_gold, "with_plaque": True, "p_plaque": p_gold,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#dfb038", 9, ["!gold", "high", "office:seal", "loop", "#9"], scheme="garment_gold", with_closed_eye_medallion=True, brocade_metal=0.55, base_rough=0.32),
            "torso_label": "Grand Chancellor State-Black & 24k-Gold Circuit-Maze:9 Court Robe",
            "p_glove_cuff": p_black_gold, "p_glove_hand": p_black_silk, "gloves_label": "Grand Chancellor Gold-Fret Silk Court Cuffs",
            "legs_style": "robeskirt", "p_legs": p_black_gold, "p_underlegs": p_black_silk, "legs_label": "Grand Chancellor Gold-Brocade Ceremonial Skirt",
            "p_feet": p_gold, "p_boot_shaft": p_black_silk, "feet_label": "Grand Chancellor Gilt-Soled Court Boots",
            "back_style": "halo_6", "p_back": p_gold, "p_back_accent": p_bronze, "back_label": "Grand Chancellor Six-Disc Imperial Seal Oculus Rig",
        }),

        # --- PILLAR I: THE SANCTUM — MASKED PROXIES & METALLIC TRUE HEIRS (8 POSITIVE TIERS) ---
        ("withdrawn_proxy", "0.006000", "Withdrawn Elder's Closed-Eye Porcelain Proxy · Rank VIII", {
            "slug": "withdrawn_proxy", "region": "sanctum", "hold": {"R": "etn_withdrawn_screen_stave"},
            "head_style": "porcelain_proxy_mask", "p_head_main": p_black_silk, "p_head_trim": p_celadon_silk,
            "mask_face_hex": "#f0ede4", "mask_rim_hex": "#7da88b",
            "head_label": "Withdrawn Proxy Smooth White Closed-Eye Porcelain Mask & Onyx Veil",
            "torso_style": "robe", "slv_ease": 0.025, "p_torso": p_black_silk, "p_sleeve": p_celadon_silk,
            "p_trim": p_celadon_silk, "p_shawl": p_celadon_silk, "p_belt": p_gold, "with_plaque": True, "p_plaque": p_porcelain,
            "plaque_pbr_fn": make_closed_eye_mask_pbr_fn("#f0ede4", "#dfb038", is_metal=False),
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#7da88b", 8, ["seal", "word", "loop"], scheme="garment_white", with_closed_eye_medallion=True, brocade_metal=0.20, base_rough=0.36),
            "torso_label": "Withdrawn Proxy Onyx-Black & Celadon Veiled Speaker Robe",
            "p_glove_cuff": p_black_silk, "p_glove_hand": p_porcelain, "gloves_label": "Withdrawn Proxy Porcelain-White Silk Seal Gloves",
            "legs_style": "robeskirt", "p_legs": p_black_silk, "p_underlegs": p_celadon_silk,
            "legs_label": "Withdrawn Proxy Onyx & Celadon Veiled Court Robeskirt",
            "p_feet": p_black_silk, "feet_label": "Withdrawn Proxy Whisper-Soled Sanctum Boots",
            "back_style": "cape", "p_back": P("etn_celadon", 0.04, bands=[B("bottom", 0.0, 0.18, "etn_p_screen", "etn_state_black", "etn_celadon", 0.25)], fabric="cloth.silk"),
            "back_label": "Withdrawn Proxy Pierced-Screen Celadon & Onyx Dorsal Veil",
        }),
        ("heir_warden_elder", "0.004500", "Quarantine Warden Elder (True Heir)", {
            "slug": "heir_warden_elder", "region": "sanctum", "caste": "true_heir", "hold": {"R": "etn_stepped_pier_halberd"},
            "head_style": "bare_diadem", "n_piers": 5, "p_head_main": p_gold, "p_head_trim": p_cel_porc,
            "head_label": "Warden Elder Five-Pier Gold & Celadon Deco Diadem",
            "torso_style": "robe", "slv_ease": 0.024, "p_torso": p_celadon_silk, "p_sleeve": p_teal_silk,
            "p_trim": p_goff_gold, "p_shawl": p_goff_gold, "p_belt": p_gold, "with_plaque": True, "p_plaque": p_gold,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#7da88b", "#d87a38", 9, ["!gold", "power", "shield", "loop"], scheme="garment_gold", with_closed_eye_medallion=True, goff_scales=True, brocade_metal=0.55, base_rough=0.30),
            "torso_label": "Warden Elder Lux-Celadon, Teal & Goff-Scale Court Robe",
            "p_glove_cuff": p_alab_trace, "p_glove_hand": p_celadon_silk, "gloves_label": "Warden Elder Pierced-Bronze & Celadon Cuffs",
            "p_legs": p_teal_silk, "legs_label": "True Heir Deep-Teal Silk Under-Trousers",
            "p_feet": p_goff_gold, "feet_label": "True Heir Gilt Goff-Scale Court Boots",
            "back_style": "halo_12", "p_back": p_gold, "p_back_accent": p_bronze, "back_label": "Twelve-Disc Closed-Eye Portable Lineage Halo",
        }),
        ("heir_restorer_lord", "0.004500", "Restorer Expeditionary Lord (True Heir)", {
            "slug": "heir_restorer_lord", "region": "sanctum", "caste": "true_heir", "hold": {"R": "etn_calling_tuning_stave"},
            "head_style": "calling_visor_casque", "n_piers": 3, "p_head_main": p_silver, "p_head_trim": p_bronze,
            "mask_face_hex": "#ccd2dc", "mask_rim_hex": "#8c6a38",
            "head_label": "Ancient Calling Cyan-Seam Visor & Stepped Crown",
            "torso_style": "cuirass", "cuirass_style": "ancient_hex", "p_torso": p_alab_trace, "p_sleeve": p_teal_silk,
            "p_trim": p_silver, "p_pauldron": p_silver, "p_belt": p_bronze,
            "torso_label": "Restorer Alabaster-Tracery & Silver Expeditionary Panoply",
            "plate_gauntlets": True, "p_glove_cuff": p_silver, "p_glove_hand": p_bronze, "gloves_label": "Restorer Titanium-Silver & Bronze Calling Gauntlets",
            "p_legs": p_teal_silk, "with_tassets": True, "p_tasset": p_silver, "legs_label": "Restorer Deep-Teal Breeches & Hinged Silver Tassets",
            "plate_greaves": True, "p_feet": p_cel_porc, "feet_label": "Restorer Celadon-Porcelain & Bronze Greaves",
            "back_style": "relik", "p_back": p_silver, "p_back_accent": p_bronze, "back_label": "Kept Ancient Cyan-Core Calling Relay Pack",
        }),
        ("heir_sentinel", "0.004500", "Sanctum Bronze-Tracery Tech-Sentinel · Rank VII (~75% Gold Plate)", {
            "slug": "heir_sentinel", "region": "sanctum", "caste": "true_heir", "type": "important_npc",
            "hold": {"R": "etn_stepped_pier_halberd", "L": "etno_tech_sentinel_buckler"},
            "head_style": "calling_visor_casque", "n_piers": 5, "p_head_main": p_gun, "p_head_trim": p_gold,
            "mask_face_hex": "#3c4350", "mask_rim_hex": "#dfb038",
            "head_label": "Sanctum Tech-Sentinel Stepped Casque & Cyan Calling Visor",
            "torso_style": "cuirass", "cuirass_style": "ancient_hex", "p_torso": p_gold, "p_sleeve": p_teal_silk,
            "p_trim": p_gun, "p_pauldron": p_gold, "p_belt": p_gold,
            "torso_label": "Tech-Sentinel 24k-Gold & Gunmetal Segmented Sanctum Chassis",
            "plate_gauntlets": True, "p_glove_cuff": p_gun, "p_glove_hand": p_gold, "gloves_label": "Tech-Sentinel Gunmetal & Gold Cyber-Gauntlets",
            "legs_style": "robeskirt", "p_legs": p_teal_silk, "p_underlegs": p_gun, "with_tassets": True, "p_tasset": p_gold,
            "legs_label": "Tech-Sentinel Deep-Teal Skirt & 24k-Gold Tassets",
            "plate_greaves": True, "p_feet": p_gun, "feet_label": "Tech-Sentinel Gunmetal & Gold Sabatons",
            "back_style": "cape", "p_back": P("etn_ochre", 0.04, bands=[B("bottom", 0.0, 0.16, "etn_p_maze_rank", "etn_gold", "etn_sanctum_teal", 0.25)], fabric="cloth.wool.fulled"),
            "back_label": "Tech-Sentinel Imperial Ochre-Gold & Teal Sanctum Cloak",
        }),
        ("heir_golden_yoroi_paladin", "0.003500", "True-Heir Deco-Gothic Goff-Scale Paladin · Rank IX-A (~95% 24k Gold)", {
            "slug": "goff_paladin", "region": "sanctum", "caste": "true_heir", "type": "important_npc",
            "hold": {"R": "etn_sanctum_jian", "L": "etno_paladin_gold_scabbard"},
            "head_style": "oculus_kettle_helm", "with_closed_mask": True, "p_head_main": p_goff_gold, "p_head_trim": p_gold,
            "p_mask": p_gold, "mask_face_hex": "#dfb038", "mask_rim_hex": "#7da88b", "mask_metal": True,
            "head_label": "True-Heir Goff-Scale 24k-Gold Deco Casque & Closed-Eye Visor",
            "torso_style": "cuirass", "cuirass_style": "talia_plate", "p_torso": p_goff_gold, "p_sleeve": p_celadon_silk,
            "p_trim": p_gold, "p_pauldron": p_goff_gold, "pauldron_lames": 5, "haute_piece": True, "p_belt": p_porcelain,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#dfb038", "#d87a38", 9, ["!gold", "power", "sword"], scheme="garment_gold", with_closed_eye_medallion=True, goff_scales=True, brocade_metal=0.92, base_rough=0.22),
            "torso_label": "Paladin 24k-Gold Stamped Goff-Scale Cuirass & Porcelain Sash",
            "plate_gauntlets": True, "p_glove_cuff": p_goff_gold, "p_glove_hand": p_gold,
            "gloves_label": "Paladin 24k-Gold Goff-Scale Plate Gauntlets",
            "p_legs": p_celadon_silk, "with_tassets": True, "tasset_lames": 5, "p_tasset": p_goff_gold,
            "legs_label": "Paladin 5-Lame Goff-Scale Tassets & Lux-Celadon Silk Breeches",
            "plate_greaves": True, "p_feet": p_goff_gold, "feet_label": "Paladin 24k-Gold Goff-Scale Greaves & Sabatons",
            "back_style": "halo_8", "p_back": p_gold, "p_back_accent": p_gold, "back_label": "Paladin Eight-Disc 24k-Gold Closed-Eye Ancestor Halo",
        }),
        ("heir_juggernaut", "0.003500", "True-Heir Stepped-Pier Sarcophagus War-Archon · Rank IX-B (100% Gold)", {
            "slug": "heir_juggernaut", "region": "sanctum", "caste": "true_heir", "type": "important_npc",
            "hold": {"R": "etno_archon_sarcophagus_cleaver"},
            "head_style": "oculus_kettle_helm", "with_closed_mask": True, "brim_w": 0.048,
            "p_head_main": p_gold, "p_head_trim": P("etn_lapis", 0.03, fabric="ceramic.mask.porcelain"),
            "p_mask": p_gold, "mask_face_hex": "#dfb038", "mask_rim_hex": "#1f5898", "mask_metal": True,
            "head_label": "War-Archon 24k-Gold & Lapis Stepped Sarcophagus War-Helm",
            "torso_style": "cuirass", "cuirass_style": "segmentata", "p_torso": p_gold, "p_sleeve": p_teal_silk,
            "p_trim": P("etn_lapis", 0.03, fabric="ceramic.mask.porcelain"), "p_pauldron": p_gold, "pauldron_lames": 4, "haute_piece": True, "p_belt": p_gold,
            "torso_label": "War-Archon 24k-Gold & Lapis Sarcophagus Fortress Cuirass",
            "plate_gauntlets": True, "p_glove_cuff": p_gold, "p_glove_hand": p_gun, "gloves_label": "War-Archon Labyrinth-Glyph 24k-Gold Vambraces",
            "legs_style": "robeskirt", "p_legs": p_teal_silk, "p_underlegs": p_gun, "with_tassets": True, "p_tasset": p_gold,
            "legs_label": "War-Archon Gold-and-Lapis Sarcophagus War-Kilt",
            "plate_greaves": True, "p_feet": p_gold, "feet_label": "War-Archon 24k-Gold Fortress Sabatons",
            "back_style": "halo_10", "p_back": p_gold, "p_back_accent": P("etn_lapis", 0.03, fabric="ceramic.mask.porcelain"),
            "back_label": "War-Archon Ten-Disc Sarcophagus Oculus Halo Pylon",
        }),
        ("heir_stalker", "0.003000", "Sanctum Gunmetal Veil-Stalker", {
            "slug": "heir_stalker", "region": "sanctum", "caste": "true_heir", "type": "important_npc",
            "hold": {"R": "etn_sanctum_jian", "L": "etn_sanctum_jian_sheath"},
            "head_style": "calling_visor_casque", "n_piers": 2, "p_head_main": p_gun, "p_head_trim": p_bronze,
            "mask_face_hex": "#3c4350", "mask_rim_hex": "#7da88b",
            "head_label": "Sanctum Gunmetal Veil-Stalker Cyan-Seam Casque",
            "torso_style": "cuirass", "cuirass_style": "ancient_hex", "p_torso": p_gun,
            "p_sleeve": P("etn_charcoal", 0.04, fabric="cloth.quilted.diamond"), "p_trim": p_celadon_silk, "p_pauldron": p_gun, "p_belt": p_bronze,
            "torso_label": "Sanctum Gunmetal & Celadon Veil-Stalker Brigandine",
            "plate_gauntlets": True, "p_glove_cuff": p_gun, "p_glove_hand": p_charcoal_wool,
            "gloves_label": "Veil-Stalker Gunmetal & Celadon Operative Gauntlets",
            "p_legs": P("etn_charcoal", 0.04, fabric="cloth.quilted.diamond"), "with_tassets": True, "p_tasset": p_gun,
            "legs_label": "Veil-Stalker Quilted Gunmetal Shadow Breeches",
            "plate_greaves": True, "p_feet": p_gun, "feet_label": "Veil-Stalker Gunmetal & Cyan-Trimmed Greaves",
            "back_style": "cape", "p_back": P("etn_state_black", 0.04, bands=[B("bottom", 0.0, 0.14, "etn_p_maze", "etn_celadon", "etn_state_black", 0.20)], fabric="cloth.silk"),
            "back_label": "Veil-Stalker Gunmetal-Satin Silent Shadow Cloak",
        }),
        ("heir_withdrawn_scion", "0.002500", "Withdrawn Lineage Scion (True Heir)", {
            "slug": "heir_withdrawn_scion", "region": "sanctum", "caste": "true_heir",
            "hold": {"R": "etn_withdrawn_screen_stave"},
            "head_style": "bare_veil_crown", "n_piers": 5, "p_head_main": p_gun, "p_head_trim": p_silver,
            "p_mask": p_silver, "mask_face_hex": "#ccd2dc", "mask_rim_hex": "#3c4350",
            "head_label": "Withdrawn Scion Five-Pier Silver Diadem & Closed-Eye Veil",
            "torso_style": "robe", "slv_ease": 0.024, "p_torso": p_teal_silk, "p_sleeve": p_celadon_silk,
            "p_trim": p_silver, "p_shawl": p_silver, "p_belt": p_silver, "with_plaque": True, "p_plaque": p_silver,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#1a4d54", "#d87a38", 9, ["!gold", "seal", "power", "loop"], scheme="garment_gold", with_closed_eye_medallion=True, goff_scales=True, brocade_metal=0.48, base_rough=0.30),
            "torso_label": "Withdrawn Scion Deep-Teal, Bronze-Orange & Silver Sanctuary Vestment",
            "p_glove_cuff": p_gun, "p_glove_hand": p_silver, "gloves_label": "Withdrawn Elongated Silver Finger-Sheaths",
            "p_legs": p_teal_silk, "legs_label": "Withdrawn Scion Deep-Teal Silk Trousers",
            "p_feet": p_silver, "feet_label": "Withdrawn Scion Brushed-Silver Goff-Scale Boots",
            "back_style": "halo_8_double", "p_back": p_silver, "p_back_accent": p_gun, "halo_rim_hex": "#ccd2dc", "halo_face_hex": "#3c4350",
            "back_label": "Withdrawn Twin-Oculus Eight-Disc Silver Lineage Halo",
        }),

        # --- ZERO-SHARE SOVEREIGNS & NAMED HEROES (`0.0` STRICTLY LAST!) ---
        ("eternian_primarch", "0.0", "The Primarch · Supreme Human Voice of the Sanctum", {
            "slug": "primarch", "region": "sanctum", "type": "important_npc", "hold": {},
            "head_style": "primarch_makeup", "p_head_main": p_porcelain, "p_head_trim": p_gold,
            "head_label": "Primarch Ceremonial Merit-Circuit Crown & Closed-Eye Celadon Seal",
            "torso_style": "robe", "slv_ease": 0.026, "shawl_w": 0.122, "shawl_drop": 0.100,
            "p_torso": p_black_gold, "p_sleeve": p_black_gold, "p_trim": p_gold, "p_shawl": p_black_gold,
            "p_belt": p_gold, "with_plaque": True, "p_plaque": p_cel_porc,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#dfb038", 9, ["!gold", "power", "high", "loop", "#1"], scheme="garment_gold", with_closed_eye_medallion=True, brocade_metal=0.68, base_rough=0.28),
            "torso_label": "Primarch Jet-Velvet, 24k-Gold Spiral & Celadon-Seal Sanctum Robes",
            "p_glove_cuff": P("etn_obsidian", 0.02, fabric="armor.lamellar.urushi"), "p_glove_hand": p_black_silk,
            "gloves_label": "Primarch Mirror-Urushi & 24k-Gold Court Vambraces",
            "legs_style": "robeskirt", "p_legs": p_black_gold, "p_underlegs": p_black_silk,
            "legs_label": "Primarch Diamond-Quilted Jet & 24k-Gold Court Wrap-Skirt",
            "p_feet": p_silver, "p_boot_shaft": p_black_gold, "feet_label": "Primarch Silver-Pewter & 24k-Gold Sanctum Boots",
            "back_style": "cape", "p_back": p_black_gold, "back_label": "Primarch Trailing 24k-Gold Circuit-Scroll Mantle",
        }),
        ("hero_warden_elder_of_sanctum", "0.0", "Warden-Elder Sõ-tẽ of the Inner Sanctum (True Heir)", {
            "slug": "hero_warden_elder", "region": "sanctum", "caste": "true_heir", "type": "important_npc",
            "hold": {"R": "etn_stepped_pier_halberd", "L": "etn_alabaster_tracery_pavise"},
            "head_style": "bare_diadem", "n_piers": 7, "pier_h": 0.036, "p_head_main": p_gold, "p_head_trim": p_cel_porc,
            "head_label": "Warden-Elder Sõ-tẽ Seven-Pier 24k-Gold & Celadon Arch-Crown",
            "torso_style": "cuirass", "cuirass_style": "talia_plate", "p_torso": p_goff_gold, "p_sleeve": p_celadon_silk,
            "p_trim": p_gold, "p_pauldron": p_goff_gold, "pauldron_lames": 5, "haute_piece": True, "p_belt": p_gold,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#7da88b", "#d87a38", 9, ["!gold", "power", "shield", "seal"], scheme="garment_gold", with_closed_eye_medallion=True, goff_scales=True, brocade_metal=0.72, base_rough=0.25),
            "torso_label": "Warden-Elder Sõ-tẽ Goff-Scale Gold & Lux-Celadon Sovereign Panoply",
            "plate_gauntlets": True, "p_glove_cuff": p_goff_gold, "p_glove_hand": p_cel_porc,
            "gloves_label": "Warden-Elder Sõ-tẽ Gilt Goff-Scale & Celadon Gauntlets",
            "legs_style": "robeskirt", "p_legs": p_celadon_silk, "p_underlegs": p_teal_silk, "with_tassets": True, "p_tasset": p_goff_gold,
            "legs_label": "Warden-Elder Sõ-tẽ Bronze-Orange Embroidered Celadon Court Skirt",
            "plate_greaves": True, "p_feet": p_goff_gold, "feet_label": "Warden-Elder Sõ-tẽ 24k-Gold Goff-Scale Sabatons",
            "back_style": "halo_12", "p_back": p_gold, "p_back_accent": p_gold, "back_label": "Warden-Elder Sõ-tẽ Twelve-Disc Supreme Ancestor Halo",
        }),
        ("hero_restorer_archon_of_veil", "0.0", "Restorer-Archon Kè-po of the Valley Veil (True Heir)", {
            "slug": "hero_restorer_archon", "region": "sanctum", "caste": "true_heir", "type": "important_npc",
            "hold": {"R": "etn_calling_tuning_stave", "L": "etn_porcelain_oculus_buckler"},
            "head_style": "calling_visor_casque", "n_piers": 5, "p_head_main": p_silver, "p_head_trim": p_gold,
            "mask_face_hex": "#ccd2dc", "mask_rim_hex": "#dfb038",
            "head_label": "Restorer-Archon Kè-po Five-Pier Silver Crown & Cyan Calling Visor",
            "torso_style": "cuirass", "cuirass_style": "ancient_hex", "p_torso": p_silver, "p_sleeve": p_teal_silk,
            "p_trim": p_gold, "p_pauldron": p_alab_trace, "pauldron_lames": 4, "haute_piece": True, "p_belt": p_gold,
            "torso_label": "Restorer-Archon Kè-po Brushed-Silver, Alabaster & Teal Calling Panoply",
            "plate_gauntlets": True, "p_glove_cuff": p_silver, "p_glove_hand": p_gold,
            "gloves_label": "Restorer-Archon Kè-po Cyan-Conduit Silver Gauntlets",
            "p_legs": p_teal_silk, "with_tassets": True, "tasset_lames": 5, "p_tasset": p_silver,
            "legs_label": "Restorer-Archon Kè-po Deep-Teal Silk & Silver Tasset Breeches",
            "plate_greaves": True, "p_feet": p_silver, "feet_label": "Restorer-Archon Kè-po Silver & Celadon Sabatons",
            "back_style": "relik", "p_back": p_silver, "p_back_accent": p_gold, "back_label": "Restorer-Archon Kè-po Twin-Pylon Cyan Calling Transceiver",
        }),
        ("hero_withdrawn_voice_of_sheritu", "0.0", "First Porcelain Voice of Sheritu · High Proxy of the Withdrawn", {
            "slug": "hero_voice_sheritu", "region": "sanctum", "type": "important_npc",
            "hold": {"R": "etn_withdrawn_screen_stave"},
            "head_style": "porcelain_proxy_mask", "p_head_main": p_black_gold, "p_head_trim": p_celadon_silk,
            "mask_face_hex": "#f0ede4", "mask_rim_hex": "#dfb038",
            "head_label": "Voice of Sheritu Unblemished Closed-Eye Lux Porcelain Mask & Cowl",
            "torso_style": "robe", "slv_ease": 0.026, "p_torso": p_black_silk, "p_sleeve": p_celadon_silk,
            "p_trim": p_porcelain, "p_shawl": p_cel_porc, "p_belt": p_gold, "with_plaque": True, "p_plaque": p_porcelain,
            "plaque_pbr_fn": make_closed_eye_mask_pbr_fn("#f0ede4", "#7da88b", is_metal=False),
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#7da88b", 9, ["~sèritu", "seal", "word", "loop"], scheme="garment_white", with_closed_eye_medallion=True, brocade_metal=0.35, base_rough=0.32),
            "torso_label": "Voice of Sheritu Onyx-Velvet, Celadon & Closed-Eye Porcelain Vestment",
            "p_glove_cuff": p_cel_porc, "p_glove_hand": p_porcelain, "gloves_label": "Voice of Sheritu Articulated Porcelain-Sheath Gloves",
            "legs_style": "robeskirt", "p_legs": p_black_silk, "p_underlegs": p_celadon_silk,
            "legs_label": "Voice of Sheritu Veiled Onyx & Celadon Sanctuary Skirt",
            "p_feet": p_porcelain, "p_boot_shaft": p_black_silk, "feet_label": "Voice of Sheritu Porcelain-Soled Sanctuary Boots",
            "back_style": "halo_8_double", "p_back": p_porcelain, "p_back_accent": p_gold, "halo_rim_hex": "#dfb038", "halo_face_hex": "#f0ede4",
            "back_label": "Voice of Sheritu Eight-Disc Closed-Eye Porcelain Oculus Halo",
        }),
        ("hero_grand_censor_of_fulcrum", "0.0", "Grand Censor Hò-èkèu of the Fulcrum Black-Ledger", {
            "slug": "hero_grand_censor", "region": "ministries", "type": "important_npc",
            "hold": {"R": "etn_censor_iron_mace", "L": "etn_mulberry_register_and_brush"},
            "head_style": "guan_cap", "guan_h": 0.145, "with_closed_mask": False,
            "p_head_main": p_black_gold, "p_head_trim": p_gold, "p_pin": p_gun,
            "head_label": "Grand Censor Hò-èkèu Iron-and-Gold Nine-Turn Guan Crown",
            "torso_style": "robe", "slv_ease": 0.025, "p_torso": p_black_silk, "p_sleeve": p_black_gold,
            "p_trim": p_porcelain, "p_shawl": p_black_gold, "p_belt": p_gun, "with_pauldrons": True, "p_pauldron": p_gun,
            "torso_pbr_fn": make_bufu_robe_pbr_fn("#141416", "#f0ede4", 9, ["office:scale", "eye", "beware:danger", "#9"], scheme="garment_white", with_closed_eye_medallion=True, brocade_metal=0.40, base_rough=0.35),
            "torso_label": "Grand Censor Hò-èkèu Matte State-Black & White/Gold Maze:9 Robe",
            "plate_gauntlets": True, "p_glove_cuff": p_gun, "p_glove_hand": p_black_silk,
            "gloves_label": "Grand Censor Iron-Bound Inquisitorial Gauntlets",
            "legs_style": "robeskirt", "p_legs": p_black_gold, "p_underlegs": p_black_silk, "with_tassets": True, "p_tasset": p_gun,
            "legs_label": "Grand Censor Gunmetal-Plated Fulcrum Court Skirt",
            "plate_greaves": True, "p_feet": p_gun, "feet_label": "Grand Censor Iron-Shod Censorate Sabatons",
            "back_style": "scroll_rack", "p_back": p_black_gold, "p_back_accent": p_gold,
            "back_label": "Grand Censor Twin Sealed Black-Book & Gold Warrant Scroll-Rack",
        }),
        ("hero_overseas_factor_of_farport", "0.0", "High Pelagic Factor Qò-nacre of the Ma-gè Quarter", {
            "slug": "hero_overseas_factor", "region": "farport_ma_ge", "caste": "overseas_voyager", "type": "important_npc",
            "hold": {"R": "farport_visitor_nacre_click_cylinder", "L": "etn_tone_champagne_flute"},
            "head_style": "overseas_nacre_crown", "n_spires": 9, "p_head_main": p_kelp_lac, "p_head_trim": p_nacre_scale, "p_spire": p_sea_ivory,
            "head_label": "High Factor Qò-nacre Nine-Spire Sea-Ivory & Kelp-Lacquer Arch-Crown",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "p_torso": p_nacre_scale,
            "p_sleeve": P("etn_pelagic_cyan", 0.03, fabric="cloth.oiled"),
            "p_trim": p_sea_ivory, "p_pauldron": p_nacre_scale, "pauldron_lames": 4, "haute_piece": True, "p_belt": p_kelp_lac,
            "torso_label": "High Factor Qò-nacre Iridescent Nacre-Lamellar & Pelagic Oil-Silk Panoply",
            "plate_gauntlets": True, "p_glove_cuff": p_sea_ivory, "p_glove_hand": p_nacre_scale,
            "gloves_label": "High Factor Carved Sea-Ivory & Mother-of-Pearl Vambraces",
            "legs_style": "robeskirt", "p_legs": p_pelagic_silk, "p_underlegs": p_nacre_scale, "with_tassets": True, "p_tasset": p_nacre_scale,
            "legs_label": "High Factor Pelagic Oil-Silk & Nacre-Scale Ceremonial Skirt",
            "p_feet": p_kelp_lac, "feet_label": "High Factor Sea-Ivory & Kelp-Lacquer Quarter Boots",
            "back_style": "cape", "p_back": p_pelagic_silk, "back_label": "High Factor Qò-nacre Abyssal Pelagic Oil-Silk & Nacre Sea-Mantle",
        }),
    ]


def get_battered_isle_tier_specs() -> List[Tuple[str, str, str, Dict[str, Any]]]:
    """Return ordered `(tier_id, share_str, tier_label, spec_dict)` for all 8 `battered_isle` (`bti_*`) tiers.
    100% Anti-Sanctum Inversion: `covers_face=False` on ALL 8 tiers, ripped-off *bufu* ghost-squares, open-eyed
    driftwood ship-figurehead badges, oiled `soundseal` storm-skins, and rustproof cupronickel / nickel-steel!
    """
    p_indigo = P("bti_sea_indigo", 0.06, fabric="cloth.weave.twill")
    p_indigo_fade = P("bti_indigo_faded", 0.06, fabric="cloth.cotton.coarse")
    p_slate = P("bti_storm_slate", 0.06, fabric="cloth.wool.fulled")
    p_sail_blk = P("bti_sail_black", 0.05, fabric="cloth.canvas.oiled")
    p_seal = P("bti_soundseal", 0.04, fabric="hide.sealslick.oiled")
    p_scorch = P("bti_scorched_hide", 0.06, fabric="leather.foundry.pigskin")
    p_cuproni = P("bti_cupronickel", 0.02, fabric="metal.paktong.brushed")
    p_nisteel = P("bti_nickel_steel", 0.03, fabric="metal.steel.hammered")
    p_verd_ni = P("bti_verdigris_ni", 0.04, fabric="metal.bronze.verdigris")
    p_driftwood = P("bti_driftwood", 0.06, fabric="cloth.bark.cedar")
    p_hemp = P("bti_hemp_rope", 0.06, bands=[B("bottom", 0.0, 0.16, "bti_p_basket", "bti_sea_indigo", "bti_hemp_rope", 0.25)], fabric="straw.reed.plaited")
    p_spider = P("bti_spider_cream", 0.03, fabric="cloth.silk.spider")

    return [
        ("bp_unmasked_rim_citizen", "0.240000", "Unmasked Rim-Terrace Exile Citizen (Bè-tõ-pò)", {
            "slug": "rim_citizen", "region": "rim_terraces", "hold": {"L": "battered_uncensored_broadsheet"},
            "head_style": "soft_cap", "with_brim": False, "front_figurehead_badge": True,
            "p_head_main": p_indigo_fade, "p_head_trim": p_driftwood,
            "head_label": "Bare-Stone Open Indigo Dock-Cap & Driftwood Pin",
            "torso_style": "robe", "p_torso": p_indigo, "p_sleeve": p_indigo_fade, "p_trim": p_slate, "p_belt": p_hemp,
            "torso_pbr_fn": make_bti_ripped_bufu_coat_pbr_fn("#263b58", "#1b2a40", "#b8a684", "#434d59"),
            "torso_label": "Washed Sea-Indigo Stripped Eternian Coat (Ripped-Off Bufu Ghost Square)",
            "p_glove_cuff": p_hemp, "p_glove_hand": p_seal, "gloves_label": "Tarred Hemp & Goat-Hide Terrace Work-Wraps",
            "p_legs": p_slate, "legs_label": "Patched Storm-Slate Cinder-Terrace Trousers",
            "p_feet": p_seal, "p_boot_shaft": p_indigo_fade, "feet_label": "Scoria-Stepped Rope-Soled Exile Dock-Shoes",
            "back_style": "creel", "p_back": p_hemp, "p_back_accent": p_driftwood,
            "back_label": "Hoisted Soundkelp & Palagonite Spring-Gourd Rim Creel",
        }),
        ("bp_kettle_hoist_rigger", "0.180000", "Kettle 90-Second Cliff-Hoist Rigger & Winchman", {
            "slug": "hoist_rigger", "region": "kettle_harbor", "hold": {"R": "battered_dike_grapple_hook"},
            "head_style": "soft_cap", "with_brim": True, "brim_w": 0.058, "brim_droop": 0.016,
            "p_head_main": p_seal, "p_head_trim": p_nisteel,
            "head_label": "Kettle Oiled Soundseal Open-Faced Storm Sou'wester",
            "torso_style": "short_tunic", "p_torso": p_seal, "p_sleeve": p_indigo_fade, "p_trim": p_nisteel,
            "p_baldric": p_nisteel, "p_belt": p_cuproni, "with_plaque": True, "p_plaque": p_nisteel,
            "torso_pbr_fn": make_bti_ripped_bufu_coat_pbr_fn("#2c2822", "#1d2126", "#bcc6cc", "#8c97a0", with_cupronickel_plates=True),
            "torso_label": "Soundseal Oilskin Jerkin & 90s Cliff-Hoist Nickel-Chain Harness",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_nisteel, "p_glove_hand": p_seal,
            "gloves_label": "Oiled Soundseal & Nickel-Chain Winch Gauntlets",
            "p_legs": P("bti_sail_black", 0.05, fabric="cloth.oilskin.tarred_seams"),
            "legs_label": "Salt-Crusted Oiled Canvas Kettle Cradle-Waders",
            "p_feet": p_nisteel, "p_boot_shaft": p_seal, "feet_label": "Cupronickel-Cleated Via-Ferrata Cliff-Stair Boots",
            "back_style": "hoist_chains", "p_back": p_hemp, "p_back_accent": p_cuproni,
            "back_label": "Counterweighted Twin-Chain Hoist Shackle & Coiled Hawser Rig",
        }),
        ("bp_crucible_nickel_smith", "0.150000", "Crucible-Terrace Cupronickel & Marine-Steel Smith", {
            "slug": "nickel_smith", "region": "crucible_terrace", "hold": {},
            "head_style": "soft_cap", "with_brim": False, "forehead_goggles": True,
            "p_head_main": p_scorch, "p_head_trim": p_cuproni,
            "head_label": "Crucible Smith Scorched Brow-Wrap & Raised Furnace Goggles",
            "torso_style": "cuirass", "cuirass_style": "lamellar",
            "p_torso": P("bti_cupronickel", 0.03, fabric="armor.scale.squamata"),
            "p_sleeve": p_scorch, "p_trim": p_scorch, "p_pauldron": p_cuproni, "p_belt": p_nisteel,
            "torso_label": "Scorched Soundseal Tunic & Rustproof Cupronickel Scale-Mail Apron",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_cuproni, "p_glove_hand": p_scorch,
            "gloves_label": "Riveted Cupronickel-Splinted Crucible Tongs-Gauntlets",
            "p_legs": p_scorch, "with_tassets": True, "p_tasset": p_cuproni,
            "legs_label": "Coked-Coal Soot-Canvas & Cupronickel-Chapped Forge Trousers",
            "plate_greaves": True, "poleyn": False, "sabatons": True, "p_feet": p_nisteel,
            "feet_label": "Nickel-Steel Toe-Capped Scoria-Foundry Boots",
            "back_style": "docket", "p_back": p_scorch, "p_back_accent": p_cuproni,
            "back_label": "Garnierite-Nickel Ingot & Coked-Coal Tuyere Bellows Pack",
        }),
        ("bp_blockade_lugger_corsair", "0.180000", "Black-Sail Blockade-Lugger Boarding Corsair", {
            "slug": "lugger_corsair", "region": "kettle_harbor",
            "hold": {"R": "battered_cupronickel_cutlass", "L": "battered_dike_grapple_hook"},
            "head_style": "soft_cap", "with_brim": False, "front_figurehead_badge": True,
            "p_head_main": p_sail_blk, "p_head_trim": p_cuproni,
            "head_label": "Black-Sailcloth Corsair Wrap & Open-Eyed Figurehead Cockade",
            "torso_style": "robe", "p_torso": p_indigo, "p_sleeve": p_sail_blk, "p_trim": p_cuproni,
            "p_baldric": p_nisteel, "p_belt": p_cuproni, "with_pauldrons": True, "p_pauldron": p_cuproni,
            "torso_pbr_fn": make_bti_ripped_bufu_coat_pbr_fn("#263b58", "#1b2a40", "#b8a684", "#bcc6cc", with_cupronickel_plates=True),
            "torso_label": "Stripped Eternian Naval Coat & Riveted Cupronickel Brigandine",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_cuproni, "p_glove_hand": p_seal,
            "gloves_label": "Cupronickel Boarding Vambraces & Salt-Leather Grip Gloves",
            "p_legs": p_sail_blk, "with_tassets": True, "p_tasset": p_cuproni, "bag": 0.020,
            "legs_label": "Tarred-Canvas Lugger Deck Slops & Cupronickel Tassets",
            "p_feet": p_seal, "feet_label": "High Oiled Soundseal & Nickel-Buckled Boarding Boots",
            "back_style": "hoist_chains", "p_back": p_sail_blk, "p_back_accent": p_nisteel,
            "back_label": "Collapsible Black-Sail Signal Tube & Dike-Grapnel Pack",
        }),
        ("bp_wash_face_forger_clerk", "0.130000", "Wash-Face Identity Forger & Free Block-Press Clerk", {
            "slug": "forger_clerk", "region": "plug_citadel", "hold": {"R": "battered_uncensored_broadsheet"},
            "head_style": "bare_diadem", "n_piers": 0, "p_head_main": p_indigo, "p_head_trim": p_cuproni, "p_loupe": p_cuproni,
            "head_label": "Free-Press Open Indigo Headband & Engraver's Temple Loupe",
            "torso_style": "robe", "p_torso": p_indigo, "p_sleeve": p_spider, "p_trim": p_slate,
            "p_baldric": p_scorch, "p_belt": p_nisteel, "with_plaque": True, "p_plaque": p_hemp,
            "torso_pbr_fn": make_bti_ripped_bufu_coat_pbr_fn("#263b58", "#181c26", "#e6dfd0", "#434d59", with_latin_sama_print=True),
            "torso_label": "Ink-Stained Indigo Smock (Ripped Bufu) & Latin/Sã-ma Lead-Type Bandolier",
            "p_glove_cuff": p_indigo_fade, "p_glove_hand": P("bti_ink_gall", 0.05, fabric="leather.buckskin"),
            "gloves_label": "Walnut-Gall Ink-Stained Printer Cuffs & Engraving Gloves",
            "p_legs": P("bti_ink_gall", 0.05, fabric="cloth.weave.twill"), "legs_label": "Counting-Court Charcoal Rag-Mill Trousers",
            "p_feet": p_scorch, "feet_label": "Quiet-Soled Stepped-Alley Cipher-Clerk Shoes",
            "back_style": "scroll_rack", "p_back": p_spider, "p_back_accent": p_cuproni,
            "back_label": "Free Block-Press Uncensored Broadsheet & Forbidden Latin Chart Case",
        }),
        ("bp_nine_hull_syndic", "0.120000", "Nine-Hull Court Factor-Captain & Bare-Lintel Syndic", {
            "slug": "nine_hull_syndic", "region": "factor_rim", "hold": {"R": "battered_cupronickel_cutlass"},
            "head_style": "morion_or_sallet", "with_crest": False, "brim_w": 0.056, "brim_lift": 0.020,
            "p_head_main": p_slate, "p_head_trim": p_verd_ni,
            "head_label": "Nine-Hull Syndic Verdigris-Trimmed Storm-Slate Sea-Bicorne",
            "torso_style": "robe", "slv_ease": 0.022, "p_torso": p_slate, "p_sleeve": p_spider,
            "p_trim": p_verd_ni, "p_shawl": p_cuproni, "p_belt": p_cuproni,
            "with_plaque": True, "p_plaque": p_driftwood, "plaque_pbr_fn": make_open_eyed_figurehead_pbr_fn(),
            "torso_pbr_fn": make_bti_ripped_bufu_coat_pbr_fn("#434d59", "#263b58", "#e6dfd0", "#4a7a6e", with_cupronickel_plates=True),
            "torso_label": "Syndic Storm-Slate & Spider-Silk Coat w/ Open-Eyed Figurehead Gorget",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_cuproni, "p_glove_hand": p_seal,
            "gloves_label": "Polished Paktong-Cupronickel Factor Cuffs & Sea-Gauntlets",
            "p_legs": p_indigo, "legs_label": "Nine-Hull Court Indigo-Twill Factor Breeches",
            "p_feet": p_seal, "p_boot_shaft": p_slate, "feet_label": "Cupronickel-Buckled Rim-Terrace Factor Boots",
            "back_style": "cape", "p_back": P("bti_storm_slate", 0.05, bands=[B("bottom", 0.0, 0.16, "bti_p_reed", "bti_verdigris_ni", "bti_storm_slate", 0.28)], fabric="cloth.wool.fulled"),
            "back_label": "Nine-Hull Syndicate Storm-Slate & Verdigris Sea-Cloak",
        }),

        # --- BATTERED ISLE ZERO-SHARE PC & LEADER (`0.0` STRICTLY LAST!) ---
        ("pc_wash_face_corsair", "0.0", "Wash-Face Defector-Corsair of Dark-Water Vault (PC)", {
            "slug": "pc_wash_face_corsair", "region": "dark_water_vault",
            "type": "pc", "char_type": "pc", "role": "pc",
            "hold": {"R": "battered_cupronickel_cutlass", "L": "battered_uncensored_broadsheet"},
            "head_style": "bare_diadem", "n_piers": 0, "p_head_main": p_indigo, "p_head_trim": p_cuproni,
            "head_pbr_fn": make_open_eyed_figurehead_pbr_fn(),
            "head_label": "Wash-Face Corsair Bare-Brow Indigo Bandana & Open-Eye Prow Clasp",
            "torso_style": "robe", "p_torso": p_indigo, "p_sleeve": p_sail_blk, "p_trim": p_cuproni,
            "p_baldric": p_nisteel, "p_belt": p_spider, "with_pauldrons": True, "p_pauldron": p_cuproni,
            "torso_pbr_fn": make_bti_ripped_bufu_coat_pbr_fn("#263b58", "#181c26", "#e6dfd0", "#bcc6cc", with_cupronickel_plates=True, with_latin_sama_print=True),
            "torso_label": "Defector-Corsair Slashed-Bufu Censorate Trench-Coat & Cupronickel Lames",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_cuproni, "p_glove_hand": p_seal,
            "gloves_label": "Asymmetric Cupronickel Parrying Vambrace & Tunnel-Rigging Gloves",
            "p_legs": p_seal, "with_tassets": True, "p_tasset": p_nisteel,
            "legs_label": "Dark-Water Sea-Tunnel Oilskin Breeches & Nickel Knee-Cops",
            "p_feet": p_sail_blk, "p_boot_shaft": p_seal, "feet_label": "Silent Tarred-Hemp & Soundseal Boarding Boots",
            "back_style": "cape", "p_back": p_sail_blk,
            "back_label": "Nocturnal Farport-Run Black-Sailcloth Smuggler Half-Cape",
        }),
        ("npc_jona_battered_isle_leader", "0.0", "Jona · First Speaker of the Council of Bare Lintels (Ruler NPC)", {
            "slug": "jona_leader", "region": "plug_citadel",
            "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
            "hold": {"R": "battered_cupronickel_cutlass"},
            "head_style": "bare_diadem", "n_piers": 0, "p_head_main": p_cuproni,
            "p_head_trim": P("bti_scoria_dark", 0.06, fabric="stone.obsidian.pancake_flaked"),
            "head_pbr_fn": make_open_eyed_figurehead_pbr_fn("#8c7a64", "#bcc6cc"),
            "head_label": "Jona's Bare-Stone Head Cupronickel Brow-Cord & Scoria Lintel Keystone",
            "torso_style": "cuirass", "cuirass_style": "talia_plate",
            "p_torso": p_indigo, "p_sleeve": p_spider, "p_trim": p_cuproni,
            "p_pauldron": p_cuproni, "pauldron_lames": 4, "haute_piece": True, "p_belt": p_verd_ni,
            "plaque_pbr_fn": make_open_eyed_figurehead_pbr_fn("#8c7a64", "#bcc6cc"), "p_plaque": p_driftwood,
            "torso_pbr_fn": make_bti_ripped_bufu_coat_pbr_fn("#263b58", "#1b2a40", "#e6dfd0", "#bcc6cc", with_cupronickel_plates=True),
            "torso_label": "Jona's Council of Bare Lintels Cupronickel-Armored Coat & Open-Eye Pectoral",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_cuproni, "p_glove_hand": p_seal,
            "gloves_label": "Jona's Brushed Paktong-Cupronickel Command Bracers",
            "legs_style": "robeskirt", "p_legs": p_indigo, "p_underlegs": p_slate, "with_tassets": True, "p_tasset": p_cuproni,
            "legs_label": "Jona's Cropped Storm-Indigo Martial Skirt & Cupronickel Lames",
            "p_feet": p_cuproni, "p_boot_shaft": p_hemp, "feet_label": "Jona's Salt-Linen Shin-Wraps & Cupronickel Citadel Boots",
            "back_style": "cape", "p_back": P("bti_sea_indigo", 0.04, bands=[B("bottom", 0.0, 0.18, "bti_p_reed", "bti_spider_cream", "bti_sea_indigo", 0.28)], fabric="cloth.wool.fulled"),
            "back_label": "Jona's Nine-Hull Syndicate Speaker Mantle of Bare-Stone Port",
        }),
    ]


# ===========================================================================================================
# 6. PARALLEL SHARD COMPILER, PEOPLES BUILDERS, HARD CANON AUDIT & MANIFEST WRITER
# ===========================================================================================================
SHARD_RANGES: Dict[str, Tuple[str, str, int, int]] = {
    "etn_m_0": ("eternian",      "m", 0,  6),
    "etn_m_1": ("eternian",      "m", 6,  12),
    "etn_m_2": ("eternian",      "m", 12, 18),
    "etn_m_3": ("eternian",      "m", 18, 24),
    "etn_m_4": ("eternian",      "m", 24, 30),
    "etn_m_5": ("eternian",      "m", 30, 35),
    "etn_m_6": ("eternian",      "m", 35, 40),
    "etn_f_0": ("eternian",      "f", 0,  6),
    "etn_f_1": ("eternian",      "f", 6,  12),
    "etn_f_2": ("eternian",      "f", 12, 18),
    "etn_f_3": ("eternian",      "f", 18, 24),
    "etn_f_4": ("eternian",      "f", 24, 30),
    "etn_f_5": ("eternian",      "f", 30, 35),
    "etn_f_6": ("eternian",      "f", 35, 40),
    "bti_m":   ("battered_isle", "m", 0,  8),
    "bti_f":   ("battered_isle", "f", 0,  8),
}


def _run_compile_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    culture, sex, idx0, idx1 = SHARD_RANGES[shard_id]
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    prefix = "etn" if culture == "eternian" else "bti"
    items_out: List[Dict[str, Any]] = []
    outfits_out: Dict[str, Dict[str, Any]] = {}

    with eternian_bti_pbr_scope():
        set_body(body_id)
        all_specs = get_eternian_tier_specs() if culture == "eternian" else get_battered_isle_tier_specs()
        for tid, _sh, _lbl, spec in all_specs[idx0:idx1]:
            its, outf = build_6slot_tier(culture, prefix, sex, tid, spec)
            items_out.extend(its)
            outfits_out[tid] = outf

    return shard_id, items_out, outfits_out, round(time.perf_counter() - t0, 2)


def _load_stefania_patch_readonly() -> Tuple[str, Dict[str, Any], Dict[str, Any]]:
    zh_path = OUT_MANIFEST_DIR / "z_heroes_ogadei_jona_dawron_stefania_manifest.json"
    if zh_path.exists():
        zh = json.loads(zh_path.read_text(encoding="utf-8"))
        for tp in zh.get("tier_patches", []):
            if tp.get("people_id") == "eternian" and tp.get("tier_id") == "pc_heir_stefania":
                m_o = copy.deepcopy(tp["male"])
                f_o = copy.deepcopy(tp["female"])
                m_o.setdefault("region", "sanctum")
                f_o.setdefault("region", "sanctum")
                m_o["godot_native"] = True
                f_o["godot_native"] = True
                return str(tp.get("label") or "Heir Stefania · Silver-Skinned Valley Survivor (PC)"), m_o, f_o
    raise FileNotFoundError(f"Expected pc_heir_stefania in {zh_path}!")


def _load_existing_13_etno_props_readonly() -> List[Dict[str, Any]]:
    em_path = OUT_MANIFEST_DIR / "eternian_manifest.json"
    if em_path.exists():
        em = json.loads(em_path.read_text(encoding="utf-8"))
        props = em.get("props", [])
        if isinstance(props, list) and len(props) > 0:
            return copy.deepcopy(props)
    return []


def build_peoples_entries(
    etn_m_outfits: Dict[str, Dict[str, Any]],
    etn_f_outfits: Dict[str, Dict[str, Any]],
    bti_m_outfits: Dict[str, Dict[str, Any]],
    bti_f_outfits: Dict[str, Dict[str, Any]],
) -> Tuple[Dict[str, Any], Dict[str, Any]]:
    etn_specs = get_eternian_tier_specs()
    stf_label, stf_m, stf_f = _load_stefania_patch_readonly()

    etn_tiers: List[List[Any]] = [[tid, float(Decimal(sh))] for tid, sh, _, _ in etn_specs]
    etn_tiers.append(["pc_heir_stefania", 0.0])

    etn_labels: Dict[str, str] = {tid: lbl for tid, _, lbl, _ in etn_specs}
    etn_labels["pc_heir_stefania"] = stf_label

    etn_m_all = copy.deepcopy(etn_m_outfits)
    etn_f_all = copy.deepcopy(etn_f_outfits)
    etn_m_all["pc_heir_stefania"] = stf_m
    etn_f_all["pc_heir_stefania"] = stf_f

    people_eternian: Dict[str, Any] = {
        "id": "eternian",
        "name": "The Eternal State",
        "note": (
            "Deco-Gothic + Qing-Song bureaucratic paper state ruled from the Sanctum by metallic-skinned True Heirs "
            "over Withdrawn Porcelain Proxies, Six Ministries & Censorate officials, Porcelain/Alabaster/Hayrant/Farport "
            "armies, Canal/Kiln/Tone/Glazier/Matok guilds, Farside Kelpers & Goat-Wrack Herders, and Farport Ma-gè "
            "Overseas Visitors (41 v2 1K PBR tiers; strict 0% red, 0% sun-ray, 100% closed-eye mask, and 0% Sengoku "
            "placeholder laws; godot/tools/godot_native_garments/eternian_native.py)."
        ),
        "ancestry": {"african": [0.05, 0.25], "asian": [0.55, 0.85], "caucasian": [0.10, 0.35]},
        "skin": ["#ebd3be", "#d8b496", "#c09674"],
        "hair": ["#120f0d", "#1c1714", "#2a221d"],
        "eyes": ["#2a1a10", "#3b2414", "#4a3520"],
        "grey": 0.45,
        "beard": 0.25,
        "styles": {
            "male": ["short02", "long01", "ponytail01"],
            "female": ["o4saken_chinesebob01", "elvs_braid_bun", "long01"],
        },
        "caste_presets": {
            "true_heir": {
                "skin": ["#d8b24a", "#c9ccd2", "#9c7a3c", "#5e9c86", "#4a5058"],
                "hair": ["#e2c062", "#d2d6dc", "#a88444", "#525860"],
                "eyes": ["#d8b24a", "#8fb8a0", "#c9ccd2", "#39d6e8"],
                "morph": {"height": [0.75, 1.0], "muscle": [0.45, 0.70]},
                "grey": 1.1,
                "skin_metal": 0.55,
            },
            "overseas_voyager": {
                "skin": ["#7c563c", "#644430", "#966c4c", "#523828"],
                "hair": ["#141820", "#2a3038", "#d8d4c8"],
                "eyes": ["#58686c", "#7a5c32", "#3a484e"],
                "morph": {"height": [0.55, 0.85], "muscle": [0.40, 0.68]},
            },
        },
        "tiers": etn_tiers,
        "tier_labels": etn_labels,
        "outfits": {"male": etn_m_all, "female": etn_f_all},
        "godot_native": True,
    }

    bti_specs = get_battered_isle_tier_specs()
    bti_tiers: List[List[Any]] = [[tid, float(Decimal(sh))] for tid, sh, _, _ in bti_specs]
    bti_labels: Dict[str, str] = {tid: lbl for tid, _, lbl, _ in bti_specs}

    people_battered_isle: Dict[str, Any] = {
        "id": "battered_isle",
        "name": "Battered Isle Exiles (Bè-tõ-pò)",
        "note": (
            "Unpainted Eternian Exiles, Farport click-creole hoist-riggers, cupronickel crucible smiths, and "
            "Four-Corridor maritime smugglers of Bare-Stone Port (Bè-tõ-pò, +85..+138 m crater rim & -28 m Kettle). "
            "Enforces 'No Mask Above the Door, No Chalk Upon the Cheek': 100% bare unpainted faces, open-eyed "
            "driftwood ship-figurehead badges, washed indigo/slate stripped ministry coats with ripped-off bufu "
            "ghost-stitch squares, soundseal storm-skins, and rustproof cupronickel/nickel-steel plates (0 closed-eye "
            "masks, 0 cheek-chalk, 0 Heirs' gold, 0 cyan Calling strips)."
        ),
        "ancestry": {"asian": [0.48, 0.80], "african": [0.10, 0.32], "caucasian": [0.10, 0.35]},
        "skin": ["#d8b08c", "#c4966e", "#a87a54", "#e4c2a2"],
        "hair": ["#14110f", "#241d18", "#382d24", "#cfd2d6"],
        "eyes": ["#2c1c12", "#3e2818", "#4e3a24"],
        "grey": 0.38,
        "beard": 0.35,
        "styles": {
            "male": ["short02", "ponytail01", "long01"],
            "female": ["elvs_braid_bun", "o4saken_chinesebob01", "long01"],
        },
        "tiers": bti_tiers,
        "tier_labels": bti_labels,
        "outfits": {"male": copy.deepcopy(bti_m_outfits), "female": copy.deepcopy(bti_f_outfits)},
        "godot_native": True,
    }

    return people_eternian, people_battered_isle


def _mesh_components(n_verts: int, T_arr: np.ndarray) -> List[np.ndarray]:
    if not len(T_arr):
        return [np.arange(n_verts)]
    rows = np.concatenate([T_arr[:, 0], T_arr[:, 1], T_arr[:, 2], T_arr[:, 1], T_arr[:, 2], T_arr[:, 0]])
    cols = np.concatenate([T_arr[:, 1], T_arr[:, 2], T_arr[:, 0], T_arr[:, 0], T_arr[:, 1], T_arr[:, 2]])
    g = csr_matrix((np.ones(len(rows), dtype=np.uint8), (rows, cols)), shape=(n_verts, n_verts))
    _, labels = connected_components(g, directed=False)
    order = np.argsort(labels)
    splits = np.flatnonzero(np.diff(labels[order])) + 1
    return [grp for grp in np.split(order, splits) if len(grp) > 1]


def _dense_tri_samples(P_arr: np.ndarray, T_arr: np.ndarray) -> np.ndarray:
    if not len(T_arr):
        return P_arr
    va, vb, vc = P_arr[T_arr[:, 0]], P_arr[T_arr[:, 1]], P_arr[T_arr[:, 2]]
    return np.vstack([P_arr, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])


def verify_all_outputs(
    peoples_list: Sequence[Dict[str, Any]],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    kept_props: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 288 and len(female_items) == 288, (
        f"Expected 288M + 288F = 576 garments (480 etn_* + 96 bti_*), got {len(male_items)}M + {len(female_items)}F!"
    )

    m_slot_map: Dict[str, Dict[str, Any]] = {}
    f_slot_map: Dict[str, Dict[str, Any]] = {}
    props_allowed: Dict[str, Tuple[str, ...]] = dict(PARALLEL_E1_PROP_HANDS)

    for pf_p in (GODOT_CHAR_DIR / "props.json", GODOT_CHAR_DIR / "godot_native_props.json"):
        if pf_p.exists():
            for pr in json.loads(pf_p.read_text(encoding="utf-8")).get("props", []):
                h = pr.get("hand")
                if h:
                    props_allowed[pr["id"]] = tuple(sorted(set(props_allowed.get(pr["id"], ())) | {h}))

    for mp in sorted(OUT_MANIFEST_DIR.glob("*_manifest.json")):
        if mp.name == "eternian_manifest.json":
            continue
        d = json.loads(mp.read_text(encoding="utf-8"))
        for it in d.get("male_items", []):
            m_slot_map[it["id"]] = it
        for it in d.get("female_items", []):
            f_slot_map[it["id"]] = it
        for pr in d.get("props", []):
            h = pr.get("hand")
            if h:
                props_allowed[pr["id"]] = tuple(sorted(set(props_allowed.get(pr["id"], ())) | {h}))

    for pr in kept_props:
        h = pr.get("hand")
        if h:
            props_allowed[pr["id"]] = tuple(sorted(set(props_allowed.get(pr["id"], ())) | {h}))

    for it in male_items:
        m_slot_map[it["id"]] = it
    for it in female_items:
        f_slot_map[it["id"]] = it

    # 1. Verify exact Decimal("1.000000") share sums, 0.0-last ordering, 6 slots/tier, 0 forbidden props, & bti unmasked law
    for ppl in peoples_list:
        pid = ppl["id"]
        assert len(ppl.get("hair", [])) > 0, f"{pid}: hair array must never be empty!"
        if pid == "eternian":
            assert len(ppl["tiers"]) == 41, f"eternian expected 41 tiers, got {len(ppl['tiers'])}"
        elif pid == "battered_isle":
            assert len(ppl["tiers"]) == 8, f"battered_isle expected 8 tiers, got {len(ppl['tiers'])}"

        pos_shares = [Decimal(f"{float(w):.6f}") for _, w in ppl["tiers"] if float(w) > 0.0]
        assert sum(pos_shares) == Decimal("1.000000"), f"{pid}: positive shares sum to {sum(pos_shares)} != 1.000000!"
        seen_zero = False
        for tid, w in ppl["tiers"]:
            if float(w) == 0.0:
                seen_zero = True
            else:
                assert not seen_zero, f"{pid}: positive tier {tid} placed after 0.0-share tier!"

        for sex_k, s_ch, slot_map in (("male", "m", m_slot_map), ("female", "f", f_slot_map)):
            outfits = ppl["outfits"][sex_k]
            assert set(outfits.keys()) == {t[0] for t in ppl["tiers"]}, f"{pid}.{sex_k} tier/outfit mismatch!"
            for tid, _ in ppl["tiers"]:
                outf = outfits[tid]
                assert outf.get("region"), f"{pid}.{sex_k}.{tid} missing region!"
                for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                    gid = outf.get(sl)
                    assert gid and gid in slot_map and slot_map[gid]["slot"] == sl, f"{pid}.{sex_k}.{tid}.{sl} invalid gid={gid}!"
                    if pid == "eternian" and tid != "pc_heir_stefania":
                        assert str(gid).startswith(f"etn_{s_ch}_"), f"eternian.{tid}.{sl} must use native etn_{s_ch}_*, got {gid}"
                    elif pid == "battered_isle":
                        assert str(gid).startswith(f"bti_{s_ch}_"), f"battered_isle.{tid}.{sl} must use bti_{s_ch}_*, got {gid}"
                        if sl == "head":
                            assert not slot_map[gid].get("covers_face", False) and "Human.lips" not in slot_map[gid].get("hide_parts", []), (
                                f"Battered Isle Anti-Sanctum violation: {gid} covers face!"
                            )
                hold = outf.get("hold") or {}
                for hk, prop_id in hold.items():
                    assert prop_id not in FORBIDDEN_LEGACY_PROPS, (
                        f"Forbidden Sengoku/Ninja prop {prop_id!r} still in {pid}.{sex_k}.{tid}.hold.{hk}!"
                    )
                    assert prop_id in props_allowed and hk in props_allowed[prop_id], (
                        f"Invalid prop/hand {prop_id!r} in {pid}.{sex_k}.{tid}.hold.{hk} (allowed={props_allowed.get(prop_id)})"
                    )

    # 2. Verify all 576 GLBs + gshapes: >=3 PBR images, UV2, 0% Red on eternian, 0 Head weights on non-head, <=18mm island gap
    max_island_mm = 0.0
    max_bare_head_mm = 0.0
    tot_etn_red_px = 0

    for body_id, batch in (("mpfb_male", male_items), ("mpfb_female", female_items)):
        set_body(body_id)
        top_z = float(core.TOP)
        y_head = float(core.RIG.jpos[core.RIG.J["Head"]][1])
        bj, bb = glbio.read_glb((GODOT_CHAR_DIR / "pieces" / body_id / "base.glb").read_bytes())
        bnd = next(n for n in bj["nodes"] if "mesh" in n)
        bpr = bj["meshes"][bnd["mesh"]]["primitives"][0]
        BP = glbio.accessor(bj, bb, bpr["attributes"]["POSITION"]).astype(np.float64)
        BT = glbio.accessor(bj, bb, bpr["indices"]).reshape(-1, 3)
        body_dense = _dense_tri_samples(BP, BT)
        body_tree = cKDTree(body_dense)
        skull_tree = cKDTree(body_dense[body_dense[:, 1] >= y_head - 0.04])

        for it in batch:
            gid = it["id"]
            slot = it["slot"]
            gp = GODOT_CHAR_DIR / it["glb"]
            gsh = gp.with_suffix(".gshapes.bin")
            assert gp.is_file() and gp.stat().st_size > 4096, f"Missing/empty GLB: {gp}"
            assert gsh.is_file() and gsh.stat().st_size > 64, f"Missing/empty gshapes: {gsh}"

            j, b = glbio.read_glb(gp.read_bytes())
            assert len(j.get("images", [])) >= 3, f"{gid} has <3 PBR textures!"
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert req in at, f"{gid} missing {req}!"

            if gid.startswith("etn_"):
                im0 = j["images"][0]
                bv0 = j["bufferViews"][im0["bufferView"]]
                raw0 = b[bv0.get("byteOffset", 0): bv0.get("byteOffset", 0) + bv0["byteLength"]]
                rgb01 = np.asarray(Image.open(io.BytesIO(raw0)).convert("RGB"), dtype=np.float32) / 255.0
                rpx = count_red_pixels_srgb01(rgb01)
                tot_etn_red_px += rpx
                assert rpx == 0, f"Eternian 0%-Red violation on {gid}: {rpx} red pixels!"

            P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
            T_arr = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3)

            if slot == "torso":
                med_m = np.abs(P_arr[:, 0]) <= 0.115
                if med_m.any():
                    y_max = float(P_arr[med_m, 1].max())
                    assert y_max <= top_z - 0.008 + 1e-3, f"{gid} medial neckline y_max={y_max:.4f} > TOP-0.008 ({top_z - 0.008:.4f})!"

            if slot != "head" and j.get("skins"):
                sk_joints = j["skins"][0]["joints"]
                j_names = [str(j["nodes"][ni].get("name", "")).split(":")[-1] for ni in sk_joints]
                head_set = [
                    idx for idx, nm in enumerate(j_names)
                    if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
                ]
                if head_set:
                    J0 = glbio.accessor(j, b, at["JOINTS_0"])
                    W0 = glbio.accessor(j, b, at["WEIGHTS_0"])
                    bad_v = int((np.isin(J0, head_set) & (W0 > 0)).any(axis=1).sum())
                    assert bad_v == 0, f"{gid} ({slot}) has {bad_v} vertices weighted to Head/face_*!"

            if slot == "head" and not it.get("covers_hair", False) and not it.get("covers_face", False):
                d_sk, _ = skull_tree.query(P_arr)
                med_mm = float(np.median(d_sk)) * 1000.0
                max_bare_head_mm = max(max_bare_head_mm, med_mm)
                assert med_mm <= 12.0, f"{gid} bare-head circlet/diadem hovers {med_mm:.2f}mm > 12.0mm!"

            comps = _mesh_components(len(P_arr), T_arr)
            if len(comps) >= 2:
                max_len = max(len(c) for c in comps)
                for comp in comps:
                    if len(comp) == max_len or len(comp) > 280:
                        continue
                    cp_chk = P_arr[comp]
                    d_body = float(body_tree.query(cp_chk)[0].min())
                    other_v = np.ones(len(P_arr), dtype=bool)
                    other_v[comp] = False
                    other_t = other_v[T_arr].all(axis=1)
                    ref_dense = P_arr[other_v]
                    if other_t.any():
                        ref_dense = np.vstack([ref_dense, _dense_tri_samples(P_arr, T_arr[other_t])])
                    d_garm = float(cKDTree(ref_dense).query(cp_chk)[0].min())
                    d_min_mm = min(d_body, d_garm) * 1000.0
                    max_island_mm = max(max_island_mm, d_min_mm)
                    assert d_min_mm <= 18.0, f"{body_id}/{gid} island ({len(comp)}v) floats {d_min_mm:.2f}mm > 18.0mm!"

    print(
        f"[VERIFY PASS] All 576 1K PBR garments (480 etn_* + 96 bti_*) & 2 peoples verified: "
        f"etn_red_px={tot_etn_red_px}, 0 Head-weight leaks, max_bare_head={max_bare_head_mm:.2f}mm, "
        f"max_island_gap={max_island_mm:.2f}mm <= 18.0mm."
    )


def main() -> None:
    t0 = time.perf_counter()
    kept_props = _load_existing_13_etno_props_readonly()
    assert len(kept_props) == 13, f"Expected 13 existing props in eternian_manifest.json, got {len(kept_props)}!"

    shards = list(SHARD_RANGES.keys())
    print(f"[eternian_native] Compiling 576 M+F 1K PBR garments (480 etn_* + 96 bti_*) across {len(shards)} workers...")
    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}

    with ProcessPoolExecutor(max_workers=min(16, len(shards))) as pool:
        for sid, items_out, outfits_out, sec_s in pool.map(_run_compile_shard, shards):
            shard_items[sid] = items_out
            shard_outfits[sid] = outfits_out
            print(f"  [shard {sid:<8}] compiled {len(items_out):>3} garments in {sec_s:>6.2f}s")

    male_items = sum((shard_items[f"etn_m_{k}"] for k in range(7)), []) + shard_items["bti_m"]
    female_items = sum((shard_items[f"etn_f_{k}"] for k in range(7)), []) + shard_items["bti_f"]

    etn_m_outfits: Dict[str, Dict[str, Any]] = {}
    etn_f_outfits: Dict[str, Dict[str, Any]] = {}
    for k in range(7):
        etn_m_outfits.update(shard_outfits[f"etn_m_{k}"])
        etn_f_outfits.update(shard_outfits[f"etn_f_{k}"])

    people_eternian, people_battered_isle = build_peoples_entries(
        etn_m_outfits, etn_f_outfits, shard_outfits["bti_m"], shard_outfits["bti_f"]
    )
    peoples_list = [people_eternian, people_battered_isle]

    verify_all_outputs(peoples_list, male_items, female_items, kept_props)

    clean_m = [{k: v for k, v in it.items() if k != "_body"} for it in male_items]
    clean_f = [{k: v for k, v in it.items() if k != "_body"} for it in female_items]
    m_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_m)
    f_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_f)
    p_bytes = sum((GODOT_CHAR_DIR / p["glb"]).stat().st_size for p in kept_props if (GODOT_CHAR_DIR / p["glb"]).exists())
    avg_kb = (m_bytes + f_bytes) / 1024.0 / max(1, len(clean_m) + len(clean_f))
    total_mb = (m_bytes + f_bytes + p_bytes) / (1024.0 * 1024.0)
    elapsed = round(time.perf_counter() - t0, 2)

    OUT_MANIFEST_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_MANIFEST_DIR / "eternian_manifest.json"
    payload: Dict[str, Any] = {
        "compiler_version": 2,
        "culture": "eternian",
        "module": "eternian",
        "compile_seconds": elapsed,
        "male_count": len(clean_m),
        "female_count": len(clean_f),
        "prop_count": len(kept_props),
        "avg_garment_kb": round(avg_kb, 1),
        "total_glb_mb": round(total_mb, 2),
        "people": people_eternian,
        "peoples": peoples_list,
        "male_items": clean_m,
        "female_items": clean_f,
        "props": kept_props,
    }
    out_path.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")
    print(
        f"[GODOT-NATIVE v2 OK] eternian (41 tiers) + battered_isle (8 tiers): "
        f"{len(clean_m)}M + {len(clean_f)}F = {len(clean_m) + len(clean_f)} garments "
        f"(avg {avg_kb:.1f} KB) + {len(kept_props)} preserved props ({total_mb:.2f} MiB) "
        f"compiled in {elapsed:.2f}s -> {out_path}"
    )


if __name__ == "__main__":
    main()
