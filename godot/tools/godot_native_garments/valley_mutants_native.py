"""Godot-Native Valley Mutants (*Ruin Mutants, Ghouls & Anomaly Cults*) Expansion Builder (`valley_mutants_native.py`).

Expands `valley_mutants` from 8 -> 12 symmetric `mpfb_male` + `mpfb_female` tiers:
  - Preserves all 8 existing `peoples.json` tiers (`mut_*` merged from `kit.json` via `KCharNativeKits.merge_kit`)
  - Compiles 4 new bespoke Godot-native v2 1K PBR + `UV2` beveled M+F tiers (`4 x 6 x 2 = 48` garments, `vmn_{m,f}_*`),
    specifically matching & equipping the unequipped `msh_mutant_biogel_cleaver` plus Valley Mutant arms:
      9. `vat_cleaver_abomination`  — Ruptured Bio-Vat Osteoderm Cleaver Abomination (`R: msh_mutant_biogel_cleaver`)
     10. `rad_glass_stalker`        — Ancient's Valley Vitrified Rad-Glass & Isotope Stalker (`R: msh_mutant_biogel_spine_lobber`)
     11. `monolith_chorus_thrall`   — Singing Monolith Resonance-Chorus Thrall (`R: msh_mutant_rc6_starlight_censer_staff`)
     12. `flesh_spliced_juggernaut` — Flesh-Spliced Tread-Plate & Osteoderm Juggernaut (`R: msh_mutant_biogel_cleaver`)
  - Emits isolated manifest `godot/tools/godot_native_garments/out/valley_mutants_manifest.json` (`0` files in `core/charactermodels/`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/valley_mutants_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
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
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, leathery
from garments.types.torso import torso_tube, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, brim, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf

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
# 1. VALLEY MUTANTS PALETTE & ON-DISK PATTERN SHEETS
# ===========================================================================================================
VMN_PALETTE_HEX = {
    "vmn_biogel_lime":    "#7ec850",
    "vmn_biogel_bright":  "#58e86c",
    "vmn_biogel_sludge":  "#2d4e34",
    "vmn_graft_bone":     "#d8ddcf",
    "vmn_osteoderm_tan":  "#a8a68a",
    "vmn_vat_steel":      "#4c5458",
    "vmn_tread_dark":     "#282c30",
    "vmn_rad_glass":      "#5ea868",
    "vmn_rad_amber":      "#f26b1d",
    "vmn_lead_coat":      "#484c4a",
    "vmn_caution_yellow": "#cca028",
    "vmn_monolith_black": "#181a24",
    "vmn_chorus_indigo":  "#242c54",
    "vmn_cherenkov_blue": "#6bb8ff",
    "vmn_censer_gold":    "#ca9c3c",
    "vmn_splice_flesh":   "#784248",
    "vmn_rust_clamp":     "#7a442c",
    "vmn_ash_rag":        "#625b52",
}

VMN_PATTERNS = {
    "vmn_hex_grille":      "pylon/hex-grille",
    "vmn_caution_stencil": "pylon/caution-legion-stencil",
    "vmn_circuit_maze":    "eternian/circuit-maze",
    "vmn_mutant_scholar":  "easter/mutant-scholar",
    "vmn_nebula_rift":     "extraplanar/nebula-rift",
}
_VMN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_vmn_patterns() -> None:
    for k, rel in VMN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Valley Mutants pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_vmn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _VMN_MOTIF_CACHE:
        rel = VMN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _VMN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _VMN_MOTIF_CACHE[key]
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
def vmn_motif_scope():
    verify_vmn_patterns()
    register_palette(VMN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in VMN_PATTERNS:
            return _sample_vmn_motif(base, w, h, fg, bg, aspect=aspect)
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


def _tapered_sleeves(gid: str, paint: Any, ease: float = 0.015, ease_end: float = 0.0078, f_end: float = 0.80) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=14,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100), rows=9, n=52, scallop=scallop, ease=0.022)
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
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
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011)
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


def _tucked_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.006) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _welt_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, ease_top: float = 0.0090) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
    return bt


def _spherical_skull_dome(name: str, paint: Any, f_brow: float = 0.64, f_low: float = -0.09, ease: float = 0.0175, crown_lift: float = 0.0180, bulge: float = 0.0, rows: int = 16, n: int = 40) -> Part:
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


def _outside_in_faceplate(name: str, paint: Any, f_top: float, f_bot: float = -0.06, span_pi: float = 0.48, clearance: float = 0.0195, solid: bool = True) -> Part:
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 11, 23
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-span_pi * math.pi, span_pi * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.190) else 0.112
            keel = 0.0090 * (max(0.0, math.cos(az)) ** 3.8) * math.sin(math.pi * vf)
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + keel)
    if solid:
        orig_fab = paint.get("fabric") if isinstance(paint, dict) else None
        hc = a + up * (0.50 * h_span)
        pt = pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")
        if orig_fab:
            pt.paint["fabric"] = orig_fab
        return pt
    return Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head")


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), z_center: Optional[float] = None) -> Tuple[List[Part], np.ndarray]:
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


def _dorsal_box(name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: Any, sink: float = 0.0030) -> Tuple[Part, np.ndarray]:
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


def _mount_blob_on_pad(name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0030) -> Tuple[Part, np.ndarray]:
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


def _vmn_compile(gid: str, label: str, slot: str, parts: Sequence[Any], covers_hair: bool = False, covers_face: bool = False, legged: bool = False, open_torso: bool = False) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d.setdefault("disable_auto_band_metal", True)
        pt.pbr = pbr_d
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="valley_mutants",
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
# 3. SHARED VALLEY MUTANTS PAINTS (`armor.biogel.vat`, `armor.osteoderm.scute`, `armor.salvage.tread_plate`)
# ===========================================================================================================
def _p_biogel_vat() -> Any:
    return P("vmn_biogel_lime", 0.03, [
        B("top", 0.0, 0.015, "solid", "vmn_graft_bone"),
        B("bottom", 0.0, 0.018, "solid", "vmn_biogel_sludge"),
    ], [
        PN(0.0, 1.0, "vmn_mutant_scholar", "vmn_biogel_bright", "vmn_biogel_lime", 0.20),
    ], fabric="armor.biogel.vat")


def _p_osteoderm_graft() -> Any:
    return P("vmn_graft_bone", 0.05, [
        B("top", 0.0, 0.014, "solid", "vmn_biogel_lime"),
        B("bottom", 0.0, 0.020, "solid", "vmn_osteoderm_tan"),
    ], fabric="armor.osteoderm.scute")


def _p_salvage_tread() -> Any:
    return P("vmn_tread_dark", 0.04, [
        B("top", 0.0, 0.016, "solid", "vmn_rust_clamp"),
        B("bottom", 0.0, 0.020, "vmn_caution_stencil", "vmn_caution_yellow", "vmn_tread_dark"),
    ], [
        PN(0.0, 1.0, "vmn_caution_stencil", "vmn_caution_yellow", "vmn_tread_dark", 0.18),
    ], fabric="armor.salvage.tread_plate")


def _p_rad_glass() -> Any:
    return P("vmn_rad_glass", 0.02, [
        B("top", 0.0, 0.012, "solid", "vmn_rad_amber"),
        B("bottom", 0.0, 0.014, "solid", "vmn_lead_coat"),
    ], fabric="glass.moonglass.leaded")


def _p_monolith_hex() -> Any:
    return P("vmn_chorus_indigo", 0.04, [
        B("top", 0.0, 0.016, "solid", "vmn_censer_gold"),
        B("bottom", 0.0, 0.028, "vmn_hex_grille", "vmn_cherenkov_blue", "vmn_chorus_indigo"),
    ], [
        PN(0.0, 1.0, "vmn_hex_grille", "vmn_cherenkov_blue", "vmn_chorus_indigo", 0.22),
    ], fabric="armor.ancient.hex_weave")


# ===========================================================================================================
# 4. FOUR NEW V2 1K PBR VALLEY MUTANT TIERS
# ===========================================================================================================
def build_valley_mutants_expansion_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    p_biogel = _p_biogel_vat()
    p_osteo = _p_osteoderm_graft()
    p_tread = _p_salvage_tread()
    p_rglass = _p_rad_glass()
    p_mono = _p_monolith_hex()
    p_lead = P("vmn_lead_coat", 0.05, [
        B("bottom", 0.0, 0.026, "vmn_caution_stencil", "vmn_caution_yellow", "vmn_lead_coat"),
    ], [PN(0.0, 1.0, "vmn_caution_stencil", "vmn_caution_yellow", "vmn_lead_coat", 0.18)], fabric="cloth.lead.oiled")
    p_sludge_rag = P("vmn_biogel_sludge", 0.06, [B("bottom", 0.0, 0.022, "solid", "vmn_ash_rag")], fabric="cloth.fungal.mycelium")
    p_censer_gold = P("vmn_censer_gold", 0.03, [B("bottom", 0.0, 0.014, "solid", "vmn_monolith_black")], fabric="metal.gold")
    p_flesh = leathery(P("vmn_splice_flesh", 0.06, [B("bottom", 0.0, 0.018, "solid", "vmn_graft_bone")], fabric="leather.cuir_bouilli"))
    a, b, up, bk, left = head_frame()

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `vat_cleaver_abomination` — Specifically matched to `msh_mutant_biogel_cleaver`!
    # -------------------------------------------------------------------------------------------------------
    gid = f"vmn_{s}_cleaver_vat_crown"
    dome_v = _tag_pbr(_spherical_skull_dome(f"{gid}_graft_skull", p_osteo, f_brow=0.64, f_low=-0.09, ease=0.0180, crown_lift=0.0185), metallic=0.0, roughness=0.40)
    mask_v = _tag_pbr(_outside_in_faceplate(f"{gid}_intubation_jaw", p_tread, f_top=0.44, f_bot=-0.07, span_pi=0.46, clearance=0.0195, solid=True), metallic=0.84, roughness=0.42)
    blister_v = blob(f"{gid}_biogel_blister", dome_v.P[6, dome_v.P.shape[1] // 2] + np.array([0.0, -0.002, 0.004]), (0.065, 0.052, 0.042), p_biogel, n=12, rows=6, out=up, rigid_joint="Head")
    _tag_pbr(blister_v, emissive="#58e86c", emissive_energy=1.9, metallic=0.0, roughness=0.20)
    items.append(_vmn_compile(gid, "Calcified Osteoderm Vat-Crown & Glowing Biogel Intubation Mask", "head", [dome_v, mask_v, blister_v], covers_hair=True, covers_face=True))

    gid = f"vmn_{s}_cleaver_osteoderm_cuirass"
    cuir_v, ov_fn_v = pf.forged_cuirass(gid, p_osteo, trim_paint=p_biogel, style="musculata", ease=0.024, plackart=True, rivets=True)
    cuir_v.paint["fabric"] = "armor.osteoderm.scute"
    _tag_pbr(cuir_v, metallic=0.0, roughness=0.40)
    slv_v = _tag_pbr(_tapered_sleeves(gid, p_sludge_rag, ease=0.015, ease_end=0.0078))
    _pre_expand_trunk_for_sleeves(cuir_v, slv_v)
    ov_v = ov_fn_v(cuir_v)
    for op in _flat([ov_v]):
        op.paint["fabric"] = "armor.biogel.vat"
    _tag_pbr(ov_v, emissive="#58e86c", emissive_energy=1.6, metallic=0.0, roughness=0.22)
    gor_v = _tag_pbr(_proud_shawl(f"{gid}_bone_collar", 0.104, p_osteo, [cuir_v] + _flat([ov_v]), drop=0.082), metallic=0.0, roughness=0.40)
    belt_v = _tag_pbr(_proud_belt(f"{gid}_clamp_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_tread, [cuir_v] + _flat([ov_v])), metallic=0.84, roughness=0.40)
    core_v = _tag_pbr(_centerline_disc(f"{gid}_vat_valve", core.CHEST - 0.012, 0.034, p_biogel, [cuir_v, gor_v]), emissive="#58e86c", emissive_energy=2.0, metallic=0.0, roughness=0.20)
    paul_v = pf.forged_pauldrons(gid, p_osteo, trim_paint=p_tread, lames=3, haute_piece=True, ease=0.025)
    for pp in paul_v:
        if "cop" in pp.name or "lame0" in pp.name:
            pp.paint["fabric"] = "armor.osteoderm.scute"
            _tag_pbr(pp, metallic=0.0, roughness=0.40)
    items.append(_vmn_compile(gid, "Fused Osteoderm Rib-Carapace & Ruptured Biogel Feeder-Tubes", "torso", [cuir_v, slv_v, ov_v, gor_v, belt_v, core_v, paul_v]))

    gid = f"vmn_{s}_cleaver_bone_gauntlets"
    glv_v = _sealed_gloves(gid, p_osteo, p_biogel, finger_paint=p_osteo, f0=0.38, ease=0.0170)
    _tag_pbr([pt for pt in glv_v if "_palm_" in pt.name], emissive="#58e86c", emissive_energy=1.5, metallic=0.0, roughness=0.22)
    items.append(_vmn_compile(gid, "Hypertrophied Osteoderm & Biogel-Veined Cleaver Clamps", "gloves", glv_v))

    gid = f"vmn_{s}_cleaver_vat_tassets"
    kilt_v = pf.forged_pteruges_skirt(gid, p_sludge_rag, p_flesh, metal_trim_paint=p_tread, z_bot=core.KNEE + 0.055, n_straps=14, with_tassets=True, tasset_paint=p_osteo)
    for kp in kilt_v:
        if "tasset" in kp.name:
            kp.paint["fabric"] = "armor.osteoderm.scute"
            _tag_pbr(kp, metallic=0.0, roughness=0.40)
    items.append(_vmn_compile(gid, "Shredded Vat-Gown & Calcified Osteoderm Thigh Scutes", "legs", kilt_v, legged=True))

    gid = f"vmn_{s}_cleaver_shackle_greaves"
    bt_v = pf.forged_greaves_and_sabatons(gid, p_osteo, trim_paint=p_tread, boot_leather_paint=p_sludge_rag, poleyn=True, sabatons=False)
    for bp in bt_v:
        if "greave" in bp.name:
            bp.paint["fabric"] = "armor.osteoderm.scute"
            _tag_pbr(bp, metallic=0.0, roughness=0.40)
    items.append(_vmn_compile(gid, "Broken Stanchion-Shackle & Osteoderm Shin-Grafts", "feet", bt_v))

    gid = f"vmn_{s}_cleaver_amniotic_reservoir"
    pad_v, pm_v = _dorsal_pad(gid, p_osteo, size=(0.20, 0.042, 0.24))
    manifold_box, c_mf = _dorsal_box(f"{gid}_vat_manifold", pm_v, 0.0, 0.0, 0.19, 0.23, 0.065, p_tread, sink=0.003)
    tank_l, _ = _mount_blob_on_pad(f"{gid}_biogel_cyl_l", pm_v, 0.02, -0.058, (0.072, 0.085, 0.18), p_biogel, sink=-0.038)
    tank_r, _ = _mount_blob_on_pad(f"{gid}_biogel_cyl_r", pm_v, 0.02, 0.058, (0.072, 0.085, 0.18), p_biogel, sink=-0.038)
    _tag_pbr([tank_l, tank_r], emissive="#58e86c", emissive_energy=2.1, metallic=0.0, roughness=0.20)
    spine_spur = tube(f"{gid}_osteoderm_spur", [c_mf + np.array([0.0, 0.03, 0.06]), c_mf + np.array([0.0, 0.07, 0.20])], [0.022, 0.006], p_osteo, n=8, rigid_joint="Spine2")
    items.append(_vmn_compile(gid, "Ruptured Twin Amniotic Biogel Cylinders & Dorsal Bone-Spur", "back", _lock_dorsal([pad_v, manifold_box, tank_l, tank_r, spine_spur])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `rad_glass_stalker` — Ancient's Valley Vitrified Rad-Glass & Isotope Stalker
    # -------------------------------------------------------------------------------------------------------
    p_amber_glow = P("vmn_rad_amber", 0.02, fabric="glass.moonglass.leaded")

    gid = f"vmn_{s}_radglass_goggle_hood"
    dome_g = _tag_pbr(_spherical_skull_dome(f"{gid}_lead_hood", p_lead, f_brow=0.64, f_low=-0.10, ease=0.0180, crown_lift=0.0180, bulge=0.007), pattern="pylon/caution-legion-stencil")
    mask_g = _tag_pbr(_outside_in_faceplate(f"{gid}_fallout_mask", p_tread, f_top=0.50, f_bot=-0.06, span_pi=0.46, clearance=0.0195, solid=True), metallic=0.80, roughness=0.42)
    lens_l = rosette(f"{gid}_lens_l", mask_g.P[2, 8] - bk * 0.004, -bk, left, 0.020, p_amber_glow, n=12, thick=0.010, rigid_joint="Head")
    lens_r = rosette(f"{gid}_lens_r", mask_g.P[2, 14] - bk * 0.004, -bk, left, 0.020, p_amber_glow, n=12, thick=0.010, rigid_joint="Head")
    _tag_pbr([lens_l, lens_r], emissive="#f26b1d", emissive_energy=2.2, roughness=0.14)
    items.append(_vmn_compile(gid, "Peeling Lead-Foil Fallout Hood & Glowing Trinitite Goggle-Mask", "head", [dome_g, mask_g, lens_l, lens_r], covers_hair=True, covers_face=True))

    gid = f"vmn_{s}_radglass_hazard_coat"
    trunk_g = _tag_pbr(torso_tube(f"{gid}_coat", core.TOP - 0.004, core.WAIST - 0.056, 0.022, p_lead, n=52, rows=22), pattern="pylon/caution-legion-stencil")
    slv_g = _tag_pbr(_tapered_sleeves(gid, p_lead, ease=0.016, ease_end=0.0078), pattern="pylon/caution-legion-stencil")
    _pre_expand_trunk_for_sleeves(trunk_g, slv_g)
    shawl_g = _tag_pbr(_proud_shawl(f"{gid}_rad_mantle", 0.106, p_rglass, [trunk_g], drop=0.086), roughness=0.16)
    sash_g = _tag_pbr(_proud_crossed_sash(f"{gid}_bandolier", p_tread, [trunk_g, shawl_g], width=0.054), pattern="pylon/caution-legion-stencil")
    belt_g = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_tread, [trunk_g, sash_g]))
    iso_disc = _tag_pbr(_centerline_disc(f"{gid}_dosimeter", core.CHEST - 0.012, 0.030, p_amber_glow, [trunk_g, shawl_g]), emissive="#f26b1d", emissive_energy=2.1, roughness=0.14)
    items.append(_vmn_compile(gid, "Lead-Lined Caution-Stencil Stalker Coat & Vitrified Rad-Glass Mantle", "torso", [trunk_g, slv_g, shawl_g, sash_g, belt_g, iso_disc]))

    gid = f"vmn_{s}_radglass_shard_bracers"
    glv_g = _sealed_gloves(gid, p_rglass, p_lead, finger_paint=p_tread, f0=0.42, ease=0.0165)
    items.append(_vmn_compile(gid, "Vitrified Trinitite Shard-Cuff & Lead-Rubber Stalker Gloves", "gloves", glv_g))

    gid = f"vmn_{s}_radglass_scorched_trews"
    tr_g = _tag_pbr(_tucked_trousers(gid, p_lead, ease=0.013, ease_end=0.0078, bag=0.007), pattern="pylon/caution-legion-stencil")
    items.append(_vmn_compile(gid, "Rad-Scorched Lead-Canvas Fallout Trousers", "legs", tr_g, legged=True))

    gid = f"vmn_{s}_radglass_slag_boots"
    bt_g = _welt_boots(gid, p_tread, p_lead, cuff_paint=p_rglass, top=0.36, ease_top=0.0090)
    items.append(_vmn_compile(gid, "Fused Slag-Sole & Trinitite-Cuff Crater Boots", "feet", bt_g))

    gid = f"vmn_{s}_radglass_isotope_core"
    pad_g, pm_g = _dorsal_pad(gid, p_lead, size=(0.19, 0.042, 0.23))
    cask_box, c_ck = _dorsal_box(f"{gid}_lead_cask", pm_g, 0.0, 0.0, 0.18, 0.23, 0.080, p_tread, sink=0.003)
    shard_1 = tube(f"{gid}_shard_1", [c_ck + np.array([-0.04, 0.03, 0.06]), c_ck + np.array([-0.08, 0.06, 0.19])], [0.024, 0.005], p_rglass, n=6, rigid_joint="Spine2")
    shard_2 = tube(f"{gid}_shard_2", [c_ck + np.array([0.04, 0.03, 0.06]), c_ck + np.array([0.08, 0.06, 0.19])], [0.024, 0.005], p_rglass, n=6, rigid_joint="Spine2")
    core_leak, _ = _mount_blob_on_pad(f"{gid}_isotope_glow", pm_g, 0.0, 0.0, (0.08, 0.08, 0.10), p_amber_glow, sink=-0.048)
    _tag_pbr(core_leak, emissive="#f26b1d", emissive_energy=2.2, roughness=0.15)
    items.append(_vmn_compile(gid, "Cracked Lead Isotope Cask & Protruding Rad-Glass Shards", "back", _lock_dorsal([pad_g, cask_box, shard_1, shard_2, core_leak])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 11: `monolith_chorus_thrall` — Singing Monolith Resonance-Chorus Thrall (`msh_mutant_rc6_starlight_censer_staff`)
    # -------------------------------------------------------------------------------------------------------
    p_cherenkov = P("vmn_cherenkov_blue", 0.02, fabric="glass.moonglass.leaded")

    gid = f"vmn_{s}_chorus_tuning_halo"
    dome_m = _tag_pbr(_spherical_skull_dome(f"{gid}_cowl", p_mono, f_brow=0.64, f_low=-0.09, ease=0.0180, crown_lift=0.0185), pattern="pylon/hex-grille")
    visor_m = _tag_pbr(_outside_in_faceplate(f"{gid}_blind_visor", p_censer_gold, f_top=0.52, f_bot=0.14, span_pi=0.45, clearance=0.0195, solid=True), metallic=0.94, roughness=0.22)
    prong_l = _tag_pbr(tube(f"{gid}_prong_l", [a + (b - a) * 0.72 + left * 0.065, a + (b - a) * 0.98 + left * 0.085], 0.008, p_censer_gold, n=8, rigid_joint="Head"), metallic=0.94, roughness=0.22)
    prong_r = _tag_pbr(tube(f"{gid}_prong_r", [a + (b - a) * 0.72 - left * 0.065, a + (b - a) * 0.98 - left * 0.085], 0.008, p_censer_gold, n=8, rigid_joint="Head"), metallic=0.94, roughness=0.22)
    items.append(_vmn_compile(gid, "Blindfolded Gilt Tuning-Prong Crown & Hex-Weave Cowl", "head", [dome_m, visor_m, prong_l, prong_r], covers_hair=True, covers_face=True))

    gid = f"vmn_{s}_chorus_monolith_robe"
    trunk_m = _tag_pbr(torso_tube(f"{gid}_robe", core.TOP - 0.004, core.WAIST - 0.056, 0.022, p_mono, n=52, rows=22), pattern="pylon/hex-grille")
    slv_m = _tag_pbr(_tapered_sleeves(gid, p_mono, ease=0.016, ease_end=0.0078), pattern="eternian/circuit-maze")
    _pre_expand_trunk_for_sleeves(trunk_m, slv_m)
    stole_m = _tag_pbr(_proud_shawl(f"{gid}_gilt_collar", 0.108, p_censer_gold, [trunk_m], drop=0.088), metallic=0.94, roughness=0.22)
    sash_m = _tag_pbr(_proud_crossed_sash(f"{gid}_censer_baldric", p_censer_gold, [trunk_m, stole_m], width=0.052), metallic=0.92, roughness=0.24)
    belt_m = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_censer_gold, [trunk_m, sash_m]), metallic=0.92, roughness=0.24)
    orb_m = _tag_pbr(_centerline_disc(f"{gid}_cherenkov_lens", core.CHEST - 0.012, 0.032, p_cherenkov, [trunk_m, stole_m]), emissive="#6bb8ff", emissive_energy=2.2, roughness=0.14)
    items.append(_vmn_compile(gid, "Singing-Monolith Hex-Weave Vestment & Gilt Censer-Stole", "torso", [trunk_m, slv_m, stole_m, sash_m, belt_m, orb_m]))

    gid = f"vmn_{s}_chorus_filament_gloves"
    glv_m = _sealed_gloves(gid, p_censer_gold, p_mono, finger_paint=p_censer_gold, f0=0.42, ease=0.0160)
    items.append(_vmn_compile(gid, "Gilt Antenna-Filament & Hex-Weave Chorus Gloves", "gloves", glv_m))

    gid = f"vmn_{s}_chorus_harmonic_skirt"
    kilt_m = pf.forged_pteruges_skirt(gid, p_mono, p_sludge_rag, metal_trim_paint=p_censer_gold, z_bot=core.KNEE + 0.045, n_straps=16, with_tassets=False)
    _tag_pbr(kilt_m[1], pattern="eternian/circuit-maze")
    items.append(_vmn_compile(gid, "Circuit-Maze Pleated Harmonic Skirt & Indigo Leggings", "legs", kilt_m, legged=True))

    gid = f"vmn_{s}_chorus_ash_boots"
    bt_m = _welt_boots(gid, p_tread, p_mono, cuff_paint=p_censer_gold, top=0.36, ease_top=0.0090)
    items.append(_vmn_compile(gid, "Vitrified Ash-Sole & Gilt-Cuff Chorus Boots", "feet", bt_m))

    gid = f"vmn_{s}_chorus_obelisk_shrine"
    pad_m, pm_m = _dorsal_pad(gid, p_mono, size=(0.18, 0.042, 0.23))
    obelisk_box, c_ob = _dorsal_box(f"{gid}_black_monolith", pm_m, 0.02, 0.0, 0.13, 0.28, 0.055, P("vmn_monolith_black", 0.02, fabric="armor.lamellar.urushi"), sink=0.003)
    halo_disc = rosette(f"{gid}_cherenkov_halo", c_ob + np.array([0.0, 0.032, 0.06]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052, p_cherenkov, n=16, thick=0.012, rigid_joint="Spine2")
    _tag_pbr(halo_disc, emissive="#6bb8ff", emissive_energy=2.2, roughness=0.14)
    rod_l = _tag_pbr(tube(f"{gid}_choir_rod_l", [pm_m + np.array([-0.068, 0.008, -0.08]), c_ob + np.array([-0.072, 0.025, 0.16])], 0.008, p_censer_gold, n=8, rigid_joint="Spine2"), metallic=0.94, roughness=0.22)
    rod_r = _tag_pbr(tube(f"{gid}_choir_rod_r", [pm_m + np.array([0.068, 0.008, -0.08]), c_ob + np.array([0.072, 0.025, 0.16])], 0.008, p_censer_gold, n=8, rigid_joint="Spine2"), metallic=0.94, roughness=0.22)
    items.append(_vmn_compile(gid, "Obsidian Monolith Shard & Cherenkov Resonance Choir-Frame", "back", _lock_dorsal([pad_m, obelisk_box, halo_disc, rod_l, rod_r])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 12: `flesh_spliced_juggernaut` — Flesh-Spliced Tread-Plate & Osteoderm Juggernaut (`msh_mutant_biogel_cleaver`)
    # -------------------------------------------------------------------------------------------------------
    gid = f"vmn_{s}_juggernaut_vault_helm"
    dome_j = _tag_pbr(_spherical_skull_dome(f"{gid}_blast_dome", p_tread, f_brow=0.64, f_low=-0.09, ease=0.0185, crown_lift=0.0190), pattern="pylon/caution-legion-stencil", metallic=0.86, roughness=0.40)
    visor_j = _tag_pbr(_outside_in_faceplate(f"{gid}_slit_visor", p_tread, f_top=0.52, f_bot=-0.07, span_pi=0.48, clearance=0.0200, solid=True), metallic=0.86, roughness=0.40)
    horn_j = tube(f"{gid}_asym_graft_horn", [a + (b - a) * 0.68 + left * 0.070, a + (b - a) * 0.96 + left * 0.115 - bk * 0.05], [0.022, 0.006], p_osteo, n=10, rigid_joint="Head")
    _tag_pbr(horn_j, metallic=0.0, roughness=0.40)
    items.append(_vmn_compile(gid, "Welded Blast-Door Siege Helm & Asymmetric Osteoderm Horn-Graft", "head", [dome_j, visor_j, horn_j], covers_hair=True, covers_face=True))

    gid = f"vmn_{s}_juggernaut_tread_cuirass"
    cuir_j, ov_fn_j = pf.forged_cuirass(gid, p_tread, trim_paint=p_osteo, style="uruk_slab", ease=0.025, plackart=True, rivets=True)
    _tag_pbr(cuir_j, pattern="pylon/caution-legion-stencil", metallic=0.86, roughness=0.40)
    slv_j = _tag_pbr(_tapered_sleeves(gid, p_flesh, ease=0.016, ease_end=0.0078))
    _pre_expand_trunk_for_sleeves(cuir_j, slv_j)
    ov_j = ov_fn_j(cuir_j)
    for op in _flat([ov_j]):
        op.paint["fabric"] = "armor.osteoderm.scute"
    _tag_pbr(ov_j, metallic=0.0, roughness=0.40)
    gor_j = _tag_pbr(_proud_shawl(f"{gid}_gorget", 0.108, p_tread, [cuir_j] + _flat([ov_j]), drop=0.086), metallic=0.86, roughness=0.40)
    belt_j = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_flesh, [cuir_j] + _flat([ov_j])))
    heart_j = _tag_pbr(_centerline_disc(f"{gid}_biogel_pump", core.WAIST - 0.008, 0.036, p_biogel, [cuir_j, belt_j]), emissive="#58e86c", emissive_energy=1.8, metallic=0.0, roughness=0.22)
    paul_j = _tag_pbr(pf.forged_pauldrons(gid, p_tread, trim_paint=p_osteo, lames=3, haute_piece=True, ease=0.026), metallic=0.86, roughness=0.40)
    items.append(_vmn_compile(gid, "Flesh-Spliced Vault Tread-Plate Cuirass & Osteoderm Plackart", "torso", [cuir_j, slv_j, ov_j, gor_j, belt_j, heart_j, paul_j]))

    gid = f"vmn_{s}_juggernaut_clamp_gauntlets"
    glv_j = pf.forged_plate_gauntlets(gid, p_tread, p_osteo, finger_paint=p_flesh, couter=True, f0=0.38)
    items.append(_vmn_compile(gid, "Hydraulic Salvage-Clamp & Bone-Spur Crusher Gauntlets", "gloves", glv_j))

    gid = f"vmn_{s}_juggernaut_plate_tassets"
    kilt_j = pf.forged_pteruges_skirt(gid, p_flesh, p_sludge_rag, metal_trim_paint=p_tread, z_bot=core.KNEE + 0.055, n_straps=14, with_tassets=True, tasset_paint=p_tread)
    items.append(_vmn_compile(gid, "Sutured Hide Apron & Vault Tread-Plate Siege Tassets", "legs", kilt_j, legged=True))

    gid = f"vmn_{s}_juggernaut_stanchion_sabatons"
    bt_j = pf.forged_greaves_and_sabatons(gid, p_tread, trim_paint=p_osteo, boot_leather_paint=p_flesh, poleyn=True, sabatons=True)
    items.append(_vmn_compile(gid, "Riveted Vault Tread-Plate Greaves & Stanchion Sabatons", "feet", bt_j))

    gid = f"vmn_{s}_juggernaut_reactor_hump"
    pad_j, pm_j = _dorsal_pad(gid, p_flesh, size=(0.20, 0.042, 0.24))
    hump_box, c_hb = _dorsal_box(f"{gid}_pump_chassis", pm_j, 0.0, 0.0, 0.21, 0.25, 0.085, p_tread, sink=0.003)
    hump_sac, _ = _mount_blob_on_pad(f"{gid}_graft_hump", pm_j, 0.06, 0.0, (0.16, 0.11, 0.12), p_biogel, sink=-0.042)
    _tag_pbr(hump_sac, emissive="#58e86c", emissive_energy=1.8, metallic=0.0, roughness=0.22)
    exhaust_l = _tag_pbr(tube(f"{gid}_exhaust_l", [c_hb + np.array([-0.08, 0.03, 0.08]), c_hb + np.array([-0.10, 0.05, 0.19])], 0.016, p_tread, n=10, rigid_joint="Spine2"), metallic=0.86, roughness=0.40)
    exhaust_r = _tag_pbr(tube(f"{gid}_exhaust_r", [c_hb + np.array([0.08, 0.03, 0.08]), c_hb + np.array([0.10, 0.05, 0.19])], 0.016, p_tread, n=10, rigid_joint="Spine2"), metallic=0.86, roughness=0.40)
    items.append(_vmn_compile(gid, "Grafted Biogel Pump-Hump & Twin Salvage Exhaust Stacks", "back", _lock_dorsal([pad_j, hump_box, hump_sac, exhaust_l, exhaust_r])))

    return items


# ===========================================================================================================
# 5. 12-TIER `peoples.json` OVERRIDE BUILDER (PRESERVING EXISTING 8 TIERS + ADDING 4 NEW V2 TIERS)
# ===========================================================================================================
def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_vm = copy.deepcopy(next(p for p in peoples_data if p["id"] == "valley_mutants"))

    base_vm["tiers"] = [
        ["biogel_vat_brute",         0.11],
        ["spore_husk_shambler",      0.10],
        ["valley_feral_ghoul",       0.11],
        ["tethis_drowned_spawn",     0.08],
        ["call_starlight_zealot",    0.08],
        ["stilled_ground_touched",   0.08],
        ["rogue_ai_techcultist",     0.07],
        ["ordinator_sun_heretic",    0.07],
        ["vat_cleaver_abomination",  0.09],
        ["rad_glass_stalker",        0.08],
        ["monolith_chorus_thrall",   0.07],
        ["flesh_spliced_juggernaut", 0.06],
    ]
    base_vm["tier_labels"].update({
        "vat_cleaver_abomination":  "Ruptured Bio-Vat Osteoderm Cleaver Abomination",
        "rad_glass_stalker":        "Ancient's Valley Vitrified Rad-Glass & Isotope Stalker",
        "monolith_chorus_thrall":   "Singing Monolith Resonance-Chorus Thrall",
        "flesh_spliced_juggernaut": "Flesh-Spliced Tread-Plate & Osteoderm Juggernaut",
    })

    for sex_key, s in (("male", "m"), ("female", "f")):
        base_vm["outfits"][sex_key].update({
            "vat_cleaver_abomination": {
                "head":   f"vmn_{s}_cleaver_vat_crown",
                "torso":  f"vmn_{s}_cleaver_osteoderm_cuirass",
                "gloves": f"vmn_{s}_cleaver_bone_gauntlets",
                "legs":   f"vmn_{s}_cleaver_vat_tassets",
                "feet":   f"vmn_{s}_cleaver_shackle_greaves",
                "back":   f"vmn_{s}_cleaver_amniotic_reservoir",
                "hold":   {"R": "msh_mutant_biogel_cleaver"},
            },
            "rad_glass_stalker": {
                "head":   f"vmn_{s}_radglass_goggle_hood",
                "torso":  f"vmn_{s}_radglass_hazard_coat",
                "gloves": f"vmn_{s}_radglass_shard_bracers",
                "legs":   f"vmn_{s}_radglass_scorched_trews",
                "feet":   f"vmn_{s}_radglass_slag_boots",
                "back":   f"vmn_{s}_radglass_isotope_core",
                "hold":   {"R": "msh_mutant_biogel_spine_lobber"},
            },
            "monolith_chorus_thrall": {
                "head":   f"vmn_{s}_chorus_tuning_halo",
                "torso":  f"vmn_{s}_chorus_monolith_robe",
                "gloves": f"vmn_{s}_chorus_filament_gloves",
                "legs":   f"vmn_{s}_chorus_harmonic_skirt",
                "feet":   f"vmn_{s}_chorus_ash_boots",
                "back":   f"vmn_{s}_chorus_obelisk_shrine",
                "hold":   {"R": "msh_mutant_rc6_starlight_censer_staff"},
            },
            "flesh_spliced_juggernaut": {
                "head":   f"vmn_{s}_juggernaut_vault_helm",
                "torso":  f"vmn_{s}_juggernaut_tread_cuirass",
                "gloves": f"vmn_{s}_juggernaut_clamp_gauntlets",
                "legs":   f"vmn_{s}_juggernaut_plate_tassets",
                "feet":   f"vmn_{s}_juggernaut_stanchion_sabatons",
                "back":   f"vmn_{s}_juggernaut_reactor_hump",
                "hold":   {"R": "msh_mutant_biogel_cleaver"},
            },
        })
    base_vm["godot_native"] = True
    return base_vm


def main() -> None:
    t0 = time.perf_counter()
    with vmn_motif_scope():
        print("[valley_mutants_native] Compiling 24 mpfb_male Valley Mutant expansion garments (4 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_valley_mutants_expansion_for_sex("m")
        _compiler._PATTERN_PBR_CACHE.clear()
        _compiler._LIB_PBR_CACHE.clear()
        gc.collect()

        print("[valley_mutants_native] Compiling 24 mpfb_female Valley Mutant expansion garments (4 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_valley_mutants_expansion_for_sex("f")
        _compiler._PATTERN_PBR_CACHE.clear()
        _compiler._LIB_PBR_CACHE.clear()
        gc.collect()

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert len(people_entry["tiers"]) == 12, f"Expected 12 tiers, got {len(people_entry['tiers'])}"
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 24 and len(female_items) == 24, f"Expected 24M+24F, got {len(male_items)}M+{len(female_items)}F!"

    m_kit = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    f_kit = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    m_kit.update({it["id"]: it["slot"] for it in male_items})
    f_kit.update({it["id"]: it["slot"] for it in female_items})
    p_ids = {pr["id"] for pr in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}

    for sex_key, id_map in (("male", m_kit), ("female", f_kit)):
        assert len(people_entry["outfits"][sex_key]) == 12
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                if sl in outf:
                    gid = outf[sl]
                    assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk, pid in outf.get("hold", {}).items():
                assert pid in p_ids, f"Missing prop {pid} in {sex_key}.{tid}.{hk}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="valley_mutants",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
