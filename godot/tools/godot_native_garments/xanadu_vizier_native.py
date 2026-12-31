#!/usr/bin/env python3
"""Hero Character Wardrobe & Chancery Staff Builder — **The Grand Vizier of Xanadu** (`xanadu_vizier_native.py`).

High-craft couture quality pass synthesizing Reference Image #1 (`media_1796034007797_e3fc9eed.jpg`),
Reference Image #2 (`media_1796034236183_f2eeb549.jpg`), and `LORE.md` §6.13:
  - **Gaunt, Conscientious Statesman Physique**: Tall (`scale: 1.04`), lean, overworked frame (`weight: -0.62`,
    `muscle: -0.15`, `age: 0.60`), sunken cheeks, aquiline nose, sleepless eye-bags, and long pointed jet-black beard
    with winged mustache (`beard_s6_10_needle_spear_beard`, `#141216`).
  - **6 Godot-Native v2 1K PBR + `UV2` Beveled Garment Slots (`xnv_{m,f}_vizier_*`)**:
      1. `head`   (`xnv_{s}_vizier_plumed_turban`): Tall coiled deep aubergine-mulberry & obsidian silk turban seated
                  cleanly above the brows (`0` hidden brow/forehead triangles!), ornate 24k gold diamond *jiqa* brooch
                  set with a Lāitwāl moonglass-opal cabochon, and sweeping midnight-indigo/black night-heron plume.
      2. `torso`  (`xnv_{s}_vizier_chancery_kaftan`): Deep jet-black cut-velvet bodice traced with fine calligraphic
                  pale-antique-gold arabesque filigree (`#2`); unified smooth double-layered crimson-damask & black-velvet
                  V-lapels flaring out to razor-sharp vampyric Chancery shoulder-wings (`#1` + `#2`); dramatic high flared
                  royal-plum/crimson-lined obsidian standing collar (`#1`); wide draped deep-crimson damask bell sleeves
                  finished with black velvet, woven gold ribbon & pleated black-gold silk cuff folds (`#2`); wide gold-filigree
                  black sash + 3D 8-spoke gold Chancery/Astrolabe clasp (`#1`) + left-hip ivory *Qud*-ledger scroll tube &
                  chased-brass inkhorn (`LORE.md` §6.13); and floor-sweeping split oxblood-crimson damask skirt framing a
                  dead-straight jet-black velvet central stole with fine gold interlace & diamond spearpoint (`#2` + `#1`).
      3. `gloves` (`xnv_{s}_vizier_inkstained_cuffs`): Fitted black-velvet & gold-filigree inner cuffs + 3D gold Diwan signet ring.
      4. `legs`   (`xnv_{s}_vizier_under_robes`): Midnight-plum shot-silk court under-trousers (`legged=True`).
      5. `feet`   (`xnv_{s}_vizier_court_khussa`): Pointed obsidian Morocco-leather & gold-filigree court slippers.
      6. `back`   (`xnv_{s}_vizier_shadow_cloak`): Native `layer=2` open-sheet floor-sweeping (`±0.44 m`) jet-black velvet
                  cloak with crimson-plum border facings & fine antique-gold scrollwork (`0` skirt bleed-through!).
  - **Bespoke 1K PBR Prop (`R`: `xnv_vizier_serpent_staff`)**:
      `~1.73 m` solid forged 24k antique-gold Chancery staff with octagonal chased shaft, obsidian wire-wrapped grip,
      8-spoke *Qud*-assay lotus capital with 3-node Verlet crimson-gold seal tassel (`Tassel_0`), and sinuous double-S-coiled
      golden cobra with engraved gold scales, crimson-damascened hood, fangs, and ruby cabochon eyes (`#1`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/xanadu_vizier_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image
from scipy.interpolate import CubicSpline
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
GODOT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube, trousers  # noqa: E402
from garments.types.footwear import boots  # noqa: E402


# ===========================================================================================================
# 1. REFINED COUTURE PALETTE & `patterns/xanadu/*` BINDINGS
# ===========================================================================================================

VIZIER_HEX: Dict[str, str] = {
    "xnv_velvet_jet":     "#08070b",  # Deep light-absorbing jet-black cut velvet (Ref #2 chest, lapels, stole & cloak)
    "xnv_obsidian_silk":  "#120f17",  # Midnight-obsidian pleated silk lining & inner cuffs
    "xnv_crimson_broc":   "#690b17",  # Rich deep oxblood-crimson Mughal/Safavid jacquard brocade (Ref #2)
    "xnv_crimson_dark":   "#26050b",  # Deep black-cherry damask warp shadow
    "xnv_aubergine_plum": "#441138",  # Sinister royal aubergine-plum coiled turban & collar lining (Ref #1)
    "xnv_plum_deep":      "#22081e",  # Dark mulberry-plum shadow fold & court under-robes (Ref #1)
    "xnv_gold_ant":       "#c8a862",  # Refined pale antique champagne-gold bullion filigree (Ref #2 — never neon yellow!)
    "xnv_gold_hi":        "#e4c67c",  # Gleaming 24k Xanadu gold highlight & *jiqa* metalwork (Ref #1/#2)
    "xnv_gold_bronze":    "#8c6b2d",  # Burnished chancery brass/gold shadow recess
    "xnv_plume_night":    "#101426",  # Iridescent midnight-indigo & jet-black night-heron plume (Ref #1)
    "xnv_opal_moon":      "#ccebe7",  # Lāitwāl precious moonglass-opal cabochon (Ref #1 turban brooch + Lore)
    "xnv_ruby_gem":       "#a81124",  # Crimson ruby cabochon eye & Diwan signet stone
    "xnv_ivory_qud":      "#dfd4bc",  # Carved ivory Qud-ledger scroll cylinder at left hip (Lore §6.13)
}

VIZIER_PATTERNS: Dict[str, str] = {
    "xnv_p_gilt":        "xanadu/mughal-gilt-ceiling",
    "xnv_p_wheel":       "xanadu/khalat-wheel-brocade",
    "xnv_p_eight_spoke": "xanadu/prismarchy-eight-spoke",
    "xnv_p_opal":        "xanadu/moonglass-opal",
    "xnv_p_mosaic":      "xanadu/xanadu-mosaic-brocade",
    "xnv_p_two_horns":   "xanadu/two-horns-brocade",
    "xnv_p_lozenge":     "xanadu/lozenge",
}


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _laplacian_smooth_grid(G: np.ndarray, iters: int = 3, closed_cols: bool = False, pin_ends: bool = True) -> np.ndarray:
    """Smooth a 3D `(R, C, 3)` couture surface grid so zero per-vertex facets or kinks ever appear."""
    out = G.copy()
    R_n, C_n = out.shape[:2]
    for _ in range(iters):
        c_sm = out.copy()
        if closed_cols:
            c_sm = 0.50 * out + 0.25 * np.roll(out, 1, axis=1) + 0.25 * np.roll(out, -1, axis=1)
        elif C_n >= 3:
            c_sm[:, 1:-1] = 0.50 * out[:, 1:-1] + 0.25 * (out[:, :-2] + out[:, 2:])
        r_sm = c_sm.copy()
        if R_n >= 3:
            r_sm[1:-1] = 0.56 * c_sm[1:-1] + 0.22 * (c_sm[:-2] + c_sm[2:])
            if not pin_ends:
                r_sm[0] = 0.70 * c_sm[0] + 0.30 * c_sm[1]
                r_sm[-1] = 0.70 * c_sm[-1] + 0.30 * c_sm[-2]
        out = r_sm
    return out


# ===========================================================================================================
# 2. CALLIGRAPHIC FILIGREE ARABESQUE, SPEARPOINT STOLE & DEEP OXBLOOD DAMASK 1K PBR SYNTHESIZERS
# ===========================================================================================================

def _fine_filigree_arabesque(
    u: np.ndarray,
    v: np.ndarray,
    nu: float = 5.0,
    nv: float = 5.0,
    mirror_u: bool = True,
    thinness: float = 0.068,
    pat_gilt: Optional[Dict[str, np.ndarray]] = None,
) -> Tuple[np.ndarray, np.ndarray]:
    """Synthesize Ref-#2's crisp, lacy, delicate pale-antique-gold couched threadwork (~25% thread coverage over
    75% deep matte jet-black velvet — zero blobby yellow spots!).
    Returns `(gold_mask_01, cord_height_01)`.
    """
    uu = np.abs(u - 0.50) * 2.0 if mirror_u else u
    su = uu * nu * math.pi
    sv = v * nv * math.pi

    # Delicate twin-stem Persian *islimi* spiral vine tracery (thin zero-crossings of harmonic fields!)
    f1 = np.sin(su) * np.cos(sv) + 0.42 * np.cos(2.0 * su + sv)
    f2 = np.cos(su * 1.5 - 0.5 * np.sin(sv * 2.0)) * np.sin(sv * 1.5 + 0.5 * np.cos(su * 2.0))
    # Sharp thin calligraphic stroke (`thinness ~ 0.068` -> crisp 1.5–2.5 px gold bullion cord!)
    vine_1 = np.exp(-((np.abs(f1) / max(thinness, 0.025)) ** 2.6))
    vine_2 = np.exp(-((np.abs(f2 - 0.22) / max(thinness * 0.82, 0.022)) ** 2.6))

    # Open-centered lotus/palmette outline rings (outline ONLY, keeping centers dark velvet!)
    gu = ((uu * nu * 0.5 + 0.5) % 1.0) - 0.5
    gv = ((v * nv * 0.5 + 0.5) % 1.0) - 0.5
    r_n = np.hypot(gu, gv)
    th_n = np.arctan2(gv, gu)
    pet_r = 0.20 + 0.05 * np.cos(6.0 * th_n)
    lotus_ring = np.exp(-((np.abs(r_n - pet_r) / 0.026) ** 2.4))

    raw = np.maximum(np.maximum(vine_1, vine_2 * 0.90), lotus_ring * 0.92)

    # Blend crisp edge-detected filigree ridges from `xanadu/mughal-gilt-ceiling` when provided!
    if pat_gilt is not None:
        sh_h, W = raw.shape
        pg = gnat._tile_sample_2d(pat_gilt["albedo_lin"], sh_h, W, max(1.0, nu * 0.5), max(1.0, nv * 0.5))
        lum = 0.299 * pg[..., 0] + 0.587 * pg[..., 1] + 0.114 * pg[..., 2]
        # Extract high-pass filigree outlines (never solid fills!)
        grad = np.hypot(np.roll(lum, -1, axis=1) - np.roll(lum, 1, axis=1),
                        np.roll(lum, -1, axis=0) - np.roll(lum, 1, axis=0))
        filigree_edge = np.clip((grad - 0.08) / 0.16, 0.0, 1.0)
        raw = np.maximum(raw, filigree_edge * 0.72)

    mask = np.clip((raw - 0.42) / 0.20, 0.0, 1.0).astype(np.float32)
    twist = 0.55 + 0.45 * np.sin(su * 26.0 + sv * 24.0)
    hgt = (mask * (0.50 + 0.50 * twist)).astype(np.float32)
    return mask, hgt


def _crimson_damask_weave(
    sh_h: int,
    W: int,
    pat_wheel: Optional[Dict[str, np.ndarray]],
    pat_gilt: Optional[Dict[str, np.ndarray]],
    rep_u: float = 3.5,
    rep_v: float = 3.5,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Build Ref-#2's deep, saturated oxblood-crimson & black-wine jacquard brocade (`alb_lin, rgh, hgt`)."""
    v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]

    c_crim_hi = _lin("#7d0d1b")    # Lustrous ruby-crimson satin motif
    c_crim_mid = _lin("#4c0711")   # Rich dark oxblood ground
    c_blk_warp = _lin("#120307")   # Deep black-cherry floral shadow tracery

    jacq = np.zeros((sh_h, W), dtype=np.float32)
    if pat_wheel is not None:
        pw = gnat._tile_sample_2d(pat_wheel["albedo_lin"], sh_h, W, rep_u, rep_v)
        pw_lum = 0.299 * pw[..., 0] + 0.587 * pw[..., 1] + 0.114 * pw[..., 2]
        p25, p85 = float(np.percentile(pw_lum, 25)), float(np.percentile(pw_lum, 85))
        jacq = np.clip((pw_lum - p25) / max(p85 - p25, 0.05), 0.0, 1.0)

    fil_m, _ = _fine_filigree_arabesque(u, v, nu=rep_u * 2.0, nv=rep_v * 2.0, mirror_u=False, thinness=0.085, pat_gilt=pat_gilt)
    twill = 0.5 + 0.5 * np.sin(u * W * 0.52 + v * sh_h * 0.52)
    broc = np.clip(0.55 * jacq + 0.45 * fil_m, 0.0, 1.0)
    one_m_broc = np.maximum(1.0 - broc[..., None], 0.0)
    broc_pos = np.maximum(broc[..., None], 0.0)

    # Rich crimson-dominant brocade (`75%` deep oxblood/ruby satin + `25%` dark wine-black floral shadow!)
    alb = (
        c_blk_warp[None, None, :] * (one_m_broc ** 1.4) * 0.55
        + c_crim_mid[None, None, :] * (0.70 + 0.30 * twill[..., None]) * 0.62
        + c_crim_hi[None, None, :] * (broc_pos ** 1.15) * 0.68
    )
    rgh = (0.58 - 0.22 * broc).astype(np.float32)
    hgt = (0.28 + 0.46 * broc + 0.08 * twill).astype(np.float32)
    return np.clip(alb, 0.0, 1.0), rgh, hgt


def _spearpoint_stole_motif(
    u: np.ndarray,
    v: np.ndarray,
    pat_gilt: Optional[Dict[str, np.ndarray]] = None,
) -> Tuple[np.ndarray, np.ndarray]:
    """Synthesize Ref-#2's razor-sharp, lacy antique-gold vertical interlace & diamond spearpoint on the central stole!"""
    du = np.abs(u - 0.50) * 2.0  # 0 at centerline, 1 at outer stole edge

    # Crisp thin twin woven gold vertical border pinstripes (`du ~ 0.86` & `0.78`)
    side_rail = (np.abs(du - 0.86) < 0.032) | (np.abs(du - 0.77) < 0.014)

    # Central Gold Spearpoint Medallion (`v` from `0.00` down to `0.68`, leaving `v in [0.72..1.0]` pure jet-black velvet `#2`!)
    half_w = np.where(
        v < 0.32,
        0.54 - 0.06 * (v / 0.32),
        np.where(
            v < 0.56,
            0.48 * (1.0 - 0.54 * ((v - 0.32) / 0.24)),
            np.maximum(0.0, 0.22 * (1.0 - (v - 0.56) / 0.13)),
        ),
    )
    in_spear = (v <= 0.69) & (du <= half_w)
    # Thin, razor-crisp diamond spearpoint outline (`Ref #2` delicate gold needle-tip at `v = 0.69 -> 0.74`!)
    spear_outline = (v <= 0.695) & (np.abs(du - half_w) < 0.026)
    lower_needle_diamond = (v > 0.67) & (v <= 0.745) & (np.abs(du - np.maximum(0.0, 0.14 * (1.0 - np.abs(v - 0.708) / 0.037))) < 0.022)

    fil_g, fil_h = _fine_filigree_arabesque(u, v * 1.5, nu=3.0, nv=8.0, mirror_u=True, thinness=0.072, pat_gilt=pat_gilt)
    # Central almond mandorla ring around `v = 0.24` (`Ref #2`!)
    ov_r = np.hypot(du / 0.22, (v - 0.24) / 0.065)
    ov_mandorla = (np.abs(ov_r - 1.0) < 0.13) | (np.abs(ov_r - 0.52) < 0.12)

    inner_lace = in_spear & ((fil_g > 0.30) | ov_mandorla)
    gold_m = np.clip(
        side_rail.astype(np.float32) * 0.90
        + np.maximum(spear_outline.astype(np.float32), lower_needle_diamond.astype(np.float32)) * 0.96
        + inner_lace.astype(np.float32) * np.maximum(fil_g, ov_mandorla.astype(np.float32) * 0.92),
        0.0,
        1.0,
    ).astype(np.float32)
    hgt = np.clip(gold_m * (0.52 + 0.48 * fil_h), 0.0, 1.0).astype(np.float32)
    return gold_m, hgt


