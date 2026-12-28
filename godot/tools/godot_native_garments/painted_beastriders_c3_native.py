#!/usr/bin/env python3
"""Wave W9A — Cluster 3 Painted Men (`14+1` tiers + body-paint masks) & Beast Riders (`+4` tiers + `3` Rulers)
1K PBR Fits & 16 Sculpted Hand Props Builder (`godot/tools/godot_native_garments/painted_beastriders_c3_native.py`).

Strict Isolation & Architectural Compliance:
  - Writes ONLY isolated manifest `godot/tools/godot_native_garments/out/z_painted_beastriders_c3_manifest.json`
    plus unique `pmn_n_{m,f}_*`, `brn_{m,f}_*`, `skin_*` `.glb`+`.gshapes.bin` files in `godot/data/characters/pieces/`
    and 16 sculpted 1K PBR hand props in `godot/data/characters/pieces/props/*.glb`.
  - NEVER runs `merge_native_overlay.py` and NEVER touches `kit_godot_native.json`, `godot_native_peoples.json`,
    `godot_native_props.json`, `props.json`, `peoples.json`, `comments.json`, `base_godot_native.gshapes.bin`,
    or `core/charactermodels/`!
  - Compiles via `ProcessPoolExecutor(max_workers=6)` keeping average garment `.glb` well below `< 350 KB`.
  - Painted Men taboos strictly enforced: `0` bamboo, `0` fired pottery, `0` legacy Tlingit totems/formlines,
    `0.00` metallic across all Painted Men garments & props, contrasting matte mineral pipeclay/celadonite/ochre
    (`rough=0.92`) with glossy pinyon-pine pitch (`rough=0.22`), conchoidal obsidian (`rough=0.16`), and abalone/dentalium nacre.
  - Beast Riders taboos strictly enforced: `0` electricity, `0` IC engines, preserving all 12 existing `beast_riders`
    native tiers and 3 PC heroes via non-destructive `tier_patches`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
import copy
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
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
CHAR_TOOLS = CORE_CHAR_DIR / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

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
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape, pauldron  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, head_rings, crown_band, brim, crest, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# 1. PALETTES, CANONICAL PATTERNS, PROCEDURAL MOTIFS & MIXED-ORM PBR HOOK (`0.92` OCHRE vs `0.22` PITCH)
# ===========================================================================================================

C3_PALETTE_HEX: Dict[str, str] = {
    # Painted Men (Payntja-Mana — Danxia ochres, pipeclay, celadonite, pinyon pitch, obsidian, abalone, sage/dogbane)
    "pmn_red_ochre":       "#9e2416",
    "pmn_crimson_hi":      "#c4301c",
    "pmn_yellow_ochre":    "#cc8c22",
    "pmn_pipeclay":        "#ede8dc",
    "pmn_ash_grey":        "#c8c2b4",
    "pmn_charcoal":        "#18181c",
    "pmn_celadonite":      "#1c6b63",
    "pmn_celadonite_hi":   "#2d9689",
    "pmn_oak_bark":        "#8a5d3c",
    "pmn_juniper_bark":    "#593b26",
    "pmn_sagebrush":       "#9c8e69",
    "pmn_dogbane":         "#b59e6b",
    "pmn_bunchgrass":      "#bfa86e",
    "pmn_pinyon_pitch":    "#211914",
    "pmn_obsidian":        "#121417",
    "pmn_abalone":         "#6ec4b8",
    "pmn_dentalium":       "#f0ebe0",
    "pmn_pronghorn":       "#a87b4c",
    "pmn_winter_pelt":     "#69523d",
    "pmn_bone_seed":       "#dfd5be",
    "pmn_brine_crust":     "#e6e2d8",
    "pmn_camas_roast":     "#5c3648",
    # Beast Riders (+4 Tribal Tiers & 3 Named Faction Rulers)
    "brn_canopy_moss":     "#2e5233",
    "brn_quetzal_emerald": "#18825b",
    "brn_quetzal_azure":   "#166d8f",
    "brn_quetzal_teal":    "#19636b",
    "brn_claw_jade":       "#2e8f4e",
    "brn_tapa_ecru":       "#d8ccb4",
    "brn_spider_silk":     "#ede6d5",
    "brn_golden_cable":    "#e0b443",
    "brn_spinneret_dark":  "#2b211c",
    "brn_bat_membrane":    "#231f28",
    "brn_bat_slate":       "#383342",
    "brn_echo_ivory":      "#dfd6c1",
    "brn_osteoderm_tan":   "#8c7352",
    "brn_osteoderm_dark":  "#4f3e2b",
    "brn_prism_resin":     "#2a6b6e",
    "brn_river_hide":      "#544332",
    "brn_gar_scale":       "#475c44",
    "brn_buckskin":        "#a67846",
    "brn_smoked_hide":     "#69482a",
    "brn_ironwood":        "#3b2618",
    "brn_liana_bark":      "#4e3824",
    "brn_quill_red":       "#b83224",
    "brn_quill_ochre":     "#d88c28",
    "brn_quill_turq":      "#2c8c99",
    "brn_pazyryk_crimson": "#8d2224",
    "brn_pazyryk_felt":    "#dfd4be",
    "brn_pazyryk_gold":    "#d69e36",
    "brn_archaeo_amber":   "#b86b2b",
    "brn_archaeo_plum":    "#472c38",
    "brn_sandstone_red":   "#a8462c",
    "brn_girder_steel":    "#6e757d",
    "brn_girder_dark":     "#3a3f45",
    "brn_girder_redlead":  "#9e3e22",
    "brn_tricorn_horn":    "#332b24",
    "brn_crab_crimson":    "#9e1e1c",
    "brn_crab_vermilion":  "#c93824",
    "brn_gilt_bronze":     "#dca842",
    "brn_mead_gourd":      "#b8782e",
}

# Strictly canonical patterns: ZERO legacy `painted-men/tlingit-*` or `chilkat-*`!
C3_PATTERNS: Dict[str, str] = {
    "pmn_rarrk_sheet":  "painted/rarrk-bark",
    "brn_awning":       "beast-riders/awning",
    "brn_bone_inlay":   "beast-riders/bone-inlay",
    "brn_claw_tap":     "beast-riders/claw-tapestry",
    "brn_cloth_1":      "beast-riders/cloth-1",
    "brn_cloth_2":      "beast-riders/cloth-2",
    "brn_cloth_3":      "beast-riders/cloth-3",
    "brn_cloth_4":      "beast-riders/cloth-4",
    "brn_cloth_5":      "beast-riders/cloth-5",
    "brn_cloth_6":      "beast-riders/cloth-6",
    "brn_crab_lacquer": "beast-riders/crab-carapace-lacquer",
    "brn_emblem":       "beast-riders/emblem",
    "brn_hairpipe":     "beast-riders/hairpipe-bone-breastplate",
    "brn_quillwork":    "beast-riders/lakota-quillwork-yoke",
    "brn_pennant":      "beast-riders/pennant",
    "brn_plaque":       "beast-riders/plaque",
    "brn_quetzal_lam":  "beast-riders/quetzal-saurian-lamellar",
    "brn_saddle":       "beast-riders/saddle",
    "brn_pazyryk":      "beast-riders/scythian-pazyryk-felt",
    "brn_sabercat":     "beast-riders/tiger-sabercat-pelt",
    "brn_totem":        "beast-riders/totem",
    "brn_trim":         "beast-riders/trim",
}


def _custom_c3_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    base = style.split(":")[0] if isinstance(style, str) else ""
    H, W = max(int(h), 1), max(int(w), 1)
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H
    fg_a = np.asarray(fg, dtype=np.float64)
    bg_a = np.asarray(bg, dtype=np.float64)
    img = np.empty((H, W, 3), dtype=np.float64)
    img[:] = bg_a

    if base == "pmn_rarrk_crosshatch":
        nx = max(3.0, round(5.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.5)))
        cu = (u * nx) % 1.0 - 0.5
        cv = (v * ny) % 1.0 - 0.5
        diam = np.abs(cu) + np.abs(cv)
        zone = (np.floor(u * nx).astype(int) + np.floor(v * ny).astype(int)) % 4
        hatch_a = (((u * nx * 16.0 + v * ny * 16.0) % 1.0) < 0.34)
        hatch_b = (((u * nx * 16.0 - v * ny * 16.0) % 1.0) < 0.34)
        img[zone == 0] = C["pmn_red_ochre"]
        img[zone == 1] = C["pmn_yellow_ochre"]
        img[zone == 2] = C["pmn_celadonite"]
        img[zone == 3] = bg_a
        img[hatch_a & (zone % 2 == 0)] = C["pmn_pipeclay"]
        img[hatch_b & (zone % 2 == 1)] = fg_a
        border = (np.abs(diam - 0.48) < 0.045) | (np.abs(cu) < 0.028)
        spine_ribs = (np.abs(cu) < 0.14) & (((v * ny * 10.0) % 1.0) < 0.24) & (diam < 0.44)
        img[border] = C["pmn_charcoal"]
        img[spine_ribs] = C["pmn_pipeclay"]
        tex = lib.sample_pattern_motif("painted/rarrk-bark", W, H, fg_a, bg_a, aspect=aspect, blend=0.28)
        return np.clip(0.54 * img + 0.46 * tex, 0.0, 1.0)

    if base == "pmn_hand_track_rings":
        nx = max(1.0, round(2.0 * max(aspect, 0.6)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        r = np.hypot(gu, gv)
        ring1 = (r >= 0.72) & (r <= 0.84)
        ring2 = (r >= 0.56) & (r <= 0.65)
        ang = np.arctan2(gv, gu)
        track_dots = (r >= 0.87) & (r <= 0.96) & (np.cos(16.0 * ang) > 0.35)
        spray_halo = r < 0.54
        palm = ((gu / 0.20) ** 2 + ((gv - 0.10) / 0.20) ** 2) <= 1.0
        f_mid = (np.abs(gu - 0.00) < 0.036) & (gv >= -0.34) & (gv <= 0.02)
        f_idx = (np.abs(gu + 0.09 - 0.08 * (gv + 0.10)) < 0.034) & (gv >= -0.30) & (gv <= 0.04)
        f_rng = (np.abs(gu - 0.09 + 0.08 * (gv + 0.10)) < 0.034) & (gv >= -0.30) & (gv <= 0.04)
        f_lit = (np.abs(gu - 0.17 + 0.16 * (gv + 0.06)) < 0.030) & (gv >= -0.22) & (gv <= 0.08)
        f_thm = (np.abs(gu + 0.20 - 0.42 * (gv - 0.08)) < 0.036) & (gv >= -0.08) & (gv <= 0.18)
        hand = palm | f_mid | f_idx | f_rng | f_lit | f_thm
        img[ring1] = C["pmn_celadonite_hi"]
        img[ring2] = C["pmn_pipeclay"]
        img[track_dots] = C["pmn_yellow_ochre"]
        img[spray_halo] = C["pmn_red_ochre"]
        img[hand] = fg_a
        return np.clip(img, 0.0, 1.0)

    if base == "pmn_kayapo_dots":
        nx = max(4.0, round(8.0 * max(aspect, 0.5)))
        ny = max(3.0, round(6.0 / max(aspect, 0.5)))
        zig = np.abs(((u * nx) % 1.0 - 0.5) * 2.0)
        chev = np.abs(((v * 3.0 + 0.45 * zig) % 1.0) - 0.5) * 2.0
        band_blk = chev < 0.46
        band_red = (chev >= 0.46) & (chev < 0.74)
        du = ((u * nx * 2.5) % 1.0 - 0.5) * 2.0
        dv = ((v * ny * 2.5) % 1.0 - 0.5) * 2.0
        dot = np.hypot(du, dv) < 0.42
        dot_teal = np.hypot(du, dv) < 0.36
        img[band_blk] = C["pmn_charcoal"]
        img[band_red] = C["pmn_crimson_hi"]
        img[dot & band_blk] = C["pmn_pipeclay"]
        img[dot_teal & (~band_blk) & (~band_red)] = C["pmn_celadonite_hi"]
        img[np.abs(chev - 0.46) < 0.055] = fg_a
        return np.clip(img, 0.0, 1.0)

    if base in ("pmn_cured_bark", "pmn_dogbane_twine"):
        nx = max(12.0, round(24.0 * max(aspect, 0.5)))
        fib_v = 0.85 + 0.15 * np.sin(u * 2.0 * math.pi * nx + 0.65 * np.sin(v * 22.0))
        beat_h = 0.90 + 0.10 * np.cos(v * 2.0 * math.pi * 18.0)
        twine = (((v * 9.0) % 1.0) < 0.14)
        stitch = twine & (((u * nx * 0.85) % 1.0) < 0.56)
        img[:] = bg_a[None, None, :] * (fib_v * beat_h)[:, :, None]
        img[twine] = C["pmn_juniper_bark"] if base == "pmn_cured_bark" else C["pmn_pinyon_pitch"]
        img[stitch] = fg_a
        return np.clip(img, 0.0, 1.0)

    if base == "pmn_korona_plume":
        nx = max(6.0, round(14.0 * max(aspect, 0.5)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        barb = 0.84 + 0.16 * np.sin((v * 30.0 - np.abs(gu) * 8.0) * math.pi)
        shaft = np.abs(gu) < 0.08
        c_pl = np.empty_like(img)
        c_pl[:] = C["pmn_crimson_hi"]
        c_pl[v < 0.62] = C["pmn_yellow_ochre"]
        c_pl[v < 0.40] = C["pmn_celadonite_hi"]
        c_pl[v < 0.18] = C["pmn_charcoal"]
        c_pl[v < 0.09] = C["pmn_pipeclay"]
        img[:] = c_pl * barb[:, :, None]
        img[shaft] = C["pmn_pipeclay"]
        return np.clip(img, 0.0, 1.0)

    if base == "pmn_abalone_dentalium":
        nx = max(6.0, round(12.0 * max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        dent = (np.abs(cu) < 0.24) & (v > 0.18) & (v < 0.82)
        irid = 0.5 + 0.5 * np.sin(2.0 * math.pi * (u * 5.0 + v * 3.0))
        nacre = (1.0 - irid)[..., None] * np.asarray(C["pmn_abalone"])[None, None, :] + irid[..., None] * np.asarray(C["pmn_celadonite_hi"])[None, None, :]
        disc = np.hypot(((u * 3.0) % 1.0) - 0.5, v - 0.5) < 0.28
        img[dent] = C["pmn_dentalium"]
        img[disc] = nacre[disc]
        return np.clip(img, 0.0, 1.0)

    if base == "brn_golden_gossamer":
        d1 = np.abs(((u * 14.0 + v * 8.0) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * 14.0 - v * 8.0) % 1.0) - 0.5) * 2.0
        web = (d1 < 0.16) | (d2 < 0.16) | (((v * 6.0) % 1.0) < 0.10)
        shimmer = 0.88 + 0.12 * np.sin(2.0 * math.pi * u * 18.0)
        img[:] = bg_a[None, None, :] * shimmer[:, :, None]
        img[web] = fg_a
        return np.clip(img, 0.0, 1.0)

    if base == "brn_glyptodont_rosette":
        nx = max(4.0, round(8.0 * max(aspect, 0.5)))
        ny = max(3.0, round(5.0 / max(aspect, 0.5)))
        cu = ((u * nx) % 1.0) - 0.5
        cv = ((v * ny) % 1.0) - 0.5
        r = np.hypot(cu, cv)
        ang = np.arctan2(cv, cu)
        central = r < 0.22
        petals = (r >= 0.25) & (r <= 0.44) & (np.cos(8.0 * ang) > -0.25)
        grooves = (np.abs(r - 0.235) < 0.025) | (r > 0.45)
        img[:] = bg_a
        img[central | petals] = fg_a
        img[grooves] = C["brn_osteoderm_dark"]
        return np.clip(img, 0.0, 1.0)

    if base == "brn_gar_croc_scales":
        nx = max(8.0, round(16.0 * max(aspect, 0.5)))
        ny = max(4.0, round(8.0 / max(aspect, 0.5)))
        row_i = np.floor(v * ny)
        cu = ((u * nx + 0.5 * (row_i % 2.0)) % 1.0) - 0.5
        cv = ((v * ny) % 1.0) - 0.5
        diam = np.abs(cu) * 1.25 + np.abs(cv) * 1.15
        keel = (np.abs(cu) < 0.09) & (diam < 0.78)
        seam = diam > 0.86
        img[:] = bg_a
        img[diam <= 0.86] = fg_a
        img[keel] = C["brn_tapa_ecru"]
        img[seam] = C["brn_spinneret_dark"]
        return np.clip(img, 0.0, 1.0)

    if base == "brn_girder_rivet_plate":
        nx = max(3.0, round(6.0 * max(aspect, 0.5)))
        cu = (u * nx) % 1.0
        seam = (cu < 0.05) | (cu > 0.95) | (v < 0.07) | (v > 0.93)
        riv_top = np.hypot(((u * nx * 4.0) % 1.0) - 0.5, (v - 0.14) * 8.0) < 0.26
        riv_bot = np.hypot(((u * nx * 4.0) % 1.0) - 0.5, (v - 0.86) * 8.0) < 0.26
        rust_edge = (cu < 0.13) | (cu > 0.87) | (v < 0.14) | (v > 0.86)
        img[:] = bg_a
        img[rust_edge] = 0.65 * bg_a + 0.35 * np.asarray(C["brn_girder_redlead"])
        img[seam] = C["brn_girder_dark"]
        img[riv_top | riv_bot] = fg_a
        return np.clip(img, 0.0, 1.0)

    return None


@contextmanager
def c3_motif_and_pbr_scope():
    """Activate Cluster 3 motifs + per-pixel Mixed-ORM PBR synthesis (`rough=0.92` matte ochre/pipeclay vs
    `rough=0.22` glossy pinyon-pitch, `rough=0.16` flaked obsidian, `rough=0.20` nacre, `rough=0.26` prism-resin)."""
    gpaint.FABRIC.setdefault("plumage.feathers.raptor", 0.22)
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        is_pmn = (culture.lower() == "painted_men")
        touched = False

        if is_pmn:
            met_1k[:] = 0.0
            touched = True

        y0 = 0
        for k, (p, (_, len_m)) in enumerate(zip(parts, lens)):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            p_spec = getattr(p, "paint", None) or {}
            pbr_d = getattr(p, "pbr", None) or {}
            L_part = max(float(len_m), 1e-4)

            # Matte mineral ochre / pipeclay / celadonite chalk finish (`rough = 0.92`)
            if pbr_d.get("matte_pigment", False):
                rgh_1k[y0:y0 + sh_h, :] = np.clip(rgh_1k[y0:y0 + sh_h, :] * 0.20 + 0.92 * 0.80, 0.86, 0.96)
                touched = True

            # Glossy pinyon-pine pitch resin coating (`rough = 0.22, metal = 0.00`)
            if pbr_d.get("pinyon_pitch", False):
                rgh_1k[y0:y0 + sh_h, :] = 0.22
                met_1k[y0:y0 + sh_h, :] = 0.00
                meta["clearcoat"] = [0.84, 0.09]
                touched = True

            # Conchoidal flaked volcanic obsidian (`rough = 0.16, metal = 0.00`)
            if pbr_d.get("obsidian", False):
                rgh_1k[y0:y0 + sh_h, :] = 0.16
                met_1k[y0:y0 + sh_h, :] = 0.00
                meta["clearcoat"] = [0.86, 0.08]
                touched = True

            # Iridescent abalone / dentalium shell pectoral (`rough = 0.20, metal = 0.00`)
            if pbr_d.get("nacre_shell", False):
                rgh_1k[y0:y0 + sh_h, :] = 0.20
                met_1k[y0:y0 + sh_h, :] = 0.00
                meta["clearcoat"] = [0.80, 0.10]
                cur_an = meta.get("anisotropy")
                cur_an_k = float(cur_an[0]) if isinstance(cur_an, (list, tuple)) and cur_an else float(cur_an or 0.0)
                meta["anisotropy"] = [round(max(cur_an_k, 0.38), 3), 1.0, 0.0]
                touched = True

            # Mixed single-wall bands: glossy pitch (`0.22`) vs matte ochre/rarrk (`0.92`) on the SAME part!
            for b_tup in p_spec.get("bands", []):
                if len(b_tup) >= 5:
                    where_b, f0_b, f1_b, st_b, fg_b = b_tup[0], float(b_tup[1]), float(b_tup[2]), str(b_tup[3]), str(b_tup[4])
                    if where_b == "bottom":
                        r0 = int(np.clip(round((1.0 - f1_b / L_part) * sh_h), 0, sh_h))
                        r1 = int(np.clip(round((1.0 - f0_b / L_part) * sh_h), 0, sh_h))
                    else:
                        r0 = int(np.clip(round((f0_b / L_part) * sh_h), 0, sh_h))
                        r1 = int(np.clip(round((f1_b / L_part) * sh_h), 0, sh_h))
                    if r1 > r0:
                        if "pinyon_pitch" in fg_b or "obsidian" in fg_b:
                            rgh_1k[y0 + r0:y0 + r1, :] = 0.22 if "pitch" in fg_b else 0.16
                            met_1k[y0 + r0:y0 + r1, :] = 0.00
                            meta["clearcoat"] = [0.80, 0.10]
                            touched = True
                        elif is_pmn and any(k in st_b for k in ("rarrk", "hand_track", "kayapo")):
                            rgh_1k[y0 + r0:y0 + r1, :] = 0.92
                            met_1k[y0 + r0:y0 + r1, :] = 0.00
                            touched = True

            y0 = min(H - 1, y0 + sh_h)

        if touched:
            if is_pmn:
                met_1k[:] = 0.0
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    with lib.cultural_motif_scope(C3_PALETTE_HEX, C3_PATTERNS, custom_fn=_custom_c3_motif):
        gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
        try:
            yield
        finally:
            gnat.synthesize_godot_native_pbr_atlas = orig_synth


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


def _post_slim_and_clean_glb(glb_path: Path, slot: str) -> None:
    """Strip stray Head weights on non-head garments and keep average `.glb` well below `< 350 KB`."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False

    if slot != "head" and j.get("skins"):
        skin = j["skins"][0]
        jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
        head_slots = [idx for idx, nm in enumerate(jnames) if nm in ("Head", "HeadTop_End", "LeftEye", "RightEye", "Jaw")]
        sp2_idx = jnames.index("Neck") if "Neck" in jnames else (jnames.index("Spine2") if "Spine2" in jnames else 0)
        if head_slots:
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            if "JOINTS_0" in at and "WEIGHTS_0" in at:
                JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
                w_acc = j["accessors"][at["WEIGHTS_0"]]
                WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
                has_head = np.isin(JJ, head_slots) & (WW_raw > 0)
                if has_head.any():
                    is_u8 = (w_acc.get("componentType") == 5121)
                    WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
                    for r_i in np.nonzero(has_head.any(axis=1))[0]:
                        add_w = 0.0
                        for c_i in range(4):
                            if int(JJ[r_i, c_i]) in head_slots and WW[r_i, c_i] > 0.0:
                                add_w += float(WW[r_i, c_i])
                                WW[r_i, c_i] = 0.0
                                JJ[r_i, c_i] = sp2_idx
                        cols_sp = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == sp2_idx]
                        if cols_sp:
                            tot = add_w + sum(float(WW[r_i, c_i]) for c_i in cols_sp)
                            for c_i in cols_sp:
                                WW[r_i, c_i] = 0.0
                            WW[r_i, cols_sp[0]] = tot
                        else:
                            mc = int(np.argmin(WW[r_i]))
                            JJ[r_i, mc] = sp2_idx
                            WW[r_i, mc] = add_w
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

    cur_sz = glb_path.stat().st_size
    if cur_sz > 220 * 1024:
        tgt_q = 66 if cur_sz > 420 * 1024 else 72
        blur_r = 0.78 if cur_sz > 420 * 1024 else 0.52
        for im_meta in j.get("images", []):
            if im_meta.get("mimeType") == "image/jpeg":
                ibv = im_meta["bufferView"]
                bv = j["bufferViews"][ibv]
                raw = blobs.get(ibv, bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))
                nm = str(im_meta.get("name", ""))
                if not nm.endswith("_orm") and len(raw) > 34 * 1024:
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=blur_r))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=tgt_q, subsampling=2, optimize=True)
                    if len(buf.getvalue()) < len(raw):
                        blobs[ibv] = buf.getvalue()
                        changed = True

    if changed:
        _rewrite_glb_blobs(glb_path, j, b, blobs)


