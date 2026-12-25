#!/usr/bin/env python3
"""Godot-Native Ring Sea Mariners, Smugglers & Pirates (`ring_sea_mariners`) 1K PBR Wardrobe Suite
(`godot/tools/godot_native_garments/ring_sea_mariners_native.py`).

Builds `24` symmetric M+F v2 1K PBR + `UV2`-beveled tiers (`144` `mpfb_male` + `144` `mpfb_female` = `288` unique
`.glb` + `.gshapes.bin` garments, prefix `rsm2_`):
  - Ports all `20` canonical `ring_sea_mariners` tiers from `godot/data/characters/peoples.json` (`19` positive crowd
    tiers summing to exact `Decimal("1.000000")` + `hero_bloody_ruephus` at `0.0`) with 6 dedicated bespoke pieces per tier.
  - Adds `4` Named Roaming Pirate Captain Hero/PC Tiers (`PF-02..05` from `BANDITS-PIRATES-BOUNTIES-SCOPE.md` §3, `0.0`
    share strictly LAST):
      21. `hero_pf02_kapitan_manua` (*Kapitan Manu'a*, PF-02 Outer-Shoal Lanong Sweep-Raider)
      22. `hero_pf03_trierarch_nerissa` (*Trierarch Nerissa*, PF-03 Renegade Hykkousoi Bronze-Ram Corsair, `gill_safe`)
      23. `hero_pf04_brimstone_goro` (*"Brimstone" Goro*, PF-04 Boiling-Bay Sulfur Wrecker Boss)
      24. `pc_pf05_freebooter_sava` (*Captain Sava*, PF-05 Playable Ring-Sea Prize-Xebec Chain-Breaker Freebooter)
  - Wires ALL 5 bespoke maritime/pirate PBR pattern sheets on disk (`albedo.jpg` + `normal.jpg` + `roughness.png`):
      1. `maritime/lanong-patched-prize`
      2. `maritime/mira-truce-signal`
      3. `maritime/ruephus-blood-jack`
      4. `maritime/smuggler-cove-tapa`
      5. `pirates/hooked-sun-jack`
  - Enforces the `GILL_SAFE` Law (`LORE.md:760`) with lateral-vented / open-rib `open_torso=True` geometry and
    `"gill_safe": True` metadata on all Hykkousoi-blooded / gill-bearing tiers (`sail_topman`, `sail_harpooner`,
    `smug_pearl_diver`, `pir_ark_corsair`, `hero_pf03_trierarch_nerissa`).
  - Post-normalizes every compiled `.glb` to exact `1024x1024` JPEG Albedo + `512x512` JPEG Normal + `512x512` 4:4:4
    JPEG ORM + `TEXCOORD_1` edge-wear bevels, with zero touches to `core/charactermodels/` or shared runtime JSONs.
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
from PIL import Image, ImageFilter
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

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, ring_points, smooth_push, hull_rows  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, pauldron  # noqa: E402
from garments.types.limbs import full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402

CULTURE_ID = "ring_sea_mariners"
PREFIX = "rsm2"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. SHARED MARITIME, PIRATE & HOOKFLEET PALETTE + ALL 5 REQUIRED PBR PATTERN SETS
# ===========================================================================================================
MARITIME_PALETTE_HEX: Dict[str, str] = {
    # --- Merchant Sailors, Pitch, Sailcloth & Gilda de Navigadarz ---
    "rsm_tar_pitch":         "#18191c",
    "rsm_sail_ecru":         "#dfd6c2",
    "rsm_slop_indigo":       "#1c345a",
    "rsm_gilda_navy":        "#14243b",
    "rsm_gansey_madder":     "#8c2824",
    "rsm_oilskin_ochre":     "#c6892a",
    "rsm_oilskin_amber":     "#96581c",
    "rsm_hawser_hemp":       "#a68654",
    "rsm_sealion_hide":      "#5a3d28",
    "rsm_shark_shagreen":    "#3b434b",
    "rsm_whale_bone":        "#e6decb",
    # --- Smugglers, De Xedaz, Ranj & Boiling-Bay Brimstone ---
    "rsm_cove_kelp":         "#26382c",
    "rsm_basalt_slate":      "#313840",
    "rsm_ranj_amber":        "#b83e1c",
    "rsm_sulfur_yellow":     "#d8be2c",
    "rsm_sulfur_crust":      "#ead858",
    "rsm_fumarole_copper":   "#b46238",
    "rsm_fence_velvet":      "#381d46",
    "rsm_phosphor_cyan":     "#4bf2d8",
    "rsm_beacon_glow":       "#ffb82e",
    # --- Hooked-Sun Pirates, Lanong Raiders, PF-01..05 & Bloody Ruephus ---
    "rsm_hook_gold":         "#d8a832",
    "rsm_brass_bright":      "#cfa03c",
    "rsm_ruephus_crimson":   "#a61c1c",
    "rsm_antifouling_red":   "#8f241c",
    "rsm_voth_purple":       "#4b2266",
    "rsm_barnacle_chalk":    "#cbc6bc",
    "rsm_ancient_titanium":  "#b6c0c8",
    "rsm_iron_forged":       "#545a62",
    "rsm_cupronickel":       "#bfc9c8",
    "rsm_rattan_tan":        "#b89660",
    "rsm_ikat_crimson":      "#962420",
    # --- Hykkousoi Renegade & Hookfleet Port Mira Truce Tones ---
    "hf_truce_verdigris":    "#367569",
    "hf_truce_navy":         "#16263b",
    "hf_truce_white":        "#ede8dc",
    "hf_truce_terracotta":   "#d96b27",
    "hf_mira_brass":         "#c89b3c",
    "hf_still_copper":       "#be6a3c",
    "hf_nacre_pearl":        "#f0eae0",
    "hf_nacre_aqua":         "#b6dcd6",
    "hf_bronze_verdigris":   "#4a8876",
    "hf_hikau_sennit":       "#9e8254",
    "hf_torch_arc":          "#52e8ff",
}

MARITIME_PATTERNS: Dict[str, str] = {
    # All 5 required bespoke maritime & pirate 1K PBR sheets on disk:
    "pat_lanong_prize":      "maritime/lanong-patched-prize",
    "pat_mira_signal":       "maritime/mira-truce-signal",
    "pat_ruephus_jack":      "maritime/ruephus-blood-jack",
    "pat_smuggler_tapa":     "maritime/smuggler-cove-tapa",
    "pat_hooked_sun":        "pirates/hooked-sun-jack",
    # Supporting Ring Sea cultural textiles on disk:
    "pat_hinggi_ikat":       "islander/kautoa-hinggi-ikat",
    "pat_hyk_nacre_scale":   "hykkousoi/nacre-bronze-scale",
    "pat_hyk_meander":       "hykkousoi/nacre-meander-inlay",
    "pat_marr_compass":      "marr/compass-wave-trim",
    "pat_port_primer":       "port/primer",
}

REQUIRED_FIVE_PATTERNS: Tuple[str, ...] = (
    "maritime/lanong-patched-prize",
    "maritime/mira-truce-signal",
    "maritime/ruephus-blood-jack",
    "maritime/smuggler-cove-tapa",
    "pirates/hooked-sun-jack",
)

# Allowed R1 + Canonical Mariner/Hykkousoi held props and their valid grip hands (`R` vs `L`)
ALLOWED_RSM_PROPS: Dict[str, Tuple[str, ...]] = {
    "msh_mariner_boarding_cutlass":      ("R",),
    "msh_mariner_dragon_lantaka":        ("R",),
    "msh_mariner_flintlock_sea_pistol":  ("R",),
    "msh_mariner_grapnel_boarding_pike": ("R",),
    "msh_bandit_hullcutter_boarding_axe": ("R",),
    "rsm_brass_mariner_octant":          ("R",),
    "rsm_caulking_mallet_pin":           ("R",),
    "rsm_false_beacon_sulfur_lantern":   ("L",),
    "Sip_PirateStonewareGrogJug":        ("R",),
    "Bite_SailorSaltedSeaLionHardtack":  ("R",),
    "hf_port_mira_truce_charter_seal":   ("L",),
    "hf_salvage_cutting_torch":          ("R",),
    "Sip_HookfleetRanjrumTotMug":        ("R",),
    "Bite_HookfleetPickledKelpBiscuit":  ("R",),
    "msh_hykkousoi_dory":                ("R",),
    "msh_hykkousoi_sarissa":             ("R",),
    "msh_hykkousoi_xiphos":              ("R",),
    "msh_hykkousoi_kopis":               ("R",),
    "msh_hykkousoi_boarding_drepane":    ("R",),
    "msh_hykkousoi_akontion":            ("R",),
    "msh_hykkousoi_toxotes_horn_bow":    ("L",),
    "msh_hykkousoi_aspis_shield":        ("L",),
    "msh_hykkousoi_dipylon_shield":      ("L",),
    "msh_hykkousoi_figure_eight_shield": ("L",),
    "msh_hykkousoi_pelta_shield":        ("L",),
    "msh_hykkousoi_thureos_shield":      ("L",),
}


def verify_maritime_patterns_on_disk() -> Dict[str, str]:
    out: Dict[str, str] = {}
    for key, rel in MARITIME_PATTERNS.items():
        ap = lib.lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if ap is None:
            raise FileNotFoundError(f"Missing required PBR pattern sheet '{key}': {PATTERNS_ROOT / rel}")
        out[key] = rel
    for req_rel in REQUIRED_FIVE_PATTERNS:
        assert req_rel in out.values(), f"Missing required pattern binding: {req_rel}"
    return out


VERIFIED_MARITIME_PATTERNS: Dict[str, str] = verify_maritime_patterns_on_disk()
gnat.register_palette(MARITIME_PALETTE_HEX)
paint_mod.FABRIC.setdefault("organic.bone", 0.22)
gnat.FABRIC_PBR_SPEC.setdefault(
    "organic.bone",
    {"rough": 0.36, "metal": 0.00, "cc": (0.34, 0.18), "backlight": (0.10, 0.08, 0.05), "detail": 2, "bevel": 0.0060},
)


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# ===========================================================================================================
# 2. PER-PIXEL MIXED-MATERIAL 1K PBR SYNTHESIS SCOPE & PATTERN SAMPLERS
# ===========================================================================================================
@contextmanager
def maritime_pbr_scope():
    """Register maritime palettes/patterns and enable per-Part `custom_pbr_fn(sh_h, W)` mixed-material 1K PBR + `etex`."""
    gnat.register_palette(MARITIME_PALETTE_HEX)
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
                        _fit_h(res["height"]), strength=float(res.get("normal_strength", 3.0))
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

    with lib.cultural_motif_scope(MARITIME_PALETTE_HEX, VERIFIED_MARITIME_PATTERNS):
        gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
        try:
            yield
        finally:
            gnat.synthesize_godot_native_pbr_atlas = orig_synth


def make_maritime_pattern_pbr_fn(
    rel_pattern: str,
    rep_u: float = 3.0,
    rep_v: float = 2.0,
    tint_hex: Optional[str] = None,
    tint_mix: float = 0.0,
    mode: str = "cloth",
) -> Callable[[int, int], Dict[str, Any]]:
    """Sample real `core/materials/patterns/<rel_pattern>` at 1K and synthesize mixed-material ORM (`brass/gold`
    `metal=0.90` vs `iron hook` `metal=0.86` vs `tarred/oiled canvas` `rough=0.46..0.84` vs `sulfur crust`!)."""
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

        if mode == "hooked_sun":
            # Golden Izani sun embroidery (`metal=0.88, rough=0.25`) + iron fish-hook (`metal=0.86, rough=0.34`) + barnacles
            gold_m = (r_ch > 0.62) & (g_ch > 0.45) & (b_ch < 0.36) & ((r_ch - b_ch) > 0.28)
            iron_m = (r_ch > 0.36) & (r_ch < 0.62) & (np.abs(r_ch - g_ch) < 0.08) & (np.abs(g_ch - b_ch) < 0.09)
            met = np.where(gold_m, 0.88, np.where(iron_m, 0.84, 0.0)).astype(np.float32)
            rgh = np.where(gold_m, 0.25, np.where(iron_m, 0.34, np.clip(rgh, 0.56, 0.88))).astype(np.float32)
        elif mode == "mira_signal":
            # Burnished brass-gold compass roses & truce-ring chains (`metal=0.90, rough=0.24`) over crisp sea-linen
            brass_m = (r_ch > 0.60) & (g_ch > 0.44) & (b_ch < 0.35) & ((r_ch - b_ch) > 0.26)
            met = np.where(brass_m, 0.90, 0.0).astype(np.float32)
            rgh = np.where(brass_m, 0.24, np.clip(rgh, 0.58, 0.84)).astype(np.float32)
        elif mode == "ruephus_jack":
            # Bone-ivory skull stencil (`rough=0.62`) + tar-black oiled stripes (`rough=0.44`) + crimson bunting (`rough=0.78`)
            tar_m = (r_ch < 0.16) & (g_ch < 0.16) & (b_ch < 0.18)
            rgh = np.where(tar_m, 0.44, np.clip(rgh, 0.62, 0.86)).astype(np.float32)
        elif mode == "smuggler_tapa":
            # Waxed nocturnal barkcloth (`rough=0.42..0.72`) with subtle ranj-amber water-gate stamps
            rgh = np.clip(rgh * 0.82, 0.38, 0.76).astype(np.float32)
        elif mode == "lanong_prize":
            # Patchwork captured fleet sails + cupronickel/tarred cross-stitch relief
            v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            seam = (np.abs(((u * 5.0) % 1.0) - 0.5) > 0.46) | (np.abs(((v * 4.0) % 1.0) - 0.5) > 0.46)
            hgt_extra = np.where(seam, 0.34, 0.58).astype(np.float32)
            ao = np.where(seam, 0.80, 0.98).astype(np.float32)
            rgh = np.clip(rgh, 0.60, 0.88).astype(np.float32)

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


def make_sulfur_crusted_wrecker_pbr_fn(
    iron_hex: str = "#484e56",
    copper_hex: str = "#b46238",
    sulfur_hex: str = "#e4ce38",
) -> Callable[[int, int], Dict[str, Any]]:
    """Boiling-Bay Wrecker Boss (`PF-04` "Brimstone" Goro): riveted copper-and-chain iron coat (`metal=0.88, rough=0.32`)
    heavily crusted with crystalline yellow fumarole sulfur efflorescence (`metal=0.00, rough=0.72`)!"""
    c_irn = lin_c(iron_hex)
    c_cop = lin_c(copper_hex)
    c_sul = lin_c(sulfur_hex)

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        lv = (v * 7.0) % 1.0
        cu = (u * 14.0) % 1.0
        seam = (lv < 0.09) | (np.abs(cu - 0.05) < 0.04)
        rivet = np.hypot((cu - 0.52) / 0.12, (lv - 0.25) / 0.16) < 1.0
        chain_tex = 0.5 + 0.5 * np.sin(u * 160.0) * np.cos(v * 140.0)
        n_s = 0.6 * (0.5 + 0.5 * np.sin(u * 33.0 + 2.1 * np.cos(v * 25.0))) + 0.4 * (0.5 + 0.5 * np.cos(u * 79.0 - v * 63.0))
        sul_field = n_s + 0.36 * np.clip((v - 0.42) / 0.58, 0.0, 1.0) + 0.22 * seam.astype(np.float32)
        sul_m = np.clip((sul_field - 0.78) * 3.0, 0.0, 1.0)

        alb = c_irn[None, None, :] * (0.82 + 0.30 * chain_tex[..., None])
        alb = np.where(rivet[..., None], c_cop[None, None, :], alb)
        alb = alb * (1.0 - sul_m[..., None]) + c_sul[None, None, :] * sul_m[..., None]

        met = np.where(rivet, 0.92, 0.86) * (1.0 - sul_m)
        rgh = (np.where(rivet, 0.26, 0.35) * (1.0 - sul_m)) + (0.74 * sul_m)
        hgt = np.where(rivet, 0.88, 0.45 + 0.20 * chain_tex + 0.30 * sul_m)
        ao = np.where(seam, 0.72, 0.96).astype(np.float32)
        return {
            "albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32),
            "roughness": np.clip(rgh, 0.18, 0.90).astype(np.float32),
            "metallic": np.clip(met, 0.0, 1.0).astype(np.float32),
            "ao": ao,
            "height": hgt.astype(np.float32),
            "normal_strength": 3.2,
        }

    return _fn


def make_emissive_lantern_or_arc_pbr_fn(base_hex: str, glow_hex: str, energy: float = 2.1) -> Callable[[int, int], Dict[str, Any]]:
    """Glowing sulfur false-beacon / fumarole lens / salvage cutting-arc / phosphor dial (`etex` emission!)."""
    c_b = lin_c(base_hex)
    c_g = lin_c(glow_hex)

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        pulse = 0.65 + 0.35 * np.sin(u * 18.0) * np.cos(v * 14.0)
        alb = c_b[None, None, :] * 0.45 + c_g[None, None, :] * (0.55 * pulse[..., None])
        em = c_g[None, None, :] * (energy * pulse[..., None])
        return {
            "albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32),
            "roughness": np.full((H_c, W), 0.18, dtype=np.float32),
            "metallic": np.full((H_c, W), 0.04, dtype=np.float32),
            "ao": np.ones((H_c, W), dtype=np.float32),
            "height": pulse.astype(np.float32),
            "normal_strength": 1.8,
            "emissive_lin": em.astype(np.float32),
        }

    return _fn


# ===========================================================================================================
# 3. MARITIME, GILL-SAFE & CORSAIR 3D GEOMETRY PRIMITIVES (100% LAYER-AUDIT & UV2 CLEAN)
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


def build_outside_in_face_mask(
    f_top: float,
    f_bot: float,
    az_max: float = 0.46 * math.pi,
    rows: int = 15,
    cols: int = 25,
    clearance: float = 0.0198,
) -> Tuple[np.ndarray, np.ndarray]:
    """Outside-in raycast breather/cowl mask (`>= 19.8 mm` clearance, 100% immune to MakeHuman oral cavity!)."""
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


def build_flush_bandana(
    gid: str,
    band_paint: Any,
    knot_paint: Any,
    front_badge_paint: Any = None,
    with_horns: bool = False,
    horn_paint: Any = None,
    pbr_fn: Any = None,
) -> List[Part]:
    """Skull-flush knotted deck/corsair bandana (`covers_hair=False, covers_face=False`, median skull gap `<= 7.5 mm`!)."""
    a_s, _, up_u, fwd, rgt, h_ab, _, f_eyes, f_brow, _, _ = sym_head_basis()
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
    if pbr_fn is not None:
        band_pt.custom_pbr_fn = pbr_fn
    parts: List[Part] = [band_pt]

    # Rear bandana knot & twin short tails welded directly to `Q[1, 0]` (`-fwd` occiput)
    p_back = Q[1, 0].copy()
    kn = rosette(f"{gid}_knot", p_back - fwd * 0.004, -fwd, rgt, radius=0.016, paint=knot_paint, n=12, thick=0.008, rigid_joint="Head")
    kn.no_conform = True
    parts.append(kn)
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        t0 = p_back - fwd * 0.005 + rgt * (sgn * 0.006)
        t1 = t0 - up_u * 0.045 - fwd * 0.012 + rgt * (sgn * 0.018)
        tl = lib.capped_tube(f"{gid}_tail_{tg}", [t0, 0.5 * (t0 + t1) - fwd * 0.004, t1], 0.0075, 0.0035, knot_paint, n=6, rigid_joint="Head")
        tl.no_conform = True
        parts.append(tl)

    if front_badge_paint is not None:
        p_front = Q[R_b // 2, C_b // 2].copy()
        bdg = rosette(f"{gid}_front_pin", p_front + fwd * 0.003, fwd, rgt, radius=0.0155, paint=front_badge_paint, n=14, thick=0.006, rigid_joint="Head")
        bdg.no_conform = True
        parts.append(bdg)

    if with_horns:
        hp = horn_paint or knot_paint
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            idx_h = int((0.5 - sgn * 0.16) * C_b) % C_b
            p0 = Q[R_b - 1, idx_h].copy()
            p1 = p0 + up_u * 0.036 + rgt * (sgn * 0.018) + fwd * 0.010
            p2 = p1 + up_u * 0.038 + rgt * (sgn * 0.008) - fwd * 0.006
            hn = lib.capped_tube(f"{gid}_crest_horn_{tg}", [p0, p1, p2], 0.0095, 0.0032, hp, n=8, rigid_joint="Head")
            hn.no_conform = True
            parts.append(hn)

    return parts


def build_gill_safe_strophion(name: str, paint: Any, pbr_fn: Any = None) -> Part:
    """Contoured chest-band (`CHEST - 0.034 .. CHEST + 0.056`) for female `open_torso=True` (`gill_safe`) tiers:
    cleanly covers breasts while leaving lateral rib-gills (`WAIST + 0.012 .. CHEST - 0.038`) 100% open & exposed!"""
    rows, n, ease = 9, 44, 0.019
    zs = np.linspace(core.CHEST + 0.056, core.CHEST - 0.034, rows)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    x_ax, y_ax = np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0])
    x_arm_lim = abs(float(J("LeftArm")[0])) - 0.008
    Q = np.array([
        ring_points(spine_at(zz), x_ax, y_ax, angles, ease, rmin=0.06, rmax=0.205, bvh=core.BVH_T)
        for zz in zs
    ], dtype=np.float64)
    for i, zz in enumerate(zs):
        c_sp = spine_at(zz)
        for j in range(n):
            px = float(Q[i, j, 0])
            if abs(px) > x_arm_lim:
                px = math.copysign(x_arm_lim, px)
                Q[i, j, 0] = px
                dy_sgn = -1.0 if float(Q[i, j, 1] - c_sp[1]) < 0.0 else 1.0
                hy = first_hit(np.array([px, c_sp[1], zz]), np.array([0.0, dy_sgn, 0.0]), bvh=core.BVH_T)
                if hy is not None:
                    Q[i, j, 1] = c_sp[1] + dy_sgn * (float(hy) + ease)
    Q = smooth_push(Q, True, ease, iters=3, bvh=core.BVH_T)
    Q = hull_rows(Q, [spine_at(zz) for zz in zs], list(range(rows)))
    for i in range(rows):
        Q[i, :, 0] = np.clip(Q[i, :, 0], -x_arm_lim, x_arm_lim)
    pt = Part(name, Q, True, ["body"] * rows, paint, role="yoke")
    pt.no_conform = True
    if pbr_fn is not None:
        pt.custom_pbr_fn = pbr_fn
    return pt


def build_gill_safe_open_sided_thorax(
    gid: str,
    plate_paint: Any,
    trim_paint: Any,
    belt_paint: Any,
    pbr_fn: Any = None,
    with_barnacle_pauldrons: bool = False,
    pauldron_paint: Any = None,
) -> List[Part]:
    """`GILL_SAFE` Open-Sided Corsair Thorax / Tabard (`open_torso=True`, `LORE.md:760`):
    Sculpts watertight 2-sided front pectoral & dorsal spine plates (`|x| <= 0.095`) bridged by shoulder epomides +
    proud waist belt, leaving BOTH lateral rib-gill flanks (`|x| > 0.098`, `WAIST + 0.024 .. CHEST + 0.038`) 100% open!"""
    bare = lib.bare_trunk_surface_pts()
    z_top = float(core.TOP) - 0.016
    z_bot = float(core.WAIST) + 0.014
    R_p, C_p = 11, 13
    xs = np.linspace(-0.092, 0.092, C_p)
    zs = np.linspace(z_top, z_bot, R_p)

    Qf = np.zeros((R_p, C_p, 3), dtype=np.float64)
    Qb = np.zeros((R_p, C_p, 3), dtype=np.float64)
    for ri, pz in enumerate(zs):
        c_sp = spine_at(min(pz, core.TOP))
        zm = np.abs(bare[:, 2] - pz) <= 0.024
        sub = bare[zm] if zm.any() else bare
        # Smooth front sternum bridge (bridges female cleavage cleanly without cave-in)
        f_sub = sub[(sub[:, 1] < c_sp[1]) & (np.abs(sub[:, 0]) <= 0.11)]
        b_sub = sub[(sub[:, 1] > c_sp[1]) & (np.abs(sub[:, 0]) <= 0.11)]
        y_f = (float(np.percentile(f_sub[:, 1], 8)) if len(f_sub) else -0.135) - 0.018
        y_b = (float(np.percentile(b_sub[:, 1], 92)) if len(b_sub) else 0.115) + 0.018
        # Narrower waist taper below chest so lateral rib-gills breathe completely free
        u_v = ri / float(R_p - 1)
        w_scale = 1.0 - 0.16 * math.sin(math.pi * min(1.0, max(0.0, (u_v - 0.18) / 0.82)))
        for cj, x0 in enumerate(xs):
            px = x0 * w_scale
            arch = 0.012 * ((x0 / 0.092) ** 2)
            Qf[ri, cj] = [px, y_f + arch, pz]
            Qb[ri, cj] = [px, y_b - arch, pz]

    front_pl = pf.solidify_plate_grid(
        f"{gid}_front_thorax", Qf, plate_paint, ref_origin=spine_at(core.CHEST),
        thick=0.0046, rim_lip=0.0018, role="trunk", no_conform=True,
    )
    back_pl = pf.solidify_plate_grid(
        f"{gid}_back_thorax", Qb, plate_paint, ref_origin=spine_at(core.CHEST),
        thick=0.0046, rim_lip=0.0018, role="trunk", no_conform=True,
    )
    front_pl.paint = back_pl.paint = plate_paint
    if pbr_fn is not None:
        front_pl.custom_pbr_fn = pbr_fn
        back_pl.custom_pbr_fn = pbr_fn

    parts: List[Part] = [front_pl, back_pl]

    # Twin over-shoulder epomides straps connecting front & back plates (`z <= TOP - 0.013`)
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        sx = sgn * 0.068
        ro = np.array([sx, 0.0, core.TOP + 0.10])
        hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.26, bvh=core.BVH_T)
        z_sh = min(float(core.TOP) - 0.013, ((core.TOP + 0.10 - float(hd)) + 0.018) if hd is not None else (core.SHOULDER + 0.025))
        pf_anchor = Qf[0, -2 if sgn > 0 else 1].copy()
        pb_anchor = Qb[0, -2 if sgn > 0 else 1].copy()
        pm_anchor = np.array([sx, 0.5 * (pf_anchor[1] + pb_anchor[1]), z_sh], dtype=np.float64)
        ep = lib.capped_tube(f"{gid}_epomis_{tg}", [pf_anchor, pm_anchor, pb_anchor], 0.014, 0.014, trim_paint, n=8, rigid_joint="Spine2")
        ep.role = "band"
        ep.no_conform = True
        parts.append(ep)

    belt = lib.proud_waist_belt(f"{gid}_belt", core.WAIST - 0.036, core.WAIST + 0.024, belt_paint, host_parts=[front_pl, back_pl])
    parts.append(belt)

    if with_barnacle_pauldrons:
        pp = pauldron_paint or trim_paint
        for side in (L, R):
            cop = pauldron(f"{gid}_barn_base_{side[0]}", side, pp, reach=0.22, ease=0.023, flare_end=1.05, span=1.48, rows=8, n=17)
            Qp = cop.P.copy()
            a_pt, e_pt = J(side + "Arm"), J(side + "ForeArm")
            ax_u = (e_pt - a_pt) / max(float(np.linalg.norm(e_pt - a_pt)), 1e-6)
            for r_i in range(Qp.shape[0]):
                u = r_i / float(max(Qp.shape[0] - 1, 1))
                for c_i in range(Qp.shape[1]):
                    flute = 0.0040 * (0.5 + 0.5 * math.cos(c_i / float(max(Qp.shape[1] - 1, 1)) * math.pi * 5.0))
                    v = Qp[r_i, c_i] - a_pt
                    rad_v = v - ax_u * float(np.dot(v, ax_u))
                    rn = float(np.linalg.norm(rad_v))
                    if rn > 1e-6:
                        Qp[r_i, c_i] += (rad_v / rn) * (0.009 + 0.006 * math.sin(u * math.pi) + flute)
            sol_p = pf.solidify_plate_grid(f"{gid}_barn_pld_{side[0]}", Qp, pp, ref_origin=a_pt, thick=0.0044, rim_lip=0.0018, role="pauldron", side=side[0])
            sol_p.paint = pp
            parts.append(sol_p)

    return parts


def build_front_apron_or_kapkap(
    gid: str,
    expanded_trunk: Part,
    paint: Any,
    accent_paint: Any,
    kind: str = "apron",
    pbr_fn: Any = None,
) -> List[Part]:
    """Watertight 2-sided chest bib-apron, kapkap nacre disc, or stamped customs-receipt plaque welded proudly to trunk."""
    surf = lib.dense_surface_pts([expanded_trunk])
    if kind == "kapkap":
        zc = float(core.CHEST) + 0.008
        near = surf[(np.abs(surf[:, 0]) <= 0.03) & (np.abs(surf[:, 2] - zc) <= 0.03) & (surf[:, 1] < 0.0)]
        yf = (float(np.percentile(near[:, 1], 6)) if len(near) else -0.145) - 0.006
        disc = rosette(f"{gid}_kapkap_nacre", np.array([0.0, yf, zc]), FRONT, np.array([1.0, 0.0, 0.0]), radius=0.052, paint=paint, n=18, thick=0.009, rigid_joint="Spine2")
        boss = rosette(f"{gid}_kapkap_boss", np.array([0.0, yf - 0.005, zc]), FRONT, np.array([1.0, 0.0, 0.0]), radius=0.022, paint=accent_paint, n=14, thick=0.007, rigid_joint="Spine2")
        disc.role = boss.role = "band"
        disc.no_conform = boss.no_conform = True
        return [disc, boss]

    R_p, C_p = 9, 13
    hw, hh = (0.088, 0.105) if kind == "apron" else (0.072, 0.082)
    zc = float(core.CHEST) - 0.026
    xs = np.linspace(-hw, hw, C_p)
    zs = np.linspace(zc + hh, zc - hh, R_p)
    Q = np.zeros((R_p, C_p, 3), dtype=np.float64)
    for ri, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = (np.abs(surf[:, 2] - pz) <= 0.022) & (surf[:, 1] < c2[1])
        sub = surf[zm] if zm.any() else surf
        near_x = sub[np.abs(sub[:, 0]) <= hw + 0.02]
        y_pec = float(np.percentile(near_x[:, 1], 8)) if len(near_x) else -0.14
        for cj, px in enumerate(xs):
            arch_y = 0.008 * ((px / max(hw, 1e-4)) ** 2)
            Q[ri, cj] = [px, y_pec - 0.010 + arch_y, pz]
    pt = pf.solidify_plate_grid(f"{gid}_{kind}", Q, paint, ref_origin=spine_at(zc), thick=0.0050, rim_lip=0.0015, rigid_joint="Spine2", role="band", no_conform=True)
    pt.paint = paint
    if pbr_fn is not None:
        pt.custom_pbr_fn = pbr_fn
    return [pt]


def build_pistol_or_phial_pods(
    gid: str,
    host_parts: Sequence[Part],
    pod_paint: Any,
    metal_paint: Any,
    count: int = 3,
    kind: str = "phials",
) -> List[Part]:
    """3D sculpted flintlock pistol holsters (`Ruephus`/`Quartermaster`/`Sava`) or `BT-10` glass ranj-phials welded onto chest/belt!"""
    surf = lib.dense_surface_pts(host_parts)
    parts: List[Part] = []
    if kind == "pistols":
        coords = ((-0.068, 0.62, "pL1"), (-0.022, 0.48, "pL2"), (0.024, 0.36, "pR1"), (0.070, 0.24, "pR2"))[:count]
        for px, zf, tg in coords:
            pz = float(core.WAIST) + (float(core.CHEST) - float(core.WAIST)) * zf
            near = surf[(np.abs(surf[:, 0] - px) <= 0.026) & (np.abs(surf[:, 2] - pz) <= 0.026) & (surf[:, 1] < 0.0)]
            py = (float(np.percentile(near[:, 1], 6)) if len(near) else -0.148) - 0.006
            p_top = np.array([px - 0.010, py - 0.008, pz + 0.036], dtype=np.float64)
            p_bot = np.array([px + 0.012, py - 0.004, pz - 0.038], dtype=np.float64)
            hol = lib.capped_tube(f"{gid}_holster_{tg}", [p_top, 0.5 * (p_top + p_bot), p_bot], 0.015, 0.011, pod_paint, n=8, rigid_joint="Spine2")
            butt = rosette(f"{gid}_pbutt_{tg}", p_top + np.array([-0.004, -0.003, 0.008]), FRONT, np.array([1.0, 0.0, 0.0]), radius=0.012, paint=metal_paint, n=10, thick=0.008, rigid_joint="Spine2")
            hol.role = butt.role = "band"
            hol.no_conform = butt.no_conform = True
            parts.extend([hol, butt])
    else:
        for idx in range(count):
            t = (idx / float(max(count - 1, 1))) * 2.0 - 1.0
            px = t * 0.065
            pz = float(core.WAIST) + (float(core.CHEST) - float(core.WAIST)) * (0.64 - 0.30 * ((idx) / float(max(count - 1, 1))))
            near = surf[(np.abs(surf[:, 0] - px) <= 0.024) & (np.abs(surf[:, 2] - pz) <= 0.024) & (surf[:, 1] < 0.0)]
            py = (float(np.percentile(near[:, 1], 6)) if len(near) else -0.145) - 0.006
            p0 = np.array([px, py - 0.005, pz + 0.022], dtype=np.float64)
            p1 = np.array([px, py - 0.005, pz - 0.022], dtype=np.float64)
            ph = lib.capped_tube(f"{gid}_phial_{idx}", [p0, 0.5 * (p0 + p1), p1], 0.011, 0.010, pod_paint, n=8, rigid_joint="Spine2")
            cap = lib.capped_tube(f"{gid}_phcap_{idx}", [p0 - np.array([0, 0, 0.005]), p0 + np.array([0, 0, 0.008])], 0.008, 0.008, metal_paint, n=8, rigid_joint="Spine2")
            ph.role = cap.role = "band"
            ph.no_conform = cap.no_conform = True
            parts.extend([ph, cap])
    return parts


def build_maritime_dorsal_rig(
    gid: str,
    torso_ent: Dict[str, Any],
    pad_paint: Any,
    body_paint: Any,
    accent_paint: Any,
    style: str = "ditty_coil",
    glow_pbr_fn: Any = None,
) -> List[Part]:
    """Watertight `Spine2` maritime dorsal rigs welded `-4 mm` into `dorsal_pack_pad` (`<= 10 mm` island gap, `0` Head weights)."""
    if style == "chart_tube":
        return lib.build_quiver_or_case_back(
            gid, torso_ent, pad_paint, body_paint, accent_paint, fletch_paint=None, n_projectiles=0, tilt_x=0.11
        )
    if style == "grapnel_axes":
        return lib.build_quiver_or_case_back(
            gid, torso_ent, pad_paint, body_paint, accent_paint, fletch_paint=accent_paint, n_projectiles=2, tilt_x=0.12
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

    if style == "twin_kegs":
        parts.append(_box_part(f"{gid}_rack", 0.0, 0.0, 0.0, 0.088, 0.026, 0.105, pad_paint))
        for zo, tg in ((0.055, "top"), (-0.055, "bot")):
            p0 = oc + np.array([-0.088, 0.036, zo], dtype=np.float64)
            p1 = oc + np.array([0.088, 0.036, zo], dtype=np.float64)
            keg = lib.capped_tube(f"{gid}_keg_{tg}", [p0, 0.5 * (p0 + p1), p1], 0.042, 0.042, body_paint, n=12, rigid_joint="Spine2")
            hoop = lib.capped_tube(f"{gid}_hoop_{tg}", [oc + np.array([-0.045, 0.036, zo]), oc + np.array([0.045, 0.036, zo])], 0.045, 0.045, accent_paint, n=12, rigid_joint="Spine2")
            keg.no_conform = hoop.no_conform = True
            parts.extend([keg, hoop])
    elif style == "beacon_gaff":
        parts.append(_box_part(f"{gid}_frame", 0.0, 0.0, -0.01, 0.084, 0.034, 0.100, pad_paint))
        gaff = lib.capped_tube(f"{gid}_gaff", [oc + np.array([0.0, 0.022, -0.105]), oc + np.array([0.0, 0.028, 0.06]), oc + np.array([0.0, 0.052, 0.165])], 0.013, 0.011, accent_paint, n=8, rigid_joint="Spine2")
        gaff.no_conform = True
        parts.append(gaff)
        lantern = _box_part(f"{gid}_lantern", 0.0, 0.034, 0.115, 0.042, 0.042, 0.048, body_paint, pbr_fn=glow_pbr_fn)
        parts.append(lantern)
    elif style == "strongbox":
        parts.append(_box_part(f"{gid}_coffer", 0.0, 0.0, 0.0, 0.098, 0.062, 0.108, body_paint))
        for xo, tg in ((-0.058, "L"), (0.058, "R")):
            strp = _box_part(f"{gid}_band_{tg}", xo, 0.002, 0.0, 0.014, 0.066, 0.112, accent_paint)
            parts.append(strp)
    elif style == "rope_coil":
        parts.append(_box_part(f"{gid}_backboard", 0.0, 0.0, 0.0, 0.088, 0.028, 0.098, pad_paint))
        coil_pts = [oc + np.array([0.080 * math.sin(th), 0.032, 0.080 * math.cos(th)], dtype=np.float64) for th in np.linspace(0.0, 2.0 * math.pi, 19)]
        coil = lib.capped_tube(f"{gid}_hawser", coil_pts, 0.023, 0.023, body_paint, n=10, rigid_joint="Spine2")
        pin = lib.capped_tube(f"{gid}_belay_pin", [oc + np.array([0.0, 0.036, -0.078]), oc + np.array([0.0, 0.040, 0.078])], 0.016, 0.012, accent_paint, n=10, rigid_joint="Spine2")
        coil.no_conform = pin.no_conform = True
        parts.extend([coil, pin])
    else:  # "ditty_coil" / "creel"
        p0 = oc + np.array([0.0, 0.028, -0.108], dtype=np.float64)
        p1 = oc + np.array([0.0, 0.038, 0.108], dtype=np.float64)
        bag = lib.capped_tube(f"{gid}_bag", [p0, 0.5 * (p0 + p1), p1], 0.064, 0.078, body_paint, n=14, rigid_joint="Spine2")
        rim = lib.capped_tube(f"{gid}_lashing", [p1 - np.array([0, 0, 0.020]), p1 + np.array([0, 0, 0.012])], 0.082, 0.082, accent_paint, n=14, rigid_joint="Spine2")
        bag.no_conform = rim.no_conform = True
        parts.extend([bag, rim])

    return parts


# ===========================================================================================================
# 4. Z-CAP, WEIGHT SANITIZER, EXACT `1024x1024` ALBEDO + `512x512` NORMAL/ORM ENFORCER & 6-SLOT COMPILER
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


def enforce_exact_1k_albedo_512_nrm_orm(glb_path: Path) -> None:
    """Ensure every compiled `.glb` embeds exact `1024x1024` JPEG Albedo + `512x512` JPEG Normal + `512x512` 4:4:4 JPEG ORM."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False
    for im_meta in j.get("images", []):
        nm = str(im_meta.get("name", ""))
        ibv = im_meta["bufferView"]
        bv_m = j["bufferViews"][ibv]
        raw = bytes(b[bv_m.get("byteOffset", 0):bv_m.get("byteOffset", 0) + bv_m["byteLength"]])
        pil = Image.open(io.BytesIO(raw)).convert("RGB")
        if nm.endswith("_albedo"):
            if pil.size != (1024, 1024) or im_meta.get("mimeType") != "image/jpeg":
                pil = pil.resize((1024, 1024), Image.LANCZOS)
                buf = io.BytesIO()
                pil.save(buf, "JPEG", quality=86, subsampling=2, optimize=True)
                blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/jpeg"
                changed = True
        elif nm.endswith("_normal"):
            if pil.size != (512, 512) or im_meta.get("mimeType") != "image/jpeg":
                pil = pil.resize((512, 512), Image.LANCZOS).filter(ImageFilter.GaussianBlur(radius=0.35))
                buf = io.BytesIO()
                pil.save(buf, "JPEG", quality=86, subsampling=2, optimize=True)
                blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/jpeg"
                changed = True
        elif nm.endswith("_orm"):
            if pil.size != (512, 512) or im_meta.get("mimeType") != "image/jpeg":
                pil = pil.resize((512, 512), Image.LANCZOS)
                buf = io.BytesIO()
                pil.save(buf, "JPEG", quality=88, subsampling=0, optimize=True)
                blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/jpeg"
                changed = True
    if changed:
        _rewrite_glb_blobs(glb_path, j, b, blobs)