@contextmanager
def vizier_pbr_hook():
    """In-memory extension to `gnat.synthesize_godot_native_pbr_atlas` for exact 1K per-pixel couture materials."""
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _custom_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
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
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[..., Any]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                c_alb = np.nan_to_num(res["albedo_lin"].astype(np.float32), nan=0.02, posinf=1.0, neginf=0.0)
                c_rgh = np.nan_to_num(res["roughness"].astype(np.float32), nan=0.55, posinf=0.95, neginf=0.08)
                c_met = np.nan_to_num(res["metallic"].astype(np.float32), nan=0.0, posinf=1.0, neginf=0.0)
                c_hgt = np.nan_to_num(res["height"].astype(np.float32), nan=0.50, posinf=1.0, neginf=0.0)
                c_ao = np.nan_to_num(res["ao"].astype(np.float32), nan=0.92, posinf=1.0, neginf=0.25)
                n_str = float(res.get("normal_strength", 3.4))

                alb[y0:y0 + sh_h] = np.clip(c_alb, 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(c_rgh, 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(c_met, 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * c_ao, 0.24, 1.0)
                c_nrm = gnat._sobel_height_to_normal(c_hgt, strength=n_str)
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.86)))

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

    gnat.synthesize_godot_native_pbr_atlas = _custom_synth
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 3. 2-SIDED COUTURE SHELLS & STRICT ZERO-HEAD-WEIGHT SANITIZER
# ===========================================================================================================