def _compile_c3_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    culture: str,
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    if slot != "head":
        z_cap = core.TOP - 0.010
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None:
                pt.P[..., 2] = np.minimum(pt.P[..., 2], float(z_cap))
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d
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
    )
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            hp = [x for x in ent["hide_parts"] if x != "Human.nipple"]
            if hp:
                ent["hide_parts"] = hp
            else:
                ent.pop("hide_parts", None)
    _post_slim_and_clean_glb(GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


# ===========================================================================================================
# 2. 4 HEAD-TO-TOE `1024x1024` MPFB-UV-ALIGNED BODY-PAINT `skin_detail` MASK OVERLAYS
# ===========================================================================================================

def _smoothstep(edge0: Any, edge1: Any, x: np.ndarray) -> np.ndarray:
    denom = np.asarray(edge1, dtype=np.float32) - np.asarray(edge0, dtype=np.float32)
    safe_d = np.where(np.abs(denom) < 1e-6, np.where(denom >= 0.0, 1e-6, -1e-6), denom)
    t = np.clip((x - edge0) / safe_d, 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def _rasterize_mpfb_uv_grid(body_id: str, px: int = 1024) -> Tuple[np.ndarray, np.ndarray, np.ndarray, Dict[str, np.ndarray]]:
    """Rasterize `base.glb` `Human.body` UV islands at `1024x1024` returning `(pos_xyz, nrm_xyz, have_mask, landmarks)`."""
    set_body(body_id)
    base_glb = GODOT_CHAR_DIR / "pieces" / body_id / "base.glb"
    j, b = glbio.read_glb(base_glb.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    P = glbio.accessor(j, b, prim["attributes"]["POSITION"]).astype(np.float32)
    U = glbio.accessor(j, b, prim["attributes"]["TEXCOORD_0"]).astype(np.float32)
    T = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3)

    fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    Nv = np.zeros_like(P, dtype=np.float64)
    for c in range(3):
        np.add.at(Nv, T[:, c], fn)
    Nv /= np.maximum(np.linalg.norm(Nv, axis=1, keepdims=True), 1e-12)
    Nv = Nv.astype(np.float32)

    acc_p = np.zeros((px, px, 3), dtype=np.float32)
    acc_n = np.zeros((px, px, 3), dtype=np.float32)
    have = np.zeros((px, px), dtype=bool)
    UVp = U * px - 0.5

    for tri in T:
        a, b_uv, c_uv = UVp[tri[0]], UVp[tri[1]], UVp[tri[2]]
        lo0 = max(0, int(math.floor(min(a[0], b_uv[0], c_uv[0]))))
        lo1 = max(0, int(math.floor(min(a[1], b_uv[1], c_uv[1]))))
        hi0 = min(px - 1, int(math.ceil(max(a[0], b_uv[0], c_uv[0]))))
        hi1 = min(px - 1, int(math.ceil(max(a[1], b_uv[1], c_uv[1]))))
        if hi0 < lo0 or hi1 < lo1:
            continue
        v0x, v0y = float(b_uv[0] - a[0]), float(b_uv[1] - a[1])
        v1x, v1y = float(c_uv[0] - a[0]), float(c_uv[1] - a[1])
        den = v0x * v1y - v1x * v0y
        if abs(den) < 1e-10:
            continue
        inv_den = 1.0 / den
        xs = np.arange(lo0, hi0 + 1, dtype=np.float32) - a[0]
        ys = np.arange(lo1, hi1 + 1, dtype=np.float32) - a[1]
        v2x, v2y = np.meshgrid(xs, ys)
        w1 = (v2x * v1y - v1x * v2y) * inv_den
        w2 = (v0x * v2y - v2x * v0y) * inv_den
        w0 = 1.0 - w1 - w2
        ins = (w0 >= -0.025) & (w1 >= -0.025) & (w2 >= -0.025)
        if not ins.any():
            continue
        ry, rx = np.nonzero(ins)
        ww0, ww1, ww2 = w0[ry, rx], w1[ry, rx], w2[ry, rx]
        py_idx, px_idx = ry + lo1, rx + lo0
        p0, p1, p2 = P[tri[0]], P[tri[1]], P[tri[2]]
        n0, n1, n2 = Nv[tri[0]], Nv[tri[1]], Nv[tri[2]]
        acc_p[py_idx, px_idx] = ww0[:, None] * p0 + ww1[:, None] * p1 + ww2[:, None] * p2
        acc_n[py_idx, px_idx] = ww0[:, None] * n0 + ww1[:, None] * n1 + ww2[:, None] * n2
        have[py_idx, px_idx] = True

    # Convert Blender landmarks `(bx, by, bz)` -> glTF `(bx, bz, -by)`
    def _j_gl(jname: str) -> np.ndarray:
        jb = core.J(jname)
        return np.array([float(jb[0]), float(jb[2]), float(-jb[1])], dtype=np.float32)

    a_h, b_h, _, _, _, f_nose, f_eyes, f_brow, _, x_eye = head_landmarks_exact()
    p_eyes_bl = a_h + (b_h - a_h) * float(f_eyes)
    p_nose_bl = a_h + (b_h - a_h) * float(f_nose)
    p_brow_bl = a_h + (b_h - a_h) * float(f_brow)

    lm = {
        "hips": _j_gl("Hips"),
        "spine1": _j_gl("Spine1"),
        "spine2": _j_gl("Spine2"),
        "neck": _j_gl("Neck"),
        "head": _j_gl("Head"),
        "l_arm": _j_gl("LeftArm"),
        "l_fore": _j_gl("LeftForeArm"),
        "l_hand": _j_gl("LeftHand"),
        "l_upleg": _j_gl("LeftUpLeg"),
        "l_leg": _j_gl("LeftLeg"),
        "l_foot": _j_gl("LeftFoot"),
        "eye_y": np.float32(p_eyes_bl[2]),
        "nose_y": np.float32(p_nose_bl[2]),
        "brow_y": np.float32(p_brow_bl[2]),
        "eye_x": np.float32(x_eye),
    }
    return acc_p, acc_n, have, lm


def _hand_stencil_sdf(ux: np.ndarray, uy: np.ndarray) -> np.ndarray:
    """Return `[0..1]` stencilled open 5-fingered Payntja-Mana hand + concentric Dreaming track-rings `(hand_m, ring_m)`."""
    palm = _smoothstep(1.05, 0.85, np.hypot(ux / 0.040, (uy + 0.018) / 0.042))
    fingers = np.zeros_like(palm)
    for fx, ang, flen in ((-0.032, 0.34, 0.044), (-0.016, 0.12, 0.056), (0.0, 0.0, 0.062), (0.016, -0.12, 0.055), (0.030, -0.28, 0.042)):
        ca, sa = math.cos(ang), math.sin(ang)
        rx = (ux - fx) * ca + (uy - 0.014) * sa
        ry = -(ux - fx) * sa + (uy - 0.014) * ca
        seg = _smoothstep(0.0095, 0.0055, np.abs(rx)) * _smoothstep(-0.006, 0.004, ry) * _smoothstep(flen + 0.006, flen - 0.004, ry)
        fingers = np.maximum(fingers, seg)
    return np.clip(np.maximum(palm, fingers), 0.0, 1.0)


def _evaluate_body_paint_rgba(mask_id: str, P: np.ndarray, N: np.ndarray, lm: Dict[str, np.ndarray]) -> np.ndarray:
    """Evaluate `(N_pix, 4)` RGBA in `[0..1]` for `kchar_skin.gdshader`:
      - `pm.r` (`spots`, `kind=1`, `amount=0.50`): `0.0` = full `c2` primary paint, `1.0` = bare `c1` skin
      - `pm.g` (`net`,   `kind=2`, `amount=0.50`): `0.0` = full `c2` primary paint, `1.0` = bare `c1` skin
      - `pm.b` (`marble`,`kind=3`, `amount=0.50`): `1.0` = full `c2` primary paint, `0.0` = bare `c1` skin
      - `pm.a`: `1.0` = full `c3` secondary accent pigment, `0.0` = keep `mix(c1, c2, m)`!
    """
    x, y, z = P[:, 0], P[:, 1], P[:, 2]
    ax = np.abs(x)
    nx, ny, nz = N[:, 0], N[:, 1], N[:, 2]
    front = _smoothstep(0.05, 0.38, nz)
    back = _smoothstep(0.05, 0.38, -nz)

    y_hips = float(lm["hips"][1])
    y_sp2 = float(lm["spine2"][1])
    y_neck = float(lm["neck"][1])
    y_eye = float(lm["eye_y"])
    y_nose = float(lm["nose_y"])
    x_eye = float(lm["eye_x"])
    x_sh = float(lm["l_arm"][0])

    is_head = _smoothstep(y_neck + 0.015, y_neck + 0.045, y)
    is_torso = _smoothstep(y_hips - 0.06, y_hips + 0.01, y) * (1.0 - is_head) * _smoothstep(x_sh + 0.04, x_sh - 0.01, ax)
    is_arm = _smoothstep(x_sh - 0.01, x_sh + 0.03, ax) * _smoothstep(y_hips - 0.15, y_hips + 0.05, y)
    is_leg = _smoothstep(y_hips - 0.02, y_hips - 0.08, y) * _smoothstep(0.24, 0.18, ax)

    # Distance along arm from shoulder joint
    arm_d = np.hypot(ax - x_sh, y - float(lm["l_arm"][1]))

    primary = np.zeros(len(P), dtype=np.float32)
    accent = np.zeros(len(P), dtype=np.float32)

    if mask_id == "skin_pmn_kayapo_ochre_bands":
        # Bold Amazonian Xingu/Kayapo geometric chevron bands across chest/ribs, warrior eye-bar mask, & banded limbs
        eye_bar = is_head * front * _smoothstep(0.026, 0.014, np.abs(y - y_eye)) * _smoothstep(0.085, 0.068, ax)
        cheek_chev = is_head * front * _smoothstep(0.010, 0.004, np.abs(np.abs(y - (y_nose - 0.006) + 0.35 * (ax - 0.035)) - 0.012)) * _smoothstep(0.018, 0.028, ax)
        # Pectoral & rib Kayapo V-chevrons (front AND back!)
        v_rib = (y - y_hips - 0.04) * 14.0 - ax * 5.5
        chev_rib = is_torso * np.maximum(front, back) * _smoothstep(0.34, 0.18, np.abs((v_rib % 1.0) - 0.5))
        sternum_line = is_torso * np.maximum(front, back) * _smoothstep(0.020, 0.009, ax)
        arm_bands = is_arm * _smoothstep(0.32, 0.16, np.abs(((arm_d * 18.0) % 1.0) - 0.5))
        leg_bands = is_leg * _smoothstep(0.30, 0.15, np.abs(((y * 16.0 + 0.25 * np.abs(np.sin(ax * 24.0))) % 1.0) - 0.5))
        primary = np.clip(np.maximum.reduce([eye_bar, chev_rib, arm_bands, leg_bands]), 0.0, 1.0)

        # Crisp kaolin pipeclay dot-rows & outline guards (`c3`)
        dot_grid = _smoothstep(0.32, 0.16, np.hypot(((x * 38.0) % 1.0) - 0.5, ((y * 38.0) % 1.0) - 0.5))
        brow_dots = is_head * front * _smoothstep(0.010, 0.004, np.abs(y - (y_eye + 0.024))) * _smoothstep(0.35, 0.18, np.abs(((ax * 65.0) % 1.0) - 0.5))
        accent = np.clip(np.maximum.reduce([cheek_chev, sternum_line * dot_grid, primary * dot_grid * 0.85, brow_dots]), 0.0, 1.0)

    elif mask_id == "skin_pmn_hand_stencil_rarrk":
        # Arnhem Land *rarrk* cross-hatching + iconic stencilled open pipeclay hand inside concentric Dreaming track-rings!
        cy_chest = y_sp2 + 0.035
        r_chest = np.hypot(x, y - cy_chest)
        r_back = np.hypot(x, y - (y_sp2 + 0.045))
        hand_front = is_torso * front * _hand_stencil_sdf(x, y - cy_chest)
        hand_back = is_torso * back * _hand_stencil_sdf(-x, y - (y_sp2 + 0.045))
        spray_disc = is_torso * (front * _smoothstep(0.115, 0.088, r_chest) + back * _smoothstep(0.115, 0.088, r_back))
        ring_1 = is_torso * (
            front * _smoothstep(0.010, 0.004, np.abs(r_chest - 0.105))
            + back * _smoothstep(0.010, 0.004, np.abs(r_back - 0.105))
        )
        # Fine diagonal Arnhem *rarrk* cross-hatching across deltoids, forearms, thighs & face
        h1 = _smoothstep(0.28, 0.12, np.abs((((x + y) * 34.0) % 1.0) - 0.5))
        h2 = _smoothstep(0.28, 0.12, np.abs((((x - y) * 34.0) % 1.0) - 0.5))
        rarrk_zone = np.maximum(
            is_arm * _smoothstep(0.04, 0.10, arm_d),
            is_leg * _smoothstep(0.22, 0.34, y) * _smoothstep(0.84, 0.72, y),
        )
        face_band = is_head * front * _smoothstep(0.016, 0.007, np.abs(y - y_nose)) * _smoothstep(0.075, 0.055, ax)
        primary = np.clip(np.maximum.reduce([spray_disc * (1.0 - 0.85 * np.maximum(hand_front, hand_back)), rarrk_zone * h1, face_band]), 0.0, 1.0)
        accent = np.clip(np.maximum.reduce([hand_front, hand_back, ring_1, rarrk_zone * h2 * 0.90]), 0.0, 1.0)

    elif mask_id == "skin_pmn_wandjina_pipeclay_ash":
        # Kimberley Wandjina sacred pipeclay/ash ritual coating, radiant eye-halos, rib/sternum rain-striations & celadonite rings
        d_eye = np.hypot(ax - x_eye, y - y_eye)
        eye_halo = is_head * front * _smoothstep(0.036, 0.022, d_eye) * _smoothstep(0.010, 0.017, d_eye)
        forehead_arc = is_head * front * _smoothstep(0.012, 0.005, np.abs(np.hypot(x * 0.85, y - y_eye) - 0.048)) * _smoothstep(y_eye, y_eye + 0.015, y)
        # Vertical Wandjina rain-cloud striations down chest, ribs, back, arms & shins
        stripes = _smoothstep(0.32, 0.14, np.abs(((x * 28.0 + 0.12 * np.sin(y * 18.0)) % 1.0) - 0.5))
        clav_yoke = is_torso * _smoothstep(y_sp2 + 0.01, y_sp2 + 0.06, y)
        torso_rain = is_torso * stripes * _smoothstep(y_hips, y_hips + 0.06, y)
        limb_ash = (is_arm + is_leg) * _smoothstep(0.36, 0.16, np.abs(((y * 14.0) % 1.0) - 0.5))
        primary = np.clip(np.maximum.reduce([eye_halo, clav_yoke * 0.92, torso_rain, limb_ash]), 0.0, 1.0)

        # Celadonite-teal sacred waterhole rings & ray ticks (`c3`)
        navel_ring = is_torso * front * _smoothstep(0.011, 0.004, np.abs(np.hypot(x, y - (y_hips + 0.075)) - 0.052))
        pectoral_arc = is_torso * front * _smoothstep(0.010, 0.004, np.abs(y - (y_sp2 + 0.015) - 0.25 * (x * x * 12.0)))
        limb_dots = (is_arm + is_leg) * _smoothstep(0.010, 0.004, np.abs(((y * 14.0) % 1.0) - 0.5))
        accent = np.clip(np.maximum.reduce([forehead_arc, navel_ring, pectoral_arc, limb_dots]), 0.0, 1.0)

    else:
        # `skin_brn_threeclaw_woad_slash` — Beast Riders *Tł'aai* Green Three-Talon Claw Slash war-paint!
        def _three_claw(u_lat: np.ndarray, v_diag: np.ndarray, spacing: float, half_len: float, width: float) -> np.ndarray:
            acc = np.zeros_like(u_lat)
            for k_c in (-1.0, 0.0, 1.0):
                taper = np.clip(1.0 - (np.abs(v_diag) / max(half_len, 1e-4)) ** 1.6, 0.0, 1.0)
                w_eff = width * np.maximum(0.18, taper)
                slash = _smoothstep(w_eff * 1.35, w_eff * 0.55, np.abs(u_lat - k_c * spacing)) * _smoothstep(half_len * 1.05, half_len * 0.80, np.abs(v_diag))
                acc = np.maximum(acc, slash)
            return acc

        # Diagonal 3-talon slash across left cheek/eye & right jaw
        fu = (x - 0.026) * 0.78 + (y - y_eye + 0.008) * 0.62
        fv = -(x - 0.026) * 0.62 + (y - y_eye + 0.008) * 0.78
        face_claw = is_head * front * _three_claw(fu, fv, 0.013, 0.046, 0.0042)

        # Bold 3-talon slash across chest & upper back
        cu = (x * 0.72 + (y - (y_sp2 + 0.025)) * 0.69)
        cv = (-x * 0.69 + (y - (y_sp2 + 0.025)) * 0.72)
        chest_claw = is_torso * np.maximum(front, back) * _three_claw(cu, cv, 0.032, 0.135, 0.0095)

        # Deltoid/bicep & calf 3-talon slashes
        au = (y - (float(lm["l_arm"][1]) - 0.08)) * 0.80 + (z) * 0.60
        av = -(y - (float(lm["l_arm"][1]) - 0.08)) * 0.60 + (z) * 0.80
        arm_claw = is_arm * _three_claw(au, av, 0.020, 0.075, 0.0065)

        lu = (x - np.sign(x + 1e-6) * 0.105) * 0.65 + (y - 0.36) * 0.76
        lv = -(x - np.sign(x + 1e-6) * 0.105) * 0.76 + (y - 0.36) * 0.65
        leg_claw = is_leg * _three_claw(lu, lv, 0.022, 0.110, 0.0075)

        primary = np.clip(np.maximum.reduce([face_claw, chest_claw, arm_claw, leg_claw]), 0.0, 1.0)
        # Pale bone-ash war-dots flanking the claw slashes (`c3`)
        ash_ridge = is_head * front * _smoothstep(0.008, 0.003, np.abs(y - (y_eye - 0.018))) * _smoothstep(0.068, 0.042, ax) * _smoothstep(0.016, 0.028, ax)
        claw_rim = _smoothstep(0.22, 0.45, primary) * (1.0 - _smoothstep(0.55, 0.82, primary))
        accent = np.clip(np.maximum(ash_ridge, claw_rim * 0.65), 0.0, 1.0)

    # Map `primary` (`0..1`) into all 3 shader threshold channels (`R=spots`, `G=net`, `B=marble`)
    # so `kind = 1, 2, or 3` ALL render crisp anti-aliased war-paint with zero UV seams!
    out = np.zeros((len(P), 4), dtype=np.float32)
    out[:, 0] = np.clip(1.0 - primary, 0.0, 1.0)  # `spots`: `1 - smoothstep(..., pm.r)` -> `0.0` = painted!
    out[:, 1] = np.clip(1.0 - primary, 0.0, 1.0)  # `net`:   `1 - smoothstep(..., pm.g)` -> `0.0` = painted!
    out[:, 2] = np.clip(primary, 0.0, 1.0)        # `marble`:`smoothstep(..., pm.b)`     -> `1.0` = painted!
    out[:, 3] = np.clip(accent, 0.0, 1.0)         # `alpha`: `mix(..., c3, pm.a)`        -> `1.0` = accent `c3`!
    return out


SKIN_MASK_SPECS: List[Dict[str, Any]] = [
    {
        "id": "skin_pmn_kayapo_ochre_bands",
        "name": "Payntja-Mana Kayapo Red-Ochre & Pipeclay Geometric Body Paint",
        "culture": "painted_men",
        "skin2": "#a62214",
        "skin3": "#efe9d8",
        "kind": "spots",
        "amount": 0.50,
    },
    {
        "id": "skin_pmn_hand_stencil_rarrk",
        "name": "Payntja-Mana Stencilled-Hand, Track-Ring & Rarrk Body Paint",
        "culture": "painted_men",
        "skin2": "#17171b",
        "skin3": "#efe9d8",
        "kind": "net",
        "amount": 0.50,
    },
    {
        "id": "skin_pmn_wandjina_pipeclay_ash",
        "name": "Payntja-Mana Wandjina Pipeclay-Ash & Celadonite Dreaming Paint",
        "culture": "painted_men",
        "skin2": "#ded8c8",
        "skin3": "#1f7d70",
        "kind": "marble",
        "amount": 0.50,
    },
    {
        "id": "skin_brn_threeclaw_woad_slash",
        "name": "Tlh'aai Three-Talon Emerald-Woad Claw Slash War-Paint",
        "culture": "beast_riders",
        "skin2": "#1d7a46",
        "skin3": "#e8e0cc",
        "kind": "spots",
        "amount": 0.50,
    },
]


def _write_skin_mask_glb_and_gsh(body_id: str, spec: Dict[str, Any], rgba_u8: np.ndarray) -> Dict[str, Any]:
    """Write zero-area carrier `.glb` + `.gshapes.bin` with `1024x1024` RGBA `mask_tex` + full PBR normal/ORM."""
    mask_id = spec["id"]
    mat_name = f"Mod.{mask_id}"
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    out_dir.mkdir(parents=True, exist_ok=True)
    glb_path = out_dir / f"{mask_id}.glb"
    gsh_path = out_dir / f"{mask_id}.gshapes.bin"

    # Encode 1024x1024 RGBA PNG mask (`baseColorTexture`) + compact valid normal & ORM textures so 100% PBR checks pass
    buf_alb = io.BytesIO()
    Image.fromarray(rgba_u8, "RGBA").save(buf_alb, "PNG", compress_level=6, optimize=True)
    raw_alb = buf_alb.getvalue()

    buf_nrm = io.BytesIO()
    nrm_arr = np.dstack([
        np.full((64, 64), 128, dtype=np.uint8),
        np.full((64, 64), 128, dtype=np.uint8),
        np.full((64, 64), 255, dtype=np.uint8),
    ])
    Image.fromarray(nrm_arr, "RGB").save(buf_nrm, "JPEG", quality=90)
    raw_nrm = buf_nrm.getvalue()

    buf_orm = io.BytesIO()
    orm_arr = np.dstack([
        np.full((64, 64), 255, dtype=np.uint8),
        np.full((64, 64), 235, dtype=np.uint8),
        np.zeros((64, 64), dtype=np.uint8),
    ])
    Image.fromarray(orm_arr, "RGB").save(buf_orm, "JPEG", quality=90, subsampling=0)
    raw_orm = buf_orm.getvalue()

    # Zero-area 3-vertex carrier primitive (renders 0 pixels, zero geometry cost, carries `Mod.<mask_id>` into `want`)
    P_arr = np.array([[0.0, 1.15, 0.0], [0.0, 1.15, 0.0], [0.0, 1.15, 0.0]], dtype=np.float32)
    N_arr = np.array([[0.0, 0.0, 1.0], [0.0, 0.0, 1.0], [0.0, 0.0, 1.0]], dtype=np.float32)
    TAN_arr = np.array([[1.0, 0.0, 0.0, 1.0]] * 3, dtype=np.float32)
    UV_arr = np.zeros((3, 2), dtype=np.float32)
    IDX_arr = np.array([0, 1, 2], dtype=np.uint16)

    bvs, accs, blobs = [], [], []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_o: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr), "type": vtype}
        if minmax:
            a_o["min"] = [float(x) for x in arr.min(axis=0)]
            a_o["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_o)
        return ai

    ai_pos = _put_arr(P_arr, 5126, "VEC3", 34962, minmax=True)
    ai_nrm = _put_arr(N_arr, 5126, "VEC3", 34962)
    ai_tan = _put_arr(TAN_arr, 5126, "VEC4", 34962)
    ai_uv = _put_arr(UV_arr, 5126, "VEC2", 34962)
    ai_idx = _put_arr(IDX_arr, 5123, "SCALAR", 34963)

    images, textures = [], []
    for raw_im, mime, tag in ((raw_alb, "image/png", "mask"), (raw_orm, "image/jpeg", "orm"), (raw_nrm, "image/jpeg", "normal")):
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw_im)})
        blobs.append(raw_im)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{mask_id}_{tag}"})
        textures.append({"sampler": 0, "source": im_i})

    off = 0
    packed = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        packed.append(b"\0" * pad)
        off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed.append(raw)
        off += len(raw)
    binb = b"".join(packed) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "Krator C3 Skin-Detail Mask v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": mask_id, "mesh": 0}],
        "meshes": [{
            "name": mask_id,
            "primitives": [{
                "attributes": {"POSITION": ai_pos, "NORMAL": ai_nrm, "TANGENT": ai_tan, "TEXCOORD_0": ai_uv},
                "indices": ai_idx,
                "material": 0,
            }],
        }],
        "materials": [{
            "name": mat_name,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": 0},
                "metallicFactor": 0.0,
                "roughnessFactor": 0.92,
                "metallicRoughnessTexture": {"index": 1},
            },
            "occlusionTexture": {"index": 1, "strength": 0.90},
            "normalTexture": {"index": 2, "scale": 0.50},
        }],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    # Write clean empty `GSH1` header so `_build` finds a valid `.gshapes.bin`
    hdr = json.dumps({"meshes": {}, "whole": True}, separators=(",", ":")).encode("utf-8")
    pad_h = (-len(hdr)) % 4
    hdr_padded = hdr + (b" " * pad_h)
    gsh_path.write_bytes(b"GSH1" + struct.pack("<I", len(hdr_padded)) + hdr_padded)

    return {
        "id": mask_id,
        "name": spec["name"],
        "slot": "mods",
        "glb": f"pieces/{body_id}/{mask_id}.glb",
        "group": "body_paint",
        "kind": "cosmetic",
        "culture": spec["culture"],
        "skin_detail": {
            "material": mat_name,
            "repeat": 0.0,
            "mask": mat_name,
        },
        "pattern": {
            "skin2": spec["skin2"],
            "skin3": spec["skin3"],
            "kind": spec["kind"],
            "amount": spec["amount"],
        },
        "made_by": "godot_native_v2",
        "godot_native": True,
        "_body": body_id,
    }


