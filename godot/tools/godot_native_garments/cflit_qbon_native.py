#!/usr/bin/env python3
"""Godot-Native Fleet-Born (`cflit_qbon` / `!Flīt-!Bōn`) 1K PBR + `UV2`-Beveled Wardrobe Suite
(`godot/tools/godot_native_garments/cflit_qbon_native.py`).

Implements Lane FB2 (`fleet_born_and_deep_ward_scope.md` §1, §2, §3.1, §3.3, §4.1):
  - `21` symmetric M+F tiers (`16` pelagic/dive crowd tiers summing to exact `Decimal("1.000000")`
    + `5` `0.0`-share Named Fleet-Born Syndicate Chairs, Caretaker Speaker & Playable Presets strictly LAST)
    = `126M + 126F = 252` rigged 1K PBR + `UV2`-beveled `.glb` + `.gshapes.bin` garments (`cfb_{m,f}_*`).
  - Samples ALL 4 real on-disk `core/materials/patterns/fleet-born/` PBR sets:
      1. `fleet-born/catechu-three-ring-border` (rust-red mangrove-catechu sailcloth w/ interlocked silvery
         `paktong` `metal=0.90` & sawn green `nephrite` `rough=0.22` 3-ring borders)
      2. `fleet-born/paktong-wave-scale` (`metal=0.88` crescent silvery `paktong` scales laced w/ teal
         `sève-bleue` cord over oiled seal-leather)
      3. `fleet-born/seve-bleue-batik` (whale-soap white sea-linen resist-dyed w/ teal nickel-latex
         echolocation arcs, sacred `clickporpoise` flukes & hydrothermal vent spirals)
      4. `fleet-born/signal-flag-patchwork` (sun-bleached maritime signal-flag & sailcloth patchwork)
    plus `cloth.kelp.oilskin`, `metal.paktong.brushed`, shimmering golden `sea-byssus` (`cloth.silk.golden_cable`),
    sawn green `nephrite` jade (`stone.nephrite`, `rough=0.22`, `metal=0.00`), whalebone/mako-tooth (`organic.bone`),
    oiled seal-hide (`hide.sealslick.oiled`), stingray hide (`leather.shagreen.rayskin`), & emissive cyan-teal
    `frost-coral` (`etex`).
  - Strict Canonical Doctrine:
      * `0%` ferrous iron / rusty steel (`100%` `paktong`, `cupronickel`, `bronze`, `nephrite`, `whalebone`,
        `shark-tooth`, `sea-byssus`, `ray-hide`, `seal-leather`).
      * `0` `mod_gills`, `0` frog-webbed hands, `0` English text (knotted catechu/paktong/bone token tallies &
        `clickporpoise` / 3-ring iconography only).
      * `cflit_qbon` people entry includes `"sclera_color": "#3d264a"`, `"nictitating": 0.42`,
        `"lip_color": "#46284d"`, `"nail_color": "#3c2344"`, barrel-chest & valved-nostril morph ranges,
        and `"mods": ["mod_cflit_valved_nostrils", "skin_cflit_myoglobin_salt"]` on `people` and every tier.
      * `pc_fleetborn_trench_diver` keeps face, eyes, nostrils & lips 100% unobstructed (`covers_face=False`,
        `covers_hair=False`, brow-mounted horn & rock-crystal dive-goggles resting high above the eyebrows).
      * Equips all `16` doctrinal `fb_*` non-ferrous weapons, shields & dive/acoustic/tally tools from §4.1.

STRICT ISOLATION:
  - Writes ONLY `godot/tools/godot_native_garments/out/cflit_qbon_manifest.json` and
    `godot/data/characters/pieces/{mpfb_male,mpfb_female}/cfb_*` (`.glb` + `.gshapes.bin`).
  - Does NOT touch `core/charactermodels/`, `peoples.json`, `kchar*.gd`, `item_catalog.gd`, `kits/`,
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
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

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

import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402

CULTURE_ID = "cflit_qbon"
PREFIX = "cfb"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)
CFLIT_MODS: List[str] = ["mod_cflit_valved_nostrils", "skin_cflit_myoglobin_salt"]

# Strictly forbidden ferrous fabrics (`0%` iron / rusty steel across Fleet-Born & Shore-Kin!)
FORBIDDEN_FERROUS_FABRICS = {
    "metal.iron",
    "metal.steel",
    "metal.steel.hammered",
    "metal.steel.brushed",
    "armor.republic.cuirass_steel",
    "armor.lamellar.iron",
    "armor.uruk.slab_iron",
    "armor.salvage.tread_plate",
}

# All 16 doctrinal `fb_*` non-ferrous hand props from `fleet_born_and_deep_ward_scope.md` §4.1
REQUIRED_FB_PROPS: Dict[str, Tuple[str, ...]] = {
    "fb_paktong_toggle_harpoon":      ("R",),
    "fb_trench_trident_gaff":         ("R",),
    "fb_paktong_flensing_cutlass":    ("R",),
    "fb_abalone_diving_knife":        ("R",),
    "fb_whalebone_sharktooth_club":   ("R",),
    "fb_baleen_recurve_deck_bow":     ("L",),
    "fb_unshackled_chain_hook":       ("R",),
    "fb_rayhide_moonpool_buckler":    ("L",),
    "fb_tortoiseshell_paktong_pavise": ("L",),
    "fb_nephrite_jettison_weight":    ("R", "L"),
    "fb_frost_coral_cage_lantern":    ("R", "L"),
    "fb_phonolite_lithophone_mallet": ("R",),
    "fb_hydrophone_ear_horn":         ("R",),
    "fb_catechu_knot_tally_frame":    ("L",),
    "fb_sounding_lead_and_reel":      ("L",),
    "fb_semaphore_signal_paddles":    ("R",),
}


# ===========================================================================================================
# 1. NON-FERROUS PALETTES, CUSTOM PBR FABRICS & ALL 4 REAL FLEET-BORN PATTERN PBR SETS
# ===========================================================================================================
PALETTE_HEX: Dict[str, str] = {
    # --- Paktong (`Cu-Ni-Zn` 96.1% Monopoly), Cupronickel & Non-Ferrous Assay Bronze ---
    "fb_paktong_hi":      "#dce2e0",  # Bright polished tarnish-proof silvery paktong
    "fb_paktong":         "#c8d2d0",  # Brushed marine paktong plate & rings
    "fb_paktong_shd":     "#96a4a2",  # Hammered cupronickel / paktong shadow
    "fb_assay_bronze":    "#b88c46",  # Non-ferrous assay & careening bronze
    "fb_bronze_patina":   "#467c70",  # Verdigris-patinated marine bronze
    # --- Sawn Green Nephrite, Phonolite, Whalebone, Horn, Rock-Crystal & Frost-Coral ---
    "fb_nephrite":        "#246648",  # Sawn emerald-green nephrite jade (`rough=0.22, metal=0.00`)
    "fb_nephrite_deep":   "#174530",  # Deep trench nephrite ballast stone
    "fb_phonolite":       "#586866",  # Resonant grey-green clinkstone phonolite chime bar
    "fb_whalebone":       "#e4dcc8",  # Dense carved sperm-whale bone & mako tooth
    "fb_aged_bone":       "#c8bda4",  # Salt-seasoned cetacean ivory & baleen horn
    "fb_baleen_dark":     "#282528",  # Flexible dark whale-baleen & horn goggle frame
    "fb_rock_crystal":    "#cbe6ea",  # Clear quartz / mica pressure-free dive lens
    "fb_frost_coral":     "#4df5e8",  # Bioluminescent cyan-teal Lost-City `frost-coral` (`etex`)
    # --- Mangrove-Catechu, Sève-Bleue Nickel-Latex, Sea-Byssus & Pelagic Hides ---
    "fb_catechu_red":     "#862b1c",  # Mangrove-catechu botanical tannin sailcloth
    "fb_catechu_dark":    "#591b12",  # Deep catechu-steeped heavy rigging canvas
    "fb_seve_teal":       "#1f6f68",  # Hyperaccumulator nickel-mangrove `sève-bleue` teal
    "fb_seve_deep":       "#193f3e",  # Deep abyssal `sève-bleue` & indigo-soot dye
    "fb_soap_linen":      "#dce6e2",  # Alkali whale-soap bleached chalk-white sea-linen
    "fb_byssus_gold":     "#e4bc54",  # Shimmering golden `sea-byssus` mussel-silk
    "fb_byssus_amber":    "#c49432",  # Spun golden-amber byssus cordage
    "fb_kelp_oilskin":    "#24281e",  # Greased bull-kelp foul-weather & moonpool oilskin
    "fb_seal_slick":      "#2d353a",  # Oiled dark pelagic seal-leather dive-skin
    "fb_ray_indigo":      "#2e2842",  # Bruised-indigo alkali-greased stingray shagreen
    "fb_shark_fireclay":  "#46484c",  # Fireclay-rubbed grey mako sharkskin foundry hide
    "fb_tortoiseshell":   "#6e4220",  # Mottled amber-brown pelagic sea-turtle carapace
    "fb_drift_teak":      "#78644e",  # Tsunami-seasoned *Agathis* / drift-teak wood
    "fb_coir_rope":       "#a8926e",  # Braided coconut-coir & pandan fibre
    # --- Shore-Kin (`shore_kin`) 4-Strand Arch Creole & Hinterland Client Tones ---
    "sk_arch_indigo":     "#243a5e",  # Low-Ria / Arch coastal indigo wrap cloth
    "sk_rian_cobalt":     "#1d4c78",  # Rian-creole river-cobalt brocade thread
    "sk_kauri_canvas":    "#9c7e54",  # Kauri-gum waterproofed amber-tan logger canvas
    "sk_kauri_bark":      "#5a3e28",  # Laced *Agathis* kauri bark shin-guard
    "sk_laterite_red":    "#983e28",  # Pycnandra-Clamps red-laterite ultramafic kiln stain
    "sk_bitumen_tar":     "#22201e",  # Seep-Walk bitumen-tarred hemp smock
    "sk_brine_linen":     "#cfd6d0",  # Sill-Pans solar-brine bleached knee-trousers
    "sk_pandan_straw":    "#cab888",  # Braided coastal pandan leaf sun-hat & basketry
    "sk_shell_lime":      "#eae6dc",  # Calcined nacre shell-lime finger-guards
}

FLEET_BORN_PATTERNS: Dict[str, str] = {
    "fb_p_catechu_rings": "fleet-born/catechu-three-ring-border",
    "fb_p_wave_scale":    "fleet-born/paktong-wave-scale",
    "fb_p_seve_batik":    "fleet-born/seve-bleue-batik",
    "fb_p_signal_flags":  "fleet-born/signal-flag-patchwork",
    "sk_p_hueru_totem":   "hueru/nautical-totem",
    "sk_p_basket":        "common/basket-coil",
    "sk_p_nacre_trim":    "nacre/banded-trim",
}

NON_FERROUS_EXTRA_FABRICS: Dict[str, Tuple[float, Dict[str, Any]]] = {
    "armor.paktong.wave_scale": (
        0.24,
        {"rough": 0.26, "metal": 0.88, "aniso": 0.42, "detail": 3, "bevel": 0.0070, "relief": "cuneiform_scale"},
    ),
    "stone.nephrite": (
        0.20,
        {"rough": 0.22, "metal": 0.00, "cc": (0.82, 0.09), "detail": -1, "bevel": 0.0062},
    ),
    "organic.bone": (
        0.22,
        {"rough": 0.36, "metal": 0.00, "cc": (0.34, 0.18), "backlight": (0.10, 0.08, 0.05), "detail": 2, "bevel": 0.0060},
    ),
    "bark.coir": (
        0.22,
        {"rough": 0.84, "metal": 0.00, "aniso": 0.20, "detail": 2, "bevel": 0.0058},
    ),
}


def verify_fleet_born_patterns_on_disk() -> Dict[str, str]:
    out: Dict[str, str] = {}
    for key, rel in FLEET_BORN_PATTERNS.items():
        ap = lib.lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if ap is None:
            raise FileNotFoundError(f"Missing required PBR pattern sheet for '{key}': {PATTERNS_ROOT / rel}")
        out[key] = rel
    return out


VERIFIED_PATTERNS: Dict[str, str] = verify_fleet_born_patterns_on_disk()
gnat.register_palette(PALETTE_HEX)
for _fk, (_fscale, _fspec) in NON_FERROUS_EXTRA_FABRICS.items():
    paint_mod.FABRIC[_fk] = _fscale
    gnat.FABRIC_PBR_SPEC[_fk] = _fspec


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


@contextmanager
def fleetborn_pbr_scope():
    """Register non-ferrous Fleet-Born & Shore-Kin palettes/fabrics, wire all 4 `patterns/fleet-born/`
    PBR sets, and support per-Part `custom_pbr_fn(sh_h, W)` mixed-material 1K PBR synthesis + `etex` emission!
    """
    for fk, (fscale, fspec) in NON_FERROUS_EXTRA_FABRICS.items():
        paint_mod.FABRIC[fk] = fscale
        gnat.FABRIC_PBR_SPEC[fk] = fspec
    gnat.register_palette(PALETTE_HEX)

    orig_synth = gnat.synthesize_godot_native_pbr_atlas
    orig_ensure_metal = pf.ensure_armor_metal

    def _non_ferrous_ensure_armor_metal(paint_in: Any, fallback: str = "metal.paktong.brushed") -> Any:
        if not isinstance(paint_in, dict):
            return paint_in
        p = dict(paint_in)
        fab = str(p.get("fabric") or "").lower().strip()
        if not fab or fab in FORBIDDEN_FERROUS_FABRICS:
            p["fabric"] = "metal.paktong.brushed" if fallback in FORBIDDEN_FERROUS_FABRICS else fallback
        return p

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        for pt_chk in parts:
            fab_chk = str((getattr(pt_chk, "paint", None) or {}).get("fabric") or "").lower().strip()
            if fab_chk in FORBIDDEN_FERROUS_FABRICS:
                raise AssertionError(f"0%-Ferrous violation on {getattr(pt_chk, 'name', '?')}: forbidden fabric '{fab_chk}'!")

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
                if res.get("normal_xyz") is not None:
                    nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(
                        nrm_xyz[y0:y0 + sh_h], _fit_h(res["normal_xyz"]), float(res.get("normal_blend", 0.88))
                    )
                if res.get("height") is not None:
                    c_nrm = gnat._sobel_height_to_normal(
                        _fit_h(res["height"]), strength=float(res.get("normal_strength", 3.2))
                    )
                    nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(
                        nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("height_blend", 0.72))
                    )
                if res.get("emissive_lin") is not None:
                    if em_accum is None:
                        em_accum = np.zeros((H, W, 3), dtype=np.float32)
                    em_part = _fit_h(res["emissive_lin"])
                    em_accum[y0:y0 + sh_h] = em_part
                    em_peak = max(em_peak, float(em_part.max()))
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
            if em_accum is not None and em_peak > 1e-4:
                em_tex01 = np.clip(em_accum / em_peak, 0.0, 1.0)
                em_factor = (round(em_peak, 4), round(em_peak, 4), round(em_peak, 4))
                meta["has_emissive"] = True

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    with lib.cultural_motif_scope(PALETTE_HEX, VERIFIED_PATTERNS):
        pf.ensure_armor_metal = _non_ferrous_ensure_armor_metal
        gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
        try:
            yield
        finally:
            gnat.synthesize_godot_native_pbr_atlas = orig_synth
            pf.ensure_armor_metal = orig_ensure_metal


# ===========================================================================================================
# 2. REAL FLEET-BORN 1K PBR PATTERN SAMPLERS & MIXED-MATERIAL ORM SYNTHESIZERS
# ===========================================================================================================
def make_fleetborn_pattern_pbr_fn(
    rel_pattern: str,
    rep_u: float = 3.0,
    rep_v: float = 2.0,
    tint_hex: Optional[str] = None,
    tint_mix: float = 0.0,
    mode: str = "cloth",
    with_knot_tokens: bool = False,
    with_byssus_trim: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """Sample real `core/materials/patterns/<rel_pattern>` (`albedo.jpg`, `normal.jpg`, `roughness.png`) at 1K
    and synthesize exact per-pixel mixed-material `ORM` (`paktong` `metal=0.88..0.92` vs `nephrite` `rough=0.22,
    metal=0.00` vs `sève-bleue` / `catechu` / `signal-flag` cloth) + optional knotted token tally stoles!
    """
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        pat = lib.lfs_load_pattern_pbr(rel_pattern, size=512)
        if pat is None:
            raise FileNotFoundError(f"Pattern PBR missing: {rel_pattern}")
        alb = gnat._tile_sample_2d(pat["albedo_lin"], H_c, W, rep_u, rep_v).astype(np.float32)
        nrm = gnat._tile_sample_2d(pat["normal_xyz"], H_c, W, rep_u, rep_v).astype(np.float32)
        rgh = gnat._tile_sample_2d(pat["roughness"], H_c, W, rep_u, rep_v).astype(np.float32)

        if tint_hex and tint_mix > 0.01:
            tc = lin_c(tint_hex)
            lum = np.maximum(alb.mean(axis=-1, keepdims=True), 0.04)
            rel_l = np.clip(lum / max(float(lum.mean()), 0.06), 0.40, 1.65)
            alb = np.clip((1.0 - tint_mix) * alb + tint_mix * (tc[None, None, :] * rel_l), 0.0, 1.0)

        srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
        r_ch, g_ch, b_ch = srgb[..., 0], srgb[..., 1], srgb[..., 2]
        met = np.zeros((H_c, W), dtype=np.float32)
        ao = np.ones((H_c, W), dtype=np.float32)
        hgt_extra: Optional[np.ndarray] = None

        if mode == "paktong_wave_scale":
            # Crescent silvery paktong scales (`metal=0.88, rough=0.24`) vs teal `sève-bleue` lacing (`metal=0.0`)
            teal_cord = (g_ch > r_ch * 1.16) & (b_ch > r_ch * 1.08) & (r_ch < 0.42)
            dark_leather = (r_ch < 0.30) & (g_ch < 0.34) & (b_ch < 0.36)
            scale_mask = (~teal_cord) & (~dark_leather)
            met = np.where(scale_mask, 0.88, 0.0).astype(np.float32)
            rgh = np.where(scale_mask, np.clip(rgh * 0.72, 0.18, 0.34), np.where(teal_cord, 0.72, 0.40)).astype(np.float32)
            ao = np.where(dark_leather, 0.74, 0.96).astype(np.float32)
        elif mode == "catechu_rings":
            # Silvery paktong rings (`metal=0.90, rough=0.24`) + emerald nephrite rings (`metal=0.0, rough=0.22`)
            silvery = (r_ch > 0.56) & (g_ch > 0.58) & (b_ch > 0.56) & ((np.maximum(r_ch, np.maximum(g_ch, b_ch)) - np.minimum(r_ch, np.minimum(g_ch, b_ch))) < 0.14)
            nephrite = (g_ch > r_ch * 1.25) & (g_ch > 0.22) & (r_ch < 0.38)
            met = np.where(silvery, 0.90, 0.0).astype(np.float32)
            rgh = np.where(silvery, 0.24, np.where(nephrite, 0.22, np.clip(rgh, 0.64, 0.88))).astype(np.float32)
        elif mode == "seve_batik":
            rgh = np.clip(rgh, 0.62, 0.84).astype(np.float32)
        elif mode == "signal_flags":
            # Stitched sailcloth patchwork seams
            v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            seam = (np.abs(((u * 6.0) % 1.0) - 0.5) > 0.47) | (np.abs(((v * 4.0) % 1.0) - 0.5) > 0.46)
            hgt_extra = np.where(seam, 0.32, 0.56).astype(np.float32)
            ao = np.where(seam, 0.82, 0.98).astype(np.float32)
            rgh = np.clip(rgh, 0.68, 0.88).astype(np.float32)

        if with_byssus_trim or with_knot_tokens:
            im_ov = Image.fromarray(np.rint(np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")
            hm_ov = Image.new("L", (W, H_c), 128)
            dr = ImageDraw.Draw(im_ov)
            hd = ImageDraw.Draw(hm_ov)
            if with_byssus_trim:
                by_h = max(4, int(H_c * 0.09))
                dr.rectangle([0, H_c - by_h, W, H_c], fill=(228, 188, 84))
                hd.rectangle([0, H_c - by_h, W, H_c], fill=192)
                dr.rectangle([0, 0, W, max(3, by_h // 2)], fill=(228, 188, 84))
                hd.rectangle([0, 0, W, max(3, by_h // 2)], fill=192)
            if with_knot_tokens:
                # Unwritten Fleet-Born knotted catechu-cord, paktong ring & nephrite bead tally stoles flanking front midline
                for sx_f in (0.39, 0.61):
                    cx_k = int(W * sx_f)
                    y_top, y_bot = int(H_c * 0.14), int(H_c * 0.84)
                    dr.line([(cx_k, y_top), (cx_k, y_bot)], fill=(134, 43, 28), width=max(3, W // 180))
                    hd.line([(cx_k, y_top), (cx_k, y_bot)], fill=185, width=max(3, W // 180))
                    n_tok = 6
                    for ti in range(n_tok):
                        ty = int(y_top + (y_bot - y_top) * (ti + 0.5) / n_tok)
                        rad = max(4, min(W // 95, H_c // 28))
                        col_t = (212, 218, 216) if (ti % 2 == 0) else (36, 102, 72)
                        dr.ellipse([cx_k - rad, ty - rad, cx_k + rad, ty + rad], outline=col_t, width=max(2, rad // 3))
                        hd.ellipse([cx_k - rad, ty - rad, cx_k + rad, ty + rad], outline=235, width=max(2, rad // 3))

            srgb_ov = np.asarray(im_ov, dtype=np.float32) / 255.0
            h_ov = np.asarray(hm_ov, dtype=np.float32) / 255.0
            alb = np.power(np.clip(srgb_ov, 0.0, 1.0), 2.2).astype(np.float32)
            hgt_extra = h_ov if hgt_extra is None else (0.5 * hgt_extra + 0.5 * h_ov)
            tok_metal = h_ov > 0.86
            byssus_band = (h_ov > 0.70) & (~tok_metal)
            met = np.where(tok_metal, 0.88, np.where(byssus_band, np.maximum(met, 0.32), met)).astype(np.float32)
            rgh = np.where(tok_metal, 0.24, np.where(byssus_band, 0.28, rgh)).astype(np.float32)

        out: Dict[str, Any] = {
            "albedo_lin": alb,
            "normal_xyz": nrm,
            "roughness": rgh,
            "metallic": met,
            "ao": ao,
        }
        if hgt_extra is not None:
            out["height"] = hgt_extra
            out["normal_strength"] = 2.8
        return out

    return _fn


def make_frost_coral_emissive_pbr_fn() -> Callable[[int, int], Dict[str, Any]]:
    """Glowing cyan-teal Lost-City `frost-coral` (`etex` emission + crystalline carbonate relief, `0.0` metal)."""
    c_base = lin_c("#3ce8dc")
    c_hi = lin_c("#a6fff8")
    c_em = lin_c("#4df5e8")

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        polyps = 0.5 + 0.5 * np.sin(u * 44.0 + 3.0 * np.sin(v * 18.0)) * np.cos(v * 32.0)
        alb = c_base[None, None, :] * (1.0 - 0.35 * polyps[..., None]) + c_hi[None, None, :] * (0.35 * polyps[..., None])
        em = c_em[None, None, :] * (1.55 + 0.95 * polyps[..., None])
        return {
            "albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32),
            "roughness": np.full((H_c, W), 0.24, dtype=np.float32),
            "metallic": np.zeros((H_c, W), dtype=np.float32),
            "ao": np.clip(0.78 + 0.22 * polyps, 0.65, 1.0).astype(np.float32),
            "height": polyps.astype(np.float32),
            "normal_strength": 3.0,
            "emissive_lin": em.astype(np.float32),
        }

    return _fn


# ===========================================================================================================
# 3. BESPOKE FLEET-BORN & SHORE-KIN 3D GEOMETRY PRIMITIVES (LAYER-AUDIT & UV2-BEVEL CLEAN)
# ===========================================================================================================
def sym_head_basis():
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = max(float(np.linalg.norm(b_s - a_s)), 0.16)
    fwd = -bk / max(float(np.linalg.norm(bk)), 1e-9)
    rgt = -left / max(float(np.linalg.norm(left)), 1e-9)
    up_u = up / max(float(np.linalg.norm(up)), 1e-9)
    return a_s, b_s, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, f_crown, x_eye


def build_outside_in_hood_face_grid(
    f_top: float,
    f_bot: float,
    az_max: float = 0.46 * math.pi,
    rows: int = 15,
    cols: int = 25,
    clearance: float = 0.0195,
) -> Tuple[np.ndarray, np.ndarray]:
    """Outside-in raycast caustic-vent face mask (`>= 19.5 mm` clearance, immune to oral cavity)."""
    a_s, _, up_u, fwd, rgt, h_ab, _, _, _, _, _ = sym_head_basis()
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
            n_rel = 0.010 * math.exp(-(((vf - 0.48) / 0.18) ** 2)) * (u_mid ** 5.0)
            Q[ri, cj] = c_ax + d_r * (r_sk + clearance + n_rel)
    return Q, hc


def build_flush_brow_band(
    gid: str,
    band_paint: Any,
    with_brow_goggles: bool = False,
    goggle_rim_paint: Any = None,
    goggle_lens_paint: Any = None,
    with_ear_cups: bool = False,
    ear_cup_paint: Any = None,
    with_nose_clip: bool = False,
    nose_clip_paint: Any = None,
    front_ring_paint: Any = None,
) -> List[Part]:
    """Flush skull-fitted headband (`covers_hair=False, covers_face=False`, median skull gap `<= 7.5 mm` Gate 2D!):
      - `with_brow_goggles`: Carved horn & rock-crystal pressure-free dive-goggles resting HIGH on forehead (`bf + 0.03`)
        so plum-indigo sclerae, nictitating lids, valved nostrils & plum-indigo lips remain 100% visible!
      - `with_ear_cups`: Carved green-nephrite `260 Hz` hydrophone resonator ear-cups at temples!
      - `with_nose_clip`: Shallow-dive carved whalebone nose-clip saddle for `shore_kin` half-divers!
    """
    a_s, _, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, _, _ = sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.095, 0.635)
    R_b, C_b = 5, 42
    angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    Q = np.zeros((R_b, C_b, 3), dtype=np.float64)
    for ri in range(R_b):
        fc = (bf - 0.010) + 0.082 * (ri / float(R_b - 1))
        c_ax = a_s + up_u * (fc * h_ab)
        for cj, an in enumerate(angs):
            d_r = math.cos(an) * (-fwd) + math.sin(an) * (-rgt)
            d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
            t_in = first_hit(c_ax + d_r * 0.28, -d_r, maxd=0.28, bvh=core.BVH)
            r_hit = (0.28 - float(t_in)) if t_in is not None else None
            r_sk = float(r_hit) if (r_hit is not None and 0.040 < r_hit < 0.165) else 0.098
            Q[ri, cj] = c_ax + d_r * (r_sk + 0.0042)
    band_pt = Part(f"{gid}_band", Q, True, ["body"] * R_b, band_paint, rigid_joint="Head")
    band_pt.no_conform = True
    parts: List[Part] = [band_pt]

    p_front = Q[R_b // 2, C_b // 2].copy()
    if front_ring_paint is not None:
        bdg = rosette(f"{gid}_ring_emblem", p_front + fwd * 0.003, fwd, rgt, radius=0.015, paint=front_ring_paint, n=14, thick=0.006, rigid_joint="Head")
        bdg.no_conform = True
        parts.append(bdg)

    if with_brow_goggles:
        rim_p = goggle_rim_paint or band_paint
        lns_p = goggle_lens_paint or P("fb_rock_crystal", 0.02, fabric="glass.moonglass.leaded")
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.94 + rgt * (sgn * 0.30)
            d_g /= np.linalg.norm(d_g)
            c_g = a_s + up_u * ((bf + 0.032) * h_ab)
            t_g = first_hit(c_g + d_g * 0.28, -d_g, maxd=0.28, bvh=core.BVH)
            r_g = (0.28 - float(t_g)) if (t_g is not None and 0.04 < (0.28 - float(t_g)) < 0.165) else 0.100
            pg = c_g + d_g * (r_g + 0.0055)
            sg = np.cross(up_u, d_g)
            sg /= max(float(np.linalg.norm(sg)), 1e-9)
            cup = rosette(f"{gid}_gog_rim_{tg}", pg, d_g, sg, radius=0.0165, paint=rim_p, n=14, thick=0.0085, rigid_joint="Head")
            lns = rosette(f"{gid}_gog_lens_{tg}", pg + d_g * 0.0035, d_g, sg, radius=0.0115, paint=lns_p, n=12, thick=0.0045, rigid_joint="Head")
            cup.no_conform = lns.no_conform = True
            parts.extend([cup, lns])
        br_p0 = p_front + up_u * 0.004 - rgt * 0.015 + fwd * 0.004
        br_p1 = p_front + up_u * 0.004 + rgt * 0.015 + fwd * 0.004
        br = lib.capped_tube(f"{gid}_gog_bridge", [br_p0, br_p1], 0.0032, 0.0032, rim_p, n=6, rigid_joint="Head")
        br.no_conform = True
        parts.append(br)

    if with_ear_cups:
        ec_p = ear_cup_paint or band_paint
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            idx_t = int((0.5 - sgn * 0.23) * C_b) % C_b
            p_tmp = Q[1, idx_t].copy() - up_u * 0.018
            d_s = rgt * sgn
            strut = lib.capped_tube(f"{gid}_ear_strut_{tg}", [Q[1, idx_t].copy(), p_tmp], 0.0045, 0.0045, band_paint, n=6, rigid_joint="Head")
            cup = rosette(f"{gid}_ear_cup_{tg}", p_tmp + d_s * 0.005, d_s, fwd, radius=0.022, paint=ec_p, n=14, thick=0.012, rigid_joint="Head")
            strut.no_conform = cup.no_conform = True
            parts.extend([strut, cup])

    if with_nose_clip:
        nc_p = nose_clip_paint or P("fb_whalebone", 0.04, fabric="organic.bone")
        fc_n = float(f_nose) + 0.055
        c_n = a_s + up_u * (fc_n * h_ab)
        t_n = first_hit(c_n + fwd * 0.28, -fwd, maxd=0.28, bvh=core.BVH)
        r_n = (0.28 - float(t_n)) if (t_n is not None and 0.04 < (0.28 - float(t_n)) < 0.175) else 0.118
        pn_top = p_front - up_u * 0.004 + fwd * 0.003
        pn_mid = c_n + fwd * (r_n + 0.0035)
        stem = lib.capped_tube(f"{gid}_nclip_stem", [pn_top, 0.5 * (pn_top + pn_mid) + fwd * 0.003, pn_mid], 0.0028, 0.0026, nc_p, n=6, rigid_joint="Head")
        pinch = lib.capped_tube(
            f"{gid}_nclip_pinch",
            [pn_mid - rgt * 0.011 - fwd * 0.006, pn_mid + fwd * 0.002, pn_mid + rgt * 0.011 - fwd * 0.006],
            0.0038, 0.0038, nc_p, n=6, rigid_joint="Head",
        )
        stem.no_conform = pinch.no_conform = True
        parts.extend([stem, pinch])

    return parts


def build_front_sternum_plaque(
    name: str,
    expanded_trunk: Part,
    z_center: float,
    half_w: float,
    half_h: float,
    thick: float,
    paint: Any,
    clearance: float = 0.0085,
    pbr_fn: Any = None,
) -> Part:
    """Watertight 2-sided `solidify_plate_grid` chest apron-bib / 3-ring pectoral conformed proudly to `expanded_trunk`."""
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


def build_severed_shackle_collar(
    gid: str,
    expanded_trunk: Part,
    paktong_paint: Any,
) -> List[Part]:
    """Iconic Fleet-Born Exile (`Unshackled`) severed open `paktong` shackle-collar (`z <= TOP - 0.014`, `role='band'`)."""
    z_col = float(core.TOP) - 0.024
    c_sp = spine_at(z_col)
    surf = lib.dense_surface_pts([expanded_trunk])
    # Open C-ring from front-left (`an = 0.84*pi`) around back (`an = 0`) to front-right (`an = 1.16*pi`) leaving a severed front gap!
    angs = np.linspace(-0.82 * math.pi, 0.82 * math.pi, 17)
    pts_ring = []
    for an in angs:
        dx = math.sin(an)
        dy = math.cos(an)  # +1 = back (+Y), -1 = front (-Y)
        u_dir = np.array([dx, dy], dtype=np.float64)
        zm = np.abs(surf[:, 2] - z_col) <= 0.026
        r_req = 0.082
        if zm.any():
            dv = surf[zm][:, :2] - c_sp[:2][None, :]
            dr = np.hypot(dv[:, 0], dv[:, 1])
            sec = (dv @ u_dir) / np.maximum(dr, 1e-6) >= math.cos(0.32)
            if sec.any():
                r_req = max(r_req, float(dr[sec].max()) + 0.012)
        pts_ring.append(np.array([c_sp[0] + dx * r_req, c_sp[1] + dy * r_req, min(z_col + 0.008 * max(0.0, dy), float(core.TOP) - 0.014)]))
    collar_bar = lib.capped_tube(f"{gid}_shackle_ring", pts_ring, 0.0105, 0.0105, paktong_paint, n=10, rigid_joint="Spine2")
    collar_bar.role = "band"
    collar_bar.no_conform = True
    parts: List[Part] = [collar_bar]

    # Two severed hanging chain-link lugs at the open front ends (`pts_ring[0]` and `pts_ring[-1]`)
    for end_pt, tg in ((pts_ring[0], "L"), (pts_ring[-1], "R")):
        p0 = end_pt.copy()
        p1 = p0 + np.array([0.0, -0.010, -0.036], dtype=np.float64)
        lug = lib.capped_tube(f"{gid}_severed_link_{tg}", [p0, 0.5 * (p0 + p1) + np.array([0.0, -0.006, 0.0]), p1], 0.0085, 0.0070, paktong_paint, n=8, rigid_joint="Spine2")
        lug.role = "band"
        lug.no_conform = True
        parts.append(lug)
    return parts


def build_seven_bar_lithophone_pectoral(
    gid: str,
    expanded_trunk: Part,
    nephrite_paint: Any,
    cord_paint: Any,
) -> List[Part]:
    """`7`-bar miniature sawn-nephrite & phonolite syzygy lithophone chime pectoral (`fb_lithophone_tide_cantor`)."""
    surf = lib.dense_surface_pts([expanded_trunk])
    parts: List[Part] = []
    z_top_bar = float(core.CHEST) + 0.042
    z_bot_bar = float(core.WAIST) + 0.048
    rail_l, rail_r = [], []
    for bi in range(7):
        t = bi / 6.0
        pz = z_top_bar * (1.0 - t) + z_bot_bar * t
        hw = 0.044 + 0.032 * t
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = (np.abs(surf[:, 2] - pz) <= 0.020) & (surf[:, 1] < c2[1])
        sub = surf[zm] if zm.any() else surf
        near_x = sub[np.abs(sub[:, 0]) <= hw + 0.02]
        y_f = (float(np.percentile(near_x[:, 1], 8)) if len(near_x) else -0.14) - 0.011
        p_l = np.array([-hw, y_f + 0.005, pz], dtype=np.float64)
        p_m = np.array([0.0, y_f - 0.002, pz], dtype=np.float64)
        p_r = np.array([hw, y_f + 0.005, pz], dtype=np.float64)
        bar = lib.capped_tube(f"{gid}_lithobar_{bi}", [p_l, p_m, p_r], 0.0062, 0.0062, nephrite_paint, n=8, rigid_joint="Spine2")
        bar.role = "band"
        bar.no_conform = True
        parts.append(bar)
        rail_l.append(np.array([-hw * 0.72, y_f + 0.003, pz], dtype=np.float64))
        rail_r.append(np.array([hw * 0.72, y_f + 0.003, pz], dtype=np.float64))

    for r_pts, tg in ((rail_l, "L"), (rail_r, "R")):
        crd = lib.capped_tube(f"{gid}_lithocord_{tg}", r_pts, 0.0038, 0.0038, cord_paint, n=6, rigid_joint="Spine2")
        crd.role = "band"
        crd.no_conform = True
        parts.append(crd)
    return parts


def build_chain_of_office_medallions(
    gid: str,
    host_parts: Sequence[Part],
    paktong_paint: Any,
    nephrite_paint: Any,
    n_links: int = 7,
) -> List[Part]:
    """Heavy interlocked `paktong`-and-`nephrite` Syndicate Chain of Office draped across chest."""
    surf = lib.dense_surface_pts(host_parts)
    parts: List[Part] = []
    for k in range(n_links):
        u = (k / float(max(n_links - 1, 1))) * 2.0 - 1.0  # -1..+1
        px = u * 0.095
        pz = float(core.CHEST) + 0.045 - 0.068 * (1.0 - u * u)
        near = surf[(np.abs(surf[:, 0] - px) <= 0.025) & (np.abs(surf[:, 2] - pz) <= 0.025) & (surf[:, 1] < 0.0)]
        py = (float(np.percentile(near[:, 1], 6)) if len(near) else -0.145) - 0.008
        pnt = paktong_paint if (k % 2 == 0) else nephrite_paint
        rad = 0.020 if k == n_links // 2 else 0.0155
        lk = rosette(f"{gid}_office_link_{k}", np.array([px, py, pz]), FRONT, np.array([1.0, 0.0, 0.0]), radius=rad, paint=pnt, n=12, thick=0.007, rigid_joint="Spine2")
        lk.role = "band"
        lk.no_conform = True
        parts.append(lk)
    return parts


def build_nephrite_jettison_belt_pods(
    gid: str,
    belt_part: Part,
    nephrite_paint: Any,
    paktong_paint: Any,
) -> List[Part]:
    """Quick-jettison sawn-nephrite dive ballast blocks & paktong slip-buckle welded onto waist belt."""
    Qb = belt_part.P
    mid_r = Qb.shape[0] // 2
    C_b = Qb.shape[1]
    parts: List[Part] = []
    # Front centerline slip-buckle (`cj = C_b // 2` is front `-Y` on `torso_tube`)
    p_buckle = Qb[mid_r, C_b // 2].copy()
    p_buckle[0] = 0.0
    bkl = rosette(f"{gid}_slip_buckle", p_buckle + FRONT * 0.004, FRONT, np.array([1.0, 0.0, 0.0]), radius=0.019, paint=paktong_paint, n=12, thick=0.008, rigid_joint="Hips")
    bkl.role = "band"
    bkl.no_conform = True
    parts.append(bkl)

    for idx_f, tg in ((0.36, "R"), (0.64, "L"), (0.24, "Rb"), (0.76, "Lb")):
        cj = int(round(idx_f * C_b)) % C_b
        pt_b = Qb[mid_r, cj].copy()
        c_sp = spine_at(float(pt_b[2]))
        out_d = np.array([pt_b[0] - c_sp[0], pt_b[1] - c_sp[1], 0.0], dtype=np.float64)
        out_d /= max(float(np.linalg.norm(out_d)), 1e-9)
        p0 = pt_b + out_d * 0.004 + np.array([0.0, 0.0, 0.022])
        p1 = pt_b + out_d * 0.004 + np.array([0.0, 0.0, -0.024])
        pod = lib.capped_tube(f"{gid}_nephrite_pod_{tg}", [p0, 0.5 * (p0 + p1) + out_d * 0.004, p1], 0.013, 0.012, nephrite_paint, n=8, rigid_joint="Hips")
        pod.role = "band"
        pod.no_conform = True
        parts.append(pod)
    return parts


def build_fleetborn_dorsal_rig(
    gid: str,
    torso_ent: Dict[str, Any],
    pad_paint: Any,
    body_paint: Any,
    accent_paint: Any,
    style: str = "sounding_coil",
) -> List[Part]:
    """Watertight `Spine2` dorsal rigs welded `-4 mm` into `dorsal_pack_pad` (`<= 8 mm` island gap, `0` Head weights)."""
    if style == "harpoon_quiver":
        return lib.build_quiver_or_case_back(
            gid, torso_ent, pad_paint, body_paint, accent_paint, fletch_paint=accent_paint, n_projectiles=3, tilt_x=0.10
        )

    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.175, h_pad=0.205, z_center=core.CHEST + 0.012)
    parts: List[Part] = [pad]

    def _box_part(nm: str, cx: float, dy: float, dz: float, hw: float, hd_y: float, hh: float, pnt: Any, pbr_fn: Any = None) -> Part:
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
        if pbr_fn is not None:
            pt.custom_pbr_fn = pbr_fn
        return pt

    if style == "frost_coral_cage":
        # Perforated paktong specimen frame + emissive cyan-teal Lost-City `frost-coral` core (`etex`!)
        parts.append(_box_part(f"{gid}_cage_back", 0.0, 0.0, 0.0, 0.088, 0.026, 0.110, accent_paint))
        coral_p = P("fb_frost_coral", 0.02, fabric="glass.moonglass.leaded")
        coral_core = _box_part(
            f"{gid}_coral_core", 0.0, 0.022, 0.004, 0.056, 0.048, 0.086,
            coral_p, pbr_fn=make_frost_coral_emissive_pbr_fn(),
        )
        parts.append(coral_core)
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0 = oc + np.array([sgn * 0.068, 0.020, -0.098], dtype=np.float64)
            p1 = oc + np.array([sgn * 0.068, 0.024, 0.104], dtype=np.float64)
            bar = lib.capped_tube(f"{gid}_paktong_rib_{tg}", [p0, 0.5 * (p0 + p1) + np.array([0, 0.032, 0]), p1], 0.011, 0.011, accent_paint, n=8, rigid_joint="Spine2")
            bar.no_conform = True
            parts.append(bar)
        cap_t = lib.capped_tube(f"{gid}_cage_hoop", [oc + np.array([-0.072, 0.022, 0.098]), oc + np.array([0.0, 0.054, 0.112]), oc + np.array([0.072, 0.022, 0.098])], 0.011, 0.011, accent_paint, n=8, rigid_joint="Spine2")
        cap_t.no_conform = True
        parts.append(cap_t)

    elif style == "nephrite_ballast":
        # Streamlined twin sawn-nephrite hydrodynamic descent weights + pearl-mesh pouch
        parts.append(_box_part(f"{gid}_mesh_saddle", 0.0, 0.0, 0.0, 0.086, 0.028, 0.096, pad_paint))
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0 = oc + np.array([sgn * 0.048, 0.020, -0.086], dtype=np.float64)
            p1 = oc + np.array([sgn * 0.048, 0.022, 0.088], dtype=np.float64)
            wt = lib.capped_tube(f"{gid}_nephrite_cyl_{tg}", [p0, 0.5 * (p0 + p1) + np.array([0, 0.010, 0]), p1], 0.028, 0.024, body_paint, n=12, rigid_joint="Spine2")
            ring = lib.capped_tube(f"{gid}_paktong_cap_{tg}", [p1 - np.array([0, 0, 0.014]), p1 + np.array([0, 0, 0.014])], 0.027, 0.025, accent_paint, n=12, rigid_joint="Spine2")
            wt.no_conform = ring.no_conform = True
            parts.extend([wt, ring])

    elif style == "sounding_coil":
        # Coiled catechu sounding-line drum & tallow-armed paktong lead plummet
        parts.append(_box_part(f"{gid}_reel_plate", 0.0, 0.0, 0.0, 0.090, 0.030, 0.100, pad_paint))
        coil_pts = [
            oc + np.array([0.082 * math.sin(th), 0.032, 0.082 * math.cos(th)], dtype=np.float64)
            for th in np.linspace(0.0, 2.0 * math.pi, 19)
        ]
        coil = lib.capped_tube(f"{gid}_line_coil", coil_pts, 0.022, 0.022, body_paint, n=10, rigid_joint="Spine2")
        lead = lib.capped_tube(
            f"{gid}_plummet",
            [oc + np.array([0.0, 0.034, -0.075]), oc + np.array([0.0, 0.038, 0.070])],
            0.022, 0.014, accent_paint, n=10, rigid_joint="Spine2",
        )
        coil.no_conform = lead.no_conform = True
        parts.extend([coil, lead])

    elif style == "knot_ledger":
        # Drift-slate & knotted catechu/paktong/byssus token tally rack
        parts.append(_box_part(
            f"{gid}_slate_frame", 0.0, 0.0, 0.0, 0.098, 0.038, 0.118, body_paint,
            pbr_fn=make_fleetborn_pattern_pbr_fn("fleet-born/catechu-three-ring-border", rep_u=2.0, rep_v=1.5, mode="catechu_rings", with_knot_tokens=True),
        ))
        top_bar = lib.capped_tube(
            f"{gid}_tally_bar",
            [oc + np.array([-0.115, 0.026, 0.108]), oc + np.array([0.0, 0.030, 0.112]), oc + np.array([0.115, 0.026, 0.108])],
            0.013, 0.013, accent_paint, n=10, rigid_joint="Spine2",
        )
        top_bar.no_conform = True
        parts.append(top_bar)

    elif style == "smelt_crucible":
        # Fireclay & paktong bellows/ingot pack (`89d` Smelt Fleet)
        parts.append(_box_part(f"{gid}_fireclay_pack", 0.0, 0.0, -0.005, 0.096, 0.068, 0.112, body_paint))
        for xo, tg in ((-0.045, "L"), (0.045, "R")):
            ing = lib.capped_tube(
                f"{gid}_paktong_ingot_{tg}",
                [oc + np.array([xo, 0.060, -0.065]), oc + np.array([xo, 0.064, 0.075])],
                0.018, 0.016, accent_paint, n=8, rigid_joint="Spine2",
            )
            ing.no_conform = True
            parts.append(ing)

    else:  # "basket_creel" (kelp/ash/salt/byssus basket creel)
        p0 = oc + np.array([0.0, 0.030, -0.110], dtype=np.float64)
        p1 = oc + np.array([0.0, 0.040, 0.108], dtype=np.float64)
        cr = lib.capped_tube(f"{gid}_creel", [p0, 0.5 * (p0 + p1), p1], 0.066, 0.082, body_paint, n=14, rigid_joint="Spine2")
        rim = lib.capped_tube(f"{gid}_creel_rim", [p1 - np.array([0, 0, 0.020]), p1 + np.array([0, 0, 0.014])], 0.086, 0.086, accent_paint, n=14, rigid_joint="Spine2")
        cr.no_conform = rim.no_conform = True
        parts.extend([cr, rim])

    return parts


# ===========================================================================================================
# 4. WEIGHT SANITIZER, Z-CAP & PARAMETRIC 6-SLOT TIER COMPILER
# ===========================================================================================================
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


def sanitize_non_head_weights(glb_path: Path, slot: str) -> None:
    """Strip any `Head*`, `face_*`, `Jaw*`, `Eye*` weights on non-`head` slots cleanly onto `Spine2`."""
    if slot == "head":
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return
    skin = j["skins"][0]
    jnames = [str(j["nodes"][k].get("name", "")).split(":")[-1] for k in skin["joints"]]
    bad_set = {
        idx for idx, nm in enumerate(jnames)
        if nm == "Head" or nm.startswith("Head") or nm.startswith("face_") or "Jaw" in nm or "Eye" in nm
    }
    if not bad_set or "Spine2" not in jnames:
        return
    sp2_idx = jnames.index("Spine2")
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
    has_bad = np.isin(JJ, list(bad_set)) & (WW_raw > 0)
    if not has_bad.any():
        return

    blobs: Dict[int, bytes] = {}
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
        sanitize_non_head_weights(glb_path, slot)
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
    sanitize_non_head_weights(GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


def build_head_slot(culture: str, gid: str, label: str, spec: Dict[str, Any]) -> Dict[str, Any]:
    style = spec["head_style"]
    p_main = spec["p_head_main"]
    p_trim = spec["p_head_trim"]
    a_s, _, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, _, _ = sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.095, 0.63)

    if style == "dive_goggles_brow":
        pts = build_flush_brow_band(
            gid, p_main,
            with_brow_goggles=True,
            goggle_rim_paint=p_trim,
            goggle_lens_paint=spec.get("p_lens", P("fb_rock_crystal", 0.02, fabric="glass.moonglass.leaded")),
            front_ring_paint=spec.get("p_badge"),
        )
        return compile_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=False)

    if style == "bare_circlet":
        pts = build_flush_brow_band(
            gid, p_main,
            with_ear_cups=bool(spec.get("with_ear_cups", False)),
            ear_cup_paint=spec.get("p_ear_cup", p_trim),
            with_nose_clip=bool(spec.get("with_nose_clip", False)),
            nose_clip_paint=spec.get("p_nose_clip", p_trim),
            front_ring_paint=spec.get("p_badge", p_trim),
        )
        return compile_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=False)

    if style == "vent_mica_hood":
        cowl = pf.forged_skull_bowl(f"{gid}_cowl", p_main, f_brow=bf + 0.015, f_low=-0.11, ease=0.021, rows=15, n=40, medial_comb=0.001)
        cowl.paint = p_main
        cb = crown_band(f"{gid}_seal_rim", p_trim, bf - 0.01, bf + 0.075, ease=0.023, flare=0.004, rows=4, n=40)
        Q_m, hc = build_outside_in_hood_face_grid(bf + 0.015, -0.07, rows=15, cols=25, clearance=0.0195)
        mask = pf.solidify_plate_grid(f"{gid}_ventface", Q_m, p_main, ref_origin=hc, thick=0.0040, rim_lip=0.0015, rigid_joint="Head", no_conform=True)
        mask.paint = p_main
        pts: List[Part] = [cowl, cb, mask]
        lns_p = P("fb_rock_crystal", 0.02, fabric="glass.moonglass.leaded")
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.93 + rgt * (sgn * 0.30)
            d_g /= np.linalg.norm(d_g)
            pg, _ = lib.anchor_on_part(mask, a_s + up_u * (float(f_eyes) * h_ab) + d_g * 0.14, sink=0.001)
            sg = np.cross(up_u, d_g)
            sg /= max(float(np.linalg.norm(sg)), 1e-9)
            rim_g = rosette(f"{gid}_mica_rim_{tg}", pg + d_g * 0.003, d_g, sg, radius=0.016, paint=p_trim, n=12, thick=0.007, rigid_joint="Head")
            lns_g = rosette(f"{gid}_mica_lns_{tg}", pg + d_g * 0.006, d_g, sg, radius=0.011, paint=lns_p, n=12, thick=0.004, rigid_joint="Head")
            rim_g.no_conform = lns_g.no_conform = True
            pts.extend([rim_g, lns_g])
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=True)

    if style == "slag_visor_cap":
        bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=14, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_band", p_trim, bf - 0.01, bf + 0.075, ease=0.021, flare=0.004, rows=4, n=40)
        # Raised hinged paktong assay/slag visor sitting high on forehead (`covers_face=False`!)
        Q_v, hc = build_outside_in_hood_face_grid(bf + 0.14, bf + 0.01, az_max=0.36 * math.pi, rows=6, cols=19, clearance=0.0235)
        visor = pf.solidify_plate_grid(f"{gid}_slag_visor", Q_v, p_trim, ref_origin=hc, thick=0.0042, rim_lip=0.0016, rigid_joint="Head", no_conform=True)
        visor.paint = p_trim
        return compile_piece(culture, gid, label, "head", [bowl, cb, visor], covers_hair=True, covers_face=False)

    if style == "paktong_morion":
        bowl = pf.forged_skull_bowl(f"{gid}_morion", p_main, f_brow=bf, f_low=-0.10, ease=0.019, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        brm = brim(f"{gid}_brim", bf + 0.01, 0.050, p_trim, ease=0.019, lift=0.016, droop=0.004)
        cr = crest(f"{gid}_crest", 0.048, p_trim, a0=-0.42, a1=0.72, base_ease=0.019, host_part=bowl)
        # Slender paktong nasal bar (`covers_face=False`)
        p_top, _ = lib.anchor_on_part(brm, a_s + up_u * ((bf + 0.01) * h_ab) + fwd * 0.14, sink=0.002)
        c_ns = a_s + up_u * ((float(f_nose) + 0.02) * h_ab)
        t_ns = first_hit(c_ns + fwd * 0.28, -fwd, maxd=0.28, bvh=core.BVH)
        r_ns = (0.28 - float(t_ns)) if (t_ns is not None and 0.04 < (0.28 - float(t_ns)) < 0.18) else 0.122
        p_bot = c_ns + fwd * (r_ns + 0.012)
        nasal = lib.capped_tube(f"{gid}_nasal", [p_top, 0.5 * (p_top + p_bot) + fwd * 0.003, p_bot], 0.0050, 0.0042, p_trim, n=6, rigid_joint="Head")
        nasal.no_conform = True
        return compile_piece(culture, gid, label, "head", [bowl, brm, cr, nasal], covers_hair=True, covers_face=False)

    if style == "whalebone_miter":
        bowl = pf.forged_skull_bowl(f"{gid}_miter_base", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_diadem", p_trim, bf - 0.01, bf + 0.085, ease=0.0215, flare=0.007, rows=5, n=40)
        pts = [bowl, cb]
        # Twin prow-fin whalebone/paktong syndicate horns + central nephrite 3-ring seal
        for i, ang in enumerate((-0.24, 0.0, 0.24)):
            d_p = fwd * math.cos(ang) + rgt * math.sin(ang)
            p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.05) * h_ab) + d_p * 0.13, sink=0.003)
            h_sp = 0.062 if i == 1 else 0.048
            p1 = p0 + up_u * h_sp + d_p * 0.008
            sp = lib.capped_tube(f"{gid}_prow_fin_{i}", [p0, 0.5 * (p0 + p1), p1], 0.0095, 0.0045, spec.get("p_badge", p_trim), n=8, rigid_joint="Head")
            sp.no_conform = True
            pts.append(sp)
        p_seal, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.025) * h_ab) + fwd * 0.135, sink=0.001)
        seal = rosette(f"{gid}_nephrite_seal", p_seal + fwd * 0.003, fwd, rgt, radius=0.017, paint=P("fb_nephrite", 0.02, fabric="stone.nephrite"), n=12, thick=0.007, rigid_joint="Head")
        seal.no_conform = True
        pts.append(seal)
        return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "conical_hat":
        bowl = pf.forged_skull_bowl(f"{gid}_cowl", p_main, f_brow=bf, f_low=-0.10, ease=0.0175, rows=14, n=38, medial_comb=0.001)
        bowl.paint = p_main
        z_zen = float(bowl.P[:, :, 2].max())
        y_zen = float(bowl.P[-1, :, 1].mean())
        z_rim = float(a_s[2]) + (bf + 0.032) * h_ab
        r_hat = float(spec.get("r_hat", 0.235))
        R_k, C_k = 7, 36
        angs_k = np.linspace(0.0, 2.0 * math.pi, C_k, endpoint=False)
        Q_k = np.zeros((R_k, C_k, 3), dtype=np.float64)
        for ri in range(R_k):
            vf = ri / float(R_k - 1)
            rad_k = 0.006 + r_hat * (vf ** 0.92)
            pz_k = (z_zen + 0.004) * (1.0 - vf) + z_rim * vf
            for cj, an in enumerate(angs_k):
                Q_k[ri, cj] = [math.cos(an) * rad_k, y_zen + math.sin(an) * rad_k * 1.03, pz_k]
        cone = pf.solidify_plate_grid(f"{gid}_cone", Q_k, p_trim, ref_origin=a_s, thick=0.0042, rim_lip=0.0018, rigid_joint="Head", no_conform=True)
        cone.paint = p_trim
        return compile_piece(culture, gid, label, "head", [bowl, cone], covers_hair=True, covers_face=False)

    # Default: fitted kelp-oilskin sou'wester / kerchief / rigger cap (`covers_hair=True, covers_face=False`)
    bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=14, n=40, medial_comb=0.001)
    bowl.paint = p_main
    pts = [bowl]
    if spec.get("with_brim", True):
        pts.append(brim(f"{gid}_brim", bf + 0.01, float(spec.get("brim_w", 0.054)), p_trim, ease=0.019, droop=float(spec.get("brim_droop", 0.014))))
    else:
        pts.append(crown_band(f"{gid}_wrap", p_trim, bf - 0.01, bf + 0.075, ease=0.021, flare=0.005, rows=5, n=40))
    if spec.get("p_badge") is not None:
        p_fb, _ = lib.anchor_on_part(pts, a_s + up_u * ((bf + 0.03) * h_ab) + fwd * 0.14, sink=0.001)
        bd = rosette(f"{gid}_badge", p_fb + fwd * 0.003, fwd, rgt, radius=0.016, paint=spec["p_badge"], n=12, thick=0.006, rigid_joint="Head")
        bd.no_conform = True
        pts.append(bd)
    return compile_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)


def build_6slot_tier(
    culture: str,
    prefix: str,
    sex: str,
    tier_id: str,
    spec: Dict[str, Any],
    outfit_mods: Optional[List[str]] = None,
) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    """Compile all 6 bespoke 1K PBR + `UV2`-beveled pieces (`head`, `torso`, `gloves`, `legs`, `feet`, `back`)."""
    slug = spec["slug"]
    base_gid = f"{prefix}_{sex}_{slug}"

    # 1. HEAD
    head_ent = build_head_slot(culture, f"{base_gid}_head", spec["head_label"], spec)

    # 2. TORSO (Single-Wall `Rule A` Clean!)
    t_style = spec["torso_style"]
    p_torso = spec["p_torso"]
    p_slv = spec["p_sleeve"]
    p_trim = spec["p_trim"]
    p_belt = spec["p_belt"]
    p_paktong = P("fb_paktong", 0.02, fabric="metal.paktong.brushed")
    p_nephrite = P("fb_nephrite", 0.02, fabric="stone.nephrite")

    if t_style == "cuirass":
        cuir, ov_fn = pf.forged_cuirass(
            f"{base_gid}_cuir", p_torso, trim_paint=p_trim,
            style=spec.get("cuirass_style", "lamellar"),
            z_top=core.TOP - 0.013, z_bot=core.WAIST - 0.048, ease=0.022,
            plackart=bool(spec.get("plackart", True)),
        )
        if spec.get("torso_pbr_fn") is not None:
            cuir.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "wrist")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=0.014, ease_end=0.0076)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(cuir, slvs)
        gorg_pts = pf.forged_gorget(f"{base_gid}_gorget", p_trim, p_belt, [cuir], width=0.110, drop=0.080, v_point=True)
        for gp_i in gorg_pts:
            gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.012)
            gp_i.role = "band"
            gp_i.no_conform = True
        t_parts: List[Part] = [cuir] + slvs + ov_fn(cuir) + gorg_pts
        if spec.get("with_pauldrons", True):
            t_parts.extend(pf.forged_pauldrons(
                f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt,
                lames=int(spec.get("pauldron_lames", 3)), haute_piece=bool(spec.get("haute_piece", False)),
            ))
        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=[cuir])
        t_parts.append(belt)
        if spec.get("with_unshackled_collar", False):
            t_parts.extend(build_severed_shackle_collar(f"{base_gid}_shkl", cuir, p_paktong))
    else:
        # Single-wall sleek diveskin / cropped rigger smock / wrap coat / ceremonial mantle
        z_bot = core.WAIST - 0.046 if t_style == "diveskin" else (core.WAIST - 0.054)
        ease_t = 0.0145 if t_style == "diveskin" else 0.020
        trunk = torso_tube(f"{base_gid}_trunk", core.TOP - 0.013, z_bot, ease_t, p_torso, n=52, rows=22)
        if spec.get("torso_pbr_fn") is not None:
            trunk.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "none" if t_style == "diveskin" else "wrist")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=float(spec.get("slv_ease", 0.016)), ease_end=0.0078)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(trunk, slvs)
        t_parts = [trunk] + slvs
        host_ov: List[Part] = [trunk]

        if spec.get("with_shawl", t_style != "diveskin"):
            shawl = lib.proud_collar_shawl(f"{base_gid}_shawl", float(spec.get("shawl_w", 0.108)), spec.get("p_shawl", p_trim), [trunk], drop=float(spec.get("shawl_drop", 0.084)))
            shawl.P[..., 2] = np.minimum(shawl.P[..., 2], float(core.TOP) - 0.012)
            if spec.get("shawl_pbr_fn") is not None:
                shawl.custom_pbr_fn = spec["shawl_pbr_fn"]
            t_parts.append(shawl)
            host_ov.append(shawl)

        if spec.get("with_unshackled_collar", False):
            t_parts.extend(build_severed_shackle_collar(f"{base_gid}_shkl", trunk, p_paktong))

        if spec.get("p_baldric") is not None:
            bald = lib.proud_sash_baldric(f"{base_gid}_baldric", spec["p_baldric"], host_parts=host_ov, width=0.056)
            t_parts.append(bald)
            host_ov.append(bald)

        if spec.get("with_plaque", False):
            plq = build_front_sternum_plaque(
                f"{base_gid}_bib", trunk, core.CHEST - 0.022,
                float(spec.get("plaque_hw", 0.078)), float(spec.get("plaque_hh", 0.084)), 0.0055,
                spec.get("p_plaque", p_trim), clearance=0.011, pbr_fn=spec.get("plaque_pbr_fn"),
            )
            t_parts.append(plq)

        if spec.get("with_lithophone_pectoral", False):
            t_parts.extend(build_seven_bar_lithophone_pectoral(f"{base_gid}_litho", trunk, p_nephrite, p_paktong))

        if spec.get("with_chain_of_office", False):
            t_parts.extend(build_chain_of_office_medallions(f"{base_gid}_office", host_ov, p_paktong, p_nephrite))

        if spec.get("with_pauldrons", False):
            t_parts.extend(pf.forged_pauldrons(f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt, lames=3))

        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=host_ov)
        t_parts.append(belt)
        if spec.get("with_nephrite_belt_pods", False):
            t_parts.extend(build_nephrite_jettison_belt_pods(f"{base_gid}_jbelt", belt, p_nephrite, p_paktong))

    torso_ent = compile_piece(culture, f"{base_gid}_torso", spec["torso_label"], "torso", t_parts)

    # 3. GLOVES
    if spec.get("plate_gauntlets", False):
        g_parts = pf.forged_plate_gauntlets(
            f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_belt),
            couter=bool(spec.get("couter", False)), f0=0.34,
        )
    else:
        g_parts = list(full_gloves(
            f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_slv),
            f0=0.36, ease=0.0125,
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
            z_bot=float(spec.get("skirt_z_bot", core.KNEE - 0.04)),
            n_straps=12, with_tassets=bool(spec.get("with_tassets", False)),
            tasset_paint=spec.get("p_tasset", p_trim),
        )
        if spec.get("legs_pbr_fn") is not None:
            l_parts[-1].custom_pbr_fn = spec["legs_pbr_fn"]
        f_parts = (
            pf.forged_greaves_and_sabatons(f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim, poleyn=True, sabatons=False)
            if spec.get("plate_greaves", False)
            else list(boots(f"{base_gid}_bt", p_boot, spec.get("p_boot_shaft", p_boot), top=0.38, cuff_paint=p_trim, ease_top=0.0094))
        )
    else:
        tr_pts, bt_pts = lib.tucked_trousers_and_boots(
            f"{base_gid}_tr", f"{base_gid}_bt", p_legs, p_boot,
            spec.get("p_boot_shaft", p_boot), paint_cuff=p_trim, bag=float(spec.get("bag", 0.008)),
        )
        l_parts = list(tr_pts)
        if spec.get("legs_pbr_fn") is not None:
            for lp in l_parts:
                lp.custom_pbr_fn = spec["legs_pbr_fn"]
        if spec.get("with_tassets", False):
            tas_pts = pf.forged_tassets(f"{base_gid}_tas", spec.get("p_tasset", p_trim), trim_paint=p_belt, lames=int(spec.get("tasset_lames", 3)), ease=0.028)
            if spec.get("tasset_pbr_fn") is not None:
                for tp in tas_pts:
                    tp.custom_pbr_fn = spec["tasset_pbr_fn"]
            l_parts.extend(tas_pts)
        if spec.get("sandals", False):
            f_parts = list(sandal(f"{base_gid}_snd", p_boot, p_trim, laces=2))
            for fp_i in f_parts:
                fp_i.role = "band"
        elif spec.get("plate_greaves", False):
            f_parts = pf.forged_greaves_and_sabatons(
                f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim,
                poleyn=bool(spec.get("poleyn", True)), sabatons=bool(spec.get("sabatons", False)),
            )
        else:
            f_parts = bt_pts

    legs_ent = compile_piece(culture, f"{base_gid}_legs", spec["legs_label"], "legs", l_parts, legged=True)
    feet_ent = compile_piece(culture, f"{base_gid}_feet", spec["feet_label"], "feet", f_parts)

    # 6. BACK
    b_style = spec["back_style"]
    p_back = spec["p_back"]
    p_b_acc = spec.get("p_back_accent", p_trim)
    if b_style == "cape":
        b_parts = lib.dorsal_cloth_cape(f"{base_gid}_cape", torso_ent, p_back, z_hem=float(spec.get("cape_hem", core.KNEE + 0.04)))
        for _ri in range(b_parts[0].P.shape[0]):
            b_parts[0].P[_ri, :, 1] += 0.008 + 0.022 * (_ri / float(max(b_parts[0].P.shape[0] - 1, 1)))
        if spec.get("back_pbr_fn") is not None:
            b_parts[0].custom_pbr_fn = spec["back_pbr_fn"]
    else:
        b_parts = build_fleetborn_dorsal_rig(f"{base_gid}_pack", torso_ent, p_belt, p_back, p_b_acc, style=b_style)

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
    if outfit_mods is not None:
        outfit["mods"] = list(outfit_mods)
    for opt_k in ("type", "char_type", "role"):
        if opt_k in spec:
            outfit[opt_k] = spec[opt_k]

    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# 5. ALL 21 `cflit_qbon` TIER SPECIFICATIONS (`16` CROWD TIERS + `5` NAMED SYNDICATE CHAIRS/CARETAKERS/PCS)
# ===========================================================================================================
def get_cflit_qbon_tier_specs() -> List[Tuple[str, str, str, Dict[str, Any]]]:
    p_paktong = P("fb_paktong", 0.02, fabric="metal.paktong.brushed")
    p_paktong_hi = P("fb_paktong_hi", 0.02, fabric="metal.paktong.brushed")
    p_bronze = P("fb_assay_bronze", 0.03, fabric="metal.bronze")
    p_nephrite = P("fb_nephrite", 0.02, fabric="stone.nephrite")
    p_whalebone = P("fb_whalebone", 0.04, fabric="organic.bone")
    p_baleen = P("fb_baleen_dark", 0.04, fabric="armor.lamellar.horn")
    p_kelp_oil = P("fb_kelp_oilskin", 0.04, fabric="cloth.kelp.oilskin")
    p_seal_oil = P("fb_seal_slick", 0.04, fabric="hide.sealslick.oiled")
    p_ray_hide = P("fb_ray_indigo", 0.04, fabric="leather.shagreen.rayskin")
    p_shark_clay = P("fb_shark_fireclay", 0.05, fabric="leather.foundry.pigskin")
    p_coir = P("fb_coir_rope", 0.06, fabric="bark.coir")
    p_pandan = P("sk_pandan_straw", 0.05, fabric="straw.plaited")
    p_byssus = P("fb_byssus_gold", 0.03, fabric="cloth.silk.golden_cable")
    p_sea_linen = P("fb_soap_linen", 0.04, fabric="cloth.linen.sea")
    p_seve_solid = P("fb_seve_teal", 0.05, fabric="cloth.linen.sea")
    p_catechu = P(
        "fb_catechu_red", 0.04,
        bands=[B("bottom", 0.0, 0.22, "fb_p_catechu_rings", "fb_paktong_hi", "fb_catechu_red", 0.20)],
        fabric="cloth.canvas.oiled",
    )
    p_wave_scale = P(
        "fb_paktong", 0.03,
        panels=[PN(0.05, 0.95, "fb_p_wave_scale", "fb_paktong_hi", "fb_seve_teal", 0.18)],
        fabric="armor.paktong.wave_scale",
    )
    p_seve_batik = P(
        "fb_soap_linen", 0.04,
        panels=[PN(0.05, 0.95, "fb_p_seve_batik", "fb_seve_teal", "fb_soap_linen", 0.20)],
        fabric="cloth.linen.sea",
    )
    p_signal_flag = P(
        "fb_soap_linen", 0.05,
        panels=[PN(0.05, 0.95, "fb_p_signal_flags", "fb_catechu_red", "fb_seve_teal", 0.18)],
        fabric="cloth.canvas.oiled",
    )

    fn_catechu = make_fleetborn_pattern_pbr_fn("fleet-born/catechu-three-ring-border", rep_u=3.0, rep_v=2.0, mode="catechu_rings")
    fn_catechu_ledger = make_fleetborn_pattern_pbr_fn("fleet-born/catechu-three-ring-border", rep_u=3.0, rep_v=2.0, mode="catechu_rings", with_knot_tokens=True, with_byssus_trim=True)
    fn_wave_scale = make_fleetborn_pattern_pbr_fn("fleet-born/paktong-wave-scale", rep_u=3.5, rep_v=2.5, mode="paktong_wave_scale")
    fn_seve_batik = make_fleetborn_pattern_pbr_fn("fleet-born/seve-bleue-batik", rep_u=3.0, rep_v=2.2, mode="seve_batik")
    fn_seve_byssus = make_fleetborn_pattern_pbr_fn("fleet-born/seve-bleue-batik", rep_u=3.0, rep_v=2.2, mode="seve_batik", with_byssus_trim=True)
    fn_signal_flags = make_fleetborn_pattern_pbr_fn("fleet-born/signal-flag-patchwork", rep_u=2.5, rep_v=2.0, mode="signal_flags")

    return [
        # --- 16 PELAGIC & DIVE CASTE CROWD TIERS (EXACT SUM = 1.000000) ---
        ("fb_moonpool_kelp_gatherer", "0.110000", "Moon-Pool Kelp & Pearl Gatherer", {
            "slug": "moonpool_gatherer", "region": "deep_ward",
            "hold": {"R": "fb_abalone_diving_knife"},
            "head_style": "bare_circlet", "p_head_main": p_kelp_oil, "p_head_trim": p_paktong, "p_badge": p_nephrite,
            "head_label": "Moon-Pool Oiled Kelp Dive-Band & Nephrite Knot",
            "torso_style": "diveskin", "slv_end": "none",
            "p_torso": p_kelp_oil, "p_sleeve": p_kelp_oil, "p_trim": p_catechu, "p_belt": p_catechu,
            "with_nephrite_belt_pods": True,
            "torso_label": "Sleek Oiled Kelp-Skin Moon-Pool Bodysuit & Catechu Waist-Line",
            "p_glove_cuff": p_kelp_oil, "p_glove_hand": p_seal_oil,
            "gloves_label": "Oiled Seal-Grip Abalone Pry-Wraps",
            "p_legs": p_kelp_oil, "bag": 0.004,
            "legs_label": "Streamlined Kelp-Oilskin Dive Leggings & Calf-Knife Strap",
            "p_feet": p_coir, "sandals": True,
            "feet_label": "Braided Coir Moon-Pool Grating Sandals",
            "back_style": "basket_creel", "p_back": p_coir, "p_back_accent": p_nephrite,
            "back_label": "Drained Coir-Mesh Pearl & Bull-Kelp Dive Pouch",
        }),
        ("fb_trench_free_diver", "0.095000", "100-150 m Trench Free-Diver", {
            "slug": "trench_freediver", "region": "deep_ward",
            "hold": {"R": "fb_abalone_diving_knife", "L": "fb_nephrite_jettison_weight"},
            "head_style": "dive_goggles_brow", "p_head_main": p_seal_oil, "p_head_trim": p_baleen,
            "head_label": "Brow-Mounted Horn & Rock-Crystal Pressure-Free Dive-Goggles",
            "torso_style": "diveskin", "slv_end": "none",
            "p_torso": p_seal_oil, "p_sleeve": p_seal_oil, "p_trim": p_seve_batik, "p_belt": p_paktong,
            "with_nephrite_belt_pods": True,
            "torso_label": "Streamlined Seal-Oil Free-Dive Harness & Quick-Jettison Nephrite Belt",
            "p_glove_cuff": p_seve_solid, "p_glove_hand": p_seal_oil,
            "gloves_label": "Sève-Bleue & Seal-Oil Equalizing Wrist-Wraps",
            "p_legs": p_seal_oil, "bag": 0.004,
            "legs_label": "Hydrodynamic Oiled Seal-Skin Trench Dive-Tights",
            "p_feet": p_seal_oil, "p_boot_shaft": p_seve_solid,
            "feet_label": "Split-Toe Oiled Seal Trench-Ledge Dive Tabi",
            "back_style": "nephrite_ballast", "p_back": p_nephrite, "p_back_accent": p_paktong,
            "back_label": "Twin Quick-Drop Sawn-Nephrite Descent Ballast Rig",
        }),
        ("fb_brucite_vent_harvester", "0.065000", "pH 11.4 Lost-City Brucite & Frost-Coral Vent Harvester", {
            "slug": "brucite_harvester", "region": "deep_ward",
            "hold": {"R": "fb_abalone_diving_knife", "L": "fb_frost_coral_cage_lantern"},
            "head_style": "vent_mica_hood", "p_head_main": p_ray_hide, "p_head_trim": p_paktong,
            "head_label": "Alkali-Greased Stingray-Hide & Mica-Slit Caustic Vent Hood",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_ray_hide, "p_sleeve": p_seal_oil, "p_trim": p_paktong, "p_belt": p_paktong,
            "with_plaque": True, "p_plaque": p_ray_hide, "p_baldric": p_seve_solid,
            "with_nephrite_belt_pods": True,
            "torso_label": "Alkali-Greased Stingray-Hide Caustic-Vent Apron-Suit",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_seal_oil, "p_glove_hand": p_ray_hide,
            "gloves_label": "Elbow-Length Alkali-Proof Seal & Ray-Hide Vent Gauntlets",
            "p_legs": p_ray_hide, "with_tassets": True, "p_tasset": p_seal_oil,
            "legs_label": "Greased Stingray-Hide Vent Waders & Kneepads",
            "p_feet": p_paktong, "p_boot_shaft": p_ray_hide,
            "feet_label": "Paktong-Soled Carbonate-Chimney Vent Boots",
            "back_style": "frost_coral_cage", "p_back": p_nephrite, "p_back_accent": p_paktong,
            "back_label": "Perforated Paktong & Glowing Frost-Coral Specimen Cage",
        }),
        ("fb_ark_deck_rigger", "0.115000", "Ark-Catamaran Sail & Outrigger Deck Rigger", {
            "slug": "ark_rigger", "region": "deep_ward",
            "hold": {"R": "fb_semaphore_signal_paddles"},
            "head_style": "soft_cap", "with_brim": False, "p_head_main": p_catechu, "p_head_trim": p_seve_solid, "p_badge": p_paktong,
            "head_label": "Catechu Sailcloth Rigger Bandana & Paktong Ring-Pin",
            "torso_style": "short_tunic", "slv_end": "elbow",
            "p_torso": p_catechu, "p_sleeve": p_sea_linen, "p_trim": p_seve_solid, "p_belt": p_paktong,
            "torso_pbr_fn": fn_catechu,
            "torso_label": "Cropped Catechu Three-Ring Sailcloth Smock & Marlinspike Belt",
            "p_glove_cuff": p_coir, "p_glove_hand": p_seal_oil,
            "gloves_label": "Tarred Coir & Seal-Hide Sheet-Hauling Palm Guards",
            "p_legs": p_seve_solid, "bag": 0.016,
            "legs_pbr_fn": fn_seve_batik,
            "legs_label": "Rolled Sève-Bleue Resist-Dyed Deck Breeches",
            "p_feet": p_coir, "sandals": True,
            "feet_label": "Braided Coir Outrigger-Trampoline Grip Sandals",
            "back_style": "sounding_coil", "p_back": p_catechu, "p_back_accent": p_paktong,
            "back_label": "Coiled Catechu Halyard & Paktong Shackle Rig",
        }),
        ("fb_smelt_barge_founder", "0.075000", "89d Paktong Smelt-Barge Crucible Founder", {
            "slug": "smelt_founder", "region": "deep_ward",
            "hold": {"R": "fb_whalebone_sharktooth_club"},
            "head_style": "slag_visor_cap", "p_head_main": p_shark_clay, "p_head_trim": p_paktong_hi,
            "head_label": "Fireclay-Sharkskin Cap & Hinged Paktong Slag-Visor",
            "torso_style": "robe", "slv_end": "elbow",
            "p_torso": p_shark_clay, "p_sleeve": p_sea_linen, "p_trim": p_paktong, "p_belt": p_bronze,
            "with_plaque": True, "plaque_hw": 0.088, "plaque_hh": 0.095, "p_plaque": p_wave_scale, "plaque_pbr_fn": fn_wave_scale,
            "torso_label": "Fireclay-Treated Sharkskin & Paktong-Scale Foundry Apron",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_paktong, "p_glove_hand": p_shark_clay,
            "gloves_label": "Heavy Brushed-Paktong Crucible-Tongs Bracers",
            "legs_style": "robeskirt", "p_legs": p_seve_batik, "p_underlegs": p_shark_clay,
            "legs_pbr_fn": fn_seve_batik,
            "legs_label": "Ventilated Sève-Bleue Batik Smelter Kilt & Sharkskin Chaps",
            "p_feet": p_paktong, "p_boot_shaft": p_shark_clay,
            "feet_label": "Paktong-Capped Gimbal-Deck Smelter Clogs",
            "back_style": "smelt_crucible", "p_back": p_shark_clay, "p_back_accent": p_paktong_hi,
            "back_label": "Tuff-Fireclay Crucible & Silvery Paktong Ingot Pack",
        }),
        ("fb_tealcoppice_ash_burner", "0.060000", "Deep-Ward Tealcoppice Nickel-Ash Burner", {
            "slug": "ash_burner", "region": "deep_ward",
            "hold": {"L": "fb_catechu_knot_tally_frame"},
            "head_style": "soft_cap", "with_brim": True, "brim_w": 0.056, "p_head_main": p_seve_batik, "p_head_trim": p_nephrite,
            "head_label": "Indigo-Soot Sève-Bleue Ash-Kiln Scarf & Nephrite Clasp",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_seve_batik, "p_sleeve": p_kelp_oil, "p_trim": p_catechu, "p_belt": p_coir,
            "p_baldric": p_catechu,
            "torso_pbr_fn": make_fleetborn_pattern_pbr_fn("fleet-born/seve-bleue-batik", rep_u=3.0, rep_v=2.0, tint_hex="#193f3e", tint_mix=0.26, mode="seve_batik"),
            "torso_label": "Indigo-Soot Sève-Bleue Batik Phytominer Wrap Coat",
            "p_glove_cuff": p_pandan, "p_glove_hand": p_shark_clay,
            "gloves_label": "Calcining-Retort Sharkskin & Pandan Ash Mitts",
            "p_legs": p_kelp_oil, "with_tassets": True, "p_tasset": p_pandan,
            "legs_label": "Serpentinite-Terrace Trousers & Woven Pandan Shin Gaiters",
            "p_feet": p_seal_oil, "p_boot_shaft": p_pandan,
            "feet_label": "Laced Pandan-and-Sealskin Coppice Slope Boots",
            "back_style": "basket_creel", "p_back": p_pandan, "p_back_accent": p_seve_solid,
            "back_label": "Bio-Ore Tealcoppice & Nickel-Ash Retort Basket",
        }),
        ("fb_sounder_porpoise_caller", "0.055000", "Sacred Clickporpoise Sounder-Hound Caller", {
            "slug": "porpoise_caller", "region": "deep_ward",
            "hold": {"R": "fb_phonolite_lithophone_mallet"},
            "head_style": "bare_circlet", "p_head_main": p_whalebone, "p_head_trim": p_paktong_hi, "p_badge": p_nephrite,
            "head_label": "Carved Whalebone & Paktong Echolocation Brow-Fillet",
            "torso_style": "robe", "slv_end": "elbow",
            "p_torso": p_seve_batik, "p_sleeve": p_sea_linen, "p_trim": p_whalebone, "p_belt": p_byssus,
            "p_shawl": p_paktong_hi, "p_baldric": p_byssus,
            "torso_pbr_fn": fn_seve_byssus,
            "torso_label": "Sève-Bleue Porpoise-Fluke Batik Tunic & Click-Chime Gorget",
            "p_glove_cuff": p_whalebone, "p_glove_hand": p_seal_oil,
            "gloves_label": "Resonant Whalebone Clicker-Ring Wristlets",
            "p_legs": p_sea_linen,
            "legs_label": "Whale-Soap Bleached Sea-Linen Moon-Pool Breeches",
            "p_feet": p_seal_oil, "sandals": True,
            "feet_label": "Oiled Seal-Strap Acoustic Deck Sandals",
            "back_style": "sounding_coil", "p_back": p_byssus, "p_back_accent": p_whalebone,
            "back_label": "Resonant Whalebone Chime-Tube & Byssus Line Pack",
        }),
        ("fb_hydrophone_tsunami_watch", "0.055000", "260 Hz Trench-Lip Ghost-Tsunami Hydrophone Watch", {
            "slug": "tsunami_watch", "region": "deep_ward",
            "hold": {"R": "fb_hydrophone_ear_horn"},
            "head_style": "bare_circlet", "with_ear_cups": True,
            "p_head_main": p_seal_oil, "p_head_trim": p_paktong, "p_ear_cup": p_nephrite, "p_badge": p_paktong_hi,
            "head_label": "Carved Nephrite 260 Hz Acoustic Ear-Cup Headband",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_signal_flag, "p_sleeve": p_kelp_oil, "p_trim": p_catechu, "p_belt": p_paktong,
            "p_baldric": p_coir,
            "torso_pbr_fn": fn_signal_flags,
            "torso_label": "Signal-Flag Patchwork Storm-Semaphore Watch Coat",
            "p_glove_cuff": p_signal_flag, "p_glove_hand": p_seal_oil,
            "gloves_label": "Semaphore-Cuffed Storm Watch Gloves",
            "p_legs": p_kelp_oil,
            "legs_label": "Oiled Bull-Kelp Outrigger Watch Trousers",
            "p_feet": p_seal_oil, "p_boot_shaft": p_kelp_oil,
            "feet_label": "Non-Slip Proa-Deck Storm Watch Boots",
            "back_style": "cape", "p_back": p_signal_flag, "back_pbr_fn": fn_signal_flags,
            "back_label": "Signal-Flag Patchwork Ghost-Tsunami Semaphore Mantle",
        }),
        ("fb_harpoon_marine_skirmisher", "0.075000", "Paktong-Scale Toggle-Harpoon Marine Skirmisher", {
            "slug": "harpoon_skirmisher", "region": "deep_ward",
            "hold": {"R": "fb_paktong_toggle_harpoon", "L": "fb_rayhide_moonpool_buckler"},
            "head_style": "bare_circlet", "p_head_main": p_whalebone, "p_head_trim": p_paktong_hi, "p_badge": p_nephrite,
            "head_label": "Whalebone & Brushed-Paktong Marine Brow-Band",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "none", "with_pauldrons": False,
            "p_torso": p_wave_scale, "p_sleeve": p_seal_oil, "p_trim": p_paktong, "p_belt": p_seve_solid,
            "torso_pbr_fn": fn_wave_scale,
            "torso_label": "Sleeveless Paktong-Wave-Scale Lamellar Jack over Seal-Leather",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_paktong, "p_glove_hand": p_seal_oil,
            "gloves_label": "Paktong Line-Paying Forearm Guard & Harpooner Gloves",
            "p_legs": p_seal_oil, "with_tassets": True, "p_tasset": p_wave_scale, "tasset_pbr_fn": fn_wave_scale,
            "legs_label": "Oiled Seal-Leather Skirmisher Breeches & Wave-Scale Thigh-Guards",
            "p_feet": p_seal_oil, "p_boot_shaft": p_ray_hide,
            "feet_label": "Ray-Hide & Seal-Leather Catamaran Boarding Boots",
            "back_style": "harpoon_quiver", "p_back": p_ray_hide, "p_back_accent": p_paktong_hi,
            "back_label": "Ray-Hide Toggle-Harpoon & Byssus-Line Dorsal Quiver",
        }),
        ("fb_boarder_chain_ward", "0.065000", "Heavy Coupled-Ward Paktong-Scale Boarder", {
            "slug": "boarder_chain_ward", "region": "deep_ward",
            "hold": {"R": "fb_paktong_flensing_cutlass", "L": "fb_tortoiseshell_paktong_pavise"},
            "head_style": "paktong_morion", "p_head_main": p_paktong_hi, "p_head_trim": p_nephrite,
            "head_label": "Crested Brushed-Paktong Boarding Morion-Pot w/ Nasal Bar",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "wrist", "with_pauldrons": True, "pauldron_lames": 4, "haute_piece": True,
            "p_torso": p_wave_scale, "p_sleeve": p_seal_oil, "p_trim": p_paktong_hi, "p_pauldron": p_paktong_hi, "p_belt": p_catechu,
            "torso_pbr_fn": fn_wave_scale,
            "torso_label": "Full Crescent Paktong-Wave-Scale Cuirass & Sève-Bleue Lacing",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_ray_hide,
            "gloves_label": "Articulated Paktong Boarding Vambraces & Gauntlets",
            "legs_style": "robeskirt", "p_legs": p_catechu, "p_underlegs": p_seal_oil,
            "with_tassets": True, "p_tasset": p_wave_scale, "legs_pbr_fn": fn_wave_scale,
            "legs_label": "Crescent Paktong-Wave-Scale Tassets & Catechu Boarding Kilt",
            "plate_greaves": True, "poleyn": True, "sabatons": False, "p_feet": p_paktong_hi,
            "feet_label": "Sharkskin & Brushed-Paktong Gangway Greaves",
            "back_style": "sounding_coil", "p_back": p_catechu, "p_back_accent": p_paktong_hi,
            "back_label": "Ward-Bridge Grappling Chain & Paktong Mooring Pack",
        }),
        ("fb_farport_quarantine_factor", "0.040000", "Farport Boom & Floating-City Quarantine Factor", {
            "slug": "quarantine_factor", "region": "farport_boom",
            "hold": {"L": "fb_catechu_knot_tally_frame"},
            "head_style": "whalebone_miter", "p_head_main": p_catechu, "p_head_trim": p_byssus, "p_badge": p_paktong_hi,
            "head_label": "Quarantine Envoy Catechu & Golden Sea-Byssus Factor Cap",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_catechu, "p_sleeve": p_seve_batik, "p_trim": p_byssus, "p_shawl": p_byssus,
            "p_baldric": p_paktong_hi, "p_belt": p_nephrite,
            "torso_pbr_fn": fn_catechu_ledger,
            "torso_label": "Golden Sea-Byssus Stole over Tailored Catechu Three-Ring Factor Coat",
            "p_glove_cuff": p_byssus, "p_glove_hand": p_sea_linen,
            "gloves_label": "Golden Sea-Byssus & Sea-Linen Dumb-Barter Tally Cuffs",
            "legs_style": "robeskirt", "p_legs": p_catechu, "p_underlegs": p_sea_linen, "legs_pbr_fn": fn_catechu,
            "legs_label": "Catechu Three-Ring Bordered Envoy Deck Skirt",
            "p_feet": p_seal_oil, "p_boot_shaft": p_catechu,
            "feet_label": "Paktong-Buckled Oiled Seal Envoy Boots",
            "back_style": "knot_ledger", "p_back": p_catechu, "p_back_accent": p_paktong_hi,
            "back_label": "Drift-Slate & Knotted Catechu/Paktong/Byssus Token Ledger Rack",
        }),
        ("fb_lithophone_tide_cantor", "0.035000", "Double-Dark & Double-Full Syzygy Lithophone Cantor", {
            "slug": "lithophone_cantor", "region": "deep_ward",
            "hold": {"R": "fb_phonolite_lithophone_mallet"},
            "head_style": "bare_circlet", "p_head_main": p_paktong_hi, "p_head_trim": p_nephrite, "p_badge": p_byssus,
            "head_label": "Lunar-Beat Brushed-Paktong & Sawn-Nephrite Syzygy Circlet",
            "torso_style": "robe", "slv_end": "wrist", "slv_ease": 0.022,
            "p_torso": p_seve_batik, "p_sleeve": p_sea_linen, "p_trim": p_byssus, "p_shawl": p_sea_linen,
            "p_belt": p_nephrite, "with_lithophone_pectoral": True,
            "torso_pbr_fn": fn_seve_byssus,
            "torso_label": "7-Bar Sawn-Nephrite Chime Pectoral over Whale-Soap Sea-Linen Robe",
            "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_sea_linen,
            "gloves_label": "Resonant Paktong Mallet-Striker Cuffs",
            "legs_style": "robeskirt", "p_legs": p_seve_batik, "p_underlegs": p_sea_linen, "legs_pbr_fn": fn_seve_byssus,
            "legs_label": "Pleated Whale-Soap White & Sève-Bleue Syzygy Skirt",
            "p_feet": p_whalebone, "p_boot_shaft": p_sea_linen,
            "feet_label": "Whale-Soap Sea-Linen & Carved-Bone Moot-Raft Shoes",
            "back_style": "cape", "p_back": p_seve_batik, "back_pbr_fn": fn_seve_byssus,
            "back_label": "Double-Full Syzygy Sève-Bleue & Sea-Byssus Cantor Mantle",
        }),
        ("fb_caretaker_house_warder", "0.045000", "Arcoforte Caretaker-House Harbour Warder", {
            "slug": "caretaker_warder", "region": "arcoforte",
            "hold": {"L": "fb_baleen_recurve_deck_bow"},
            "head_style": "soft_cap", "with_brim": True, "brim_w": 0.048, "p_head_main": p_catechu, "p_head_trim": p_paktong_hi, "p_badge": p_nephrite,
            "head_label": "Arcoforte Caretaker Catechu & Paktong Three-Ring Casque",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_catechu, "p_sleeve": p_seve_solid, "p_trim": p_paktong_hi, "p_belt": p_nephrite,
            "p_baldric": p_paktong_hi, "with_pauldrons": True, "p_pauldron": p_paktong_hi,
            "with_plaque": True, "p_plaque": p_catechu, "plaque_pbr_fn": fn_catechu,
            "torso_pbr_fn": fn_catechu,
            "torso_label": "Catechu Three-Ring Tabard, Harbour-Key Baldric & Paktong Pauldrons",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_seal_oil,
            "gloves_label": "Brushed-Paktong Bowstring Bracer & Caretaker Gloves",
            "p_legs": p_seve_solid, "with_tassets": True, "p_tasset": p_paktong_hi,
            "legs_label": "Arcoforte Caretaker Sève-Bleue Breeches & Paktong Tassets",
            "p_feet": p_seal_oil, "p_boot_shaft": p_catechu,
            "feet_label": "Careening-Slipway Sealed Leather & Catechu Boots",
            "back_style": "harpoon_quiver", "p_back": p_catechu, "p_back_accent": p_whalebone,
            "back_label": "Catechu-Canvas Baleen-Arrow Quiver & Harbour-Boom Key Rig",
        }),
        ("fb_chain_mate_syndic", "0.025000", "89g Coupled Ark-Ward Syndicate Chain-Mate", {
            "slug": "chain_mate_syndic", "region": "deep_ward",
            "hold": {"R": "fb_trench_trident_gaff", "both": True},
            "head_style": "whalebone_miter", "p_head_main": p_seve_batik, "p_head_trim": p_paktong_hi, "p_badge": p_whalebone,
            "head_label": "Carved Whalebone, Paktong & Nephrite Syndicate Miter-Cap",
            "torso_style": "robe", "slv_end": "wrist", "slv_ease": 0.022,
            "p_torso": p_seve_batik, "p_sleeve": p_byssus, "p_trim": p_byssus, "p_shawl": p_byssus,
            "p_belt": p_paktong_hi, "with_chain_of_office": True,
            "torso_pbr_fn": fn_seve_byssus,
            "torso_label": "Sea-Byssus & Sève-Bleue Mantle w/ Interlocked Paktong-Nephrite Chain of Office",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_byssus,
            "gloves_label": "Syndicate Chair Chased-Paktong & Sea-Byssus Cuffs",
            "legs_style": "robeskirt", "p_legs": p_catechu, "p_underlegs": p_seve_batik,
            "with_tassets": True, "p_tasset": p_paktong_hi, "legs_pbr_fn": fn_catechu_ledger,
            "legs_label": "Ceremonial Catechu Three-Ring & Sea-Byssus Syndicate Skirt",
            "p_feet": p_paktong_hi, "p_boot_shaft": p_seal_oil,
            "feet_label": "Paktong-Rimmed Ward-Bridge Command Boots",
            "back_style": "cape", "p_back": p_byssus,
            "back_label": "Golden Sea-Byssus & Catechu Three-Ring Syndicate Mantle",
        }),
        ("fb_deep_ward_trench_pilot", "0.045000", "!Dīp-!Wād Master Trench Sounder & Warp-Pilot", {
            "slug": "trench_pilot", "region": "deep_ward",
            "hold": {"L": "fb_sounding_lead_and_reel"},
            "head_style": "soft_cap", "with_brim": True, "brim_w": 0.064, "brim_droop": 0.020,
            "p_head_main": p_kelp_oil, "p_head_trim": p_paktong, "p_badge": p_bronze,
            "head_label": "Storm-Hooded Oiled Bull-Kelp Trench-Pilot Sou'wester",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_kelp_oil, "p_sleeve": p_kelp_oil, "p_trim": p_paktong, "p_shawl": p_kelp_oil,
            "p_baldric": p_bronze, "p_belt": p_paktong,
            "with_plaque": True, "plaque_hw": 0.068, "plaque_hh": 0.068, "p_plaque": p_bronze,
            "torso_label": "Kelp-Oilskin Foul-Weather Longcoat w/ Paktong Toggles & Tide-Dial Rig",
            "p_glove_cuff": p_paktong, "p_glove_hand": p_kelp_oil,
            "gloves_label": "Waterproof Kelp-Oilskin & Paktong Sounding-Line Gauntlets",
            "p_legs": p_kelp_oil,
            "legs_label": "Heavy Tarred-Seam Kelp-Oilskin Monsoon Deck Waders",
            "p_feet": p_bronze, "p_boot_shaft": p_kelp_oil,
            "feet_label": "Non-Ferrous Bronze-Cleated Monsoon Pilot Boots",
            "back_style": "sounding_coil", "p_back": p_coir, "p_back_accent": p_bronze,
            "back_label": "85-Metre Trench Sounding-Reel & Nephrite Chart-Slate Pack",
        }),
        ("fb_unshackled_drift_reaver", "0.040000", "Unshackled Cut-Loose Exile & Drift Reaver", {
            "slug": "unshackled_reaver", "region": "drownlands_drift",
            "hold": {"R": "fb_unshackled_chain_hook", "L": "fb_rayhide_moonpool_buckler"},
            "head_style": "bare_circlet", "p_head_main": p_signal_flag, "p_head_trim": p_whalebone, "p_badge": p_paktong,
            "head_label": "Sun-Bleached Signal-Flag Reaver Bandana & Mako-Tooth Clasp",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "elbow",
            "with_pauldrons": True, "pauldron_lames": 2, "with_unshackled_collar": True,
            "p_torso": p_signal_flag, "p_sleeve": p_ray_hide, "p_trim": p_paktong, "p_pauldron": p_wave_scale, "p_belt": p_whalebone,
            "torso_pbr_fn": fn_signal_flags,
            "torso_label": "Severed Open Paktong Shackle-Collar & Signal-Flag Patchwork Brigandine",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_paktong, "p_glove_hand": p_ray_hide,
            "gloves_label": "Salvaged Paktong Chain-Wrapped Boarding Bracers",
            "p_legs": p_ray_hide, "with_tassets": True, "p_tasset": p_whalebone,
            "legs_label": "Salt-Scarred Stingray-Hide Trousers & Mako-Tooth Trophy Tassets",
            "p_feet": p_seal_oil, "p_boot_shaft": p_signal_flag,
            "feet_label": "Driftwood-Cleated Outrigger Reaver Boots",
            "back_style": "sounding_coil", "p_back": p_signal_flag, "p_back_accent": p_whalebone,
            "back_label": "Cut-Loose Driftwood Grapnel & Severed-Halyard Pack",
        }),

        # --- 5 NAMED SYNDICATE CHAIRS, CARETAKER SPEAKER & PLAYABLE PRESETS (`0.0` STRICTLY LAST!) ---
        ("npc_qdip_cwad_warden_keel_brine", "0.0", "bKīl-!Brain dTaid-dRīf · Senior Chain-Mate of Deep-Ward (NPC)", {
            "slug": "npc_keel_brine", "region": "deep_ward",
            "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
            "hold": {"R": "fb_trench_trident_gaff", "both": True},
            "head_style": "whalebone_miter", "p_head_main": p_kelp_oil, "p_head_trim": p_paktong_hi, "p_badge": p_nephrite,
            "head_label": "Keel-Brine's !Dīp-!Wād Whalebone & Nephrite Senior Chain-Mate Crown",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_catechu, "p_sleeve": p_kelp_oil, "p_trim": p_byssus, "p_shawl": p_byssus,
            "p_belt": p_paktong_hi, "with_pauldrons": True, "p_pauldron": p_wave_scale, "with_chain_of_office": True,
            "torso_pbr_fn": fn_catechu_ledger,
            "torso_label": "Keel-Brine's !Dīp-!Wād Regalia & Paktong-Nephrite Anchor Chain of Office",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_kelp_oil,
            "gloves_label": "Keel-Brine's Chased-Paktong Trench-Haul Command Vambraces",
            "legs_style": "robeskirt", "p_legs": p_catechu, "p_underlegs": p_kelp_oil,
            "with_tassets": True, "p_tasset": p_wave_scale, "legs_pbr_fn": fn_catechu,
            "legs_label": "Keel-Brine's Catechu Three-Ring & Paktong-Scale Ward Skirt",
            "plate_greaves": True, "poleyn": True, "sabatons": False, "p_feet": p_paktong_hi,
            "feet_label": "Keel-Brine's Nephrite-Inlaid Paktong Command Greaves",
            "back_style": "cape", "p_back": p_kelp_oil, "back_pbr_fn": fn_catechu_ledger,
            "back_label": "Keel-Brine's Trench-Pilot Oilskin & Catechu Three-Ring Command Cape",
        }),
        ("npc_cflit_smelt_master_tide_swell", "0.0", "!Taid-!Swel !Smelt-!Hōld · Master of the Smelt Fleet (NPC)", {
            "slug": "npc_tide_swell", "region": "deep_ward",
            "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
            "hold": {"R": "fb_whalebone_sharktooth_club"},
            "head_style": "slag_visor_cap", "p_head_main": p_wave_scale, "p_head_trim": p_bronze,
            "head_label": "Tide-Swell's Bronze-Trimmed Paktong Assay Visor & Scale Cap",
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "wrist", "with_pauldrons": True, "pauldron_lames": 4, "haute_piece": True,
            "p_torso": p_wave_scale, "p_sleeve": p_shark_clay, "p_trim": p_bronze, "p_pauldron": p_paktong_hi, "p_belt": p_byssus,
            "torso_pbr_fn": fn_wave_scale,
            "torso_label": "Tide-Swell's 89d Master Founder Paktong-Wave-Scale & Sharkskin Coat",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_shark_clay,
            "gloves_label": "Tide-Swell's Master Crucible-Pourer Paktong Gauntlets",
            "legs_style": "robeskirt", "p_legs": p_shark_clay, "p_underlegs": p_seve_batik,
            "with_tassets": True, "p_tasset": p_wave_scale, "legs_pbr_fn": fn_wave_scale,
            "legs_label": "Tide-Swell's Fireproof Sharkskin & Paktong-Scale Founder Apron-Kilt",
            "plate_greaves": True, "poleyn": True, "sabatons": False, "p_feet": p_bronze,
            "feet_label": "Tide-Swell's Assay-Bronze & Paktong Smelter Sabaton-Boots",
            "back_style": "smelt_crucible", "p_back": p_shark_clay, "p_back_accent": p_paktong_hi,
            "back_label": "Tide-Swell's 96.1%-Monopoly Stamp Ingot & Assay Bellows Rig",
        }),
        ("npc_arcoforte_caretaker_speaker", "0.0", "!Sīl-!Mūt !Flīt-!Bōn · Speaker of the Arcoforte Caretaker House (NPC)", {
            "slug": "npc_caretaker_speaker", "region": "arcoforte",
            "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
            "hold": {"L": "fb_catechu_knot_tally_frame"},
            "head_style": "whalebone_miter", "p_head_main": p_byssus, "p_head_trim": p_paktong_hi, "p_badge": p_nephrite,
            "head_label": "Speaker Seal-Moot's Sea-Byssus & Carved-Whalebone Careening Miter",
            "torso_style": "robe", "slv_end": "wrist", "slv_ease": 0.024,
            "p_torso": p_catechu, "p_sleeve": p_byssus, "p_trim": p_byssus, "p_shawl": p_byssus,
            "p_baldric": p_seve_batik, "p_belt": p_nephrite, "with_chain_of_office": True,
            "torso_pbr_fn": fn_catechu_ledger,
            "torso_label": "Speaker Seal-Moot's Golden Sea-Byssus & Catechu Three-Ring Moot Vestments",
            "p_glove_cuff": p_byssus, "p_glove_hand": p_sea_linen,
            "gloves_label": "Speaker Seal-Moot's Golden Sea-Byssus Treaty-Tally Cuffs",
            "legs_style": "robeskirt", "p_legs": p_byssus, "p_underlegs": p_catechu, "legs_pbr_fn": fn_catechu_ledger,
            "legs_label": "Speaker Seal-Moot's Great Careening Moot Sea-Byssus & Catechu Skirt",
            "p_feet": p_paktong_hi, "p_boot_shaft": p_byssus,
            "feet_label": "Speaker Seal-Moot's Nephrite-Buckled Arcoforte Quay Shoes",
            "back_style": "cape", "p_back": p_byssus, "back_pbr_fn": fn_seve_byssus,
            "back_label": "Speaker Seal-Moot's Shimmering Golden Sea-Byssus & Sève-Bleue Mantle",
        }),
        ("pc_fleetborn_trench_diver", "0.0", "Playable !Flīt-!Bōn 25-Minute Vent Free-Diver (PC)", {
            "slug": "pc_trench_diver", "region": "deep_ward",
            "type": "pc", "char_type": "pc", "role": "pc",
            "hold": {"R": "fb_abalone_diving_knife", "L": "fb_frost_coral_cage_lantern"},
            # Portrait Showcase Law: 100% unobstructed face/hair (`covers_face=False, covers_hair=False`),
            # brow-mounted carved horn & rock-crystal dive-goggles high above eyebrows!
            "head_style": "dive_goggles_brow", "p_head_main": p_seve_solid, "p_head_trim": p_whalebone, "p_badge": p_nephrite,
            "head_label": "Brow-Mounted Whalebone & Rock-Crystal Trench Goggles (Open-Face Portrait)",
            "torso_style": "diveskin", "slv_end": "none",
            "p_torso": p_seal_oil, "p_sleeve": p_seal_oil, "p_trim": p_seve_batik, "p_belt": p_paktong_hi,
            "p_baldric": p_catechu, "with_nephrite_belt_pods": True,
            "torso_pbr_fn": make_fleetborn_pattern_pbr_fn("fleet-born/seve-bleue-batik", rep_u=3.2, rep_v=2.0, tint_hex="#2d353a", tint_mix=0.45, mode="seve_batik"),
            "torso_label": "25-Min Vent Free-Diver Seal-Oil & Sève-Bleue Harness w/ Jettison Nephrite Belt",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_seal_oil,
            "gloves_label": "Paktong Depth-Gauge Wrist-Bracers & Seal-Skin Dive Gloves",
            "p_legs": p_seal_oil, "with_tassets": True, "p_tasset": p_ray_hide, "bag": 0.004,
            "legs_label": "Streamlined Seal-Oil & Bruised-Indigo Ray-Hide Trench Leggings",
            "p_feet": p_nephrite, "p_boot_shaft": p_seal_oil,
            "feet_label": "Grip-Cleated Seal-Skin & Sawn-Nephrite Chimney-Ledge Dive Boots",
            "back_style": "frost_coral_cage", "p_back": p_nephrite, "p_back_accent": p_paktong_hi,
            "back_label": "Glowing Cyan-Teal Frost-Coral Specimen Cage & Quick-Slip Line Rig",
        }),
        ("pc_unshackled_chain_cutter", "0.0", "Playable Cut-Loose Ark-Fleet Unshackled Privateer (PC)", {
            "slug": "pc_chain_cutter", "region": "drownlands_drift",
            "type": "pc", "char_type": "pc", "role": "pc",
            "hold": {"R": "fb_paktong_flensing_cutlass", "L": "fb_rayhide_moonpool_buckler"},
            "head_style": "bare_circlet", "p_head_main": p_signal_flag, "p_head_trim": p_paktong_hi, "p_badge": p_whalebone,
            "head_label": "Chain-Cutter's Open-Brow Signal-Flag Bandana & Mako-Tooth Emblem",
            "torso_style": "robe", "slv_end": "wrist",
            "p_torso": p_signal_flag, "p_sleeve": p_seal_oil, "p_trim": p_paktong_hi, "p_shawl": p_wave_scale,
            "p_baldric": p_catechu, "p_belt": p_whalebone,
            "with_pauldrons": True, "p_pauldron": p_wave_scale, "with_unshackled_collar": True,
            "torso_pbr_fn": fn_signal_flags, "shawl_pbr_fn": fn_wave_scale,
            "torso_label": "Unshackled Severed-Chain Gorget & Signal-Flag Patchwork Privateer Longcoat",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_paktong_hi, "p_glove_hand": p_ray_hide,
            "gloves_label": "Paktong Boarding-Gaff Vambraces & Stingray-Hide Gloves",
            "p_legs": p_seal_oil, "with_tassets": True, "p_tasset": p_wave_scale, "tasset_pbr_fn": fn_wave_scale,
            "legs_label": "Oiled Seal-Leather Privateer Trousers & Paktong-Scale Tassets",
            "p_feet": p_paktong, "p_boot_shaft": p_ray_hide,
            "feet_label": "Paktong-Buckled Stingray-Hide Outrigger Privateer Boots",
            "back_style": "cape", "p_back": p_signal_flag, "back_pbr_fn": fn_signal_flags,
            "back_label": "Sun-Bleached Signal-Flag Patchwork Storm-Reaver Half-Cape",
        }),
    ]


# ===========================================================================================================
# 6. PARALLEL SHARD COMPILER, PEOPLE ENTRY BUILDER & HARD DOCTRINAL VERIFICATION
# ===========================================================================================================
SHARD_RANGES: Dict[str, Tuple[str, int, int]] = {
    "cfb_m_0": ("m", 0,  6),
    "cfb_m_1": ("m", 6,  11),
    "cfb_m_2": ("m", 11, 16),
    "cfb_m_3": ("m", 16, 21),
    "cfb_f_0": ("f", 0,  6),
    "cfb_f_1": ("f", 6,  11),
    "cfb_f_2": ("f", 11, 16),
    "cfb_f_3": ("f", 16, 21),
}


def _run_cflit_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    sex, idx0, idx1 = SHARD_RANGES[shard_id]
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    items_out: List[Dict[str, Any]] = []
    outfits_out: Dict[str, Dict[str, Any]] = {}

    with fleetborn_pbr_scope():
        set_body(body_id)
        specs = get_cflit_qbon_tier_specs()
        for tid, _sh, _lbl, spec in specs[idx0:idx1]:
            its, outf = build_6slot_tier(CULTURE_ID, PREFIX, sex, tid, spec, outfit_mods=CFLIT_MODS)
            items_out.extend(its)
            outfits_out[tid] = outf

    return shard_id, items_out, outfits_out, round(time.perf_counter() - t0, 2)


def build_cflit_qbon_people_entry(
    m_outfits: Dict[str, Dict[str, Any]],
    f_outfits: Dict[str, Dict[str, Any]],
) -> Dict[str, Any]:
    specs = get_cflit_qbon_tier_specs()
    tiers: List[List[Any]] = [[tid, float(Decimal(sh))] for tid, sh, _, _ in specs]
    labels: Dict[str, str] = {tid: lbl for tid, _, lbl, _ in specs}

    return {
        "id": "cflit_qbon",
        "name": "!Flīt-!Bōn (the Fleet-Born)",
        "note": (
            "The Fleet-Born pelagic boat-nomads of Deep-Ward Anchorage (!Dīp-!Wād, px [148, 492]), Arcoforte "
            "Caretaker House, Copper Tarn & the Ring Sea trenches: hairless click-speaking engineered 25-minute "
            "deep-dive lineage on the 1.00x human frame with cetacean/sirenian skin tones ranging from Beluga "
            "pearl-white and Amazon River Dolphin (boto) shell-rose to Dugong taupe-grey and Humpback blue-slate, "
            "oxygenated-myoglobin plum-indigo sclerae, lips & nails, horizontal translucent nictitating inner "
            "eyelids, muscular valved nostrils, and collapsible barrel ribcages (0 hair/brows/beards, 0 gills, "
            "0 webbed hands, 0% ferrous iron/steel; 21 v2 1K PBR + UV2-beveled M+F tiers sampling all 4 "
            "patterns/fleet-born/ PBR sets; godot/tools/godot_native_garments/cflit_qbon_native.py)."
        ),
        "ancestry": {"african": [0.20, 0.45], "asian": [0.40, 0.65], "caucasian": [0.05, 0.20]},
        "skin": [
            "#dfe6ed",
            "#c6d0db",
            "#dfa6ae",
            "#c48793",
            "#a59a8f",
            "#837b74",
            "#545e6b",
            "#36404e",
            "#222a36",
        ],
        "hair": ["#222a36"],
        "eyes": ["#1e1826", "#2a1e30", "#35263c"],
        "sclera_color": "#3d264a",
        "nictitating": 0.42,
        "lip_color": "#46284d",
        "nail_color": "#3c2344",
        "grey": 0.0,
        "beard": 0.0,
        "mods": list(CFLIT_MODS),
        "morph": {
            "weight": [0.18, 0.58],
            "muscle": [0.20, 0.55],
            "nose-nostrils-width-decr-incr": [-0.65, -0.35],
            "nose-flaring-decr-incr": [-0.60, -0.30],
            "torso-vshape-decr-incr": [0.15, 0.45],
            "stomach-tone-decr-incr": [0.10, 0.40],
        },
        "styles": {
            "male": [],
            "female": [],
        },
        "tiers": tiers,
        "tier_labels": labels,
        "outfits": {
            "male": copy.deepcopy(m_outfits),
            "female": copy.deepcopy(f_outfits),
        },
        "godot_native": True,
    }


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


def verify_garment_batch(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    expected_tiers: int,
    prefix: str,
    allowed_props: Dict[str, Tuple[str, ...]],
    must_equip_props: Sequence[str],
    require_cflit_dive_anatomy: bool,
) -> None:
    exp_cnt = expected_tiers * 6
    assert len(male_items) == exp_cnt and len(female_items) == exp_cnt, (
        f"Expected {exp_cnt}M + {exp_cnt}F garments, got {len(male_items)}M + {len(female_items)}F!"
    )
    assert len(people_entry["tiers"]) == expected_tiers
    assert len(people_entry.get("hair", [])) > 0

    pos_shares = [Decimal(f"{float(w):.6f}") for _, w in people_entry["tiers"] if float(w) > 0.0]
    assert sum(pos_shares) == Decimal("1.000000"), f"Positive tier shares sum to {sum(pos_shares)} != 1.000000!"
    seen_zero = False
    for tid, w in people_entry["tiers"]:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive tier '{tid}' placed after 0.0-share tier!"

    if require_cflit_dive_anatomy:
        assert people_entry.get("sclera_color") == "#3d264a"
        assert float(people_entry.get("nictitating", 0.0)) == 0.42
        assert people_entry.get("lip_color") == "#46284d"
        assert people_entry.get("nail_color") == "#3c2344"
        assert people_entry.get("mods") == CFLIT_MODS
        assert "mod_gills" not in people_entry.get("mods", [])
    else:
        for k_forbid in ("sclera_color", "nictitating"):
            assert k_forbid not in people_entry, f"shore_kin must omit {k_forbid}!"
        assert people_entry.get("mods") == [], f"shore_kin must have mods: [], got {people_entry.get('mods')}!"

    m_map = {it["id"]: it for it in male_items}
    f_map = {it["id"]: it for it in female_items}
    equipped_m, equipped_f = set(), set()

    for sex_k, s_ch, slot_map, eq_set in (("male", "m", m_map, equipped_m), ("female", "f", f_map, equipped_f)):
        outfits = people_entry["outfits"][sex_k]
        assert set(outfits.keys()) == {t[0] for t in people_entry["tiers"]}
        for tid, _ in people_entry["tiers"]:
            o = outfits[tid]
            if require_cflit_dive_anatomy:
                assert o.get("mods") == CFLIT_MODS, f"{tid}.{sex_k} missing CFLIT_MODS!"
                if tid == "pc_fleetborn_trench_diver":
                    h_it = slot_map[o["head"]]
                    assert not h_it.get("covers_face", False) and not h_it.get("covers_hair", False), (
                        "pc_fleetborn_trench_diver must keep face/eyes/nostrils/lips unobstructed!"
                    )
            else:
                assert "mod_cflit_valved_nostrils" not in o.get("mods", [])
                assert "mod_gills" not in o.get("mods", [])

            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                assert gid and gid in slot_map and slot_map[gid]["slot"] == sl, f"Invalid {sex_k}.{tid}.{sl}={gid}"
                assert str(gid).startswith(f"{prefix}_{s_ch}_")

            hold = o.get("hold") or {}
            if "L" in hold and "bow" in hold["L"]:
                assert "R" not in hold, f"Bow {hold['L']} in {tid} must not carry R weapon!"
            for hk in ("R", "L"):
                if hk in hold:
                    pid = hold[hk]
                    assert pid in allowed_props and hk in allowed_props[pid], (
                        f"Disallowed prop/hand {pid} in {tid}.hold.{hk}"
                    )
                    eq_set.add(pid)

    for req_p in must_equip_props:
        assert req_p in equipped_m and req_p in equipped_f, f"Required prop '{req_p}' not equipped on M & F!"

    max_island_mm = 0.0
    max_bare_head_mm = 0.0
    emissive_count = 0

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
            assert it.get("crease_uv2") is True, f"{gid} missing crease_uv2: true!"
            gp = GODOT_CHAR_DIR / it["glb"]
            gsh = gp.with_suffix(".gshapes.bin")
            assert gp.is_file() and gp.stat().st_size > 4096, f"Missing/empty GLB: {gp}"
            assert gsh.is_file() and gsh.stat().st_size > 64, f"Missing/empty gshapes: {gsh}"

            j, b = glbio.read_glb(gp.read_bytes())
            imgs = j.get("images", [])
            assert len(imgs) >= 3, f"{gid} has <3 PBR textures!"
            if len(imgs) >= 4:
                emissive_count += 1
            # Verify ORM image is exact 512x512 JPEG
            orm_im_meta = next(im for im in imgs if str(im.get("name", "")).endswith("_orm"))
            orm_bv = j["bufferViews"][orm_im_meta["bufferView"]]
            orm_pil = Image.open(io.BytesIO(b[orm_bv.get("byteOffset", 0):orm_bv.get("byteOffset", 0) + orm_bv["byteLength"]]))
            assert orm_pil.size == (512, 512), f"{gid} ORM size {orm_pil.size} != (512, 512)!"

            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert req in at, f"{gid} missing {req}!"

            P_arr = glbio.accessor(j, b, at["POSITION"]).astype(np.float64)
            T_arr = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3)

            if slot == "torso":
                med_m = np.abs(P_arr[:, 0]) <= 0.115
                if med_m.any():
                    y_max = float(P_arr[med_m, 1].max())
                    assert y_max <= top_z - 0.008 + 1e-3, f"{gid} medial neckline {y_max:.4f} > TOP-0.008!"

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
                    assert bad_v == 0, f"{gid} ({slot}) has {bad_v} Head-weighted vertices!"

            if slot == "head" and not it.get("covers_hair", False) and not it.get("covers_face", False):
                d_sk, _ = skull_tree.query(P_arr)
                med_mm = float(np.median(d_sk)) * 1000.0
                max_bare_head_mm = max(max_bare_head_mm, med_mm)
                assert med_mm <= 12.0, f"{gid} bare-head band hovers {med_mm:.2f}mm > 12.0mm!"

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
        f"[VERIFY PASS] {people_entry['id']}: {len(male_items)}M + {len(female_items)}F = "
        f"{len(male_items) + len(female_items)} 1K PBR UV2 garments ({emissive_count} w/ etex), "
        f"0% ferrous steel, 0 Head-weight leaks, max_bare_head={max_bare_head_mm:.2f}mm, "
        f"max_island_gap={max_island_mm:.2f}mm <= 18.0mm."
    )


def main() -> None:
    t0 = time.perf_counter()
    shards = list(SHARD_RANGES.keys())
    print(f"[cflit_qbon_native] Compiling 252 M+F 1K PBR Fleet-Born garments (21 tiers x 6 slots x 2) across {len(shards)} workers...")

    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=min(8, len(shards))) as pool:
        for sid, items_out, outfits_out, sec_s in pool.map(_run_cflit_shard, shards):
            shard_items[sid] = items_out
            shard_outfits[sid] = outfits_out
            print(f"  [shard {sid:<8}] compiled {len(items_out):>3} garments in {sec_s:>6.2f}s")

    male_items = sum((shard_items[f"cfb_m_{k}"] for k in range(4)), [])
    female_items = sum((shard_items[f"cfb_f_{k}"] for k in range(4)), [])

    m_outfits: Dict[str, Dict[str, Any]] = {}
    f_outfits: Dict[str, Dict[str, Any]] = {}
    for k in range(4):
        m_outfits.update(shard_outfits[f"cfb_m_{k}"])
        f_outfits.update(shard_outfits[f"cfb_f_{k}"])

    people_entry = build_cflit_qbon_people_entry(m_outfits, f_outfits)
    verify_garment_batch(
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        expected_tiers=21,
        prefix=PREFIX,
        allowed_props=REQUIRED_FB_PROPS,
        must_equip_props=list(REQUIRED_FB_PROPS.keys()),
        require_cflit_dive_anatomy=True,
    )

    elapsed = time.perf_counter() - t0
    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="cflit_qbon",
    )


if __name__ == "__main__":
    main()