def build_two_sided_couture_shell(
    name: str,
    P_outer: np.ndarray,
    inward_normals: np.ndarray,
    thick: float,
    paint: Any,
    role: Optional[str] = None,
    rigid_joint: Optional[str] = None,
) -> Part:
    """Build a watertight 2-sided couture shell (`closed=True`) with verified outward winding:
      - `u in [0.0, 0.5)` is guaranteed aligned with `-inward_normals` (outer face)
      - `u in [0.5, 1.0)` is guaranteed aligned with `+inward_normals` (inner lining face)."""
    R_cnt, C_open, _ = P_outer.shape
    n_in = inward_normals / np.maximum(np.linalg.norm(inward_normals, axis=-1, keepdims=True), 1e-8)
    rm, cm = min(R_cnt - 2, R_cnt // 2), min(C_open - 2, C_open // 2)
    tri_n = np.cross(P_outer[rm + 1, cm] - P_outer[rm, cm], P_outer[rm, cm + 1] - P_outer[rm, cm])
    if float(np.dot(tri_n, -n_in[rm, cm])) < 0.0:
        P_outer = P_outer[:, ::-1, :].copy()
        n_in = n_in[:, ::-1, :].copy()

    P_inner = np.zeros_like(P_outer)
    P_out_adj = P_outer.copy()
    for i in range(R_cnt):
        t_f = 0.14 if (i == 0 or i == R_cnt - 1) else (0.80 if (i == 1 or i == R_cnt - 2) else 1.0)
        for j in range(C_open):
            c_f = 0.24 if (j == 0 or j == C_open - 1) else (0.82 if (j == 1 or j == C_open - 2) else 1.0)
            eff_t = float(thick) * t_f * c_f
            mid_pt = P_outer[i, j] + n_in[i, j] * (0.5 * float(thick))
            P_out_adj[i, j] = mid_pt - n_in[i, j] * (0.5 * eff_t)
            P_inner[i, j] = mid_pt + n_in[i, j] * (0.5 * eff_t)

    Q = np.concatenate([P_out_adj, P_inner[:, ::-1, :]], axis=1)
    pt = Part(name, Q, True, ["body"] * R_cnt, paint, rigid_joint=rigid_joint, role=role)
    pt._solidified_open_cols = C_open
    pt.no_conform = True
    return pt


def _strip_non_head_bone_weights(glb_path: Path, slot: str) -> None:
    """Guarantee `0.000` `Head` bone weight on every non-`head` GLB (`torso`, `gloves`, `legs`, `feet`, `back`)."""
    if slot == "head":
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    skin = j["skins"][0]
    jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
    if "Head" not in jnames or "Spine2" not in jnames:
        return
    head_idx = jnames.index("Head")
    sp2_idx = jnames.index("Spine2")

    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()

    has_head = (JJ == head_idx) & (WW_raw > 0)
    if not has_head.any():
        return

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
            c0 = sp2_cols[0]
            WW[r_i, c0] += add_sp2 + sum(float(WW[r_i, ck]) for ck in sp2_cols[1:])
            for ck in sp2_cols[1:]:
                WW[r_i, ck] = 0.0
                JJ[r_i, ck] = 0
        else:
            min_c = int(np.argmin(WW[r_i]))
            JJ[r_i, min_c] = sp2_idx
            WW[r_i, min_c] += add_sp2

    bv_blobs = {
        idx_bv: bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
        for idx_bv, bv in enumerate(j["bufferViews"])
    }
    j_acc = j["accessors"][at["JOINTS_0"]]
    j_dtype = np.uint8 if j_acc["componentType"] == 5121 else np.uint16
    bv_blobs[j_acc["bufferView"]] = np.ascontiguousarray(JJ.astype(j_dtype)).tobytes()

    w_sum = np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
    WW_n = np.clip(WW / w_sum, 0.0, 1.0)
    if is_u8:
        W_i = np.clip(np.rint(WW_n * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_col = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_col] = np.clip(W_i[np.arange(len(W_i)), max_col] + diff_w, 0, 255)
        bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(WW_n.astype(np.float32)).tobytes()

    buf_parts = []
    off = 0
    for idx_bv, bv in enumerate(j["bufferViews"]):
        data = bv_blobs[idx_bv]
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        bv["byteOffset"] = off
        bv["byteLength"] = len(data)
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


def _compile_vizier_piece(
    gid: str,
    label: str,
    slot: str,
    parts: List[Part],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    ent = gnat.compile_godot_garment(
        gid,
        label,
        slot,
        parts,
        "xanadu",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
    )
    _strip_non_head_bone_weights(GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


# ===========================================================================================================
# 4. SLOT 1 (`head`): `xnv_{s}_vizier_plumed_turban` — TALL COILED PLUM-CRIMSON TURBAN, GOLD JIQA & PLUME (#1 + #2)
# ===========================================================================================================

def _build_vizier_head(s: str) -> Dict[str, Any]:
    gid = f"xnv_{s}_vizier_plumed_turban"
    a_hd, b_hd, up_hd, bk_hd, _ = head_frame()
    fwd_hd = -bk_hd
    h_span = float(np.linalg.norm(b_hd - a_hd))
    c_sk = a_hd + up_hd * (0.55 * h_span)

    def _skull_r(z_val: float, dx_u: float, dy_u: float) -> float:
        p_ax = np.array([float(c_sk[0]), float(c_sk[1]), z_val], dtype=np.float64)
        d_ray = np.array([dx_u, dy_u, 0.0], dtype=np.float64)
        d_ray /= max(float(np.linalg.norm(d_ray)), 1e-9)
        t_hit = first_hit(p_ax + d_ray * 0.28, -d_ray, maxd=0.26)
        return (0.28 - float(t_hit)) if t_hit is not None else 0.095

    # 1. Tall Coiled Aubergine-Crimson & Obsidian Silk Turban (`Ref #1` bulbous Jafar turban!)
    #CRITICAL: `z_brow_center = a_hd[2] + 0.655 * h_span` (`~1.698 m`, safely above `Human.eyebrow001 = 1.688 m`)
    # so `assemble_garment`'s `hide` mask NEVER hides forehead/eyebrow skin triangles!
    n_rows_t, n_cols_t = 24, 52
    angs_t = np.linspace(0.0, 2.0 * math.pi, n_cols_t, endpoint=False)
    z_brow_center = float(a_hd[2]) + 0.655 * h_span
    z_nape_low = float(a_hd[2]) + 0.12 * h_span
    z_crown_top = float(b_hd[2]) + (0.135 if s == "m" else 0.128)

    Q_turb = np.zeros((n_rows_t, n_cols_t, 3), dtype=np.float64)
    for ri in range(n_rows_t):
        v_t = ri / float(n_rows_t - 1)
        for ci, ang in enumerate(angs_t):
            dx_u, dy_u = math.sin(ang), math.cos(ang)  # `ang=pi -> dy_u=-1` dead-front
            frontness = 0.5 * (1.0 - dy_u)
            v_brow_dip = -0.008 * math.exp(-(((ang - math.pi) / 0.32) ** 2))
            temple_arch = 0.010 * (abs(dx_u) ** 1.3) * (frontness ** 0.8)
            z_rim = z_nape_low + (z_brow_center - z_nape_low) * (frontness ** 0.82) + v_brow_dip + temple_arch
            z_cur = z_crown_top * (1.0 - v_t) + z_rim * v_t
            r_sk = _skull_r(min(z_cur, float(b_hd[2]) - 0.012), dx_u, dy_u)

            if ri == 0:
                r_out = 0.003
                z_cur = z_crown_top + 0.003
            elif ri == n_rows_t - 1:
                r_out = r_sk + 0.0045
                z_cur = z_rim + 0.003
            else:
                # Broad, regal onion-lobe turban (`Ref #1` wider than tall-narrow cylinder!)
                bulb = math.sin(min(1.0, v_t * 1.04) * math.pi) ** 0.68
                lat_swell = 1.0 + 0.24 * (abs(dx_u) ** 1.2) * bulb
                fwd_swell = 1.0 + 0.09 * frontness * bulb
                # Smooth diagonal V-wrapped silk folds converging cleanly at center-brow (`ang=pi`)
                wrap_phase = (v_t * 6.0 + 0.45 * abs(ang - math.pi)) * (2.0 * math.pi)
                coil_rib = 0.0032 * math.cos(wrap_phase) * math.sin(v_t * math.pi)
                base_ease = 0.011 + 0.056 * bulb
                rim_taper = 1.0 - 0.25 * max(0.0, (v_t - 0.86) / 0.14)
                r_out = r_sk * rim_taper + base_ease * lat_swell * fwd_swell + coil_rib

            Q_turb[ri, ci] = [float(c_sk[0]) + dx_u * r_out, float(c_sk[1]) + dy_u * r_out, z_cur]

    Q_turb[1:-1] = _laplacian_smooth_grid(Q_turb, iters=1, closed_cols=True, pin_ends=True)[1:-1]

    p_turb = P(
        "xnv_aubergine_plum", 0.04,
        panels=[PN(0.0, 1.0, "xnv_p_wheel", "xnv_crimson_broc", "xnv_aubergine_plum", 0.16)],
        fabric="cloth.silk.shot",
    )
    turb_pt = Part(f"{gid}_bulb", Q_turb, True, ["body"] * n_rows_t, p_turb, rigid_joint="Head")
    turb_pt.no_conform = True

    pat_wheel = lib.lfs_load_pattern_pbr("xanadu/khalat-wheel-brocade", size=512)

    def _turban_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du_f = np.abs(u - 0.50) * 2.0

        c_plum = _lin("#3f1036")     # Deep royal aubergine-plum (`Ref #1`)
        c_crim = _lin("#590d22")     # Subtle dark crimson-mulberry shot sheen (`Ref #2`)
        c_obs = _lin("#0e0510")      # Deep obsidian fold crevice

        fold_phase = (v * 7.5 + 1.45 * du_f) * (2.0 * math.pi)
        pleat = 0.5 + 0.5 * np.cos(fold_phase)
        fine_silk = 0.5 + 0.5 * np.sin(fold_phase * 5.0 + u * 54.0)

        damask = np.zeros((sh_h, W), dtype=np.float32)
        if pat_wheel is not None:
            pw = gnat._tile_sample_2d(pat_wheel["albedo_lin"], sh_h, W, 4.0, 3.0)
            damask = np.clip(pw.mean(axis=-1) * 1.2, 0.0, 1.0)

        shot_mix = (pleat ** 1.5) * (0.68 + 0.32 * damask)
        alb = (
            c_obs[None, None, :] * (1.0 - pleat[..., None]) * 0.72
            + c_plum[None, None, :] * (0.52 + 0.48 * pleat[..., None]) * 0.70
            + c_crim[None, None, :] * shot_mix[..., None] * 0.42
        )
        rgh = (0.38 + 0.22 * (1.0 - pleat)).astype(np.float32)
        met = (0.03 * shot_mix).astype(np.float32)
        hgt = (0.20 + 0.62 * pleat + 0.08 * fine_silk).astype(np.float32)
        ao = (0.55 + 0.45 * (pleat ** 0.75)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.8}

    turb_pt.custom_pbr_fn = _turban_pbr

    # 2. Ornate 24k Gold Filigree Diamond Sarpech (*Jiqa*) Brooch with Lāitwāl Moonglass-Opal Cabochon (`Ref #1`!)
    front_col = n_cols_t // 2
    p_brooch_c = Q_turb[13, front_col].copy() + fwd_hd * 0.005 + up_hd * 0.010
    lat_x = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    n_jc = 32
    j_angs = np.linspace(0.0, 2.0 * math.pi, n_jc, endpoint=False)
    jiqa_rings = [
        (0.0005, 0.0005, 0.0110, False),
        (0.0090, 0.0115, 0.0098, False),
        (0.0120, 0.0150, 0.0065, False),
        (0.0150, 0.0190, 0.0086, False),
        (0.0230, 0.0380, 0.0054, True),
        (0.0265, 0.0470, 0.0030, True),
        (0.0270, 0.0475, -0.0025, True),
    ]
    Q_jiqa = np.zeros((len(jiqa_rings), n_jc, 3), dtype=np.float64)
    for ri_j, (rx_j, rz_j, out_j, do_star) in enumerate(jiqa_rings):
        for ci_j, an_j in enumerate(j_angs):
            star_m = (1.0 + 0.26 * (abs(math.cos(2.0 * an_j)) ** 1.8) + 0.10 * math.cos(8.0 * an_j)) if do_star else 1.0
            lx = math.cos(an_j) * rx_j * star_m
            lz = math.sin(an_j) * rz_j * star_m
            Q_jiqa[ri_j, ci_j] = p_brooch_c + lat_x * lx + up_hd * lz + fwd_hd * (out_j - (lx * lx) / 0.22)

    p_jiqa = P("xnv_gold_hi", 0.02, panels=[PN(0.02, 0.98, "xnv_p_opal", "xnv_gold_hi", "xnv_opal_moon", 0.20)], fabric="metal.gold")
    jiqa_pt = Part(f"{gid}_jiqa_brooch", Q_jiqa, True, ["body"] * len(jiqa_rings), p_jiqa, rigid_joint="Head")
    jiqa_pt.no_conform = True

    pat_opal = lib.lfs_load_pattern_pbr("xanadu/moonglass-opal", size=256)

    def _jiqa_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        vv = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        uu = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_opal = _lin("#e2f5f2")
        c_opal_fire = _lin("#9ee3db")
        c_gold = _lin("#e2bf68")
        c_ruby = _lin("#b51226")
        c_dark = _lin("#1a0c18")

        in_opal = vv < 0.38
        bezel = (vv >= 0.38) & (vv < 0.54)
        filigree_zone = vv >= 0.54

        opal_tex = gnat._tile_sample_2d(pat_opal["albedo_lin"], sh_h, W, 1.0, 1.0) if pat_opal is not None else np.zeros((sh_h, W, 3), dtype=np.float32)
        fire = 0.5 + 0.5 * np.sin(uu * 24.0 + vv * 18.0)
        opal_col = c_opal[None, None, :] * 0.65 + c_opal_fire[None, None, :] * (0.22 * fire[..., None]) + opal_tex * 0.18

        f_rib = 0.5 + 0.5 * np.cos(uu * (2.0 * math.pi * 16.0))
        pierce = filigree_zone & (f_rib < 0.24) & (vv < 0.90)
        ruby_stud = filigree_zone & (np.abs(vv - 0.70) < 0.08) & (np.abs(np.cos(uu * 2.0 * math.pi * 2.0)) > 0.94)

        alb = np.where(in_opal[..., None], opal_col, c_gold[None, None, :] * (0.82 + 0.22 * f_rib[..., None]))
        alb = np.where(pierce[..., None], c_dark[None, None, :], alb)
        alb = np.where(ruby_stud[..., None], c_ruby[None, None, :], alb)

        rgh = np.where(in_opal | ruby_stud, 0.12, np.where(pierce, 0.70, 0.21)).astype(np.float32)
        met = np.where(in_opal | ruby_stud | pierce, 0.02, 0.95).astype(np.float32)
        hgt = np.where(in_opal, 0.86 - 0.42 * vv, np.where(bezel, 0.88, np.where(pierce, 0.15, 0.72 + 0.20 * f_rib))).astype(np.float32)
        ao = np.where(pierce, 0.45, 0.96).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}

    jiqa_pt.custom_pbr_fn = _jiqa_pbr

    # 3. Drooping Midnight-Indigo & Jet-Black Curved Night-Heron Plume (`Ref #1` graceful Jafar plume!)
    p_pl_root = p_brooch_c + up_hd * 0.032 + fwd_hd * 0.002
    n_pl_r, n_pl_c = 20, 16
    pl_ctrl = np.array([
        p_pl_root + np.array([0.000, -0.002, 0.000]),
        p_pl_root + np.array([-0.012, -0.006, 0.056]),
        p_pl_root + np.array([-0.042, -0.009, 0.112]),
        p_pl_root + np.array([-0.088, -0.010, 0.142]),
        p_pl_root + np.array([-0.132, -0.009, 0.124]),
        p_pl_root + np.array([-0.156, -0.007, 0.072]),
    ], dtype=np.float64)
    cs_pl = CubicSpline(np.linspace(0.0, 1.0, len(pl_ctrl)), pl_ctrl, bc_type="natural")
    t_eval = np.linspace(0.0, 1.0, n_pl_r)
    sp_arr = cs_pl(t_eval)

    P_pl_out = np.zeros((n_pl_r, n_pl_c, 3), dtype=np.float64)
    N_pl_in = np.zeros((n_pl_r, n_pl_c, 3), dtype=np.float64)
    for i in range(n_pl_r):
        tv = t_eval[i]
        tang = sp_arr[min(i + 1, n_pl_r - 1)] - sp_arr[max(i - 1, 0)]
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        n_face = np.array([0.0, -1.0, 0.10], dtype=np.float64)
        n_face -= tang * float(np.dot(n_face, tang))
        n_face /= max(float(np.linalg.norm(n_face)), 1e-9)
        lat_v = np.cross(tang, n_face)
        lat_v /= max(float(np.linalg.norm(lat_v)), 1e-9)

        w_vane = 0.0035 + 0.032 * (math.sin(min(1.0, tv * 1.03) * math.pi) ** 0.65) * (1.0 - 0.22 * tv)
        if i == n_pl_r - 1:
            w_vane = 0.0020
        for j in range(n_pl_c):
            u_c = (j / float(n_pl_c - 1)) * 2.0 - 1.0
            P_pl_out[i, j] = sp_arr[i] + lat_v * (u_c * w_vane) - n_face * (0.004 * (1.0 - u_c * u_c))
            N_pl_in[i, j] = -n_face

    p_plume = P(
        "xnv_plume_night", 0.04,
        panels=[PN(0.02, 0.98, "xnv_p_wheel", "xnv_aubergine_plum", "xnv_plume_night", 0.15)],
        fabric="plumage.contour.corvid",
    )
    plume_pt = build_two_sided_couture_shell(f"{gid}_night_plume", P_pl_out, N_pl_in, thick=0.0030, paint=p_plume, rigid_joint="Head")

    def _plume_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        vv = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        uu = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        lu = np.where(uu < 0.5, uu * 4.0 - 1.0, (1.0 - uu) * 4.0 - 1.0)
        quill = np.abs(lu) < 0.055

        c_jet = _lin("#090b14")
        c_indigo = _lin("#171d3a")
        c_plum_sheen = _lin("#2d1338")
        c_gold_q = _lin("#cfa958")

        barb = 0.5 + 0.5 * np.cos((vv * 58.0 - np.abs(lu) * 20.0) * (2.0 * math.pi))
        sheen = (1.0 - np.abs(lu)) * (0.4 + 0.6 * barb)
        alb = c_jet[None, None, :] * 0.58 + c_indigo[None, None, :] * (0.42 * barb[..., None]) + c_plum_sheen[None, None, :] * (0.24 * (sheen[..., None] ** 1.6))
        g_stem = quill & (vv < 0.26)
        alb = np.where(g_stem[..., None], c_gold_q[None, None, :], np.where(quill[..., None], c_jet[None, None, :] * 1.3, alb))
        rgh = np.where(g_stem, 0.24, 0.38 + 0.18 * (1.0 - barb)).astype(np.float32)
        met = np.where(g_stem, 0.88, 0.06 * sheen).astype(np.float32)
        hgt = np.where(quill, 0.84, 0.28 + 0.48 * barb).astype(np.float32)
        ao = (0.72 + 0.28 * barb).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}

    plume_pt.custom_pbr_fn = _plume_pbr

    return _compile_vizier_piece(
        gid=gid,
        label="Grand Vizier's Sinister Crimson-Plum Turban, Ruby Jiqa & Night-Plume",
        slot="head",
        parts=[turb_pt, jiqa_pt, plume_pt],
        covers_hair=True,
        covers_face=False,
    )


# ===========================================================================================================
# 5. SLOT 2 (`torso`): `xnv_{s}_vizier_chancery_kaftan` — SMOOTH COUTURE CHANCERY ROBES (#1 + #2 + LORE §6.13)
# ===========================================================================================================

def _build_vizier_torso(s: str) -> Dict[str, Any]:
    gid = f"xnv_{s}_vizier_chancery_kaftan"
    pat_wheel = lib.lfs_load_pattern_pbr("xanadu/khalat-wheel-brocade", size=512)
    pat_gilt = lib.lfs_load_pattern_pbr("xanadu/mughal-gilt-ceiling", size=512)
    pat_spoke = lib.lfs_load_pattern_pbr("xanadu/prismarchy-eight-spoke", size=512)

    # --- A. Fitted Jet-Black Cut-Velvet Bodice with Fine Pale-Gold Filigree (`z <= core.TOP - 0.004`, 0 Head weight!) ---
    # Covers 100% of clavicles & neck base cleanly (`0` bare collarbone gaps!)
    p_trunk = P(
        "xnv_velvet_jet", 0.04,
        panels=[PN(0.04, 0.96, "xnv_p_gilt", "xnv_gold_ant", "xnv_velvet_jet", 0.18)],
        fabric="cloth.velvet.cut",
    )
    inner_trunk = torso_tube(
        f"{gid}_plastron_trunk",
        core.TOP - 0.004,
        core.WAIST - 0.045,
        0.028,
        p_trunk,
        n=60,
        rows=20,
    )
    # Extra +12 mm clavicle ridge clearance on upper-front chest so lean negative-weight morphs never poke skin!
    for ri_t in range(inner_trunk.P.shape[0]):
        pz_t = float(inner_trunk.P[ri_t, :, 2].mean())
        if pz_t >= core.SHOULDER - 0.045:
            w_cl = min(1.0, (pz_t - (core.SHOULDER - 0.045)) / 0.055)
            for ci_t in range(inner_trunk.P.shape[1]):
                if float(inner_trunk.P[ri_t, ci_t, 1]) < 0.0 and abs(float(inner_trunk.P[ri_t, ci_t, 0])) <= 0.145:
                    inner_trunk.P[ri_t, ci_t, 1] -= 0.012 * w_cl
                    inner_trunk.P[ri_t, ci_t, 2] += 0.008 * w_cl

    p_inner_slv = P("xnv_obsidian_silk", 0.03, fabric="cloth.silk")
    inner_sleeves = lib.tapered_sleeves(f"{gid}_inner", p_inner_slv, end="wrist", ease=0.014, ease_end=0.0074)
    lib.pre_expand_trunk_for_sleeves(inner_trunk, inner_sleeves)
    trunk_surf = lib.dense_surface_pts([inner_trunk])
    trunk_tree = cKDTree(trunk_surf)

    def _plastron_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du_f = np.abs(u - 0.50) * 2.0  # 0 at dead-front sternum (`-Y`), 1 at back (`+Y`)

        c_vel = _lin("#060509")       # Deep light-absorbing jet-black cut velvet (`Ref #2`!)
        c_gld = _lin("#d6b15c")       # Warm 24k antique gold couched bullion (`Ref #2`!)
        c_gld_hi = _lin("#f0d384")

        alb = np.broadcast_to(c_vel, (sh_h, W, 3)).copy()
        rgh = np.full((sh_h, W), 0.86, dtype=np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.full((sh_h, W), 0.28, dtype=np.float32)
        ao = np.full((sh_h, W), 0.94, dtype=np.float32)

        # Ref #2 Bodice Architecture:
        #   - Narrow jet-black velvet mandarin V-throat placket (`v_throat_w`: 0.036 at neck -> 0.008 center seam by v=0.18)
        #   - Two ornate rectangular antique-gold arabesque chest panels DEAD-CENTER (`du_f in [v_throat_w+0.010 .. 0.168]`)
        #   - Pure matte jet-black velvet flanks/ribs (`du_f > 0.172`) so gold NEVER wraps messily around the side waist!
        v_throat_w = np.maximum(0.008, 0.036 * np.maximum(0.0, 1.0 - v / 0.18))
        in_throat = du_f < v_throat_w
        inner_frame = (~in_throat) & ((np.abs(du_f - (v_throat_w + 0.008)) < 0.0045) | (np.abs(du_f - 0.168) < 0.0045)) & (v < 0.88)
        bottom_rail = (~in_throat) & (du_f <= 0.170) & ((np.abs(v - 0.875) < 0.010) | (np.abs(v - 0.025) < 0.008))
        in_panel = (~in_throat) & (du_f >= v_throat_w + 0.013) & (du_f < 0.164) & (v >= 0.032) & (v < 0.868)

        fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=9.0, nv=6.0, mirror_u=True, thinness=0.076, pat_gilt=pat_gilt)
        emb = np.where(inner_frame | bottom_rail, 0.94, np.where(in_panel, np.clip(fil_m * 1.05, 0.0, 0.94), 0.0)).astype(np.float32)

        g_col = c_gld[None, None, :] * (0.80 + 0.22 * fil_h[..., None]) + c_gld_hi[None, None, :] * (0.14 * emb[..., None])
        alb = alb * (1.0 - emb[..., None]) + g_col * emb[..., None]
        rgh = rgh * (1.0 - emb) + 0.24 * emb
        met = emb * 0.93
        hgt = np.clip(hgt + 0.52 * emb * (0.45 + 0.55 * fil_h), 0.0, 1.0)
        ao = np.where(du_f < 0.010, 0.52, ao)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.5}

    inner_trunk.custom_pbr_fn = _plastron_pbr

    # --- B. Clean Double-Layered Crimson-Damask & Black-Velvet V-Shawl Lapel (`Ref #2`) + Sharp Vampyric Shoulder-Wings (`Ref #1`) ---
    # 1) Distortion-free radial `proud_collar_shawl` sculpted into a tailored V-lapel framing the gold-filigree black bodice!
    p_shawl = P(
        "xnv_crimson_broc", 0.04,
        panels=[PN(0.02, 0.98, "xnv_p_wheel", "xnv_gold_ant", "xnv_crimson_broc", 0.22)],
        fabric="cloth.brocade.damask",
    )
    shawl_pt = lib.proud_collar_shawl(
        f"{gid}_crimson_v_lapel",
        width=0.118,
        paint=p_shawl,
        host_parts=[inner_trunk],
        drop=0.100,
        clearance=0.0125,
    )
    # Elongate front V-point (`ang ~ pi`) smoothly down toward the high waist sash (`Ref #2` deep V-lapels!)
    # while pinching a crisp V-opening across the center sternum (`|ang - pi| < 0.24`) so the black-and-gold chest plastron shines!
    R_sh, C_sh = shawl_pt.P.shape[:2]
    sh_angs = np.linspace(0.0, 2.0 * math.pi, C_sh, endpoint=False)
    for r_i in range(R_sh):
        u_r = r_i / float(max(R_sh - 1, 1))  # 0 = inner neck ring, 1 = outer lapel edge
        for c_i, an_s in enumerate(sh_angs):
            du_front = abs(an_s - math.pi) / math.pi  # 0 at dead-front sternum, 1 at dead-back
            if du_front < 0.36:
                front_w = 1.0 - (du_front / 0.36)
                # Pull front plastron & V-lapel smoothly down to `WAIST + 0.046` (`Ref #2`!) with even column spacing!
                z_pull = -0.148 * (u_r ** 1.12) * (front_w ** 1.30)
                pz_new = max(core.WAIST + 0.046, float(shawl_pt.P[r_i, c_i, 2]) + z_pull)
                px_cur = float(shawl_pt.P[r_i, c_i, 0])
                near_f = trunk_surf[(np.abs(trunk_surf[:, 0] - px_cur) <= 0.026) & (np.abs(trunk_surf[:, 2] - pz_new) <= 0.026) & (trunk_surf[:, 1] < 0.0)]
                c_sp_s = spine_at(min(pz_new, core.TOP - 0.006))
                y_tr_f = float(np.percentile(near_f[:, 1], 12)) if len(near_f) else (float(c_sp_s[1]) - 0.128)
                # Recessed slightly (`-9 mm`) in center plastron (`du_front < 0.095`) and proud (`-14 mm`) on outer lapels!
                lapel_step = 0.009 if du_front < 0.092 else 0.014
                shawl_pt.P[r_i, c_i] = [px_cur, min(float(shawl_pt.P[r_i, c_i, 1]), y_tr_f - lapel_step - 0.002 * (1.0 - u_r)), pz_new]

    shawl_pt.P = _laplacian_smooth_grid(shawl_pt.P, iters=2, closed_cols=True, pin_ends=True)

    def _shawl_lapel_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]   # 0 = inner neck ring, 1 = lower/outer lapel rim
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]      # 0.50 = dead-front sternum!
        du_f = np.abs(u - 0.50) * 2.0

        c_vel = _lin("#060509")
        c_gold = _lin("#d6b15c")
        c_gold_hi = _lin("#f0d384")

        dam_alb, dam_rgh, dam_hgt = _crimson_damask_weave(sh_h, W, pat_wheel, pat_gilt, rep_u=4.5, rep_v=2.0)
        fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=11.0, nv=2.8, mirror_u=True, thinness=0.072, pat_gilt=pat_gilt)
        pl_m, pl_h = _fine_filigree_arabesque(u, v, nu=14.0, nv=3.6, mirror_u=True, thinness=0.078, pat_gilt=pat_gilt)

        # Ref #2 Upper-Chest Tailoring:
        #   - `in_center_plastron` (`du_f < 0.092`): Jet-Black Cut Velvet DENSELY embroidered in 24k Gold Arabesques
        #     with a crisp center placket seam (`du_f < 0.007` + V-throat notch at `v < 0.18`)!
        #   - `in_crimson` (`du_f >= 0.092, v < 0.62`): Vivid Oxblood-Crimson Jacquard Brocade inner V-lapel (`Ref #2`)!
        #   - `outer_velvet` (`du_f >= 0.092, v >= 0.62`): Jet-Black Cut Velvet outer lapel (`Ref #2`)!
        v_notch = np.maximum(0.007, 0.026 * np.maximum(0.0, 1.0 - v / 0.18))
        in_placket = du_f < v_notch
        in_plastron = (~in_placket) & (du_f < 0.088)
        v_lapel_border = (np.abs(du_f - 0.090) < 0.0045) | ((~in_placket) & (np.abs(du_f - (v_notch + 0.005)) < 0.0035))
        in_crimson = (du_f >= 0.093) & (v < 0.62)
        seam_gold = v_lapel_border | ((du_f >= 0.093) & ((np.abs(v - 0.62) < 0.020) | (v < 0.036) | (v > 0.955)))

        rich_crimson = np.clip(dam_alb * np.array([1.35, 0.85, 0.90], dtype=np.float32)[None, None, :], 0.0, 1.0)
        alb = np.where(in_crimson[..., None], rich_crimson, c_vel[None, None, :])
        gold_emb = np.where(
            seam_gold,
            0.93,
            np.where(
                in_plastron,
                np.clip(pl_m * 1.05, 0.0, 0.92),
                np.where(in_crimson, (fil_m > 0.52).astype(np.float32) * fil_m * 0.50, 0.0),
            ),
        ).astype(np.float32)
        h_src = np.where(in_plastron, pl_h, fil_h)

        g_col = c_gold[None, None, :] * (0.82 + 0.22 * h_src[..., None]) + c_gold_hi[None, None, :] * 0.12
        alb = alb * (1.0 - gold_emb[..., None]) + g_col * gold_emb[..., None]
        rgh = np.where(gold_emb > 0.35, 0.24, np.where(in_crimson, dam_rgh, 0.86)).astype(np.float32)
        met = (gold_emb * 0.93).astype(np.float32)
        hgt = np.where(in_crimson, dam_hgt, 0.28) + 0.48 * gold_emb * (0.5 + 0.5 * h_src)
        ao = np.where(in_placket, 0.52, np.where(np.abs(du_f - 0.092) < 0.006, 0.62, 0.95)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": np.clip(hgt, 0.0, 1.0).astype(np.float32), "ao": ao, "normal_strength": 3.5}

    shawl_pt.custom_pbr_fn = _shawl_lapel_pbr

    # 2) Crisp Sculpted Jet-Black Velvet & Gold-Trimmed Sharp Vampyric Shoulder-Wing Epaulettes (`Ref #1` + `Ref #2`!)
    # Built as closed, smooth sculpted deltoid-wing caps (`role="pauldron"`) extending from clavicle out to sharp upturned lateral points!
    wing_epaulettes: List[Part] = []
    p_wing = P(
        "xnv_velvet_jet", 0.03,
        panels=[PN(0.02, 0.98, "xnv_p_gilt", "xnv_gold_ant", "xnv_velvet_jet", 0.18)],
        fabric="cloth.velvet.cut",
    )
    for side_name in (L, R):
        sgn_x = 1.0 if side_name == L else -1.0
        a_j, e_j = J(side_name + "Arm"), J(side_name + "ForeArm")
        # Axis sweeps laterally from medial clavicle (`|x| = 0.095`) across shoulder crown out past deltoid (`|x| = |a_j[0]| + 0.105`)
        # with an iconic +32 mm upturned Chancery point at the outer tip (`Ref #1`!)
        n_wr, n_wc = 11, 28
        w_angs = np.linspace(0.0, 2.0 * math.pi, n_wc, endpoint=False)
        Q_wg = np.zeros((n_wr, n_wc, 3), dtype=np.float64)
        for ri_w in range(n_wr):
            tw = ri_w / float(n_wr - 1)  # 0 = medial shoulder root, 1 = sharp upturned lateral wing point!
            cx = sgn_x * (0.096 + (abs(float(a_j[0])) + 0.128 - 0.096) * tw)
            cy = float(a_j[1]) * (1.0 - 0.15 * tw)
            # Bold dramatic upturned Chancery wing silhouette (`Ref #1`!)
            cz = (core.SHOULDER + 0.032) - 0.008 * math.sin(tw * math.pi * 0.5) + 0.042 * (tw ** 1.85)

            taper_tip = (1.0 - tw) ** 0.68
            ry_w = max(0.004, 0.118 * taper_tip)
            rz_w = max(0.0025, 0.016 * (1.0 - 0.75 * tw))
            for ci_w, an_w in enumerate(w_angs):
                # Downward-curving front/back skirt flaps at medial/mid deltoid (`cos(an_w)`), flattening into crisp blade at tip!
                arch_drop = -0.026 * (math.sin(an_w) ** 2) * taper_tip
                py = cy + math.sin(an_w) * ry_w
                pz = cz + math.cos(an_w) * rz_w + arch_drop
                Q_wg[ri_w, ci_w] = [cx, py, pz]

        wg_pt = Part(f"{gid}_shoulder_wing_{side_name[0]}", Q_wg, True, ["body"] * n_wr, p_wing, role="pauldron", side=side_name[0])
        wg_pt.no_conform = True

        def _wing_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]   # 0 = medial root, 1 = sharp wing tip!
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            c_vel = _lin("#07060a")
            c_crim = _lin("#590b16")
            c_gold = _lin("#cbb06d")

            fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=4.0, nv=2.5, mirror_u=True, thinness=0.072, pat_gilt=pat_gilt)
            # Subtle dark-crimson underside glimpse (`cos(an_w) < -0.3` -> `u in [0.32..0.68]`) + jet-black velvet upper wing!
            is_under_w = (u > 0.34) & (u < 0.66)
            alb = np.where(is_under_w[..., None], c_crim[None, None, :] * 0.65, c_vel[None, None, :])

            # Crisp gold edge piping along front & back wing arrises (`u ~ 0.25` & `0.75`), medial collar seam (`v < 0.06`),
            # tip point (`v > 0.90`), AND Ref #1's baroque gold scroll flourish on the upper wing face!
            edge_gold = (np.abs(u - 0.25) < 0.022) | (np.abs(u - 0.75) < 0.022) | (v < 0.055) | (v > 0.91)
            top_scroll = (~is_under_w) & (v > 0.12) & (v < 0.78) & (fil_m > 0.36)
            emb = np.maximum(edge_gold.astype(np.float32) * 0.92, np.where(top_scroll, fil_m * 0.86, 0.0))

            alb = alb * (1.0 - emb[..., None]) + (c_gold[None, None, :] * (0.82 + 0.20 * fil_h[..., None])) * emb[..., None]
            rgh = np.where(emb > 0.35, 0.24, np.where(is_under_w, 0.42, 0.84)).astype(np.float32)
            met = (emb * 0.92).astype(np.float32)
            hgt = np.clip(0.30 + 0.48 * emb, 0.0, 1.0).astype(np.float32)
            ao = np.where(is_under_w, 0.65, 0.96).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}

        wg_pt.custom_pbr_fn = _wing_pbr
        wing_epaulettes.append(wg_pt)

    # --- C. Sinister High Flared Royal-Plum/Crimson-Lined Obsidian Standing Collar (`Ref #1`!) ---
    n_col_r, n_col_c = 14, 38
    col_thetas = np.linspace(-0.72 * math.pi, 0.72 * math.pi, n_col_c)
    z_col_base = core.TOP - 0.016
    c_neck_sp = spine_at(core.TOP - 0.012)

    P_col_out = np.zeros((n_col_r, n_col_c, 3), dtype=np.float64)
    N_col_in = np.zeros((n_col_r, n_col_c, 3), dtype=np.float64)
    for ri in range(n_col_r):
        tv = ri / float(n_col_r - 1)  # 0 = high flared sinister rim, 1 = seated base
        up_t = 1.0 - tv
        for ci, th in enumerate(col_thetas):
            u_abs = abs(th) / (0.72 * math.pi)
            rx_base = 0.094 + 0.012 * math.sin(u_abs * math.pi)
            ry_base = 0.086 if math.cos(th) >= 0 else 0.100

            tip_point = u_abs ** 1.55
            # full height behind the head, falling to ~5 cm at the open front edges: at 16 cm there the front tips stood
            # beside the jaw and through the beard (the owner's review of 2026-12-14, "front of collar too tall")
            s_fr = min(1.0, max(0.0, (u_abs - 0.45) / 0.55))
            s_fr = s_fr * s_fr * (3.0 - 2.0 * s_fr)
            z_rise = (0.128 - 0.012 * ((1.0 - u_abs) ** 2)) * (1.0 - 0.62 * s_fr) * (up_t ** 0.90)
            lat_flare = (0.048 + 0.076 * tip_point) * (up_t ** 1.15)
            bk_flare = 0.042 * (up_t ** 1.15) * max(0.0, math.cos(th * 0.65))

            dx = math.sin(th) * (rx_base + lat_flare)
            dy = math.cos(th) * ry_base + bk_flare - 0.018 * tip_point * up_t
            pz = z_col_base + z_rise - 0.016 * (u_abs ** 2.2) * tv
            P_col_out[ri, ci] = [float(c_neck_sp[0]) + dx, float(c_neck_sp[1]) + dy, pz]
            n_rad = np.array([-math.sin(th), -math.cos(th), 0.28 * up_t], dtype=np.float64)
            N_col_in[ri, ci] = n_rad / max(float(np.linalg.norm(n_rad)), 1e-8)

    P_col_out = _laplacian_smooth_grid(P_col_out, iters=2, closed_cols=False, pin_ends=True)
    p_collar = P(
        "xnv_velvet_jet", 0.03,
        panels=[PN(0.02, 0.98, "xnv_p_gilt", "xnv_gold_ant", "xnv_velvet_jet", 0.18)],
        fabric="cloth.velvet.cut",
    )
    collar_pt = build_two_sided_couture_shell(f"{gid}_high_collar", P_col_out, N_col_in, thick=0.0052, paint=p_collar, role="band")

    def _collar_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # Verified: `u >= 0.50` (`+N_col_in` inward toward neck) is the dramatic INNER lining framing his gaunt face & beard!
        is_inner = u >= 0.50
        lu = np.where(is_inner, (1.0 - u) * 2.0, u * 2.0)

        c_vel = _lin("#07060a")
        c_plum_crim = _lin("#520e38")   # Ref #1 rich royal aubergine-crimson inner lining!
        c_crim_glow = _lin("#781128")
        c_gold = _lin("#c9a048")        # Warm 24k burnished gold border (never pale silver-white on grazing rim!)

        rib = 0.5 + 0.5 * np.cos(lu * 32.0 * math.pi)
        in_col = c_plum_crim[None, None, :] * (0.78 + 0.22 * rib[..., None]) + c_crim_glow[None, None, :] * (0.26 * (1.0 - v[..., None]))
        out_col = c_vel[None, None, :] * (0.90 + 0.10 * rib[..., None])

        rim_gold = (v < 0.036) | ((lu > 0.016) & (lu < 0.036)) | ((lu > 0.964) & (lu < 0.984))
        fil_m, fil_h = _fine_filigree_arabesque(lu, v, nu=4.0, nv=2.0, mirror_u=True, thinness=0.065)
        tip_scroll = (np.minimum(lu, 1.0 - lu) < 0.20) & (np.minimum(lu, 1.0 - lu) > 0.038) & (v < 0.46)
        emb = np.maximum(rim_gold.astype(np.float32) * 0.88, np.where(tip_scroll, fil_m * 0.78, 0.0))

        alb = np.where(is_inner[..., None], in_col, out_col)
        alb = alb * (1.0 - emb[..., None]) + (c_gold[None, None, :] * (0.82 + 0.18 * fil_h[..., None])) * emb[..., None]
        rgh = np.where(emb > 0.35, 0.30, np.where(is_inner, 0.42, 0.86)).astype(np.float32)
        met = (emb * 0.88).astype(np.float32)
        hgt = np.clip(0.30 + 0.10 * rib + 0.46 * emb, 0.0, 1.0).astype(np.float32)
        ao = np.clip(0.72 + 0.28 * (1.0 - v), 0.68, 1.0).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}

    collar_pt.custom_pbr_fn = _collar_pbr

    # --- D. Wide Draped Deep-Crimson Damask Bell Over-Sleeves (`Ref #2` + `Ref #1`) ---
    bell_sleeves: List[Part] = []
    p_bell = P(
        "xnv_crimson_broc", 0.04,
        panels=[PN(0.02, 0.98, "xnv_p_wheel", "xnv_gold_ant", "xnv_crimson_broc", 0.22)],
        fabric="cloth.brocade.damask",
    )
    for side_name in (L, R):
        a_j, e_j, h_j = J(side_name + "Arm"), J(side_name + "ForeArm"), J(side_name + "Hand")
        n_sr, n_sc = 14, 30
        s_angs = np.linspace(0.0, 2.0 * math.pi, n_sc, endpoint=False)
        Q_bs = np.zeros((n_sr, n_sc, 3), dtype=np.float64)

        p_start = a_j + (e_j - a_j) * 0.14
        p_end = e_j + (h_j - e_j) * 0.56
        ax_arm = p_end - p_start
        ax_arm /= max(float(np.linalg.norm(ax_arm)), 1e-9)
        up_w = np.array([0.0, 0.0, 1.0], dtype=np.float64)
        e_fwd = np.cross(up_w, ax_arm)
        e_fwd /= max(float(np.linalg.norm(e_fwd)), 1e-9)
        e_down = np.cross(ax_arm, e_fwd)
        if e_down[2] > 0:
            e_down = -e_down
        if float(np.dot(np.cross(ax_arm, e_fwd), e_down)) < 0.0:
            e_fwd = -e_fwd

        cuff_stations = [
            (0.00, 0.066, 0.000),
            (0.14, 0.070, 0.004),
            (0.28, 0.076, 0.012),
            (0.42, 0.084, 0.026),
            (0.56, 0.094, 0.048),
            (0.68, 0.104, 0.074),
            (0.78, 0.114, 0.102),
            (0.86, 0.122, 0.128),
            (0.94, 0.128, 0.148),
            (1.00, 0.132, 0.160),
            (0.99, 0.124, 0.150),
            (0.91, 0.104, 0.115),
            (0.82, 0.084, 0.075),
            (0.75, 0.062, 0.036),
        ]
        for ri, (s_pos, r_b, drop_z) in enumerate(cuff_stations):
            cp = (p_start + (e_j - p_start) * (s_pos / 0.52)) if s_pos <= 0.52 else (e_j + (p_end - e_j) * ((s_pos - 0.52) / 0.48))
            for ci, ang in enumerate(s_angs):
                down_w = max(0.0, math.cos(ang))
                flute = 1.0 + 0.065 * math.cos(6.0 * ang) * (s_pos ** 1.3)
                rad_vec = (e_down * (math.cos(ang) * r_b + drop_z * (down_w ** 1.25))
                           + e_fwd * (math.sin(ang) * r_b * 0.90)) * flute
                Q_bs[ri, ci] = cp + rad_vec

        bs_pt = Part(f"{gid}_bell_sleeve_{side_name[0]}", Q_bs, True, ["body"] * n_sr, p_bell, role="sleeve", side=side_name[0])
        bs_pt.is_arm = True
        bs_pt.no_conform = True

        def _bell_sleeve_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]

            dam_alb, dam_rgh, dam_hgt = _crimson_damask_weave(sh_h, W, pat_wheel, pat_gilt, rep_u=3.5, rep_v=2.5)
            c_vel_blk = _lin("#07060a")
            c_obs_silk = _lin("#110e15")
            c_gold = _lin("#cbb06d")
            c_gold_ant = _lin("#9c7c38")

            velvet_band = (v >= 0.55) & (v < 0.62)
            gold_band = (v >= 0.62) & (v < 0.69)
            silk_folds = v >= 0.69

            pleat_s = 0.5 + 0.5 * np.cos(u * (2.0 * math.pi * 24.0) + 2.0 * np.sin(v * 9.0))
            fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=6.0, nv=3.0, mirror_u=False, thinness=0.068)

            fold_alb = c_obs_silk[None, None, :] * (0.72 + 0.34 * pleat_s[..., None]) + c_gold_ant[None, None, :] * (0.34 * (fil_m * pleat_s)[..., None])
            alb = dam_alb.copy()
            alb = np.where(silk_folds[..., None], fold_alb, alb)
            alb = np.where(velvet_band[..., None], c_vel_blk[None, None, :], alb)

            cuff_vine = (v >= 0.42) & (v < 0.55) & (fil_m > 0.35)
            g_ribbon = gold_band * (0.78 + 0.22 * np.cos(v * 150.0))
            gold_tot = np.maximum(g_ribbon.astype(np.float32), np.where(cuff_vine, fil_m * 0.85, np.where(silk_folds, fil_m * 0.28, 0.0)))

            alb = alb * (1.0 - gold_tot[..., None]) + (c_gold[None, None, :] * (0.80 + 0.22 * fil_h[..., None])) * gold_tot[..., None]
            rgh = np.where(gold_tot > 0.45, 0.24, np.where(velvet_band, 0.84, np.where(silk_folds, 0.32, dam_rgh))).astype(np.float32)
            met = np.where(gold_tot > 0.45, 0.92, np.where(silk_folds, 0.18 * fil_m, 0.04)).astype(np.float32)
            hgt = np.where(velvet_band, 0.62, np.where(silk_folds, 0.25 + 0.55 * pleat_s, dam_hgt)) + 0.35 * gold_tot
            ao = np.where(silk_folds, 0.62 + 0.38 * pleat_s, 0.94).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": np.clip(hgt, 0.0, 1.0).astype(np.float32), "ao": ao, "normal_strength": 3.5}

        bs_pt.custom_pbr_fn = _bell_sleeve_pbr
        bell_sleeves.append(bs_pt)

    # --- E. Unified Court Skirt (`n=96`) with Dead-Straight Jet-Black Velvet & Fine Gold-Spearpoint Central Stole (`Ref #2` + `#1`!) ---
    z_skirt_top = core.WAIST + 0.015
    z_skirt_hem = 0.088
    p_skirt = P(
        "xnv_crimson_broc", 0.04,
        panels=[PN(0.0, 1.0, "xnv_p_wheel", "xnv_gold_ant", "xnv_crimson_broc", 0.22)],
        fabric="cloth.brocade.damask",
    )
    skirt_pt = torso_tube(
        f"{gid}_court_skirt",
        z_skirt_top,
        z_skirt_hem,
        0.023,
        p_skirt,
        n=96,
        rows=26,
        hang_from=core.WAIST - 0.010,
        flare=0.21 if s == "m" else 0.22,
        group_below=core.CROTCH + 0.02,
        hull_from=core.WAIST + 0.01,
    )
    R_sk, C_sk = skirt_pt.P.shape[:2]
    sk_angs = np.linspace(0.0, 2.0 * math.pi, C_sk, endpoint=False)
    r_cloth_start = 4
    for ri in range(R_sk):
        tv = ri / float(R_sk - 1)
        pz = float(skirt_pt.P[ri, :, 2].mean())
        if pz >= core.CROTCH + 0.01:
            r_cloth_start = ri + 1
        c2 = spine_at(min(max(pz, core.CROTCH), core.TOP))[:2]
        for ci, ang in enumerate(sk_angs):
            du_f = abs(ang - math.pi) / math.pi  # 0 at dead-front, 1 at dead-back
            dx = float(skirt_pt.P[ri, ci, 0] - c2[0])
            dy = float(skirt_pt.P[ri, ci, 1] - c2[1])
            rr = math.hypot(dx, dy)
            if rr > 1e-6 and tv > 0.06:
                if du_f <= 0.088:
                    # Flat, dead-straight architectural stole front (`Ref #2`!) — zero wavy distortion!
                    delta_r = 0.012 * min(1.0, tv * 3.0)
                elif du_f < 0.155:
                    delta_r = -0.006 * tv
                else:
                    # Keep rear half (`du_f > 0.42`, beneath the `over="torso"` Shadow Cloak!) trim (`-0.085 * tv`)
                    back_tuck = -0.085 * (tv ** 0.92) * (max(0.0, (du_f - 0.42) / 0.58) ** 1.05)
                    soft_drape = 0.006 * math.cos(10.0 * ang) * (tv ** 1.3) * (1.0 - max(0.0, (du_f - 0.45) / 0.55))
                    delta_r = soft_drape + back_tuck
                r_new = max(0.082, rr + delta_r)
                skirt_pt.P[ri, ci, 0] = c2[0] + (dx / rr) * r_new
                skirt_pt.P[ri, ci, 1] = c2[1] + (dy / rr) * r_new

    # `layer=0` on `torso` (`rank 3 + 0 = 3`) so `shadow_cloak` (`over="torso", layer=2 -> rank 3 + 2 = 5`) ALWAYS stays +4.2 cm outside!
    skirt_pt.cloth = {"start": min(r_cloth_start, R_sk - 4), "stiff": 0.86, "layer": 0}

    def _skirt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du_f = np.abs(u - 0.50) * 2.0

        dam_alb, dam_rgh, dam_hgt = _crimson_damask_weave(sh_h, W, pat_wheel, pat_gilt, rep_u=4.5, rep_v=4.0)
        c_vel_blk = _lin("#050408")
        c_plum_in = _lin("#24071f")
        c_obs_pleat = _lin("#09070e")
        c_gold = _lin("#d8b25a")
        c_gold_hi = _lin("#f2d588")
        c_gold_ant = _lin("#9a7a36")

        in_stole = du_f <= 0.088
        in_under_skirt = (du_f > 0.088) & (du_f < 0.152)
        in_coat_edge = (du_f >= 0.152) & (du_f < 0.184)
        hem_trim = (v > 0.955) & (du_f >= 0.152)

        stole_u = np.clip((u - (0.50 - 0.044)) / 0.088, 0.0, 1.0)
        sp_m, sp_h = _spearpoint_stole_motif(stole_u, v, pat_gilt=pat_gilt)

        pleat_u = 0.5 + 0.5 * np.cos(u * (2.0 * math.pi * 44.0))
        fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=9.0, nv=5.5, mirror_u=True, thinness=0.065)
        under_alb = (
            c_obs_pleat[None, None, :] * (0.78 + 0.22 * pleat_u[..., None]) * 0.65
            + c_plum_in[None, None, :] * (0.34 * (1.0 - pleat_u[..., None]))
            + c_gold_ant[None, None, :] * (0.42 * (fil_m * (v < 0.46))[..., None])
        )

        alb = np.where(in_under_skirt[..., None], under_alb, dam_alb)
        alb = np.where((in_stole | in_coat_edge | hem_trim)[..., None], c_vel_blk[None, None, :], alb)

        # Crisp thin straight gold coat pinstripes + Ref #1 delicate baroque gold clasps at mid-skirt & hem!
        gold_lines = (np.abs(du_f - 0.154) < 0.0032) | (np.abs(du_f - 0.182) < 0.0032) | ((v > 0.962) & (du_f >= 0.152) & (v < 0.974))
        clasp_zone = (du_f >= 0.156) & (du_f < 0.238) & (((v > 0.40) & (v < 0.52)) | ((v > 0.82) & (v < 0.955)))
        clasp_gold = clasp_zone & (fil_m > 0.32)

        stole_gold = np.where(in_stole, np.maximum(np.clip(sp_m * 1.12, 0.0, 1.0), (v > 0.985).astype(np.float32) * 0.88), 0.0)
        coat_gold = np.maximum(gold_lines.astype(np.float32) * 0.92, np.where(clasp_gold, fil_m * 0.90, 0.0))
        gold_tot = np.maximum(stole_gold, coat_gold).astype(np.float32)
        gold_h = np.where(in_stole, sp_h, fil_h)

        g_col = c_gold[None, None, :] * (0.82 + 0.22 * gold_h[..., None]) + c_gold_hi[None, None, :] * (0.14 * gold_tot[..., None])
        alb = alb * (1.0 - gold_tot[..., None]) + g_col * gold_tot[..., None]

        rgh = np.where(gold_tot > 0.35, 0.24, np.where(in_stole | in_coat_edge | hem_trim, 0.86, np.where(in_under_skirt, 0.52, dam_rgh))).astype(np.float32)
        met = np.where(gold_tot > 0.35, 0.93, np.where(in_under_skirt & (v < 0.46), 0.24 * fil_m, 0.04)).astype(np.float32)
        hgt = np.where(in_stole, 0.32, np.where(in_under_skirt, 0.26 + 0.32 * pleat_u, np.where(in_coat_edge, 0.54, dam_hgt))) + 0.50 * gold_tot
        ao = np.where((np.abs(du_f - 0.089) < 0.005) | (np.abs(du_f - 0.151) < 0.005), 0.42, np.where(in_under_skirt, 0.62 + 0.28 * pleat_u, 0.95)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": np.clip(hgt, 0.0, 1.0).astype(np.float32), "ao": ao, "normal_strength": 3.6}

    skirt_pt.custom_pbr_fn = _skirt_pbr

    # --- F. Wide Sash Belt (`Ref #2`) + 3D 8-Spoke Gold Astrolabe Clasp (`Ref #1`) + Left-Hip Qud-Ledger & Inkhorn ---
    p_belt = P(
        "xnv_velvet_jet", 0.03,
        panels=[PN(0.02, 0.98, "xnv_p_gilt", "xnv_gold_ant", "xnv_velvet_jet", 0.20)],
        fabric="cloth.velvet.cut",
    )
    belt_pt = lib.proud_waist_belt(
        f"{gid}_arabesque_sash",
        core.WAIST - 0.040,
        core.WAIST + 0.040,
        p_belt,
        host_parts=[inner_trunk, skirt_pt],
    )

    def _belt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_vel = _lin("#07060a")
        c_gld = _lin("#cbb06d")

        in_frieze = (v >= 0.16) & (v <= 0.84)
        rail = (np.abs(v - 0.17) < 0.020) | (np.abs(v - 0.83) < 0.020)
        fil_m, fil_h = _fine_filigree_arabesque(u, (v - 0.16) / 0.68, nu=14.0, nv=1.8, mirror_u=True, thinness=0.075, pat_gilt=pat_gilt)
        emb = np.where(rail, 0.92, np.where(in_frieze, fil_m * 0.90, 0.0)).astype(np.float32)

        alb = c_vel[None, None, :] * (1.0 - emb[..., None]) + (c_gld[None, None, :] * (0.80 + 0.24 * fil_h[..., None])) * emb[..., None]
        rgh = np.where(emb > 0.35, 0.24, 0.84).astype(np.float32)
        met = (emb * 0.92).astype(np.float32)
        hgt = np.clip(0.30 + 0.52 * emb * (0.45 + 0.55 * fil_h), 0.0, 1.0).astype(np.float32)
        ao = np.where((v < 0.12) | (v > 0.88), 0.76, 0.96).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.5}

    belt_pt.custom_pbr_fn = _belt_pbr

    b_front_col = belt_pt.P.shape[1] // 2
    p_buckle_c = belt_pt.P[belt_pt.P.shape[0] // 2, b_front_col].copy() + np.array([0.0, -0.005, -0.003], dtype=np.float64)
    n_mc_b = 32
    m_angs = np.linspace(0.0, 2.0 * math.pi, n_mc_b, endpoint=False)
    med_rings = [
        (0.0005, 0.0105),
        (0.0100, 0.0095),
        (0.0135, 0.0055),
        (0.0310, 0.0060),
        (0.0375, 0.0085),
        (0.0430, 0.0068),
        (0.0440, -0.0010),
    ]
    Q_med = np.zeros((len(med_rings), n_mc_b, 3), dtype=np.float64)
    for ri_m, (rad_m, out_m) in enumerate(med_rings):
        for ci_m, an_m in enumerate(m_angs):
            bot_drop = 0.015 * max(0.0, -math.sin(an_m)) ** 3.0 if ri_m >= 4 else 0.0
            card_pt = 0.004 * (abs(math.cos(2.0 * an_m)) ** 3.0) if ri_m >= 5 else 0.0
            rr = rad_m + bot_drop + card_pt
            Q_med[ri_m, ci_m] = p_buckle_c + np.array([math.cos(an_m) * rr, -out_m, math.sin(an_m) * rr], dtype=np.float64)

    p_med = P("xnv_gold_hi", 0.02, panels=[PN(0.02, 0.98, "xnv_p_eight_spoke", "xnv_gold_hi", "xnv_velvet_jet", 0.20)], fabric="metal.gold")
    med_pt = Part(f"{gid}_astrolabe_clasp", Q_med, True, ["body"] * len(med_rings), p_med, rigid_joint="Spine")
    med_pt.no_conform = True

    def _med_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        vv = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        uu = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_gld = _lin("#e2bf68")
        c_ruby = _lin("#ad1224")
        c_vel = _lin("#08070b")

        ang = uu * (2.0 * math.pi)
        spoke = np.abs(np.cos(4.0 * ang)) > 0.84
        in_window = (vv >= 0.28) & (vv < 0.64) & (~spoke)
        ruby_c = vv < 0.14

        alb = np.where(ruby_c[..., None], c_ruby[None, None, :], np.where(in_window[..., None], c_vel[None, None, :], c_gld[None, None, :]))
        rgh = np.where(ruby_c, 0.12, np.where(in_window, 0.82, 0.20)).astype(np.float32)
        met = np.where(ruby_c | in_window, 0.02, 0.95).astype(np.float32)
        hgt = np.where(ruby_c, 0.92, np.where(in_window, 0.12, 0.82)).astype(np.float32)
        ao = np.where(in_window, 0.45, 0.96).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.6}

    med_pt.custom_pbr_fn = _med_pbr

    # Left-Hip Ivory *Qud*-Ledger Scroll Cylinder & Chased-Brass Inkhorn (`LORE.md` §6.13!)
    c_hip_idx = int(round(0.67 * belt_pt.P.shape[1])) % belt_pt.P.shape[1]
    p_hip = belt_pt.P[-1, c_hip_idx].copy() + np.array([0.020, -0.014, -0.008], dtype=np.float64)

    sc_top = p_hip + np.array([0.004, -0.010, -0.004], dtype=np.float64)
    sc_bot = p_hip + np.array([0.018, 0.018, -0.142], dtype=np.float64)
    p_ledger = P("xnv_ivory_qud", 0.03, fabric="ceramic.mask.porcelain")
    ledger_pt = lib.capped_tube(f"{gid}_qud_ledger_tube", [sc_top, 0.5 * (sc_top + sc_bot), sc_bot], 0.020, 0.020, p_ledger, n=16, rigid_joint="Hips")
    ledger_pt.no_conform = True

    def _ledger_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        vv = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        c_iv = _lin("#e2d7be")
        c_ink = _lin("#241b16")
        c_gld = _lin("#d8b566")
        c_red_wax = _lin("#9c1420")

        g_cap = (vv < 0.22) | (vv > 0.78)
        wax_band = (vv >= 0.46) & (vv <= 0.54)
        tally = np.zeros((sh_h, W), dtype=bool)
        if pat_spoke is not None:
            ps = gnat._tile_sample_2d(pat_spoke["albedo_lin"], sh_h, W, 2.0, 1.5)
            tally = (ps[..., 0] > 0.45) & (~g_cap) & (~wax_band)

        alb = np.broadcast_to(c_iv, (sh_h, W, 3)).copy()
        alb = np.where(tally[..., None], c_ink[None, None, :], alb)
        alb = np.where(wax_band[..., None], c_red_wax[None, None, :], alb)
        alb = np.where(g_cap[..., None], c_gld[None, None, :], alb)

        rgh = np.where(g_cap, 0.22, np.where(wax_band, 0.36, 0.44)).astype(np.float32)
        met = np.where(g_cap, 0.94, 0.0).astype(np.float32)
        hgt = np.where(g_cap, 0.82, np.where(wax_band, 0.72, np.where(tally, 0.32, 0.52))).astype(np.float32)
        ao = np.full((sh_h, W), 0.94, dtype=np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}

    ledger_pt.custom_pbr_fn = _ledger_pbr

    ik_top = p_hip + np.array([-0.022, -0.022, 0.002], dtype=np.float64)
    ik_bot = p_hip + np.array([-0.014, -0.006, -0.114], dtype=np.float64)
    p_ink = P("xnv_gold_ant", 0.02, fabric="metal.brass")
    inkhorn_pt = lib.capped_tube(f"{gid}_diwan_inkhorn", [ik_top, 0.5 * (ik_top + ik_bot), ik_bot], 0.012, 0.010, p_ink, n=10, rigid_joint="Hips")
    inkhorn_pt.no_conform = True

    all_torso_parts: List[Part] = (
        [inner_trunk]
        + inner_sleeves
        + [skirt_pt, belt_pt, med_pt, ledger_pt, inkhorn_pt, shawl_pt, collar_pt]
        + wing_epaulettes
        + bell_sleeves
    )
    return _compile_vizier_piece(
        gid=gid,
        label="Grand Vizier's Crimson-Damask & Black-Velvet Sharp-Winged Chancery Robes",
        slot="torso",
        parts=all_torso_parts,
    )


