#!/usr/bin/env python3
"""Godot-Native Chichani (*Vothic Kingdom*) Arms-Matched Wardrobe Builder (`chichani_native.py`).

Preserves 100% of `chichani`'s existing 16 tiers from `godot/data/characters/peoples.json` and authors
6 bespoke, color-and-material-matched Godot-native v2 1K PBR + `UV2` beveled M+F martial tiers
(`16 -> 22` M+F tiers; `6 x 6 x 2 = 72` new garments, prefix `chn_{m,f}_*`) equipping all 11 previously
unequipped Chichani / Voth / Tzintzun cultural weapons & shields:

  1. `voth_jaguar_claw_cuauhocelotl` — `R: msh_voth_jaguar_claw_axe`, `L: msh_voth_jaguar_fang_shield`
  2. `voth_mothwing_aegis_guard`     — `R: tz_spear`, `L: msh_voth_mothwing_aegis`
  3. `voth_sunstep_tower_phalanx`    — `R: tz_sword`, `L: msh_voth_sunstep_tower_shield`
  4. `voth_porte_elegant_sipahi`     — `R: tz_scimitar`, `L: msh_voth_elegant_buckler`
  5. `voth_porte_rect_janissary`     — `R: tz_axe`, `L: msh_voth_elegant_rectangular_shield`
  6. `voth_porte_composite_archer`   — `L: msh_voth_elegant_composite_bow`

Writes isolated manifest `godot/tools/godot_native_garments/out/chichani_manifest.json` (`0` files touched
in `core/charactermodels/`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/chichani_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
from decimal import Decimal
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

import compiler as _compiler  # noqa: E402
from compiler import (  # noqa: E402
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape, pauldron  # noqa: E402
from garments.types.armor import hinged_tassets  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crest, horn  # noqa: E402
from garments.types.accoutrements import blob, tube as _acc_tube, rosette  # noqa: E402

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
# 1. CHICHANI / VOTHIC PALETTE & ON-DISK PATTERN BINDINGS (`core/materials/patterns/voth/*`)
# ===========================================================================================================
CHN_PALETTE_HEX = {
    "chn_imperial_purple": "#4d1968",   # Saturated Vothic Blïtrit imperial purple
    "chn_deep_plum":       "#38173d",   # Porte scabbard & composite-bow plum-lacquer
    "chn_lavender_silk":   "#78536e",   # Kemankeş lavender-plum shot silk
    "chn_ash_white":       "#eae3d7",   # Vothic ash-white diamond blazon & ichcahuipilli ecru
    "chn_ichca_ecru":      "#cfc2a8",   # Brine-hardened quilted cotton
    "chn_solar_gold":      "#edb948",   # Gleaming Tzintzun / Elegant solar gold (#efbe5f / #f3bb4c)
    "chn_ash_gold":        "#b58842",   # Burnished ash-gold & antique filigree (#b08850)
    "chn_sunstep_bronze":  "#8c692e",   # Sunstep tower-shield forged temple bronze (#a1772b / #605231)
    "chn_obsidian":        "#202125",   # Flaked volcanic obsidian (#222326)
    "chn_char_wood":       "#2b1b0c",   # Jaguar-axe charred zapote hardwood (#291804)
    "chn_jaguar_ochre":    "#c98b2e",   # Spotted tawny jaguar pelt gold (#d6922e / #b07c2c)
    "chn_jaguar_umber":    "#593916",   # Jaguar rosette & dark hide trim (#5e3604)
    "chn_moth_amber":      "#a67526",   # Iridescent mothwing carapace amber-gold (#af812c)
    "chn_moth_plum":       "#472526",   # Mothwing dark carapace margin (#452622)
    "chn_porphyry_red":    "#821922",   # Janissary & Temple porphyry-crimson (#77150e)
    "chn_jade_inlay":      "#256b4d",   # Carved greenstone / Ordinator emerald inlay
}

CHN_PATTERNS = {
    "chn_damask_purple":    "voth/damask-purple-gold",
    "chn_blitrit_brocade":  "voth/blitrit-diamond-brocade",
    "chn_filigree_purple":  "voth/filigree-purple",
    "chn_filigree_crimson": "voth/filigree-crimson",
    "chn_banner_solar":     "voth/banner-solar",
    "chn_banner_ordinator": "voth/banner-ordinator",
    "chn_banner_lavender":  "voth/banner-glyph-lavender",
    "chn_inlay_jade_gold":  "voth/inlay-jade-gold",
    "chn_inlay_ivory":      "voth/inlay",
    "chn_moth_chitin":      "voth/dunmer-chitin-bonemold",
    "chn_tapestry_tzin":    "voth/tapestry-tzintzun",
    "chn_emerald_frieze":   "voth/ordinator-emerald-frieze",
}
_CHN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size > 2048:
        return rp
    return None


def verify_chichani_patterns() -> None:
    for k, rel in CHN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Voth pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_chn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key == "chn_jaguar_rosette":
        # Procedural high-contrast Mesoamerican jaguar-pelt rosette motif over tawny ochre
        H, W = max(int(h), 1), max(int(w), 1)
        yy, xx = np.mgrid[0:H, 0:W]
        u = (xx + 0.5) / W
        v = (yy + 0.5) / H
        nx = max(3.0, round(5.0 * max(aspect, 0.45)))
        ny = max(2.0, round(4.0 / max(aspect, 0.45)))
        row = np.floor(v * ny).astype(int)
        gu = ((u * nx + 0.5 * (row % 2)) % 1.0 - 0.5) * 2.0
        gv = ((v * ny) % 1.0 - 0.5) * 2.0
        th = np.arctan2(gv, gu)
        rr = np.hypot(gu * (1.0 + 0.14 * np.cos(3.0 * th)), gv * (1.0 - 0.10 * np.sin(2.0 * th)))
        img = np.empty((H, W, 3), dtype=np.float64)
        img[:] = bg
        # Broken C-ring rosettes + inner warm spot + central dark fleck
        inner = rr < 0.54
        ring = (rr >= 0.44) & (rr <= 0.68) & (np.cos(th * 4.0 + row * 1.1) > -0.45)
        fleck = rr < 0.16
        img[inner] = 0.72 * np.asarray(bg) + 0.28 * np.asarray(fg)
        img[ring | fleck] = fg
        return np.clip(img, 0.0, 1.0)

    if key not in _CHN_MOTIF_CACHE:
        rel = CHN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _CHN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _CHN_MOTIF_CACHE[key]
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
def chichani_motif_scope():
    verify_chichani_patterns()
    register_palette(CHN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in CHN_PATTERNS or base == "chn_jaguar_rosette":
            return _sample_chn_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. LAYER-SAFE GEOMETRY & PBR TAGGING HELPERS (`garments-and-armor.md` §1-§3)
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


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14, n: int = 28) -> List[Part]:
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


def _proud_gorget(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.092, v_point: float = 0.022, clearance: float = 0.0098) -> Part:
    """Idle-safe `role='band'` pectoral gorget/yoke clamped medial to `|LeftArm.x| - 0.006` and smoothly bridging bust valley."""
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.102), rows=9, n=52, scallop=0.0, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_s, endpoint=False)
    front_v = np.power(np.clip(-np.cos(angs), 0.0, 1.0), 2.8)
    for r_i in range(1, R_s):
        sh.P[r_i, :, 2] -= float(v_point) * ((r_i / float(R_s - 1)) ** 1.15) * front_v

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


def _proud_pauldrons(gid: str, paint: Any, host_parts: Any, reach: float = 0.21, clearance: float = 0.0105) -> List[Part]:
    surf = _dense_surface_pts(host_parts)
    out = []
    for side in (L, R):
        pl = pauldron(f"{gid}_pld_{side[0]}", side, paint, reach=reach, ease=0.026, flare_end=1.04, span=1.50, rows=6, n=16)
        if surf is not None and len(surf) >= 16:
            tree = cKDTree(surf)
            R_p, C_p = pl.P.shape[:2]
            c_piv = J(side + "Arm").copy()
            for r_i in range(R_p):
                clr = float(clearance) + 0.0018 * math.sin(math.pi * r_i / max(R_p - 1, 1))
                for c_i in range(C_p):
                    p_cur = pl.P[r_i, c_i]
                    v_out = p_cur - c_piv
                    L_v = float(np.linalg.norm(v_out))
                    if L_v > 1e-6:
                        u_v = v_out / L_v
                        d_nn, i_nn = tree.query(p_cur, k=min(36, len(surf)))
                        nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                        if len(nb):
                            nb_v = nb - c_piv[None, :]
                            nb_L = np.linalg.norm(nb_v, axis=1)
                            ok = ((nb_v @ u_v) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                            if ok.any():
                                req_L = float((nb_v[ok] @ u_v).max()) + clr
                                if L_v < req_L:
                                    pl.P[r_i, c_i] = c_piv + u_v * req_L
        pl.no_conform = True
        pl.role = "pauldron"
        out.append(pl)
    return out


def _proud_baldric(name: str, paint: Any, host_parts: Any, width: float = 0.054, clearance: float = 0.0098) -> Part:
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
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(sh_z := s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.025:
                    dx, dy = px2 - float(c2[0]), sh_z - float(c2[1])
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


def _centerline_medallion(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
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
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.010)
    pt.role = "band"
    pt.no_conform = True
    return pt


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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0078) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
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


def _tucked_trousers(gid: str, paint: Any, ease: float = 0.013, ease_end: float = 0.0078, bag: float = 0.008) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _proud_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, ease_top: float = 0.0088, upturned_paint: Any = None) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0002)
    if upturned_paint is not None:
        for s_tag, s_full in (("L", "Left"), ("R", "Right")):
            foot_pt = next((p for p in bt if getattr(p, "name", "").endswith(f"_foot_{s_tag}")), None)
            if foot_pt is not None:
                v_ft = foot_pt.P.reshape(-1, 3)
                p_tip = v_ft[int(np.argmin(v_ft[:, 1]))].copy()
                curl_pts = [
                    np.array([p_tip[0], p_tip[1] + 0.018, 0.049]),
                    np.array([p_tip[0], p_tip[1] + 0.005, 0.056]),
                    np.array([p_tip[0], p_tip[1] + 0.003, 0.067]),
                    np.array([p_tip[0], p_tip[1] + 0.013, 0.072]),
                ]
                curl = tube(f"{gid}_toe_curl_{s_tag}", curl_pts, [0.010, 0.008, 0.006, 0.004], upturned_paint, n=8, rigid_joint=s_full + "ToeBase")
                curl.role = "cuff"
                curl.side = s_tag
                bt.append(curl)
    return bt


def _spherical_skull_bowl(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0180,
    crown_lift: float = 0.0185,
    bulge: float = 0.0,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed cranium bowl (`garments-and-armor.md` §3.2 — zero ogive spires)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0170)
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
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.12) / 0.76))) ** 0.90) * math.cos(max(0.0, phi))
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use + lat_swell
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190)
                pt = c_sph + u_sph * (rs_base + clr_s) + d * lat_swell
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _extrude_nape_guard_from_bowl(name: str, bowl: Part, paint: Any, drop: float = 0.068, flare: float = 0.022, span_cols: int = 17) -> Part:
    """Extrude rear lobster-tail / pelt / silk neck guard directly from `bowl.P[0]` (`garments-and-armor.md` §3.2)."""
    n_tot = bowl.P.shape[1]
    half = span_cols // 2
    cols = [(k % n_tot) for k in range(-half, half + 1)]
    rim = bowl.P[0, cols].copy()
    a, b, up, bk, left = head_frame()
    R_g = 6
    Q = np.zeros((R_g, len(cols), 3), dtype=np.float64)
    for ri in range(R_g):
        u = ri / float(R_g - 1)
        for cj, p0 in enumerate(rim):
            v_lat = p0 - a
            v_hor = v_lat - up * float(np.dot(v_lat, up))
            v_hor /= max(float(np.linalg.norm(v_hor)), 1e-6)
            Q[ri, cj] = p0 - up * (drop * u) + v_hor * (flare * (u ** 1.2))
    return Part(name, Q, False, ["body"] * R_g, paint, rigid_joint="Head")


def _brow_band(name: str, paint: Any, f0: float = 0.65, f1: float = 0.81, ease: float = 0.0205, flare: float = 0.005, rows: int = 5, n: int = 40) -> Part:
    a, b, _, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    ff0 = max(float(f0), float(f_eyes) + 0.10, 0.64)
    ff1 = max(float(f1), ff0 + 0.11)
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    w_front = np.array([0.5 - 0.5 * math.cos(an) for an in angs], dtype=np.float64)
    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u_top = 1.0 - i / float(max(rows - 1, 1))
        e_cur = ease + flare * u_top
        for j, d in enumerate(ds):
            wf = float(w_front[j])
            f_lo = 0.36 * (1.0 - wf) + ff0 * wf
            f_hi = 0.62 * (1.0 - wf) + ff1 * wf
            f_ij = f_lo + (f_hi - f_lo) * u_top
            c = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.30), 0.88)
            r_hit = first_hit(c_ray, d)
            r_b = float(r_hit) if (r_hit is not None and 0.045 < r_hit < 0.155) else 0.096
            Q[i, j] = c + d * (r_b + e_cur)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12 mm` inner, `+55 mm` outer) + flush `5x7` open lashing patch (`garments-and-armor.md` §2.3)."""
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
    y_mount = y_bare_p95 + 0.055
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


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _dorsal_cape(name: str, z_bot: float, paint: Any, host_torso_parts: Any) -> Part:
    """Pure cloth dorsal cape (`0` rigid sub-parts, `Gate 5B`/`5D` monotonic slope)."""
    is_long = float(z_bot) < core.CROTCH + 0.02
    zb = min(float(z_bot), core.CROTCH - 0.12) if is_long else float(z_bot)
    pt = cape(name, zb, paint, ease=0.024, flare=0.10 if is_long else 0.075, rows=24 if is_long else 18, n=36, stiff=0.88, back_push=0.0)
    coat_list = _flat([host_torso_parts])
    coat_part = coat_list[0] if coat_list else None
    coat_surf = _dense_surface_pts(coat_part)
    all_surf = _dense_surface_pts(coat_list)
    body_tree = cKDTree(core.CO)
    R_c, C_c = pt.P.shape[:2]
    zt = float(pt.P[0, :, 2].mean())
    z_arm = float(J("LeftArm")[2])

    for ri in range(min(4, R_c)):
        w_clasp = 1.0 - ri / 4.0
        x_cap = 0.090 * w_clasp + 0.146 * (1.0 - w_clasp)
        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            if abs(px) > x_cap:
                px = math.copysign(x_cap, px)
            if abs(px) >= 0.052:
                hd = first_hit(np.array([px, py, core.TOP + 0.12]), np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                if hd is not None:
                    z_trp = (core.TOP + 0.12 - float(hd)) + 0.018
                    pz = min(pz, w_clasp * z_trp + (1.0 - w_clasp) * pz)
            pt.P[ri, cj] = [px, py, pz]
            d_sk, idx_sk = body_tree.query(pt.P[ri, cj])
            target_max = 0.024 + 0.004 * ri
            if float(d_sk) > target_max:
                p_sk = core.CO[int(idx_sk)]
                v_sk = pt.P[ri, cj] - p_sk
                pt.P[ri, cj] = p_sk + v_sk * (target_max / max(float(d_sk), 1e-6))

    if not is_long:
        for ri in range(R_c):
            u_r = ri / float(max(R_c - 1, 1))
            x_lim_m = 0.092 + 0.064 * u_r
            pt.P[ri, :, 0] = np.clip(pt.P[ri, :, 0], -x_lim_m, x_lim_m)

    y_med_prev = None
    for ri in range(R_c):
        u = ri / float(R_c - 1)
        pz_row = float(pt.P[ri, :, 2].mean())
        u_crotch = min(1.0, max(0.0, (zt - pz_row) / max(0.10, zt - core.CROTCH)))
        if pz_row >= z_arm - 0.185:
            sweep_extra = 0.006 * u
            surf_use = all_surf if not is_long else coat_surf
            clr_min, clr_max = (0.008, 0.015) if ri <= 2 else (0.015, 0.022)
        else:
            u_low = min(1.0, max(0.0, (z_arm - 0.185 - pz_row) / max(0.12, (z_arm - 0.185) - core.CROTCH)))
            sweep_extra = 0.012 + (0.056 if is_long else 0.024) * (u_low ** 1.05)
            surf_use = all_surf
            clr_min, clr_max = 0.026 + 0.020 * u_low, 0.99

        z_m = (np.abs(surf_use[:, 2] - pz_row) <= 0.026) & (surf_use[:, 1] > 0.02) if (surf_use is not None and len(surf_use)) else None
        tv = surf_use[z_m] if (z_m is not None and z_m.any()) else None
        for cj in range(C_c):
            px, py, pz = float(pt.P[ri, cj, 0]), float(pt.P[ri, cj, 1]), float(pt.P[ri, cj, 2])
            y_req = py + sweep_extra
            if tv is not None:
                nx_m = np.abs(tv[:, 0] - px) <= 0.030
                if nx_m.any():
                    y_coat = float(np.percentile(tv[nx_m, 1], 92))
                    y_req = min(max(y_req, y_coat + clr_min), y_coat + clr_max)
            if is_long and ri >= 6 and u_crotch >= 0.84:
                c_cr = spine_at(core.CROTCH + 0.02)
                hy_cr = first_hit(np.array([px * 0.55, float(c_cr[1]), core.CROTCH + 0.02]), BACK_DIR, maxd=0.26, bvh=core.BVH_T)
                y_glute = float(c_cr[1]) + (float(hy_cr) if hy_cr is not None else 0.112)
                w_cr = min(1.0, (u_crotch - 0.84) / 0.16)
                y_req = max(y_req, (1.0 - w_cr) * y_req + w_cr * (y_glute + 0.084))
            pt.P[ri, cj, 1] = y_req

        if ri == 0:
            for cj in range(C_c):
                d_sk0, idx_sk0 = body_tree.query(pt.P[0, cj])
                if float(d_sk0) > 0.028:
                    p_sk0 = core.CO[int(idx_sk0)]
                    v_sk0 = pt.P[0, cj] - p_sk0
                    pt.P[0, cj] = p_sk0 + v_sk0 * (0.028 / max(float(d_sk0), 1e-6))
        elif ri >= 2:
            row_cp = pt.P[ri].copy()
            pt.P[ri, 1:-1, 1] = 0.50 * row_cp[1:-1, 1] + 0.25 * (row_cp[:-2, 1] + row_cp[2:, 1])
            if tv is not None:
                for cj in range(C_c):
                    nx_c = np.abs(tv[:, 0] - float(pt.P[ri, cj, 0])) <= 0.028
                    if nx_c.any():
                        pt.P[ri, cj, 1] = max(float(pt.P[ri, cj, 1]), float(np.percentile(tv[nx_c, 1], 92)) + clr_min)

        y_med = float(np.median(pt.P[ri, C_c // 2 - 3:C_c // 2 + 4, 1]))
        if y_med_prev is not None and (is_long and ri >= 2 or pz_row < z_arm - 0.185):
            dz_row = max(0.01, float(pt.P[ri - 1, :, 2].mean() - pz_row))
            min_dy = (-0.11 if pz_row >= z_arm - 0.185 else 0.05) * dz_row
            max_dy = 0.38 * dz_row
            if y_med < y_med_prev + min_dy:
                pt.P[ri, :, 1] += (y_med_prev + min_dy) - y_med
                y_med = y_med_prev + min_dy
            elif y_med > y_med_prev + max_dy:
                pt.P[ri, :, 1] -= y_med - (y_med_prev + max_dy)
                y_med = y_med_prev + max_dy
        y_med_prev = y_med

    if is_long:
        z_spine_anchor = float(J("Spine")[2])
        r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_spine_anchor)))
        r_spine = min(max(r_spine, 4), R_c - 3)
        pt.cloth = {"start": r_spine, "stiff": 0.88, "layer": 2}
    else:
        pt.cloth = {"start": 5, "stiff": 0.88, "layer": 2}
    pt.role = "drape"
    pt.no_conform = True
    return pt


def _chn_compile(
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
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pnt = getattr(pt, "paint", None) or {}
        if pnt.get("bands") and "pbr_bands" not in pbr_d:
            _, len_m = pt.lengths()
            len_m = max(float(len_m), 1e-4)
            p_bands = []
            for b_tup in pnt.get("bands", []):
                if len(b_tup) >= 5 and isinstance(b_tup[0], str):
                    where_b, f0_b, f1_b, _, fg_c = b_tup[:5]
                    fg_arr = np.asarray(fg_c, dtype=np.float32)
                    if fg_arr[0] > 0.32 and fg_arr[1] > 0.18 and fg_arr[0] > fg_arr[2] * 1.6:
                        if where_b == "bottom":
                            z0_b, z1_b = max(0.0, len_m - float(f1_b)), max(0.0, len_m - float(f0_b))
                        else:
                            z0_b, z1_b = float(f0_b), float(f1_b)
                        if z1_b > z0_b:
                            p_bands.append((z0_b, z1_b, 0.92, 0.25))
            if p_bands:
                pbr_d["pbr_bands"] = p_bands
        pt.pbr = pbr_d
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="chichani",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    return ent


# ===========================================================================================================
# 3. SIX CHICHANI ARMS-MATCHED MARTIAL TIERS (`chn_{m,f}_*`, `6 x 6 x 2 = 72` PIECES)
# ===========================================================================================================
def _tier_1_jaguar_cuauhocelotl(s: str) -> List[Dict[str, Any]]:
    """1. `voth_jaguar_claw_cuauhocelotl` — `R: msh_voth_jaguar_claw_axe`, `L: msh_voth_jaguar_fang_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_obs = P("chn_obsidian", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_solar_gold"),
    ], fabric="stone.obsidian.pancake_flaked")
    p_gold = P("chn_solar_gold", 0.02, [
        B("bottom", 0.0, 0.010, "solid", "chn_jade_inlay"),
    ], fabric="metal.gold")
    p_pelt = P("chn_jaguar_ochre", 0.07, [
        B("bottom", 0.0, 0.024, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.14)], fabric="fur.short")

    # HEAD: Forged obsidian & solar-gold open-face jaguar casque + spotted pelt nape curtain + ear bosses
    gid_h = f"chn_{s}_jaguar_fang_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_obs, f_brow=0.65, ease=0.0185), pattern="voth/inlay-jade-gold", pat_albedo_mix=0.35)
    rim = _brow_band(gid_h + "_diadem", p_gold, f0=0.65, f1=0.79, ease=0.022)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_pelt_nape", bowl, p_pelt, drop=0.072, flare=0.026)
    a, b, up, bk, left = head_frame()
    ears = []
    for sx, stag in ((-1.0, "R"), (1.0, "L")):
        c_ear = a + (b - a) * 0.88 + left * (sx * 0.074) - bk * 0.010
        er = rosette(f"{gid_h}_ear_{stag}", c_ear, left * sx + up * 0.55, -bk, 0.028, p_gold, n=12, thick=0.012, rigid_joint="Head")
        ears.append(er)
    comb = crest(gid_h + "_comb", 0.028, p_gold, host_part=bowl)
    items.append(_chn_compile(gid_h, "Cuauhocelotl Obsidian & Gold Jaguar-Fang Casque", "head", [bowl, rim, nape, ears, comb], covers_hair=True))

    # TORSO: Quilted ichcahuipilli & jaguar-pelt war-tunic + obsidian-gold solar gorget & pauldrons
    gid_t = f"chn_{s}_jaguar_cuauhocelotl_cuirass"
    trunk_p = P("chn_jaguar_ochre", 0.06, [
        B("bottom", 0.0, 0.048, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [
        PN(0.0, 0.28, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.15),
        PN(0.28, 0.72, "chn_inlay_jade_gold", "chn_solar_gold", "chn_obsidian", 0.16, down=0.56),
        PN(0.72, 1.0, "chn_jaguar_rosette", "chn_char_wood", "chn_jaguar_ochre", 0.15),
    ], fabric="cloth.quilted.diamond")
    trunk = _tag_pbr(
        torso_tube(gid_t + "_trunk", TOP - 0.004, WAIST - 0.058, 0.022, trunk_p, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/inlay-jade-gold", pat_albedo_mix=0.30,
    )
    slvs = _tapered_sleeves(gid_t, p_pelt)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.028)
    gorget = _proud_gorget(gid_t + "_gorget", 0.114, p_gold, [trunk], drop=0.092, v_point=0.024)
    plds = _proud_pauldrons(gid_t, p_obs, [trunk, gorget])
    belt_p = P("chn_imperial_purple", 0.05, [
        B("top", 0.0, 0.008, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.008, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.06)], fabric="cloth.brocade.damask")
    belt = _tag_pbr(_proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.032, belt_p, [trunk]), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.52)
    med = _centerline_medallion(gid_t + "_sun_disc", CHEST + 0.015, 0.034, p_gold, [trunk, gorget])
    items.append(_chn_compile(gid_t, "Cuauhocelotl Jaguar-Pelt & Obsidian-Gold War-Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, med]))

    # GLOVES: Articulated full gloves + gilded bronze & obsidian-splint claw vambraces
    gid_g = f"chn_{s}_jaguar_claw_vambraces"
    cuff_p = P("chn_sunstep_bronze", 0.03, [
        B("top", 0.0, 0.014, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_obsidian"),
    ], fabric="metal.bronze")
    hand_p = P("chn_char_wood", 0.05, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Cuauhocelotl Gilded Bronze & Obsidian Vambraces", "gloves", _sealed_gloves(gid_g, cuff_p, hand_p)))

    # LEGS: Blïtrit purple chalwar + jaguar-pelt & gilded-bronze hinged tassets
    gid_l = f"chn_{s}_jaguar_pelt_tassets"
    trw_p = P("chn_imperial_purple", 0.05, [
        B("bottom", 0.0, 0.042, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], fabric="cloth.quilted.diamond")
    trw = _tag_pbr(_tucked_trousers(gid_l, trw_p, bag=0.012), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.45)
    tas = hinged_tassets(gid_l, p_obs, trim_paint=p_gold, lames=3, ease=0.025)
    items.append(_chn_compile(gid_l, "Blïtrit Chalwar & Obsidian-Gold Jaguar Tassets", "legs", [trw, tas], legged=True))

    # FEET: Gilded-bronze & jaguar-hide war-boots
    gid_f = f"chn_{s}_jaguar_obsidian_greaves"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli")
    shaft_p = P("chn_jaguar_umber", 0.05, [B("top", 0.0, 0.024, "solid", "chn_solar_gold")], fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Cuauhocelotl Jaguar-Hide & Gold Greave-Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_pelt)))

    # BACK: Two-surface dorsal pad + gilded solar-jaguar back-standard & obsidian dart quiver
    gid_b = f"chn_{s}_jaguar_sun_banner_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_pelt, host_torso=[trunk])
    case_pt, pc = _dorsal_box(gid_b + "_quiver_box", pm, -0.02, 0.0, 0.14, 0.21, 0.056, p_obs)
    sun_med = rosette(gid_b + "_sun_halo", pc + np.array([0.0, 0.032, 0.09]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.072, p_gold, n=18, thick=0.014, rigid_joint="Spine2")
    mast = tube(gid_b + "_mast", [pc + np.array([0.0, 0.018, -0.09]), pc + np.array([0.0, 0.026, 0.17])], [0.010, 0.008], p_gold, n=8, rigid_joint="Spine2")
    items.append(_chn_compile(gid_b, "Cuauhocelotl Gilded Solar-Jaguar Back-Standard", "back", _lock_dorsal([pad_pts, case_pt, sun_med, mast])))
    return items


def _tier_2_mothwing_aegis_guard(s: str) -> List[Dict[str, Any]]:
    """2. `voth_mothwing_aegis_guard` — `R: tz_spear`, `L: msh_voth_mothwing_aegis`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_chitin = P("chn_moth_amber", 0.04, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_moth_chitin", "chn_solar_gold", "chn_moth_plum", 0.14)], fabric="leather.chitin.carapace")
    p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.008, "solid", "chn_moth_plum")], fabric="metal.gold")
    p_damask = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.042, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [PN(0.0, 1.0, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.16)], fabric="cloth.brocade.damask")

    # HEAD: Iridescent mothwing carapace & gold royal casque + swept moth-antenna brow-plumes
    gid_h = f"chn_{s}_mothwing_crest_casque"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_chitin, f_brow=0.65, ease=0.0185), pattern="voth/dunmer-chitin-bonemold", pat_albedo_mix=0.45)
    rim = _brow_band(gid_h + "_brow", p_gold, f0=0.65, f1=0.78, ease=0.022)
    nape = _tag_pbr(_extrude_nape_guard_from_bowl(gid_h + "_silk_nape", bowl, p_damask, drop=0.070, flare=0.024), pattern="voth/damask-purple-gold", pat_albedo_mix=0.55)
    a, b, up, bk, left = head_frame()
    antennae = []
    for sx, stag in ((-1.0, "R"), (1.0, "L")):
        p0 = a + (b - a) * 0.76 - bk * 0.105 + left * (sx * 0.026)
        p1 = p0 + up * 0.055 + left * (sx * 0.042) + bk * 0.032
        p2 = p1 + up * 0.032 + left * (sx * 0.028) + bk * 0.045
        antennae.append(tube(f"{gid_h}_ant_{stag}", [p0, p1, p2], [0.009, 0.006, 0.003], p_gold, n=8, rigid_joint="Head"))
    items.append(_chn_compile(gid_h, "Tzintzun Mothwing-Carapace & Gold Royal Casque", "head", [bowl, rim, nape, antennae], covers_hair=True))

    # TORSO: Imperial purple-and-gold damask kaftan + iridescent mothwing carapace pectoral yoke & pauldrons
    gid_t = f"chn_{s}_mothwing_aegis_corselet"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_trunk", TOP - 0.004, WAIST - 0.058, 0.021, p_damask, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/damask-purple-gold", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_damask), pattern="voth/damask-purple-gold", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _tag_pbr(_proud_gorget(gid_t + "_carapace_yoke", 0.116, p_chitin, [trunk], drop=0.096, v_point=0.026), pattern="voth/dunmer-chitin-bonemold", pat_albedo_mix=0.45)
    plds = _tag_pbr(_proud_pauldrons(gid_t, p_chitin, [trunk, gorget]), pattern="voth/dunmer-chitin-bonemold", pat_albedo_mix=0.42)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.032, p_gold, [trunk])
    eye_med = _centerline_medallion(gid_t + "_ocellus", CHEST + 0.018, 0.032, p_gold, [trunk, gorget])
    items.append(_chn_compile(gid_t, "Mothwing Carapace & Imperial Damask Aegis Corselet", "torso", [trunk, slvs, col, gorget, plds, belt, eye_med]))

    # GLOVES: Iridescent mothwing carapace & gold-rimmed bracers
    gid_g = f"chn_{s}_mothwing_gilt_vambraces"
    hand_p = P("chn_moth_plum", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Iridescent Mothwing & Gold Royal Vambraces", "gloves", _sealed_gloves(gid_g, p_chitin, hand_p)))

    # LEGS: Imperial purple damask breeches + mothwing carapace hinged tassets
    gid_l = f"chn_{s}_mothwing_damask_breeches"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_damask, bag=0.014), pattern="voth/damask-purple-gold", pat_albedo_mix=0.55)
    tas = hinged_tassets(gid_l, p_chitin, trim_paint=p_gold, lames=3, ease=0.025)
    items.append(_chn_compile(gid_l, "Imperial Purple Damask Breeches & Mothwing Tassets", "legs", [trw, tas], legged=True))

    # FEET: Plum leather & gilded carapace greave-boots
    gid_f = f"chn_{s}_mothwing_gilt_boots"
    sole_p = P("chn_moth_plum", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Mothwing Carapace & Gold Royal Spear-Guard Boots", "feet", _proud_boots(gid_f, sole_p, p_chitin, cuff_paint=p_gold)))

    # BACK: Flowing imperial purple & gold-filigree mothwing dorsal mantle (pure cloth, Gate 5B/5D safe)
    gid_b = f"chn_{s}_mothwing_silken_mantle"
    cape_p = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.055, "chn_filigree_purple", "chn_solar_gold", "chn_moth_amber", 0.06),
    ], [PN(0.0, 1.0, "chn_damask_purple", "chn_solar_gold", "chn_imperial_purple", 0.22)], fabric="cloth.silk.shot")
    cp = _tag_pbr(_dorsal_cape(gid_b, core.CROTCH - 0.08, cape_p, [trunk, gorget, belt]), pattern="voth/filigree-purple", pat_albedo_mix=0.55)
    items.append(_chn_compile(gid_b, "Iridescent Mothwing & Blïtrit-Gold Royal Mantle", "back", [cp]))
    return items