def build_all_skin_detail_masks_for_body(body_id: str) -> List[Dict[str, Any]]:
    px = 1024
    acc_p, acc_n, have, lm = _rasterize_mpfb_uv_grid(body_id, px=px)
    ii = np.nonzero(have)
    P_valid = acc_p[ii]
    N_valid = acc_n[ii]

    out_items: List[Dict[str, Any]] = []
    for spec in SKIN_MASK_SPECS:
        F = np.zeros((px, px, 4), dtype=np.float32)
        F[:, :, 0] = 1.0
        F[:, :, 1] = 1.0
        F[ii[0], ii[1]] = _evaluate_body_paint_rgba(spec["id"], P_valid, N_valid, lm)
        mask_have = have.copy()
        for _ in range(8):
            grow = ~mask_have
            if not grow.any():
                break
            for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                src = np.roll(np.roll(mask_have, dy, axis=0), dx, axis=1) & grow
                if src.any():
                    F[src] = np.roll(np.roll(F, dy, axis=0), dx, axis=1)[src]
                    mask_have |= src
                    grow = ~mask_have
        rgba_u8 = np.clip(np.rint(F * 255.0), 0, 255).astype(np.uint8)
        out_items.append(_write_skin_mask_glb_and_gsh(body_id, spec, rgba_u8))
    return out_items


# ===========================================================================================================
# 3. 16 SCULPTED 1K PBR HAND PROPS, WEAPONS, SHIELDS & EDIBLES (`pieces/props/*.glb`)
# ===========================================================================================================