def compile_maritime_piece(
    culture: str,
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    gill_safe: bool = False,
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

    glb_p = GODOT_CHAR_DIR / ent["glb"]
    sanitize_non_head_weights(glb_p, slot)
    enforce_exact_1k_albedo_512_nrm_orm(glb_p)
    if covers_hair:
        ent["covers_hair"] = True
    if covers_face:
        ent["covers_face"] = True
    if gill_safe:
        ent["gill_safe"] = True
    return ent


def build_maritime_head(culture: str, gid: str, label: str, spec: Dict[str, Any]) -> Dict[str, Any]:
    style = spec["head_style"]
    p_main = spec["p_head_main"]
    p_trim = spec["p_head_trim"]
    a_s, _, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, _, _ = sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.095, 0.63)

    if style in ("bandana", "horned_bandana"):
        pts = build_flush_bandana(
            gid, p_main, p_trim,
            front_badge_paint=spec.get("p_badge"),
            with_horns=(style == "horned_bandana"),
            horn_paint=spec.get("p_horn", p_trim),
            pbr_fn=spec.get("head_pbr_fn"),
        )
        return compile_maritime_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=False)

    if style == "cowl_respirator":
        cowl = pf.forged_skull_bowl(f"{gid}_cowl", p_main, f_brow=bf + 0.015, f_low=-0.11, ease=0.021, rows=15, n=40, medial_comb=0.001)
        cowl.paint = p_main
        if spec.get("head_pbr_fn") is not None:
            cowl.custom_pbr_fn = spec["head_pbr_fn"]
        cb = crown_band(f"{gid}_rim", p_trim, bf - 0.01, bf + 0.075, ease=0.023, flare=0.004, rows=4, n=40)
        Q_m, hc = build_outside_in_face_mask(bf + 0.015, -0.07, rows=15, cols=25, clearance=0.0198)
        mask = pf.solidify_plate_grid(f"{gid}_breather", Q_m, spec.get("p_mask", p_trim), ref_origin=hc, thick=0.0042, rim_lip=0.0015, rigid_joint="Head", no_conform=True)
        mask.paint = spec.get("p_mask", p_trim)
        pts = [cowl, cb, mask]
        lns_p = spec.get("p_lens", P("rsm_ranj_amber", 0.02, fabric="glass.moonglass.leaded"))
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.93 + rgt * (sgn * 0.30)
            d_g /= np.linalg.norm(d_g)
            pg, _ = lib.anchor_on_part(mask, a_s + up_u * (float(f_eyes) * h_ab) + d_g * 0.14, sink=0.001)
            sg = np.cross(up_u, d_g)
            sg /= max(float(np.linalg.norm(sg)), 1e-9)
            rim_g = rosette(f"{gid}_lrim_{tg}", pg + d_g * 0.003, d_g, sg, radius=0.016, paint=p_trim, n=12, thick=0.007, rigid_joint="Head")
            lns_g = rosette(f"{gid}_llns_{tg}", pg + d_g * 0.006, d_g, sg, radius=0.011, paint=lns_p, n=12, thick=0.004, rigid_joint="Head")
            if spec.get("lens_pbr_fn") is not None:
                lns_g.custom_pbr_fn = spec["lens_pbr_fn"]
            rim_g.no_conform = lns_g.no_conform = True
            pts.extend([rim_g, lns_g])
        return compile_maritime_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=True)

    if style == "brow_goggles_cap":
        bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=14, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_band", p_trim, bf - 0.01, bf + 0.070, ease=0.021, flare=0.004, rows=4, n=40)
        pts = [bowl, cb]
        lns_p = spec.get("p_lens", P("rsm_phosphor_cyan", 0.02, fabric="glass.moonglass.leaded"))
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.94 + rgt * (sgn * 0.30)
            d_g /= np.linalg.norm(d_g)
            pg, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.030) * h_ab) + d_g * 0.14, sink=0.001)
            sg = np.cross(up_u, d_g)
            sg /= max(float(np.linalg.norm(sg)), 1e-9)
            rim_g = rosette(f"{gid}_grim_{tg}", pg + d_g * 0.003, d_g, sg, radius=0.0165, paint=p_trim, n=12, thick=0.007, rigid_joint="Head")
            lns_g = rosette(f"{gid}_glns_{tg}", pg + d_g * 0.006, d_g, sg, radius=0.0115, paint=lns_p, n=12, thick=0.004, rigid_joint="Head")
            rim_g.no_conform = lns_g.no_conform = True
            pts.extend([rim_g, lns_g])
        return compile_maritime_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style in ("kettle_morion", "sea_dragon_helm", "pharos_lantern_helm"):
        bowl = pf.forged_skull_bowl(f"{gid}_helm", p_main, f_brow=bf, f_low=-0.10, ease=0.019, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        brm = brim(f"{gid}_brim", bf + 0.01, 0.052, p_trim, ease=0.019, lift=0.018, droop=0.004)
        pts = [bowl, brm]
        if style == "sea_dragon_helm":
            cr = crest(f"{gid}_dragon_crest", 0.056, p_trim, a0=-0.46, a1=0.78, base_ease=0.019, host_part=bowl)
            pts.append(cr)
        elif style == "pharos_lantern_helm":
            cb = crown_band(f"{gid}_crown", spec.get("p_badge", p_trim), bf + 0.01, bf + 0.095, ease=0.022, flare=0.008, rows=5, n=40)
            p_top, _ = lib.anchor_on_part(bowl, a_s + up_u * (1.08 * h_ab), sink=0.002)
            fin = rosette(f"{gid}_pharos_orb", p_top + up_u * 0.014, fwd, rgt, radius=0.020, paint=spec.get("p_lens", p_trim), n=14, thick=0.014, rigid_joint="Head")
            if spec.get("lens_pbr_fn") is not None:
                fin.custom_pbr_fn = spec["lens_pbr_fn"]
            fin.no_conform = True
            pts.extend([cb, fin])
        else:
            cr = crest(f"{gid}_comb", 0.036, p_trim, a0=-0.35, a1=0.65, base_ease=0.019, host_part=bowl)
            pts.append(cr)
        if spec.get("p_badge") is not None:
            p_fb, _ = lib.anchor_on_part(pts, a_s + up_u * ((bf + 0.03) * h_ab) + fwd * 0.14, sink=0.001)
            bd = rosette(f"{gid}_cockade", p_fb + fwd * 0.003, fwd, rgt, radius=0.017, paint=spec["p_badge"], n=12, thick=0.006, rigid_joint="Head")
            bd.no_conform = True
            pts.append(bd)
        return compile_maritime_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style in ("cocked_bicorne", "crowned_tricorne", "plumed_slouch"):
        bowl = pf.forged_skull_bowl(f"{gid}_crown", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=14, n=40, medial_comb=0.001)
        bowl.paint = p_main
        if spec.get("head_pbr_fn") is not None:
            bowl.custom_pbr_fn = spec["head_pbr_fn"]
        brm = brim(
            f"{gid}_cocked_brim", bf + 0.015, float(spec.get("brim_w", 0.096)), p_trim,
            ease=0.019, lift=float(spec.get("brim_lift", 0.038)), scallop=float(spec.get("brim_scallop", 0.022)),
        )
        if spec.get("head_pbr_fn") is not None:
            brm.custom_pbr_fn = spec["head_pbr_fn"]
        pts = [bowl, brm]
        if style == "crowned_tricorne":
            crn = crown_band(f"{gid}_shipcrown", spec.get("p_badge", p_trim), bf + 0.01, bf + 0.095, ease=0.023, flare=0.010, rows=5, n=40)
            pts.append(crn)
        if style == "plumed_slouch" or spec.get("with_plume", False):
            p_pl, _ = lib.anchor_on_part(bowl, a_s + up_u * ((bf + 0.08) * h_ab) - rgt * 0.08 + fwd * 0.04, sink=0.002)
            pl1 = p_pl + up_u * 0.055 - fwd * 0.045 - rgt * 0.018
            pl2 = pl1 + up_u * 0.032 - fwd * 0.065
            plume = lib.capped_tube(f"{gid}_plume", [p_pl, pl1, pl2], 0.014, 0.005, spec.get("p_plume", P("rsm_ruephus_crimson", 0.04, fabric="plumage.feathers.raptor")), n=8, rigid_joint="Head")
            plume.no_conform = True
            pts.append(plume)
        if spec.get("p_badge") is not None:
            p_fb, _ = lib.anchor_on_part(pts, a_s + up_u * ((bf + 0.04) * h_ab) + fwd * 0.145, sink=0.001)
            bd = rosette(f"{gid}_cockade", p_fb + fwd * 0.004, fwd, rgt, radius=0.021, paint=spec["p_badge"], n=14, thick=0.007, rigid_joint="Head")
            bd.no_conform = True
            pts.append(bd)
        return compile_maritime_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    # Default: `watch_beanie`, `souwester`, `sun_brim_hat`, `peaked_visor_cap`
    bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=14, n=40, medial_comb=0.001)
    bowl.paint = p_main
    if spec.get("head_pbr_fn") is not None:
        bowl.custom_pbr_fn = spec["head_pbr_fn"]
    pts = [bowl]
    if style == "watch_beanie":
        pts.append(crown_band(f"{gid}_cuff", p_trim, bf - 0.01, bf + 0.075, ease=0.021, flare=0.005, rows=5, n=40))
    else:
        bw = 0.098 if style == "sun_brim_hat" else (0.082 if style == "souwester" else 0.052)
        dr = 0.022 if style == "souwester" else 0.012
        pts.append(brim(f"{gid}_brim", bf + 0.01, bw, p_trim, ease=0.019, droop=dr))
    if spec.get("p_badge") is not None:
        p_fb, _ = lib.anchor_on_part(pts, a_s + up_u * ((bf + 0.03) * h_ab) + fwd * 0.14, sink=0.001)
        bd = rosette(f"{gid}_badge", p_fb + fwd * 0.003, fwd, rgt, radius=0.016, paint=spec["p_badge"], n=12, thick=0.006, rigid_joint="Head")
        bd.no_conform = True
        pts.append(bd)
    return compile_maritime_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)


