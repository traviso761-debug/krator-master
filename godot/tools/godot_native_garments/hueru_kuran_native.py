#!/usr/bin/env python3
"""Godot-Native Hueru-Kuran — Kuruneva `Republican` & Flensing Wardrobe Builder (`hueru_kuran_native.py`).

Preserves all 10 existing `hueru_kuran` (`hkr_*`) tiers in `godot/data/characters/peoples.json` and adds
6 bespoke Kuruneva `Republican` + Hueru Flensing Godot-native v2 1K PBR + `UV2` beveled M+F tiers
(`6 tiers x 6 slots x 2 bodies = 72` `hkn_{m,f}_*` garments, `10 -> 16` tiers total):
  1. `kur_rep_tachi_duelist`          — R: `kur_rep_longsword`, L: `kur_rep_longsword_scabbard` (M) / `kur_rep_buckler` (F)
  2. `kur_rep_willow_pavise_guard`    — R: `kur_rep_dagger`, L: `kur_rep_pavise_shield`
  3. `kur_rep_amber_spearman`         — R: `kur_rep_spear`, L: `kur_rep_tall_rect_shield`
  4. `kur_rep_glaive_retainer`        — R: `kur_rep_glaive`, L: `kur_rep_oval_shield`
  5. `kur_rep_maki_bowman`            — L: `kur_rep_bow` (auto-nocks `kur_rep_arrow`) + sculpted 3D Maki-e back quiver
  6. `hueru_flensing_naginata_warden` — R: `msh_hueru_flensing_pole_cleaver`, L: `kur_rep_round_shield`

Strict Non-Interference:
  - 0 files touched in `core/charactermodels/`
  - Does NOT touch `godot_native_peoples.json`, `godot_native_props.json`, `kit_godot_native.json`, or `base_godot_native.gshapes.bin`
  - Writes isolated manifest `godot/tools/godot_native_garments/out/hueru_kuran_manifest.json`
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

import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame
from garments.paint import P, B, PN
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf

CULTURE_ID = "hueru_kuran"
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
# 1. KURUNEVA REPUBLICAN & HUERU-KURAN PALETTE + PROCEDURAL & ON-DISK MOTIFS
# ===========================================================================================================
HKN_PALETTE_HEX: Dict[str, str] = {
    "hkn_makie_black":    "#12201b",  # Glossy midnight-pine urushi ground matching kur_rep_*
    "hkn_makie_deep":     "#0b1512",  # Deep soot-pine lacquer shadow
    "hkn_willow_sage":    "#6d9958",  # Weeping-willow bough green on kur_rep shields & quiver
    "hkn_willow_dark":    "#3b5d36",  # Marsh-stream reed green
    "hkn_stream_gold":    "#dcb24c",  # Maki-e gold river-stream & sun-star umbo gilt
    "hkn_sun_gilt":       "#e8c35e",  # Bright burnished 8-ray sun-star boss gold
    "hkn_whale_ivory":    "#e5dac2",  # Carved whalebone/ivory spiral collars & shield rims
    "hkn_carved_bone":    "#cfc1a3",  # Aged bone spiral relief
    "hkn_crimson_urushi": "#8f231c",  # Lower-register fluted crimson lacquer planks
    "hkn_crimson_bright": "#ad2e24",  # Scarlet silk sageo & diamond-weave accent
    "hkn_amber_gem":      "#cf781e",  # Glowing 3D amber cabochon studs
    "hkn_amber_warm":     "#e6942e",  # Translucent sunlit amber highlight
    "hkn_attush_indigo":  "#1b2b3a",  # Hueru-Kuran indigo elm-bark attush cloth
    "hkn_slate_sea":      "#293b44",  # Crookshore pelagic slate-blue cloth
    "hkn_nephrite_jade":  "#215a46",  # Sawn emerald-nephrite laminar plate
    "hkn_sealskin_dark":  "#241f1c",  # Oiled dark sealskin leather boots & mitts
    "hkn_bronze_flense":  "#a87838",  # Hueru flensing bronze fittings
    "hkn_steel_blade":    "#b8c2ca",  # Polished steel
}

HKN_PATTERNS: Dict[str, str] = {
    "hkn_baleen_lamellar": "hueru-kuran/baleen-nephrite-lamellar",
    "hkn_kamleika_seam":   "hueru-kuran/kamleika-baleen-seam",
    "hkn_moreu_orca":      "hueru-kuran/moreu-orca-border",
    "hkn_nautical_totem":  "hueru/nautical-totem",
    "hkn_nautical_b":      "hueru/nautical-totem.b",
    "hkn_teal_gold_frieze": "highlands/frieze-teal-gold",
}
_HKN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_hkn_patterns() -> None:
    for k, rel in HKN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Hueru-Kuran pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_sheet_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _HKN_MOTIF_CACHE:
        rel = HKN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _HKN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _HKN_MOTIF_CACHE[key]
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


def _procedural_kur_rep_motif(style: str, w: int, h: int, fg: Any, bg: Any) -> np.ndarray:
    """Synthesize crisp Kuruneva Republican willow-stream *maki-e*, stepped whalebone diamond friezes & crimson slats."""
    H, W = max(int(h), 1), max(int(w), 1)
    v = np.linspace(0.0, 1.0, H, endpoint=False)[:, None]
    u = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]

    if style == "kur_rep_willow_makie":
        c_willow = np.asarray(srgb_hex_to_lin("#6f9c59"), dtype=np.float64)[None, None, :]
        c_gold = np.asarray(srgb_hex_to_lin("#dfb650"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        # Sinuous horizontal gold & jade river-stream ripples across lower 55%
        stream_phase = (v * 7.0 + 0.16 * np.sin(u * 6.0 * math.pi + v * 4.0)) % 1.0
        stream_line = np.exp(-(((stream_phase - 0.5) / 0.13) ** 2)) * np.clip((v - 0.28) / 0.22, 0.0, 1.0)
        out = out * (1.0 - 0.78 * stream_line[..., None]) + c_gold * (0.78 * stream_line[..., None])
        # Drooping willow fronds from upper register
        frond_u = ((u * 8.0 + 0.10 * np.sin(v * 5.0 * math.pi)) % 1.0) - 0.5
        leaf = np.exp(-((frond_u / 0.14) ** 2)) * (0.5 + 0.5 * np.cos(v * 26.0 * math.pi)) * np.clip(1.0 - v * 1.15, 0.0, 1.0)
        out = out * (1.0 - 0.85 * leaf[..., None]) + c_willow * (0.85 * leaf[..., None])
        # Fine gold border pinstripes
        rim = ((v < 0.06) | (v > 0.94)).astype(np.float64)[..., None]
        out = out * (1.0 - 0.80 * rim) + fg_c * (0.80 * rim)
        return np.clip(out, 0.0, 1.0)

    if style == "kur_rep_diamond_frieze":
        c_ivory = np.asarray(srgb_hex_to_lin("#e6dcc4"), dtype=np.float64)[None, None, :]
        c_crim = np.asarray(srgb_hex_to_lin("#9c281f"), dtype=np.float64)[None, None, :]
        c_dark = np.asarray(srgb_hex_to_lin("#191412"), dtype=np.float64)[None, None, :]
        du = np.abs(((u * 12.0) % 1.0) - 0.5) * 2.0
        dv = np.abs(v - 0.5) * 2.0
        d = du + dv
        ring1 = ((d >= 0.42) & (d <= 0.72)).astype(np.float64)
        core_d = (d < 0.26).astype(np.float64)
        border = ((v < 0.12) | (v > 0.88)).astype(np.float64)
        w_iv = np.clip(ring1 + border + 0.5 * core_d, 0.0, 1.0)[..., None]
        sep = ((d >= 0.72) & (d <= 0.84)).astype(np.float64)[..., None]
        out = c_crim * (1.0 - w_iv) + c_ivory * w_iv
        out = out * (1.0 - 0.75 * sep) + c_dark * (0.75 * sep)
        return np.clip(out, 0.0, 1.0)

    # `kur_rep_crimson_slats`: vertical black-grooved crimson urushi planks + gilt bead
    slat = np.exp(-((((u * 18.0) % 1.0 - 0.5) / 0.09) ** 2))
    dark_c = np.asarray(srgb_hex_to_lin("#1a0c0a"), dtype=np.float64)[None, None, :]
    out = bg_c * (1.0 - 0.70 * slat[..., None]) + dark_c * (0.70 * slat[..., None])
    top_b = (v < 0.10).astype(np.float64)[..., None]
    return np.clip(out * (1.0 - 0.85 * top_b) + fg_c * (0.85 * top_b), 0.0, 1.0)


@contextmanager
def hkn_motif_scope():
    verify_hkn_patterns()
    register_palette(HKN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in HKN_PATTERNS:
            return _sample_sheet_motif(base, w, h, fg, bg, aspect=aspect)
        if base in ("kur_rep_willow_makie", "kur_rep_diamond_frieze", "kur_rep_crimson_slats"):
            return _procedural_kur_rep_motif(base, w, h, fg, bg)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. SHARED GEOMETRY & LAYER-AUDIT CONFORMANCE HELPERS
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


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.0155, ease_end: float = 0.0078, f_end: float = 0.84) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=14,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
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


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.054, clearance: float = 0.0098) -> Part:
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


def _centerline_medallion(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0, n: int = 16) -> Part:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0]) + float(x_off)
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.020) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.022) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([float(x_off) * 1.8, -1.0, 0.0], dtype=np.float64)
    n_out /= np.linalg.norm(n_out)
    side_v = np.cross(np.array([0.0, 0.0, 1.0]), n_out)
    side_v /= np.linalg.norm(side_v)
    pt = rosette(name, np.array([tx, y_front - 0.0040, float(z_pos)]), n_out, side_v, float(radius), paint, n=n, thick=0.010)
    pt.role = "band"
    pt.no_conform = True
    return pt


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
    """Mounted rigid dorsal cylinder (quiver / scroll-case / barrel) welded `-3 mm` into `_dorsal_pad`."""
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
        # Bare dorsal clearance at top rows +18mm (< 36mm Gate 5B), monotonic outward drape to +82mm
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


def _head_sun_maedate(gid: str, bowl: Part, gilt_paint: Any, amber_paint: Any) -> List[Part]:
    """3D sculpted 8-ray sun-star front crest (`maedate`) + central amber cabochon matching `kur_rep_round_shield`."""
    _, fwd, rgt, up, _, _, _, _ = pf._skull_basis()
    c_mid = bowl.P.shape[1] // 4  # an = pi/2 (+fwd) in forged_skull_bowl
    p_brow = bowl.P[3, c_mid].copy() + fwd * 0.004 + up * 0.012
    disc = rosette(f"{gid}_sun_maedate", p_brow, fwd, rgt, radius=0.028, paint=gilt_paint, n=16, thick=0.009, rigid_joint="Head")
    gem = rosette(f"{gid}_amber_maedate", p_brow + fwd * 0.006, fwd, rgt, radius=0.012, paint=amber_paint, n=12, thick=0.008, rigid_joint="Head")
    return [disc, gem]


def _hkn_compile(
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
# 3. SIX KURUNEVA REPUBLICAN & FLENSING M+F TIERS (`72` GARMENTS: `36M + 36F`)
# ===========================================================================================================
def build_hueru_kuran_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    # Shared Kuruneva Republican & Hueru-Kuran PBR material recipes
    p_makie = P(
        "hkn_makie_black", 0.04, fabric="armor.lamellar.urushi",
        bands=[
            B("top", 0.00, 0.055, "kur_rep_diamond_frieze", "hkn_whale_ivory", "hkn_crimson_urushi"),
            B("bottom", 0.00, 0.095, "kur_rep_crimson_slats", "hkn_stream_gold", "hkn_crimson_urushi"),
        ],
        panels=[PN(0.28, 0.72, "kur_rep_willow_makie", "hkn_stream_gold", "hkn_makie_black")],
    )
    p_makie_plain = P(
        "hkn_makie_black", 0.04, fabric="armor.lamellar.urushi",
        bands=[B("bottom", 0.00, 0.055, "kur_rep_diamond_frieze", "hkn_whale_ivory", "hkn_crimson_urushi")],
    )
    p_crimson_lacq = P(
        "hkn_crimson_urushi", 0.04, fabric="armor.lamellar.urushi",
        bands=[B("bottom", 0.00, 0.055, "kur_rep_diamond_frieze", "hkn_whale_ivory", "hkn_crimson_urushi")],
    )
    p_ivory_carved = P(
        "hkn_whale_ivory", 0.05, fabric="armor.lamellar.horn",
        bands=[B("bottom", 0.00, 0.045, "kur_rep_diamond_frieze", "hkn_whale_ivory", "hkn_crimson_urushi")],
    )
    p_gilt = P("hkn_sun_gilt", 0.03, fabric="metal.gold")
    p_amber = P("hkn_amber_gem", 0.02, fabric="glass.moonglass.leaded")
    p_indigo_attush = P(
        "hkn_attush_indigo", 0.09, fabric="cloth.bark.cedar",
        bands=[B("bottom", 0.00, 0.065, "hkn_moreu_orca", "hkn_whale_ivory", "hkn_attush_indigo")],
    )
    p_marsh_cloth = P(
        "hkn_willow_dark", 0.08, fabric="cloth.weave.twill",
        bands=[B("bottom", 0.00, 0.055, "kur_rep_diamond_frieze", "hkn_whale_ivory", "hkn_crimson_urushi")],
    )
    p_sealskin = P("hkn_sealskin_dark", 0.06, fabric="leather.polished")
    p_nephrite = P(
        "hkn_nephrite_jade", 0.05, fabric="armor.lamellar.urushi",
        bands=[B("bottom", 0.00, 0.065, "hkn_baleen_lamellar", "hkn_whale_ivory", "hkn_nephrite_jade")],
    )
    p_bronze = P("hkn_bronze_flense", 0.04, fabric="metal.bronze")

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `kur_rep_tachi_duelist` (R: kur_rep_longsword, L: scabbard / buckler)
    # -------------------------------------------------------------------------------------------------------
    g_h1 = f"hkn_{s}_rep_tachi_kabuto"
    h1_parts = pf.forged_galea(
        g_h1, p_makie_plain, p_ivory_carved, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63
    )
    h1_parts.extend(_head_sun_maedate(g_h1, h1_parts[0], p_gilt, p_amber))
    items.append(_hkn_compile(g_h1, "Kuruneva Republican Sun-Star Maki-e Kabuto", "head", h1_parts, covers_hair=True))

    g_t1 = f"hkn_{s}_rep_makie_do"
    c1, ov_fn1 = pf.forged_cuirass(g_t1, p_makie, p_gilt, style="lamellar")
    slv1 = _tapered_sleeves(g_t1, p_indigo_attush)
    _tag_pbr(slv1, pattern="hueru-kuran/moreu-orca-border", pat_albedo_mix=0.35)
    _pre_expand_trunk_for_sleeves(c1, slv1)
    gorg1 = pf.forged_gorget(f"{g_t1}_gorget", p_ivory_carved, p_gilt, [c1])
    pauld1 = pf.forged_pauldrons(f"{g_t1}_sode", p_makie_plain, p_ivory_carved, lames=4, haute_piece=True, besagew=True)
    belt1 = _proud_belt(f"{g_t1}_obi", core.WAIST + 0.026, core.WAIST - 0.036, p_ivory_carved, [c1])
    sun1 = _centerline_medallion(f"{g_t1}_sun", core.CHEST + 0.015, 0.028, p_gilt, [c1])
    amb1 = _centerline_medallion(f"{g_t1}_amber", core.WAIST - 0.005, 0.018, p_amber, [c1, belt1])
    items.append(_hkn_compile(
        g_t1, "Kuruneva Republican Willow-Stream Maki-e Do Cuirass", "torso",
        [c1, slv1, ov_fn1(c1), gorg1, pauld1, belt1, sun1, amb1],
    ))

    g_gl1 = f"hkn_{s}_rep_kote_gauntlets"
    items.append(_hkn_compile(
        g_gl1, "Kuruneva Republican Maki-e & Whalebone Kote Gauntlets", "gloves",
        pf.forged_plate_gauntlets(g_gl1, p_makie_plain, p_ivory_carved, finger_paint=p_sealskin, couter=True),
    ))

    g_lg1 = f"hkn_{s}_rep_kusazuri_hakama"
    lg1_parts = pf.forged_pteruges_skirt(
        g_lg1, p_crimson_lacq, p_indigo_attush, metal_trim_paint=p_ivory_carved,
        n_straps=16, with_tassets=True, tasset_paint=p_makie_plain,
    )
    items.append(_hkn_compile(g_lg1, "Kuruneva Republican Crimson Kusazuri & Maki-e Tassets", "legs", lg1_parts, legged=True))

    g_ft1 = f"hkn_{s}_rep_suneate_boots"
    items.append(_hkn_compile(
        g_ft1, "Kuruneva Republican Maki-e Suneate Greaves & Boots", "feet",
        pf.forged_greaves_and_sabatons(g_ft1, p_makie_plain, trim_paint=p_gilt, boot_leather_paint=p_sealskin, poleyn=True, sabatons=False),
    ))

    g_bk1 = f"hkn_{s}_rep_sashimono_pack"
    pad1, pm1 = _dorsal_pad(g_bk1, p_sealskin)
    box1 = _dorsal_box(f"{g_bk1}_case", pm1, 0.0, 0.0, 0.16, 0.24, 0.068, p_makie)
    sc_l = _dorsal_cylinder(f"{g_bk1}_scroll_l", pm1, -0.068, 0.02, 0.024, 0.28, p_crimson_lacq)
    sc_r = _dorsal_cylinder(f"{g_bk1}_scroll_r", pm1, 0.068, 0.02, 0.024, 0.28, p_ivory_carved)
    crest_b1 = rosette(f"{g_bk1}_sun", pm1 + np.array([0.0, 0.068, 0.03]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.036, p_gilt, n=16, thick=0.010, rigid_joint="Spine2")
    crest_b1.role = "drape"
    crest_b1.no_conform = True
    items.append(_hkn_compile(g_bk1, "Kuruneva Republican Sun-Crest Maki-e Dispatch Case", "back", [pad1, box1, sc_l, sc_r, crest_b1]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `kur_rep_willow_pavise_guard` (R: kur_rep_dagger, L: kur_rep_pavise_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h2 = f"hkn_{s}_rep_pavise_jingasa"
    h2_parts = pf.forged_galea(
        g_h2, p_makie_plain, p_ivory_carved, visor_style="praetorian_mask", visor_paint=p_ivory_carved,
        cheek_guards=False, neck_guard=True, brow_peak=False, brim_w=0.062, brow_f=0.63,
    )
    items.append(_hkn_compile(
        g_h2, "Kuruneva Republican Carved-Bone Menpo & Maki-e Jingasa", "head",
        h2_parts, covers_hair=True, covers_face=True,
    ))

    g_t2 = f"hkn_{s}_rep_pavise_brigandine"
    c2, ov_fn2 = pf.forged_cuirass(g_t2, p_makie, p_amber, style="uruk_slab", plackart=True, rivets=True)
    slv2 = _tapered_sleeves(g_t2, p_marsh_cloth)
    _pre_expand_trunk_for_sleeves(c2, slv2)
    gorg2 = pf.forged_gorget(f"{g_t2}_gorget", p_crimson_lacq, p_ivory_carved, [c2])
    pauld2 = pf.forged_pauldrons(f"{g_t2}_pauld", p_crimson_lacq, p_ivory_carved, lames=4, haute_piece=True)
    belt2 = _proud_belt(f"{g_t2}_belt", core.WAIST + 0.025, core.WAIST - 0.035, p_ivory_carved, [c2], clearance=0.0145)
    items.append(_hkn_compile(
        g_t2, "Kuruneva Republican Lobed-Plank Maki-e Siege Cuirass", "torso",
        [c2, slv2, ov_fn2(c2), gorg2, pauld2, belt2],
    ))

    g_gl2 = f"hkn_{s}_rep_pavise_vambraces"
    items.append(_hkn_compile(
        g_gl2, "Kuruneva Republican Crimson-Urushi Siege Vambraces", "gloves",
        _sealed_gloves(g_gl2, p_crimson_lacq, p_sealskin) + pf.forged_vambraces(f"{g_gl2}_vb", p_makie_plain, p_ivory_carved, couter=True),
    ))

    g_lg2 = f"hkn_{s}_rep_pavise_tassets"
    tr2 = _tucked_trousers(g_lg2, p_indigo_attush, ease=0.013)
    _tag_pbr(tr2, pattern="hueru-kuran/kamleika-baleen-seam", pat_albedo_mix=0.38)
    tas2 = pf.forged_tassets(g_lg2, p_crimson_lacq, trim_paint=p_ivory_carved, lames=4, ease=0.028)
    items.append(_hkn_compile(g_lg2, "Kuruneva Republican Crimson-Plank Tassets & Attush Breeches", "legs", tr2 + tas2, legged=True))

    g_ft2 = f"hkn_{s}_rep_pavise_greaves"
    items.append(_hkn_compile(
        g_ft2, "Kuruneva Republican Ivory-Rimmed Siege Sabatons & Greaves", "feet",
        pf.forged_greaves_and_sabatons(g_ft2, p_crimson_lacq, trim_paint=p_ivory_carved, boot_leather_paint=p_sealskin, poleyn=True, sabatons=True),
    ))

    g_bk2 = f"hkn_{s}_rep_pavise_mantlet_rig"
    pad2, pm2 = _dorsal_pad(g_bk2, p_sealskin, size=(0.20, 0.044, 0.25))
    mant2 = _dorsal_box(f"{g_bk2}_mantlet", pm2, 0.0, 0.01, 0.22, 0.28, 0.052, p_makie)
    stake_l = _dorsal_cylinder(f"{g_bk2}_stake_l", pm2, -0.095, 0.0, 0.018, 0.34, p_ivory_carved)
    stake_r = _dorsal_cylinder(f"{g_bk2}_stake_r", pm2, 0.095, 0.0, 0.018, 0.34, p_ivory_carved)
    amb_b2 = rosette(f"{g_bk2}_amber", pm2 + np.array([0.0, 0.052, 0.04]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.022, p_amber, n=12, thick=0.009, rigid_joint="Spine2")
    amb_b2.role = "drape"
    amb_b2.no_conform = True
    items.append(_hkn_compile(g_bk2, "Kuruneva Republican Pavise Brace-Stakes & Maki-e Pack", "back", [pad2, mant2, stake_l, stake_r, amb_b2]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `kur_rep_amber_spearman` (R: kur_rep_spear, L: kur_rep_tall_rect_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h3 = f"hkn_{s}_rep_amber_helm"
    h3_parts = pf.forged_galea(
        g_h3, p_makie_plain, p_gilt, crest_paint=p_amber, transverse=False,
        cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    items.append(_hkn_compile(g_h3, "Kuruneva Republican Amber-Comb Maki-e Spearman Helm", "head", h3_parts, covers_hair=True))

    g_t3 = f"hkn_{s}_rep_amber_coat"
    p_teal_frieze = P(
        "hkn_makie_black", 0.06, fabric="cloth.brocade.damask",
        bands=[
            B("top", 0.00, 0.14, "hkn_teal_gold_frieze", "hkn_stream_gold", "hkn_willow_dark"),
            B("bottom", 0.00, 0.24, "kur_rep_diamond_frieze", "hkn_whale_ivory", "hkn_crimson_urushi"),
        ],
    )
    tr3 = torso_tube(f"{g_t3}_trunk", core.TOP - 0.004, core.WAIST - 0.052, 0.022, p_teal_frieze, n=52, rows=22)
    _tag_pbr(tr3, pattern="highlands/frieze-teal-gold", pat_albedo_mix=0.42)
    slv3 = _tapered_sleeves(g_t3, p_marsh_cloth)
    _pre_expand_trunk_for_sleeves(tr3, slv3)
    col3 = stand_collar(f"{g_t3}_collar", p_ivory_carved, high=0.034)
    pauld3 = pf.forged_pauldrons(f"{g_t3}_pauld", p_makie_plain, p_amber, lames=3, haute_piece=False)
    sash3 = _proud_crossed_sash(f"{g_t3}_baldric", p_ivory_carved, [tr3])
    belt3 = _proud_belt(f"{g_t3}_belt", core.WAIST + 0.024, core.WAIST - 0.032, p_crimson_lacq, [tr3], clearance=0.014)
    gem3 = _centerline_medallion(f"{g_t3}_amber_buckle", core.WAIST - 0.004, 0.020, p_amber, [tr3, belt3])
    items.append(_hkn_compile(
        g_t3, "Kuruneva Republican Amber-Studded Spearman Coat", "torso",
        [tr3, slv3, col3, pauld3, sash3, belt3, gem3],
    ))

    g_gl3 = f"hkn_{s}_rep_amber_bracers"
    items.append(_hkn_compile(
        g_gl3, "Kuruneva Republican Spiral-Bone & Amber Bracer Mitts", "gloves",
        _sealed_gloves(g_gl3, p_ivory_carved, p_sealskin),
    ))

    g_lg3 = f"hkn_{s}_rep_amber_kilt_trews"
    lg3_parts = pf.forged_pteruges_skirt(
        g_lg3, p_makie, p_marsh_cloth, metal_trim_paint=p_gilt, n_straps=14, with_tassets=False,
    )
    items.append(_hkn_compile(g_lg3, "Kuruneva Republican Willow-Stream Kilt & Marsh Trews", "legs", lg3_parts, legged=True))

    g_ft3 = f"hkn_{s}_rep_amber_warboots"
    items.append(_hkn_compile(
        g_ft3, "Kuruneva Republican Ivory-Cuffed Sealskin Warboots", "feet",
        _clean_boots(g_ft3, p_sealskin, p_crimson_lacq, cuff_paint=p_ivory_carved, top=0.38),
    ))

    g_bk3 = f"hkn_{s}_rep_amber_ration_chest"
    pad3, pm3 = _dorsal_pad(g_bk3, p_sealskin)
    chest3 = _dorsal_box(f"{g_bk3}_chest", pm3, 0.0, -0.01, 0.19, 0.22, 0.075, p_crimson_lacq)
    roll3 = tube(
        f"{g_bk3}_bedroll",
        [pm3 + np.array([-0.09, 0.045, 0.125]), pm3 + np.array([0.0, 0.048, 0.128]), pm3 + np.array([0.09, 0.045, 0.125])],
        [0.032, 0.034, 0.032], p_marsh_cloth, n=12, rigid_joint="Spine2",
    )
    roll3.role = "drape"
    roll3.no_conform = True
    items.append(_hkn_compile(g_bk3, "Kuruneva Republican Crimson-Lacquer Campaign Chest", "back", [pad3, chest3, roll3]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `kur_rep_glaive_retainer` (R: kur_rep_glaive, L: kur_rep_oval_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h4 = f"hkn_{s}_rep_glaive_eboshi_helm"
    h4_parts = pf.forged_galea(
        g_h4, p_crimson_lacq, p_gilt, crest_paint=p_gilt, transverse=True,
        cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    items.append(_hkn_compile(g_h4, "Kuruneva Republican Gilt-Crescent Crimson Retainer Helm", "head", h4_parts, covers_hair=True))

    g_t4 = f"hkn_{s}_rep_glaive_haramaki"
    c4, ov_fn4 = pf.forged_cuirass(g_t4, p_crimson_lacq, p_gilt, style="segmentata", rivets=True)
    slv4 = _tapered_sleeves(g_t4, p_indigo_attush)
    _pre_expand_trunk_for_sleeves(c4, slv4)
    gorg4 = pf.forged_gorget(f"{g_t4}_gorget", p_makie_plain, p_gilt, [c4])
    pauld4 = pf.forged_pauldrons(f"{g_t4}_pauld", p_makie_plain, p_gilt, lames=3, haute_piece=True, besagew=True)
    belt4 = _proud_belt(f"{g_t4}_belt", core.WAIST + 0.025, core.WAIST - 0.034, p_ivory_carved, [c4])
    items.append(_hkn_compile(
        g_t4, "Kuruneva Republican Split-Register Haramaki Scale Cuirass", "torso",
        [c4, slv4, ov_fn4(c4), gorg4, pauld4, belt4],
    ))

    g_gl4 = f"hkn_{s}_rep_glaive_gauntlets"
    items.append(_hkn_compile(
        g_gl4, "Kuruneva Republican Crimson-Lacquer Retainer Gauntlets", "gloves",
        pf.forged_plate_gauntlets(g_gl4, p_crimson_lacq, p_gilt, finger_paint=p_sealskin, couter=True),
    ))

    g_lg4 = f"hkn_{s}_rep_glaive_hakama"
    tr4 = _tucked_trousers(g_lg4, p_indigo_attush, ease=0.018, bag=0.014)
    _tag_pbr(tr4, pattern="highlands/frieze-teal-gold", pat_albedo_mix=0.36)
    tas4 = pf.forged_tassets(g_lg4, p_makie_plain, trim_paint=p_gilt, lames=3, ease=0.032)
    items.append(_hkn_compile(g_lg4, "Kuruneva Republican Retainer Hakama & Maki-e Tassets", "legs", tr4 + tas4, legged=True))

    g_ft4 = f"hkn_{s}_rep_glaive_greave_boots"
    items.append(_hkn_compile(
        g_ft4, "Kuruneva Republican Gilt-Poleyn Retainer Greave-Boots", "feet",
        pf.forged_greaves_and_sabatons(g_ft4, p_makie_plain, trim_paint=p_ivory_carved, boot_leather_paint=p_crimson_lacq, poleyn=True, sabatons=False),
    ))

    g_bk4 = f"hkn_{s}_rep_glaive_banner_cape"
    cape4 = _scapula_war_cape(g_bk4, p_makie)
    items.append(_hkn_compile(g_bk4, "Kuruneva Republican Willow-Stream Retainer War-Mantle", "back", [cape4]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `kur_rep_maki_bowman` (L: kur_rep_bow + sculpted 3D Maki-e Willow-Stream Back Quiver!)
    # -------------------------------------------------------------------------------------------------------
    g_h5 = f"hkn_{s}_rep_archer_cap"
    bowl5 = pf.forged_skull_bowl(f"{g_h5}_cap", p_makie_plain, f_brow=0.64, f_low=-0.08, ease=0.0175, medial_comb=0.0018)
    band5 = crown_band(f"{g_h5}_band", p_ivory_carved, 0.63, 0.71, ease=0.021, flare=0.004, rows=4, n=42)
    gem5 = _head_sun_maedate(g_h5, bowl5, p_gilt, p_amber)
    items.append(_hkn_compile(g_h5, "Kuruneva Republican Maki-e & Ivory Archer Cap", "head", [bowl5, band5, gem5], covers_hair=True))

    g_t5 = f"hkn_{s}_rep_archer_dogi"
    tr5 = torso_tube(f"{g_t5}_trunk", core.TOP - 0.004, core.WAIST - 0.050, 0.020, p_makie, n=52, rows=22)
    slv5 = _tapered_sleeves(g_t5, p_marsh_cloth, ease=0.0135)
    _pre_expand_trunk_for_sleeves(tr5, slv5)
    col5 = stand_collar(f"{g_t5}_collar", p_crimson_lacq, high=0.032)
    # Single right-shoulder pauldron (`sides=(R,)`) leaving left bow-arm completely clear!
    pauld5 = pf.forged_pauldrons(f"{g_t5}_r_sode", p_ivory_carved, p_gilt, sides=(R,), lames=3, haute_piece=False)
    sash5 = _proud_crossed_sash(f"{g_t5}_bowstrap", p_crimson_lacq, [tr5], width=0.048)
    belt5 = _proud_belt(f"{g_t5}_obi", core.WAIST + 0.024, core.WAIST - 0.032, p_ivory_carved, [tr5], clearance=0.014)
    items.append(_hkn_compile(
        g_t5, "Kuruneva Republican Asymmetric-Guard Maki-e Archer Dogi", "torso",
        [tr5, slv5, col5, pauld5, sash5, belt5],
    ))

    g_gl5 = f"hkn_{s}_rep_yugake_gloves"
    items.append(_hkn_compile(
        g_gl5, "Kuruneva Republican Whalebone-Braced Yugake Archer Gloves", "gloves",
        _sealed_gloves(g_gl5, p_makie_plain, p_ivory_carved),
    ))

    g_lg5 = f"hkn_{s}_rep_archer_breeches"
    tr5_lg = _tucked_trousers(g_lg5, p_marsh_cloth, ease=0.011, bag=0.005)
    items.append(_hkn_compile(g_lg5, "Kuruneva Republican Willow-Marsh Stalker Breeches", "legs", tr5_lg, legged=True))

    g_ft5 = f"hkn_{s}_rep_archer_tabi_boots"
    items.append(_hkn_compile(
        g_ft5, "Kuruneva Republican Crimson-Laced Stalker Tabi Boots", "feet",
        _clean_boots(g_ft5, p_sealskin, p_sealskin, cuff_paint=p_crimson_lacq, top=0.35),
    ))

    g_bk5 = f"hkn_{s}_rep_maki_quiver_pack"
    pad5, pm5 = _dorsal_pad(g_bk5, p_sealskin, size=(0.17, 0.040, 0.22))
    quiv5 = _dorsal_cylinder(f"{g_bk5}_quiver", pm5, 0.025, -0.01, 0.044, 0.30, p_makie, tilt_x=0.18)
    q_rim5 = _dorsal_cylinder(f"{g_bk5}_q_collar", pm5, 0.050, 0.13, 0.048, 0.038, p_ivory_carved, tilt_x=0.18)
    arrows5 = []
    for k_a, dx_a in enumerate((-0.018, -0.006, 0.006, 0.018)):
        sh_a = _dorsal_cylinder(f"{g_bk5}_arr_{k_a}", pm5, 0.062 + dx_a, 0.19, 0.0055, 0.11, p_ivory_carved, tilt_x=0.18)
        arrows5.append(sh_a)
    items.append(_hkn_compile(
        g_bk5, "Kuruneva Republican Willow-Stream Maki-e Arrow Quiver", "back",
        [pad5, quiv5, q_rim5, arrows5],
    ))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `hueru_flensing_naginata_warden` (R: msh_hueru_flensing_pole_cleaver, L: kur_rep_round_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h6 = f"hkn_{s}_flensing_whale_kabuto"
    h6_parts = pf.forged_galea(
        g_h6, p_nephrite, p_ivory_carved, crest_paint=p_ivory_carved, transverse=False,
        cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    items.append(_hkn_compile(g_h6, "Crookshore Nephrite & Whalebone Flensing-Warden Kabuto", "head", h6_parts, covers_hair=True))

    g_t6 = f"hkn_{s}_flensing_nephrite_cuirass"
    c6, ov_fn6 = pf.forged_cuirass(g_t6, p_nephrite, p_bronze, style="lamellar")
    _tag_pbr(c6, pattern="hueru-kuran/baleen-nephrite-lamellar", pat_albedo_mix=0.40)
    slv6 = _tapered_sleeves(g_t6, p_indigo_attush)
    _tag_pbr(slv6, pattern="hueru/nautical-totem", pat_albedo_mix=0.38)
    _pre_expand_trunk_for_sleeves(c6, slv6)
    gorg6 = pf.forged_gorget(f"{g_t6}_gorget", p_ivory_carved, p_bronze, [c6])
    pauld6 = pf.forged_pauldrons(f"{g_t6}_pauld", p_makie_plain, p_bronze, lames=3, haute_piece=True)
    belt6 = _proud_belt(f"{g_t6}_belt", core.WAIST + 0.025, core.WAIST - 0.034, p_bronze, [c6])
    sun6 = _centerline_medallion(f"{g_t6}_umbo_boss", core.CHEST + 0.012, 0.030, p_gilt, [c6])
    items.append(_hkn_compile(
        g_t6, "Crookshore Sawn-Nephrite & Maki-e Flensing Cuirass", "torso",
        [c6, slv6, ov_fn6(c6), gorg6, pauld6, belt6, sun6],
    ))

    g_gl6 = f"hkn_{s}_flensing_whalebone_vambraces"
    items.append(_hkn_compile(
        g_gl6, "Crookshore Whalebone & Bronze Flensing Vambraces", "gloves",
        _sealed_gloves(g_gl6, p_ivory_carved, p_sealskin) + pf.forged_vambraces(f"{g_gl6}_vb", p_nephrite, p_bronze, couter=True),
    ))

    g_lg6 = f"hkn_{s}_flensing_apron_breeches"
    lg6_parts = pf.forged_pteruges_skirt(
        g_lg6, p_nephrite, p_indigo_attush, metal_trim_paint=p_bronze,
        n_straps=14, with_tassets=True, tasset_paint=p_ivory_carved,
    )
    items.append(_hkn_compile(g_lg6, "Crookshore Baleen-Lamellar Flensing Apron & Breeches", "legs", lg6_parts, legged=True))

    g_ft6 = f"hkn_{s}_flensing_deck_boots"
    items.append(_hkn_compile(
        g_ft6, "Crookshore Bronze-Splinted Whale-Deck Warboots", "feet",
        pf.forged_greaves_and_sabatons(g_ft6, p_nephrite, trim_paint=p_bronze, boot_leather_paint=p_sealskin, poleyn=True, sabatons=False),
    ))

    g_bk6 = f"hkn_{s}_flensing_toggle_pack"
    pad6, pm6 = _dorsal_pad(g_bk6, p_sealskin)
    tub6 = _dorsal_cylinder(f"{g_bk6}_line_tub", pm6, 0.0, -0.01, 0.068, 0.21, p_nephrite)
    spar_l = _dorsal_cylinder(f"{g_bk6}_gaff_l", pm6, -0.082, 0.02, 0.016, 0.30, p_ivory_carved)
    spar_r = _dorsal_cylinder(f"{g_bk6}_gaff_r", pm6, 0.082, 0.02, 0.016, 0.30, p_bronze)
    items.append(_hkn_compile(g_bk6, "Crookshore Whale-Line Tub & Bone Flensing Gaffs", "back", [pad6, tub6, spar_l, spar_r]))

    return items


# ===========================================================================================================
# 4. PRESERVE ALL 10 EXISTING `hueru_kuran` TIERS + APPEND 6 NEW TIERS (`pc_*` STRICTLY LAST!)
# ===========================================================================================================
NEW_HKN_SHARES: List[Tuple[str, float]] = [
    ("kur_rep_tachi_duelist", 0.055),
    ("kur_rep_willow_pavise_guard", 0.050),
    ("kur_rep_amber_spearman", 0.055),
    ("kur_rep_glaive_retainer", 0.050),
    ("kur_rep_maki_bowman", 0.050),
    ("hueru_flensing_naginata_warden", 0.040),
]

NEW_HKN_LABELS: Dict[str, str] = {
    "kur_rep_tachi_duelist": "Kuruneva Republican Maki-e & Amber Tachi Duelist",
    "kur_rep_willow_pavise_guard": "Kuruneva Republican Willow-Stream Tower-Pavise Guard",
    "kur_rep_amber_spearman": "Kuruneva Republican Amber-Studded Leaf-Spearman",
    "kur_rep_glaive_retainer": "Kuruneva Republican Split-Register Naginata Retainer",
    "kur_rep_maki_bowman": "Kuruneva Republican Spiral-Bone Reflex Bowman",
    "hueru_flensing_naginata_warden": "Crookshore Nephrite Flensing-Naginata & Sun-Shield Warden",
}


KUR_PURE_SKIN: List[str] = ["#cfa06b", "#bc8b56", "#a87644", "#946437"]
KUR_PURE_HAIR: List[str] = ["#322116", "#462f1f", "#5b3d28", "#704c32", "#845a3c"]
KUR_WIDE_EYES: List[str] = ["#3b2414", "#6b4722", "#946b28", "#4d6b3b", "#396963", "#486682", "#727b86"]


def _new_hkn_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    duelist_l = "kur_rep_longsword_scabbard" if s == "m" else "kur_rep_buckler"
    kur_pheno = {
        "skin": KUR_PURE_SKIN,
        "hair_colors": KUR_PURE_HAIR,
        "eye_colors": KUR_WIDE_EYES,
    }
    return {
        "kur_rep_tachi_duelist": {
            "head": f"hkn_{s}_rep_tachi_kabuto",
            "torso": f"hkn_{s}_rep_makie_do",
            "gloves": f"hkn_{s}_rep_kote_gauntlets",
            "legs": f"hkn_{s}_rep_kusazuri_hakama",
            "feet": f"hkn_{s}_rep_suneate_boots",
            "back": f"hkn_{s}_rep_sashimono_pack",
            "region": "ukor_tera",
            **kur_pheno,
            "hold": {"R": "kur_rep_longsword", "L": duelist_l},
        },
        "kur_rep_willow_pavise_guard": {
            "head": f"hkn_{s}_rep_pavise_jingasa",
            "torso": f"hkn_{s}_rep_pavise_brigandine",
            "gloves": f"hkn_{s}_rep_pavise_vambraces",
            "legs": f"hkn_{s}_rep_pavise_tassets",
            "feet": f"hkn_{s}_rep_pavise_greaves",
            "back": f"hkn_{s}_rep_pavise_mantlet_rig",
            "region": "ukor_tera",
            "beard": None,
            **kur_pheno,
            "hold": {"R": "kur_rep_dagger", "L": "kur_rep_pavise_shield"},
        },
        "kur_rep_amber_spearman": {
            "head": f"hkn_{s}_rep_amber_helm",
            "torso": f"hkn_{s}_rep_amber_coat",
            "gloves": f"hkn_{s}_rep_amber_bracers",
            "legs": f"hkn_{s}_rep_amber_kilt_trews",
            "feet": f"hkn_{s}_rep_amber_warboots",
            "back": f"hkn_{s}_rep_amber_ration_chest",
            "region": "ukor_tera",
            **kur_pheno,
            "hold": {"R": "kur_rep_spear", "L": "kur_rep_tall_rect_shield"},
        },
        "kur_rep_glaive_retainer": {
            "head": f"hkn_{s}_rep_glaive_eboshi_helm",
            "torso": f"hkn_{s}_rep_glaive_haramaki",
            "gloves": f"hkn_{s}_rep_glaive_gauntlets",
            "legs": f"hkn_{s}_rep_glaive_hakama",
            "feet": f"hkn_{s}_rep_glaive_greave_boots",
            "back": f"hkn_{s}_rep_glaive_banner_cape",
            "region": "kopa_hueru",
            **kur_pheno,
            "hold": {"R": "kur_rep_glaive", "L": "kur_rep_oval_shield"},
        },
        "kur_rep_maki_bowman": {
            "head": f"hkn_{s}_rep_archer_cap",
            "torso": f"hkn_{s}_rep_archer_dogi",
            "gloves": f"hkn_{s}_rep_yugake_gloves",
            "legs": f"hkn_{s}_rep_archer_breeches",
            "feet": f"hkn_{s}_rep_archer_tabi_boots",
            "back": f"hkn_{s}_rep_maki_quiver_pack",
            "region": "ukor_tera",
            **kur_pheno,
            "hold": {"L": "kur_rep_bow"},
        },
        "hueru_flensing_naginata_warden": {
            "head": f"hkn_{s}_flensing_whale_kabuto",
            "torso": f"hkn_{s}_flensing_nephrite_cuirass",
            "gloves": f"hkn_{s}_flensing_whalebone_vambraces",
            "legs": f"hkn_{s}_flensing_apron_breeches",
            "feet": f"hkn_{s}_flensing_deck_boots",
            "back": f"hkn_{s}_flensing_toggle_pack",
            "region": "crookshore",
            "hold": {"R": "msh_hueru_flensing_pole_cleaver", "L": "kur_rep_round_shield"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    base = copy.deepcopy(next(p for p in peoples_raw["peoples"] if p["id"] == CULTURE_ID))
    base["note"] = (
        str(base.get("note", ""))
        + " Kuruneva ethnicity (pure strain on Republican tiers): golden-brown skin, warm brown hair, and a wide range of eye colors (brown, amber, honey-gold, hazel, jade-green, slate-blue, storm-grey)."
    )
    base["skin"] = ["#cfa06b", "#c29362", "#b08050", "#98693e"]
    base["hair"] = ["#241811", "#362419", "#4b3221", "#63422b", "#7a5336"]
    base["eyes"] = list(KUR_WIDE_EYES)

    new_sum = sum(w for _, w in NEW_HKN_SHARES)  # 0.300
    keep_scale = 1.0 - new_sum                   # 0.700

    pos_existing: List[List[Any]] = []
    zero_existing: List[List[Any]] = []
    for tid, w in base["tiers"]:
        if float(w) > 0.0:
            pos_existing.append([tid, round(float(w) * keep_scale, 6)])
        else:
            zero_existing.append([tid, 0.0])

    merged_pos = pos_existing + [[tid, round(float(w), 6)] for tid, w in NEW_HKN_SHARES]
    # Exact 1.000000 normalization on largest positive tier
    drift = round(1.0 - sum(float(w) for _, w in merged_pos), 6)
    merged_pos[0][1] = round(float(merged_pos[0][1]) + drift, 6)

    # All 0.0-share pc_*/hero_* entries strictly LAST!
    final_tiers = merged_pos + zero_existing
    base["tiers"] = final_tiers
    base["tier_shares"] = copy.deepcopy(final_tiers)
    base["tier_labels"].update(NEW_HKN_LABELS)
    base["outfits"]["male"].update(_new_hkn_outfits("m"))
    base["outfits"]["female"].update(_new_hkn_outfits("f"))
    return base


def main() -> None:
    t0 = time.perf_counter()
    with hkn_motif_scope():
        print("[hueru_kuran_native] Compiling 36 mpfb_male garments (6 new tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_hueru_kuran_for_sex("m")

        print("[hueru_kuran_native] Compiling 36 mpfb_female garments (6 new tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_hueru_kuran_for_sex("f")

    people_entry = _build_people_entry()
    pos_sum = round(sum(float(w) for _, w in people_entry["tiers"] if float(w) > 0.0), 6)
    assert len(people_entry["tiers"]) == 16, f"Expected 16 tiers, got {len(people_entry['tiers'])}"
    assert abs(pos_sum - 1.0) < 1e-6, f"Positive shares sum to {pos_sum} != 1.0"
    assert people_entry["tiers"][-1] == ["pc_whalebone_corsair", 0.0], "0.0-share PC must sit strictly last!"
    assert len(male_items) == 36 and len(female_items) == 36, f"Expected 36M+36F, got {len(male_items)}M+{len(female_items)}F"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="hueru_kuran",
    )


if __name__ == "__main__":
    main()