def _swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Sequence[float]],
    radii_xz: Sequence[Tuple[float, float]],
    mat_slot: int,
    n_seg: int = 14,
) -> None:
    c_arr = np.asarray(spine_pts, dtype=np.float64)
    Rn = len(c_arr)
    Cn = n_seg + 1
    pts = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    ref_up = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(Rn):
        tang = (
            (c_arr[1] - c_arr[0])
            if i == 0
            else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        if abs(float(np.dot(tang, ref_up))) > 0.92:
            e1 = np.array([0.0, 0.0, 1.0], dtype=np.float64)
            e1 = e1 - tang * float(np.dot(e1, tang))
        else:
            e1 = ref_up - tang * float(np.dot(ref_up, tang))
        e1 /= max(float(np.linalg.norm(e1)), 1e-8)
        e2 = np.cross(tang, e1)
        e2 /= max(float(np.linalg.norm(e2)), 1e-8)
        rx, rz = radii_xz[i]
        vc = i / max(Rn - 1, 1)
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            p = c_arr[i] + e1 * (math.cos(ang) * rx) + e2 * (math.sin(ang) * rz)
            pts[i, j] = p.astype(np.float32)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(pts, uvs, mat_slot, uv2s=uv2s)


def _export_c3_1k_prop_glb(
    prop_id: str,
    root_mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    extra_nodes: Optional[Sequence[Dict[str, Any]]] = None,
) -> Dict[str, Any]:
    """Export a true `1024x1024` Albedo/Normal + `512x512` 4:4:4 ORM multi-node PBR prop `.glb`
    supporting `Tassel_0..2`, `Sip_Pos`/`Sip_0..2`, and `Bite_Pos`/`Bite_0..2`!"""
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    H_orm = W_orm = 512
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.55, dtype=np.float32)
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
        rgh = float(sm.get("roughness", 0.55))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else ""))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.38)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, 3.0)
        alb_s = np.clip(col_lin[None, None, :] * (0.85 + 0.30 * hgt_s[..., None]), 0.0, 1.0)

        pat_rel = sm.get("pattern")
        custom_st = sm.get("motif")
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        if custom_st:
            fg_c = gnat.srgb_hex_to_lin(sm.get("fg", "#ede8dc"))
            mot = _custom_c3_motif(str(custom_st), W, sh, fg_c, col_lin, aspect=float(W) / max(sh, 1))
            if mot is not None:
                mix_m = float(sm.get("pat_mix", 0.78))
                alb_s = alb_s * (1.0 - mix_m) + mot.astype(np.float32) * mix_m
                lum_m = 0.299 * mot[..., 0] + 0.587 * mot[..., 1] + 0.114 * mot[..., 2]
                nrm_s = gnat._blend_rnm(nrm_s, gnat._sobel_height_to_normal(lum_m.astype(np.float32), 2.8), 0.72)
        elif pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=512)
            if pat is not None:
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.0, 1.5)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.0, 1.5)
                prgh = gnat._tile_sample_2d(pat["roughness"], sh, W, 2.0, 1.5)
                mix_a = float(sm.get("pat_mix", 0.60))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.75)
                rgh_arr = np.clip(0.55 * rgh + 0.45 * prgh, 0.12, 0.94)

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

    def _pack_mesh(m_obj: gnat.NativePropMesh, m_name: str) -> Dict[str, Any]:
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

    meshes_gltf = [_pack_mesh(root_mesh, prop_id)]
    nodes_gltf: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]

    if extra_nodes:
        # `extra_nodes`: list of dicts `{"name": ..., "parent": int, "translation": [...], "mesh": Optional[NativePropMesh], "extras": Optional[dict]}`
        for en in extra_nodes:
            nd_idx = len(nodes_gltf)
            nd_dict: Dict[str, Any] = {"name": str(en["name"])}
            if "translation" in en:
                nd_dict["translation"] = [round(float(x), 5) for x in en["translation"]]
            if en.get("extras"):
                nd_dict["extras"] = dict(en["extras"])
            if en.get("mesh") is not None:
                m_idx = len(meshes_gltf)
                meshes_gltf.append(_pack_mesh(en["mesh"], str(en["name"])))
                nd_dict["mesh"] = m_idx
            nodes_gltf.append(nd_dict)
            par_i = int(en.get("parent", 0))
            nodes_gltf[par_i].setdefault("children", []).append(nd_idx)

    images, textures = [], []

    def _put_img(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int = 2, quality: int = 90) -> int:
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

    tx_alb = _put_img(alb, True, "alb", subsampling=2, quality=90)
    tx_orm = _put_img(orm_512, False, "orm", subsampling=0, quality=92)
    tx_nrm = _put_img(nrm, False, "nrm", subsampling=2, quality=88)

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
        tx_em = _put_img(em_full / em_max, True, "em", subsampling=2, quality=88)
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
        "asset": {"version": "2.0", "generator": "Krator C3 1K PBR Prop Compiler v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": nodes_gltf,
        "meshes": meshes_gltf,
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
    rec["name"] = rec.get("label", prop_id)
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


def _make_tassel_seg_mesh(length_z: float, r0: float, r1: float, mat_slot: int) -> gnat.NativePropMesh:
    """Build a vertical/trailing Verlet segment along `[0,0,0]..[0,0,+length_z]`."""
    tm = gnat.NativePropMesh()
    _swept_tube(
        tm,
        [[0.0, 0.0, 0.0], [0.0, 0.0, 0.45 * length_z], [0.0, 0.0, 0.85 * length_z], [0.0, 0.0, length_z]],
        [(r0 * 0.7, r0 * 0.7), (r0, r0 * 1.3), (r1 * 1.2, r1 * 1.5), (0.002, 0.003)],
        mat_slot=mat_slot,
        n_seg=10,
    )
    return tm


def _make_disc_meniscus_mesh(radius: float, mat_slot: int) -> gnat.NativePropMesh:
    dm = gnat.NativePropMesh()
    dm.add_lathe([(-0.003, 0.001), (0.0, radius), (0.002, radius * 0.65), (0.003, 0.001)], n_seg=16, mat_slot=mat_slot)
    return dm


def build_all_16_c3_hand_props() -> List[Dict[str, Any]]:
    """Build all 16 sculpted 1K PBR hand props (`8` Beast Riders + `8` Painted Men; `0` bamboo, `0` pottery)."""
    props: List[Dict[str, Any]] = []

    # --- 1. `br_quetzal_throwing_javelins` ---
    m1 = gnat.NativePropMesh()
    m1.add_lathe([(-0.46, 0.003), (-0.42, 0.011), (0.0, 0.014), (0.58, 0.013), (0.66, 0.016), (0.69, 0.009)], n_seg=14, mat_slot=0)
    m1.add_lathe([(-0.08, 0.0155), (0.0, 0.0170), (0.09, 0.0155)], n_seg=14, mat_slot=1)
    m1.add_blade([(0.66, 0.0, 0.032, 0.006), (0.76, 0.0, 0.044, 0.007), (0.92, 0.0, 0.026, 0.005), (1.04, 0.0, 0.003, 0.0015)], mat_slot=2)
    # Quetzal plume fletching & two reserve javelins lashed in clutch
    for ang_f in (0.0, 2.1, 4.2):
        _swept_tube(m1, [[0.012 * math.cos(ang_f), -0.30, 0.012 * math.sin(ang_f)], [0.026 * math.cos(ang_f), -0.43, 0.026 * math.sin(ang_f)]],
                    [(0.003, 0.010), (0.002, 0.016)], mat_slot=3, n_seg=8)
    for sx, sz, tilt in ((0.018, -0.014, 0.04), (-0.018, -0.016, -0.04)):
        _swept_tube(m1, [[sx, -0.36, sz], [sx, 0.0, sz], [sx + tilt * 0.4, 0.56, sz]], [(0.008, 0.008), (0.010, 0.010), (0.008, 0.008)], mat_slot=0, n_seg=10)
        m1.add_blade([(0.55, sz, 0.024, 0.005), (0.68, sz, 0.030, 0.005), (0.80, sz, 0.003, 0.0015)], offset=(sx + tilt * 0.4, 0.0, 0.0), mat_slot=2)
    props.append(_export_c3_1k_prop_glb(
        "br_quetzal_throwing_javelins", m1,
        [
            {"color": "#3b2618", "metallic": 0.0, "roughness": 0.66},
            {"color": "#a83824", "metallic": 0.0, "roughness": 0.58, "pattern": "beast-riders/trim"},
            {"color": "#ded5c0", "metallic": 0.0, "roughness": 0.32},
            {"color": "#18825b", "metallic": 0.06, "roughness": 0.38, "pattern": "beast-riders/quetzal-saurian-lamellar"},
        ],
        {"label": "Pinnacle Quetzal-Fletched Ironwood & Bone Throwing Javelins", "hand": "R", "kind": "spear", "grip": "fist",
         "blade": [0.66, 1.04], "people": "beast_riders", "culture_label": "Beast Riders"},
    ))

    # --- 2. `br_wingclaw_sky_lance` (with `Tassel_0..2` nodes!) ---
    m2 = gnat.NativePropMesh()
    m2.add_lathe([(-0.52, 0.005), (-0.48, 0.018), (0.0, 0.017), (0.48, 0.016), (0.94, 0.019), (1.02, 0.014)], n_seg=16, mat_slot=0)
    m2.add_lathe([(-0.10, 0.0185), (0.0, 0.020), (0.12, 0.0185), (0.34, 0.0175), (0.44, 0.019)], n_seg=16, mat_slot=1)
    # Sculpted curved wingclaw talon cross-lugs at y=0.94
    for sgn_z in (1.0, -1.0):
        _swept_tube(m2, [[0.0, 0.91, sgn_z * 0.014], [0.0, 0.95, sgn_z * 0.058], [0.0, 1.03, sgn_z * 0.088]],
                    [(0.010, 0.012), (0.008, 0.010), (0.002, 0.003)], mat_slot=2, n_seg=10)
    m2.add_blade([(0.98, 0.0, 0.044, 0.008), (1.12, 0.0, 0.056, 0.009), (1.36, 0.0, 0.032, 0.006), (1.56, 0.0, 0.003, 0.0015)], mat_slot=3)
    lance_extras = [
        {"name": "Tassel_0", "parent": 0, "translation": [0.0, 0.92, 0.024], "extras": {"l1": 0.125, "l2": 0.165},
         "mesh": _make_tassel_seg_mesh(0.125, 0.014, 0.018, 2)},
        {"name": "Tassel_0_tip", "parent": 1, "translation": [0.0, 0.0, 0.125],
         "mesh": _make_tassel_seg_mesh(0.165, 0.018, 0.012, 2)},
        {"name": "Tassel_1", "parent": 1, "translation": [0.014, -0.012, 0.018],
         "mesh": _make_tassel_seg_mesh(0.115, 0.011, 0.009, 1)},
        {"name": "Tassel_2", "parent": 2, "translation": [-0.010, 0.0, 0.080],
         "mesh": _make_tassel_seg_mesh(0.105, 0.010, 0.007, 2)},
    ]
    props.append(_export_c3_1k_prop_glb(
        "br_wingclaw_sky_lance", m2,
        [
            {"color": "#3b2618", "metallic": 0.0, "roughness": 0.58},
            {"color": "#b83224", "metallic": 0.0, "roughness": 0.52, "pattern": "beast-riders/lakota-quillwork-yoke"},
            {"color": "#18825b", "metallic": 0.08, "roughness": 0.34, "pattern": "beast-riders/quetzal-saurian-lamellar"},
            {"color": "#c8963e", "metallic": 0.90, "roughness": 0.26, "relief": "watered_fluted"},
        ],
        {"label": "Mav's Refuge Wingclaw-Talon & Quetzal-Pennant Royal Sky-Lance", "hand": "R", "kind": "spear", "grip": "fist",
         "support": [0.0, -0.20, 0.0, 0.0, 0.42, 0.0], "blade": [0.98, 1.56], "people": "beast_riders", "culture_label": "Beast Riders"},
        extra_nodes=lance_extras,
    ))

    # --- 3. `br_tricorn_carapace_shield` (`hand: "L"`, `low_turn: 90`, front `+X`, top `-Y`!) ---
    m3 = gnat.NativePropMesh()
    m3.add_shield_dish(radius_y=0.34, radius_z=0.27, dome_x=0.068, thick=0.016, n_rings=8, n_seg=30, center=(0.048, 0.0, 0.0), mat_front=0, mat_rim=1)
    # Scalloped brow frill & 3 sculpted Tricorn horns curving forward (+X) and upward (-Y thumb-side!)
    for hz, hy, hl in ((0.0, 0.06, 0.145), (0.11, -0.14, 0.165), (-0.11, -0.14, 0.165)):
        _swept_tube(m3, [[0.095, hy, hz], [0.155, hy - 0.035, hz * 1.06], [0.215, hy - hl * 0.55, hz * 1.10]],
                    [(0.024, 0.024), (0.015, 0.015), (0.003, 0.003)], mat_slot=2, n_seg=12)
    # Rear ironwood & rawhide grip bar at [0,0,0] on -X side of dish
    _swept_tube(m3, [[0.038, -0.09, 0.0], [0.002, -0.055, 0.0], [0.000, 0.0, 0.0], [0.002, 0.055, 0.0], [0.038, 0.09, 0.0]],
                [(0.012, 0.014)] * 5, mat_slot=3, n_seg=10)
    props.append(_export_c3_1k_prop_glb(
        "br_tricorn_carapace_shield", m3,
        [
            {"color": "#5c4832", "metallic": 0.0, "roughness": 0.36, "relief": "salamander_scute", "pattern": "beast-riders/claw-tapestry", "pat_mix": 0.48},
            {"color": "#2e8f4e", "metallic": 0.0, "roughness": 0.48, "pattern": "beast-riders/totem", "pat_mix": 0.55},
            {"color": "#dcd2bc", "metallic": 0.0, "roughness": 0.34},
            {"color": "#4e3824", "metallic": 0.0, "roughness": 0.68},
        ],
        {"label": "Threehorn Tricorn-Crest Osteoderm Carapace War-Shield", "hand": "L", "kind": "shield", "low_turn": 90,
         "grip": "fist", "people": "beast_riders", "culture_label": "Beast Riders"},
    ))

    # --- 4. `br_landcrab_chitin_halberd` ---
    m4 = gnat.NativePropMesh()
    m4.add_lathe([(-0.50, 0.005), (-0.46, 0.019), (0.0, 0.018), (0.82, 0.020), (1.08, 0.022), (1.14, 0.014)], n_seg=16, mat_slot=0)
    m4.add_lathe([(0.78, 0.024), (0.94, 0.028), (1.10, 0.025)], n_seg=14, mat_slot=2)
    # Massive serrated crimson Land-Crab chela axe-blade (+Z) + rear armor-piercing fluke (-Z) + apical spear spike (+Y)
    m4.add_blade([(0.78, 0.06, 0.09, 0.010), (0.88, 0.11, 0.16, 0.013), (0.98, 0.12, 0.18, 0.013), (1.08, 0.09, 0.13, 0.010), (1.15, 0.05, 0.04, 0.004)], mat_slot=1)
    _swept_tube(m4, [[0.0, 0.96, -0.018], [0.0, 0.94, -0.088], [0.0, 0.88, -0.142]], [(0.014, 0.022), (0.010, 0.016), (0.002, 0.004)], mat_slot=1, n_seg=10)
    m4.add_blade([(1.10, 0.0, 0.040, 0.009), (1.24, 0.0, 0.032, 0.007), (1.42, 0.0, 0.003, 0.0015)], mat_slot=3)
    props.append(_export_c3_1k_prop_glb(
        "br_landcrab_chitin_halberd", m4,
        [
            {"color": "#422d1e", "metallic": 0.0, "roughness": 0.64},
            {"color": "#a8201e", "metallic": 0.0, "roughness": 0.20, "relief": "kozane_lacquer", "pattern": "beast-riders/crab-carapace-lacquer", "pat_mix": 0.55},
            {"color": "#9e7a38", "metallic": 0.86, "roughness": 0.34},
            {"color": "#e6dcc6", "metallic": 0.0, "roughness": 0.28},
        ],
        {"label": "Loyalist Land-Crab Serrated Carapace & Chela Heavy Halberd", "hand": "R", "kind": "spear", "grip": "fist",
         "support": [0.0, -0.22, 0.0, 0.0, 0.42, 0.0], "blade": [0.80, 1.42], "people": "beast_riders", "culture_label": "Beast Riders"},
    ))

    # --- 5. `br_spider_silk_drop_reel` ---
    m5 = gnat.NativePropMesh()
    # Ironwood grip spindle along Y + twin spoked chitin reel cheeks + wound golden-cable spider-silk spool
    m5.add_lathe([(-0.11, 0.005), (-0.09, 0.016), (0.0, 0.016), (0.09, 0.016), (0.14, 0.014), (0.16, 0.005)], n_seg=14, mat_slot=0)
    for rx_cheek in (-0.052, 0.052):
        _swept_tube(m5, [[rx_cheek, 0.14, -0.075], [rx_cheek, 0.19, -0.055], [rx_cheek, 0.21, 0.0], [rx_cheek, 0.19, 0.055], [rx_cheek, 0.14, 0.075],
                         [rx_cheek, 0.09, 0.055], [rx_cheek, 0.07, 0.0], [rx_cheek, 0.09, -0.055], [rx_cheek, 0.14, -0.075]],
                    [(0.006, 0.012)] * 9, mat_slot=1, n_seg=10)
    _swept_tube(m5, [[-0.046, 0.14, 0.0], [0.0, 0.14, 0.0], [0.046, 0.14, 0.0]], [(0.052, 0.052), (0.056, 0.056), (0.052, 0.052)], mat_slot=2, n_seg=18)
    _swept_tube(m5, [[0.058, 0.14, 0.0], [0.078, 0.14, 0.045], [0.082, 0.11, 0.068]], [(0.008, 0.008), (0.007, 0.007), (0.011, 0.011)], mat_slot=3, n_seg=10)
    props.append(_export_c3_1k_prop_glb(
        "br_spider_silk_drop_reel", m5,
        [
            {"color": "#3b2618", "metallic": 0.0, "roughness": 0.62},
            {"color": "#2b211c", "metallic": 0.0, "roughness": 0.24, "relief": "salamander_scute"},
            {"color": "#e0b443", "metallic": 0.28, "roughness": 0.28, "motif": "brn_golden_gossamer", "fg": "#f5e8a8"},
            {"color": "#ded5c0", "metallic": 0.0, "roughness": 0.34},
        ],
        {"label": "Highbough Golden-Cable Spider-Silk Canopy Drop Reel", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "beast_riders", "culture_label": "Beast Riders"},
    ))

    # --- 6. `br_stilt_lily_wet_torch` (emissive zero-electric rain-proof jungle torch!) ---
    m6 = gnat.NativePropMesh()
    m6.add_lathe([(-0.16, 0.005), (-0.14, 0.016), (0.0, 0.018), (0.18, 0.022), (0.26, 0.036), (0.29, 0.052), (0.31, 0.044)], n_seg=16, mat_slot=0)
    # Waterproof flared stilt-lily spathe rain-petal hood
    m6.add_lathe([(0.24, 0.032), (0.28, 0.064), (0.33, 0.072), (0.36, 0.056)], n_seg=16, mat_slot=1)
    # Resinous pitch-soaked glow-fungus & stilt-lily flame bulb
    m6.add_lathe([(0.29, 0.018), (0.35, 0.042), (0.42, 0.034), (0.48, 0.016), (0.52, 0.003)], n_seg=16, mat_slot=2)
    props.append(_export_c3_1k_prop_glb(
        "br_stilt_lily_wet_torch", m6,
        [
            {"color": "#4e3824", "metallic": 0.0, "roughness": 0.72, "pattern": "beast-riders/cloth-3"},
            {"color": "#26593a", "metallic": 0.0, "roughness": 0.32, "relief": "pleated_hakama"},
            {"color": "#ff9d2e", "metallic": 0.0, "roughness": 0.28, "emissive": "#ff881c", "emissive_energy": 2.8},
        ],
        {"label": "Waterproof Stilt-Lily Resin & Glow-Fungus Canopy Wet-Torch", "hand": "L", "kind": "tool", "grip": "fist",
         "lit": True, "people": "beast_riders", "culture_label": "Beast Riders"},
    ))

    # --- 7. `br_combtree_mead_gourd` (`Sip_Pos` + `Sip_0..2` — replaces borrowed `scyvoi_kumis_horn_flask`!) ---
    m7 = gnat.NativePropMesh()
    # Constricted double-bulb calabash gourd centered at [0.036, 0.01, 0.0] so palm wraps lower waist cleanly
    gourd_prof = [
        (-0.095, 0.012), (-0.082, 0.052), (-0.042, 0.066), (-0.004, 0.040),
        (0.036, 0.054), (0.078, 0.042), (0.104, 0.026), (0.118, 0.029), (0.122, 0.022),
    ]
    m7.add_lathe(gourd_prof, n_seg=20, offset=(0.036, 0.0, 0.0), mat_slot=0)
    # Spider-silk waist sling + green three-claw medallion band
    m7.add_lathe([(-0.016, 0.043), (-0.004, 0.045), (0.010, 0.046)], n_seg=18, offset=(0.036, 0.0, 0.0), mat_slot=1)
    m7.add_lathe([(0.098, 0.028), (0.114, 0.031)], n_seg=18, offset=(0.036, 0.0, 0.0), mat_slot=2)
    mead_extras = [
        {"name": "Sip_Pos", "parent": 0, "translation": [0.059, 0.118, -0.018]},
        {"name": "Sip_0", "parent": 0, "translation": [0.036, 0.110, 0.0], "extras": {"stage": 0, "edible": "drink"}, "mesh": _make_disc_meniscus_mesh(0.021, 3)},
        {"name": "Sip_1", "parent": 0, "translation": [0.036, 0.088, 0.0], "extras": {"stage": 1, "edible": "drink"}, "mesh": _make_disc_meniscus_mesh(0.028, 3)},
        {"name": "Sip_2", "parent": 0, "translation": [0.036, 0.058, 0.0], "extras": {"stage": 2, "edible": "drink"}, "mesh": _make_disc_meniscus_mesh(0.036, 3)},
    ]
    props.append(_export_c3_1k_prop_glb(
        "br_combtree_mead_gourd", m7,
        [
            {"color": "#b8742a", "metallic": 0.0, "roughness": 0.36, "pattern": "beast-riders/totem", "pat_mix": 0.35},
            {"color": "#2e8f4e", "metallic": 0.0, "roughness": 0.56, "pattern": "beast-riders/claw-tapestry"},
            {"color": "#d69e36", "metallic": 0.0, "roughness": 0.24},
            {"color": "#e8a024", "metallic": 0.0, "roughness": 0.14},
        ],
        {"label": "Beeswax-Sealed Calabash Gourd of Fermented Combtree Honey-Mead", "hand": "R", "kind": "tool", "grip": "wide",
         "upright": [0, 1, 0], "point": [0.059, 0.118, -0.018],
         "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
         "people": "beast_riders", "culture_label": "Beast Riders"},
        extra_nodes=mead_extras,
    ))

    # --- 8. `br_smoked_riverfish_skewer` (`Bite_Pos` + `Bite_0..2`) ---
    m8 = gnat.NativePropMesh()
    m8.add_lathe([(-0.08, 0.004), (0.0, 0.006), (0.24, 0.004), (0.27, 0.001)], n_seg=10, mat_slot=0)
    b8_0, b8_1, b8_2 = gnat.NativePropMesh(), gnat.NativePropMesh(), gnat.NativePropMesh()
    b8_0.add_lathe([(0.175, 0.008), (0.195, 0.028, 0.016), (0.225, 0.024, 0.014), (0.248, 0.006)], n_seg=14, mat_slot=1)
    b8_1.add_lathe([(0.115, 0.010), (0.138, 0.032, 0.018), (0.165, 0.028, 0.016), (0.178, 0.009)], n_seg=14, mat_slot=2)
    b8_2.add_lathe([(0.055, 0.008), (0.078, 0.030, 0.017), (0.105, 0.026, 0.015), (0.118, 0.008)], n_seg=14, mat_slot=1)
    fish_extras = [
        {"name": "Bite_Pos", "parent": 0, "translation": [0.015, 0.236, 0.0]},
        {"name": "Bite_0", "parent": 0, "extras": {"stage": 0, "edible": "food"}, "mesh": b8_0},
        {"name": "Bite_1", "parent": 0, "extras": {"stage": 1, "edible": "food"}, "mesh": b8_1},
        {"name": "Bite_2", "parent": 0, "extras": {"stage": 2, "edible": "food"}, "mesh": b8_2},
    ]
    props.append(_export_c3_1k_prop_glb(
        "br_smoked_riverfish_skewer", m8,
        [
            {"color": "#5c3d24", "metallic": 0.0, "roughness": 0.72},
            {"color": "#9e5424", "metallic": 0.0, "roughness": 0.38, "relief": "salamander_scute"},
            {"color": "#b8321e", "metallic": 0.0, "roughness": 0.34},
        ],
        {"label": "Ridertown Hickory-Smoked Gar-Fish & Jungle-Pepper Skewer", "hand": "R", "kind": "tool", "grip": "fist",
         "point": [0.015, 0.236, 0.0], "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
         "people": "beast_riders", "culture_label": "Beast Riders"},
        extra_nodes=fish_extras,
    ))

    # --- 9. `pmn_whirling_bullroarer` (`0` bamboo, `0` pottery — live Verlet cord + painted *churinga* slat!) ---
    m9 = gnat.NativePropMesh()
    m9.add_lathe([(-0.09, 0.005), (-0.07, 0.015), (0.0, 0.016), (0.09, 0.015), (0.13, 0.012), (0.145, 0.005)], n_seg=14, mat_slot=0)
    t9_cord = _make_tassel_seg_mesh(0.145, 0.006, 0.006, 1)
    t9_slat = gnat.NativePropMesh()
    # Sculpted leaf-shaped hardwood bullroarer slat along +Z (`[0,0,0]..[0,0,0.24]`) with bevelled edges & Dreaming rings!
    _swept_tube(
        t9_slat,
        [[0.0, 0.0, 0.0], [0.0, 0.0, 0.05], [0.0, 0.0, 0.12], [0.0, 0.0, 0.19], [0.0, 0.0, 0.245]],
        [(0.004, 0.010), (0.005, 0.028), (0.006, 0.036), (0.005, 0.026), (0.002, 0.004)],
        mat_slot=2,
        n_seg=12,
    )
    props.append(_export_c3_1k_prop_glb(
        "pmn_whirling_bullroarer", m9,
        [
            {"color": "#593b26", "metallic": 0.0, "roughness": 0.72},
            {"color": "#b59e6b", "metallic": 0.0, "roughness": 0.84, "motif": "pmn_dogbane_twine"},
            {"color": "#9e2416", "metallic": 0.0, "roughness": 0.92, "motif": "pmn_hand_track_rings", "fg": "#ede8dc"},
        ],
        {"label": "Payntja-Mana Track-Ring Painted Mahogany Whirling Bullroarer", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "painted_men", "culture_label": "Painted Men"},
        extra_nodes=[
            {"name": "Tassel_0", "parent": 0, "translation": [0.0, 0.142, 0.0], "extras": {"l1": 0.145, "l2": 0.245}, "mesh": t9_cord},
            {"name": "Tassel_0_tip", "parent": 1, "translation": [0.0, 0.0, 0.145], "mesh": t9_slat},
        ],
    ))

    # --- 10. `pmn_coolamon_pigment_palette` (`0` pottery — carved canyon-oak burl trough + 5 mineral pigment cakes!) ---
    m10 = gnat.NativePropMesh()
    # Curved burl coolamon dish held upright in left palm
    _swept_tube(
        m10,
        [[0.045, 0.022, -0.14], [0.045, 0.012, -0.07], [0.045, 0.008, 0.0], [0.045, 0.012, 0.07], [0.045, 0.022, 0.14]],
        [(0.042, 0.010), (0.076, 0.012), (0.088, 0.013), (0.076, 0.012), (0.042, 0.010)],
        mat_slot=0,
        n_seg=14,
    )
    # 5 mineral pigment cakes inside the trough: red-ochre, pipeclay, celadonite, yellow-ochre + pebble muller
    for cz, m_sl in ((-0.075, 1), (-0.025, 2), (0.025, 3), (0.075, 1)):
        m10.add_lathe([(0.014, 0.004), (0.022, 0.024), (0.028, 0.018), (0.030, 0.003)], n_seg=12, offset=(0.045, 0.0, cz), mat_slot=m_sl)
    props.append(_export_c3_1k_prop_glb(
        "pmn_coolamon_pigment_palette", m10,
        [
            {"color": "#734a2d", "metallic": 0.0, "roughness": 0.78, "motif": "pmn_rarrk_crosshatch", "pat_mix": 0.42},
            {"color": "#a82416", "metallic": 0.0, "roughness": 0.94},
            {"color": "#ede8dc", "metallic": 0.0, "roughness": 0.94},
            {"color": "#268a7d", "metallic": 0.0, "roughness": 0.92},
        ],
        {"label": "Carved Canyon-Oak Burl Coolamon Trough & Five-Mineral Pigment Palette", "hand": "L", "kind": "tool",
         "grip": "wide", "upright": [0, 1, 0], "people": "painted_men", "culture_label": "Painted Men"},
    ))

    # --- 11. `pmn_chewed_reed_paint_brush` (`0` bamboo — smooth un-noded canyon sedge/willow stem + chewed fibrous tip!) ---
    m11 = gnat.NativePropMesh()
    m11.add_lathe([(-0.09, 0.003), (-0.06, 0.0065), (0.0, 0.0072), (0.11, 0.0065), (0.145, 0.0078)], n_seg=12, mat_slot=0)
    m11.add_lathe([(0.125, 0.0082), (0.145, 0.0088), (0.155, 0.0080)], n_seg=12, mat_slot=1)  # glossy pinyon-pitch sinew ferrule
    m11.add_lathe([(0.152, 0.0075), (0.175, 0.0105), (0.198, 0.0065), (0.212, 0.0018)], n_seg=12, mat_slot=2)  # ochre/pipeclay-loaded chewed sedge fibers
    props.append(_export_c3_1k_prop_glb(
        "pmn_chewed_reed_paint_brush", m11,
        [
            {"color": "#bfa86e", "metallic": 0.0, "roughness": 0.76},
            {"color": "#211914", "metallic": 0.0, "roughness": 0.22},
            {"color": "#ede8dc", "metallic": 0.0, "roughness": 0.92, "motif": "pmn_rarrk_crosshatch", "fg": "#c4301c", "pat_mix": 0.55},
        ],
        {"label": "Sinew-Bound Canyon Sedge Chewed-Fibre Rarrk Paint Brush", "hand": "R", "kind": "tool", "grip": "pinch",
         "people": "painted_men", "culture_label": "Painted Men"},
    ))

    # --- 12. `pmn_pitch_willow_tus_jug` (`Sip_Pos` + `Sip_0..2`, `0` pottery — glossy pinyon-pitch coiled willow basket jug!) ---
    m12 = gnat.NativePropMesh()
    tus_prof = [
        (-0.098, 0.018), (-0.088, 0.048), (-0.035, 0.072), (0.025, 0.068),
        (0.068, 0.040), (0.098, 0.030), (0.118, 0.035), (0.124, 0.028),
    ]
    m12.add_lathe(tus_prof, n_seg=20, offset=(0.034, 0.0, 0.0), mat_slot=0)
    # Matte red-ochre & pipeclay rarrk shoulder band over glossy pitch body + dogbane lug loops
    m12.add_lathe([(0.012, 0.070), (0.038, 0.064), (0.058, 0.050)], n_seg=20, offset=(0.034, 0.0, 0.0), mat_slot=1)
    for sgn_z in (-1.0, 1.0):
        _swept_tube(m12, [[0.034, 0.025, sgn_z * 0.066], [0.034, 0.045, sgn_z * 0.082], [0.034, 0.065, sgn_z * 0.052]],
                    [(0.006, 0.006)] * 3, mat_slot=2, n_seg=8)
    tus_extras = [
        {"name": "Sip_Pos", "parent": 0, "translation": [0.061, 0.118, -0.021]},
        {"name": "Sip_0", "parent": 0, "translation": [0.034, 0.114, 0.0], "extras": {"stage": 0, "edible": "drink"}, "mesh": _make_disc_meniscus_mesh(0.025, 3)},
        {"name": "Sip_1", "parent": 0, "translation": [0.034, 0.090, 0.0], "extras": {"stage": 1, "edible": "drink"}, "mesh": _make_disc_meniscus_mesh(0.028, 3)},
        {"name": "Sip_2", "parent": 0, "translation": [0.034, 0.055, 0.0], "extras": {"stage": 2, "edible": "drink"}, "mesh": _make_disc_meniscus_mesh(0.042, 3)},
    ]
    props.append(_export_c3_1k_prop_glb(
        "pmn_pitch_willow_tus_jug", m12,
        [
            {"color": "#241b15", "metallic": 0.0, "roughness": 0.22, "motif": "pmn_dogbane_twine", "fg": "#4a3525", "pat_mix": 0.35},
            {"color": "#9e2416", "metallic": 0.0, "roughness": 0.92, "motif": "pmn_rarrk_crosshatch", "fg": "#ede8dc", "pat_mix": 0.85},
            {"color": "#b59e6b", "metallic": 0.0, "roughness": 0.86},
            {"color": "#2d6e78", "metallic": 0.0, "roughness": 0.10},
        ],
        {"label": "Pinyon-Pitch Waterproofed Coiled Canyon-Willow Tus Water-Jug", "hand": "R", "kind": "tool", "grip": "wide",
         "upright": [0, 1, 0], "point": [0.061, 0.118, -0.021],
         "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
         "people": "painted_men", "culture_label": "Painted Men"},
        extra_nodes=tus_extras,
    ))

    # --- 13. `pmn_canyon_oak_drone_pipe` (`0` bamboo — termite-hollowed flared canyon-oak *yidaki* + pitch mouthpiece!) ---
    m13 = gnat.NativePropMesh()
    # Gently curved organic flared hardwood drone pipe (`-0.12 m` glossy pinyon-pitch mouthpiece -> `+0.98 m` flared bell)
    pipe_pts = [[0.0, -0.12, -0.01], [0.0, 0.0, 0.0], [0.0, 0.28, 0.018], [0.0, 0.62, 0.048], [0.0, 0.96, 0.092]]
    pipe_rad = [(0.022, 0.022), (0.025, 0.025), (0.032, 0.032), (0.044, 0.044), (0.062, 0.062)]
    _swept_tube(m13, pipe_pts, pipe_rad, mat_slot=1, n_seg=18)
    m13.add_lathe([(-0.145, 0.018), (-0.125, 0.026), (-0.085, 0.025)], n_seg=16, offset=(0.0, 0.0, -0.01), mat_slot=0)  # glossy pitch wax mouthpiece
    props.append(_export_c3_1k_prop_glb(
        "pmn_canyon_oak_drone_pipe", m13,
        [
            {"color": "#211914", "metallic": 0.0, "roughness": 0.22},
            {"color": "#8a5d3c", "metallic": 0.0, "roughness": 0.92, "motif": "pmn_rarrk_crosshatch", "fg": "#ede8dc", "pat_mix": 0.82},
        ],
        {"label": "Hollowed Canyon-Oak & Pinyon-Pitch Rarrk Dreaming Drone-Pipe", "hand": "R", "kind": "tool", "grip": "wide",
         "support": [0.0, 0.24, 0.015, 0.0, 0.52, 0.038], "people": "painted_men", "culture_label": "Painted Men"},
    ))

    # --- 14. `pmn_obsidian_fighting_pick` (`0.00` metal — conchoidal volcanic obsidian spike + glossy pitch mastic + mahogany haft!) ---
    m14 = gnat.NativePropMesh()
    m14.add_lathe([(-0.22, 0.005), (-0.19, 0.018), (0.0, 0.016), (0.34, 0.018), (0.46, 0.021), (0.50, 0.008)], n_seg=16, mat_slot=0)
    # Bulging glossy pinyon-pitch & wet pronghorn-sinew mastic binding bulb at y=0.41
    m14.add_lathe([(0.35, 0.020), (0.39, 0.032), (0.44, 0.032), (0.47, 0.019)], n_seg=16, scale_xz=(0.90, 1.25), mat_slot=1)
    # Flaked volcanic black obsidian forward fighting pick-blade (+Z) & rear counter-spike (-Z)
    m14.add_blade([(0.37, 0.04, 0.046, 0.012), (0.41, 0.09, 0.052, 0.013), (0.43, 0.16, 0.034, 0.009), (0.40, 0.23, 0.004, 0.002)], mat_slot=2)
    m14.add_blade([(0.39, -0.04, 0.034, 0.009), (0.42, -0.09, 0.026, 0.007), (0.43, -0.13, 0.004, 0.002)], mat_slot=2)
    # Pipeclay grip band & Korona feather pommel tuft
    m14.add_lathe([(-0.12, 0.0175), (-0.04, 0.0178), (0.06, 0.0175)], n_seg=14, mat_slot=3)
    props.append(_export_c3_1k_prop_glb(
        "pmn_obsidian_fighting_pick", m14,
        [
            {"color": "#593b26", "metallic": 0.0, "roughness": 0.74},
            {"color": "#1f1712", "metallic": 0.0, "roughness": 0.22},
            {"color": "#111317", "metallic": 0.0, "roughness": 0.16, "relief": "cuneiform_scale"},
            {"color": "#ede8dc", "metallic": 0.0, "roughness": 0.92, "motif": "pmn_kayapo_dots", "fg": "#c4301c", "pat_mix": 0.72},
        ],
        {"label": "Pinyon-Pitch Hafted Volcanic Obsidian Highway Fighting Pick", "hand": "R", "kind": "axe", "grip": "fist",
         "blade": [0.37, 0.50], "people": "painted_men", "culture_label": "Painted Men"},
    ))

    # --- 15. `pmn_wandjina_feather_shield` (`hand: "L"`, `low_turn: 90`, front `+X`, top `-Y`, `0.00` metal!) ---
    m15 = gnat.NativePropMesh()
    # ElongatedArnhem/Kimberley curved hardwood & bark war-shield (`radius_y=0.42`, `radius_z=0.22`)
    m15.add_shield_dish(radius_y=0.42, radius_z=0.22, dome_x=0.052, thick=0.015, n_rings=8, n_seg=28, center=(0.046, 0.0, 0.0), mat_front=0, mat_rim=1)
    # Radial Korona scarlet/celadonite feather crown along the upper (`-Y`) shield crest!
    for kf in range(7):
        ang = -0.75 + 1.50 * kf / 6.0
        sy_f = -math.cos(ang)
        sz_f = math.sin(ang)
        _swept_tube(
            m15,
            [[0.052, sy_f * 0.38, sz_f * 0.19], [0.058, sy_f * 0.46, sz_f * 0.24], [0.062, sy_f * 0.53, sz_f * 0.28]],
            [(0.005, 0.016), (0.004, 0.020), (0.002, 0.006)],
            mat_slot=2,
            n_seg=8,
        )
    # Carved canyon-oak rear grip bar on -X
    _swept_tube(m15, [[0.036, -0.09, 0.0], [0.002, -0.055, 0.0], [0.000, 0.0, 0.0], [0.002, 0.055, 0.0], [0.036, 0.09, 0.0]],
                [(0.012, 0.014)] * 5, mat_slot=3, n_seg=10)
    props.append(_export_c3_1k_prop_glb(
        "pmn_wandjina_feather_shield", m15,
        [
            {"color": "#ede8dc", "metallic": 0.0, "roughness": 0.92, "motif": "pmn_hand_track_rings", "fg": "#9e2416", "pat_mix": 0.88},
            {"color": "#9e2416", "metallic": 0.0, "roughness": 0.92, "motif": "pmn_rarrk_crosshatch", "fg": "#ede8dc", "pat_mix": 0.82},
            {"color": "#c4301c", "metallic": 0.0, "roughness": 0.52, "motif": "pmn_korona_plume", "fg": "#2d9689", "pat_mix": 0.85},
            {"color": "#593b26", "metallic": 0.0, "roughness": 0.76},
        ],
        {"label": "Wandjina Pipeclay, Stencilled-Hand & Korona-Feather War-Shield", "hand": "L", "kind": "shield", "low_turn": 90,
         "grip": "fist", "people": "painted_men", "culture_label": "Painted Men"},
    ))

    # --- 16. `pmn_roasted_camas_skewer` (`Bite_Pos` + `Bite_0..2`, `0` bamboo — peeled willow stick!) ---
    m16 = gnat.NativePropMesh()
    m16.add_lathe([(-0.08, 0.004), (0.0, 0.006), (0.23, 0.004), (0.26, 0.001)], n_seg=10, mat_slot=0)
    b16_0, b16_1, b16_2 = gnat.NativePropMesh(), gnat.NativePropMesh(), gnat.NativePropMesh()
    b16_0.add_lathe([(0.172, 0.007), (0.194, 0.026), (0.218, 0.022), (0.236, 0.005)], n_seg=14, mat_slot=1)
    b16_1.add_lathe([(0.114, 0.008), (0.136, 0.028), (0.160, 0.024), (0.174, 0.007)], n_seg=14, mat_slot=2)
    b16_2.add_lathe([(0.058, 0.007), (0.080, 0.027), (0.104, 0.023), (0.116, 0.007)], n_seg=14, mat_slot=1)
    camas_extras = [
        {"name": "Bite_Pos", "parent": 0, "translation": [0.024, 0.204, 0.0]},
        {"name": "Bite_0", "parent": 0, "extras": {"stage": 0, "edible": "food"}, "mesh": b16_0},
        {"name": "Bite_1", "parent": 0, "extras": {"stage": 1, "edible": "food"}, "mesh": b16_1},
        {"name": "Bite_2", "parent": 0, "extras": {"stage": 2, "edible": "food"}, "mesh": b16_2},
    ]
    props.append(_export_c3_1k_prop_glb(
        "pmn_roasted_camas_skewer", m16,
        [
            {"color": "#bfa86e", "metallic": 0.0, "roughness": 0.78},
            {"color": "#5c3648", "metallic": 0.0, "roughness": 0.44},
            {"color": "#94562a", "metallic": 0.0, "roughness": 0.40},
        ],
        {"label": "Earth-Oven Caramelized Camas-Bulb & Pronghorn Skewer", "hand": "R", "kind": "tool", "grip": "fist",
         "point": [0.024, 0.204, 0.0], "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
         "people": "painted_men", "culture_label": "Painted Men"},
        extra_nodes=camas_extras,
    ))

    return props


# ===========================================================================================================
# 4. LAYER-SAFE GEOMETRY PRIMITIVES & SCULPTED 3D PLATE / PECTORAL / FEATHER HELPERS
# ===========================================================================================================

def _solidify_preserve_fabric(
    name: str,
    Q_outer: np.ndarray,
    paint: Dict[str, Any],
    ref_origin: Any = None,
    thick: float = 0.0044,
    rim_lip: float = 0.0018,
    rigid_joint: Optional[str] = None,
    role: Optional[str] = None,
    side: Optional[str] = None,
    no_conform: bool = False,
) -> Part:
    pt = pf.solidify_plate_grid(
        name, Q_outer, paint, ref_origin=ref_origin, thick=thick, rim_lip=rim_lip,
        rigid_joint=rigid_joint, role=role, side=side, no_conform=no_conform,
    )
    if isinstance(paint, dict):
        pt.paint = dict(paint)
    return pt


def _skull_bowl_preserve_fabric(
    name: str,
    paint: Dict[str, Any],
    f_brow: float = 0.635,
    f_low: float = -0.09,
    ease: float = 0.0180,
    rows: int = 18,
    n: int = 42,
    medial_comb: float = 0.0030,
) -> Part:
    pt = pf.forged_skull_bowl(name, paint, f_brow=f_brow, f_low=f_low, ease=ease, rows=rows, n=n, medial_comb=medial_comb)
    if isinstance(paint, dict):
        pt.paint = dict(paint)
    return pt


def _open_brow_cap(
    name: str,
    paint: Any,
    f_brow: float = 0.635,
    f_nape: float = -0.09,
    f_top: float = 1.15,
    ease: float = 0.019,
    peak: float = 0.0,
    rows: int = 15,
    n: int = 40,
) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    f_brow_eff = max(float(f_brow), float(f_eyes) + 0.098, 0.63)
    f_low_eff = min(float(f_nape), -0.085)
    f_top_eff = max(float(f_top), 1.14)
    ease_eff = max(float(ease), 0.0185)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, f_low_eff, dtype=np.float64)
    half_span = 0.56 * math.pi
    for j, an in enumerate(angles):
        ang_f = abs(an - math.pi)
        if ang_f < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * ang_f / half_span)
            f_rim[j] = f_low_eff + (f_brow_eff - f_low_eff) * (w ** 0.78)
    c_eq = a + (b - a) * 0.58
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.096) + ease_eff
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (f_top_eff - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij + up * (float(peak) * (u ** 1.35))
            if f_ij <= 0.74:
                c_ray = a + (b - a) * max(f_ij, 0.16)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease_eff)) + ease_eff
            else:
                u_top = min(1.0, (f_ij - 0.74) / max(0.08, f_top_eff - 0.74))
                r_ij = r_eq[j] * max(0.04, math.sqrt(max(0.0, 1.0 - u_top ** 1.68)))
                if f_ij <= 0.96:
                    h_hit = first_hit(a + (b - a) * f_ij, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease_eff)
            Q[i, j] = c_pos + d * max(r_ij, 0.004)
    apex = b + up * max(0.028, (f_top_eff - 1.0) * H + float(peak) + ease_eff * 0.50)
    Q[-1] = apex + (Q[-1] - apex) * 0.04
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _feather_arc_fan(
    name: str,
    host_cap: Part,
    paint: Any,
    height: float = 0.120,
    spread: float = 1.14,
    tilt_back: float = 0.18,
    f_plane: float = 0.72,
    thick: float = 0.009,
    cols: int = 19,
) -> Part:
    """Volumetric 3D radial feather crest welded `-2.5 mm` directly into `host_cap` (`0 mm` gap)."""
    a, b, up, bk, left = head_frame()
    c = a + (b - a) * float(f_plane)
    up_fan = up * math.cos(tilt_back) + bk * math.sin(tilt_back)
    up_fan /= max(float(np.linalg.norm(up_fan)), 1e-9)
    nrm_fan = np.cross(left, up_fan)
    nrm_fan /= max(float(np.linalg.norm(nrm_fan)), 1e-9)

    hp = host_cap.P
    Rh, Ch = hp.shape[:2]
    htris = []
    hverts = hp.reshape(-1, 3)
    for i_r in range(Rh - 1):
        for j_c in range(Ch):
            j1 = (j_c + 1) % Ch
            v00, v10 = i_r * Ch + j_c, (i_r + 1) * Ch + j_c
            v11, v01 = (i_r + 1) * Ch + j1, i_r * Ch + j1
            htris.append((v00, v10, v11))
            htris.append((v00, v11, v01))
    host_bvh = core.FastBVH(hverts, np.array(htris, dtype=np.int32))

    dirs, r_roots = [], []
    for j in range(cols):
        an = -spread + 2.0 * spread * j / max(cols - 1, 1)
        d = left * math.sin(an) + up_fan * math.cos(an)
        d /= max(float(np.linalg.norm(d)), 1e-9)
        t_in = host_bvh.ray_cast(c + d * 0.32, -d, maxd=0.30)
        if t_in is not None:
            r_rt = max(0.035, (0.32 - float(t_in)) - 0.0025)
        else:
            idx_n = int(np.argmin(np.linalg.norm(hverts - (c + d * 0.10)[None, :], axis=1)))
            v_near = hverts[idx_n] - c
            L_near = max(float(np.linalg.norm(v_near)), 1e-6)
            d = v_near / L_near
            r_rt = max(0.035, L_near - 0.0025)
        dirs.append(d)
        r_roots.append(r_rt)

    n_arch = 9
    mid_i = n_arch // 2
    half_t = 0.5 * float(thick)
    Q = np.zeros((n_arch, cols, 3), dtype=np.float64)
    for i in range(n_arch):
        if i <= mid_i:
            sgn = 1.0
            v = i / float(mid_i)
        else:
            sgn = -1.0
            v = (n_arch - 1 - i) / float(mid_i)
        lat = sgn * half_t * ((1.0 - 0.80 * (v ** 1.4)) if i != mid_i else 0.0)
        for j in range(cols):
            u_j = abs(2.0 * j / max(cols - 1, 1) - 1.0)
            h_col = float(height) * (1.0 - 0.28 * (u_j ** 1.6))
            scallop = 1.0 + 0.04 * math.cos(j * math.pi) * v
            r_cur = r_roots[j] + h_col * v * scallop
            Q[i, j] = c + dirs[j] * r_cur + nrm_fan * lat + bk * (0.012 * (v ** 2))
    return Part(name, Q, False, ["body"] * n_arch, paint, rigid_joint="Head")