def build_maritime_6slot_tier(
    culture: str,
    prefix: str,
    sex: str,
    tier_id: str,
    spec: Dict[str, Any],
) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    """Compile 6 unique 1K PBR + `UV2`-beveled pieces (`head`, `torso`, `gloves`, `legs`, `feet`, `back`) for one tier."""
    slug = spec.get("slug", tier_id)
    base_gid = f"{prefix}_{sex}_{slug}"
    is_gill_safe = bool(spec.get("gill_safe", False))

    # 1. HEAD
    head_ent = build_maritime_head(culture, f"{base_gid}_head", spec["head_label"], spec)

    # 2. TORSO
    t_style = spec["torso_style"]
    p_torso = spec["p_torso"]
    p_slv = spec["p_sleeve"]
    p_trim = spec["p_trim"]
    p_belt = spec["p_belt"]
    open_torso = False

    if t_style == "gill_safe_harness":
        open_torso = True
        t_parts: List[Part] = []
        host_ov: List[Part] = []
        if sex == "f":
            stroph = build_gill_safe_strophion(f"{base_gid}_strophion", p_torso, pbr_fn=spec.get("torso_pbr_fn"))
            t_parts.append(stroph)
            host_ov.append(stroph)
        sash1 = lib.proud_sash_baldric(f"{base_gid}_baldric_a", spec.get("p_baldric", p_trim), host_parts=host_ov or None, width=0.060, high=math.pi * 0.45)
        if spec.get("baldric_pbr_fn") is not None:
            sash1.custom_pbr_fn = spec["baldric_pbr_fn"]
        t_parts.append(sash1)
        host_ov.append(sash1)
        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.036, core.WAIST + 0.024, p_belt, host_parts=host_ov or None)
        t_parts.append(belt)
        if spec.get("with_pauldrons", False):
            t_parts.extend(pf.forged_pauldrons(f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt, lames=2))

    elif t_style == "gill_safe_thorax":
        open_torso = True
        t_parts = build_gill_safe_open_sided_thorax(
            f"{base_gid}_thorax", p_torso, p_trim, p_belt,
            pbr_fn=spec.get("torso_pbr_fn"),
            with_barnacle_pauldrons=bool(spec.get("with_barnacle_pauldrons", False)),
            pauldron_paint=spec.get("p_pauldron", p_trim),
        )
        if spec.get("p_baldric") is not None:
            bald = lib.proud_sash_baldric(f"{base_gid}_sash", spec["p_baldric"], host_parts=t_parts[:2], width=0.056)
            if spec.get("baldric_pbr_fn") is not None:
                bald.custom_pbr_fn = spec["baldric_pbr_fn"]
            t_parts.append(bald)

    elif t_style == "plate_cuirass":
        cuir, ov_fn = pf.forged_cuirass(
            f"{base_gid}_cuir", p_torso, trim_paint=p_trim,
            style=spec.get("cuirass_style", "lamellar"),
            z_top=core.TOP - 0.013, z_bot=core.WAIST - 0.048, ease=0.022,
            plackart=bool(spec.get("plackart", True)),
        )
        if spec.get("torso_pbr_fn") is not None:
            cuir.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "wrist")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=0.015, ease_end=0.0076)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(cuir, slvs)
        gorg_pts = pf.forged_gorget(f"{base_gid}_gorget", p_trim, p_belt, [cuir], width=0.110, drop=0.080, v_point=True)
        for gp_i in gorg_pts:
            gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.012)
            gp_i.role = "band"
            gp_i.no_conform = True
        t_parts = [cuir] + slvs + ov_fn(cuir) + gorg_pts
        host_ov = [cuir]
        if spec.get("with_pauldrons", True):
            t_parts.extend(pf.forged_pauldrons(
                f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt,
                lames=int(spec.get("pauldron_lames", 3)), haute_piece=bool(spec.get("haute_piece", False)),
            ))
        if spec.get("p_baldric") is not None:
            bald = lib.proud_sash_baldric(f"{base_gid}_baldric", spec["p_baldric"], host_parts=host_ov, width=0.058)
            if spec.get("baldric_pbr_fn") is not None:
                bald.custom_pbr_fn = spec["baldric_pbr_fn"]
            t_parts.append(bald)
            host_ov.append(bald)
        if spec.get("front_addon") is not None:
            t_parts.extend(build_front_apron_or_kapkap(
                f"{base_gid}_front", cuir, spec.get("p_addon", p_trim), p_belt,
                kind=str(spec["front_addon"]), pbr_fn=spec.get("addon_pbr_fn"),
            ))
        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=host_ov)
        t_parts.append(belt)
        if spec.get("pod_kind") is not None:
            t_parts.extend(build_pistol_or_phial_pods(
                f"{base_gid}_pods", host_ov, spec.get("p_pod", p_belt), p_trim,
                count=int(spec.get("pod_count", 3)), kind=str(spec["pod_kind"]),
            ))

    else:
        # Single-wall smock, waistcoat, reefer coat, oilskin longcoat, or captain's frock-coat
        trunk = torso_tube(f"{base_gid}_trunk", core.TOP - 0.013, core.WAIST - 0.054, 0.020, p_torso, n=52, rows=22)
        if spec.get("torso_pbr_fn") is not None:
            trunk.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "wrist")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=0.016, ease_end=0.0078)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(trunk, slvs)
        t_parts = [trunk] + slvs
        host_ov = [trunk]

        if spec.get("with_shawl", True):
            shawl = lib.proud_collar_shawl(f"{base_gid}_yoke", float(spec.get("shawl_w", 0.108)), spec.get("p_shawl", p_trim), [trunk], drop=float(spec.get("shawl_drop", 0.084)))
            shawl.P[..., 2] = np.minimum(shawl.P[..., 2], float(core.TOP) - 0.012)
            if spec.get("shawl_pbr_fn") is not None:
                shawl.custom_pbr_fn = spec["shawl_pbr_fn"]
            t_parts.append(shawl)
            host_ov.append(shawl)

        if spec.get("p_baldric") is not None:
            bald = lib.proud_sash_baldric(f"{base_gid}_baldric", spec["p_baldric"], host_parts=host_ov, width=0.058)
            if spec.get("baldric_pbr_fn") is not None:
                bald.custom_pbr_fn = spec["baldric_pbr_fn"]
            t_parts.append(bald)
            host_ov.append(bald)

        if spec.get("front_addon") is not None:
            t_parts.extend(build_front_apron_or_kapkap(
                f"{base_gid}_front", trunk, spec.get("p_addon", p_trim), p_belt,
                kind=str(spec["front_addon"]), pbr_fn=spec.get("addon_pbr_fn"),
            ))

        if spec.get("with_pauldrons", False):
            t_parts.extend(pf.forged_pauldrons(f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt, lames=2))

        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=host_ov)
        if spec.get("belt_pbr_fn") is not None:
            belt.custom_pbr_fn = spec["belt_pbr_fn"]
        t_parts.append(belt)

        if spec.get("pod_kind") is not None:
            t_parts.extend(build_pistol_or_phial_pods(
                f"{base_gid}_pods", host_ov, spec.get("p_pod", p_belt), p_trim,
                count=int(spec.get("pod_count", 3)), kind=str(spec["pod_kind"]),
            ))

    torso_ent = compile_maritime_piece(
        culture, f"{base_gid}_torso", spec["torso_label"], "torso", t_parts,
        open_torso=open_torso, gill_safe=is_gill_safe,
    )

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
    gloves_ent = compile_maritime_piece(culture, f"{base_gid}_gloves", spec["gloves_label"], "gloves", g_parts)

    # 4. LEGS & 5. FEET
    l_style = spec.get("legs_style", "trousers")
    p_legs = spec["p_legs"]
    p_boot = spec["p_feet"]
    legged_flag = True
    if l_style == "kilt_skirt":
        legged_flag = False
        l_parts = pf.forged_pteruges_skirt(
            f"{base_gid}_kilt", p_legs, spec.get("p_underlegs", p_slv),
            metal_trim_paint=p_belt if spec.get("with_tassets", False) else None,
            z_bot=float(spec.get("skirt_z_bot", core.KNEE - 0.03)),
            n_straps=12, with_tassets=bool(spec.get("with_tassets", False)),
            tasset_paint=spec.get("p_tasset", p_trim),
        )
        if spec.get("legs_pbr_fn") is not None:
            l_parts[-1].custom_pbr_fn = spec["legs_pbr_fn"]
        if spec.get("sandals", False):
            f_parts = list(sandal(f"{base_gid}_snd", p_boot, p_trim, laces=3))
            for fp_i in f_parts:
                fp_i.role = "band"
        elif spec.get("plate_greaves", False):
            f_parts = pf.forged_greaves_and_sabatons(f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim, poleyn=True, sabatons=False)
        else:
            f_parts = list(boots(f"{base_gid}_bt", p_boot, spec.get("p_boot_shaft", p_boot), top=0.38, cuff_paint=p_trim, ease_top=0.0094))
    else:
        tr_pts, bt_pts = lib.tucked_trousers_and_boots(
            f"{base_gid}_tr", f"{base_gid}_bt", p_legs, p_boot,
            spec.get("p_boot_shaft", p_boot), paint_cuff=p_trim, bag=float(spec.get("bag", 0.009)),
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

    legs_ent = compile_maritime_piece(culture, f"{base_gid}_legs", spec["legs_label"], "legs", l_parts, legged=legged_flag)
    feet_ent = compile_maritime_piece(culture, f"{base_gid}_feet", spec["feet_label"], "feet", f_parts)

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
        b_parts = build_maritime_dorsal_rig(
            f"{base_gid}_pack", torso_ent, p_belt, p_back, p_b_acc,
            style=b_style, glow_pbr_fn=spec.get("back_glow_pbr_fn"),
        )
    back_ent = compile_maritime_piece(culture, f"{base_gid}_back", spec["back_label"], "back", b_parts)

    outfit: Dict[str, Any] = {
        "head": head_ent["id"],
        "torso": torso_ent["id"],
        "gloves": gloves_ent["id"],
        "legs": legs_ent["id"],
        "feet": feet_ent["id"],
        "back": back_ent["id"],
        "region": spec["region"],
        "godot_native": True,
    }
    if is_gill_safe:
        outfit["gill_safe"] = True
    if spec.get("type"):
        outfit["type"] = spec["type"]
    if spec.get("mods"):
        outfit["mods"] = list(spec["mods"])
    if spec.get("skin"):
        outfit["skin"] = list(spec["skin"])
    if head_ent.get("covers_face") and sex == "m":
        outfit["beard"] = None
    if spec.get("hold"):
        outfit["hold"] = copy.deepcopy(spec["hold"])

    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# 5. ALL 24 `ring_sea_mariners` TIER SPECIFICATIONS (20 CANONICAL + 4 PF-02..05 CAPTAINS/PC)
# ===========================================================================================================
def get_ring_sea_mariners_tier_specs() -> List[Tuple[str, str, str, Dict[str, Any]]]:
    # Base PBR paints
    p_tar = P("rsm_tar_pitch", 0.05, fabric="cloth.oilskin.tarred_seams")
    p_ecru = P("rsm_sail_ecru", 0.05, fabric="cloth.linen.sea")
    p_slop_ind = P(
        "rsm_sail_ecru", 0.05,
        bands=[B("bottom", 0.0, 0.14, "stripes", "rsm_slop_indigo", "rsm_sail_ecru", 0.18)],
        fabric="cloth.slops.abaca_stripe",
    )
    p_gilda_navy = P(
        "rsm_gilda_navy", 0.04,
        bands=[B("bottom", 0.0, 0.16, "pat_marr_compass", "rsm_hook_gold", "rsm_gilda_navy", 0.22)],
        fabric="cloth.wool.fulled",
    )
    p_gansey_red = P("rsm_gansey_madder", 0.05, fabric="cloth.gansey.sea_knit")
    p_gansey_nav = P("rsm_gilda_navy", 0.05, fabric="cloth.gansey.sea_knit")
    p_oil_ochre = P("rsm_oilskin_ochre", 0.04, fabric="cloth.kelp.oilskin")
    p_oil_amber = P("rsm_oilskin_amber", 0.04, fabric="cloth.kelp.oilskin")
    p_hemp = P("rsm_hawser_hemp", 0.06, fabric="straw.plaited")
    p_sealion = P("rsm_sealion_hide", 0.05, fabric="leather.cuir_bouilli")
    p_shagreen = P("rsm_shark_shagreen", 0.04, fabric="leather.shagreen.rayskin")
    p_bone = P("rsm_whale_bone", 0.03, fabric="organic.bone")
    p_brass = P("rsm_brass_bright", 0.03, fabric="metal.brass")
    p_gold = P("rsm_hook_gold", 0.02, fabric="metal.gold")
    p_iron = P("rsm_iron_forged", 0.04, fabric="metal.iron")
    p_cupro = P("rsm_cupronickel", 0.03, fabric="metal.paktong.brushed")
    p_titanium = P("rsm_ancient_titanium", 0.02, fabric="metal.steel.brushed")
    p_barnacle = P("rsm_barnacle_chalk", 0.05, fabric="armor.salvage.ark_barnacle")
    p_nacre = P("hf_nacre_pearl", 0.03, fabric="shell.nacre")
    p_verdigris = P("hf_bronze_verdigris", 0.04, fabric="metal.bronze.verdigris")
    p_copper = P("rsm_fumarole_copper", 0.03, fabric="metal.bronze")
    p_sulfur = P("rsm_sulfur_yellow", 0.05, fabric="cloth.canvas.oiled")
    p_basalt = P("rsm_basalt_slate", 0.05, fabric="cloth.canvas.oiled")
    p_velvet = P("rsm_fence_velvet", 0.04, fabric="cloth.velvet.cut")
    p_purple = P("rsm_voth_purple", 0.03, fabric="cloth.brocade.damask")
    p_crimson = P("rsm_ruephus_crimson", 0.04, fabric="cloth.brocade.damask")
    p_ikat = P(
        "rsm_ikat_crimson", 0.05,
        panels=[PN(0.05, 0.95, "pat_hinggi_ikat", "rsm_sail_ecru", "rsm_ikat_crimson", 0.22)],
        fabric="cloth.weave.twill",
    )

    # Patterned paints & 1K mixed-material PBR functions for ALL 5 required sheets!
    p_mira_sig = P(
        "hf_truce_verdigris", 0.04,
        panels=[PN(0.04, 0.96, "pat_mira_signal", "hf_mira_brass", "hf_truce_navy", 0.20)],
        fabric="cloth.bazin.damask",
    )
    p_smug_tapa = P(
        "rsm_cove_kelp", 0.05,
        panels=[PN(0.04, 0.96, "pat_smuggler_tapa", "rsm_ranj_amber", "rsm_tar_pitch", 0.20)],
        fabric="cloth.bark.tapa",
    )
    p_lanong = P(
        "rsm_rattan_tan", 0.05,
        panels=[PN(0.04, 0.96, "pat_lanong_prize", "rsm_sail_ecru", "rsm_antifouling_red", 0.20)],
        fabric="cloth.slops.abaca_stripe",
    )
    p_hooked_sun = P(
        "rsm_tar_pitch", 0.04,
        panels=[PN(0.04, 0.96, "pat_hooked_sun", "rsm_hook_gold", "rsm_ruephus_crimson", 0.20)],
        fabric="cloth.canvas.oiled",
    )
    p_ruephus_jack = P(
        "rsm_ruephus_crimson", 0.04,
        panels=[PN(0.04, 0.96, "pat_ruephus_jack", "rsm_whale_bone", "rsm_tar_pitch", 0.20)],
        fabric="cloth.brocade.damask",
    )

    fn_mira = make_maritime_pattern_pbr_fn("maritime/mira-truce-signal", rep_u=3.0, rep_v=2.0, mode="mira_signal")
    fn_tapa = make_maritime_pattern_pbr_fn("maritime/smuggler-cove-tapa", rep_u=3.0, rep_v=2.0, mode="smuggler_tapa")
    fn_lanong = make_maritime_pattern_pbr_fn("maritime/lanong-patched-prize", rep_u=2.6, rep_v=2.0, mode="lanong_prize")
    fn_hooksun = make_maritime_pattern_pbr_fn("pirates/hooked-sun-jack", rep_u=2.8, rep_v=2.0, mode="hooked_sun")
    fn_hooksun_purple = make_maritime_pattern_pbr_fn("pirates/hooked-sun-jack", rep_u=2.8, rep_v=2.0, tint_hex="#4b2266", tint_mix=0.34, mode="hooked_sun")
    fn_ruephus = make_maritime_pattern_pbr_fn("maritime/ruephus-blood-jack", rep_u=2.8, rep_v=2.0, mode="ruephus_jack")
    fn_goro_sulfur = make_sulfur_crusted_wrecker_pbr_fn()
    fn_sulfur_glow = make_emissive_lantern_or_arc_pbr_fn("#96581c", "#ffb82e", energy=2.2)

    return [
        # ==================== A. MERCHANT SAILORS (6 TIERS = 0.340000) ====================
        ("sail_deckhand", "0.080000", "Ring Sea Able Seaman & Forecastle Watch", {
            "region": "all_ports",
            "hold": {"R": "Bite_SailorSaltedSeaLionHardtack"},
            "head_style": "bandana", "p_head_main": p_slop_ind, "p_head_trim": p_hemp,
            "head_label": "Knotted Salt-Faded Indigo Deckhand Bandana",
            "torso_style": "smock", "slv_end": "elbow",
            "p_torso": p_ecru, "p_sleeve": p_ecru, "p_trim": p_slop_ind, "p_belt": p_sealion,
            "head_pbr_fn": None,
            "torso_label": "Unbleached Sail-Duck Sea-Smock & Marline Knife Belt",
            "p_glove_cuff": p_hemp, "p_glove_hand": p_sealion,
            "gloves_label": "Tarred Cordage & Rawhide Forecastle Rigging Wraps",
            "p_legs": p_slop_ind, "sandals": True, "p_feet": p_hemp,
            "legs_label": "Tar-Hemmed Striped Abaca Forecastle Sea-Slops",
            "feet_label": "Braided Abaca & Rope-Soled Deck Grip Sandals",
            "back_style": "ditty_coil", "p_back": p_ecru, "p_back_accent": p_hemp,
            "back_label": "Canvas Seaman Ditty-Bag & Splicing-Line Coil",
        }),
        ("sail_topman", "0.060000", "Crab-Claw & Tanja Rigging Topman", {
            "region": "all_ports", "gill_safe": True,
            "hold": {"R": "rsm_caulking_mallet_pin"},
            "head_style": "watch_beanie", "p_head_main": p_gansey_red, "p_head_trim": p_gansey_nav,
            "head_label": "Rolled Madder-Wool Rigging Watch-Cap",
            "torso_style": "gill_safe_harness",
            "p_torso": p_ecru, "p_sleeve": p_ecru, "p_trim": p_hemp, "p_belt": p_tar, "p_baldric": p_hemp,
            "torso_label": "Open-Rib Gill-Safe Aloft Rigging Harness & Belay Belt",
            "p_glove_cuff": p_tar, "p_glove_hand": p_hemp,
            "gloves_label": "Rope-Tarred Palm Bracers & Ratline Grip Mitts",
            "p_legs": p_slop_ind, "sandals": True, "p_feet": p_hemp,
            "legs_label": "Rolled Indigo-Stripe Masthead Climbing Slops",
            "feet_label": "Flexible Coir-Rope Yardarm Grip Sandals",
            "back_style": "rope_coil", "p_back": p_hemp, "p_back_accent": p_brass,
            "back_label": "Yardarm Pulley-Block & Halyard Coil Rig",
        }),
        ("sail_caulker", "0.050000", "I-02 Bitumen-Pitch Caulker & Tug Bosun", {
            "region": "shipyards_tugs",
            "hold": {"R": "rsm_caulking_mallet_pin"},
            "head_style": "souwester", "p_head_main": p_oil_ochre, "p_head_trim": p_tar,
            "head_label": "Tarred Foul-Weather Ochre Caulker Sou'wester",
            "torso_style": "smock", "slv_end": "elbow", "front_addon": "apron", "p_addon": p_tar,
            "p_torso": p_gansey_nav, "p_sleeve": p_gansey_nav, "p_trim": p_oil_ochre, "p_belt": p_brass, "p_baldric": p_brass,
            "torso_label": "Striped Sea-Gansey, Oiled-Leather Caulking Apron & Brass Bosun Lanyard",
            "p_glove_cuff": p_tar, "p_glove_hand": p_sealion,
            "gloves_label": "Pitch-Proofed Oakum & Bitumen Caulking Gloves",
            "p_legs": p_tar, "p_feet": p_tar, "p_boot_shaft": p_sealion,
            "legs_label": "Bitumen-Waxed Careening & Shipyard Breeches",
            "feet_label": "Tyre-Soled Pitch-Deck & Sinter Sea-Boots",
            "back_style": "ditty_coil", "p_back": p_tar, "p_back_accent": p_oil_ochre,
            "back_label": "Bitumen Pitch-Bucket & Spun Oakum Kit",
        }),
        ("sail_harpooner", "0.050000", "Reef-Shelf Leviathan Harpooner", {
            "region": "reef_banks", "gill_safe": True,
            "hold": {"R": "msh_mariner_grapnel_boarding_pike"},
            "head_style": "sun_brim_hat", "p_head_main": p_hemp, "p_head_trim": p_ikat, "p_badge": p_bone,
            "head_label": "Plaited Pandanus Reef-Glare Hat & Whalebone Pins",
            "torso_style": "gill_safe_harness", "with_pauldrons": True, "p_pauldron": p_sealion,
            "p_torso": p_sealion, "p_sleeve": p_ecru, "p_trim": p_bone, "p_belt": p_shagreen, "p_baldric": p_hemp,
            "torso_label": "Gill-Safe Salt-Cured Sea-Lion Leather Jerkin & Whale-Line Baldric",
            "p_glove_cuff": p_shagreen, "p_glove_hand": p_bone,
            "gloves_label": "Pelagic Sharkskin & Whalebone Toggle-Guard Bracers",
            "legs_style": "kilt_skirt", "p_legs": p_ikat, "p_underlegs": p_ecru, "sandals": True, "p_feet": p_hemp,
            "legs_label": "Kelp-Weave & Crimson Hinggi Reef-Harpooner Kilt",
            "feet_label": "Lead-Weighted Coir & Seaweed Reef Sandals",
            "back_style": "rope_coil", "p_back": p_hemp, "p_back_accent": p_bone,
            "back_label": "Coiled 150-m Abaca Whale-Line Tub & Gourd Float",
        }),
        ("sail_packet_pilot", "0.050000", "Greta Charta Strait-Pilot & Packet Quartermaster", {
            "region": "packet_lanes",
            "hold": {"R": "rsm_brass_mariner_octant"},
            "head_style": "cocked_bicorne", "p_head_main": p_gilda_navy, "p_head_trim": p_brass, "p_badge": p_brass,
            "head_label": "Brass-Trimmed Gilda Navigator Bicorne & Sun-Refraction Loupe",
            "torso_style": "frock_coat", "slv_end": "wrist",
            "p_torso": p_gilda_navy, "p_sleeve": p_ecru, "p_trim": p_mira_sig, "p_belt": p_brass, "p_baldric": p_sealion,
            "shawl_pbr_fn": fn_mira,
            "torso_label": "Brass-Buttoned Gilda de Navigadarz Sea-Coat & Chart Bandolier",
            "p_glove_cuff": p_gilda_navy, "p_glove_hand": p_sealion,
            "gloves_label": "Waxed Kidskin Pilot Cuffs & Phosphor Wrist-Dial",
            "p_legs": p_ecru, "p_feet": p_sealion, "p_boot_shaft": p_gilda_navy,
            "legs_label": "Bleached Sea-Duck Packet-Officer Breeches",
            "feet_label": "Turned-Cuff Quarterdeck Mariner Jackboots",
            "back_style": "chart_tube", "p_back": p_sealion, "p_back_accent": p_brass,
            "back_label": "Waxed Greta Charta Rutter-Tube & Brass Octant Case",
        }),
        ("sail_mira_broker", "0.050000", "Port Mira 50-km Truce-Zone Harbour Purser", {
            "region": "port_mira_truce",
            "hold": {"R": "rsm_brass_mariner_octant"},
            "head_style": "cocked_bicorne", "p_head_main": p_mira_sig, "p_head_trim": p_gold, "p_badge": p_nacre,
            "head_pbr_fn": fn_mira,
            "head_label": "Cocked Merchant-Master Tricorn & Nacre Truce Cockade",
            "torso_style": "frock_coat", "slv_end": "wrist",
            "p_torso": p_mira_sig, "p_sleeve": p_ecru, "p_trim": p_crimson, "p_belt": p_gold, "p_baldric": p_mira_sig,
            "torso_pbr_fn": fn_mira, "baldric_pbr_fn": fn_mira,
            "torso_label": "Fine Indigo & Crimson Master's Frock-Coat w/ Mira-Truce-Signal Sash",
            "p_glove_cuff": p_crimson, "p_glove_hand": p_ecru,
            "gloves_label": "Gold-Piped Merchant-Master Kidskin Gloves",
            "p_legs": p_ecru, "with_tassets": True, "p_tasset": p_mira_sig, "tasset_pbr_fn": fn_mira,
            "p_feet": p_sealion, "p_boot_shaft": p_gilda_navy,
            "legs_label": "Crisp Truce-Port Sea-Breeches & Signal-Brocade Skirts",
            "feet_label": "Polished Brass-Buckled Master Mariner Sea-Boots",
            "back_style": "strongbox", "p_back": p_titanium, "p_back_accent": p_gold,
            "back_label": "Riveted Ancient-Alloy Manifest Ledger & Bullion Strongbox",
        }),

        # ==================== B. SMUGGLERS & BOILING-BAY WRECKERS (6 TIERS = 0.320000) ====================
        ("smug_night_rower", "0.060000", "De Xedaz Water-Gate Silent Skiff Rower", {
            "region": "de_xedaz_shanty",
            "head_style": "cowl_respirator", "p_head_main": p_smug_tapa, "p_head_trim": p_tar, "p_mask": p_basalt,
            "head_pbr_fn": fn_tapa,
            "head_label": "De Xedaz Smuggler-Cove-Tapa Canal-Mist Cowl & Face-Wrap",
            "torso_style": "smock", "slv_end": "wrist",
            "p_torso": p_smug_tapa, "p_sleeve": p_tar, "p_trim": p_slop_ind, "p_belt": p_hemp, "p_baldric": p_slop_ind,
            "torso_pbr_fn": fn_tapa,
            "torso_label": "Reversible Dual-Color Smuggler-Cove-Tapa Signal Jerkin",
            "p_glove_cuff": p_hemp, "p_glove_hand": p_tar,
            "gloves_label": "Boiled-Felt & Rawhide Muffled-Oar Grip Wraps",
            "p_legs": p_tar, "p_feet": p_tar, "p_boot_shaft": p_smug_tapa,
            "legs_label": "Charcoal-Tarred Canal Skiff Breeches",
            "feet_label": "Soft Rope-Cushioned Silent Water-Gate Deck Boots",
            "back_style": "ditty_coil", "p_back": p_smug_tapa, "p_back_accent": p_hemp,
            "back_label": "Net-Lashed Waterproof Contraband Silk Bale",
        }),
        ("smug_ranj_runner", "0.060000", "SW Throne Lava-Tube Ranj & Ranjrum Runner", {
            "region": "throne_coves",
            "hold": {"R": "msh_mariner_flintlock_sea_pistol"},
            "head_style": "cowl_respirator", "p_head_main": p_smug_tapa, "p_head_trim": p_oil_amber, "p_mask": p_tar,
            "head_pbr_fn": fn_tapa,
            "head_label": "Lava-Tube Smuggler-Cove-Tapa Scarf & Amber Night-Goggles",
            "torso_style": "frock_coat", "slv_end": "wrist", "pod_kind": "phials", "pod_count": 3,
            "p_pod": P("rsm_ranj_amber", 0.02, fabric="glass.moonglass.leaded"),
            "p_torso": p_smug_tapa, "p_sleeve": p_tar, "p_trim": p_oil_amber, "p_belt": p_sealion, "p_baldric": p_sealion,
            "torso_pbr_fn": fn_tapa,
            "torso_label": "Concealed-Pocket Cove-Tapa Oilskin Longcoat & BT-10 Ranj-Phial Bandolier",
            "p_glove_cuff": p_shagreen, "p_glove_hand": p_tar,
            "gloves_label": "Oiled Sharkskin Contraband-Runner Gloves",
            "p_legs": p_tar, "with_tassets": True, "p_tasset": p_smug_tapa, "tasset_pbr_fn": fn_tapa,
            "p_feet": p_tar, "p_boot_shaft": p_sealion,
            "legs_label": "Waxed Basalt-Black Lava-Cove Breeches",
            "feet_label": "Silent Crepe-Rubber Contraband Deck Boots",
            "back_style": "twin_kegs", "p_back": p_sealion, "p_back_accent": p_copper,
            "back_label": "Twin-Rundlet Contraband Ranjrum Smuggling Pack",
        }),
        ("smug_pearl_diver", "0.050000", "Unlicensed Ys Relic & Deep-Bank Pearl Poacher", {
            "region": "ys_hook_banks", "gill_safe": True,
            "hold": {"R": "msh_hykkousoi_xiphos"},
            "head_style": "brow_goggles_cap", "p_head_main": p_smug_tapa, "p_head_trim": p_verdigris,
            "head_pbr_fn": fn_tapa,
            "head_label": "Oiled-Kelp Skullcap & Moonglass Pressure Dive-Goggles",
            "torso_style": "gill_safe_harness",
            "p_torso": p_smug_tapa, "p_sleeve": p_tar, "p_trim": p_nacre, "p_belt": p_iron, "p_baldric": p_shagreen,
            "torso_pbr_fn": fn_tapa,
            "torso_label": "Gill-Safe Open-Rib Rayskin Poacher Harness & Lead-Weight Belt",
            "p_glove_cuff": p_shagreen, "p_glove_hand": p_nacre,
            "gloves_label": "Oyster-Knife Sharkskin & Nacre Reef-Poacher Bracers",
            "legs_style": "kilt_skirt", "p_legs": p_smug_tapa, "p_underlegs": p_tar, "legs_pbr_fn": fn_tapa,
            "sandals": True, "p_feet": p_basalt,
            "legs_label": "Reef-Camouflage Cove-Tapa Wading Kilt",
            "feet_label": "Lead-Ballasted Kelp & Coir Reef-Wading Wraps",
            "back_style": "ditty_coil", "p_back": p_nacre, "p_back_accent": p_verdigris,
            "back_label": "Nacre-Clasped Drowned-Lab Relic & Pearl Poaching Creel",
        }),
        ("smug_steam_cove", "0.050000", "Boiling-Bay Brimstone & Screamer Dead-Drop Runner", {
            "region": "boiling_bay_steampits",
            "hold": {"R": "msh_bandit_hullcutter_boarding_axe"},
            "head_style": "cowl_respirator", "p_head_main": p_oil_amber, "p_head_trim": p_copper, "p_mask": p_sulfur,
            "head_label": "Boiling-Bay Scald-Proof Hood & Copper Sulfur-Steam Respirator",
            "torso_style": "frock_coat", "slv_end": "wrist", "shawl_w": 0.118, "p_shawl": p_sulfur,
            "p_torso": p_smug_tapa, "p_sleeve": p_oil_amber, "p_trim": p_sulfur, "p_belt": p_copper, "p_baldric": p_hemp,
            "torso_pbr_fn": fn_tapa,
            "torso_label": "Smuggler-Cove-Tapa Carry-Coat & Padded Amphora/Brimstone Yoke",
            "plate_gauntlets": True, "p_glove_cuff": p_copper, "p_glove_hand": p_sealion,
            "gloves_label": "Scorched Foundry-Pigskin & Copper Fumarole Gauntlets",
            "p_legs": p_tar, "p_feet": p_tar, "p_boot_shaft": p_oil_amber,
            "legs_label": "Sulfur-Stained Steampit Wading Breeches",
            "feet_label": "Vulcanized Sinter-Proof Boiling-Bay Boots",
            "back_style": "strongbox", "p_back": p_sulfur, "p_back_accent": p_copper,
            "back_label": "Boiling-Bay Brimstone & Screamer Ghostpipe Dead-Drop Crate",
        }),
        ("smug_wrecker", "0.050000", "PF-04 Lee-Shore Brimstone False-Beacon Wrecker", {
            "region": "lee_reefs_stacks",
            "hold": {"L": "rsm_false_beacon_sulfur_lantern"},
            "head_style": "souwester", "p_head_main": p_barnacle, "p_head_trim": p_tar,
            "head_label": "Barnacle-Crusted Primer Oilskin Wrecker Storm-Hat",
            "torso_style": "frock_coat", "slv_end": "wrist", "with_pauldrons": True, "p_pauldron": p_barnacle,
            "p_torso": p_lanong, "p_sleeve": p_tar, "p_trim": p_sealion, "p_belt": p_iron, "p_baldric": p_hemp,
            "torso_pbr_fn": fn_lanong,
            "torso_label": "Oiled Wreck-Leather & Lanong-Patched-Prize Storm-Coat",
            "p_glove_cuff": p_sealion, "p_glove_hand": p_tar,
            "gloves_label": "Salted Wreck-Hide Salvage & Grapnel Wraps",
            "p_legs": p_tar, "p_feet": p_tar, "p_boot_shaft": p_barnacle,
            "legs_label": "Pitch-Seamed Lee-Reef Scavenger Breeches",
            "feet_label": "Iron-Hobnailed Reef-Clambering Wrecker Boots",
            "back_style": "beacon_gaff", "p_back": p_oil_ochre, "p_back_accent": p_iron,
            "back_glow_pbr_fn": fn_sulfur_glow,
            "back_label": "Lee-Shore False-Beacon Sulfur Lantern & Horn-Reflector Gaff",
        }),
        ("smug_supercargo", "0.050000", "Shanty & De Xedaz Double-Ledger Supercargo", {
            "region": "all_ports",
            "hold": {"R": "msh_mariner_flintlock_sea_pistol"},
            "head_style": "cocked_bicorne", "p_head_main": p_velvet, "p_head_trim": p_cupro, "p_badge": p_gold,
            "head_label": "Silver-Niello Velvet Syndicate Fence Cocked Hat",
            "torso_style": "frock_coat", "slv_end": "wrist", "front_addon": "plaque", "p_addon": p_purple,
            "p_torso": p_velvet, "p_sleeve": p_purple, "p_trim": p_gold, "p_belt": p_gold, "p_baldric": p_mira_sig,
            "baldric_pbr_fn": fn_mira,
            "torso_label": "Velvet-Trimmed Prize-Broker Sea-Kaftan & Coin-Scale Belt",
            "p_glove_cuff": p_velvet, "p_glove_hand": p_shagreen,
            "gloves_label": "Cipher-Ring Waxed Kidskin Supercargo Gloves",
            "p_legs": p_purple, "with_tassets": True, "p_tasset": p_velvet,
            "p_feet": p_sealion, "p_boot_shaft": p_velvet,
            "legs_label": "Contraband-Silk Damask Fence Breeches",
            "feet_label": "Silver-Buckled De Xedaz Canal-Broker Sea-Boots",
            "back_style": "cape", "p_back": p_basalt, "cape_hem": core.CROTCH - 0.04,
            "back_label": "Dark Basalt-Dyed Nocturnal Reef-Pilot & Fence Cloak",
        }),

        # ==================== C. HOOKED-SUN PIRATES & LORDS OF NOAH'S REGRET (8 TIERS) ====================
        ("pir_ark_corsair", "0.070000", "Noah's Regret Catamaran Ark-Corsair", {
            "region": "noahs_regret", "gill_safe": True,
            "hold": {"R": "msh_mariner_boarding_cutlass", "L": "msh_hykkousoi_pelta_shield"},
            "head_style": "bandana", "p_head_main": p_hooked_sun, "p_head_trim": p_crimson,
            "head_pbr_fn": fn_hooksun,
            "head_label": "Ragged Hooked-Sun-Jack & Blood-Stripe Corsair Head-Scarf",
            "torso_style": "gill_safe_thorax", "with_barnacle_pauldrons": True, "p_pauldron": p_titanium,
            "p_torso": p_ruephus_jack, "p_sleeve": p_tar, "p_trim": p_gold, "p_belt": p_sealion, "p_baldric": p_hooked_sun,
            "torso_pbr_fn": fn_ruephus, "baldric_pbr_fn": fn_hooksun,
            "torso_label": "Gill-Safe Ark-Salvage Blood-Jack Boarding Vest & Hull Pauldron",
            "p_glove_cuff": p_shagreen, "p_glove_hand": p_tar,
            "gloves_label": "Sharkskin & Salvaged-Alloy Boarding Bracers",
            "p_legs": p_lanong, "legs_pbr_fn": fn_lanong, "p_feet": p_sealion, "p_boot_shaft": p_tar,
            "legs_label": "Lanong-Patched-Prize Corsair Sea-Breeches",
            "feet_label": "Salt-Crusted Catamaran Deck Jackboots",
            "back_style": "grapnel_axes", "p_back": p_tar, "p_back_accent": p_iron,
            "back_label": "Ark-Corsair Boarding Grapnel & Cable Harness",
        }),
        ("pir_hook_boarder", "0.060000", "Hookfleet Hooked-Sun Vanguard Boarder", {
            "region": "hookfleet_mira",
            "hold": {"R": "msh_mariner_grapnel_boarding_pike"},
            "head_style": "kettle_morion", "p_head_main": p_iron, "p_head_trim": p_gold, "p_badge": p_gold,
            "head_label": "Tarred Kettle-Brim Boarding Casque & Hooked-Sun Blazon",
            "torso_style": "plate_cuirass", "cuirass_style": "lamellar", "slv_end": "wrist",
            "p_torso": p_hooked_sun, "p_sleeve": p_sealion, "p_trim": p_gold, "p_belt": p_iron, "p_pauldron": p_iron,
            "torso_pbr_fn": fn_hooksun,
            "torso_label": "Studded Sea-Lion Hide & Iron Lamellar Hooked-Sun Boarding Jack",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_iron, "p_glove_hand": p_sealion,
            "gloves_label": "Sculpted Iron-Plate & Pigskin Vanguard Boarding Gauntlets",
            "p_legs": p_tar, "with_tassets": True, "p_tasset": p_sealion,
            "p_feet": p_iron, "p_boot_shaft": p_tar,
            "legs_label": "Tarred Canvas Vanguard Breeches & Studded Thigh-Tassets",
            "feet_label": "Iron-Shod Gunwale-Vaulting Sea-Boots",
            "back_style": "grapnel_axes", "p_back": p_sealion, "p_back_accent": p_iron,
            "back_label": "Crossed Boarding-Axe & Grapnel-Hook Dorsal Rig",
        }),
        ("pir_lantaka_gunner", "0.050000", "Bronze Lantaka Swivel-Gunner & Cannoneer", {
            "region": "lanong_tugs",
            "hold": {"R": "msh_mariner_dragon_lantaka"},
            "head_style": "brow_goggles_cap", "p_head_main": p_lanong, "p_head_trim": p_brass,
            "head_pbr_fn": fn_lanong,
            "head_label": "Lanong-Patched-Prize Wind-Scarf & Smoked Brass Flash-Goggles",
            "torso_style": "smock", "slv_end": "elbow", "front_addon": "apron", "p_addon": p_sealion,
            "p_torso": p_crimson, "p_sleeve": p_lanong, "p_trim": p_brass, "p_belt": p_brass, "p_baldric": p_sealion,
            "pod_kind": "phials", "pod_count": 4, "p_pod": p_copper,
            "torso_label": "Powder-Flash Leather Apron & Brass-Hooked Twelve-Apostles Bandolier",
            "plate_gauntlets": True, "p_glove_cuff": p_copper, "p_glove_hand": p_sealion,
            "gloves_label": "Slow-Match Linstock & Scorched-Leather Gunner Bracers",
            "p_legs": p_slop_ind, "sandals": True, "p_feet": p_hemp,
            "legs_label": "Powder-Deck Striped Abaca Gunner Slops",
            "feet_label": "Spark-Safe Rope-Soled Gun-Deck Sandals",
            "back_style": "strongbox", "p_back": p_crimson, "p_back_accent": p_copper,
            "back_label": "Copper-Hooped Lantaka Powder Pass-Box & Swivel-Yoke",
        }),
        ("pir_press_bosun", "0.050000", "Gibbet-Quay Press-Gang Bosun", {
            "region": "noahs_regret_hook",
            "hold": {"R": "Sip_PirateStonewareGrogJug"},
            "head_style": "peaked_visor_cap", "p_head_main": p_hooked_sun, "p_head_trim": p_brass, "p_badge": p_brass,
            "head_pbr_fn": fn_hooksun,
            "head_label": "Tarred Hooked-Sun Press-Bosun Peaked Cap",
            "torso_style": "plate_cuirass", "cuirass_style": "laminar", "slv_end": "wrist",
            "p_torso": p_iron, "p_sleeve": p_sealion, "p_trim": p_brass, "p_belt": p_tar, "p_baldric": p_ruephus_jack,
            "baldric_pbr_fn": fn_ruephus,
            "torso_label": "Sculpted Iron Laminar Press-Cuirass & Blood-Jack Sash",
            "plate_gauntlets": True, "p_glove_cuff": p_iron, "p_glove_hand": p_tar,
            "gloves_label": "Belaying-Pin Iron Knuckle & Leather Bosun Gauntlets",
            "p_legs": p_lanong, "legs_pbr_fn": fn_lanong, "p_feet": p_tar, "p_boot_shaft": p_hemp,
            "legs_label": "Patched Canvas Bilge & Press-Gang Breeches",
            "feet_label": "Rope-Wrapped & Tar-Soled Gibbet-Quay Deck Boots",
            "back_style": "rope_coil", "p_back": p_iron, "p_back_accent": p_brass,
            "back_label": "Salvage-Chain & Press-Gang Manacle Ring Pack",
        }),
        ("pir_quartermaster", "0.040000", "Sharkskin & Ark-Hull Quartermaster", {
            "region": "all_pirate_fleets",
            "hold": {"R": "msh_mariner_boarding_cutlass"},
            "head_style": "cocked_bicorne", "p_head_main": p_shagreen, "p_head_trim": p_gold, "p_badge": p_nacre,
            "head_label": "Gold-Braided Pelagic Sharkskin Quartermaster Bicorne",
            "torso_style": "plate_cuirass", "cuirass_style": "lamellar", "slv_end": "wrist", "haute_piece": True,
            "p_torso": p_titanium, "p_sleeve": p_ecru, "p_trim": p_gold, "p_belt": p_gold, "p_baldric": p_hooked_sun,
            "baldric_pbr_fn": fn_hooksun, "pod_kind": "pistols", "pod_count": 2, "p_pod": p_sealion,
            "torso_label": "Gold-on-Black Hooked-Sun Sash, Ark-Plate Coat & Twin Pistol Holsters",
            "p_glove_cuff": p_shagreen, "p_glove_hand": p_gold,
            "gloves_label": "Shagreen & Gilded-Brass Prize-Tally Gauntlets",
            "p_legs": p_purple, "with_tassets": True, "p_tasset": p_titanium,
            "p_feet": p_sealion, "p_boot_shaft": p_shagreen,
            "legs_label": "Captured Purple Damask Breeches & Salvaged-Alloy Tassets",
            "feet_label": "Turned-Cuff Quartermaster Corsair Jackboots",
            "back_style": "cape", "p_back": p_hooked_sun, "back_pbr_fn": fn_hooksun, "cape_hem": core.CROTCH + 0.04,
            "back_label": "Gold-on-Black Hooked-Sun Prize-Master Half-Cape",
        }),
        ("pir_emperor_captain", "0.040000", "Emparaz Pirataz Nostalgia Freebooter Captain", {
            "region": "iron_court_heirs",
            "hold": {"R": "msh_mariner_boarding_cutlass"},
            "head_style": "crowned_tricorne", "p_head_main": p_hooked_sun, "p_head_trim": p_gold, "p_badge": p_gold,
            "head_pbr_fn": fn_hooksun,
            "head_label": "Iron-Court Ship-Crowned Hooked-Sun Freebooter Tricorne",
            "torso_style": "frock_coat", "slv_end": "wrist", "with_pauldrons": True, "p_pauldron": p_gold,
            "p_torso": p_hooked_sun, "p_sleeve": p_crimson, "p_trim": p_gold, "p_belt": p_gold, "p_baldric": p_lanong,
            "torso_pbr_fn": fn_hooksun, "baldric_pbr_fn": fn_lanong,
            "torso_label": "Emparaz Pirataz Hooked-Sun Brocade Frock-Coat & Gold Epaulettes",
            "p_glove_cuff": p_purple, "p_glove_hand": p_shagreen,
            "gloves_label": "Gold-Galloon Velvet & Shagreen Pirate-Emperor Cuffs",
            "p_legs": p_purple, "with_tassets": True, "p_tasset": p_gold,
            "plate_greaves": True, "poleyn": True, "p_feet": p_crimson,
            "legs_label": "Captured Imperial Damask Breeches & Gilded Tassets",
            "feet_label": "Sculpted Crimson-and-Gold Admiral Greave-Boots",
            "back_style": "cape", "p_back": p_hooked_sun, "back_pbr_fn": fn_hooksun, "cape_hem": core.KNEE + 0.04,
            "back_label": "Billowing Black & Gold Hooked-Sun Naval Cloak",
        }),
        ("pf_marxal_restorationist", "0.030000", "PF-01 Admiral Vasko Marxal Hooked-Sun Restorationist", {
            "region": "pf01_marxal_legitimists",
            "hold": {"R": "msh_mariner_flintlock_sea_pistol"},
            "head_style": "cocked_bicorne", "with_plume": True, "p_plume": p_ecru,
            "p_head_main": p_purple, "p_head_trim": p_gold, "p_badge": p_gold,
            "head_pbr_fn": fn_hooksun_purple,
            "head_label": "PF-01 Vasko Marxal Plumed Imperial-Purple & Gold Tax-Admiral Bicorne",
            "torso_style": "plate_cuirass", "cuirass_style": "gothic", "slv_end": "wrist", "haute_piece": True,
            "front_addon": "plaque", "p_addon": p_mira_sig, "addon_pbr_fn": fn_mira,
            "p_torso": p_purple, "p_sleeve": p_purple, "p_trim": p_gold, "p_belt": p_gold,
            "p_pauldron": p_gold, "p_baldric": p_mira_sig, "baldric_pbr_fn": fn_mira,
            "torso_pbr_fn": fn_hooksun_purple,
            "torso_label": "Pseudo-Customs Mira-Signal & Hooked-Sun Privateer Admiral Coat & Tax-Receipt Sash",
            "p_glove_cuff": p_purple, "p_glove_hand": p_ecru,
            "gloves_label": "Stamped Customs-Seal Velvet & White Kidskin Admiral Cuffs",
            "p_legs": p_purple, "with_tassets": True, "p_tasset": p_gold,
            "plate_greaves": True, "poleyn": True, "p_feet": p_purple,
            "legs_label": "Marxal Restorationist Purple Damask Breeches & Gilded Faulds",
            "feet_label": "Gilded Steel & Imperial-Leather Privateer Admiral Jackboots",
            "back_style": "cape", "p_back": p_purple, "back_pbr_fn": fn_hooksun_purple, "cape_hem": core.KNEE + 0.03,
            "back_label": "Imperial-Purple & Hooked-Sun Legitimist Boat-Cloak",
        }),
        ("hero_bloody_ruephus", "0.000000", "Dread Admiral Bloody Ruephus (Pirate-King of Noah's Regret)", {
            "type": "important_npc", "region": "noahs_regret_hq",
            "hold": {"R": "msh_mariner_boarding_cutlass"},
            "head_style": "crowned_tricorne", "with_plume": True, "p_plume": p_crimson,
            "p_head_main": p_ruephus_jack, "p_head_trim": p_gold, "p_badge": p_barnacle,
            "head_pbr_fn": fn_ruephus,
            "head_label": "Crowned Skull-and-Hook Dread Tricorne of Bloody Ruephus",
            "torso_style": "plate_cuirass", "cuirass_style": "gothic", "slv_end": "wrist", "haute_piece": True,
            "p_torso": p_ruephus_jack, "p_sleeve": p_crimson, "p_trim": p_gold, "p_belt": p_barnacle,
            "p_pauldron": p_titanium, "p_baldric": p_tar,
            "torso_pbr_fn": fn_ruephus, "pod_kind": "pistols", "pod_count": 4, "p_pod": p_iron,
            "torso_label": "Blood-Jack Relic-Armored Greatcoat, Catamaran Titanium Epaulettes & Quad-Pistol Baldric",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_titanium, "p_glove_hand": p_crimson,
            "gloves_label": "Barnacle-Crusted Catamaran-Alloy Dread Admiral Gauntlets",
            "p_legs": p_ruephus_jack, "legs_pbr_fn": fn_ruephus, "with_tassets": True, "p_tasset": p_titanium,
            "plate_greaves": True, "poleyn": True, "p_feet": p_crimson,
            "legs_label": "Crimson Blood-Jack Breeches & Salvaged Catamaran Tassets",
            "feet_label": "Salt-Crusted Reliquary Steel & Gold Dread Admiral Greaves",
            "back_style": "cape", "p_back": p_ruephus_jack, "back_pbr_fn": fn_ruephus, "cape_hem": core.KNEE + 0.02,
            "back_label": "Towering Crimson-and-Black Ruephus-Blood-Jack Sovereign Cloak",
        }),

        # ==================== D. NET-NEW 4 ROAMING PIRATE CAPTAINS / PC (`PF-02..05`, `0.0` LAST!) ====================
        ("hero_pf02_kapitan_manua", "0.000000", "Kapitan Manu'a (PF-02 Outer-Shoal Lanong Sweep-Raider)", {
            "type": "important_npc", "region": "outer_shoal_lanong",
            "hold": {"R": "msh_mariner_boarding_cutlass"},
            "head_style": "horned_bandana", "p_head_main": p_lanong, "p_head_trim": p_ikat,
            "p_badge": p_nacre, "p_horn": p_bone, "head_pbr_fn": fn_lanong,
            "head_label": "Horned Lanong-Patched-Prize & Shark-Tooth Raider War-Crest",
            "torso_style": "plate_cuirass", "cuirass_style": "lamellar", "slv_end": "elbow",
            "front_addon": "kapkap", "p_addon": p_nacre,
            "p_torso": p_lanong, "p_sleeve": p_ikat, "p_trim": p_cupro, "p_belt": p_ikat,
            "p_pauldron": p_cupro, "p_baldric": p_ikat, "torso_pbr_fn": fn_lanong,
            "torso_label": "Rattan-and-Cupronickel Lanong-Prize Corselet, Nacre Kapkap & Crimson Ikat Sash",
            "p_glove_cuff": p_cupro, "p_glove_hand": p_shagreen,
            "gloves_label": "Cupronickel & Shark-Tooth Outer-Shoal Sweep-Raider Bracers",
            "legs_style": "kilt_skirt", "p_legs": p_ikat, "p_underlegs": p_lanong, "legs_pbr_fn": fn_lanong,
            "with_tassets": True, "p_tasset": p_cupro, "sandals": True, "p_feet": p_hemp,
            "legs_label": "Crimson Hinggi-Ikat & Patched-Prize Lanong Raider Kilt",
            "feet_label": "Plaited Pandan & Cupronickel Outrigger Boarding Sandals",
            "back_style": "grapnel_axes", "p_back": p_ikat, "p_back_accent": p_cupro,
            "back_label": "Carved Karakoa Prow-Totem & Swivel-Lantaka Rest Rig",
        }),
        ("hero_pf03_trierarch_nerissa", "0.000000", "Trierarch Nerissa (PF-03 Renegade Hykkousoi Bronze-Ram Corsair)", {
            "type": "important_npc", "region": "trigon_sea_caves",
            "gill_safe": True, "mods": ["mod_gills"],
            "skin": ["#7c8c94", "#687a84", "#8e9ca2"],
            "hold": {"R": "msh_hykkousoi_kopis", "L": "msh_hykkousoi_pelta_shield"},
            "head_style": "sea_dragon_helm", "p_head_main": p_verdigris, "p_head_trim": p_nacre, "p_badge": p_gold,
            "head_label": "Crested Verdigris-Bronze & Grown-Nacre Sea-Dragon Helm",
            "torso_style": "gill_safe_thorax", "with_barnacle_pauldrons": True, "p_pauldron": p_nacre,
            "p_torso": p_verdigris, "p_sleeve": p_tar, "p_trim": p_nacre, "p_belt": p_gold, "p_baldric": p_hooked_sun,
            "baldric_pbr_fn": fn_hooksun,
            "torso_label": "Lateral-Vented Gill-Safe Verdigris-Bronze & Grown-Nacre Corsair Thorax",
            "plate_gauntlets": True, "p_glove_cuff": p_verdigris, "p_glove_hand": p_nacre,
            "gloves_label": "Verdigris-Bronze & Nacre-Scute Night-Swimmer Vambraces",
            "legs_style": "kilt_skirt", "p_legs": p_hooked_sun, "p_underlegs": p_tar, "legs_pbr_fn": fn_hooksun,
            "with_tassets": True, "p_tasset": p_nacre, "plate_greaves": True, "p_feet": p_verdigris,
            "legs_label": "Sea-Slate & Hooked-Sun Corsair Pteruges w/ Grown-Nacre Tassets",
            "feet_label": "Verdigris-Bronze & Nacre Trireme-Rammer Greaves",
            "back_style": "cape", "p_back": p_hooked_sun, "back_pbr_fn": fn_hooksun, "cape_hem": core.KNEE + 0.04,
            "back_label": "Black-and-Gold Hooked-Sun-Jack Renegade Chlamys Cape",
        }),
        ("hero_pf04_brimstone_goro", "0.000000", "\"Brimstone\" Goro (PF-04 Boiling-Bay Sulfur Wrecker Boss)", {
            "type": "important_npc", "region": "boiling_bay_hq",
            "hold": {"R": "msh_bandit_hullcutter_boarding_axe", "L": "rsm_false_beacon_sulfur_lantern"},
            "head_style": "cowl_respirator", "p_head_main": p_copper, "p_head_trim": p_sulfur, "p_mask": p_iron,
            "lens_pbr_fn": fn_sulfur_glow,
            "head_label": "Heavy Copper-Riveted Boiling-Bay Fumarole Breather-Visor Helm",
            "torso_style": "plate_cuirass", "cuirass_style": "laminar", "slv_end": "wrist", "haute_piece": True,
            "p_torso": p_iron, "p_sleeve": p_oil_amber, "p_trim": p_copper, "p_belt": p_sulfur,
            "p_pauldron": p_copper, "p_baldric": p_smug_tapa,
            "torso_pbr_fn": fn_goro_sulfur, "baldric_pbr_fn": fn_tapa,
            "torso_label": "Sulfur-Crystal Crusted Wrecker Chain-and-Plate Fumarole Boss Coat",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_copper, "p_glove_hand": p_iron,
            "gloves_label": "Copper-Riveted Hullcutter & Brimstone-Slag Gauntlets",
            "p_legs": p_tar, "with_tassets": True, "p_tasset": p_iron, "tasset_pbr_fn": fn_goro_sulfur,
            "plate_greaves": True, "poleyn": True, "p_feet": p_copper,
            "legs_label": "Sulfur-Crusted Chain-Skirted Boiling-Bay Wrecker Breeches",
            "feet_label": "Heavy Copper-Shod Fumarole Reef-Smasher Sabaton Boots",
            "back_style": "beacon_gaff", "p_back": p_sulfur, "p_back_accent": p_copper,
            "back_glow_pbr_fn": fn_sulfur_glow,
            "back_label": "Boiling-Bay Sulfur-Condenser & False-Beacon Boss Rig",
        }),
        ("pc_pf05_freebooter_sava", "0.000000", "Captain Sava (PF-05 Playable Prize-Xebec Chain-Breaker Freebooter)", {
            "type": "playable_preset", "region": "zeijani_nereus_lanes",
            "hold": {"R": "msh_mariner_boarding_cutlass"},
            "head_style": "plumed_slouch", "p_plume": p_crimson,
            "p_head_main": p_sealion, "p_head_trim": p_gold, "p_badge": p_crimson,
            "head_label": "Dashing Crimson-Plumed Sea-Slouch Freebooter Hat",
            "torso_style": "frock_coat", "slv_end": "wrist", "with_pauldrons": True, "p_pauldron": p_sealion,
            "p_torso": p_hooked_sun, "p_sleeve": p_ecru, "p_trim": p_crimson, "p_belt": p_brass, "p_baldric": p_sealion,
            "torso_pbr_fn": fn_hooksun, "pod_kind": "pistols", "pod_count": 2, "p_pod": p_brass,
            "torso_label": "Asymmetric Hooked-Sun Leather-and-Brocade Sea-Coat & Octant-Pistol Baldric",
            "p_glove_cuff": p_crimson, "p_glove_hand": p_sealion,
            "gloves_label": "Turned-Back Crimson Brocade & Sea-Leather Duelist Gloves",
            "p_legs": p_ecru, "with_tassets": True, "p_tasset": p_hooked_sun, "tasset_pbr_fn": fn_hooksun,
            "p_feet": p_sealion, "p_boot_shaft": p_crimson,
            "legs_label": "Prize-Xebec Sea-Duck Breeches & Hooked-Sun Skirts",
            "feet_label": "Brass-Spurred Freebooter Captain Quarterdeck Boots",
            "back_style": "cape", "p_back": p_crimson, "back_pbr_fn": fn_hooksun, "cape_hem": core.CROTCH + 0.04,
            "back_label": "Broken-Shackle Red-and-Black Hooked-Sun Chain-Breaker Half-Cape",
        }),
    ]


# ===========================================================================================================
# 6. PARALLEL SHARD COMPILER, PEOPLE DICTIONARY BUILDER & STRICT 1K PBR AUDIT
# ===========================================================================================================
RSM_SHARD_RANGES: Dict[str, Tuple[str, int, int]] = {
    "rsm2_m_0": ("m", 0,  6),
    "rsm2_m_1": ("m", 6,  12),
    "rsm2_m_2": ("m", 12, 18),
    "rsm2_m_3": ("m", 18, 24),
    "rsm2_f_0": ("f", 0,  6),
    "rsm2_f_1": ("f", 6,  12),
    "rsm2_f_2": ("f", 12, 18),
    "rsm2_f_3": ("f", 18, 24),
}


def _run_rsm_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    sex, idx0, idx1 = RSM_SHARD_RANGES[shard_id]
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    items_out: List[Dict[str, Any]] = []
    outfits_out: Dict[str, Dict[str, Any]] = {}

    with maritime_pbr_scope():
        set_body(body_id)
        specs = get_ring_sea_mariners_tier_specs()
        for tid, _sh, _lbl, spec in specs[idx0:idx1]:
            its, outf = build_maritime_6slot_tier(CULTURE_ID, PREFIX, sex, tid, spec)
            items_out.extend(its)
            outfits_out[tid] = outf

    return shard_id, items_out, outfits_out, round(time.perf_counter() - t0, 2)


def build_ring_sea_mariners_people_entry(
    m_outfits: Dict[str, Dict[str, Any]],
    f_outfits: Dict[str, Dict[str, Any]],
) -> Dict[str, Any]:
    base_doc = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    base_rsm = next(copy.deepcopy(p) for p in base_doc["peoples"] if p.get("id") == "ring_sea_mariners")

    specs = get_ring_sea_mariners_tier_specs()
    tiers: List[List[Any]] = [[tid, float(Decimal(sh))] for tid, sh, _, _ in specs]
    labels: Dict[str, str] = {tid: lbl for tid, _, lbl, _ in specs}

    base_rsm["note"] = (
        "Polyglot 1.93-2.0 atm Ring Sea maritime crews across four strata — Gilda de Navigadarz & Port Mira truce-port "
        "merchant sailors, De Xedaz / Boiling-Bay Brimstone cove-smugglers & false-beacon wreckers, Hooked-Sun corsairs "
        "of Hookfleet & Noah's Regret (incl. PF-01 Vasko Marxal & Dread Admiral Bloody Ruephus), and Roaming Pirate "
        "Captains PF-02..05 (Kapitan Manu'a, gill-safe Hykkousoi Trierarch Nerissa, Brimstone Goro & playable Captain "
        "Sava; 24 v2 1K PBR + UV2-beveled M+F tiers = 288 `rsm2_*` pieces wiring all 5 maritime/pirate PBR pattern sets)."
    )
    base_rsm["tiers"] = tiers
    base_rsm["tier_labels"] = labels
    base_rsm["outfits"] = {
        "male": copy.deepcopy(m_outfits),
        "female": copy.deepcopy(f_outfits),
    }
    base_rsm["godot_native"] = True
    return base_rsm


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


def verify_maritime_wardrobe_batch(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    expected_tiers: int,
    prefix: str,
    required_gill_safe_tiers: Sequence[str],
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

    m_map = {it["id"]: it for it in male_items}
    f_map = {it["id"]: it for it in female_items}
    assert len(m_map) == exp_cnt and len(f_map) == exp_cnt, "Duplicate piece IDs detected — every slot must be unique!"

    for sex_k, s_ch, slot_map in (("male", "m", m_map), ("female", "f", f_map)):
        outfits = people_entry["outfits"][sex_k]
        assert set(outfits.keys()) == {t[0] for t in people_entry["tiers"]}
        for tid, _ in people_entry["tiers"]:
            o = outfits[tid]
            if tid in required_gill_safe_tiers:
                assert o.get("gill_safe") is True, f"{tid}.{sex_k} missing gill_safe: True!"
                t_item = slot_map[o["torso"]]
                assert t_item.get("gill_safe") is True, f"{t_item['id']} missing gill_safe: True!"
                assert "Human.nipple" not in t_item.get("hide_parts", []), f"{t_item['id']} must be open_torso!"
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                assert gid and gid in slot_map and slot_map[gid]["slot"] == sl, f"Invalid {sex_k}.{tid}.{sl}={gid}"
                assert str(gid).startswith(f"{prefix}_{s_ch}_")
            hold = o.get("hold") or {}
            for hk in ("R", "L"):
                if hk in hold:
                    pid = hold[hk]
                    assert pid in ALLOWED_RSM_PROPS and hk in ALLOWED_RSM_PROPS[pid], (
                        f"Invalid prop/hand {pid} in {tid}.hold.{hk}"
                    )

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

            # Verify exact 1024x1024 JPEG Albedo + 512x512 JPEG Normal + 512x512 JPEG ORM
            alb_im = next(im for im in imgs if str(im.get("name", "")).endswith("_albedo"))
            nrm_im = next(im for im in imgs if str(im.get("name", "")).endswith("_normal"))
            orm_im = next(im for im in imgs if str(im.get("name", "")).endswith("_orm"))
            for im_chk, exp_sz in ((alb_im, (1024, 1024)), (nrm_im, (512, 512)), (orm_im, (512, 512))):
                assert im_chk.get("mimeType") == "image/jpeg", f"{gid} {im_chk.get('name')} not JPEG!"
                bv_c = j["bufferViews"][im_chk["bufferView"]]
                pil_c = Image.open(io.BytesIO(b[bv_c.get("byteOffset", 0):bv_c.get("byteOffset", 0) + bv_c["byteLength"]]))
                assert pil_c.size == exp_sz, f"{gid} {im_chk.get('name')} size {pil_c.size} != {exp_sz}!"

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
        f"100% 1024x1024 JPEG Albedo + 512x512 Normal/ORM, 0 Head-weight leaks, "
        f"max_bare_head={max_bare_head_mm:.2f}mm, max_island_gap={max_island_mm:.2f}mm <= 18.0mm."
    )


def compile_all_ring_sea_mariners() -> Tuple[Dict[str, Any], List[Dict[str, Any]], List[Dict[str, Any]], float]:
    t0 = time.perf_counter()
    shards = list(RSM_SHARD_RANGES.keys())
    print(f"[ring_sea_mariners_native] Compiling 288 M+F 1K PBR garments (24 tiers x 6 slots x 2) across {len(shards)} workers...")

    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=min(8, len(shards))) as pool:
        for sid, items_out, outfits_out, sec_s in pool.map(_run_rsm_shard, shards):
            shard_items[sid] = items_out
            shard_outfits[sid] = outfits_out
            print(f"  [shard {sid:<9}] compiled {len(items_out):>3} garments in {sec_s:>6.2f}s")

    male_items = sum((shard_items[f"rsm2_m_{k}"] for k in range(4)), [])
    female_items = sum((shard_items[f"rsm2_f_{k}"] for k in range(4)), [])

    m_outfits: Dict[str, Dict[str, Any]] = {}
    f_outfits: Dict[str, Dict[str, Any]] = {}
    for k in range(4):
        m_outfits.update(shard_outfits[f"rsm2_m_{k}"])
        f_outfits.update(shard_outfits[f"rsm2_f_{k}"])

    people_entry = build_ring_sea_mariners_people_entry(m_outfits, f_outfits)
    verify_maritime_wardrobe_batch(
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        expected_tiers=24,
        prefix=PREFIX,
        required_gill_safe_tiers=(
            "sail_topman",
            "sail_harpooner",
            "smug_pearl_diver",
            "pir_ark_corsair",
            "hero_pf03_trierarch_nerissa",
        ),
    )
    elapsed = round(time.perf_counter() - t0, 2)
    return people_entry, male_items, female_items, elapsed


