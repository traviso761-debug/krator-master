#!/usr/bin/env python3
"""Godot-Native Drum (`arcology_drum`), Torus (`arcology_torus`) & Umbrella `voth_arcologies` 1K PBR Wardrobe Suite.

Implements the complete cultural separation and 100% v2 1K PBR + `UV2` beveled quality pass across THREE people IDs:
  1. `arcology_drum` ("Drum Arcology (Vinvolk)" — 8 Regular M+F Tiers + 2 Named Heroes/PC = 10 Tiers, `drm_{m,f}_*`):
     Militarist frontier fortress-arcology (`13.5k` souls facing Scyvoi raids) with strong Vothic garrison influence:
     weathered drum-bronze (`#8a5c38`), soot-iron (`#34322e`), muted porphyry crimson (`#6e2832`), deep Imperial
     *Blïtrit* purple sashes/tabards/khilats (`#4d1968`), dripping ash-white Vothic diamonds (`#eae3d7`), redrawn
     33-letter Vothic calligraphy (`_vothic_script_svg.py:draw_vothic_line_pil` -> `"drïm"`, `"drïm . voth"`,
     `"tzun . drïm"`), radial-fin Drum totems (`81-swa-cultures.js` `SYMBOLS.vinvolk`), cut truck-tyre *ichcahuipilli*,
     hammered oil-drum *Scrap-Börk* helms, outside-in *Scrap-Ordinator* steel ancestor-visors, and brushed Ancient
     louver-alloy plates (`0%` insect chitin!).
  2. `arcology_torus` ("Torus Forest-Ring (Rinkvolk)" — 8 Regular M+F Tiers + 1 Named Hero = 9 Tiers, `trs_{m,f}_*`):
     Non-militarist breadbasket & 3-torus Forest-Ring arcology keeping its own distinct *Rinkvolk* culture (ZERO Ottoman
     kaftans, ZERO Scrap-Vothic oil-drum rust or tyre rubber, ZERO *Scrap-Börk*/*Scrap-Ordinator* armor): sunlit Ancient
     ceramic-white polymer (`#eeebe2`), terrace moss-olive (`#567448`), harvest amber-cider gold (`#e4b248`), ruby-vine
     burgundy (`#7a2638`), plaited river-reed straw (`#bfa062`), seasoned orchard ash-slats (`#8a6842`), and the
     canonical *Rinkvolk* **Forest-Ring + hanging fruitvine cluster** emblem (`81-swa-cultures.js` `SYMBOLS.rinkvolk`).
  3. `voth_arcologies` ("Drum & Torus · Twin Arcologies, Agropolitans & Crown Auxiliaries" — 16 Regular + 2 `0.0`-share
     = 18 Tiers, 100% v2 1K PBR with ZERO legacy `arc_*` items remaining):
     Re-points Drum (`region: "drum"`) & Torus (`region: "torus"`) tiers to `drm_*` / `trs_*`, preserves
     `npc_voth_assassin` (`share: 0.0`), and compiles 5 bespoke 6-slot M+F `van_{m,f}_*` tiers for Free Agropolitan
     ruin scrap-factors (`agropolitan_scrap_factor`), `Hetānini` Islander Crown Marines & Boarding Captains
     (`aux_islander_marine`, `aux_hetanini_boarding_captain`), `Sinsun` Scyvoi Frontier Outriders (`aux_scyvoi_outrider`),
     and `hero_exiled_king_of_hetanini`.

STRICT ISOLATION:
  - Emits ONLY `godot/tools/godot_native_garments/out/voth_arcologies_manifest.json` + `.glb`/`.gshapes.bin` in
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/{drm_*,trs_*,van_*}`.
  - Does NOT touch `core/charactermodels/*`, `comments.json`, `pieces/props/*`, or run `merge_native_overlay.py`.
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
import gc
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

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

from _vothic_script_svg import draw_vothic_line_pil  # noqa: E402
import compiler as gnat  # noqa: E402
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
)
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, collar_disc, band, cape  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crown_band, brim, conical_hat, tower_hat, crest, horn  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# Parallel V-wave prop IDs (built concurrently by the Voth Props subagent if not yet merged into props.json)
PARALLEL_VWAVE_PROP_HANDS: Dict[str, Tuple[str, ...]] = {
    "arc_drum_roasted_alecap_skewer": ("R",),
    "arc_vinvolk_cable_sheave_wrench": ("R", "L"),
    "arc_rinkvolk_grafting_billhook": ("R",),
    "arc_torus_cider_flask": ("R", "L"),
    "vth_king_hetanini_exile_mace": ("R",),
    "vth_assassin_curved_glaive": ("R",),
}

# ===========================================================================================================
# 1. CONTRASTING CULTURAL PALETTES & ON-DISK PATTERN BINDINGS (`81-swa-cultures.js` + `voth/*` + `islander/*`)
# ===========================================================================================================
ARCOLOGY_PALETTE_HEX: Dict[str, str] = {
    # --- DRUM (`arcology_drum` · Vinvolk + Strong Vothic Garrison Influence) ---
    "drm_bronze":        "#8a5c38",  # Weathered Drum radial-fin bronze (`81-swa-cultures.js` vinvolk)
    "drm_bronze_dark":   "#5c3d26",  # Dark patinated Sky-Gate bronze
    "drm_soot_iron":     "#34322e",  # Soot-darkened salvaged boiler & hatch iron (`81-swa-cultures.js` vinvolk)
    "drm_rail_steel":    "#7c8086",  # Ground arcology monorail & hatch steel (`msh_voth_drum_rail_sword`)
    "drm_louver_alloy":  "#b5bec6",  # Brushed Ancient arcology louver aluminum-titanium
    "drm_porphyry":      "#6e2832",  # Muted porphyry-crimson garrison & Cauldron arena cloth (`81-swa-cultures.js`)
    "drm_blitrit":       "#4d1968",  # Deep Imperial Blïtrit Vothic purple sashes/tabards/khilats
    "drm_plum_dark":     "#2b1038",  # Deep shadowed Vothic plum
    "drm_ash_white":     "#eae3d7",  # Dripping ash-white Vothic diamond blazon & redrawn Vothic ink
    "drm_tzun_gold":     "#d0a53c",  # Vothic Tzun solar gold & Ordinator brass (`81-swa-cultures.js` edge)
    "drm_citadel_brass": "#b68d3c",  # Hammered Ordinator bastion brass
    "drm_barrel_rust":   "#62422c",  # Hammered oil-drum stave rust-steel (`msh_voth_drum_barrel_shield`)
    "drm_oxblood_leather": "#482826",  # Dark oxblood rail-sword grip & heavy harness leather
    "drm_tyre_rubber":   "#19191d",  # Cut vulcanized truck-tyre & conveyor rubber *ichcahuipilli*
    "drm_salvage_canvas": "#585c54",  # Under-Drum reclaimed utility canvas
    "drm_alecap_ochre":  "#9c6b3b",  # L02-03 dark-vault *alecap* mycelium & spore-cured hide
    "drm_bone_paste":    "#d2bd96",  # Smooth architectural calcined ash-paste (0% insect chitin!)
    "drm_ord_emerald":   "#1c6b54",  # Ordinator citadel emerald-verdigris

    # --- TORUS (`arcology_torus` · Rinkvolk Breadbasket & Forest-Ring — ZERO Scrap/Vothic-Military!) ---
    "trs_ceramic_white": "#eeebe2",  # Sunlit Ancient ceramic-white polymer (`81-swa-cultures.js` rinkvolk)
    "trs_cream_silk":    "#e5decb",  # Sunlit Ring-Court cream linen & silk
    "trs_moss_olive":    "#567448",  # Terrace moss-olive & waxed orchard linen (`81-swa-cultures.js` rinkvolk)
    "trs_canopy_deep":   "#3e5234",  # Torus-2 sacred Ancient wild-forest canopy green
    "trs_cider_gold":    "#e4b248",  # Harvest amber-cider gold & sunlit Rinkvolk brass (`81-swa-cultures.js`)
    "trs_warm_brass":    "#c49438",  # Seasoned Torus terrace-vault & cooper brass
    "trs_ruby_vine":     "#7a2638",  # Ruby-vine burgundy scion aprons, press tunics & Court stoles
    "trs_berry_crimson": "#982e42",  # Wild-ring shrine berry & orchard-graft crimson
    "trs_reed_straw":    "#bfa062",  # Plaited *Tors Rivrh* river-reed & rush basketry
    "trs_ash_wood":      "#8a6842",  # Seasoned orchard ash-slat & coopered cider-stave wood
    "trs_buckskin":      "#a88256",  # Oiled orchardist buckskin leather
    "trs_prism_amber":   "#f4c95d",  # Torus-2 lantern-shrine prism glass

    # --- AGROPOLITANS & CROWN AUXILIARIES (`voth_arcologies` `van_*`) ---
    "van_agro_canvas":   "#d6cab2",  # Sun-bleached Agropolis semi-nomadic ruin-caravan canvas
    "van_agro_sand":     "#b8a484",  # Weathered dryland caravan duck-cloth
    "van_agro_copper":   "#9e5a38",  # Salvaged ruin-gauge copper
    "van_agro_verdigris": "#4c8072",  # Patinated verdigris copper scale-beam inlay
    "van_tapa_bark":     "#c4a678",  # Hetānini Sikau beaten bark-cloth tapa
    "van_ikat_indigo":   "#1c2f54",  # Hetānini Hinggi-ikat royal maritime indigo
    "van_ikat_madder":   "#8e2c24",  # Hetānini Hinggi-ikat rust-crimson
    "van_nacre_shell":   "#e8eee9",  # Iridescent pearl-shell kapkap inlay
    "van_scyvoi_ebon":   "#222022",  # Sinsun / Borunsa ebon rawhide lamellar
    "van_scyvoi_felt":   "#684b34",  # Steppe saddle-brown boiled tamga-felt
    "van_wolf_fur":      "#3d352e",  # Dark steppe wolf-fur malakhai trim
}

PATTERN_MAP: Dict[str, str] = {
    "pat_voth_blitrit":   "voth/blitrit-diamond-brocade",
    "pat_voth_damask":    "voth/damask-purple-gold",
    "pat_voth_ordinator": "voth/ordinator-emerald-frieze",
    "pat_voth_banner":    "voth/banner-ordinator",
    "pat_voth_filigree":  "voth/filigree-purple",
    "pat_anc_glyph":      "ancients/glyph-band",
    "pat_reed_basket":    "common/basket-coil",
    "pat_reed_lattice":   "reedlake/reed-lattice",
    "pat_alecap_velvet":  "zeijani/alecap-labyrinth-velvet",
    "pat_isl_ikat":       "islander/kautoa-hinggi-ikat",
    "pat_isl_tapa":       "islander/hukoa-tapa-bark",
    "pat_isl_kowhai":     "islander/kowhaiwhai",
    "pat_scy_lamellar":   "scyvoi/ebon-salvage-lamellar",
    "pat_scy_tamga":      "scyvoi/borunsa-tamga-felt",
    "pat_agro_bandolier": "bandits/desert-bandolier-mudcloth",
}

_PATTERN_LIN_CACHE: Dict[str, np.ndarray] = {}
_VOTHIC_BANNER_CACHE: Dict[Tuple[str, int, int, bool], np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 1024:
        with open(rp, "rb") as f:
            if f.read(32).startswith(b"version https://git-lfs"):
                return None
        return rp
    return None


def verify_all_patterns() -> None:
    for k, rel in PATTERN_MAP.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing on-disk pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_pattern(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _PATTERN_LIN_CACHE:
        rel = PATTERN_MAP[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _PATTERN_LIN_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _PATTERN_LIN_CACHE[key]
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


def _render_vothic_mask(text: str, w: int, h: int, unmirror_u: bool = True) -> np.ndarray:
    """Render redrawn 33-letter Vothic calligraphy (`draw_vothic_line_pil`) into `(H, W, 2)` `(ink_mask, gold_mask)`.
    When `unmirror_u=True`, flips horizontally (`[:, ::-1]`) to counter clockwise `u` wrap on `torso_tube`/`band`!"""
    H_t, W_t = max(int(h), 1), max(int(w), 1)
    ck = (text, W_t, H_t, bool(unmirror_u))
    if ck in _VOTHIC_BANNER_CACHE:
        return _VOTHIC_BANNER_CACHE[ck]
    W_use = max(W_t, 32)
    H_use = max(H_t, 24)
    im = Image.new("RGB", (W_use, H_use), (0, 0, 0))
    dr = ImageDraw.Draw(im)
    pad_x = max(4.0, W_use * 0.06)
    pad_y = max(2.0, H_use * 0.10)
    draw_vothic_line_pil(
        dr,
        None,
        text,
        (pad_x, pad_y, W_use - pad_x, H_use - pad_y),
        ink_rgb=(255, 0, 0),
        mark_rgb=(0, 255, 0),
    )
    arr = np.asarray(im, dtype=np.float32) / 255.0
    out = np.stack([arr[..., 0], arr[..., 1]], axis=-1)
    if unmirror_u:
        out = out[:, ::-1, :].copy()
    if W_t != W_use or H_t != H_use:
        yi = np.linspace(0, H_use - 1, H_t).astype(int)
        xi = np.linspace(0, W_use - 1, W_t).astype(int)
        out = out[np.ix_(yi, xi)]
    _VOTHIC_BANNER_CACHE[ck] = out
    return out


def _custom_arcology_motif(style: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """Custom Drum (`vinvolk` + Vothic script), Torus (`rinkvolk` ring-vine), and Crown Auxiliary motifs."""
    parts_st = style.split(":") if isinstance(style, str) else [""]
    base = parts_st[0]
    arg = parts_st[1] if len(parts_st) > 1 else ""
    H, W = max(int(h), 1), max(int(w), 1)
    yy, xx = np.mgrid[0:H, 0:W]
    u = (xx + 0.5) / W
    v = (yy + 0.5) / H

    if base == "drm_vothic_sash":
        # Deep Blïtrit brocade + ash-white diamond borders + redrawn 33-letter Vothic calligraphy!
        txt = arg.replace("_", " ") if arg else "drïm . voth"
        img = _sample_pattern("pat_voth_blitrit", W, H, fg, bg, aspect=aspect, blend=0.30)
        rail = (v < 0.10) | (v > 0.90)
        img[rail] = fg
        gu = ((u * max(2.0, round(3.0 * max(aspect, 0.5)))) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        diam = (np.abs(gu) + np.abs(gv) > 0.72) & (np.abs(gu) + np.abs(gv) < 0.86)
        img[diam] = C["drm_ash_white"]
        vmask = _render_vothic_mask(txt, W, H, unmirror_u=True)
        ink_m = vmask[..., 0:1]
        gld_m = vmask[..., 1:2]
        img = img * (1.0 - ink_m) + np.asarray(C["drm_ash_white"])[None, None, :] * ink_m
        img = img * (1.0 - gld_m) + np.asarray(C["drm_tzun_gold"])[None, None, :] * gld_m
        return np.clip(img, 0.0, 1.0)

    if base == "drm_scrap_diamond":
        # Dripping ash-white Vothic diamond blazon + splashed Blïtrit purple + Vothic "drïm" tally on soot/rust plate
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        cu = (u - 0.5) * 2.0
        cv = (v - 0.42) * 2.0
        blotch = np.hypot(cu * 0.92, cv * 0.96) < (0.70 + 0.07 * np.sin(u * 17.0 + v * 13.0))
        img[blotch] = 0.32 * img[blotch] + 0.68 * np.asarray(C["drm_blitrit"])
        d = np.abs(cu) * 1.05 + np.abs(cv)
        jit = 0.035 * np.sin(u * 29.0) * np.cos(v * 21.0)
        diam = ((d > 0.34 + jit) & (d < 0.58 + jit)) | (d < 0.12)
        drip1 = (np.abs(cu + 0.17) < 0.032) & (v > 0.56) & (v < 0.88)
        drip2 = (np.abs(cu - 0.05) < 0.028) & (v > 0.62) & (v < 0.94)
        drip3 = (np.abs(cu - 0.22) < 0.024) & (v > 0.54) & (v < 0.80)
        img[diam | drip1 | drip2 | drip3] = C["drm_ash_white"]
        if H >= 20 and W >= 28:
            sub_h = max(12, int(H * 0.34))
            y_s = min(H - sub_h, int(H * 0.62))
            vm = _render_vothic_mask(arg or "drïm", W, sub_h, unmirror_u=True)
            im_s = img[y_s:y_s + sub_h]
            im_s = im_s * (1.0 - vm[..., 0:1]) + np.asarray(C["drm_ash_white"])[None, None, :] * vm[..., 0:1]
            im_s = im_s * (1.0 - vm[..., 1:2]) + np.asarray(C["drm_tzun_gold"])[None, None, :] * vm[..., 1:2]
            img[y_s:y_s + sub_h] = im_s
        return np.clip(img, 0.0, 1.0)

    if base == "drm_vinvolk_totem":
        # Canonical `81-swa-cultures.js` `SYMBOLS.vinvolk`: Drum cylinder crowned by 5 vertical radial fins + sky-gate arch
        img = _sample_pattern("pat_voth_filigree", W, H, fg, bg, aspect=aspect, blend=0.45)
        cu = (u - 0.5) * 2.0
        cv = (v - 0.5) * 2.0
        cyl = (np.abs(cu) <= 0.46) & (cv >= -0.22) & (cv <= 0.58)
        fins = np.zeros((H, W), dtype=bool)
        for fx in (-0.38, -0.19, 0.0, 0.19, 0.38):
            fins |= (np.abs(cu - fx) <= 0.042) & (cv >= -0.56) & (cv <= 0.62)
        gate = np.hypot(cu, cv - 0.20) <= 0.17
        border = (v < 0.08) | (v > 0.92)
        img[cyl | fins | border] = fg
        img[gate] = C["drm_soot_iron"]
        return np.clip(img, 0.0, 1.0)

    if base == "trs_rinkvolk_ringvine":
        # Canonical `81-swa-cultures.js` `SYMBOLS.rinkvolk`: Elevated Forest-Ring torus + 4 hanging fruitvine clusters!
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        nx = max(1.0, round(1.8 * max(aspect, 0.55)))
        gu = ((u * nx) % 1.0 - 0.5) * 2.0
        gv = (v - 0.5) * 2.0
        r_tor = np.hypot(gu, gv + 0.16)
        ring = (r_tor >= 0.36) & (r_tor <= 0.56)
        vines = np.zeros((H, W), dtype=bool)
        berries = np.zeros((H, W), dtype=bool)
        for sx in (-0.50, -0.24, 0.24, 0.50):
            vines |= (np.abs(gu - sx) <= 0.038) & (gv >= 0.08) & (gv <= 0.62)
            berries |= np.hypot(gu - sx, gv - 0.66) <= 0.085
        hem = (v < 0.08) | (v > 0.92)
        img[ring | hem] = fg
        img[vines] = C["trs_moss_olive"]
        img[berries] = C["trs_ruby_vine"]
        return np.clip(img, 0.0, 1.0)

    if base == "trs_ash_ceramic_slats":
        # Non-militarist Rinkvolk granary guard: laminated white ceramic-polymer & seasoned ash-wood vertical slats
        img = np.empty((H, W, 3), dtype=np.float64)
        nx = max(6.0, round(12.0 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.5)))
        su = (u * nx) % 1.0
        sv = (v * ny) % 1.0
        idx_s = np.floor(u * nx).astype(int)
        is_cer = (idx_s % 2) == 0
        img[is_cer] = C["trs_ceramic_white"]
        img[~is_cer] = C["trs_ash_wood"]
        gap = (su < 0.09) | (su > 0.91) | (sv < 0.07)
        lace = (np.abs(sv - 0.22) < 0.045) | (np.abs(sv - 0.78) < 0.045)
        img[gap] = np.asarray(C["trs_ash_wood"]) * 0.52
        img[lace] = C["trs_cider_gold"]
        return np.clip(img, 0.0, 1.0)

    return None


@contextmanager
def arcology_motif_scope():
    verify_all_patterns()
    register_palette(ARCOLOGY_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in PATTERN_MAP:
            return _sample_pattern(base, w, h, fg, bg, aspect=aspect)
        cust = _custom_arcology_motif(style, w, h, fg, bg, aspect=aspect)
        if cust is not None:
            return cust
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. GEOMETRY, CONFORMANCE & ZERO-HEAD-WEIGHT COMPILER HELPERS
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


def _sleeves(gid: str, paint: Any, ease: float = 0.0155, ease_end: float = 0.0078, f_end: float = 0.84) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        pt = limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=13 if f_end > 0.52 else 9,
            ease_end=ease_end, start_back=0.054, path=path, bvh=core.BVH_A,
            rmax=0.132, role="sleeve", side=s[0],
        )
        pt.P[..., 2] = np.minimum(pt.P[..., 2], core.TOP - 0.010)
        out.append(pt)
    return out


def _safe_neck_ring(name: str, paint: Any, host_parts: Any) -> Part:
    """Crisp collar neck-band strictly clamped `z <= core.TOP - 0.010` (`role='band'`, zero Head/Jaw weights!)."""
    z_top = core.TOP - 0.010
    z_bot = core.TOP - 0.034
    ring = _proud_belt(name, z_bot, z_top, paint, host_parts, clearance=0.0068)
    ring.P[..., 2] = np.minimum(ring.P[..., 2], z_top)
    return ring


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100), rows=9, n=52, scallop=0.0, ease=0.022)
    R_s, C_s = sh.P.shape[:2]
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
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.020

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
    sh.P[..., 2] = np.minimum(sh.P[..., 2], core.TOP - 0.010)
    sh.role = "band"
    return sh


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.056, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.010, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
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
    b_pt.P[..., 2] = np.minimum(b_pt.P[..., 2], core.TOP - 0.010)
    b_pt.role = "band"
    return b_pt


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, sides: int = 16) -> Part:
    surf = _dense_surface_pts(host_parts)
    z_cl = min(float(z_pos), core.TOP - 0.036)
    c2 = spine_at(min(z_cl, core.TOP))[:2]
    tx = float(c2[0])
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.018) & (np.abs(surf[:, 2] - z_cl) <= 0.022) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    side_v = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    p_ctr = np.array([tx, y_front - 0.0040, z_cl], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=sides, thick=0.010)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _rinkvolk_ring_medallion(gid: str, z_pos: float, ring_paint: Any, vine_paint: Any, host_parts: Any) -> List[Part]:
    """Sculpted 3D Rinkvolk Forest-Ring + hanging fruitvine drop emblem snapped to chest/belt centerline."""
    disc = _centerline_disc(f"{gid}_ring_base", z_pos, 0.028, ring_paint, host_parts, sides=18)
    ctr = disc.P.reshape(-1, 3).mean(axis=0)
    drop_pt = rosette(
        f"{gid}_vine_drop",
        ctr + np.array([0.0, -0.0035, -0.022], dtype=np.float64),
        np.array([0.0, -1.0, 0.0], dtype=np.float64),
        np.array([1.0, 0.0, 0.0], dtype=np.float64),
        0.012,
        vine_paint,
        n=12,
        thick=0.008,
    )
    drop_pt.role = "band"
    drop_pt.no_conform = True
    return [disc, drop_pt]


def _vinvolk_fin_pectoral(gid: str, z_pos: float, bronze_paint: Any, diamond_paint: Any, host_parts: Any) -> List[Part]:
    """Sculpted 3D Drum radial-fin totem pectoral + central Vothic diamond boss."""
    base = _centerline_disc(f"{gid}_drum_base", z_pos, 0.028, bronze_paint, host_parts, sides=12)
    ctr = base.P.reshape(-1, 3).mean(axis=0)
    boss = rosette(
        f"{gid}_voth_eye",
        ctr + np.array([0.0, -0.0045, 0.0], dtype=np.float64),
        np.array([0.0, -1.0, 0.0], dtype=np.float64),
        np.array([1.0, 0.0, 0.0], dtype=np.float64),
        0.014,
        diamond_paint,
        n=4,
        thick=0.008,
    )
    boss.role = "band"
    boss.no_conform = True
    return [base, boss]


def _cuff_wraps(gid: str, paint: Any, bangle_paint: Any = None) -> List[Part]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=0.48, f1=0.95, ease=0.0085, flare=0.003, rows=9, n=28)
        c28.role = "cuff"
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            boost = 0.0038 if r_i == R_c - 1 else (0.0080 if r_i == 0 else 0.0073)
            c28.P[r_i] = ctr + d * ((nrm + boost) / np.maximum(nrm, 1e-6))
        out.append(c28)
        if bangle_paint is not None:
            bg = sleeve(f"{gid}_bng_{side[0]}", side, bangle_paint, f0=0.72, f1=0.80, ease=0.0165, flare=0.001, rows=4, n=28)
            bg.role = "cuff"
            bg.side = side[0]
            out.append(bg)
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0073) / np.maximum(nrm, 1e-6))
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


def _trousers(gid: str, paint: Any, bag: float = 0.006) -> List[Part]:
    pts = list(trousers(gid, paint, ease=0.013, ease_end=0.0078, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0090, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return bt


def _spherical_skull_dome(name: str, paint: Any, f_brow: float = 0.64, f_low: float = -0.09, ease: float = 0.0178, crown_lift: float = 0.0185) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0168)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0190)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    rows, n = 16, 40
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
        phi0 = math.atan2(float(np.dot(v0, up)), max(float(np.dot(v0, d)), 1e-4))
        phi_top = 0.5 * math.pi - 0.035
        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                hh = first_hit(a + (b - a) * max(f_eqv, 0.18), d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                pt = c_sph + u_sph * (rs_base + (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190))
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt
    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _outside_in_war_mask(name: str, paint: Any, f_top: float = 0.66, f_bot: float = -0.08) -> Part:
    """Outside-in raycast steel/brass war-visor (`>= +19.5 mm` nose clearance, oral-cavity immune!)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 13, 25
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.48 * math.pi, 0.48 * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.112
            u_mid = max(0.0, math.cos(az)) ** 2.2
            brow_m = 0.0065 * math.exp(-(((vf - 0.18) / 0.08) ** 2)) * u_mid
            nose_m = 0.0105 * math.exp(-(((vf - 0.46) / 0.16) ** 2)) * (max(0.0, math.cos(az)) ** 5.0)
            Q[ri, cj] = c_ax + d_r * (r_skin + 0.0195 + brow_m + nose_m)
    hc = a + up * (0.50 * h_span)
    return pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")