def _two_surface_dorsal_pad(
    gid: str,
    torso_ent: Optional[Dict[str, Any]],
    paint: Any,
    w_pad: float = 0.17,
    h_pad: float = 0.20,
    z_center: Optional[float] = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` + `5x7` `closed=False` lashing-mat (`Rule D_back` + `18 mm` bare-float safe)."""
    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, paint, w_pad=w_pad, h_pad=h_pad, z_center=z_center, gap=0.0058, thick=0.026)
    zc = float(oc[2])
    hw, hh = 0.5 * float(w_pad), 0.5 * float(h_pad)
    Q_m = np.zeros((5, 7, 3), dtype=np.float64)
    for r_m in range(5):
        uz = (r_m / 4.0 - 0.5) * 2.0
        for c_m in range(7):
            ux = (c_m / 6.0 - 0.5) * 2.0
            Q_m[r_m, c_m] = [float(oc[0]) + ux * hw * 0.78, float(oc[1]) - 0.002 - 0.003 * (ux * ux + uz * uz), zc - uz * hh * 0.78]
    lashmat = Part(f"{gid}_lashmat", Q_m, False, ["body"] * 5, paint, rigid_joint="Spine2", role="drape")
    lashmat.no_conform = True
    return [pad, lashmat], oc


def _mark_dorsal_parts(parts: Sequence[Any]) -> List[Part]:
    out = _flat(parts)
    for pt in out:
        pt.rigid_joint = "Spine2"
        pt.role = "drape"
        pt.no_conform = True
    return out


def _push_pauldron_out(part: Part, side: str, dr: float = 0.012) -> Part:
    a_j, e_j = J(side + "Arm"), J(side + "ForeArm")
    ax = e_j - a_j
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a_j[0])) - 0.012
    P_new = part.P.copy()
    for r_i in range(P_new.shape[0]):
        for c_i in range(P_new.shape[1]):
            v = P_new[r_i, c_i] - a_j
            proj = float(np.dot(v, ax_u))
            rad_v = v - ax_u * proj
            rn = float(np.linalg.norm(rad_v))
            if rn > 1e-6:
                P_new[r_i, c_i] = P_new[r_i, c_i] + (rad_v / rn) * float(dr)
            if abs(float(P_new[r_i, c_i, 0])) < x_lim:
                P_new[r_i, c_i, 0] = math.copysign(x_lim, float(a_j[0]))
    part.P = P_new
    return part


def _pectoral_disc(gid: str, host_parts: Any, z_center: float, radius: float, paint: Any, pbr_tag: Optional[Dict[str, Any]] = None) -> Part:
    surf = lib.dense_surface_pts(host_parts) if host_parts else None
    bare = lib.bare_trunk_surface_pts()
    all_s = np.vstack([bare, surf]) if (surf is not None and len(surf)) else bare
    c2 = spine_at(min(float(z_center), core.TOP))[:2]
    tx = float(c2[0])
    m = (np.abs(all_s[:, 0] - tx) <= 0.022) & (np.abs(all_s[:, 2] - float(z_center)) <= 0.024) & (all_s[:, 1] < -0.02)
    y_front = float(np.percentile(all_s[m, 1], 6)) if m.any() else -0.142
    p_ctr = np.array([tx, y_front - 0.0055, float(z_center)], dtype=np.float64)
    disc = rosette(f"{gid}_pectoral", p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), float(radius), paint, n=18, thick=0.009)
    disc.role = "band"
    disc.no_conform = True
    if pbr_tag:
        _tag_pbr(disc, **pbr_tag)
    return disc


def _wrap_kilt(gid: str, paint_main: Any, z_bot: Optional[float] = None, flare: float = 0.075) -> List[Part]:
    WAIST, CROTCH = core.WAIST, core.CROTCH
    zb = (core.KNEE + 0.045) if z_bot is None else float(z_bot)
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f"{gid}_wrap", zb, z_top, ease=0.022, paint=paint_main,
        n=44, rows=18, hang_from=WAIST - 0.035, flare=max(float(flare), 0.065),
        group_below=CROTCH + 0.02, hull_from=WAIST - 0.020,
    )
    P_k = kilt.P
    P_k[0, :, 2] = np.maximum(P_k[0, :, 2], z_top)
    P_k[1, :, 2] = np.maximum(P_k[1, :, 2], WAIST + 0.004)
    return [kilt]


def _vambraces(gid: str, paint_main: Any, f0: float = 0.46, f1: float = 0.93, over_sleeve: bool = False) -> List[Part]:
    pts = []
    extra_r = 0.0074 if over_sleeve else 0.0018
    for s in (L, R):
        cuff = sleeve(f"{gid}_vam_{s[0]}", s, paint_main, f0=f0, f1=f1, ease=0.010, flare=0.002, rows=9, n=28)
        cuff.role = "cuff"
        cuff.side = s[0]
        for r_i in range(cuff.P.shape[0]):
            ctr = cuff.P[r_i].mean(axis=0)
            d = cuff.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            cuff.P[r_i] = ctr + d * ((nrm + extra_r) / np.maximum(nrm, 1e-6))
        pts.append(cuff)
    return pts


def _safe_boots(gid: str, sole_p: Any, shaft_p: Any, top: float = 0.40, ease_top: float = 0.011, cuff_p: Any = None) -> List[Part]:
    bt = list(boots(gid, sole_p, shaft_p, top=top, ease_top=ease_top, cuff_paint=cuff_p))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
    return bt


def _sculpted_cuirass(gid: str, paint_plate: Dict[str, Any], z_bot_off: float = -0.044) -> Part:
    """Sternum-bridged single-wall sculpted 3D plate cuirass (`plate_forge.solidify_plate_grid`, `thick=0.0046`)."""
    raw = torso_tube(f"{gid}_raw", core.TOP - 0.010, core.WAIST + z_bot_off, 0.025, paint_plate, n=42, rows=13)
    # Bridge any female sternum cleavage valley smoothly so armor never caves into spandex boob-plate!
    Q = raw.P.copy()
    for r_i in range(Q.shape[0]):
        zr = float(Q[r_i, :, 2].mean())
        if core.WAIST + 0.04 <= zr <= core.SHOULDER - 0.02:
            front_m = (Q[r_i, :, 1] < -0.04) & (np.abs(Q[r_i, :, 0]) <= 0.095)
            if front_m.any():
                y_peak = float(Q[r_i, front_m, 1].min())
                for c_i in np.nonzero(np.abs(Q[r_i, :, 0]) <= 0.060)[0]:
                    if Q[r_i, c_i, 1] < -0.03:
                        w_b = 1.0 - abs(float(Q[r_i, c_i, 0])) / 0.060
                        Q[r_i, c_i, 1] = (1.0 - 0.72 * w_b) * Q[r_i, c_i, 1] + (0.72 * w_b) * y_peak
    sol = _solidify_preserve_fabric(f"{gid}_plate", Q, paint_plate, thick=0.0046, rim_lip=0.0020)
    return sol


# ===========================================================================================================
# 5. PAINTED MEN (`painted_men`) — ALL 15 SYMMETRIC M/F 1K PBR TIERS (`13` PORTED + `brine_scraper` + `npc_pm4`)
# ===========================================================================================================

PMN_TIERS_ORDERED: List[Tuple[str, float, str, Optional[str], str, Optional[Dict[str, str]]]] = [
    ("cliff_folk", 0.16, "Alcove Camas-Digger & Rarrk Bark-Cloth Commoner", None,
     "skin_pmn_hand_stencil_rarrk", {"R": "pmn_roasted_camas_skewer"}),
    ("brine_scraper", 0.10, "Clan I Playa Brine-Crust Scraper & Pitch-Pan Gatherer", None,
     "skin_pmn_wandjina_pipeclay_ash", {"R": "pmn_pitch_willow_tus_jug"}),
    ("woodcarver", 0.11, "Coolamon & Pukamani Juniper-Log Carver", None,
     "skin_pmn_hand_stencil_rarrk", {"L": "pmn_coolamon_pigment_palette", "R": "pmn_chewed_reed_paint_brush"}),
    ("cliff_fisher", 0.11, "Moat-Seep Bunchgrass Cape & Willow-Trap Fisher", None,
     "skin_pmn_kayapo_ochre_bands", {"R": "pmn_pitch_willow_tus_jug"}),
    ("sling_hunter", 0.11, "Playa Pronghorn & Woomera Stalker", None,
     "skin_pmn_kayapo_ochre_bands", {"R": "msh_painted_woomera_dart"}),
    ("whistle_scout", 0.13, "Canyon-Lip Bullroarer & Track-Ring Scout", None,
     "skin_pmn_hand_stencil_rarrk", {"R": "pmn_whirling_bullroarer"}),
    ("slat_warrior", 0.09, "Painted Bark & Hardwood-Rod Warra Heavy Foot", None,
     "skin_pmn_hand_stencil_rarrk", {"R": "pmn_obsidian_fighting_pick", "L": "msh_painted_bark_shield"}),
    ("warden", 0.05, "Pukamani Alcove-Warden & Feather-Crest Warleader", None,
     "skin_pmn_kayapo_ochre_bands", {"R": "msh_painted_bullroarer_lance", "L": "pmn_wandjina_feather_shield"}),
    ("woad_champion", 0.05, "Kayapo-Ochre & Stencilled-Hand Shock Champion", None,
     "skin_pmn_kayapo_ochre_bands", {"R": "pmn_obsidian_fighting_pick", "L": "pmn_wandjina_feather_shield"}),
    ("totem_singer", 0.05, "Stone-Circle Lorrkon Singer & Wandjina Dreaming Shaman", None,
     "skin_pmn_wandjina_pipeclay_ash", {"R": "pmn_canyon_oak_drone_pipe"}),
    ("clan_chief", 0.04, "Payntja-Mana Playa Truce-Ring & Korona-Plume Clan Elder", None,
     "skin_pmn_wandjina_pipeclay_ash", {"R": "pmn_canyon_oak_drone_pipe"}),
    ("pc_raven_reiver", 0.00, "Payntja Cliff-Wall Woomera Reiver (PC)", "pc",
     "skin_pmn_hand_stencil_rarrk", {"R": "msh_painted_woomera_dart", "L": "pmn_wandjina_feather_shield"}),
    ("hero_tlaaw_warchief", 0.00, "High Warra-Chief of the Canyon-Mouth Alcoves", "important_npc",
     "skin_pmn_kayapo_ochre_bands", {"R": "msh_painted_bullroarer_lance", "L": "pmn_wandjina_feather_shield"}),
    ("hero_orchil_totemsinger", 0.00, "High Dreaming-Seer of the Painted Stone-Circles", "important_npc",
     "skin_pmn_wandjina_pipeclay_ash", {"R": "pmn_canyon_oak_drone_pipe"}),
    ("npc_pm4_broken_stair_ambusher", 0.00, "Clan IV Broken-Stair Highway Warleader (Obsidian & Wandjina Ambusher)", "important_npc",
     "skin_pmn_wandjina_pipeclay_ash", {"R": "pmn_obsidian_fighting_pick", "L": "pmn_wandjina_feather_shield"}),
]

PMN_SLOT_STEMS: Dict[str, Tuple[str, str, str, str, str, str]] = {
    "cliff_folk": ("cliff_headband", "cliff_bark_tunic", "cliff_wristwraps", "cliff_bark_leggings", "cliff_buck_moccasins", "cliff_tus_basket"),
    "brine_scraper": ("brine_sun_hat", "brine_dogbane_harness", "brine_pitch_guards", "brine_sage_kilt", "brine_pitch_sandals", "brine_pan_hod"),
    "woodcarver": ("carver_headband", "carver_apron_tunic", "carver_bone_cuffs", "carver_ochre_leggings", "carver_crag_boots", "carver_coolamon_hod"),
    "cliff_fisher": ("fisher_sun_hat", "fisher_bunchgrass_cape", "fisher_willow_wraps", "fisher_bunchgrass_kilt", "fisher_cliff_sandals", "fisher_willow_creel"),
    "sling_hunter": ("stalker_pronghorn_hood", "stalker_harness", "stalker_sinew_bracers", "stalker_pronghorn_leggings", "stalker_playa_moccasins", "stalker_dart_quiver"),
    "whistle_scout": ("scout_headband", "scout_bark_jerkin", "scout_seed_armlets", "scout_track_leggings", "scout_crag_boots", "scout_bark_shield"),
    "slat_warrior": ("warra_feather_casque", "warra_bark_cuirass", "warra_bark_vambraces", "warra_ochre_leggings", "warra_lashed_warboots", "warra_rarrk_shield"),
    "warden": ("warden_korona_helm", "warden_dreaming_cuirass", "warden_painted_vambraces", "warden_dreaming_leggings", "warden_fur_warboots", "warden_lorrkon_standard"),
    "woad_champion": ("champion_feather_crown", "champion_ochre_harness", "champion_seed_bracers", "champion_war_kilt", "champion_crag_moccasins", "champion_feather_mantle"),
    "totem_singer": ("singer_wandjina_crown", "singer_lorrkon_robe", "singer_rattle_cuffs", "singer_pipeclay_leggings", "singer_ritual_moccasins", "singer_lorrkon_pole"),
    "clan_chief": ("chief_truce_headdress", "chief_rarrk_state_robe", "chief_celadonite_cuffs", "chief_rarrk_leggings", "chief_truce_warboots", "chief_korona_mantle"),
    "pc_raven_reiver": ("reiver_korona_helm", "reiver_hand_cuirass", "reiver_bark_vambraces", "reiver_night_leggings", "reiver_cliff_warboots", "reiver_shield_quiver"),
    "hero_tlaaw_warchief": ("warchief_double_crown", "warchief_xray_panoply", "warchief_war_vambraces", "warchief_kayapo_leggings", "warchief_alcove_warboots", "warchief_pukamani_shield"),
    "hero_orchil_totemsinger": ("seer_wandjina_halo", "seer_dreaming_vestment", "seer_seed_rattles", "seer_dreaming_leggings", "seer_circle_moccasins", "seer_lorrkon_reliquary"),
    "npc_pm4_broken_stair_ambusher": ("pm4_wandjina_warcrest", "pm4_obsidian_hide_mantle", "pm4_obsidian_pitch_vambraces", "pm4_dogbane_war_kilt", "pm4_pitch_crag_warboots", "pm4_ambusher_shield_cape"),
}


def _pmn_paints() -> Dict[str, Any]:
    return {
        "rarrk_bark": P("pmn_oak_bark", 0.06, [
            B("bottom", 0.0, 0.08, "pmn_rarrk_crosshatch", "pmn_pipeclay", "pmn_red_ochre", 0.10),
            B("top", 0.0, 0.04, "solid", "pmn_pinyon_pitch"),
        ], [PN(0.0, 1.0, "pmn_rarrk_crosshatch", "pmn_pipeclay", "pmn_oak_bark", 0.22)], fabric="cloth.bark.tapa"),
        "rarrk_crimson": P("pmn_red_ochre", 0.05, [
            B("bottom", 0.0, 0.10, "pmn_hand_track_rings", "pmn_pipeclay", "pmn_charcoal", 0.12),
            B("top", 0.0, 0.04, "solid", "pmn_pinyon_pitch"),
        ], [PN(0.0, 1.0, "pmn_rarrk_crosshatch", "pmn_yellow_ochre", "pmn_red_ochre", 0.22)], fabric="cloth.bark.tapa"),
        "kayapo_war": P("pmn_charcoal", 0.05, [
            B("bottom", 0.0, 0.08, "pmn_hand_track_rings", "pmn_pipeclay", "pmn_red_ochre", 0.10),
            B("top", 0.0, 0.04, "solid", "pmn_pinyon_pitch"),
        ], [PN(0.0, 1.0, "pmn_kayapo_dots", "pmn_pipeclay", "pmn_charcoal", 0.22)], fabric="armor.lamellar.rawhide"),
        "hand_dreaming": P("pmn_juniper_bark", 0.05, [
            B("bottom", 0.0, 0.08, "pmn_rarrk_crosshatch", "pmn_yellow_ochre", "pmn_red_ochre", 0.10),
            B("top", 0.0, 0.04, "solid", "pmn_pipeclay"),
        ], [PN(0.0, 1.0, "pmn_hand_track_rings", "pmn_pipeclay", "pmn_juniper_bark", 0.24)], fabric="armor.lamellar.horn"),
        "dogbane_sage": P("pmn_sagebrush", 0.07, [
            B("bottom", 0.0, 0.07, "pmn_rarrk_crosshatch", "pmn_pipeclay", "pmn_red_ochre", 0.09),
            B("top", 0.0, 0.04, "solid", "pmn_pinyon_pitch"),
        ], [PN(0.0, 1.0, "pmn_dogbane_twine", "pmn_dogbane", "pmn_sagebrush", 0.18)], fabric="straw.reed.plaited"),
        "bunchgrass": P("pmn_bunchgrass", 0.07, [
            B("bottom", 0.0, 0.06, "pmn_rarrk_crosshatch", "pmn_red_ochre", "pmn_charcoal", 0.08),
        ], [PN(0.0, 1.0, "pmn_cured_bark", "pmn_red_ochre", "pmn_bunchgrass", 0.16)], fabric="straw.reed.plaited"),
        "pronghorn": P("pmn_pronghorn", 0.06, [
            B("bottom", 0.0, 0.06, "pmn_kayapo_dots", "pmn_pipeclay", "pmn_red_ochre", 0.09),
        ], [PN(0.0, 1.0, "pmn_cured_bark", "pmn_pipeclay", "pmn_pronghorn", 0.16)], fabric="leather.buckskin"),
        "korona_plume": P("pmn_crimson_hi", 0.04, [
            B("bottom", 0.0, 0.06, "solid", "pmn_pipeclay"),
            B("top", 0.0, 0.05, "solid", "pmn_celadonite_hi"),
        ], [PN(0.0, 1.0, "pmn_korona_plume", "pmn_celadonite_hi", "pmn_crimson_hi", 0.20)], fabric="plumage.feathers.raptor"),
        "wandjina_halo": P("pmn_pipeclay", 0.04, [
            B("bottom", 0.0, 0.07, "pmn_rarrk_crosshatch", "pmn_red_ochre", "pmn_charcoal", 0.08),
            B("top", 0.0, 0.05, "rays", "pmn_red_ochre", "pmn_pipeclay", 0.03),
        ], [PN(0.0, 1.0, "pmn_hand_track_rings", "pmn_red_ochre", "pmn_pipeclay", 0.22)], fabric="plumage.feathers.raptor"),
        "abalone_pect": P("pmn_abalone", 0.03, [
            B("bottom", 0.0, 0.05, "solid", "pmn_dentalium"),
        ], [PN(0.0, 1.0, "pmn_abalone_dentalium", "pmn_dentalium", "pmn_abalone", 0.22)], fabric="shell.nacre"),
        "obsidian_hide": P("pmn_obsidian", 0.04, [
            B("bottom", 0.0, 0.08, "pmn_rarrk_crosshatch", "pmn_pipeclay", "pmn_red_ochre", 0.10),
            B("top", 0.0, 0.05, "solid", "pmn_pinyon_pitch"),
        ], [PN(0.0, 1.0, "pmn_kayapo_dots", "pmn_pipeclay", "pmn_obsidian", 0.22)], fabric="stone.obsidian.pancake_flaked"),
        "pitch_tus": P("pmn_pinyon_pitch", 0.05, [
            B("top", 0.0, 0.06, "pmn_rarrk_crosshatch", "pmn_yellow_ochre", "pmn_red_ochre", 0.08),
        ], [PN(0.0, 1.0, "pmn_dogbane_twine", "pmn_dogbane", "pmn_pinyon_pitch", 0.16)], fabric="cloth.oilskin.tarred_seams"),
        "seed_bead": P("pmn_red_ochre", 0.04, [
            B("bottom", 0.0, 0.04, "beads", "pmn_pipeclay", "pmn_celadonite_hi", 0.025),
            B("top", 0.0, 0.04, "beads", "pmn_yellow_ochre", "pmn_charcoal", 0.025),
        ], [PN(0.0, 1.0, "pmn_kayapo_dots", "pmn_pipeclay", "pmn_red_ochre", 0.18)], fabric="shell.nacre"),
        "winter_fur": P("pmn_winter_pelt", 0.06, [
            B("bottom", 0.0, 0.08, "pmn_rarrk_crosshatch", "pmn_pipeclay", "pmn_red_ochre", 0.10),
        ], fabric="fur.wolf"),
    }


def build_single_painted_men_tier(tid: str, sex: str) -> List[Dict[str, Any]]:
    """Build all 6 slots (`head`, `torso`, `gloves`, `legs`, `feet`, `back`) for one `painted_men` tier & sex."""
    is_f = (sex == "f")
    up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    left = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    PP = _pmn_paints()
    h_id, t_id, g_id, l_id, f_id, b_id = [f"pmn_n_{sex}_{st}" for st in PMN_SLOT_STEMS[tid]]
    out: List[Dict[str, Any]] = []

    def _c(gid: str, lbl: str, sl: str, pts: Any, ch: bool = False, cf: bool = False, lg: bool = False, ot: bool = False) -> Dict[str, Any]:
        return _compile_c3_piece(gid, lbl, sl, pts, "painted_men", covers_hair=ch, covers_face=cf, legged=lg, open_torso=ot)

    if tid == "cliff_folk":
        hb = _tag_pbr(head_rings(f"{h_id}_r", 0.67, 0.73, 0.004, PP["dogbane_sage"], n=36, rows=5), matte_pigment=True)
        out.append(_c(h_id, "Payntja Twined Sagebrush & Pipeclay Brow-Headband", "head", [hb], ch=False))
        tr = _tag_pbr(torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.024, PP["rarrk_bark"], n=42, rows=14), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["dogbane_sage"], high=0.024)
        slv = lib.tapered_sleeves(t_id, PP["dogbane_sage"], "elbow")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.026, PP["pitch_tus"], [tr]), pinyon_pitch=True)
        pec = _pectoral_disc(t_id, [tr], core.CHEST + 0.032, 0.036, PP["abalone_pect"], {"nacre_shell": True})
        t_ent = _c(t_id, "Alcove Rarrk Bark-Cloth, Abalone & Pitch-Belt Tunic", "torso", [tr, col, slv, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Twined Dogbane & Pinyon-Pitch Wristwraps", "gloves", _vambraces(g_id, PP["dogbane_sage"], 0.58, 0.93)))
        out.append(_c(l_id, "Twined Sagebrush & Bark-Fibre Wrap-Kilt", "legs", _wrap_kilt(l_id, PP["dogbane_sage"]), lg=False))
        out.append(_c(f_id, "Sinew-Sewn Pronghorn & Pitch-Soled Moccasins", "feet", _safe_boots(f_id, PP["pitch_tus"], PP["pronghorn"], top=0.36)))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["dogbane_sage"])
        tus = _tag_pbr(lib.capped_tube(f"{b_id}_tus", [oc - up * 0.11, oc + BACK_DIR * 0.038, oc + up * 0.12 + BACK_DIR * 0.028], 0.064, 0.050, PP["pitch_tus"], n=18, rigid_joint="Spine2"), pinyon_pitch=True)
        out.append(_c(b_id, "Pinyon-Pitch Sealed Coiled Willow Tus Water-Basket", "back", _mark_dorsal_parts([pad_pts, tus])))

    elif tid == "brine_scraper":
        # NEW Clan I `brine_scraper`: sun-glare sagebrush hat, bare painted chest w/ dogbane & abalone harness, pitch forearm guards, sage wrap kilt!
        cap = _open_brow_cap(f"{h_id}_cap", PP["dogbane_sage"], peak=0.028)
        brm = brim(f"{h_id}_brm", 0.65, 0.128, PP["bunchgrass"], ease=0.015, rows=5, n=40, lift=0.014, scallop=0.06)
        out.append(_c(h_id, "Clan I Sun-Bleached Sagebrush & Brine-Reed Glare Hat", "head", [cap, brm], ch=True))
        if not is_f:
            s1 = lib.proud_sash_baldric(f"{t_id}_s1", PP["dogbane_sage"], None, width=0.064)
            blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.044, core.WAIST + 0.028, PP["pitch_tus"], [s1]), pinyon_pitch=True)
            pec = _pectoral_disc(t_id, [s1], core.CHEST + 0.028, 0.040, PP["abalone_pect"], {"nacre_shell": True})
            t_ent = _c(t_id, "Clan I Dogbane, Pinyon-Pitch & Dentalium Brine-Scraper Harness", "torso", [s1, blt, pec], ot=True)
        else:
            tr = torso_tube(f"{t_id}_bod", core.TOP - 0.008, core.WAIST + 0.035, 0.022, PP["dogbane_sage"], n=40, rows=10)
            blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.044, core.WAIST + 0.028, PP["pitch_tus"], [tr]), pinyon_pitch=True)
            pec = _pectoral_disc(t_id, [tr], core.CHEST + 0.032, 0.038, PP["abalone_pect"], {"nacre_shell": True})
            t_ent = _c(t_id, "Clan I Cropped Twined-Dogbane & Abalone Brine-Scraper Bodice", "torso", [tr, blt, pec], ot=False)
        out.append(t_ent)
        out.append(_c(g_id, "Glossy Pinyon-Pitch Waterproofed Brine-Raker Forearm Guards", "gloves", _tag_pbr(_vambraces(g_id, PP["pitch_tus"], 0.48, 0.93), pinyon_pitch=True)))
        out.append(_c(l_id, "Salt-Rimed Twined Sagebrush & Dogbane Playa Wrap-Kilt", "legs", _wrap_kilt(l_id, PP["dogbane_sage"], z_bot=core.KNEE + 0.06), lg=False))
        snd = _tag_pbr(sandal(f_id, P("pmn_pinyon_pitch", 0.04, fabric="cloth.oilskin.tarred_seams"), PP["dogbane_sage"], guard=False, laces=2), pinyon_pitch=True)
        for pt in snd:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
        out.append(_c(f_id, "Pitch-Sealed Rawhide & Willow-Cord Playa Brine Sandals", "feet", snd))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["dogbane_sage"])
        pan = _tag_pbr(blob(f"{b_id}_pan", oc + BACK_DIR * 0.024, (0.21, 0.052, 0.26), PP["pitch_tus"], n=18, rows=13, out=BACK_DIR, rigid_joint="Spine2"), pinyon_pitch=True)
        salt = _tag_pbr(blob(f"{b_id}_salt", oc + BACK_DIR * 0.046, (0.14, 0.026, 0.16), P("pmn_brine_crust", 0.05, fabric="cloth.felt"), n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2"), matte_pigment=True)
        out.append(_c(b_id, "Pitch-Coated Willow Brine-Scraping Hod & Salt Cakes", "back", _mark_dorsal_parts([pad_pts, pan, salt])))

    elif tid == "woodcarver":
        hb = _tag_pbr(head_rings(f"{h_id}_r", 0.67, 0.73, 0.004, PP["rarrk_crimson"], n=36, rows=5), matte_pigment=True)
        out.append(_c(h_id, "Rarrk-Painted Bark & Ochre Carver Brow-Headband", "head", [hb], ch=False))
        tr = torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.024, PP["pronghorn"], n=42, rows=14)
        col = stand_collar(f"{t_id}_col", PP["rarrk_bark"], high=0.024)
        slv = lib.tapered_sleeves(t_id, PP["pronghorn"], 0.45)
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        sash = _tag_pbr(lib.proud_sash_baldric(f"{t_id}_sash", PP["rarrk_bark"], [tr], width=0.066), matte_pigment=True)
        blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.028, PP["rarrk_crimson"], [tr, sash]), matte_pigment=True)
        pec = _pectoral_disc(t_id, [tr, sash], core.CHEST + 0.030, 0.038, PP["obsidian_hide"], {"obsidian": True})
        t_ent = _c(t_id, "Ochre-Stained Pronghorn, Rarrk & Obsidian-Adze Carver Tunic", "torso", [tr, col, slv, sash, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Dentalium & Bone-Bead Carver Forearm Wraps", "gloves", _tag_pbr(_vambraces(g_id, PP["abalone_pect"], 0.52, 0.92), nacre_shell=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["pronghorn"], PP["pitch_tus"], PP["rarrk_bark"], boot_top=0.39)
        out.append(_c(l_id, "Danxia Ochre-Dusted Pronghorn Carver Leggings", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Pitch-Welted Juniper-Carver Crag Boots", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["rarrk_bark"], w_pad=0.18, h_pad=0.21)
        cool = _tag_pbr(blob(f"{b_id}_cool", oc + BACK_DIR * 0.022, (0.20, 0.056, 0.28), PP["rarrk_bark"], n=18, rows=14, out=BACK_DIR, rigid_joint="Spine2"), matte_pigment=True)
        slab = _tag_pbr(blob(f"{b_id}_slab", oc - up * 0.04 + BACK_DIR * 0.048, (0.12, 0.026, 0.14), PP["rarrk_crimson"], n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2"), matte_pigment=True)
        out.append(_c(b_id, "Carved Juniper-Burl Coolamon Trough & Ochre Grinding Hod", "back", _mark_dorsal_parts([pad_pts, cool, slab])))

    elif tid == "cliff_fisher":
        cap = _open_brow_cap(f"{h_id}_cap", PP["bunchgrass"], peak=0.032)
        brm = brim(f"{h_id}_brm", 0.65, 0.122, PP["bunchgrass"], ease=0.014, rows=5, n=40, lift=0.016, scallop=0.07)
        out.append(_c(h_id, "Woven Canyon-Willow & Bunchgrass Sun-and-Spray Hat", "head", [cap, brm], ch=True))
        tr = torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.024, PP["dogbane_sage"], n=42, rows=14)
        col = stand_collar(f"{t_id}_col", PP["bunchgrass"], high=0.024)
        slv = lib.tapered_sleeves(t_id, PP["dogbane_sage"], "elbow")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.122, PP["bunchgrass"], [tr], drop=0.098)
        blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.026, PP["pitch_tus"], [tr]), pinyon_pitch=True)
        t_ent = _c(t_id, "Twined Dogbane, Bunchgrass Rain-Shawl & Pitch-Belt Tunic", "torso", [tr, col, slv, shw, blt])
        out.append(t_ent)
        out.append(_c(g_id, "Plaited Willow-Withe & Pitch-Cord Wristwraps", "gloves", _tag_pbr(_vambraces(g_id, PP["pitch_tus"], 0.56, 0.93), pinyon_pitch=True)))
        out.append(_c(l_id, "Twined Sagebrush & Bunchgrass Fisher Wrap-Kilt", "legs", _wrap_kilt(l_id, PP["bunchgrass"]), lg=False))
        snd = sandal(f_id, PP["pitch_tus"], PP["pronghorn"], guard=False, laces=2)
        for pt in snd:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
        out.append(_c(f_id, "Strapped Rawhide & Willow-Cord Moat-Wall Cliff Sandals", "feet", snd))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["bunchgrass"])
        crl = lib.capped_tube(f"{b_id}_crl", [oc - up * 0.12, oc + BACK_DIR * 0.038, oc + up * 0.13 + BACK_DIR * 0.032], 0.052, 0.074, PP["bunchgrass"], n=18, rigid_joint="Spine2")
        out.append(_c(b_id, "Coiled Canyon-Willow Seep Fish-Creel", "back", _mark_dorsal_parts([pad_pts, crl])))

    elif tid == "sling_hunter":
        cap = _open_brow_cap(f"{h_id}_cap", PP["pronghorn"])
        a_h, b_h, up_h, bk_h, left_h = head_frame()
        ears = []
        for sgn, tg in ((-1.0, "R"), (1.0, "L")):
            pe, _ = lib.anchor_on_part(cap, a_h + (b_h - a_h) * 0.92 + left_h * (sgn * 0.068) - bk_h * 0.010, sink=0.003)
            ears.append(lib.capped_tube(f"{h_id}_ear_{tg}", [pe, pe + up_h * 0.064 + left_h * (sgn * 0.020) + bk_h * 0.012], 0.017, 0.004, PP["pronghorn"], n=10, rigid_joint="Head"))
        out.append(_c(h_id, "Playa Pronghorn-Hide Decoy Stalker Hood", "head", [cap, ears], ch=True))
        if not is_f:
            s1 = lib.proud_sash_baldric(f"{t_id}_s1", PP["seed_bead"], None, width=0.064)
            blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.044, core.WAIST + 0.028, PP["pronghorn"], [s1])
            pec = _pectoral_disc(t_id, [s1], core.CHEST + 0.028, 0.042, PP["abalone_pect"], {"nacre_shell": True})
            t_ent = _c(t_id, "Kayapo Seed-Bandolier & Abalone-Pectoral Stalker Harness", "torso", [s1, blt, pec], ot=True)
        else:
            tr = torso_tube(f"{t_id}_bod", core.TOP - 0.004, core.WAIST - 0.058, 0.024, PP["pronghorn"], n=42, rows=14)
            col = stand_collar(f"{t_id}_col", PP["seed_bead"], high=0.024)
            slv = lib.tapered_sleeves(t_id, PP["pronghorn"], 0.42)
            lib.pre_expand_trunk_for_sleeves(tr, slv)
            s1 = lib.proud_sash_baldric(f"{t_id}_s1", PP["seed_bead"], [tr], width=0.062)
            blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.028, PP["kayapo_war"], [tr, s1])
            pec = _pectoral_disc(t_id, [tr, s1], core.CHEST + 0.032, 0.040, PP["abalone_pect"], {"nacre_shell": True})
            t_ent = _c(t_id, "Pronghorn-Hide, Seed-Sash & Abalone Stalker Hunt-Bodice", "torso", [tr, col, slv, s1, blt, pec], ot=False)
        out.append(t_ent)
        out.append(_c(g_id, "Pronghorn Rawhide & Dentalium Woomera Bracers", "gloves", _vambraces(g_id, PP["pronghorn"], 0.50, 0.92)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["pronghorn"], PP["juniper_bark"] if "juniper_bark" in PP else PP["pitch_tus"], PP["pronghorn"], boot_top=0.38)
        out.append(_c(l_id, "Playa Brush-Tanned Pronghorn Stalker Leggings", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Soft-Soled Pronghorn Playa Stalker Moccasins", "feet", bt_f))
        out.append(_c(b_id, "Woven Willow & Rarrk Bark Woomera-Dart Quiver", "back",
                      lib.build_quiver_or_case_back(b_id, t_ent, PP["pronghorn"], PP["rarrk_bark"], PP["pitch_tus"], fletch_paint=PP["korona_plume"], n_projectiles=4)))

    elif tid == "whistle_scout":
        hb = _tag_pbr(head_rings(f"{h_id}_r", 0.67, 0.73, 0.004, PP["seed_bead"], n=36, rows=5), nacre_shell=True)
        out.append(_c(h_id, "Canyon-Lip Dentalium & Celadonite-Bead Scout Headband", "head", [hb], ch=False))
        tr = _tag_pbr(torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.024, PP["hand_dreaming"], n=42, rows=14), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["seed_bead"], high=0.025)
        slv = lib.tapered_sleeves(t_id, PP["dogbane_sage"], "elbow")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        sash = lib.proud_sash_baldric(f"{t_id}_sash", PP["seed_bead"], [tr], width=0.064)
        blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.028, PP["pitch_tus"], [tr, sash]), pinyon_pitch=True)
        pec = _pectoral_disc(t_id, [tr, sash], core.CHEST + 0.032, 0.040, PP["obsidian_hide"], {"obsidian": True})
        t_ent = _c(t_id, "Track-Ring Bark, Pitch-Belt & Obsidian-Pectoral Scout Jerkin", "torso", [tr, col, slv, sash, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Beaded Dentalium & Canyon-Seed Scout Armlets", "gloves", _vambraces(g_id, PP["seed_bead"], 0.52, 0.92)))
        out.append(_c(l_id, "Twined Dogbane & Rarrk Runner Wrap-Kilt", "legs", _wrap_kilt(l_id, PP["rarrk_bark"], z_bot=core.KNEE + 0.055), lg=False))
        out.append(_c(f_id, "Lashed Rawhide Canyon-Lip Runner Boots", "feet", _safe_boots(f_id, PP["pitch_tus"], PP["hand_dreaming"], top=0.38)))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["dogbane_sage"])
        shd = _tag_pbr(blob(f"{b_id}_shd", oc + BACK_DIR * 0.020, (0.22, 0.036, 0.30), PP["hand_dreaming"], n=18, rows=14, out=BACK_DIR, rigid_joint="Spine2"), matte_pigment=True)
        out.append(_c(b_id, "Oval Track-Ring & Stencilled-Hand Painted Bark Shield", "back", _mark_dorsal_parts([pad_pts, shd])))

    elif tid == "slat_warrior":
        cap = _open_brow_cap(f"{h_id}_cap", PP["hand_dreaming"])
        cr = crest(f"{h_id}_cr", 0.095, PP["korona_plume"], rows=5, cols=16, a0=-0.65, a1=1.35, thick=0.012, host_part=cap)
        out.append(_c(h_id, "Korona Feather-Crested Mountain-Mahogany Warra Casque", "head", [cap, cr], ch=True))
        tr = _tag_pbr(torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.025, PP["rarrk_crimson"], n=44, rows=15), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["hand_dreaming"], high=0.028)
        slv = lib.tapered_sleeves(t_id, PP["rarrk_bark"], "wrist")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        pld = [_push_pauldron_out(pauldron(f"{t_id}_pld_{s[0]}", s, PP["hand_dreaming"]), s, 0.012) for s in (L, R)]
        blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.030, PP["pitch_tus"], [tr]), pinyon_pitch=True)
        pec = _pectoral_disc(t_id, [tr], core.CHEST + 0.034, 0.042, PP["obsidian_hide"], {"obsidian": True})
        t_ent = _c(t_id, "Cured-Oak Bark, Obsidian-Pectoral & Mahogany-Rod Warra Cuirass", "torso", [tr, col, slv, pld, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Sinew-Lashed Rarrk Bark & Pitch Vambraces", "gloves", _vambraces(g_id, PP["hand_dreaming"], 0.46, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["kayapo_war"], PP["pitch_tus"], PP["kayapo_war"], boot_top=0.41)
        out.append(_c(l_id, "Kayapo-Banded Charcoal & Red-Ochre Warra Leggings", "legs", _tag_pbr(tr_l, matte_pigment=True), lg=True))
        out.append(_c(f_id, "Rawhide-Lashed Plateau Warra Heavy Warboots", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["hand_dreaming"])
        shd = _tag_pbr(blob(f"{b_id}_shd", oc + BACK_DIR * 0.022, (0.20, 0.038, 0.34), PP["rarrk_crimson"], n=18, rows=14, out=BACK_DIR, rigid_joint="Spine2"), matte_pigment=True)
        out.append(_c(b_id, "Narrow Arnhem Rarrk & X-Ray Beast Hardwood Shield", "back", _mark_dorsal_parts([pad_pts, shd])))

    elif tid == "warden":
        cap = _open_brow_cap(f"{h_id}_cap", PP["kayapo_war"])
        fan = _feather_arc_fan(f"{h_id}_fan", cap, PP["korona_plume"], height=0.115, spread=1.08, tilt_back=0.16)
        out.append(_c(h_id, "Pukamani Painted War-Helm & Korona Feather Diadem", "head", [cap, fan], ch=True))
        tr = _tag_pbr(torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.025, PP["hand_dreaming"], n=44, rows=15), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["korona_plume"], high=0.028)
        slv = lib.tapered_sleeves(t_id, PP["rarrk_crimson"], "wrist")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        pld = [_push_pauldron_out(pauldron(f"{t_id}_pld_{s[0]}", s, PP["kayapo_war"]), s, 0.012) for s in (L, R)]
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.122, PP["korona_plume"], [tr], drop=0.092)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.030, PP["seed_bead"], [tr])
        pec = _pectoral_disc(t_id, [tr, shw], core.CHEST + 0.034, 0.044, PP["abalone_pect"], {"nacre_shell": True})
        t_ent = _c(t_id, "Polychrome Dreaming-Ring Cuirass, Abalone Pectoral & Feather Collar", "torso", [tr, col, slv, pld, shw, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Pukamani Dot-and-Rarrk Painted Bark Vambraces", "gloves", _vambraces(g_id, PP["kayapo_war"], 0.45, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["rarrk_crimson"], PP["pitch_tus"], PP["hand_dreaming"], paint_cuff=PP["winter_fur"], boot_top=0.42)
        out.append(_c(l_id, "Polychrome Rarrk & Celadonite Alcove-Warden Leggings", "legs", _tag_pbr(tr_l, matte_pigment=True), lg=True))
        out.append(_c(f_id, "Cliff-Winter Pronghorn Fur-Cuffed Warden Warboots", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["kayapo_war"])
        shd = blob(f"{b_id}_shd", oc + BACK_DIR * 0.020, (0.24, 0.038, 0.32), PP["hand_dreaming"], n=18, rows=14, out=BACK_DIR, rigid_joint="Spine2")
        std = lib.capped_tube(f"{b_id}_std", [oc - up * 0.10 + BACK_DIR * 0.038, oc + up * 0.24 + BACK_DIR * 0.044], 0.028, 0.022, PP["korona_plume"], n=12, rigid_joint="Spine2")
        out.append(_c(b_id, "Dorsal Pukamani Shield & Feathered Lorrkon War-Standard", "back", _mark_dorsal_parts([pad_pts, shd, std])))

    elif tid == "woad_champion":
        cap = _open_brow_cap(f"{h_id}_cap", PP["kayapo_war"])
        fan = _feather_arc_fan(f"{h_id}_fan", cap, PP["korona_plume"], height=0.132, spread=1.18, tilt_back=0.18)
        out.append(_c(h_id, "Radiant Korona-Feather & Kayapo-Dot Shock War-Crown", "head", [cap, fan], ch=True))
        if not is_f:
            shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.120, PP["korona_plume"], None, drop=0.088)
            s1 = lib.proud_sash_baldric(f"{t_id}_s1", PP["seed_bead"], [shw], width=0.066)
            blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.030, PP["seed_bead"], [s1])
            pec = _pectoral_disc(t_id, [shw, s1], core.CHEST + 0.028, 0.045, PP["obsidian_hide"], {"obsidian": True})
            t_ent = _c(t_id, "Kayapo Beaded Bandoliers & Obsidian-Pectoral Shock Harness", "torso", [shw, s1, blt, pec], ot=True)
        else:
            tr = _tag_pbr(torso_tube(f"{t_id}_bod", core.TOP - 0.004, core.WAIST - 0.058, 0.024, PP["kayapo_war"], n=42, rows=14), matte_pigment=True)
            col = stand_collar(f"{t_id}_col", PP["korona_plume"], high=0.025)
            slv = lib.tapered_sleeves(t_id, PP["korona_plume"], 0.38)
            lib.pre_expand_trunk_for_sleeves(tr, slv)
            shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.120, PP["korona_plume"], [tr], drop=0.090)
            blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.030, PP["seed_bead"], [tr])
            pec = _pectoral_disc(t_id, [tr, shw], core.CHEST + 0.032, 0.044, PP["obsidian_hide"], {"obsidian": True})
            t_ent = _c(t_id, "Kayapo-Ochre & Obsidian-Pectoral Painted Shock War-Bodice", "torso", [tr, col, slv, shw, blt, pec], ot=False)
        out.append(t_ent)
        out.append(_c(g_id, "Crimson-Ochre & Dentalium Shock Bracers", "gloves", _vambraces(g_id, PP["seed_bead"], 0.48, 0.93)))
        out.append(_c(l_id, "Wraparound Rarrk, Kayapo-Dot & Dogbane War-Kilt", "legs", _wrap_kilt(l_id, PP["rarrk_crimson"], flare=0.080), lg=False))
        out.append(_c(f_id, "Snug Bare-Leg Rawhide & Winter-Fur Shock Warboots", "feet", _safe_boots(f_id, PP["pitch_tus"], PP["kayapo_war"], top=0.39, cuff_p=PP["winter_fur"])))
        out.append(_c(b_id, "Cliff-Winter Pronghorn Pelt & Korona-Feather War-Mantle", "back", lib.dorsal_cloth_cape(b_id, t_ent, PP["winter_fur"])))

    elif tid == "totem_singer":
        cap = _open_brow_cap(f"{h_id}_cap", PP["wandjina_halo"])
        fan = _feather_arc_fan(f"{h_id}_fan", cap, PP["wandjina_halo"], height=0.122, spread=1.22, tilt_back=0.12)
        out.append(_c(h_id, "Wandjina Pipeclay & Ochre Rayed Halo-Feather Crown", "head", [cap, fan], ch=True))
        rb = _tag_pbr(torso_tube(f"{t_id}_rb", core.TOP - 0.004, core.KNEE - 0.055, 0.025, PP["rarrk_bark"], n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.11, group_below=core.CROTCH + 0.02), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["wandjina_halo"], high=0.026)
        slv = lib.tapered_sleeves(t_id, PP["rarrk_bark"], "wrist")
        lib.pre_expand_trunk_for_sleeves(rb, slv)
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.124, PP["wandjina_halo"], [rb], drop=0.096)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.040, core.WAIST + 0.030, PP["seed_bead"], [rb])
        pec = _pectoral_disc(t_id, [rb, shw], core.CHEST + 0.034, 0.044, PP["abalone_pect"], {"nacre_shell": True})
        t_ent = _c(t_id, "Polychrome Rarrk, Wandjina & Abalone Ritual Bark-Cloth Robe", "torso", [rb, col, slv, shw, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Canyon-Seed Pod & Dentalium Shaman Rattle Cuffs", "gloves", _vambraces(g_id, PP["seed_bead"], 0.52, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["rarrk_bark"], PP["pitch_tus"], PP["wandjina_halo"], boot_top=0.38)
        out.append(_c(l_id, "Pipeclay & Red-Ochre Dreaming Ritual Leggings", "legs", _tag_pbr(tr_l, matte_pigment=True), lg=True))
        out.append(_c(f_id, "Pipeclay-Stencilled Pronghorn Stone-Circle Moccasins", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["rarrk_bark"])
        log_p = _tag_pbr(lib.capped_tube(f"{b_id}_log", [oc - up * 0.14, oc + BACK_DIR * 0.034, oc + up * 0.22 + BACK_DIR * 0.036], 0.046, 0.042, PP["rarrk_crimson"], n=18, rigid_joint="Spine2"), matte_pigment=True)
        plm = lib.capped_tube(f"{b_id}_plm", [oc + up * 0.19 + BACK_DIR * 0.035, oc + up * 0.29 + BACK_DIR * 0.042], 0.032, 0.012, PP["korona_plume"], n=12, rigid_joint="Spine2")
        out.append(_c(b_id, "Carved Hollow-Oak Lorrkon Dreaming Pole Pack", "back", _mark_dorsal_parts([pad_pts, log_p, plm])))

    elif tid == "clan_chief":
        cap = _open_brow_cap(f"{h_id}_cap", PP["rarrk_crimson"])
        fan = _feather_arc_fan(f"{h_id}_fan", cap, PP["korona_plume"], height=0.145, spread=1.18, tilt_back=0.18)
        out.append(_c(h_id, "Playa Truce-Ring & Tall Korona-Plume Clan Elder Headdress", "head", [cap, fan], ch=True))
        rb = _tag_pbr(torso_tube(f"{t_id}_rb", core.TOP - 0.004, core.KNEE - 0.055, 0.025, PP["rarrk_crimson"], n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.11, group_below=core.CROTCH + 0.02), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["korona_plume"], high=0.028)
        slv = lib.tapered_sleeves(t_id, PP["rarrk_crimson"], "wrist")
        lib.pre_expand_trunk_for_sleeves(rb, slv)
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.125, PP["korona_plume"], [rb], drop=0.100)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.040, core.WAIST + 0.032, PP["seed_bead"], [rb])
        pec = _pectoral_disc(t_id, [rb, shw], core.CHEST + 0.035, 0.046, PP["abalone_pect"], {"nacre_shell": True})
        t_ent = _c(t_id, "Crimson-Ochre, Abalone-Pectoral & Rarrk Truce-Ring State Robe", "torso", [rb, col, slv, shw, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Polished Celadonite, Abalone & Dentalium Clan-Elder Cuffs", "gloves", _tag_pbr(_vambraces(g_id, PP["abalone_pect"], 0.50, 0.93, over_sleeve=True), nacre_shell=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["rarrk_crimson"], PP["pitch_tus"], PP["rarrk_crimson"], paint_cuff=PP["winter_fur"], boot_top=0.41)
        out.append(_c(l_id, "Crimson-Ochre & Rarrk Bark-Cloth Elder Leggings", "legs", _tag_pbr(tr_l, matte_pigment=True), lg=True))
        out.append(_c(f_id, "Winter-Pronghorn Fur & Rarrk Clan-Elder Boots", "feet", bt_f))
        out.append(_c(b_id, "Polychrome Rarrk & Iridescent Korona-Plume State Mantle", "back", lib.dorsal_cloth_cape(b_id, t_ent, PP["korona_plume"])))

    elif tid == "pc_raven_reiver":
        cap = _open_brow_cap(f"{h_id}_cap", PP["kayapo_war"])
        cr = crest(f"{h_id}_cr", 0.105, PP["korona_plume"], rows=5, cols=16, a0=-0.55, a1=1.45, thick=0.012, host_part=cap)
        out.append(_c(h_id, "Charcoal-Soot & Korona-Plume Cliff-Reiver War-Helm", "head", [cap, cr], ch=True))
        tr = _tag_pbr(torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.025, PP["kayapo_war"], n=44, rows=15), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["korona_plume"], high=0.026)
        slv = lib.tapered_sleeves(t_id, PP["rarrk_bark"], "wrist")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        pld = _push_pauldron_out(pauldron(f"{t_id}_pld_L", L, PP["hand_dreaming"]), L, 0.012)
        sash = lib.proud_sash_baldric(f"{t_id}_sash", PP["seed_bead"], [tr], width=0.064)
        blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.030, PP["pitch_tus"], [tr, sash]), pinyon_pitch=True)
        pec = _pectoral_disc(t_id, [tr, sash], core.CHEST + 0.034, 0.043, PP["obsidian_hide"], {"obsidian": True})
        t_ent = _c(t_id, "Stencilled-Hand, Pitch-Belt & Obsidian Cliff-Reiver Cuirass", "torso", [tr, col, slv, pld, sash, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Charcoal & Celadonite Rarrk Raider Bark Vambraces", "gloves", _vambraces(g_id, PP["kayapo_war"], 0.45, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["kayapo_war"], PP["pitch_tus"], PP["kayapo_war"], paint_cuff=PP["winter_fur"], boot_top=0.41)
        out.append(_c(l_id, "Pinyon-Soot Charcoal & Kayapo-Dot Raider Leggings", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Lashed Dark Pronghorn & Fur Cliff-Reiver Warboots", "feet", bt_f))
        out.append(_c(b_id, "Stencilled-Hand Bark Shield & Woomera-Dart Raider Rig", "back",
                      lib.build_quiver_or_case_back(b_id, t_ent, PP["kayapo_war"], PP["hand_dreaming"], PP["pitch_tus"], fletch_paint=PP["korona_plume"], n_projectiles=5)))

    elif tid == "hero_tlaaw_warchief":
        cap = _open_brow_cap(f"{h_id}_cap", PP["hand_dreaming"])
        f1 = _feather_arc_fan(f"{h_id}_f1", cap, PP["korona_plume"], height=0.115, spread=1.02, tilt_back=0.08, f_plane=0.76)
        f2 = _feather_arc_fan(f"{h_id}_f2", cap, PP["wandjina_halo"], height=0.155, spread=1.22, tilt_back=0.24, f_plane=0.68)
        out.append(_c(h_id, "Grand Double-Arc Korona Scarlet-and-Teal Feather War-Crown", "head", [cap, f1, f2], ch=True))
        tr = _tag_pbr(torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.025, PP["rarrk_crimson"], n=44, rows=15), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["korona_plume"], high=0.028)
        slv = lib.tapered_sleeves(t_id, PP["kayapo_war"], "wrist")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        pld = [_push_pauldron_out(pauldron(f"{t_id}_pld_{s[0]}", s, PP["korona_plume"]), s, 0.013) for s in (L, R)]
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.125, PP["korona_plume"], [tr], drop=0.095)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.032, PP["seed_bead"], [tr])
        pec = _pectoral_disc(t_id, [tr, shw], core.CHEST + 0.035, 0.046, PP["abalone_pect"], {"nacre_shell": True})
        t_ent = _c(t_id, "High Warra-Chief X-Ray Spirit, Abalone & Dreaming-Ring Panoply", "torso", [tr, col, slv, pld, shw, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Masterwork Pukamani Painted Bark & Dentalium War-Vambraces", "gloves", _vambraces(g_id, PP["rarrk_crimson"], 0.44, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["rarrk_crimson"], PP["pitch_tus"], PP["rarrk_crimson"], paint_cuff=PP["winter_fur"], boot_top=0.43)
        out.append(_c(l_id, "Royal Crimson-Ochre & Kayapo-Dot High-Chief Leggings", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Fur-Cuffed & Rarrk-Banded High Warra-Chief Warboots", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["rarrk_crimson"])
        shd = blob(f"{b_id}_shd", oc + BACK_DIR * 0.022, (0.25, 0.040, 0.34), PP["hand_dreaming"], n=18, rows=14, out=BACK_DIR, rigid_joint="Spine2")
        plm = lib.capped_tube(f"{b_id}_plm", [oc + up * 0.12 + BACK_DIR * 0.036, oc + up * 0.25 + BACK_DIR * 0.044], 0.038, 0.015, PP["korona_plume"], n=12, rigid_joint="Spine2")
        out.append(_c(b_id, "Grand Pukamani & Stencilled-Hand Feathered War-Shield", "back", _mark_dorsal_parts([pad_pts, shd, plm])))

    elif tid == "hero_orchil_totemsinger":
        cap = _open_brow_cap(f"{h_id}_cap", PP["wandjina_halo"])
        fan = _feather_arc_fan(f"{h_id}_fan", cap, PP["wandjina_halo"], height=0.155, spread=1.28, tilt_back=0.10)
        out.append(_c(h_id, "Tall Wandjina Rayed Ochre-and-Pipeclay Halo Crown", "head", [cap, fan], ch=True))
        rb = _tag_pbr(torso_tube(f"{t_id}_rb", core.TOP - 0.004, core.KNEE - 0.055, 0.025, PP["wandjina_halo"], n=44, rows=22, hang_from=core.WAIST - 0.020, flare=0.12, group_below=core.CROTCH + 0.02), matte_pigment=True)
        col = stand_collar(f"{t_id}_col", PP["korona_plume"], high=0.028)
        slv = lib.tapered_sleeves(t_id, PP["rarrk_crimson"], "wrist")
        lib.pre_expand_trunk_for_sleeves(rb, slv)
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.125, PP["korona_plume"], [rb], drop=0.102)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.040, core.WAIST + 0.032, PP["seed_bead"], [rb])
        pec = _pectoral_disc(t_id, [rb, shw], core.CHEST + 0.035, 0.046, PP["abalone_pect"], {"nacre_shell": True})
        t_ent = _c(t_id, "Polychrome Rarrk, Abalone & Wandjina Ceremonial Vestment", "torso", [rb, col, slv, shw, blt, pec])
        out.append(t_ent)
        out.append(_c(g_id, "Sacred Canyon-Seed & Pipeclay Dreaming-Seer Rattle Cuffs", "gloves", _vambraces(g_id, PP["seed_bead"], 0.48, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, PP["wandjina_halo"], PP["pitch_tus"], PP["rarrk_crimson"], boot_top=0.39)
        out.append(_c(l_id, "Polychrome Rarrk & Pipeclay High-Seer Leggings", "legs", _tag_pbr(tr_l, matte_pigment=True), lg=True))
        out.append(_c(f_id, "Pipeclay, Celadonite & Red-Ochre Stone-Circle Moccasins", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, PP["wandjina_halo"])
        log_p = lib.capped_tube(f"{b_id}_log", [oc - up * 0.15, oc + BACK_DIR * 0.036, oc + up * 0.24 + BACK_DIR * 0.038], 0.050, 0.044, PP["hand_dreaming"], n=18, rigid_joint="Spine2")
        plm = lib.capped_tube(f"{b_id}_plm", [oc + up * 0.20 + BACK_DIR * 0.037, oc + up * 0.32 + BACK_DIR * 0.045], 0.040, 0.015, PP["korona_plume"], n=12, rigid_joint="Spine2")
        out.append(_c(b_id, "Polychrome Lorrkon Hollow Spirit-Log Reliquary Pack", "back", _mark_dorsal_parts([pad_pts, log_p, plm])))

    else:
        # 15. `npc_pm4_broken_stair_ambusher` — Clan IV Highway Warleader (obsidian-studded hide mantle, Wandjina feather war-crest!)
        cap = _tag_pbr(_open_brow_cap(f"{h_id}_cap", PP["obsidian_hide"]), obsidian=True)
        f1 = _feather_arc_fan(f"{h_id}_f1", cap, PP["wandjina_halo"], height=0.145, spread=1.22, tilt_back=0.14, f_plane=0.73)
        f2 = _feather_arc_fan(f"{h_id}_f2", cap, PP["korona_plume"], height=0.115, spread=0.98, tilt_back=0.06, f_plane=0.78)
        out.append(_c(h_id, "Clan IV Obsidian-Studded Casque & Wandjina Feather War-Crest", "head", [cap, f1, f2], ch=True))
        if not is_f:
            shw = _tag_pbr(lib.proud_collar_shawl(f"{t_id}_shw", 0.125, PP["obsidian_hide"], None, drop=0.100), obsidian=True)
            pld = [_tag_pbr(_push_pauldron_out(pauldron(f"{t_id}_pld_{s[0]}", s, PP["obsidian_hide"]), s, 0.013), obsidian=True) for s in (L, R)]
            s1 = lib.proud_sash_baldric(f"{t_id}_s1", PP["seed_bead"], [shw], width=0.068)
            blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.032, PP["pitch_tus"], [s1]), pinyon_pitch=True)
            pec = _pectoral_disc(t_id, [shw, s1], core.CHEST + 0.032, 0.046, PP["abalone_pect"], {"nacre_shell": True})
            t_ent = _c(t_id, "Clan IV Obsidian-Studded Hide Mantle & Abalone Warleader Harness", "torso", [shw, pld, s1, blt, pec], ot=True)
        else:
            tr = _tag_pbr(torso_tube(f"{t_id}_bod", core.TOP - 0.004, core.WAIST - 0.058, 0.025, PP["obsidian_hide"], n=44, rows=14), obsidian=True)
            col = stand_collar(f"{t_id}_col", PP["wandjina_halo"], high=0.026)
            slv = lib.tapered_sleeves(t_id, PP["rarrk_crimson"], 0.42)
            lib.pre_expand_trunk_for_sleeves(tr, slv)
            shw = _tag_pbr(lib.proud_collar_shawl(f"{t_id}_shw", 0.125, PP["obsidian_hide"], [tr], drop=0.098), obsidian=True)
            pld = [_tag_pbr(_push_pauldron_out(pauldron(f"{t_id}_pld_{s[0]}", s, PP["obsidian_hide"]), s, 0.013), obsidian=True) for s in (L, R)]
            blt = _tag_pbr(lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.032, PP["pitch_tus"], [tr]), pinyon_pitch=True)
            pec = _pectoral_disc(t_id, [tr, shw], core.CHEST + 0.034, 0.046, PP["abalone_pect"], {"nacre_shell": True})
            t_ent = _c(t_id, "Clan IV Obsidian-Studded Hide Mantle & Abalone Warleader Cuirass", "torso", [tr, col, slv, shw, pld, blt, pec], ot=False)
        out.append(t_ent)
        out.append(_c(g_id, "Obsidian-Flake & Glossy Pinyon-Pitch Highway Vambraces", "gloves", _tag_pbr(_vambraces(g_id, PP["obsidian_hide"], 0.44, 0.93), obsidian=True)))
        out.append(_c(l_id, "Twined Dogbane, Obsidian-Stud & Rarrk Highway War-Kilt", "legs", _wrap_kilt(l_id, PP["rarrk_crimson"], flare=0.082), lg=False))
        out.append(_c(f_id, "Pitch-Sealed Pronghorn & Winter-Fur Broken-Stair Warboots", "feet", _safe_boots(f_id, PP["pitch_tus"], PP["obsidian_hide"], top=0.42, cuff_p=PP["winter_fur"])))
        out.append(_c(b_id, "Clan IV Obsidian-Studded Hide & Korona-Plume Ambush Mantle", "back", lib.dorsal_cloth_cape(b_id, t_ent, PP["korona_plume"])))

    return out


# ===========================================================================================================
# 6. BEAST RIDERS (`beast_riders`) — `+4` TRIBAL TIERS & `3` NAMED FACTION RULERS (`brn_{m,f}_*`)
# ===========================================================================================================

BRN_PATCH_SPECS: List[Tuple[str, float, str, Optional[str], Optional[str], Dict[str, str]]] = [
    ("spider_silk_weaver", 0.06, "Arachne-Loft Gossamer & Golden-Cable Spider-Silk Weaver", None,
     None, {"R": "br_spider_silk_drop_reel"}),
    ("nightwing_cave_scout", 0.05, "Deep-Karst Nightwing Bat-Membrane Glide-Scout", None,
     "skin_brn_threeclaw_woad_slash", {"L": "br_stilt_lily_wet_torch"}),
    ("hardshell_heavy_breaker", 0.05, "Hardshell Clan Glyptodont-Osteoderm Carapace Heavy Breaker", None,
     "skin_brn_threeclaw_woad_slash", {"R": "br_landcrab_chitin_halberd", "L": "br_tricorn_carapace_shield"}),
    ("ridertown_canoe_raider", 0.06, "Ridertown Prism-Resin & Gar-Scale River-Canoe Raider", None,
     "skin_brn_threeclaw_woad_slash", {"R": "br_quetzal_throwing_javelins", "L": "br_tricorn_carapace_shield"}),
    ("npc_high_chief_mav_heir", 0.00, "High Chief of Mav's Refuge (Quetzal Paramount)", "important_npc",
     "skin_brn_threeclaw_woad_slash", {"R": "br_wingclaw_sky_lance"}),
    ("npc_pinnacle_wingclaw_marshal", 0.00, "Wingclaw Sky-Marshal of Pinnacle Rock", "important_npc",
     None, {"R": "br_quetzal_throwing_javelins", "L": "br_tricorn_carapace_shield"}),
    ("npc_girder_scrap_warden", 0.00, "Frame-Boss Scrap-Warden of Girder Tower", "important_npc",
     "skin_brn_threeclaw_woad_slash", {"R": "br_landcrab_chitin_halberd"}),
]

BRN_SLOT_STEMS: Dict[str, Tuple[str, str, str, str, str, str]] = {
    "spider_silk_weaver": ("spider_weaver_circlet", "spider_weaver_apron_tunic", "spider_spinneret_bracers", "spider_gossamer_trousers", "spider_bough_moccasins", "spider_golden_spools"),
    "nightwing_cave_scout": ("nightwing_echo_cowl", "nightwing_bat_jerkin", "nightwing_claw_gloves", "nightwing_karst_leggings", "nightwing_grip_boots", "nightwing_glide_cloak"),
    "hardshell_heavy_breaker": ("hardshell_osteoderm_casque", "hardshell_osteoderm_cuirass", "hardshell_carapace_gauntlets", "hardshell_osteoderm_tassets", "hardshell_stomper_greaves", "hardshell_shell_buckler_pack"),
    "ridertown_canoe_raider": ("canoe_raider_gar_cap", "canoe_prism_resin_jerkin", "canoe_gar_scale_bracers", "canoe_river_leggings", "canoe_wading_boots", "canoe_harpoon_creel"),
    "npc_high_chief_mav_heir": ("mav_heir_sky_crown", "mav_heir_quetzal_panoply", "mav_heir_talon_vambraces", "mav_heir_royal_breeches", "mav_heir_upturned_boots", "mav_heir_quetzal_mantle"),
    "npc_pinnacle_wingclaw_marshal": ("wingclaw_marshal_crest_helm", "wingclaw_laminar_cuirass", "wingclaw_tether_gauntlets", "wingclaw_flight_chaps", "wingclaw_roost_boots", "wingclaw_flight_rig"),
    "npc_girder_scrap_warden": ("girder_warden_tricorn_helm", "girder_steel_plate_harness", "girder_riveted_gauntlets", "girder_steel_tasset_chaps", "girder_cleated_warboots", "girder_winch_strut_pack"),
}


def build_single_beast_rider_tier(tid: str, sex: str) -> List[Dict[str, Any]]:
    """Build all 6 slots (`head`, `torso`, `gloves`, `legs`, `feet`, `back`) for one `beast_riders` tier & sex."""
    up = np.array([0.0, 0.0, 1.0], dtype=np.float64)
    left = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    h_id, t_id, g_id, l_id, f_id, b_id = [f"brn_{sex}_{st}" for st in BRN_SLOT_STEMS[tid]]
    out: List[Dict[str, Any]] = []

    def _c(gid: str, lbl: str, sl: str, pts: Any, ch: bool = False, cf: bool = False, lg: bool = False, ot: bool = False) -> Dict[str, Any]:
        return _compile_c3_piece(gid, lbl, sl, pts, "beast_riders", covers_hair=ch, covers_face=cf, legged=lg, open_torso=ot)

    p_gossamer = P("brn_spider_silk", 0.04, [
        B("bottom", 0.0, 0.09, "brn_golden_gossamer", "brn_golden_cable", "brn_spider_silk", 0.11),
        B("top", 0.0, 0.04, "solid", "brn_golden_cable"),
    ], [PN(0.0, 1.0, "brn_golden_gossamer", "brn_golden_cable", "brn_spider_silk", 0.20)], fabric="cloth.silk.golden_cable")

    p_chitin_dark = P("brn_spinneret_dark", 0.04, [
        B("top", 0.0, 0.04, "solid", "brn_golden_cable"),
    ], [PN(0.0, 1.0, "brn_bone_inlay", "brn_golden_cable", "brn_spinneret_dark", 0.18)], fabric="leather.chitin.carapace")

    p_bat_wing = P("brn_bat_membrane", 0.05, [
        B("bottom", 0.0, 0.08, "brn_claw_tap", "brn_claw_jade", "brn_bat_slate", 0.10),
    ], [PN(0.0, 1.0, "brn_cloth_4", "brn_bat_slate", "brn_bat_membrane", 0.18)], fabric="hide.sealslick.oiled")

    p_osteoderm = P("brn_osteoderm_tan", 0.05, [
        B("bottom", 0.0, 0.07, "brn_totem", "brn_claw_jade", "brn_osteoderm_dark", 0.09),
    ], [PN(0.0, 1.0, "brn_glyptodont_rosette", "brn_osteoderm_tan", "brn_osteoderm_dark", 0.22)], fabric="armor.osteoderm.scute")

    p_prism_resin = P("brn_river_hide", 0.05, [
        B("bottom", 0.0, 0.08, "brn_gar_croc_scales", "brn_gar_scale", "brn_spinneret_dark", 0.10),
        B("top", 0.0, 0.04, "solid", "brn_prism_resin"),
    ], [PN(0.0, 1.0, "brn_cloth_2", "brn_prism_resin", "brn_river_hide", 0.20)], fabric="cloth.kelp.oilskin")

    p_gar_belt = P("brn_gar_scale", 0.04, [
        B("top", 0.0, 0.04, "solid", "brn_echo_ivory"),
    ], [PN(0.0, 1.0, "brn_gar_croc_scales", "brn_gar_scale", "brn_spinneret_dark", 0.22)], fabric="leather.reptile.scute")

    p_quetzal_royal = P("brn_quetzal_emerald", 0.04, [
        B("bottom", 0.0, 0.09, "brn_pazyryk", "brn_pazyryk_gold", "brn_pazyryk_crimson", 0.11),
        B("top", 0.0, 0.05, "solid", "brn_pazyryk_gold"),
    ], [PN(0.0, 1.0, "brn_quetzal_lam", "brn_quetzal_azure", "brn_quetzal_emerald", 0.22)], fabric="plumage.contour.corvid")

    p_archaeo_lam = P("brn_archaeo_amber", 0.04, [
        B("bottom", 0.0, 0.08, "brn_quillwork", "brn_quill_turq", "brn_archaeo_plum", 0.10),
    ], [PN(0.0, 1.0, "brn_quetzal_lam", "brn_archaeo_amber", "brn_archaeo_plum", 0.22)], fabric="armor.lamellar.chitin")

    p_girder_steel = P("brn_girder_steel", 0.04, [
        B("bottom", 0.0, 0.08, "brn_girder_rivet_plate", "brn_girder_redlead", "brn_girder_dark", 0.10),
    ], [PN(0.0, 1.0, "brn_girder_rivet_plate", "brn_girder_steel", "brn_girder_dark", 0.22)], fabric="metal.steel.hammered")

    p_tricorn_horn = P("brn_tricorn_horn", 0.05, [
        B("top", 0.0, 0.05, "solid", "brn_echo_ivory"),
    ], [PN(0.0, 1.0, "brn_bone_inlay", "brn_echo_ivory", "brn_tricorn_horn", 0.18)], fabric="armor.lamellar.horn")

    if tid == "spider_silk_weaver":
        hb = head_rings(f"{h_id}_r", 0.67, 0.74, 0.005, p_gossamer, n=38, rows=5)
        out.append(_c(h_id, "Golden-Cable & Spinneret-Comb Weaver Circlet", "head", [hb], ch=False))
        tr = torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.KNEE + 0.08, 0.024, p_gossamer, n=44, rows=18, hang_from=core.WAIST - 0.025, flare=0.065, group_below=core.CROTCH + 0.02)
        col = stand_collar(f"{t_id}_col", p_chitin_dark, high=0.026)
        slv = lib.tapered_sleeves(t_id, p_gossamer, "elbow")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.118, p_chitin_dark, [tr], drop=0.088)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.028, p_chitin_dark, [tr])
        t_ent = _c(t_id, "Gossamer Golden-Cable Weaver Apron-Tunic & Chitin Yoke", "torso", [tr, col, slv, shw, blt])
        out.append(t_ent)
        out.append(_c(g_id, "Carved Spinneret-Chitin Silk-Reeling Bracers", "gloves", _vambraces(g_id, p_chitin_dark, 0.46, 0.93)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, p_gossamer, p_chitin_dark, P("brn_buckskin", 0.06, fabric="leather.buckskin"), boot_top=0.38)
        out.append(_c(l_id, "Shimmering Wild-Gossamer Canopy Weaver Trousers", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Soft-Soled Highbough Silk-Rigger Moccasins", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, p_chitin_dark)
        sp1 = lib.capped_tube(f"{b_id}_sp1", [oc - left * 0.055 - up * 0.10, oc - left * 0.055 + up * 0.12 + BACK_DIR * 0.032], 0.040, 0.040, p_gossamer, n=14, rigid_joint="Spine2")
        sp2 = lib.capped_tube(f"{b_id}_sp2", [oc + left * 0.055 - up * 0.10, oc + left * 0.055 + up * 0.12 + BACK_DIR * 0.032], 0.040, 0.040, p_gossamer, n=14, rigid_joint="Spine2")
        out.append(_c(b_id, "Twin Golden-Cable Spider-Silk Bobbin Frame", "back", _mark_dorsal_parts([pad_pts, sp1, sp2])))

    elif tid == "nightwing_cave_scout":
        cap = _open_brow_cap(f"{h_id}_cap", p_bat_wing)
        a_h, b_h, up_h, bk_h, left_h = head_frame()
        ears = []
        for sgn, tg in ((-1.0, "R"), (1.0, "L")):
            pe, _ = lib.anchor_on_part(cap, a_h + (b_h - a_h) * 0.88 + left_h * (sgn * 0.072) - bk_h * 0.008, sink=0.003)
            ears.append(lib.capped_tube(f"{h_id}_ear_{tg}", [pe, pe + up_h * 0.078 + left_h * (sgn * 0.028) + bk_h * 0.015], 0.022, 0.004, p_bat_wing, n=10, rigid_joint="Head"))
        out.append(_c(h_id, "Nightwing Acoustic-Pinna Leather Cave-Scout Cowl", "head", [cap, ears], ch=True))
        tr = torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.024, p_bat_wing, n=42, rows=14)
        col = stand_collar(f"{t_id}_col", p_tricorn_horn, high=0.026)
        slv = lib.tapered_sleeves(t_id, p_bat_wing, "wrist")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        sash = lib.proud_sash_baldric(f"{t_id}_sash", p_tricorn_horn, [tr], width=0.062)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.028, p_chitin_dark, [tr, sash])
        # Sculpted bone echolocation horn slung at right hip/ribs on torso!
        c_horn = np.array([-0.135, -0.085, core.WAIST + 0.025], dtype=np.float64)
        echo_h = lib.capped_tube(f"{t_id}_echo_horn", [c_horn, c_horn + np.array([-0.020, 0.045, -0.055]), c_horn + np.array([-0.010, 0.105, -0.095])], 0.014, 0.032, p_tricorn_horn, n=12, rigid_joint="Hips")
        echo_h.role = "band"
        echo_h.no_conform = True
        t_ent = _c(t_id, "Dark Nightwing-Hide Jerkin & Bone Echolocation Signal-Horn", "torso", [tr, col, slv, sash, blt, echo_h])
        out.append(t_ent)
        out.append(_c(g_id, "Wing-Hook Chitin & Bat-Leather Climbing Bracers", "gloves", _vambraces(g_id, p_chitin_dark, 0.45, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, p_bat_wing, p_chitin_dark, p_bat_wing, boot_top=0.40)
        out.append(_c(l_id, "Oiled Nightwing-Leather Karst Scout Leggings", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Clawed Karst-Grip Nightwing Scout Boots", "feet", bt_f))
        out.append(_c(b_id, "Scalloped Dark Bat-Membrane Canopy Glide-Cloak", "back", lib.dorsal_cloth_cape(b_id, t_ent, p_bat_wing, z_hem=core.KNEE + 0.02)))

    elif tid == "hardshell_heavy_breaker":
        # `plate_forge` sculpted glyptodont-osteoderm heavy carapace cuirass, forged skull casque & pauldrons!
        bowl = _skull_bowl_preserve_fabric(f"{h_id}_bowl", p_osteoderm, f_brow=0.635, f_low=-0.09, medial_comb=0.008)
        out.append(_c(h_id, "Sculpted Glyptodont-Osteoderm Domed Breaker Casque", "head", [bowl], ch=True))
        cuir = _sculpted_cuirass(t_id, p_osteoderm)
        col = stand_collar(f"{t_id}_col", p_tricorn_horn, high=0.028)
        slv = lib.tapered_sleeves(t_id, P("brn_smoked_hide", 0.06, fabric="leather.cuir_bouilli"), "wrist")
        lib.pre_expand_trunk_for_sleeves(cuir, slv)
        pld = [_solidify_preserve_fabric(f"{t_id}_pld_{s[0]}", _push_pauldron_out(pauldron(f"{t_id}_raw_{s[0]}", s, p_osteoderm), s, 0.014).P, p_osteoderm, thick=0.0048, rim_lip=0.0020, side=s[0]) for s in (L, R)]
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.044, core.WAIST + 0.028, p_tricorn_horn, [cuir])
        t_ent = _c(t_id, "Forged Glyptodont-Osteoderm Heavy Carapace Cuirass & Pauldrons", "torso", [cuir, col, slv, pld, blt])
        out.append(t_ent)
        out.append(_c(g_id, "Thick Osteoderm-Scute Heavy Breaker Vambraces", "gloves", _vambraces(g_id, p_osteoderm, 0.42, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, P("brn_smoked_hide", 0.06, fabric="leather.cuir_bouilli"), p_tricorn_horn, p_osteoderm, boot_top=0.43)
        tassets = pf.forged_tassets(f"{l_id}_tas", p_osteoderm, lames=4)
        for tp in _flat([tassets]):
            tp.paint = dict(p_osteoderm)
        out.append(_c(l_id, "Glyptodont-Osteoderm Tassets & Smoked-Hide Breeches", "legs", [tr_l, tassets], lg=True))
        out.append(_c(f_id, "Banded Glyptodont-Scute Heavy Stomper Greave-Boots", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, p_osteoderm, w_pad=0.19, h_pad=0.22)
        dome = blob(f"{b_id}_dome", oc + BACK_DIR * 0.026, (0.24, 0.065, 0.30), p_osteoderm, n=20, rows=15, out=BACK_DIR, rigid_joint="Spine2")
        out.append(_c(b_id, "Dorsal Glyptodont Rosette-Carapace Tortoise Buckler", "back", _mark_dorsal_parts([pad_pts, dome])))

    elif tid == "ridertown_canoe_raider":
        cap = _open_brow_cap(f"{h_id}_cap", p_gar_belt)
        cr = crest(f"{h_id}_cr", 0.068, p_prism_resin, rows=4, cols=14, a0=-0.50, a1=1.25, thick=0.010, host_part=cap)
        out.append(_c(h_id, "Crocodile-Scute & Gar-Fin Ridertown River-Cap", "head", [cap, cr], ch=True))
        tr = torso_tube(f"{t_id}_tr", core.TOP - 0.004, core.WAIST - 0.058, 0.024, p_prism_resin, n=42, rows=14)
        col = stand_collar(f"{t_id}_col", p_gar_belt, high=0.026)
        slv = lib.tapered_sleeves(t_id, p_prism_resin, "elbow")
        lib.pre_expand_trunk_for_sleeves(tr, slv)
        sash = lib.proud_sash_baldric(f"{t_id}_sash", p_gar_belt, [tr], width=0.066)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.048, core.WAIST + 0.032, p_gar_belt, [tr, sash])
        t_ent = _c(t_id, "Waterproofed Prism-Resin River-Hide Jerkin & Crocodile-Scale Belt", "torso", [tr, col, slv, sash, blt])
        out.append(t_ent)
        out.append(_c(g_id, "Enamelled Gar-Scale & Prism-Resin Paddle Bracers", "gloves", _vambraces(g_id, p_gar_belt, 0.50, 0.92)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, p_prism_resin, p_gar_belt, p_prism_resin, boot_top=0.41)
        out.append(_c(l_id, "Prism-Resin Caulking-Proofed River-Hide Leggings", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Crocodile-Scute & Oiled-Hide Canoe Wading Boots", "feet", bt_f))
        out.append(_c(b_id, "Waterproofed River-Hide Javelin & Fish-Gaff Quiver", "back",
                      lib.build_quiver_or_case_back(b_id, t_ent, p_prism_resin, p_gar_belt, p_tricorn_horn, fletch_paint=p_quetzal_royal, n_projectiles=3)))

    elif tid == "npc_high_chief_mav_heir":
        # RULER 1: `npc_high_chief_mav_heir` — *Mav's Refuge* Quetzal Paramount!
        cap = _open_brow_cap(f"{h_id}_cap", p_quetzal_royal)
        fan1 = _feather_arc_fan(f"{h_id}_fan1", cap, p_quetzal_royal, height=0.155, spread=1.22, tilt_back=0.16, f_plane=0.72)
        cr = crest(f"{h_id}_sky_crest", 0.115, P("brn_gilt_bronze", 0.03, fabric="metal.gold"), rows=5, cols=16, a0=-0.45, a1=1.35, thick=0.011, host_part=cap)
        out.append(_c(h_id, "Mav's Refuge Carved Sky-Crest Crown & Quetzal Plume Diadem", "head", [cap, fan1, cr], ch=True))
        deel = torso_tube(f"{t_id}_deel", core.TOP - 0.004, core.KNEE - 0.035, 0.025, p_quetzal_royal, n=44, rows=21, hang_from=core.WAIST - 0.022, flare=0.10, group_below=core.CROTCH + 0.02)
        col = stand_collar(f"{t_id}_col", P("brn_gilt_bronze", 0.03, fabric="metal.gold"), high=0.028)
        slv = lib.tapered_sleeves(t_id, p_quetzal_royal, "wrist")
        lib.pre_expand_trunk_for_sleeves(deel, slv)
        shw = lib.proud_collar_shawl(f"{t_id}_shw", 0.125, p_gossamer, [deel], drop=0.100)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.044, core.WAIST + 0.032, P("brn_gilt_bronze", 0.04, panels=[PN(0.0, 1.0, "brn_plaque", "brn_gilt_bronze", "brn_pazyryk_crimson", 0.22)], fabric="metal.gold"), [deel])
        t_ent = _c(t_id, "Quetzal Paramount Iridescent Plume & Golden-Silk Royal Deel", "torso", [deel, col, slv, shw, blt])
        out.append(t_ent)
        out.append(_c(g_id, "Gilt-Bronze Talon & Emerald-Chitin Royal Vambraces", "gloves", _vambraces(g_id, p_quetzal_royal, 0.44, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, P("brn_pazyryk_crimson", 0.05, panels=[PN(0.0, 1.0, "brn_pazyryk", "brn_pazyryk_gold", "brn_pazyryk_crimson", 0.20)], fabric="cloth.wool.fulled"),
                                                   P("brn_gilt_bronze", 0.03, fabric="metal.gold"), p_quetzal_royal, boot_top=0.42)
        out.append(_c(l_id, "Pazyryk Crimson & Golden-Thread Royal Riding Breeches", "legs", tr_l, lg=True))
        out.append(_c(f_id, "Gilt-Welted Emerald Quetzal-Leather Paramount Boots", "feet", bt_f))
        out.append(_c(b_id, "Iridescent Azure-and-Emerald Quetzal-Plume Royal Mantle", "back", lib.dorsal_cloth_cape(b_id, t_ent, p_quetzal_royal, z_hem=core.ANKLE + 0.14)))

    elif tid == "npc_pinnacle_wingclaw_marshal":
        # RULER 2: `npc_pinnacle_wingclaw_marshal` — *Pinnacle Rock* Marshal!
        bowl = _skull_bowl_preserve_fabric(f"{h_id}_bowl", p_archaeo_lam, f_brow=0.635, f_low=-0.09)
        cr = crest(f"{h_id}_cr", 0.118, p_quetzal_royal, rows=5, cols=17, a0=-0.60, a1=1.45, thick=0.012, host_part=bowl)
        out.append(_c(h_id, "Pinnacle Rock Wingclaw-Chitin & Plume Sky-Marshal Casque", "head", [bowl, cr], ch=True))
        cuir = _sculpted_cuirass(t_id, p_archaeo_lam)
        col = stand_collar(f"{t_id}_col", p_quetzal_royal, high=0.028)
        slv = lib.tapered_sleeves(t_id, P("brn_sandstone_red", 0.05, fabric="cloth.wool.fulled"), "wrist")
        lib.pre_expand_trunk_for_sleeves(cuir, slv)
        pld = [_solidify_preserve_fabric(f"{t_id}_pld_{s[0]}", _push_pauldron_out(pauldron(f"{t_id}_raw_{s[0]}", s, p_archaeo_lam), s, 0.013).P, p_archaeo_lam, thick=0.0044, rim_lip=0.0018, side=s[0]) for s in (L, R)]
        sash = lib.proud_sash_baldric(f"{t_id}_sash", p_gossamer, [cuir], width=0.064)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.044, core.WAIST + 0.030, p_tricorn_horn, [cuir, sash])
        t_ent = _c(t_id, "Laminar Archaeopteryx-Feather & Chitin Flight-Harness Cuirass", "torso", [cuir, col, slv, pld, sash, blt])
        out.append(t_ent)
        out.append(_c(g_id, "Saurian-Chitin & Golden-Cord Flight-Tether Gauntlets", "gloves", _vambraces(g_id, p_archaeo_lam, 0.43, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, P("brn_sandstone_red", 0.05, fabric="leather.buckskin"), p_tricorn_horn, p_archaeo_lam, boot_top=0.42)
        tassets = pf.forged_tassets(f"{l_id}_tas", p_archaeo_lam, lames=4)
        for tp in _flat([tassets]):
            tp.paint = dict(p_archaeo_lam)
        out.append(_c(l_id, "Laminar Chitin Flight-Tassets & Mesa-Red Riding Chaps", "legs", [tr_l, tassets], lg=True))
        out.append(_c(f_id, "Pinnacle Roost Talon-Buckled Sky-Marshal Riding Boots", "feet", bt_f))
        out.append(_c(b_id, "Dorsal Wingclaw Flight-Tether Ring & Sky-Javelin Quiver", "back",
                      lib.build_quiver_or_case_back(b_id, t_ent, p_archaeo_lam, p_tricorn_horn, p_gossamer, fletch_paint=p_quetzal_royal, n_projectiles=4)))

    else:
        # RULER 3: `npc_girder_scrap_warden` — *Girder* Frame-Boss (cold-hammered Ancient bridge-girder steel plate & tricorn-horn pauldron harness!)
        bowl = pf.forged_skull_bowl(f"{h_id}_bowl", p_girder_steel, f_brow=0.635, f_low=-0.09, medial_comb=0.006)
        a_h, b_h, up_h, bk_h, left_h = head_frame()
        # Sculpted brow & temple Tricorn horns riveted onto the girder-steel helm!
        horns_h = []
        for sgn, tg in ((-1.0, "R"), (1.0, "L")):
            ph, _ = lib.anchor_on_part(bowl, a_h + (b_h - a_h) * 0.78 + left_h * (sgn * 0.068) - bk_h * 0.045, sink=0.003)
            horns_h.append(lib.capped_tube(f"{h_id}_hrn_{tg}", [ph, ph + up_h * 0.055 + left_h * (sgn * 0.032) - bk_h * 0.045, ph + up_h * 0.115 + left_h * (sgn * 0.022) - bk_h * 0.075], 0.020, 0.004, p_tricorn_horn, n=10, rigid_joint="Head"))
        out.append(_c(h_id, "Cold-Hammered Girder-Steel & Tricorn-Horn Frame-Boss Casque", "head", [bowl, horns_h], ch=True))

        cuir = _sculpted_cuirass(t_id, p_girder_steel)
        col = stand_collar(f"{t_id}_col", p_tricorn_horn, high=0.028)
        slv = lib.tapered_sleeves(t_id, P("brn_smoked_hide", 0.06, fabric="leather.foundry.pigskin"), "wrist")
        lib.pre_expand_trunk_for_sleeves(cuir, slv)
        pld = [pf.solidify_plate_grid(f"{t_id}_pld_{s[0]}", _push_pauldron_out(pauldron(f"{t_id}_raw_{s[0]}", s, p_girder_steel), s, 0.014).P, p_girder_steel, thick=0.0048, rim_lip=0.0020, side=s[0]) for s in (L, R)]
        # Sculpted Tricorn horns jutting from both girder-steel pauldrons!
        sh_horns = []
        for s_idx, (s, sgn_x) in enumerate(((L, 1.0), (R, -1.0))):
            j_arm = J(s + "Arm")
            p_base = np.array([float(j_arm[0]) + sgn_x * 0.032, float(j_arm[1]) - 0.010, float(j_arm[2]) + 0.038], dtype=np.float64)
            sh_h = lib.capped_tube(f"{t_id}_tricorn_{s[0]}", [p_base, p_base + np.array([sgn_x * 0.058, -0.018, 0.048]), p_base + np.array([sgn_x * 0.088, -0.030, 0.105])], 0.022, 0.004, p_tricorn_horn, n=10, rigid_joint=s + "Arm")
            sh_h.no_conform = True
            sh_horns.append(sh_h)
        blt = lib.proud_waist_belt(f"{t_id}_blt", core.WAIST - 0.046, core.WAIST + 0.032, p_girder_steel, [cuir])
        t_ent = _c(t_id, "Cold-Hammered Bridge-Girder Steel Cuirass & Tricorn-Horn Pauldron Harness", "torso", [cuir, col, slv, pld, sh_horns, blt])
        out.append(t_ent)
        out.append(_c(g_id, "Cold-Riveted Girder-Steel & Rawhide Frame-Boss Gauntlets", "gloves", _vambraces(g_id, p_girder_steel, 0.42, 0.93, over_sleeve=True)))
        tr_l, bt_f = lib.tucked_trousers_and_boots(l_id, f_id, P("brn_smoked_hide", 0.06, fabric="leather.foundry.pigskin"), p_girder_steel, p_girder_steel, boot_top=0.43)
        tassets = pf.forged_tassets(f"{l_id}_tas", p_girder_steel, lames=4)
        out.append(_c(l_id, "Riveted Girder-Steel Tassets & Heavy Tower-Rigger Chaps", "legs", [tr_l, tassets], lg=True))
        out.append(_c(f_id, "Steel-Cleated Girder Frame-Boss Heavy Warboots", "feet", bt_f))
        pad_pts, oc = _two_surface_dorsal_pad(b_id, t_ent, p_girder_steel, w_pad=0.18, h_pad=0.22)
        beam = lib.capped_tube(f"{b_id}_beam", [oc - up * 0.14 + BACK_DIR * 0.026, oc + up * 0.18 + BACK_DIR * 0.032], 0.044, 0.040, p_girder_steel, n=14, rigid_joint="Spine2")
        coil = blob(f"{b_id}_coil", oc - up * 0.03 + BACK_DIR * 0.048, (0.16, 0.036, 0.16), P("brn_liana_bark", 0.06, fabric="straw.reed.plaited"), n=16, rows=10, out=BACK_DIR, rigid_joint="Spine2")
        out.append(_c(b_id, "Salvaged Bridge-Girder Shackle-Plate & Liana Winch Pack", "back", _mark_dorsal_parts([pad_pts, beam, coil])))

    return out


# ===========================================================================================================
# 7. `ProcessPoolExecutor(max_workers=6)` SHARD WORKERS & ISOLATED MANIFEST ASSEMBLER
# ===========================================================================================================

def _worker_run_shard(task: Dict[str, Any]) -> Dict[str, Any]:
    kind = task["kind"]
    with c3_motif_and_pbr_scope():
        if kind == "props_and_masks":
            props_res = build_all_16_c3_hand_props()
            masks_m = build_all_skin_detail_masks_for_body("mpfb_male")
            masks_f = build_all_skin_detail_masks_for_body("mpfb_female")
            return {"props": props_res, "male_items": masks_m, "female_items": masks_f}

        sex = task["sex"]
        body_id = "mpfb_male" if sex == "m" else "mpfb_female"
        set_body(body_id)
        items_out: List[Dict[str, Any]] = []
        if kind == "pmn":
            for tid in task["tids"]:
                items_out.extend(build_single_painted_men_tier(tid, sex))
        elif kind == "brn":
            for tid in task["tids"]:
                items_out.extend(build_single_beast_rider_tier(tid, sex))
        return {
            "male_items": items_out if sex == "m" else [],
            "female_items": items_out if sex == "f" else [],
            "props": [],
        }


def _build_painted_men_people_entry() -> Dict[str, Any]:
    base_peoples = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    pm_base = copy.deepcopy(next(p for p in base_peoples if p["id"] == "painted_men"))

    tiers_list: List[List[Any]] = []
    tier_labels: Dict[str, str] = {}
    tier_shares: Dict[str, float] = {}
    out_m: Dict[str, Dict[str, Any]] = {}
    out_f: Dict[str, Dict[str, Any]] = {}

    for tid, share, label, ctype, mask_id, hold_d in PMN_TIERS_ORDERED:
        tiers_list.append([tid, round(float(share), 6)])
        tier_labels[tid] = label
        tier_shares[tid] = round(float(share), 6)
        for sex_tag, target_out in (("m", out_m), ("f", out_f)):
            h_s, t_s, g_s, l_s, f_s, b_s = PMN_SLOT_STEMS[tid]
            rec: Dict[str, Any] = {
                "head": f"pmn_n_{sex_tag}_{h_s}",
                "torso": f"pmn_n_{sex_tag}_{t_s}",
                "gloves": f"pmn_n_{sex_tag}_{g_s}",
                "legs": f"pmn_n_{sex_tag}_{l_s}",
                "feet": f"pmn_n_{sex_tag}_{f_s}",
                "back": f"pmn_n_{sex_tag}_{b_s}",
                "mods": [mask_id],
            }
            if ctype:
                rec["type"] = ctype
            if hold_d:
                rec["hold"] = dict(hold_d)
            target_out[tid] = rec

    pos_sum = round(sum(w for _, w in tiers_list if w > 0.0), 6)
    assert abs(pos_sum - 1.0) < 1e-9, f"Painted Men positive shares sum to {pos_sum} != 1.000000"

    pm_base["tiers"] = tiers_list
    pm_base["tier_labels"] = tier_labels
    pm_base["tier_shares"] = tier_shares
    pm_base["outfits"] = {"male": out_m, "female": out_f}
    pm_base["godot_native"] = True
    return pm_base


def _build_beast_riders_tier_patches() -> List[Dict[str, Any]]:
    patches: List[Dict[str, Any]] = []
    for tid, share, label, ctype, mask_id, hold_d in BRN_PATCH_SPECS:
        tp: Dict[str, Any] = {
            "people_id": "beast_riders",
            "tier_id": tid,
            "label": label,
            "share": round(float(share), 6),
        }
        for sex_tag, sex_full in (("m", "male"), ("f", "female")):
            h_s, t_s, g_s, l_s, f_s, b_s = BRN_SLOT_STEMS[tid]
            rec: Dict[str, Any] = {
                "head": f"brn_{sex_tag}_{h_s}",
                "torso": f"brn_{sex_tag}_{t_s}",
                "gloves": f"brn_{sex_tag}_{g_s}",
                "legs": f"brn_{sex_tag}_{l_s}",
                "feet": f"brn_{sex_tag}_{f_s}",
                "back": f"brn_{sex_tag}_{b_s}",
                "hold": dict(hold_d),
            }
            if mask_id:
                rec["mods"] = [mask_id]
            if ctype:
                rec["type"] = ctype
            tp[sex_full] = rec
        patches.append(tp)
    return patches


def main() -> None:
    t0 = time.perf_counter()
    pmn_all_tids = [x[0] for x in PMN_TIERS_ORDERED]
    brn_all_tids = [x[0] for x in BRN_PATCH_SPECS]

    shards = [
        {"kind": "props_and_masks"},
        {"kind": "pmn", "sex": "m", "tids": pmn_all_tids[:8]},
        {"kind": "pmn", "sex": "m", "tids": pmn_all_tids[8:]},
        {"kind": "pmn", "sex": "f", "tids": pmn_all_tids[:8]},
        {"kind": "pmn", "sex": "f", "tids": pmn_all_tids[8:]},
        {"kind": "brn", "sex": "m", "tids": brn_all_tids},
        {"kind": "brn", "sex": "f", "tids": brn_all_tids},
    ]

    print(f"[Wave W9A C3] Compiling {len(pmn_all_tids)} Painted Men M/F tiers + {len(brn_all_tids)} Beast Riders M/F tiers + 4 UV Skin Masks + 16 1K PBR Props across 6 workers...")
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    props_list: List[Dict[str, Any]] = []

    with ProcessPoolExecutor(max_workers=6) as pool:
        for res in pool.map(_worker_run_shard, shards):
            props_list.extend(res["props"])
            male_items.extend(res["male_items"])
            female_items.extend(res["female_items"])

    pm_people = _build_painted_men_people_entry()
    br_patches = _build_beast_riders_tier_patches()
    elapsed = time.perf_counter() - t0

    out_manifest = gnat.write_culture_manifest(
        culture_id="painted_men",
        people_entry=pm_people,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="z_painted_beastriders_c3",
        tier_patches=br_patches,
    )
    print(f"[Wave W9A C3 DONE] Isolated manifest written -> {out_manifest} (ZERO shared overlay files touched!)")


if __name__ == "__main__":
    main()