def main() -> None:
    people_entry, male_items, female_items, elapsed = compile_all_ring_sea_mariners()
    clean_m = [{k: v for k, v in it.items() if k != "_body"} for it in male_items]
    clean_f = [{k: v for k, v in it.items() if k != "_body"} for it in female_items]
    stage_path = HERE / "_stage_r3_peoples.json"
    existing: Dict[str, Any] = {}
    if stage_path.exists():
        try:
            existing = json.loads(stage_path.read_text(encoding="utf-8"))
        except Exception:
            existing = {}

    peoples_map = {str(p["id"]): p for p in existing.get("peoples", []) if isinstance(p, dict) and p.get("id")}
    peoples_map["ring_sea_mariners"] = people_entry

    m_map = {str(it["id"]): it for it in existing.get("male_items", []) if isinstance(it, dict) and it.get("id")}
    for it in clean_m:
        m_map[str(it["id"])] = it
    f_map = {str(it["id"]): it for it in existing.get("female_items", []) if isinstance(it, dict) and it.get("id")}
    for it in clean_f:
        f_map[str(it["id"])] = it

    ordered_ids = [pid for pid in ("ring_sea_mariners", "hookfleet") if pid in peoples_map] + [
        pid for pid in peoples_map if pid not in ("ring_sea_mariners", "hookfleet")
    ]
    payload: Dict[str, Any] = {
        "peoples": [peoples_map[pid] for pid in ordered_ids],
    }
    for pid in ordered_ids:
        payload[pid] = peoples_map[pid]
    payload["male_items"] = list(m_map.values())
    payload["female_items"] = list(f_map.values())
    stage_path.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")
    print(f"[STAGE R3 OK] Updated {stage_path} with ring_sea_mariners ({len(clean_m)}M + {len(clean_f)}F items) in {elapsed:.2f}s.")


if __name__ == "__main__":
    main()
