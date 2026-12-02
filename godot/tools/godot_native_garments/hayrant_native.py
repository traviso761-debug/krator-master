#!/usr/bin/env python3
"""Godot-Native Hayrant — Kuruneva `Suudme` & Cyber-Frontier Wardrobe Builder (`hayrant_native.py`).

Preserves all 10 existing `hayrant` (`hyr_*`) tiers in `godot/data/characters/peoples.json` and adds
6 bespoke Kuruneva `Suudme` + Hayrant Cyber-Frontier Godot-native v2 1K PBR + `UV2` beveled M+F tiers
(`6 tiers x 6 slots x 2 bodies = 72` `hyn_{m,f}_*` garments, `10 -> 16` tiers total):
  1. `kur_suud_lotus_dha_captain`     — R: `kur_suud_dha_sword`, L: `kur_suud_round_shield` (M) / `kur_suud_buckler` (F)
  2. `kur_suud_sunburst_longswordsman`— R: `kur_suud_longsword`, L: `kur_suud_curved_shield`
  3. `kur_suud_pagoda_rect_axeman`    — R: `kur_suud_axe`,       L: `kur_suud_rectangular_shield`
  4. `kur_suud_emerald_oval_spearman` — R: `kur_suud_spear`,     L: `kur_suud_oval_shield`
  5. `kur_suud_gullwing_archer`       — L: `kur_suud_bow` (auto-nocks `kur_suud_arrow`) + sculpted 3D Suudme back quiver
  6. `hayrant_yeti_cyber_warden`      — R: `msh_hayrant_yeti_boar_spear` (M) / `msh_hayrant_makiri_sword` (F), L: `msh_hayrant_cyber_tate`

Strict Non-Interference:
  - 0 files touched in `core/charactermodels/`
  - Does NOT touch `godot_native_peoples.json`, `godot_native_props.json`, `kit_godot_native.json`, or `base_godot_native.gshapes.bin`
  - Writes isolated manifest `godot/tools/godot_native_garments/out/hayrant_manifest.json`
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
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

from compiler import (
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit
from garments.paint import P, B, PN
from garments.types.torso import torso_tube, stand_collar, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import crown_band, brim, horn
from garments.types.accoutrements import tube as _acc_tube, rosette
from garments.types import plate_forge as pf

CULTURE_ID = "hayrant"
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
# 1. KURUNEVA SUUDME & HAYRANT CYBER PALETTE + PROCEDURAL & ON-DISK MOTIFS
# ===========================================================================================================
HYN_PALETTE_HEX: Dict[str, str] = {
    "hyn_suud_emerald":   "#164e3e",  # Imperial emerald-jade urushi lacquer matching kur_suud_*
    "hyn_suud_deep":      "#0e352a",  # Deep river-jade shadow lacquer
    "hyn_temple_gold":    "#dfb74c",  # Burnished lotus-calyx, pagoda & 16-ray sun gold
    "hyn_sun_brass":      "#c99d3e",  # Riveted golden-brass shield rim & S-guard
    "hyn_celadon_star":   "#e0ddd0",  # Inlaid ivory/celadon 8-petal floral star highlight
    "hyn_rattan_emerald": "#1d5d46",  # Dyed-emerald coiled basketry dish (`kur_suud_oval_shield`)
    "hyn_rattan_gold":    "#ceb570",  # Coiled golden-rattan stitched rim & arrow shaft
    "hyn_steel_boss":     "#c2cbd4",  # Mirror-brushed steel central shield boss
    "hyn_mahogany_rear":  "#402922",  # Dark river-hardwood & boot leather
    "hyn_ainu_indigo":    "#1a2738",  # Hayrant highland indigo attush cloth
    "hyn_cyber_teal":     "#226b68",  # Circuit E6 cyber-formline verdigris-teal accent
    "hyn_silver_appliq":  "#cfd6dc",  # Ainu silver-appliqué & brushed paktong plate
    "hyn_celadon_glaze":  "#9ebfb2",  # Mirabilis HV porcelain pin-insulator glaze
    "hyn_boar_bronze":    "#a8793a",  # Yeti-stopping boar-spear winged bronze
}

HYN_PATTERNS: Dict[str, str] = {
    "hyn_silver_applique": "hayrant/ainu-silver-applique",
    "hyn_cyber_a":         "hayrant/cyber-formline",
    "hyn_cyber_b":         "hayrant/cyber-formline.b",
    "hyn_cyber_c":         "hayrant/cyber-formline.c",
    "hyn_cloud_lotus":     "highlands/frieze-cloud-lotus",
    "hyn_crane_floral":    "highlands/crane-floral",
}
_HYN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_hyn_patterns() -> None:
    for k, rel in HYN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Hayrant pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_sheet_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _HYN_MOTIF_CACHE:
        rel = HYN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _HYN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _HYN_MOTIF_CACHE[key]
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


def _procedural_kur_suud_motif(style: str, w: int, h: int, fg: Any, bg: Any) -> np.ndarray:
    """Synthesize Kuruneva Suudme 16-ray sun + pagoda + lotus-waves & 8-petal celadon star bands."""
    H, W = max(int(h), 1), max(int(w), 1)
    v = np.linspace(0.0, 1.0, H, endpoint=False)[:, None]
    u = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]

    if style == "kur_suud_sun_pagoda_lotus":
        c_gold = np.asarray(srgb_hex_to_lin("#e2ba4f"), dtype=np.float64)[None, None, :]
        c_star = np.asarray(srgb_hex_to_lin("#e2dfd2"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        # Upper 16-ray rising sun (`v ~ 0.26`)
        dx_s = (u - 0.5) * 2.4
        dy_s = (v - 0.26) * 2.6
        rr_s = np.hypot(dx_s, dy_s)
        ang_s = np.arctan2(dy_s, dx_s)
        sun_core = (rr_s <= 0.18).astype(np.float64)
        sun_rays = np.exp(-((np.sin(ang_s * 8.0) * rr_s / 0.038) ** 2)) * ((rr_s > 0.18) & (rr_s <= 0.52)).astype(np.float64)
        # Mid tiered temple-pagoda spire silhouette (`v ~ 0.45..0.68`)
        au = np.abs(u - 0.5) * 2.0
        pagoda_w = 0.06 + 0.34 * np.clip((v - 0.42) / 0.28, 0.0, 1.0) + 0.05 * np.cos(v * 32.0 * math.pi)
        pagoda = ((v >= 0.42) & (v <= 0.70) & (np.abs(au - pagoda_w) < 0.045)).astype(np.float64)
        # Lower river waves & blooming lotus (`v ~ 0.72..0.94`)
        wave_p = (v * 9.0 + 0.14 * np.sin(u * 8.0 * math.pi)) % 1.0
        waves = np.exp(-(((wave_p - 0.5) / 0.13) ** 2)) * (v >= 0.70).astype(np.float64)
        lotus = ((np.hypot((u - 0.5) * 2.4, (v - 0.84) * 2.8) <= 0.26) & (v <= 0.90)).astype(np.float64)
        w_gold = np.clip(sun_core + sun_rays + pagoda + 0.75 * waves + 0.90 * lotus, 0.0, 1.0)[..., None]
        out = out * (1.0 - w_gold) + c_gold * w_gold
        # Lateral celadon star border columns
        lat_star = (((u < 0.10) | (u > 0.90)) & (((v * 8.0) % 1.0) < 0.45)).astype(np.float64)[..., None]
        return np.clip(out * (1.0 - 0.75 * lat_star) + c_star * (0.75 * lat_star), 0.0, 1.0)

    if style == "kur_suud_star_frieze":
        # 8-petal white/celadon snow-stars framed by double burnished-gold rails on emerald urushi
        c_gold = np.asarray(srgb_hex_to_lin("#dfb74c"), dtype=np.float64)[None, None, :]
        c_star = np.asarray(srgb_hex_to_lin("#e2dfd2"), dtype=np.float64)[None, None, :]
        lu = (((u * 8.0) % 1.0) - 0.5) * 2.0
        lv = (v - 0.5) * 2.0
        rr = np.hypot(lu, lv)
        ang = np.arctan2(lv, lu)
        petals = (rr <= 0.52 + 0.22 * np.cos(ang * 8.0)).astype(np.float64) * (rr >= 0.12).astype(np.float64)
        rails = ((v < 0.14) | (v > 0.86)).astype(np.float64)[..., None]
        out = bg_c * (1.0 - 0.88 * petals[..., None]) + c_star * (0.88 * petals[..., None])
        return np.clip(out * (1.0 - 0.90 * rails) + c_gold * (0.90 * rails), 0.0, 1.0)

    # `kur_suud_emerald_basketry`: coiled emerald rattan dish with golden-rattan stitched bands & lotus center
    coil = 0.88 + 0.12 * np.cos(v * 30.0 * math.pi)
    stitch = (((u * 24.0) % 1.0) < 0.18).astype(np.float64) * ((v < 0.18) | (v > 0.82)).astype(np.float64)
    out = bg_c * coil[..., None]
    return np.clip(out * (1.0 - 0.85 * stitch[..., None]) + fg_c * (0.85 * stitch[..., None]), 0.0, 1.0)


@contextmanager
def hyn_motif_scope():
    verify_hyn_patterns()
    register_palette(HYN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in HYN_PATTERNS:
            return _sample_sheet_motif(base, w, h, fg, bg, aspect=aspect)
        if base in ("kur_suud_sun_pagoda_lotus", "kur_suud_star_frieze", "kur_suud_emerald_basketry"):
            return _procedural_kur_suud_motif(base, w, h, fg, bg)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. GEOMETRY & LAYER-AUDIT CONFORMANCE HELPERS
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


def _restore_nonmetal_paint(parts_or_part: Any, paint: Any) -> Any:
    for pt in _flat([parts_or_part]):
        pt.paint = paint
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
        r_prof[idx_r] = np.interp(
            ang_grid,
            np.concatenate([aa[ord_a] - 2.0 * math.pi, aa[ord_a], aa[ord_a] + 2.0 * math.pi]),
            np.tile(rr[ord_a], 3),
        )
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
        return (1.0 - tz) * ((1.0 - ta) * r_prof[i_lo, j0] + ta * r_prof[i_lo, j1]) + tz * (
            (1.0 - ta) * r_prof[i_hi, j0] + ta * r_prof[i_hi, j1]
        )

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
        P_top = sp.P[: min(5, sp.P.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s.extend([P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)])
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


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.0155) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=14,
            ease_end=0.0078, start_back=0.055, path=[a, e, e + (h - e) * 0.84], bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0095) -> Part:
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
                dx, dy = float(b_pt.P[r_i, c_i, 0] - c2[0]), float(b_pt.P[r_i, c_i, 1] - c2[1])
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
                            s.P[r_i, c_i] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr)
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


def _lotus_umbo_rosette(name: str, ctr: np.ndarray, n_out: np.ndarray, side_v: np.ndarray, radius: float, gold_paint: Any, steel_paint: Any, joint: Optional[str] = "Head", role: Optional[str] = None) -> List[Part]:
    """Sculpted 12-petal burnished gold lotus + central mirror-steel boss matching `kur_suud_round_shield`!"""
    calyx = rosette(f"{name}_lotus", ctr + n_out * 0.003, n_out, side_v, radius, gold_paint, n=12, thick=0.009, rigid_joint=joint)
    boss = rosette(f"{name}_umbo", ctr + n_out * 0.008, n_out, side_v, radius * 0.48, steel_paint, n=14, thick=0.009, rigid_joint=joint)
    if role is not None:
        for p in (calyx, boss):
            p.role = role
            p.no_conform = True
    return [calyx, boss]


def _chest_lotus_umbo(name: str, z_pos: float, radius: float, gold_paint: Any, steel_paint: Any, host_parts: Any) -> List[Part]:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.024) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.024) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    ctr = np.array([float(c2[0]), y_front - 0.0042, float(z_pos)], dtype=np.float64)
    return _lotus_umbo_rosette(name, ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), radius, gold_paint, steel_paint, joint=None, role="band")


def _sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, f0=f0, ease=ease))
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
                else:
                    c28.P[r_i] = ctr + d * ((nrm + (0.0080 if r_i == 0 else 0.0073)) / np.maximum(nrm, 1e-6))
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


def _tucked_trousers(gid: str, paint: Any, ease: float = 0.012, bag: float = 0.006) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=0.0078, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _clean_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0090, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0010)
    return bt


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23)) -> Tuple[List[Part], np.ndarray]:
    zc = core.CHEST - 0.012
    hw, hh = 0.5 * float(size[0]), 0.5 * float(size[2])
    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.056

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


def _dorsal_cylinder(name: str, p_mount: np.ndarray, dx: float, dz: float, radius: float, height: float, paint: Any, tilt_x: float = 0.0) -> Part:
    cy = float(p_mount[1]) + float(radius) - 0.0030
    c = np.array([float(p_mount[0]) + dx, cy, float(p_mount[2]) + dz], dtype=np.float64)
    p0 = c + np.array([math.sin(tilt_x) * 0.5 * height, 0.0, math.cos(tilt_x) * 0.5 * height])
    p1 = c - np.array([math.sin(tilt_x) * 0.5 * height, 0.0, math.cos(tilt_x) * 0.5 * height])
    pt = tube(name, [p0, 0.5 * (p0 + p1), p1], [radius, radius * 0.96, radius * 0.92], paint, n=16, rigid_joint="Spine2")
    pt.role = "drape"
    pt.no_conform = True
    return pt


def _dorsal_box(name: str, p_mount: np.ndarray, dx: float, dz: float, width: float, height: float, depth: float, paint: Any) -> Part:
    cy = float(p_mount[1]) + 0.5 * float(depth) - 0.0030
    c = np.array([float(p_mount[0]) + dx, cy, float(p_mount[2]) + dz], dtype=np.float64)
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_arr = np.array(ring, dtype=np.float64)
    rows = [
        c + np.array([0.0, 0.0, z_off]) + ring_arr * sc
        for z_off, sc in (
            (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
            (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
        )
    ]
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt


def _scapula_war_cape(gid: str, paint: Any) -> Part:
    zt, zb = core.SHOULDER - 0.006, core.CROTCH - 0.04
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


def _hyn_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d
    return compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
    )


# ===========================================================================================================
# 3. SIX KURUNEVA SUUDME & HAYRANT CYBER-FRONTIER M+F TIERS (`72` GARMENTS: `36M + 36F`)
# ===========================================================================================================
def build_hayrant_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_suud_royal = P(
        "hyn_suud_emerald", 0.04, fabric="armor.lamellar.urushi",
        bands=[
            B("top", 0.00, 0.055, "kur_suud_star_frieze", "hyn_celadon_star", "hyn_suud_emerald"),
            B("bottom", 0.00, 0.075, "kur_suud_star_frieze", "hyn_celadon_star", "hyn_suud_emerald"),
        ],
        panels=[PN(0.28, 0.72, "kur_suud_sun_pagoda_lotus", "hyn_temple_gold", "hyn_suud_emerald")],
    )
    p_suud_emerald = P(
        "hyn_suud_emerald", 0.04, fabric="armor.lamellar.urushi",
        bands=[B("bottom", 0.00, 0.055, "kur_suud_star_frieze", "hyn_celadon_star", "hyn_suud_emerald")],
    )
    p_suud_basketry = P(
        "hyn_rattan_emerald", 0.08, fabric="straw.reed.plaited",
        bands=[B("bottom", 0.00, 0.065, "kur_suud_emerald_basketry", "hyn_rattan_gold", "hyn_rattan_emerald")],
    )
    p_rattan_gold = P("hyn_rattan_gold", 0.07, fabric="straw.plaited")
    p_gold = P("hyn_temple_gold", 0.03, fabric="metal.gold")
    p_brass = P("hyn_sun_brass", 0.04, fabric="metal.brass")
    p_steel = P("hyn_steel_boss", 0.03, fabric="metal.steel")
    p_river_silk = P(
        "hyn_suud_deep", 0.06, fabric="cloth.brocade.damask",
        bands=[B("bottom", 0.00, 0.065, "hyn_cloud_lotus", "hyn_temple_gold", "hyn_suud_emerald")],
    )
    p_leather = P("hyn_mahogany_rear", 0.06, fabric="leather.polished")

    # Hayrant Cyber-Formline & Ainu Silver-Appliqué recipes (Tier 6)
    p_cyber_plate = P(
        "hyn_ainu_indigo", 0.05, fabric="armor.ancient.hex_weave",
        bands=[
            B("top", 0.00, 0.055, "hyn_silver_applique", "hyn_silver_appliq", "hyn_ainu_indigo"),
            B("bottom", 0.00, 0.075, "hyn_cyber_a", "hyn_cyber_teal", "hyn_ainu_indigo"),
        ],
    )
    p_silver = P("hyn_silver_appliq", 0.03, fabric="metal.paktong.brushed")
    p_boar_bronze = P("hyn_boar_bronze", 0.04, fabric="metal.bronze")
    p_celadon_porc = P("hyn_celadon_glaze", 0.02, fabric="ceramic.mask.porcelain")
    p_ainu_cloth = P(
        "hyn_ainu_indigo", 0.08, fabric="cloth.bark.cedar",
        bands=[B("bottom", 0.00, 0.20, "hyn_silver_applique", "hyn_silver_appliq", "hyn_ainu_indigo")],
    )

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `kur_suud_lotus_dha_captain` (R: kur_suud_dha_sword, L: round_shield [M] / buckler [F])
    # -------------------------------------------------------------------------------------------------------
    g_h1 = f"hyn_{s}_suud_lotus_kabuto"
    h1_parts = pf.forged_galea(
        g_h1, p_suud_emerald, p_gold, crest_paint=p_gold, transverse=False,
        cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    _, fwd1, rgt1, up1, _, _, _, _ = pf._skull_basis()
    p_fr1 = h1_parts[0].P[3, h1_parts[0].P.shape[1] // 4].copy() + fwd1 * 0.005 + up1 * 0.010
    h1_parts.extend(_lotus_umbo_rosette(f"{g_h1}_lotus", p_fr1, fwd1, rgt1, 0.026, p_gold, p_steel, joint="Head"))
    items.append(_hyn_compile(g_h1, "Kuruneva Suudme Gilded-Lotus Emerald Kabuto", "head", h1_parts, covers_hair=True))

    g_t1 = f"hyn_{s}_suud_lotus_cuirass"
    c1, ov_fn1 = pf.forged_cuirass(g_t1, p_suud_royal, p_gold, style="lamellar")
    slv1 = _tapered_sleeves(g_t1, p_river_silk)
    _tag_pbr(slv1, pattern="highlands/frieze-cloud-lotus", pat_albedo_mix=0.38)
    _pre_expand_trunk_for_sleeves(c1, slv1)
    gorg1 = pf.forged_gorget(f"{g_t1}_gorget", p_gold, p_suud_emerald, [c1])
    pauld1 = pf.forged_pauldrons(f"{g_t1}_lotus_sode", p_gold, p_suud_emerald, lames=4, haute_piece=True, besagew=True)
    belt1 = _proud_belt(f"{g_t1}_obi", core.WAIST + 0.025, core.WAIST - 0.035, p_gold, [c1])
    lotus1 = _chest_lotus_umbo(f"{g_t1}_umbo", core.CHEST + 0.014, 0.028, p_gold, p_steel, [c1])
    items.append(_hyn_compile(
        g_t1, "Kuruneva Suudme Lotus-Calyx & Emerald-Urushi Cuirass", "torso",
        [c1, slv1, ov_fn1(c1), gorg1, pauld1, belt1, lotus1],
    ))

    g_gl1 = f"hyn_{s}_suud_lotus_gauntlets"
    items.append(_hyn_compile(
        g_gl1, "Kuruneva Suudme Floral-Star Emerald & Gold Gauntlets", "gloves",
        pf.forged_plate_gauntlets(g_gl1, p_suud_emerald, p_gold, finger_paint=p_leather, couter=True),
    ))

    g_lg1 = f"hyn_{s}_suud_lotus_kusazuri"
    lg1_parts = pf.forged_pteruges_skirt(
        g_lg1, p_suud_emerald, p_river_silk, metal_trim_paint=p_gold,
        n_straps=16, with_tassets=True, tasset_paint=p_gold,
    )
    items.append(_hyn_compile(g_lg1, "Kuruneva Suudme Gilded-Lotus Kusazuri & Tassets", "legs", lg1_parts, legged=True))

    g_ft1 = f"hyn_{s}_suud_lotus_greaves"
    items.append(_hyn_compile(
        g_ft1, "Kuruneva Suudme Steel-Boss Emerald Greaves & Boots", "feet",
        pf.forged_greaves_and_sabatons(g_ft1, p_suud_emerald, trim_paint=p_gold, boot_leather_paint=p_leather, poleyn=True, sabatons=False),
    ))

    g_bk1 = f"hyn_{s}_suud_lotus_standard_pack"
    pad1, pm1 = _dorsal_pad(g_bk1, p_leather)
    box1 = _dorsal_box(f"{g_bk1}_reliquary", pm1, 0.0, 0.0, 0.16, 0.24, 0.068, p_suud_royal)
    lt_b1 = _lotus_umbo_rosette(f"{g_bk1}_lotus", pm1 + np.array([0.0, 0.070, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_gold, p_steel, joint="Spine2", role="drape")
    items.append(_hyn_compile(g_bk1, "Kuruneva Suudme Lotus-Umbo River-Court Standard Case", "back", [pad1, box1, lt_b1]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `kur_suud_sunburst_longswordsman` (R: kur_suud_longsword, L: kur_suud_curved_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h2 = f"hyn_{s}_suud_sunburst_helm"
    h2_parts = pf.forged_galea(
        g_h2, p_suud_emerald, p_gold, visor_style="praetorian_mask", visor_paint=p_gold,
        cheek_guards=False, neck_guard=True, brow_peak=False, crest_paint=p_gold, transverse=True, brow_f=0.63,
    )
    items.append(_hyn_compile(
        g_h2, "Kuruneva Suudme Solar-Mask & Gold-Crest Court Helm", "head",
        h2_parts, covers_hair=True, covers_face=True,
    ))

    g_t2 = f"hyn_{s}_suud_sunburst_plate"
    c2, ov_fn2 = pf.forged_cuirass(g_t2, p_suud_royal, p_gold, style="talia_plate", plackart=True, rivets=True)
    slv2 = _tapered_sleeves(g_t2, p_river_silk)
    _tag_pbr(slv2, pattern="highlands/crane-floral", pat_albedo_mix=0.40)
    _pre_expand_trunk_for_sleeves(c2, slv2)
    gorg2 = pf.forged_gorget(f"{g_t2}_gorget", p_suud_emerald, p_gold, [c2])
    pauld2 = pf.forged_pauldrons(f"{g_t2}_pauld", p_suud_emerald, p_gold, lames=4, haute_piece=True, besagew=True)
    belt2 = _proud_belt(f"{g_t2}_belt", core.WAIST + 0.025, core.WAIST - 0.035, p_gold, [c2], clearance=0.0145)
    items.append(_hyn_compile(
        g_t2, "Kuruneva Suudme 16-Ray Rising-Sun & Pagoda Breastplate", "torso",
        [c2, slv2, ov_fn2(c2), gorg2, pauld2, belt2],
    ))

    g_gl2 = f"hyn_{s}_suud_sunburst_gauntlets"
    items.append(_hyn_compile(
        g_gl2, "Kuruneva Suudme Burnished-Gold & Emerald Court Gauntlets", "gloves",
        pf.forged_plate_gauntlets(g_gl2, p_gold, p_suud_emerald, finger_paint=p_leather, couter=True),
    ))

    g_lg2 = f"hyn_{s}_suud_sunburst_tassets"
    tr2 = _tucked_trousers(g_lg2, p_river_silk, ease=0.013)
    _tag_pbr(tr2, pattern="highlands/frieze-cloud-lotus", pat_albedo_mix=0.38)
    tas2 = pf.forged_tassets(g_lg2, p_suud_royal, trim_paint=p_gold, lames=4, ease=0.028)
    items.append(_hyn_compile(g_lg2, "Kuruneva Suudme Solar-Crest Tassets & Brocade Breeches", "legs", tr2 + tas2, legged=True))

    g_ft2 = f"hyn_{s}_suud_sunburst_sabatons"
    items.append(_hyn_compile(
        g_ft2, "Kuruneva Suudme Gilded-Sabaton & Emerald Greaves", "feet",
        pf.forged_greaves_and_sabatons(g_ft2, p_suud_emerald, trim_paint=p_gold, boot_leather_paint=p_leather, poleyn=True, sabatons=True),
    ))

    g_bk2 = f"hyn_{s}_suud_sunburst_cape"
    items.append(_hyn_compile(g_bk2, "Kuruneva Suudme Rising-Sun & Pagoda Court Mantle", "back", [_scapula_war_cape(g_bk2, p_suud_royal)]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `kur_suud_pagoda_rect_axeman` (R: kur_suud_axe, L: kur_suud_rectangular_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h3 = f"hyn_{s}_suud_pagoda_helm"
    h3_parts = pf.forged_galea(
        g_h3, p_suud_emerald, p_brass, crest_paint=p_brass, transverse=False,
        cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    items.append(_hyn_compile(g_h3, "Kuruneva Suudme Temple-Spire Comb Axeman Helm", "head", h3_parts, covers_hair=True))

    g_t3 = f"hyn_{s}_suud_pagoda_brigandine"
    c3, ov_fn3 = pf.forged_cuirass(g_t3, p_suud_royal, p_brass, style="uruk_slab", rivets=True)
    slv3 = _tapered_sleeves(g_t3, p_river_silk)
    _pre_expand_trunk_for_sleeves(c3, slv3)
    gorg3 = pf.forged_gorget(f"{g_t3}_gorget", p_brass, p_suud_emerald, [c3])
    pauld3 = pf.forged_pauldrons(f"{g_t3}_pauld", p_suud_emerald, p_brass, lames=3, haute_piece=True)
    sash3 = _proud_crossed_sash(f"{g_t3}_baldric", p_suud_emerald, [c3], width=0.054)
    belt3 = _proud_belt(f"{g_t3}_belt", core.WAIST + 0.025, core.WAIST - 0.034, p_brass, [c3], clearance=0.0145)
    items.append(_hyn_compile(
        g_t3, "Kuruneva Suudme Pagoda-Plank & Floral-Star Brigandine", "torso",
        [c3, slv3, ov_fn3(c3), gorg3, pauld3, sash3, belt3],
    ))

    g_gl3 = f"hyn_{s}_suud_pagoda_vambraces"
    items.append(_hyn_compile(
        g_gl3, "Kuruneva Suudme Floral-Star Emerald Axeman Vambraces", "gloves",
        _sealed_gloves(g_gl3, p_suud_emerald, p_leather) + pf.forged_vambraces(f"{g_gl3}_vb", p_suud_emerald, p_brass, couter=True),
    ))

    g_lg3 = f"hyn_{s}_suud_pagoda_kilt"
    lg3_parts = pf.forged_pteruges_skirt(
        g_lg3, p_suud_royal, p_river_silk, metal_trim_paint=p_brass, n_straps=16, with_tassets=False,
    )
    items.append(_hyn_compile(g_lg3, "Kuruneva Suudme Pagoda-Wave Plank Kilt & Breeches", "legs", lg3_parts, legged=True))

    g_ft3 = f"hyn_{s}_suud_pagoda_greaves"
    items.append(_hyn_compile(
        g_ft3, "Kuruneva Suudme Brass-Rimmed Emerald Axeman Greaves", "feet",
        pf.forged_greaves_and_sabatons(g_ft3, p_suud_emerald, trim_paint=p_brass, boot_leather_paint=p_leather, poleyn=True, sabatons=False),
    ))

    g_bk3 = f"hyn_{s}_suud_pagoda_chest_pack"
    pad3, pm3 = _dorsal_pad(g_bk3, p_leather)
    chest3 = _dorsal_box(f"{g_bk3}_plank_box", pm3, 0.0, 0.0, 0.20, 0.24, 0.064, p_suud_royal)
    cyl3_l = _dorsal_cylinder(f"{g_bk3}_lotus_cyl_l", pm3, -0.088, 0.01, 0.018, 0.28, p_brass)
    cyl3_r = _dorsal_cylinder(f"{g_bk3}_lotus_cyl_r", pm3, 0.088, 0.01, 0.018, 0.28, p_brass)
    items.append(_hyn_compile(g_bk3, "Kuruneva Suudme Pagoda-Plank & Lotus-Ferrule Pack", "back", [pad3, chest3, cyl3_l, cyl3_r]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `kur_suud_emerald_oval_spearman` (R: kur_suud_spear, L: kur_suud_oval_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h4 = f"hyn_{s}_suud_rattan_jingasa"
    bowl4 = pf.forged_skull_bowl(f"{g_h4}_bowl", p_suud_basketry, f_brow=0.63, f_low=-0.07, ease=0.0175, medial_comb=0.0020)
    bowl4.paint = p_suud_basketry
    rb4 = crown_band(f"{g_h4}_band", p_rattan_gold, 0.62, 0.69, ease=0.021, flare=0.005, rows=4, n=42)
    br4 = brim(f"{g_h4}_brim", 0.635, 0.068, p_rattan_gold, ease=0.020, rows=6, n=42, droop=0.016)
    _, fwd4, rgt4, up4, _, _, _, _ = pf._skull_basis()
    p_fr4 = bowl4.P[4, bowl4.P.shape[1] // 4].copy() + fwd4 * 0.005 + up4 * 0.010
    lt4 = _lotus_umbo_rosette(f"{g_h4}_lotus", p_fr4, fwd4, rgt4, 0.022, p_gold, p_steel, joint="Head")
    items.append(_hyn_compile(g_h4, "Kuruneva Suudme Dyed-Emerald Basketry & Gold-Rattan Jingasa", "head", [bowl4, rb4, br4, lt4], covers_hair=True))

    g_t4 = f"hyn_{s}_suud_basketry_cuirass"
    c4, ov_fn4 = pf.forged_cuirass(g_t4, p_suud_emerald, p_gold, style="segmentata", rivets=True)
    slv4 = _tapered_sleeves(g_t4, p_river_silk)
    _pre_expand_trunk_for_sleeves(c4, slv4)
    col4 = stand_collar(f"{g_t4}_collar", p_rattan_gold, high=0.034)
    pauld4 = _restore_nonmetal_paint(
        pf.forged_pauldrons(f"{g_t4}_rattan_sode", p_suud_basketry, p_rattan_gold, lames=3, haute_piece=False),
        p_suud_basketry,
    )
    belt4 = _proud_belt(f"{g_t4}_belt", core.WAIST + 0.025, core.WAIST - 0.033, p_rattan_gold, [c4])
    items.append(_hyn_compile(
        g_t4, "Kuruneva Suudme Emerald-Lacquer & Coiled-Rattan Spearman Cuirass", "torso",
        [c4, slv4, ov_fn4(c4), col4, pauld4, belt4],
    ))

    g_gl4 = f"hyn_{s}_suud_rattan_bracers"
    items.append(_hyn_compile(
        g_gl4, "Kuruneva Suudme Coiled-Rattan & Emerald Spearman Bracers", "gloves",
        _sealed_gloves(g_gl4, p_suud_basketry, p_rattan_gold),
    ))

    g_lg4 = f"hyn_{s}_suud_basketry_tassets"
    tr4 = _tucked_trousers(g_lg4, p_river_silk, ease=0.012)
    tas4 = _restore_nonmetal_paint(
        pf.forged_tassets(g_lg4, p_suud_basketry, trim_paint=p_rattan_gold, lames=3, ease=0.027),
        p_suud_basketry,
    )
    items.append(_hyn_compile(g_lg4, "Kuruneva Suudme Dyed-Emerald Basketry Tassets & Trews", "legs", tr4 + tas4, legged=True))

    g_ft4 = f"hyn_{s}_suud_river_boots"
    items.append(_hyn_compile(
        g_ft4, "Kuruneva Suudme Golden-Rattan Cuffed River Warboots", "feet",
        _clean_boots(g_ft4, p_leather, p_suud_emerald, cuff_paint=p_rattan_gold, top=0.37),
    ))

    g_bk4 = f"hyn_{s}_suud_basketry_creel"
    pad4, pm4 = _dorsal_pad(g_bk4, p_leather)
    bask4 = _dorsal_cylinder(f"{g_bk4}_basket", pm4, 0.0, -0.01, 0.070, 0.24, p_suud_basketry)
    rim4 = _dorsal_cylinder(f"{g_bk4}_gold_rim", pm4, 0.0, 0.11, 0.074, 0.032, p_rattan_gold)
    items.append(_hyn_compile(g_bk4, "Kuruneva Suudme Dyed-Emerald & Gold-Rattan Pannier", "back", [pad4, bask4, rim4]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `kur_suud_gullwing_archer` (L: kur_suud_bow + sculpted 3D Emerald-Gold Pagoda Back Quiver!)
    # -------------------------------------------------------------------------------------------------------
    g_h5 = f"hyn_{s}_suud_archer_cap"
    bowl5 = pf.forged_skull_bowl(f"{g_h5}_cap", p_suud_emerald, f_brow=0.64, f_low=-0.08, ease=0.0175, medial_comb=0.0018)
    band5 = crown_band(f"{g_h5}_band", p_gold, 0.63, 0.70, ease=0.021, flare=0.004, rows=4, n=42)
    items.append(_hyn_compile(g_h5, "Kuruneva Suudme Floral-Star Emerald Archer Cap", "head", [bowl5, band5], covers_hair=True))

    g_t5 = f"hyn_{s}_suud_archer_dogi"
    tr5 = torso_tube(f"{g_t5}_trunk", core.TOP - 0.004, core.WAIST - 0.050, 0.020, p_suud_royal, n=52, rows=22)
    slv5 = _tapered_sleeves(g_t5, p_river_silk, ease=0.0135)
    _tag_pbr(slv5, pattern="highlands/crane-floral", pat_albedo_mix=0.38)
    _pre_expand_trunk_for_sleeves(tr5, slv5)
    col5 = stand_collar(f"{g_t5}_collar", p_gold, high=0.032)
    pauld5 = pf.forged_pauldrons(f"{g_t5}_r_lotus_cop", p_gold, p_suud_emerald, sides=(R,), lames=3, haute_piece=False)
    sash5 = _proud_crossed_sash(f"{g_t5}_bowstrap", p_rattan_gold, [tr5], width=0.048)
    belt5 = _proud_belt(f"{g_t5}_obi", core.WAIST + 0.024, core.WAIST - 0.032, p_suud_emerald, [tr5], clearance=0.014)
    items.append(_hyn_compile(
        g_t5, "Kuruneva Suudme Gull-Wing Emerald & Gold Archer Dogi", "torso",
        [tr5, slv5, col5, pauld5, sash5, belt5],
    ))

    g_gl5 = f"hyn_{s}_suud_yugake_gloves"
    items.append(_hyn_compile(
        g_gl5, "Kuruneva Suudme Gold-Trimmed Emerald Yugake Gloves", "gloves",
        _sealed_gloves(g_gl5, p_suud_emerald, p_gold),
    ))

    g_lg5 = f"hyn_{s}_suud_archer_breeches"
    tr5_lg = _tucked_trousers(g_lg5, p_river_silk, ease=0.011, bag=0.005)
    items.append(_hyn_compile(g_lg5, "Kuruneva Suudme Floral-Star River-Archer Breeches", "legs", tr5_lg, legged=True))

    g_ft5 = f"hyn_{s}_suud_archer_boots"
    items.append(_hyn_compile(
        g_ft5, "Kuruneva Suudme Gold-Laced Emerald Stalker Boots", "feet",
        _clean_boots(g_ft5, p_leather, p_suud_emerald, cuff_paint=p_gold, top=0.35),
    ))

    g_bk5 = f"hyn_{s}_suud_quiver_pack"
    pad5, pm5 = _dorsal_pad(g_bk5, p_leather, size=(0.17, 0.040, 0.22))
    quiv5 = _dorsal_cylinder(f"{g_bk5}_quiver", pm5, 0.025, -0.01, 0.044, 0.30, p_suud_royal, tilt_x=0.18)
    q_rim5 = _dorsal_cylinder(f"{g_bk5}_gold_throat", pm5, 0.050, 0.13, 0.048, 0.038, p_gold, tilt_x=0.18)
    p_em_fletch = P("hyn_suud_emerald", 0.04, fabric="plumage.feathers.raptor")
    arrows5 = [
        _dorsal_cylinder(f"{g_bk5}_arr_{k_a}", pm5, 0.062 + dx_a, 0.19, 0.0055, 0.11, p_em_fletch, tilt_x=0.18)
        for k_a, dx_a in enumerate((-0.018, -0.006, 0.006, 0.018))
    ]
    items.append(_hyn_compile(
        g_bk5, "Kuruneva Suudme Pagoda & Lotus Emerald Arrow Quiver", "back",
        [pad5, quiv5, q_rim5, arrows5],
    ))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `hayrant_yeti_cyber_warden` (R: yeti_boar_spear [M] / makiri_sword [F], L: msh_hayrant_cyber_tate)
    # -------------------------------------------------------------------------------------------------------
    g_h6 = f"hyn_{s}_cyber_yeti_helm"
    h6_parts = pf.forged_galea(
        g_h6, p_silver, p_boar_bronze, crest_paint=p_celadon_porc, transverse=False,
        cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True,
        goggles_lens_paint=p_celadon_porc, brow_f=0.63,
    )
    items.append(_hyn_compile(g_h6, "Hayrant Celadon-Insulator & Silver Cyber-Warden Helm", "head", h6_parts, covers_hair=True))

    g_t6 = f"hyn_{s}_cyber_formline_cuirass"
    c6, ov_fn6 = pf.forged_cuirass(g_t6, p_cyber_plate, p_silver, style="ancient_hex", plackart=True, rivets=True)
    _tag_pbr(c6, pattern="hayrant/cyber-formline", pat_albedo_mix=0.44)
    slv6 = _tapered_sleeves(g_t6, p_ainu_cloth)
    _tag_pbr(slv6, pattern="hayrant/ainu-silver-applique", pat_albedo_mix=0.45)
    _pre_expand_trunk_for_sleeves(c6, slv6)
    gorg6 = pf.forged_gorget(f"{g_t6}_gorget", p_silver, p_boar_bronze, [c6])
    pauld6 = pf.forged_pauldrons(f"{g_t6}_pauld", p_cyber_plate, p_silver, lames=4, haute_piece=True, besagew=True)
    _tag_pbr(pauld6, pattern="hayrant/cyber-formline.b", pat_albedo_mix=0.36)
    belt6 = _proud_belt(f"{g_t6}_belt", core.WAIST + 0.025, core.WAIST - 0.035, p_boar_bronze, [c6], clearance=0.0145)
    items.append(_hyn_compile(
        g_t6, "Hayrant Cyber-Formline & Silver-Applique Veilpass Cuirass", "torso",
        [c6, slv6, ov_fn6(c6), gorg6, pauld6, belt6],
    ))

    g_gl6 = f"hyn_{s}_cyber_makiri_vambraces"
    items.append(_hyn_compile(
        g_gl6, "Hayrant Silver-Applique & Bronze Makiri Vambraces", "gloves",
        _sealed_gloves(g_gl6, p_ainu_cloth, p_leather) + pf.forged_vambraces(f"{g_gl6}_vb", p_silver, p_boar_bronze, couter=True),
    ))

    g_lg6 = f"hyn_{s}_cyber_tassets"
    tr6 = _tucked_trousers(g_lg6, p_ainu_cloth, ease=0.013)
    _tag_pbr(tr6, pattern="hayrant/ainu-silver-applique", pat_albedo_mix=0.40)
    tas6 = pf.forged_tassets(g_lg6, p_cyber_plate, trim_paint=p_silver, lames=4, ease=0.028)
    _tag_pbr(tas6, pattern="hayrant/cyber-formline.c", pat_albedo_mix=0.38)
    items.append(_hyn_compile(g_lg6, "Hayrant Cyber-Formline Tassets & Silver-Applique Breeches", "legs", tr6 + tas6, legged=True))

    g_ft6 = f"hyn_{s}_cyber_crag_greaves"
    items.append(_hyn_compile(
        g_ft6, "Hayrant Winged-Bronze & Silver Veilpass Snow-Greaves", "feet",
        pf.forged_greaves_and_sabatons(g_ft6, p_silver, trim_paint=p_boar_bronze, boot_leather_paint=p_leather, poleyn=True, sabatons=True),
    ))

    g_bk6 = f"hyn_{s}_cyber_insulator_rig"
    pad6, pm6 = _dorsal_pad(g_bk6, p_leather, size=(0.19, 0.042, 0.24))
    pylon6 = _dorsal_box(f"{g_bk6}_tate_box", pm6, 0.0, 0.0, 0.18, 0.24, 0.064, p_cyber_plate)
    _tag_pbr(pylon6, pattern="hayrant/cyber-formline", pat_albedo_mix=0.44)
    ins_l = _dorsal_cylinder(f"{g_bk6}_insul_l", pm6, -0.072, 0.08, 0.024, 0.16, p_celadon_porc)
    ins_r = _dorsal_cylinder(f"{g_bk6}_insul_r", pm6, 0.072, 0.08, 0.024, 0.16, p_celadon_porc)
    items.append(_hyn_compile(g_bk6, "Hayrant HV Celadon Pin-Insulator & Cyber-Formline Pack", "back", [pad6, pylon6, ins_l, ins_r]))

    return items


# ===========================================================================================================
# 4. PRESERVE ALL 10 EXISTING `hayrant` TIERS + APPEND 6 NEW TIERS (`pc_veilpass_fence` STRICTLY LAST!)
# ===========================================================================================================
NEW_HYN_SHARES: List[Tuple[str, float]] = [
    ("kur_suud_lotus_dha_captain", 0.050),
    ("kur_suud_sunburst_longswordsman", 0.050),
    ("kur_suud_pagoda_rect_axeman", 0.050),
    ("kur_suud_emerald_oval_spearman", 0.050),
    ("kur_suud_gullwing_archer", 0.045),
    ("hayrant_yeti_cyber_warden", 0.055),
]

NEW_HYN_LABELS: Dict[str, str] = {
    "kur_suud_lotus_dha_captain": "Kuruneva Suudme Gilded-Lotus Dha & Umbo Captain",
    "kur_suud_sunburst_longswordsman": "Kuruneva Suudme Rising-Sun Longsword & Heater Guard",
    "kur_suud_pagoda_rect_axeman": "Kuruneva Suudme Pagoda-Shield & Bearded-Axe Heavy",
    "kur_suud_emerald_oval_spearman": "Kuruneva Suudme Emerald-Basketry Shield & Lotus Spearman",
    "kur_suud_gullwing_archer": "Kuruneva Suudme Gull-Wing Composite Bow & Emerald Archer",
    "hayrant_yeti_cyber_warden": "Hayrant Cyber-Tate, Makiri & Yeti Boar-Spear Warden",
}


# Suudme Kuruneva admixed with Lower Ria: golden-brown to darker Lower Ria bronze/deep-brown skin,
# brown & red-brown/auburn hair, and a wide range of eye colors!
KUR_SUUDME_SKIN: List[str] = ["#c99864", "#b27e50", "#96633c", "#7a4c2d", "#5e3820"]
KUR_SUUDME_HAIR: List[str] = ["#2e1e15", "#462d1e", "#5c3a25", "#6e311e", "#843a23", "#964429"]
KUR_WIDE_EYES: List[str] = ["#382214", "#634120", "#8c6428", "#4a683c", "#37655e", "#496580", "#6e7682"]


def _new_hyn_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    captain_shield = "kur_suud_round_shield" if s == "m" else "kur_suud_buckler"
    cyber_weapon = "msh_hayrant_yeti_boar_spear" if s == "m" else "msh_hayrant_makiri_sword"
    suud_pheno = {
        "skin": KUR_SUUDME_SKIN,
        "hair_colors": KUR_SUUDME_HAIR,
        "eye_colors": KUR_WIDE_EYES,
    }
    return {
        "kur_suud_lotus_dha_captain": {
            "head": f"hyn_{s}_suud_lotus_kabuto",
            "torso": f"hyn_{s}_suud_lotus_cuirass",
            "gloves": f"hyn_{s}_suud_lotus_gauntlets",
            "legs": f"hyn_{s}_suud_lotus_kusazuri",
            "feet": f"hyn_{s}_suud_lotus_greaves",
            "back": f"hyn_{s}_suud_lotus_standard_pack",
            "region": "kuran_horu",
            **suud_pheno,
            "hold": {"R": "kur_suud_dha_sword", "L": captain_shield},
        },
        "kur_suud_sunburst_longswordsman": {
            "head": f"hyn_{s}_suud_sunburst_helm",
            "torso": f"hyn_{s}_suud_sunburst_plate",
            "gloves": f"hyn_{s}_suud_sunburst_gauntlets",
            "legs": f"hyn_{s}_suud_sunburst_tassets",
            "feet": f"hyn_{s}_suud_sunburst_sabatons",
            "back": f"hyn_{s}_suud_sunburst_cape",
            "region": "kuran_horu",
            "beard": None,
            **suud_pheno,
            "hold": {"R": "kur_suud_longsword", "L": kur_suud_curved_shield_id()},
        },
        "kur_suud_pagoda_rect_axeman": {
            "head": f"hyn_{s}_suud_pagoda_helm",
            "torso": f"hyn_{s}_suud_pagoda_brigandine",
            "gloves": f"hyn_{s}_suud_pagoda_vambraces",
            "legs": f"hyn_{s}_suud_pagoda_kilt",
            "feet": f"hyn_{s}_suud_pagoda_greaves",
            "back": f"hyn_{s}_suud_pagoda_chest_pack",
            "region": "sheritu",
            **suud_pheno,
            "hold": {"R": "kur_suud_axe", "L": "kur_suud_rectangular_shield"},
        },
        "kur_suud_emerald_oval_spearman": {
            "head": f"hyn_{s}_suud_rattan_jingasa",
            "torso": f"hyn_{s}_suud_basketry_cuirass",
            "gloves": f"hyn_{s}_suud_rattan_bracers",
            "legs": f"hyn_{s}_suud_basketry_tassets",
            "feet": f"hyn_{s}_suud_river_boots",
            "back": f"hyn_{s}_suud_basketry_creel",
            "region": "kuran_horu",
            **suud_pheno,
            "hold": {"R": "kur_suud_spear", "L": "kur_suud_oval_shield"},
        },
        "kur_suud_gullwing_archer": {
            "head": f"hyn_{s}_suud_archer_cap",
            "torso": f"hyn_{s}_suud_archer_dogi",
            "gloves": f"hyn_{s}_suud_yugake_gloves",
            "legs": f"hyn_{s}_suud_archer_breeches",
            "feet": f"hyn_{s}_suud_archer_boots",
            "back": f"hyn_{s}_suud_quiver_pack",
            "region": "mirabilis",
            **suud_pheno,
            "hold": {"L": "kur_suud_bow"},
        },
        "hayrant_yeti_cyber_warden": {
            "head": f"hyn_{s}_cyber_yeti_helm",
            "torso": f"hyn_{s}_cyber_formline_cuirass",
            "gloves": f"hyn_{s}_cyber_makiri_vambraces",
            "legs": f"hyn_{s}_cyber_tassets",
            "feet": f"hyn_{s}_cyber_crag_greaves",
            "back": f"hyn_{s}_cyber_insulator_rig",
            "region": "veilpass",
            "hold": {"R": cyber_weapon, "L": "msh_hayrant_cyber_tate"},
        },
    }


def kur_suud_curved_shield_id() -> str:
    return "kur_suud_curved_shield"


def _build_people_entry() -> Dict[str, Any]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    base = copy.deepcopy(next(p for p in peoples_raw["peoples"] if p["id"] == CULTURE_ID))
    base["note"] = (
        str(base.get("note", ""))
        + " Kuruneva Suudme River-Court ethnicity (admixed with Lower Ria): golden-brown to darker bronze/umber skin, brown and red-brown/auburn hair, and a wide range of eye colors."
    )
    base["skin"] = list(KUR_SUUDME_SKIN)
    base["hair"] = list(KUR_SUUDME_HAIR)
    base["eyes"] = list(KUR_WIDE_EYES)

    new_sum = sum(w for _, w in NEW_HYN_SHARES)  # 0.300
    keep_scale = 1.0 - new_sum                   # 0.700

    pos_existing: List[List[Any]] = []
    zero_existing: List[List[Any]] = []
    for tid, w in base["tiers"]:
        if float(w) > 0.0:
            pos_existing.append([tid, round(float(w) * keep_scale, 6)])
        else:
            zero_existing.append([tid, 0.0])

    merged_pos = pos_existing + [[tid, round(float(w), 6)] for tid, w in NEW_HYN_SHARES]
    drift = round(1.0 - sum(float(w) for _, w in merged_pos), 6)
    merged_pos[0][1] = round(float(merged_pos[0][1]) + drift, 6)

    # All 0.0-share pc_*/hero_* entries (`pc_veilpass_fence`) strictly LAST!
    final_tiers = merged_pos + zero_existing
    base["tiers"] = final_tiers
    base["tier_shares"] = {tid: w for tid, w in final_tiers}
    base["tier_labels"].update(NEW_HYN_LABELS)
    base["outfits"]["male"].update(_new_hyn_outfits("m"))
    base["outfits"]["female"].update(_new_hyn_outfits("f"))
    return base


def main() -> None:
    t0 = time.perf_counter()
    with hyn_motif_scope():
        print("[hayrant_native] Compiling 36 mpfb_male garments (6 new Suudme & Cyber tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_hayrant_for_sex("m")

        print("[hayrant_native] Compiling 36 mpfb_female garments (6 new Suudme & Cyber tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_hayrant_for_sex("f")

    people_entry = _build_people_entry()
    pos_sum = round(sum(float(w) for _, w in people_entry["tiers"] if float(w) > 0.0), 6)
    assert len(people_entry["tiers"]) == 16, f"Expected 16 tiers, got {len(people_entry['tiers'])}"
    assert abs(pos_sum - 1.0) < 1e-6, f"Positive shares sum to {pos_sum} != 1.0"
    assert people_entry["tiers"][-1] == ["pc_veilpass_fence", 0.0], "0.0-share PC must sit strictly last!"
    assert len(male_items) == 36 and len(female_items) == 36, f"Expected 36M+36F, got {len(male_items)}M+{len(female_items)}F"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="hayrant",
    )


if __name__ == "__main__":
    main()