def _tier_3_sunstep_tower_phalanx(s: str) -> List[Dict[str, Any]]:
    """3. `voth_sunstep_tower_phalanx` — `R: tz_sword`, `L: msh_voth_sunstep_tower_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_brz = P("chn_sunstep_bronze", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.014, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_banner_solar", "chn_solar_gold", "chn_sunstep_bronze", 0.14)], fabric="armor.lamellar.bronze")
    p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.008, "solid", "chn_obsidian")], fabric="metal.gold")
    p_crimson = P("chn_porphyry_red", 0.05, [
        B("bottom", 0.0, 0.040, "chn_banner_solar", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], fabric="cloth.quilted.diamond")

    # HEAD: Forged bronze-and-gold stepped-pyramid temple phalanx helm
    gid_h = f"chn_{s}_sunstep_phalanx_helm"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_brz, f_brow=0.645, ease=0.0185), pattern="voth/banner-solar", pat_albedo_mix=0.38)
    step_rim = _brow_band(gid_h + "_step_brow", p_gold, f0=0.645, f1=0.80, ease=0.0225)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_lamellar_nape", bowl, p_brz, drop=0.070, flare=0.024)
    comb = crest(gid_h + "_step_comb", 0.030, p_gold, host_part=bowl)
    items.append(_chn_compile(gid_h, "Sunstep Stepped-Bronze & Gold Phalanx Helm", "head", [bowl, step_rim, nape, comb], covers_hair=True))

    # TORSO: Single-wall forged bronze lamellar cuirass + solar gold gorget & pauldrons
    gid_t = f"chn_{s}_sunstep_lamellar_cuirass"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_cuirass", TOP - 0.004, WAIST - 0.058, 0.023, p_brz, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/banner-solar", pat_albedo_mix=0.42,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson), pattern="voth/filigree-crimson", pat_albedo_mix=0.40)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _proud_gorget(gid_t + "_gorget", 0.116, p_gold, [trunk], drop=0.094, v_point=0.024)
    plds = _proud_pauldrons(gid_t, p_brz, [trunk, gorget])
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.040, WAIST + 0.034, p_gold, [trunk])
    med = _centerline_medallion(gid_t + "_sunstep_boss", CHEST + 0.016, 0.035, p_gold, [trunk, gorget])
    items.append(_chn_compile(gid_t, "Sunstep Forged Bronze Lamellar Phalanx Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, med]))

    # GLOVES: Forged bronze phalanx gauntlets
    gid_g = f"chn_{s}_sunstep_bronze_gauntlets"
    hand_p = P("chn_obsidian", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Sunstep Forged Bronze Phalanx Gauntlets", "gloves", _sealed_gloves(gid_g, p_brz, hand_p, finger_paint=p_gold)))

    # LEGS: Porphyry-crimson & ash-white trews + forged bronze hinged tassets
    gid_l = f"chn_{s}_sunstep_stepped_greaves_trews"
    trw_p = P("chn_ichca_ecru", 0.05, [
        B("bottom", 0.0, 0.045, "chn_banner_solar", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], fabric="cloth.quilted")
    trw = _tucked_trousers(gid_l, trw_p, bag=0.008)
    tas = hinged_tassets(gid_l, p_brz, trim_paint=p_gold, lames=4, ease=0.025)
    items.append(_chn_compile(gid_l, "Sunstep Quilted Trews & Forged Bronze Tassets", "legs", [trw, tas], legged=True))

    # FEET: Forged bronze & dark basalt-leather phalanx sabatons
    gid_f = f"chn_{s}_sunstep_phalanx_sabatons"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Sunstep Bronze-Shod Temple Phalanx Sabatons", "feet", _proud_boots(gid_f, sole_p, p_brz, cuff_paint=p_gold)))

    # BACK: Stepped-sun shrine reliquary & spare javelin case on two-surface dorsal pad
    gid_b = f"chn_{s}_sunstep_solar_pylon_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_crimson, host_torso=[trunk])
    pylon_lo, pc = _dorsal_box(gid_b + "_pylon_lo", pm, -0.03, 0.0, 0.16, 0.14, 0.054, p_brz)
    pylon_hi, _ = _dorsal_box(gid_b + "_pylon_hi", pm, 0.07, 0.0, 0.11, 0.09, 0.048, p_gold)
    disc = rosette(gid_b + "_apex_sun", pc + np.array([0.0, 0.028, 0.16]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.055, p_gold, n=16, thick=0.012, rigid_joint="Spine2")
    items.append(_chn_compile(gid_b, "Sunstep Gilded Pyramid Reliquary Pack", "back", _lock_dorsal([pad_pts, pylon_lo, pylon_hi, disc])))
    return items


def _tier_4_porte_elegant_sipahi(s: str) -> List[Dict[str, Any]]:
    """4. `voth_porte_elegant_sipahi` — `R: tz_scimitar`, `L: msh_voth_elegant_buckler`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_velvet = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.045, "chn_filigree_purple", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [PN(0.0, 1.0, "chn_filigree_purple", "chn_solar_gold", "chn_imperial_purple", 0.18)], fabric="cloth.velvet.cut")
    p_gold = P("chn_solar_gold", 0.02, [B("bottom", 0.0, 0.008, "solid", "chn_deep_plum")], fabric="metal.gold")
    p_ashgold = P("chn_ash_gold", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_solar_gold"),
    ], fabric="metal.brass")

    # HEAD: Fluted gilded-steel & Blïtrit-velvet Ottoman chichak cavalry lobster-tail helmet
    gid_h = f"chn_{s}_porte_sipahi_chichak"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_bowl", p_gold, f_brow=0.65, ease=0.0180), relief="watered_fluted")
    turban_coil = _tag_pbr(_brow_band(gid_h + "_velvet_coil", p_velvet, f0=0.65, f1=0.82, ease=0.024, flare=0.006), pattern="voth/filigree-purple", pat_albedo_mix=0.55)
    lobster = _extrude_nape_guard_from_bowl(gid_h + "_lobster_tail", bowl, p_ashgold, drop=0.074, flare=0.025)
    finial = crest(gid_h + "_finial", 0.024, p_gold, a0=-0.6, a1=0.8, host_part=bowl)
    items.append(_chn_compile(gid_h, "Sublime Porte Gilded Chichak & Blïtrit Velvet Coil", "head", [bowl, turban_coil, lobster, finial], covers_hair=True))

    # TORSO: Imperial purple cut-velvet & gold-filigree entari kaftan + krug mirror-gorget & scimitar baldric
    gid_t = f"chn_{s}_porte_sipahi_kaftan_mail"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_kaftan", TOP - 0.004, WAIST - 0.058, 0.021, p_velvet, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/filigree-purple", pat_albedo_mix=0.58,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_velvet), pattern="voth/filigree-purple", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _proud_gorget(gid_t + "_gorget", 0.110, p_ashgold, [trunk], drop=0.088, v_point=0.022)
    baldric = _proud_baldric(gid_t + "_baldric", p_gold, [trunk, gorget], width=0.050, clearance=0.0108)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.038, WAIST + 0.032, p_gold, [trunk, baldric], clearance=0.0106)
    krug = _centerline_medallion(gid_t + "_krug_mirror", CHEST + 0.014, 0.036, p_gold, [trunk, gorget, baldric])
    items.append(_chn_compile(gid_t, "Sublime Porte Blïtrit Velvet Kaftan & Krug Mirror-Gorget", "torso", [trunk, slvs, col, gorget, baldric, belt, krug]))

    # GLOVES: Gold-damascened bazuband duelist arm-guards
    gid_g = f"chn_{s}_porte_sipahi_bazuband"
    hand_p = P("chn_deep_plum", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_g, "Sublime Porte Gold-Damascened Bazuband Gauntlets", "gloves", _sealed_gloves(gid_g, p_gold, hand_p)))

    # LEGS: Full-cut Blïtrit brocade cavalry shalwar
    gid_l = f"chn_{s}_porte_sipahi_shalwar"
    shw_p = P("chn_imperial_purple", 0.04, [
        B("bottom", 0.0, 0.046, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.05),
    ], [PN(0.0, 1.0, "chn_blitrit_brocade", "chn_solar_gold", "chn_imperial_purple", 0.14)], fabric="cloth.brocade.damask")
    trw = _tag_pbr(_tucked_trousers(gid_l, shw_p, ease=0.016, bag=0.018), pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.52)
    items.append(_chn_compile(gid_l, "Sublime Porte Blïtrit-and-Gold Cavalry Shalwar", "legs", trw, legged=True))

    # FEET: Saffron-gilt & plum morocco-leather Ottoman riding boots with upturned toe-scrolls
    gid_f = f"chn_{s}_porte_sipahi_riding_boots"
    sole_p = P("chn_deep_plum", 0.04, fabric="leather.polished")
    shaft_p = P("chn_deep_plum", 0.04, [B("top", 0.0, 0.026, "solid", "chn_solar_gold")], fabric="leather.polished")
    items.append(_chn_compile(gid_f, "Sublime Porte Gilt-Scroll Morocco Riding Boots", "feet", _proud_boots(gid_f, sole_p, shaft_p, cuff_paint=p_gold, upturned_paint=p_gold)))

    # BACK: Imperial purple velvet & gold-filigree Sipahi shoulder-cape
    gid_b = f"chn_{s}_porte_sipahi_velvet_cape"
    cp = _tag_pbr(_dorsal_cape(gid_b, core.WAIST - 0.12, p_velvet, [trunk, gorget, baldric, belt]), pattern="voth/filigree-purple", pat_albedo_mix=0.58)
    items.append(_chn_compile(gid_b, "Sublime Porte Blïtrit Velvet & Gold-Filigree Cape", "back", [cp]))
    return items