# ===========================================================================================================
# 6. SLOT 3 (`gloves`): `xnv_{s}_vizier_inkstained_cuffs` — GOLD-CUFFED COURT SLEEVES & DIWAN SIGNET RING
# ===========================================================================================================

def _build_vizier_gloves(s: str) -> Dict[str, Any]:
    gid = f"xnv_{s}_vizier_inkstained_cuffs"
    p_cuff = P(
        "xnv_velvet_jet", 0.03,
        bands=[B("bottom", 0.0, 0.25, "xnv_p_gilt", "xnv_gold_hi", "xnv_velvet_jet", 0.18)],
        fabric="cloth.velvet.cut",
    )
    cuff_parts: List[Part] = []
    for side_name in (L, R):
        e_j, h_j = J(side_name + "ForeArm"), J(side_name + "Hand")
        path_v = [e_j + (h_j - e_j) * 0.42, e_j + (h_j - e_j) * 0.95]
        cf = limb_tube(
            f"{gid}_cuff_{side_name[0]}",
            None, None, 0.0125, p_cuff,
            n=24, rows=8, ease_end=0.0105,
            path=path_v, bvh=core.BVH_A, rmax=0.068,
            role="sleeve", side=side_name[0],
        )

        def _cuff_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            c_vel = _lin("#08070b")
            c_gld = _lin("#cbb06d")
            fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=6.0, nv=2.0, mirror_u=False, thinness=0.070)
            wrist_band = (v > 0.86) | (v < 0.10)
            emb = np.maximum(wrist_band.astype(np.float32) * 0.92, fil_m * 0.82)
            alb = c_vel[None, None, :] * (1.0 - emb[..., None]) + (c_gld[None, None, :] * (0.80 + 0.22 * fil_h[..., None])) * emb[..., None]
            rgh = np.where(emb > 0.35, 0.24, 0.82).astype(np.float32)
            met = (emb * 0.92).astype(np.float32)
            hgt = np.clip(0.30 + 0.48 * emb, 0.0, 1.0).astype(np.float32)
            ao = np.full((sh_h, W), 0.95, dtype=np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}

        cf.custom_pbr_fn = _cuff_pbr
        cuff_parts.append(cf)

    idx1 = J("LeftHandIndex1")
    idx2 = J("LeftHandIndex2")
    r_ctr = idx1 + (idx2 - idx1) * 0.45
    ax_f = idx2 - idx1
    ax_f /= max(float(np.linalg.norm(ax_f)), 1e-9)
    n_up = np.array([0.0, -1.0, 0.35], dtype=np.float64)
    n_up -= ax_f * float(np.dot(n_up, ax_f))
    n_up /= max(float(np.linalg.norm(n_up)), 1e-9)
    n_lat = np.cross(ax_f, n_up)

    n_rc = 16
    r_angs = np.linspace(0.0, 2.0 * math.pi, n_rc, endpoint=False)
    Q_ring = np.zeros((5, n_rc, 3), dtype=np.float64)
    for ri_r, (da, rad_r, bezel_b) in enumerate([(-0.0045, 0.0098, 0.0), (-0.0030, 0.0112, 0.4), (0.0, 0.0118, 1.0), (0.0030, 0.0112, 0.4), (0.0045, 0.0098, 0.0)]):
        for ci_r, an_r in enumerate(r_angs):
            rr = rad_r + 0.0038 * bezel_b * max(0.0, math.cos(an_r)) ** 2.2
            Q_ring[ri_r, ci_r] = r_ctr + ax_f * da + (n_up * math.cos(an_r) + n_lat * math.sin(an_r)) * rr

    ring_pt = Part(f"{gid}_signet_ring", Q_ring, True, ["body"] * 5, P("xnv_gold_hi", 0.02, fabric="metal.gold"), rigid_joint="LeftHandIndex1")
    ring_pt.no_conform = True
    cuff_parts.append(ring_pt)

    return _compile_vizier_piece(
        gid=gid,
        label="Grand Vizier's Gold-Cuffed Court Sleeves & Signet Ring",
        slot="gloves",
        parts=cuff_parts,
    )


