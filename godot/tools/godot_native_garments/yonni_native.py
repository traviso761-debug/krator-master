#!/usr/bin/env python3
"""Godot-Native Yonni Spear-Queens (`yonni` · *Sfīra-Kandētæ*) Wardrobe Kit (`yonni_native.py`).

Builds the complete arms-matched 100% Godot-native v2 1K PBR + `UV2` beveled wardrobe for `yonni`:
  - `12` symmetric `mpfb_male` + `mpfb_female` tiers x 6 slots = **`144` rigged 1K PBR garments** (`yon_{m,f}_*`)
  - Isolated culture manifest `godot/tools/godot_native_garments/out/yonni_manifest.json`
    (preserves `out/yonni_spear_queen_arms_manifest.json` untouched!)
  - **Reverse Sexual Dimorphism (`kchar.gd` lines 394–400)**:
      * `"scale": [1.08, 1.13]` on EVERY `outfits["female"][tier]` dict
      * `"scale": [0.90, 0.94]` on EVERY `outfits["male"][tier]` dict
  - **Central Asian Facial Features & Wide Hair Spectrum**:
      * Central Asian / Sarmatian steppe-coastal ancestry & facial morphs (`asian: [0.48, 0.78]`,
        high cheekbones, epicanthic eyefold) paired with a wide spectrum of hair colors (jet black,
        espresso, chestnut, copper-auburn, flame-red, golden-amber, honey-blonde, pale flaxen).
  - Matches & equips ALL **16 `msh_yonni_*` arms** from `yonni_spear_queen_arms_manifest.json`
    (`msh_yonni_hook_glaive`, `msh_yonni_trident`, `msh_yonni_spike_spear`, `msh_yonni_crescent_spear`,
    `msh_yonni_leaf_spear`, `msh_yonni_staff`, `msh_yonni_curved_sabre`, `msh_yonni_scabbard`,
    `msh_yonni_dagger`, `msh_yonni_chakram`, `msh_yonni_bow`, `msh_yonni_round_shield`,
    `msh_yonni_oval_shield`, `msh_yonni_rectangular_shield`, `msh_yonni_buckler_shield`,
    `msh_yonni_tower_shield`).

Visual & Material Canon (`yonni_spear_queens_arsenal_verified.png` + `kits/yonni/README.md` + `CROOK-RIA-SCOPE.md`):
  - Starry midnight-cobalt lacquer (`#14296c`), radiant solar-crimson lacquer (`#b51a24`), burnished
    solar-ray gold (`metal.gold`) & Sarmatian tin-bronze (`metal.bronze` / `metal.bronze.verdigris`).
  - Sculpted 3D cabochon emerald-jade (`#1b9450`) & cabochon crimson-ruby (`#c9162a`) inlays.
  - Shroud-Ant (*Khrōma-Mīra*) bronze-iridescent chitin (`chitin.shroudant.bronze`) + Sarmatian
    leaf-scale hauberks (`armor.scale.squamata`, `patterns/yonni/dyad-bronze-slate-scale`,
    `loni-amber-brocade`, `sister-cup-kilim`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/yonni_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import gc
import json
import math
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image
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

import compiler as _compiler
from compiler import (
    _sobel_height_to_normal,
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, COTTON, WOOL, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf

CULTURE_ID = "yonni"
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
# 1. YONNI SPEAR-QUEENS (`yon_*`) CELESTIAL PALETTE & PATTERN BINDINGS
# ===========================================================================================================
YON_PALETTE_HEX: Dict[str, str] = {
    "yon_midnight_cobalt": "#14296c",  # Starry midnight-cobalt shield/glaive lacquer
    "yon_star_lapis":      "#1e3d96",  # Brighter celestial cobalt highlight
    "yon_abyssal_indigo":  "#0d1942",  # Deep night-sky border lacquer
    "yon_solar_gold":      "#dfb03c",  # Burnished 16-ray solar gold (`metal.gold`)
    "yon_sun_bronze":      "#b98234",  # Sarmatian forged tin-bronze (`metal.bronze`)
    "yon_verdigris":       "#4c826e",  # Coastal squall-patinated bronze (`metal.bronze.verdigris`)
    "yon_slate_scale":     "#515f6e",  # Scoured-Hills slate-blue leaf-scale
    "yon_solar_crimson":   "#b51a24",  # Radiant rising-sun shield/haft crimson
    "yon_ruby_cabochon":   "#d1152c",  # Polished crimson-ruby cabochon inlay
    "yon_emerald_jade":    "#1b9450",  # Polished emerald-jade cabochon inlay
    "yon_emerald_deep":    "#116336",  # Shadowed emerald riser/collar green
    "yon_shroud_chitin":   "#78532a",  # Khrōma-Mīra Shroud-Ant bronze-iridescent chitin
    "yon_chitin_irid":     "#586938",  # Iridescent green-bronze chitin sheen
    "yon_sealime_cream":   "#ebe2cf",  # Crushed-shell hydraulic sea-lime & wave-crest cream
    "yon_amber_brocade":   "#cc8a28",  # Lōni-Bōrna amber-gold brocade
    "yon_dark_leather":    "#261c17",  # Oiled coastal ironwood / oxhide
    "yon_saddle_tan":      "#6d4b31",  # Cuir-bouilli backing strap leather
}

YON_DISK_PATTERNS: Dict[str, str] = {
    "yon_dyad_scale":     "yonni/dyad-bronze-slate-scale",
    "yon_amber_broc":     "yonni/loni-amber-brocade",
    "yon_sister_kilim":   "yonni/sister-cup-kilim",
    "yon_sunray_med":     "common/medallion-sunray",
    "yon_star_lapis_pat": "common/mosaic-star-lapis",
}

_YON_PROC_PBR: Dict[str, Dict[str, np.ndarray]] = {}
_YON_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _build_procedural_celestial_patterns(size: int = 512) -> Dict[str, Dict[str, np.ndarray]]:
    """Synthesize 512x512 Starry Midnight-Cobalt Wave & Solar-Crimson 16-Ray Sunburst PBR sheets
    matching `yonni_spear_queens_arsenal_verified.png` (`msh_yonni_tower_shield`, `oval_shield`, `crescent_spear`)."""
    if _YON_PROC_PBR:
        return _YON_PROC_PBR

    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    u = xx / float(size)
    v = yy / float(size)

    cobalt = np.array(srgb_hex_to_lin("#14296c"), dtype=np.float32)
    lapis = np.array(srgb_hex_to_lin("#1e3d96"), dtype=np.float32)
    gold = np.array(srgb_hex_to_lin("#dfb03c"), dtype=np.float32)
    cream = np.array(srgb_hex_to_lin("#ebe2cf"), dtype=np.float32)
    crimson = np.array(srgb_hex_to_lin("#b51a24"), dtype=np.float32)
    crimson_dk = np.array(srgb_hex_to_lin("#7c0f18"), dtype=np.float32)
    emerald = np.array(srgb_hex_to_lin("#1b9450"), dtype=np.float32)

    # --- Sheet A: `yonni/starry-cobalt-wave` (Midnight-cobalt lacquer + gold compass-stars + sea-wave crests) ---
    alb_a = np.broadcast_to(cobalt, (size, size, 3)).copy()
    # Swirling lower sea-waves (v in 0.58..0.92)
    wave_y1 = 0.72 + 0.055 * np.sin(2.0 * math.pi * u * 3.0)
    wave_y2 = 0.83 + 0.045 * np.cos(2.0 * math.pi * u * 4.0 + 0.8)
    in_lapis = (v > wave_y1 - 0.06) & (v < 0.94)
    foam1 = np.abs(v - wave_y1) <= 0.014
    foam2 = np.abs(v - wave_y2) <= 0.012
    alb_a = np.where(in_lapis[..., None], lapis, alb_a)
    alb_a = np.where((foam1 | foam2)[..., None], cream, alb_a)

    # Tiled 8-ray gold compass stars across upper sky field (3x2 grid)
    su = ((u * 3.0) % 1.0) - 0.5
    sv = ((v * 2.0) % 1.0) - 0.5
    sr = np.hypot(su, sv)
    sang = np.arctan2(sv, su)
    ray4 = (sr < 0.24) & (np.abs(np.sin(2.0 * sang)) < 0.16 * (1.0 - sr / 0.26))
    ray8 = (sr < 0.15) & (np.abs(np.sin(4.0 * sang)) < 0.20 * (1.0 - sr / 0.17))
    star_mask = (ray4 | ray8 | (sr < 0.038)) & (v < 0.68)
    gem_core = (sr < 0.020) & (v < 0.68)
    # Top & bottom burnished gold border fillets with emerald cabochon dots
    gold_trim = (v < 0.045) | (v > 0.955) | (np.abs(v - 0.68) < 0.012)
    em_dots = ((v < 0.045) | (v > 0.955)) & (np.hypot(((u * 8.0) % 1.0) - 0.5, (np.where(v < 0.5, v / 0.045, (1.0 - v) / 0.045)) - 0.5) < 0.22)

    alb_a = np.where(star_mask[..., None], gold, alb_a)
    alb_a = np.where(gold_trim[..., None], gold, alb_a)
    alb_a = np.where((gem_core | em_dots)[..., None], emerald, alb_a)

    hgt_a = 0.45 * star_mask.astype(np.float32) + 0.32 * (foam1 | foam2).astype(np.float32) + 0.50 * gold_trim.astype(np.float32) + 0.60 * (gem_core | em_dots).astype(np.float32)
    nrm_a = _sobel_height_to_normal(hgt_a, strength=2.4)
    rgh_a = np.where(star_mask | gold_trim, 0.24, 0.20).astype(np.float32)

    # --- Sheet B: `yonni/solar-crimson-sunburst` (Crimson sun-field + 16-ray gold solar burst + cobalt wave border) ---
    alb_b = np.broadcast_to(crimson, (size, size, 3)).copy()
    cu = ((u * 2.0) % 1.0) - 0.5
    cv = ((v * 2.0) % 1.0) - 0.5
    cr = np.hypot(cu, cv)
    cang = np.arctan2(cv, cu)
    # 16-ray solar burst
    sun_rays = (cr < 0.42) & (np.cos(16.0 * cang) > (0.35 + 0.55 * (cr / 0.42)))
    sun_disc = cr < 0.12
    ruby_heart = cr < 0.055
    cobalt_frame = (np.abs(cu) > 0.44) | (np.abs(cv) > 0.44)
    gold_bezel = ((np.abs(cu) > 0.41) & ~cobalt_frame) | ((np.abs(cv) > 0.41) & ~cobalt_frame) | ((cr >= 0.115) & (cr <= 0.135))

    alb_b = np.where((cr > 0.28)[..., None], crimson_dk * 0.45 + crimson * 0.55, alb_b)
    alb_b = np.where((sun_rays | sun_disc | gold_bezel)[..., None], gold, alb_b)
    alb_b = np.where(ruby_heart[..., None], crimson * 1.15, alb_b)
    alb_b = np.where(cobalt_frame[..., None], cobalt, alb_b)
    alb_b = np.clip(alb_b, 0.0, 1.0)

    hgt_b = 0.48 * (sun_rays | sun_disc | gold_bezel).astype(np.float32) + 0.65 * ruby_heart.astype(np.float32) - 0.15 * cobalt_frame.astype(np.float32)
    nrm_b = _sobel_height_to_normal(hgt_b, strength=2.5)
    rgh_b = np.where(sun_rays | sun_disc | gold_bezel, 0.22, 0.26).astype(np.float32)

    _YON_PROC_PBR["yonni/starry-cobalt-wave"] = {"albedo_lin": alb_a, "normal_xyz": nrm_a, "roughness": rgh_a}
    _YON_PROC_PBR["yonni/solar-crimson-sunburst"] = {"albedo_lin": alb_b, "normal_xyz": nrm_b, "roughness": rgh_b}
    return _YON_PROC_PBR


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


_ORIG_LOAD_PATTERN_PBR = _compiler.load_pattern_pbr


def _yon_load_pattern_pbr(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
    proc = _build_procedural_celestial_patterns(512)
    if rel_path in proc:
        src = proc[rel_path]
        if size == 512:
            return src
        alb_u8 = np.rint(np.clip(src["albedo_lin"], 0.0, 1.0) * 255.0).astype(np.uint8)
        alb_r = np.asarray(Image.fromarray(alb_u8).resize((size, size), Image.BILINEAR), dtype=np.float32) / 255.0
        n_u8 = np.rint((src["normal_xyz"] * 0.5 + 0.5) * 255.0).astype(np.uint8)
        n_r = np.asarray(Image.fromarray(n_u8).resize((size, size), Image.BILINEAR), dtype=np.float32) / 255.0 * 2.0 - 1.0
        n_r /= np.maximum(np.linalg.norm(n_r, axis=-1, keepdims=True), 1e-6)
        r_u8 = np.rint(np.clip(src["roughness"], 0.0, 1.0) * 255.0).astype(np.uint8)
        r_r = np.asarray(Image.fromarray(r_u8).resize((size, size), Image.BILINEAR), dtype=np.float32) / 255.0
        return {"albedo_lin": alb_r, "normal_xyz": n_r, "roughness": r_r}
    return _ORIG_LOAD_PATTERN_PBR(rel_path, size=size)


def _sample_yon_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.22) -> np.ndarray:
    if key not in _YON_MOTIF_CACHE:
        proc = _build_procedural_celestial_patterns(512)
        if key == "yon_starry_wave":
            _YON_MOTIF_CACHE[key] = proc["yonni/starry-cobalt-wave"]["albedo_lin"]
        elif key == "yon_sunburst":
            _YON_MOTIF_CACHE[key] = proc["yonni/solar-crimson-sunburst"]["albedo_lin"]
        else:
            rel = YON_DISK_PATTERNS[key]
            ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
            assert ap is not None, f"Missing pattern {rel}"
            px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
            _YON_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _YON_MOTIF_CACHE[key]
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


@contextmanager
def yonni_motif_scope():
    for k, rel in YON_DISK_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing disk pattern {rel} for {k}")
    _build_procedural_celestial_patterns(512)
    register_palette(YON_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in ("yon_starry_wave", "yon_sunburst") or base in YON_DISK_PATTERNS:
            return _sample_yon_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    _compiler.load_pattern_pbr = _yon_load_pattern_pbr
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        _compiler.load_pattern_pbr = orig_pat_loader


# ===========================================================================================================
# 2. ZERO-CLIPPING / ZERO-FLOATING GEOMETRY & PBR HELPERS (`garments-and-armor.md`)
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


def _yon_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14, n: int = 28) -> List[Part]:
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


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.090, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.122), paint, drop=min(float(drop), 0.102),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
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


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.056, clearance: float = 0.0098) -> Part:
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


def _gem_sun_pectoral(name: str, z_pos: float, radius: float, gold_paint: Any, gem_paint: Any, host_parts: Any, x_off: float = 0.0) -> List[Part]:
    """3D burnished solar-gold bezel disc + raised cabochon emerald-jade or crimson-ruby gem (`+4 mm` sternal snap)."""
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
    bezel = rosette(f"{name}_bezel", p_ctr, n_out, side_v, float(radius), gold_paint, n=16, thick=0.010)
    gem = rosette(f"{name}_cabochon", p_ctr + n_out * 0.005, n_out, side_v, float(radius) * 0.48, gem_paint, n=12, thick=0.009)
    for pt in (bezel, gem):
        pt.role = "band"
        pt.no_conform = True
    _tag_pbr(bezel, metallic=0.95, roughness=0.22)
    _tag_pbr(gem, metallic=0.04, roughness=0.14)
    return [bezel, gem]


def _head_star_cabochon(gid: str, host_band_or_bowl: Part, gold_paint: Any, gem_paint: Any) -> List[Part]:
    """3D sagittal solar-star brow emblem + emerald/ruby cabochon seated cleanly on headband or helmet."""
    _, fwd, rgt, up, _, _, _, _ = pf._skull_basis()
    pts_h = host_band_or_bowl.P.reshape(-1, 3)
    best_i = int(np.argmax(pts_h @ fwd))
    p_brow = pts_h[best_i].copy() + fwd * 0.004 + up * 0.004
    star = rosette(f"{gid}_brow_star", p_brow, fwd, rgt, radius=0.022, paint=gold_paint, n=16, thick=0.008, rigid_joint="Head")
    gem = rosette(f"{gid}_brow_gem", p_brow + fwd * 0.005, fwd, rgt, radius=0.010, paint=gem_paint, n=12, thick=0.007, rigid_joint="Head")
    _tag_pbr(star, metallic=0.96, roughness=0.20)
    _tag_pbr(gem, metallic=0.04, roughness=0.14)
    return [star, gem]


def _yon_cuff_wraps(gid: str, paint: Any, f0: float = 0.48, f1: float = 0.95, add_bangles: bool = False, bangle_paint: Any = None) -> List[Part]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=f0, f1=f1,
                     ease=0.0085, flare=0.003, rows=9, n=28)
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
        if add_bangles and bangle_paint is not None:
            for kb, fb in enumerate((0.66, 0.83)):
                bg = sleeve(f"{gid}_bangle{kb}_{side[0]}", side, bangle_paint, f0=fb - 0.04, f1=fb + 0.04,
                            ease=0.0162, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                _tag_pbr(bg, metallic=0.94, roughness=0.22)
                out.append(bg)
    return out


def _yon_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.006, cuff: Optional[float] = None) -> List[Part]:
    cuff_use = (core.ANKLE + 0.026) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _yon_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.38, ease_top: float = 0.0090) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0005)
    return bt


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0180,
    rows: int = 16,
    n: int = 40,
) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0165)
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
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190)
                pt = c_sph + u_sph * (rs_base + clr_s)
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _scapula_war_cape(gid: str, paint: Any, z_hem: Optional[float] = None) -> Part:
    """Gate 5B/5D clean pure-cloth dorsal cape (`closed=False`, zero rigid subparts, monotonic posterior slope)."""
    zt = core.SHOULDER - 0.006
    zb = (core.CROTCH - 0.04) if z_hem is None else float(z_hem)
    R_c, C_c = 14, 19
    Q = np.zeros((R_c, C_c, 3), dtype=np.float64)
    y_prev_mid = -999.0
    for ri in range(R_c):
        v = ri / float(R_c - 1)
        zz = zt * (1.0 - v) + zb * v
        hw = 0.145 + 0.095 * (v ** 0.90)
        xs = np.linspace(-hw, hw, C_c)
        ro_mid = np.array([0.0, 0.36, min(zz, core.TOP - 0.02)], dtype=np.float64)
        hd_mid = first_hit(ro_mid, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
        y_skin_m = (0.36 - float(hd_mid)) if hd_mid is not None else 0.105
        y_base = max(y_prev_mid + 0.0025, y_skin_m + 0.018 + 0.058 * (v ** 1.15))
        y_prev_mid = y_base
        for cj, xx in enumerate(xs):
            u_x = xx / max(hw, 1e-4)
            pleat = 0.0035 * math.cos(u_x * 4.0 * math.pi) * min(1.0, v * 2.0)
            wrap_y = -0.016 * (u_x * u_x) * (1.0 - 0.55 * v)
            Q[ri, cj] = [xx, y_base + wrap_y + pleat, zz]
    cp = Part(f"{gid}_cape", Q, False, ["body"] * R_c, paint, role="drape")
    cp.no_conform = True
    return cp


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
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


def _mount_blob_on_pad(
    name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0028
) -> Tuple[Part, np.ndarray]:
    c = np.array([
        float(p_mount[0]) + float(dx),
        float(p_mount[1]) + 0.125 * float(size[1]) - float(sink),
        float(p_mount[2]) + float(dz),
    ], dtype=np.float64)
    pt = blob(name, c, size, paint, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _yon_compile(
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
    ckpt_env = os.environ.get("KRATOR_GNAT_CHECKPOINT", "")
    ckpt_key = f"{core.BODY_ID}:{gid}"
    if ckpt_env and Path(ckpt_env).is_file():
        try:
            ck_map = json.loads(Path(ckpt_env).read_text(encoding="utf-8"))
            if ckpt_key in ck_map:
                cached_ent = ck_map[ckpt_key]
                glb_p = GODOT_CHAR_DIR / cached_ent["glb"]
                if glb_p.is_file() and glb_p.with_suffix(".gshapes.bin").is_file():
                    return cached_ent
        except Exception:
            pass

    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d

    ent: Optional[Dict[str, Any]] = None
    for attempt in range(8):
        try:
            ent = compile_godot_garment(
                gid=gid,
                label=label,
                slot=slot,
                parts=flat_pts,
                culture=CULTURE_ID,
                covers_hair=covers_hair,
                covers_face=covers_face,
                legged=legged,
                open_torso=open_torso,
            )
            break
        except MemoryError:
            _compiler._PATTERN_PBR_CACHE.clear()
            _compiler._LIB_PBR_CACHE.clear()
            gc.collect()
            if attempt == 7:
                raise
            time.sleep(2.5 + attempt * 1.5)
        finally:
            for ext in (".glb", ".morph.bin"):
                tmp_p = core.ROOT / "pieces" / core.BODY_ID / f"{gid}{ext}"
                if tmp_p.exists():
                    tmp_p.unlink()
    assert ent is not None
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    if len(_compiler._LIB_PBR_CACHE) > 12:
        _compiler._LIB_PBR_CACHE.clear()
    gc.collect()
    if ckpt_env:
        ck_p = Path(ckpt_env)
        ck_map = json.loads(ck_p.read_text(encoding="utf-8")) if ck_p.is_file() else {}
        ck_map[ckpt_key] = ent
        ck_p.write_text(json.dumps(ck_map), encoding="utf-8")
    return ent


# ===========================================================================================================
# 3. TWELVE SYMMETRIC M+F TIERS (`144` GARMENTS `yon_{m,f}_*`) EQUIPPING ALL 16 `msh_yonni_*` ARMS
# ===========================================================================================================
YONNI_TIERS: List[List[Any]] = [
    ["khardha_hearth_weaver",       0.12],
    ["shroudhills_ant_warden",      0.11],
    ["celestial_bow_huntress",      0.10],
    ["chakram_wave_skirmisher",     0.09],
    ["loni_borna_temple_seer",      0.07],
    ["sun_sabre_scabbard_envoy",    0.08],
    ["trident_reef_champion",       0.09],
    ["twin_born_hook_halberdier",   0.08],
    ["crescent_moon_glaive_warden", 0.08],
    ["leaf_spear_sun_captain",      0.07],
    ["solar_sabre_matriarch",       0.06],
    ["sfira_kande_spear_queen",     0.05],
]

YONNI_TIER_LABELS: Dict[str, str] = {
    "khardha_hearth_weaver":       "Khārdha-Kandē Sea-Lime Rotunda Sister-Kilim Weaver",
    "shroudhills_ant_warden":      "Shrūda-Khīltae Shroud-Ant Chitin Canopy Warden",
    "celestial_bow_huntress":      "Scoured-Hills Emerald-Riser Recurve Bow Huntress",
    "chakram_wave_skirmisher":     "Four-Ruby War Chakram & Sea-Wave Shield Skirmisher",
    "loni_borna_temple_seer":      "Lōni-Bōrna Golden-Dome Seer & Twin-Emerald Staff Lector",
    "sun_sabre_scabbard_envoy":    "Farport-Coast Sun-Sabre & Starry-Scabbard Galley Envoy",
    "trident_reef_champion":       "Coastal Raid-Cove Emerald Trident & Eclipse-Shield Champion",
    "twin_born_hook_halberdier":   "Tvīn-Sisītae Dyad Star-and-Emerald Hook-Glaive Halberdier",
    "crescent_moon_glaive_warden": "Starry-Moon Crescent Glaive Cliff-Viaduct Warden",
    "leaf_spear_sun_captain":      "Twin-Born Leaf-Spear & 16-Ray Sun-Boss Captain",
    "solar_sabre_matriarch":       "Sun-Guard Sabre & Compass-Star Buckler Matriarch",
    "sfira_kande_spear_queen":     "Dual-Throne Sfīra-Kandē Citadel Spear-Queen",
}


def build_yonni_for_sex(sex: str) -> List[Dict[str, Any]]:
    entries: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, left_h, _, _, _, _, _ = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -left_h
    h_span = max(0.16, float(b_h[2] - a_h[2]))

    # Canonical celestial, Sarmatian-scale & Shroud-Ant chitin paints
    p_gold = P("yon_solar_gold", 0.02, fabric="metal.gold")
    p_bronze = P("yon_sun_bronze", 0.03, fabric="metal.bronze")
    p_verdigris = P("yon_verdigris", 0.04, fabric="metal.bronze.verdigris")
    p_emerald = P("yon_emerald_jade", 0.01, fabric="stone.ammolite.opalshell")
    p_ruby = P("yon_ruby_cabochon", 0.01, fabric="beads.glass")
    p_chitin = leathery(P("yon_shroud_chitin", 0.03, [
        B("bottom", 0.0, 0.18, "solid", "yon_chitin_irid"),
    ], fabric="chitin.shroudant.bronze"))
    p_cobalt_lac = P("yon_midnight_cobalt", 0.02, [
        B("bottom", 0.0, 0.22, "yon_starry_wave", "yon_solar_gold", "yon_midnight_cobalt", 0.16),
    ], [PN(0.12, 0.90, "yon_starry_wave", "yon_solar_gold", "yon_midnight_cobalt", 0.22)], fabric="armor.lamellar.urushi")
    p_crimson_sun = P("yon_solar_crimson", 0.02, [
        B("bottom", 0.0, 0.20, "yon_sunburst", "yon_solar_gold", "yon_solar_crimson", 0.16),
    ], [PN(0.15, 0.88, "yon_sunburst", "yon_solar_gold", "yon_solar_crimson", 0.22)], fabric="cloth.brocade.damask")
    p_dyad_scale = P("yon_sun_bronze", 0.03, [], [
        PN(0.0, 1.0, "yon_dyad_scale", "yon_solar_gold", "yon_slate_scale", 0.22),
    ], fabric="armor.scale.squamata")
    p_sister_kilim = P("yon_sealime_cream", 0.04, [
        B("bottom", 0.0, 0.22, "yon_sister_kilim", "yon_solar_crimson", "yon_midnight_cobalt", 0.16),
    ], [PN(0.15, 0.90, "yon_sister_kilim", "yon_midnight_cobalt", "yon_sealime_cream", 0.22)], fabric="cloth.wool.fulled")
    p_amber_broc = P("yon_sealime_cream", 0.03, [
        B("bottom", 0.0, 0.22, "yon_amber_broc", "yon_solar_gold", "yon_slate_scale", 0.16),
    ], [PN(0.12, 0.92, "yon_amber_broc", "yon_amber_brocade", "yon_sealime_cream", 0.22)], fabric="cloth.brocade.damask")
    p_dark_l = leathery(P("yon_dark_leather", 0.04, fabric="leather.polished"))
    p_sadd_l = leathery(P("yon_saddle_tan", 0.04, fabric="leather.cuir_bouilli"))
    p_crimson_plume = P("yon_solar_crimson", 0.03, [B("top", 0.0, 0.24, "solid", "yon_solar_gold")], fabric=WOOL)

    # ===================================================================================================
    # TIER 1: `khardha_hearth_weaver` (0.12) — `msh_yonni_dagger`
    # ===================================================================================================
    y1_hb = crown_band(f"yon_{sex}_hearth_diadem", p_sister_kilim, f0=0.62, f1=0.77, ease=0.0185, flare=0.006, rows=5, n=42)
    _tag_pbr(y1_hb, pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.76)
    y1_gem = _head_star_cabochon(f"yon_{sex}_hearth", y1_hb, p_bronze, p_ruby)
    entries.append(_yon_compile(f"yon_{sex}_sister_kilim_diadem", "Sister-Cup Kilim & Ruby-Star Hearth Headband", "head",
                                [y1_hb, *y1_gem], covers_hair=False))

    y1_tunic = torso_tube(f"yon_{sex}_hearth_tunic_tr", core.WAIST - 0.054, core.TOP - 0.004, ease=0.023,
                          paint=p_sister_kilim, n=48, rows=18)
    _tag_pbr(y1_tunic, pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.72)
    y1_slv = _yon_sleeves(f"yon_{sex}_khardha_kilim_tunic", P("yon_sealime_cream", 0.04, fabric=COTTON), f_end=0.52, rows=10)
    _pre_expand_trunk_for_sleeves(y1_tunic, y1_slv)
    y1_yoke = _proud_shawl(f"yon_{sex}_khardha_yoke", 0.112, p_amber_broc, [y1_tunic], drop=0.088)
    _tag_pbr(y1_yoke, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.70)
    y1_belt = _proud_belt(f"yon_{sex}_khardha_belt", core.WAIST - 0.045, core.WAIST + 0.026, p_crimson_sun, [y1_tunic, y1_yoke])
    y1_pec = _gem_sun_pectoral(f"yon_{sex}_khardha_clasp", float(y1_belt.P[:, :, 2].mean()), 0.022, p_bronze, p_ruby, [y1_belt])
    entries.append(_yon_compile(f"yon_{sex}_khardha_kilim_tunic", "Khārdha-Kandē Sister-Cup Kilim Tunic & Ruby Clasp", "torso",
                                [y1_tunic, stand_collar(f"yon_{sex}_khardha_kilim_tunic", p_crimson_sun, high=0.026), *y1_slv, y1_yoke, y1_belt, *y1_pec]))

    y1_glv = _yon_cuff_wraps(f"yon_{sex}_hearth_bangle_cuffs", p_sister_kilim, f0=0.50, f1=0.94, add_bangles=True, bangle_paint=p_bronze)
    _tag_pbr(y1_glv[0], pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.70)
    entries.append(_yon_compile(f"yon_{sex}_hearth_bangle_cuffs", "Sister-Kilim Cuffs & Twin Bronze Hearth Bangles", "gloves", y1_glv))

    y1_skirt = pf.forged_pteruges_skirt(f"yon_{sex}_sister_cup_skirt", p_sister_kilim, P("yon_abyssal_indigo", 0.04, fabric=WOOL),
                                        metal_trim_paint=p_bronze, z_bot=core.KNEE - 0.015, n_straps=18, with_tassets=False)
    for pt in y1_skirt:
        pt.paint = p_sister_kilim if "pteruges" in pt.name else P("yon_abyssal_indigo", 0.04, fabric=WOOL)
    _tag_pbr(y1_skirt[-1], pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.76, metallic=0.0, roughness=0.80)
    entries.append(_yon_compile(f"yon_{sex}_sister_cup_skirt", "Pleated Sister-Cup Twin-Star Kilim Skirt", "legs", y1_skirt, legged=True))

    y1_ft = _yon_boots(f"yon_{sex}_sealime_rotunda_boots", p_dark_l, p_sadd_l, cuff_paint=p_sister_kilim, top=0.36)
    _tag_pbr(y1_ft, pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.45)
    entries.append(_yon_compile(f"yon_{sex}_sealime_rotunda_boots", "Kilim-Cuffed Coastal Leather Rotunda Boots", "feet", y1_ft))

    y1_pad, y1_anc = _dorsal_pad(f"yon_{sex}_twin_cup_loom_pack", p_sister_kilim, size=(0.18, 0.040, 0.22), host_torso=y1_tunic)
    y1_roll = tube(f"yon_{sex}_kilim_roll", [y1_anc + np.array([-0.14, 0.030, 0.05]), y1_anc + np.array([0.14, 0.030, 0.05])],
                   0.044, p_amber_broc, n=16, rigid_joint="Spine2")
    _tag_pbr(y1_pad, pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.72)
    _tag_pbr(y1_roll, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.76)
    entries.append(_yon_compile(f"yon_{sex}_twin_cup_loom_pack", "Rolled Amber-Brocade & Sister-Cup Loom Bundle", "back",
                                _lock_dorsal([*y1_pad, y1_roll])))

    # ===================================================================================================
    # TIER 2: `shroudhills_ant_warden` (0.11) — `msh_yonni_dagger` + `msh_yonni_buckler_shield`
    # ===================================================================================================
    y2_helm = pf.forged_galea(f"yon_{sex}_shroudant_chitin_casque", p_chitin, p_bronze,
                              cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    for pt in y2_helm:
        if "bowl" in pt.name or "cheek" in pt.name or "neckguard" in pt.name:
            pt.paint = p_chitin
            _tag_pbr(pt, metallic=0.0, roughness=0.25, relief="salamander_scute")
    y2_gem = _head_star_cabochon(f"yon_{sex}_ant_warden", y2_helm[1], p_bronze, p_emerald)
    entries.append(_yon_compile(f"yon_{sex}_shroudant_chitin_casque", "Khrōma-Mīra Bronze-Chitin Canopy Casque", "head",
                                [*y2_helm, *y2_gem], covers_hair=True))

    y2_cuir, y2_ov_fn = pf.forged_cuirass(f"yon_{sex}_shroudant_jerkin", p_chitin, trim_paint=p_bronze, style="ancient_hex", ease=0.024)
    y2_cuir.paint = p_chitin
    _tag_pbr(y2_cuir, metallic=0.0, roughness=0.25, relief="salamander_scute")
    y2_slv = _yon_sleeves(f"yon_{sex}_shroudant_chitin_jerkin", P("yon_emerald_deep", 0.04, fabric="cloth.canvas.oiled"))
    _pre_expand_trunk_for_sleeves(y2_cuir, y2_slv)
    y2_ov = y2_ov_fn(y2_cuir)
    y2_pauld = pf.forged_pauldrons(f"yon_{sex}_shroudant_pauld", p_chitin, trim_paint=p_bronze, lames=3, haute_piece=False)
    for pt in y2_pauld:
        pt.paint = p_chitin
        _tag_pbr(pt, metallic=0.0, roughness=0.25, relief="salamander_scute")
    y2_belt = _proud_belt(f"yon_{sex}_shroudant_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_bronze, [y2_cuir])
    y2_pec = _gem_sun_pectoral(f"yon_{sex}_shroudant_gem", 0.58 * core.TOP + 0.42 * core.WAIST, 0.030, p_bronze, p_emerald, [y2_cuir])
    entries.append(_yon_compile(f"yon_{sex}_shroudant_chitin_jerkin", "Iridescent Shroud-Ant Chitin Carapace & Emerald Boss", "torso",
                                [y2_cuir, *y2_ov, stand_collar(f"yon_{sex}_shroudant_chitin_jerkin", p_bronze, high=0.028), *y2_slv, *y2_pauld, y2_belt, *y2_pec]))

    y2_glv = pf.forged_vambraces(f"yon_{sex}_shroudant_vambraces", p_chitin, trim_paint=p_bronze, couter=True)
    for pt in y2_glv:
        if "couter" not in pt.name:
            pt.paint = p_chitin
            _tag_pbr(pt, metallic=0.0, roughness=0.25, relief="salamander_scute")
    entries.append(_yon_compile(f"yon_{sex}_shroudant_vambraces", "Shroud-Ant Chitin & Bronze Canopy Vambraces", "gloves", y2_glv))

    y2_sub = _yon_trousers(f"yon_{sex}_shroudant_cuisses", P("yon_abyssal_indigo", 0.04, fabric="cloth.canvas.oiled"), bag=0.006)
    y2_tas = pf.forged_tassets(f"yon_{sex}_shroudant_cuisses", p_chitin, trim_paint=p_bronze, lames=3, ease=0.026)
    for pt in y2_tas:
        pt.paint = p_chitin
        _tag_pbr(pt, metallic=0.0, roughness=0.25, relief="salamander_scute")
    entries.append(_yon_compile(f"yon_{sex}_shroudant_cuisses", "Oiled Canopy Breeches & Shroud-Ant Chitin Tassets", "legs",
                                [*y2_sub, *y2_tas], legged=True))

    y2_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_shroudant_greaves", p_chitin, trim_paint=p_bronze,
                                           boot_leather_paint=p_dark_l, poleyn=True, sabatons=False)
    for pt in y2_ft:
        if "greave" in pt.name:
            pt.paint = p_chitin
            _tag_pbr(pt, metallic=0.0, roughness=0.25, relief="salamander_scute")
    entries.append(_yon_compile(f"yon_{sex}_shroudant_greaves", "Shroud-Ant Chitin Shin-Greaves & Crag Boots", "feet", y2_ft))

    y2_pad, y2_anc = _dorsal_pad(f"yon_{sex}_smudge_myrtle_censer", p_chitin, size=(0.18, 0.040, 0.22), host_torso=y2_cuir)
    y2_censer, _ = _mount_blob_on_pad(f"yon_{sex}_myrtle_pot", y2_anc, dz=0.02, dx=-0.042, size=(0.11, 0.085, 0.16), paint=p_verdigris)
    y2_pouch, _ = _dorsal_box(f"yon_{sex}_saltpeter_case", y2_anc, dz=-0.03, dx=0.048, width=0.095, height=0.17, depth=0.065, paint=p_chitin)
    entries.append(_yon_compile(f"yon_{sex}_smudge_myrtle_censer", "Bronze Smudge-Myrtle Censer & Chitin Saltpeter Case", "back",
                                _lock_dorsal([*y2_pad, y2_censer, y2_pouch])))

    # ===================================================================================================
    # TIER 3: `celestial_bow_huntress` (0.10) — `msh_yonni_bow`
    # ===================================================================================================
    y3_cap = _spherical_skull_dome(f"yon_{sex}_archer_cobalt_cap", p_cobalt_lac, f_brow=0.65, f_low=0.02, ease=0.0175, crown_lift=0.018)
    _tag_pbr(y3_cap, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.80)
    y3_rim = crown_band(f"yon_{sex}_archer_gold_rim", p_gold, f0=0.63, f1=0.70, ease=0.0210, flare=0.005, rows=4, n=42)
    y3_gem = _head_star_cabochon(f"yon_{sex}_archer", y3_rim, p_gold, p_emerald)
    entries.append(_yon_compile(f"yon_{sex}_emerald_archer_cap", "Starry-Cobalt & Emerald-Star Huntress Skullcap", "head",
                                [y3_cap, y3_rim, *y3_gem], covers_hair=True))

    y3_brig = torso_tube(f"yon_{sex}_archer_scale_tr", core.WAIST - 0.052, core.TOP - 0.004, ease=0.024,
                         paint=p_dyad_scale, n=48, rows=18)
    _tag_pbr(y3_brig, pattern="yonni/dyad-bronze-slate-scale", pat_albedo_mix=0.78, metallic=0.55, roughness=0.38)
    y3_slv = _yon_sleeves(f"yon_{sex}_celestial_bow_brigandine", p_cobalt_lac)
    _tag_pbr(y3_slv, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.72)
    _pre_expand_trunk_for_sleeves(y3_brig, y3_slv)
    y3_baldric = _proud_crossed_sash(f"yon_{sex}_archer_baldric", p_gold, [y3_brig], width=0.048)
    y3_belt = _proud_belt(f"yon_{sex}_archer_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_cobalt_lac, [y3_brig, y3_baldric])
    _tag_pbr(y3_belt, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.78)
    y3_pec = _gem_sun_pectoral(f"yon_{sex}_archer_emerald", 0.60 * core.TOP + 0.40 * core.WAIST, 0.032, p_gold, p_emerald, [y3_brig, y3_baldric])
    entries.append(_yon_compile(f"yon_{sex}_celestial_bow_brigandine", "Dyad Leaf-Scale & Emerald-Star Huntress Brigandine", "torso",
                                [y3_brig, stand_collar(f"yon_{sex}_celestial_bow_brigandine", p_gold, high=0.026), *y3_slv, y3_baldric, y3_belt, *y3_pec]))

    y3_glv = pf.forged_vambraces(f"yon_{sex}_emerald_archer_bracers", p_cobalt_lac, trim_paint=p_gold, couter=False)
    for pt in y3_glv:
        pt.paint = p_cobalt_lac
        _tag_pbr(pt, metallic=0.10, roughness=0.22, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.78)
    entries.append(_yon_compile(f"yon_{sex}_emerald_archer_bracers", "Starry-Cobalt & Gold Recurve Shooting Bracers", "gloves", y3_glv))

    y3_legs = _yon_trousers(f"yon_{sex}_scoured_riding_trews", p_sister_kilim, bag=0.007)
    _tag_pbr(y3_legs, pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.62)
    entries.append(_yon_compile(f"yon_{sex}_scoured_riding_trews", "Sister-Kilim Scoured-Hills Huntress Trews", "legs", y3_legs, legged=True))

    y3_ft = _yon_boots(f"yon_{sex}_emerald_huntress_boots", p_dark_l, p_cobalt_lac, cuff_paint=p_gold, top=0.40)
    _tag_pbr(y3_ft, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.58)
    entries.append(_yon_compile(f"yon_{sex}_emerald_huntress_boots", "Gilt-Cuffed Starry-Cobalt Huntress Boots", "feet", y3_ft))

    y3_pad, y3_anc = _dorsal_pad(f"yon_{sex}_celestial_gorytos", p_cobalt_lac, size=(0.18, 0.040, 0.24), host_torso=y3_brig)
    y3_quiv = tube(f"yon_{sex}_gorytos_tube",
                   [y3_anc + np.array([-0.04, 0.028, -0.14]), y3_anc + np.array([0.05, 0.032, 0.16])],
                   [0.044, 0.050], p_cobalt_lac, n=16, rigid_joint="Spine2")
    _tag_pbr([*y3_pad, y3_quiv], pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.82)
    y3_qrim = tube(f"yon_{sex}_gorytos_gold_mouth",
                   [y3_anc + np.array([0.044, 0.031, 0.13]), y3_anc + np.array([0.052, 0.033, 0.165])],
                   [0.052, 0.054], p_gold, n=16, rigid_joint="Spine2")
    y3_arrs = [
        tube(f"yon_{sex}_gorytos_arr_{ka}",
             [y3_anc + np.array([0.035 + 0.014 * ka, 0.032, 0.15]), y3_anc + np.array([0.055 + 0.018 * ka, 0.038, 0.29])],
             [0.006, 0.010], p_crimson_plume, n=8, rigid_joint="Spine2")
        for ka in range(4)
    ]
    entries.append(_yon_compile(f"yon_{sex}_celestial_gorytos", "Starry-Cobalt & Gold Sarmatian Gorytos Quiver", "back",
                                _lock_dorsal([*y3_pad, y3_quiv, y3_qrim, *y3_arrs])))

    # ===================================================================================================
    # TIER 4: `chakram_wave_skirmisher` (0.09) — `msh_yonni_chakram` + `msh_yonni_rectangular_shield`
    # ===================================================================================================
    y4_hb = crown_band(f"yon_{sex}_chakram_diadem_bd", p_gold, f0=0.62, f1=0.73, ease=0.0195, flare=0.008, rows=5, n=42)
    _tag_pbr(y4_hb, metallic=0.95, roughness=0.22)
    y4_rubies = []
    for ci_r in (15, 19, 23, 27):
        p_rb = y4_hb.P[2, ci_r]
        out_rb = p_rb - (a_h + up_h * (0.67 * h_span))
        out_rb[2] = 0.0
        out_rb /= max(float(np.linalg.norm(out_rb)), 1e-6)
        sd_rb = np.cross(up_h, out_rb)
        sd_rb /= max(float(np.linalg.norm(sd_rb)), 1e-6)
        rb = rosette(f"yon_{sex}_diadem_ruby_{ci_r}", p_rb + out_rb * 0.004, out_rb, sd_rb, radius=0.010, paint=p_ruby, n=12, thick=0.007, rigid_joint="Head")
        _tag_pbr(rb, metallic=0.04, roughness=0.14)
        y4_rubies.append(rb)
    entries.append(_yon_compile(f"yon_{sex}_four_ruby_wave_diadem", "Four-Ruby Burnished Gold Skirmisher Diadem", "head",
                                [y4_hb, *y4_rubies], covers_hair=False))

    y4_cors = torso_tube(f"yon_{sex}_wave_corselet_tr", core.WAIST - 0.050, core.TOP - 0.004, ease=0.024,
                         paint=p_cobalt_lac, n=48, rows=18)
    _tag_pbr(y4_cors, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.82)
    y4_slv = _yon_sleeves(f"yon_{sex}_sea_wave_chakram_corselet", p_crimson_sun, f_end=0.46, rows=9)
    _tag_pbr(y4_slv, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.68)
    _pre_expand_trunk_for_sleeves(y4_cors, y4_slv)
    y4_gor = pf.forged_gorget(f"yon_{sex}_wave_gorget", p_gold, p_bronze, [y4_cors], width=0.114, drop=0.084)
    y4_belt = _proud_belt(f"yon_{sex}_wave_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_gold, [y4_cors])
    y4_pec = _gem_sun_pectoral(f"yon_{sex}_wave_ruby_sun", 0.56 * core.TOP + 0.44 * core.WAIST, 0.036, p_gold, p_ruby, [y4_cors, *y4_gor])
    entries.append(_yon_compile(f"yon_{sex}_sea_wave_chakram_corselet", "Starry Sea-Wave Lacquer Corselet & Ruby Sun-Disc", "torso",
                                [y4_cors, *y4_gor, *y4_slv, y4_belt, *y4_pec]))

    y4_glv = pf.forged_vambraces(f"yon_{sex}_ruby_chakram_bracers", p_gold, trim_paint=p_bronze, couter=True)
    _tag_pbr(y4_glv, metallic=0.94, roughness=0.23)
    entries.append(_yon_compile(f"yon_{sex}_ruby_chakram_bracers", "Burnished Gold Chakram-Dancer Vambraces", "gloves", y4_glv))

    y4_kilt = pf.forged_pteruges_skirt(f"yon_{sex}_sea_wave_kilt", p_cobalt_lac, p_sister_kilim,
                                       metal_trim_paint=p_gold, z_bot=core.KNEE + 0.035, n_straps=16, with_tassets=False)
    for pt in y4_kilt:
        pt.paint = p_cobalt_lac if "pteruges" in pt.name else p_sister_kilim
    _tag_pbr(y4_kilt[-1], pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.80, metallic=0.0, roughness=0.35)
    entries.append(_yon_compile(f"yon_{sex}_sea_wave_kilt", "Starry Sea-Wave Scalloped Skirmisher Kilt", "legs", y4_kilt, legged=True))

    y4_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_wave_skirmisher_greaves", p_gold, trim_paint=p_bronze,
                                           boot_leather_paint=p_dark_l, poleyn=False, sabatons=False)
    entries.append(_yon_compile(f"yon_{sex}_wave_skirmisher_greaves", "Solar-Gold Shin Greaves & Coastal Skirmisher Boots", "feet", y4_ft))

    y4_pad, y4_anc = _dorsal_pad(f"yon_{sex}_dorsal_chakram_rack", p_cobalt_lac, size=(0.18, 0.040, 0.22), host_torso=y4_cors)
    _tag_pbr(y4_pad, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.78)
    y4_ring = rosette(f"yon_{sex}_spare_chakram", y4_anc + np.array([0.0, 0.008, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.135, paint=p_gold, n=24, thick=0.018, rigid_joint="Spine2")
    y4_hub = rosette(f"yon_{sex}_chakram_clamp", y4_anc + np.array([0.0, 0.018, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                     radius=0.045, paint=p_ruby, n=14, thick=0.016, rigid_joint="Spine2")
    entries.append(_yon_compile(f"yon_{sex}_dorsal_chakram_rack", "Dorsal Reserve Gold War-Chakram & Ruby Clamp", "back",
                                _lock_dorsal([*y4_pad, y4_ring, y4_hub])))

    # ===================================================================================================
    # TIER 5: `loni_borna_temple_seer` (0.07) — `msh_yonni_staff` (2H)
    # ===================================================================================================
    y5_dome = _spherical_skull_dome(f"yon_{sex}_loni_mitre_dome", p_gold, f_brow=0.65, f_low=0.08, ease=0.0175, crown_lift=0.019)
    _tag_pbr(y5_dome, metallic=0.95, roughness=0.22, relief="watered_fluted")
    y5_band = crown_band(f"yon_{sex}_loni_mitre_band", p_amber_broc, f0=0.62, f1=0.72, ease=0.0215, flare=0.008, rows=4, n=42)
    _tag_pbr(y5_band, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.78)
    y5_gem = _head_star_cabochon(f"yon_{sex}_loni_seer", y5_band, p_gold, p_emerald)
    entries.append(_yon_compile(f"yon_{sex}_loni_gilt_rotunda_crown", "Lōni-Bōrna Gilt-Dome Seer Crown & Emerald Eye", "head",
                                [y5_dome, y5_band, *y5_gem], covers_hair=True))

    y5_robe = torso_tube(f"yon_{sex}_loni_robe_tr", core.KNEE - 0.025, core.TOP - 0.004, ease=0.024,
                         paint=p_amber_broc, n=48, hang_from=core.WAIST - 0.02, flare=0.068, rows=22)
    _tag_pbr(y5_robe, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.82)
    y5_slv = _yon_sleeves(f"yon_{sex}_loni_amber_brocade_robe", p_crimson_sun)
    _tag_pbr(y5_slv, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.65)
    _pre_expand_trunk_for_sleeves(y5_robe, y5_slv)
    y5_collar = _proud_shawl(f"yon_{sex}_loni_solar_collar", 0.118, p_gold, [y5_robe], drop=0.095, scallop=0.012)
    _tag_pbr(y5_collar, metallic=0.94, roughness=0.24)
    y5_sash = _proud_belt(f"yon_{sex}_loni_crimson_sash", core.WAIST - 0.046, core.WAIST + 0.030, p_crimson_sun, [y5_robe, y5_collar])
    y5_pec = _gem_sun_pectoral(f"yon_{sex}_loni_twin_emerald", 0.60 * core.TOP + 0.40 * core.WAIST, 0.038, p_gold, p_emerald, [y5_robe, y5_collar])
    entries.append(_yon_compile(f"yon_{sex}_loni_amber_brocade_robe", "Lōni-Bōrna Solar-Labyrinth Amber Brocade Robe", "torso",
                                [y5_robe, stand_collar(f"yon_{sex}_loni_amber_brocade_robe", p_gold, high=0.028), *y5_slv, y5_collar, y5_sash, *y5_pec]))

    y5_glv = _yon_cuff_wraps(f"yon_{sex}_seer_emerald_cuffs", p_amber_broc, f0=0.48, f1=0.95, add_bangles=True, bangle_paint=p_gold)
    _tag_pbr(y5_glv[0], pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.76)
    entries.append(_yon_compile(f"yon_{sex}_seer_emerald_cuffs", "Amber-Brocade Cuffs & Solar-Gold Seer Bangles", "gloves", y5_glv))

    y5_legs = _yon_trousers(f"yon_{sex}_seer_crimson_undertrews", p_crimson_sun, bag=0.008)
    _tag_pbr(y5_legs, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.55)
    entries.append(_yon_compile(f"yon_{sex}_seer_crimson_undertrews", "Crimson Silk Sanctuary Undertrews", "legs", y5_legs, legged=True))

    y5_ft = _yon_boots(f"yon_{sex}_seer_gilt_slippers", p_gold, p_crimson_sun, cuff_paint=p_gold, top=0.36)
    entries.append(_yon_compile(f"yon_{sex}_seer_gilt_slippers", "Crimson-and-Gold Sanctuary Rotunda Boots", "feet", y5_ft))

    y5_cape = _scapula_war_cape(f"yon_{sex}_loni_crimson_ribbon_mantle", p_crimson_sun, z_hem=core.CROTCH - 0.05)
    _tag_pbr(y5_cape, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.80)
    entries.append(_yon_compile(f"yon_{sex}_loni_crimson_ribbon_mantle", "Solar-Crimson & Gold Lōni-Bōrna Temple Mantle", "back", [y5_cape]))

    # ===================================================================================================
    # TIER 6: `sun_sabre_scabbard_envoy` (0.08) — `msh_yonni_curved_sabre` + `msh_yonni_scabbard`
    # ===================================================================================================
    y6_crown = _spherical_skull_dome(f"yon_{sex}_envoy_hat_cr", p_cobalt_lac, f_brow=0.65, f_low=0.06, ease=0.0175, crown_lift=0.018)
    y6_brim = brim(f"yon_{sex}_envoy_hat_br", 0.64, 0.072, p_gold, ease=0.020, rows=5, n=42, droop=-0.006)
    _tag_pbr(y6_crown, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.80)
    _tag_pbr(y6_brim, metallic=0.92, roughness=0.25)
    y6_gem = _head_star_cabochon(f"yon_{sex}_envoy", y6_crown, p_gold, p_emerald)
    entries.append(_yon_compile(f"yon_{sex}_galley_envoy_tricorne", "Gilt-Brimmed Starry-Cobalt Galley Envoy Hat", "head",
                                [y6_crown, y6_brim, *y6_gem], covers_hair=True))

    y6_kaf = torso_tube(f"yon_{sex}_envoy_kaftan_tr", core.KNEE + 0.020, core.TOP - 0.004, ease=0.024,
                        paint=p_cobalt_lac, n=48, hang_from=core.WAIST - 0.02, flare=0.058, rows=21)
    _tag_pbr(y6_kaf, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.82)
    y6_slv = _yon_sleeves(f"yon_{sex}_starry_sabre_kaftan", p_amber_broc)
    _tag_pbr(y6_slv, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.72)
    _pre_expand_trunk_for_sleeves(y6_kaf, y6_slv)
    y6_sash = _proud_crossed_sash(f"yon_{sex}_envoy_baldric", p_crimson_sun, [y6_kaf], width=0.054)
    _tag_pbr(y6_sash, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.78)
    y6_belt = _proud_belt(f"yon_{sex}_envoy_sword_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_gold, [y6_kaf, y6_sash])
    y6_pec = _gem_sun_pectoral(f"yon_{sex}_envoy_sun_seal", 0.58 * core.TOP + 0.42 * core.WAIST, 0.036, p_gold, p_emerald, [y6_kaf, y6_sash])
    entries.append(_yon_compile(f"yon_{sex}_starry_sabre_kaftan", "Starry-Cobalt & Solar-Crimson Galley Envoy Kaftan", "torso",
                                [y6_kaf, stand_collar(f"yon_{sex}_starry_sabre_kaftan", p_gold, high=0.028), *y6_slv, y6_sash, y6_belt, *y6_pec]))

    y6_glv = pf.forged_plate_gauntlets(f"yon_{sex}_envoy_gilt_gauntlets", p_cobalt_lac, p_gold, finger_paint=p_dark_l, couter=False)
    entries.append(_yon_compile(f"yon_{sex}_envoy_gilt_gauntlets", "Starry-Cobalt & Gold Duelist Gauntlets", "gloves", y6_glv))

    y6_legs = _yon_trousers(f"yon_{sex}_envoy_brocade_trews", p_amber_broc, bag=0.008)
    _tag_pbr(y6_legs, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.68)
    entries.append(_yon_compile(f"yon_{sex}_envoy_brocade_trews", "Amber-Brocade Coastal Envoy Riding Trews", "legs", y6_legs, legged=True))

    y6_ft = _yon_boots(f"yon_{sex}_envoy_deck_boots", p_dark_l, p_crimson_sun, cuff_paint=p_gold, top=0.40)
    _tag_pbr(y6_ft, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.55)
    entries.append(_yon_compile(f"yon_{sex}_envoy_deck_boots", "Crimson-and-Gold War-Galley Officer Boots", "feet", y6_ft))

    y6_pad, y6_anc = _dorsal_pad(f"yon_{sex}_twin_finial_chart_case", p_cobalt_lac, size=(0.18, 0.040, 0.22), host_torso=y6_kaf)
    y6_case, _ = _dorsal_box(f"yon_{sex}_chart_scroll_box", y6_anc, dz=0.0, dx=0.0, width=0.17, height=0.24, depth=0.070, paint=p_amber_broc)
    _tag_pbr(y6_case, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.76)
    y6_finL = tube(f"yon_{sex}_twin_finL", [y6_anc + np.array([-0.045, 0.030, 0.11]), y6_anc + np.array([-0.055, 0.035, 0.24])], [0.010, 0.003], p_gold, n=8, rigid_joint="Spine2")
    y6_finR = tube(f"yon_{sex}_twin_finR", [y6_anc + np.array([0.045, 0.030, 0.11]), y6_anc + np.array([0.055, 0.035, 0.24])], [0.010, 0.003], p_gold, n=8, rigid_joint="Spine2")
    entries.append(_yon_compile(f"yon_{sex}_twin_finial_chart_case", "Twin-Spear Finial Sea-Chart & Treaty Coffer", "back",
                                _lock_dorsal([*y6_pad, y6_case, y6_finL, y6_finR])))

    # ===================================================================================================
    # TIER 7: `trident_reef_champion` (0.09) — `msh_yonni_trident` + `msh_yonni_oval_shield`
    # ===================================================================================================
    y7_helm = pf.forged_galea(f"yon_{sex}_verdigris_reef_helm", p_verdigris, p_gold, crest_paint=p_crimson_plume,
                              cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(y7_helm[0], metallic=0.80, roughness=0.40, relief="cuneiform_scale")
    y7_gem = _head_star_cabochon(f"yon_{sex}_trident", y7_helm[1], p_gold, p_emerald)
    entries.append(_yon_compile(f"yon_{sex}_verdigris_reef_helm", "Verdigris-Bronze & Emerald Trident Marine Helm", "head",
                                [*y7_helm, *y7_gem], covers_hair=True))

    y7_cuir, y7_ov_fn = pf.forged_cuirass(f"yon_{sex}_reef_scale_hauberk", p_dyad_scale, trim_paint=p_verdigris, style="lamellar", ease=0.024)
    _tag_pbr(y7_cuir, pattern="yonni/dyad-bronze-slate-scale", pat_albedo_mix=0.80, metallic=0.72, roughness=0.34, relief="cuneiform_scale")
    y7_slv = _yon_sleeves(f"yon_{sex}_reef_scale_hauberk", p_cobalt_lac)
    _tag_pbr(y7_slv, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.72)
    _pre_expand_trunk_for_sleeves(y7_cuir, y7_slv)
    y7_ov = y7_ov_fn(y7_cuir)
    y7_gor = pf.forged_gorget(f"yon_{sex}_reef_gorget", p_verdigris, p_gold, [y7_cuir], width=0.116, drop=0.086)
    y7_pauld = pf.forged_pauldrons(f"yon_{sex}_reef_pauld", p_verdigris, trim_paint=p_gold, lames=3, haute_piece=True)
    y7_belt = _proud_belt(f"yon_{sex}_reef_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_gold, [y7_cuir])
    y7_pec = _gem_sun_pectoral(f"yon_{sex}_reef_eclipse_boss", 0.56 * core.TOP + 0.44 * core.WAIST, 0.038, p_gold, p_ruby, [y7_cuir, *y7_gor])
    entries.append(_yon_compile(f"yon_{sex}_reef_scale_hauberk", "Dyad Bronze-Verdigris Scale Hauberk & Eclipse Boss", "torso",
                                [y7_cuir, *y7_ov, *y7_gor, *y7_slv, *y7_pauld, y7_belt, *y7_pec]))

    y7_glv = pf.forged_vambraces(f"yon_{sex}_verdigris_scale_vambraces", p_verdigris, trim_paint=p_gold, couter=True, laminated_manica=True)
    entries.append(_yon_compile(f"yon_{sex}_verdigris_scale_vambraces", "Verdigris-Bronze & Gold Reef Champion Vambraces", "gloves", y7_glv))

    y7_kilt = pf.forged_pteruges_skirt(f"yon_{sex}_reef_scale_kilt", p_crimson_sun, p_cobalt_lac,
                                       metal_trim_paint=p_gold, z_bot=core.KNEE + 0.040, n_straps=16, with_tassets=True, tasset_paint=p_verdigris)
    _tag_pbr(y7_kilt[1], pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.76, metallic=0.0, roughness=0.40)
    entries.append(_yon_compile(f"yon_{sex}_reef_scale_kilt", "Solar-Eclipse Pteruges & Verdigris Marine Tassets", "legs", y7_kilt, legged=True))

    y7_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_verdigris_marine_greaves", p_verdigris, trim_paint=p_gold,
                                           boot_leather_paint=p_dark_l, poleyn=True, sabatons=False)
    entries.append(_yon_compile(f"yon_{sex}_verdigris_marine_greaves", "Verdigris-Bronze & Gold Raid-Cove Greaves", "feet", y7_ft))

    y7_cape = _scapula_war_cape(f"yon_{sex}_eclipse_wave_cape", p_cobalt_lac)
    _tag_pbr(y7_cape, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.84)
    entries.append(_yon_compile(f"yon_{sex}_eclipse_wave_cape", "Star-Wave & Solar-Eclipse Marine Mantle", "back", [y7_cape]))

    # ===================================================================================================
    # TIER 8: `twin_born_hook_halberdier` (0.08) — `msh_yonni_hook_glaive` (2H)
    # ===================================================================================================
    y8_helm = pf.forged_galea(f"yon_{sex}_dyad_glaive_helm", p_gold, p_bronze, crest_paint=p_crimson_plume,
                              cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(y8_helm[0], metallic=0.95, roughness=0.22, relief="watered_fluted")
    y8_gem = _head_star_cabochon(f"yon_{sex}_hook_glaive", y8_helm[1], p_gold, p_emerald)
    entries.append(_yon_compile(f"yon_{sex}_dyad_glaive_helm", "Tvīn-Sisītae Solar-Gold & Emerald Hook-Glaive Helm", "head",
                                [*y8_helm, *y8_gem], covers_hair=True))

    y8_cuir, y8_ov_fn = pf.forged_cuirass(f"yon_{sex}_dyad_hook_cuirass", p_cobalt_lac, trim_paint=p_gold, style="segmentata", plackart=True, ease=0.024)
    y8_cuir.paint = p_cobalt_lac
    _tag_pbr(y8_cuir, metallic=0.10, roughness=0.20, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.82)
    y8_slv = _yon_sleeves(f"yon_{sex}_dyad_hook_cuirass", p_sister_kilim)
    _tag_pbr(y8_slv, pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.70)
    _pre_expand_trunk_for_sleeves(y8_cuir, y8_slv)
    y8_ov = y8_ov_fn(y8_cuir)
    y8_gor = pf.forged_gorget(f"yon_{sex}_dyad_gorget", p_gold, p_bronze, [y8_cuir], width=0.116, drop=0.086)
    y8_pauld = pf.forged_pauldrons(f"yon_{sex}_dyad_pauld", p_gold, trim_paint=p_bronze, lames=4, haute_piece=True)
    y8_belt = _proud_belt(f"yon_{sex}_dyad_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_crimson_sun, [y8_cuir, *y8_ov])
    y8_pecL = _gem_sun_pectoral(f"yon_{sex}_dyad_gemL", 0.58 * core.TOP + 0.42 * core.WAIST, 0.024, p_gold, p_emerald, [y8_cuir, *y8_gor], x_off=-0.042)
    y8_pecR = _gem_sun_pectoral(f"yon_{sex}_dyad_gemR", 0.58 * core.TOP + 0.42 * core.WAIST, 0.024, p_gold, p_emerald, [y8_cuir, *y8_gor], x_off=0.042)
    entries.append(_yon_compile(f"yon_{sex}_dyad_hook_cuirass", "Twin-Star Cobalt Lacquer & Gold Segmentata Cuirass", "torso",
                                [y8_cuir, *y8_ov, *y8_gor, *y8_slv, *y8_pauld, y8_belt, *y8_pecL, *y8_pecR]))

    y8_glv = pf.forged_plate_gauntlets(f"yon_{sex}_dyad_gold_gauntlets", p_gold, p_bronze, finger_paint=p_gold, couter=True)
    entries.append(_yon_compile(f"yon_{sex}_dyad_gold_gauntlets", "Solar-Gold Articulated Halberdier Gauntlets", "gloves", y8_glv))

    y8_kilt = pf.forged_pteruges_skirt(f"yon_{sex}_dyad_halberd_tassets", p_sister_kilim, p_cobalt_lac,
                                       metal_trim_paint=p_gold, z_bot=core.KNEE + 0.040, n_straps=18, with_tassets=True, tasset_paint=p_gold)
    _tag_pbr(y8_kilt[1], pattern="yonni/sister-cup-kilim", pat_albedo_mix=0.76, metallic=0.0, roughness=0.76)
    entries.append(_yon_compile(f"yon_{sex}_dyad_halberd_tassets", "Sister-Kilim War-Kilt & Fluted Gold Halberdier Tassets", "legs", y8_kilt, legged=True))

    y8_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_dyad_gold_greaves", p_gold, trim_paint=p_bronze,
                                           boot_leather_paint=p_dark_l, poleyn=True, sabatons=True)
    entries.append(_yon_compile(f"yon_{sex}_dyad_gold_greaves", "Burnished Gold Winged-Poleyn Halberdier Sabatons", "feet", y8_ft))

    y8_pad, y8_anc = _dorsal_pad(f"yon_{sex}_dyad_twin_banner", p_cobalt_lac, size=(0.19, 0.042, 0.23), host_torso=y8_cuir)
    _tag_pbr(y8_pad, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.80)
    y8_poles = []
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        px_p = sgn * 0.062
        pl = tube(f"yon_{sex}_dyad_staff_{tag}", [y8_anc + np.array([px_p, 0.010, -0.09]), y8_anc + np.array([px_p * 1.10, 0.022, 0.34])],
                  [0.013, 0.009], p_gold, n=10, rigid_joint="Spine2")
        fn = rosette(f"yon_{sex}_dyad_star_{tag}", y8_anc + np.array([px_p * 1.10, 0.022, 0.338]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                     radius=0.024, paint=p_emerald, n=12, thick=0.012, rigid_joint="Spine2")
        y8_poles.extend([pl, fn])
    entries.append(_yon_compile(f"yon_{sex}_dyad_twin_banner", "Tvīn-Sisītae Twin Gold-and-Emerald Dorsal Standards", "back",
                                _lock_dorsal([*y8_pad, *y8_poles])))

    # ===================================================================================================
    # TIER 9: `crescent_moon_glaive_warden` (0.08) — `msh_yonni_crescent_spear` (2H)
    # ===================================================================================================
    y9_helm = pf.forged_galea(f"yon_{sex}_crescent_moon_helm", p_cobalt_lac, p_gold,
                              cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    y9_helm[0].paint = p_cobalt_lac
    _tag_pbr(y9_helm[0], metallic=0.06, roughness=0.18, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.84)
    # Sculpted twin crescent-moon horns seated directly into brow-rib vertices!
    y9_horns = []
    rib9_pts = y9_helm[1].P.reshape(-1, 3)
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        tgt_hb = a_h + up_h * (0.68 * h_span) + fwd_h * 0.095 + rgt_h * (sgn * 0.032)
        p_hb = rib9_pts[int(np.argmin(np.linalg.norm(rib9_pts - tgt_hb, axis=1)))].copy() - fwd_h * 0.002
        hn = tube(f"yon_{sex}_moon_horn_{tag}", [
            p_hb,
            p_hb + rgt_h * (sgn * 0.040) + up_h * 0.032 + fwd_h * 0.006,
            p_hb + rgt_h * (sgn * 0.054) + up_h * 0.076,
        ], [0.011, 0.008, 0.003], p_gold, n=10, rigid_joint="Head")
        _tag_pbr(hn, metallic=0.96, roughness=0.20)
        y9_horns.append(hn)
    y9_gem = _head_star_cabochon(f"yon_{sex}_crescent", y9_helm[1], p_gold, p_emerald)
    entries.append(_yon_compile(f"yon_{sex}_crescent_moon_helm", "Starry-Cobalt & Gold Crescent-Horned Warden Helm", "head",
                                [*y9_helm, *y9_horns, *y9_gem], covers_hair=True))

    y9_cuir, y9_ov_fn = pf.forged_cuirass(f"yon_{sex}_crescent_scale_cuirass", p_dyad_scale, trim_paint=p_gold, style="talia_plate", plackart=True, ease=0.024)
    _tag_pbr(y9_cuir, pattern="yonni/dyad-bronze-slate-scale", pat_albedo_mix=0.76, metallic=0.78, roughness=0.32)
    y9_slv = _yon_sleeves(f"yon_{sex}_crescent_scale_cuirass", p_cobalt_lac)
    _tag_pbr(y9_slv, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.78)
    _pre_expand_trunk_for_sleeves(y9_cuir, y9_slv)
    y9_ov = y9_ov_fn(y9_cuir)
    y9_gor = pf.forged_gorget(f"yon_{sex}_crescent_gorget", p_cobalt_lac, p_gold, [y9_cuir], width=0.116, drop=0.086)
    y9_pauld = pf.forged_pauldrons(f"yon_{sex}_crescent_pauld", p_cobalt_lac, trim_paint=p_gold, lames=4, haute_piece=True)
    for pt in y9_pauld:
        if "haute" not in pt.name:
            pt.paint = p_cobalt_lac
            _tag_pbr(pt, metallic=0.08, roughness=0.20, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.80)
    y9_belt = _proud_belt(f"yon_{sex}_crescent_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_gold, [y9_cuir, *y9_ov])
    y9_pec = _gem_sun_pectoral(f"yon_{sex}_crescent_emerald", 0.56 * core.TOP + 0.44 * core.WAIST, 0.038, p_gold, p_emerald, [y9_cuir, *y9_ov, *y9_gor])
    entries.append(_yon_compile(f"yon_{sex}_crescent_scale_cuirass", "Slate-Scale & Starry-Cobalt Crescent Warden Cuirass", "torso",
                                [y9_cuir, *y9_ov, *y9_gor, *y9_slv, *y9_pauld, y9_belt, *y9_pec]))

    y9_glv = pf.forged_vambraces(f"yon_{sex}_crescent_cobalt_vambraces", p_cobalt_lac, trim_paint=p_gold, couter=True, laminated_manica=True)
    for pt in y9_glv:
        if "couter" not in pt.name:
            pt.paint = p_cobalt_lac
            _tag_pbr(pt, metallic=0.08, roughness=0.20, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.80)
    entries.append(_yon_compile(f"yon_{sex}_crescent_cobalt_vambraces", "Starry-Cobalt & Gold Viaduct Warden Vambraces", "gloves", y9_glv))

    y9_sub = _yon_trousers(f"yon_{sex}_crescent_slate_cuisses", P("yon_abyssal_indigo", 0.04, fabric=WOOL), bag=0.006)
    y9_tas = pf.forged_tassets(f"yon_{sex}_crescent_slate_cuisses", p_dyad_scale, trim_paint=p_gold, lames=4, ease=0.026)
    _tag_pbr(y9_tas, pattern="yonni/dyad-bronze-slate-scale", pat_albedo_mix=0.76, metallic=0.75, roughness=0.34)
    entries.append(_yon_compile(f"yon_{sex}_crescent_slate_cuisses", "Midnight Breeches & Sarmatian Slate-Scale Cuisses", "legs",
                                [*y9_sub, *y9_tas], legged=True))

    y9_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_crescent_viaduct_greaves", p_bronze, trim_paint=p_gold,
                                           boot_leather_paint=p_dark_l, poleyn=True, sabatons=True)
    entries.append(_yon_compile(f"yon_{sex}_crescent_viaduct_greaves", "Bronze-and-Gold Cliff-Viaduct Warden Sabatons", "feet", y9_ft))

    y9_cape = _scapula_war_cape(f"yon_{sex}_starry_moon_mantle", p_cobalt_lac, z_hem=core.CROTCH - 0.05)
    _tag_pbr(y9_cape, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.86)
    entries.append(_yon_compile(f"yon_{sex}_starry_moon_mantle", "Starry-Midnight-Cobalt Crescent Warden Mantle", "back", [y9_cape]))

    # ===================================================================================================
    # TIER 10: `leaf_spear_sun_captain` (0.07) — `msh_yonni_leaf_spear` + `msh_yonni_round_shield`
    # ===================================================================================================
    y10_helm = pf.forged_galea(f"yon_{sex}_sun_boss_captain_helm", p_bronze, p_gold, crest_paint=p_crimson_plume,
                               cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(y10_helm[0], metallic=0.93, roughness=0.26, relief="watered_fluted")
    y10_gem = _head_star_cabochon(f"yon_{sex}_leaf_capt", y10_helm[1], p_gold, p_ruby)
    entries.append(_yon_compile(f"yon_{sex}_sun_boss_captain_helm", "Crimson-Crested 16-Ray Sun-Captain Galea", "head",
                                [*y10_helm, *y10_gem], covers_hair=True))

    y10_cuir, y10_ov_fn = pf.forged_cuirass(f"yon_{sex}_sun_boss_musculata", p_bronze, trim_paint=p_gold, style="musculata", ease=0.024)
    _tag_pbr(y10_cuir, metallic=0.92, roughness=0.27)
    y10_slv = _yon_sleeves(f"yon_{sex}_sun_boss_musculata", p_crimson_sun)
    _tag_pbr(y10_slv, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.76)
    _pre_expand_trunk_for_sleeves(y10_cuir, y10_slv)
    y10_ov = y10_ov_fn(y10_cuir)
    y10_gor = pf.forged_gorget(f"yon_{sex}_sun_capt_gorget", p_gold, p_bronze, [y10_cuir], width=0.116, drop=0.086)
    y10_pauld = pf.forged_pauldrons(f"yon_{sex}_sun_capt_pauld", p_bronze, trim_paint=p_gold, lames=4, haute_piece=True)
    y10_belt = _proud_belt(f"yon_{sex}_sun_capt_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_cobalt_lac, [y10_cuir])
    _tag_pbr(y10_belt, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.80)
    # 16-ray solar boss pectoral matching `msh_yonni_round_shield`!
    y10_pec = _gem_sun_pectoral(f"yon_{sex}_sun_capt_boss", 0.56 * core.TOP + 0.44 * core.WAIST, 0.044, p_gold, p_ruby, [y10_cuir, *y10_gor])
    entries.append(_yon_compile(f"yon_{sex}_sun_boss_musculata", "Burnished Bronze Musculata & 16-Ray Sun-Boss Pectoral", "torso",
                                [y10_cuir, *y10_ov, *y10_gor, *y10_slv, *y10_pauld, y10_belt, *y10_pec]))

    y10_glv = pf.forged_vambraces(f"yon_{sex}_sun_captain_vambraces", p_bronze, trim_paint=p_gold, couter=True)
    entries.append(_yon_compile(f"yon_{sex}_sun_captain_vambraces", "Burnished Bronze & Solar-Gold Captain Vambraces", "gloves", y10_glv))

    y10_kilt = pf.forged_pteruges_skirt(f"yon_{sex}_sun_captain_pteruges", p_crimson_sun, p_amber_broc,
                                        metal_trim_paint=p_gold, z_bot=core.KNEE + 0.040, n_straps=18, with_tassets=True, tasset_paint=p_bronze)
    _tag_pbr(y10_kilt[1], pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.80, metallic=0.0, roughness=0.38)
    entries.append(_yon_compile(f"yon_{sex}_sun_captain_pteruges", "Solar-Crimson Sunburst Pteruges & Bronze Tassets", "legs", y10_kilt, legged=True))

    y10_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_sun_captain_greaves", p_bronze, trim_paint=p_gold,
                                            boot_leather_paint=p_dark_l, poleyn=True, sabatons=True)
    entries.append(_yon_compile(f"yon_{sex}_sun_captain_greaves", "Solar-Gold Trimmed Bronze Greaves & Sabatons", "feet", y10_ft))

    y10_cape = _scapula_war_cape(f"yon_{sex}_sun_ray_captain_cape", p_crimson_sun, z_hem=core.CROTCH - 0.05)
    _tag_pbr(y10_cape, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.84)
    entries.append(_yon_compile(f"yon_{sex}_sun_ray_captain_cape", "16-Ray Solar-Crimson Spear-Captain War Cape", "back", [y10_cape]))

    # ===================================================================================================
    # TIER 11: `solar_sabre_matriarch` (0.06) — `msh_yonni_curved_sabre` + `msh_yonni_buckler_shield`
    # ===================================================================================================
    y11_helm = pf.forged_galea(f"yon_{sex}_compass_star_matriarch_helm", p_gold, p_chitin, crest_paint=p_gold,
                               cheek_guards=True, neck_guard=True, brow_peak=False, visor_style="praetorian_mask", visor_paint=p_gold, brow_f=0.63)
    _tag_pbr(y11_helm[0], metallic=0.96, roughness=0.20, relief="watered_fluted")
    entries.append(_yon_compile(f"yon_{sex}_compass_star_matriarch_helm", "Solar-Gold Masked Compass-Star Matriarch Helm", "head",
                                y11_helm, covers_hair=True, covers_face=True))

    y11_cuir, y11_ov_fn = pf.forged_cuirass(f"yon_{sex}_matriarch_chitin_gold_cuirass", p_gold, trim_paint=p_chitin, style="talia_plate", plackart=True, ease=0.024)
    _tag_pbr(y11_cuir, metallic=0.95, roughness=0.22)
    y11_slv = _yon_sleeves(f"yon_{sex}_matriarch_chitin_gold_cuirass", p_amber_broc)
    _tag_pbr(y11_slv, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.78)
    _pre_expand_trunk_for_sleeves(y11_cuir, y11_slv)
    y11_ov = y11_ov_fn(y11_cuir)
    y11_gor = pf.forged_gorget(f"yon_{sex}_matriarch_gorget", p_gold, p_bronze, [y11_cuir], width=0.118, drop=0.088)
    y11_pauld = pf.forged_pauldrons(f"yon_{sex}_matriarch_pauld", p_chitin, trim_paint=p_gold, lames=4, haute_piece=True)
    for pt in y11_pauld:
        if "haute" not in pt.name:
            pt.paint = p_chitin
            _tag_pbr(pt, metallic=0.0, roughness=0.24, relief="salamander_scute")
    y11_belt = _proud_belt(f"yon_{sex}_matriarch_belt", core.WAIST - 0.046, core.WAIST + 0.026, p_cobalt_lac, [y11_cuir, *y11_ov])
    _tag_pbr(y11_belt, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.84)
    y11_pec = _gem_sun_pectoral(f"yon_{sex}_matriarch_compass_gem", 0.56 * core.TOP + 0.44 * core.WAIST, 0.040, p_gold, p_emerald, [y11_cuir, *y11_ov, *y11_gor])
    entries.append(_yon_compile(f"yon_{sex}_matriarch_chitin_gold_cuirass", "Solar-Gold & Shroud-Ant Chitin Matriarch Cuirass", "torso",
                                [y11_cuir, *y11_ov, *y11_gor, *y11_slv, *y11_pauld, y11_belt, *y11_pec]))

    y11_glv = pf.forged_plate_gauntlets(f"yon_{sex}_matriarch_gold_gauntlets", p_gold, p_chitin, finger_paint=p_gold, couter=True)
    entries.append(_yon_compile(f"yon_{sex}_matriarch_gold_gauntlets", "Solar-Gold & Iridescent-Chitin Matriarch Gauntlets", "gloves", y11_glv))

    y11_kilt = pf.forged_pteruges_skirt(f"yon_{sex}_matriarch_brocade_tassets", p_amber_broc, p_cobalt_lac,
                                        metal_trim_paint=p_gold, z_bot=core.KNEE + 0.040, n_straps=18, with_tassets=True, tasset_paint=p_gold)
    _tag_pbr(y11_kilt[1], pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.82, metallic=0.0, roughness=0.42)
    entries.append(_yon_compile(f"yon_{sex}_matriarch_brocade_tassets", "Amber-Brocade Pteruges & Solar-Gold Matriarch Tassets", "legs", y11_kilt, legged=True))

    y11_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_matriarch_gold_sabatons", p_gold, trim_paint=p_bronze,
                                            boot_leather_paint=p_dark_l, poleyn=True, sabatons=True)
    entries.append(_yon_compile(f"yon_{sex}_matriarch_gold_sabatons", "Solar-Gold Matriarch Greaves & Articulated Sabatons", "feet", y11_ft))

    y11_cape = _scapula_war_cape(f"yon_{sex}_matriarch_amber_mantle", p_amber_broc, z_hem=core.CROTCH - 0.05)
    _tag_pbr(y11_cape, pattern="yonni/loni-amber-brocade", pat_albedo_mix=0.85)
    entries.append(_yon_compile(f"yon_{sex}_matriarch_amber_mantle", "Solar-Labyrinth Amber Brocade Matriarch Mantle", "back", [y11_cape]))

    # ===================================================================================================
    # TIER 12: `sfira_kande_spear_queen` (0.05) — `msh_yonni_spike_spear` + `msh_yonni_tower_shield`
    # ===================================================================================================
    y12_helm = pf.forged_galea(f"yon_{sex}_sfira_kande_royal_helm", p_gold, p_bronze, crest_paint=p_crimson_plume,
                               transverse=True, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(y12_helm[0], metallic=0.96, roughness=0.20, relief="watered_fluted")
    y12_gem = _head_star_cabochon(f"yon_{sex}_spear_queen", y12_helm[1], p_gold, p_ruby)
    entries.append(_yon_compile(f"yon_{sex}_sfira_kande_royal_helm", "Sfīra-Kandē Transverse-Crested Royal Spear-Queen Helm", "head",
                                [*y12_helm, *y12_gem], covers_hair=True))

    y12_cuir, y12_ov_fn = pf.forged_cuirass(f"yon_{sex}_sfira_kande_royal_cuirass", p_gold, trim_paint=p_bronze, style="talia_plate", plackart=True, ease=0.024)
    _tag_pbr(y12_cuir, metallic=0.96, roughness=0.20)
    y12_slv = _yon_sleeves(f"yon_{sex}_sfira_kande_royal_cuirass", p_cobalt_lac)
    _tag_pbr(y12_slv, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.84)
    _pre_expand_trunk_for_sleeves(y12_cuir, y12_slv)
    y12_ov = y12_ov_fn(y12_cuir)
    if y12_ov:
        y12_ov[0].paint = p_cobalt_lac
        _tag_pbr(y12_ov[0], metallic=0.08, roughness=0.18, pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.86)
    y12_gor = pf.forged_gorget(f"yon_{sex}_sfira_royal_gorget", p_gold, p_bronze, [y12_cuir], width=0.118, drop=0.088)
    y12_pauld = pf.forged_pauldrons(f"yon_{sex}_sfira_royal_pauld", p_gold, trim_paint=p_bronze, lames=4, haute_piece=True)
    y12_belt = _proud_belt(f"yon_{sex}_sfira_royal_belt", core.WAIST - 0.046, core.WAIST + 0.026, p_crimson_sun, [y12_cuir, *y12_ov])
    _tag_pbr(y12_belt, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.84)
    y12_pec_mid = _gem_sun_pectoral(f"yon_{sex}_sfira_ruby_sun", 0.57 * core.TOP + 0.43 * core.WAIST, 0.044, p_gold, p_ruby, [y12_cuir, *y12_ov, *y12_gor])
    y12_pec_emL = _gem_sun_pectoral(f"yon_{sex}_sfira_emL", 0.59 * core.TOP + 0.41 * core.WAIST, 0.020, p_gold, p_emerald, [y12_cuir, *y12_ov, *y12_gor], x_off=-0.052)
    y12_pec_emR = _gem_sun_pectoral(f"yon_{sex}_sfira_emR", 0.59 * core.TOP + 0.41 * core.WAIST, 0.020, p_gold, p_emerald, [y12_cuir, *y12_ov, *y12_gor], x_off=0.052)
    entries.append(_yon_compile(f"yon_{sex}_sfira_kande_royal_cuirass", "Sfīra-Kandē Solar-Gold & Starry-Cobalt Royal Panoply", "torso",
                                [y12_cuir, *y12_ov, *y12_gor, *y12_slv, *y12_pauld, y12_belt, *y12_pec_mid, *y12_pec_emL, *y12_pec_emR]))

    y12_glv = pf.forged_plate_gauntlets(f"yon_{sex}_sfira_royal_gauntlets", p_gold, p_gold, finger_paint=p_bronze, couter=True)
    _tag_pbr(y12_glv, metallic=0.96, roughness=0.20)
    entries.append(_yon_compile(f"yon_{sex}_sfira_royal_gauntlets", "Sfīra-Kandē Royal Solar-Gold Hourglass Gauntlets", "gloves", y12_glv))

    y12_kilt = pf.forged_pteruges_skirt(f"yon_{sex}_sfira_royal_pteruges", p_cobalt_lac, p_crimson_sun,
                                        metal_trim_paint=p_gold, z_bot=core.KNEE + 0.042, n_straps=20, with_tassets=True, tasset_paint=p_gold)
    _tag_pbr(y12_kilt[1], pattern="yonni/starry-cobalt-wave", pat_albedo_mix=0.84, metallic=0.0, roughness=0.28)
    entries.append(_yon_compile(f"yon_{sex}_sfira_royal_pteruges", "Starry-Wave & Crimson-Sun Royal Pteruges & Gold Tassets", "legs", y12_kilt, legged=True))

    y12_ft = pf.forged_greaves_and_sabatons(f"yon_{sex}_sfira_royal_sabatons", p_gold, trim_paint=p_bronze,
                                            boot_leather_paint=p_dark_l, poleyn=True, sabatons=True)
    _tag_pbr(y12_ft, metallic=0.96, roughness=0.20)
    entries.append(_yon_compile(f"yon_{sex}_sfira_royal_sabatons", "Sfīra-Kandē Royal Winged-Poleyn Gold Greaves & Sabatons", "feet", y12_ft))

    y12_cape = _scapula_war_cape(f"yon_{sex}_sfira_crimson_star_cape", p_crimson_sun, z_hem=core.CROTCH - 0.06)
    _tag_pbr(y12_cape, pattern="yonni/solar-crimson-sunburst", pat_albedo_mix=0.86)
    entries.append(_yon_compile(f"yon_{sex}_sfira_crimson_star_cape", "Sfīra-Kandē Dual-Throne Crimson-Sun & Gold Royal Mantle", "back", [y12_cape]))

    return entries


def _build_people_entry() -> Dict[str, Any]:
    """Assemble the complete `yonni` (`Yonni Spear-Queens · Sfīra-Kandētæ`) cultural record
    with Reverse Sexual Dimorphism (`female: [1.08, 1.13]`, `male: [0.90, 0.94]`), Central Asian
    features, wide hair-color spectrum, and 100% coverage of all 16 `msh_yonni_*` arms."""

    def _outfits_for(s: str) -> Dict[str, Any]:
        # Reverse Sexual Dimorphism (`kchar.gd` lines 394-400):
        dimorph_scale = [1.08, 1.13] if s == "f" else [0.90, 0.94]
        raw = {
            "khardha_hearth_weaver": {
                "head":   f"yon_{s}_sister_kilim_diadem",
                "torso":  f"yon_{s}_khardha_kilim_tunic",
                "gloves": f"yon_{s}_hearth_bangle_cuffs",
                "legs":   f"yon_{s}_sister_cup_skirt",
                "feet":   f"yon_{s}_sealime_rotunda_boots",
                "back":   f"yon_{s}_twin_cup_loom_pack",
                "hold":   {"R": "msh_yonni_dagger"},
            },
            "shroudhills_ant_warden": {
                "head":   f"yon_{s}_shroudant_chitin_casque",
                "torso":  f"yon_{s}_shroudant_chitin_jerkin",
                "gloves": f"yon_{s}_shroudant_vambraces",
                "legs":   f"yon_{s}_shroudant_cuisses",
                "feet":   f"yon_{s}_shroudant_greaves",
                "back":   f"yon_{s}_smudge_myrtle_censer",
                "facepaint": {"style": "seeker_chevrons", "color1": "#1b9450", "color2": "#dfb03c", "amount": 0.45},
                "hold":   {"R": "msh_yonni_dagger", "L": "msh_yonni_buckler_shield"},
            },
            "celestial_bow_huntress": {
                "head":   f"yon_{s}_emerald_archer_cap",
                "torso":  f"yon_{s}_celestial_bow_brigandine",
                "gloves": f"yon_{s}_emerald_archer_bracers",
                "legs":   f"yon_{s}_scoured_riding_trews",
                "feet":   f"yon_{s}_emerald_huntress_boots",
                "back":   f"yon_{s}_celestial_gorytos",
                "hold":   {"L": "msh_yonni_bow"},
            },
            "chakram_wave_skirmisher": {
                "head":   f"yon_{s}_four_ruby_wave_diadem",
                "torso":  f"yon_{s}_sea_wave_chakram_corselet",
                "gloves": f"yon_{s}_ruby_chakram_bracers",
                "legs":   f"yon_{s}_sea_wave_kilt",
                "feet":   f"yon_{s}_wave_skirmisher_greaves",
                "back":   f"yon_{s}_dorsal_chakram_rack",
                "facepaint": {"style": "halo_star_dots", "color1": "#dfb03c", "color2": "#d1152c", "amount": 0.55},
                "hold":   {"R": "msh_yonni_chakram", "L": "msh_yonni_rectangular_shield"},
            },
            "loni_borna_temple_seer": {
                "head":   f"yon_{s}_loni_gilt_rotunda_crown",
                "torso":  f"yon_{s}_loni_amber_brocade_robe",
                "gloves": f"yon_{s}_seer_emerald_cuffs",
                "legs":   f"yon_{s}_seer_crimson_undertrews",
                "feet":   f"yon_{s}_seer_gilt_slippers",
                "back":   f"yon_{s}_loni_crimson_ribbon_mantle",
                "facepaint": {"style": "halo_star_dots", "color1": "#dfb03c", "color2": "#ebe2cf", "amount": 0.70},
                "hold":   {"R": "msh_yonni_staff", "both": True},
            },
            "sun_sabre_scabbard_envoy": {
                "head":   f"yon_{s}_galley_envoy_tricorne",
                "torso":  f"yon_{s}_starry_sabre_kaftan",
                "gloves": f"yon_{s}_envoy_gilt_gauntlets",
                "legs":   f"yon_{s}_envoy_brocade_trews",
                "feet":   f"yon_{s}_envoy_deck_boots",
                "back":   f"yon_{s}_twin_finial_chart_case",
                "hold":   {"R": "msh_yonni_curved_sabre", "L": "msh_yonni_scabbard"},
            },
            "trident_reef_champion": {
                "head":   f"yon_{s}_verdigris_reef_helm",
                "torso":  f"yon_{s}_reef_scale_hauberk",
                "gloves": f"yon_{s}_verdigris_scale_vambraces",
                "legs":   f"yon_{s}_reef_scale_kilt",
                "feet":   f"yon_{s}_verdigris_marine_greaves",
                "back":   f"yon_{s}_eclipse_wave_cape",
                "hold":   {"R": "msh_yonni_trident", "L": "msh_yonni_oval_shield"},
            },
            "twin_born_hook_halberdier": {
                "head":   f"yon_{s}_dyad_glaive_helm",
                "torso":  f"yon_{s}_dyad_hook_cuirass",
                "gloves": f"yon_{s}_dyad_gold_gauntlets",
                "legs":   f"yon_{s}_dyad_halberd_tassets",
                "feet":   f"yon_{s}_dyad_gold_greaves",
                "back":   f"yon_{s}_dyad_twin_banner",
                "hold":   {"R": "msh_yonni_hook_glaive", "both": True},
            },
            "crescent_moon_glaive_warden": {
                "head":   f"yon_{s}_crescent_moon_helm",
                "torso":  f"yon_{s}_crescent_scale_cuirass",
                "gloves": f"yon_{s}_crescent_cobalt_vambraces",
                "legs":   f"yon_{s}_crescent_slate_cuisses",
                "feet":   f"yon_{s}_crescent_viaduct_greaves",
                "back":   f"yon_{s}_starry_moon_mantle",
                "hold":   {"R": "msh_yonni_crescent_spear", "both": True},
            },
            "leaf_spear_sun_captain": {
                "head":   f"yon_{s}_sun_boss_captain_helm",
                "torso":  f"yon_{s}_sun_boss_musculata",
                "gloves": f"yon_{s}_sun_captain_vambraces",
                "legs":   f"yon_{s}_sun_captain_pteruges",
                "feet":   f"yon_{s}_sun_captain_greaves",
                "back":   f"yon_{s}_sun_ray_captain_cape",
                "facepaint": {"style": "war_tears", "color1": "#b51a24", "color2": "#dfb03c", "amount": 0.50},
                "hold":   {"R": "msh_yonni_leaf_spear", "L": "msh_yonni_round_shield"},
            },
            "solar_sabre_matriarch": {
                "head":   f"yon_{s}_compass_star_matriarch_helm",
                "torso":  f"yon_{s}_matriarch_chitin_gold_cuirass",
                "gloves": f"yon_{s}_matriarch_gold_gauntlets",
                "legs":   f"yon_{s}_matriarch_brocade_tassets",
                "feet":   f"yon_{s}_matriarch_gold_sabatons",
                "back":   f"yon_{s}_matriarch_amber_mantle",
                "hold":   {"R": "msh_yonni_curved_sabre", "L": "msh_yonni_buckler_shield"},
            },
            "sfira_kande_spear_queen": {
                "head":   f"yon_{s}_sfira_kande_royal_helm",
                "torso":  f"yon_{s}_sfira_kande_royal_cuirass",
                "gloves": f"yon_{s}_sfira_royal_gauntlets",
                "legs":   f"yon_{s}_sfira_royal_pteruges",
                "feet":   f"yon_{s}_sfira_royal_sabatons",
                "back":   f"yon_{s}_sfira_crimson_star_cape",
                "facepaint": {"style": "ash_gold_pillar", "color1": "#dfb03c", "color2": "#14296c", "amount": 0.60},
                "hold":   {"R": "msh_yonni_spike_spear", "L": "msh_yonni_tower_shield"},
            },
        }
        for outf in raw.values():
            outf["scale"] = list(dimorph_scale)
        return raw

    return {
        "id": "yonni",
        "name": "Yonni Spear-Queens (Sfīra-Kandētae)",
        "godot_native": True,
        "note": (
            "Twin-Born Spear-Queens (Sfīra-Kandētae) of Yonni & Shroudhills (kits/yonni; CROOK-RIA-SCOPE.md §3.1; "
            "Kushitic-Sarmatian Yonni-Zāg speech): Central Asian / Sarmatian facial features with a wide spectrum of "
            "hair colors (jet black through copper-auburn and golden-flaxen), engineered reverse sexual dimorphism "
            "(female [1.08, 1.13], male [0.90, 0.94]), 90% monozygotic twin dyads, Khrōma-Mīra Shroud-Ant chitin, "
            "and starry midnight-cobalt & solar-gold celestial panoply (12 symmetric M+F tiers)."
        ),
        "scale": 1.05,
        "ancestry": {
            "asian":     [0.48, 0.78],
            "caucasian": [0.22, 0.50],
            "african":   [0.02, 0.12],
        },
        "skin": ["#dfb795", "#cda07b", "#b88964", "#9e6f4c"],
        # Wide range of hair colors: jet black, espresso, chestnut, copper-auburn, flame-red, amber-gold, honey-blonde, pale flaxen
        "hair": [
            "#151110",
            "#2b1d15",
            "#4f3220",
            "#7c3c21",
            "#a65228",
            "#b8843b",
            "#d4ae6a",
            "#e2cca0",
        ],
        "eyes": ["#342014", "#58381d", "#8a6226", "#4e6a48", "#506b7a"],
        "grey": 0.52,
        "beard": 0.28,
        "morph": {
            "muscle": [0.20, 0.72],
            "weight": [-0.12, 0.35],
            "cheek-bones-decr-incr": [0.18, 0.65],
            "eye-eyefold-angle-down-up": [0.08, 0.55],
        },
        "styles": {
            "male": [
                "hair_s5_02_compact_martial_bun",
                "hair_s5_07_shaved_thick_nape_braid",
                "hair_s2_09_shaved_side_braid",
                "hair_barb_10_half_topknot_braided_mane",
                "hair_cm_08_wavy_half_topknot",
                "braid01",
                "ponytail01",
                "short04",
            ],
            "female": [
                "hair_f1_03_twin_shoulder_braids",
                "hair_f5_07_thick_twin_dutch_braids",
                "hair_f4_07_high_braided_crown_bun",
                "hair_f1_07_crown_to_back_braid",
                "hair_cf_04_parted_twin_back_braids",
                "hair_cf_06_thick_halo_braid_waves",
                "hair_f1_02_single_back_braid",
                "braid01",
                "fourstrandbraid",
            ],
        },
        "tiers": YONNI_TIERS,
        "tier_labels": YONNI_TIER_LABELS,
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    arms_manifest_path = HERE / "out" / "yonni_spear_queen_arms_manifest.json"
    assert arms_manifest_path.is_file(), f"Missing {arms_manifest_path}!"
    arms_data = json.loads(arms_manifest_path.read_text(encoding="utf-8"))
    arm_ids = {p["id"] for p in arms_data.get("props", [])}
    assert len(arm_ids) == 16, f"Expected 16 msh_yonni_* arms, found {len(arm_ids)}"

    with yonni_motif_scope():
        print("[yonni_native] Compiling 72 mpfb_male Yonni garments (12 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_yonni_for_sex("m")

        print("[yonni_native] Compiling 72 mpfb_female Yonni Spear-Queen garments (12 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_yonni_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 72 and len(female_items) == 72, f"Expected 72M+72F, got {len(male_items)}M+{len(female_items)}F!"

    # Verify hair IDs & morph targets against kit.json
    for body_id, sex_k in (("mpfb_male", "male"), ("mpfb_female", "female")):
        kit_j = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
        valid_hairs = {it["id"] for it in kit_j["items"] if it.get("slot") == "hair"}
        for hid in people_entry["styles"][sex_k]:
            assert hid in valid_hairs, f"Invalid {sex_k} hair ID '{hid}' not in {body_id}/kit.json!"

    # Verify Reverse Sexual Dimorphism scales, all 6 outfit slots, and 100% of all 16 `msh_yonni_*` arms!
    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    used_arms = set()
    for sex_key, id_map, exp_scale in (("male", m_ids, [0.90, 0.94]), ("female", f_ids, [1.08, 1.13])):
        for tid, outf in people_entry["outfits"][sex_key].items():
            assert outf.get("scale") == exp_scale, f"Wrong dimorphism scale on {sex_key}.{tid}: {outf.get('scale')}"
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in arm_ids, f"Unknown arm {pid} in {sex_key}.{tid}"
                    used_arms.add(pid)
    assert used_arms == arm_ids, f"Unmatched msh_yonni_* arms ({len(arm_ids - used_arms)} missing): {arm_ids - used_arms}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="yonni",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="yonni",
    )


if __name__ == "__main__":
    main()