def _tier_5_porte_rect_janissary(s: str) -> List[Dict[str, Any]]:
    """5. `voth_porte_rect_janissary` — `R: tz_axe`, `L: msh_voth_elegant_rectangular_shield`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_crimson_broc = P("chn_porphyry_red", 0.04, [
        B("bottom", 0.0, 0.046, "chn_filigree_crimson", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], [PN(0.0, 1.0, "chn_filigree_crimson", "chn_solar_gold", "chn_porphyry_red", 0.18)], fabric="cloth.brocade.damask")
    p_brass = P("chn_ash_gold", 0.03, [
        B("top", 0.0, 0.012, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_solar_gold"),
    ], fabric="metal.brass")
    p_gold = P("chn_solar_gold", 0.02, fabric="metal.gold")
    p_felt = P("chn_ash_white", 0.05, [
        B("bottom", 0.0, 0.024, "solid", "chn_porphyry_red"),
    ], fabric="cloth.felt.boiled")

    # HEAD: Janissary keçe börk felt crown with gilded kaşıklık spoon-socket brow-band & rear yatirtma flap
    gid_h = f"chn_{s}_rect_janissary_bork"
    bowl = _spherical_skull_bowl(gid_h + "_bork_cap", p_felt, f_brow=0.65, ease=0.0190, crown_lift=0.020)
    brow = _brow_band(gid_h + "_kasiklik_band", p_gold, f0=0.65, f1=0.80, ease=0.023)
    yatirtma = _extrude_nape_guard_from_bowl(gid_h + "_yatirtma_flap", bowl, p_felt, drop=0.082, flare=0.020, span_cols=13)
    a, b, up, bk, _ = head_frame()
    spoon = rosette(gid_h + "_kasiklik", a + (b - a) * 0.78 - bk * 0.118, -bk, np.array([1.0, 0.0, 0.0]), 0.022, p_gold, n=12, thick=0.010, rigid_joint="Head")
    items.append(_chn_compile(gid_h, "Palace Janissary Keçe Börk & Gilded Kaşıklık", "head", [bowl, brow, yatirtma, spoon], covers_hair=True))

    # TORSO: Porphyry-crimson & gold-filigree dolama war-coat + brass pectoral gorget & pauldrons + wide kuşak
    gid_t = f"chn_{s}_rect_janissary_dolama"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_dolama", TOP - 0.004, WAIST - 0.058, 0.022, p_crimson_broc, ease_bottom=0.019, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/filigree-crimson", pat_albedo_mix=0.56,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_crimson_broc), pattern="voth/filigree-crimson", pat_albedo_mix=0.50)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.030)
    gorget = _proud_gorget(gid_t + "_gorget", 0.115, p_brass, [trunk], drop=0.092, v_point=0.024)
    plds = _proud_pauldrons(gid_t, p_brass, [trunk, gorget])
    kusak_p = P("chn_imperial_purple", 0.05, [
        B("top", 0.0, 0.010, "solid", "chn_solar_gold"),
        B("bottom", 0.0, 0.010, "solid", "chn_solar_gold"),
    ], [PN(0.0, 1.0, "chn_emerald_frieze", "chn_solar_gold", "chn_imperial_purple", 0.08)], fabric="cloth.brocade.damask")
    belt = _tag_pbr(_proud_belt(gid_t + "_kusak", WAIST - 0.042, WAIST + 0.034, kusak_p, [trunk]), pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.45)
    buckle = _centerline_medallion(gid_t + "_buckle", WAIST - 0.004, 0.030, p_gold, [trunk, belt])
    items.append(_chn_compile(gid_t, "Palace Janissary Crimson-Filigree Dolama & Brass Cuirass", "torso", [trunk, slvs, col, gorget, plds, belt, buckle]))

    # GLOVES: Gilded-brass & crimson-leather heavy axe bracers
    gid_g = f"chn_{s}_rect_janissary_bracers"
    hand_p = P("chn_porphyry_red", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_g, "Palace Janissary Gilded-Brass Axe Bracers", "gloves", _sealed_gloves(gid_g, p_brass, hand_p)))

    # LEGS: Deep plum wool potur breeches + brass thigh tassets
    gid_l = f"chn_{s}_rect_janissary_potur"
    pot_p = P("chn_deep_plum", 0.05, [
        B("bottom", 0.0, 0.042, "chn_filigree_crimson", "chn_solar_gold", "chn_porphyry_red", 0.05),
    ], fabric="cloth.wool.fulled")
    trw = _tucked_trousers(gid_l, pot_p, ease=0.015, bag=0.016)
    tas = hinged_tassets(gid_l, p_brass, trim_paint=p_gold, lames=3, ease=0.025)
    items.append(_chn_compile(gid_l, "Palace Janissary Plum Potur & Gilded-Brass Tassets", "legs", [trw, tas], legged=True))

    # FEET: Crimson-and-gold armored Janissary march boots
    gid_f = f"chn_{s}_rect_janissary_yemeni_boots"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.cuir_bouilli")
    items.append(_chn_compile(gid_f, "Palace Janissary Crimson & Brass March Boots", "feet", _proud_boots(gid_f, sole_p, p_crimson_broc, cuff_paint=p_brass)))

    # BACK: Brass-bound palace engineering & axe-hone campaign pack
    gid_b = f"chn_{s}_rect_janissary_kit_pack"
    pad_pts, pm = _dorsal_pad(gid_b, p_crimson_broc, host_torso=[trunk])
    chest_box, pc = _dorsal_box(gid_b + "_chest", pm, -0.02, 0.0, 0.17, 0.18, 0.060, p_brass)
    bedroll = tube(gid_b + "_roll", [pc + np.array([-0.085, 0.010, 0.115]), pc + np.array([0.085, 0.010, 0.115])], 0.028, p_felt, n=12, rigid_joint="Spine2")
    seal = rosette(gid_b + "_seal", pc + np.array([0.0, 0.032, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.046, p_gold, n=14, thick=0.010, rigid_joint="Spine2")
    items.append(_chn_compile(gid_b, "Palace Janissary Brass-Bound Campaign Pack", "back", _lock_dorsal([pad_pts, chest_box, bedroll, seal])))
    return items


def _tier_6_porte_composite_archer(s: str) -> List[Dict[str, Any]]:
    """6. `voth_porte_composite_archer` — `L: msh_voth_elegant_composite_bow`."""
    TOP, CHEST, WAIST = core.TOP, core.CHEST, core.WAIST
    items: List[Dict[str, Any]] = []

    p_silk = P("chn_lavender_silk", 0.04, [
        B("bottom", 0.0, 0.044, "chn_banner_lavender", "chn_solar_gold", "chn_deep_plum", 0.05),
    ], [PN(0.0, 1.0, "chn_damask_purple", "chn_ash_gold", "chn_lavender_silk", 0.16)], fabric="cloth.silk.shot")
    p_plum_lth = P("chn_deep_plum", 0.04, [
        B("top", 0.0, 0.012, "solid", "chn_ash_gold"),
        B("bottom", 0.0, 0.012, "solid", "chn_ash_gold"),
    ], fabric="leather.cuir_bouilli")
    p_gold = P("chn_ash_gold", 0.02, [B("top", 0.0, 0.008, "solid", "chn_solar_gold")], fabric="metal.gold")

    # HEAD: Brimmedless Solak archer velvet-and-gold cap (cleanly open-brow for bow sightlines)
    gid_h = f"chn_{s}_kemankes_solak_cap"
    bowl = _tag_pbr(_spherical_skull_bowl(gid_h + "_cap", p_silk, f_brow=0.66, ease=0.0180, crown_lift=0.0175), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.52)
    diadem = _brow_band(gid_h + "_filigree_band", p_gold, f0=0.66, f1=0.79, ease=0.0215)
    nape = _extrude_nape_guard_from_bowl(gid_h + "_neck_silk", bowl, p_plum_lth, drop=0.058, flare=0.018, span_cols=15)
    items.append(_chn_compile(gid_h, "Imperial Kemankeş Solak Velvet-and-Gold Archer Cap", "head", [bowl, diadem, nape], covers_hair=True))

    # TORSO: Lavender-plum & ash-gold shot-silk archer tunic + smooth cuir-bouilli bowstring guard yoke & baldric
    gid_t = f"chn_{s}_kemankes_archer_kaftan"
    trunk = _tag_pbr(
        torso_tube(gid_t + "_tunic", TOP - 0.004, WAIST - 0.058, 0.020, p_silk, ease_bottom=0.018, n=48, rows=16, hull_from=CHEST + 0.02),
        pattern="voth/damask-purple-gold", pat_albedo_mix=0.50,
    )
    slvs = _tag_pbr(_tapered_sleeves(gid_t, p_silk), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(trunk, slvs)
    col = stand_collar(gid_t + "_col", p_gold, high=0.028)
    gorget = _proud_gorget(gid_t + "_string_guard", 0.110, p_plum_lth, [trunk], drop=0.090, v_point=0.020)
    baldric = _proud_baldric(gid_t + "_quiver_strap", p_gold, [trunk, gorget], width=0.048, clearance=0.0106)
    belt = _proud_belt(gid_t + "_belt", WAIST - 0.036, WAIST + 0.030, p_plum_lth, [trunk, baldric], clearance=0.0104)
    clasp = _centerline_medallion(gid_t + "_clasp", CHEST + 0.020, 0.028, p_gold, [trunk, gorget, baldric])
    items.append(_chn_compile(gid_t, "Imperial Kemankeş Shot-Silk Kaftan & Bowstring Guard", "torso", [trunk, slvs, col, gorget, baldric, belt, clasp]))

    # GLOVES: Zihgir gilded thumb-ring & polished plum-leather siper wrist-guards
    gid_g = f"chn_{s}_kemankes_zihgir_guards"
    items.append(_chn_compile(gid_g, "Imperial Kemankeş Zihgir & Plum-Leather Siper Bracers", "gloves", _sealed_gloves(gid_g, p_plum_lth, p_plum_lth, finger_paint=p_gold)))

    # LEGS: Lavender-plum & gold-trimmed archer chalwar
    gid_l = f"chn_{s}_kemankes_silk_chalwar"
    trw = _tag_pbr(_tucked_trousers(gid_l, p_silk, ease=0.014, bag=0.014), pattern="voth/banner-glyph-lavender", pat_albedo_mix=0.48)
    items.append(_chn_compile(gid_l, "Imperial Kemankeş Shot-Silk Archer Chalwar", "legs", trw, legged=True))

    # FEET: Supple gilded-trim plum leather archer boots
    gid_f = f"chn_{s}_kemankes_soft_boots"
    sole_p = P("chn_obsidian", 0.04, fabric="leather.polished")
    items.append(_chn_compile(gid_f, "Imperial Kemankeş Supple Plum-Leather Archer Boots", "feet", _proud_boots(gid_f, sole_p, p_plum_lth, cuff_paint=p_gold)))

    # BACK: Gilded plum-leather Ottoman tirkeş arrow-quiver + 4 feathered arrows & sadak bow-holster
    gid_b = f"chn_{s}_kemankes_tirkes_quiver"
    pad_pts, pm = _dorsal_pad(gid_b, p_plum_lth, host_torso=[trunk])
    sadak, pc = _dorsal_box(gid_b + "_sadak", pm, -0.03, -0.02, 0.13, 0.21, 0.048, p_plum_lth)
    q_bot = pm + np.array([-0.045, 0.028, -0.11])
    q_top = pm + np.array([0.065, 0.032, 0.12])
    quiver = tube(gid_b + "_tirkes", [q_bot, q_top], [0.030, 0.034], p_gold, n=12, rigid_joint="Spine2")
    arrows = [
        tube(
            f"{gid_b}_arrow_{ai}",
            [q_top + np.array([dx_a, 0.0, -0.02]), q_top + np.array([dx_a + 0.038, 0.005, 0.095])],
            [0.0045, 0.0055],
            P("chn_ash_white", 0.03, [B("top", 0.0, 0.024, "solid", "chn_porphyry_red")], fabric="plumage.feathers.raptor"),
            n=6,
            rigid_joint="Spine2",
        )
        for ai, dx_a in enumerate((-0.015, -0.005, 0.005, 0.015))
    ]
    items.append(_chn_compile(gid_b, "Imperial Kemankeş Gilded Tirkeş Quiver & Sadak", "back", _lock_dorsal([pad_pts, sadak, quiver, arrows])))
    return items


def build_chichani_for_sex(sex: str) -> List[Dict[str, Any]]:
    out: List[Dict[str, Any]] = []
    out.extend(_tier_1_jaguar_cuauhocelotl(sex))
    out.extend(_tier_2_mothwing_aegis_guard(sex))
    out.extend(_tier_3_sunstep_tower_phalanx(sex))
    out.extend(_tier_4_porte_elegant_sipahi(sex))
    out.extend(_tier_5_porte_rect_janissary(sex))
    out.extend(_tier_6_porte_composite_archer(sex))
    return out


# ===========================================================================================================
# 4. PRESERVE 100% OF EXISTING `peoples.json` TIERS + APPEND 6 NEW MARTIAL TIERS BEFORE `tzintzun_sovereign`
# ===========================================================================================================
NEW_CHICHANI_TIERS: List[Tuple[str, float, str, Dict[str, str], Dict[str, str]]] = [
    (
        "voth_jaguar_claw_cuauhocelotl",
        0.025000,
        "Vothic Cuauhocelotl Jaguar-Claw Shock Knight",
        {
            "head": "jaguar_fang_helm",
            "torso": "jaguar_cuauhocelotl_cuirass",
            "gloves": "jaguar_claw_vambraces",
            "legs": "jaguar_pelt_tassets",
            "feet": "jaguar_obsidian_greaves",
            "back": "jaguar_sun_banner_pack",
        },
        {"R": "msh_voth_jaguar_claw_axe", "L": "msh_voth_jaguar_fang_shield"},
    ),
    (
        "voth_mothwing_aegis_guard",
        0.025000,
        "Tzintzun Mothwing-Carapace Royal Spear-Guard",
        {
            "head": "mothwing_crest_casque",
            "torso": "mothwing_aegis_corselet",
            "gloves": "mothwing_gilt_vambraces",
            "legs": "mothwing_damask_breeches",
            "feet": "mothwing_gilt_boots",
            "back": "mothwing_silken_mantle",
        },
        {"R": "tz_spear", "L": "msh_voth_mothwing_aegis"},
    ),
    (
        "voth_sunstep_tower_phalanx",
        0.025000,
        "Sunstep Temple Bronze Lamellar Tower-Phalanx",
        {
            "head": "sunstep_phalanx_helm",
            "torso": "sunstep_lamellar_cuirass",
            "gloves": "sunstep_bronze_gauntlets",
            "legs": "sunstep_stepped_greaves_trews",
            "feet": "sunstep_phalanx_sabatons",
            "back": "sunstep_solar_pylon_pack",
        },
        {"R": "tz_sword", "L": "msh_voth_sunstep_tower_shield"},
    ),
    (
        "voth_porte_elegant_sipahi",
        0.025000,
        "Sublime Porte Blïtrit-and-Gold Sipahi Duelist",
        {
            "head": "porte_sipahi_chichak",
            "torso": "porte_sipahi_kaftan_mail",
            "gloves": "porte_sipahi_bazuband",
            "legs": "porte_sipahi_shalwar",
            "feet": "porte_sipahi_riding_boots",
            "back": "porte_sipahi_velvet_cape",
        },
        {"R": "tz_scimitar", "L": "msh_voth_elegant_buckler"},
    ),
    (
        "voth_porte_rect_janissary",
        0.025000,
        "Palace-Canton Heavy Axe & Rectangular-Pavise Janissary",
        {
            "head": "rect_janissary_bork",
            "torso": "rect_janissary_dolama",
            "gloves": "rect_janissary_bracers",
            "legs": "rect_janissary_potur",
            "feet": "rect_janissary_yemeni_boots",
            "back": "rect_janissary_kit_pack",
        },
        {"R": "tz_axe", "L": "msh_voth_elegant_rectangular_shield"},
    ),
    (
        "voth_porte_composite_archer",
        0.025000,
        "Imperial Kemankeş Solak Composite-Bow Guard",
        {
            "head": "kemankes_solak_cap",
            "torso": "kemankes_archer_kaftan",
            "gloves": "kemankes_zihgir_guards",
            "legs": "kemankes_silk_chalwar",
            "feet": "kemankes_soft_boots",
            "back": "kemankes_tirkes_quiver",
        },
        {"L": "msh_voth_elegant_composite_bow"},
    ),
]


def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_data if p["id"] == "chichani"))

    new_share_total = sum(Decimal(f"{w:.6f}") for _, w, _, _, _ in NEW_CHICHANI_TIERS)  # 0.150000
    remain_scale = Decimal("1.000000") - new_share_total                                  # 0.850000

    pos_tiers: List[List[Any]] = []
    zero_tiers: List[List[Any]] = []
    for tid, w in base_entry["tiers"]:
        if float(w) > 0.0:
            scaled = (Decimal(str(w)) * remain_scale).quantize(Decimal("0.000001"))
            pos_tiers.append([tid, float(scaled)])
        else:
            zero_tiers.append([tid, 0.0])

    for tid, w, lbl, slots_stem, hold_dict in NEW_CHICHANI_TIERS:
        pos_tiers.append([tid, round(float(w), 6)])
        base_entry.setdefault("tier_labels", {})[tid] = lbl
        for sex_key, s_ch in (("male", "m"), ("female", "f")):
            outf: Dict[str, Any] = {sl: f"chn_{s_ch}_{stem}" for sl, stem in slots_stem.items()}
            outf["hold"] = dict(hold_dict)
            outf["godot_native"] = True
            base_entry["outfits"][sex_key][tid] = outf

    # Enforce exact 1.000000 positive crowd share sum & 0.0-share heroes strictly LAST
    dec_sum = sum(Decimal(f"{w:.6f}") for _, w in pos_tiers)
    if dec_sum != Decimal("1.000000"):
        diff = Decimal("1.000000") - dec_sum
        pos_tiers[0][1] = float(Decimal(f"{pos_tiers[0][1]:.6f}") + diff)

    base_entry["tiers"] = pos_tiers + zero_tiers
    base_entry["godot_native"] = True
    return base_entry


def main() -> None:
    t0 = time.perf_counter()
    with chichani_motif_scope():
        print("[chichani_native] Compiling 36 mpfb_male Chichani martial garments (6 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_chichani_for_sex("m")

        print("[chichani_native] Compiling 36 mpfb_female Chichani martial garments (6 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_chichani_for_sex("f")

    people_entry = _build_people_entry()
    props_map = {
        p["id"]: p
        for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]
    }

    # Strict invariants verification
    assert len(male_items) == 36 and len(female_items) == 36, f"Expected 36M+36F, got {len(male_items)}M+{len(female_items)}F!"
    tiers = people_entry["tiers"]
    assert len(tiers) == 22, f"Expected 22 tiers (16 base + 6 new), got {len(tiers)}!"
    seen_zero = False
    pos_dec_sum = Decimal("0.000000")
    for tid, w in tiers:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive-share tier {tid} placed AFTER a 0.0-share tier!"
            pos_dec_sum += Decimal(f"{w:.6f}")
    assert pos_dec_sum == Decimal("1.000000"), f"Positive shares sum to {pos_dec_sum} != 1.000000!"
    assert tiers[-1] == ["tzintzun_sovereign", 0.0], f"tzintzun_sovereign must sit strictly LAST, got {tiers[-1]}!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, _, _, _, _ in NEW_CHICHANI_TIERS:
            outf = people_entry["outfits"][sex_key][tid]
            assert outf.get("godot_native") is True
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf[sl]
                assert gid in id_map and id_map[gid] == sl, f"Slot mismatch {sex_key}.{tid}.{sl}: {gid}"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in props_map, f"Unknown prop {pid} in {sex_key}.{tid}"
                assert props_map[pid]["hand"] == hk, f"Hand mismatch on {pid}: expected {props_map[pid]['hand']}, got {hk}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="chichani",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