# ===========================================================================================================
# 7. SLOT 4 (`legs`): `xnv_{s}_vizier_under_robes` — MIDNIGHT-PLUM SILK COURT UNDER-ROBES
# ===========================================================================================================

def _build_vizier_legs(s: str) -> Dict[str, Any]:
    gid = f"xnv_{s}_vizier_under_robes"
    p_legs = P(
        "xnv_plum_deep", 0.04,
        bands=[B("bottom", 0.0, 0.08, "xnv_p_wheel", "xnv_gold_ant", "xnv_plum_deep", 0.14)],
        fabric="cloth.silk.shot",
    )
    tr_parts = list(trousers(gid, p_legs, ease=0.012, ease_end=0.0076, bag=0.012, cuff=core.ANKLE + 0.024))
    return _compile_vizier_piece(
        gid=gid,
        label="Grand Vizier's Midnight-Plum Silk Under-Robes",
        slot="legs",
        parts=tr_parts,
        legged=True,
    )


# ===========================================================================================================
# 8. SLOT 5 (`feet`): `xnv_{s}_vizier_court_khussa` — POINTED OBSIDIAN & GOLD-FILIGREE COURT SLIPPERS (#1)
# ===========================================================================================================

def _build_vizier_feet(s: str) -> Dict[str, Any]:
    gid = f"xnv_{s}_vizier_court_khussa"
    p_vamp = P(
        "xnv_velvet_jet", 0.03,
        bands=[B("top", 0.0, 0.22, "xnv_p_gilt", "xnv_gold_hi", "xnv_velvet_jet", 0.15)],
        fabric="leather.polished",
    )
    p_shaft = P("xnv_obsidian_silk", 0.03, fabric="leather.polished")
    bt_parts = list(boots(gid, p_vamp, p_shaft, top=0.34, cuff_paint=p_shaft, ease_top=0.0096))

    for bp in bt_parts:
        nm_low = (bp.name or "").lower()
        if "sole" in nm_low:
            continue
        is_vamp = ("foot" in nm_low) or (float(bp.P[:, :, 2].max()) < core.ANKLE + 0.06)

        def _make_khussa_pbr(vamp_flag: bool):
            def _khussa_pbr(sh_h: int, W: int) -> Dict[str, Any]:
                v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
                u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
                c_lac = _lin("#0a090d")
                c_gld = _lin("#cbb06d")
                fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=4.0, nv=2.5, mirror_u=True, thinness=0.070)
                if vamp_flag:
                    toe_fil = (v > 0.58) & (fil_m > 0.35)
                    emb = np.maximum((v > 0.93).astype(np.float32) * 0.90, np.where(toe_fil, fil_m * 0.85, 0.0))
                else:
                    emb = ((v < 0.08) | (np.abs(u - 0.50) < 0.020)).astype(np.float32) * 0.82
                alb = c_lac[None, None, :] * (1.0 - emb[..., None]) + (c_gld[None, None, :] * (0.80 + 0.20 * fil_h[..., None])) * emb[..., None]
                rgh = np.where(emb > 0.35, 0.22, 0.24).astype(np.float32)
                met = (emb * 0.92).astype(np.float32)
                hgt = np.clip(0.38 + 0.45 * emb, 0.0, 1.0).astype(np.float32)
                ao = np.full((sh_h, W), 0.95, dtype=np.float32)
                return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.8}
            return _khussa_pbr

        bp.custom_pbr_fn = _make_khussa_pbr(is_vamp)

    return _compile_vizier_piece(
        gid=gid,
        label="Grand Vizier's Pointed Obsidian & Gold-Filigree Court Slippers",
        slot="feet",
        parts=bt_parts,
    )


