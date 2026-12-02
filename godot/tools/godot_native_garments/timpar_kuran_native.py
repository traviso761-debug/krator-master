#!/usr/bin/env python3
"""Godot-Native Timpar-Kuran — Kuruneva `Ikki` Wardrobe Builder (`timpar_kuran_native.py`).

Preserves all 12 existing `timpar_kuran` (`tk_*`) tiers in `godot/data/characters/peoples.json` and adds
6 bespoke Kuruneva `Ikki` Godot-native v2 1K PBR + `UV2` beveled M+F tiers
(`6 tiers x 6 slots x 2 bodies = 72` `tkn_{m,f}_*` garments, `12 -> 18` tiers total):
  1. `kur_ikki_naginata_monk`       — R: `kur_ikki_naginata`, L: `kur_ikki_buckler`
  2. `kur_ikki_yari_ashigaru`       — R: `kur_ikki_yari`,     L: `kur_ikki_oval_shield`
  3. `kur_ikki_katana_hatamoto`     — R: `kur_ikki_katana`,   L: `kur_ikki_round_shield`
  4. `kur_ikki_dha_tate_vanguard`   — R: `kur_ikki_dha`,      L: `kur_ikki_tate_shield`
  5. `kur_ikki_curved_tower_warden` — R: `kur_ikki_katana`,   L: `kur_ikki_curved_shield`
  6. `kur_ikki_reflex_archer`       — L: `kur_ikki_bow` (auto-nocks `kur_ikki_arrow`) + sculpted 3D Ikki back quiver

Strict Non-Interference:
  - 0 files touched in `core/charactermodels/`
  - Does NOT touch `godot_native_peoples.json`, `godot_native_props.json`, `kit_godot_native.json`, or `base_godot_native.gshapes.bin`
  - Writes isolated manifest `godot/tools/godot_native_garments/out/timpar_kuran_manifest.json`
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

CULTURE_ID = "timpar_kuran"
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
# 1. KURUNEVA IKKI PALETTE + PROCEDURAL & ON-DISK MOTIFS (`patterns/timpar/*`, `patterns/highlands/*`)
# ===========================================================================================================
TKN_PALETTE_HEX: Dict[str, str] = {
    "tkn_ikki_green":     "#1e4d29",  # Deep forest-green urushi lacquer matching kur_ikki_*
    "tkn_ikki_deep":      "#13351b",  # Shadowed pine-forest lacquer plank
    "tkn_moreu_gold":     "#dfb850",  # Gold moreu scroll & 8-spoke Dharma wheel crest
    "tkn_brass_corner":   "#c29840",  # Riveted brass shield L-corners & ferrules
    "tkn_crimson_odoshi": "#b21f1c",  # Crimson silk odoshi lacing & naginata tassel
    "tkn_crimson_deep":   "#841614",  # Madder-red diamond weave infill
    "tkn_rattan_pale":    "#dac799",  # Woven pale rattan wicker (oval shield, jingasa, grips)
    "tkn_rattan_warm":    "#bfa670",  # Seasoned rattan rim cane
    "tkn_cream_weave":    "#ebe3cd",  # White/cream tsuka & diamond-band highlight
    "tkn_steel_umbo":     "#bfc7cf",  # Brushed steel round-shield & buckler boss
    "tkn_iron_band":      "#2a2926",  # Dark iron rivet-strap across tate & curved shields
    "tkn_monk_ochre":     "#c8862e",  # Ikki league monk saffron-ochre kesa sash
    "tkn_indigo_hemp":    "#1e2a36",  # Dark mountain hemp hakama & under-tunic
    "tkn_cypress_bark":   "#4a3022",  # Veiled-Mountain red-cypress & dark boot leather
}

TKN_PATTERNS: Dict[str, str] = {
    "tkn_formline":     "timpar/formline-crest",
    "tkn_formline_b":   "timpar/formline-crest.b",
    "tkn_nw_totemic":   "highlands/frieze-nw-totemic",
    "tkn_asian_nw":     "highlands/frieze-asian-nw",
}
_TKN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_tkn_patterns() -> None:
    for k, rel in TKN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Timpar-Kuran pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_sheet_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _TKN_MOTIF_CACHE:
        rel = TKN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _TKN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _TKN_MOTIF_CACHE[key]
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


def _procedural_kur_ikki_motif(style: str, w: int, h: int, fg: Any, bg: Any) -> np.ndarray:
    """Synthesize Kuruneva Ikki gold *moreu* arches, red-cream diamond-weave bands & Dharma-wheel panels."""
    H, W = max(int(h), 1), max(int(w), 1)
    v = np.linspace(0.0, 1.0, H, endpoint=False)[:, None]
    u = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]

    if style == "kur_ikki_dharma_panel":
        c_gold = np.asarray(srgb_hex_to_lin("#e2bb52"), dtype=np.float64)[None, None, :]
        c_iron = np.asarray(srgb_hex_to_lin("#292723"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        # Vertical plank seams on forest-green urushi
        seam = np.exp(-((((u * 10.0) % 1.0 - 0.5) / 0.06) ** 2))
        out = out * (1.0 - 0.45 * seam[..., None])
        # Horizontal dark iron rivet straps at v=0.22 and v=0.78
        strap = ((np.abs(v - 0.22) < 0.045) | (np.abs(v - 0.78) < 0.045)).astype(np.float64)[..., None]
        out = out * (1.0 - 0.85 * strap) + c_iron * (0.85 * strap)
        # Central 8-spoke golden Dharma wheel + upper/lower gold moreu scroll flourishes
        dx = (u - 0.5) * 2.2
        dy = (v - 0.5) * 2.2
        rr = np.hypot(dx, dy)
        ang = np.arctan2(dy, dx)
        rim_w = np.exp(-(((rr - 0.44) / 0.055) ** 2)) + np.exp(-(((rr - 0.14) / 0.045) ** 2))
        spokes = np.exp(-((np.sin(ang * 4.0) * rr / 0.042) ** 2)) * ((rr >= 0.12) & (rr <= 0.52)).astype(np.float64)
        moreu_arch = np.exp(-(((v - (0.14 + 0.05 * np.cos(u * 4.0 * math.pi))) / 0.032) ** 2))
        w_g = np.clip(rim_w + spokes + 0.85 * moreu_arch, 0.0, 1.0)[..., None]
        return np.clip(out * (1.0 - w_g) + c_gold * w_g, 0.0, 1.0)

    if style == "kur_ikki_diamond_band":
        c_cream = np.asarray(srgb_hex_to_lin("#ebe3cd"), dtype=np.float64)[None, None, :]
        c_red = np.asarray(srgb_hex_to_lin("#ab251d"), dtype=np.float64)[None, None, :]
        c_gold = np.asarray(srgb_hex_to_lin("#dfb850"), dtype=np.float64)[None, None, :]
        du = np.abs(((u * 11.0) % 1.0) - 0.5) * 2.0
        dv = np.abs(v - 0.5) * 2.0
        d = du + dv
        cream_m = (((d >= 0.44) & (d <= 0.74)) | (d < 0.22)).astype(np.float64)[..., None]
        gold_rim = ((v < 0.12) | (v > 0.88)).astype(np.float64)[..., None]
        out = c_red * (1.0 - cream_m) + c_cream * cream_m
        return np.clip(out * (1.0 - 0.88 * gold_rim) + c_gold * (0.88 * gold_rim), 0.0, 1.0)

    # `kur_ikki_rattan_zig`: woven pale rattan with dyed forest-green chevron band (matching kur_ikki_oval_shield!)
    zig_v = 0.5 + 0.18 * (2.0 * np.abs(((u * 9.0) % 1.0) - 0.5) - 0.5)
    zig = (np.abs(v - zig_v) < 0.11).astype(np.float64)[..., None]
    cane = 0.90 + 0.10 * np.cos(v * 34.0 * math.pi) * np.cos(u * 22.0 * math.pi)
    out = (bg_c * cane[..., None]) * (1.0 - 0.86 * zig) + fg_c * (0.86 * zig)
    return np.clip(out, 0.0, 1.0)


@contextmanager
def tkn_motif_scope():
    verify_tkn_patterns()
    register_palette(TKN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in TKN_PATTERNS:
            return _sample_sheet_motif(base, w, h, fg, bg, aspect=aspect)
        if base in ("kur_ikki_dharma_panel", "kur_ikki_diamond_band", "kur_ikki_rattan_zig"):
            return _procedural_kur_ikki_motif(base, w, h, fg, bg)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. GEOMETRY & NON-METALLIC WOVEN RATTAN / URUSHI HELPERS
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
    """Restore woven rattan/straw/cloth paint after `plate_forge` helpers that call `ensure_armor_metal`."""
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


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.060, clearance: float = 0.0098) -> Part:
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


def _dharma_wheel_crest_3d(name: str, ctr: np.ndarray, n_out: np.ndarray, side_v: np.ndarray, radius: float, gold_paint: Any, joint: Optional[str] = "Head", role: Optional[str] = None) -> List[Part]:
    """Sculpted 3D 8-spoke golden Dharma wheel (`Dharmachakra`) matching `kur_ikki_tate_shield` & `kur_ikki_oval_shield`!"""
    up_v = np.cross(n_out, side_v)
    up_v /= max(float(np.linalg.norm(up_v)), 1e-6)
    pts: List[Part] = []
    # Outer rim ring (16-segment closed torus loop) + central hub boss + 8 radial spokes
    ring_p = [
        ctr + n_out * 0.003 + (math.cos(a) * side_v + math.sin(a) * up_v) * radius
        for a in np.linspace(0.0, 2.0 * math.pi, 17)
    ]
    rim = _acc_tube(f"{name}_rim", ring_p, radius * 0.14, gold_paint, n=8, rigid_joint=joint)
    hub = rosette(f"{name}_hub", ctr + n_out * 0.005, n_out, side_v, radius * 0.34, gold_paint, n=12, thick=0.008, rigid_joint=joint)
    pts.extend([rim, hub])
    for k in range(4):
        ang = k * (math.pi / 4.0)
        d_sp = math.cos(ang) * side_v + math.sin(ang) * up_v
        sp = tube(
            f"{name}_sp{k}",
            [ctr + n_out * 0.003 - d_sp * (radius * 1.12), ctr + n_out * 0.004, ctr + n_out * 0.003 + d_sp * (radius * 1.12)],
            [radius * 0.08, radius * 0.11, radius * 0.08],
            gold_paint, n=6, rigid_joint=joint,
        )
        pts.append(sp)
    if role is not None:
        for p in pts:
            p.role = role
            p.no_conform = True
    return pts


def _chest_dharma_wheel(name: str, z_pos: float, radius: float, gold_paint: Any, host_parts: Any) -> List[Part]:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.024) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.024) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    ctr = np.array([float(c2[0]), y_front - 0.0045, float(z_pos)], dtype=np.float64)
    return _dharma_wheel_crest_3d(name, ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), radius, gold_paint, joint=None, role="band")


def _rattan_jingasa_hat(gid: str, bowl_paint: Any, rattan_paint: Any, gold_paint: Any, brim_w: float = 0.070, with_dharma: bool = True) -> List[Part]:
    """Low-domed spherical woven rattan & forest-green *jingasa* (`0` ogive spire!) + 3D golden Dharma wheel."""
    bowl = pf.forged_skull_bowl(f"{gid}_bowl", bowl_paint, f_brow=0.63, f_low=-0.07, ease=0.0175, medial_comb=0.0020)
    if (bowl_paint.get("fabric") or "").startswith("straw."):
        bowl.paint = bowl_paint
    rb = crown_band(f"{gid}_band", rattan_paint, 0.62, 0.69, ease=0.021, flare=0.005, rows=4, n=42)
    br = brim(f"{gid}_brim", 0.635, brim_w, rattan_paint, ease=0.020, rows=6, n=42, droop=0.018)
    parts: List[Part] = [bowl, rb, br]
    if with_dharma:
        _, fwd, rgt, up, _, _, _, _ = pf._skull_basis()
        c_mid = bowl.P.shape[1] // 4
        p_front = bowl.P[4, c_mid].copy() + fwd * 0.005 + up * 0.010
        parts.extend(_dharma_wheel_crest_3d(f"{gid}_dharma", p_front, fwd, rgt, 0.024, gold_paint, joint="Head"))
    return parts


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


def _tkn_compile(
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
# 3. SIX KURUNEVA IKKI M+F TIERS (`72` GARMENTS: `36M + 36F`)
# ===========================================================================================================
def build_timpar_kuran_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_ikki_gusoku = P(
        "tkn_ikki_green", 0.04, fabric="armor.lamellar.urushi",
        bands=[
            B("top", 0.00, 0.055, "kur_ikki_diamond_band", "tkn_cream_weave", "tkn_crimson_odoshi"),
            B("bottom", 0.00, 0.075, "kur_ikki_diamond_band", "tkn_cream_weave", "tkn_crimson_odoshi"),
        ],
        panels=[PN(0.28, 0.72, "kur_ikki_dharma_panel", "tkn_moreu_gold", "tkn_ikki_green")],
    )
    p_ikki_green_lacq = P(
        "tkn_ikki_green", 0.04, fabric="armor.lamellar.urushi",
        bands=[B("bottom", 0.00, 0.055, "kur_ikki_diamond_band", "tkn_cream_weave", "tkn_crimson_odoshi")],
    )
    p_crimson_odoshi = P(
        "tkn_crimson_odoshi", 0.06, fabric="armor.lamellar.urushi",
        bands=[B("bottom", 0.00, 0.055, "kur_ikki_diamond_band", "tkn_cream_weave", "tkn_ikki_green")],
    )
    p_rattan_wicker = P(
        "tkn_rattan_pale", 0.08, fabric="straw.reed.plaited",
        bands=[B("bottom", 0.00, 0.065, "kur_ikki_rattan_zig", "tkn_ikki_green", "tkn_rattan_pale")],
    )
    p_gold = P("tkn_moreu_gold", 0.03, fabric="metal.gold")
    p_brass = P("tkn_brass_corner", 0.04, fabric="metal.brass")
    p_steel = P("tkn_steel_umbo", 0.03, fabric="metal.steel")
    p_kesa_ochre = P(
        "tkn_monk_ochre", 0.08, fabric="cloth.brocade.damask",
        bands=[B("bottom", 0.00, 0.055, "kur_ikki_diamond_band", "tkn_cream_weave", "tkn_crimson_odoshi")],
    )
    p_indigo_hakama = P(
        "tkn_indigo_hemp", 0.08, fabric="cloth.weave.twill",
        bands=[B("bottom", 0.00, 0.065, "tkn_nw_totemic", "tkn_moreu_gold", "tkn_ikki_green")],
    )
    p_forest_cloth = P(
        "tkn_ikki_deep", 0.08, fabric="cloth.weave.twill",
        bands=[B("bottom", 0.00, 0.055, "kur_ikki_diamond_band", "tkn_cream_weave", "tkn_crimson_odoshi")],
    )
    p_leather = P("tkn_cypress_bark", 0.06, fabric="leather.cuir_bouilli")

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `kur_ikki_naginata_monk` (R: kur_ikki_naginata, L: kur_ikki_buckler)
    # -------------------------------------------------------------------------------------------------------
    g_h1 = f"tkn_{s}_ikki_monk_ajirogasa"
    items.append(_tkn_compile(
        g_h1, "Kuruneva Ikki Woven-Rattan Dharma Monk Ajirogasa", "head",
        _rattan_jingasa_hat(g_h1, p_rattan_wicker, p_rattan_wicker, p_gold, brim_w=0.074, with_dharma=True),
        covers_hair=True,
    ))

    g_t1 = f"tkn_{s}_ikki_monk_gusoku"
    c1, ov_fn1 = pf.forged_cuirass(g_t1, p_ikki_gusoku, p_brass, style="lamellar")
    slv1 = _tapered_sleeves(g_t1, p_indigo_hakama)
    _tag_pbr(slv1, pattern="highlands/frieze-nw-totemic", pat_albedo_mix=0.35)
    _pre_expand_trunk_for_sleeves(c1, slv1)
    col1 = stand_collar(f"{g_t1}_collar", p_crimson_odoshi, high=0.034)
    pauld1 = pf.forged_pauldrons(f"{g_t1}_sode", p_ikki_green_lacq, p_crimson_odoshi, lames=3, haute_piece=False)
    kesa1 = _proud_crossed_sash(f"{g_t1}_kesa", p_kesa_ochre, [c1], width=0.068)
    belt1 = _proud_belt(f"{g_t1}_obi", core.WAIST + 0.024, core.WAIST - 0.034, p_crimson_odoshi, [c1], clearance=0.015)
    dh1 = _chest_dharma_wheel(f"{g_t1}_dharma", core.CHEST + 0.016, 0.026, p_gold, [c1, kesa1])
    items.append(_tkn_compile(
        g_t1, "Kuruneva Ikki Dharma-Monk Kozane & Kesa Cuirass", "torso",
        [c1, slv1, ov_fn1(c1), col1, pauld1, kesa1, belt1, dh1],
    ))

    g_gl1 = f"tkn_{s}_ikki_monk_kote"
    items.append(_tkn_compile(
        g_gl1, "Kuruneva Ikki Crimson-Odoshi & Rattan Kote Gloves", "gloves",
        _sealed_gloves(g_gl1, p_ikki_green_lacq, p_crimson_odoshi),
    ))

    g_lg1 = f"tkn_{s}_ikki_monk_hakama"
    lg1_parts = pf.forged_pteruges_skirt(
        g_lg1, p_ikki_green_lacq, p_indigo_hakama, metal_trim_paint=p_brass,
        n_straps=14, with_tassets=True, tasset_paint=p_crimson_odoshi,
    )
    items.append(_tkn_compile(g_lg1, "Kuruneva Ikki Crimson-Laced Kusazuri & Monk Hakama", "legs", lg1_parts, legged=True))

    g_ft1 = f"tkn_{s}_ikki_monk_waraji_greaves"
    items.append(_tkn_compile(
        g_ft1, "Kuruneva Ikki Lacquered Suneate & Cypress Monk Boots", "feet",
        pf.forged_greaves_and_sabatons(g_ft1, p_ikki_green_lacq, trim_paint=p_brass, boot_leather_paint=p_leather, poleyn=True, sabatons=False),
    ))

    g_bk1 = f"tkn_{s}_ikki_sutra_shrine_pack"
    pad1, pm1 = _dorsal_pad(g_bk1, p_leather)
    shrine1 = _dorsal_box(f"{g_bk1}_oi_box", pm1, 0.0, 0.0, 0.17, 0.25, 0.074, p_ikki_gusoku)
    dh_b1 = _dharma_wheel_crest_3d(f"{g_bk1}_dharma", pm1 + np.array([0.0, 0.075, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_gold, joint="Spine2", role="drape")
    items.append(_tkn_compile(g_bk1, "Kuruneva Ikki Dharma-Wheel Sutra Shrine Box", "back", [pad1, shrine1, dh_b1]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `kur_ikki_yari_ashigaru` (R: kur_ikki_yari, L: kur_ikki_oval_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h2 = f"tkn_{s}_ikki_ashigaru_jingasa"
    items.append(_tkn_compile(
        g_h2, "Kuruneva Ikki Green-Urushi & Rattan Ashigaru Jingasa", "head",
        _rattan_jingasa_hat(g_h2, p_ikki_green_lacq, p_rattan_wicker, p_gold, brim_w=0.068, with_dharma=True),
        covers_hair=True,
    ))

    g_t2 = f"tkn_{s}_ikki_okegawa_do"
    c2, ov_fn2 = pf.forged_cuirass(g_t2, p_ikki_gusoku, p_brass, style="segmentata", rivets=True)
    slv2 = _tapered_sleeves(g_t2, p_forest_cloth)
    _pre_expand_trunk_for_sleeves(c2, slv2)
    gorg2 = pf.forged_gorget(f"{g_t2}_gorget", p_ikki_green_lacq, p_brass, [c2])
    pauld2 = _restore_nonmetal_paint(
        pf.forged_pauldrons(f"{g_t2}_rattan_sode", p_rattan_wicker, p_ikki_green_lacq, lames=3, haute_piece=False),
        p_rattan_wicker,
    )
    belt2 = _proud_belt(f"{g_t2}_obi", core.WAIST + 0.025, core.WAIST - 0.033, p_rattan_wicker, [c2])
    items.append(_tkn_compile(
        g_t2, "Kuruneva Ikki Green-Urushi Okegawa-Do & Rattan Sode", "torso",
        [c2, slv2, ov_fn2(c2), gorg2, pauld2, belt2],
    ))

    g_gl2 = f"tkn_{s}_ikki_rattan_bracers"
    items.append(_tkn_compile(
        g_gl2, "Kuruneva Ikki Woven-Rattan & Green-Lacquer Bracers", "gloves",
        _sealed_gloves(g_gl2, p_rattan_wicker, p_leather),
    ))

    g_lg2 = f"tkn_{s}_ikki_ashigaru_tassets"
    tr2 = _tucked_trousers(g_lg2, p_forest_cloth, ease=0.012)
    tas2 = _restore_nonmetal_paint(
        pf.forged_tassets(g_lg2, p_rattan_wicker, trim_paint=p_ikki_green_lacq, lames=3, ease=0.027),
        p_rattan_wicker,
    )
    items.append(_tkn_compile(g_lg2, "Kuruneva Ikki Woven-Rattan Tassets & Forest Breeches", "legs", tr2 + tas2, legged=True))

    g_ft2 = f"tkn_{s}_ikki_ashigaru_boots"
    items.append(_tkn_compile(
        g_ft2, "Kuruneva Ikki Rattan-Cuffed Ashigaru Warboots", "feet",
        _clean_boots(g_ft2, p_leather, p_ikki_green_lacq, cuff_paint=p_rattan_wicker, top=0.37),
    ))

    g_bk2 = f"tkn_{s}_ikki_rattan_creel_pack"
    pad2, pm2 = _dorsal_pad(g_bk2, p_leather)
    creel2 = _dorsal_cylinder(f"{g_bk2}_creel", pm2, 0.0, -0.01, 0.068, 0.23, p_rattan_wicker)
    tube2 = _dorsal_cylinder(f"{g_bk2}_pennant_tube", pm2, -0.078, 0.03, 0.020, 0.30, p_ikki_green_lacq)
    items.append(_tkn_compile(g_bk2, "Kuruneva Ikki Woven-Rattan Ration Basket & Pennant Case", "back", [pad2, creel2, tube2]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `kur_ikki_katana_hatamoto` (R: kur_ikki_katana, L: kur_ikki_round_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h3 = f"tkn_{s}_ikki_hatamoto_kabuto"
    h3_parts = pf.forged_galea(
        g_h3, p_ikki_green_lacq, p_gold, crest_paint=p_crimson_odoshi, transverse=True,
        cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    _, fwd3, rgt3, up3, _, _, _, _ = pf._skull_basis()
    p_fr3 = h3_parts[0].P[3, h3_parts[0].P.shape[1] // 4].copy() + fwd3 * 0.005 + up3 * 0.010
    h3_parts.extend(_dharma_wheel_crest_3d(f"{g_h3}_dharma", p_fr3, fwd3, rgt3, 0.025, p_gold, joint="Head"))
    items.append(_tkn_compile(g_h3, "Kuruneva Ikki Dharma-Crest Crimson-Plume Hatamoto Kabuto", "head", h3_parts, covers_hair=True))

    g_t3 = f"tkn_{s}_ikki_hatamoto_gusoku"
    c3, ov_fn3 = pf.forged_cuirass(g_t3, p_ikki_gusoku, p_gold, style="talia_plate", rivets=True)
    slv3 = _tapered_sleeves(g_t3, p_indigo_hakama)
    _tag_pbr(slv3, pattern="timpar/formline-crest", pat_albedo_mix=0.36)
    _pre_expand_trunk_for_sleeves(c3, slv3)
    gorg3 = pf.forged_gorget(f"{g_t3}_gorget", p_crimson_odoshi, p_gold, [c3])
    pauld3 = pf.forged_pauldrons(f"{g_t3}_sode", p_ikki_green_lacq, p_gold, lames=4, haute_piece=True, besagew=True)
    belt3 = _proud_belt(f"{g_t3}_obi", core.WAIST + 0.026, core.WAIST - 0.035, p_crimson_odoshi, [c3])
    # Steel umbo + gold Dharma ring matching `kur_ikki_round_shield`!
    umbo3 = _chest_dharma_wheel(f"{g_t3}_umbo_wheel", core.CHEST + 0.014, 0.028, p_gold, [c3])
    items.append(_tkn_compile(
        g_t3, "Kuruneva Ikki Hatamoto Moreu-Lacquer Gusoku Panoply", "torso",
        [c3, slv3, ov_fn3(c3), gorg3, pauld3, belt3, umbo3],
    ))

    g_gl3 = f"tkn_{s}_ikki_hatamoto_gauntlets"
    items.append(_tkn_compile(
        g_gl3, "Kuruneva Ikki Gilt-Rimmed Green-Urushi Hatamoto Gauntlets", "gloves",
        pf.forged_plate_gauntlets(g_gl3, p_ikki_green_lacq, p_gold, finger_paint=p_crimson_odoshi, couter=True),
    ))

    g_lg3 = f"tkn_{s}_ikki_hatamoto_kusazuri"
    lg3_parts = pf.forged_pteruges_skirt(
        g_lg3, p_ikki_gusoku, p_indigo_hakama, metal_trim_paint=p_gold,
        n_straps=16, with_tassets=True, tasset_paint=p_ikki_green_lacq,
    )
    items.append(_tkn_compile(g_lg3, "Kuruneva Ikki Moreu-Scroll Kusazuri & Tassets", "legs", lg3_parts, legged=True))

    g_ft3 = f"tkn_{s}_ikki_hatamoto_suneate"
    items.append(_tkn_compile(
        g_ft3, "Kuruneva Ikki Steel-Poleyn Hatamoto Suneate Greaves", "feet",
        pf.forged_greaves_and_sabatons(g_ft3, p_ikki_green_lacq, trim_paint=p_steel, boot_leather_paint=p_crimson_odoshi, poleyn=True, sabatons=True),
    ))

    g_bk3 = f"tkn_{s}_ikki_sashimono_rig"
    pad3, pm3 = _dorsal_pad(g_bk3, p_crimson_odoshi)
    box3 = _dorsal_box(f"{g_bk3}_mount", pm3, 0.0, 0.0, 0.16, 0.24, 0.068, p_ikki_green_lacq)
    mast_l = _dorsal_cylinder(f"{g_bk3}_rod_l", pm3, -0.065, 0.03, 0.016, 0.32, p_brass)
    mast_r = _dorsal_cylinder(f"{g_bk3}_rod_r", pm3, 0.065, 0.03, 0.016, 0.32, p_brass)
    dh_b3 = _dharma_wheel_crest_3d(f"{g_bk3}_dharma", pm3 + np.array([0.0, 0.070, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_gold, joint="Spine2", role="drape")
    items.append(_tkn_compile(g_bk3, "Kuruneva Ikki Brass-Rod Dharma Sashimono Rig", "back", [pad3, box3, mast_l, mast_r, dh_b3]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `kur_ikki_dha_tate_vanguard` (R: kur_ikki_dha, L: kur_ikki_tate_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h4 = f"tkn_{s}_ikki_tate_menpo_helm"
    h4_parts = pf.forged_galea(
        g_h4, p_ikki_green_lacq, p_brass, visor_style="siege_slit", visor_paint=p_brass,
        cheek_guards=False, neck_guard=True, brow_peak=False, brow_f=0.63,
    )
    items.append(_tkn_compile(
        g_h4, "Kuruneva Ikki Brass-Visored Tate Vanguard Kabuto", "head",
        h4_parts, covers_hair=True, covers_face=True,
    ))

    g_t4 = f"tkn_{s}_ikki_tate_plank_cuirass"
    c4, ov_fn4 = pf.forged_cuirass(g_t4, p_ikki_gusoku, p_brass, style="uruk_slab", plackart=True, rivets=True)
    slv4 = _tapered_sleeves(g_t4, p_forest_cloth)
    _pre_expand_trunk_for_sleeves(c4, slv4)
    gorg4 = pf.forged_gorget(f"{g_t4}_gorget", p_brass, p_crimson_odoshi, [c4])
    pauld4 = pf.forged_pauldrons(f"{g_t4}_pauld", p_ikki_green_lacq, p_brass, lames=4, haute_piece=True)
    belt4 = _proud_belt(f"{g_t4}_belt", core.WAIST + 0.025, core.WAIST - 0.035, p_brass, [c4], clearance=0.0145)
    items.append(_tkn_compile(
        g_t4, "Kuruneva Ikki Brass-Cornered Green-Plank Tate Cuirass", "torso",
        [c4, slv4, ov_fn4(c4), gorg4, pauld4, belt4],
    ))

    g_gl4 = f"tkn_{s}_ikki_tate_vambraces"
    items.append(_tkn_compile(
        g_gl4, "Kuruneva Ikki Brass-Flanged Heavy Tate Vambraces", "gloves",
        _sealed_gloves(g_gl4, p_crimson_odoshi, p_leather) + pf.forged_vambraces(f"{g_gl4}_vb", p_ikki_green_lacq, p_brass, couter=True),
    ))

    g_lg4 = f"tkn_{s}_ikki_tate_tassets"
    tr4 = _tucked_trousers(g_lg4, p_indigo_hakama, ease=0.013)
    _tag_pbr(tr4, pattern="timpar/formline-crest.b", pat_albedo_mix=0.38)
    tas4 = pf.forged_tassets(g_lg4, p_ikki_green_lacq, trim_paint=p_brass, lames=4, ease=0.028)
    items.append(_tkn_compile(g_lg4, "Kuruneva Ikki Brass-Rimmed Green-Plank Tassets", "legs", tr4 + tas4, legged=True))

    g_ft4 = f"tkn_{s}_ikki_tate_sabatons"
    items.append(_tkn_compile(
        g_ft4, "Kuruneva Ikki Brass-Keel Heavy Tate Greaves & Sabatons", "feet",
        pf.forged_greaves_and_sabatons(g_ft4, p_ikki_green_lacq, trim_paint=p_brass, boot_leather_paint=p_leather, poleyn=True, sabatons=True),
    ))

    g_bk4 = f"tkn_{s}_ikki_reserve_tate_pack"
    pad4, pm4 = _dorsal_pad(g_bk4, p_leather, size=(0.20, 0.044, 0.25))
    tate_bk = _dorsal_box(f"{g_bk4}_tate_plank", pm4, 0.0, 0.01, 0.22, 0.28, 0.050, p_ikki_gusoku)
    dh_b4 = _dharma_wheel_crest_3d(f"{g_bk4}_dharma", pm4 + np.array([0.0, 0.052, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_gold, joint="Spine2", role="drape")
    items.append(_tkn_compile(g_bk4, "Kuruneva Ikki Dharma-Crest Reserve Tate Shield-Pack", "back", [pad4, tate_bk, dh_b4]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `kur_ikki_curved_tower_warden` (R: kur_ikki_katana, L: kur_ikki_curved_shield)
    # -------------------------------------------------------------------------------------------------------
    g_h5 = f"tkn_{s}_ikki_warden_helm"
    h5_parts = pf.forged_galea(
        g_h5, p_ikki_green_lacq, p_brass, crest_paint=p_gold, transverse=False,
        cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    )
    items.append(_tkn_compile(g_h5, "Kuruneva Ikki Gilt-Comb Tower-Warden Helm", "head", h5_parts, covers_hair=True))

    g_t5 = f"tkn_{s}_ikki_warden_do"
    c5, ov_fn5 = pf.forged_cuirass(g_t5, p_ikki_gusoku, p_gold, style="lamellar")
    slv5 = _tapered_sleeves(g_t5, p_forest_cloth)
    _tag_pbr(slv5, pattern="highlands/frieze-asian-nw", pat_albedo_mix=0.38)
    _pre_expand_trunk_for_sleeves(c5, slv5)
    gorg5 = pf.forged_gorget(f"{g_t5}_gorget", p_ikki_green_lacq, p_gold, [c5])
    pauld5 = pf.forged_pauldrons(f"{g_t5}_pauld", p_crimson_odoshi, p_gold, lames=3, haute_piece=True)
    sash5 = _proud_crossed_sash(f"{g_t5}_baldric", p_crimson_odoshi, [c5], width=0.054)
    belt5 = _proud_belt(f"{g_t5}_belt", core.WAIST + 0.025, core.WAIST - 0.034, p_gold, [c5], clearance=0.0145)
    items.append(_tkn_compile(
        g_t5, "Kuruneva Ikki Crimson-Baldric Tower-Warden Gusoku", "torso",
        [c5, slv5, ov_fn5(c5), gorg5, pauld5, sash5, belt5],
    ))

    g_gl5 = f"tkn_{s}_ikki_warden_gauntlets"
    items.append(_tkn_compile(
        g_gl5, "Kuruneva Ikki Crimson-Odoshi Tower-Warden Gauntlets", "gloves",
        pf.forged_plate_gauntlets(g_gl5, p_crimson_odoshi, p_brass, finger_paint=p_leather, couter=True),
    ))

    g_lg5 = f"tkn_{s}_ikki_warden_kilt"
    lg5_parts = pf.forged_pteruges_skirt(
        g_lg5, p_crimson_odoshi, p_forest_cloth, metal_trim_paint=p_gold, n_straps=16, with_tassets=False,
    )
    items.append(_tkn_compile(g_lg5, "Kuruneva Ikki Diamond-Bordered Warden Kilt & Trews", "legs", lg5_parts, legged=True))

    g_ft5 = f"tkn_{s}_ikki_warden_greaves"
    items.append(_tkn_compile(
        g_ft5, "Kuruneva Ikki Brass-Poleyn Warden Greave-Boots", "feet",
        pf.forged_greaves_and_sabatons(g_ft5, p_ikki_green_lacq, trim_paint=p_gold, boot_leather_paint=p_leather, poleyn=True, sabatons=False),
    ))

    g_bk5 = f"tkn_{s}_ikki_warden_cape"
    items.append(_tkn_compile(g_bk5, "Kuruneva Ikki Moreu-Scroll Forest-Urushi War-Mantle", "back", [_scapula_war_cape(g_bk5, p_ikki_gusoku)]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `kur_ikki_reflex_archer` (L: kur_ikki_bow + sculpted 3D Ikki Green-Urushi & Rattan Back Quiver!)
    # -------------------------------------------------------------------------------------------------------
    g_h6 = f"tkn_{s}_ikki_archer_hat"
    items.append(_tkn_compile(
        g_h6, "Kuruneva Ikki Rattan-Rim Reflex-Archer Cap", "head",
        _rattan_jingasa_hat(g_h6, p_ikki_green_lacq, p_rattan_wicker, p_gold, brim_w=0.048, with_dharma=True),
        covers_hair=True,
    ))

    g_t6 = f"tkn_{s}_ikki_archer_dogi"
    tr6 = torso_tube(f"{g_t6}_trunk", core.TOP - 0.004, core.WAIST - 0.050, 0.020, p_ikki_gusoku, n=52, rows=22)
    slv6 = _tapered_sleeves(g_t6, p_forest_cloth, ease=0.0135)
    _pre_expand_trunk_for_sleeves(tr6, slv6)
    col6 = stand_collar(f"{g_t6}_collar", p_rattan_wicker, high=0.032)
    pauld6 = pf.forged_pauldrons(f"{g_t6}_r_sode", p_ikki_green_lacq, p_brass, sides=(R,), lames=3, haute_piece=False)
    sash6 = _proud_crossed_sash(f"{g_t6}_bowstrap", p_rattan_wicker, [tr6], width=0.048)
    belt6 = _proud_belt(f"{g_t6}_obi", core.WAIST + 0.024, core.WAIST - 0.032, p_crimson_odoshi, [tr6], clearance=0.014)
    items.append(_tkn_compile(
        g_t6, "Kuruneva Ikki Rattan-Bound Reflex-Archer Dogi", "torso",
        [tr6, slv6, col6, pauld6, sash6, belt6],
    ))

    g_gl6 = f"tkn_{s}_ikki_yugake_gloves"
    items.append(_tkn_compile(
        g_gl6, "Kuruneva Ikki Rattan-Wrapped Yugake Shooting Gloves", "gloves",
        _sealed_gloves(g_gl6, p_ikki_green_lacq, p_rattan_wicker),
    ))

    g_lg6 = f"tkn_{s}_ikki_archer_breeches"
    tr6_lg = _tucked_trousers(g_lg6, p_indigo_hakama, ease=0.011, bag=0.005)
    items.append(_tkn_compile(g_lg6, "Kuruneva Ikki Diamond-Cuffed Archer Breeches", "legs", tr6_lg, legged=True))

    g_ft6 = f"tkn_{s}_ikki_archer_boots"
    items.append(_tkn_compile(
        g_ft6, "Kuruneva Ikki Crimson-Tied Stalker Boots", "feet",
        _clean_boots(g_ft6, p_leather, p_forest_cloth, cuff_paint=p_crimson_odoshi, top=0.35),
    ))

    g_bk6 = f"tkn_{s}_ikki_quiver_pack"
    pad6, pm6 = _dorsal_pad(g_bk6, p_leather, size=(0.17, 0.040, 0.22))
    quiv6 = _dorsal_cylinder(f"{g_bk6}_quiver", pm6, 0.025, -0.01, 0.044, 0.30, p_ikki_green_lacq, tilt_x=0.18)
    q_rim6 = _dorsal_cylinder(f"{g_bk6}_rattan_throat", pm6, 0.050, 0.13, 0.048, 0.040, p_rattan_wicker, tilt_x=0.18)
    p_fletch = P("tkn_cream_weave", 0.04, fabric="plumage.feathers.raptor")
    arrows6 = [
        _dorsal_cylinder(f"{g_bk6}_arr_{k_a}", pm6, 0.062 + dx_a, 0.19, 0.0055, 0.11, p_fletch, tilt_x=0.18)
        for k_a, dx_a in enumerate((-0.018, -0.006, 0.006, 0.018))
    ]
    items.append(_tkn_compile(
        g_bk6, "Kuruneva Ikki Green-Urushi & Rattan Bodkin-Arrow Quiver", "back",
        [pad6, quiv6, q_rim6, arrows6],
    ))

    return items


# ===========================================================================================================
# 4. PRESERVE ALL 12 EXISTING `timpar_kuran` TIERS + APPEND 6 NEW TIERS (`pc_*` & `hero_*` STRICTLY LAST!)
# ===========================================================================================================
NEW_TKN_SHARES: List[Tuple[str, float]] = [
    ("kur_ikki_naginata_monk", 0.050),
    ("kur_ikki_yari_ashigaru", 0.055),
    ("kur_ikki_katana_hatamoto", 0.050),
    ("kur_ikki_dha_tate_vanguard", 0.050),
    ("kur_ikki_curved_tower_warden", 0.045),
    ("kur_ikki_reflex_archer", 0.050),
]

NEW_TKN_LABELS: Dict[str, str] = {
    "kur_ikki_naginata_monk": "Kuruneva Ikki Dharma-Wheel Naginata League-Monk",
    "kur_ikki_yari_ashigaru": "Kuruneva Ikki Rattan-Shield & Diamond-Yari Ashigaru",
    "kur_ikki_katana_hatamoto": "Kuruneva Ikki Moreu-Lacquer Katana & Umbo Hatamoto",
    "kur_ikki_dha_tate_vanguard": "Kuruneva Ikki Dha-Sabre & Dharma-Tate Vanguard",
    "kur_ikki_curved_tower_warden": "Kuruneva Ikki Curved-Tower Shield & Katana Warden",
    "kur_ikki_reflex_archer": "Kuruneva Ikki Lacquered Reflex-Bow & Bodkin Archer",
}


KUR_PURE_SKIN: List[str] = ["#cfa06b", "#bc8b56", "#a87644", "#946437"]
KUR_PURE_HAIR: List[str] = ["#322116", "#462f1f", "#5b3d28", "#704c32", "#845a3c"]
KUR_WIDE_EYES: List[str] = ["#3b2414", "#6b4722", "#946b28", "#4d6b3b", "#396963", "#486682", "#727b86"]


def _new_tkn_outfits(s: str) -> Dict[str, Dict[str, Any]]:
    kur_pheno = {
        "skin": KUR_PURE_SKIN,
        "hair_colors": KUR_PURE_HAIR,
        "eye_colors": KUR_WIDE_EYES,
    }
    return {
        "kur_ikki_naginata_monk": {
            "head": f"tkn_{s}_ikki_monk_ajirogasa",
            "torso": f"tkn_{s}_ikki_monk_gusoku",
            "gloves": f"tkn_{s}_ikki_monk_kote",
            "legs": f"tkn_{s}_ikki_monk_hakama",
            "feet": f"tkn_{s}_ikki_monk_waraji_greaves",
            "back": f"tkn_{s}_ikki_sutra_shrine_pack",
            **kur_pheno,
            "hold": {"R": "kur_ikki_naginata", "L": "kur_ikki_buckler"},
        },
        "kur_ikki_yari_ashigaru": {
            "head": f"tkn_{s}_ikki_ashigaru_jingasa",
            "torso": f"tkn_{s}_ikki_okegawa_do",
            "gloves": f"tkn_{s}_ikki_rattan_bracers",
            "legs": f"tkn_{s}_ikki_ashigaru_tassets",
            "feet": f"tkn_{s}_ikki_ashigaru_boots",
            "back": f"tkn_{s}_ikki_rattan_creel_pack",
            **kur_pheno,
            "hold": {"R": "kur_ikki_yari", "L": "kur_ikki_oval_shield"},
        },
        "kur_ikki_katana_hatamoto": {
            "head": f"tkn_{s}_ikki_hatamoto_kabuto",
            "torso": f"tkn_{s}_ikki_hatamoto_gusoku",
            "gloves": f"tkn_{s}_ikki_hatamoto_gauntlets",
            "legs": f"tkn_{s}_ikki_hatamoto_kusazuri",
            "feet": f"tkn_{s}_ikki_hatamoto_suneate",
            "back": f"tkn_{s}_ikki_sashimono_rig",
            **kur_pheno,
            "hold": {"R": "kur_ikki_katana", "L": "kur_ikki_round_shield"},
        },
        "kur_ikki_dha_tate_vanguard": {
            "head": f"tkn_{s}_ikki_tate_menpo_helm",
            "torso": f"tkn_{s}_ikki_tate_plank_cuirass",
            "gloves": f"tkn_{s}_ikki_tate_vambraces",
            "legs": f"tkn_{s}_ikki_tate_tassets",
            "feet": f"tkn_{s}_ikki_tate_sabatons",
            "back": f"tkn_{s}_ikki_reserve_tate_pack",
            "beard": None,
            **kur_pheno,
            "hold": {"R": "kur_ikki_dha", "L": "kur_ikki_tate_shield"},
        },
        "kur_ikki_curved_tower_warden": {
            "head": f"tkn_{s}_ikki_warden_helm",
            "torso": f"tkn_{s}_ikki_warden_do",
            "gloves": f"tkn_{s}_ikki_warden_gauntlets",
            "legs": f"tkn_{s}_ikki_warden_kilt",
            "feet": f"tkn_{s}_ikki_warden_greaves",
            "back": f"tkn_{s}_ikki_warden_cape",
            **kur_pheno,
            "hold": {"R": "kur_ikki_katana", "L": "kur_ikki_curved_shield"},
        },
        "kur_ikki_reflex_archer": {
            "head": f"tkn_{s}_ikki_archer_hat",
            "torso": f"tkn_{s}_ikki_archer_dogi",
            "gloves": f"tkn_{s}_ikki_yugake_gloves",
            "legs": f"tkn_{s}_ikki_archer_breeches",
            "feet": f"tkn_{s}_ikki_archer_boots",
            "back": f"tkn_{s}_ikki_quiver_pack",
            **kur_pheno,
            "hold": {"L": "kur_ikki_bow"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    base = copy.deepcopy(next(p for p in peoples_raw["peoples"] if p["id"] == CULTURE_ID))
    base["note"] = (
        str(base.get("note", ""))
        + " Kuruneva ethnicity (pure strain on Ikki League tiers): golden-brown skin, warm brown hair, and a wide range of eye colors (brown, amber, honey-gold, hazel, jade-green, slate-blue, storm-grey)."
    )
    base["skin"] = ["#d1a36f", "#be8e59", "#aa7946", "#946437"]
    base["hair"] = ["#241811", "#362419", "#4b3221", "#63422b", "#7a5336"]
    base["eyes"] = list(KUR_WIDE_EYES)

    new_sum = sum(w for _, w in NEW_TKN_SHARES)  # 0.300
    keep_scale = 1.0 - new_sum                   # 0.700

    pos_existing: List[List[Any]] = []
    zero_existing: List[List[Any]] = []
    for tid, w in base["tiers"]:
        if float(w) > 0.0:
            pos_existing.append([tid, round(float(w) * keep_scale, 6)])
        else:
            zero_existing.append([tid, 0.0])

    merged_pos = pos_existing + [[tid, round(float(w), 6)] for tid, w in NEW_TKN_SHARES]
    drift = round(1.0 - sum(float(w) for _, w in merged_pos), 6)
    merged_pos[0][1] = round(float(merged_pos[0][1]) + drift, 6)

    # All 0.0-share pc_*/hero_* entries (`pc_kanopi_reiver`, `hero_stormbird_warleader`) strictly LAST!
    final_tiers = merged_pos + zero_existing
    base["tiers"] = final_tiers
    base["tier_shares"] = {tid: w for tid, w in final_tiers}
    base["tier_labels"].update(NEW_TKN_LABELS)
    base["outfits"]["male"].update(_new_tkn_outfits("m"))
    base["outfits"]["female"].update(_new_tkn_outfits("f"))
    return base


def main() -> None:
    t0 = time.perf_counter()
    with tkn_motif_scope():
        print("[timpar_kuran_native] Compiling 36 mpfb_male garments (6 new Ikki tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_timpar_kuran_for_sex("m")

        print("[timpar_kuran_native] Compiling 36 mpfb_female garments (6 new Ikki tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_timpar_kuran_for_sex("f")

    people_entry = _build_people_entry()
    pos_sum = round(sum(float(w) for _, w in people_entry["tiers"] if float(w) > 0.0), 6)
    assert len(people_entry["tiers"]) == 18, f"Expected 18 tiers, got {len(people_entry['tiers'])}"
    assert abs(pos_sum - 1.0) < 1e-6, f"Positive shares sum to {pos_sum} != 1.0"
    assert [t[0] for t in people_entry["tiers"][-2:]] == ["pc_kanopi_reiver", "hero_stormbird_warleader"], "0.0-share PC/hero must sit strictly last!"
    assert all(float(t[1]) == 0.0 for t in people_entry["tiers"][-2:])
    assert len(male_items) == 36 and len(female_items) == 36, f"Expected 36M+36F, got {len(male_items)}M+{len(female_items)}F"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="timpar_kuran",
    )


if __name__ == "__main__":
    main()