def _outside_in_goggles(gid: str, frame_paint: Any, lens_paint: Any) -> List[Part]:
    """Outside-in raycasted surveyor/vault goggles (`>= +22 mm` off eye/brow skin)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    c_eye_ax = a + up * ((float(f_eyes) + 0.05) * h_span)
    out: List[Part] = []
    for sx, tag in ((-1.0, "L"), (1.0, "R")):
        az = sx * 0.23
        d_r = math.cos(az) * fwd + math.sin(az) * rgt
        t_in = first_hit(c_eye_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
        r_sk = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.108
        p_rim = c_eye_ax + d_r * (r_sk + 0.014)
        out.append(rosette(f"{gid}_gog_rim_{tag}", p_rim, d_r, up, 0.021, frame_paint, n=12, thick=0.009, rigid_joint="Head"))
        out.append(rosette(f"{gid}_gog_lns_{tag}", p_rim + d_r * 0.003, d_r, up, 0.014, lens_paint, n=12, thick=0.006, rigid_joint="Head"))
    return out


def _radial_fin_brow_totem(gid: str, host_band: Part, fin_paint: Any, n_fins: int = 3, fin_h: float = 0.042) -> List[Part]:
    """3-fin Vinvolk radial Drum totem seated directly into `host_band` (`<= 4 mm` gap!)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    P_h = host_band.P.reshape(-1, 3)
    out: List[Part] = []
    offs = np.linspace(-0.026, 0.026, n_fins) if n_fins > 1 else [0.0]
    for k, lx in enumerate(offs):
        tgt = a + (b - a) * 0.65 + fwd * 0.115 + left * float(lx)
        p0 = P_h[int(np.argmin(np.linalg.norm(P_h - tgt[None, :], axis=1)))].copy()
        h_use = fin_h * (1.16 if k == n_fins // 2 else 0.88)
        p1 = p0 + up * h_use + fwd * 0.004
        out.append(horn(f"{gid}_fin_{k}", [p0 - fwd * 0.002, p1], 0.0065, 0.0045, fin_paint, n=6, rows=5, rigid_joint="Head"))
    return out


def _brow_jewel_on_band(name: str, host_band: Part, radius: float, paint: Any, sides: int = 12, thick: float = 0.008) -> Part:
    """Snap a sagittal brow medallion/jewel directly onto `host_band` (`<= 3.5 mm` gap on both M & F!)."""
    a, b, _, bk, left = head_frame()
    fwd = -bk
    P_h = host_band.P.reshape(-1, 3)
    tgt = a + (b - a) * 0.65 + fwd * 0.12
    p0 = P_h[int(np.argmin(np.linalg.norm(P_h - tgt[None, :], axis=1)))].copy()
    return rosette(name, p0 + fwd * 0.0032, fwd, left, float(radius), paint, n=sides, thick=thick, rigid_joint="Head")


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), host_torso: Any = None) -> Tuple[List[Part], np.ndarray]:
    zc = core.CHEST - 0.012
    hw = 0.5 * float(size[0])
    hh = 0.5 * float(size[2])
    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.056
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
            Q[r_i, j] = [xx, y_mount - 0.0020 * ((x_raw / max(hw, 1e-4)) ** 2), zz]
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            hd = first_hit(np.array([xx, 0.36, zz], dtype=np.float64), np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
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


def _dorsal_box(name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0040) -> Tuple[Part, np.ndarray]:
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


def _dorsal_cylinder(name: str, p_mount: np.ndarray, dz: float, dx: float, radius: float, height: float, paint: Any, sink: float = 0.0040) -> Tuple[Part, np.ndarray]:
    cy = float(p_mount[1]) + float(radius) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    n = 18
    ring_arr = np.array([[-math.cos(a) * radius, math.sin(a) * radius, 0.0] for a in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)], dtype=np.float64)
    rows = []
    for z_off, sc in (
        (height * 0.5, 0.04), (height * 0.5, 0.96), (height * 0.24, 1.04),
        (0.0, 1.06), (-height * 0.24, 1.04), (-height * 0.5, 0.96), (-height * 0.5, 0.04),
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


def _strip_nonhead_head_weights_glb(glb_path: Path, slot: str, z_max_torso: float = 999.0) -> None:
    """Guarantee `0` `Head`/`face_*`/`Jaw`/`Eye` skin weights on non-`head` slots and `Y <= z_max_torso` on `torso`."""
    if slot == "head":
        return
    raw_bytes = glb_path.read_bytes()
    j, b = glbio.read_glb(raw_bytes)
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    changed = False

    bv_blobs: Dict[int, bytes] = {}
    for idx_bv, bv_meta in enumerate(j["bufferViews"]):
        o = bv_meta.get("byteOffset", 0)
        bv_blobs[idx_bv] = bytes(b[o:o + bv_meta["byteLength"]])

    if slot == "torso" and "POSITION" in at:
        pos_acc = j["accessors"][at["POSITION"]]
        P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float32).copy()
        if float(P_arr[:, 1].max()) > z_max_torso:
            P_arr[:, 1] = np.minimum(P_arr[:, 1], np.float32(z_max_torso))
            pos_acc["min"] = [float(x) for x in P_arr.min(axis=0)]
            pos_acc["max"] = [float(x) for x in P_arr.max(axis=0)]
            pos_bv = pos_acc["bufferView"]
            j["bufferViews"][pos_bv].pop("byteStride", None)
            bv_blobs[pos_bv] = np.ascontiguousarray(P_arr).tobytes()
            changed = True

    if j.get("skins") and "JOINTS_0" in at and "WEIGHTS_0" in at:
        sk_joints = j["skins"][0]["joints"]
        j_names = [
            str(j["nodes"][ni].get("name", "")).replace("mixamorig:", "").replace("mixamorig_", "")
            for ni in sk_joints
        ]
        head_set = {
            idx for idx, nm in enumerate(j_names)
            if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
        }
        if head_set:
            fallback_idx = next((idx for idx, nm in enumerate(j_names) if nm == "Spine2"), 0)
            j_acc = j["accessors"][at["JOINTS_0"]]
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            j_dt = glbio.CT[j_acc["componentType"]]
            J0 = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.int32).copy()
            is_u8 = (w_acc["componentType"] == 5121)
            W_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32).copy()
            W_f = (W_raw / 255.0) if is_u8 else W_raw

            bad_mask = np.isin(J0, list(head_set)) & (W_f > 0.0)
            if bad_mask.any():
                for vr in np.nonzero(bad_mask.any(axis=1))[0]:
                    acc_fb = 0.0
                    fb_slot = -1
                    for k in range(4):
                        if int(J0[vr, k]) in head_set:
                            acc_fb += float(W_f[vr, k])
                            J0[vr, k] = fallback_idx
                            W_f[vr, k] = 0.0
                        elif int(J0[vr, k]) == fallback_idx and fb_slot < 0:
                            fb_slot = k
                    if acc_fb > 0.0:
                        if fb_slot >= 0:
                            W_f[vr, fb_slot] += acc_fb
                        else:
                            zero_k = int(np.argmin(W_f[vr]))
                            J0[vr, zero_k] = fallback_idx
                            W_f[vr, zero_k] += acc_fb

                j_bv = j_acc["bufferView"]
                j["bufferViews"][j_bv].pop("byteStride", None)
                bv_blobs[j_bv] = np.ascontiguousarray(J0.astype(j_dt)).tobytes()

                w_sum = np.maximum(W_f.sum(axis=1, keepdims=True), 1e-6)
                W_n = np.clip(W_f / w_sum, 0.0, 1.0)
                w_bv = w_acc["bufferView"]
                j["bufferViews"][w_bv].pop("byteStride", None)
                if is_u8:
                    W_i = np.clip(np.rint(W_n * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    bv_blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    bv_blobs[w_bv] = np.ascontiguousarray(W_n.astype(np.float32)).tobytes()
                changed = True

    if not changed:
        return

    buf_parts: List[bytes] = []
    off = 0
    for kbv, bv_meta in enumerate(j["bufferViews"]):
        data = bv_blobs[kbv]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        bv_meta["byteOffset"] = off
        bv_meta["byteLength"] = len(data)
        buf_parts.append(data)
        off += len(data)
    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    glb_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


def _compile_item(
    gid: str,
    label: str,
    slot: str,
    culture: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    ckpt_dir = os.environ.get("KRATOR_ARC_CKPT_DIR")
    body_id = core.BODY_ID
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    z_cap_torso = float(core.TOP) - 0.009
    ckpt_file = (Path(ckpt_dir) / f"{body_id}__{gid}.json") if ckpt_dir else None
    if ckpt_file is not None and ckpt_file.is_file():
        glb_cached = out_dir / f"{gid}.glb"
        if glb_cached.is_file() and (out_dir / f"{gid}.gshapes.bin").is_file():
            if slot != "head":
                _strip_nonhead_head_weights_glb(glb_cached, slot, z_cap_torso)
            return json.loads(ckpt_file.read_text(encoding="utf-8"))

    flat_pts = _flat(parts)
    if slot == "torso":
        z_cap = core.TOP - 0.010
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None:
                pt.P[..., 2] = np.minimum(pt.P[..., 2], z_cap)

    res = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=culture,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
    )
    glb_p = GODOT_CHAR_DIR / res["glb"]
    _strip_nonhead_head_weights_glb(glb_p, slot, z_cap_torso)
    if ckpt_file is not None:
        ckpt_file.parent.mkdir(parents=True, exist_ok=True)
        ckpt_file.write_text(json.dumps(res), encoding="utf-8")
    gc.collect()
    return res


# ===========================================================================================================
# 3. STANDALONE PEOPLE 1: `arcology_drum` ("Drum Arcology (Vinvolk)" — 10 M+F Tiers, `drm_{m,f}_*`)
#    Militarist Frontier Arcology + Strong Vothic Influence + Redrawn 33-Letter Vothic Script (`0%` Chitin!)
# ===========================================================================================================
def build_drum_for_sex(sex: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    cid = "arcology_drum"
    a_h, b_h, up_h, bk_h, left_h = head_frame()

    p_drum_bronze = P("drm_bronze", 0.03, [
        B("bottom", 0.00, 0.030, "solid", "drm_tzun_gold", "drm_soot_iron"),
    ], fabric="metal.bronze")
    p_bronze_scale = P("drm_bronze", 0.03, [
        B("bottom", 0.00, 0.034, "solid", "drm_tzun_gold", "drm_porphyry"),
    ], fabric="armor.scale.squamata")
    p_soot_iron = P("drm_soot_iron", 0.04, fabric="metal.iron")
    p_rail_steel = P("drm_rail_steel", 0.03, fabric="metal.steel.hammered")
    p_louver = P("drm_louver_alloy", 0.02, fabric="metal.steel.brushed")
    p_brass = P("drm_citadel_brass", 0.02, fabric="metal.brass")
    p_gold = P("drm_tzun_gold", 0.02, fabric="metal.gold")
    p_bone_paste = P("drm_bone_paste", 0.02, fabric="ceramic.mask.porcelain")
    p_tyre = P("drm_tyre_rubber", 0.05, fabric="rubber.tyre")
    p_oxblood = P("drm_oxblood_leather", 0.05, fabric="leather.cuir_bouilli")
    p_barrel_rust = P("drm_barrel_rust", 0.04, [
        B("bottom", 0.00, 0.036, "diamonds", "drm_ash_white", "drm_soot_iron"),
    ], panels=[PN(0.28, 0.72, "drm_scrap_diamond:drïm", "drm_ash_white", "drm_barrel_rust")], fabric="armor.salvage.tread_plate")
    p_tyre_blazon = P("drm_tyre_rubber", 0.05, [
        B("bottom", 0.00, 0.036, "solid", "drm_blitrit", "drm_tyre_rubber"),
    ], panels=[PN(0.30, 0.70, "drm_scrap_diamond:drïm", "drm_ash_white", "drm_tyre_rubber")], fabric="rubber.tyre")

    p_voth_sash_drim = P("drm_blitrit", 0.05, [
        B("bottom", 0.00, 0.024, "solid", "drm_tzun_gold", "drm_blitrit"),
    ], panels=[PN(0.05, 0.95, "drm_vothic_sash:drïm_._voth", "drm_tzun_gold", "drm_blitrit")], fabric="cloth.brocade.damask")
    p_voth_sash_tzun = P("drm_blitrit", 0.05, [
        B("bottom", 0.00, 0.026, "solid", "drm_tzun_gold", "drm_blitrit"),
    ], panels=[PN(0.05, 0.95, "drm_vothic_sash:tzun_._drïm", "drm_tzun_gold", "drm_blitrit")], fabric="cloth.silk.golden_cable")

    p_rigger_canvas = P("drm_salvage_canvas", 0.06, [
        B("bottom", 0.00, 0.045, "drm_vinvolk_totem", "drm_bronze", "drm_soot_iron"),
    ], fabric="cloth.canvas.duck.army")
    p_alecap_smock = P("drm_alecap_ochre", 0.06, [
        B("bottom", 0.00, 0.050, "diamonds", "drm_ash_white", "drm_blitrit"),
    ], panels=[PN(0.32, 0.68, "drm_scrap_diamond:drïm", "drm_ash_white", "drm_alecap_ochre")], fabric="cloth.fungal.mycelium")
    p_broker_dolama = P("drm_porphyry", 0.05, [
        B("bottom", 0.00, 0.055, "pat_voth_damask", "drm_tzun_gold", "drm_blitrit"),
    ], panels=[PN(0.16, 0.84, "pat_voth_damask", "drm_tzun_gold", "drm_plum_dark")], fabric="cloth.brocade.damask")
    p_porphyry_wool = P("drm_porphyry", 0.06, [
        B("bottom", 0.00, 0.042, "drm_vinvolk_totem", "drm_tzun_gold", "drm_soot_iron"),
    ], fabric="cloth.wool.fulled")
    p_porphyry_lamellar = P("drm_soot_iron", 0.04, [
        B("bottom", 0.00, 0.036, "solid", "drm_porphyry", "drm_tzun_gold"),
    ], fabric="armor.lamellar.iron")
    p_ord_cloth = P("drm_ord_emerald", 0.05, [
        B("bottom", 0.00, 0.050, "pat_voth_ordinator", "drm_tzun_gold", "drm_plum_dark"),
    ], panels=[PN(0.12, 0.88, "pat_voth_ordinator", "drm_tzun_gold", "drm_ord_emerald")], fabric="cloth.quilted.diamond")
    p_wolf_fur = P("van_wolf_fur", 0.06, fabric="fur.wolf")

    # -------------------------------------------------------------------------------------------------------
    # 1. `drum_fin_rigger` (L01–L09 radial-fin cable rigger w/ purple Vothic tithe-sash & harness)
    # -------------------------------------------------------------------------------------------------------
    d1_cap = _spherical_skull_dome(f"drm_{sex}_rig_cap_d", p_louver, f_brow=0.64, f_low=-0.06, ease=0.0176)
    d1_bd = crown_band(f"drm_{sex}_rig_cap_bd", p_drum_bronze, f0=0.61, f1=0.69, ease=0.0202, flare=0.003)
    d1_pk = brim(f"drm_{sex}_rig_cap_pk", 0.63, 0.036, p_oxblood, ease=0.0195, droop=0.009)
    d1_fins = _radial_fin_brow_totem(f"drm_{sex}_rig", d1_bd, p_drum_bronze, n_fins=3, fin_h=0.034)
    items.append(_compile_item(f"drm_{sex}_rigger_bumpcap", "Vinvolk Fin-Totem Polymer Bump-Cap", "head", cid, [d1_cap, d1_bd, d1_pk, *d1_fins], covers_hair=True))

    t1 = torso_tube(f"drm_{sex}_rig_jerk_b", core.TOP - 0.010, core.WAIST - 0.054, 0.021, p_rigger_canvas, n=48, rows=19)
    sl1 = _sleeves(f"drm_{sex}_rig", p_rigger_canvas, f_end=0.56)
    _pre_expand_trunk_for_sleeves(t1, sl1)
    nk1 = _safe_neck_ring(f"drm_{sex}_rig_nk", p_oxblood, [t1])
    yk1 = _proud_shawl(f"drm_{sex}_rig_yk", 0.108, p_oxblood, [t1], drop=0.080)
    sh1 = _proud_crossed_sash(f"drm_{sex}_rig_sash", p_voth_sash_drim, [t1, yk1], width=0.056)
    _tag_pbr(sh1, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.78)
    bl1 = _proud_belt(f"drm_{sex}_rig_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_oxblood, [t1, yk1, sh1])
    bk1 = _centerline_disc(f"drm_{sex}_rig_bkl", core.WAIST - 0.002, 0.025, p_drum_bronze, [t1, bl1], sides=12)
    items.append(_compile_item(f"drm_{sex}_rigger_jerkin", "L01-L09 Radial-Fin Rigger Jerkin & Vothic Tithe-Sash", "torso", cid, [t1, *sl1, nk1, yk1, sh1, bl1, bk1]))

    items.append(_compile_item(f"drm_{sex}_rigger_mitts", "Riveted Drum-Bronze & Leather Cable-Hauling Mitts", "gloves", cid,
                               _sealed_gloves(f"drm_{sex}_rigger_mitts", p_drum_bronze, p_oxblood, finger_paint=p_soot_iron)))
    items.append(_compile_item(f"drm_{sex}_rigger_trousers", "Knee-Patched Polymer-Canvas Fin-Rigger Trousers", "legs", cid,
                               _trousers(f"drm_{sex}_rigger_trousers", p_rigger_canvas, bag=0.008), legged=True))
    items.append(_compile_item(f"drm_{sex}_rigger_boots", "Steel-Toe Salvaged Sky-Gate Hoist Boots", "feet", cid,
                               _boots(f"drm_{sex}_rigger_boots", p_tyre, p_oxblood, cuff_paint=p_soot_iron, top=0.38)))
    pd1, mnt1 = _dorsal_pad(f"drm_{sex}_rigger_cable_rig", p_oxblood, host_torso=[t1, yk1, bl1])
    cyl1, c_c1 = _dorsal_cylinder(f"drm_{sex}_rig_drum", mnt1, 0.0, 0.0, 0.095, 0.22, p_soot_iron)
    pry1 = horn(f"drm_{sex}_rig_pry", [mnt1 + np.array([-0.08, 0.04, -0.12]), mnt1 + np.array([0.08, 0.05, 0.16])], 0.013, 0.010, p_rail_steel, n=8, rows=5, rigid_joint="Spine2")
    shv1 = rosette(f"drm_{sex}_rig_sheave", c_c1 + np.array([0.0, 0.098, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.042, p_drum_bronze, n=14, thick=0.012, rigid_joint="Spine2")
    items.append(_compile_item(f"drm_{sex}_rigger_cable_rig", "Coiled Sky-Gate Hoist-Cable & Bronze Sheave Rig", "back", cid, [*pd1, *_lock_dorsal([cyl1, pry1, shv1])]))

    # -------------------------------------------------------------------------------------------------------
    # 2. `drum_mushroom_vault_grower` (L02–03 dark-vault fungal tender w/ Vothic diamond tally apron)
    # -------------------------------------------------------------------------------------------------------
    d2_hd = _spherical_skull_dome(f"drm_{sex}_grw_hd", p_alecap_smock, f_brow=0.64, f_low=-0.08, ease=0.0180)
    _tag_pbr(d2_hd, pattern="zeijani/alecap-labyrinth-velvet", pat_albedo_mix=0.28, pat_normal_mix=0.75)
    d2_bd = crown_band(f"drm_{sex}_grw_bd", p_oxblood, f0=0.61, f1=0.69, ease=0.0204, flare=0.003)
    d2_lmp = rosette(f"drm_{sex}_grw_lamp", (a_h + (b_h - a_h) * 0.67) - bk_h * 0.118, -bk_h, left_h, 0.020, p_brass, n=12, thick=0.012, rigid_joint="Head")
    _tag_pbr(d2_lmp, emissive="#f0b84a", emissive_energy=1.5)
    items.append(_compile_item(f"drm_{sex}_grower_lamp_hood", "L02 Dark-Vault Fungal Cowl & Brass Carbide Lamp", "head", cid, [d2_hd, d2_bd, d2_lmp], covers_hair=True))

    t2 = torso_tube(f"drm_{sex}_grw_smock_b", core.TOP - 0.010, core.WAIST - 0.054, 0.022, p_alecap_smock, n=48, rows=19)
    _tag_pbr(t2, pattern="zeijani/alecap-labyrinth-velvet", pat_albedo_mix=0.16, pat_normal_mix=0.72)
    sl2 = _sleeves(f"drm_{sex}_grw", p_rigger_canvas, f_end=0.78)
    _pre_expand_trunk_for_sleeves(t2, sl2)
    nk2 = _safe_neck_ring(f"drm_{sex}_grw_nk", p_porphyry_wool, [t2])
    yk2 = _proud_shawl(f"drm_{sex}_grw_yk", 0.106, p_porphyry_wool, [t2], drop=0.082)
    sh2 = _proud_crossed_sash(f"drm_{sex}_grw_sash", p_voth_sash_drim, [t2, yk2], width=0.050)
    _tag_pbr(sh2, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.76)
    bl2 = _proud_belt(f"drm_{sex}_grw_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_oxblood, [t2, yk2, sh2])
    tl2 = _centerline_disc(f"drm_{sex}_grw_tally", core.WAIST - 0.002, 0.026, p_bone_paste, [t2, bl2], sides=4)
    items.append(_compile_item(f"drm_{sex}_grower_tally_smock", "Dark-Vault Mycelium Tender Smock & Vothic Diamond Tally Apron", "torso", cid, [t2, *sl2, nk2, yk2, sh2, bl2, tl2]))

    items.append(_compile_item(f"drm_{sex}_grower_wraps", "Spore-Waxed Mycelium & Bronze Harvesting Cuffs", "gloves", cid,
                               _cuff_wraps(f"drm_{sex}_grower_wraps", p_oxblood, bangle_paint=p_drum_bronze)))
    items.append(_compile_item(f"drm_{sex}_grower_breeches", "Damp-Vault Oiled Canvas Mushroom-Tender Breeches", "legs", cid,
                               _trousers(f"drm_{sex}_grower_breeches", p_rigger_canvas, bag=0.009), legged=True))
    items.append(_compile_item(f"drm_{sex}_grower_clogs", "Tyre-Soled L03 Spore-Trench Boots", "feet", cid,
                               _boots(f"drm_{sex}_grower_clogs", p_tyre, p_oxblood, cuff_paint=p_alecap_smock, top=0.34)))
    pd2, mnt2 = _dorsal_pad(f"drm_{sex}_grower_spore_creel", p_oxblood, host_torso=[t2, yk2, bl2])
    bx2, c_b2 = _dorsal_box(f"drm_{sex}_grw_vat", mnt2, -0.012, 0.0, 0.21, 0.25, 0.105, p_alecap_smock)
    tnk2 = horn(f"drm_{sex}_grw_cyl", [mnt2 + np.array([-0.09, 0.035, 0.13]), mnt2 + np.array([0.09, 0.035, 0.13])], 0.030, 0.030, p_drum_bronze, n=12, rows=5, rigid_joint="Spine2")
    dm2 = rosette(f"drm_{sex}_grw_seal", c_b2 + np.array([0.0, 0.056, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_bone_paste, n=4, thick=0.008, rigid_joint="Spine2")
    items.append(_compile_item(f"drm_{sex}_grower_spore_creel", "Alecap Spore-Vat Pannier & Vothic Tithe-Seal", "back", cid, [*pd2, *_lock_dorsal([bx2, tnk2, dm2])]))

    # -------------------------------------------------------------------------------------------------------
    # 3. `under_drum_salvage_broker` (L01 Salvage Bourse factor in Vothic-cut brocade-trimmed scrap *dolama*)
    # -------------------------------------------------------------------------------------------------------
    d3_cp = _spherical_skull_dome(f"drm_{sex}_brk_cp", p_broker_dolama, f_brow=0.65, f_low=0.05, ease=0.0176)
    _tag_pbr(d3_cp, pattern="voth/damask-purple-gold", pat_albedo_mix=0.42)
    d3_br = brim(f"drm_{sex}_brk_br", 0.64, 0.036, p_louver, ease=0.0192, droop=0.008)
    d3_lp = rosette(f"drm_{sex}_brk_loupe", (a_h + (b_h - a_h) * 0.67) + left_h * 0.045 - bk_h * 0.112, -bk_h, left_h, 0.016, p_brass, n=12, thick=0.010, rigid_joint="Head")
    items.append(_compile_item(f"drm_{sex}_broker_visor_cap", "Brushed-Louver Billed Bourse Cap & Brass Appraisal Loupe", "head", cid, [d3_cp, d3_br, d3_lp], covers_hair=True))

    t3 = torso_tube(f"drm_{sex}_brk_dol_b", core.TOP - 0.010, core.WAIST - 0.054, 0.021, p_broker_dolama, n=48, rows=20)
    _tag_pbr(t3, pattern="voth/damask-purple-gold", pat_albedo_mix=0.40)
    sl3 = _sleeves(f"drm_{sex}_brk", p_broker_dolama, f_end=0.84)
    _pre_expand_trunk_for_sleeves(t3, sl3)
    nk3 = _safe_neck_ring(f"drm_{sex}_brk_nk", p_voth_sash_drim, [t3])
    yk3 = _proud_shawl(f"drm_{sex}_brk_yk", 0.114, p_louver, [t3], drop=0.084)
    sh3 = _proud_crossed_sash(f"drm_{sex}_brk_sash", p_voth_sash_drim, [t3, yk3], width=0.054)
    _tag_pbr(sh3, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.78)
    bl3 = _proud_belt(f"drm_{sex}_brk_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_oxblood, [t3, yk3, sh3])
    md3 = _centerline_disc(f"drm_{sex}_brk_seal", core.CHEST + 0.032, 0.026, p_brass, [t3, yk3, sh3])
    items.append(_compile_item(f"drm_{sex}_broker_dolama", "L01 Salvage Bourse Brocade-Trimmed Scrap Dolama", "torso", cid, [t3, *sl3, nk3, yk3, sh3, bl3, md3]))

    items.append(_compile_item(f"drm_{sex}_broker_gloves", "Insulated Conduit-Leather Sorting Gloves w/ Bronze Cuffs", "gloves", cid,
                               _sealed_gloves(f"drm_{sex}_broker_gloves", p_louver, p_oxblood, finger_paint=p_drum_bronze)))
    items.append(_compile_item(f"drm_{sex}_broker_trousers", "Porphyry-Piped Salvage Bourse Factor Trousers", "legs", cid,
                               _trousers(f"drm_{sex}_broker_trousers", p_rigger_canvas), legged=True))
    items.append(_compile_item(f"drm_{sex}_broker_boots", "Brass-Buckled Oiled Leather Under-Drum Bourse Boots", "feet", cid,
                               _boots(f"drm_{sex}_broker_boots", p_tyre, p_oxblood, cuff_paint=p_louver, top=0.36)))
    pd3, mnt3 = _dorsal_pad(f"drm_{sex}_broker_sample_case", p_oxblood, host_torso=[t3, yk3, bl3])
    cs3, c_c3 = _dorsal_box(f"drm_{sex}_brk_case", mnt3, -0.015, 0.0, 0.22, 0.25, 0.095, p_louver)
    tb3 = horn(f"drm_{sex}_brk_tube", [mnt3 + np.array([-0.105, 0.032, 0.125]), mnt3 + np.array([0.105, 0.032, 0.125])], 0.028, 0.028, p_brass, n=12, rows=5, rigid_joint="Spine2")
    sl_st3 = rosette(f"drm_{sex}_brk_stamp", c_c3 + np.array([0.0, 0.052, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.026, p_gold, n=4, thick=0.008, rigid_joint="Spine2")
    items.append(_compile_item(f"drm_{sex}_broker_sample_case", "Brushed-Alloy Arcology Louver & Vothic Tally Case", "back", cid, [*pd3, *_lock_dorsal([cs3, tb3, sl_st3])]))

    # -------------------------------------------------------------------------------------------------------
    # 4. `scrap_vothic_militia` (cut-tyre *ichcahuipilli* & oil-drum *Scrap-Börk* levy w/ ash-white diamond blazon)
    # -------------------------------------------------------------------------------------------------------
    d4_ln = _spherical_skull_dome(f"drm_{sex}_mil_ln", p_barrel_rust, f_brow=0.63, f_low=-0.08, ease=0.0178)
    d4_pot = tower_hat(f"drm_{sex}_mil_bork", 0.16, lambda u: 1.0 - 0.08 * u, p_barrel_rust, f=0.63, ease=0.0195, rows=9, n=32)
    d4_msk = _outside_in_war_mask(f"drm_{sex}_mil_msk", p_soot_iron, f_top=0.65, f_bot=-0.06)
    d4_flap = horn(
        f"drm_{sex}_mil_flap",
        [a_h + (b_h - a_h) * 0.96 + bk_h * 0.105, a_h + (b_h - a_h) * 0.45 + bk_h * 0.132, a_h + (b_h - a_h) * 0.14 + bk_h * 0.135],
        0.034, 0.026, p_voth_sash_drim, n=8, rows=6, rigid_joint="Head",
    )
    items.append(_compile_item(f"drm_{sex}_militia_bork_helm", "Oil-Drum Scrap-Börk Sleeve-Helm & Punched Steel Faceplate", "head", cid,
                               [d4_ln, d4_pot, d4_msk, d4_flap], covers_hair=True, covers_face=True))

    c4_m, c4_ov = pf.forged_cuirass(
        f"drm_{sex}_mil_ichca", p_tyre_blazon, trim_paint=p_barrel_rust,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.024, keel=0.014,
    )
    sl4 = _sleeves(f"drm_{sex}_mil", p_porphyry_wool, f_end=0.54)
    _pre_expand_trunk_for_sleeves(c4_m, sl4)
    c4_pts = [c4_m, *_flat(c4_ov(c4_m))]
    nk4 = _safe_neck_ring(f"drm_{sex}_mil_nk", p_barrel_rust, [c4_m])
    pld4 = _flat(pf.forged_pauldrons(f"drm_{sex}_mil_pld", p_barrel_rust, trim_paint=p_soot_iron, sides=("Left", "Right"), lames=2, haute_piece=False, ease=0.026))
    sh4 = _proud_crossed_sash(f"drm_{sex}_mil_sash", p_voth_sash_drim, [*c4_pts], width=0.052, clearance=0.0108)
    _tag_pbr(sh4, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.76)
    bl4 = _proud_belt(f"drm_{sex}_mil_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_tyre, [*c4_pts, sh4], clearance=0.0105)
    dm4 = _centerline_disc(f"drm_{sex}_mil_diam", core.CHEST + 0.024, 0.032, p_bone_paste, [*c4_pts, sh4], sides=4)
    items.append(_compile_item(f"drm_{sex}_militia_tyre_ichca", "Cut-Tyre Ichcahuipilli & Ash-White Vothic Diamond Blazon", "torso", cid,
                               [*c4_pts, *sl4, nk4, *pld4, sh4, bl4, dm4]))

    items.append(_compile_item(f"drm_{sex}_militia_bracers", "Oil-Drum Stave & Conveyor-Rubber Militia Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"drm_{sex}_militia_bracers", p_barrel_rust, p_tyre, finger_paint=p_oxblood)))
    tr4 = _trousers(f"drm_{sex}_militia_leathers", p_oxblood)
    tas4 = _flat(pf.forged_tassets(f"drm_{sex}_mil_tas", p_tyre_blazon, trim_paint=p_barrel_rust, lames=2, ease=0.025))
    items.append(_compile_item(f"drm_{sex}_militia_leathers", "Tyre-Tasseted Wasteland Road-Leather Levy Breeches", "legs", cid, [*tr4, *tas4], legged=True))
    items.append(_compile_item(f"drm_{sex}_militia_boots", "Road-Plate Shin-Guarded Tyre-Tread Militia Boots", "feet", cid,
                               _boots(f"drm_{sex}_militia_boots", p_tyre, p_barrel_rust, cuff_paint=p_soot_iron, top=0.40)))
    pd4, mnt4 = _dorsal_pad(f"drm_{sex}_militia_chimalli", p_tyre, host_torso=[c4_m, bl4])
    chm4 = rosette(f"drm_{sex}_mil_chim", mnt4 + np.array([0.0, 0.036, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.185, p_barrel_rust, n=8, thick=0.016, rigid_joint="Spine2")
    chm_b4 = rosette(f"drm_{sex}_mil_boss", mnt4 + np.array([0.0, 0.048, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.048, p_bone_paste, n=4, thick=0.010, rigid_joint="Spine2")
    items.append(_compile_item(f"drm_{sex}_militia_chimalli", "Octagonal Oil-Drum & Tyre-Rim Scrap-Chimalli Shield", "back", cid, [*pd4, *_lock_dorsal([chm4, chm_b4])]))

    # -------------------------------------------------------------------------------------------------------
    # 5. `drum_barrel_shield_brawler` (heavy oil-barrel shield & rail-sword shock fighter)
    # -------------------------------------------------------------------------------------------------------
    d5_bw = _spherical_skull_dome(f"drm_{sex}_brw_bw", p_barrel_rust, f_brow=0.63, f_low=-0.08, ease=0.0182)
    d5_rm = crown_band(f"drm_{sex}_brw_rm", p_rail_steel, f0=0.60, f1=0.69, ease=0.0210, flare=0.004)
    d5_rb = horn(
        f"drm_{sex}_brw_rebar",
        [(a_h + (b_h - a_h) * 0.72) - bk_h * 0.122, (a_h + (b_h - a_h) * 0.42) - bk_h * 0.146],
        0.009, 0.008, p_rail_steel, n=8, rows=5, rigid_joint="Head",
    )
    items.append(_compile_item(f"drm_{sex}_brawler_drum_helm", "Welded Oil-Drum & Rebar Cage Shock-Brawler Helm", "head", cid, [d5_bw, d5_rm, d5_rb], covers_hair=True))

    c5_m, c5_ov = pf.forged_cuirass(
        f"drm_{sex}_brw_cuir", p_barrel_rust, trim_paint=p_tyre,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.024, keel=0.015,
    )
    sl5 = _sleeves(f"drm_{sex}_brw", p_oxblood, f_end=0.58)
    _pre_expand_trunk_for_sleeves(c5_m, sl5)
    c5_pts = [c5_m, *_flat(c5_ov(c5_m))]
    nk5 = _safe_neck_ring(f"drm_{sex}_brw_nk", p_tyre, [c5_m])
    pld5 = _flat(pf.forged_pauldrons(f"drm_{sex}_brw_pld", p_barrel_rust, trim_paint=p_rail_steel, sides=("Left", "Right"), lames=3, haute_piece=False, ease=0.026))
    sh5 = _proud_crossed_sash(f"drm_{sex}_brw_sash", p_voth_sash_drim, [*c5_pts], width=0.056, clearance=0.0108)
    _tag_pbr(sh5, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.78)
    bl5 = _proud_belt(f"drm_{sex}_brw_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_tyre, [*c5_pts, sh5], clearance=0.0105)
    bk5 = _centerline_disc(f"drm_{sex}_brw_bkl", core.WAIST - 0.002, 0.026, p_rail_steel, [*c5_pts, bl5])
    items.append(_compile_item(f"drm_{sex}_brawler_barrel_harness", "Riveted Oil-Drum Stave & Tyre-Tread Brawler Harness", "torso", cid,
                               [*c5_pts, *sl5, nk5, *pld5, sh5, bl5, bk5]))

    items.append(_compile_item(f"drm_{sex}_brawler_gauntlets", "Rail-Plate & Conveyor-Rubber Knuckle Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"drm_{sex}_brawler_gauntlets", p_barrel_rust, p_tyre, finger_paint=p_oxblood)))
    tr5 = _trousers(f"drm_{sex}_brawler_breeches", p_tyre)
    tas5 = _flat(pf.forged_tassets(f"drm_{sex}_brw_tas", p_barrel_rust, trim_paint=p_rail_steel, lames=3, ease=0.026))
    items.append(_compile_item(f"drm_{sex}_brawler_breeches", "Barrel-Stave Tasseted Vulcanized Tyre-Leather Breeches", "legs", cid, [*tr5, *tas5], legged=True))
    items.append(_compile_item(f"drm_{sex}_brawler_boots", "Steel-Capped Rail-Scrap & Tyre-Tread Brawler Boots", "feet", cid,
                               _boots(f"drm_{sex}_brawler_boots", p_tyre, p_barrel_rust, cuff_paint=p_oxblood, top=0.40)))
    pd5, mnt5 = _dorsal_pad(f"drm_{sex}_brawler_trophy_rack", p_tyre, host_torso=[c5_m, bl5])
    bx5, c_b5 = _dorsal_box(f"drm_{sex}_brw_can", mnt5, -0.015, 0.0, 0.19, 0.26, 0.10, p_barrel_rust)
    rb5_l = horn(f"drm_{sex}_brw_spL", [mnt5 + np.array([-0.06, 0.04, 0.10]), mnt5 + np.array([-0.09, 0.05, 0.24])], 0.012, 0.006, p_rail_steel, n=8, rows=5, rigid_joint="Spine2")
    rb5_r = horn(f"drm_{sex}_brw_spR", [mnt5 + np.array([0.06, 0.04, 0.10]), mnt5 + np.array([0.09, 0.05, 0.24])], 0.012, 0.006, p_rail_steel, n=8, rows=5, rigid_joint="Spine2")
    blz5 = rosette(f"drm_{sex}_brw_blz", c_b5 + np.array([0.0, 0.054, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_voth_sash_drim, n=4, thick=0.009, rigid_joint="Spine2")
    items.append(_compile_item(f"drm_{sex}_brawler_trophy_rack", "Welded Oil-Drum & Rebar Vothic-Diamond Back-Rack", "back", cid, [*pd5, *_lock_dorsal([bx5, rb5_l, rb5_r, blz5])]))

    # -------------------------------------------------------------------------------------------------------
    # 6. `scrap_vothic_enforcer` (porphyry-and-soot steel lamellar patrol w/ Vothic brass gorget)
    # -------------------------------------------------------------------------------------------------------
    d6_bw = _spherical_skull_dome(f"drm_{sex}_enf_bw", p_soot_iron, f_brow=0.64, f_low=-0.09, ease=0.0180)
    d6_vs = _outside_in_war_mask(f"drm_{sex}_enf_vs", p_rail_steel, f_top=0.65, f_bot=0.14)
    d6_bd = crown_band(f"drm_{sex}_enf_bd", p_drum_bronze, f0=0.61, f1=0.69, ease=0.0206, flare=0.003)
    items.append(_compile_item(f"drm_{sex}_enforcer_sallet", "Porphyry-and-Soot Steel Garrison Patrol Visor-Helm", "head", cid,
                               [d6_bw, d6_vs, d6_bd], covers_hair=True, covers_face=True))

    c6_m, c6_ov = pf.forged_cuirass(
        f"drm_{sex}_enf_lam", p_porphyry_lamellar, trim_paint=p_brass,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.024, keel=0.016,
    )
    sl6 = _sleeves(f"drm_{sex}_enf", p_porphyry_wool, f_end=0.80)
    _pre_expand_trunk_for_sleeves(c6_m, sl6)
    c6_pts = [c6_m, *_flat(c6_ov(c6_m))]
    nk6 = _safe_neck_ring(f"drm_{sex}_enf_nk", p_brass, [c6_m])
    gor6 = _proud_shawl(f"drm_{sex}_enf_gor", 0.114, p_brass, [c6_m], drop=0.086, clearance=0.0105)
    pld6 = _flat(pf.forged_pauldrons(f"drm_{sex}_enf_pld", p_louver, trim_paint=p_soot_iron, sides=("Left", "Right"), lames=3, haute_piece=False, ease=0.026))
    sh6 = _proud_crossed_sash(f"drm_{sex}_enf_sash", p_voth_sash_drim, [*c6_pts, gor6], width=0.054, clearance=0.0110)
    _tag_pbr(sh6, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.78)
    bl6 = _proud_belt(f"drm_{sex}_enf_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_porphyry_wool, [*c6_pts, gor6, sh6], clearance=0.0108)
    pec6 = _vinvolk_fin_pectoral(f"drm_{sex}_enf_pec", core.CHEST + 0.026, p_brass, p_bone_paste, [*c6_pts, gor6, sh6])
    items.append(_compile_item(f"drm_{sex}_enforcer_lamellar", "Porphyry-and-Soot Steel Lamellar Cuirass & Vothic Brass Gorget", "torso", cid,
                               [*c6_pts, *sl6, nk6, gor6, *pld6, sh6, bl6, *pec6]))

    items.append(_compile_item(f"drm_{sex}_enforcer_gauntlets", "Soot-Iron & Vothic-Brass Lamellar Patrol Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"drm_{sex}_enforcer_gauntlets", p_soot_iron, p_brass, finger_paint=p_oxblood)))
    tr6 = _trousers(f"drm_{sex}_enforcer_tassets", p_porphyry_wool)
    tas6 = _flat(pf.forged_tassets(f"drm_{sex}_enf_tas", p_porphyry_lamellar, trim_paint=p_brass, lames=4, ease=0.026))
    items.append(_compile_item(f"drm_{sex}_enforcer_tassets", "Steel Lamellar Thigh-Tassets over Porphyry Patrol Breeches", "legs", cid, [*tr6, *tas6], legged=True))
    items.append(_compile_item(f"drm_{sex}_enforcer_greaves", "Soot-Steel & Drum-Bronze Patrol Greave-Boots", "feet", cid,
                               pf.forged_greaves_and_sabatons(f"drm_{sex}_enforcer_greaves", p_soot_iron, trim_paint=p_drum_bronze, boot_leather_paint=p_oxblood)))
    pd6, mnt6 = _dorsal_pad(f"drm_{sex}_enforcer_banner_rig", p_oxblood, host_torso=[c6_m, gor6, bl6])
    ram6, _ = _dorsal_cylinder(f"drm_{sex}_enf_ram", mnt6, -0.01, -0.045, 0.036, 0.24, p_louver)
    mst6 = horn(f"drm_{sex}_enf_mst", [mnt6 + np.array([0.045, 0.032, -0.10]), mnt6 + np.array([0.045, 0.036, 0.36])], 0.012, 0.009, p_soot_iron, n=8, rows=6, rigid_joint="Spine2")
    flg6, _ = _dorsal_box(f"drm_{sex}_enf_flg", mnt6, 0.19, 0.045, 0.15, 0.22, 0.022, p_voth_sash_drim, sink=-0.018)
    items.append(_compile_item(f"drm_{sex}_enforcer_banner_rig", "Salvaged Hydraulic Ram & Vothic Garrison Patrol Standard", "back", cid, [*pd6, *_lock_dorsal([ram6, mst6, flg6])]))

    # -------------------------------------------------------------------------------------------------------
    # 7. `drum_ordinator_bastion_guard` (*Scrap-Ordinator* hammered steel ancestor-visor & *Blïtrit* purple tabard)
    # -------------------------------------------------------------------------------------------------------
    d7_bw = _spherical_skull_dome(f"drm_{sex}_bas_bw", p_brass, f_brow=0.64, f_low=-0.09, ease=0.0182)
    d7_ms = _outside_in_war_mask(f"drm_{sex}_bas_ms", p_rail_steel, f_top=0.66, f_bot=-0.08)
    d7_cr = crest(f"drm_{sex}_bas_cr", 0.056, p_brass, rows=5, cols=15, a0=-0.95, a1=1.75, thick=0.010, host_part=d7_bw)
    items.append(_compile_item(f"drm_{sex}_bastion_visor_helm", "Scrap-Ordinator Hammered Steel Ancestor-Visor Helm", "head", cid,
                               [d7_bw, d7_ms, d7_cr], covers_hair=True, covers_face=True))

    c7_m, c7_ov = pf.forged_cuirass(
        f"drm_{sex}_bas_cuir", p_rail_steel, trim_paint=p_brass,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.024, keel=0.016,
    )
    sl7 = _sleeves(f"drm_{sex}_bas", p_ord_cloth, f_end=0.84)
    _tag_pbr(sl7, pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(c7_m, sl7)
    c7_pts = [c7_m, *_flat(c7_ov(c7_m))]
    nk7 = _safe_neck_ring(f"drm_{sex}_bas_nk", p_brass, [c7_m])
    gor7 = _proud_shawl(f"drm_{sex}_bas_gor", 0.114, p_bone_paste, [c7_m], drop=0.084, clearance=0.0105)
    pld7 = _flat(pf.forged_pauldrons(f"drm_{sex}_bas_pld", p_rail_steel, trim_paint=p_brass, sides=("Left", "Right"), lames=4, haute_piece=False, ease=0.026))
    sh7 = _proud_crossed_sash(f"drm_{sex}_bas_tab", p_voth_sash_tzun, [*c7_pts, gor7], width=0.066, clearance=0.0112)
    _tag_pbr(sh7, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.80)
    bl7 = _proud_belt(f"drm_{sex}_bas_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_voth_sash_tzun, [*c7_pts, gor7, sh7], clearance=0.0108)
    sn7 = _centerline_disc(f"drm_{sex}_bas_sun", core.CHEST + 0.024, 0.028, p_gold, [*c7_pts, gor7, sh7])
    items.append(_compile_item(f"drm_{sex}_bastion_tabard_cuirass", "Hatch-Steel Bastion Cuirass & Blïtrit Purple Ordinator Tabard", "torso", cid,
                               [*c7_pts, *sl7, nk7, gor7, *pld7, sh7, bl7, sn7]))

    items.append(_compile_item(f"drm_{sex}_bastion_gauntlets", "Brass-Trimmed Hatch-Steel Bastion Plate Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"drm_{sex}_bastion_gauntlets", p_rail_steel, p_brass, finger_paint=p_oxblood)))
    tr7 = _trousers(f"drm_{sex}_bastion_tassets", p_ord_cloth)
    _tag_pbr(tr7, pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.48)
    tas7 = _flat(pf.forged_tassets(f"drm_{sex}_bas_tas", p_rail_steel, trim_paint=p_brass, lames=4, ease=0.026))
    items.append(_compile_item(f"drm_{sex}_bastion_tassets", "Hatch-Plate Tassets over Citadel-Quilted Bastion Breeches", "legs", cid, [*tr7, *tas7], legged=True))
    items.append(_compile_item(f"drm_{sex}_bastion_greaves", "Brass-Rimmed Steel Sky-Gate Bastion Greave-Sabatons", "feet", cid,
                               pf.forged_greaves_and_sabatons(f"drm_{sex}_bastion_greaves", p_rail_steel, trim_paint=p_brass, boot_leather_paint=p_oxblood)))
    pd7, mnt7 = _dorsal_pad(f"drm_{sex}_bastion_standard", p_oxblood, host_torso=[c7_m, gor7, bl7])
    mst7 = horn(f"drm_{sex}_bas_mst", [mnt7 + np.array([0.0, 0.032, -0.10]), mnt7 + np.array([0.0, 0.036, 0.42])], 0.012, 0.010, p_brass, n=10, rows=6, rigid_joint="Spine2")
    flg7, _ = _dorsal_box(f"drm_{sex}_bas_flg", mnt7, 0.22, 0.0, 0.18, 0.26, 0.024, p_voth_sash_tzun, sink=-0.020)
    _tag_pbr(flg7, pattern="voth/banner-ordinator", pat_albedo_mix=0.45, pat_normal_mix=0.80)
    fn7 = rosette(f"drm_{sex}_bas_fin", mnt7 + np.array([0.0, 0.038, 0.435]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_gold, n=12, thick=0.009, rigid_joint="Spine2")
    items.append(_compile_item(f"drm_{sex}_bastion_standard", "Sky-Gate Ordinator Citadel Watch-Standard", "back", cid, [*pd7, *_lock_dorsal([mst7, flg7, fn7])]))

    # -------------------------------------------------------------------------------------------------------
    # 8. `drum_sky_gate_watch_captain` (high-fin watch officer in drum-bronze scale & Vothic purple mantle)
    # -------------------------------------------------------------------------------------------------------
    d8_bw = _spherical_skull_dome(f"drm_{sex}_cap_bw", p_drum_bronze, f_brow=0.64, f_low=-0.08, ease=0.0180)
    d8_bd = crown_band(f"drm_{sex}_cap_bd", p_voth_sash_drim, f0=0.61, f1=0.70, ease=0.0205, flare=0.003)
    d8_fins = _radial_fin_brow_totem(f"drm_{sex}_cap", d8_bd, p_gold, n_fins=5, fin_h=0.044)
    items.append(_compile_item(f"drm_{sex}_captain_fin_casque", "Drum-Bronze High-Fin Watch Officer Casque", "head", cid, [d8_bw, d8_bd, *d8_fins], covers_hair=True))

    c8_m, c8_ov = pf.forged_cuirass(
        f"drm_{sex}_cap_cuir", p_bronze_scale, trim_paint=p_gold,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.024, keel=0.015,
    )
    sl8 = _sleeves(f"drm_{sex}_cap", p_porphyry_wool, f_end=0.82)
    _pre_expand_trunk_for_sleeves(c8_m, sl8)
    c8_pts = [c8_m, *_flat(c8_ov(c8_m))]
    nk8 = _safe_neck_ring(f"drm_{sex}_cap_nk", p_gold, [c8_m])
    gor8 = _proud_shawl(f"drm_{sex}_cap_gor", 0.112, p_drum_bronze, [c8_m], drop=0.084, clearance=0.0105)
    pld8 = _flat(pf.forged_pauldrons(f"drm_{sex}_cap_pld", p_bronze_scale, trim_paint=p_gold, sides=("Left", "Right"), lames=3, haute_piece=False, ease=0.025))
    sh8 = _proud_crossed_sash(f"drm_{sex}_cap_sash", p_voth_sash_drim, [*c8_pts, gor8], width=0.058, clearance=0.0110)
    _tag_pbr(sh8, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.80)
    bl8 = _proud_belt(f"drm_{sex}_cap_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_oxblood, [*c8_pts, gor8, sh8], clearance=0.0106)
    pec8 = _vinvolk_fin_pectoral(f"drm_{sex}_cap_pec", core.CHEST + 0.026, p_gold, p_bone_paste, [*c8_pts, gor8, sh8])
    items.append(_compile_item(f"drm_{sex}_captain_scale_cuirass", "Weathered Drum-Bronze Scale Cuirass & Vothic Officer Sash", "torso", cid,
                               [*c8_pts, *sl8, nk8, gor8, *pld8, sh8, bl8, *pec8]))

    items.append(_compile_item(f"drm_{sex}_captain_vambraces", "Drum-Bronze Scale & Leather Sky-Gate Officer Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"drm_{sex}_captain_vambraces", p_bronze_scale, p_gold, finger_paint=p_oxblood)))
    tr8 = _trousers(f"drm_{sex}_captain_breeches", p_porphyry_wool)
    tas8 = _flat(pf.forged_tassets(f"drm_{sex}_cap_tas", p_bronze_scale, trim_paint=p_gold, lames=3, ease=0.025))
    items.append(_compile_item(f"drm_{sex}_captain_breeches", "Drum-Bronze Tassets over Porphyry Sky-Gate Officer Breeches", "legs", cid, [*tr8, *tas8], legged=True))
    items.append(_compile_item(f"drm_{sex}_captain_boots", "Drum-Bronze & Oiled Leather High-Fin Watch Boots", "feet", cid,
                               _boots(f"drm_{sex}_captain_boots", p_soot_iron, p_drum_bronze, cuff_paint=p_voth_sash_drim, top=0.42)))
    cp8 = cape(f"drm_{sex}_cap_mnt", core.KNEE - 0.03, p_voth_sash_drim, span=0.49, ease=0.031, flare=0.082, back_push=0.021)
    _tag_pbr(cp8, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.45, pat_normal_mix=0.80)
    items.append(_compile_item(f"drm_{sex}_captain_mantle", "Imperial Blïtrit Purple & Drum-Bronze Watch Officer Mantle", "back", cid, [cp8]))

    # -------------------------------------------------------------------------------------------------------
    # 9. `hero_drim_client_chief` (`share: 0.0` + `voth_arcologies.arcology_client_chief` — Vothic purple-gold
    #    *khilat* over Ancient louver breastplate)
    # -------------------------------------------------------------------------------------------------------
    d9_cr = crown_band(f"drm_{sex}_chf_circ", p_louver, f0=0.59, f1=0.70, ease=0.0045, flare=0.002, rows=5, n=36)
    d9_jw = _brow_jewel_on_band(f"drm_{sex}_chf_diam", d9_cr, 0.017, p_gold, sides=4, thick=0.008)
    items.append(_compile_item(f"drm_{sex}_chief_fin_crown", "Ancient Louver-Alloy & Solar-Gold Drïm Chieftain Circlet", "head", cid, [d9_cr, d9_jw], covers_hair=False))

    c9_m, c9_ov = pf.forged_cuirass(
        f"drm_{sex}_chf_lvr", p_louver, trim_paint=p_gold,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.023, keel=0.015,
    )
    sl9 = _sleeves(f"drm_{sex}_chf", p_voth_sash_tzun, f_end=0.84)
    _tag_pbr(sl9, pattern="voth/damask-purple-gold", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(c9_m, sl9)
    c9_pts = [c9_m, *_flat(c9_ov(c9_m))]
    nk9 = _safe_neck_ring(f"drm_{sex}_chf_nk", p_gold, [c9_m])
    yk9 = _proud_shawl(f"drm_{sex}_chf_fur", 0.114, p_wolf_fur, [c9_m], drop=0.084, clearance=0.0108)
    pld9 = _flat(pf.forged_pauldrons(f"drm_{sex}_chf_pld", p_louver, trim_paint=p_gold, sides=("Left", "Right"), lames=3, haute_piece=False, ease=0.026))
    sh9 = _proud_crossed_sash(f"drm_{sex}_chf_khilat", p_voth_sash_tzun, [*c9_pts, yk9], width=0.068, clearance=0.0114)
    _tag_pbr(sh9, pattern="voth/damask-purple-gold", pat_albedo_mix=0.22, pat_normal_mix=0.82)
    bl9 = _proud_belt(f"drm_{sex}_chf_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_gold, [*c9_pts, yk9, sh9], clearance=0.0110)
    pec9 = _vinvolk_fin_pectoral(f"drm_{sex}_chf_pec", core.CHEST + 0.026, p_gold, p_louver, [*c9_pts, yk9, sh9])
    items.append(_compile_item(f"drm_{sex}_chief_khilat_cuirass", "Vothic Purple-and-Gold Khilat over Ancient Louver Breastplate", "torso", cid,
                               [*c9_pts, *sl9, nk9, yk9, *pld9, sh9, bl9, *pec9]))

    items.append(_compile_item(f"drm_{sex}_chief_bracers", "Gold-Chased Ancient Louver & Drum-Bronze Chieftain Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"drm_{sex}_chief_bracers", p_louver, p_gold, finger_paint=p_oxblood)))
    tr9 = _trousers(f"drm_{sex}_chief_tassets", p_broker_dolama)
    _tag_pbr(tr9, pattern="voth/damask-purple-gold", pat_albedo_mix=0.45)
    tas9 = _flat(pf.forged_tassets(f"drm_{sex}_chf_tas", p_louver, trim_paint=p_gold, lames=3, ease=0.025))
    items.append(_compile_item(f"drm_{sex}_chief_tassets", "Louver-Alloy Tassets over Court-Hall Damask Breeches", "legs", cid, [*tr9, *tas9], legged=True))
    items.append(_compile_item(f"drm_{sex}_chief_boots", "Gold-Strapped Drum-Bronze & Louver Chieftain Boots", "feet", cid,
                               pf.forged_greaves_and_sabatons(f"drm_{sex}_chief_boots", p_louver, trim_paint=p_gold, boot_leather_paint=p_oxblood)))
    cp9 = cape(f"drm_{sex}_chf_mnt", core.KNEE - 0.02, p_voth_sash_tzun, span=0.51, ease=0.032, flare=0.088, back_push=0.022)
    _tag_pbr(cp9, pattern="voth/damask-purple-gold", pat_albedo_mix=0.52, pat_normal_mix=0.82)
    items.append(_compile_item(f"drm_{sex}_chief_louver_mantle", "Vothic Purple-and-Gold Damask Drïm Client-Chief Mantle", "back", cid, [cp9]))

    # -------------------------------------------------------------------------------------------------------
    # 10. `pc_drum_cauldron_victor` (`share: 0.0` — undefeated Cauldron arena champion in trophy bronze & tyre)
    # -------------------------------------------------------------------------------------------------------
    d10_bw = _spherical_skull_dome(f"drm_{sex}_vic_bw", p_drum_bronze, f_brow=0.64, f_low=-0.08, ease=0.0182)
    d10_rm = crown_band(f"drm_{sex}_vic_rm", p_gold, f0=0.61, f1=0.70, ease=0.0208, flare=0.004)
    d10_cr = crest(f"drm_{sex}_vic_cr", 0.068, p_porphyry_wool, rows=6, cols=15, a0=-0.95, a1=1.80, thick=0.012, host_part=d10_bw)
    items.append(_compile_item(f"drm_{sex}_victor_crest_helm", "Cauldron Arena Trophy Bronze & Porphyry-Crest Champion Casque", "head", cid, [d10_bw, d10_rm, d10_cr], covers_hair=True))

    c10_m, c10_ov = pf.forged_cuirass(
        f"drm_{sex}_vic_cuir", p_drum_bronze, trim_paint=p_tyre_blazon,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.023, keel=0.016,
    )
    sl10 = _sleeves(f"drm_{sex}_vic", p_tyre, f_end=0.50)
    _pre_expand_trunk_for_sleeves(c10_m, sl10)
    c10_pts = [c10_m, *_flat(c10_ov(c10_m))]
    nk10 = _safe_neck_ring(f"drm_{sex}_vic_nk", p_gold, [c10_m])
    pld10 = _flat(pf.forged_pauldrons(f"drm_{sex}_vic_pld", p_drum_bronze, trim_paint=p_gold, sides=("Left",), lames=4, haute_piece=False, ease=0.026))
    sh10 = _proud_crossed_sash(f"drm_{sex}_vic_sash", p_voth_sash_drim, [*c10_pts], width=0.060, clearance=0.0110)
    _tag_pbr(sh10, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.78)
    bl10 = _proud_belt(f"drm_{sex}_vic_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_gold, [*c10_pts, sh10], clearance=0.0108)
    md10 = _centerline_disc(f"drm_{sex}_vic_med", core.WAIST - 0.002, 0.032, p_gold, [*c10_pts, bl10])
    items.append(_compile_item(f"drm_{sex}_victor_arena_harness", "Trophy Drum-Bronze & Cut-Tyre Cauldron Champion Harness", "torso", cid,
                               [*c10_pts, *sl10, nk10, *pld10, sh10, bl10, md10]))

    items.append(_compile_item(f"drm_{sex}_victor_cestus", "Trophy Bronze & Vulcanized-Tyre Cauldron Cestus Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"drm_{sex}_victor_cestus", p_drum_bronze, p_tyre, finger_paint=p_gold)))
    tr10 = _trousers(f"drm_{sex}_victor_subligaculum", p_porphyry_wool)
    tas10 = _flat(pf.forged_tassets(f"drm_{sex}_vic_tas", p_drum_bronze, trim_paint=p_tyre_blazon, lames=3, ease=0.025))
    items.append(_compile_item(f"drm_{sex}_victor_subligaculum", "Trophy Bronze-and-Tyre Gladiator Tassets & Arena Breeches", "legs", cid, [*tr10, *tas10], legged=True))
    items.append(_compile_item(f"drm_{sex}_victor_greaves", "Forged Drum-Bronze & Tyre-Sole Cauldron Champion Greaves", "feet", cid,
                               pf.forged_greaves_and_sabatons(f"drm_{sex}_victor_greaves", p_drum_bronze, trim_paint=p_gold, boot_leather_paint=p_tyre)))
    cp10 = cape(f"drm_{sex}_vic_cp", core.CROTCH - 0.04, p_porphyry_wool, span=0.46, ease=0.030, flare=0.075, back_push=0.020)
    items.append(_compile_item(f"drm_{sex}_victor_cape", "Porphyry-Crimson & Blïtrit Trophy Half-Cape of The Cauldron", "back", cid, [cp10]))

    return items


# ===========================================================================================================
# 4. STANDALONE PEOPLE 2: `arcology_torus` ("Torus Forest-Ring (Rinkvolk)" — 9 M+F Tiers, `trs_{m,f}_*`)
#    Distinct Non-Militarist Breadbasket & 3-Torus Forest-Ring Culture (ZERO Scrap-Vothic Rust / Kaftans!)
# ===========================================================================================================
def build_torus_for_sex(sex: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    cid = "arcology_torus"
    a_h, b_h, up_h, bk_h, left_h = head_frame()

    p_ceramic = P("trs_ceramic_white", 0.02, [
        B("bottom", 0.00, 0.030, "pat_anc_glyph", "trs_cider_gold", "trs_ceramic_white"),
    ], fabric="armor.ancient.hex_weave")
    p_white_silk = P("trs_ceramic_white", 0.03, [
        B("bottom", 0.00, 0.048, "trs_rinkvolk_ringvine", "trs_cider_gold", "trs_ruby_vine"),
    ], panels=[PN(0.24, 0.76, "trs_rinkvolk_ringvine", "trs_cider_gold", "trs_ceramic_white")], fabric="cloth.silk")
    p_cream_linen = P("trs_cream_silk", 0.05, [
        B("bottom", 0.00, 0.040, "trs_rinkvolk_ringvine", "trs_moss_olive", "trs_cream_silk"),
    ], fabric="cloth.linen.sea")
    p_moss_pleat = P("trs_moss_olive", 0.05, [
        B("bottom", 0.00, 0.045, "trs_rinkvolk_ringvine", "trs_cider_gold", "trs_ceramic_white"),
    ], panels=[PN(0.28, 0.72, "trs_rinkvolk_ringvine", "trs_cider_gold", "trs_moss_olive")], fabric="cloth.quilted.channel")
    p_moss_waxed = P("trs_moss_olive", 0.05, [
        B("bottom", 0.00, 0.040, "pat_reed_lattice", "trs_reed_straw", "trs_canopy_deep"),
    ], fabric="cloth.oiled")
    p_canopy_wool = P("trs_canopy_deep", 0.06, [
        B("bottom", 0.00, 0.048, "trs_rinkvolk_ringvine", "trs_cider_gold", "trs_canopy_deep"),
    ], fabric="cloth.wool.fulled")
    p_ruby_apron = P("trs_ruby_vine", 0.05, [
        B("bottom", 0.00, 0.045, "trs_rinkvolk_ringvine", "trs_cider_gold", "trs_ruby_vine"),
    ], panels=[PN(0.20, 0.80, "trs_rinkvolk_ringvine", "trs_cider_gold", "trs_ruby_vine")], fabric="cloth.weave.twill")
    p_cider_gold_cloth = P("trs_cider_gold", 0.04, [
        B("bottom", 0.00, 0.045, "trs_rinkvolk_ringvine", "trs_ruby_vine", "trs_cider_gold"),
    ], fabric="cloth.brocade.damask")
    p_reed = P("trs_reed_straw", 0.06, [
        B("bottom", 0.00, 0.030, "pat_reed_basket", "trs_moss_olive", "trs_reed_straw"),
    ], fabric="straw.reed.plaited")
    p_ash_wood = P("trs_ash_wood", 0.05, fabric="leather.cuir_bouilli")
    p_ash_slats = P("trs_ceramic_white", 0.03, [
        B("bottom", 0.00, 0.032, "solid", "trs_cider_gold", "trs_moss_olive"),
    ], panels=[PN(0.0, 1.0, "trs_ash_ceramic_slats", "trs_cider_gold", "trs_ash_wood")], fabric="armor.lamellar.horn")
    p_buckskin = P("trs_buckskin", 0.06, fabric="leather.buckskin")
    p_brass = P("trs_warm_brass", 0.02, fabric="metal.brass")
    p_gold = P("trs_cider_gold", 0.02, fabric="metal.gold")
    p_prism = P("trs_prism_amber", 0.01, fabric="glass.moonglass.leaded")
    p_discreet_tithe = P("drm_blitrit", 0.04, fabric="cloth.silk")

    # -------------------------------------------------------------------------------------------------------
    # 1. `torus_ring_terracer` (torus-0 crop-terrace cultivator in ceramic-white polymer & moss-olive pleated tunic)
    # -------------------------------------------------------------------------------------------------------
    h1_dm = _spherical_skull_dome(f"trs_{sex}_ter_dm", p_reed, f_brow=0.65, f_low=0.04, ease=0.0176)
    _tag_pbr(h1_dm, pattern="common/basket-coil", pat_albedo_mix=0.35, pat_normal_mix=0.80)
    h1_br = brim(f"trs_{sex}_ter_br", 0.64, 0.056, p_reed, ease=0.0198, droop=0.012)
    h1_bd = crown_band(f"trs_{sex}_ter_bd", p_moss_pleat, f0=0.62, f1=0.70, ease=0.0204, flare=0.003)
    items.append(_compile_item(f"trs_{sex}_terracer_sunhat", "Plaited River-Reed Torus-0 Terrace Cultivator Hat", "head", cid, [h1_dm, h1_br, h1_bd], covers_hair=True))

    tr1 = torso_tube(f"trs_{sex}_ter_tun_b", core.TOP - 0.010, core.WAIST - 0.054, 0.021, p_moss_pleat, n=48, rows=19)
    sl1 = _sleeves(f"trs_{sex}_ter", p_cream_linen, f_end=0.58)
    _pre_expand_trunk_for_sleeves(tr1, sl1)
    nk1 = _safe_neck_ring(f"trs_{sex}_ter_nk", p_ceramic, [tr1])
    yk1 = _proud_shawl(f"trs_{sex}_ter_yk", 0.112, p_ceramic, [tr1], drop=0.084)
    sh1 = _proud_crossed_sash(f"trs_{sex}_ter_bald", p_reed, [tr1, yk1], width=0.048)
    bl1 = _proud_belt(f"trs_{sex}_ter_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_cider_gold_cloth, [tr1, yk1, sh1])
    md1 = _rinkvolk_ring_medallion(f"trs_{sex}_ter", core.WAIST - 0.002, p_brass, p_ruby_apron, [tr1, bl1])
    items.append(_compile_item(f"trs_{sex}_terracer_tunic", "Ceramic-White Yoked & Moss-Olive Pleated Terrace Tunic", "torso", cid, [tr1, *sl1, nk1, yk1, sh1, bl1, *md1]))

    items.append(_compile_item(f"trs_{sex}_terracer_wraps", "Plaited River-Reed & Buckskin Terrace Forearm Wraps", "gloves", cid,
                               _cuff_wraps(f"trs_{sex}_terracer_wraps", p_reed, bangle_paint=p_ceramic)))
    items.append(_compile_item(f"trs_{sex}_terracer_breeches", "Moss-Olive & Cream Linen Crop-Terrace Breeches", "legs", cid,
                               _trousers(f"trs_{sex}_terracer_breeches", p_cream_linen, bag=0.009), legged=True))
    items.append(_compile_item(f"trs_{sex}_terracer_clogs", "Seasoned Orchard-Ash & Oiled Buckskin Terrace Clogs", "feet", cid,
                               _boots(f"trs_{sex}_terracer_clogs", p_ash_wood, p_buckskin, cuff_paint=p_moss_pleat, top=0.30)))
    pd1, mnt1 = _dorsal_pad(f"trs_{sex}_terracer_basket", p_reed, host_torso=[tr1, yk1, bl1])
    bsk1, c_b1 = _dorsal_cylinder(f"trs_{sex}_ter_bsk", mnt1, -0.01, 0.0, 0.102, 0.24, p_reed)
    _tag_pbr(bsk1, pattern="common/basket-coil", pat_albedo_mix=0.35, pat_normal_mix=0.82)
    frt1 = rosette(f"trs_{sex}_ter_frt", c_b1 + np.array([0.0, 0.0, 0.122]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.088, p_cider_gold_cloth, n=14, thick=0.022, rigid_joint="Spine2")
    rng1 = rosette(f"trs_{sex}_ter_rng", c_b1 + np.array([0.0, 0.104, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_ruby_apron, n=16, thick=0.008, rigid_joint="Spine2")
    items.append(_compile_item(f"trs_{sex}_terracer_basket", "Woven Forest-Ring Harvest Basket & Golden Orchard Fruit", "back", cid, [*pd1, *_lock_dorsal([bsk1, frt1, rng1])]))

    # -------------------------------------------------------------------------------------------------------
    # 2. `torus_canopy_graft_tender` (torus-1 orchardist w/ wide plaited river-reed sun-hat & ruby-vine scion apron)
    # -------------------------------------------------------------------------------------------------------
    h2_dm = _spherical_skull_dome(f"trs_{sex}_grf_dm", p_reed, f_brow=0.65, f_low=0.06, ease=0.0176)
    h2_br = brim(f"trs_{sex}_grf_br", 0.65, 0.064, p_reed, ease=0.0200, droop=0.015)
    h2_bd = crown_band(f"trs_{sex}_grf_bd", p_ruby_apron, f0=0.63, f1=0.71, ease=0.0205, flare=0.003)
    items.append(_compile_item(f"trs_{sex}_graft_reed_hat", "Wide Plaited River-Reed Orchardist Sun-Hat w/ Ruby-Vine Band", "head", cid, [h2_dm, h2_br, h2_bd], covers_hair=True))

    tr2 = torso_tube(f"trs_{sex}_grf_smk_b", core.TOP - 0.010, core.WAIST - 0.054, 0.021, p_ruby_apron, n=48, rows=19)
    sl2 = _sleeves(f"trs_{sex}_grf", p_moss_waxed, f_end=0.80)
    _pre_expand_trunk_for_sleeves(tr2, sl2)
    nk2 = _safe_neck_ring(f"trs_{sex}_grf_nk", p_buckskin, [tr2])
    yk2 = _proud_shawl(f"trs_{sex}_grf_yk", 0.112, p_moss_waxed, [tr2], drop=0.086)
    sh2 = _proud_crossed_sash(f"trs_{sex}_grf_sash", p_buckskin, [tr2, yk2], width=0.050)
    bl2 = _proud_belt(f"trs_{sex}_grf_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_ash_wood, [tr2, yk2, sh2])
    md2 = _rinkvolk_ring_medallion(f"trs_{sex}_grf", core.CHEST + 0.028, p_gold, p_ruby_apron, [tr2, yk2, sh2])
    items.append(_compile_item(f"trs_{sex}_graft_apron_smock", "Ruby-Vine Scion Apron & Waxed Moss-Olive Orchardist Smock", "torso", cid, [tr2, *sl2, nk2, yk2, sh2, bl2, *md2]))

    items.append(_compile_item(f"trs_{sex}_graft_cuffs", "Sap-Waxed Buckskin & Brass Orchard-Grafting Cuffs", "gloves", cid,
                               _cuff_wraps(f"trs_{sex}_graft_cuffs", p_buckskin, bangle_paint=p_brass)))
    items.append(_compile_item(f"trs_{sex}_graft_breeches", "Knee-Reinforced Torus-1 Canopy Arborist Breeches", "legs", cid,
                               _trousers(f"trs_{sex}_graft_breeches", p_moss_waxed, bag=0.008), legged=True))
    items.append(_compile_item(f"trs_{sex}_graft_boots", "Coir-and-Buckskin Upper-Torus Truss-Climbing Boots", "feet", cid,
                               _boots(f"trs_{sex}_graft_boots", p_ash_wood, p_buckskin, cuff_paint=p_reed, top=0.35)))
    pd2, mnt2 = _dorsal_pad(f"trs_{sex}_graft_scion_creel", p_buckskin, host_torso=[tr2, yk2, bl2])
    bx2, c_b2 = _dorsal_box(f"trs_{sex}_grf_creel", mnt2, -0.015, 0.0, 0.21, 0.25, 0.105, p_reed)
    _tag_pbr(bx2, pattern="reedlake/reed-lattice", pat_albedo_mix=0.32, pat_normal_mix=0.80)
    rl2 = horn(f"trs_{sex}_grf_roll", [mnt2 + np.array([-0.10, 0.034, 0.13]), mnt2 + np.array([0.10, 0.034, 0.13])], 0.032, 0.032, p_moss_waxed, n=12, rows=5, rigid_joint="Spine2")
    sl_r2 = rosette(f"trs_{sex}_grf_seal", c_b2 + np.array([0.0, 0.056, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_cider_gold_cloth, n=16, thick=0.008, rigid_joint="Spine2")
    items.append(_compile_item(f"trs_{sex}_graft_scion_creel", "Woven-Reed Torus-1 Orchard Scion & Grafting Creel", "back", cid, [*pd2, *_lock_dorsal([bx2, rl2, sl_r2])]))

    # -------------------------------------------------------------------------------------------------------
    # 3. `torus_cider_cellarman` (amber-gold & burgundy coopered press-master w/ leather cask-stave belt)
    # -------------------------------------------------------------------------------------------------------
    h3_cp = _spherical_skull_dome(f"trs_{sex}_cel_cp", p_ruby_apron, f_brow=0.64, f_low=-0.04, ease=0.0176)
    h3_bd = crown_band(f"trs_{sex}_cel_bd", p_cider_gold_cloth, f0=0.61, f1=0.70, ease=0.0204, flare=0.004)
    items.append(_compile_item(f"trs_{sex}_cellar_cap", "Ruby-Burgundy & Harvest-Gold Cider Cooper's Cap", "head", cid, [h3_cp, h3_bd], covers_hair=True))

    tr3 = torso_tube(f"trs_{sex}_cel_jrk_b", core.TOP - 0.010, core.WAIST - 0.054, 0.022, p_cider_gold_cloth, n=48, rows=19)
    sl3 = _sleeves(f"trs_{sex}_cel", p_ruby_apron, f_end=0.74)
    _pre_expand_trunk_for_sleeves(tr3, sl3)
    nk3 = _safe_neck_ring(f"trs_{sex}_cel_nk", p_ash_wood, [tr3])
    yk3 = _proud_shawl(f"trs_{sex}_cel_yk", 0.110, p_ruby_apron, [tr3], drop=0.082)
    sh3 = _proud_crossed_sash(f"trs_{sex}_cel_strap", p_ash_wood, [tr3, yk3], width=0.052)
    bl3 = _proud_belt(f"trs_{sex}_cel_stave", core.WAIST - 0.030, core.WAIST + 0.028, p_ash_wood, [tr3, yk3, sh3], clearance=0.0102)
    bg3 = _centerline_disc(f"trs_{sex}_cel_bung", core.WAIST - 0.001, 0.027, p_brass, [tr3, bl3])
    items.append(_compile_item(f"trs_{sex}_cellar_jerkin", "Amber-Gold & Burgundy Press-Master Tunic w/ Cask-Stave Belt", "torso", cid, [tr3, *sl3, nk3, yk3, sh3, bl3, bg3]))

    items.append(_compile_item(f"trs_{sex}_cellar_gloves", "Cider-Waxed Buckskin & Ash-Cuff Cooperage Gloves", "gloves", cid,
                               _sealed_gloves(f"trs_{sex}_cellar_gloves", p_ash_wood, p_buckskin, finger_paint=p_ruby_apron)))
    items.append(_compile_item(f"trs_{sex}_cellar_breeches", "Ruby-Vine Burgundy Fulled-Wool Cellarman Breeches", "legs", cid,
                               _trousers(f"trs_{sex}_cellar_breeches", p_ruby_apron, bag=0.008), legged=True))
    items.append(_compile_item(f"trs_{sex}_cellar_boots", "Ash-Soled Waxed Leather Cider-Press Boots", "feet", cid,
                               _boots(f"trs_{sex}_cellar_boots", p_ash_wood, p_buckskin, cuff_paint=p_cider_gold_cloth, top=0.36)))
    pd3, mnt3 = _dorsal_pad(f"trs_{sex}_cellar_cask_pack", p_ash_wood, host_torso=[tr3, yk3, bl3])
    keg3, c_k3 = _dorsal_cylinder(f"trs_{sex}_cel_keg", mnt3, 0.0, 0.0, 0.100, 0.25, p_ash_wood)
    bng3 = rosette(f"trs_{sex}_cel_keg_seal", c_k3 + np.array([0.0, 0.104, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_brass, n=16, thick=0.010, rigid_joint="Spine2")
    items.append(_compile_item(f"trs_{sex}_cellar_cask_pack", "Brass-Hooped Seasoned-Ash Torus Cider Keg Pack", "back", cid, [*pd3, *_lock_dorsal([keg3, bng3])]))

    # -------------------------------------------------------------------------------------------------------
    # 4. `torus_chinampa_reed_weaver` (*Tors Rivrh* chinampa & watermill tender in woven rush & waxed green linen)
    # -------------------------------------------------------------------------------------------------------
    h4_ln = _spherical_skull_dome(f"trs_{sex}_wvr_ln", p_reed, f_brow=0.64, f_low=-0.05, ease=0.0176)
    h4_cn = conical_hat(f"trs_{sex}_wvr_cn", p_reed, f_base=0.64, f_top=1.10, r_base=0.25, r_top=0.025, rows=10, n=36)
    _tag_pbr(h4_cn, pattern="reedlake/reed-lattice", pat_albedo_mix=0.35, pat_normal_mix=0.80)
    items.append(_compile_item(f"trs_{sex}_weaver_rush_cone", "Conical Woven Tors-Rivrh Chinampa Rush Hat", "head", cid, [h4_ln, h4_cn], covers_hair=True))

    tr4 = torso_tube(f"trs_{sex}_wvr_smk_b", core.TOP - 0.010, core.WAIST - 0.054, 0.021, p_moss_waxed, n=48, rows=19)
    sl4 = _sleeves(f"trs_{sex}_wvr", p_moss_waxed, f_end=0.56)
    _pre_expand_trunk_for_sleeves(tr4, sl4)
    nk4 = _safe_neck_ring(f"trs_{sex}_wvr_nk", p_ceramic, [tr4])
    yk4 = _proud_shawl(f"trs_{sex}_wvr_yk", 0.112, p_reed, [tr4], drop=0.086)
    _tag_pbr(yk4, pattern="common/basket-coil", pat_albedo_mix=0.35, pat_normal_mix=0.80)
    sh4 = _proud_crossed_sash(f"trs_{sex}_wvr_sash", p_cream_linen, [tr4, yk4], width=0.048)
    bl4 = _proud_belt(f"trs_{sex}_wvr_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_reed, [tr4, yk4, sh4])
    md4 = _rinkvolk_ring_medallion(f"trs_{sex}_wvr", core.WAIST - 0.002, p_ceramic, p_moss_pleat, [tr4, bl4])
    items.append(_compile_item(f"trs_{sex}_weaver_linen_smock", "Woven-Rush & Waxed Green Orchard-Linen Chinampa Smock", "torso", cid, [tr4, *sl4, nk4, yk4, sh4, bl4, *md4]))

    items.append(_compile_item(f"trs_{sex}_weaver_wristlets", "Plaited River-Rush & Waxed Twine Watermill Cuffs", "gloves", cid,
                               _cuff_wraps(f"trs_{sex}_weaver_wristlets", p_reed, bangle_paint=p_brass)))
    items.append(_compile_item(f"trs_{sex}_weaver_leggings", "Water-Shedding Waxed Green Linen Chinampa Trousers", "legs", cid,
                               _trousers(f"trs_{sex}_weaver_leggings", p_moss_waxed, bag=0.006), legged=True))
    items.append(_compile_item(f"trs_{sex}_weaver_waders", "Plaited Rush & Oiled Buckskin River-Wharf Boots", "feet", cid,
                               _boots(f"trs_{sex}_weaver_waders", p_ash_wood, p_reed, cuff_paint=p_moss_waxed, top=0.38)))
    pd4, mnt4 = _dorsal_pad(f"trs_{sex}_weaver_reed_bundle", p_reed, host_torso=[tr4, yk4, bl4])
    shf4_l = horn(f"trs_{sex}_wvr_shL", [mnt4 + np.array([-0.055, 0.042, -0.14]), mnt4 + np.array([-0.045, 0.046, 0.19])], 0.042, 0.036, p_reed, n=12, rows=6, rigid_joint="Spine2")
    shf4_r = horn(f"trs_{sex}_wvr_shR", [mnt4 + np.array([0.055, 0.042, -0.14]), mnt4 + np.array([0.045, 0.046, 0.19])], 0.042, 0.036, p_reed, n=12, rows=6, rigid_joint="Spine2")
    bar4 = horn(f"trs_{sex}_wvr_shuttle", [mnt4 + np.array([-0.10, 0.058, 0.02]), mnt4 + np.array([0.10, 0.058, 0.02])], 0.016, 0.016, p_ash_wood, n=10, rows=5, rigid_joint="Spine2")
    items.append(_compile_item(f"trs_{sex}_weaver_reed_bundle", "Bound Tors-Rivrh Rush Sheaves & Loom Shuttle Pack", "back", cid, [*pd4, *_lock_dorsal([shf4_l, shf4_r, bar4])]))

    # -------------------------------------------------------------------------------------------------------
    # 5. `torus_soleri_pod_artisan` (sunlit ceramic-white & brass terrace-vault mason & seed-keeper)
    # -------------------------------------------------------------------------------------------------------
    h5_cp = _spherical_skull_dome(f"trs_{sex}_art_cp", p_ceramic, f_brow=0.65, f_low=0.02, ease=0.0176)
    h5_bd = crown_band(f"trs_{sex}_art_bd", p_brass, f0=0.62, f1=0.69, ease=0.0204, flare=0.003)
    h5_gg = _outside_in_goggles(f"trs_{sex}_art", p_brass, p_prism)
    items.append(_compile_item(f"trs_{sex}_artisan_ceramic_cap", "Sunlit Ceramic-White & Brass Terrace-Vault Mason Cap", "head", cid, [h5_cp, h5_bd, *h5_gg], covers_hair=True))

    tr5 = torso_tube(f"trs_{sex}_art_tun_b", core.TOP - 0.010, core.WAIST - 0.054, 0.021, p_ceramic, n=48, rows=19)
    sl5 = _sleeves(f"trs_{sex}_art", p_cream_linen, f_end=0.82)
    _pre_expand_trunk_for_sleeves(tr5, sl5)
    nk5 = _safe_neck_ring(f"trs_{sex}_art_nk", p_brass, [tr5])
    yk5 = _proud_shawl(f"trs_{sex}_art_yk", 0.114, p_brass, [tr5], drop=0.082)
    sh5 = _proud_crossed_sash(f"trs_{sex}_art_sash", p_moss_pleat, [tr5, yk5], width=0.050)
    bl5 = _proud_belt(f"trs_{sex}_art_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_brass, [tr5, yk5, sh5])
    md5 = _rinkvolk_ring_medallion(f"trs_{sex}_art", core.CHEST + 0.028, p_brass, p_ceramic, [tr5, yk5, sh5])
    items.append(_compile_item(f"trs_{sex}_artisan_vault_tunic", "Sunlit Ceramic-Polymer & Brass Terrace-Vault Mason Tunic", "torso", cid, [tr5, *sl5, nk5, yk5, sh5, bl5, *md5]))

    items.append(_compile_item(f"trs_{sex}_artisan_gloves", "Ceramic-Cuffed Buckskin Seed-Vault Mason Gloves", "gloves", cid,
                               _sealed_gloves(f"trs_{sex}_artisan_gloves", p_ceramic, p_buckskin, finger_paint=p_brass)))
    items.append(_compile_item(f"trs_{sex}_artisan_trousers", "Sunlit Ceramic-Canvas & Moss-Trimmed Vault Artisan Trousers", "legs", cid,
                               _trousers(f"trs_{sex}_artisan_trousers", p_cream_linen), legged=True))
    items.append(_compile_item(f"trs_{sex}_artisan_boots", "Brass-Buckled Sunlit Buckskin Terrace-Mason Boots", "feet", cid,
                               _boots(f"trs_{sex}_artisan_boots", p_ash_wood, p_buckskin, cuff_paint=p_ceramic, top=0.35)))
    pd5, mnt5 = _dorsal_pad(f"trs_{sex}_artisan_seed_rack", p_buckskin, host_torso=[tr5, yk5, bl5])
    jar5_l, _ = _dorsal_cylinder(f"trs_{sex}_art_jL", mnt5, -0.01, -0.052, 0.048, 0.23, p_ceramic)
    jar5_r, _ = _dorsal_cylinder(f"trs_{sex}_art_jR", mnt5, -0.01, 0.052, 0.048, 0.23, p_ceramic)
    bar5 = horn(f"trs_{sex}_art_bar", [mnt5 + np.array([-0.095, 0.046, 0.11]), mnt5 + np.array([0.095, 0.046, 0.11])], 0.016, 0.016, p_brass, n=10, rows=5, rigid_joint="Spine2")
    items.append(_compile_item(f"trs_{sex}_artisan_seed_rack", "Sunlit Ceramic Seed-Vault Amphorae & Brass Plumb Cradle", "back", cid, [*pd5, *_lock_dorsal([jar5_l, jar5_r, bar5])]))

    # -------------------------------------------------------------------------------------------------------
    # 6. `torus_granary_watchman` (laminated white Ancient polymer & seasoned ash-slat brigandine + kettle-cap
    #    + tiny discreet narrow purple tax-tally cord!)
    # -------------------------------------------------------------------------------------------------------
    h6_bw = _spherical_skull_dome(f"trs_{sex}_wtc_bw", p_ceramic, f_brow=0.64, f_low=-0.08, ease=0.0180)
    h6_br = brim(f"trs_{sex}_wtc_br", 0.63, 0.038, p_ceramic, ease=0.0198, droop=0.010)
    h6_bd = crown_band(f"trs_{sex}_wtc_bd", p_brass, f0=0.61, f1=0.69, ease=0.0206, flare=0.003)
    items.append(_compile_item(f"trs_{sex}_watch_kettle_cap", "Domed Sunlit Ceramic-White Polymer Granary Kettle-Cap", "head", cid, [h6_bw, h6_br, h6_bd], covers_hair=True))

    c6_m, c6_ov = pf.forged_cuirass(
        f"trs_{sex}_wtc_brig", p_ash_slats, trim_paint=p_brass,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.023, keel=0.012,
    )
    sl6 = _sleeves(f"trs_{sex}_wtc", p_moss_waxed, f_end=0.82)
    _pre_expand_trunk_for_sleeves(c6_m, sl6)
    c6_pts = [c6_m, *_flat(c6_ov(c6_m))]
    nk6 = _safe_neck_ring(f"trs_{sex}_wtc_nk", p_ceramic, [c6_m])
    gor6 = _proud_shawl(f"trs_{sex}_wtc_gor", 0.112, p_ceramic, [c6_m], drop=0.082, clearance=0.0105)
    pld6 = _flat(pf.forged_pauldrons(f"trs_{sex}_wtc_pld", p_ceramic, trim_paint=p_brass, sides=("Left", "Right"), lames=2, haute_piece=False, ease=0.025))
    sh6 = _proud_crossed_sash(f"trs_{sex}_wtc_sash", p_moss_pleat, [*c6_pts, gor6], width=0.050, clearance=0.0108)
    bl6 = _proud_belt(f"trs_{sex}_wtc_belt", core.WAIST - 0.028, core.WAIST + 0.024, p_ash_wood, [*c6_pts, gor6, sh6], clearance=0.0105)
    # Tiny discreet narrow tax-tally cord along upper belt rim (the ONLY Vothic tax nod in Torus!)
    crd6 = _proud_belt(f"trs_{sex}_wtc_tally_cord", core.WAIST + 0.016, core.WAIST + 0.028, p_discreet_tithe, [*c6_pts, bl6], clearance=0.0025)
    md6 = _rinkvolk_ring_medallion(f"trs_{sex}_wtc", core.CHEST + 0.026, p_brass, p_ruby_apron, [*c6_pts, gor6, sh6])
    items.append(_compile_item(f"trs_{sex}_watch_slat_brigandine", "Laminated White-Polymer & Seasoned Ash-Slat Granary Brigandine", "torso", cid,
                               [*c6_pts, *sl6, nk6, gor6, *pld6, sh6, bl6, crd6, *md6]))

    items.append(_compile_item(f"trs_{sex}_watch_vambraces", "Ash-Slat & White-Polymer Arbalestier Vambrace Gloves", "gloves", cid,
                               pf.forged_plate_gauntlets(f"trs_{sex}_watch_vambraces", p_ceramic, p_ash_wood, finger_paint=p_buckskin)))
    tr6 = _trousers(f"trs_{sex}_watch_tassets", p_moss_waxed)
    tas6 = _flat(pf.forged_tassets(f"trs_{sex}_wtc_tas", p_ash_slats, trim_paint=p_brass, lames=3, ease=0.025))
    items.append(_compile_item(f"trs_{sex}_watch_tassets", "Ash-Slat Tassets over Moss-Olive Granary Watch Breeches", "legs", cid, [*tr6, *tas6], legged=True))
    items.append(_compile_item(f"trs_{sex}_watch_greaves", "Ceramic-White Polymer & Ash-Strapped Granary Greave-Boots", "feet", cid,
                               _boots(f"trs_{sex}_watch_greaves", p_ash_wood, p_ceramic, cuff_paint=p_brass, top=0.40)))
    pd6, mnt6 = _dorsal_pad(f"trs_{sex}_watch_quiver_pack", p_ash_wood, host_torso=[c6_m, gor6, bl6])
    qv6, _ = _dorsal_cylinder(f"trs_{sex}_wtc_qv", mnt6, 0.0, -0.042, 0.040, 0.26, p_ash_wood)
    bkl6 = rosette(f"trs_{sex}_wtc_bkl", mnt6 + np.array([0.045, 0.042, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.115, p_ceramic, n=18, thick=0.014, rigid_joint="Spine2")
    items.append(_compile_item(f"trs_{sex}_watch_quiver_pack", "Seasoned-Ash Quarrel Quiver & Ceramic Ring-Seal Buckler", "back", cid, [*pd6, *_lock_dorsal([qv6, bkl6])]))

    # -------------------------------------------------------------------------------------------------------
    # 7. `torus_wild_ring_shaman` (torus-2 wild-forest shrine-keeper w/ living braided vine-corona & lantern-prism)
    # -------------------------------------------------------------------------------------------------------
    h7_vn = crown_band(f"trs_{sex}_shm_vn", p_canopy_wool, f0=0.59, f1=0.71, ease=0.0045, flare=0.003, rows=5, n=36)
    h7_br = _brow_jewel_on_band(f"trs_{sex}_shm_berry", h7_vn, 0.016, p_prism, sides=12, thick=0.008)
    _tag_pbr(h7_br, emissive="#f4c95d", emissive_energy=1.3)
    items.append(_compile_item(f"trs_{sex}_shaman_vine_corona", "Living Braided Torus-2 Wild-Vine & Lantern-Prism Corona", "head", cid, [h7_vn, h7_br], covers_hair=False))

    tr7 = torso_tube(f"trs_{sex}_shm_vst_b", core.TOP - 0.010, core.WAIST - 0.054, 0.022, p_cream_linen, n=48, rows=19)
    sl7 = _sleeves(f"trs_{sex}_shm", p_canopy_wool, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr7, sl7)
    nk7 = _safe_neck_ring(f"trs_{sex}_shm_nk", p_canopy_wool, [tr7])
    yk7 = _proud_shawl(f"trs_{sex}_shm_yk", 0.116, p_canopy_wool, [tr7], drop=0.092)
    sh7 = _proud_crossed_sash(f"trs_{sex}_shm_vine", p_ruby_apron, [tr7, yk7], width=0.054)
    bl7 = _proud_belt(f"trs_{sex}_shm_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_reed, [tr7, yk7, sh7])
    pr7 = _rinkvolk_ring_medallion(f"trs_{sex}_shm_prism", core.CHEST + 0.026, p_gold, p_prism, [tr7, yk7, sh7])
    _tag_pbr(pr7[1], emissive="#f4c95d", emissive_energy=1.4)
    items.append(_compile_item(f"trs_{sex}_shaman_vestment", "Wild-Forest Moss & Cream Shrine Vestment w/ Lantern-Prism Pectoral", "torso", cid,
                               [tr7, *sl7, nk7, yk7, sh7, bl7, *pr7]))

    items.append(_compile_item(f"trs_{sex}_shaman_bangles", "Braided Wild-Vine & Sunlit Brass Shrine Wristwraps", "gloves", cid,
                               _cuff_wraps(f"trs_{sex}_shaman_bangles", p_canopy_wool, bangle_paint=p_gold)))
    items.append(_compile_item(f"trs_{sex}_shaman_drape_trousers", "Sunlit Cream & Canopy-Moss Ring-Embroidered Trousers", "legs", cid,
                               _trousers(f"trs_{sex}_shaman_drape_trousers", p_cream_linen, bag=0.010), legged=True))
    items.append(_compile_item(f"trs_{sex}_shaman_moccasins", "Forest-Moss Buckskin & Braided-Reed Shrine Boots", "feet", cid,
                               _boots(f"trs_{sex}_shaman_moccasins", p_ash_wood, p_canopy_wool, cuff_paint=p_reed, top=0.33)))
    cp7 = cape(f"trs_{sex}_shm_mnt", core.KNEE - 0.02, p_canopy_wool, span=0.50, ease=0.031, flare=0.085, back_push=0.021)
    items.append(_compile_item(f"trs_{sex}_shaman_mantle", "Moss-and-Cream Ceremonial Torus-2 Wild-Ring Mantle", "back", cid, [cp7]))

    # -------------------------------------------------------------------------------------------------------
    # 8. `torus_ring_court_elder` (Court hall *Rinkvolk* alderman in ceramic-white & ruby-burgundy ring-stole)
    # -------------------------------------------------------------------------------------------------------
    h8_tq = _spherical_skull_dome(f"trs_{sex}_eld_tq", p_white_silk, f_brow=0.65, f_low=0.02, ease=0.0178)
    h8_bd = crown_band(f"trs_{sex}_eld_bd", p_ruby_apron, f0=0.62, f1=0.71, ease=0.0206, flare=0.004)
    h8_pn = _brow_jewel_on_band(f"trs_{sex}_eld_pin", h8_bd, 0.017, p_gold, sides=16, thick=0.008)
    items.append(_compile_item(f"trs_{sex}_elder_ring_beret", "Sunlit Ceramic-White & Ruby-Burgundy Court Alderman Toque", "head", cid, [h8_tq, h8_bd, h8_pn], covers_hair=True))

    tr8 = torso_tube(f"trs_{sex}_eld_rob_b", core.TOP - 0.010, core.WAIST - 0.054, 0.022, p_white_silk, n=48, rows=20)
    sl8 = _sleeves(f"trs_{sex}_eld", p_white_silk, f_end=0.86)
    _pre_expand_trunk_for_sleeves(tr8, sl8)
    nk8 = _safe_neck_ring(f"trs_{sex}_eld_nk", p_gold, [tr8])
    yk8 = _proud_shawl(f"trs_{sex}_eld_stole_y", 0.118, p_ruby_apron, [tr8], drop=0.094)
    sh8 = _proud_crossed_sash(f"trs_{sex}_eld_stole", p_ruby_apron, [tr8, yk8], width=0.064)
    bl8 = _proud_belt(f"trs_{sex}_eld_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_cider_gold_cloth, [tr8, yk8, sh8])
    md8 = _rinkvolk_ring_medallion(f"trs_{sex}_eld", core.CHEST + 0.026, p_gold, p_ruby_apron, [tr8, yk8, sh8])
    items.append(_compile_item(f"trs_{sex}_elder_stole_robe", "Draped Ceramic-White Tunic & Ruby-Burgundy Ring-Embroidered Stole", "torso", cid,
                               [tr8, *sl8, nk8, yk8, sh8, bl8, *md8]))

    items.append(_compile_item(f"trs_{sex}_elder_cuffs", "Ruby-Burgundy & Harvest-Gold Embroidered Alderman Cuffs", "gloves", cid,
                               _cuff_wraps(f"trs_{sex}_elder_cuffs", p_ruby_apron, bangle_paint=p_gold)))
    items.append(_compile_item(f"trs_{sex}_elder_trousers", "Sunlit Cream-Silk & Burgundy Court-Hall Trousers", "legs", cid,
                               _trousers(f"trs_{sex}_elder_trousers", p_white_silk, bag=0.008), legged=True))
    items.append(_compile_item(f"trs_{sex}_elder_shoes", "Ruby-Leather & Gilt-Brass Ring-Court Alderman Boots", "feet", cid,
                               _boots(f"trs_{sex}_elder_shoes", p_ash_wood, p_ruby_apron, cuff_paint=p_gold, top=0.32)))
    cp8 = cape(f"trs_{sex}_eld_cp", core.KNEE - 0.02, p_ruby_apron, span=0.50, ease=0.031, flare=0.086, back_push=0.021)
    items.append(_compile_item(f"trs_{sex}_elder_cape", "Ruby-Vine Burgundy & Harvest-Gold Court Alderman Cape", "back", cid, [cp8]))

    # -------------------------------------------------------------------------------------------------------
    # 9. `hero_tors_client_chief` (`share: 0.0` — wealthy *Rinkvolk* Lord of the Forest Ring)
    # -------------------------------------------------------------------------------------------------------
    h9_cr = crown_band(f"trs_{sex}_chf_cr", p_gold, f0=0.59, f1=0.71, ease=0.0045, flare=0.003, rows=5, n=36)
    h9_jw = _brow_jewel_on_band(f"trs_{sex}_chf_rng", h9_cr, 0.018, p_ruby_apron, sides=16, thick=0.009)
    items.append(_compile_item(f"trs_{sex}_chief_ring_crown", "Harvest-Gold Forest-Ring & Ruby-Vine Sovereign Circlet", "head", cid, [h9_cr, h9_jw], covers_hair=False))

    c9_m, c9_ov = pf.forged_cuirass(
        f"trs_{sex}_chf_reg", p_white_silk, trim_paint=p_gold,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.022, keel=0.010,
    )
    sl9 = _sleeves(f"trs_{sex}_chf", p_white_silk, f_end=0.86)
    _pre_expand_trunk_for_sleeves(c9_m, sl9)
    c9_pts = [c9_m, *_flat(c9_ov(c9_m))]
    nk9 = _safe_neck_ring(f"trs_{sex}_chf_nk", p_gold, [c9_m])
    yk9 = _proud_shawl(f"trs_{sex}_chf_yk", 0.116, p_cider_gold_cloth, [c9_m], drop=0.088, clearance=0.0108)
    pld9 = _flat(pf.forged_pauldrons(f"trs_{sex}_chf_pld", p_ceramic, trim_paint=p_gold, sides=("Left", "Right"), lames=2, haute_piece=False, ease=0.025))
    sh9 = _proud_crossed_sash(f"trs_{sex}_chf_sash", p_ruby_apron, [*c9_pts, yk9], width=0.064, clearance=0.0112)
    bl9 = _proud_belt(f"trs_{sex}_chf_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_gold, [*c9_pts, yk9, sh9], clearance=0.0108)
    md9 = _rinkvolk_ring_medallion(f"trs_{sex}_chf", core.CHEST + 0.026, p_gold, p_ruby_apron, [*c9_pts, yk9, sh9])
    items.append(_compile_item(f"trs_{sex}_chief_regalia_tunic", "Sunlit White-Silk, Harvest-Gold & Ruby Ring-Vine Lord's Regalia", "torso", cid,
                               [*c9_pts, *sl9, nk9, yk9, *pld9, sh9, bl9, *md9]))

    items.append(_compile_item(f"trs_{sex}_chief_bracers", "Gilt-Brass & Ceramic-White Ring-Chased Lord's Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"trs_{sex}_chief_bracers", p_ceramic, p_gold, finger_paint=p_ruby_apron)))
    tr9 = _trousers(f"trs_{sex}_chief_breeches", p_white_silk)
    tas9 = _flat(pf.forged_tassets(f"trs_{sex}_chf_tas", p_cider_gold_cloth, trim_paint=p_gold, lames=3, ease=0.025))
    items.append(_compile_item(f"trs_{sex}_chief_breeches", "Harvest-Gold Tasseted Sunlit White-Silk Lord's Breeches", "legs", cid, [*tr9, *tas9], legged=True))
    items.append(_compile_item(f"trs_{sex}_chief_boots", "Gilt-Brass & Ruby-Leather Lord of the Forest Ring Boots", "feet", cid,
                               _boots(f"trs_{sex}_chief_boots", p_ash_wood, p_ruby_apron, cuff_paint=p_gold, top=0.42)))
    cp9 = cape(f"trs_{sex}_chf_mnt", core.KNEE - 0.01, p_white_silk, span=0.52, ease=0.032, flare=0.090, back_push=0.022)
    items.append(_compile_item(f"trs_{sex}_chief_mantle", "Sunlit White-Silk, Harvest-Gold & Burgundy Forest-Ring Mantle", "back", cid, [cp9]))

    return items


# ===========================================================================================================
# 5. UMBRELLA `voth_arcologies` BESPOKE CLIENT RUIN-TRIBE & CROWN AUXILIARIES (`5` M+F Tiers, `van_{m,f}_*`)
# ===========================================================================================================
def build_van_auxiliaries_for_sex(sex: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    cid = "voth_arcologies"
    a_h, b_h, up_h, bk_h, left_h = head_frame()

    p_agro_canvas = P("van_agro_canvas", 0.06, [
        B("bottom", 0.00, 0.048, "pat_agro_bandolier", "van_agro_copper", "van_agro_sand"),
    ], fabric="cloth.canvas.duck.army")
    p_agro_bandolier = P("van_agro_sand", 0.05, [
        B("bottom", 0.00, 0.030, "solid", "van_agro_copper", "drm_rail_steel"),
    ], panels=[PN(0.0, 1.0, "pat_agro_bandolier", "van_agro_copper", "van_agro_sand")], fabric="leather.cuir_bouilli")
    p_copper = P("van_agro_copper", 0.03, fabric="metal.bronze")
    p_verdigris = P("van_agro_verdigris", 0.04, fabric="metal.bronze.verdigris")
    p_steel = P("drm_rail_steel", 0.03, fabric="metal.steel.brushed")
    p_buckskin = P("trs_buckskin", 0.06, fabric="leather.buckskin")
    p_oxblood = P("drm_oxblood_leather", 0.05, fabric="leather.cuir_bouilli")

    p_rattan = P("trs_reed_straw", 0.06, fabric="straw.reed.plaited")
    p_tapa = P("van_tapa_bark", 0.06, [
        B("bottom", 0.00, 0.050, "pat_isl_tapa", "drm_ash_white", "drm_blitrit"),
    ], panels=[PN(0.0, 1.0, "pat_isl_tapa", "drm_soot_iron", "van_tapa_bark")], fabric="cloth.bark.tapa")
    p_ikat = P("van_ikat_indigo", 0.06, [
        B("bottom", 0.00, 0.055, "pat_isl_ikat", "van_ikat_madder", "van_tapa_bark"),
    ], panels=[PN(0.0, 1.0, "pat_isl_ikat", "van_tapa_bark", "van_ikat_indigo")], fabric="cloth.bark.tapa")
    p_royal_ikat = P("van_ikat_indigo", 0.04, [
        B("bottom", 0.00, 0.060, "pat_isl_kowhai", "drm_tzun_gold", "van_ikat_madder"),
    ], panels=[PN(0.0, 1.0, "pat_isl_ikat", "drm_tzun_gold", "van_ikat_indigo")], fabric="cloth.silk")
    p_bronze_scale = P("drm_citadel_brass", 0.03, [
        B("bottom", 0.00, 0.032, "solid", "drm_tzun_gold", "drm_blitrit"),
    ], fabric="armor.lamellar.bronze")
    p_gold = P("drm_tzun_gold", 0.02, fabric="metal.gold")
    p_brass = P("drm_citadel_brass", 0.02, fabric="metal.brass")
    p_nacre = P("van_nacre_shell", 0.01, fabric="shell.nacre")
    p_bone = P("drm_bone_paste", 0.02, fabric="ceramic.mask.porcelain")

    p_aux_sash_isl = P("drm_blitrit", 0.05, [
        B("bottom", 0.00, 0.024, "solid", "drm_tzun_gold", "drm_blitrit"),
    ], panels=[PN(0.05, 0.95, "drm_vothic_sash:hetanini_._voth", "drm_tzun_gold", "drm_blitrit")], fabric="cloth.brocade.damask")
    p_aux_sash_voth = P("drm_blitrit", 0.05, [
        B("bottom", 0.00, 0.024, "solid", "drm_tzun_gold", "drm_blitrit"),
    ], panels=[PN(0.05, 0.95, "drm_vothic_sash:voth_._tzun", "drm_tzun_gold", "drm_blitrit")], fabric="cloth.silk.golden_cable")

    p_scy_lamellar = P("van_scyvoi_ebon", 0.04, [
        B("bottom", 0.00, 0.040, "pat_scy_lamellar", "drm_tzun_gold", "van_scyvoi_ebon"),
    ], panels=[PN(0.0, 1.0, "pat_scy_lamellar", "drm_citadel_brass", "van_scyvoi_ebon")], fabric="armor.lamellar.rawhide")
    p_scy_tamga = P("van_scyvoi_felt", 0.06, [
        B("bottom", 0.00, 0.050, "pat_scy_tamga", "drm_ash_white", "van_scyvoi_felt"),
    ], panels=[PN(0.0, 1.0, "pat_scy_tamga", "van_scyvoi_ebon", "van_scyvoi_felt")], fabric="cloth.felt.boiled")
    p_wolf_fur = P("van_wolf_fur", 0.06, fabric="fur.wolf")

    # -------------------------------------------------------------------------------------------------------
    # 1. `agropolitan_scrap_factor` (`region: "agropolis"` — free semi-nomadic Agropolis ruin scrap-merchants)
    # -------------------------------------------------------------------------------------------------------
    a1_tb = _spherical_skull_dome(f"van_{sex}_agr_tb", p_agro_canvas, f_brow=0.64, f_low=-0.07, ease=0.0182)
    a1_bd = crown_band(f"van_{sex}_agr_bd", p_agro_bandolier, f0=0.60, f1=0.71, ease=0.0210, flare=0.005)
    a1_gg = _outside_in_goggles(f"van_{sex}_agr", p_copper, p_verdigris)
    items.append(_compile_item(f"van_{sex}_agro_goggle_wrap", "Sun-Bleached Agropolis Caravan Wrap & Copper Ruin-Goggles", "head", cid, [a1_tb, a1_bd, *a1_gg], covers_hair=True))

    tr1 = torso_tube(f"van_{sex}_agr_ct_b", core.TOP - 0.010, core.WAIST - 0.054, 0.022, p_agro_canvas, n=48, rows=20)
    sl1 = _sleeves(f"van_{sex}_agr", p_agro_canvas, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr1, sl1)
    nk1 = _safe_neck_ring(f"van_{sex}_agr_nk", p_copper, [tr1])
    yk1 = _proud_shawl(f"van_{sex}_agr_yk", 0.114, p_verdigris, [tr1], drop=0.086)
    sh1 = _proud_crossed_sash(f"van_{sex}_agr_band", p_agro_bandolier, [tr1, yk1], width=0.060)
    _tag_pbr(sh1, pattern="bandits/desert-bandolier-mudcloth", pat_albedo_mix=0.45, pat_normal_mix=0.80)
    bl1 = _proud_belt(f"van_{sex}_agr_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_copper, [tr1, yk1, sh1])
    gg1 = _centerline_disc(f"van_{sex}_agr_gauge", core.CHEST + 0.028, 0.026, p_steel, [tr1, yk1, sh1])
    items.append(_compile_item(f"van_{sex}_agro_bandolier_coat", "Sun-Bleached Caravan Canvas Coat & Copper/Steel Gauge Bandolier", "torso", cid,
                               [tr1, *sl1, nk1, yk1, sh1, bl1, gg1]))

    items.append(_compile_item(f"van_{sex}_agro_gloves", "Copper-Riveted Buckskin & Brushed-Steel Salvage Factor Gloves", "gloves", cid,
                               _sealed_gloves(f"van_{sex}_agro_gloves", p_steel, p_buckskin, finger_paint=p_copper)))
    items.append(_compile_item(f"van_{sex}_agro_trousers", "Sun-Bleached Duck-Canvas Agropolis Caravan Trousers", "legs", cid,
                               _trousers(f"van_{sex}_agro_trousers", p_agro_canvas, bag=0.009), legged=True))
    items.append(_compile_item(f"van_{sex}_agro_boots", "Copper-Buckled Dryland Ruin-Marcher Boots", "feet", cid,
                               _boots(f"van_{sex}_agro_boots", p_oxblood, p_buckskin, cuff_paint=p_copper, top=0.38)))
    pd1, mnt1 = _dorsal_pad(f"van_{sex}_agro_scale_pack", p_agro_bandolier, host_torso=[tr1, yk1, bl1])
    bx1, c_b1 = _dorsal_box(f"van_{sex}_agr_chest", mnt1, -0.015, 0.0, 0.21, 0.24, 0.10, p_agro_canvas)
    bm1 = horn(f"van_{sex}_agr_beam", [mnt1 + np.array([-0.15, 0.042, 0.13]), mnt1 + np.array([0.15, 0.042, 0.13])], 0.014, 0.014, p_copper, n=10, rows=5, rigid_joint="Spine2")
    pan1_l = rosette(f"van_{sex}_agr_panL", mnt1 + np.array([-0.145, 0.048, 0.08]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_brass, n=14, thick=0.008, rigid_joint="Spine2")
    pan1_r = rosette(f"van_{sex}_agr_panR", mnt1 + np.array([0.145, 0.048, 0.08]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_brass, n=14, thick=0.008, rigid_joint="Spine2")
    sl_a1 = rosette(f"van_{sex}_agr_core", c_b1 + np.array([0.0, 0.054, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_verdigris, n=12, thick=0.009, rigid_joint="Spine2")
    items.append(_compile_item(f"van_{sex}_agro_scale_pack", "Agropolis Salvage Chest & Copper Scale-Beam Mantle-Rig", "back", cid,
                               [*pd1, *_lock_dorsal([bx1, bm1, pan1_l, pan1_r, sl_a1])]))

    # -------------------------------------------------------------------------------------------------------
    # 2. `aux_islander_marine` (`region: "crown_auxiliary"` — Hetānini *tapa* & *ikat* + Vothic brass gorget)
    # -------------------------------------------------------------------------------------------------------
    a2_bw = _spherical_skull_dome(f"van_{sex}_isl_bw", p_rattan, f_brow=0.64, f_low=-0.08, ease=0.0180)
    a2_bd = crown_band(f"van_{sex}_isl_bd", p_aux_sash_isl, f0=0.60, f1=0.69, ease=0.0205, flare=0.003)
    a2_cr = crest(f"van_{sex}_isl_cr", 0.052, p_rattan, rows=5, cols=13, a0=-0.9, a1=1.7, thick=0.011, host_part=a2_bw)
    a2_tsk_l = horn(f"van_{sex}_isl_tskL", [a_h + (b_h - a_h) * 0.63 + left_h * 0.090 - bk_h * 0.04, a_h + (b_h - a_h) * 0.72 + left_h * 0.105 - bk_h * 0.085], 0.009, 0.003, p_bone, n=8, rows=5, rigid_joint="Head")
    a2_tsk_r = horn(f"van_{sex}_isl_tskR", [a_h + (b_h - a_h) * 0.63 - left_h * 0.090 - bk_h * 0.04, a_h + (b_h - a_h) * 0.72 - left_h * 0.105 - bk_h * 0.085], 0.009, 0.003, p_bone, n=8, rows=5, rigid_joint="Head")
    items.append(_compile_item(f"van_{sex}_isl_rattan_casque", "Hetānini Woven Rattan & Boar-Tusk Casque w/ Vothic Band", "head", cid,
                               [a2_bw, a2_bd, a2_cr, a2_tsk_l, a2_tsk_r], covers_hair=True))

    tr2 = torso_tube(f"van_{sex}_isl_crs_b", core.TOP - 0.010, core.WAIST - 0.054, 0.022, p_tapa, n=48, rows=19)
    _tag_pbr(tr2, pattern="islander/hukoa-tapa-bark", pat_albedo_mix=0.52, pat_normal_mix=0.80)
    sl2 = _sleeves(f"van_{sex}_isl", p_ikat, f_end=0.52)
    _tag_pbr(sl2, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.62)
    _pre_expand_trunk_for_sleeves(tr2, sl2)
    nk2 = _safe_neck_ring(f"van_{sex}_isl_nk", p_aux_sash_isl, [tr2])
    gor2 = _proud_shawl(f"van_{sex}_isl_gor", 0.110, p_brass, [tr2], drop=0.084, clearance=0.0102)
    sh2 = _proud_crossed_sash(f"van_{sex}_isl_sash", p_aux_sash_isl, [tr2, gor2], width=0.056)
    _tag_pbr(sh2, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.78)
    bl2 = _proud_belt(f"van_{sex}_isl_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_aux_sash_isl, [tr2, gor2, sh2])
    dm2 = _centerline_disc(f"van_{sex}_isl_diam", core.CHEST + 0.026, 0.028, p_nacre, [tr2, gor2, sh2], sides=4)
    items.append(_compile_item(f"van_{sex}_isl_tapa_corslet", "Sikau Tapa & Ikat Corslet w/ Vothic Brass Diamond Gorget", "torso", cid,
                               [tr2, *sl2, nk2, gor2, sh2, bl2, dm2]))

    items.append(_compile_item(f"van_{sex}_isl_wristguards", "Braided Coconut-Coir & Brass Bireme Marine Wrist-Guards", "gloves", cid,
                               _cuff_wraps(f"van_{sex}_isl_wristguards", p_rattan, bangle_paint=p_brass)))
    lg2 = _trousers(f"van_{sex}_isl_ikat_kilt", p_tapa, bag=0.008)
    tas2 = _flat(pf.forged_tassets(f"van_{sex}_isl_tas", p_ikat, trim_paint=p_brass, lames=3, ease=0.025))
    _tag_pbr(tas2, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.65)
    items.append(_compile_item(f"van_{sex}_isl_ikat_kilt", "Hinggi-Ikat Mariner Tassets & Tapa Deck-Breeches", "legs", cid, [*lg2, *tas2], legged=True))
    items.append(_compile_item(f"van_{sex}_isl_deck_boots", "Braided Coir & Brine-Waxed Leather Bireme Deck-Wraps", "feet", cid,
                               _boots(f"van_{sex}_isl_deck_boots", p_oxblood, p_rattan, cuff_paint=p_aux_sash_isl, top=0.28)))
    pd2, mnt2 = _dorsal_pad(f"van_{sex}_isl_hook_quiver", p_rattan, host_torso=[tr2, gor2, bl2])
    qv2, _ = _dorsal_cylinder(f"van_{sex}_isl_qv", mnt2, -0.01, -0.036, 0.042, 0.25, p_tapa)
    pl2 = horn(f"van_{sex}_isl_pl", [mnt2 + np.array([0.040, 0.040, -0.11]), mnt2 + np.array([0.040, 0.044, 0.25])], 0.012, 0.010, p_oxblood, n=8, rows=6, rigid_joint="Spine2")
    hk2 = horn(f"van_{sex}_isl_hk", [mnt2 + np.array([0.040, 0.044, 0.24]), mnt2 + np.array([0.090, 0.048, 0.26]), mnt2 + np.array([0.095, 0.048, 0.19])], 0.010, 0.003, p_bone, n=8, rows=6, rigid_joint="Spine2")
    items.append(_compile_item(f"van_{sex}_isl_hook_quiver", "Outrigger Boarding-Hook & Woven Tapa Quiver", "back", cid, [*pd2, *_lock_dorsal([qv2, pl2, hk2])]))

    # -------------------------------------------------------------------------------------------------------
    # 3. `aux_hetanini_boarding_captain` (`region: "crown_auxiliary"` — quality-passed 1K PBR, 0 Head weights!)
    # -------------------------------------------------------------------------------------------------------
    a3_bw = _spherical_skull_dome(f"van_{sex}_het_bw", p_bronze_scale, f_brow=0.64, f_low=-0.07, ease=0.0180)
    a3_rm = crown_band(f"van_{sex}_het_rm", p_ikat, f0=0.61, f1=0.71, ease=0.0206, flare=0.004)
    _tag_pbr(a3_rm, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.68)
    a3_cr = crest(f"van_{sex}_het_cr", 0.060, p_aux_sash_voth, rows=5, cols=15, a0=-0.9, a1=1.75, thick=0.011, host_part=a3_bw)
    a3_kp = rosette(f"van_{sex}_het_kap", (a_h + (b_h - a_h) * 0.67) - bk_h * 0.118, -bk_h, left_h, 0.019, p_nacre, n=14, thick=0.009, rigid_joint="Head")
    items.append(_compile_item(f"van_{sex}_hetanini_crest_helm", "Bronze & Pearl-Kapkap Hetānini Boarding Captain Casque", "head", cid, [a3_bw, a3_rm, a3_cr, a3_kp], covers_hair=True))

    c3_m, c3_ov = pf.forged_cuirass(
        f"van_{sex}_het_cuir", p_bronze_scale, trim_paint=p_gold,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.023, keel=0.015,
    )
    sl3 = _sleeves(f"van_{sex}_het", p_ikat, f_end=0.68)
    _tag_pbr(sl3, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.68)
    _pre_expand_trunk_for_sleeves(c3_m, sl3)
    c3_pts = [c3_m, *_flat(c3_ov(c3_m))]
    nk3 = _safe_neck_ring(f"van_{sex}_het_nk", p_aux_sash_voth, [c3_m])
    gor3 = _proud_shawl(f"van_{sex}_het_gor", 0.112, p_tapa, [c3_m], drop=0.084, clearance=0.0105)
    _tag_pbr(gor3, pattern="islander/hukoa-tapa-bark", pat_albedo_mix=0.62)
    sh3 = _proud_crossed_sash(f"van_{sex}_het_sash", p_aux_sash_voth, [*c3_pts, gor3], width=0.058, clearance=0.0110)
    _tag_pbr(sh3, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.18, pat_normal_mix=0.80)
    bl3 = _proud_belt(f"van_{sex}_het_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_gold, [*c3_pts, gor3, sh3], clearance=0.0106)
    kp3 = _centerline_disc(f"van_{sex}_het_chest_kap", core.CHEST + 0.026, 0.030, p_nacre, [*c3_pts, gor3, sh3])
    items.append(_compile_item(f"van_{sex}_hetanini_corslet", "Bronze-Scale & Kapkap Boarding Corslet w/ Vothic Crown Sash", "torso", cid,
                               [*c3_pts, *sl3, nk3, gor3, sh3, bl3, kp3]))

    items.append(_compile_item(f"van_{sex}_hetanini_vambraces", "Bronze-Splint & Rayskin Bireme Captain Vambrace Gloves", "gloves", cid,
                               pf.forged_plate_gauntlets(f"van_{sex}_hetanini_vambraces", p_bronze_scale, p_gold, finger_paint=p_oxblood)))
    lg3 = _trousers(f"van_{sex}_hetanini_ikat_breeches", p_ikat, bag=0.008)
    _tag_pbr(lg3, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.68)
    tas3 = _flat(pf.forged_tassets(f"van_{sex}_het_tas", p_bronze_scale, trim_paint=p_gold, lames=3, ease=0.025))
    items.append(_compile_item(f"van_{sex}_hetanini_ikat_breeches", "Bronze-Tasseted Hinggi-Ikat Marine Captain Breeches", "legs", cid, [*lg3, *tas3], legged=True))
    items.append(_compile_item(f"van_{sex}_hetanini_greaves", "Brine-Waxed Bronze & Blïtrit-Cuffed Boarding Greave-Boots", "feet", cid,
                               _boots(f"van_{sex}_hetanini_greaves", p_oxblood, p_bronze_scale, cuff_paint=p_aux_sash_voth, top=0.40)))
    cp3 = cape(f"van_{sex}_het_clk", core.KNEE - 0.04, p_aux_sash_voth, span=0.50, ease=0.032, flare=0.085, back_push=0.022)
    _tag_pbr(cp3, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.48, pat_normal_mix=0.80)
    items.append(_compile_item(f"van_{sex}_hetanini_grapnel_cloak", "Imperial Blïtrit & Solar-Gold Crown Auxiliary Sea-Cloak", "back", cid, [cp3]))

    # -------------------------------------------------------------------------------------------------------
    # 4. `aux_scyvoi_outrider` (`region: "crown_auxiliary"` — Sinsun ebon rawhide lamellar & fur *malakhai*
    #    + ash-white diamond cockade & purple-gold *khilat* shawl)
    # -------------------------------------------------------------------------------------------------------
    a4_np = _spherical_skull_dome(f"van_{sex}_scy_np", p_wolf_fur, f_brow=0.63, f_low=-0.08, ease=0.0178)
    a4_cn = tower_hat(f"van_{sex}_scy_cn", 0.18, lambda u: max(0.10, 1.0 - 0.82 * (u ** 1.15)), p_scy_tamga, f=0.63, ease=0.0195, rows=11, n=36)
    _tag_pbr(a4_cn, pattern="scyvoi/borunsa-tamga-felt", pat_albedo_mix=0.52, pat_normal_mix=0.78)
    a4_fb = crown_band(f"van_{sex}_scy_fb", p_wolf_fur, f0=0.60, f1=0.71, ease=0.0212, flare=0.006, rows=5, n=36)
    a4_ck = rosette(f"van_{sex}_scy_ck", (a_h + (b_h - a_h) * 0.66) - bk_h * 0.122, -bk_h, left_h, 0.022, p_bone, n=4, thick=0.010, rigid_joint="Head")
    items.append(_compile_item(f"van_{sex}_scyvoi_malakhai", "Sinsun Wolf-Fur Malakhai w/ Ash-White Vothic Diamond Cockade", "head", cid,
                               [a4_np, a4_cn, a4_fb, a4_ck], covers_hair=True))

    c4_m, c4_ov = pf.forged_cuirass(
        f"van_{sex}_scy_lam", p_scy_lamellar, trim_paint=p_gold,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.024, keel=0.014,
    )
    _tag_pbr(c4_m, pattern="scyvoi/ebon-salvage-lamellar", pat_albedo_mix=0.45, pat_normal_mix=0.82)
    sl4 = _sleeves(f"van_{sex}_scy", p_scy_tamga, f_end=0.84)
    _tag_pbr(sl4, pattern="scyvoi/borunsa-tamga-felt", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(c4_m, sl4)
    c4_pts = [c4_m, *_flat(c4_ov(c4_m))]
    nk4 = _safe_neck_ring(f"van_{sex}_scy_nk", p_wolf_fur, [c4_m])
    yk4 = _proud_shawl(f"van_{sex}_scy_fur", 0.114, p_wolf_fur, [c4_m], drop=0.086, clearance=0.0106)
    pld4 = _flat(pf.forged_pauldrons(f"van_{sex}_scy_pld", p_scy_lamellar, trim_paint=p_gold, sides=("Left",), lames=3, haute_piece=False, ease=0.025))
    sh4 = _proud_crossed_sash(f"van_{sex}_scy_khilat", p_aux_sash_voth, [*c4_pts, yk4], width=0.068, clearance=0.0112)
    _tag_pbr(sh4, pattern="voth/damask-purple-gold", pat_albedo_mix=0.22, pat_normal_mix=0.82)
    bl4 = _proud_belt(f"van_{sex}_scy_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_aux_sash_voth, [*c4_pts, yk4, sh4], clearance=0.0108)
    bkl4 = _centerline_disc(f"van_{sex}_scy_bkl", core.WAIST - 0.002, 0.028, p_gold, [*c4_pts, bl4])
    items.append(_compile_item(f"van_{sex}_scyvoi_lamellar", "Sinsun Ebon Rawhide Lamellar & Vothic Purple-Gold Khilat Shawl", "torso", cid,
                               [*c4_pts, *sl4, nk4, yk4, *pld4, sh4, bl4, bkl4]))

    items.append(_compile_item(f"van_{sex}_scyvoi_bracers", "Ebon Rawhide & Brass Steppe Outrider Archer Gloves", "gloves", cid,
                               _sealed_gloves(f"van_{sex}_scyvoi_bracers", p_scy_lamellar, p_oxblood, finger_paint=p_brass)))
    lg4 = _trousers(f"van_{sex}_scyvoi_trousers", p_scy_tamga)
    tas4 = _flat(pf.forged_tassets(f"van_{sex}_scy_tas", p_scy_lamellar, trim_paint=p_brass, lames=2, ease=0.025))
    items.append(_compile_item(f"van_{sex}_scyvoi_trousers", "Borunsa Tamga-Felt & Ebon-Lamellar Outrider Trousers", "legs", cid, [*lg4, *tas4], legged=True))
    items.append(_compile_item(f"van_{sex}_scyvoi_boots", "Wolf-Fur-Cuffed Scyvoi Felt-and-Leather Riding Boots", "feet", cid,
                               _boots(f"van_{sex}_scyvoi_boots", p_oxblood, p_scy_tamga, cuff_paint=p_wolf_fur, top=0.44)))
    pd4, mnt4 = _dorsal_pad(f"van_{sex}_scyvoi_gorytos", p_scy_tamga, host_torso=[c4_m, yk4, bl4])
    gor_bx4, _ = _dorsal_box(f"van_{sex}_scy_gor", mnt4, -0.01, -0.032, 0.12, 0.25, 0.075, p_scy_tamga)
    btp4 = horn(f"van_{sex}_scy_bowtip", [mnt4 + np.array([-0.032, 0.044, 0.11]), mnt4 + np.array([-0.062, 0.048, 0.21]), mnt4 + np.array([-0.022, 0.050, 0.28])], 0.013, 0.004, p_bone, n=8, rows=6, rigid_joint="Spine2")
    gd4 = horn(f"van_{sex}_scy_goad", [mnt4 + np.array([0.050, 0.038, -0.12]), mnt4 + np.array([0.062, 0.042, 0.24])], 0.010, 0.008, p_brass, n=8, rows=5, rigid_joint="Spine2")
    items.append(_compile_item(f"van_{sex}_scyvoi_gorytos", "Curved Sinsun Gorytos Bowcase & Lizard-Goad Quiver", "back", cid, [*pd4, *_lock_dorsal([gor_bx4, btp4, gd4])]))

    # -------------------------------------------------------------------------------------------------------
    # 5. `hero_exiled_king_of_hetanini` (`share: 0.0` — pearl-shell *kapkap* crown, indigo-crimson royal *ikat*
    #    & Vothic exile torque)
    # -------------------------------------------------------------------------------------------------------
    a5_cr = crown_band(f"van_{sex}_hkg_cr", p_gold, f0=0.59, f1=0.71, ease=0.0045, flare=0.003, rows=5, n=36)
    a5_kp = _brow_jewel_on_band(f"van_{sex}_hkg_kap", a5_cr, 0.022, p_nacre, sides=16, thick=0.009)
    items.append(_compile_item(f"van_{sex}_hetking_kapkap_crown", "Pearl-Shell Kapkap & Mamuli-Gold Crown of Exiled Hetānini", "head", cid, [a5_cr, a5_kp], covers_hair=False))

    c5_m, c5_ov = pf.forged_cuirass(
        f"van_{sex}_hkg_cuir", p_bronze_scale, trim_paint=p_gold,
        style="musculata", z_top=core.TOP - 0.012, z_bot=core.WAIST - 0.048, ease=0.023, keel=0.015,
    )
    sl5 = _sleeves(f"van_{sex}_hkg", p_royal_ikat, f_end=0.84)
    _tag_pbr(sl5, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.65)
    _pre_expand_trunk_for_sleeves(c5_m, sl5)
    c5_pts = [c5_m, *_flat(c5_ov(c5_m))]
    nk5 = _safe_neck_ring(f"van_{sex}_hkg_trq_nk", p_gold, [c5_m])
    trq5 = _proud_shawl(f"van_{sex}_hkg_torque", 0.116, p_gold, [c5_m], drop=0.088, clearance=0.0108)
    pld5 = _flat(pf.forged_pauldrons(f"van_{sex}_hkg_pld", p_bronze_scale, trim_paint=p_gold, sides=("Left", "Right"), lames=3, haute_piece=False, ease=0.026))
    sh5 = _proud_crossed_sash(f"van_{sex}_hkg_sash", p_aux_sash_voth, [*c5_pts, trq5], width=0.064, clearance=0.0112)
    _tag_pbr(sh5, pattern="voth/damask-purple-gold", pat_albedo_mix=0.22, pat_normal_mix=0.82)
    bl5 = _proud_belt(f"van_{sex}_hkg_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_gold, [*c5_pts, trq5, sh5], clearance=0.0108)
    kp5 = _centerline_disc(f"van_{sex}_hkg_pect", core.CHEST + 0.026, 0.032, p_nacre, [*c5_pts, trq5, sh5], sides=18)
    items.append(_compile_item(f"van_{sex}_hetking_royal_corslet", "Royal Hinggi-Ikat, Bronze Corslet & Vothic Exile Torque", "torso", cid,
                               [*c5_pts, *sl5, nk5, trq5, *pld5, sh5, bl5, kp5]))

    items.append(_compile_item(f"van_{sex}_hetking_vambraces", "Gold-and-Nacre Inlaid Royal Hetānini Vambrace Gauntlets", "gloves", cid,
                               pf.forged_plate_gauntlets(f"van_{sex}_hetking_vambraces", p_bronze_scale, p_gold, finger_paint=p_nacre)))
    lg5 = _trousers(f"van_{sex}_hetking_ikat_tassets", p_royal_ikat, bag=0.008)
    _tag_pbr(lg5, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.68)
    tas5 = _flat(pf.forged_tassets(f"van_{sex}_hkg_tas", p_bronze_scale, trim_paint=p_gold, lames=3, ease=0.025))
    items.append(_compile_item(f"van_{sex}_hetking_ikat_tassets", "Gold-Tasseted Royal Indigo-Crimson Hinggi-Ikat Breeches", "legs", cid, [*lg5, *tas5], legged=True))
    items.append(_compile_item(f"van_{sex}_hetking_greaves", "Gold-Chased Bronze & Pearl-Buckled Royal Exile Greave-Boots", "feet", cid,
                               pf.forged_greaves_and_sabatons(f"van_{sex}_hetking_greaves", p_bronze_scale, trim_paint=p_gold, boot_leather_paint=p_oxblood)))
    cp5 = cape(f"van_{sex}_hkg_mnt", core.KNEE - 0.02, p_royal_ikat, span=0.52, ease=0.032, flare=0.090, back_push=0.022)
    _tag_pbr(cp5, pattern="islander/kowhaiwhai", pat_albedo_mix=0.45, pat_normal_mix=0.80)
    items.append(_compile_item(f"van_{sex}_hetking_mantle", "Royal Indigo-Crimson Ikat & Blïtrit-Gold Exile King Mantle", "back", cid, [cp5]))

    return items


# ===========================================================================================================
# 6. PARALLEL SHARD RUNNER (`ProcessPoolExecutor(max_workers=6)`)
# ===========================================================================================================
def _run_compile_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], float]:
    t_s = time.perf_counter()
    with arcology_motif_scope():
        if shard_id == "drm_m":
            set_body("mpfb_male")
            res = build_drum_for_sex("m")
        elif shard_id == "drm_f":
            set_body("mpfb_female")
            res = build_drum_for_sex("f")
        elif shard_id == "trs_m":
            set_body("mpfb_male")
            res = build_torus_for_sex("m")
        elif shard_id == "trs_f":
            set_body("mpfb_female")
            res = build_torus_for_sex("f")
        elif shard_id == "van_m":
            set_body("mpfb_male")
            res = build_van_auxiliaries_for_sex("m")
        elif shard_id == "van_f":
            set_body("mpfb_female")
            res = build_van_auxiliaries_for_sex("f")
        else:
            raise ValueError(f"Unknown shard_id={shard_id!r}")
    return shard_id, res, round(time.perf_counter() - t_s, 2)


# ===========================================================================================================
# 7. ROSTER DEFINITIONS FOR ALL THREE PEOPLES (`arcology_drum`, `arcology_torus`, `voth_arcologies`)
# ===========================================================================================================
DRUM_TIERS: List[List[Any]] = [
    ["drum_fin_rigger",              0.17],
    ["drum_mushroom_vault_grower",   0.15],
    ["under_drum_salvage_broker",    0.11],
    ["scrap_vothic_militia",         0.16],
    ["drum_barrel_shield_brawler",   0.12],
    ["scrap_vothic_enforcer",        0.11],
    ["drum_ordinator_bastion_guard", 0.10],
    ["drum_sky_gate_watch_captain",  0.08],
    ["hero_drim_client_chief",       0.0],
    ["pc_drum_cauldron_victor",      0.0],
]

DRUM_TIER_LABELS: Dict[str, str] = {
    "drum_fin_rigger":              "Drïm (Vinvolk) L01–L09 Radial-Fin Cable Rigger",
    "drum_mushroom_vault_grower":   "Drïm L02–03 Dark-Vault Alecap Fungal Tender",
    "under_drum_salvage_broker":    "Under-Drum Salvage Bourse Factor & Louver Appraiser",
    "scrap_vothic_militia":         "Drïm Cut-Tyre Ichcahuipilli & Scrap-Börk Rampart Levy",
    "drum_barrel_shield_brawler":   "Drïm Oil-Barrel Shield Brawler & Rail-Sword Shock-Fighter",
    "scrap_vothic_enforcer":        "Drïm Porphyry-and-Soot Steel Lamellar Garrison Enforcer",
    "drum_ordinator_bastion_guard": "Drïm Scrap-Ordinator Steel-Visor & Blïtrit Bastion Guard",
    "drum_sky_gate_watch_captain":  "Drïm Sky-Gate Watch Captain in Drum-Bronze Scale",
    "hero_drim_client_chief":       "Paramount Chief Varkas Fin-Born · Collaborating Drïm Client Chief (Hero)",
    "pc_drum_cauldron_victor":      "Kaelen Barrel-Breaker · Undefeated Victor of The Cauldron (PC)",
}

TORUS_TIERS: List[List[Any]] = [
    ["torus_ring_terracer",        0.18],
    ["torus_canopy_graft_tender",  0.15],
    ["torus_cider_cellarman",      0.13],
    ["torus_chinampa_reed_weaver", 0.14],
    ["torus_soleri_pod_artisan",   0.12],
    ["torus_granary_watchman",     0.12],
    ["torus_wild_ring_shaman",     0.08],
    ["torus_ring_court_elder",     0.08],
    ["hero_tors_client_chief",     0.0],
]

TORUS_TIER_LABELS: Dict[str, str] = {
    "torus_ring_terracer":        "Tors (Rinkvolk) Torus-0 Crop-Terrace Cultivator",
    "torus_canopy_graft_tender":  "Tors Torus-1 Canopy Orchardist & Ruby-Vine Graft-Tender",
    "torus_cider_cellarman":      "Tors Amber-Cider & Ruby-Burgundy Coopered Press-Master",
    "torus_chinampa_reed_weaver": "Tors-Rivrh Chinampa & Watermill Rush-Weaver",
    "torus_soleri_pod_artisan":   "Tors Sunlit Ceramic-Polymer Terrace-Vault Mason & Seed-Keeper",
    "torus_granary_watchman":     "Tors White-Polymer & Seasoned Ash-Slat Granary Watchman",
    "torus_wild_ring_shaman":     "Tors Torus-2 Wild-Forest Shrine-Keeper & Lantern-Prism Seer",
    "torus_ring_court_elder":     "Tors Court-Hall Rinkvolk Alderman & Ring-Stole Elder",
    "hero_tors_client_chief":     "Lord Haldor Ring-Warden · Rinkvolk Client Chief of the Forest Ring (Hero)",
}

VOTH_ARCOLOGIES_TIERS: List[List[Any]] = [
    ["drum_fin_rigger",               0.10],
    ["drum_mushroom_vault_grower",    0.07],
    ["under_drum_salvage_broker",     0.06],
    ["scrap_vothic_militia",          0.09],
    ["drum_barrel_shield_brawler",    0.07],
    ["scrap_vothic_enforcer",         0.07],
    ["drum_ordinator_bastion_guard",  0.06],
    ["arcology_client_chief",         0.04],
    ["torus_ring_terracer",           0.10],
    ["torus_canopy_graft_tender",     0.07],
    ["torus_granary_watchman",        0.06],
    ["torus_wild_ring_shaman",        0.04],
    ["agropolitan_scrap_factor",      0.05],
    ["aux_islander_marine",           0.04],
    ["aux_hetanini_boarding_captain", 0.04],
    ["aux_scyvoi_outrider",           0.04],
    ["hero_exiled_king_of_hetanini",  0.0],
    ["npc_voth_assassin",             0.0],
]


def _drum_outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    is_m = (s == "m")
    out: Dict[str, Dict[str, Any]] = {
        "drum_fin_rigger": {
            "head":   f"drm_{s}_rigger_bumpcap",
            "torso":  f"drm_{s}_rigger_jerkin",
            "gloves": f"drm_{s}_rigger_mitts",
            "legs":   f"drm_{s}_rigger_trousers",
            "feet":   f"drm_{s}_rigger_boots",
            "back":   f"drm_{s}_rigger_cable_rig",
            "region": "drum",
            "hold":   {"R": "msh_voth_drum_signpost_staff"},
        },
        "drum_mushroom_vault_grower": {
            "head":   f"drm_{s}_grower_lamp_hood",
            "torso":  f"drm_{s}_grower_tally_smock",
            "gloves": f"drm_{s}_grower_wraps",
            "legs":   f"drm_{s}_grower_breeches",
            "feet":   f"drm_{s}_grower_clogs",
            "back":   f"drm_{s}_grower_spore_creel",
            "region": "drum",
            "hold":   {"R": "arc_drum_roasted_alecap_skewer"},
        },
        "under_drum_salvage_broker": {
            "head":   f"drm_{s}_broker_visor_cap",
            "torso":  f"drm_{s}_broker_dolama",
            "gloves": f"drm_{s}_broker_gloves",
            "legs":   f"drm_{s}_broker_trousers",
            "feet":   f"drm_{s}_broker_boots",
            "back":   f"drm_{s}_broker_sample_case",
            "region": "drum",
            "hold":   {"R": "msh_voth_drum_curved_blade", "L": "msh_voth_drum_panel_shield"},
        },
        "scrap_vothic_militia": {
            "head":   f"drm_{s}_militia_bork_helm",
            "torso":  f"drm_{s}_militia_tyre_ichca",
            "gloves": f"drm_{s}_militia_bracers",
            "legs":   f"drm_{s}_militia_leathers",
            "feet":   f"drm_{s}_militia_boots",
            "back":   f"drm_{s}_militia_chimalli",
            "beard":  None,
            "region": "drum",
            "hold":   {"R": "msh_voth_drum_boiler_blunderbuss"},
        },
        "drum_barrel_shield_brawler": {
            "head":   f"drm_{s}_brawler_drum_helm",
            "torso":  f"drm_{s}_brawler_barrel_harness",
            "gloves": f"drm_{s}_brawler_gauntlets",
            "legs":   f"drm_{s}_brawler_breeches",
            "feet":   f"drm_{s}_brawler_boots",
            "back":   f"drm_{s}_brawler_trophy_rack",
            "beard":  None,
            "region": "drum",
            "hold": {
                "R": "msh_voth_drum_rail_sword",
                "L": "msh_voth_drum_barrel_shield",
                "sheath": "msh_voth_drum_rail_sword_scabbard",
            },
        },
        "scrap_vothic_enforcer": {
            "head":   f"drm_{s}_enforcer_sallet",
            "torso":  f"drm_{s}_enforcer_lamellar",
            "gloves": f"drm_{s}_enforcer_gauntlets",
            "legs":   f"drm_{s}_enforcer_tassets",
            "feet":   f"drm_{s}_enforcer_greaves",
            "back":   f"drm_{s}_enforcer_banner_rig",
            "beard":  None,
            "region": "drum",
            "hold":   {"R": "msh_voth_drum_rivet_flail_maul", "L": "msh_voth_drum_tower_panel_shield"},
        },
        "drum_ordinator_bastion_guard": {
            "head":   f"drm_{s}_bastion_visor_helm",
            "torso":  f"drm_{s}_bastion_tabard_cuirass",
            "gloves": f"drm_{s}_bastion_gauntlets",
            "legs":   f"drm_{s}_bastion_tassets",
            "feet":   f"drm_{s}_bastion_greaves",
            "back":   f"drm_{s}_bastion_standard",
            "beard":  None,
            "region": "drum",
            "hold": {
                "R": "msh_voth_drum_rail_sword",
                "L": "msh_voth_drum_door_shield",
                "sheath": "msh_voth_drum_rail_sword_scabbard",
            },
        },
        "drum_sky_gate_watch_captain": {
            "head":   f"drm_{s}_captain_fin_casque",
            "torso":  f"drm_{s}_captain_scale_cuirass",
            "gloves": f"drm_{s}_captain_vambraces",
            "legs":   f"drm_{s}_captain_breeches",
            "feet":   f"drm_{s}_captain_boots",
            "back":   f"drm_{s}_captain_mantle",
            "region": "drum",
            "hold":   {"R": "msh_voth_drum_curved_blade", "L": "arc_vinvolk_cable_sheave_wrench"},
        },
        "hero_drim_client_chief": {
            "head":      f"drm_{s}_chief_fin_crown",
            "torso":     f"drm_{s}_chief_khilat_cuirass",
            "gloves":    f"drm_{s}_chief_bracers",
            "legs":      f"drm_{s}_chief_tassets",
            "feet":      f"drm_{s}_chief_boots",
            "back":      f"drm_{s}_chief_louver_mantle",
            "region":    "drum",
            "role":      "important_npc",
            "char_type": "important_npc",
            "hold":      {"R": "msh_voth_drum_rail_sword", "L": "msh_voth_drum_hubcap_shield"},
        },
        "pc_drum_cauldron_victor": {
            "head":      f"drm_{s}_victor_crest_helm",
            "torso":     f"drm_{s}_victor_arena_harness",
            "gloves":    f"drm_{s}_victor_cestus",
            "legs":      f"drm_{s}_victor_subligaculum",
            "feet":      f"drm_{s}_victor_greaves",
            "back":      f"drm_{s}_victor_cape",
            "region":    "drum",
            "role":      "pc",
            "char_type": "pc",
            "hold":      {"R": "msh_voth_drum_rivet_flail_maul", "L": "msh_voth_drum_barrel_shield"},
        },
    }
    if is_m:
        out["drum_sky_gate_watch_captain"]["beard"] = "Beard_Short"
        out["hero_drim_client_chief"]["beard"] = "grinsegold_full_beard"
    return out


def _torus_outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    is_m = (s == "m")
    out: Dict[str, Dict[str, Any]] = {
        "torus_ring_terracer": {
            "head":   f"trs_{s}_terracer_sunhat",
            "torso":  f"trs_{s}_terracer_tunic",
            "gloves": f"trs_{s}_terracer_wraps",
            "legs":   f"trs_{s}_terracer_breeches",
            "feet":   f"trs_{s}_terracer_clogs",
            "back":   f"trs_{s}_terracer_basket",
            "region": "torus",
            "hold":   {"R": "arc_rinkvolk_grafting_billhook"},
        },
        "torus_canopy_graft_tender": {
            "head":   f"trs_{s}_graft_reed_hat",
            "torso":  f"trs_{s}_graft_apron_smock",
            "gloves": f"trs_{s}_graft_cuffs",
            "legs":   f"trs_{s}_graft_breeches",
            "feet":   f"trs_{s}_graft_boots",
            "back":   f"trs_{s}_graft_scion_creel",
            "region": "torus",
            "hold":   {"R": "arc_torus_cider_flask"},
        },
        "torus_cider_cellarman": {
            "head":   f"trs_{s}_cellar_cap",
            "torso":  f"trs_{s}_cellar_jerkin",
            "gloves": f"trs_{s}_cellar_gloves",
            "legs":   f"trs_{s}_cellar_breeches",
            "feet":   f"trs_{s}_cellar_boots",
            "back":   f"trs_{s}_cellar_cask_pack",
            "region": "torus",
            "hold":   {"L": "arc_torus_cider_flask"},
        },
        "torus_chinampa_reed_weaver": {
            "head":   f"trs_{s}_weaver_rush_cone",
            "torso":  f"trs_{s}_weaver_linen_smock",
            "gloves": f"trs_{s}_weaver_wristlets",
            "legs":   f"trs_{s}_weaver_leggings",
            "feet":   f"trs_{s}_weaver_waders",
            "back":   f"trs_{s}_weaver_reed_bundle",
            "region": "torus",
        },
        "torus_soleri_pod_artisan": {
            "head":   f"trs_{s}_artisan_ceramic_cap",
            "torso":  f"trs_{s}_artisan_vault_tunic",
            "gloves": f"trs_{s}_artisan_gloves",
            "legs":   f"trs_{s}_artisan_trousers",
            "feet":   f"trs_{s}_artisan_boots",
            "back":   f"trs_{s}_artisan_seed_rack",
            "region": "torus",
        },
        "torus_granary_watchman": {
            "head":   f"trs_{s}_watch_kettle_cap",
            "torso":  f"trs_{s}_watch_slat_brigandine",
            "gloves": f"trs_{s}_watch_vambraces",
            "legs":   f"trs_{s}_watch_tassets",
            "feet":   f"trs_{s}_watch_greaves",
            "back":   f"trs_{s}_watch_quiver_pack",
            "region": "torus",
            "hold":   {"R": "msh_voth_torus_leafspring_arbalest"},
        },
        "torus_wild_ring_shaman": {
            "head":   f"trs_{s}_shaman_vine_corona",
            "torso":  f"trs_{s}_shaman_vestment",
            "gloves": f"trs_{s}_shaman_bangles",
            "legs":   f"trs_{s}_shaman_drape_trousers",
            "feet":   f"trs_{s}_shaman_moccasins",
            "back":   f"trs_{s}_shaman_mantle",
            "region": "torus",
        },
        "torus_ring_court_elder": {
            "head":   f"trs_{s}_elder_ring_beret",
            "torso":  f"trs_{s}_elder_stole_robe",
            "gloves": f"trs_{s}_elder_cuffs",
            "legs":   f"trs_{s}_elder_trousers",
            "feet":   f"trs_{s}_elder_shoes",
            "back":   f"trs_{s}_elder_cape",
            "region": "torus",
        },
        "hero_tors_client_chief": {
            "head":      f"trs_{s}_chief_ring_crown",
            "torso":     f"trs_{s}_chief_regalia_tunic",
            "gloves":    f"trs_{s}_chief_bracers",
            "legs":      f"trs_{s}_chief_breeches",
            "feet":      f"trs_{s}_chief_boots",
            "back":      f"trs_{s}_chief_mantle",
            "region":    "torus",
            "role":      "important_npc",
            "char_type": "important_npc",
            "hold":      {"R": "msh_voth_torus_leafspring_arbalest", "L": "arc_torus_cider_flask"},
        },
    }
    if is_m:
        out["torus_cider_cellarman"]["beard"] = "wdg_scruffy_beard"
        out["torus_ring_court_elder"]["beard"] = "Beard_Short"
        out["hero_tors_client_chief"]["beard"] = "Beard_Short"
    return out


def _npc_voth_assassin_outfit(s: str) -> Dict[str, Any]:
    """Preserve `npc_voth_assassin` (`share: 0.0`) aligned 1:1 with `z_heroes_eguardo_vizelia_henrix_darmodhi_voth_manifest.json`."""
    heroes_mf = OUT_MANIFEST_DIR / "z_heroes_eguardo_vizelia_henrix_darmodhi_voth_manifest.json"
    if heroes_mf.exists():
        doc = json.loads(heroes_mf.read_text(encoding="utf-8"))
        for tp in doc.get("tier_patches", []):
            if tp.get("people_id") == "voth_arcologies" and tp.get("tier_id") == "npc_voth_assassin":
                sex_k = "male" if s == "m" else "female"
                if sex_k in tp:
                    res = copy.deepcopy(tp[sex_k])
                    res.setdefault("region", "crown_auxiliary")
                    return res
    return {
        "head":         f"vth_{s}_teal_braid_tusk_veil",
        "torso":        f"vth_{s}_striped_mantle_pectoral",
        "gloves":       f"vth_{s}_silver_arm_bangles",
        "legs":         f"vth_{s}_poison_gourd_tattered_skirt",
        "feet":         f"vth_{s}_assassin_ash_wraps",
        "back":         f"vth_{s}_sea_green_mantle_train",
        "hold":         {"R": "vth_assassin_curved_glaive"},
        "role":         "important_npc",
        "char_type":    "important_npc",
        "region":       "crown_auxiliary",
        "beard":        None,
        "beard_chance": 0.0,
        "ancestry":     {"asian": 0.42, "caucasian": 0.38, "african": 0.20},
        "skin":         ["#484c50", "#3e4246"],
        "hair":         "ponytail01",
        "hair_colors":  ["#16524a"],
        "eye_colors":   ["#b8c6c8"],
        "morph":        {"muscle": 0.78, "weight": 0.34, "proportion": 0.58},
    }


def _voth_arcologies_outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    drm = _drum_outfits_for_sex(s)
    trs = _torus_outfits_for_sex(s)
    chief_regalia = copy.deepcopy(drm["hero_drim_client_chief"])
    chief_regalia.pop("role", None)
    chief_regalia.pop("char_type", None)
    chief_regalia["region"] = "drum"

    out: Dict[str, Dict[str, Any]] = {
        # Re-pointed Drum tiers (`region: "drum"` -> `drm_*`)
        "drum_fin_rigger":              copy.deepcopy(drm["drum_fin_rigger"]),
        "drum_mushroom_vault_grower":   copy.deepcopy(drm["drum_mushroom_vault_grower"]),
        "under_drum_salvage_broker":    copy.deepcopy(drm["under_drum_salvage_broker"]),
        "scrap_vothic_militia":         copy.deepcopy(drm["scrap_vothic_militia"]),
        "drum_barrel_shield_brawler":   copy.deepcopy(drm["drum_barrel_shield_brawler"]),
        "scrap_vothic_enforcer":        copy.deepcopy(drm["scrap_vothic_enforcer"]),
        "drum_ordinator_bastion_guard": copy.deepcopy(drm["drum_ordinator_bastion_guard"]),
        "arcology_client_chief":        chief_regalia,
        # Re-pointed Torus tiers (`region: "torus"` -> `trs_*`)
        "torus_ring_terracer":          copy.deepcopy(trs["torus_ring_terracer"]),
        "torus_canopy_graft_tender":    copy.deepcopy(trs["torus_canopy_graft_tender"]),
        "torus_granary_watchman":       copy.deepcopy(trs["torus_granary_watchman"]),
        "torus_wild_ring_shaman":       copy.deepcopy(trs["torus_wild_ring_shaman"]),
        # Bespoke Free Agropolitan & Crown Auxiliary `van_*` 1K PBR tiers
        "agropolitan_scrap_factor": {
            "head":   f"van_{s}_agro_goggle_wrap",
            "torso":  f"van_{s}_agro_bandolier_coat",
            "gloves": f"van_{s}_agro_gloves",
            "legs":   f"van_{s}_agro_trousers",
            "feet":   f"van_{s}_agro_boots",
            "back":   f"van_{s}_agro_scale_pack",
            "region": "agropolis",
            "hold":   {"R": "arc_vinvolk_cable_sheave_wrench"},
        },
        "aux_islander_marine": {
            "head":   f"van_{s}_isl_rattan_casque",
            "torso":  f"van_{s}_isl_tapa_corslet",
            "gloves": f"van_{s}_isl_wristguards",
            "legs":   f"van_{s}_isl_ikat_kilt",
            "feet":   f"van_{s}_isl_deck_boots",
            "back":   f"van_{s}_isl_hook_quiver",
            "region": "crown_auxiliary",
            "hold":   {"R": "msh_isl_tebutebu_sword", "L": "msh_isl_kapkap_shield"},
        },
        "aux_hetanini_boarding_captain": {
            "head":   f"van_{s}_hetanini_crest_helm",
            "torso":  f"van_{s}_hetanini_corslet",
            "gloves": f"van_{s}_hetanini_vambraces",
            "legs":   f"van_{s}_hetanini_ikat_breeches",
            "feet":   f"van_{s}_hetanini_greaves",
            "back":   f"van_{s}_hetanini_grapnel_cloak",
            "region": "crown_auxiliary",
            "hold":   {"R": "msh_isl_shark_knuckle_trident", "L": "msh_isl_kapkap_shield"},
        },
        "aux_scyvoi_outrider": {
            "head":   f"van_{s}_scyvoi_malakhai",
            "torso":  f"van_{s}_scyvoi_lamellar",
            "gloves": f"van_{s}_scyvoi_bracers",
            "legs":   f"van_{s}_scyvoi_trousers",
            "feet":   f"van_{s}_scyvoi_boots",
            "back":   f"van_{s}_scyvoi_gorytos",
            "region": "crown_auxiliary",
            "hold":   {"R": "msh_scyvoi_fire_lance_hook", "L": "msh_scyvoi_round_shield"},
        },
        "hero_exiled_king_of_hetanini": {
            "head":      f"van_{s}_hetking_kapkap_crown",
            "torso":     f"van_{s}_hetking_royal_corslet",
            "gloves":    f"van_{s}_hetking_vambraces",
            "legs":      f"van_{s}_hetking_ikat_tassets",
            "feet":      f"van_{s}_hetking_greaves",
            "back":      f"van_{s}_hetking_mantle",
            "region":    "crown_auxiliary",
            "role":      "important_npc",
            "char_type": "important_npc",
            "hold":      {"R": "vth_king_hetanini_exile_mace", "L": "msh_isl_kapkap_shield"},
        },
        "npc_voth_assassin": _npc_voth_assassin_outfit(s),
    }
    if s == "m":
        out["aux_scyvoi_outrider"]["beard"] = "beard_s1_03_chin_braid"
        out["hero_exiled_king_of_hetanini"]["beard"] = "Goatee"
    return out


def build_three_peoples_and_heroes() -> Tuple[Dict[str, Any], Dict[str, Any], Dict[str, Any], List[Dict[str, Any]]]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_van = copy.deepcopy(next(p for p in peoples_raw if p["id"] == "voth_arcologies"))

    people_drum: Dict[str, Any] = {
        "id": "arcology_drum",
        "name": "Drum Arcology (Vinvolk)",
        "aliases": ["drum", "vinvolk", "drim", "drumani"],
        "region": "Vothic Kingdom · NW Frontier · Drum Arcology & Drïm Rivrh",
        "godot_native": True,
        "body_weights": {"mpfb_male": 0.5, "mpfb_female": 0.5},
        "note": (
            "Militarist frontier fortress-arcology of the Vinvolk (Drïm, 13.5k souls facing Scyvoi raids; "
            "settlements/drum/PLAN.md, kits/sw-arcology/src/81-swa-cultures.js): weathered drum-bronze, soot-iron, "
            "muted porphyry crimson, deep Blïtrit Vothic purple sashes/tabards with redrawn 33-letter Vothic tallies, "
            "dripping ash-white Vothic diamonds, cut truck-tyre ichcahuipilli, Scrap-Börk & Scrap-Ordinator steel "
            "visors, and brushed Ancient louver-alloy plates (0% insect chitin; 8 regular + 2 hero/PC M+F tiers)."
        ),
        "ancestry": {"african": [0.15, 0.38], "asian": [0.24, 0.52], "caucasian": [0.22, 0.56]},
        "skin": ["#d2ac88", "#b58b67", "#966f50", "#78563d"],
        "hair": ["#14100d", "#241b15", "#3a2a1e", "#523b28"],
        "eyes": ["#2a1a10", "#422816", "#683c1e", "#4e6478"],
        "grey": 0.46,
        "beard": 0.38,
        "morph": {"muscle": [0.12, 0.62], "weight": [-0.12, 0.28]},
        "styles": copy.deepcopy(base_van["styles"]),
        "tiers": DRUM_TIERS,
        "tier_labels": DRUM_TIER_LABELS,
        "outfits": {
            "male": _drum_outfits_for_sex("m"),
            "female": _drum_outfits_for_sex("f"),
        },
    }

    people_torus: Dict[str, Any] = {
        "id": "arcology_torus",
        "name": "Torus Forest-Ring (Rinkvolk)",
        "aliases": ["torus", "rinkvolk", "tors", "torani", "forest_ring"],
        "region": "Vothic Kingdom · ENE Breadbasket · Forest-Ring Arcology & Tors Rivrh",
        "godot_native": True,
        "body_weights": {"mpfb_male": 0.5, "mpfb_female": 0.5},
        "note": (
            "Non-militarist breadbasket & living 3-torus Forest-Ring arcology of the Rinkvolk (Tors; "
            "settlements/torus/PLAN.md, kits/sw-arcology/src/81-swa-cultures.js): sunlit Ancient ceramic-white "
            "polymer, terrace moss-olive, harvest amber-cider gold, ruby-vine burgundy, plaited Tors-Rivrh reed "
            "straw, seasoned orchard ash-slat brigandines, and the Rinkvolk Forest-Ring + hanging fruitvine emblem "
            "(zero Ottoman kaftans, zero Scrap-Vothic oil-drum rust; 8 regular + 1 hero M+F tiers)."
        ),
        "ancestry": {"african": [0.16, 0.40], "asian": [0.20, 0.48], "caucasian": [0.26, 0.60]},
        "skin": ["#dab592", "#be936d", "#9e7552", "#805c3f"],
        "hair": ["#16110e", "#281e16", "#423020", "#634830"],
        "eyes": ["#2d1c11", "#442b18", "#5c4224", "#4a6c5e"],
        "grey": 0.50,
        "beard": 0.42,
        "morph": {"muscle": [0.04, 0.48], "weight": [-0.10, 0.34]},
        "styles": copy.deepcopy(base_van["styles"]),
        "tiers": TORUS_TIERS,
        "tier_labels": TORUS_TIER_LABELS,
        "outfits": {
            "male": _torus_outfits_for_sex("m"),
            "female": _torus_outfits_for_sex("f"),
        },
    }

    van_labels: Dict[str, str] = {
        **DRUM_TIER_LABELS,
        **TORUS_TIER_LABELS,
        "arcology_client_chief":         "Drïm Court-Hall Collaborating Client Chief",
        "agropolitan_scrap_factor":      "Agropolis Free Ruin-Tribe Caravan Scrap-Factor",
        "aux_islander_marine":           "Hetānini Crown-Auxiliary Bireme Marine",
        "aux_hetanini_boarding_captain": "Hetānini Crown-Auxiliary Bireme Boarding Captain",
        "aux_scyvoi_outrider":           "Sinsun Scyvoi Frontier Crown-Auxiliary Outrider",
        "hero_exiled_king_of_hetanini":  "King Tane-Maru · Exiled Sovereign of Hetānini in Voth's Pay (Hero)",
        "npc_voth_assassin":             "Voth Assassin · Arcology Veil-Blade Stalker (NPC)",
    }

    people_van = copy.deepcopy(base_van)
    people_van["godot_native"] = True
    people_van["name"] = "Drum & Torus · Twin Arcologies, Agropolitans & Crown Auxiliaries"
    people_van["note"] = (
        "100% Godot-native v2 1K PBR umbrella roster uniting Drum (Vinvolk, `drm_*`), Torus (Rinkvolk, `trs_*`), "
        "free semi-nomadic Agropolis ruin scrap-factors (`van_*`), and Vothic Crown Auxiliaries (`Hetānini` "
        "Islander marines/captains/Exiled King & `Sinsun` Scyvoi frontier outriders, plus `npc_voth_assassin`; "
        "zero legacy `arc_*` v1 items)."
    )
    people_van["tiers"] = VOTH_ARCOLOGIES_TIERS
    people_van["tier_labels"] = {tid: van_labels[tid] for tid, _ in VOTH_ARCOLOGIES_TIERS}
    people_van["outfits"] = {
        "male": _voth_arcologies_outfits_for_sex("m"),
        "female": _voth_arcologies_outfits_for_sex("f"),
    }

    def _slot_only(od: Dict[str, Any]) -> Dict[str, str]:
        return {sl: str(od[sl]) for sl in ("head", "torso", "gloves", "legs", "feet", "back")}

    drm_m = people_drum["outfits"]["male"]
    drm_f = people_drum["outfits"]["female"]
    trs_m = people_torus["outfits"]["male"]
    van_m = people_van["outfits"]["male"]

    named_characters: List[Dict[str, Any]] = [
        {
            "id": "hero_drim_client_chief",
            "name": "Paramount Chief Varkas Fin-Born (Drïm Client Chief)",
            "title": "Court Hall of Drum · Collaborating Vinvolk Paramount Chief",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "arcology_drum",
            "tier": "hero_drim_client_chief",
            "region": "drum",
            "body": "mpfb_male",
            "sex": "m",
            "seed": 9401,
            "skin": "#b58b67",
            "hair": "braid01",
            "beard": "grinsegold_full_beard",
            "morph": {"height": 0.22, "muscle": 0.48, "weight": 0.14, "age": 0.40},
            "outfit": _slot_only(drm_m["hero_drim_client_chief"]),
            "hold": {"R": "msh_voth_drum_rail_sword", "L": "msh_voth_drum_hubcap_shield"},
        },
        {
            "id": "pc_drum_cauldron_victor",
            "name": "Kaelen Barrel-Breaker (Victor of The Cauldron)",
            "title": "Drum Arena ('The Cauldron') · Undefeated Vinvolk Shock-Champion (PC)",
            "char_type": "pc",
            "role": "pc",
            "people": "arcology_drum",
            "tier": "pc_drum_cauldron_victor",
            "region": "drum",
            "body": "mpfb_female",
            "sex": "f",
            "seed": 9402,
            "skin": "#966f50",
            "hair": "fourstrandbraid",
            "beard": None,
            "morph": {"height": 0.24, "muscle": 0.62, "weight": 0.08, "age": -0.04},
            "outfit": _slot_only(drm_f["pc_drum_cauldron_victor"]),
            "hold": {"R": "msh_voth_drum_rivet_flail_maul", "L": "msh_voth_drum_barrel_shield"},
        },
        {
            "id": "hero_tors_client_chief",
            "name": "Lord Haldor Ring-Warden (Lord of the Forest Ring)",
            "title": "Court Hall of Torus · Wealthy Rinkvolk Client Chief of the Three Rings",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "arcology_torus",
            "tier": "hero_tors_client_chief",
            "region": "torus",
            "body": "mpfb_male",
            "sex": "m",
            "seed": 9403,
            "skin": "#be936d",
            "hair": "long01",
            "beard": "Beard_Short",
            "morph": {"height": 0.18, "muscle": 0.34, "weight": 0.20, "age": 0.36},
            "outfit": _slot_only(trs_m["hero_tors_client_chief"]),
            "hold": {"R": "msh_voth_torus_leafspring_arbalest", "L": "arc_torus_cider_flask"},
        },
        {
            "id": "hero_exiled_king_of_hetanini",
            "name": "King Tane-Maru (Exiled King of Hetānini)",
            "title": "Vothic Crown Auxiliary Fleet · Exiled Royal Sovereign of Hetānini",
            "char_type": "important_npc",
            "role": "important_npc",
            "people": "voth_arcologies",
            "tier": "hero_exiled_king_of_hetanini",
            "region": "crown_auxiliary",
            "body": "mpfb_male",
            "sex": "m",
            "seed": 9404,
            "skin": "#9c704b",
            "hair": "long01",
            "beard": "Goatee",
            "morph": {"height": 0.26, "muscle": 0.54, "weight": 0.16, "age": 0.32},
            "outfit": _slot_only(van_m["hero_exiled_king_of_hetanini"]),
            "hold": {"R": "vth_king_hetanini_exile_mace", "L": "msh_isl_kapkap_shield"},
        },
    ]

    return people_drum, people_torus, people_van, named_characters


# ===========================================================================================================
# 8. CLEANUP OBSOLETE `van_*` GIDS & SELF-VERIFICATION SUITE
# ===========================================================================================================
def _cleanup_obsolete_re_prefixed_van_glbs(active_ids: set[str]) -> int:
    """Remove obsolete `van_{m,f}_{brawler,broker,graft,bastion}_*` GLBs superseded by `drm_*` & `trs_*`."""
    removed = 0
    obsolete_prefixes = (
        "van_m_brawler_", "van_f_brawler_",
        "van_m_broker_",  "van_f_broker_",
        "van_m_graft_",   "van_f_graft_",
        "van_m_bastion_", "van_f_bastion_",
    )
    for body_id in ("mpfb_male", "mpfb_female"):
        pdir = GODOT_CHAR_DIR / "pieces" / body_id
        if not pdir.is_dir():
            continue
        for fp in pdir.glob("van_*"):
            stem = fp.name.split(".")[0]
            if stem.startswith(obsolete_prefixes) and stem not in active_ids:
                fp.unlink()
                removed += 1
    return removed


def _mesh_components(n_verts: int, tris: np.ndarray) -> List[np.ndarray]:
    re_i = np.concatenate([tris[:, 0], tris[:, 1], tris[:, 2]])
    ce_i = np.concatenate([tris[:, 1], tris[:, 2], tris[:, 0]])
    adj = csr_matrix((np.ones(len(re_i), dtype=np.int8), (re_i, ce_i)), shape=(n_verts, n_verts))
    n_comp, labels = connected_components(adj, directed=False)
    order = np.argsort(labels, kind="mergesort")
    counts = np.bincount(labels, minlength=n_comp)
    splits = np.cumsum(counts)[:-1]
    return [grp for grp in np.split(order, splits) if len(grp) > 1]


def _dense_tri_samples(P_arr: np.ndarray, T_arr: np.ndarray) -> np.ndarray:
    if not len(T_arr):
        return P_arr
    va, vb, vc = P_arr[T_arr[:, 0]], P_arr[T_arr[:, 1]], P_arr[T_arr[:, 2]]
    return np.vstack([
        P_arr,
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
    ])


def verify_all_outputs(
    peoples_list: Sequence[Dict[str, Any]],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 144 and len(female_items) == 144, (
        f"Expected 144M + 144F = 288 garments, got {len(male_items)}M + {len(female_items)}F!"
    )

    # Collect all known items & props across base + out/*_manifest.json (strictly read-only!)
    m_map = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    f_map = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    props_map = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    if (GODOT_CHAR_DIR / "godot_native_props.json").exists():
        for p in json.loads((GODOT_CHAR_DIR / "godot_native_props.json").read_text(encoding="utf-8")).get("props", []):
            props_map[p["id"]] = p
    for mp in sorted(OUT_MANIFEST_DIR.glob("*_manifest.json")):
        if mp.name == "voth_arcologies_manifest.json":
            continue
        d = json.loads(mp.read_text(encoding="utf-8"))
        for it in d.get("male_items", []):
            m_map[it["id"]] = it["slot"]
        for it in d.get("female_items", []):
            f_map[it["id"]] = it["slot"]
        for p in d.get("props", []):
            props_map[p["id"]] = p

    for it in male_items:
        m_map[it["id"]] = it["slot"]
    for it in female_items:
        f_map[it["id"]] = it["slot"]

    # 1. Verify exact Decimal("1.000000") shares, 0.0-last ordering, ZERO legacy `arc_*` garments, and 6 slots/tier
    for ppl in peoples_list:
        pid = ppl["id"]
        pos_shares = [Decimal(f"{float(w):.6f}") for _, w in ppl["tiers"] if float(w) > 0.0]
        assert sum(pos_shares) == Decimal("1.000000"), f"{pid}: positive shares sum to {sum(pos_shares)} != 1.000000!"
        seen_zero = False
        for tid, w in ppl["tiers"]:
            if float(w) == 0.0:
                seen_zero = True
            else:
                assert not seen_zero, f"{pid}: positive tier {tid} placed after 0.0-share tier!"

        for sex_k, slot_map in (("male", m_map), ("female", f_map)):
            outfits = ppl["outfits"][sex_k]
            assert set(outfits.keys()) == {t[0] for t in ppl["tiers"]}, f"{pid}.{sex_k} tier/outfit mismatch!"
            for tid, _ in ppl["tiers"]:
                outf = outfits[tid]
                assert "region" in outf, f"{pid}.{sex_k}.{tid} missing region!"
                for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                    gid = outf.get(sl)
                    assert gid and not str(gid).startswith("arc_"), f"{pid}.{sex_k}.{tid}.{sl} still uses legacy arc_* item: {gid}!"
                    assert gid in slot_map and slot_map[gid] == sl, f"{pid}.{sex_k}.{tid}.{sl} invalid gid={gid}!"
                    if pid == "arcology_drum":
                        assert str(gid).startswith("drm_"), f"arcology_drum.{tid}.{sl} must use drm_* prefix, got {gid}"
                    elif pid == "arcology_torus":
                        assert str(gid).startswith("trs_"), f"arcology_torus.{tid}.{sl} must use trs_* prefix, got {gid}"
                hold = outf.get("hold") or {}
                for hk, prop_id in hold.items():
                    if prop_id in props_map:
                        if hk in ("R", "L"):
                            # Allow multi-hand flasks/tools where explicitly permitted
                            if prop_id not in PARALLEL_VWAVE_PROP_HANDS:
                                assert props_map[prop_id].get("hand") == hk, f"Hand mismatch {prop_id} in {pid}.{tid}.{hk}"
                    else:
                        assert prop_id in PARALLEL_VWAVE_PROP_HANDS and hk in PARALLEL_VWAVE_PROP_HANDS[prop_id], (
                            f"Unknown prop {prop_id!r} in {pid}.{sex_k}.{tid}.hold.{hk}"
                        )

    # 2. Verify all 288 GLBs + gshapes: 3+ PBR textures, UV2 bevels, 0 Head weights on non-head, <=18mm island gap, <=12mm bare-head
    max_island_mm = 0.0
    for body_id, batch in (("mpfb_male", male_items), ("mpfb_female", female_items)):
        set_body(body_id)
        top_z = float(core.TOP)
        y_crotch = float(core.RIG.jpos[core.RIG.J["LeftUpLeg"]][1])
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

            P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
            T_arr = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3)

            if slot == "torso":
                y_max = float(P_arr[:, 1].max())
                assert y_max <= top_z - 0.008 + 1e-3, f"{gid} neckline y_max={y_max:.4f} > TOP-0.008 ({top_z - 0.008:.4f})!"
                min_y = float(P_arr[:, 1].min())
                assert not (min_y < y_crotch - 0.065 and "cloth" not in it), f"{gid} rigid torso hangs below crotch!"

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

            if slot == "head" and not it.get("covers_hair", False):
                d_sk, _ = skull_tree.query(P_arr)
                med_mm = float(np.median(d_sk)) * 1000.0
                assert med_mm <= 12.0, f"{gid} bare-head circlet/corona hovers {med_mm:.2f}mm > 12.0mm!"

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

    print(f"[VERIFY PASS] All 288 1K PBR garments & 3 peoples verified (0 Head-weight leaks, max island gap={max_island_mm:.2f}mm <= 18.0mm).")


def main() -> None:
    t0 = time.perf_counter()
    verify_all_patterns()
    shards = ["drm_m", "drm_f", "trs_m", "trs_f", "van_m", "van_f"]
    print("[voth_arcologies_native] Compiling 288 M+F 1K PBR garments (120 drm_* + 108 trs_* + 60 van_*) across 6 workers...")
    shard_map: Dict[str, List[Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=6) as pool:
        for sid, items_out, sec_s in pool.map(_run_compile_shard, shards):
            shard_map[sid] = items_out
            print(f"  [shard {sid}] compiled {len(items_out)} garments in {sec_s:.2f}s")

    male_items = shard_map["drm_m"] + shard_map["trs_m"] + shard_map["van_m"]
    female_items = shard_map["drm_f"] + shard_map["trs_f"] + shard_map["van_f"]

    active_ids = {it["id"] for it in male_items} | {it["id"] for it in female_items}
    n_cleaned = _cleanup_obsolete_re_prefixed_van_glbs(active_ids)
    if n_cleaned:
        print(f"  [cleanup] Removed {n_cleaned} obsolete pre-split van_* files superseded by drm_*/trs_*.")

    people_drum, people_torus, people_van, named_characters = build_three_peoples_and_heroes()
    peoples_list = [people_drum, people_torus, people_van]

    verify_all_outputs(peoples_list, male_items, female_items)

    clean_m = [{k: v for k, v in it.items() if k != "_body"} for it in male_items]
    clean_f = [{k: v for k, v in it.items() if k != "_body"} for it in female_items]
    m_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_m)
    f_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in clean_f)
    avg_kb = (m_bytes + f_bytes) / 1024.0 / max(1, len(clean_m) + len(clean_f))
    total_mb = (m_bytes + f_bytes) / (1024.0 * 1024.0)
    elapsed = round(time.perf_counter() - t0, 2)

    OUT_MANIFEST_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_MANIFEST_DIR / "voth_arcologies_manifest.json"
    payload: Dict[str, Any] = {
        "compiler_version": 2,
        "culture": "voth_arcologies",
        "module": "voth_arcologies",
        "compile_seconds": elapsed,
        "male_count": len(clean_m),
        "female_count": len(clean_f),
        "prop_count": 0,
        "avg_garment_kb": round(avg_kb, 1),
        "total_glb_mb": round(total_mb, 2),
        "people": people_van,
        "peoples": peoples_list,
        "named_characters": named_characters,
        "male_items": clean_m,
        "female_items": clean_f,
        "props": [],
    }
    out_path.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")
    print(
        f"[GODOT-NATIVE v2 OK] voth_arcologies + arcology_drum + arcology_torus: "
        f"{len(clean_m)}M + {len(clean_f)}F = {len(clean_m) + len(clean_f)} garments "
        f"(avg {avg_kb:.1f} KB, {total_mb:.2f} MiB) compiled in {elapsed:.2f}s -> {out_path}"
    )


if __name__ == "__main__":
    main()