# ===========================================================================================================
# 9. SLOT 6 (`back`): `xnv_{s}_vizier_shadow_cloak` — NATIVE `layer=2` FLOOR-SWEEPING VELVET CLOAK (#1 + #2)
# ===========================================================================================================

def _build_vizier_back(s: str, torso_ent: Dict[str, Any]) -> Dict[str, Any]:
    gid = f"xnv_{s}_vizier_shadow_cloak"
    p_cloak = P(
        "xnv_velvet_jet", 0.04,
        panels=[PN(0.02, 0.98, "xnv_p_wheel", "xnv_gold_ant", "xnv_velvet_jet", 0.18)],
        fabric="cloth.velvet.cut",
    )
    # CRITICAL: Keep `lib.dorsal_cloth_cape` as its native open single-sheet `cape` (`closed=False`, `layer=2`)!
    # That preserves exact per-column `layer=2` cloth chains & `kc_push` hull separation so `court_skirt` (`layer=1`)
    # NEVER pokes through the dorsal cloak!
    # Read actual rear (`+Y`) vertex envelope of `torso_ent['glb']` (`xnv_{s}_vizier_chancery_kaftan.glb`) from shoulder
    # all the way down to `z = 0.082` so `shadow_cloak` (`layer=2`) sits `+38 mm` clear behind `court_skirt` EVERYWHERE!
    cloak_parts = lib.dorsal_cloth_cape(gid, torso_ent, p_cloak, z_hem=0.080, natural_drape=True)
    cp = cloak_parts[0]
    R_c, C_c = cp.P.shape[:2]
    u_lat = np.linspace(-1.0, 1.0, C_c)

    tglb = GODOT_CHAR_DIR / torso_ent["glb"]
    tj, tb = glbio.read_glb(tglb.read_bytes())
    Pt_rear = arms_from_gl = __import__("arms2").from_gl(
        glbio.accessor(tj, tb, tj["meshes"][0]["primitives"][0]["attributes"]["POSITION"]).astype(np.float64)
    )
    Pt_rear = Pt_rear[Pt_rear[:, 1] > 0.0]

    for k in range(1, R_c):
        v_m = k / float(max(R_c - 1, 1))
        # Broad regal shoulder-to-floor mantle (`±0.24 m` under shoulder wings flaring to `±0.48 m` at floor hem `Ref #1`!)
        w_target = 0.235 + 0.245 * (v_m ** 0.85)
        blend_x = min(1.0, 0.35 + 0.65 * v_m) if k >= 2 else 0.20
        cp.P[k, :, 0] = cp.P[k, :, 0] * (1.0 - blend_x) + (u_lat * w_target) * blend_x
        z_row = float(cp.P[k, :, 2].mean())
        near_z = Pt_rear[np.abs(Pt_rear[:, 2] - z_row) <= 0.042]
        if len(near_z):
            pad_rear = 0.018 if k < 5 else 0.030
            for j in range(C_c):
                px = float(cp.P[k, j, 0])
                near_x = near_z[np.abs(near_z[:, 0] - px) <= 0.065]
                y_sk_max = float(near_x[:, 1].max()) if len(near_x) else float(np.percentile(near_z[:, 1], 94))
                cp.P[k, j, 1] = max(float(cp.P[k, j, 1]), y_sk_max + pad_rear)
        if k >= 3:
            cp.P[k, :, 1] = np.maximum(cp.P[k, :, 1], cp.P[k - 1, :, 1] + 0.0010)
    cp.P[2:] = _laplacian_smooth_grid(cp.P[2:], iters=2, closed_cols=False, pin_ends=True)
    # Re-enforce strict mid-back clearance after smoothing so belt/shawl back NEVER pokes through!
    for k in range(1, min(14, R_c)):
        z_row = float(cp.P[k, :, 2].mean())
        near_z = Pt_rear[np.abs(Pt_rear[:, 2] - z_row) <= 0.038]
        if len(near_z):
            for j in range(C_c):
                px = float(cp.P[k, j, 0])
                near_x = near_z[np.abs(near_z[:, 0] - px) <= 0.055]
                if len(near_x):
                    cp.P[k, j, 1] = max(float(cp.P[k, j, 1]), float(near_x[:, 1].max()) + 0.016)
    # Natural velvet drape (`stiff=0.22`) so gravity hangs the cloak straight down instead of cantilevering off `Spine` roll!
    cp.cloth = {"start": cp.cloth["start"], "stiff": 0.22, "layer": 2}

    pat_wheel = lib.lfs_load_pattern_pbr("xanadu/khalat-wheel-brocade", size=512)
    pat_gilt = lib.lfs_load_pattern_pbr("xanadu/mughal-gilt-ceiling", size=512)

    def _cloak_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du_edge = np.minimum(u, 1.0 - u)  # Distance from lateral side edges

        c_vel = _lin("#060509")
        c_plum_edge = _lin("#4d1035")   # Turned royal aubergine-crimson silk lapel facing along outer side edges (`Ref #1`!)
        c_gld = _lin("#d6b15c")

        pleat = 0.5 + 0.5 * np.cos(u * 10.0 * math.pi)
        alb = c_vel[None, None, :] * (0.88 + 0.12 * pleat[..., None])

        # Subtle dark-damask Xanadu 8-spoke wheel watermark in the center velvet weave
        if pat_wheel is not None:
            pw = gnat._tile_sample_2d(pat_wheel["albedo_lin"], sh_h, W, 3.0, 3.5)
            wm = np.clip(pw.mean(axis=-1) * 1.1, 0.0, 1.0)
            alb = alb + _lin("#140d1a")[None, None, :] * (0.16 * wm[..., None])

        # Turned crimson-plum silk edge facing (`du_edge < 0.052`) + fine antique-gold arabesque hem & side border (`Ref #1` + `#2`)!
        plum_facing = du_edge < 0.052
        alb = np.where(plum_facing[..., None], c_plum_edge[None, None, :] * (0.78 + 0.22 * pleat[..., None]), alb)

        fil_m, fil_h = _fine_filigree_arabesque(u, v, nu=6.0, nv=6.0, mirror_u=True, thinness=0.068, pat_gilt=pat_gilt)
        border_scroll = ((du_edge >= 0.052) & (du_edge < 0.135)) | ((v > 0.88) & (v < 0.975))
        piping = (np.abs(du_edge - 0.052) < 0.006) | (du_edge < 0.012) | (np.abs(v - 0.978) < 0.008)
        emb = np.maximum(piping.astype(np.float32) * 0.92, np.where(border_scroll, fil_m * 0.88, 0.0))

        alb = alb * (1.0 - emb[..., None]) + (c_gld[None, None, :] * (0.82 + 0.22 * fil_h[..., None])) * emb[..., None]
        rgh = np.where(emb > 0.35, 0.24, np.where(plum_facing, 0.36, 0.86)).astype(np.float32)
        met = (emb * 0.92).astype(np.float32)
        hgt = np.clip(0.28 + 0.20 * pleat + 0.46 * emb, 0.0, 1.0).astype(np.float32)
        ao = (0.78 + 0.22 * pleat).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.5}

    cp.custom_pbr_fn = _cloak_pbr

    ent = _compile_vizier_piece(
        gid=gid,
        label="Grand Vizier's Floor-Sweeping Obsidian & Crimson-Lined Cloak",
        slot="back",
        parts=cloak_parts,
    )
    # CRITICAL (`kchar_figure.gd:2764`): `SLOT_RANK` only ranks `{"legs": 0, "torso": 1, "head": 2}`!
    # Setting `"over": "torso"` promotes `shadow_cloak` (`layer=2`) to `rank 3 + 2 = 5 > court_skirt (3)`,
    # so `_layered()` enforces `LGAP = 4.2 cm` radial clearance OUTSIDE the kaftan skirt on every frame!
    ent["over"] = "torso"
    return ent


# ===========================================================================================================
# 10. BESPOKE 1K PBR + `UV2` PROP (`R`): `xnv_vizier_serpent_staff` — SOLID FORGED 24K GOLD SERPENT STAFF (#1)
# ===========================================================================================================

def build_vizier_serpent_staff_glb() -> Dict[str, Any]:
    """Build `pieces/props/xnv_vizier_serpent_staff.glb` (`~1.73 m` tall, `hand: 'R'`) in gleaming forged 24k gold
    (with warm engraved scale relief — zero black sea-snake stripes!), crimson-damascened cobra hood, ivory fangs,
    ruby eyes, and 8-spoke *Qud*-assay lotus capital with Verlet crimson-gold Chancery tassel (`Tassel_0`)."""
    from kuruneva_republican_arms_native import SculptMesh, pack_kuruneva_prop_glb, rot_y

    prop_id = "xnv_vizier_serpent_staff"
    GODOT_PROPS_DIR.mkdir(parents=True, exist_ok=True)

    UV_SHAFT_GOLD = (0.02, 0.02, 0.98, 0.23)
    UV_SNAKE_GOLD = (0.02, 0.26, 0.98, 0.47)
    UV_HOOD_GOLD  = (0.02, 0.50, 0.98, 0.65)
    UV_GRIP_OBS   = (0.02, 0.68, 0.98, 0.79)
    UV_TASSEL_SLK = (0.02, 0.82, 0.98, 0.90)
    UV_RUBY_EYE   = (0.04, 0.925, 0.46, 0.985)
    UV_FANG_IVORY = (0.54, 0.925, 0.96, 0.985)

    H = W = 1024
    alb_lin = np.zeros((H, W, 3), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.30, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    hgt_1k = np.full((H, W), 0.50, dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    em_1k = np.zeros((H, W, 3), dtype=np.float32)

    uu = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    c_g_hi, c_g_mid, c_g_warm = _lin("#ebd07a"), _lin("#cfa647"), _lin("#8f671f")

    # Band 0: Chased Antique-Gold Arabesque Shaft (`y = 0..250`)
    y0, y1 = 0, 250
    vv = np.linspace(0.0, 1.0, y1 - y0, dtype=np.float32)[:, None]
    fil_m, fil_h = _fine_filigree_arabesque(uu, vv, nu=8.0, nv=5.0, mirror_u=False, thinness=0.080)
    flute = 0.5 + 0.5 * np.cos(uu * (2.0 * math.pi * 8.0))
    b0_h = 0.38 + 0.24 * flute + 0.38 * fil_m * fil_h
    alb_lin[y0:y1] = c_g_warm[None, None, :] * 0.25 + c_g_mid[None, None, :] * (0.52 + 0.28 * flute[..., None]) + c_g_hi[None, None, :] * (0.32 * fil_m[..., None])
    rgh_1k[y0:y1] = 0.25 - 0.05 * fil_m
    met_1k[y0:y1] = 0.95
    hgt_1k[y0:y1] = np.clip(b0_h, 0.0, 1.0)
    ao_1k[y0:y1] = 0.84 + 0.16 * fil_m

    # Band 1: Solid Forged 24k Gold Engraved Viper Scales (`y = 250..500`, warm bronze-gold grooves — ZERO black stripes!)
    y0, y1 = 250, 500
    vv = np.linspace(0.0, 1.0, y1 - y0, dtype=np.float32)[:, None]
    nx_s, ny_s = 16.0, 30.0
    row_s = np.floor(vv * ny_s)
    su = ((uu * nx_s + 0.5 * (row_s % 2.0)) % 1.0) - 0.5
    sv = (vv * ny_s) % 1.0
    d_sc = np.hypot(su * 1.32, (sv - 0.40) * 1.08)
    keel = np.exp(-((su / 0.14) ** 2)) * np.clip(1.0 - d_sc * 1.4, 0.0, 1.0)
    sc_h = np.clip(0.72 - 0.42 * d_sc + 0.22 * keel, 0.15, 1.0)
    sc_seam = d_sc > 0.52
    alb_lin[y0:y1] = np.where(
        sc_seam[..., None],
        c_g_warm[None, None, :] * 0.95,
        c_g_mid[None, None, :] * 0.55 + c_g_hi[None, None, :] * (0.50 * sc_h[..., None]),
    )
    rgh_1k[y0:y1] = np.where(sc_seam, 0.32, 0.19)
    met_1k[y0:y1] = 0.96
    hgt_1k[y0:y1] = sc_h
    ao_1k[y0:y1] = np.where(sc_seam, 0.78, 0.98)

    # Band 2: Flared 24k Gold & Deep-Crimson Enamel Cobra Hood (`y = 500..685`)
    y0, y1 = 500, 685
    vv = np.linspace(0.0, 1.0, y1 - y0, dtype=np.float32)[:, None]
    fil2_m, fil2_h = _fine_filigree_arabesque(uu, vv, nu=4.0, nv=3.0, mirror_u=True, thinness=0.085)
    c_crim_enam = _lin("#5e0b18")
    in_enamel = (np.abs(uu - 0.50) > 0.14) & (np.abs(uu - 0.50) < 0.40) & (fil2_m < 0.35)
    alb_lin[y0:y1] = np.where(in_enamel[..., None], c_crim_enam[None, None, :], c_g_hi[None, None, :] * (0.80 + 0.20 * fil2_h[..., None]))
    rgh_1k[y0:y1] = np.where(in_enamel, 0.22, 0.20)
    met_1k[y0:y1] = np.where(in_enamel, 0.06, 0.96)
    hgt_1k[y0:y1] = np.where(in_enamel, 0.38, 0.80 + 0.18 * fil2_h)
    ao_1k[y0:y1] = np.where(in_enamel, 0.86, 0.98)

    # Band 3: Obsidian Shagreen Grip (`y = 685..825`)
    y0, y1 = 685, 825
    vv = np.linspace(0.0, 1.0, y1 - y0, dtype=np.float32)[:, None]
    d_wire = np.minimum(np.abs(((uu * 6.0 + vv * 10.0) % 1.0) - 0.5), np.abs(((uu * 6.0 - vv * 10.0) % 1.0) - 0.5)) < 0.048
    pebble = 0.5 + 0.5 * np.sin(uu * 180.0) * np.cos(vv * 90.0)
    alb_lin[y0:y1] = np.where(d_wire[..., None], c_g_hi[None, None, :], _lin("#120f16")[None, None, :] * (0.85 + 0.22 * pebble[..., None]))
    rgh_1k[y0:y1] = np.where(d_wire, 0.22, 0.44)
    met_1k[y0:y1] = np.where(d_wire, 0.94, 0.0)
    hgt_1k[y0:y1] = np.where(d_wire, 0.86, 0.35 + 0.20 * pebble)

    # Band 4: Crimson-and-Gold Chancery Silk Tassel (`y = 825..935`)
    y0, y1 = 825, 935
    vv = np.linspace(0.0, 1.0, y1 - y0, dtype=np.float32)[:, None]
    fringe = 0.5 + 0.5 * np.cos(uu * (2.0 * math.pi * 36.0))
    g_cap_t = vv < 0.26
    alb_lin[y0:y1] = np.where(g_cap_t[..., None], c_g_hi[None, None, :], _lin("#6e0e1c")[None, None, :] * (0.72 + 0.32 * fringe[..., None]))
    rgh_1k[y0:y1] = np.where(g_cap_t, 0.22, 0.38)
    met_1k[y0:y1] = np.where(g_cap_t, 0.94, 0.06)
    hgt_1k[y0:y1] = np.where(g_cap_t, 0.82, 0.30 + 0.50 * fringe)

    # Band 5: Ruby Eye & Ivory Fang (`y = 935..1024`)
    y0, y1 = 935, 1024
    vv = np.linspace(0.0, 1.0, y1 - y0, dtype=np.float32)[:, None]
    is_eye = uu < 0.50
    eye_r = np.hypot((uu - 0.25) * 4.0, (vv - 0.50) * 2.0)
    slit_pupil = is_eye & (np.abs(uu - 0.25) < 0.018) & (eye_r < 0.68)
    alb_lin[y0:y1] = np.where(
        slit_pupil[..., None],
        _lin("#080204")[None, None, :],
        np.where(is_eye[..., None], _lin("#dc142c")[None, None, :] * np.clip(1.15 - 0.45 * eye_r[..., None], 0.3, 1.0), _lin("#ece4cf")[None, None, :]),
    )
    rgh_1k[y0:y1] = np.where(is_eye, 0.10, 0.26)
    met_1k[y0:y1] = 0.0
    hgt_1k[y0:y1] = np.where(is_eye, np.clip(0.90 - 0.40 * eye_r, 0.2, 1.0), 0.65)
    em_1k[y0:y1] = np.where((is_eye & (~slit_pupil))[..., None], _lin("#b80d22")[None, None, :] * 0.42, 0.0)

    nrm_xyz = gnat._sobel_height_to_normal(hgt_1k, strength=3.2)
    orm_1024 = np.dstack([ao_1k, rgh_1k, met_1k])

    mesh = SculptMesh()
    lower_shaft = [
        (-1.010, 0.0025, 0.0025),
        (-0.985, 0.0105, 0.0105),
        (-0.945, 0.0140, 0.0140),
        (-0.930, 0.0102, 0.0102),
        (-0.620, 0.0115, 0.0115),
        (-0.605, 0.0150, 0.0150),
        (-0.590, 0.0120, 0.0120),
        (-0.280, 0.0130, 0.0130),
        (-0.265, 0.0165, 0.0165),
        (-0.250, 0.0135, 0.0135),
        (-0.080, 0.0144, 0.0144),
    ]
    mesh.add_lathe_y(lower_shaft, UV_SHAFT_GOLD, n_seg=12, crease_deg=38.0)

    grip_st = [
        (-0.082, 0.0168, 0.0168),
        (-0.070, 0.0150, 0.0150),
        (0.000,  0.0156, 0.0156),
        (0.070,  0.0152, 0.0152),
        (0.082,  0.0178, 0.0178),
    ]
    mesh.add_lathe_y(grip_st, UV_GRIP_OBS, n_seg=16, crease_deg=48.0)

    capital_st = [
        (0.082, 0.0178, 0.0178),
        (0.115, 0.0158, 0.0158),
        (0.145, 0.0215, 0.0215),
        (0.165, 0.0170, 0.0170),
        (0.205, 0.0270, 0.0270),
        (0.232, 0.0300, 0.0300),
        (0.248, 0.0195, 0.0195),
    ]
    mesh.add_lathe_y(capital_st, UV_SHAFT_GOLD, n_seg=16, crease_deg=40.0)

    ring_path = [[0.0, 0.185 + 0.024 * math.sin(a), -0.022 - 0.024 * math.cos(a)] for a in np.linspace(0.0, 2.0 * math.pi, 17)]
    mesh.add_tube_path(ring_path, 0.0030, UV_SHAFT_GOLD, n_sides=8, cap_ends=False)

    # Bold 3D Helical/Double-S Royal Cobra rising proudly above the lotus capital (`X = ±0.052 m`, `Z = ±0.048 m`)
    snake_ctrl = np.array([
        [ 0.000, 0.242,  0.000],
        [ 0.036, 0.278, -0.038],
        [ 0.052, 0.326,  0.006],
        [ 0.018, 0.372,  0.046],
        [-0.040, 0.418,  0.022],
        [-0.052, 0.462, -0.034],
        [-0.016, 0.506, -0.042],
        [ 0.016, 0.556, -0.016],
        [ 0.008, 0.614,  0.004],
        [ 0.000, 0.672,  0.016],
        [ 0.000, 0.716,  0.036],
        [ 0.000, 0.730,  0.068],
    ], dtype=np.float64)

    n_sp = 52
    t_s = np.linspace(0.0, 1.0, n_sp)
    sp_snake = CubicSpline(np.linspace(0.0, 1.0, len(snake_ctrl)), snake_ctrl, bc_type="natural")(t_s)
    r_snake = 0.0215 - 0.0055 * (t_s ** 1.15) + 0.0035 * np.exp(-(((t_s - 0.84) / 0.12) ** 2))
    mesh.add_tube_path(sp_snake, r_snake, UV_SNAKE_GOLD, n_sides=18, cap_ends=True, scale_nb=(0.96, 1.06), crease_deg=54.0)

    # Wide, Dramatic Upright Flared Royal Cobra Hood (`width = 0.146 m` across X along upright neck `idx 26..48`, facing +Z!)
    hood_idx = list(range(26, 49))
    n_hr, n_hc = len(hood_idx), 21
    P_hood_front = np.zeros((n_hr, n_hc, 3), dtype=np.float32)
    P_hood_back = np.zeros((n_hr, n_hc, 3), dtype=np.float32)
    UV_hood = np.zeros((n_hr, n_hc, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = UV_HOOD_GOLD

    for i_h, idx_s in enumerate(hood_idx):
        fh = i_h / float(n_hr - 1)
        cp = sp_snake[idx_s]
        tang = sp_snake[min(idx_s + 1, n_sp - 1)] - sp_snake[max(idx_s - 1, 0)]
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        lat_h = np.array([1.0, 0.0, 0.0], dtype=np.float64)
        lat_h -= tang * float(np.dot(lat_h, tang))
        lat_h /= max(float(np.linalg.norm(lat_h)), 1e-9)
        fwd_h = np.cross(lat_h, tang)
        fwd_h /= max(float(np.linalg.norm(fwd_h)), 1e-9)
        if fwd_h[2] < 0.0:
            fwd_h = -fwd_h

        # Classic wide heart/teardrop cobra hood silhouette peaking at upper third (`fh ~ 0.68`, half-width `0.073 m` = `14.6 cm` span!)
        bell = (math.sin(fh * math.pi) ** 0.62) * (0.68 + 0.46 * math.sin(min(1.0, fh * 1.18) * 0.5 * math.pi))
        w_hood = 0.015 + 0.058 * bell
        for j_h in range(n_hc):
            uh = (j_h / float(n_hc - 1)) * 2.0 - 1.0
            # Forward-cupped lateral wings + raised central spinal column + rolled golden outer rim
            cup_z = 0.020 * (uh * uh) * bell - 0.006 * (1.0 - uh * uh)
            spine_ridge = 0.0085 * math.exp(-((uh / 0.24) ** 2))
            rim_lip = 0.0032 * math.exp(-(((abs(uh) - 0.94) / 0.10) ** 2))
            thick_h = 0.0042 * (1.0 - 0.45 * abs(uh)) + spine_ridge + rim_lip
            P_hood_front[i_h, j_h] = cp + lat_h * (uh * w_hood) + fwd_h * (cup_z + thick_h)
            P_hood_back[i_h, j_h] = cp + lat_h * (uh * w_hood) + fwd_h * (cup_z - thick_h)
            UV_hood[i_h, j_h] = (hu0 + ((uh + 1.0) * 0.5) * (hu1 - hu0), hv0 + fh * (hv1 - hv0))

    mesh.add_grid(P_hood_front, UV_hood, flip=True, crease_deg=44.0)
    mesh.add_grid(P_hood_back, UV_hood, flip=False, crease_deg=44.0)

    # Fierce Sculpted Royal Cobra Skull, Supraorbital Brow Ridges, Open Jaws, Curved Ivory Fangs & Forked Tongue
    p_head_base = sp_snake[-1]
    skull_stations = [
        (-0.012, 0.004, 0.028, 0.020),
        ( 0.018, 0.010, 0.036, 0.024),
        ( 0.052, 0.008, 0.029, 0.019),
        ( 0.084, 0.003, 0.019, 0.014),
        ( 0.108,-0.002, 0.007, 0.006),
    ]
    n_sk_c = 15
    P_sk = np.zeros((len(skull_stations), n_sk_c, 3), dtype=np.float32)
    UV_sk = np.zeros((len(skull_stations), n_sk_c, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_SNAKE_GOLD
    for i_k, (dz_k, dy_k, wx_k, hy_k) in enumerate(skull_stations):
        fk = i_k / float(len(skull_stations) - 1)
        brow_flare = 1.18 if i_k == 1 else 1.0
        for j_k in range(n_sk_c):
            ang = (j_k % (n_sk_c - 1)) * (2.0 * math.pi / (n_sk_c - 1))
            ca, sa = math.cos(ang), math.sin(ang)
            px = ca * wx_k * (brow_flare if sa > 0.15 else 1.0)
            py = dy_k + (sa * hy_k if sa >= 0 else sa * hy_k * 0.38)
            P_sk[i_k, j_k] = p_head_base + np.array([px, py, dz_k])
            UV_sk[i_k, j_k] = (su0 + (j_k / float(n_sk_c - 1)) * (su1 - su0), sv0 + fk * (sv1 - sv0))
    mesh.add_grid(P_sk, UV_sk, crease_deg=36.0, closed_cols=True)

    jaw_path = [
        p_head_base + np.array([0.0, -0.008, 0.006]),
        p_head_base + np.array([0.0, -0.024, 0.045]),
        p_head_base + np.array([0.0, -0.034, 0.088]),
    ]
    mesh.add_tube_path(jaw_path, [0.019, 0.015, 0.006], UV_SNAKE_GOLD, n_sides=10, scale_nb=(1.35, 0.62), crease_deg=38.0)

    # Forked golden serpent tongue darting from open jaws
    for sx_t in (-1.0, 1.0):
        tng_pts = [
            p_head_base + np.array([0.0, -0.014, 0.048]),
            p_head_base + np.array([0.0, -0.018, 0.088]),
            p_head_base + np.array([sx_t * 0.012, -0.022, 0.118]),
        ]
        mesh.add_tube_path(tng_pts, [0.0022, 0.0018, 0.0005], UV_RUBY_EYE, n_sides=6, crease_deg=40.0)

    for sx_f in (-1.0, 1.0):
        fang_pts = [
            p_head_base + np.array([sx_f * 0.014, -0.002, 0.068]),
            p_head_base + np.array([sx_f * 0.013, -0.016, 0.074]),
            p_head_base + np.array([sx_f * 0.011, -0.027, 0.069]),
        ]
        mesh.add_tube_path(fang_pts, [0.0036, 0.0024, 0.0006], UV_FANG_IVORY, n_sides=8, crease_deg=45.0)
        mesh.add_amber_cabochon(
            center=p_head_base + np.array([sx_f * 0.029, 0.010, 0.026]),
            axis_out=(sx_f * 0.80, 0.22, 0.56),
            radius=0.0085,
            height=0.0055,
            uv_amber=UV_RUBY_EYE,
            uv_bezel=UV_SHAFT_GOLD,
            oval_ratio=0.74,
            n_seg=12,
        )

    # Slight `-16 deg` regal turn around `+Y` so the wide cobra hood & fanged head face proudly forward & slightly outward!
    R_snake = rot_y(-16.0).astype(np.float32)
    for k_arr in range(len(mesh.P)):
        if float(mesh.P[k_arr][:, 1].min()) >= 0.235:
            mesh.P[k_arr] = mesh.P[k_arr] @ R_snake.T
            n_rot = mesh.N[k_arr] @ R_snake.T
            mesh.N[k_arr] = n_rot / np.maximum(np.linalg.norm(n_rot, axis=1, keepdims=True), 1e-9)

    l1_t, l2_t = 0.075, 0.105
    t_m1 = SculptMesh()
    t_m1.add_tube_path([[0.0, 0.0, 0.0], [0.0, 0.0, l1_t * 0.5], [0.0, 0.0, l1_t]], [0.0030, 0.0028, 0.0040], UV_TASSEL_SLK, n_sides=8)
    t_m2 = SculptMesh()
    t_m2.add_tube_path(
        [[0.0, 0.0, 0.0], [0.0, 0.0, 0.022], [0.0, 0.0, l2_t * 0.65], [0.0, 0.0, l2_t]],
        [0.0080, 0.0108, 0.0135, 0.0038],
        UV_TASSEL_SLK,
        n_sides=10,
    )

    # Rx(+90 deg) (`half_r = 45 deg`) hangs `Tassel_0` straight down `-Y` right along the gilded capital!
    half_r = math.radians(45.0)
    tassel_spec = {
        "translation": [0.0, 0.165, -0.024],
        "rotation": [round(math.sin(half_r), 6), 0.0, 0.0, round(math.cos(half_r), 6)],
        "l1": 0.055,
        "l2": 0.075,
        "mesh1": t_m1,
        "mesh2": t_m2,
    }
    cc_1024 = np.where((rgh_1k < 0.15), 0.90, 0.24).astype(np.float32)

    rec = pack_kuruneva_prop_glb(
        prop_id,
        mesh,
        alb_lin,
        nrm_xyz,
        orm_1024,
        cc_1024,
        em_1k,
        {
            "label": "Grand Vizier's Gilded Serpent & Ledger-Scale Chancery Staff",
            "hand": "R",
            "kind": "spear",
            "subkind": "staff",
            "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.66, 0.0],
            "carry": [-0.31, 0.02, 0.20],
            "upright": [0.12, 0.992, 0.0],
        },
        tassel_spec=tassel_spec,
    )
    rec["people"] = "xanadu"
    rec["culture_label"] = "Xanadu"
    rec["subset"] = "Xanadu Chancery Regalia"
    return rec


# ===========================================================================================================
# 11. FULL M+F HERO BUILD, STRICT GLB / RIG AUDIT, AND ISOLATED `xanadu_vizier_manifest.json` OUTPUT
# ===========================================================================================================

def build_vizier_for_sex(s: str) -> List[Dict[str, Any]]:
    h_ent = _build_vizier_head(s)
    t_ent = _build_vizier_torso(s)
    g_ent = _build_vizier_gloves(s)
    l_ent = _build_vizier_legs(s)
    f_ent = _build_vizier_feet(s)
    b_ent = _build_vizier_back(s, t_ent)
    return [h_ent, t_ent, g_ent, l_ent, f_ent, b_ent]


def vizier_outfit_for_sex(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head":   f"xnv_{s}_vizier_plumed_turban",
        "torso":  f"xnv_{s}_vizier_chancery_kaftan",
        "gloves": f"xnv_{s}_vizier_inkstained_cuffs",
        "legs":   f"xnv_{s}_vizier_under_robes",
        "feet":   f"xnv_{s}_vizier_court_khussa",
        "back":   f"xnv_{s}_vizier_shadow_cloak",
        "region": "erewhon",
        "type":   "important_npc",
        "scale":  1.05,
        "skin":   ["#cca17b", "#be926c"],
        "hair_colors": ["#141216"],
        "eye_colors":  ["#2e1b10"],
        "morph": {
            "weight": -0.45,
            "muscle": -0.15,
            "age": 0.60,
            "cheek-volume-decr-incr": -0.75,
            "cheek-bones-decr-incr": 0.45,
            "chin-height-decr-incr": 0.54,
            "chin-width-decr-incr": -0.45,
            "nose-hump-decr-incr": 0.45,
            "eye-bag-decr-incr": 0.78,
            "eyebrows-angle-down-up": 0.28,
        },
        "hold": {"R": "xnv_vizier_serpent_staff"},
    }
    if s == "m":
        out["beard"] = "beard_s6_10_needle_spear_beard"
        out["hair"] = "short02"
    else:
        out["hair"] = "elvs_braid_bun"
    return out


def audit_vizier_assets(items: Sequence[Dict[str, Any]], prop_rec: Dict[str, Any]) -> None:
    for it in items:
        glb_p = GODOT_CHAR_DIR / it["glb"]
        gsh_p = glb_p.with_suffix(".gshapes.bin")
        assert glb_p.exists() and gsh_p.exists(), f"Missing GLB or GSH1: {glb_p}"
        j, b = glbio.read_glb(glb_p.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        for req_at in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
            assert req_at in at, f"{it['id']}: missing attribute {req_at}"
        assert len(j.get("images", [])) >= 3, f"{it['id']}: expected >=3 PBR textures"

        if it["slot"] != "head":
            skin = j["skins"][0]
            jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
            if "Head" in jnames:
                head_idx = jnames.index("Head")
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                WW = glbio.accessor(j, b, at["WEIGHTS_0"])
                bad_v = int(((JJ == head_idx) & (WW > 0)).any(axis=1).sum())
                assert bad_v == 0, f"{it['id']} ({it['slot']}): found {bad_v} vertices with non-zero Head weight!"

    p_glb = GODOT_CHAR_DIR / prop_rec["glb"]
    assert p_glb.exists(), f"Missing prop GLB: {p_glb}"
    pj, _ = glbio.read_glb(p_glb.read_bytes())
    for m_obj in pj["meshes"]:
        pat = m_obj["primitives"][0]["attributes"]
        for req_p in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
            assert req_p in pat, f"{prop_rec['id']}.{m_obj['name']}: missing attribute {req_p}"
    assert len(pj.get("images", [])) >= 3, f"{prop_rec['id']}: expected >=3 PBR textures"


def compile_xanadu_grand_vizier() -> Path:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(VIZIER_HEX, VIZIER_PATTERNS), vizier_pbr_hook():
        set_body("mpfb_male")
        viz_m = build_vizier_for_sex("m")
        set_body("mpfb_female")
        viz_f = build_vizier_for_sex("f")

    staff_prop = build_vizier_serpent_staff_glb()
    audit_vizier_assets(viz_m + viz_f, staff_prop)

    out_path = gnat.write_culture_manifest(
        "xanadu",
        None,
        viz_m,
        viz_f,
        [staff_prop],
        time.perf_counter - t0 if False else (time.perf_counter() - t0),
        manifest_stem="xanadu_vizier",
    )

    doc = json.loads(out_path.read_text(encoding="utf-8"))
    doc["hero_tier_patch"] = {
        "tier_id": "grand_vizier_of_xanadu",
        "tier_label": "The Grand Vizier of Xanadu · Lord Keeper of the Qud Ledgers",
        "tier_weight": 0.0,
        "outfits": {
            "male": vizier_outfit_for_sex("m"),
            "female": vizier_outfit_for_sex("f"),
        },
    }
    out_path.write_text(json.dumps(doc, indent=1, allow_nan=False), encoding="utf-8", newline="\n")
    print(f"[HERO PATCH READY] grand_vizier_of_xanadu -> {out_path} (prop: {staff_prop['id']}, {(GODOT_CHAR_DIR / staff_prop['glb']).stat().st_size // 1024} KB)")
    return out_path


if __name__ == "__main__":
    compile_xanadu_grand_vizier()
